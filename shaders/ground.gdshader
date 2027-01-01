shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
// Wiese, Strand und Wege. Die Wege kommen aus einer kleinen Karte (1 Pixel = 1 Kachel).
#include "res://shaders/meadow.gdshaderinc"
#include "res://shaders/deep.gdshaderinc"
#include "res://shaders/glanz.gdshaderinc"
global uniform sampler2D boden : repeat_enable, filter_linear_mipmap;     // r Gras hell, g Gras warm, b Pflasterhöhe, a Zufall je Stein
global uniform sampler2DArray land : repeat_enable, filter_linear_mipmap;     // je Land ein gemalter Boden: r Schattierung, g Zeichen, b Zufall
global uniform float night;
global uniform float gtime;
global uniform float spring;
global uniform float autumn;
global uniform float snow;
uniform sampler2D zones : filter_linear, repeat_disable, hint_default_transparent;   // Themenwelten: Piraten, Dschungel, Weltall, Märchen
uniform sampler2D zones2 : filter_linear, repeat_disable, hint_default_transparent;  // Kinderzimmer, Ameisengarten, Unterwasser
uniform sampler2D paths : filter_linear, repeat_disable;
uniform float grid = 0.0;
uniform vec4 area = vec4(0.0, 0.0, 40.0, 40.0);   // bebaubare Kacheln
uniform sampler2D fore : filter_linear, repeat_disable, hint_default_black;   // Vorplatz: Straße (r) und Gehweg (g), 1 Pixel = 4 m
uniform float bridge = 0.0;      // halbe Breite der Brücke, 0 = keine Straße
uniform float fore_grid = 0.0;
uniform vec2 rings[8];           // Mitten der Kreisel
varying vec3 wp;

// Straßen auf dem Vorplatz. Alles rechnet mit einem Abstand in Metern: innen auf dem Asphalt positiv, draußen negativ.
// b im Bild: Eckfeld eines Kreisels, das rund bleibt, weil außen keine Straße anliegt.
bool tarmac(ivec2 c) {
	if (c.x >= 30) { return bridge > 0.0 && c.y == 5; }
	if (c.x < 0 || c.y < 0 || c.y > 9) { return false; }
	vec4 t = texelFetch(fore, c, 0);
	return t.r > 0.5 && t.b < 0.5;
}

