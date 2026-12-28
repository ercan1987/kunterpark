class_name ModelsWildJungle
extends RefCounted
## Urwald: Riesenbäume mit Brettwurzeln und Lianen, Palmen, Baumfarne, Bananen, Farne, Karstfelsen, Wasserfallwand mit Tempel.

const W := preload("res://scripts/gfx/models_wild.gd")
const F := preload("res://scripts/gfx/models_film.gd")
const G0 := Color("0e4433")
const G1 := Color("1c6e3c")
const G2 := Color("3f9a3c")
const G3 := Color("86c544")
const G4 := Color("bfe05a")
const BARK := Color("6d4d3a")
const BARK2 := Color("94745a")
const MOSS := Color("5c9a3a")
const STONE := Color("8f937f")
const HOT := [Color("ff5a4a"), Color("ff9a2e"), Color("ff5fa2"), Color("ffd23e"), Color("c86bff")]


static func add(o: Dictionary) -> void:
	var was := MeshKit.recolor
	MeshKit.recolor = false
	for i in 2:
		o["wild_jungle_giant%d" % i] = _giant(i)
	o["wild_jungle_mid"] = _mid()
	o["wild_jungle_palm"] = _palm(9.5, 11, 3.6)
	o["wild_jungle_palmlow"] = _palm(3.4, 9, 2.3)
	o["wild_jungle_treefern"] = _treefern()
	o["wild_jungle_banana"] = _banana()
	o["wild_jungle_fern"] = _fern()
	o["wild_jungle_monstera"] = _monstera()
	o["wild_jungle_bush"] = _bush()
	for i in 2:
		o["wild_jungle_bloom%d" % i] = _bloom(i)
	o["wild_jungle_rafflesia"] = _rafflesia()
	o["wild_jungle_bamboo"] = _bamboo()
	o["wild_jungle_log"] = _log()
	o["wild_jungle_ruin"] = _ruin()
	o["wild_jungle_head"] = _head()
	o["wild_jungle_edge"] = _edge()
	for i in 2:
		o["wild_jungle_karst%d" % i] = _karst(i)
	o["wild_jungle_far"] = _far()
	o["wild_jungle_cliff"] = _cliff()
	o["wild_jungle_fall"] = _fall()
	o["wild_jungle_lily"] = _lily()
	o["wild_jungle_parrot"] = _parrot()
	o["wild_jungle_butterfly"] = _butterfly()
	MeshKit.recolor = was


static func _liana(k: MeshKit, p: Vector3, l: float, seed_: float) -> void:
	var q := []
	for i in 6:
		var t := i / 5.0
		q.push_back(p + Vector3(sin(t * 4.0 + seed_) * 0.28 * t, -l * t, cos(t * 3.0 + seed_ * 2.0) * 0.28 * t))
	k.paint(G1.lerp(BARK, 0.25), 0.1).tube(q, [0.09, 0.075, 0.07, 0.06, 0.05, 0.03], 4, false)
	for i in int(l * 1.5):
		var t := (i + 1.0) / (l * 1.5 + 1.0)
		var c := p + Vector3(sin(t * 4.0 + seed_) * 0.28 * t, -l * t, cos(t * 3.0 + seed_ * 2.0) * 0.28 * t)
		W.leaf(k, c, i * 2.4 + seed_, 0.62, 0.20, 0.05, 0.28, G1, G3, 2)


