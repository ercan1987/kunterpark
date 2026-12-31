class_name ModelsWildDeco
extends RefCounted
## Baum, Tanne, Heckenhase, Palme und Riesenpilz im Kleid jedes Landes. Alle passen auf eine Kachel.
## Sie heißen deco_<sache>__<land>, dazu world_tree__<land> für die Baumgruppe auf dem Vorplatz.

const W := preload("res://scripts/gfx/models_wild.gd")
const M := preload("res://scripts/gfx/models.gd")
const J := preload("res://scripts/gfx/models_wild_jungle.gd")
const S := preload("res://scripts/gfx/models_wild_snow.gd")
const D := preload("res://scripts/gfx/models_wild_desert.gd")
const C := preload("res://scripts/gfx/models_wild_cloud.gd")
const U := preload("res://scripts/gfx/models_wild_deep.gd")
const N := preload("res://scripts/gfx/models_wild_dino.gd")
const H := preload("res://scripts/gfx/models_wild_spuk.gd")
const K := preload("res://scripts/gfx/spuk_kit.gd")
const F := preload("res://scripts/gfx/models_film.gd")
const SNOW := Color("ffffff")
const SHADE := Color("cfe2fa")


static func add(o: Dictionary) -> void:
	var was := MeshKit.recolor
	MeshKit.recolor = false
	o["deco_tree__jungle"] = _jungle_tree()
	o["deco_pine__jungle"] = _size(J._treefern(), 1.12)
	o["deco_palm__jungle"] = _jungle_palm()
	o["deco_mushroom__jungle"] = _shroom([Color("ff8a2e"), Color("ffd23e")], Color("d9c49a"), Color("fff3b0"), 0.25)
	o["deco_tree__snow"] = _snow_tree()
	o["deco_pine__snow"] = _snow_pine()
	o["deco_palm__snow"] = _ice_palm()
	o["deco_mushroom__snow"] = _snow_shroom()
	o["deco_tree__desert"] = _acacia()
	o["deco_pine__desert"] = _size(D._saguaro(), 0.58)
	o["deco_palm__desert"] = _dates()
	o["deco_mushroom__desert"] = _shroom([Color("cf6a3c"), Color("eba56a")], Color("e6c48c"), Color("2fb8a8"), 0.0)
	o["deco_tree__cloud"] = _size(C._floss(0), 0.44)
	o["deco_pine__cloud"] = _sugar_pine()
	o["deco_palm__cloud"] = _candy_palm()
	o["deco_mushroom__cloud"] = _shroom([C.CANDY[0], C.CANDY[3]], Color("fff3fa"), Color("ffffff"), 0.12)
	o["deco_tree__deep"] = _coral_tree()
	o["deco_pine__deep"] = _kelp_pine()
	o["deco_palm__deep"] = _sea_palm()
	o["deco_mushroom__deep"] = _jelly()
	o["deco_hedge__jungle"] = _bunny("jungle", J.G2, J.G4)
	o["deco_hedge__snow"] = _bunny("snow", SHADE, SNOW)
	o["deco_hedge__desert"] = _bunny("desert", D.CAC, D.CAC2)
	o["deco_hedge__cloud"] = _bunny("cloud", Color("e2d4fa"), Color("fffafd"))
	o["deco_hedge__deep"] = _bunny("deep", Color("ff7a9c"), Color("ffc0b0"))
	o["deco_tree__dino"] = _umbrella()
	o["deco_pine__dino"] = N._horsetail(3, 2.9)
	o["deco_palm__dino"] = _size(N._cycad(), 1.0)
	o["deco_mushroom__dino"] = _shroom([Color("d9683c"), Color("f3b13f")], Color("e9c99a"), Color("fff3d8"), 0.08)
	o["deco_hedge__dino"] = _bunny("dino", DressDino.FERN.darkened(0.15), DressDino.FERN2)
	K.fine = 0.6
	o["deco_tree__spuk"] = _size(H._crook(5.2, 0, 0.0), 0.62)
	o["deco_pine__spuk"] = _corn_stack()
	o["deco_palm__spuk"] = _lolly_palm()
	o["deco_mushroom__spuk"] = _shroom([Color("7c55b8"), Color("b795e8")], Color("fff4e0"), Color("c9f56a"), 0.30)
	o["deco_hedge__spuk"] = _bunny("spuk", H.P0, H.P1)
	o["deco_tree__xmas"] = ModelsWildXmas._fir(3.5, 2, 1.0)
	o["deco_pine__xmas"] = ModelsWildXmas._fir(3.0, 0, 2.0)
	o["deco_palm__xmas"] = _cane_palm()
	o["deco_mushroom__xmas"] = _snowglobe()
	o["deco_hedge__xmas"] = _bunny("xmas", ModelsWildXmas.T0, ModelsWildXmas.T1)
	K.fine = 1.0
	for land: String in ["jungle", "snow", "desert", "cloud", "deep", "dino", "spuk", "xmas"]:
		o["world_tree__" + land] = o["deco_tree__" + land]
	MeshKit.recolor = was


