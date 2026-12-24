class_name ModelsWorlds
extends RefCounted
## Die drei eigenen Welten: Riesen-Kinderzimmer (room), Ameisengarten (garden), Unterwasserstadt (sea).
## In allen dreien ist der Besucher winzig: Bauklötze, Gänseblümchen und Muscheln sind größer als er.
## Je Welt: Wahrzeichen (mark_), bewegter Teil (mark_…_a), sechs Deko-Teile, Verkleidung (kit_), Paradewagen (float_)
## und Bewohner (life_), die um das Wahrzeichen unterwegs sind.

const M := preload("res://scripts/gfx/models.gd")
const T := preload("res://scripts/gfx/models_theme.gd")
const FUR := Color("c98d5a")
const FUR2 := Color("f3d3a4")
const EARTH := Color("9a6a45")
const EARTH2 := Color("7c5236")
const GRASS := Color("6cc24a")
const GRASS2 := Color("4a9f3d")
const ANT := Color("5a3a55")
const DEEP := Color("2f6fb5")
const FOAM := Color("b4ebff")
const SHELL := Color("ffc7d6")
const REEF := Color("ff7f6b")


static func add(o: Dictionary) -> void:
	_room(o)
	_garden(o)
	_sea(o)


# --- Riesen-Kinderzimmer ------------------------------------------------------------------------

static func _block(k: MeshKit, p: Vector3, s: float, c: Color, sign_: int, yaw := 0.0) -> void:
	k.push(p, Vector3(0, yaw, 0))
	k.paint(c, 0.35).rbox(Vector3.ONE * s, s * 0.09, 2)
	for i in 4:
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))
		k.paint(M.CREAM, 0.3).push(Vector3(0, 0, s * 0.5)).rbox(Vector3(s * 0.74, s * 0.74, s * 0.05), s * 0.02, 1).pop()
		k.paint(c.darkened(0.12), 0.35)
		var z := s * 0.53
		match (sign_ + i) % 4:
			0: k.push(Vector3(0, 0, z)).prism(MeshKit.star(5, s * 0.27, s * 0.12), s * 0.06).pop()
			1: k.push(Vector3(0, -s * 0.02, z)).prism(MeshKit.heart(s * 0.24), s * 0.06).pop()
			2: k.push(Vector3(0, 0, z), Vector3(90, 0, 0)).torus(s * 0.18, s * 0.055, 16, 6).pop()
			3:
				for r: float in [45.0, -45.0]:
					k.push(Vector3(0, 0, z), Vector3(0, 0, r)).rbox(Vector3(s * 0.5, s * 0.12, s * 0.06), s * 0.03, 1).pop()
		k.pop()
	k.pop()


static func _pencil(k: MeshKit, p: Vector3, rot: Vector3, l: float, r: float, c: Color) -> void:
	k.push(p, rot)
	k.paint(c, 0.45).lathe([Vector2(r, l * 0.2), Vector2(r, l * 0.86)], 6)
	k.paint(FUR2, 0.2).lathe([Vector2(r * 0.3, l * 0.06), Vector2(r, l * 0.2)], 12)
	k.paint(c.darkened(0.25), 0.4).lathe([Vector2(0, 0), Vector2(r * 0.3, l * 0.06)], 10)
	k.paint(Color("cfd6e6"), 0.8).push(Vector3(0, l * 0.86, 0)).cyl(r * 1.05, l * 0.06, 0.01, 14).pop()
	k.paint(M.PINK, 0.3).push(Vector3(0, l * 0.92, 0)).cyl(r, l * 0.08, r * 0.35, 14).pop()
	k.pop()


static func _teddy(k: MeshKit, p: Vector3, s: float, c := FUR, bow := M.RED) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(c, 0.12).push(Vector3(0, 0.55, 0)).sph(Vector3(0.5, 0.55, 0.44), 20, 14).pop()
	k.paint(FUR2, 0.12).push(Vector3(0, 0.55, 0.2)).sph(Vector3(0.34, 0.4, 0.28), 16, 10).pop()
	k.paint(c, 0.12).push(Vector3(0, 1.38, 0.03)).sph(Vector3(0.46, 0.42, 0.4), 20, 14).pop()
	for q: float in [-1.0, 1.0]:
		k.paint(c, 0.12).push(Vector3(q * 0.36, 1.72, 0)).sph(Vector3(0.17, 0.17, 0.1), 12, 8).pop()
		k.paint(FUR2, 0.12).push(Vector3(q * 0.36, 1.72, 0.06)).sph(Vector3(0.1, 0.1, 0.06), 10, 6).pop()
		k.paint(c, 0.12).push(Vector3(q * 0.52, 0.78, 0.14), Vector3(-30, 0, q * 38)).sph(Vector3(0.15, 0.36, 0.15), 12, 8).pop()
		k.push(Vector3(q * 0.3, 0.16, 0.46), Vector3(8, q * 14, 0)).sph(Vector3(0.18, 0.17, 0.36), 12, 8).pop()
		k.paint(FUR2, 0.12).push(Vector3(q * 0.35, 0.18, 0.79), Vector3(0, q * 14, 0)).sph(Vector3(0.13, 0.13, 0.05), 10, 6).pop()
		M.eye(k, Vector3(q * 0.17, 1.46, 0.38), 0.075)
	k.paint(FUR2, 0.12).push(Vector3(0, 1.27, 0.36)).sph(Vector3(0.2, 0.15, 0.14), 14, 8).pop()
	k.paint(M.DARK, 0.6).push(Vector3(0, 1.34, 0.49)).sph(Vector3(0.07, 0.05, 0.05), 10, 6).pop()
	k.paint(bow, 0.4).push(Vector3(0, 0.99, 0.36)).ball(0.08, 8).pop()
	for q: float in [-1.0, 1.0]:
		k.push(Vector3(q * 0.17, 0.99, 0.34), Vector3(0, 0, q * 12)).sph(Vector3(0.15, 0.1, 0.06), 10, 6).pop()
	k.pop()


static func _windup(k: MeshKit, p: Vector3, s: float, rot := Vector3.ZERO) -> void:
	k.push(p, rot, Vector3.ONE * s)
	k.paint(M.GOLD, 0.8).rod(Vector3.ZERO, Vector3(0, 0, 0.3), 0.05, 8)
	for q: float in [-1.0, 1.0]:
		k.push(Vector3(q * 0.17, 0, 0.36), Vector3(90, 0, 0)).torus(0.13, 0.05, 14, 6).pop()
	k.pop()


