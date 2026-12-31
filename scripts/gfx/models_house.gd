class_name ModelsHouse
extends RefCounted
## Innenräume für Spukvilla und Lachhaus. Jedes Zimmer ist 10 m breit, 14 m lang und 5 m hoch,
## hinein geht es bei z = 0, hinaus bei z = 14. Der Weg steht in HouseRooms.

const M := preload("res://scripts/gfx/models.gd")
const W := 5.0
const L := 14.0
const H := 5.0


static func add(o: Dictionary) -> void:
	_parts(o)
	_ghost_rooms(o)
	_fun_rooms(o)
	_ghost_actors(o)
	_fun_actors(o)


# --- Baukasten ------------------------------------------------------------------------------------------------

## Flache Platte ohne runde Kanten, mitten auf p.
static func _flat(k: MeshKit, p: Vector3, s: Vector3, rot := Vector3.ZERO) -> void:
	k.push(p, rot).prism(PackedVector2Array([Vector2(-s.x, -s.y) * 0.5, Vector2(s.x, -s.y) * 0.5, Vector2(s.x, s.y) * 0.5, Vector2(-s.x, s.y) * 0.5]), s.z).pop()


## Hülle. s: Wand, Streifen, Sockel, Boden 1, Boden 2, Decke
static func _shell(s: Array, o := {}) -> MeshKit:
	var k := MeshKit.new()
	var fall: float = o.get("fall", 0.0)          # so weit geht es bis zur Ausgangstür hinunter
	if fall == 0.0:
		for z in 7:
			for x in 5:
				k.paint(s[3] if (x + z) % 2 == 0 else s[4], 0.35)
				_flat(k, Vector3(-4.0 + x * 2.0, -0.05, 1.0 + z * 2.0), Vector3(2.0, 0.1, 2.0))
	var n := 14
	for side: float in [-1.0, 1.0]:
		for i in n:
			k.paint(s[0] if i % 2 == 0 else s[1], 0.1)
			_flat(k, Vector3(side * (W + 0.05), H * 0.5 - fall * 0.5, (i + 0.5) * L / n), Vector3(0.1, H + fall, L / n))
		if fall == 0.0:
			k.paint(s[2], 0.35)
			_flat(k, Vector3(side * (W - 0.03), 0.55, L * 0.5), Vector3(0.1, 1.1, L))
			k.paint((s[2] as Color).lightened(0.18), 0.45)
			_flat(k, Vector3(side * (W - 0.07), 1.14, L * 0.5), Vector3(0.18, 0.1, L))
			_flat(k, Vector3(side * (W - 0.07), 0.1, L * 0.5), Vector3(0.18, 0.2, L))
	k.paint(s[5], 0.1)
	_flat(k, Vector3(0, H + 0.05, L * 0.5), Vector3(W * 2.0, 0.1, L))
	if not o.get("sky", false):
		k.paint((s[5] as Color).darkened(0.25), 0.2)
		for i in 4:
			_flat(k, Vector3(0, H - 0.12, 1.75 + i * 3.5), Vector3(W * 2.0, 0.24, 0.3))
	_gate(k, 0.0, s, o.get("frame", M.GOLD))
	return k


## Wand mit Türloch quer zum Weg.
static func _gate(k: MeshKit, z: float, s: Array, frame: Color) -> void:
	for side: float in [-1.0, 1.0]:
		k.paint(s[0], 0.1)
		_flat(k, Vector3(side * 3.2, H * 0.5, z), Vector3(3.6, H, 0.24))
		k.paint(s[2], 0.35)
		_flat(k, Vector3(side * 3.2, 0.55, z), Vector3(3.6, 1.1, 0.34))
		k.paint(frame, 0.6)
		k.push(Vector3(side * 1.42, 1.5, z)).rbox(Vector3(0.2, 3.0, 0.5), 0.05, 1).pop()
	k.paint(s[1], 0.1)
	_flat(k, Vector3(0, 4.0, z), Vector3(2.8, 2.0, 0.24))
	k.paint(frame, 0.6)
	k.push(Vector3(0, 3.02, z)).rbox(Vector3(3.1, 0.22, 0.54), 0.05, 1).pop()


## Goldene Schiene am Boden.
static func _rail(k: MeshKit, id: String, c := M.GOLD) -> void:
	var cv := HouseRooms.curve([id])
	var pts := []
	var n := 40
	for i in n + 1:
		pts.push_back(cv.sample_baked(cv.get_baked_length() * i / n) + Vector3.UP * 0.05)
	k.paint(c, 0.6).tube(pts, 0.05, 5, false)


## Weicher Läufer unter dem Weg.
static func _carpet(k: MeshKit, id: String, c: Color, edge: Color, w := 1.5) -> void:
	var cv := HouseRooms.curve([id])
	var n := 40
	var ln := cv.get_baked_length()
	for q: Array in [[w, edge, 0.012], [w - 0.24, c, 0.024]]:
		k.paint(q[1], 0.05)
		var first := k.v.size()
		for i in n + 1:
			var s := ln * i / n
			var d := cv.sample_baked(minf(ln, s + 0.2)) - cv.sample_baked(maxf(0.0, s - 0.2))
			var side := Vector3(d.z, 0, -d.x).normalized() * float(q[0]) * 0.5
			var p := cv.sample_baked(s) + Vector3.UP * float(q[2])
			k._vert(p - side, Vector3.UP)
			k._vert(p + side, Vector3.UP)
		k._grid(first, 2, n + 1)


static func _candle(k: MeshKit, p: Vector3, h := 0.34, r := 0.06) -> void:
	k.paint(M.CREAM, 0.3).push(p).cyl(r, h, 0.02, 8).pop()
	k.paint(Color("ffd36b"), 0.5, 2.2).push(p + Vector3.UP * (h + 0.09)).sph(Vector3(0.045, 0.1, 0.045), 7, 6).pop()


static func _web(k: MeshKit, p: Vector3, rot: Vector3, r: float) -> void:
	k.paint(Color("e8e6f5"), 0.4, 0.25).push(p, rot)
	for i in 5:
		var a := PI * 0.5 * i / 4.0
		k.rod(Vector3.ZERO, Vector3(cos(a), sin(a), 0) * r, 0.012, 4)
	for q in range(1, 5):
		var pts := []
		for i in 9:
			var a := PI * 0.5 * i / 8.0
			var dip := 1.0 - 0.09 * absf(sin(a * 8.0))
			pts.push_back(Vector3(cos(a), sin(a), 0) * r * (q / 4.6) * dip)
		k.tube(pts, 0.009, 4, false)
	k.pop()


static func _frame(k: MeshKit, p: Vector3, yaw: float, w: float, h: float, c: Color, inner: Color) -> void:
	k.push(p, Vector3(0, yaw, 0))
	k.paint(c, 0.7).rbox(Vector3(w, h, 0.12), 0.06, 1)
	k.paint(inner, 0.2)
	_flat(k, Vector3(0, 0, 0.05), Vector3(w - 0.3, h - 0.3, 0.06))
	k.pop()


## Gemälde mit einem Gesicht, die Augen kommen als eigene Teile dazu.
static func _portrait(k: MeshKit, p: Vector3, yaw: float, coat: Color, skin: Color, kind: int) -> void:
	_frame(k, p, yaw, 1.5, 1.9, M.GOLD, Color("4a5a55"))
	k.push(p, Vector3(0, yaw, 0))
	k.paint(coat, 0.2).push(Vector3(0, -0.55, 0.07)).sph(Vector3(0.55, 0.42, 0.06), 14, 8).pop()
	k.paint(skin, 0.2).push(Vector3(0, 0.12, 0.08)).sph(Vector3(0.36, 0.42, 0.06), 16, 9).pop()
	k.paint(coat.darkened(0.3), 0.2)
	match kind:
		0:
			k.push(Vector3(0, 0.62, 0.08)).rbox(Vector3(0.5, 0.34, 0.08), 0.04, 1).pop()
			k.push(Vector3(0, 0.46, 0.09)).rbox(Vector3(0.8, 0.08, 0.1), 0.03, 1).pop()
		1:
			for s: float in [-1.0, 1.0]:
				k.push(Vector3(s * 0.32, 0.45, 0.07)).sph(Vector3(0.2, 0.2, 0.06), 10, 7).pop()
			k.push(Vector3(0, 0.56, 0.07)).sph(Vector3(0.32, 0.16, 0.06), 10, 7).pop()
		2:
			k.push(Vector3(0, -0.12, 0.12)).sph(Vector3(0.3, 0.16, 0.05), 12, 7).pop()
		3:
			for s: float in [-1.0, 1.0]:
				k.push(Vector3(s * 0.26, 0.52, 0.07), Vector3(0, 0, -s * 14)).prism(PackedVector2Array([Vector2(-0.13, -0.1), Vector2(0.13, -0.1), Vector2(0, 0.25)]), 0.06).pop()
	k.paint(Color("a5505a"), 0.2).push(Vector3(0, -0.1, 0.14)).sph(Vector3(0.12, 0.035, 0.03), 8, 5).pop()
	k.pop()


static func _shelf(k: MeshKit, p: Vector3, yaw: float, w: float, h: float, wood: Color, seed_: int, jars := false) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	k.push(p, Vector3(0, yaw, 0))
	k.paint(wood.darkened(0.2), 0.25)
	_flat(k, Vector3(0, h * 0.5, -0.16), Vector3(w, h, 0.06))
	k.paint(wood, 0.35)
	for s: float in [-1.0, 1.0]:
		_flat(k, Vector3(s * w * 0.5, h * 0.5, 0), Vector3(0.09, h, 0.4))
	var rows := int(h / 0.62)
	for r in rows + 1:
		k.paint(wood, 0.35)
		_flat(k, Vector3(0, r * h / rows, 0), Vector3(w, 0.07, 0.4))
		if r == rows:
			break
		var x := -w * 0.5 + 0.14
		while x < w * 0.5 - 0.16:
			if jars:
				k.paint([Color("7fd6a8"), Color("e58fd0"), Color("ffc25e"), Color("8fb8ff")][rng.randi() % 4], 0.8, 0.5)
				var jr := rng.randf_range(0.09, 0.14)
				k.push(Vector3(x + 0.05, r * h / rows + 0.04, 0.02)).cyl(jr, rng.randf_range(0.2, 0.36), 0.03, 9).pop()
				x += jr * 2.0 + 0.09
			else:
				var bw := rng.randf_range(0.07, 0.14)
				var bh := rng.randf_range(0.3, 0.46)
				k.paint([Color("b0524f"), Color("4f7f8f"), Color("c59a4a"), Color("6f5a96"), Color("5f8a5a"), Color("8d6446")][rng.randi() % 6], 0.3)
				_flat(k, Vector3(x + bw * 0.5, r * h / rows + 0.04 + bh * 0.5, 0.03), Vector3(bw, bh, 0.26), Vector3(0, 0, -9.0 if rng.randf() < 0.1 else 0.0))
				x += bw + (0.012 if rng.randf() < 0.9 else 0.2)
	k.pop()


static func _pumpkin(k: MeshKit, p: Vector3, r: float) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * r)
	for i in 6:
		var a := TAU * i / 6.0
		k.paint(M.ORANGE if i % 2 else M.ORANGE.darkened(0.06), 0.45).push(Vector3(cos(a) * 0.4, 0.62, sin(a) * 0.4)).sph(Vector3(0.62, 0.62, 0.62), 10, 8).pop()
	k.paint(M.LEAF2, 0.2).push(Vector3(0, 1.15, 0)).cyl(0.13, 0.34, 0.03, 7).pop()
	k.paint(Color("ffd36b"), 0.5, 2.0)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.34, 0.78, 0.95)).prism(PackedVector2Array([Vector2(-0.15, -0.1), Vector2(0.15, -0.1), Vector2(0, 0.18)]), 0.12).pop()
	k.push(Vector3(0, 0.42, 0.99)).sph(Vector3(0.4, 0.1, 0.06), 10, 5).pop()
	k.pop()


static func _stone(k: MeshKit, p: Vector3, yaw: float, kind: int, c: Color) -> void:
	k.push(p, Vector3(0, yaw, [4, -6, 3][kind % 3]))
	k.paint(c, 0.15)
	if kind == 1:
		k.push(Vector3(0, 0.6, 0)).rbox(Vector3(0.26, 1.3, 0.22), 0.05, 1).pop()
		k.push(Vector3(0, 0.85, 0)).rbox(Vector3(0.86, 0.26, 0.22), 0.05, 1).pop()
	else:
		k.push(Vector3(0, 0.42, 0)).rbox(Vector3(0.95, 0.9, 0.24), 0.06, 1).pop()
		k.push(Vector3(0, 0.86, 0)).sph(Vector3(0.475, 0.4, 0.12), 14, 8).pop()
	k.paint(c.darkened(0.45), 0.1)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.15, 0.86, 0.13)).ball(0.05, 7).pop()
	k.push(Vector3(0, 0.66, 0.13)).sph(Vector3(0.14, 0.035, 0.02), 8, 5).pop()
	k.paint(Color("6f9a5c"), 0.1).push(Vector3(0, 0.02, 0.1)).sph(Vector3(0.7, 0.12, 0.35), 10, 6).pop()
	k.pop()


# --- Verbindungen ----------------------------------------------------------------------------------------------

