class_name ModelsWildSpuk
extends RefCounted
## Halloweenland: krumme Bäume mit orangem Laub, Kürbisfelder, Mais, Leuchtpilze, Kerzenstümpfe, Süßigkeitenberge und eine Kulisse aus
## Hexenschloss, Riesenmond und Schleimfällen. Alles freundlich: Wer hier ein Gesicht hat, lacht.

const W := preload("res://scripts/gfx/models_wild.gd")
const K := preload("res://scripts/gfx/spuk_kit.gd")
const M := preload("res://scripts/gfx/models.gd")
const B0 := Color("6a5082")          ## Rinde
const B1 := Color("6e5274")
const L0 := Color("b8451f")          ## Laub
const L1 := Color("f07f28")
const L2 := Color("ffc545")
const P0 := Color("5a3f86")          ## violettes Laub und Gras
const P1 := Color("8f68c4")
const P2 := Color("d09ae8")
const G0 := Color("4f5a3a")
const G1 := Color("8a9a48")
const G2 := Color("c9c95e")
const S0 := Color("53466c")          ## Stein
const S1 := Color("7f6f9c")
const S2 := Color("b3a3cc")
const WIN := Color("ffd45e")


static func add(o: Dictionary) -> void:
	var was := MeshKit.recolor
	MeshKit.recolor = false
	o["wild_spuk_house"] = _house()
	o["wild_spuk_cat"] = _bigcat()
	o["wild_spuk_jack"] = _jack()
	o["wild_spuk_kettle"] = _kettle()
	K.fine = 0.5
	o["wild_spuk_crook"] = _crook(5.2, 0, 0.0)
	o["wild_spuk_crook1"] = _crook(4.4, 1, 2.0)
	o["wild_spuk_big0"] = _crook(14.0, 2, 1.0)
	o["wild_spuk_big1"] = _crook(16.5, 3, 4.0)
	o["wild_spuk_corn"] = _corn()
	o["wild_spuk_lantern"] = _lantern()
	o["wild_spuk_patch"] = _patch()
	o["wild_spuk_pumpkin"] = _single()
	o["wild_spuk_stump"] = _stump()
	o["wild_spuk_shroom"] = _shrooms()
	o["wild_spuk_heap"] = _heap()
	o["wild_spuk_web"] = _webs()
	o["wild_spuk_scare"] = _scare()
	o["wild_spuk_leaves"] = _leaves()
	o["wild_spuk_tuft"] = _tuft()
	o["wild_spuk_bloom"] = _bloom()
	o["wild_spuk_edge"] = _edge()
	K.fine = 0.7
	o["wild_spuk_ghosts"] = _ghosts()
	o["wild_spuk_hill0"] = _hill(0)
	o["wild_spuk_hill1"] = _hill(1)
	o["wild_spuk_buoy"] = _buoy()
	o["wild_spuk_cliff"] = _cliff()
	o["wild_spuk_fall"] = _fall()
	o["wild_spuk_bat"] = _bat()
	o["wild_spuk_wisp"] = _wisp()
	K.fine = 1.0
	MeshKit.recolor = was


# --- Bäume und Pflanzen ----------------------------------------------------------------------------------------------

## Laubballen, oben hell, unten dunkel
static func _puff(k: MeshKit, p: Vector3, r: float, c0: Color, c1: Color, c2: Color, seg := 9) -> void:
	var first := k.v.size()
	k.paint(c1, 0.08).push(p, Vector3(0, p.x * 50.0, 0)).sph(Vector3(r, r * 0.78, r * 0.94), seg, maxi(5, seg * 2 / 3)).pop()
	for v in range(first, k.v.size()):
		var y := k.n[v].y
		k.c[v] = c0.lerp(c1, clampf(y * 0.7 + 0.6, 0.0, 1.0)).lerp(c2, smoothstep(0.25, 1.0, y) * (0.55 + 0.45 * sin(v * 2.9)))


