shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
uniform vec2 cells = vec2(8.0, 4.0);
varying float idx;
void vertex() {
	idx = INSTANCE_CUSTOM.x;
	float s = length(MODEL_MATRIX[0].xyz);
	vec4 c = VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0);
	// aus der Ferne ein kleines bisschen größer, damit man das Bild noch erkennt
	s *= clamp(max(-c.z * 0.03, min(0.8, -c.z * 0.09)), 0.2, 1.7);
	POSITION = PROJECTION_MATRIX * (c + vec4(VERTEX.xy * s + vec2(0.0, s * 0.2), 0.0, 0.0));
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p - vec2(0.0, -0.1));
	float tail = max(abs(p.x) * 2.4 + (p.y - 0.98), -p.y + 0.4);
	float aa = 0.04;
	float a = max(smoothstep(0.86, 0.86 - aa, r), smoothstep(0.0, -aa, tail));
	vec2 q = (p - vec2(0.0, -0.1)) / 0.62 * 0.5 + 0.5;
	vec3 col = mix(vec3(1.0), vec3(0.86, 0.9, 1.0), smoothstep(0.74, 0.84, r));
	// Die Größe des Bildpunkts muss aus dem durchgehenden q kommen. Sonst greift die Karte am Rand des
	// Bildes zur kleinsten Fassung, in der alles zu Schwarz verschwimmt: Das war der dunkle Rahmen.
	vec2 dx = dFdx(q) / cells;
	vec2 dy = dFdy(q) / cells;
	float i = floor(idx + 0.5);
	vec2 cell = vec2(mod(i, cells.x), floor(i / cells.x));
	vec4 t = textureGrad(atlas, (cell + clamp(q, 0.03, 0.97)) / cells, dx, dy);
	vec2 e = abs(q - 0.5);
	float inside = 1.0 - smoothstep(0.455, 0.485, max(e.x, e.y));
	col = mix(col, t.rgb, t.a * inside);
	ALBEDO = col;
	ALPHA = a;
}
