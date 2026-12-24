class_name ModelsShow
extends RefCounted
## Bühne, Kasperletheater, ihre Darsteller und die Wagen der Parade.

const M := preload("res://scripts/gfx/models.gd")
const T := preload("res://scripts/gfx/models_theme.gd")
const VELVET := Color("c8324e")


static func add(o: Dictionary) -> void:
	_stage(o)
	_puppets(o)
	_acts(o)
	_floats(o)


static func _bench(k: MeshKit, p: Vector3, w: float, c: Color) -> void:
	k.paint(c, 0.35).push(p + Vector3(0, 0.38, 0)).rbox(Vector3(w, 0.1, 0.5), 0.04, 1).pop()
	k.push(p + Vector3(0, 0.66, 0.26), Vector3(10, 0, 0)).rbox(Vector3(w, 0.36, 0.08), 0.04, 1).pop()
	for x: float in [-w * 0.5 + 0.25, w * 0.5 - 0.25]:
		k.paint(M.WOOD2, 0.2).push(p + Vector3(x, 0, 0)).rbox(Vector3(0.12, 0.76, 0.42), 0.03, 1).pop()


## Schaut man von +Z auf die Bühne, sitzen die Zuschauer mit dem Rücken zu einem.
static func _stage(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(Color("e9d8ff"), 0.15).push(Vector3(0, 0.05, 0)).rbox(Vector3(11.8, 0.1, 9.8), 0.05, 1).pop()
	k.paint(M.LILAC, 0.35).push(Vector3(0, 0.5, -3.1)).rbox(Vector3(9.6, 0.9, 3.4), 0.1, 2).pop()
	k.paint(M.WOOD, 0.5).push(Vector3(0, 0.98, -3.1)).rbox(Vector3(9.4, 0.08, 3.2), 0.03, 1).pop()
	for i in 14:
		k.paint([M.BULB, Color("ffb3d4"), Color("b5ecff")][i % 3], 0.6, 1.0).push(Vector3(-4.4 + i * 0.68, 0.7, -1.38)).ball(0.11, 8).pop()
	for s: float in [-1.0, 1.0]:
		for y in 6:
			k.paint(M.CORAL if y % 2 == 0 else M.CREAM, 0.4).push(Vector3(s * 4.55, 1.0 + y * 0.62, -1.75)).cyl(0.26, 0.62, 0.04, 14).pop()
		k.paint(M.GOLD, 0.8).push(Vector3(s * 4.55, 4.95, -1.75)).ball(0.38, 14).pop()
		for i in 3:
			k.paint(M.STONE.darkened(0.3), 0.6).push(Vector3(s * (3.4 - i * 1.1), 4.72, -1.45), Vector3(40, 0, 0)).cyl(0.17, 0.34, 0.04, 12, 0.23).pop()
			k.paint([M.SUN, M.PINK, M.SKY][i], 0.7, 1.0).push(Vector3(s * (3.4 - i * 1.1), 4.62, -1.36)).ball(0.15, 10).pop()
	k.paint(VELVET.darkened(0.15), 0.25).push(Vector3(0, 2.9, -4.62)).rbox(Vector3(9.2, 3.8, 0.12), 0.04, 1).pop()
	for i in 23:
		k.paint(VELVET if i % 2 == 0 else VELVET.lightened(0.12), 0.35).push(Vector3(-4.4 + i * 0.4, 1.0, -4.45)).cyl(0.2, 3.7, 0.02, 8).pop()
	for i in 9:
		k.paint(M.SUN, 0.4).push(Vector3(-4.0 + i, 4.75, -1.75)).sph(Vector3(0.52, 0.34, 0.16), 14, 8).pop()
	k.paint(VELVET, 0.4).push(Vector3(0, 5.05, -1.75)).rbox(Vector3(9.5, 0.46, 0.44), 0.12, 2).pop()
	k.paint(M.SUN, 0.5, 0.2).push(Vector3(0, 5.85, -1.7)).rbox(Vector3(3.8, 1.0, 0.24), 0.26, 3).pop()
	k.paint(M.GOLD, 0.8, 0.4).push(Vector3(0, 6.75, -1.7)).prism(MeshKit.star(5, 0.52, 0.24), 0.18).pop()
	for r in 3:
		_bench(k, Vector3(0, 0.1, 0.5 + r * 1.15), 6.6, [M.CORAL, M.SUN, M.SKY][r])
	for s: float in [-1.0, 1.0]:
		for z: float in [0.4, 2.7]:
			k.paint(M.LEAF2, 0.2).push(Vector3(s * 5.2, 0.1, z)).lathe([Vector2(0.32, 0), Vector2(0.4, 0.5)], 12, [M.CORAL]).pop()
			M._tuft(k, Vector3(s * 5.2, 1.0, z), 0.5, M.LEAF, 8)
	o["stage_base"] = k
	k = MeshKit.new()
	for i in 11:
		k.paint(VELVET if i % 2 == 0 else VELVET.lightened(0.14), 0.35).push(Vector3(0.21 + i * 0.4, 0, sin(i * 1.7) * 0.06)).cyl(0.22, 3.75, 0.02, 8).pop()
	k.paint(M.GOLD, 0.6).push(Vector3(2.2, 0.1, 0)).rbox(Vector3(4.4, 0.16, 0.5), 0.05, 1).pop()
	o["stage_curtain"] = k


static func _puppets(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(Color("d8f0c8"), 0.15).push(Vector3(0, 0.05, 0)).rbox(Vector3(7.8, 0.1, 5.8), 0.05, 1).pop()
	for i in 10:
		k.paint(M.RED if i % 2 == 0 else M.CREAM, 0.35).push(Vector3(-1.62 + i * 0.36, 1.0, -1.55)).rbox(Vector3(0.36, 1.8, 0.14), 0.03, 1).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.SKY, 0.4).push(Vector3(s * 1.85, 0.1, -1.75)).rbox(Vector3(0.4, 0.01, 0.4), 0.004, 1).pop()
		k.push(Vector3(s * 1.85, 2.0, -1.75)).rbox(Vector3(0.36, 3.8, 0.5), 0.1, 2).pop()
		for y in 5:
			k.paint(M.SUN, 0.5).push(Vector3(s * 1.85, 0.6 + y * 0.72, -1.49)).prism(MeshKit.star(5, 0.13, 0.06), 0.05).pop()
	k.paint(M.CREAM, 0.4).push(Vector3(0, 1.94, -1.42)).rbox(Vector3(3.6, 0.12, 0.42), 0.05, 1).pop()
	k.paint(Color("ffe6b0"), 0.2).push(Vector3(0, 2.7, -2.35)).rbox(Vector3(3.6, 1.9, 0.08), 0.03, 1).pop()
	k.paint(M.LEAF, 0.2).push(Vector3(-0.9, 2.1, -2.28)).sph(Vector3(0.8, 0.45, 0.05), 14, 8).pop()
	k.push(Vector3(1.0, 2.0, -2.28)).sph(Vector3(0.9, 0.4, 0.05), 14, 8).pop()
	k.paint(M.SUN, 0.4, 0.4).push(Vector3(1.1, 3.2, -2.28)).sph(Vector3(0.26, 0.26, 0.04), 14, 8).pop()
	k.push(Vector3(0, 3.8, -1.75)).lathe([Vector2(2.6, 0), Vector2(2.5, 0.12), Vector2(1.2, 0.75), Vector2(0, 1.5)], 4, [M.RED]).pop()
	for i in 7:
		k.paint(M.RED if i % 2 == 0 else M.CREAM, 0.35).push(Vector3(-1.56 + i * 0.52, 3.72, -1.36)).sph(Vector3(0.27, 0.24, 0.08), 12, 6).pop()
	k.paint(M.GOLD, 0.8, 0.3).push(Vector3(0, 5.35, -1.75)).ball(0.2, 12).pop()
	for r in 2:
		_bench(k, Vector3(0, 0.1, 0.0 + r * 1.1), 4.2, [M.MINT, M.PINK][r])
	o["puppet_base"] = k
	# Kasper
	k = MeshKit.new()
	k.paint(M.SUN, 0.4).push(Vector3(0, -0.1, 0)).lathe([Vector2(0.3, 0), Vector2(0.17, 0.5), Vector2(0, 0.52)], 14).pop()
	k.paint(Color("f8caa2"), 0.35).push(Vector3(0, 0.66, 0)).ball(0.26, 16).pop()
	k.paint(M.RED, 0.4).push(Vector3(0, 0.64, 0.27)).ball(0.08, 10).pop()
	k.tube([Vector3(0, 0.82, 0), Vector3(0.08, 1.15, 0), Vector3(0.34, 1.3, 0)], [0.24, 0.15, 0.04], 12)
	k.paint(M.GOLD, 0.8).push(Vector3(0.36, 1.3, 0)).ball(0.08, 8).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.1, 0.72, 0.21), 0.05)
		k.paint(M.CORAL, 0.3).push(Vector3(s * 0.16, 0.6, 0.18)).ball(0.05, 8).pop()
		k.paint(M.SUN, 0.4).tube([Vector3(s * 0.16, 0.34, 0.02), Vector3(s * 0.36, 0.42, 0.12)], [0.09, 0.07], 8)
		k.paint(M.WHITE, 0.4).push(Vector3(s * 0.4, 0.44, 0.14)).ball(0.08, 8).pop()
	M.smile(k, Vector3(0, 0.56, 0.235), 0.1, 0.016, 0.04)
	o["puppet_a"] = k
	# Krokodil
	k = MeshKit.new()
	k.paint(M.LEAF2, 0.4).push(Vector3(0, -0.1, 0)).lathe([Vector2(0.28, 0), Vector2(0.19, 0.55), Vector2(0, 0.58)], 14).pop()
	k.push(Vector3(0, 0.7, 0.04)).sph(Vector3(0.24, 0.2, 0.26), 14, 10).pop()
	k.push(Vector3(0, 0.76, 0.42), Vector3(-10, 0, 0)).sph(Vector3(0.17, 0.09, 0.36), 14, 8).pop()
	k.push(Vector3(0, 0.56, 0.38), Vector3(12, 0, 0)).sph(Vector3(0.16, 0.07, 0.32), 14, 8).pop()
	for i in 5:
		for s: float in [-1.0, 1.0]:
			k.paint(M.WHITE, 0.4).push(Vector3(s * 0.12, 0.69, 0.3 + i * 0.09), Vector3(180, 0, 0)).lathe([Vector2(0.03, 0), Vector2(0, 0.07)], 5).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.LEAF2, 0.4).push(Vector3(s * 0.12, 0.9, 0.08)).ball(0.1, 10).pop()
		M.eye(k, Vector3(s * 0.12, 0.92, 0.13), 0.075)
	k.paint(M.LEAF, 0.4)
	for i in 4:
		k.push(Vector3(0, 0.3 + i * 0.2, -0.19), Vector3(-70, 0, 0)).lathe([Vector2(0.07, 0), Vector2(0, 0.15)], 5).pop()
	o["puppet_b"] = k