## Krummer Baum. kind: 0 orange belaubt, 1 kahl mit Eule und Laternchen, 2 groß und orange, 3 groß, violett, mit Gesicht
static func _crook(h: float, kind: int, seed_: float) -> MeshKit:
	var k := MeshKit.new()
	var s := h / 5.0
	var tr := []
	var rr := []
	for i in 13:
		var t := i / 12.0
		tr.push_back(Vector3(sin(t * 5.0 + seed_) * 0.55 * t - 0.2 * t, h * 0.62 * t - 0.15 * s, cos(t * 4.0 + seed_) * 0.35 * t) * Vector3(s, 1, s))
		rr.push_back((lerpf(0.42, 0.17, pow(t, 0.6)) + 0.32 * pow(1.0 - t, 7.0)) * s)
	k.paint(B0.lerp(B1, 0.4), 0.05).tube(tr, rr, 9 if kind < 2 else 12, false)
	for i in 5:                               # Wurzeln
		var a := TAU * i / 5.0 + seed_
		var d := Vector3(cos(a), 0, sin(a)) * s
		k.paint(B0, 0.05).tube([d * 0.25 + Vector3(0, 0.45 * s, 0), d * 0.65 + Vector3(0, 0.12 * s, 0), d * 1.15 - Vector3(0, 0.1 * s, 0)], [0.17 * s, 0.13 * s, 0.05 * s], 6, false)
	var n := [6, 7, 9, 9][kind] as int
	for i in n:
		var t := 0.52 + 0.48 * float(i) / (n - 1)
		var q: Vector3 = (tr[int(t * 12.0)] as Vector3)
		var a := i * 2.4 + seed_
		var d := Vector3(cos(a), 0, sin(a))
		var l := h * lerpf(0.36, 0.22, float(i) / n)
		var tip := q + d * l + Vector3(0, l * 0.75, 0)
		var pts := [q, q + d * l * 0.45 + Vector3(0, l * 0.12, 0), q + d * l * 0.80 + Vector3(0, l * 0.42, 0), tip, tip - d * l * 0.16 + Vector3(0, l * 0.20, 0)]
		k.paint(B0.lerp(B1, 0.5), 0.05)
		K.hose(k, pts, [0.13 * s, 0.095 * s, 0.07 * s, 0.045 * s, 0.015 * s], 6, 2)
		if kind != 1:
			var c: Array = [L0, L1, L2] if kind != 3 else [P0, P1, P2]
			_puff(k, tip, l * 0.52, c[0], c[1], c[2], 9)
			_puff(k, q + d * l * 0.72 + Vector3(0, l * 0.55, 0) + Vector3(-d.z, 0, d.x) * l * 0.32, l * 0.38, c[0], c[1], c[2], 8)
	if kind != 1:
		var c: Array = [L0, L1, L2] if kind != 3 else [P0, P1, P2]
		_puff(k, (tr[-1] as Vector3) + Vector3(0, h * 0.24, 0), h * 0.19, c[0], c[1], c[2], 11)
		_puff(k, (tr[-1] as Vector3) + Vector3(h * 0.10, h * 0.13, h * 0.08), h * 0.16, c[0], c[1], c[2], 10)
	if kind == 1:
		K.owl(k, (tr[8] as Vector3) + Vector3(0.75, 0.42, 0.55), 0.62, Color("a8744c"), 20.0)
		for i in 2:
			var p := Vector3([-1.35, 1.1][i], [2.0, 1.6][i], [0.7, -0.6][i])
			k.paint(K.INK, 0.2).rod(p, p + Vector3(0, 0.85, 0), 0.018, 4)
			K.pumpkin(k, p - Vector3(0, 0.42, 0), 0.27, K.ORANGE, 1 + i, i * 40.0, true, 20)
	if kind == 3:                             # freundliches Baumgesicht
		var at := (tr[4] as Vector3) + Vector3(0, 0, (rr[4] as float) * 0.86)
		k.push(at, Vector3.ZERO, Vector3.ONE * s * 0.62)
		K.eyes(k, Vector3(0.22, 0.30, 0.0), 0.17, Vector3(0.1, 0.0, 1.0), B1)
		K.ell(k, Vector3(0, 0.02, 0.10), Vector3(0.12, 0.17, 0.15), B1, Vector3.ZERO, 10)
		k.paint(K.INK, 0.1).push(Vector3(0, -0.32, 0.03)).sph(Vector3(0.27, 0.16, 0.08), 14, 8).pop()
		k.paint(K.PINK, 0.2).push(Vector3(0, -0.40, 0.07)).sph(Vector3(0.15, 0.06, 0.06), 10, 6).pop()
		k.pop()
	return k


static func _corn() -> MeshKit:                    ## Maisstauden, 3 hoch
	var k := MeshKit.new()
	for i in 5:
		var a := i * 2.4
		var p := Vector3(cos(a) * 0.26 * i * 0.6, 0, sin(a) * 0.26 * i * 0.6)
		var h := 2.5 + 0.45 * sin(i * 1.9)
		k.paint(G1, 0.1).tube([p, p + Vector3(0.05, h * 0.5, 0.02), p + Vector3(0.12 * sin(a), h, 0.1 * cos(a))], [0.055, 0.05, 0.03], 5)
		for j in 5:
			W.leaf(k, p + Vector3(0, h * (0.16 + 0.15 * j), 0), j * 2.4 + i, 0.95, 0.085, 0.45, 0.60, G0.lerp(G1, 0.6), G2, 4)
		for j in 2:
			var q := p + Vector3(cos(j * 3.0 + i) * 0.09, h * (0.45 + 0.15 * j), sin(j * 3.0 + i) * 0.09)
			k.paint(L2, 0.4).push(q, Vector3(sin(j * 3.0 + i) * 20, 0, -cos(j * 3.0 + i) * 20)).sph(Vector3(0.095, 0.25, 0.095), 9, 7).pop()
		k.paint(L2.darkened(0.1), 0.1)
		for j in 4:
			k.rod(p + Vector3(0.12 * sin(a), h - 0.02, 0.1 * cos(a)), p + Vector3(0.12 * sin(a) + cos(j * 1.6) * 0.16, h + 0.34, 0.1 * cos(a) + sin(j * 1.6) * 0.16), 0.014, 4)
	return k


static func _lantern() -> MeshKit:                 ## schiefer Pfahl mit Kürbislaterne, 3 hoch
	var k := MeshKit.new()
	k.paint(B1, 0.1)
	K.hose(k, [Vector3(0, -0.1, 0), Vector3(0.10, 1.2, 0), Vector3(-0.04, 2.5, 0), Vector3(0.30, 3.05, 0), Vector3(0.80, 2.90, 0)], [0.13, 0.10, 0.085, 0.07, 0.03], 8)
	k.paint(K.INK, 0.2).rod(Vector3(0.74, 2.90, 0), Vector3(0.74, 2.62, 0), 0.02, 5)
	K.pumpkin(k, Vector3(0.74, 1.72, 0), 0.46, K.ORANGE, 1, 12.0, true, 30)
	K.pumpkin(k, Vector3(-0.35, -0.03, 0.30), 0.30, K.GOLD, 0, 0.0, true, 20)
	return k


