class_name ModelsWildCloud
extends RefCounted
## Himmelreich: Wolkentürme, schwebende Inseln mit Wasserfall, Regenbögen, Zuckerwattewald, Riesenlollis, Sternblumen, Himmelsschloss.

const W := preload("res://scripts/gfx/models_wild.gd")
const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const P0 := Color("9aa6ea")          ## Wolke im Schatten
const P1 := Color("e6d9fa")
const P2 := Color("fff9fb")
const GOLD := Color("ffd65a")
const CANDY := [Color("ff8fc0"), Color("8fd0ff"), Color("ffe07a"), Color("b79bff"), Color("8ff0c4"), Color("ffab7a")]
const BOW := [Color("ff6b78"), Color("ffa24f"), Color("ffe05a"), Color("6fdc7c"), Color("5cb8ff"), Color("b184ff")]


static func add(o: Dictionary) -> void:
	var was := MeshKit.recolor
	MeshKit.recolor = false
	for i in 2:
		o["wild_cloud_floss%d" % i] = _floss(i)
	o["wild_cloud_flosslow"] = _flosslow()
	o["wild_cloud_lolly"] = _lolly()
	o["wild_cloud_cane"] = _cane()
	o["wild_cloud_starbloom"] = _starbloom()
	o["wild_cloud_shroom"] = _shroom()
	o["wild_cloud_crystal"] = _crystal()
	o["wild_cloud_moonlamp"] = _moonlamp()
	o["wild_cloud_bell"] = _bell()
	o["wild_cloud_edge"] = _edge()
	for i in 2:
		o["wild_cloud_heap%d" % i] = _heap(i)
	o["wild_cloud_bow"] = _bow(9.0, 0.42)
	o["wild_cloud_arch"] = _bow(15.0, 0.62)
	o["wild_cloud_moon"] = _moon()
	for i in 2:
		o["wild_cloud_tower%d" % i] = _tower(i)
	for i in 2:
		o["wild_cloud_floater%d" % i] = _floater(i)
	o["wild_cloud_cliff"] = _castle()
	o["wild_cloud_fall"] = _fall()
	o["wild_cloud_swan"] = _swan()
	o["wild_cloud_starlet"] = _starlet()
	MeshKit.recolor = was


## Eine Wolke aus Ballen: jeder oben hell, unten im Schatten fliederblau
static func puffs(k: MeshKit, list: Array, y0: float, y1: float, segs := 11, warm := 0.0) -> void:
	for e: Array in list:
		var c: Vector3 = e[0]
		var r: Vector3 = e[1]
		var first := k.v.size()
		var rings := maxi(5, segs * 2 / 3)
		for y in rings + 1:
			var a := PI * y / rings
			for x in segs + 1:
				var b := TAU * x / segs
				var d := Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b))
				var p := c + d * r
				var h := clampf((p.y - y0) / maxf(0.01, y1 - y0), 0.0, 1.0)
				var l := clampf(d.dot(Vector3(-0.45, 0.75, -0.40)) * 0.5 + 0.38 + h * 0.30, 0.0, 1.0)
				k.paint(P0.lerp(P1, smoothstep(0.08, 0.50, l)).lerp(P2, smoothstep(0.48, 0.86, l)).lerp(Color("ffc3d6"), warm * (1.0 - h) * 0.55), 0.03)
				k._vert(p, (d * 0.75 + Vector3.UP * 0.45).normalized())
		k._grid(first, segs + 1, rings + 1)


