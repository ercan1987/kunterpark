class_name ModelsPet
extends RefCounted
## Haustiere, das Ei und die Hüte der seltenen Besucher.

const M := preload("res://scripts/gfx/models.gd")


static func _face(k: MeshKit, y: float, z: float, w: float, r: float) -> void:
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * w, y, z), r)


static func add(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(Color("fff3d9"), 0.6).lathe([Vector2(0, 0), Vector2(0.3, 0.05), Vector2(0.48, 0.3), Vector2(0.5, 0.52), Vector2(0.38, 0.9), Vector2(0.18, 1.16), Vector2(0, 1.22)], 22)
	for i in 9:
		var a := i * 2.4
		var y := 0.25 + (i % 4) * 0.22
		var r: float = 0.5 - absf(y - 0.5) * 0.28
		k.paint([M.PINK, M.SKY, M.SUN, M.MINT][i % 4], 0.5).push(Vector3(cos(a) * r, y, sin(a) * r)).ball(0.1, 9).pop()
	o["pet_egg"] = k
	# Hund
	k = MeshKit.new()
	var c := Color("e0a35c")
	k.paint(c, 0.2).push(Vector3(0, 0.42, -0.05)).sph(Vector3(0.27, 0.25, 0.4), 16, 11).pop()
	k.push(Vector3(0, 0.78, 0.3)).sph(Vector3(0.3, 0.28, 0.28), 16, 11).pop()
	k.paint(M.CREAM, 0.25).push(Vector3(0, 0.69, 0.53)).sph(Vector3(0.16, 0.12, 0.14), 12, 8).pop()
	k.push(Vector3(0, 0.36, 0.2)).sph(Vector3(0.19, 0.18, 0.2), 12, 8).pop()
	k.paint(M.DARK, 0.7).push(Vector3(0, 0.75, 0.66)).ball(0.055, 8).pop()
	_face(k, 0.85, 0.53, 0.12, 0.065)
	for s: float in [-1.0, 1.0]:
		k.paint(Color("a86a35"), 0.2).push(Vector3(s * 0.29, 0.8, 0.26), Vector3(0, 0, s * 14)).sph(Vector3(0.08, 0.22, 0.13), 10, 8).pop()
		for z: float in [0.2, -0.28]:
			k.paint(c, 0.2).push(Vector3(s * 0.15, 0.13, z)).sph(Vector3(0.09, 0.15, 0.1), 9, 7).pop()
	k.tube([Vector3(0, 0.52, -0.4), Vector3(0, 0.72, -0.56), Vector3(0, 0.88, -0.5)], [0.07, 0.06, 0.03], 7)
	k.paint(M.CORAL, 0.4).push(Vector3(0, 0.58, 0.2), Vector3(28, 0, 0)).torus(0.2, 0.04, 16, 6).pop()
	k.paint(M.PINK, 0.4).push(Vector3(0, 0.59, 0.6), Vector3(20, 0, 0)).sph(Vector3(0.05, 0.09, 0.03), 8, 6).pop()
	o["pet_dog"] = k
	# Katze
	k = MeshKit.new()
	c = Color("9a93b8")
	k.paint(c, 0.2).push(Vector3(0, 0.38, -0.05)).sph(Vector3(0.22, 0.22, 0.38), 16, 11).pop()
	k.push(Vector3(0, 0.74, 0.27)).sph(Vector3(0.29, 0.25, 0.25), 16, 11).pop()
	k.paint(M.WHITE, 0.25).push(Vector3(0, 0.67, 0.44)).sph(Vector3(0.14, 0.09, 0.1), 11, 7).pop()
	k.push(Vector3(0, 0.32, 0.18)).sph(Vector3(0.16, 0.16, 0.18), 11, 8).pop()
	k.paint(M.PINK, 0.5).push(Vector3(0, 0.71, 0.54)).ball(0.035, 7).pop()
	_face(k, 0.8, 0.46, 0.12, 0.065)
	for s: float in [-1.0, 1.0]:
		k.paint(c, 0.2).push(Vector3(s * 0.19, 0.92, 0.25), Vector3(0, 0, -s * 16)).lathe([Vector2(0.11, 0), Vector2(0, 0.24)], 8).pop()
		k.paint(M.PINK, 0.3).push(Vector3(s * 0.19, 0.94, 0.3), Vector3(0, 0, -s * 16)).lathe([Vector2(0.06, 0), Vector2(0, 0.14)], 7).pop()
		for z: float in [0.18, -0.26]:
			k.paint(c if z < 0.0 else M.WHITE, 0.2).push(Vector3(s * 0.12, 0.11, z)).sph(Vector3(0.075, 0.13, 0.09), 9, 7).pop()
		for i in 2:
			k.paint(M.WHITE, 0.3).rod(Vector3(s * 0.12, 0.68 - i * 0.03, 0.5), Vector3(s * 0.34, 0.71 - i * 0.08, 0.46), 0.008, 4)
	k.paint(c, 0.2).tube([Vector3(0, 0.44, -0.4), Vector3(0.06, 0.66, -0.58), Vector3(0.02, 0.95, -0.52), Vector3(-0.08, 1.05, -0.42)], [0.06, 0.055, 0.05, 0.03], 7)
	k.paint(M.SUN, 0.5).push(Vector3(0, 0.53, 0.2), Vector3(28, 0, 0)).torus(0.17, 0.035, 16, 6).pop()
	o["pet_cat"] = k
	# Drache
	k = MeshKit.new()
	c = Color("5cc98a")
	k.paint(c, 0.45).push(Vector3(0, 0.44, -0.02)).sph(Vector3(0.29, 0.31, 0.33), 16, 11).pop()
	k.push(Vector3(0, 0.88, 0.2)).sph(Vector3(0.3, 0.27, 0.29), 16, 11).pop()
	k.push(Vector3(0, 0.8, 0.45)).sph(Vector3(0.2, 0.14, 0.17), 12, 8).pop()
	k.paint(Color("ffe08a"), 0.3).push(Vector3(0, 0.4, 0.14)).sph(Vector3(0.21, 0.25, 0.21), 13, 9).pop()
	_face(k, 0.98, 0.42, 0.13, 0.08)
	for s: float in [-1.0, 1.0]:
		k.paint(M.DARK, 0.4).push(Vector3(s * 0.07, 0.85, 0.6)).ball(0.022, 6).pop()
		k.paint(Color("ffe08a"), 0.4).push(Vector3(s * 0.13, 1.1, 0.14), Vector3(-14, 0, -s * 14)).lathe([Vector2(0.05, 0), Vector2(0, 0.18)], 7).pop()
		k.paint(M.ORANGE, 0.4).push(Vector3(s * 0.4, 0.66, -0.16), Vector3(0, s * 24, s * 34)).sph(Vector3(0.24, 0.03, 0.17), 11, 5).pop()
		k.paint(c, 0.4).push(Vector3(s * 0.16, 0.1, 0.06)).sph(Vector3(0.11, 0.11, 0.16), 9, 7).pop()
	k.tube([Vector3(0, 0.3, -0.26), Vector3(0, 0.18, -0.52), Vector3(0.04, 0.3, -0.74)], [0.14, 0.09, 0.04], 8)
	k.paint(M.ORANGE, 0.4).push(Vector3(0.04, 0.34, -0.78), Vector3(30, 0, 0)).sph(Vector3(0.09, 0.1, 0.03), 8, 6).pop()
	for i in 4:
		k.push(Vector3(0, 1.12 - i * 0.19, 0.0 - i * 0.1), Vector3(-30 - i * 16, 0, 0)).lathe([Vector2(0.05, 0), Vector2(0, 0.13)], 5).pop()
	o["pet_dragon"] = k
	# Pinguin
	k = MeshKit.new()
	k.paint(Color("3b4a78"), 0.4).push(Vector3(0, 0.45, 0)).sph(Vector3(0.29, 0.42, 0.27), 16, 12).pop()
	k.push(Vector3(0, 0.92, 0.03)).ball(0.26, 14).pop()
	k.paint(M.WHITE, 0.3).push(Vector3(0, 0.42, 0.1)).sph(Vector3(0.21, 0.33, 0.2), 14, 10).pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.09, 0.92, 0.16)).sph(Vector3(0.12, 0.13, 0.12), 10, 8).pop()
		M.eye(k, Vector3(s * 0.1, 0.95, 0.25), 0.055)
		k.paint(Color("3b4a78"), 0.4).push(Vector3(s * 0.31, 0.5, 0), Vector3(0, 0, s * 22)).sph(Vector3(0.06, 0.25, 0.13), 9, 8).pop()
		k.paint(M.ORANGE, 0.4).push(Vector3(s * 0.12, 0.05, 0.1)).sph(Vector3(0.11, 0.05, 0.17), 9, 6).pop()
		k.paint(M.WHITE, 0.3)
	k.paint(M.ORANGE, 0.5).push(Vector3(0, 0.88, 0.3), Vector3(84, 0, 0)).lathe([Vector2(0.07, 0), Vector2(0, 0.17)], 9).pop()
	k.paint(M.CORAL, 0.3).push(Vector3(0, 0.74, 0.02)).torus(0.21, 0.06, 16, 7).pop()
	k.push(Vector3(0.12, 0.58, 0.24), Vector3(8, 0, -8)).rbox(Vector3(0.1, 0.28, 0.05), 0.02, 1).pop()
	o["pet_penguin"] = k
	var was := MeshKit.recolor      # Hüte behalten ihre kräftigen Farben
	MeshKit.recolor = false
	_hats(o)
	MeshKit.recolor = was


