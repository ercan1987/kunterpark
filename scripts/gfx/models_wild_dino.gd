class_name ModelsWildDino
extends RefCounted
## Urzeit: rote Erde, Schachtelhalme, Palmfarne, Schirmaraukarien, bunte heiße Quellen, Basaltsäulen, Knochen, Nester,
## lebende Riesen am Zaun und ein rauchender Vulkan mit Lavafällen.

const W := preload("res://scripts/gfx/models_wild.gd")
const F := preload("res://scripts/gfx/models_film.gd")
const K := preload("res://scripts/gfx/dino_kit.gd")
const M := preload("res://scripts/gfx/models.gd")
const T0 := Color("1f5a4a")
const T1 := Color("3c8a58")
const T2 := Color("93b549")
const T3 := Color("e6cb58")
const E0 := Color("7d4430")          ## rote Erde und Fels
const E1 := Color("b0683f")
const E2 := Color("dc9a5c")
const BAS := Color("5d5866")
const BAS2 := Color("8d8794")
const BARK := Color("7a5140")
const LAVA := Color("ff7a22")
const LAVA2 := Color("ffd24a")
const MOSS := Color("8aa84a")


static func add(o: Dictionary) -> void:
	var was := MeshKit.recolor
	MeshKit.recolor = false
	o["wild_dino_cycad"] = _cycad()
	o["wild_dino_horsetail"] = _horsetail(5, 4.4)
	o["wild_dino_tailbig"] = _horsetail(4, 10.0)
	o["wild_dino_treefern"] = _treefern()
	o["wild_dino_fern"] = _fern()
	o["wild_dino_bloom"] = _bloom()
	o["wild_dino_rock"] = _rock()
	o["wild_dino_basalt"] = _basalt(9, 1.7, 1)
	o["wild_dino_basaltbig"] = _basalt(19, 7.0, 4)
	o["wild_dino_spring"] = _spring(1.7)
	o["wild_dino_nest"] = _nest()
	o["wild_dino_skull"] = _skull()
	o["wild_dino_bones"] = _bones()
	o["wild_dino_track"] = _track()
	o["wild_dino_crack"] = _crack()
	o["wild_dino_edge"] = _edge()
	o["wild_dino_arau0"] = _arau(15.0, 0)
	o["wild_dino_arau1"] = _arau(20.0, 1)
	o["wild_dino_bronto"] = _bronto(K.TEAL.lerp(K.LEAF, 0.35))
	o["wild_dino_family"] = _family()
	o["wild_dino_rex"] = _rex()
	o["wild_dino_ribs"] = _ribs()
	o["wild_dino_terrace"] = _terrace()
	for i in 2:
		o["wild_dino_volcano%d" % i] = _volcano(i)
	o["wild_dino_mesa"] = _mesa()
	o["wild_dino_wader"] = _wader()
	o["wild_dino_cliff"] = _cliff()
	o["wild_dino_fall"] = _fall()
	o["wild_dino_ptero"] = _ptero()
	MeshKit.recolor = was


# --- Pflanzen ------------------------------------------------------------------------------------------------------

static func _cycad() -> MeshKit:                   ## Palmfarn: dicker Schuppenstamm, steife Wedel, Zapfen
	var k := MeshKit.new()
	k.paint(BARK, 0.05).lathe([Vector2(0.34, -0.1), Vector2(0.42, 0.35), Vector2(0.38, 0.8), Vector2(0.26, 1.05), Vector2(0, 1.1)], 10)
	for i in 22:
		var a := i * 2.4
		var y := 0.10 + 0.038 * i
		k.paint(BARK.lightened(0.13 * (i % 3)), 0.05).push(Vector3(cos(a) * 0.40, y, sin(a) * 0.40), Vector3(0, -rad_to_deg(a), -58)).sph(Vector3(0.10, 0.05, 0.10), 6, 4).pop()
	for i in 13:
		W.leaf(k, Vector3(0, 1.0, 0), i * 2.4, 1.75 - 0.03 * i, 0.27, 1.05 - 0.05 * (i % 4), 0.62 + 0.12 * (i % 3), T0.lerp(T1, 0.6), T2 if i % 3 else T3, 8, 0.55, 0.2)
	k.paint(Color("e88a3a"), 0.3).push(Vector3(0, 1.05, 0)).lathe([Vector2(0.13, 0), Vector2(0.17, 0.18), Vector2(0.12, 0.42), Vector2(0, 0.55)], 10).pop()
	for i in 14:
		var a := i * 2.4
		k.paint(Color("ffbe5a"), 0.3).push(Vector3(cos(a) * 0.15, 1.12 + 0.027 * i, sin(a) * 0.15)).ball(0.035, 5).pop()
	return k


