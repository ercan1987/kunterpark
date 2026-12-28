class_name ModelsFolk
extends RefCounted
## Entwürfe für neue Figuren. part und Farben wie in ModelsFilm.body, damit Haltungen, Hüte und Kleidung weiter gehen.
## 0 „Vinyl“: glatte Sammelfigur. 1 „Bilderbuch“: schlank, kleine Punktaugen. 2 „Karikatur“: große Nase, breites Grinsen.

const JOINTS := [{"hip": 0.27, "sho": 0.50, "shx": 0.135, "nek": 0.55, "eyey": 0.80}, {"hip": 0.47, "sho": 0.80, "shx": 0.135, "nek": 0.87, "eyey": 1.055}, {"hip": 0.36, "sho": 0.70, "shx": 0.17, "nek": 0.76, "eyey": 0.985}]


## Glatter Körper aus einer einzigen Fläche: r(dir) sagt, wie weit er in diese Richtung reicht.
static func blob(k: MeshKit, segs: int, rings: int, r: Callable) -> void:
	var first := k.v.size()
	var at := func(a: float, b: float) -> Vector3:
		var d := Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b))
		return r.call(d)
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


# --- Köpfe: Mittelpunkt und Form ---------------------------------------------------------------------------------
static func head(i: int, d: Vector3) -> Vector3:
	match i:
		0:     # weiches Ei, unten breiter, mit runden Backen
			var q := Vector3(d.x * 0.262, d.y * 0.232, d.z * 0.236)
			var s := 1.0 + 0.075 * bump(d, Vector3(0.75, -0.42, 0.62), 0.16) + 0.075 * bump(d, Vector3(-0.75, -0.42, 0.62), 0.16) + 0.02 * bump(d, Vector3(0, -0.8, 0.7), 0.1)
			return q * s + Vector3(0, 0.775, 0)
		1:     # schmaler Kopf mit kleinem Kinn
			var q := Vector3(d.x * 0.152, d.y * 0.182, d.z * 0.158)
			var s := 1.0 + 0.10 * bump(d, Vector3(0.7, -0.35, 0.65), 0.14) + 0.10 * bump(d, Vector3(-0.7, -0.35, 0.65), 0.14) + 0.06 * bump(d, Vector3(0, -0.9, 0.5), 0.12)
			return q * s + Vector3(0, 1.035, 0)
		_:     # Birne: oben schmal, unten breites Kinn
			var w := lerpf(1.18, 0.92, smoothstep(-0.8, 0.9, d.y))
			var q := Vector3(d.x * 0.196 * w, d.y * 0.236, d.z * 0.190 * lerpf(1.10, 0.92, smoothstep(-0.7, 0.8, d.y)))
			var s := 1.0 + 0.08 * bump(d, Vector3(0.8, -0.35, 0.55), 0.12) + 0.08 * bump(d, Vector3(-0.8, -0.35, 0.55), 0.12)
			return q * s + Vector3(0, 0.945, 0)


## Tiefe der Gesichtsfläche an einer Stelle.
static func face_z(i: int, x: float, y: float) -> float:
	var c: Vector3 = [Vector3(0, 0.775, 0), Vector3(0, 1.035, 0), Vector3(0, 0.945, 0)][i]
	var z := 0.2
	for n in 12:
		var d := (Vector3(x, y, z) - c).normalized()
		var p := head(i, d)
		z *= 1.0 + (Vector2(p.x - x, p.y - y).length() * 0.0) + clampf(((p - c).length() - (Vector3(x, y, z) - c).length()) / maxf(0.05, (Vector3(x, y, z) - c).length()), -0.4, 0.4)
	return z