static func _giant(kind: int) -> MeshKit:
	var k := MeshKit.new()
	var h := [17.0, 21.0][kind] as float
	var trunk := []
	var rad := []
	for i in 8:
		var t := i / 7.0
		trunk.push_back(Vector3(sin(t * 2.6 + kind) * 0.7 - sin(kind) * 0.7, h * t - 0.6, cos(t * 2.1 + kind * 2.0) * 0.5 - cos(kind * 2.0) * 0.5))
		rad.push_back(lerpf(1.35, 0.62, pow(t, 0.6)) + 0.9 * pow(1.0 - t, 7.0))
	var first := k.v.size()
	k.paint([BARK, BARK2][kind], 0.06).tube(trunk, rad, 11, false)
	for i in range(first, k.v.size()):                # Moos am Fuß und auf einer Seite
		var m := clampf(1.0 - k.v[i].y / 6.5, 0.0, 1.0) * 0.55 + 0.42 * clampf(k.n[i].z, 0.0, 1.0) * W.ns(k.v[i].x * 1.5, k.v[i].y * 0.6)
		k.c[i] = k.c[i].lerp(MOSS, m)
	for i in 7:                                       # Brettwurzeln
		var a := TAU * i / 7.0 + kind
		var s := 1.0 + 0.35 * sin(i * 2.3)
		k.paint([BARK, BARK2][kind].lerp(MOSS, 0.30), 0.06).push(Vector3(cos(a) * 0.4, -0.5, sin(a) * 0.4), Vector3(0, -rad_to_deg(a), 0))
		k.prism(PackedVector2Array([Vector2(0, 0), Vector2(3.3 * s, 0), Vector2(2.4 * s, 0.75), Vector2(1.45 * s, 2.0), Vector2(1.05 * s, 4.4 * s), Vector2(0, 5.4 * s)]), 0.30).pop()
	var top: Vector3 = trunk[7]
	var blobs := []
	for i in 6:                                       # Äste und Schirmkrone
		var a := TAU * i / 6.0 + kind * 0.5
		var l := 4.6 + 1.5 * sin(i * 1.9 + kind)
		var e := top + Vector3(cos(a) * l, 1.6 + 0.9 * sin(i * 2.7), sin(a) * l)
		k.paint(BARK2.darkened(0.12), 0.06).tube([top - Vector3(0, 2.0 + 0.6 * (i % 3), 0), top + Vector3(cos(a) * l * 0.45, 0.2, sin(a) * l * 0.45), e], [0.42, 0.28, 0.14], 6, false)
		blobs.push_back([e + Vector3(0, 0.6, 0), 2.7 + 0.5 * sin(i * 1.3)])
	blobs.push_back([top + Vector3(0, 2.6, 0), 3.4])
	F._crown(k, blobs, 430, 1.30, G0, [G3, G2.lerp(G4, 0.35)][kind], 7, 0.62)
	for i in 11:
		var a := i * 2.4 + kind
		var r := 2.6 + 3.2 * absf(sin(i * 1.7))
		_liana(k, top + Vector3(cos(a) * r, 0.6, sin(a) * r), 5.0 + 6.0 * absf(sin(i * 2.9 + kind)), i)
	for i in 6:                                       # Aufsitzer am Stamm
		var a := i * 2.1
		var y := 4.5 + i * 1.7
		var c: Vector3 = (trunk[clampi(int(y / h * 7.0), 0, 6)] as Vector3).lerp(trunk[clampi(int(y / h * 7.0) + 1, 0, 7)], 0.5) + Vector3(cos(a) * 0.85, 0, sin(a) * 0.85)
		c.y = y
		for j in 6:
			W.leaf(k, c, a + (j - 2.5) * 0.5, 1.15, 0.13, 0.7, 0.75, G1, G4, 3)
		if i % 2 == 0:
			k.paint(HOT[i % 5], 0.2, 0.25).push(c + Vector3(cos(a) * 0.25, 0.35, sin(a) * 0.25)).ball(0.22, 7).pop()
	return k


static func _mid() -> MeshKit:                     ## Baum der mittleren Etage, etwa 9 hoch
	var k := MeshKit.new()
	k.paint(BARK, 0.06).tube([Vector3(0, -0.3, 0), Vector3(0.35, 2.0, 0.1), Vector3(-0.15, 4.2, 0.2), Vector3(0.2, 6.2, 0)], [0.50, 0.30, 0.25, 0.18], 7, false)
	for i in 5:
		var a := TAU * i / 5.0
		k.paint(BARK.lerp(MOSS, 0.4), 0.06).tube([Vector3(cos(a) * 1.35, -0.2, sin(a) * 1.35), Vector3(cos(a) * 0.55, 0.65, sin(a) * 0.55), Vector3(0.15, 1.7, 0.05)], [0.10, 0.17, 0.12], 5, false)
	F._crown(k, [[Vector3(0.1, 7.2, 0), 2.1], [Vector3(1.8, 6.3, 0.6), 1.5], [Vector3(-1.7, 6.5, -0.4), 1.6], [Vector3(0.2, 6.2, -1.7), 1.4], [Vector3(-0.1, 6.0, 1.7), 1.4]], 210, 0.95, G0, G3.lerp(G2, 0.2), 6, 0.75)
	for i in 5:
		var a := i * 1.35 + 0.4
		_liana(k, Vector3(cos(a) * 1.8, 5.8, sin(a) * 1.8), 2.6 + (i % 3) * 0.9, i * 1.7)
	return k


static func _palm(h: float, fronds: int, l: float) -> MeshKit:
	var k := MeshKit.new()
	var bend := h * 0.16
	var tr := []
	var rr := []
	for i in 9:
		var t := i / 8.0
		tr.push_back(Vector3(bend * t * t, h * t - 0.2, 0.1 * sin(t * 5.0)))
		rr.push_back((0.10 + h * 0.013) * (1.35 - 0.55 * t + (0.10 if i % 2 else 0.0)) + 0.14 * pow(1.0 - t, 6.0))
	k.paint(BARK2, 0.08).tube(tr, rr, 7, false)
	var top: Vector3 = tr[8]
	for i in fronds:
		var a := TAU * i / fronds + 0.2
		W.leaf(k, top, a, l * (0.92 + 0.16 * sin(i * 2.3)), l * 0.17, l * (0.34 + 0.10 * (i % 3)), l * (0.62 + 0.15 * (i % 2)), G1, G3 if i % 3 else G4, 9, 0.52)
	for i in 5:
		k.paint(Color("7a4f2e"), 0.4).push(top + Vector3(cos(i * 1.3) * 0.24, -0.20, sin(i * 1.3) * 0.24)).ball(0.17, 7).pop()
	return k


