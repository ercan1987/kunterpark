class_name ModelsDesert2
extends RefCounted
## Noch fünf eigene Bahnen der Sandkorn-Insel: Schlangentanz, Oasenboote, Sandwirbel, Kaktushüpfer, Fennek-Höhle.
## Die Zimmer der Höhle stehen in HouseRooms (n_…), ihre Hüllen und Bewohner hier.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const D := preload("res://scripts/gfx/models_desert.gd")
const DD := preload("res://scripts/gfx/dress_desert.gd")
const H := preload("res://scripts/gfx/models_house.gd")
const FOX := Color("e9b878")
const PALE := Color("fff1dc")
const PINK := Color("f3b7a2")
const NOSE := Color("4a3436")
const WATER := Color("58c4d6")
const CACT := Color("5fa35c")
const BOWL := [Vector2(4.05, 1.62), Vector2(3.5, 1.40), Vector2(2.6, 0.98), Vector2(1.7, 0.62), Vector2(1.0, 0.36), Vector2(0.5, 0.24)]   ## Sandtrichter: Abstand und Höhe


static func add(o: Dictionary) -> void:
	_snake(o)
	_oasis(o)
	_funnel(o)
	_cactus(o)
	_cave(o)
	_fox_people(o)
	_rooms(o)
	_more(o)


static func _egg(k: MeshKit, p: Vector3, r: Vector3, c: Color, rot := Vector3.ZERO, gloss := 0.2, seg := 16) -> void:
	k.paint(c, gloss).push(p, rot).sph(r, seg, maxi(5, seg * 2 / 3)).pop()


## Höhe des Sandtrichters im Abstand r von der Mitte
static func bowl(r: float) -> float:
	for i in BOWL.size() - 1:
		if r >= BOWL[i + 1].x:
			return lerpf(BOWL[i + 1].y, BOWL[i].y, clampf((r - BOWL[i + 1].x) / (BOWL[i].x - BOWL[i + 1].x), 0.0, 1.2))
	return BOWL[-1].y


# --- Schlangentanz ---------------------------------------------------------------------------------------------------

const SNAKE := Color("58a86a")
const BELLY := Color("f4dc9a")

static func _snake(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, D.TURK, D.RUBY)
	D._floor(k, 5, 5)
	k.push(Vector3(0, 0.08, -1.0))
	k.paint(D.BRICK.lightened(0.15), 0.1).cyl(3.85, 0.08, 0.03, 48)
	k.paint(D.SAND.lightened(0.12), 0.08).push(Vector3(0, 0.02, 0)).cyl(3.62, 0.08, 0.03, 48).pop()
	for i in 40:          # Rautenband
		var a := TAU * i / 40.0
		k.paint([D.RUBY, F.HONEY, D.TURK, F.CREAM][i % 4], 0.4).push(Vector3(cos(a) * 1.75, 0.105, sin(a) * 1.75), Vector3(0, -rad_to_deg(a) + 45, 0)).rbox(Vector3(0.18, 0.03, 0.18), 0.01, 1).pop()
	# Korb des Flötenspielers
	k.paint(D.BRICK.lightened(0.08), 0.1).lathe([Vector2(0, 0), Vector2(0.95, 0), Vector2(1.18, 0.25), Vector2(1.22, 0.55), Vector2(1.05, 0.80), Vector2(1.12, 0.90), Vector2(1.0, 0.92), Vector2(0.9, 0.78), Vector2(0, 0.74)], 26)
	for q in 3:
		for i in 24:
			var a := TAU * (i + 0.5 * (q % 2)) / 24.0
			var r: float = [1.12, 1.24, 1.16][q]
			k.paint([D.BRICK.lightened(0.28), D.BRICK.darkened(0.06)][(i + q) % 2], 0.1).push(Vector3(cos(a) * r, 0.20 + q * 0.22, sin(a) * r), Vector3(0, -rad_to_deg(a), 0)).rbox(Vector3(0.05, 0.17, 0.27), 0.02, 1).pop()
	k.paint(D.RUBY, 0.3).push(Vector3(0, 0.90, 0)).torus(1.08, 0.06, 28, 6).pop()
	k.paint(D.RUBY, 0.2).push(Vector3(0, 0.82, 0)).sph(Vector3(0.86, 0.14, 0.86), 22, 8).pop()
	k.pop()
	for i in 4:
		var a := PI * 0.25 + i * PI * 0.5
		D._torch(k, Vector3(cos(a) * 4.45, 0.06, -1.0 + sin(a) * 3.75), 1.2)
	o["snake_base"] = k
	# Erdmännchen mit Flöte, wippt im Takt
	k = MeshKit.new()
	var fur := Color("c99a66")
	_egg(k, Vector3(0, 0.55, 0), Vector3(0.36, 0.62, 0.32), fur, Vector3.ZERO, 0.2, 20)
	_egg(k, Vector3(0, 0.50, 0.12), Vector3(0.25, 0.46, 0.24), PALE)
	_egg(k, Vector3(0, 1.32, 0.02), Vector3(0.34, 0.31, 0.31), fur, Vector3.ZERO, 0.2, 20)
	_egg(k, Vector3(0, 1.24, 0.24), Vector3(0.19, 0.14, 0.17), PALE)
	_egg(k, Vector3(0, 1.30, 0.40), Vector3(0.06, 0.045, 0.045), NOSE, Vector3.ZERO, 0.6, 9)
	for g: float in [-1.0, 1.0]:
		_egg(k, Vector3(g * 0.15, 1.38, 0.22), Vector3(0.10, 0.09, 0.07), Color("6b4a38"), Vector3(0, g * 24, g * -20), 0.2, 12)
		M.eye(k, Vector3(g * 0.145, 1.385, 0.265), 0.055)
		_egg(k, Vector3(g * 0.33, 1.42, -0.04), Vector3(0.05, 0.08, 0.07), Color("6b4a38"), Vector3.ZERO, 0.2, 9)
		k.paint(fur, 0.2).tube([Vector3(g * 0.30, 0.86, 0.04), Vector3(g * 0.42, 0.78, 0.28), Vector3(g * 0.10, 0.96, 0.56 + g * 0.1)], [0.09, 0.08, 0.06], 8)
		_egg(k, Vector3(g * 0.2, 0.06, 0.26), Vector3(0.13, 0.07, 0.22), fur, Vector3.ZERO, 0.2, 10)
	k.push(Vector3(0, 1.42, 0))
	DD.turban(k, D.LAPIS, 0.33)
	k.pop()
	k.paint(F.TIMBER, 0.4).tube([Vector3(0, 1.17, 0.40), Vector3(0, 0.98, 0.66), Vector3(0, 0.78, 0.96)], [0.035, 0.045, 0.05], 9)
	k.paint(F.GOLD, 0.8).push(Vector3(0, 0.98, 0.66), Vector3(38, 0, 0)).sph(Vector3(0.10, 0.14, 0.10), 12, 8).pop()
	k.push(Vector3(0, 0.76, 0.985), Vector3(128, 0, 0)).lathe([Vector2(0.05, 0), Vector2(0.11, 0.09), Vector2(0.10, 0.10), Vector2(0, 0.03)], 12).pop()
	o["snake_piper"] = k
	for ci in 2:          # Körperstücke mit zwei Sitzen
		k = MeshKit.new()
		var c: Color = [SNAKE, SNAKE.lerp(D.TURK, 0.45)][ci]
		_body_bit(k, c, 0.56, 0.98, ci)
		k.paint(D.RUBY, 0.25).push(Vector3(0, 0.98, -0.06)).rbox(Vector3(1.0, 0.10, 0.66), 0.045, 2).pop()
		k.paint(D.RUBY.lightened(0.08), 0.25).push(Vector3(0, 1.24, -0.38), Vector3(-8, 0, 0)).rbox(Vector3(1.0, 0.52, 0.12), 0.055, 2).pop()
		k.paint(F.GOLD, 0.7).rod(Vector3(-0.42, 1.24, 0.34), Vector3(0.42, 1.24, 0.34), 0.03)
		for g: float in [-1.0, 1.0]:
			k.tube([Vector3(g * 0.42, 1.24, 0.34), Vector3(g * 0.47, 1.08, 0.38), Vector3(g * 0.46, 0.88, 0.34)], 0.03, 6)
			_egg(k, Vector3(g * 0.5, 1.04, -0.06), Vector3(0.05, 0.05, 0.36), F.GOLD, Vector3.ZERO, 0.7, 9)
		o["snake_bit%d" % ci] = k
	# Kopf auf langem Hals
	k = MeshKit.new()
	_body_bit(k, SNAKE, 0.55, 0.95, 0)
	k.paint(SNAKE, 0.35).tube([Vector3(0, 0.55, 0.1), Vector3(0, 0.85, 0.75), Vector3(0, 1.45, 1.02), Vector3(0, 2.05, 0.85), Vector3(0, 2.45, 0.95)], [0.52, 0.48, 0.40, 0.36, 0.34], 18)
	k.paint(BELLY, 0.3).tube([Vector3(0, 0.62, 0.95), Vector3(0, 1.1, 1.26), Vector3(0, 1.6, 1.29), Vector3(0, 2.05, 1.08)], [0.22, 0.24, 0.22, 0.18], 12)
	for i in 5:
		k.paint([F.HONEY, D.RUBY][i % 2], 0.4).push(Vector3(0, 0.98 + i * 0.27, [0.40, 0.55, 0.58, 0.50, 0.46][i] - 0.02), Vector3(12, 0, 45)).rbox(Vector3(0.22, 0.22, 0.12), 0.03, 1).pop()
	k.push(Vector3(0, 2.62, 1.12))
	_egg(k, Vector3.ZERO, Vector3(0.60, 0.44, 0.68), SNAKE, Vector3.ZERO, 0.4, 26)
	_egg(k, Vector3(0, -0.13, 0.16), Vector3(0.52, 0.27, 0.58), BELLY, Vector3.ZERO, 0.3, 22)
	for g: float in [-1.0, 1.0]:
		_egg(k, Vector3(g * 0.27, 0.33, 0.24), Vector3(0.20, 0.20, 0.18), SNAKE, Vector3.ZERO, 0.4, 14)
		M.eye(k, Vector3(g * 0.28, 0.36, 0.34), 0.15)
		_egg(k, Vector3(g * 0.42, -0.02, 0.48), Vector3(0.11, 0.07, 0.05), Color("ef9a8a"), Vector3(0, g * 34, 0), 0.2, 10)
		k.paint(SNAKE.darkened(0.35), 0.3).push(Vector3(g * 0.09, 0.12, 0.655)).ball(0.022, 6).pop()
	M.smile(k, Vector3(0, -0.10, 0.70), 0.26, 0.028, 0.16)
	k.paint(D.RUBY, 0.4).tube([Vector3(0, -0.14, 0.70), Vector3(0, -0.20, 0.92), Vector3(0.02, -0.17, 1.02)], [0.035, 0.028, 0.02], 6)
	for g: float in [-1.0, 1.0]:
		k.tube([Vector3(0.02, -0.17, 1.02), Vector3(g * 0.07, -0.13, 1.12)], [0.02, 0.008], 5)
	k.push(Vector3(0, 0.24, -0.10), Vector3(-14, 0, 0))
	DD.turban(k, D.RUBY, 0.40)
	k.pop()
	k.pop()
	o["snake_head"] = k
	# Schwanz mit goldener Rassel
	k = MeshKit.new()
	k.paint(SNAKE.lerp(D.TURK, 0.45), 0.35).tube([Vector3(0, 0.52, 0.75), Vector3(0, 0.50, 0.1), Vector3(0, 0.46, -0.5), Vector3(0, 0.62, -0.95), Vector3(0, 0.95, -1.15)], [0.54, 0.48, 0.32, 0.18, 0.11], 16)
	for i in 4:
		_egg(k, Vector3(0, 1.04 + i * 0.13, -1.18 - i * 0.02), Vector3(0.17 - i * 0.03, 0.085, 0.17 - i * 0.03), F.GOLD, Vector3(-8, 0, 0), 0.8, 12)
	o["snake_tail"] = k


