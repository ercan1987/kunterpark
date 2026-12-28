// Unterwasserwelt: Lichtnetz der Wellen und Seegrasflecken
global uniform float deep;       // 1 = wir sind unter Wasser
float caustic(vec2 q, float t) {
	vec2 p = mod(q * 0.42, 6.28318) - 250.0;
	vec2 i = p;
	float c = 1.0;
	for (int n = 0; n < 3; n++) {
		float tt = t * (1.0 - 3.5 / float(n + 1));
		i = p + vec2(cos(tt - i.x) + sin(tt + i.y), sin(tt - i.y) + cos(tt + i.x));
		c += 1.0 / length(vec2(p.x / (sin(i.x + tt) / 0.005), p.y / (cos(i.y + tt) / 0.005)));
	}
	c = 1.17 - pow(c / 3.0, 1.4);
	return clamp(pow(abs(c), 8.0) * 2.4, 0.0, 1.0);
}
float weeds(vec2 p) { return sin(p.x * 0.17 + sin(p.y * 0.13) * 1.5) * cos(p.y * 0.15 + 1.0) * 0.5 + 0.5; }
