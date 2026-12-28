class_name ModelsFilm
extends RefCounted
## Der Look „Animationsfilm“: Figuren mit Gesicht, Bäume aus Blättern, Buden aus Holz und Stoff,
## dazu die Farben, aus denen alles gemacht ist.

const M := preload("res://scripts/gfx/models.gd")
const CREAM := Color("fbeed3")
const ROSE := Color("e8807c")
const BERRY := Color("c9505e")
const GOLD := Color("e9b34a")
const SAGE := Color("86b98d")
const DUSK := Color("6d84bd")
const LAV := Color("b39ad6")
const PEACH := Color("f6b88c")
const HONEY := Color("f3c763")
const PINE := Color("5f9a58")
const TIMBER := Color("b98658")
const GLOW := Color("ffe2a0")


static func add(o: Dictionary) -> void:
	_trees(o)
	_carousel(o)
	_ferris(o)
	_info(o)
	_street(o)
	var far := MeshKit.new()
	body_far(far)
	o["guest_simple"] = far
	# Hüte gehören zum Kopf und behalten ihre eigenen Farben
	for n: String in o:
		if n.begins_with("hat"):
			var h: MeshKit = o[n]
			for i in h.uv2.size():
				if h.uv2[i] == Vector2.ZERO:
					h.uv2[i] = Vector2(5, 6)


# --- Bäume -------------------------------------------------------------------

## Ein Blatt: Raute aus zwei Dreiecken, leicht geknickt.
static func _leaf(k: MeshKit, p: Vector3, out: Vector3, size: float, roll: float, soft: Vector3) -> void:
	var t := out.cross(Vector3.UP if absf(out.y) < 0.9 else Vector3.RIGHT).normalized()
	var b := Basis(out, roll)
	t = b * t
	var u := b * out.cross(b.inverse() * t).normalized()
	var lift := out * size * 0.34
	var a := k._vert(p - u * size * 0.5, soft)
	var l := k._vert(p + t * size * 0.40 + lift * 0.25, soft)
	var r := k._vert(p - t * size * 0.40 + lift * 0.25, soft)
	var e := k._vert(p + u * size * 0.62 + lift, soft)
	k._tri(a, l, r)
	k._tri(l, e, r)


## Krone aus Blattballen. blobs: [Mitte, Radius]. Unten kühl und dunkel, oben sonnig.
static func _crown(k: MeshKit, blobs: Array, leaves: int, size: float, low: Color, high: Color, segs := 10, flat := 0.92) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + leaves
	var mid := Vector3.ZERO
	var y0 := 99.0
	var y1 := -99.0
	var area := 0.0
	for e: Array in blobs:
		mid += e[0] / blobs.size()
		y0 = minf(y0, e[0].y - e[1])
		y1 = maxf(y1, e[0].y + e[1])
		area += e[1] * e[1]
	var tint := func(p: Vector3, more: float) -> Color:
		var h := clampf((p.y - y0) / (y1 - y0), 0.0, 1.0)
		return low.lerp(high, clampf(pow(h, 1.15) * 0.95 + more, 0.0, 1.0))
	for e: Array in blobs:
		var c: Vector3 = e[0]
		var r: float = e[1]
		# Kern
		var first := k.v.size()
		var rings := maxi(5, segs * 2 / 3)
		for y in rings + 1:
			var a := PI * y / rings
			for x in segs + 1:
				var w := TAU * x / segs
				var d := Vector3(sin(a) * cos(w), cos(a), sin(a) * sin(w))
				var p := c + d * Vector3(r, r * flat, r) * 0.93
				k.paint(tint.call(p, -0.22), 0.05)
				k.col.a = 0.80
				k._vert(p, (d + (p - mid).normalized() * 0.6).normalized())
		k._grid(first, segs + 1, rings + 1)
		var n := int(leaves * r * r / area)
		for i in n:
			var y := 1.0 - (i + 0.5) / n * 1.82
			var a := i * 2.399963 + rng.randf() * 0.5
			var s := sqrt(maxf(0.0, 1.0 - y * y))
			var d := Vector3(cos(a) * s, y, sin(a) * s)
			var p := c + d * Vector3(r, r * flat, r)
			var inside := false
			for f: Array in blobs:
				if f != e and (p - f[0]).length() < f[1] * 0.86:
					inside = true
			if inside:
				continue
			k.paint(tint.call(p, rng.randf_range(-0.16, 0.20)), 0.08)
			k.col.a = clampf(0.80 + 0.2 * d.y + 0.12, 0.72, 1.0)
			var tilt := (d + Vector3(rng.randf_range(-0.45, 0.45), rng.randf_range(-0.15, 0.45), rng.randf_range(-0.45, 0.45))).normalized()
			_leaf(k, p, tilt, size * rng.randf_range(0.8, 1.25), rng.randf() * TAU, (d + (p - mid).normalized() * 0.7).normalized())


static func _trunk(k: MeshKit, h: float, r: float, sides := 9) -> void:
	k.paint(Color("8d6446"), 0.1)
	k.tube([Vector3(0, -0.05, 0), Vector3(0.01, 0.16, 0), Vector3(0.02, h * 0.5, 0.02), Vector3(0.05, h, 0)], [r * 1.7, r * 1.08, r * 0.8, r * 0.62], sides, false)
	for i in 4:
		var a := i * 1.7 + 0.4
		k.tube([Vector3(cos(a) * r * 1.0, 0.10, sin(a) * r * 1.0), Vector3(cos(a) * r * 2.3, -0.02, sin(a) * r * 2.3)], [r * 0.5, r * 0.22], 6, false)


static func _trees(o: Dictionary) -> void:
	var low := Color("4c7f45")
	var high := Color("b9cf5c")
	var k := MeshKit.new()
	_trunk(k, 1.15, 0.17)
	k.paint(Color("8d6446"), 0.1).tube([Vector3(0.03, 0.8, 0), Vector3(0.3, 1.15, 0.12), Vector3(0.45, 1.4, 0.2)], [0.08, 0.06, 0.04], 6, false)
	_crown(k, [[Vector3(0, 1.75, 0), 0.72], [Vector3(0.48, 1.52, 0.22), 0.50], [Vector3(-0.50, 1.58, 0.08), 0.47], [Vector3(0.05, 1.5, -0.45), 0.46], [Vector3(0.12, 2.22, -0.02), 0.52]], 620, 0.21, low, high, 12)
	for i in 8:
		var a := i * 2.4 + 0.3
		k.paint(Color("e2574c"), 0.6).push(Vector3(cos(a) * 0.82, 1.35 + (i % 4) * 0.24, sin(a) * 0.80)).ball(0.085, 9).pop()
	o["deco_tree"] = k

	k = MeshKit.new()
	_trunk(k, 1.1, 0.17, 6)
	_crown(k, [[Vector3(0, 1.72, 0), 0.80], [Vector3(0.45, 1.45, 0.2), 0.52], [Vector3(-0.35, 1.6, -0.25), 0.5], [Vector3(-0.05, 2.28, 0), 0.52]], 150, 0.36, low, high, 7)
	o["world_tree"] = k

	for far in 2:
		k = MeshKit.new()
		k.paint(Color("7d5940"), 0.1).tube([Vector3(0, -0.05, 0), Vector3(0, 0.6, 0)], [0.2, 0.12], 7 if far == 0 else 5, false)
		var rng := RandomNumberGenerator.new()
		rng.seed = 3
		var tiers := 6 if far == 0 else 4
		for i in tiers:
			var u := float(i) / (tiers - 1)
			var r := lerpf(0.95, 0.24, u)
			var y := lerpf(0.42, 2.35, u)
			var n := (22 if far == 0 else 11) - int(u * (12 if far == 0 else 5))
			var h := lerpf(0.72, 0.62, u) * (1.0 if far == 0 else 1.3)
			# Zweige: schmale Spitzen, die nach unten hängen
			for j in n:
				var a := TAU * (j + 0.5 * (i % 2)) / n
				var da := PI / n * 1.35
				var rr := r * rng.randf_range(0.88, 1.08)
				var top := Vector3(cos(a) * 0.06, y + h, sin(a) * 0.06)
				var tip := Vector3(cos(a) * rr, y - 0.07 + rng.randf() * 0.05, sin(a) * rr)
				var l := Vector3(cos(a - da) * rr * 0.66, y + h * 0.26, sin(a - da) * rr * 0.66)
				var q := Vector3(cos(a + da) * rr * 0.66, y + h * 0.26, sin(a + da) * rr * 0.66)
				var out := Vector3(cos(a), 0.75, sin(a)).normalized()
				var c0 := Color("4b8259").lerp(Color("82ad62"), u * 0.7 + rng.randf_range(-0.1, 0.15))
				k.paint(c0.darkened(0.16), 0.05); k.col.a = 0.82
				var v0 := k._vert(top, out)
				k.paint(c0, 0.05); k.col.a = 0.92
				var v1 := k._vert(l, (out + (l - Vector3(0, l.y, 0)).normalized() * 0.4).normalized())
				var v2 := k._vert(q, (out + (q - Vector3(0, q.y, 0)).normalized() * 0.4).normalized())
				k.paint(c0.lerp(Color("a9c26a"), 0.55), 0.05); k.col.a = 1.0
				var v3 := k._vert(tip, out)
				k._tri(v0, v1, v2)
				k._tri(v1, v3, v2)
			k.paint(Color("33604a"), 0.05).push(Vector3(0, y + 0.16, 0)).lathe([Vector2(0, 0.0), Vector2(r * 0.66, 0.0), Vector2(0.05, h * 0.9)], 9 if far == 0 else 6).pop()
		o["deco_pine" if far == 0 else "film_world_pine"] = k


