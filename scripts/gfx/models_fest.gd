class_name ModelsFest
extends RefCounted
## Festschmuck der vier Jahreszeiten: je ein großes Stück fürs Tor, ein kleines für Zaun und Suchspiel, ein Hut.

const M := preload("res://scripts/gfx/models.gd")
const PUMP := Color("ff8a1f")


static func _egg(k: MeshKit, s: float, a: Color, b: Color, c: Color) -> void:
	k.paint(a, 0.6).lathe([Vector2(0, 0), Vector2(0.45 * s, 0.1 * s), Vector2(0.72 * s, 0.42 * s), Vector2(0.76 * s, 0.75 * s), Vector2(0.62 * s, 1.25 * s), Vector2(0.34 * s, 1.68 * s), Vector2(0, 1.86 * s)], 26, [a, a, b, a, c, a, a])
	for i in 9:
		var t := TAU * i / 9.0
		k.paint(c, 0.6).push(Vector3(cos(t) * 0.76 * s, 0.62 * s, sin(t) * 0.76 * s)).ball(0.075 * s, 8).pop()


static func _pumpkin(k: MeshKit, s: float, face: bool) -> void:
	for i in 10:
		var t := TAU * i / 10.0
		k.paint(PUMP if i % 2 == 0 else Color("f5750f"), 0.45).push(Vector3(cos(t) * 0.42 * s, 0.62 * s, sin(t) * 0.42 * s), Vector3(0, -rad_to_deg(t), 0)).sph(Vector3(0.5 * s, 0.62 * s, 0.3 * s), 12, 10).pop()
	k.paint(M.LEAF, 0.3).tube([Vector3(0, 1.1 * s, 0), Vector3(0.03 * s, 1.35 * s, 0), Vector3(0.2 * s, 1.5 * s, 0.04 * s)], [0.12 * s, 0.09 * s, 0.07 * s], 8)
	if face:
		k.paint(M.BULB, 0.3, 1.0)
		for e: float in [-1.0, 1.0]:
			k.push(Vector3(e * 0.27 * s, 0.78 * s, 0.82 * s), Vector3(-6, e * 16, 0)).sph(Vector3(0.12 * s, 0.17 * s, 0.05 * s), 10, 8).pop()
		for i in 7:
			var u := (i - 3) / 3.0
			k.push(Vector3(u * 0.4 * s, (0.4 + u * u * 0.13) * s, (0.9 - u * u * 0.14) * s)).ball(0.065 * s, 8).pop()


static func _gift(k: MeshKit, p: Vector3, s: float, a: Color, b: Color, rot := 0.0) -> void:
	k.push(p, Vector3(0, rot, 0))
	k.paint(a, 0.5).push(Vector3(0, 0.42 * s, 0)).rbox(Vector3(0.84, 0.84, 0.84) * s, 0.06 * s, 2).pop()
	k.paint(b, 0.6).push(Vector3(0, 0.43 * s, 0)).rbox(Vector3(0.2, 0.88, 0.87) * s, 0.02 * s, 1).pop()
	k.push(Vector3(0, 0.43 * s, 0)).rbox(Vector3(0.87, 0.88, 0.2) * s, 0.02 * s, 1).pop()
	for e: float in [-1.0, 1.0]:
		k.push(Vector3(e * 0.16 * s, 0.96 * s, 0), Vector3(0, 0, e * 35)).sph(Vector3(0.2, 0.12, 0.09) * s, 10, 8).pop()
	k.pop()


