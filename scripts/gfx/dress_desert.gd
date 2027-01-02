class_name DressDesert
extends RefCounted
## Das Wüstenkleid: dieselben Dinge wie auf der Heimatinsel, aber aus Lehm, Messing und gestreiftem Stoff.
## Models.all("desert") baut damit, gebacken werden nur die Namen aus NAMES, mit „__desert“ am Ende (Catalog.mesh sucht sie dort).

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const D := preload("res://scripts/gfx/models_desert.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const CLAY := Color("dba873")
const CLAY2 := Color("c98b58")
const CHALK := Color("f3e2bf")
const TEA := Color("a8652f")

const WATERY := Color("58c4d6")
const NAMES := ["hotel_", "staff_cleaner", "staff_mechanic", "staff_guard", "staff_watch", "shop_", "seller_shop_", "toilet_door", "world_gate", "world_fence", "desk_booth", "desk_post", "desk_rope", "out_gate", "deco_bench", "deco_lamp", "deco_bin", "deco_flowers", "deco_planter",
	"ferris_base", "ferris_gondola", "carousel_base", "carousel_snail", "carousel_duck", "carousel_bunny", "cups_base", "cups_cup", "bumper_base", "bumper_car", "slide_base", "train_base", "train_tail", "train_piece", "train_piecehi", "stage_base", "puppet_base", "fun_base",
	"caravan_base", "carpet_base", "game_ducks", "game_cans", "game_wheel", "game_rings", "game_whack", "game_race", "game_claw"]


static func wants(n: String) -> bool:
	return NAMES.any(func(p: String) -> bool: return n.begins_with(p))


## Ersetzt ganze Modelle, wenn alles andere schon steht.
static func add(o: Dictionary) -> void:
	_drinks(o)
	_crew(o)
	_hotels(o)
	_service(o)
	_toilet(o)
	_gate(o)
	_fence(o)
	_desk(o)
	_street(o)
	_rides(o)
	_sandy(o)


# --- Buden: wird von ModelsFilm gerufen ----------------------------------------------------------------------------

static func counter(k: MeshKit, c1: Color, c2: Color) -> void:
	var a := c1.lerp(F.CREAM, 0.12)
	k.paint(D.STONE.darkened(0.06), 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.94, 0.1, 1.94), 0.04).pop()
	# weich gerundeter Lehmkasten
	k.paint(CLAY, 0.08).push(Vector3(0, 0.46, -0.08)).rbox(Vector3(1.66, 0.76, 1.42), 0.13, 3).pop()
	k.paint(CLAY2, 0.08).push(Vector3(0, 0.16, -0.08)).rbox(Vector3(1.74, 0.16, 1.50), 0.06, 1).pop()
	# drei Spitzbogen-Nischen mit Kacheln
	for i in 3:
		var x := -0.52 + i * 0.52
		k.push(Vector3(x, 0.24, 0.625))
		k.paint(a, 0.45).prism(_ogee(0.185, 0.46), 0.05)
		k.paint(D.DEEP.lerp(a, 0.35), 0.2).push(Vector3(0, 0.05, 0.012)).prism(_ogee(0.125, 0.33), 0.05).pop()
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.20, 0.045)).sph(Vector3(0.035, 0.045, 0.02), 8, 6).pop()
		k.pop()
	for s: float in [-1.0, 1.0]:
		for i in 6:
			k.paint([a, CHALK, D.TURK][i % 3], 0.4).push(Vector3(s * 0.832, 0.46, -0.58 + i * 0.2), Vector3(45, 0, 0)).rbox(Vector3(0.03, 0.12, 0.12), 0.01, 1).pop()
	# Theke: heller Stein mit Fransendecke
	k.paint(CHALK, 0.3).push(Vector3(0, 0.875, 0.30)).rbox(Vector3(1.86, 0.09, 0.90), 0.04).pop()
	k.paint(a, 0.15).push(Vector3(0, 0.90, 0.32)).rbox(Vector3(0.90, 0.065, 0.92), 0.02, 1).pop()
	k.push(Vector3(0, 0.80, 0.765)).rbox(Vector3(0.90, 0.20, 0.03), 0.012, 1).pop()
	for i in 9:
		k.paint(c2.lerp(F.CREAM, 0.2) if i % 2 == 0 else F.GOLD, 0.25).push(Vector3(-0.41 + i * 0.1025, 0.68, 0.77)).sph(Vector3(0.022, 0.05, 0.018), 6, 5).pop()


## Hufeisen mit Spitze, unten gerade.
static func _ogee(w: float, h: float) -> PackedVector2Array:
	var o := PackedVector2Array([Vector2(-w, 0)])
	for i in 7:
		var a := lerpf(-0.25, PI * 0.40, i / 6.0)
		o.push_back(Vector2(-cos(a) * w * 1.06, h * 0.62 + sin(a) * w * 1.06))
	o.push_back(Vector2(0, h))
	for i in range(6, -1, -1):
		var a := lerpf(-0.25, PI * 0.40, i / 6.0)
		o.push_back(Vector2(cos(a) * w * 1.06, h * 0.62 + sin(a) * w * 1.06))
	o.push_back(Vector2(w, 0))
	return o


## Durchhängendes Zelttuch mit spitzen Zungen, Quasten und Messinglampen.
static func awning(k: MeshKit, y: float, c1: Color, _c2: Color) -> void:
	c1 = c1.lerp(F.CREAM, 0.10)
	var c2 := CHALK
	for x: float in [-0.84, 0.84]:
		for z: float in [-0.76, 0.76]:
			var h := y - 0.02 + (0.18 if z < 0 else -0.04)
			k.paint(F.TIMBER, 0.15).push(Vector3(x, 0.08, z)).lathe([Vector2(0.075, 0), Vector2(0.05, 0.12), Vector2(0.045, h * 0.5), Vector2(0.055, h * 0.52), Vector2(0.042, h * 0.55), Vector2(0.04, h)], 8).pop()
			k.paint(F.GOLD, 0.8).push(Vector3(x, 0.10 + h, z)).lathe([Vector2(0.06, 0), Vector2(0.09, 0.07), Vector2(0.05, 0.14), Vector2(0, 0.26)], 9).pop()
	var n := 9
	var w := 2.16 / n
	for i in n:
		var x0 := -1.08 + i * w
		var c := c1 if i % 2 == 0 else c2
		for layer in 2:
			var first := k.v.size()
			for j in 8:
				var t := j / 7.0
				for e in 3:
					var xx := x0 + e * 0.5 * w
					var side := pow(absf(xx) / 1.08, 2.0)
					k.paint(c if layer == 0 else c.darkened(0.14), 0.08)
					k._vert(Vector3(xx, y + 0.28 - t * 0.30 - sin(t * PI) * 0.10 * (1.0 - side * 0.6) + side * 0.07 - layer * 0.03, -0.98 + t * 2.10), Vector3(xx * -0.15, 1.0, 0.15).normalized() * (1.0 if layer == 0 else -1.0))
			k._grid(first, 3, 8)
		# Zunge vorn mit Quaste
		var xm := x0 + w * 0.5
		var yf := y - 0.02 + pow(absf(xm) / 1.08, 2.0) * 0.07
		k.paint(c2 if i % 2 == 0 else c1, 0.1).push(Vector3(xm, yf + 0.03, 1.12)).prism(PackedVector2Array([Vector2(-w * 0.5, 0), Vector2(-w * 0.5, -0.14), Vector2(-w * 0.28, -0.21), Vector2(0, -0.30), Vector2(w * 0.28, -0.21), Vector2(w * 0.5, -0.14), Vector2(w * 0.5, 0)]), 0.03).pop()
		k.paint(F.GOLD, 0.6).push(Vector3(xm, yf - 0.31, 1.12)).sph(Vector3(0.028, 0.055, 0.028), 7, 5).pop()
	k.paint(F.TIMBER, 0.2).rod(Vector3(-1.1, y + 0.06, 1.10), Vector3(1.1, y + 0.06, 1.10), 0.032, 6)
	for x: float in [-0.95, 0.95]:
		lantern(k, Vector3(x, y - 0.52, 1.02), 0.72)