static func _patch() -> MeshKit:                   ## Kürbisgrüppchen mit Ranken
	var k := MeshKit.new()
	K.pumpkin(k, Vector3(0, -0.06, 0), 0.82, K.ORANGE, 1, 10.0)
	K.pumpkin(k, Vector3(1.12, -0.05, 0.32), 0.52, K.GOLD, 3, 30.0, true, 30)
	K.pumpkin(k, Vector3(-0.98, -0.05, 0.42), 0.44, K.RUSTY, 0, 0.0, true, 20)
	K.pumpkin(k, Vector3(-0.35, -0.04, 0.95), 0.30, Color("f3ead2"), 2, -10.0, true, 20)
	_vine(k, 1.6, 7)
	return k


static func _vine(k: MeshKit, r: float, n: int) -> void:
	for i in n:
		var a := TAU * i / n
		var d := Vector3(cos(a), 0, sin(a))
		k.paint(G1, 0.1)
		K.hose(k, [d * r * 0.4, d * r * 0.75 + Vector3(0, 0.14, 0), d * r + Vector3(-d.z, 0, d.x) * 0.3 + Vector3(0, 0.05, 0)], 0.035, 5, 2)
		for j in 3:
			W.leaf(k, d * r * (0.6 + 0.2 * j) + Vector3(0, 0.10, 0), a + (j - 1) * 1.6, 0.42, 0.20, 0.14, 0.08, G0, G1.lerp(G2, 0.4), 4, 0.25)


static func _single() -> MeshKit:
	var k := MeshKit.new()
	K.pumpkin(k, Vector3(0, -0.05, 0), 0.58, K.ORANGE, 4, 0.0, true, 30)
	_vine(k, 0.95, 4)
	return k


static func _stump() -> MeshKit:                   ## Baumstumpf voller Kerzen
	var k := MeshKit.new()
	k.paint(B1, 0.05).lathe([Vector2(0.95, -0.1), Vector2(0.72, 0.18), Vector2(0.62, 0.62), Vector2(0.66, 0.70)], 13)
	k.paint(Color("caa27c"), 0.1).push(Vector3(0, 0.66, 0)).lathe([Vector2(0.66, 0.04), Vector2(0.5, 0.07), Vector2(0, 0.07)], 16).pop()
	for q: float in [0.18, 0.34, 0.50]:
		k.paint(B1, 0.05).push(Vector3(0, 0.735, 0)).torus(q, 0.014, 16, 4).pop()
	for i in 6:
		var a := i * 2.4
		K.candle(k, Vector3(cos(a) * 0.09 * i, 0.70, sin(a) * 0.09 * i), [0.62, 0.40, 0.52, 0.30, 0.44, 0.24][i], 0.10, [K.CREAM, K.LILAC, K.CREAM, K.PINK, K.CREAM, K.GOLD][i])
	K.shroom(k, Vector3(0.78, 0.0, 0.42), 0.42, K.TEAL, -10)
	return k


static func _shrooms() -> MeshKit:                 ## Leuchtpilze
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 1.15, 0, 4.0], [0.62, 0.28, 0.72, 1, -10.0], [-0.52, 0.36, 0.58, 2, 12.0], [0.12, 0.66, 0.40, 0, -6.0], [-0.42, -0.42, 0.66, 1, 8.0]]:
		K.shroom(k, Vector3(e[0], -0.03, e[1]), e[2], [K.TEAL, K.PINK, K.SLIME][e[3]], e[4])
	return k


static func _heap() -> MeshKit:                    ## Bonbonberg
	var k := MeshKit.new()
	k.paint(Color("8a5a9a"), 0.1).push(Vector3(0, -0.1, 0)).lathe([Vector2(1.25, 0), Vector2(0.95, 0.28), Vector2(0.45, 0.62), Vector2(0, 0.72)], 14).pop()
	for i in 18:
		var a := i * 2.4
		var r := 1.18 * sqrt(1.0 - i / 19.0)
		var p := Vector3(cos(a) * r, 0.10 + 0.70 * (1.0 - r / 1.18), sin(a) * r)
		if i % 3 == 0:
			K.corn(k, p - Vector3(0, 0.06, 0), 0.44, Vector3(sin(a) * 35, a * 50, -cos(a) * 35))
		else:
			K.candy(k, p, 0.15, K.COATS[i % 7], Vector3(20 * sin(i * 2.0), a * 57, 20 * cos(i)))
	K.lolly(k, Vector3(0.25, 0.4, -0.1), 0.85, 0.34, K.PINK, K.CREAM, Vector3(6, 0, -14))
	K.lolly(k, Vector3(-0.35, 0.3, 0.05), 0.70, 0.27, K.SLIME, K.CREAM, Vector3(0, 30, 16))
	return k


static func _webs() -> MeshKit:                    ## Netz zwischen zwei krummen Pfählen, mit Bewohnerin
	var k := MeshKit.new()
	for g: float in [-1.0, 1.0]:
		k.paint(B1, 0.1)
		K.hose(k, [Vector3(g * 1.0, -0.1, 0), Vector3(g * 1.12, 0.9, 0), Vector3(g * 0.98, 1.8, 0), Vector3(g * 1.16, 2.35, 0)], [0.11, 0.09, 0.07, 0.03], 7)
	K.web(k, Vector3(0, 1.12, 0), 1.02, Vector3.ZERO, 8, Color("efe6ff"), 0.016)
	k.push(Vector3(0.18, 1.0, 0.12), Vector3(-90, 0, 0))
	k.pop()
	K.spider(k, Vector3(0.22, 0.86, 0.22), 0.42, K.PLUM, 0.7, true)
	k.paint(Color("efe6ff"), 0.3).rod(Vector3(0.22, 0.98, 0.18), Vector3(0.22, 1.7, 0.05), 0.012, 4)
	return k


