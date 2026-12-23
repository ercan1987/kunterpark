shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled;
// Wiese, Strand und Wege. Die Wege kommen aus einer kleinen Karte (1 Pixel = 1 Kachel).
global uniform float night;
uniform sampler2D paths : filter_linear, repeat_disable;
uniform float grid = 0.0;
uniform vec4 area = vec4(0.0, 0.0, 40.0, 40.0);   // bebaubare Kacheln
uniform vec2 side = vec2(0.0);   // Wege zur Schwebebahn (x) und zum Bus (y)
varying vec3 wp;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
uniform vec3 isle = vec3(21.0, 17.0, -6.0);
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
	vec2 off = (vec2(hash(gc + 3.1), hash(gc + 9.7)) - 0.5) * 0.6;
	float d = length((gf - off) * vec2(1.0, 0.75));
	if (h > 0.72) { col = mix(col, vec3(0.36, 0.70, 0.30), smoothstep(0.13, 0.08, d) * 0.55); }
	else if (h < 0.035) {
		col = mix(col, h < 0.018 ? vec3(1.0) : vec3(1.0, 0.72, 0.85), smoothstep(0.11, 0.08, d));
		col = mix(col, vec3(1.0, 0.85, 0.25), smoothstep(0.045, 0.03, d));
	}
	// Hügel oben heller
	col = mix(col, vec3(0.70, 0.92, 0.45), clamp(wp.y * 0.07, 0.0, 0.5));
	// Strand
	float e = edge(p);
	float sand = smoothstep(9.0, 6.5, e + n2 * 2.5 - max(wp.y, 0.0) * 2.0);
	vec3 sc = mix(vec3(0.99, 0.89, 0.66), vec3(0.95, 0.82, 0.57), n2) + (n3 - 0.5) * 0.03;
	sc = mix(sc, vec3(0.80, 0.68, 0.48), smoothstep(-0.55, -0.95, wp.y));
	col = mix(col, sc, sand);

	// Wege
	vec2 t = p / 2.0 + 20.0;
	vec2 uv = (t + vec2(16.0, 32.0)) / 72.0;
	float inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.017);
	vec2 pl = texture(paths, uv).rg * inside;
	float m = pl.r;
	// Zubringer vom Steg zum Tor
	float lane = smoothstep(3.0, 1.0, abs(p.x)) * step(39.4, p.y) * step(p.y, 60.0);
	m = max(m, lane);
	float cross_ = smoothstep(1.5, 0.6, abs(p.y - 46.9)) * step(abs(p.x), 9.6);
	m = max(m, cross_ * (p.x < 0.0 ? side.x : side.y));
	float rough = 0.95;
	if (m > 0.3) {
		float shade = smoothstep(0.3, 0.49, m);
		col *= mix(1.0, 0.72, shade);
		// Pflaster: versetzte runde Steine
		vec2 q = p * vec2(1.0, 1.0) * 1.0;
		q.x += mod(floor(q.y), 2.0) * 0.5;
		vec2 ci = floor(q); vec2 cf = abs(fract(q) - 0.5);
		float r = length(max(cf - 0.27, 0.0)) - 0.17;
		float stone = smoothstep(0.045, 0.0, r);
		float hh = hash(ci + 1.7);
		vec3 s1 = mix(vec3(1.0, 0.90, 0.72), vec3(1.0, 0.80, 0.62), hh);
		if (hh > 0.86) { s1 = vec3(1.0, 0.72, 0.62); }
		if (hh < 0.10) { s1 = vec3(0.72, 0.89, 0.92); }
		vec3 pav = mix(vec3(0.86, 0.72, 0.56), s1, stone);
		pav += smoothstep(-0.12, 0.02, r) * stone * 0.03;
		float aa = fwidth(m) * 0.8 + 0.004;
		col = mix(col, vec3(1.0, 0.97, 0.90), smoothstep(0.5 - aa, 0.5 + aa, m));
		col = mix(col, vec3(0.80, 0.66, 0.52), smoothstep(0.585 - aa, 0.585 + aa, m) * 0.8);
		col = mix(col, pav, smoothstep(0.61 - aa, 0.61 + aa, m));
		rough = 0.8;
	}
	if (grid > 0.01 && t.x > area.x && t.y > area.y && t.x < area.z && t.y < area.w) {
		vec2 gg = abs(fract(t) - 0.5);
		float w = fwidth(t.x) * 1.2 + 0.012;
		float line = smoothstep(0.5 - w, 0.5 - w * 0.4, max(gg.x, gg.y));
		col = mix(col, vec3(1.0), line * 0.42 * grid);
	}
	ALBEDO = pow(col, vec3(2.2));
	// warmer Lichtschein von Laternen, Buden und Bahnen
	EMISSION = ALBEDO * vec3(1.0, 0.72, 0.42) * pl.g * night * 1.5;
	ROUGHNESS = rough;
}