## Große Spielbude: Lehmwände mit Zinnen, Kachelborte, schweres Streifentuch.
static func booth(k: MeshKit, c1: Color, c2: Color) -> void:
	c1 = {0: D.LAPIS, 1: D.RUBY, 2: D.TURK}[int(c1.h * 5.0) % 3]
	c2 = c2.lerp(CLAY, 0.35)
	k.paint(D.STONE, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.9, 0.1, 3.9), 0.05).pop()
	k.paint(CLAY, 0.08).push(Vector3(0, 1.4, -1.7)).rbox(Vector3(5.4, 2.6, 0.24), 0.08).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(CLAY, 0.08).push(Vector3(s * 2.65, 1.4, -0.4)).rbox(Vector3(0.24, 2.6, 2.8), 0.08).pop()
		k.paint(CLAY2, 0.08).push(Vector3(s * 2.67, 0.25, -0.35)).rbox(Vector3(0.32, 0.36, 2.96), 0.06, 1).pop()
		# Säule vorn mit Zwiebelkuppel
		k.paint(CHALK, 0.2).push(Vector3(s * 2.67, 0.1, 1.05)).lathe([Vector2(0.21, 0), Vector2(0.21, 0.16), Vector2(0.14, 0.24), Vector2(0.13, 2.35), Vector2(0.21, 2.5), Vector2(0.21, 2.66)], 12).pop()
		_dome(k, Vector3(s * 2.67, 2.92, 1.05), 0.27, c1)
	k.paint(CLAY, 0.08).push(Vector3(0, 0.5, 0.98)).rbox(Vector3(5.3, 0.86, 0.2), 0.05).pop()
	for i in 7:
		k.push(Vector3(-2.1 + i * 0.7, 0.16, 1.075))
		k.paint([c1, c2][i % 2], 0.35).prism(_ogee(0.23, 0.68), 0.05)
		k.paint(CHALK, 0.2).push(Vector3(0, 0.07, 0.012)).prism(_ogee(0.15, 0.48), 0.05).pop()
		k.paint(F.GOLD, 0.7).push(Vector3(0, 0.30, 0.045)).sph(Vector3(0.05, 0.07, 0.025), 8, 6).pop()
		k.pop()
	k.paint(CHALK, 0.4).push(Vector3(0, 0.95, 0.95)).rbox(Vector3(5.5, 0.1, 0.5), 0.05).pop()
	for i in 11:
		var x := -2.75 + i * 0.55
		var c: Color = CHALK if i % 2 == 0 else c1
		k.paint(c, 0.1).push(Vector3(x, 2.85, -0.25), Vector3(8, 0, 0)).rbox(Vector3(0.55, 0.08, 3.3), 0.03, 1).pop()
		k.push(Vector3(x, 2.62, 1.38)).prism(PackedVector2Array([Vector2(-0.275, 0), Vector2(-0.275, -0.12), Vector2(-0.15, -0.22), Vector2(0, -0.38), Vector2(0.15, -0.22), Vector2(0.275, -0.12), Vector2(0.275, 0)]), 0.05).pop()
		k.paint(F.GOLD, 0.6).push(Vector3(x, 2.22, 1.38)).sph(Vector3(0.04, 0.08, 0.04), 7, 5).pop()
	ModelsMore.seal(k, ModelsMore.slope(2.85, -0.25, 8.0, 0.04), 2.7, 2.65, -1.7, 0.98, CLAY, CLAY)
	for x: float in [-1.6, 0.0, 1.6]:
		lantern(k, Vector3(x, 1.98, 1.1), 0.9)


static func _window(k: MeshKit, p: Vector3, yaw := 0.0, s := 1.0, c := D.TURK) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	k.paint(c, 0.4).prism(_ogee(0.34, 0.98), 0.12)
	k.paint(Color("ffdf9a"), 0.4, 1.2).push(Vector3(0, 0.07, 0.03)).prism(_ogee(0.25, 0.80), 0.12).pop()
	k.paint(c, 0.4).push(Vector3(0, 0.36, 0.08)).rbox(Vector3(0.5, 0.04, 0.05), 0.01, 1).pop().push(Vector3(0, 0.36, 0.08)).rbox(Vector3(0.04, 0.72, 0.05), 0.01, 1).pop()
	k.pop()


static func _doorway(k: MeshKit, p: Vector3, c: Color, s := 1.0) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(CHALK, 0.2).prism(_ogee(0.72, 2.05), 0.18)
	k.paint(c, 0.35).push(Vector3(0, 0, 0.05)).prism(_ogee(0.56, 1.78), 0.18).pop()
	k.paint(F.GOLD, 0.8)
	for g: float in [-1.0, 1.0]:
		for i in 3:
			k.push(Vector3(g * 0.26, 0.4 + i * 0.36, 0.16)).ball(0.045, 7).pop()
	k.push(Vector3(0.08, 0.80, 0.18)).torus(0.07, 0.02, 12, 5).pop()
	k.pop()


## Nomadenzelte, Lehmhaus und Wüstenpalast.
static func _hotels(o: Dictionary) -> void:
	var k := MeshKit.new()
	D._floor(k, 3, 3)
	k.paint(D.SAND, 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.8, 0.1, 5.8), 0.05, 1).pop()
	for e: Array in [[-1.6, -1.5, 32.0, D.RUBY], [1.6, -1.5, -32.0, D.TURK], [-1.95, 1.1, 78.0, F.HONEY], [1.95, 1.1, -78.0, D.LAPIS]]:
		k.push(Vector3(e[0], 0.08, e[1]), Vector3(0, e[2], 0), Vector3.ONE * (1.0 if e[1] < 0.0 else 0.82))
		k.lathe([Vector2(1.18, 0), Vector2(1.16, 0.75), Vector2(1.30, 0.80), Vector2(0.62, 1.42), Vector2(0.20, 1.95), Vector2(0, 2.15)], 18, [e[3], F.CREAM])
		k.paint(F.GOLD, 0.7).push(Vector3(0, 0.79, 0)).torus(1.29, 0.04, 26, 5).pop().push(Vector3(0, 2.2, 0)).ball(0.10, 9).pop()
		for i in 12:
			var a := TAU * (i + 0.5) / 12.0
			k.paint([e[3], F.CREAM][i % 2], 0.2).push(Vector3(sin(a) * 1.31, 0.70, cos(a) * 1.31)).sph(Vector3(0.12, 0.13, 0.12), 7, 5).pop()
		k.paint(D.DEEP, 0.0).push(Vector3(0, 0, 1.13)).prism(_ogee(0.34, 0.92), 0.12).pop()
		k.paint(Color("ffdf9a"), 0.4, 1.4).push(Vector3(0, 0.30, 1.20)).sph(Vector3(0.10, 0.15, 0.03), 9, 6).pop()
		k.pop()
	k.paint(D.RUBY, 0.15).push(Vector3(0, 0.12, 0.5)).cyl(1.05, 0.05, 0.02, 26).pop()
	k.paint(F.HONEY, 0.15).push(Vector3(0, 0.14, 0.5)).torus(0.92, 0.035, 26, 5).pop()
	for i in 6:
		var a := TAU * i / 6.0
		k.paint(D.STONE.darkened(0.1), 0.1).push(Vector3(cos(a) * 0.34, 0.20, 0.5 + sin(a) * 0.34)).sph(Vector3(0.13, 0.10, 0.12), 8, 5).pop()
	k.paint(Color("ff9a3c"), 0.4, 1.6).push(Vector3(0, 0.20, 0.5)).lathe([Vector2(0.20, 0), Vector2(0.23, 0.16), Vector2(0.10, 0.45), Vector2(0, 0.66)], 10).pop()
	for i in 3:
		k.paint([D.LAPIS, F.HONEY, D.TURK][i], 0.15).push(Vector3([-0.75, 0.75, 0.0][i], 0.22, [0.75, 0.75, -0.25][i])).sph(Vector3(0.27, 0.12, 0.27), 12, 6).pop()
	o["hotel_tent"] = k
	k = MeshKit.new()       # Lehmpension: drei runde Kuppelhäuser
	k.paint(D.SAND, 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.8, 0.1, 7.8), 0.05, 1).pop()
	for e: Array in [[Vector3(0, 0.08, -0.6), 1.85, 3.3, D.TURK], [Vector3(-1.75, 0.08, -2.3), 1.05, 2.3, D.RUBY], [Vector3(1.75, 0.08, -2.3), 1.05, 4.6, D.LAPIS]]:
		var r: float = e[1]
		var h: float = e[2]
		k.push(e[0])
		k.paint(CLAY, 0.08).lathe([Vector2(r * 1.08, 0), Vector2(r * 1.02, 0.3), Vector2(r * 0.96, h * 0.7), Vector2(r * 1.0, h - 0.2), Vector2(r * 1.12, h - 0.12), Vector2(r * 1.12, h + 0.10), Vector2(0, h + 0.10)], 28)
		for i in 16:
			var a := TAU * i / 16.0
			k.paint([CHALK, e[3]][i % 2], 0.3).push(Vector3(sin(a) * r * 1.13, h - 0.02, cos(a) * r * 1.13), Vector3(0, rad_to_deg(a), 45)).rbox(Vector3(0.18, 0.18, 0.06), 0.01, 1).pop()
		_dome(k, Vector3(0, h + 0.10, 0), r * 0.90, e[3])
		k.pop()
	for a: float in [-52.0, 52.0]:
		var b := deg_to_rad(a)
		_window(k, Vector3(sin(b) * 1.80, 1.0, -0.6 + cos(b) * 1.80), a, 0.9)
		_window(k, Vector3(sin(b) * 1.80, 2.15, -0.6 + cos(b) * 1.80), a, 0.75, D.RUBY)
	_window(k, Vector3(0, 2.25, 1.20), 0.0, 0.85, D.LAPIS)
	_window(k, Vector3(1.75, 3.4, -1.28), 0.0, 0.7, D.RUBY)
	_doorway(k, Vector3(0, 0.08, 1.28), D.TURK, 0.95)
	for g: float in [-1.0, 1.0]:
		lantern(k, Vector3(g * 1.0, 2.15, 1.35), 1.0)
		k.paint(D.BRICK, 0.2).push(Vector3(g * 1.5, 0.1, 2.3)).lathe([Vector2(0.20, 0), Vector2(0.36, 0.25), Vector2(0.34, 0.5), Vector2(0.18, 0.72), Vector2(0.24, 0.84), Vector2(0, 0.8)], 14).pop()
		G._bush(k, Vector3(g * 1.5, 0.75, 2.3), 0.55, [D.RUBY, F.HONEY][int(g > 0)])
	G._palm(k, Vector3(-2.4, 0, 1.0), 3.6, 0.4, 200)
	k.paint(D.RUBY, 0.15).push(Vector3(0, 0.11, 2.6)).rbox(Vector3(1.1, 0.04, 2.2), 0.015, 1).pop()
	o["hotel_shroom"] = k
	k = MeshKit.new()       # Wüstenpalast
	k.paint(D.SAND, 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(9.8, 0.1, 7.8), 0.05, 1).pop()
	k.paint(CLAY.lightened(0.14), 0.12).lit(0.85).push(Vector3(0, 2.2, -1.1)).rbox(Vector3(6.6, 4.3, 4.0), 0.14, 2).pop()
	k.paint(CHALK, 0.2).push(Vector3(0, 4.36, -1.1)).rbox(Vector3(6.9, 0.22, 4.3), 0.06, 1).pop()
	for i in 11:
		k.paint(CLAY, 0.1).push(Vector3(-3.2 + i * 0.64, 4.44, 0.94)).lathe([Vector2(0.20, 0), Vector2(0.20, 0.22), Vector2(0, 0.42)], 4).pop()
		k.paint([D.TURK, D.RUBY, D.LAPIS][i % 3], 0.35).push(Vector3(-3.2 + i * 0.64, 3.98, 0.93), Vector3(0, 0, 45)).rbox(Vector3(0.24, 0.24, 0.06), 0.02, 1).pop()
	k.paint(CLAY.lightened(0.10), 0.12).push(Vector3(0, 4.4, -1.4)).lathe([Vector2(1.75, 0), Vector2(1.70, 1.35), Vector2(1.86, 1.45), Vector2(1.86, 1.62), Vector2(0, 1.62)], 30).pop()
	for i in 10:
		var a := TAU * i / 10.0
		if cos(a) > -0.3:
			_window(k, Vector3(sin(a) * 1.70, 4.62, -1.4 + cos(a) * 1.70), rad_to_deg(a), 0.72, D.LAPIS)
	_dome(k, Vector3(0, 6.02, -1.4), 1.70, D.TURK)
	for x: float in [-3.75, 3.75]:
		for z: float in [0.7, -2.9]:
			var h := 5.2 if z > 0 else 6.5
			var c: Color = D.RUBY if z > 0 else D.LAPIS
			k.push(Vector3(x, 0.08, z))
			k.paint(CLAY, 0.1).lathe([Vector2(0.92, 0), Vector2(0.84, 0.4), Vector2(0.72, h - 0.9), Vector2(1.0, h - 0.45), Vector2(1.0, h - 0.1), Vector2(0.66, h - 0.1), Vector2(0.62, h + 0.3), Vector2(0, h + 0.3)], 22)
			for i in 12:
				var a := TAU * i / 12.0
				k.paint([CHALK, D.TURK][i % 2], 0.3).push(Vector3(sin(a) * 1.0, h - 0.28, cos(a) * 1.0), Vector3(0, rad_to_deg(a), 45)).rbox(Vector3(0.22, 0.22, 0.05), 0.01, 1).pop()
			_dome(k, Vector3(0, h + 0.30, 0), 0.66, c)
			if z > 0:
				for j in 2:
					_window(k, Vector3(0, 1.0 + j * 1.6, 0.76), 0.0, 0.85, D.TURK)
			k.pop()
	for i in 4:
		_window(k, Vector3(-2.2 + i * 1.47, 2.35, 0.90), 0.0, 1.0, [D.RUBY, D.LAPIS][i % 2])
		if i != 1 and i != 2:
			_window(k, Vector3(-2.2 + i * 1.47, 0.75, 0.90), 0.0, 1.0, D.TURK)
	_doorway(k, Vector3(0, 0.1, 0.92), D.LAPIS, 1.12)
	k.paint(D.RUBY, 0.15).push(Vector3(0, 0.12, 2.4)).rbox(Vector3(1.3, 0.05, 2.9), 0.02, 1).pop()
	for i in 9:
		k.paint(F.GOLD, 0.4).push(Vector3(0, 0.15, 1.2 + i * 0.32), Vector3(0, 45, 0)).rbox(Vector3(0.16, 0.02, 0.16), 0.005, 1).pop()
	for g: float in [-1.0, 1.0]:
		D._cat(k, Vector3(g * 1.35, 0.08, 3.2), 0.6, 0.0, F.GOLD)
		G._palm(k, Vector3(g * 3.6, 0, 2.7), 2.9, 0.4, 90 - g * 90)
		k.paint(WATERY, 0.9, 0.2).push(Vector3(g * 2.4, 0.12, 2.6)).cyl(0.55, 0.10, 0.03, 20).pop()
		k.paint(CHALK, 0.2).push(Vector3(g * 2.4, 0.16, 2.6)).torus(0.58, 0.09, 22, 6).pop()
	o["hotel_castle"] = k