static func _room(o: Dictionary) -> void:
	# Wahrzeichen: übervolle Spielzeugkiste, darüber dreht sich ein Mobile
	var k := MeshKit.new()
	k.paint(Color("7cc7ff"), 0.15).lathe([Vector2(2.9, 0), Vector2(2.85, 0.1), Vector2(2.7, 0.14), Vector2(0, 0.14)], 36)
	k.paint(M.CREAM, 0.15).push(Vector3(0, 0.14, 0)).lathe([Vector2(2.35, 0), Vector2(2.35, 0.03), Vector2(2.1, 0.03), Vector2(2.1, 0)], 36).pop()
	# Kiste
	k.paint(M.RED, 0.45).push(Vector3(0, 0.95, 0)).rbox(Vector3(3.1, 1.5, 1.9), 0.12, 2).pop()
	k.paint(M.SUN, 0.45).push(Vector3(0, 1.66, 0)).rbox(Vector3(3.26, 0.2, 2.06), 0.08, 2).pop()
	k.push(Vector3(0, 0.3, 0)).rbox(Vector3(3.26, 0.2, 2.06), 0.08, 2).pop()
	k.paint(M.DARK, 0.2).push(Vector3(0, 1.75, 0)).rbox(Vector3(2.8, 0.06, 1.6), 0.02, 1).pop()
	for q: float in [-1.0, 1.0]:
		k.paint(M.SUN, 0.5).push(Vector3(q * 0.85, 1.0, 0.98)).prism(MeshKit.star(5, 0.36, 0.17), 0.1).pop()
	k.paint(M.WHITE, 0.5).push(Vector3(0, 1.0, 0.98)).prism(MeshKit.heart(0.32), 0.1).pop()
	# Deckel, weit offen
	k.push(Vector3(0, 1.75, -1.0), Vector3(-24, 0, 0))
	k.paint(M.RED, 0.45).push(Vector3(0, 0.85, 0)).rbox(Vector3(3.1, 1.75, 0.2), 0.08, 2).pop()
	k.paint(M.SUN, 0.45).push(Vector3(0, 0.85, 0.12)).rbox(Vector3(2.6, 1.3, 0.05), 0.02, 1).pop()
	k.paint(M.SKY, 0.45).push(Vector3(0, 0.85, 0.17)).prism(MeshKit.star(8, 0.5, 0.34), 0.06).pop()
	k.pop()
	# Spielzeug quillt heraus
	_teddy(k, Vector3(-0.75, 1.55, 0.1), 1.0)
	k.paint(M.SKY, 0.5).push(Vector3(0.55, 2.05, 0.35)).ball(0.5, 20).pop()
	k.paint(M.WHITE, 0.5).push(Vector3(0.55, 2.05, 0.35), Vector3(20, 0, 25)).torus(0.47, 0.07, 24, 6).pop()
	k.paint(M.SUN, 0.5).push(Vector3(0.55, 2.05, 0.35), Vector3(80, 0, 15)).torus(0.47, 0.07, 24, 6).pop()
	_block(k, Vector3(1.12, 2.0, -0.35), 0.62, M.MINT, 0, 24)
	_block(k, Vector3(0.32, 2.05, -0.55), 0.55, M.LILAC, 1, -14)
	_pencil(k, Vector3(1.35, 1.5, 0.5), Vector3(-6, 0, -16), 2.3, 0.13, M.ORANGE)
	# rundherum
	_block(k, Vector3(-2.0, 0.5, 1.2), 0.72, M.SUN, 2, 18)
	_block(k, Vector3(-1.45, 0.46, 1.75), 0.62, M.SKY, 3, -20)
	_block(k, Vector3(-1.78, 1.12, 1.42), 0.55, M.CORAL, 0, 40)
	k.paint(M.LILAC, 0.5).push(Vector3(1.85, 0.42, 1.35)).lathe([Vector2(0, -0.28), Vector2(0.16, -0.1), Vector2(0.5, 0.1), Vector2(0.5, 0.2), Vector2(0.14, 0.38), Vector2(0.06, 0.4), Vector2(0.06, 0.72), Vector2(0, 0.74)], 22, [M.LILAC, M.SUN, M.CORAL]).pop()
	# Bogen fürs Mobile
	k.paint(M.CREAM, 0.4).tube([Vector3(1.9, 0.1, -1.35), Vector3(2.0, 2.4, -1.35), Vector3(1.75, 4.6, -1.1), Vector3(0.95, 5.55, -0.5), Vector3(0, 5.75, 0)], 0.11, 10)
	k.paint(M.CORAL, 0.5).push(Vector3(0, 5.72, 0)).ball(0.17, 12).pop()
	o["mark_room"] = k
	k = MeshKit.new()
	k.paint(M.CREAM, 0.4).rod(Vector3(0, 0.6, 0), Vector3(0, 0.0, 0), 0.03, 6)
	for i in 3:
		var a := i * 60.0
		k.push(Vector3.ZERO, Vector3(0, a, 0)).rod(Vector3(-1.5, 0, 0), Vector3(1.5, 0, 0), 0.045, 6).pop()
	for i in 6:
		var a := TAU * i / 6.0
		var h := -0.75 - (i % 3) * 0.24
		var p := Vector3(cos(a) * 1.48, h, sin(a) * 1.48)
		k.paint(M.CREAM, 0.4).rod(Vector3(p.x, 0, p.z), p, 0.018, 5)
		k.push(p, Vector3(0, -rad_to_deg(a) + 90, 0))
		match i % 3:
			0: k.paint(M.SUN, 0.6, 0.35).push(Vector3(0, -0.3, 0)).prism(MeshKit.star(5, 0.38, 0.18), 0.16).pop()
			1:
				k.paint(M.WHITE, 0.3)
				for e: Array in [[-0.22, 0.2], [0.05, 0.28], [0.3, 0.19]]:
					k.push(Vector3(e[0], -0.24, 0)).ball(e[1], 12).pop()
			2:
				k.paint(M.BULB, 0.5, 0.4).push(Vector3(0, -0.3, 0))
				var arc := []
				for j in 9:
					var b := -1.9 + j * 0.475
					arc.push_back(Vector3(cos(b) * 0.27, sin(b) * 0.27, 0))
				k.tube(arc, [0.01, 0.06, 0.1, 0.125, 0.13, 0.125, 0.1, 0.06, 0.01], 8).pop()
		k.pop()
	o["mark_room_a"] = k

	k = MeshKit.new()
	_block(k, Vector3(-0.28, 0.42, 0.12), 0.82, M.CORAL, 0, 12)
	_block(k, Vector3(0.46, 0.31, -0.3), 0.6, M.SKY, 1, -24)
	_block(k, Vector3(-0.16, 1.18, 0.06), 0.68, M.SUN, 2, 34)
	_block(k, Vector3(-0.2, 1.78, 0.04), 0.52, M.MINT, 3, 8)
	o["deco_blocks"] = k
	k = MeshKit.new()
	_pencil(k, Vector3(0.05, 0.02, 0), Vector3(3, 0, -5), 3.0, 0.24, M.SUN)
	_pencil(k, Vector3(-0.42, 0.02, 0.15), Vector3(-4, 0, 9), 2.4, 0.2, M.SKY)
	_pencil(k, Vector3(0.38, 0.02, 0.34), Vector3(-7, 0, -12), 2.0, 0.18, M.CORAL)
	k.paint(M.CREAM, 0.25).push(Vector3(0, 0, 0.1)).lathe([Vector2(0.78, 0), Vector2(0.8, 0.04), Vector2(0.78, 0.5), Vector2(0.72, 0.5), Vector2(0.7, 0.3), Vector2(0, 0.3)], 24, [M.MINT]).pop()
	k.paint(M.WHITE, 0.4).push(Vector3(0, 0.27, 0.9)).prism(MeshKit.heart(0.18), 0.05).pop()
	o["deco_pencils"] = k
	k = MeshKit.new()
	_teddy(k, Vector3(0, 0.0, -0.12), 1.22, FUR, M.SKY)
	o["deco_teddy"] = k
	k = MeshKit.new()
	k.push(Vector3(0, 0.0, 0), Vector3(0, 0, 9))
	k.lathe([Vector2(0, 0), Vector2(0.09, 0.14), Vector2(0.3, 0.3), Vector2(0.78, 0.62), Vector2(0.84, 0.74), Vector2(0.78, 0.86), Vector2(0.36, 1.12), Vector2(0.16, 1.2)], 28, [M.CORAL, M.SUN, M.SKY])
	k.paint(M.WHITE, 0.6).push(Vector3(0, 0.74, 0)).torus(0.83, 0.05, 28, 6).pop()
	k.paint(M.GOLD, 0.8).rod(Vector3(0, 1.15, 0), Vector3(0, 1.75, 0), 0.06, 8)
	k.paint(M.CORAL, 0.6).push(Vector3(0, 1.82, 0)).sph(Vector3(0.2, 0.13, 0.2), 14, 8).pop()
	for i in 8:
		var a := TAU * i / 8.0
		k.paint(M.WHITE, 0.5).push(Vector3(cos(a) * 0.56, 1.0, sin(a) * 0.56)).ball(0.07, 8).pop()
	k.pop()
	o["deco_spintop"] = k
	k = MeshKit.new()
	for e: Array in [[Vector3(-0.2, 0.42, 0.05), 0.84, Vector3(0, 20, 0), M.WHITE], [Vector3(0.12, 1.22, 0.0), 0.72, Vector3(0, -28, 0), M.CORAL]]:
		var s: float = e[1]
		k.push(e[0], e[2])
		k.paint(e[3], 0.5).rbox(Vector3.ONE * s, s * 0.17, 3)
		k.paint(M.DARK if e[3] == M.WHITE else M.WHITE, 0.4)
		var q := s * 0.24
		for f in 4:
			k.push(Vector3.ZERO, Vector3(0, f * 90, 0))
			var dots: Array = [[[0, 0]], [[-1, -1], [1, 1]], [[-1, -1], [0, 0], [1, 1]], [[-1, -1], [1, -1], [-1, 1], [1, 1]]][f]
			for d: Array in dots:
				k.push(Vector3(d[0] * q, d[1] * q, s * 0.49)).sph(Vector3(s * 0.085, s * 0.085, s * 0.03), 10, 5).pop()
			k.pop()
		for d: Array in [[-1, -1], [1, -1], [0, 0], [-1, 1], [1, 1]]:
			k.push(Vector3(d[0] * q, s * 0.49, d[1] * q)).sph(Vector3(s * 0.085, s * 0.03, s * 0.085), 10, 5).pop()
		k.pop()
	o["deco_dicetower"] = k
	k = MeshKit.new()
	k.paint(Color("9fd3e8"), 0.7).push(Vector3(0, 0.85, 0)).rbox(Vector3(0.86, 0.9, 0.62), 0.1, 2).pop()
	k.push(Vector3(0, 1.62, 0)).rbox(Vector3(0.7, 0.52, 0.54), 0.1, 2).pop()
	k.paint(M.CREAM, 0.4).push(Vector3(0, 0.86, 0.3)).rbox(Vector3(0.58, 0.5, 0.08), 0.04, 1).pop()
	for i in 3:
		k.paint([M.CORAL, M.SUN, M.MINT][i], 0.6, 0.6).push(Vector3(-0.17 + i * 0.17, 0.95, 0.35)).ball(0.06, 8).pop()
	k.paint(M.DARK, 0.3).push(Vector3(0, 0.75, 0.34)).rbox(Vector3(0.4, 0.09, 0.04), 0.02, 1).pop()
	for q: float in [-1.0, 1.0]:
		k.paint(M.SUN, 0.6, 0.8).push(Vector3(q * 0.16, 1.68, 0.27)).sph(Vector3(0.11, 0.11, 0.06), 12, 6).pop()
		k.paint(M.DARK, 0.6).push(Vector3(q * 0.16, 1.68, 0.33)).ball(0.04, 8).pop()
		k.paint(M.CORAL, 0.6).tube([Vector3(q * 0.44, 1.15, 0), Vector3(q * 0.66, 0.95, 0.06), Vector3(q * 0.66, 0.68, 0.2)], 0.08, 8)
		k.push(Vector3(q * 0.66, 0.62, 0.24)).ball(0.12, 10).pop()
		k.paint(M.CORAL, 0.6).push(Vector3(q * 0.22, 0.24, 0)).rbox(Vector3(0.24, 0.42, 0.28), 0.05, 1).pop()
		k.push(Vector3(q * 0.22, 0.08, 0.08)).rbox(Vector3(0.3, 0.16, 0.46), 0.06, 2).pop()
		k.paint(M.GOLD, 0.7).push(Vector3(q * 0.38, 1.62, 0), Vector3(0, 0, q * -90)).cyl(0.09, 0.09, 0.02, 10).pop()
	k.paint(M.DARK, 0.4).push(Vector3(0, 1.47, 0.28)).rbox(Vector3(0.32, 0.07, 0.04), 0.02, 1).pop()
	k.paint(M.GOLD, 0.7).rod(Vector3(0, 1.85, 0), Vector3(0, 2.12, 0), 0.03, 6)
	k.paint(M.CORAL, 0.6, 1.0).push(Vector3(0, 2.18, 0)).ball(0.09, 10).pop()
	_windup(k, Vector3(0, 0.9, -0.3), 1.0, Vector3(0, 180, 0))
	o["deco_toybot"] = k

	k = MeshKit.new()
	_block(k, Vector3(0, 0.34, 0), 0.66, M.SUN, 0, 10)
	_block(k, Vector3(0.03, 0.94, 0), 0.52, M.SKY, 1, 32)
	_pencil(k, Vector3(0.42, 0.0, 0.16), Vector3(-5, 0, -7), 2.0, 0.12, M.CORAL)
	o["kit_room"] = k

	# Holzeisenbahn und Papierflieger
	k = MeshKit.new()
	k.paint(M.CORAL, 0.45).push(Vector3(0, 0.34, 0)).rbox(Vector3(0.5, 0.2, 0.95), 0.05, 1).pop()
	k.push(Vector3(0, 0.6, 0.16), Vector3(90, 0, 0)).cyl(0.2, 0.6, 0.05, 14).pop()
	k.paint(M.SKY, 0.45).push(Vector3(0, 0.72, -0.26)).rbox(Vector3(0.48, 0.6, 0.36), 0.05, 1).pop()
	k.paint(M.SUN, 0.45).push(Vector3(0, 1.05, -0.26)).rbox(Vector3(0.6, 0.09, 0.48), 0.03, 1).pop()
	k.push(Vector3(0, 0.74, 0.6)).cyl(0.07, 0.28, 0.02, 10, 0.11).pop()
	for q: float in [-1.0, 1.0]:
		for z: float in [-0.28, 0.28]:
			k.paint(M.SUN, 0.45).push(Vector3(q * 0.25, 0.18, z), Vector3(0, 0, -q * 90)).cyl(0.18, 0.08, 0.02, 14).pop()
		M.eye(k, Vector3(q * 0.09, 0.64, 0.74), 0.055)
	o["life_loco"] = k
	k = MeshKit.new()
	k.paint(M.WHITE, 0.45).push(Vector3(0, 0.34, 0)).rbox(Vector3(0.5, 0.16, 0.8), 0.05, 1).pop()
	k.push(Vector3(0, 0.55, 0)).rbox(Vector3(0.46, 0.34, 0.7), 0.05, 1).pop()
	for i in 4:
		k.paint([M.CORAL, M.SUN, M.SKY, M.LILAC][i], 0.5).push(Vector3((i % 2) * 0.2 - 0.1, 0.8, (i / 2) * 0.28 - 0.14)).ball(0.13, 10).pop()
	for q: float in [-1.0, 1.0]:
		for z: float in [-0.24, 0.24]:
			k.paint(M.SUN, 0.45).push(Vector3(q * 0.25, 0.18, z), Vector3(0, 0, -q * 90)).cyl(0.16, 0.08, 0.02, 14).pop()
	k.paint(M.DARK, 0.4).rod(Vector3(0, 0.3, 0.38), Vector3(0, 0.3, 0.62), 0.035, 6)
	o["life_wagon"] = k
	k = MeshKit.new()
	for q: float in [-1.0, 1.0]:
		k.paint(M.WHITE if q > 0.0 else Color("e8f1ff"), 0.2).push(Vector3(q * 0.3, 0.1, -0.1), Vector3(0, q * 14, q * 12)).rbox(Vector3(0.62, 0.035, 1.25), 0.012, 1).pop()
	k.paint(M.CORAL, 0.3).push(Vector3(0, 0.0, 0)).rbox(Vector3(0.05, 0.26, 1.35), 0.012, 1).pop()
	o["life_plane"] = k

	k = MeshKit.new()
	_car2(k, M.SUN, M.CORAL)
	_teddy(k, Vector3(0, 0.62, -0.55), 1.0, FUR, M.SKY)
	_block(k, Vector3(-0.42, 0.94, 0.75), 0.52, M.SKY, 0, 14)
	_block(k, Vector3(0.36, 0.92, 0.85), 0.48, M.MINT, 1, -18)
	_block(k, Vector3(-0.08, 1.38, 0.82), 0.42, M.LILAC, 2, 30)
	o["float_room"] = k


