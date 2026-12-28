class_name ModelsWildDeep
extends RefCounted
## Tiefsee: Korallengärten, Tangwald, Röhrenschwämme, Riffwände, Seeberge, Rauchschlote, versunkenes Schiff und Stadt.

const W := preload("res://scripts/gfx/models_wild.gd")
const F := preload("res://scripts/gfx/models_film.gd")
const D := preload("res://scripts/gfx/dress_deep.gd")
const M := preload("res://scripts/gfx/models.gd")
const K0 := Color("1c5a5a")
const K1 := Color("3a8a66")
const K2 := Color("b4c26a")
const ROCK := Color("6f76b4")
const ROCK2 := Color("a49cdc")
const REEF := [Color("ff5a6e"), Color("ffb02e"), Color("ff6ac0"), Color("9a6bff"), Color("2fd0c0"), Color("ff8a4a"), Color("ffe25a")]


static func add(o: Dictionary) -> void:
	var was := MeshKit.recolor
	MeshKit.recolor = false
	for i in 2:
		o["wild_deep_kelp%d" % i] = _kelp(i)
	o["wild_deep_kelplow"] = _kelplow()
	for i in 3:
		o["wild_deep_garden%d" % i] = _garden(i)
	o["wild_deep_fan"] = _fan()
	o["wild_deep_brain"] = _brain()
	o["wild_deep_tubes"] = _tubes()
	o["wild_deep_anemone"] = _anemone()
	o["wild_deep_table"] = _table()
	o["wild_deep_edge"] = _edge()
	o["wild_deep_clam"] = _clam()
	o["wild_deep_vent"] = _vent()
	o["wild_deep_arch"] = _arch()
	o["wild_deep_ship"] = _ship()
	o["wild_deep_statue"] = _statue()
	for i in 2:
		o["wild_deep_reef%d" % i] = _reef(i)
	o["wild_deep_mount"] = _mount()
	o["wild_deep_cliff"] = _cliff()
	MeshKit.recolor = was


static func branch(k: MeshKit, p: Vector3, d: Vector3, l: float, r: float, c: Color, deep_: int, seed_: float) -> void:      ## Hirschhornkoralle
	var e := p + d * l
	k.paint(c.lightened(0.16 * (3 - deep_)), 0.15).tube([p, p.lerp(e, 0.5) + Vector3(sin(seed_) * 0.06, 0, cos(seed_) * 0.06) * l, e], [r, r * 0.85, r * 0.72], 5, false)
	if deep_ == 0:
		k.paint(c.lerp(Color.WHITE, 0.6), 0.2).push(e).ball(r * 0.80, 5).pop()
		return
	for i in 2 + int(seed_ * 3.0) % 2:
		var a := seed_ * 5.0 + i * 2.3
		branch(k, e, (d + Vector3(cos(a), 0.25, sin(a)) * 0.75).normalized(), l * 0.72, r * 0.72, c, deep_ - 1, seed_ + i * 1.37 + 0.5)


static func _kelp(kind: int) -> MeshKit:           ## Riesentang, 15 bis 20 hoch
	var k := MeshKit.new()
	for s in 4:
		var h := [19.0, 14.0][kind] * (1.0 - 0.13 * s) as float
		var a0 := s * 1.6 + kind
		var p0 := Vector3(cos(a0) * 0.5, -0.2, sin(a0) * 0.5) * float(mini(s, 1))
		var pts := []
		for i in 9:
			var t := i / 8.0
			pts.push_back(p0 + Vector3(sin(t * 5.0 + s * 1.7) * 0.9 * t, h * t, cos(t * 4.0 + s * 2.1) * 0.9 * t))
		k.paint(K1.darkened(0.12), 0.2).tube(pts, [0.17, 0.15, 0.14, 0.13, 0.12, 0.10, 0.09, 0.07, 0.03], 5, false)
		for i in 24:
			var t := 0.06 + 0.93 * i / 24.0
			var j := mini(int(t * 8.0), 7)
			var c: Vector3 = (pts[j] as Vector3).lerp(pts[j + 1], t * 8.0 - j)
			W.leaf(k, c, i * 2.4 + s, 2.3 - 0.9 * t, 0.30, 1.35, 0.25, K0.lerp(K1, t), K1.lerp(K2, 0.3 + 0.6 * t), 4, 0.0, 0.2)
			if i % 3 == 0:
				k.paint(K2, 0.6).push(c + Vector3(cos(i * 2.4 + s) * 0.16, 0.05, sin(i * 2.4 + s) * 0.16)).ball(0.12, 6).pop()
	return k