## Helfer: Turban statt Mütze, offene Weste und breites Tuch um den Bauch. Werkzeug und Abzeichen bleiben.
static func _crew(o: Dictionary) -> void:
	for e: Array in [["cleaner", D.TURK, D.RUBY], ["mechanic", Color("d9862f"), D.LAPIS], ["guard", D.LAPIS, F.GOLD], ["watch", Color("574a94"), F.GOLD]]:
		var k: MeshKit = o["staff_" + e[0]]
		ModelsFolk.strip(k, Vector2(5, 6))
		if e[0] == "cleaner":
			ModelsFolk.strip(k, Vector2(0, 6))
		var from := k.v.size()
		k.part = Vector2(5, 6)
		k.push(Vector3(0, 0.90, 0))
		turban(k, e[1], 0.268)
		k.pop()
		k.part = Vector2(0, 6)
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.88))
		if e[0] != "watch":
			for s: float in [-1.0, 1.0]:   # Weste, vorn offen
				var first := k.v.size()
				k.paint(e[1], 0.15)
				for i in 9:
					var a := s * lerpf(0.42, PI, i / 8.0)
					for q: Vector2 in [Vector2(0.224, 0.385), Vector2(0.212, 0.46), Vector2(0.196, 0.55), Vector2(0.150, 0.632)]:
						k._vert(Vector3(sin(a) * q.x, q.y, cos(a) * q.x), Vector3(sin(a), 0.3, cos(a)).normalized())
				k._grid(first, 4, 9)
				k.paint(F.GOLD, 0.6).tube([Vector3(sin(s * 0.42) * 0.226, 0.385, cos(0.42) * 0.226), Vector3(sin(s * 0.42) * 0.214, 0.46, cos(0.42) * 0.214), Vector3(sin(s * 0.42) * 0.198, 0.55, cos(0.42) * 0.198), Vector3(sin(s * 0.42) * 0.152, 0.632, cos(0.42) * 0.152)], 0.010, 5)
			k.paint(e[2], 0.2).push(Vector3(0, 0.375, 0)).torus(0.214, 0.030, 20, 6).pop()
		k.pop()
		if e[0] != "watch":
			k.push(Vector3(0.10, 0.31, 0.185), Vector3(-6, 14, 8)).rbox(Vector3(0.07, 0.15, 0.02), 0.01, 1).pop()
		ModelsFolk.fit(k, from)


