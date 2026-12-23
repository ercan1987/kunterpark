shader_type spatial;
render_mode diffuse_lambert_wrap, specular_schlick_ggx;
// Bewegt alle Figuren direkt auf der Grafikkarte.
// CUSTOM: x Phase, y Haltung (0 steht, 1 geht, 2 sitzt, 3 Arme hoch, 4 jubelt, 5 putzt), z Hautton, w Hosenfarbe
global uniform float gtime;
global uniform float night;
varying float mat;
varying vec4 cust;

uniform vec3 shirt : source_color = vec3(1.0);

mat3 rx(float a) { float c = cos(a); float s = sin(a); return mat3(vec3(1, 0, 0), vec3(0, c, s), vec3(0, -s, c)); }
mat3 rz(float a) { float c = cos(a); float s = sin(a); return mat3(vec3(c, s, 0), vec3(-s, c, 0), vec3(0, 0, 1)); }

void vertex() {
	float part = floor(UV2.x + 0.5);
	mat = UV2.y;
	cust = INSTANCE_CUSTOM;

	float st = floor(cust.y + 0.5);
	float t = gtime * 9.5 + cust.x * 40.0;
	vec3 p = VERTEX;
	mat3 r = mat3(1.0);
	vec3 piv = vec3(0.0);
	float sd = (part == 1.0 || part == 4.0) ? 1.0 : -1.0;
	float hop = 0.0;
	if (st == 1.0) {
		hop = abs(sin(t)) * 0.045;
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, 0.34, 0.0); r = rx(sin(t) * 0.85 * sd); }
		if (part == 3.0 || part == 4.0) { piv = vec3(0.0, 0.56, 0.0); r = rx(sin(t) * 0.7 * sd); }
		if (part == 5.0) { piv = vec3(0.0, 0.62, 0.0); r = rz(sin(t) * 0.07); }
	} else if (st == 2.0 || st == 3.0) {
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, 0.34, 0.0); r = rx(-1.45); }
		if (part == 3.0 || part == 4.0) {
			piv = vec3(sign(p.x) * 0.17, 0.56, 0.0);
			r = st == 2.0 ? rx(-1.0) : rx(-2.75 + sin(t * 1.4 + p.x) * 0.22);
		}
		if (part == 5.0) { piv = vec3(0.0, 0.62, 0.0); r = rz(sin(t * 0.35) * 0.08); }
	} else if (st == 4.0) {
		hop = abs(sin(t * 0.8)) * 0.2;
		if (part == 3.0 || part == 4.0) { piv = vec3(sign(p.x) * 0.17, 0.56, 0.0); r = rx(-2.8 + sin(t * 1.6) * 0.3); }
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, 0.34, 0.0); r = rx(sin(t * 0.8) * 0.3 * sd); }
	} else if (st == 5.0) {
		if (part == 4.0) { piv = vec3(0.17, 0.56, 0.0); r = rx(-0.5 + sin(t) * 0.4); }
		if (part == 0.0 || part == 5.0 || part == 3.0) { piv = vec3(0.0, 0.3, 0.0); r = rz(sin(t) * 0.08); }
	} else {
		if (part == 5.0) { piv = vec3(0.0, 0.62, 0.0); r = rz(sin(t * 0.22) * 0.09); }
		if (part == 3.0 || part == 4.0) { piv = vec3(0.0, 0.56, 0.0); r = rx(sin(t * 0.2) * 0.08); }
	}
	VERTEX = r * (p - piv) + piv + vec3(0.0, hop, 0.0);
	NORMAL = r * NORMAL;
}

vec3 pants(float h) { return 0.5 + 0.35 * cos(6.28318 * (h + vec3(0.55, 0.4, 0.2))); }

void fragment() {
	float m = floor(mat + 0.5);
	vec3 a = COLOR.rgb;
	if (m == 1.0) { a = mix(vec3(1.0, 0.82, 0.68), vec3(0.48, 0.3, 0.2), cust.z); }
	else if (m == 2.0) { a = pants(cust.w); }
	else if (m == 3.0) { a = vec3(0.2, 0.17, 0.28); }
	else if (m == 4.0) { a = vec3(1.0); }
	else if (m == 5.0) { a = vec3(1.0, 0.56, 0.6); }
	a = pow(a, vec3(2.2));
	if (m == 0.0) { a *= shirt; }
	ALBEDO = a;
	ROUGHNESS = 0.65;
	SPECULAR = 0.3;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = a * (rim * 0.3 + night * 0.16);
}
