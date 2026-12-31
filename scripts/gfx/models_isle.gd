class_name ModelsIsle
extends RefCounted
## Alles für die vier fernen Inseln: Landschaft, Kulissen und je zwei eigene Bahnen.

const M := preload("res://scripts/gfx/models.gd")
const R := preload("res://scripts/gfx/models_rides.gd")
const SAND := Color("f2cf8c")
const CLAY := Color("d98a55")
const CAMEL := Color("dca766")
const ICE := Color("dff4ff")
const ICE2 := Color("9fd8f5")
const JADE := Color("55c06a")
const FERN := Color("48a85c")
const PUFF := Color("fffafd")


static func add(o: Dictionary) -> void:
	_land(o)
	_back(o)
	_caravan(o)
	_carpet(o)
	_bob(o)
	_floe(o)
	_zip(o)
	_lily(o)
	_comet(o)
	_dream(o)


static func _palm(k: MeshKit, h: float, leaves := 7) -> void:
	k.paint(Color("b98556"), 0.15).tube([Vector3(0, 0, 0), Vector3(0.12, h * 0.4, 0), Vector3(0.42, h * 0.8, 0), Vector3(0.6, h, 0)], [0.2, 0.15, 0.12, 0.1], 7, false)
	for i in leaves:
		var a := TAU * i / leaves
		var d := Vector3(cos(a), 0, sin(a))
		var t := Vector3(0.6, h, 0)
		k.paint(JADE if i % 2 == 0 else M.LEAF, 0.2).tube([t, t + d * 0.6 + Vector3.UP * 0.28, t + d * 1.15 + Vector3.UP * 0.05, t + d * 1.5 - Vector3.UP * 0.5], [0.05, 0.2, 0.16, 0.02], 5)
	for i in 3:
		k.paint(M.WOOD2, 0.4).push(Vector3(0.6 + cos(i * 2.1) * 0.15, h - 0.1, sin(i * 2.1) * 0.15)).ball(0.12, 7).pop()


static func _land(o: Dictionary) -> void:
	# --- Wüste
	var k := MeshKit.new()
	k.paint(Color("5fb36a"), 0.25).lathe([Vector2(0.24, 0), Vector2(0.3, 0.3), Vector2(0.3, 1.6), Vector2(0.2, 1.9), Vector2(0, 1.98)], 9)
	k.tube([Vector3(0.2, 0.7, 0), Vector3(0.62, 0.75, 0), Vector3(0.66, 1.4, 0)], [0.14, 0.16, 0.14], 7)
	k.tube([Vector3(-0.2, 0.95, 0), Vector3(-0.55, 1.0, 0), Vector3(-0.58, 1.5, 0)], [0.12, 0.14, 0.12], 7)
	k.paint(M.PINK, 0.4).push(Vector3(0, 2.0, 0)).sph(Vector3(0.16, 0.1, 0.16), 8, 5).pop()
	k.push(Vector3(0.66, 1.52, 0)).ball(0.1, 7).pop()
	o["isle_cactus"] = k
	k = MeshKit.new()
	_palm(k, 2.7)
	o["isle_palm"] = k
	k = MeshKit.new()
	k.push(Vector3.ZERO, Vector3(0, 20, 0)).lathe([Vector2(1.3, 0), Vector2(1.15, 0.5), Vector2(1.2, 0.55), Vector2(0.95, 1.2), Vector2(1.02, 1.25), Vector2(0.85, 1.9), Vector2(0, 2.0)], 9, [CLAY, CLAY.lightened(0.15), CLAY.darkened(0.08)]).pop()
	o["isle_mesa"] = k
	# --- Schnee
	k = MeshKit.new()
	for e: Array in [[0.0, 0.0, 1.9, 0.36, 0.0], [0.45, 0.2, 1.2, 0.25, -18.0], [-0.4, 0.15, 1.35, 0.27, 16.0], [0.05, -0.4, 0.9, 0.22, 8.0]]:
		k.push(Vector3(e[0], -0.1, e[1]), Vector3(e[4] * 0.4, 30, e[4])).paint(ICE2.lerp(ICE, e[2] * 0.3), 0.95, 0.15).lathe([Vector2(e[3], 0), Vector2(e[3] * 1.1, e[2] * 0.7), Vector2(0, e[2])], 6).pop()
	o["isle_crystal"] = k
	# --- Dschungel
	k = MeshKit.new()
	k.paint(M.WOOD2, 0.15).tube([Vector3(0, 0, 0), Vector3(-0.1, 1.2, 0), Vector3(0.05, 2.6, 0)], [0.36, 0.22, 0.16], 7, false)
	for i in 4:
		var a := i * TAU / 4.0
		k.rod(Vector3(cos(a) * 0.62, 0, sin(a) * 0.62), Vector3(cos(a) * 0.1, 0.7, sin(a) * 0.1), 0.09, 5)
	MeshKit.recolor = false
	ModelsFilm._crown(k, [[Vector3(0, 2.95, 0), 1.15], [Vector3(0.95, 2.5, 0.35), 0.75], [Vector3(-0.9, 2.6, -0.25), 0.8], [Vector3(0.1, 3.45, -0.1), 0.75]], 170, 0.46, Color("3f7350"), Color("a3bf62"), 7, 0.55)
	MeshKit.recolor = true
	for i in 4:
		var a := i * 1.7 + 0.4
		k.paint(M.LEAF, 0.2).tube([Vector3(cos(a) * 0.9, 2.5, sin(a) * 0.9), Vector3(cos(a) * 0.98, 1.7, sin(a) * 0.98), Vector3(cos(a) * 0.92, 1.1, sin(a) * 0.92)], 0.035, 4)
	o["isle_jtree"] = k
	# --- Wolken
	k = MeshKit.new()
	k.paint(M.WHITE, 0.3).tube([Vector3.ZERO, Vector3(0.06, 0.9, 0), Vector3(0, 1.5, 0)], [0.16, 0.1, 0.09], 7, false)
	k.paint(M.PINK, 0.3)
	for i in 5:
		k.push(Vector3(0, 0.25 + i * 0.28, 0), Vector3(16, 0, 0)).torus(0.13 - i * 0.008, 0.035, 9, 5).pop()
	for e: Array in [[0.0, 2.0, 0.0, 0.85], [0.5, 1.75, 0.2, 0.5], [-0.48, 1.8, -0.1, 0.52], [0.05, 2.55, 0.0, 0.5]]:
		k.paint([Color("ffc4e1"), Color("d9c8ff"), Color("bfe6ff"), Color("fff0b8")][int(e[1] * 10) % 4], 0.15).push(Vector3(e[0], e[1], e[2])).ball(e[3], 10).pop()
	o["isle_candy"] = k
	k = MeshKit.new()
	k.paint(PUFF, 0.05)
	for e: Array in [[0.0, 0.0, 0.0, 1.0], [0.9, -0.1, 0.25, 0.75], [-0.85, -0.05, -0.2, 0.8], [0.2, 0.05, 0.7, 0.7], [-0.2, -0.1, -0.75, 0.72]]:
		k.push(Vector3(e[0], e[1], e[2])).sph(Vector3(e[3], e[3] * 0.72, e[3]), 10, 7).pop()
	o["isle_puff"] = k
	# --- was der Wind auf die Wege weht
	k = MeshKit.new()
	k.paint(SAND.darkened(0.06), 0.05).sph(Vector3(0.52, 0.17, 0.42), 12, 6)
	k.push(Vector3(0.3, 0, 0.22)).sph(Vector3(0.3, 0.1, 0.26), 9, 5).pop()
	o["litter_sand"] = k
	k = MeshKit.new()
	k.paint(Color("f4faff"), 0.1).sph(Vector3(0.5, 0.24, 0.44), 12, 6)
	k.push(Vector3(-0.32, 0, 0.2)).sph(Vector3(0.3, 0.15, 0.28), 9, 5).pop()
	o["litter_snow"] = k
	k = MeshKit.new()
	for i in 6:
		var a := i * 1.05
		k.paint(JADE if i % 2 == 0 else FERN, 0.2).push(Vector3(cos(a) * 0.2, 0.05, sin(a) * 0.2), Vector3(0, -rad_to_deg(a), 14)).sph(Vector3(0.3, 0.03, 0.12), 8, 4).pop()
	k.paint(M.PINK, 0.4).push(Vector3(0, 0.1, 0)).ball(0.09, 7).pop()
	o["litter_vine"] = k
	k = MeshKit.new()
	k.paint(Color("ffe3f1"), 0.05)
	for i in 4:
		k.push(Vector3(cos(i * 1.6) * 0.2, 0.08, sin(i * 1.6) * 0.18)).ball(0.2 - i * 0.02, 8).pop()
	o["litter_puff"] = k


