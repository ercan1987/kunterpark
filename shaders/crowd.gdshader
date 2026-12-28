shader_type spatial;
render_mode diffuse_lambert_wrap, specular_schlick_ggx;
// Bewegt alle Figuren direkt auf der Grafikkarte.
// CUSTOM: x Phase, y Haltung, z Hautton, w Hosenfarbe
// Haltung: 0 steht, 1 geht, 2 sitzt, 3 Arme hoch, 4 jubelt, 5 putzt, 6/7 trägt etwas, 8 tanzt, 9 winkt,
// 26 schleicht auf Zehenspitzen
// 24 hört zu, 25 erzählt (Geschichte)
// 10 reicht hin, 11 muss dringend (steht), 12 muss dringend (geht), 13 beugt sich vor, 14 fotografiert, 16/17 trägt und beißt ab
global uniform float gtime;
global uniform float night;
global uniform float deep;
varying float mat;
varying vec4 cust;
varying vec3 lp;
varying vec3 hemi;
varying float mood;
varying flat float idh;
varying flat float cut;  // eigene Figur: Muster + 4*kurz + 8*Schuhe + 24*Augen, sonst -1 (Guest.cut_of)
varying flat float body_part;
varying float tone;     // Augen auf/zu und Mund (nur neuer Look)

uniform vec3 eat_dir = vec3(0.0, 1.0, 0.0);   // Essen in der Hand: wo abgebissen wird (ModelsFood.CUT)
uniform float eat_hi = 9.0;
uniform float eat_lo = 8.0;
uniform vec3 eat_in : source_color = vec3(1.0);
varying float bitten;

uniform vec3 shirt : source_color = vec3(1.0);

// Gelenke der Figur: Hüfte, Schulter, Hals und Augenhöhe
uniform float hip = 0.283;
uniform float sho = 0.531;
uniform float shx = 0.169;
uniform float nek = 0.590;
uniform float eyey = 0.845;
uniform float mow = 0.0543;                    // halbe Breite des Mundes

mat3 rx(float a) { float c = cos(a); float s = sin(a); return mat3(vec3(1, 0, 0), vec3(0, c, s), vec3(0, -s, c)); }
mat3 ry(float a) { float c = cos(a); float s = sin(a); return mat3(vec3(c, 0, -s), vec3(0, 1, 0), vec3(s, 0, c)); }
mat3 rz(float a) { float c = cos(a); float s = sin(a); return mat3(vec3(c, s, 0), vec3(-s, c, 0), vec3(0, 0, 1)); }