static func _treefern() -> MeshKit:
	var k := MeshKit.new()
	k.paint(BARK.darkened(0.12), 0.05).tube([Vector3(0, -0.1, 0), Vector3(0.08, 1.2, 0), Vector3(0.0, 2.5, 0.05)], [0.24, 0.17, 0.20], 7, false)
	for ring in 2:
		for i in 9:
			W.leaf(k, Vector3(0, 2.45 + ring * 0.08, 0), TAU * i / 9.0 + ring * 0.35, 2.1 - ring * 0.6, 0.36, 0.65 + ring * 0.55, 1.05 - ring * 0.4, G1, G3 if ring == 0 else G4, 7, 0.45)
	for i in 3:
		k.paint(G4, 0.2).push(Vector3(0.1 * cos(i * 2.0), 2.75, 0.1 * sin(i * 2.0)), Vector3(0, i * 120, 70)).torus(0.15, 0.045, 9, 5).pop()
	return k


static func _banana() -> MeshKit:
	var k := MeshKit.new()
	k.paint(G3.lerp(BARK2, 0.3), 0.15).tube([Vector3(0, -0.1, 0), Vector3(0.05, 1.0, 0), Vector3(0, 1.9, 0)], [0.21, 0.16, 0.11], 7, false)
	for i in 8:
		var a := TAU * i / 8.0
		W.leaf(k, Vector3(0, 1.35 + 0.08 * i, 0), a * 1.0 + (i % 2) * 0.3, 1.95 + 0.25 * sin(i * 1.7), 0.40, 1.35 + 0.12 * (i % 3), 0.75 + 0.35 * (i % 2), G2, G4, 7, 0.0, 0.35)
	k.paint(Color("8a3b6b"), 0.3).tube([Vector3(0.1, 1.9, 0), Vector3(0.55, 2.05, 0.1), Vector3(0.75, 1.55, 0.1)], [0.06, 0.05, 0.04], 5, false)
	for i in 7:
		var a := i * 0.9
		k.paint(Color("ffd84a"), 0.3).push(Vector3(0.75 + cos(a) * 0.13, 1.5 - (i / 4) * 0.2, 0.1 + sin(a) * 0.13), Vector3(sin(a) * 30, 0, -cos(a) * 30)).sph(Vector3(0.055, 0.16, 0.055), 6, 5).pop()
	k.paint(Color("a8407c"), 0.3).push(Vector3(0.76, 1.12, 0.1)).sph(Vector3(0.10, 0.18, 0.10), 7, 6).pop()
	return k


static func _fern() -> MeshKit:
	var k := MeshKit.new()
	for ring in 2:
		for i in 8:
			W.leaf(k, Vector3(0, 0.02, 0), TAU * i / 8.0 + ring * 0.4, 1.15 - ring * 0.32, 0.20, 0.60 + ring * 0.42, 0.55 - ring * 0.12, G1, G3 if ring == 0 else G4, 6, 0.45)
	return k


static func _monstera() -> MeshKit:                ## große Herzblätter auf Stielen
	var k := MeshKit.new()
	for i in 9:
		var a := i * 2.4
		var r := 0.16 + 0.055 * i
		var h := 1.15 - 0.075 * i
		var d := Vector3(cos(a), 0, sin(a))
		var e := d * r + Vector3(0, h, 0)
		k.paint(G2, 0.15).tube([Vector3(0, 0, 0), d * r * 0.35 + Vector3(0, h * 0.65, 0), e], [0.030, 0.024, 0.018], 4, false)
		W.leaf(k, e - d * 0.10, a, 0.85, 0.36, 0.12, 0.42, G1, G2.lerp(G3, 0.35 + 0.1 * (i % 4)), 5, 0.20, 0.18)
	return k


static func _bush() -> MeshKit:
	var k := MeshKit.new()
	F._crown(k, [[Vector3(0, 0.55, 0), 0.72], [Vector3(0.62, 0.38, 0.20), 0.50], [Vector3(-0.58, 0.42, -0.15), 0.54], [Vector3(0.05, 0.36, -0.60), 0.46]], 74, 0.50, G0, G3, 5, 0.80)
	for i in 5:
		var a := i * 2.4
		k.paint(HOT[(i * 2) % 5], 0.2, 0.15).push(Vector3(cos(a) * 0.62, 0.80 + 0.12 * sin(i * 2.0), sin(a) * 0.55)).ball(0.085, 6).pop()
	return k


