class_name ModelsWildXmas
extends RefCounted
## Weihnachtswunderland: geschmückte Tannen, Zuckerstangenwälder, Lebkuchenleute, Geschenkeberge und eine Kulisse aus Wichteldorf,
## haushohem Christbaum und Kakaofällen. Boden aus Zuckerguss, keine Gletscher: Das Eis gehört ins Schneeland.

const W := preload("res://scripts/gfx/models_wild.gd")
const K := preload("res://scripts/gfx/spuk_kit.gd")
const X := preload("res://scripts/gfx/xmas_kit.gd")
const M := preload("res://scripts/gfx/models.gd")
const I0 := Color("dfaec2")          ## Zuckerguss im Schatten
const I1 := Color("fbe9ea")
const T0 := Color("2f7a58")          ## Tannenmoos
const T1 := Color("63b47a")


static func add(o: Dictionary) -> void:
	var was := MeshKit.recolor
	MeshKit.recolor = false
	K.fine = 0.7
	o["wild_xmas_house"] = _house()
	o["wild_xmas_santa"] = _bigsanta()
	o["wild_xmas_pile"] = _pile()
	o["wild_xmas_mug"] = _bigmug()
	o["wild_xmas_herd"] = _herd()
	o["wild_xmas_guard"] = _guard()
	K.fine = 0.5
	o["wild_xmas_fir"] = _fir(5.0, 1, 0.0)
	o["wild_xmas_fir1"] = _fir(4.2, 0, 2.0)
	o["wild_xmas_big0"] = _fir(14.0, 0, 1.0)
	o["wild_xmas_big1"] = _fir(17.0, 2, 4.0)
	o["wild_xmas_cane"] = _canes()
	o["wild_xmas_lamp"] = _lamp()
	o["wild_xmas_lolly"] = _lollies()
	o["wild_xmas_man"] = _man()
	o["wild_xmas_gifts"] = _gifts()
	o["wild_xmas_blocks"] = _blocks()
	o["wild_xmas_gum"] = _gum()
	o["wild_xmas_pepper"] = _peppers()
	o["wild_xmas_holly"] = _holly()
	o["wild_xmas_bloom"] = _bloom()
	o["wild_xmas_drop"] = _drops()
	o["wild_xmas_tuft"] = _tuft()
	o["wild_xmas_edge"] = _edge()
	K.fine = 0.7
	o["wild_xmas_hill0"] = _hill(0)
	o["wild_xmas_hill1"] = _hill(1)
	o["wild_xmas_buoy"] = _buoy()
	o["wild_xmas_cliff"] = _cliff()
	o["wild_xmas_fall"] = _fall()
	o["wild_xmas_sleigh"] = _sleigh()
	o["wild_xmas_flake"] = _flake()
	K.fine = 1.0
	MeshKit.recolor = was


# --- Bewuchs ---------------------------------------------------------------------------------------------------------

static func _fir(h: float, decor: int, seed_: float) -> MeshKit:
	var k := MeshKit.new()
	k.paint(I1, 0.2).push(Vector3(0, -0.05 * h, 0)).sph(Vector3(h * 0.16, h * 0.075, h * 0.16), 10, 5).pop()
	X.tree(k, Vector3(0, -0.02 * h, 0), h, decor, seed_, X.PINE if decor != 0 else Color("31906c"))
	return k


static func _canes() -> MeshKit:                   ## drei Zuckerstangen, 3 hoch
	var k := MeshKit.new()
	X.cane(k, Vector3(0, -0.1, 0), 3.0, 0.14, 20.0, X.RED, -5.0)
	X.cane(k, Vector3(-0.55, -0.1, 0.35), 2.0, 0.11, 200.0, X.GREEN, 7.0)
	X.cane(k, Vector3(0.45, -0.1, 0.55), 1.35, 0.09, 100.0, X.RED, -4.0)
	X.gumdrop(k, Vector3(0.1, -0.03, 0.75), 0.20, X.GOLD, 9)
	return k


