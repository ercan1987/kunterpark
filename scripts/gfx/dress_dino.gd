class_name DressDino
extends RefCounted
## Das Steinzeitkleid: Findlinge, Baumstämme, Lederhäute, Riesenknochen, Eier und Farne. Aufbau wie die anderen Kleider.
## Saurier und Knochen kommen aus dino_kit.gd.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const K := preload("res://scripts/gfx/dino_kit.gd")
const J := preload("res://scripts/gfx/dress_jungle.gd")
const ROCK := Color("cfa27a")
const ROCK2 := Color("b5825c")
const ROCK3 := Color("e6c49a")
const WOOD := Color("9a6a42")
const WOOD2 := Color("b98755")
const HIDE := Color("e9b877")
const HIDE2 := Color("c9804a")
const ROPE := Color("ecd9a6")
const FERN := Color("6ea04a")
const FERN2 := Color("a8b84a")
const LAVA := Color("ff7a2a")
const GLOW := Color("ffcf5a")
const CREAM := Color("fff3d8")
const DARK := Color("4a3030")
const TEAL := Color("3fa39a")
const PLUM := Color("8d6bc0")
const RUST := Color("d9683c")
const SUNNY := Color("f3b13f")
const NAMES := ["hotel_", "staff_cleaner", "staff_mechanic", "staff_guard", "staff_watch", "shop_", "seller_shop_", "toilet_door", "world_gate", "world_fence", "desk_booth", "desk_post", "deco_bench", "deco_lamp", "deco_bin", "deco_flowers", "deco_planter",
	"ferris_base", "ferris_wheel", "ferris_gondola", "cups_base", "cups_cup", "bumper_base", "bumper_car", "slide_base", "train_base", "train_tail", "train_piece", "train_piecehi", "stage_base", "puppet_base", "fun_base",
	"game_ducks", "game_cans", "game_wheel", "game_rings", "game_whack", "game_race", "game_claw", "held_ice", "toss_ice", "held_donut", "toss_donut", "held_cup", "toss_cup"]


static func wants(n: String) -> bool:
	return NAMES.any(func(p: String) -> bool: return n.begins_with(p))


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

## Runder Findling
static func rock(k: MeshKit, p: Vector3, r: Vector3, seed_ := 0.0, c := ROCK, moss := true) -> void:
	K.boulder(k, p, r, c, seed_, FERN2 if moss else Color(0, 0, 0, 0), 10 if maxf(r.x, r.z) > 0.5 else 8)


## Mauer aus übereinanderliegenden runden Steinen, Mitte unten bei p, Breite w, Höhe h, Tiefe d
static func wall(k: MeshKit, p: Vector3, w: float, h: float, d: float, c := ROCK, size := 0.42) -> void:
	k.paint(c.darkened(0.28), 0.05).push(p + Vector3(0, h * 0.5, 0)).rbox(Vector3(w - 0.08, h - 0.04, d * 0.72), 0.05, 1).pop()
	var rows := maxi(1, roundi(h / size))
	for j in rows:
		var n := maxi(1, roundi(w / (size * 1.32)))
		for i in n + (j % 2):
			var ww := w / n
			var x := -w * 0.5 + ww * (i + (0.0 if j % 2 else 0.5))
			var cut := 0.5 if j % 2 and (i == 0 or i == n) else 1.0
			if cut < 1.0:
				x += ww * 0.25 * (1.0 if i == 0 else -1.0)
			var q := i * 1.7 + j * 2.9 + p.x
			k.paint(c.lerp([ROCK2, ROCK3, Color("b9a08e")][int(absf(q * 3.0)) % 3], 0.45), 0.1).push(p + Vector3(x, h / rows * (j + 0.5), 0), Vector3(0, 0, sin(q) * 5.0)).rbox(Vector3(ww * 0.95 * cut, h / rows * 0.94, d * (0.96 + 0.05 * sin(q * 2.0))), minf(ww, h / rows) * 0.30, 1).pop()


## Baumstamm von a nach b mit hellen Enden, Seilwicklung bei wrap (0..1, negativ: keine)
static func beam(k: MeshKit, a: Vector3, b: Vector3, r: float, c := WOOD, wrap := -1.0) -> void:
	k.paint(c, 0.12).rod(a, b, r, 9)
	var d := (b - a).normalized()
	k.paint(Color("e8c690"), 0.12).rod(a - d * 0.012, a + d * 0.004, r * 0.84, 9).rod(b - d * 0.004, b + d * 0.012, r * 0.84, 9)
	if wrap >= 0.0:
		var q := a.lerp(b, wrap)
		for i in 3:
			k.paint(ROPE.darkened(0.05 * i), 0.1).rod(q + d * r * (i - 1.45) * 0.55, q + d * r * (i - 0.95) * 0.55, r * 1.14, 9)


static func rope(k: MeshKit, a: Vector3, b: Vector3, sag: float, r := 0.03) -> void:
	var pts := []
	for i in 8:
		var t := i / 7.0
		pts.push_back(a.lerp(b, t) - Vector3(0, sin(t * PI) * sag, 0))
	k.paint(ROPE, 0.1).tube(pts, r, 5)


static func fern(k: MeshKit, p: Vector3, s: float, c := FERN, n := 7) -> void:
	var W := preload("res://scripts/gfx/models_wild.gd")
	for i in n:
		W.leaf(k, p, i * 2.4, s * (0.86 + 0.12 * (i % 3)), s * 0.15, s * (0.62 - 0.05 * (i % 4)), s * 0.42, c.darkened(0.12), c.lerp(FERN2, 0.35 + 0.3 * (i % 2)), 6, 0.5, 0.2)


## Feuerschale: Steinschüssel auf einem Knochenfuß, oben glüht Lava
static func bowl(k: MeshKit, p: Vector3, s: float) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(ROCK2, 0.1).lathe([Vector2(0.10, 0), Vector2(0.22, 0.06), Vector2(0.30, 0.22), Vector2(0.27, 0.24), Vector2(0, 0.17)], 11)
	k.paint(LAVA, 0.4, 1.3).push(Vector3(0, 0.19, 0)).lathe([Vector2(0.24, 0), Vector2(0.20, 0.12), Vector2(0.10, 0.30), Vector2(0, 0.46)], 9).pop()
	k.paint(GLOW, 0.4, 1.7).push(Vector3(0.02, 0.21, 0.05)).lathe([Vector2(0.14, 0), Vector2(0.12, 0.10), Vector2(0, 0.30)], 8).pop()
	k.pop()


## Hängelaterne: glühender Bernstein im Seilnetz
static func lantern(k: MeshKit, p: Vector3, s: float) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(Color("ffa23a"), 0.8, 1.1).sph(Vector3(0.115, 0.145, 0.115), 11, 8)
	k.paint(DARK, 0.3).push(Vector3(0.02, 0.01, 0.098)).sph(Vector3(0.026, 0.036, 0.012), 7, 4).pop()
	k.paint(ROPE, 0.1).push(Vector3(0, 0.125, 0)).cyl(0.045, 0.05, 0.01, 8).pop().rod(Vector3(0, 0.15, 0), Vector3(0, 0.36, 0), 0.012, 4)
	for i in 4:
		var a := TAU * i / 4.0 + 0.4
		k.tube([Vector3(0, 0.15, 0), Vector3(cos(a) * 0.125, 0.0, sin(a) * 0.125), Vector3(0, -0.15, 0)], 0.010, 4)
	k.pop()


static func _arch(w: float, h: float) -> PackedVector2Array:
	return DressSnow._arch(w, h)


## Höhleneingang mit Steinbogen und Ledervorhang
static func doorway(k: MeshKit, p: Vector3, c: Color, s := 1.0) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(DARK, 0.1).prism(_arch(0.52, 1.72), 0.10)
	for i in 9:
		var a := PI * i / 8.0
		var q := Vector3(-cos(a) * 0.60, 1.16 + sin(a) * 0.62, 0.06)
		rock(k, q, Vector3(0.20, 0.17, 0.17), i * 1.3, [ROCK, ROCK3, ROCK2][i % 3], false)
	for g: float in [-1.0, 1.0]:
		for i in 4:
			rock(k, Vector3(g * 0.62, 0.14 + i * 0.29, 0.06), Vector3(0.20, 0.16, 0.18), i * 2.1 + g, [ROCK2, ROCK, ROCK3][i % 3], false)
		k.paint(c.lerp(HIDE, 0.25) if g > 0 else c, 0.1).push(Vector3(g * 0.27, 0.80, 0.09), Vector3(0, g * -16, g * 3)).rbox(Vector3(0.40, 1.42, 0.05), 0.02, 1).pop()
	for i in 6:
		k.paint([CREAM, GLOW][i % 2], 0.2).push(Vector3(-0.36 + i * 0.145, 0.52 + 0.06 * (i % 2), 0.14)).sph(Vector3(0.045, 0.06, 0.02), 7, 4).pop()
	K.bone(k, Vector3(-0.62, 1.56, 0.16), Vector3(0.62, 1.56, 0.16), 0.055)
	k.pop()


