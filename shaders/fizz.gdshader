shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled, blend_mix;
// Luftblasen aus einem Teilchen-Stoß, immer zur Kamera gedreht
void vertex() {
	float s = length(MODEL_MATRIX[0].xyz);
	vec4 c = VIEW_MATRIX * MODEL_MATRIX[3];
	POSITION = PROJECTION_MATRIX * (c + vec4(VERTEX.xy * s, 0.0, 0.0));
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float ring = smoothstep(1.0, 0.92, r) * mix(0.12, 0.8, smoothstep(0.55, 0.92, r));
	float dot_ = smoothstep(0.26, 0.14, length(p - vec2(-0.36, -0.40)));
	ALBEDO = mix(vec3(0.72, 0.94, 1.0), vec3(1.0), dot_);
	ALPHA = max(ring, dot_) * COLOR.a;
}
