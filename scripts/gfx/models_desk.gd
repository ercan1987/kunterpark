class_name ModelsDesk
extends RefCounted
## Kassenhäuschen am Tor: Kasse mit Schublade, Kessy Känguru, Drehkreuz und Absperrseil.

const M := preload("res://scripts/gfx/models.gd")


static func add(o: Dictionary) -> void:
	_booth(o)
	_register(o)
	_keeper(o)
	_gate(o)
	_bot(o)


## Kartenautomat: rundlich, mit freundlichem Bildschirm und einer Karte im Schlitz.
static func _bot(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(M.STONE, 0.2).push(Vector3(0, 0.05, 0)).rbox(Vector3(0.92, 0.1, 0.7), 0.05, 2).pop()
	k.paint(M.RED, 0.45).push(Vector3(0, 0.78, 0)).rbox(Vector3(0.78, 1.4, 0.52), 0.2, 4).pop()
	k.paint(M.CREAM, 0.4).push(Vector3(0, 1.12, 0.235)).rbox(Vector3(0.62, 0.5, 0.08), 0.06, 2).pop()
	k.paint(Color("2b6f8f"), 0.9, 0.25).push(Vector3(0, 1.12, 0.275)).rbox(Vector3(0.52, 0.4, 0.03), 0.04, 2).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("d8fff4"), 0.6, 0.8).push(Vector3(s * 0.12, 1.16, 0.293)).sph(Vector3(0.035, 0.06, 0.012), 10, 6).pop()
	k.paint(Color("d8fff4"), 0.6, 0.8).tube([Vector3(-0.09, 1.04, 0.294), Vector3(0.0, 1.005, 0.294), Vector3(0.09, 1.04, 0.294)], [0.013, 0.015, 0.013], 6)
	k.paint(M.GOLD.darkened(0.1), 0.8).push(Vector3(0, 0.72, 0.262)).rbox(Vector3(0.4, 0.07, 0.05), 0.02, 1).pop()
	k.paint(M.SUN, 0.4).push(Vector3(0, 0.66, 0.31), Vector3(28, 0, 0)).rbox(Vector3(0.26, 0.15, 0.015), 0.006, 1).pop()
	for i in 3:
		k.paint([M.MINT, M.SUN, M.SKY][i], 0.6).push(Vector3(-0.17 + i * 0.17, 0.46, 0.26), Vector3(90, 0, 0)).cyl(0.05, 0.04, 0.012, 12).pop()
	k.paint(M.CREAM, 0.5).push(Vector3(0, 1.49, 0)).rbox(Vector3(0.86, 0.1, 0.6), 0.05, 2).pop()
	k.paint(M.GOLD, 0.8, 0.4).push(Vector3(0, 1.72, 0)).prism(MeshKit.star(5, 0.17, 0.08), 0.08).pop()
	o["desk_bot"] = k


static func _booth(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(M.STONE, 0.2).push(Vector3(0, 0.06, 0)).rbox(Vector3(2.3, 0.12, 2.0), 0.06, 2).pop()
	k.paint(M.RED, 0.4).push(Vector3(0, 0.52, 0.1)).rbox(Vector3(2.0, 0.86, 1.35), 0.16, 3).pop()
	for i in 5:
		k.paint(M.CREAM if i % 2 == 0 else M.SUN, 0.4).push(Vector3(-0.72 + i * 0.36, 0.52, 0.78)).rbox(Vector3(0.36, 0.78, 0.06), 0.025, 1).pop()
	k.paint(M.CREAM, 0.5).push(Vector3(0, 0.99, 0.42)).rbox(Vector3(2.16, 0.1, 0.92), 0.05, 2).pop()
	k.paint(M.SKY.lightened(0.25), 0.3).push(Vector3(0, 1.45, -0.72)).rbox(Vector3(1.96, 1.95, 0.1), 0.04, 1).pop()
	for x: float in [-0.95, 0.95]:
		k.paint(M.CREAM, 0.5).push(Vector3(x, 1.0, 0.72)).cyl(0.055, 1.5, 0.01, 10).pop()
		k.paint(M.CREAM, 0.5).push(Vector3(x, 0.1, -0.72)).cyl(0.055, 2.4, 0.01, 10).pop()
	# gestreiftes Zeltdach
	k.push(Vector3(0, 2.42, 0)).lathe([Vector2(1.5, 0), Vector2(1.46, 0.08), Vector2(0.9, 0.55), Vector2(0.32, 1.0), Vector2(0, 1.15)], 20, [M.RED, M.CREAM]).pop()
	for i in 20:
		var a := TAU * (i + 0.5) / 20.0
		k.paint(M.RED if i % 2 == 0 else M.CREAM, 0.35).push(Vector3(cos(a) * 1.45, 2.38, sin(a) * 1.45)).sph(Vector3(0.22, 0.18, 0.22), 10, 5).pop()
	k.paint(M.GOLD, 0.8, 0.5).push(Vector3(0, 3.78, 0)).prism(MeshKit.star(5, 0.28, 0.13), 0.12).pop()
	# Schild wie eine Eintrittskarte
	k.paint(M.SUN, 0.5, 0.15).push(Vector3(0, 2.78, 1.28), Vector3(-10, 0, 0)).rbox(Vector3(1.9, 0.62, 0.12), 0.1, 2).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.RED, 0.4).push(Vector3(s * 0.95, 2.78, 1.29), Vector3(80, 0, 0)).cyl(0.13, 0.2, 0.02, 12).pop()
	# Blumenkasten und Kartenrolle
	k.paint(M.CORAL, 0.6).push(Vector3(-0.72, 1.12, 0.5), Vector3(0, 0, 90)).cyl(0.13, 0.12, 0.02, 14).pop()
	o["desk_booth"] = k


