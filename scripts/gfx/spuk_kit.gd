class_name SpukKit
extends RefCounted
## Halloween als Baukasten: Kürbisse, Gespenster, Fledermäuse, Katzen, Spinnen, Hexenhüte, Kessel, Süßes. Alles rund und freundlich,
## nichts zum Fürchten. Alle schauen nach +z. Benutzt von Landschaft, Kleid, Bahnen und Geschichte im Halloweenland.

const M := preload("res://scripts/gfx/models.gd")
const ORANGE := Color("f5872e")
const RUSTY := Color("d8602a")
const NIGHT := Color("6d58b4")
const PLUM := Color("7c55b8")
const LILAC := Color("b795e8")
const SLIME := Color("9be04a")
const TEAL := Color("4fc7b4")
const PINK := Color("ff8fc0")
const CREAM := Color("fff4e0")
const GOLD := Color("ffc93c")
const GLOW := Color("ffd76a")
const INK := Color("5d5088")
const STEM := Color("7d9a45")
const COATS := [ORANGE, PLUM, SLIME, TEAL, PINK, GOLD, LILAC]


static var fine := 1.0             ## Feinheit: die Landschaft setzt das kleiner, sonst werden es zu viele Dreiecke


static func _n(n: int, least := 5) -> int:
	return maxi(least, roundi(n * fine))


static func ell(k: MeshKit, p: Vector3, r: Vector3, c: Color, rot := Vector3.ZERO, seg := 12, gloss := 0.3, glow := 0.0) -> void:
	seg = _n(seg, 6)
	k.paint(c, gloss, glow).push(p, rot).sph(r, seg, maxi(5, seg * 2 / 3)).pop()


## Weiche Kurve durch ein paar Punkte
static func soft(pts: Array, n := 4) -> Array:
	var o := []
	for i in pts.size() - 1:
		var a: Vector3 = pts[maxi(0, i - 1)]
		var b: Vector3 = pts[i]
		var c: Vector3 = pts[i + 1]
		var d: Vector3 = pts[mini(pts.size() - 1, i + 2)]
		for j in n:
			o.push_back(b.cubic_interpolate(c, a, d, float(j) / n))
	o.push_back(pts[-1])
	return o


static func fat(r: Array, n := 4) -> Array:
	var o := []
	for i in r.size() - 1:
		for j in n:
			o.push_back(lerpf(r[i], r[i + 1], float(j) / n))
	o.push_back(r[-1])
	return o


## Weicher Schlauch
static func hose(k: MeshKit, pts: Array, radii: Variant, sides := 9, n := 4) -> void:
	k.tube(soft(pts, n), fat(radii, n) if radii is Array else radii, sides)


static func eyes(k: MeshKit, p: Vector3, r: float, look := Vector3(0.25, 0.05, 0.95), lid := Color(0, 0, 0, 0)) -> void:
	for g: float in [-1.0, 1.0]:
		var q := Vector3(p.x * g, p.y, p.z)
		if lid.a > 0.0:
			ell(k, q + Vector3(0, r * 0.22, -r * 0.25), Vector3.ONE * r * 1.12, lid, Vector3.ZERO, 11)
		M.eye(k, q, r, Vector3(look.x * g, look.y, look.z))


static func cheeks(k: MeshKit, p: Vector3, r: float, c := PINK) -> void:
	for g: float in [-1.0, 1.0]:
		ell(k, Vector3(p.x * g, p.y, p.z), Vector3(r, r * 0.62, r * 0.35), c, Vector3(0, g * 30, 0), 8, 0.2)


# --- Kürbis ----------------------------------------------------------------------------------------------------------

## Punkt auf der Kürbishaut. a = Winkel (0 vorn), v = 0 unten bis 1 oben, Radius 1, Höhe 1.56
static func skin(a: float, v: float) -> Vector3:
	var t := v * PI
	var rib := 1.0 - 0.11 * pow(absf(cos(a * 5.0)), 6.0) * sin(t)
	var r := pow(sin(t), 0.72) * rib
	return Vector3(sin(a) * r, 0.78 - cos(t) * 0.78 * (1.0 - 0.16 * pow(absf(cos(t)), 8.0)), cos(a) * r)