# --- Eingang: Holzsteg und Seil, der Bogen kommt erst mit dem Umbau --------------------

static func queue(k: MeshKit, w: int, d: int, c1: Color, c2: Color) -> void:
	if M.land == "desert":
		DressDesert.queue(k, w, d, c1, c2)
		return
	var hw := w * 1.0
	var zf := d * 1.0
	k.paint(Color("d9cbb4"), 0.15).push(Vector3(0, 0.04, zf - 1.0)).rbox(Vector3(w * 2 - 0.12, 0.08, 1.9), 0.04, 1).pop()
	for i in 9:
		k.paint(TIMBER.lightened(0.14 + 0.05 * (i % 3)), 0.2).push(Vector3(0, 0.09, zf - 1.86 + i * 0.215)).rbox(Vector3(2.3, 0.06, 0.195), 0.02, 1).pop()
	for s: float in [-1.0, 1.0]:
		var last := Vector3.ZERO
		var n := int((hw - 1.3) / 1.5) + 1
		for i in n + 1:
			var p := Vector3(s * lerpf(1.25, hw - 0.35, float(i) / n), 0.06, zf - 0.62)
			k.paint(CREAM, 0.3).push(p).lathe([Vector2(0.11, 0), Vector2(0.11, 0.05), Vector2(0.045, 0.1), Vector2(0.04, 0.6), Vector2(0, 0.62)], 8).pop()
			k.paint(GOLD, 0.8).push(p + Vector3(0, 0.68, 0)).ball(0.07, 8).pop()
			if i > 0:
				var pts := []
				for j in 7:
					var t := j / 6.0
					pts.push_back((last + Vector3.UP * 0.58).lerp(p + Vector3.UP * 0.58, t) - Vector3(0, sin(t * PI) * 0.16, 0))
				k.paint(c1, 0.2).tube(pts, 0.035, 5, false)
			last = p


# --- Karussell ---------------------------------------------------------------

static func _dome(k: MeshKit, r: float, h: float, y: float, c1: Color, c2: Color, panels := 16) -> void:
	# geschwungenes Zeltdach mit hängendem Saum
	var small := r < 2.0
	var steps := 5 if small else 8
	var prof := []
	for i in steps + 1:
		var t := float(i) / steps
		prof.push_back(Vector2(lerpf(r, 0.16, t), h * (0.30 * t + 0.70 * pow(t, 2.4))))
	for x in panels:
		var c := c1 if x % 2 == 0 else c2
		for i in steps:
			var first := k.v.size()
			for j in 2:
				var p: Vector2 = prof[i + j]
				for e in 4:
					var a := TAU * (x + e / 3.0) / panels
					var belly := sin(e / 3.0 * PI) * 0.05 * p.x / r * r * 0.35
					var rr := p.x + belly
					var sl := Vector2(h, r).normalized()
					var nn := Vector3(cos(a) * sl.x, sl.y, sin(a) * sl.x)
					nn = (nn + Vector3(-sin(a), 0, cos(a)) * (e / 3.0 - 0.5) * 0.7).normalized()
					k.paint(c.darkened(0.10 * (1.0 - float(i + j) / steps) * 0.6), 0.12)
					k._vert(Vector3(cos(a) * rr, y + p.y, sin(a) * rr), nn)
			k._grid(first, 4, 2)
		# Saum aus Stoff, unten rund
		var am := TAU * (x + 0.5) / panels
		k.paint(c2 if x % 2 == 0 else c1, 0.12).push(Vector3(cos(am) * (r + 0.01), y - 0.08, sin(am) * (r + 0.01)), Vector3(0, 90 - rad_to_deg(am), 0))
		k.sph(Vector3(PI * r / panels * 1.02, 0.36 * minf(1.0, r / 3.0), 0.045), 7 if small else 12, 6).pop()
		k.paint(GOLD, 0.8).push(Vector3(cos(am) * (r + 0.03), y - 0.45 * minf(1.0, r / 3.0), sin(am) * (r + 0.03))).sph(Vector3.ONE * 0.055, 6, 4).pop()
	k.paint(CREAM.darkened(0.08), 0.1).push(Vector3(0, y, 0)).lathe([Vector2(0, -0.04), Vector2(r - 0.05, -0.04), Vector2(r, 0.02)], 18 if small else 32).pop()
	k.paint(GOLD, 0.85).push(Vector3(0, y + 0.03, 0)).torus(r + 0.03, 0.075, 20 if small else 44, 6).pop()


static func _bulb_ring(k: MeshKit, r: float, y: float, n: int, s := 0.075) -> void:
	for i in n:
		var a := TAU * i / n
		k.paint(GLOW, 0.6, 1.5).push(Vector3(cos(a) * r, y, sin(a) * r)).sph(Vector3.ONE * s, 6, 4).pop()


static func _finial(k: MeshKit, y: float, s: float) -> void:
	k.push(Vector3(0, y, 0), Vector3.ZERO, Vector3.ONE * s)
	k.paint(GOLD, 0.9).lathe([Vector2(0.2, 0), Vector2(0.26, 0.06), Vector2(0.1, 0.16), Vector2(0.08, 0.3), Vector2(0.24, 0.46), Vector2(0.24, 0.54), Vector2(0.09, 0.72), Vector2(0.045, 0.9), Vector2(0.0, 1.5)], 10)
	k.pop()


static func _pennant(k: MeshKit, p: Vector3, c: Color) -> void:
	k.paint(CREAM, 0.4).rod(p, p + Vector3(0, 1.0, 0), 0.025, 6)
	k.paint(c, 0.15).push(p + Vector3(0, 0.78, 0)).prism(PackedVector2Array([Vector2(0.02, 0.18), Vector2(0.3, 0.13), Vector2(0.66, 0.02), Vector2(0.34, -0.08), Vector2(0.02, -0.16)]), 0.03).pop()