static func _parts(o: Dictionary) -> void:
	# dunkler Gang vor dem ersten und hinter dem letzten Zimmer
	for fun in 10:
		var s: Array = [[Color("4a3f6b"), Color("54487a"), Color("6a4a3c"), Color("564a63"), Color("4b4058"), Color("3a3157")],
			[Color("ffc86b"), Color("ff9d7a"), Color("5fb8c9"), Color("fff1d6"), Color("f59ab8"), Color("f6e3c2")],
			[Color("b98058"), Color("c48b62"), Color("9a6048"), Color("ecd2a0"), Color("dcbf8c"), Color("8a5a42")],
			[Color("b9d9ee"), Color("c9e4f4"), Color("5b8fc4"), Color("d3effa"), Color("bfe2f3"), Color("8fb4d8")],
			[Color("a3a78c"), Color("adb196"), Color("7a7d66"), Color("bcb698"), Color("a9a386"), Color("6f7660")],
			[Color("cfc4f0"), Color("d9d0f5"), Color("c9b0ee"), Color("f3edfb"), Color("e6def8"), Color("a99ad8")],
			[Color("c99a6e"), Color("d1a47a"), Color("8f6546"), Color("d8b48a"), Color("cba67c"), Color("8a6248")],
			[Color("cf9d74"), Color("d9a981"), Color("a87450"), Color("e6c290"), Color("dcb682"), Color("9a6a4c")],
			[Color("d8b4e0"), Color("dfbfe6"), Color("9d7dc0"), Color("c8a6d8"), Color("b893cb"), Color("8467ac")],
			[Color("f3c4b0"), Color("f8d0be"), Color("d9975a"), Color("e6c09a"), Color("d9ae84"), Color("b87642")]][fun]
		var k := MeshKit.new()
		for i in 3:
			k.paint(s[3 + i % 2], 0.3)
			_flat(k, Vector3(0, -0.05, -1.0 - i * 2.0), Vector3(3.2, 0.1, 2.0))
			for side: float in [-1.0, 1.0]:
				k.paint(s[i % 2], 0.1)
				_flat(k, Vector3(side * 1.65, 1.7, -1.0 - i * 2.0), Vector3(0.1, 3.4, 2.0))
				k.paint(s[2], 0.3)
				_flat(k, Vector3(side * 1.6, 0.5, -1.0 - i * 2.0), Vector3(0.1, 1.0, 2.0))
		k.paint(s[5], 0.1)
		_flat(k, Vector3(0, 3.4, -3.0), Vector3(3.3, 0.1, 6.0))
		_flat(k, Vector3(0, 1.7, -6.0), Vector3(3.3, 3.4, 0.1))
		if fun != 1:
			k.paint(M.GOLD, 0.6).tube([Vector3(0, 0.05, -6), Vector3(0, 0.05, 0)], 0.05, 5, false)
		for side: float in [-1.0, 1.0]:
			if fun == 9:
				DressXmas.lantern(k, Vector3(side * 1.35, 2.8, -3), 1.8, 1 + int(side > 0))
			elif fun == 8:
				DressSpuk.lantern(k, Vector3(side * 1.35, 2.8, -3), 1.5, 1 + int(side > 0))
			elif fun == 7:
				DressDino.lantern(k, Vector3(side * 1.35, 2.8, -3), 1.5)
			elif fun == 6:
				DressDeep.lantern(k, Vector3(side * 1.35, 2.8, -3), 1.5, [DressDeep.PINK, DressDeep.AQUA][int(side > 0)])
			elif fun == 5:
				DressCloud.lantern(k, Vector3(side * 1.35, 2.8, -3), 1.4)
			elif fun == 4:
				DressJungle.lantern(k, Vector3(side * 1.35, 2.9, -3), 1.2)
			elif fun == 3:
				DressSnow.lantern(k, Vector3(side * 1.35, 2.9, -3), 1.1)
			elif fun == 2:
				DressDesert.lantern(k, Vector3(side * 1.35, 2.9, -3), 1.0)
			elif fun == 0:
				k.paint(M.GOLD, 0.6).push(Vector3(side * 1.5, 1.7, -3)).rbox(Vector3(0.16, 0.1, 0.16), 0.03, 1).pop()
				_candle(k, Vector3(side * 1.45, 1.74, -3))
			else:
				for i in 5:
					k.paint([M.CORAL, M.SUN, M.TEAL][i % 3], 0.5, 1.2).push(Vector3(side * 1.55, 2.7, -0.9 - i * 1.1)).ball(0.13, 8).pop()
		o["house_hall%d" % fun] = k
		# Abschluss hinter dem letzten Zimmer
		k = MeshKit.new()
		_gate(k, 0.0, s, M.CORAL if fun == 1 else M.GOLD)
		o["house_end%d" % fun] = k
		# Türflügel, Angel links
		k = MeshKit.new()
		var dc: Color = [Color("7b4f3a"), Color("ff7f8a"), Color("3f9f9c"), Color("b9404f"), Color("4a9a55"), Color("8fb8ec"), Color("3f9fa6"), Color("9a6a42"), Color("d8602a"), Color("3aa866")][fun]
		k.paint(dc, 0.35).push(Vector3(0.66, 1.46, 0)).rbox(Vector3(1.3, 2.9, 0.1), 0.04, 1).pop()
		for y: float in [0.8, 2.1]:
			k.paint(dc.lightened(0.14), 0.4).push(Vector3(0.66, y, 0)).rbox(Vector3(0.9, 0.95, 0.16), 0.05, 1).pop()
		k.paint(M.GOLD, 0.8).push(Vector3(1.16, 1.4, -0.12)).ball(0.08, 8).pop()
		if fun > 0:
			k.paint(M.SUN, 0.5).push(Vector3(0.66, 2.1, -0.09)).prism(MeshKit.star(5, 0.34, 0.16), 0.06).pop()
		o["house_door%d" % fun] = k


# --- Spukvilla ---------------------------------------------------------------------------------------------------

