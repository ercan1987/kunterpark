// Wiese im Filmlook. Boden und Halme rechnen mit derselben Farbe, so wachsen sie ineinander.
float mhash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float mnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mhash(i), mhash(i + vec2(1, 0)), f.x), mix(mhash(i + vec2(0, 1)), mhash(i + vec2(1, 1)), f.x), f.y);
}
vec3 meadow_col(vec2 p) {
	float a = mnoise(p * 0.055 + 3.0);
	float b = mnoise(p * 0.21 + 11.0);
	float c = mnoise(p * 0.8);
	vec3 col = mix(vec3(0.53, 0.63, 0.39), vec3(0.67, 0.73, 0.47), smoothstep(0.25, 0.75, a * 0.6 + b * 0.4));
	col = mix(col, vec3(0.80, 0.80, 0.56), smoothstep(0.55, 0.85, b * 0.55 + a * 0.45) * 0.55);
	col = mix(col, vec3(0.46, 0.58, 0.39), smoothstep(0.62, 0.30, c) * 0.22);
	return col;
}
// langsam ziehende Wolkenschatten, 1 = Sonne
float cloud_sun(vec2 p, float t) {
	float n = mnoise(p * 0.018 + vec2(t * 0.012, t * 0.007)) * 0.7 + mnoise(p * 0.05 + vec2(t * 0.02, 0.0)) * 0.3;
	return mix(0.80, 1.0, smoothstep(0.34, 0.52, n));
}