static func _floss(kind: int) -> MeshKit:          ## Zuckerwattebaum, 7 bis 10 hoch
	var k := MeshKit.new()
	var h := [5.4, 7.6][kind] as float
	for i in 14:                                   # gedrehter Zuckerstangenstamm
		var y := h * i / 14.0
		k.paint(Color("fff6fb") if i % 2 else CANDY[kind * 2], 0.6).push(Vector3(0.18 * sin(y * 0.6), y, 0), Vector3(9, i * 26, 0)).cyl(0.30 - 0.008 * i, h / 14.0 + 0.10, 0.03, 10).pop()
	var c: Color = [Color("ff9ccc"), Color("b7a2ff")][kind]
	var c2: Color = [Color("ffd9ee"), Color("dff0ff")][kind]
	for e: Array in [[0.0, 1.0, 0.0, 1.55], [1.45, 0.35, 0.3, 0.95], [0.75, 0.25, 1.25, 0.90], [-0.55, 0.30, 1.40, 0.95], [-1.45, 0.45, 0.45, 0.92], [-1.10, 0.30, -1.0, 0.98], [0.25, 0.30, -1.45, 0.92], [1.15, 1.45, -0.55, 0.98], [-0.75, 1.75, 0.55, 1.02], [0.35, 2.35, 0.15, 0.95], [-0.2, -0.1, 0.1, 1.0]]:
		var first := k.v.size()
		k.paint(c, 0.05).push(Vector3(e[0], h + float(e[1]), e[2])).ball(e[3], 10).pop()
		for i in range(first, k.v.size()):
			var d := k.n[i]
			k.c[i] = c.darkened(0.14).lerp(c2, clampf(d.y * 0.55 + 0.45 - d.x * 0.12, 0.0, 1.0))
			k.n[i] = (d * 0.8 + Vector3.UP * 0.4).normalized()
	for i in 7:
		var a := i * 2.4
		k.paint(GOLD, 0.7, 0.9).push(Vector3(cos(a) * 1.9, h + 0.7 + 0.9 * sin(i * 1.7), sin(a) * 1.9), Vector3(0, -rad_to_deg(a) + 90, 0)).prism(MeshKit.star(5, 0.26, 0.12), 0.07).pop()
	return k


static func _flosslow() -> MeshKit:                ## runder Zuckerwattebusch
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.55, 0.0, 0.66, 0], [0.62, 0.36, 0.2, 0.44, 1], [-0.56, 0.40, -0.15, 0.48, 3], [0.05, 0.34, 0.6, 0.40, 1]]:
		var first := k.v.size()
		var c: Color = CANDY[e[4]]
		k.paint(c, 0.05).push(Vector3(e[0], e[1], e[2])).ball(e[3], 11).pop()
		for i in range(first, k.v.size()):
			k.c[i] = c.darkened(0.10).lerp(Color.WHITE, clampf(k.n[i].y * 0.45 + 0.30, 0.0, 0.8))
	return k


static func _lolly() -> MeshKit:                   ## Riesenlolli, 5 hoch
	var k := MeshKit.new()
	k.paint(Color("fffaf4"), 0.5).tube([Vector3(0, -0.2, 0), Vector3(0.05, 1.8, 0), Vector3(0, 3.4, 0)], 0.10, 8, false)
	k.push(Vector3(0, 4.3, 0))
	k.paint(CANDY[0], 0.8).push(Vector3.ZERO, Vector3(90, 0, 0)).cyl(1.15, 0.34, 0.12, 28).pop()
	for g: float in [0.0, 0.34]:
		var pts := []
		var rad := []
		for i in 40:
			var t := i / 39.0
			pts.push_back(Vector3(cos(t * 15.0) * (0.06 + t * 0.98), sin(t * 15.0) * (0.06 + t * 0.98), g))
			rad.push_back(0.085)
		k.paint(Color("fffaf4"), 0.8).tube(pts, rad, 5, false)
	k.pop()
	for g: float in [-1.0, 1.0]:                   # Schleife
		k.paint(CANDY[1], 0.4).push(Vector3(g * 0.32, 3.05, 0.1), Vector3(0, 0, g * 20)).sph(Vector3(0.32, 0.19, 0.10), 10, 6).pop()
	k.push(Vector3(0, 3.05, 0.12)).ball(0.12, 8).pop()
	return k


static func _cane() -> MeshKit:                    ## Zuckerstange
	var k := MeshKit.new()
	var pts := []
	for i in 22:
		var t := i / 21.0
		pts.push_back(Vector3(0, t / 0.62 * 2.6, 0) if t < 0.62 else Vector3(0.55 - cos((t - 0.62) / 0.38 * PI) * 0.55, 2.6 + sin((t - 0.62) / 0.38 * PI) * 0.62, 0))
	for i in 21:
		k.paint([Color("fffaf4"), Color("ff6b88")][i % 2], 0.7).tube([pts[i], pts[i + 1]], 0.17, 9, i in [0, 20])
	return k