static func _robot(k: MeshKit, p: Vector3, c: Color) -> void:
	k.push(p)
	k.paint(c, 0.6).push(Vector3(0, 0.75, 0)).rbox(Vector3(0.62, 0.7, 0.44), 0.1, 2).pop()
	k.paint(M.STONE, 0.7).push(Vector3(0, 1.38, 0)).rbox(Vector3(0.56, 0.44, 0.44), 0.12, 2).pop()
	k.paint(M.DARK, 0.8).push(Vector3(0, 1.4, 0.2)).rbox(Vector3(0.44, 0.24, 0.06), 0.05, 1).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.STONE, 0.7).push(Vector3(s * 0.17, 0.05, 0)).rbox(Vector3(0.2, 0.36, 0.26), 0.05, 1).pop()
		k.tube([Vector3(s * 0.34, 0.98, 0), Vector3(s * 0.56, 1.05, 0.05), Vector3(s * 0.6, 1.38, 0.1)], 0.065, 8)
		k.paint(c, 0.6).push(Vector3(s * 0.6, 1.46, 0.1)).ball(0.11, 10).pop()
		k.paint(T.NEON, 0.8, 1.0).push(Vector3(s * 0.11, 1.42, 0.24)).ball(0.055, 8).pop()
	k.paint(M.SUN, 0.7, 1.0).push(Vector3(0, 0.82, 0.24)).ball(0.09, 10).pop()
	k.paint(M.STONE, 0.7).rod(Vector3(0, 1.58, 0), Vector3(0, 1.8, 0), 0.025, 6)
	k.paint(M.CORAL, 0.7, 1.0).push(Vector3(0, 1.84, 0)).ball(0.07, 8).pop()
	k.pop()