## Große Kulissen hinter dem Zaun.
static func _back(o: Dictionary) -> void:
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 15.0, 13.0], [17.0, 6.0, 9.0, 8.0]]:
		k.push(Vector3(e[0], -1, e[1]), Vector3(0, 45, 0))
		for i in 9:
			var f := 1.0 - i / 9.0
			k.paint(SAND.lerp(CLAY, 0.12 + (i % 2) * 0.12), 0.1).push(Vector3(0, e[3] * (i + 0.5) / 9.0, 0)).rbox(Vector3(e[2] * f, e[3] / 9.0 + 0.05, e[2] * f), 0.1, 1).pop()
		k.paint(M.GOLD, 0.9, 0.5).push(Vector3(0, e[3], 0)).lathe([Vector2(e[2] * 0.1, 0), Vector2(0, e[2] * 0.12)], 4).pop()
		k.pop()
	o["isle_back_desert"] = k
	k = MeshKit.new()
	for e: Array in [[0.0, 0.0, 13.0, 19.0], [13.0, 4.0, 9.0, 12.0], [-12.0, 3.0, 10.0, 13.0]]:
		k.push(Vector3(e[0], -1, e[1]))
		k.paint(Color("93a9d2"), 0.1).lathe([Vector2(e[2], 0), Vector2(e[2] * 0.72, e[3] * 0.3), Vector2(e[2] * 0.42, e[3] * 0.62), Vector2(0, e[3])], 9)
		k.paint(M.WHITE, 0.1).push(Vector3(0, e[3] * 0.5, 0)).lathe([Vector2(e[2] * 0.6, 0), Vector2(e[2] * 0.48, e[3] * 0.13), Vector2(e[2] * 0.2, e[3] * 0.38), Vector2(0, e[3] * 0.53)], 9).pop()
		k.pop()
	o["isle_back_snow"] = k
	k = MeshKit.new()
	for i in 5:
		var f := 1.0 - i * 0.18
		k.paint(Color("a9a68e").lerp(JADE, (i % 2) * 0.22), 0.1).push(Vector3(0, i * 2.2, 0)).rbox(Vector3(15.0 * f, 2.3, 13.0 * f), 0.25, 1).pop()
	k.paint(Color("8d8a74"), 0.1).push(Vector3(0, 3.6, 5.6), Vector3(-38, 0, 0)).rbox(Vector3(3.2, 0.5, 11.5), 0.1, 1).pop()
	k.paint(Color("c4c0a4"), 0.1).push(Vector3(0, 11.6, 0)).rbox(Vector3(5.0, 3.0, 4.4), 0.2, 1).pop()
	k.paint(M.DARK, 0.2).push(Vector3(0, 11.3, 2.2)).rbox(Vector3(1.5, 2.2, 0.2), 0.1, 1).pop()
	k.paint(M.GOLD, 0.8, 0.4).push(Vector3(0, 13.6, 0)).ball(0.9, 14).pop()
	for i in 12:
		var a := i * 0.52
		k.paint(FERN.lerp(M.LEAF, (i % 3) * 0.3), 0.15).push(Vector3(cos(a) * 9.0, 0.6 + (i % 3) * 0.5, sin(a) * 8.0)).sph(Vector3(2.4, 1.9, 2.2), 10, 7).pop()
	o["isle_back_jungle"] = k
	k = MeshKit.new()
	var rb := [M.RED, M.ORANGE, M.SUN, M.LEAF, M.SKY, M.LILAC]
	for i in 6:
		var arc := []
		for j in 25:
			var a := PI * j / 24.0
			arc.push_back(Vector3(-cos(a) * (23.0 - i * 1.1), sin(a) * (21.0 - i * 1.1) - 1.0, 0))
		k.paint(rb[i], 0.4, 0.15).tube(arc, 0.62, 8)
	for s: float in [-1.0, 1.0]:
		for e: Array in [[0.0, 0.0, 0.0, 5.0], [4.0, -0.5, 1.0, 3.6], [-4.0, -0.4, 0.5, 3.8], [0.5, 1.6, 2.0, 3.4]]:
			k.paint(PUFF, 0.05).push(Vector3(s * 20.0 + e[0], e[1], e[2])).sph(Vector3(e[3], e[3] * 0.7, e[3]), 14, 9).pop()
	o["isle_back_cloud"] = k