static func _bloom(kind: int) -> MeshKit:          ## Helikonie und Strelitzie: leuchtende Stauden
	var k := MeshKit.new()
	for i in 7:
		W.leaf(k, Vector3(0, 0, 0), i * 0.95, 0.72, 0.17, 1.05 + 0.10 * (i % 3), 0.32, G1, G3, 4, 0.0, 0.3)
	for s in 3:
		var a := s * 2.1 + 0.5
		var d := Vector3(cos(a) * 0.20, 0, sin(a) * 0.20)
		var h := 1.45 + 0.18 * s
		k.paint(G2, 0.2).tube([Vector3.ZERO, d + Vector3(0, h * 0.6, 0), d * 1.6 + Vector3(0, h, 0)], [0.035, 0.03, 0.02], 4, false)
		for j in 5:
			var y := h - 0.62 + j * 0.15
			if kind == 0:
				W.leaf(k, d * 1.3 + Vector3(0, y, 0), a + PI * float(j % 2), 0.36 - j * 0.03, 0.075, 0.20, 0.0, Color("e8322c"), Color("ffb02e"), 3, 0.0, 0.7)
			else:
				W.leaf(k, d * 1.6 + Vector3(0, h - 0.02, 0), a + (j - 2) * 0.35, 0.42, 0.055, 0.30 + 0.06 * j, 0.0, Color("ff7a1e"), Color("ffc93a") if j % 2 else Color("5a6cff"), 3, 0.0, 0.7)
	return k


static func _rafflesia() -> MeshKit:
	var k := MeshKit.new()
	for i in 5:
		var a := TAU * i / 5.0
		k.paint(Color("e0484a"), 0.25).push(Vector3(cos(a) * 0.52, 0.16, sin(a) * 0.52), Vector3(0, -rad_to_deg(a), 14)).sph(Vector3(0.50, 0.09, 0.42), 12, 6).pop()
		for j in 5:
			k.paint(Color("ffd9b0"), 0.2).push(Vector3(cos(a + (j - 2) * 0.22) * (0.42 + 0.13 * (j % 3)), 0.27, sin(a + (j - 2) * 0.22) * (0.42 + 0.13 * (j % 3)))).sph(Vector3(0.06, 0.03, 0.06), 6, 4).pop()
	k.paint(Color("b8303a"), 0.2).push(Vector3(0, 0.22, 0)).torus(0.30, 0.12, 16, 7).pop()
	k.paint(Color("5c1c22"), 0.2).push(Vector3(0, 0.18, 0)).cyl(0.27, 0.05, 0.01, 14).pop()
	for i in 6:
		W.leaf(k, Vector3(0, 0.02, 0), i * 1.05 + 0.3, 1.25, 0.20, 0.25, 0.25, G1, G3, 4)
	return k


static func _bamboo() -> MeshKit:
	var k := MeshKit.new()
	for i in 9:
		var a := i * 2.4
		var r := 0.13 * i
		var p := Vector3(cos(a) * r, 0, sin(a) * r)
		var h := 6.4 - 0.32 * i + sin(i * 2.0) * 0.6
		var l := Vector3(cos(a), 0, sin(a)) * (0.35 + 0.10 * i)
		var pts := []
		var rad := []
		for j in 8:
			var t := j / 7.0
			pts.push_back(p + l * t * t + Vector3(0, h * t, 0))
			rad.push_back(0.095 * (1.0 - 0.45 * t) * (1.18 if j % 2 else 0.95))
		k.paint(G3.lerp(G4, 0.3 * (i % 3)), 0.35).tube(pts, rad, 6, false)
		for j in 9:
			var t := 0.42 + 0.062 * j
			W.leaf(k, p + l * t * t + Vector3(0, h * t, 0), j * 2.2 + i, 0.85, 0.075, 0.10, 0.50, G2, G4, 2)
	return k


static func _log() -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3(0, 0.38, 0), Vector3(0, 0, 88))
	k.paint(BARK, 0.05).push(Vector3(0, -2.2, 0)).lathe([Vector2(0.50, 0), Vector2(0.46, 1.2), Vector2(0.42, 3.0), Vector2(0.45, 4.4)], 11).pop()
	k.pop()
	for x: float in [-2.22, 2.2]:
		k.paint(Color("d9b98a"), 0.05).push(Vector3(x, 0.38, 0), Vector3(0, 0, 90)).cyl(0.42, 0.04, 0.01, 11).pop()
		k.paint(Color("a98458"), 0.05).push(Vector3(x * 1.012, 0.38, 0), Vector3(0, 0, 90)).torus(0.22, 0.03, 11, 4).pop()
	for i in 9:
		k.paint(MOSS.lerp(G4, 0.2 * (i % 3)), 0.03).push(Vector3(-1.9 + i * 0.47, 0.72, 0.10 * sin(i * 2.0)), Vector3(0, i * 40, 0)).sph(Vector3(0.36, 0.13, 0.30), 8, 5).pop()
	for i in 6:
		var x := -1.6 + i * 0.62
		k.paint(Color("ffe9c8"), 0.2).push(Vector3(x, 0.40, 0.40), Vector3(70, 0, 0)).cyl(0.05, 0.18, 0.02, 7).pop()
		k.paint([Color("ff7a4a"), Color("ffc24a"), Color("e95fa0")][i % 3], 0.3, 0.2).push(Vector3(x, 0.47, 0.58)).sph(Vector3(0.17, 0.08, 0.15), 9, 5).pop()
	for i in 5:
		W.leaf(k, Vector3(-2.0 + i, 0.05, 0.45 * (1 if i % 2 else -1)), i * 2.0, 0.9, 0.16, 0.55, 0.4, G1, G3, 5, 0.45)
	return k