static func _starbloom() -> MeshKit:               ## Sternblumen, die abends leuchten
	var k := MeshKit.new()
	for i in 6:
		W.leaf(k, Vector3.ZERO, i * 1.05, 0.52, 0.10, 0.30, 0.15, Color("6fd0b0"), Color("c8ffe0"), 3)
	for i in 4:
		var a := i * 1.7
		var h := 0.62 + 0.22 * i
		var p := Vector3(cos(a) * 0.24, h, sin(a) * 0.24)
		k.paint(Color("8fe0bc"), 0.2).tube([Vector3.ZERO, p * Vector3(0.6, 0.6, 0.6), p], 0.022, 4, false)
		k.paint(CANDY[(i + 2) % 6].lightened(0.2), 0.5, 0.8).push(p, Vector3(-55, i * 80, 0)).prism(MeshKit.star(5, 0.27, 0.13), 0.06).pop()
		k.paint(GOLD, 0.5, 1.2).push(p + Vector3(0, 0.04, 0)).ball(0.07, 7).pop()
	return k


static func _shroom() -> MeshKit:                  ## Bonbonpilze
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 1.0, 0], [0.75, 0.3, 0.62, 1], [-0.55, 0.5, 0.5, 2]]:
		var s: float = e[2]
		k.push(Vector3(e[0], 0, e[1]), Vector3.ZERO, Vector3.ONE * s)
		k.paint(Color("fff3e6"), 0.2).lathe([Vector2(0.24, 0), Vector2(0.17, 0.5), Vector2(0.21, 0.95), Vector2(0, 0.95)], 11)
		k.paint(CANDY[e[3]], 0.7).push(Vector3(0, 0.88, 0)).lathe([Vector2(0.10, -0.06), Vector2(0.66, 0.0), Vector2(0.58, 0.26), Vector2(0.30, 0.50), Vector2(0, 0.56)], 18).pop()
		for i in 7:
			var a := i * 2.4
			var r := 0.18 + 0.06 * i
			k.paint(Color.WHITE, 0.5).push(Vector3(cos(a) * r, 1.42 - r * r * 1.05, sin(a) * r)).sph(Vector3(0.09, 0.045, 0.09), 7, 5).pop()
		k.pop()
	return k


static func _crystal() -> MeshKit:                 ## Zuckerkristalle in Regenbogenfarben
	var k := MeshKit.new()
	for i in 7:
		var a := i * 2.4
		var t := i / 7.0
		var h := 1.7 * (1.0 - 0.55 * t)
		k.push(Vector3(cos(a), 0, sin(a)) * 0.42 * sqrt(t) - Vector3(0, 0.05, 0), Vector3(sin(a) * 30.0 * t, i * 50.0, -cos(a) * 30.0 * t))
		k.paint(BOW[i % 6].lightened(0.30), 0.95, 0.30).lathe([Vector2(0.20, 0), Vector2(0.22, h * 0.7), Vector2(0, h)], 6)
		k.pop()
	return k


static func _moonlamp() -> MeshKit:                ## Mondsichel an einer Ranke
	var k := MeshKit.new()
	k.paint(Color("c9b2ff"), 0.4).tube([Vector3(0, 0, 0), Vector3(0.15, 1.6, 0), Vector3(-0.1, 3.0, 0), Vector3(0.45, 3.9, 0), Vector3(1.05, 3.75, 0)], [0.11, 0.08, 0.07, 0.05, 0.03], 7, false)
	k.paint(GOLD, 0.3).rod(Vector3(1.05, 3.75, 0), Vector3(1.05, 3.35, 0), 0.02, 4)
	var poly := PackedVector2Array()
	for i in 13:
		var a := lerpf(-2.2, 2.2, i / 12.0)
		poly.push_back(Vector2(-cos(a), sin(a)) * 0.62)
	for i in 11:
		var a := lerpf(1.75, -1.75, i / 10.0)
		poly.push_back(Vector2(-cos(a) * 0.46 + 0.20, sin(a) * 0.52))
	k.paint(Color("ffeaa0"), 0.4, 1.6).push(Vector3(1.05, 2.75, 0)).prism(poly, 0.18).pop()
	return k


