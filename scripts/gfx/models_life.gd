class_name ModelsLife
extends RefCounted
## Schmutz, Absperrungen, Werkzeug, Hotels und alles, womit die Besucher anreisen.

const M := preload("res://scripts/gfx/models.gd")
const PANE := Color("ffe39a")


static func add(o: Dictionary) -> void:
	_dirt(o)
	_works(o)
	_toilet(o)
	_hotels(o)
	_travel(o)


# --- Schmutz ---------------------------------------------------------------------------

static func _dirt(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.push(Vector3(0, 0.15, 0), Vector3(0, 0, 82)).lathe([Vector2(0, 0), Vector2(0.13, 0), Vector2(0.19, 0.48), Vector2(0.17, 0.48), Vector2(0.11, 0.05)], 14, [M.RED, M.WHITE]).pop()
	k.paint(M.SKY, 0.4).rod(Vector3(-0.42, 0.14, 0.02), Vector3(-0.78, 0.2, 0.1), 0.025, 6)
	k.paint(Color("8a5a3a"), 0.7).push(Vector3(-0.62, 0.012, 0.0)).sph(Vector3(0.24, 0.018, 0.17), 14, 4).pop()
	o["litter_cup"] = k
	# zerknülltes Papier und Pommesschale
	k = MeshKit.new()
	k.paint(M.SUN, 0.3).push(Vector3(0, 0.1, 0), Vector3(12, 25, 8)).rbox(Vector3(0.46, 0.16, 0.34), 0.05, 1).pop()
	k.paint(M.RED, 0.3).push(Vector3(0.05, 0.2, -0.17), Vector3(-50, 25, 0)).rbox(Vector3(0.46, 0.04, 0.32), 0.015, 1).pop()
	for i in 3:
		k.paint(Color("ffe08a"), 0.2).push(Vector3(-0.3 + i * 0.1, 0.03, 0.3 - i * 0.05), Vector3(0, 40 + i * 50, 0)).rbox(Vector3(0.24, 0.05, 0.05), 0.01, 1).pop()
	k.paint(M.WHITE, 0.2).push(Vector3(0.38, 0.1, 0.16), Vector3(20, 0, 30)).sph(Vector3(0.13, 0.1, 0.11), 6, 4).pop()
	o["litter_paper"] = k
	# Bananenschale
	k = MeshKit.new()
	k.paint(Color("ffd62e"), 0.4).push(Vector3(0, 0.1, 0)).sph(Vector3(0.09, 0.12, 0.09), 8, 6).pop()
	for i in 4:
		var a := TAU * i / 4.0 + 0.4
		var d := Vector3(cos(a), 0, sin(a))
		k.paint(Color("ffd62e") if i % 2 == 0 else Color("fff0a0"), 0.4).tube([Vector3(0, 0.18, 0), d * 0.16 + Vector3(0, 0.17, 0), d * 0.34 + Vector3(0, 0.05, 0), d * 0.48 + Vector3(0, 0.03, 0)], [0.05, 0.075, 0.07, 0.02], 7)
	k.paint(M.WOOD2, 0.2).push(Vector3(0, 0.24, 0)).cyl(0.03, 0.06, 0.01, 6).pop()
	o["litter_peel"] = k
	# Kotzfleck: grün, mit Bröckchen
	k = MeshKit.new()
	var g1 := Color("a4d63a")
	var g2 := Color("c9ea62")
	k.paint(g1, 0.85).lit(0.95).push(Vector3(0, 0.0, 0)).sph(Vector3(0.52, 0.055, 0.42), 18, 5).pop()
	for i in 7:
		var a := i * 2.4
		var r := 0.42 + (i % 3) * 0.12
		k.paint(g1, 0.85).lit(0.95).push(Vector3(cos(a) * r, 0, sin(a) * r * 0.85)).sph(Vector3(0.17 - (i % 3) * 0.03, 0.045, 0.15 - (i % 2) * 0.03), 10, 4).pop()
	k.paint(g2, 0.9).lit(0.95).push(Vector3(-0.06, 0.035, 0.03)).sph(Vector3(0.34, 0.045, 0.26), 14, 4).pop()
	for i in 8:
		var a := i * 1.9
		k.paint([M.ORANGE, Color("ffefb0"), M.RED][i % 3], 0.5).push(Vector3(cos(a) * (0.12 + i * 0.035), 0.07, sin(a) * (0.1 + i * 0.03))).rbox(Vector3(0.07, 0.05, 0.06), 0.02, 1).pop()
	o["litter_sick"] = k
	# Pfütze
	k = MeshKit.new()
	var y1 := Color("ffd93a")
	k.paint(y1, 1.0).lit(0.95).sph(Vector3(0.5, 0.03, 0.4), 20, 4)
	for e: Array in [[0.44, 0.16, 0.2], [-0.42, -0.14, 0.24], [0.1, 0.4, 0.17], [-0.2, 0.36, 0.13], [0.62, -0.24, 0.09], [-0.66, 0.16, 0.08]]:
		k.push(Vector3(e[0], 0, e[1])).sph(Vector3(e[2], 0.028, e[2] * 0.85), 12, 4).pop()
	k.paint(Color("fff3a8"), 1.0).lit(0.95).push(Vector3(-0.14, 0.022, -0.1)).sph(Vector3(0.18, 0.02, 0.09), 10, 4).pop()
	o["litter_pee"] = k
	# Mief: Wellen, die über dem Dreck stehen
	k = MeshKit.new()
	for i in 3:
		var pts := []
		for j in 7:
			pts.push_back(Vector3(-0.22 + i * 0.22 + sin(j * 1.25 + i) * 0.06, 0.35 + j * 0.11 + (i % 2) * 0.12, 0.0))
		k.paint(Color("8fd14a"), 0.3, 0.3).tube(pts, [0.01, 0.028, 0.034, 0.034, 0.03, 0.024, 0.008], 5)
	o["litter_stink"] = k
	# Müllberg auf einem vollen Müllmonster
	k = MeshKit.new()
	for i in 7:
		var a := i * 2.4
		k.paint([M.RED, M.SUN, M.WHITE, M.SKY, Color("b98a5a")][i % 5], 0.3).push(Vector3(cos(a) * 0.2, 1.02 + (i % 3) * 0.11, sin(a) * 0.18), Vector3(i * 40, i * 70, i * 25)).rbox(Vector3(0.24, 0.2, 0.2), 0.05, 1).pop()
	o["bin_pile"] = k
	# Achtung, frisch gewischt
	k = MeshKit.new()
	for s: float in [-1.0, 1.0]:
		k.paint(M.SUN, 0.5).push(Vector3(0, 0.36, s * 0.13), Vector3(s * -18, 0, 0)).rbox(Vector3(0.42, 0.74, 0.05), 0.04, 2).pop()
		k.paint(M.DARK, 0.4).push(Vector3(0, 0.42, s * 0.145), Vector3(s * -18, 0, 0)).prism(PackedVector2Array([Vector2(-0.13, -0.12), Vector2(0.13, -0.12), Vector2(0, 0.13)]), 0.05).pop()
	k.paint(Color("9fe3ff"), 1.0).lit(0.95).push(Vector3(0.35, 0.0, 0.3)).sph(Vector3(0.42, 0.02, 0.3), 16, 4).pop()
	o["work_wet"] = k


# --- Absperren und Reparieren --------------------------------------------------------------

static func _works(o: Dictionary) -> void:
	# Absperrband, 2 m
	var k := MeshKit.new()
	for s: float in [-1.0]:
		k.paint(M.DARK, 0.3).push(Vector3(s * 1.0, 0, 0)).cyl(0.15, 0.07, 0.02, 12).pop()
		k.lathe([Vector2(0.0, 0.0), Vector2(0.001, 0.0)], 3)
		k.paint(M.ORANGE, 0.5).push(Vector3(s * 1.0, 0.05, 0)).cyl(0.05, 0.95, 0.02, 10).pop()
		k.paint(M.WHITE, 0.5).push(Vector3(s * 1.0, 0.6, 0)).cyl(0.056, 0.16, 0.01, 10).pop()
		k.paint(M.RED, 0.6, 0.6).push(Vector3(s * 1.0, 1.05, 0)).ball(0.075, 10).pop()
	for h: float in [0.5, 0.86]:
		for i in 8:
			k.paint(M.RED if i % 2 == 0 else M.WHITE, 0.4, 0.15).push(Vector3(-0.875 + i * 0.25, h - 0.05 * sin((i + 0.5) / 8.0 * PI), 0)).rbox(Vector3(0.252, 0.13, 0.025), 0.004, 1).pop()
	o["work_tape"] = k
	# Schranke mit Blinklichtern vor dem Eingang
	k = MeshKit.new()
	for s: float in [-1.0, 1.0]:
		k.paint(M.WHITE, 0.4).push(Vector3(s * 0.72, 0.5, 0)).rbox(Vector3(0.09, 1.0, 0.09), 0.02, 1).pop()
		k.push(Vector3(s * 0.72, 0.05, 0)).rbox(Vector3(0.12, 0.09, 0.6), 0.03, 1).pop()
		k.paint(M.SUN, 0.8, 1.4).push(Vector3(s * 0.72, 1.1, 0)).ball(0.11, 12).pop()
	for h: float in [0.42, 0.78]:
		for i in 7:
			k.paint(M.RED if i % 2 == 0 else M.WHITE, 0.4, 0.15).push(Vector3(-0.78 + i * 0.26, h, 0.05)).rbox(Vector3(0.262, 0.22, 0.05), 0.006, 1).pop()
	o["work_barrier"] = k
	# Pylon
	k = MeshKit.new()
	k.paint(M.ORANGE, 0.5).push(Vector3(0, 0.03, 0)).rbox(Vector3(0.42, 0.06, 0.42), 0.02, 1).pop()
	k.push(Vector3(0, 0.05, 0)).lathe([Vector2(0.16, 0), Vector2(0.12, 0.2)], 14).pop()
	k.paint(M.WHITE, 0.6, 0.2).push(Vector3(0, 0.25, 0)).lathe([Vector2(0.122, 0), Vector2(0.085, 0.17)], 14).pop()
	k.paint(M.ORANGE, 0.5).push(Vector3(0, 0.42, 0)).lathe([Vector2(0.084, 0), Vector2(0.035, 0.24), Vector2(0, 0.26)], 14).pop()
	o["work_cone"] = k
	# Schild
	k = MeshKit.new()
	k.paint(M.WOOD, 0.3).push(Vector3(0, 0.75, -0.05)).rbox(Vector3(0.1, 1.5, 0.08), 0.03, 1).pop()
	k.paint(M.RED, 0.5).push(Vector3(0, 1.72, 0)).rbox(Vector3(1.9, 0.62, 0.1), 0.14, 2).pop()
	k.paint(M.WHITE, 0.5, 0.35).push(Vector3(0, 1.72, 0.03)).rbox(Vector3(1.74, 0.46, 0.1), 0.1, 2).pop()
	o["work_board"] = k
	# Rollladen vor der Theke
	k = MeshKit.new()
	for i in 6:
		k.paint([Color("aeb6cc"), Color("c9d0e2")][i % 2], 0.6).push(Vector3(0, 1.0 + i * 0.165, 0)).rbox(Vector3(1.62, 0.17, 0.07), 0.03, 1).pop()
	k.paint(M.RED, 0.5).push(Vector3(0, 1.42, 0.05), Vector3(0, 0, 9)).rbox(Vector3(0.78, 0.4, 0.05), 0.08, 2).pop()
	o["work_shutter"] = k
	# Werkzeugkiste mit Leiter
	k = MeshKit.new()
	k.paint(M.RED, 0.5).push(Vector3(0.5, 0.16, 0.2), Vector3(0, 20, 0)).rbox(Vector3(0.52, 0.28, 0.28), 0.05, 2).pop()
	k.paint(Color("8d97b8"), 0.8).push(Vector3(0.5, 0.36, 0.2), Vector3(0, 20, 0)).rbox(Vector3(0.3, 0.05, 0.06), 0.02, 1).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.SUN, 0.4).rod(Vector3(-0.5 + s * 0.2, 0, 0.25), Vector3(-0.5 + s * 0.16, 1.9, -0.25), 0.035, 6)
	for i in 6:
		var f := (i + 0.6) / 6.4
		k.paint(M.SUN, 0.4).rod(Vector3(-0.69, f * 1.9, 0.25 - f * 0.5), Vector3(-0.31, f * 1.9, 0.25 - f * 0.5), 0.025, 6)
	o["work_kit"] = k
	# Gerüstturm für Umbauten
	k = MeshKit.new()
	for x: float in [-0.8, 0.8]:
		for z: float in [-0.45, 0.45]:
			k.paint(M.SUN, 0.5).rod(Vector3(x, 0, z), Vector3(x, 4.4, z), 0.05, 7)
	for i in 3:
		k.paint(M.WOOD, 0.2).push(Vector3(0, 1.35 + i * 1.4, 0)).rbox(Vector3(1.8, 0.1, 1.0), 0.03, 1).pop()
		k.paint(M.ORANGE, 0.5).rod(Vector3(-0.8, 0.05 + i * 1.4, 0.45), Vector3(0.8, 1.35 + i * 1.4, 0.45), 0.035, 6)
	k.paint(M.CORAL, 0.4).push(Vector3(0.3, 2.95, 0)).rbox(Vector3(0.5, 0.3, 0.35), 0.05, 1).pop()
	o["work_scaffold"] = k