## Schlangenstück entlang z, mit hellem Bauch und Rauten.
static func _body_bit(k: MeshKit, c: Color, r: float, half: float, shift: int) -> void:
	k.paint(c, 0.35).push(Vector3(0, 0.55, 0)).sph(Vector3(r, r * 0.92, half), 24, 14).pop()
	k.paint(BELLY, 0.3).push(Vector3(0, 0.44, 0)).sph(Vector3(r * 0.93, r * 0.86, half * 0.97), 24, 12).pop()
	for g: float in [-1.0, 1.0]:
		for i in 3:
			k.paint([F.HONEY, D.RUBY, F.HONEY][(i + shift) % 3], 0.4).push(Vector3(g * (r - 0.02 - absf(i - 1.0) * 0.045), 0.66, (i - 1) * 0.42), Vector3(0, g * 90, 0)).push(Vector3.ZERO, Vector3(-14, 0, 45)).rbox(Vector3(0.21, 0.21, 0.07), 0.02, 1).pop().pop()


# --- Oasenboote ------------------------------------------------------------------------------------------------------

static func _oasis(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 7, 6, D.TURK, F.HONEY)
	D._floor(k, 7, 6)
	var back := RidePath.lay(o, "oasis", k, func(k: MeshKit, r: RidePath) -> void:
		k.paint(D.STONE.lightened(0.05), 0.12)
		r.ribbon(k, [Vector2(-0.98, -0.42), Vector2(-0.94, 0.34), Vector2(-0.72, 0.34), Vector2(-0.70, 0.0)])
		r.ribbon(k, [Vector2(0.70, 0.0), Vector2(0.72, 0.34), Vector2(0.94, 0.34), Vector2(0.98, -0.42)])
		k.paint(D.BRICK, 0.1)
		r.ribbon(k, [Vector2(0.98, -0.42), Vector2(-0.98, -0.42)], 2)
		k.paint(WATER, 0.95, 0.15).lit(0.85)
		r.ribbon(k, [Vector2(-0.71, 0.10), Vector2(0.71, 0.10)])
		for i in r.marks(0.9):           # Fliesen auf dem Rand
			var t := r.at(i * 0.9)
			var side := Vector3(t.basis.x.x, 0, t.basis.x.z).normalized()
			var tl := (Basis(side, t.basis.z.cross(side).normalized(), t.basis.z.normalized()) * Basis(Vector3.UP, PI / 4)).orthonormalized().get_euler() * (180.0 / PI)
			for g: float in [-1.0, 1.0]:
				k.paint([D.TURK, F.CREAM, D.LAPIS][i % 3], 0.4).push(t.origin + Vector3(t.basis.x.x, 0, t.basis.x.z).normalized() * g * 0.83 + Vector3.UP * 0.35, tl).rbox(Vector3(0.16, 0.04, 0.16), 0.01, 1).pop(), func(k: MeshKit, r: RidePath) -> void:
		r.posts(k, D.STONE, D.BRICK, 1.7, 0.95, 0.17), 8.1)
	# Teich in der Mitte mit Quelle, Palmen und einem trinkenden Kamel
	k.push(Vector3(0.2, 0, -1.3))
	k.paint(D.SAND.darkened(0.05), 0.08).push(Vector3(0, 0.08, 0)).sph(Vector3(4.2, 0.36, 2.5), 32, 10).pop()
	k.paint(WATER, 0.95, 0.2).lit(0.85).push(Vector3(0.3, 0.36, 0.25)).sph(Vector3(2.5, 0.12, 1.45), 30, 8).pop()
	for i in 13:
		var a := TAU * i / 13.0
		_egg(k, Vector3(0.3 + cos(a) * 2.5, 0.40, 0.25 + sin(a) * 1.45), Vector3(0.30, 0.17, 0.24), D.STONE.darkened(0.05 * (i % 3)), Vector3(0, i * 47, 0), 0.1, 9)
	for i in 5:
		var a := i * 2.3
		var p := Vector3(0.3 + cos(a) * 1.5, 0.49, 0.25 + sin(a) * 0.85)
		k.paint(Color("6fae5e"), 0.4).push(p).cyl(0.26, 0.03, 0.01, 12).pop()
		if i % 2 == 0:
			for q in 6:
				_egg(k, p + Vector3(cos(q * TAU / 6) * 0.09, 0.09, sin(q * TAU / 6) * 0.09), Vector3(0.05, 0.11, 0.05), Color("f7a8c0"), Vector3(sin(q * TAU / 6) * 30, 0, -cos(q * TAU / 6) * 30), 0.3, 7)
			_egg(k, p + Vector3(0, 0.10, 0), Vector3.ONE * 0.06, F.HONEY, Vector3.ZERO, 0.4, 8)
	for e: Array in [[Vector3(-2.7, 0.2, -1.2), 3.6, 0.7, 20.0], [Vector3(-2.2, 0.2, -0.4), 2.7, 0.5, 200.0], [Vector3(2.9, 0.2, -1.1), 3.3, 0.6, 150.0], [Vector3(3.3, 0.2, 0.2), 2.4, 0.5, 10.0]]:
		G._palm(k, e[0], e[1], e[2], e[3])
		G._bush(k, e[0] + Vector3(0.3, 0.0, 0.35), 0.6, [D.RUBY, F.HONEY, Color("f7a8c0")][int(e[3]) % 3])
	k.pop()
	# Lehmbogen über der höchsten Stelle, mit Schöpfrad-Wasserfall
	var r := RidePath.of("oasis")
	var top := r.pos(r.length * 0.52)
	var front := k                                 # der Bogen gehört zum Rückstück
	k = back
	k.push(Vector3(top.x, 0, top.z))
	for g: float in [-1.0, 1.0]:
		k.paint(DD.CLAY, 0.1).push(Vector3(0, 0, g * 1.25)).lathe([Vector2(0.36, 0), Vector2(0.36, 0.2), Vector2(0.28, 0.3), Vector2(0.24, top.y + 1.7), Vector2(0.34, top.y + 1.85), Vector2(0.34, top.y + 2.0), Vector2(0, top.y + 2.0)], 14).pop()
		DD._dome(k, Vector3(0, top.y + 2.22, g * 1.25), 0.34, [D.RUBY, D.TURK][int(g > 0)])
	k.paint(DD.CLAY, 0.1).push(Vector3(0, top.y + 1.72, 0)).rbox(Vector3(0.5, 0.34, 2.6), 0.08, 2).pop()
	for i in 5:
		DD.lantern(k, Vector3(0, top.y + 1.52, -0.8 + i * 0.4), 0.55)
	k.pop()
	k = front
	o["oasis_base"] = k
	for ci in 3:           # Schilfboot mit hochgezogenem Bug und Heck
		k = MeshKit.new()
		var c: Color = [D.RUBY, D.LAPIS, F.HONEY][ci]
		var reed := Color("d8b268")
		for i in 5:
			var x := (i - 2) * 0.19
			var sq := 1.0 - absf(x) * 0.5
			k.paint(reed.lightened(0.07 * (i % 2)), 0.15).tube([Vector3(x * 0.25, 1.05, -1.38), Vector3(x * 0.5, 0.62, -1.26), Vector3(x * 0.9, 0.24, -0.86), Vector3(x, 0.12 + absf(x) * 0.25, 0), Vector3(x * 0.9, 0.24, 0.86), Vector3(x * 0.5, 0.66, 1.28), Vector3(x * 0.25, 1.16, 1.36)], [0.05, 0.09, 0.14 * sq, 0.155, 0.14 * sq, 0.09, 0.05], 9)
		for g: float in [-1.0, 1.0]:
			k.paint(reed.darkened(0.06), 0.15).tube([Vector3(g * 0.10, 0.60, -1.20), Vector3(g * 0.42, 0.40, -0.72), Vector3(g * 0.52, 0.36, 0), Vector3(g * 0.42, 0.40, 0.72), Vector3(g * 0.10, 0.62, 1.22)], [0.05, 0.09, 0.10, 0.09, 0.05], 8)
			for z: float in [-0.95, -0.35, 0.35, 0.95]:
				k.paint(c, 0.3).push(Vector3(g * lerpf(0.54, 0.34, absf(z)), 0.36 + absf(z) * 0.10, z)).torus(0.10, 0.035, 10, 5).pop()
		k.paint(c, 0.3).push(Vector3(0, 0.34, 0.34)).rbox(Vector3(0.84, 0.10, 0.34), 0.04, 1).pop().push(Vector3(0, 0.34, -0.40)).rbox(Vector3(0.84, 0.10, 0.34), 0.04, 1).pop()
		k.paint(c.lightened(0.1), 0.3).push(Vector3(0, 0.58, 0.14)).rbox(Vector3(0.80, 0.34, 0.07), 0.03, 1).pop().push(Vector3(0, 0.58, -0.62)).rbox(Vector3(0.80, 0.34, 0.07), 0.03, 1).pop()
		# Entenkopf als Bug
		_egg(k, Vector3(0, 1.30, 1.36), Vector3(0.19, 0.18, 0.21), [Color("f7f0dd"), D.TURK, Color("f2a45c")][ci], Vector3.ZERO, 0.3, 14)
		_egg(k, Vector3(0, 1.26, 1.60), Vector3(0.10, 0.05, 0.14), Color("f0a04b"), Vector3.ZERO, 0.4, 10)
		for g: float in [-1.0, 1.0]:
			M.eye(k, Vector3(g * 0.11, 1.36, 1.49), 0.05)
		o["oasis_boat%d" % ci] = k


