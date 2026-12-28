class_name ModelsFolk
extends RefCounted
## Die Leute im Park als glatte Sammelfiguren. part und Farben wie in ModelsFilm.body, damit Haltungen, Hüte und Kleidung weitergehen.
## STYLES: Spielarten desselben Entwurfs, zum Aussuchen über tools/figuren.tscn.
## head Halbachsen, box 2 = Ei bis 4 = weiches Kissen, jaw unten breiter (+) oder schmaler (-), leg/torso Länge, wide Breite des Körpers

const BASE := {"head": Vector3(0.262, 0.232, 0.236), "box": 2.0, "jaw": 0.0, "cheek": 0.075, "leg": 0.27, "torso": 0.30, "wide": 1.0, "arm": 1.0, "foot": 1.0,
	"eye": "dot", "es": Vector2(0.034, 0.045), "ex": 0.105, "ey": 0.11, "nose": 0.020, "ny": -0.12, "my": -0.27, "mw": 0.050, "blush": 1.0, "ear": 1.0, "brow": 1.0, "freck": false}
const STYLES := [
	{"name": "Klassik"},
	{"name": "Kulleraugen", "eye": "iris", "es": Vector2(0.056, 0.064), "ex": 0.092, "ey": 0.10, "nose": 0.022, "my": -0.32, "mw": 0.056},
	{"name": "Knopf", "head": Vector3(0.292, 0.246, 0.262), "cheek": 0.05, "leg": 0.20, "torso": 0.26, "wide": 1.02, "arm": 0.86, "es": Vector2(0.026, 0.033), "ex": 0.150, "ey": -0.12,
		"nose": 0.0, "my": -0.26, "mw": 0.032, "blush": 1.25, "ear": 0.0, "brow": 0.8},
	{"name": "Bohne", "head": Vector3(0.196, 0.250, 0.200), "cheek": 0.06, "jaw": 0.10, "leg": 0.38, "torso": 0.36, "wide": 0.86, "arm": 1.2, "foot": 0.95, "es": Vector2(0.026, 0.037), "ex": 0.078, "ey": 0.05,
		"nose": 0.022, "ny": -0.13, "my": -0.32, "mw": 0.048, "blush": 0.8},
	{"name": "Stupsnase", "head": Vector3(0.246, 0.226, 0.226), "cheek": 0.10, "leg": 0.30, "torso": 0.31, "wide": 1.10, "arm": 1.05, "foot": 1.16, "es": Vector2(0.029, 0.039), "ex": 0.088, "ey": 0.16,
		"nose": 0.044, "ny": -0.06, "my": -0.40, "mw": 0.066, "ear": 1.35, "blush": 0.9, "freck": true},
	{"name": "Kissen", "head": Vector3(0.246, 0.214, 0.216), "box": 3.3, "cheek": 0.0, "leg": 0.24, "torso": 0.28, "wide": 1.06, "arm": 0.95, "foot": 1.08, "es": Vector2(0.027, 0.046), "ex": 0.112, "ey": 0.04,
		"nose": 0.017, "ny": -0.18, "my": -0.34, "mw": 0.046, "blush": 1.1, "brow": 1.1},
]

static var S: Dictionary = BASE
static var C := Vector3(0, 0.775, 0)       ## Kopfmitte


static func use(i: int) -> void:
	S = BASE.merged(STYLES[i], true)
	C = Vector3(0, nek() + (S.head as Vector3).y * 0.97, 0)


static func nek() -> float:
	return float(S.leg) + float(S.torso) - 0.02


## Gelenke für crowd.gdshader
static func joints() -> Dictionary:
	return {"hip": S.leg, "sho": nek() - 0.05, "shx": 0.135 * float(S.wide), "nek": nek(), "eyey": C.y + float(S.ey) * (S.head as Vector3).y}


# --- Glatte Formen -------------------------------------------------------------------------------------------------