static func _kelplow() -> MeshKit:
	var k := MeshKit.new()
	for i in 9:
		var a := i * 2.4
		var p := Vector3(cos(a), 0, sin(a)) * 0.15 * sqrt(i)
		var h := 2.7 - 0.16 * i
		var first := k.v.size()
		for j in 6:
			var t := j / 5.0
			var c := p + Vector3(sin(t * 4.0 + i) * 0.22 * t, h * t, cos(t * 3.4 + i) * 0.22 * t)
			var s := Vector3(cos(a + 1.5 + t), 0, sin(a + 1.5 + t)) * 0.10 * pow(sin(clampf(t * 0.92 + 0.08, 0.0, 1.0) * PI), 0.6)
			for g: float in [-1.0, 1.0]:
				k.paint(K0.lerp(K1, t).lerp(K2, t * t * 0.7), 0.25)
				k._vert(c + s * g, (Vector3(cos(a), 0.5, sin(a))).normalized())
		k._grid(first, 2, 6)
	return k


static func _garden(kind: int) -> MeshKit:         ## Korallengarten auf einem Stein, je Art andere Farben
	var k := MeshKit.new()
	W.rockball(k, Vector3(0, 0.10, 0), Vector3(1.25, 0.45, 1.05), ROCK, kind * 3.0, 9, ROCK2)
	for i in 4:
		var a := i * 1.75 + kind
		branch(k, Vector3(cos(a) * 0.55, 0.30, sin(a) * 0.50), Vector3(cos(a) * 0.25, 1, sin(a) * 0.25).normalized(), 0.42 + 0.10 * (i % 2), 0.095, REEF[(kind * 2 + i) % 7], 2, i * 0.83 + kind)
	for i in 5:
		var a := i * 2.4 + kind * 2.0
		k.paint(REEF[(kind + i * 2 + 3) % 7], 0.25).push(Vector3(cos(a) * 1.0, 0.28, sin(a) * 0.85)).sph(Vector3(0.26, 0.20, 0.26), 9, 6).pop()
	return k


static func _fan() -> MeshKit:                     ## Fächerkoralle
	var k := MeshKit.new()
	var c := REEF[2] as Color
	for q in 2:
		k.push(Vector3(q * 0.7 - 0.2, 0, q * 0.5), Vector3(0, q * 55 - 20, 0), Vector3.ONE * (1.0 - 0.32 * q))
		c = REEF[[2, 3][q]]
		k.paint(c.darkened(0.10), 0.2).rod(Vector3.ZERO, Vector3(0, 0.5, 0), 0.09, 6)
		for i in 11:
			var a := lerpf(-1.15, 1.15, i / 10.0)
			var l := 1.65 * (1.0 - 0.18 * absf(a))
			k.paint(c, 0.2).tube([Vector3(0, 0.4, 0), Vector3(sin(a) * l * 0.5, 0.4 + cos(a) * l * 0.5, 0.05 * sin(i * 2.0)), Vector3(sin(a) * l, 0.4 + cos(a) * l, 0.10 * sin(i * 2.0))], [0.055, 0.045, 0.025], 5)
		for r: float in [0.55, 0.9, 1.25, 1.52]:
			var arc := []
			for i in 13:
				var a := lerpf(-1.15, 1.15, i / 12.0)
				arc.push_back(Vector3(sin(a) * r * (1.0 - 0.12 * absf(a)), 0.4 + cos(a) * r * (1.0 - 0.12 * absf(a)), 0.03 * sin(i * 1.7)))
			k.paint(c.lightened(0.18), 0.2).tube(arc, 0.028, 4, false)
		k.pop()
	return k


