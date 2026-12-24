class_name ModelsTheme
extends RefCounted
## Themenwelten: Wahrzeichen (3 x 3 Kacheln), je sechs Deko-Teile und die Verkleidung (kit_) für Gebäude.

const M := preload("res://scripts/gfx/models.gd")
const PLANK := Color("b5794a")
const PLANK2 := Color("8a5636")
const SAIL := Color("fff6e4")
const NEON := Color("6ff2ff")
const NIGHT := Color("4a4488")
const METAL := Color("c9d2ea")
const MOSS := Color("6fae4a")
const ROCK := Color("a9a08c")
const ROCK2 := Color("8b826f")
const BLOSSOM := Color("ff9ed2")
const VINE := Color("3f9e4c")


static func add(o: Dictionary) -> void:
	_pirate(o)
	_space(o)
	_jungle(o)
	_fairy(o)


static func _ground(k: MeshKit, c: Color, r := 2.8) -> void:
	k.paint(c, 0.2).lathe([Vector2(r, 0), Vector2(r - 0.08, 0.12), Vector2(r - 0.4, 0.2), Vector2(0, 0.24)], 28)


static func _barrel(k: MeshKit, p: Vector3, s := 1.0, rot := Vector3.ZERO) -> void:
	k.push(p, rot, Vector3.ONE * s).lathe([Vector2(0.2, 0), Vector2(0.27, 0.12), Vector2(0.3, 0.3), Vector2(0.27, 0.48), Vector2(0.2, 0.6), Vector2(0, 0.6)], 14, [PLANK, PLANK2]).pop()
	for y: float in [0.12, 0.46]:
		k.paint(M.STONE.darkened(0.25), 0.7).push(p, rot, Vector3.ONE * s).push(Vector3(0, y, 0)).torus(0.275, 0.022, 16, 6).pop().pop()


## Freundlicher Totenkopf für Flagge und Segel.
static func _skull(k: MeshKit, p: Vector3, s: float) -> void:
	k.paint(M.WHITE, 0.4).push(p).sph(Vector3(0.3, 0.27, 0.06) * s, 16, 8).pop()
	k.push(p + Vector3(0, -0.24, 0) * s).rbox(Vector3(0.3, 0.16, 0.1) * s, 0.03 * s, 1).pop()
	for q: float in [-1.0, 1.0]:
		k.paint(M.DARK, 0.6).push(p + Vector3(q * 0.11, 0.0, 0.05) * s).sph(Vector3(0.065, 0.075, 0.03) * s, 10, 6).pop()
	M.smile(k, p + Vector3(0, -0.17, 0.06) * s, 0.1 * s, 0.014 * s, 0.01)


# --- Piraten ----------------------------------------------------------------------------