static func _ghost_rooms(o: Dictionary) -> void:
	# 1. Eingangshalle
	var k := _shell([Color("7a4f63"), Color("865a6e"), Color("7b5a45"), Color("cfc4b4"), Color("57506a"), Color("4b3f5c")])
	_carpet(k, "g_hall", Color("b8454f"), M.GOLD)
	_rail(k, "g_hall")
	for i in 4:
		var s := -1.0 if i % 2 == 0 else 1.0
		_portrait(k, Vector3(s * (W - 0.1), 2.75, 3.0 + i * 2.6), -90.0 * s, [Color("5f7f9f"), Color("a56a8a"), Color("6f8a5a"), Color("8a6ab0")][i], [Color("e9c3a0"), Color("b9d8a0"), Color("f0d2b8"), Color("d8b0a0")][i], i)
	for s: float in [-1.0, 1.0]:
		# Treppe an der Wand
		for i in 7:
			k.paint(Color("9a6f52"), 0.35).push(Vector3(s * 3.9, 0.16 + i * 0.17, 10.0 + i * 0.5)).rbox(Vector3(2.0, 0.34 + i * 0.34, 0.5), 0.03, 1).pop()
			k.paint(Color("b8454f"), 0.05)
			_flat(k, Vector3(s * 3.9, 0.35 + i * 0.34, 10.0 + i * 0.5), Vector3(1.2, 0.04, 0.5))
			k.paint(M.GOLD, 0.5).push(Vector3(s * 2.96, 0.34 + i * 0.34, 10.0 + i * 0.5)).cyl(0.04, 0.8, 0.01, 6).pop()
		k.paint(M.WOOD2, 0.5).rod(Vector3(s * 2.96, 1.2, 9.8), Vector3(s * 2.96, 3.3, 13.1), 0.07, 6)
		# Ritterrüstung ohne Kopf, der kommt als eigenes Teil
		k.push(Vector3(s * 3.6, 0, 4.4), Vector3(0, -60 * s, 0))
		k.paint(Color("6b5a72"), 0.3).push(Vector3(0, 0.12, 0)).rbox(Vector3(1.0, 0.24, 1.0), 0.05, 1).pop()
		k.paint(Color("a9b2c6"), 0.9)
		for t: float in [-1.0, 1.0]:
			k.push(Vector3(t * 0.17, 0.24, 0)).cyl(0.12, 0.7, 0.04, 9).pop()
			k.push(Vector3(t * 0.42, 1.36, 0)).ball(0.18, 10).pop()
			k.push(Vector3(t * 0.46, 0.85, 0.05)).cyl(0.09, 0.5, 0.03, 8).pop()
		k.push(Vector3(0, 1.15, 0)).sph(Vector3(0.36, 0.42, 0.26), 14, 9).pop()
		k.paint(M.WOOD, 0.4).push(Vector3(0.52, 0.24, 0.24)).cyl(0.03, 2.2, 0.01, 6).pop()
		k.paint(Color("c5cede"), 0.9).push(Vector3(0.52, 2.45, 0.24)).sph(Vector3(0.16, 0.34, 0.04), 8, 7).pop()
		k.pop()
		_web(k, Vector3(s * W, H, 0.2), Vector3(0, 0 if s < 0 else 180, -90 if s < 0 else -90), 1.3)
	o["room_g_hall"] = k

	# 2. Hexenküche
	k = _shell([Color("6f7f6a"), Color("7a8a72"), Color("7d5a44"), Color("b7a58c"), Color("8f7d6b"), Color("54483f")])
	_rail(k, "g_kitchen")
	_shelf(k, Vector3(-4.72, 1.35, 3.6), 90, 3.6, 2.5, Color("8d6446"), 3, true)
	_shelf(k, Vector3(4.72, 1.35, 11.0), -90, 3.4, 2.5, Color("8d6446"), 5, true)
	# Herd mit Feuermaul
	k.push(Vector3(4.1, 0, 5.2), Vector3(0, -90, 0))
	k.paint(Color("4f4a58"), 0.5).push(Vector3(0, 0.75, 0)).rbox(Vector3(2.8, 1.5, 1.4), 0.12, 2).pop()
	k.push(Vector3(0.8, 1.5, -0.2)).cyl(0.24, 3.5, 0.02, 10).pop()
	k.paint(Color("ff8a3d"), 0.4, 2.6).push(Vector3(0, 0.62, 0.68)).sph(Vector3(0.75, 0.36, 0.08), 16, 8).pop()
	k.paint(Color("f8f2e6"), 0.6)
	for i in 5:
		k.push(Vector3(-0.44 + i * 0.22, 0.88, 0.74), Vector3(0, 0, 180)).prism(PackedVector2Array([Vector2(-0.09, 0), Vector2(0.09, 0), Vector2(0, 0.2)]), 0.06).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.5, 1.22, 0.72), 0.16)
	k.pop()
	# Kesselfeuer
	for i in 7:
		var a := TAU * i / 7.0
		k.paint(M.WOOD2, 0.2).push(Vector3(-2.7 + cos(a) * 0.5, 0.12, 8.0 + sin(a) * 0.5), Vector3(0, -rad_to_deg(a), 90)).cyl(0.09, 0.6, 0.02, 6).pop()
	k.paint(Color("ff9a40"), 0.3, 2.6).push(Vector3(-2.7, 0.2, 8.0)).sph(Vector3(0.5, 0.3, 0.5), 12, 6).pop()
	k.push(Vector3(-2.7, 0.28, 8.0))
	k.paint(Color("3d3a48"), 0.6).lathe([Vector2(0.3, 0), Vector2(1.0, 0.35), Vector2(1.18, 0.9), Vector2(1.0, 1.35), Vector2(1.1, 1.5), Vector2(1.02, 1.55), Vector2(0.9, 1.35), Vector2(0, 1.3)], 22)
	k.paint(Color("8dff6a"), 0.8, 2.0).push(Vector3(0, 1.32, 0)).sph(Vector3(0.95, 0.1, 0.95), 18, 6).pop()
	k.pop()
	k.paint(M.WOOD, 0.35).push(Vector3(3.6, 0.85, 8.6)).rbox(Vector3(1.9, 0.14, 2.2), 0.04, 1).pop()
	for q: Vector2 in [Vector2(-0.8, -0.9), Vector2(0.8, -0.9), Vector2(-0.8, 0.9), Vector2(0.8, 0.9)]:
		k.push(Vector3(3.6 + q.x, 0, 8.6 + q.y)).cyl(0.08, 0.8, 0.02, 6).pop()
	_pumpkin(k, Vector3(3.5, 0.92, 8.2), 0.42)
	_pumpkin(k, Vector3(3.8, 0.92, 9.2), 0.3)
	for i in 6:
		k.paint([M.LEAF2, Color("c9a0d8"), M.ORANGE][i % 3], 0.2).push(Vector3(-4.2 + i * 1.6, 4.1, 12.6)).sph(Vector3(0.12, 0.42, 0.12), 8, 7).pop()
		k.paint(M.WOOD, 0.2).rod(Vector3(-4.2 + i * 1.6, 4.4, 12.6), Vector3(-4.2 + i * 1.6, 4.9, 12.6), 0.015, 4)
	_web(k, Vector3(-W, H, 0.2), Vector3(0, 0, -90), 1.5)
	o["room_g_kitchen"] = k

	# 3. Flüsterbücherei
	k = _shell([Color("5b4a6e"), Color("64527a"), Color("8d6446"), Color("a57f5e"), Color("946f51"), Color("41365a")])
	_carpet(k, "g_library", Color("4f7f8f"), Color("e9c46a"))
	_rail(k, "g_library")
	for i in 3:
		_shelf(k, Vector3(-4.75, 0, 2.4 + i * 4.3), 90, 3.9, 4.3, Color("7b5540"), 11 + i)
		_shelf(k, Vector3(4.75, 0, 2.4 + i * 4.3), -90, 3.9, 4.3, Color("7b5540"), 21 + i)
	k.paint(Color("e9d9b8"), 0.4).rod(Vector3(-4.2, 0, 7.8), Vector3(-4.62, 4.2, 7.8), 0.05, 6)
	k.rod(Vector3(-4.2, 0, 8.4), Vector3(-4.62, 4.2, 8.4), 0.05, 6)
	for i in 9:
		k.rod(Vector3(-4.24 - i * 0.045, 0.45 + i * 0.43, 7.8), Vector3(-4.24 - i * 0.045, 0.45 + i * 0.43, 8.4), 0.035, 5)
	# Pult für das große Buch
	k.paint(Color("8d6446"), 0.4).push(Vector3(2.9, 0, 9.6)).cyl(0.7, 0.2, 0.04, 14).pop()
	k.push(Vector3(2.9, 0.2, 9.6)).cyl(0.2, 0.75, 0.04, 10).pop()
	for i in 4:
		var x := -2.9 + (i % 2) * 0.5
		k.paint([Color("b0524f"), Color("4f7f8f"), Color("c59a4a"), Color("6f5a96")][i], 0.3).push(Vector3(x, 0.12 + i * 0.2, 4.2), Vector3(0, i * 23, 0)).rbox(Vector3(0.95, 0.19, 0.7), 0.03, 1).pop()
	_candle(k, Vector3(-2.7, 0.82, 4.2), 0.4, 0.08)
	_web(k, Vector3(W, H, 0.2), Vector3(0, 180, -90), 1.4)
	o["room_g_library"] = k

	# 4. Geisterball
	k = _shell([Color("6a4a93"), Color("7655a0"), Color("d9b45f"), Color("e8dfef"), Color("8a70b0"), Color("47357a")])
	_rail(k, "g_ball")
	for s: float in [-1.0, 1.0]:
		for i in 3:
			var z := 2.6 + i * 4.4
			k.paint(Color("e9dfd0"), 0.5).push(Vector3(s * 4.35, 0.0, z)).lathe([Vector2(0.46, 0), Vector2(0.46, 0.25), Vector2(0.32, 0.4), Vector2(0.28, 4.3), Vector2(0.44, 4.6), Vector2(0.46, 5.0)], 12).pop()
			k.paint(Color("c04f6a"), 0.15).push(Vector3(s * 4.8, 3.9, z + 2.2)).sph(Vector3(0.18, 0.7, 1.5), 8, 9).pop()
			k.push(Vector3(s * 4.8, 2.2, z + 1.05)).sph(Vector3(0.14, 1.9, 0.3), 7, 9).pop()
	# Orgel an der Stirnwand rechts
	k.push(Vector3(3.3, 0, 12.4), Vector3(0, 205, 0))
	k.paint(Color("6b4334"), 0.45).push(Vector3(0, 0.6, 0)).rbox(Vector3(2.4, 1.2, 0.9), 0.06, 1).pop()
	k.paint(M.CREAM, 0.6).push(Vector3(0, 1.0, 0.6)).rbox(Vector3(1.9, 0.09, 0.4), 0.02, 1).pop()
	k.paint(M.DARK, 0.6)
	for i in 9:
		_flat(k, Vector3(-0.8 + i * 0.2, 1.07, 0.52), Vector3(0.07, 0.05, 0.24))
	for i in 9:
		k.paint(M.GOLD, 0.85).push(Vector3(-1.0 + i * 0.25, 1.2, -0.15)).cyl(0.1, 1.3 + absf(i - 4) * -0.18 + 1.0, 0.03, 9).pop()
	k.pop()
	o["room_g_ball"] = k

	# 5. Spinnenkeller
	k = _shell([Color("5f6a78"), Color("687482"), Color("4f5966"), Color("7f8a92"), Color("717c86"), Color("3f4754")], {"frame": Color("8a93a0")})
	_rail(k, "g_spider")
	for i in 3:
		var z := 3.5 + i * 3.5
		k.paint(Color("7a8593"), 0.15)
		var arc := []
		for q in 13:
			var a := PI * q / 12.0
			arc.push_back(Vector3(cos(a) * 4.85, 2.2 + sin(a) * 2.6, z))
		k.tube(arc, 0.26, 7, false)
		for s: float in [-1.0, 1.0]:
			k.push(Vector3(s * 4.8, 0, z)).cyl(0.36, 2.3, 0.05, 9).pop()
	for q: Array in [[Vector3(-W, H, 0.2), Vector3(0, 0, -90), 2.6], [Vector3(W, H, 0.2), Vector3(0, 180, -90), 2.3], [Vector3(-4.9, 0.2, 13.7), Vector3(0, 0, 0), 2.2], [Vector3(4.9, 4.9, 9.0), Vector3(0, 90, -90), 2.8], [Vector3(-4.9, 4.9, 5.0), Vector3(0, -90, -90), 2.6]]:
		_web(k, q[0], q[1], q[2])
	for i in 3:
		k.push(Vector3([-3.6, 3.7, 3.4][i], 0, [9.6, 4.2, 12.0][i]))
		k.paint(Color("9a6f52"), 0.35).lathe([Vector2(0.42, 0), Vector2(0.56, 0.5), Vector2(0.42, 1.05), Vector2(0, 1.05)], 14)
		k.paint(Color("6f7884"), 0.7)
		for y: float in [0.24, 0.8]:
			k.push(Vector3(0, y, 0)).torus(0.51, 0.035, 16, 5).pop()
		k.pop()
	for i in 6:
		k.paint(Color("f3eede"), 0.7).push(Vector3(-3.5 + (i % 3) * 0.4, 0.22, 4.0 + (i / 3) * 0.45)).sph(Vector3(0.2, 0.26, 0.2), 10, 8).pop()
	k.paint(Color("a89f8a"), 0.05).push(Vector3(-3.1, 0.05, 4.2)).torus(0.7, 0.14, 16, 6).pop()
	o["room_g_spider"] = k

	# 6. Mondgarten
	k = _shell([Color("2f3b66"), Color("2f3b66"), Color("55704f"), Color("6f9660"), Color("658b58"), Color("26305a")], {"sky": true, "frame": Color("9a93a8")})
	_carpet(k, "g_yard", Color("c9b48c"), Color("a8946f"), 1.7)
	_rail(k, "g_yard")
	k.paint(Color("fff0b8"), 0.4, 2.2).push(Vector3(-4.7, 3.7, 9.6)).sph(Vector3(0.14, 0.95, 0.95), 16, 14).pop()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 46:
		var z := rng.randf_range(0.5, 13.6)
		var s := -1.0 if i % 2 else 1.0
		k.paint(Color("fff6d0"), 0.4, 2.4)
		if i % 3 == 0:
			k.push(Vector3(rng.randf_range(-4.6, 4.6), 4.97, z)).ball(rng.randf_range(0.03, 0.06), 5).pop()
		else:
			k.push(Vector3(s * 4.96, rng.randf_range(2.4, 4.8), z)).ball(rng.randf_range(0.03, 0.06), 5).pop()
	for q: Array in [[-3.2, 3.2, 40, 0], [-3.9, 5.2, 60, 1], [-3.0, 7.0, 50, 2], [3.0, 5.6, -50, 0], [3.9, 7.4, -60, 2], [3.1, 9.6, -40, 1], [-3.4, 11.4, 45, 0], [3.9, 12.0, -50, 0]]:
		_stone(k, Vector3(q[0], 0, q[1]), q[2], q[3], Color("a9abb8"))
	for q: Array in [[4.0, 2.4, 1.0], [-4.1, 9.0, -1.0]]:
		k.paint(Color("5d4a4f"), 0.15).tube([Vector3(q[0], 0, q[1]), Vector3(q[0] + 0.2, 1.2, q[1]), Vector3(q[0] - 0.1 * q[2], 2.2, q[1] + 0.1), Vector3(q[0] - 0.9 * q[2], 3.4, q[1] + 0.3), Vector3(q[0] - 1.6 * q[2], 3.7, q[1] + 0.3)], [0.34, 0.24, 0.2, 0.12, 0.04], 8)
		k.tube([Vector3(q[0], 2.0, q[1]), Vector3(q[0] + 0.5 * q[2], 3.0, q[1] - 0.4), Vector3(q[0] + 0.4 * q[2], 4.1, q[1] - 0.8)], [0.17, 0.1, 0.03], 7)
	for s: float in [-1.0, 1.0]:
		for i in 14:
			k.paint(Color("4b4a5a"), 0.5).push(Vector3(s * 4.8, 0, 0.6 + i)).cyl(0.045, 1.5, 0.01, 5).pop()
			k.push(Vector3(s * 4.8, 1.56, 0.6 + i)).sph(Vector3(0.06, 0.14, 0.06), 6, 5).pop()
	_pumpkin(k, Vector3(-2.3, 0, 4.9), 0.34)
	_pumpkin(k, Vector3(2.4, 0, 11.0), 0.4)
	o["room_g_yard"] = k

	# 7. Blubberlabor
	k = _shell([Color("4f7a78"), Color("5a8785"), Color("8a93a0"), Color("c8d2d0"), Color("9fb0b0"), Color("3d5a60")], {"frame": Color("a9b2c6")})
	_rail(k, "g_lab", Color("c5cede"))
	for q: Array in [[-3.7, 3.6, Color("8dff6a")], [-3.7, 6.2, Color("ff9ad8")], [3.8, 11.4, Color("7fd8ff")]]:
		k.push(Vector3(q[0], 0, q[1]))
		k.paint(Color("7f8a99"), 0.7).cyl(0.85, 0.4, 0.05, 16)
		k.push(Vector3(0, 3.0, 0)).cyl(0.85, 0.35, 0.05, 16).pop()
		for i in 4:
			var a := TAU * (i + 0.5) / 4.0
			k.push(Vector3(cos(a) * 0.78, 0.3, sin(a) * 0.78)).cyl(0.05, 2.8, 0.01, 6).pop()
		k.paint(q[2], 0.8, 1.6).push(Vector3(0, 0.4, 0)).cyl(0.66, 0.35, 0.08, 14).pop()
		k.pop()
	k.push(Vector3(3.6, 0, 6.4))
	k.paint(Color("8a93a0"), 0.7).push(Vector3(0, 0.75, 0)).rbox(Vector3(1.6, 0.16, 3.0), 0.05, 1).pop()
	k.push(Vector3(0, 0, 0)).cyl(0.3, 0.75, 0.05, 10).pop()
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 4.2, 0, [9.4, 2.6][int(s > 0)]))
		k.paint(Color("6f7884"), 0.7).cyl(0.4, 0.4, 0.05, 12)
		k.paint(M.ORANGE, 0.7)
		for i in 7:
			k.push(Vector3(0, 0.55 + i * 0.26, 0)).torus(0.26, 0.07, 14, 6).pop()
		k.paint(Color("c5cede"), 0.95).push(Vector3(0, 2.6, 0)).ball(0.42, 14).pop()
		k.pop()
	for i in 8:
		k.paint([M.RED, M.SUN, M.LEAF, M.SKY][i % 4], 0.6, 1.4).push(Vector3(-4.86, 1.6 + (i % 2) * 0.35, 9.0 + (i / 2) * 0.5)).ball(0.1, 8).pop()
	k.paint(Color("6f7884"), 0.6).push(Vector3(-4.92, 2.0, 11.6)).rbox(Vector3(0.14, 1.5, 1.8), 0.04, 1).pop()
	k.paint(Color("8dff6a"), 0.6, 1.4).tube([Vector3(-4.8, 2.0, 10.9), Vector3(-4.8, 2.0, 11.3), Vector3(-4.8, 2.5, 11.45), Vector3(-4.8, 1.5, 11.65), Vector3(-4.8, 2.0, 11.8), Vector3(-4.8, 2.0, 12.3)], 0.03, 5, false)
	k.paint(Color("c5cede"), 0.8)
	for i in 3:
		k.tube([Vector3(-4.6, 4.4 - i * 0.3, 1.0), Vector3(-4.6, 4.4 - i * 0.3, 13.0)], 0.09, 6, false)
	o["room_g_lab"] = k

	# 8. Monsterzimmer
	k = _shell([Color("5f7f9f"), Color("6a8aa8"), Color("e9dfd0"), Color("c49a70"), Color("b58c64"), Color("42587a")], {"frame": Color("e9dfd0")})
	_carpet(k, "g_bed", Color("e6a35c"), Color("f6e3c2"))
	_rail(k, "g_bed")
	# Riesenbett quer, darunter ist es dunkel
	k.push(Vector3(3.2, 0, 8.4))
	k.paint(Color("8d6446"), 0.45)
	k.push(Vector3(1.6, 1.5, 0)).rbox(Vector3(0.24, 3.0, 4.6), 0.1, 2).pop()
	k.push(Vector3(0.2, 1.05, 0)).rbox(Vector3(2.9, 0.22, 4.4), 0.06, 1).pop()
	for z: float in [-2.05, 2.05]:
		k.push(Vector3(-1.1, 0, z)).cyl(0.16, 1.0, 0.04, 9).pop()
	k.paint(Color("d8637a"), 0.15).push(Vector3(-0.1, 1.42, 0)).rbox(Vector3(2.7, 0.6, 4.5), 0.28, 3).pop()
	k.paint(Color("fffaf0"), 0.15)
	for z: float in [-1.0, 1.0]:
		k.push(Vector3(1.05, 1.85, z), Vector3(0, 0, 20)).sph(Vector3(0.42, 0.26, 0.85), 14, 9).pop()
	k.pop()
	# Schrank, Bauklötze, Mond an der Decke
	k.push(Vector3(-4.2, 0, 5.4), Vector3(0, 90, 0))
	k.paint(Color("6f9a94"), 0.35).push(Vector3(0, 1.7, 0)).rbox(Vector3(2.4, 3.4, 1.2), 0.1, 2).pop()
	k.paint(Color("2a2438"), 0.1).push(Vector3(0, 1.6, 0.58)).rbox(Vector3(1.7, 2.8, 0.1), 0.04, 1).pop()
	k.pop()
	for i in 5:
		k.paint([M.RED, M.SUN, M.TEAL, M.LILAC, M.ORANGE][i], 0.4).push(Vector3(-3.4 + [0, 0.7, 0.35, 0.1, 0.9][i], [0.3, 0.3, 0.9, 0.3, 0.3][i], 11.2 + [0, 0.1, 0.05, 0.8, 0.8][i]), Vector3(0, i * 17, 0)).rbox(Vector3(0.58, 0.58, 0.58), 0.06, 1).pop()
	for i in 14:
		k.paint(Color("ffe9a0"), 0.4, 2.0).push(Vector3(sin(i * 2.4) * 4.0, 4.86, 0.9 + i * 0.92), Vector3(90, 0, 0)).prism(MeshKit.star(5, 0.17, 0.08), 0.04).pop()
	o["room_g_bed"] = k

	# 9. Knochenband
	k = _shell([Color("6e3f52"), Color("7a4a5e"), Color("4a3f5c"), Color("574a68"), Color("4c4059"), Color("352c48")], {"frame": Color("d9b45f")})
	_rail(k, "g_band")
	k.push(Vector3(3.3, 0, 7.6))
	k.paint(Color("9a6f52"), 0.45).push(Vector3(0, 0.25, 0)).rbox(Vector3(3.2, 0.5, 6.4), 0.06, 1).pop()
	for i in 8:
		k.paint(Color("ffd98a"), 0.6, 2.2).push(Vector3(-1.62, 0.34, -2.8 + i * 0.8)).ball(0.1, 7).pop()
	k.pop()
	k.paint(Color("a63f56"), 0.15)
	for i in 9:
		k.push(Vector3(4.8, 2.6, 4.0 + i * 0.9)).sph(Vector3(0.16, 2.4, 0.52), 7, 10).pop()
	for i in 3:
		k.push(Vector3(-3.6, 0, 3.4 + i * 3.6))
		k.paint(Color("6b4334"), 0.4).cyl(0.13, 0.7, 0.03, 8)
		k.push(Vector3(0, 0.7, 0)).cyl(0.75, 0.1, 0.03, 16).pop()
		k.pop()
		_candle(k, Vector3(-3.6, 0.8, 3.4 + i * 3.6), 0.26, 0.07)
	k.paint(Color("ffd98a"), 0.6, 2.0).push(Vector3(-4.9, 3.0, 7.4), Vector3(0, 90, 0)).prism(MeshKit.star(5, 0.9, 0.42), 0.1).pop()
	o["room_g_band"] = k

	# 10. Donnerboden: hinauf unters Dach und hinunter
	k = _shell([Color("75604f"), Color("826c59"), Color("5f4c3f"), Color("a5835f"), Color("97764f"), Color("4b3d35")], {"frame": Color("a5835f")})
	k.paint(Color("a5835f"), 0.3)
	var cv := HouseRooms.curve(["g_attic"])
	var ln := cv.get_baked_length()
	for i in 34:
		var a := cv.sample_baked(ln * i / 34.0)
		var b := cv.sample_baked(ln * (i + 1) / 34.0)
		if a.y > 0.06 or b.y > 0.06:
			var d := b - a
			k.paint([Color("b98658"), Color("a87648")][i % 2], 0.3).push((a + b) * 0.5 - Vector3.UP * 0.04, Vector3(-rad_to_deg(asin(d.y / d.length())), rad_to_deg(atan2(d.x, d.z)), 0)).rbox(Vector3(1.6, 0.09, d.length() * 0.9), 0.02, 1).pop()
			if i % 3 == 0:
				for s: float in [-1.0, 1.0]:
					k.paint(M.WOOD2, 0.3).rod(Vector3(a.x + s * 0.7, 0, a.z), Vector3(a.x + s * 0.7, a.y, a.z), 0.07, 6)
	_rail(k, "g_attic")
	for s: float in [-1.0, 1.0]:
		for i in 5:
			k.paint(Color("6b4c3a"), 0.25).rod(Vector3(s * 4.9, 2.4, 1.4 + i * 2.9), Vector3(s * 1.6, 4.95, 1.4 + i * 2.9), 0.13, 6)
	for z: float in [4.6, 9.4]:
		_frame(k, Vector3(4.92, 2.6, z), -90, 1.9, 1.7, Color("8d6446"), Color("6f86c8"))
		k.paint(Color("8d6446"), 0.4)
		_flat(k, Vector3(4.82, 2.6, z), Vector3(0.08, 1.6, 0.1))
		_flat(k, Vector3(4.82, 2.6, z), Vector3(0.08, 0.1, 1.8))
	for q: Array in [[-3.8, 3.0, 1.1, 10], [-3.9, 4.6, 0.8, -20], [3.9, 7.0, 1.0, 14], [-3.7, 11.6, 1.2, -8], [3.7, 12.0, 0.9, 30]]:
		k.paint(Color("c79a68"), 0.2).push(Vector3(q[0], q[2] * 0.5, q[1]), Vector3(0, q[3], 0)).rbox(Vector3.ONE * q[2], 0.05, 1).pop()
		k.paint(Color("e9d9b8"), 0.3).push(Vector3(q[0], q[2] * 0.5, q[1]), Vector3(0, q[3], 0)).rbox(Vector3(q[2] * 0.22, q[2] * 1.02, q[2] * 1.02), 0.02, 1).pop()
	_web(k, Vector3(W, H, 0.2), Vector3(0, 180, -90), 1.8)
	_web(k, Vector3(-4.9, 4.9, 8.0), Vector3(0, -90, -90), 2.0)
	o["room_g_attic"] = k