static func _car2(k: MeshKit, c: Color, c2: Color) -> void:
	(load("res://scripts/gfx/models_show.gd") as GDScript).call("_car", k, c, c2)


# --- Ameisengarten --------------------------------------------------------------------------------

static func _ant(k: MeshKit, p: Vector3, s: float, load_ := 0, rot := Vector3.ZERO) -> void:
	k.push(p, rot, Vector3.ONE * s)
	k.paint(ANT, 0.5).push(Vector3(0, 0.32, -0.42)).sph(Vector3(0.24, 0.22, 0.32), 14, 10).pop()
	k.push(Vector3(0, 0.32, 0)).sph(Vector3(0.16, 0.16, 0.2), 12, 8).pop()
	k.push(Vector3(0, 0.42, 0.34)).sph(Vector3(0.23, 0.22, 0.21), 14, 10).pop()
	for q: float in [-1.0, 1.0]:
		k.paint(ANT, 0.5)
		for i in 3:
			var z := -0.14 + i * 0.14
			k.tube([Vector3(q * 0.12, 0.3, z), Vector3(q * 0.34, 0.38, z * 1.9), Vector3(q * 0.44, 0.0, z * 2.6)], [0.035, 0.03, 0.03], 5)
		k.tube([Vector3(q * 0.09, 0.58, 0.4), Vector3(q * 0.17, 0.8, 0.5), Vector3(q * 0.26, 0.84, 0.64)], [0.022, 0.02, 0.035], 5)
		M.eye(k, Vector3(q * 0.1, 0.5, 0.5), 0.075)
	match load_:
		1: k.paint(M.CREAM, 0.3).push(Vector3(0, 0.78, -0.05), Vector3(10, 30, 0)).rbox(Vector3(0.42, 0.42, 0.42), 0.05, 1).pop()
		2:
			k.paint(M.RED, 0.6).push(Vector3(0, 0.82, -0.05)).sph(Vector3(0.28, 0.26, 0.28), 14, 10).pop()
			k.paint(GRASS2, 0.3).push(Vector3(0, 1.07, -0.05)).sph(Vector3(0.16, 0.04, 0.16), 8, 5).pop()
		3: k.paint(GRASS, 0.3).push(Vector3(0, 0.95, -0.1), Vector3(0, 0, 82)).sph(Vector3(0.42, 0.04, 0.3), 14, 6).pop()
	k.pop()


