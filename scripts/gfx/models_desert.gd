class_name ModelsDesert
extends RefCounted
## Eigene Bahnen der Sandkorn-Insel: Pyramidenbahn, Skarabäus-Karussell, Wunderlampe. Dazu ihre Super- und Mega-Teile.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const SAND := Color("ecd2a0")
const STONE := Color("e3bf86")
const BRICK := Color("cf9560")
const TURK := Color("3f9f9c")
const LAPIS := Color("4d6fb3")
const RUBY := Color("b8485a")
const DEEP := Color("2c2036")
const PYR := Vector3(0, 7.4, -1.9)      ## Mitte x/z und Höhe der Pyramide
const PYR_R := 4.1


static func add(o: Dictionary) -> void:
	_pyramid(o)
	_scarab(o)
	_lamp(o)
	_more(o)


static func _floor(k: MeshKit, w: float, d: float, c := SAND) -> void:
	k.paint(c, 0.08).push(Vector3(0, 0.04, -1.0)).rbox(Vector3(w * 2.0 - 0.12, 0.1, d * 2.0 - 2.1), 0.05, 1).pop()


## Fackel in einer Messingschale.
static func _torch(k: MeshKit, p: Vector3, h := 1.2) -> void:
	k.push(p)
	k.paint(F.GOLD, 0.7).lathe([Vector2(0.16, 0), Vector2(0.16, 0.08), Vector2(0.05, 0.16), Vector2(0.045, h - 0.1), Vector2(0.18, h + 0.04), Vector2(0.2, h + 0.12), Vector2(0, h + 0.1)], 10)
	k.paint(Color("ff9a3c"), 0.2, 1.6).push(Vector3(0, h + 0.26, 0)).sph(Vector3(0.12, 0.22, 0.12), 8, 6).pop()
	k.paint(F.GLOW, 0.2, 2.0).push(Vector3(0, h + 0.2, 0.02)).sph(Vector3(0.075, 0.12, 0.075), 7, 5).pop()
	k.pop()


## Rotes, weißes und türkises Zickzackband rund um einen Kasten.
static func _zigzag(k: MeshKit, a: Vector3, b: Vector3, h: float, n: int, c1: Color, c2: Color) -> void:
	var d := (b - a) / n
	var yaw := rad_to_deg(atan2(-d.z, d.x))
	for i in n:
		k.paint(c1 if i % 2 == 0 else c2, 0.25).push(a + d * (i + 0.5), Vector3(0, yaw, 45)).rbox(Vector3(h, h, 0.05), 0.012, 1).pop()


## Sitzende Tempelkatze.
static func _cat(k: MeshKit, p: Vector3, s: float, yaw: float, c := DEEP.lightened(0.12)) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	k.paint(BRICK.lightened(0.2), 0.15).push(Vector3(0, 0.18, 0)).rbox(Vector3(1.0, 0.36, 1.3), 0.05, 1).pop()
	k.paint(F.GOLD, 0.7).push(Vector3(0, 0.37, 0)).rbox(Vector3(1.04, 0.06, 1.34), 0.025, 1).pop()
	k.paint(c, 0.6)
	k.push(Vector3(0, 0.72, -0.22)).sph(Vector3(0.36, 0.36, 0.44), 16, 11).pop()
	k.push(Vector3(0, 1.12, 0.04), Vector3(-14, 0, 0)).sph(Vector3(0.27, 0.62, 0.27), 16, 11).pop()
	for g: float in [-1.0, 1.0]:
		k.tube([Vector3(g * 0.15, 1.15, 0.2), Vector3(g * 0.16, 0.8, 0.3), Vector3(g * 0.16, 0.46, 0.36)], [0.1, 0.085, 0.08], 9)
		k.push(Vector3(g * 0.16, 0.44, 0.42)).sph(Vector3(0.1, 0.07, 0.15), 9, 6).pop()
		k.push(Vector3(g * 0.17, 1.98, 0.06), Vector3(0, 0, g * -14)).lathe([Vector2(0.12, 0), Vector2(0.09, 0.14), Vector2(0, 0.34)], 9).pop()
		k.paint(F.GOLD, 0.7, 0.3).push(Vector3(g * 0.12, 1.82, 0.30), Vector3(0, g * 22, g * 14)).sph(Vector3(0.075, 0.05, 0.03), 10, 7).pop()
		k.paint(c, 0.6)
	k.push(Vector3(0, 1.76, 0.1)).sph(Vector3(0.27, 0.24, 0.25), 16, 11).pop()
	k.push(Vector3(0, 1.68, 0.32)).sph(Vector3(0.12, 0.085, 0.08), 10, 7).pop()
	k.paint(F.GOLD, 0.8).push(Vector3(0, 1.48, 0.06), Vector3(12, 0, 0)).torus(0.235, 0.05, 20, 7).pop()
	k.paint(TURK, 0.5).push(Vector3(0, 1.38, 0.30)).sph(Vector3(0.09, 0.09, 0.05), 10, 7).pop()
	k.paint(c, 0.6).tube([Vector3(0.2, 0.5, -0.5), Vector3(0.5, 0.46, -0.3), Vector3(0.5, 0.46, 0.2), Vector3(0.42, 0.5, 0.4)], [0.07, 0.07, 0.06, 0.05], 8)
	k.pop()


## Steinquader, von dem man nur vorn und oben etwas sieht: So bleibt die Kammer dahinter frei.
static func _block(k: MeshKit, s: Vector3, left: bool, right: bool) -> void:
	var h := s * 0.5
	var f := [[Vector3.BACK, Vector3.RIGHT, Vector3.UP], [Vector3.UP, Vector3.RIGHT, Vector3.BACK]]
	if left:
		f.push_back([Vector3.LEFT, Vector3.UP, Vector3.BACK])
	if right:
		f.push_back([Vector3.RIGHT, Vector3.UP, Vector3.BACK])
	for e: Array in f:
		var first := k.v.size()
		for v: float in [-1.0, 1.0]:
			for u: float in [-1.0, 1.0]:
				k._vert((e[0] + e[1] * u + e[2] * v) * h, e[0])
		k._grid(first, 2, 2)


