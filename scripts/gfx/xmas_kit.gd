class_name XmasKit
extends RefCounted
## Baukasten fürs Weihnachtswunderland: Tannen, Zuckerstangen, Geschenke, Lebkuchenleute, Wichtel, Rentiere, Nussknacker, Weihnachtsmann, Glocken, Kakao.
## Alles warm: Rot, Tannengrün, Gold, Lebkuchen und Zuckerguss. Eis und Gletscher gehören ins Schneeland.

const M := preload("res://scripts/gfx/models.gd")
const K := preload("res://scripts/gfx/spuk_kit.gd")
const RED := Color("e8434a")
const GREEN := Color("3aa866")
const PINE := Color("389a69")
const PINE2 := Color("66c789")
const GOLD := Color("ffc93c")
const CREAM := Color("fff6e8")
const GINGER := Color("d9975a")
const GINGER2 := Color("b87642")
const ICING := Color("fffaf4")
const MINT := Color("a8e6cc")
const PINK := Color("ffa8c6")
const BLUE := Color("6ab4ea")
const COCOA := Color("9a6644")
const INK := Color("5a4038")
const SKIN := Color("ffd9b8")
const GLOW := Color("ffe08a")
const FUR := Color("c08a58")
const COATS := [RED, GREEN, GOLD, BLUE, PINK, Color("9a7ad8"), Color("f5924a")]


static func ell(k: MeshKit, p: Vector3, r: Vector3, c: Color, rot := Vector3.ZERO, seg := 12, gloss := 0.3, glow := 0.0) -> void:
	K.ell(k, p, r, c, rot, seg, gloss, glow)


## Geringelter Schlauch, n Streifen
static func striped(k: MeshKit, pts: Array, r: float, c1 := RED, c2 := ICING, n := 9, sides := 9) -> void:
	var s := K.soft(pts, 4)
	var m := s.size() - 1
	for i in n:
		var a := int(float(i) / n * m)
		var b := maxi(a + 1, int(float(i + 1) / n * m))
		k.paint(c1 if i % 2 == 0 else c2, 0.6).tube(s.slice(a, mini(m, b) + 1), r, sides, true)


## Zuckerstange, steht bei p, h hoch, Haken nach +x (vor dem Drehen)
static func cane(k: MeshKit, p: Vector3, h: float, r := 0.0, yaw := 0.0, c := RED, tilt := 0.0) -> void:
	r = r if r > 0.0 else h * 0.055
	var w := h * 0.17
	k.push(p, Vector3(0, yaw, tilt))
	var pts := [Vector3(0, 0, 0), Vector3(0, h * 0.28, 0), Vector3(0, h * 0.55, 0), Vector3(0, h - w, 0)]
	for i in range(1, 6):
		var a := PI - PI * i / 5.0
		pts.push_back(Vector3(w + cos(a) * w, h - w + sin(a) * w, 0))
	pts.push_back(Vector3(w * 2.0, h - w * 1.7, 0))
	striped(k, pts, r, c, ICING, 11 if K.fine > 0.7 else 9, 9 if K.fine > 0.7 else 6)
	k.pop()


static func star(k: MeshKit, p: Vector3, r: float, rot := Vector3.ZERO, c := Color("ffe27a"), glow := 1.1) -> void:
	k.paint(c, 0.7, glow).push(p, rot).prism(MeshKit.star(5, r, r * 0.46), r * 0.28).pop()


static func bauble(k: MeshKit, p: Vector3, r: float, c: Color, seg := 11) -> void:
	k.paint(c, 0.95, 0.06).push(p).ball(r, seg).pop()
	k.paint(GOLD, 0.8).push(p + Vector3(0, r * 0.92, 0)).cyl(r * 0.26, r * 0.24, 0.0, 7).pop()


## Tannenbaum. decor 0: nur Zuckerguss, 1: Kugeln und Lichter, 2: dazu Stern
static func tree(k: MeshKit, p: Vector3, h: float, decor := 1, seed_ := 0.0, c := PINE) -> void:
	var seg := 16 if K.fine > 0.7 else 10
	var tiers := 4 if h > 2.0 else 3
	k.push(p, Vector3(0, seed_ * 57.0, 0))
	k.paint(GINGER2, 0.1).cyl(h * 0.055, h * 0.24, 0.0, 8)
	for q in tiers:
		var y0 := h * (0.14 + 0.62 * q / tiers)
		var hh := h * lerpf(0.42, 0.30, float(q) / tiers)
		var r := h * lerpf(0.33, 0.15, float(q) / maxi(1, tiers - 1))
		var first := k.v.size()
		for j in 4:                              # Schürze mit gewelltem Saum
			var v := j / 3.0
			for i in seg + 1:
				var a := TAU * i / seg
				var w := 1.0 + (0.11 if i % 2 == 0 else -0.05) * (1.0 - v) * 1.0
				var rr: float = r * [1.0, 0.72, 0.36, 0.02][j] * w
				k.paint(c.darkened(0.10 * (1.0 - v)).lerp(PINE2, 0.35 * v + (0.18 if i % 2 == 0 else 0.0)).lerp(ICING, 0.0 if j != 1 else 0.80 if (i * 7 + q * 3) % 5 < 2 else 0.12), 0.12)
				k._vert(Vector3(sin(a) * rr, y0 + hh * [0.0, 0.30, 0.66, 1.0][j] - (0.05 * h if j == 0 and i % 2 == 0 else 0.0), cos(a) * rr), Vector3(sin(a), 0.55, cos(a)).normalized())
		k._grid(first, seg + 1, 4)
		k.paint(c.darkened(0.3), 0.05).push(Vector3(0, y0 + 0.02 * h, 0)).cyl(r * 0.80, 0.01, 0.0, seg).pop()
		var n := (seg / 2) if decor > 0 else 0
		for i in n:                             # an jeder Spitze hängt etwas
			var a := TAU * (i * 2) / seg
			var at := Vector3(sin(a) * r * 1.08, y0 - h * 0.075, cos(a) * r * 1.08)
			if (i + q) % 2 == 0:
				bauble(k, at, h * 0.030 + 0.02, COATS[(i * 3 + q + int(seed_)) % 5], 8)
			else:
				k.paint(GLOW, 0.5, 1.3).push(at + Vector3(0, h * 0.035, 0)).ball(h * 0.020 + 0.015, 6).pop()
	var tip := h * (0.14 + 0.62 * (tiers - 1.0) / tiers + lerpf(0.42, 0.30, (tiers - 1.0) / tiers))
	if decor > 1:
		star(k, Vector3(0, tip + h * 0.045, 0), h * 0.085 + 0.04)
	else:
		ell(k, Vector3(0, tip - h * 0.012, 0), Vector3(h * 0.032, h * 0.036, h * 0.032), ICING, Vector3.ZERO, 7)
	k.pop()