# --- Lachhaus ----------------------------------------------------------------------------------------------------------

static func _fun_rooms(o: Dictionary) -> void:
	# 1. Wackelflur
	var k := _shell([Color("ffd36b"), Color("fff1d6"), Color("ff8f7a"), Color("8fd3dc"), Color("fff1d6"), Color("ffe6b0")], {"frame": M.CORAL})
	for i in 9:
		for s: float in [-1.0, 1.0]:
			k.paint([M.CORAL, M.TEAL, M.LILAC][i % 3], 0.4).push(Vector3(s * 4.9, 2.6 + sin(i * 1.7) * 0.6, 1.0 + i * 1.5), Vector3(0, 0, 90)).torus(0.42, 0.13, 18, 7).pop()
	for i in 6:
		k.paint([M.PINK, M.SUN, M.SKY][i % 3], 0.4).push(Vector3(-3.4 + (i % 2) * 6.8, 0, 2.2 + i * 2.0)).lathe([Vector2(0.5, 0), Vector2(0.3, 0.3), Vector2(0.48, 0.7), Vector2(0.28, 1.1), Vector2(0.44, 1.5), Vector2(0.0, 1.8)], 14).pop()
	o["room_f_floor"] = k

	# 2. Drehtonne: die Tonne selbst dreht sich als eigenes Teil
	k = _shell([Color("7a63b8"), Color("8a72c6"), Color("ffc86b"), Color("6a57a0"), Color("7a66b0"), Color("5a4a96")], {"frame": M.SUN})
	k.paint(Color("fff1d6"), 0.4).push(Vector3(0, 0.02, 7.0)).rbox(Vector3(1.5, 0.12, 11.6), 0.05, 1).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.CORAL, 0.6).rod(Vector3(s * 0.72, 0.85, 1.4), Vector3(s * 0.72, 0.85, 12.6), 0.045, 7)
		for i in 7:
			k.push(Vector3(s * 0.72, 0.05, 1.6 + i * 1.8)).cyl(0.035, 0.8, 0.01, 6).pop()
	o["room_f_barrel"] = k

	# 3. Zerrspiegel
	k = _shell([Color("7fc3d6"), Color("8fd0e0"), Color("ff9db8"), Color("fff1d6"), Color("e59ab8"), Color("bfe6ee")], {"frame": M.PINK})
	_carpet(k, "f_mirror", Color("ffd36b"), M.CORAL)
	for i in 6:
		var s := -1.0 if i % 2 == 0 else 1.0
		var z := 2.6 + (i / 2) * 4.2 + (1.2 if s > 0 else 0.0)
		k.push(Vector3(s * 4.2, 0, z), Vector3(0, -90 * s, 0))
		k.paint(M.GOLD, 0.85).push(Vector3(0, 1.6, -0.62)).rbox(Vector3(2.3, 3.3, 0.2), 0.12, 2).pop()
		k.paint(Color("cfe9f2"), 0.9, 0.35).push(Vector3(0, 1.6, -0.5)).rbox(Vector3(1.9, 2.9, 0.06), 0.03, 1).pop()
		for q in 5:
			k.paint([M.CORAL, M.SUN, M.TEAL][q % 3], 0.6, 1.8).push(Vector3(-0.9 + q * 0.45, 3.34, -0.5)).ball(0.1, 8).pop()
		k.pop()
	o["room_f_mirror"] = k

	# 4. Bällebad
	k = _shell([Color("8fd3dc"), Color("a5dde4"), Color("ffd36b"), Color("5fa8b8"), Color("5fa8b8"), Color("d8f0f4")], {"frame": M.SUN})
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var cols := [M.CORAL, M.SUN, M.TEAL, M.LILAC, M.LEAF, M.PINK, M.SKY]
	for i in 330:
		var p := Vector3(rng.randf_range(-4.8, 4.8), rng.randf_range(0.24, 0.5), rng.randf_range(1.6, 12.6))
		k.paint(cols[rng.randi() % 7], 0.55).push(p).ball(rng.randf_range(0.22, 0.29), 7).pop()
	for s: float in [-1.0, 1.0]:
		for i in 5:
			k.paint(cols[i], 0.4).push(Vector3(s * 4.94, 3.0 + sin(i * 2.0) * 0.5, 2.0 + i * 2.5)).sph(Vector3(0.08, 0.5, 0.5), 14, 10).pop()
	o["room_f_balls"] = k

	# 5. Kopfüberzimmer: oben Boden, unten Decke
	k = _shell([Color("ffb7a0"), Color("ffc6b0"), Color("f6efe0"), Color("fffaf0"), Color("f3ead8"), Color("b98658")], {"frame": M.TEAL, "sky": true})
	k.push(Vector3(0, H, 0), Vector3(0, 0, 180))
	k.paint(Color("d8637a"), 0.1).push(Vector3(0, 0.03, 7.0)).cyl(2.6, 0.04, 0.01, 26).pop()
	k.paint(Color("f6e3c2"), 0.1).push(Vector3(0, 0.05, 7.0)).cyl(2.0, 0.04, 0.01, 24).pop()
	k.paint(M.WOOD, 0.4).push(Vector3(0, 0.95, 7.0)).cyl(1.15, 0.12, 0.04, 20).pop()
	k.push(Vector3(0, 0, 7.0)).cyl(0.16, 0.95, 0.04, 9).pop()
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		k.push(Vector3(cos(a) * 1.8, 0, 7.0 + sin(a) * 1.8), Vector3(0, -rad_to_deg(a) - 90, 0))
		k.paint(M.TEAL, 0.4).push(Vector3(0, 0.5, 0)).rbox(Vector3(0.75, 0.12, 0.75), 0.05, 1).pop()
		k.push(Vector3(0, 1.0, 0.36)).rbox(Vector3(0.75, 1.0, 0.1), 0.05, 1).pop()
		for q: Vector2 in [Vector2(-0.3, -0.3), Vector2(0.3, -0.3), Vector2(-0.3, 0.3), Vector2(0.3, 0.3)]:
			k.push(Vector3(q.x, 0, q.y)).cyl(0.04, 0.5, 0.01, 5).pop()
		k.pop()
		k.paint(M.WHITE, 0.7).push(Vector3(cos(a) * 0.7, 1.08, 7.0 + sin(a) * 0.7)).cyl(0.24, 0.04, 0.01, 12).pop()
	k.paint(M.SKY, 0.6).push(Vector3(0, 1.07, 7.0)).lathe([Vector2(0.2, 0), Vector2(0.3, 0.3), Vector2(0.12, 0.55), Vector2(0.18, 0.62)], 12).pop()
	for i in 5:
		k.paint([M.PINK, M.SUN, M.CORAL][i % 3], 0.3).push(Vector3(sin(i * 1.3) * 0.2, 1.85 + (i % 2) * 0.14, 7.0 + cos(i * 1.3) * 0.2)).ball(0.14, 8).pop()
	k.push(Vector3(3.9, 0, 3.0), Vector3(0, -90, 0))
	k.paint(Color("6f9a94"), 0.25).push(Vector3(0, 0.45, 0)).rbox(Vector3(2.6, 0.6, 1.0), 0.18, 3).pop()
	k.push(Vector3(0, 1.0, -0.4)).rbox(Vector3(2.6, 1.0, 0.34), 0.16, 3).pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 1.25, 0.7, 0)).rbox(Vector3(0.34, 0.8, 1.0), 0.14, 3).pop()
	k.pop()
	k.push(Vector3(-4.0, 0, 11.0), Vector3(0, 90, 0))
	k.paint(M.WOOD2, 0.4).push(Vector3(0, 0.4, 0)).rbox(Vector3(2.0, 0.8, 0.8), 0.06, 1).pop()
	k.paint(M.DARK, 0.7).push(Vector3(0, 1.35, 0)).rbox(Vector3(1.7, 1.1, 0.18), 0.08, 2).pop()
	k.paint(Color("8fe0ff"), 0.6, 1.2).push(Vector3(0, 1.35, 0.09)).rbox(Vector3(1.45, 0.86, 0.05), 0.04, 1).pop()
	k.pop()
	k.pop()
	# Bilder und Fenster stehen auf dem Kopf
	_portrait(k, Vector3(-4.9, 2.2, 5.0), 90, Color("5f9fb0"), Color("f0d2b8"), 0)
	# die Lampe steht unten auf dem Boden
	k.paint(M.GOLD, 0.7).push(Vector3(2.6, 0, 9.4)).cyl(0.03, 1.4, 0.01, 6).pop()
	k.paint(Color("ffe6a0"), 0.4, 2.0).push(Vector3(2.6, 1.4, 9.4)).lathe([Vector2(0.14, 0.5), Vector2(0.2, 0.4), Vector2(0.62, 0.0), Vector2(0.55, 0.0), Vector2(0.0, 0.1)], 18).pop()
	o["room_f_upside"] = k

	# 6. Riesentisch: plötzlich ist man winzig
	k = _shell([Color("fff1d6"), Color("ffe3c0"), Color("e59ab8"), Color("fff7ea"), Color("ef8f96"), Color("ffe9d0")], {"frame": M.CORAL})
	k.push(Vector3(-3.4, 0, 6.2))
	k.paint(M.WHITE, 0.8).push(Vector3(0, 0, 0)).cyl(1.5, 0.16, 0.06, 26).pop()
	k.paint(Color("f6dcb0"), 0.2).push(Vector3(0, 0.16, 0)).cyl(1.15, 0.9, 0.1, 26).pop()
	k.paint(Color("8a5a44"), 0.6).push(Vector3(0, 1.0, 0)).cyl(1.2, 0.3, 0.12, 26).pop()
	for i in 9:
		var a := TAU * i / 9.0
		k.push(Vector3(cos(a) * 1.13, 0.95 - (i % 3) * 0.12, sin(a) * 1.13)).sph(Vector3(0.16, 0.3, 0.16), 8, 7).pop()
		k.paint(M.CREAM, 0.3).push(Vector3(cos(a) * 0.86, 1.36, sin(a) * 0.86)).ball(0.2, 9).pop()
		k.paint(M.RED, 0.8).push(Vector3(cos(a) * 0.86, 1.6, sin(a) * 0.86)).ball(0.14, 9).pop()
		k.paint(Color("8a5a44"), 0.6)
	k.paint(M.SKY, 0.4).push(Vector3(0, 1.3, 0)).cyl(0.13, 1.3, 0.03, 10).pop()
	k.paint(Color("ffd36b"), 0.5, 2.4).push(Vector3(0, 2.8, 0)).sph(Vector3(0.13, 0.28, 0.13), 9, 8).pop()
	k.pop()
	k.push(Vector3(3.5, 0, 4.6))
	k.paint(M.TEAL, 0.7).lathe([Vector2(0.9, 0), Vector2(1.2, 0.5), Vector2(1.25, 2.2), Vector2(1.14, 2.2), Vector2(1.08, 0.6), Vector2(0, 0.3)], 24)
	k.paint(Color("a5643a"), 0.7).push(Vector3(0, 1.95, 0)).cyl(1.13, 0.05, 0.01, 22).pop()
	k.pop()
	k.paint(Color("c5cede"), 0.95).push(Vector3(3.0, 0.14, 10.2), Vector3(0, 14, 0)).rbox(Vector3(0.3, 0.16, 4.2), 0.07, 2).pop()
	k.push(Vector3(2.5, 0.16, 7.7), Vector3(0, 14, 0)).sph(Vector3(0.62, 0.16, 0.9), 16, 9).pop()
	for i in 5:
		k.paint(Color("e6b06a"), 0.3).push(Vector3([-3.2, -2.6, -3.9, 4.1, 3.9][i], 0.2, [10.6, 11.4, 11.9, 12.4, 7.2][i]), Vector3(i * 30, i * 50, 0)).rbox(Vector3(0.6, 0.34, 0.44), 0.14, 2).pop()
	k.paint(Color("ffd36b"), 0.4).push(Vector3(-3.7, 0.55, 12.4), Vector3(0, 30, 0)).prism(PackedVector2Array([Vector2(-1.0, -0.55), Vector2(1.0, -0.55), Vector2(1.0, 0.5)]), 1.0).pop()
	k.paint(Color("d9a93f"), 0.4)
	for i in 4:
		k.push(Vector3(-3.7, 0.55, 12.4), Vector3(0, 30, 0)).push(Vector3(0.1 + i * 0.22, -0.3 + (i % 2) * 0.3, 0.5)).ball(0.12, 8).pop().pop()
	o["room_f_giant"] = k

	# 7. Pustegang
	k = _shell([Color("a5d8f0"), Color("b8e2f5"), Color("fffaf0"), Color("e3f3fa"), Color("c8e6f3"), Color("e8f6fc")], {"frame": M.SKY})
	for i in 7:
		k.paint(M.WHITE, 0.3)
		for q in 3:
			k.push(Vector3((-1.0 if i % 2 else 1.0) * 4.85, 3.2 + sin(i * 2.1) * 0.7, 1.4 + i * 1.8 + (q - 1) * 0.45)).sph(Vector3(0.12, [0.3, 0.45, 0.32][q], [0.4, 0.5, 0.4][q]), 10, 8).pop()
	for s: float in [-1.0, 1.0]:
		for i in 3:
			var z := 3.0 + i * 4.0
			k.push(Vector3(s * 4.3, 0, z), Vector3(0, -90 * s, 0))
			k.paint(M.CORAL, 0.5).push(Vector3(0, 0.1, 0)).cyl(0.42, 0.14, 0.04, 14).pop()
			k.push(Vector3(0, 0.2, 0)).cyl(0.09, 1.0, 0.02, 8).pop()
			k.paint(M.WHITE, 0.6).push(Vector3(0, 1.75, 0), Vector3(90, 0, 0)).torus(0.8, 0.07, 26, 7).pop()
			k.pop()
	o["room_f_air"] = k

	# 8. Pupskissengang
	k = _shell([Color("c0a0e0"), Color("ccb0e8"), Color("8fd3a8"), Color("fff1d6"), Color("d8c4ee"), Color("ece0f8")], {"frame": M.LEAF})
	for i in 8:
		k.paint([M.PINK, M.LEAF, M.SUN][i % 3], 0.3).push(Vector3((-1.0 if i % 2 else 1.0) * 4.92, 2.7 + sin(i * 1.9) * 0.7, 1.2 + i * 1.65), Vector3(0, 90, 0)).prism(MeshKit.heart(0.5), 0.1).pop()
	o["room_f_pups"] = k

	# 9. Tortenschlacht
	k = _shell([Color("ff9db0"), Color("fff1f3"), Color("ffd36b"), Color("fff7ea"), Color("ffc3cd"), Color("ffe3e8")], {"frame": M.SUN})
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 3.9, 0, 7.0))
		k.paint(M.CORAL, 0.35).push(Vector3(0, 0.55, 0)).rbox(Vector3(1.1, 1.1, 8.6), 0.08, 1).pop()
		k.paint(M.CREAM, 0.4).push(Vector3(0, 1.14, 0)).rbox(Vector3(1.4, 0.12, 8.9), 0.05, 1).pop()
		for i in 5:
			var z := -3.6 + i * 1.8
			if i % 2 == 0:
				k.paint(Color("f0c98a"), 0.3).push(Vector3(-s * 0.25, 1.2, z)).lathe([Vector2(0.24, 0), Vector2(0.4, 0.16), Vector2(0, 0.16)], 14).pop()
				k.paint(M.WHITE, 0.3).push(Vector3(-s * 0.25, 1.36, z)).sph(Vector3(0.34, 0.2, 0.34), 12, 7).pop()
				k.paint(M.RED, 0.8).push(Vector3(-s * 0.25, 1.6, z)).ball(0.08, 8).pop()
		k.pop()
	for i in 10:
		k.paint(M.WHITE, 0.35).push(Vector3((-1.0 if i % 2 else 1.0) * 4.94, 2.2 + fmod(i * 1.37, 2.2), 0.8 + i * 1.3)).sph(Vector3(0.08, 0.4 + fmod(i * 0.31, 0.25), 0.42), 10, 8).pop()
	o["room_f_pie"] = k

	# 10. Rutschenturm: es geht hinunter
	k = _shell([Color("5f8fd6"), Color("6f9ce0"), Color("ffd36b"), Color("fff1d6"), Color("fff1d6"), Color("4f7cc4")], {"fall": 6.0, "frame": M.SUN, "sky": true})
	k.paint(Color("fff1d6"), 0.3)
	_flat(k, Vector3(0, -0.05, 0.9), Vector3(10.0, 0.1, 1.8))
	k.paint(Color("ffc86b"), 0.3)
	_flat(k, Vector3(0, -6.05, 7.0), Vector3(10.0, 0.1, 14.0))
	var cv := HouseRooms.curve(["f_slide"])
	var ln := cv.get_baked_length()
	var n := 64
	var u0 := PackedVector3Array()
	for i in n + 1:
		var p := cv.sample_baked(ln * i / n)
		var q := cv.sample_baked(minf(ln, ln * (i + 0.5) / n)) - cv.sample_baked(maxf(0.0, ln * (i - 0.5) / n))
		var side := Vector3(q.z, 0, -q.x).normalized()
		for j in 9:
			var a := PI * j / 8.0
			u0.push_back(p + side * cos(a) * 0.95 + Vector3.UP * (0.72 - sin(a) * 0.76))
	for i in n:
		var c: Color = [M.CORAL, M.SUN, M.TEAL, M.LILAC][(i / 4) % 4]
		k.paint(c, 0.7)
		for face in 2:
			var first := k.v.size()
			for e in 2:
				for j in 9:
					var a := PI * j / 8.0
					var cen := cv.sample_baked(ln * (i + e) / n) + Vector3.UP * 0.72
					var pt := u0[(i + e) * 9 + j]
					var nn := (cen - pt).normalized() * (1.0 if face == 0 else -1.0)
					k._vert(pt - nn * (0.0 if face == 0 else 0.05), nn)
			k._grid(first, 9, 2)
	for i in 5:
		var p := cv.sample_baked(ln * (0.18 + i * 0.16))
		k.paint(M.WHITE, 0.4).rod(Vector3(p.x, -6.0, p.z), p - Vector3.UP * 0.05, 0.12, 7)
	for i in 9:
		var p := cv.sample_baked(ln * (0.12 + i * 0.1))
		var q := cv.sample_baked(ln * (0.13 + i * 0.1)) - p
		k.paint([M.SUN, M.PINK, M.WHITE][i % 3], 0.6, 1.6).push(p + Vector3.UP * 1.0, Vector3(90, rad_to_deg(atan2(q.x, q.z)), 0)).torus(1.7, 0.07, 26, 6).pop()
	_gate_low(k, [Color("5f8fd6"), Color("6f9ce0"), Color("ffd36b")])
	o["room_f_slide"] = k