static func _register(o: Dictionary) -> void:
	# altmodische Kasse mit Glocke, Tasten und großer Anzeige
	var k := MeshKit.new()
	k.paint(M.GOLD.darkened(0.1), 0.7).push(Vector3(0, 0.03, 0)).rbox(Vector3(0.86, 0.06, 0.66), 0.03, 1).pop()
	k.paint(Color("2f7fd6"), 0.6)
	k.push(Vector3(0, 0.2, 0)).rbox(Vector3(0.8, 0.28, 0.6), 0.05, 2).pop()
	k.push(Vector3(0, 0.42, -0.1)).rbox(Vector3(0.78, 0.3, 0.4), 0.09, 2).pop()
	k.push(Vector3(0, 0.37, 0.12), Vector3(38, 0, 0)).rbox(Vector3(0.76, 0.12, 0.38), 0.04, 1).pop()
	for y in 3:
		for x in 5:
			k.paint([M.CREAM, M.SUN, M.CORAL, M.MINT, M.CREAM][(x + y) % 5], 0.6).push(Vector3(-0.26 + x * 0.13, 0.36 + y * 0.075, 0.27 - y * 0.095), Vector3(38, 0, 0)).cyl(0.045, 0.06, 0.012, 10).pop()
	k.paint(Color("2f7fd6"), 0.6).push(Vector3(0, 0.74, -0.14)).rbox(Vector3(0.84, 0.36, 0.2), 0.07, 2).pop()
	k.paint(M.GOLD, 0.8).push(Vector3(0, 0.74, -0.04)).rbox(Vector3(0.74, 0.27, 0.03), 0.03, 1).pop()
	k.paint(Color("17342a"), 0.8).push(Vector3(0, 0.74, -0.02)).rbox(Vector3(0.66, 0.2, 0.02), 0.02, 1).pop()
	k.paint(M.GOLD, 0.9).push(Vector3(0.0, 0.92, -0.14)).sph(Vector3(0.1, 0.08, 0.1), 12, 6).pop()
	k.paint(M.GOLD, 0.8).rod(Vector3(0.42, 0.3, 0.0), Vector3(0.56, 0.42, 0.0), 0.025, 8)
	k.rod(Vector3(0.56, 0.42, 0.0), Vector3(0.56, 0.62, 0.05), 0.025, 8)
	k.paint(M.CORAL, 0.7).push(Vector3(0.56, 0.66, 0.06)).ball(0.06, 10).pop()
	o["desk_register"] = k
	# Schublade mit Scheinen und Münzen
	k = MeshKit.new()
	k.paint(M.CREAM, 0.4).push(Vector3(0, -0.055, 0)).rbox(Vector3(0.7, 0.03, 0.42), 0.01, 1).pop()
	k.paint(M.GOLD, 0.7).push(Vector3(0, 0, 0.22)).rbox(Vector3(0.76, 0.16, 0.05), 0.02, 1).pop()
	k.paint(M.CORAL, 0.6).push(Vector3(0, 0, 0.26)).ball(0.04, 8).pop()
	for i in 4:
		k.paint([M.MINT, M.SKY, M.LILAC, M.PINK][i], 0.3).push(Vector3(-0.25 + i * 0.165, -0.015, -0.07)).rbox(Vector3(0.14, 0.05, 0.2), 0.01, 1).pop()
		k.paint(M.GOLD, 0.9).push(Vector3(-0.25 + i * 0.165, -0.04, 0.12)).cyl(0.055, 0.07, 0.01, 10).pop()
	o["desk_drawer"] = k


