class_name ModelsFair
extends RefCounted
## Neue Spielbuden (Tierrennen, Ringe, Krakel, Greifer), Renntiere je Land und die großen Preise.

const M := preload("res://scripts/gfx/models.gd")
const RACERS := {"home": "race_horse", "desert": "race_camel", "snow": "race_penguin", "jungle": "race_turtle", "cloud": "race_unicorn", "deep": "race_seahorse", "dino": "race_raptor", "spuk": "race_cat", "xmas": "race_reindeer"}


static func add(o: Dictionary) -> void:
	_race(o)
	_animals(o)
	_rings(o)
	_whack(o)
	_claw(o)
	_toys(o)
	ModelsPals.all(o)


## Tierrennen: lange Bude, hinten fünf Bahnen übereinander, vorne fünf Rampen.
static func _race(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(M.STONE.lerp(M.CREAM, 0.6), 0.2).push(Vector3(0, 0.05, 0)).rbox(Vector3(9.9, 0.1, 5.9), 0.05).pop()
	k.paint(Color("cdeaff"), 0.3, 0.12).push(Vector3(0, 2.78, -2.65)).rbox(Vector3(9.3, 5.36, 0.2), 0.08).pop()
	for i in 5:
		var y := 1.42 + i * 0.8
		k.paint([Color("dcb277"), Color("e6c08a")][i % 2], 0.15).push(Vector3(0, y - 0.06, -2.2)).rbox(Vector3(9.0, 0.1, 0.72), 0.03, 1).pop()
		k.paint(M.WHITE, 0.3).push(Vector3(0, y + 0.05, -1.86)).rbox(Vector3(9.0, 0.12, 0.05), 0.02, 1).pop()
		k.paint([M.RED, M.SUN, M.LEAF, M.SKY, M.LILAC][i], 0.5, 0.1).push(Vector3(-4.35, y + 0.22, -1.85)).rbox(Vector3(0.4, 0.4, 0.1), 0.06, 2).pop()
		for q in 4:
			k.paint(M.DARK if q % 2 else M.WHITE, 0.4).push(Vector3(4.05, y + 0.06 + 0.17 * q, -2.52)).rbox(Vector3(0.14, 0.17, 0.04), 0.01, 1).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.CORAL, 0.4).push(Vector3(s * 4.75, 2.88, -1.2)).rbox(Vector3(0.24, 5.56, 2.8), 0.08).pop()
	ModelsMore.seal(k, ModelsMore.slope(5.91, -1.2, 9.0), 5.46, 4.72, -2.65, 0.18, M.CORAL, Color("cdeaff"))
	# fünf Rampen mit Löchern
	for i in 5:
		var x := -3.4 + i * 1.7
		k.paint([M.RED, M.SUN, M.LEAF, M.SKY, M.LILAC][i], 0.4).push(Vector3(x, 0.55, 0.7)).rbox(Vector3(1.5, 1.0, 2.6), 0.1, 2).pop()
		k.paint(Color("2f6f4a"), 0.15).push(Vector3(x, 1.12, 0.62), Vector3(11, 0, 0)).rbox(Vector3(1.28, 0.08, 2.4), 0.04, 1).pop()
		for h: Array in [[-0.36, -0.1], [0.0, -0.1], [0.36, -0.1], [-0.2, -0.48], [0.2, -0.48], [0.0, -0.84]]:
			k.paint(Color("20202e"), 0.0).push(Vector3(x + h[0], 1.19 - h[1] * 0.19 - 0.06, 0.62 + h[1]), Vector3(11, 0, 0)).cyl(0.12, 0.05, 0.01, 14).pop()
			k.paint(M.GOLD if h[1] < -0.8 else M.WHITE, 0.6).push(Vector3(x + h[0], 1.23 - h[1] * 0.19 - 0.06, 0.62 + h[1]), Vector3(11, 0, 0)).torus(0.13, 0.022, 16, 5).pop()
		k.paint(M.WHITE, 0.6).push(Vector3(x + 0.4, 1.0, 1.7)).ball(0.11, 10).pop()
	for i in 19:
		var x := -4.72 + i * 0.525
		k.paint(M.CORAL if i % 2 else M.WHITE, 0.35).push(Vector3(x, 5.91, -1.2), Vector3(9, 0, 0)).rbox(Vector3(0.53, 0.1, 3.4), 0.03, 1).pop()
		k.push(Vector3(x, 5.49, 0.5)).sph(Vector3(0.262, 0.25, 0.05), 12, 6).pop()
	for i in 14:
		k.paint([M.BULB, Color("ffb3d4"), Color("b5ecff")][i % 3], 0.6, 1.1).push(Vector3(-4.5 + i * 0.69, 5.84, 0.55)).ball(0.09, 8).pop()
	# Pokal auf dem Dach
	k.paint(M.GOLD, 0.8, 0.2).push(Vector3(0, 6.01, -0.9), Vector3.ZERO, Vector3.ONE * 1.5).lathe([Vector2(0.36, 0), Vector2(0.34, 0.1), Vector2(0.1, 0.2), Vector2(0.1, 0.4), Vector2(0.4, 0.62), Vector2(0.5, 1.15), Vector2(0.42, 1.15), Vector2(0, 0.7)], 22).pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.82, 7.36, -0.9), Vector3(90, 0, 0)).torus(0.26, 0.06, 16, 7).pop()
	k.paint(M.CORAL, 0.6, 0.2).push(Vector3(0, 7.31, -0.14)).prism(MeshKit.star(5, 0.3, 0.14), 0.08).pop()
	o["game_race"] = k


