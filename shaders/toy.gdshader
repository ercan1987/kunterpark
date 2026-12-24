shader_type spatial;
render_mode diffuse_lambert_wrap, specular_schlick_ggx, cull_back;
// Weicher Spielzeug-Look: Vertexfarbe, gebackene Schattierung, Randlicht, Nachtleuchten.
// tier 1 = Super (Chrom), tier 2 = Mega (Gold und Regenbogenglanz). UV.y ab 2 = Lauflicht.
global uniform float night;
global uniform float spring;
global uniform float autumn;
global uniform float snow;
uniform float leafy = 0.0;      // Bäume: Laub färbt sich mit der Jahreszeit
uniform float hue : hint_range(-1.0, 1.0) = 0.0;
uniform float tier = 0.0;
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

vec3 rainbow(float h) { return clamp(abs(fract(h + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0); }

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 a = COLOR.rgb;
	if (hue != 0.0) { a = clamp(rot_hue(a, hue), 0.0, 1.0); }
	if (leafy > 0.9 && autumn + spring > 0.0) {
		float leaf = smoothstep(0.02, 0.14, a.g - max(a.r, a.b));
		float who = fract(sin(dot(floor(wp.xz * 0.22), vec2(12.9, 78.2))) * 437.5);
		vec3 au = who < 0.35 ? vec3(1.0, 0.62, 0.16) : who < 0.7 ? vec3(0.93, 0.40, 0.18) : vec3(1.0, 0.80, 0.25);
		a = mix(a, au * (0.45 + a.g * 0.62), leaf * autumn * 0.92);
		a = mix(a, mix(vec3(1.0, 0.60, 0.80), vec3(1.0, 0.78, 0.90), step(0.7, who)) * (0.72 + a.g * 0.42), leaf * spring * step(0.42, who) * 0.85);
	}
	float hi = max(a.r, max(a.g, a.b));
	float sat = hi - min(a.r, min(a.g, a.b));
	a = lin(a);
	a = mix(vec3(dot(a, vec3(0.2126, 0.7152, 0.0722))), a, 0.86) * 0.95 + 0.018;
	float ao = COLOR.a;
	float gloss = UV.x;
	if (snow > 0.0 && UV.y < 0.05) {
		// Schnee bleibt oben liegen, auf Glattem und Leuchtendem nicht
		float up = smoothstep(0.62, 0.86, normalize(wn).y + sin(wp.x * 5.1 + wp.z * 3.7) * 0.07);
		float cap = up * snow * (1.0 - smoothstep(0.6, 0.85, gloss)) * mix(0.88, 1.0, leafy);
		// graue Fahrbahnen sind geräumt
		vec3 q = COLOR.rgb;
		float qh = max(q.r, max(q.g, q.b));
		cap *= 1.0 - 0.85 * step(qh, 0.52) * step(qh - min(q.r, min(q.g, q.b)), 0.2);
		a = mix(a, vec3(0.86, 0.92, 1.0), cap);
		gloss = mix(gloss, 0.15, cap);
		if (leafy > 0.5) { a = mix(a, a * 0.75 + vec3(0.13, 0.17, 0.2), snow * 0.5 * (1.0 - cap)); }
	}
	vec3 extra = vec3(0.0);
	if (tier > 0.5) {
		float trim = smoothstep(0.45, 0.2, sat) * smoothstep(0.55, 0.8, hi) * step(-0.001, UV.y);   // Augen bleiben weiß
		float band = pow(max(0.0, sin(dot(wp, vec3(0.35, 0.55, 0.35)) - TIME * 2.4)), 24.0);
		float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
		if (tier < 1.5) {
			a = mix(a * 1.08, vec3(0.62, 0.72, 0.86), trim);
			extra = vec3(0.55, 0.8, 1.0) * (band * 0.4 + fres * trim * 0.5);
			gloss = max(gloss, mix(0.7, 1.0, trim));
		} else {
			a = mix(a * 1.12, vec3(1.0, 0.56, 0.07), trim);
			extra = vec3(1.0, 0.62, 0.12) * trim * (0.2 + fres * 0.75) + rainbow(dot(wp, vec3(0.12)) - TIME * 0.35) * (band * 0.55 + fres * (1.0 - trim) * 0.4);
			gloss = max(gloss, mix(0.8, 1.0, trim));
			// Glitzern
			vec3 c = floor(wp * 9.0);
			float r = fract(sin(dot(c, vec3(12.99, 78.23, 37.72))) * 43758.5);
			extra += vec3(1.0, 0.95, 0.8) * step(0.985, r) * pow(max(0.0, sin(TIME * 3.0 + r * 900.0)), 8.0) * 1.2;
		}
	}
	float lamp = max(0.0, UV.y);
	if (UV.y > 4.0) {
		lamp = 0.0;
		extra = a * 1.5;
		ao = 1.0;
	} else if (UV.y > 1.9) {
		lamp = 0.0;
		a = lin(mix(rainbow(UV.y - TIME * 0.55), vec3(1.0), 0.15));
		extra = a * (0.55 + 0.75 * pow(0.5 + 0.5 * sin(UV.y * 25.13 - TIME * 7.0), 3.0) + night * 0.6);
		ao = 1.0;
	}
	ALBEDO = a * mix(vec3(0.55, 0.42, 0.62), vec3(1.0), ao) * mix(0.75, 1.0, ao);
	ROUGHNESS = mix(0.85, 0.18, gloss);
	SPECULAR = mix(0.25, 0.6, gloss);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = a * rim * 0.22 * (1.0 - night * 0.6) + a * lamp * mix(0.12, 1.25, night) + extra * mix(1.0, 0.8, night);
	if (ghost > 0.5) {
		ALBEDO = mix(ALBEDO, ghost_col, 0.55);
		EMISSION = ghost_col * (0.18 + 0.12 * sin(TIME * 5.0));
	}
	EMISSION += vec3(1.0, 0.95, 0.7) * flash * 0.5;
}