## Glatter Körper aus einer einzigen Fläche: r(dir) sagt, wie weit er in diese Richtung reicht.
static func blob(k: MeshKit, segs: int, rings: int, r: Callable) -> void:
	var first := k.v.size()
	var at := func(a: float, b: float) -> Vector3:
		return r.call(Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b)))
	var mid: Vector3 = ((at.call(0.004, 0.0) as Vector3) + (at.call(PI - 0.004, 0.0) as Vector3)) * 0.5
	for y in rings + 1:
		var a := clampf(PI * y / rings, 0.004, PI - 0.004)
		for x in segs + 1:
			var b := TAU * x / segs
			var p: Vector3 = at.call(a, b)
			var e := 0.02
			var n: Vector3 = ((at.call(a, b + e) as Vector3) - (at.call(a, b - e) as Vector3)).cross((at.call(minf(a + e, PI - 0.002), b) as Vector3) - (at.call(maxf(a - e, 0.002), b) as Vector3))
			if n.dot(p - mid) < 0.0:
				n = -n
			k._vert(p, n.normalized())
	k._grid(first, segs + 1, rings + 1)


static func bump(d: Vector3, to: Vector3, width: float) -> float:
	return exp(-(1.0 - d.dot(to.normalized())) / width)


static func _limb(k: MeshKit, pts: Array, r: Array, sides := 12) -> void:
	# weich nachgezogene Zwischenpunkte
	var p2 := []
	var r2 := []
	for i in pts.size() - 1:
		var a: Vector3 = pts[maxi(i - 1, 0)]
		var b: Vector3 = pts[i]
		var c: Vector3 = pts[i + 1]
		var d: Vector3 = pts[mini(i + 2, pts.size() - 1)]
		for j in 4:
			var t := j / 4.0
			p2.push_back(b.cubic_interpolate(c, a, d, t))
			r2.push_back(lerpf(r[i], r[i + 1], smoothstep(0.0, 1.0, t)))
	p2.push_back(pts[-1])
	r2.push_back(r[-1])
	k.tube(p2, r2, sides)


## Kopfform: Ei bis Kissen, mit Backen.
static func head(d: Vector3) -> Vector3:
	var h: Vector3 = S.head
	var e: float = S.box
	var q := d
	if e > 2.01:
		q = d / pow(pow(absf(d.x), e) + pow(absf(d.y), e) + pow(absf(d.z), e), 1.0 / e)
	var w := 1.0 + float(S.jaw) * smoothstep(0.7, -0.8, d.y)
	var c: float = S.cheek
	var s := 1.0 + c * bump(d, Vector3(0.75, -0.42, 0.62), 0.16) + c * bump(d, Vector3(-0.75, -0.42, 0.62), 0.16) + 0.02 * bump(d, Vector3(0, -0.8, 0.7), 0.1)
	return Vector3(q.x * h.x * w, q.y * h.y, q.z * h.z * w) * s + C


## Punkt auf dem Gesicht an der Stelle x, y (y in Kopfhöhen von der Mitte).
static func face(x: float, y: float, out := 0.0) -> Vector3:
	var py := C.y + y * (S.head as Vector3).y
	var lo := 0.0
	var hi := 0.5
	for n in 18:
		var z := (lo + hi) * 0.5
		var v := Vector3(x, py, z) - C
		if v.length() < (head(v.normalized()) - C).length():
			lo = z
		else:
			hi = z
	return Vector3(x, py, lo + out)


## Punkt etwas über der Kopffläche in eine Richtung, für Haare.
static func on(d: Vector3, f := 1.05) -> Vector3:
	return (head(d.normalized()) - C) * f + C


static func _lock(k: MeshKit, dirs: Array, r: Array, f := 1.03, sides := 12) -> void:
	_limb(k, dirs.map(func(d: Vector3) -> Vector3: return on(d, f)), r, sides)