void vertex() {
	float part = floor(UV2.x + 0.5);
	mat = UV2.y;
	cust = INSTANCE_CUSTOM;
	mood = floor(cust.x);          // 0 traurig, 1 zufrieden, 2 fröhlich
	cust.x = fract(cust.x);

	float st = floor(cust.y + 0.5);
	float act = clamp((cust.y - st) / 0.9 + 0.5, 0.0, 1.0);   // wie weit ein Biss oder Schluck ist
	float t = gtime * 9.5 + cust.x * 40.0;
	vec3 p = VERTEX;
	lp = vec3(VERTEX.xy, part);
	bitten = 0.0;
	if (cust.z > 3.9 && cust.w > 0.01) {
		// angebissen: alles über der Bisskante wird auf die Kante gedrückt, mit kleinen Zahnbögen
		mat3 h = rx(1.35);
		vec3 o = vec3(0.0, sho, 0.0) + h * vec3(0.27, -0.048, 0.25);
		vec3 q = transpose(h) * (p - o);
		float d = dot(q, eat_dir);
		float edge = mix(eat_hi, eat_lo, cust.w) + 0.012 * sin((q.x + q.z) * 95.0);
		if (d > edge) { q -= eat_dir * (d - edge); bitten = 1.0; p = o + h * q; }
	}
	tone = 0.0;
	body_part = part;
	cut = -1.0;
	if (cust.w > 1.5 && cust.z < 3.9) { cut = floor(cust.w + 0.01) - 2.0; cust.w = max(0.0, cust.w - cut - 2.0); }
	idh = floor(cust.x * 97.0) + floor(cust.w * 13.0) * 1.7;
	{
		bool laugh = st == 3.0 || st == 4.0 || st == 8.0;
		bool cry = st == 15.0;
		if (part == 5.0 && UV.x > 0.85) {   // blinzeln, beim Lachen und Weinen kneifen
			float w = fract(gtime * 0.23 + cust.x * 7.3);
			float lid = max(step(0.965, w), cry ? 0.9 : laugh ? 0.45 : 0.0);
			p.y = mix(p.y, eyey + (p.y - eyey) * 0.10, lid);
		}
		if (mat > 6.5 && mat < 7.5) {
			float m = cry ? -1.0 : laugh ? 1.0 : (st == 11.0 || st == 12.0) ? -0.6 : mood < 0.5 ? -0.75 : mood < 1.5 ? 0.45 : 0.9;
			float chat = smoothstep(0.35, 0.9, sin(gtime * 0.9 + cust.x * 50.0)) * (0.5 + 0.5 * sin(gtime * 7.0 + cust.x * 9.0));
			float open = st == 24.0 ? 0.0 : st == 25.0 ? abs(sin(gtime * 9.0)) * 0.55 + abs(sin(gtime * 5.3)) * 0.4 : laugh ? 1.0 : cry ? 0.55 : st == 9.0 ? 0.7 : mood > 1.5 ? 0.45 + chat * 0.35 : chat * 0.3;
			float u = p.x / mow;
			p.x *= 1.0 - open * 0.14;
			p.y += (u * u - 0.35) * mix(0.018, 0.011, open) * m - UV.y * open * 0.052;
			p.z -= UV.y * open * 0.010;
			tone = open;
		}
	}
	mat3 r = mat3(1.0);
	vec3 piv = vec3(0.0);
	float sd = (part == 1.0 || part == 4.0) ? 1.0 : -1.0;
	float hop = 0.0;
	if (st == 1.0) {
		hop = abs(sin(t)) * (0.045 + 0.09 * deep);
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, hip, 0.0); r = rx(sin(t) * 0.85 * sd); }
		if (part == 3.0 || part == 4.0) { piv = vec3(0.0, sho, 0.0); r = rx(sin(t) * 0.7 * sd); }
		if (part == 5.0) { piv = vec3(0.0, nek, 0.0); r = rz(sin(t) * 0.07); }
	} else if (st == 2.0 || st == 3.0) {
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, hip, 0.0); r = rx(-1.45); }
		if (part == 3.0 || part == 4.0) {
			piv = vec3(sign(p.x) * shx, sho, 0.0);
			r = st == 2.0 ? rx(-1.0) : rx(-2.75 + sin(t * 1.4 + p.x) * 0.22);
		}
		if (part == 5.0) { piv = vec3(0.0, nek, 0.0); r = rz(sin(t * 0.35) * 0.08); }
	} else if (st == 4.0) {
		hop = abs(sin(t * 0.8)) * 0.2;
		if (part == 3.0 || part == 4.0) { piv = vec3(sign(p.x) * shx, sho, 0.0); r = rx(-2.8 + sin(t * 1.6) * 0.3); }
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, hip, 0.0); r = rx(sin(t * 0.8) * 0.3 * sd); }
	} else if (st == 6.0 || st == 7.0 || st == 16.0 || st == 17.0) {
		float go = (st == 6.0 || st == 16.0) ? 1.0 : 0.0;
		float bite = st > 10.0 ? smoothstep(0.55, 0.9, sin(gtime * 1.7 + cust.x * 40.0)) : 0.0;
		hop = abs(sin(t)) * 0.045 * go;
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, hip, 0.0); r = rx(sin(t) * 0.85 * sd * go); }
		if (part == 3.0) { piv = vec3(0.0, sho, 0.0); r = rx(sin(t) * 0.7 * sd * go); }
		if (part == 4.0) { piv = vec3(0.0, sho, 0.0); r = rz(-0.5 * bite) * rx(-1.35 + sin(t * 0.3) * 0.08 * (1.0 - bite) - bite * 0.62); }
		if (part == 5.0) { piv = vec3(0.0, nek, 0.0); r = rx(bite * 0.16 + bite * sin(t * 2.0) * 0.05) * rz(sin(t * 0.5) * 0.06); }
	} else if (st == 8.0) {
		float b = sin(t * 0.9);
		hop = abs(b) * 0.07;
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, hip, 0.0); r = rz(b * 0.35); }
		if (part == 3.0 || part == 4.0) { piv = vec3(sign(p.x) * shx, sho, 0.0); r = rx(-1.6 + sin(t * 0.9 + sd * 1.57) * 1.2) * rz(sd * 0.4); }
		if (part == 0.0 || part == 5.0) { piv = vec3(0.0, hip, 0.0); r = rz(-b * 0.22); }
	} else if (st == 9.0) {
		if (part == 4.0) { piv = vec3(shx, sho, 0.0); r = rz(2.5 + sin(t * 1.3) * 0.45); }
		if (part == 5.0) { piv = vec3(0.0, nek, 0.0); r = rz(sin(t * 0.6) * 0.1); }
	} else if (st == 10.0) {
		if (part == 4.0) { piv = vec3(0.0, sho, 0.0); r = rx(-1.45 + sin(t * 0.6) * 0.12); }
		if (part == 0.0 || part == 5.0) { piv = vec3(0.0, hip, 0.0); r = rx(0.1); }
	} else if (st == 11.0 || st == 12.0) {
		float go = st == 12.0 ? 1.0 : 0.0;
		hop = abs(sin(t * 1.5)) * 0.05;
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, hip, 0.0); r = rx(sin(t * 1.5) * 0.42 * sd * go) * rz(sd * -0.2 + sin(t * 1.5) * 0.1 * (1.0 - go)); }
		if (part == 3.0 || part == 4.0) { piv = vec3(sign(p.x) * shx, sho, 0.0); r = rx(-0.55) * rz(sd * -0.62); }
		if (part == 0.0 || part == 5.0) { piv = vec3(0.0, hip, 0.0); r = rx(0.16) * rz(sin(t * 1.5) * 0.1); }
	} else if (st == 13.0) {
		if (part != 1.0 && part != 2.0) {
			vec3 b = vec3(0.0, hip, 0.0);
			mat3 q = rx(0.85 + sin(t * 1.3) * 0.12);
			p = q * (p - b) + b;
			NORMAL = q * NORMAL;
		}
	} else if (st == 14.0) {
		if (part == 3.0) { piv = vec3(-shx, sho, 0.0); r = rx(-1.75) * rz(0.35); }
		if (part == 4.0) { piv = vec3(0.0, sho, 0.0); r = rz(-0.45) * rx(-1.95); }
	} else if (st == 15.0) {
		// weint: Hände vor den Augen, die Schultern zucken
		hop = abs(sin(t * 0.55)) * 0.02;
		if (part == 3.0 || part == 4.0) { piv = vec3(sign(p.x) * shx, sho, 0.0); r = rz(sd * -0.42) * rx(-2.35 + sin(t * 0.8) * 0.12); }
		if (part == 5.0) { piv = vec3(0.0, nek, 0.0); r = rx(0.22 + abs(sin(t * 0.55)) * 0.1); }
	} else if (st >= 27.0 && st <= 32.0) {
		// 27 bis 29 beißt ab, 30 bis 32 trinkt: im Stehen, im Gehen, im Sitzen
		float drink = step(29.5, st);
		float how = st - 27.0 - drink * 3.0;
		float up = smoothstep(0.0, 0.32, act) * smoothstep(1.0, 0.72, act);     // Hand am Mund
		float chew = (1.0 - drink) * smoothstep(0.42, 0.55, act) * abs(sin(act * 26.0));
		if (how == 1.0) { hop = abs(sin(t)) * 0.045; }
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, hip, 0.0); r = how == 2.0 ? rx(-1.45) : rx(sin(t) * 0.85 * sd * how); }
		if (part == 3.0) { piv = vec3(0.0, sho, 0.0); r = how == 2.0 ? rx(-1.0) : rx(sin(t) * 0.7 * sd * how); }
		if (part == 4.0) {
			// Arm nach vorn vor den Mund, die Hand streckt sich dabei ein wenig
			float far = mix(0.09, 0.15, drink) * up;
			if (cust.z > 3.9) {
				if (drink > 0.5) {      // Becher kippen
					mat3 h = rx(1.35);
					vec3 o = vec3(0.0, sho, 0.0) + h * vec3(0.27, -0.048, 0.25);
					p = o + h * (rx(-0.95 * up) * (transpose(h) * (p - o)));
				}
				p.y -= far;
			} else {
				p.y = sho + (p.y - sho) * (1.0 + far / 0.26);
			}
			piv = vec3(shx * up, sho, 0.0);
			r = ry(-0.74 * up) * rx(-1.35 - up * mix(0.26, 0.16, drink) + chew * 0.05);
		}
		if (part == 5.0) { piv = vec3(0.0, nek, 0.0); r = rx(mix(up * 0.16 - chew * 0.07, up * -0.22, drink)) * rz(-0.05 * up); }
	} else if (st == 33.0) {
		// fährt Roller: Hände am Lenker, ein Fuß schiebt
		if (part == 1.0) { piv = vec3(0.0, hip, 0.0); r = rx(sin(t * 0.55) * 0.75); }
		if (part == 3.0 || part == 4.0) { piv = vec3(sign(p.x) * shx, sho, 0.0); r = ry(-sd * 0.18) * rx(-1.12); }
		if (part == 0.0 || part == 5.0) { piv = vec3(0.0, hip, 0.0); r = rx(0.10); }
	} else if (st == 26.0) {
		// schleicht: geduckt, große leise Schritte, Hände vor der Brust
		hop = -0.03 + abs(sin(t * 0.62)) * 0.03;
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, hip, 0.0); r = rx(sin(t * 0.62) * 1.05 * sd); }
		if (part == 3.0 || part == 4.0) { piv = vec3(sign(p.x) * shx, sho, 0.0); r = rx(-1.55 + sin(t * 0.62 + sd) * 0.18) * rz(sd * -0.35); }
		if (part == 0.0 || part == 3.0 || part == 4.0 || part == 5.0) {
			vec3 b = vec3(0.0, hip, 0.0);
			mat3 q = rx(0.30);
			p = q * (p - b) + b;
			piv = part == 0.0 ? piv : q * (piv - b) + b;
		}
		if (part == 5.0) { piv = vec3(0.0, nek, 0.08); r = rx(-0.25) * rz(sin(t * 0.31) * 0.2); }
	} else if (st == 25.0) {
		// erzählt: eine Hand spricht mit
		hop = abs(sin(t * 0.3)) * 0.012;
		if (part == 4.0) { piv = vec3(shx, sho, 0.0); r = rz(0.25 + sin(t * 0.21) * 0.18) * rx(-0.95 + sin(t * 0.33) * 0.38); }
		if (part == 3.0) { piv = vec3(-shx, sho, 0.0); r = rx(-0.25 + sin(t * 0.19) * 0.2); }
		if (part == 5.0) { piv = vec3(0.0, nek, 0.0); r = rx(sin(t * 0.37) * 0.06) * rz(sin(t * 0.23) * 0.07); }
	} else if (st >= 18.0 && st < 24.0) {
		// geht Hand in Hand: 18 links, 19 rechts, 20 beide; ab 21 dasselbe für Kinder
		float kid = step(20.5, st);
		float h = st - 17.0 - kid * 3.0;
		hop = abs(sin(t)) * 0.045;
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, hip, 0.0); r = rx(sin(t) * 0.8 * sd); }
		if (part == 3.0 || part == 4.0) {
			bool hold = part == 4.0 ? (h == 1.0 || h == 3.0) : h >= 2.0;
			piv = vec3(hold ? sign(p.x) * shx : 0.0, sho, 0.0);
			r = hold ? rz(sd * mix(0.55, 1.55, kid) + sin(t * 0.5) * 0.08) : rx(sin(t) * 0.7 * sd);
		}
		if (part == 5.0) { piv = vec3(0.0, nek, 0.0); r = rz(sin(t * 0.5) * 0.07); }
	} else if (st == 5.0) {
		if (part == 4.0) { piv = vec3(shx, sho, 0.0); r = rx(-0.5 + sin(t) * 0.4); }
		if (part == 0.0 || part == 5.0 || part == 3.0) { piv = vec3(0.0, hip, 0.0); r = rz(sin(t) * 0.08); }
	} else {
		if (part == 5.0) { piv = vec3(0.0, nek, 0.0); r = rz(sin(t * 0.22) * 0.09); }
		if (part == 3.0 || part == 4.0) { piv = vec3(0.0, sho, 0.0); r = rx(sin(t * 0.2) * 0.08); }
	}
	if (st == 2.0 || st == 3.0 || st == 29.0 || st == 32.0) { hop += 0.34 - hip; }   // Sitze sind für 0.34 hohe Beine gebaut
	VERTEX = r * (p - piv) + piv + vec3(0.0, hop, 0.0);
	NORMAL = r * NORMAL;
	vec3 wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	hemi = mix(vec3(0.50, 0.40, 0.29), vec3(0.52, 0.62, 0.76), wn.y * 0.5 + 0.5);
}