static func window(k: MeshKit, p: Vector3, yaw := 0.0, s := 1.0) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	k.paint(Color("ffd98a"), 0.4, 1.1).push(Vector3(0, 0.34, 0.0)).sph(Vector3(0.30, 0.33, 0.06), 16, 8).pop()
	for i in 10:
		var a := TAU * i / 10.0
		rock(k, Vector3(cos(a) * 0.35, 0.34 + sin(a) * 0.38, 0.03), Vector3(0.125, 0.115, 0.10), i * 1.9, [ROCK3, ROCK2, ROCK][i % 3], false)
	k.paint(K.BONE, 0.25).push(Vector3(0, 0.34, 0.06)).rbox(Vector3(0.055, 0.60, 0.04), 0.02, 1).pop().push(Vector3(0, 0.34, 0.06)).rbox(Vector3(0.56, 0.055, 0.04), 0.02, 1).pop()
	k.pop()


## Lederhaut-Dach mit Fransenkante: Mitte p, Breite w, Tiefe d. Vorn hängt sie über
static func skin_roof(k: MeshKit, p: Vector3, w: float, d: float, c: Color, sag := 0.16) -> void:
	k.push(p)
	for side in 2:
		var first := k.v.size()
		for j in 9:
			var v := j / 8.0
			for i in 13:
				var u := i / 12.0
				var edge := 1.0 + 0.05 * sin(i * 2.1 + j)
				var y := -sag * 0.55 * sin(u * PI * 2.0 - PI * 0.5) - sag * 0.5 - 0.10 * v - (0.30 * pow(maxf(0.0, (v - 0.80) / 0.20), 1.5) + 0.04 * (i % 2) * (1.0 if j == 8 else 0.0))
				var spot := sin(u * 13.0 + 1.0) * sin(v * 9.0 + u * 5.0)
				k.paint((c.lerp(CREAM, 0.42) if spot > 0.62 else c).darkened(0.12 * side + 0.10 * (1.0 if j == 8 else 0.0)), 0.1)
				k._vert(Vector3((u - 0.5) * w * edge, y - side * 0.035, (v - 0.5) * d), Vector3(0, 1.0 if side == 0 else -1.0, 0.25 if j > 6 else 0.0))
		k._grid(first, 13, 9)
	k.pop()


## Saurierkapuze für Helfer und Verkäufer: Köpfchen mit Zacken und Augen. r = Kopfbreite, Kopf bei (0, 0, 0)
static func cap(k: MeshKit, c: Color, r: float) -> void:
	k.push(Vector3(0, r * 0.30, -r * 0.06), Vector3(-6, 0, 0))
	k.paint(c, 0.15).lathe([Vector2(r * 1.14, -r * 0.06), Vector2(r * 1.13, r * 0.18), Vector2(r * 0.98, r * 0.52), Vector2(r * 0.62, r * 0.82), Vector2(0, r * 0.94)], 20)
	k.paint(c.lightened(0.12), 0.15).push(Vector3(0, r * 0.04, r * 0.80), Vector3(4, 0, 0)).sph(Vector3(r * 0.66, r * 0.17, r * 0.62), 16, 8).pop()          # Schnauze als Schirm
	for i in 5:
		k.paint(Color.WHITE, 0.4).push(Vector3((i - 2) * r * 0.24, -r * 0.05, r * (1.33 - 0.05 * absf(i - 2.0) * absf(i - 2.0))), Vector3(180, 0, 0)).lathe([Vector2(r * 0.07, 0), Vector2(0, r * 0.16)], 5).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(c, 0.2).push(Vector3(g * r * 0.42, r * 0.70, r * 0.46)).ball(r * 0.25, 9).pop()
		k.paint(Color.WHITE, 0.5).push(Vector3(g * r * 0.43, r * 0.73, r * 0.56)).ball(r * 0.19, 9).pop()
		k.paint(DARK, 0.7).push(Vector3(g * r * 0.42, r * 0.74, r * 0.70)).sph(Vector3(r * 0.10, r * 0.12, r * 0.06), 8, 5).pop()
		k.paint(DARK, 0.2).push(Vector3(g * r * 0.18, r * 0.18, r * 1.24)).ball(r * 0.05, 5).pop()
	for i in 4:
		var a := deg_to_rad(8.0 + i * 34.0)
		k.paint(SUNNY if c != SUNNY else RUST, 0.2).push(Vector3(0, cos(a) * r * 0.92, -sin(a) * r * 1.06), Vector3(-rad_to_deg(a), 0, 0)).lathe([Vector2(r * 0.17, -r * 0.05), Vector2(0, r * 0.32)], 6).pop()
	k.pop()


# --- Buden: wird von ModelsFilm gerufen ----------------------------------------------------------------------------

static func counter(k: MeshKit, c1: Color, c2: Color) -> void:
	var a := warm(c1)
	k.paint(ROCK2, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.94, 0.1, 1.94), 0.04).pop()
	k.paint(ROCK2.darkened(0.25), 0.05).push(Vector3(0, 0.46, -0.08)).rbox(Vector3(1.44, 0.74, 1.22), 0.04, 1).pop()
	wall(k, Vector3(0, 0.08, 0.60), 1.72, 0.78, 0.26, ROCK, 0.27)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.76, 0.08, -0.08), Vector3(0, 90, 0))
		wall(k, Vector3.ZERO, 1.30, 0.78, 0.24, ROCK, 0.27)
		k.pop()
	k.paint(ROCK3, 0.2).push(Vector3(0, 0.885, 0.32)).rbox(Vector3(1.92, 0.13, 0.94), 0.06, 2).pop()          # Steinplatte
	# Lederschurz mit Fußabdruck
	k.paint(a, 0.1).push(Vector3(0, 0.62, 0.775)).rbox(Vector3(0.92, 0.52, 0.045), 0.018, 1).pop().push(Vector3(0, 0.945, 0.36)).rbox(Vector3(0.92, 0.045, 0.90), 0.015, 1).pop()
	k.push(Vector3(0, 0.60, 0.805), Vector3(90, 0, 0), Vector3.ONE)
	K.track(k, Vector3.ZERO, 0.42, 180.0, CREAM.lerp(warm(c2), 0.2))
	k.pop()
	for i in 6:
		k.paint([CREAM, warm(c2)][i % 2], 0.1).push(Vector3(-0.38 + i * 0.152, 0.335, 0.785), Vector3(180, 0, 0)).lathe([Vector2(0.05, 0), Vector2(0, 0.10)], 5).pop()
	for s: float in [-1.0, 1.0]:
		fern(k, Vector3(s * 0.82, 0.08, 0.80), 0.42, FERN, 6)
	K.egg(k, Vector3(0.70, 0.94, 0.62), 0.25, CREAM, a, Vector3(0, 0, -6), 11)


## Lederdach auf vier Riesenknochen
static func awning(k: MeshKit, y: float, c1: Color, _c2: Color) -> void:
	for x: float in [-0.84, 0.84]:
		for z: float in [-0.76, 0.76]:
			K.bone(k, Vector3(x, 0.14, z), Vector3(x, y - 0.02 + (0.16 if z < 0 else 0.0), z), 0.066)
	for z: float in [-0.80, 0.80]:
		beam(k, Vector3(-1.04, y + (0.17 if z < 0 else 0.02), z), Vector3(1.04, y + (0.17 if z < 0 else 0.02), z), 0.065, WOOD2, 0.10)
	skin_roof(k, Vector3(0, y + 0.42, 0.05), 2.10, 2.16, warm(c1))
	for x: float in [-0.95, 0.95]:
		lantern(k, Vector3(x, y - 0.42, 0.94), 0.95)
	for s: float in [-1.0, 1.0]:                # Stoßzähne vorn
		k.paint(K.HORN, 0.4).tube([Vector3(s * 0.98, y + 0.16, 0.84), Vector3(s * 1.10, y + 0.12, 1.02), Vector3(s * 1.10, y + 0.26, 1.18), Vector3(s * 1.02, y + 0.42, 1.22)], [0.065, 0.058, 0.040, 0.010], 8)


