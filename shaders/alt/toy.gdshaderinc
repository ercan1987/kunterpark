// Weicher Spielzeug-Look: Vertexfarbe, gebackene Schattierung, Randlicht, Nachtleuchten.
// UV.y ab 2 = Lauflicht.
global uniform float night;
global uniform float gtime;
global uniform float spring;
global uniform float autumn;
global uniform float snow;
#include "res://shaders/deep.gdshaderinc"
uniform float swept = 0.0;   // Straßen und Parkplätze sind geräumt
uniform float leafy = 0.0;      // Bäume: Laub färbt sich mit der Jahreszeit
uniform float hue : hint_range(-1.0, 1.0) = 0.0;
uniform float ghost = 0.0;
uniform vec3 ghost_col : source_color = vec3(0.4, 1.0, 0.5);
uniform float flash = 0.0;
varying vec3 wp;
varying vec3 wn;

vec3 lin(vec3 s) { return pow(s, vec3(2.2)); }

vec3 rot_hue(vec3 col, float h) {
	const vec3 k = vec3(0.57735);
	float ca = cos(h * 6.28318);
	return col * ca + cross(k, col) * sin(h * 6.28318) + k * dot(k, col) * (1.0 - ca);
}

// Filmfarben: Grelles wird ruhiger, Grün wärmer, Weiß cremig. So passen alle Modelle zusammen.
vec3 grade(vec3 c) {
	float hi = max(c.r, max(c.g, c.b));
	float lo = min(c.r, min(c.g, c.b));
	float s = (hi - lo) / max(hi, 0.001);
	float g = clamp((c.g - max(c.r, c.b)) * 3.0, 0.0, 1.0);
	c = mix(c, vec3(c.g * 0.80 + 0.03, c.g * 0.94, c.b * 0.80), g * 0.75);
	vec3 grey = vec3(dot(c, vec3(0.30, 0.55, 0.15)));
	c = mix(grey, c, 1.0 - 0.44 * smoothstep(0.22, 0.95, s));
	c = mix(c, vec3(0.96, 0.92, 0.85) * dot(c, vec3(0.34)), 0.10 * s);   // alle Farben ein wenig zusammenrücken
	return c * vec3(0.965, 0.945, 0.915);
}

varying vec3 hemi;
#ifdef WILD
// Landschaft (Wilds): Pflanzen und Verwehungen ducken sich beim Bauen und vor der eigenen Figur; was der Kamera im Weg steht, löst sich auf
global uniform float crouch;
global uniform vec3 walker;
global uniform vec3 focus;
uniform float inner = 0.0;
uniform float sway = 0.0;
uniform float soft = 0.0;             // Wolken: Schatten bleiben hell
uniform vec3 tone = vec3(1.0);        // Schnee und Wolken sonst zu grell
varying float shade_h;
#endif

void vertex() {
#ifdef WILD
	{
		vec3 r = MODEL_MATRIX[3].xyz;
		if (inner > 0.5) { VERTEX.y *= (1.0 - 0.80 * crouch) * mix(0.10, 1.0, smoothstep(0.7, 2.4, distance(walker.xz, r.xz))); }
		float sw = max(0.0, VERTEX.y - 0.15) * 0.030 * sway;
		VERTEX.x += sin(gtime * 1.2 + r.x * 0.45 + r.z * 0.3 + VERTEX.y * 0.6) * sw;
		VERTEX.z += sin(gtime * 0.95 + r.z * 0.5 + VERTEX.y * 0.8) * sw;
		float who = fract(sin(dot(floor(r.xz * 3.0), vec2(12.9, 78.2))) * 437.5);
		COLOR.rgb *= (vec3(0.93, 0.95, 0.93) + 0.14 * who) * tone;      // keine zwei Pflanzen sind genau gleich hell
	}
#else
	if (UV.y < 1.9) { COLOR.rgb = grade(COLOR.rgb); }
#endif
	if (leafy > 0.5) {   // Laub wiegt sich leicht
		vec3 r = MODEL_MATRIX[3].xyz;
		float sw = max(0.0, VERTEX.y - 0.9) * 0.022;
		VERTEX.x += sin(gtime * 1.1 + r.x * 0.35 + r.z * 0.2 + VERTEX.y) * sw;
		VERTEX.z += sin(gtime * 0.9 + r.z * 0.4 + VERTEX.y * 1.3) * sw;
	}
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	hemi = mix(vec3(0.50, 0.40, 0.29), vec3(0.52, 0.62, 0.76), wn.y * 0.5 + 0.5);
}