static func _brain() -> MeshKit:                   ## Hirnkorallen
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 0.85, 4], [1.05, 0.45, 0.50, 6], [-0.70, 0.75, 0.42, 1]]:
		var r: float = e[2]
		var c: Color = REEF[e[3]]
		k.push(Vector3(e[0], 0, e[1]))
		W.hill(k, Vector2(r, r), 8, 22, func(x: float, z: float) -> float:
			var q := (x * x + z * z) / (r * r)
			return r * 0.85 * sqrt(maxf(0.0, 1.0 - q)) + 0.045 * r * sin(x * 13.0 / r + 2.0 * sin(z * 5.0 / r)) - 0.02,
			func(_u: float, _w: float, p: Vector3, _n: Vector3) -> Color: return c.darkened(0.28).lerp(c.lightened(0.18), 0.5 + 0.5 * sin(p.x * 13.0 / r + 2.0 * sin(p.z * 5.0 / r))), 0.2)
		k.pop()
	return k


static func _tubes() -> MeshKit:                   ## Röhrenschwämme
	var k := MeshKit.new()
	for i in 8:
		var a := i * 2.4
		var t := i / 8.0
		var h := 1.9 * (1.0 - 0.55 * t)
		var c: Color = [REEF[3], REEF[2], REEF[1]][i % 3]
		k.push(Vector3(cos(a), 0, sin(a)) * 0.55 * sqrt(t), Vector3(sin(a) * 20.0 * t, 0, -cos(a) * 20.0 * t))
		k.paint(c, 0.15).lathe([Vector2(0.17, -0.1), Vector2(0.20, h * 0.5), Vector2(0.26, h), Vector2(0.20, h + 0.03)], 11)
		k.paint(c.darkened(0.45), 0.1).push(Vector3(0, h - 0.12, 0)).cyl(0.22, 0.03, 0.005, 11).pop()
		k.pop()
	return k


static func _anemone() -> MeshKit:                 ## große Anemone mit Clownfisch
	var k := MeshKit.new()
	k.paint(REEF[3].darkened(0.1), 0.15).lathe([Vector2(0.55, 0), Vector2(0.42, 0.28), Vector2(0.50, 0.42), Vector2(0, 0.46)], 15)
	for i in 26:
		var a := i * 2.39996
		var r := 0.47 * sqrt((i + 0.5) / 26.0)
		var d := Vector3(cos(a), 0, sin(a))
		var l := 0.55 + 0.18 * absf(sin(i * 1.7))
		k.paint(Color("ff9ad0").lerp(Color("ffd3ee"), 0.5 * (i % 2)), 0.25).tube([d * r + Vector3(0, 0.40, 0), d * (r + 0.20) + Vector3(0, 0.40 + l * 0.6, 0), d * (r + 0.42 * r * 2.2 + 0.12) + Vector3(0, 0.40 + l, 0)], [0.065, 0.055, 0.045], 4, false)
		k.paint(Color("fff0a0"), 0.4, 0.4).push(d * (r + 0.42 * r * 2.2 + 0.12) + Vector3(0, 0.40 + l, 0)).ball(0.055, 5).pop()
	k.push(Vector3(0.25, 1.15, 0.35), Vector3(0, 40, 0), Vector3.ONE * 0.62)
	ModelsDeep.fish(k, Color("ff7a2e"), Color.WHITE, 0)
	k.pop()
	return k