static func _blade(k: MeshKit, p: Vector3, yaw: float, h: float, r: float, c: Color) -> void:
	k.push(p, Vector3(0, yaw, 0))
	k.paint(c, 0.3).tube([Vector3.ZERO, Vector3(0, h * 0.45, h * 0.06), Vector3(0, h * 0.8, h * 0.22), Vector3(0, h, h * 0.46)], [r, r * 0.9, r * 0.55, 0.01], 6)
	k.pop()


static func _daisy(k: MeshKit, p: Vector3, h: float, r: float, c := M.WHITE, tilt := 22.0, yaw := 0.0) -> void:
	k.push(p, Vector3(0, yaw, 0))
	k.paint(GRASS2, 0.3).tube([Vector3.ZERO, Vector3(0.05, h * 0.5, -0.04), Vector3(0, h, 0)], [0.09, 0.075, 0.07], 8)
	k.push(Vector3(0, h, 0), Vector3(tilt, 0, 0))
	for i in 12:
		var a := TAU * i / 12.0
		k.paint(c if i % 2 == 0 else c.darkened(0.05), 0.25).push(Vector3(cos(a) * r * 0.64, 0.02 + (i % 2) * 0.03, sin(a) * r * 0.64), Vector3(0, -rad_to_deg(a), 0)).sph(Vector3(r * 0.42, 0.045, r * 0.17), 10, 5).pop()
	k.paint(M.SUN, 0.25).push(Vector3(0, 0.05, 0)).sph(Vector3(r * 0.32, r * 0.17, r * 0.32), 16, 8).pop()
	k.pop()
	k.pop()


static func _ladybug(k: MeshKit, p: Vector3, s: float, rot := Vector3.ZERO) -> void:
	k.push(p, rot, Vector3.ONE * s)
	k.paint(M.RED, 0.75).push(Vector3(0, 0.3, 0)).sph(Vector3(0.6, 0.52, 0.72), 22, 14).pop()
	k.paint(M.DARK, 0.6).push(Vector3(0, 0.34, 0.0)).sph(Vector3(0.035, 0.52, 0.72), 6, 20).pop()
	for e: Array in [[0.3, 0.72, 0.15], [0.42, 0.55, -0.25], [0.2, 0.74, -0.36], [0.5, 0.42, 0.22]]:
		for q: float in [-1.0, 1.0]:
			k.push(Vector3(q * e[0], e[1], e[2]), Vector3(0, 0, q * -40)).sph(Vector3(0.12, 0.06, 0.12), 10, 5).pop()
	k.push(Vector3(0, 0.34, 0.62)).sph(Vector3(0.36, 0.32, 0.27), 16, 10).pop()
	for q: float in [-1.0, 1.0]:
		M.eye(k, Vector3(q * 0.16, 0.46, 0.8), 0.11)
		k.paint(M.DARK, 0.6).tube([Vector3(q * 0.12, 0.62, 0.7), Vector3(q * 0.2, 0.9, 0.86)], [0.025, 0.045], 6)
		for i in 3:
			k.push(Vector3(q * 0.52, 0.06, -0.35 + i * 0.35)).sph(Vector3(0.14, 0.07, 0.09), 8, 5).pop()
	M.smile(k, Vector3(0, 0.28, 0.87), 0.1, 0.018, 0.03)
	k.pop()