# --- Sandwirbel ------------------------------------------------------------------------------------------------------

static func _funnel(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, D.LAPIS, F.HONEY)
	D._floor(k, 5, 5)
	k.push(Vector3(0, 0, -1.0))
	# Außenwand aus Lehmziegeln, innen der Sandtrichter
	k.paint(DD.CLAY, 0.08).lathe([Vector2(3.95, 0.05), Vector2(4.02, 0.3), Vector2(4.05, 1.5), Vector2(4.16, 1.58), Vector2(4.16, 1.78), Vector2(3.92, 1.78), Vector2(3.88, 1.52)], 48)
	var inner := []
	for q: Vector2 in BOWL:
		inner.push_back(q)
	inner.push_back(Vector2(0, 0.20))
	k.paint(D.SAND.lightened(0.05), 0.05).lit(0.85).lathe(inner, 48)
	for arm in 5:           # Spiralrillen im Sand
		var pts := []
		for i in 26:
			var u := i / 25.0
			var r := lerpf(3.75, 0.7, u)
			var a := arm * TAU / 5.0 + u * 4.4
			pts.push_back(Vector3(cos(a) * r, bowl(r) + 0.03, sin(a) * r))
		k.paint([D.BRICK.lightened(0.22), F.HONEY.lightened(0.15)][arm % 2], 0.08).lit(0.85).tube(pts, 0.075, 5, false)
	for i in 36:
		var a := TAU * i / 36.0
		k.paint([D.TURK, F.CREAM, D.RUBY, F.CREAM][i % 4], 0.35).push(Vector3(cos(a) * 4.18, 1.22, sin(a) * 4.18), Vector3(0, -rad_to_deg(a), 0)).push(Vector3.ZERO, Vector3(45, 0, 0)).rbox(Vector3(0.08, 0.30, 0.30), 0.02, 1).pop().pop()
	for i in 6:            # Vasen und kleine Kakteen am Rand
		var a := TAU * (i + 0.5) / 6.0
		var p := Vector3(cos(a) * 4.04, 1.78, sin(a) * 4.04)
		if i % 2 == 0:
			k.paint(D.BRICK, 0.2).push(p).lathe([Vector2(0.10, 0), Vector2(0.20, 0.14), Vector2(0.20, 0.28), Vector2(0.09, 0.42), Vector2(0.14, 0.50), Vector2(0, 0.46)], 12).pop()
		else:
			_egg(k, p + Vector3(0, 0.22, 0), Vector3(0.17, 0.26, 0.17), CACT, Vector3.ZERO, 0.15, 10)
			_egg(k, p + Vector3(0, 0.50, 0), Vector3(0.08, 0.07, 0.08), Color("f58fa8"), Vector3.ZERO, 0.3, 8)
	k.pop()
	o["funnel_base"] = k
	# Ameisenlöwe Sandro, guckt aus der Mitte
	k = MeshKit.new()
	var c := Color("b9785a")
	_egg(k, Vector3(0, 0.25, 0), Vector3(0.52, 0.62, 0.50), c, Vector3.ZERO, 0.3, 22)
	for i in 3:
		k.paint(c.lightened(0.16), 0.3).push(Vector3(0, -0.02 + i * 0.17, 0)).torus(0.50 - i * 0.03, 0.05, 22, 6).pop()
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.21, 0.62, 0.36), 0.15)
		M.eye(k, Vector3(g * 0.21, 0.62, -0.36), 0.15, Vector3(0, 0, -1))
		for f: float in [-1.0, 1.0]:
			_egg(k, Vector3(g * 0.34, 0.36, f * 0.36), Vector3(0.09, 0.06, 0.05), Color("f2a18e"), Vector3(0, g * f * 40, 0), 0.2, 9)
		k.paint(F.CREAM, 0.5).tube([Vector3(g * 0.34, 0.76, 0), Vector3(g * 0.62, 1.02, 0), Vector3(g * 0.50, 1.36, 0), Vector3(g * 0.20, 1.44, 0)], [0.11, 0.10, 0.07, 0.02], 9)
	M.smile(k, Vector3(0, 0.33, 0.50), 0.17, 0.028, 0.06)
	k.push(Vector3.ZERO, Vector3(0, 180, 0))
	M.smile(k, Vector3(0, 0.33, 0.50), 0.17, 0.028, 0.06)
	k.pop()
	o["funnel_lion"] = k
	for ci in 3:           # Tonkrüge mit zwei Sitzen
		k = MeshKit.new()
		var t: Color = [D.TURK, D.RUBY, D.LAPIS][ci]
		k.paint(D.BRICK.lightened(0.06), 0.25).lathe([Vector2(0, 0), Vector2(0.36, 0), Vector2(0.62, 0.16), Vector2(0.72, 0.42), Vector2(0.66, 0.60), Vector2(0.72, 0.66), Vector2(0.64, 0.68), Vector2(0.58, 0.58), Vector2(0.60, 0.36), Vector2(0, 0.30)], 26)
		for i in 14:
			var a := TAU * i / 14.0
			k.paint([t, F.CREAM][i % 2], 0.4).push(Vector3(sin(a) * 0.725, 0.42, cos(a) * 0.725), Vector3(0, rad_to_deg(a), 45)).rbox(Vector3(0.18, 0.18, 0.05), 0.02, 1).pop()
		k.paint(t, 0.4).push(Vector3(0, 0.665, 0)).torus(0.68, 0.05, 28, 7).pop()
		k.paint(t.lightened(0.1), 0.25).push(Vector3(0, 0.36, -0.10)).rbox(Vector3(0.92, 0.12, 0.50), 0.05, 2).pop()
		k.push(Vector3(0, 0.72, -0.44)).rbox(Vector3(0.92, 0.56, 0.12), 0.055, 2).pop()
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.80, 0.36), Vector3(24, 0, 0)).torus(0.17, 0.03, 18, 6).pop().rod(Vector3(0, 0.40, 0.44), Vector3(0, 0.78, 0.37), 0.03)
		o["funnel_pot%d" % ci] = k


# --- Kaktushüpfer ----------------------------------------------------------------------------------------------------

static func _cactus(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 4, 4, CACT, F.HONEY)
	D._floor(k, 4, 4)
	k.push(Vector3(0, 0, -1.0))
	k.paint(D.BRICK.lightened(0.1), 0.1).push(Vector3(0, 0.06, 0)).cyl(1.95, 0.16, 0.05, 30).pop()
	k.paint(D.SAND, 0.08).push(Vector3(0, 0.16, 0)).sph(Vector3(1.85, 0.26, 1.85), 28, 8).pop()
	# Riesenkaktus mit Rippen
	var rib := func(h0: float, h1: float, r: float, c: Vector3) -> void:
		for i in 12:
			var a := TAU * i / 12.0
			k.paint(CACT.lightened(0.05 * (i % 2)), 0.2).tube([c + Vector3(cos(a) * r * 0.62, h0, sin(a) * r * 0.62), c + Vector3(cos(a) * r * 0.78, lerpf(h0, h1, 0.5), sin(a) * r * 0.78), c + Vector3(cos(a) * r * 0.62, h1, sin(a) * r * 0.62)], r * 0.34, 7)
	k.paint(CACT.darkened(0.06), 0.2).cyl(0.60, 4.4, 0.1, 18)
	rib.call(0.2, 4.3, 0.72, Vector3.ZERO)
	_egg(k, Vector3(0, 4.55, 0), Vector3(0.88, 0.80, 0.88), CACT, Vector3.ZERO, 0.2, 26)     # Kopf
	for i in 12:
		var a := TAU * i / 12.0 + 0.26
		var pts := []
		for q in 7:
			var b := -0.9 + q * 0.36
			pts.push_back(Vector3(cos(a) * cos(b) * 0.88, 4.55 + sin(b) * 0.80, sin(a) * cos(b) * 0.88))
		if absf(cos(a)) > 0.45 or sin(a) < 0.0:
			k.paint(CACT.lightened(0.08), 0.2).tube(pts, 0.055, 5)
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.30, 4.70, 0.77), 0.16)
		_egg(k, Vector3(g * 0.50, 4.42, 0.70), Vector3(0.12, 0.08, 0.05), Color("f58fa8"), Vector3(0, g * 32, 0), 0.2, 10)
		k.paint(CACT, 0.2).tube([Vector3(g * 0.70, 4.35, 0), Vector3(g * 1.25, 4.40, 0), Vector3(g * 1.45, 4.75, 0), Vector3(g * 1.45, 5.35, 0)], [0.27, 0.28, 0.28, 0.24], 14)
		_egg(k, Vector3(g * 1.45, 5.40, 0), Vector3(0.24, 0.20, 0.24), CACT, Vector3.ZERO, 0.2, 14)
		_flower(k, Vector3(g * 1.45, 5.58, 0), 0.20, [F.HONEY, Color("f58fa8")][int(g > 0)])
	M.smile(k, Vector3(0, 4.40, 0.88), 0.24, 0.035, 0.08)
	for i in 5:
		var a := TAU * i / 5.0
		_flower(k, Vector3(cos(a) * 0.46, 5.24, sin(a) * 0.46), 0.22, [Color("f58fa8"), F.HONEY, D.RUBY][i % 3], Vector3(sin(a) * 34, 0, -cos(a) * 34))
	_flower(k, Vector3(0, 5.36, 0), 0.32, Color("f58fa8"))
	for i in 7:
		var a := TAU * i / 7.0 + 0.4
		_egg(k, Vector3(cos(a) * 2.7, 0.22, sin(a) * 2.5), Vector3(0.26, 0.30, 0.26), CACT.lightened(0.1), Vector3.ZERO, 0.15, 11)
		_flower(k, Vector3(cos(a) * 2.7, 0.52, sin(a) * 2.5), 0.11, [Color("f58fa8"), F.HONEY][i % 2])
	k.pop()
	o["cactus_base"] = k
	k = MeshKit.new()       # Blütenring mit acht Sitzen
	k.paint(D.RUBY, 0.3).push(Vector3(0, 0.02, 0)).torus(1.02, 0.12, 32, 8).pop()
	k.paint(F.GOLD, 0.7).push(Vector3(0, 0.20, 0)).torus(0.98, 0.05, 32, 6).pop()
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		k.push(Vector3(sin(a) * 1.12, 0, cos(a) * 1.12), Vector3(0, rad_to_deg(a), 0))
		var c: Color = [Color("f58fa8"), F.HONEY, D.TURK, D.RUBY][i % 4]
		k.paint(c, 0.3).push(Vector3(0, 0.0, 0.08)).rbox(Vector3(0.56, 0.12, 0.50), 0.05, 2).pop()
		k.push(Vector3(0, 0.38, -0.16)).sph(Vector3(0.31, 0.40, 0.09), 16, 10).pop()
		k.paint(F.GOLD, 0.7).tube([Vector3(-0.24, 0.12, 0.05), Vector3(-0.22, 0.34, 0.28), Vector3(0.22, 0.34, 0.28), Vector3(0.24, 0.12, 0.05)], 0.028, 6)
		k.pop()
	o["cactus_car"] = k