static func _table() -> MeshKit:                   ## Tischkorallen in Etagen
	var k := MeshKit.new()
	for e: Array in [[0.0, 1.35, 1.35, 5], [0.75, 0.80, 0.95, 4], [-0.65, 0.62, 0.80, 2]]:
		var c: Color = REEF[e[3]]
		k.paint(c.darkened(0.25), 0.1).tube([Vector3(float(e[0]) * 0.35, -0.1, 0), Vector3(float(e[0]) * 0.7, float(e[1]) * 0.6, 0.1 * float(e[0])), Vector3(e[0], e[1], 0.25 * float(e[0]))], [0.17, 0.12, 0.20], 7, false)
		k.paint(c, 0.15).push(Vector3(e[0], e[1], 0.25 * float(e[0])), Vector3(6, float(e[0]) * 60, -5)).lathe([Vector2(0.10, -0.12), Vector2(float(e[2]) * 0.85, 0.0), Vector2(e[2], 0.09), Vector2(float(e[2]) * 0.9, 0.12), Vector2(0, 0.05)], 17).pop()
		for i in 15:
			var a := i * 2.4
			var r := float(e[2]) * 0.86 * sqrt((i + 0.5) / 15.0)
			k.paint(c.lightened(0.28), 0.2).push(Vector3(float(e[0]) + cos(a) * r, float(e[1]) + 0.10, 0.25 * float(e[0]) + sin(a) * r)).sph(Vector3(0.07, 0.12, 0.07), 5, 4).pop()
	return k


static func _edge() -> MeshKit:                    ## Riffsaum am Weg
	var k := MeshKit.new()
	for i in 5:
		var x := -0.85 + i * 0.42
		match i % 3:
			0: branch(k, Vector3(x, 0, -0.28), Vector3(0.1 * sin(i), 1, -0.15).normalized(), 0.20, 0.055, REEF[(i + 1) % 7], 1, i * 0.9)
			1: k.paint(REEF[(i * 2) % 7], 0.2).push(Vector3(x, 0.02, -0.30)).sph(Vector3(0.20, 0.17, 0.20), 8, 6).pop()
			_: W.rockball(k, Vector3(x, 0.05, -0.32), Vector3(0.23, 0.16, 0.20), ROCK, i, 7, ROCK2)
	return k


static func _clam() -> MeshKit:                    ## Riesenmuschel mit Perle, 3 breit
	var k := MeshKit.new()
	k.push(Vector3(0, 0.35, -0.5), Vector3(82, 0, 0), Vector3.ONE * 1.6)
	D.shell(k, Vector3.ZERO, 1.0, Color("b79bff"), Vector3.ZERO, 0.36, D.PEARL, 9)
	k.pop()
	k.push(Vector3(0, 0.40, -0.6), Vector3(22, 0, 0), Vector3.ONE * 1.6)
	D.shell(k, Vector3.ZERO, 1.0, Color("b79bff"), Vector3.ZERO, -0.36, D.PEARL, 9, true)
	k.pop()
	k.paint(Color("ff9ad0"), 0.3).push(Vector3(0, 0.30, 0.25)).sph(Vector3(0.95, 0.20, 0.70), 16, 7).pop()
	D.pearl(k, Vector3(0, 0.74, 0.25), 0.42, D.PEARL, 0.8)
	return k