static func _floor(k: MeshKit, w: float, d: float, c: Color) -> void:
	k.paint(c, 0.12).push(Vector3(0, 0.04, -1.0)).rbox(Vector3(w * 2.0 - 0.12, 0.1, d * 2.0 - 2.1), 0.05, 1).pop()


# --- Kamelkarawane -----------------------------------------------------------------------------

static func _caravan(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 7, 5, CLAY, M.TEAL)
	_floor(k, 7, 5, SAND)
	var back := RidePath.lay(o, "caravan", k, func(k: MeshKit, r: RidePath) -> void:
		r.ribbon(k.paint(Color("e3b36c"), 0.1), [Vector2(-0.75, -0.06), Vector2(-0.55, 0.03), Vector2(0.55, 0.03), Vector2(0.75, -0.06)], 2))
	for e: Array in [[-1.9, -1.9, 1.5, 0.85], [0.4, -2.2, 1.9, 1.05], [-3.6, -0.6, 1.0, 0.5]]:
		k.paint(SAND.darkened(0.04), 0.08).push(Vector3(e[0], 0, e[1])).sph(Vector3(e[2], e[3], e[2] * 0.7), 16, 9).pop()
	k.paint(M.SKY, 0.95).push(Vector3(2.6, 0.08, -0.4)).sph(Vector3(1.35, 0.06, 0.85), 22, 5).pop()
	k.paint(JADE, 0.3).push(Vector3(2.6, 0.06, -0.4)).sph(Vector3(1.6, 0.05, 1.05), 22, 5).pop()
	for e: Array in [[3.7, -1.2, 0.95], [1.5, 0.35, 0.75], [-3.9, -1.7, 0.85]]:
		k.push(Vector3(e[0], 0.05, e[1]), Vector3(0, e[0] * 60, 0), Vector3.ONE * e[2])
		_palm(k, 2.6, 6)
		k.pop()
	# Zelt
	k.push(Vector3(-1.0, 0.05, 0.3), Vector3(0, 25, 0))
	k.lathe([Vector2(1.0, 0), Vector2(0.92, 0.75), Vector2(1.1, 0.8), Vector2(0.45, 1.45), Vector2(0, 1.95)], 12, [M.CREAM, M.CREAM, M.CORAL, M.SUN])
	k.paint(M.GOLD, 0.8).push(Vector3(0, 2.0, 0)).ball(0.12, 9).pop()
	k.paint(M.DARK, 0.2).push(Vector3(0, 0.4, 0.88)).sph(Vector3(0.3, 0.52, 0.12), 10, 8).pop()
	k.pop()
	o["caravan_base"] = k
	for ci in 3:
		k = MeshKit.new()
		var cloth: Color = [M.CORAL, M.TEAL, M.LILAC][ci]
		k.paint(CAMEL, 0.2).push(Vector3(0, 0.98, -0.05)).sph(Vector3(0.36, 0.36, 0.78), 16, 11).pop()
		for z: float in [0.42, -0.62]:
			k.push(Vector3(0, 1.3, z)).sph(Vector3(0.22, 0.3, 0.2), 12, 8).pop()
		k.tube([Vector3(0, 0.95, 0.6), Vector3(0, 0.95, 0.95), Vector3(0, 1.25, 1.12), Vector3(0, 1.62, 1.12)], [0.2, 0.16, 0.13, 0.12], 9)
		k.push(Vector3(0, 1.7, 1.24), Vector3(14, 0, 0)).sph(Vector3(0.16, 0.16, 0.27), 12, 9).pop()
		k.paint(M.CREAM, 0.3).push(Vector3(0, 1.62, 1.42)).sph(Vector3(0.13, 0.11, 0.14), 10, 7).pop()
		for s: float in [-1.0, 1.0]:
			M.eye(k, Vector3(s * 0.1, 1.82, 1.32), 0.065)
			k.paint(CAMEL.darkened(0.1), 0.2).push(Vector3(s * 0.15, 1.85, 1.1), Vector3(0, 0, -s * 30)).sph(Vector3(0.05, 0.1, 0.04), 7, 5).pop()
			for z: float in [0.45, -0.55]:
				k.paint(CAMEL.darkened(0.06), 0.2).rod(Vector3(s * 0.2, 0.85, z), Vector3(s * 0.2, 0.08, z), 0.085, 7)
				k.paint(M.WOOD2, 0.3).push(Vector3(s * 0.2, 0.06, z + 0.03)).sph(Vector3(0.12, 0.07, 0.14), 8, 5).pop()
		k.paint(cloth, 0.35).push(Vector3(0, 1.0, -0.08)).sph(Vector3(0.4, 0.4, 0.42), 14, 9).pop()
		k.paint(M.GOLD, 0.7).push(Vector3(0, 1.4, -0.08)).rbox(Vector3(0.46, 0.1, 0.5), 0.05, 2).pop()
		for i in 5:
			for s: float in [-1.0, 1.0]:
				k.push(Vector3(s * 0.4, 0.78, -0.4 + i * 0.16)).ball(0.04, 6).pop()
		o["caravan_camel%d" % ci] = k


