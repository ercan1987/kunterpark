class_name DressXmas
extends RefCounted
## Das Weihnachtskleid: Lebkuchenwände mit Zuckerguss, rot-weiße Zuckerstangen als Pfosten, Tannengirlanden, Kugeln und Lichterketten.
## Aufbau wie die anderen Kleider, Figuren aus xmas_kit.gd.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const K := preload("res://scripts/gfx/spuk_kit.gd")
const X := preload("res://scripts/gfx/xmas_kit.gd")
const W := preload("res://scripts/gfx/models_wild.gd")
const WOOD := Color("d9975a")
const WOOD2 := Color("b87642")
const WOOD3 := Color("ecc08a")
const DARK := Color("8a5a3c")
const STONE := Color("d8c6bc")
const FLOOR := Color("f0dcc8")
const CREAM := Color("fff6e8")
const GLOW := Color("ffe08a")


static func wants(n: String) -> bool:
	return DressSpuk.wants(n)


static func add(o: Dictionary) -> void:
	_food(o)
	_crew(o)
	_hotels(o)
	_service(o)
	_toilet(o)
	_gate(o)
	_desk(o)
	_street(o)
	_rides(o)
	_tint(o)


# --- Bausteine -----------------------------------------------------------------------------------------------------

## Lebkuchenplatte mit Zuckergussrand und bunten Drops, Mitte unten bei p
static func wall(k: MeshKit, p: Vector3, w: float, h: float, d: float, _size := 0.30, c := WOOD) -> void:
	k.paint(c, 0.12).push(p + Vector3(0, h * 0.5, 0)).rbox(Vector3(w, h, d), minf(0.05, d * 0.3), 2).pop()
	var r := clampf(h * 0.035, 0.018, 0.055)
	for z: float in [-d * 0.5, d * 0.5]:
		var pts := [p + Vector3(-w * 0.5 + r * 1.4, h - r * 1.5, z)]
		var n := maxi(3, roundi(w / (r * 7.0)))
		for i in n + 1:
			pts.push_back(p + Vector3(lerpf(-w * 0.5 + r * 1.4, w * 0.5 - r * 1.4, float(i) / n), h - r * (1.3 + 1.6 * (i % 2)), z))
		k.paint(X.ICING, 0.35).tube(pts, r, 6)
		var m := maxi(2, int(w / 0.42))
		for i in m:
			X.ell(k, p + Vector3(w * ((i + 0.5) / m - 0.5), h * 0.45, z), Vector3(r * 1.5, r * 1.5, r * 0.8), X.COATS[(i * 2 + int(z > 0.0)) % 7], Vector3.ZERO, 8, 0.7)


## Zuckerstange als Pfosten oder Balken
static func beam(k: MeshKit, a: Vector3, b: Vector3, r: float, c := X.RED) -> void:
	X.striped(k, [a, a.lerp(b, 0.5), b], r, c, X.ICING, clampi(int(a.distance_to(b) / (r * 3.2)) | 1, 3, 13), 8)


static func bulbs(k: MeshKit, a: Vector3, b: Vector3, sag: float, n := 9) -> void:
	var pts := []
	for i in n + 1:
		var t := float(i) / n
		pts.push_back(a.lerp(b, t) - Vector3(0, sin(t * PI) * sag, 0))
	k.paint(X.PINE, 0.1).tube(pts, 0.026, 5)
	for i in range(1, n):
		k.paint([X.RED, X.GOLD, X.GREEN, X.BLUE][i % 4].lightened(0.12), 0.5, 0.95).push((pts[i] as Vector3) - Vector3(0, 0.065, 0)).sph(Vector3(0.055, 0.080, 0.055), 7, 5).pop()


## Tannengirlande mit Kugeln
static func garland(k: MeshKit, a: Vector3, b: Vector3, sag: float, r := 0.07) -> void:
	var n := maxi(5, int(a.distance_to(b) / (r * 2.2)))
	for i in n + 1:
		var t := float(i) / n
		var p := a.lerp(b, t) - Vector3(0, sin(t * PI) * sag, 0)
		X.ell(k, p, Vector3(r * 1.35, r, r), [X.PINE, X.PINE2, X.GREEN][i % 3], Vector3(0, i * 40, 18 * sin(i * 2.0)), 7, 0.12)
		if i % 3 == 1:
			X.bauble(k, p + Vector3(0, -r * 1.2, r * 0.6), r * 0.62, [X.RED, X.GOLD][i / 3 % 2], 7)


## Hängelaterne: leuchtender Stern in einer Kugel
static func lantern(k: MeshKit, p: Vector3, s: float, kind := 1) -> void:
	k.paint(DARK, 0.2).rod(p + Vector3(0, 0.13, 0) * s, p + Vector3(0, 0.36, 0) * s, 0.012 * s, 4)
	if kind == 1:
		k.paint(GLOW, 0.5, 1.2).push(p).ball(0.13 * s, 12).pop()
		for q in 3:
			k.paint(X.RED, 0.4).push(p, Vector3(90, q * 60, 0)).torus(0.133 * s, 0.013 * s, 16, 4).pop()
		k.paint(X.GOLD, 0.8).push(p + Vector3(0, 0.125 * s, 0)).cyl(0.045 * s, 0.05 * s, 0.0, 7).pop()
	else:
		X.star(k, p, 0.19 * s)


static func candles(k: MeshKit, p: Vector3, s: float) -> void:          ## Adventsgesteck
	for i in 9:
		var a := TAU * i / 9.0
		X.ell(k, p + Vector3(cos(a) * 0.26, 0.07, sin(a) * 0.26) * s, Vector3(0.13, 0.09, 0.10) * s, [X.PINE, X.PINE2][i % 2], Vector3(0, -rad_to_deg(a), 0), 7, 0.12)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		K.candle(k, p + Vector3(cos(a) * 0.17, 0.06, sin(a) * 0.17) * s, [0.52, 0.42, 0.34, 0.46][i] * s, 0.062 * s, [X.RED, CREAM, X.RED, CREAM][i])
	X.bauble(k, p + Vector3(0.28, 0.13, 0.12) * s, 0.06 * s, X.GOLD, 8)


static func grass(k: MeshKit, p: Vector3, s: float) -> void:             ## Tannenspitzen
	for i in 7:
		W.leaf(k, p, i * 2.4, s * (0.50 + 0.1 * (i % 3)), s * 0.075, s * 0.52, s * 0.28, X.PINE.darkened(0.1), [X.PINE2, Color("dff2e2")][i % 2], 3)


static func _arch(w: float, h: float) -> PackedVector2Array:
	return DressSnow._arch(w, h)


static func doorway(k: MeshKit, p: Vector3, c: Color, s := 1.0) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(X.ICING, 0.3).prism(_arch(1.22, 2.04), 0.14)
	k.paint(c, 0.3).push(Vector3(0, 0, 0.06)).prism(_arch(0.94, 1.80), 0.14).pop()
	for x: float in [-0.24, 0.0, 0.24]:
		k.paint(c.darkened(0.18), 0.1).push(Vector3(x, 0.72, 0.135)).rbox(Vector3(0.025, 1.4, 0.02), 0.005, 1).pop()
	k.paint(X.GOLD, 0.8).push(Vector3(0.32, 0.82, 0.18)).ball(0.055, 9).pop()
	X.wreath(k, Vector3(0, 1.32, 0.16), 0.27)
	k.pop()


static func window(k: MeshKit, p: Vector3, yaw := 0.0, s := 1.0, tilt := 0.0) -> void:
	k.push(p, Vector3(0, yaw, tilt), Vector3.ONE * s)
	k.paint(X.ICING, 0.3).prism(_arch(0.82, 1.00), 0.10)
	k.paint(GLOW, 0.4, 1.0).push(Vector3(0, 0.06, 0.03)).prism(_arch(0.62, 0.82), 0.10).pop()
	k.paint(X.ICING, 0.3).push(Vector3(0, 0.46, 0.09)).rbox(Vector3(0.055, 0.80, 0.03), 0.01, 1).pop().push(Vector3(0, 0.42, 0.09)).rbox(Vector3(0.62, 0.05, 0.03), 0.01, 1).pop()
	for i in 5:                                 # Fensterbank voller Zuckerguss
		X.ell(k, Vector3(-0.36 + i * 0.18, -0.02 - 0.02 * (i % 2), 0.10), Vector3(0.12, 0.07 + 0.03 * (i % 2), 0.09), X.ICING, Vector3.ZERO, 8, 0.3)
	k.pop()