static func _horsetail(n: int, h: float) -> MeshKit:      ## Schachtelhalme: gegliederte Stäbe mit Quirlen aus Nadeln
	var k := MeshKit.new()
	for s in n:
		var a := s * 2.4
		var p := Vector3(cos(a), 0, sin(a)) * (0.16 * h * 0.35 * sqrt(float(s)))
		var hh := h * (1.0 - 0.13 * s)
		var r := 0.030 * h * (1.0 - 0.08 * s)
		var tilt := Vector3(sin(a * 1.7) * 0.06, 0, cos(a * 1.3) * 0.06)
		var parts := 6
		for i in parts:
			var y0 := hh * i / parts
			var q := p + tilt * y0 + Vector3(0, y0, 0)
			var rr := r * (1.0 - 0.75 * float(i) / parts)
			k.paint(T1.lerp(T2, float(i) / parts), 0.15).push(q).cyl(rr, hh / parts + 0.02, rr * 0.2, 7, rr * 0.86).pop()
			k.paint(Color("e6b45a") if i % 2 else BARK, 0.1).push(q + Vector3(0, hh / parts, 0)).cyl(rr * 1.12, 0.05 * h * 0.3, 0.01, 7).pop()
			if i > 0:
				var m := 7
				for j in m:
					W.leaf(k, q + Vector3(0, hh / parts * 0.98, 0), TAU * j / m + i * 0.35, h * 0.155 * (1.15 - 0.85 * float(i) / parts), h * 0.011, h * 0.045, h * 0.02, T1, T3 if j % 3 == 0 else T2, 2, 0.0, 0.0)
		k.paint(Color("e88a3a"), 0.2).push(p + tilt * hh + Vector3(0, hh, 0)).lathe([Vector2(r * 0.4, 0), Vector2(r * 0.75, r * 1.2), Vector2(0, r * 3.6)], 8).pop()
	return k


static func _treefern() -> MeshKit:
	var k := MeshKit.new()
	k.paint(BARK.darkened(0.1), 0.05).tube([Vector3(0, -0.1, 0), Vector3(0.10, 1.5, 0), Vector3(0.0, 3.1, 0.05)], [0.30, 0.20, 0.24], 8, false)
	for i in 12:
		var a := i * 2.4
		k.paint(BARK.lightened(0.12), 0.05).push(Vector3(cos(a) * 0.21 + 0.04, 0.3 + i * 0.22, sin(a) * 0.21), Vector3(0, -rad_to_deg(a), -40)).sph(Vector3(0.09, 0.05, 0.08), 6, 4).pop()
	for ring in 2:
		for i in 10:
			W.leaf(k, Vector3(0, 3.05 + ring * 0.10, 0), TAU * i / 10.0 + ring * 0.32, 2.7 - ring * 0.8, 0.44, 0.85 + ring * 0.7, 1.25 - ring * 0.45, T0.lerp(T1, 0.7), T2 if ring == 0 else T3, 8, 0.48)
	for i in 4:
		k.paint(T3, 0.2).push(Vector3(0.12 * cos(i * 1.6), 3.42, 0.12 * sin(i * 1.6)), Vector3(0, i * 90, 70)).torus(0.19, 0.055, 9, 5).pop()
	return k


static func _fern() -> MeshKit:
	var k := MeshKit.new()
	for i in 9:
		W.leaf(k, Vector3(0, 0.02, 0), i * 2.4, 0.95 + 0.12 * (i % 3), 0.17, 0.62 - 0.04 * i, 0.40, T0.lerp(T1, 0.8), [T2, T3, T1.lerp(T2, 0.5)][i % 3], 6, 0.5, 0.2)
	for i in 2:
		k.paint(T3, 0.2).push(Vector3(0.10 * (i * 2 - 1), 0.42, 0.03), Vector3(0, i * 70, 74)).torus(0.09, 0.028, 8, 4).pop()
	return k