## Geschenk: s = Breite, Höhe, Tiefe. bow: Schleife
static func gift(k: MeshKit, p: Vector3, s: Vector3, c: Color, rib := GOLD, yaw := 0.0, bow := true, dots := false) -> void:
	k.push(p, Vector3(0, yaw, 0))
	var m := minf(s.x, s.z)
	k.paint(c, 0.4).push(Vector3(0, s.y * 0.41, 0)).rbox(Vector3(s.x, s.y * 0.82, s.z), m * 0.05, 1).pop()
	k.paint(c.lightened(0.10), 0.4).push(Vector3(0, s.y * 0.89, 0)).rbox(Vector3(s.x * 1.07, s.y * 0.22, s.z * 1.07), m * 0.05, 1).pop()
	k.paint(rib, 0.6)
	k.push(Vector3(0, s.y * 0.41, 0)).rbox(Vector3(s.x * 0.18, s.y * 0.84, s.z * 1.02), m * 0.01, 1).rbox(Vector3(s.x * 1.02, s.y * 0.84, s.z * 0.18), m * 0.01, 1).pop()
	k.push(Vector3(0, s.y * 0.895, 0)).rbox(Vector3(s.x * 0.18, s.y * 0.235, s.z * 1.09), m * 0.01, 1).rbox(Vector3(s.x * 1.09, s.y * 0.235, s.z * 0.18), m * 0.01, 1).pop()
	if dots:
		for i in 8:
			var a := i * 2.4
			ell(k, Vector3(s.x * 0.36 * cos(a), s.y * (0.18 + 0.07 * i), s.z * 0.505), Vector3(0.045, 0.045, 0.012) * m, ICING, Vector3.ZERO, 7)
	if bow:
		k.paint(rib, 0.6)
		for g: float in [-1.0, 1.0]:
			K.hose(k, [Vector3(0, s.y * 1.01, 0), Vector3(g * m * 0.20, s.y * 1.01 + m * 0.24, 0), Vector3(g * m * 0.40, s.y * 1.01 + m * 0.15, 0), Vector3(g * m * 0.24, s.y * 1.01 + m * 0.03, 0), Vector3(0, s.y * 1.01 + m * 0.02, 0)], m * 0.055, 7, 2)
		ell(k, Vector3(0, s.y * 1.02 + m * 0.03, 0), Vector3(0.09, 0.08, 0.09) * m, rib.lightened(0.1), Vector3.ZERO, 8)
	k.pop()


static func _eyes(k: MeshKit, p: Vector3, r: float) -> void:      ## Knopfaugen
	for g: float in [-1.0, 1.0]:
		ell(k, Vector3(g * p.x, p.y, p.z), Vector3(r, r * 1.15, r * 0.5), INK, Vector3.ZERO, 9, 0.9)
		ell(k, Vector3(g * p.x + r * 0.28, p.y + r * 0.40, p.z + r * 0.42), Vector3(r, r, r * 0.4) * 0.32, Color.WHITE, Vector3.ZERO, 6, 0.9)


## Lebkuchenmann, etwa 1.5·s hoch, schaut nach +z. arms 0: unten, 1: winkt, 2: beide hoch
static func ginger(k: MeshKit, p: Vector3, s: float, arms := 1, yaw := 0.0, c := GINGER, sash := RED) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	for g: float in [-1.0, 1.0]:
		k.paint(c, 0.15)
		K.hose(k, [Vector3(g * 0.10, 0.46, 0), Vector3(g * 0.20, 0.24, 0), Vector3(g * 0.25, 0.13, 0.02)], [0.17, 0.155, 0.15], 11)
		var up := arms == 2 or arms == 1 and g > 0.0
		K.hose(k, [Vector3(g * 0.14, 0.72, 0), Vector3(g * 0.36, 0.76 if up else 0.62, 0.02), Vector3(g * 0.55, 1.00 if up else 0.48, 0.04)], [0.13, 0.125, 0.13], 11)
		k.paint(ICING, 0.4)                       # Zuckergussbündchen
		k.tube([Vector3(g * 0.10 - 0.01, 0.17, 0.155), Vector3(g * 0.24, 0.20, 0.185), Vector3(g * 0.38, 0.17, 0.125)], 0.022, 6)
	ell(k, Vector3(0, 0.60, 0), Vector3(0.26, 0.28, 0.17), c, Vector3.ZERO, 18, 0.15)
	ell(k, Vector3(0, 1.12, 0), Vector3(0.345, 0.325, 0.20), c, Vector3.ZERO, 22, 0.15)
	k.paint(ICING, 0.4)
	var ring := []
	for i in 21:                                 # gewellter Zuckergussrand ums Gesicht
		var a := TAU * i / 20.0
		ring.push_back(Vector3(cos(a) * (0.295 + 0.018 * sin(i * PI)), 1.12 + sin(a) * 0.275, 0.115))
	k.tube(ring, 0.020, 6)
	_eyes(k, Vector3(0.115, 1.155, 0.185), 0.050)
	M.smile(k, Vector3(0, 1.055, 0.205), 0.105, 0.016, 0.050)
	for g: float in [-1.0, 1.0]:
		ell(k, Vector3(g * 0.20, 1.06, 0.165), Vector3(0.042, 0.028, 0.014), PINK, Vector3(0, g * 24, 0), 8)
	for i in 2:
		ell(k, Vector3(0, 0.66 - 0.16 * i, 0.165), Vector3(0.042, 0.042, 0.03), [GREEN, GOLD][i], Vector3.ZERO, 9, 0.8)
	for g: float in [-1.0, 1.0]:                # Schleife
		k.paint(sash, 0.4).push(Vector3(g * 0.075, 0.835, 0.165), Vector3(0, 0, g * 90)).lathe([Vector2(0.022, -0.06), Vector2(0.065, 0.055), Vector2(0, 0.06)], 9).pop()
	k.pop()