static func _lamp() -> MeshKit:                    ## Laternenpfahl mit Kranz, 3.4 hoch
	var k := MeshKit.new()
	k.paint(Color("3f6b58"), 0.4).lathe([Vector2(0.30, -0.1), Vector2(0.26, 0.16), Vector2(0.11, 0.30), Vector2(0.075, 0.5), Vector2(0.075, 2.5), Vector2(0.15, 2.62), Vector2(0, 2.64)], 9)
	k.paint(X.GLOW, 0.5, 1.2).push(Vector3(0, 2.64, 0)).lathe([Vector2(0.15, 0), Vector2(0.24, 0.42), Vector2(0, 0.42)], 6).pop()
	k.paint(Color("3f6b58"), 0.4).push(Vector3(0, 3.06, 0)).lathe([Vector2(0.31, 0), Vector2(0.10, 0.22), Vector2(0, 0.36)], 6).pop()
	k.paint(I1, 0.2).push(Vector3(0, 3.20, 0)).sph(Vector3(0.19, 0.10, 0.19), 8, 5).pop()
	X.wreath(k, Vector3(0, 1.95, 0.12), 0.34)
	return k


static func _lollies() -> MeshKit:                 ## Lutscherbäumchen
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 2.6, 0.62, 0], [0.75, 0.35, 1.8, 0.46, 1], [-0.62, 0.42, 1.45, 0.38, 2]]:
		K.lolly(k, Vector3(e[0], -0.1, e[1]), e[2], e[3], [X.RED, X.GREEN, X.PINK][e[4]], X.ICING, Vector3(4.0 * float(e[4]), 20.0 * float(e[4]), 5.0 * (1.0 - float(e[4]))))
	return k


static func _man() -> MeshKit:                     ## Lebkuchenmann winkt, 2 hoch
	var k := MeshKit.new()
	X.ginger(k, Vector3(0, 0, 0), 1.35, 1)
	X.cane(k, Vector3(-0.82, 0, 0.1), 1.6, 0.085, 180.0)
	return k


static func _gifts() -> MeshKit:                   ## Geschenkehaufen
	var k := MeshKit.new()
	X.gift(k, Vector3(0, -0.05, 0), Vector3(1.1, 0.9, 1.0), X.RED, X.GOLD, 14.0)
	X.gift(k, Vector3(1.05, -0.04, 0.30), Vector3(0.75, 0.6, 0.75), X.GREEN, X.ICING, -22.0)
	X.gift(k, Vector3(-0.85, -0.04, 0.45), Vector3(0.65, 0.85, 0.65), X.BLUE, X.GOLD, 34.0)
	X.gift(k, Vector3(0.25, -0.04, 0.90), Vector3(0.5, 0.36, 0.5), X.PINK, X.RED, 8.0)
	return k


static func _blocks() -> MeshKit:                  ## Bauklotzturm mit Kreisel
	var k := MeshKit.new()
	X.block(k, Vector3(0, -0.03, 0), 0.62, X.RED, Vector3(0, 12, 0))
	X.block(k, Vector3(0.70, -0.03, 0.18), 0.55, X.GREEN, Vector3(0, -20, 0))
	X.block(k, Vector3(0.34, 0.58, 0.08), 0.48, X.GOLD, Vector3(0, 34, 0))
	k.push(Vector3(-0.55, 0.0, 0.55), Vector3(0, 0, 16))
	k.paint(X.BLUE, 0.6).lathe([Vector2(0, 0), Vector2(0.10, 0.10), Vector2(0.30, 0.26), Vector2(0.32, 0.36), Vector2(0, 0.44)], 12)
	k.paint(X.GOLD, 0.7).push(Vector3(0, 0.31, 0)).torus(0.32, 0.035, 14, 5).pop().rod(Vector3(0, 0.42, 0), Vector3(0, 0.66, 0), 0.035, 6)
	k.pop()
	return k


static func _gum() -> MeshKit:                     ## Geleehütchen
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 0.52, 0], [0.62, 0.22, 0.34, 1], [-0.50, 0.32, 0.38, 2], [0.12, 0.62, 0.25, 3]]:
		X.gumdrop(k, Vector3(e[0], -0.03, e[1]), e[2], [X.GREEN, X.RED, X.GOLD, X.PINK][e[3]], 10)
	return k