# --- Fliegender Teppich ------------------------------------------------------------------------

static func _carpet(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 4, M.LILAC, M.SUN)
	_floor(k, 5, 4, SAND)
	# Palast mit Zwiebeltürmen
	for e: Array in [[0.0, 3.4, 0.85], [-2.4, 2.5, 0.6], [2.4, 2.5, 0.6]]:
		k.push(Vector3(e[0], 0.05, -3.2))
		k.paint(M.CREAM, 0.2).cyl(e[2], e[1], 0.05, 16)
		k.paint(M.TEAL, 0.6).push(Vector3(0, e[1], 0)).lathe([Vector2(e[2] * 0.8, 0), Vector2(e[2] * 1.2, e[2] * 0.6), Vector2(e[2] * 0.95, e[2] * 1.3), Vector2(e[2] * 0.25, e[2] * 1.95), Vector2(0, e[2] * 2.4)], 18).pop()
		k.paint(M.GOLD, 0.8).push(Vector3(0, e[1] + e[2] * 2.45, 0)).ball(0.12, 9).pop()
		k.paint(M.BULB, 0.4, 0.9).push(Vector3(0, e[1] * 0.62, e[2] * 0.96)).sph(Vector3(0.2, 0.34, 0.06), 10, 8).pop()
		k.pop()
	k.paint(M.CREAM.darkened(0.06), 0.2).push(Vector3(0, 0.9, -3.3)).rbox(Vector3(5.4, 1.7, 0.9), 0.1, 1).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.GOLD, 0.7).push(Vector3(s * 3.35, 0.05, -1.0)).cyl(0.34, 2.5, 0.06, 14, 0.2).pop()
		k.paint(M.TEAL, 0.5).push(Vector3(s * 3.35, 2.6, -1.0), Vector3(0, 0, 90)).cyl(0.3, 0.3, 0.06, 14).pop()
	o["carpet_base"] = k
	k = MeshKit.new()
	k.paint(M.GOLD, 0.7).push(Vector3(0, 0, 0)).ball(0.24, 12).pop()
	k.rod(Vector3.ZERO, Vector3(0, -1.25, 0), 0.11, 9)
	k.push(Vector3(0, -1.25, 0)).ball(0.2, 11).pop()
	o["carpet_arm"] = k
	k = MeshKit.new()
	k.paint(Color("c8384f"), 0.3)
	for i in 13:
		var z := -1.05 + i * 0.175
		k.paint([Color("c8384f"), M.SUN, M.TEAL, Color("c8384f")][i % 4], 0.3).push(Vector3(0, sin(i * 0.8) * 0.05, z), Vector3(cos(i * 0.8) * -12, 0, 0)).rbox(Vector3(5.7, 0.09, 0.2), 0.03, 1).pop()
	for s: float in [-1.0, 1.0]:
		for i in 9:
			k.paint(M.GOLD, 0.6).push(Vector3(s * 2.92, 0, -0.95 + i * 0.24), Vector3(0, 0, s * 30)).rbox(Vector3(0.22, 0.05, 0.05), 0.02, 1).pop()
	for row in 2:
		R._bench(k, Vector3(0, 0.32, -0.62 + row * 0.95), 4.5, [M.LILAC, M.PINK][row])
		k.paint(M.GOLD, 0.7).rod(Vector3(-2.2, 0.62, -0.2 + row * 0.95), Vector3(2.2, 0.62, -0.2 + row * 0.95), 0.035)
	o["carpet_rug"] = k


# --- Eisbob ------------------------------------------------------------------------------------