static func _scare() -> MeshKit:                   ## Vogelscheuche mit Kürbiskopf, winkt
	var k := MeshKit.new()
	k.paint(B1, 0.1).rod(Vector3(0, -0.1, 0), Vector3(0, 1.5, 0), 0.07, 7).rod(Vector3(-0.85, 1.22, 0), Vector3(0.85, 1.42, 0), 0.05, 7)
	k.paint(Color("5b8fc9"), 0.1).push(Vector3(0, 0.55, 0)).lathe([Vector2(0.42, 0), Vector2(0.36, 0.45), Vector2(0.30, 0.85), Vector2(0.16, 0.98)], 14).pop()
	k.paint(K.RUSTY, 0.1).rod(Vector3(-0.22, 1.30, 0), Vector3(-0.72, 1.24, 0), 0.13, 9).rod(Vector3(0.22, 1.34, 0), Vector3(0.72, 1.39, 0), 0.13, 9)
	for i in 3:
		k.paint([K.GOLD, K.SLIME, K.PINK][i], 0.1).push(Vector3(-0.15 + i * 0.16, 0.80 + 0.16 * (i % 2), 0.365 - 0.05 * (i % 2)), Vector3(-6, 0, i * 20)).rbox(Vector3(0.17, 0.17, 0.03), 0.01, 1).pop()
	for e: Array in [[-0.80, 1.23, 0], [0.80, 1.40, 0], [0.0, 0.52, 0]]:
		for i in 8:
			var a := TAU * i / 8.0
			var d := Vector3(signf(e[0]) * 0.22, sin(a) * 0.10, cos(a) * 0.10) if e[0] != 0.0 else Vector3(cos(a) * 0.32, -0.22, sin(a) * 0.32)
			k.paint(L2, 0.1).rod(Vector3(e[0], e[1], e[2]) + d * 0.2, Vector3(e[0], e[1], e[2]) + d, 0.022, 4)
	K.pumpkin(k, Vector3(0, 1.42, 0.02), 0.44, K.ORANGE, 1, 0.0, false, 30)
	K.hat(k, Vector3(0.02, 2.00, 0.0), 0.28, Color("8a5a3c"), K.RUSTY, 0.8, Vector3(-5, 20, -8))
	return k


static func _leaves() -> MeshKit:                  ## Laubhaufen
	var k := MeshKit.new()
	k.paint(L0, 0.05).push(Vector3(0, -0.08, 0)).lathe([Vector2(0.85, 0), Vector2(0.6, 0.16), Vector2(0, 0.28)], 11).pop()
	for i in 34:
		var a := i * 2.4
		var r := 1.05 * sqrt(i / 34.0)
		W.leaf(k, Vector3(cos(a) * r, 0.24 * (1.0 - r) + 0.02, sin(a) * r), a * 1.7, 0.30, 0.10, 0.12, 0.05, [L0, L1, L1][i % 3], [L1, L2, K.RUSTY][i % 3], 3)
	return k


static func _tuft() -> MeshKit:                    ## Büschel aus violettem Gras
	var k := MeshKit.new()
	for i in 9:
		var a := i * 2.4
		W.leaf(k, Vector3(cos(a) * 0.05, 0, sin(a) * 0.05), a, 0.42 + 0.10 * (i % 3), 0.045, 0.58 - 0.05 * (i % 4), 0.30, P0, P1.lerp(P2, 0.5 * (i % 2)), 4)
	return k


static func _bloom() -> MeshKit:                   ## Glöckchenblumen, die ein wenig leuchten
	var k := MeshKit.new()
	for i in 5:
		var a := i * 2.4
		var p := Vector3(cos(a) * 0.10 * i, 0, sin(a) * 0.10 * i)
		var h := 0.55 + 0.12 * (i % 3)
		var d := Vector3(cos(a), 0, sin(a))
		k.paint(G1, 0.1)
		K.hose(k, [p, p + Vector3(0, h * 0.8, 0), p + d * 0.10 + Vector3(0, h, 0), p + d * 0.20 + Vector3(0, h * 0.88, 0)], 0.018, 5, 2)
		k.paint([K.PINK, K.LILAC, L2][i % 3], 0.4, 0.45).push(p + d * 0.20 + Vector3(0, h * 0.90, 0), Vector3(180, 0, 0)).lathe([Vector2(0, 0), Vector2(0.06, 0.03), Vector2(0.075, 0.12), Vector2(0.125, 0.20)], 9).pop()
	for i in 4:
		W.leaf(k, Vector3.ZERO, i * 1.6, 0.34, 0.07, 0.20, 0.10, G0, G1, 4)
	return k


static func _edge() -> MeshKit:                    ## Saum am Weg: Gras, Laub und kleine Kürbisse
	var k := MeshKit.new()
	for i in 7:
		var x := -0.95 + i * 0.32
		if i % 3 == 0:
			var r := 0.15 + 0.03 * (i % 2)
			var first := k.v.size()
			k.paint(Color.WHITE, 0.4).push(Vector3(x, r * 0.7, -0.26)).sph(Vector3(r, r * 0.78, r), 10, 5).pop()
			for v in range(first, k.v.size()):
				k.c[v] = ([K.ORANGE, K.GOLD, K.RUSTY][i / 3] as Color).darkened(0.22 * float(v % 2) + 0.10 * clampf(-k.n[v].y, 0.0, 1.0))
			k.paint(K.STEM, 0.2).rod(Vector3(x, r * 1.4, -0.26), Vector3(x + 0.03, r * 1.8, -0.25), r * 0.14, 4)
		else:
			for j in 4:
				W.leaf(k, Vector3(x, 0.0, -0.30), j * 1.57 + i, 0.32, 0.045, 0.34, 0.16, P0.lerp(G0, 0.4), [P1, G1][i % 2], 2)
	for i in 5:
		W.leaf(k, Vector3(-0.9 + i * 0.42, 0.02, -0.10 - 0.08 * (i % 3)), i * 2.1, 0.17, 0.06, 0.05, 0.02, L0, [L1, L2][i % 2], 2)
	return k