## Zipfelmütze mit Bommel und Pelzrand, sitzt bei p, r = Radius
static func cap(k: MeshKit, p: Vector3, r: float, c := RED, rot := Vector3.ZERO, brim := true) -> void:
	k.push(p, rot, Vector3.ONE * r)
	k.paint(c, 0.15)
	K.hose(k, [Vector3(0, -0.05, 0), Vector3(0, 0.48, -0.02), Vector3(0.22, 0.96, -0.06), Vector3(0.72, 1.12, -0.04), Vector3(1.05, 0.72, 0.04)], [0.96, 0.78, 0.52, 0.28, 0.10], 14)
	ell(k, Vector3(1.08, 0.58, 0.05), Vector3(0.24, 0.24, 0.24), ICING, Vector3.ZERO, 11, 0.1)
	if brim:
		k.paint(ICING, 0.08).torus(0.97, 0.20, 22, 8)
	k.pop()


## Wichtel, etwa 1.35·s hoch. arms wie ginger
static func elf(k: MeshKit, p: Vector3, s: float, c := GREEN, arms := 1, yaw := 0.0, c2 := RED) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	for g: float in [-1.0, 1.0]:
		striped(k, [Vector3(g * 0.11, 0.36, 0), Vector3(g * 0.12, 0.22, 0), Vector3(g * 0.12, 0.08, 0)], 0.062, c2, ICING, 5, 9)
		k.paint(c, 0.3)
		K.hose(k, [Vector3(g * 0.12, 0.055, -0.06), Vector3(g * 0.13, 0.055, 0.10), Vector3(g * 0.14, 0.08, 0.20), Vector3(g * 0.14, 0.17, 0.215)], [0.065, 0.075, 0.045, 0.012], 9)
		var up := arms == 2 or arms == 1 and g > 0.0
		var e := Vector3(g * 0.42, 0.88 if up else 0.42, 0.07 if arms < 3 else 0.28)
		if arms == 3:
			e = Vector3(g * 0.20, 0.56, 0.32)
		k.paint(c, 0.2)
		K.hose(k, [Vector3(g * 0.12, 0.62, 0), Vector3(g * 0.29, 0.60, 0.04).lerp(e, 0.2), e], [0.075, 0.075, 0.070], 9)
		ell(k, e + (e - Vector3(g * 0.12, 0.62, 0)).normalized() * 0.075, Vector3(0.062, 0.062, 0.062), SKIN, Vector3.ZERO, 9)
	k.paint(c, 0.2).push(Vector3(0, 0.30, 0)).lathe([Vector2(0, 0), Vector2(0.235, 0.01), Vector2(0.245, 0.05), Vector2(0.18, 0.24), Vector2(0.10, 0.38), Vector2(0, 0.40)], 18).pop()
	for i in 8:                                  # Zackenkragen und Saum
		var a := TAU * i / 8.0
		k.paint(c2, 0.2).push(Vector3(sin(a) * 0.13, 0.665, cos(a) * 0.13), Vector3(-118, rad_to_deg(a), 0), Vector3(1, 1, 0.4)).lathe([Vector2(0.055, 0), Vector2(0, 0.10)], 6).pop()
	k.paint(INK, 0.3).push(Vector3(0, 0.42, 0)).torus(0.205, 0.022, 18, 5).pop()
	ell(k, Vector3(0, 0.42, 0.215), Vector3(0.042, 0.036, 0.02), GOLD, Vector3.ZERO, 8, 0.8)
	k.paint(SKIN, 0.3).push(Vector3(0, 0.90, 0.01)).sph(Vector3(0.265, 0.235, 0.24), 22, 14).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(SKIN, 0.3).push(Vector3(g * 0.25, 0.92, 0.0), Vector3(0, 0, -g * 68), Vector3(1, 1, 0.45)).lathe([Vector2(0.075, 0), Vector2(0.05, 0.10), Vector2(0, 0.20)], 9).pop()
		ell(k, Vector3(g * 0.155, 0.845, 0.198), Vector3(0.042, 0.027, 0.014), PINK, Vector3(0, g * 30, 0), 8)
	_eyes(k, Vector3(0.092, 0.925, 0.225), 0.040)
	ell(k, Vector3(0, 0.875, 0.255), Vector3(0.036, 0.032, 0.03), SKIN.darkened(0.08), Vector3.ZERO, 9)
	M.smile(k, Vector3(0, 0.815, 0.232), 0.072, 0.012, 0.030)
	cap(k, Vector3(0, 1.03, -0.02), 0.225, c2 if c != c2 else GREEN, Vector3(-10, 0, -5))
	k.pop()


## Rentier, etwa 2.2·s lang, Rücken bei 1.05·s, schaut nach +z
static func deer(k: MeshKit, p: Vector3, s: float, yaw := 0.0, c := FUR, nose := RED, run := 0.0, legs := true) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	if legs:
		for g: float in [-1.0, 1.0]:
			for z: float in [0.42, -0.48]:
				var f := run * (1.0 if (g > 0.0) == (z > 0.0) else -0.7) * 0.42
				k.paint(c.darkened(0.08), 0.2)
				K.hose(k, [Vector3(g * 0.17, 0.80, z), Vector3(g * 0.19, 0.42, z + f * 0.5), Vector3(g * 0.19, 0.10 + absf(f) * 0.25, z + f)], [0.13, 0.085, 0.075], 9)
				ell(k, Vector3(g * 0.19, 0.06 + absf(f) * 0.25, z + f + 0.02), Vector3(0.085, 0.07, 0.10), INK, Vector3.ZERO, 9)
	deer_body(k, c)
	deer_head(k, Vector3(0, 1.42, 0.92), c, nose)
	k.pop()


