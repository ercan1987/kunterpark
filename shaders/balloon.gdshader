shader_type spatial;
render_mode diffuse_lambert_wrap, specular_schlick_ggx;
// Luftballon an der Schnur. Die Schnur hängt an der Hand, der Ballon zieht träge hinterher und pendelt.
// CUSTOM: x, z wohin der Ballon gerade zurückhängt; y Haltung + 0.9 * Phase; w Windstärke
global uniform float gtime;
varying float string;
varying vec3 view_n;
const vec3 HAND = vec3(0.285, 0.40, 0.03);
const float TOP = 1.62;

mat3 rx(float a) { float c = cos(a); float s = sin(a); return mat3(vec3(1, 0, 0), vec3(0, c, s), vec3(0, -s, c)); }

void vertex() {
	float st = floor(INSTANCE_CUSTOM.y);
	float ph = fract(INSTANCE_CUSTOM.y) / 0.9;
	float t = gtime * 9.5 + ph * 40.0;
	string = step(3.5, UV2.y);
	// so bewegt sich die Hand (wie im Figuren-Shader)
	vec3 hand = HAND;
	vec3 sho = vec3(0.0, 0.531, 0.0);
	if (st == 1.0) { hand = rx(-0.55 + sin(t) * 0.28) * (hand - sho) + sho; hand.y += abs(sin(t)) * 0.045; }
	else if (st == 2.0 || st == 3.0) { hand = rx(-1.0) * (hand - sho) + sho + vec3(0.0, 0.05, 0.0); }
	else { hand = rx(-0.35 + sin(t * 0.2) * 0.08) * (hand - sho) + sho; }
	float u = clamp((VERTEX.y - HAND.y) / (TOP - HAND.y), 0.0, 1.0);
	vec2 off = INSTANCE_CUSTOM.xz;
	float slow = gtime * 1.7 + ph * 31.0;
	vec2 sway = vec2(sin(slow) * 0.085 + sin(slow * 2.3 + 1.0) * 0.03, cos(slow * 0.83 + 2.0) * 0.075) * (0.6 + INSTANCE_CUSTOM.w);
	vec2 tip = off + sway;
	float len = length(tip);
	// Schnur: unten steil aus der Hand, oben biegt sie sich zum Ballon, mit einer kleinen Welle, die hinaufläuft
	float bend = u * u * (3.0 - 2.0 * u) * 0.45 + u * 0.55;
	vec3 c = hand + vec3(tip.x * bend, u * (TOP - HAND.y) * sqrt(max(0.15, 1.0 - len * len * 0.55)), tip.y * bend);
	float wave = sin(u * 7.0 - gtime * 3.4 + ph * 9.0) * 0.035 * u * (1.0 - u) * 4.0 * (0.4 + len);
	c.x += wave;
	c.z += wave * 0.6;
	vec3 lean = normalize(vec3(tip.x * 0.55, 1.0, tip.y * 0.55));      // der Ballon neigt sich in Zugrichtung
	vec3 side = normalize(cross(lean, vec3(0.0, 0.0, 1.0)));
	mat3 m = mat3(side, lean, cross(side, lean));
	vec3 p = VERTEX - vec3(HAND.x, 0.0, HAND.z);
	if (string > 0.5) {
		VERTEX = c + vec3(p.x, 0.0, p.z);
	} else {
		float puff = 1.0 + sin(gtime * 2.1 + ph * 20.0) * 0.018;
		vec3 q = vec3(p.x * puff, p.y - TOP, p.z * puff);
		vec3 top = hand + vec3(tip.x, (TOP - HAND.y) * sqrt(max(0.15, 1.0 - len * len * 0.55)), tip.y);
		VERTEX = top + m * q;
		NORMAL = m * NORMAL;
	}
}

void fragment() {
	vec3 a = COLOR.rgb;
	if (string > 0.5) {
		ALBEDO = vec3(0.97, 0.95, 0.90);
		ROUGHNESS = 0.9;
	} else {
		float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
		ALBEDO = mix(a, a * 1.25 + 0.10, f * 0.75);
		ROUGHNESS = 0.16;
		SPECULAR = 0.65;
		EMISSION = a * 0.10 + a * f * 0.18;
	}
}