static func _carousel(o: Dictionary) -> void:
	var k := MeshKit.new()
	queue(k, 5, 5, ROSE, CREAM)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("d9cbb4"), 0.15).cyl(4.15, 0.16, 0.05, 44)
	k.paint(Color("e8dcc4"), 0.2).push(Vector3(0, 0.14, 0)).cyl(3.86, 0.14, 0.04, 44).pop()
	k.paint(GOLD, 0.8).push(Vector3(0, 0.27, 0)).torus(3.82, 0.05, 48, 6).pop()
	k.pop()
	o["carousel_base"] = k

	for lvl in 3:
		k = MeshKit.new()
		# Boden: Holzdielen im Kreis
		k.push(Vector3(0, 0.3, 0)).lathe([Vector2(1.1, 0.14), Vector2(2.0, 0.14), Vector2(3.4, 0.14), Vector2(3.55, 0.1), Vector2(3.6, 0.0)], 40, [Color("d8a873"), Color("e3b985")]).pop()
		# Mittelsäule mit Spiegeln und Bögen
		k.push(Vector3(0, 0.42, 0)).lathe([Vector2(1.2, 0), Vector2(1.2, 0.3), Vector2(1.0, 0.42), Vector2(0.95, 0.5), Vector2(0.95, 2.45), Vector2(1.3, 2.85)], 16, [CREAM, ROSE.lerp(CREAM, 0.55)]).pop()
		for i in 8:
			var a := TAU * (i + 0.5) / 8
			k.push(Vector3(sin(a) * 0.95, 1.8, cos(a) * 0.95), Vector3(0, rad_to_deg(a), 0))
			k.paint(GOLD, 0.8).rbox(Vector3(0.56, 1.0, 0.1), 0.05, 2)
			k.push(Vector3(0, 0.5, 0), Vector3(90, 0, 0)).push(Vector3(0, -0.05, 0)).cyl(0.28, 0.1, 0.02, 16).pop().pop()
			k.paint(Color("d8ecec"), 0.95, 0.3).push(Vector3(0, 0.02, 0.045)).rbox(Vector3(0.40, 0.9, 0.08), 0.04, 1).pop()
			k.pop()
		_bulb_ring(k, 1.24, 0.80, 14, 0.055)
		match lvl:
			0:
				_dome(k, 3.85, 2.1, 3.2, ROSE, CREAM)
				_bulb_ring(k, 3.93, 3.24, 26, 0.075)
				_finial(k, 5.25, 0.75)
			1:
				# Super: Laterne mit zweitem Dach
				_dome(k, 4.0, 1.7, 3.2, ROSE, CREAM)
				_bulb_ring(k, 4.09, 3.26, 34, 0.085)
				_lantern(k, 1.25, 4.45, 1.0, 10)
				_dome(k, 1.62, 1.35, 5.55, SAGE, CREAM, 10)
				_bulb_ring(k, 1.70, 5.6, 16, 0.07)
				_finial(k, 6.85, 0.8)
				for i in 5:
					var a := TAU * i / 5
					_pennant(k, Vector3(cos(a) * 3.6, 3.35, sin(a) * 3.6), [HONEY, SAGE, DUSK, LAV, PEACH][i])
			2:
				# Mega: Palast mit Galerie, großer Laterne und Kuppel
				_dome(k, 4.25, 1.25, 3.2, BERRY, CREAM, 20)
				_bulb_ring(k, 4.36, 3.28, 44, 0.095)
				# Galerie mit Bögen
				_lantern(k, 2.55, 4.0, 1.35, 16)
				k.paint(GOLD, 0.85).push(Vector3(0, 4.06, 0)).torus(2.72, 0.09, 44, 7).pop()
				_dome(k, 3.0, 1.15, 5.45, DUSK.lerp(CREAM, 0.12), CREAM, 16)
				_bulb_ring(k, 3.09, 5.52, 30, 0.085)
				_lantern(k, 1.15, 6.35, 1.0, 10)
				_dome(k, 1.5, 1.7, 7.4, BERRY, HONEY, 10)
				_bulb_ring(k, 1.58, 7.46, 16, 0.075)
				_finial(k, 9.05, 1.15)
				for i in 8:
					var a := TAU * (i + 0.5) / 8
					_pennant(k, Vector3(cos(a) * 3.85, 3.35, sin(a) * 3.85), [HONEY, SAGE, DUSK, LAV][i % 4])
				# Lichterketten von der Kuppel zum Rand
				for i in 8:
					var a := TAU * i / 8
					for j in range(1, 8):
						var t := j / 8.0
						var r := lerpf(3.05, 4.25, t)
						k.paint(GLOW, 0.6, 1.6).push(Vector3(cos(a) * r, lerpf(5.45, 3.35, t) - sin(t * PI) * 0.18, sin(a) * r)).ball(0.05, 6).pop()
		o["carousel_spin" + ["", "2", "3"][lvl]] = k


## Runder Aufbau mit Säulen und warm leuchtenden Fenstern.
static func _lantern(k: MeshKit, r: float, y: float, h: float, n: int) -> void:
	k.paint(CREAM, 0.25).push(Vector3(0, y, 0)).lathe([Vector2(r + 0.1, 0), Vector2(r + 0.1, 0.12), Vector2(r, 0.16), Vector2(r * 0.9, 0.18), Vector2(r * 0.9, h - 0.12), Vector2(r + 0.06, h - 0.08), Vector2(r + 0.06, h + 0.04)], maxi(20, n * 2)).pop()
	for i in n:
		var a := TAU * i / n
		var d := Vector3(cos(a), 0, sin(a))
		k.paint(CREAM.lerp(GOLD, 0.25), 0.4).push(d * r + Vector3(0, y + 0.1, 0)).cyl(0.06, h - 0.12, 0.02, 8).pop()
		var b := TAU * (i + 0.5) / n
		var w := PI * r / n * 0.62
		k.push(Vector3(cos(b) * r * 0.91, y + h * 0.46, sin(b) * r * 0.91), Vector3(0, 90 - rad_to_deg(b), 0))
		k.paint(GLOW, 0.5, 1.3).rbox(Vector3(w * 1.7, h * 0.5, 0.05), 0.02, 1)
		k.push(Vector3(0, h * 0.25, 0)).sph(Vector3(w * 0.85, w * 0.7, 0.025), 12, 6).pop()
		k.pop()


# --- Törtchenrad ---------------------------------------------------------------