static func _peppers() -> MeshKit:                 ## Pfefferminzräder lehnen aneinander
	var k := MeshKit.new()
	X.pepper(k, Vector3(0, 0.55, 0), 0.62, X.RED, Vector3(78, 14, 0))
	X.pepper(k, Vector3(0.75, 0.36, 0.25), 0.42, X.GREEN, Vector3(74, -30, 0))
	X.pepper(k, Vector3(-0.35, 0.0, 0.62), 0.34, X.RED, Vector3(0, 0, 4))
	return k


static func _holly() -> MeshKit:                   ## Stechpalmenbusch mit roten Beeren
	var k := MeshKit.new()
	for i in 14:
		var a := i * 2.4
		W.leaf(k, Vector3(cos(a) * 0.10, 0.10 + 0.03 * i, sin(a) * 0.10), a, 0.72 - 0.02 * i, 0.17, 0.34, 0.20, T0.darkened(0.1), T1 if i % 3 else X.PINE2, 3, 0.2)
	for i in 6:
		var a := i * 1.9
		k.paint(X.RED, 0.8).push(Vector3(cos(a) * 0.24, 0.50 + 0.05 * (i % 3), sin(a) * 0.24)).ball(0.085, 7).pop()
	k.paint(I1, 0.2).push(Vector3(0.05, 0.60, 0)).sph(Vector3(0.28, 0.09, 0.24), 8, 5).pop()
	return k


static func _bloom() -> MeshKit:                   ## Weihnachtssterne
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 0.55, 0], [0.42, 0.20, 0.40, 1], [-0.34, 0.28, 0.46, 0]]:
		var p := Vector3(e[0], float(e[2]) * 0.72, e[1])
		k.paint(T0, 0.1).rod(Vector3(e[0], 0, e[1]), p, 0.022, 4)
		for i in 5:
			W.leaf(k, p - Vector3(0, 0.05, 0), i * 1.257 + 0.6, 0.32, 0.10, 0.05, 0.06, T0, T1, 3)
		for i in 6:
			W.leaf(k, p, i * 1.047, 0.27, 0.10, 0.10, 0.02, [Color("c22b3a"), Color("f2b8c8")][e[3]], [Color("ff5a5a"), Color("fff2ee")][e[3]], 3)
		k.paint(X.GOLD, 0.4, 0.3).push(p + Vector3(0, 0.05, 0)).ball(0.055, 6).pop()
	return k


static func _drops() -> MeshKit:                   ## Zuckergusskleckse mit Streuseln
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 0.75], [0.72, 0.30, 0.42], [-0.62, 0.38, 0.36]]:
		k.paint(I1, 0.35).push(Vector3(e[0], -0.05, e[1])).lathe([Vector2(float(e[2]) * 1.05, 0), Vector2(float(e[2]), 0.09), Vector2(float(e[2]) * 0.6, 0.20), Vector2(0, 0.25)], 12).pop()
	for i in 12:
		var a := i * 2.4
		var r := 0.62 * sqrt(i / 12.0)
		k.paint(X.COATS[i % 7], 0.5).push(Vector3(cos(a) * r, 0.20 - 0.18 * r * r, sin(a) * r), Vector3(0, a * 57.0, 90)).cyl(0.030, 0.14, 0.0, 5).pop()
	return k


static func _tuft() -> MeshKit:                    ## Tannenspitzchen im Zuckerguss
	var k := MeshKit.new()
	for i in 8:
		var a := i * 2.4
		W.leaf(k, Vector3(cos(a) * 0.06, 0, sin(a) * 0.06), a, 0.34 + 0.08 * (i % 3), 0.050, 0.44 - 0.04 * (i % 4), 0.22, T0, [T1, Color("e4f4e6")][i % 2], 3)
	return k


static func _edge() -> MeshKit:                    ## Saum am Weg: Tannengrün, Gummitropfen, kleine Stangen
	var k := MeshKit.new()
	for i in 7:
		var x := -0.95 + i * 0.32
		if i % 3 == 0:
			k.paint([X.RED, X.GOLD, X.GREEN][i / 3], 0.6).push(Vector3(x, 0, -0.26)).lathe([Vector2(0.13, 0), Vector2(0.125, 0.07), Vector2(0.07, 0.16), Vector2(0, 0.18)], 7).pop()
		else:
			for j in 4:
				W.leaf(k, Vector3(x, 0.0, -0.30), j * 1.57 + i, 0.30, 0.050, 0.28, 0.12, T0, [T1, Color("e4f4e6")][i % 2], 2)
	return k