static func _pirate(o: Dictionary) -> void:
	# gestrandetes Schiff
	var k := MeshKit.new()
	_ground(k, Color("f3dba6"), 2.9)
	k.push(Vector3(0, 0.1, 0), Vector3(0, 0, 5))
	var sec := []
	for i in 9:
		var t := i / 8.0
		sec.push_back([-2.3 + t * 4.6, 0.95 * pow(sin(PI * clampf(t * 0.86 + 0.12, 0, 1)), 0.55), 0.35 + 0.9 * pow(absf(t - 0.45) * 1.9, 2.0)])
	for row in 5:
		var y0 := row * 0.26
		for i in 8:
			var a: Array = sec[i]
			var b: Array = sec[i + 1]
			var w0 := 0.55 + row * 0.115
			for s: float in [-1.0, 1.0]:
				k.paint(PLANK if (row + i) % 2 == 0 else PLANK2, 0.3).rod(Vector3(a[0], 0.2 + y0 + a[2] * 0.35, s * a[1] * w0), Vector3(b[0], 0.2 + y0 + b[2] * 0.35, s * b[1] * w0), 0.145, 6)
	k.paint(PLANK, 0.3).push(Vector3(0.1, 1.42, 0)).rbox(Vector3(3.6, 0.12, 1.5), 0.05, 1).pop()
	k.paint(PLANK2, 0.3).push(Vector3(-1.75, 1.95, 0)).rbox(Vector3(1.1, 0.95, 1.5), 0.1, 2).pop()
	k.paint(M.RED, 0.4).push(Vector3(-1.75, 2.48, 0)).rbox(Vector3(1.3, 0.12, 1.7), 0.05, 1).pop()
	for z: float in [-0.42, 0.42]:
		k.paint(M.BULB, 0.7, 1.0).push(Vector3(-2.31, 1.95, z)).sph(Vector3(0.05, 0.2, 0.17), 10, 6).pop()
	for i in 3:
		k.paint(M.DARK, 0.5).push(Vector3(-0.5 + i * 0.75, 1.02, 0.94), Vector3(90, 0, 0)).cyl(0.13, 0.3, 0.03, 12).pop()
		k.paint(M.GOLD, 0.7).push(Vector3(-0.5 + i * 0.75, 1.02, 0.86), Vector3(90, 0, 0)).torus(0.17, 0.035, 14, 6).pop()
	k.paint(PLANK2, 0.3).rod(Vector3(0.45, 1.4, 0), Vector3(0.45, 6.6, 0), 0.12, 10)
	k.rod(Vector3(0.45, 5.1, -1.5), Vector3(0.45, 5.1, 1.5), 0.07, 8)
	k.rod(Vector3(0.45, 3.0, -1.7), Vector3(0.45, 3.0, 1.7), 0.07, 8)
	k.rod(Vector3(2.2, 1.7, 0), Vector3(3.3, 2.5, 0), 0.08, 8)
	k.paint(PLANK, 0.3).push(Vector3(0.45, 5.6, 0)).lathe([Vector2(0.3, 0), Vector2(0.45, 0.45), Vector2(0.38, 0.45), Vector2(0.25, 0.08)], 14).pop()
	# Segel, leicht gebläht
	for i in 7:
		var z := -1.35 + i * 0.45
		var pts := []
		for j in 6:
			var v := j / 5.0
			pts.push_back(Vector3(0.52 + sin(v * PI) * 0.45, 3.05 + v * 2.0, z))
		k.paint(SAIL if i % 2 == 0 else M.CORAL, 0.2).tube(pts, 0.235, 6)
	k.push(Vector3(1.22, 4.1, 0), Vector3(0, 90, 0))
	_skull(k, Vector3.ZERO, 1.7)
	k.pop()
	k.pop()
	_barrel(k, Vector3(1.9, 0.2, 1.75))
	_barrel(k, Vector3(1.3, 0.2, 2.1), 0.85)
	for i in 5:
		k.paint(M.GOLD, 0.9, 0.25).push(Vector3(-1.2 + i * 0.22, 0.27, 2.0 + (i % 2) * 0.2), Vector3(20 * i, 0, 10)).cyl(0.12, 0.05, 0.015, 12).pop()
	o["mark_pirate"] = k
	k = MeshKit.new()
	var flag := []
	for i in 7:
		flag.push_back(Vector3(0, 0, i * 0.24))
	for r in 5:
		var pts := []
		for q: Vector3 in flag:
			pts.push_back(q + Vector3(sin(q.z * 4.0) * 0.09, r * 0.2 - 0.4, 0))
		k.paint(M.DARK, 0.3).tube(pts, 0.105, 6)
	k.push(Vector3(0.12, 0, 0.75), Vector3(0, 90, 0))
	_skull(k, Vector3.ZERO, 0.95)
	k.pop()
	k.push(Vector3(-0.12, 0, 0.75), Vector3(0, -90, 0))
	_skull(k, Vector3.ZERO, 0.95)
	k.pop()
	o["mark_pirate_a"] = k

	k = MeshKit.new()
	_barrel(k, Vector3(-0.32, 0, 0.1))
	_barrel(k, Vector3(0.32, 0, 0.1))
	_barrel(k, Vector3(0.0, 0.58, 0.08))
	k.paint(M.WOOD2, 0.2).push(Vector3(0.05, 0.03, -0.45)).rbox(Vector3(1.2, 0.06, 0.4), 0.02, 1).pop()
	o["deco_barrels"] = k
	k = MeshKit.new()
	k.paint(PLANK, 0.35).push(Vector3(0, 0.27, 0)).rbox(Vector3(1.1, 0.54, 0.7), 0.06, 2).pop()
	for x: float in [-0.45, 0.0, 0.45]:
		k.paint(M.GOLD, 0.8).push(Vector3(x, 0.28, 0)).rbox(Vector3(0.09, 0.58, 0.75), 0.02, 1).pop()
	k.push(Vector3(0, 0.56, -0.34), Vector3(-62, 0, 0))
	k.paint(PLANK2, 0.35).push(Vector3(0, 0.1, 0.35)).rbox(Vector3(1.1, 0.22, 0.7), 0.09, 2).pop()
	k.pop()
	for i in 14:
		var a := i * 2.4
		k.paint(M.GOLD, 0.95, 0.35).push(Vector3(cos(a) * 0.36 * sqrt(i / 14.0) * 1.2, 0.58 + (14 - i) * 0.012, sin(a) * 0.22 * sqrt(i / 14.0)), Vector3(i * 37, 0, i * 23)).cyl(0.1, 0.04, 0.01, 10).pop()
	for e: Array in [[0.2, 0.72, 0.08, M.RED], [-0.22, 0.7, 0.02, M.SKY]]:
		k.paint(e[3], 0.95, 0.3).push(Vector3(e[0], e[1], e[2])).ball(0.09, 8).pop()
	o["deco_chest"] = k
	k = MeshKit.new()
	k.push(Vector3(0, 0.42, 0), Vector3(-14, 0, 0))
	k.paint(M.DARK, 0.7).push(Vector3(0, 0, -0.4), Vector3(90, 0, 0)).lathe([Vector2(0, 0), Vector2(0.2, 0.0), Vector2(0.25, 0.12), Vector2(0.18, 0.95), Vector2(0.23, 1.0), Vector2(0.23, 1.1), Vector2(0.13, 1.1), Vector2(0.12, 0.9)], 16).pop()
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.RED, 0.4).push(Vector3(s * 0.33, 0.28, -0.05), Vector3(0, 0, 90)).torus(0.24, 0.05, 18, 8).pop()
		for i in 3:
			k.paint(M.GOLD, 0.6).push(Vector3(s * 0.33, 0.28, -0.05), Vector3(i * 60, 0, 0)).rbox(Vector3(0.05, 0.48, 0.05), 0.01, 1).pop()
	for i in 3:
		k.paint(M.DARK, 0.7).push(Vector3(0.62, 0.12, -0.3 + i * 0.25)).ball(0.12, 10).pop()
	o["deco_cannon"] = k
	k = MeshKit.new()
	k.paint(PLANK2, 0.3).rod(Vector3(0, 0, 0), Vector3(0, 1.35, 0), 0.07, 8)
	k.rod(Vector3(-0.4, 1.35, 0), Vector3(0.4, 1.35, 0), 0.05, 8)
	k.paint(PLANK, 0.3).cyl(0.34, 0.12, 0.03, 14)
	k.paint(M.RED, 0.4).push(Vector3(0, 1.75, 0), Vector3(-12, 0, 0)).sph(Vector3(0.22, 0.34, 0.22), 14, 10).pop()
	k.push(Vector3(0, 2.12, 0.07)).ball(0.2, 14).pop()
	k.paint(M.SUN, 0.5).push(Vector3(0, 1.72, 0.12)).sph(Vector3(0.14, 0.22, 0.13), 10, 8).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.BLUE, 0.4).push(Vector3(s * 0.22, 1.72, -0.06), Vector3(-15, 0, s * 12)).sph(Vector3(0.06, 0.28, 0.16), 10, 8).pop()
		M.eye(k, Vector3(s * 0.1, 2.17, 0.22), 0.055)
	k.paint(M.ORANGE, 0.5).push(Vector3(0, 2.08, 0.28), Vector3(20, 0, 0)).sph(Vector3(0.06, 0.09, 0.1), 10, 6).pop()
	k.paint(M.LEAF2, 0.4).push(Vector3(0, 1.32, -0.2), Vector3(20, 0, 0)).sph(Vector3(0.09, 0.32, 0.05), 8, 6).pop()
	o["deco_parrot"] = k
	k = MeshKit.new()
	k.push(Vector3(0, 0.1, 0), Vector3(-10, 25, 14))
	k.paint(M.STONE.darkened(0.15), 0.8).rod(Vector3(0, 0.2, 0), Vector3(0, 1.7, 0), 0.09, 10)
	k.rod(Vector3(-0.42, 1.45, 0), Vector3(0.42, 1.45, 0), 0.07, 8)
	var hook := []
	for i in 11:
		var a := PI * i / 10.0
		hook.push_back(Vector3(-cos(a) * 0.62, 0.62 - sin(a) * 0.52, 0))
	k.tube(hook, 0.09, 8)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.62, 0.72, 0), Vector3(0, 0, s * 12)).lathe([Vector2(0.17, 0), Vector2(0, 0.28)], 8).pop()
	k.push(Vector3(0, 1.88, 0), Vector3(90, 0, 0)).torus(0.17, 0.05, 16, 8).pop()
	k.pop()
	var rope := []
	for i in 22:
		var a := i * 0.62
		rope.push_back(Vector3(cos(a) * (0.42 + i * 0.008), 0.06 + (i % 11) * 0.012, sin(a) * 0.42 + 0.1))
	k.paint(Color("e8cf98"), 0.2).tube(rope, 0.05, 6)
	o["deco_anchor"] = k
	k = MeshKit.new()
	k.paint(PLANK2, 0.3).rod(Vector3(0, 0, 0), Vector3(0, 3.2, 0), 0.07, 8)
	k.paint(M.GOLD, 0.8).push(Vector3(0, 3.25, 0)).ball(0.12, 10).pop()
	for r in 5:
		var pts := []
		for i in 6:
			pts.push_back(Vector3(0.08 + i * 0.22, 2.2 + r * 0.19, sin(i * 1.1) * 0.08))
		k.paint(M.DARK, 0.3).tube(pts, 0.1, 6)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0.65, 2.62, s * 0.1), Vector3(0, 0.0 if s > 0.0 else 180.0, 0))
		_skull(k, Vector3.ZERO, 0.95)
		k.pop()
	k.paint(ROCK, 0.2).push(Vector3(0, 0.08, 0)).sph(Vector3(0.4, 0.18, 0.36), 10, 5).pop()
	o["deco_skullflag"] = k
	# Verkleidung: Fass, Tau und kleine Flagge
	k = MeshKit.new()
	_barrel(k, Vector3.ZERO, 0.95)
	k.paint(PLANK2, 0.3).rod(Vector3(0.18, 0.4, -0.1), Vector3(0.3, 2.1, -0.16), 0.045, 6)
	k.paint(M.DARK, 0.3).push(Vector3(0.52, 1.8, -0.16)).prism(PackedVector2Array([Vector2(-0.24, 0.24), Vector2(0.42, 0.0), Vector2(-0.24, -0.24)]), 0.05).pop()
	k.push(Vector3(0.44, 1.8, -0.12))
	_skull(k, Vector3.ZERO, 0.42)
	k.pop()
	o["kit_pirate"] = k


