// Runde „Remake“, Fassung kunterbunt: gemalte Cartoon-Muster stehen im Vordergrund (tools/bunt.py), Licht und Glanz halten sich zurück.
// Auf dem PC (Forward+) ist das Himmelslicht echtes Umgebungslicht: Ecken werden von selbst dunkler, Farben strahlen auf Nachbarn ab.
// Im Browser wird es aufgemalt. farbe ist die Oberfläche, licht das Himmelslicht.
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
#define SKYLIGHT(farbe, licht) EMISSION += (farbe) * (licht)
#else
#define FINE
global uniform float himmel;      // wie viel Himmelslicht gegen die Sonne, setzt Fine.mood()
#define SKYLIGHT(farbe, licht) IRRADIANCE = vec4((farbe) * (licht) * himmel / max(ALBEDO, vec3(0.0005)), 1.0)
#endif
global uniform vec4 sky_top : source_color;
global uniform vec4 sky_low : source_color;
global uniform sampler2DArray bunt : repeat_enable, filter_linear_mipmap;     // r gemalte Schattierung, g Motiv in Zweitfarbe, b Zufall je Brett oder Stein
// 0 Bretter 1 Schindeln 2 Ziegel 3 Putz 4 Sterne 5 Punkte 6 Kringel 7 Rauten 8 Wellen 9 Flicken 10 Blech 11 Blätter 12 Pinsel 13 Waffel 14 Löckchen 15 Konfetti, Leute: 16 Strick 17 Jeans 18 Haar 19 Stroh, Landschaft: 20 Felsen 21 Eis 22 Rinde 23 Gesteinsbänder, unter 0 kein Muster

global uniform float muster;      // 1 = Muster und Unebenheiten (Grafikstufe 2 und 3), 0.6 = nur Muster (1), 0 = nichts davon (0)
const float AMB = 0.94;       // so kräftig ist das Schattenlicht

// Licht aus der Umgebung: oben Himmel, unten warmer Widerschein der Wiese
vec3 around(vec3 n, float dark) {
	float lit = mix(1.0, 0.46, dark);
	vec3 up = mix(sky_top.rgb, vec3(0.66, 0.74, 1.0) * lit, 0.75) * 1.08;
	vec3 side = mix(sky_low.rgb, vec3(0.90, 0.76, 0.86) * lit, 0.6);
	vec3 low = vec3(0.92, 0.72, 0.50) * lit;
	vec3 c = mix(side, up, clamp(n.y, 0.0, 1.0));
	return mix(c, low, clamp(-n.y, 0.0, 1.0) * 0.75);
}

// Was sich in Lack und Metall spiegelt: heller Himmel, dunkler Horizontstreifen, Wiese
vec3 mirror(vec3 r, float rough, float dark) {
	float b = mix(0.05, 0.75, rough);
	vec3 sky = mix(sky_low.rgb, sky_top.rgb, smoothstep(0.0, 0.85, r.y));
	float puff = sin(r.x * 5.0 + r.z * 2.0) * sin(r.z * 4.3 - r.x * 1.7 + 1.0);
	sky = mix(sky, vec3(1.15) * mix(1.0, 0.25, dark), smoothstep(0.15, 0.55 + rough, puff) * smoothstep(0.10, 0.45, r.y) * 0.75);
	vec3 low = vec3(0.20, 0.24, 0.13) * mix(1.0, 0.25, dark);
	return mix(low, sky, smoothstep(-b, b, r.y - 0.03));
}

// Unebenheit aus einer Höhe, ohne zweite Textur (Mikkelsen)
vec3 dent(vec3 n, vec3 pos, float h) {
	vec3 px = dFdx(pos);
	vec3 py = dFdy(pos);
	vec3 r1 = cross(py, n);
	vec3 r2 = cross(n, px);
	float det = dot(px, r1);
	vec3 g = sign(det) * (dFdx(h) * r1 + dFdy(h) * r2);
	vec3 r = abs(det) * n - g;
	float l = dot(r, r);
	return l > 1e-20 && l < 1e20 ? r * inversesqrt(l) : n;      // winzige Dreiecke haben keine Richtung
}