static func _ruin() -> MeshKit:                    ## umgestürzte Säulen und ein Torbogen, überwuchert
	var k := MeshKit.new()
	for s: float in [-1.0, 1.0]:
		for i in 4:
			k.paint(STONE.darkened(0.04 * (i % 2)).lerp(MOSS, 0.16 * i), 0.06).push(Vector3(s * 1.7, 0.45 + i * 0.92, 0), Vector3(0, i * 7 * s, s * i * 0.8)).rbox(Vector3(1.05, 0.90, 1.05), 0.09, 1).pop()
	k.paint(STONE.lerp(MOSS, 0.35), 0.06).push(Vector3(-0.1, 4.05, 0), Vector3(0, 3, -3)).rbox(Vector3(4.9, 0.75, 1.25), 0.10, 1).pop()
	k.paint(STONE.lightened(0.1), 0.06).push(Vector3(0, 4.62, 0), Vector3(0, 0, -3)).rbox(Vector3(1.5, 0.9, 0.9), 0.10, 1).pop()
	k.paint(Color("e8b83a"), 0.8, 0.35).push(Vector3(0, 4.62, 0.48)).sph(Vector3(0.28, 0.28, 0.08), 12, 7).pop()
	for i in 7:
		_liana(k, Vector3(-2.1 + i * 0.68, 4.35, 0.62 if i % 2 else -0.62), 1.2 + 0.7 * absf(sin(i * 2.1)), i)
	k.paint(STONE.lerp(MOSS, 0.25), 0.06).push(Vector3(3.6, 0.35, 0.9), Vector3(0, 35, 90)).cyl(0.45, 2.4, 0.08, 10).pop()
	for i in 6:
		W.leaf(k, Vector3(1.9 * (1 if i % 2 else -1), 0.05, 0.7 - 0.25 * i), i * 1.9, 1.2, 0.20, 0.7, 0.5, G1, G3, 6, 0.45)
	return k


static func _head() -> MeshKit:                    ## riesiger moosiger Steinkopf, freundlich
	var k := MeshKit.new()
	k.paint(STONE, 0.05).push(Vector3(0, 2.1, 0)).rbox(Vector3(3.5, 4.4, 3.0), 0.55, 3).pop()
	k.paint(STONE.darkened(0.08), 0.05).push(Vector3(0, 3.35, 1.35)).rbox(Vector3(3.1, 0.55, 0.75), 0.22, 2).pop()
	k.paint(STONE.lightened(0.05), 0.05).push(Vector3(0, 2.25, 1.75)).rbox(Vector3(0.85, 1.5, 0.75), 0.28, 2).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(Color("3c4a3c"), 0.05).push(Vector3(g * 0.88, 2.70, 1.46)).sph(Vector3(0.46, 0.30, 0.14), 12, 7).pop()
		k.paint(Color("9df06a"), 0.3, 1.3).push(Vector3(g * 0.88, 2.68, 1.55)).sph(Vector3(0.17, 0.17, 0.08), 9, 6).pop()
		k.paint(STONE.darkened(0.04), 0.05).push(Vector3(g * 1.92, 2.2, 0.1)).rbox(Vector3(0.42, 1.7, 0.95), 0.16, 1).pop()
	k.paint(Color("4b5646"), 0.05).tube([Vector3(-0.95, 1.20, 1.44), Vector3(-0.5, 0.98, 1.52), Vector3(0, 0.90, 1.54), Vector3(0.5, 0.98, 1.52), Vector3(0.95, 1.20, 1.44)], 0.11, 6)
	F._crown(k, [[Vector3(0, 4.25, -0.2), 1.35], [Vector3(1.2, 4.05, -0.4), 0.95], [Vector3(-1.2, 4.1, -0.3), 1.0]], 90, 0.6, G0, G3, 6, 0.5)
	for i in 8:
		_liana(k, Vector3(-1.7 + i * 0.49, 4.15, 1.15 if i % 3 else 1.35), 0.9 + 1.2 * absf(sin(i * 1.7)) * (0.5 if i in [2, 3, 4, 5] else 1.3), i)
	for i in 7:
		W.leaf(k, Vector3(-1.9 + i * 0.65, 0.05, 1.5), 0.6 + i * 0.35, 1.3, 0.22, 0.8, 0.5, G1, G3, 6, 0.45)
	return k