## Dach aus Streifen mit dickem Zuckergussrand vorn
static func patch_roof(k: MeshKit, p: Vector3, w: float, d: float, c: Color, c2: Color, sag := 0.16) -> void:
	k.push(p)
	for side in 2:
		var first := k.v.size()
		for j in 8:
			var v := j / 7.0
			for i in 25:
				var u := i / 24.0
				var y := sag * cos((u - 0.5) * PI) - sag * 0.4 - 0.10 * v - 0.26 * pow(maxf(0.0, (v - 0.76) / 0.24), 1.4)
				k.paint((c if int(u * 7.999) % 2 == 0 else c2).darkened(0.14 * side), 0.35)
				k._vert(Vector3((u - 0.5) * w, y - side * 0.035, (v - 0.5) * d), Vector3(0, 1.0 if side == 0 else -1.0, 0.3 if j > 5 else 0.0))
		k._grid(first, 25, 8)
	var n := int(w / 0.17)
	for i in n + 1:                             # Zuckergussnasen
		var u := float(i) / n
		var y := sag * cos((u - 0.5) * PI) - sag * 0.4 - 0.36
		X.ell(k, Vector3((u - 0.5) * w, y - 0.02 * (i % 3), d * 0.5), Vector3(0.115, 0.075 + 0.045 * absf(sin(i * 1.9)), 0.085), X.ICING, Vector3.ZERO, 8, 0.35)
	k.pop()


static func cap(k: MeshKit, c: Color, r: float) -> void:
	X.cap(k, Vector3(0, r * 0.50, -r * 0.05), r * 0.92, c, Vector3(-9, 0, -4))


# --- Buden: wird von ModelsFilm gerufen ----------------------------------------------------------------------------

static func counter(k: MeshKit, c1: Color, _c2: Color) -> void:
	k.paint(FLOOR, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.94, 0.1, 1.94), 0.04).pop()
	k.paint(WOOD2, 0.05).push(Vector3(0, 0.46, -0.08)).rbox(Vector3(1.44, 0.74, 1.22), 0.04, 1).pop()
	wall(k, Vector3(0, 0.08, 0.60), 1.72, 0.80, 0.20)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.76, 0.08, -0.08), Vector3(0, 90, 0))
		wall(k, Vector3.ZERO, 1.30, 0.80, 0.18)
		k.pop()
	k.paint(WOOD3, 0.2).push(Vector3(0, 0.885, 0.32)).rbox(Vector3(1.92, 0.13, 0.94), 0.05, 2).pop()
	k.paint(jolly(c1), 0.12).push(Vector3(0, 0.945, 0.36)).rbox(Vector3(0.98, 0.045, 0.92), 0.015, 1).pop()
	for i in 6:
		X.ell(k, Vector3(-0.42 + i * 0.168, 0.90 - 0.03 * (i % 2), 0.80), Vector3(0.10, 0.09 + 0.04 * (i % 2), 0.04), X.ICING, Vector3.ZERO, 8, 0.3)
	garland(k, Vector3(-0.86, 0.84, 0.76), Vector3(0.86, 0.84, 0.76), 0.24, 0.055)
	X.gift(k, Vector3(0.70, 0.95, 0.58), Vector3(0.24, 0.20, 0.24), X.GREEN if jolly(c1) == X.RED else X.RED, X.GOLD, 18.0)
	for s: float in [-1.0, 1.0]:
		X.gumdrop(k, Vector3(s * 0.84, 0.09, 0.86), 0.10, X.COATS[2 + int(s)], 9)


static func awning(k: MeshKit, y: float, c1: Color, c2: Color) -> void:
	for x: float in [-0.84, 0.84]:
		for z: float in [-0.76, 0.76]:
			beam(k, Vector3(x, 0.10, z), Vector3(x, y + 0.02 + (0.16 if z < 0 else 0.0), z), 0.058, X.RED if z > 0.0 else X.GREEN)
	for z: float in [-0.80, 0.80]:
		k.paint(WOOD2, 0.1).push(Vector3(0, y + (0.17 if z < 0 else 0.02), z)).rbox(Vector3(2.0, 0.10, 0.10), 0.03, 1).pop()
	var a := jolly(c1)
	patch_roof(k, Vector3(0, y + 0.34, 0.05), 2.16, 2.18, a, CREAM if jolly(c2) == a or a == X.RED else jolly(c2))
	for x: float in [-0.92, 0.92]:
		lantern(k, Vector3(x, y - 0.40, 0.96), 1.0, 1 if x < 0.0 else 2)
	bulbs(k, Vector3(-0.92, y + 0.0, 1.02), Vector3(0.92, y + 0.0, 1.02), 0.20, 8)


static func booth(k: MeshKit, c1: Color, c2: Color) -> void:
	var a := jolly(c1)
	var b := CREAM if jolly(c2) == a or a == X.RED else jolly(c2)
	k.paint(FLOOR, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.9, 0.1, 3.9), 0.05).pop()
	wall(k, Vector3(0, 0.1, -1.68), 5.4, 2.6, 0.26)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 2.68, 0.1, -0.35), Vector3(0, 90, 0))
		wall(k, Vector3.ZERO, 2.7, 2.6, 0.26)
		k.pop()
		beam(k, Vector3(s * 2.70, 0.1, 1.18), Vector3(s * 2.70, 2.85, 1.18), 0.13, X.RED if s < 0.0 else X.GREEN)
		X.gumdrop(k, Vector3(s * 2.70, 2.86, 1.16), 0.26, X.GOLD)
	wall(k, Vector3(0, 0.1, 0.98), 5.2, 0.82, 0.24)
	k.paint(WOOD3, 0.2).push(Vector3(0, 0.95, 0.95)).rbox(Vector3(5.6, 0.14, 0.56), 0.05, 2).pop()
	garland(k, Vector3(-2.5, 0.92, 1.24), Vector3(0, 0.92, 1.24), 0.30, 0.09)
	garland(k, Vector3(0, 0.92, 1.24), Vector3(2.5, 0.92, 1.24), 0.30, 0.09)
	k.paint(WOOD2, 0.1).push(Vector3(0, 2.72, 1.16)).rbox(Vector3(6.0, 0.20, 0.20), 0.06, 1).pop()
	patch_roof(k, Vector3(0, 3.14, -0.25), 6.0, 3.6, a, b, 0.26)
	var roof := func(x: float, z: float) -> float:
		var v := (z + 0.25) / 3.6 + 0.5
		return 3.10 + 0.26 * cos(x / 6.0 * PI) - 0.104 - 0.10 * v - 0.26 * pow(maxf(0.0, (v - 0.76) / 0.24), 1.4)
	ModelsMore.seal(k, roof, 2.7, 2.68, -1.68, 1.05, WOOD2, WOOD2)
	bulbs(k, Vector3(-2.6, 2.60, 1.36), Vector3(2.6, 2.60, 1.36), 0.38, 16)
	X.wreath(k, Vector3(0, 2.62, 1.32), 0.36)
	for s: float in [-1.0, 1.0]:
		X.gift(k, Vector3(s * 2.55, 0.1, 1.66), Vector3(0.48, 0.42, 0.44), X.RED if s > 0.0 else X.BLUE, X.GOLD, s * 14.0)


static func queue(k: MeshKit, w: int, d: int, _c1: Color, _c2: Color) -> void:
	var hw := w * 1.0
	var zf := d * 1.0
	k.paint(FLOOR, 0.1).push(Vector3(0, 0.035, zf - 1.0)).rbox(Vector3(w * 2 - 0.12, 0.07, 1.9), 0.03, 1).pop()
	for i in 4:
		X.pepper(k, Vector3(0.12 * (1 if i % 2 else -1), 0.055, zf - 1.72 + i * 0.48), 0.36, [X.RED, X.GREEN][i % 2], Vector3(0, i * 25, 0), 0.05)
	for s: float in [-1.0, 1.0]:
		var last := Vector3.ZERO
		var n := int((hw - 1.3) / 1.5) + 1
		for i in n + 1:
			var p := Vector3(s * lerpf(1.25, hw - 0.35, float(i) / n), 0.06, zf - 0.62)
			beam(k, p, p + Vector3(0, 0.80, 0), 0.045, [X.RED, X.GREEN][i % 2])
			if i % 2 == 0:
				X.gumdrop(k, p + Vector3(0, 0.78, 0), 0.10, [X.GOLD, X.RED, X.GREEN][i / 2 % 3], 10)
			else:
				lantern(k, p + Vector3(0, 0.94, 0), 0.72, 1)
			if i > 0:
				bulbs(k, last + Vector3.UP * 0.66, p + Vector3.UP * 0.66, 0.16, 6)
			last = p