# --- Pyramidenbahn -------------------------------------------------------------------------------------------------

static func half(y: float) -> float:
	return PYR_R * (1.0 - y / PYR.y)


static func _pyramid(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 7, 6, TURK, F.HONEY)
	_floor(k, 7, 6)
	var c := Vector3(0, 0, PYR.z)
	# Stufen aus einzelnen Quadern
	var steps := 9
	var h := PYR.y / (steps + 1)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for s in steps:
		var r := half(s * h) - 0.04
		for side in 4:
			var b := Basis(Vector3.UP, side * PI * 0.5)
			var wide := r if side % 2 == 0 else r - 0.45      # vorn und hinten laufen über die Ecken
			var n := maxi(1, int(round(wide * 2.0 / 0.95)))
			var w := wide * 2.0 / n
			for i in n:
				var x := -wide + (i + 0.5) * w
				var tone := STONE.lerp(BRICK, 0.10 + rng.randf() * 0.24).lightened(s * 0.012)
				k.paint(tone, 0.08).push(c + b * Vector3(x, s * h + h * 0.5 + 0.08, r - 0.225), Vector3(0, side * 90, 0))
				_block(k, Vector3(w - 0.035, h - 0.03, 0.45), side % 2 == 0 and i == 0, side % 2 == 0 and i == n - 1)
				k.pop()
	# goldene Spitze
	var ty := steps * h + 0.06
	k.paint(F.GOLD, 0.8, 0.35).push(c + Vector3(0, ty, 0), Vector3(0, 45, 0)).lathe([Vector2(half(ty) * 1.36, 0), Vector2(half(ty) * 1.36, 0.08), Vector2(0, h * 1.5)], 4).pop()
	# innen: dunkle Kammer mit leuchtenden Zeichen, sichtbar nur für Mitfahrende
	for side in 4:
		var b := Basis(Vector3.UP, side * PI * 0.5)
		var first := k.v.size()
		k.paint(Color("7a5680"), 0.05, 0.06).lit(0.85)
		for e: Array in [[0.05, -1.0], [0.05, 1.0], [6.4, -1.0], [6.4, 1.0]]:
			var r2 := half(e[0]) - 0.10
			k._vert(c + b * Vector3(r2 * e[1], e[0], r2), b * Vector3(0, -0.4, -1).normalized())
		k._grid(first, 2, 2)
		for i in 12:
			var y := 1.3 + (i % 4) * 0.85
			var r3 := half(y) - 0.16
			var x := (-0.6 + (i / 4) * 0.6) * r3
			k.paint([F.GOLD, TURK.lightened(0.3), Color("ff9a6a")][i % 3], 0.3, 1.5).push(c + b * Vector3(x, y, r3), Vector3(-29, side * 90, 0))
			match (i + side) % 4:
				0: k.push(Vector3.ZERO, Vector3(90, 0, 0)).torus(0.13, 0.03, 12, 5).pop()
				1: k.push(Vector3.ZERO, Vector3(0, 0, 45)).rbox(Vector3(0.2, 0.2, 0.05), 0.02, 1).pop()
				2:
					k.rbox(Vector3(0.06, 0.32, 0.05), 0.02, 1)
					k.push(Vector3(0, 0.06, 0)).rbox(Vector3(0.24, 0.06, 0.05), 0.02, 1).pop()
				3: k.prism(MeshKit.star(5, 0.17, 0.08), 0.05)
			k.pop()
	k.paint(Color("8a6a5a"), 0.05, 0.05).lit(0.85).push(c + Vector3(0, 0.12, 0)).rbox(Vector3(7.4, 0.06, 7.4), 0.02, 1).pop()
	# Säule mit goldener Katze in der Mitte der Kammer
	k.paint(BRICK, 0.1).push(c).cyl(0.42, 1.5, 0.05, 14).pop()
	_cat(k, c + Vector3(0, 1.5, 0), 0.62, 0, F.GOLD)
	# Eingang links oben, Ausgang links unten: dunkle Tore im Rahmen
	var r := RidePath.of("pyramid")
	for f: float in [0.0, 1.0]:
		var best := 0.0
		for i in 400:      # wo die Bahn die Schräge kreuzt
			var s := r.length * i / 400.0
			var q := r.pos(s)
			var q2 := r.pos(s + r.length / 400.0)
			var out1 := maxf(absf(q.x), absf(q.z - PYR.z)) > half(q.y + 0.5)
			var out2 := maxf(absf(q2.x), absf(q2.z - PYR.z)) > half(q2.y + 0.5)
			if out1 != out2 and (out2 == (f > 0.5)):
				best = s
		var t := r.at(best + (-0.25 if f < 0.5 else 0.25))
		k.push(t.origin, Vector3(0, rad_to_deg(atan2(t.basis.z.x, t.basis.z.z)), 0))
		for g: float in [-1.0, 1.0]:
			k.paint(TURK, 0.3).push(Vector3(g * 0.92, 0.75, 0)).rbox(Vector3(0.3, 2.1, 0.7), 0.05, 1).pop()
			k.paint(F.GOLD, 0.7).push(Vector3(g * 0.92, 1.86, 0)).rbox(Vector3(0.38, 0.14, 0.78), 0.03, 1).pop()
		k.paint(STONE.lightened(0.1), 0.15).push(Vector3(0, 2.05, 0)).rbox(Vector3(2.4, 0.32, 0.8), 0.06, 1).pop()
		k.paint(F.GOLD, 0.8).push(Vector3(0, 2.4, 0)).sph(Vector3(0.24, 0.24, 0.12), 14, 9).pop()
		for g: float in [-1.0, 1.0]:
			k.paint(LAPIS, 0.4).push(Vector3(g * 0.55, 2.36, 0), Vector3(0, 0, g * 14)).sph(Vector3(0.42, 0.12, 0.07), 12, 7).pop()
		k.paint(DEEP, 0.0)
		for g: float in [-1.0, 1.0]:
			var first := k.v.size()
			for e: Array in [[-0.8, -0.3], [0.8, -0.3], [-0.8, 1.9], [0.8, 1.9]]:
				k._vert(Vector3(e[0], e[1], 0), Vector3(0, 0, g))
			k._grid(first, 2, 2)
		k.pop()
	# Gleis
	var back := RidePath.lay(o, "pyramid", k, func(k: MeshKit, r: RidePath) -> void:
		r.ribbon(k.paint(BRICK.darkened(0.18), 0.1), [Vector2(-0.34, -0.10), Vector2(0.34, -0.10)], 2)
		r.rails(k, 0.36, F.GOLD, F.TIMBER.darkened(0.1), 0.62), func(k: MeshKit, r: RidePath) -> void:
		for j in r.marks(2.5):
			var q := r.pos(j * 2.5)
			if q.y > 1.0:
				k.paint(STONE, 0.2).push(Vector3(q.x, 0, q.z)).lathe([Vector2(0.20, 0), Vector2(0.20, 0.14), Vector2(0.12, 0.22), Vector2(0.11, q.y - 0.12)], 9).pop()
				for i in 2:
					k.paint(RUBY, 0.4).push(Vector3(q.x, q.y * (0.4 + i * 0.35), q.z)).cyl(0.145, 0.22, 0.02, 9).pop(), 6.2)
	# Schauseite: verschlossenes Tor mit Auge, Katzen, Palmen, Fackeln
	var z := PYR.z + half(0.6) + 0.12
	k.push(Vector3(0, 0, z))
	k.paint(STONE.lightened(0.08), 0.12).push(Vector3(0, 0.95, 0.0)).rbox(Vector3(2.5, 1.9, 0.5), 0.07, 1).pop()
	k.paint(TURK, 0.3).push(Vector3(0, 0.8, 0.2)).rbox(Vector3(1.4, 1.5, 0.2), 0.05, 1).pop()
	for i in 4:
		k.paint(F.GOLD, 0.6).push(Vector3(0, 0.32 + i * 0.34, 0.31)).rbox(Vector3(1.3, 0.05, 0.05), 0.02, 1).pop()
	k.paint(F.CREAM, 0.3).push(Vector3(0, 1.0, 0.33)).sph(Vector3(0.36, 0.17, 0.05), 18, 9).pop()
	k.paint(LAPIS, 0.7).push(Vector3(0, 1.0, 0.37)).sph(Vector3(0.14, 0.14, 0.04), 14, 8).pop()
	k.paint(DEEP, 0.8).push(Vector3(0, 1.0, 0.40)).sph(Vector3(0.07, 0.08, 0.025), 10, 6).pop()
	_zigzag(k, Vector3(-1.2, 1.72, 0.28), Vector3(1.2, 1.72, 0.28), 0.13, 12, RUBY, TURK)
	k.pop()
	for g: float in [-1.0, 1.0]:
		_cat(k, Vector3(g * 2.1, 0.06, z + 0.16), 0.66, 0)
		G._palm(back, Vector3(g * 6.4, 0, -5.2), 3.2, 0.5, 90 + g * 90)
		_torch(k, Vector3(g * 1.5, 0.08, z + 0.42), 1.0)
	o["pyramid_base"] = k
	for ci in 3:
		k = MeshKit.new()
		var a: Color = [LAPIS, RUBY, TURK][ci]
		# Wagen als kleine Sphinx: Katzenkopf mit gestreiftem Tuch
		k.paint(SAND.darkened(0.06), 0.3).push(Vector3(0, 0.30, 0.0)).rbox(Vector3(0.86, 0.36, 1.36), 0.14, 3).pop()
		k.paint(a, 0.4).push(Vector3(0, 0.46, 0.02)).rbox(Vector3(0.92, 0.09, 1.42), 0.04, 1).pop()
		k.paint(DEEP, 0.1).push(Vector3(0, 0.49, -0.12)).rbox(Vector3(0.68, 0.06, 0.92), 0.02, 1).pop()
		for g: float in [-1.0, 1.0]:
			k.paint(SAND.darkened(0.06), 0.3).push(Vector3(g * 0.27, 0.20, 0.80)).sph(Vector3(0.14, 0.11, 0.28), 12, 8).pop()
		k.push(Vector3(0, 0.72, 0.60))
		for i in 6:            # Kopftuch
			var y := 0.16 - i * 0.09
			k.paint(a if i % 2 == 0 else F.GOLD, 0.4).push(Vector3(0, y, -0.03 - i * 0.012)).sph(Vector3(0.27 + i * 0.026, 0.075, 0.20 + i * 0.006), 16, 7).pop()
		k.paint(Color("f0c48c"), 0.25).push(Vector3(0, 0.02, 0.10)).sph(Vector3(0.225, 0.22, 0.17), 18, 12).pop()
		k.push(Vector3(0, -0.06, 0.25)).sph(Vector3(0.10, 0.065, 0.06), 12, 8).pop()
		k.paint(Color("a8545c"), 0.4).push(Vector3(0, -0.025, 0.31)).sph(Vector3(0.035, 0.025, 0.02), 8, 6).pop()
		for g: float in [-1.0, 1.0]:
			M.eye(k, Vector3(g * 0.095, 0.075, 0.235), 0.052)
			k.paint(Color("f0c48c"), 0.25).push(Vector3(g * 0.15, 0.24, 0.02), Vector3(0, 0, g * -16)).lathe([Vector2(0.09, 0), Vector2(0.06, 0.1), Vector2(0, 0.22)], 9).pop()
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.22, 0.17)).sph(Vector3(0.05, 0.08, 0.04), 9, 7).pop()
		k.pop()
		k.paint(a.lightened(0.15), 0.35).push(Vector3(0, 0.72, -0.60)).rbox(Vector3(0.80, 0.50, 0.12), 0.05, 2).pop()
		k.paint(F.GOLD, 0.7).rod(Vector3(-0.38, 0.72, 0.28), Vector3(0.38, 0.72, 0.28), 0.03)
		for g: float in [-1.0, 1.0]:
			for zz: float in [-0.42, 0.42]:
				k.paint(DEEP, 0.4).push(Vector3(g * 0.36, 0.09, zz), Vector3(0, 0, 90)).cyl(0.10, 0.07, 0.02, 12).pop()
		o["pyramid_car%d" % ci] = k


