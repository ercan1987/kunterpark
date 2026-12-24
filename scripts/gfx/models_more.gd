class_name ModelsMore
extends RefCounted
## Zweiter Modellsatz: Fahrgeschäfte 6-10, neue Buden, Spielbuden, Deko und Dinge zum Tragen.

const M := preload("res://scripts/gfx/models.gd")


static func add(o: Dictionary) -> void:
	_jelly(o)
	_cups(o)
	_bumper(o)
	_slide(o)
	_ghost(o)
	_shops(o)
	_games(o)
	_deco(o)
	_held(o)


# --- Quallenflieger ------------------------------------------------------------

const JELLY_Y := 6.3
const JELLY_R := 2.3

static func _jelly(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, M.BLUE, M.PINK)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("8fe3f0"), 0.5).cyl(3.95, 0.18, 0.08, 40)
	k.paint(Color("fff0b8"), 0.3).push(Vector3(0, 0.16, 0)).cyl(3.6, 0.08, 0.04, 40).pop()
	for i in 7:
		var a := i * 2.4
		k.paint([M.CORAL, M.LILAC, M.MINT][i % 3], 0.4).push(Vector3(cos(a) * 3.1, 0.2, sin(a) * 3.1), Vector3(0, i * 50, 0))
		k.prism(MeshKit.star(5, 0.01, 0.005), 0.01)
		k.push(Vector3(0, 0.05, 0), Vector3(90, 0, 0)).prism(MeshKit.star(5, 0.38, 0.17), 0.12).pop()
		k.pop()
	k.push(Vector3(0, 0.2, 0)).lathe([Vector2(1.1, 0), Vector2(0.8, 0.5), Vector2(0.5, 1.0), Vector2(0.42, 5.4)], 20, [M.SKY, M.WHITE]).pop()
	for i in 5:
		k.paint(M.BULB, 0.6, 1.0).push(Vector3(0, 1.4 + i * 0.85, 0)).torus(0.46, 0.06, 20, 6).pop()
	k.pop()
	o["jelly_base"] = k

	k = MeshKit.new()
	var c := Color("ff9bd0")
	k.paint(c, 0.75, 0.25).lathe([Vector2(2.75, -0.25), Vector2(2.9, 0.0), Vector2(2.7, 0.75), Vector2(2.0, 1.5), Vector2(1.1, 1.9), Vector2(0, 2.0)], 36)
	k.paint(c.darkened(0.12), 0.4).lathe([Vector2(0, -0.1), Vector2(2.75, -0.25)], 36)
	for i in 16:
		var a := TAU * i / 16
		k.paint(Color("ffc4e4") if i % 2 else M.LILAC, 0.6).push(Vector3(cos(a) * 2.78, -0.2, sin(a) * 2.78)).sph(Vector3(0.5, 0.36, 0.5), 10, 7).pop()
	for i in 10:
		var a := i * 2.4
		var r := 0.7 + (i % 3) * 0.62
		k.paint(M.BULB, 0.6, 0.8).push(Vector3(cos(a) * r, 2.0 - r * r * 0.2, sin(a) * r)).sph(Vector3(0.17, 0.09, 0.17), 8, 5).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.75, 0.75, 2.45), 0.4, Vector3(s * 0.2, -0.1, 1))
		k.paint(M.PINK, 0.4).push(Vector3(s * 1.25, 0.32, 2.45)).sph(Vector3(0.2, 0.14, 0.1), 10, 6).pop()
	M.smile(k, Vector3(0, 0.2, 2.8), 0.5, 0.06, 0.12)
	for i in 5:
		var a := TAU * i / 5 + 0.3
		k.paint(Color("ffc4e4"), 0.6).tube([Vector3(cos(a) * 0.6, -0.2, sin(a) * 0.6), Vector3(cos(a) * 0.95, -0.9, sin(a) * 0.95), Vector3(cos(a) * 0.6, -1.6, sin(a) * 0.6), Vector3(cos(a) * 0.9, -2.2, sin(a) * 0.9)], [0.16, 0.13, 0.1, 0.05], 7)
	o["jelly_top"] = k

	k = MeshKit.new()
	k.paint(M.GOLD, 0.7)
	for s: float in [-0.24, 0.24]:
		k.rod(Vector3(s * 0.4, 0, 0), Vector3(s, -3.2, 0), 0.022, 5)
	k.paint(M.SUN, 0.5).push(Vector3(0, -3.35, 0.04)).rbox(Vector3(0.56, 0.12, 0.5), 0.05, 1).pop()
	k.paint(M.CORAL, 0.5).push(Vector3(0, -3.08, -0.2)).rbox(Vector3(0.56, 0.5, 0.09), 0.04, 1).pop()
	o["jelly_seat"] = k


# --- Drehtassen ------------------------------------------------------------------

static func _cups(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, M.MINT, M.CORAL)
	k.push(Vector3(0, 0, -1.0))
	k.paint(M.WHITE, 0.5).cyl(3.98, 0.2, 0.08, 44)
	k.paint(M.BLUE, 0.4).push(Vector3(0, 0.03, 0)).torus(3.95, 0.09, 44, 6).pop()
	k.pop()
	o["cups_base"] = k
	k = MeshKit.new()
	k.push(Vector3(0, 0.2, 0)).lathe([Vector2(0, 0.12), Vector2(3.6, 0.12), Vector2(3.7, 0)], 36, [Color("ffd9ea"), M.CREAM]).pop()
	# Teekanne in der Mitte
	k.push(Vector3(0, 0.3, 0))
	k.paint(Color("8fd8ff"), 0.75).lathe([Vector2(0.5, 0), Vector2(0.85, 0.35), Vector2(0.95, 0.75), Vector2(0.75, 1.2), Vector2(0.45, 1.4)], 24)
	k.paint(M.WHITE, 0.7).push(Vector3(0, 1.38, 0)).sph(Vector3(0.5, 0.22, 0.5)).pop()
	k.paint(M.RED, 0.7).push(Vector3(0, 1.68, 0)).ball(0.15).pop()
	k.paint(Color("8fd8ff"), 0.75).tube([Vector3(0.85, 0.5, 0), Vector3(1.25, 0.7, 0), Vector3(1.35, 1.15, 0), Vector3(1.55, 1.35, 0)], [0.2, 0.15, 0.12, 0.12], 9)
	k.tube([Vector3(-0.8, 1.05, 0), Vector3(-1.3, 1.1, 0), Vector3(-1.35, 0.6, 0), Vector3(-0.9, 0.4, 0)], 0.09, 8)
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.28, 0.9, 0.84), 0.16)
	M.smile(k, Vector3(0, 0.55, 0.92), 0.2, 0.03, 0.04)
	k.pop()
	o["cups_plate"] = k
	var cols := [M.PINK, M.SKY, M.SUN]
	for i in 3:
		k = MeshKit.new()
		var c: Color = cols[i]
		k.paint(M.WHITE, 0.6).lathe([Vector2(0, 0), Vector2(0.7, 0), Vector2(1.12, 0.12), Vector2(1.1, 0.17), Vector2(0.6, 0.09)], 26)
		k.lathe([Vector2(0.45, 0.06), Vector2(0.78, 0.3), Vector2(0.92, 0.75), Vector2(0.93, 0.8), Vector2(0.84, 0.8), Vector2(0.72, 0.36), Vector2(0, 0.3)], 26, [c, M.WHITE])
		k.paint(c, 0.6).tube([Vector3(-0.88, 0.68, 0), Vector3(-1.2, 0.68, 0), Vector3(-1.2, 0.35, 0), Vector3(-0.8, 0.32, 0)], 0.06, 7)
		k.paint(M.GOLD, 0.7).push(Vector3(0, 0.3, 0)).cyl(0.05, 0.42, 0.01, 8).pop()
		k.push(Vector3(0, 0.74, 0)).torus(0.2, 0.035, 16, 6).pop()
		o["cups_cup%d" % i] = k


# --- Krabbenscooter ----------------------------------------------------------------

