class_name ModelsLaub
extends RefCounted
## Bäume der neuen Grafik: Laubkronen aus Büscheln (shaders/laub.gdshader), Tannen aus hängenden Sternkränzen.
## Backen: tools/laub.gd

const LOW := Color("4a8a4c")
const HIGH := Color("abd062")


static func add(o: Dictionary) -> void:
	o["world_tree"] = _tree([[Vector3(0, 1.74, 0), 0.80], [Vector3(0.50, 1.46, 0.2), 0.54], [Vector3(-0.42, 1.58, -0.25), 0.54], [Vector3(-0.05, 2.30, 0), 0.56]], 1.1, 62, 0.78, 7, 6)
	var k := _tree([[Vector3(0, 1.75, 0), 0.72], [Vector3(0.48, 1.52, 0.22), 0.52], [Vector3(-0.50, 1.58, 0.08), 0.50], [Vector3(0.05, 1.5, -0.45), 0.50], [Vector3(0.12, 2.24, -0.02), 0.54]], 1.15, 104, 0.62, 10, 9)
	for i in 8:
		var a := i * 2.4 + 0.3
		k.paint(Color("e2473f"), 0.75).push(Vector3(cos(a) * 0.92, 1.35 + (i % 4) * 0.24, sin(a) * 0.90)).ball(0.09, 9).pop()
	o["deco_tree"] = k
	o["world_pine"] = _fir(5, 8, 1)
	o["deco_pine"] = _fir(6, 11, 2)


static func _tree(blobs: Array, h: float, cards: int, size: float, segs: int, sides: int) -> MeshKit:
	var k := MeshKit.new()
	k.paint(Color("9c7a5c"), 0.1)
	k.tube([Vector3(0, -0.06, 0), Vector3(0.01, 0.14, 0), Vector3(0.03, h * 0.5, 0.02), Vector3(0.05, h, 0)], [0.31, 0.19, 0.14, 0.11], sides, false)
	for i in 4:
		var a := i * 1.7 + 0.4
		k.tube([Vector3(cos(a) * 0.15, 0.12, sin(a) * 0.15), Vector3(cos(a) * 0.40, -0.03, sin(a) * 0.40)], [0.09, 0.035], 5, false)
	k.tube([Vector3(0.03, h * 0.7, 0), Vector3(0.28, h, 0.10), Vector3(0.45, h + 0.3, 0.2)], [0.08, 0.06, 0.04], 5, false)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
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
		return LOW.lerp(HIGH, clampf(pow(clampf((p.y - y0) / (y1 - y0), 0.0, 1.0), 1.1) + more, 0.0, 1.0))
	for e: Array in blobs:           # dunkler Kern, damit man nicht hindurchsieht
		var first := k.v.size()
		var rings := maxi(4, segs * 2 / 3)
		for y in rings + 1:
			var a := PI * y / rings
			for x in segs + 1:
				var w := TAU * x / segs
				var d := Vector3(sin(a) * cos(w), cos(a), sin(a) * sin(w))
				var p: Vector3 = e[0] + d * float(e[1]) * 0.80
				k.paint(tint.call(p, -0.25).darkened(0.12), 0.02)
				k.col.a = 0.62
				k._vert(p, (d + (p - mid).normalized() * 0.6).normalized())
		k._grid(first, segs + 1, rings + 1)
	for e: Array in blobs:
		var c: Vector3 = e[0]
		var r: float = e[1]
		var n := int(cards * r * r / area)
		for i in n:
			var y := 1.0 - (i + 0.5) / n * 1.86
			var a := i * 2.399963 + rng.randf() * 0.5
			var s := sqrt(maxf(0.0, 1.0 - y * y))
			var d := Vector3(cos(a) * s, y, sin(a) * s)
			var p := c + d * r * 0.84
			if blobs.any(func(f: Array) -> bool: return f != e and (p - f[0]).length() < f[1] * 0.66):
				continue
			k.paint(tint.call(p, rng.randf_range(-0.14, 0.14)), 0.30)
			k.col.a = clampf(0.86 + 0.16 * d.y, 0.70, 1.0)
			var out := (d + Vector3(rng.randf_range(-0.35, 0.35), rng.randf_range(-0.1, 0.5), rng.randf_range(-0.35, 0.35))).normalized()
			var t := Basis(out, rng.randf() * TAU) * out.cross(Vector3.UP if absf(out.y) < 0.9 else Vector3.RIGHT).normalized()
			var u := out.cross(t).normalized()
			var z := size * rng.randf_range(0.85, 1.2) * (0.6 + 0.4 * r / 0.8) * 0.5
			var soft := (d * 0.8 + (p - mid).normalized() * 0.8 + Vector3.UP * 0.15).normalized()
			var first := k.v.size()
			for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				k.part = Vector2(0.004, 0.004) + (q * 0.5 + Vector2(0.5, 0.5)) * 0.992
				var at := p + (t * q.x + u * q.y) * z
				k._vert(at, (soft + (at - p).normalized() * 0.35).normalized())
			k.part = Vector2.ZERO
			k.idx.append_array([first, first + 1, first + 2, first, first + 2, first + 3])
	return k