# --- Schaustücke ---------------------------------------------------------------------------------------------------------

static func _pane(k: MeshKit, p: Vector3, w: float, h: float, yaw := 0.0, tilt := 0.0) -> void:      ## leuchtendes Bogenfenster
	k.push(p, Vector3(0, yaw, tilt))
	k.paint(S0.darkened(0.25), 0.1).prism(DressSnow._arch(w * 1.25, h * 1.12), 0.10)
	k.paint(WIN, 0.4, 1.0).push(Vector3(0, 0.03 * h, 0.03)).prism(DressSnow._arch(w, h), 0.10).pop()
	k.paint(S0.darkened(0.25), 0.1).push(Vector3(0, h * 0.5, 0.09)).rbox(Vector3(w * 0.10, h, 0.04), 0.01, 1).pop().push(Vector3(0, h * 0.5, 0.09)).rbox(Vector3(w, w * 0.10, 0.04), 0.01, 1).pop()
	k.pop()


## Schiefer Turm mit Hexenhut-Dach
static func _tower(k: MeshKit, p: Vector3, r: float, h: float, c: Color, roof: Color, lean := 0.0, wins := 2, bend := 1.0) -> void:
	k.push(p, Vector3(0, 0, lean))
	var first := k.v.size()
	k.paint(c, 0.06).lathe([Vector2(r * 1.15, -1.0), Vector2(r * 1.08, h * 0.12), Vector2(r * 0.92, h * 0.55), Vector2(r * 1.0, h * 0.86), Vector2(r * 1.16, h * 0.93), Vector2(r * 1.16, h)], 14)
	for v in range(first, k.v.size()):
		var q := k.v[v]
		k.c[v] = c.lerp(S2, 0.35 * W.ns(q.x * 0.9 + q.y * 0.6, q.z * 0.9 + q.y * 0.4)).darkened(0.12 * clampf(1.0 - q.y / 12.0, 0.0, 1.0))
	K.hat(k, Vector3(0, h, 0), r * 0.86, roof, K.ORANGE, bend)
	for i in wins:
		_pane(k, Vector3(0, h * (0.26 + 0.30 * i), r * 0.98), r * 0.62, r * 1.05)
		_pane(k, Vector3(-r * 0.72, h * (0.40 + 0.28 * i), r * 0.66), r * 0.42, r * 0.72, -48.0)
	k.pop()


static func _house() -> MeshKit:                   ## Hexenhaus: krumm, bunt, mit riesigem Hut als Dach, 11 hoch
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3(0, 0, -4))
	k.paint(Color("8d6aa8"), 0.06).lathe([Vector2(2.9, -0.6), Vector2(2.75, 0.4), Vector2(2.4, 2.0), Vector2(2.7, 3.7), Vector2(3.0, 4.2)], 22)
	for i in 9:
		var a := TAU * i / 9.0
		k.paint(B0, 0.08).tube([Vector3(sin(a) * 2.86, 0, cos(a) * 2.86), Vector3(sin(a + 0.15) * 2.5, 2.0, cos(a + 0.15) * 2.5), Vector3(sin(a) * 3.0, 4.2, cos(a) * 3.0)], 0.13, 6)
	K.hat(k, Vector3(0, 4.25, 0), 2.55, K.NIGHT, K.ORANGE, 1.15)
	_pane(k, Vector3(-1.55, 1.75, 2.0), 0.95, 1.35, -38.0, 5.0)
	_pane(k, Vector3(1.60, 1.65, 1.95), 0.95, 1.35, 40.0, -6.0)
	k.push(Vector3(0, -0.02, 2.62), Vector3(-6, 0, 3))
	k.paint(B0, 0.1).prism(DressSnow._arch(1.7, 2.6), 0.16)
	k.paint(K.RUSTY, 0.2).push(Vector3(0, 0, 0.06)).prism(DressSnow._arch(1.35, 2.35), 0.16).pop()
	k.paint(K.GOLD, 0.8).push(Vector3(0.42, 1.05, 0.20)).ball(0.10, 9).pop()
	K.pumpkin(k, Vector3(0, 1.45, 0.16), 0.30, K.ORANGE, 1, 0.0, true, 30)
	k.pop()
	k.pop()
	k.paint(S1, 0.05).push(Vector3(2.3, 5.2, -0.6), Vector3(0, 0, -10)).cyl(0.42, 2.4, 0.1, 9, 0.5).pop()          # Schornstein mit grünem Rauch
	for i in 4:
		K.ell(k, Vector3(2.8 + i * 0.35, 8.0 + i * 0.75, -0.6), Vector3.ONE * (0.42 + 0.14 * i), K.SLIME.lerp(K.CREAM, 0.35), Vector3.ZERO, 9, 0.2, 0.25)
	for i in 6:
		k.paint(S1.lerp(S2, 0.3 * (i % 2)), 0.05).push(Vector3(0.25 * sin(i * 1.7), 0.03, 3.3 + i * 0.75), Vector3(0, i * 30, 0)).cyl(0.55, 0.10, 0.04, 8).pop()
	K.cauldron(k, Vector3(-3.6, 0, 2.6), 0.85)
	K.broom(k, Vector3(2.9, 2.6, 2.4), Vector3(3.6, 0.15, 3.0), 0.08)
	K.cat(k, Vector3(3.2, 0, 3.9), 0.95, K.INK, 0, -20.0)
	K.pumpkin(k, Vector3(-2.2, 0, 3.7), 0.7, K.ORANGE, 2, 10.0)
	K.pumpkin(k, Vector3(-3.4, 0, 4.4), 0.45, K.GOLD, 0, 0.0, true, 20)
	return k