## Pflasterstation, Infotafel und Blumenkübel aus Lehm.
static func _service(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(D.STONE, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.94, 0.1, 1.94), 0.04).pop()
	k.paint(CHALK, 0.1).push(Vector3(0, 0.95, -0.1)).rbox(Vector3(1.62, 1.75, 1.40), 0.14, 3).pop()
	k.paint(CLAY, 0.08).push(Vector3(0, 0.22, -0.1)).rbox(Vector3(1.72, 0.26, 1.50), 0.07, 2).pop()
	k.push(Vector3(0, 1.82, -0.1)).rbox(Vector3(1.76, 0.16, 1.54), 0.06, 2).pop()
	for x: float in [-0.80, 0.80]:
		for z: float in [-0.80, 0.60]:
			k.paint(CLAY, 0.08).push(Vector3(x, 1.88, z)).lathe([Vector2(0.10, 0), Vector2(0.10, 0.16), Vector2(0, 0.30)], 8).pop()
	var g := Color("3fa06a")
	k.push(Vector3(0, 2.40, 0.0), Vector3(0, 0, 14))   # riesiges Pflaster auf dem Dach
	k.paint(Color("f7a3a0"), 0.25).rbox(Vector3(1.55, 0.62, 0.20), 0.28, 4)
	k.paint(Color("fff1ea"), 0.15).rbox(Vector3(0.56, 0.56, 0.26), 0.07, 2)
	for i in 4:
		k.paint(Color("d9706e"), 0.2).push(Vector3([-0.55, -0.40, 0.40, 0.55][i], [0.1, -0.12, 0.12, -0.1][i], 0.10)).sph(Vector3(0.04, 0.04, 0.02), 8, 5).pop()
	k.pop()
	k.push(Vector3(0, 0.10, 0.60))
	k.paint(g, 0.4).prism(_ogee(0.40, 1.22), 0.06)
	k.paint(D.DEEP.lerp(g, 0.45), 0.2).push(Vector3(0, 0.0, 0.02)).prism(_ogee(0.30, 1.04), 0.06).pop()
	k.pop()
	k.push(Vector3(0, 1.58, 0.63)).paint(Color.WHITE, 0.4).rbox(Vector3(0.42, 0.42, 0.06), 0.08, 2)
	k.paint(g, 0.5, 0.2).push(Vector3(0, 0, 0.035)).rbox(Vector3(0.30, 0.10, 0.04), 0.03, 1).pop().push(Vector3(0, 0, 0.035)).rbox(Vector3(0.10, 0.30, 0.04), 0.03, 1).pop()
	k.pop()
	for s: float in [-1.0, 1.0]:
		lantern(k, Vector3(s * 0.62, 1.05, 0.72), 0.7)
	o["shop_firstaid"] = k
	k = MeshKit.new()
	k.paint(D.STONE, 0.1).cyl(0.92, 0.1, 0.03, 20)
	for s: float in [-1.0, 1.0]:
		k.paint(CLAY, 0.08).push(Vector3(s * 0.74, 0.08, 0)).lathe([Vector2(0.17, 0), Vector2(0.17, 0.14), Vector2(0.115, 0.22), Vector2(0.105, 1.9), Vector2(0.16, 2.0), Vector2(0.16, 2.1)], 10).pop()
		_dome(k, Vector3(s * 0.74, 2.24, 0), 0.19, D.TURK)
	k.paint(CLAY2, 0.08).push(Vector3(0, 1.28, 0)).rbox(Vector3(1.40, 1.22, 0.12), 0.05, 2).pop()
	k.paint(Color("f6e7bd"), 0.1).push(Vector3(0, 1.28, 0.065)).rbox(Vector3(1.24, 1.06, 0.03), 0.02, 1).pop()
	k.paint(D.RUBY, 0.3).tube([Vector3(-0.45, 0.95, 0.09), Vector3(-0.25, 1.22, 0.09), Vector3(0.02, 1.12, 0.09), Vector3(0.18, 1.42, 0.09), Vector3(0.44, 1.56, 0.09)], 0.022, 5)
	for e: Array in [[-0.45, 0.95, D.LAPIS], [0.02, 1.12, D.TURK], [0.44, 1.56, D.RUBY], [-0.30, 1.60, F.GOLD], [0.36, 1.02, F.GOLD]]:
		k.paint(e[2], 0.5).push(Vector3(e[0], e[1], 0.09)).sph(Vector3(0.07, 0.07, 0.03), 10, 6).pop()
	k.paint(D.LAPIS, 0.5, 0.15).push(Vector3(0, 2.52, 0), Vector3(90, 0, 0)).push(Vector3(0, -0.06, 0)).cyl(0.32, 0.12, 0.04, 22).pop().pop()
	k.paint(F.GOLD, 0.8).push(Vector3(0, 2.52, 0), Vector3(90, 0, 0)).torus(0.32, 0.035, 22, 6).pop()
	k.rod(Vector3(-0.74, 2.08, 0), Vector3(0.74, 2.08, 0), 0.05, 7).rod(Vector3(0, 2.05, 0), Vector3(0, 2.25, 0), 0.05, 7)
	k.paint(Color.WHITE, 0.4, 0.3).push(Vector3(0, 2.47, 0.075)).rbox(Vector3(0.09, 0.24, 0.04), 0.02, 1).pop().push(Vector3(0, 2.66, 0.075)).ball(0.055, 10).pop()
	o["shop_info"] = k
	k = MeshKit.new()
	k.paint(CLAY2, 0.12).lathe([Vector2(0, 0), Vector2(0.22, 0), Vector2(0.24, 0.05), Vector2(0.40, 0.30), Vector2(0.38, 0.46), Vector2(0.26, 0.58), Vector2(0.33, 0.66), Vector2(0.30, 0.68), Vector2(0, 0.62)], 20)
	for i in 10:
		var a := TAU * i / 10
		k.paint([D.TURK, CHALK][i % 2], 0.4).push(Vector3(sin(a) * 0.40, 0.33, cos(a) * 0.40), Vector3(0, rad_to_deg(a), 45)).rbox(Vector3(0.12, 0.12, 0.03), 0.01, 1).pop()
	for i in 9:   # Aloe mit Blüten
		var a := i * 2.4
		var r := 0.10 + 0.012 * i
		k.paint(Color("6aa35c").lightened(0.05 * (i % 3)), 0.3).tube([Vector3(cos(a) * 0.05, 0.60, sin(a) * 0.05), Vector3(cos(a) * r * 1.7, 0.82, sin(a) * r * 1.7), Vector3(cos(a) * r * 2.6, 1.0 - i * 0.02, sin(a) * r * 2.6)], [0.06, 0.05, 0.012], 6)
	for i in 3:
		k.paint([D.RUBY, F.GOLD, Color("f08a5a")][i], 0.4).push(Vector3(-0.1 + i * 0.1, 1.06 + 0.07 * (i % 2), 0.04 - i * 0.05)).sph(Vector3(0.065, 0.10, 0.065), 9, 7).pop()
	o["deco_planter"] = k


## Minztee statt Kakao, Dattelmilch statt Slush.
static func _drinks(o: Dictionary) -> void:
	var k := MeshKit.new()
	ModelsMore._stand(k, D.TURK, F.CREAM, D.TURK)
	k.push(Vector3(0, 2.02, 0))
	k.paint(F.GOLD, 0.8).lathe([Vector2(0, 0), Vector2(0.62, 0), Vector2(0.72, 0.07), Vector2(0.66, 0.09), Vector2(0, 0.06)], 24)
	k.push(Vector3(0, 0.08, 0))
	k.paint(TEA.lightened(0.12), 0.9, 0.18).lathe([Vector2(0, 0.02), Vector2(0.33, 0.02), Vector2(0.38, 0.12), Vector2(0.31, 0.48), Vector2(0.40, 0.86), Vector2(0.40, 0.90), Vector2(0, 0.90)], 24)
	k.paint(Color("dff3ee"), 0.95).lathe([Vector2(0.40, 0.90), Vector2(0.44, 1.10), Vector2(0.47, 1.10), Vector2(0.43, 0.88)], 24)
	k.paint(F.GOLD, 0.8)
	for e: Array in [[1.10, 0.455], [0.48, 0.32], [0.04, 0.36]]:
		k.push(Vector3(0, e[0], 0)).torus(e[1], 0.026, 24, 6).pop()
	for i in 8:
		var a := TAU * i / 8
		k.paint([F.GOLD, D.RUBY][i % 2], 0.6).push(Vector3(sin(a) * 0.365, 0.70, cos(a) * 0.365), Vector3(0, rad_to_deg(a), 45)).rbox(Vector3(0.09, 0.09, 0.03), 0.01, 1).pop()
	for i in 7:
		var a := i * 2.3
		k.paint(Color("4fae55").lightened(0.06 * (i % 3)), 0.35).push(Vector3(cos(a) * 0.17, 1.04 + 0.05 * (i % 3), sin(a) * 0.17), Vector3(-38, rad_to_deg(-a) + 90, 0)).sph(Vector3(0.13, 0.03, 0.21), 10, 6).pop()
	k.pop()
	k.pop()
	o["shop_cocoa"] = k
	k = MeshKit.new()
	ModelsMore._stand(k, D.RUBY, F.CREAM, D.RUBY)
	k.push(Vector3(0, 2.02, 0))
	k.paint(Color("f3dfbd"), 0.7).lathe([Vector2(0, 0), Vector2(0.36, 0), Vector2(0.40, 0.06), Vector2(0.50, 1.02), Vector2(0, 1.02)], 24)
	k.paint(Color("e6f6f4"), 0.95).lathe([Vector2(0.50, 1.02), Vector2(0.52, 1.22), Vector2(0.55, 1.22), Vector2(0.52, 1.0)], 24)
	k.paint(Color("8a4a26"), 0.4)
	for i in 3:   # Dattelsirup läuft innen herunter
		var a := 0.3 + i * 2.1
		k.tube([Vector3(sin(a) * 0.49, 0.98, cos(a) * 0.49), Vector3(sin(a + 0.35) * 0.465, 0.66, cos(a + 0.35) * 0.465), Vector3(sin(a + 0.2) * 0.44, 0.36, cos(a + 0.2) * 0.44)], [0.06, 0.045, 0.03], 7)
	for i in 3:
		k.push(Vector3(-0.22 + i * 0.22, 1.08, 0.06 * (i % 2)), Vector3(0, i * 50, 14)).sph(Vector3(0.18, 0.12, 0.12), 12, 8).pop()
	k.paint(D.TURK, 0.5).rod(Vector3(0.12, 0.9, -0.1), Vector3(0.42, 1.85, -0.18), 0.045)
	k.paint(F.GOLD, 0.7).push(Vector3(0, 0.05, 0)).torus(0.40, 0.035, 24, 6).pop()
	k.pop()
	o["shop_slush"] = k


## Hängende Messinglampe mit bunten Scheiben.
static func lantern(k: MeshKit, p: Vector3, s: float) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(F.GOLD, 0.8).lathe([Vector2(0, -0.20), Vector2(0.03, -0.17), Vector2(0.10, -0.12), Vector2(0.12, -0.09)], 8)
	k.paint(F.GLOW, 0.5, 1.5).lathe([Vector2(0.11, -0.09), Vector2(0.16, 0.05), Vector2(0.11, 0.17)], 8)
	for i in 8:
		var a := TAU * i / 8
		k.paint(F.GOLD, 0.8).tube([Vector3(cos(a) * 0.115, -0.09, sin(a) * 0.115), Vector3(cos(a) * 0.168, 0.05, sin(a) * 0.168), Vector3(cos(a) * 0.115, 0.17, sin(a) * 0.115)], 0.012, 4, false)
	k.lathe([Vector2(0.13, 0.17), Vector2(0.10, 0.24), Vector2(0.035, 0.34), Vector2(0.025, 0.42), Vector2(0, 0.44)], 10)
	k.push(Vector3(0, 0.48, 0), Vector3(90, 0, 0)).torus(0.05, 0.012, 10, 4).pop()
	k.pop()


## Turban, sitzt auf dem Kopf bei (0, 0, 0). r = Kopfbreite.
static func turban(k: MeshKit, c: Color, r: float) -> void:
	k.paint(CHALK, 0.15).push(Vector3(0, r * 0.62, -r * 0.05)).sph(Vector3(r * 0.98, r * 0.56, r * 0.93), 16, 9).pop()
	for i in 4:
		k.paint([c, CHALK][i % 2], 0.15).push(Vector3(0, r * (0.44 + i * 0.17), -r * 0.04), Vector3(-6, 0, [13, -12, 10, -8][i]), Vector3(1, 1, 0.93)).torus(r * (0.93 - i * i * 0.035), r * 0.16, 18, 6).pop()
	k.paint(D.TURK, 0.9, 0.2).push(Vector3(0, r * 0.74, r * 0.90)).sph(Vector3(r * 0.14, r * 0.17, r * 0.09), 9, 6).pop()