static func _mouth(k: MeshKit, i: int, y0: float, w: float, thick: float) -> void:
	k.part = Vector2(5, 7)
	k.gloss = 0.25
	var first := k.v.size()
	for row in 4:
		for j in 15:
			var u := j / 7.0 - 1.0
			var x := u * w
			var f := row / 3.0
			var y := y0 - f * thick * (1.0 - u * u)
			k.glow = f * (1.0 - u * u)
			k._vert(Vector3(x, y, face_z(i, x, y) + 0.005), Vector3(0, 0, 1))
	k._grid(first, 15, 4)
	k.glow = 0.0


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


static func body(k: MeshKit, i: int) -> void:
	k.gloss = 0.25
	match i:
		0: _vinyl(k)
		1: _book(k)
		_: _comic(k)


static func _eye(k: MeshKit, p: Vector3, turn: float, white: Vector3, iris: Vector3, pupil: Vector3) -> void:
	k.gloss = 0.9
	k.push(p, Vector3(0, turn, 0))
	if white.x > 0.0:
		k.part = Vector2(5, 4)
		k.sph(white, 18, 12)
	k.part = Vector2(5, 8)
	if iris.x > 0.0:
		k.push(Vector3(0, -0.002, white.z * 0.72)).sph(iris, 16, 10).pop()
	k.part = Vector2(5, 3)
	k.push(Vector3(0, -0.002, white.z * 0.72 + iris.z * 0.5)).sph(pupil, 16, 10).pop()
	k.part = Vector2(5, 4)
	k.push(Vector3(pupil.x * 0.42, pupil.y * 0.45, white.z * 0.72 + iris.z * 0.5 + pupil.z * 0.86)).sph(Vector3.ONE * pupil.x * 0.30, 8, 6).pop()
	k.pop()
	k.gloss = 0.25


# --- 0: Vinyl -------------------------------------------------------------------------------------------------------
static func _vinyl(k: MeshKit) -> void:
	for s in 2:
		var g := -1.0 + s * 2.0
		k.part = Vector2(1 + s, 2)
		_limb(k, [Vector3(g * 0.075, 0.30, 0), Vector3(g * 0.082, 0.20, 0), Vector3(g * 0.086, 0.135, 0)], [0.086, 0.084, 0.080], 16)
		k.part = Vector2(1 + s, 11)
		_limb(k, [Vector3(g * 0.086, 0.14, 0), Vector3(g * 0.087, 0.07, 0.004)], [0.062, 0.056], 14)
		k.part = Vector2(1 + s, 12)
		blob(k, 20, 12, func(d: Vector3) -> Vector3: return Vector3(g * 0.088 + d.x * 0.074, 0.045 + maxf(d.y * 0.062, -0.030), 0.030 + d.z * (0.118 if d.z > 0.0 else 0.085)))
		k.part = Vector2(1 + s, 4)
		k.push(Vector3(g * 0.088, 0.0, 0.038), Vector3.ZERO, Vector3(1, 1, 1.42)).cyl(0.079, 0.024, 0.008, 20).pop()
		k.part = Vector2(3 + s, 0)
		_limb(k, [Vector3(g * 0.120, 0.505, 0), Vector3(g * 0.170, 0.455, 0.004), Vector3(g * 0.205, 0.395, 0.010)], [0.052, 0.058, 0.060], 14)
		k.part = Vector2(3 + s, 1)
		_limb(k, [Vector3(g * 0.200, 0.405, 0.008), Vector3(g * 0.226, 0.335, 0.020)], [0.040, 0.038], 12)
		blob(k, 16, 10, func(d: Vector3) -> Vector3: return Vector3(g * 0.236, 0.300, 0.026) + Vector3(d.x * 0.042, d.y * 0.052, d.z * 0.046) * (1.0 + 0.35 * bump(d, Vector3(-g * 0.5, 0.3, 1.0), 0.06)))
	k.part = Vector2(0, 0)
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.86)).lathe([Vector2(0, 0.245), Vector2(0.150, 0.245), Vector2(0.172, 0.262), Vector2(0.176, 0.30), Vector2(0.166, 0.38), Vector2(0.146, 0.46), Vector2(0.118, 0.53), Vector2(0.07, 0.575)], 28).pop()
	k.part = Vector2(0, 10)
	k.push(Vector3(0, 0.555, 0)).torus(0.082, 0.020, 24, 8).pop()
	k.part = Vector2(5, 1)
	blob(k, 40, 28, func(d: Vector3) -> Vector3: return head(0, d))
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.262, 0.765, -0.01), Vector3(0, 0, g * -12)).sph(Vector3(0.026, 0.046, 0.038), 14, 10).pop()
	k.push(Vector3(0, 0.748, face_z(0, 0, 0.748) + 0.002)).sph(Vector3(0.020, 0.015, 0.014), 12, 8).pop()
	for g: float in [-1.0, 1.0]:
		var z := face_z(0, g * 0.105, 0.80)
		_eye(k, Vector3(g * 0.105, 0.80, z - 0.012), g * 24, Vector3(0, 0, 0.012), Vector3(0, 0, 0.008), Vector3(0.034, 0.045, 0.016))
		k.part = Vector2(5, 5)
		k.push(Vector3(g * 0.160, 0.728, face_z(0, g * 0.160, 0.728) - 0.004), Vector3(8, g * 38, 0)).sph(Vector3(0.036, 0.025, 0.010), 14, 8).pop()
	_mouth(k, 0, 0.712, 0.050, 0.014)