# --- Weltall --------------------------------------------------------------------------------

static func _alien(k: MeshKit, p: Vector3, s: float, c: Color) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(c, 0.5).push(Vector3(0, 0.3, 0)).sph(Vector3(0.26, 0.34, 0.22), 14, 10).pop()
	k.push(Vector3(0, 0.82, 0)).sph(Vector3(0.36, 0.32, 0.3), 16, 12).pop()
	for q: float in [-1.0, 1.0]:
		k.tube([Vector3(q * 0.12, 1.06, 0), Vector3(q * 0.2, 1.3, 0)], [0.03, 0.025], 6)
		k.paint(NEON, 0.7, 1.0).push(Vector3(q * 0.21, 1.36, 0)).ball(0.075, 10).pop()
		k.paint(c, 0.5).tube([Vector3(q * 0.22, 0.42, 0.02), Vector3(q * 0.4, 0.52, 0.12), Vector3(q * 0.46, 0.72, 0.14)], [0.06, 0.055, 0.06], 6)
		k.push(Vector3(q * 0.13, 0.04, 0.06)).sph(Vector3(0.11, 0.06, 0.15), 10, 5).pop()
	M.eye(k, Vector3(0, 0.88, 0.24), 0.14)
	M.smile(k, Vector3(0, 0.66, 0.28), 0.1, 0.017, 0.03)
	k.pop()