static func _legs(k: MeshKit, c: Color, xs: Array, h: float, r: float, w := 0.12) -> void:
	for i in xs.size():
		for s: float in [-1.0, 1.0]:
			k.paint(c, 0.25).push(Vector3(xs[i] + s * 0.03, h * 0.5, s * w), Vector3(0, 0, [16, -14][i % 2] * s)).sph(Vector3(r, h * 0.55, r), 10, 7).pop()


## Renntiere, laufen in Richtung +X, etwa 0,8 m lang.
static func _animals(o: Dictionary) -> void:
	for uni in 2:
		var k := MeshKit.new()
		var c: Color = [Color("b9794a"), Color("fbf7ff")][uni]
		_legs(k, c.darkened(0.12), [-0.2, 0.2], 0.24, 0.05)
		k.paint(c, 0.35).push(Vector3(0, 0.33, 0)).sph(Vector3(0.32, 0.17, 0.16), 18, 11).pop()
		k.push(Vector3(0.3, 0.5, 0), Vector3(0, 0, -34)).sph(Vector3(0.1, 0.22, 0.09), 12, 9).pop()
		k.push(Vector3(0.45, 0.66, 0), Vector3(0, 0, -18)).sph(Vector3(0.17, 0.1, 0.09), 14, 9).pop()
		k.paint(c.lightened(0.35), 0.3).push(Vector3(0.58, 0.62, 0)).sph(Vector3(0.07, 0.07, 0.08), 10, 7).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(c, 0.3).push(Vector3(0.38, 0.79, s * 0.05)).sph(Vector3(0.03, 0.07, 0.02), 8, 6).pop()
			M.eye(k, Vector3(0.47, 0.71, s * 0.075), 0.035, Vector3(0.3, 0, s))
		for i in 7:
			var col: Color = Color("5a3524") if uni == 0 else [Color("ff8ac5"), Color("ffd23f"), Color("7edc8a"), Color("6ac8ff"), Color("b388ff"), Color("ff8ac5"), Color("ffd23f")][i]
			k.paint(col, 0.3).push(Vector3(0.36 - i * 0.05, 0.78 - i * 0.062, 0)).sph(Vector3(0.06, 0.07, 0.045), 9, 6).pop()
			k.push(Vector3(-0.32 - i * 0.03, 0.4 - i * 0.035, 0)).sph(Vector3(0.05, 0.05, 0.04), 8, 6).pop()
		if uni:
			k.paint(M.GOLD, 0.9, 0.4).push(Vector3(0.5, 0.75, 0), Vector3(0, 0, -30)).cyl(0.035, 0.24, 0.005, 9, 0.004).pop()
		_saddle(k, Vector3(-0.02, 0.5, 0))
		o[["race_horse", "race_unicorn"][uni]] = k
	var k := MeshKit.new()
	var c := Color("dba763")
	_legs(k, c.darkened(0.1), [-0.2, 0.2], 0.3, 0.045)
	k.paint(c, 0.3).push(Vector3(0, 0.4, 0)).sph(Vector3(0.32, 0.16, 0.16), 18, 11).pop()
	for x: float in [-0.13, 0.13]:
		k.push(Vector3(x, 0.55, 0)).sph(Vector3(0.12, 0.15, 0.11), 13, 9).pop()
	k.tube([Vector3(0.27, 0.42, 0), Vector3(0.42, 0.42, 0), Vector3(0.47, 0.62, 0), Vector3(0.48, 0.74, 0)], [0.09, 0.08, 0.06, 0.06], 10)
	k.push(Vector3(0.56, 0.78, 0)).sph(Vector3(0.14, 0.075, 0.08), 13, 9).pop()
	k.paint(c.lightened(0.3), 0.3).push(Vector3(0.67, 0.75, 0)).sph(Vector3(0.06, 0.055, 0.07), 10, 7).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(c, 0.3).push(Vector3(0.47, 0.85, s * 0.05)).sph(Vector3(0.025, 0.045, 0.02), 7, 5).pop()
		M.eye(k, Vector3(0.57, 0.82, s * 0.065), 0.034, Vector3(0.3, 0, s))
	k.paint(c.darkened(0.35), 0.2).tube([Vector3(-0.31, 0.42, 0), Vector3(-0.4, 0.3, 0)], [0.02, 0.03], 6)
	_saddle(k, Vector3(0, 0.6, 0))
	o["race_camel"] = k
	k = MeshKit.new()             # Pinguin rutscht auf dem Bauch
	k.paint(Color("2f3a5c"), 0.45).push(Vector3(0, 0.22, 0)).sph(Vector3(0.36, 0.18, 0.2), 18, 12).pop()
	k.paint(M.WHITE, 0.4).push(Vector3(0.03, 0.16, 0)).sph(Vector3(0.33, 0.14, 0.17), 16, 10).pop()
	k.paint(Color("2f3a5c"), 0.45).push(Vector3(0.36, 0.38, 0)).ball(0.16, 16).pop()
	k.paint(M.WHITE, 0.4).push(Vector3(0.42, 0.36, 0)).sph(Vector3(0.12, 0.11, 0.12), 12, 8).pop()
	k.paint(M.ORANGE, 0.5).push(Vector3(0.55, 0.36, 0)).sph(Vector3(0.09, 0.03, 0.05), 10, 6).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(0.48, 0.43, s * 0.07), 0.034, Vector3(1, 0, s * 0.4))
		k.paint(Color("2f3a5c"), 0.4).push(Vector3(-0.02, 0.22, s * 0.21), Vector3(0, s * 24, 0)).sph(Vector3(0.18, 0.03, 0.06), 11, 6).pop()
		k.paint(M.ORANGE, 0.5).push(Vector3(-0.38, 0.16, s * 0.08)).sph(Vector3(0.09, 0.025, 0.06), 9, 5).pop()
	k.paint(M.RED, 0.3).push(Vector3(0.24, 0.34, 0), Vector3(0, 0, 65)).torus(0.14, 0.04, 16, 6).pop()
	o["race_penguin"] = k
	k = MeshKit.new()
	var g := Color("8bcf5a")
	for x: float in [-0.22, 0.22]:
		for s: float in [-1.0, 1.0]:
			k.paint(g, 0.3).push(Vector3(x, 0.09, s * 0.19)).sph(Vector3(0.09, 0.09, 0.07), 10, 7).pop()
	k.paint(Color("e8d08a"), 0.3).push(Vector3(0, 0.18, 0)).sph(Vector3(0.34, 0.08, 0.25), 18, 8).pop()
	k.paint(Color("c0703c"), 0.55).push(Vector3(0, 0.22, 0)).lathe([Vector2(0.33, 0), Vector2(0.3, 0.1), Vector2(0.2, 0.22), Vector2(0, 0.28)], 14).pop()
	for i in 6:
		k.paint(Color("e59a52"), 0.55).push(Vector3(cos(i * TAU / 6.0) * 0.2, 0.36, sin(i * TAU / 6.0) * 0.17)).sph(Vector3(0.075, 0.035, 0.065), 9, 5).pop()
	k.push(Vector3(0, 0.49, 0)).sph(Vector3(0.09, 0.03, 0.08), 9, 5).pop()
	k.paint(g, 0.35).push(Vector3(0.42, 0.32, 0)).sph(Vector3(0.14, 0.12, 0.12), 14, 9).pop()
	k.paint(M.RED, 0.4).push(Vector3(0.37, 0.4, 0), Vector3(0, 0, 20)).torus(0.105, 0.03, 16, 6).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(0.49, 0.38, s * 0.065), 0.036, Vector3(1, 0, s * 0.5))
	o["race_turtle"] = k


