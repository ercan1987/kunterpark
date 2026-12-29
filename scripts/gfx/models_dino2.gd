class_name ModelsDino2
extends RefCounted
## Dinoland, zweiter Teil: die Knochenhöhle mit sieben Zimmern und die Umbauten der zehn Bahnen für Super und Mega.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const W := preload("res://scripts/gfx/dress_dino.gd")
const K := preload("res://scripts/gfx/dino_kit.gd")
const D := preload("res://scripts/gfx/models_dino.gd")
const H := preload("res://scripts/gfx/models_house.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const L := preload("res://scripts/gfx/models_wild.gd")
const INK := Color("5a3a34")


static func add(o: Dictionary) -> void:
	_outside(o)
	_people(o)
	_rooms(o)
	_perches(o)
	_grow(o)


# --- Bausteine -----------------------------------------------------------------------------------------------------

## Freundliches Saurierskelett, steht auf zwei Beinen, etwa 2 hoch, schaut nach +z
static func skeleton(k: MeshKit, c := K.BONE, arms := 0.0) -> void:
	var spine := [Vector3(0, 0.62, -1.30), Vector3(0, 0.72, -0.95), Vector3(0, 0.86, -0.62), Vector3(0, 0.98, -0.30), Vector3(0, 1.08, 0.0), Vector3(0, 1.24, 0.24), Vector3(0, 1.46, 0.36)]
	k.paint(c.darkened(0.08), 0.2).tube(spine, [0.02, 0.035, 0.045, 0.05, 0.05, 0.045, 0.04], 7)
	for i in 14:
		var t := i / 13.0 * 6.0
		var p := (spine[int(minf(t, 5.0))] as Vector3).lerp(spine[int(minf(t, 5.0)) + 1], t - minf(floorf(t), 5.0))
		k.paint(c, 0.25).push(p).ball(lerpf(0.035, 0.085, minf(1.0, i / 7.0)), 7).pop()
	for i in 4:
		for g: float in [-1.0, 1.0]:
			var z := -0.26 + i * 0.15
			var y := 1.02 + i * 0.05
			k.paint(c, 0.25).tube([Vector3(0, y, z), Vector3(g * 0.24, y - 0.06, z), Vector3(g * 0.27, y - 0.26, z + 0.02), Vector3(g * 0.10, y - 0.42, z + 0.05)], [0.030, 0.034, 0.030, 0.018], 6)
	for g: float in [-1.0, 1.0]:
		K.bone(k, Vector3(g * 0.17, 0.90, -0.34), Vector3(g * 0.24, 0.48, -0.16), 0.050, c)
		K.bone(k, Vector3(g * 0.24, 0.48, -0.16), Vector3(g * 0.22, 0.08, -0.32), 0.040, c)
		K.bone(k, Vector3(g * 0.22, 0.06, -0.34), Vector3(g * 0.24, 0.05, 0.02), 0.038, c)
		K.bone(k, Vector3(g * 0.20, 1.14, 0.18), Vector3(g * 0.36, 1.02 + arms * 0.30, 0.34), 0.028, c)
		K.bone(k, Vector3(g * 0.36, 1.02 + arms * 0.30, 0.34), Vector3(g * 0.40, 1.10 + arms * 0.62, 0.50), 0.024, c)
	K.skull(k, Vector3(0, 1.44, 0.36), 0.78)


## Raue Höhlenwände und eine buckelige Decke vor den glatten Zimmerwänden
static func _walls(k: MeshKit, low: Color, high: Color, amp := 0.55) -> void:
	for g: float in [-1.0, 1.0]:
		L.sheet(k, 34, 9, func(u: float, w: float) -> Vector3:
			var y := w * 5.05
			var b := L.fbm(u * 9.0 + g * 5.0, w * 3.4 + 2.0) * amp + 0.10 * amp * sin(y * 7.0 + 3.0 * L.ns(u * 6.0, 1.0))
			return Vector3(g * (4.90 - b + 0.9 * amp * smoothstep(0.78, 1.0, w) * -0.6), y, lerpf(0.10, 13.95, u)), func(u: float, w: float, p: Vector3, n: Vector3) -> Color:
				var c := low.lerp(high, clampf(0.25 + 0.45 * L.ns(u * 14.0, p.y * 2.2) + 0.30 * n.y + 0.25 * w, 0.0, 1.0))
				return c.darkened(0.16 * smoothstep(0.55, 0.9, L.ns(p.y * 3.1, u * 3.0 + g))), g > 0.0, false, 0.08)
	L.sheet(k, 26, 9, func(u: float, w: float) -> Vector3:
		return Vector3(lerpf(-4.85, 4.85, w), 4.98 - L.fbm(u * 8.0, w * 5.0) * 0.5 - 0.30 * pow(absf(w * 2.0 - 1.0), 3.0), lerpf(0.10, 13.95, u)), func(u: float, w: float, _p: Vector3, _n: Vector3) -> Color:
			return low.darkened(0.10).lerp(high, 0.45 * L.ns(u * 12.0, w * 9.0)), false, false, 0.05)


## Tropfsteine an Decke und Wänden
static func _stal(k: MeshKit, seed_: float, c := W.ROCK2, glow := Color(0, 0, 0, 0)) -> void:
	for i in 15:
		var x := 4.4 * sin(i * 2.3 + seed_)
		var z := 0.9 + i * 0.85
		var h := 0.55 + 0.75 * absf(sin(i * 1.7 + seed_))
		k.paint(c.lerp(W.ROCK3, 0.35 * absf(sin(i * 3.1))), 0.25).push(Vector3(x, 5.05, z), Vector3(180, 0, 0)).lathe([Vector2(0.30, -0.05), Vector2(0.16, h * 0.35), Vector2(0.07, h * 0.75), Vector2(0, h)], 9).pop()
		if glow.a > 0.0 and i % 3 == 0:
			k.paint(glow, 0.8, 1.2).push(Vector3(x, 5.0 - h - 0.06, z)).ball(0.06, 6).pop()
	for i in 12:
		var g := 1.0 if i % 2 else -1.0
		W.rock(k, Vector3(g * (4.35 + 0.25 * sin(i * 2.0 + seed_)), 0.10, 0.8 + i * 1.1), Vector3(0.55, 0.45 + 0.35 * absf(sin(i * 1.3 + seed_)), 0.50), i + seed_, [W.ROCK, W.ROCK2, W.ROCK3][i % 3], i % 3 == 0)


static func _lamps(k: MeshKit, zs: Array) -> void:
	for i in zs.size():
		var x: float = [-1.7, 1.7][i % 2]
		k.paint(W.ROPE, 0.1).rod(Vector3(x, 5.0, zs[i]), Vector3(x, 4.2, zs[i]), 0.022, 4)
		W.lantern(k, Vector3(x, 3.75, zs[i]), 2.0)


static func _ferns(k: MeshKit, n: int, s: float, seed_ := 0.0) -> void:
	for i in n:
		var g := 1.0 if i % 2 else -1.0
		W.fern(k, Vector3(g * (4.0 + 0.4 * sin(i * 2.3 + seed_)), 0.0, 0.9 + i * 12.6 / n), s * (0.75 + 0.35 * absf(sin(i * 1.9 + seed_))), [W.FERN, W.FERN2][i % 2], 8)


## Sauriertier als Wandmalerei, flach in der xy-Ebene, etwa 1 breit
static func _paint(k: MeshKit, p: Vector3, rot: Vector3, s: float, kind: int, c: Color) -> void:
	k.push(p, rot, Vector3(s, s, s))
	k.paint(c, 0.05)
	match kind:
		0:                                             # Langhals
			k.push(Vector3(0, 0.40, 0)).sph(Vector3(0.34, 0.19, 0.012), 16, 4).pop()
			k.tube([Vector3(0.24, 0.46, 0), Vector3(0.42, 0.72, 0), Vector3(0.46, 1.0, 0), Vector3(0.58, 1.04, 0)], [0.085, 0.055, 0.05, 0.055], 6)
			k.tube([Vector3(-0.26, 0.42, 0), Vector3(-0.50, 0.40, 0), Vector3(-0.72, 0.52, 0)], [0.085, 0.045, 0.01], 6)
			for x: float in [-0.22, -0.08, 0.10, 0.24]:
				k.rod(Vector3(x, 0.34, 0), Vector3(x, 0.02, 0), 0.040, 5)
		1:                                             # Dreihorn
			k.push(Vector3(-0.06, 0.38, 0)).sph(Vector3(0.36, 0.22, 0.012), 16, 4).pop().push(Vector3(0.36, 0.44, 0)).sph(Vector3(0.20, 0.24, 0.012), 14, 4).pop().push(Vector3(0.52, 0.32, 0)).sph(Vector3(0.16, 0.10, 0.012), 12, 4).pop()
			k.tube([Vector3(0.44, 0.44, 0), Vector3(0.62, 0.52, 0), Vector3(0.74, 0.66, 0)], [0.04, 0.03, 0.006], 5).tube([Vector3(0.62, 0.36, 0), Vector3(0.70, 0.46, 0)], [0.03, 0.006], 5)
			k.tube([Vector3(-0.36, 0.40, 0), Vector3(-0.60, 0.26, 0)], [0.08, 0.01], 5)
			for x: float in [-0.28, -0.14, 0.10, 0.22]:
				k.rod(Vector3(x, 0.30, 0), Vector3(x, 0.02, 0), 0.045, 5)
		2:                                             # Rex
			k.push(Vector3(0, 0.52, 0), Vector3(0, 0, 18)).sph(Vector3(0.30, 0.19, 0.012), 16, 4).pop().push(Vector3(0.36, 0.84, 0)).sph(Vector3(0.21, 0.12, 0.012), 14, 4).pop()
			k.tube([Vector3(0.20, 0.62, 0), Vector3(0.28, 0.80, 0)], [0.11, 0.09], 6).tube([Vector3(-0.22, 0.46, 0), Vector3(-0.52, 0.42, 0), Vector3(-0.78, 0.50, 0)], [0.10, 0.05, 0.01], 6)
			k.tube([Vector3(-0.04, 0.42, 0), Vector3(0.06, 0.22, 0), Vector3(-0.02, 0.03, 0), Vector3(0.12, 0.02, 0)], [0.09, 0.05, 0.04, 0.03], 6).tube([Vector3(0.22, 0.56, 0), Vector3(0.36, 0.48, 0)], [0.03, 0.02], 5)
		3:                                             # Hand
			k.push(Vector3(0, 0.30, 0)).sph(Vector3(0.17, 0.19, 0.012), 14, 4).pop()
			for i in 5:
				var a: float = [-1.15, -0.42, -0.10, 0.20, 0.52][i]
				k.rod(Vector3(sin(a) * 0.12, 0.34 + cos(a) * 0.10, 0), Vector3(sin(a) * 0.40, 0.32 + cos(a) * (0.40 if i else 0.30), 0), 0.050, 6)
	k.pop()


## Umriss passend zum Rippenbogen
static func _hole(w: float, h: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in 19:
		o.push_back(D.bow(i / 18.0, w, h))
	return o


# --- Die Höhle -----------------------------------------------------------------------------------------------------

static func _outside(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 4, M.CORAL, M.SUN)
	D.floor_(k, 5, 4)
	k.push(Vector3(0, 0, -1.0))
	for e: Array in [[0.0, 1.25, -1.75, 2.0, 1.9, 1.15, 0], [-2.5, 1.0, -1.85, 1.75, 1.7, 1.0, 1], [2.5, 1.1, -1.85, 1.75, 1.85, 1.0, 2], [-4.1, 0.7, -1.7, 0.75, 1.5, 0.95, 2], [4.1, 0.8, -1.7, 0.75, 1.6, 0.95, 0],
			[-1.3, 2.7, -1.85, 1.6, 1.25, 0.95, 2], [1.5, 2.9, -1.85, 1.6, 1.25, 0.95, 1], [0.1, 3.75, -1.95, 1.25, 0.85, 0.8, 0], [-3.4, 2.35, -1.75, 1.15, 0.95, 0.85, 0], [3.5, 2.55, -1.75, 1.1, 0.95, 0.85, 2]]:
		K.boulder(k, Vector3(e[0], e[1], e[2]), Vector3(e[3], e[4], e[5]), [W.ROCK, W.ROCK2, W.ROCK3][e[6]], float(e[0]) * 1.7, W.FERN2.lerp(W.FERN, 0.5), 15)
	for g: float in [-1.0, 1.0]:                       # Eingang und Ausgang: Bögen aus Rippen
		k.push(Vector3(g * 3.45, 0, -0.62))
		k.paint(Color("4a2c30"), 0.0).push(Vector3(0, 0, 0.02)).prism(_hole(1.02, 2.40), 0.60).pop()
		for q in 2:
			D.rib(k, 0.38 - q * 0.30, 1.08, 2.48, 0.15, K.BONE.darkened(0.05 * q))
		K.bone(k, Vector3(g * 0.85, 2.62, 0.30), Vector3(g * 1.45, 2.78, 0.58), 0.075)
		W.lantern(k, Vector3(g * 1.38, 2.28, 0.55), 1.5)
		k.pop()
	# In der Mitte ein riesiger Rexschädel, er lacht
	K.skull(k, Vector3(0, 1.55, 0.02), 3.1)
	for i in 5:                                        # Rippen und Wirbel oben auf dem Fels
		var x := -2.6 + i * 1.3
		var y := 4.05 + 0.75 * sin((i + 0.5) / 5.0 * PI)
		for g: float in [-1.0, 1.0]:
			k.paint(K.BONE, 0.25).tube([Vector3(x, y, -1.9), Vector3(x, y - 0.10, -1.9 + g * 0.62), Vector3(x + 0.05, y - 0.62, -1.9 + g * 0.88), Vector3(x + 0.12, y - 1.15, -1.9 + g * 0.80)], [0.11, 0.12, 0.10, 0.05], 8)
		k.push(Vector3(x, y + 0.04, -1.9)).ball(0.24, 11).pop()
	k.tube([Vector3(-3.3, 3.9, -1.9), Vector3(-2.6, 4.25, -1.9), Vector3(0, 4.85, -1.9), Vector3(2.6, 4.25, -1.9), Vector3(3.6, 3.7, -1.9), Vector3(4.3, 3.0, -1.8)], [0.10, 0.13, 0.15, 0.12, 0.08, 0.02], 9)
	for e: Array in [[-1.95, 0.35, 0.8], [1.95, 0.35, 0.75], [-4.75, 0.2, 0.7], [4.75, 0.2, 0.7]]:
		W.fern(k, Vector3(e[0], 0.08, e[1]), e[2], W.FERN, 8)
	for e: Array in [[-2.3, 3.55, 0.9], [2.4, 3.9, 0.9], [0.2, 4.5, 0.8]]:
		W.fern(k, Vector3(e[0], e[1], -1.35), e[2], W.FERN2, 7)
	K.bone(k, Vector3(-1.2, 0.16, 0.75), Vector3(-0.35, 0.20, 1.05), 0.075)
	K.egg(k, Vector3(1.1, 0.08, 0.85), 0.55, W.CREAM, K.PLUM, Vector3(0, 0, -12), 12)
	var track := []
	for i in 49:
		track.push_back(ModelsMore.ghost_point(i / 48.0) + Vector3.UP * 0.1)
	k.paint(W.WOOD2, 0.2).tube(track, 0.06, 6, false)
	k.pop()
	o["fossil_base"] = k
	k = MeshKit.new()                                  # Wagen: ausgehöhlter Stamm auf Steinrädern
	for z: float in [-0.44, 0.48]:
		k.paint(W.ROCK3, 0.15).push(Vector3(-0.56, 0.05, z), Vector3(0, 0, -90)).cyl(0.23, 1.12, 0.05, 13).pop()
		for g: float in [-1.0, 1.0]:
			K.ell(k, Vector3(g * 0.58, 0.05, z), Vector3(0.04, 0.07, 0.07), W.DARK, Vector3.ZERO, 7)
	k.paint(W.WOOD2, 0.12).push(Vector3(0, 0.16, 0.02)).rbox(Vector3(1.02, 0.30, 1.40), 0.12, 3).pop()
	for g: float in [-1.0, 1.0]:
		W.beam(k, Vector3(g * 0.46, 0.38, -0.72), Vector3(g * 0.46, 0.38, 0.74), 0.095, W.WOOD, 0.1)
	k.paint(W.HIDE, 0.12).push(Vector3(0, 0.33, -0.10)).rbox(Vector3(0.88, 0.11, 0.80), 0.05, 2).pop()
	k.paint(W.HIDE2, 0.12).push(Vector3(0, 0.70, -0.60), Vector3(-10, 0, 0)).rbox(Vector3(1.0, 0.72, 0.14), 0.07, 2).pop()
	for i in 3:
		K.ell(k, Vector3(-0.28 + i * 0.28, 0.74 + 0.10 * (i % 2), -0.525), Vector3(0.09, 0.07, 0.02), W.DARK, Vector3(-10, 0, i * 30), 8)
	K.bone(k, Vector3(-0.48, 0.64, 0.36), Vector3(0.48, 0.64, 0.36), 0.040)
	K.skull(k, Vector3(0, 0.12, 0.70), 0.62)
	o["fossil_cart"] = k


static func _people(o: Dictionary) -> void:
	for e: Array in [["bon_a", 0, K.SKY, K.RUST], ["bon_b", 1, K.SUN, K.RUST], ["bon_c", 2, K.TEAL, K.PLUM], ["bon_rex", 3, K.LEAF, K.SUN]]:
		var k0 := MeshKit.new()
		_kid(k0, e[1], e[2], e[3])
		o[e[0]] = k0
	var k := MeshKit.new()                             # Forscherin mit Helm und Hacke
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 1.12)
	K.raptor(k, K.ROSE, K.PLUM, 0.0)
	k.paint(K.SUN, 0.5).push(Vector3(0, 1.36, 0.42), Vector3(-6, 0, 0)).lathe([Vector2(0.26, 0), Vector2(0.27, 0.025), Vector2(0.18, 0.04), Vector2(0.16, 0.12), Vector2(0.09, 0.19), Vector2(0, 0.21)], 16).pop()
	k.paint(Color("fff6c0"), 0.8, 1.8).push(Vector3(0, 1.47, 0.58)).ball(0.055, 9).pop()
	W.beam(k, Vector3(0.18, 0.55, 0.50), Vector3(0.24, 1.10, 0.52), 0.035, W.WOOD, -1.0)
	k.paint(W.ROCK2.darkened(0.2), 0.3).tube([Vector3(0.24, 1.05, 0.28), Vector3(0.24, 1.14, 0.52), Vector3(0.24, 1.05, 0.76)], [0.012, 0.06, 0.012], 7)
	k.pop()
	o["bon_dig"] = k
	k = MeshKit.new()                                  # Köchin
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.95)
	K.trice(k, K.PLUM, K.BELLY, K.SUN)
	k.pop()
	k.paint(Color.WHITE, 0.2).push(Vector3(0, 1.06, 0.62), Vector3(-10, 0, 0), Vector3.ONE * 0.80).lathe([Vector2(0.24, -0.16), Vector2(0.23, 0.08), Vector2(0.34, 0.22), Vector2(0.30, 0.40), Vector2(0, 0.46)], 16).pop()
	o["bon_cook"] = k
	k = MeshKit.new()                                  # Malerin mit Pinsel, Farbkleckse auf der Nase
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.92)
	K.longneck(k, K.LEAF)
	k.pop()
	for i in 6:
		K.ell(k, Vector3(0.36 * (1 if i % 2 else -1), 0.95 + 0.08 * i, -0.4 + 0.18 * i), Vector3(0.03, 0.08, 0.09), [K.RUST, K.SKY, K.SUN][i % 3], Vector3.ZERO, 7)
	o["bon_painter"] = k
	k = MeshKit.new()                                  # Pinsel
	k.paint(W.WOOD2, 0.2).rod(Vector3(0, -0.45, 0), Vector3(0, 0.25, 0), 0.035, 7)
	k.paint(K.RUST, 0.3).push(Vector3(0, 0.25, 0)).lathe([Vector2(0.05, 0), Vector2(0.08, 0.10), Vector2(0, 0.30)], 9).pop()
	o["bon_brush"] = k
	for i in 2:
		k = MeshKit.new()
		skeleton(k, K.BONE if i == 0 else Color("e8f4d8"), 0.9 * (1 - i))
		if i == 0:                                     # Zylinder
			k.paint(INK, 0.4).push(Vector3(0, 1.97, 0.32), Vector3(-6, 0, 7)).lathe([Vector2(0.24, 0), Vector2(0.24, 0.03), Vector2(0.15, 0.04), Vector2(0.16, 0.28), Vector2(0, 0.28)], 14).pop()
		else:                                          # Blume
			W.J.flower(k, Vector3(0.20, 1.98, 0.40), 0.17, K.ROSE, Vector3(20, 0, -20))
		o["bon_skel%d" % i] = k
	k = MeshKit.new()
	K.bone(k, Vector3(-0.30, 0, 0), Vector3(0.30, 0, 0), 0.062)
	o["bon_bone"] = k
	k = MeshKit.new()                                  # Wackel-Ei, Drehpunkt unten
	K.egg(k, Vector3.ZERO, 1.05, W.CREAM, K.TEAL, Vector3.ZERO, 18)
	o["bon_egg"] = k
	k = MeshKit.new()                                  # Schalendeckel, Angel hinten
	k.push(Vector3(0, 0, 0.50))
	K.half_egg(k, Vector3(0, 0.62, 0), 0.50, 0.62, W.CREAM, K.PLUM, true, 8)
	k.pop()
	o["bon_lid"] = k
	k = MeshKit.new()                                  # Glühkäfer
	K.ell(k, Vector3.ZERO, Vector3(0.09, 0.08, 0.13), W.DARK, Vector3.ZERO, 9)
	k.paint(W.GLOW, 0.8, 2.0).push(Vector3(0, -0.01, -0.12)).ball(0.085, 9).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(Color("fff6e0"), 0.6, 0.3).push(Vector3(g * 0.13, 0.08, 0), Vector3(0, 0, g * 24)).sph(Vector3(0.13, 0.015, 0.06), 9, 4).pop()
		M.eye(k, Vector3(g * 0.045, 0.045, 0.10), 0.035)
	o["bon_glow"] = k
	k = MeshKit.new()                                  # Suppenblase
	k.paint(Color("c8e87a"), 0.9, 0.25).ball(0.20, 11)
	o["bon_bubble"] = k
	for gold in 2:                                     # Versteckte Schlüpflinge
		k = MeshKit.new()
		K.hatchling(k, Vector3(0, -0.45, 0), 1.15, K.LEAF if gold == 0 else Color("f0b429"), true, K.RUST if gold == 0 else Color("ffe27a"))
		if gold:
			for i in 4:
				k.paint(Color("fff0b0"), 0.6, 1.4).push(Vector3(cos(i * TAU / 4 + 0.7) * 0.66, 0.15 + sin(i * TAU / 4 + 0.7) * 0.50, 0)).prism(MeshKit.star(4, 0.09, 0.032), 0.03).pop()
		o["bon_peek%d" % gold] = k