static func _bigcat() -> MeshKit:                  ## Riesenkatze mit Hut schaut über den Zaun, 11 hoch
	var k := MeshKit.new()
	K.cat(k, Vector3.ZERO, 6.4, Color("665990"), 0, 0.0, K.GOLD)
	K.hat(k, Vector3(0.35, 9.35, 0.45), 1.45, K.PLUM, K.ORANGE, 1.0, Vector3(-6, 20, -12))
	k.paint(K.RUSTY, 0.3).push(Vector3(0, 4.55, 0.55), Vector3(14, 0, 0)).torus(1.75, 0.30, 26, 8).pop()
	K.pumpkin(k, Vector3(0, 3.35, 2.15), 0.55, K.ORANGE, 1)
	return k


static func _jack() -> MeshKit:                    ## Kürbis so groß wie ein Haus
	var k := MeshKit.new()
	K.pumpkin(k, Vector3(0, -0.6, 0), 5.2, K.ORANGE, 4, 0.0, true, 60)
	K.pumpkin(k, Vector3(6.4, -0.2, 2.2), 2.0, K.GOLD, 1, 24.0)
	K.pumpkin(k, Vector3(-5.9, -0.2, 2.6), 1.6, K.RUSTY, 3, -22.0)
	K.ghost(k, Vector3(3.2, 6.6, 1.2), 1.7, K.CREAM, 1, true, 14.0)
	K.hat(k, Vector3(6.4, 2.85, 2.2), 0.95, K.PLUM, K.SLIME, 1.0, Vector3(-4, 40, -8))
	return k


static func _kettle() -> MeshKit:                  ## Riesenkessel überm Feuer, eine Katze rührt
	var k := MeshKit.new()
	for i in 9:
		var a := TAU * i / 9.0
		k.paint(B1.lerp(L0, 0.3), 0.1).rod(Vector3(cos(a) * 2.6, 0.1, sin(a) * 2.6), Vector3(cos(a + 0.4) * 0.8, 0.55, sin(a + 0.4) * 0.8), 0.24, 8)
		k.paint([Color("ff8a2a"), Color("ffc93c")][i % 2], 0.3, 1.2).push(Vector3(cos(a) * 1.3, 0.2, sin(a) * 1.3)).lathe([Vector2(0.45, 0), Vector2(0.36, 0.4), Vector2(0, 1.4 + 0.4 * (i % 3))], 8).pop()
	K.cauldron(k, Vector3(0, 0.9, 0), 3.0)
	K.broom(k, Vector3(1.4, 9.0, -0.4), Vector3(0.2, 4.6, 0.2), 0.14)
	for i in 7:
		var a := i * 2.4
		K.ell(k, Vector3(cos(a) * 1.3, 6.4 + i * 0.75, sin(a) * 1.0), Vector3.ONE * (0.55 - 0.045 * i), K.SLIME.lightened(0.15), Vector3.ZERO, 11, 0.9, 0.4)
	K.cat(k, Vector3(-3.7, 0, 1.8), 1.5, K.INK, 0, 30.0)
	K.hat(k, Vector3(-3.65, 2.15, 2.0), 0.36, K.PLUM, K.ORANGE, 1.0, Vector3(0, 30, -10))
	K.pumpkin(k, Vector3(3.5, 0, 2.2), 0.95, K.ORANGE, 1, -20.0)
	return k


static func _ghosts() -> MeshKit:                  ## drei Gespenster spielen mit einer Lichterkette
	var k := MeshKit.new()
	for e: Array in [[-2.3, 1.2, 1.55, 2, 20.0], [0.1, 1.9, 1.9, 2, 0.0], [2.5, 1.0, 1.45, 2, -20.0]]:
		K.ghost(k, Vector3(e[0], e[1], 0), e[2], [K.CREAM, K.LILAC.lerp(K.CREAM, 0.6), K.SLIME.lerp(K.CREAM, 0.72)][int(float(e[0]) > 1.0) + int(float(e[0]) > -1.0 and float(e[0]) < 1.0) * 2], e[3], true, e[4])
	for i in 19:
		var t := i / 18.0
		var p := Vector3(lerpf(-3.6, 3.8, t), 3.55 - 0.55 * absf(sin(t * PI * 2.0)), 0.55)
		k.paint([K.ORANGE, K.SLIME, K.PINK, K.GOLD][i % 4], 0.6, 0.9).push(p).ball(0.13, 8).pop()
	return k


# --- Ferne --------------------------------------------------------------------------------------------------------------------

static func _dusk(p: Vector3, n: Vector3) -> Color:
	var l := clampf(n.dot(Vector3(-0.45, 0.75, -0.48)), 0.0, 1.0)
	return S0.lerp(P1, smoothstep(0.10, 0.6, l)).lerp(L1, 0.65 * smoothstep(0.55, 0.95, l) * smoothstep(0.35, 0.6, W.ns(p.x * 0.10, p.z * 0.10 + 5.0)))