static func _saddle(k: MeshKit, p: Vector3) -> void:
	k.paint(M.RED, 0.4).push(p + Vector3(0, -0.05, 0)).sph(Vector3(0.13, 0.05, 0.17), 13, 7).pop()
	k.paint(M.WHITE, 0.4).push(p + Vector3(0, -0.16, 0.155), Vector3(90, 0, 0)).cyl(0.075, 0.02, 0.005, 14).pop()


static func _rings(o: Dictionary) -> void:
	var k := MeshKit.new()
	ModelsMore._booth(k, M.LEAF, M.ORANGE)
	k.paint(M.WOOD, 0.2).push(Vector3(0, 0.6, -0.55)).rbox(Vector3(4.6, 0.9, 1.7), 0.06).pop()
	for r in 3:
		for i in 6 - r:
			var p := Vector3((i - (5 - r) * 0.5) * 0.72, 1.05, -0.05 - r * 0.5)
			k.paint([M.SKY, M.LEAF, M.PINK, M.SUN][(i + r) % 4], 0.85).push(p).lathe([Vector2(0.13, 0), Vector2(0.13, 0.26), Vector2(0.05, 0.38), Vector2(0.05, 0.52), Vector2(0, 0.52)], 12).pop()
	k.paint(M.RED, 0.6).push(Vector3(-0.72, 1.3, -0.05), Vector3(6, 0, 4)).torus(0.2, 0.035, 18, 6).pop()
	k.push(Vector3(1.1, 1.06, -0.75)).torus(0.2, 0.035, 18, 6).pop()
	for e: Array in [[0.95, 0.12, M.RED, 0.0], [0.7, 0.1, M.SUN, 0.35], [0.5, 0.09, M.SKY, 0.6]]:
		k.paint(e[2], 0.7, 0.1).push(Vector3(0, 4.0 + float(e[3]) * 0.6, 0), Vector3(78, 0, 0)).torus(e[0], e[1], 30, 9).pop()
	o["game_rings"] = k