static func _kid(k: MeshKit, kind: int, c: Color, c2: Color) -> void:
	match kind:
		0:
			k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.92)
			K.raptor(k, c, c2, 0.0)
		1:
			k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.80)
			K.trice(k, c, K.BELLY, c2)
		2:
			k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.62)
			K.longneck(k, c)
		_:
			k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.62)
			K.rex(k, c, 12.0)
	k.pop()


# --- Zimmer --------------------------------------------------------------------------------------------------------

static func _rooms(o: Dictionary) -> void:
	var opt := {"frame": K.BONE, "sky": true}
	# 1. Ausgrabung
	var k := H._shell([Color("cf9d74"), Color("d9a981"), Color("a87450"), Color("e6c290"), Color("dcb682"), Color("9a6a4c")], opt)
	H._rail(k, "k_dig", W.WOOD2)
	_walls(k, Color("b98058"), Color("dda878"), 0.5)
	_stal(k, 0.0)
	_lamps(k, [2.8, 6.6, 10.8])
	k.push(Vector3(3.25, 0, 7.0), Vector3(0, 0, 0))    # rechts: halb freigelegtes Riesenskelett im Sand
	k.paint(Color("e8c78e"), 0.05).push(Vector3(0.4, 0, 0)).sph(Vector3(1.5, 0.55, 4.2), 20, 7).pop()
	K.skull(k, Vector3(-0.15, 0.42, -3.2), 1.9, Vector3(-8, 215, 6))
	for i in 7:
		var z := -1.7 + i * 0.62
		for g: float in [-1.0, 1.0]:
			k.paint(K.BONE, 0.25).tube([Vector3(0.30, 0.55, z), Vector3(0.30 + g * 0.50, 1.05, z), Vector3(0.30 + g * 0.72, 0.75, z + 0.08), Vector3(0.30 + g * 0.66, 0.25, z + 0.12)], [0.09, 0.085, 0.07, 0.05], 7)
		k.push(Vector3(0.30, 0.60, z)).ball(0.17, 9).pop()
	k.pop()
	for e: Array in [[-3.4, 3.4, 40.0], [-3.6, 10.6, -30.0]]:      # Kisten mit Fundstücken
		k.push(Vector3(e[0], 0, e[1]), Vector3(0, e[2], 0))
		k.paint(W.WOOD2, 0.12).push(Vector3(0, 0.38, 0)).rbox(Vector3(1.4, 0.76, 0.95), 0.06, 1).pop()
		k.paint(W.WOOD, 0.12)
		for y: float in [0.18, 0.56]:
			k.push(Vector3(0, y, 0)).rbox(Vector3(1.46, 0.13, 1.01), 0.04, 1).pop()
		K.bone(k, Vector3(-0.5, 0.82, 0.1), Vector3(0.35, 0.98, -0.1), 0.085)
		K.bone(k, Vector3(-0.1, 0.80, -0.25), Vector3(0.55, 0.86, 0.25), 0.07)
		K.egg(k, Vector3(-0.35, 0.72, -0.22), 0.42, W.CREAM, K.RUST, Vector3(0, 0, 14), 10)
		k.pop()
	k.push(Vector3(-4.28, 2.55, 7.0), Vector3(0, 90, 0))      # Karte des Skeletts
	k.paint(W.WOOD, 0.1).push(Vector3(0, 0, 0)).rbox(Vector3(2.7, 1.75, 0.10), 0.04, 1).pop()
	k.paint(W.CREAM, 0.05).push(Vector3(0, 0, 0.05)).rbox(Vector3(2.45, 1.52, 0.05), 0.02, 1).pop()
	_paint(k, Vector3(-0.1, -0.55, 0.09), Vector3.ZERO, 1.05, 0, W.RUST)
	k.pop()
	o["room_k_dig"] = k
	# 2. Brutstube
	k = H._shell([Color("e0a878"), Color("e8b487"), Color("b97d56"), Color("d9a86e"), Color("cd9a60"), Color("a56e50")], opt)
	H._carpet(k, "k_nest", W.HIDE, W.HIDE2, 1.7)
	H._rail(k, "k_nest", W.WOOD2)
	_walls(k, Color("c98a5e"), Color("edbb8c"), 0.55)
	_stal(k, 2.0)
	_ferns(k, 8, 1.1, 1.0)
	_lamps(k, [2.4, 5.4, 8.6, 11.6])
	for e: Array in [[-3.2, 4.4, 1.35], [3.2, 6.4, 1.45], [-3.2, 8.8, 1.45], [3.1, 11.0, 1.30]]:
		K.nest(k, Vector3(e[0], 0.05, e[1]), e[2], 36)
		k.paint(Color("ffb46a"), 0.1, 0.5).push(Vector3(e[0], 0.30, e[1])).cyl(float(e[2]) * 0.70, 0.06, 0.02, 18).pop()
	for e: Array in [[-3.75, 4.75, 0.85, 0], [-3.6, 3.85, 0.75, 1], [3.7, 5.85, 0.90, 2], [3.75, 6.95, 0.80, 0], [-3.8, 9.3, 0.9, 1], [-3.65, 8.2, 0.75, 2], [3.6, 11.5, 0.85, 1]]:
		K.egg(k, Vector3(e[0], 0.30, e[1]), e[2], W.CREAM, [K.RUST, K.TEAL, K.PLUM][e[3]], Vector3(6 * sin(float(e[1])), 0, 6 * cos(float(e[1]) * 2.0)), 16)
	K.half_egg(k, Vector3(2.75, 0.28, 6.4), 0.50, 0.62, W.CREAM, K.PLUM, false, 8)          # Schale zum Deckel in act
	K.hatchling(k, Vector3(2.75, 0.42, 6.4), 0.62, K.ROSE, false)
	o["room_k_nest"] = k
	# 3. Höhlenmalerei
	k = H._shell([Color("e6c49a"), Color("ecccA4"), Color("d0a87c"), Color("c99a70"), Color("bf9066"), Color("b98a62")], opt)
	H._rail(k, "k_paint", W.WOOD2)
	_walls(k, Color("d9b184"), Color("f3d8ae"), 0.18)
	_stal(k, 4.0, W.ROCK)
	_lamps(k, [3.0, 7.0, 11.0])
	var hues := [W.RUST, INK, K.SUN, K.TEAL, Color("b8403a")]
	for g: float in [-1.0, 1.0]:
		for i in 6:
			_paint(k, Vector3(g * 4.66, 1.55 + 0.75 * (i % 2), 1.9 + i * 2.05), Vector3(0, -g * 90, 0), 1.35 + 0.25 * (i % 3), (i + int(g > 0)) % 3, hues[(i + int(g > 0) * 2) % 5])
		for i in 9:
			_paint(k, Vector3(g * 4.62, 3.25 + 0.30 * sin(i * 2.0), 1.4 + i * 1.36), Vector3(0, -g * 90, 14 * sin(i * 1.7)), 0.85, 3, hues[(i * 2 + int(g > 0)) % 5])
	for i in 6:                                        # Farbtöpfe
		k.push(Vector3([-3.2, -3.7, -2.9, 3.2, 3.7, 3.0][i], 0, [4.2, 4.9, 5.2, 8.6, 9.3, 9.7][i]))
		k.paint(W.ROCK3, 0.2).lathe([Vector2(0.24, 0), Vector2(0.36, 0.16), Vector2(0.38, 0.40), Vector2(0.32, 0.40), Vector2(0.30, 0.30), Vector2(0, 0.30)], 16)
		k.paint([K.RUST, K.SUN, K.TEAL, K.PLUM, K.SKY, K.ROSE][i], 0.7, 0.15).push(Vector3(0, 0.30, 0)).cyl(0.30, 0.04, 0.0, 16).pop()
		k.pop()
	for i in 12:                                       # Kleckse am Boden
		k.paint([K.RUST, K.SUN, K.TEAL, K.PLUM, K.SKY, K.ROSE][i % 6], 0.5).push(Vector3(3.4 * sin(i * 2.4), 0.012, 2.0 + i * 0.9)).sph(Vector3(0.24 + 0.08 * (i % 3), 0.010, 0.18 + 0.06 * (i % 2)), 10, 4).pop()
	o["room_k_paint"] = k
	# 4. Knochensaal
	k = H._shell([Color("a88fb0"), Color("b39abb"), Color("7f6690"), Color("d8c3a8"), Color("a98fa0"), Color("6f587f")], opt)
	H._carpet(k, "k_bones", K.PLUM, K.SUN, 1.8)
	H._rail(k, "k_bones", M.GOLD)
	_walls(k, Color("8a7098"), Color("bda2c4"), 0.5)
	_stal(k, 1.0, Color("8d7798"), Color("ffd98a"))
	k.paint(K.BONE, 0.3).push(Vector3(0, 4.15, 7.0)).torus(1.05, 0.10, 26, 7).pop()          # Kronleuchter aus Knochen
	k.rod(Vector3(0, 5.0, 7.0), Vector3(0, 4.15, 7.0), 0.05, 6)
	for i in 6:
		var a := TAU * i / 6.0
		var d := Vector3(cos(a), 0, sin(a))
		K.bone(k, Vector3(0, 4.15, 7.0), Vector3(0, 4.15, 7.0) + d * 1.05, 0.06)
		W.lantern(k, Vector3(0, 3.75, 7.0) + d * 1.05, 1.1)
	for e: Array in [[-4.0, 2.6, 60.0], [4.0, 2.6, -60.0], [-4.0, 11.8, 120.0], [4.0, 11.8, -120.0]]:      # Sockel mit Schädeln
		k.push(Vector3(e[0], 0, e[1]), Vector3(0, e[2], 0))
		k.paint(W.ROCK3, 0.2).lathe([Vector2(0.55, 0), Vector2(0.46, 0.18), Vector2(0.38, 0.9), Vector2(0.52, 1.05), Vector2(0, 1.05)], 14)
		K.skull(k, Vector3(0, 1.05, -0.1), 1.15, Vector3.ZERO, int(float(e[0]) > 0) == 1)
		k.pop()
	k.push(Vector3(4.05, 2.6, 7.0))                    # rechts an der Wand: Riesenfuß
	K.track(k.push(Vector3(0.32, 0, 0), Vector3(0, 0, 90)), Vector3.ZERO, 2.4, 90.0, Color("5a4468"))
	k.pop()
	k.pop()
	o["room_k_bones"] = k
	# 5. Steinzeitküche
	k = H._shell([Color("b5a07a"), Color("bfab86"), Color("8f7a58"), Color("d9b98c"), Color("cfad80"), Color("7d6a50")], opt)
	H._rail(k, "k_soup", W.WOOD2)
	_walls(k, Color("97835f"), Color("c9b48c"), 0.5)
	_stal(k, 3.0)
	_lamps(k, [2.8, 10.6])
	_ferns(k, 6, 0.9, 3.0)
	k.push(Vector3(-3.2, 0, 7.4))                      # Suppentopf auf Lavasteinen
	for i in 9:
		var a := TAU * i / 9.0
		W.rock(k, Vector3(cos(a) * 1.05, 0.16, sin(a) * 1.05), Vector3(0.36, 0.28, 0.34), i, W.ROCK2, false)
	k.paint(W.LAVA, 0.4, 1.3).push(Vector3(0, 0.12, 0)).cyl(0.90, 0.16, 0.05, 18).pop()
	k.paint(Color("8a6a5c"), 0.25).push(Vector3(0, 0.45, 0)).lathe([Vector2(0.5, 0), Vector2(1.02, 0.25), Vector2(1.16, 0.75), Vector2(1.02, 1.15), Vector2(1.14, 1.24), Vector2(0.98, 1.24), Vector2(0.94, 1.05), Vector2(0, 1.05)], 26).pop()
	k.paint(Color("a8d85a"), 0.8, 0.3).push(Vector3(0, 1.52, 0)).cyl(0.96, 0.05, 0.0, 26).pop()
	for i in 6:
		L.leaf(k, Vector3(cos(i * 1.1) * 0.35, 1.58, sin(i * 1.1) * 0.35), i * 1.1, 0.55, 0.16, 0.35, -0.12, W.FERN, W.FERN2, 5, 0.3, 0.2)
	k.pop()
	k.paint(W.ROCK3, 0.2).push(Vector3(3.75, 0.92, 7.0)).rbox(Vector3(1.6, 0.24, 8.0), 0.10, 2).pop()          # Steintisch
	for i in 4:
		W.rock(k, Vector3(3.75, 0.36, 3.8 + i * 2.1), Vector3(0.55, 0.48, 0.50), i, [W.ROCK, W.ROCK2][i % 2], false)
	for i in 6:
		k.push(Vector3(3.65, 1.04, 3.6 + i * 1.3))
		if i % 2:
			k.paint(W.ROCK2, 0.2).lathe([Vector2(0.14, 0), Vector2(0.34, 0.17), Vector2(0.30, 0.17), Vector2(0, 0.08)], 16)
			k.paint(Color("a8d85a"), 0.7, 0.1).push(Vector3(0, 0.13, 0)).cyl(0.27, 0.03, 0.0, 14).pop()
		else:
			for q in 5:
				k.paint([K.RUST, K.SUN, K.LEAF, K.PLUM, K.ROSE][(q + i) % 5], 0.5).push(Vector3(0.20 * cos(q * 1.26), 0.14 + 0.02 * q, 0.20 * sin(q * 1.26))).ball(0.15, 9).pop()
		k.pop()
	o["room_k_soup"] = k
	# 6. Bernsteingrotte
	k = H._shell([Color("9a6a58"), Color("a57462"), Color("74493f"), Color("b98058"), Color("ad754e"), Color("6a4338")], opt)
	H._rail(k, "k_amber", M.GOLD)
	_walls(k, Color("7d4f42"), Color("b07a64"), 0.5)
	_stal(k, 5.0, Color("8a5a48"), Color("ffb040"))
	for i in 14:                                       # Bernsteinbrocken an den Wänden, in einigen steckt etwas
		var g := 1.0 if i % 2 else -1.0
		var p := Vector3(g * (3.9 + 0.35 * sin(i * 2.0)), 0.0, 1.2 + i * 0.90)
		var s := 0.55 + 0.42 * absf(sin(i * 1.6))
		for q in 3:
			var a := q * 2.1 + i
			k.paint([Color("ffb02e"), Color("ff9420"), Color("ffc85a")][(i + q) % 3], 0.95, 0.75).push(p + Vector3(cos(a) * 0.26 * s, 0, sin(a) * 0.26 * s), Vector3(16 * sin(a), i * 33, 16 * cos(a))).lathe([Vector2(0.30 * s, -0.1), Vector2(0.40 * s, 0.55 * s), Vector2(0.24 * s, (1.7 - 0.3 * q) * s), Vector2(0, (2.05 - 0.3 * q) * s)], 6).pop()
	for i in 6:
		var g := 1.0 if i % 2 else -1.0
		k.paint(Color("ffbe4a"), 0.95, 0.9).push(Vector3(g * 4.45, 2.6 + 0.5 * sin(i * 2.2), 2.4 + i * 1.9), Vector3(0, 0, 0)).sph(Vector3(0.16, 0.42, 0.36), 12, 8).pop()
		K.track(k.push(Vector3(g * 4.27, 2.6 + 0.5 * sin(i * 2.2), 2.4 + i * 1.9), Vector3(0, 0, g * 90)), Vector3.ZERO, 0.45, 90.0, Color("8a4a1c"))
		k.pop()
	o["room_k_amber"] = k
	# 7. Urzeitband
	k = H._shell([Color("c98a70"), Color("d3967c"), Color("9c5f50"), Color("e0b080"), Color("d4a272"), Color("8a5648")], opt)
	H._carpet(k, "k_band", K.TEAL, K.SUN, 1.8)
	H._rail(k, "k_band", M.GOLD)
	_walls(k, Color("b0705a"), Color("dc9e82"), 0.45)
	_stal(k, 6.0)
	_lamps(k, [2.8, 6.6, 10.6])
	k.paint(W.WOOD2, 0.12).push(Vector3(3.3, 0.20, 7.4)).rbox(Vector3(2.8, 0.40, 7.4), 0.12, 2).pop()          # Bühne
	for i in 9:
		k.paint([W.WOOD, W.WOOD2][i % 2], 0.12).push(Vector3(1.88, 0.20, 4.1 + i * 0.82)).rbox(Vector3(0.12, 0.36, 0.72), 0.04, 1).pop()
	k.push(Vector3(2.75, 0.40, 5.4), Vector3(0, -90, 0))      # Rippenxylophon
	for i in 8:
		K.bone(k, Vector3(-1.0 + i * 0.28, 0.72, -0.42 + 0.03 * i), Vector3(-1.0 + i * 0.28, 0.72, 0.42 - 0.03 * i), 0.062)
	for z: float in [-0.26, 0.26]:
		W.beam(k, Vector3(-1.15, 0.60, z), Vector3(1.15, 0.60, z), 0.05, W.WOOD, -1.0)
	for x: float in [-1.0, 1.0]:
		for z: float in [-0.26, 0.26]:
			W.beam(k, Vector3(x, 0.0, z), Vector3(x, 0.60, z), 0.05, W.WOOD, -1.0)
	k.pop()
	for e: Array in [[2.75, 7.4, 0.55, 0.75], [2.75, 8.35, 0.42, 0.62], [3.75, 7.9, 0.70, 0.95]]:      # Trommeln
		k.push(Vector3(e[0], 0.40, e[1]))
		k.paint(W.WOOD, 0.15).lathe([Vector2(float(e[2]) * 0.72, 0), Vector2(e[2], float(e[3]) * 0.5), Vector2(float(e[2]) * 0.86, e[3]), Vector2(0, e[3])], 16)
		k.paint(W.CREAM, 0.15).push(Vector3(0, e[3], 0)).cyl(float(e[2]) * 0.90, 0.05, 0.02, 18).pop()
		for i in 8:
			var a := TAU * i / 8.0
			k.paint(W.ROPE, 0.1).rod(Vector3(cos(a) * float(e[2]) * 0.90, float(e[3]) - 0.02, sin(a) * float(e[2]) * 0.90), Vector3(cos(a + 0.35) * float(e[2]) * 1.0, float(e[3]) * 0.45, sin(a + 0.35) * float(e[2]) * 1.0), 0.018, 4)
		k.pop()
	o["room_k_band"] = k