static func cap(k: MeshKit, c: Color, r: float) -> void:
	turban(k, c, r)


## Eingang der Bahnen: Sandsteinplatte, Webteppich, Messingpfosten.
static func queue(k: MeshKit, w: int, d: int, c1: Color, c2: Color) -> void:
	var hw := w * 1.0
	var zf := d * 1.0
	k.paint(D.STONE.lightened(0.06), 0.12).push(Vector3(0, 0.04, zf - 1.0)).rbox(Vector3(w * 2 - 0.12, 0.08, 1.9), 0.04, 1).pop()
	k.paint(c1, 0.15).push(Vector3(0, 0.085, zf - 1.0)).rbox(Vector3(2.2, 0.05, 1.86), 0.015, 1).pop()
	for i in 5:
		for z: float in [-0.70, 0.70]:
			k.paint([CHALK, c2.lerp(F.CREAM, 0.2)][i % 2], 0.2).push(Vector3(-0.8 + i * 0.4, 0.112, zf - 1.0 + z), Vector3(0, 45, 0)).rbox(Vector3(0.2, 0.014, 0.2), 0.004, 1).pop()
		k.paint([F.HONEY, D.TURK][i % 2], 0.2).push(Vector3(-0.8 + i * 0.4, 0.112, zf - 1.0), Vector3(0, 45, 0)).rbox(Vector3(0.24, 0.014, 0.24), 0.004, 1).pop()
	for s: float in [-1.0, 1.0]:
		var last := Vector3.ZERO
		var n := int((hw - 1.3) / 1.5) + 1
		for i in n + 1:
			var p := Vector3(s * lerpf(1.25, hw - 0.35, float(i) / n), 0.06, zf - 0.62)
			k.paint(F.GOLD, 0.8).push(p).lathe([Vector2(0.12, 0), Vector2(0.12, 0.05), Vector2(0.04, 0.12), Vector2(0.035, 0.34), Vector2(0.06, 0.40), Vector2(0.035, 0.46), Vector2(0.035, 0.6), Vector2(0.075, 0.66), Vector2(0.04, 0.74), Vector2(0, 0.82)], 8).pop()
			if i > 0:
				var pts := []
				for j in 7:
					var t := j / 6.0
					pts.push_back((last + Vector3.UP * 0.58).lerp(p + Vector3.UP * 0.58, t) - Vector3(0, sin(t * PI) * 0.18, 0))
				k.paint(c1, 0.2).tube(pts, 0.04, 5, false)
				k.paint(F.GOLD, 0.6).push(pts[3] - Vector3(0, 0.09, 0)).sph(Vector3(0.03, 0.07, 0.03), 6, 5).pop()
			last = p


# --- Klo, Tor, Zaun, Kasse -----------------------------------------------------------------------------------------

static func _dome(k: MeshKit, p: Vector3, r: float, c: Color) -> void:
	k.push(p)
	k.paint(c, 0.45).lathe([Vector2(r * 1.02, 0), Vector2(r * 1.10, r * 0.30), Vector2(r * 1.0, r * 0.75), Vector2(r * 0.66, r * 1.12), Vector2(r * 0.24, r * 1.38), Vector2(r * 0.08, r * 1.60), Vector2(0, r * 1.72)], 18)
	k.paint(F.GOLD, 0.8).torus(r * 1.02, r * 0.09, 20, 6)
	k.push(Vector3(0, r * 1.78, 0)).ball(r * 0.12, 9).pop()
	k.pop()


static func _toilet(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(D.STONE, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.05).pop()
	k.paint(CLAY, 0.08).push(Vector3(0, 0.95, -0.52)).rbox(Vector3(1.74, 1.8, 0.70), 0.16, 3).pop()
	for x: float in [-0.79, 0.0, 0.79]:
		k.paint(CLAY, 0.08).push(Vector3(x, 0.95, 0.24)).rbox(Vector3(0.14, 1.8, 1.02), 0.05, 2).pop()
	k.push(Vector3(0, 1.74, 0.22)).rbox(Vector3(1.76, 0.34, 1.10), 0.12, 3).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("fff0d8"), 0.3).lit(0.85).push(Vector3(s * 0.4, 0.95, -0.17)).rbox(Vector3(0.66, 1.4, 0.04), 0.01, 1).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.1, 0.12)).cyl(0.15, 0.34, 0.04, 14, 0.19).pop()
		k.paint([M.PINK, M.BLUE][int(s > 0)], 0.6).push(Vector3(s * 0.4, 0.47, 0.12), Vector3(90, 0, 0)).torus(0.13, 0.04, 16, 6).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.62, -0.08)).rbox(Vector3(0.34, 0.34, 0.14), 0.04, 1).pop()
		_dome(k, Vector3(s * 0.42, 1.92, -0.12), 0.38, [D.RUBY, D.TURK][int(s > 0)])
	D._zigzag(k, Vector3(-0.78, 1.74, 0.79), Vector3(0.78, 1.74, 0.79), 0.12, 9, D.TURK, D.RUBY)
	for x: float in [-0.62, 0.62]:            # Balkenköpfe wie bei Lehmhäusern
		for i in 2:
			k.paint(F.TIMBER.darkened(0.15), 0.1).push(Vector3(signf(x) * 0.90, 1.35, -0.55 + i * 0.35), Vector3(0, 0, 90)).cyl(0.04, 0.16, 0.01, 7).pop()
	lantern(k, Vector3(0, 1.28, 0.86), 0.62)
	o["shop_toilet"] = k


static func _gate(o: Dictionary) -> void:
	var k := MeshKit.new()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 3.2, 0, 0))
		k.paint(D.STONE, 0.1).rbox(Vector3(2.4, 0.6, 2.4), 0.1, 1)
		k.paint(CLAY, 0.08).push(Vector3(0, 0.25, 0)).lathe([Vector2(1.02, 0), Vector2(0.92, 2.2), Vector2(0.86, 4.0), Vector2(1.08, 4.35), Vector2(1.08, 4.75), Vector2(0, 4.75)], 28).pop()
		for i in 9:                               # Zinnen
			var a := TAU * i / 9
			k.push(Vector3(cos(a) * 0.96, 5.12, sin(a) * 0.96), Vector3(0, -rad_to_deg(a), 0)).rbox(Vector3(0.26, 0.38, 0.34), 0.05, 1).pop()
		for i in 14:                              # Kachelband
			var a := TAU * i / 14
			k.paint([D.TURK, CHALK][i % 2], 0.45).push(Vector3(cos(a) * 0.93, 3.70, sin(a) * 0.93), Vector3(0, -rad_to_deg(a), 0)).rbox(Vector3(0.05, 0.34, 0.36), 0.015, 1).pop()
		_dome(k, Vector3(0, 5.0, 0), 0.82, [D.TURK, D.RUBY][int(s > 0)])
		k.paint(F.GOLD, 0.85).push(Vector3(0, 6.82, 0)).prism(G._crescent(0.34), 0.08).pop()
		for f: float in [1.0, -1.0]:              # leuchtendes Fenster
			k.push(Vector3(0, 2.2, 0), Vector3(0, 0 if f > 0 else 180, 0))
			k.paint(D.RUBY, 0.3).push(Vector3(0, 0, 0.90)).prism(_ogee(0.36, 1.05), 0.10).pop()
			k.paint(F.GLOW, 0.5, 1.1).push(Vector3(0, 0.08, 0.93)).prism(_ogee(0.25, 0.82), 0.10).pop()
			k.pop()
		D._torch(k, Vector3(s * -1.35, 0.0, 1.1), 1.5)
		k.pop()
	# Hufeisenbogen aus roten und hellen Steinen
	for i in 21:
		var a := lerpf(-0.35, PI + 0.35, i / 20.0)
		k.paint([D.RUBY, CHALK][i % 2], 0.15).push(Vector3(-cos(a) * 2.05, 3.05 + sin(a) * 1.75, 0), Vector3(0, 0, -rad_to_deg(a) + 90 - 90)).rbox(Vector3(0.62, 0.34, 0.86), 0.05, 1).pop()
	k.paint(CLAY, 0.08).push(Vector3(0, 5.35, -0.02)).rbox(Vector3(5.2, 0.9, 0.62), 0.10, 2).pop()
	# Schild, davor steht der Name
	k.paint(CHALK, 0.3, 0.12).push(Vector3(0, 6.05, 0.05)).rbox(Vector3(6.2, 1.35, 0.3), 0.3, 3).pop()
	k.paint(D.TURK, 0.4).push(Vector3(0, 6.05, 0)).rbox(Vector3(6.55, 1.7, 0.28), 0.4, 3).pop()
	for i in 13:
		k.paint(F.GOLD, 0.8, 0.3).push(Vector3(-3.0 + i * 0.5, 6.98, 0)).lathe([Vector2(0.12, 0), Vector2(0.15, 0.10), Vector2(0.06, 0.24), Vector2(0, 0.36)], 9).pop()
	for x: float in [-1.0, 1.0]:
		lantern(k, Vector3(x * 1.1, 3.72, 0.0), 1.5)
	o["world_gate"] = k