## face: 0 ohne, 1 lacht, 2 zwinkert, 3 staunt, 4 grinst mit Zähnchen. Mitte unten bei p, r = halbe Breite
static func pumpkin(k: MeshKit, p: Vector3, r: float, c := ORANGE, face := 1, yaw := 0.0, stem := true, seg := 40) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * r)
	var first := k.v.size()
	var rows := 13 if seg >= 40 else 9
	if fine < 0.7:
		seg = 20
		rows = 7
	for j in rows:
		for i in seg + 1:
			var a := TAU * i / seg
			var v := float(j) / (rows - 1)
			var q := skin(a, v)
			var n := (skin(a, minf(1.0, v + 0.02)) - skin(a, maxf(0.0, v - 0.02))).cross(skin(a + 0.04, v) - skin(a - 0.04, v)).normalized()
			if n.dot(q - Vector3(0, 0.78, 0)) < 0.0:
				n = -n
			if j == 0 or j == rows - 1:
				n = Vector3(0, -1.0 if j == 0 else 1.0, 0)
			k.paint(c.darkened(0.20 * pow(absf(cos(a * 5.0)), 5.0) + 0.10 * (1.0 - v)).lerp(GOLD, 0.10 * v), 0.45)
			k._vert(q, n)
	k._grid(first, seg + 1, rows)
	if stem:
		k.paint(STEM, 0.2)
		hose(k, [Vector3(0, 1.36, 0), Vector3(0.03, 1.62, 0.01), Vector3(0.14, 1.86, 0.04), Vector3(0.30, 1.96, 0.08)], [0.21, 0.13, 0.11, 0.13], _n(8, 4), 2 if fine > 0.7 else 1)
		if fine > 0.7:
			k.tube([Vector3(0.05, 1.52, 0), Vector3(-0.28, 1.66, 0.14), Vector3(-0.44, 1.50, 0.30), Vector3(-0.36, 1.58, 0.44)], [0.03, 0.028, 0.024, 0.01], 5)
	if face > 0:
		k.paint(GLOW, 0.4, 1.25)
		for g: float in [-1.0, 1.0]:
			if face == 2 and g > 0.0:
				_on(k, [[0.28, 0.645], [0.40, 0.70], [0.52, 0.645]], 0.055)
			elif face == 3:
				_dot(k, g * 0.40, 0.655, 0.17, 0.20)
			else:
				_dot(k, g * 0.40, 0.655, 0.17, 0.17)
		match face:
			1, 2: _on(k, [[-0.62, 0.50], [-0.42, 0.40], [-0.15, 0.35], [0.15, 0.35], [0.42, 0.40], [0.62, 0.50]], 0.080)
			3: _dot(k, 0.0, 0.39, 0.15, 0.15)
			4:
				_on(k, [[-0.64, 0.50], [-0.42, 0.41], [-0.15, 0.37], [0.15, 0.37], [0.42, 0.41], [0.64, 0.50]], 0.12)
				k.paint(c, 0.4)
				for a: float in [-0.24, 0.24]:
					_dot(k, a, 0.435, 0.075, 0.085)
				_dot(k, 0.0, 0.305, 0.075, 0.07)
		k.paint(GLOW, 0.4, 1.25)
		_dot(k, 0.0, 0.535, 0.055, 0.05)
	k.pop()


static func _dot(k: MeshKit, a: float, v: float, w: float, h: float) -> void:
	var q := skin(a, v)
	k.push(q * Vector3(1.0, 1.0, 1.0) + Vector3(sin(a), 0, cos(a)) * 0.004, Vector3(-rad_to_deg((v - 0.5) * 1.5), rad_to_deg(a), 0)).sph(Vector3(w, h, 0.045), _n(12, 7), _n(7, 4)).pop()


static func _on(k: MeshKit, l: Array, r: float) -> void:
	var pts := []
	var q4 := 4 if fine > 0.7 else 2
	for i in (l.size() - 1) * q4 + 1:
		var f := float(i) / q4
		var a: Array = l[int(f)]
		var b: Array = l[mini(l.size() - 1, int(f) + 1)]
		var q := skin(lerpf(a[0], b[0], fmod(f, 1.0)), lerpf(a[1], b[1], fmod(f, 1.0)))
		pts.push_back(q + Vector3(q.x, 0, q.z).normalized() * -r * 0.25)
	k.tube(pts, r, _n(7, 4))


# --- Gespenst ----------------------------------------------------------------------------------------------------------