static func _vent() -> MeshKit:                    ## Rauchschlote, unten glüht es
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 1.0], [1.5, 0.7, 0.66], [-1.2, 0.9, 0.52]]:
		var s: float = e[2]
		k.push(Vector3(e[0], -0.1, e[1]), Vector3.ZERO, Vector3.ONE * s)
		var first := k.v.size()
		k.paint(ROCK.darkened(0.15), 0.05).lathe([Vector2(1.5, 0), Vector2(1.0, 0.9), Vector2(0.75, 2.2), Vector2(0.62, 3.6), Vector2(0.52, 4.6), Vector2(0.34, 4.6), Vector2(0.30, 4.2)], 11)
		for i in range(first, k.v.size()):
			k.v[i] += k.n[i] * 0.20 * s * (W.ns(k.v[i].x * 2.0, k.v[i].y * 1.6) - 0.5)
			k.c[i] = ROCK.darkened(0.25).lerp(Color("ff8a3a"), 0.55 * smoothstep(3.4 * s, 4.6 * s, k.v[i].y))
		k.paint(Color("ffb03a"), 0.3, 2.0).push(Vector3(0, 4.35, 0)).cyl(0.36, 0.06, 0.01, 10).pop()
		for i in 7:
			k.paint(Color("ff5a3a"), 0.2, 0.5).push(Vector3(cos(i * 0.9) * 1.25, 0.35, sin(i * 0.9) * 1.25)).tube([Vector3.ZERO, Vector3(0.05, 0.6, 0), Vector3(0.12, 0.95, 0)], [0.07, 0.06, 0.05], 5).pop()
		k.pop()
	return k


static func _arch() -> MeshKit:                    ## Riffbogen voller Korallen, 9 hoch
	var k := MeshKit.new()
	var pts := []
	var rad := []
	for i in 17:
		var t := PI * i / 16.0
		pts.push_back(Vector3(-cos(t) * 5.4, sin(t) * 7.6 - 0.8, 0.6 * sin(t * 2.0)))
		rad.push_back(1.75 - 0.75 * sin(t) + 0.25 * sin(i * 2.1))
	k.paint(ROCK, 0.05).tube(pts, rad, 11, false)
	for i in 30:
		var j := 1 + (i * 5) % 15
		var a := i * 2.4
		var n := Vector3(cos(a) * 0.5, 0.75 + 0.4 * absf(sin(a)), sin(a)).normalized()
		var p: Vector3 = (pts[j] as Vector3) + n * float(rad[j]) * 0.88
		if i % 3 == 0:
			branch(k, p, n, 1.25, 0.27, REEF[i % 7], 1, i * 0.7)
		elif i % 3 == 1:
			k.paint(REEF[(i + 2) % 7], 0.2).push(p).sph(Vector3(1.0, 0.8, 1.0), 9, 6).pop()
		else:
			for q in 5:
				W.leaf(k, p, q * 1.26 + i, 1.6, 0.26, 1.8, 0.2, K0, K2, 3)
	return k