static func _bloom() -> MeshKit:                   ## Urblüten: dicke wachsige Sterne auf kurzen Stielen
	var k := MeshKit.new()
	for s in 3:
		var a := s * 2.1
		var p := Vector3(cos(a) * 0.34, 0.42 + 0.22 * s, sin(a) * 0.34)
		k.paint(T1, 0.1).tube([Vector3(p.x * 0.3, 0, p.z * 0.3), Vector3(p.x * 0.8, p.y * 0.6, p.z * 0.8), p], [0.04, 0.035, 0.03], 5, false)
		var c: Color = [Color("ff8a5a"), Color("ffd36a"), Color("f2708a")][s]
		for ring in 2:
			for i in 7:
				W.leaf(k, p, TAU * i / 7.0 + ring * 0.4, 0.34 - ring * 0.10, 0.10, 0.10 + ring * 0.12, 0.03, c.darkened(0.08), c.lightened(0.35), 3, 0.0, 0.3)
		k.paint(LAVA2, 0.3, 0.15).push(p + Vector3(0, 0.08, 0)).lathe([Vector2(0.06, 0), Vector2(0.05, 0.10), Vector2(0, 0.14)], 7).pop()
	for i in 6:
		W.leaf(k, Vector3(0, 0.02, 0), i * 1.05, 0.62, 0.17, 0.22, 0.18, T0.lerp(T1, 0.6), T1.lerp(T2, 0.6), 4)
	return k


static func _arau(h: float, kind: int) -> MeshKit:        ## Schirmaraukarie: hoher Stamm, oben flache Etagen
	var k := MeshKit.new()
	var tr := []
	var rr := []
	for i in 8:
		var t := i / 7.0
		tr.push_back(Vector3(sin(t * 2.2 + kind) * 0.6 - sin(kind) * 0.6, h * t - 0.4, cos(t * 1.7 + kind) * 0.4 - cos(kind) * 0.4))
		rr.push_back(lerpf(0.80, 0.24, pow(t, 0.7)) + 0.5 * pow(1.0 - t, 6.0))
	k.paint(BARK, 0.05).tube(tr, rr, 10, false)
	for i in 16:
		var t := 0.05 + i * 0.045
		var j := mini(int(t * 7.0), 6)
		var q: Vector3 = (tr[j] as Vector3).lerp(tr[j + 1], t * 7.0 - j)
		k.paint(BARK.darkened(0.12), 0.05).push(q).torus(lerpf(rr[j], rr[j + 1], t * 7.0 - j) * 1.0, 0.07, 9, 4).pop()
	for lay in 5:
		var t := 0.62 + lay * 0.095
		var j := mini(int(t * 7.0), 6)
		var q: Vector3 = (tr[j] as Vector3).lerp(tr[j + 1], t * 7.0 - j)
		var l: float = h * [0.30, 0.34, 0.31, 0.23, 0.13][lay]
		for i in 7:
			var a := TAU * i / 7.0 + lay * 0.55 + kind
			var d := Vector3(cos(a), 0, sin(a))
			var e := q + d * l + Vector3(0, l * 0.20, 0)
			k.paint(BARK, 0.05).tube([q, q + d * l * 0.55 - Vector3(0, l * 0.02, 0), e], [0.13, 0.09, 0.04], 5, false)
			for s in 2:                           # Nadelpolster
				var p := q + d * l * (0.58 + s * 0.36) + Vector3(0, l * (0.04 + 0.12 * s), 0)
				var first := k.v.size()
				k.push(p, Vector3(0, -rad_to_deg(a), 0)).sph(Vector3(l * 0.27, l * 0.095, l * 0.23), 7, 4).pop()
				for v in range(first, k.v.size()):
					k.c[v] = T0.lerp(T1, clampf(k.n[v].y * 0.6 + 0.4, 0.0, 1.0)).lerp(T2, smoothstep(0.35, 0.95, k.n[v].y) * (0.65 + 0.35 * sin(v * 3.7)))
	return k


static func _edge() -> MeshKit:                    ## Saum am Weg: Farne zwischen runden Steinen
	var k := MeshKit.new()
	for i in 7:
		var x := -0.95 + i * 0.32
		if i % 2 == 0:
			K.boulder(k, Vector3(x, 0.02, -0.22 - 0.05 * (i % 3)), Vector3(0.20, 0.15, 0.17) * (0.9 + 0.3 * (i % 3)), E1.lerp(BAS2, 0.3 * (i % 2)), i * 1.3, MOSS, 7)
		else:
			for j in 5:
				W.leaf(k, Vector3(x, 0.0, -0.32), j * 1.256 + i, 0.46, 0.09, 0.34, 0.20, T0.lerp(T1, 0.8), T2 if j % 2 else T3, 4, 0.45)
	return k