static func _flower(k: MeshKit, p: Vector3, r: float, c: Color, rot := Vector3.ZERO) -> void:
	k.push(p, rot)
	for i in 6:
		var a := TAU * i / 6.0
		_egg(k, Vector3(cos(a) * r * 0.62, r * 0.18, sin(a) * r * 0.62), Vector3(r * 0.46, r * 0.17, r * 0.34), c, Vector3(0, -rad_to_deg(a), 24), 0.3, 9)
	_egg(k, Vector3(0, r * 0.26, 0), Vector3(r * 0.30, r * 0.22, r * 0.30), F.HONEY if c != F.HONEY else D.RUBY, Vector3.ZERO, 0.3, 9)
	k.pop()


# --- Fennek-Höhle von außen ------------------------------------------------------------------------------------------

## Weiche Düne: Kasten mit runden Kanten, unten abgeschnitten.
static func _dune(k: MeshKit, p: Vector3, h: Vector3, e: float, c: Color, wave := 0.03) -> void:
	k.paint(c, 0.08)
	ModelsFolk.blob(k, 56, 30, func(d: Vector3) -> Vector3:
		var q := d / pow(pow(absf(d.x), e) + pow(absf(d.y), e) + pow(absf(d.z), e), 1.0 / e)
		var y := maxf(q.y * h.y, -0.02)
		return p + Vector3(q.x * h.x, y + sin(q.x * 9.0 + q.z * 3.0) * wave * smoothstep(0.1, 0.6, q.y), q.z * h.z))


static func _cave(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 4, D.RUBY, F.HONEY)
	D._floor(k, 5, 4)
	k.push(Vector3(0, 0, -1.0))
	var sand := Color("e6bd80")
	_dune(k, Vector3(0, 0.02, -1.42), Vector3(4.72, 3.35, 1.50), 3.2, sand)
	# schlafender Riesenfennek aus Sand: Kopf auf den Pfoten, der Schwanz liegt drum herum
	k.push(Vector3(0, 0, 0.12))
	_egg(k, Vector3(0, 1.72, 0.0), Vector3(1.42, 1.15, 0.92), sand.lightened(0.05), Vector3.ZERO, 0.08, 30)
	_egg(k, Vector3(0, 1.32, 0.62), Vector3(0.78, 0.50, 0.55), PALE.darkened(0.05), Vector3.ZERO, 0.08, 24)
	_egg(k, Vector3(0, 1.58, 1.10), Vector3(0.20, 0.15, 0.13), NOSE, Vector3.ZERO, 0.6, 14)
	M.smile(k, Vector3(0, 1.22, 1.14), 0.26, 0.03, 0.10)
	for g: float in [-1.0, 1.0]:
		_egg(k, Vector3(g * 0.98, 1.36, 0.42), Vector3(0.55, 0.48, 0.44), PALE.darkened(0.05), Vector3.ZERO, 0.08, 18)
		k.paint(NOSE, 0.4).tube([Vector3(g * 0.34, 1.98, 0.90), Vector3(g * 0.55, 1.86, 0.875), Vector3(g * 0.78, 1.90, 0.78), Vector3(g * 0.90, 2.02, 0.68)], 0.045, 7)
		_egg(k, Vector3(g * 0.90, 1.58, 0.80), Vector3(0.17, 0.10, 0.06), Color("f2a18e"), Vector3(0, g * 38, 0), 0.1, 10)
		k.push(Vector3(g * 1.02, 2.55, -0.28), Vector3(-6, g * 10, -g * 26))        # riesige Ohren
		_egg(k, Vector3(0, 1.05, 0), Vector3(0.62, 1.42, 0.24), sand.lightened(0.05), Vector3.ZERO, 0.08, 24)
		_egg(k, Vector3(0, 1.0, 0.13), Vector3(0.42, 1.14, 0.17), PINK, Vector3.ZERO, 0.08, 20)
		k.pop()
		_egg(k, Vector3(g * 0.62, 0.42, 0.72), Vector3(0.52, 0.40, 0.62), sand.lightened(0.10), Vector3.ZERO, 0.08, 18)       # Pfoten
		for i in 3:
			k.paint(sand.darkened(0.22), 0.1).rod(Vector3(g * 0.62 + (i - 1) * 0.2, 0.52, 1.24), Vector3(g * 0.62 + (i - 1) * 0.22, 0.32, 1.31), 0.022, 5)
	k.pop()
	# Tore: rechts hinein, links heraus
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 3.45, 0, 0.10))
		k.paint(D.DEEP, 0.0).prism(DD._ogee(0.80, 2.25), 0.10)
		var pts := []
		for q: Vector2 in DD._ogee(0.86, 2.36):
			pts.push_back(Vector3(q.x, q.y, 0.08))
		for i in pts.size():
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[(i + 1) % pts.size()]
			if a.y < 0.05 and b.y < 0.05:
				continue
			k.paint([D.TURK, F.CREAM][i % 2], 0.35).rod(a, b, 0.10, 7)
		k.paint(F.GOLD, 0.8, 0.2).push(Vector3(0, 2.62, 0.08)).ball(0.15, 10).pop()
		k.pop()
		DD.lantern(k, Vector3(g * 2.45, 2.0, 0.52), 0.9)
	for e: Vector3 in [Vector3(-3.1, 2.85, -0.52), Vector3(3.1, 2.85, -0.52), Vector3(-2.2, 3.02, -0.62), Vector3(2.2, 3.02, -0.62)]:   # helle Fensterchen
		k.paint(F.GOLD, 0.5).push(e, Vector3(-38, 0, 0)).cyl(0.24, 0.05, 0.02, 14).pop()
		k.paint(Color("ffdf8a"), 0.4, 1.3).push(e + Vector3(0, 0.03, 0.02), Vector3(-38, 0, 0)).cyl(0.18, 0.05, 0.02, 14).pop()
	var rail := []
	for i in 49:
		rail.push_back(ModelsMore.ghost_point(i / 48.0) + Vector3.UP * 0.1)
	k.paint(F.GOLD, 0.6).tube(rail, 0.06, 6, false)
	k.pop()
	G._palm(k, Vector3(-4.5, 0, 1.2), 2.8, 0.4, 200)
	o["fennek_base"] = k
	k = MeshKit.new()        # Wagen: geflochtener Korb mit Kissen
	k.paint(D.BRICK.lightened(0.1), 0.12).push(Vector3(0, 0.10, 0)).rbox(Vector3(1.16, 0.34, 1.10), 0.14, 3).pop()
	for i in 7:
		for g: float in [-1.0, 1.0]:
			k.paint([D.BRICK.lightened(0.28), D.BRICK][i % 2], 0.1).push(Vector3((i - 3) * 0.155, 0.14, g * 0.555)).rbox(Vector3(0.13, 0.22, 0.04), 0.015, 1).pop()
			k.push(Vector3(g * 0.585, 0.14, (i - 3) * 0.15)).rbox(Vector3(0.04, 0.22, 0.13), 0.015, 1).pop()
	k.paint(D.RUBY, 0.25).push(Vector3(0, 0.29, -0.04)).rbox(Vector3(1.02, 0.10, 0.84), 0.045, 2).pop()
	k.push(Vector3(0, 0.62, -0.46), Vector3(-7, 0, 0)).rbox(Vector3(1.06, 0.66, 0.14), 0.065, 2).pop()
	k.paint(F.GOLD, 0.7).rod(Vector3(-0.48, 0.62, 0.42), Vector3(0.48, 0.62, 0.42), 0.035)
	for g: float in [-1.0, 1.0]:
		k.rod(Vector3(g * 0.48, 0.62, 0.42), Vector3(g * 0.48, 0.28, 0.46), 0.03)
		k.push(Vector3(g * 0.36, 0.92, -0.50), Vector3(0, 0, -g * 20))      # Fuchsohren an der Lehne
		_egg(k, Vector3(0, 0.14, 0), Vector3(0.13, 0.27, 0.05), FOX, Vector3.ZERO, 0.2, 12)
		_egg(k, Vector3(0, 0.13, 0.03), Vector3(0.08, 0.20, 0.035), PINK, Vector3.ZERO, 0.2, 10)
		k.pop()
	o["fennek_cart"] = k


# --- Bewohner --------------------------------------------------------------------------------------------------------

## Kleiner Fennek, sitzend. s: Größe, look: "auf", "zu" (schläft)
static func _fox(k: MeshKit, c := FOX, shut := false, arms := true) -> void:
	_egg(k, Vector3(0, 0.40, 0), Vector3(0.34, 0.42, 0.30), c, Vector3.ZERO, 0.2, 18)
	_egg(k, Vector3(0, 0.38, 0.10), Vector3(0.23, 0.32, 0.23), PALE, Vector3.ZERO, 0.2, 14)
	k.paint(c, 0.2).tube([Vector3(0.05, 0.18, -0.24), Vector3(0.28, 0.16, -0.42), Vector3(0.50, 0.28, -0.32), Vector3(0.56, 0.46, -0.16)], [0.09, 0.14, 0.15, 0.07], 10)
	_egg(k, Vector3(0.565, 0.50, -0.13), Vector3(0.09, 0.12, 0.09), PALE, Vector3(16, 0, -14), 0.2, 10)
	for g: float in [-1.0, 1.0]:
		_egg(k, Vector3(g * 0.17, 0.05, 0.22), Vector3(0.12, 0.07, 0.18), c, Vector3.ZERO, 0.2, 10)
		if arms:
			k.paint(c, 0.2).tube([Vector3(g * 0.27, 0.62, 0.04), Vector3(g * 0.36, 0.46, 0.16), Vector3(g * 0.26, 0.34, 0.28)], [0.08, 0.075, 0.07], 8)
	_fox_head(k, Vector3(0, 0.98, 0.04), c, shut)