static func _toilet(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(M.STONE.lerp(M.CREAM, 0.6), 0.2).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.05).pop()
	var blue := Color("8fd8ff")
	k.paint(blue, 0.4).push(Vector3(0, 0.95, -0.52)).rbox(Vector3(1.7, 1.8, 0.66), 0.14, 3).pop()
	for x: float in [-0.79, 0.0, 0.79]:
		k.paint(blue, 0.4).push(Vector3(x, 0.95, 0.24)).rbox(Vector3(0.13, 1.8, 1.02), 0.05, 2).pop()
	k.push(Vector3(0, 1.72, 0.22)).rbox(Vector3(1.7, 0.3, 1.06), 0.12, 3).pop()
	for s: float in [-1.0, 1.0]:
		# Kabine: Boden, Rückwand, Klo
		k.paint(Color("fff0d8"), 0.3).lit(0.85).push(Vector3(s * 0.4, 0.95, -0.17)).rbox(Vector3(0.66, 1.4, 0.04), 0.01, 1).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.1, 0.12)).cyl(0.15, 0.34, 0.04, 14, 0.19).pop()
		k.paint([M.PINK, M.BLUE][int(s > 0)], 0.6).push(Vector3(s * 0.4, 0.47, 0.12), Vector3(90, 0, 0)).torus(0.13, 0.04, 16, 6).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.62, -0.08)).rbox(Vector3(0.34, 0.34, 0.14), 0.04, 1).pop()
	k.push(Vector3(0, 2.4, -0.55), Vector3(90, 0, 0))
	k.paint(M.WHITE, 0.2).lathe([Vector2(0.24, 0), Vector2(0.55, 0), Vector2(0.6, 0.05), Vector2(0.6, 1.05), Vector2(0.55, 1.1), Vector2(0.24, 1.1), Vector2(0.24, 0)], 26)
	k.paint(Color("d9a873"), 0.2).lathe([Vector2(0.25, 0.02), Vector2(0.25, 1.09)], 18)
	k.pop()
	k.paint(M.WHITE, 0.2).push(Vector3(0.59, 2.05, 0.0)).rbox(Vector3(0.05, 0.8, 1.0), 0.02, 1).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.DARK, 0.7).push(Vector3(s * 0.4, 2.5, 0.56)).ball(0.06, 8).pop()
	o["shop_toilet"] = k
	for i in 2:
		k = MeshKit.new()
		var c: Color = [M.PINK, M.BLUE][i]
		var s: float = [1.0, -1.0][i]          # Angel außen, Klinke innen
		k.paint(c, 0.4).push(Vector3(s * 0.32, 0.72, 0)).rbox(Vector3(0.64, 1.34, 0.07), 0.04, 2).pop()
		k.paint(M.GOLD, 0.8).push(Vector3(s * 0.54, 0.72, 0.07)).ball(0.05, 8).pop()
		_child(k, Vector3(s * 0.32, 0.78, 0.045), 1.0, i == 0)
		o["toilet_door%d" % i] = k