static func _ears(k: MeshKit, c: Color, inner: Color, r: float, x: float, y: float, tip: bool) -> void:
	for s: float in [-1.0, 1.0]:
		if tip:
			k.paint(c, 0.2).push(Vector3(s * x, y, 0), Vector3(0, 0, -s * 14)).lathe([Vector2(r, 0), Vector2(0, r * 2.1)], 9).pop()
			k.paint(inner, 0.2).push(Vector3(s * x, y + 0.01, 0.05), Vector3(0, 0, -s * 14)).lathe([Vector2(r * 0.55, 0), Vector2(0, r * 1.3)], 8).pop()
		else:
			k.paint(c, 0.2).push(Vector3(s * x, y, 0)).sph(Vector3(r, r, r * 0.5), 12, 8).pop()
			k.paint(inner, 0.2).push(Vector3(s * x, y, 0.05)).sph(Vector3(r * 0.6, r * 0.6, r * 0.4), 10, 7).pop()


## Kopf sitzt bei y = 0.78, Radius etwa 0.25. Kappe oben ab 0.9.
static func _hats(o: Dictionary) -> void:
	var cap := func(k: MeshKit, c: Color) -> void: k.paint(c, 0.2).push(Vector3(0, 0.86, -0.02)).lathe([Vector2(0.285, 0), Vector2(0.27, 0.1), Vector2(0.17, 0.19), Vector2(0, 0.22)], 18).pop()
	var k := MeshKit.new()                                   # 7 Kochmütze
	k.paint(M.WHITE, 0.2).push(Vector3(0, 0.95, 0)).cyl(0.24, 0.18, 0.02, 18).pop()
	for i in 6:
		k.push(Vector3(cos(i * 1.047) * 0.15, 1.2, sin(i * 1.047) * 0.15)).ball(0.15, 9).pop()
	k.push(Vector3(0, 1.26, 0)).ball(0.16, 9).pop()
	o["hat7"] = k
	k = MeshKit.new()                                        # 8 Piratenhut
	k.paint(M.DARK, 0.3).push(Vector3(0, 1.02, 0)).sph(Vector3(0.44, 0.17, 0.2), 16, 8).pop()
	k.push(Vector3(0, 1.08, 0)).sph(Vector3(0.24, 0.24, 0.22), 14, 9).pop()
	k.paint(M.GOLD, 0.6).push(Vector3(0, 0.99, 0)).torus(0.3, 0.02, 20, 5).pop()
	k.paint(M.WHITE, 0.3).push(Vector3(0, 1.14, 0.21)).sph(Vector3(0.075, 0.07, 0.03), 9, 6).pop()
	k.push(Vector3(0, 1.05, 0.21)).rbox(Vector3(0.18, 0.03, 0.03), 0.01, 1).pop()
	o["hat8"] = k
	k = MeshKit.new()                                        # 9 Raumhelm
	k.paint(M.WHITE, 0.7).push(Vector3(0, 0.84, 0), Vector3(-72, 0, 0)).torus(0.33, 0.065, 24, 8).pop()
	k.push(Vector3(0, 0.86, -0.1)).sph(Vector3(0.36, 0.37, 0.27), 18, 12).pop()
	k.paint(M.ORANGE, 0.5, 0.6).push(Vector3(0.12, 1.32, -0.08)).ball(0.05, 8).pop()
	k.paint(M.STONE, 0.6).rod(Vector3(0.12, 1.18, -0.08), Vector3(0.12, 1.3, -0.08), 0.015, 5)
	o["hat9"] = k
	k = MeshKit.new()                                        # 10 Tropenhelm
	k.paint(Color("e6cf9a"), 0.15).push(Vector3(0, 0.97, 0)).sph(Vector3(0.42, 0.04, 0.46), 20, 5).pop()
	k.push(Vector3(0, 0.98, 0)).sph(Vector3(0.28, 0.25, 0.3), 18, 9).pop()
	k.paint(Color("9a6240"), 0.3).push(Vector3(0, 1.01, 0)).torus(0.285, 0.028, 20, 6).pop()
	o["hat10"] = k
	k = MeshKit.new()                                        # 11 Sternenreif
	k.paint(M.GOLD, 0.8).push(Vector3(0, 0.98, 0)).torus(0.25, 0.022, 20, 6).pop()
	for s: float in [-1.0, 1.0]:
		k.rod(Vector3(s * 0.1, 1.0, 0), Vector3(s * 0.2, 1.3, 0), 0.012, 5)
		k.paint(M.SUN, 0.8, 1.0).push(Vector3(s * 0.21, 1.36, 0)).prism(MeshKit.star(5, 0.11, 0.05), 0.04).pop()
	o["hat11"] = k
	k = MeshKit.new()                                        # 12 Schlapphut mit Sonnenbrille
	k.paint(Color("5a5f70"), 0.2).push(Vector3(0, 0.97, 0)).cyl(0.44, 0.035, 0.014, 20).pop()
	k.push(Vector3(0, 0.98, 0)).lathe([Vector2(0.26, 0), Vector2(0.25, 0.2), Vector2(0.14, 0.27), Vector2(0, 0.22)], 18).pop()
	k.paint(M.DARK, 0.8).push(Vector3(0, 0.82, 0.24)).rbox(Vector3(0.36, 0.1, 0.05), 0.03, 2).pop()
	o["hat12"] = k
	k = MeshKit.new()                                        # 13 Dino-Kapuze
	cap.call(k, Color("6fcf6a"))
	for i in 4:
		k.paint(M.ORANGE, 0.3).push(Vector3(0, 1.08 - i * 0.05, 0.08 - i * 0.12), Vector3(-i * 26, 0, 0)).lathe([Vector2(0.06, 0), Vector2(0, 0.17)], 6).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.WHITE, 0.5).push(Vector3(s * 0.12, 1.04, 0.16)).ball(0.06, 8).pop()
		k.paint(M.DARK, 0.6).push(Vector3(s * 0.12, 1.05, 0.205)).ball(0.03, 7).pop()
	o["hat13"] = k
	k = MeshKit.new()                                        # 14 Roboterkopf
	k.paint(Color("c3cede"), 0.8).push(Vector3(0, 1.04, -0.02)).rbox(Vector3(0.5, 0.26, 0.46), 0.05, 2).pop()
	k.paint(M.STONE, 0.7).rod(Vector3(0, 1.15, 0), Vector3(0, 1.36, 0), 0.02, 6)
	k.paint(M.CORAL, 0.6, 1.0).push(Vector3(0, 1.4, 0)).ball(0.055, 8).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.SKY, 0.6, 0.9).push(Vector3(s * 0.12, 1.05, 0.21)).ball(0.045, 8).pop()
		k.paint(M.ORANGE, 0.5).push(Vector3(s * 0.27, 0.98, 0), Vector3(0, 0, 90)).cyl(0.06, 0.05, 0.01, 10).pop()
	o["hat14"] = k
	k = MeshKit.new()                                        # 15 Wikingerhelm
	k.paint(Color("b9b3a8"), 0.8).push(Vector3(0, 0.94, 0)).lathe([Vector2(0.28, 0), Vector2(0.26, 0.12), Vector2(0.15, 0.22), Vector2(0, 0.25)], 18).pop()
	k.paint(M.GOLD, 0.7).push(Vector3(0, 0.96, 0)).torus(0.28, 0.028, 20, 6).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.CREAM, 0.4).tube([Vector3(s * 0.25, 1.02, 0), Vector3(s * 0.43, 1.08, 0), Vector3(s * 0.46, 1.28, 0)], [0.07, 0.055, 0.01], 8)
	o["hat15"] = k
	k = MeshKit.new()                                        # 16 Froschkapuze
	cap.call(k, Color("58c06a"))
	for s: float in [-1.0, 1.0]:
		k.paint(Color("58c06a"), 0.3).push(Vector3(s * 0.14, 1.08, 0.08)).ball(0.1, 10).pop()
		k.paint(M.WHITE, 0.6).push(Vector3(s * 0.14, 1.1, 0.14)).ball(0.065, 9).pop()
		k.paint(M.DARK, 0.7).push(Vector3(s * 0.14, 1.1, 0.19)).ball(0.033, 7).pop()
	o["hat16"] = k
	k = MeshKit.new()                                        # 17 Katzenohren
	cap.call(k, Color("e8b56a"))
	_ears(k, Color("e8b56a"), M.PINK, 0.11, 0.17, 1.0, true)
	o["hat17"] = k
	k = MeshKit.new()                                        # 18 Eiskrone
	for i in 9:
		var a := TAU * i / 9.0
		k.paint(Color("bfe9ff"), 0.95, 0.35).push(Vector3(cos(a) * 0.23, 0.95, sin(a) * 0.23), Vector3(sin(a) * 10, 0, -cos(a) * 10)).lathe([Vector2(0.055, 0), Vector2(0, 0.32 if i % 2 == 0 else 0.2)], 5).pop()
	k.push(Vector3(0, 0.96, 0)).torus(0.24, 0.03, 18, 6).pop()
	o["hat18"] = k
	k = MeshKit.new()                                        # 19 Affenohren
	cap.call(k, Color("9a6240"))
	_ears(k, Color("9a6240"), Color("f2cfa0"), 0.12, 0.31, 0.9, false)
	o["hat19"] = k
	k = MeshKit.new()                                        # 20 Schafwolle
	for i in 11:
		var a := i * 2.4
		var r := 0.24 * sqrt(i / 11.0 + 0.1)
		k.paint(Color("fffaf2"), 0.05).push(Vector3(cos(a) * r, 1.06 - r * 0.45, sin(a) * r - 0.02)).ball(0.13, 9).pop()
	_ears(k, Color("4b4458"), Color("ffc4d8"), 0.09, 0.31, 0.88, false)
	o["hat20"] = k
	k = MeshKit.new()                                        # 21 Nixenhaar mit Muschelkrone
	cap.call(k, DressDeep.PINK)
	for i in 9:
		var a := lerpf(-2.0, 2.0, i / 8.0)
		var d := Vector3(sin(a), 0, -cos(a))
		k.paint(DressDeep.PINK.lerp(DressDeep.LILA, 0.5 * (i % 2)), 0.35).tube([Vector3(0, 1.10, -0.02) + d * 0.10, Vector3(0, 0.98, 0) + d * 0.28, Vector3(0, 0.74, 0) + d * 0.35, Vector3(0, 0.50, 0) + d * 0.33 + Vector3(0.03 * (1 if i % 2 else -1), 0, 0), Vector3(0, 0.34 + 0.06 * (i % 2), 0) + d * 0.40], [0.06, 0.09, 0.09, 0.075, 0.012], 7)
	DressDeep.shell(k, Vector3(0, 1.10, 0.20), 0.17, DressDeep.SUNNY, Vector3(-16, 0, 0), 0.26, DressDeep.PEARL, 7)
	for s: float in [-1.0, 1.0]:
		DressDeep.starfish(k, Vector3(s * 0.21, 1.06, 0.17), 0.085, DressDeep.CORAL, Vector3(-12, s * 34, 0))
		DressDeep.pearl(k, Vector3(s * 0.115, 1.09, 0.225), 0.035)
	o["hat21"] = k
	k = MeshKit.new()                                        # 22 Forscherhelm mit Lampe, Knochen und Farn
	cap.call(k, Color("8a5a3a"))
	k.push(Vector3(0, 0.93, 0.0), Vector3(-7, 0, 0))
	k.paint(Color("e9c98a"), 0.25).lathe([Vector2(0.47, -0.02), Vector2(0.48, 0.02), Vector2(0.385, 0.075), Vector2(0.37, 0.20), Vector2(0.29, 0.33), Vector2(0.12, 0.40), Vector2(0, 0.41)], 24)
	k.paint(Color("a8653a"), 0.2).push(Vector3(0, 0.105, 0)).torus(0.378, 0.030, 24, 6).pop()
	k.paint(Color("fff2b8"), 0.8, 1.6).push(Vector3(0, 0.19, 0.38)).ball(0.075, 11).pop()
	DinoKit.bone(k, Vector3(-0.20, 0.44, -0.02), Vector3(0.20, 0.44, -0.02), 0.045)
	k.pop()
	DressDino.fern(k, Vector3(0.33, 1.05, -0.16), 0.20, DressDino.FERN, 5)
	o["hat22"] = k
	k = MeshKit.new()                                        # 23 Grafenfrisur mit hohem Kragen und Fledermausschleife
	cap.call(k, Color("4a3d78"))
	k.paint(Color("4a3d78"), 0.6).push(Vector3(0, 1.02, 0.17), Vector3(62, 0, 0)).lathe([Vector2(0.13, -0.06), Vector2(0.09, 0.05), Vector2(0, 0.15)], 10).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("5b3f9a"), 0.3).tube([Vector3(s * 0.10, 0.50, -0.24), Vector3(s * 0.28, 0.62, -0.20), Vector3(s * 0.38, 0.82, -0.12)], [0.10, 0.13, 0.03], 8)
		k.paint(Color("e2455a"), 0.3).tube([Vector3(s * 0.12, 0.52, -0.18), Vector3(s * 0.27, 0.63, -0.14), Vector3(s * 0.355, 0.79, -0.08)], [0.07, 0.10, 0.02], 8)
	SpukKit.bat(k, Vector3(0, 0.47, 0.24), 0.17, Color("e2455a"), true)
	o["hat23"] = k
	k = MeshKit.new()                                        # 24 Lebkuchenhäuschen als Hut
	cap.call(k, Color("8a5a3a"))
	k.paint(XmasKit.ICING, 0.25).push(Vector3(0, 0.98, 0.0), Vector3(-6, 0, 0)).lathe([Vector2(0.42, 0.0), Vector2(0.43, 0.05), Vector2(0.30, 0.10), Vector2(0, 0.10)], 20).pop()
	k.push(Vector3(0, 1.04, -0.02), Vector3(-6, 0, 0))
	XmasKit.hut(k, Vector3.ZERO, 0.56, XmasKit.RED)
	k.pop()
	XmasKit.gumdrop(k, Vector3(0.28, 1.05, 0.16), 0.055, XmasKit.GREEN, 8)
	XmasKit.gumdrop(k, Vector3(-0.28, 1.05, 0.16), 0.055, XmasKit.GOLD, 8)
	o["hat24"] = k