static func _bob(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 7, 6, M.SKY, M.CORAL)
	_floor(k, 7, 6, Color("eaf6ff"))
	var back := RidePath.lay(o, "bob", k, func(k: MeshKit, r: RidePath) -> void:
		r.ribbon(k.paint(ICE2, 0.9), [Vector2(-0.62, 0.34), Vector2(-0.52, 0.06), Vector2(-0.24, -0.06), Vector2(0.24, -0.06), Vector2(0.52, 0.06), Vector2(0.62, 0.34)], 1)
		r.ribbon(k.paint(M.WHITE, 0.2), [Vector2(0.62, 0.34), Vector2(0.74, 0.36), Vector2(0.7, -0.1), Vector2(-0.7, -0.1), Vector2(-0.74, 0.36), Vector2(-0.62, 0.34)], 1), func(k: MeshKit, r: RidePath) -> void:
		r.posts(k, M.CORAL, M.WHITE, 2.6, 1.2, 0.14))
	# Schneeberg mit Höhle in der Mitte
	k.paint(Color("9fb4d8"), 0.15).push(Vector3(0.2, 0, -2.2)).lathe([Vector2(3.1, 0), Vector2(2.5, 1.0), Vector2(1.7, 2.3), Vector2(0, 4.9)], 12).pop()
	k.paint(M.WHITE, 0.15).push(Vector3(0.2, 2.0, -2.2)).lathe([Vector2(2.1, 0), Vector2(1.5, 0.75), Vector2(0.8, 2.0), Vector2(0, 3.0)], 12).pop()
	for e: Array in [[-4.6, 1.2, 0.7], [4.7, 0.9, 0.8], [-1.2, 1.0, 0.6], [2.8, 0.7, 0.55]]:
		R._tree(k, Vector3(e[0], 0.08, e[1]), e[2])
	# Schneemann winkt am Start
	k.push(Vector3(5.6, 0.08, 4.1))
	k.paint(M.WHITE, 0.15).push(Vector3(0, 0.35, 0)).ball(0.42, 14).pop().push(Vector3(0, 0.92, 0)).ball(0.3, 12).pop()
	k.paint(M.ORANGE, 0.4).push(Vector3(0, 0.95, 0.28), Vector3(90, 0, 0)).lathe([Vector2(0.06, 0), Vector2(0, 0.28)], 7).pop()
	k.paint(M.CORAL, 0.3).push(Vector3(0, 0.7, 0)).torus(0.24, 0.07, 14, 6).pop()
	k.pop()
	o["bob_base"] = k
	for ci in 3:
		k = MeshKit.new()
		var c: Color = [M.CORAL, M.SUN, M.LILAC][ci]
		k.paint(c, 0.75).push(Vector3(0, 0.3, 0.05)).sph(Vector3(0.42, 0.3, 1.05), 18, 11).pop()
		k.paint(M.WHITE, 0.6).push(Vector3(0, 0.34, 0.9)).sph(Vector3(0.26, 0.2, 0.3), 12, 8).pop()
		k.paint(M.DARK, 0.3).push(Vector3(0, 0.42, -0.12)).sph(Vector3(0.3, 0.24, 0.74), 14, 8).pop()
		for s: float in [-1.0, 1.0]:
			M.eye(k, Vector3(s * 0.15, 0.5, 0.96), 0.08)
			k.paint(M.STONE, 0.8).tube([Vector3(s * 0.34, 0.04, -0.8), Vector3(s * 0.34, 0.03, 0.7), Vector3(s * 0.32, 0.2, 1.02)], 0.045, 6)
		R._bench(k, Vector3(0, 0.36, 0.14), 0.5, c.darkened(0.1))
		R._bench(k, Vector3(0, 0.36, -0.5), 0.5, c.darkened(0.1))
		o["bob_car%d" % ci] = k


# --- Tanzende Eisschollen ----------------------------------------------------------------------

static func _floe(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, M.BLUE, M.CORAL)
	k.push(Vector3(0, 0, -1.0))
	k.paint(M.WHITE, 0.2).torus(3.95, 0.2, 44, 8)
	k.paint(Color("48b4e8"), 0.95).push(Vector3(0, 0.12, 0)).cyl(3.85, 0.06, 0.02, 44).pop()
	for i in 9:
		var a := i * 0.7 + 0.2
		k.paint(ICE, 0.7).push(Vector3(cos(a) * 3.6, 0.2, sin(a) * 3.6), Vector3(0, i * 40, 0)).rbox(Vector3(0.5, 0.18, 0.4), 0.07, 1).pop()
	k.pop()
	o["floe_base"] = k
	# Eisbär auf dem Eisberg jongliert
	k = MeshKit.new()
	k.push(Vector3.ZERO).lathe([Vector2(1.2, 0), Vector2(1.25, 0.35), Vector2(0.85, 0.8), Vector2(0.75, 1.0), Vector2(0, 1.02)], 9, [ICE2, ICE, M.WHITE, M.WHITE]).pop()
	k.paint(Color("fffdf8"), 0.15).push(Vector3(0, 1.72, 0)).sph(Vector3(0.62, 0.76, 0.56), 18, 12).pop()
	k.push(Vector3(0, 2.68, 0.06)).ball(0.5, 16).pop()
	k.push(Vector3(0, 2.56, 0.45)).sph(Vector3(0.24, 0.19, 0.2), 12, 8).pop()
	k.paint(M.DARK, 0.7).push(Vector3(0, 2.66, 0.64)).sph(Vector3(0.09, 0.07, 0.05), 9, 6).pop()
	M.smile(k, Vector3(0, 2.47, 0.63), 0.1, 0.02, 0.03)
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.19, 2.8, 0.44), 0.08)
		k.paint(Color("fffdf8"), 0.15).push(Vector3(s * 0.36, 3.08, 0)).ball(0.15, 9).pop()
		k.tube([Vector3(s * 0.5, 2.05, 0.1), Vector3(s * 0.95, 2.2, 0.2), Vector3(s * 1.0, 2.75, 0.2)], [0.2, 0.17, 0.17], 9)
		k.push(Vector3(s * 0.34, 1.12, 0.38)).sph(Vector3(0.22, 0.18, 0.34), 10, 7).pop()
	k.paint(M.CORAL, 0.25).push(Vector3(0, 2.26, 0.02)).torus(0.4, 0.12, 18, 8).pop()
	k.push(Vector3(0.2, 1.95, 0.5), Vector3(10, 0, -8)).rbox(Vector3(0.24, 0.6, 0.1), 0.05, 1).pop()
	for i in 4:
		var a := PI * (0.12 + i * 0.25)
		k.paint([M.CORAL, M.SUN, M.MINT, M.LILAC][i], 0.7).push(Vector3(cos(a) * 1.05, 2.95 + sin(a) * 1.0, 0.2)).ball(0.17, 10).pop()
	o["floe_mid"] = k
	for ci in 3:
		k = MeshKit.new()
		k.lathe([Vector2(0.78, -0.12), Vector2(0.92, 0.0), Vector2(0.86, 0.1), Vector2(0, 0.12)], 8, [ICE2, M.WHITE, M.WHITE])
		var c: Color = [M.CORAL, M.SUN, M.LILAC][ci]
		R._bench(k, Vector3(0, 0.38, -0.22), 1.0, c)
		k.paint(c, 0.4).push(Vector3(0, 0.22, -0.22)).rbox(Vector3(0.9, 0.26, 0.36), 0.05, 1).pop()
		k.paint(M.GOLD, 0.7).rod(Vector3(-0.5, 0.68, 0.22), Vector3(0.5, 0.68, 0.22), 0.035)
		for s: float in [-1.0, 1.0]:
			k.rod(Vector3(s * 0.5, 0.1, 0.22), Vector3(s * 0.5, 0.68, 0.22), 0.03)
		k.paint(M.DARK, 0.5).push(Vector3(0, 0.3, 0.62)).sph(Vector3(0.13, 0.2, 0.12), 9, 7).pop()
		k.paint(M.WHITE, 0.4).push(Vector3(0, 0.27, 0.68)).sph(Vector3(0.09, 0.15, 0.08), 8, 6).pop()
		k.paint(M.ORANGE, 0.4).push(Vector3(0, 0.42, 0.75)).sph(Vector3(0.05, 0.025, 0.07), 6, 4).pop()
		o["floe_car%d" % ci] = k