static func _space(o: Dictionary) -> void:
	var k := MeshKit.new()
	_ground(k, Color("8f8ac4"), 2.9)
	for i in 5:
		var a := i * 1.4 + 0.4
		k.paint(Color("7771b0"), 0.2).push(Vector3(cos(a) * 2.2, 0.18, sin(a) * 2.2)).torus(0.26 + (i % 2) * 0.1, 0.07, 14, 6).pop()
	k.paint(METAL, 0.6).push(Vector3(0, 0.2, 0)).cyl(1.45, 0.3, 0.06, 28).pop()
	for i in 12:
		k.paint(NEON if i % 2 == 0 else BLOSSOM, 0.7, 1.0).push(Vector3(cos(TAU * i / 12.0) * 1.3, 0.53, sin(TAU * i / 12.0) * 1.3)).ball(0.08, 8).pop()
	# Rakete
	k.push(Vector3(0, 1.2, 0)).lathe([Vector2(0.35, 0), Vector2(0.72, 0.5), Vector2(0.92, 1.6), Vector2(0.88, 2.8), Vector2(0.66, 3.9), Vector2(0.0, 5.2)], 28, [M.WHITE]).pop()
	k.paint(M.CORAL, 0.6).push(Vector3(0, 5.05, 0)).lathe([Vector2(0.69, 0), Vector2(0.45, 0.72), Vector2(0.0, 1.5)], 24).pop()
	k.push(Vector3(0, 1.62, 0)).lathe([Vector2(0.75, 0), Vector2(0.86, 0.3), Vector2(0.88, 0.3), Vector2(0.77, 0)], 24).pop()
	k.paint(M.GOLD, 0.8).push(Vector3(0, 6.55, 0)).ball(0.13, 10).pop()
	k.paint(METAL.darkened(0.25), 0.7).push(Vector3(0, 0.75, 0)).lathe([Vector2(0.6, 0), Vector2(0.38, 0.5)], 20).pop()
	for y: float in [2.75, 3.95]:
		k.paint(M.GOLD, 0.8).push(Vector3(0, y, 0.82 if y < 3.0 else 0.72), Vector3(90, 0, 0)).torus(0.3, 0.07, 20, 8).pop()
		k.paint(NEON, 0.9, 0.9).push(Vector3(0, y, 0.82 if y < 3.0 else 0.72)).sph(Vector3(0.27, 0.27, 0.08), 16, 8).pop()
	for i in 4:
		k.push(Vector3.ZERO, Vector3(0, 45 + i * 90, 0))
		k.paint(M.CORAL, 0.6).push(Vector3(0.98, 1.55, 0)).prism(PackedVector2Array([Vector2(-0.3, 1.2), Vector2(0.35, 0.1), Vector2(0.55, -1.1), Vector2(0.15, -1.05), Vector2(-0.3, -0.35)]), 0.16).pop()
		k.pop()
	# Startturm
	for i in 6:
		k.paint(M.SUN if i % 2 == 0 else METAL, 0.6)
		k.push(Vector3(-1.95, 0.6 + i * 0.85, -0.3)).rbox(Vector3(0.5, 0.12, 0.5), 0.03, 1).pop()
		for x: float in [-0.2, 0.2]:
			for z: float in [-0.2, 0.2]:
				k.push(Vector3(-1.95 + x, 0.2 + i * 0.85, -0.3 + z)).cyl(0.045, 0.85, 0.005, 6).pop()
	k.paint(METAL, 0.6).rod(Vector3(-1.75, 4.2, -0.3), Vector3(-0.8, 4.2, -0.1), 0.07, 8)
	_alien(k, Vector3(1.75, 0.2, 1.7), 1.0, Color("8fe36a"))
	o["mark_space"] = k
	k = MeshKit.new()
	for i in 26:
		var a := TAU * i / 26.0
		k.paint([NEON, BLOSSOM, M.SUN][i % 3], 0.7, 1.0).push(Vector3(cos(a) * 1.75, sin(a * 2.0) * 0.12, sin(a) * 1.75)).ball(0.085 if i % 2 == 0 else 0.055, 8).pop()
	k.paint(M.LILAC, 0.6).push(Vector3(1.75, 0, 0)).ball(0.3, 14).pop()
	k.paint(M.SUN, 0.6).push(Vector3(1.75, 0, 0), Vector3(20, 0, 15)).torus(0.44, 0.05, 20, 6).pop()
	o["mark_space_a"] = k

	k = MeshKit.new()
	k.paint(METAL, 0.6).cyl(0.42, 0.14, 0.04, 16)
	k.push(Vector3(0, 0.42, 0)).lathe([Vector2(0.18, 0), Vector2(0.34, 0.3), Vector2(0.36, 0.9), Vector2(0.22, 1.35), Vector2(0, 1.8)], 18, [M.SKY]).pop()
	k.paint(M.CORAL, 0.6).push(Vector3(0, 1.72, 0)).lathe([Vector2(0.24, 0), Vector2(0, 0.55)], 16).pop()
	k.paint(NEON, 0.9, 0.9).push(Vector3(0, 1.25, 0.33)).sph(Vector3(0.14, 0.14, 0.05), 12, 6).pop()
	for i in 3:
		k.push(Vector3.ZERO, Vector3(0, 30 + i * 120, 0))
		k.paint(M.CORAL, 0.6).push(Vector3(0.42, 0.5, 0)).prism(PackedVector2Array([Vector2(-0.14, 0.45), Vector2(0.18, -0.02), Vector2(0.2, -0.4), Vector2(-0.14, -0.12)]), 0.09).pop()
		k.pop()
	o["deco_rocket"] = k
	k = MeshKit.new()
	k.paint(NEON, 0.6, 0.7).push(Vector3(0, 0.02, 0)).lathe([Vector2(0.62, 0), Vector2(0.18, 1.35)], 16).pop()
	k.paint(METAL, 0.8).push(Vector3(0, 1.6, 0)).sph(Vector3(0.8, 0.2, 0.8), 24, 8).pop()
	k.paint(M.LILAC, 0.7).push(Vector3(0, 1.62, 0)).torus(0.78, 0.07, 26, 8).pop()
	for i in 8:
		k.paint(M.SUN, 0.7, 1.0).push(Vector3(cos(TAU * i / 8.0) * 0.6, 1.5, sin(TAU * i / 8.0) * 0.6)).ball(0.07, 8).pop()
	k.paint(Color("bff3ff"), 0.95, 0.2).push(Vector3(0, 1.7, 0)).sph(Vector3(0.38, 0.4, 0.38), 16, 10).pop()
	o["deco_ufo"] = k
	k = MeshKit.new()
	_alien(k, Vector3.ZERO, 1.25, Color("8fe36a"))
	o["deco_alien"] = k
	k = MeshKit.new()
	k.paint(METAL, 0.6).cyl(0.4, 0.12, 0.04, 16)
	k.rod(Vector3(0, 0.1, 0), Vector3(0, 0.9, 0), 0.06, 8)
	k.push(Vector3(0, 1.5, 0), Vector3(0, 0, 18))
	k.lathe([Vector2(0, -0.55), Vector2(0.4, -0.4), Vector2(0.56, 0.0), Vector2(0.4, 0.4), Vector2(0, 0.55)], 22, [M.ORANGE])
	k.paint(M.SUN, 0.6, 0.15).torus(0.86, 0.08, 30, 6)
	k.paint(BLOSSOM, 0.6, 0.15).torus(1.02, 0.05, 30, 6)
	k.pop()
	o["deco_planet"] = k
	k = MeshKit.new()
	k.paint(METAL, 0.6).cyl(0.36, 0.5, 0.05, 14)
	k.paint(M.CORAL, 0.6).push(Vector3(0, 0.5, 0)).ball(0.17, 12).pop()
	k.push(Vector3(0, 1.05, 0.05), Vector3(48, 0, 0))
	k.paint(M.WHITE, 0.6).lathe([Vector2(0, 0), Vector2(0.45, 0.1), Vector2(0.78, 0.36), Vector2(0.82, 0.36), Vector2(0.48, 0.04), Vector2(0, -0.08)], 24)
	k.paint(METAL, 0.6).rod(Vector3(0, 0, 0), Vector3(0, 0.62, 0), 0.035, 6)
	k.paint(M.RED, 0.7, 1.0).push(Vector3(0, 0.66, 0)).ball(0.08, 10).pop()
	k.pop()
	o["deco_dish"] = k
	k = MeshKit.new()
	k.paint(Color("8f8ac4"), 0.2).push(Vector3(0, 0.05, 0)).sph(Vector3(0.6, 0.2, 0.55), 12, 5).pop()
	for e: Array in [[0, 0, 0, 1.5, NEON], [0.3, 0.1, 22, 0.95, BLOSSOM], [-0.32, 0.05, -24, 1.05, M.LILAC], [0.05, 0.34, -8, 0.7, M.SUN]]:
		k.paint(e[4], 0.95, 0.75).push(Vector3(e[0], 0.05, e[1]), Vector3(0, 20, -e[2])).lathe([Vector2(0.13, 0), Vector2(0.19, e[3] * 0.7), Vector2(0, e[3])], 6).pop()
	o["deco_crystal"] = k
	k = MeshKit.new()
	k.paint(METAL, 0.6).cyl(0.26, 0.16, 0.04, 12)
	k.rod(Vector3(0, 0.1, 0), Vector3(0, 1.6, 0), 0.05, 8)
	k.paint(M.LILAC, 0.6).push(Vector3(0, 0.75, 0)).torus(0.16, 0.05, 14, 6).pop()
	k.paint(NEON, 0.8, 1.0).push(Vector3(0, 1.78, 0)).ball(0.22, 14).pop()
	k.paint(M.SUN, 0.6).push(Vector3(0, 1.78, 0), Vector3(20, 0, 20)).torus(0.34, 0.035, 20, 6).pop()
	o["kit_space"] = k


# --- Dschungel ---------------------------------------------------------------------------------