static func _bell() -> MeshKit:                    ## Glockenblumen
	var k := MeshKit.new()
	for s in 3:
		var a := s * 2.1
		var d := Vector3(cos(a), 0, sin(a))
		k.paint(Color("8fe0bc"), 0.2).tube([Vector3.ZERO, d * 0.15 + Vector3(0, 0.9, 0), d * 0.55 + Vector3(0, 1.25, 0), d * 0.85 + Vector3(0, 1.05, 0)], [0.04, 0.03, 0.025, 0.02], 5, false)
		for i in 3:
			var p := d * (0.42 + 0.22 * i) + Vector3(0, 1.10 - 0.05 * i, 0)
			k.paint(CANDY[(s + 3) % 6], 0.4, 0.35).push(p, Vector3(180, 0, 0)).lathe([Vector2(0.03, 0), Vector2(0.11, 0.06), Vector2(0.13, 0.20), Vector2(0.20, 0.29)], 9).pop()
	for i in 5:
		W.leaf(k, Vector3.ZERO, i * 1.26, 0.62, 0.11, 0.42, 0.2, Color("6fd0b0"), Color("c8ffe0"), 3)
	return k


static func _edge() -> MeshKit:                    ## Wolkensaum am Wegrand
	var k := MeshKit.new()
	var l := []
	for i in 6:
		l.push_back([Vector3(-0.92 + i * 0.37, 0.05, -0.36 - 0.12 * (i % 2)), Vector3(0.30, 0.24 + 0.09 * (i % 3), 0.30)])
	puffs(k, l, 0.0, 0.5, 8)
	return k


static func _heap(kind: int) -> MeshKit:           ## große Bauschwolke, 5 bis 8 breit
	var k := MeshKit.new()
	var l := []
	var n := [15, 20][kind] as int
	for i in n:                                    # flache Basis, oben türmen sich immer kleinere Ballen
		var a := i * 2.4 + kind
		var t := float(i) / n
		var r := lerpf(2.5, 0.2, pow(t, 0.8)) * ([1.0, 1.3][kind] as float) * (0.75 + 0.25 * sin(i * 2.3))
		var s := lerpf(1.05, 1.25, sin(t * PI)) * (0.80 + 0.30 * absf(sin(i * 1.9)))
		l.push_back([Vector3(cos(a) * r, 0.35 + t * t * 2.7, sin(a) * r * 0.8), Vector3(s, s * 0.88, s)])
	puffs(k, l, 0.0, 4.0, 9)
	return k


static func _bow(r: float, w: float) -> MeshKit:   ## Regenbogen zum Durchlaufen
	var k := MeshKit.new()
	for i in 6:
		var arc := []
		for j in 29:
			var a := PI * j / 28.0
			arc.push_back(Vector3(-cos(a) * (r - i * w * 1.75), sin(a) * (r - i * w * 1.75) - 0.4, 0))
		k.paint(BOW[i], 0.4, 0.30).tube(arc, w, 7, false)
	for g: float in [-1.0, 1.0]:
		var l := []
		for i in 7:
			var a := i * 2.4
			l.push_back([Vector3(g * (r - w * 4.3) + cos(a) * w * 1.5 * sqrt(i), w * 1.1 + w * 0.8 * absf(sin(i * 1.7)), sin(a) * w * 1.3 * sqrt(i)), Vector3.ONE * w * (3.2 - 0.22 * i)])
		puffs(k, l, 0.0, w * 5.0, 10)
	return k


