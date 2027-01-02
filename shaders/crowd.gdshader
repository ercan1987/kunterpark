shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, cull_disabled;
// Bewegt alle Figuren direkt auf der Grafikkarte.
// Gesicht (vor dem Komma von CUSTOM.x, Guest.FACE): 0 traurig, 1 zufrieden, 2 fröhlich, 3 begeistert, 4 wütend, 5 müde,
// 6 übel, 7 ängstlich, 8 muss dringend, 9 hungrig oder durstig, 10 gelangweilt, 11 staunt, 12 weint
// CUSTOM: x Phase, y Haltung, z Hautton, w Hosenfarbe
// Haltung: 0 steht, 1 geht, 2 sitzt, 3 Arme hoch, 4 jubelt, 5 putzt, 6/7 trägt etwas, 8 tanzt, 9 winkt,
// 26 schleicht auf Zehenspitzen
// 24 hört zu, 25 erzählt (Geschichte)
// 10 reicht hin, 11 muss dringend (steht), 12 muss dringend (geht), 13 beugt sich vor, 14 fotografiert, 16/17 trägt und beißt ab
#include "res://shaders/glanz.gdshaderinc"
global uniform float gtime;
global uniform float night;
global uniform float deep;
varying float mat;
varying vec4 cust;
varying vec3 lp;
varying vec3 bp;           // Ort und Richtung in Ruhehaltung, darauf liegen die gemalten Stoffe
varying vec3 bn;
varying flat float mood;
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
uniform float eyex = 0.1322;                   // Augenabstand von der Mitte, Augengröße
uniform vec2 eyes = vec2(0.032, 0.054);
uniform float mow = 0.0543;                    // halbe Breite des Mundes

mat3 rx(float a) { float c = cos(a); float s = sin(a); return mat3(vec3(1, 0, 0), vec3(0, c, s), vec3(0, -s, c)); }
mat3 ry(float a) { float c = cos(a); float s = sin(a); return mat3(vec3(c, 0, -s), vec3(0, 1, 0), vec3(s, 0, c)); }
mat3 rz(float a) { float c = cos(a); float s = sin(a); return mat3(vec3(c, s, 0), vec3(-s, c, 0), vec3(0, 0, 1)); }