# --- Lianenbahn --------------------------------------------------------------------------------

static func _zip(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 7, 6, JADE, M.ORANGE)
	_floor(k, 7, 6, Color("8fce6b"))
	var r := RidePath.of("zip")
	var pts := []
	for j in 121:
		pts.push_back(r.pos(r.length * j / 120.0))
	k.paint(Color("a9743f"), 0.2).tube(pts, 0.065, 7, false)
	for j in 30:
		var p := r.pos(r.length * j / 30.0)
		k.paint(M.LEAF if j % 2 == 0 else JADE, 0.2).push(p + Vector3(0, 0.1, 0), Vector3(20, j * 47, 25)).sph(Vector3(0.24, 0.04, 0.1), 7, 4).pop()
	# Baumriesen tragen das Seil
	for j in 7:
		var p := r.pos(r.length * (j + 0.55) / 7.0)
		var out := Vector3(p.x, 0, p.z + 1.0).normalized() * 0.62
		var b := Vector3(p.x, 0, p.z) - out * 1.35 if j in [0, 6] else Vector3(p.x, 0, p.z) - out
		k.paint(M.WOOD2, 0.15).tube([b, b + Vector3(0, p.y * 0.6, 0), b + Vector3(0, p.y + 0.5, 0)], [0.34, 0.2, 0.16], 8, false)
		k.rod(b + Vector3(0, p.y + 0.12, 0), p, 0.07, 6)
		k.paint(FERN.lerp(M.LEAF, (j % 3) * 0.35), 0.15).push(b + Vector3(0, p.y + 1.0, 0) - out * 0.5).sph(Vector3(1.05, 0.62, 1.05), 11, 8).pop()
		k.push(b + Vector3(0.3, p.y + 1.5, 0) - out * 0.5).sph(Vector3(0.65, 0.42, 0.65), 10, 7).pop()
	# Tempelchen und Teich in der Mitte
	k.push(Vector3(0.3, 0.05, -1.8))
	for i in 3:
		k.paint(Color("c4c0a4").darkened(i * 0.05), 0.1).push(Vector3(0, 0.2 + i * 0.4, 0)).rbox(Vector3(2.4 - i * 0.6, 0.42, 2.0 - i * 0.5), 0.07, 1).pop()
	k.paint(Color("c4c0a4"), 0.1).push(Vector3(0, 1.75, 0)).rbox(Vector3(0.9, 1.0, 0.8), 0.12, 2).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.SUN, 0.3, 0.8).push(Vector3(s * 0.2, 1.9, 0.4)).sph(Vector3(0.1, 0.08, 0.05), 8, 5).pop()
	k.paint(M.DARK, 0.2).push(Vector3(0, 1.55, 0.4)).rbox(Vector3(0.5, 0.14, 0.06), 0.03, 1).pop()
	k.pop()
	k.paint(M.SKY, 0.95).push(Vector3(-2.5, 0.1, -0.6)).sph(Vector3(1.0, 0.05, 0.7), 18, 5).pop()
	o["zip_base"] = k
	for ci in 3:
		k = MeshKit.new()
		var c: Color = [Color("a9743f"), Color("8a8f9c"), Color("d9a35c")][ci]
		# Rolle und zwei Affenarme, die den Sitz halten
		k.paint(M.GOLD, 0.7).push(Vector3(0, 0.05, 0), Vector3(0, 0, 90)).cyl(0.13, 0.1, 0.02, 12).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(c, 0.2).tube([Vector3(s * 0.08, 0.05, -0.05), Vector3(s * 0.3, -0.12, -0.08), Vector3(s * 0.2, -0.42, -0.08)], 0.055, 7)
		k.push(Vector3(0, -0.45, -0.08)).sph(Vector3(0.3, 0.27, 0.25), 14, 10).pop()
		k.paint(M.CREAM, 0.3).push(Vector3(0, -0.5, 0.1)).sph(Vector3(0.2, 0.16, 0.12), 10, 7).pop()
		for s: float in [-1.0, 1.0]:
			M.eye(k, Vector3(s * 0.1, -0.38, 0.16), 0.055)
			k.paint(c.lightened(0.15), 0.2).push(Vector3(s * 0.3, -0.44, -0.08)).sph(Vector3(0.09, 0.1, 0.05), 8, 6).pop()
			k.paint(Color("a9743f"), 0.2).rod(Vector3(s * 0.22, -0.6, -0.1), Vector3(s * 0.46, -1.62, -0.12), 0.03, 5)
		R._bench(k, Vector3(0, -1.66, -0.12), 1.05, [M.SUN, M.CORAL, M.MINT][ci])
		k.paint(M.GOLD, 0.7).rod(Vector3(-0.46, -1.3, 0.2), Vector3(0.46, -1.3, 0.2), 0.03)
		o["zip_car%d" % ci] = k


# --- Seerosenhüpfer ----------------------------------------------------------------------------