static func _fox_head(k: MeshKit, p: Vector3, c := FOX, shut := false) -> void:
	k.push(p)
	k.paint(c, 0.2)
	ModelsFolk.blob(k, 26, 18, func(d: Vector3) -> Vector3:
		var q := d / pow(pow(absf(d.x), 2.8) + pow(absf(d.y), 2.8) + pow(absf(d.z), 2.8), 1.0 / 2.8)
		return Vector3(q.x * 0.40, q.y * 0.32, q.z * 0.33))
	_egg(k, Vector3(0, -0.09, 0.26), Vector3(0.18, 0.13, 0.16), PALE, Vector3.ZERO, 0.2, 14)
	_egg(k, Vector3(0, -0.02, 0.42), Vector3(0.055, 0.042, 0.04), NOSE, Vector3.ZERO, 0.6, 9)
	M.smile(k, Vector3(0, -0.12, 0.415), 0.07, 0.012, 0.03)
	for g: float in [-1.0, 1.0]:
		_egg(k, Vector3(g * 0.25, -0.12, 0.17), Vector3(0.15, 0.13, 0.14), PALE, Vector3.ZERO, 0.2, 11)
		if shut:
			k.paint(NOSE, 0.4).tube([Vector3(g * 0.09, 0.05, 0.335), Vector3(g * 0.17, 0.015, 0.335), Vector3(g * 0.25, 0.05, 0.31)], 0.014, 5)
		else:
			_egg(k, Vector3(g * 0.17, 0.05, 0.325), Vector3(0.042, 0.066, 0.025), Color("241a24"), Vector3(0, g * 10, 0), 0.9, 12)
			k.paint(Color.WHITE, 0.9, 0.4).push(Vector3(g * 0.17 + 0.014, 0.078, 0.35)).ball(0.014, 6).pop()
		_egg(k, Vector3(g * 0.28, -0.04, 0.27), Vector3(0.05, 0.034, 0.025), Color("f2a18e"), Vector3(0, g * 40, 0), 0.2, 8)
		k.push(Vector3(g * 0.25, 0.20, -0.03), Vector3(-6, g * 12, -g * 27))
		_egg(k, Vector3(0, 0.30, 0), Vector3(0.17, 0.40, 0.065), c, Vector3.ZERO, 0.2, 15)
		_egg(k, Vector3(0, 0.29, 0.035), Vector3(0.115, 0.32, 0.045), PINK, Vector3.ZERO, 0.2, 12)
		k.pop()
	k.pop()


static func _fox_people(o: Dictionary) -> void:
	var k := MeshKit.new()
	_fox(k)
	o["fen_fox"] = k
	k = MeshKit.new()         # Buddelt mit der Schaufel
	_fox(k, FOX.darkened(0.06), false, false)
	k.paint(D.LAPIS, 0.25).push(Vector3(0, 0.72, 0.02)).torus(0.25, 0.07, 18, 7).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(FOX.darkened(0.06), 0.2).tube([Vector3(g * 0.27, 0.62, 0.04), Vector3(g * 0.32, 0.50, 0.26), Vector3(0.06 * g + 0.02, 0.44 + g * 0.10, 0.44)], [0.08, 0.075, 0.07], 8)
	k.paint(F.TIMBER, 0.3).rod(Vector3(0.10, 0.80, 0.36), Vector3(-0.10, 0.10, 0.54), 0.03)
	k.paint(Color("a9b2c6"), 0.8).push(Vector3(-0.13, 0.0, 0.57), Vector3(10, 0, 14)).sph(Vector3(0.15, 0.20, 0.035), 12, 8).pop()
	o["fen_digger"] = k
	k = MeshKit.new()         # Teewirt mit Schürze und Kanne
	_fox(k, FOX, false, false)
	k.paint(F.CREAM, 0.15).push(Vector3(0, 0.40, 0.21)).sph(Vector3(0.24, 0.30, 0.15), 14, 9).pop()
	k.push(Vector3(0, 1.16, 0.02))
	DD.turban(k, D.TURK, 0.36)
	k.pop()
	k.paint(NOSE, 0.3)
	for g: float in [-1.0, 1.0]:
		k.tube([Vector3(g * 0.02, 0.905, 0.475), Vector3(g * 0.11, 0.885, 0.465), Vector3(g * 0.19, 0.935, 0.42)], [0.022, 0.026, 0.008], 6)
	k.paint(FOX, 0.2).tube([Vector3(0.27, 0.62, 0.04), Vector3(0.48, 0.70, 0.20), Vector3(0.60, 0.86, 0.34)], [0.08, 0.075, 0.065], 8)
	k.tube([Vector3(-0.27, 0.62, 0.04), Vector3(-0.40, 0.46, 0.16), Vector3(-0.30, 0.36, 0.30)], [0.08, 0.075, 0.065], 8)
	k.push(Vector3(0.66, 0.86, 0.42), Vector3(0, 0, -24))
	k.paint(F.GOLD, 0.85).lathe([Vector2(0, 0), Vector2(0.12, 0), Vector2(0.20, 0.10), Vector2(0.17, 0.24), Vector2(0.07, 0.32), Vector2(0.09, 0.35), Vector2(0, 0.44)], 14)
	k.tube([Vector3(0.16, 0.12, 0), Vector3(0.28, 0.18, 0), Vector3(0.34, 0.34, 0)], [0.04, 0.03, 0.02], 7)
	k.tube([Vector3(-0.14, 0.26, 0), Vector3(-0.28, 0.24, 0), Vector3(-0.24, 0.08, 0), Vector3(-0.15, 0.08, 0)], 0.022, 6)
	k.pop()
	o["fen_host"] = k
	k = MeshKit.new()         # Schläft in der Hängematte, Aufhängung im Ursprung
	for i in 9:
		var t := (i - 4) / 4.0
		k.paint([D.RUBY, F.CREAM, D.TURK][i % 3], 0.15).push(Vector3(t * 0.86, -1.42 + t * t * 0.42, 0), Vector3(0, 0, rad_to_deg(atan(t * 0.98)))).rbox(Vector3(0.25, 0.07, 0.86), 0.03, 1).pop()
	k.paint(F.TIMBER, 0.2)
	for g: float in [-1.0, 1.0]:
		for z: float in [-0.36, 0.36]:
			k.rod(Vector3(g * 0.96, -0.98, z), Vector3(g * 0.16, 0.0, 0), 0.016, 4)
	_egg(k, Vector3(-0.12, -1.20, 0), Vector3(0.52, 0.26, 0.30), FOX, Vector3(0, 0, -6), 0.2, 16)
	k.paint(FOX, 0.2).tube([Vector3(-0.55, -1.12, 0.05), Vector3(-0.66, -0.98, 0.24), Vector3(-0.42, -0.92, 0.36), Vector3(-0.12, -0.96, 0.38)], [0.10, 0.13, 0.13, 0.05], 9)
	k.push(Vector3(0.44, -0.98, 0.06), Vector3(0, 0, -18), Vector3.ONE * 0.86)
	_fox_head(k, Vector3.ZERO, FOX, true)
	k.pop()
	o["fen_sleep"] = k
	k = MeshKit.new()         # Z
	k.paint(Color("dfe9ff"), 0.4, 0.9)
	k.rod(Vector3(-0.12, 0.15, 0), Vector3(0.12, 0.15, 0), 0.03, 5).rod(Vector3(0.12, 0.15, 0), Vector3(-0.12, -0.15, 0), 0.03, 5).rod(Vector3(-0.12, -0.15, 0), Vector3(0.12, -0.15, 0), 0.03, 5)
	o["fen_zzz"] = k
	k = MeshKit.new()         # im Boot auf dem See, mit Laterne
	k.push(Vector3(0, 0.02, 0), Vector3.ZERO, Vector3(1, 1, 1.5)).paint(F.TIMBER, 0.3).lathe([Vector2(0, 0), Vector2(0.38, 0.02), Vector2(0.60, 0.26), Vector2(0.62, 0.36), Vector2(0.54, 0.34), Vector2(0.44, 0.14), Vector2(0, 0.12)], 24).pop()
	k.push(Vector3(0, 0.12, -0.15))
	_fox(k)
	k.pop()
	k.paint(F.GOLD, 0.7).tube([Vector3(0, 0.3, 0.80), Vector3(0, 1.1, 0.90), Vector3(0, 1.25, 1.08)], 0.025, 6)
	DD.lantern(k, Vector3(0, 1.22, 1.08), 0.8)
	o["fen_boat"] = k
	k = MeshKit.new()         # Leuchtfisch
	_egg(k, Vector3.ZERO, Vector3(0.17, 0.20, 0.32), Color("7fe0d8"), Vector3.ZERO, 0.6, 14)
	k.paint(Color("ffd27a"), 0.5, 0.8).push(Vector3(0, 0, -0.38), Vector3(0, 0, 0)).sph(Vector3(0.03, 0.18, 0.13), 9, 7).pop()
	k.push(Vector3(0, 0.20, -0.02)).sph(Vector3(0.025, 0.11, 0.14), 8, 6).pop()
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.12, 0.05, 0.22), 0.055)
	o["fen_fish"] = k
	k = MeshKit.new()         # Jongleur mit Krone
	_fox(k, FOX.lightened(0.05), false, false)
	for g: float in [-1.0, 1.0]:
		k.paint(FOX.lightened(0.05), 0.2).tube([Vector3(g * 0.27, 0.62, 0.04), Vector3(g * 0.50, 0.60, 0.14), Vector3(g * 0.58, 0.82, 0.24)], [0.08, 0.075, 0.07], 8)
	k.paint(F.GOLD, 0.85, 0.2).push(Vector3(0, 1.28, 0.04)).lathe([Vector2(0.17, 0), Vector2(0.20, 0.10), Vector2(0.18, 0.10), Vector2(0.15, 0)], 14).pop()
	for i in 5:
		var a := TAU * i / 5.0
		k.push(Vector3(cos(a) * 0.185, 1.36, 0.04 + sin(a) * 0.185)).lathe([Vector2(0.045, 0), Vector2(0, 0.11)], 6).pop()
	o["fen_king"] = k
	k = MeshKit.new()
	k.paint(F.GOLD, 0.9, 0.35).push(Vector3.ZERO, Vector3(90, 0, 0)).push(Vector3(0, -0.02, 0)).cyl(0.13, 0.04, 0.012, 16).pop().pop()
	k.paint(F.HONEY, 0.8, 0.3).prism(MeshKit.star(5, 0.08, 0.04), 0.07)
	o["fen_coin"] = k
	k = MeshKit.new()         # Riesenedelstein
	k.paint(Color("ff7f9f"), 0.95, 0.7).lathe([Vector2(0, -0.5), Vector2(0.46, 0.05), Vector2(0.30, 0.28), Vector2(0, 0.30)], 8)
	o["fen_gem"] = k
	k = MeshKit.new()         # Sternschnuppe
	k.paint(Color("fff0b0"), 0.6, 1.6).prism(MeshKit.star(5, 0.24, 0.11), 0.09)
	for i in 3:
		k.paint([D.TURK.lightened(0.3), Color("ffb0c8"), F.HONEY][i], 0.4, 1.0).tube([Vector3((i - 1) * 0.07, 0.05, -0.05), Vector3((i - 1) * 0.12, 0.16, -0.6), Vector3((i - 1) * 0.2, 0.32, -1.3)], [0.06, 0.04, 0.008], 6)
	o["fen_star"] = k
	k = MeshKit.new()         # Papierlaterne
	k.paint(Color("ffb35a"), 0.3, 1.3).lathe([Vector2(0.10, 0), Vector2(0.22, 0.10), Vector2(0.25, 0.30), Vector2(0.18, 0.46), Vector2(0, 0.50)], 14)
	o["fen_lamp"] = k
	for i in 3:               # Musikanten: Trommel, Tamburin, Flöte
		k = MeshKit.new()
		_fox(k, [FOX, FOX.darkened(0.08), FOX.lightened(0.08)][i], false, false)
		for g: float in [-1.0, 1.0]:
			k.paint([FOX, FOX.darkened(0.08), FOX.lightened(0.08)][i], 0.2)
			match i:
				0: k.tube([Vector3(g * 0.27, 0.62, 0.04), Vector3(g * 0.40, 0.66, 0.26), Vector3(g * 0.20, 0.70, 0.50)], [0.08, 0.075, 0.07], 8)
				1: k.tube([Vector3(g * 0.27, 0.62, 0.04), Vector3(g * 0.48, 0.72, 0.12), Vector3(g * 0.42 + 0.16, 1.02, 0.30)], [0.08, 0.075, 0.07], 8)
				2: k.tube([Vector3(g * 0.27, 0.62, 0.04), Vector3(g * 0.36, 0.66, 0.30), Vector3(g * 0.05, 0.72 - g * 0.08, 0.56 - g * 0.06)], [0.08, 0.075, 0.06], 8)
		match i:
			0:
				k.paint(D.RUBY, 0.3).push(Vector3(0, 0.02, 0.62)).lathe([Vector2(0.18, 0), Vector2(0.14, 0.24), Vector2(0.26, 0.56), Vector2(0.27, 0.60)], 16).pop()
				k.paint(F.CREAM, 0.2).push(Vector3(0, 0.60, 0.62)).cyl(0.27, 0.03, 0.01, 18).pop()
				for q in 8:
					k.paint(F.GOLD, 0.6).rod(Vector3(cos(q * TAU / 8) * 0.26, 0.58, 0.62 + sin(q * TAU / 8) * 0.26), Vector3(cos(q * TAU / 8 + 0.3) * 0.15, 0.24, 0.62 + sin(q * TAU / 8 + 0.3) * 0.15), 0.012, 4)
			1:
				k.push(Vector3(0.58, 1.14, 0.32), Vector3(70, 0, -20)).paint(F.TIMBER, 0.3).torus(0.22, 0.04, 20, 6)
				k.paint(F.CREAM, 0.2).cyl(0.21, 0.015, 0.004, 18)
				for q in 6:
					k.paint(F.GOLD, 0.8).push(Vector3(cos(q * TAU / 6) * 0.24, 0, sin(q * TAU / 6) * 0.24)).ball(0.04, 7).pop()
				k.pop()
			2: k.paint(F.TIMBER, 0.4).tube([Vector3(0, 0.86, 0.45), Vector3(0, 0.70, 0.62), Vector3(0, 0.50, 0.80)], [0.028, 0.035, 0.05], 8)
		o["fen_band%d" % i] = k
	for gold in 2:            # Fuchskinder zum Antippen
		k = MeshKit.new()
		k.push(Vector3(0, -0.05, 0), Vector3.ZERO, Vector3.ONE * 0.62)
		_fox_head(k, Vector3.ZERO, FOX if gold == 0 else Color("ffd34d"))
		k.pop()
		if gold:
			for i in 4:
				k.paint(Color("fff0b0"), 0.6, 1.4).push(Vector3(cos(i * TAU / 4 + 0.7) * 0.42, sin(i * TAU / 4 + 0.7) * 0.36, 0)).prism(MeshKit.star(4, 0.07, 0.025), 0.03).pop()
		o["fen_peek%d" % gold] = k


