// Neue Oberflächen (Runde „Remake“): gemeinsames Licht für alles, was gebaut ist oder läuft.
// Weicher, farbiger Übergang in den Schatten, Himmel und Wiese spiegeln sich, Stoffe aus einer Textur mit vier Mustern.
global uniform vec4 sky_top : source_color;
global uniform vec4 sky_low : source_color;
global uniform sampler2D stoff : repeat_enable, filter_linear_mipmap;     // r Holz, g Stoff, b Putz, a Stein

global uniform float muster;      // 1 = mit Mustern und Unebenheiten (Grafikstufe 2 und 3), 0 = schnell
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
	return normalize(abs(det) * n - g);
}

// Muster im Raum des Modells, von der Seite aufgelegt, auf die die Fläche schaut. Seiten bekommen stehende Fasern.
vec4 pelt(vec3 p, vec3 n) {
	if (muster < 0.5) { return vec4(0.5); }
	vec3 q = p / 1.6;
	vec3 w = abs(n);
	w = max(w - 0.35 * max(w.x, max(w.y, w.z)), 0.0);
	w /= w.x + w.y + w.z + 1e-4;
	vec2 dx = dFdx(q.xy); vec2 dy = dFdy(q.xy);
	float zx = dFdx(q.z); float zy = dFdy(q.z);
	vec4 s = vec4(0.0);
	if (w.x > 0.02) { s += w.x * textureGrad(stoff, q.yz, vec2(dx.y, zx), vec2(dy.y, zy)); }
	if (w.y > 0.02) { s += w.y * textureGrad(stoff, q.xz + 0.37, vec2(dx.x, zx), vec2(dy.x, zy)); }
	if (w.z > 0.02) { s += w.z * textureGrad(stoff, q.yx + 0.71, dx.yx, dy.yx); }
	return s;
}

// Woraus ist das? Aus Farbe und Glanz des Modells geschätzt: x Holz, y Stoff, z Lack und Putz, w Stein; m Metall
vec4 matter(vec3 c, float gloss, out float m) {
	float hi = max(c.r, max(c.g, c.b));
	float lo = min(c.r, min(c.g, c.b));
	float s = (hi - lo) / max(hi, 0.001);
	float warm = step(c.b, c.g) * step(c.g, c.r);
	float tone = (c.g - lo) / max(hi - lo, 0.001);        // 0 rot, 1 gelb
	float wood = warm * smoothstep(0.26, 0.38, s) * smoothstep(0.86, 0.76, hi) * smoothstep(0.24, 0.36, tone) * smoothstep(0.86, 0.70, tone) * smoothstep(0.62, 0.50, gloss);
	float gold = warm * smoothstep(0.45, 0.58, s) * smoothstep(0.66, 0.78, hi) * smoothstep(0.52, 0.62, tone) * smoothstep(0.93, 0.84, tone) * smoothstep(0.44, 0.52, gloss);
	float steel = smoothstep(0.20, 0.12, s) * smoothstep(0.52, 0.62, gloss) * smoothstep(0.30, 0.45, hi) * smoothstep(0.93, 0.86, hi);
	m = max(gold, steel);
	float rock = smoothstep(0.24, 0.16, s) * smoothstep(0.38, 0.28, gloss) * smoothstep(0.90, 0.80, hi);
	float weave = (1.0 - wood) * (1.0 - rock) * smoothstep(0.42, 0.32, gloss) * smoothstep(0.22, 0.38, s) * smoothstep(0.02, 0.08, gloss);
	weave *= 1.0 - warm * smoothstep(0.22, 0.30, s) * smoothstep(0.72, 0.60, s) * smoothstep(0.20, 0.32, tone) * smoothstep(0.80, 0.70, tone);      // Haut ist kein Stoff
	return vec4(wood, weave, max(0.0, 1.0 - wood - rock - weave) , rock) * (1.0 - m);
}