# --- Körper und Gesicht --------------------------------------------------------------------------------------------
static func body(k: MeshKit) -> void:
	k.gloss = 0.25
	var w: float = S.wide
	var L: float = S.leg
	var top := nek()
	var ft: float = S.foot
	for s in 2:
		var g := -1.0 + s * 2.0
		var lx := g * 0.086 * w
		k.part = Vector2(1 + s, 2)
		_limb(k, [Vector3(lx * 0.88, L + 0.03, 0), Vector3(lx * 0.95, L * 0.74, 0), Vector3(lx, L * 0.50, 0)], [0.086 * w, 0.084 * w, 0.080 * w], 16)
		k.part = Vector2(1 + s, 11)
		_limb(k, [Vector3(lx, L * 0.52, 0), Vector3(lx, 0.07, 0.004)], [0.062 * w, 0.054 * w], 14)
		k.part = Vector2(1 + s, 12)
		blob(k, 20, 12, func(d: Vector3) -> Vector3: return Vector3(lx * 1.02 + d.x * 0.074 * ft, 0.045 * ft + maxf(d.y * 0.062 * ft, -0.030), 0.030 + d.z * (0.118 if d.z > 0.0 else 0.085) * ft))
		k.part = Vector2(1 + s, 4)
		k.push(Vector3(lx * 1.02, 0.0, 0.030 + 0.010 * ft), Vector3.ZERO, Vector3(1, 1, 1.42)).cyl(0.079 * ft, 0.024, 0.008, 20).pop()
		var a: float = S.arm
		var sh := Vector3(g * 0.120 * w, top - 0.045, 0)
		k.part = Vector2(3 + s, 0)
		_limb(k, [sh, sh + Vector3(g * 0.050, -0.050 * a, 0.004), sh + Vector3(g * 0.085, -0.110 * a, 0.010)], [0.052 * w, 0.058 * w, 0.060], 14)
		k.part = Vector2(3 + s, 1)
		_limb(k, [sh + Vector3(g * 0.080, -0.100 * a, 0.008), sh + Vector3(g * 0.106, -0.170 * a, 0.020)], [0.040, 0.038], 12)
		var hd := sh + Vector3(g * 0.116, -0.170 * a - 0.035, 0.026)
		blob(k, 16, 10, func(d: Vector3) -> Vector3: return hd + Vector3(d.x * 0.042, d.y * 0.052, d.z * 0.046) * (1.0 + 0.35 * bump(d, Vector3(-g * 0.5, 0.3, 1.0), 0.06)))
	k.part = Vector2(0, 0)
	var t0 := L - 0.025
	var th := top + 0.025 - t0
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(w, 1, 0.86 * w)).lathe([Vector2(0, t0), Vector2(0.150, t0), Vector2(0.172, t0 + 0.017), Vector2(0.176, t0 + th * 0.17), Vector2(0.166, t0 + th * 0.41), Vector2(0.146, t0 + th * 0.65), Vector2(0.118, t0 + th * 0.86), Vector2(0.07, t0 + th)], 28).pop()
	k.part = Vector2(0, 10)
	k.push(Vector3(0, top + 0.005, 0)).torus(0.082, 0.020, 24, 8).pop()
	_face(k)