static func _bumper(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, M.RED, M.SKY)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("5f6fae"), 0.7).push(Vector3(0, 0.08, 0)).rbox(Vector3(9.8, 0.16, 7.8), 0.06).pop()
	for i in 12:
		k.paint(Color("7485c8"), 0.7).push(Vector3(-4.0 + (i % 4) * 2.65, 0.165, -2.6 + (i / 4) * 2.6), Vector3(90, 0, i * 30)).prism(MeshKit.star(5, 0.55, 0.25), 0.02).pop()
	for z: float in [-3.8, 3.8]:
		for i in 7:
			k.paint(M.SUN if i % 2 else M.CORAL, 0.5).push(Vector3(-4.2 + i * 1.4, 0.34, z)).rbox(Vector3(1.38, 0.4, 0.26), 0.12).pop()
	for x: float in [-4.8, 4.8]:
		for i in 5:
			k.paint(M.SUN if i % 2 else M.CORAL, 0.5).push(Vector3(x, 0.34, -3.0 + i * 1.5)).rbox(Vector3(0.26, 0.4, 1.48), 0.12).pop()
	var tops: Array[Vector3] = []
	for c: Vector2 in [Vector2(-4.8, -3.8), Vector2(4.8, -3.8), Vector2(4.8, 3.8), Vector2(-4.8, 3.8)]:
		k.paint(M.WHITE, 0.5).push(Vector3(c.x, 0.1, c.y)).cyl(0.13, 3.5, 0.03, 10).pop()
		k.paint(M.GOLD, 0.7, 0.4).push(Vector3(c.x, 3.75, c.y)).ball(0.24).pop()
		tops.push_back(Vector3(c.x, 3.5, c.y))
	for i in 4:
		var a := tops[i]
		var b := tops[(i + 1) % 4]
		var pts := []
		for j in 9:
			var t := j / 8.0
			pts.push_back(a.lerp(b, t) + Vector3.DOWN * sin(t * PI) * 0.55)
			if j > 0 and j < 8:
				k.paint([M.BULB, Color("ffb3d4"), Color("b5ecff")][j % 3], 0.6, 1.1).push(pts[j] + Vector3.DOWN * 0.1).ball(0.11, 8).pop()
		k.paint(M.DARK).tube(pts, 0.025, 5, false)
	k.pop()
	o["bumper_base"] = k
	for ci in 4:
		k = MeshKit.new()
		var c: Color = [M.RED, M.ORANGE, M.MINT, M.LILAC][ci]
		k.paint(M.DARK, 0.4).push(Vector3(0, 0.12, 0)).rbox(Vector3(1.2, 0.16, 1.35), 0.08).pop()
		k.paint(c, 0.7).push(Vector3(0, 0.34, 0)).sph(Vector3(0.72, 0.32, 0.78), 20, 12).pop()
		k.paint(c.darkened(0.25), 0.3).push(Vector3(0, 0.5, -0.12)).sph(Vector3(0.42, 0.18, 0.42), 14, 8).pop()
		k.paint(c, 0.7).push(Vector3(0, 0.66, -0.5)).rbox(Vector3(0.8, 0.5, 0.18), 0.09).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(c, 0.7).rod(Vector3(s * 0.22, 0.55, 0.55), Vector3(s * 0.24, 0.82, 0.62), 0.045)
			M.eye(k, Vector3(s * 0.24, 0.88, 0.63), 0.12)
			k.paint(c, 0.7).tube([Vector3(s * 0.6, 0.35, 0.45), Vector3(s * 0.9, 0.38, 0.6), Vector3(s * 0.8, 0.42, 0.9)], [0.09, 0.09, 0.1], 8)
			k.push(Vector3(s * 0.72, 0.46, 1.0), Vector3(0, s * 20, 0)).sph(Vector3(0.14, 0.11, 0.2), 10, 7).pop()
		M.smile(k, Vector3(0, 0.33, 0.8), 0.18, 0.025, 0.05)
		o["bumper_car%d" % ci] = k


# --- Riesenrutsche -----------------------------------------------------------------

const SLIDE_H := 7.4

## Punkt der Rutsche, t = 0 oben, 1 unten vorne.
static func slide_point(t: float) -> Vector3:
	var a := t * TAU * 2.25 + PI * 0.5 - TAU * 0.25
	var r := lerpf(1.35, 2.15, t)
	return Vector3(cos(-a) * r, lerpf(SLIDE_H, 0.42, t), sin(a) * r)


static func _slide(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 3, 4, M.SUN, M.LILAC)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("b7ec8a"), 0.3).push(Vector3(0, 0.06, 0)).rbox(Vector3(5.8, 0.12, 5.8), 0.06).pop()
	k.push(Vector3(0, 0.1, 0)).lathe([Vector2(1.45, 0), Vector2(0.95, SLIDE_H), Vector2(1.25, SLIDE_H + 0.15), Vector2(1.25, SLIDE_H + 0.3)], 24, [M.CORAL, M.CREAM]).pop()
	for i in 6:
		var a := TAU * i / 6
		k.paint(M.WHITE, 0.5).push(Vector3(cos(a) * 1.1, SLIDE_H + 0.4, sin(a) * 1.1)).cyl(0.07, 1.1, 0.01, 8).pop()
	k.push(Vector3(0, SLIDE_H + 1.45, 0)).lathe([Vector2(1.55, 0), Vector2(0.9, 0.8), Vector2(0.3, 1.7), Vector2(0, 2.1)], 24, [M.LILAC, M.SUN]).pop()
	k.paint(M.GOLD, 0.8, 0.5).push(Vector3(0, SLIDE_H + 3.8, 0)).prism(MeshKit.star(5, 0.36, 0.18), 0.15).pop()
	M._bulbs(k, 1.56, SLIDE_H + 1.45, 14, 0.09)
	# Rutschbahn
	var n := 84
	for side in 3:
		var first := k.v.size()
		k.paint([M.SKY, M.SUN, M.SUN][side], 0.8)
		for i in n + 1:
			var p := slide_point(float(i) / n)
			var out := Vector3(p.x, 0, p.z).normalized()
			match side:
				0:
					k._vert(p - out * 0.42, Vector3.UP)
					k._vert(p + out * 0.42, Vector3.UP)
				1:
					k._vert(p + out * 0.42 + Vector3.DOWN * 0.12, -out)
					k._vert(p + out * 0.46 + Vector3.UP * 0.3, -out)
				2:
					k._vert(p + out * 0.5 + Vector3.UP * 0.3, out)
					k._vert(p + out * 0.5 + Vector3.DOWN * 0.22, out)
		k._grid(first, 2, n + 1)
	var rim := []
	var under := k.v.size()
	k.paint(M.SKY.darkened(0.1), 0.5)
	for i in n + 1:
		var p := slide_point(float(i) / n)
		var out := Vector3(p.x, 0, p.z).normalized()
		rim.push_back(p + out * 0.48 + Vector3.UP * 0.3)
		k._vert(p - out * 0.42 + Vector3.DOWN * 0.2, Vector3.DOWN)
		k._vert(p + out * 0.5 + Vector3.DOWN * 0.2, Vector3.DOWN)
	k._grid(under, 2, n + 1)
	k.paint(M.CORAL, 0.6).tube(rim, 0.07, 7)
	# Tür
	k.paint(M.WOOD, 0.3).push(Vector3(0.55, 0.7, 1.28), Vector3(-4, 24, 0)).rbox(Vector3(0.75, 1.25, 0.1), 0.05).pop()
	k.pop()
	o["slide_base"] = k
	k = MeshKit.new()
	k.paint(M.CORAL, 0.3).push(Vector3(0, 0.03, 0.05)).rbox(Vector3(0.5, 0.06, 0.85), 0.03, 1).pop()
	o["slide_mat"] = k


# --- Spukvilla ---------------------------------------------------------------------