void vertex() {
	float part = floor(UV2.x + 0.5);
	mat = UV2.y;
	cust = INSTANCE_CUSTOM;
	mood = floor(cust.x);
	cust.x = (floor(fract(cust.x) * 64.0) + 0.5) / 64.0;     // grob, damit ein anderes Gesicht nicht das Hemdmuster verstellt

	float st = floor(cust.y + 0.5);
	float act = clamp((cust.y - st) / 0.9 + 0.5, 0.0, 1.0);   // wie weit ein Biss oder Schluck ist
	float t = gtime * 9.5 + cust.x * 40.0;
	vec3 p = VERTEX;
	lp = vec3(VERTEX.xy, part);
	bp = VERTEX;
	bn = NORMAL;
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
		int f = int(mood);
		if (cry) { f = 12; }
		else if (laugh && f != 7 && f != 6) { f = 3; }
		if (part == 5.0) {
			float side = sign(VERTEX.x);
			if (UV.x > 0.85) {
				// Augen: blinzeln, zukneifen, Schlupflider, Strahlebogen
				float u = clamp((abs(VERTEX.x) - eyex) / eyes.x, -1.2, 1.2);
				float w = fract(gtime * 0.23 + cust.x * 7.3);
				float lid = step(0.965, w);
				float top = 9.0;
				if (f == 3) { p.y = eyey + (p.y - eyey) * 0.30 + 0.020 - 0.042 * u * u; p.x += side * u * eyes.x * 0.25; lid = 0.0; }
				else if (f == 4) { top = 0.05 + 0.62 * u; }
				else if (f == 0) { top = 0.42 - 0.55 * u; }
				else if (f == 12) { p.y = eyey + (p.y - eyey) * 0.26 - 0.014 + 0.026 * u * u; p.x += side * u * eyes.x * 0.2; lid = 0.0; }
				else if (f == 5) { top = -0.15 - 0.75 * smoothstep(0.55, 0.75, sin(gtime * 0.7 + cust.x * 31.0)); }
				else if (f == 10) { top = 0.0; }
				else if (f == 6) { top = 0.15 - 0.35 * u; }
				else if (f == 7) { p.y = eyey + (p.y - eyey) * 1.28; p.x += side * u * eyes.x * 0.28; lid = step(0.985, w); }
				else if (f == 8) { p.y = eyey + (p.y - eyey) * 0.26 + 0.020 * u; p.x += side * u * eyes.x * 0.35; lid = 0.0; }
				else if (f == 11) { p.y = eyey + (p.y - eyey) * 1.18; p.x += side * u * eyes.x * 0.15; }
				p.y = min(p.y, eyey + top * eyes.y);
				p.y = mix(p.y, eyey + (p.y - eyey) * 0.10, lid);
			} else if (abs(UV.x - 0.6125) < 0.003 && (mat < 0.5 || mat == 13.0)) {
				// Augenbrauen: innen herunter ist wütend, innen hinauf traurig oder ängstlich
				float u = clamp((abs(VERTEX.x) - eyex) / 0.032, -1.3, 1.3);
				vec2 b = f == 4 ? vec2(-0.020, 0.026) : (f == 0 || f == 12) ? vec2(0.004, -0.022) : f == 7 ? vec2(0.022, -0.022) : f == 5 ? vec2(-0.004, -0.012)
					: f == 6 ? vec2(-0.002, -0.018) : f == 8 ? vec2(-0.014, 0.018) : f == 10 ? vec2(side > 0.0 ? 0.010 : -0.014, 0.0) : (f == 3 || f == 11) ? vec2(0.022, 0.0) : f == 9 ? vec2(0.006, -0.014) : vec2(0.0);
				p.y += b.x + b.y * u;
				p.z += 0.007;
				if (f != 1 && f != 2) { p += NORMAL * 0.0045; }
				body_part = 5.25;
			} else if (mat > 4.5 && mat < 5.5 && VERTEX.z > 0.10 && abs(abs(VERTEX.x) - 0.198) < 0.055 && abs(VERTEX.y - eyey + 0.076) < 0.045) {
				// Wangen: glühen vor Wut, werden grün, oder kullern als Tränen
				vec3 c = vec3(side * 0.198, eyey - 0.076, 0.0);
				body_part = 5.5;
				if (f == 12 || (f == 0 && fract(cust.x * 5.0) < 0.3)) {
					float fall = fract(gtime * 0.8 + cust.x * 9.0 + side * 0.25);
					p.x = side * (eyex + 0.012) + (p.x - c.x) * 0.62;
					p.y = eyey - 0.050 - fall * 0.13 + (p.y - c.y) * (1.25 - fall * 0.4);
					p.z += 0.026;
					body_part = 5.75;
				} else {
					p.xy = c.xy + (p.xy - c.xy) * ((f == 4 || f == 8 || f == 3) ? 1.45 : f == 7 ? 0.5 : 1.0);
				}
			}
		}
		if (mat > 6.5 && mat < 7.5) {
			bool need = st == 11.0 || st == 12.0;
			float chat = smoothstep(0.35, 0.9, sin(gtime * 0.9 + cust.x * 50.0)) * (0.5 + 0.5 * sin(gtime * 7.0 + cust.x * 9.0));
			float yawn = f == 5 ? smoothstep(0.80, 0.95, sin(gtime * 0.55 + cust.x * 23.0)) : 0.0;
			// Biegung, offen, Breite, Wellen
			vec4 q = f == 0 ? vec4(-0.85, 0.0, 1.0, 0.0) : f == 1 ? vec4(0.45, chat * 0.3, 1.0, 0.0) : f == 2 ? vec4(0.9, 0.45 + chat * 0.35, 1.0, 0.0) : f == 3 ? vec4(1.0, 1.0, 1.15, 0.0)
				: f == 4 ? vec4(-1.15, 0.0, 1.05, 0.0) : f == 5 ? vec4(-0.2, yawn, 1.0 - yawn * 0.35, 0.0) : f == 6 ? vec4(-0.35, 0.0, 1.25, 1.0) : f == 7 ? vec4(-0.7, 0.5, 0.8, 0.5)
				: f == 8 ? vec4(-0.3, 0.42, 1.15, 0.0) : f == 9 ? vec4(0.15, 0.30 + 0.25 * sin(gtime * 2.2 + cust.x * 20.0), 0.75, 0.0) : f == 10 ? vec4(-0.05, 0.0, 0.85, 0.0) : f == 11 ? vec4(0.0, 1.0, 0.5, 0.0) : vec4(-1.0, 0.85, 1.1, 0.0);
			if (need) { q = vec4(-0.3, 0.42, 1.15, 0.0); mood = 8.0; f = 8; }
			if (f != 1 && f != 2 && st != 24.0 && st != 25.0) { q.z *= 1.35; q.x *= 1.35; }   // starke Gefühle liest man auch von weitem
			if (st == 24.0) { q.y = 0.0; }
			if (st == 25.0) { q.y = abs(sin(gtime * 9.0)) * 0.55 + abs(sin(gtime * 5.3)) * 0.4; }
			if (st == 9.0) { q.y = max(q.y, 0.7); }
			float u = p.x / mow;
			p.x *= (1.0 - q.y * 0.14) * q.z;
			p.y += (u * u - 0.35) * mix(0.018, 0.011, q.y) * q.x - UV.y * (q.y * 0.052 + ((f == 1 || f == 2) ? 0.0 : 0.010)) + sin(u * 8.0) * 0.0065 * q.w + (f == 10 ? u * 0.007 : 0.0);
			p.z -= UV.y * q.y * 0.010;
			tone = q.y;
		}
		// Kopfhaltung: hängen lassen, vorrecken, zittern, strahlend nach oben
		if (part == 5.0) {
			float soft = (st >= 27.0 || st == 15.0 || st == 14.0) ? 0.3 : 1.0;
			float nod = f == 0 ? 0.17 : f == 4 ? 0.10 : f == 5 ? 0.12 + 0.08 * sin(gtime * 0.7 + cust.x * 31.0) : f == 6 ? 0.15 : f == 10 ? 0.06 : f == 12 ? 0.10 : (f == 3 || f == 11) ? -0.10 : 0.0;
			float lean = f == 10 ? 0.20 : f == 7 ? sin(gtime * 34.0) * 0.025 : f == 6 ? sin(gtime * 1.3 + cust.x * 9.0) * 0.10 : 0.0;
			mat3 h = rx(nod * soft) * rz(lean * soft);
			vec3 b = vec3(0.0, nek, 0.0);
			p = h * (p - b) + b;
			NORMAL = h * NORMAL;
		}
	}
	mat3 r = mat3(1.0);
	vec3 piv = vec3(0.0);
	float sd = (part == 1.0 || part == 4.0) ? 1.0 : -1.0;
	float hop = 0.0;
	float low = (mood == 0.0 || mood == 5.0 || mood == 6.0 || mood == 12.0) ? 0.35 : mood == 4.0 ? 1.35 : mood == 3.0 ? 1.25 : 1.0;   // schlurft, stampft oder hüpft
	if (st == 1.0) {
		hop = abs(sin(t)) * (0.045 * low * (mood == 3.0 ? 1.7 : 1.0) + 0.09 * deep);
		if (part == 1.0 || part == 2.0) { piv = vec3(0.0, hip, 0.0); r = rx(sin(t) * 0.85 * sd); }
		if (part == 3.0 || part == 4.0) { piv = vec3(0.0, sho, 0.0); r = rx(sin(t) * 0.7 * sd * low); }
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
}