static func _perches(o: Dictionary) -> void:       ## hoch versteckte Schlüpflinge sitzen auf einem Felsvorsprung mit Nest
	for id: String in HouseRooms.LIST:
		if HouseRooms.LIST[id].kind != "fossil":
			continue
		for p: Vector3 in HouseRooms.LIST[id].peek:
			if p.y > 2.0:
				var k := o["room_" + id] as MeshKit
				W.rock(k, p + Vector3(signf(p.x) * 0.45, -0.80, 0), Vector3(0.95, 0.30, 0.60), p.z, W.ROCK, true)
				K.nest(k, p + Vector3(0, -0.60, 0), 0.52, 18)


# --- Umbauten: was bei Super und Mega dazukommt --------------------------------------------------------------------

## Pfahl mit Palmwedeln und Laterne
static func _torch(k: MeshKit, p: Vector3, h: float, s := 1.6) -> void:
	W.beam(k, p, p + Vector3(0, h, 0), 0.10, W.WOOD, 0.2)
	W.lantern(k, p + Vector3(0, h + 0.34, 0), s)
	W.fern(k, p + Vector3(0, h - 0.05, 0), 0.55, W.FERN, 7)


## Großer Bogen aus Rippen quer (in x) über der Bahn
static func _ribs(k: MeshKit, z: float, w: float, h: float, r := 0.20, c := K.BONE) -> void:
	D.rib(k, z, w, h, r, c)
	K.ell(k, Vector3(0, h, z), Vector3(r * 1.8, r * 1.5, r * 1.8), c, Vector3.ZERO, 11, 0.25)