static func _edge() -> MeshKit:                    ## Saum am Weg, 2 breit entlang x, wächst nach -z weg
	var k := MeshKit.new()
	for i in 7:
		var x := -0.9 + i * 0.30
		W.leaf(k, Vector3(x, 0.0, -0.18 - 0.10 * (i % 2)), -PI * 0.5 + (i - 3) * 0.55 + (PI if i % 3 == 0 else 0.0), 0.62, 0.13, 0.42 + 0.12 * (i % 3), 0.32, G1, G3 if i % 2 else G4, 4, 0.40 if i % 2 else 0.0)
	return k


static func _karst(kind: int) -> MeshKit:          ## Felsnadeln wie in einer Urwaldbucht, oben und auf Absätzen bewachsen
	var k := MeshKit.new()
	for e: Array in [[[0.0, 0.0, 8.0, 46.0], [9.5, 3.0, 5.5, 29.0], [-8.0, -3.0, 6.0, 34.0]], [[0.0, 0.0, 10.0, 36.0], [-11.0, 4.0, 5.0, 24.0]]][kind]:
		var r: float = e[2]
		var h: float = e[3]
		var s: float = e[0] + kind * 7.0
		k.push(Vector3(e[0], -3, e[1]))
		W.sheet(k, 18, 14, func(u: float, w: float) -> Vector3:
			var a := u * TAU
			var y := h * (1.0 - w)
			var q := r * (0.72 + 0.30 * sin(w * 9.0 + s) * 0.35 + 0.42 * W.ns(cos(a) * 1.6 + s, sin(a) * 1.6 + w * 3.0)) * pow(minf(1.0, w * 5.0 + 0.02), 0.5) * lerpf(0.86, 1.12, w)
			return Vector3(cos(a) * q, y, sin(a) * q),
			func(u: float, w: float, _p: Vector3, n: Vector3) -> Color:
				var rock := Color("a7a890").lerp(Color("6f7a6c"), W.ns(u * 14.0, w * 5.0 + s))
				var g := clampf(smoothstep(0.10, 0.45, n.y) + smoothstep(0.52, 0.72, W.ns(u * 9.0 + s, w * 7.0)) * 0.9 + smoothstep(0.14, 0.03, w), 0.0, 1.0)
				return rock.lerp(G1.lerp(G3, clampf(1.0 - w, 0.0, 1.0) * 0.6), g))
		F._crown(k, [[Vector3(0, h - 0.5, 0), r * 0.62], [Vector3(r * 0.45, h - 2.5, 0), r * 0.42], [Vector3(-r * 0.4, h - 2.0, r * 0.3), r * 0.45]], 60, 2.6, G0, G3, 6, 0.55)
		for i in 7:
			var a := i * 2.4 + s
			var y := h * (0.25 + 0.09 * i)
			F._crown(k, [[Vector3(cos(a) * r * 0.86, y, sin(a) * r * 0.86), r * 0.26]], 9, 2.2, G0, G3, 5, 0.6)
		k.pop()
	return k


static func _far() -> MeshKit:                     ## Blätterdach in der Ferne: Hügel aus Baumkronen
	var k := MeshKit.new()
	W.hill(k, Vector2(44, 34), 16, 40, func(x: float, z: float) -> float:
		var q := Vector2(x / 44.0, z / 34.0).length()
		var bump := absf(sin(x * 0.42 + sin(z * 0.3) * 1.2)) * absf(cos(z * 0.45 + sin(x * 0.23)))
		return 21.0 * maxf(0.0, 1.0 - q * q) * (0.75 + 0.5 * W.ns(x * 0.06, z * 0.06)) + bump * 3.2 * smoothstep(1.05, 0.8, q) - 3.0,
		func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color:
			var bump := absf(sin(p.x * 0.42 + sin(p.z * 0.3) * 1.2)) * absf(cos(p.z * 0.45 + sin(p.x * 0.23)))
			return G0.lerp(G2, clampf(bump * 1.25 + n.y * 0.25, 0.0, 1.0)).lerp(G3, bump * bump * 0.75))
	for i in 9:                                    # einzelne Riesen ragen heraus
		var a := i * 2.4
		var p := Vector3(cos(a) * (8.0 + 2.6 * i), 0, sin(a) * (6.0 + 2.0 * i))
		var y := 21.0 * (1.0 - Vector2(p.x / 44.0, p.z / 34.0).length_squared()) + 5.0
		k.paint(BARK2, 0.05).tube([Vector3(p.x, y - 9.0, p.z), Vector3(p.x, y, p.z)], 0.45, 5, false)
		F._crown(k, [[Vector3(p.x, y + 0.6, p.z), 3.6], [Vector3(p.x + 2.4, y, p.z + 0.8), 2.4]], 16, 2.4, G0, G3, 5, 0.5)
	return k