static func _lily(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, M.LEAF, M.PINK)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("b7ae90"), 0.15)
	for i in 22:
		var a := TAU * i / 22.0
		k.push(Vector3(cos(a) * 3.9, 0.1, sin(a) * 3.9), Vector3(0, -rad_to_deg(a) + i * 9, 0)).rbox(Vector3(0.62, 0.4, 0.95), 0.14, 2).pop()
	k.paint(Color("3cb79a"), 0.95).push(Vector3(0, 0.12, 0)).cyl(3.7, 0.06, 0.02, 40).pop()
	for i in 7:
		var a := i * 0.9 + 0.3
		k.paint(JADE, 0.3).push(Vector3(cos(a) * 3.3, 0.2, sin(a) * 3.3)).cyl(0.3, 0.03, 0.01, 12).pop()
	k.pop()
	o["lily_base"] = k
	k = MeshKit.new()
	# große Seerosenblüte mit Libelle
	for ring in 2:
		for i in 9:
			var a := TAU * (i + ring * 0.5) / 9.0
			k.paint([Color("ff8ac5"), Color("ffc4e1")][ring], 0.35).push(Vector3(cos(a) * (0.85 - ring * 0.35), 0.45 + ring * 0.3, sin(a) * (0.85 - ring * 0.35)), Vector3(0, -rad_to_deg(a), 38 + ring * 24)).sph(Vector3(0.62, 0.1, 0.3), 12, 6).pop()
	k.paint(M.SUN, 0.4, 0.3).push(Vector3(0, 0.75, 0)).sph(Vector3(0.36, 0.24, 0.36), 14, 8).pop()
	k.paint(M.LEAF, 0.4).rod(Vector3(0, 0.8, 0), Vector3(0, 2.1, 0), 0.05, 6)
	k.paint(M.SKY, 0.7).push(Vector3(0, 2.3, 0), Vector3(80, 0, 0)).cyl(0.09, 0.95, 0.04, 9, 0.05).pop()
	k.push(Vector3(0, 2.24, -0.08)).ball(0.17, 11).pop()
	for s: float in [-1.0, 1.0]:
		for z: float in [0.16, 0.42]:
			k.paint(Color("d8f6ff"), 0.9).push(Vector3(s * 0.48, 2.4, z), Vector3(0, s * z * 40, s * 10)).sph(Vector3(0.45, 0.025, 0.12), 10, 4).pop()
	o["lily_mid"] = k
	for ci in 3:
		k = MeshKit.new()
		var c: Color = [M.LEAF, Color("7fd06a"), JADE][ci]
		k.paint(JADE.darkened(0.08), 0.35).push(Vector3(0, 0, 0)).cyl(0.86, 0.07, 0.03, 20).pop()
		k.paint(c, 0.45).push(Vector3(0, 0.34, 0.28)).sph(Vector3(0.52, 0.34, 0.5), 16, 10).pop()
		k.paint(M.CREAM, 0.4).push(Vector3(0, 0.26, 0.42)).sph(Vector3(0.42, 0.24, 0.4), 14, 8).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(c, 0.45).push(Vector3(s * 0.24, 0.66, 0.48)).ball(0.16, 11).pop()
			M.eye(k, Vector3(s * 0.24, 0.7, 0.56), 0.11)
			k.paint(c.darkened(0.08), 0.4).push(Vector3(s * 0.58, 0.14, 0.0), Vector3(0, s * 24, 0)).sph(Vector3(0.17, 0.13, 0.4), 10, 7).pop()
		M.smile(k, Vector3(0, 0.4, 0.78), 0.2, 0.025, 0.06)
		R._bench(k, Vector3(0, 0.38, -0.34), 0.98, [M.PINK, M.SUN, M.SKY][ci])
		k.paint([M.PINK, M.SUN, M.SKY][ci], 0.4).push(Vector3(0, 0.2, -0.34)).rbox(Vector3(0.9, 0.3, 0.36), 0.05, 1).pop()
		o["lily_car%d" % ci] = k


# --- Sternschnuppe -----------------------------------------------------------------------------