static func _beast(k: MeshKit, p: Vector3, c: Color, belly: Color, ears: String) -> void:
	k.push(p)
	k.paint(c, 0.35).push(Vector3(0, 0.55, 0)).sph(Vector3(0.36, 0.44, 0.32), 16, 12).pop()
	k.paint(belly, 0.35).push(Vector3(0, 0.52, 0.12)).sph(Vector3(0.25, 0.32, 0.24), 14, 10).pop()
	k.paint(c, 0.35).push(Vector3(0, 1.2, 0)).sph(Vector3(0.34, 0.32, 0.31), 16, 12).pop()
	k.paint(belly, 0.35).push(Vector3(0, 1.12, 0.22)).sph(Vector3(0.17, 0.13, 0.13), 12, 8).pop()
	k.paint(M.DARK, 0.7).push(Vector3(0, 1.17, 0.34)).sph(Vector3(0.055, 0.04, 0.03), 8, 5).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.13, 1.27, 0.26), 0.055)
		k.paint(c, 0.35)
		k.push(Vector3(s * 0.17, 0.1, 0.08)).sph(Vector3(0.14, 0.12, 0.2), 10, 6).pop()
		match ears:
			"long": k.push(Vector3(s * 0.13, 1.68, -0.02), Vector3(0, 0, -s * 10)).sph(Vector3(0.08, 0.3, 0.06), 10, 8).pop()
			"round": k.push(Vector3(s * 0.25, 1.46, 0)).ball(0.12, 10).pop()
			"point": k.push(Vector3(s * 0.21, 1.4, 0), Vector3(0, 0, -s * 16)).lathe([Vector2(0.12, 0), Vector2(0, 0.28)], 8).pop()
	M.smile(k, Vector3(0, 1.06, 0.335), 0.07, 0.012, 0.02)
	k.pop()