static func _fence(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(CLAY, 0.08)
	F._slat(k, Vector3(0, 0.26, 0.03), Vector3(2.0, 0.52, 0.20))
	k.paint(CHALK, 0.12)
	F._slat(k, Vector3(0, 0.55, 0.03), Vector3(2.0, 0.08, 0.30))
	k.paint(CLAY2, 0.08)
	F._slat(k, Vector3(0, 0.07, 0.03), Vector3(2.0, 0.14, 0.27))
	k.paint(CLAY, 0.08).push(Vector3(-0.95, 0.42, 0.03)).rbox(Vector3(0.30, 0.86, 0.32), 0.05, 1).pop()
	k.push(Vector3(-0.95, 0.85, 0.03), Vector3(0, 45, 0)).paint(D.TURK, 0.35).lathe([Vector2(0.20, 0), Vector2(0, 0.24)], 4).pop()
	for i in 3:
		k.paint([D.RUBY, D.TURK][i % 2], 0.3)
		for z: float in [0.145, -0.085]:
			k.push(Vector3(-0.40 + i * 0.5, 0.34, z), Vector3(0, 0, 45))
			F._slat(k, Vector3.ZERO, Vector3(0.14, 0.14, 0.02))
			k.pop()
	o["world_fence"] = k


static func _desk(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(D.STONE, 0.1).push(Vector3(0, 0.06, 0)).rbox(Vector3(2.3, 0.12, 2.0), 0.06, 2).pop()
	k.paint(CLAY, 0.08).push(Vector3(0, 0.52, 0.1)).rbox(Vector3(2.0, 0.86, 1.35), 0.16, 3).pop()
	for i in 4:
		k.push(Vector3(-0.66 + i * 0.44, 0.24, 0.785))
		k.paint([D.TURK, D.RUBY][i % 2], 0.4).prism(_ogee(0.155, 0.50), 0.05)
		k.paint(CHALK, 0.3).push(Vector3(0, 0.06, 0.012)).prism(_ogee(0.095, 0.34), 0.05).pop()
		k.pop()
	k.paint(CHALK, 0.4).push(Vector3(0, 0.99, 0.42)).rbox(Vector3(2.16, 0.1, 0.92), 0.05, 2).pop()
	k.paint(D.TURK.lightened(0.25), 0.2).push(Vector3(0, 1.45, -0.72)).rbox(Vector3(1.96, 1.95, 0.1), 0.04, 1).pop()
	for x: float in [-0.95, 0.95]:
		k.paint(F.GOLD, 0.7).push(Vector3(x, 1.0, 0.72)).cyl(0.05, 1.5, 0.01, 10).pop()
		k.paint(F.GOLD, 0.7).push(Vector3(x, 0.1, -0.72)).cyl(0.05, 2.4, 0.01, 10).pop()
		lantern(k, Vector3(x * 1.25, 1.95, 0.95), 0.85)
	k.push(Vector3(0, 2.42, 0)).lathe([Vector2(1.5, 0), Vector2(1.46, 0.08), Vector2(0.80, 0.42), Vector2(0.34, 0.92), Vector2(0.08, 1.35), Vector2(0, 1.4)], 20, [D.RUBY, CHALK]).pop()
	for i in 20:
		var a := TAU * (i + 0.5) / 20.0
		k.paint(D.RUBY if i % 2 == 0 else CHALK, 0.15).push(Vector3(cos(a) * 1.47, 2.46, sin(a) * 1.47), Vector3(0, 90 - rad_to_deg(a), 0)).prism(PackedVector2Array([Vector2(-0.235, 0), Vector2(-0.235, -0.14), Vector2(0, -0.34), Vector2(0.235, -0.14), Vector2(0.235, 0)]), 0.03).pop()
		k.paint(F.GOLD, 0.6).push(Vector3(cos(a) * 1.47, 2.10, sin(a) * 1.47)).ball(0.035, 6).pop()
	k.paint(F.GOLD, 0.85).push(Vector3(0, 4.02, 0)).prism(G._crescent(0.24), 0.07).pop()
	k.paint(M.SUN, 0.5, 0.15).push(Vector3(0, 2.78, 1.28), Vector3(-10, 0, 0)).rbox(Vector3(1.9, 0.62, 0.12), 0.1, 2).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(D.TURK, 0.4).push(Vector3(s * 0.95, 2.78, 1.29), Vector3(80, 0, 0)).cyl(0.13, 0.2, 0.02, 12).pop()
	k.paint(M.CORAL, 0.6).push(Vector3(-0.72, 1.12, 0.5), Vector3(0, 0, 90)).cyl(0.13, 0.12, 0.02, 14).pop()
	o["desk_booth"] = k
	k = MeshKit.new()
	k.paint(F.GOLD, 0.8).lathe([Vector2(0.26, 0), Vector2(0.26, 0.08), Vector2(0.10, 0.18), Vector2(0.08, 0.5), Vector2(0.14, 0.6), Vector2(0.08, 0.7), Vector2(0.08, 1.0), Vector2(0.16, 1.1), Vector2(0.08, 1.24), Vector2(0, 1.36)], 14)
	o["desk_post"] = k


# --- Bank, Laterne, Müllkäfer, Beet --------------------------------------------------------------------------------

static func _street(o: Dictionary) -> void:
	# Lehmbank mit Kissen
	var k := MeshKit.new()
	k.paint(CLAY, 0.08).push(Vector3(0, 0.19, 0.0)).rbox(Vector3(1.6, 0.38, 0.62), 0.10, 2).pop()
	k.push(Vector3(0, 0.60, -0.30), Vector3(-8, 0, 0)).rbox(Vector3(1.6, 0.62, 0.16), 0.075, 2).pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.74, 0.44, -0.02)).rbox(Vector3(0.18, 0.40, 0.62), 0.08, 2).pop()
	k.paint(D.RUBY, 0.12).push(Vector3(0, 0.42, 0.06)).rbox(Vector3(1.26, 0.10, 0.50), 0.045, 2).pop()
	for i in 3:
		k.paint([D.TURK, F.HONEY, D.LAPIS][i], 0.12).push(Vector3(-0.42 + i * 0.42, 0.66, -0.19), Vector3(-14, 0, 8 - i * 8)).sph(Vector3(0.19, 0.17, 0.075), 12, 8).pop()
	D._zigzag(k, Vector3(-0.66, 0.17, 0.32), Vector3(0.66, 0.17, 0.32), 0.10, 8, D.TURK, CHALK)
	o["deco_bench"] = k
	# Messinglaterne an geschwungenem Arm
	k = MeshKit.new()
	k.paint(D.STONE, 0.1).lathe([Vector2(0.26, 0), Vector2(0.26, 0.14), Vector2(0.17, 0.20), Vector2(0.15, 0.36), Vector2(0, 0.36)], 8)
	k.paint(F.GOLD, 0.75).push(Vector3(0, 0.34, 0)).lathe([Vector2(0.10, 0), Vector2(0.045, 0.10), Vector2(0.04, 0.9), Vector2(0.075, 0.98), Vector2(0.04, 1.06), Vector2(0.035, 1.9), Vector2(0.08, 1.98), Vector2(0.03, 2.10), Vector2(0, 2.3)], 10).pop()
	k.tube([Vector3(0, 2.18, 0), Vector3(0, 2.46, 0.12), Vector3(0, 2.62, 0.34), Vector3(0, 2.56, 0.52), Vector3(0, 2.46, 0.46)], [0.035, 0.035, 0.03, 0.028, 0.02], 7)
	lantern(k, Vector3(0, 1.82, 0.52), 1.30)
	k.tube([Vector3(0, 2.0, 0), Vector3(0, 2.02, -0.16), Vector3(0, 1.88, -0.26)], [0.03, 0.028, 0.02], 6)
	lantern(k, Vector3(0, 1.52, -0.26), 0.72)
	o["deco_lamp"] = k
	# Skarabäus als Müllschlucker, gleiche Mundhöhe wie das Müllmonster
	k = MeshKit.new()
	var g := D.LAPIS
	k.paint(D.DEEP.lightened(0.18), 0.4).lathe([Vector2(0, 0), Vector2(0.36, 0), Vector2(0.42, 0.06), Vector2(0.46, 0.42), Vector2(0.45, 0.80), Vector2(0.42, 0.86)], 22)
	for s: float in [-1.0, 1.0]:                   # Flügeldecken auf dem Rücken
		k.paint(g, 0.8).push(Vector3(s * 0.20, 0.47, -0.17), Vector3(0, s * 8, 0)).sph(Vector3(0.31, 0.45, 0.36), 18, 12).pop()
		for i in 3:                                # Beinchen
			k.paint(D.DEEP.lightened(0.18), 0.4).tube([Vector3(s * 0.42, 0.24 + i * 0.17, 0.12), Vector3(s * 0.62, 0.32 + i * 0.17, 0.20), Vector3(s * 0.66, 0.18 + i * 0.17, 0.30)], [0.045, 0.04, 0.025], 6)
	k.paint(F.GOLD, 0.8).tube([Vector3(0, 0.93, -0.36), Vector3(0, 0.60, -0.55), Vector3(0, 0.10, -0.46)], 0.022, 6)
	k.paint(Color("3c2b3a"), 0.1).push(Vector3(0, 0.60, 0.36)).sph(Vector3(0.30, 0.17, 0.13), 16, 9).pop()
	k.paint(Color("e88a86"), 0.3).push(Vector3(0, 0.51, 0.43)).sph(Vector3(0.17, 0.06, 0.06), 12, 7).pop()
	k.paint(F.GOLD, 0.8).push(Vector3(0, 0.60, 0.40), Vector3(90, 0, 0), Vector3(1.0, 1, 0.58)).torus(0.32, 0.03, 26, 6).pop()
	k.paint(g.lightened(0.08), 0.8).push(Vector3(0, 0.83, 0)).lathe([Vector2(0.47, 0), Vector2(0.52, 0.06), Vector2(0.40, 0.21), Vector2(0, 0.29)], 24).pop()
	k.paint(F.GOLD, 0.8).push(Vector3(0, 0.85, 0)).torus(0.49, 0.035, 26, 6).pop()
	k.push(Vector3(0, 1.04, 0.30), Vector3(38, 0, 0)).lathe([Vector2(0.075, 0), Vector2(0.05, 0.14), Vector2(0, 0.30)], 9).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color.WHITE, 0.3, -0.01).push(Vector3(s * 0.20, 1.07, 0.22)).ball(0.135, 14).pop()
		k.paint(D.DEEP, 0.8, -0.01).push(Vector3(s * 0.19, 1.075, 0.325)).sph(Vector3(0.062, 0.070, 0.04), 12, 8).pop()
		k.paint(Color.WHITE, 0.3, 0.6).push(Vector3(s * 0.19 + 0.022, 1.10, 0.362)).ball(0.018, 6).pop()
		k.paint(D.DEEP.lightened(0.18), 0.4).tube([Vector3(s * 0.12, 1.08, 0.08), Vector3(s * 0.26, 1.34, 0.12), Vector3(s * 0.42, 1.40, 0.22)], [0.022, 0.018, 0.015], 6)
		k.paint(F.HONEY, 0.4).push(Vector3(s * 0.43, 1.405, 0.23)).ball(0.045, 8).pop()
	o["deco_bin"] = k
	# Beet mit Kakteen
	k = MeshKit.new()
	for i in 14:
		var a := TAU * i / 14
		k.paint(D.STONE.darkened(0.06 * (i % 3)), 0.1).push(Vector3(cos(a) * 0.86, 0.07, sin(a) * 0.86), Vector3(0, -rad_to_deg(a), 0)).rbox(Vector3(0.18, 0.2, 0.36), 0.06, 2).pop()
	k.paint(D.SAND.darkened(0.05), 0.05).push(Vector3(0, 0.05, 0)).lathe([Vector2(0.84, 0.03), Vector2(0.5, 0.12), Vector2(0, 0.16)], 20).pop()
	for e: Array in [[0.0, 0.0, 0.80, 0.19, 1], [0.44, 0.20, 0.30, 0.20, 0], [-0.40, 0.32, 0.26, 0.18, 0], [-0.32, -0.42, 0.52, 0.13, 1], [0.34, -0.42, 0.24, 0.17, 0], [0.02, 0.58, 0.20, 0.14, 0]]:
		var c := Color("6f9f62").lerp(Color("4f8a74"), fposmod(e[0] * 3.1, 1.0))
		k.push(Vector3(e[0], 0.12, e[1]))
		for i in 8:
			var a := TAU * i / 8
			k.paint(c.lightened(0.06 * (i % 2)), 0.15).push(Vector3(cos(a) * e[3] * 0.42, e[2] * 0.5, sin(a) * e[3] * 0.42), Vector3(0, -rad_to_deg(a), 0)).sph(Vector3(e[3] * 0.62, e[2] * 0.54, e[3] * 0.36), 5, 5).pop()
		if e[4] == 1:
			for s: float in [-1.0, 1.0]:
				k.paint(c, 0.15).tube([Vector3(s * e[3] * 0.7, e[2] * 0.40, 0), Vector3(s * e[3] * 1.7, e[2] * 0.44, 0), Vector3(s * e[3] * 1.8, e[2] * 0.80, 0)], e[3] * 0.42, 8)
		for i in 5:
			var a := TAU * i / 5
			k.paint([F.ROSE, F.HONEY, F.PEACH][int(absf(e[0]) * 10.0) % 3], 0.2).push(Vector3(cos(a) * 0.055, e[2] * 1.02 + 0.02, sin(a) * 0.055)).sph(Vector3(0.055, 0.035, 0.055), 6, 4).pop()
		k.paint(F.CREAM, 0.2).push(Vector3(0, e[2] * 1.02 + 0.045, 0)).ball(0.035, 6).pop()
		k.pop()
	o["deco_flowers"] = k