# --- Steine, Quellen, Spuren ---------------------------------------------------------------------------------------

static func _rock() -> MeshKit:
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 0.95, 0.70, 0.0], [0.85, 0.35, 0.50, 0.38, 2.0], [-0.70, 0.48, 0.42, 0.30, 4.0]]:
		K.boulder(k, Vector3(e[0], 0.08, e[1]), Vector3(e[2], e[3], float(e[2]) * 0.86), E1, e[4], MOSS, 10)
	for i in 4:
		W.leaf(k, Vector3(-0.15, 0.68, 0.1), i * 1.6, 0.50, 0.09, 0.28, 0.24, T1, T2, 4, 0.45)
	return k


static func _basalt(n: int, h: float, seed_: int) -> MeshKit:     ## sechseckige Säulen wie Orgelpfeifen
	var k := MeshKit.new()
	var r := 0.30 + h * 0.055
	for i in n:
		var q := i
		var ring := 0 if i == 0 else 1 if i < 7 else 2
		var a := 0.0 if i == 0 else TAU * (q - 1) / 6.0 if ring == 1 else TAU * (q - 7) / 12.0 + 0.26
		var d := [0.0, r * 1.76, r * 3.25][ring] as float
		var hh := h * (1.0 - 0.24 * ring) * (0.72 + 0.34 * absf(sin(i * 2.3 + seed_)))
		var c := BAS.lerp(BAS2, 0.25 + 0.5 * absf(sin(i * 1.7)))
		k.push(Vector3(cos(a) * d, -0.2, sin(a) * d), Vector3(sin(i * 1.9) * 2.0, 30, cos(i * 2.3) * 2.0))
		var first := k.v.size()
		k.paint(c, 0.12).cyl(r, hh + 0.2, r * 0.10, 6)
		for v in range(first, k.v.size()):
			if k.n[v].y > 0.7:
				k.c[v] = MOSS.lerp(BAS2, 0.35 + 0.3 * sin(i * 3.1))
		k.pop()
	return k


## Bunte heiße Quelle: tiefblau in der Mitte, dann türkis, grün, gelb, orange, rostrot
static func _pool(k: MeshKit, r: float, y := 0.05, steps := 9) -> void:
	var cols := [Color("1f6fc4"), Color("2f9fdc"), Color("48d0d8"), Color("8fe0a8"), Color("f3e36a"), Color("ffb23e"), Color("f0752c"), Color("c04a2a")]
	W.sheet(k, 30, steps, func(u: float, w: float) -> Vector3:
		var a := u * TAU
		var q := w * r * (1.0 + 0.10 * sin(a * 3.0 + 1.0) * w + 0.05 * sin(a * 7.0) * w)
		return Vector3(cos(a) * q, y + 0.10 * r * 0.35 * smoothstep(0.78, 0.92, w) - 0.16 * smoothstep(0.93, 1.0, w), sin(a) * q),
		func(_u: float, w: float, _p: Vector3, _n: Vector3) -> Color:
			var f := clampf(pow(w, 1.25) * 7.6, 0.0, 6.999)
			return (cols[int(f)] as Color).lerp(cols[int(f) + 1], f - floorf(f)), true, false, 0.75)


static func _spring(r: float) -> MeshKit:
	var k := MeshKit.new()
	_pool(k, r)
	for i in 5:
		var a := i * 1.4 + 0.5
		K.boulder(k, Vector3(cos(a) * r * 1.02, 0.0, sin(a) * r * 1.02), Vector3(0.24, 0.17, 0.20) * (0.8 + 0.35 * (i % 3)), E2, i, Color(0, 0, 0, 0), 7)
	return k