static func _garden(o: Dictionary) -> void:
	# Wahrzeichen: Ameisenburg mit Fenstern, Balkonen und einem Gänseblümchen als Fahne
	var k := MeshKit.new()
	T._ground(k, Color("a87a52"), 2.9)
	k.paint(EARTH, 0.12).push(Vector3(0, 0.1, 0)).lathe([Vector2(2.25, 0), Vector2(2.05, 0.7), Vector2(1.6, 1.7), Vector2(1.25, 2.7), Vector2(0.95, 3.6), Vector2(0.55, 4.35), Vector2(0, 4.6)], 26, [EARTH, EARTH2, EARTH]).pop()
	for i in 34:
		var a := i * 2.399
		var y := 0.25 + fmod(i * 0.7549, 1.0) * 3.7
		var r := lerpf(2.2, 0.85, pow(y / 4.2, 0.8))
		k.paint([EARTH2, Color("b98a5e"), Color("c9a27a")][i % 3], 0.12).push(Vector3(cos(a) * r, y, sin(a) * r)).ball(0.12 + (i % 4) * 0.035, 8).pop()
	k.paint(EARTH, 0.12).push(Vector3(1.55, 0.1, -0.7)).lathe([Vector2(0.85, 0), Vector2(0.7, 1.0), Vector2(0.4, 2.0), Vector2(0, 2.4)], 18).pop()
	k.push(Vector3(-1.5, 0.1, -0.6)).lathe([Vector2(0.9, 0), Vector2(0.72, 1.3), Vector2(0.45, 2.5), Vector2(0, 3.0)], 18).pop()
	# Tor und leuchtende Fenster
	k.paint(T.PLANK2, 0.3).push(Vector3(0, 0.66, 2.02), Vector3(-14, 0, 0)).sph(Vector3(0.62, 0.78, 0.16), 18, 12).pop()
	k.paint(M.BULB, 0.5, 0.7).push(Vector3(0, 0.64, 2.12), Vector3(-14, 0, 0)).sph(Vector3(0.45, 0.62, 0.12), 18, 12).pop()
	for e: Array in [[-0.75, 1.75, 1.32, -28], [0.72, 1.95, 1.22, 30], [0.0, 2.75, 1.17, 0], [0.42, 3.6, 0.82, 26], [-1.72, 1.6, 0.05, -40], [1.75, 1.2, -0.05, 40]]:
		k.push(Vector3(e[0], e[1], e[2]), Vector3(-10, e[3], 0))
		k.paint(EARTH2, 0.2).push(Vector3(0, 0, 0)).sph(Vector3(0.3, 0.3, 0.12), 14, 8).pop()
		k.paint(M.BULB, 0.5, 0.9).push(Vector3(0, 0, 0.06)).sph(Vector3(0.2, 0.2, 0.09), 14, 8).pop()
		k.pop()
	# Pilzbalkon mit Ameise
	k.paint(M.CORAL, 0.3).push(Vector3(-0.85, 2.55, 0.95)).lathe([Vector2(0.12, -0.25), Vector2(0.62, 0), Vector2(0.6, 0.1), Vector2(0, 0.12)], 18).pop()
	_ant(k, Vector3(-0.85, 2.66, 1.0), 0.62, 0, Vector3(0, -20, 0))
	_ant(k, Vector3(1.05, 0.24, 2.15), 0.75, 2, Vector3(0, 50, 0))
	# Blume auf der Spitze und Halme
	_daisy(k, Vector3(0, 4.5, 0), 1.3, 0.72, M.WHITE, 38.0, 0.0)
	for i in 9:
		var a := 0.5 + i * 0.72
		if absf(cos(a)) > 0.35 or sin(a) < 0.0:
			_blade(k, Vector3(cos(a) * 2.35, 0.1, sin(a) * 2.35 - 0.1), i * 67.0, 1.2 + (i % 3) * 0.5, 0.11, GRASS if i % 2 == 0 else GRASS2)
	o["mark_garden"] = k
	# Hummel zieht Kreise
	k = MeshKit.new()
	k.push(Vector3(2.0, 0, 0), Vector3(0, 180, 0))
	k.paint(M.SUN, 0.3).sph(Vector3(0.42, 0.4, 0.55), 18, 12)
	for z: float in [-0.22, 0.12]:
		k.paint(M.DARK, 0.3).push(Vector3(0, 0, z), Vector3(90, 0, 0)).torus(0.365, 0.075, 20, 6).pop()
	for q: float in [-1.0, 1.0]:
		k.paint(FOAM, 0.8, 0.2).push(Vector3(q * 0.42, 0.4, -0.05), Vector3(0, q * -22, q * 28)).sph(Vector3(0.42, 0.04, 0.24), 14, 6).pop()
		M.eye(k, Vector3(q * 0.17, 0.12, 0.47), 0.1)
		k.paint(M.DARK, 0.4).tube([Vector3(q * 0.1, 0.34, 0.38), Vector3(q * 0.18, 0.56, 0.52)], [0.025, 0.05], 6)
	M.smile(k, Vector3(0, -0.06, 0.53), 0.1, 0.018, 0.03)
	k.pop()
	k.push(Vector3(-1.9, 0.5, 0.2), Vector3(0, 0, 0))
	k.paint(M.DARK, 0.4).push(Vector3.ZERO, Vector3(90, 0, 0)).cyl(0.06, 0.6, 0.03, 8).pop()
	for q: float in [-1.0, 1.0]:
		k.paint(M.LILAC, 0.4).push(Vector3(q * 0.34, 0.12, 0.42), Vector3(0, 0, q * 32)).sph(Vector3(0.36, 0.035, 0.27), 14, 6).pop()
		k.paint(M.PINK, 0.4).push(Vector3(q * 0.27, 0.1, 0.05), Vector3(0, 0, q * 32)).sph(Vector3(0.27, 0.035, 0.21), 14, 6).pop()
	k.pop()
	o["mark_garden_a"] = k

	k = MeshKit.new()
	_daisy(k, Vector3(0, 0, 0), 2.5, 0.85)
	_daisy(k, Vector3(0.42, 0, 0.3), 1.5, 0.5, M.PINK, 28.0, 30.0)
	_blade(k, Vector3(-0.25, 0, 0.2), -40, 1.3, 0.12, GRASS)
	_blade(k, Vector3(-0.1, 0, -0.35), 170, 1.6, 0.12, GRASS2)
	o["deco_daisy"] = k
	k = MeshKit.new()
	for i in 9:
		var a := i * 2.399
		var r := 0.12 + 0.42 * sqrt(i / 9.0)
		_blade(k, Vector3(cos(a) * r, 0, sin(a) * r), rad_to_deg(PI / 2.0 - a), 1.5 + (i * 5 % 4) * 0.38, 0.13, [GRASS, GRASS2, GRASS.lightened(0.12)][i % 3])
	for e: Array in [[0.3, 1.0, 0.52], [-0.42, 1.25, 0.28]]:
		k.paint(FOAM, 0.95, 0.1).push(Vector3(e[0], e[1], e[2])).ball(0.13, 12).pop()
	o["deco_grass"] = k
	k = MeshKit.new()
	_ladybug(k, Vector3(0, 0.02, -0.05), 1.15)
	o["deco_ladybug"] = k
	k = MeshKit.new()
	k.paint(Color("e8c79a"), 0.4).tube([Vector3(0, 0.14, -0.95), Vector3(0, 0.17, -0.3), Vector3(0, 0.18, 0.4), Vector3(0, 0.45, 0.72), Vector3(0, 0.8, 0.8)], [0.05, 0.2, 0.22, 0.18, 0.2], 12)
	for q: float in [-1.0, 1.0]:
		k.paint(Color("e8c79a"), 0.4).tube([Vector3(q * 0.09, 0.85, 0.82), Vector3(q * 0.16, 1.2, 0.95)], [0.045, 0.04], 6)
		M.eye(k, Vector3(q * 0.17, 1.27, 0.97), 0.11)
	M.smile(k, Vector3(0, 0.72, 0.98), 0.1, 0.018, 0.04)
	k.push(Vector3(0, 0.78, -0.18), Vector3(0, 0, 90))
	k.paint(M.LILAC, 0.5).torus(0.42, 0.26, 26, 12, [M.LILAC, M.PINK])
	k.paint(M.PINK, 0.5).push(Vector3(0, 0.1, 0)).torus(0.24, 0.19, 20, 10).pop()
	k.push(Vector3(0, -0.1, 0)).torus(0.24, 0.19, 20, 10).pop()
	k.paint(M.SUN, 0.5).sph(Vector3(0.17, 0.33, 0.17), 14, 8)
	k.pop()
	o["deco_bigsnail"] = k
	k = MeshKit.new()
	k.push(Vector3(0, 0.85, 0), Vector3(0, 0, 14))
	k.paint(M.RED, 0.65).push(Vector3(0, -0.72, 0)).lathe([Vector2(0, 0), Vector2(0.3, 0.12), Vector2(0.62, 0.65), Vector2(0.72, 1.08), Vector2(0.55, 1.4), Vector2(0, 1.48)], 24).pop()
	for i in 26:
		var y := -0.5 + fmod(i * 0.7549, 1.0) * 1.05
		var a := i * 2.399
		var r := 0.7 * sin(clampf((y + 0.78) / 1.5, 0.0, 1.0) * PI * 0.62 + 0.18)
		k.paint(M.BULB, 0.5).push(Vector3(cos(a) * r, y, sin(a) * r)).sph(Vector3(0.045, 0.065, 0.045), 6, 5).pop()
	for i in 7:
		k.paint(GRASS2, 0.3).push(Vector3(0, 0.74, 0), Vector3(0, i * 51.4, 0)).push(Vector3(0, 0, 0.32), Vector3(22, 0, 0)).sph(Vector3(0.15, 0.045, 0.36), 10, 5).pop().pop()
	k.rod(Vector3(0, 0.74, 0), Vector3(0.1, 1.1, 0), 0.06, 7)
	k.pop()
	o["deco_berry"] = k
	k = MeshKit.new()
	k.paint(GRASS2, 0.3).tube([Vector3(-0.4, 0, -0.3), Vector3(-0.3, 0.6, -0.15), Vector3(-0.05, 1.05, 0.1)], [0.08, 0.07, 0.05], 8)
	k.push(Vector3(0.1, 1.12, 0.15), Vector3(16, 0, -8))
	k.paint(GRASS, 0.45).sph(Vector3(0.66, 0.07, 0.85), 22, 8)
	k.paint(GRASS.lightened(0.18), 0.45).push(Vector3(0, 0.045, 0)).sph(Vector3(0.035, 0.04, 0.8), 6, 12).pop()
	k.paint(FOAM, 0.98, 0.12).push(Vector3(0.05, 0.28, 0.12)).sph(Vector3(0.34, 0.27, 0.34), 20, 12).pop()
	k.paint(M.WHITE, 0.98, 0.7).push(Vector3(0.14, 0.44, 0.3)).ball(0.06, 8).pop()
	for e: Array in [[-0.3, -0.35, 0.12], [0.3, -0.45, 0.09]]:
		k.paint(FOAM, 0.98, 0.12).push(Vector3(e[0], 0.1, e[1])).ball(e[2], 10).pop()
	k.pop()
	o["deco_dewleaf"] = k

	k = MeshKit.new()
	_daisy(k, Vector3(0, 0, 0), 1.7, 0.5)
	_blade(k, Vector3(0.2, 0, 0.12), 70, 1.35, 0.1, GRASS)
	_blade(k, Vector3(-0.2, 0, 0.1), -60, 1.1, 0.1, GRASS2)
	_blade(k, Vector3(0.02, 0, 0.25), 5, 0.8, 0.1, GRASS)
	o["kit_garden"] = k
	for i in 3:
		k = MeshKit.new()
		_ant(k, Vector3.ZERO, 1.0, i + 1)
		o["life_ant%d" % i] = k

	k = MeshKit.new()
	_car2(k, GRASS, M.SUN)
	_ladybug(k, Vector3(0, 0.68, 0.1), 1.35)
	_daisy(k, Vector3(-0.45, 0.6, -1.15), 1.5, 0.5)
	_daisy(k, Vector3(0.45, 0.6, -1.2), 1.2, 0.45, M.PINK)
	o["float_garden"] = k