# --- Schaustücke ---------------------------------------------------------------------------------------------------------

static func _lights(k: MeshKit, a: Vector3, b: Vector3, sag: float, n: int, r := 0.12) -> void:
	for i in n + 1:
		var t := float(i) / n
		k.paint([X.RED, X.GOLD, X.GREEN, X.BLUE][i % 4].lightened(0.15), 0.5, 1.1).push(a.lerp(b, t) - Vector3(0, sin(t * PI) * sag, 0)).ball(r, 6).pop()


static func _house() -> MeshKit:                   ## großes Lebkuchenhaus, 11 hoch
	var k := MeshKit.new()
	X.hut(k, Vector3.ZERO, 7.4, X.RED)
	for g: float in [-1.0, 1.0]:
		X.cane(k, Vector3(g * 4.6, 0, 4.2), 4.4, 0.24, 90.0 + g * 90.0)
		X.gumdrop(k, Vector3(g * 2.4, 0, 4.6), 0.6, [X.GREEN, X.GOLD][int(g > 0.0)])
		for i in 4:
			X.gumdrop(k, Vector3(g * (3.6 - i * 0.93), 5.35 + i * 0.96, 4.55), 0.34, X.COATS[(i * 2 + int(g > 0)) % 7])
	X.wreath(k, Vector3(0, 5.9, 3.75), 0.95)
	k.paint(X.GINGER2, 0.1).push(Vector3(2.4, 6.6, -1.4)).rbox(Vector3(1.0, 3.0, 1.0), 0.1, 1).pop()
	k.paint(I1, 0.2).push(Vector3(2.4, 8.15, -1.4)).rbox(Vector3(1.25, 0.35, 1.25), 0.14, 2).pop()
	for i in 4:
		X.ell(k, Vector3(2.7 + i * 0.4, 9.0 + i * 0.8, -1.4), Vector3.ONE * (0.42 + 0.14 * i), I1, Vector3.ZERO, 9, 0.1)
	X.ginger(k, Vector3(-3.3, 0, 5.2), 1.5, 1, 14.0)
	X.elf(k, Vector3(3.5, 0, 5.0), 1.5, X.GREEN, 1, -16.0)
	for i in 5:
		X.pepper(k, Vector3(0.25 * sin(i * 1.7), -0.02, 5.0 + i * 1.1), 0.62, [X.RED, X.GREEN][i % 2])
	return k


static func _bigsanta() -> MeshKit:                ## Weihnachtsmann schaut über den Zaun, 12 hoch
	var k := MeshKit.new()
	X.santa(k, Vector3.ZERO, 5.0, 1)
	X.gift(k, Vector3(4.6, 0, 2.2), Vector3(2.6, 2.2, 2.4), X.GREEN, X.GOLD, -16.0)
	X.gift(k, Vector3(-4.4, 0, 2.6), Vector3(2.0, 1.6, 2.0), X.BLUE, X.ICING, 20.0)
	return k