## Im Rutschenturm steht unter der Eingangstür noch Wand.
static func _gate_low(k: MeshKit, s: Array) -> void:
	k.paint(s[0], 0.1)
	_flat(k, Vector3(0, -3.0, 0), Vector3(10.0, 6.0, 0.2))
	for z: float in [L]:
		k.paint(s[1], 0.1)
		_flat(k, Vector3(0, 2.0, z), Vector3(10.0, 6.0, 0.2))


# --- Bewohner der Spukvilla ----------------------------------------------------------------------------------------------

const GHOST := Color("dff5ff")

static func _spook(k: MeshKit, c := GHOST, mouth := true) -> void:
	k.paint(c, 0.4, 0.8).lathe([Vector2(0.0, 0.06), Vector2(0.4, 0.0), Vector2(0.44, 0.45), Vector2(0.36, 0.85), Vector2(0.2, 1.05), Vector2(0, 1.1)], 16)
	for i in 6:
		var a := TAU * i / 6.0
		k.push(Vector3(cos(a) * 0.32, 0.0, sin(a) * 0.32)).ball(0.13, 7).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(c, 0.4, 0.8).push(Vector3(s * 0.48, 0.62, 0.12), Vector3(-30, 0, -s * 40)).sph(Vector3(0.1, 0.24, 0.1), 8, 6).pop()
		M.eye(k, Vector3(s * 0.15, 0.72, 0.33), 0.1)
		k.paint(M.PINK, 0.3, 0.4).push(Vector3(s * 0.25, 0.56, 0.36)).sph(Vector3(0.06, 0.04, 0.03), 7, 5).pop()
	if mouth:
		k.paint(M.DARK).push(Vector3(0, 0.5, 0.41)).sph(Vector3(0.08, 0.1, 0.04), 8, 6).pop()


static func _skull(k: MeshKit, p: Vector3, r: float) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * r)
	k.paint(Color("f6f0e0"), 0.4, 0.25).sph(Vector3(1.0, 0.95, 0.95), 16, 10)
	k.push(Vector3(0, -0.72, 0.28)).rbox(Vector3(1.0, 0.6, 0.9), 0.2, 2).pop()
	k.paint(M.DARK, 0.2)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.4, 0.02, 0.86)).sph(Vector3(0.28, 0.32, 0.14), 9, 7).pop()
	for i in 4:
		_flat(k, Vector3(-0.33 + i * 0.22, -0.76, 0.74), Vector3(0.04, 0.34, 0.04))
	k.push(Vector3(0, -0.3, 0.97)).sph(Vector3(0.09, 0.13, 0.04), 6, 5).pop()
	k.paint(Color("ffd36b"), 0.5, 1.6)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.4, 0.02, 0.96)).ball(0.11, 7).pop()
	k.pop()


static func _bones(k: MeshKit) -> void:
	k.paint(Color("f6f0e0"), 0.4, 0.2)
	k.rod(Vector3(0, 0.55, 0), Vector3(0, 1.15, 0), 0.05, 7)
	for i in 3:
		k.push(Vector3(0, 0.8 + i * 0.13, 0.02), Vector3(12, 0, 0), Vector3(1, 1, 0.75)).torus(0.24 - absf(i - 1) * 0.04, 0.03, 14, 5).pop()
	k.push(Vector3(0, 0.56, 0)).sph(Vector3(0.2, 0.1, 0.12), 10, 7).pop()
	for s: float in [-1.0, 1.0]:
		k.rod(Vector3(s * 0.12, 0.54, 0), Vector3(s * 0.17, 0.05, 0.02), 0.04, 6)
		k.push(Vector3(s * 0.17, 0.04, 0.09)).sph(Vector3(0.07, 0.05, 0.14), 8, 6).pop()
	_skull(k, Vector3(0, 1.45, 0.02), 0.26)


