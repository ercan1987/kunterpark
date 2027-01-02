// Weicher Spielzeug-Look: Vertexfarbe, gebackene Schattierung, Randlicht, Nachtleuchten.
// UV.y ab 2 = Lauflicht.
global uniform float night;
global uniform float gtime;
global uniform float spring;
global uniform float autumn;
global uniform float snow;
#include "res://shaders/deep.gdshaderinc"
#include "res://shaders/glanz.gdshaderinc"
uniform float swept = 0.0;   // Straßen und Parkplätze sind geräumt
uniform float leafy = 0.0;      // Bäume: Laub färbt sich mit der Jahreszeit
uniform float hue : hint_range(-1.0, 1.0) = 0.0;
uniform float ghost = 0.0;
uniform vec3 ghost_col : source_color = vec3(0.4, 1.0, 0.5);
uniform float flash = 0.0;
varying vec3 wp;
varying vec3 wn;

vec3 lin(vec3 s) { return pow(max(s, 0.0), vec3(2.2)); }

vec3 rot_hue(vec3 col, float h) {
	const vec3 k = vec3(0.57735);
	float ca = cos(h * 6.28318);
	return col * ca + cross(k, col) * sin(h * 6.28318) + k * dot(k, col) * (1.0 - ca);
}

// Gemeinsamer Ton: Grün ein wenig frischer, ganz Grelles ruhiger, sonst bleiben die Farben klar.
vec3 grade(vec3 c) {
	float hi = max(c.r, max(c.g, c.b));
	float lo = min(c.r, min(c.g, c.b));
	float s = (hi - lo) / max(hi, 0.001);
	float g = clamp((c.g - max(c.r, c.b)) * 3.0, 0.0, 1.0);
	c = mix(c, vec3(c.g * 0.60 + c.r * 0.30, c.g * 0.99, c.b * 0.92 + 0.02), g * 0.7);
	vec3 grey = vec3(dot(c, vec3(0.30, 0.55, 0.15)));
	c = mix(grey, c, 1.06 - 0.16 * smoothstep(0.55, 1.0, s));
	return clamp(c, 0.0, 1.0);
}

varying vec3 op;              // Ort und Richtung im Modell, darauf liegen die Muster
varying vec3 on;
varying flat float layer;   // Muster
varying flat vec3 duo;      // Farbe der Motive
varying float metal;
varying flat float big;     // Felswände und Berge tragen dasselbe Muster fünfmal so groß, Gestricktes an kleinen Figuren feiner
#ifdef LAUB
uniform sampler2D laub : repeat_disable, filter_linear_mipmap;
#endif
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
	op = VERTEX;
	on = NORMAL;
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
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	wn = dot(wn, wn) > 1e-12 ? normalize(wn) : vec3(0.0, 1.0, 0.0);
	layer = -1.0;
	big = 1.0;
	duo = vec3(0.0);
	metal = 0.0;
	if (!IN_SHADOW_PASS) {        // für Schatten zählt nur die Form
		float me_;
		vec3 du_;
		layer = motif(COLOR.rgb, UV.x, du_, me_);
		duo = du_;
		metal = me_;
		if (UV.y > 1.9 || UV.y < -0.5 || UV.y > 0.75 && UV.x > 0.55) { layer = -1.0; metal = 0.0; }      // Lauflichter und Gesichter
		if (leafy > 0.5 && layer != 0.0) { layer = -1.0; }                 // Laubkarten sind schon gemalt
		big = 1.0;
		if (UV.y < -1.5) { layer = floor(-UV.y - 1.5); if (layer > 63.5) { layer -= 64.0; big = 2.6; } else if (layer > 31.5) { layer -= 32.0; big = 0.2; } }                   // im Modell festgelegt (MeshKit.motif)
#ifdef WILD
		if (UV.y > -1.5) { layer = -1.0; }                                 // tools/muster.gd trägt ein, was wohin gehört
#endif
	}
}