## Weißes Türbild: Mädchen mit Zöpfen und Kleid oder Junge mit Kappe und Hose.
static func _child(k: MeshKit, at: Vector3, z: float, girl: bool) -> void:
	k.push(at, Vector3.ZERO, Vector3.ONE * z)
	k.paint(M.WHITE, 0.4, 0.35).push(Vector3(0, 0.34, 0)).sph(Vector3(0.095, 0.095, 0.03), 14, 8).pop()
	if girl:
		for x: float in [-1.0, 1.0]:
			k.push(Vector3(x * 0.135, 0.32, 0)).sph(Vector3(0.045, 0.075, 0.025), 9, 6).pop()
		k.prism(PackedVector2Array([Vector2(-0.17, -0.12), Vector2(0.17, -0.12), Vector2(0.06, 0.22), Vector2(-0.06, 0.22)]), 0.03)
	else:
		k.push(Vector3(0.05, 0.40, 0)).rbox(Vector3(0.24, 0.05, 0.03), 0.015, 1).pop()
		k.push(Vector3(0, 0.12, 0)).rbox(Vector3(0.2, 0.2, 0.03), 0.02, 1).pop()
	for x: float in [-1.0, 1.0]:
		k.push(Vector3(x * 0.055, -0.13, 0)).rbox(Vector3(0.07, 0.24 if not girl else 0.16, 0.03), 0.015, 1).pop()
	k.pop()