## Bettlaken-Gespenst, schwebt mit dem Saum auf y = 0. s = Größe (1 = rund 1.3 hoch). arms: 0 hängen, 1 winkt, 2 beide hoch
static func ghost(k: MeshKit, p: Vector3, s: float, c := CREAM, arms := 1, mouth := true, yaw := 0.0) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	var first := k.v.size()
	var n := 30
	for side in 2:
		first = k.v.size()
		for j in 17:
			var v := j / 16.0
			for i in n + 1:
				var a := TAU * i / n
				var y := 0.86 + 0.46 * cos(j / 8.0 * PI * 0.5) if j <= 8 else lerpf(0.86, 0.0, (j - 8) / 8.0)
				var r := 0.46 * sqrt(maxf(0.0, 1.0 - pow(clampf((y - 0.86) / 0.46, 0.0, 1.0), 2.0))) if y > 0.86 else 0.46 + 0.10 * (0.86 - y) + 0.05 * sin(a * 6.0) * smoothstep(0.7, 0.0, y)
				var q := Vector3(sin(a) * r, y + 0.09 * sin(a * 5.0 + 0.6) * smoothstep(0.35, 0.0, y), cos(a) * r)
				var nn := Vector3(sin(a), 0.9 * smoothstep(0.7, 1.3, y), cos(a)).normalized()
				k.paint(c.darkened(0.10 * v) if side == 0 else c.darkened(0.35), 0.15, 0.10 if side == 0 else 0.0)
				k._vert(q * (Vector3.ONE if side == 0 else Vector3(0.95, 1.0, 0.95)), nn * (1.0 if side == 0 else -1.0))
		k._grid(first, n + 1, 17)
	k.paint(c, 0.15, 0.10)
	var up: Array = [[-0.10, -0.10], [0.34, -0.10], [0.34, 0.34]][arms]
	for i in 2:
		var g := 1.0 if i == 0 else -1.0
		hose(k, [Vector3(g * 0.38, 0.78, 0.10), Vector3(g * 0.62, 0.72 + up[i] * 0.4, 0.22), Vector3(g * 0.72, 0.72 + up[i], 0.28)], [0.13, 0.11, 0.09], 9)
	for g: float in [-1.0, 1.0]:
		k.paint(INK, 0.9).push(Vector3(g * 0.165, 0.98, 0.425), Vector3(-8, g * 20, 0)).sph(Vector3(0.080, 0.112, 0.045), 12, 8).pop()
		k.paint(Color.WHITE, 0.9, 0.2).push(Vector3(g * 0.165 + 0.026, 1.03, 0.466)).ball(0.027, 7).pop()
	cheeks(k, Vector3(0.28, 0.83, 0.375), 0.075)
	if mouth:
		k.paint(Color("c9486a"), 0.5).push(Vector3(0, 0.80, 0.455), Vector3(6, 0, 0)).sph(Vector3(0.075, 0.085, 0.03), 11, 7).pop()
		k.paint(PINK, 0.5).push(Vector3(0, 0.765, 0.472)).sph(Vector3(0.045, 0.035, 0.02), 9, 5).pop()
	k.pop()


# --- Hexenhut, Besen, Kessel, Kerzen -------------------------------------------------------------------------------------

## r = Kopfweite, sitzt mit der Krempe auf p. bend = Knick der Spitze
static func hat(k: MeshKit, p: Vector3, r: float, c := NIGHT, band := ORANGE, bend := 1.0, rot := Vector3.ZERO) -> void:
	k.push(p, rot, Vector3.ONE * r)
	k.paint(c, 0.2).lathe([Vector2(0.0, 0.02), Vector2(1.0, 0.0), Vector2(1.62, -0.10), Vector2(1.90, -0.02), Vector2(1.92, 0.05), Vector2(1.60, 0.02), Vector2(1.04, 0.14)], 26)
	var pts := []
	var rad := []
	for i in 11:
		var t := i / 10.0
		pts.push_back(Vector3(bend * 0.95 * pow(t, 2.6), 0.10 + 2.35 * t - bend * 0.62 * pow(t, 4.0), 0))
		rad.push_back(lerpf(1.02, 0.05, pow(t, 0.86)))
	k.tube(pts, rad, 18)
	k.paint(band, 0.4).push(Vector3(0.0, 0.16, 0)).lathe([Vector2(1.03, 0.0), Vector2(1.07, 0.02), Vector2(0.96, 0.34), Vector2(0.90, 0.34)], 22).pop()
	k.paint(GOLD, 0.8).push(Vector3(0, 0.33, 1.03), Vector3(-14, 0, 0)).rbox(Vector3(0.46, 0.40, 0.09), 0.05, 1).pop()
	k.paint(band.darkened(0.35), 0.4).push(Vector3(0, 0.33, 1.06), Vector3(-14, 0, 0)).rbox(Vector3(0.24, 0.20, 0.09), 0.03, 1).pop()
	k.paint(GOLD, 0.8).push(pts[-1]).ball(0.13, 9).pop()
	k.pop()


## Reisigbesen vom Stiel a zum Büschel b
static func broom(k: MeshKit, a: Vector3, b: Vector3, r := 0.05, wood := Color("8a5a3c"), brush := Color("e0a94e")) -> void:
	var d := (b - a).normalized()
	var l := (b - a).length()
	k.paint(wood, 0.2).rod(a, b - d * l * 0.18, r, 8)
	var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var w := d.cross(u)
	var s := b - d * l * 0.26
	for i in 15:
		var t := i * 2.4
		var q := (u * cos(t) + w * sin(t)) * sqrt(i / 15.0)
		k.paint(brush.darkened(0.12 * (i % 3)), 0.1).tube([s + q * r * 1.2, s + d * l * 0.13 + q * r * 4.0, b + d * l * 0.02 * (i % 3) + q * r * 5.0], [r * 0.9, r * 1.0, r * 0.25], 5)
	for q: float in [0.02, 0.07]:
		k.paint(RUSTY, 0.3).rod(s + d * l * q, s + d * l * (q + 0.028), r * 2.3, 9)