static func _pile() -> MeshKit:                    ## Geschenkeberg so groß wie ein Haus, obendrauf ein Teddy
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 0.0, 5.4, 4.2, 5.0, 0, 8.0], [4.6, 0.0, 1.2, 3.6, 3.0, 3.6, 1, -14.0], [-4.4, 0.0, 1.0, 3.4, 3.8, 3.4, 3, 18.0], [-0.6, 4.35, -0.2, 3.6, 2.6, 3.4, 2, -12.0], [3.2, 3.1, 0.6, 2.2, 1.8, 2.2, 4, 26.0], [1.4, 0.0, 3.6, 2.2, 1.6, 2.0, 5, 10.0]]:
		X.gift(k, Vector3(e[0], e[1], e[2]), Vector3(e[3], e[4], e[5]), X.COATS[e[6]], [X.GOLD, X.ICING, X.RED][int(e[6]) % 3] if int(e[6]) != 0 else X.GOLD, e[7])
	k.push(Vector3(-0.5, 7.0, 0.2))                 # Teddy
	var c := Color("c98a52")
	X.ell(k, Vector3(0, 1.3, 0), Vector3(1.25, 1.35, 1.1), c, Vector3.ZERO, 16, 0.1)
	X.ell(k, Vector3(0, 1.2, 0.55), Vector3(0.85, 0.95, 0.7), Color("f0cf9a"), Vector3.ZERO, 14, 0.1)
	X.ell(k, Vector3(0, 3.2, 0.1), Vector3(1.05, 0.95, 0.95), c, Vector3.ZERO, 18, 0.1)
	X.ell(k, Vector3(0, 2.95, 0.85), Vector3(0.48, 0.38, 0.38), Color("f0cf9a"), Vector3.ZERO, 12, 0.1)
	X.ell(k, Vector3(0, 3.12, 1.20), Vector3(0.17, 0.13, 0.10), X.INK, Vector3.ZERO, 9, 0.6)
	X._eyes(k, Vector3(0.38, 3.42, 0.90), 0.13)
	for g: float in [-1.0, 1.0]:
		X.ell(k, Vector3(g * 0.82, 3.95, 0), Vector3(0.40, 0.40, 0.24), c, Vector3.ZERO, 11, 0.1)
		X.ell(k, Vector3(g * 1.25, 1.75, 0.55), Vector3(0.42, 0.75, 0.42), c, Vector3(-30, 0, g * 42), 11, 0.1)
		X.ell(k, Vector3(g * 0.85, 0.45, 1.15), Vector3(0.48, 0.45, 0.80), c, Vector3(0, g * 18, 0), 11, 0.1)
	k.paint(X.RED, 0.3).push(Vector3(0, 2.35, 0.05)).torus(0.85, 0.20, 20, 7).pop()
	k.pop()
	return k


static func _bigmug() -> MeshKit:                  ## Riesenkakao mit Wichteln in der Sahne
	var k := MeshKit.new()
	X.mug(k, Vector3.ZERO, 3.4, X.RED, 5.6)
	X.striped(k, [Vector3(1.6, 4.4, -0.8), Vector3(2.2, 6.6, -1.2), Vector3(2.8, 8.8, -1.6)], 0.26)
	X.elf(k, Vector3(-1.2, 4.9, 1.0), 1.7, X.GREEN, 2, 10.0)
	for i in 4:
		X.ell(k, Vector3(-0.6 + 0.5 * sin(i * 2.0), 7.6 + i * 1.0, -0.4), Vector3.ONE * (0.55 - 0.08 * i), I1, Vector3.ZERO, 9, 0.1)
	X.ginger(k, Vector3(-4.4, 0, 2.2), 1.7, 2, 20.0)
	for e: Array in [[4.4, 0.5, 2.0, 0.62], [3.6, 0.35, 3.2, 0.48], [-2.6, 0.35, 3.8, 0.5]]:
		X.marsh(k, Vector3(e[0], e[1], e[2]), e[3], [X.ICING, X.PINK][int(float(e[0]) < 4.0)], Vector3(12, 30, 20))
	return k


static func _herd() -> MeshKit:                    ## Rentiere vor dem Schlitten
	var k := MeshKit.new()
	X.sled(k, Vector3(0, 0, -3.4), 1.55)
	for i in 5:
		X.gift(k, Vector3(-0.4 + 0.42 * (i % 3), 0.62 + 0.52 * (i / 3), -3.9 + 0.25 * (i % 2)), Vector3(0.62, 0.52, 0.62), X.COATS[i + 1], X.GOLD, i * 24.0)
	for i in 4:
		var p := Vector3(-0.85 if i % 2 else 0.85, 0, 0.2 + 2.7 * (i / 2))
		X.deer(k, p, 1.15, 0.0, X.FUR.lightened(0.06 * i), X.RED if i == 3 else X.INK, 0.5)
		k.paint(X.RED, 0.3).tube([p + Vector3(0, 1.15, 0.1), Vector3(p.x * 0.4, 1.0, p.z - 1.5), Vector3(p.x * 0.3, 0.95, -2.0)], 0.035, 5)
	return k