## Jede Farbe in der Weihnachtspalette
static func jolly(c: Color) -> Color:
	if c.s < 0.14:
		return CREAM
	var h := c.h
	if h < 0.06 or h > 0.94:
		return X.RED
	if h < 0.18:
		return X.GOLD
	if h < 0.46:
		return X.GREEN
	if h < 0.70:
		return X.BLUE
	if h < 0.84:
		return X.GREEN
	return X.RED


# --- Leute ---------------------------------------------------------------------------------------------------------

## Helfer als Wichtel: Zipfelmütze, Zackenkragen, spitze Ohren
static func _crew(o: Dictionary) -> void:
	for e: Array in [["cleaner", X.RED, X.GREEN], ["mechanic", X.GREEN, X.RED], ["guard", X.BLUE, X.RED], ["watch", Color("9a7ad8"), X.GREEN]]:
		var k: MeshKit = o["staff_" + e[0]]
		ModelsFolk.strip(k, Vector2(5, 6))
		if e[0] == "cleaner":
			ModelsFolk.strip(k, Vector2(0, 6))
		var from := k.v.size()
		k.part = Vector2(5, 6)
		k.push(Vector3(0, 0.90, 0))
		cap(k, e[1], 0.252)
		for g: float in [-1.0, 1.0]:
			k.paint(X.SKIN, 0.3).push(Vector3(g * 0.235, -0.03, 0.0), Vector3(0, 0, -g * 68), Vector3(1, 1, 0.45)).lathe([Vector2(0.070, 0), Vector2(0.045, 0.09), Vector2(0, 0.18)], 8).pop()
		k.pop()
		k.part = Vector2(0, 6)
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.90))
		var first := k.v.size()
		for i in 25:                            # Zackenkragen
			var a := TAU * i / 24.0
			for q in 3:
				var y: float = [0.640, 0.575, 0.520 - 0.05 * (i % 2)][q]
				var r: float = [0.145, 0.200, 0.228][q]
				k.paint((e[2] as Color).darkened(0.10 if q == 2 else 0.0), 0.15)
				k._vert(Vector3(sin(a) * r, y, cos(a) * r), Vector3(sin(a), 0.5, cos(a)).normalized())
		k._grid(first, 3, 25)
		k.pop()
		X.bell(k, Vector3(0, 0.560, 0.205), 0.034)
		ModelsFolk.fit(k, from)


# --- Essen und Trinken ----------------------------------------------------------------------------------------------

## Weihnachtsplätzchen: Stern, Tanne oder Herz mit Guss, schaut nach +z, r = halbe Höhe
static func cookie(k: MeshKit, r: float, kind: int, c: Color) -> void:
	var pts := MeshKit.star(5, r, r * 0.60) if kind == 0 else PackedVector2Array([Vector2(0, 1.0), Vector2(0.48, 0.36), Vector2(0.28, 0.36), Vector2(0.72, -0.28), Vector2(0.42, -0.28), Vector2(0.86, -0.82), Vector2(0.20, -0.82), Vector2(0.20, -1.0), Vector2(-0.20, -1.0), Vector2(-0.20, -0.82), Vector2(-0.86, -0.82), Vector2(-0.42, -0.28), Vector2(-0.72, -0.28), Vector2(-0.28, 0.36), Vector2(-0.48, 0.36)])
	if kind != 0:
		for i in pts.size():
			pts[i] *= r
	k.paint(X.GINGER, 0.15).prism(pts, r * 0.34)
	var q := PackedVector2Array()
	for v in pts:
		q.push_back(v * 0.80)
	k.paint(c, 0.5).push(Vector3(0, 0, r * 0.05)).prism(q, r * 0.34).pop()
	for i in 6:
		var a := i * 2.4
		X.ell(k, Vector3(cos(a) * r * 0.10 * i * 0.8, sin(a) * r * 0.10 * i * 0.8, r * 0.225), Vector3(0.075, 0.075, 0.035) * r, X.COATS[(i * 2 + 1) % 7], Vector3.ZERO, 6, 0.8)


## Eis als Tannenbaum in der Waffel
static func tree_ice(k: MeshKit, s: float, n := 3) -> void:
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * s)
	k.paint(Color("e2a55c"), 0.15).lathe([Vector2(0.02, 0), Vector2(0.16, 0.24), Vector2(0.28, 0.46), Vector2(0.30, 0.52), Vector2(0, 0.50)], 16)
	for q in n:
		var r := 0.32 - 0.075 * q
		var y := 0.50 + 0.21 * q
		k.paint([Color("7ccf98"), Color("98dcae"), Color("b8ecc6")][q % 3], 0.35).push(Vector3(0, y, 0)).lathe([Vector2(r, 0), Vector2(r * 1.02, 0.05), Vector2(r * 0.52, 0.25), Vector2(0, 0.30)], 13).pop()
		for i in 5:
			var a := TAU * i / 5.0 + q
			X.ell(k, Vector3(cos(a) * r * 0.92, y + 0.05, sin(a) * r * 0.92), Vector3.ONE * 0.042, X.COATS[(i + q) % 5], Vector3.ZERO, 7, 0.8)
	X.star(k, Vector3(0, 0.56 + 0.25 * n, 0), 0.12)
	k.pop()