# --- 1: Bilderbuch --------------------------------------------------------------------------------------------------
static func _book(k: MeshKit) -> void:
	for s in 2:
		var g := -1.0 + s * 2.0
		k.part = Vector2(1 + s, 2)
		_limb(k, [Vector3(g * 0.066, 0.485, 0), Vector3(g * 0.076, 0.38, 0.006), Vector3(g * 0.080, 0.26, 0.004)], [0.052, 0.060, 0.058], 14)
		k.part = Vector2(1 + s, 11)
		_limb(k, [Vector3(g * 0.080, 0.27, 0.004), Vector3(g * 0.082, 0.15, 0.0), Vector3(g * 0.082, 0.07, 0.0)], [0.043, 0.038, 0.034], 12)
		k.part = Vector2(1 + s, 12)
		blob(k, 20, 12, func(d: Vector3) -> Vector3: return Vector3(g * 0.084 + d.x * 0.050, 0.040 + maxf(d.y * 0.050, -0.028), 0.034 + d.z * (0.118 if d.z > 0.0 else 0.075)))
		k.part = Vector2(1 + s, 4)
		k.push(Vector3(g * 0.084, 0.0, 0.050), Vector3.ZERO, Vector3(1, 1, 1.85)).cyl(0.053, 0.018, 0.006, 18).pop()
		k.part = Vector2(3 + s, 0)
		_limb(k, [Vector3(g * 0.105, 0.80, 0), Vector3(g * 0.165, 0.70, 0.0), Vector3(g * 0.190, 0.60, 0.012), Vector3(g * 0.200, 0.53, 0.03)], [0.044, 0.044, 0.042, 0.046], 12)
		k.part = Vector2(3 + s, 1)
		blob(k, 14, 10, func(d: Vector3) -> Vector3: return Vector3(g * 0.204, 0.480, 0.042) + Vector3(d.x * 0.026, d.y * 0.046, d.z * 0.034) * (1.0 + 0.45 * bump(d, Vector3(-g * 0.4, 0.5, 1.0), 0.06)))
	k.part = Vector2(0, 0)
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.78)).lathe([Vector2(0, 0.43), Vector2(0.146, 0.43), Vector2(0.158, 0.445), Vector2(0.148, 0.52), Vector2(0.128, 0.62), Vector2(0.120, 0.72), Vector2(0.112, 0.80), Vector2(0.082, 0.855), Vector2(0.045, 0.88)], 28).pop()
	k.part = Vector2(0, 10)     # Kragen
	k.push(Vector3(0, 0.868, 0), Vector3(6, 0, 0)).torus(0.058, 0.022, 24, 8).pop()
	k.part = Vector2(5, 1)
	k.push(Vector3(0, 0.84, 0)).cyl(0.036, 0.08, 0.0, 14).pop()
	blob(k, 36, 26, func(d: Vector3) -> Vector3: return head(1, d))
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.152, 1.03, -0.005)).sph(Vector3(0.018, 0.034, 0.026), 12, 8).pop()
	blob(k, 14, 10, func(d: Vector3) -> Vector3: return Vector3(0, 1.012, face_z(1, 0, 1.012) + 0.008) + Vector3(d.x * 0.016, d.y * 0.015, d.z * 0.024))
	for g: float in [-1.0, 1.0]:
		k.part = Vector2(5, 3)
		k.gloss = 0.9
		k.push(Vector3(g * 0.058, 1.055, face_z(1, g * 0.058, 1.055) - 0.002), Vector3(0, g * 20, 0)).sph(Vector3(0.0135, 0.019, 0.008), 14, 10).pop()
		k.gloss = 0.25
		k.part = Vector2(5, 5)
		k.push(Vector3(g * 0.088, 0.998, face_z(1, g * 0.088, 0.998) - 0.003), Vector3(8, g * 34, 0)).sph(Vector3(0.028, 0.022, 0.008), 14, 8).pop()
	_mouth(k, 1, 0.972, 0.040, 0.010)