## Felswand hinter dem Park mit Tempel und Platz für drei Wasserfälle (die laufen als eigenes Modell)
const FALLS := [[-17.0, 7.0, 25.0], [3.5, 5.0, 30.0], [19.0, 4.0, 22.0]]      ## x, Breite, Oberkante


static func rim(x: float) -> float:
	return 25.0 + 4.5 * sin(x * 0.11 + 0.6) + 2.0 * sin(x * 0.31) - absf(x) * 0.10


static func face(x: float) -> float:               ## wie weit die Wand vorsteht
	return 3.2 * sin(x * 0.17 + 1.0) + 1.5 * sin(x * 0.43)


static func _cliff() -> MeshKit:
	var k := MeshKit.new()
	W.sheet(k, 76, 20, func(u: float, w: float) -> Vector3:
		var x := lerpf(-46.0, 46.0, u)
		var y := rim(x) * (1.0 - w) - 2.0 * w
		var step := 1.8 * absf(sin(w * 8.0 + x * 0.12))
		var notch := 0.0
		for e: Array in FALLS:
			notch += 2.4 * smoothstep(float(e[1]) * 0.62, float(e[1]) * 0.40, absf(x - float(e[0])))
		return Vector3(x, y, face(x) + w * 7.0 + step + 2.6 * W.fbm(x * 0.22, y * 0.20) - notch - 14.0 * pow(absf(u * 2.0 - 1.0), 4.0)),
		func(_u: float, w: float, p: Vector3, n: Vector3) -> Color:
			var rock := Color("8d8a72").lerp(Color("5f6a5c"), W.fbm(p.x * 0.35, p.y * 0.8))
			return rock.lerp(G1.lerp(G3, 0.4 * (1.0 - w)), clampf(smoothstep(0.12, 0.50, n.y) + smoothstep(0.50, 0.68, W.ns(p.x * 0.35 + 4.0, p.y * 0.28)) * 0.85, 0.0, 1.0)))
	W.sheet(k, 46, 6, func(u: float, w: float) -> Vector3:       # Hochfläche dahinter
		var x := lerpf(-46.0, 46.0, u)
		return Vector3(x, rim(x) - w * w * 14.0 + 1.5 * sin(x * 0.4 + w * 6.0) * w, face(x) + 2.6 * W.fbm(x * 0.22, rim(x) * 0.20) - w * 24.0 - 14.0 * pow(absf(u * 2.0 - 1.0), 4.0)),
		func(u: float, w: float, _p: Vector3, _n: Vector3) -> Color: return G1.lerp(G3, 0.5 * W.ns(u * 20.0, w * 6.0)), true)
	for i in 26:                                   # Bäume an der Kante und auf Absätzen
		var x := -43.0 + i * 3.45
		var skip := false
		for e: Array in FALLS:
			skip = skip or absf(x - float(e[0])) < float(e[1]) * 0.55 + 0.8
		if skip:
			continue
		var r := 2.4 + 1.0 * absf(sin(i * 1.7))
		F._crown(k, [[Vector3(x, rim(x) + r * 0.5, face(x) - 1.2 - 12.0 * pow(absf(x / 46.0), 4.0)), r], [Vector3(x + 1.6, rim(x) + r * 0.2, face(x) + 0.4 - 12.0 * pow(absf(x / 46.0), 4.0)), r * 0.7]], 26, 1.8, G0, G3 if i % 2 else G2, 5, 0.75)
		if i % 2 == 0:
			_liana(k, Vector3(x, rim(x) - 0.3, face(x) + 3.4 - 14.0 * pow(absf(x / 46.0), 4.0)), 9.0 + 4.0 * absf(sin(i * 1.3)), i)
	k.push(Vector3(-4.5, rim(-4.5) - 1.5, -9.0))       # Stufentempel oben
	for i in 6:
		var f := 1.0 - i * 0.145
		k.paint(STONE.lightened(0.14).lerp(MOSS, 0.12 + 0.14 * (i % 2)), 0.05).push(Vector3(0, 1.2 + i * 2.3, 0)).rbox(Vector3(15.0 * f, 2.4, 13.0 * f), 0.2, 1).pop()
	k.paint(STONE.lightened(0.22), 0.05).push(Vector3(0, 7.0, 6.1), Vector3(-52, 0, 0)).rbox(Vector3(3.0, 0.6, 18.0), 0.1, 1).pop()
	k.paint(STONE.lightened(0.2), 0.05).push(Vector3(0, 15.6, 0)).rbox(Vector3(4.4, 3.6, 3.8), 0.18, 1).pop()
	k.paint(Color("2f3b30"), 0.05).push(Vector3(0, 15.3, 1.9)).rbox(Vector3(1.4, 2.4, 0.2), 0.1, 1).pop()
	k.paint(Color("ffcf4a"), 0.8, 0.8).push(Vector3(0, 18.4, 0)).ball(1.25, 14).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(Color("ff9a3a"), 0.4, 2.0).push(Vector3(g * 2.6, 14.4, 2.2)).lathe([Vector2(0.35, 0), Vector2(0.28, 0.5), Vector2(0, 1.3)], 7).pop()
	k.pop()
	for i in 13:                                   # Felsbrocken und Gischtbecken am Fuß
		W.rockball(k, Vector3(-40.0 + i * 6.6, -0.5, 11.5 + 2.5 * sin(i * 2.1) - 13.0 * pow(absf((-40.0 + i * 6.6) / 46.0), 4.0)), Vector3(3.0, 2.2, 2.4) * (0.7 + 0.5 * absf(sin(i * 1.9))), Color("7d8272"), i, 9, G2)
	return k