static func _face(k: MeshKit) -> void:
	var h: Vector3 = S.head
	k.part = Vector2(5, 1)
	blob(k, 40, 28, func(d: Vector3) -> Vector3: return head(d))
	if float(S.ear) > 0.0:
		for g: float in [-1.0, 1.0]:
			var e: float = S.ear
			k.push(on(Vector3(g, -0.04, -0.04), 1.0), Vector3(0, 0, g * -12)).sph(Vector3(0.026, 0.046, 0.038) * e, 14, 10).pop()
	if float(S.nose) > 0.0:
		var n: float = S.nose
		k.push(face(0, S.ny, 0.004 + n * 0.25)).sph(Vector3(n, n * 0.80, n * 0.80), 16, 12).pop()
	var es: Vector2 = S.es
	for g: float in [-1.0, 1.0]:
		var p := face(g * float(S.ex), S.ey)
		var turn := g * rad_to_deg(asin(clampf(float(S.ex) / h.x, 0.0, 0.9))) * 0.82
		k.gloss = 0.9                       # Glanz über 0.85 heißt: blinzelt
		k.push(p, Vector3(0, turn, 0))
		if S.eye == "iris":
			k.part = Vector2(5, 4)
			k.push(Vector3(0, 0, -0.010)).sph(Vector3(es.x, es.y, 0.026), 20, 14).pop()
			k.part = Vector2(5, 8)
			k.push(Vector3(-g * 0.007, 0, 0.0085)).sph(Vector3(es.x * 0.62, es.y * 0.62, 0.010), 18, 10).pop()
			k.part = Vector2(5, 3)
			k.push(Vector3(-g * 0.007, 0, 0.0135)).sph(Vector3(es.x * 0.38, es.y * 0.40, 0.007), 16, 8).pop()
			k.part = Vector2(5, 4)
			k.push(Vector3(-g * 0.007 + 0.013, 0.016, 0.0185)).sph(Vector3.ONE * 0.0085, 10, 8).pop()
		else:
			k.part = Vector2(5, 3)
			k.push(Vector3(0, 0, -0.002)).sph(Vector3(es.x, es.y, 0.016), 18, 12).pop()
			k.part = Vector2(5, 4)
			k.push(Vector3(es.x * 0.36, es.y * 0.42, 0.0095)).sph(Vector3(es.x * 0.30, es.x * 0.30, 0.004), 10, 8).pop()
			k.push(Vector3(-es.x * 0.34, -es.y * 0.40, 0.0105)).sph(Vector3(es.x * 0.15, es.x * 0.15, 0.003), 8, 6).pop()
		k.pop()
		k.gloss = 0.25
		if float(S.blush) > 0.0:
			var b: float = S.blush
			var bx := g * minf(float(S.ex) + 0.056, h.x * 0.74)
			k.part = Vector2(5, 5)
			k.push(face(bx, float(S.ey) - 0.30, -0.004), Vector3(8, g * 38, 0)).sph(Vector3(0.034 * b, 0.024 * b, 0.009), 14, 8).pop()
		if S.freck:
			k.part = Vector2(5, 5)
			for f: Vector2 in [Vector2(0.062, -0.02), Vector2(0.080, -0.07), Vector2(0.060, -0.12)]:
				k.push(face(g * f.x, f.y - 0.04, -0.001)).sph(Vector3(0.0055, 0.0055, 0.003), 7, 5).pop()
	k.part = Vector2(5, 7)
	var first := k.v.size()
	for row in 4:
		for j in 15:
			var u := j / 7.0 - 1.0
			var f := row / 3.0
			k.glow = f * (1.0 - u * u)
			k._vert(face(u * float(S.mw), float(S.my) - f * 0.06 * (1.0 - u * u), 0.004), Vector3(0, 0, 1))
	k._grid(first, 15, 4)
	k.glow = 0.0


# --- Haare: 0 kurz, 1 lang, 2 Zöpfe, 3 Mütze, 4 Locken, 5 Dutt, 6 Halbglatze mit Bart ---------------------------------

## Haarkappe mit klarer Kante. line(a) sagt, wie tief sie im Winkel a (0 = Gesicht) reicht.
static func _cap(k: MeshKit, big: float, line: Callable, extra := Callable()) -> void:
	blob(k, 48, 34, func(d: Vector3) -> Vector3:
		var a := atan2(d.x, d.z)
		var l: float = line.call(a)
		var f := lerpf(0.95, big, smoothstep(l - 0.02, l + 0.10, d.y))
		if extra.is_valid():
			f += float(extra.call(d, a)) * smoothstep(l, l + 0.2, d.y)
		return (head(d) - C) * f + C)


