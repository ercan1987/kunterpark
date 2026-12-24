class_name ModelsLab
extends RefCounted
## Erfinderwerkstatt von Professor Uhu.

const M := preload("res://scripts/gfx/models.gd")


static func add(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(Color("d9ecf7"), 0.2).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.8, 0.1, 5.8), 0.05, 1).pop()
	k.push(Vector3(0, 0.1, -0.5)).lathe([Vector2(1.95, 0), Vector2(1.95, 0.35), Vector2(1.85, 0.4), Vector2(1.85, 2.3), Vector2(2.0, 2.4), Vector2(2.0, 2.6)], 28, [M.MINT, M.CREAM]).pop()
	k.paint(M.LILAC, 0.6).push(Vector3(0, 2.65, -0.5)).lathe([Vector2(1.98, 0), Vector2(1.75, 0.75), Vector2(1.2, 1.35), Vector2(0.45, 1.7), Vector2(0, 1.74)], 28).pop()
	for i in 8:
		var a := TAU * i / 8.0
		k.paint(M.GOLD, 0.7).tube([Vector3(cos(a) * 1.99, 2.66, -0.5 + sin(a) * 1.99), Vector3(cos(a) * 1.77, 3.42, -0.5 + sin(a) * 1.77), Vector3(cos(a) * 1.22, 4.02, -0.5 + sin(a) * 1.22), Vector3(cos(a) * 0.46, 4.37, -0.5 + sin(a) * 0.46)], 0.05, 6)
	# Riesenglühbirne auf dem Dach
	k.paint(M.STONE, 0.7).push(Vector3(0, 4.35, -0.5)).cyl(0.36, 0.42, 0.05, 16).pop()
	k.paint(M.BULB, 0.9, 1.0).push(Vector3(0, 5.35, -0.5)).sph(Vector3(0.7, 0.78, 0.7), 20, 14).pop()
	# Tür und Fenster mit Professor Uhu
	k.paint(M.CORAL, 0.4).push(Vector3(0, 0.95, 1.3)).rbox(Vector3(0.95, 1.7, 0.2), 0.3, 3).pop()
	k.paint(M.GOLD, 0.8).push(Vector3(0.3, 0.9, 1.43)).ball(0.07, 8).pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 1.45, -0.5), Vector3(0, s * 48, 0))
		k.paint(M.GOLD, 0.7).push(Vector3(0, 0, 1.86), Vector3(90, 0, 0)).torus(0.44, 0.08, 22, 8).pop()
		k.paint(M.BULB, 0.6, 0.8).push(Vector3(0, 0, 1.83)).sph(Vector3(0.42, 0.42, 0.06), 18, 8).pop()
		k.pop()
	k.push(Vector3(1.32, 1.42, 1.02), Vector3(0, 48, 0))
	k.paint(Color("9a6240"), 0.35).push(Vector3(0, 0, 0)).sph(Vector3(0.3, 0.33, 0.24), 14, 10).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.WHITE, 0.7).push(Vector3(s * 0.13, 0.07, 0.2)).sph(Vector3(0.13, 0.13, 0.06), 12, 8).pop()
		k.paint(M.DARK, 0.8).push(Vector3(s * 0.12, 0.07, 0.26)).ball(0.05, 8).pop()
		k.paint(M.GOLD, 0.8).push(Vector3(s * 0.13, 0.07, 0.235), Vector3(90, 0, 0)).torus(0.14, 0.018, 16, 6).pop()
		k.paint(Color("9a6240"), 0.35).push(Vector3(s * 0.2, 0.3, 0), Vector3(0, 0, -s * 26)).lathe([Vector2(0.08, 0), Vector2(0, 0.2)], 6).pop()
	k.paint(M.ORANGE, 0.5).push(Vector3(0, -0.05, 0.27)).lathe([Vector2(0.05, 0), Vector2(0, 0.09)], 6).pop()
	k.pop()
	# Kessel, Rohre und blubbernde Kolben
	k.paint(M.ORANGE, 0.6).push(Vector3(-2.2, 0.1, 1.2)).lathe([Vector2(0.5, 0), Vector2(0.62, 0.4), Vector2(0.5, 1.0), Vector2(0.2, 1.25), Vector2(0.2, 1.5)], 18).pop()
	k.paint(M.STONE, 0.7).tube([Vector3(-2.2, 1.55, 1.2), Vector3(-2.2, 2.4, 1.0), Vector3(-1.9, 3.0, 0.4), Vector3(-1.5, 3.1, 0.1)], 0.14, 10)
	for e: Array in [[2.0, 1.75, M.SKY, 0.36], [2.45, 1.1, M.PINK, 0.28], [1.45, 2.3, M.LEAF, 0.26]]:
		k.paint(e[2], 0.95, 0.4).push(Vector3(e[0], 0.1, e[1])).lathe([Vector2(e[3], 0), Vector2(e[3] * 1.15, e[3] * 0.7), Vector2(e[3] * 0.36, e[3] * 1.8), Vector2(e[3] * 0.36, e[3] * 2.6), Vector2(e[3] * 0.46, e[3] * 2.7)], 16).pop()
	k.paint(M.SUN, 0.5, 0.1).push(Vector3(0, 2.36, 1.5), Vector3(-8, 0, 0)).rbox(Vector3(2.5, 0.52, 0.12), 0.14, 2).pop()
	o["lab_base"] = k
	k = MeshKit.new()
	k.paint(M.GOLD, 0.7).push(Vector3.ZERO, Vector3(90, 0, 0)).cyl(0.55, 0.16, 0.03, 20).pop()
	for i in 9:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 40))
		k.push(Vector3(0, 0.62, 0)).rbox(Vector3(0.2, 0.24, 0.16), 0.03, 1).pop()
		k.pop()
	k.paint(M.CORAL, 0.6).push(Vector3(0, 0, 0.1), Vector3(90, 0, 0)).cyl(0.2, 0.08, 0.02, 14).pop()
	o["lab_gear"] = k
	# Pfeil, der im Besuchermodus den Weg zeigt
	k = MeshKit.new()
	k.paint(M.SUN, 0.6, 0.35)
	k.push(Vector3(0, 0, 0.32), Vector3(90, 0, 0)).lathe([Vector2(0.3, 0), Vector2(0.27, 0.07), Vector2(0, 0.44)], 18).pop()
	k.push(Vector3(0, 0, -0.32), Vector3(90, 0, 0)).cyl(0.12, 0.7, 0.05, 14).pop()
	o["guide_arrow"] = k