# --- Skarabäus-Karussell -------------------------------------------------------------------------------------------

static func _scarab(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, LAPIS, F.HONEY)
	_floor(k, 5, 5)
	k.push(Vector3(0, 0.08, -1.0))
	k.paint(BRICK.lightened(0.12), 0.12).cyl(3.72, 0.10, 0.04, 48)
	k.paint(SAND.lightened(0.1), 0.08).push(Vector3(0, 0.02, 0)).cyl(3.5, 0.11, 0.03, 48).pop()
	# Mosaik: Ringe aus Fliesen
	for ring: Array in [[3.32, 44, 0.17], [1.72, 26, 0.15]]:
		for i: int in ring[1]:
			var a := TAU * i / float(ring[1])
			k.paint([TURK, F.CREAM, LAPIS, F.HONEY][i % 4], 0.45).push(Vector3(cos(a) * ring[0], 0.135, sin(a) * ring[0]), Vector3(0, -rad_to_deg(a), 0)).rbox(Vector3(ring[2], 0.03, ring[0] * TAU / ring[1] * 0.82), 0.01, 1).pop()
	k.pop()
	for i in 4:
		var a := PI * 0.25 + i * PI * 0.5
		_torch(k, Vector3(cos(a) * 4.35, 0.06, -1.0 + sin(a) * 3.62), 1.25)
	o["scarab_base"] = k
	# Mitte: Sockel, Obelisk mit Zeichen, darauf die Sonne
	k = MeshKit.new()
	k.paint(BRICK, 0.12).push(Vector3(0, 0.02, 0)).cyl(1.15, 0.34, 0.06, 8).pop()
	k.paint(STONE.lightened(0.1), 0.12).push(Vector3(0, 0.34, 0)).cyl(0.92, 0.26, 0.05, 8).pop()
	k.paint(F.GOLD, 0.7).push(Vector3(0, 0.60, 0)).cyl(0.70, 0.07, 0.025, 8).pop()
	k.paint(STONE, 0.12).push(Vector3(0, 0.66, 0), Vector3(0, 45, 0)).lathe([Vector2(0.60, 0), Vector2(0.38, 2.5), Vector2(0.38, 2.5), Vector2(0, 2.95)], 4).pop()
	for side in 4:
		for i in 4:
			var y := 0.95 + i * 0.5
			var r := lerpf(0.425, 0.28, (y - 0.66) / 2.5)
			k.paint([TURK, RUBY, LAPIS][(i + side) % 3], 0.4).push(Basis(Vector3.UP, side * PI * 0.5) * Vector3(0, y, r), Vector3(-3, side * 90, 0))
			match (i + side) % 3:
				0: k.push(Vector3.ZERO, Vector3(90, 0, 0)).torus(0.10, 0.028, 12, 5).pop()
				1: k.rbox(Vector3(0.24, 0.07, 0.05), 0.02, 1)
				2: k.push(Vector3.ZERO, Vector3(0, 0, 45)).rbox(Vector3(0.15, 0.15, 0.05), 0.02, 1).pop()
			k.pop()
	k.push(Vector3(0, 3.95, 0))
	k.paint(F.HONEY, 0.5, 0.55).ball(0.52, 26)
	for i in 14:
		var a := TAU * i / 14
		k.paint(F.GOLD, 0.6, 0.45).push(Vector3(cos(a) * 0.60, sin(a) * 0.60, 0), Vector3(0, 0, rad_to_deg(a) - 90)).lathe([Vector2(0.10, 0), Vector2(0.05, 0.16), Vector2(0, 0.34 if i % 2 == 0 else 0.22)], 8).pop()
	for f: float in [1.0, -1.0]:
		k.push(Vector3.ZERO, Vector3(0, 0 if f > 0 else 180, 0))
		for g: float in [-1.0, 1.0]:
			M.eye(k, Vector3(g * 0.17, 0.10, 0.465), 0.085)
			k.paint(F.ROSE, 0.2).push(Vector3(g * 0.29, -0.08, 0.41)).sph(Vector3(0.075, 0.05, 0.03), 9, 6).pop()
		M.smile(k, Vector3(0, -0.13, 0.50), 0.15, 0.024, 0.05)
		k.pop()
	k.pop()
	o["scarab_mid"] = k
	for ci in 3:
		var a: Color = [LAPIS, TURK, Color("8a5cb0")][ci]
		k = MeshKit.new()
		k.paint(DEEP.lightened(0.16), 0.5).push(Vector3(0, 0.34, -0.10)).sph(Vector3(0.50, 0.24, 0.80), 20, 12).pop()
		for g: float in [-1.0, 1.0]:          # sechs Beinchen
			for z: float in [0.36, -0.10, -0.52]:
				k.tube([Vector3(g * 0.42, 0.30, z), Vector3(g * 0.68, 0.36, z + 0.03), Vector3(g * 0.76, 0.05, z + 0.10)], [0.055, 0.05, 0.035], 7)
		# Halsschild, Kopf, Horn
		k.paint(a, 0.75).push(Vector3(0, 0.46, 0.55)).sph(Vector3(0.47, 0.27, 0.30), 20, 12).pop()
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.46, 0.36), Vector3(78, 0, 0)).torus(0.43, 0.035, 26, 7).pop()
		k.paint(DEEP.lightened(0.2), 0.5).push(Vector3(0, 0.44, 0.90)).sph(Vector3(0.28, 0.22, 0.23), 18, 11).pop()
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.62, 0.95), Vector3(38, 0, 0)).lathe([Vector2(0.08, 0), Vector2(0.05, 0.16), Vector2(0, 0.34)], 9).pop()
		for g: float in [-1.0, 1.0]:
			M.eye(k, Vector3(g * 0.17, 0.53, 1.03), 0.095)
			k.paint(DEEP.lightened(0.2), 0.4).tube([Vector3(g * 0.14, 0.60, 0.98), Vector3(g * 0.26, 0.80, 1.10), Vector3(g * 0.40, 0.84, 1.20)], [0.025, 0.02, 0.018], 6)
			k.paint(F.HONEY, 0.4).push(Vector3(g * 0.42, 0.85, 1.21)).ball(0.05, 8).pop()
		M.smile(k, Vector3(0, 0.37, 1.10), 0.10, 0.018, 0.03)
		k.paint(F.CREAM, 0.25).push(Vector3(0, 0.55, -0.20)).rbox(Vector3(0.90, 0.10, 0.44), 0.04, 2).pop()
		k.push(Vector3(0, 0.78, -0.46)).rbox(Vector3(0.90, 0.42, 0.10), 0.045, 2).pop()
		k.paint(F.GOLD, 0.7).rod(Vector3(-0.38, 0.76, 0.22), Vector3(0.38, 0.76, 0.22), 0.03)
		o["scarab_car%d" % ci] = k
		for w in 2:           # Flügeldecken, Drehpunkt vorn am Halsschild
			var g := -1.0 + w * 2.0
			k = MeshKit.new()
			k.paint(a, 0.8).push(Vector3(g * 0.16, 0.10, -0.62), Vector3(0, g * -4, g * -20)).sph(Vector3(0.27, 0.13, 0.72), 18, 11).pop()
			for i in 3:
				k.paint(a.lightened(0.22), 0.8).tube([Vector3(g * (0.05 + i * 0.11), 0.235 - i * 0.045, -0.20), Vector3(g * (0.06 + i * 0.115), 0.245 - i * 0.05, -0.62), Vector3(g * (0.05 + i * 0.10), 0.19 - i * 0.045, -1.08)], 0.016, 5)
			o["scarab_wing%d%d" % [ci, w]] = k
	for w in 2:               # zarte Flügel darunter
		var g := -1.0 + w * 2.0
		k = MeshKit.new()
		k.paint(Color("f4e6c0"), 0.8, 0.25)
		k.push(Vector3(g * 0.62, 0.02, -0.18), Vector3(0, g * 14, 0)).sph(Vector3(0.66, 0.014, 0.30), 18, 6).pop()
		k.paint(F.GOLD, 0.6).tube([Vector3(0, 0.02, -0.10), Vector3(g * 0.6, 0.035, -0.10), Vector3(g * 1.22, 0.02, 0.0)], [0.022, 0.016, 0.008], 5)
		k.tube([Vector3(0, 0.02, -0.14), Vector3(g * 0.55, 0.03, -0.26), Vector3(g * 1.05, 0.02, -0.28)], [0.016, 0.012, 0.006], 5)
		o["scarab_veil%d" % w] = k