static func _moon() -> MeshKit:                    ## schlafender Mond, 11 hoch, sitzt auf Wolken
	var k := MeshKit.new()
	k.push(Vector3(0, 6.4, 0), Vector3(0, 0, -16))
	var poly := PackedVector2Array()
	for i in 25:
		var a := lerpf(-2.173, 2.173, i / 24.0)
		poly.push_back(Vector2(-cos(a), sin(a)) * 5.2)
	for i in 21:
		var a := lerpf(1.60, -1.60, i / 20.0)
		poly.push_back(Vector2(-cos(a) * 4.3 + 2.6, sin(a) * 4.3))
	k.paint(Color("ffe690"), 0.3, 0.9).prism(poly, 1.5)
	for g: float in [-1.0, 1.0]:
		k.paint(Color("6a4a7a"), 0.2).tube([Vector3(-3.9, 0.95, g * 0.80), Vector3(-3.45, 0.70, g * 0.82), Vector3(-2.95, 0.95, g * 0.80)], 0.10, 6)
		k.tube([Vector3(-3.3, -0.85, g * 0.80), Vector3(-2.8, -1.2, g * 0.82), Vector3(-2.2, -1.0, g * 0.80)], 0.10, 6)
		k.paint(Color("ffb0a0"), 0.2).push(Vector3(-3.9, -0.25, g * 0.76)).sph(Vector3(0.45, 0.30, 0.08), 10, 6).pop()
	k.paint(Color("8f7bff"), 0.2).push(Vector3(-0.9, 4.95, 0), Vector3(0, 0, -34)).lathe([Vector2(1.7, -0.6), Vector2(1.3, 0.8), Vector2(0.65, 2.6), Vector2(0, 4.0)], 16).pop()
	k.paint(Color.WHITE, 0.1).push(Vector3(-1.2, 4.5, 0), Vector3(0, 0, -34)).torus(1.65, 0.36, 18, 8).pop().push(Vector3(1.4, 8.3, 0)).ball(0.62, 12).pop()
	k.pop()
	var l := []
	for i in 9:
		var a := i * 2.4
		l.push_back([Vector3(cos(a) * 1.7 * sqrt(i), 0.9 + 0.5 * absf(sin(i * 1.9)), sin(a) * 1.2 * sqrt(i)), Vector3(2.0, 1.6, 1.9) * (1.05 - 0.05 * i)])
	puffs(k, l, 0.0, 3.0, 11)
	return k


static func _tower(kind: int) -> MeshKit:          ## Wolkenturm, 45 bis 70 hoch
	var k := MeshKit.new()
	var h := [62.0, 42.0][kind] as float
	var r := [22.0, 30.0][kind] as float
	var l := []
	for i in 46:
		var t := pow(i / 45.0, 0.85)
		var a := i * 2.4 + kind
		var flare := r * (1.0 - 0.72 * t) * (0.55 + 0.45 * absf(sin(t * 7.0 + kind)))
		var s := lerpf(11.5, 6.0, t) * (0.8 + 0.4 * absf(sin(i * 1.7)))
		l.push_back([Vector3(cos(a) * flare, t * h * 0.86 - 2.0, sin(a) * flare), Vector3(s, s * 0.84, s)])
	puffs(k, l, -4.0, h, 10, 1.0)
	return k