static func _whack(o: Dictionary) -> void:
	var k := MeshKit.new()
	ModelsMore._booth(k, M.LILAC, M.LEAF)
	k.paint(Color("6b4fc0"), 0.3).push(Vector3(0, 0.62, -0.45)).rbox(Vector3(4.4, 1.0, 2.0), 0.12, 2).pop()
	for r in 2:
		for i in 4:
			var p := Vector3(-1.5 + i * 1.0, 1.13, -0.05 - r * 0.85)
			k.paint(Color("2a2438"), 0.0).push(p).cyl(0.33, 0.04, 0.01, 18).pop()
			k.paint(M.SUN, 0.6).push(p + Vector3(0, 0.03, 0)).torus(0.34, 0.05, 20, 6).pop()
			if (i + r) % 2 == 0:
				k.paint(Color("9a6ae0"), 0.35).push(p + Vector3(0, 0.12, 0)).sph(Vector3(0.24, 0.28, 0.24), 14, 9).pop()
				for s: float in [-1.0, 1.0]:
					M.eye(k, p + Vector3(s * 0.09, 0.22, 0.19), 0.07)
	k.push(Vector3(0.2, 3.0, 0), Vector3(0, 0, 24))
	k.paint(M.WOOD, 0.3).cyl(0.11, 1.7, 0.03, 10)
	k.paint(M.CORAL, 0.6).push(Vector3(0, 1.75, 0), Vector3(0, 0, 90)).push(Vector3(0, -0.7, 0)).cyl(0.46, 1.4, 0.12, 20).pop().pop()
	k.paint(M.SUN, 0.6).push(Vector3(0, 1.75, 0), Vector3(0, 0, 90)).push(Vector3(0, -0.76, 0)).cyl(0.48, 0.2, 0.06, 20).pop().pop()
	k.pop()
	o["game_whack"] = k


