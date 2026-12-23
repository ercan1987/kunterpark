shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Lichtstrahl der Mega-Türme
global uniform float night;
uniform vec3 tint : source_color = vec3(1.0, 0.85, 0.4);
void fragment() {
	float edge = pow(abs(dot(NORMAL, VIEW)), 1.5);
	ALBEDO = tint * UV.y * UV.y * edge * mix(0.16, 0.75, night);
}
