class_name ModelsTrack
extends RefCounted
## Bahnhöfe und Wagen für die beiden anderen Bahnen aus dem Baukasten: Panoramabahn und Kanufahrt.

const M := preload("res://scripts/gfx/models.gd")


static func add(o: Dictionary) -> void:
	_mono(o)
	_river(o)


static func _platform(k: MeshKit, top: Color, edge: Color, base: Color) -> void:
	k.paint(base, 0.2).push(Vector3(0, 0.05, -1.6)).rbox(Vector3(9.8, 0.1, 2.4), 0.05).pop()
	k.paint(top, 0.3).push(Vector3(0, 0.35, 0.12)).rbox(Vector3(9.4, 0.7, 1.5), 0.1).pop()
	k.paint(edge, 0.4).push(Vector3(0, 0.72, -0.56)).rbox(Vector3(9.4, 0.08, 0.16), 0.03).pop()
	for i in 3:
		k.paint(edge.lightened(0.25), 0.3).push(Vector3(0, 0.12 + i * 0.2, 1.22 - i * 0.16)).rbox(Vector3(1.6, 0.2, 0.3), 0.05).pop()


static func _mono(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 3, M.BLUE, M.SUN)
	_platform(k, M.WHITE, M.BLUE, M.STONE.lerp(M.WHITE, 0.5))
	for x: float in [-3.8, 0.0, 3.8]:
		k.paint(M.BLUE, 0.5).push(Vector3(x, 0.6, -2.85)).cyl(0.13, 3.0, 0.03, 12).pop()
		k.push(Vector3(x, 3.5, -1.4), Vector3(8, 0, 0)).rbox(Vector3(0.16, 0.16, 3.4), 0.05, 1).pop()
	# schwebendes Dach aus Glasstreifen
	for i in 10:
		k.paint(M.WHITE if i % 2 == 0 else Color("8fdcff"), 0.75).push(Vector3(-4.5 + i, 3.74, -1.3), Vector3(8, 0, 0)).rbox(Vector3(0.98, 0.14, 3.7), 0.05, 1).pop()
	k.paint(M.SUN, 0.5).push(Vector3(0, 3.98, 0.52)).rbox(Vector3(9.9, 0.2, 0.16), 0.05, 1).pop()
	for i in 9:
		k.paint(M.BULB, 0.6, 1.0).push(Vector3(-4.4 + i * 1.1, 3.98, 0.64)).ball(0.08, 8).pop()
	# lachende Wolke auf dem Dach
	k.push(Vector3(0, 4.75, -1.0))
	k.paint(M.WHITE, 0.5)
	for e: Array in [[0.0, 0.0, 0.95], [-0.95, -0.2, 0.66], [0.95, -0.2, 0.66], [-0.45, 0.42, 0.62], [0.5, 0.4, 0.6]]:
		k.push(Vector3(e[0], e[1], 0)).sph(Vector3(e[2], e[2] * 0.82, 0.6), 18, 12).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.3, 0.1, 0.55), 0.16)
		k.paint(M.PINK, 0.4).push(Vector3(s * 0.6, -0.18, 0.52)).sph(Vector3(0.12, 0.08, 0.05), 10, 6).pop()
	M.smile(k, Vector3(0, -0.2, 0.6), 0.24, 0.035, 0.05)
	k.pop()
	o["mono_station"] = k
	for v in 2:
		k = MeshKit.new()
		var c: Color = [M.WHITE, M.BLUE][v]
		var c2: Color = [M.BLUE, M.WHITE][v]
		# umgreift den Balken
		for s: float in [-1.0, 1.0]:
			k.paint(M.DARK.lightened(0.15), 0.4).push(Vector3(s * 0.42, -0.02, 0)).rbox(Vector3(0.14, 0.5, 1.5), 0.05, 1).pop()
		k.paint(c, 0.7).push(Vector3(0, 0.42, 0)).rbox(Vector3(1.24, 0.56, 1.98), 0.2, 3).pop()
		k.paint(c2, 0.6).push(Vector3(0, 0.36, 0)).rbox(Vector3(1.28, 0.14, 2.0), 0.05, 1).pop()
		k.paint(c2.darkened(0.08), 0.4)
		for z: float in [-0.72, 0.18]:
			k.push(Vector3(0, 0.86, z)).rbox(Vector3(1.02, 0.42, 0.14), 0.05, 1).pop()
		for x: float in [-0.56, 0.56]:
			for z: float in [-0.88, 0.88]:
				k.paint(c, 0.6).push(Vector3(x, 0.6, z)).cyl(0.045, 1.15, 0.01, 8).pop()
		k.paint(c, 0.7).push(Vector3(0, 1.8, 0)).rbox(Vector3(1.34, 0.16, 2.02), 0.07, 2).pop()
		k.paint(M.SUN, 0.5).push(Vector3(0, 1.9, 0)).rbox(Vector3(0.5, 0.08, 1.7), 0.03, 1).pop()
		if v == 0:
			for s: float in [-1.0, 1.0]:
				M.eye(k, Vector3(s * 0.3, 0.52, 1.0), 0.15)
				k.paint(M.BULB, 0.6, 1.2).push(Vector3(s * 0.48, 0.28, 1.0)).ball(0.08, 8).pop()
			M.smile(k, Vector3(0, 0.33, 1.02), 0.2, 0.03, 0.04)
		o["mono_car%d" % v] = k
	k = MeshKit.new()
	k.paint(M.WHITE.lerp(M.STONE, 0.25), 0.4).cyl(0.2, 1.001, 0.003, 12)
	k.paint(M.BLUE, 0.5).push(Vector3(0, 0.44, 0)).cyl(0.23, 0.12, 0.02, 12).pop()
	o["mono_pillar"] = k