static func _keeper(o: Dictionary) -> void:
	# Kessy Känguru: hat Kleingeld im Beutel
	var fur := Color("d99a5b")
	var light := Color("f7d9ae")
	var k := MeshKit.new()
	k.paint(fur, 0.35).push(Vector3(0, 0.35, 0)).sph(Vector3(0.36, 0.5, 0.3), 18, 12).pop()
	k.paint(light, 0.35).push(Vector3(0, 0.34, 0.12)).sph(Vector3(0.25, 0.38, 0.22), 14, 10).pop()
	k.paint(Color("2fae8f"), 0.4).push(Vector3(0, 0.62, 0.02)).sph(Vector3(0.33, 0.14, 0.28), 16, 6).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(fur, 0.35).tube([Vector3(s * 0.28, 0.58, 0.05), Vector3(s * 0.42, 0.4, 0.22), Vector3(s * 0.3, 0.3, 0.44)], [0.09, 0.08, 0.07], 8)
		k.push(Vector3(s * 0.15, 1.3, -0.05), Vector3(-8, 0, -s * 12)).sph(Vector3(0.1, 0.3, 0.06), 12, 10).pop()
		k.paint(M.PINK.lightened(0.3), 0.3).push(Vector3(s * 0.15, 1.3, -0.005), Vector3(-8, 0, -s * 12)).sph(Vector3(0.06, 0.22, 0.04), 10, 8).pop()
	k.paint(fur, 0.35).push(Vector3(0, 0.96, 0)).sph(Vector3(0.28, 0.26, 0.26), 18, 12).pop()
	k.paint(light, 0.35).push(Vector3(0, 0.88, 0.2)).sph(Vector3(0.17, 0.14, 0.16), 14, 10).pop()
	k.paint(M.DARK, 0.8).push(Vector3(0, 0.95, 0.35)).sph(Vector3(0.06, 0.045, 0.04), 10, 6).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.12, 1.03, 0.22), 0.065)
	M.smile(k, Vector3(0, 0.84, 0.345), 0.07, 0.013, 0.02)
	k.paint(M.RED, 0.5).push(Vector3(0, 1.17, 0.0), Vector3(-6, 0, 0)).cyl(0.19, 0.13, 0.04, 16).pop()
	k.paint(M.GOLD, 0.8).push(Vector3(0, 1.23, 0.19)).prism(MeshKit.star(5, 0.06, 0.03), 0.03).pop()
	o["desk_keeper"] = k


static func _gate(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(M.STONE, 0.2).cyl(0.26, 0.1, 0.03, 16)
	k.push(Vector3(0, 0.1, 0)).lathe([Vector2(0.15, 0), Vector2(0.15, 0.95), Vector2(0.1, 1.0)], 14, [M.SKY, M.CREAM]).pop()
	k.paint(M.GOLD, 0.8).push(Vector3(0, 1.18, 0)).ball(0.13, 14).pop()
	o["desk_post"] = k
	k = MeshKit.new()
	for i in 3:
		var a := TAU * i / 3.0
		k.paint(M.CORAL, 0.6).rod(Vector3.ZERO, Vector3(cos(a) * 0.92, 0, sin(a) * 0.92), 0.045, 8)
		k.paint(M.CREAM, 0.5).push(Vector3(cos(a) * 0.92, 0, sin(a) * 0.92)).ball(0.07, 8).pop()
	o["desk_arms"] = k
	for e: Array in [["desk_rope", 4], ["desk_rope1", 1]]:
		k = MeshKit.new()
		for i in int(e[1]) + 1:
			M._candy_post(k, Vector3(0, 0, i * 1.5), 0.62, M.SKY if i % 2 == 0 else M.CORAL)
			if i > 0:
				M._rope(k, Vector3(0, 0.58, (i - 1) * 1.5), Vector3(0, 0.58, i * 1.5), M.SUN)
		o[e[0]] = k