static func _ship() -> MeshKit:                    ## altes Schiffswrack auf der Seite, 14 lang
	var k := MeshKit.new()
	var wood := Color("6b5a5e")
	k.push(Vector3(0, 1.3, 0), Vector3(0, 0, 21))
	for g: float in [-1.0, 1.0]:                       # Spanten und Planken
		for q in 6:
			var pts := []
			for i in 13:
				var t := i / 12.0
				var z := lerpf(-7.0, 7.4, t)
				var w := 2.5 * pow(sin(clampf(t * 0.93 + 0.06, 0.0, 1.0) * PI), 0.55)
				var y := -1.4 + q * 0.78 + 1.5 * pow(absf(t - 0.45) * 1.8, 2.4)
				pts.push_back(Vector3(g * w * (0.42 + 0.58 * sin(minf(1.0, (q + 1) / 5.0) * PI * 0.5)), y, z))
			var from := [0, 0, 3, 0, 0, 2][q] as int if g > 0.0 else 0
			k.paint(wood.lerp(K1, 0.10 * (q % 3)).darkened(0.05 * (q % 2)), 0.05).tube(pts.slice(from), 0.42, 5)
	for i in 6:
		k.paint(wood.darkened(0.2), 0.05).push(Vector3(0, 1.35, -5.0 + i * 1.9)).rbox(Vector3(4.4, 0.22, 0.5), 0.05, 1).pop()
	k.paint(wood.lightened(0.05), 0.05).tube([Vector3(0, 0, 1.0), Vector3(0.1, 5.0, 1.1), Vector3(0.0, 8.4, 1.3)], [0.30, 0.24, 0.14], 7)
	k.tube([Vector3(-2.6, 5.9, 1.1), Vector3(2.6, 6.2, 1.2)], 0.13, 6)
	k.tube([Vector3(0, 0.6, -4.2), Vector3(-0.2, 4.4, -4.5)], [0.26, 0.20], 7)
	W.sheet(k, 8, 6, func(u: float, w: float) -> Vector3: return Vector3(lerpf(-2.3, 2.3, u), 5.9 - w * (3.2 + 0.7 * sin(u * 11.0)), 1.45 + 0.7 * sin(w * 2.6) * sin(u * PI)), func(u: float, w: float, _p: Vector3, _n: Vector3) -> Color: return Color("c9c4b0").lerp(K1, 0.45 * w * absf(sin(u * 8.0))))
	k.pop()
	for i in 11:
		var a := i * 2.4
		if i % 2:
			branch(k, Vector3(cos(a) * 2.6, 0.0, -6.0 + i * 1.2), Vector3(0.1, 1, 0.1).normalized(), 0.6, 0.12, REEF[i % 7], 2, i * 0.6)
		else:
			for q in 5:
				W.leaf(k, Vector3(cos(a) * 2.9, 0, -6.0 + i * 1.2), q * 1.26, 1.2, 0.16, 1.4, 0.2, K0, K2, 4)
	k.push(Vector3(3.4, 0.3, 2.0), Vector3(0, 40, -12))   # Schatzkiste
	k.paint(Color("9a6238"), 0.2).rbox(Vector3(1.6, 1.0, 1.0), 0.1, 1).paint(D.GOLD, 0.8, 0.25).push(Vector3(0, 0.55, 0)).sph(Vector3(0.70, 0.34, 0.42), 12, 6).pop()
	k.pop()
	return k


static func _statue() -> MeshKit:                  ## versunkene Säulen mit Delfinstatue
	var k := MeshKit.new()
	for i in 6:
		var a := TAU * i / 6.0
		var h: float = [6.2, 4.4, 6.2, 2.4, 5.6, 6.2][i]
		k.push(Vector3(cos(a) * 3.9, -0.2, sin(a) * 3.9), Vector3(0, 0, [0, 4, 0, -7, 0, 0][i]))
		k.paint(D.PEARL2.darkened(0.08), 0.12).lathe([Vector2(0.80, 0), Vector2(0.78, 0.3), Vector2(0.52, 0.5), Vector2(0.44, h - 0.4), Vector2(0.70, h), Vector2(0, h)], 13)
		branch(k, Vector3(0, h, 0), Vector3(0.1, 1, 0).normalized(), 0.5, 0.11, REEF[i], 1, i * 0.9)
		k.pop()
	k.paint(D.PEARL2.darkened(0.04), 0.15).push(Vector3(0, 0.5, 0)).cyl(1.4, 1.3, 0.12, 18).pop()
	k.push(Vector3(0, 3.6, 0), Vector3(-48, 20, 0), Vector3.ONE * 2.1)
	ModelsDeep.fish(k, Color("7fd0c8"), D.PEARL, 0)
	k.pop()
	for i in 12:
		k.paint([ROCK, ROCK2][i % 2], 0.1).push(Vector3(cos(i * 2.4) * 2.5, 0.02, sin(i * 2.4) * 2.5), Vector3(0, i * 40, 0)).rbox(Vector3(0.9, 0.12, 0.9), 0.04, 1).pop()
	return k


