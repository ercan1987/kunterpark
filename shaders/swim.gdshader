shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled;
// Fische, Wale, Rochen, Quallen und Schildkröten der Unterwasserwelt. CUSTOM.x = Takt, kind: 0 Schwanz schlägt, 1 Flügel, 2 Glocke
global uniform float gtime;
global uniform float night;
uniform int kind = 0;
uniform float speed = 6.0;
uniform float size = 0.12;
vec3 lin(vec3 s) { return pow(max(s, 0.0), vec3(2.2)); }
varying float up;
void vertex() {
	float t = gtime * speed + INSTANCE_CUSTOM.x * 6.283;
	vec3 p = VERTEX;
	if (kind == 0) { p.x += sin(t + p.z * 4.0) * size * smoothstep(0.35, -0.5, p.z); }
	else if (kind == 1) { float a = abs(p.x); p.y += sin(t - a * 1.6) * size * smoothstep(0.15, 1.0, a); }
	else if (kind == 2) {
		float s = sin(t);
		if (p.y > -0.07) { p.xz *= 1.0 + s * 0.13; p.y *= 1.0 - s * 0.16; }
		else { p.xz *= 1.0 + s * 0.10; p.x += sin(t * 0.7 + p.y * 2.2) * 0.12 * -p.y; }
	} else { p.y += sin(p.z * 5.0 + t) * size * smoothstep(0.2, -0.5, p.z); }
	VERTEX = p;
	up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y * 0.5 + 0.5;
}
void fragment() {
	vec3 a = lin(COLOR.rgb);
	ALBEDO = a * 1.5;
	ROUGHNESS = 0.7;
	EMISSION = a * mix(vec3(0.26, 0.40, 0.50), vec3(0.62, 0.80, 0.86), up) * (1.0 - night * 0.7) + a * max(UV.y, 0.0) * mix(0.3, 1.4, night);
}