## Hexenkessel mit blubberndem Schleim, Boden auf y = 0
static func cauldron(k: MeshKit, p: Vector3, r: float, slime := SLIME, c := Color("776fa8"), legs := true, foam := true) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * r)
	k.paint(c, 0.6).lathe([Vector2(0, 0.10), Vector2(0.55, 0.12), Vector2(0.92, 0.42), Vector2(1.0, 0.80), Vector2(0.86, 1.18), Vector2(0.80, 1.28), Vector2(0.98, 1.34), Vector2(0.98, 1.46), Vector2(0.82, 1.46), Vector2(0.76, 1.30), Vector2(0, 1.28)], 28)
	k.paint(slime, 0.8, 0.45).push(Vector3(0, 1.30, 0)).lathe([Vector2(0.80, 0), Vector2(0.55, 0.06), Vector2(0, 0.09)], 24).pop()
	if legs:
		for i in 3:
			var a := TAU * i / 3.0 + 0.5
			k.paint(c, 0.6).rod(Vector3(sin(a) * 0.55, 0.24, cos(a) * 0.55), Vector3(sin(a) * 0.68, 0.0, cos(a) * 0.68), 0.11, 8)
	for g: float in [-1.0, 1.0]:
		k.paint(c.lightened(0.2), 0.7).push(Vector3(g * 1.02, 0.92, 0), Vector3(0, 0, 90)).torus(0.17, 0.045, 14, 6).pop()
	if foam:
		for i in 9:
			var a := i * 2.4
			var q := 0.12 + 0.065 * i
			k.paint(slime.lightened(0.12 * (i % 3)), 0.9, 0.5).push(Vector3(cos(a) * q, 1.38 + 0.03 * (i % 2), sin(a) * q)).ball(0.17 - 0.010 * i, 10).pop()
		for i in 4:                       # läuft über den Rand
			var a := i * 1.6 + 0.4
			var d := Vector3(sin(a), 0, cos(a))
			var l: float = [0.42, 0.26, 0.55, 0.34][i]
			k.paint(slime, 0.9, 0.4).tube([d * 0.80 + Vector3(0, 1.44, 0), d * 1.0 + Vector3(0, 1.43, 0), d * 1.02 + Vector3(0, 1.43 - l, 0)], [0.10, 0.11, 0.09], 8)
	k.pop()


static func candle(k: MeshKit, p: Vector3, h: float, r := 0.09, c := CREAM) -> void:
	k.paint(c, 0.5, 0.12).push(p).lathe([Vector2(r * 1.25, 0), Vector2(r, h * 0.12), Vector2(r * 0.94, h * 0.94), Vector2(r * 0.80, h), Vector2(0, h * 0.97)], 12).pop()
	for i in 3:
		var a := i * 2.2
		k.push(p + Vector3(sin(a) * r * 0.92, h * (0.80 - 0.14 * i), cos(a) * r * 0.92)).sph(Vector3(r * 0.30, h * 0.13, r * 0.28), 7, 5).pop()
	k.paint(INK, 0.2).rod(p + Vector3(0, h * 0.96, 0), p + Vector3(0, h + r * 0.5, 0), r * 0.12, 5)
	k.paint(Color("ff9a2e"), 0.4, 1.4).push(p + Vector3(0, h + r * 0.4, 0)).lathe([Vector2(0, 0), Vector2(r * 0.52, r * 0.55), Vector2(r * 0.34, r * 1.3), Vector2(0, r * 2.3)], 9).pop()
	k.paint(Color("fff0a8"), 0.4, 1.9).push(p + Vector3(0, h + r * 0.55, r * 0.12)).lathe([Vector2(0, 0), Vector2(r * 0.30, r * 0.4), Vector2(0, r * 1.2)], 8).pop()


# --- Süßes ----------------------------------------------------------------------------------------------------------------

