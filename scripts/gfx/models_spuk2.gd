class_name ModelsSpuk2
extends RefCounted
## Halloweenland, zweiter Teil: das Hexenhaus mit sieben Zimmern und die Umbauten der zehn Bahnen für Super und Mega.

const M := preload("res://scripts/gfx/models.gd")
const W := preload("res://scripts/gfx/dress_spuk.gd")
const K := preload("res://scripts/gfx/spuk_kit.gd")
const S := preload("res://scripts/gfx/models_spuk.gd")
const H := preload("res://scripts/gfx/models_house.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const MINT := Color("cdebb4")


static func add(o: Dictionary) -> void:
	_outside(o)
	_people(o)
	K.fine = 0.7
	_rooms(o)
	_perches(o)
	K.fine = 1.0
	_grow(o)


# --- Hexe Wirbelina --------------------------------------------------------------------------------------------------

## Freundliche Hexe, etwa 2 hoch ohne Hut, schaut nach +z. kind 0: winkt, 1: Kochlöffel, 2: Nadel und Hut, 3: Nachthemd
static func witch(k: MeshKit, kind := 0, c := K.PLUM) -> void:
	k.paint(c, 0.25).lathe([Vector2(0, 0.02), Vector2(0.60, 0.04), Vector2(0.62, 0.14), Vector2(0.44, 0.62), Vector2(0.30, 1.02), Vector2(0.17, 1.16), Vector2(0, 1.18)], 22)
	for i in 7:                                      # bunte Flicken am Saum
		var a := TAU * i / 7.0 + 0.2
		k.paint([K.ORANGE, K.SLIME, K.PINK, K.GOLD][i % 4], 0.2).push(Vector3(sin(a) * 0.565, 0.28, cos(a) * 0.565), Vector3(-22, rad_to_deg(a), 8 * sin(i * 2.0))).rbox(Vector3(0.20, 0.20, 0.03), 0.012, 1).pop()
	k.paint(K.ORANGE, 0.3).push(Vector3(0, 0.74, 0)).torus(0.40, 0.045, 24, 6).pop()
	for g: float in [-1.0, 1.0]:                     # Stiefel mit Ringelstrumpf
		K.ell(k, Vector3(g * 0.20, 0.07, 0.60), Vector3(0.13, 0.09, 0.22), W.DARK, Vector3.ZERO, 11)
	k.paint(MINT, 0.3).push(Vector3(0, 1.46, 0.02)).sph(Vector3(0.40, 0.37, 0.37), 24, 15).pop()
	for g: float in [-1.0, 1.0]:                     # rote Zöpfe
		K.ell(k, Vector3(g * 0.30, 1.60, -0.10), Vector3(0.20, 0.24, 0.26), K.ORANGE, Vector3.ZERO, 13)
		for q in 3:
			K.ell(k, Vector3(g * (0.46 + 0.05 * q), 1.36 - 0.17 * q, 0.02), Vector3(0.115, 0.12, 0.115), K.ORANGE.darkened(0.05 * q), Vector3.ZERO, 11)
		K.ell(k, Vector3(g * 0.58, 0.93, 0.02), Vector3(0.09, 0.05, 0.09), K.SLIME, Vector3.ZERO, 9)
	K.ell(k, Vector3(0, 1.68, 0.17), Vector3(0.29, 0.13, 0.20), K.ORANGE, Vector3(16, 0, 0), 14)
	K.eyes(k, Vector3(0.145, 1.50, 0.345), 0.105)
	K.cheeks(k, Vector3(0.265, 1.36, 0.30), 0.065)
	k.paint(MINT.darkened(0.08), 0.3)
	K.hose(k, [Vector3(0, 1.45, 0.36), Vector3(0, 1.43, 0.50), Vector3(0.015, 1.385, 0.57)], [0.062, 0.048, 0.025], 8)
	M.smile(k, Vector3(0, 1.315, 0.345), 0.115, 0.018, 0.045)
	if kind == 3:                                    # Schlafmütze
		k.paint(K.PINK, 0.15)
		K.hose(k, [Vector3(0, 1.72, -0.02), Vector3(0.10, 2.02, -0.05), Vector3(0.36, 2.10, -0.02), Vector3(0.52, 1.84, 0.05)], [0.34, 0.20, 0.10, 0.03], 14)
		K.ell(k, Vector3(0.53, 1.78, 0.06), Vector3(0.09, 0.09, 0.09), K.CREAM)
	else:
		K.hat(k, Vector3(0, 1.72, -0.05), 0.34, c, K.ORANGE, 1.0, Vector3(-8, 0, -6))
	var up := [Vector3(0.72, 1.52, 0.18), Vector3(0.52, 0.98, 0.48), Vector3(0.40, 1.00, 0.52), Vector3(0.62, 1.30, 0.30)][kind] as Vector3
	for g: float in [-1.0, 1.0]:
		var e := up if g > 0.0 else [Vector3(-0.60, 0.78, 0.22), Vector3(-0.40, 0.90, 0.46), Vector3(-0.36, 0.94, 0.52), Vector3(-0.62, 1.30, 0.30)][kind] as Vector3
		k.paint(c.lightened(0.06), 0.25)
		K.hose(k, [Vector3(g * 0.20, 1.06, 0.02), Vector3(g * 0.44, 1.02, 0.10).lerp(e, 0.25), e], [0.105, 0.12, 0.15], 11)
		K.ell(k, e + (e - Vector3(g * 0.3, 1.05, 0.1)).normalized() * 0.12, Vector3(0.095, 0.095, 0.095), MINT, Vector3.ZERO, 11)
	match kind:
		1: k.paint(W.WOOD2, 0.2).rod(Vector3(0.10, 0.60, 0.78), Vector3(0.60, 1.42, 0.50), 0.035, 7).push(Vector3(0.05, 0.52, 0.82)).sph(Vector3(0.12, 0.05, 0.12), 11, 6).pop()
		2: K.hat(k, Vector3(0, 0.94, 0.62), 0.20, K.TEAL, K.PINK)


# --- draußen ------------------------------------------------------------------------------------------------------------

static func _outside(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 4, M.LILAC, M.SUN)
	S.floor_(k, 5, 4)
	k.push(Vector3(0, 0, -1.0))
	W.wall(k, Vector3(0, 1.35, -1.80), 8.6, 2.7, 1.7, 0.34, W.WOOD3)                       # Erdgeschoss
	W.wall(k, Vector3(-1.1, 3.35, -1.85), 4.4, 1.5, 1.6, 0.30, W.WOOD)                    # oben, schief
	k.push(Vector3(0, 2.72, -1.75), Vector3(0, 0, 3))
	W.patch_roof(k, Vector3(2.75, 0.45, 0), 3.9, 2.6, K.ORANGE, K.RUSTY)
	k.pop()
	k.push(Vector3(-1.1, 4.05, -1.8), Vector3(0, 0, -5))                                      # Hutdach
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 0.82, 0.62))
	K.hat(k, Vector3.ZERO, 1.95, K.NIGHT, K.ORANGE, 1.0)
	k.pop().pop()
	for x: float in [-4.25, 4.25, -2.15, 2.15]:
		W.beam(k, Vector3(x, 0.05, -0.92), Vector3(x * 0.985, 2.75, -0.94), 0.12, W.WOOD2)
	W.beam(k, Vector3(-4.4, 2.72, -0.90), Vector3(4.4, 2.64, -0.90), 0.13, W.WOOD2)
	for g: float in [-1.0, 1.0]:                       # Eingang und Ausgang: runde Tore
		k.push(Vector3(g * 3.45, 0, -0.62))
		var arch := PackedVector2Array([Vector2(-0.98, 0)])
		var rim := [Vector3(-1.08, 0.02, 0.34)]
		for i in 13:
			var a := PI - PI * i / 12.0
			arch.push_back(Vector2(cos(a) * 0.98, 1.45 + sin(a) * 0.92))
			rim.push_back(Vector3(cos(a) * 1.08, 1.45 + sin(a) * 1.02, 0.34))
		arch.push_back(Vector2(0.98, 0))
		rim.push_back(Vector3(1.08, 0.02, 0.34))
		k.paint(Color("4b3a72"), 0.0).push(Vector3(0, 0, 0.02)).prism(arch, 0.60).pop()
		k.paint(W.WOOD2, 0.1).tube(rim, 0.13, 9, false)
		K.pumpkin(k, Vector3(0, 2.42, 0.40), 0.40, K.ORANGE, 1 if g < 0.0 else 2)
		W.lantern(k, Vector3(g * 1.40, 2.05, 0.55), 1.4, 2)
		k.pop()
	# In der Mitte: großes Katzengesicht als Fensterfront, davor winkt Wirbelina
	K.cat_head(k, Vector3(-1.1, 3.30, -0.95), 1.55, K.INK)
	for x: float in [-1.35, 1.35]:
		W.window(k, Vector3(x, 1.75, -0.92), 0.0, 1.25, 5.0 * signf(x))
	k.push(Vector3(0, 0.10, -0.22), Vector3.ZERO, Vector3.ONE * 0.92)
	witch(k, 0)
	k.pop()
	K.cauldron(k, Vector3(1.05, 0.10, -0.10), 0.46)
	K.cat(k, Vector3(-1.05, 0.10, 0.0), 0.78, K.INK, 0, 18.0)
	K.broom(k, Vector3(2.05, 1.95, -0.62), Vector3(1.75, 0.20, -0.50), 0.05)
	k.paint(W.STONE, 0.1)                              # krummer Schornstein mit Rauchkringeln
	K.hose(k, [Vector3(3.2, 3.0, -2.2), Vector3(3.35, 3.9, -2.2), Vector3(3.15, 4.7, -2.2)], [0.36, 0.32, 0.36], 10)
	for i in 3:
		K.ell(k, Vector3(3.25 + 0.28 * i, 5.05 + 0.42 * i, -2.2), Vector3.ONE * (0.24 + 0.08 * i), K.SLIME.lerp(K.CREAM, 0.5), Vector3.ZERO, 11, 0.2, 0.2)
	K.owl(k, Vector3(1.9, 3.25, -1.2), 0.62, Color("a8744c"), 12.0)
	K.web(k, Vector3(4.05, 2.35, -0.78), 0.48, Vector3.ZERO)
	var track := []
	for i in 49:
		track.push_back(ModelsMore.ghost_point(i / 48.0) + Vector3.UP * 0.1)
	k.paint(K.SLIME.darkened(0.15), 0.4).tube(track, 0.06, 6, false)
	k.pop()
	o["witchhouse_base"] = k
	k = MeshKit.new()                                  # Wagen: Kessel auf Rädern mit Polstern
	for z: float in [-0.46, 0.50]:
		for g: float in [-1.0, 1.0]:
			k.paint(K.GOLD, 0.6).push(Vector3(g * 0.56, 0.06, z), Vector3(0, 0, 90)).torus(0.20, 0.045, 16, 6).pop()
			k.paint(W.DARK, 0.4).push(Vector3(g * 0.56, 0.06, z)).ball(0.075, 8).pop()
	k.push(Vector3(0, 0, 0), Vector3.ZERO, Vector3(0.68, 1, 0.84))
	k.paint(Color("8a80bc"), 0.55).lathe([Vector2(0, 0.0), Vector2(0.66, 0.02), Vector2(0.94, 0.22), Vector2(0.98, 0.46), Vector2(0.90, 0.58), Vector2(1.0, 0.63), Vector2(0.98, 0.71), Vector2(0.86, 0.70), Vector2(0.84, 0.42), Vector2(0, 0.24)], 26)
	k.pop()
	k.paint(K.ORANGE, 0.2).push(Vector3(0, 0.33, -0.10)).rbox(Vector3(0.96, 0.12, 0.62), 0.05, 2).pop()
	k.push(Vector3(0, 0.72, -0.56), Vector3(-10, 0, 0)).rbox(Vector3(0.98, 0.66, 0.14), 0.07, 2).pop()
	k.paint(K.GOLD, 0.7).rod(Vector3(-0.50, 0.70, 0.36), Vector3(0.50, 0.70, 0.36), 0.032, 7)
	K.pumpkin(k, Vector3(0, 0.12, 0.84), 0.24, K.GOLD, 1, 0.0, true, 20)
	o["witchhouse_cart"] = k