static func _ferris(o: Dictionary) -> void:
	var R: float = M.FERRIS_R
	var Y: float = M.FERRIS_Y
	var k := MeshKit.new()
	queue(k, 5, 3, LAV, CREAM)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("d9cbb4"), 0.15).push(Vector3(0, 0.07, 0)).rbox(Vector3(9.8, 0.14, 3.8), 0.06).pop()
	k.paint(TIMBER.lightened(0.2), 0.2).push(Vector3(0, 0.18, 0)).rbox(Vector3(4.8, 0.12, 3.2), 0.05).pop()
	for i in 11:
		k.paint(TIMBER.lightened(0.12 + (i % 3) * 0.05), 0.2).push(Vector3(-2.2 + i * 0.44, 0.245, 0)).rbox(Vector3(0.40, 0.03, 3.1), 0.01, 1).pop()
	for z: float in [-1.35, 1.35]:
		for s: float in [-1.0, 1.0]:
			k.paint(DUSK.lerp(CREAM, 0.15), 0.35).tube([Vector3(s * 2.6, 0.2, z * 1.05), Vector3(0, Y, z * 0.82)], [0.23, 0.15], 10)
			k.paint(CREAM, 0.3).push(Vector3(s * 2.6, 0.12, z * 1.05)).cyl(0.46, 0.34, 0.07, 14, 0.36).pop()
		k.paint(DUSK.lerp(CREAM, 0.15), 0.35).rod(Vector3(-1.5, 2.45, z * 0.95), Vector3(1.5, 2.45, z * 0.95), 0.1)
		k.rod(Vector3(-0.72, 4.0, z * 0.9), Vector3(0.72, 4.0, z * 0.9), 0.08)
		# Nabe als große Blüte
		var f := signf(z)
		k.push(Vector3(0, Y, z * 0.82 + f * 0.22))
		for i in 9:
			var a := TAU * i / 9
			k.paint(CREAM if i % 2 else HONEY, 0.3).push(Vector3(cos(a) * 0.46, sin(a) * 0.46, 0), Vector3(0, 0, rad_to_deg(a))).sph(Vector3(0.36, 0.2, 0.08), 10, 7).pop()
		k.paint(ROSE, 0.5).push(Vector3(0, 0, f * 0.05)).sph(Vector3(0.28, 0.28, 0.17), 14, 9).pop()
		k.pop()
	k.pop()
	o["ferris_base"] = k

	var pal := [ROSE, HONEY, SAGE, DUSK, LAV]
	for lvl in 3:
		k = MeshKit.new()
		for z: float in [-0.72, 0.72]:
			var f := signf(z)
			k.push(Vector3(0, 0, z), Vector3(90, 0, 0))
			k.paint(CREAM, 0.4).torus(R, 0.12, 60, 8)
			k.paint(LAV if lvl == 0 else ROSE, 0.35).torus(R - 0.27, 0.06, 60, 6)
			k.paint(GOLD, 0.7).torus(R * 0.52, 0.06, 40, 6)
			for i in 40 + lvl * 10:
				var a := TAU * i / (40 + lvl * 10)
				k.paint(GLOW, 0.6, 1.5).push(Vector3(cos(a) * R, f * 0.13, sin(a) * R)).ball(0.075 + 0.012 * lvl, 7).pop()
			k.pop()
			for i in 10:
				var a := TAU * i / 10
				var d := Vector3(cos(a), sin(a), 0)
				k.paint(CREAM, 0.35).rod(d * 0.3 + Vector3(0, 0, z), d * R + Vector3(0, 0, z), 0.055, 6)
				# Streben zwischen Ring und Rand
				for s: float in [-1.0, 1.0]:
					var b := a + s * TAU / 20
					k.paint(LAV if lvl == 0 else GOLD, 0.5).rod(d * R * 0.52 + Vector3(0, 0, z), Vector3(cos(b), sin(b), 0) * (R - 0.08) + Vector3(0, 0, z), 0.032, 5)
			if lvl > 0:
				# Super: Das Rad blüht auf, innen eine Blüte, außen ein Kranz aus Bögen
				for i in 10:
					var a := TAU * (i + 0.5) / 10
					var d := Vector3(cos(a), sin(a), 0)
					k.paint(pal[i % 5].lerp(CREAM, 0.18), 0.25).push(d * R * 0.30 + Vector3(0, 0, z + f * 0.08), Vector3(0, 0, rad_to_deg(a))).sph(Vector3(R * 0.21, 0.50, 0.05), 16, 8).pop()
					k.paint(CREAM, 0.3).push(d * R * 0.33 + Vector3(0, 0, z + f * 0.12), Vector3(0, 0, rad_to_deg(a))).sph(Vector3(R * 0.10, 0.20, 0.035), 12, 6).pop()
					var arc := []
					for j in 9:
						var t := j / 8.0
						var b := TAU * (i + t) / 10
						arc.push_back(Vector3(cos(b), sin(b), 0) * (R + 0.10 + sin(t * PI) * (0.55 + 0.35 * (lvl - 1))) + Vector3(0, 0, z))
					k.paint(GOLD, 0.8).tube(arc, 0.055, 6, false)
					for j: int in [2, 4, 6]:
						k.paint(GLOW, 0.6, 1.6).push(arc[j]).ball(0.12 if j == 4 else 0.09, 8).pop()
		for i in 10:
			var a := TAU * i / 10
			var d := Vector3(cos(a), sin(a), 0) * R
			k.paint(GOLD, 0.7).rod(d + Vector3(0, 0, -0.85), d + Vector3(0, 0, 0.85), 0.07)
		k.push(Vector3(0, 0, -1.1), Vector3(90, 0, 0)).paint(DUSK, 0.4).cyl(0.34, 2.2, 0.06).pop()
		o["ferris_wheel" + ["", "2", "3"][lvl]] = k

	k = MeshKit.new()
	k.push(Vector3(0, -1.75, 0))
	k.lathe([Vector2(0, 0), Vector2(0.46, 0), Vector2(0.70, 0.62), Vector2(0.62, 0.62), Vector2(0.44, 0.12), Vector2(0, 0.12)], 28, [CREAM, ROSE.lerp(CREAM, 0.45)])
	k.paint(GOLD, 0.7).push(Vector3(0, 0.62, 0)).torus(0.66, 0.045, 24, 6).pop()
	k.paint(TIMBER, 0.3).push(Vector3(0, 0.3, 0)).rbox(Vector3(1.0, 0.08, 0.36), 0.04).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(GOLD, 0.7).rod(Vector3(s * 0.6, 0.55, 0), Vector3(s * 0.5, 1.35, 0), 0.03, 6)
	k.paint(Color("fff6e6"), 0.25)
	k.push(Vector3(0, 1.3, 0)).torus(0.42, 0.2, 24, 10).sph(Vector3(0.45, 0.14, 0.45)).pop()
	k.push(Vector3(0, 1.52, 0)).torus(0.24, 0.17, 20, 10).pop()
	k.push(Vector3(0, 1.7, 0)).sph(Vector3(0.2, 0.18, 0.2)).pop()
	k.paint(BERRY, 0.8).push(Vector3(0, 1.9, 0)).ball(0.12).pop()
	k.pop()
	o["ferris_gondola"] = k


# --- Buden -----------------------------------------------------------------------

## Einfache Latte ohne Rundungen, für alles, was es oft gibt.
static func _slat(k: MeshKit, c: Vector3, s: Vector3) -> void:
	var h := s * 0.5
	for e: Array in [[Vector3.RIGHT, Vector3.UP, Vector3.BACK], [Vector3.LEFT, Vector3.UP, Vector3.BACK], [Vector3.UP, Vector3.RIGHT, Vector3.BACK], [Vector3.BACK, Vector3.RIGHT, Vector3.UP], [Vector3.FORWARD, Vector3.RIGHT, Vector3.UP]]:
		var first := k.v.size()
		for v: float in [-1.0, 1.0]:
			for u: float in [-1.0, 1.0]:
				k._vert(c + (e[0] + e[1] * u + e[2] * v) * h, e[0])
		k._grid(first, 2, 2)