static func _size(k: MeshKit, s: float) -> MeshKit:
	for i in k.v.size():
		k.v[i] *= s
	return k


# --- Dschungel -----------------------------------------------------------------------------------------------------

static func _jungle_tree() -> MeshKit:             ## kleiner Urwaldriese mit Stelzwurzeln, Lianen und Orchideen
	var k := _size(J._mid(), 0.42)
	for i in 7:
		var a := i * 2.4
		var c := Vector3(cos(a) * (0.35 + 0.5 * absf(sin(i * 1.7))), 2.55 + 0.30 * sin(i * 2.1), sin(a) * (0.35 + 0.5 * absf(sin(i * 1.7))) + 0.05)
		for j in 5:
			W.leaf(k, c, a + j * 1.256, 0.24, 0.08, 0.10, 0.05, J.HOT[i % 5], (J.HOT[i % 5] as Color).lightened(0.45), 2)
		k.paint(Color("fff0a0"), 0.3, 0.2).push(c + Vector3(0, 0.05, 0)).ball(0.045, 6).pop()
	return k


static func _jungle_palm() -> MeshKit:
	var k := J._palm(3.0, 9, 1.55)
	for i in 6:                                       # Farnkranz am Fuß
		W.leaf(k, Vector3(0, 0.02, 0), i * 1.05, 0.62, 0.12, 0.45, 0.35, J.G1, J.G4, 4, 0.35)
	J._liana(k, Vector3(0.38, 2.5, 0.25), 1.6, 1.0)
	return k


# --- Eisland -------------------------------------------------------------------------------------------------------

static func _snow_tree() -> MeshKit:               ## Apfelbaum im Winter: dicke Schneehauben, rote Äpfel, Eiszapfen
	var k := MeshKit.new()
	k.paint(Color("6a4d44"), 0.05).tube([Vector3(0, -0.1, 0), Vector3(0.06, 0.7, 0), Vector3(0, 1.5, 0.03)], [0.21, 0.15, 0.13], 8, false)
	var blobs := [[0.0, 2.35, 0.0, 0.78], [0.62, 1.88, 0.15, 0.52], [-0.60, 1.95, -0.12, 0.55], [0.05, 1.82, 0.62, 0.50], [-0.05, 1.90, -0.60, 0.50]]
	for i in blobs.size():
		var e: Array = blobs[i]
		var p := Vector3(e[0], e[1], e[2])
		k.paint(Color("6a4d44"), 0.05).tube([Vector3(0, 1.2, 0), p - Vector3(0, 0.2, 0)], [0.09, 0.05], 5, false)
		k.paint(Color("2f6f66"), 0.10).push(p - Vector3(0, 0.12, 0)).sph(Vector3(e[3], float(e[3]) * 0.72, e[3]), 13, 8).pop()
		_cap(k, p, float(e[3]) * 1.07, 0.60)
	for i in 9:
		var a := i * 2.4
		var r := 0.55 + 0.48 * absf(sin(i * 1.3))
		k.paint(Color("e8413c"), 0.75).push(Vector3(cos(a) * r, 1.62 + 0.12 * sin(i * 2.0), sin(a) * r)).ball(0.105, 8).pop()
	for i in 8:
		var a := i * 0.8 + 0.3
		k.paint(S.I2, 0.95, 0.15).push(Vector3(cos(a) * 0.92, 1.72, sin(a) * 0.92), Vector3(180, 0, 0)).cyl(0.04, 0.24 + 0.12 * (i % 3), 0.0, 5, 0.004).pop()
	_heap(k, 0.62, 0.20)
	return k