static func _guard() -> MeshKit:                   ## zwei Nussknacker halten Wache
	var k := MeshKit.new()
	for g: float in [-1.0, 1.0]:
		X.cracker(k, Vector3(g * 2.3, 0, 0), 1.9, [X.RED, X.GREEN][int(g > 0.0)], -g * 8.0, 0.0, [Color("4a86d8"), X.RED][int(g > 0.0)])
	_lights(k, Vector3(-2.3, 6.1, 0.5), Vector3(2.3, 6.1, 0.5), 0.9, 12)
	return k


# --- Ferne --------------------------------------------------------------------------------------------------------------------

static func _icing(p: Vector3, n: Vector3) -> Color:     ## Lebkuchen unten, Zuckerguss oben drüber
	var line := 0.42 + 0.18 * sin(p.x * 0.55) + 0.10 * sin(p.z * 0.7 + 1.0)
	return X.GINGER2.lerp(X.GINGER, clampf(0.4 + 0.5 * n.x, 0.0, 1.0)).lerp(I0.lerp(I1, clampf(n.y * 1.4 - 0.55 - n.x * 0.30, 0.0, 1.0)), smoothstep(line - 0.05, line + 0.05, p.y * 0.075 + 0.02))


static func _hill(kind: int) -> MeshKit:           ## Lebkuchenhügel unter Zuckerguss: mit Tannen (0) oder Dorf (1)
	var k := MeshKit.new()
	var h: float = [16.0, 14.0][kind]
	W.hill(k, Vector2(30, 24), 9, 30, func(x: float, z: float) -> float:
		var d := Vector2(x / 30.0, z / 24.0).length()
		return h * pow(maxf(0.0, cos(minf(d, 1.0) * PI * 0.5)), 1.1) - 2.0 + 1.0 * W.ns(x * 0.14, z * 0.14), func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return _icing(p, n))
	var top := func(x: float, z: float) -> float: return h * pow(maxf(0.0, cos(minf(1.0, Vector2(x / 30.0, z / 24.0).length()) * PI * 0.5)), 1.1) - 2.2
	if kind == 0:
		K.fine = 0.5
		for e: Array in [[0.0, 0.0, 13.0], [-9.0, 4.0, 9.0], [10.0, 3.0, 10.0], [4.0, 9.0, 7.5]]:
			X.tree(k, Vector3(e[0], top.call(e[0], e[1]), e[1]), e[2], 0, float(e[0]))
		K.fine = 0.7
	else:
		for e: Array in [[0.0, 0.0, 6.5, 0], [-9.5, 4.0, 4.6, 1], [9.0, 5.0, 5.0, 3]]:
			X.hut(k, Vector3(e[0], float(top.call(e[0], e[1])) - 0.3, e[1]), e[2], X.COATS[e[3]], float(e[0]) * -2.0)
		X.cane(k, Vector3(5.0, float(top.call(5.0, 8.0)) - 0.4, 8.0), 7.0, 0.45, 0.0)
	return k


static func _buoy() -> MeshKit:                    ## Marshmallow-Floß mit Lebkuchenmann
	var k := MeshKit.new()
	for i in 5:
		var a := TAU * i / 5.0
		X.marsh(k, Vector3(cos(a) * 1.5, 0.0, sin(a) * 1.5), 1.05, [X.ICING, X.PINK, X.ICING, X.MINT, X.ICING][i], Vector3(0, i * 40, 0))
	X.ginger(k, Vector3(0, 0.55, 0), 1.7, 2)
	X.cane(k, Vector3(1.5, 0.5, 0.2), 4.4, 0.2)
	return k


const FALLS := [[-16.0, 4.6], [16.5, 3.8]]         ## Kakaofälle: x, Breite