static func _ghost(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 4, M.LILAC, M.LEAF)
	var wall := Color("8f74c9")
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("6a7f9e"), 0.2).push(Vector3(0, 0.05, 0)).rbox(Vector3(9.8, 0.1, 5.8), 0.04).pop()
	# Haus aus Wandplatten (innen hohl), Rückseite z = -2.8, Front z = 0
	k.paint(wall, 0.2).push(Vector3(0, 1.75, -2.75)).rbox(Vector3(9.2, 3.4, 0.16), 0.05, 1).pop()
	for x: float in [-4.55, 4.55]:
		k.push(Vector3(x, 1.75, -1.4)).rbox(Vector3(0.16, 3.4, 2.8), 0.05, 1).pop()
	k.push(Vector3(0, 1.75, 0)).rbox(Vector3(5.4, 3.4, 0.16), 0.05, 1).pop()
	for x: float in [-4.4, 4.4]:
		k.push(Vector3(x, 1.75, 0)).rbox(Vector3(0.4, 3.4, 0.16), 0.05, 1).pop()
	for x: float in [-3.45, 3.45]:
		k.push(Vector3(x, 2.95, 0)).rbox(Vector3(1.6, 1.0, 0.16), 0.05, 1).pop()
		var arch := []
		for i in 11:
			var a := PI * i / 10.0
			arch.push_back(Vector3(x - cos(a) * 0.78, 1.65 + sin(a) * 0.8, 0.12))
		k.paint(M.SUN, 0.5, 0.3).tube(arch, 0.09, 7)
		k.paint(wall, 0.2)
	# Dach
	for s: float in [-1.0, 1.0]:
		k.paint(Color("4a3a78"), 0.3).push(Vector3(0, 4.1, -1.4 + s * 0.85), Vector3(s * 40, 0, 0)).rbox(Vector3(9.8, 0.18, 2.5), 0.06, 1).pop()
	k.push(Vector3(0, 3.5, -1.4)).paint(wall, 0.2)
	k.pop()
	for x: float in [-3.6, 3.6]:
		k.push(Vector3(x, 3.4, -1.4), Vector3(0, 0, -x * 1.6))
		k.paint(wall.lightened(0.08), 0.2).cyl(0.95, 2.4, 0.05, 8)
		k.paint(Color("4a3a78"), 0.3).push(Vector3(0, 2.35, 0)).lathe([Vector2(1.25, 0), Vector2(0.6, 1.0), Vector2(0.15, 2.3), Vector2(0, 2.5)], 8).pop()
		k.paint(Color("ffe06b"), 0.6, 1.3).push(Vector3(0, 1.3, 0.9)).sph(Vector3(0.28, 0.42, 0.08), 12, 8).pop()
		k.pop()
	for x: float in [-1.7, 0.0, 1.7]:
		k.paint(Color("ffe06b"), 0.6, 1.3).push(Vector3(x, 2.35, 0.08), Vector3(0, 0, x * 5)).rbox(Vector3(0.7, 0.9, 0.08), 0.1).pop()
		k.paint(Color("4a3a78"), 0.3).push(Vector3(x, 2.35, 0.13), Vector3(0, 0, x * 5)).rbox(Vector3(0.07, 0.9, 0.04), 0.01, 1).pop()
		k.push(Vector3(x, 2.35, 0.13), Vector3(0, 0, x * 5)).rbox(Vector3(0.7, 0.07, 0.04), 0.01, 1).pop()
	# Riesengespenst auf dem Dach
	k.push(Vector3(0, 5.3, -1.1))
	k.paint(Color("f4f6ff"), 0.4, 0.45).lathe([Vector2(0.95, -0.7), Vector2(0.98, 0.1), Vector2(0.85, 0.75), Vector2(0.5, 1.2), Vector2(0, 1.35)], 22)
	for i in 8:
		var a := TAU * i / 8
		k.push(Vector3(cos(a) * 0.72, -0.72, sin(a) * 0.72)).ball(0.3, 8).pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 1.05, 0.25, 0.35), Vector3(-30, 0, -s * 30)).sph(Vector3(0.2, 0.42, 0.2), 10, 8).pop()
		M.eye(k, Vector3(s * 0.32, 0.55, 0.82), 0.19)
		k.paint(M.PINK, 0.3).push(Vector3(s * 0.55, 0.22, 0.86)).sph(Vector3(0.13, 0.09, 0.05), 8, 6).pop()
		k.paint(Color("f4f6ff"), 0.4, 0.45)
	k.paint(M.DARK, 0.4).push(Vector3(0, 0.15, 0.97)).sph(Vector3(0.16, 0.2, 0.06), 10, 8).pop()
	k.pop()
	# Schienenoval
	var rail := []
	for i in 49:
		rail.push_back(ghost_point(i / 48.0) + Vector3.UP * 0.1)
	k.paint(M.GOLD, 0.6).tube(rail, 0.06, 6, false)
	# Kürbisse
	for x: float in [-2.2, 2.2, 0.0]:
		k.paint(M.ORANGE, 0.4).push(Vector3(x, 0.35, 0.45)).sph(Vector3(0.36, 0.29, 0.34), 14, 8).pop()
		k.paint(Color("ffe06b"), 0.5, 1.4).push(Vector3(x - 0.12, 0.4, 0.75)).ball(0.06, 6).pop()
		k.push(Vector3(x + 0.12, 0.4, 0.75)).ball(0.06, 6).pop()
		k.push(Vector3(x, 0.27, 0.77)).sph(Vector3(0.14, 0.04, 0.04), 8, 5).pop()
		k.paint(M.LEAF2).push(Vector3(x, 0.63, 0.45)).cyl(0.05, 0.13, 0.01, 6).pop()
	k.pop()
	o["ghost_base"] = k

	k = MeshKit.new()
	k.paint(Color("5a4590"), 0.5).push(Vector3(0, 0.34, 0)).rbox(Vector3(1.15, 0.42, 1.05), 0.16, 3).pop()
	k.push(Vector3(0, 0.78, -0.45)).rbox(Vector3(1.15, 0.85, 0.16), 0.08).pop()
	k.paint(M.LEAF, 0.4).push(Vector3(0, 0.56, 0.02)).rbox(Vector3(0.95, 0.1, 0.6), 0.04).pop()
	k.paint(M.WHITE, 0.4, 0.4).push(Vector3(0, 0.95, -0.36)).sph(Vector3(0.2, 0.22, 0.08), 10, 8).pop()
	k.paint(M.GOLD, 0.6).rod(Vector3(-0.5, 0.72, 0.42), Vector3(0.5, 0.72, 0.42), 0.04)
	o["ghost_cart"] = k
	# kleines Gespenst, das drinnen aufspringt
	k = MeshKit.new()
	k.paint(Color("dff5ff"), 0.4, 0.9).lathe([Vector2(0.42, 0), Vector2(0.44, 0.45), Vector2(0.36, 0.85), Vector2(0.2, 1.05), Vector2(0, 1.1)], 16)
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.15, 0.72, 0.36), 0.1)
		k.paint(Color("dff5ff"), 0.4, 0.9).push(Vector3(s * 0.48, 0.7, 0.1), Vector3(0, 0, -s * 40)).sph(Vector3(0.1, 0.24, 0.1), 8, 6).pop()
	k.paint(M.DARK).push(Vector3(0, 0.45, 0.42)).sph(Vector3(0.09, 0.12, 0.04), 8, 6).pop()
	o["ghost_spook"] = k


## Oval der Spukbahn relativ zur Hausmitte (t = 0 vorne Mitte).
static func ghost_point(t: float) -> Vector3:
	var a := t * TAU
	return Vector3(sin(a) * 3.45 * (1.0 + 0.0 * a), 0.1, -0.1 + signf(cos(a)) * pow(absf(cos(a)), 0.7) * 1.75)


# --- Buden -------------------------------------------------------------------------

static func _stand(k: MeshKit, c1: Color, c2: Color, a1: Color) -> void:
	M._counter(k, c1, c2)
	M._seller(k, c1)
	M._awning(k, 1.95, a1, M.WHITE)