## Schneehaube auf einer Kugel, mit welligem Rand
static func _cap(k: MeshKit, p: Vector3, r: float, share: float) -> void:
	k.push(p)
	W.sheet(k, 16, 5, func(u: float, w: float) -> Vector3:
		var a := u * TAU
		var b := w * PI * (share + 0.07 * sin(a * 5.0) * w)
		return Vector3(sin(b) * cos(a), cos(b) * 0.80, sin(b) * sin(a)) * r * (1.0 - 0.10 * smoothstep(0.85, 1.0, w)), func(_u: float, _w: float, _p: Vector3, n: Vector3) -> Color:
			return SHADE.lerp(SNOW, clampf(n.y * 0.9 + 0.35 - n.x * 0.2, 0.0, 1.0)), true, false, 0.12)
	k.pop()


static func _heap(k: MeshKit, r: float, h: float) -> void:
	W.hill(k, Vector2(r, r), 3, 12, func(x: float, z: float) -> float: return h * maxf(0.0, 1.0 - (x * x + z * z) / (r * r)) - 0.02, S._snowy, 0.12)


static func _snow_pine() -> MeshKit:               ## verschneite Tanne mit bunten Lichtern und Stern
	var k := _size(S._fir(2), 1.08)
	var lamps := [Color("ff5a5a"), Color("ffd24a"), Color("5ac8ff"), Color("7ae07a"), Color("ff8ad0")]
	for i in 20:
		var t := i / 19.0
		var a := t * TAU * 2.6
		var r := lerpf(0.98, 0.20, t)
		k.paint(lamps[i % 5], 0.6, 0.75).push(Vector3(cos(a) * r, 0.42 + t * 2.0, sin(a) * r)).ball(0.065, 7).pop()
	k.paint(Color("ffd24a"), 0.7, 0.6).push(Vector3(0, 3.18, -0.05)).prism(MeshKit.star(5, 0.27, 0.12), 0.10).pop()
	_heap(k, 0.66, 0.16)
	return k


static func _ice_palm() -> MeshKit:                ## Palme aus Eis: durchsichtig blaue Wedel mit Schneerücken
	var k := MeshKit.new()
	var tr := []
	var rr := []
	for i in 9:
		var t := i / 8.0
		tr.push_back(Vector3(0.45 * t * t, 2.45 * t - 0.1, 0.0))
		rr.push_back(lerpf(0.17, 0.09, t) + (0.025 if i % 2 else 0.0))
	k.paint(S.I1.lerp(S.I2, 0.4), 0.9, 0.10).tube(tr, rr, 8, false)
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		W.leaf(k, tr[8], a, 1.25, 0.23, 0.42, 0.75, S.I0.lerp(S.I1, 0.6), S.I2, 8, 0.45)
		W.leaf(k, tr[8] + Vector3(0, 0.035, 0), a, 0.95, 0.085, 0.42, 0.42, SNOW, SNOW, 5)
	for i in 3:
		k.paint(SNOW, 0.15).push((tr[8] as Vector3) + Vector3(cos(i * 2.1) * 0.15, -0.12, sin(i * 2.1) * 0.15)).ball(0.12, 9).pop()
	_heap(k, 0.6, 0.22)
	return k


static func _snow_shroom() -> MeshKit:
	var k := _shroom([Color("d8455a"), Color("ff8a8a")], Color("f4efe6"), Color("ffffff"), 0.0)
	_cap(k, Vector3(0, 1.38, 0), 0.92, 0.36)
	_heap(k, 0.75, 0.18)
	return k


# --- Wüste ---------------------------------------------------------------------------------------------------------

static func _acacia() -> MeshKit:                  ## Schirmakazie mit Wüstenrosen
	var k := MeshKit.new()
	var bark := Color("8a5f42")
	k.paint(bark, 0.06).tube([Vector3(0, -0.1, 0), Vector3(0.12, 0.6, 0.02), Vector3(-0.05, 1.25, 0)], [0.21, 0.13, 0.12], 7, false)
	var tops := [[0.72, 2.25, 0.2, 0.62], [-0.70, 2.42, 0.05, 0.66], [0.0, 2.62, -0.35, 0.70], [0.05, 2.15, 0.70, 0.52]]
	var blobs := []
	for e: Array in tops:
		k.paint(bark, 0.06).tube([Vector3(-0.05, 1.15, 0), Vector3(float(e[0]) * 0.55, 1.75, float(e[2]) * 0.55), Vector3(e[0], e[1], e[2])], [0.10, 0.065, 0.035], 5, false)
		blobs.push_back([Vector3(e[0], e[1], e[2]), e[3]])
	F._crown(k, blobs, 170, 0.42, Color("5b7a3e"), Color("c9cf6a"), 8, 0.34)
	for i in 8:
		var a := i * 2.4
		k.paint([Color("ff7a4a"), Color("ff4f8a")][i % 2], 0.25, 0.1).push(Vector3(cos(a) * (0.3 + 0.08 * i), 2.72 - 0.03 * i, sin(a) * (0.3 + 0.08 * i))).sph(Vector3(0.09, 0.06, 0.09), 7, 5).pop()
	W.hill(k, Vector2(0.62, 0.58), 3, 11, func(x: float, z: float) -> float: return 0.16 * maxf(0.0, 1.0 - (x * x + z * z) / 0.36) - 0.02, func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return D._sandy(p, n), 0.05)
	return k