static func _floater(kind: int) -> MeshKit:        ## schwebende Insel mit Wiese, Baum und Wasserfall
	var k := MeshKit.new()
	var r := [9.0, 6.5][kind] as float
	W.sheet(k, 22, 9, func(u: float, w: float) -> Vector3:
		var a := u * TAU
		var q := r * pow(1.0 - w, 0.62) * (0.88 + 0.24 * W.ns(cos(a) * 2.0 + kind * 5.0, sin(a) * 2.0 + w * 4.0))
		return Vector3(cos(a) * q, -w * r * 1.25 + 0.5 * sin(a * 5.0 + w * 8.0) * (1.0 - w), sin(a) * q),
		func(u: float, w: float, _p: Vector3, _n: Vector3) -> Color: return Color("a78cc9").lerp(Color("6f63b0"), w).lerp(Color("d8b8e6"), 0.6 * W.ns(u * 18.0, w * 6.0)))
	W.hill(k, Vector2(r * 1.02, r * 1.02), 6, 22, func(x: float, z: float) -> float: return 1.7 * maxf(0.0, 1.0 - (x * x + z * z) / (r * r)) + 0.15,
		func(_u: float, w: float, p: Vector3, _n: Vector3) -> Color: return Color("6fd08a").lerp(Color("c4f29a"), W.ns(p.x * 0.7, p.z * 0.7)).lerp(Color("ffc3e0"), smoothstep(0.62, 0.8, W.ns(p.x * 0.5 + 9.0, p.z * 0.5)) * 0.7 * (1.0 - w * 0.4)))
	k.push(Vector3(-r * 0.25, 1.4, -r * 0.15), Vector3.ZERO, Vector3.ONE * [0.95, 0.7][kind])
	var tree := _floss(kind)
	var first := k.v.size()
	for i in tree.v.size():
		k.col = tree.c[i]
		k.gloss = tree.uv[i].x
		k.glow = tree.uv[i].y
		k._vert(tree.v[i], tree.n[i])
	for i in tree.idx:
		k.idx.push_back(first + i)
	k.pop()
	k.paint(Color("58c8f0"), 0.95, 0.1).push(Vector3(r * 0.42, 1.18, r * 0.30), Vector3(8, 0, -9)).cyl(r * 0.24, 0.10, 0.03, 18).pop()
	W.sheet(k, 5, 10, func(u: float, w: float) -> Vector3: return Vector3(r * 0.66 + w * 2.0 + r * 0.24 * w * 0.2, 0.75 - w * w * r * 1.9, r * 0.34 + (u - 0.5) * r * 0.26 * (1.0 + 0.5 * w)),
		func(u: float, w: float, _p: Vector3, _n: Vector3) -> Color: return Color("9fe6ff").lerp(Color.WHITE, 0.25 + 0.75 * absf(sin(u * 9.0)) * (0.5 + 0.5 * w)), false, false, 0.7)
	if kind == 0:
		k.push(Vector3(r * 0.15, 1.3, -r * 0.55), Vector3(0, -20, 0))      # Häuschen
		k.paint(Color("fff3e6"), 0.2).push(Vector3(0, 0.9, 0)).rbox(Vector3(2.2, 1.9, 1.9), 0.15, 1).pop()
		k.paint(CANDY[0], 0.4).push(Vector3(0, 1.8, 0), Vector3(0, 45, 0)).lathe([Vector2(1.95, 0), Vector2(0, 1.7)], 4).pop()
		k.paint(GOLD, 0.4, 1.3).push(Vector3(0.45, 1.05, 0.97)).rbox(Vector3(0.5, 0.5, 0.06), 0.06, 1).pop()
		k.paint(CANDY[3], 0.3).push(Vector3(-0.45, 0.65, 0.97)).rbox(Vector3(0.6, 1.2, 0.06), 0.1, 1).pop()
		k.pop()
	var l := []
	for i in 8:
		var a := i * 0.8
		l.push_back([Vector3(cos(a) * r * 0.95, -0.5 - 0.8 * absf(sin(i * 1.9)), sin(a) * r * 0.95), Vector3(1.9, 1.3, 1.8) * (0.8 + 0.4 * absf(sin(i * 1.3)))])
	puffs(k, l, -2.5, 1.5, 9)
	return k


const FALLS := [[-19.0, 6.0, 20.0], [15.0, 5.0, 22.0]]


static func _castle() -> MeshKit:                  ## Himmelsschloss auf einem Wolkenberg unter doppeltem Regenbogen
	var k := MeshKit.new()
	var l := []
	for i in 40:
		var x := lerpf(-46.0, 46.0, fposmod(i * 0.618, 1.0))
		var t := 1.0 - absf(x) / 52.0
		var s := 6.8 * (0.7 + 0.5 * absf(sin(i * 1.9)))
		l.push_back([Vector3(x, (t * 15.0 - 1.0) * fposmod(i * 0.37, 1.0), -4.0 - 7.0 * fposmod(i * 0.53, 1.0) - 6.0 * pow(absf(x / 46.0), 2.0)), Vector3(s, s * 0.82, s)])
	puffs(k, l, -3.0, 20.0, 11, 1.0)
	k.push(Vector3(-2.0, 13.5, -8.0), Vector3.ZERO, Vector3.ONE * 1.35)
	var towers := [[0.0, 0.0, 2.1, 13.0, 0], [-5.0, 1.0, 1.6, 9.0, 3], [5.0, 1.0, 1.6, 9.5, 1], [-8.4, 2.2, 1.2, 6.2, 1], [8.4, 2.2, 1.2, 6.4, 3], [-2.6, 2.4, 1.0, 7.4, 2], [2.6, 2.4, 1.0, 7.4, 2]]
	for e: Array in towers:
		var r: float = e[2]
		var h: float = e[3]
		k.push(Vector3(e[0], 0, e[1]))
		k.paint(Color("fff2fa"), 0.25).lathe([Vector2(r * 1.05, 0), Vector2(r * 0.92, h * 0.85), Vector2(r * 1.18, h * 0.90), Vector2(r * 1.18, h), Vector2(0, h)], 18)
		k.paint(CANDY[e[4]], 0.45).push(Vector3(0, h, 0)).lathe([Vector2(r * 1.32, 0), Vector2(r * 0.80, r * 1.3), Vector2(r * 0.30, r * 2.7), Vector2(0, r * 3.6)], 18).pop()
		k.paint(GOLD, 0.8, 0.6).push(Vector3(0, h + r * 3.75, 0)).prism(MeshKit.star(5, r * 0.42, r * 0.19), 0.15).pop()
		for i in 3:
			k.paint(GOLD, 0.3, 1.5).push(Vector3(0, h * (0.35 + 0.2 * i), r * 0.95)).sph(Vector3(r * 0.20, r * 0.34, 0.12), 10, 7).pop()
		k.pop()
	k.paint(Color("fbe6f4"), 0.2).push(Vector3(0, 2.6, 1.0)).rbox(Vector3(16.0, 5.2, 2.4), 0.2, 1).pop()
	for i in 13:
		k.push(Vector3(-7.4 + i * 1.23, 5.5, 2.0)).rbox(Vector3(0.7, 0.8, 0.5), 0.08, 1).pop()
	k.paint(Color("a98be0"), 0.3).push(Vector3(0, 0, 2.15)).prism(DressDeep._arch(1.5, 3.4), 0.3).pop()
	k.pop()
	for q in 2:                                    # doppelter Regenbogen
		for i in 6:
			var arc := []
			var r := (39.0 if q == 0 else 48.0) - i * 1.35
			for j in 37:
				var a := PI * j / 36.0
				arc.push_back(Vector3(-cos(a) * r, sin(a) * r * 0.86 - 1.0, -14.0 - q * 3.0))
			k.paint(BOW[i if q == 0 else 5 - i].lightened(0.0 if q == 0 else 0.35), 0.4, 0.35).tube(arc, 0.72, 7, false)
	return k