float h1(float x) { return fract(sin(x * 91.7) * 4375.85); }

vec3 pants(float h) { return 0.5 + 0.35 * cos(6.28318 * (h + vec3(0.55, 0.4, 0.2))); }

void fragment() {
	float m = floor(mat + 0.5);
	vec3 skin_tone = vec3(-1.0);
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
		if (body_part > 4.9) {
			// Gesichtsfarbe: grün vor Übelkeit, rot vor Wut, blass vor Angst
			if (mood == 6.0) { skin = mix(skin, vec3(0.66, 0.84, 0.44), 0.42); }
			else if (mood == 4.0) { skin = mix(skin, vec3(0.96, 0.36, 0.28), 0.34); }
			else if (mood == 7.0) { skin = mix(skin, vec3(0.92, 0.95, 1.0), 0.30); }
		}
		skin_tone = skin;
		if (bitten > 0.5) { a = eat_in; }
		else if (body_part > 5.7) { a = vec3(0.56, 0.82, 1.0); }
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
				if (lp.y > 0.72) { }   // Hüte und Haare bleiben ohne Hemdmuster
				else if (m == 10.0) { a = k < 0.6 ? b : a * 0.78; }
				else if (k < 0.28) { a = mix(a, b, step(0.5, fract(lp.y * 11.0))); }
				else if (k < 0.45) { a = mix(a, b, step(0.51, lp.y) * step(body_part, 0.5)); }
				else if (k < 0.62 && body_part < 0.5) { vec2 q = fract(lp.xy * 13.0) - 0.5; a = mix(a, b, 1.0 - smoothstep(0.20, 0.26, length(q))); }
			} else { a = mix(vec3(dot(a, vec3(0.3, 0.55, 0.15))), a, 0.74) * 0.80 + vec3(0.165, 0.135, 0.135); if (body_part > 5.2 && body_part < 5.4) { a *= 0.52; } }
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
		else if (m == 5.0) { a = mix(skin, vec3(0.96, 0.48, 0.45), 0.55); if (mood == 6.0 && body_part > 5.4) { a = mix(skin, vec3(0.52, 0.72, 0.34), 0.5); } if ((mood == 4.0 || mood == 8.0) && body_part > 5.4) { a = mix(skin, vec3(0.98, 0.30, 0.25), 0.75); } }
		else if (m == 8.0) { float q = cut > -0.5 ? floor(cut / 24.0) * 0.4 : h1(id + 8.0); a = q < 0.5 ? vec3(0.42, 0.25, 0.16) : q < 0.75 ? vec3(0.27, 0.47, 0.62) : vec3(0.36, 0.50, 0.30); }
		else if (m == 6.0 || m == 13.0) { a = mix(vec3(dot(a, vec3(0.3, 0.55, 0.15))), a, 0.72) * vec3(0.96, 0.94, 0.91); }
		else if (m == 14.0) { a = mix(vec3(dot(a, vec3(0.3, 0.55, 0.15))), a, 0.94); }      // Helme, Kapuzen, Kronen: kräftige Farben
		else if (m == 7.0) {
			a = vec3(0.48, 0.17, 0.19);
			if (mood == 8.0 || mood == 7.0) { a = (UV.y > 0.02 && abs(fract(lp.x / 0.021) - 0.5) < 0.43 && abs(UV.y - 0.45) > 0.04) ? vec3(1.0, 0.98, 0.94) : vec3(0.42, 0.13, 0.17); }   // beißt die Zähne zusammen
			else if (tone > 0.25) { a = (UV.y < 0.27 && UV.y > 0.02 && abs(lp.x) < mow * 0.6) ? vec3(1.0, 0.98, 0.94) : UV.y > 0.66 ? vec3(0.92, 0.48, 0.47) : vec3(0.42, 0.13, 0.17); }
		}
	}
	// Gemalte Oberflächen: Strick und bunte Pullis, Jeans, Haarsträhnen, geflochtene Hüte, Pinselhaut
	float seen_ = smoothstep(26.0, 11.0, -VERTEX.z) * step(0.5, muster) * (1.0 - step(0.5, bitten));
	if (seen_ > 0.01 && body_part < 5.7) {
		vec3 b0 = a;
		vec3 n_ = normalize(bn);
		if ((m == 0.0 || m == 10.0) && body_part < 4.5 && lp.y <= 0.72) {
			float pick = cut > -0.5 ? 0.0 : h1(idh + 3.0);
			float who_ = h1(idh);
			if (pick > 0.34 && who_ >= 0.45 && m == 0.0) {          // Pulli mit Motiven statt Maschen
				float ly = pick < 0.50 ? 4.0 : pick < 0.64 ? 6.0 : pick < 0.78 ? 8.0 : pick < 0.90 ? 5.0 : 15.0;
				vec3 k = pelt(bp * 3.3, n_, ly);
				float h_ = h1(idh + 4.0);
				vec3 two = h_ < 0.35 ? vec3(1.0, 0.84, 0.36) : h_ < 0.65 ? vec3(1.0, 0.96, 0.88) : h_ < 0.85 ? vec3(0.62, 0.88, 0.98) : vec3(1.0, 0.68, 0.78);
				if (min(a.r, min(a.g, a.b)) > 0.72) { two = vec3(0.90, 0.40, 0.42); }
				a = mix(a, two, k.g * 0.92);
				a = tint_by(a, k.r, 0.95);
			} else {
				a = tint_by(a, pelt(bp * 4.6, n_, 16.0).r + 0.07, 0.72);
			}
		}
		else if ((m == 2.0 || m == 11.0) && distance(a, skin_tone) > 0.02) { a = tint_by(a, pelt(bp * 5.2 + vec3(0.4, 0.0, 0.4), n_, 17.0).r + 0.03, 0.95); }
		else if (m == 0.0 && body_part >= 4.5 && !(body_part > 5.2 && body_part < 5.4)) { a = tint_by(a, pelt(bp * vec3(3.4, 2.4, 3.4), n_, 18.0).r + 0.04, 1.05); }
		else if (m == 6.0 || m == 13.0) {
			float straw = step(a.b, a.g) * step(a.g, a.r) * smoothstep(0.55, 0.70, a.r) * smoothstep(0.30, 0.42, a.g);
			a = tint_by(a, pelt(bp * 4.2, n_, straw > 0.5 ? 19.0 : 16.0).r + 0.08, 0.78);
		}
		else if (m == 14.0) { a = UV.x > 0.45 ? tint_by(a, pelt(bp * 2.4, n_, 12.0).r, 0.35) : tint_by(a, pelt(bp * 4.2, n_, 16.0).r + 0.08, 0.60); }
		else if (m == 12.0) { a = tint_by(a, pelt(bp * 5.0, n_, 9.0).r, 0.7); }
		else if (m == 1.0) {
			a = tint_by(a, pelt(bp * 2.2, n_, 12.0).r, 0.42);
			if (body_part > 4.9 && h1(idh + 9.0) < 0.34 && bn.z > 0.35) {         // Sommersprossen
				vec2 q = (vec2(abs(bp.x), bp.y) - vec2(0.125, eyey - 0.045)) / 0.021;
				vec2 c_ = floor(q);
				vec2 o_ = fract(q) - 0.5 - 0.28 * vec2(h1(c_.x * 3.1 + c_.y * 7.7) - 0.5, h1(c_.x * 5.3 + c_.y * 2.9) - 0.5);
				a = mix(a, a * vec3(0.78, 0.58, 0.46), smoothstep(0.24, 0.15, length(o_)) * step(length(q + vec2(0.0, 0.3)), 2.4) * 0.8);
			}
		}
		a = mix(b0, clamp(a, 0.0, 1.0), seen_);
	}
	a = pow(max(a, 0.0), vec3(2.2));
	if (m == 0.0) { a *= shirt; }
	// Haut, Stoff, Haare: jedes mit eigenem Licht
	float skin_ = m == 1.0 || m == 5.0 ? 1.0 : 0.0;
	float eye_ = m == 9.0 || (m == 3.0 && body_part > 4.5) ? 1.0 : 0.0;
	float fabric = (m == 0.0 || m == 10.0 || m == 2.0) && body_part < 5.0 && eye_ < 0.5 ? 1.0 : 0.0;
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 nw = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	ALBEDO = a;
	SKYLIGHT(a, around(nw, night) * AMB * mix(1.0, 0.95, night));
	EMISSION += a * vec3(0.16, 0.045, 0.02) * skin_ * (1.0 - night * 0.6);            // durchscheinende Haut
	EMISSION += a * sky_low.rgb * pow(1.0 - nv, 3.0) * mix(0.30, 0.16, skin_) * (1.0 - night * 0.7);   // Flaum am Rand
	vec3 rw = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	EMISSION += mirror(rw, 0.12, night) * eye_ * (0.05 + 0.6 * pow(1.0 - nv, 5.0));
	float hard = m == 14.0 ? smoothstep(0.45, 0.85, UV.x) : 0.0;          // Helm, Krone, Eis
	ROUGHNESS = mix(mix(mix(0.85, 0.55, skin_), 0.18, eye_), 0.35, hard);
	SPECULAR = mix(mix(mix(0.10, 0.22, skin_), 0.8, eye_), 0.5, hard);
	BACKLIGHT = vec3(0.0);
}

#include "res://shaders/licht.gdshaderinc"