# --- Unterwasserstadt ------------------------------------------------------------------------------

static func _coral(k: MeshKit, p: Vector3, s: float, c: Color, yaw := 0.0) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	k.paint(c, 0.35)
	k.tube([Vector3.ZERO, Vector3(0, 0.55, 0), Vector3(0.05, 1.0, 0)], [0.17, 0.13, 0.11], 8)
	for e: Array in [[0.5, 0.45, 1.25, 0.1], [-0.5, 0.35, 1.05, -0.15], [0.05, 0.95, 1.65, 0.05], [0.25, 0.7, 1.5, -0.3], [-0.3, 0.75, 1.45, 0.28]]:
		k.tube([Vector3(0, e[1], 0), Vector3(e[0] * 0.75, e[1] + 0.2, e[3]), Vector3(e[0], e[2], e[3])], [0.11, 0.1, 0.085], 7)
		k.push(Vector3(e[0], e[2], e[3])).ball(0.12, 8).pop()
	k.pop()


static func _fish(k: MeshKit, p: Vector3, s: float, c: Color, c2: Color, rot := Vector3.ZERO) -> void:
	k.push(p, rot, Vector3.ONE * s)
	k.paint(c, 0.7).sph(Vector3(0.2, 0.33, 0.45), 14, 9)
	for z: float in [-0.14, 0.14]:
		k.paint(c2, 0.6).push(Vector3(0, 0, z)).sph(Vector3(0.2, 0.325, 0.055), 14, 6).pop()
	k.paint(c2, 0.6).push(Vector3(0, 0, 0.0), Vector3(0, 0, 0)).push(Vector3(0, 0.36, -0.05), Vector3(-30, 0, 0)).sph(Vector3(0.035, 0.16, 0.24), 8, 6).pop().pop()
	for q: float in [-1.0, 1.0]:
		k.paint(c2, 0.6).push(Vector3(0, q * 0.17, -0.6), Vector3(q * 38, 0, 0)).sph(Vector3(0.035, 0.1, 0.24), 8, 6).pop()
		k.push(Vector3(q * 0.22, -0.06, 0.02), Vector3(0, q * -35, 0)).sph(Vector3(0.03, 0.09, 0.15), 8, 5).pop()
		M.eye(k, Vector3(q * 0.15, 0.09, 0.3), 0.075, Vector3(q * 0.7, 0.1, 0.6))
	k.pop()