# --- Hotels --------------------------------------------------------------------------------

static func _pane(k: MeshKit, p: Vector3, r: float, rot := 0.0) -> void:
	k.push(p, Vector3(0, rot, 0))
	k.paint(PANE, 0.9, 1.0).sph(Vector3(r, r * 1.15, 0.06), 14, 8)
	k.paint(M.CREAM, 0.4).push(Vector3.ZERO, Vector3(90, 0, 0), Vector3(1, 1, 1.15)).torus(r, 0.055, 18, 6).pop()
	k.rod(Vector3(-r, 0, 0.05), Vector3(r, 0, 0.05), 0.025, 5)
	k.rod(Vector3(0, -r * 1.1, 0.05), Vector3(0, r * 1.1, 0.05), 0.025, 5)
	k.pop()


static func _door(k: MeshKit, p: Vector3, c: Color) -> void:
	k.push(p)
	k.paint(M.CREAM, 0.4).push(Vector3(0, 0.0, 0)).prism(PackedVector2Array([Vector2(-0.62, 0), Vector2(-0.62, 1.3), Vector2(-0.45, 1.72), Vector2(0, 1.92), Vector2(0.45, 1.72), Vector2(0.62, 1.3), Vector2(0.62, 0)]), 0.12).pop()
	k.paint(c, 0.4).push(Vector3(0, 0.0, 0.07)).prism(PackedVector2Array([Vector2(-0.48, 0), Vector2(-0.48, 1.24), Vector2(-0.34, 1.58), Vector2(0, 1.74), Vector2(0.34, 1.58), Vector2(0.48, 1.24), Vector2(0.48, 0)]), 0.1).pop()
	k.paint(M.GOLD, 0.8).push(Vector3(0.32, 0.8, 0.15)).ball(0.07, 10).pop()
	k.paint(PANE, 0.9, 1.2).push(Vector3(0, 1.3, 0.12)).sph(Vector3(0.16, 0.18, 0.04), 12, 6).pop()
	k.pop()


static func _ground(k: MeshKit, w: float, d: float, c: Color) -> void:
	k.paint(c, 0.15).lit(0.9).push(Vector3(0, 0.05, 0)).rbox(Vector3(w * 2.0 - 0.1, 0.1, d * 2.0 - 0.1), 0.05, 2).pop()
	k.paint(M.STONE.lerp(M.CREAM, 0.6), 0.2).lit(0.9).push(Vector3(0, 0.09, d - 0.75)).rbox(Vector3(1.7, 0.08, 1.45), 0.04, 2).pop()