## Maiskorn-Bonbon in drei Farben, Spitze oben
static func corn(k: MeshKit, p: Vector3, h: float, rot := Vector3.ZERO) -> void:
	k.push(p, rot, Vector3(1.0, 1, 0.72) * h)
	k.paint(GOLD, 0.6).lathe([Vector2(0, 0), Vector2(0.26, 0.0), Vector2(0.36, 0.08), Vector2(0.33, 0.34)], _n(16, 7))
	k.paint(ORANGE, 0.6).lathe([Vector2(0.33, 0.34), Vector2(0.225, 0.70)], _n(16, 7))
	k.paint(CREAM, 0.6).lathe([Vector2(0.225, 0.70), Vector2(0.14, 0.92), Vector2(0, 1.0)], _n(16, 7))
	k.pop()


## Eingewickeltes Bonbon, liegt quer
static func candy(k: MeshKit, p: Vector3, r: float, c: Color, rot := Vector3.ZERO, c2 := CREAM) -> void:
	k.push(p, rot, Vector3.ONE * r)
	k.paint(c, 0.8).sph(Vector3(1.0, 0.86, 0.86), _n(16, 7), _n(10, 5))
	for i in 3 if fine > 0.7 else 0:
		k.paint(c2, 0.8).push(Vector3((i - 1) * 0.55, 0, 0), Vector3(0, 0, 90)).torus(0.83 * sqrt(1.0 - pow((i - 1) * 0.55, 2.0)), 0.07, 16, 5).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(c, 0.7).push(Vector3(g * 0.92, 0, 0), Vector3(0, 0, -90 * g)).lathe([Vector2(0.14, 0), Vector2(0.60, 0.72), Vector2(0.50, 0.70), Vector2(0, 0.12)], _n(9)).pop()
	k.pop()


static func lolly(k: MeshKit, p: Vector3, h: float, r: float, c: Color, c2 := CREAM, tilt := Vector3.ZERO) -> void:
	k.push(p, tilt)
	k.paint(CREAM, 0.5).rod(Vector3.ZERO, Vector3(0, h, 0), r * 0.10, 8)
	k.push(Vector3(0, h + r * 0.8, 0), Vector3(90, 0, 0))
	k.paint(c, 0.8).push(Vector3(0, -r * 0.16, 0)).cyl(r, r * 0.32, r * 0.12, _n(24, 12)).pop()
	k.pop()
	for side: float in [-1.0, 1.0]:
		var pts := []
		for i in 26 if fine > 0.7 else 13:
			var a := i * (0.52 if fine > 0.7 else 1.04)
			pts.push_back(Vector3(cos(a) * r * i / (28.0 if fine > 0.7 else 14.0), h + r * 0.8 + sin(a) * r * i / (28.0 if fine > 0.7 else 14.0), side * r * 0.17))
		k.paint(c2, 0.8).tube(pts, r * 0.065, _n(5, 3))
	k.pop()


# --- Tiere -------------------------------------------------------------------------------------------------------------------

static func bat_wing(k: MeshKit, g: float, s: float, c := PLUM, at := Vector3.ZERO) -> void:
	var tips := [Vector3(0.0, 0.10, 0.0), Vector3(0.42, 0.40, 0.0), Vector3(0.95, 0.46, -0.04), Vector3(1.36, 0.16, -0.10), Vector3(1.02, 0.02, -0.06), Vector3(0.92, -0.20, -0.06), Vector3(0.60, -0.06, -0.03), Vector3(0.44, -0.28, -0.03), Vector3(0.20, -0.10, 0.0)]
	for side in 2:
		var first := k.v.size()
		k.paint(c.lerp(PINK, 0.10) if side == 0 else c.darkened(0.12), 0.25)
		var n := Vector3(0, 0, 1.0 if side == 0 else -1.0)
		k._vert(at + Vector3(g * 0.36, 0.12, 0.03) * s, n)
		for q: Vector3 in tips:
			k._vert(at + Vector3(q.x * g, q.y, q.z) * s, n)
		for i in tips.size():
			var a := first + 1 + i
			var b := first + 1 + (i + 1) % tips.size()
			k._tri(first, a, b)
			k._tri(first, b, a)
	k.paint(c.darkened(0.25), 0.3)
	k.tube([at, at + Vector3(g * 0.42, 0.40, 0) * s, at + Vector3(g * 0.95, 0.46, -0.04) * s, at + Vector3(g * 1.36, 0.16, -0.10) * s], [0.06 * s, 0.045 * s, 0.035 * s, 0.012 * s], 6)
	for q: Vector3 in [Vector3(0.92, -0.20, -0.06), Vector3(0.44, -0.28, -0.03)]:
		k.tube([at + Vector3(g * 0.62, 0.42, -0.02) * s, at + Vector3(q.x * g, q.y, q.z) * s], [0.03 * s, 0.010 * s], 5)