static func _food(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Kinderpunsch im dicken Becher
	ModelsMore._stand(k, M.LILAC, M.SUN, M.LILAC)
	k.push(Vector3(0, 2.32, 0))
	X.mug(k, Vector3.ZERO, 0.56, X.GREEN, 0.95)
	X.striped(k, [Vector3(0.1, 0.7, 0), Vector3(0.25, 1.15, 0), Vector3(0.42, 1.55, 0)], 0.055, X.RED, X.ICING, 7)
	k.pop()
	o["shop_drink"] = k
	k = MeshKit.new()                      # Tannenbaumeis
	ModelsMore._stand(k, M.MINT, M.CREAM, M.MINT)
	k.push(Vector3(0, 2.20, 0))
	tree_ice(k, 1.60)
	k.pop()
	o["shop_ice"] = k
	k = MeshKit.new()                      # Plätzchen
	ModelsMore._stand(k, M.SUN, M.CORAL, M.SUN)
	k.push(Vector3(0, 3.06, 0.05), Vector3(-6, 0, 7))
	cookie(k, 0.72, 0, X.ICING)
	k.pop()
	o["shop_donut"] = k
	for n in 3:
		for what: String in ["held_", "toss_"]:
			for id: String in ["ice", "donut", "cup"]:
				var key := "%s%s%s" % [what, id, str(n + 1) if what == "held_" or n != 1 else ""]
				if not o.has(key):
					continue
				k = MeshKit.new()
				if what == "held_":
					ModelsMore._hand(k)
				var s: float = [0.75, 1.0, 1.4][n]
				match id:
					"ice":
						k.push(Vector3(0, -0.06, 0))
						tree_ice(k, 0.25 * s, n + 1)
						k.pop()
					"donut":
						for i in [1, 1, 3][n] as int:
							k.push(Vector3(0, 0.10 * s + i * 0.02, i * 0.035 - 0.03 * float(n == 2)), Vector3(0, 0, i * 24))
							cookie(k, 0.092 * (s if n < 2 else 1.15), i % 2, [X.ICING, Color("7ccf98"), X.RED][i])
							k.pop()
					"cup":
						X.mug(k, Vector3(0, -0.06, 0), 0.062 * s, [X.RED, X.GREEN, X.RED][n], 0.115 * s)
				if what == "held_":
					ModelsFolk.fit(k, 0)
				o[key] = k


# --- Dienste -------------------------------------------------------------------------------------------------------

static func _service(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Rettungs-Lebkuchenmann mit Pflaster und Häubchen
	k.paint(FLOOR, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.94, 0.1, 1.94), 0.04).pop()
	X.ginger(k, Vector3(0, 0.08, -0.12), 1.85, 1)
	k.push(Vector3(0.38, 2.46, 0.24), Vector3(-6, 16, 28))
	k.paint(Color("f7a3a0"), 0.35).rbox(Vector3(0.52, 0.20, 0.08), 0.035, 3)
	k.paint(Color("fff1ea"), 0.25).rbox(Vector3(0.19, 0.18, 0.10), 0.03, 2)
	k.pop()
	var g := Color("3fa06a")
	k.push(Vector3(0, 0.12, 0.72), Vector3(-4, 0, 0))
	k.paint(X.ICING, 0.3).prism(_arch(0.90, 1.12), 0.12)
	k.paint(g, 0.3).push(Vector3(0, 0, 0.03)).prism(_arch(0.70, 0.98), 0.12).pop()
	k.pop()
	k.push(Vector3(0, 2.86, -0.08), Vector3(-6, 0, 0)).paint(Color.WHITE, 0.4).rbox(Vector3(0.74, 0.34, 0.40), 0.12, 2)
	k.paint(g, 0.5, 0.2).push(Vector3(0, 0, 0.205)).rbox(Vector3(0.24, 0.08, 0.04), 0.03, 1).pop().push(Vector3(0, 0, 0.205)).rbox(Vector3(0.08, 0.24, 0.04), 0.03, 1).pop()
	k.pop()
	candles(k, Vector3(0.70, 0.1, 0.72), 0.75)
	o["shop_firstaid"] = k
	k = MeshKit.new()                      # Parkplan mit Rentierkopf
	k.paint(FLOOR, 0.1).cyl(0.92, 0.1, 0.03, 20)
	for s: float in [-1.0, 1.0]:
		beam(k, Vector3(s * 0.78, 0.08, 0), Vector3(s * 0.78, 2.15, 0), 0.075, X.RED if s < 0.0 else X.GREEN)
		X.gumdrop(k, Vector3(s * 0.78, 2.14, 0), 0.13, X.GOLD, 10)
	k.paint(WOOD, 0.1).push(Vector3(0, 1.28, 0)).rbox(Vector3(1.36, 1.26, 0.06), 0.025, 1).pop()
	k.paint(Color("fff2d8"), 0.1).push(Vector3(0, 1.28, 0.03)).rbox(Vector3(1.16, 1.04, 0.03), 0.012, 1).pop()
	k.paint(X.RED, 0.3).tube([Vector3(-0.42, 0.95, 0.055), Vector3(-0.22, 1.22, 0.055), Vector3(0.02, 1.12, 0.055), Vector3(0.18, 1.42, 0.055), Vector3(0.42, 1.56, 0.055)], 0.026, 5)
	for e: Array in [[-0.42, 0.95, X.GREEN], [0.02, 1.12, X.GOLD], [0.42, 1.56, X.RED], [-0.30, 1.60, X.BLUE], [0.34, 1.02, X.PINK]]:
		k.paint(e[2], 0.5).push(Vector3(e[0], e[1], 0.055)).sph(Vector3(0.07, 0.07, 0.03), 10, 6).pop()
	garland(k, Vector3(-0.74, 1.98, 0.05), Vector3(0.74, 1.98, 0.05), 0.12, 0.06)
	X.deer_head(k, Vector3(-0.30, 2.24, 0.06), X.FUR, X.RED, 0.95)
	k.paint(X.RED, 0.3).push(Vector3(0.50, 2.36, -0.03), Vector3(90, 0, 0)).cyl(0.27, 0.07, 0.02, 20).pop()
	k.paint(Color.WHITE, 0.6, 0.3).push(Vector3(0.50, 2.30, 0.05)).rbox(Vector3(0.09, 0.22, 0.04), 0.02, 1).pop().push(Vector3(0.50, 2.48, 0.05)).ball(0.05, 10).pop()
	o["shop_info"] = k
	k = MeshKit.new()                      # Topf mit Weihnachtssternen
	k.paint(X.RED, 0.5).lathe([Vector2(0.26, 0), Vector2(0.38, 0.36), Vector2(0.44, 0.38), Vector2(0.44, 0.48), Vector2(0.36, 0.48), Vector2(0, 0.44)], 18)
	k.paint(X.GOLD, 0.7).push(Vector3(0, 0.22, 0)).torus(0.34, 0.03, 20, 5).pop()
	for i in 4:
		var p := Vector3(cos(i * 1.7) * 0.19, 0.78 + 0.10 * (i % 2), sin(i * 1.7) * 0.19)
		for q in 6:
			W.leaf(k, p, q * 1.047 + i, 0.25, 0.09, 0.09, 0.02, Color("c22b3a"), Color("ff6060"), 3)
		k.paint(X.GOLD, 0.4, 0.3).push(p + Vector3(0, 0.05, 0)).ball(0.05, 6).pop()
	grass(k, Vector3(0, 0.46, 0), 0.72)
	o["deco_planter"] = k


# --- Klo, Tor, Zaun, Kasse -----------------------------------------------------------------------------------------

static func _toilet(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Lebkuchenhäuschen
	k.paint(FLOOR, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.05).pop()
	k.paint(WOOD, 0.1).push(Vector3(0, 0.95, -0.52)).rbox(Vector3(1.78, 1.8, 0.70), 0.06, 2).pop()
	for x: float in [-0.82, 0.0, 0.82]:
		k.push(Vector3(x, 0.08, 0.30), Vector3(0, 90, 0))
		wall(k, Vector3.ZERO, 1.05, 1.74, 0.16)
		k.pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("fff0cf"), 0.3).lit(0.85).push(Vector3(s * 0.4, 0.95, -0.17)).rbox(Vector3(0.66, 1.4, 0.04), 0.01, 1).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.1, 0.12)).cyl(0.15, 0.34, 0.04, 14, 0.19).pop()
		k.paint([M.PINK, M.BLUE][int(s > 0)], 0.6).push(Vector3(s * 0.4, 0.47, 0.12), Vector3(90, 0, 0)).torus(0.13, 0.04, 16, 6).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.62, -0.08)).rbox(Vector3(0.34, 0.34, 0.14), 0.04, 1).pop()
	k.paint(WOOD2, 0.1).push(Vector3(0, 1.88, 0.02)).rbox(Vector3(1.94, 0.14, 1.72), 0.05, 2).pop()
	for g: float in [-1.0, 1.0]:                  # Satteldach
		k.paint(X.RED, 0.3).push(Vector3(g * 0.54, 2.30, 0.0), Vector3(0, 0, -g * 40)).rbox(Vector3(1.44, 0.12, 1.96), 0.05, 1).pop()
		k.paint(X.ICING, 0.35).tube([Vector3(g * 1.06, 1.88, 1.0), Vector3(g * 0.54, 2.33, 1.01), Vector3(0, 2.78, 1.02)], 0.075, 7)
		for i in 6:
			X.ell(k, Vector3(g * 1.08, 1.85, -0.85 + i * 0.34), Vector3(0.07, 0.09 + 0.05 * (i % 2), 0.12), X.ICING, Vector3.ZERO, 7, 0.35)
	k.paint(WOOD, 0.1).push(Vector3(0, 1.94, 0.80)).prism(PackedVector2Array([Vector2(-0.92, 0), Vector2(0.92, 0), Vector2(0, 0.78)]), 0.08).pop()
	k.paint(X.ICING, 0.35).tube([Vector3(0, 2.80, -1.0), Vector3(0, 2.80, 1.04)], 0.085, 7)
	X.wreath(k, Vector3(0, 2.26, 0.92), 0.27)
	lantern(k, Vector3(0, 1.36, 0.98), 0.95, 2)
	for s: float in [-1.0, 1.0]:
		X.cane(k, Vector3(s * 0.90, 0.08, 0.90), 0.85, 0.045, 90.0 + s * 90.0)
	o["shop_toilet"] = k