static func _fall() -> MeshKit:                    ## Wolkenwasserfälle vom Schlossberg
	var k := MeshKit.new()
	for e: Array in FALLS:
		W.sheet(k, 6, 14, func(u: float, w: float) -> Vector3:
			return Vector3(float(e[0]) + (u - 0.5) * float(e[1]) * (1.0 + 0.3 * w), lerpf(float(e[2]) * 0.62, -0.6, w), 0.6 + 4.4 * sin(minf(w * 2.2, PI * 0.5)) + 2.0 * w),
			func(_u: float, _w: float, _p: Vector3, _n: Vector3) -> Color: return Color.WHITE, false, true)
	return k


static func _swan() -> MeshKit:                    ## Himmelsschwan
	var k := MeshKit.new()
	k.paint(Color.WHITE, 0.2).sph(Vector3(0.26, 0.23, 0.55), 12, 8)
	k.tube([Vector3(0, 0.08, 0.42), Vector3(0, 0.16, 0.85), Vector3(0, 0.20, 1.20)], [0.13, 0.09, 0.08], 8)
	k.push(Vector3(0, 0.22, 1.28)).sph(Vector3(0.11, 0.10, 0.15), 9, 6).pop()
	k.paint(Color("ff9a3a"), 0.4).push(Vector3(0, 0.20, 1.40), Vector3(95, 0, 0)).lathe([Vector2(0.06, 0), Vector2(0, 0.20)], 6).pop()
	k.paint(GOLD, 0.8, 0.4).push(Vector3(0, 0.32, 1.25)).lathe([Vector2(0.07, 0), Vector2(0.10, 0.10), Vector2(0, 0.06)], 7).pop()
	for g: float in [-1.0, 1.0]:
		for j in 5:
			W.leaf(k, Vector3(g * 0.12, 0.08, 0.32 - j * 0.16), (0.0 if g > 0.0 else PI) + g * 0.12 * (j - 1), 1.7 - 0.17 * j, 0.19, 0.05, 0.0, Color("f4f0ff"), Color("ffffff"), 3, 0.0, 0.1)
	return k


static func _starlet() -> MeshKit:                 ## kleiner Stern, der umherschwirrt
	var k := MeshKit.new()
	k.paint(Color("fff0a0"), 0.5, 1.6).push(Vector3.ZERO, Vector3(90, 0, 0)).prism(MeshKit.star(5, 0.24, 0.11), 0.07).pop()
	return k