static func _grow(o: Dictionary) -> void:
	var k := G._new(o, "trex_2")                       # Rexkinder schauen zu
	for e: Array in [[-2.2, 2.35, 0.75, 20.0, K.LEAF], [2.5, 2.35, 0.65, -28.0, K.SUN]]:
		k.push(Vector3(e[0], 0.08, e[1]), Vector3(0, e[3], 0), Vector3.ONE * float(e[2]))
		K.rex(k, e[4], 16.0)
		k.pop()
	for x: float in [-6.3, 6.4]:
		_torch(k, Vector3(x, 0.05, 3.55), 1.9)
	k = G._new(o, "trex_3")                            # Goldkrone und Flutlaternen
	k.push(Vector3(1.85, 5.0, -0.9), Vector3(0, 0, -6))
	k.paint(M.GOLD, 0.9, 0.2).lathe([Vector2(0.72, 0), Vector2(0.86, 0.46), Vector2(0.78, 0.46), Vector2(0.66, 0.06), Vector2(0, 0.06)], 26)
	for i in 8:
		var a := TAU * i / 8.0
		k.paint(M.GOLD, 0.9, 0.2).push(Vector3(cos(a) * 0.82, 0.40, sin(a) * 0.82)).lathe([Vector2(0.21, 0), Vector2(0, 0.56)], 7).pop()
		k.paint(K.COATS[i % 7], 0.9, 0.4).push(Vector3(cos(a + 0.4) * 0.82, 0.24, sin(a + 0.4) * 0.82)).ball(0.10, 8).pop()
	k.pop()
	_ribs(k, -4.95, 6.5, 8.0, 0.26)
	for i in 5:
		W.lantern(k, Vector3(-3.6 + i * 1.8, 6.95 + 0.42 * sin((i + 0.5) / 5.0 * PI), -4.95), 2.3)
	k = G._new(o, "dinos_2")
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		var p := Vector3(clampf(sin(a) * 4.5, -4.5, 4.5), 0.06, clampf(-1.0 + cos(a) * 4.0, -4.6, 2.5))
		if i % 2:
			_torch(k, p, 1.5, 1.5)
		else:
			K.nest(k, p, 0.50, 18)
			K.hatchling(k, p + Vector3(0, 0.10, 0), 0.72, K.COATS[i], true, K.COATS[(i + 3) % 7])
	k = G._new(o, "dinos_3")                           # Rippenkuppel mit Riesenei
	for z: float in [-4.4, 2.35]:
		_ribs(k, z, 4.55, 6.3, 0.18)
	k.paint(K.BONE, 0.25).tube([Vector3(0, 6.3, -4.4), Vector3(0, 7.1, -2.6), Vector3(0, 7.35, -1.0), Vector3(0, 7.1, 0.6), Vector3(0, 6.3, 2.35)], [0.14, 0.18, 0.20, 0.18, 0.14], 9)
	K.nest(k, Vector3(0, 7.40, -1.0), 0.85, 26)
	k.paint(M.GOLD, 0.9, 0.25).push(Vector3(0, 7.48, -1.0), Vector3.ZERO, Vector3.ONE * 1.5).lathe([Vector2(0, 0), Vector2(0.17, 0.015), Vector2(0.30, 0.11), Vector2(0.365, 0.28), Vector2(0.355, 0.46), Vector2(0.29, 0.68), Vector2(0.18, 0.87), Vector2(0, 1.0)], 22).pop()
	k = G._new(o, "pteros_2")                          # kleine Flugsaurier fliegen mit
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		var p := Vector3(5.2 * signf(sin(a)), 4.7 + 0.6 * (i % 2), -1.1 + 4.0 * signf(cos(a)))
		k.push(p, Vector3(-8, rad_to_deg(a) + 90, 14), Vector3.ONE * 1.05)
		K.ptero(k, [K.SKY, K.ROSE, K.SUN, K.LEAF][i])
		k.pop()
		k.paint(W.ROPE, 0.2).rod(Vector3(p.x, 0.05, p.z), p, 0.022, 4)
	k = G._new(o, "pteros_3")                          # Felsnadeln mit Nestern und Rippenbögen
	for i in 4:
		var x := 5.15 * (1.0 if i % 2 else -1.0)
		var z := -5.1 if i < 2 else 2.7
		var hh: float = [6.2, 5.4, 3.4, 3.9][i]
		for q in 6:
			K.boulder(k, Vector3(x + 0.10 * sin(q * 2.0 + i), hh * (q + 0.35) / 6.0, z + 0.10 * cos(q * 1.7 + i)), Vector3(0.66 - 0.05 * q, hh / 9.0, 0.62 - 0.05 * q), [W.ROCK, W.ROCK2, W.ROCK3][(q + i) % 3], q + i, Color(0, 0, 0, 0), 10)
		K.nest(k, Vector3(x, hh * 0.98, z), 0.66, 22)
		K.hatchling(k, Vector3(x, hh * 0.98 + 0.10, z), 0.85, K.COATS[i + 2], true, K.COATS[i])
	_ribs(k, -5.1, 4.9, 7.6, 0.20)
	k = G._new(o, "eggs_2")
	for i in 6:
		var a := TAU * i / 6.0
		var p := Vector3(clampf(sin(a) * 4.5, -4.5, 4.5), 0.06, clampf(-1.0 + cos(a) * 4.3, -4.6, 2.65))
		K.egg(k, p, 1.0, W.CREAM, K.COATS[i], Vector3(7 * sin(a * 2.0), 0, 7 * cos(a * 3.0)), 14)
	k = G._new(o, "eggs_3")                            # Eierbogen
	var arc := []
	for i in 17:
		var t := i / 16.0 * PI
		arc.push_back(Vector3(-cos(t) * 4.5, 0.1 + sin(t) * 5.8, -1.0))
	k.paint(W.WOOD2, 0.15).tube(arc, 0.17, 9)
	for i in range(1, 16):
		K.egg(k, (arc[i] as Vector3) + Vector3(0, -0.08, 0.16), 0.66, [W.CREAM, M.GOLD][int(i == 8)], K.COATS[i % 7], Vector3(0, 0, -90.0 + rad_to_deg(PI - i / 16.0 * PI)), 11)
		if i % 3 == 0:
			W.lantern(k, (arc[i] as Vector3) + Vector3(0, -0.45, -0.18), 1.2)
	k = G._new(o, "bronto_2")
	for e: Array in [[-4.6, 1.75, 0.60, 60.0, K.TEAL], [-2.9, 2.25, 0.48, 110.0, K.SUN]]:      # Langhalskinder gehen spazieren
		k.push(Vector3(e[0], 0.08, e[1]), Vector3(0, e[3], 0), Vector3.ONE * float(e[2]))
		K.longneck(k, e[4])
		k.pop()
	for x: float in [2.2, 5.4]:
		_torch(k, Vector3(x, 0.05, 1.2), 1.4)
	k = G._new(o, "bronto_3")                          # Urwaldriesen rundherum, Sattelturm auf dem Rücken
	for e: Array in [[-5.2, -4.2, 6.4], [0.6, -4.45, 7.4], [-5.3, 0.4, 4.6]]:
		W.beam(k, Vector3(e[0], 0.05, e[1]), Vector3(e[0], e[2], e[1]), 0.22, W.WOOD, 0.15)
		for q in 3:
			W.fern(k, Vector3(e[0], float(e[2]) - 0.1 + 0.22 * q, e[1]), 1.9 - 0.4 * q, [W.FERN, W.FERN2, W.FERN][q], 9)
	k.push(Vector3(-3.55, 3.15, -1.6))
	k.paint(K.PLUM, 0.15).sph(Vector3(1.05, 0.30, 0.95), 18, 7)
	for g: float in [-1.0, 1.0]:
		for z: float in [-0.55, 0.55]:
			K.bone(k, Vector3(g * 0.6, 0.2, z), Vector3(g * 0.6, 1.4, z), 0.07)
	W.skin_roof(k, Vector3(0, 1.45, 0), 1.9, 1.7, K.SUN)
	k.pop()
	k = G._new(o, "horns_2")
	for x: float in [-3.9, 3.9]:                       # Dreihornkinder
		k.push(Vector3(x, 0.10, 2.3), Vector3(0, -signf(x) * 35, 0), Vector3.ONE * 0.55)
		K.trice(k, [K.TEAL, K.PLUM][int(x > 0)], K.BELLY, K.SUN)
		k.pop()
	for x: float in [-4.6, 4.6]:
		_torch(k, Vector3(x, 0.05, 0.6), 1.9)
	k = G._new(o, "horns_3")                           # zwei Rippenbögen über der Schaukel
	for x: float in [-3.7, 3.7]:
		k.push(Vector3(x, 0, -1.0), Vector3(0, 90, 0))
		_ribs(k, 0.0, 2.35, 6.6, 0.21)
		k.pop()
	k.paint(W.ROPE, 0.2).tube([Vector3(-3.7, 6.6, -1.0), Vector3(-1.8, 6.15, -1.0), Vector3(0, 6.0, -1.0), Vector3(1.8, 6.15, -1.0), Vector3(3.7, 6.6, -1.0)], 0.05, 6)
	for i in 5:
		W.lantern(k, Vector3(-2.6 + i * 1.3, 5.70 + 0.06 * absf(i - 2.0) * absf(i - 2.0), -1.0), 1.9)
	k = G._new(o, "geysers_2")
	for i in 5:
		var p: Vector3 = [Vector3(-4.4, 0.06, -4.4), Vector3(4.4, 0.06, -4.4), Vector3(-4.4, 0.06, 2.1), Vector3(4.4, 0.06, 2.1), Vector3(0, 0.06, -5.0 + 0.35)][i]
		W.bowl(k, p, 1.5)
	k = G._new(o, "geysers_3")                         # Regenbogen über den Quellen, Sinterterrassen
	for q in 6:
		var arc2 := []
		for i in 21:
			var t := i / 20.0 * PI
			arc2.push_back(Vector3(-cos(t) * (4.65 - q * 0.19), 0.1 + sin(t) * (6.9 - q * 0.19), -4.35))
		k.paint([Color("ff7a6a"), Color("ffb04a"), Color("ffe066"), Color("8fd66a"), Color("66c4e8"), Color("a88ae0")][q], 0.3, 0.35).tube(arc2, 0.115, 7)
	for g: float in [-1.0, 1.0]:
		for q in 3:
			k.paint(Color("fff0d2").lerp(Color("f2a65a"), 0.25 * q), 0.3).push(Vector3(g * 4.3, 0.05, -4.2)).cyl(0.75 - 0.18 * q, 0.5 + 0.45 * q, 0.08, 16).pop()
	k = G._new(o, "lavaboat_2")
	for e: Array in [[4.0, 2.05, 0.9], [-3.6, 2.1, 0.8], [1.4, 0.5, 1.0]]:      # Lavabrunnen
		W.bowl(k, Vector3(e[0], 0.08, e[1]), float(e[2]) * 1.4)
	for x: float in [-6.6, 6.65]:
		_torch(k, Vector3(x, 0.05, 3.7), 1.9)
	k = G._new(o, "lavaboat_3")                        # zwei kleine Vulkane und Flugsaurier über dem Krater
	for e: Array in [[4.35, -3.3, 1.05, 2.4], [-5.0, -4.6, 1.3, 3.0]]:
		k.push(Vector3(e[0], 0.05, e[1]))
		W.volcano(k, e[2], e[3])
		k.pop()
	for i in 3:
		var a := TAU * i / 3.0
		var p := D.CRATER + Vector3(cos(a) * 2.3, 7.0 + 0.5 * i, sin(a) * 1.6 + 0.6)
		k.push(p, Vector3(0, -rad_to_deg(a), 16), Vector3.ONE * 0.95)
		K.ptero(k, [K.SKY, K.PLUM, K.SUN][i])
		k.pop()
	k = G._new(o, "raptors_2")
	for i in 7:                                        # Fähnchen an der Zielgeraden, zwei Fans
		var x := -4.2 + i * 1.4
		k.paint(K.BONE, 0.2).rod(Vector3(x, 0.05, 0.72), Vector3(x, 1.75, 0.72), 0.035, 6)
		k.paint(K.COATS[i], 0.2).push(Vector3(x, 1.40, 0.72)).prism(PackedVector2Array([Vector2(0, 0), Vector2(0.55, 0.16), Vector2(0, 0.34)]), 0.03).pop()
	k.push(Vector3(4.0, 0.08, -0.6), Vector3(0, 10, 0), Vector3.ONE * 0.75)
	K.trice(k, K.SUN)
	k.pop()
	k = G._new(o, "raptors_3")                         # Zieltor aus einem Riesenschädel
	for z: float in [0.72, 3.02]:
		for x: float in [-0.55, 0.55]:
			K.bone(k, Vector3(x, 0.05, z), Vector3(x * 0.8, 3.5, z), 0.16)
	W.beam(k, Vector3(0, 3.55, 0.30), Vector3(0, 3.55, 3.45), 0.20, W.WOOD2, 0.15)
	k.push(Vector3(0, 3.75, 1.87), Vector3(0, -90, 0))
	K.skull(k, Vector3.ZERO, 2.0)
	k.pop()
	for z: float in [0.95, 2.80]:
		W.lantern(k, Vector3(0, 3.05, z), 1.5)
	k = G._new(o, "fossil_2")
	for g: float in [-1.0, 1.0]:                       # Skelette halten Wache
		k.push(Vector3(g * 4.40, 0.10, 2.05), Vector3(0, -g * 18, 0), Vector3.ONE * 0.95)
		skeleton(k, K.BONE, 0.4)
		k.pop()
		_torch(k, Vector3(g * 3.55, 0.05, 2.15), 1.5, 1.5)
	k = G._new(o, "fossil_3")                          # goldene Hörner, Stirnplatte und Bernsteinkristalle
	for g: float in [-1.0, 1.0]:
		k.paint(M.GOLD, 0.9, 0.2).tube([Vector3(g * 0.85, 4.2, -1.6), Vector3(g * 1.55, 5.2, -1.3), Vector3(g * 1.75, 6.3, -0.7), Vector3(g * 1.45, 7.2, -0.1)], [0.36, 0.30, 0.19, 0.02], 13)
		for i in 5:
			var a := i * 1.3
			k.paint([Color("ffb02e"), Color("ffc85a")][i % 2], 0.95, 0.8).push(Vector3(g * (3.3 + 0.35 * cos(a)), 3.9, -2.7 + 0.4 * sin(a)), Vector3(14 * sin(a), i * 40, -14 * cos(a))).lathe([Vector2(0.18, -0.2), Vector2(0.26, 0.5), Vector2(0.16, 1.4 + 0.3 * (i % 3)), Vector2(0, 1.7 + 0.3 * (i % 3))], 6).pop()
