shader_type spatial;
render_mode blend_mix, unshaded, depth_draw_never, cull_disabled;
// Weicher Schatten unter den Gästen in der Ferne. Selber Aufbau der Daten wie crowd_far.gdshader.
global uniform float gtime;
global uniform float night;
uniform float since = 0.0;
varying float k;

void vertex() {
	vec3 p = VERTEX;
	k = 1.0 - min(1.0, length(p.xz) / 0.42);
	if (MODEL_MATRIX[3].y > 0.25) { p *= 0.0; }          // wer auf einer Bahn sitzt, wirft hier keinen
	vec3 c0 = MODEL_MATRIX[0].xyz;
	vec3 c2 = MODEL_MATRIX[2].xyz;
	vec2 skew = MODEL_MATRIX[1].xz;
	vec2 go = skew * 20.0 * (gtime - since) - skew * p.y;
	float s2 = max(dot(c0, c0), 1e-8);
	p.x += dot(c0.xz, go) / s2;
	p.z += dot(c2.xz, go) / s2;
	VERTEX = p;
}

void fragment() {
	ALBEDO = vec3(0.05, 0.06, 0.10);
	ALPHA = smoothstep(0.0, 0.75, k) * mix(0.42, 0.25, night);
}