static func _claw(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(M.STONE.lerp(M.CREAM, 0.6), 0.2).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.9, 0.1, 3.9), 0.05).pop()
	k.paint(M.PINK, 0.45).push(Vector3(0, 0.75, -0.3)).rbox(Vector3(4.6, 1.3, 2.6), 0.16, 3).pop()
	k.push(Vector3(0, 3.95, -0.3)).rbox(Vector3(4.8, 0.7, 2.8), 0.18, 3).pop()
	k.paint(Color("ffe3f0"), 0.3, 0.12).push(Vector3(0, 2.5, -1.5)).rbox(Vector3(4.4, 2.4, 0.12), 0.05).pop()
	for x: float in [-2.2, 2.2]:
		for z: float in [-1.5, 0.9]:
			k.paint(M.WHITE, 0.6).push(Vector3(x, 1.3, z)).cyl(0.1, 2.4, 0.03, 10).pop()
	for i in 26:
		var a := i * 2.4
		var p := Vector3(cos(a) * (0.35 + i * 0.062), 1.55 + 0.3 * maxf(0.0, 1.0 - i * 0.05) + (i % 3) * 0.05, -0.35 + sin(a) * (0.2 + i * 0.026))
		k.paint(Color([PalList.CAPS[0][1], PalList.CAPS[1][1], PalList.CAPS[0][1], PalList.CAPS[2][1]][i % 4]), 0.8).push(p).ball(0.24, 11).pop()
		k.paint(M.WHITE, 0.6).push(p, Vector3(i * 40, 0, i * 70)).torus(0.24, 0.03, 14, 5).pop()
	k.paint(Color("8d97b8"), 0.8).rod(Vector3(0.6, 3.6, -0.3), Vector3(0.6, 2.95, -0.3), 0.04, 7)
	k.push(Vector3(0.6, 2.9, -0.3)).sph(Vector3(0.2, 0.12, 0.2), 14, 8).pop()
	for i in 3:
		var a := i * TAU / 3.0
		var d := Vector3(cos(a), 0, sin(a))
		k.tube([Vector3(0.6, 2.85, -0.3) + d * 0.12, Vector3(0.6, 2.68, -0.3) + d * 0.32, Vector3(0.6, 2.44, -0.3) + d * 0.2], [0.04, 0.045, 0.02], 7)
	k.paint(M.WHITE, 0.4).push(Vector3(0, 1.2, 1.15), Vector3(28, 0, 0)).rbox(Vector3(2.2, 0.16, 0.8), 0.06).pop()
	k.paint(M.RED, 0.6, 0.2).push(Vector3(0.5, 1.33, 1.15)).ball(0.13, 12).pop()
	k.paint(M.DARK, 0.4).rod(Vector3(-0.5, 1.2, 1.15), Vector3(-0.42, 1.6, 1.2), 0.035, 7)
	k.paint(M.SUN, 0.7).push(Vector3(-0.42, 1.64, 1.2)).ball(0.11, 12).pop()
	k.paint(M.SUN, 0.7, 0.4).push(Vector3(0, 5.05, -0.3)).prism(MeshKit.star(5, 0.95, 0.45), 0.4).pop()
	M.eye(k, Vector3(-0.2, 5.1, -0.05), 0.15)
	M.eye(k, Vector3(0.2, 5.1, -0.05), 0.15)
	M.smile(k, Vector3(0, 4.82, -0.03), 0.16, 0.03)
	for i in 11:
		k.paint([M.BULB, Color("ffb3d4"), Color("b5ecff")][i % 3], 0.6, 1.1).push(Vector3(-2.2 + i * 0.44, 3.62, 1.12)).ball(0.08, 8).pop()
	o["game_claw"] = k