static func _hotels(o: Dictionary) -> void:
	# Zeltplatz 3x3: vier Zelte rund ums Lagerfeuer
	var k := MeshKit.new()
	_ground(k, 3, 3, Color("a7d86a"))
	for e: Array in [[-1.75, -1.7, 35.0, M.CORAL, M.CREAM], [1.75, -1.7, -35.0, M.SKY, M.CREAM], [-1.95, 0.9, 80.0, M.SUN, M.ORANGE], [1.95, 0.9, -80.0, M.LILAC, M.PINK]]:
		k.push(Vector3(e[0], 0.1, e[1]), Vector3(0, e[2], 0))
		k.lathe([Vector2(1.12, 0), Vector2(0.62, 1.05), Vector2(0.1, 2.15), Vector2(0, 2.2)], 16, [e[3], e[4]])
		k.paint(M.DARK, 0.1).push(Vector3(0, 0, 0.86), Vector3(-26, 0, 0)).prism(PackedVector2Array([Vector2(-0.32, 0), Vector2(0.32, 0), Vector2(0, 1.12)]), 0.1).pop()
		k.paint(PANE, 0.6, 1.3).push(Vector3(0, 0.32, 0.86)).sph(Vector3(0.13, 0.2, 0.04), 10, 6).pop()
		k.paint(M.WOOD2, 0.2).rod(Vector3(0, 2.0, 0), Vector3(0, 2.6, 0), 0.035, 6)
		k.paint(M.GOLD, 0.6).push(Vector3(0, 2.68, 0)).prism(MeshKit.star(5, 0.17, 0.08), 0.06).pop()
		k.pop()
	for i in 7:
		var a := TAU * i / 7.0
		k.paint(M.STONE, 0.2).push(Vector3(cos(a) * 0.55, 0.14, sin(a) * 0.55 - 0.3)).sph(Vector3(0.17, 0.12, 0.15), 8, 5).pop()
	for i in 3:
		k.paint(M.WOOD2, 0.2).push(Vector3(0, 0.2, -0.3), Vector3(0, i * 60, 0)).rod(Vector3(-0.36, 0, 0), Vector3(0.36, 0.06, 0), 0.07, 7).pop()
	k.paint(M.ORANGE, 0.5, 1.6).push(Vector3(0, 0.24, -0.3)).lathe([Vector2(0.24, 0), Vector2(0.27, 0.18), Vector2(0.12, 0.5), Vector2(0, 0.74)], 10).pop()
	k.paint(M.SUN, 0.5, 1.8).push(Vector3(0.03, 0.26, -0.2)).lathe([Vector2(0.15, 0), Vector2(0.16, 0.12), Vector2(0.06, 0.32), Vector2(0, 0.46)], 8).pop()
	k.paint(M.WOOD, 0.2).push(Vector3(0, 0.26, 0.75), Vector3(0, 0, 90)).cyl(0.17, 1.2, 0.05, 10).pop()
	o["hotel_tent"] = k

	# Pilzpension 3x4
	k = MeshKit.new()
	_ground(k, 3, 4, Color("9ad267"))
	k.push(Vector3(0, 0.1, -0.7))
	k.paint(Color("fff1d2"), 0.25).lathe([Vector2(2.05, 0), Vector2(1.85, 0.6), Vector2(1.72, 2.2), Vector2(1.95, 3.6), Vector2(2.3, 4.0)], 30)
	k.paint(Color("ffdcae"), 0.25).push(Vector3(0, 3.55, 0)).lathe([Vector2(1.9, 0.1), Vector2(3.0, 0.34), Vector2(3.05, 0.5)], 30).pop()
	k.paint(M.RED, 0.5).push(Vector3(0, 3.95, 0)).lathe([Vector2(3.05, 0), Vector2(3.0, 0.45), Vector2(2.6, 1.25), Vector2(1.75, 1.95), Vector2(0.8, 2.3), Vector2(0, 2.38)], 32).pop()
	for i in 11:
		var a := i * 2.4
		var t := 0.25 + (i % 4) * 0.2
		var r := lerpf(2.86, 1.0, t)
		var y := 3.95 + lerpf(0.55, 2.2, sqrt(t))
		k.paint(M.WHITE, 0.4).push(Vector3(cos(a) * r, y, sin(a) * r)).sph(Vector3(0.36, 0.2, 0.36), 12, 7).pop()
	for i in 6:
		var a: float = [35.0, -35.0, 80.0, -80.0, 150.0, -150.0][i]
		var b := deg_to_rad(a)
		_pane(k, Vector3(sin(b) * 1.8, 1.15 if i < 2 else 1.5, cos(b) * 1.8), 0.34, a)
		_pane(k, Vector3(sin(b) * 1.83, 2.75, cos(b) * 1.83), 0.32, a)
	_pane(k, Vector3(0, 2.85, 1.86), 0.4)
	_door(k, Vector3(0, 0, 1.92), M.LEAF2)
	k.pop()
	# kleiner Pilz als Anbau, Laternen, Briefkasten
	k.push(Vector3(2.05, 0.1, 1.9))
	k.paint(Color("fff1d2"), 0.25).lathe([Vector2(0.55, 0), Vector2(0.46, 0.9), Vector2(0.55, 1.5)], 18)
	k.paint(M.ORANGE, 0.5).push(Vector3(0, 1.4, 0)).lathe([Vector2(0.98, 0), Vector2(0.95, 0.18), Vector2(0.55, 0.65), Vector2(0, 0.82)], 20).pop()
	_pane(k, Vector3(0, 0.75, 0.48), 0.2)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.WOOD2, 0.3).push(Vector3(s * 1.1, 0.1, 3.2)).cyl(0.06, 1.2, 0.02, 8).pop()
		k.paint(M.BULB, 0.7, 1.7).push(Vector3(s * 1.1, 1.42, 3.2)).ball(0.18, 12).pop()
	o["hotel_shroom"] = k

	# Schlosshotel 5x4
	k = MeshKit.new()
	_ground(k, 5, 4, Color("a7d86a"))
	var wall := Color("ffd9ec")
	k.paint(wall, 0.3).lit(0.85).push(Vector3(0, 2.3, -1.1)).rbox(Vector3(6.4, 4.4, 4.0), 0.16, 2).pop()
	for i in 9:
		k.paint(M.CREAM, 0.3).push(Vector3(-3.0 + i * 0.75, 4.68, 0.82)).rbox(Vector3(0.42, 0.44, 0.3), 0.06, 1).pop()
	k.paint(wall.darkened(0.04), 0.3).lit(0.85).push(Vector3(0, 5.6, -1.6)).rbox(Vector3(3.0, 2.4, 2.4), 0.14, 2).pop()
	k.paint(M.LILAC, 0.5).push(Vector3(0, 6.75, -1.6), Vector3(0, 45, 0)).lathe([Vector2(2.5, 0), Vector2(1.2, 1.0), Vector2(0, 2.4)], 4).pop()
	for x: float in [-3.6, 3.6]:
		for z: float in [0.6, -2.9]:
			var h := 5.4 if z > 0 else 6.6
			k.push(Vector3(x, 0.1, z))
			k.paint(M.CREAM, 0.3).lathe([Vector2(1.0, 0), Vector2(0.92, 0.5), Vector2(0.88, h - 0.5), Vector2(1.08, h)], 24)
			k.push(Vector3(0, h - 0.02, 0)).lathe([Vector2(1.24, 0), Vector2(0.72, 1.1), Vector2(0.26, 2.4), Vector2(0, 3.0)], 22, [M.LILAC, M.PINK]).pop()
			k.paint(M.GOLD, 0.8, 0.4).push(Vector3(0, h + 3.05, 0)).ball(0.15, 10).pop()
			k.paint(M.SUN, 0.4).push(Vector3(0.28, h + 3.35, 0)).rbox(Vector3(0.55, 0.3, 0.04), 0.01, 1).pop()
			k.paint(M.WOOD2, 0.3).rod(Vector3(0, h + 3.0, 0), Vector3(0, h + 3.55, 0), 0.03, 6)
			if z > 0:
				for j in 3:
					_pane(k, Vector3(0, 1.1 + j * 1.55, 0.93), 0.27)
			k.pop()
	for i in 4:
		for j in 2:
			if j == 0 and (i == 1 or i == 2):
				continue
			_pane(k, Vector3(-2.1 + i * 1.4, 1.5 + j * 1.75, 0.93), 0.34)
	for i in 2:
		_pane(k, Vector3(-0.7 + i * 1.4, 5.75, -0.38), 0.32)
	_door(k, Vector3(0, 0.1, 0.96), M.BLUE)
	k.paint(M.CORAL, 0.3).lit(0.85).push(Vector3(0, 0.15, 2.4)).rbox(Vector3(1.2, 0.05, 2.9), 0.02, 1).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.LEAF2, 0.15).push(Vector3(s * 1.7, 0.1, 2.6)).lathe([Vector2(0.55, 0), Vector2(0.5, 0.4), Vector2(0, 1.7)], 12).pop()
		k.paint(M.GOLD, 0.7).push(Vector3(s * 0.85, 0.1, 3.4)).cyl(0.07, 0.85, 0.02, 8).pop()
		k.paint(M.GOLD, 0.7).push(Vector3(s * 0.85, 1.0, 3.4)).ball(0.12, 10).pop()
	o["hotel_castle"] = k


