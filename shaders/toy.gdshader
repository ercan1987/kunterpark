shader_type spatial;
render_mode diffuse_lambert_wrap, specular_schlick_ggx, cull_back;
// Weicher Spielzeug-Look: Vertexfarbe, gebackene Schattierung, Randlicht, Nachtleuchten.
global uniform float night;
uniform float hue : hint_range(-1.0, 1.0) = 0.0;
uniform float ghost = 0.0;
uniform vec3 ghost_col : source_color = vec3(0.4, 1.0, 0.5);
uniform float flash = 0.0;

vec3 lin(vec3 s) { return pow(s, vec3(2.2)); }

vec3 rot_hue(vec3 col, float h) {
	const vec3 k = vec3(0.57735);
	float ca = cos(h * 6.28318);
	return col * ca + cross(k, col) * sin(h * 6.28318) + k * dot(k, col) * (1.0 - ca);
}

void fragment() {
	vec3 a = COLOR.rgb;
	if (hue != 0.0) { a = clamp(rot_hue(a, hue), 0.0, 1.0); }
	a = lin(a);
	a = mix(vec3(dot(a, vec3(0.2126, 0.7152, 0.0722))), a, 0.86) * 0.95 + 0.018;
	float ao = COLOR.a;
	ALBEDO = a * mix(vec3(0.55, 0.42, 0.62), vec3(1.0), ao) * mix(0.75, 1.0, ao);
	ROUGHNESS = mix(0.85, 0.18, UV.x);
	SPECULAR = mix(0.25, 0.6, UV.x);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = a * rim * 0.22 * (1.0 - night * 0.6) + a * UV.y * mix(0.12, 1.25, night);
	if (ghost > 0.5) {
		ALBEDO = mix(ALBEDO, ghost_col, 0.55);
		EMISSION = ghost_col * (0.18 + 0.12 * sin(TIME * 5.0));
	}
	EMISSION += vec3(1.0, 0.95, 0.7) * flash * 0.5;
}
