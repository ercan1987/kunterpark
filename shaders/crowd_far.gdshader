shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// Gäste von weitem (guest_tiny). Sie werden nur ein paarmal je Sekunde neu eingetragen und laufen dazwischen hier von selbst weiter:
// Die Hochachse der Matrix trägt in x und z das Tempo (mal 0.05), der Ort ist auf den Zeitpunkt „since“ zurückgerechnet. Siehe Crowd._slot().
// COLOR: Hemd, in a die Haarfarbe (4+4+3 Bit, plus 1), mit Minus davor lange Haare. CUSTOM wie in crowd.gdshader.
#include "res://shaders/glanz.gdshaderinc"
global uniform float gtime;
global uniform float night;
uniform float since = 0.0;
varying vec3 tint;
varying vec3 hemi;
varying float ao;

const float HIP = 0.283;
const float SHO = 0.531;
const float NEK = 0.590;

vec3 swing(vec3 p, float y, float a) { float c = cos(a); float s = sin(a); p.y -= y; return vec3(p.x, c * p.y - s * p.z + y, s * p.y + c * p.z); }

void vertex() {
	float part = floor(UV2.x + 0.5);
	float m = floor(UV2.y + 0.5);
	float st = floor(INSTANCE_CUSTOM.y + 0.5);
	float ph = fract(INSTANCE_CUSTOM.x);
	float t = gtime * 9.5 + ph * 40.0;
	float sd = (part == 1.0 || part == 4.0) ? 1.0 : -1.0;
	bool leg = part == 1.0 || part == 2.0;
	bool arm = part == 3.0 || part == 4.0;
	bool walk = st == 1.0 || st == 6.0 || st == 12.0 || st == 16.0 || (st >= 18.0 && st < 24.0) || st == 26.0 || st == 28.0 || st == 31.0;
	vec3 p = VERTEX;
	float hop = 0.0;
	float hair = COLOR.a;
	if (m == 8.0 && hair > 0.0) { p = vec3(0.0, 0.8, 0.0); }        // kurze Haare: der lange Teil verschwindet im Kopf
	if (walk) {
		hop = abs(sin(t)) * 0.05;
		if (leg) { p = swing(p, HIP, sin(t) * 0.8 * sd); }
		if (arm) { p = swing(p, SHO, sin(t) * 0.65 * sd); }
	} else if (st == 2.0 || st == 3.0 || st == 29.0 || st == 32.0) {
		hop = 0.057;
		if (leg) { p = swing(p, HIP, -1.45); }
		if (arm) { p = swing(p, SHO, st == 3.0 ? -2.75 + sin(t * 1.4 + p.x) * 0.22 : -1.0); }
	} else if (st == 4.0 || st == 8.0) {
		hop = abs(sin(t * 0.8)) * 0.18;
		if (arm) { p = swing(p, SHO, -2.7 + sin(t * 1.6) * 0.3); }
	} else if (st == 9.0 && part == 4.0) {
		p = swing(p, SHO, -2.6 + sin(t * 1.3) * 0.4);
	} else if (st == 13.0 && !leg) {
		p = swing(p, HIP, 0.8);
	}
	p.y += hop;
	// Tempo auspacken und den Ort nachführen
	vec3 c0 = MODEL_MATRIX[0].xyz;
	vec3 c2 = MODEL_MATRIX[2].xyz;
	vec2 skew = MODEL_MATRIX[1].xz;
	vec2 go = skew * 20.0 * (gtime - since) - skew * p.y;
	float s2 = max(dot(c0, c0), 1e-8);
	p.x += dot(c0.xz, go) / s2;
	p.z += dot(c2.xz, go) / s2;
	VERTEX = p;

	ao = UV.x;
	vec3 a = COLOR.rgb;
	float sk = INSTANCE_CUSTOM.z >= 2.0 ? INSTANCE_CUSTOM.z - 2.0 : INSTANCE_CUSTOM.z;
	float pa = INSTANCE_CUSTOM.w > 1.5 ? fract(INSTANCE_CUSTOM.w) : INSTANCE_CUSTOM.w;
	if (m == 0.0) { a = mix(vec3(dot(a, vec3(0.3, 0.55, 0.15))), a, 0.80) * 0.97; }
	else if (m == 1.0) { a = mix(vec3(0.98, 0.80, 0.67), vec3(0.60, 0.41, 0.31), sk); }
	else if (m == 2.0) { a = pa < 0.25 ? vec3(0.38, 0.48, 0.66) : pa < 0.5 ? vec3(0.76, 0.63, 0.46) : pa < 0.75 ? vec3(0.44, 0.56, 0.50) : vec3(0.60, 0.44, 0.52); }
	else if (m == 3.0) { a = part > 4.5 ? vec3(0.12, 0.09, 0.12) : ph < 0.4 ? vec3(0.86, 0.42, 0.38) : ph < 0.7 ? vec3(0.36, 0.50, 0.66) : vec3(0.93, 0.78, 0.46); }
	else {
		float h = floor(abs(hair) + 0.5) - 1.0;
		a = vec3(floor(h / 128.0) / 15.0, mod(floor(h / 8.0), 16.0) / 15.0, mod(h, 8.0) / 7.0);
		a = mix(vec3(dot(a, vec3(0.3, 0.55, 0.15))), a, 0.74) * 0.80 + vec3(0.165, 0.135, 0.135);
	}
	tint = pow(a, vec3(2.2));
	vec3 wn = normalize(c0 * NORMAL.x + vec3(0.0, sqrt(s2), 0.0) * NORMAL.y + c2 * NORMAL.z);
	hemi = around(wn, night);
}

void fragment() {
	ALBEDO = tint * mix(0.75, 1.0, ao);
	ROUGHNESS = 0.9;
	SPECULAR = 0.08;
	EMISSION = tint * hemi * ao * AMB * mix(1.0, 0.95, night);
	BACKLIGHT = vec3(0.0);
}

#include "res://shaders/licht.gdshaderinc"