# --- Anreise ---------------------------------------------------------------------------------

static func _travel(o: Dictionary) -> void:
	# Luftschiff-Platz 3x3
	var k := MeshKit.new()
	_ground(k, 3, 3, Color("cfd6ea"))
	k.paint(M.WHITE, 0.4).lit(0.9).push(Vector3(0, 0.1, -0.4)).cyl(2.1, 0.08, 0.02, 34).pop()
	k.paint(M.CORAL, 0.4).lit(0.9).push(Vector3(0, 0.15, -0.4)).cyl(1.75, 0.06, 0.02, 34).pop()
	k.paint(M.WHITE, 0.5, 0.3).lit(0.9).push(Vector3(0, 0.24, -0.4), Vector3(-90, 0, 0)).prism(MeshKit.star(5, 1.1, 0.5), 0.06).pop()
	for i in 8:
		var a := TAU * i / 8.0
		k.paint(M.SUN, 0.7, 1.7).push(Vector3(cos(a) * 1.95, 0.24, sin(a) * 1.95 - 0.4)).ball(0.11, 10).pop()
	k.paint(M.WOOD, 0.3).push(Vector3(-2.45, 0.1, -2.4)).cyl(0.12, 3.6, 0.03, 10).pop()
	k.push(Vector3(-2.45, 3.5, -2.4), Vector3(0, 30, 80)).lathe([Vector2(0.3, 0), Vector2(0.16, 1.4)], 12, [M.RED, M.WHITE]).pop()
	o["travel_zeppelin"] = k
	k = MeshKit.new()
	k.push(Vector3(0, 3.6, 0), Vector3(90, 0, 0)).lathe([Vector2(0, -4.6), Vector2(0.7, -4.2), Vector2(1.6, -2.8), Vector2(2.05, -0.9), Vector2(2.05, 0.8), Vector2(1.7, 2.4), Vector2(1.0, 3.8), Vector2(0.4, 4.6), Vector2(0, 4.8)], 28, [M.CORAL, M.CREAM]).pop()
	for i in 4:
		var a := 45.0 + i * 90.0
		k.push(Vector3(0, 3.6, -3.7), Vector3(0, 0, a))
		k.paint(M.SKY, 0.4).push(Vector3(0, 1.3, 0)).rbox(Vector3(0.14, 1.7, 1.5), 0.06, 2).pop()
		k.pop()
	k.paint(M.WOOD, 0.3).push(Vector3(0, 0.62, 0.2)).rbox(Vector3(1.5, 1.05, 3.0), 0.3, 3).pop()
	k.paint(M.CREAM, 0.4).push(Vector3(0, 1.18, 0.2)).rbox(Vector3(1.62, 0.14, 3.12), 0.06, 2).pop()
	for i in 4:
		for s: float in [-1.0, 1.0]:
			k.paint(Color("a9e6ff"), 1.0, 0.8).push(Vector3(s * 0.75, 0.75, -0.8 + i * 0.68)).sph(Vector3(0.04, 0.2, 0.2), 10, 7).pop()
			k.paint(M.WOOD2, 0.2).rod(Vector3(s * 0.7, 1.2, -0.9 + i * 0.75), Vector3(s * 0.9, 1.95, -0.9 + i * 0.75), 0.03, 5)
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.75, 4.0, 3.35), 0.36, Vector3(s * 0.4, 0.05, 0.9))
	M.smile(k, Vector3(0, 3.0, 4.35), 0.4, 0.05, 0.25)
	o["zeppelin"] = k

	# Bus mit Gesicht, fährt in Richtung -X
	k = MeshKit.new()
	k.push(Vector3.ZERO, Vector3(0, -90, 0))
	k.paint(M.SUN, 0.6).push(Vector3(0, 1.15, 0)).rbox(Vector3(2.1, 1.5, 5.4), 0.34, 4).pop()
	k.paint(M.CORAL, 0.6).push(Vector3(0, 0.75, 0)).rbox(Vector3(2.16, 0.34, 5.46), 0.14, 2).pop()
	k.paint(M.WHITE, 0.5).push(Vector3(0, 1.98, 0)).rbox(Vector3(1.9, 0.24, 5.0), 0.1, 2).pop()
	for i in 5:
		for s: float in [-1.0, 1.0]:
			k.paint(Color("a9e6ff"), 1.0, 0.8).push(Vector3(s * 1.04, 1.42, -2.0 + i * 0.95)).rbox(Vector3(0.05, 0.56, 0.74), 0.02, 1).pop()
	for z: float in [-1.7, 1.7]:
		for s: float in [-1.0, 1.0]:
			k.paint(M.DARK, 0.3).push(Vector3(s * 0.92, 0.4, z), Vector3(0, 0, 90)).cyl(0.4, 0.2, 0.05, 18).pop()
			k.paint(M.WHITE, 0.5).push(Vector3(s * 1.06, 0.4, z), Vector3(0, 0, 90)).cyl(0.17, 0.06, 0.02, 12).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.52, 1.5, 2.62), 0.34, Vector3(s * 0.1, 0, 1))
		k.paint(M.BULB, 0.8, 1.6).push(Vector3(s * 0.75, 0.85, 2.7)).ball(0.13, 10).pop()
	M.smile(k, Vector3(0, 0.98, 2.72), 0.36, 0.045, 0.02)
	k.pop()
	o["travel_bus_car"] = k
	# Brücke und Straße, 4 m lang (längs X)
	k = MeshKit.new()
	k.paint(Color("8c91a8"), 0.1).lit(0.85).push(Vector3(0, 0.02, 0)).rbox(Vector3(4.02, 0.22, 3.4), 0.03, 1).pop()
	k.paint(M.CREAM, 0.3).lit(0.9).push(Vector3(0, 0.135, 0)).rbox(Vector3(1.7, 0.02, 0.16), 0.005, 1).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.CORAL if s > 0 else M.CORAL, 0.3).push(Vector3(0, 0.22, s * 1.66)).rbox(Vector3(4.02, 0.24, 0.2), 0.04, 1).pop()
		for i in 2:
			k.paint(M.WHITE, 0.4).push(Vector3(-1.0 + i * 2.0, 0.55, s * 1.66)).rbox(Vector3(0.12, 0.5, 0.12), 0.03, 1).pop()
		k.paint(M.SUN, 0.4).push(Vector3(0, 0.8, s * 1.66)).rbox(Vector3(4.02, 0.1, 0.12), 0.03, 1).pop()
	o["travel_road"] = k
	k = MeshKit.new()
	for s: float in [-1.0, 1.0]:
		k.paint(M.STONE, 0.2).push(Vector3(0, -4.0, s * 1.1)).cyl(0.34, 4.0, 0.05, 12).pop()
	o["travel_pile"] = k
	# Bushäuschen
	k = MeshKit.new()
	k.paint(M.SKY, 0.4).push(Vector3(0, 1.1, -0.55)).rbox(Vector3(3.0, 2.0, 0.12), 0.05, 2).pop()
	k.paint(M.CORAL, 0.5).push(Vector3(0, 2.25, 0), Vector3(7, 0, 0)).rbox(Vector3(3.4, 0.16, 1.7), 0.07, 2).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.WHITE, 0.5).push(Vector3(s * 1.45, 0, 0.55)).cyl(0.06, 2.2, 0.02, 8).pop()
	k.paint(M.WOOD, 0.3).push(Vector3(0, 0.45, -0.2)).rbox(Vector3(2.4, 0.1, 0.45), 0.04, 2).pop()
	k.paint(M.SUN, 0.5).push(Vector3(2.1, 0, 0.5)).cyl(0.05, 2.5, 0.02, 8).pop()
	k.paint(M.LEAF2, 0.5, 0.4).push(Vector3(2.1, 2.7, 0.5), Vector3(90, 0, 0)).cyl(0.36, 0.08, 0.02, 20).pop()
	k.paint(M.SUN, 0.5, 0.6).push(Vector3(2.1, 2.7, 0.59)).prism(MeshKit.star(5, 0.24, 0.11), 0.06).pop()
	o["travel_stop"] = k

	# Schwebebahn: Raupe auf einer Schiene, fährt in Richtung +X
	k = MeshKit.new()
	k.push(Vector3.ZERO, Vector3(0, 90, 0))
	for i in 3:
		var c: Color = [M.LEAF, M.MINT, M.SKY][i]
		var z := 2.9 - i * 2.9
		k.paint(c, 0.6).push(Vector3(0, 1.05, z)).rbox(Vector3(1.9, 1.7, 2.7), 0.6, 5).pop()
		k.paint(M.WHITE, 0.5).push(Vector3(0, 0.42, z)).rbox(Vector3(1.94, 0.26, 2.5), 0.12, 2).pop()
		for j in 2:
			for s: float in [-1.0, 1.0]:
				k.paint(Color("c9f1ff"), 1.0, 0.9).push(Vector3(s * 0.93, 1.25, z - 0.55 + j * 1.1)).sph(Vector3(0.06, 0.34, 0.38), 14, 8).pop()
		if i > 0:
			k.paint(M.DARK, 0.2).push(Vector3(0, 0.95, z + 1.45), Vector3(90, 0, 0)).cyl(0.5, 0.24, 0.05, 14).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.45, 1.5, 4.08), 0.3, Vector3(s * 0.15, 0.05, 1))
		k.paint(M.DARK, 0.4).rod(Vector3(s * 0.4, 1.8, 3.4), Vector3(s * 0.62, 2.45, 3.6), 0.04, 6)
		k.paint(M.CORAL, 0.6, 0.8).push(Vector3(s * 0.62, 2.5, 3.6)).ball(0.13, 10).pop()
	M.smile(k, Vector3(0, 0.95, 4.2), 0.34, 0.045, 0.08)
	k.pop()
	o["travel_train_car"] = k
	k = MeshKit.new()
	k.paint(M.WHITE, 0.4).push(Vector3(0, 0.0, 0)).rbox(Vector3(4.02, 0.36, 0.7), 0.06, 1).pop()
	k.paint(M.CORAL, 0.5).push(Vector3(0, -0.12, 0)).rbox(Vector3(4.02, 0.12, 0.76), 0.03, 1).pop()
	o["travel_rail"] = k
	k = MeshKit.new()
	k.paint(M.STONE.lerp(M.WHITE, 0.5), 0.3).push(Vector3(0, -7.0, 0)).cyl(0.3, 6.9, 0.03, 14).pop()
	k.paint(M.SUN, 0.5).push(Vector3(0, -0.42, 0)).rbox(Vector3(0.6, 0.28, 1.2), 0.1, 2).pop()
	o["travel_pylon"] = k
	# Bahnhof mit Rampe zum Weg hin
	k = MeshKit.new()
	k.paint(M.CREAM, 0.25).lit(0.85).push(Vector3(0, 0.6, 0)).rbox(Vector3(8.6, 1.2, 2.0), 0.1, 2).pop()
	k.paint(M.SUN, 0.4).push(Vector3(0, 1.22, 0.9)).rbox(Vector3(8.6, 0.06, 0.16), 0.02, 1).pop()
	k.paint(M.WOOD, 0.2).lit(0.85).push(Vector3(6.1, 0.55, 0), Vector3(0, 0, -17)).rbox(Vector3(4.3, 0.14, 1.9), 0.04, 1).pop()
	for x: float in [-3.6, 0.0, 3.6]:
		k.paint(M.CORAL, 0.5).push(Vector3(x, 1.2, -0.7)).cyl(0.1, 2.7, 0.02, 10).pop()
	k.paint(M.SKY, 0.4).push(Vector3(0, 4.0, 0.1), Vector3(-6, 0, 0)).rbox(Vector3(9.0, 0.2, 2.9), 0.09, 2).pop()
	k.paint(M.WHITE, 0.4).push(Vector3(0, 4.14, 0.1), Vector3(-6, 0, 0)).rbox(Vector3(8.0, 0.14, 2.2), 0.06, 2).pop()
	k.paint(M.WHITE, 0.6, 0.6).push(Vector3(0, 3.35, -0.7), Vector3(90, 0, 0)).cyl(0.42, 0.12, 0.03, 22).pop()
	k.paint(M.DARK, 0.4).rod(Vector3(0, 3.35, -0.56), Vector3(0, 3.62, -0.56), 0.03, 5)
	k.rod(Vector3(0, 3.35, -0.56), Vector3(0.2, 3.28, -0.56), 0.03, 5)
	o["travel_station"] = k

	# Traumschiff: Umbau der Fähre
	k = MeshKit.new()
	var pts := PackedVector2Array([Vector2(-7.4, -1.7), Vector2(-7.7, -0.6), Vector2(-7.7, 0.6), Vector2(-7.4, 1.7), Vector2(3.6, 1.9), Vector2(6.2, 1.3), Vector2(8.2, 0.0), Vector2(6.2, -1.3), Vector2(3.6, -1.9)])
	for e: Array in [[-0.2, 0.72, 1.3, M.BLUE], [1.0, 1.0, 0.9, M.WHITE]]:
		k.paint(e[3], 0.5).lit(0.9).push(Vector3(0, e[0], 0), Vector3(-90, 0, 0), Vector3(e[1], e[1], 1)).prism(pts, e[2] * 1.1).pop()
	k.paint(M.CORAL, 0.5).push(Vector3(0, 0.5, 0), Vector3(-90, 0, 0), Vector3(0.96, 0.96, 1)).prism(pts, 0.2).pop()
	for i in 3:
		var w := 10.0 - i * 2.2
		k.paint([M.WHITE, Color("fff3e0"), M.WHITE][i], 0.4).push(Vector3(-1.4 - i * 0.2, 2.1 + i * 1.15, 0)).rbox(Vector3(w, 1.1, 2.9 - i * 0.45), 0.2, 2).pop()
		k.paint(M.SKY, 0.4).push(Vector3(-1.4 - i * 0.2, 2.68 + i * 1.15, 0)).rbox(Vector3(w + 0.3, 0.14, 3.15 - i * 0.45), 0.06, 1).pop()
		for j in int(w / 1.05):
			for s: float in [-1.0, 1.0]:
				k.paint(PANE, 0.9, 1.0).push(Vector3(-1.4 - i * 0.2 - w * 0.5 + 0.75 + j * 1.05, 2.15 + i * 1.15, s * (1.45 - i * 0.225))).sph(Vector3(0.26, 0.26, 0.05), 12, 6).pop()
	for x: float in [-3.6, -1.0]:
		k.paint(M.CORAL, 0.5).push(Vector3(x, 5.0, 0), Vector3(0, 0, 8)).cyl(0.55, 1.6, 0.06, 18).pop()
		k.paint(M.WHITE, 0.5).push(Vector3(x - 0.13, 5.9, 0), Vector3(0, 0, 8)).cyl(0.57, 0.32, 0.02, 18).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(5.9, 1.35, s * 1.12), 0.42, Vector3(0.75, 0.1, s * 0.6))
	o["world_ship"] = k