## Kulisse: Wichteldorf auf dem Lebkuchenberg, dahinter ein haushoher Christbaum, davor ein Kakaosee
static func _cliff() -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3(2, 9.0, -44))                  # Riesenbaum
	K.fine = 1.0
	X.tree(k, Vector3.ZERO, 50.0, 2, 1.0)
	for q in 5:                                    # Lichterketten rundherum
		var pts := 26 - q * 3
		for i in pts:
			var a := PI * (0.02 + 0.96 * i / (pts - 1))
			var r := 15.6 - q * 2.75
			k.paint([X.GOLD, X.RED, X.BLUE, X.PINK][i % 4].lightened(0.2), 0.5, 1.2).push(Vector3(cos(a) * r, 11.5 + q * 7.4 - 1.6 * sin(a), sin(a) * r)).ball(0.62, 7).pop()
	K.fine = 0.7
	k.pop()
	k.push(Vector3(0, 0, -25))
	W.hill(k, Vector2(52, 30), 11, 44, func(x: float, z: float) -> float:
		var d := Vector2(x / 52.0, z / 30.0).length()
		return 16.0 * pow(maxf(0.0, 1.0 - pow(minf(d, 1.0), 2.2)), 1.1) - 1.5 + 1.6 * W.ns(x * 0.12 + 4.0, z * 0.12) * (1.0 - d), func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return _icing(p, n))
	for e: Array in [[0.0, 12.6, 3.0, 11.0, 0, 0.0], [-13.0, 11.6, 5.0, 7.2, 1, 12.0], [13.5, 11.4, 5.0, 7.6, 3, -12.0], [-24.0, 8.4, 8.0, 6.0, 4, 20.0], [24.5, 8.2, 8.0, 5.8, 2, -20.0]]:
		X.hut(k, Vector3(e[0], e[1], e[2]), e[3], X.COATS[e[4]], e[5])
	k.push(Vector3(0, 24.0, 3.0))                   # Uhrturm der Weihnachtswerkstatt
	k.paint(X.GINGER, 0.12).rbox(Vector3(4.4, 9.0, 4.4), 0.3, 1)
	k.paint(X.ICING, 0.4).push(Vector3(0, 1.6, 2.25), Vector3(90, 0, 0)).cyl(1.75, 0.2, 0.05, 24).pop()
	k.paint(X.RED, 0.5).push(Vector3(0, 1.6, 2.38)).torus(0.01, 0.01, 4, 4).pop()
	k.push(Vector3(0, 1.6, 2.40), Vector3(90, 0, 0)).torus(1.75, 0.18, 26, 6).pop()
	k.paint(X.INK, 0.4).rod(Vector3(0, 1.6, 2.52), Vector3(0, 2.8, 2.52), 0.12, 6).rod(Vector3(0, 1.6, 2.52), Vector3(0.75, 1.9, 2.52), 0.12, 6)
	k.paint(X.GREEN, 0.3).push(Vector3(0, 4.4, 0), Vector3(0, 45, 0)).lathe([Vector2(3.9, 0), Vector2(1.6, 2.6), Vector2(0, 5.4)], 4).pop()
	k.paint(X.ICING, 0.3).push(Vector3(0, 4.35, 0)).rbox(Vector3(5.6, 0.6, 5.6), 0.28, 2).pop()
	X.star(k, Vector3(0, 10.6, 0), 1.3)
	k.pop()
	for e: Array in [[-6.8, 12.2, 9.5, 6.5], [7.2, 12.2, 9.5, 7.0], [-19.0, 9.4, 11.0, 6.0], [19.2, 9.0, 11.0, 6.4], [-31.0, 5.0, 9.0, 7.5], [31.5, 5.0, 9.0, 7.0]]:
		X.tree(k, Vector3(e[0], e[1], e[2]), e[3], 1, float(e[0]))
	for g: float in [-1.0, 1.0]:
		X.cane(k, Vector3(g * 4.2, 11.0, 12.5), 7.5, 0.42, 90.0 + g * 90.0)
	_lights(k, Vector3(-13.0, 18.5, 8.4), Vector3(-3.4, 21.0, 8.6), 1.6, 14, 0.28)
	_lights(k, Vector3(3.4, 21.0, 8.6), Vector3(13.5, 18.5, 8.4), 1.6, 14, 0.28)
	k.pop()
	for f: Array in FALLS:                      # Riesenbecher, aus denen der Kakao läuft
		for i in 6:
			W.rockball(k, Vector3(float(f[0]) + (i - 2.5) * 1.9, 2.4 + 0.5 * sin(i * 2.0), 8.8 - 0.5 * absf(i - 2.5)), Vector3(2.0, 5.6, 2.2), X.GINGER2.lerp(X.GINGER, 0.5 * (i % 2)), i * 1.7 + float(f[0]), 9, I1)
		k.push(Vector3(f[0], 5.6, 7.0), Vector3(16, 0, 0))
		X.mug(k, Vector3.ZERO, 2.9, X.RED if f[0] < 0.0 else X.GREEN, 4.6, false)
		k.pop()
	W.sheet(k, 40, 4, func(u: float, w: float) -> Vector3:      # Kakaosee mit Sahnerand
		var a := u * TAU
		var q := w * (1.0 + 0.07 * sin(a * 7.0))
		return Vector3(0.5 + cos(a) * 25.0 * q, 0.35, 15.0 + sin(a) * 4.6 * q), func(_u: float, w: float, p: Vector3, _n: Vector3) -> Color:
			return Color("a8714a").lerp(Color("8a5638"), W.ns(p.x * 0.5, p.z * 0.5)).lerp(I1, smoothstep(0.80, 0.96, w)), true, false, 0.7)
	for i in 16:
		var a := i * 2.4
		X.marsh(k, Vector3(cos(a) * 1.5 * i, 0.45, 15.0 + sin(a) * 3.2), 0.55 + 0.25 * absf(sin(i * 1.9)), [X.ICING, X.PINK, X.ICING, X.MINT][i % 4], Vector3(10 * sin(i * 2.0), i * 40, 12 * cos(i)))
	for i in 26:
		var a := TAU * i / 26.0
		var p := Vector3(0.5 + cos(a) * 26.0, 0.0, 15.0 + sin(a) * 5.4)
		X.gumdrop(k, p, 0.85 + 0.35 * absf(sin(i * 1.9)), X.COATS[i % 7], 11)
	X.santa(k, Vector3(-7.0, 0.2, 21.0), 2.0, 1, 10.0)
	X.deer(k, Vector3(7.0, 0.2, 21.0), 2.2, -24.0)
	for e: Array in [[-35.0, 6.0, 15.0], [-26.0, 10.0, 11.0], [27.5, 10.0, 11.5], [36.0, 6.0, 15.5]]:
		X.tree(k, Vector3(e[0], 0.2, e[1]), e[2], 2, float(e[0]))
	return k