## Fledermaus, Mitte bei p, s = Größe (Kopf rund 0.42 breit)
static func bat(k: MeshKit, p: Vector3, s: float, c := PLUM, wings := true, rot := Vector3.ZERO) -> void:
	k.push(p, rot, Vector3.ONE * s)
	ell(k, Vector3(0, -0.16, 0), Vector3(0.25, 0.30, 0.22), c, Vector3.ZERO, 14)
	ell(k, Vector3(0, -0.18, 0.08), Vector3(0.18, 0.22, 0.16), c.lightened(0.35), Vector3.ZERO, 12)
	ell(k, Vector3(0, 0.22, 0.04), Vector3(0.33, 0.29, 0.28), c, Vector3.ZERO, 18)
	for g: float in [-1.0, 1.0]:
		k.paint(c, 0.25).push(Vector3(g * 0.21, 0.42, 0.0), Vector3(0, 0, -g * 20)).lathe([Vector2(0.13, 0), Vector2(0.12, 0.10), Vector2(0, 0.34)], 10).pop()
		k.paint(PINK, 0.3).push(Vector3(g * 0.215, 0.43, 0.06), Vector3(10, 0, -g * 20)).lathe([Vector2(0.075, 0), Vector2(0.065, 0.08), Vector2(0, 0.22)], 8).pop()
		k.paint(Color.WHITE, 0.7).push(Vector3(g * 0.055, 0.085, 0.29), Vector3(180, 0, 0)).lathe([Vector2(0.024, 0), Vector2(0, 0.06)], 6).pop()
	eyes(k, Vector3(0.13, 0.25, 0.25), 0.095)
	cheeks(k, Vector3(0.22, 0.13, 0.245), 0.05)
	M.smile(k, Vector3(0, 0.10, 0.315), 0.085, 0.012, 0.03)
	if wings:
		for g: float in [-1.0, 1.0]:
			bat_wing(k, g, 1.0, c, Vector3(g * 0.18, -0.06, -0.06))
	k.pop()


static func cat_head(k: MeshKit, p: Vector3, s: float, c := INK, eye := GOLD) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	ell(k, Vector3.ZERO, Vector3(0.50, 0.42, 0.42), c, Vector3.ZERO, 24)
	for g: float in [-1.0, 1.0]:
		k.paint(c, 0.3).push(Vector3(g * 0.30, 0.26, 0.0), Vector3(0, 0, -g * 16)).lathe([Vector2(0.20, 0), Vector2(0.12, 0.20), Vector2(0, 0.42)], 12).pop()
		k.paint(PINK, 0.3).push(Vector3(g * 0.30, 0.28, 0.08), Vector3(10, 0, -g * 16)).lathe([Vector2(0.11, 0), Vector2(0.065, 0.16), Vector2(0, 0.30)], 9).pop()
		k.paint(eye, 0.9, 0.35).push(Vector3(g * 0.19, 0.05, 0.345), Vector3(0, g * 16, 0)).sph(Vector3(0.125, 0.135, 0.07), 15, 9).pop()
		k.paint(Color("241c30"), 0.9).push(Vector3(g * 0.182, 0.05, 0.402), Vector3(0, g * 10, 0)).sph(Vector3(0.050, 0.095, 0.025), 10, 7).pop()
		k.paint(Color.WHITE, 0.9, 0.2).push(Vector3(g * 0.182 + 0.04, 0.10, 0.418)).ball(0.024, 7).pop()
		for i in 2:
			k.paint(CREAM, 0.3).rod(Vector3(g * 0.20, -0.12 - i * 0.05, 0.36), Vector3(g * 0.56, -0.08 - i * 0.11, 0.30), 0.011, 4)
	ell(k, Vector3(0, -0.13, 0.36), Vector3(0.17, 0.11, 0.09), c.lightened(0.16), Vector3.ZERO, 13)
	ell(k, Vector3(0, -0.065, 0.445), Vector3(0.045, 0.032, 0.03), PINK, Vector3.ZERO, 8)
	M.smile(k, Vector3(0, -0.155, 0.445), 0.09, 0.012, 0.03)
	k.pop()


