shader_type sky;
global uniform float night;
#include "res://shaders/deep.gdshaderinc"
uniform vec3 top : source_color = vec3(0.25, 0.62, 0.98);
uniform vec3 horizon : source_color = vec3(0.80, 0.94, 1.0);
uniform vec3 sun_dir = vec3(0.3, 0.6, 0.4);
uniform vec3 sun_col : source_color = vec3(1.0, 0.92, 0.7);
float hash(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(vec3(i, 1.0)), hash(vec3(i + vec2(1, 0), 1.0)), f.x), mix(hash(vec3(i + vec2(0, 1), 1.0)), hash(vec3(i + vec2(1, 1), 1.0)), f.x), f.y);
}
float puff(vec2 p) { return n2(p) * 0.52 + n2(p * 2.1 + 3.0) * 0.28 + n2(p * 4.3 + 7.0) * 0.14 + n2(p * 9.0) * 0.06; }
void sky() {
	float h = clamp(EYEDIR.y, 0.0, 1.0);
	vec3 c = mix(horizon, top, pow(h, 0.42));
	float s = max(dot(EYEDIR, normalize(sun_dir)), 0.0);
	if (h > 0.005) {   // gemalte Wolken mit warmem Licht oben und kühlem Bauch
		vec2 q = EYEDIR.xz / (h + 0.16) * 0.85;
		float a = puff(q);
		float b = puff(q + vec2(0.10, 0.16));
		float m = smoothstep(0.52, 0.68, a) * smoothstep(0.03, 0.20, h);
		vec3 cl = mix(mix(top, vec3(1.0), 0.74), mix(vec3(1.0), sun_col, 0.25) * 1.2, smoothstep(-0.10, 0.12, a - b + 0.03));
		c = mix(c, cl, m * 0.88 * (1.0 - night * 0.8));
	}
	c *= mix(0.80, 1.0, smoothstep(0.0, 0.07, h));   // Dunst am Horizont, damit Meer und Himmel weich ineinander laufen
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