void fragment() {
	vec3 a = COLOR.rgb;
#ifdef WILD
	if (!IN_SHADOW_PASS) {
		vec3 eye = CAMERA_POSITION_WORLD;
		vec3 d = focus - eye;
		float len = max(length(d), 0.01);
		float t = dot(wp - eye, d) / (len * len);
		float room = clamp(len * 0.25, 0.3, 3.2);
		float open_ = inner < 0.5 ? 1.0 - smoothstep(room * 0.75, room, length(wp - eye)) : 0.0;
		if (t > 0.0 && t < 0.94 && (inner < 0.5 || wp.y > 1.8 && t < 0.80)) { open_ = max(open_, 1.0 - smoothstep(0.10, 0.20, length(wp - (eye + d * t)) / len) ); }
		float dith = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		if (open_ > dith) { discard; }
	}
#endif
	if (hue != 0.0) { a = clamp(rot_hue(a, hue), 0.0, 1.0); }
	if (leafy > 0.9 && autumn + spring > 0.0) {
		float leaf = smoothstep(-0.05, 0.04, a.g - max(a.r, a.b));
		float who = fract(sin(dot(floor(wp.xz * 0.22), vec2(12.9, 78.2))) * 437.5);
		vec3 au = who < 0.35 ? vec3(0.98, 0.66, 0.30) : who < 0.7 ? vec3(0.90, 0.46, 0.28) : vec3(0.98, 0.80, 0.40);
		a = mix(a, au * (0.36 + a.g * 0.82), leaf * autumn * 0.92);
		a = mix(a, mix(vec3(1.0, 0.72, 0.82), vec3(1.0, 0.86, 0.91), step(0.7, who)) * (0.55 + a.g * 0.58), leaf * spring * step(0.42, who) * 0.85);
	}
	float hi = max(a.r, max(a.g, a.b));
	float sat = hi - min(a.r, min(a.g, a.b));
	a = lin(a);
	float ao = COLOR.a;
	float gloss = UV.x;
	if (snow > 0.0 && UV.y < 0.05) {
		// Schnee bleibt oben liegen, auf Glattem und Leuchtendem nicht
		float up = smoothstep(0.62, 0.86, normalize(wn).y + sin(wp.x * 5.1 + wp.z * 3.7) * 0.07);
		float cap = up * snow * (1.0 - swept) * (1.0 - smoothstep(0.6, 0.85, gloss)) * mix(0.88, 1.0, leafy);
		// graue Fahrbahnen sind geräumt
		vec3 q = COLOR.rgb;
		float qh = max(q.r, max(q.g, q.b));
		cap *= 1.0 - 0.85 * step(qh, 0.52) * step(qh - min(q.r, min(q.g, q.b)), 0.2);
#ifdef WILD
		cap *= 0.0;       // Modelle dort bringen ihren Schnee selbst mit
#endif
		a = mix(a, vec3(0.86, 0.92, 1.0), cap);
		gloss = mix(gloss, 0.15, cap);
		if (leafy > 0.5) { a = mix(a, a * 0.75 + vec3(0.13, 0.17, 0.2), snow * 0.5 * (1.0 - cap)); }
	}
	vec3 extra = vec3(0.0);
	float lamp = max(0.0, UV.y);
	float day_lamp = 0.22;
	if (UV.y > 4.0) {
		lamp = 0.0;
		extra = a * 1.5;
		ao = 1.0;
	} else if (UV.y > 1.9) {
		lamp = 0.0;
		a = vec3(1.0, 0.72, 0.36);
		extra = a * (0.55 + 0.75 * pow(0.5 + 0.5 * sin(UV.y * 25.13 - TIME * 7.0), 3.0) + night * 0.6);
		ao = 1.0;
	}
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	// weiches Himmelslicht von oben, warmes Licht vom Boden, dazu ein sonniger Rand
	float sh = mix(0.45, 1.0, ao);
	ALBEDO = a * mix(vec3(0.62, 0.50, 0.60), vec3(1.0), ao) * mix(0.82, 1.0, ao);
	EMISSION = a * hemi * sh * (1.0 - night * 0.75) + a * vec3(1.0, 0.86, 0.62) * rim * 0.34 * sh * (1.0 - night * 0.6) + a * lamp * mix(day_lamp, 1.25, night) + extra;
	ROUGHNESS = mix(0.95, 0.32, gloss);
	SPECULAR = mix(0.15, 0.5, gloss);
	ALBEDO *= 1.0 + ROUGHNESS;   // weiches Licht macht sonst dunkler
#ifdef WILD
	EMISSION += a * soft * mix(vec3(0.62, 0.62, 0.86), vec3(0.34), clamp(wn.y, 0.0, 1.0)) * (1.0 - night * 0.8);
	ALBEDO *= 1.0 - soft * 0.45;
#endif
	if (deep > 0.5) {   // Lichtnetz auf allem, was nach oben zeigt, und ein Hauch Blau
		EMISSION += a * vec3(0.7, 1.0, 1.0) * caustic(wp.xz + wp.y * 0.4, gtime * 0.45) * clamp(wn.y, 0.0, 1.0) * 0.45 * (1.0 - night * 0.7);
		ALBEDO *= vec3(0.90, 0.99, 1.03);
	}
	if (ghost > 0.5) {
		ALBEDO = mix(ALBEDO, ghost_col, 0.55);
		EMISSION = ghost_col * (0.18 + 0.12 * sin(TIME * 5.0));
	}
	EMISSION += vec3(1.0, 0.95, 0.7) * flash * 0.5;
}