static func booth(k: MeshKit, c1: Color, c2: Color) -> void:
	var a := warm(c1)
	k.paint(ROCK2, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.9, 0.1, 3.9), 0.05).pop()
	wall(k, Vector3(0, 0.1, -1.68), 5.4, 2.6, 0.30, ROCK, 0.52)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 2.68, 0.1, -0.35), Vector3(0, 90, 0))
		wall(k, Vector3.ZERO, 2.7, 2.6, 0.30, ROCK, 0.52)
		k.pop()
		K.bone(k, Vector3(s * 2.70, 0.2, 1.18), Vector3(s * 2.70, 2.75, 1.18), 0.13)
		K.skull(k, Vector3(s * 2.70, 2.62, 1.05), 0.62, Vector3(6, s * 14, 0), true)
	wall(k, Vector3(0, 0.1, 0.98), 5.2, 0.80, 0.28, ROCK, 0.30)
	k.paint(ROCK3, 0.2).push(Vector3(0, 0.95, 0.95)).rbox(Vector3(5.6, 0.14, 0.56), 0.06, 2).pop()
	k.paint(a, 0.1).push(Vector3(0, 0.58, 1.16)).rbox(Vector3(3.4, 0.58, 0.05), 0.02, 1).pop()
	for i in 5:
		k.push(Vector3(-1.32 + i * 0.66, 0.56, 1.19), Vector3(90, 0, 0))
		K.track(k, Vector3.ZERO, 0.46, 180.0 + (12 if i % 2 else -12), [CREAM, warm(c2)][i % 2])
		k.pop()
	beam(k, Vector3(-3.05, 2.70, 1.16), Vector3(3.05, 2.70, 1.16), 0.13, WOOD2, 0.06)
	skin_roof(k, Vector3(0, 3.18, -0.25), 6.0, 3.5, a, 0.30)
	var roof := func(x: float, z: float) -> float:
		var v := (z + 0.25) / 3.5 + 0.5
		return 3.14 - 0.165 * cos(x / 3.0 * PI) - 0.15 - 0.10 * v - 0.30 * pow(maxf(0.0, (v - 0.80) / 0.20), 1.5)
	ModelsMore.seal(k, roof, 2.7, 2.68, -1.68, 1.05, WOOD2, WOOD2)
	for x: float in [-1.6, 0.0, 1.6]:
		lantern(k, Vector3(x, 2.20, 1.2), 1.35)
	for s: float in [-1.0, 1.0]:
		fern(k, Vector3(s * 2.55, 0.1, 1.55), 0.75, FERN)


## Eingang der Bahnen: Steinplatten, Knochenpfosten mit Seil
static func queue(k: MeshKit, w: int, d: int, c1: Color, c2: Color) -> void:
	var hw := w * 1.0
	var zf := d * 1.0
	k.paint(Color("d9a878"), 0.1).push(Vector3(0, 0.035, zf - 1.0)).rbox(Vector3(w * 2 - 0.12, 0.07, 1.9), 0.03, 1).pop()
	for i in 3:                                 # Trittplatten mit Riesenspuren
		k.paint(ROCK3, 0.1).push(Vector3(0.10 * (1 if i % 2 else -1), 0.06, zf - 1.62 + i * 0.62), Vector3(0, i * 25, 0)).cyl(0.52, 0.06, 0.03, 9).pop()
		K.track(k, Vector3(0.10 * (1 if i % 2 else -1), 0.124, zf - 1.62 + i * 0.62), 0.62, 180.0 + (10 if i % 2 else -10), ROCK2.darkened(0.18))
	for s: float in [-1.0, 1.0]:
		var last := Vector3.ZERO
		var n := int((hw - 1.3) / 1.5) + 1
		for i in n + 1:
			var p := Vector3(s * lerpf(1.25, hw - 0.35, float(i) / n), 0.06, zf - 0.62)
			K.bone(k, p + Vector3(0, 0.08, 0), p + Vector3(0, 0.70, 0), 0.052)
			if i % 2 == 0:
				K.egg(k, p + Vector3(0, 0.76, 0), 0.24, CREAM, warm([c1, c2][i / 2 % 2]), Vector3.ZERO, 9)
			if i > 0:
				rope(k, last + Vector3.UP * 0.60, p + Vector3.UP * 0.60, 0.15)
			last = p


## Jede Farbe in der Urzeitpalette
static func warm(c: Color) -> Color:
	if c.s < 0.14:
		return CREAM
	var h := c.h
	if h < 0.04 or h > 0.90:
		return RUST
	if h < 0.10:
		return HIDE2
	if h < 0.18:
		return SUNNY
	if h < 0.44:
		return FERN
	if h < 0.70:
		return TEAL
	return PLUM


# --- Leute ---------------------------------------------------------------------------------------------------------

## Helfer: Saurierkapuze, Fellumhang mit Tupfen, Zahnkette
static func _crew(o: Dictionary) -> void:
	for e: Array in [["cleaner", FERN, HIDE], ["mechanic", RUST, HIDE], ["guard", TEAL, HIDE2], ["watch", PLUM, HIDE]]:
		var k: MeshKit = o["staff_" + e[0]]
		ModelsFolk.strip(k, Vector2(5, 6))
		if e[0] == "cleaner":
			ModelsFolk.strip(k, Vector2(0, 6))
		var from := k.v.size()
		k.part = Vector2(5, 6)
		k.push(Vector3(0, 0.90, 0))
		cap(k, e[1], 0.252)
		k.pop()
		k.part = Vector2(0, 6)
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.90))
		var first := k.v.size()
		for i in 25:                            # Umhang mit Zipfeln
			var a := TAU * i / 24.0
			for q in 4:
				var y: float = [0.635, 0.56, 0.485, 0.435 - 0.035 * (i % 2)][q]
				var r: float = [0.150, 0.198, 0.218, 0.226][q]
				k.paint((e[2] as Color).darkened(0.16 if q == 3 else 0.0), 0.1)
				k._vert(Vector3(sin(a) * r, y, cos(a) * r), Vector3(sin(a), 0.4, cos(a)).normalized())
		k._grid(first, 4, 25)
		for i in 9:
			var a := i * 2.4
			k.paint(DARK.lerp(HIDE2, 0.4), 0.1).push(Vector3(sin(a) * 0.211, 0.515 + 0.03 * (i % 3), cos(a) * 0.211), Vector3(0, rad_to_deg(a), 0)).sph(Vector3(0.026, 0.020, 0.008), 6, 4).pop()
		k.pop()
		for i in 5:
			var a := (i - 2) * 0.36
			k.paint(K.HORN, 0.4).push(Vector3(sin(a) * 0.168, 0.600 - 0.022 * cos(a), cos(a) * 0.160), Vector3(180, 0, 0)).lathe([Vector2(0.016, 0), Vector2(0, 0.046)], 5).pop()
		ModelsFolk.fit(k, from)


# --- Essen und Trinken ----------------------------------------------------------------------------------------------

## Vulkanlimo: ein kleiner Vulkan aus Stein, oben sprudelt es orange. Höhe h
static func volcano(k: MeshKit, r: float, h: float) -> void:
	k.paint(ROCK2.darkened(0.08), 0.15).lathe([Vector2(0, 0), Vector2(r, 0), Vector2(r * 0.95, h * 0.12), Vector2(r * 0.72, h * 0.55), Vector2(r * 0.58, h), Vector2(r * 0.46, h), Vector2(r * 0.44, h * 0.90), Vector2(0, h * 0.88)], 16)
	k.paint(LAVA, 0.8, 0.35).push(Vector3(0, h * 0.90, 0)).lathe([Vector2(r * 0.50, 0), Vector2(r * 0.34, h * 0.12), Vector2(0, h * 0.16)], 13).pop()
	for i in 5:                                 # Tropfnasen
		var a := i * 1.256 + 0.5
		var l := h * [0.55, 0.32, 0.68, 0.40, 0.50][i] as float
		var d := Vector3(cos(a), 0, sin(a))
		k.paint(LAVA.lerp(GLOW, 0.3 * (i % 2)), 0.8, 0.3).tube([d * r * 0.50 + Vector3(0, h * 1.0, 0), d * r * 0.64 + Vector3(0, h * 0.96, 0), d * lerpf(r * 0.62, r * 0.98, l / h) + Vector3(0, h - l, 0)], [r * 0.11, r * 0.13, r * 0.10], 7)
	for i in 5:
		var a := i * 2.4
		k.paint([GLOW, CREAM, Color("ffb06a")][i % 3], 0.6, 0.2).push(Vector3(cos(a) * r * 0.24, h * (1.08 + 0.075 * i), sin(a) * r * 0.24)).ball(r * (0.20 - 0.018 * i), 9).pop()
	k.paint(TEAL, 0.5).rod(Vector3(r * 0.12, h * 0.95, 0), Vector3(r * 0.56, h * 1.75, 0), r * 0.09, 7)


## Ei-Eis: Kugeln in einer aufgebrochenen Eierschale, obendrauf ein Schlüpfling
static func egg_ice(k: MeshKit, s: float, n := 3) -> void:
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * s)
	K.half_egg(k, Vector3.ZERO, 0.33, 0.44, CREAM, TEAL, false, 8)
	for q in n:
		var c: Color = [Color("ffb0b8"), Color("a8dca0"), Color("ffd98a")][q % 3]
		var p: Vector3 = [Vector3(-0.13, 0.46, 0.05), Vector3(0.14, 0.48, 0.0), Vector3(0.0, 0.70, 0.02)][q] if n > 1 else Vector3(0, 0.48, 0)
		k.paint(c, 0.3).push(p).ball(0.215, 14).pop()
		for i in 5:
			var a := i * 2.4 + q
			k.paint([RUST, TEAL, PLUM][i % 3], 0.3).push(p + Vector3(cos(a) * 0.15, 0.13, sin(a) * 0.15)).ball(0.022, 5).pop()
	K.ell(k, Vector3(0.02, 0.60 + 0.115 * n, -0.03), Vector3(0.105, 0.10, 0.10), K.LEAF, Vector3.ZERO, 10)
	K.eyes(k, Vector3(0.045, 0.635 + 0.115 * n, 0.045), 0.030, Vector3(0.3, 0.05, 0.95))
	k.pop()