static func _fall() -> MeshKit:                    ## fließender Kakao, eigener Shader
	var k := MeshKit.new()
	for f: Array in FALLS:
		W.sheet(k, 6, 12, func(u: float, w: float) -> Vector3:
			return Vector3(float(f[0]) + (u - 0.5) * float(f[1]), lerpf(9.4, 0.4, w), 10.6 + 1.6 * pow(w, 0.6)), func(_u: float, _w: float, _p: Vector3, _n: Vector3) -> Color: return X.COCOA, false, true)
	return k


static func _sleigh() -> MeshKit:                  ## der fliegende Schlitten am Himmel, fliegt nach +z
	var k := MeshKit.new()
	X.sled(k, Vector3(0, 0, -1.9), 1.0)
	X.santa(k, Vector3(0, 0.20, -2.0), 0.62, 1, 0.0, false, false)
	X.ell(k, Vector3(0, 0.95, -2.75), Vector3(0.52, 0.62, 0.40), Color("a8744c"), Vector3.ZERO, 12, 0.1)
	for i in 3:
		X.deer(k, Vector3(0, 0.05, 0.2 + i * 1.75), 0.85, 0.0, X.FUR, X.RED if i == 2 else X.INK, 1.0)
	return k


static func _flake() -> MeshKit:                   ## leuchtende Flocke, die sich im Wind dreht
	var k := MeshKit.new()
	k.paint(Color("ffffff"), 0.4, 0.55)
	for i in 3:
		var a := PI * i / 3.0
		var d := Vector3(cos(a), sin(a), 0)
		k.rod(d * -0.17, d * 0.17, 0.014, 4)
		for g: float in [-1.0, 1.0]:
			var e := Vector3(-d.y, d.x, 0)
			k.rod(d * 0.10 * g, d * 0.155 * g + e * 0.05, 0.010, 4).rod(d * 0.10 * g, d * 0.155 * g - e * 0.05, 0.010, 4)
	return k