static func _dates() -> MeshKit:                   ## Dattelpalme mit prallen Fruchtständen
	var k := J._palm(2.9, 10, 1.5)
	for i in 4:
		var a := i * 1.57 + 0.4
		var c := Vector3(0.46 + cos(a) * 0.30, 2.42, 0.03 + sin(a) * 0.30)
		for j in 9:
			k.paint(Color("d9772e").lerp(Color("8a3f1c"), 0.25 * (j % 3)), 0.6).push(c + Vector3(cos(j * 2.4) * 0.07, -0.05 * j, sin(j * 2.4) * 0.07)).sph(Vector3(0.05, 0.07, 0.05), 6, 5).pop()
	W.hill(k, Vector2(0.6, 0.6), 3, 11, func(x: float, z: float) -> float: return 0.18 * maxf(0.0, 1.0 - (x * x + z * z) / 0.36) - 0.02, func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return D._sandy(p, n), 0.05)
	return k


# --- Wolken --------------------------------------------------------------------------------------------------------

static func _sugar_pine() -> MeshKit:              ## Baisertanne: Sahnetupfen in Pastell, goldener Stern
	var k := MeshKit.new()
	k.paint(Color("fff3e0"), 0.4).cyl(0.13, 0.5, 0.03, 10)
	var y := 0.34
	for i in 5:
		var r := 0.88 - 0.155 * i
		var c: Color = C.CANDY[[0, 1, 4, 3, 2][i]].lerp(Color.WHITE, 0.30)
		k.push(Vector3(0, y, 0), Vector3(0, i * 20, 0))
		k.paint(c, 0.30).lathe([Vector2(0.05, 0.0), Vector2(r * 0.94, 0.02), Vector2(r, 0.13), Vector2(r * 0.72, 0.32), Vector2(r * 0.40, 0.55), Vector2(0.05, 0.68)], 20, [c.darkened(0.12), c.darkened(0.06), c, c.lightened(0.25), Color.WHITE, Color.WHITE])
		for j in 9 - i:
			var a := TAU * j / (9 - i)
			k.paint(Color.WHITE, 0.25).push(Vector3(cos(a) * r * 0.96, 0.08, sin(a) * r * 0.96)).ball(0.10 - 0.008 * i, 7).pop()
		k.pop()
		y += 0.50 - 0.02 * i
	k.paint(C.GOLD, 0.7, 0.5).push(Vector3(0, y + 0.38, -0.05)).prism(MeshKit.star(5, 0.26, 0.12), 0.10).pop()
	return k


static func _candy_palm() -> MeshKit:              ## Zuckerstangenpalme mit Regenbogenwedeln
	var k := MeshKit.new()
	for i in 16:
		var t := i / 15.0
		k.paint(Color("fffafc") if i % 2 else C.CANDY[0], 0.7).push(Vector3(0.40 * t * t, 2.35 * t, 0), Vector3(0, 0, -20 * t)).cyl(0.15 - 0.05 * t, 0.20, 0.02, 10).pop()
	var top := Vector3(0.42, 2.48, 0)
	for i in 9:
		var c: Color = C.BOW[i % 6]
		W.leaf(k, top, TAU * i / 9.0, 1.28, 0.21, 0.45, 0.72, c.lerp(Color.WHITE, 0.15), c.lerp(Color.WHITE, 0.55), 6, 0.0, 0.35)
	for i in 4:
		k.paint(C.CANDY[i + 1], 0.8).push(top + Vector3(cos(i * 1.6) * 0.17, -0.14, sin(i * 1.6) * 0.17)).ball(0.12, 9).pop()
	C.puffs(k, [[Vector3(0.05, 0.06, 0.0), Vector3(0.42, 0.18, 0.38)], [Vector3(-0.32, 0.05, 0.16), Vector3(0.24, 0.13, 0.22)], [Vector3(0.34, 0.04, 0.24), Vector3(0.22, 0.12, 0.20)]], 0.0, 0.3, 10)
	return k