## Eierkeks: großes Ei mit Zuckerguss-Tupfen, schaut nach +z, r = halbe Höhe
static func egg_cookie(k: MeshKit, r: float, c: Color) -> void:
	k.push(Vector3(0, -r, 0), Vector3.ZERO, Vector3(1.02, 1, 0.42) * r * 2.0)
	k.paint(Color("e2a55c"), 0.15).lathe([Vector2(0, 0), Vector2(0.20, 0.02), Vector2(0.38, 0.16), Vector2(0.44, 0.36), Vector2(0.40, 0.60), Vector2(0.24, 0.86), Vector2(0, 1.0)], 20)
	k.pop()
	k.push(Vector3(0, -r * 0.88, r * 0.12), Vector3.ZERO, Vector3(0.86, 0.88, 0.36) * r * 2.0)
	k.paint(CREAM, 0.6).lathe([Vector2(0, 0), Vector2(0.20, 0.02), Vector2(0.38, 0.16), Vector2(0.44, 0.36), Vector2(0.40, 0.60), Vector2(0.24, 0.86), Vector2(0, 1.0)], 20)
	k.pop()
	for i in 7:
		var a := i * 2.4
		var d := 0.18 + 0.075 * i
		k.paint(c, 0.6).push(Vector3(cos(a) * d * r, sin(a) * d * r * 1.15 - r * 0.12, r * (0.47 - d * 0.22))).sph(Vector3(0.15, 0.15, 0.06) * r, 9, 5).pop()


static func _food(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Vulkanlimo
	ModelsMore._stand(k, M.CORAL, M.SUN, M.CORAL)
	k.push(Vector3(0, 2.30, 0))
	volcano(k, 0.72, 1.05)
	k.pop()
	o["shop_drink"] = k
	k = MeshKit.new()                      # Ei-Eis
	ModelsMore._stand(k, M.MINT, M.CREAM, M.MINT)
	k.push(Vector3(0, 2.28, 0))
	egg_ice(k, 1.75)
	k.pop()
	o["shop_ice"] = k
	k = MeshKit.new()                      # Dino-Eier-Bäckerei
	ModelsMore._stand(k, M.SUN, M.CORAL, M.SUN)
	k.push(Vector3(0, 3.02, 0.05), Vector3(-6, 0, 7))
	egg_cookie(k, 0.62, RUST)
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
						k.push(Vector3(0, -0.03, 0))
						egg_ice(k, 0.27 * s, n + 1)
						k.pop()
					"donut":
						for i in [1, 1, 3][n] as int:
							k.push(Vector3(0, 0.10 * s + i * 0.02, i * 0.035 - 0.03 * float(n == 2)), Vector3(0, 0, i * 24))
							egg_cookie(k, 0.082 * (s if n < 2 else 1.15), [RUST, TEAL, PLUM][i])
							k.pop()
					"cup":
						k.push(Vector3(0, -0.06, 0))
						volcano(k, 0.078 * s, 0.135 * s)
						k.pop()
				if what == "held_":
					ModelsFolk.fit(k, 0)
				o[key] = k


# --- Dienste -------------------------------------------------------------------------------------------------------

static func _service(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Medizinhöhle: großes Ei mit Pflaster
	k.paint(ROCK2, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.94, 0.1, 1.94), 0.04).pop()
	K.nest(k, Vector3(0, 0.08, -0.05), 0.90, 30)
	K.egg(k, Vector3(0, 0.12, -0.05), 2.55, CREAM, Color("8fd0b0"), Vector3.ZERO, 26)
	k.push(Vector3(0.10, 2.10, 0.62), Vector3(-34, 6, 18))
	k.paint(Color("f7a3a0"), 0.35).rbox(Vector3(0.95, 0.36, 0.10), 0.045, 3)
	k.paint(Color("fff1ea"), 0.25).rbox(Vector3(0.34, 0.32, 0.13), 0.04, 2)
	k.pop()
	var g := Color("3fa06a")
	k.push(Vector3(0, 0.14, 0.86), Vector3(-6, 0, 0))
	k.paint(ROCK2, 0.1).prism(_arch(0.44, 1.18), 0.12)
	k.paint(g, 0.3).push(Vector3(0, 0, 0.03)).prism(_arch(0.34, 1.04), 0.12).pop()
	k.pop()
	k.push(Vector3(0, 1.56, 0.86), Vector3(-14, 0, 0)).paint(Color.WHITE, 0.4).rbox(Vector3(0.38, 0.38, 0.06), 0.08, 2)
	k.paint(g, 0.5, 0.2).push(Vector3(0, 0, 0.035)).rbox(Vector3(0.26, 0.09, 0.04), 0.03, 1).pop().push(Vector3(0, 0, 0.035)).rbox(Vector3(0.09, 0.26, 0.04), 0.03, 1).pop()
	k.pop()
	o["shop_firstaid"] = k
	k = MeshKit.new()                      # Parkplan auf einer Lederhaut im Knochenrahmen
	k.paint(ROCK2, 0.1).cyl(0.92, 0.1, 0.03, 20)
	for s: float in [-1.0, 1.0]:
		K.bone(k, Vector3(s * 0.78, 0.16, 0), Vector3(s * 0.78, 2.15, 0), 0.085)
		fern(k, Vector3(s * 0.74, 0.08, 0.22), 0.45, FERN, 6)
	beam(k, Vector3(-0.96, 2.02, 0), Vector3(0.96, 2.02, 0), 0.07, WOOD2, 0.10)
	k.paint(HIDE, 0.1).push(Vector3(0, 1.28, 0)).rbox(Vector3(1.34, 1.24, 0.06), 0.025, 1).pop()
	k.paint(CREAM.darkened(0.04), 0.1).push(Vector3(0, 1.28, 0.03)).rbox(Vector3(1.16, 1.04, 0.03), 0.012, 1).pop()
	for i in 4:
		rope(k, Vector3([-0.62, 0.62, -0.62, 0.62][i], [1.84, 1.84, 0.72, 0.72][i], 0), Vector3([-0.78, 0.78, -0.78, 0.78][i], [1.98, 1.98, 0.58, 0.58][i], 0), 0.0, 0.02)
	k.paint(RUST, 0.3).tube([Vector3(-0.42, 0.95, 0.055), Vector3(-0.22, 1.22, 0.055), Vector3(0.02, 1.12, 0.055), Vector3(0.18, 1.42, 0.055), Vector3(0.42, 1.56, 0.055)], 0.026, 5)
	for e: Array in [[-0.42, 0.95, RUST], [0.02, 1.12, SUNNY], [0.42, 1.56, PLUM], [-0.30, 1.60, FERN], [0.34, 1.02, TEAL]]:
		k.paint(e[2], 0.5).push(Vector3(e[0], e[1], 0.055)).sph(Vector3(0.07, 0.07, 0.03), 10, 6).pop()
	k.push(Vector3(0, 2.52, 0), Vector3.ZERO, Vector3.ONE * 0.85)      # neugieriger Langhals als Schild
	K.longneck_head(k, Vector3.ZERO, TEAL)
	k.pop()
	k.paint(TEAL, 0.3).rod(Vector3(0, 2.02, -0.05), Vector3(0, 2.40, -0.05), 0.12, 10)
	k.paint(WOOD2, 0.12).rod(Vector3(0.62, 2.02, -0.04), Vector3(0.62, 2.30, -0.04), 0.055, 7)
	k.paint(RUST, 0.3).push(Vector3(0.62, 2.47, -0.06), Vector3(90, 0, 0)).cyl(0.29, 0.07, 0.02, 20).pop()
	k.paint(Color.WHITE, 0.6, 0.3).push(Vector3(0.62, 2.40, 0.02)).rbox(Vector3(0.09, 0.24, 0.04), 0.02, 1).pop().push(Vector3(0.62, 2.60, 0.02)).ball(0.055, 10).pop()
	o["shop_info"] = k
	k = MeshKit.new()                      # Fußabdruck-Kübel mit Farn
	k.paint(ROCK2, 0.1).lathe([Vector2(0, 0), Vector2(0.28, 0), Vector2(0.40, 0.26), Vector2(0.38, 0.46), Vector2(0.31, 0.49), Vector2(0, 0.44)], 11)
	for q: float in [-1.0, 0.0, 1.0]:
		K.ell(k, Vector3(q * 0.17, 0.07, 0.40 - 0.05 * absf(q)), Vector3(0.09, 0.075, 0.12), K.HORN, Vector3.ZERO, 8)
	fern(k, Vector3(0, 0.44, 0), 0.78, FERN, 11)
	for i in 3:
		J.flower(k, Vector3(cos(i * 2.1) * 0.18, 0.74 + 0.08 * i, sin(i * 2.1) * 0.18), 0.14, [RUST, SUNNY, Color("ff9ab0")][i], Vector3(18, 0, 14))
	o["deco_planter"] = k


# --- Klo, Tor, Zaun, Kasse -----------------------------------------------------------------------------------------

static func _toilet(o: Dictionary) -> void:
	var k := MeshKit.new()                 # zwei Höhlen unter einem dicken Stein, oben brütet ein Saurier
	k.paint(ROCK2, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.05).pop()
	k.paint(ROCK, 0.1).push(Vector3(0, 0.95, -0.52)).rbox(Vector3(1.78, 1.8, 0.70), 0.26, 3).pop()
	for x: float in [-0.80, 0.0, 0.80]:
		k.push(Vector3(x, 0.08, 0.30), Vector3(0, 90, 0))
		wall(k, Vector3.ZERO, 1.05, 1.72, 0.24, ROCK, 0.36)
		k.pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("fff0cf"), 0.3).lit(0.85).push(Vector3(s * 0.4, 0.95, -0.17)).rbox(Vector3(0.66, 1.4, 0.04), 0.01, 1).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.1, 0.12)).cyl(0.15, 0.34, 0.04, 14, 0.19).pop()
		k.paint([M.PINK, M.BLUE][int(s > 0)], 0.6).push(Vector3(s * 0.4, 0.47, 0.12), Vector3(90, 0, 0)).torus(0.13, 0.04, 16, 6).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.62, -0.08)).rbox(Vector3(0.34, 0.34, 0.14), 0.04, 1).pop()
	k.paint(ROCK2, 0.1).push(Vector3(0, 1.92, 0.02)).rbox(Vector3(2.02, 0.34, 1.72), 0.15, 3).pop()
	K.nest(k, Vector3(0, 2.06, -0.05), 0.60, 24)
	K.egg(k, Vector3(-0.26, 2.12, 0.18), 0.42, CREAM, RUST, Vector3(0, 0, 14), 11)
	k.push(Vector3(0.08, 2.08, -0.10), Vector3(0, 14, 0), Vector3.ONE * 0.62)
	K.ell(k, Vector3(0, 0.30, 0), Vector3(0.42, 0.40, 0.52), FERN2, Vector3.ZERO, 14)
	K.ell(k, Vector3(0, 0.24, 0.12), Vector3(0.34, 0.32, 0.44), K.BELLY, Vector3.ZERO, 12)
	K.longneck_neck(k, Vector3(0, 0.42, 0.18), FERN2, 0.62)
	k.pop()
	lantern(k, Vector3(0, 1.38, 0.98), 0.80)
	for s: float in [-1.0, 1.0]:
		fern(k, Vector3(s * 0.90, 0.08, 0.86), 0.40, FERN, 5)
	o["shop_toilet"] = k