static func _hill(kind: int) -> MeshKit:           ## runde Hügel mit krummen Bäumen (0) oder einem Turm (1), 24 bis 34 hoch
	var k := MeshKit.new()
	var h: float = [15.0, 19.0][kind]
	W.hill(k, Vector2(30, 24), 8, 26, func(x: float, z: float) -> float:
		var d := Vector2(x / 30.0, z / 24.0).length()
		return h * pow(maxf(0.0, cos(minf(d, 1.0) * PI * 0.5)), 1.2) - 2.0 + 1.2 * W.ns(x * 0.14, z * 0.14), func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return _dusk(p, n))
	if kind == 0:
		for e: Array in [[0.0, 0.0, 1.0], [-10.0, 5.0, 0.7], [11.0, 3.0, 0.75]]:
			var y := h * pow(cos(Vector2(float(e[0]) / 30.0, float(e[1]) / 24.0).length() * PI * 0.5), 1.2) - 1.5
			k.push(Vector3(e[0], y, e[1]), Vector3.ZERO, Vector3.ONE * float(e[2]))
			k.paint(B0, 0.05)
			K.hose(k, [Vector3.ZERO, Vector3(0.8, 4.0, 0), Vector3(-0.4, 8.0, 0), Vector3(1.2, 11.0, 0)], [1.1, 0.8, 0.6, 0.25], 7)
			for i in 5:
				var a := i * 1.3
				_puff(k, Vector3(cos(a) * 3.4, 9.5 + 1.8 * sin(i * 2.0), sin(a) * 3.0), 3.0, L0, L1, L2, 8)
			k.pop()
	else:
		_tower(k, Vector3(0, h - 3.5, 0), 3.2, 13.0, S1, K.NIGHT, 5.0, 2)
		_tower(k, Vector3(5.6, h - 4.5, 1.0), 1.9, 8.0, S1, K.PLUM, -6.0, 1)
	return k


static func _buoy() -> MeshKit:                    ## Kürbisboot mit Gespenst
	var k := MeshKit.new()
	K.pumpkin(k, Vector3(0, -0.9, 0), 2.0, K.ORANGE, 1)
	K.ghost(k, Vector3(0, 1.9, 0), 1.2, K.CREAM, 1)
	return k


const FALLS := [[-15.5, 4.6], [16.5, 3.8]]         ## Schleimfälle: x, Breite