# --- 2: Karikatur ---------------------------------------------------------------------------------------------------
static func _comic(k: MeshKit) -> void:
	for s in 2:
		var g := -1.0 + s * 2.0
		k.part = Vector2(1 + s, 2)
		_limb(k, [Vector3(g * 0.085, 0.42, 0), Vector3(g * 0.098, 0.30, 0.0), Vector3(g * 0.102, 0.24, 0.0)], [0.088, 0.080, 0.084], 14)
		k.part = Vector2(1 + s, 11)
		_limb(k, [Vector3(g * 0.102, 0.25, 0), Vector3(g * 0.108, 0.17, 0.008), Vector3(g * 0.104, 0.08, 0.0)], [0.036, 0.040, 0.030], 12)
		k.part = Vector2(1 + s, 12)       # riesige Turnschuhe
		blob(k, 22, 14, func(d: Vector3) -> Vector3: return Vector3(g * 0.118 + d.x * (0.078 + 0.018 * smoothstep(0.0, 1.0, d.z)), 0.052 + maxf(d.y * 0.074, -0.034), 0.052 + d.z * (0.168 if d.z > 0.0 else 0.100)))
		k.part = Vector2(1 + s, 4)
		k.push(Vector3(g * 0.118, 0.0, 0.078), Vector3.ZERO, Vector3(1, 1, 1.58)).cyl(0.092, 0.030, 0.010, 22).pop()
		k.part = Vector2(3 + s, 0)
		_limb(k, [Vector3(g * 0.140, 0.700, 0), Vector3(g * 0.205, 0.640, 0.0), Vector3(g * 0.235, 0.575, 0.0)], [0.054, 0.066, 0.070], 14)
		k.part = Vector2(3 + s, 1)
		_limb(k, [Vector3(g * 0.228, 0.590, 0), Vector3(g * 0.262, 0.490, 0.004), Vector3(g * 0.270, 0.400, 0.030)], [0.030, 0.027, 0.028], 12)
		blob(k, 16, 10, func(d: Vector3) -> Vector3: return Vector3(g * 0.276, 0.345, 0.044) + Vector3(d.x * 0.046, d.y * 0.062, d.z * 0.052) * (1.0 + 0.45 * bump(d, Vector3(-g * 0.6, 0.5, 0.8), 0.05)))
		for f in 3:                        # dicke Finger
			_limb(k, [Vector3(g * (0.250 + f * 0.024), 0.315, 0.040 + f * 0.012), Vector3(g * (0.250 + f * 0.026), 0.262, 0.052 + f * 0.012)], [0.019, 0.016], 9)
	k.part = Vector2(0, 0)                # Kugelbauch
	blob(k, 32, 22, func(d: Vector3) -> Vector3: return Vector3(d.x * lerpf(0.205, 0.150, smoothstep(-0.5, 0.9, d.y)), 0.545 + d.y * (0.205 if d.y > 0.0 else 0.165), d.z * lerpf(0.175, 0.125, smoothstep(-0.4, 0.8, d.y)) * (1.0 + 0.22 * bump(d, Vector3(0, -0.35, 1), 0.25)) + 0.008))
	k.part = Vector2(0, 2)
	k.push(Vector3(0, 0.425, 0), Vector3.ZERO, Vector3(1, 1, 0.88)).lathe([Vector2(0, -0.05), Vector2(0.14, -0.045), Vector2(0.186, 0.0), Vector2(0.192, 0.035)], 26).pop()
	k.part = Vector2(0, 10)
	k.push(Vector3(0, 0.742, 0)).torus(0.078, 0.022, 24, 8).pop()
	k.part = Vector2(5, 1)
	k.push(Vector3(0, 0.71, 0)).cyl(0.052, 0.10, 0.0, 14).pop()
	blob(k, 40, 28, func(d: Vector3) -> Vector3: return head(2, d))
	for g: float in [-1.0, 1.0]:
		blob(k, 16, 12, func(d: Vector3) -> Vector3: return Vector3(g * 0.215, 0.925, -0.005) + Vector3(d.x * 0.040, d.y * 0.062, d.z * 0.030))
	blob(k, 22, 16, func(d: Vector3) -> Vector3: return Vector3(0, 0.905, face_z(2, 0, 0.905) + 0.022) + Vector3(d.x * 0.050, d.y * 0.046, d.z * 0.058) * (1.0 + 0.12 * bump(d, Vector3(0, -0.4, 1), 0.2)))
	for g: float in [-1.0, 1.0]:
		var z := face_z(2, g * 0.055, 0.985)
		_eye(k, Vector3(g * 0.053, 0.988, z - 0.018), g * 8, Vector3(0.054, 0.066, 0.046), Vector3(0.0, 0.0, 0.004), Vector3(0.020, 0.025, 0.014))
	_mouth(k, 2, 0.832, 0.105, 0.020)


