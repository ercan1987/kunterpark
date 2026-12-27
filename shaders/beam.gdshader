shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Lichtsäule über einem Ziel
global uniform float gtime;
void fragment() {
	float up = UV.y * 2.0;             // Mantel: oben 0, unten 1
	float f = pow(clamp(up, 0.0, 1.0), 2.2);
	float w = 0.75 + 0.25 * sin(UV.x * 25.13 + gtime * 1.6);
	ALBEDO = vec3(1.0, 0.80, 0.32);
	ALPHA = f * w * 0.42;
}