## Katze: arch 0 sitzt, 1 macht einen Buckel. Steht auf y = 0, rund 1.5 hoch
static func cat(k: MeshKit, p: Vector3, s: float, c := INK, arch := 0, yaw := 0.0, eye := GOLD) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	if arch == 0:
		ell(k, Vector3(0, 0.40, -0.05), Vector3(0.36, 0.44, 0.38), c, Vector3.ZERO, 18)
		ell(k, Vector3(0, 0.46, 0.14), Vector3(0.20, 0.30, 0.20), c.lightened(0.18), Vector3.ZERO, 13)
		for g: float in [-1.0, 1.0]:
			k.paint(c, 0.3).rod(Vector3(g * 0.13, 0.46, 0.22), Vector3(g * 0.14, 0.08, 0.30), 0.085, 9)
			ell(k, Vector3(g * 0.14, 0.07, 0.34), Vector3(0.10, 0.07, 0.13), c.lightened(0.18), Vector3.ZERO, 9)
			ell(k, Vector3(g * 0.30, 0.18, 0.02), Vector3(0.15, 0.18, 0.24), c, Vector3.ZERO, 11)
		k.paint(c, 0.3)
		hose(k, [Vector3(0.10, 0.12, -0.34), Vector3(0.48, 0.10, -0.30), Vector3(0.62, 0.36, -0.16), Vector3(0.52, 0.66, -0.12), Vector3(0.62, 0.84, -0.10)], [0.085, 0.085, 0.08, 0.075, 0.05], 9)
		cat_head(k, Vector3(0, 1.04, 0.10), 0.92, c, eye)
	else:
		k.paint(c, 0.3)
		hose(k, [Vector3(0, 0.62, 0.62), Vector3(0, 0.92, 0.42), Vector3(0, 1.16, 0.06), Vector3(0, 1.02, -0.34), Vector3(0, 0.66, -0.60)], [0.20, 0.26, 0.28, 0.27, 0.20], 14)
		for g: float in [-1.0, 1.0]:
			for z: float in [0.56, -0.56]:
				k.paint(c, 0.3).rod(Vector3(g * 0.13, 0.66, z), Vector3(g * 0.15, 0.07, z * 1.12), 0.085, 9)
				ell(k, Vector3(g * 0.15, 0.06, z * 1.12 + 0.05), Vector3(0.10, 0.065, 0.13), c.lightened(0.18), Vector3.ZERO, 9)
		k.paint(c, 0.3)
		hose(k, [Vector3(0, 0.80, -0.64), Vector3(0, 1.20, -0.84), Vector3(0.05, 1.62, -0.76), Vector3(0, 1.92, -0.90)], [0.10, 0.13, 0.13, 0.05], 9)
		cat_head(k, Vector3(0, 0.98, 0.84), 0.80, c, eye)
	k.pop()


## Kulleraugen-Spinne, Körpermitte bei p. legs = Länge der Beine
static func spider(k: MeshKit, p: Vector3, s: float, c := PLUM, legs := 0.85, hat_ := false) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	ell(k, Vector3(0, 0.04, -0.34), Vector3(0.42, 0.38, 0.44), c, Vector3.ZERO, 18)
	for i in 3:
		k.paint(c.lightened(0.35), 0.3).push(Vector3(0, 0.30 - i * 0.03, -0.20 - i * 0.20), Vector3(-10 - i * 26, 0, 0)).sph(Vector3(0.11 - i * 0.02, 0.03, 0.075), 10, 5).pop()
	ell(k, Vector3(0, 0.04, 0.14), Vector3(0.34, 0.31, 0.31), c, Vector3.ZERO, 18)
	for i in 4:
		for g: float in [-1.0, 1.0]:
			var a := deg_to_rad(28.0 + i * 38.0)
			var d := Vector3(sin(a) * g, 0, cos(a))
			k.paint(c.darkened(0.12), 0.3).tube([d * 0.22 + Vector3(0, 0.0, 0), d * (0.22 + legs * 0.5) + Vector3(0, 0.36, 0), d * (0.22 + legs) + Vector3(0, -0.28, 0)], [0.06, 0.05, 0.035], _n(7, 4))
			ell(k, d * (0.22 + legs) + Vector3(0, -0.28, 0), Vector3(0.06, 0.05, 0.06), ORANGE, Vector3.ZERO, 7)
	eyes(k, Vector3(0.135, 0.12, 0.38), 0.12)
	cheeks(k, Vector3(0.25, -0.03, 0.375), 0.05)
	M.smile(k, Vector3(0, -0.06, 0.445), 0.10, 0.014, 0.04)
	if hat_:
		hat(k, Vector3(0.05, 0.31, 0.10), 0.17, NIGHT, ORANGE, 1.0, Vector3(-6, 0, -12))
	k.pop()


## Spinnennetz in der Ebene x-y, Mitte p
static func web(k: MeshKit, p: Vector3, r: float, rot := Vector3.ZERO, n := 8, c := Color("efe6ff"), t := 0.012) -> void:
	k.push(p, rot)
	k.paint(c, 0.4, 0.15)
	var sd := 4 if fine > 0.7 else 3
	for i in n:
		var a := TAU * i / n
		k.rod(Vector3.ZERO, Vector3(cos(a), sin(a), 0) * r, t, sd)
	for j in 3:
		var q := r * (0.32 + 0.27 * j)
		for i in n:
			var a := TAU * i / n
			var b := TAU * (i + 1) / n
			var m := (a + b) * 0.5
			k.tube([Vector3(cos(a), sin(a), 0) * q, Vector3(cos(m), sin(m), 0) * q * 0.84, Vector3(cos(b), sin(b), 0) * q], t * 0.8, sd, false)
	k.pop()