float road_dist(vec2 fc) {
	ivec2 c0 = ivec2(floor(fc));
	int bits = 0;
	int near = 0;
	for (int y = 0; y < 5; y++) {
		for (int x = 0; x < 5; x++) {
			if (tarmac(c0 + ivec2(x - 2, y - 2))) {
				bits |= 1 << (y * 5 + x);
				if (x > 0 && x < 4 && y > 0 && y < 4) { near++; }
			}
		}
	}
	if (near == 0) { return -2.0; }
	if (near == 9) { return 2.0; }
	bool here = (bits & (1 << 12)) != 0;
	float d = here ? 2.0 : -2.0;
	vec2 pc = (fract(fc) - 0.5) * 4.0;
	for (int y = 1; y < 4; y++) {
		for (int x = 1; x < 4; x++) {
			int i = y * 5 + x;
			bool on = (bits & (1 << i)) != 0;
			if (on == here && i != 12) { continue; }
			vec2 q = pc - vec2(float(x - 2), float(y - 2)) * 4.0;
			bool e = (bits & (1 << (i + 1))) != 0;
			bool w = (bits & (1 << (i - 1))) != 0;
			bool s = (bits & (1 << (i + 5))) != 0;
			bool n = (bits & (1 << (i - 5))) != 0;
			if (on) {          // Straßenfeld: freie Ecken außen rund
				float v = i == 12 ? 2.0 : -length(max(abs(q) - 2.0, 0.0));
				for (int k = 0; k < 4; k++) {
					vec2 g = vec2(k % 2 == 0 ? 1.0 : -1.0, k < 2 ? 1.0 : -1.0);
					bool ax = g.x > 0.0 ? e : w;
					bool ay = g.y > 0.0 ? s : n;
					if (ax || ay) { continue; }
					bool bx = g.x > 0.0 ? w : e;
					bool by = g.y > 0.0 ? n : s;
					float r = bx && by ? 2.3 : 1.7;
					vec2 u = q * g - (2.0 - r);
					if (u.x > 0.0 && u.y > 0.0) { v = min(v, r - length(u)); }
				}
				d = here ? min(d, v) : max(d, v);
			} else {           // Wiesenfeld: zwischen zwei Straßen weich ausgerundet
				bool ax = q.x > 0.0 ? e : w;
				bool ay = q.y > 0.0 ? s : n;
				float r = ax && ay ? 1.6 : 0.0;
				vec2 u = abs(q) - 2.0 + r;
				float v = min(max(u.x, u.y), 0.0) + length(max(u, 0.0)) - r;
				if (i != 12) { d = min(d, v); }
				else if (r > 0.0 && u.x > 0.0 && u.y > 0.0) { d = max(d, v); }
			}
		}
	}
	return d;
}

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) { return mnoise(p + 37.0); }
uniform vec3 isle = vec3(21.0, 17.0, -6.0);
uniform int biome = 0;   // 1 Wüste, 2 Schnee, 3 Dschungel, 4 Wolken, 5 Meeresgrund, 6 Urzeit, 7 Halloween, 8 Weihnachten
float edge(vec2 p) {
	vec2 v = p - vec2(0.0, isle.z);
	float a = atan(v.y, v.x);
	vec2 q = abs(v) - isle.xy;
	float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0);
	return 55.0 - d + 3.0 * sin(3.0 * a + 0.5) + 2.0 * sin(5.0 * a + 2.0);
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 p = wp.xz;
	float n1 = noise(p * 0.12);
	float n2 = noise(p * 0.55 + 7.0);
	float n3 = noise(p * 3.1);
	vec3 g1 = vec3(0.50, 0.77, 0.40);
	vec3 g2 = vec3(0.62, 0.85, 0.47);
	vec3 col = mix(g1, g2, smoothstep(0.3, 0.7, n1 * 0.65 + n2 * 0.35));
	col += (n3 - 0.5) * 0.045;
	// kleine Grasbüschel und Blümchen
	vec2 gc = floor(p * 1.6); vec2 gf = fract(p * 1.6) - 0.5;
	float h = hash(gc);
	vec2 tile = (p / 2.0 + 20.0 + vec2(32.0, 64.0)) / 104.0;
	float inland = step(0.0, tile.x) * step(tile.x, 1.0) * step(0.0, tile.y) * step(tile.y, 1.012);
	vec3 pl = texture(paths, tile).rgb * inland;
	float wild = 1.0 - smoothstep(0.02, 0.45, pl.b);      // unter Bahnen und Häusern gibt es keine Pfützen, Quellen und Eisflächen
	vec2 off = (vec2(hash(gc + 3.1), hash(gc + 9.7)) - 0.5) * 0.6;
	float d = length((gf - off) * vec2(1.0, 0.75));
	if (h > 0.72) { col = mix(col, vec3(0.36, 0.70, 0.30), smoothstep(0.13, 0.08, d) * 0.55); }
	else if (h < 0.035) {
		col = mix(col, h < 0.018 ? vec3(1.0) : vec3(1.0, 0.72, 0.85), smoothstep(0.11, 0.08, d));
		col = mix(col, vec3(1.0, 0.85, 0.25), smoothstep(0.045, 0.03, d));
	}
	if (biome == 0) {
		col = meadow_col(p);
		// Pinselstriche statt Punkte
		float st = mnoise(vec2(p.x * 5.0 + n2 * 3.0, p.y * 1.7)) - 0.5;
		col += st * vec3(0.07, 0.07, 0.03) + (n3 - 0.5) * 0.02;
	}
	if (autumn > 0.0) {   // goldene Wiese mit Laub
		vec3 z = mix(vec3(0.68, 0.64, 0.38), vec3(0.83, 0.72, 0.46), n1 * 0.6 + n2 * 0.4) + (n3 - 0.5) * 0.05;
		vec2 lc = floor(p * 2.3); vec2 lf = fract(p * 2.3) - 0.5;
		float lh = hash(lc + 4.4);
		float ld = length((lf - (vec2(hash(lc + 6.1), hash(lc + 2.9)) - 0.5) * 0.5) * vec2(1.0, 1.6));
		vec3 lcol = lh < 0.1 ? vec3(0.93, 0.42, 0.18) : lh < 0.2 ? vec3(1.0, 0.70, 0.20) : vec3(0.78, 0.45, 0.22);
		z = mix(z, lcol, smoothstep(0.17, 0.13, ld) * step(lh, 0.12 + n1 * 0.3));
		col = mix(col, z, autumn);
	}
	if (spring > 0.0) {   // frisches Grün mit vielen Blümchen
		vec3 z = mix(meadow_col(p), vec3(0.72, 0.80, 0.50), 0.45) + (n3 - 0.5) * 0.04;
		if (h < 0.05 + n1 * 0.14) {
			vec3 bl = fract(h * 91.0) < 0.34 ? vec3(1.0) : fract(h * 91.0) < 0.67 ? vec3(1.0, 0.66, 0.82) : vec3(0.80, 0.68, 1.0);
			z = mix(z, bl, smoothstep(0.13, 0.10, d));
			z = mix(z, vec3(1.0, 0.82, 0.22), smoothstep(0.05, 0.035, d));
		}
		col = mix(col, z, spring);
	}
	if (biome == 1) {   // Dünen
		float wave = sin(p.x * 0.9 + p.y * 2.3 + n1 * 11.0) * 0.5 + 0.5;
		float fine = sin(p.x * 3.1 + p.y * 7.4 + noise(p * 0.5) * 9.0) * 0.5 + 0.5;
		float big = noise(p * vec2(0.05, 0.09) + 12.0);
		col = mix(vec3(0.82, 0.61, 0.39), vec3(0.96, 0.81, 0.56), smoothstep(0.12, 0.88, wave * 0.35 + big * 0.65)) + (n3 - 0.5) * 0.04;
		col *= 0.95 + 0.09 * fine;
		float clay = smoothstep(0.70, 0.76, noise(p * 0.09 + 70.0));       // ausgetrocknete, rissige Senken
		vec2 vc = p * 0.75; float v1 = 9.0; float v2 = 9.0;
		if (clay > 0.0) {
			for (int j = -1; j <= 1; j++) { for (int i = -1; i <= 1; i++) {
				vec2 c = floor(vc) + vec2(float(i), float(j));
				float dd = length(c + vec2(hash(c), hash(c + 7.7)) - vc);
				if (dd < v1) { v2 = v1; v1 = dd; } else if (dd < v2) { v2 = dd; }
			} }
			vec3 cl = mix(vec3(0.42, 0.24, 0.16), mix(vec3(0.76, 0.48, 0.32), vec3(0.86, 0.60, 0.42), n2), smoothstep(0.03, 0.10, v2 - v1));
			col = mix(col, cl, clay * wild);
		}
		if (h > 0.955) { col = mix(col, vec3(0.80, 0.55, 0.38), smoothstep(0.13, 0.09, d)); }
		if (h < 0.02) { col = mix(col, vec3(0.55, 0.70, 0.38), smoothstep(0.17, 0.08, d)); }
	} else if (biome == 3) {   // Urwaldboden
		// dunkle Erde, dicke Moospolster, Wurzeln, Laub und Pfützen
		float mo = smoothstep(0.26, 0.52, n1 * 0.55 + n2 * 0.45);
		vec3 soil = mix(vec3(0.56, 0.44, 0.28), vec3(0.68, 0.55, 0.34), n2);
		vec3 moss = mix(vec3(0.34, 0.56, 0.26), vec3(0.58, 0.74, 0.32), smoothstep(0.25, 0.8, noise(p * 1.4 + 3.0)));
		col = mix(soil, moss, mo) + (n3 - 0.5) * 0.07;
		float root = abs(noise(p * 0.42 + vec2(noise(p * 0.9) * 1.6)) - 0.5);
		col = mix(col, vec3(0.60, 0.44, 0.28), smoothstep(0.022, 0.010, root) * (1.0 - mo * 0.6));
		vec2 lc = floor(p * 1.9); vec2 lf = fract(p * 1.9) - 0.5;
		float lh = hash(lc + 4.4);
		vec2 lo = lf - (vec2(hash(lc + 6.1), hash(lc + 2.9)) - 0.5) * 0.5;
		float la_ = lh * 40.0; lo = mat2(vec2(cos(la_), sin(la_)), vec2(-sin(la_), cos(la_))) * lo;
		float ld = length(lo * vec2(1.0, 2.1));
		vec3 lcol = lh < 0.14 ? vec3(0.78, 0.48, 0.18) : lh < 0.26 ? vec3(0.60, 0.66, 0.22) : lh < 0.34 ? vec3(0.66, 0.24, 0.16) : vec3(0.22, 0.44, 0.18);
		col = mix(col, lcol * (0.85 + 0.3 * n2), smoothstep(0.30, 0.24, ld) * step(lh, 0.62));
		float pud = smoothstep(0.86, 0.875, noise(p * 0.17 + 40.0));
		col = mix(col, vec3(0.36, 0.56, 0.52) + 0.08 * sin(gtime + p.x), pud * 0.85 * wild);
	} else if (biome == 4) {   // Zuckerwatte
		// ruhiger, weicher Wolkenboden; die Bauschen darauf sind echte Kuppen (Meadow)
		float soft = noise(p * 0.16 + 5.0) * 0.6 + noise(p * 0.42 + 31.0) * 0.4;
		col = mix(vec3(0.62, 0.75, 0.95), vec3(0.70, 0.79, 0.96), smoothstep(0.25, 0.70, soft));
		col = mix(col, vec3(0.80, 0.77, 0.96), smoothstep(0.55, 0.9, noise(p * 0.07 + 60.0)) * 0.55);
		if (h < 0.012) { col = mix(col, vec3(1.0, 0.85, 0.35), smoothstep(0.09, 0.05, d)); }
	}
	if (biome == 6) {   // Urzeit: rote Erde, goldgrüne Moospolster, Kiesel, Trockenrisse und bunte Mineralränder
		float mo = smoothstep(0.44, 0.62, n1 * 0.6 + n2 * 0.4);
		vec3 soil = mix(vec3(0.56, 0.33, 0.22), vec3(0.76, 0.50, 0.32), smoothstep(0.2, 0.85, n2 * 0.6 + noise(p * 0.21 + 3.0) * 0.4));
		soil = mix(soil, vec3(0.44, 0.25, 0.18), smoothstep(0.030, 0.012, abs(noise(p * 0.75 + vec2(noise(p * 1.7) * 0.9)) - 0.5)) * 0.65);
		vec3 moss = mix(vec3(0.30, 0.46, 0.22), vec3(0.66, 0.70, 0.28), smoothstep(0.2, 0.85, noise(p * 1.3 + 3.0)));
		col = mix(soil, moss, mo * 0.92) + (n3 - 0.5) * 0.06;
		float ring = noise(p * 0.085 + 90.0);
		vec3 mc = mix(vec3(0.95, 0.55, 0.22), vec3(0.98, 0.84, 0.42), smoothstep(0.835, 0.865, ring));
		mc = mix(mc, vec3(0.44, 0.80, 0.74), smoothstep(0.865, 0.89, ring));
		mc = mix(mc, vec3(0.26, 0.64, 0.78), smoothstep(0.90, 0.96, ring));
		col = mix(col, mc, smoothstep(0.81, 0.835, ring) * 0.85 * wild);
		if (h > 0.93) { col = mix(col, mix(vec3(0.55, 0.47, 0.44), vec3(0.93, 0.76, 0.56), fract(h * 71.0)), smoothstep(0.13, 0.09, d)); }
	}
	float leaves = 1.0;       // wo Laub und Streusel dicht liegen
	if (biome == 7) {   // Halloween: violette Erde, olivgrünes Moos, dicke Teppiche aus buntem Laub, hier und da Schleimpfützen
		float mo = smoothstep(0.40, 0.62, n1 * 0.6 + n2 * 0.4);
		vec3 soil = mix(vec3(0.68, 0.58, 0.76), vec3(0.82, 0.72, 0.86), smoothstep(0.2, 0.85, n2 * 0.6 + noise(p * 0.21 + 3.0) * 0.4));
		vec3 moss = mix(vec3(0.66, 0.71, 0.42), vec3(0.82, 0.83, 0.48), smoothstep(0.2, 0.85, noise(p * 1.3 + 3.0)));
		col = mix(soil, moss, mo * 0.85) + (n3 - 0.5) * 0.04;
		leaves = smoothstep(0.30, 0.56, noise(p * 0.10 + 33.0) * 0.7 + n2 * 0.3);
		float pud = noise(p * 0.12 + 140.0);
		col = mix(col, vec3(0.36, 0.52, 0.20), smoothstep(0.855, 0.872, pud) * wild);
		col = mix(col, vec3(0.70, 0.93, 0.36) + 0.05 * sin(gtime * 1.5 + p.x), smoothstep(0.875, 0.892, pud) * wild);
	}
	if (biome == 8) {   // Weihnachten: Zuckerguss in Creme und Rosa, Inseln aus Tannenmoos, überall bunte Streusel
		float mo = smoothstep(0.50, 0.60, n1 * 0.6 + n2 * 0.4);
		vec3 ice = mix(vec3(0.95, 0.76, 0.80), vec3(0.98, 0.92, 0.89), smoothstep(0.25, 0.75, noise(p * 0.13 + 8.0) * 0.7 + n2 * 0.3));
		ice = mix(ice, vec3(1.0, 0.97, 0.94), smoothstep(0.55, 0.9, noise(p * vec2(0.35, 0.8) + 3.0)) * 0.5);
		vec3 moss = mix(vec3(0.36, 0.66, 0.47), vec3(0.62, 0.82, 0.60), smoothstep(0.2, 0.85, noise(p * 1.3 + 3.0)));
		col = mix(ice, moss, mo * 0.80);
		col = mix(col, vec3(0.86, 0.95, 0.88), smoothstep(0.10, 0.45, mo) * smoothstep(0.95, 0.6, mo) * 0.5) + (n3 - 0.5) * 0.025;      // Guss läuft über den Rand
		leaves = smoothstep(0.30, 0.60, noise(p * 0.10 + 33.0)) * (1.0 - mo * 0.8);
	}
	if (biome == 5) {   // Meeresgrund: heller Sand mit Rippeln, Seegras und rosa Korallensand
		float wave = sin(p.x * 1.1 + p.y * 2.9 + n1 * 8.0) * 0.5 + 0.5;
		col = mix(vec3(0.70, 0.62, 0.50), vec3(0.90, 0.80, 0.62), wave * 0.35 + n2 * 0.65);
		col = mix(col, vec3(0.92, 0.52, 0.62), smoothstep(0.52, 0.72, noise(p * 0.09 + 70.0)) * 0.62);
		col = mix(col, vec3(0.52, 0.42, 0.78), smoothstep(0.60, 0.76, noise(p * 0.11 + 130.0)) * 0.60);
		col = mix(col, vec3(0.45, 0.74, 0.62), smoothstep(0.56, 0.74, weeds(p) + (n2 - 0.5) * 0.12) * 0.62);
		col = mix(col, vec3(0.38, 0.68, 0.82), 0.30) + (n3 - 0.5) * 0.03;
		if (h > 0.955) { col = mix(col, h > 0.975 ? vec3(1.0, 0.70, 0.64) : vec3(1.0, 0.97, 0.90), smoothstep(0.12, 0.08, d)); }
	}
	if (biome == 2) {   // Tiefschnee: vom Wind geriffelt, blau im Schatten, glitzernd, dazwischen blankes Eis
		float dune = noise(p * vec2(0.10, 0.17) + 20.0);
		float rip = sin(p.x * 1.4 + p.y * 3.3 + noise(p * 0.35) * 7.0) * 0.5 + 0.5;
		col = mix(vec3(0.58, 0.73, 0.93), vec3(0.86, 0.92, 0.98), smoothstep(0.18, 0.72, dune * 0.75 + n2 * 0.25));
		col = mix(col, vec3(0.60, 0.75, 0.94), smoothstep(0.55, 0.95, rip) * 0.40 * smoothstep(0.35, 0.7, noise(p * 0.08 + 9.0)));
		float ice = smoothstep(0.74, 0.77, noise(p * 0.11 + 55.0) * 0.8 + n2 * 0.2);
		float cr = min(abs(noise(p * 0.9 + 3.0) - 0.5), abs(noise(p * 0.55 + 30.0) - 0.5));
		vec3 ic = mix(vec3(0.42, 0.78, 0.95), vec3(0.62, 0.90, 1.0), n2);
		ic = mix(vec3(0.95, 1.0, 1.0), ic, smoothstep(0.006, 0.018, cr));
		col = mix(col, ic, ice * 0.9 * wild);
		col += step(0.985, hash(floor(p * 14.0))) * (0.5 + 0.5 * sin(gtime * 2.5 + hash(floor(p * 14.0) + 3.0) * 40.0)) * 0.25;
	}
	vec3 snc = mix(vec3(0.70, 0.78, 0.89), vec3(0.82, 0.87, 0.93), smoothstep(0.2, 0.8, n1 * 0.5 + n2 * 0.5)) + (n3 - 0.5) * 0.025;
	// Hügel oben heller
	if (biome == 0) { col = mix(col, vec3(0.80, 0.84, 0.50), clamp(wp.y * 0.06, 0.0, 0.45)); }
	else if (biome == 9) { col = mix(col, vec3(0.70, 0.92, 0.45), clamp(wp.y * 0.07, 0.0, 0.5)); }
	else if (biome == 1) { col = mix(col, vec3(0.90, 0.60, 0.40), clamp(wp.y * 0.09, 0.0, 0.55)); }
	// Strand
	float e = edge(p);
	float sand = smoothstep(9.0, 6.5, e + n2 * 2.5 - max(wp.y, 0.0) * 2.0);
	vec3 sc = mix(vec3(0.94, 0.86, 0.68), vec3(0.89, 0.79, 0.60), n2) + (n3 - 0.5) * 0.03;
	sc = mix(sc, vec3(0.80, 0.68, 0.48), smoothstep(-0.55, -0.95, wp.y));
	if (biome == 3) { sc = mix(vec3(0.42, 0.34, 0.24), vec3(0.30, 0.27, 0.19), n2) + (n3 - 0.5) * 0.05; }   // Uferschlamm statt Badestrand
	if (biome >= 4 || biome == 1) { sc = col; }
	sc = mix(sc, vec3(0.93, 0.93, 0.95), snow * 0.45 * smoothstep(0.3, 0.7, n2 + clamp(wp.y, -0.3, 0.3)));
	if (biome != 2 && biome != 8) { col = mix(col, snc, snow * 0.96); }
	else { sc = mix(vec3(0.80, 0.92, 1.0), vec3(0.50, 0.80, 0.95), smoothstep(-0.2, -0.9, wp.y)); }
	col = mix(col, sc, sand);

	vec2 t = p / 2.0 + 20.0;
	vec2 uv = (t + vec2(32.0, 64.0)) / 104.0;
	float inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.012);
	vec3 neon = vec3(0.0);
	vec4 zo = texture(zones, uv) * inside;
	zo = smoothstep(0.34, 0.5, zo + (n2 - 0.5) * 0.34);
	if (zo.r > 0.0) {   // Sand mit Wellenmuster und Muscheln
		float wave = sin(p.x * 1.3 + p.y * 3.4 + n1 * 9.0) * 0.5 + 0.5;
		vec3 z = mix(vec3(0.90, 0.80, 0.60), vec3(0.95, 0.87, 0.69), wave * 0.6 + n2 * 0.4);
		if (h > 0.93) { z = mix(z, vec3(1.0, 0.66, 0.60), smoothstep(0.12, 0.09, d)); }
		col = mix(col, z + (n3 - 0.5) * 0.05, zo.r);
	}
	if (zo.g > 0.0) {   // sattes Moos mit dunklen Farnen
		vec3 z = mix(vec3(0.33, 0.49, 0.30), vec3(0.46, 0.60, 0.36), n2);
		if (h > 0.5) { z = mix(z, vec3(0.26, 0.42, 0.27), smoothstep(0.24, 0.12, d) * 0.7); }
		if (h < 0.05) { z = mix(z, vec3(1.0, 0.45, 0.55), smoothstep(0.13, 0.09, d)); }
		col = mix(col, z + (n3 - 0.5) * 0.06, zo.g);
	}
	if (zo.b > 0.0) {   // Mondstaub mit Kratern
		vec3 z = mix(vec3(0.56, 0.54, 0.69), vec3(0.68, 0.66, 0.79), n1 * 0.5 + n2 * 0.5);
		vec2 kc = floor(p * 0.55); vec2 kf = fract(p * 0.55) - 0.5;
		float kd = length(kf - (vec2(hash(kc + 1.3), hash(kc + 5.9)) - 0.5) * 0.4);
		float kr = 0.12 + hash(kc + 2.7) * 0.16;
		z *= 1.0 - 0.22 * smoothstep(kr, kr - 0.06, kd);
		z += 0.13 * smoothstep(0.05, 0.0, abs(kd - kr));
		if (h > 0.95) { neon += vec3(0.4, 1.0, 1.0) * smoothstep(0.09, 0.04, d) * zo.b * (0.6 + 0.4 * sin(TIME * 2.0 + h * 90.0)); }
		col = mix(col, z + (n3 - 0.5) * 0.04, zo.b);
	}
	if (zo.a > 0.0) {   // rosa Wiese mit vielen Blüten
		vec3 z = mix(vec3(0.67, 0.76, 0.52), vec3(0.90, 0.72, 0.80), smoothstep(0.35, 0.65, n1 * 0.5 + n2 * 0.5));
		if (h < 0.30) {
			vec3 bl = h < 0.1 ? vec3(1.0) : h < 0.2 ? vec3(0.78, 0.62, 1.0) : vec3(1.0, 0.86, 0.45);
			z = mix(z, bl, smoothstep(0.12, 0.09, d));
			z = mix(z, vec3(1.0, 0.75, 0.2), smoothstep(0.045, 0.03, d));
		}
		col = mix(col, z + (n3 - 0.5) * 0.04, zo.a);
	}

	vec4 zq = texture(zones2, uv) * inside;
	zq = smoothstep(0.34, 0.5, zq + (n2 - 0.5) * vec4(0.0, 0.34, 0.34, 0.0));
	if (zq.r > 0.0) {   // Puzzlematte in vier Farben, Teile greifen ineinander
		vec2 q = p / 2.6;
		vec2 f = fract(q) - 0.5;
		vec2 id = floor(q);
		float knob = 0.115;
		// Nasen: eine Kachel ragt rechts und unten in den Nachbarn
		if (length(f - vec2(-0.5 + knob * 0.75, 0.0)) < knob) { id.x -= 1.0; }
		else if (length(f - vec2(0.0, -0.5 + knob * 0.75)) < knob) { id.y -= 1.0; }
		float edge_ = min(0.5 - abs(f.x), 0.5 - abs(f.y));
		float kn = min(abs(length(f - vec2(-0.5 + knob * 0.75, 0.0)) - knob), abs(length(f - vec2(0.0, -0.5 + knob * 0.75)) - knob));
		float inner = min(length(f - vec2(-0.5 + knob * 0.75, 0.0)), length(f - vec2(0.0, -0.5 + knob * 0.75)));
		float line = min(inner < knob ? 1.0 : edge_, kn);
		float pick = mod(id.x + id.y * 2.0, 4.0);
		vec3 z = pick < 0.5 ? vec3(0.92, 0.65, 0.60) : pick < 1.5 ? vec3(0.95, 0.83, 0.56) : pick < 2.5 ? vec3(0.62, 0.78, 0.88) : vec3(0.67, 0.83, 0.71);
		z *= 1.0 - 0.20 * smoothstep(0.022, 0.008, line);
		z += (hash(floor(p * 9.0)) - 0.5) * 0.025;
		col = mix(col, z, zq.r);
	}
	if (zq.g > 0.0) {   // Erde mit Krümeln so groß wie Steine, dazwischen Klee
		vec3 z = mix(vec3(0.60, 0.47, 0.35), vec3(0.72, 0.58, 0.44), n2);
		vec2 kc = floor(p * 0.95); vec2 kf = fract(p * 0.95) - 0.5;
		float kh = hash(kc + 8.8);
		float kd = length((kf - (vec2(hash(kc + 1.3), hash(kc + 5.9)) - 0.5) * 0.4) * vec2(1.0, 1.25));
		float kr = 0.14 + kh * 0.14;
		if (kh > 0.45) {
			vec3 st = kh > 0.8 ? vec3(0.82, 0.68, 0.50) : vec3(0.50, 0.35, 0.24);
			z = mix(z, st * (1.0 + 0.16 * smoothstep(kr, 0.0, kd)), smoothstep(kr, kr - 0.04, kd));
		} else if (kh < 0.2) {   // Kleeblatt
			vec2 c = kf - (vec2(hash(kc + 1.3), hash(kc + 5.9)) - 0.5) * 0.3;
			float cl = min(min(length(c - vec2(0.0, 0.11)), length(c - vec2(0.105, -0.06))), length(c - vec2(-0.105, -0.06)));
			z = mix(z, vec3(0.48, 0.62, 0.36), smoothstep(0.115, 0.095, cl));
			z = mix(z, vec3(0.66, 0.88, 0.50), smoothstep(0.02, 0.0, abs(cl - 0.062)) * 0.6);
		}
		z = mix(z, vec3(0.52, 0.62, 0.38), smoothstep(0.52, 0.66, n1) * 0.75);
		col = mix(col, z + (n3 - 0.5) * 0.06, zq.g);
	}
	if (zq.b > 0.0) {   // Meeresboden, darüber tanzt das Licht
		float wave = sin(p.x * 1.1 + p.y * 2.9 + n1 * 8.0) * 0.5 + 0.5;
		vec3 z = mix(vec3(0.46, 0.68, 0.76), vec3(0.62, 0.80, 0.82), wave * 0.5 + n2 * 0.5);
		if (h > 0.95) { z = mix(z, h > 0.975 ? vec3(1.0, 0.72, 0.66) : vec3(1.0, 0.95, 0.85), smoothstep(0.13, 0.09, d)); }
		vec2 w = p * 0.75;
		float la = abs(sin(w.x + sin(w.y * 1.3 + TIME * 0.5) + TIME * 0.35)) * abs(sin(w.y * 1.1 + sin(w.x * 1.2 - TIME * 0.45)));
		z += vec3(0.20, 0.26, 0.24) * smoothstep(0.16, 0.0, la) * (1.0 - night * 0.6);
		col = mix(col, z + (n3 - 0.5) * 0.03, zq.b);
	}
	col = mix(col, snc, max(zq.g, max(max(zo.r, zo.g), max(zo.b, zo.a))) * snow * 0.72 * smoothstep(0.25, 0.6, n2 + 0.12));

	// Wege
	float m = pl.r;
	// Zubringer vom Steg zum Tor
	float lane = smoothstep(3.0, 1.0, abs(p.x)) * step(39.4, p.y) * step(p.y, 47.0);
	m = max(m, lane);
	m = max(m, smoothstep(1.6, 0.7, abs(p.y - 44.9)) * smoothstep(9.0, 7.0, abs(p.x)));
	// Vorplatz: eigenes Raster aus 4 m großen Feldern
	vec2 fc = (p - vec2(-60.0, 46.0)) / 4.0;
	vec4 fo = vec4(0.0);
	if (p.y > 44.0 && p.y < 92.0 && abs(p.x) < 64.0) {
		fo = texture(fore, fc / vec2(30.0, 10.0));
		// Auch am Rand des Rasters läuft der Gehweg rund aus, statt abgeschnitten zu sein
		fo *= clamp(30.5 - fc.x, 0.0, 1.0) * clamp(fc.x + 0.5, 0.0, 1.0);
		if (abs(p.x) > 5.0) { fo *= mix(1.0, clamp(10.5 - fc.y, 0.0, 1.0), smoothstep(4.0, 6.0, abs(p.x))); }
		if (p.y < 46.0) { fo.r = 0.0; }
		m = max(m, fo.g * step(46.0, p.y));
	}
	bool ring = false;
	if (p.y > 46.0 && p.y < 86.0 && abs(p.x) < 60.0) {
		float rd = road_dist(fc);
		for (int i = 0; i < 8; i++) {
			vec2 o = p - rings[i];
			if (max(abs(o.x), abs(o.y)) < 8.5) {
				float rl = length(o);
				ring = ring || rl < 7.0;
				// Kreis und Zufahrten gehen weich ineinander über
				float c = 6.0 - rl;
				float h = max(1.2 - abs(rd - c), 0.0) / 1.2;
				rd = max(rd, c) + h * h * 0.3;
				if (rl < 3.4) { rd = rl - 1.8; }
			}
		}
		fo.r = clamp(0.5 + rd * 0.25, 0.0, 1.0);
	}
	if (bridge > 0.0 && p.x > 57.0 && p.x < 63.5) {   // die Zufahrt wird zur Brücke hin breiter
		float hw = mix(2.0, bridge, smoothstep(bridge > 2.0 ? 57.5 : 60.0, 62.0, p.x));
		fo.r = max(fo.r, clamp(0.5 + (hw - abs(p.y - 68.0)) * 0.25, 0.0, 1.0));
	}
	float rough = 0.95;
	float bump = 0.0;
	float paved = 0.0;
	float hh_ = 0.0;
	if (m > 0.3) {
		float shade = smoothstep(0.3, 0.49, m);
		col *= mix(1.0, 0.86, shade);
		// Pflaster: versetzte runde Steine
		vec4 co = texture(boden, vec2(p.x, p.y) / 4.0);
		float stone = smoothstep(0.27, 0.42, co.b);
		float r = 0.02 - co.b * 0.20;
		float hh = co.a;
		bump = co.b;
		hh_ = hh;
		vec3 s1 = mix(vec3(1.0, 0.90, 0.72), vec3(1.0, 0.80, 0.62), hh);
		if (hh > 0.86) { s1 = vec3(1.0, 0.72, 0.62); }
		if (hh < 0.10) { s1 = vec3(0.72, 0.89, 0.92); }
		vec3 pav = mix(vec3(0.86, 0.72, 0.56), s1, stone);
		{   // Sandstein: ruhig, warm, leicht abgelaufen
			s1 = mix(vec3(0.97, 0.89, 0.76), vec3(0.92, 0.80, 0.65), hh);
			if (hh > 0.88) { s1 = vec3(0.93, 0.76, 0.64); }
			if (hh < 0.10) { s1 = vec3(0.84, 0.82, 0.78); }
			// kunterbunte Steine zwischen den sandfarbenen
			float pick = fract(hh * 7.31);
			vec3 bright = pick < 0.2 ? vec3(1.0, 0.74, 0.66) : pick < 0.4 ? vec3(0.66, 0.86, 0.90) : pick < 0.6 ? vec3(1.0, 0.85, 0.52) : pick < 0.8 ? vec3(0.80, 0.74, 0.95) : vec3(0.74, 0.90, 0.66);
			s1 = mix(s1, bright, step(0.50, fract(hh * 3.77)) * 0.66);
			s1 *= 0.95 + 0.09 * n2 + (n3 - 0.5) * 0.05;
			pav = mix(vec3(0.78, 0.68, 0.54), s1, stone);
		}
		pav += smoothstep(-0.12, 0.02, r) * stone * 0.03;
		if (zo.r > 0.0) {   // Schiffsplanken
			float pk = floor(p.y * 1.8); float pf = fract(p.y * 1.8);
			float seam = smoothstep(0.03, 0.09, pf) * smoothstep(0.02, 0.05, abs(fract(p.x * 0.25 + hash(vec2(pk, 3.0))) - 0.5));
			vec3 wd = mix(vec3(0.72, 0.48, 0.30), vec3(0.84, 0.60, 0.38), hash(vec2(pk, 7.0))) + sin(p.x * 5.0 + pk * 9.0 + n2 * 6.0) * 0.025;
			pav = mix(pav, mix(vec3(0.38, 0.24, 0.16), wd, seam), zo.r);
		}
		if (zo.g > 0.0) {   // moosige Tempelsteine
			vec3 sg = mix(vec3(0.66, 0.65, 0.55), vec3(0.78, 0.75, 0.62), hh);
			pav = mix(pav, mix(vec3(0.38, 0.48, 0.32), mix(sg, vec3(0.50, 0.60, 0.40), smoothstep(0.55, 0.8, n2)), stone), zo.g);
		}
		if (zo.b > 0.0) {   // Metallplatten mit Leuchtfugen
			vec2 pp = abs(fract(p * 0.5) - 0.5);
			float ed = smoothstep(0.455, 0.485, max(pp.x, pp.y));
			vec3 mt = mix(vec3(0.60, 0.65, 0.82), vec3(0.74, 0.78, 0.93), hash(floor(p * 0.5)));
			pav = mix(pav, mix(mt, vec3(0.35, 0.85, 0.95), ed), zo.b);
			neon += vec3(0.25, 0.85, 1.0) * ed * zo.b * 0.45 * smoothstep(0.60, 0.64, m);
		}
		if (zo.a > 0.0) {   // Bonbonpflaster
			vec3 bn = hh < 0.33 ? vec3(1.0, 0.80, 0.90) : hh < 0.66 ? vec3(0.86, 0.80, 1.0) : vec3(1.0, 0.95, 0.82);
			pav = mix(pav, mix(vec3(0.88, 0.62, 0.78), bn, stone), zo.a);
		}
		if (biome == 4) {   // Regenbogenbrett
			vec3 bn = hh < 0.25 ? vec3(1.0, 0.80, 0.88) : hh < 0.5 ? vec3(0.80, 0.88, 1.0) : hh < 0.75 ? vec3(1.0, 0.94, 0.75) : vec3(0.82, 0.96, 0.86);
			pav = mix(vec3(0.66, 0.62, 0.80), bn * 0.92, stone);
		} else if (biome == 5) {   // Muschelmosaik
			vec3 bn = hh < 0.22 ? vec3(0.66, 0.88, 0.90) : hh < 0.40 ? vec3(1.0, 0.80, 0.76) : hh < 0.52 ? vec3(0.86, 0.79, 0.97) : hh < 0.60 ? vec3(1.0, 0.89, 0.64) : vec3(0.98, 0.94, 0.88);
			pav = mix(vec3(0.60, 0.68, 0.74), bn * (0.94 + 0.08 * n2), stone);
		} else if (biome == 1) { pav = mix(vec3(0.72, 0.50, 0.34), mix(vec3(0.90, 0.77, 0.61), vec3(0.83, 0.67, 0.52), hh), stone); }
		else if (biome == 2) {   // Eispflaster
			vec3 bn = hh < 0.3 ? vec3(0.62, 0.84, 0.96) : hh < 0.65 ? vec3(0.74, 0.90, 0.98) : vec3(0.86, 0.95, 1.0);
			pav = mix(vec3(0.42, 0.64, 0.86), bn * (0.95 + 0.07 * n2), stone);
		}
		else if (biome == 3) { pav = mix(vec3(0.38, 0.47, 0.32), mix(mix(vec3(0.70, 0.68, 0.56), vec3(0.80, 0.77, 0.63), hh), vec3(0.50, 0.60, 0.40), smoothstep(0.58, 0.8, n2)), stone); }
		else if (biome == 6) {   // große Steinplatten, dazwischen Moos und rote Erde
			vec3 bn = hh < 0.3 ? vec3(0.86, 0.70, 0.52) : hh < 0.62 ? vec3(0.78, 0.60, 0.46) : hh < 0.86 ? vec3(0.92, 0.80, 0.62) : vec3(0.70, 0.64, 0.62);
			pav = mix(mix(vec3(0.46, 0.29, 0.20), vec3(0.42, 0.50, 0.24), smoothstep(0.45, 0.65, n2)), bn * (0.92 + 0.12 * n2), stone);
		}
		else if (biome == 7) {   // violettes Kopfsteinpflaster, einzelne Steine in Orange und Creme
			vec3 bn = hh < 0.34 ? vec3(0.72, 0.62, 0.84) : hh < 0.66 ? vec3(0.62, 0.54, 0.77) : hh < 0.80 ? vec3(0.97, 0.72, 0.46) : hh < 0.92 ? vec3(0.96, 0.89, 0.80) : vec3(0.80, 0.86, 0.60);
			pav = mix(vec3(0.36, 0.29, 0.44), bn * (0.92 + 0.12 * n2), stone);
		}
		else if (biome == 8) {   // Lebkuchenplatten, die Fugen aus Zuckerguss, hier und da ein Pfefferminz
			vec3 bn = hh < 0.40 ? vec3(0.90, 0.68, 0.45) : hh < 0.75 ? vec3(0.83, 0.59, 0.38) : hh < 0.90 ? vec3(0.95, 0.77, 0.56) : vec3(0.93, 0.50, 0.46);
			pav = mix(vec3(0.99, 0.94, 0.90), bn * (0.93 + 0.12 * n2), stone);
		}
		if (biome != 2) { pav = mix(pav, snc, snow * (0.16 + 0.6 * smoothstep(0.62, 0.8, n2))); }
		else { pav = mix(pav, vec3(0.96, 0.98, 1.0), smoothstep(0.60, 0.78, n2) * 0.75); }
		float aa = fwidth(m) * 0.8 + 0.004;
		if (biome == 0) {   // Das Gras wächst über den Rand, dahinter helle Randsteine
			float wob = (mnoise(p * 2.6) - 0.5) * 0.10 + (mnoise(p * 7.0) - 0.5) * 0.05;
			float me = m + wob;
			vec3 kerb = mix(vec3(0.88, 0.82, 0.70), vec3(0.80, 0.72, 0.60), hash(floor(p * 1.7)));
			col = mix(col, vec3(0.52, 0.52, 0.28), smoothstep(0.38, 0.5, me) * 0.6);
			col = mix(col, kerb, smoothstep(0.5 - aa, 0.5 + aa, me));
			col = mix(col, pav, smoothstep(0.60 - aa, 0.62 + aa, m + wob * 0.25));
		} else {            // Randsteine des Landes, die Landschaft wächst oder weht darüber
			float wide = biome == 4 || biome == 8 ? 0.02 : biome == 5 ? 0.06 : 0.13;
			float wob = (mnoise(p * 2.4) - 0.5) * wide + (mnoise(p * 6.5) - 0.5) * wide * 0.5;
			float me = m + wob;
			float h1 = hash(floor(p * 1.9));
			float cut = smoothstep(0.02, 0.09, abs(fract((p.x + p.y) * 1.35) - 0.5));      // Fugen
			vec3 kerb = biome == 1 ? mix(vec3(0.80, 0.56, 0.36), vec3(0.90, 0.70, 0.47), h1) * mix(0.78, 1.0, cut)          // Sandstein
				: biome == 2 ? mix(vec3(0.55, 0.80, 0.97), vec3(0.88, 0.96, 1.0), smoothstep(0.2, 0.8, n2 + h1 * 0.4))      // Eiskante
				: biome == 3 ? mix(mix(vec3(0.45, 0.46, 0.37), vec3(0.58, 0.57, 0.45), h1), vec3(0.32, 0.50, 0.20), smoothstep(0.35, 0.7, n2)) * mix(0.72, 1.0, cut)   // bemooste Steine
				: biome == 4 ? mix(vec3(1.0, 0.60, 0.78), vec3(1.0, 0.98, 1.0), smoothstep(0.44, 0.56, abs(fract((p.x + p.y) * 0.75) - 0.5) * 2.0))   // Zuckerstange
				: biome == 8 ? mix(vec3(0.92, 0.26, 0.29), vec3(1.0, 0.97, 0.95), smoothstep(0.44, 0.56, abs(fract((p.x + p.y) * 0.75) - 0.5) * 2.0))   // Zuckerstange in Rot und Weiß
				: biome == 7 ? mix(vec3(0.44, 0.35, 0.56), vec3(0.62, 0.52, 0.74), h1) * mix(0.72, 1.0, cut)   // lila Randsteine
				: biome == 6 ? mix(mix(vec3(0.62, 0.42, 0.30), vec3(0.76, 0.56, 0.40), h1), vec3(0.50, 0.56, 0.26), smoothstep(0.45, 0.75, n2)) * mix(0.72, 1.0, cut)   // Findlinge mit Moos
				: mix(vec3(1.0, 0.66, 0.58), vec3(1.0, 0.86, 0.70), h1) * mix(0.84, 1.0, cut);      // Korallenkante
			col = mix(col, col * 0.62, smoothstep(0.40, 0.5, me) * 0.55 * step(float(biome), 3.5));
			col = mix(col, kerb, smoothstep(0.5 - aa, 0.5 + aa, me));
			col = mix(col, pav * 0.80, smoothstep(0.59 - aa, 0.59 + aa, m + wob * 0.25));
			col = mix(col, pav, smoothstep(0.61 - aa, 0.61 + aa, m + wob * 0.25));
		}
		rough = 0.8;
		paved = smoothstep(0.59, 0.63, m);
	}
	if (fo.r > 0.3) {   // Straße mit Bordstein, Mittellinie und Zebrastreifen
		float aa = fwidth(fo.r) * 0.8 + 0.004;
		vec3 tar = mix(vec3(0.50, 0.51, 0.60), vec3(0.56, 0.57, 0.65), n2) + (n3 - 0.5) * 0.03;
		vec3 kb = mix(vec3(0.93, 0.90, 0.84), vec3(0.84, 0.80, 0.74), step(0.5, fract((p.x + p.y) * 0.5)));
		ivec2 ci = ivec2(floor(fc));
		vec2 ff = (fract(fc) - 0.5) * 4.0;
		bool e_ = texelFetch(fore, clamp(ci + ivec2(1, 0), ivec2(0), ivec2(29, 9)), 0).r > 0.5 || ci.x >= 29;
		bool w_ = ci.x > 0 && texelFetch(fore, ci - ivec2(1, 0), 0).r > 0.5;
		bool s_ = ci.y < 9 && texelFetch(fore, ci + ivec2(0, 1), 0).r > 0.5;
		bool n_ = ci.y > 0 && texelFetch(fore, ci - ivec2(0, 1), 0).r > 0.5;
		vec4 ge = ci.x < 29 ? texelFetch(fore, ci + ivec2(1, 0), 0) : vec4(0.0); ge.g *= 1.0 - step(0.5, ge.r);
		vec4 gw = ci.x > 0 ? texelFetch(fore, ci - ivec2(1, 0), 0) : vec4(0.0); gw.g *= 1.0 - step(0.5, gw.r);
		vec4 gs = ci.y < 9 ? texelFetch(fore, ci + ivec2(0, 1), 0) : vec4(0.0); gs.g *= 1.0 - step(0.5, gs.r);
		vec4 gn = ci.y > 0 ? texelFetch(fore, ci - ivec2(0, 1), 0) : vec4(0.0); gn.g *= 1.0 - step(0.5, gn.r);
		int cnt = int(e_) + int(w_) + int(s_) + int(n_);
		vec3 line = vec3(0.98, 0.95, 0.86);
		if (gn.g > 0.5 && gs.g > 0.5) {
			tar = mix(tar, line, step(fract(p.y / 0.9), 0.5) * step(abs(ff.x), 1.35));
		} else if (gw.g > 0.5 && ge.g > 0.5) {
			tar = mix(tar, line, step(fract(p.x / 0.9), 0.5) * step(abs(ff.y), 1.35));
		} else if (cnt < 3 && !ring && !(e_ && s_ && tarmac(ci + ivec2(1, 1))) && !(s_ && w_ && tarmac(ci + ivec2(-1, 1))) && !(w_ && n_ && tarmac(ci + ivec2(-1, -1))) && !(n_ && e_ && tarmac(ci + ivec2(1, -1)))) {
			float dash = 0.0;
			if ((e_ && ff.x > 0.0) || (w_ && ff.x < 0.0)) { dash = max(dash, step(abs(ff.y), 0.075) * step(fract(p.x * 0.5), 0.5)); }
			if ((s_ && ff.y > 0.0) || (n_ && ff.y < 0.0)) { dash = max(dash, step(abs(ff.x), 0.075) * step(fract(p.y * 0.5), 0.5)); }
			tar = mix(tar, line, dash);
		}
		tar = mix(tar, snc, snow * 0.35 * smoothstep(0.55, 0.8, n2));
		col = mix(col, col * 0.86, smoothstep(0.38, 0.5, fo.r));
		col = mix(col, kb, smoothstep(0.5 - aa, 0.5 + aa, fo.r));
		col = mix(col, tar, smoothstep(0.565 - aa, 0.565 + aa, fo.r));
		rough = 0.85;
	}
	if (fore_grid > 0.01 && fc.x > 0.0 && fc.y > 0.0 && fc.x < 30.0 && fc.y < 10.0 && texelFetch(fore, ivec2(fc), 0).a > 0.5) {
		vec2 gg = abs(fract(fc) - 0.5);
		float w = fwidth(fc.x) * 1.2 + 0.008;
		col = mix(col, vec3(1.0), smoothstep(0.5 - w, 0.5 - w * 0.4, max(gg.x, gg.y)) * 0.5 * fore_grid);
	}
	if (grid > 0.01 && t.x > area.x && t.y > area.y && t.x < area.z && t.y < area.w) {
		vec2 gg = abs(fract(t) - 0.5);
		float w = fwidth(t.x) * 1.2 + 0.012;
		float line = smoothstep(0.5 - w, 0.5 - w * 0.4, max(gg.x, gg.y));
		col = mix(col, vec3(1.0), line * 0.42 * grid);
	}
	float away_ = distance(CAMERA_POSITION_WORLD, wp);
	float road_ = smoothstep(0.55, 0.60, fo.r);
	float soil_ = (1.0 - paved) * (1.0 - road_);
	// Gemalte Halme auf der Wiese, Körnung auf Sand, Erde, Stein und Asphalt
	vec4 gr = texture(boden, p / 3.6);
	vec4 gr2 = texture(boden, p.yx / 11.0 + 0.3);
	vec4 st4 = texture(bunt, vec3(p / 3.2, 3.0));
	float lawn = biome == 0 ? soil_ * (1.0 - sand) * (1.0 - snow * 0.9) * (1.0 - max(max(zo.r, zo.b), max(zq.r, max(zq.g, zq.b)))) : 0.0;
	float near_ = smoothstep(70.0, 16.0, away_);
	col = clamp(col, 0.0, 1.0);
	col = mix(col, tint_by(col, mix(0.5, gr.r, 0.45 + 0.55 * near_), 0.95), lawn);
	col = mix(col, tint_by(col, gr2.r, 0.35), lawn);
	col = mix(col, tint_by(col, mix(0.5, bump, smoothstep(0.24, 0.34, bump)), 1.0), paved);
	col = mix(col, col * mix(vec3(0.86, 1.0, 0.98), vec3(1.12, 1.03, 0.80), gr2.g), lawn * 0.8);
	// Gemalter Boden des Landes. Zweimal übereinander in anderer Größe, damit sich nichts sichtbar wiederholt.
	float own = biome > 0 ? soil_ * (1.0 - max(max(max(zo.r, zo.g), max(zo.b, zo.a)), max(zq.r, max(zq.g, zq.b)))) : 0.0;
	vec3 lt = vec3(0.5, 0.0, 0.5);
	if (own > 0.01) {
		float ly = float(biome - 1);
		lt = texture(land, vec3(p / 6.4 + (n1 - 0.5) * 0.10, ly)).rgb;
		float wide_ = texture(land, vec3(p.yx / 23.0 + 0.37, ly)).r;
		float k = lt.b;
		vec3 mc = biome == 1 ? mix(vec3(0.98, 0.80, 0.58), vec3(0.74, 0.44, 0.30), k)
			: biome == 2 ? vec3(1.0)
			: biome == 4 ? mix(vec3(1.0, 0.86, 0.95), vec3(0.96, 0.97, 1.0), k)
			: biome == 5 ? (k < 0.25 ? vec3(1.0, 0.66, 0.60) : k < 0.5 ? vec3(1.0, 0.93, 0.80) : k < 0.75 ? vec3(0.80, 0.70, 0.98) : vec3(1.0, 0.80, 0.46))
			: biome == 7 ? (k < 0.30 ? vec3(0.97, 0.52, 0.18) : k < 0.55 ? vec3(1.0, 0.76, 0.28) : k < 0.80 ? vec3(0.84, 0.32, 0.20) : vec3(0.64, 0.42, 0.80))
			: (k < 0.24 ? vec3(0.95, 0.27, 0.32) : k < 0.46 ? vec3(0.24, 0.72, 0.44) : k < 0.66 ? vec3(1.0, 0.78, 0.24) : k < 0.84 ? vec3(0.42, 0.72, 0.97) : vec3(1.0, 0.56, 0.76));
		float much = biome == 1 ? 0.50 : biome == 2 ? 0.80 : biome == 3 ? 0.62 : biome == 4 ? 0.85 : biome == 6 ? 0.80 : 1.0;
		col = mix(col, clamp(mc, 0.0, 1.0), lt.g * own * leaves * (biome == 4 ? 0.8 : 0.92));
		if (biome == 6) { col = mix(col, turn(col, (k - 0.5) * 0.07) * (0.88 + 0.24 * k), own); }
		lt.r = mix(0.5, lt.r, biome >= 7 ? mix(0.35, 1.0, leaves) : 1.0);
		col = mix(col, tint_by(clamp(col, 0.0, 1.0), lt.r, much), own);
		col = mix(col, tint_by(clamp(col, 0.0, 1.0), wide_, 0.40), own);
	}
	col *= mix(1.0, mix(0.86, 1.10, st4.r), (soil_ - lawn) * (1.0 - own) * 0.8 + paved * 0.55 + road_ * 0.6);
	if (away_ < 60.0 && muster > 0.7) {
		float high = (gr.r * lawn * 0.030 + bump * paved * 0.050 + st4.r * (1.0 - lawn) * 0.010 + (lt.r - 0.5) * own * 0.045);
		NORMAL = normalize(mix(NORMAL, dent(NORMAL, VERTEX, high), smoothstep(60.0, 20.0, away_)));
	}
	vec3 a = pow(clamp(col, 0.0, 1.2), vec3(2.2));
	float net = 0.0;
	if (biome == 5) { net = caustic(p, gtime * 0.45) * smoothstep(150.0, 40.0, away_); a *= vec3(0.92, 1.0, 1.04); }
	float sunny = biome == 5 ? 1.0 : cloud_sun(p, gtime);
	ALBEDO = a * sunny;
	// warmer Lichtschein von Laternen, Buden und Bahnen
#ifdef FINE
	pl.g *= 0.25;      // auf dem PC leuchten die Laternen wirklich (Fine)
#endif
	EMISSION = a * vec3(1.0, 0.72, 0.42) * pl.g * night * 2.4 + pow(neon, vec3(2.2)) * (0.35 + night);
	vec3 up_ = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	SKYLIGHT(a, around(up_, night) * AMB * mix(1.0, 0.92, night) * mix(1.0, sunny, 0.4));
	// Steine sind leicht poliert, der Himmel liegt als Schimmer darauf
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float gloss = paved * smoothstep(0.35, 0.9, bump) * (0.5 + 0.5 * hh_) + road_ * 0.15;
	vec3 rw = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	if (gloss > 0.01) { EMISSION += mirror(rw, 0.55, night) * (0.02 + 0.30 * pow(1.0 - nv, 5.0)) * gloss; }
	EMISSION += vec3(0.62, 0.92, 0.90) * net * 0.60 * (1.0 - night * 0.75);
	ROUGHNESS = mix(0.95, 0.50, gloss);
	SPECULAR = 0.08 + 0.35 * gloss;
	BACKLIGHT = vec3(0.0);
}

#include "res://shaders/licht.gdshaderinc"