static func _gate(o: Dictionary) -> void:
	var k := MeshKit.new()                 # zwei Riesen-Nussknacker auf Geschenken, darüber das Schild an Zuckerstangen
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 3.2, 0, 0))
		X.gift(k, Vector3(0, 0, 0), Vector3(2.2, 1.15, 2.0), X.GREEN if s < 0.0 else X.RED, X.GOLD, 0.0, false)
		X.cracker(k, Vector3(0, 1.15, 0.05), 1.42, X.RED if s < 0.0 else X.GREEN, -s * 10.0, 0.0, X.BLUE if s < 0.0 else X.RED)
		X.tree(k, Vector3(s * 1.55, 0, 0.75), 2.3, 2, s * 2.0)
		X.gift(k, Vector3(s * -1.05, 0, 1.50), Vector3(0.62, 0.52, 0.58), X.BLUE, X.ICING, s * 20.0)
		X.gumdrop(k, Vector3(s * 0.95, 0, 1.65), 0.30, X.GOLD)
		k.pop()
	X.striped(k, [Vector3(-3.3, 5.35, -0.15), Vector3(-3.0, 6.9, -0.15), Vector3(-1.6, 7.75, -0.15), Vector3(0, 7.95, -0.15), Vector3(1.6, 7.75, -0.15), Vector3(3.0, 6.9, -0.15), Vector3(3.3, 5.35, -0.15)], 0.20, X.RED, X.ICING, 21, 10)
	k.paint(WOOD2, 0.15).push(Vector3(0, 6.05, 0.0)).rbox(Vector3(5.7, 1.50, 0.24), 0.12, 2).pop()
	k.paint(Color("fff2d8"), 0.2, 0.10).push(Vector3(0, 6.05, 0.05)).rbox(Vector3(5.4, 1.22, 0.3), 0.14, 3).pop()
	for i in 23:                                # Zuckerguss auf dem Schild
		X.ell(k, Vector3(-2.75 + i * 0.25, 6.82 - 0.05 * (i % 2), 0.02), Vector3(0.17, 0.12 + 0.08 * absf(sin(i * 1.7)), 0.18), X.ICING, Vector3.ZERO, 8, 0.35)
	garland(k, Vector3(-2.75, 5.30, 0.20), Vector3(0, 5.30, 0.20), 0.36, 0.12)
	garland(k, Vector3(0, 5.30, 0.20), Vector3(2.75, 5.30, 0.20), 0.36, 0.12)
	X.bell(k, Vector3(0, 4.90, 0.22), 0.34)
	X.star(k, Vector3(0, 8.45, -0.1), 0.62)
	X.elf(k, Vector3(-1.45, 6.88, 0.0), 0.95, X.GREEN, 1, 10.0)
	X.ginger(k, Vector3(1.45, 6.88, 0.0), 0.82, 1, -8.0)
	bulbs(k, Vector3(-2.75, 4.95, 0.25), Vector3(2.75, 4.95, 0.25), 0.62, 17)
	o["world_gate"] = k
	k = MeshKit.new()                      # Zaun: kleine Zuckerstangen, dazwischen Lebkuchenlatten
	for i in 5:
		var x := -0.80 + i * 0.40
		if i % 2 == 0:
			beam(k, Vector3(x, 0, 0.03), Vector3(x, 0.78, 0.03), 0.048, [X.RED, X.GREEN][i / 2 % 2])
			X.gumdrop(k, Vector3(x, 0.77, 0.03), 0.075, X.GOLD, 8)
		else:
			k.paint(WOOD, 0.12).push(Vector3(x, 0.33, 0.03)).rbox(Vector3(0.22, 0.66, 0.07), 0.02, 1).pop()
			k.paint(X.ICING, 0.35).tube([Vector3(x - 0.10, 0.60, 0.075), Vector3(x - 0.05, 0.54, 0.075), Vector3(x, 0.60, 0.075), Vector3(x + 0.05, 0.54, 0.075), Vector3(x + 0.10, 0.60, 0.075)], 0.020, 5)
	for y: float in [0.22, 0.48]:
		k.paint(WOOD2, 0.12).push(Vector3(0, y, 0.0)).rbox(Vector3(2.0, 0.075, 0.045), 0.015, 1).pop()
	o["world_fence"] = k