static func _leaf(k: MeshKit, p: Vector3, yaw: float, len: float, c: Color) -> void:
	k.push(p, Vector3(0, yaw, 0))
	k.paint(c, 0.35).tube([Vector3.ZERO, Vector3(0, len * 0.42, len * 0.3), Vector3(0, len * 0.5, len * 0.68), Vector3(0, len * 0.22, len)], [0.05, len * 0.15, len * 0.13, 0.02], 6)
	k.pop()


static func _torch(k: MeshKit, p: Vector3, h: float) -> void:
	k.paint(PLANK2, 0.3).push(p).lathe([Vector2(0.09, 0), Vector2(0.08, h), Vector2(0.17, h + 0.2), Vector2(0.0, h + 0.2)], 10).pop()
	k.paint(M.ORANGE, 0.5, 1.0).push(p + Vector3(0, h + 0.36, 0)).sph(Vector3(0.14, 0.24, 0.14), 10, 8).pop()
	k.paint(M.SUN, 0.5, 1.0).push(p + Vector3(0, h + 0.32, 0.05)).sph(Vector3(0.08, 0.15, 0.1), 8, 6).pop()


static func _face(k: MeshKit, p: Vector3, s: float) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	for q: float in [-1.0, 1.0]:
		k.paint(ROCK2, 0.2).push(Vector3(q * 0.26, 0.2, 0.0)).rbox(Vector3(0.34, 0.12, 0.2), 0.04, 1).pop()
		k.paint(M.BULB, 0.6, 0.8).push(Vector3(q * 0.26, 0.04, 0.02)).sph(Vector3(0.12, 0.09, 0.06), 10, 6).pop()
	k.paint(ROCK, 0.2).push(Vector3(0, -0.12, 0.08)).rbox(Vector3(0.2, 0.42, 0.22), 0.07, 1).pop()
	k.paint(M.DARK, 0.3).push(Vector3(0, -0.46, 0.0)).rbox(Vector3(0.62, 0.2, 0.08), 0.06, 1).pop()
	for i in 4:
		k.paint(M.CREAM, 0.3).push(Vector3(-0.21 + i * 0.14, -0.42, 0.05)).rbox(Vector3(0.1, 0.1, 0.04), 0.02, 1).pop()
	k.pop()