## Große Preise zum Mitnehmen, in der Hand (held_) und als Bild (toss_).
static func _toys(o: Dictionary) -> void:
	for toss in 2:
		var k := MeshKit.new()
		if not toss:
			ModelsMore._hand(k)
		k.push(Vector3(-0.06, -0.05, 0.12), Vector3.ZERO, Vector3.ONE * 0.62)
		var part := k.part
		ModelsMore._bear(k, Color("c98a55"))
		k.part = part
		k.pop()
		o[["held_bigbear", "toss_bigbear"][toss]] = k
		k = MeshKit.new()
		if not toss:
			ModelsMore._hand(k)
		k.push(Vector3(0, -0.1, 0.05), Vector3(-34, 0, 0))
		k.paint(M.WOOD, 0.3).rod(Vector3(0, -0.45, 0), Vector3(0, 0.45, 0), 0.025, 7)
		k.paint(M.WHITE, 0.4).push(Vector3(0, 0.52, 0.02), Vector3(18, 0, 0)).sph(Vector3(0.08, 0.15, 0.1), 13, 9).pop()
		k.push(Vector3(0, 0.6, 0.13), Vector3(24, 0, 0)).sph(Vector3(0.07, 0.075, 0.15), 13, 9).pop()
		for i in 5:
			k.paint([M.PINK, M.SUN, M.LEAF, M.SKY, M.LILAC][i], 0.4).push(Vector3(0, 0.68 - i * 0.07, -0.05 - i * 0.012)).sph(Vector3(0.04, 0.06, 0.06), 9, 6).pop()
		for s: float in [-1.0, 1.0]:
			M.eye(k, Vector3(s * 0.06, 0.64, 0.12), 0.026, Vector3(s, 0, 0.5))
			k.paint(M.WHITE, 0.4).push(Vector3(s * 0.04, 0.72, 0.02)).sph(Vector3(0.018, 0.05, 0.018), 7, 5).pop()
		k.pop()
		o[["held_horse", "toss_horse"][toss]] = k
		k = MeshKit.new()
		if not toss:
			ModelsMore._hand(k)
		k.push(Vector3(0, 0, 0.02), Vector3(28, 0, -8))
		k.paint(M.SKY, 0.5, 0.2).push(Vector3(0, 0.42, 0)).rbox(Vector3(0.11, 0.62, 0.05), 0.03, 3).pop()
		k.paint(M.SUN, 0.6).push(Vector3(0, 0.1, 0)).rbox(Vector3(0.26, 0.06, 0.08), 0.03, 2).pop()
		k.paint(M.CORAL, 0.4).push(Vector3(0, 0.0, 0)).cyl(0.03, 0.1, 0.01, 9).pop()
		k.paint(M.SUN, 0.8, 0.3).push(Vector3(0, 0.1, 0.05)).prism(MeshKit.star(5, 0.05, 0.024), 0.02).pop()
		k.pop()
		o[["held_sword", "toss_sword"][toss]] = k