# --- Meer ----------------------------------------------------------------------------------------------------------

static func _coral_tree() -> MeshKit:              ## Korallenbaum mit Perlen in den Zweigen
	var k := MeshKit.new()
	W.rockball(k, Vector3(0, 0.05, 0), Vector3(0.55, 0.22, 0.50), U.ROCK, 2.0, 9, U.ROCK2)
	for i in 5:
		var a := i * 1.26
		U.branch(k, Vector3(cos(a) * 0.10, 0.12, sin(a) * 0.10), Vector3(cos(a) * 0.32, 1.0, sin(a) * 0.32).normalized(), 0.98, 0.115, [U.REEF[2], U.REEF[5], U.REEF[0]][i % 3], 3, i * 0.71 + 0.3)
	for i in 8:
		var a := i * 2.4
		k.paint(Color("fff6ff"), 1.0, 0.25).push(Vector3(cos(a) * (0.35 + 0.05 * i), 2.0 + 0.10 * sin(i * 1.9), sin(a) * (0.35 + 0.05 * i))).ball(0.085, 9).pop()
	return k


static func _kelp_pine() -> MeshKit:               ## Tangtanne: Kränze aus Blättern um eine Säule voller Luftblasen, Seestern obenauf
	var k := MeshKit.new()
	k.paint(U.K1.darkened(0.15), 0.2).tube([Vector3(0, -0.1, 0), Vector3(0.03, 1.4, 0), Vector3(0, 2.8, 0)], [0.13, 0.10, 0.05], 7, false)
	for ring in 7:
		var t := ring / 6.0
		var n := 10 - ring
		for i in n:
			W.leaf(k, Vector3(0, 0.30 + t * 2.35, 0), TAU * i / n + ring * 0.5, lerpf(1.02, 0.32, t), 0.17 - 0.05 * t, 0.30, 0.34 - 0.16 * t, U.K0.lerp(U.K1, 0.4), U.K1.lerp(U.K2, 0.25 + 0.65 * t), 5, 0.0, 0.25)
		k.paint(U.REEF[ring % 7], 0.7, 0.15).push(Vector3(cos(ring * 2.4) * lerpf(0.70, 0.22, t), 0.42 + t * 2.30, sin(ring * 2.4) * lerpf(0.70, 0.22, t))).ball(0.085, 8).pop()
	k.paint(Color("ff9a3e"), 0.35, 0.15).push(Vector3(0, 2.98, -0.06)).prism(MeshKit.star(5, 0.30, 0.13), 0.12).pop()
	return k


static func _sea_palm() -> MeshKit:                ## Federstern auf hohem Stiel
	var k := MeshKit.new()
	for i in 9:
		var t := i / 8.0
		k.paint(Color("ffd9a0") if i % 2 else Color("ffb46a"), 0.25).push(Vector3(0.38 * t * t, 2.25 * t, 0)).cyl(0.14 - 0.04 * t, 0.30, 0.05, 9).pop()
	var top := Vector3(0.40, 2.48, 0)
	for i in 11:
		var c: Color = [Color("ff5a8a"), Color("ff8a4a"), Color("c86bff")][i % 3]
		W.leaf(k, top, TAU * i / 11.0, 1.18, 0.17, 0.72 if i % 2 else 0.40, 0.70, c, c.lightened(0.45), 9, 0.55)
	k.paint(Color("ffe08a"), 0.3).push(top).ball(0.16, 10).pop()
	W.rockball(k, Vector3(0, 0.03, 0), Vector3(0.48, 0.18, 0.44), U.ROCK, 5.0, 8, U.ROCK2)
	return k


static func _jelly() -> MeshKit:                   ## Quallenpilz
	var k := _shroom([Color("8a6bff"), Color("ff8ad8")], Color("e8dcff"), Color("d8fbff"), 0.35)
	for i in 10:
		var a := TAU * i / 10.0
		k.paint(Color("ffb8ea"), 0.4, 0.2).tube([Vector3(cos(a) * 0.86, 1.16, sin(a) * 0.86), Vector3(cos(a + 0.2) * 0.92, 0.92, sin(a + 0.2) * 0.92), Vector3(cos(a) * 0.80, 0.66 - 0.12 * (i % 2), sin(a) * 0.80)], [0.045, 0.035, 0.015], 5, false)
	return k