static func deer_body(k: MeshKit, c := FUR) -> void:
	ell(k, Vector3(0, 0.88, -0.05), Vector3(0.30, 0.30, 0.68), c, Vector3.ZERO, 20, 0.15)
	ell(k, Vector3(0, 0.78, 0.0), Vector3(0.24, 0.24, 0.60), CREAM.darkened(0.06), Vector3.ZERO, 16, 0.15)
	k.paint(c, 0.15)
	K.hose(k, [Vector3(0, 0.96, 0.44), Vector3(0, 1.16, 0.68), Vector3(0, 1.36, 0.84)], [0.21, 0.16, 0.14], 12)
	ell(k, Vector3(0, 1.02, -0.74), Vector3(0.09, 0.13, 0.08), CREAM, Vector3(-30, 0, 0), 10, 0.1)
	k.paint(RED, 0.35).push(Vector3(0, 1.10, 0.63), Vector3(48, 0, 0)).torus(0.195, 0.045, 20, 7).pop()
	bell(k, Vector3(0, 0.90, 0.80), 0.085)


## Kopf mit Geweih, Mitte p
static func deer_head(k: MeshKit, p: Vector3, c := FUR, nose := RED, s := 1.0) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	ell(k, Vector3(0, 0.03, 0.0), Vector3(0.235, 0.225, 0.235), c, Vector3.ZERO, 20, 0.15)
	ell(k, Vector3(0, -0.07, 0.22), Vector3(0.155, 0.125, 0.16), CREAM.darkened(0.04), Vector3.ZERO, 16, 0.2)
	ell(k, Vector3(0, -0.01, 0.375), Vector3(0.078, 0.068, 0.06), nose, Vector3.ZERO, 13, 0.9, 0.55 if nose == RED else 0.0)
	_eyes(k, Vector3(0.105, 0.09, 0.205), 0.047)
	M.smile(k, Vector3(0, -0.13, 0.365), 0.060, 0.011, 0.025)
	for g: float in [-1.0, 1.0]:
		ell(k, Vector3(g * 0.26, 0.10, -0.06), Vector3(0.14, 0.055, 0.075), c.darkened(0.05), Vector3(0, g * 20, g * 22), 10, 0.15)
		k.paint(Color("8a6242"), 0.2)
		K.hose(k, [Vector3(g * 0.09, 0.20, -0.05), Vector3(g * 0.21, 0.42, -0.10), Vector3(g * 0.24, 0.66, -0.08), Vector3(g * 0.17, 0.86, -0.02)], [0.040, 0.036, 0.030, 0.012], 7)
		K.hose(k, [Vector3(g * 0.20, 0.42, -0.10), Vector3(g * 0.36, 0.52, -0.06), Vector3(g * 0.40, 0.66, 0.0)], [0.032, 0.026, 0.010], 6)
		K.hose(k, [Vector3(g * 0.235, 0.64, -0.08), Vector3(g * 0.36, 0.74, -0.04), Vector3(g * 0.37, 0.86, 0.0)], [0.026, 0.021, 0.010], 6)
	k.pop()


static func bell(k: MeshKit, p: Vector3, r: float, c := GOLD, rot := Vector3.ZERO) -> void:
	k.push(p, rot, Vector3.ONE * r)
	k.paint(c, 0.85, 0.05).lathe([Vector2(1.0, -0.72), Vector2(1.04, -0.62), Vector2(0.80, -0.36), Vector2(0.66, 0.12), Vector2(0.56, 0.52), Vector2(0.30, 0.78), Vector2(0, 0.84)], 20)
	k.paint(c.darkened(0.3), 0.4).push(Vector3(0, -0.70, 0)).cyl(0.92, 0.02, 0.0, 18).pop()
	ell(k, Vector3(0, -0.80, 0), Vector3(0.24, 0.24, 0.24), c.darkened(0.12), Vector3.ZERO, 11, 0.8)
	k.paint(c, 0.8).push(Vector3(0, 0.95, 0), Vector3(90, 0, 0)).torus(0.20, 0.07, 14, 6).pop()
	k.pop()


## Nussknacker, 3.0·s hoch. jaw: Mund offen
static func cracker(k: MeshKit, p: Vector3, s: float, c := RED, yaw := 0.0, jaw := 0.0, c2 := Color("4a86d8")) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	for g: float in [-1.0, 1.0]:
		k.paint(INK, 0.5).push(Vector3(g * 0.24, 0.0, 0)).cyl(0.19, 0.42, 0.03, 13).pop()
		ell(k, Vector3(g * 0.24, 0.08, 0.13), Vector3(0.18, 0.09, 0.22), INK, Vector3.ZERO, 11, 0.6)
		k.paint(ICING, 0.2).push(Vector3(g * 0.24, 0.42, 0)).cyl(0.17, 0.46, 0.02, 13).pop()
		k.paint(c, 0.4).push(Vector3(g * 0.62, 1.52, 0), Vector3(0, 0, g * 9)).push(Vector3(0, -0.78, 0)).cyl(0.13, 0.80, 0.04, 11).pop().pop()
		ell(k, Vector3(g * 0.72, 0.70, 0), Vector3(0.12, 0.12, 0.12), SKIN, Vector3.ZERO, 10)
		ell(k, Vector3(g * 0.60, 1.52, 0), Vector3(0.22, 0.11, 0.22), GOLD, Vector3.ZERO, 13, 0.8)
		for i in 7:
			var a := TAU * i / 7.0
			k.paint(GOLD, 0.7).rod(Vector3(g * 0.60 + cos(a) * 0.17, 1.50, sin(a) * 0.17), Vector3(g * 0.62 + cos(a) * 0.20, 1.36, sin(a) * 0.20), 0.022, 4)
	k.paint(c, 0.45).push(Vector3(0, 0.84, 0)).lathe([Vector2(0.50, 0), Vector2(0.48, 0.06), Vector2(0.38, 0.30), Vector2(0.44, 0.62), Vector2(0.36, 0.76), Vector2(0, 0.80)], 20).pop()
	k.paint(INK, 0.5).push(Vector3(0, 1.10, 0)).torus(0.395, 0.055, 22, 6).pop()
	k.paint(GOLD, 0.8).push(Vector3(0, 1.10, 0.42)).rbox(Vector3(0.18, 0.14, 0.05), 0.02, 1).pop()
	for i in 3:
		for g: float in [-1.0, 1.0]:
			ell(k, Vector3(g * 0.13, 1.52 - i * 0.13, 0.385 - 0.02 * i), Vector3(0.036, 0.036, 0.03), GOLD, Vector3.ZERO, 7, 0.8)
	cracker_head(k, Vector3(0, 1.98, 0), jaw, c2)
	k.pop()