static func _comet(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 7, 6, M.LILAC, M.SUN)
	_floor(k, 7, 6, Color("e8defc"))
	# Schiene als Regenbogenband
	var back := RidePath.lay(o, "comet", k, func(k: MeshKit, r: RidePath) -> void:
		var rb := [M.RED, M.ORANGE, M.SUN, M.LEAF, M.SKY, M.LILAC]
		for i in 6:
			var x := -0.48 + i * 0.16
			r.ribbon(k.paint(rb[i], 0.6, 0.12), [Vector2(x, -0.02), Vector2(x + 0.16, -0.02)], 1)
		r.ribbon(k.paint(M.WHITE, 0.5), [Vector2(0.48, -0.02), Vector2(0.48, -0.14), Vector2(-0.48, -0.14), Vector2(-0.48, -0.02)], 1), func(k: MeshKit, r: RidePath) -> void:
		r.posts(k, M.WHITE, Color("cdbdf5"), 2.7, 1.1, 0.13)
		for i in r.marks(2.7):
			var p := r.pos(i * 2.7)
			if p.y > 2.2:
				k.paint(PUFF, 0.05).push(Vector3(p.x, p.y - 0.55, p.z)).sph(Vector3(0.75, 0.32, 0.6), 11, 7).pop())
	# Mond mit Schlafmütze
	k.push(Vector3(0.2, 2.4, -1.9), Vector3(0, 0, 0))
	k.paint(Color("ffe58a"), 0.4, 0.55).tube([Vector3(0.75, 1.55, 0), Vector3(-0.35, 1.35, 0), Vector3(-1.05, 0.3, 0), Vector3(-0.75, -0.9, 0), Vector3(0.35, -1.45, 0), Vector3(1.0, -1.3, 0)], [0.05, 0.42, 0.62, 0.55, 0.32, 0.05], 14)
	M.eye(k, Vector3(-0.72, 0.5, 0.55), 0.13)
	M.smile(k, Vector3(-0.55, -0.15, 0.52), 0.2, 0.035, 0.05)
	k.paint(M.SKY, 0.35).push(Vector3(0.05, 1.45, 0), Vector3(0, 0, 28)).lathe([Vector2(0.55, 0), Vector2(0.4, 0.5), Vector2(0.12, 1.0), Vector2(0, 1.1)], 14).pop()
	k.paint(M.WHITE, 0.2).push(Vector3(-0.5, 2.45, 0)).ball(0.2, 10).pop()
	k.pop()
	k.paint(PUFF, 0.05)
	for e: Array in [[-0.6, 0.5, -1.9, 1.3], [0.9, 0.45, -1.7, 1.1], [0.1, 0.7, -2.5, 1.2]]:
		k.push(Vector3(e[0], e[1], e[2])).sph(Vector3(e[3], e[3] * 0.6, e[3]), 14, 9).pop()
	o["comet_base"] = k
	for ci in 3:
		k = MeshKit.new()
		var c: Color = [M.SUN, M.PINK, M.SKY][ci]
		k.paint(c, 0.7, 0.25).push(Vector3(0, 0.42, 0.62), Vector3(0, 0, 0)).prism(MeshKit.star(5, 0.62, 0.34), 0.3).pop()
		for s: float in [-1.0, 1.0]:
			M.eye(k, Vector3(s * 0.15, 0.48, 0.8), 0.085)
		M.smile(k, Vector3(0, 0.28, 0.79), 0.12, 0.022, 0.02)
		k.paint(c.lightened(0.25), 0.6).push(Vector3(0, 0.24, -0.15)).sph(Vector3(0.5, 0.24, 0.72), 16, 9).pop()
		for i in 3:
			k.paint([M.WHITE, c.lightened(0.45), M.WHITE][i], 0.5, 0.35).tube([Vector3(-0.2 + i * 0.2, 0.28, -0.7), Vector3(-0.24 + i * 0.24, 0.34, -1.1), Vector3(-0.3 + i * 0.3, 0.26 + (i % 2) * 0.12, -1.45)], [0.12, 0.08, 0.01], 7)
		R._bench(k, Vector3(0, 0.42, -0.24), 0.92, M.WHITE)
		k.paint(M.GOLD, 0.7).rod(Vector3(-0.42, 0.72, 0.2), Vector3(0.42, 0.72, 0.2), 0.03)
		o["comet_car%d" % ci] = k


# --- Wolkenwalzer ------------------------------------------------------------------------------

static func _dream(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, M.PINK, M.SKY)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("d9ecff"), 0.4).cyl(3.9, 0.16, 0.06, 40)
	k.paint(M.WHITE, 0.5, 0.2).push(Vector3(0, 0.17, 0)).torus(2.75, 0.05, 40, 6).pop()
	M._bulbs(k, 3.75, 0.2, 30, 0.08)
	k.pop()
	o["dream_base"] = k
	k = MeshKit.new()
	k.paint(M.WHITE, 0.6).lathe([Vector2(0.7, 0), Vector2(0.42, 0.4), Vector2(0.34, 3.4), Vector2(0.5, 3.8), Vector2(0, 3.9)], 18)
	for i in 9:
		k.paint([M.PINK, M.SKY, M.SUN][i % 3], 0.5).push(Vector3(0, 0.6 + i * 0.32, 0), Vector3(14, i * 40, 0)).torus(0.4, 0.055, 18, 6).pop()
	# Sonne, die lächelt, mit Strahlenkranz
	k.push(Vector3(0, 4.55, 0))
	for i in 12:
		var a := TAU * i / 12.0
		k.paint(M.ORANGE if i % 2 == 0 else M.SUN, 0.5, 0.4).push(Vector3(cos(a) * 0.95, sin(a) * 0.95, 0), Vector3(0, 0, rad_to_deg(a) - 90)).lathe([Vector2(0.15, 0), Vector2(0, 0.42)], 6).pop()
	k.paint(M.SUN, 0.5, 0.6).push(Vector3.ZERO).sph(Vector3(0.82, 0.82, 0.55), 20, 13).pop()
	for z: float in [-1.0, 1.0]:
		for s: float in [-1.0, 1.0]:
			M.eye(k, Vector3(s * 0.28, 0.16, z * 0.46), 0.13, Vector3(0, 0, z))
	M.smile(k, Vector3(0, -0.2, 0.54), 0.28, 0.04, 0.08)
	k.pop()
	o["dream_mid"] = k
	for ci in 3:
		k = MeshKit.new()
		var c: Color = [Color("ffd3e8"), Color("d6ecff"), Color("fff3c4")][ci]
		for e: Array in [[0.0, 0.0, 0.1, 0.66], [0.62, 0.05, 0.0, 0.46], [-0.62, 0.05, 0.0, 0.46], [0.32, 0.02, 0.45, 0.42], [-0.32, 0.02, 0.45, 0.42], [0.0, 0.1, -0.5, 0.52]]:
			k.paint(c, 0.1).push(Vector3(e[0], e[1], e[2])).sph(Vector3(e[3], e[3] * 0.62, e[3]), 13, 9).pop()
		for s: float in [-1.0, 1.0]:
			M.eye(k, Vector3(s * 0.2, 0.16, 0.8), 0.075)
			k.paint(M.PINK, 0.3).push(Vector3(s * 0.38, 0.02, 0.8)).sph(Vector3(0.09, 0.05, 0.03), 8, 5).pop()
		M.smile(k, Vector3(0, 0.02, 0.86), 0.12, 0.02, 0.03)
		R._bench(k, Vector3(0, 0.42, -0.2), 0.98, [M.PINK, M.SKY, M.SUN][ci])
		k.paint(M.GOLD, 0.7).rod(Vector3(-0.45, 0.74, 0.22), Vector3(0.45, 0.74, 0.22), 0.03)
		o["dream_car%d" % ci] = k