## Kulisse hinter dem Park: Hexenschloss auf dem Hügel, dahinter der Riesenmond, davor ein Schleimteich
static func _cliff() -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3(5, 42, -78))                 # Mond
	k.paint(Color("ffe9a8"), 0.2, 0.62).sph(Vector3(27, 27, 4), 44, 26)
	for e: Array in [[-9.0, 7.0, 5.0], [8.0, -4.0, 6.5], [-3.0, -11.0, 3.6], [11.0, 10.0, 3.4], [-14.0, -5.0, 3.0]]:
		k.paint(Color("f5cf7c"), 0.2, 0.55).push(Vector3(e[0], e[1], 3.0 - 0.0035 * (float(e[0]) * float(e[0]) + float(e[1]) * float(e[1])))).sph(Vector3(e[2], e[2], 1.0), 18, 8).pop()
	k.pop()
	k.push(Vector3(0, 0, -25))
	W.hill(k, Vector2(52, 30), 11, 40, func(x: float, z: float) -> float:      # Schlossberg
		var d := Vector2(x / 52.0, z / 30.0).length()
		return 17.0 * pow(maxf(0.0, 1.0 - pow(minf(d, 1.0), 2.2)), 1.1) - 1.5 + 1.8 * W.ns(x * 0.12 + 4.0, z * 0.12) * (1.0 - d), func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return _dusk(p, n))
	k.push(Vector3(0, 13.5, -4))
	for e: Array in [[0.0, 0.0, 4.6, 17.0, 0.0, 3], [-8.0, 1.0, 3.2, 12.5, 4.0, 2], [8.2, 1.0, 3.2, 13.5, -4.0, 2], [-13.6, 2.0, 2.2, 8.0, 7.0, 1], [13.8, 2.0, 2.2, 8.5, -7.0, 1]]:
		_tower(k, Vector3(e[0], 0, e[1]), e[2], e[3], S1 if e[0] != 0.0 else S1.lerp(P1, 0.35), K.NIGHT if e[0] == 0.0 else K.PLUM, e[4], e[5], 1.0 if float(e[0]) >= 0.0 else -1.0)
	for g: float in [-1.0, 1.0]:               # Mauern zwischen den Türmen
		k.paint(S1.darkened(0.08), 0.06).push(Vector3(g * 5.6, 3.2, 1.4)).rbox(Vector3(6.4, 8.0, 2.4), 0.3, 1).pop()
		k.push(Vector3(g * 11.2, 1.8, 2.0)).rbox(Vector3(4.6, 5.6, 2.0), 0.3, 1).pop()
		for i in 4:
			k.paint(S2.darkened(0.1), 0.06).push(Vector3(g * (3.4 + i * 1.5), 7.6, 1.6)).rbox(Vector3(0.9, 1.1, 2.2), 0.12, 1).pop()
		_pane(k, Vector3(g * 5.6, 2.4, 2.62), 1.5, 2.6)
	k.push(Vector3(0, -0.5, 4.6))                # lachendes Tor
	k.paint(S0.darkened(0.2), 0.1).prism(DressSnow._arch(4.6, 6.0), 0.5)
	k.paint(WIN, 0.4, 0.8).push(Vector3(0, 0, 0.12)).prism(DressSnow._arch(3.7, 5.3), 0.5).pop()
	for i in 5:
		k.paint(S0.darkened(0.2), 0.1).push(Vector3(-1.4 + i * 0.7, 2.6, 0.40)).rbox(Vector3(0.14, 5.2, 0.12), 0.03, 1).pop()
	k.pop()
	K.pumpkin(k, Vector3(-3.6, -0.6, 6.6), 1.7, K.ORANGE, 1, 12.0)
	K.pumpkin(k, Vector3(3.7, -0.6, 6.6), 1.7, K.ORANGE, 2, -12.0)
	k.pop()
	k.pop()
	for e: Array in [[-19.0, 25.0, -8.0, 16.0], [19.0, 30.0, -10.0, -14.0], [-10.0, 37.0, -12.0, 6.0]]:
		K.ghost(k, Vector3(e[0], e[1], e[2]), 3.2, K.CREAM, 1, true, e[3])
	for f: Array in FALLS:                      # Felsstufen mit Riesenkesseln, aus denen der Schleim läuft
		for i in 6:
			W.rockball(k, Vector3(float(f[0]) + (i - 2.5) * 1.9, 2.4 + 0.5 * sin(i * 2.0), 8.8 - 0.5 * absf(i - 2.5)), Vector3(2.0, 5.6, 2.2), S0.lerp(S1, 0.4 * (i % 2)), i * 1.7 + float(f[0]), 9, P1)
		k.push(Vector3(f[0], 5.6, 7.6), Vector3(14, 0, 0))
		K.cauldron(k, Vector3.ZERO, 2.9, K.SLIME, Color("776fa8"), false, false)
		k.pop()
	W.sheet(k, 40, 4, func(u: float, w: float) -> Vector3:      # Schleimteich
		var a := u * TAU
		var q := w * (1.0 + 0.07 * sin(a * 7.0))
		return Vector3(0.5 + cos(a) * 25.0 * q, 0.35, 15.0 + sin(a) * 4.6 * q), func(_u: float, w: float, p: Vector3, _n: Vector3) -> Color:
			return Color("d6ff86").lerp(Color("8fd63a"), smoothstep(0.2, 0.8, w + 0.4 * W.ns(p.x * 0.5, p.z * 0.5))).lerp(Color("4f7a2a"), smoothstep(0.88, 1.0, w)), true, false, 0.7)
	for i in 14:
		var a := i * 2.4
		K.ell(k, Vector3(cos(a) * 1.6 * i, 0.35, 15.0 + sin(a) * 3.4), Vector3(1.0, 0.7, 1.0) * (0.45 + 0.35 * absf(sin(i * 1.9))), Color("c9f56a"), Vector3.ZERO, 11, 0.9)
	for i in 26:
		var a := TAU * i / 26.0
		var p := Vector3(0.5 + cos(a) * 26.0, 0.1, 15.0 + sin(a) * 5.2)
		if i % 5 == 2:
			K.pumpkin(k, p - Vector3(0, 0.2, 0), 1.0 + 0.4 * absf(sin(i * 1.3)), [K.ORANGE, K.RUSTY, K.GOLD][i % 3], 1 + i % 3, -20.0 * cos(a), true, 30)
		else:
			W.rockball(k, p, Vector3(1.5, 0.95, 1.2) * (0.75 + 0.35 * absf(sin(i * 1.9))), S0.lerp(S1, 0.5), i, 8, P1)
	for e: Array in [[-33.0, 6.0, 1.35, 0.0], [-25.0, 9.5, 0.95, 2.0], [27.0, 9.5, 1.0, 1.0], [35.0, 6.0, 1.3, 3.0]]:
		k.push(Vector3(e[0], 0.5, e[1]), Vector3.ZERO, Vector3.ONE * float(e[2]))
		k.paint(B0.lerp(B1, 0.3), 0.05)
		K.hose(k, [Vector3.ZERO, Vector3(0.9, 3.4, 0), Vector3(-0.3, 6.8, 0), Vector3(0.9, 9.0, 0)], [1.15, 0.75, 0.6, 0.25], 8)
		for i in 6:
			var a := i * 1.05 + float(e[3])
			_puff(k, Vector3(cos(a) * 3.0, 8.6 + 1.6 * sin(i * 2.0), sin(a) * 2.6), 2.5, L0, L1, L2, 9)
		k.pop()
	return k


static func _fall() -> MeshKit:                    ## fließender Schleim, eigener Shader
	var k := MeshKit.new()
	for f: Array in FALLS:
		W.sheet(k, 6, 12, func(u: float, w: float) -> Vector3:
			return Vector3(float(f[0]) + (u - 0.5) * float(f[1]), lerpf(9.75, 0.4, w), 10.3 + 1.7 * pow(w, 0.6)), func(_u: float, _w: float, _p: Vector3, _n: Vector3) -> Color: return K.SLIME, false, true)
	return k


static func _bat() -> MeshKit:                     ## fliegt nach +z, Flügel schlagen im Shader (|x| ab 0.15)
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3(-20, 0, 0))
	K.bat(k, Vector3.ZERO, 0.72, K.PLUM, false)
	k.pop()
	k.push(Vector3(0, 0, 0), Vector3(-72, 0, 0))
	for g: float in [-1.0, 1.0]:
		K.bat_wing(k, g, 0.9, K.PLUM, Vector3(g * 0.12, -0.05, -0.05))
	k.pop()
	return k


static func _wisp() -> MeshKit:                    ## kleines Irrlicht-Gespenst über den Beeten
	var k := MeshKit.new()
	K.ghost(k, Vector3(0, -0.2, 0), 0.34, Color("e9fff0"), 2)
	return k