static func _desk(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Kasse im Riesengeschenk
	k.paint(FLOOR, 0.1).push(Vector3(0, 0.06, 0)).rbox(Vector3(2.3, 0.12, 2.0), 0.06, 2).pop()
	k.paint(WOOD2, 0.1).push(Vector3(0, 0.52, 0.1)).rbox(Vector3(1.80, 0.86, 1.16), 0.05, 1).pop()
	wall(k, Vector3(0, 0.10, 0.70), 2.0, 0.84, 0.20)
	k.paint(WOOD3, 0.2).push(Vector3(0, 0.99, 0.42)).rbox(Vector3(2.20, 0.13, 0.94), 0.05, 2).pop()
	wall(k, Vector3(0, 1.0, -0.76), 1.95, 1.45, 0.20)
	garland(k, Vector3(-0.95, 0.94, 0.88), Vector3(0.95, 0.94, 0.88), 0.26, 0.065)
	for x: float in [-0.95, 0.95]:
		beam(k, Vector3(x, 1.05, 0.72), Vector3(x, 2.46, 0.72), 0.068, X.RED)
		lantern(k, Vector3(x * 1.18, 1.98, 0.95), 1.15, 1 if x < 0 else 2)
	k.paint(X.RED, 0.4).push(Vector3(0, 2.68, 0.0)).rbox(Vector3(2.5, 0.52, 2.2), 0.08, 2).pop()
	k.paint(X.GOLD, 0.6).push(Vector3(0, 2.68, 0.0)).rbox(Vector3(0.36, 0.55, 2.24), 0.03, 1).rbox(Vector3(2.54, 0.55, 0.36), 0.03, 1).pop()
	for g: float in [-1.0, 1.0]:
		K.hose(k, [Vector3(0, 2.95, 0), Vector3(g * 0.45, 3.55, 0), Vector3(g * 0.95, 3.35, 0), Vector3(g * 0.55, 3.0, 0), Vector3(0, 2.96, 0)], 0.13, 9, 3)
	X.ell(k, Vector3(0, 3.03, 0), Vector3(0.22, 0.20, 0.22), X.GOLD.lightened(0.1), Vector3.ZERO, 11, 0.6)
	k.paint(M.CORAL, 0.6).push(Vector3(-0.72, 1.14, 0.5), Vector3(0, 0, 90)).cyl(0.13, 0.12, 0.02, 14).pop()
	o["desk_booth"] = k
	k = MeshKit.new()
	beam(k, Vector3(0, 0.0, 0), Vector3(0, 1.02, 0), 0.08, X.RED)
	X.gumdrop(k, Vector3(0, 1.0, 0), 0.14, X.GOLD)
	o["desk_post"] = k


# --- Bank, Laterne, Eimer, Beet --------------------------------------------------------------------------------------

static func _street(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Bank: roter Schlitten
	for s: float in [-1.0, 1.0]:
		k.paint(X.GOLD, 0.8)
		K.hose(k, [Vector3(s * 0.64, 0.10, -0.34), Vector3(s * 0.64, 0.05, -0.10), Vector3(s * 0.64, 0.05, 0.28), Vector3(s * 0.64, 0.16, 0.46), Vector3(s * 0.64, 0.32, 0.44)], 0.035, 7)
		for z: float in [-0.18, 0.20]:
			k.rod(Vector3(s * 0.64, 0.05, z), Vector3(s * 0.62, 0.42, z), 0.028, 6)
		k.paint(X.RED, 0.5).push(Vector3(s * 0.74, 0, 0), Vector3(0, 90, 0)).prism(PackedVector2Array([Vector2(-0.30, 0.38), Vector2(0.32, 0.38), Vector2(0.36, 0.60), Vector2(0.10, 0.62), Vector2(-0.14, 0.72), Vector2(-0.24, 1.02), Vector2(-0.38, 0.96)]), 0.07).pop()
	for z: float in [-0.13, 0.04, 0.21]:
		k.paint([WOOD, WOOD3][int(z > 0.0 and z < 0.1)], 0.12).push(Vector3(0, 0.45, z)).rbox(Vector3(1.46, 0.075, 0.15), 0.025, 1).pop()
	k.paint(X.RED, 0.5).push(Vector3(0, 0.76, -0.27), Vector3(-10, 0, 0)).rbox(Vector3(1.46, 0.46, 0.07), 0.03, 2).pop()
	garland(k, Vector3(-0.66, 0.98, -0.28), Vector3(0.66, 0.98, -0.28), 0.06, 0.05)
	o["deco_bench"] = k
	k = MeshKit.new()                      # Laterne: große Zuckerstange mit Sternlicht
	k.paint(X.ICING, 0.2).push(Vector3(0, 0.02, 0)).lathe([Vector2(0.30, 0), Vector2(0.24, 0.12), Vector2(0, 0.16)], 11).pop()
	k.push(Vector3(0, 0.05, -0.05), Vector3(0, -90, 0))
	X.cane(k, Vector3.ZERO, 2.55, 0.085)
	k.pop()
	lantern(k, Vector3(0, 1.72, 0.80), 1.75)
	X.wreath(k, Vector3(0, 1.30, 0.06), 0.24)
	o["deco_lamp"] = k
	k = MeshKit.new()                      # Müll-Nussknacker: der Mund steht weit offen
	k.paint(STONE, 0.1).lathe([Vector2(0.52, 0), Vector2(0.44, 0.07), Vector2(0, 0.07)], 16)
	k.paint(X.RED, 0.45).push(Vector3(0, 0.05, -0.04)).lathe([Vector2(0.42, 0), Vector2(0.45, 0.10), Vector2(0.43, 0.42), Vector2(0, 0.44)], 22).pop()
	k.paint(X.GOLD, 0.8).push(Vector3(0, 0.14, -0.04)).torus(0.45, 0.035, 24, 6).pop()
	k.paint(X.SKIN, 0.35).push(Vector3(0, 0.48, -0.04)).cyl(0.40, 0.56, 0.08, 22).pop()
	k.paint(Color("b8474a"), 0.2).push(Vector3(0, 0.665, 0.275)).sph(Vector3(0.27, 0.125, 0.115), 18, 10).pop()
	k.paint(Color.WHITE, 0.5).push(Vector3(0, 0.755, 0.33)).rbox(Vector3(0.40, 0.07, 0.10), 0.02, 1).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(X.ICING, 0.1)
		K.hose(k, [Vector3(0, 0.84, 0.40), Vector3(g * 0.18, 0.82, 0.38), Vector3(g * 0.36, 0.90, 0.26)], [0.055, 0.055, 0.015], 7)
		X.ell(k, Vector3(g * 0.25, 0.88, 0.30), Vector3(0.05, 0.034, 0.02), X.PINK, Vector3(0, g * 36, 0), 8)
	X._eyes(k, Vector3(0.14, 0.97, 0.345), 0.055)
	k.paint(X.ICING, 0.08)
	for i in 7:
		var a := deg_to_rad(-60.0 + i * 20.0)
		K.hose(k, [Vector3(sin(a) * 0.38, 0.52, cos(a) * 0.36 - 0.03), Vector3(sin(a) * 0.40, 0.40, cos(a) * 0.40 - 0.03), Vector3(sin(a) * 0.36, 0.24 + 0.05 * absf(i - 3.0) * 0.6, cos(a) * 0.41 - 0.03)], [0.085, 0.095, 0.070], 7)
	k.paint(X.BLUE, 0.45).push(Vector3(0, 1.05, -0.04)).cyl(0.42, 0.34, 0.05, 22).pop()
	k.paint(X.GOLD, 0.8).push(Vector3(0, 1.08, -0.04)).torus(0.42, 0.035, 24, 6).pop()
	X.star(k, Vector3(0, 1.22, 0.385), 0.10, Vector3.ZERO, X.GOLD, 0.2)
	o["deco_bin"] = k
	k = MeshKit.new()                      # Beet: Tännchen, Weihnachtssterne, Geleehütchen
	X.striped(k, [Vector3(0.86, 0.05, 0), Vector3(0.61, 0.05, 0.61), Vector3(0, 0.05, 0.86), Vector3(-0.61, 0.05, 0.61), Vector3(-0.86, 0.05, 0), Vector3(-0.61, 0.05, -0.61), Vector3(0, 0.05, -0.86), Vector3(0.61, 0.05, -0.61), Vector3(0.86, 0.05, 0)], 0.09, X.RED, X.ICING, 20, 8)
	k.paint(X.ICING, 0.2).push(Vector3(0, 0.03, 0)).lathe([Vector2(0.84, 0.0), Vector2(0.5, 0.09), Vector2(0, 0.12)], 18).pop()
	K.fine = 0.6
	X.tree(k, Vector3(0, 0.08, 0), 1.05, 2, 1.0)
	K.fine = 1.0
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		var p := Vector3(cos(a) * 0.60, 0.10, sin(a) * 0.60)
		if i % 2 == 0:
			X.gumdrop(k, p, 0.11, [X.GOLD, X.BLUE, X.PINK][i / 2], 9)
		else:
			for q in 6:
				W.leaf(k, p + Vector3(0, 0.20, 0), q * 1.047, 0.20, 0.075, 0.08, 0.02, Color("c22b3a"), Color("ff6060"), 3)
			k.paint(X.GOLD, 0.4, 0.3).push(p + Vector3(0, 0.24, 0)).ball(0.04, 6).pop()
			grass(k, p, 0.30)
	o["deco_flowers"] = k


# --- Hotels ----------------------------------------------------------------------------------------------------------

static func _hotels(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Geschenkschlafplatz: vier offene Pakete als Betten
	k.paint(FLOOR, 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.8, 0.1, 5.8), 0.05, 1).pop()
	for e: Array in [[-1.5, -1.5, X.RED, 1.18, X.GREEN], [1.5, -1.5, X.GREEN, 1.18, X.RED], [-1.7, 1.2, X.BLUE, 1.0, X.GOLD], [1.7, 1.2, X.GOLD, 1.0, X.RED]]:
		k.push(Vector3(e[0], 0.08, e[1]), Vector3(0, float(e[0]) * -10.0, 0), Vector3.ONE * float(e[3]))
		k.paint(e[2], 0.4)
		for g: float in [-1.0, 1.0]:
			k.push(Vector3(g * 0.78, 0.30, 0)).rbox(Vector3(0.10, 0.60, 1.8), 0.03, 1).pop()
		k.push(Vector3(0, 0.26, 0.88)).rbox(Vector3(1.62, 0.52, 0.10), 0.03, 1).pop()
		k.push(Vector3(0, 0.42, -0.88)).rbox(Vector3(1.62, 0.84, 0.10), 0.03, 1).pop()
		k.push(Vector3(0, 1.10, -1.18), Vector3(-34, 0, 0)).rbox(Vector3(1.74, 0.14, 1.1), 0.04, 1).pop()      # Deckel lehnt hinten
		k.paint(e[4], 0.6).push(Vector3(0, 0.27, 0.90)).rbox(Vector3(0.24, 0.55, 0.10), 0.01, 1).pop().push(Vector3(0, 1.12, -1.17), Vector3(-34, 0, 0)).rbox(Vector3(0.24, 0.15, 1.12), 0.01, 1).pop()
		k.paint(X.ICING, 0.1).push(Vector3(0, 0.36, 0)).rbox(Vector3(1.48, 0.24, 1.68), 0.09, 2).pop()
		k.paint((e[4] as Color).lightened(0.12), 0.1).push(Vector3(0, 0.48, 0.24)).rbox(Vector3(1.50, 0.18, 1.18), 0.08, 3).pop()
		k.paint(Color("fffdf6"), 0.1).push(Vector3(0, 0.56, -0.58), Vector3(-12, 0, 0)).rbox(Vector3(0.95, 0.20, 0.42), 0.09, 3).pop()
		k.pop()
	X.tree(k, Vector3(0, 0.06, -0.1), 2.7, 2, 1.0)
	X.elf(k, Vector3(0, 0.08, 2.1), 0.95, X.GREEN, 1)
	for g: float in [-1.0, 1.0]:
		beam(k, Vector3(g * 2.7, 0.08, 2.6), Vector3(g * 2.7, 2.3, 2.6), 0.08, X.RED)
		X.star(k, Vector3(g * 2.7, 2.52, 2.6), 0.24)
	bulbs(k, Vector3(-2.7, 2.25, 2.6), Vector3(2.7, 2.25, 2.6), 0.55, 15)
	o["hotel_tent"] = k
	k = MeshKit.new()                      # Lebkuchen-Pension
	k.paint(FLOOR, 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.8, 0.1, 7.8), 0.05, 1).pop()
	X.hut(k, Vector3(0, 0.08, -0.9), 4.7, X.RED)
	for g: float in [-1.0, 1.0]:
		window(k, Vector3(g * 1.55, 1.15, 1.22), 0.0, 1.05)
		X.cane(k, Vector3(g * 2.45, 0.08, 1.8), 2.3, 0.12, 90.0 + g * 90.0)
		X.gumdrop(k, Vector3(g * 1.05, 0.08, 2.7), 0.26, [X.GREEN, X.GOLD][int(g > 0.0)])
		for i in 3:
			X.gumdrop(k, Vector3(g * (2.35 - i * 0.62), 3.38 + i * 0.63, 1.98), 0.20, X.COATS[(i * 2 + int(g > 0.0)) % 7])
	doorway(k, Vector3(0, 0.08, 1.34), X.GREEN, 1.02)
	window(k, Vector3(0, 3.62, 1.36), 0.0, 0.95)
	k.paint(WOOD2, 0.1).push(Vector3(1.45, 4.9, -1.6)).rbox(Vector3(0.62, 1.7, 0.62), 0.05, 1).pop()
	X.ell(k, Vector3(1.45, 5.78, -1.6), Vector3(0.44, 0.16, 0.44), X.ICING, Vector3.ZERO, 12)
	X.ginger(k, Vector3(-1.95, 0.08, 2.95), 0.95, 1, 14.0)
	o["hotel_shroom"] = k
	k = MeshKit.new()                      # Schlummerschloss: Spielzeugburg mit gestreiften Türmen
	k.paint(FLOOR, 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(9.8, 0.1, 7.8), 0.05, 1).pop()
	k.push(Vector3(0, 0.05, -0.9))
	k.paint(WOOD, 0.12).push(Vector3(0, 1.9, 0)).rbox(Vector3(6.2, 3.8, 3.8), 0.12, 1).pop()
	for i in 13:
		X.ell(k, Vector3(-3.05 + i * 0.51, 3.74 - 0.05 * (i % 2), 1.92), Vector3(0.34, 0.20 + 0.16 * absf(sin(i * 1.7)), 0.16), X.ICING, Vector3.ZERO, 9, 0.35)
	for i in 6:
		k.paint([X.RED, X.ICING][i % 2], 0.3).push(Vector3(-2.6 + i * 1.04, 4.05, 1.6)).rbox(Vector3(0.62, 0.62, 0.5), 0.08, 1).pop()
	k.paint(X.ICING, 0.3).push(Vector3(0, 3.8, -0.2)).cyl(1.55, 2.2, 0.08, 22).pop()
	for i in 8:
		var a := TAU * i / 8.0
		k.paint(X.RED, 0.4).push(Vector3(sin(a) * 1.52, 4.9, -0.2 + cos(a) * 1.52), Vector3(0, rad_to_deg(a), 0)).rbox(Vector3(0.36, 2.1, 0.10), 0.03, 1).pop()
	k.paint(X.GREEN, 0.3).push(Vector3(0, 6.0, -0.2)).lathe([Vector2(1.95, 0), Vector2(0.95, 1.2), Vector2(0, 2.7)], 22).pop()
	for i in 14:
		var a := TAU * i / 14.0
		X.ell(k, Vector3(sin(a) * 1.9, 5.98, -0.2 + cos(a) * 1.9), Vector3(0.30, 0.14 + 0.10 * (i % 2), 0.20), X.ICING, Vector3(0, rad_to_deg(a), 0), 8, 0.35)
	X.star(k, Vector3(0, 9.0, -0.2), 0.48)
	for g: float in [-1.0, 1.0]:
		window(k, Vector3(g * 0.62, 4.45, 1.22), g * 24.0, 0.95)
		window(k, Vector3(g * 1.85, 1.95, 1.90), 0.0, 1.12)
		k.push(Vector3(g * 3.65, 0, 0.55))
		for q in 7:                                 # geringelter Turm
			k.paint([X.RED, X.ICING][q % 2], 0.4).push(Vector3(0, q * 0.66, 0)).cyl(1.02, 0.66, 0.03, 20).pop()
		k.paint(X.BLUE if g < 0.0 else X.RED, 0.3).push(Vector3(0, 4.6, 0)).lathe([Vector2(1.38, 0), Vector2(0.66, 0.9), Vector2(0, 2.0)], 20).pop()
		for i in 10:
			var a := TAU * i / 10.0
			X.ell(k, Vector3(sin(a) * 1.34, 4.58, cos(a) * 1.34), Vector3(0.28, 0.12 + 0.09 * (i % 2), 0.18), X.ICING, Vector3(0, rad_to_deg(a), 0), 8, 0.35)
		X.star(k, Vector3(0, 6.82, 0), 0.34)
		window(k, Vector3(0, 1.15, 1.0), 0.0, 0.92)
		window(k, Vector3(0, 2.90, 1.0), 0.0, 0.80)
		k.pop()
		bulbs(k, Vector3(g * 3.4, 4.45, 1.5), Vector3(g * 0.9, 5.9, 1.50), 0.4, 9)
		X.cracker(k, Vector3(g * 1.55, 0.05, 2.75), 0.62, [X.RED, X.GREEN][int(g > 0.0)], -g * 8.0)
		X.tree(k, Vector3(g * 4.35, 0.05, 2.85), 1.7, 1, g)
	k.pop()
	doorway(k, Vector3(0, 0.08, 1.08), X.RED, 1.35)
	o["hotel_castle"] = k


# --- Bahnen von daheim -------------------------------------------------------------------------------------------------

static func _rides(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Riesenrad: Christbaumkugeln als Gondeln
	k.push(Vector3(0, -1.75, 0))
	k.paint(X.RED, 0.8).lathe([Vector2(0, -0.22), Vector2(0.55, -0.12), Vector2(0.88, 0.18), Vector2(0.98, 0.56), Vector2(0.90, 0.60), Vector2(0.84, 0.36), Vector2(0, 0.10)], 26)
	k.paint(X.GOLD, 0.8).push(Vector3(0, 0.58, 0)).torus(0.95, 0.055, 28, 7).pop()
	for i in 8:
		var a := TAU * i / 8.0
		X.star(k, Vector3(sin(a) * 0.93, 0.22, cos(a) * 0.93), 0.13, Vector3(-18, rad_to_deg(a), 0), X.GOLD, 0.2)
	k.paint(WOOD3, 0.15).push(Vector3(0, 0.36, 0)).rbox(Vector3(1.02, 0.16, 0.44), 0.07, 2).pop()
	k.push(Vector3(0, 0.66, -0.28)).rbox(Vector3(1.02, 0.42, 0.13), 0.06, 2).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(X.GOLD, 0.7).tube([Vector3(g * 0.92, 0.58, 0), Vector3(g * 0.88, 1.05, 0), Vector3(g * 0.46, 1.50, 0), Vector3(0, 1.66, 0)], [0.05, 0.044, 0.040, 0.05], 7)
	k.paint(X.RED, 0.8).push(Vector3(0, 1.36, 0)).lathe([Vector2(0.62, 0), Vector2(0.52, 0.14), Vector2(0.26, 0.26), Vector2(0, 0.28)], 22).pop()
	k.paint(X.GOLD, 0.8).push(Vector3(0, 1.60, 0)).cyl(0.18, 0.16, 0.03, 13).pop()
	k.pop()
	o["ferris_gondola"] = k
	for i in 3:                            # Drehtassen: dicke Kakaobecher
		k = MeshKit.new()
		var c: Color = [X.RED, X.GREEN, X.BLUE][i]
		k.paint(c, 0.6).push(Vector3(0, 0.04, 0)).lathe([Vector2(0.35, 0), Vector2(0.86, 0.05), Vector2(1.00, 0.20), Vector2(1.04, 0.80), Vector2(1.10, 0.86), Vector2(1.08, 0.94), Vector2(0.96, 0.92), Vector2(0.92, 0.60), Vector2(0.84, 0.24), Vector2(0, 0.20)], 28).pop()
		K.hose(k, [Vector3(1.0, 0.72, 0), Vector3(1.44, 0.70, 0), Vector3(1.46, 0.34, 0), Vector3(0.98, 0.26, 0)], 0.10, 9)
		for q in 9:                                 # Sahnerand
			var a := TAU * q / 9.0
			X.ell(k, Vector3(sin(a) * 1.02, 0.97, cos(a) * 1.02), Vector3(0.30, 0.10, 0.17), X.ICING, Vector3(0, rad_to_deg(a), 0), 9, 0.2)
			if q % 3 == 0:
				X.marsh(k, Vector3(sin(a) * 1.04, 1.10, cos(a) * 1.04), 0.13, [X.PINK, X.MINT, X.ICING][q / 3], Vector3(20, q * 30, 14))
		for q in 5:
			var a := TAU * (q + 0.5) / 5.0
			k.paint(X.ICING, 0.5).push(Vector3(sin(a) * 1.02, 0.50, cos(a) * 1.02), Vector3(0, rad_to_deg(a), 0)).prism(MeshKit.star(6, 0.17, 0.065), 0.04).pop()
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.3, 0)).cyl(0.05, 0.42, 0.01, 8).pop().push(Vector3(0, 0.74, 0)).torus(0.2, 0.035, 16, 6).pop()
		o["cups_cup%d" % i] = k
	for ci in 4:                           # Scooter: Rentiere
		k = MeshKit.new()
		var c: Color = [X.FUR, Color("e2b98a"), Color("a8744c"), Color("f0e2d0")][ci]
		var c3: Color = [X.RED, X.GREEN, X.GOLD, X.BLUE][ci]
		k.paint(DARK, 0.4).push(Vector3(0, 0.12, 0)).rbox(Vector3(1.25, 0.17, 1.45), 0.08).pop()
		X.ell(k, Vector3(0, 0.36, -0.06), Vector3(0.68, 0.34, 0.80), c, Vector3.ZERO, 22)
		X.ell(k, Vector3(0, 0.27, -0.02), Vector3(0.66, 0.22, 0.78), CREAM.darkened(0.05), Vector3.ZERO, 20)
		k.paint(c.darkened(0.3), 0.3).push(Vector3(0, 0.56, -0.12)).sph(Vector3(0.42, 0.14, 0.44), 14, 8).pop()
		k.paint(c3, 0.4).push(Vector3(0, 0.72, -0.52)).rbox(Vector3(0.8, 0.50, 0.18), 0.09).pop()
		X.deer_head(k, Vector3(0, 0.72, 0.62), c, X.RED if ci == 0 else X.INK, 1.05)
		k.paint(c3, 0.35).push(Vector3(0, 0.46, 0.50), Vector3(50, 0, 0)).torus(0.32, 0.07, 20, 7).pop()
		X.bell(k, Vector3(0, 0.34, 0.80), 0.10)
		X.ell(k, Vector3(0, 0.50, -0.84), Vector3(0.13, 0.17, 0.10), CREAM, Vector3(-30, 0, 0), 9, 0.1)
		o["bumper_car%d" % ci] = k
	_slide(o)