# --- Bewohner -------------------------------------------------------------------------------------------------------------

static func _people(o: Dictionary) -> void:
	var n := func(id: String) -> MeshKit:
		var k0 := MeshKit.new()
		o["wit_" + id] = k0
		return k0
	for i in 4:
		witch(n.call("witch%d" % i), i, [K.PLUM, K.PLUM, K.PLUM, K.LILAC][i])
	K.cat(n.call("cat"), Vector3.ZERO, 1.25, K.INK, 0)
	K.ghost(n.call("ghost"), Vector3.ZERO, 1.35, K.CREAM, 1)
	var k: MeshKit = n.call("sleepy")                  # Gespenst mit Schlafmütze
	K.ghost(k, Vector3.ZERO, 1.2, K.LILAC.lerp(K.CREAM, 0.6), 2)
	k.paint(K.TEAL, 0.15)
	K.hose(k, [Vector3(0, 1.46, 0), Vector3(0.14, 1.78, 0), Vector3(0.42, 1.80, 0.05), Vector3(0.52, 1.52, 0.08)], [0.26, 0.16, 0.08, 0.025], 12)
	K.ell(k, Vector3(0.53, 1.46, 0.09), Vector3(0.08, 0.08, 0.08), K.CREAM)
	K.spider(n.call("spinni"), Vector3.ZERO, 1.7, K.PLUM, 0.85, true)
	K.bat(n.call("bat"), Vector3.ZERO, 1.0, K.PLUM, true)
	for i in 3:
		K.hat(n.call("hat%d" % i), Vector3.ZERO, 0.34, [K.NIGHT, K.TEAL, K.PINK][i], [K.ORANGE, K.PINK, K.GOLD][i])
	k = n.call("broom")
	K.broom(k, Vector3(0, 0, 0.85), Vector3(0, -0.05, -0.85), 0.055)
	for i in 3:
		K.pumpkin(n.call("pump%d" % i), Vector3.ZERO, 0.52, [K.ORANGE, K.GOLD, K.RUSTY][i], i + 1)
	k = n.call("pillow")
	k.paint(K.PINK, 0.1).rbox(Vector3(0.62, 0.22, 0.44), 0.11, 3)
	k.paint(K.CREAM, 0.1).push(Vector3(0, 0.0, 0), Vector3(0, 90, 0)).torus(0.02, 0.012, 6, 4).pop()
	k = n.call("bubble")
	k.paint(K.SLIME.lightened(0.15), 0.9, 0.35).ball(0.20, 12)
	k = n.call("sock")                                 # achter Ringelstrumpf
	for q in 7:
		k.paint([K.ORANGE, K.PLUM][q % 2], 0.05).push(Vector3(0, -0.24 * q, 0)).cyl(0.27, 0.245, 0.03, 15).pop()
	K.ell(k, Vector3(0, -1.62, 0.16), Vector3(0.28, 0.24, 0.46), K.ORANGE)
	k = n.call("candy")
	K.candy(k, Vector3.ZERO, 0.24, K.PINK)
	for gold in 2:                                     # versteckte Kätzchen, gucken aus einem kleinen Kürbis
		k = n.call("peek%d" % gold)
		var c := K.INK if gold == 0 else Color("f0b429")
		K.cat_head(k, Vector3(0, 0.05, 0.05), 1.0, c, K.GOLD if gold == 0 else K.TEAL)
		for q in 9:
			var a := TAU * q / 9.0
			k.paint(K.ORANGE if q % 2 else K.ORANGE.darkened(0.10), 0.4)
			K.hose(k, [Vector3(sin(a) * 0.20, -0.62, cos(a) * 0.20), Vector3(sin(a) * 0.46, -0.48, cos(a) * 0.46), Vector3(sin(a) * 0.46, -0.24, cos(a) * 0.46), Vector3(sin(a) * 0.36, -0.14, cos(a) * 0.36)], [0.08, 0.15, 0.14, 0.05], 6, 2)
		if gold:
			for i in 4:
				k.paint(Color("fff0b0"), 0.6, 1.4).push(Vector3(cos(i * TAU / 4 + 0.7) * 0.66, 0.15 + sin(i * TAU / 4 + 0.7) * 0.50, 0)).prism(MeshKit.star(4, 0.09, 0.032), 0.03).pop()