static func _terrace() -> MeshKit:                 ## Sinterterrassen: Quellen in Stufen, 11 breit
	var k := MeshKit.new()
	for i in 6:
		var h := 4.6 - i * 0.82
		var r := 1.7 + i * 0.95
		var z := i * 0.95
		k.push(Vector3(0.4 * sin(i * 1.9), 0, z - 2.0))
		k.paint(Color("ffe9c4").lerp(Color("f2a65a"), 0.14 * i), 0.25).lathe([Vector2(r * 1.10, -0.3), Vector2(r * 1.03, h * 0.5), Vector2(r * 1.05, h - 0.16), Vector2(r * 0.98, h)], 26)
		for j in 26:
			var a := TAU * j / 26.0
			k.paint([Color("ffd08a"), Color("f08a42"), Color("fff0d2")][j % 3], 0.4).push(Vector3(cos(a) * r * 1.03, h - 0.42, sin(a) * r * 1.03)).sph(Vector3(0.17, 0.55 + 0.25 * sin(j * 2.3), 0.17), 6, 5).pop()
		_pool(k, r * 0.99, h - 0.06, 7)
		k.pop()
	return k


static func _nest() -> MeshKit:
	var k := MeshKit.new()
	K.nest(k, Vector3.ZERO, 0.95, 30)
	K.egg(k, Vector3(-0.30, 0.10, 0.10), 0.72, Color("fff0cf"), K.TEAL, Vector3(8, 0, 12), 14)
	K.egg(k, Vector3(0.32, 0.10, -0.12), 0.66, Color("d8efe2"), K.RUST, Vector3(-6, 40, -10), 14)
	K.hatchling(k, Vector3(0.12, 0.08, 0.42), 0.62, K.LEAF)
	return k


static func _skull() -> MeshKit:
	var k := MeshKit.new()
	K.skull(k, Vector3(0, 0.0, 0), 1.25, Vector3(-5, 24, 6), true)
	for i in 3:
		W.leaf(k, Vector3(-0.5, 0, -0.2), i * 1.3 + 1.0, 0.8, 0.15, 0.5, 0.3, T1, T2, 5, 0.5)
	return k


static func _bones() -> MeshKit:
	var k := MeshKit.new()
	K.bone(k, Vector3(-0.9, 0.12, 0.2), Vector3(0.5, 0.16, -0.35), 0.11)
	K.bone(k, Vector3(-0.2, 0.26, -0.5), Vector3(0.55, 0.12, 0.6), 0.09)
	for i in 4:
		K.ell(k, Vector3(0.75 + 0.05 * i, 0.10, -0.55 + i * 0.20), Vector3(0.13, 0.12, 0.08), K.BONE.darkened(0.04 * i), Vector3(0, i * 9, 0), 7)
	return k


static func _track() -> MeshKit:                   ## drei Riesentritte hintereinander
	var k := MeshKit.new()
	for i in 3:
		K.track(k, Vector3(0.42 * (1 if i % 2 else -1), 0.02, -1.5 + i * 1.5), 1.25, 6.0 * (1 if i % 2 else -1), E0.darkened(0.12))
	return k


static func _crack() -> MeshKit:                   ## glühender Riss in dunkler Kruste
	var k := MeshKit.new()
	for i in 9:
		var a := i * 2.4
		K.boulder(k, Vector3(cos(a) * (0.35 + 0.10 * i), 0.0, sin(a) * (0.30 + 0.07 * i)), Vector3(0.34, 0.14, 0.30), BAS.darkened(0.2), i, Color(0, 0, 0, 0), 7)
	k.paint(LAVA, 0.4, 0.9)
	for i in 3:
		var a := i * 2.1 + 0.4
		k.tube([Vector3(0, 0.06, 0), Vector3(cos(a) * 0.45, 0.075, sin(a) * 0.38), Vector3(cos(a + 0.4) * 0.95, 0.05, sin(a + 0.4) * 0.80)], [0.10, 0.075, 0.02], 6)
	k.paint(LAVA2, 0.4, 1.0).push(Vector3(0, 0.07, 0)).sph(Vector3(0.16, 0.05, 0.14), 9, 4).pop()
	return k


# --- Die Bewohner --------------------------------------------------------------------------------------------------

static func _grow(k: MeshKit, s: float) -> MeshKit:
	for i in k.v.size():
		k.v[i] *= s
	return k


static func _bronto(c: Color) -> MeshKit:          ## lebensgroßer Langhals, 17 hoch, zupft an einem Baum
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 5.4)
	K.longneck(k, c)
	for i in 5:                                # Zweig im Maul
		W.leaf(k, Vector3(0.05, 3.02, 1.58), i * 1.25, 0.42, 0.08, 0.10, 0.16, T1, T3, 4, 0.4)
	K.ptero(k.push(Vector3(0, 1.72, -0.35), Vector3(0, 160, 0), Vector3.ONE * 0.22), K.RUST)       # ein Mitfahrer auf dem Rücken
	k.pop()
	k.pop()
	return k