// Muster im Raum des Modells, von der Seite aufgelegt, auf die die Fläche schaut. Auf Dächern läuft es den Hang hinunter.
vec3 pelt(vec3 p, vec3 n, float layer) {
	if (layer < -0.5) { return vec3(0.5, 0.0, 0.5); }
	vec3 w = abs(n);
	w = max(w - 0.82 * max(w.x, max(w.y, w.z)), 0.0);
	w /= w.x + w.y + w.z + 1e-4;
	vec3 q = p / 1.6;
	bool cross_ = abs(n.x) > abs(n.z);
	vec2 ux = vec2(-q.z * sign(n.x), -q.y);
	vec2 uz = vec2(q.x * sign(n.z), -q.y);
	vec2 uy = cross_ ? vec2(-q.z, q.x) * sign(n.x) : vec2(q.x, q.z) * (n.z < 0.0 ? -1.0 : 1.0);
	vec3 dx = dFdx(q);
	vec3 dy = dFdy(q);
	vec3 s = vec3(0.0);
	if (w.x > 0.01) { s += w.x * textureGrad(bunt, vec3(ux, layer), dx.zy, dy.zy).rgb; }
	if (w.y > 0.01) { s += w.y * textureGrad(bunt, vec3(uy, layer), cross_ ? dx.zx : dx.xz, cross_ ? dy.zx : dy.xz).rgb; }
	if (w.z > 0.01) { s += w.z * textureGrad(bunt, vec3(uz, layer), dx.xy, dy.xy).rgb; }
	return s;
}

// Gemalter Schatten wird satter und kühler, gemaltes Licht wärmer, wie mit dem Pinsel gemischt
vec3 tint_by(vec3 a, float r, float much) {
	float d = (r - 0.5) * 2.0 * much;
	vec3 dark = a * a * vec3(0.52, 0.40, 0.58) + a * vec3(0.06, 0.03, 0.10);
	vec3 light = 1.0 - (1.0 - a) * vec3(0.30, 0.38, 0.52);
	return d < 0.0 ? mix(a, dark, min(1.0, -d * 1.25)) : mix(a, light, min(1.0, d * 1.15));
}

vec3 turn(vec3 c, float h) {
	const vec3 k = vec3(0.57735);
	float ca = cos(h * 6.28318);
	return clamp(c * ca + cross(k, c) * sin(h * 6.28318) + k * dot(k, c) * (1.0 - ca), 0.0, 1.0);
}

// Welches Muster passt zu dieser Farbe? Ergibt das Muster, die Zweitfarbe für die Motive und wie metallisch es ist.
float motif(vec3 c, float gloss, out vec3 duo, out float m) {
	float hi = max(c.r, max(c.g, c.b));
	float lo = min(c.r, min(c.g, c.b));
	float s = (hi - lo) / max(hi, 0.001);
	float h = 0.0;
	if (hi - lo > 0.001) {
		h = hi == c.r ? (c.g - c.b) / (hi - lo) : hi == c.g ? 2.0 + (c.b - c.r) / (hi - lo) : 4.0 + (c.r - c.g) / (hi - lo);
		h = fract(h / 6.0 + 1.0);
	}
	m = 0.0;
	duo = mix(c, vec3(1.0), 0.45);
	if (s < 0.17) {                                                   // Weiß, Creme, Grau
		if (hi > 0.84) { return 12.0; }
		if (gloss > 0.5) { m = 0.5; return 10.0; }
		return hi < 0.30 ? 10.0 : 2.0;
	}
	if (h > 0.035 && h < 0.135 && hi < 0.80 && gloss < 0.56) { return 0.0; }      // Holz
	if (h > 0.085 && h < 0.150 && s > 0.45 && gloss > 0.48) { m = 1.0; return -1.0; }      // Gold bleibt blank
	if (s < 0.30 && h > 0.04 && h < 0.18) { return gloss < 0.34 && hi > 0.6 ? 3.0 : 12.0; }             // Sandfarben: Putz mit Mauerwerk
	if (h > 0.66 && hi > 0.80 && s < 0.40) { return 14.0; }            // Zuckerwatte, rosa und fliederfarbenes Fell
	if (h < 0.035 || h > 0.94) { duo = vec3(1.0, 0.80, 0.30); return s > 0.50 ? 4.0 : 5.0; }      // Rot mit goldenen Sternen, Rosa mit Punkten
	if (h < 0.085) { duo = vec3(1.0, 0.86, 0.36); return 8.0; }       // Orange: Wellen
	if (h < 0.180) { duo = vec3(1.0, 0.70, 0.34); return 7.0; }       // Gelb: Rauten
	if (h < 0.420) { duo = mix(c, vec3(0.92, 0.92, 0.34), 0.75); return gloss < 0.24 ? 11.0 : 9.0; }      // Grün: Blätter, sonst Flicken
	if (h < 0.530) { duo = vec3(0.86, 1.0, 0.90); return 5.0; }       // Türkis: Punkte
	if (h < 0.700) { duo = hi < 0.45 ? vec3(0.98, 0.84, 0.40) : vec3(1.0, 0.86, 0.38); return 4.0; }      // Blau: Sterne
	if (h < 0.860) { duo = vec3(1.0, 0.66, 0.86); return hi < 0.45 ? 1.0 : 6.0; }      // Lila: Kringel, dunkles Lila: Dachschindeln
	duo = vec3(1.0, 0.94, 0.66);
	return 5.0;                                                        // Pink: Punkte
}