static func _acts(o: Dictionary) -> void:
	# Zauberhase mit Tisch und Zylinder
	var k := MeshKit.new()
	_beast(k, Vector3(-1.0, 0, 0), M.WHITE, Color("ffdfe9"), "long")
	k.paint(M.DARK, 0.4).push(Vector3(-1.0, 0.62, -0.14)).lathe([Vector2(0.6, -0.55), Vector2(0.3, 0.3)], 12).pop()
	k.paint(M.RED, 0.5).push(Vector3(-1.0, 0.92, 0.28)).sph(Vector3(0.17, 0.08, 0.06), 10, 6).pop()
	k.paint(M.WHITE, 0.4).tube([Vector3(-0.72, 0.75, 0.05), Vector3(-0.42, 0.95, 0.25), Vector3(-0.2, 1.25, 0.3)], 0.085, 8)
	k.paint(M.DARK, 0.6).rod(Vector3(-0.2, 1.2, 0.3), Vector3(0.12, 1.6, 0.34), 0.03, 6)
	k.paint(M.BULB, 0.7, 1.0).push(Vector3(0.14, 1.63, 0.34)).prism(MeshKit.star(5, 0.16, 0.07), 0.05).pop()
	k.paint(M.LILAC, 0.4).push(Vector3(0.9, 0, 0.1)).lathe([Vector2(0.52, 0), Vector2(0.44, 0.78), Vector2(0.56, 0.8), Vector2(0.56, 0.88)], 16).pop()
	k.paint(M.DARK, 0.6).push(Vector3(0.9, 0.88, 0.1)).lathe([Vector2(0.42, 0), Vector2(0.42, 0.05), Vector2(0.26, 0.06), Vector2(0.3, 0.52), Vector2(0.24, 0.52), Vector2(0.22, 0.2), Vector2(0, 0.2)], 18).pop()
	k.paint(M.RED, 0.5).push(Vector3(0.9, 0.96, 0.1)).torus(0.275, 0.035, 18, 6).pop()
	o["act_magic"] = k
	k = MeshKit.new()
	_robot(k, Vector3.ZERO, M.SKY)
	o["act_robot0"] = k
	k = MeshKit.new()
	_robot(k, Vector3.ZERO, M.CORAL)
	o["act_robot1"] = k
	# Tierband
	k = MeshKit.new()
	_beast(k, Vector3(0, 0.1, -0.35), Color("a5673a"), Color("f2cfa4"), "round")
	k.paint(M.RED, 0.5).push(Vector3(0, 0.42, 0.35), Vector3(90, 0, 0)).cyl(0.42, 0.42, 0.04, 20).pop()
	k.paint(M.CREAM, 0.4).push(Vector3(0, 0.42, 0.78), Vector3(90, 0, 0)).cyl(0.38, 0.02, 0.005, 20).pop()
	k.paint(M.SUN, 0.5).push(Vector3(0, 0.42, 0.8)).prism(MeshKit.star(5, 0.2, 0.09), 0.03).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.SKY, 0.5).push(Vector3(s * 0.62, 0.55, 0.1), Vector3(12, 0, s * -8)).cyl(0.24, 0.26, 0.03, 16).pop()
		k.paint(M.GOLD, 0.9).push(Vector3(s * 0.85, 1.12, -0.1), Vector3(8, 0, s * 10)).cyl(0.3, 0.025, 0.01, 18).pop()
		k.paint(M.STONE, 0.6).rod(Vector3(s * 0.85, 0, -0.1), Vector3(s * 0.85, 1.12, -0.1), 0.025, 6)
	o["act_drums"] = k
	k = MeshKit.new()
	_beast(k, Vector3.ZERO, M.ORANGE, M.CREAM, "point")
	k.push(Vector3(0.05, 0.62, 0.36), Vector3(0, 0, 28))
	k.paint(M.CORAL, 0.6).sph(Vector3(0.26, 0.22, 0.07), 16, 8)
	k.push(Vector3(0.24, 0, 0)).sph(Vector3(0.18, 0.16, 0.065), 14, 8).pop()
	k.paint(M.WOOD2, 0.4).push(Vector3(0.68, 0, 0.02)).rbox(Vector3(0.75, 0.08, 0.05), 0.02, 1).pop()
	k.paint(M.DARK, 0.6).push(Vector3(0.12, 0, 0.07)).sph(Vector3(0.07, 0.07, 0.02), 10, 5).pop()
	k.pop()
	o["act_guitar"] = k
	k = MeshKit.new()
	_beast(k, Vector3.ZERO, M.SUN, M.CREAM, "")
	k.paint(M.ORANGE, 0.5).push(Vector3(0, 1.12, 0.38)).sph(Vector3(0.17, 0.06, 0.16), 12, 6).pop()
	k.paint(M.GOLD, 0.95).push(Vector3(0, 1.1, 0.5), Vector3(80, 0, 0)).lathe([Vector2(0.03, 0), Vector2(0.045, 0.5), Vector2(0.09, 0.66), Vector2(0.24, 0.8), Vector2(0.2, 0.8), Vector2(0.05, 0.6)], 16).pop()
	o["act_horn"] = k