static func _wader() -> MeshKit:                   ## Herde, die durchs flache Meer zieht
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 7.5, 0], [13.0, -7.0, 6.2, 1], [-12.0, -5.0, 6.6, 2], [5.0, 10.0, 3.0, 1]]:
		k.push(Vector3(e[0], -float(e[2]) * 0.45, e[1]), Vector3(0, 8 * float(e[3]), 0), Vector3.ONE * float(e[2]))
		K.longneck(k, [K.TEAL, K.SKY.lerp(K.TEAL, 0.4), K.PLUM.lerp(K.TEAL, 0.35)][e[3]])
		k.pop()
	return k


static func _family() -> MeshKit:                  ## Dreihorn-Mama mit zwei Kindern
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 2.0)
	K.trice(k, K.SUN)
	k.pop()
	k.push(Vector3(2.4, 0, 0.9), Vector3(0, -38, 0), Vector3.ONE * 0.95)
	K.trice(k, K.LEAF, K.BELLY, K.SUN)
	k.pop()
	k.push(Vector3(-2.2, 0, 1.3), Vector3(0, 26, 0), Vector3.ONE * 0.80)
	K.trice(k, K.ROSE, K.BELLY, K.PLUM)
	k.pop()
	return k


static func _rex() -> MeshKit:                     ## T-Rex guckt neugierig über den Zaun, 10 hoch
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 4.2)
	K.rex(k, K.RUST, 20.0)
	k.pop()
	return k


static func _ribs() -> MeshKit:                    ## Riesengerippe, der Weg führt fast hindurch
	var k := MeshKit.new()
	var spine := []
	for i in 13:
		var t := i / 12.0
		spine.push_back(Vector3(sin(t * 2.6) * 0.8, 4.6 * sin(clampf(t * 1.05 + 0.10, 0.0, 1.0) * PI) + 0.5, -9.0 + t * 18.0))
	for i in 13:
		K.ell(k, spine[i], Vector3(0.52, 0.46, 0.55), K.BONE, Vector3.ZERO, 9, 0.2)
		if i > 1 and i < 11:
			for g: float in [-1.0, 1.0]:
				var q: Vector3 = spine[i]
				var w := 2.9 * sin((i - 1) / 10.0 * PI) + 0.9
				k.paint(K.BONE.darkened(0.03 * (i % 2)), 0.2).tube([q, q + Vector3(g * w * 0.62, 0.15, 0.1), q + Vector3(g * w, -q.y * 0.42, 0.25), Vector3(q.x + g * w * 0.86, -0.3, q.z + 0.35)], [0.26, 0.25, 0.22, 0.13], 8)
	K.skull(k, Vector3(0.7, -0.35, 10.2), 3.0, Vector3(-4, -10, 5), true)
	for i in 5:
		W.leaf(k, spine[3 + i], i * 2.4, 1.8, 0.4, 0.8, 1.6, T1, T2, 6, 0.45)
	return k


static func _ptero() -> MeshKit:                   ## fliegt nach +z, Flügel schlagen im Shader (|x| ab 0.15)
	var k := MeshKit.new()
	K.ptero(k, K.PLUM)
	return k


# --- Vulkane und Ferne ---------------------------------------------------------------------------------------------

static func _earthy(p: Vector3, n: Vector3, green := 0.6) -> Color:
	var l := clampf(n.dot(Vector3(-0.45, 0.75, -0.48)), 0.0, 1.0)
	var c := E0.lerp(E1, smoothstep(0.10, 0.55, l)).lerp(E2, smoothstep(0.55, 0.95, l))
	return c.lerp(T1.lerp(T2, l), green * smoothstep(0.50, 0.80, n.y) * smoothstep(0.35, 0.65, W.ns(p.x * 0.12 + 7.0, p.z * 0.12)))


