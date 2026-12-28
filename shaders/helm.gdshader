shader_type spatial;
render_mode unshaded, depth_draw_never, cull_back, shadows_disabled, blend_mix;
// Luftblase um den Kopf, in der Unterwasserwelt
void fragment() {
	float f = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float shine = smoothstep(0.90, 0.97, dot(NORMAL, normalize(vec3(-0.45, 0.62, 0.65))));
	ALBEDO = mix(vec3(0.62, 0.90, 0.98), vec3(1.0), max(shine, f * f * 0.6));
	ALPHA = max(0.05 + 0.60 * pow(f, 2.6), shine * 0.85);
}