void fragment() {
	vec3 wn_ = wn;
#if !defined(WILD) && !defined(LAUB)
	if (!FRONT_FACING) { wn_ = -wn; }      // Innenseiten bekommen ihr Licht von der richtigen Seite
#endif
	vec3 a = clamp(COLOR.rgb, 0.0, 1.0);      // an Dreiecksrändern rechnet die Kantenglättung sonst über das Ziel hinaus
#ifdef LAUB
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);      // die Karten leuchten wie eine Kugel, nicht wie Bretter
	float card = step(0.001, UV2.x);
	if (card > 0.5) {
		vec2 lf = texture(laub, UV2).rg;
		if (lf.r < 0.42) { discard; }
		a *= mix(0.62, 1.32, lf.g);
	}
#endif
#ifdef WILD
	if (!IN_SHADOW_PASS) {
		vec3 eye = CAMERA_POSITION_WORLD;
		vec3 d = focus - eye;
		float len = max(length(d), 0.01);
		float t = dot(wp - eye, d) / (len * len);
		// Von oben weicht alles direkt vor der Kamera aus. Läuft oder fährt man selbst, bleibt es stehen, sonst schaut man durch Felsen hindurch.
		float gap = length(wp - eye);
		float room = clamp(len * 0.25, 0.3, 3.2);
		float open_ = inner < 0.5 ? 1.0 - smoothstep(room * 0.75, room, gap) : 0.0;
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
	// Cartoon-Muster: erst die Zweitfarbe der Motive, dann jedes Brett und jeder Stein ein wenig anders, dann gemalte Schatten und Lichter
	float lay_ = muster < 0.5 ? -1.0 : layer;
	vec3 k = pelt(op * big, dot(on, on) > 1e-6 ? normalize(on) : vec3(0.0, 1.0, 0.0), lay_);
	if (lay_ > -0.5) {
		a = mix(a, duo * (0.55 + 0.45 * max(a.r, max(a.g, a.b))), k.g * (lay_ == 3.0 ? 0.0 : 0.88));
		float who_ = k.b - 0.5;
		bool solid = lay_ < 3.5 || lay_ > 6.5 && lay_ < 11.5 || lay_ == 13.0 || lay_ > 19.5;
		a = turn(a, who_ * (solid ? 0.10 : 0.0)) * (1.0 + who_ * (solid ? 0.26 : 0.0));
		if (lay_ == 3.0) { a = mix(a, a * (0.72 + 0.5 * turn(vec3(0.95, 0.62, 0.50), who_ * 0.5)), k.g); }
		a = tint_by(clamp(a, 0.0, 1.0), k.r, lay_ == 3.0 || lay_ == 12.0 ? 0.70 : 1.0);
	}
	float hi = max(a.r, max(a.g, a.b));
	float sat = hi - min(a.r, min(a.g, a.b));
	a = lin(a);
	float ao = clamp(COLOR.a, 0.0, 1.0);
	float gloss = clamp(UV.x, 0.0, 1.0);
	if (snow > 0.0 && UV.y < 0.05) {
		// Schnee bleibt oben liegen, auf Glattem und Leuchtendem nicht
		float up = smoothstep(0.62, 0.86, normalize(wn_).y + sin(wp.x * 5.1 + wp.z * 3.7) * 0.07);
		float cap = up * snow * (1.0 - swept) * (1.0 - smoothstep(0.6, 0.85, gloss)) * mix(0.52, 1.0, leafy);      // Bahnen und Buden sind nur überzuckert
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
	if (!(dot(NORMAL, NORMAL) > 0.2)) { NORMAL = VIEW; }      // entartete Dreiecke haben keine Richtung und gäben sonst weiße Flecken
	vec3 nw = dot(wn_, wn_) > 1e-6 ? normalize(wn_) : vec3(0.0, 1.0, 0.0);
	float away = distance(CAMERA_POSITION_WORLD, wp);
	float leaf_ = step(0.5, leafy);
	if (lay_ > -0.5 && away < 24.0 && muster > 0.7) { NORMAL = normalize(mix(NORMAL, dent(NORMAL, VERTEX, k.r * 0.010), smoothstep(24.0, 8.0, away))); }
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	#ifdef LAUB
	gloss *= 0.25 * card;
	ao = mix(ao, 1.0, 0.45);
	a *= 1.12;
#endif
	float shine = gloss * (layer > -0.5 ? 0.55 + 0.5 * k.r : 1.0);
	float rough = mix(0.92, 0.16, clamp(shine, 0.0, 1.0));
	// Schatten in den Ecken nie grau, sondern in der Farbe der Fläche
	vec3 occ = pow(vec3(ao), mix(vec3(1.0), vec3(0.55), a)) * 0.88 + 0.12;
	vec3 env_ = around(nw, night) * mix(1.0, 0.92, night);
	vec3 glint = vec3(0.0);
	if (gloss > 0.34 || metal > 0.0) {
		vec3 rw = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
		float fres = pow(1.0 - nv, 5.0);
		vec3 f = mix(vec3(0.045 + 0.95 * fres * (1.0 - rough)), a * 1.15 + fres * 0.5, metal);
		glint = mirror(rw, rough, night) * f * mix(smoothstep(0.30, 0.95, gloss) * 0.45, 1.0, metal) * mix(0.35, 1.0, ao);
	}
	ALBEDO = a * (1.0 - metal * 0.55) * mix(vec3(1.0), occ, 0.55);
	EMISSION = glint + a * lamp * mix(day_lamp, 1.25, night) + extra;
	EMISSION += a * sky_low.rgb * pow(1.0 - nv, 4.0) * 0.10 * ao * (1.0 - night * 0.7) * (0.4 + 0.6 * clamp(nw.y + 0.4, 0.0, 1.0));      // zarter Rand vor dem Himmel
	SKYLIGHT(a * (1.0 - metal * 0.55), env_ * occ * AMB);
	ROUGHNESS = rough;
	SPECULAR = mix(0.06, 0.34, gloss) + metal * 0.7;
	BACKLIGHT = vec3(0.55, 0.62, 0.10) * leaf_ * a.g * 1.6;
#ifdef WILD
	EMISSION += a * soft * mix(vec3(0.62, 0.62, 0.86), vec3(0.34), clamp(wn.y, 0.0, 1.0)) * (1.0 - night * 0.8);
	ALBEDO *= 1.0 - soft * 0.45;
#endif
	if (deep > 0.5) {   // Lichtnetz auf allem, was nach oben zeigt, und ein Hauch Blau
		EMISSION += a * vec3(0.7, 1.0, 1.0) * caustic(wp.xz + wp.y * 0.4, gtime * 0.45) * clamp(wn_.y, 0.0, 1.0) * 0.45 * (1.0 - night * 0.7);
		ALBEDO *= vec3(0.90, 0.99, 1.03);
	}
	if (ghost > 0.5) {
		ALBEDO = mix(ALBEDO, ghost_col, 0.55);
		EMISSION = ghost_col * (0.18 + 0.12 * sin(TIME * 5.0));
	}
	EMISSION += vec3(1.0, 0.95, 0.7) * flash * 0.5;
#ifdef FINE
	if (!(dot(NORMAL, NORMAL) > 0.2)) { NORMAL = VIEW; }
	if (!(ALBEDO.r + ALBEDO.g + ALBEDO.b >= 0.0)) { ALBEDO = vec3(0.1); }
	if (!(EMISSION.r + EMISSION.g + EMISSION.b >= 0.0)) { EMISSION = vec3(0.0); }
	if (!(IRRADIANCE.r + IRRADIANCE.g + IRRADIANCE.b >= 0.0)) { IRRADIANCE = vec4(0.5, 0.5, 0.5, 1.0); }
	EMISSION = min(EMISSION, vec3(8.0));
#endif
}

#include "res://shaders/licht.gdshaderinc"