## Tresen aus Holzlatten mit farbigen Feldern, Blumenkasten und Steinsockel.
static func counter(k: MeshKit, c1: Color, c2: Color) -> void:
	if M.land == "desert":
		DressDesert.counter(k, c1, c2)
		return
	var a := c1.lerp(CREAM, 0.22)
	k.paint(Color("d9cbb4"), 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.04).pop()
	k.paint(TIMBER, 0.15).push(Vector3(0, 0.45, -0.1)).rbox(Vector3(1.56, 0.74, 1.36), 0.05, 2).pop()
	for s: float in [-1.0, 1.0]:
		for i in 5:
			k.paint(a if i % 2 == 0 else CREAM, 0.2)
			_slat(k, Vector3(s * 0.79, 0.46, -0.64 + i * 0.27), Vector3(0.05, 0.70, 0.255))
	for i in 6:
		k.paint(a if i % 2 == 0 else CREAM, 0.2)
		_slat(k, Vector3(-0.66 + i * 0.264, 0.46, -0.79), Vector3(0.25, 0.70, 0.05))
		k.paint(a if i % 2 == 0 else CREAM, 0.2)
		_slat(k, Vector3(-0.66 + i * 0.264, 0.46, 0.60), Vector3(0.25, 0.70, 0.05))
	k.paint(TIMBER.darkened(0.12), 0.2).push(Vector3(0, 0.13, -0.1)).rbox(Vector3(1.68, 0.12, 1.48), 0.03, 1).pop()
	k.paint(TIMBER.lightened(0.25), 0.35).push(Vector3(0, 0.86, 0.32)).rbox(Vector3(1.78, 0.09, 0.85), 0.04).pop()
	# Blumenkasten vorne
	k.paint(TIMBER, 0.15).push(Vector3(0, 0.60, 0.70)).rbox(Vector3(1.2, 0.15, 0.15), 0.03, 1).pop()
	var fl := [c2.lerp(CREAM, 0.25), CREAM, HONEY]
	for i in 11:
		var x := -0.53 + i * 0.106
		k.paint(PINE.lightened(0.05 * (i % 3)), 0.05).push(Vector3(x, 0.69, 0.70 + (i % 2) * 0.03)).sph(Vector3(0.08, 0.065, 0.08), 6, 4).pop()
		if i % 2 == 0:
			k.paint(fl[(i / 2) % 3], 0.2).push(Vector3(x, 0.745, 0.745)).sph(Vector3(0.055, 0.05, 0.045), 7, 5).pop()


## Verkäufer mit richtigem Gesicht, Schürze und Mütze.
static func seller(stand: MeshKit, hat: Color) -> void:
	var k := MeshKit.new()             # ein eigenes Teil, damit er auch mal weg sein kann
	stand.extra = k
	k.push(Vector3(0, 0.9, -0.28), Vector3.ZERO, Vector3.ONE * 1.12)
	k.paint(hat.lerp(CREAM, 0.15), 0.15).lathe([Vector2(0, -0.12), Vector2(0.20, -0.12), Vector2(0.205, 0.08), Vector2(0.17, 0.24), Vector2(0.09, 0.30), Vector2(0, 0.31)], 14)
	k.paint(CREAM, 0.15).push(Vector3(0, 0.05, 0.125)).sph(Vector3(0.14, 0.17, 0.085), 8, 5).pop()
	var skin := Color("c98f63") if M.land == "desert" else Color("f0b48c")
	for s: float in [-1.0, 1.0]:
		k.paint(hat.lerp(CREAM, 0.15), 0.15).tube([Vector3(s * 0.17, 0.2, 0), Vector3(s * 0.26, 0.06, 0.10)], [0.075, 0.06], 7)
		k.paint(skin, 0.2).tube([Vector3(s * 0.26, 0.06, 0.10), Vector3(s * 0.17, 0.0, 0.27)], [0.05, 0.055], 7)
	k.push(Vector3(0, 0.50, 0))
	k.paint(skin, 0.2).sph(Vector3(0.235, 0.22, 0.215), 14, 9)
	for s: float in [-1.0, 1.0]:
		k.paint(skin, 0.2).push(Vector3(s * 0.23, -0.01, 0)).ball(0.045, 6).pop()
		k.push(Vector3(s * 0.1, -0.06, 0.11)).ball(0.1, 8).pop()
		k.paint(Color("ffffff"), 0.2, -0.01).push(Vector3(s * 0.085, 0.03, 0.186)).sph(Vector3(0.05, 0.062, 0.028), 9, 6).pop()
		k.paint(Color("4a2f22"), 0.7, -0.01).push(Vector3(s * 0.082, 0.026, 0.205)).sph(Vector3(0.030, 0.039, 0.016), 8, 6).pop()
		k.paint(Color("ffffff"), 0.2, 0.6).push(Vector3(s * 0.082 + 0.012, 0.044, 0.219)).ball(0.011, 5).pop()
		k.paint(Color("6b4630"), 0.1).tube([Vector3(s * 0.04, 0.112, 0.196), Vector3(s * 0.085, 0.127, 0.188), Vector3(s * 0.135, 0.105, 0.168)], 0.012, 5)
		k.paint(Color("ef8f7c"), 0.1).push(Vector3(s * 0.135, -0.055, 0.186)).sph(Vector3(0.035, 0.022, 0.018), 7, 5).pop()
	k.paint(skin.darkened(0.06), 0.25).push(Vector3(0, -0.02, 0.215)).ball(0.032, 8).pop()
	# offenes Lachen
	k.paint(Color("8a2f35"), 0.2).push(Vector3(0, -0.082, 0.196)).sph(Vector3(0.062, 0.036, 0.022), 9, 5).pop()
	k.paint(Color("ffffff"), 0.3).push(Vector3(0, -0.066, 0.205)).sph(Vector3(0.046, 0.013, 0.016), 7, 4).pop()
	# Haare und Mütze
	k.paint(Color("6b4630"), 0.1).push(Vector3(0, 0.05, -0.045)).sph(Vector3(0.247, 0.20, 0.215), 14, 9).pop()
	if M.land == "desert":
		DressDesert.turban(k, hat, 0.245)
		k.pop()
		k.pop()
		return
	k.paint(CREAM, 0.15).push(Vector3(0, 0.13, 0)).cyl(0.205, 0.09, 0.025, 16).pop()
	for i in 7:
		var a := TAU * i / 7
		k.push(Vector3(cos(a) * 0.12, 0.27, sin(a) * 0.12)).ball(0.105, 7).pop()
	k.paint(hat, 0.2).push(Vector3(0, 0.165, 0)).torus(0.205, 0.022, 14, 4).pop()
	k.pop()
	k.pop()


## Stoffdach, das zwischen den Stangen durchhängt, mit runder Borte.
static func awning(k: MeshKit, y: float, c1: Color, c2: Color) -> void:
	if M.land == "desert":
		DressDesert.awning(k, y, c1, c2)
		return
	c1 = c1.lerp(CREAM, 0.20)
	c2 = CREAM
	for x: float in [-0.78, 0.78]:
		for z: float in [-0.7, 0.70]:
			k.paint(TIMBER.lightened(0.05), 0.2).push(Vector3(x, 0.8, z)).cyl(0.05, y - 0.72 + (0.06 if z < 0 else -0.06), 0.015, 8).pop()
	var n := 8
	var w := 2.04 / n
	for i in n:
		var x0 := -1.02 + i * w
		var c := c1 if i % 2 == 0 else c2
		for layer in 2:
			var first := k.v.size()
			for j in 7:
				var t := j / 6.0
				for e in 3:
					var xx := x0 + e * 0.5 * w
					var bulge := sin((e * 0.5) * PI) * 0.025
					var p := Vector3(xx, y + 0.24 - t * 0.34 - sin(t * PI) * 0.06 + bulge - layer * 0.03, -0.92 + t * 2.02)
					k.paint(c if layer == 0 else c.darkened(0.12), 0.1)
					k._vert(p, Vector3((e * 0.5 - 0.5) * 0.35, 1.0, 0.16).normalized() * (1.0 if layer == 0 else -1.0))
			k._grid(first, 3, 7)
		k.paint(c2 if i % 2 == 0 else c1, 0.1).push(Vector3(x0 + w * 0.5, y - 0.10, 1.10)).sph(Vector3(w * 0.52, 0.17, 0.03), 6, 9).pop()
	k.paint(TIMBER.lightened(0.15), 0.25).rod(Vector3(-1.04, y - 0.09, 1.09), Vector3(1.04, y - 0.09, 1.09), 0.035, 6)
	k.rod(Vector3(-1.04, y + 0.25, -0.92), Vector3(1.04, y + 0.25, -0.92), 0.035, 6)
	for i in 9:
		k.paint(GLOW, 0.6, 1.4).push(Vector3(-0.96 + i * 0.24, y - 0.30, 1.10)).ball(0.035, 6).pop()