static func _cone(k: MeshKit, r: float, h: float, mouth: float, seed_: float, flows: int, green := 0.8) -> void:
	W.sheet(k, 46, 16, func(u: float, w: float) -> Vector3:
		var a := u * TAU
		var q := lerpf(mouth, r, pow(w, 1.45))
		var rib := 1.0 + (0.07 * sin(a * 9.0 + seed_) + 0.10 * W.ns(cos(a) * 2.5 + seed_, sin(a) * 2.5)) * smoothstep(0.0, 0.4, w)
		return Vector3(cos(a) * q * rib, h * pow(1.0 - w, 1.10) - 1.0, sin(a) * q * rib), func(u: float, w: float, p: Vector3, n: Vector3) -> Color:
			var c := _earthy(p, n, green * smoothstep(0.45, 0.8, w)).lerp(BAS.darkened(0.15), smoothstep(0.55, 0.05, w) * 0.8)
			for f in flows:                       # Lavarinnen
				var mid := fposmod(0.25 + 0.13 * sin(f * 2.4 + seed_) + (f - (flows - 1) * 0.5) * 0.085 + 0.018 * sin(w * 11.0 + f * 2.0), 1.0)
				var d := absf(fposmod(u - mid + 0.5, 1.0) - 0.5) * lerpf(mouth, r, w)
				var reach := 0.55 + 0.25 * sin(f * 3.1 + seed_)
				if w < reach:
					c = c.lerp(LAVA.lerp(LAVA2, 0.6 * smoothstep(0.9, 0.0, d)), smoothstep(1.7, 0.7, d))
			return c)
	k.paint(LAVA, 0.4, 1.0).push(Vector3(0, h - 2.6, 0)).lathe([Vector2(mouth * 0.95, 0), Vector2(0, 0.6)], 22).pop()
	k.paint(BAS.darkened(0.2), 0.1).push(Vector3(0, h - 1.1, 0)).torus(mouth * 1.02, mouth * 0.13, 26, 7).pop()


static func _smoke(k: MeshKit, p: Vector3, s: float, n := 9) -> void:
	for i in n:
		var t := i / float(n - 1)
		var a := i * 1.9
		var q := p + Vector3(t * t * 14.0 + sin(a) * 2.0, t * 24.0, cos(a) * 2.2) * s
		var first := k.v.size()
		k.push(q).sph(Vector3(4.2, 3.3, 4.0) * s * (0.55 + 0.75 * t), 11, 7).pop()
		for v in range(first, k.v.size()):
			k.c[v] = Color("a4889a").lerp(Color("ffe6d6"), clampf(k.n[v].y * 0.5 + 0.45 - k.n[v].x * 0.25, 0.0, 1.0)).lerp(LAVA, 0.55 * (1.0 - t) * clampf(-k.n[v].y, 0.0, 1.0))


static func _volcano(kind: int) -> MeshKit:        ## Vulkane in der Ferne, 46 und 34 hoch
	var k := MeshKit.new()
	_cone(k, [38.0, 44.0][kind], [48.0, 32.0][kind], [5.0, 9.0][kind], kind * 3.0, [3, 2][kind])
	_smoke(k, Vector3(0, [47.0, 31.0][kind], 0), [0.95, 1.1][kind])
	return k


static func _mesa() -> MeshKit:                    ## grüne Tafelberge
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 19.0, 13.0, 26.0], [24.0, 6.0, 9.0, 8.0, 17.0], [-22.0, 4.0, 7.0, 7.0, 34.0]]:
		var h: float = e[4]
		k.push(Vector3(e[0], -2, e[1]))
		var at := func(u: float, w: float) -> Vector3:
			var a := u * TAU
			var rib := 0.90 + 0.10 * absf(sin(a * 6.0 + h)) + 0.16 * W.ns(cos(a) * 2.0 + h, sin(a) * 2.0)
			var talus := 1.0 + 1.2 * pow(maxf(0.0, (w - 0.62) / 0.38), 1.6)
			return Vector3(cos(a) * float(e[2]) * rib * talus, h * (1.0 - w), sin(a) * float(e[3]) * rib * talus)
		W.sheet(k, 30, 11, at, func(_u: float, w: float, p: Vector3, n: Vector3) -> Color:
			var b := 0.5 + 0.5 * sin(p.y * 0.9)
			return E0.lerp(E2, 0.2 + 0.6 * b).lerp(T1.lerp(T2, clampf(n.y, 0.0, 1.0)), maxf(smoothstep(0.70, 1.0, w), smoothstep(0.10, 0.0, w))))
		W.sheet(k, 30, 3, func(u: float, w: float) -> Vector3:
			var p: Vector3 = at.call(u, 0.0)
			return Vector3(p.x * (1.0 - w), h + 1.6 * sin(w * PI * 0.5), p.z * (1.0 - w)), func(u: float, w: float, _p: Vector3, _n: Vector3) -> Color: return T1.lerp(T2, 0.4 + 0.4 * sin(u * 40.0 + w * 9.0)), true)
		for i in 7:
			var a := i * 2.4
			var q := Vector3(cos(a) * float(e[2]) * 0.55, h + 1.0, sin(a) * float(e[3]) * 0.55)
			k.paint(BARK, 0.05).rod(q, q + Vector3(0, 3.0, 0), 0.22, 5)
			K.ell(k, q + Vector3(0, 3.6, 0), Vector3(2.0, 0.75, 2.0), T1.lerp(T2, 0.3), Vector3.ZERO, 8, 0.1)
		k.pop()
	return k


