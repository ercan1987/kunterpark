shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, cull_disabled;
// Grashalme und Wiesenblumen: gleiche Farbe wie der Boden, oben heller, im Wind.
#include "res://shaders/meadow.gdshaderinc"
#include "res://shaders/glanz.gdshaderinc"
global uniform float night;
global uniform float gtime;
global uniform float spring;
global uniform float autumn;
global uniform float snow;
global uniform float deep;
varying vec3 tint;
varying vec2 root;
varying float tip;
void vertex() {
	root = MODEL_MATRIX[3].xz;
	vec2 at = root + VERTEX.xz * 0.6;
	vec3 g = meadow_col(at);
	float n = mnoise(at * 0.3);
	g = mix(g, mix(vec3(0.66, 0.60, 0.34), vec3(0.82, 0.70, 0.42), n), autumn);
	g = mix(g, mix(g, vec3(0.72, 0.80, 0.50), 0.45), spring);
	g = mix(g, vec3(0.70, 0.74, 0.70), snow * 0.7);
	if (deep > 0.5) { g = mix(vec3(0.30, 0.62, 0.50), vec3(0.48, 0.78, 0.60), n); }
	tip = UV.y;
	float h = UV.y;                       // 0 unten, 1 oben
	float gust = sin(gtime * 1.3 + root.x * 0.25 + root.y * 0.18) * 0.6 + sin(gtime * 2.7 + root.x * 0.9) * 0.25;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	gust *= 1.0 + 1.6 * deep;
	w.x += (gust + 0.35) * 0.075 * h * h;
	w.z += gust * 0.04 * h * h;
	// in der Ferne sinken die Halme in den Boden
	float far = smoothstep(62.0, 42.0, distance(CAMERA_POSITION_WORLD, MODEL_MATRIX[3].xyz));
	w.y *= far * (1.0 - snow * (COLOR.a > 0.5 ? 1.0 : 0.55));
	tint = COLOR.a > 0.5 ? mix(COLOR.rgb, COLOR.rgb * vec3(1.0, 0.80, 0.86), spring * step(0.5, fract(root.x * 3.7))) : mix(g * 0.93, mix(g, mix(vec3(0.86, 0.87, 0.56), vec3(0.90, 0.94, 0.98), snow), 0.42 + 0.3 * snow), h);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	if (far < 0.02 || (COLOR.a > 0.5 && snow > 0.6)) { POSITION = vec4(2.0, 2.0, 2.0, 1.0); }
}
void fragment() {
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 a = pow(max(tint, 0.0), vec3(2.2)) * mix(0.72, 1.18, clamp(tip, 0.0, 1.0));
	float sunny = cloud_sun(root, gtime);
	ALBEDO = a * sunny;
	ROUGHNESS = 0.7;
	SPECULAR = 0.05;
	SKYLIGHT(a, around(vec3(0.0, 1.0, 0.0), night) * AMB * mix(1.0, 0.92, night) * mix(1.0, sunny, 0.4));
	BACKLIGHT = a * tip * 0.6;
}

#include "res://shaders/licht.gdshaderinc"