## Eule, sitzt auf y = 0, rund 0.9 hoch
static func owl(k: MeshKit, p: Vector3, s: float, c := Color("9a6a4a"), yaw := 0.0) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	ell(k, Vector3(0, 0.42, 0), Vector3(0.36, 0.44, 0.32), c, Vector3.ZERO, 18)
	ell(k, Vector3(0, 0.30, 0.13), Vector3(0.24, 0.28, 0.22), c.lightened(0.42), Vector3.ZERO, 14)
	for g: float in [-1.0, 1.0]:
		ell(k, Vector3(g * 0.33, 0.38, 0.0), Vector3(0.09, 0.28, 0.20), c.darkened(0.18), Vector3(0, 0, g * 10), 11)
		k.paint(c, 0.2).push(Vector3(g * 0.20, 0.78, 0.02), Vector3(0, 0, -g * 24)).lathe([Vector2(0.09, 0), Vector2(0, 0.22)], 8).pop()
		ell(k, Vector3(g * 0.155, 0.60, 0.22), Vector3(0.17, 0.17, 0.08), c.lightened(0.42), Vector3(0, g * 14, 0), 14)
		for i in 3:
			ell(k, Vector3(g * 0.12 + (i - 1) * 0.055, 0.02, 0.18), Vector3(0.032, 0.03, 0.07), ORANGE, Vector3.ZERO, 6)
	eyes(k, Vector3(0.155, 0.61, 0.28), 0.10)
	k.paint(ORANGE, 0.5).push(Vector3(0, 0.55, 0.30), Vector3(130, 0, 0)).lathe([Vector2(0.055, 0), Vector2(0, 0.13)], 7).pop()
	k.pop()


## Leuchtpilz
static func shroom(k: MeshKit, p: Vector3, h: float, c := TEAL, tilt := 0.0) -> void:
	k.push(p, Vector3(0, 0, tilt), Vector3.ONE * h)
	k.paint(CREAM, 0.2, 0.15).tube([Vector3.ZERO, Vector3(0.03, 0.35, 0), Vector3(0, 0.68, 0)], [0.13, 0.09, 0.10], _n(9))
	k.paint(c, 0.5, 0.40).push(Vector3(0, 0.62, 0)).lathe([Vector2(0.10, 0.04), Vector2(0.44, -0.06), Vector2(0.46, 0.02), Vector2(0.34, 0.24), Vector2(0.14, 0.36), Vector2(0, 0.38)], _n(18, 9)).pop()
	for i in 6 if fine > 0.7 else 3:
		var a := i * 2.4
		k.paint(CREAM, 0.4, 0.5).push(Vector3(sin(a) * 0.05 * (i + 2), 0.96 - 0.022 * i * i * 0.6, cos(a) * 0.05 * (i + 2))).ball(0.045, 6).pop()
	k.pop()


static func _shelf() -> Dictionary:
	var o := {}
	var n := func(id: String) -> MeshKit:
		var k := MeshKit.new()
		o[id] = k
		return k
	for i in 5:
		pumpkin(n.call("kuerbis%d" % i), Vector3.ZERO, 1.0, [ORANGE, RUSTY, ORANGE, GOLD, CREAM][i], i)
	for i in 3:
		ghost(n.call("geist%d" % i), Vector3.ZERO, 1.0, [CREAM, LILAC.lerp(CREAM, 0.6), SLIME.lerp(CREAM, 0.7)][i], i)
	hat(n.call("hut"), Vector3.ZERO, 0.5)
	broom(n.call("besen"), Vector3(-0.8, 0.9, 0), Vector3(0.8, 0.3, 0))
	cauldron(n.call("kessel"), Vector3.ZERO, 1.0)
	var c: MeshKit = n.call("suess")
	corn(c, Vector3(-0.9, 0, 0), 0.8)
	candy(c, Vector3(0, 0.3, 0), 0.3, PINK)
	lolly(c, Vector3(0.9, 0, 0), 0.8, 0.4, PLUM)
	candle(c, Vector3(0, 0, 0.7), 0.4)
	bat(n.call("fledermaus"), Vector3.ZERO, 1.0)
	cat(n.call("katze"), Vector3.ZERO, 1.0)
	cat(n.call("buckel"), Vector3.ZERO, 1.0, INK, 1, 50.0)
	spider(n.call("spinne"), Vector3.ZERO, 1.0, PLUM, 0.85, true)
	web(n.call("netz"), Vector3.ZERO, 1.0)
	owl(n.call("eule"), Vector3.ZERO, 1.0)
	shroom(n.call("pilz"), Vector3.ZERO, 1.0)
	return o