static func _shops(o: Dictionary) -> void:
	var k := MeshKit.new()
	# Pizza
	_stand(k, M.LEAF, M.RED, M.LEAF2)
	k.push(Vector3(0, 2.95, 0.1), Vector3(62, 0, 12))
	k.paint(Color("e8a24c"), 0.3).cyl(0.95, 0.16, 0.07, 28)
	k.paint(Color("ffd45e"), 0.45).push(Vector3(0, 0.1, 0)).cyl(0.82, 0.1, 0.03, 28).pop()
	for i in 9:
		var a := i * 2.4
		var r := 0.2 + (i % 3) * 0.24
		k.paint(M.RED if i % 3 != 1 else M.LEAF2, 0.5).push(Vector3(cos(a) * r, 0.2, sin(a) * r)).cyl(0.13, 0.05, 0.02, 12).pop()
	k.pop()
	o["shop_pizza"] = k
	# Burger
	k = MeshKit.new()
	_stand(k, M.ORANGE, M.LEAF, M.ORANGE)
	k.push(Vector3(0, 2.1, 0))
	k.paint(Color("dd9440"), 0.4).push(Vector3(0, 0.05, 0)).cyl(0.72, 0.28, 0.12, 26).pop()
	k.paint(M.LEAF, 0.4).push(Vector3(0, 0.36, 0)).torus(0.68, 0.1, 26, 7).pop()
	k.paint(Color("7a4630"), 0.4).push(Vector3(0, 0.38, 0)).cyl(0.74, 0.24, 0.09, 26).pop()
	k.paint(M.SUN, 0.5).push(Vector3(0, 0.66, 0), Vector3(0, 45, 0)).rbox(Vector3(1.15, 0.07, 1.15), 0.03, 1).pop()
	k.paint(M.RED, 0.6).push(Vector3(0, 0.7, 0)).cyl(0.66, 0.1, 0.04, 24).pop()
	k.paint(Color("e8a24c"), 0.5).push(Vector3(0, 0.8, 0)).lathe([Vector2(0.74, 0), Vector2(0.76, 0.12), Vector2(0.6, 0.42), Vector2(0.3, 0.58), Vector2(0, 0.62)], 26).pop()
	for i in 10:
		var a := i * 2.4
		var r := 0.12 + (i % 4) * 0.14
		k.paint(M.CREAM, 0.4).push(Vector3(cos(a) * r, 1.42 - r * r * 0.75, sin(a) * r)).sph(Vector3(0.05, 0.03, 0.03), 6, 4).pop()
	k.pop()
	o["shop_burger"] = k
	# Donut
	k = MeshKit.new()
	_stand(k, M.PINK, M.SKY, M.PINK)
	k.push(Vector3(0, 2.95, 0.05), Vector3(78, 0, 0))
	k.paint(Color("dd9f58"), 0.4).torus(0.6, 0.33, 32, 14)
	k.paint(Color("ff8fc4"), 0.8).push(Vector3(0, 0.09, 0)).torus(0.6, 0.31, 32, 14).pop()
	for i in 22:
		var a := i * 2.4
		var r := 0.45 + (i % 4) * 0.1
		k.paint([M.SUN, M.WHITE, M.SKY, M.MINT][i % 4], 0.5).push(Vector3(cos(a) * r, 0.41, sin(a) * r), Vector3(0, i * 60, 0)).rbox(Vector3(0.14, 0.04, 0.04), 0.018, 1).pop()
	k.pop()
	o["shop_donut"] = k
	# Zuckerwatte
	k = MeshKit.new()
	_stand(k, Color("ffb0dc"), M.LILAC, M.LILAC)
	k.push(Vector3(0, 2.0, 0))
	k.paint(M.CREAM, 0.3).cyl(0.08, 0.9, 0.02, 10)
	for i in 9:
		var a := i * 2.4
		k.paint(Color("ffc2e6") if i % 2 else Color("d9c8ff"), 0.1).push(Vector3(cos(a) * 0.3, 0.95 + i * 0.1, sin(a) * 0.3)).sph(Vector3(0.44, 0.4, 0.44) * (1.0 - i * 0.03), 12, 8).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.2, 1.3, 0.68), 0.11)
	k.pop()
	o["shop_floss"] = k
	# Popcorn
	k = MeshKit.new()
	_stand(k, M.RED, M.SUN, M.RED)
	k.push(Vector3(0, 2.0, 0))
	k.lathe([Vector2(0, 0), Vector2(0.42, 0), Vector2(0.6, 1.0), Vector2(0.55, 1.0), Vector2(0.5, 0.8)], 24, [M.RED, M.WHITE])
	for i in 24:
		var a := i * 2.4
		var r := 0.12 * sqrt(i) * 1.02
		k.paint(Color("fff3c4") if i % 3 else Color("ffe08a"), 0.2).push(Vector3(cos(a) * r, 1.32 - r * r * 0.75, sin(a) * r)).ball(0.16, 7).pop()
	k.pop()
	o["shop_popcorn"] = k
	# Obst
	k = MeshKit.new()
	_stand(k, M.LEAF, M.SUN, M.MINT)
	k.push(Vector3(0, 2.05, 0))
	k.paint(M.WOOD, 0.2).lathe([Vector2(0, 0), Vector2(0.6, 0), Vector2(0.85, 0.35), Vector2(0.78, 0.35), Vector2(0.55, 0.1)], 22)
	k.paint(M.RED, 0.8).push(Vector3(-0.35, 0.48, 0.25)).ball(0.33).pop()
	k.paint(M.ORANGE, 0.6).push(Vector3(0.35, 0.46, 0.25)).ball(0.32).pop()
	k.paint(M.LEAF, 0.6).push(Vector3(0, 0.5, -0.32)).ball(0.34).pop()
	k.paint(M.SUN, 0.5).tube([Vector3(-0.45, 0.75, 0.0), Vector3(-0.1, 1.0, 0.05), Vector3(0.35, 0.98, 0.05), Vector3(0.65, 0.72, 0.0)], [0.07, 0.15, 0.15, 0.06], 9)
	k.paint(M.LILAC.darkened(0.2), 0.7)
	for i in 7:
		k.push(Vector3(0.1 + (i % 3) * 0.13, 0.95 - (i / 3) * 0.14, 0.5)).ball(0.1, 8).pop()
	k.pop()
	o["shop_fruit"] = k
	# Brezel
	k = MeshKit.new()
	_stand(k, M.WOOD, M.BLUE, M.BLUE)
	var br := []
	for i in 33:
		var t := i / 32.0
		var a := lerpf(-0.75, PI + 0.75, t)
		br.push_back(Vector3(cos(a) * 0.72, sin(a) * 0.55 + 0.25, 0))
	br.push_front(Vector3(0.12, 0.05, 0.12))
	br.push_front(Vector3(-0.3, 0.45, 0.12))
	br.push_back(Vector3(-0.12, 0.05, 0.14))
	br.push_back(Vector3(0.3, 0.45, 0.14))
	k.push(Vector3(0, 2.6, 0.1)).paint(Color("a85f2a"), 0.6).tube(br, 0.15, 9)
	for i in 14:
		var a := i * 0.45 - 0.6
		k.paint(M.WHITE, 0.5).push(Vector3(cos(a) * 0.72, sin(a) * 0.55 + 0.25, 0.15)).rbox(Vector3(0.05, 0.05, 0.05), 0.01, 1).pop()
	k.pop()
	o["shop_pretzel"] = k
	# Slush
	k = MeshKit.new()
	_stand(k, M.SKY, M.PINK, M.SKY)
	k.push(Vector3(0, 2.0, 0))
	k.paint(Color("d5f5ff"), 0.9).cyl(0.42, 0.95, 0.04, 22, 0.56)
	for i in 4:
		k.paint([M.BLUE, M.SKY, M.PINK, M.CORAL][i], 0.8, 0.1).push(Vector3(0, 0.95 + i * 0.2, 0)).torus(0.4 - i * 0.1, 0.17, 20, 9).pop()
	k.paint(M.SUN, 0.6).rod(Vector3(0.1, 0.9, 0), Vector3(0.45, 2.1, 0), 0.06)
	k.pop()
	o["shop_slush"] = k
	# Kakao
	k = MeshKit.new()
	_stand(k, M.WOOD2, M.CREAM, M.WOOD2)
	k.push(Vector3(0, 2.0, 0))
	k.paint(M.CORAL, 0.6).cyl(0.62, 0.95, 0.08, 26)
	k.tube([Vector3(0.6, 0.75, 0), Vector3(0.98, 0.72, 0), Vector3(0.98, 0.3, 0), Vector3(0.6, 0.25, 0)], 0.09, 8)
	k.paint(Color("6b3f28"), 0.6).push(Vector3(0, 0.9, 0)).cyl(0.54, 0.07, 0.02, 24).pop()
	for i in 5:
		k.paint(M.WHITE, 0.3).push(Vector3(cos(i * 1.3) * 0.26, 1.02, sin(i * 1.3) * 0.26), Vector3(0, i * 30, i * 9)).rbox(Vector3(0.22, 0.16, 0.22), 0.06).pop()
	k.paint(M.WHITE, 0.5).push(Vector3(0, 0.5, 0.62)).prism(MeshKit.heart(0.24), 0.06).pop()
	k.pop()
	o["shop_cocoa"] = k
	# Hüte
	k = MeshKit.new()
	_stand(k, M.BLUE, M.SUN, M.SUN)
	k.push(Vector3(0, 2.05, 0), Vector3(0, 0, -7))
	k.paint(M.LILAC, 0.4).cyl(0.95, 0.1, 0.04, 28)
	k.cyl(0.55, 0.95, 0.06, 24, 0.62)
	k.paint(M.SUN, 0.5).push(Vector3(0, 0.1, 0)).cyl(0.59, 0.22, 0.03, 24).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.WHITE, 0.3).push(Vector3(s * 0.26, 1.35, 0), Vector3(0, 0, -s * 10)).sph(Vector3(0.14, 0.5, 0.1), 12, 8).pop()
		k.paint(M.PINK, 0.3).push(Vector3(s * 0.265, 1.35, 0.06), Vector3(0, 0, -s * 10)).sph(Vector3(0.08, 0.36, 0.07), 10, 8).pop()
	k.pop()
	o["shop_hat"] = k
	# Kuscheltiere
	k = MeshKit.new()
	_stand(k, M.CORAL, M.CREAM, M.CORAL)
	k.push(Vector3(0, 2.05, 0))
	_bear(k, Color("d99a5b"))
	k.pop()
	o["shop_plush"] = k
	# T-Shirts
	k = MeshKit.new()
	_stand(k, M.TEAL, M.PINK, M.TEAL)
	var sh := PackedVector2Array([Vector2(-0.42, 0), Vector2(-0.42, 0.75), Vector2(-0.68, 0.55), Vector2(-0.9, 0.85), Vector2(-0.45, 1.25), Vector2(-0.2, 1.3), Vector2(0, 1.17), Vector2(0.2, 1.3), Vector2(0.45, 1.25), Vector2(0.9, 0.85), Vector2(0.68, 0.55), Vector2(0.42, 0.75), Vector2(0.42, 0)])
	k.push(Vector3(0, 2.1, 0)).paint(M.SKY, 0.3).prism(sh, 0.28)
	k.paint(M.SUN, 0.5, 0.2).push(Vector3(0, 0.65, 0.15)).prism(MeshKit.star(5, 0.3, 0.14), 0.07).pop()
	k.pop()
	o["shop_shirt"] = k
	# Schminken
	k = MeshKit.new()
	_stand(k, M.LILAC, M.ORANGE, M.ORANGE)
	k.push(Vector3(0, 2.75, 0))
	k.paint(M.ORANGE, 0.4).ball(0.68, 22)
	for s: float in [-1.0, 1.0]:
		k.paint(M.ORANGE, 0.4).push(Vector3(s * 0.45, 0.58, 0), Vector3(0, 0, -s * 25)).lathe([Vector2(0.24, 0), Vector2(0, 0.42)], 10).pop()
		M.eye(k, Vector3(s * 0.24, 0.14, 0.6), 0.14)
		for j in 3:
			k.paint(M.DARK, 0.3).rod(Vector3(s * 0.3, -0.1 - j * 0.09, 0.62), Vector3(s * 0.66, -0.06 - j * 0.12, 0.42), 0.02, 5)
	for i in 3:
		k.push(Vector3((i - 1) * 0.2, 0.55 - absf(i - 1) * 0.04, 0.38)).sph(Vector3(0.05, 0.16, 0.05), 8, 6).pop()
	k.paint(M.PINK, 0.5).push(Vector3(0, -0.06, 0.68)).ball(0.08, 8).pop()
	M.smile(k, Vector3(0, -0.24, 0.62), 0.17, 0.025, 0.04)
	k.pop()
	o["shop_paint"] = k
	# Schirme
	k = MeshKit.new()
	_stand(k, M.BLUE, M.WHITE, M.SKY)
	k.paint(M.WOOD, 0.4).push(Vector3(0, 1.9, 0)).cyl(0.05, 1.3, 0.01, 8).pop()
	k.push(Vector3(0, 2.75, 0)).lathe([Vector2(1.15, 0), Vector2(1.0, 0.32), Vector2(0.6, 0.62), Vector2(0, 0.78)], 24, [M.RED, M.SUN, M.LEAF, M.SKY, M.LILAC]).pop()
	o["shop_umbrella"] = k
	# Erste Hilfe
	k = MeshKit.new()
	k.paint(M.STONE.lerp(M.CREAM, 0.6), 0.2).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.05).pop()
	k.paint(M.WHITE, 0.4).push(Vector3(0, 0.95, -0.05)).rbox(Vector3(1.7, 1.8, 1.6), 0.18, 3).pop()
	k.paint(M.MINT, 0.4).push(Vector3(0, 1.95, -0.05)).rbox(Vector3(1.9, 0.2, 1.8), 0.09).pop()
	k.push(Vector3(0, 0.7, 0.76)).rbox(Vector3(0.75, 1.25, 0.08), 0.06).pop()
	k.push(Vector3(0, 2.75, 0))
	k.paint(M.MINT, 0.6, 0.3).rbox(Vector3(1.2, 0.42, 0.42), 0.12)
	k.rbox(Vector3(0.42, 1.2, 0.42), 0.12)
	k.pop()
	o["shop_firstaid"] = k
	# Münzautomat
	k = MeshKit.new()
	k.paint(M.STONE.lerp(M.CREAM, 0.6), 0.2).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.05).pop()
	k.paint(Color("ff9ec7"), 0.5).push(Vector3(0, 1.0, -0.05)).sph(Vector3(0.82, 0.78, 0.8), 24, 16).pop()
	k.push(Vector3(0, 0.95, 0.72)).sph(Vector3(0.3, 0.24, 0.16), 14, 8).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("ff7fb2"), 0.4).push(Vector3(s * 0.1, 0.95, 0.88)).sph(Vector3(0.05, 0.07, 0.03), 8, 6).pop()
		M.eye(k, Vector3(s * 0.32, 1.28, 0.62), 0.13)
		k.paint(Color("ff9ec7"), 0.5).push(Vector3(s * 0.45, 1.72, 0.2), Vector3(20, 0, -s * 30)).sph(Vector3(0.2, 0.26, 0.09), 10, 8).pop()
		k.push(Vector3(s * 0.42, 0.25, 0.25)).cyl(0.18, 0.35, 0.05, 10).pop()
	k.paint(M.DARK, 0.3).push(Vector3(0, 1.78, -0.05)).rbox(Vector3(0.5, 0.05, 0.12), 0.02, 1).pop()
	k.paint(M.GOLD, 0.9, 0.3).push(Vector3(0, 2.35, -0.05), Vector3(90, 0, 0)).push(Vector3(0, -0.07, 0)).cyl(0.5, 0.14, 0.05, 26).pop().pop()
	k.push(Vector3(0, 2.35, 0.03)).paint(M.SUN, 0.8, 0.3).prism(MeshKit.star(5, 0.3, 0.14), 0.06).pop()
	o["shop_atm"] = k
	# Parkplan
	k = MeshKit.new()
	k.paint(M.STONE.lerp(M.CREAM, 0.6), 0.2).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.05).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.WOOD, 0.3).push(Vector3(s * 0.75, 0.05, 0)).cyl(0.09, 2.2, 0.03, 10).pop()
	k.paint(M.WOOD, 0.3).push(Vector3(0, 1.35, 0)).rbox(Vector3(1.75, 1.25, 0.12), 0.06).pop()
	k.paint(Color("bdeb9a"), 0.3).push(Vector3(0, 1.35, 0.07)).rbox(Vector3(1.55, 1.05, 0.04), 0.02, 1).pop()
	k.paint(M.CREAM, 0.3).tube([Vector3(-0.6, 0.98, 0.1), Vector3(-0.3, 1.3, 0.1), Vector3(0.2, 1.2, 0.1), Vector3(0.55, 1.65, 0.1)], 0.045, 6)
	for i in 4:
		k.paint([M.RED, M.SKY, M.SUN, M.LILAC][i], 0.5).push(Vector3([-0.45, 0.0, 0.5, -0.2][i], [1.6, 1.55, 1.25, 1.02][i], 0.1)).ball(0.09, 8).pop()
	k.push(Vector3(0, 2.3, 0)).lathe([Vector2(1.2, 0), Vector2(0.5, 0.45), Vector2(0, 0.6)], 16, [M.SKY, M.WHITE]).pop()
	k.paint(M.BLUE, 0.6, 0.4).push(Vector3(0, 3.15, 0)).ball(0.3).pop()
	k.paint(M.WHITE, 0.5, 0.5).push(Vector3(0, 3.1, 0.28)).rbox(Vector3(0.09, 0.22, 0.06), 0.02, 1).pop()
	k.push(Vector3(0, 3.28, 0.26)).ball(0.05, 6).pop()
	o["shop_info"] = k


