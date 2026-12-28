shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled, blend_mix;
// Aufsteigende Luftblasen: Die Grafikkarte bewegt sie. CUSTOM: x Takt, y Höhe, z Tempo, w Größe
global uniform float gtime;
varying float a;
void vertex() {
	float u = fract(gtime * INSTANCE_CUSTOM.z + INSTANCE_CUSTOM.x);
	vec3 o = MODEL_MATRIX[3].xyz + vec3(sin(gtime * 1.3 + INSTANCE_CUSTOM.x * 40.0) * 0.25, u * INSTANCE_CUSTOM.y, cos(gtime * 1.1 + INSTANCE_CUSTOM.x * 30.0) * 0.25);
	vec4 c = VIEW_MATRIX * vec4(o, 1.0);
	a = smoothstep(0.0, 0.05, u) * smoothstep(1.0, 0.85, u) * smoothstep(120.0, 60.0, -c.z) * smoothstep(0.6, 2.0, -c.z);
	POSITION = PROJECTION_MATRIX * (c + vec4(VERTEX.xy * INSTANCE_CUSTOM.w * (0.6 + 0.6 * u), 0.0, 0.0));
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float ring = smoothstep(1.0, 0.92, r) * mix(0.10, 0.75, smoothstep(0.55, 0.92, r));
	float dot_ = smoothstep(0.26, 0.14, length(p - vec2(-0.36, -0.40)));
	ALBEDO = mix(vec3(0.72, 0.94, 1.0), vec3(1.0), dot_);
	ALPHA = max(ring, dot_) * a;
}
