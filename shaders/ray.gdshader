shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Sonnenstrahlen, die schräg durchs Wasser fallen
global uniform float gtime;
global uniform float night;
varying float k;
uniform vec3 tint : source_color = vec3(0.70, 0.95, 1.0);
void vertex() {
	k = 0.55 + 0.45 * sin(gtime * 0.35 + MODEL_MATRIX[3].x * 0.7 + MODEL_MATRIX[3].z);
	vec3 o = MODEL_MATRIX[3].xyz;                 // dreht sich nur um die Hochachse zur Kamera
	vec3 d = normalize(vec3(CAMERA_POSITION_WORLD.x - o.x, 0.0, CAMERA_POSITION_WORLD.z - o.z));
	vec3 s = normalize(cross(vec3(0.0, 1.0, 0.0), d));
	float w = length(MODEL_MATRIX[0].xyz);
	float h = length(MODEL_MATRIX[1].xyz);
	vec3 p = o + s * VERTEX.x * w * (1.0 - UV.y * -0.35) + vec3(0.32, 1.0, -0.18) * (VERTEX.y + 0.5) * h;
	k *= smoothstep(14.0, 34.0, distance(CAMERA_POSITION_WORLD, o));
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
}
void fragment() {
	float x = abs(UV.x * 2.0 - 1.0);
	float a = (1.0 - smoothstep(0.0, 1.0, x)) * smoothstep(1.0, 0.45, UV.y) * smoothstep(0.0, 0.12, UV.y);
	ALBEDO = tint;
	ALPHA = a * k * 0.17 * (1.0 - night * 0.7);
}