static func add(o: Dictionary) -> void:
	# --- Blütenfest
	var k := MeshKit.new()
	k.paint(Color("a8794a"), 0.1).torus(1.35, 0.3, 26, 10)
	for i in 26:
		var a := i * 2.4
		k.paint([Color("c4935c"), Color("8f6338")][i % 2], 0.1).push(Vector3(cos(a) * 1.35, 0.2 + (i % 3) * 0.09, sin(a) * 1.35), Vector3(12 * (i % 3), -rad_to_deg(a) + 70, 8)).cyl(0.05, 0.9, 0.02, 6).pop()
	k.push(Vector3(0, 0.15, 0), Vector3(4, 0, -5))
	_egg(k, 1.55, Color("ff9fcf"), Color("fff3a8"), Color("8fd8ff"))
	k.pop()
	k.push(Vector3(1.45, 0.05, 1.0), Vector3(0, 0, 14))
	_egg(k, 0.6, Color("8fe0a8"), Color("ffffff"), Color("ffb347"))
	k.pop()
	k.push(Vector3(-1.4, 0.05, 1.15), Vector3(0, 0, -12))
	_egg(k, 0.52, Color("b69cff"), Color("fff3a8"), Color("ff8ac5"))
	k.pop()
	for i in 9:
		var a := i * 0.75 + 0.3
		var p := Vector3(cos(a) * 1.9, 0, sin(a) * 1.8)
		k.paint(M.LEAF, 0.2).rod(p, p + Vector3.UP * 0.5, 0.035, 6)
		k.paint([M.PINK, M.SUN, M.WHITE][i % 3], 0.4)
		for j in 6:
			k.push(p + Vector3(cos(j * 1.047) * 0.13, 0.53, sin(j * 1.047) * 0.13)).sph(Vector3(0.1, 0.05, 0.1), 8, 6).pop()
		k.paint(M.ORANGE, 0.4).push(p + Vector3.UP * 0.55).ball(0.07, 8).pop()
	o["fest_spring"] = k
	# --- Sommerfest
	k = MeshKit.new()
	k.paint(Color("ffe2a0"), 0.1).sph(Vector3(2.2, 0.35, 2.0), 24, 10)
	k.paint(M.WHITE, 0.5).rod(Vector3(0, 0.1, -0.4), Vector3(0.35, 3.6, -0.55), 0.07, 8)
	k.push(Vector3(0.33, 2.85, -0.54), Vector3(-3, 0, -6)).lathe([Vector2(1.75, 0), Vector2(1.7, 0.06), Vector2(1.1, 0.5), Vector2(0.45, 0.75), Vector2(0, 0.8)], 24, [M.CORAL, M.CORAL, M.WHITE, M.CORAL]).pop()
	for i in 8:
		var a := TAU * i / 8.0
		k.paint([M.CORAL, M.SUN][i % 2], 0.4).push(Vector3(0.33 + cos(a) * 1.7, 2.82 - cos(a) * 0.17, -0.54 + sin(a) * 1.7)).ball(0.12, 8).pop()
	k.push(Vector3(1.15, 0.85, 0.9))
	for i in 6:
		k.paint([M.CORAL, M.WHITE, M.SKY, M.WHITE, M.SUN, M.WHITE][i], 0.8).push(Vector3.ZERO, Vector3(0, i * 60, 20)).sph(Vector3(0.6, 0.6, 0.6), 16, 12).pop()
	k.paint(M.WHITE, 0.8).push(Vector3.ZERO).ball(0.58, 14).pop()
	for i in 6:
		k.paint([M.CORAL, M.SKY, M.SUN, M.CORAL, M.SKY, M.SUN][i], 0.8).push(Vector3.ZERO, Vector3(20, i * 30, 0)).torus(0.55, 0.075, 22, 6).pop()
	k.pop()
	k.paint(M.MINT, 0.7).push(Vector3(-1.35, 1.35, -0.2), Vector3(-6, 12, 10)).sph(Vector3(0.36, 1.35, 0.09), 14, 16).pop()
	k.paint(M.SUN, 0.7).push(Vector3(-1.33, 1.35, -0.12), Vector3(-6, 12, 10)).sph(Vector3(0.1, 1.25, 0.07), 10, 14).pop()
	k.paint(M.SKY, 0.5).push(Vector3(-0.6, 0.3, 1.2)).cyl(0.3, 0.45, 0.04, 14, 0.38).pop()
	o["fest_summer"] = k
	# --- Kürbisfest
	k = MeshKit.new()
	_pumpkin(k, 1.75, true)
	k.push(Vector3(1.75, 0, 0.8), Vector3(0, 24, 0))
	_pumpkin(k, 0.62, true)
	k.pop()
	k.push(Vector3(-1.7, 0, 0.9), Vector3(0, -26, 0))
	_pumpkin(k, 0.75, true)
	k.pop()
	k.paint(Color("6b46b8"), 0.4).push(Vector3(0.1, 1.95, 0), Vector3(-6, 0, -7)).cyl(1.05, 0.1, 0.04, 22).pop()
	k.push(Vector3(0.1, 2.0, 0), Vector3(-6, 0, -7)).lathe([Vector2(0.62, 0), Vector2(0.42, 0.7), Vector2(0.2, 1.4), Vector2(0, 1.75)], 18).pop()
	k.paint(M.SUN, 0.5).push(Vector3(0.1, 2.06, 0), Vector3(-6, 0, -7)).torus(0.62, 0.09, 22, 6).pop()
	o["fest_autumn"] = k
	# --- Winterzauber
	k = MeshKit.new()
	k.paint(Color("9a6240"), 0.2).cyl(0.3, 0.7, 0.04, 12)
	for i in 5:
		var r := 1.75 - i * 0.33
		k.paint(Color("2f9e5f") if i % 2 == 0 else Color("3bb36e"), 0.25).push(Vector3(0, 0.55 + i * 0.78, 0)).lathe([Vector2(r * 0.55, 0.08), Vector2(r, 0), Vector2(r * 0.93, 0.1), Vector2(r * 0.42, 0.85), Vector2(0, 1.25)], 20).pop()
	for i in 34:
		var y := 0.72 + i * 0.112
		var a := i * 0.95
		var r := lerpf(1.62, 0.3, i / 33.0)
		k.paint([M.RED, M.SUN, M.SKY, M.PINK, M.WHITE][i % 5], 0.8, 1.0).push(Vector3(cos(a) * r, y, sin(a) * r)).ball(0.105, 9).pop()
	k.paint(M.GOLD, 0.8, 1.0).push(Vector3(0, 5.05, 0)).prism(MeshKit.star(5, 0.52, 0.24), 0.18).pop()
	_gift(k, Vector3(1.4, 0, 1.0), 0.75, M.CORAL, M.SUN, 20)
	_gift(k, Vector3(-1.35, 0, 1.1), 0.9, M.SKY, M.WHITE, -15)
	_gift(k, Vector3(0.2, 0, 1.75), 0.55, M.LILAC, M.PINK, 40)
	o["fest_winter"] = k
	# --- klein, für Zaun und Suchspiel
	k = MeshKit.new()
	_egg(k, 0.34, Color("8fd8ff"), Color("ffffff"), Color("ff8ac5"))
	o["find_spring"] = k
	k = MeshKit.new()
	k.push(Vector3(0, 0.3, 0)).paint(M.WHITE, 0.8).ball(0.285, 14)
	for i in 4:
		k.paint([M.CORAL, M.SKY, M.SUN, M.MINT][i], 0.8).push(Vector3.ZERO, Vector3(20, i * 45, 0)).torus(0.26, 0.05, 18, 6).pop()
	k.pop()
	o["find_summer"] = k
	k = MeshKit.new()
	_pumpkin(k, 0.36, true)
	o["find_autumn"] = k
	k = MeshKit.new()
	_gift(k, Vector3.ZERO, 0.6, M.CORAL, M.SUN)
	o["find_winter"] = k
	# --- Hüte, sitzen wie die aus dem Hutladen
	k = MeshKit.new()
	k.paint(M.LEAF, 0.3).push(Vector3(0, 0.99, 0)).torus(0.24, 0.028, 20, 6).pop()
	for i in 9:
		var a := TAU * i / 9.0
		k.paint([M.PINK, M.WHITE, M.SUN][i % 3], 0.4).push(Vector3(cos(a) * 0.245, 1.01, sin(a) * 0.245)).sph(Vector3(0.062, 0.05, 0.062), 8, 6).pop()
	o["hat3"] = k
	k = MeshKit.new()
	k.paint(Color("f7d58a"), 0.2).push(Vector3(0, 0.98, 0)).cyl(0.42, 0.03, 0.012, 22).pop()
	k.push(Vector3(0, 0.98, 0)).lathe([Vector2(0.25, 0), Vector2(0.23, 0.13), Vector2(0.14, 0.2), Vector2(0, 0.215)], 18).pop()
	k.paint(M.CORAL, 0.4).push(Vector3(0, 1.02, 0)).torus(0.245, 0.024, 20, 6).pop()
	o["hat4"] = k
	k = MeshKit.new()
	k.paint(Color("6b46b8"), 0.4).push(Vector3(0, 0.99, 0)).cyl(0.37, 0.03, 0.012, 20).pop()
	k.lathe([Vector2(0.23, 1.0), Vector2(0.16, 1.2), Vector2(0.08, 1.38), Vector2(0, 1.52)], 16)
	k.paint(PUMP, 0.5).push(Vector3(0, 1.04, 0)).torus(0.225, 0.026, 20, 6).pop()
	o["hat5"] = k
	k = MeshKit.new()
	k.paint(M.RED, 0.15).lathe([Vector2(0.275, 0.92), Vector2(0.275, 1.0), Vector2(0.2, 1.17), Vector2(0.09, 1.3), Vector2(0, 1.34)], 18)
	k.paint(M.WHITE, 0.1).push(Vector3(0, 0.93, 0)).torus(0.268, 0.052, 20, 8).pop()
	k.push(Vector3(0, 1.36, 0)).ball(0.085, 10).pop()
	o["hat6"] = k