static func _reef(kind: int) -> MeshKit:           ## Riffwand, 30 bis 40 hoch, über und über bewachsen
	var k := MeshKit.new()
	var h := [38.0, 26.0][kind] as float
	var r := [17.0, 24.0][kind] as float
	var at := func(u: float, w: float) -> Vector3:
		var a := u * TAU
		var y := h * (1.0 - w) * (0.80 + 0.30 * W.ns(cos(a) * 1.4 + kind * 3.0, sin(a) * 1.4))
		var q := r * pow(minf(1.0, w * 3.4 + 0.02), 0.45) * (0.70 + 0.55 * W.fbm(cos(a) * 2.2 + kind * 7.0, sin(a) * 2.2 + w * 2.4)) * lerpf(0.80, 1.15, w) * (1.0 + 0.07 * sin(w * 24.0))
		return Vector3(cos(a) * q, y - 3.0, sin(a) * q)
	W.sheet(k, 40, 18, at, func(u: float, w: float, p: Vector3, n: Vector3) -> Color:
		var c := Color("3a4a8c").lerp(ROCK2, W.fbm(p.x * 0.16, p.y * 0.18))
		var patch := W.ns(u * 26.0 + kind * 9.0, w * 11.0)
		var hue: Color = REEF[int(patch * 6.99)]
		return c.lerp(hue, smoothstep(0.56, 0.66, W.ns(u * 30.0 + 5.0, w * 16.0)) * 0.42).lerp(K1, clampf(n.y - 0.35, 0.0, 0.6)))
	for i in 34:
		var u := fposmod(i * 0.618, 1.0)
		var w := 0.05 + 0.78 * fposmod(i * 0.37, 1.0)
		var p: Vector3 = at.call(u, w)
		var d := Vector3(p.x, 6.0, p.z).normalized()
		if i % 2:
			branch(k, p, (d + Vector3.UP * 0.6).normalized(), 2.3, 0.45, REEF[i % 7], 1, i * 0.7)
		else:
			k.paint(REEF[(i / 2) % 7], 0.15).push(p).sph(Vector3(2.2, 1.6, 2.2) * (0.6 + 0.5 * absf(sin(i * 1.3))), 9, 6).pop()
	return k


static func _mount() -> MeshKit:                   ## Seeberg in der Ferne mit Tangwald
	var k := MeshKit.new()
	W.hill(k, Vector2(48, 40), 14, 40, func(x: float, z: float) -> float:
		var q := Vector2(x / 48.0, z / 40.0).length()
		return 34.0 * pow(maxf(0.0, 1.0 - q), 0.9) * (0.65 + 0.65 * W.fbm(x * 0.05 + 3.0, z * 0.05)) + 3.0 * absf(sin(x * 0.22) * cos(z * 0.2)) * smoothstep(1.0, 0.7, q) - 3.0,
		func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return Color("2c4f8c").lerp(Color("5f86b8"), W.fbm(p.x * 0.12, p.z * 0.12)).lerp(Color("3fa08a"), clampf(n.y * 1.3 - 0.7, 0.0, 0.6)))
	for i in 26:
		var a := i * 2.4
		var r := 6.0 * sqrt(i)
		var x := cos(a) * r
		var z := sin(a) * r * 0.8
		var y := 34.0 * maxf(0.0, 1.0 - Vector2(x / 48.0, z / 40.0).length()) * 0.75
		for q in 4:
			W.leaf(k, Vector3(x, y - 1.5, z), q * 1.57 + i, 1.8, 0.8, 11.0 + 4.0 * sin(i * 1.9), 0.0, K0, K1, 4, 0.0, 0.1)
	return k