## Fahrgestell eines Paradewagens: 1,7 m breit, 3,2 m lang, vorne ist +Z.
static func _car(k: MeshKit, c: Color, c2: Color) -> void:
	k.paint(c, 0.4).push(Vector3(0, 0.42, 0)).rbox(Vector3(1.75, 0.5, 3.2), 0.2, 3).pop()
	for i in 9:
		var z := -1.36 + i * 0.34
		for s: float in [-1.0, 1.0]:
			k.paint(c2 if i % 2 == 0 else M.CREAM, 0.35).push(Vector3(s * 0.88, 0.26, z)).sph(Vector3(0.05, 0.22, 0.19), 10, 6).pop()
			k.paint([M.BULB, Color("ffb3d4"), Color("b5ecff")][i % 3], 0.6, 1.0).push(Vector3(s * 0.88, 0.62, z)).ball(0.055, 6).pop()
	for i in 5:
		k.paint([M.PINK, M.SUN, M.WHITE][i % 3], 0.35).push(Vector3(-0.64 + i * 0.32, 0.64, 1.42)).sph(Vector3(0.14, 0.1, 0.14), 8, 5).pop()


static func _floats(o: Dictionary) -> void:
	var k := MeshKit.new()
	_car(k, M.CORAL, M.SUN)
	k.push(Vector3(0, 0.66, -0.35)).lathe([Vector2(0.75, 0), Vector2(0.75, 0.3), Vector2(0.55, 0.3), Vector2(0.55, 0.55)], 20, [M.SUN, M.CREAM]).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.RED, 0.5).push(Vector3(s * 0.45, 0.9, 0.95), Vector3(0, 0, 90)).cyl(0.3, 0.3, 0.03, 18).pop()
	o["float_bommel"] = k
	k = MeshKit.new()
	_car(k, M.PINK, M.LILAC)
	for i in 3:
		k.paint([M.CREAM, M.PINK, M.MINT][i], 0.4).push(Vector3(0, 0.66 + i * 0.5, 0)).cyl(0.78 - i * 0.2, 0.5, 0.08, 24).pop()
		for j in 10:
			var a := TAU * j / 10.0
			k.paint(M.WHITE, 0.4).push(Vector3(cos(a) * (0.76 - i * 0.2), 1.14 + i * 0.5, sin(a) * (0.76 - i * 0.2))).ball(0.09, 8).pop()
	for j in 5:
		var a := TAU * j / 5.0
		k.paint([M.SKY, M.SUN, M.CORAL][j % 3], 0.4).push(Vector3(cos(a) * 0.22, 2.16, sin(a) * 0.22)).cyl(0.045, 0.32, 0.01, 8).pop()
		k.paint(M.ORANGE, 0.5, 1.0).push(Vector3(cos(a) * 0.22, 2.56, sin(a) * 0.22)).sph(Vector3(0.05, 0.09, 0.05), 8, 6).pop()
	o["float_cake"] = k
	k = MeshKit.new()
	_car(k, M.SKY, M.WHITE)
	k.paint(M.WHITE, 0.5).push(Vector3(0, 1.1, -0.2)).sph(Vector3(0.68, 0.56, 1.05), 20, 12).pop()
	k.tube([Vector3(0, 1.3, 0.6), Vector3(0, 1.9, 1.0), Vector3(0, 2.4, 0.85), Vector3(0, 2.55, 1.05)], [0.24, 0.17, 0.15, 0.17], 12)
	k.push(Vector3(0, 2.6, 1.12)).sph(Vector3(0.2, 0.19, 0.25), 14, 10).pop()
	k.paint(M.ORANGE, 0.5).push(Vector3(0, 2.54, 1.42)).sph(Vector3(0.08, 0.06, 0.16), 10, 6).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.13, 2.68, 1.26), 0.055)
		for j in 3:
			k.paint(M.WHITE, 0.5).push(Vector3(s * (0.62 + j * 0.05), 1.3 + j * 0.16, -0.35 - j * 0.22), Vector3(-24, s * 10, s * -14)).sph(Vector3(0.1, 0.34, 0.62), 12, 8).pop()
	k.paint(M.GOLD, 0.8, 0.3).push(Vector3(0, 2.76, 1.02)).lathe([Vector2(0.13, 0), Vector2(0.17, 0.18)], 6).pop()
	o["float_swan"] = k
	k = MeshKit.new()
	_car(k, M.LILAC, M.SUN)
	k.push(Vector3(-0.38, 0.68, 0.45))
	_beast(k, Vector3.ZERO, Color("a5673a"), Color("f2cfa4"), "round")
	k.pop()
	k.push(Vector3(0.42, 0.68, 0.45))
	_beast(k, Vector3.ZERO, M.WHITE, Color("ffdfe9"), "long")
	k.pop()
	k.paint(M.GOLD, 0.95).push(Vector3(0, 0.75, -0.75), Vector3(-50, 0, 0)).lathe([Vector2(0.08, 0), Vector2(0.12, 0.7), Vector2(0.25, 1.1), Vector2(0.72, 1.45), Vector2(0.66, 1.45), Vector2(0.2, 1.05), Vector2(0, 0.9)], 22).pop()
	k.paint(M.RED, 0.5).push(Vector3(0, 0.98, 1.2), Vector3(90, 0, 0)).cyl(0.34, 0.26, 0.03, 18).pop()
	k.paint(M.CREAM, 0.4).push(Vector3(0, 0.98, 1.47), Vector3(90, 0, 0)).cyl(0.3, 0.02, 0.005, 18).pop()
	o["float_band"] = k
	# Wagen der Themenwelten
	k = MeshKit.new()
	_car(k, M.TEAL, M.SUN)
	for i in 5:
		for s: float in [-1.0, 1.0]:
			k.paint(T.PLANK if i % 2 == 0 else T.PLANK2, 0.3).tube([Vector3(0, 0.72 + i * 0.16, 1.4 + i * 0.05), Vector3(s * (0.42 + i * 0.05), 0.72 + i * 0.14, 0.7), Vector3(s * (0.5 + i * 0.05), 0.72 + i * 0.13, -0.4), Vector3(s * 0.4, 0.74 + i * 0.16, -1.25)], 0.095, 6)
	k.paint(T.PLANK2, 0.3).rod(Vector3(0, 0.9, 0), Vector3(0, 3.0, 0), 0.06, 8)
	for i in 5:
		k.paint(T.SAIL if i % 2 == 0 else M.CORAL, 0.2).tube([Vector3(-0.6 + i * 0.3, 1.6, 0.06), Vector3(-0.6 + i * 0.3, 2.15, 0.3), Vector3(-0.6 + i * 0.3, 2.7, 0.06)], 0.155, 6)
	T._skull(k, Vector3(0, 2.2, 0.46), 0.9)
	o["float_pirate"] = k
	k = MeshKit.new()
	_car(k, T.NIGHT, T.NEON)
	k.push(Vector3(0, 1.45, 0.1), Vector3(62, 0, 0))
	k.lathe([Vector2(0.24, -1.1), Vector2(0.46, -0.6), Vector2(0.5, 0.2), Vector2(0.32, 0.8), Vector2(0, 1.4)], 20, [M.WHITE])
	k.paint(M.CORAL, 0.6).push(Vector3(0, 0.8, 0)).lathe([Vector2(0.34, 0), Vector2(0, 0.66)], 18).pop()
	k.paint(M.ORANGE, 0.6, 1.0).push(Vector3(0, -1.3, 0)).sph(Vector3(0.2, 0.34, 0.2), 12, 8).pop()
	k.pop()
	T._alien(k, Vector3(0, 1.72, -0.15), 0.72, Color("8fe36a"))
	o["float_space"] = k
	k = MeshKit.new()
	_car(k, M.LEAF2, M.CORAL)
	var ele := Color("9db4d8")
	k.paint(ele, 0.35).push(Vector3(0, 1.35, -0.35)).sph(Vector3(0.62, 0.6, 0.82), 18, 12).pop()
	k.push(Vector3(0, 1.75, 0.55)).ball(0.47, 18).pop()
	k.tube([Vector3(0, 1.65, 0.95), Vector3(0, 1.35, 1.25), Vector3(0, 1.45, 1.55), Vector3(0, 1.8, 1.6)], [0.17, 0.13, 0.11, 0.1], 10)
	for s: float in [-1.0, 1.0]:
		k.paint(ele.lightened(0.1), 0.35).push(Vector3(s * 0.6, 1.8, 0.42), Vector3(0, s * 26, 0)).sph(Vector3(0.38, 0.42, 0.08), 16, 10).pop()
		k.paint(ele, 0.35)
		for z: float in [-0.8, 0.1]:
			k.push(Vector3(s * 0.34, 0.66, z)).cyl(0.18, 0.5, 0.04, 12).pop()
		M.eye(k, Vector3(s * 0.2, 1.88, 0.94), 0.07)
	k.paint(M.CORAL, 0.4).push(Vector3(0, 1.93, -0.35)).sph(Vector3(0.44, 0.09, 0.5), 14, 6).pop()
	k.paint(M.GOLD, 0.8, 0.3).push(Vector3(0, 2.2, 0.5)).lathe([Vector2(0.18, 0), Vector2(0.24, 0.2)], 8).pop()
	o["float_jungle"] = k
	k = MeshKit.new()
	_car(k, T.BLOSSOM, M.LILAC)
	k.paint(M.LILAC, 0.5).push(Vector3(0, 1.3, -0.5)).sph(Vector3(0.72, 0.68, 0.72), 20, 12).pop()
	for i in 6:
		var a := TAU * i / 6.0
		k.paint(M.GOLD, 0.8).tube([Vector3(cos(a) * 0.4, 0.75, -0.5 + sin(a) * 0.4), Vector3(cos(a) * 0.76, 1.3, -0.5 + sin(a) * 0.76), Vector3(0, 2.02, -0.5)], 0.04, 6)
	k.paint(M.BULB, 0.7, 1.0).push(Vector3(0, 1.35, 0.17)).sph(Vector3(0.26, 0.3, 0.05), 14, 8).pop()
	k.paint(M.GOLD, 0.9, 0.4).push(Vector3(0, 2.2, -0.5)).prism(MeshKit.star(5, 0.24, 0.1), 0.08).pop()
	k.paint(M.WHITE, 0.5).push(Vector3(0, 1.05, 0.95)).sph(Vector3(0.22, 0.24, 0.42), 14, 8).pop()
	k.tube([Vector3(0, 1.15, 1.22), Vector3(0, 1.5, 1.38)], [0.15, 0.12], 10)
	k.push(Vector3(0, 1.6, 1.46)).sph(Vector3(0.14, 0.14, 0.22), 12, 8).pop()
	k.paint(M.GOLD, 0.8, 0.4).push(Vector3(0, 1.7, 1.5), Vector3(28, 0, 0)).lathe([Vector2(0.05, 0), Vector2(0, 0.36)], 6).pop()
	for i in 4:
		k.paint([M.PINK, M.SKY, M.SUN][i % 3], 0.4).push(Vector3(0, 1.66 - i * 0.12, 1.28 - i * 0.05)).ball(0.09, 8).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.1, 1.64, 1.58), 0.04)
	o["float_fairy"] = k
