shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled, cull_disabled;
// Wasserfall: UV.x quer, UV.y von oben (0) nach unten (1). icy = gefroren
global uniform float gtime;
global uniform float night;
uniform vec3 low : source_color = vec3(0.35, 0.80, 0.82);
uniform vec3 high : source_color = vec3(0.92, 1.0, 1.0);
uniform float speed = 1.0;
uniform float glows = 0.0;     // Lava leuchtet auch nachts
float h1(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float ns(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	float t = gtime * speed;
	float s = ns(vec2(UV.x * 16.0, UV.y * 3.0 - t * 1.6)) * 0.6 + ns(vec2(UV.x * 34.0, UV.y * 7.0 - t * 2.6)) * 0.4;
	float foam = smoothstep(0.45, 0.72, s + smoothstep(0.75, 1.0, UV.y) * 0.45 + smoothstep(0.08, 0.0, UV.y) * 0.2);
	vec3 c = pow(mix(low, high, foam), vec3(1.0));
	float side = smoothstep(0.0, 0.10, UV.x) * smoothstep(1.0, 0.90, UV.x);
	if (side + ns(vec2(UV.x * 9.0, UV.y * 12.0 - t * 2.0)) * 0.6 < 0.42) { discard; }
	ALBEDO = c * 1.3;
	EMISSION = c * 0.42 * mix(1.0 - night * 0.75, 1.9, glows);
	ROUGHNESS = 0.8;
}
