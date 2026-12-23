shader_type sky;
global uniform float night;
uniform vec3 top : source_color = vec3(0.25, 0.62, 0.98);
uniform vec3 horizon : source_color = vec3(0.80, 0.94, 1.0);
uniform vec3 sun_dir = vec3(0.3, 0.6, 0.4);
uniform vec3 sun_col : source_color = vec3(1.0, 0.92, 0.7);
float hash(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
void sky() {
	float h = clamp(EYEDIR.y, 0.0, 1.0);
	vec3 c = mix(horizon, top, pow(h, 0.55));
	float s = max(dot(EYEDIR, normalize(sun_dir)), 0.0);
	c += sun_col * (pow(s, 6.0) * 0.16 + smoothstep(0.9975, 0.9985, s) * 1.2);
	if (night > 0.2 && h > 0.02) {
		vec3 q = EYEDIR * 90.0; vec3 i = floor(q);
		float st = hash(i);
		float d = length(fract(q) - 0.5);
		c += step(0.985, st) * smoothstep(0.35, 0.05, d) * (night - 0.2) * (0.6 + 0.4 * sin(TIME * 2.0 + st * 900.0));
	}
	COLOR = c;
}