# --- Zimmer -----------------------------------------------------------------------------------------------------------------

## Krummes Holzhaus: schiefe Balken, Fenster in den Mondgarten, Laternen, Spinnweben in den Ecken
static func _dressup(k: MeshKit, seed_: float, wood := W.WOOD2) -> void:
	for g: float in [-1.0, 1.0]:
		for i in 5:
			var z := 0.9 + i * 3.05
			W.beam(k, Vector3(g * 4.80, 0, z), Vector3(g * (4.62 - 0.12 * sin(i * 2.0 + seed_)), 4.95, z + 0.35 * sin(i * 1.7 + seed_)), 0.15, wood)
			if i < 4 and (i + int(seed_) + int(g > 0.0)) % 2 == 0:
				k.push(Vector3(g * 4.74, 2.95, z + 1.55), Vector3(0, -g * 90, 0))
				W.window(k, Vector3.ZERO, 0.0, 1.35, 6.0 * sin(i + seed_))
				k.pop()
		W.beam(k, Vector3(g * 4.66, 4.72, 0.2), Vector3(g * 4.66, 4.62, 13.8), 0.13, wood)
		H._web(k, Vector3(g * 4.6, 4.55, 0.42), Vector3(0, 0, 180.0 if g > 0.0 else -90.0), 1.15)
	for i in 4:                                        # hängende Kürbislaternen
		var p := Vector3(2.7 * sin(i * 2.4 + seed_), 4.15 + 0.12 * sin(i * 3.0), 2.4 + i * 3.1)
		k.paint(W.DARK, 0.3).rod(p + Vector3(0, 0.35, 0), Vector3(p.x, 4.95, p.z), 0.02, 4)
		K.pumpkin(k, p - Vector3(0, 0.1, 0), 0.32, [K.ORANGE, K.GOLD, K.RUSTY][i % 3], 1 + i % 4, 180.0)


## Regalbrett mit Winkeln an der Wand, b: Tiefe der Dinge
static func _board(k: MeshKit, g: float, y: float, z0: float, z1: float) -> void:
	k.paint(W.WOOD, 0.1).push(Vector3(g * 4.30, y, (z0 + z1) * 0.5), Vector3(sin(y * 3.0) * 1.2, 0, 0)).rbox(Vector3(0.78, 0.10, z1 - z0), 0.03, 1).pop()
	for z: float in [z0 + 0.3, z1 - 0.3]:
		W.beam(k, Vector3(g * 4.68, y - 0.45, z), Vector3(g * 4.05, y - 0.06, z), 0.05, W.WOOD2)


static func _jar(k: MeshKit, p: Vector3, r: float, c: Color, n: int) -> void:
	k.paint(c, 0.9, 0.18).push(p).lathe([Vector2(0, 0), Vector2(r * 0.8, 0.01), Vector2(r, r * 0.6), Vector2(r * 0.8, r * 1.5), Vector2(r * 0.42, r * 1.9), Vector2(r * 0.42, r * 2.3), Vector2(0, r * 2.3)], 12).pop()
	k.paint([W.WOOD2, K.ORANGE, K.CREAM][n % 3], 0.2).push(p + Vector3(0, r * 2.25, 0)).cyl(r * 0.48, r * 0.4, 0.02, 9).pop()


static func _room(o: Dictionary, id: String, wall: Color, rug: Color, seed_: float) -> MeshKit:
	var k := H._shell([wall, wall.lightened(0.07), W.WOOD, Color("c8a6d8"), Color("b893cb"), W.WOOD2], {"frame": K.ORANGE, "sky": true})
	H._carpet(k, id, rug, K.GOLD, 1.7)
	H._rail(k, id, K.SLIME.darkened(0.12))
	_dressup(k, seed_)
	o["room_" + id] = k
	return k


static func _table(k: MeshKit, p: Vector3, w: float, d: float, h := 0.95) -> void:
	k.paint(W.WOOD3, 0.12).push(p + Vector3(0, h, 0)).rbox(Vector3(w, 0.13, d), 0.05, 1).pop()
	for x: float in [-0.42, 0.42]:
		for z: float in [-0.42, 0.42]:
			W.beam(k, p + Vector3(x * w * 1.05, 0, z * d), p + Vector3(x * w * 0.95, h - 0.04, z * d * 0.95), 0.07, W.WOOD2)