# --- Dinoland ------------------------------------------------------------------------------------------------------

static func _umbrella() -> MeshKit:                ## kleine Schirmaraukarie mit Gesicht
	var k := _size(N._arau(15.0, 0), 0.215)
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.11, 0.86, 0.17), 0.075)
	M.smile(k, Vector3(0, 0.68, 0.20), 0.08, 0.014, 0.02)
	return k


# --- Halloweenland ---------------------------------------------------------------------------------------------------

static func _corn_stack() -> MeshKit:              ## zusammengebundene Maisgarbe mit Kürbis und Hut
	var k := MeshKit.new()
	for i in 16:
		var a := TAU * i / 16.0
		var d := Vector3(cos(a), 0, sin(a))
		k.paint([H.G1, H.G2, H.L2][i % 3], 0.1).tube([d * 0.62, d * 0.20 + Vector3(0, 1.45, 0), d * 0.52 + Vector3(0, 2.35 + 0.15 * sin(i * 2.0), 0)], [0.09, 0.07, 0.03], 6)
		W.leaf(k, d * 0.42 + Vector3(0, 1.75, 0), a, 0.55, 0.07, 0.25, 0.35, H.G1, H.G2, 4)
		if i % 4 == 0:
			k.paint(H.L2, 0.4).push(d * 0.46 + Vector3(0, 0.85, 0), Vector3(sin(a) * -14, 0, cos(a) * 14)).sph(Vector3(0.10, 0.26, 0.10), 9, 7).pop()
	k.paint(K.RUSTY, 0.2).push(Vector3(0, 1.45, 0)).torus(0.27, 0.075, 18, 7).pop()
	K.pumpkin(k, Vector3(0.52, 0.0, 0.52), 0.30, K.ORANGE, 1, 30.0, true, 20)
	K.pumpkin(k, Vector3(-0.50, 0.0, 0.56), 0.20, K.GOLD, 0, 0.0, true, 20)
	return k


static func _lolly_palm() -> MeshKit:              ## Lutscherpalme: geringelter Stamm, oben Lutscher und Bonbons
	var k := MeshKit.new()
	k.paint(K.CREAM, 0.5)
	var pts := [Vector3(0, 0, 0), Vector3(0.10, 0.9, 0), Vector3(-0.04, 1.8, 0), Vector3(0.12, 2.5, 0)]
	K.hose(k, pts, [0.20, 0.15, 0.13, 0.12], 11)
	var c := K.soft(pts, 5)
	for i in range(0, c.size() - 1):
		k.paint([K.ORANGE, K.PLUM][i % 2], 0.5).push((c[i] as Vector3) + Vector3(0, 0.05, 0)).torus(lerpf(0.19, 0.12, i / 15.0), 0.045, 14, 6).pop()
	for i in 7:
		var a := TAU * i / 7.0
		k.push(Vector3(0.12, 2.45, 0), Vector3(0, -rad_to_deg(a), 0))
		K.lolly(k, Vector3.ZERO, 0.62, 0.27, [K.PINK, K.SLIME, K.ORANGE, K.PLUM, K.TEAL, K.GOLD, K.RUSTY][i], K.CREAM, Vector3(0, 0, -62 - 14 * (i % 2)))
		k.pop()
	K.candy(k, Vector3(0.12, 2.62, 0), 0.22, K.PINK)
	return k


# --- überall -------------------------------------------------------------------------------------------------------