static func _jungle(o: Dictionary) -> void:
	var k := MeshKit.new()
	_ground(k, MOSS, 2.9)
	for i in 5:
		var w := 4.2 - i * 0.72
		k.paint(ROCK if i % 2 == 0 else ROCK2, 0.15).push(Vector3(0, 0.5 + i * 0.72, -0.25)).rbox(Vector3(w, 0.72, w), 0.1, 2).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(MOSS, 0.2).push(Vector3(s * (w * 0.5 - 0.35), 0.9 + i * 0.72, -0.25 + w * 0.5 - 0.2)).sph(Vector3(0.38, 0.09, 0.26), 10, 5).pop()
	for i in 9:
		k.paint(ROCK.lightened(0.12), 0.15).push(Vector3(0, 0.25 + i * 0.4, 1.98 - i * 0.215)).rbox(Vector3(1.0, 0.42, 0.42), 0.04, 1).pop()
	k.paint(ROCK2, 0.15).push(Vector3(0, 4.55, -0.25)).rbox(Vector3(1.5, 1.2, 1.4), 0.12, 2).pop()
	_face(k, Vector3(0, 4.62, 0.5), 1.05)
	k.paint(M.GOLD, 0.8, 0.2).push(Vector3(0, 5.2, -0.25)).lathe([Vector2(1.0, 0), Vector2(1.0, 0.14), Vector2(0.35, 0.5), Vector2(0, 0.95)], 4).pop()
	# Wasserfall
	var fall := []
	for i in 6:
		fall.push_back(Vector3(1.15 + i * 0.16, 3.6 - i * 0.68, 0.35 + i * 0.33))
	k.paint(Color("6fd6ff"), 0.9, 0.12).tube(fall, [0.24, 0.27, 0.27, 0.3, 0.33, 0.36], 8)
	k.paint(Color("d8f6ff"), 0.7, 0.2).tube(fall.map(func(p: Vector3) -> Vector3: return p + Vector3(0.05, 0.1, 0.14)), 0.11, 6)
	k.paint(Color("6fd6ff"), 0.95, 0.1).push(Vector3(1.95, 0.2, 2.0)).sph(Vector3(0.8, 0.1, 0.62), 18, 5).pop()
	for i in 6:
		k.paint(M.WHITE, 0.4).push(Vector3(1.95 + cos(i * 1.05) * 0.42, 0.3, 2.0 + sin(i * 1.05) * 0.3)).ball(0.12, 8).pop()
	_torch(k, Vector3(-1.0, 0.2, 2.2), 1.2)
	_torch(k, Vector3(0.95, 0.2, 2.35), 1.2)
	for i in 14:
		var a := i * 2.4
		_leaf(k, Vector3(cos(a) * 2.35, 0.15, sin(a) * 2.35), rad_to_deg(-a) + 90.0 + i * 13.0, 0.95 + (i % 3) * 0.2, VINE if i % 2 == 0 else M.LEAF)
	for s: float in [-1.0, 1.0]:
		var pts := []
		for i in 9:
			pts.push_back(Vector3(s * (0.72 + i * 0.17), 4.4 - i * 0.48, 0.55 + i * 0.12 + sin(i * 2.0) * 0.08))
		k.paint(VINE, 0.3).tube(pts, 0.065, 6)
		for i in 6:
			k.paint(M.LEAF if i % 2 == 0 else BLOSSOM, 0.35).push(pts[i + 1]).sph(Vector3(0.15, 0.09, 0.12), 8, 5).pop()
	o["mark_jungle"] = k
	k = MeshKit.new()
	for i in 4:
		var a := TAU * i / 4.0
		var c: Color = [M.RED, M.BLUE, M.SUN, M.LEAF2][i]
		k.push(Vector3(cos(a) * 2.2, sin(a * 2.0) * 0.4, sin(a) * 2.2), Vector3(0, -rad_to_deg(a), 0))
		k.paint(c, 0.4).sph(Vector3(0.13, 0.12, 0.27), 10, 8)
		k.push(Vector3(0, 0.08, 0.26)).ball(0.13, 10).pop()
		k.paint(M.ORANGE, 0.5).push(Vector3(0, 0.05, 0.4)).sph(Vector3(0.05, 0.05, 0.08), 8, 5).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(c.lightened(0.2), 0.4).push(Vector3(s * 0.33, 0.08, 0), Vector3(0, s * 14, s * 16)).sph(Vector3(0.3, 0.035, 0.15), 10, 5).pop()
		k.pop()
	o["mark_jungle_a"] = k

	k = MeshKit.new()
	_torch(k, Vector3.ZERO, 1.7)
	k.paint(ROCK, 0.2).push(Vector3(0, 0.05, 0)).sph(Vector3(0.34, 0.15, 0.34), 10, 5).pop()
	k.push(Vector3(0, 1.2, 0.12), Vector3.ZERO, Vector3.ONE * 0.42)
	k.paint(PLANK, 0.3).push(Vector3(0, 0, -0.12)).rbox(Vector3(0.85, 1.35, 0.2), 0.12, 2).pop()
	_face(k, Vector3(0, 0.1, 0.02), 1.0)
	k.pop()
	o["deco_torch"] = k
	k = MeshKit.new()
	k.paint(ROCK, 0.15).push(Vector3(0, 0.9, 0)).rbox(Vector3(1.15, 1.8, 1.0), 0.24, 3).pop()
	k.paint(ROCK2, 0.15).push(Vector3(0, 1.85, 0)).rbox(Vector3(0.8, 0.25, 0.75), 0.08, 1).pop()
	_face(k, Vector3(0, 1.15, 0.5), 1.0)
	k.paint(MOSS, 0.2).push(Vector3(-0.3, 1.86, 0.2)).sph(Vector3(0.42, 0.14, 0.36), 10, 5).pop()
	_leaf(k, Vector3(0.5, 0.05, 0.45), 60, 0.6, M.LEAF)
	_leaf(k, Vector3(-0.55, 0.05, 0.4), -40, 0.6, VINE)
	o["deco_idol"] = k
	k = MeshKit.new()
	k.paint(VINE, 0.3).tube([Vector3.ZERO, Vector3(0.1, 0.7, 0), Vector3(0, 1.4, 0.05)], [0.1, 0.08, 0.07], 8)
	for i in 6:
		var a := TAU * i / 6.0
		k.paint(M.RED if i % 2 == 0 else M.CORAL, 0.35).push(Vector3(cos(a) * 0.42, 1.52, 0.05 + sin(a) * 0.42), Vector3(rad_to_deg(sin(a)) * 0.35, 0, -rad_to_deg(cos(a)) * 0.35)).sph(Vector3(0.36, 0.1, 0.36), 12, 6).pop()
	k.paint(M.SUN, 0.4, 0.2).push(Vector3(0, 1.6, 0.05)).sph(Vector3(0.24, 0.2, 0.24), 12, 8).pop()
	for i in 5:
		_leaf(k, Vector3(0, 0.02, 0), i * 72, 0.75, M.LEAF if i % 2 == 0 else VINE)
	o["deco_bloom"] = k
	k = MeshKit.new()
	for i in 9:
		_leaf(k, Vector3(0, 0.02, 0), i * 40, 1.0 if i % 2 == 0 else 0.75, [M.LEAF, VINE, M.LEAF2][i % 3])
	for i in 3:
		k.paint(BLOSSOM, 0.4).push(Vector3(cos(i * 2.1) * 0.3, 0.62, sin(i * 2.1) * 0.3)).ball(0.1, 8).pop()
	o["deco_fern"] = k
	k = MeshKit.new()
	k.paint(M.WOOD2, 0.2).tube([Vector3(0, 0, 0), Vector3(0.12, 1.1, 0), Vector3(0, 2.2, 0)], [0.17, 0.13, 0.1], 8)
	for i in 6:
		_leaf(k, Vector3(0, 2.15, 0), i * 60, 0.9, M.LEAF if i % 2 == 0 else VINE)
	var fur := Color("9a6240")
	k.push(Vector3(0.1, 1.2, 0.22))
	k.paint(fur, 0.3).sph(Vector3(0.2, 0.26, 0.17), 12, 8)
	k.push(Vector3(0, 0.4, 0.05)).ball(0.21, 14).pop()
	k.paint(Color("f2cfa4"), 0.3).push(Vector3(0, 0.36, 0.17)).sph(Vector3(0.15, 0.12, 0.1), 10, 6).pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.21, 0.44, 0.03)).ball(0.08, 8).pop()
		M.eye(k, Vector3(s * 0.075, 0.47, 0.2), 0.045)
		k.paint(fur, 0.3).tube([Vector3(s * 0.16, 0.12, 0), Vector3(s * 0.32, 0.2, -0.1), Vector3(s * 0.16, 0.3, -0.3)], 0.055, 6)
		k.paint(Color("f2cfa4"), 0.3)
	M.smile(k, Vector3(0, 0.3, 0.265), 0.06, 0.011, 0.01)
	k.paint(fur, 0.3).tube([Vector3(0, -0.2, -0.1), Vector3(0.25, -0.4, 0), Vector3(0.42, -0.2, 0.05), Vector3(0.36, 0.0, 0.05)], [0.045, 0.04, 0.035, 0.03], 6)
	k.pop()
	o["deco_monkey"] = k
	k = MeshKit.new()
	for i in 6:
		var a := i * 1.1
		var h := 1.6 + (i % 3) * 0.55
		var p := Vector3(cos(a) * 0.36, 0, sin(a) * 0.32)
		for j in 5:
			k.paint(Color("8fc95a") if j % 2 == 0 else Color("7ab84a"), 0.4).push(p + Vector3(0, h * j / 5.0, 0)).cyl(0.085, h / 5.0, 0.02, 8).pop()
		for j in 3:
			_leaf(k, p + Vector3(0, h * (0.62 + j * 0.17), 0), i * 50 + j * 120, 0.42, M.LEAF)
	o["deco_bamboo"] = k
	k = MeshKit.new()
	k.paint(ROCK, 0.15).push(Vector3(0, 0.25, 0)).rbox(Vector3(0.5, 0.5, 0.5), 0.09, 2).pop()
	k.paint(ROCK2, 0.15).push(Vector3(0, 0.72, 0)).rbox(Vector3(0.4, 0.45, 0.4), 0.08, 2).pop()
	_torch(k, Vector3(0, 0.9, 0), 0.35)
	for i in 5:
		_leaf(k, Vector3(cos(i * 1.26) * 0.2, 0.02, sin(i * 1.26) * 0.2), i * 72, 0.6, M.LEAF if i % 2 == 0 else VINE)
	o["kit_jungle"] = k


# --- Märchen -----------------------------------------------------------------------------------------

static func _tower(k: MeshKit, p: Vector3, r: float, h: float, roof: Color) -> void:
	k.push(p)
	k.lathe([Vector2(r, 0), Vector2(r * 0.94, h), Vector2(r * 1.15, h + 0.08), Vector2(r * 1.15, h + 0.22)], 16, [Color("fff0fa")])
	k.paint(roof, 0.5).push(Vector3(0, h + 0.2, 0)).lathe([Vector2(r * 1.35, 0), Vector2(r * 0.6, r * 1.7), Vector2(0, r * 3.1)], 16).pop()
	k.paint(M.GOLD, 0.8, 0.3).push(Vector3(0, h + 0.2 + r * 3.1, 0)).ball(r * 0.22, 8).pop()
	k.paint(M.BULB, 0.6, 1.0).push(Vector3(0, h * 0.62, r * 0.93)).sph(Vector3(r * 0.24, r * 0.36, 0.04), 10, 6).pop()
	k.pop()