static func _rooms(o: Dictionary) -> void:
	# 1. Hutwerkstatt
	var k := _room(o, "h_hats", Color("d8b4e0"), K.PLUM, 0.0)
	for g: float in [-1.0, 1.0]:
		for r in 2:
			var y := 1.45 + r * 1.35
			_board(k, g, y, 7.4 if g > 0.0 else 1.2, 12.8 if g > 0.0 else 6.4)
			for i in 5:
				K.hat(k, Vector3(g * 4.22, y + 0.06, (7.9 if g > 0.0 else 1.7) + i * 1.08), 0.33 + 0.05 * sin(i * 2.0 + r), K.COATS[(i + r * 2 + int(g > 0.0)) % 7], K.COATS[(i * 3 + 2 + r) % 7], 1.0, Vector3(0, 0, 8 * sin(i * 3.0)))
	_table(k, Vector3(3.15, 0, 4.7), 1.5, 2.6)
	for i in 3:                                        # Stoffballen, Garn, Schere
		k.paint(K.COATS[i], 0.05).push(Vector3(3.5, 1.16, 3.8 + i * 0.42), Vector3(0, 0, 90)).push(Vector3(0, -0.5, 0)).cyl(0.16, 1.0, 0.03, 13).pop().pop()
	K.hat(k, Vector3(2.75, 1.02, 5.4), 0.42, K.GOLD, K.PLUM)
	k.push(Vector3(-3.4, 0, 9.6))                      # Riesenhut, aus dem eine Katze schaut
	K.hat(k, Vector3(0, 0.02, 0), 1.15, K.NIGHT, K.ORANGE)
	k.pop()
	for i in 14:                                       # Knöpfe am Boden
		k.paint(K.COATS[i % 7], 0.6).push(Vector3(3.2 * sin(i * 2.4), 0.03, 1.4 + i * 0.85)).cyl(0.13, 0.04, 0.015, 11).pop()
	# 2. Besengarage
	k = _room(o, "h_brooms", Color("b9c0ea"), K.TEAL.darkened(0.15), 1.0)
	for i in 5:                                        # Parkplätze links mit schrägen Besen
		var z := 1.7 + i * 1.25
		k.paint(K.GOLD, 0.1).push(Vector3(-3.4, 0.012, z - 0.62)).rbox(Vector3(2.1, 0.012, 0.09), 0.005, 1).pop()
		K.broom(k, Vector3(-3.9, 2.35, z), Vector3(-3.35, 0.18, z), 0.06, W.WOOD2, K.COATS[(i * 2 + 1) % 7])
		k.paint(K.CREAM, 0.2).push(Vector3(-4.66, 2.75, z), Vector3(0, 90, 0)).rbox(Vector3(0.46, 0.46, 0.06), 0.10, 2).pop()
		for q in i + 1:
			K.ell(k, Vector3(-4.61, 2.84 - 0.16 * (q / 3), z + 0.13 - 0.13 * (q % 3)), Vector3(0.03, 0.045, 0.045), K.PLUM, Vector3.ZERO, 7)
	k.push(Vector3(3.35, 0, 4.4), Vector3(0, -90, 0))  # Tankstelle für Sternenstaub
	k.paint(K.ORANGE, 0.5).push(Vector3(0, 0.95, 0)).rbox(Vector3(1.0, 1.9, 0.7), 0.16, 3).pop()
	k.paint(K.CREAM, 0.3).push(Vector3(0, 1.35, 0.34)).rbox(Vector3(0.72, 0.62, 0.08), 0.06, 2).pop()
	K.eyes(k, Vector3(0.17, 1.42, 0.38), 0.10)
	M.smile(k, Vector3(0, 1.22, 0.39), 0.13, 0.02, 0.05)
	k.paint(Color("fff0a0"), 0.6, 1.3).push(Vector3(0, 2.32, 0), Vector3(90, 0, 0)).push(Vector3.ZERO, Vector3(-90, 0, 0)).prism(MeshKit.star(5, 0.42, 0.18), 0.12).pop().pop()
	k.paint(K.SLIME, 0.7, 0.3)
	K.hose(k, [Vector3(0.50, 1.5, 0.1), Vector3(1.0, 1.0, 0.3), Vector3(0.9, 0.35, 0.6), Vector3(1.4, 0.55, 0.9)], 0.05, 7)
	k.pop()
	k.push(Vector3(3.1, 0, 9.4))                       # Hebebühne mit Werkzeug
	k.paint(W.DARK, 0.5).cyl(0.9, 0.16, 0.05, 20).push(Vector3(0, 0.16, 0)).cyl(0.16, 0.85, 0.03, 12).pop()
	k.paint(K.TEAL, 0.5).push(Vector3(0, 1.05, 0)).rbox(Vector3(0.7, 0.14, 1.5), 0.05, 1).pop()
	K.broom(k, Vector3(0, 1.32, 0.95), Vector3(0, 1.22, -0.95), 0.07, W.WOOD2, K.PINK)
	k.pop()
	for i in 6:                                        # gestapelte Reisig-Ersatzteile
		k.paint(Color("e0a94e").darkened(0.06 * (i % 3)), 0.1).push(Vector3(-3.5 + 0.5 * (i % 3), 0.26 + 0.42 * (i / 3), 11.6 + 0.12 * i), Vector3(90, 0, 0)).lathe([Vector2(0.10, -0.55), Vector2(0.26, 0.1), Vector2(0.22, 0.55), Vector2(0, 0.55)], 10).pop()
	# 3. Süßigkeitenkeller
	k = _room(o, "h_sweets", Color("f7bcd2"), K.PINK, 2.0)
	for e: Array in [[-3.45, 4.6, 1.5], [3.45, 7.2, 1.6], [-3.4, 10.4, 1.45]]:         # Bonbonberge
		k.paint(K.PINK.lightened(0.25), 0.3).push(Vector3(e[0], 0, e[1])).sph(Vector3(1.15, float(e[2]) * 0.78, 1.35), 18, 9).pop()
		for i in 34:
			var a := i * 2.4
			var h := sqrt((i + 0.5) / 34.0)
			var q := Vector3(cos(a) * h * 1.15, float(e[2]) * 0.80 * sqrt(maxf(0.0, 1.0 - h * h)) + 0.08, sin(a) * h * 1.35)
			if i % 4 == 0:
				K.candy(k, Vector3(e[0], 0, e[1]) + q, 0.17, K.COATS[i % 7], Vector3(i * 30, i * 50, i * 20))
			else:
				K.ell(k, Vector3(e[0], 0, e[1]) + q, Vector3(0.17, 0.15, 0.17), K.COATS[(i * 3) % 7], Vector3.ZERO, 8, 0.8)
	for i in 7:
		K.lolly(k, Vector3((3.9 if i % 2 else -4.0) + 0.3 * sin(i * 2.0), 0, 1.6 + i * 1.75), 1.5 + 0.35 * sin(i * 1.7), 0.42, K.COATS[i], K.CREAM, Vector3(0, 0, 9 * sin(i * 2.0)))
	for i in 5:
		K.corn(k, Vector3(3.5 + 0.3 * sin(i * 3.0), 0, 10.2 + i * 0.55), 0.55 + 0.15 * (i % 2))
	k.paint(Color("8a5a44"), 0.8)                      # Schokobrunnen
	k.push(Vector3(3.3, 0, 3.6)).lathe([Vector2(0, 0), Vector2(0.95, 0.02), Vector2(1.0, 0.45), Vector2(0.86, 0.45), Vector2(0.80, 0.30), Vector2(0.24, 0.30), Vector2(0.20, 1.0), Vector2(0.62, 1.12), Vector2(0.55, 1.20), Vector2(0.14, 1.20), Vector2(0.12, 1.7), Vector2(0.34, 1.80), Vector2(0, 1.95)], 22).pop()
	# 4. Strickstube
	k = _room(o, "h_knit", Color("bfe0c8"), K.ORANGE, 3.0)
	for i in 9:                                        # Wollknäuel
		var c: Color = K.COATS[(i * 2) % 7]
		var r := 0.34 + 0.16 * absf(sin(i * 1.9))
		var p := Vector3((3.4 if i % 2 else -3.5) + 0.55 * sin(i * 2.7), r, 1.9 + i * 1.3)
		k.paint(c, 0.1).push(p).ball(r, 15).pop()
		for q in 4:
			k.paint(c.darkened(0.12), 0.1).push(p, Vector3(q * 45, q * 62 + i * 20, 0)).torus(r * 0.96, 0.03, 18, 4).pop()
	k.paint(K.CREAM, 0.1).rod(Vector3(-4.3, 3.95, 1.0), Vector3(-4.3, 3.80, 13.0), 0.025, 4)         # Wäscheleine
	k.push(Vector3(3.3, 0, 8.2), Vector3(0, -70, 0))   # Schaukelstuhl
	for g: float in [-1.0, 1.0]:
		k.paint(W.WOOD2, 0.1).tube([Vector3(g * 0.55, 0.28, -1.0), Vector3(g * 0.55, 0.06, -0.3), Vector3(g * 0.55, 0.06, 0.4), Vector3(g * 0.55, 0.25, 1.0)], 0.06, 6)
		k.rod(Vector3(g * 0.55, 0.1, -0.4), Vector3(g * 0.55, 1.9, -0.75), 0.055, 6).rod(Vector3(g * 0.55, 0.1, 0.45), Vector3(g * 0.55, 1.15, 0.40), 0.05, 6).rod(Vector3(g * 0.55, 1.12, -0.62), Vector3(g * 0.55, 1.15, 0.45), 0.055, 6)
	k.paint(K.PLUM, 0.1).push(Vector3(0, 0.68, -0.05)).rbox(Vector3(1.05, 0.18, 1.0), 0.07, 2).pop().push(Vector3(0, 1.35, -0.62), Vector3(-11, 0, 0)).rbox(Vector3(1.05, 1.2, 0.16), 0.07, 2).pop()
	k.pop()
	K.web(k, Vector3(0, 3.7, 13.0), 1.6, Vector3(0, 180, 0), 10)
	# 5. Kürbiswerkstatt
	k = _room(o, "h_pump", Color("f5c896"), Color("7fb04a"), 4.0)
	for g: float in [-1.0, 1.0]:
		for r in 2:
			var y := 1.30 + r * 1.30
			_board(k, g, y, 1.2 if g > 0.0 else 7.2, 6.4 if g > 0.0 else 12.8)
			for i in 5:
				K.pumpkin(k, Vector3(g * 4.15, y + 0.05, (1.75 if g > 0.0 else 7.75) + i * 1.05), 0.34, [K.ORANGE, K.GOLD, K.RUSTY, K.CREAM][(i + r) % 4], 1 + (i + r) % 4, -g * 90.0)
	_table(k, Vector3(-3.2, 0, 4.4), 1.6, 2.9)
	K.pumpkin(k, Vector3(-3.3, 1.02, 3.7), 0.52, K.ORANGE, 0, 90.0)
	K.pumpkin(k, Vector3(-3.2, 1.02, 5.1), 0.48, K.GOLD, 2, 100.0)
	for i in 5:
		K.ell(k, Vector3(-2.7 + 0.2 * sin(i * 3.0), 1.04, 4.0 + 0.24 * i), Vector3(0.05, 0.02, 0.08), K.CREAM, Vector3(0, i * 50, 0), 6)
	K.pumpkin(k, Vector3(3.45, 0, 9.8), 1.45, K.ORANGE, 4, -112.0, true, 44)                   # Meisterstück
	W.beam(k, Vector3(2.4, 0, 11.6), Vector3(3.3, 3.2, 11.1), 0.07, W.WOOD2)                 # Leiter
	W.beam(k, Vector3(2.9, 0, 12.1), Vector3(3.8, 3.2, 11.6), 0.07, W.WOOD2)
	for i in 6:
		W.beam(k, Vector3(2.4 + 0.15 * (i + 0.7), 0.53 * (i + 0.7), 11.6 - 0.083 * (i + 0.7)), Vector3(2.9 + 0.15 * (i + 0.7), 0.53 * (i + 0.7), 12.1 - 0.083 * (i + 0.7)), 0.045, W.WOOD)
	# 6. Pyjamaparty
	k = _room(o, "h_party", Color("a9b4f0"), K.LILAC, 5.0)
	for e: Array in [[-3.3, 4.2, K.PINK, 90.0], [3.3, 5.6, K.TEAL, -90.0], [-3.3, 9.8, K.ORANGE, 90.0]]:      # Betten
		k.push(Vector3(e[0], 0, e[1]), Vector3(0, float(e[3]), 0))
		k.paint(W.WOOD, 0.12).push(Vector3(0, 0.38, 0)).rbox(Vector3(1.7, 0.32, 2.5), 0.08, 2).pop()
		k.push(Vector3(0, 0.95, -1.22)).rbox(Vector3(1.8, 1.5, 0.16), 0.14, 2).pop()
		k.paint(K.CREAM, 0.08).push(Vector3(0, 0.62, 0)).rbox(Vector3(1.6, 0.26, 2.35), 0.10, 2).pop()
		k.paint(e[2], 0.08).push(Vector3(0, 0.76, 0.38)).rbox(Vector3(1.68, 0.22, 1.65), 0.10, 3).pop()
		for i in 6:
			k.paint(K.GOLD, 0.3).push(Vector3(-0.5 + 0.5 * (i % 3), 0.88, 0.05 + 0.65 * (i / 3)), Vector3(-90, 0, i * 20)).prism(MeshKit.star(5, 0.13, 0.055), 0.02).pop()
		k.paint(K.CREAM.lightened(0.3), 0.08).push(Vector3(0, 0.86, -0.82), Vector3(-14, 0, 4)).rbox(Vector3(1.0, 0.26, 0.55), 0.12, 3).pop()
		K.pumpkin(k, Vector3(0, 1.66, -1.2), 0.24, K.ORANGE, 3)
		k.pop()
	k.paint(Color("fff0b8"), 0.4, 0.9).push(Vector3(3.0, 3.6, 12.6)).ball(0.85, 22).pop()        # Mondlampe
	K.eyes(k, Vector3(2.55, 3.70, 11.82), 0.10, Vector3(0, 0, -1), Color("e8c878"))
	for i in 16:
		k.paint(Color("fff3b0"), 0.6, 1.3).push(Vector3(4.2 * sin(i * 2.4), 4.70, 0.9 + i * 0.8), Vector3(90, 0, i * 30)).prism(MeshKit.star(5, 0.12, 0.05), 0.02).pop()
	# 7. Schleimbad
	k = _room(o, "h_slime", Color("b8e0c0"), Color("66b83c"), 6.0)
	for x in 9:                                        # Fliesen hinter dem Becken
		for y in 4:
			k.paint([K.CREAM, Color("cdeec0"), K.LILAC.lightened(0.3)][(x + y * 2) % 3], 0.7).push(Vector3(4.70, 0.40 + y * 0.62, 4.0 + x * 0.62), Vector3(0, 90, 0)).rbox(Vector3(0.57, 0.57, 0.06), 0.04, 1).pop()
	k.push(Vector3(3.15, 0, 6.5))                      # großes Becken
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1.25, 1.0, 2.35))
	k.paint(K.CREAM, 0.7).lathe([Vector2(0.86, 0), Vector2(1.0, 0.18), Vector2(1.06, 0.85), Vector2(1.10, 0.95), Vector2(1.02, 1.02), Vector2(0.92, 0.95), Vector2(0.90, 0.80), Vector2(0, 0.80)], 34)
	k.paint(K.SLIME, 0.9, 0.4).push(Vector3(0, 0.82, 0)).cyl(0.91, 0.03, 0.0, 34).pop()
	k.pop()
	for i in 14:
		var a := i * 2.4
		K.ell(k, Vector3(cos(a) * 1.0 * sqrt(i / 14.0), 0.92, sin(a) * 2.0 * sqrt(i / 14.0)), Vector3.ONE * (0.14 + 0.05 * (i % 3)), Color("f4ffe4"), Vector3.ZERO, 9, 0.7)
	k.pop()
	k.paint(K.GOLD, 0.8)                               # Hahn und Schleimstrahl
	K.hose(k, [Vector3(4.6, 2.9, 9.1), Vector3(3.6, 3.0, 9.0), Vector3(3.2, 2.7, 8.7)], 0.14, 9)
	k.paint(K.SLIME, 0.9, 0.4)
	K.hose(k, [Vector3(3.2, 2.65, 8.7), Vector3(3.15, 1.7, 8.5), Vector3(3.1, 0.85, 8.3)], [0.13, 0.17, 0.30], 10)
	_board(k, -1.0, 1.55, 1.4, 6.2)
	_board(k, -1.0, 2.75, 1.4, 6.2)
	for i in 14:                                       # Seifen, Fläschchen, Handtücher
		_jar(k, Vector3(-4.2, 1.61 + 1.20 * (i % 2), 1.8 + 0.32 * i), 0.17 + 0.05 * sin(i * 2.0), K.COATS[(i * 3) % 7], i)
	k.push(Vector3(-3.3, 0, 10.2), Vector3(0, 60, 0))  # kleine Wanne
	k.push(Vector3(0, 0.12, 0), Vector3.ZERO, Vector3(0.85, 1.0, 1.35))
	k.paint(K.PINK, 0.7).lathe([Vector2(0, 0), Vector2(0.80, 0.05), Vector2(1.0, 0.70), Vector2(1.06, 0.76), Vector2(0.94, 0.76), Vector2(0.86, 0.58), Vector2(0, 0.58)], 26)
	k.paint(K.SLIME, 0.9, 0.4).push(Vector3(0, 0.60, 0)).cyl(0.87, 0.02, 0.0, 26).pop()
	k.pop().pop()
	for i in 9:
		K.ell(k, Vector3(2.8 * sin(i * 2.1), 0.02, 1.8 + i * 1.3), Vector3(0.34, 0.025, 0.26), K.SLIME, Vector3(0, i * 40, 0), 12, 0.9, 0.3)