static func _bear(k: MeshKit, c: Color) -> void:
	k.paint(c, 0.2).push(Vector3(0, 0.45, 0)).sph(Vector3(0.46, 0.46, 0.4), 18, 12).pop()
	k.push(Vector3(0, 1.12, 0.03)).ball(0.42, 18).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(c, 0.2).push(Vector3(s * 0.32, 1.45, 0)).ball(0.16, 10).pop()
		k.push(Vector3(s * 0.45, 0.6, 0.12), Vector3(0, 0, s * 35)).sph(Vector3(0.14, 0.27, 0.14), 10, 8).pop()
		k.push(Vector3(s * 0.28, 0.12, 0.3)).sph(Vector3(0.18, 0.16, 0.26), 10, 8).pop()
		k.paint(M.DARK, 0.8).push(Vector3(s * 0.15, 1.2, 0.41)).ball(0.055, 8).pop()
	k.paint(M.CREAM, 0.2).push(Vector3(0, 1.03, 0.36)).sph(Vector3(0.18, 0.14, 0.13), 12, 8).pop()
	k.push(Vector3(0, 0.45, 0.2)).sph(Vector3(0.28, 0.3, 0.24), 12, 8).pop()
	k.paint(M.DARK, 0.6).push(Vector3(0, 1.08, 0.48)).ball(0.05, 8).pop()
	k.paint(M.RED, 0.4).push(Vector3(0, 0.82, 0.02)).torus(0.28, 0.07, 18, 7).pop()


# --- Spielbuden --------------------------------------------------------------------

static func _booth(k: MeshKit, c1: Color, c2: Color) -> void:
	k.paint(M.STONE.lerp(M.CREAM, 0.6), 0.2).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.9, 0.1, 3.9), 0.05).pop()
	k.paint(c1, 0.4).push(Vector3(0, 1.4, -1.7)).rbox(Vector3(5.4, 2.6, 0.2), 0.08).pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 2.65, 1.4, -0.4)).rbox(Vector3(0.2, 2.6, 2.8), 0.08).pop()
	for i in 10:
		k.paint(c2 if i % 2 else M.CREAM, 0.4).push(Vector3(-2.43 + i * 0.54, 0.5, 1.0)).rbox(Vector3(0.54, 0.85, 0.12), 0.03, 1).pop()
	k.paint(M.CREAM, 0.5).push(Vector3(0, 0.95, 0.95)).rbox(Vector3(5.5, 0.1, 0.5), 0.05).pop()
	for i in 11:
		var x := -2.75 + i * 0.55
		k.paint(c2 if i % 2 else M.WHITE, 0.35).push(Vector3(x, 2.85, -0.25), Vector3(8, 0, 0)).rbox(Vector3(0.55, 0.1, 3.3), 0.03, 1).pop()
		k.push(Vector3(x, 2.5, 1.38)).sph(Vector3(0.275, 0.26, 0.05), 12, 6).pop()
	for i in 9:
		k.paint([M.BULB, Color("ffb3d4"), Color("b5ecff")][i % 3], 0.6, 1.1).push(Vector3(-2.6 + i * 0.65, 2.82, 1.42)).ball(0.09, 8).pop()