static func _info(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(Color("d9cbb4"), 0.1).push(Vector3(0, 0.05, 0)).cyl(0.95, 0.1, 0.04, 24).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(TIMBER, 0.2).push(Vector3(s * 0.78, 0.05, 0)).cyl(0.085, 2.25, 0.03, 10).pop()
	k.paint(TIMBER.lightened(0.1), 0.2).push(Vector3(0, 1.35, 0)).rbox(Vector3(1.75, 1.22, 0.12), 0.05).pop()
	for f: float in [1.0, -1.0]:      # die Rückseite ist auch bemalt
		k.push(Vector3.ZERO, Vector3(0, 0 if f > 0 else 180, 0))
		k.paint(Color("a9cf8a"), 0.15).push(Vector3(0, 1.35, 0.07)).rbox(Vector3(1.52, 1.0, 0.04), 0.02, 1).pop()
		k.paint(CREAM, 0.2).tube([Vector3(-0.6, 0.98, 0.09), Vector3(-0.3, 1.3, 0.09), Vector3(0.2, 1.2, 0.09), Vector3(0.55, 1.65, 0.09)], 0.04, 6)
		for i in 4:
			k.paint([ROSE, DUSK, HONEY, LAV][i], 0.3).push(Vector3([-0.45, 0.0, 0.5, -0.2][i], [1.6, 1.55, 1.25, 1.02][i], 0.1)).ball(0.085, 9).pop()
		k.pop()
	for s: float in [-1.0, 1.0]:
		k.paint(TIMBER.darkened(0.1), 0.15).push(Vector3(0, 2.36, s * 0.27), Vector3(s * 32, 0, 0)).rbox(Vector3(2.2, 0.07, 0.72), 0.03, 1).pop()
		for i in 8:
			k.paint(DUSK.lerp(CREAM, 0.12 + 0.1 * (i % 2)), 0.15).push(Vector3(-0.98 + i * 0.28, 2.41, s * 0.29), Vector3(s * 32, 0, 0)).rbox(Vector3(0.27, 0.06, 0.74), 0.025, 1).pop()
	k.paint(DUSK, 0.5, 0.2).push(Vector3(0, 2.95, 0)).sph(Vector3(0.3, 0.3, 0.14), 18, 12).pop()
	for f: float in [1.0, -1.0]:
		k.paint(Color.WHITE, 0.3, 0.4).push(Vector3(0, 2.9, f * 0.13)).rbox(Vector3(0.08, 0.22, 0.05), 0.02, 1).pop()
		k.push(Vector3(0, 3.08, f * 0.12)).ball(0.05, 7).pop()
	o["shop_info"] = k


# --- Straße: Bank, Laterne, Müllmonster, Blumen ---------------------------------------

static func _street(o: Dictionary) -> void:
	var k := MeshKit.new()
	for i in 4:
		k.paint(TIMBER.lightened(0.10 + 0.05 * (i % 2)), 0.25).push(Vector3(0, 0.43, 0.26 - i * 0.145)).rbox(Vector3(1.5, 0.06, 0.125), 0.025, 1).pop()
	for i in 3:
		k.paint(TIMBER.lightened(0.10 + 0.05 * (i % 2)), 0.25).push(Vector3(0, 0.60 + i * 0.155, -0.31 - i * 0.035), Vector3(-12, 0, 0)).rbox(Vector3(1.5, 0.125, 0.055), 0.025, 1).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("4f7d74"), 0.4)
		k.tube([Vector3(s * 0.62, 0.0, 0.32), Vector3(s * 0.62, 0.2, 0.22), Vector3(s * 0.62, 0.38, 0.26), Vector3(s * 0.62, 0.40, -0.2), Vector3(s * 0.62, 0.66, -0.36), Vector3(s * 0.62, 1.0, -0.45)], 0.04, 7)
		k.tube([Vector3(s * 0.62, 0.0, -0.36), Vector3(s * 0.62, 0.2, -0.26), Vector3(s * 0.62, 0.40, -0.2)], 0.04, 7)
		k.tube([Vector3(s * 0.66, 0.40, 0.24), Vector3(s * 0.68, 0.62, 0.27), Vector3(s * 0.68, 0.66, 0.1), Vector3(s * 0.66, 0.68, -0.35)], 0.032, 7)
	o["deco_bench"] = k

	k = MeshKit.new()
	k.paint(Color("4f7d74"), 0.4).lathe([Vector2(0.24, 0), Vector2(0.24, 0.08), Vector2(0.13, 0.2), Vector2(0.10, 0.5), Vector2(0.13, 0.56), Vector2(0.07, 0.64), Vector2(0.055, 2.05), Vector2(0.10, 2.12), Vector2(0.05, 2.2)], 14)
	k.tube([Vector3(0, 2.1, 0), Vector3(0, 2.52, 0.03), Vector3(0, 2.66, 0.24), Vector3(0, 2.58, 0.44), Vector3(0, 2.48, 0.46)], 0.035, 7)
	k.push(Vector3(0, 2.05, 0.46))
	k.paint(Color("4f7d74"), 0.4).lathe([Vector2(0.02, 0.46), Vector2(0.07, 0.42), Vector2(0.24, 0.33), Vector2(0.24, 0.29), Vector2(0, 0.29)], 10)
	k.lathe([Vector2(0, -0.04), Vector2(0.08, -0.02), Vector2(0.13, 0.03), Vector2(0, 0.03)], 10)
	k.paint(GLOW, 0.6, 1.7).lathe([Vector2(0.12, 0.03), Vector2(0.19, 0.29)], 10)
	k.pop()
	# Blumenampel
	k.paint(Color("4f7d74"), 0.4).rod(Vector3(0, 1.75, 0), Vector3(0, 1.78, -0.36), 0.022, 5)
	k.paint(TIMBER, 0.1).push(Vector3(0, 1.45, -0.36)).sph(Vector3(0.18, 0.13, 0.18), 12, 7).pop()
	for i in 13:
		var a := i * 2.4
		var r := 0.05 + 0.045 * sqrt(i) * 1.2
		k.paint(PINE.lightened(0.05 * (i % 3)), 0.05).push(Vector3(cos(a) * r, 1.55 - r * 0.35, -0.36 + sin(a) * r)).ball(0.075, 6).pop()
		if i % 2:
			k.paint([ROSE, CREAM, LAV][i % 3], 0.2).push(Vector3(cos(a) * (r + 0.03), 1.61 - r * 0.45, -0.36 + sin(a) * (r + 0.03))).ball(0.045, 6).pop()
	o["deco_lamp"] = k

	# Müllmonster: pelzig-rund, freundlich
	k = MeshKit.new()
	var g := Color("6fb79c")
	k.paint(g, 0.2).lathe([Vector2(0, 0), Vector2(0.36, 0), Vector2(0.42, 0.06), Vector2(0.47, 0.42), Vector2(0.46, 0.80), Vector2(0.42, 0.86)], 22)
	k.paint(Color("3c2b3a"), 0.1).push(Vector3(0, 0.60, 0.36)).sph(Vector3(0.30, 0.17, 0.13), 16, 9).pop()
	k.paint(Color("e88a86"), 0.3).push(Vector3(0, 0.51, 0.43)).sph(Vector3(0.17, 0.06, 0.06), 12, 7).pop()
	for i in 2:
		k.paint(Color("fffaf0"), 0.4).push(Vector3(-0.13 + i * 0.26, 0.735, 0.465)).rbox(Vector3(0.10, 0.09, 0.04), 0.03, 2).pop()
	k.paint(g.lightened(0.08), 0.2).push(Vector3(0, 0.83, 0)).lathe([Vector2(0.50, 0), Vector2(0.53, 0.05), Vector2(0.40, 0.20), Vector2(0, 0.28)], 22).pop()
	for i in 16:
		var a := TAU * i / 16
		k.paint(g.darkened(0.04 * (i % 2)), 0.1).push(Vector3(cos(a) * 0.44, 0.84, sin(a) * 0.44), Vector3(0, -rad_to_deg(a), 0)).sph(Vector3(0.09, 0.075, 0.10), 7, 5).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(g.lightened(0.08), 0.2).push(Vector3(s * 0.17, 1.10, 0.18)).ball(0.165, 12).pop()
		k.paint(Color.WHITE, 0.3, -0.01).push(Vector3(s * 0.17, 1.115, 0.235)).ball(0.135, 14).pop()
		k.paint(Color("3a6b7a"), 0.6, -0.01).push(Vector3(s * 0.155, 1.105, 0.335)).sph(Vector3(0.062, 0.066, 0.036), 12, 8).pop()
		k.paint(Color("201a28"), 0.8, -0.01).push(Vector3(s * 0.152, 1.105, 0.352)).sph(Vector3(0.036, 0.040, 0.026), 10, 7).pop()
		k.paint(Color.WHITE, 0.3, 0.6).push(Vector3(s * 0.152 + 0.022, 1.13, 0.375)).ball(0.015, 6).pop()
	o["deco_bin"] = k

	# Blumenbeet, rund und üppig
	k = MeshKit.new()
	for i in 14:
		var a := TAU * i / 14
		k.paint(Color("d9cbb4").darkened(0.05 * (i % 3)), 0.1).push(Vector3(cos(a) * 0.86, 0.07, sin(a) * 0.86), Vector3(0, -rad_to_deg(a), 0)).rbox(Vector3(0.18, 0.2, 0.36), 0.06, 2).pop()
	k.paint(Color("7a563c"), 0.05).push(Vector3(0, 0.05, 0)).lathe([Vector2(0.84, 0.03), Vector2(0.5, 0.12), Vector2(0, 0.16)], 20).pop()
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var cs := [ROSE, CREAM, HONEY, LAV, PEACH]
	for i in 26:
		var a := i * 2.399
		var r := 0.76 * sqrt((i + 0.5) / 26.0)
		var p := Vector3(cos(a) * r, 0.14, sin(a) * r)
		var h := lerpf(0.42, 0.16, r / 0.76) + rng.randf() * 0.1
		k.paint(PINE.lightened(rng.randf() * 0.12), 0.05).push(p + Vector3(0, h * 0.35, 0)).sph(Vector3(0.13, h * 0.5, 0.13), 6, 4).pop()
		var c: Color = cs[int(r * 3.2 + (i % 2)) % 5]
		k.push(p + Vector3(0, h + 0.06, 0), Vector3(sin(a) * 25, 0, -cos(a) * 25))
		for j in 5:
			var b := TAU * j / 5
			k.paint(c, 0.2).push(Vector3(cos(b) * 0.07, 0, sin(b) * 0.07)).sph(Vector3(0.062, 0.03, 0.062), 5, 2).pop()
		k.paint(HONEY if c != HONEY else TIMBER, 0.2).push(Vector3(0, 0.025, 0)).ball(0.04, 6).pop()
		k.pop()
	o["deco_flowers"] = k