## Der freundliche Riesenpilz: Hut in zwei Farben, Punkte, leuchtet ein wenig
static func _shroom(hat: Array, stem: Color, dots: Color, glow: float) -> MeshKit:
	var k := MeshKit.new()
	var a0: Color = hat[0]
	var a1: Color = hat[1]
	k.paint(stem, 0.25).lathe([Vector2(0.42, 0), Vector2(0.34, 0.3), Vector2(0.28, 0.9), Vector2(0.34, 1.25)], 16)
	var first := k.v.size()
	k.paint(a0, 0.55, glow * 0.5).push(Vector3(0, 1.15, 0)).lathe([Vector2(0.3, 0.02), Vector2(0.95, 0.0), Vector2(1.02, 0.08), Vector2(0.95, 0.36), Vector2(0.66, 0.68), Vector2(0.3, 0.84), Vector2(0, 0.88)], 26).pop()
	for i in range(first, k.v.size()):
		k.c[i] = a0.lerp(a1, smoothstep(1.35, 1.98, k.v[i].y)).darkened(0.22 * clampf(-k.n[i].y, 0.0, 1.0))
	for i in 9:
		var a := i * 2.4
		var r := 0.25 + (i % 3) * 0.28
		k.paint(dots, 0.4, glow).push(Vector3(cos(a) * r, 2.03 - r * r * 0.62, sin(a) * r)).sph(Vector3(0.14, 0.07, 0.14), 10, 6).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.12, 0.78, 0.26), 0.075)
	M.smile(k, Vector3(0, 0.6, 0.3), 0.08, 0.014, 0.02)
	return k