## Riesenrutsche: Zuckerstange als Turm, darum eine Bahn aus Zuckerguss
static func _slide(o: Dictionary) -> void:
	var MM := ModelsMore
	var H := ModelsMore.SLIDE_H
	var k := MeshKit.new()
	queue(k, 3, 4, M.LILAC, M.SUN)
	k.push(Vector3(0, 0, -1.0))
	k.paint(FLOOR, 0.06).push(Vector3(0, 0.06, 0)).rbox(Vector3(5.8, 0.12, 5.8), 0.06).pop()
	var rows := 60
	var first := k.v.size()
	for j in rows + 1:                            # Wendelstreifen
		var y := lerpf(0.1, H, float(j) / rows)
		for i in 33:
			var a := TAU * i / 32.0
			var u := fposmod(i / 32.0 * 2.0 + y * 0.42, 1.0)
			k.paint(X.RED if u < 0.5 else X.ICING, 0.6)
			k._vert(Vector3(sin(a) * 1.02, y, cos(a) * 1.02), Vector3(sin(a), 0, cos(a)))
	k._grid(first, 33, rows + 1)
	k.paint(WOOD3, 0.2).push(Vector3(0, H, 0)).lathe([Vector2(0.9, -0.1), Vector2(1.34, 0.10), Vector2(1.34, 0.30), Vector2(0, 0.30)], 22).pop()
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		beam(k, Vector3(cos(a) * 1.10, H + 0.30, sin(a) * 1.10), Vector3(cos(a) * 1.10, H + 1.58, sin(a) * 1.10), 0.055, [X.RED, X.GREEN][i % 2])
	k.push(Vector3(0, H + 1.60, 0))
	X.cap(k, Vector3.ZERO, 1.30, X.RED)
	k.pop()
	var n := 84
	first = k.v.size()
	for i in n + 1:
		var p := MM.slide_point(float(i) / n)
		var out := Vector3(p.x, 0, p.z).normalized()
		for q in 5:
			var u := q / 4.0 * 2.0 - 1.0
			k.paint(Color("dff3ff").lerp(X.ICING, 0.5 + 0.5 * absf(u)), 0.85, 0.05)
			k._vert(p + out * u * 0.42 + Vector3.UP * 0.05 * u * u, Vector3.UP - out * u * 0.3)
	k._grid(first, 5, n + 1)
	for side in 2:
		first = k.v.size()
		k.paint(X.GREEN, 0.5)
		for i in n + 1:
			var p := MM.slide_point(float(i) / n)
			var out := Vector3(p.x, 0, p.z).normalized()
			if side == 0:
				k._vert(p + out * 0.42 + Vector3.DOWN * 0.12, -out)
				k._vert(p + out * 0.46 + Vector3.UP * 0.3, -out)
			else:
				k._vert(p + out * 0.5 + Vector3.UP * 0.3, out)
				k._vert(p + out * 0.5 + Vector3.DOWN * 0.22, out)
		k._grid(first, 2, n + 1)
	var under := []
	for i in n + 1:
		var p := MM.slide_point(float(i) / n)
		var out := Vector3(p.x, 0, p.z).normalized()
		under.push_back(p + out * 0.02 + Vector3.DOWN * 0.24)
		if i % 2 == 0 and i < n - 2:                 # Zuckerguss auf dem Rand, darin Lichter
			X.ell(k, p + out * 0.50 + Vector3.UP * 0.30, Vector3(0.20, 0.09 + 0.05 * float(i % 4 == 0), 0.12), X.ICING, Vector3(0, rad_to_deg(atan2(out.x, out.z)), 0), 7, 0.3)
		if i % 6 == 3:
			k.paint(X.COATS[i / 6 % 5].lightened(0.15), 0.5, 1.0).push(p + out * 0.56 + Vector3.UP * 0.10).ball(0.085, 7).pop()
	k.paint(X.GREEN.darkened(0.15), 0.3).tube(under, 0.36, 9)
	doorway(k, Vector3(0.62, 0.12, 1.12), X.GREEN, 0.78)
	X.gift(k, Vector3(-2.2, 0.12, 2.1), Vector3(0.75, 0.62, 0.7), X.BLUE, X.GOLD, 18.0)
	X.tree(k, Vector3(2.35, 0.1, -2.3), 1.7, 1, 1.0)
	X.gumdrop(k, Vector3(-2.35, 0.1, -2.2), 0.36, X.GOLD)
	k.pop()
	o["slide_base"] = k