# --- Heimat-Bahnen, die auch in der Wüste stehen dürfen ------------------------------------------------------------

static func _camel(k: MeshKit, cloth: Color, coat: Color) -> void:
	k.paint(coat, 0.2).push(Vector3(0, 0.62, -0.08)).sph(Vector3(0.27, 0.27, 0.50), 16, 11).pop()
	for z: float in [0.22, -0.42]:
		k.push(Vector3(0, 0.84, z)).sph(Vector3(0.17, 0.20, 0.15), 11, 8).pop()
	k.tube([Vector3(0, 0.62, 0.34), Vector3(0, 0.62, 0.56), Vector3(0, 0.84, 0.70), Vector3(0, 1.10, 0.70)], [0.16, 0.13, 0.10, 0.09], 9)
	k.push(Vector3(0, 1.17, 0.78), Vector3(12, 0, 0)).sph(Vector3(0.135, 0.13, 0.21), 13, 9).pop()
	k.paint(CHALK, 0.25).push(Vector3(0, 1.11, 0.92)).sph(Vector3(0.105, 0.085, 0.105), 10, 7).pop()
	k.paint(coat.darkened(0.2), 0.1).push(Vector3(0, 1.31, 0.72)).ball(0.075, 8).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.085, 1.26, 0.86), 0.055)
		k.paint(coat.darkened(0.1), 0.2).push(Vector3(s * 0.125, 1.28, 0.68), Vector3(0, 0, -s * 34)).sph(Vector3(0.04, 0.085, 0.03), 7, 5).pop()
		for z: float in [0.26, -0.40]:
			k.paint(coat.darkened(0.06), 0.2).tube([Vector3(s * 0.15, 0.50, z), Vector3(s * 0.16, 0.28, z + signf(z) * 0.10), Vector3(s * 0.16, 0.08, z + signf(z) * 0.24)], [0.075, 0.055, 0.05], 7)
			k.paint(F.TIMBER.darkened(0.2), 0.3).push(Vector3(s * 0.16, 0.06, z + signf(z) * 0.27)).sph(Vector3(0.065, 0.045, 0.08), 7, 5).pop()
	M.smile(k, Vector3(0, 1.08, 1.02), 0.06, 0.012, 0.02)
	k.paint(cloth, 0.3).push(Vector3(0, 0.66, -0.10)).sph(Vector3(0.295, 0.27, 0.26), 14, 9).pop()
	k.paint(F.GOLD, 0.7).push(Vector3(0, 0.93, -0.10)).rbox(Vector3(0.36, 0.09, 0.40), 0.04, 2).pop()
	for i in 4:
		for s: float in [-1.0, 1.0]:
			k.push(Vector3(s * 0.29, 0.52, -0.26 + i * 0.11)).ball(0.026, 6).pop()