# --- Haare: 0 kurz, 1 lang, 2 Zöpfe, 3 Mütze -------------------------------------------------------------------------
static func hair(k: MeshKit, i: int, h: int) -> void:
	k.part = Vector2(5, 0)
	k.gloss = 0.35
	var c: Vector3 = [Vector3(0, 0.775, 0), Vector3(0, 1.035, 0), Vector3(0, 0.945, 0)][i]
	var big: float = [1.075, 1.10, 1.075][i]
	var u: float = [1.0, 0.64, 0.86][i]          # Maßstab für Strähnen
	# Augenbrauen
	for g: float in [-1.0, 1.0]:
		match i:
			0: k.tube([Vector3(g * 0.080, 0.868, face_z(0, g * 0.080, 0.868) + 0.002), Vector3(g * 0.105, 0.876, face_z(0, g * 0.105, 0.876) + 0.002), Vector3(g * 0.130, 0.868, face_z(0, g * 0.130, 0.868) + 0.002)], [0.006, 0.008, 0.005], 8)
			1: k.tube([Vector3(g * 0.040, 1.098, face_z(1, g * 0.040, 1.098) + 0.001), Vector3(g * 0.060, 1.104, face_z(1, g * 0.060, 1.104) + 0.001), Vector3(g * 0.078, 1.096, face_z(1, g * 0.078, 1.096) + 0.001)], [0.0035, 0.0055, 0.003], 8)
			_: k.tube([Vector3(g * 0.028, 1.092, face_z(2, g * 0.028, 1.092) + 0.010), Vector3(g * 0.066, 1.092, face_z(2, g * 0.066, 1.092) + 0.010), Vector3(g * 0.104, 1.066, face_z(2, g * 0.104, 1.066) + 0.008)], [0.009, 0.013, 0.007], 9)
	# Kappe mit sauberem Haaransatz: vorn hoch, hinten tief
	var front: float = [0.42, 0.50, 0.70][i]
	var low: float = [-0.35, -0.30, -0.10][i] if h == 0 else -0.55
	var cap := func(d: Vector3) -> Vector3:
		var a := atan2(d.x, d.z)                 # 0 = Gesicht
		var line := lerpf(front - 0.10 * cos(a * 3.0) * (1.0 if h != 0 else 0.4), low, smoothstep(0.55, 1.5, absf(a)))
		var inn := smoothstep(line - 0.03, line + 0.16, d.y)
		var tuft := 0.0
		if h == 0:
			tuft = 0.10 * bump(d, Vector3(0.35, 0.8, 0.55), 0.10) + 0.05 * sin(a * 7.0) * smoothstep(0.2, 0.8, d.y) * 0.5
		return (head(i, d) - c) * (0.955 + (big - 0.955 + tuft) * inn) + c
	if h != 3:
		blob(k, 44, 30, cap)
	match h:
		0:
			var q := head(i, Vector3(0.05, 0.96, 0.28).normalized())
			for e: Array in [[-0.06, 0.05, 0.06], [0.03, 0.075, 0.075], [0.11, 0.045, 0.06]]:
				_limb(k, [q + Vector3(e[0], -0.02, -0.03) * u, q + Vector3(e[0] * 1.2, e[1], 0.02) * u, q + Vector3(e[0] * 1.6 + 0.05, e[1] * 0.9, 0.10) * u], [0.05 * u, 0.045 * u, 0.012 * u], 10)
		1:
			var back := c + Vector3(0, -0.13, -0.075) * u
			blob(k, 34, 22, func(d: Vector3) -> Vector3: return back + Vector3(d.x * 0.285 * [1.0, 0.98, 0.93][i], d.y * 0.27, d.z * 0.150) * u * (1.0 + 0.03 * sin(atan2(d.x, -d.z) * 9.0) * smoothstep(0.3, -0.6, d.y)))
			for g: float in [-1.0, 1.0]:
				var t := head(i, Vector3(g * 0.80, 0.42, 0.52).normalized())
				_limb(k, [t + Vector3(-g * 0.03, 0.05, -0.02) * u, t + Vector3(g * 0.012, -0.05, 0.0) * u, t + Vector3(g * 0.020, -0.20, -0.02) * u], [0.045 * u, 0.050 * u, 0.018 * u], 12)
		2:
			for g: float in [-1.0, 1.0]:
				var t := head(i, Vector3(g * 0.93, 0.35, -0.25).normalized())
				k.push(t + Vector3(g * 0.018, 0, 0) * u).ball(0.042 * u, 14).pop()
				_limb(k, [t + Vector3(g * 0.03, 0.01, 0) * u, t + Vector3(g * 0.115, 0.02, 0.0) * u, t + Vector3(g * 0.150, -0.10, 0.01) * u, t + Vector3(g * 0.125, -0.23, 0.03) * u], [0.040 * u, 0.082 * u, 0.076 * u, 0.012 * u], 14)
		3:
			blob(k, 40, 26, func(d: Vector3) -> Vector3:
				var line := 0.36
				var inn := smoothstep(line - 0.05, line + 0.02, d.y)
				return (head(i, d) - c) * (0.95 + (big + 0.045 - 0.95) * inn) + c)
			var b := head(i, Vector3(0, 0.40, 0.92).normalized())
			blob(k, 26, 12, func(d: Vector3) -> Vector3: return b + Vector3(d.x * 0.175, d.y * 0.020 + 0.012 - 0.05 * d.x * d.x * 0.5, 0.045 + d.z * 0.125) * u)
			k.push(head(i, Vector3.UP) + Vector3(0, 0.03 * u, 0)).ball(0.026 * u, 12).pop()