static func _river(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 3, M.LEAF, M.SKY)
	_platform(k, M.WOOD, M.WOOD2, M.STONE)
	for i in 8:
		k.paint(M.WOOD.lightened(0.08 * (i % 2)), 0.2).push(Vector3(-4.1 + i * 1.17, 0.71, 0.2)).rbox(Vector3(1.1, 0.05, 1.3), 0.02, 1).pop()
	for x: float in [-4.2, 4.2]:
		for z: float in [-2.85, 0.62]:
			k.paint(M.WOOD2, 0.2).push(Vector3(x, 0.6, z)).cyl(0.15, 2.5, 0.04, 10).pop()
	# Hüttendach mit Schindeln
	for s: float in [-1.0, 1.0]:
		for r in 4:
			for i in 10:
				var c := M.LEAF.lerp(Color("3f9a4f"), 0.25 * ((i + r) % 3))
				k.paint(c, 0.25).push(Vector3(-4.5 + i, 3.02 + r * 0.36, -1.1 + s * (2.1 - r * 0.56)), Vector3(s * 33, 0, 0)).rbox(Vector3(0.96, 0.12, 0.78), 0.05, 1).pop()
	k.paint(M.WOOD2, 0.2).push(Vector3(0, 4.42, -1.1)).rbox(Vector3(10.1, 0.2, 0.3), 0.08, 2).pop()
	# Biber mit Paddel im Kanu auf dem Dach
	k.push(Vector3(0, 4.7, -1.1))
	k.paint(M.RED, 0.5).sph(Vector3(1.5, 0.42, 0.5), 20, 10)
	k.paint(M.CREAM, 0.4).push(Vector3(0, 0.26, 0)).sph(Vector3(1.25, 0.2, 0.36), 18, 8).pop()
	k.paint(Color("a8683c"), 0.25).push(Vector3(0, 0.75, 0)).sph(Vector3(0.42, 0.52, 0.38), 16, 12).pop()
	k.push(Vector3(0, 1.35, 0.04)).ball(0.4, 16).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("a8683c"), 0.25).push(Vector3(s * 0.3, 1.68, 0)).ball(0.13, 10).pop()
		M.eye(k, Vector3(s * 0.15, 1.44, 0.38), 0.1)
	k.paint(M.CREAM, 0.4).push(Vector3(0, 1.24, 0.34)).sph(Vector3(0.22, 0.15, 0.14), 12, 8).pop()
	k.paint(M.DARK, 0.6).push(Vector3(0, 1.33, 0.47)).ball(0.06, 8).pop()
	k.paint(M.WHITE, 0.5).push(Vector3(0, 1.1, 0.45)).rbox(Vector3(0.12, 0.13, 0.04), 0.01, 1).pop()
	k.paint(M.WOOD, 0.3).rod(Vector3(-0.9, 0.35, 0.5), Vector3(0.75, 1.35, 0.45), 0.04)
	k.push(Vector3(0.9, 1.45, 0.45), Vector3(0, 0, -58)).sph(Vector3(0.14, 0.3, 0.05), 10, 6).pop()
	k.pop()
	for e: Array in [[4.3, 1.3], [-4.4, 1.1]]:
		k.paint(M.WOOD2).push(Vector3(e[0], 0.1, 0.15)).cyl(0.1, 0.4, 0.02, 8).pop()
		k.paint(M.LEAF, 0.15).push(Vector3(e[0], 0.95, 0.15)).sph(Vector3(0.36, 0.6, 0.36) * e[1], 12, 8).pop()
	o["river_station"] = k
	# Kanu mit drei Plätzen hintereinander
	for v in 3:
		k = MeshKit.new()
		var c: Color = [M.RED, M.SUN, M.TEAL][v]
		var pts := PackedVector2Array([Vector2(0, 1.42), Vector2(0.34, 0.95), Vector2(0.5, 0.4), Vector2(0.52, -0.4), Vector2(0.36, -0.95), Vector2(0, -1.42), Vector2(-0.36, -0.95), Vector2(-0.52, -0.4), Vector2(-0.5, 0.4), Vector2(-0.34, 0.95)])
		k.paint(c, 0.6).push(Vector3(0, -0.06, 0), Vector3(90, 0, 0)).push(Vector3(0, 0, -0.42)).prism(pts, 0.42).pop().pop()
		k.paint(M.CREAM, 0.4).push(Vector3(0, 0.38, 0), Vector3(90, 0, 0), Vector3(0.84, 0.88, 1)).push(Vector3(0, 0, -0.06)).prism(pts, 0.06).pop().pop()
		k.paint(M.WHITE, 0.6).push(Vector3(0, 0.33, 0), Vector3(90, 0, 0), Vector3(1.05, 1.03, 1)).push(Vector3(0, 0, -0.07)).prism(pts, 0.07).pop().pop()
		for i in 3:
			k.paint(M.WOOD, 0.3).push(Vector3(0, 0.62, -0.92 + i * 0.68)).rbox(Vector3(0.66, 0.34, 0.08), 0.03, 1).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(c.darkened(0.12), 0.5).push(Vector3(0, 0.46, s * 1.3), Vector3(s * 30, 0, 0)).sph(Vector3(0.12, 0.32, 0.1), 10, 8).pop()
			M.eye(k, Vector3(s * 0.2, 0.36, 1.12), 0.11)
		o["river_boat%d" % v] = k
	k = MeshKit.new()
	for s: float in [-1.0, 1.0]:
		k.paint(M.WOOD2, 0.2).push(Vector3(s * 0.42, 0, 0)).cyl(0.1, 1.001, 0.003, 8).pop()
	k.paint(M.WOOD, 0.2).rod(Vector3(-0.42, 0.12, 0), Vector3(0.42, 0.88, 0), 0.05, 6)
	k.push(Vector3(0, 0.96, 0)).rbox(Vector3(1.05, 0.08, 0.16), 0.02, 1).pop()
	o["river_pillar"] = k
	k = MeshKit.new()
	k.paint(M.STONE, 0.2).push(Vector3(0, 0.06, 0)).rbox(Vector3(1.3, 0.12, 0.5), 0.05, 1).pop()
	o["river_foot"] = k