static func _perches(o: Dictionary) -> void:           ## hoch versteckte Kätzchen sitzen auf einem Regal mit Kissen
	for id: String in HouseRooms.LIST:
		if HouseRooms.LIST[id].kind != "witchhouse":
			continue
		for p: Vector3 in HouseRooms.LIST[id].peek:
			if p.y > 2.0:
				var k := o["room_" + id] as MeshKit
				k.paint(W.WOOD, 0.1).push(p + Vector3(signf(p.x) * 0.35, -0.86, 0)).rbox(Vector3(1.5, 0.12, 1.2), 0.04, 1).pop()
				k.paint(K.PINK, 0.05).push(p + Vector3(0, -0.74, 0)).sph(Vector3(0.52, 0.12, 0.50), 14, 6).pop()


# --- Umbauten ------------------------------------------------------------------------------------------------------------------

static func _star(k: MeshKit, p: Vector3, r: float, rot := Vector3.ZERO, c := Color("fff0a0")) -> void:
	k.paint(c, 0.6, 1.2).push(p, rot).prism(MeshKit.star(5, r, r * 0.45), r * 0.25).pop()


## Pfahl mit Laterne und Girlande nach vorn
static func _post(k: MeshKit, p: Vector3, h: float, s := 1.6) -> void:
	W.beam(k, p, p + Vector3(0.05, h, 0), 0.10, W.WOOD2)
	W.lantern(k, p + Vector3(0.05, h + 0.30, 0), s, 1 + int(p.x > 0.0))