const FALLS := [[-5.5, 5.0], [6.5, 4.0]]           ## Lavafälle: x, Breite

## Kulisse hinter dem Park: der große Vulkan mit Lavafällen über eine Basaltstufe, davor ein glühender See
static func _cliff() -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3(0, -1.5, -52))              # der Kegel beginnt hinter der Basaltstufe
	_cone(k, 46.0, 46.0, 7.0, 1.2, 4, 0.7)
	_smoke(k, Vector3(0, 45, 0), 1.25, 11)
	k.pop()
	for i in 31:                               # Basaltstufe
		var x := -45.0 + i * 3.0
		var hh := 9.5 + 3.2 * sin(i * 0.9) + 2.0 * sin(i * 2.3)
		var gap := FALLS.any(func(f: Array) -> bool: return absf(x - float(f[0])) < float(f[1]) * 0.5)
		if gap:
			hh = 9.0
		for j in 2:
			var c := BAS.lerp(BAS2, 0.2 + 0.4 * absf(sin(i * 1.7 + j)))
			k.push(Vector3(x + j * 1.5, -1, -2.0 - j * 2.6 - 1.2 * sin(i * 0.7)), Vector3(0, 30, 0))
			var first := k.v.size()
			k.paint(c, 0.12).cyl(1.95, hh + j * 1.8 + 1.0, 0.18, 6)
			for v in range(first, k.v.size()):
				if k.n[v].y > 0.7:
					k.c[v] = T1.lerp(T2, 0.5 + 0.4 * sin(i * 2.0)) if not gap else LAVA
			k.pop()
	W.sheet(k, 26, 5, func(u: float, w: float) -> Vector3:      # Lavasee
		var a := u * TAU
		var q := w * (1.0 + 0.10 * sin(a * 5.0))
		return Vector3(0.5 + cos(a) * 13.0 * q, 0.35, 6.0 + sin(a) * 5.0 * q), func(_u: float, w: float, p: Vector3, _n: Vector3) -> Color:
			return LAVA2.lerp(LAVA, smoothstep(0.2, 0.8, w + 0.4 * W.ns(p.x * 0.5, p.z * 0.5))).lerp(BAS.darkened(0.3), smoothstep(0.86, 1.0, w)), true, false, 0.4)
	for i in 20:
		var a := TAU * i / 20.0
		K.boulder(k, Vector3(0.5 + cos(a) * 13.6, 0.1, 6.0 + sin(a) * 5.5), Vector3(1.3, 0.85, 1.1) * (0.75 + 0.35 * absf(sin(i * 1.9))), BAS.darkened(0.12), i, Color(0, 0, 0, 0), 8)
	for i in 9:
		K.boulder(k, Vector3(-38.0 + i * 9.5, 0.2, 3.5 + 2.5 * sin(i * 1.7)), Vector3(3.0, 2.2, 2.4) * (0.7 + 0.4 * absf(sin(i * 2.6))), E1, i * 1.3, MOSS, 11)
	return k


static func _fall() -> MeshKit:                    ## fließende Lava, eigener Shader
	var k := MeshKit.new()
	for f: Array in FALLS:
		W.sheet(k, 6, 12, func(u: float, w: float) -> Vector3:
			return Vector3(float(f[0]) + (u - 0.5) * float(f[1]), lerpf(9.4, 0.4, w), 0.2 + 2.2 * pow(w, 0.6)), func(_u: float, _w: float, _p: Vector3, _n: Vector3) -> Color: return LAVA, false, true)
	return k