static func _gate(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Steintürme, oben zwei Riesensaurier, das Schild hängt zwischen Stoßzähnen
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 3.2, 0, 0))
		for i in 7:
			var a0 := i * 0.5 + s
			var r := 1.24 - i * 0.055
			for j in 7:
				var a := TAU * j / 7.0 + a0
				rock(k, Vector3(cos(a) * r * 0.62, 0.34 + i * 0.68, sin(a) * r * 0.62), Vector3(0.66, 0.42, 0.60) * (0.92 + 0.08 * sin(j * 2.3 + i)), i * 7 + j * 1.3, [ROCK, ROCK3, ROCK2, ROCK][(i + j) % 4], i == 6 or i == 0)
		k.paint(ROCK2, 0.1).push(Vector3(0, 0.05, 0)).cyl(0.95, 4.9, 0.2, 14).pop()
		k.push(Vector3(0, 1.45, 1.12))          # Höhlenauge mit Schlüpfling
		k.paint(DARK, 0.1).push(Vector3(0, 0.30, -0.06)).sph(Vector3(0.46, 0.52, 0.10), 16, 8).pop()
		K.hatchling(k, Vector3(0, -0.12, -0.02), 0.72, [K.LEAF, K.SKY][int(s > 0)], s > 0)
		k.pop()
		bowl(k, Vector3(s * 1.45, 0.02, 1.30), 1.9)
		fern(k, Vector3(s * 0.95, 0.0, 1.45), 0.95, FERN, 9)
		fern(k, Vector3(s * -0.70, 0.0, 1.35), 0.70, FERN2, 7)
		k.pop()
	# links der T-Rex, rechts das Dreihorn, sie schauen neugierig auf den Eingang
	k.push(Vector3(-3.2, 5.55, 0.10), Vector3(0, 10, 0), Vector3.ONE * 1.42)
	K.ell(k, Vector3(0, -0.35, -0.15), Vector3(0.50, 0.55, 0.50), K.RUST, Vector3.ZERO, 14)
	K.rex_head(k, Vector3(0, 0.12, 0.0), 1.0, K.RUST, 16.0)
	k.pop()
	k.push(Vector3(3.2, 5.55, 0.10), Vector3(0, -10, 0), Vector3.ONE * 1.42)
	K.ell(k, Vector3(0, -0.35, -0.15), Vector3(0.50, 0.55, 0.50), K.SUN, Vector3.ZERO, 14)
	K.trice_head(k, Vector3(0, 0.05, 0.0), 1.08, K.SUN)
	k.pop()
	for s: float in [-1.0, 1.0]:               # Stoßzähne bilden den Bogen
		k.paint(K.HORN, 0.4).tube([Vector3(s * 2.35, 2.3, 0.1), Vector3(s * 2.10, 3.5, 0.1), Vector3(s * 1.35, 4.55, 0.1), Vector3(s * 0.30, 5.02, 0.1)], [0.30, 0.27, 0.19, 0.05], 12)
		k.paint(ROPE, 0.1).push(Vector3(s * 2.31, 2.55, 0.1), Vector3(0, 0, s * 10)).cyl(0.33, 0.30, 0.03, 12).pop()
	beam(k, Vector3(-3.35, 5.26, 0.05), Vector3(3.35, 5.26, 0.05), 0.15, WOOD2, 0.16)
	beam(k, Vector3(-3.05, 6.86, 0.0), Vector3(3.05, 6.86, 0.0), 0.13, WOOD, 0.14)
	k.paint(WOOD2.darkened(0.06), 0.15).push(Vector3(0, 6.05, 0.0)).rbox(Vector3(5.7, 1.50, 0.24), 0.20, 2).pop()
	k.paint(Color("fbe6bd"), 0.2, 0.10).push(Vector3(0, 6.05, 0.05)).rbox(Vector3(5.4, 1.22, 0.3), 0.22, 3).pop()
	for i in 7:
		K.egg(k, Vector3(-2.4 + i * 0.8, 6.94, 0.05), 0.42 + 0.10 * (i % 2), CREAM, [RUST, TEAL, PLUM, SUNNY][i % 4], Vector3(0, 0, sin(i * 2.0) * 9), 11)
	for x: float in [-1.0, 1.0]:
		lantern(k, Vector3(x * 1.15, 3.95, 0.1), 2.0)
	o["world_gate"] = k
	k = MeshKit.new()                      # Zaun: Holzpflöcke und Knochen, mit Seil gebunden
	for i in 5:
		var x := -0.80 + i * 0.40
		var h := 0.62 + 0.10 * (i % 2)
		if i == 2:
			k.paint(K.BONE, 0.25).tube([Vector3(x, 0.05, 0.03), Vector3(x, h, 0.03)], 0.050, 7)
			for g: float in [-1.0, 1.0]:
				k.push(Vector3(x + g * 0.055, h + 0.03, 0.03)).ball(0.072, 7).pop()
		else:
			k.paint(WOOD if i % 2 else WOOD2, 0.12).rod(Vector3(x, 0, 0.03), Vector3(x, h, 0.03), 0.072, 7)
			k.push(Vector3(x, h - 0.01, 0.03)).lathe([Vector2(0.072, 0), Vector2(0, 0.13)], 7).pop()
	for y: float in [0.24, 0.50]:
		k.paint(WOOD2.lightened(0.08), 0.12).rod(Vector3(-1.0, y, 0.10), Vector3(1.0, y + 0.02, 0.10), 0.044, 6)
	for x: float in [-0.40, 0.40]:
		k.paint(ROPE, 0.1).push(Vector3(x, 0.50, 0.06)).rbox(Vector3(0.12, 0.12, 0.17), 0.04, 1).pop()
	o["world_fence"] = k