static func _cliff() -> MeshKit:                   ## Kulisse hinter dem Park: Riffkante mit Neptuns versunkener Stadt
	var k := MeshKit.new()
	W.sheet(k, 72, 18, func(u: float, w: float) -> Vector3:
		var x := lerpf(-48.0, 48.0, u)
		var y := ((17.0 + 5.0 * W.ns(x * 0.10, 2.0)) * (1.0 - 0.94 * pow(absf(x) / 48.0, 5.0))) * (1.0 - w) - 1.5 * w
		return Vector3(x, y, 3.0 * sin(x * 0.16) + w * 9.0 + 4.5 * W.fbm(x * 0.18, y * 0.22) + 1.4 * absf(sin(w * 9.0 + x * 0.2)) - 15.0 * pow(absf(x) / 48.0, 4.0)),
		func(u: float, w: float, p: Vector3, n: Vector3) -> Color:
			var c := Color("3f4f96").lerp(ROCK2, W.fbm(p.x * 0.3, p.y * 0.4))
			return c.lerp(REEF[int(W.ns(u * 40.0, w * 9.0) * 6.99)], smoothstep(0.55, 0.66, W.ns(u * 46.0 + 7.0, w * 14.0)) * 0.42).lerp(K1, clampf(n.y - 0.4, 0.0, 0.5)))
	W.sheet(k, 36, 4, func(u: float, w: float) -> Vector3:
		var x := lerpf(-48.0, 48.0, u)
		return Vector3(x, (17.0 + 5.0 * W.ns(x * 0.10, 2.0)) * (1.0 - 0.94 * pow(absf(x) / 48.0, 5.0)) - w * w * 16.0, 3.0 * sin(x * 0.16) + 4.5 * W.fbm(x * 0.18, 3.7) - 15.0 * pow(absf(x) / 48.0, 4.0) - w * 26.0),
		func(u: float, w: float, _p: Vector3, _n: Vector3) -> Color: return ROCK.lerp(K1, W.ns(u * 22.0, w * 5.0)), true)
	k.push(Vector3(0, 17.5, -7.0))                       # die Stadt: Kuppeln und Türme mit leuchtenden Fenstern
	for e: Array in [[0.0, 0.0, 3.6, 17.0, 4], [-8.5, 2.0, 2.4, 11.0, 2], [8.5, 2.0, 2.4, 12.0, 3], [-15.0, 4.0, 1.9, 7.0, 1], [15.0, 4.0, 1.9, 7.5, 0], [-4.4, 4.0, 1.5, 8.5, 3], [4.4, 4.0, 1.5, 8.5, 2]]:
		var r: float = e[2]
		var h: float = e[3]
		k.push(Vector3(e[0], -1.0, e[1]))
		k.paint(D.PEARL2.lerp(REEF[e[4]], 0.18), 0.25).lathe([Vector2(r * 1.15, 0), Vector2(r * 0.82, h * 0.35), Vector2(r * 0.78, h * 0.86), Vector2(r * 1.12, h * 0.92), Vector2(r * 1.05, h), Vector2(0, h)], 20)
		k.push(Vector3(0, h, 0), Vector3.ZERO, Vector3.ONE * r)
		D.spire(k, Vector3.ZERO, 1.12, 1.9, REEF[e[4]], D.PEARL, 3.5)
		k.pop()
		for i in 4:
			for q in 3:
				var a := (q - 1) * 0.75
				k.paint(Color("ffe9a0"), 0.3, 1.5).push(Vector3(sin(a) * r * 0.80, h * (0.30 + 0.15 * i), cos(a) * r * 0.80), Vector3(0, rad_to_deg(a), 0)).sph(Vector3(r * 0.12, r * 0.19, 0.10), 8, 6).pop()
		k.pop()
	k.pop()
	for i in 26:
		var x := -45.0 + i * 3.6
		var y := 6.0 + 9.0 * fposmod(i * 0.618, 1.0)
		if absf(x) > 38.0:
			continue
		var p := Vector3(x, y, 3.0 * sin(x * 0.16) + 6.5 - 15.0 * pow(absf(x) / 48.0, 4.0))
		if i % 2:
			branch(k, p, Vector3(0.1 * sin(i), 0.7, 0.6).normalized(), 1.9, 0.42, REEF[i % 7], 1, i * 0.77)
		else:
			k.paint(REEF[(i / 2 + 3) % 7], 0.15).push(p).sph(Vector3(1.7, 1.3, 1.6), 9, 6).pop()
	return k
