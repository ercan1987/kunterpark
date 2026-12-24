shader_type spatial;
render_mode diffuse_lambert_wrap, specular_schlick_ggx;
// Bewegt alle Figuren direkt auf der Grafikkarte.
// CUSTOM: x Phase, y Haltung, z Hautton, w Hosenfarbe
// Haltung: 0 steht, 1 geht, 2 sitzt, 3 Arme hoch, 4 jubelt, 5 putzt, 6/7 trägt etwas, 8 tanzt, 9 winkt,
// 10 reicht hin, 11 muss dringend (steht), 12 muss dringend (geht), 13 beugt sich vor, 14 fotografiert, 16/17 trägt und beißt ab
global uniform float gtime;
global uniform float night;
varying float mat;
varying vec4 cust;
varying vec3 lp;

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
	lp = vec3(VERTEX.xy, part);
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
	} else if (st == 6.0 || st == 7.0 || st == 16.0 || st == 17.0) {
		float go = (st == 6.0 || st == 16.0) ? 1.0 : 0.0;
		float bite = st > 10.0 ? smoothstep(0.55, 0.9, sin(gtime * 1.7 + cust.x * 40.0)) : 0.0;
		hop = abs(sin(t)) * 0.045 * go;
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, 0.34, 0.0); r = rx(sin(t) * 0.85 * sd * go); }
		if (part == 3.0) { piv = vec3(0.0, 0.56, 0.0); r = rx(sin(t) * 0.7 * sd * go); }
		if (part == 4.0) { piv = vec3(0.0, 0.56, 0.0); r = rz(-0.5 * bite) * rx(-1.35 + sin(t * 0.3) * 0.08 * (1.0 - bite) - bite * 0.62); }
		if (part == 5.0) { piv = vec3(0.0, 0.62, 0.0); r = rx(bite * 0.16 + bite * sin(t * 2.0) * 0.05) * rz(sin(t * 0.5) * 0.06); }
	} else if (st == 8.0) {
		float b = sin(t * 0.9);
		hop = abs(b) * 0.07;
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, 0.34, 0.0); r = rz(b * 0.35); }
		if (part == 3.0 || part == 4.0) { piv = vec3(sign(p.x) * 0.17, 0.56, 0.0); r = rx(-1.6 + sin(t * 0.9 + sd * 1.57) * 1.2) * rz(sd * 0.4); }
		if (part == 0.0 || part == 5.0) { piv = vec3(0.0, 0.3, 0.0); r = rz(-b * 0.22); }
	} else if (st == 9.0) {
		if (part == 4.0) { piv = vec3(0.17, 0.56, 0.0); r = rz(2.5 + sin(t * 1.3) * 0.45); }
		if (part == 5.0) { piv = vec3(0.0, 0.62, 0.0); r = rz(sin(t * 0.6) * 0.1); }
	} else if (st == 10.0) {
		if (part == 4.0) { piv = vec3(0.0, 0.56, 0.0); r = rx(-1.45 + sin(t * 0.6) * 0.12); }
		if (part == 0.0 || part == 5.0) { piv = vec3(0.0, 0.3, 0.0); r = rx(0.1); }
	} else if (st == 11.0 || st == 12.0) {
		float go = st == 12.0 ? 1.0 : 0.0;
		hop = abs(sin(t * 1.5)) * 0.05;
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, 0.34, 0.0); r = rx(sin(t * 1.5) * 0.42 * sd * go) * rz(sd * -0.2 + sin(t * 1.5) * 0.1 * (1.0 - go)); }
		if (part == 3.0 || part == 4.0) { piv = vec3(sign(p.x) * 0.17, 0.56, 0.0); r = rx(-0.55) * rz(sd * -0.62); }
		if (part == 0.0 || part == 5.0) { piv = vec3(0.0, 0.3, 0.0); r = rx(0.16) * rz(sin(t * 1.5) * 0.1); }
	} else if (st == 13.0) {
		if (part != 1.0 && part != 2.0) {
			vec3 b = vec3(0.0, 0.34, 0.0);
			mat3 q = rx(0.85 + sin(t * 1.3) * 0.12);
			p = q * (p - b) + b;
			NORMAL = q * NORMAL;
		}
	} else if (st == 14.0) {
		if (part == 3.0) { piv = vec3(-0.17, 0.56, 0.0); r = rx(-1.75) * rz(0.35); }
		if (part == 4.0) { piv = vec3(0.0, 0.56, 0.0); r = rz(-0.45) * rx(-1.95); }
	} else if (st == 15.0) {
		// weint: Hände vor den Augen, die Schultern zucken
		hop = abs(sin(t * 0.55)) * 0.02;
		if (part == 3.0 || part == 4.0) { piv = vec3(sign(p.x) * 0.17, 0.56, 0.0); r = rz(sd * -0.42) * rx(-2.35 + sin(t * 0.8) * 0.12); }
		if (part == 5.0) { piv = vec3(0.0, 0.62, 0.0); r = rx(0.22 + abs(sin(t * 0.55)) * 0.1); }
	} else if (st >= 18.0) {
		// geht Hand in Hand: 18 links, 19 rechts, 20 beide; ab 21 dasselbe für Kinder
		float kid = step(20.5, st);
		float h = st - 17.0 - kid * 3.0;
		hop = abs(sin(t)) * 0.045;
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, 0.34, 0.0); r = rx(sin(t) * 0.8 * sd); }
		if (part == 3.0 || part == 4.0) {
			bool hold = part == 4.0 ? (h == 1.0 || h == 3.0) : h >= 2.0;
			piv = vec3(hold ? sign(p.x) * 0.17 : 0.0, 0.56, 0.0);
			r = hold ? rz(sd * mix(0.55, 1.55, kid) + sin(t * 0.5) * 0.08) : rx(sin(t) * 0.7 * sd);
		}
		if (part == 5.0) { piv = vec3(0.0, 0.62, 0.0); r = rz(sin(t * 0.5) * 0.07); }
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
	if (m == 1.0) { 
		float sk = cust.z >= 2.0 ? cust.z - 2.0 : cust.z;
		a = mix(vec3(1.0, 0.82, 0.68), vec3(0.48, 0.3, 0.2), sk);
		if (cust.z >= 2.0 && lp.z == 5.0) {
			a = vec3(1.0, 0.6, 0.2);
			float st2 = step(0.62, sin(lp.y * 95.0 + abs(lp.x) * 22.0)) * step(0.1, abs(lp.x));
			a = mix(a, vec3(0.25, 0.16, 0.2), st2);
		}
	}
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