## Tanne: jede Etage ein Stern aus hängenden Zweigen, innen dunkel, an den Spitzen hell.
static func _fir(tiers: int, points: int, fine: int) -> MeshKit:
	var k := MeshKit.new()
	k.paint(Color("94745a"), 0.1).tube([Vector3(0, -0.06, 0), Vector3(0, 0.6, 0)], [0.19, 0.12], 6 + fine * 2, false)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in tiers:
		var u := float(i) / (tiers - 1)
		var r := lerpf(0.98, 0.34, pow(u, 0.92))
		var y := lerpf(0.36, 2.12, u)
		var h := lerpf(0.80, 0.86, u)
		var n := points - int(u * points * 0.34)
		var inner := Color("3a7a55").lerp(Color("57995a"), u * 0.7)
		var tip := Color("8ecb66").lerp(Color("c2e07a"), u * 0.8)
		var spin := rng.randf() * TAU
		# Ringe von innen nach außen: Spitze, Mitte, Saum; der Saum springt zwischen Zweigspitze und Kerbe
		var rows := [[0.05, h, 0.0], [0.42, h * 0.46, 0.35], [0.78, h * 0.12, 0.7], [1.0, -0.10, 1.0]]
		var first := k.v.size()
		for w: Array in rows:
			for j in n * 2 + 1:
				var out := j % 2 == 0
				var a := spin + PI * j / n
				var wob := 1.0 + 0.10 * sin(j * 2.7 + i * 1.9)
				var rr := r * float(w[0]) * (wob if out else lerpf(1.0, 0.70, w[2]))
				var yy: float = y + float(w[1]) + (0.0 if out else 0.13 * float(w[2]) * (0.6 + 0.4 * r)) - (0.05 * float(w[2]) if out else 0.0)
				var d := Vector3(cos(a), 0, sin(a))
				k.paint(inner.lerp(tip, pow(float(w[2]), 1.4) * (1.0 if out else 0.45)), 0.18)
				k.col.a = lerpf(0.70, 1.0, float(w[2])) if out else lerpf(0.66, 0.74, float(w[2]))
				k._vert(d * rr + Vector3(0, yy, 0), (d + Vector3.UP * lerpf(0.55, 0.95, float(w[2])) + (Vector3.ZERO if out else Vector3.UP * 0.2)).normalized())
		k._grid(first, n * 2 + 1, rows.size())
		k.paint(Color("275a42"), 0.05).push(Vector3(0, y + 0.04, 0)).lathe([Vector2(0, 0.06), Vector2(r * 0.74, 0.0)], n).pop()      # Unterseite
	k.paint(Color("b4d874"), 0.2).push(Vector3(0, 2.94, 0)).lathe([Vector2(0.05, 0.0), Vector2(0.03, 0.10), Vector2(0, 0.16)], 6).pop()
	return k