static func _moon(k: MeshKit, p: Vector3, r: float) -> void:
	k.paint(Color("ffe9a8"), 0.4, 0.55).push(p, Vector3(90, 0, 0)).push(Vector3(0, -0.12, 0)).cyl(r, 0.24, 0.08, 40).pop().pop()
	for e: Array in [[0.35, 0.40, 0.16], [-0.45, 0.10, 0.12], [0.10, -0.50, 0.19], [-0.30, 0.55, 0.09], [0.55, -0.20, 0.10]]:
		k.paint(Color("f5d27a"), 0.3, 0.3).push(p + Vector3(float(e[0]) * r, float(e[1]) * r, 0.11), Vector3(90, 0, 0)).cyl(float(e[2]) * r, 0.03, 0.01, 16).pop()


static func _grow(o: Dictionary) -> void:
	var k := G._new(o, "brooms_2")                     # Sternenkreis über dem Hut
	for i in 14:
		var a := TAU * i / 14.0
		_star(k, Vector3(sin(a) * 1.75, 5.35 + 0.22 * sin(i * 2.6), -1.0 + cos(a) * 1.75), 0.26, Vector3(0, rad_to_deg(a), i * 20), [Color("fff0a0"), K.PINK, K.SLIME][i % 3])
	k.paint(K.GOLD, 0.8).push(Vector3(0, 5.35, -1.0)).torus(1.75, 0.035, 40, 5).pop()
	for x: float in [-5.3, 5.3]:
		_post(k, Vector3(x, 0.05, 2.6), 2.6)
	k = G._new(o, "brooms_3")                          # großer Mond mit Hexe davor
	_moon(k, Vector3(0, 8.4, -5.0), 2.5)
	for g: float in [-1.0, 1.0]:
		W.beam(k, Vector3(g * 1.9, 0.05, -5.2), Vector3(g * 1.6, 6.8, -5.15), 0.20, W.WOOD2)
	k.push(Vector3(0, 7.9, -4.55), Vector3(0, 90, 10))
	K.broom(k, Vector3(0, 0, 1.9), Vector3(0, -0.1, -1.9), 0.10)
	k.pop()
	k.push(Vector3(0.1, 7.35, -4.55), Vector3(0, 40, 0), Vector3.ONE * 1.15)
	witch(k, 0)
	k.pop()
	for i in 7:
		K.bat(k, Vector3(-3.6 + i * 1.2, 10.9 + 0.6 * sin(i * 1.8), -4.9), 0.62, K.PLUM, true)
	k = G._new(o, "kettles_2")                         # Blasenbögen
	for i in 22:
		var a := TAU * i / 22.0
		K.ell(k, Vector3(sin(a) * 4.45, 0.55 + 0.9 * absf(sin(i * 1.7)), clampf(-1.0 + cos(a) * 4.3, -4.7, 2.7)), Vector3.ONE * (0.17 + 0.08 * (i % 3)), K.COATS[i % 7].lightened(0.2), Vector3.ZERO, 11, 0.95, 0.15)
	k = G._new(o, "kettles_3")                         # Regenbogendampf
	for q in 6:
		var arc := []
		for i in 19:
			var t := i / 18.0
			var a := t * TAU * 1.25 + q * 0.16
			arc.push_back(Vector3(sin(a) * (0.55 + 1.35 * t), 4.7 + 3.4 * t + q * 0.12, -1.0 + cos(a) * (0.55 + 1.35 * t)))
		k.paint([Color("ff7a8a"), Color("ffb04a"), Color("ffe066"), Color("8fe06a"), Color("66c4e8"), Color("b88af0")][q], 0.4, 0.4).tube(arc, 0.13, 7)
	for i in 6:
		_star(k, Vector3(sin(i * 1.05) * 1.9, 6.0 + 0.5 * i, -1.0 + cos(i * 1.05) * 1.9), 0.30, Vector3(0, i * 60, 12))
	k = G._new(o, "hisscat_2")
	K.cat(k, Vector3(-3.4, 0.10, 2.0), 0.95, K.ORANGE, 1, 40.0, K.TEAL)
	K.cat(k, Vector3(3.3, 0.10, 2.1), 0.85, K.CREAM, 0, -25.0, K.PLUM)
	for x: float in [-4.5, 4.5]:
		_post(k, Vector3(x, 0.05, 0.5), 2.0)
	k = G._new(o, "hisscat_3")                         # Goldkranz, der über der Katze schwebt, und Fischbogen
	var arc3 := []
	for i in 17:
		var t := i / 16.0 * PI
		arc3.push_back(Vector3(-cos(t) * 4.5, 0.1 + sin(t) * 7.3, -3.9))
	k.paint(W.WOOD2, 0.15).tube(arc3, 0.18, 9)
	for i in range(1, 16):
		var p := arc3[i] as Vector3
		k.push(p + Vector3(0, -0.05, 0.22), Vector3(0, 0, i * 30.0))
		k.paint(K.COATS[i % 7], 0.6).sph(Vector3(0.34, 0.20, 0.12), 13, 7).push(Vector3(-0.38, 0, 0)).prism(PackedVector2Array([Vector2(0.14, 0), Vector2(-0.18, 0.20), Vector2(-0.18, -0.20)]), 0.08).pop()
		M.eye(k, Vector3(0.18, 0.05, 0.10), 0.05)
		k.pop()
	k.paint(M.GOLD, 0.9, 0.25).push(Vector3(0, 7.55, -3.9)).lathe([Vector2(0.72, 0), Vector2(0.86, 0.46), Vector2(0.78, 0.46), Vector2(0.66, 0.06), Vector2(0, 0.06)], 26).pop()
	for i in 8:
		var a := TAU * i / 8.0
		k.paint(M.GOLD, 0.9, 0.25).push(Vector3(cos(a) * 0.82, 7.95, -3.9 + sin(a) * 0.82)).lathe([Vector2(0.21, 0), Vector2(0, 0.56)], 7).pop()
	k = G._new(o, "booers_2")
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		K.ghost(k, Vector3(clampf(sin(a) * 4.5, -4.4, 4.4), 0.10, clampf(-1.0 + cos(a) * 4.3, -4.5, 2.6)), 0.72, [K.CREAM, K.LILAC.lerp(K.CREAM, 0.5), K.SLIME.lerp(K.CREAM, 0.6)][i % 3], i % 3, true, rad_to_deg(a))
	k = G._new(o, "booers_3")                          # Lichterkrone im Baum und Geisterring am Himmel
	for i in 8:
		var a := TAU * i / 8.0
		W.bulbs(k, Vector3(0.1, 6.4, -1.0), Vector3(clampf(sin(a) * 5.5, -4.5, 4.5), 2.6, clampf(-1.0 + cos(a) * 5.0, -4.6, 2.7)), 0.5, 12)
		K.pumpkin(k, Vector3(sin(a) * 1.15, 5.55, -1.0 + cos(a) * 1.15), 0.30, K.ORANGE, 1 + i % 4, rad_to_deg(a), true, 20)
	k.paint(W.WOOD2, 0.1).rod(Vector3(0.1, 4.0, -1.0), Vector3(0.1, 6.5, -1.0), 0.12, 8)
	K.ghost(k, Vector3(0.1, 6.45, -1.0), 1.5, K.CREAM, 2)
	K.hat(k, Vector3(0.14, 8.25, -1.03), 0.40, K.NIGHT, K.ORANGE, 1.0, Vector3(-6, 0, -10))
	k = G._new(o, "spinni_2")
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		K.spider(k, Vector3(5.2 * signf(sin(a)) if i % 3 != 1 else 0.0, 0.42, clampf(-1.0 + cos(a) * 4.6, -5.3, 3.1) if i % 3 != 1 else -5.4), 0.85, K.COATS[i], 0.85, i % 2 == 0)
	k = G._new(o, "spinni_3")                          # leuchtendes Riesennetz zwischen zwei krummen Bäumen
	for g: float in [-1.0, 1.0]:
		k.paint(W.WOOD2, 0.1)
		K.hose(k, [Vector3(g * 5.2, 0.05, -5.3), Vector3(g * 5.5, 2.8, -5.35), Vector3(g * 4.9, 5.6, -5.3), Vector3(g * 3.4, 8.2, -5.3), Vector3(g * 1.2, 9.4, -5.3)], [0.45, 0.32, 0.27, 0.20, 0.10], 10)
	K.web(k, Vector3(0, 5.4, -5.3), 4.3, Vector3.ZERO, 14, Color("fff3c8"), 0.045)
	for i in 14:
		var a := TAU * i / 14.0
		_star(k, Vector3(cos(a) * 3.0, 5.4 + sin(a) * 3.0, -5.15), 0.24, Vector3(0, 0, i * 25), K.COATS[i % 7].lightened(0.3))
	k = G._new(o, "hattower_2")
	for i in 5:
		var a := TAU * i / 5.0
		K.hat(k, Vector3(clampf(sin(a) * 4.4, -4.3, 4.3), 0.10, clampf(-1.0 + cos(a) * 4.2, -4.4, 2.5)), 0.62, K.COATS[i], K.COATS[(i + 3) % 7])
	for x: float in [-4.4, 4.4]:
		_post(k, Vector3(x, 0.05, 0.4), 2.4)
	k = G._new(o, "hattower_3")                        # zwei Nebentürme
	for g: float in [-1.0, 1.0]:
		var p := Vector3(g * 3.75, 0.05, -3.9)
		var hh := 6.2 if g < 0.0 else 5.2
		k.paint(W.STONE, 0.1).push(p).lathe([Vector2(0.95, 0), Vector2(0.72, 0.5), Vector2(0.66, hh - 0.6), Vector2(0.90, hh - 0.2), Vector2(0.90, hh), Vector2(0, hh)], 18).pop()
		K.hat(k, p + Vector3(0, hh, 0), 0.82, [K.TEAL, K.PINK][int(g > 0.0)], K.GOLD)
		for i in 3:
			W.window(k, p + Vector3(0, 1.4 + 1.35 * i, 0.70), 0.0, 0.62, 5.0 * sin(i * 2.0))
		W.bulbs(k, p + Vector3(-g * 0.6, hh - 0.2, 0.4), Vector3(g * 1.5, 6.9, -1.4), 0.5, 10)
	k = G._new(o, "batswing_2")                        # kleine Fledermäuse hängen kopfüber
	for i in 7:
		var p := Vector3(-3.0 + i * 1.0, 2.35 + 0.35 * absf(i - 3.0) * 0.0, 0.76)
		K.bat(k, p + Vector3(0, -0.45 - 0.25 * sin(i / 6.0 * PI), 0), 0.42, K.COATS[i], false, Vector3(0, 0, 180))
	for x: float in [-4.4, 4.4]:
		K.shroom(k, Vector3(x, 0.08, 2.4), 1.3, [K.TEAL, K.PINK][int(x > 0.0)])
	k = G._new(o, "batswing_3")                        # goldener Mond hinter der Schaukel
	_moon(k, Vector3(0, 5.6, -4.45), 3.1)
	for g: float in [-1.0, 1.0]:
		W.beam(k, Vector3(g * 2.5, 0.05, -4.55), Vector3(g * 2.0, 3.6, -4.55), 0.20, W.WOOD2)
		K.owl(k, Vector3(g * 2.9, 0.08, -4.3), 1.05, [Color("a8744c"), Color("8a7ac0")][int(g > 0.0)], g * 14.0)
	for i in 9:
		var a := PI * (0.08 + 0.84 * i / 8.0)
		_star(k, Vector3(cos(a) * 3.75, 5.6 + sin(a) * 3.75, -4.4), 0.32, Vector3(0, 0, i * 20))
	k = G._new(o, "ghosttrain_2")                      # Kürbisbogen über der vorderen Strecke
	var arc := []
	for i in 15:
		var t := i / 14.0 * PI
		arc.push_back(Vector3(4.0 - 0.0 * t, 0.1 + sin(t) * 3.3, 2.25 - cos(t) * 1.75))
	k.paint(W.WOOD2, 0.15).tube(arc, 0.15, 8)
	for i in range(1, 14):
		K.pumpkin(k, (arc[i] as Vector3) + Vector3(0, -0.05, 0), 0.28, [K.ORANGE, K.GOLD, K.RUSTY][i % 3], 1 + i % 4, 90.0, true, 20)
	for x: float in [-6.5, 6.6]:
		_post(k, Vector3(x, 0.05, 3.75), 2.0)
	k = G._new(o, "ghosttrain_3")                      # der Riesenkürbis trägt Hut
	K.hat(k, Vector3(-0.4, 4.35, -1.35), 2.2, K.NIGHT, K.ORANGE, 1.0, Vector3(-4, 0, -7))
	for i in 6:
		var a := TAU * i / 6.0
		K.ghost(k, Vector3(-0.4 + sin(a) * 2.3, 5.55 + 0.3 * sin(i * 2.0), -1.35 + cos(a) * 2.3), 0.62, K.CREAM, i % 3, true, rad_to_deg(a))
	k = G._new(o, "slimetub_2")
	for e: Array in [[-6.35, 3.95], [6.35, 3.95]]:      # Schleimbrunnen
		K.cauldron(k, Vector3(e[0], 0.08, e[1]), 0.45)
		for i in 4:
			K.ell(k, Vector3(float(e[0]) + 0.12 * sin(i * 2.0), 1.25 + 0.28 * i, e[1]), Vector3.ONE * (0.16 - 0.025 * i), K.SLIME.lightened(0.15), Vector3.ZERO, 9, 0.9, 0.35)
	for i in 4:
		K.shroom(k, Vector3(-2.2 + i * 1.3, 0.08, 0.15 + 0.2 * (i % 2)), 0.7, [K.PINK, K.TEAL, K.GOLD, K.LILAC][i])
	k = G._new(o, "slimetub_3")                        # Riesenkatze gießt Schleim in den Kessel
	for g: float in [-1.0, 1.0]:
		W.beam(k, Vector3(0.9 + g * 1.9, 0.05, -4.25), Vector3(0.9 + g * 1.6, 7.0, -4.2), 0.20, W.WOOD2)
	k.paint(W.WOOD, 0.1).push(Vector3(0.9, 7.05, -4.1)).rbox(Vector3(4.6, 0.24, 1.6), 0.08, 1).pop()
	K.cat(k, Vector3(1.6, 7.15, -4.1), 1.75, K.INK, 0, -14.0)
	K.hat(k, Vector3(1.55, 9.72, -4.0), 0.44, K.PLUM, K.ORANGE, 1.0, Vector3(-4, 0, -10))
	k.push(Vector3(-0.15, 7.75, -3.5), Vector3(20, 0, 38))
	K.cauldron(k, Vector3(0, -0.4, 0), 0.72, K.SLIME, Color("776fa8"), false)
	k.pop()
	k.paint(K.SLIME, 0.9, 0.4)
	K.hose(k, [Vector3(-0.75, 7.75, -3.45), Vector3(-0.75, 7.1, -3.2), Vector3(0.1, 5.4, -3.1), Vector3(0.6, 3.4, -3.1)], [0.22, 0.26, 0.20, 0.26], 10)
	k = G._new(o, "witchhouse_2")
	for g: float in [-1.0, 1.0]:                       # Gespenster halten Wache
		K.ghost(k, Vector3(g * 4.40, 0.10, 2.05), 1.15, K.CREAM, 1, true, -g * 18.0)
		K.hat(k, Vector3(g * 4.40 + 0.03, 1.50, 2.02), 0.30, [K.TEAL, K.ORANGE][int(g > 0.0)], K.GOLD, 1.0, Vector3(-6, 0, -10))
		_post(k, Vector3(g * 3.50, 0.05, 2.25), 1.6)
	k = G._new(o, "witchhouse_3")                      # riesiger Mond und fliegende Besen
	_moon(k, Vector3(1.3, 7.1, -3.6), 2.35)
	W.beam(k, Vector3(1.9, 2.7, -3.7), Vector3(1.6, 5.2, -3.7), 0.18, W.WOOD2)
	for i in 4:
		var a := TAU * i / 4.0 + 0.5
		k.push(Vector3(-0.6 + cos(a) * 3.2, 6.6 + 0.5 * i, -2.3 + sin(a) * 1.0), Vector3(-8, rad_to_deg(-a), 14))
		K.broom(k, Vector3(0, 0, 0.95), Vector3(0, 0, -0.95), 0.06, Color("8a5a3c"), K.COATS[i])
		k.pop()
		K.cat(k, Vector3(-0.6 + cos(a) * 3.2, 6.65 + 0.5 * i, -2.3 + sin(a) * 1.0), 0.55, [K.INK, K.ORANGE, K.CREAM, K.PLUM][i], 0, rad_to_deg(-a))