static func _shell(k: MeshKit, p: Vector3, s: float, c: Color, rot := Vector3.ZERO) -> void:
	k.push(p, rot, Vector3.ONE * s)
	for i in 9:
		var a := deg_to_rad(-64 + i * 16)
		k.paint(c if i % 2 == 0 else c.lightened(0.35), 0.6).tube([Vector3(0, 0, 0.0), Vector3(sin(a) * 0.5, cos(a) * 0.55, 0.13), Vector3(sin(a) * 0.95, cos(a) * 1.05, 0.0)], [0.07, 0.13, 0.12], 8)
	k.paint(c, 0.6).push(Vector3(0, 0.0, 0)).rbox(Vector3(0.5, 0.2, 0.2), 0.08, 1).pop()
	k.pop()


static func _dome(k: MeshKit, p: Vector3, r: float, c: Color) -> void:
	k.paint(c, 0.5).push(p).lathe([Vector2(r * 1.12, 0), Vector2(r * 1.12, r * 0.18), Vector2(r, r * 0.28)], 24).pop()
	k.paint(Color("9fe8ff"), 0.95, 0.18).push(p + Vector3(0, r * 0.22, 0)).lathe([Vector2(r, 0), Vector2(r * 0.94, r * 0.38), Vector2(r * 0.7, r * 0.74), Vector2(r * 0.36, r * 0.95), Vector2(0, r)], 24).pop()
	for i in 4:
		var a := PI * i / 4.0
		var pts := []
		for j in 9:
			var b := PI * j / 8.0
			pts.push_back(p + Vector3(cos(b) * cos(a) * r * 1.01, r * 0.22 + sin(b) * r * 1.02, cos(b) * sin(a) * r * 1.01))
		k.paint(M.WHITE, 0.5).tube(pts, r * 0.045, 6)
	k.paint(M.GOLD, 0.8).push(p + Vector3(0, r * 1.26, 0)).ball(r * 0.12, 12).pop()


static func _tower(k: MeshKit, p: Vector3, r: float, h: float, c: Color) -> void:
	k.paint(c, 0.5).push(p).lathe([Vector2(r * 1.15, 0), Vector2(r, h * 0.2), Vector2(r * 0.9, h * 0.8), Vector2(r * 1.12, h * 0.94), Vector2(r * 1.12, h)], 20).pop()
	for i in 3:
		k.paint(M.GOLD, 0.8).push(p + Vector3(0, h * (0.28 + i * 0.24), r * 0.93), Vector3(90, 0, 0)).torus(r * 0.33, r * 0.09, 16, 6).pop()
		k.paint(M.BULB, 0.7, 0.8).push(p + Vector3(0, h * (0.28 + i * 0.24), r * 0.9)).sph(Vector3(r * 0.3, r * 0.3, r * 0.1), 14, 8).pop()
	_dome(k, p + Vector3(0, h, 0), r * 0.95, c.lightened(0.25))