static func _arms(k: MeshKit, l: Vector3, r: Vector3) -> void:
	k.paint(Color("f6f0e0"), 0.4, 0.2)
	for q: Array in [[-0.27, l], [0.27, r]]:
		var a := Vector3(q[0], 1.08, 0)
		var b: Vector3 = q[1]
		var m := (a + b) * 0.5 + Vector3(signf(q[0]) * 0.12, -0.12, 0)
		k.tube([a, m, b], [0.04, 0.035, 0.035], 6)
		k.push(b).ball(0.065, 7).pop()


static func _ghost_actors(o: Dictionary) -> void:
	var k := MeshKit.new()
	_spook(k)
	o["house_ghost"] = k
	# Butler mit Fliege und Tablett
	k = MeshKit.new()
	_spook(k, GHOST, false)
	k.paint(M.DARK, 0.4).push(Vector3(0, 0.44, 0.42)).ball(0.05, 7).pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.12, 0.44, 0.42), Vector3(0, 0, 90)).sph(Vector3(0.08, 0.1, 0.04), 7, 6).pop()
	k.push(Vector3(0, 1.02, 0)).cyl(0.34, 0.05, 0.01, 16).pop()
	k.push(Vector3(0, 1.05, 0)).cyl(0.22, 0.34, 0.03, 16).pop()
	k.paint(M.RED, 0.4).push(Vector3(0, 1.08, 0)).cyl(0.23, 0.07, 0.01, 16).pop()
	k.paint(Color("c5cede"), 0.95).push(Vector3(0.62, 0.62, 0.34)).cyl(0.3, 0.03, 0.01, 16).pop()
	k.paint(M.LEAF, 0.8, 0.8).push(Vector3(0.62, 0.65, 0.34)).cyl(0.07, 0.2, 0.02, 9).pop()
	k.paint(M.DARK, 0.4).tube([Vector3(-0.12, 0.6, 0.4), Vector3(0, 0.57, 0.43), Vector3(0.12, 0.6, 0.4)], 0.022, 5)
	o["house_butler"] = k
	# Geist als Koch und als Ballpaar
	k = MeshKit.new()
	_spook(k)
	k.paint(M.WHITE, 0.3).push(Vector3(0, 1.0, 0)).cyl(0.22, 0.2, 0.03, 14).pop()
	for i in 5:
		var a := TAU * i / 5.0
		k.push(Vector3(cos(a) * 0.15, 1.3, sin(a) * 0.15)).ball(0.17, 9).pop()
	o["house_cook"] = k
	k = MeshKit.new()
	k.push(Vector3(0, 0, -0.44))
	_spook(k, Color("dff5ff"))
	k.paint(M.DARK, 0.5).push(Vector3(0, 1.04, 0)).cyl(0.2, 0.3, 0.02, 12).pop()
	k.pop()
	k.push(Vector3(0, 0, 0.44), Vector3(0, 180, 0))
	_spook(k, Color("ffe3f1"))
	k.paint(M.PINK, 0.5)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.13, 1.08, 0), Vector3(0, 0, s * 60)).sph(Vector3(0.08, 0.15, 0.06), 8, 6).pop()
	k.push(Vector3(0, 1.08, 0)).ball(0.05, 7).pop()
	k.pop()
	o["house_pair"] = k
	# Augen der Gemälde: schauen hinterher
	k = MeshKit.new()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.15, 0, 0), 0.085)
	o["house_eyes"] = k
	# Ritterhelm
	k = MeshKit.new()
	k.paint(Color("a9b2c6"), 0.9).push(Vector3(0, 0.24, 0)).sph(Vector3(0.27, 0.32, 0.28), 14, 10).pop()
	k.paint(M.DARK, 0.2).push(Vector3(0, 0.27, 0.25)).rbox(Vector3(0.34, 0.07, 0.08), 0.02, 1).pop()
	k.paint(Color("ffd36b"), 0.5, 2.0)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.09, 0.27, 0.28)).ball(0.035, 7).pop()
	k.paint(M.RED, 0.2).tube([Vector3(0, 0.55, 0), Vector3(0, 0.8, -0.1), Vector3(0, 0.76, -0.32), Vector3(0, 0.5, -0.42)], [0.07, 0.11, 0.1, 0.03], 8)
	o["house_helmet"] = k
	# Kronleuchter, hängt unter p
	k = MeshKit.new()
	k.paint(M.GOLD, 0.8).rod(Vector3.ZERO, Vector3(0, -0.9, 0), 0.035, 6)
	k.push(Vector3(0, -1.1, 0)).ball(0.16, 10).pop()
	k.push(Vector3(0, -1.2, 0)).torus(0.95, 0.045, 26, 6).pop()
	for i in 8:
		var a := TAU * i / 8.0
		var p := Vector3(cos(a) * 0.95, -1.2, sin(a) * 0.95)
		if i % 2 == 0:
			k.paint(M.GOLD, 0.8).rod(Vector3(0, -1.1, 0), p, 0.03, 5)
		k.push(p).cyl(0.09, 0.05, 0.01, 9).pop()
		_candle(k, p + Vector3.UP * 0.05, 0.22, 0.045)
		k.paint(Color("cfe9f2"), 0.95, 0.4).push(p - Vector3.UP * 0.2).sph(Vector3(0.045, 0.11, 0.045), 7, 6).pop()
	o["house_chandelier"] = k
	# Küche
	k = MeshKit.new()
	k.paint(Color("8a93a0"), 0.85).lathe([Vector2(0.0, 0), Vector2(0.26, 0.02), Vector2(0.3, 0.32), Vector2(0.27, 0.32), Vector2(0, 0.24)], 16)
	k.paint(M.CORAL, 0.6).push(Vector3(0, 0.36, 0)).sph(Vector3(0.3, 0.07, 0.3), 14, 6).pop()
	k.push(Vector3(0, 0.46, 0)).ball(0.05, 7).pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.33, 0.22, 0), Vector3(90, 0, 0)).torus(0.08, 0.02, 10, 5).pop()
		M.eye(k, Vector3(s * 0.1, 0.2, 0.27), 0.06)
	o["house_pot"] = k
	k = MeshKit.new()
	k.paint(M.WHITE, 0.8).lathe([Vector2(0, 0), Vector2(0.2, 0.01), Vector2(0.36, 0.07), Vector2(0.35, 0.09), Vector2(0.18, 0.03), Vector2(0, 0.03)], 18)
	k.paint(M.SKY, 0.7).push(Vector3(0, 0.075, 0)).torus(0.32, 0.018, 20, 5).pop()
	o["house_plate"] = k
	k = MeshKit.new()
	k.paint(M.WOOD, 0.4).rod(Vector3(0, 0, 0), Vector3(0.3, 1.7, 0), 0.05, 7)
	k.push(Vector3(0, -0.05, 0)).sph(Vector3(0.16, 0.24, 0.08), 10, 8).pop()
	o["house_spoon"] = k
	k = MeshKit.new()
	k.paint(Color("b8ff9a"), 0.9, 1.4).ball(0.16, 11)
	k.paint(M.WHITE, 0.9, 1.0).push(Vector3(0.06, 0.07, 0.1)).ball(0.035, 6).pop()
	o["house_bubble"] = k
	# Bücher
	k = MeshKit.new()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3.ZERO, Vector3(0, 0, s * 18))
		k.paint(Color("b0524f"), 0.4).push(Vector3(s * 0.25, 0, 0)).rbox(Vector3(0.5, 0.04, 0.62), 0.015, 1).pop()
		k.paint(Color("fff7e6"), 0.2).push(Vector3(s * 0.23, 0.05, 0)).rbox(Vector3(0.43, 0.07, 0.54), 0.02, 1).pop()
		k.paint(M.DARK, 0.1)
		for i in 4:
			_flat(k, Vector3(s * 0.23, 0.088, -0.17 + i * 0.11), Vector3(0.3, 0.004, 0.025))
		k.pop()
	o["house_book"] = k
	k = MeshKit.new()       # großes Zauberbuch, Unterteil
	k.paint(Color("6f4a8a"), 0.4).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.5, 0.1, 1.2), 0.03, 1).pop()
	k.paint(Color("fff7e6"), 0.2).push(Vector3(0, 0.2, 0.02)).rbox(Vector3(1.4, 0.24, 1.1), 0.04, 1).pop()
	k.paint(Color("d8637a"), 0.4).push(Vector3(0.1, 0.33, 0.7), Vector3(24, 0, 0)).rbox(Vector3(0.44, 0.05, 0.6), 0.02, 1).pop()
	o["house_grim"] = k
	k = MeshKit.new()       # Deckel mit Augen, Angel hinten
	k.push(Vector3(0, 0.03, 0.6))
	k.paint(Color("7d569c"), 0.4).rbox(Vector3(1.5, 0.12, 1.2), 0.04, 1)
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.32, 0.12, 0.1), 0.2, Vector3(0, 0.6, 0.6))
	k.paint(M.GOLD, 0.8)
	for q: Vector2 in [Vector2(-0.66, -0.5), Vector2(0.66, -0.5), Vector2(-0.66, 0.5), Vector2(0.66, 0.5)]:
		k.push(Vector3(q.x, 0.05, q.y)).ball(0.09, 7).pop()
	k.paint(Color("fff7e6"), 0.5)
	for i in 6:
		k.push(Vector3(-0.55 + i * 0.22, -0.04, 0.58), Vector3(0, 0, 180)).prism(PackedVector2Array([Vector2(-0.09, 0), Vector2(0.09, 0), Vector2(0, 0.17)]), 0.06).pop()
	k.pop()
	o["house_grimlid"] = k
	# Spinne mit Zylinder, hängt am Faden (Ursprung ist die Körpermitte)
	k = MeshKit.new()
	k.paint(Color("e8e6f5"), 0.4, 0.3).rod(Vector3(0, 0.5, 0), Vector3(0, 6.0, 0), 0.02, 4)
	k.paint(Color("5b4a86"), 0.35).push(Vector3(0, 0.1, -0.45)).sph(Vector3(0.75, 0.68, 0.8), 18, 12).pop()
	for i in 3:
		k.paint(M.ORANGE, 0.4).push(Vector3(0, 0.62 - i * 0.12, -0.6 - i * 0.24)).sph(Vector3(0.16, 0.1, 0.12), 9, 6).pop()
	k.paint(Color("6a57a0"), 0.35).push(Vector3(0, 0, 0.35)).sph(Vector3(0.5, 0.46, 0.46), 16, 11).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.2, 0.14, 0.72), 0.17)
		M.eye(k, Vector3(s * 0.42, 0.3, 0.55), 0.09, Vector3(s * 0.4, 0.2, 1))
		for i in 4:
			var a := deg_to_rad(28 + i * 34)
			var d := Vector3(s * sin(a), 0, cos(a))
			k.paint(Color("5b4a86"), 0.35).tube([Vector3(s * 0.3, 0, 0.2) + d * 0.1, d * 1.1 + Vector3(0, 0.65, 0), d * 1.75 + Vector3(0, -0.5, 0)], [0.1, 0.085, 0.05], 7)
			k.paint(M.SUN, 0.5).push(d * 1.75 + Vector3(0, -0.52, 0)).sph(Vector3(0.12, 0.09, 0.14), 8, 6).pop()
	k.paint(M.WHITE, 0.6).tube([Vector3(-0.18, -0.16, 0.78), Vector3(0, -0.24, 0.8), Vector3(0.18, -0.16, 0.78)], 0.03, 6)
	k.paint(M.DARK, 0.5).push(Vector3(0, 0.42, 0.3), Vector3(-8, 0, 6)).cyl(0.42, 0.05, 0.01, 16).pop()
	k.push(Vector3(0, 0.45, 0.3), Vector3(-8, 0, 6)).cyl(0.27, 0.5, 0.03, 16).pop()
	k.paint(M.RED, 0.4).push(Vector3(0, 0.48, 0.3), Vector3(-8, 0, 6)).cyl(0.285, 0.1, 0.01, 16).pop()
	o["house_spider"] = k
	k = MeshKit.new()
	k.paint(Color("6a57a0"), 0.4).push(Vector3(0, 0.22, 0)).ball(0.18, 11).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.08, 0.26, 0.15), 0.06)
		for i in 3:
			var d := Vector3(s * sin(0.8 + i * 0.6), 0, cos(0.8 + i * 0.6))
			k.paint(Color("5b4a86"), 0.3).tube([Vector3(0, 0.2, 0) + d * 0.1, d * 0.3 + Vector3(0, 0.34, 0), d * 0.44], 0.022, 5)
	o["house_spiderling"] = k
	# Fledermaus, schlägt durch Stauchen mit den Flügeln
	k = MeshKit.new()
	k.paint(Color("5a4a70"), 0.3).sph(Vector3(0.14, 0.17, 0.14), 12, 9)
	for s: float in [-1.0, 1.0]:
		k.paint(Color("5a4a70"), 0.3).push(Vector3(s * 0.08, 0.2, 0), Vector3(0, 0, -s * 14)).prism(PackedVector2Array([Vector2(-0.05, -0.06), Vector2(0.05, -0.06), Vector2(0, 0.12)]), 0.04).pop()
		M.eye(k, Vector3(s * 0.06, 0.05, 0.12), 0.042)
		k.paint(Color("7a6694"), 0.3)
		var w := PackedVector2Array([Vector2(0.08, -0.06), Vector2(0.08, 0.1), Vector2(0.4, 0.26), Vector2(0.72, 0.16), Vector2(0.62, -0.02), Vector2(0.48, 0.03), Vector2(0.38, -0.1), Vector2(0.24, -0.01)])
		if s < 0:
			for i in w.size():
				w[i].x = -w[i].x
		k.push(Vector3.ZERO, Vector3(-60, 0, 0)).prism(w, 0.025).pop()
	k.paint(M.WHITE, 0.6)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.035, -0.06, 0.13), Vector3(0, 0, 180)).prism(PackedVector2Array([Vector2(-0.015, 0), Vector2(0.015, 0), Vector2(0, 0.04)]), 0.015).pop()
	o["house_bat"] = k
	# Labor
	k = MeshKit.new()
	k.paint(Color("9ae67a"), 0.7, 0.6).push(Vector3(0, 0.42, 0)).sph(Vector3(0.5, 0.52, 0.5), 18, 12).pop()
	k.push(Vector3(0, 0.1, 0)).sph(Vector3(0.58, 0.16, 0.58), 16, 7).pop()
	M.eye(k, Vector3(0, 0.6, 0.4), 0.2)
	for s: float in [-1.0, 1.0]:
		k.paint(Color("9ae67a"), 0.7, 0.6).tube([Vector3(s * 0.18, 0.86, 0), Vector3(s * 0.28, 1.1, 0.05)], 0.035, 6)
		k.push(Vector3(s * 0.28, 1.14, 0.05)).ball(0.08, 8).pop()
	k.paint(M.DARK, 0.4).push(Vector3(0, 0.3, 0.46)).sph(Vector3(0.18, 0.07, 0.05), 10, 6).pop()
	o["house_blob"] = k
	k = MeshKit.new()       # Klotz richtet sich vom Tisch auf, Ursprung ist die Hüfte
	k.paint(Color("6f5a7a"), 0.25).push(Vector3(0, 0.55, 0)).rbox(Vector3(1.0, 1.1, 0.6), 0.16, 3).pop()
	k.paint(Color("a8c98a"), 0.3).push(Vector3(0, 1.5, 0)).rbox(Vector3(0.78, 0.86, 0.7), 0.14, 3).pop()
	k.paint(Color("3f3548"), 0.3).push(Vector3(0, 1.93, 0)).rbox(Vector3(0.84, 0.18, 0.76), 0.07, 2).pop()
	for i in 4:
		k.push(Vector3(-0.3 + i * 0.2, 1.8, 0.34), Vector3(0, 0, 180)).prism(PackedVector2Array([Vector2(-0.1, 0), Vector2(0.1, 0), Vector2(0, 0.17)]), 0.06).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.18, 1.55, 0.34), 0.13)
		k.paint(Color("8a93a0"), 0.9).push(Vector3(s * 0.45, 1.35, 0), Vector3(0, 0, 90)).cyl(0.07, 0.12, 0.02, 8).pop()
		k.paint(Color("6f5a7a"), 0.25).tube([Vector3(s * 0.55, 0.95, 0), Vector3(s * 0.7, 0.75, 0.4), Vector3(s * 0.55, 0.9, 0.85)], [0.17, 0.15, 0.13], 9)
		k.paint(Color("a8c98a"), 0.3).push(Vector3(s * 0.55, 0.92, 0.95)).sph(Vector3(0.17, 0.12, 0.2), 9, 7).pop()
	k.paint(M.WHITE, 0.5).tube([Vector3(-0.2, 1.28, 0.36), Vector3(0, 1.21, 0.39), Vector3(0.2, 1.28, 0.36)], 0.04, 6)
	k.paint(M.DARK, 0.2).rod(Vector3(0.1, 1.78, 0.36), Vector3(0.34, 1.68, 0.35), 0.015, 4)
	o["house_klotz"] = k
	k = MeshKit.new()       # Blitz zwischen den Spulen
	k.paint(Color("bfe6ff"), 0.6, 3.0).tube([Vector3.ZERO, Vector3(0.5, 0.35, 0.1), Vector3(0.8, -0.1, 0), Vector3(1.4, 0.3, -0.1), Vector3(1.7, -0.15, 0.1), Vector3(2.4, 0.1, 0)], 0.035, 5, false)
	k.tube([Vector3(0.8, -0.1, 0), Vector3(1.0, -0.5, 0.1), Vector3(1.3, -0.6, 0)], 0.022, 5, false)
	o["house_bolt"] = k
	# Monsterzimmer
	k = MeshKit.new()
	k.paint(Color("7f6ac0"), 0.2).push(Vector3(0, 0.45, 0)).sph(Vector3(0.85, 0.55, 0.55), 18, 11).pop()
	for i in 14:
		var a := PI * (i + 0.5) / 14.0
		k.push(Vector3(cos(a) * 0.8, 0.5 + sin(a) * 0.45, 0.1), Vector3(0, 0, rad_to_deg(a) - 90)).prism(PackedVector2Array([Vector2(-0.1, 0), Vector2(0.1, 0), Vector2(0, 0.22)]), 0.14).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.3, 0.72, 0.44), 0.2)
		k.paint(M.ORANGE, 0.5).push(Vector3(s * 0.6, 0.98, 0), Vector3(0, 0, -s * 25)).cyl(0.1, 0.34, 0.02, 8, 0.02).pop()
		k.paint(Color("7f6ac0"), 0.2).push(Vector3(s * 0.75, 0.14, 0.4)).sph(Vector3(0.22, 0.14, 0.24), 10, 7).pop()
	k.paint(M.DARK, 0.3).push(Vector3(0, 0.34, 0.5)).sph(Vector3(0.42, 0.14, 0.08), 14, 7).pop()
	k.paint(M.WHITE, 0.6)
	for i in 5:
		k.push(Vector3(-0.28 + i * 0.14, 0.44, 0.56), Vector3(0, 0, 180)).prism(PackedVector2Array([Vector2(-0.05, 0), Vector2(0.05, 0), Vector2(0, 0.11)]), 0.04).pop()
	o["house_monster"] = k
	k = MeshKit.new()
	k.paint(M.TEAL, 0.2).tube([Vector3(0, 0, 0.34), Vector3(0, 0.1, 0.08), Vector3(0, 0.3, 0), Vector3(0, 0.75, 0)], [0.17, 0.19, 0.17, 0.18], 12)
	for i in 2:
		k.paint(M.CORAL, 0.2).push(Vector3(0, 0.45 + i * 0.16, 0)).cyl(0.195, 0.07, 0.02, 12).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.09, 0.28, 0.2), 0.07)
	k.paint(M.PINK, 0.4).push(Vector3(0, 0.03, 0.5)).sph(Vector3(0.07, 0.02, 0.12), 8, 5).pop()
	o["house_sock"] = k
	# Knochenband
	k = MeshKit.new()
	_bones(k)
	_arms(k, Vector3(-0.3, 0.72, 0.5), Vector3(0.3, 0.72, 0.5))
	k.push(Vector3(0, 0, 0.62))
	for i in 7:
		k.paint([M.RED, M.ORANGE, M.SUN, M.LEAF, M.TEAL, M.SKY, M.LILAC][i], 0.6, 0.4).push(Vector3(-0.54 + i * 0.18, 0.62, 0)).rbox(Vector3(0.14, 0.05, 0.62 - i * 0.05), 0.02, 1).pop()
	k.paint(M.WOOD, 0.4)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.56, 0, 0)).cyl(0.035, 0.6, 0.01, 6).pop()
	k.pop()
	k.paint(M.DARK, 0.5).push(Vector3(0, 1.66, 0)).cyl(0.36, 0.04, 0.01, 14).pop()
	k.push(Vector3(0, 1.68, 0)).cyl(0.22, 0.26, 0.03, 14).pop()
	o["house_skel_xylo"] = k
	k = MeshKit.new()
	_bones(k)
	_arms(k, Vector3(-0.42, 1.32, 0.3), Vector3(0.2, 0.78, 0.34))
	k.paint(Color("a5643a"), 0.6)
	k.push(Vector3(0, 0, 0.36), Vector3(-6, 0, 8))
	k.push(Vector3(0, 0.42, 0)).sph(Vector3(0.36, 0.34, 0.14), 16, 10).pop()
	k.push(Vector3(0, 0.88, 0)).sph(Vector3(0.27, 0.27, 0.13), 16, 10).pop()
	k.paint(M.WOOD2, 0.5).push(Vector3(0, 0.95, 0.06)).rbox(Vector3(0.09, 1.2, 0.08), 0.02, 1).pop()
	k.paint(M.CREAM, 0.6)
	for i in 3:
		k.rod(Vector3(-0.03 + i * 0.03, 0.3, 0.17), Vector3(-0.03 + i * 0.03, 1.5, 0.11), 0.006, 4)
	k.pop()
	k.paint(M.RED, 0.4).push(Vector3(0, 1.64, -0.02), Vector3(-10, 0, 0)).sph(Vector3(0.28, 0.13, 0.28), 14, 7).pop()
	o["house_skel_bass"] = k
	k = MeshKit.new()
	_bones(k)
	_arms(k, Vector3(-0.36, 0.95, 0.5), Vector3(0.36, 0.95, 0.5))
	for q: Array in [[-0.42, 0.55, 0.2, M.CORAL], [0.42, 0.55, 0.2, M.TEAL], [0.0, 0.5, 0.36, M.SUN]]:
		k.push(Vector3(q[0], 0.1 if q[2] < 0.3 else 0.06, 0.62), Vector3(12, 0, 0))
		k.paint(q[3], 0.6).push(Vector3(0, 0.22, 0)).cyl(q[2], 0.32, 0.02, 14).pop()
		k.paint(M.CREAM, 0.4).push(Vector3(0, 0.54, 0)).cyl(q[2] * 0.98, 0.02, 0.005, 14).pop()
		k.pop()
	k.paint(M.GOLD, 0.95).push(Vector3(0.78, 1.0, 0.4), Vector3(10, 0, -14)).cyl(0.26, 0.02, 0.005, 14).pop()
	k.push(Vector3(0.78, 0, 0.4)).cyl(0.02, 1.0, 0.005, 5).pop()
	k.paint(M.WOOD, 0.5).rod(Vector3(-0.36, 0.95, 0.5), Vector3(-0.2, 0.82, 0.8), 0.018, 5)
	k.rod(Vector3(0.36, 0.95, 0.5), Vector3(0.2, 0.82, 0.8), 0.018, 5)
	o["house_skel_drum"] = k
	k = MeshKit.new()       # Skelett am Klavier und in der Kiste: ohne Instrument, winkt
	_bones(k)
	_arms(k, Vector3(-0.55, 1.55, 0.15), Vector3(0.55, 1.55, 0.15))
	o["house_skel"] = k
	# Kisten auf dem Dachboden: Deckel
	k = MeshKit.new()
	k.paint(Color("b98658"), 0.3).push(Vector3(0, 0.05, 0.55)).rbox(Vector3(1.24, 0.1, 1.14), 0.03, 1).pop()
	o["house_lid"] = k
	# zum Antippen: kleine Versteckgeister
	for gold in 2:
		k = MeshKit.new()
		var c: Color = [Color("c8ffd8"), Color("ffe08a")][gold]
		k.paint(c, 0.4, 1.5).lathe([Vector2(0.0, -0.34), Vector2(0.3, -0.36), Vector2(0.34, 0.0), Vector2(0.27, 0.24), Vector2(0.13, 0.37), Vector2(0, 0.4)], 14)
		for i in 5:
			var a := TAU * i / 5.0
			k.push(Vector3(cos(a) * 0.23, -0.36, sin(a) * 0.23)).ball(0.1, 6).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(c, 0.4, 1.5).push(Vector3(s * 0.37, 0.08, 0.06), Vector3(0, 0, -s * 130)).sph(Vector3(0.07, 0.18, 0.07), 7, 6).pop()
			M.eye(k, Vector3(s * 0.11, 0.12, 0.27), 0.085)
		k.paint(M.CORAL, 0.4, 0.6).push(Vector3(0, -0.06, 0.32)).sph(Vector3(0.09, 0.06, 0.03), 9, 6).pop()
		if gold:
			k.paint(M.GOLD, 0.9, 1.0)
			for i in 5:
				var a := TAU * i / 5.0
				k.push(Vector3(cos(a) * 0.12, 0.36, sin(a) * 0.12)).cyl(0.035, 0.14, 0.01, 5, 0.005).pop()
			k.push(Vector3(0, 0.36, 0)).torus(0.13, 0.025, 14, 5).pop()
		o["house_peek%d" % gold] = k


