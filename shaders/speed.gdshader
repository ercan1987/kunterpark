shader_type canvas_item;
// Tempostreifen am Bildrand beim Mitfahren
uniform float power = 0.0;
uniform float aspect = 1.7;
void fragment() {
	vec2 p = (UV - 0.5) * vec2(aspect, 1.0);
	float r = length(p);
	float a = atan(p.y, p.x);
	float k = floor(a * 28.0);
	float h = fract(sin(k * 91.7) * 4375.5);
	float t = fract(h * 7.0 + TIME * (1.6 + h * 1.4));
	float line = smoothstep(0.5, 0.0, abs(fract(a * 28.0) - 0.5) * (1.3 + 2.0 * h)) * step(0.45, h);
	float seg = smoothstep(t * 0.9 + 0.1, t * 0.9 + 0.35, r) * smoothstep(t * 0.9 + 0.75, t * 0.9 + 0.4, r);
	COLOR = vec4(1.0, 1.0, 1.0, line * seg * smoothstep(0.32, 0.8, r) * power * 0.75);
}