# --- Wunderlampe ---------------------------------------------------------------------------------------------------

static func _lamp(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 4, RUBY, F.HONEY)
	_floor(k, 5, 4)
	# Kissen und Teppich unter der Lampe
	k.paint(RUBY, 0.2).push(Vector3(0, 0.12, -1.5)).rbox(Vector3(7.4, 0.07, 4.4), 0.03, 1).pop()
	for i in 28:
		var x := -3.55 + i * 0.263
		k.paint([F.GOLD, TURK, F.CREAM][i % 3], 0.3).push(Vector3(x, 0.165, 0.50), Vector3(0, 45, 0)).rbox(Vector3(0.15, 0.03, 0.15), 0.01, 1).pop()
	k.push(Vector3(0, 0.15, -2.5))
	k.paint(LAPIS, 0.2).push(Vector3(0, 0.22, 0)).sph(Vector3(1.7, 0.30, 1.05), 26, 12).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(F.GOLD, 0.5).push(Vector3(g * 1.62, 0.22, 0.45)).ball(0.13, 10).pop()
	# die Lampe selbst
	k.push(Vector3(0, 0.42, 0), Vector3.ZERO, Vector3(1.28, 1, 0.92))
	k.paint(F.GOLD, 0.9).lathe([Vector2(0, 0), Vector2(0.62, 0), Vector2(0.58, 0.10), Vector2(0.24, 0.20), Vector2(0.26, 0.28), Vector2(0.72, 0.42), Vector2(0.95, 0.66), Vector2(0.90, 0.90), Vector2(0.60, 1.06), Vector2(0.40, 1.12), Vector2(0.42, 1.18), Vector2(0.34, 1.22), Vector2(0, 1.16)], 34)
	k.paint(RUBY, 0.7)
	for i in 12:
		var a := TAU * i / 12
		k.paint([RUBY, TURK][i % 2], 0.8).push(Vector3(cos(a) * 0.94, 0.68, sin(a) * 0.94)).sph(Vector3(0.08, 0.11, 0.08), 9, 7).pop()
	k.pop()
	k.paint(F.GOLD, 0.9).tube([Vector3(0.95, 0.98, 0), Vector3(1.55, 1.05, 0.02), Vector3(2.0, 1.36, 0.04), Vector3(2.42, 1.62, 0.05)], [0.34, 0.24, 0.17, 0.15], 14)
	k.push(Vector3(2.46, 1.64, 0.05), Vector3(0, 0, -52)).torus(0.15, 0.045, 16, 7).pop()
	k.tube([Vector3(-0.95, 1.22, 0), Vector3(-1.55, 1.62, 0), Vector3(-2.05, 1.35, 0), Vector3(-1.90, 0.92, 0), Vector3(-1.10, 0.86, 0)], [0.09, 0.10, 0.10, 0.09, 0.08], 10)
	k.pop()
	# Sternenbögen links und rechts
	for g: float in [-1.0, 1.0]:
		G._onion(k, Vector3(g * 4.25, 0, -3.1), 0.42, 2.7, TURK if g > 0 else RUBY, STONE.lightened(0.15))
		_torch(k, Vector3(g * 3.9, 0.06, 0.7), 1.1)
	o["genie_base"] = k
	# Rauchsäule: 1 m hoch, wird im Spiel gestreckt
	k = MeshKit.new()
	var smoke := Color("b48ad0")
	for tw in 3:
		var pts := []
		var rr := []
		for i in 25:
			var t := i / 24.0
			var a := t * TAU * 1.5 + tw * TAU / 3.0
			pts.push_back(Vector3(cos(a) * 0.17, t, sin(a) * 0.17))
			rr.push_back(0.25)
		k.paint(smoke.lerp(F.PEACH, tw * 0.28), 0.25, 0.12).tube(pts, rr, 11, false)
	o["genie_smoke"] = k
	# der Dschinni mit dem Tablett
	k = MeshKit.new()
	k.push(Vector3(0, 0.95, -2.45))
	var skin := smoke.lightened(0.10)
	k.paint(skin, 0.25, 0.08).push(Vector3(0, 0.0, 0)).lathe([Vector2(0, -0.42), Vector2(0.36, -0.36), Vector2(0.44, -0.12), Vector2(0.62, 0.10)], 26).pop()
	k.push(Vector3(0, 0.78, 0.04)).sph(Vector3(0.98, 0.86, 0.86), 32, 20).pop()                       # Kugelbauch
	k.paint(RUBY, 0.25).push(Vector3(0, 0.84, -0.09)).sph(Vector3(1.09, 0.88, 0.87), 32, 20).pop()    # Weste, vorn offen
	k.paint(skin.darkened(0.14), 0.2).push(Vector3(0, 0.62, 0.885)).sph(Vector3(0.05, 0.05, 0.03), 9, 6).pop()
	k.paint(F.GOLD, 0.8).push(Vector3(0, 0.16, 0.02)).torus(0.72, 0.11, 32, 9).pop()
	k.paint(TURK, 0.8, 0.2).push(Vector3(0, 0.17, 0.80)).sph(Vector3(0.17, 0.15, 0.07), 14, 9).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(F.GOLD, 0.7).push(Vector3(g * 0.93, 1.18, 0.0), Vector3(0, 0, g * -58)).torus(0.33, 0.05, 20, 7).pop()
		k.paint(skin, 0.25, 0.08).tube([Vector3(g * 0.78, 1.14, 0.0), Vector3(g * 1.34, 0.98, 0.22), Vector3(g * 1.76, 0.42, 0.72), Vector3(g * 1.94, -0.36, 1.50), Vector3(g * 1.88, -0.74, 2.02)], [0.34, 0.33, 0.30, 0.24, 0.20], 16)
		k.paint(F.GOLD, 0.8).push(Vector3(g * 1.94, -0.36, 1.50), Vector3(52, 0, g * 4)).torus(0.25, 0.07, 18, 7).pop()
		k.paint(skin, 0.25, 0.08).push(Vector3(g * 1.80, -0.84, 2.24)).sph(Vector3(0.30, 0.16, 0.34), 16, 10).pop()
	k.push(Vector3(0, 2.18, 0.10))                # großer Kopf
	k.paint(skin, 0.25, 0.08).sph(Vector3(0.88, 0.76, 0.76), 32, 20)
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.48, -0.26, 0.42)).sph(Vector3(0.30, 0.25, 0.24), 16, 11).pop()
		k.push(Vector3(g * 0.88, -0.04, 0.0), Vector3(0, 0, g * -50)).sph(Vector3(0.13, 0.26, 0.09), 14, 10).pop()
		k.paint(F.GOLD, 0.8).push(Vector3(g * 1.0, -0.30, 0.04), Vector3(90, 0, 0)).torus(0.11, 0.03, 16, 6).pop()
		k.paint(DEEP, 0.9, -0.01).push(Vector3(g * 0.31, 0.04, 0.70), Vector3(0, g * 22, 0)).sph(Vector3(0.125, 0.165, 0.05), 18, 12).pop()
		k.paint(Color.WHITE, 0.9, 0.3).push(Vector3(g * 0.31 + 0.045, 0.115, 0.755)).sph(Vector3(0.042, 0.042, 0.02), 9, 6).pop()
		k.paint(Color("6a4a7c"), 0.3).tube([Vector3(g * 0.17, 0.285, 0.66), Vector3(g * 0.32, 0.35, 0.62), Vector3(g * 0.48, 0.28, 0.555)], [0.025, 0.04, 0.02], 8)
		k.paint(F.ROSE, 0.2).push(Vector3(g * 0.55, -0.17, 0.61), Vector3(0, g * 38, 0)).sph(Vector3(0.14, 0.095, 0.04), 12, 8).pop()
		# gezwirbelter Schnurrbart
		k.paint(Color("6a4a7c"), 0.4).tube([Vector3(g * 0.02, -0.20, 0.82), Vector3(g * 0.17, -0.235, 0.80), Vector3(g * 0.33, -0.17, 0.745), Vector3(g * 0.41, -0.05, 0.71), Vector3(g * 0.345, 0.0, 0.735)], [0.045, 0.062, 0.045, 0.028, 0.012], 10)
		k.paint(skin, 0.25, 0.08)
	k.push(Vector3(0, -0.10, 0.80)).sph(Vector3(0.12, 0.10, 0.10), 14, 10).pop()
	k.paint(Color("8a3a50"), 0.2).push(Vector3(0, -0.375, 0.685), Vector3(-26, 0, 0)).sph(Vector3(0.21, 0.13, 0.05), 18, 10).pop()
	k.paint(Color("ef8f8c"), 0.2).push(Vector3(0, -0.43, 0.70), Vector3(-26, 0, 0)).sph(Vector3(0.12, 0.055, 0.04), 12, 7).pop()
	k.paint(Color.WHITE, 0.3).push(Vector3(0, -0.315, 0.725), Vector3(-26, 0, 0)).sph(Vector3(0.155, 0.035, 0.035), 12, 6).pop()
	# Turban aus Wickelbahnen
	k.paint(F.CREAM, 0.2).push(Vector3(0, 0.60, -0.06)).sph(Vector3(0.90, 0.50, 0.80), 28, 14).pop()
	for i in 5:
		k.paint([F.HONEY, F.CREAM][i % 2], 0.2).push(Vector3(0, 0.44 + i * 0.11, -0.05), Vector3(-6, 0, [13, -12, 10, -9, 6][i]), Vector3(1, 1, 0.88)).torus(0.84 - i * i * 0.028, 0.105, 34, 9).pop()
	k.paint(F.GOLD, 0.85).push(Vector3(0, 0.66, 0.76), Vector3(82, 0, 0)).torus(0.17, 0.045, 20, 7).pop()
	k.paint(RUBY, 0.9, 0.25).push(Vector3(0, 0.66, 0.78)).sph(Vector3(0.14, 0.15, 0.07), 14, 9).pop()
	k.paint(TURK, 0.4).tube([Vector3(0, 0.80, 0.74), Vector3(0.03, 1.14, 0.70), Vector3(0.14, 1.42, 0.46), Vector3(0.20, 1.40, 0.24)], [0.03, 0.12, 0.09, 0.015], 10)
	k.pop()
	k.pop()
	# Tablett mit zwei Bänken
	k.push(Vector3(0, 0.02, -0.25))
	k.paint(F.GOLD, 0.8).push(Vector3.ZERO, Vector3.ZERO, Vector3(1.55, 1, 1)).cyl(1.22, 0.10, 0.04, 40).pop()
	k.push(Vector3(0, 0.10, 0), Vector3.ZERO, Vector3(1.55, 1, 1)).torus(1.20, 0.06, 40, 8).pop()
	k.paint(TURK, 0.3).push(Vector3(0, 0.08, 0), Vector3.ZERO, Vector3(1.55, 1, 1)).cyl(1.06, 0.05, 0.02, 40).pop()
	for row in 2:
		var z := -0.52 + row * 0.92
		var w := 2.5
		var up := [0.30, 0.0][row] as float
		k.push(Vector3(0, up, 0))
		if up > 0.0:
			k.paint(F.GOLD, 0.6).push(Vector3(0, -0.06, z)).rbox(Vector3(w, 0.30, 0.74), 0.05, 1).pop()
		k.paint([RUBY, LAPIS][row], 0.25).push(Vector3(0, 0.36, z)).rbox(Vector3(w, 0.14, 0.44), 0.06, 2).pop()
		k.push(Vector3(0, 0.62, z - 0.24)).rbox(Vector3(w, 0.44, 0.12), 0.055, 2).pop()
		k.paint(F.GOLD, 0.7).push(Vector3(0, 0.20, z)).rbox(Vector3(w - 0.2, 0.2, 0.32), 0.04, 1).pop()
		k.rod(Vector3(-w * 0.5, 0.72, z + 0.36), Vector3(w * 0.5, 0.72, z + 0.36), 0.03)
		for g: float in [-1.0, 1.0]:
			k.rod(Vector3(g * w * 0.5, 0.72, z + 0.36), Vector3(g * w * 0.5, 0.36, z + 0.02), 0.03)
		k.pop()
	k.pop()
	o["genie_djinn"] = k