static func _games(o: Dictionary) -> void:
	var k := MeshKit.new()
	# Entenangeln
	_booth(k, M.SKY, M.SUN)
	k.paint(Color("5fd0f5"), 0.95, 0.2).push(Vector3(0, 0.75, -0.3)).rbox(Vector3(4.8, 0.2, 2.0), 0.08).pop()
	for i in 6:
		k.push(Vector3(-1.9 + i * 0.75, 0.95, -0.6 + (i % 2) * 0.65), Vector3(0, i * 70, 0))
		k.paint(M.SUN, 0.5).sph(Vector3(0.18, 0.14, 0.25), 10, 7).push(Vector3(0, 0.2, 0.16)).ball(0.13, 9).pop()
		k.paint(M.ORANGE, 0.5).push(Vector3(0, 0.18, 0.3)).sph(Vector3(0.07, 0.03, 0.07), 6, 4).pop()
		k.pop()
	k.push(Vector3(0, 3.0, 0))
	k.paint(M.SUN, 0.5).push(Vector3(0, 0.45, 0)).sph(Vector3(0.6, 0.5, 0.8), 18, 12).pop()
	k.push(Vector3(0, 1.15, 0.45)).ball(0.45, 18).pop()
	k.paint(M.ORANGE, 0.5).push(Vector3(0, 1.08, 0.95)).sph(Vector3(0.24, 0.1, 0.25), 12, 8).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.2, 1.3, 0.8), 0.13)
	k.pop()
	o["game_ducks"] = k
	# Dosenwerfen
	k = MeshKit.new()
	_booth(k, M.CORAL, M.TEAL)
	for r in 3:
		for i in 3 - r:
			k.paint([M.RED, M.SUN, M.SKY][(r + i) % 3], 0.8).push(Vector3((i - (2 - r) * 0.5) * 0.46, 1.0 + r * 0.5, -1.1)).cyl(0.2, 0.48, 0.03, 14).pop()
	k.paint(M.WOOD, 0.2).push(Vector3(0, 0.55, -1.1)).rbox(Vector3(2.4, 0.9, 0.6), 0.06).pop()
	for i in 3:
		k.paint(M.WHITE, 0.4).push(Vector3(-0.3 + i * 0.3, 1.1, 0.95)).ball(0.12, 10).pop()
	k.push(Vector3(0, 3.05, 0))
	for r in 2:
		for i in 2 - r:
			k.paint([M.RED, M.SKY, M.SUN][r * 2 + i], 0.8).push(Vector3((i - (1 - r) * 0.5) * 0.85, r * 0.85, 0)).cyl(0.36, 0.8, 0.05, 18).pop()
			k.paint(M.WHITE, 0.4).push(Vector3((i - (1 - r) * 0.5) * 0.85, r * 0.85 + 0.4, 0.35)).prism(MeshKit.star(5, 0.2, 0.09), 0.05).pop()
	k.pop()
	o["game_cans"] = k
	# Glücksrad
	k = MeshKit.new()
	_booth(k, M.LILAC, M.PINK)
	k.push(Vector3(0, 1.55, -1.25), Vector3(90, 0, 0))
	k.lathe([Vector2(0, 0.12), Vector2(1.05, 0.12), Vector2(1.1, 0.0)], 32, [M.RED, M.RED, M.SUN, M.SUN, M.SKY, M.SKY, M.LEAF, M.LEAF])
	k.paint(M.GOLD, 0.8).torus(1.1, 0.08, 32, 7)
	k.push(Vector3(0, 0.12, 0)).ball(0.18).pop()
	k.pop()
	k.push(Vector3(0, 4.0, 0), Vector3(90, 0, 0))
	k.lathe([Vector2(0, 0.14), Vector2(0.9, 0.14), Vector2(0.95, 0), Vector2(0.9, -0.14), Vector2(0, -0.14)], 32, [M.LEAF, M.LEAF, M.SUN, M.SUN, M.CORAL, M.CORAL, M.SKY, M.SKY])
	k.paint(M.GOLD, 0.8, 0.3).torus(0.95, 0.1, 32, 7)
	k.pop()
	k.paint(M.RED, 0.6).push(Vector3(0, 5.1, 0.1), Vector3(0, 0, 180)).prism(PackedVector2Array([Vector2(-0.2, 0), Vector2(0, 0.4), Vector2(0.2, 0)]), 0.2).pop()
	o["game_wheel"] = k
	# Hau den Lukas
	k = MeshKit.new()
	k.paint(M.STONE.lerp(M.CREAM, 0.6), 0.2).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.9, 0.1, 3.9), 0.05).pop()
	for i in 10:
		k.paint([M.LEAF, M.LEAF, M.LEAF, M.SUN, M.SUN, M.SUN, M.ORANGE, M.ORANGE, M.RED, M.RED][i], 0.5, 0.2).push(Vector3(0, 0.6 + i * 0.52, -0.9)).rbox(Vector3(0.95, 0.5, 0.35), 0.08).pop()
	k.paint(M.CREAM, 0.4).push(Vector3(0, 3.1, -1.1)).rbox(Vector3(1.3, 6.0, 0.2), 0.08).pop()
	k.paint(M.GOLD, 0.9, 0.4).push(Vector3(0, 6.4, -0.9)).ball(0.55, 20).pop()
	k.push(Vector3(0, 5.85, -0.9)).cyl(0.62, 0.12, 0.05, 20).pop()
	k.paint(M.DARK, 0.4).push(Vector3(0, 0.1, 0.4)).cyl(0.55, 0.35, 0.06, 20).pop()
	k.paint(M.RED, 0.6).push(Vector3(0, 0.42, 0.4)).cyl(0.42, 0.14, 0.05, 20).pop()
	k.push(Vector3(1.5, 0.15, 0.4), Vector3(0, 0, -25))
	k.paint(M.WOOD, 0.3).cyl(0.07, 1.7, 0.02, 9)
	k.paint(M.BLUE, 0.5).push(Vector3(0, 1.7, 0), Vector3(0, 0, 90)).push(Vector3(0, -0.45, 0)).cyl(0.3, 0.9, 0.08, 16).pop().pop()
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.CORAL, 0.4).push(Vector3(s * 2.2, 0.1, -1.0)).cyl(0.12, 2.6, 0.04, 10).pop()
		k.push(Vector3(s * 2.2, 2.9, -1.0)).paint(M.SUN, 0.6, 0.5).prism(MeshKit.star(5, 0.42, 0.2), 0.16).pop()
	o["game_strong"] = k


# --- Deko --------------------------------------------------------------------------