static func cracker_hat(k: MeshKit, p: Vector3, c := Color("4a86d8")) -> void:      ## hoher Hut, sitzt ab 0.36 über der Kopfmitte
	k.push(p)
	k.paint(c, 0.45).push(Vector3(0, 0.36, 0)).cyl(0.40, 0.58, 0.06, 20).pop()
	k.paint(GOLD, 0.8).push(Vector3(0, 0.41, 0)).torus(0.40, 0.045, 22, 6).pop().push(Vector3(0, 0.90, 0)).torus(0.40, 0.035, 22, 6).pop()
	star(k, Vector3(0, 0.66, 0.405), 0.13, Vector3.ZERO, GOLD, 0.2)
	ell(k, Vector3(0, 0.99, 0), Vector3(0.09, 0.14, 0.09), RED, Vector3.ZERO, 10)
	k.pop()


static func cracker_head(k: MeshKit, p: Vector3, jaw := 0.0, c := Color("4a86d8"), hat := true) -> void:
	k.push(p)
	k.paint(SKIN, 0.35).push(Vector3(0, -0.34, 0)).cyl(0.36, 0.72, 0.09, 20).pop()
	_eyes(k, Vector3(0.13, 0.13, 0.350), 0.058)
	for g: float in [-1.0, 1.0]:
		ell(k, Vector3(g * 0.215, 0.0, 0.295), Vector3(0.055, 0.037, 0.02), PINK, Vector3(0, g * 36, 0), 8)
		k.paint(INK, 0.3).tube([Vector3(g * 0.20, 0.232, 0.310), Vector3(g * 0.13, 0.278, 0.345), Vector3(g * 0.065, 0.275, 0.360)], 0.018, 5)
		k.paint(ICING, 0.1)                        # Schnurrbart
		K.hose(k, [Vector3(0, -0.055, 0.375), Vector3(g * 0.13, -0.085, 0.365), Vector3(g * 0.24, -0.03, 0.315)], [0.045, 0.045, 0.012], 7)
	ell(k, Vector3(0, 0.035, 0.375), Vector3(0.055, 0.060, 0.055), SKIN.darkened(0.08), Vector3.ZERO, 10)
	k.paint(Color("a83a3a"), 0.2).push(Vector3(0, -0.175 - jaw * 0.05, 0.338)).rbox(Vector3(0.24, 0.10 + jaw * 0.12, 0.05), 0.02, 1).pop()
	k.paint(Color.WHITE, 0.5).push(Vector3(0, -0.140, 0.356)).rbox(Vector3(0.21, 0.05, 0.05), 0.01, 1).pop()
	k.paint(ICING, 0.08)                          # Bart
	for i in 7:
		var a := deg_to_rad(-62.0 + i * 20.7)
		K.hose(k, [Vector3(sin(a) * 0.34, -0.20 - jaw * 0.12, cos(a) * 0.33), Vector3(sin(a) * 0.36, -0.36 - jaw * 0.12, cos(a) * 0.37), Vector3(sin(a) * 0.24, -0.56 - jaw * 0.12, cos(a) * 0.36)], [0.075, 0.080, 0.022], 7)
	if hat:
		cracker_hat(k, Vector3.ZERO, c)
	k.pop()