# --- Zimmer der Höhle ------------------------------------------------------------------------------------------------

static func _sandheap(k: MeshKit, p: Vector3, r: Vector3, c := D.SAND) -> void:
	k.paint(c, 0.05).lit(0.8).push(p).sph(r, 20, 9).pop()


static func _hole(k: MeshKit, p: Vector3, yaw: float, r := 0.62) -> void:
	k.push(p, Vector3(0, yaw, 0))
	k.paint(Color("4a2f36"), 0.0).push(Vector3(0, 0, 0.03), Vector3(90, 0, 0)).cyl(r, 0.03, 0.0, 22).pop()
	k.paint(D.STONE.lightened(0.08), 0.15).push(Vector3(0, 0, 0.05), Vector3(90, 0, 0)).torus(r, 0.10, 24, 7).pop()
	k.pop()


static func _cushion(k: MeshKit, p: Vector3, c: Color, s := 1.0) -> void:
	k.paint(c, 0.15).push(p + Vector3(0, 0.12 * s, 0)).sph(Vector3(0.52, 0.17, 0.52) * s, 18, 8).pop()
	k.paint(F.GOLD, 0.5).push(p + Vector3(0, 0.12 * s, 0)).torus(0.50 * s, 0.03, 20, 5).pop()


static func _rooms(o: Dictionary) -> void:
	var rock := Color("c98f63")
	var s0 := [rock, rock.lightened(0.06), Color("b0714c"), D.SAND, D.SAND.darkened(0.07), Color("9a6648")]
	var opt := {"frame": F.GOLD}
	# 1. Rieselgang
	var k := H._shell(s0, opt)
	H._rail(k, "n_dune", F.GOLD)
	for e: Array in [[Vector3(-3.7, 0, 4.2), 1.5], [Vector3(3.8, 0, 7.4), 1.7], [Vector3(-3.6, 0, 10.8), 1.6]]:
		_sandheap(k, e[0], Vector3(e[1], e[1] * 0.62, e[1] * 0.95))
		k.paint(D.SAND.lightened(0.12), 0.1, 0.12).tube([(e[0] as Vector3) + Vector3(0, e[1] * 0.5, 0), (e[0] as Vector3) + Vector3(0.03, 2.8, 0), (e[0] as Vector3) + Vector3(0, 5.0, 0)], [0.24, 0.13, 0.16], 9)
	for e: Array in [[Vector3(4.9, 1.8, 3.4), -90.0], [Vector3(-4.9, 2.1, 7.2), 90.0], [Vector3(4.9, 1.9, 11.2), -90.0]]:
		_hole(k, e[0], e[1], 0.72)
	for i in 12:
		k.paint([D.TURK, F.CREAM, D.RUBY][i % 3], 0.35).push(Vector3(-4.88, 1.45, 0.9 + i * 1.1), Vector3(45, 0, 0)).rbox(Vector3(0.05, 0.26, 0.26), 0.01, 1).pop().push(Vector3(4.88, 1.45, 0.9 + i * 1.1), Vector3(45, 0, 0)).rbox(Vector3(0.05, 0.26, 0.26), 0.01, 1).pop()
	for i in 4:
		DD.lantern(k, Vector3([-1.7, 1.7][i % 2], 4.8, 2.6 + i * 3.0), 1.5)
	o["room_n_dune"] = k
	# 2. Teestube
	k = H._shell([Color("b8604f"), Color("c46c58"), D.TURK.darkened(0.15), Color("d9b184"), Color("c79c70"), Color("7c4650")], opt)
	H._carpet(k, "n_tea", D.RUBY, F.HONEY)
	H._rail(k, "n_tea", F.GOLD)
	for i in 9:             # Stoffbahnen unter der Decke
		var x := -4.4 + i * 1.1
		k.paint([D.RUBY, F.CREAM, D.TURK][i % 3], 0.1).lit(0.8)
		var first := k.v.size()
		for j in 15:
			for e in 2:
				k._vert(Vector3(x - 0.55 + e * 1.1, 4.75 - 0.35 * absf(sin(j / 14.0 * PI * 4.0)), j * 1.0), Vector3(0, -1, 0))
		k._grid(first, 2, 15)
	k.push(Vector3(2.9, 0, 7.6))
	k.paint(F.GOLD, 0.8).push(Vector3(0, 0.46, 0)).cyl(1.15, 0.07, 0.03, 28).pop()
	k.paint(F.TIMBER, 0.3).lathe([Vector2(0.7, 0), Vector2(0.35, 0.22), Vector2(0.7, 0.46)], 12)
	k.push(Vector3(0.1, 0.53, 0.1))             # große Kanne und Gläser
	k.paint(Color("d8dbe6"), 0.9).lathe([Vector2(0, 0), Vector2(0.30, 0), Vector2(0.46, 0.22), Vector2(0.38, 0.52), Vector2(0.16, 0.70), Vector2(0.20, 0.76), Vector2(0.10, 0.90), Vector2(0, 1.02)], 20)
	k.tube([Vector3(-0.38, 0.22, 0), Vector3(-0.66, 0.36, 0), Vector3(-0.78, 0.74, 0)], [0.10, 0.07, 0.045], 9)
	k.pop()
	for i in 5:
		var a := i * 1.25 + 0.4
		k.paint([D.RUBY, D.LAPIS, D.TURK][i % 3], 0.8, 0.25).push(Vector3(cos(a) * 0.85, 0.50, sin(a) * 0.85)).lathe([Vector2(0.09, 0), Vector2(0.07, 0.12), Vector2(0.10, 0.24), Vector2(0, 0.22)], 10).pop()
	k.pop()
	for e: Array in [[Vector3(2.9, 0, 5.9), D.LAPIS], [Vector3(4.3, 0, 8.6), D.TURK], [Vector3(1.7, 0, 9.0), D.RUBY], [Vector3(-3.6, 0, 4.4), F.HONEY], [Vector3(-3.8, 0, 9.8), D.RUBY]]:
		_cushion(k, e[0], e[1], 1.25)
	H._shelf(k, Vector3(-4.72, 1.5, 7.0), 90, 3.6, 2.3, F.TIMBER, 7, true)
	for i in 6:
		DD.lantern(k, Vector3(-3.6 + (i % 3) * 3.6, 4.5, 4.0 + (i / 3) * 6.0), 1.3 + 0.3 * (i % 2))
	o["room_n_tea"] = k
	# 3. Schlummerhöhle
	k = H._shell([Color("6a6a9c"), Color("7474a8"), Color("55507e"), Color("b9a78f"), Color("a8967f"), Color("454a7c")], opt)
	H._carpet(k, "n_nap", Color("7f8fd0"), F.CREAM, 1.3)
	H._rail(k, "n_nap", F.GOLD)
	for i in 34:
		var p := Vector3(sin(i * 12.9) * 4.6, 4.93, fposmod(i * 3.77, 13.4) + 0.3)
		k.paint(Color("ffeeb0"), 0.5, 1.5).push(p, Vector3(90, i * 30, 0)).prism(MeshKit.star(5, 0.10 + 0.05 * (i % 3), 0.05), 0.04).pop()
	for e: Array in [[Vector3(3.4, 0, 10.6), Vector3(1.7, 0.45, 1.3)], [Vector3(-3.5, 0, 4.0), Vector3(1.4, 0.4, 1.2)]]:       # Kissenberge
		_sandheap(k, e[0], e[1], Color("8f7fc0"))
		for i in 6:
			var a := i * 1.05
			_cushion(k, (e[0] as Vector3) + Vector3(cos(a) * 0.85, 0.10 + 0.12 * (i % 2), sin(a) * 0.7), [D.RUBY, F.HONEY, D.TURK, Color("f58fa8")][i % 4], 0.85)
	k.push(Vector3(-4.6, 3.1, 9.0), Vector3(0, 90, 0))
	k.paint(Color("fff0b8"), 0.4, 1.4).push(Vector3(0, 0, 0.1)).sph(Vector3(0.85, 0.85, 0.12), 24, 14).pop()
	k.paint(Color("6a6a9c"), 0.1).push(Vector3(0.38, 0.16, 0.16)).sph(Vector3(0.72, 0.72, 0.12), 22, 12).pop()
	k.pop()
	o["room_n_nap"] = k
	# 4. Glitzersee
	k = H._shell([Color("3f7a88"), Color("478594"), Color("346474"), Color("5fc3d2"), Color("58b9ca"), Color("2f5a70")], opt)
	k.paint(D.SAND, 0.08)
	H._carpet(k, "n_lake", D.SAND.lightened(0.06), D.STONE.darkened(0.1), 2.5)
	H._rail(k, "n_lake", F.GOLD)
	k.paint(Color("62d6e4"), 0.95, 0.45).lit(0.9)
	for g: float in [-1.0, 1.0]:
		H._flat(k, Vector3(g * 3.25, 0.05, 7.0), Vector3(3.3, 0.08, 13.7))
	for i in 15:            # Kristalle
		var g := -1.0 if i % 2 else 1.0
		var p := Vector3(g * (4.2 + 0.4 * sin(i * 3.1)), 0.05 if i % 5 else 5.0, 1.0 + i * 0.88)
		var up := 1.0 if i % 5 else -1.0
		for q in 3:
			k.paint([Color("a8f0ff"), Color("d8b4ff"), Color("ffc4e0")][(i + q) % 3], 0.95, 0.9).push(p + Vector3(q * 0.24 - 0.24, 0, (q % 2) * 0.2), Vector3(0 if up > 0 else 180, i * 30, (q - 1) * 16)).lathe([Vector2(0.15, 0), Vector2(0.17, 0.5 + 0.35 * ((i + q) % 3)), Vector2(0, 0.85 + 0.45 * ((i + q) % 3))], 6).pop()
	for i in 8:
		var p := Vector3([-2.6, 2.7][i % 2] + sin(i * 2.0) * 0.5, 0.11, 1.8 + i * 1.5)
		k.paint(Color("6fae5e"), 0.4).push(p).cyl(0.36, 0.03, 0.01, 14).pop()
		_flower(k, p + Vector3(0, 0.03, 0), 0.24, [Color("ffc4e0"), F.HONEY][i % 2])
	o["room_n_lake"] = k
	# 5. Schatzkammer
	k = H._shell([Color("c9964e"), Color("d2a05a"), D.LAPIS.darkened(0.1), Color("e3c890"), Color("c4a468"), Color("7c5636")], opt)
	H._carpet(k, "n_gold", D.LAPIS, F.GOLD)
	H._rail(k, "n_gold", F.GOLD)
	for e: Array in [[Vector3(3.6, 0, 6.6), 1.5], [Vector3(-3.8, 0, 4.0), 1.2], [Vector3(-3.7, 0, 10.6), 1.4], [Vector3(3.9, 0, 11.6), 1.0]]:
		k.paint(F.GOLD, 0.85, 0.10).push(e[0]).sph(Vector3(1.0, 0.62, 0.95) * float(e[1]), 24, 10).pop()
		for i in 26:
			var a := i * 2.4
			var r := sqrt(i / 26.0) * 0.92
			var q: Vector3 = (e[0] as Vector3) + Vector3(cos(a) * r, 0.62 * sqrt(maxf(0.0, 1.0 - r * r)) + 0.02, sin(a) * r) * float(e[1])
			if i % 6 == 5:
				k.paint([D.RUBY, D.TURK, D.LAPIS, Color("d8b4ff")][(i / 6) % 4], 0.95, 0.5).push(q, Vector3(i * 20, i * 50, 0)).sph(Vector3(0.13, 0.13, 0.13), 6, 4).pop()
			else:
				k.paint([F.GOLD, F.HONEY][i % 2], 0.9, 0.2).push(q, Vector3(40 * sin(i * 1.7), i * 37, 40 * cos(i))).cyl(0.15, 0.035, 0.01, 12).pop()
	for g: float in [-1.0, 1.0]:
		D._cat(k, Vector3(g * 3.9, 0, 8.7 if g > 0 else 7.2), 0.95, -90.0 * g, F.GOLD)
		for i in 5:
			H._frame(k, Vector3(g * 4.92, 3.1, 1.8 + i * 2.6), -90.0 * g, 1.0, 1.3, F.GOLD, [D.RUBY, D.TURK, D.LAPIS][i % 3])
			k.paint(F.HONEY, 0.7, 0.4).push(Vector3(g * 4.82, 3.1, 1.8 + i * 2.6), Vector3(0, -90.0 * g, 0)).prism(MeshKit.star(5 + i % 3, 0.28, 0.13), 0.06).pop()
	o["room_n_gold"] = k
	# 6. Sternenfenster
	k = H._shell([Color("34406e"), Color("3a4678"), Color("b98a5c"), D.SAND.darkened(0.10), D.SAND.darkened(0.16), Color("222a56")], {"frame": F.GOLD, "sky": true})
	H._rail(k, "n_sky", F.GOLD)
	for i in 70:
		var up := i % 2 == 0
		var p := Vector3(sin(i * 7.7) * 4.8, 4.94, fposmod(i * 2.31, 13.6) + 0.2) if up else Vector3(4.9 if i % 4 == 1 else -4.9, 2.4 + fposmod(i * 0.73, 2.3), fposmod(i * 1.93, 13.6) + 0.2)
		k.paint([Color("fff6d0"), Color("cfe0ff")][i % 2], 0.4, 1.8).push(p).ball(0.025 + 0.02 * (i % 3), 6).pop()
	for g: float in [-1.0, 1.0]:              # Dünen am Horizont
		for i in 4:
			_sandheap(k, Vector3(g * 4.9, 0.9, 1.6 + i * 3.5), Vector3(0.9, 1.3 + 0.35 * (i % 2), 2.2), Color("8f7a86") if i % 2 else Color("a08a86"))
	k.paint(Color("fff4cc"), 0.3, 1.7).push(Vector3(4.7, 3.7, 9.6)).ball(0.75, 24).pop()
	k.push(Vector3(3.2, 0, 6.4), Vector3(0, -60, 0))      # Fernrohr
	for i in 3:
		k.paint(F.TIMBER, 0.3).rod(Vector3(0, 1.15, 0), Vector3(cos(i * TAU / 3) * 0.5, 0, sin(i * TAU / 3) * 0.5), 0.045)
	k.paint(F.GOLD, 0.85).push(Vector3(0, 1.25, 0), Vector3(-58, 0, 0)).push(Vector3(0, -0.6, 0)).lathe([Vector2(0.12, 0), Vector2(0.12, 0.6), Vector2(0.17, 0.62), Vector2(0.18, 1.3), Vector2(0.22, 1.34), Vector2(0.22, 1.42), Vector2(0, 1.40)], 16).pop().pop()
	k.pop()
	for e: Array in [[Vector3(-3.2, 0, 5.6), D.RUBY], [Vector3(-3.6, 0, 8.4), D.TURK], [Vector3(3.4, 0, 10.8), F.HONEY]]:
		_cushion(k, e[0], e[1], 1.3)
	o["room_n_sky"] = k
	# 7. Trommelhöhle
	k = H._shell([Color("8a5a86"), Color("94648f"), D.RUBY.darkened(0.1), Color("d9b184"), Color("c79c70"), Color("553a66")], opt)
	H._carpet(k, "n_drum", D.TURK, F.HONEY)
	H._rail(k, "n_drum", F.GOLD)
	k.paint(D.RUBY, 0.15).push(Vector3(3.3, 0.16, 7.6)).rbox(Vector3(2.9, 0.32, 6.4), 0.10, 2).pop()
	for i in 12:
		k.paint([F.GOLD, D.TURK][i % 2], 0.5, 0.2).push(Vector3(1.85, 0.20, 4.7 + i * 0.53), Vector3(45, 0, 0)).rbox(Vector3(0.05, 0.2, 0.2), 0.01, 1).pop()
	for i in 7:
		k.paint([D.RUBY, F.HONEY, D.TURK, Color("f58fa8")][i % 4], 0.3, 0.9).push(Vector3(4.85, 3.4 + 0.5 * sin(i * 2.0), 2.0 + i * 1.8), Vector3(0, -90, 12 * sin(i))).push(Vector3(-0.1, -0.22, 0)).sph(Vector3(0.15, 0.11, 0.05), 10, 7).pop().rod(Vector3(0.03, -0.2, 0), Vector3(0.03, 0.34, 0), 0.03, 5).pop()
	for i in 4:
		DD.lantern(k, Vector3([-2.4, 2.2][i % 2], 4.8, 2.6 + i * 3.0), 1.5)
	for e: Vector3 in [Vector3(-3.6, 0, 4.4), Vector3(-3.8, 0, 7.4), Vector3(-3.5, 0, 10.4)]:
		_cushion(k, e, [D.LAPIS, F.HONEY, D.RUBY][int(e.z) % 3], 1.2)
	o["room_n_drum"] = k