static func _deco(o: Dictionary) -> void:
	var k := MeshKit.new()
	# Palme
	k.paint(M.WOOD, 0.2).tube([Vector3(0, 0, 0), Vector3(0.1, 0.9, 0), Vector3(0.28, 1.8, 0), Vector3(0.55, 2.6, 0)], [0.22, 0.16, 0.14, 0.13], 9)
	for i in 7:
		var a := TAU * i / 7
		var d := Vector3(cos(a), 0, sin(a))
		k.paint(M.LEAF if i % 2 else M.LEAF2, 0.3)
		for j in 3:
			var t := (j + 0.6) / 3.0
			k.push(Vector3(0.55, 2.65, 0) + d * t * 1.15 + Vector3.UP * (0.2 - t * t * 0.75), Vector3(0, -rad_to_deg(a), -t * 55)).sph(Vector3(0.3, 0.05, 0.2 * (1.2 - t * 0.6)), 8, 5).pop()
	for i in 3:
		k.paint(M.WOOD2, 0.4).push(Vector3(0.55 + cos(i * 2.1) * 0.16, 2.5, sin(i * 2.1) * 0.16)).ball(0.12, 8).pop()
	o["deco_palm"] = k
	# Gartenzwerg
	k = MeshKit.new()
	k.paint(M.STONE, 0.3).cyl(0.42, 0.18, 0.05, 16)
	k.paint(M.BLUE, 0.4).push(Vector3(0, 0.55, 0)).sph(Vector3(0.33, 0.4, 0.3), 16, 10).pop()
	k.paint(Color("ffc9a3"), 0.4).push(Vector3(0, 1.05, 0.03)).ball(0.24, 14).pop()
	k.paint(M.WHITE, 0.2).push(Vector3(0, 0.86, 0.17)).sph(Vector3(0.23, 0.26, 0.14), 12, 8).pop()
	k.paint(M.RED, 0.4).push(Vector3(0, 1.12, 0)).lathe([Vector2(0.28, 0), Vector2(0.18, 0.4), Vector2(0, 0.85)], 14).pop()
	k.paint(Color("ff9d85"), 0.5).push(Vector3(0, 1.02, 0.28)).ball(0.065, 8).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.DARK, 0.8).push(Vector3(s * 0.09, 1.1, 0.24)).ball(0.03, 6).pop()
	o["deco_gnome"] = k
	# Schneemann
	k = MeshKit.new()
	k.paint(Color("f7fbff"), 0.4).push(Vector3(0, 0.42, 0)).ball(0.5, 18).pop()
	k.push(Vector3(0, 1.08, 0)).ball(0.37, 16).pop()
	k.push(Vector3(0, 1.62, 0)).ball(0.28, 16).pop()
	k.paint(M.ORANGE, 0.4).push(Vector3(0, 1.6, 0.26), Vector3(90, 0, 0)).lathe([Vector2(0.06, 0), Vector2(0, 0.3)], 8).pop()
	k.paint(M.RED, 0.3).push(Vector3(0, 1.38, 0)).torus(0.24, 0.07, 18, 7).pop()
	k.paint(M.DARK, 0.4).push(Vector3(0, 1.82, 0)).cyl(0.36, 0.05, 0.02, 18).pop()
	k.push(Vector3(0, 1.85, 0)).cyl(0.22, 0.32, 0.03, 16).pop()
	for i in 5:
		k.push(Vector3([-0.1, 0.1, 0, 0, 0][i], [1.7, 1.7, 1.2, 1.02, 0.6][i], [0.25, 0.25, 0.35, 0.36, 0.48][i])).ball(0.035, 6).pop()
	o["deco_snowman"] = k
	# Zuckerstange
	k = MeshKit.new()
	var cane := []
	for i in 9:
		cane.push_back(Vector3(-0.3, i * 0.24, 0))
	for i in range(1, 9):
		var a := PI - PI * i / 8.0
		cane.push_back(Vector3(cos(a) * 0.38 + 0.08, 1.92 + sin(a) * 0.38, 0))
	for i in cane.size() - 1:
		k.paint(M.RED if i % 2 else M.WHITE, 0.7).tube([cane[i], cane[i + 1]], 0.14, 10, i == 0 or i == cane.size() - 2)
	k.paint(M.LEAF, 0.5).push(Vector3(-0.3, 1.1, 0.14)).prism(MeshKit.star(4, 0.3, 0.12), 0.1).pop()
	o["deco_cane"] = k
	# Picknicktisch
	k = MeshKit.new()
	k.paint(M.WOOD, 0.2).push(Vector3(0, 0.62, 0)).rbox(Vector3(1.6, 0.1, 0.8), 0.04).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.WOOD, 0.2).push(Vector3(0, 0.36, s * 0.72)).rbox(Vector3(1.6, 0.09, 0.3), 0.04).pop()
		k.paint(M.WOOD2, 0.2).push(Vector3(s * 0.6, 0.3, 0)).rbox(Vector3(0.1, 0.6, 1.4), 0.03, 1).pop()
	k.paint(M.RED, 0.2).push(Vector3(0, 0.68, 0), Vector3(0, 12, 0)).rbox(Vector3(0.8, 0.02, 0.6), 0.005, 1).pop()
	k.paint(M.WOOD, 0.3).push(Vector3(0.1, 0.8, 0)).rbox(Vector3(0.34, 0.22, 0.24), 0.06).pop()
	k.paint(M.SUN, 0.6).push(Vector3(-0.35, 0.75, 0.1)).ball(0.09, 8).pop()
	o["deco_picnic"] = k
	# Windmühle
	k = MeshKit.new()
	k.paint(M.CREAM, 0.3).lathe([Vector2(0.75, 0), Vector2(0.5, 1.7), Vector2(0.55, 1.8)], 16)
	k.paint(M.CORAL, 0.4).push(Vector3(0, 1.8, 0)).lathe([Vector2(0.68, 0), Vector2(0.4, 0.4), Vector2(0, 0.65)], 16).pop()
	k.paint(M.WOOD, 0.3).push(Vector3(0, 0.45, 0.62), Vector3(-7, 0, 0)).rbox(Vector3(0.42, 0.85, 0.1), 0.05).pop()
	for i in 4:
		k.push(Vector3(0, 1.95, 0.62), Vector3(0, 0, i * 90 + 25))
		k.paint(M.WOOD2, 0.3).push(Vector3(0, 0.55, 0)).rbox(Vector3(0.07, 1.1, 0.06), 0.02, 1).pop()
		k.paint([M.SKY, M.SUN][i % 2], 0.3).push(Vector3(0.16, 0.68, 0)).rbox(Vector3(0.28, 0.78, 0.04), 0.015, 1).pop()
		k.pop()
	k.paint(M.GOLD, 0.7).push(Vector3(0, 1.95, 0.66)).ball(0.13).pop()
	o["deco_mill"] = k
	# Dino
	k = MeshKit.new()
	var g := Color("7ccf5a")
	k.paint(g, 0.4).tube([Vector3(0, 0.55, -1.35), Vector3(0, 0.55, -0.9), Vector3(0, 0.8, -0.35), Vector3(0, 0.95, 0.2), Vector3(0, 1.4, 0.6), Vector3(0, 2.0, 0.75), Vector3(0, 2.35, 0.95)], [0.08, 0.2, 0.5, 0.52, 0.28, 0.2, 0.26], 14)
	k.push(Vector3(0, 2.38, 1.12)).sph(Vector3(0.26, 0.23, 0.36), 14, 10).pop()
	for s: float in [-1.0, 1.0]:
		for z: float in [-0.4, 0.35]:
			k.paint(g.darkened(0.06), 0.4).push(Vector3(s * 0.32, 0, z)).cyl(0.18, 0.7, 0.05, 12).pop()
		M.eye(k, Vector3(s * 0.17, 2.52, 1.2), 0.09)
	for i in 8:
		var p: Vector3 = [Vector3(0, 0.78, -0.95), Vector3(0, 1.12, -0.62), Vector3(0, 1.38, -0.2), Vector3(0, 1.5, 0.15), Vector3(0, 1.7, 0.4), Vector3(0, 1.98, 0.55), Vector3(0, 2.25, 0.62), Vector3(0, 2.55, 0.82)][i]
		k.paint(M.ORANGE, 0.4).push(p).sph(Vector3(0.05, 0.17, 0.13), 7, 5).pop()
	M.smile(k, Vector3(0, 2.28, 1.45), 0.11, 0.018, 0.05)
	o["deco_dino"] = k
	# Regenbogentor (2x1)
	k = MeshKit.new()
	var rb := [M.RED, M.ORANGE, M.SUN, M.LEAF, M.SKY, M.LILAC]
	for i in 6:
		var arc := []
		for j in 21:
			var a := PI * j / 20.0
			arc.push_back(Vector3(-cos(a) * (1.7 - i * 0.14), 0.1 + sin(a) * (2.3 - i * 0.14), 0))
		k.paint(rb[i], 0.6, 0.15).tube(arc, 0.085, 8)
	for s: float in [-1.0, 1.0]:
		for i in 3:
			k.paint(M.WHITE, 0.2).push(Vector3(s * 1.35 + (i - 1) * 0.3, 0.22, (i % 2) * 0.12)).ball(0.3, 10).pop()
	o["deco_rainbow"] = k
	# Musikpilz-Lautsprecher
	k = MeshKit.new()
	k.paint(M.LILAC, 0.5).push(Vector3(0, 0.75, 0)).rbox(Vector3(0.95, 1.5, 0.75), 0.18, 3).pop()
	for y: float in [0.45, 1.05]:
		k.paint(M.DARK, 0.4).push(Vector3(0, y, 0.36), Vector3(90, 0, 0)).cyl(0.29 if y < 0.8 else 0.2, 0.05, 0.02, 20).pop()
		k.paint(M.SUN, 0.6).push(Vector3(0, y, 0.4)).sph(Vector3(0.12, 0.12, 0.05), 10, 6).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.2, 1.62, 0.2), 0.17)
	k.paint(M.PINK, 0.5, 0.3).push(Vector3(0.45, 1.95, 0), Vector3(0, 0, -15)).ball(0.13, 9).pop()
	k.paint(M.PINK, 0.5, 0.3).rod(Vector3(0.56, 1.95, 0), Vector3(0.62, 2.4, 0), 0.03)
	o["deco_speaker"] = k
	# Teich (2x2)
	k = MeshKit.new()
	k.paint(Color("5fd0f5"), 0.95, 0.15).push(Vector3(0, 0.02, 0)).lathe([Vector2(1.6, 0), Vector2(1.5, 0.08), Vector2(0, 0.09)], 30).pop()
	for i in 13:
		var a := TAU * i / 13
		k.paint(M.STONE.darkened(0.05 * (i % 3)), 0.2).push(Vector3(cos(a) * 1.62, 0.1, sin(a) * 1.62), Vector3(0, i * 40, 0)).sph(Vector3(0.36, 0.2, 0.3), 9, 6).pop()
	for i in 3:
		k.paint(M.LEAF, 0.4).push(Vector3(cos(i * 2.2) * 0.8, 0.13, sin(i * 2.2) * 0.8)).cyl(0.3, 0.04, 0.015, 14).pop()
		k.paint(M.PINK, 0.4).push(Vector3(cos(i * 2.2) * 0.8, 0.22, sin(i * 2.2) * 0.8)).sph(Vector3(0.12, 0.09, 0.12), 8, 6).pop()
	k.push(Vector3(0.2, 0.2, 0.15), Vector3(0, 40, 0))
	k.paint(M.SUN, 0.5).sph(Vector3(0.2, 0.16, 0.3), 10, 7).push(Vector3(0, 0.24, 0.2)).ball(0.15, 10).pop()
	k.paint(M.ORANGE, 0.5).push(Vector3(0, 0.22, 0.36)).sph(Vector3(0.08, 0.035, 0.08), 6, 4).pop()
	k.pop()
	o["deco_pond"] = k


# --- Dinge zum Tragen ----------------------------------------------------------------
# Liegen in der Hand, wenn der rechte Arm nach vorne zeigt (Haltung 6 in crowd.gdshader).

const HOLD := 1.35

static func _hand(k: MeshKit) -> void:
	k.part = Vector2(4, 6)
	var piv := Vector3(0, 0.56, 0)
	k.xf = Transform3D(Basis.IDENTITY, piv) * Transform3D(Basis(Vector3.RIGHT, HOLD), Vector3.ZERO) * Transform3D(Basis.IDENTITY, -piv) * Transform3D(Basis.IDENTITY, Vector3(0.27, 0.53, 0.25))