## Weihnachtsmann, etwa 2.1·s hoch ohne Mütze. arms 0: hält den Bauch, 1: winkt, 2: beide hoch. sleep: Augen zu
static func santa(k: MeshKit, p: Vector3, s: float, arms := 1, yaw := 0.0, sleep := false, legs := true) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	if legs:
		for g: float in [-1.0, 1.0]:
			k.paint(RED, 0.2).push(Vector3(g * 0.24, 0.16, 0)).cyl(0.20, 0.34, 0.03, 13).pop()
			ell(k, Vector3(g * 0.24, 0.13, 0.08), Vector3(0.20, 0.15, 0.29), INK, Vector3.ZERO, 13, 0.6)
			k.paint(ICING, 0.08).push(Vector3(g * 0.24, 0.27, 0.02)).torus(0.185, 0.055, 16, 6).pop()
	ell(k, Vector3(0, 0.84, 0), Vector3(0.60, 0.52, 0.54), RED, Vector3.ZERO, 26, 0.15)
	k.paint(ICING, 0.08).push(Vector3(0, 0.46, 0)).torus(0.50, 0.075, 26, 7).pop()
	K.hose(k, [Vector3(0, 1.26, 0.40), Vector3(0, 0.90, 0.545), Vector3(0, 0.50, 0.50)], 0.062, 8)
	k.paint(INK, 0.5).push(Vector3(0, 0.76, 0)).torus(0.585, 0.055, 28, 6).pop()
	k.paint(GOLD, 0.8).push(Vector3(0, 0.76, 0.575)).rbox(Vector3(0.24, 0.19, 0.08), 0.03, 1).pop()
	for g: float in [-1.0, 1.0]:
		var up := arms == 2 or arms == 1 and g > 0.0
		var e := Vector3(g * 0.92, 1.52, 0.12) if up else Vector3(g * 0.46, 0.84, 0.50)
		k.paint(RED, 0.2)
		K.hose(k, [Vector3(g * 0.34, 1.16, 0.0), Vector3(g * 0.70, 1.08, 0.14), e], [0.18, 0.17, 0.15], 12)
		var d := (e - Vector3(g * 0.70, 1.08, 0.14)).normalized()
		ell(k, e + d * 0.02, Vector3(0.165, 0.165, 0.165), ICING, Vector3.ZERO, 11, 0.08)
		ell(k, e + d * 0.16, Vector3(0.125, 0.125, 0.125), GREEN, Vector3.ZERO, 11)
	k.push(Vector3(0, 1.62, 0.03))
	k.paint(SKIN, 0.3).sph(Vector3(0.40, 0.36, 0.36), 24, 14)
	for i in 13:                                  # lockiger Bart
		var a := deg_to_rad(-84.0 + i * 14.0)
		var low := cos(a)
		ell(k, Vector3(sin(a) * 0.37, -0.10 - 0.15 * low, 0.14 + 0.20 * low), Vector3(0.125, 0.15, 0.12), ICING, Vector3.ZERO, 9, 0.08)
		if i > 1 and i < 11:
			ell(k, Vector3(sin(a) * 0.27, -0.26 - 0.17 * low, 0.18 + 0.18 * low), Vector3(0.12, 0.14, 0.12), ICING, Vector3.ZERO, 9, 0.08)
	for g: float in [-1.0, 1.0]:
		ell(k, Vector3(g * 0.115, -0.045, 0.375), Vector3(0.14, 0.066, 0.07), ICING, Vector3(0, 0, -g * 16), 10, 0.08)
		ell(k, Vector3(g * 0.20, 0.02, 0.315), Vector3(0.062, 0.045, 0.02), PINK, Vector3(0, g * 32, 0), 8)
		ell(k, Vector3(g * 0.13, 0.205, 0.315), Vector3(0.085, 0.030, 0.035), ICING, Vector3(0, 0, -g * 4), 8, 0.08)
		if sleep:
			k.paint(INK, 0.3).tube([Vector3(g * 0.18, 0.10, 0.325), Vector3(g * 0.12, 0.07, 0.345), Vector3(g * 0.06, 0.10, 0.355)], 0.014, 5)
	if not sleep:
		_eyes(k, Vector3(0.115, 0.105, 0.335), 0.045)
	ell(k, Vector3(0, -0.122, 0.425), Vector3(0.090, 0.036, 0.035), Color("c8404a"), Vector3.ZERO, 11)      # lachender Mund im Bart
	ell(k, Vector3(0, -0.136, 0.448), Vector3(0.050, 0.016, 0.016), PINK, Vector3.ZERO, 8)
	ell(k, Vector3(0, 0.035, 0.405), Vector3(0.075, 0.068, 0.065), Color("f7b09a"), Vector3.ZERO, 11)
	cap(k, Vector3(0, 0.235, -0.03), 0.35, RED, Vector3(-9, 0, -4))
	k.pop()
	k.pop()


static func gumdrop(k: MeshKit, p: Vector3, r: float, c: Color, seg := 13) -> void:
	k.paint(c, 0.7, 0.06).push(p).lathe([Vector2(r, 0), Vector2(r * 1.02, r * 0.18), Vector2(r * 0.86, r * 0.80), Vector2(r * 0.52, r * 1.22), Vector2(0, r * 1.34)], seg).pop()


## Pfefferminzscheibe, Achse y
static func pepper(k: MeshKit, p: Vector3, r: float, c := RED, rot := Vector3.ZERO, h := 0.0) -> void:
	h = h if h > 0.0 else r * 0.26
	k.push(p, rot)
	k.paint(ICING, 0.7).cyl(r, h, h * 0.35, 20)
	for i in 6:                                   # Wirbel
		var a := TAU * i / 6.0
		k.paint(c, 0.7).tube([Vector3(cos(a) * r * 0.12, h * 0.86, sin(a) * r * 0.12), Vector3(cos(a + 0.30) * r * 0.45, h * 0.90, sin(a + 0.30) * r * 0.45), Vector3(cos(a + 0.75) * r * 0.78, h * 0.82, sin(a + 0.75) * r * 0.78), Vector3(cos(a + 1.0) * r * 1.0, h * 0.45, sin(a + 1.0) * r * 1.0)], [r * 0.05, r * 0.12, r * 0.15, r * 0.13], 6)
	k.pop()


## Becher mit Kakao, Sahne und Marshmallows; Henkel nach +x
static func mug(k: MeshKit, p: Vector3, r: float, c := RED, h := 0.0, top := true) -> void:
	h = h if h > 0.0 else r * 1.7
	k.push(p)
	k.paint(c, 0.6).lathe([Vector2(0, 0), Vector2(r * 0.86, 0), Vector2(r * 0.95, h * 0.06), Vector2(r, h * 0.5), Vector2(r, h * 0.94), Vector2(r * 1.03, h), Vector2(r * 0.93, h), Vector2(r * 0.90, h * 0.86), Vector2(0, h * 0.86)], 26)
	K.hose(k, [Vector3(r * 0.95, h * 0.76, 0), Vector3(r * 1.42, h * 0.74, 0), Vector3(r * 1.44, h * 0.32, 0), Vector3(r * 0.94, h * 0.24, 0)], r * 0.12, 9)
	k.paint(ICING, 0.5).push(Vector3(0, h * 0.5, r * 0.995)).prism(MeshKit.star(6, r * 0.34, r * 0.13), r * 0.05).pop()
	k.paint(COCOA, 0.8).push(Vector3(0, h * 0.86, 0)).cyl(r * 0.91, h * 0.02, 0.0, 24).pop()
	if top:
		for i in 5:
			var a := i * 2.4
			marsh(k, Vector3(cos(a) * r * 0.45, h * 0.90, sin(a) * r * 0.45), r * 0.24, [ICING, PINK, ICING, MINT, ICING][i], Vector3(sin(a) * 30, a * 40, cos(a) * 30))
	k.pop()