static func _sea(o: Dictionary) -> void:
	var k := MeshKit.new()
	T._ground(k, Color("9fd8e0"), 2.9)
	_dome(k, Vector3(0, 0.2, 0), 1.55, M.LILAC)
	_tower(k, Vector3(-1.55, 0.15, -0.75), 0.58, 3.2, M.TEAL)
	_tower(k, Vector3(1.5, 0.15, -0.85), 0.52, 2.4, REEF)
	_tower(k, Vector3(0.1, 0.15, -1.6), 0.66, 4.3, Color("7a8cf0"))
	# Muscheltor
	_shell(k, Vector3(0, 0.25, 1.75), 0.98, SHELL, Vector3(-12, 0, 0))
	k.paint(DEEP, 0.6).push(Vector3(0, 0.55, 1.86)).sph(Vector3(0.34, 0.42, 0.12), 16, 10).pop()
	k.paint(M.BULB, 0.6, 0.8).push(Vector3(0, 0.52, 1.93)).sph(Vector3(0.23, 0.31, 0.08), 16, 10).pop()
	_coral(k, Vector3(-1.85, 0.15, 1.15), 0.85, REEF, 20)
	_coral(k, Vector3(1.9, 0.15, 0.95), 0.75, M.PINK, -30)
	_coral(k, Vector3(-2.2, 0.15, 0.2), 0.55, M.SUN, 70)
	k.paint(M.ORANGE, 0.4).push(Vector3(1.15, 0.27, 1.95), Vector3(-90, 0, 0)).prism(MeshKit.star(5, 0.34, 0.15), 0.12).pop()
	for i in 4:
		k.paint(FOAM, 0.95, 0.1).push(Vector3(-0.9 + i * 0.5, 0.3, 2.3 - (i % 2) * 0.2)).ball(0.09 + (i % 2) * 0.05, 10).pop()
	o["mark_sea"] = k
	# Fischschwarm umkreist die Stadt
	k = MeshKit.new()
	var cols := [[M.ORANGE, M.WHITE], [M.SUN, DEEP], [M.PINK, M.LILAC], [M.SKY, M.SUN]]
	for i in 7:
		var a := TAU * i / 7.0
		var r := 2.0 + (i % 3) * 0.35
		var c: Array = cols[i % 4]
		_fish(k, Vector3(cos(a) * r, sin(i * 1.7) * 0.6, sin(a) * r), 0.62 + (i % 2) * 0.2, c[0], c[1], Vector3(0, -rad_to_deg(a), 0))
	o["mark_sea_a"] = k

	k = MeshKit.new()
	k.paint(Color("b9a7d6"), 0.2).push(Vector3(0, 0.08, 0)).sph(Vector3(0.62, 0.2, 0.56), 14, 6).pop()
	_coral(k, Vector3(-0.1, 0.1, -0.05), 1.15, REEF, 0)
	_coral(k, Vector3(0.38, 0.1, 0.3), 0.55, M.SUN, 60)
	o["deco_coral"] = k
	k = MeshKit.new()
	k.paint(Color("8fa6b5"), 0.2).push(Vector3(0, 0.06, 0)).sph(Vector3(0.6, 0.16, 0.55), 14, 6).pop()
	for i in 6:
		var a := i * 1.05
		var h := 1.7 + (i * 3 % 4) * 0.35
		var pts := []
		for j in 7:
			var t := j / 6.0
			pts.push_back(Vector3(cos(a) * 0.32 + sin(t * 6.0 + i) * 0.13, t * h, sin(a) * 0.32 + cos(t * 5.0 + i) * 0.08))
		k.paint([Color("3fae6a"), Color("63c58a"), Color("2f8f7a")][i % 3], 0.4).tube(pts, [0.09, 0.13, 0.11, 0.13, 0.1, 0.09, 0.02], 6)
	o["deco_seaweed"] = k
	k = MeshKit.new()
	k.paint(Color("f3dba6"), 0.2).push(Vector3(0, 0.04, 0)).sph(Vector3(0.75, 0.12, 0.62), 14, 6).pop()
	_shell(k, Vector3(0, 0.22, -0.3), 0.95, SHELL, Vector3(-14, 0, 0))
	_shell(k, Vector3(0, 0.16, -0.22), 0.85, SHELL, Vector3(82, 0, 0))
	k.paint(M.WHITE, 0.98, 0.3).push(Vector3(0, 0.52, 0.12)).ball(0.27, 18).pop()
	o["deco_pearl"] = k
	k = MeshKit.new()
	k.paint(M.CORAL, 0.5).push(Vector3(0, 0.95, 0)).sph(Vector3(0.56, 0.62, 0.52), 22, 14).pop()
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		k.paint(M.CORAL, 0.5).tube([Vector3(cos(a) * 0.3, 0.55, sin(a) * 0.3), Vector3(cos(a) * 0.55, 0.18, sin(a) * 0.55), Vector3(cos(a) * 0.82, 0.1, sin(a) * 0.82), Vector3(cos(a + 0.25) * 0.9, 0.34, sin(a + 0.25) * 0.9)], [0.17, 0.14, 0.1, 0.05], 8)
	for i in 4:
		k.paint(M.SUN, 0.5).push(Vector3(-0.28 + i * 0.19, 1.42 - absf(i - 1.5) * 0.09, 0.22)).sph(Vector3(0.06, 0.05, 0.05), 8, 5).pop()
	for q: float in [-1.0, 1.0]:
		M.eye(k, Vector3(q * 0.2, 1.02, 0.45), 0.13)
	M.smile(k, Vector3(0, 0.76, 0.5), 0.12, 0.022, 0.04)
	k.paint(M.DARK, 0.5).push(Vector3(0, 1.55, 0)).cyl(0.36, 0.05, 0.02, 18).pop()
	k.push(Vector3(0, 1.58, 0)).cyl(0.23, 0.36, 0.03, 18).pop()
	k.paint(M.SUN, 0.5).push(Vector3(0, 1.62, 0)).cyl(0.24, 0.08, 0.01, 18).pop()
	o["deco_krakel"] = k
	k = MeshKit.new()
	k.paint(M.GOLD, 0.75).push(Vector3(0, 0.0, 0)).lathe([Vector2(0.62, 0), Vector2(0.66, 0.12), Vector2(0.5, 0.42), Vector2(0.44, 0.5)], 24).pop()
	k.push(Vector3(0, 1.0, 0)).ball(0.62, 24).pop()
	for i in 4:
		k.push(Vector3.ZERO, Vector3(0, i * 90, 0))
		k.paint(M.GOLD.darkened(0.15), 0.75).push(Vector3(0, 1.02, 0.56), Vector3(90, 0, 0)).torus(0.3 if i == 0 else 0.2, 0.07, 20, 7).pop()
		k.paint(Color("8fe0ff"), 0.95, 0.35).push(Vector3(0, 1.02, 0.55)).sph(Vector3(0.28, 0.28, 0.1) if i == 0 else Vector3(0.18, 0.18, 0.08), 16, 8).pop()
		k.paint(M.GOLD.darkened(0.15), 0.75).push(Vector3(0.36, 0.2, 0.42)).ball(0.07, 8).pop()
		k.pop()
	k.paint(M.GOLD.darkened(0.15), 0.75).push(Vector3(0, 1.66, 0)).torus(0.12, 0.045, 14, 6).pop()
	o["deco_diver"] = k
	k = MeshKit.new()
	k.paint(Color("8fa6b5"), 0.2).push(Vector3(0, 0.08, 0)).sph(Vector3(0.55, 0.2, 0.5), 12, 6).pop()
	k.paint(Color("6f8796"), 0.2).push(Vector3(0.1, 0.2, 0)).lathe([Vector2(0.3, 0), Vector2(0.22, 0.45), Vector2(0.14, 0.5)], 12).pop()
	for i in 9:
		var t := i / 8.0
		k.paint(FOAM if i % 2 == 0 else Color("a9e9ff"), 0.98, 0.35).push(Vector3(0.1 + sin(i * 1.9) * 0.22, 0.75 + t * 1.6, cos(i * 2.3) * 0.18)).ball(0.09 + t * 0.1 + (i % 3) * 0.02, 12).pop()
	o["deco_bubbler"] = k

	k = MeshKit.new()
	_coral(k, Vector3(0, 0, 0), 0.85, M.PINK, 20)
	_shell(k, Vector3(0.24, 0.05, 0.32), 0.34, SHELL, Vector3(-20, 15, 0))
	for i in 3:
		k.paint(FOAM, 0.95, 0.35).push(Vector3(-0.2 + i * 0.12, 1.5 + i * 0.32, 0.1)).ball(0.09 + i * 0.03, 10).pop()
	o["kit_sea"] = k
	for i in 3:
		k = MeshKit.new()
		_fish(k, Vector3.ZERO, 1.0, cols[i][0], cols[i][1])
		o["life_fish%d" % i] = k
	k = MeshKit.new()
	k.paint(M.LILAC, 0.7, 0.35).lathe([Vector2(0.5, 0), Vector2(0.52, 0.1), Vector2(0.4, 0.4), Vector2(0.2, 0.54), Vector2(0, 0.58)], 20)
	k.paint(M.PINK, 0.6, 0.3).torus(0.48, 0.06, 20, 6)
	for i in 6:
		var a := TAU * i / 6.0
		k.paint(M.PINK if i % 2 == 0 else M.WHITE, 0.6, 0.3).tube([Vector3(cos(a) * 0.3, 0.05, sin(a) * 0.3), Vector3(cos(a) * 0.38, -0.4, sin(a) * 0.3), Vector3(cos(a) * 0.26, -0.8, sin(a) * 0.36), Vector3(cos(a) * 0.34, -1.15, sin(a) * 0.3)], [0.05, 0.045, 0.035, 0.015], 5)
	for q: float in [-1.0, 1.0]:
		M.eye(k, Vector3(q * 0.17, 0.22, 0.42), 0.08)
	o["life_jelly"] = k

	k = MeshKit.new()
	_car2(k, M.TEAL, M.SKY)
	k.paint(M.SUN, 0.6).push(Vector3(0, 1.32, -0.1)).sph(Vector3(0.62, 0.62, 1.2), 24, 14).pop()
	for z: float in [-0.5, 0.05, 0.6]:
		for q: float in [-1.0, 1.0]:
			k.paint(M.CORAL, 0.6).push(Vector3(q * 0.58, 1.36, z), Vector3(0, 0, 90)).torus(0.18, 0.05, 16, 6).pop()
			k.paint(Color("9fe8ff"), 0.95, 0.3).push(Vector3(q * 0.57, 1.36, z)).sph(Vector3(0.07, 0.17, 0.17), 12, 8).pop()
	k.paint(M.CORAL, 0.6).push(Vector3(0, 1.85, -0.1)).cyl(0.3, 0.36, 0.06, 18).pop()
	k.tube([Vector3(0, 2.1, -0.1), Vector3(0, 2.6, -0.1), Vector3(0, 2.68, 0.12)], 0.07, 8)
	for i in 4:
		k.push(Vector3(0, 1.32, -1.38), Vector3(0, 0, i * 90)).push(Vector3(0.22, 0, 0)).sph(Vector3(0.22, 0.1, 0.05), 10, 6).pop().pop()
	o["float_sea"] = k