static func _fairy(o: Dictionary) -> void:
	# Bohnenranke mit Wolkenschloss
	var k := MeshKit.new()
	_ground(k, Color("b7e58a"), 2.9)
	for s in 2:
		var pts := []
		var rad := []
		for i in 19:
			var a := i * 0.62 + s * PI
			var r := 0.62 - i * 0.012
			pts.push_back(Vector3(cos(a) * r, 0.1 + i * 0.31, sin(a) * r))
			rad.push_back(0.34 - i * 0.012)
		k.paint(VINE if s == 0 else M.LEAF, 0.35).tube(pts, rad, 8)
		for i in 8:
			var q: Vector3 = pts[2 + i * 2]
			_leaf(k, q, i * 97 + s * 40, 1.0 - i * 0.05, M.LEAF if i % 2 == 0 else M.LEAF2)
	for e: Array in [[0, 5.9, 0, 1.5], [1.15, 5.75, 0.2, 1.0], [-1.2, 5.8, 0.1, 1.05], [0.35, 5.7, 1.0, 1.0], [-0.4, 5.75, -1.0, 1.05]]:
		k.paint(M.WHITE, 0.3, 0.12).push(Vector3(e[0], e[1], e[2])).sph(Vector3(e[3], e[3] * 0.5, e[3]), 18, 10).pop()
	_tower(k, Vector3(0, 6.3, 0), 0.5, 1.1, M.LILAC)
	_tower(k, Vector3(-0.8, 6.2, 0.2), 0.32, 0.7, BLOSSOM)
	_tower(k, Vector3(0.82, 6.2, 0.15), 0.32, 0.8, M.SKY)
	k.paint(M.CORAL, 0.4).push(Vector3(0, 6.55, 0.5)).sph(Vector3(0.18, 0.28, 0.08), 12, 8).pop()
	for i in 9:
		var a := i * 0.7
		var c: Color = [BLOSSOM, M.SUN, M.LILAC][i % 3]
		k.paint(VINE, 0.3).rod(Vector3(cos(a) * 2.2, 0.15, sin(a) * 2.2), Vector3(cos(a) * 2.2, 0.6, sin(a) * 2.2), 0.035, 6)
		k.paint(c, 0.4).push(Vector3(cos(a) * 2.2, 0.72, sin(a) * 2.2)).sph(Vector3(0.2, 0.15, 0.2), 10, 6).pop()
	o["mark_fairy"] = k
	k = MeshKit.new()
	for i in 5:
		var a := TAU * i / 5.0
		k.push(Vector3(cos(a) * 1.9, sin(a * 2.0) * 0.6, sin(a) * 1.9), Vector3(0, -rad_to_deg(a), 0))
		k.paint(M.DARK, 0.4).rod(Vector3(0, 0, -0.12), Vector3(0, 0, 0.14), 0.03, 6)
		for s: float in [-1.0, 1.0]:
			k.paint([BLOSSOM, M.SUN, M.SKY, M.LILAC, M.CORAL][i], 0.5, 0.35).push(Vector3(s * 0.18, 0.08, 0.05), Vector3(0, 0, s * 28)).sph(Vector3(0.19, 0.025, 0.15), 10, 4).pop()
			k.push(Vector3(s * 0.13, 0.05, -0.12), Vector3(0, 0, s * 28)).sph(Vector3(0.13, 0.025, 0.1), 10, 4).pop()
		k.pop()
	for i in 14:
		var a := TAU * i / 14.0
		k.paint(M.BULB, 0.6, 1.0).push(Vector3(cos(a) * 1.6, sin(a * 3.0) * 0.9, sin(a) * 1.6)).ball(0.05, 6).pop()
	o["mark_fairy_a"] = k

	k = MeshKit.new()
	k.push(Vector3.ZERO).lathe([Vector2(0.5, 0), Vector2(0.44, 0.5), Vector2(0.4, 0.95)], 18, [M.CREAM]).pop()
	k.paint(BLOSSOM, 0.5).push(Vector3(0, 0.9, 0)).lathe([Vector2(0.3, -0.05), Vector2(0.9, 0.05), Vector2(0.82, 0.4), Vector2(0.45, 0.85), Vector2(0, 1.0)], 22).pop()
	for i in 6:
		var a := i * 1.05
		k.paint(M.WHITE, 0.4).push(Vector3(cos(a) * 0.62, 1.42, sin(a) * 0.62)).sph(Vector3(0.14, 0.09, 0.14), 10, 5).pop()
	k.paint(PLANK, 0.3).push(Vector3(0, 0.34, 0.45)).rbox(Vector3(0.34, 0.6, 0.1), 0.12, 2).pop()
	k.paint(M.BULB, 0.6, 1.0).push(Vector3(0.28, 0.62, 0.35)).ball(0.09, 10).pop()
	o["deco_shroomhouse"] = k
	k = MeshKit.new()
	k.paint(VINE, 0.3).tube([Vector3.ZERO, Vector3(-0.1, 0.9, 0), Vector3(0.12, 1.65, 0.05), Vector3(0.38, 1.7, 0.1)], [0.08, 0.06, 0.05, 0.04], 8)
	k.paint(M.LILAC, 0.6, 0.45).push(Vector3(0.4, 1.32, 0.1)).lathe([Vector2(0.34, 0), Vector2(0.27, 0.16), Vector2(0.22, 0.34), Vector2(0, 0.46)], 12).pop()
	k.paint(M.BULB, 0.6, 1.0).push(Vector3(0.4, 1.3, 0.1)).ball(0.12, 10).pop()
	_leaf(k, Vector3(0, 0.02, 0), 40, 0.6, M.LEAF)
	_leaf(k, Vector3(0, 0.02, 0), 200, 0.6, VINE)
	_leaf(k, Vector3(0, 0.02, 0), 300, 0.5, M.LEAF2)
	o["deco_glowflower"] = k
	k = MeshKit.new()
	k.paint(M.WHITE, 0.5).push(Vector3(0, 0.85, -0.05)).sph(Vector3(0.28, 0.3, 0.46), 16, 10).pop()
	for x: float in [-0.15, 0.15]:
		for z: float in [-0.32, 0.25]:
			k.paint(M.WHITE, 0.5).push(Vector3(x, 0.05, z)).cyl(0.085, 0.65, 0.02, 10).pop()
			k.paint(BLOSSOM, 0.5).push(Vector3(x, 0, z)).cyl(0.095, 0.12, 0.02, 10).pop()
	k.paint(M.WHITE, 0.5).tube([Vector3(0, 0.95, 0.3), Vector3(0, 1.3, 0.48), Vector3(0, 1.45, 0.55)], [0.18, 0.15, 0.14], 10)
	k.push(Vector3(0, 1.5, 0.64)).sph(Vector3(0.18, 0.18, 0.27), 14, 10).pop()
	k.paint(M.GOLD, 0.8, 0.4).push(Vector3(0, 1.64, 0.7), Vector3(28, 0, 0)).lathe([Vector2(0.06, 0), Vector2(0, 0.48)], 8).pop()
	for i in 6:
		k.paint([BLOSSOM, M.LILAC, M.SKY][i % 3], 0.4).push(Vector3(0, 1.62 - i * 0.12, 0.42 - i * 0.07)).ball(0.11, 8).pop()
	for i in 3:
		k.paint([BLOSSOM, M.LILAC, M.SKY][i], 0.4).tube([Vector3(0, 0.95, -0.46), Vector3((i - 1) * 0.1, 0.9, -0.68), Vector3((i - 1) * 0.16, 0.45, -0.74)], [0.05, 0.075, 0.03], 6)
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.12, 1.55, 0.78), 0.05)
	o["deco_unicorn"] = k
	k = MeshKit.new()
	k.push(Vector3.ZERO).lathe([Vector2(0.62, 0), Vector2(0.6, 0.55), Vector2(0.66, 0.62), Vector2(0.5, 0.62), Vector2(0.48, 0.3), Vector2(0, 0.3)], 18, [ROCK, M.STONE]).pop()
	k.paint(NEON, 0.95, 0.5).push(Vector3(0, 0.42, 0)).cyl(0.48, 0.04, 0.01, 18).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(PLANK, 0.3).push(Vector3(s * 0.5, 0.5, 0)).cyl(0.05, 1.05, 0.01, 8).pop()
	k.paint(M.LILAC, 0.5).push(Vector3(0, 1.5, 0)).lathe([Vector2(0.78, 0), Vector2(0.4, 0.3), Vector2(0, 0.62)], 8).pop()
	k.paint(M.GOLD, 0.8, 0.4).push(Vector3(0, 2.2, 0)).prism(MeshKit.star(5, 0.17, 0.08), 0.08).pop()
	k.paint(PLANK2, 0.3).rod(Vector3(-0.5, 1.2, 0), Vector3(0.5, 1.2, 0), 0.05, 8)
	k.paint(M.CORAL, 0.4).push(Vector3(0, 0.8, 0)).lathe([Vector2(0.11, 0), Vector2(0.15, 0.2)], 10).pop()
	o["deco_well"] = k
	k = MeshKit.new()
	k.paint(M.STONE, 0.3).cyl(0.42, 0.3, 0.06, 16)
	k.paint(BLOSSOM, 0.95, 0.4).push(Vector3(0, 1.0, 0)).prism(MeshKit.heart(0.62), 0.26).pop()
	for i in 6:
		k.paint(M.SUN if i % 2 == 0 else M.WHITE, 0.4).push(Vector3(cos(i * 1.05) * 0.36, 0.34, sin(i * 1.05) * 0.36)).ball(0.09, 8).pop()
	o["deco_heart"] = k
	k = MeshKit.new()
	var dr := Color("7fdc9a")
	k.paint(dr, 0.45).push(Vector3(0, 0.5, 0)).sph(Vector3(0.42, 0.5, 0.42), 16, 12).pop()
	k.push(Vector3(0, 1.22, 0.12)).sph(Vector3(0.36, 0.33, 0.36), 16, 12).pop()
	k.paint(M.CREAM, 0.4).push(Vector3(0, 0.46, 0.17)).sph(Vector3(0.29, 0.4, 0.29), 14, 10).pop()
	k.paint(dr.lightened(0.15), 0.45).push(Vector3(0, 1.1, 0.42)).sph(Vector3(0.22, 0.15, 0.17), 12, 8).pop()
	k.paint(dr, 0.45).tube([Vector3(0, 0.25, -0.35), Vector3(0.2, 0.15, -0.65), Vector3(0.5, 0.2, -0.7)], [0.18, 0.12, 0.04], 8)
	for s: float in [-1.0, 1.0]:
		k.paint(BLOSSOM, 0.4).push(Vector3(s * 0.52, 0.95, -0.2), Vector3(0, s * 24, s * 24)).prism(PackedVector2Array([Vector2(-0.3, -0.12), Vector2(0.3, -0.05), Vector2(0.36, 0.34), Vector2(0.08, 0.18), Vector2(-0.12, 0.34), Vector2(-0.3, 0.12)]), 0.05).pop()
		k.paint(M.SUN, 0.5).push(Vector3(s * 0.15, 1.5, 0.05), Vector3(-15, 0, -s * 14)).lathe([Vector2(0.06, 0), Vector2(0, 0.22)], 8).pop()
		M.eye(k, Vector3(s * 0.15, 1.33, 0.4), 0.075)
		k.paint(dr, 0.45).push(Vector3(s * 0.24, 0.08, 0.2)).sph(Vector3(0.15, 0.1, 0.22), 10, 6).pop()
	M.smile(k, Vector3(0, 1.06, 0.6), 0.1, 0.014, 0.03)
	o["deco_dragon"] = k
	k = MeshKit.new()
	for e: Array in [[0, 0, 0.62, 0.36, BLOSSOM], [0.34, 0.14, 0.38, 0.24, M.LILAC]]:
		k.push(Vector3(e[0], 0, e[1])).lathe([Vector2(0.11, 0), Vector2(0.09, e[2])], 10, [M.CREAM]).pop()
		k.paint(e[4], 0.5, 0.12).push(Vector3(e[0], e[2] - 0.04, e[1])).lathe([Vector2(e[3], 0), Vector2(e[3] * 0.8, e[3] * 0.5), Vector2(0, e[3] * 0.85)], 14).pop()
	k.paint(VINE, 0.3).tube([Vector3(-0.2, 0, -0.1), Vector3(-0.3, 0.9, -0.1), Vector3(-0.12, 1.5, 0), Vector3(0.12, 1.45, 0.05)], 0.045, 6)
	k.paint(M.BULB, 0.7, 1.0).push(Vector3(0.14, 1.28, 0.06)).ball(0.15, 12).pop()
	k.paint(M.GOLD, 0.8).push(Vector3(0.14, 1.42, 0.06)).cyl(0.09, 0.06, 0.02, 10).pop()
	o["kit_fairy"] = k