static func marsh(k: MeshKit, p: Vector3, r: float, c := ICING, rot := Vector3.ZERO) -> void:
	k.paint(c, 0.12).push(p, rot).push(Vector3(0, -r * 0.6, 0)).cyl(r, r * 1.3, r * 0.34, 13).pop().pop()


static func wreath(k: MeshKit, p: Vector3, r: float, rot := Vector3.ZERO, bow := true) -> void:
	k.push(p, rot, Vector3.ONE * r)
	var n := 18 if K.fine > 0.7 else 12
	for i in n:
		var a := TAU * i / n
		ell(k, Vector3(cos(a) * 0.78, sin(a) * 0.78, 0.02 * (i % 2)), Vector3(0.20, 0.27, 0.19), [PINE, PINE2, GREEN][i % 3], Vector3(0, 0, rad_to_deg(a) + 24.0), 8, 0.15)
		if i % 3 == 0:
			ell(k, Vector3(cos(a) * 0.78, sin(a) * 0.78, 0.20), Vector3(0.085, 0.085, 0.085), [RED, GOLD][i / 3 % 2], Vector3.ZERO, 8, 0.8)
	if bow:
		for g: float in [-1.0, 1.0]:
			ell(k, Vector3(g * 0.22, -0.74, 0.24), Vector3(0.21, 0.14, 0.08), RED, Vector3(0, 0, g * 20), 11, 0.4)
			ell(k, Vector3(g * 0.13, -1.02, 0.22), Vector3(0.08, 0.22, 0.05), RED, Vector3(0, 0, g * 18), 9, 0.4)
		ell(k, Vector3(0, -0.74, 0.29), Vector3(0.09, 0.09, 0.08), RED.lightened(0.12), Vector3.ZERO, 9, 0.5)
	k.pop()


static func sock(k: MeshKit, p: Vector3, s: float, c := RED, rot := Vector3.ZERO) -> void:
	k.push(p, rot, Vector3.ONE * s)
	k.paint(c, 0.1)
	K.hose(k, [Vector3(0, 0, 0), Vector3(0, -0.42, 0), Vector3(0.05, -0.68, 0), Vector3(0.34, -0.78, 0)], [0.20, 0.19, 0.20, 0.17], 12)
	k.paint(ICING, 0.08).push(Vector3(0, -0.02, 0)).cyl(0.235, 0.17, 0.06, 14).pop()
	ell(k, Vector3(0.42, -0.79, 0), Vector3(0.12, 0.15, 0.155), ICING, Vector3.ZERO, 10, 0.1)
	k.pop()


## Schneekugel mit Tännchen und Häuschen, Radius r, steht bei p
static func globe(k: MeshKit, p: Vector3, r: float, c := RED) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * r)
	k.paint(c, 0.5).lathe([Vector2(0.92, 0), Vector2(0.96, 0.08), Vector2(0.80, 0.34), Vector2(0.76, 0.40), Vector2(0, 0.40)], 26)
	k.paint(GOLD, 0.8).push(Vector3(0, 0.12, 0)).torus(0.93, 0.05, 28, 6).pop().push(Vector3(0, 0.38, 0)).torus(0.76, 0.045, 26, 6).pop()
	ell(k, Vector3(0, 0.46, 0), Vector3(0.74, 0.18, 0.74), ICING, Vector3.ZERO, 18, 0.2)
	k.push(Vector3(-0.22, 0.58, 0.05), Vector3.ZERO, Vector3.ONE * 0.92)
	tree(k, Vector3.ZERO, 0.92, 2)
	k.pop()
	hut(k, Vector3(0.32, 0.56, 0.12), 0.34, RED, -14.0)
	for i in 16:                                  # Flocken
		var a := i * 2.4
		var y := 0.72 + 0.075 * i
		var q := sqrt(maxf(0.0, 0.90 - (y - 1.18) * (y - 1.18))) * 0.86
		k.paint(Color.WHITE, 0.2, 0.5).push(Vector3(cos(a) * q, y, sin(a) * q)).ball(0.030, 5).pop()
	var rim := []                                 # Glanzbogen deutet das Glas an
	for i in 9:
		var a := deg_to_rad(112.0 + i * 8.0)
		rim.push_back(Vector3(cos(a) * 0.97, 1.18 + sin(a) * 0.97, 0.22))
	k.paint(Color.WHITE, 0.9, 0.5).tube(rim, [0.01, 0.03, 0.04, 0.045, 0.05, 0.045, 0.04, 0.03, 0.01], 6)
	k.pop()


## Lebkuchenhäuschen, Breite 1·s, Mitte unten p, Tür nach +z
static func hut(k: MeshKit, p: Vector3, s: float, roof := RED, yaw := 0.0, c := GINGER) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	k.paint(c, 0.12).push(Vector3(0, 0.34, 0)).rbox(Vector3(1.0, 0.70, 0.90), 0.04, 1).pop()
	for z: float in [-0.44, 0.44]:
		k.push(Vector3(0, 0.68, z)).prism(PackedVector2Array([Vector2(-0.50, 0), Vector2(0.50, 0), Vector2(0, 0.52)]), 0.06).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(roof, 0.3).push(Vector3(g * 0.30, 0.93, 0), Vector3(0, 0, -g * 46)).rbox(Vector3(0.80, 0.085, 1.14), 0.035, 1).pop()
		k.paint(ICING, 0.35)
		k.tube([Vector3(g * 0.58, 0.655, 0.58), Vector3(g * 0.30, 0.945, 0.59), Vector3(0, 1.235, 0.60)], 0.045, 7)
		for i in 5:                                 # Eiszapfen aus Zuckerguss
			ell(k, Vector3(g * 0.585, 0.64, -0.46 + i * 0.23), Vector3(0.045, 0.06 + 0.03 * (i % 2), 0.075), ICING, Vector3.ZERO, 7, 0.35)
	k.paint(ICING, 0.35).tube([Vector3(0, 1.24, -0.60), Vector3(0, 1.255, 0), Vector3(0, 1.24, 0.60)], 0.055, 7)
	k.paint(RED.lerp(COCOA, 0.4), 0.3).push(Vector3(0, 0, 0.455)).prism(DressSnow._arch(0.30, 0.46), 0.05).pop()
	k.paint(ICING, 0.35).push(Vector3(0, 0, 0.47)).tube([Vector3(-0.18, 0, 0), Vector3(-0.175, 0.32, 0), Vector3(0, 0.49, 0), Vector3(0.175, 0.32, 0), Vector3(0.18, 0, 0)], 0.026, 6).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(GLOW, 0.4, 1.0).push(Vector3(g * 0.335, 0.36, 0.445)).rbox(Vector3(0.18, 0.20, 0.05), 0.03, 1).pop()
	for i in 3:
		ell(k, Vector3(0, 0.78 + 0.13 * i, 0.485), Vector3(0.045, 0.045, 0.03), COATS[i + 1], Vector3.ZERO, 7, 0.7)
	k.pop()


