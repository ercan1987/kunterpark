shader_type sky;
global uniform float night;
#include "res://shaders/deep.gdshaderinc"
uniform vec3 top : source_color = vec3(0.25, 0.62, 0.98);
uniform int biome = 0;           // 1 Wüste, 2 Schnee, 3 Dschungel, 4 Wolken
uniform vec3 horizon : source_color = vec3(0.80, 0.94, 1.0);
uniform vec3 sun_dir = vec3(0.3, 0.6, 0.4);
uniform vec3 sun_col : source_color = vec3(1.0, 0.92, 0.7);
float hash(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
global uniform sampler2D rausch : repeat_enable, filter_linear;
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return textureLod(rausch, (i + f + 0.5) / 128.0, 0.0).r;
}
global uniform sampler2D wolken : repeat_enable, filter_linear_mipmap;      // gemalte Haufenwolken: r Deckung, g Licht
float puff(vec2 p) { return n2(p) * 0.52 + n2(p * 2.1 + 3.0) * 0.28 + n2(p * 4.3 + 7.0) * 0.14 + n2(p * 9.0) * 0.06; }
// eine Reihe Wolken rund um den Horizont: wie oft herum, wie hoch der Fuß liegt, wie schnell sie zieht
vec4 row(vec3 d, float n, float low, float shift, vec3 belly, vec3 lit) {
	float az = atan(d.x, d.z) / 6.28318;
	float el = asin(clamp(d.y, 0.0, 1.0)) / 6.28318;
	vec2 uv = vec2(az * n + shift, 0.74 - (el - low) * n * 2.0);
	vec2 t = textureLod(wolken, uv, n > 6.0 ? 1.0 : 0.0).rg * step(0.02, uv.y) * step(uv.y, 0.98);
	return vec4(mix(belly, lit, smoothstep(0.24, 0.96, t.g)), t.r);
}
void sky() {
	float h = clamp(EYEDIR.y, 0.0, 1.0);
	vec3 c = mix(horizon, top, pow(h, 0.42));
	float s = max(dot(EYEDIR, normalize(sun_dir)), 0.0);
	if (h > 0.005 && deep < 0.5) {   // gemalte Haufenwolken, hinten klein und blass, vorn groß
		vec3 belly = mix(top, vec3(0.62, 0.68, 0.92), 0.62) * 0.90;
		if (biome == 4 || biome >= 7) { belly = mix(belly, horizon * vec3(0.86, 0.74, 0.92), 0.55); }      // Zuckerwolken
		vec3 lit = mix(vec3(1.0), horizon, 0.15) * 0.93;
		float day = 1.0 - night * 0.78;
		vec4 w = row(EYEDIR, 9.0, 0.004, TIME * 0.0006, mix(belly, horizon, 0.45), mix(lit, horizon, 0.25));
		c = mix(c, w.rgb, w.a * 0.90 * day);
		w = row(EYEDIR, 5.0, 0.034, 0.37 + TIME * 0.0009, belly, lit);
		c = mix(c, w.rgb, w.a * 0.97 * day);
	}
	if (biome == 1) {   // Glutsonne und staubiger Horizont
		c = mix(c, mix(horizon, vec3(1.0, 0.80, 0.52), 0.55), smoothstep(0.40, 0.0, h) * 0.75 * (1.0 - night * 0.8));
		c += sun_col * (pow(s, 40.0) * 0.45 + smoothstep(0.9930, 0.9950, s) * 0.9) * (1.0 - night * 0.7);
	}
	if (biome == 4 && h > 0.01) {   // Zuckerhimmel: zarte Regenbogenbänder und Sterne auch am Tag
		float q = EYEDIR.x * 1.5 + EYEDIR.z * 0.8 + h * 2.2 + 0.25 * sin(EYEDIR.x * 5.0);
		vec3 rb = 0.5 + 0.5 * cos(6.283 * (q * 0.55 + vec3(0.0, 0.33, 0.67)));
		c = mix(c, c * 0.72 + rb * 0.42, 0.30 * smoothstep(0.02, 0.3, h) * (1.0 - night * 0.5));
		vec3 e = EYEDIR * 46.0; vec3 i = floor(e); float st = hash(i);
		vec2 f = fract(e.xy) - 0.5;
		c += vec3(1.0, 0.95, 0.75) * step(0.972, st) * smoothstep(0.30, 0.0, length(fract(e) - 0.5)) * (0.55 + 0.45 * sin(TIME * 1.6 + st * 900.0)) * 0.8;
	}
	if (biome == 2 && h > 0.02) {   // Polarlicht: nachts kräftig, am Tag ein Hauch
		vec2 q = EYEDIR.xz / (h + 0.35);
		float bend = sin(q.x * 1.6 + TIME * 0.05) * 0.5 + n2(vec2(q.x * 1.2, TIME * 0.05)) * 0.9;
		float band = exp(-pow((q.y + 0.75 - bend * 0.55) * 2.6, 2.0)) + 0.7 * exp(-pow((q.y + 1.55 - bend * 0.7) * 3.0, 2.0));
		float curt = 0.55 + 0.45 * n2(vec2(q.x * 14.0 + TIME * 0.25, 2.0));
		vec3 au = mix(vec3(0.20, 1.0, 0.62), vec3(0.62, 0.36, 1.0), clamp(h * 1.6 - 0.15 + 0.3 * sin(q.x * 2.0), 0.0, 1.0));
		c += au * band * curt * smoothstep(0.03, 0.22, h) * mix(0.20, 0.95, night);
	}
	if (biome == 6) {   // Vulkanluft: aprikosenfarbene Schleier, Glutschein im Norden
		float hz = puff(EYEDIR.xz / (h + 0.24) * 0.5 + 9.0);
		c = mix(c, mix(horizon, vec3(1.0, 0.80, 0.56), 0.5), (0.25 + 0.55 * hz) * smoothstep(0.65, 0.02, h) * (1.0 - night * 0.75));
		c += vec3(1.0, 0.34, 0.10) * pow(max(0.0, -EYEDIR.z), 5.0) * smoothstep(0.42, 0.0, h) * mix(0.16, 0.42, night);
	}
	if (biome == 7) {   // Halloween: lila Schleierwolken mit orangem Rand, erste Sterne schon am Tag
		vec2 q = EYEDIR.xz / (h + 0.26);
		float hz = puff(q * vec2(0.35, 0.8) + 5.0);
		c = mix(c, mix(vec3(0.72, 0.50, 0.86), vec3(1.0, 0.68, 0.42), smoothstep(0.35, 0.02, h)), 0.60 * smoothstep(0.35, 0.8, hz) * smoothstep(0.02, 0.10, h) * (1.0 - night * 0.6));
		c = mix(c, horizon, 0.45 * smoothstep(0.30, 0.0, h) * (1.0 - night * 0.7));
		vec3 sq = EYEDIR * 60.0; float st = hash(floor(sq));
		c += vec3(1.0, 0.92, 0.70) * step(0.988, st) * smoothstep(0.34, 0.06, length(fract(sq) - 0.5)) * smoothstep(0.18, 0.5, h) * (0.45 + 0.35 * sin(TIME * 2.0 + st * 900.0));
	}
	if (biome == 8) {   // Weihnachten: rosa Zuckerwolken, goldener Horizont, funkelnde Sterne schon am Tag
		vec2 q = EYEDIR.xz / (h + 0.28);
		float hz = puff(q * vec2(0.4, 0.8) + 11.0);
		c = mix(c, mix(vec3(1.0, 0.86, 0.90), vec3(1.0, 0.80, 0.62), smoothstep(0.32, 0.02, h)), 0.65 * smoothstep(0.38, 0.78, hz) * smoothstep(0.02, 0.10, h) * (1.0 - night * 0.65));
		c = mix(c, mix(horizon, vec3(1.0, 0.84, 0.58), 0.45), 0.55 * smoothstep(0.26, 0.0, h) * (1.0 - night * 0.7));
		vec3 sq = EYEDIR * 52.0; float st = hash(floor(sq)); vec3 sf = abs(fract(sq) - 0.5);
		float tw = max(smoothstep(0.30, 0.02, length(sf)), 0.0);
		c += vec3(1.0, 0.94, 0.72) * step(0.990, st) * tw * smoothstep(0.16, 0.45, h) * (0.55 + 0.45 * sin(TIME * 1.6 + st * 900.0));
	}
	if (biome == 3) {   // feuchter Dunst, der zum Horizont hin golden wird
		float hz = puff(EYEDIR.xz / (h + 0.30) * 0.6 + 3.0);
		c = mix(c, mix(horizon, vec3(1.0, 0.98, 0.84), 0.4), (0.30 + 0.5 * hz) * smoothstep(0.75, 0.05, h) * (1.0 - night * 0.75));
	}
	if (biome > 0) { c *= mix(biome == 3 ? 0.96 : 0.80, 1.0, smoothstep(0.0, 0.07, h)); }   // Dunst am Horizont, damit Meer und Himmel weich ineinander laufen
	if (biome == 0) { c = mix(horizon * 1.02, c, smoothstep(-0.01, 0.16, h)); }
	c += sun_col * (pow(s, 6.0) * 0.16 + smoothstep(0.9975, 0.9985, s) * 1.2);
	if (night > 0.2 && h > 0.02) {
		vec3 q = EYEDIR * 90.0; vec3 i = floor(q);
		float st = hash(i);
		float d = length(fract(q) - 0.5);
		c += step(0.985, st) * smoothstep(0.35, 0.05, d) * (night - 0.2) * (0.6 + 0.4 * sin(TIME * 2.0 + st * 900.0));
	}
	if (deep > 0.5) {   // von unten gegen die Wasseroberfläche geschaut
		float hh = clamp(EYEDIR.y, 0.0, 1.0);
		c = mix(horizon, top, pow(hh, 0.55));
		vec2 q = EYEDIR.xz / (hh + 0.22) * 9.0;
		float net = caustic(q, TIME * 0.35) * smoothstep(0.10, 0.55, hh);
		c += vec3(0.75, 0.95, 0.95) * net * 0.55 * (1.0 - night * 0.8);
		c += sun_col * (pow(s, 9.0) * 0.42 + pow(s, 40.0) * 0.55) * (1.0 - night * 0.6);
	}
	COLOR = c * (1.0 + 0.30 * (1.0 - night));
}
