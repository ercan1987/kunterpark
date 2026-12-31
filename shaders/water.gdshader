shader_type spatial;
render_mode specular_schlick_ggx, diffuse_lambert;
global uniform float gtime;
global uniform float night;
varying vec3 wp;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
uniform vec3 isle = vec3(21.0, 17.0, -6.0);
uniform int biome = 0;
#include "res://shaders/deep.gdshaderinc"
#include "res://shaders/glanz.gdshaderinc"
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
	float t = gtime * 0.5;
	float e = -edge(p) + (noise(p * 0.3 + t * 0.3) - 0.5) * 2.0;
	float eye_ = distance(CAMERA_POSITION_WORLD, wp);
	// drei Tiefen mit weichen Übergängen: helles Türkis am Strand, dann Lagune, dann offenes Meer
	vec3 col = mix(vec3(0.62, 0.95, 0.88), vec3(0.22, 0.82, 0.86), smoothstep(-3.0, 9.0, e));
	col = mix(col, vec3(0.09, 0.60, 0.84), smoothstep(8.0, 34.0, e));
	col = mix(col, vec3(0.07, 0.43, 0.76), smoothstep(36.0, 150.0, e));
	float w = noise(p * 0.35 + vec2(t, t * 0.6)) + noise(p * 0.8 - vec2(t * 0.8, t * 0.3)) * 0.5;
	// Lichtnetz im flachen Wasser, weiter draußen lange Dünung
	float net = caustic(p * 0.8 + w * 0.8, gtime * 0.30);
	col += vec3(0.30, 0.34, 0.28) * net * smoothstep(26.0, 2.0, e) * smoothstep(170.0, 40.0, eye_);
	col *= 0.95 + 0.10 * smoothstep(0.5, 1.1, w);
	// Schaum: Wellen rollen auf den Strand zu und reißen auf
	float torn = noise(p * 1.3 + t * 0.2) * 0.6 + noise(p * 3.1 - t * 0.3) * 0.4;
	float band = fract(e * 0.13 + t * 0.30);
	float foam = smoothstep(0.70, 0.96, band) * smoothstep(12.0, 1.0, e) * step(-8.0, e) * smoothstep(0.38, 0.62, torn);
	foam = max(foam, smoothstep(0.6, -1.6, e + torn * 2.2 - 1.0 + 0.7 * sin(t * 1.4 + p.x * 0.05)) * 0.9);
	col = mix(col, vec3(1.0), foam * 0.9);
	float dry = 0.0;
	if (biome == 1) {   // Sandmeer bis zum Horizont, im Süden fließt ein breiter Strom
		col = mix(col, vec3(0.22, 0.78, 0.74), 0.45);
		float bank = p.y + 5.0 * noise(p * 0.03) + 4.0 * sin(p.x * 0.03);
		dry = 1.0 - smoothstep(74.0, 80.0, bank) * smoothstep(182.0, 172.0, bank);
		float rr = sin(p.x * 0.34 + p.y * 0.95 + noise(p * 0.05) * 9.0) * 0.5 + 0.5;
		vec3 sa = mix(vec3(0.80, 0.55, 0.33), vec3(0.97, 0.80, 0.53), smoothstep(0.1, 0.9, rr * 0.45 + noise(p * 0.035) * 0.65));
		vec3 green = mix(vec3(0.45, 0.62, 0.28), vec3(0.62, 0.72, 0.36), noise(p * 0.4));
		sa = mix(sa, green, smoothstep(0.75, 0.99, 1.0 - abs(dry - 0.75) * 1.6) * step(0.4, dry) * 0.7);
		col = mix(col, sa, dry);
	}
	else if (biome == 2) {   // Eismeer mit Schollen
		col = mix(col, vec3(0.42, 0.70, 0.88), 0.5);
		float ic = noise(p * 0.16 + vec2(t * 0.04, 0.0)) * 0.7 + noise(p * 0.5) * 0.3;
		// fast geschlossenes Packeis mit dunklen Rinnen, im Süden bleibt die Fahrrinne der Fähre offen
		vec2 gc = p * 0.085 + vec2(noise(p * 0.03) * 1.5);
		float d1 = 9.0; float d2 = 9.0;
		for (int j = -1; j <= 1; j++) { for (int i = -1; i <= 1; i++) {
			vec2 c = floor(gc) + vec2(float(i), float(j));
			float dd = length(c + vec2(hash(c), hash(c + 7.7)) - gc);
			if (dd < d1) { d2 = d1; d1 = dd; } else if (dd < d2) { d2 = dd; }
		} }
		float gap = d2 - d1;
		float open_ = smoothstep(16.0, 4.0, abs(p.y - 107.0 - abs(p.x) * 0.10)) ;
		col = mix(vec3(0.12, 0.42, 0.66), col, 0.35);
		vec3 floe_ = mix(vec3(0.84, 0.93, 1.0), vec3(0.98, 1.0, 1.0), noise(p * 0.12) );
		col = mix(col, vec3(0.45, 0.80, 0.95), smoothstep(0.02, 0.07, gap) * (1.0 - open_));
		col = mix(col, floe_, smoothstep(0.08, 0.12, gap) * (1.0 - open_));
	} else if (biome == 3) {   // breiter Urwaldstrom
		col = mix(vec3(0.42, 0.62, 0.42), vec3(0.13, 0.47, 0.42), smoothstep(-2.0, 18.0, e));
		col += smoothstep(0.98, 1.12, w) * 0.10;
		col = mix(col, vec3(0.75, 0.90, 0.72), foam * 0.5);
	}
	else if (biome == 4) {   // Wolkenmeer
		float cl = noise(p * 0.05 + t * 0.03) * 0.5 + noise(p * 0.16 - t * 0.05) * 0.32 + noise(p * 0.5 + t * 0.06) * 0.18;
		col = mix(vec3(0.62, 0.68, 0.97), vec3(1.0, 0.90, 0.97), smoothstep(0.32, 0.66, cl));
		col = mix(col, vec3(1.0, 0.78, 0.86), smoothstep(0.55, 0.8, noise(p * 0.018 + 4.0)) * 0.5);
	}
	if (biome == 6) {   // warme Lagune: am Ufer Mineralringe wie an einer heißen Quelle, weiter draußen türkisgrün
		vec3 sea = mix(vec3(0.36, 0.80, 0.70), vec3(0.10, 0.48, 0.56), smoothstep(6.0, 60.0, e));
		vec3 rim = mix(vec3(0.92, 0.48, 0.20), vec3(0.98, 0.80, 0.36), smoothstep(-3.0, 2.0, e));
		rim = mix(rim, vec3(0.56, 0.86, 0.60), smoothstep(2.0, 6.0, e));
		col = mix(rim, sea, smoothstep(4.0, 11.0, e)) + smoothstep(0.98, 1.12, w) * 0.10 * smoothstep(260.0, 60.0, length(p));
		col = mix(col, vec3(1.0, 0.96, 0.84), foam * 0.45);
	}
	if (biome == 7) {   // Zaubersee: am Ufer schleimgrün, weiter draußen violett, mit goldenem Mondschimmer
		vec3 sea = mix(vec3(0.44, 0.36, 0.78), vec3(0.26, 0.22, 0.56), smoothstep(6.0, 70.0, e));
		vec3 rim = mix(vec3(0.70, 0.90, 0.36), vec3(0.46, 0.66, 0.52), smoothstep(-2.0, 5.0, e));
		col = mix(rim, sea, smoothstep(2.0, 12.0, e)) + vec3(1.0, 0.74, 0.44) * smoothstep(0.98, 1.12, w) * 0.16 * smoothstep(300.0, 60.0, length(p));
		col = mix(col, vec3(0.90, 0.96, 0.70), foam * 0.4);
	}
	if (biome == 8) {   // Weihnachtssee: am Ufer ein Rand aus Zuckerguss, weiter draußen tannengrün mit goldenen Lichtern
		vec3 sea = mix(vec3(0.32, 0.72, 0.70), vec3(0.14, 0.44, 0.54), smoothstep(6.0, 70.0, e));
		vec3 rim = mix(vec3(1.0, 0.93, 0.92), vec3(0.62, 0.88, 0.84), smoothstep(-2.0, 4.0, e));
		col = mix(rim, sea, smoothstep(2.0, 12.0, e)) + vec3(1.0, 0.80, 0.46) * smoothstep(0.98, 1.12, w) * 0.20 * smoothstep(300.0, 60.0, length(p));
		col = mix(col, vec3(1.0, 0.97, 0.95), foam * 0.7);
	}
	if (biome == 5) {   // unter Wasser gibt es keine Wasserfläche: Der Grund fällt ab und wird blau
		col = mix(vec3(0.60, 0.76, 0.74), vec3(0.24, 0.55, 0.72), smoothstep(-6.0, 34.0, e));
		col = mix(col, vec3(0.13, 0.38, 0.62), smoothstep(30.0, 120.0, e));
		col += (noise(p * 0.2) - 0.5) * 0.06 + vec3(0.10, 0.16, 0.15) * caustic(p, gtime * 0.45) * smoothstep(110.0, 30.0, e);
	}
	vec3 a_ = pow(max(col, 0.0), vec3(2.2));
	float still = biome == 4 || biome == 5 ? 1.0 : dry;
	float calm = smoothstep(20.0, 260.0, eye_);
	vec3 nw = normalize(vec3((noise(p * 1.1 + t) - 0.5) * 0.30 + (noise(p * 2.9 - t * 1.6) - 0.5) * 0.16, mix(1.0, 3.0, calm), (noise(p * 1.1 - t + 5.0) - 0.5) * 0.30 + (noise(p * 2.9 + t * 1.3 + 9.0) - 0.5) * 0.16));
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
	vec3 view_ = normalize(wp - CAMERA_POSITION_WORLD);
	float fres = 0.03 + 0.62 * pow(1.0 - clamp(dot(-view_, nw), 0.0, 1.0), 4.0);
	vec3 r_ = reflect(view_, nw);
	r_.y = abs(r_.y);
	ALBEDO = a_ * 0.72;
	EMISSION = a_ * around(vec3(0.0, 1.0, 0.0), night) * 0.62 * mix(1.0, 0.92, night);
	EMISSION += mirror(r_, 0.25, night) * fres * (1.0 - still) * 0.85;
	ROUGHNESS = mix(0.16, 1.0, still);
	SPECULAR = 0.75 * (1.0 - still);
	BACKLIGHT = vec3(0.0);
}

#include "res://shaders/licht.gdshaderinc"