float h1(float x) { return fract(sin(x * 91.7) * 4375.85); }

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
	{
		float id = idh;
		vec3 skin = mix(vec3(0.98, 0.80, 0.67), vec3(0.60, 0.41, 0.31), cust.z >= 2.0 ? cust.z - 2.0 : cust.z);
		if (bitten > 0.5) { a = eat_in; }
		else if (m == 0.0 || m == 10.0) {
			// Stoff: etwas ruhiger, dazu Streifen, Farbblock oder Punkte
			if (body_part < 4.5) {
				a = mix(vec3(dot(a, vec3(0.3, 0.55, 0.15))), a, 0.80) * 0.97;
				vec3 b = mix(a, vec3(0.99, 0.95, 0.88), 0.80);
				float k = h1(id);
				if (cut > -0.5) {
					float w = mod(cut, 4.0);
					k = w < 0.5 ? (m == 10.0 ? 0.1 : 0.9) : w < 1.5 ? 0.1 : w < 2.5 ? 0.3 : 0.5;
					if (min(a.r, min(a.g, a.b)) > 0.85) { b = vec3(0.45, 0.62, 0.80); }   // auf Weiß sähe man helle Muster nicht
				}
				if (m == 10.0) { a = k < 0.6 ? b : a * 0.78; }
				else if (k < 0.28) { a = mix(a, b, step(0.5, fract(lp.y * 11.0))); }
				else if (k < 0.45) { a = mix(a, b, step(0.51, lp.y) * step(body_part, 0.5)); }
				else if (k < 0.62 && body_part < 0.5) { vec2 q = fract(lp.xy * 13.0) - 0.5; a = mix(a, b, 1.0 - smoothstep(0.20, 0.26, length(q))); }
			} else { a = mix(vec3(dot(a, vec3(0.3, 0.55, 0.15))), a, 0.74) * 0.80 + vec3(0.165, 0.135, 0.135); }
		}
		else if (m == 1.0 && cust.z < 2.0) { a = skin; }
		else if (m == 2.0 || m == 11.0) {
			float q = cust.w;
			vec3 t = q < 0.25 ? vec3(0.38, 0.48, 0.66) : q < 0.5 ? vec3(0.76, 0.63, 0.46) : q < 0.75 ? vec3(0.44, 0.56, 0.50) : vec3(0.60, 0.44, 0.52);
			a = (m == 11.0 && (cut > -0.5 ? mod(floor(cut / 4.0), 2.0) > 0.5 : h1(id + 2.0) < 0.6)) ? skin : t;
		}
		else if (m == 12.0) { float q = cut > -0.5 ? mod(floor(cut / 8.0), 3.0) * 0.4 : h1(id + 5.0); a = q < 0.3 ? vec3(0.86, 0.42, 0.38) : q < 0.6 ? vec3(0.36, 0.50, 0.66) : vec3(0.93, 0.78, 0.46); }
		else if (m == 3.0) { a = vec3(0.12, 0.09, 0.12); }
		else if (m == 9.0) {   // Knopfauge, bei der eigenen Figur in der gewählten Farbe getönt
			float q = cut > -0.5 ? floor(cut / 24.0) : -1.0;
			a = q < 0.0 ? vec3(0.12, 0.09, 0.12) : q < 0.5 ? vec3(0.30, 0.16, 0.10) : q < 1.5 ? vec3(0.12, 0.30, 0.50) : vec3(0.15, 0.38, 0.20);
		}
		else if (m == 4.0) { a = vec3(1.0, 0.99, 0.96); }
		else if (m == 5.0) { a = mix(skin, vec3(0.96, 0.48, 0.45), 0.55); }
		else if (m == 8.0) { float q = cut > -0.5 ? floor(cut / 24.0) * 0.4 : h1(id + 8.0); a = q < 0.5 ? vec3(0.42, 0.25, 0.16) : q < 0.75 ? vec3(0.27, 0.47, 0.62) : vec3(0.36, 0.50, 0.30); }
		else if (m == 6.0 || m == 13.0) { a = mix(vec3(dot(a, vec3(0.3, 0.55, 0.15))), a, 0.72) * vec3(0.96, 0.94, 0.91); }
		else if (m == 7.0) {
			a = vec3(0.48, 0.17, 0.19);
			if (tone > 0.25) { a = (UV.y < 0.27 && UV.y > 0.02 && abs(lp.x) < mow * 0.6) ? vec3(1.0, 0.98, 0.94) : UV.y > 0.66 ? vec3(0.92, 0.48, 0.47) : vec3(0.42, 0.13, 0.17); }
		}
	}
	a = pow(a, vec3(2.2));
	if (m == 0.0) { a *= shirt; }
	ALBEDO = a;
	ROUGHNESS = 0.65;
	SPECULAR = 0.3;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = a * (rim * 0.3 + night * 0.16);
	{
		ROUGHNESS = 0.8;
		SPECULAR = (m == 9.0 || m == 3.0) ? 0.6 : 0.15;
		ALBEDO *= 1.62;
		EMISSION = a * hemi * (1.0 - night * 0.6) + a * vec3(1.0, 0.86, 0.66) * rim * 0.45 + a * night * 0.16;
		if (m == 1.0) { EMISSION += a * vec3(0.10, 0.03, 0.01); }   // Haut leuchtet warm
	}
}