# --- Super und Mega ------------------------------------------------------------------------------------------------

static func _more(o: Dictionary) -> void:
	var k := G._new(o, "pyramid_2")
	for g: float in [-1.0, 1.0]:           # Obelisken und Fackelreihe
		k.paint(STONE.lightened(0.06), 0.12).push(Vector3(g * 3.35, 0.08, 2.05), Vector3(0, 45, 0)).lathe([Vector2(0.52, 0), Vector2(0.52, 0.2), Vector2(0.36, 0.26), Vector2(0.24, 3.3), Vector2(0, 3.7)], 4).pop()
		k.paint(F.GOLD, 0.8, 0.3).push(Vector3(g * 3.35, 3.36, 2.05), Vector3(0, 45, 0)).lathe([Vector2(0.26, 0), Vector2(0, 0.46)], 4).pop()
		for i in 5:
			k.paint([RUBY, TURK, LAPIS][i % 3], 0.4).push(Vector3(g * 3.35, 0.8 + i * 0.5, 2.05 + 0.25 - i * 0.022)).rbox(Vector3(0.17, 0.12, 0.05), 0.02, 1).pop()
		_torch(k, Vector3(g * 6.5, 0.06, 1.2), 1.4)
		_torch(k, Vector3(g * 6.5, 0.06, -1.8), 1.4)
	k = G._new(o, "pyramid_3")              # Sonnenscheibe über der Spitze, zwei kleine Pyramiden
	k.push(Vector3(0, 9.4, PYR.z))
	k.paint(F.HONEY, 0.6, 0.8).sph(Vector3(0.85, 0.85, 0.26), 30, 18)
	k.paint(F.GOLD, 0.85, 0.3).push(Vector3.ZERO, Vector3(90, 0, 0)).torus(0.92, 0.12, 34, 8).pop()
	for g: float in [-1.0, 1.0]:
		for i in 6:
			k.paint([LAPIS, F.GOLD, TURK][i % 3], 0.5, 0.15).push(Vector3(g * (1.15 + i * 0.36), 0.10 + i * 0.10, 0), Vector3(0, 0, g * (-58 + i * 4))).sph(Vector3(0.16, 0.66 - i * 0.06, 0.07), 12, 9).pop()
	k.pop()
	k.paint(F.GOLD, 0.7).push(Vector3(0, 7.7, PYR.z)).cyl(0.12, 0.95, 0.03, 10).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(STONE.lightened(0.05), 0.1).push(Vector3(g * 6.05, 0.05, -5.15), Vector3(0, 45, 0)).lathe([Vector2(1.05, 0), Vector2(0.26, 1.55)], 4).pop()
		k.paint(F.GOLD, 0.8, 0.3).push(Vector3(g * 6.05, 1.60, -5.15), Vector3(0, 45, 0)).lathe([Vector2(0.27, 0), Vector2(0, 0.5)], 4).pop()

	k = G._new(o, "scarab_2")
	for i in 6:
		var a := TAU * i / 6 + PI / 6
		var p := Vector3(cos(a) * 4.45, 0, -1.0 + sin(a) * 3.7)
		if p.z > 2.0 and absf(p.x) < 2.2:
			continue
		k.paint(STONE.lightened(0.08), 0.15).push(p).lathe([Vector2(0.24, 0), Vector2(0.24, 0.18), Vector2(0.15, 0.28), Vector2(0.13, 2.5), Vector2(0.27, 2.85), Vector2(0.27, 2.95), Vector2(0, 2.95)], 12).pop()
		for j in 4:
			k.paint([RUBY, TURK][j % 2], 0.4).push(p + Vector3(0, 0.55 + j * 0.5, 0)).torus(0.15, 0.04, 14, 6).pop()
		k.paint(F.GOLD, 0.8, 0.2).push(p + Vector3(0, 3.14, 0)).ball(0.2, 12).pop()
	k = G._new(o, "scarab_3")
	for i in 2:
		var g := -1.0 + i * 2.0
		_cat(k, Vector3(g * 4.15, 0.05, 2.25), 1.05, 0)
	k.push(Vector3(0, 0, -5.0))               # Tempelwand
	for g: float in [-1.0, 1.0]:
		k.paint(STONE, 0.12).push(Vector3(g * 2.55, 1.75, 0.34)).rbox(Vector3(2.5, 3.4, 0.7), 0.08, 2).pop()
		k.paint(F.GOLD, 0.7).push(Vector3(g * 2.55, 3.55, 0.34)).rbox(Vector3(2.8, 0.22, 0.95), 0.06, 1).pop()
		_zigzag(k, Vector3(g * 2.55 - 1.15, 3.1, 0.70), Vector3(g * 2.55 + 1.15, 3.1, 0.70), 0.17, 9, RUBY, TURK)
		k.paint(LAPIS, 0.4).push(Vector3(g * 2.55, 1.7, 0.70)).sph(Vector3(0.62, 0.30, 0.05), 20, 9).pop()
		k.paint(F.CREAM, 0.4).push(Vector3(g * 2.55, 1.7, 0.73)).sph(Vector3(0.48, 0.20, 0.05), 20, 9).pop()
		k.paint(DEEP, 0.8).push(Vector3(g * 2.55, 1.7, 0.77)).sph(Vector3(0.17, 0.18, 0.04), 14, 8).pop()
	k.paint(STONE.lightened(0.06), 0.12).push(Vector3(0, 2.75, 0.34)).rbox(Vector3(2.7, 0.55, 0.6), 0.07, 1).pop()
	k.paint(F.HONEY, 0.6, 0.6).push(Vector3(0, 3.65, 0.34)).sph(Vector3(0.55, 0.55, 0.18), 24, 14).pop()
	k.pop()

	k = G._new(o, "genie_2")
	for g: float in [-1.0, 1.0]:
		G._onion(k, Vector3(g * 2.9, 0, -3.45), 0.55, 3.7, F.HONEY, STONE.lightened(0.12))
		k.paint(F.GOLD, 0.8).push(Vector3(g * 3.0, 0.28, -0.6)).sph(Vector3(0.55, 0.22, 0.45), 14, 8).pop()   # Goldhaufen
		for i in 14:
			var a := i * 2.4
			k.paint([F.GOLD, F.HONEY, RUBY, TURK][0 if i % 4 else 2 + (i / 4) % 2], 0.85).push(Vector3(g * 3.0 + cos(a) * 0.5 * (1.0 - i * 0.03), 0.34 + (i % 3) * 0.07, -0.6 + sin(a) * 0.42), Vector3(70 + i * 9, i * 40, 0)).cyl(0.12, 0.035, 0.01, 10).pop()
	G._line(k, Vector3(-2.9, 4.1, -3.2), Vector3(2.9, 4.1, -3.2), 0.5)
	k = G._new(o, "genie_3")
	for g: float in [-1.0, 1.0]:
		G._onion(k, Vector3(g * 4.3, 0, -3.35), 0.62, 5.6, RUBY if g > 0 else TURK, STONE.lightened(0.15))
		G._line(k, Vector3(g * 4.3, 6.8, -3.3), Vector3(g * 4.2, 1.6, 0.7), 0.4)
	for i in 9:
		var t := i / 8.0
		k.paint(F.HONEY, 0.5, 0.9).push(Vector3(lerpf(-4.3, 4.3, t), 7.6 + sin(t * PI) * 1.3, -3.4), Vector3(0, 0, i * 20)).prism(MeshKit.star(5, 0.24 + 0.1 * sin(t * PI), 0.12), 0.08).pop()