static func _held(o: Dictionary) -> void:
	var names := ["ice", "fries", "cup", "pizza", "burger", "donut", "floss", "popcorn", "pretzel", "fruit", "plush", "umbrella", "duck", "pinwheel", "lolly", "pokal", "trash", "map", "camera", "coin", "ball", "ticket"]
	for both in names.size() * 2:
		# held_ liegt in der Hand, toss_ fliegt durch die Luft
		var n: String = names[both / 2]
		var toss := both % 2 == 1
		var k := MeshKit.new()
		if not toss:
			_hand(k)
		match n:
			"ice":
				k.paint(Color("eeb565")).lathe([Vector2(0, -0.05), Vector2(0.05, 0.1)], 9)
				k.paint(Color("ffb1d5")).push(Vector3(0, 0.14, 0)).ball(0.07, 9).pop()
				k.paint(Color("a9ecd6")).push(Vector3(0, 0.23, 0)).ball(0.06, 9).pop()
			"fries":
				k.paint(M.RED).push(Vector3(0, 0.04, 0)).rbox(Vector3(0.13, 0.13, 0.08), 0.02, 1).pop()
				for i in 5:
					k.paint(Color("ffd35c")).push(Vector3(-0.045 + i * 0.022, 0.14, 0), Vector3(0, 0, i * 6 - 12)).rbox(Vector3(0.02, 0.12, 0.02), 0.004, 1).pop()
			"cup":
				k.lathe([Vector2(0, -0.04), Vector2(0.05, -0.04), Vector2(0.068, 0.13), Vector2(0, 0.14)], 12, [M.SKY, M.WHITE])
				k.paint(M.RED).rod(Vector3(0.01, 0.12, 0), Vector3(0.03, 0.24, 0), 0.01, 5)
			"pizza":
				k.push(Vector3(0, 0.06, 0.05), Vector3(-60, 0, 0)).paint(Color("ffd45e")).prism(PackedVector2Array([Vector2(-0.11, 0.1), Vector2(0.11, 0.1), Vector2(0, -0.17)]), 0.03)
				k.paint(M.RED).push(Vector3(0, 0.02, 0.02)).ball(0.03, 6).pop().push(Vector3(0.04, 0.08, 0.02)).ball(0.025, 6).pop()
				k.pop()
			"burger":
				k.paint(Color("dd9440")).cyl(0.09, 0.04, 0.015, 12)
				k.paint(Color("7a4630")).push(Vector3(0, 0.035, 0)).cyl(0.095, 0.03, 0.01, 12).pop()
				k.paint(M.LEAF).push(Vector3(0, 0.07, 0)).cyl(0.1, 0.015, 0.005, 12).pop()
				k.paint(Color("e8a24c")).push(Vector3(0, 0.08, 0)).sph(Vector3(0.09, 0.06, 0.09), 12, 6).pop()
			"donut":
				k.push(Vector3(0, 0.07, 0), Vector3(80, 0, 0)).paint(Color("ff8fc4")).torus(0.065, 0.035, 14, 7).pop()
			"floss":
				k.paint(M.CREAM).rod(Vector3(0, -0.08, 0), Vector3(0, 0.12, 0), 0.01, 5)
				for i in 4:
					k.paint(Color("ffc2e6")).push(Vector3(cos(i * 1.7) * 0.04, 0.2 + i * 0.035, sin(i * 1.7) * 0.04)).ball(0.09, 8).pop()
			"popcorn":
				k.lathe([Vector2(0, -0.04), Vector2(0.055, -0.04), Vector2(0.08, 0.12)], 12, [M.RED, M.WHITE])
				for i in 7:
					k.paint(Color("fff3c4")).push(Vector3(cos(i * 2.4) * 0.045, 0.14 + (i % 2) * 0.02, sin(i * 2.4) * 0.045)).ball(0.03, 6).pop()
			"pretzel":
				k.push(Vector3(0, 0.08, 0)).paint(Color("a85f2a"))
				for s: float in [-1.0, 1.0]:
					k.push(Vector3(s * 0.05, 0, 0), Vector3(90, 0, 0)).torus(0.05, 0.018, 12, 6).pop()
				k.pop()
			"fruit":
				k.paint(M.RED).push(Vector3(0, 0.05, 0)).ball(0.075, 10).pop()
				k.paint(M.LEAF).push(Vector3(0.02, 0.14, 0)).sph(Vector3(0.04, 0.012, 0.025), 6, 4).pop()
			"plush":
				k.push(Vector3(-0.02, -0.02, 0.02), Vector3.ZERO, Vector3.ONE * 0.24)
				var p := k.part
				_bear(k, Color("ffb0dc"))
				k.part = p
				k.pop()
			"umbrella":
				k.paint(M.WOOD).rod(Vector3(0, -0.06, 0), Vector3(-0.1, 0.85, -0.1), 0.014, 6)
				k.push(Vector3(-0.1, 0.72, -0.1)).lathe([Vector2(0.52, 0), Vector2(0.44, 0.13), Vector2(0.25, 0.24), Vector2(0, 0.29)], 16, [M.RED, M.SUN, M.SKY, M.LEAF, M.LILAC])
				k.lathe([Vector2(0, 0.26), Vector2(0.5, -0.01)], 16, [M.RED, M.SUN, M.SKY, M.LEAF, M.LILAC])
				k.pop()
			"duck":
				k.paint(M.SUN, 0.5).push(Vector3(0, 0.05, 0)).sph(Vector3(0.09, 0.075, 0.12), 12, 8).pop()
				k.push(Vector3(0, 0.16, 0.06)).ball(0.065, 10).pop()
				k.paint(M.ORANGE, 0.5).push(Vector3(0, 0.15, 0.135)).sph(Vector3(0.035, 0.014, 0.035), 8, 4).pop()
			"pinwheel":
				k.paint(M.WHITE).rod(Vector3(0, -0.12, 0), Vector3(0, 0.36, 0), 0.013, 5)
				for i in 4:
					k.push(Vector3(0, 0.36, 0.03), Vector3(0, 0, i * 90)).paint([M.RED, M.SUN, M.SKY, M.LEAF][i]).prism(PackedVector2Array([Vector2(0, 0), Vector2(0.17, 0.02), Vector2(0.13, 0.13)]), 0.02).pop()
				k.paint(M.GOLD).push(Vector3(0, 0.36, 0.05)).ball(0.025, 6).pop()
			"lolly":
				k.paint(M.WHITE).rod(Vector3(0, -0.1, 0), Vector3(0, 0.14, 0), 0.012, 5)
				k.push(Vector3(0, 0.23, -0.02), Vector3(90, 0, 0)).lathe([Vector2(0, 0), Vector2(0.11, 0), Vector2(0.12, 0.02), Vector2(0.11, 0.04), Vector2(0, 0.04)], 16, [M.PINK, M.WHITE, M.SKY, M.WHITE]).pop()
			"pokal":
				k.paint(M.GOLD, 0.8, 0.3).lathe([Vector2(0.06, -0.04), Vector2(0.055, 0.0), Vector2(0.018, 0.03), Vector2(0.018, 0.08), Vector2(0.08, 0.14), Vector2(0.095, 0.27), Vector2(0.08, 0.27), Vector2(0.0, 0.16)], 16)
				for s: float in [-1.0, 1.0]:
					k.push(Vector3(s * 0.1, 0.2, 0), Vector3(90, 0, 0)).torus(0.04, 0.012, 10, 5).pop()
			"trash":
				k.paint(M.WHITE).push(Vector3(0, 0.05, 0), Vector3(20, 10, 30)).sph(Vector3(0.085, 0.07, 0.08), 6, 4).pop()
				k.paint(M.RED).push(Vector3(0.03, 0.08, 0.03), Vector3(40, 10, 60)).rbox(Vector3(0.09, 0.05, 0.08), 0.015, 1).pop()
			"map":
				for i in 3:
					k.paint([M.CREAM, Color("bfe8a0"), Color("a9dcff")][i]).push(Vector3(-0.27 + i * 0.17, 0.1, 0.06), Vector3(-35, [-14, 14, -14][i], 0)).rbox(Vector3(0.18, 0.26, 0.012), 0.004, 1).pop()
				k.paint(M.RED).push(Vector3(-0.1, 0.13, 0.05)).ball(0.02, 5).pop()
			"camera":
				k.paint(M.DARK, 0.4).push(Vector3(-0.05, 0.1, 0)).rbox(Vector3(0.2, 0.13, 0.08), 0.02, 2).pop()
				k.paint(M.SKY, 0.9).push(Vector3(-0.05, 0.1, 0.03), Vector3(90, 0, 0)).cyl(0.045, 0.05, 0.01, 12).pop()
				k.paint(M.RED, 0.6).push(Vector3(0.02, 0.175, 0)).ball(0.018, 6).pop()
			"coin":
				k.paint(M.GOLD, 0.9, 0.4).push(Vector3(0, 0.02, 0), Vector3(90, 0, 0)).cyl(0.075, 0.025, 0.008, 14).pop()
			"ball":
				k.paint(M.CORAL, 0.6).push(Vector3(0, 0.05, 0)).ball(0.075, 12).pop()
			"ticket":
				k.paint(M.SUN, 0.5, 0.2).push(Vector3(0, 0.04, 0), Vector3(0, 0, 14)).rbox(Vector3(0.24, 0.13, 0.02), 0.01, 1).pop()
				k.paint(M.RED, 0.5).push(Vector3(0.06, 0.055, 0), Vector3(0, 0, 14)).rbox(Vector3(0.03, 0.12, 0.024), 0.004, 1).pop()
		o[("toss_" if toss else "held_") + n] = k
	# Hüte
	for h in 3:
		var k := MeshKit.new()
		k.part = Vector2(5, 6)
		match h:
			0:
				for s: float in [-1.0, 1.0]:
					k.paint(M.WHITE).push(Vector3(s * 0.1, 1.2, 0), Vector3(0, 0, -s * 10)).sph(Vector3(0.05, 0.17, 0.035), 9, 7).pop()
					k.paint(M.PINK).push(Vector3(s * 0.102, 1.2, 0.022), Vector3(0, 0, -s * 10)).sph(Vector3(0.028, 0.12, 0.022), 8, 6).pop()
				k.paint(M.PINK).push(Vector3(0, 0.86, 0), Vector3(90, 0, 0)).torus(0.255, 0.022, 20, 6).pop()
			1:
				k.paint(M.LILAC).push(Vector3(0, 1.02, 0)).cyl(0.29, 0.03, 0.01, 18).pop()
				k.push(Vector3(0, 1.03, 0)).cyl(0.18, 0.26, 0.02, 16).pop()
				k.paint(M.SUN).push(Vector3(0, 1.05, 0)).cyl(0.188, 0.06, 0.01, 16).pop()
			2:
				k.paint(M.GOLD).push(Vector3(0, 0.98, 0)).lathe([Vector2(0.19, 0), Vector2(0.21, 0.09), Vector2(0.2, 0.09), Vector2(0.18, 0)], 16).pop()
				for i in 6:
					var a := TAU * i / 6
					k.paint(M.GOLD).push(Vector3(cos(a) * 0.2, 1.05, sin(a) * 0.2)).lathe([Vector2(0.05, 0), Vector2(0, 0.12)], 6).pop()
					k.paint([M.RED, M.SKY][i % 2]).push(Vector3(cos(a) * 0.21, 1.03, sin(a) * 0.21)).ball(0.022, 6).pop()
		o["hat%d" % h] = k