## Der Heckenhase, geschnitten aus dem, was im Land wächst
static func _bunny(land: String, low: Color, high: Color) -> MeshKit:
	var k := MeshKit.new()
	var pot: Color = {"jungle": Color("8a5a3a"), "snow": Color("7fc4ee"), "desert": Color("cf6a3c"), "cloud": Color("ffb6d8"), "deep": Color("ffe0b0"), "dino": Color("b5825c"), "spuk": Color("f5872e"), "xmas": Color("e8434a")}[land]
	k.paint(pot, 0.4).cyl(0.42, 0.4, 0.05, 18, 0.55)
	var body := func(p: Vector3, r: Vector3, segs: int) -> void:
		var first := k.v.size()
		k.paint(low, 0.12).push(p).sph(r, segs, segs * 2 / 3).pop()
		for i in range(first, k.v.size()):
			var rib := 0.0
			if land == "desert":                          # Rippen wie ein Kaktus
				rib = 0.5 * absf(sin(atan2(k.v[i].z - p.z, k.v[i].x - p.x) * segs * 0.5))
			k.c[i] = low.lerp(high, clampf(k.n[i].y * 0.55 + 0.45 - k.n[i].x * 0.15 + rib * 0.4 - 0.1, 0.0, 1.0))
	body.call(Vector3(0, 0.80, 0), Vector3(0.58, 0.52, 0.58), 18)
	body.call(Vector3(0, 1.45, 0.08), Vector3(0.42, 0.38, 0.42), 16)
	body.call(Vector3(0, 0.70, -0.55), Vector3(0.19, 0.18, 0.19), 10)
	for s: float in [-1.0, 1.0]:
		body.call(Vector3(s * 0.21, 2.02, 0.03), Vector3(0.12, 0.38, 0.10), 10)
		body.call(Vector3(s * 0.35, 0.95, 0.42), Vector3(0.17, 0.155, 0.17), 10)
		M.eye(k, Vector3(s * 0.16, 1.54, 0.42), 0.085)
	k.paint(Color("ff8a3a") if land == "snow" else Color("ff7aa8"), 0.4).push(Vector3(0, 1.42, 0.5)).ball(0.06, 8).pop()
	for i in 15:                                      # Schmuck rund um den Bauch und auf dem Kopf
		var a := i * 2.4
		var y := 0.55 + 0.036 * i
		var r := 0.58 * sqrt(maxf(0.05, 1.0 - pow((y - 0.80) / 0.52, 2.0)))
		var p := Vector3(cos(a) * r, y, sin(a) * r)
		match land:
			"jungle":
				W.leaf(k, p * Vector3(0.92, 1, 0.92), a, 0.34, 0.11, 0.14, 0.16, J.G1, J.G4, 3)
				if i % 4 == 0:
					k.paint(J.HOT[i / 4 % 5], 0.3, 0.15).push(p * Vector3(1.08, 1, 1.08)).ball(0.085, 7).pop()
			"desert":
				if i % 3 == 0:
					k.paint([Color("ff4f8a"), Color("ffd23e")][i % 2], 0.3, 0.1).push(p).sph(Vector3(0.09, 0.07, 0.09), 7, 5).pop()
			"dino":
				if i % 2 == 0:
					DressDino.fern(k, p * Vector3(0.94, 1, 0.94), 0.17, DressDino.FERN2, 5)
				elif i % 3 == 0:
					DinoKit.egg(k, p * Vector3(1.0, 1, 1.0) + Vector3(0, -0.08, 0), 0.20, DressDino.CREAM, DinoKit.RUST, Vector3.ZERO, 8)
			"spuk":
				if i % 3 == 0:
					K.pumpkin(k, p * Vector3(1.0, 1, 1.0) + Vector3(0, -0.06, 0), 0.085, [K.ORANGE, K.GOLD, K.RUSTY][i / 3 % 3], 0, 0.0, true, 20)
				elif i % 3 == 1:
					W.leaf(k, p * Vector3(0.94, 1, 0.94), a, 0.24, 0.08, 0.10, 0.10, H.L0, H.L1, 3)
			"xmas":
				if i % 2 == 0:
					XmasKit.bauble(k, p * Vector3(1.04, 1, 1.04), 0.065, XmasKit.COATS[i / 2 % 5], 8)
				else:
					k.paint(XmasKit.GLOW, 0.5, 1.2).push(p * Vector3(1.03, 1, 1.03)).ball(0.035, 6).pop()
			"deep":
				k.paint(U.REEF[(i * 2 + 1) % 7], 0.35).push(p).ball(0.07 + 0.02 * (i % 3), 7).pop()
			"cloud":
				if i % 3 == 0:
					k.paint(C.CANDY[i / 3], 0.5, 0.2).push(p, Vector3(0, 90 - rad_to_deg(a), 0)).prism(MeshKit.star(5, 0.12, 0.055), 0.05).pop()
	match land:
		"xmas":
			XmasKit.cap(k, Vector3(0.0, 1.74, 0.04), 0.27, XmasKit.RED, Vector3(-8, 0, -10))
			k.paint(XmasKit.GOLD, 0.6).push(Vector3(0, 1.16, 0.05)).torus(0.36, 0.05, 20, 7).pop()
			XmasKit.bell(k, Vector3(0, 1.10, 0.44), 0.085)
		"spuk":
			K.hat(k, Vector3(0.0, 1.78, 0.04), 0.17, K.NIGHT, K.ORANGE, 1.0, Vector3(-6, 0, -10))
		"snow":                                           # Schal und Mütze aus Schnee
			k.paint(Color("e8413c"), 0.2).push(Vector3(0, 1.16, 0.05)).torus(0.36, 0.085, 20, 8).pop()
			k.paint(Color("e8413c"), 0.2).push(Vector3(0.20, 0.98, 0.44), Vector3(-12, 0, 8)).rbox(Vector3(0.15, 0.36, 0.05), 0.02).pop()
			_heap(k, 0.70, 0.14)
		"jungle":
			k.paint(J.HOT[2], 0.3, 0.1).push(Vector3(0.25, 1.80, 0.18)).ball(0.05, 7).pop()
			for i in 5:
				W.leaf(k, Vector3(0.25, 1.80, 0.18), i * 1.256, 0.19, 0.075, 0.06, 0.02, J.HOT[2], J.HOT[3], 2)
		"cloud":
			C.puffs(k, [[Vector3(0.30, 0.42, 0.25), Vector3(0.22, 0.14, 0.2)], [Vector3(-0.32, 0.42, 0.12), Vector3(0.24, 0.15, 0.2)], [Vector3(0.02, 0.42, -0.36), Vector3(0.26, 0.15, 0.2)]], 0.3, 0.6, 9)
	return k


static func _cane_palm() -> MeshKit:                   ## Zuckerstangen wachsen wie eine Palme auseinander
	var k := MeshKit.new()
	k.paint(XmasKit.ICING, 0.25).push(Vector3(0, -0.02, 0)).lathe([Vector2(0.55, 0), Vector2(0.42, 0.14), Vector2(0, 0.22)], 12).pop()
	for i in 5:
		XmasKit.cane(k, Vector3(cos(i * 1.257) * 0.10, 0.05, -sin(i * 1.257) * 0.10), 2.7 - 0.22 * (i % 3), 0.085, i * 72.0, [XmasKit.RED, XmasKit.GREEN][i % 2], -9.0)
	for i in 5:
		XmasKit.gumdrop(k, Vector3(cos(i * 1.257 + 0.6) * 0.42, 0.06, sin(i * 1.257 + 0.6) * 0.42), 0.13, XmasKit.COATS[i], 9)
	XmasKit.star(k, Vector3(0, 2.92, 0), 0.22)
	return k


static func _snowglobe() -> MeshKit:                   ## große Schneekugel statt Pilz
	var k := MeshKit.new()
	XmasKit.globe(k, Vector3.ZERO, 0.92, XmasKit.RED)
	return k