static func _desk(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Kassenhöhle unter einem Saurierschädel
	k.paint(ROCK2, 0.1).push(Vector3(0, 0.06, 0)).rbox(Vector3(2.3, 0.12, 2.0), 0.06, 2).pop()
	k.paint(ROCK2.darkened(0.2), 0.1).push(Vector3(0, 0.52, 0.1)).rbox(Vector3(1.80, 0.86, 1.16), 0.05, 1).pop()
	wall(k, Vector3(0, 0.10, 0.70), 2.0, 0.84, 0.24, ROCK, 0.28)
	k.paint(ROCK3, 0.2).push(Vector3(0, 0.99, 0.42)).rbox(Vector3(2.20, 0.13, 0.94), 0.06, 2).pop()
	wall(k, Vector3(0, 1.0, -0.76), 1.95, 1.45, 0.26, ROCK, 0.36)
	k.paint(RUST, 0.1).push(Vector3(0, 0.62, 0.845)).rbox(Vector3(1.10, 0.46, 0.04), 0.015, 1).pop()
	for i in 2:
		k.push(Vector3(-0.26 + i * 0.52, 0.60, 0.872), Vector3(90, 0, 0))
		K.track(k, Vector3.ZERO, 0.38, 180.0 + (10 if i else -10), CREAM)
		k.pop()
	for x: float in [-0.95, 0.95]:
		K.bone(k, Vector3(x, 1.10, 0.72), Vector3(x, 2.42, 0.72), 0.068)
		lantern(k, Vector3(x * 1.20, 1.98, 0.95), 1.15)
	skin_roof(k, Vector3(0, 2.78, 0.02), 2.7, 2.5, SUNNY, 0.22)
	K.skull(k, Vector3(0, 2.72, 0.15), 1.05, Vector3(-4, 0, 0), true)
	k.paint(M.CORAL, 0.6).push(Vector3(-0.72, 1.14, 0.5), Vector3(0, 0, 90)).cyl(0.13, 0.12, 0.02, 14).pop()
	fern(k, Vector3(1.05, 0.1, 0.92), 0.45, FERN, 6)
	o["desk_booth"] = k
	k = MeshKit.new()
	K.bone(k, Vector3(0, 0.10, 0), Vector3(0, 1.00, 0), 0.085)
	K.egg(k, Vector3(0, 1.08, 0), 0.32, CREAM, RUST, Vector3.ZERO, 11)
	o["desk_post"] = k


# --- Bank, Laterne, Eimer, Beet --------------------------------------------------------------------------------------

static func _street(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Bank: Baumstamm auf zwei Steinen, Lehne aus Rippen
	for s: float in [-1.0, 1.0]:
		rock(k, Vector3(s * 0.58, 0.16, 0), Vector3(0.24, 0.20, 0.30), s * 2.0, ROCK, false)
	k.paint(WOOD2, 0.12).push(Vector3(0, 0.42, 0.02)).rbox(Vector3(1.62, 0.13, 0.48), 0.06, 2).pop()
	k.paint(HIDE, 0.1).push(Vector3(0.05, 0.495, 0.03)).rbox(Vector3(0.96, 0.035, 0.52), 0.015, 1).pop()
	for i in 6:
		k.paint(HIDE2, 0.1).push(Vector3(-0.30 + i * 0.15, 0.516, 0.03 + 0.13 * sin(i * 2.4))).sph(Vector3(0.05, 0.008, 0.04), 7, 3).pop()
	for i in 5:
		var x := -0.62 + i * 0.31
		k.paint(K.BONE, 0.25).tube([Vector3(x, 0.44, -0.24), Vector3(x, 0.78, -0.36), Vector3(x, 1.04 - 0.05 * absf(i - 2.0), -0.26)], [0.045, 0.042, 0.020], 7)
	beam(k, Vector3(-0.80, 0.76, -0.37), Vector3(0.80, 0.76, -0.37), 0.045, WOOD, 0.06)
	o["deco_bench"] = k
	k = MeshKit.new()                      # Laterne: Riesenrippe mit Bernsteinlicht
	rock(k, Vector3(0, 0.06, 0), Vector3(0.32, 0.18, 0.30), 1.0, ROCK)
	k.paint(K.BONE, 0.25).tube([Vector3(0, 0.05, -0.04), Vector3(0, 0.9, -0.12), Vector3(0, 1.8, -0.02), Vector3(0, 2.32, 0.26), Vector3(0, 2.36, 0.52)], [0.095, 0.080, 0.070, 0.055, 0.022], 9)
	lantern(k, Vector3(0, 1.98, 0.48), 1.70)
	k.paint(ROPE, 0.1).push(Vector3(0, 0.55, -0.085)).cyl(0.105, 0.16, 0.02, 9).pop()
	for i in 4:
		k.paint([RUST, TEAL, SUNNY, PLUM][i], 0.2).push(Vector3(-0.09 + i * 0.06, 0.44 - 0.03 * (i % 2), 0.02), Vector3(0, 0, (i - 1.5) * 10)).sph(Vector3(0.028, 0.10, 0.012), 7, 5).pop()
	fern(k, Vector3(0.12, 0.10, 0.14), 0.36, FERN, 6)
	o["deco_lamp"] = k
	k = MeshKit.new()                      # Müll-Rex: Babysaurier mit weit offenem Maul, auf derselben Höhe wie das Müllmonster
	K.nest(k, Vector3(0, 0.02, 0), 0.50, 22)
	K.ell(k, Vector3(0, 0.34, -0.06), Vector3(0.42, 0.34, 0.40), K.LEAF, Vector3.ZERO, 16)
	k.paint(K.LEAF, 0.3).tube([Vector3(0, 0.26, -0.34), Vector3(0.12, 0.18, -0.56), Vector3(0.26, 0.26, -0.68)], [0.14, 0.09, 0.02], 8)
	K.ell(k, Vector3(0, 0.76, -0.04), Vector3(0.47, 0.34, 0.44), K.LEAF, Vector3.ZERO, 20)
	k.paint(K.MOUTH, 0.2).push(Vector3(0, 0.62, 0.28)).sph(Vector3(0.36, 0.21, 0.21), 18, 10).pop()
	k.paint(K.TONGUE, 0.4).push(Vector3(0, 0.51, 0.40)).sph(Vector3(0.19, 0.06, 0.11), 12, 7).pop()
	k.paint(K.LEAF.lerp(K.BELLY, 0.45), 0.35).push(Vector3(0, 0.62, 0.36), Vector3(90, 0, 0), Vector3(1.0, 1, 0.60)).torus(0.365, 0.060, 26, 7).pop()
	for i in 10:
		var a := TAU * i / 10.0 + 0.3
		k.paint(Color.WHITE, 0.5).push(Vector3(cos(a) * 0.325, 0.62 + sin(a) * 0.195, 0.425), Vector3(0, 0, rad_to_deg(a) + 90)).lathe([Vector2(0.036, 0), Vector2(0.024, 0.05), Vector2(0, 0.080)], 6).pop()
	for g: float in [-1.0, 1.0]:
		K.ell(k, Vector3(g * 0.13, 0.90, 0.38), Vector3(0.030, 0.022, 0.022), K.MOUTH, Vector3.ZERO, 6)
	K.eyes(k, Vector3(0.22, 1.05, 0.12), 0.125, Vector3(0.2, 0.0, 1.0), K.LEAF)
	for i in 4:
		k.paint(SUNNY, 0.3).push(Vector3(0, 1.06 - i * i * 0.045, -0.06 - i * 0.13), Vector3(-14 - i * 24, 0, 0)).lathe([Vector2(0.075, -0.04), Vector2(0, 0.15)], 6).pop()
	for g: float in [-1.0, 1.0]:
		K.ell(k, Vector3(g * 0.36, 0.40, 0.24), Vector3(0.085, 0.065, 0.11), K.LEAF, Vector3(0, g * -25, 0), 8)
	o["deco_bin"] = k
	k = MeshKit.new()                      # Nestbeet: Urblüten und zwei Eier
	K.nest(k, Vector3.ZERO, 0.92, 34)
	k.paint(Color("8a5a3a"), 0.05).push(Vector3(0, 0.10, 0)).lathe([Vector2(0.78, 0.0), Vector2(0.5, 0.08), Vector2(0, 0.10)], 18).pop()
	fern(k, Vector3(0, 0.16, 0), 0.72, FERN, 9)
	for i in 7:
		var a := TAU * i / 7.0
		var p := Vector3(cos(a) * 0.46, 0.34 + 0.10 * (i % 2), sin(a) * 0.46)
		k.paint(FERN, 0.2).rod(Vector3(p.x, 0.12, p.z), p, 0.022, 5)
		J.flower(k, p, 0.19, [RUST, SUNNY, Color("ff9ab0"), PLUM][i % 4], Vector3(sin(a) * 24, 0, -cos(a) * 24))
	K.egg(k, Vector3(0.10, 0.16, 0.16), 0.40, CREAM, TEAL, Vector3(10, 0, -8), 11)
	K.egg(k, Vector3(-0.16, 0.16, -0.04), 0.34, Color("ffe2c8"), RUST, Vector3(-6, 0, 12), 11)
	o["deco_flowers"] = k


# --- Hotels ----------------------------------------------------------------------------------------------------------

static func _hotels(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Nestlager: vier Riesennester mit Eierbetten
	k.paint(Color("d9a878"), 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.8, 0.1, 5.8), 0.05, 1).pop()
	for e: Array in [[-1.55, -1.5, TEAL, 1.22], [1.55, -1.5, RUST, 1.22], [-1.75, 1.15, PLUM, 1.0], [1.75, 1.15, SUNNY, 1.0]]:
		k.push(Vector3(e[0], 0.08, e[1]), Vector3.ZERO, Vector3.ONE * float(e[3]))
		K.nest(k, Vector3.ZERO, 0.98, 30)
		k.push(Vector3(0, 0.12, 0), Vector3(0, float(e[0]) * -14.0, 0))
		K.half_egg(k, Vector3.ZERO, 0.80, 0.62, CREAM, e[2], false, 10)
		k.push(Vector3(0, 0.46, -0.52), Vector3(-34, 0, 0))
		K.half_egg(k, Vector3(0, 0.98, 0), 0.76, 0.80, CREAM, e[2], true, 10)
		k.pop()
		k.paint(e[2], 0.15).push(Vector3(0, 0.48, 0.10)).sph(Vector3(0.66, 0.20, 0.60), 18, 8).pop()
		k.paint(Color("fff8ea"), 0.2).push(Vector3(0, 0.64, -0.24)).sph(Vector3(0.36, 0.13, 0.20), 13, 7).pop()
		k.pop()
		k.pop()
	for i in 7:
		var a := TAU * i / 7.0
		rock(k, Vector3(cos(a) * 0.42, 0.14, 0.2 + sin(a) * 0.42), Vector3(0.17, 0.13, 0.15), i, ROCK2, false)
	bowl(k, Vector3(0, 0.06, 0.2), 1.35)
	k.push(Vector3(0, 0.08, -2.35), Vector3.ZERO, Vector3.ONE * 0.92)
	K.longneck(k, K.LEAF)
	k.pop()
	for g: float in [-1.0, 1.0]:
		fern(k, Vector3(g * 0.95, 0.08, 2.35), 0.62, FERN)
	o["hotel_tent"] = k
	k = MeshKit.new()                      # Schildkrötensaurier-Pension: Zimmer im Panzer eines freundlichen Riesen
	k.paint(Color("d9a878"), 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.8, 0.1, 7.8), 0.05, 1).pop()
	k.push(Vector3(0, 0.1, -0.7))
	k.paint(ROCK, 0.1).lathe([Vector2(2.55, 0.55), Vector2(2.62, 1.0), Vector2(2.45, 2.1), Vector2(1.95, 3.4), Vector2(1.15, 4.3), Vector2(0, 4.65)], 30)
	k.paint(ROCK2, 0.1).push(Vector3(0, 0.82, 0)).torus(2.58, 0.22, 34, 8).pop()
	for ring in 3:                            # Panzerplatten
		for i in [11, 8, 5][ring] as int:
			var n: int = [11, 8, 5][ring]
			var a := TAU * (i + 0.5 * (ring % 2)) / n
			if ring == 0 and cos(a - PI * 0.5) > 0.80:
				continue
			var y: float = [1.62, 2.88, 3.92][ring]
			var r: float = [2.56, 2.18, 1.42][ring]
			k.paint([FERN, FERN2, TEAL][(i + ring) % 3], 0.2).push(Vector3(cos(a) * r, y, sin(a) * r), Vector3(0, 90 - rad_to_deg(a), 0)).push(Vector3.ZERO, Vector3([-14, -38, -62][ring], 0, 0)).sph(Vector3([0.62, 0.66, 0.60][ring], [0.52, 0.50, 0.46][ring], 0.13), 6, 6).pop().pop()
	for i in 5:
		k.paint(SUNNY, 0.3).push(Vector3(0, 4.55 - 0.16 * absf(i - 2.0) * absf(i - 2.0), (i - 2) * -0.52), Vector3((i - 2) * -20, 0, 0)).lathe([Vector2(0.24, -0.1), Vector2(0, 0.55)], 7).pop()
	for g: float in [-1.0, 1.0]:
		K.leg(k, Vector3(g * 1.70, 0.92, 1.55), 0.92, 0.42, K.LEAF)
		K.leg(k, Vector3(g * 1.75, 0.92, -1.45), 0.92, 0.42, K.LEAF)
		window(k, Vector3(g * 1.42, 1.30, 2.10), g * 34.0, 1.05)
		window(k, Vector3(g * 0.72, 2.60, 1.98), g * 18.0, 0.85)
	doorway(k, Vector3(0, 0.0, 2.42), RUST, 1.15)
	k.pop()
	k.push(Vector3(2.05, 1.35, 1.75), Vector3(0, 24, 0), Vector3.ONE * 1.35)          # Kopf schaut um die Ecke
	k.paint(K.LEAF, 0.3).tube([Vector3(-0.35, -0.35, -0.9), Vector3(-0.1, -0.12, -0.35), Vector3(0, 0, 0.0)], [0.38, 0.33, 0.28], 13)
	K.longneck_head(k, Vector3(0, 0.05, 0.12), K.LEAF, 1.45)
	k.pop()
	for g: float in [-1.0, 1.0]:
		bowl(k, Vector3(g * 1.05, 0.08, 2.95), 1.35)
		fern(k, Vector3(g * 2.45, 0.08, -3.1), 1.0, FERN)
	o["hotel_shroom"] = k
	k = MeshKit.new()                      # Vulkanhotel: der Krater ist die Dachterrasse, Fenster in der Bergwand
	k.paint(Color("d9a878"), 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(9.8, 0.1, 7.8), 0.05, 1).pop()
	k.push(Vector3(0, 0.05, -0.9))
	var W := preload("res://scripts/gfx/models_wild.gd")
	W.sheet(k, 40, 14, func(u: float, w: float) -> Vector3:
		var a := u * TAU
		var q := lerpf(1.35, 1.0, 0.0) + pow(w, 1.35) * 3.15
		var rib := 1.0 + 0.05 * sin(a * 8.0) + 0.06 * W.ns(cos(a) * 3.0, sin(a) * 3.0 + w * 4.0)
		return Vector3(cos(a) * q * rib * 1.0, 7.0 * pow(1.0 - w, 1.05), sin(a) * q * rib * 0.68), func(u: float, w: float, _p: Vector3, n: Vector3) -> Color:
			var c := ROCK2.lerp(ROCK, smoothstep(0.2, 0.9, n.y + 0.35 * sin(w * 24.0 + 2.0 * sin(u * 19.0)))).lerp(ROCK2.darkened(0.25), smoothstep(0.35, 0.0, w) * 0.7)
			for f in 4:
				var d := absf(fposmod(u - (0.06 + f * 0.127 + 0.012 * sin(w * 13.0 + f)) + 0.5, 1.0) - 0.5)
				if w < 0.44 + 0.16 * sin(f * 2.1):
					c = c.lerp(LAVA.lerp(GLOW, 0.4), smoothstep(0.022, 0.010, d))
			return MeshKit.tune(c) if MeshKit.recolor else c, true, false, 0.1)
	k.paint(ROCK2.darkened(0.1), 0.1).push(Vector3(0, 6.95, 0), Vector3.ZERO, Vector3(1, 1, 0.70)).torus(1.42, 0.26, 26, 8).pop()
	k.paint(LAVA, 0.4, 1.1).push(Vector3(0, 6.75, 0), Vector3.ZERO, Vector3(1, 1, 0.70)).lathe([Vector2(1.36, 0), Vector2(0.9, 0.16), Vector2(0, 0.24)], 20).pop()
	for i in 7:                               # Rauch aus dicken Bauschen
		var t := i / 6.0
		k.paint(Color("f4d8c8").lerp(CREAM, t), 0.1).push(Vector3(sin(i * 1.9) * 0.35 + t * 0.9, 7.5 + t * 2.2, cos(i * 1.7) * 0.25)).ball(0.52 + 0.26 * t - 0.42 * t * t, 11).pop()
	for i in 5:                               # Lavaspritzer
		var a := i * 1.3
		k.paint(GLOW, 0.4, 1.2).push(Vector3(cos(a) * 0.8, 7.35 + 0.3 * (i % 3), sin(a) * 0.5)).ball(0.12, 7).pop()
	for row in 3:
		for i in [5, 4, 3][row] as int:
			var n: int = [5, 4, 3][row]
			var u := (i - (n - 1) * 0.5) / (n * 0.5)
			var a := u * 1.02
			if row == 0 and i == 2:
				continue
			var w: float = [0.80, 0.56, 0.34][row]
			var q := 1.35 + pow(w, 1.35) * 3.15
			window(k, Vector3(sin(a) * q * 1.0, 7.0 * pow(1.0 - w, 1.05) - 0.30, cos(a) * q * 0.71 + 0.06), rad_to_deg(a) * 0.9, [1.05, 0.98, 0.88][row])
	k.pop()
	doorway(k, Vector3(0, 0.08, 2.28), PLUM, 1.55)
	k.push(Vector3(-3.75, 0.08, 2.15), Vector3(0, 30, 0), Vector3.ONE * 0.98)
	K.rex(k, K.PLUM, 12.0)
	k.pop()
	k.push(Vector3(3.75, 0.08, 2.25), Vector3(0, -36, 0), Vector3.ONE * 1.05)
	K.stego(k, K.LEAF)
	k.pop()
	for g: float in [-1.0, 1.0]:
		bowl(k, Vector3(g * 1.55, 0.08, 3.05), 1.7)
		fern(k, Vector3(g * 4.2, 0.08, -2.9), 1.5, FERN, 9)
	o["hotel_castle"] = k


# --- Bahnen von daheim -------------------------------------------------------------------------------------------------

static func _rides(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Riesenrad: Eierschalen unter Farnschirmen
	k.push(Vector3(0, -1.75, 0))
	k.push(Vector3(0, -0.10, 0), Vector3.ZERO, Vector3(1, 1, 0.88))
	K.half_egg(k, Vector3.ZERO, 0.98, 0.72, CREAM, TEAL, false, 10)
	k.pop()
	k.paint(HIDE, 0.15).push(Vector3(0, 0.36, 0)).rbox(Vector3(1.02, 0.16, 0.44), 0.07, 2).pop()
	k.push(Vector3(0, 0.66, -0.28)).rbox(Vector3(1.02, 0.42, 0.13), 0.06, 2).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(K.BONE, 0.25).tube([Vector3(g * 0.84, 0.50, 0), Vector3(g * 0.82, 1.05, 0), Vector3(g * 0.42, 1.52, 0), Vector3(0, 1.66, 0)], [0.055, 0.048, 0.044, 0.05], 7)
	fern(k, Vector3(0, 1.58, 0), 1.05, FERN, 11)
	J.flower(k, Vector3(0, 1.74, 0), 0.24, RUST)
	k.pop()
	o["ferris_gondola"] = k
	for i in 3:                            # Drehtassen: aufgeschlagene Eier im Nest
		k = MeshKit.new()
		var c: Color = [TEAL, RUST, PLUM][i]
		K.nest(k, Vector3(0, 0.02, 0), 1.08, 30)
		k.push(Vector3(0, 0.10, 0))
		K.half_egg(k, Vector3.ZERO, 1.02, 0.72, CREAM, c, false, 12)
		k.pop()
		k.push(Vector3(1.02, 0.62, 0.30), Vector3(0, 74, 0), Vector3.ONE * 0.55)      # ein Schlüpfling guckt über den Rand
		K.ell(k, Vector3(0, 0.36, 0), Vector3(0.30, 0.28, 0.28), [K.LEAF, K.SUN, K.SKY][i], Vector3.ZERO, 13)
		K.eyes(k, Vector3(0.14, 0.44, 0.20), 0.09, Vector3(0.25, 0.05, 0.95), [K.LEAF, K.SUN, K.SKY][i])
		M.smile(k, Vector3(0, 0.28, 0.265), 0.09, 0.015, 0.04)
		k.pop()
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.3, 0)).cyl(0.05, 0.42, 0.01, 8).pop().push(Vector3(0, 0.74, 0)).torus(0.2, 0.035, 16, 6).pop()
		o["cups_cup%d" % i] = k
	for ci in 4:                           # Scooter: kleine Dreihörner
		k = MeshKit.new()
		var c: Color = [K.SUN, K.TEAL, K.ROSE, K.PLUM][ci]
		var c3: Color = [K.RUST, K.SUN, K.TEAL, K.SUN][ci]
		k.paint(DARK, 0.4).push(Vector3(0, 0.12, 0)).rbox(Vector3(1.25, 0.17, 1.45), 0.08).pop()
		K.ell(k, Vector3(0, 0.36, -0.06), Vector3(0.68, 0.34, 0.80), c, Vector3.ZERO, 22)
		K.ell(k, Vector3(0, 0.27, -0.02), Vector3(0.66, 0.22, 0.78), K.BELLY, Vector3.ZERO, 20)
		k.paint(c.darkened(0.3), 0.3).push(Vector3(0, 0.56, -0.12)).sph(Vector3(0.42, 0.14, 0.44), 14, 8).pop()
		k.paint(c, 0.4).push(Vector3(0, 0.72, -0.52)).rbox(Vector3(0.8, 0.50, 0.18), 0.09).pop()
		for i in 4:
			k.paint(c3, 0.3).push(Vector3(-0.30 + i * 0.20, 0.98, -0.52)).lathe([Vector2(0.075, -0.05), Vector2(0, 0.14)], 6).pop()
		k.push(Vector3(0, 0.36, 0.52), Vector3(-4, 0, 0))
		K.trice_head(k, Vector3.ZERO, 0.72, c, K.BELLY, c3)
		k.pop()
		for g: float in [-1.0, 1.0]:
			for z: float in [0.40, -0.52]:
				K.ell(k, Vector3(g * 0.58, 0.17, z), Vector3(0.19, 0.15, 0.22), c.darkened(0.06), Vector3.ZERO, 10)
		k.paint(c, 0.4).tube([Vector3(0, 0.36, -0.80), Vector3(0, 0.42, -1.02), Vector3(0, 0.52, -1.16)], [0.16, 0.09, 0.02], 8)
		o["bumper_car%d" % ci] = k
	_slide(o)