static func _fall() -> MeshKit:
	var k := MeshKit.new()
	for e: Array in FALLS:
		W.sheet(k, 6, 16, func(u: float, w: float) -> Vector3:
			var x: float = float(e[0]) + (u - 0.5) * float(e[1]) * (1.0 + 0.18 * w)
			var y := lerpf(rim(float(e[0])) + 0.25, -0.6, w)
			return Vector3(x, y, face(float(e[0])) + 1.8 + w * 6.9 + 1.6 * sin(minf(w * 9.0, PI * 0.5)) + 0.4 * sin(u * PI)),
			func(_u: float, _w: float, _p: Vector3, _n: Vector3) -> Color: return Color.WHITE, false, true)
	return k


static func _lily() -> MeshKit:                    ## Riesenseerosen
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 1.5], [2.4, 0.9, 1.05], [-1.3, 2.1, 1.15], [1.2, -2.2, 0.9]]:
		k.paint(G2.lerp(G3, 0.3), 0.3).push(Vector3(e[0], 0, e[1])).lathe([Vector2(0, 0.05), Vector2(float(e[2]) * 0.93, 0.05), Vector2(e[2], 0.20), Vector2(float(e[2]) * 1.02, 0.0)], 16).pop()
	for j in 2:
		for i in 9:
			W.leaf(k, Vector3(0.3, 0.08, 0.2), TAU * i / 9.0 + j * 0.3, 0.62 - j * 0.16, 0.14, 0.34 + j * 0.25, 0.0, Color("ff86b8"), Color("ffe3ef"), 3, 0.0, 0.5)
	k.paint(Color("ffd23e"), 0.3).push(Vector3(0.3, 0.2, 0.2)).ball(0.13, 8).pop()
	return k


static func _parrot() -> MeshKit:                  ## fliegt nach +z, Flügel schlagen im Shader (|x| ab 0.15)
	var k := MeshKit.new()
	k.paint(Color("f0392e"), 0.3).push(Vector3(0, 0, 0), Vector3(8, 0, 0)).sph(Vector3(0.17, 0.17, 0.42), 11, 8).pop()
	k.push(Vector3(0, 0.10, 0.44)).ball(0.17, 10).pop()
	k.paint(Color("fff6e0"), 0.3)
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.12, 0.12, 0.51)).sph(Vector3(0.06, 0.08, 0.07), 7, 5).pop()
	k.paint(Color("2c2430"), 0.5).push(Vector3(0, 0.06, 0.63), Vector3(120, 0, 0)).lathe([Vector2(0.09, 0), Vector2(0, 0.20)], 7).pop()
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.17, 0.14, 0.52)).ball(0.028, 5).pop()
	k.paint(Color("2f6be8"), 0.3).tube([Vector3(0, 0, -0.32), Vector3(0, -0.03, -0.75), Vector3(0, -0.02, -1.15)], [0.11, 0.075, 0.015], 6)
	for g: float in [-1.0, 1.0]:
		for j in 4:
			W.leaf(k, Vector3(g * 0.10, 0.06, 0.22 - j * 0.14), (0.0 if g > 0.0 else PI) - g * -0.18 * (j - 1), 1.05 - 0.13 * j, 0.15, 0.05, 0.0, [Color("f0392e"), Color("ffc93a"), Color("2fb35a"), Color("2f6be8")][j], [Color("ff6a3a"), Color("ffe27a"), Color("2f8fe8"), Color("2342b8")][j], 3, 0.0, 0.1)
	return k


static func _butterfly() -> MeshKit:
	var k := MeshKit.new()
	k.paint(Color("2c2430"), 0.2).push(Vector3.ZERO, Vector3(90, 0, 0)).sph(Vector3(0.03, 0.20, 0.03), 6, 5).pop()
	for g: float in [-1.0, 1.0]:
		W.leaf(k, Vector3(0, 0, 0.05), (0.0 if g > 0.0 else PI) - g * -0.55, 0.42, 0.15, 0.0, 0.0, Color("fff3c0"), Color("ffffff"), 3, 0.0, 0.0)
		W.leaf(k, Vector3(0, 0, -0.04), (0.0 if g > 0.0 else PI) + g * -0.55, 0.32, 0.13, 0.0, 0.0, Color("ffffff"), Color("fff3c0"), 3, 0.0, 0.0)
	return k