# --- Figuren -------------------------------------------------------------------------
# part.y: 0 Shirt, 1 Haut, 2 Hose, 3 dunkel, 4 weiß, 5 Wangen, 6 Vertexfarbe, 7 Mund, 8 Iris, 9 Zunge, 10 Kragen, 11 Wade, 12 Schuh
# UV.x = 0.9 heißt: gehört zum Auge und blinzelt mit. UV.y im Mund: 1 = Unterlippe, geht beim Lachen auf.

static func _face_z(x: float, y: float) -> float:
	var h := 0.226 * sqrt(maxf(0.0, 1.0 - pow(x / 0.246, 2) - pow((y - 0.82) / 0.232, 2)))
	var q := 0.0101 - pow(absf(x) - 0.098, 2) - pow(y - 0.765, 2)
	return maxf(h, 0.118 + sqrt(maxf(0.0, q)))


static func body(k: MeshKit, mascot := false) -> void:
	k.gloss = 0.25
	for s in 2:
		var sg := -1.0 + s * 2.0
		var x := sg * 0.10
		k.part = Vector2(1 + s, 2)
		k.push(Vector3(x, 0, 0)).tube([Vector3(0, 0.36, 0), Vector3(0, 0.215, 0)], [0.105, 0.102], 7, false).pop()
		k.part = Vector2(1 + s, 11)
		k.push(Vector3(x, 0, 0)).tube([Vector3(0, 0.235, 0), Vector3(0, 0.16, 0), Vector3(0, 0.08, 0)], [0.078, 0.072, 0.062], 6, false).pop()
		k.part = Vector2(1 + s, 12)
		k.push(Vector3(x, 0.055, 0.03)).sph(Vector3(0.082, 0.062, 0.128), 8, 5).pop()
		k.part = Vector2(1 + s, 4)
		k.push(Vector3(x, 0.0, 0.03), Vector3.ZERO, Vector3(1, 1, 1.52)).cyl(0.084, 0.032, 0.0, 8).pop()
	k.part = Vector2(0, 0)
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.84))
	k.lathe([Vector2(0, 0.33), Vector2(0.205, 0.325), Vector2(0.212, 0.35), Vector2(0.200, 0.45), Vector2(0.182, 0.56), Vector2(0.135, 0.635), Vector2(0.07, 0.665)], 12)
	k.part = Vector2(0, 2)
	k.push(Vector3(0, 0.335, 0)).sph(Vector3(0.196, 0.09, 0.196), 10, 4).pop()
	k.part = Vector2(0, 10)
	k.push(Vector3(0, 0.655, 0)).torus(0.088, 0.024, 10, 4).pop()
	k.pop()
	for s in 2:
		var sg := -1.0 + s * 2.0
		k.part = Vector2(3 + s, 0)
		k.tube([Vector3(sg * 0.155, 0.575, 0), Vector3(sg * 0.20, 0.53, 0.0), Vector3(sg * 0.245, 0.465, 0.0)], [0.07, 0.074, 0.076], 7, false)
		k.part = Vector2(3 + s, 1 if not mascot else 0)
		k.tube([Vector3(sg * 0.235, 0.475, 0), Vector3(sg * 0.275, 0.385, 0.012)], [0.046, 0.042], 5, false)
		k.push(Vector3(sg * 0.288, 0.345, 0.018)).sph(Vector3(0.05, 0.06, 0.05), 7, 4).pop()
		k.push(Vector3(sg * 0.262, 0.355, 0.056)).sph(Vector3.ONE * 0.024, 5, 3).pop()
	k.part = Vector2(5, 1 if not mascot else 0)
	k.push(Vector3(0, 0.82, 0)).sph(Vector3(0.246, 0.232, 0.226), 16, 11).pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.098, 0.765, 0.118)).sph(Vector3.ONE * 0.1005, 9, 6).pop()
	if not mascot:
		k.push(Vector3(0, 0.63, 0)).cyl(0.07, 0.08, 0.0, 6).pop()
		k.push(Vector3(0, 0.79, 0.226)).sph(Vector3(0.034, 0.030, 0.030), 7, 4).pop()
		for s: float in [-1.0, 1.0]:
			k.push(Vector3(s * 0.244, 0.81, -0.005)).sph(Vector3(0.03, 0.052, 0.042), 6, 4).pop()
	for s: float in [-1.0, 1.0]:
		k.gloss = 0.9
		k.part = Vector2(5, 4)
		k.push(Vector3(s * 0.092, 0.852, 0.183), Vector3(0, s * 14, 0)).sph(Vector3(0.056, 0.069, 0.034), 10, 6).pop()
		k.part = Vector2(5, 8)
		k.push(Vector3(s * 0.086, 0.848, 0.206), Vector3(0, s * 12, 0)).sph(Vector3(0.037, 0.047, 0.018), 8, 5).pop()
		k.part = Vector2(5, 3)
		k.push(Vector3(s * 0.085, 0.848, 0.214), Vector3(0, s * 12, 0)).sph(Vector3(0.022, 0.030, 0.014), 7, 4).pop()
		k.part = Vector2(5, 4)
		k.push(Vector3(s * 0.085 + 0.014, 0.870, 0.226)).sph(Vector3.ONE * 0.0125, 5, 3).pop()
		k.gloss = 0.25
		k.part = Vector2(5, 5)
		k.push(Vector3(s * 0.142, 0.778, 0.196), Vector3(0, s * 32, 0)).sph(Vector3(0.036, 0.022, 0.012), 6, 4).pop()
	# Mund
	k.part = Vector2(5, 7)
	k.gloss = 0.25
	var first := k.v.size()
	var cols := 9
	for row in 3:
		for i in cols:
			var u := float(i) / (cols - 1) * 2.0 - 1.0
			var x := u * 0.070
			var y := 0.744 - row * 0.5 * 0.013 * (1.0 - u * u)
			k.glow = row * 0.5 * (1.0 - u * u)
			k._vert(Vector3(x, y, _face_z(x, y) + 0.006), Vector3(0, 0, 1))
	k._grid(first, cols, 3)
	k.glow = 0.0