## Holzbauklotz mit Buchstabenfarbe
static func block(k: MeshKit, p: Vector3, s: float, c: Color, rot := Vector3.ZERO) -> void:
	k.push(p, rot)
	k.paint(Color("f3d6a6"), 0.2).push(Vector3(0, s * 0.5, 0)).rbox(Vector3.ONE * s, s * 0.07, 1).pop()
	for e: Array in [[Vector3(0, 0.5, 0.5), Vector3.ZERO], [Vector3(0.5, 0.5, 0), Vector3(0, 90, 0)], [Vector3(-0.5, 0.5, 0), Vector3(0, -90, 0)], [Vector3(0, 1.0, 0), Vector3(-90, 0, 0)]]:
		k.paint(c, 0.4).push((e[0] as Vector3) * s, e[1]).rbox(Vector3(0.70, 0.70, 0.05) * s, s * 0.02, 1).pop()
		k.paint(ICING, 0.4).push((e[0] as Vector3) * s, e[1]).push(Vector3(0, 0, 0.03 * s)).prism(MeshKit.star(5, 0.25 * s, 0.11 * s), 0.02 * s).pop().pop()
	k.pop()


## Rentierschlitten, 2.2·s lang, Sitz bei 0.55·s
static func sled(k: MeshKit, p: Vector3, s: float, c := RED, yaw := 0.0) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	for g: float in [-1.0, 1.0]:
		k.paint(GOLD, 0.8)
		K.hose(k, [Vector3(g * 0.46, 0.10, -1.0), Vector3(g * 0.46, 0.05, -0.5), Vector3(g * 0.46, 0.05, 0.6), Vector3(g * 0.46, 0.16, 1.05), Vector3(g * 0.46, 0.46, 1.20), Vector3(g * 0.46, 0.56, 1.02)], 0.045, 7)
		for z: float in [-0.55, 0.45]:
			k.rod(Vector3(g * 0.46, 0.05, z), Vector3(g * 0.42, 0.36, z), 0.035, 6)
		k.paint(c, 0.5)
		k.push(Vector3(g * 0.50, 0, 0), Vector3(0, 90, 0)).prism(PackedVector2Array([Vector2(-0.95, 0.32), Vector2(0.88, 0.32), Vector2(1.02, 0.62), Vector2(0.80, 1.22), Vector2(0.52, 1.12), Vector2(0.30, 0.78), Vector2(-0.55, 0.74), Vector2(-0.92, 0.98), Vector2(-1.10, 0.86)]), 0.09).pop()
		k.paint(GOLD, 0.8).tube([Vector3(g * 0.55, 0.88, 1.08), Vector3(g * 0.55, 1.0, 0.92), Vector3(g * 0.55, 0.77, 0.55), Vector3(g * 0.55, 0.80, -0.30), Vector3(g * 0.55, 1.14, -0.52), Vector3(g * 0.55, 1.24, -0.80)], 0.035, 6)
	k.paint(c, 0.5).push(Vector3(0, 0.36, 0)).rbox(Vector3(0.96, 0.10, 1.85), 0.04, 1).pop()
	k.push(Vector3(0, 0.74, -0.84), Vector3(-10, 0, 0)).rbox(Vector3(0.96, 0.80, 0.12), 0.05, 2).pop()
	k.push(Vector3(0, 0.56, 0.92), Vector3(24, 0, 0)).rbox(Vector3(0.96, 0.42, 0.10), 0.05, 2).pop()
	k.pop()


static func _shelf() -> Dictionary:
	var o := {}
	var n := func(id: String) -> MeshKit:
		var k := MeshKit.new()
		o[id] = k
		return k
	tree(n.call("tanne"), Vector3.ZERO, 3.0, 2)
	cane(n.call("stange"), Vector3.ZERO, 2.0)
	gift(n.call("geschenk"), Vector3.ZERO, Vector3(1.2, 1.0, 1.0), RED, GOLD, 20.0, true, true)
	ginger(n.call("lebkuchen"), Vector3.ZERO, 1.0)
	elf(n.call("wichtel"), Vector3.ZERO, 1.0)
	deer(n.call("rentier"), Vector3.ZERO, 1.0, 40.0)
	cracker(n.call("nussknacker"), Vector3.ZERO, 1.0)
	santa(n.call("santa"), Vector3.ZERO, 1.0)
	bell(n.call("glocke"), Vector3.ZERO, 1.0)
	mug(n.call("kakao"), Vector3.ZERO, 1.0)
	wreath(n.call("kranz"), Vector3.ZERO, 1.0)
	globe(n.call("kugel"), Vector3.ZERO, 1.0)
	hut(n.call("haus"), Vector3.ZERO, 1.0)
	sled(n.call("schlitten"), Vector3.ZERO, 1.0, RED, 40.0)
	var c: MeshKit = n.call("kram")
	gumdrop(c, Vector3(-0.8, 0, 0), 0.4, GREEN)
	pepper(c, Vector3(0.2, 0, 0), 0.5)
	sock(c, Vector3(-0.6, 1.6, 0), 1.0)
	block(c, Vector3(0.9, 0, 0.5), 0.6, BLUE)
	return o
