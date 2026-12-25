shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled, cull_disabled;
// Grashalme und Wiesenblumen: gleiche Farbe wie der Boden, oben heller, im Wind.
#include "res://shaders/meadow.gdshaderinc"
global uniform float night;
global uniform float gtime;
varying vec3 tint;
varying vec2 root;
void vertex() {
	root = MODEL_MATRIX[3].xz;
	vec2 at = root + VERTEX.xz * 0.6;
	vec3 g = meadow_col(at);
	float h = UV.y;                       // 0 unten, 1 oben
	float gust = sin(gtime * 1.3 + root.x * 0.25 + root.y * 0.18) * 0.6 + sin(gtime * 2.7 + root.x * 0.9) * 0.25;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w.x += (gust + 0.35) * 0.075 * h * h;
	w.z += gust * 0.04 * h * h;
	// in der Ferne sinken die Halme in den Boden
	float far = smoothstep(62.0, 42.0, distance(CAMERA_POSITION_WORLD, MODEL_MATRIX[3].xyz));
	w.y *= far;
	tint = COLOR.a > 0.5 ? COLOR.rgb : mix(g * 0.93, mix(g, vec3(0.86, 0.87, 0.56), 0.42), h);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	if (far < 0.02) { POSITION = vec4(2.0, 2.0, 2.0, 1.0); }
}
void fragment() {
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 a = pow(tint, vec3(2.2)) * cloud_sun(root, gtime);
	ALBEDO = a * 1.6;
	ROUGHNESS = 0.6;
	EMISSION = a * vec3(0.50, 0.58, 0.70) * 1.6 * (1.0 - night * 0.75);
}