## Dieselbe Figur für die Ferne: ein Viertel der Dreiecke, Augen und Mund bleiben erkennbar.
static func body_far(k: MeshKit) -> void:
	for s in 2:
		var sg := -1.0 + s * 2.0
		k.part = Vector2(1 + s, 2)
		k.push(Vector3(sg * 0.10, 0, 0)).tube([Vector3(0, 0.36, 0), Vector3(0, 0.21, 0)], [0.105, 0.10], 5, false).pop()
		k.part = Vector2(1 + s, 11)
		k.push(Vector3(sg * 0.10, 0, 0)).tube([Vector3(0, 0.22, 0), Vector3(0, 0.08, 0)], [0.076, 0.064], 5, false).pop()
		k.part = Vector2(1 + s, 12)
		k.push(Vector3(sg * 0.10, 0.052, 0.03)).sph(Vector3(0.084, 0.062, 0.128), 6, 4).pop()
		k.part = Vector2(3 + s, 0)
		k.tube([Vector3(sg * 0.155, 0.575, 0), Vector3(sg * 0.245, 0.465, 0.0)], [0.07, 0.074], 5, false)
		k.part = Vector2(3 + s, 1)
		k.tube([Vector3(sg * 0.235, 0.475, 0), Vector3(sg * 0.288, 0.335, 0.016)], [0.046, 0.05], 4, false)
	k.part = Vector2(0, 0)
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.84)).lathe([Vector2(0.205, 0.325), Vector2(0.200, 0.45), Vector2(0.182, 0.56), Vector2(0.07, 0.665)], 9).pop()
	k.part = Vector2(5, 1)
	k.push(Vector3(0, 0.815, 0)).sph(Vector3(0.246, 0.236, 0.228), 11, 8).pop()
	k.push(Vector3(0, 0.79, 0.226)).sph(Vector3(0.034, 0.030, 0.030), 5, 3).pop()
	for s: float in [-1.0, 1.0]:
		k.gloss = 0.9
		k.part = Vector2(5, 4)
		k.push(Vector3(s * 0.092, 0.852, 0.186)).sph(Vector3(0.056, 0.069, 0.034), 6, 5).pop()
		k.part = Vector2(5, 8)
		k.push(Vector3(s * 0.086, 0.848, 0.208)).sph(Vector3(0.036, 0.046, 0.018), 6, 4).pop()
		k.gloss = 0.25
	k.part = Vector2(5, 7)
	k.push(Vector3(0, 0.735, 0.212)).sph(Vector3(0.052, 0.014, 0.014), 6, 3).pop()


static func _lock(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, r: float) -> void:
	k.tube([a, a.lerp(b, 0.55), b, b.lerp(c, 0.6), c], [r * 0.7, r, r * 0.92, r * 0.6, r * 0.12], 5, false)


## Vier Frisuren aus dicken Strähnen, dazu Augenbrauen in Haarfarbe.
static func hair(k: MeshKit, h: int) -> void:
	k.part = Vector2(5, 0)
	for s: float in [-1.0, 1.0]:
		k.tube([Vector3(s * 0.050, 0.958, 0.196), Vector3(s * 0.098, 0.962, 0.186), Vector3(s * 0.148, 0.934, 0.166)], [0.008, 0.012, 0.006], 4, false)
	k.push(Vector3(0, 0.868, -0.036)).sph(Vector3(0.262, 0.212, 0.226), 13, 7).pop()
	match h:
		0:
			for i in 7:
				var u := (i - 3) / 3.0
				_lock(k, Vector3(u * 0.10, 1.045, 0.02), Vector3(u * 0.19 + 0.03, 1.03 - absf(u) * 0.05, 0.17 - absf(u) * 0.06), Vector3(u * 0.23 + 0.05, 0.955 - absf(u) * 0.05, 0.215 - absf(u) * 0.09), 0.062)
			for i in 4:
				var a := -0.9 + i * 0.6
				_lock(k, Vector3(sin(a) * 0.08, 1.05, -0.05), Vector3(sin(a) * 0.12, 1.12, -0.03), Vector3(sin(a) * 0.16 + 0.04, 1.135, 0.06), 0.05)
		1:
			k.push(Vector3(0, 0.79, -0.075)).sph(Vector3(0.272, 0.25, 0.19), 11, 6).pop()
			for s: float in [-1.0, 1.0]:
				_lock(k, Vector3(s * 0.04, 1.06, 0.02), Vector3(s * 0.23, 0.96, 0.10), Vector3(s * 0.262, 0.70, 0.07), 0.072)
				_lock(k, Vector3(s * 0.02, 1.055, 0.03), Vector3(s * 0.13, 1.02, 0.17), Vector3(s * 0.22, 0.90, 0.145), 0.064)
			for i in 7:
				var a := PI + (i - 3) * 0.42
				_lock(k, Vector3(sin(a) * 0.20, 0.82, cos(a) * 0.20), Vector3(sin(a) * 0.25, 0.68, cos(a) * 0.23), Vector3(sin(a) * 0.29, 0.585, cos(a) * 0.27), 0.066)
		2:
			for s: float in [-1.0, 1.0]:
				k.push(Vector3(s * 0.275, 0.955, -0.05)).sph(Vector3.ONE * 0.05, 7, 4).pop()
				_lock(k, Vector3(s * 0.27, 0.97, -0.05), Vector3(s * 0.38, 0.93, -0.04), Vector3(s * 0.37, 0.68, 0.0), 0.095)
				_lock(k, Vector3(s * 0.02, 1.055, 0.03), Vector3(s * 0.13, 1.03, 0.17), Vector3(s * 0.235, 0.92, 0.12), 0.064)
		3:
			k.push(Vector3(0, 0.945, -0.005)).sph(Vector3(0.268, 0.172, 0.248), 16, 8).pop()
			k.push(Vector3(0, 0.968, 0.225), Vector3(4, 0, 0)).sph(Vector3(0.18, 0.024, 0.15), 10, 4).pop()
			k.push(Vector3(0, 1.11, 0)).sph(Vector3.ONE * 0.035, 6, 4).pop()