# --- Super und Mega --------------------------------------------------------------------------------------------------

static func _more(o: Dictionary) -> void:
	var k := G._new(o, "snake_2")
	for g: float in [-1.0, 1.0]:
		DD_pillar(k, Vector3(g * 4.3, 0, -4.3), 3.0, D.RUBY)
		DD_pillar(k, Vector3(g * 4.3, 0, 1.9), 2.4, D.TURK)
		G._line(k, Vector3(g * 4.3, 3.1, -4.3), Vector3(g * 4.3, 2.5, 1.9), 0.4)
	k = G._new(o, "snake_3")
	for i in 9:            # Noten steigen über dem Flötenspieler auf
		var a := i * 0.8
		k.paint([D.RUBY, F.HONEY, D.TURK, Color("f58fa8")][i % 4], 0.4, 0.8).push(Vector3(cos(a) * (0.5 + i * 0.09), 3.3 + i * 0.36, -1.0 + sin(a) * (0.5 + i * 0.09)), Vector3(0, i * 40, 14 * sin(i * 2.0)))
		k.push(Vector3(-0.1, -0.18, 0), Vector3(0, 0, 20)).sph(Vector3(0.18, 0.13, 0.10), 11, 8).pop()
		k.rod(Vector3(0.05, -0.16, 0), Vector3(0.05, 0.40, 0), 0.035, 6)
		k.push(Vector3(0.16, 0.32, 0), Vector3(0, 0, -34)).rbox(Vector3(0.26, 0.09, 0.07), 0.03, 1).pop()
		k.pop()
	for i in 2:
		G._onion(k, Vector3([-3.4, 3.4][i], 0, -5.0), 0.6, 4.4, [D.LAPIS, D.RUBY][i], D.STONE.lightened(0.12))

	k = G._new(o, "oasis_2")
	for g: float in [-1.0, 1.0]:
		G._palm(k, Vector3(g * 6.5, 0, 1.6), 3.4, 0.6, 90 - g * 90)
		G._palm(k, Vector3(g * 6.4, 0, -5.6), 3.9, 0.6, 90 - g * 90)
		D._torch(k, Vector3(g * 6.6, 0.05, -2.4), 1.4)
	k.push(Vector3(0.5, 0.45, -1.05))      # Springbrunnen im Teich
	for i in 8:
		var a := TAU * i / 8.0
		k.paint(Color("c8f4ff"), 0.95, 0.4).tube([Vector3.ZERO, Vector3(cos(a) * 0.35, 1.1, sin(a) * 0.35), Vector3(cos(a) * 0.85, 0.95, sin(a) * 0.85), Vector3(cos(a) * 1.1, 0.0, sin(a) * 1.1)], [0.05, 0.05, 0.045, 0.06], 6)
	k.paint(Color("dcfaff"), 0.95, 0.4).tube([Vector3.ZERO, Vector3(0, 1.0, 0), Vector3(0, 1.9, 0)], [0.10, 0.08, 0.03], 8)
	k.pop()
	k = G._new(o, "oasis_3")
	k.push(Vector3(-0.6, 0.2, -2.6))       # badendes Kamel mit Sonnenhut
	var fur := Color("d9a867")
	_egg(k, Vector3(0, 0.55, 0), Vector3(1.15, 0.72, 0.70), fur, Vector3.ZERO, 0.15, 24)
	_egg(k, Vector3(-0.15, 1.25, 0), Vector3(0.48, 0.55, 0.42), fur.lightened(0.05), Vector3.ZERO, 0.15, 18)
	k.paint(fur, 0.15).tube([Vector3(0.95, 0.55, 0.05), Vector3(1.45, 0.85, 0.12), Vector3(1.55, 1.7, 0.18), Vector3(1.65, 2.1, 0.26)], [0.36, 0.30, 0.25, 0.25], 14)
	_egg(k, Vector3(1.72, 2.25, 0.42), Vector3(0.32, 0.30, 0.46), fur, Vector3(8, 14, 0), 0.15, 18)
	_egg(k, Vector3(1.82, 2.12, 0.82), Vector3(0.26, 0.21, 0.26), fur.lightened(0.14), Vector3.ZERO, 0.15, 14)
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(1.74 + g * 0.20, 2.40, 0.72), 0.10)
	M.smile(k, Vector3(1.85, 2.06, 1.07), 0.13, 0.02, 0.05)
	k.paint(Color("f6d98a"), 0.1).push(Vector3(1.68, 2.52, 0.34), Vector3(-10, 0, -8)).cyl(0.66, 0.05, 0.02, 24).pop().push(Vector3(1.68, 2.54, 0.34), Vector3(-10, 0, -8)).cyl(0.32, 0.30, 0.10, 18).pop()
	k.paint(D.RUBY, 0.2).push(Vector3(1.68, 2.60, 0.34), Vector3(-10, 0, -8)).cyl(0.335, 0.08, 0.01, 18).pop()
	k.pop()
	for g: float in [-1.0, 1.0]:
		G._onion(k, Vector3(g * 6.4, 0, -4.2), 0.55, 4.6, D.TURK if g > 0 else D.RUBY, D.STONE.lightened(0.12))

	k = G._new(o, "funnel_2")
	for i in 10:
		var a := TAU * i / 10.0
		if sin(a) > 0.85:
			continue
		var p := Vector3(cos(a) * 4.35, 0, -1.0 + sin(a) * 4.05)
		DD_pillar(k, p, 3.0, [D.RUBY, D.TURK, D.LAPIS][i % 3])
	for i in 24:            # Lichterkette rund um den Trichter
		var a := TAU * i / 24.0
		k.paint(F.GLOW, 0.5, 1.6).push(Vector3(cos(a) * 4.05, 1.90, -1.0 + sin(a) * 4.05)).ball(0.075, 7).pop()
	k = G._new(o, "funnel_3")
	for i in 5:             # Wirbelsturm aus goldenem Sand über der Mitte
		var pts := []
		for q in 20:
			var u := q / 19.0
			var a := u * 7.0 + i * TAU / 5.0
			pts.push_back(Vector3(cos(a) * (0.35 + u * 1.7), 2.9 + u * 3.0, -1.0 + sin(a) * (0.35 + u * 1.7)))
		k.paint([F.HONEY, F.GOLD, D.SAND][i % 3], 0.5, 0.25).tube(pts, 0.085, 6)
	for g: float in [-1.0, 1.0]:
		D._cat(k, Vector3(g * 4.3, 0.05, -5.0), 1.2, 0)

	k = G._new(o, "cactus_2")
	for i in 4:
		var a := PI * 0.25 + i * PI * 0.5
		var p := Vector3(cos(a) * 3.4, 0, -1.0 + sin(a) * 2.7)
		_egg(k, p + Vector3(0, 0.75, 0), Vector3(0.36, 0.85, 0.36), CACT.lightened(0.05), Vector3.ZERO, 0.15, 14)
		for g: float in [-1.0, 1.0]:
			k.paint(CACT.lightened(0.05), 0.15).tube([p + Vector3(g * 0.28, 0.75, 0), p + Vector3(g * 0.60, 0.80, 0), p + Vector3(g * 0.64, 1.25, 0)], [0.13, 0.13, 0.10], 9)
			M.eye(k, p + Vector3(g * 0.13, 1.12, 0.29), 0.065)
		M.smile(k, p + Vector3(0, 0.96, 0.35), 0.08, 0.015, 0.03)
		_flower(k, p + Vector3(0, 1.58, 0), 0.22, [Color("f58fa8"), F.HONEY, D.RUBY, D.TURK][i])
	k = G._new(o, "cactus_3")
	k.paint(Color("f6d98a"), 0.1).push(Vector3(0, 5.42, -1.0), Vector3(-6, 0, 5)).lathe([Vector2(1.7, 0.18), Vector2(1.55, 0.04), Vector2(0.75, 0.05), Vector2(0.62, 0.5), Vector2(0.40, 0.95), Vector2(0, 1.02)], 30).pop()     # großer Strohhut
	for i in 20:
		var a := TAU * i / 20.0
		k.paint([D.RUBY, D.TURK, F.HONEY, D.LAPIS][i % 4], 0.3).push(Vector3(cos(a) * 1.64, 5.50, -1.0 + sin(a) * 1.64)).ball(0.10, 8).pop()
	k.paint(D.RUBY, 0.25).push(Vector3(0, 5.62, -1.0), Vector3(-6, 0, 5)).torus(0.72, 0.09, 26, 7).pop()

	k = G._new(o, "fennek_2")
	for g: float in [-1.0, 1.0]:
		G._palm(k, Vector3(g * 4.5, 0, -4.5), 3.6, 0.5, 90 + g * 90)
		k.push(Vector3(g * 4.35, 0, 2.2), Vector3(0, -g * 20, 0), Vector3.ONE * 1.25)
		_fox(k)
		k.pop()
		D._torch(k, Vector3(g * 2.4, 0.06, 0.2), 1.2)
	k = G._new(o, "fennek_3")
	k.push(Vector3(0, 3.0, -1.35))           # Nachtmütze und Mond über dem schlafenden Fennek
	k.paint(D.LAPIS, 0.15).tube([Vector3(0, 0.0, 0.3), Vector3(0.1, 0.75, 0.2), Vector3(0.55, 1.25, 0.1), Vector3(1.15, 1.05, 0.1)], [0.62, 0.46, 0.27, 0.10], 18)
	k.paint(F.CREAM, 0.1).push(Vector3(0, 0.05, 0.3)).torus(0.62, 0.15, 26, 8).pop().push(Vector3(1.25, 0.92, 0.1)).ball(0.22, 12).pop()
	for i in 5:
		k.paint(F.HONEY, 0.4, 0.6).push(Vector3(-0.3 + i * 0.2, 0.42 + 0.17 * i, 0.72 - i * 0.07), Vector3(-10, 0, i * 20)).prism(MeshKit.star(5, 0.11, 0.05), 0.06).pop()
	k.pop()
	k.push(Vector3(-2.7, 5.4, -2.0), Vector3(0, 0, 18))
	var moon := PackedVector2Array()
	for i in 19:
		var a := -PI * 0.5 + PI * i / 18.0
		moon.push_back(Vector2(-cos(a), sin(a)) * 0.95)
	for i in 17:
		var a := PI * 0.5 - PI * (i + 1) / 18.0
		moon.push_back(Vector2(-cos(a) * 0.48, sin(a) * 0.95))
	k.paint(F.HONEY, 0.5, 0.9).prism(moon, 0.2)
	k.pop()
	for i in 6:
		k.paint(Color("fff0b0"), 0.5, 1.2).push(Vector3(-1.2 + i * 0.95, 6.3 + 0.35 * sin(i * 2.2), -2.0), Vector3(0, 0, i * 25)).prism(MeshKit.star(5, 0.20, 0.09), 0.08).pop()


static func DD_pillar(k: MeshKit, p: Vector3, h: float, c: Color) -> void:
	k.paint(D.STONE.lightened(0.10), 0.15).push(p).lathe([Vector2(0.20, 0), Vector2(0.20, 0.16), Vector2(0.12, 0.26), Vector2(0.11, h - 0.2), Vector2(0.20, h - 0.06), Vector2(0.20, h), Vector2(0, h)], 12).pop()
	for j in 3:
		k.paint(c, 0.4).push(p + Vector3(0, h * (0.3 + j * 0.2), 0)).torus(0.125, 0.035, 12, 5).pop()
	DD._dome(k, p + Vector3(0, h + 0.16, 0), 0.22, c)