# --- Bewohner des Lachhauses ------------------------------------------------------------------------------------------------

static func _fun_actors(o: Dictionary) -> void:
	# Wackelplatte
	var k := MeshKit.new()
	k.paint(M.CORAL, 0.4).push(Vector3(0, -0.02, 0)).rbox(Vector3(2.6, 0.16, 1.1), 0.06, 1).pop()
	k.paint(M.CREAM, 0.4)
	for i in 5:
		k.push(Vector3(-1.0 + i * 0.5, 0.07, 0)).cyl(0.1, 0.015, 0.004, 10).pop()
	o["house_plank0"] = k
	k = MeshKit.new()
	k.paint(M.TEAL, 0.4).push(Vector3(0, -0.02, 0)).rbox(Vector3(2.6, 0.16, 1.1), 0.06, 1).pop()
	k.paint(M.SUN, 0.4)
	for i in 3:
		k.push(Vector3(-0.8 + i * 0.8, 0.07, 0), Vector3(90, 0, 0)).prism(MeshKit.star(5, 0.24, 0.11), 0.02).pop()
	o["house_plank1"] = k
	# Drehtonne, Achse z, innen bunt gestreift
	k = MeshKit.new()
	var segs := 24
	for i in segs:
		var c: Color = [M.CORAL, M.SUN, M.TEAL, M.LILAC, M.PINK, M.SKY][(i / 2) % 6]
		k.paint(c, 0.35)
		for q in 6:
			var tw := q * 0.36
			var first := k.v.size()
			for e in 2:
				for j in 2:
					var a := TAU * (i + e) / segs + (q + j) * 0.36
					k._vert(Vector3(cos(a) * 2.2, sin(a) * 2.2, -5.4 + (q + j) * 1.8), -Vector3(cos(a), sin(a), 0))
			k._grid(first, 2, 2)
			if i % 4 == q % 4:
				var b := TAU * (i + 0.5) / segs + tw + 0.18
				k.paint(M.WHITE, 0.4, 0.8).push(Vector3(cos(b) * 2.14, sin(b) * 2.14, -4.5 + q * 1.8), Vector3(0, 0, rad_to_deg(b) + 90)).push(Vector3.ZERO, Vector3(90, 0, 0)).prism(MeshKit.star(5, 0.26, 0.12), 0.05).pop().pop()
				k.paint(c, 0.35)
	for z: float in [-5.4, 5.4]:
		k.paint(M.GOLD, 0.7).push(Vector3(0, 0, z), Vector3(90, 0, 0)).torus(2.24, 0.12, 40, 8).pop()
	o["house_barrel"] = k
	# Bälle, die hochspritzen
	k = MeshKit.new()
	for i in 9:
		k.paint([M.CORAL, M.SUN, M.TEAL, M.LILAC, M.LEAF, M.PINK, M.SKY][i % 7], 0.55).push(Vector3(sin(i * 2.4) * 0.2 * sqrt(i), cos(i * 5.1) * 0.4, cos(i * 2.4) * 0.2 * sqrt(i))).ball(0.24, 9).pop()
	o["house_balls"] = k
	k = MeshKit.new()       # große Badeente
	k.paint(M.SUN, 0.7).push(Vector3(0, 0.5, 0)).sph(Vector3(0.7, 0.52, 0.85), 18, 12).pop()
	k.push(Vector3(0, 1.2, 0.4)).ball(0.46, 16).pop()
	k.push(Vector3(0, 0.8, -0.8), Vector3(-40, 0, 0)).sph(Vector3(0.3, 0.16, 0.36), 10, 7).pop()
	k.paint(M.ORANGE, 0.7).push(Vector3(0, 1.1, 0.86)).sph(Vector3(0.24, 0.09, 0.22), 12, 7).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.2, 1.34, 0.74), 0.1)
		k.paint(M.SUN.darkened(0.06), 0.7).push(Vector3(s * 0.66, 0.6, -0.05), Vector3(0, 0, s * 12)).sph(Vector3(0.12, 0.3, 0.5), 10, 8).pop()
	o["house_duck"] = k
	# Ventilatorflügel, Achse z
	k = MeshKit.new()
	k.paint(M.SUN, 0.5).push(Vector3(0, 0, 0.05)).ball(0.16, 10).pop()
	for i in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 90))
		k.paint([M.CORAL, M.TEAL][i % 2], 0.5).push(Vector3(0, 0.4, 0), Vector3(0, 24, 0)).sph(Vector3(0.2, 0.34, 0.03), 10, 8).pop()
		k.pop()
	o["house_fan"] = k
	k = MeshKit.new()
	k.paint(M.WHITE, 0.2).push(Vector3.ZERO, Vector3(0, 0, 70)).sph(Vector3(0.1, 0.4, 0.03), 9, 9).pop()
	k.paint(M.CORAL, 0.2).push(Vector3(-0.22, 0.08, 0), Vector3(0, 0, 70)).sph(Vector3(0.08, 0.16, 0.035), 8, 7).pop()
	k.paint(M.CREAM, 0.3).rod(Vector3(-0.42, 0.15, 0), Vector3(0.46, -0.17, 0), 0.014, 4)
	o["house_feather"] = k
	k = MeshKit.new()       # Luftschlange aus Tuch
	var pts := []
	for i in 9:
		pts.push_back(Vector3(-1.1 + i * 0.27, sin(i * 0.9) * 0.16, cos(i * 0.7) * 0.1))
	k.paint(M.LILAC, 0.2).tube(pts, [0.02, 0.09, 0.12, 0.13, 0.13, 0.13, 0.12, 0.09, 0.02], 7)
	o["house_scarf"] = k
	# Pupskissen, Ursprung am Boden, wird gestaucht
	for i in 3:
		k = MeshKit.new()
		var c: Color = [M.PINK, M.LEAF, M.SUN][i]
		k.paint(c, 0.4).push(Vector3(0, 0.42, 0)).sph(Vector3(0.95, 0.42, 0.95), 22, 11).pop()
		k.paint(c.darkened(0.12), 0.4).push(Vector3(0, 0.42, 0)).torus(0.93, 0.05, 26, 6).pop()
		k.push(Vector3(0, 0.42, -1.05)).rbox(Vector3(0.34, 0.1, 0.34), 0.04, 2).pop()
		for s: float in [-1.0, 1.0]:
			M.eye(k, Vector3(s * 0.28, 0.66, 0.62), 0.13, Vector3(0, 0.5, 1))
		k.paint(M.RED, 0.4).push(Vector3(0, 0.44, 0.93)).sph(Vector3(0.2, 0.09, 0.05), 10, 6).pop()
		o["house_cushion%d" % i] = k
	# Clown auf der Feder, Ursprung unten
	k = MeshKit.new()
	for i in 6:
		k.paint(Color("8a93a0"), 0.9).push(Vector3(0, 0.08 + i * 0.13, 0)).torus(0.2, 0.03, 14, 5).pop()
	k.paint(M.TEAL, 0.3).push(Vector3(0, 1.1, 0)).sph(Vector3(0.38, 0.42, 0.34), 16, 10).pop()
	for i in 3:
		k.paint(M.SUN, 0.5).push(Vector3(0, 0.92 + i * 0.18, 0.34 - absf(i - 1) * 0.03)).ball(0.06, 8).pop()
	for i in 10:
		var a := TAU * i / 10.0
		k.paint([M.WHITE, M.CORAL][i % 2], 0.3).push(Vector3(cos(a) * 0.3, 1.48, sin(a) * 0.3)).sph(Vector3(0.14, 0.06, 0.14), 8, 6).pop()
	k.paint(Color("ffe3cf"), 0.3).push(Vector3(0, 1.84, 0)).ball(0.36, 16).pop()
	k.paint(M.RED, 0.8).push(Vector3(0, 1.82, 0.38)).ball(0.1, 10).pop()
	k.paint(M.WHITE, 0.4).push(Vector3(0, 1.66, 0.3)).sph(Vector3(0.24, 0.1, 0.08), 12, 7).pop()
	k.paint(M.RED, 0.5).tube([Vector3(-0.17, 1.7, 0.36), Vector3(0, 1.62, 0.39), Vector3(0.17, 1.7, 0.36)], 0.025, 6)
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.14, 1.96, 0.31), 0.085)
		k.paint(M.ORANGE, 0.2)
		for i in 3:
			k.push(Vector3(s * (0.34 + i * 0.05), 1.98 - i * 0.12, -0.04)).ball(0.15, 8).pop()
		k.paint(M.TEAL, 0.3).tube([Vector3(s * 0.32, 1.28, 0), Vector3(s * 0.62, 1.4, 0.2), Vector3(s * 0.55, 1.75, 0.35)], [0.11, 0.09, 0.08], 8)
		k.paint(M.WHITE, 0.4).push(Vector3(s * 0.55, 1.82, 0.37)).ball(0.12, 9).pop()
	k.paint(M.LILAC, 0.4).push(Vector3(0, 2.14, 0), Vector3(-8, 0, 8)).cyl(0.2, 0.4, 0.02, 12, 0.02).pop()
	k.paint(M.SUN, 0.4).push(Vector3(-0.055, 2.56, -0.05)).ball(0.08, 8).pop()
	o["house_clown"] = k
	k = MeshKit.new()       # Torte
	k.paint(Color("f0c98a"), 0.3).lathe([Vector2(0.0, 0), Vector2(0.22, 0), Vector2(0.36, 0.14), Vector2(0, 0.14)], 14)
	k.paint(M.WHITE, 0.3).push(Vector3(0, 0.16, 0)).sph(Vector3(0.32, 0.18, 0.32), 12, 7).pop()
	k.paint(M.RED, 0.8).push(Vector3(0, 0.36, 0)).ball(0.07, 8).pop()
	o["house_pie"] = k
	# Maus vom Riesentisch
	k = MeshKit.new()
	k.paint(Color("b8b2c8"), 0.25).push(Vector3(0, 0.7, 0)).sph(Vector3(0.6, 0.68, 0.7), 18, 12).pop()
	k.push(Vector3(0, 1.35, 0.4)).sph(Vector3(0.46, 0.42, 0.52), 16, 11).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("b8b2c8"), 0.25).push(Vector3(s * 0.42, 1.82, 0.2), Vector3(0, -s * 15, 0)).sph(Vector3(0.36, 0.38, 0.08), 14, 10).pop()
		k.paint(M.PINK, 0.3).push(Vector3(s * 0.42, 1.82, 0.27), Vector3(0, -s * 15, 0)).sph(Vector3(0.24, 0.26, 0.05), 12, 9).pop()
		M.eye(k, Vector3(s * 0.19, 1.5, 0.8), 0.11)
		k.paint(Color("e8e4f0"), 0.25).push(Vector3(s * 0.34, 0.86, 0.62)).sph(Vector3(0.12, 0.12, 0.2), 9, 7).pop()
		k.paint(M.DARK, 0.3)
		for i in 2:
			k.rod(Vector3(s * 0.12, 1.28, 0.88), Vector3(s * 0.6, 1.22 + i * 0.16, 0.8), 0.008, 4)
	k.paint(M.PINK, 0.7).push(Vector3(0, 1.36, 0.94)).ball(0.09, 9).pop()
	k.paint(M.WHITE, 0.6).push(Vector3(0, 1.12, 0.84)).rbox(Vector3(0.14, 0.14, 0.04), 0.02, 1).pop()
	k.paint(M.PINK, 0.3).tube([Vector3(0, 0.3, -0.6), Vector3(0.5, 0.2, -1.1), Vector3(1.1, 0.4, -1.0), Vector3(1.4, 0.9, -0.7)], [0.08, 0.07, 0.05, 0.03], 7)
	k.paint(M.SUN, 0.4).push(Vector3(0, 0.86, 0.86)).prism(PackedVector2Array([Vector2(-0.3, -0.18), Vector2(0.3, -0.18), Vector2(0.3, 0.2)]), 0.24).pop()
	o["house_mouse"] = k
	k = MeshKit.new()       # Riesenhand mit Löffel kommt von oben
	k.paint(Color("ffdcc2"), 0.3).push(Vector3(0, 0, 0)).sph(Vector3(0.9, 0.55, 0.8), 18, 12).pop()
	for i in 4:
		k.tube([Vector3(-0.6 + i * 0.4, -0.1, 0.6), Vector3(-0.62 + i * 0.41, -0.35, 1.05), Vector3(-0.55 + i * 0.37, -0.8, 1.0)], [0.22, 0.21, 0.18], 9)
	k.tube([Vector3(0.75, -0.1, 0.1), Vector3(1.05, -0.5, 0.5), Vector3(0.7, -0.85, 0.8)], [0.24, 0.22, 0.18], 9)
	k.paint(M.CORAL, 0.2).tube([Vector3(0, 0.2, -0.4), Vector3(0, 1.6, -1.2), Vector3(0, 4.4, -1.8)], [0.72, 0.95, 1.1], 14)
	k.paint(M.CREAM, 0.3).push(Vector3(0, 0.42, -0.55), Vector3(-30, 0, 0)).torus(0.72, 0.16, 20, 8).pop()
	k.paint(Color("c5cede"), 0.95).rod(Vector3(0, -0.6, 1.0), Vector3(0, -2.0, 1.3), 0.1, 8)
	k.push(Vector3(0, -2.4, 1.36)).sph(Vector3(0.4, 0.55, 0.12), 14, 9).pop()
	o["house_hand"] = k
	# Katze auf dem Kopf im Kopfüberzimmer nutzt pet_cat
	# zum Antippen: freche rote Nasen
	for gold in 2:
		k = MeshKit.new()
		k.paint([M.RED, M.GOLD][gold], 0.9, 0.9).ball(0.3, 18)
		k.paint(M.WHITE, 0.9, 1.0).push(Vector3(0.11, 0.13, 0.21)).ball(0.05, 7).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(M.WHITE, 0.4, 0.3).push(Vector3(s * 0.16, 0.36, 0.06)).ball(0.14, 11).pop()
			k.paint(M.DARK, 0.8).push(Vector3(s * 0.16, 0.38, 0.17)).ball(0.065, 8).pop()
			k.paint([M.CORAL, M.SUN][gold], 0.5, 0.4).push(Vector3(s * 0.15, -0.36, 0.1)).sph(Vector3(0.13, 0.08, 0.2), 10, 7).pop()
		k.paint(M.WHITE, 0.6, 0.5).tube([Vector3(-0.13, -0.09, 0.27), Vector3(0, -0.15, 0.27), Vector3(0.13, -0.09, 0.27)], 0.022, 5)
		if gold:
			k.paint(M.GOLD, 0.9, 1.0).push(Vector3(0, 0.6, 0)).prism(MeshKit.star(5, 0.17, 0.08), 0.06).pop()
		o["house_nose%d" % gold] = k
