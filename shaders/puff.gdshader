shader_type spatial;
render_mode unshaded, shadows_disabled;
// Wölkchen, Tropfen und Funken: oben hell, unten in ihrer eigenen Farbe schattig, am Rand ein Lichtsaum. So wirken sie rund statt wie Papierscheiben.
uniform float glow = 0.0;
varying vec3 wn;
void vertex() { wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec3 c = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045)));
	float up = normalize(wn).y * 0.5 + 0.5;
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.5);
	vec3 deep = c * mix(vec3(0.50, 0.56, 0.74), c, 0.35);
	ALBEDO = mix(mix(deep, c * 1.06, smoothstep(0.15, 0.75, up)) + rim * 0.10 * c, c * 1.15, glow);
}