## Die übrigen Bahnen: Zirkusfarben werden Rot, Grün, Gold und Creme.
static func _tint(o: Dictionary) -> void:
	for id: String in ["train_base", "train_tail", "train_piece", "train_piecehi", "stage_base", "puppet_base", "fun_base", "game_race", "game_claw", "bumper_base", "cups_base", "ferris_base", "ferris_wheel", "ferris_wheel2", "ferris_wheel3"]:
		if not o.has(id):
			continue
		var k: MeshKit = o[id]
		for i in k.c.size():
			var c := k.c[i]
			if id == "game_race" and k.v[i].y < 5.2 and absf(k.v[i].x) < 4.6 or id == "game_claw" and k.v[i].y > 1.36 and k.v[i].y < 3.5:
				continue
			if c.v < 0.34 and k.v[i].y > 0.4 or c.v < 0.16:
				continue
			if c.s < 0.36 and c.s > 0.16 and c.v > 0.7:
				continue
			if c.s < 0.16:
				k.c[i] = Color(CREAM.r * c.v, CREAM.g * c.v, CREAM.b * c.v, c.a).lerp(c, 0.4)
				continue
			var to := jolly(c)
			if c.g > c.r and c.g > c.b and k.v[i].y < 0.2:
				to = Color("f3dccf")
			var l := clampf(0.62 + c.v * 0.42, 0.72, 1.04)
			k.c[i] = Color(to.r * l, to.g * l, to.b * l, c.a).lerp(c, 0.06)