static func hair(k: MeshKit, h: int) -> void:
	k.part = Vector2(5, 0)
	k.gloss = 0.35
	var br: float = S.brow
	var by := float(S.ey) + (float(S.es.y) + 0.030) / (S.head as Vector3).y
	for g: float in [-1.0, 1.0]:
		var x: float = S.ex
		k.tube([face(g * (x - 0.024 * br), by + 0.045, 0.002), face(g * x, by + 0.060, 0.003), face(g * (x + 0.026 * br), by + 0.005, 0.002)], [0.005 * br, 0.0085 * br, 0.005 * br], 8)
	var u := (S.head as Vector3).x / 0.262
	var side := func(a: float) -> float: return smoothstep(0.60, 1.35, absf(a))
	match h:
		0:   # kurz, zur Seite gekämmt
			_cap(k, 1.085, func(a: float) -> float: return lerpf(0.56, -0.28, side.call(a)))
			_lock(k, [Vector3(-0.62, 0.62, 0.50), Vector3(-0.20, 0.80, 0.72), Vector3(0.34, 0.70, 0.76), Vector3(0.72, 0.42, 0.62)], [0.030 * u, 0.066 * u, 0.062 * u, 0.012], 1.05)
			_lock(k, [Vector3(-0.50, 0.85, 0.25), Vector3(-0.02, 0.98, 0.45), Vector3(0.45, 0.86, 0.42), Vector3(0.82, 0.55, 0.25)], [0.03 * u, 0.070 * u, 0.064 * u, 0.014], 1.07)
			_lock(k, [Vector3(-0.1, 1.0, -0.25), Vector3(-0.02, 1.0, -0.05), Vector3(0.16, 1.0, 0.05)], [0.05 * u, 0.036 * u, 0.008], 1.13)
		1:   # lang mit Pony
			_cap(k, 1.095, func(a: float) -> float: return lerpf(0.50, -0.6, side.call(a)))
			for i in 5:
				var x := (i - 2) * 0.26
				_lock(k, [Vector3(x * 0.5, 0.92, 0.42), Vector3(x * 0.9, 0.68, 0.80), Vector3(x * 1.12, 0.40 - absf(x) * 0.12, 0.90)], [0.05 * u, 0.050 * u, 0.020 * u], 1.02)
			var c := C + Vector3(0, -0.12, -0.060) * u
			blob(k, 40, 26, func(d: Vector3) -> Vector3:
				var low := smoothstep(0.2, -0.9, d.y)
				return c + Vector3(d.x * (S.head as Vector3).x * lerpf(1.08, 0.98, low), d.y * 0.27 * u, d.z * (S.head as Vector3).z * 0.72 + low * 0.02) * (1.0 + 0.030 * sin(atan2(d.x, -d.z) * 10.0) * low))
			for g: float in [-1.0, 1.0]:
				var t := on(Vector3(g * 0.92, 0.25, 0.42), 1.03)
				_limb(k, [t + Vector3(-g * 0.02, 0.09, -0.01) * u, t + Vector3(g * 0.006, -0.02, 0) * u, t + Vector3(-g * 0.004, -0.17, 0.0) * u, t + Vector3(-g * 0.030, -0.27, 0.03) * u], [0.035 * u, 0.048 * u, 0.044 * u, 0.010], 12)
		2:   # Mittelscheitel und zwei Zöpfe
			_cap(k, 1.08, func(a: float) -> float: return lerpf(0.66 - 0.30 * smoothstep(0.0, 0.7, absf(a)), -0.42, smoothstep(0.75, 1.35, absf(a))), func(d: Vector3, _a: float) -> float: return -0.035 * exp(-d.x * d.x / 0.004))
			for g: float in [-1.0, 1.0]:
				var t := on(Vector3(g * 0.95, 0.12, -0.18), 1.06)
				_limb(k, [t + Vector3(g * 0.02, 0.02, 0) * u, t + Vector3(g * 0.085, 0.045, 0) * u, t + Vector3(g * 0.135, -0.05, 0.01) * u, t + Vector3(g * 0.120, -0.17, 0.03) * u, t + Vector3(g * 0.085, -0.25, 0.05) * u], [0.036 * u, 0.066 * u, 0.074 * u, 0.050 * u, 0.008], 14)
				k.part = Vector2(5, 5)
				k.push(t + Vector3(g * 0.030, 0.020, 0) * u, Vector3(0, 0, 90)).torus(0.036 * u, 0.017 * u, 18, 8).pop()
				k.part = Vector2(5, 0)
		3:   # Schirmmütze
			_cap(k, 1.13, func(_a: float) -> float: return 0.34)
			var b := on(Vector3(0, 0.36, 0.93), 1.05)
			blob(k, 28, 12, func(d: Vector3) -> Vector3: return b + Vector3(d.x * 0.19, d.y * 0.018 + 0.010 - 0.10 * d.x * d.x * 0.35, 0.030 + d.z * 0.135) * u)
			k.push(on(Vector3.UP, 1.13)).sph(Vector3(0.032, 0.018, 0.032) * u, 14, 8).pop()
		4:   # Lockenkopf
			_cap(k, 1.10, func(a: float) -> float: return lerpf(0.52, -0.35, side.call(a)))
			var n := 46
			for i in n:
				var y := 1.0 - (i + 0.5) / n * 1.42
				var a := i * 2.39996
				var d := Vector3(sqrt(maxf(0.0, 1.0 - y * y)) * sin(a), y, sqrt(maxf(0.0, 1.0 - y * y)) * cos(a))
				if d.y < lerpf(0.56, -0.40, side.call(atan2(d.x, d.z))):
					continue
				k.push(on(d, 1.13)).ball((0.056 + 0.010 * sin(i * 7.0)) * u, 11).pop()
		5:   # Dutt
			_cap(k, 1.075, func(a: float) -> float: return lerpf(0.60 + 0.08 * cos(a * 2.0), -0.40, side.call(a)))
			_lock(k, [Vector3(0.35, 0.86, 0.45), Vector3(-0.25, 0.74, 0.74), Vector3(-0.72, 0.40, 0.62), Vector3(-0.94, 0.02, 0.36)], [0.03 * u, 0.052 * u, 0.044 * u, 0.010], 1.04)
			_lock(k, [Vector3(0.30, 0.86, 0.46), Vector3(0.62, 0.62, 0.62), Vector3(0.90, 0.20, 0.44)], [0.03 * u, 0.042 * u, 0.010], 1.04)
			var t := on(Vector3(0, 0.95, -0.35), 1.12)
			blob(k, 26, 18, func(d: Vector3) -> Vector3: return t + Vector3(0, 0.045, 0) * u + d * 0.098 * u * (1.0 + 0.05 * sin(atan2(d.x, d.z) * 3.0 + d.y * 7.0)))
			k.part = Vector2(5, 5)
			k.push(t + Vector3(0, -0.018, 0.0) * u, Vector3(-18, 0, 0)).torus(0.066 * u, 0.018 * u, 20, 8).pop()
		6:   # Halbglatze, Schnurrbart, Bart
			blob(k, 48, 30, func(d: Vector3) -> Vector3:
				var a := atan2(d.x, d.z)
				var back := smoothstep(0.95, 1.35, absf(a))
				var f := 0.95 + 0.14 * back * smoothstep(-0.55, -0.40, d.y) * smoothstep(0.52, 0.36, d.y)
				return (head(d) - C) * f + C)
			for g: float in [-1.0, 1.0]:
				k.tube([face(g * 0.004, float(S.my) + 0.115, 0.012), face(g * 0.034, float(S.my) + 0.105, 0.012), face(g * 0.070, float(S.my) + 0.015, 0.004)], [0.017, 0.021, 0.005], 10)
