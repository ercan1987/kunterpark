shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled, blend_mix;
// Nebelschwaden und Schneefahnen: breite weiche Tücher, zur Kamera gedreht. CUSTOM.x Takt, y Tempo, z Weg
global uniform float gtime;
global uniform float night;
uniform vec3 tint : source_color = vec3(0.9, 1.0, 0.92);
uniform float strength = 0.4;
varying float k;
varying float seed;
float h1(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float ns(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	seed = INSTANCE_CUSTOM.x * 37.0;
	float u = fract(gtime * INSTANCE_CUSTOM.y + INSTANCE_CUSTOM.x);
	vec3 o = MODEL_MATRIX[3].xyz + vec3((u - 0.5) * INSTANCE_CUSTOM.z, 0.0, 0.0);
	vec4 c = VIEW_MATRIX * vec4(o, 1.0);
	float w = length(MODEL_MATRIX[0].xyz);
	float h = length(MODEL_MATRIX[1].xyz);
	k = smoothstep(0.0, 0.15, u) * smoothstep(1.0, 0.85, u) * smoothstep(10.0, 34.0, -c.z);
	vec3 up = normalize(mix((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, vec3(0.0, 1.0, 0.0), 0.3));
	POSITION = PROJECTION_MATRIX * (c + vec4(VERTEX.x * w, 0.0, 0.0, 0.0) + vec4(up * VERTEX.y * h, 0.0));
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = 1.0 - smoothstep(0.15, 1.0, length(p));
	float n = ns(UV * vec2(5.0, 2.4) + vec2(gtime * 0.06, seed)) * 0.65 + ns(UV * vec2(11.0, 5.0) - vec2(gtime * 0.09, seed)) * 0.35;
	ALBEDO = tint * mix(1.0, 0.35, night);
	ALPHA = r * smoothstep(0.22, 0.75, n) * strength * k;
}