static func _rides(o: Dictionary) -> void:
	var k: MeshKit
	# Tierkarussell: Kamele statt Schnecke, Ente, Hase
	for e: Array in [["carousel_snail", D.RUBY, Color("dca766")], ["carousel_duck", D.TURK, Color("ecd2a8")], ["carousel_bunny", D.LAPIS, Color("b9804f")]]:
		k = MeshKit.new()
		M._pole(k)
		_camel(k, e[1], e[2])
		o[e[0]] = k
	# Törtchenrad: Gondeln als fliegende Teppiche mit Baldachin
	k = MeshKit.new()
	k.push(Vector3(0, -1.75, 0))
	for i in 9:
		var x := -0.72 + i * 0.18
		k.paint([D.RUBY, F.HONEY, D.TURK][i % 3], 0.2).push(Vector3(x, 0.09 + pow(absf(x) / 0.72, 2.0) * 0.13, 0), Vector3(0, 0, x * 24)).rbox(Vector3(0.20, 0.07, 1.0), 0.02, 1).pop()
	for s: float in [-1.0, 1.0]:
		for i in 6:
			k.paint(F.GOLD, 0.6).push(Vector3(s * 0.84, 0.24, -0.42 + i * 0.168), Vector3(0, 0, s * 34)).rbox(Vector3(0.15, 0.04, 0.04), 0.012, 1).pop()
		k.paint(F.GOLD, 0.75).rod(Vector3(s * 0.62, 0.20, 0), Vector3(s * 0.46, 1.36, 0), 0.03, 6)
	k.paint(D.LAPIS, 0.15).push(Vector3(0, 0.30, 0)).rbox(Vector3(0.98, 0.14, 0.40), 0.06, 2).pop()
	k.push(Vector3(0, 0.56, -0.24)).rbox(Vector3(0.98, 0.36, 0.10), 0.045, 2).pop()
	k.push(Vector3(0, 1.30, 0)).lathe([Vector2(0.66, 0), Vector2(0.64, 0.05), Vector2(0.34, 0.26), Vector2(0.10, 0.52), Vector2(0, 0.56)], 16, [D.RUBY, CHALK]).pop()
	for i in 16:
		var a := TAU * (i + 0.5) / 16
		k.paint([D.RUBY, CHALK][i % 2], 0.15).push(Vector3(cos(a) * 0.65, 1.33, sin(a) * 0.65), Vector3(0, 90 - rad_to_deg(a), 0)).prism(PackedVector2Array([Vector2(-0.13, 0), Vector2(-0.13, -0.07), Vector2(0, -0.17), Vector2(0.13, -0.07), Vector2(0.13, 0)]), 0.02).pop()
	k.paint(F.GOLD, 0.85).push(Vector3(0, 1.92, 0)).ball(0.09, 9).pop()
	k.pop()
	o["ferris_gondola"] = k
	# Drehtassen als Teekannen
	for i in 3:
		k = MeshKit.new()
		var c: Color = [D.RUBY, D.TURK, D.LAPIS][i]
		k.paint(F.GOLD, 0.8).lathe([Vector2(0, 0), Vector2(0.7, 0), Vector2(1.10, 0.10), Vector2(1.08, 0.16), Vector2(0.6, 0.09)], 26)
		k.paint(c, 0.7).lathe([Vector2(0.45, 0.07), Vector2(0.86, 0.22), Vector2(1.0, 0.46), Vector2(0.95, 0.72), Vector2(0.88, 0.80), Vector2(0.80, 0.80), Vector2(0.78, 0.40), Vector2(0, 0.30)], 28)
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.80, 0)).torus(0.86, 0.045, 28, 7).pop()
		for j in 12:
			var a := TAU * j / 12
			k.paint([CHALK, F.GOLD][j % 2], 0.5).push(Vector3(cos(a) * 0.985, 0.47, sin(a) * 0.985), Vector3(0, -rad_to_deg(a), 45)).rbox(Vector3(0.05, 0.15, 0.15), 0.015, 1).pop()
		k.paint(F.GOLD, 0.8).tube([Vector3(0.92, 0.40, 0), Vector3(1.22, 0.50, 0), Vector3(1.32, 0.84, 0), Vector3(1.48, 0.98, 0)], [0.17, 0.12, 0.08, 0.07], 10)
		k.tube([Vector3(-0.90, 0.72, 0), Vector3(-1.28, 0.78, 0), Vector3(-1.34, 0.42, 0), Vector3(-0.92, 0.30, 0)], 0.06, 7)
		k.push(Vector3(0, 0.3, 0)).cyl(0.05, 0.42, 0.01, 8).pop()
		k.push(Vector3(0, 0.74, 0)).torus(0.2, 0.035, 16, 6).pop()
		o["cups_cup%d" % i] = k
	# Scooter als Käfer
	for ci in 4:
		k = MeshKit.new()
		var c: Color = [D.LAPIS, D.RUBY, D.TURK, Color("8a5cb0")][ci]
		k.paint(M.DARK, 0.4).push(Vector3(0, 0.12, 0)).rbox(Vector3(1.2, 0.16, 1.35), 0.08).pop()
		k.paint(c, 0.8).push(Vector3(0, 0.34, -0.10)).sph(Vector3(0.70, 0.32, 0.74), 22, 13).pop()
		k.paint(c.darkened(0.3), 0.3).push(Vector3(0, 0.5, -0.12)).sph(Vector3(0.42, 0.18, 0.42), 14, 8).pop()
		k.paint(c, 0.8).push(Vector3(0, 0.66, -0.5)).rbox(Vector3(0.8, 0.5, 0.18), 0.09).pop()
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.36, 0.44), Vector3(76, 0, 0)).torus(0.52, 0.035, 24, 6).pop()
		k.paint(D.DEEP.lightened(0.2), 0.5).push(Vector3(0, 0.36, 0.66)).sph(Vector3(0.34, 0.23, 0.24), 16, 10).pop()
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.54, 0.74), Vector3(40, 0, 0)).lathe([Vector2(0.08, 0), Vector2(0.05, 0.16), Vector2(0, 0.32)], 9).pop()
		for s: float in [-1.0, 1.0]:
			M.eye(k, Vector3(s * 0.20, 0.48, 0.80), 0.105)
			k.paint(D.DEEP.lightened(0.2), 0.4).tube([Vector3(s * 0.16, 0.54, 0.72), Vector3(s * 0.32, 0.80, 0.80), Vector3(s * 0.48, 0.84, 0.92)], [0.025, 0.02, 0.016], 6)
			k.paint(F.HONEY, 0.4).push(Vector3(s * 0.49, 0.845, 0.93)).ball(0.05, 8).pop()
			for z: float in [0.32, -0.12, -0.52]:
				k.paint(D.DEEP.lightened(0.2), 0.4).tube([Vector3(s * 0.58, 0.28, z), Vector3(s * 0.80, 0.32, z + 0.03), Vector3(s * 0.86, 0.08, z + 0.08)], [0.055, 0.045, 0.03], 6)
		M.smile(k, Vector3(0, 0.29, 0.895), 0.13, 0.02, 0.03)
		o["bumper_car%d" % ci] = k
	_slide(o)


## Riesenrutsche: eine hohe Düne mit Palast obendrauf, die Bahn läuft außen herum. Gleiche Bahn wie sonst.
static func _slide(o: Dictionary) -> void:
	var MM := ModelsMore
	var H := ModelsMore.SLIDE_H
	var k := MeshKit.new()
	queue(k, 3, 4, D.RUBY, F.HONEY)
	k.push(Vector3(0, 0, -1.0))
	k.paint(D.SAND, 0.06).push(Vector3(0, 0.06, 0)).rbox(Vector3(5.8, 0.12, 5.8), 0.06).pop()
	# die Düne: geschichteter Sand, nach oben schmaler
	var prof := [Vector2(2.05, 0.06)]
	for i in 25:
		var t := i / 24.0
		prof.push_back(Vector2(lerpf(1.62, 0.98, t) + 0.05 * sin(t * 40.0), lerpf(0.3, H, t)))
	for i in prof.size() - 1:
		k.paint(D.SAND.lerp(CLAY, 0.18 + 0.30 * (0.5 + 0.5 * sin(i * 1.7))), 0.05).lathe([prof[i], prof[i + 1]], 26)
	k.paint(CHALK, 0.15).push(Vector3(0, H, 0)).lathe([Vector2(0.98, 0), Vector2(1.28, 0.12), Vector2(1.28, 0.30), Vector2(0, 0.30)], 24).pop()
	for i in 8:
		var a := TAU * i / 8
		k.paint(F.GOLD, 0.7).push(Vector3(cos(a) * 1.1, H + 0.28, sin(a) * 1.1)).lathe([Vector2(0.08, 0), Vector2(0.045, 0.1), Vector2(0.045, 1.05), Vector2(0.10, 1.18)], 8).pop()
	k.paint(D.TURK, 0.4).push(Vector3(0, H + 1.42, 0)).cyl(1.36, 0.12, 0.04, 26).pop()
	_dome(k, Vector3(0, H + 1.54, 0), 1.12, D.TURK)
	k.paint(F.GOLD, 0.85).push(Vector3(0, H + 3.95, 0)).prism(G._crescent(0.36), 0.08).pop()
	for i in 10:
		var a := TAU * (i + 0.5) / 10
		lantern(k, Vector3(cos(a) * 1.28, H + 1.08, sin(a) * 1.28), 0.62)
	var n := 84
	for side in 3:
		var first := k.v.size()
		k.paint([F.HONEY.lightened(0.15), D.RUBY, D.RUBY][side], 0.7)
		for i in n + 1:
			var p := MM.slide_point(float(i) / n)
			var out := Vector3(p.x, 0, p.z).normalized()
			match side:
				0:
					k._vert(p - out * 0.42, Vector3.UP)
					k._vert(p + out * 0.42, Vector3.UP)
				1:
					k._vert(p + out * 0.42 + Vector3.DOWN * 0.12, -out)
					k._vert(p + out * 0.46 + Vector3.UP * 0.3, -out)
				2:
					k._vert(p + out * 0.5 + Vector3.UP * 0.3, out)
					k._vert(p + out * 0.5 + Vector3.DOWN * 0.22, out)
		k._grid(first, 2, n + 1)
	var rim := []
	var under := k.v.size()
	k.paint(CLAY2, 0.2)
	for i in n + 1:
		var p := MM.slide_point(float(i) / n)
		var out := Vector3(p.x, 0, p.z).normalized()
		rim.push_back(p + out * 0.48 + Vector3.UP * 0.3)
		k._vert(p - out * 0.42 + Vector3.DOWN * 0.2, Vector3.DOWN)
		k._vert(p + out * 0.5 + Vector3.DOWN * 0.2, Vector3.DOWN)
	k._grid(under, 2, n + 1)
	k.paint(F.GOLD, 0.7).tube(rim, 0.07, 7)
	k.push(Vector3(0.62, 0.06, 1.50), Vector3(-3, 24, 0))
	k.paint(CHALK, 0.15).prism(_ogee(0.46, 1.45), 0.12)
	k.paint(D.DEEP, 0.2).push(Vector3(0, 0, 0.03)).prism(_ogee(0.34, 1.20), 0.12).pop()
	k.pop()
	k.pop()
	o["slide_base"] = k


## Die übrigen Bahnen: grüne Hügel werden Dünen, Bonbonfarben werden Lehm, Rubin, Türkis und Lapis.
static func _sandy(o: Dictionary) -> void:
	for id: String in ["train_base", "train_tail", "train_piece", "train_piecehi", "stage_base", "puppet_base", "fun_base", "game_race", "game_claw"]:
		var k: MeshKit = o[id]
		for i in k.c.size():
			var c := k.c[i]
			if id == "game_race" and k.v[i].y < 5.2 and absf(k.v[i].x) < 4.6 or id == "game_claw" and k.v[i].y > 1.36 and k.v[i].y < 3.5:
				continue   # Bahnen und Kugeln behalten ihre Farben, danach richtet sich das Spiel
			if c.s < 0.16 or c.v < 0.22:
				continue
			var to := D.SAND
			if c.h > 0.16 and c.h < 0.43:
				to = D.SAND if id == "train_base" or k.v[i].y < 0.16 else D.TURK
			elif c.h >= 0.43 and c.h < 0.56:
				to = D.TURK
			elif c.h >= 0.56 and c.h < 0.70:
				to = D.LAPIS
			elif c.h >= 0.70 and c.h < 0.86:
				to = CLAY2
			elif c.h >= 0.86 or c.h < 0.03:
				to = D.RUBY
			else:
				continue
			var l := clampf(c.v / 0.9, 0.86 if to == D.SAND else 0.55, 1.15)
			k.c[i] = Color(to.r * l, to.g * l, to.b * l, c.a).lerp(c, 0.12)