## Riesenrutsche: Um den Steinturm legt sich ein Langhals, sein Hals ragt oben hinaus, Rücken und Schwanz sind die Rutsche.
static func _slide(o: Dictionary) -> void:
	var MM := ModelsMore
	var H := ModelsMore.SLIDE_H
	var c := K.TEAL
	var k := MeshKit.new()
	queue(k, 3, 4, SUNNY, RUST)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("d9a878"), 0.06).push(Vector3(0, 0.06, 0)).rbox(Vector3(5.8, 0.12, 5.8), 0.06).pop()
	k.paint(ROCK2, 0.1).lathe([Vector2(1.45, 0.1), Vector2(1.16, 0.6), Vector2(1.0, H * 0.5), Vector2(0.98, H), Vector2(0, H)], 22)
	for i in 13:                             # runde Steine in Reihen
		for j in 8:
			var a := TAU * (j + 0.5 * (i % 2)) / 8.0
			var r := lerpf(1.22, 1.0, minf(1.0, i / 4.0))
			rock(k, Vector3(cos(a) * r, 0.42 + i * (H - 0.5) / 12.6, sin(a) * r), Vector3(0.40, 0.30, 0.17), i * 5 + j, [ROCK, ROCK3, ROCK2][(i + j) % 3], false)
	k.paint(ROCK3, 0.2).push(Vector3(0, H, 0)).lathe([Vector2(0.9, -0.1), Vector2(1.34, 0.10), Vector2(1.34, 0.30), Vector2(0, 0.30)], 22).pop()
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		K.bone(k, Vector3(cos(a) * 1.10, H + 0.34, sin(a) * 1.10), Vector3(cos(a) * 1.10, H + 1.55, sin(a) * 1.10), 0.07)
	k.paint(HIDE2, 0.1).push(Vector3(0, H + 1.55, 0)).lathe([Vector2(1.62, -0.10), Vector2(1.55, 0.02), Vector2(0.75, 0.62), Vector2(0.38, 0.72), Vector2(0, 0.72)], 18, [HIDE, HIDE2, HIDE2, HIDE2, HIDE2]).pop()
	K.longneck_neck(k, Vector3(0, H + 2.05, -0.15), c, 1.55)
	var n := 84
	var first := k.v.size()
	for i in n + 1:
		var p := MM.slide_point(float(i) / n)
		var out := Vector3(p.x, 0, p.z).normalized()
		for q in 5:
			var u := q / 4.0 * 2.0 - 1.0
			k.paint(K.BELLY.lerp(c, 0.30 * absf(u)), 0.6)
			k._vert(p + out * u * 0.42 + Vector3.UP * 0.05 * u * u, Vector3.UP - out * u * 0.3)
	k._grid(first, 5, n + 1)
	for side in 2:
		first = k.v.size()
		k.paint(c, 0.35)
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
	var rim := []
	var under := []
	for i in n + 1:
		var p := MM.slide_point(float(i) / n)
		var out := Vector3(p.x, 0, p.z).normalized()
		rim.push_back(p + out * 0.50 + Vector3.UP * 0.30)
		under.push_back(p + out * 0.02 + Vector3.DOWN * 0.24)
		if i % 4 == 2 and i < n - 4:
			k.paint([SUNNY, RUST][(i / 4) % 2], 0.35).push(p + out * 0.52 + Vector3(0, 0.40, 0), Vector3(0, rad_to_deg(atan2(out.x, out.z)), 0)).lathe([Vector2(0.14, -0.06), Vector2(0, 0.30)], 6).pop()
		if i % 5 == 3:
			k.paint(c.darkened(0.15), 0.3).push(p + out * 0.505 + Vector3(0, -0.02, 0), Vector3(0, rad_to_deg(atan2(out.x, out.z)), 0)).sph(Vector3(0.18, 0.13, 0.03), 9, 5).pop()
	k.paint(c, 0.3).tube(under, 0.42, 9)
	k.paint(c.lightened(0.08), 0.35).tube(rim, 0.10, 7)
	doorway(k, Vector3(0.62, 0.12, 1.26), RUST, 0.78)
	for q: Array in [[-2.35, 2.1, 0.9], [2.35, -2.3, 1.1], [-2.35, -2.2, 0.9]]:
		fern(k, Vector3(q[0], 0.1, q[1]), q[2], FERN)
	k.pop()
	o["slide_base"] = k


## Die übrigen Bahnen: Zirkusfarben werden Erde, Leder, Farn und Bernstein.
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
			var to := warm(c)
			if c.g > c.r and c.g > c.b and k.v[i].y < 0.2:
				to = Color("c98f62")
			var l := clampf(0.62 + c.v * 0.42, 0.72, 1.04)
			k.c[i] = Color(to.r * l, to.g * l, to.b * l, c.a).lerp(c, 0.06)
