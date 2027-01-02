class_name DressJungle
extends RefCounted
## Das Dschungelkleid: Bambus, Blätterdächer, Lianen, Tempelsteine und Fackeln. Aufbau wie DressDesert und DressSnow.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const BAMB := Color("cdb65a")
const BAMB2 := Color("a8a24e")
const THATCH := Color("d3a862")
const ROCK := Color("b0ad95")
const ROCK2 := Color("938f78")
const MOSS := Color("7ea552")
const LEAFY := Color("4a9a55")
const LEAF2 := Color("6fb552")
const TRUNK := Color("8a6243")
const BLOOM := Color("e35d84")
const ORA := Color("f0903c")
const SUNNY := Color("f6c545")
const RIVER := Color("3fb3a6")
const DARK := Color("34402f")
const APE_SCARF := [Color("e35d84"), Color("3fb3a6"), Color("f6c545")]
const NAMES := ["hotel_", "staff_cleaner", "staff_mechanic", "staff_guard", "staff_watch", "shop_", "seller_shop_", "toilet_door", "world_gate", "world_fence", "desk_booth", "desk_post", "deco_bench", "deco_lamp", "deco_bin", "deco_flowers", "deco_planter",
	"ferris_base", "ferris_wheel", "ferris_gondola", "carousel_base", "carousel_spin", "carousel_snail", "carousel_duck", "carousel_bunny", "cups_base", "cups_cup", "bumper_base", "bumper_car", "slide_base", "train_base", "train_tail", "train_piece", "train_piecehi", "stage_base", "puppet_base", "fun_base",
	"zip_base", "lily_base", "game_ducks", "game_cans", "game_wheel", "game_rings", "game_whack", "game_race", "game_claw", "held_fruit", "toss_fruit", "held_cup", "toss_cup"]


static func wants(n: String) -> bool:
	return NAMES.any(func(p: String) -> bool: return n.begins_with(p))


static func add(o: Dictionary) -> void:
	_food(o)
	_crew(o)
	_hotels(o)
	_service(o)
	_toilet(o)
	_gate(o)
	_fence(o)
	_desk(o)
	_street(o)
	_rides(o)
	_wild(o)


# --- Bausteine -----------------------------------------------------------------------------------------------------

## Bambusrohr von a nach b mit Knoten.
static func bamboo(k: MeshKit, a: Vector3, b: Vector3, r: float, c := BAMB, seg := 7) -> void:
	k.paint(c, 0.35).rod(a, b, r, seg)
	var n := maxi(1, int(a.distance_to(b) / 0.55))
	for i in n:
		var t := (i + 0.6) / (n + 0.2)
		var d := (b - a).normalized() * r * 0.35
		k.paint(c.darkened(0.16), 0.3).rod(a.lerp(b, t) - d, a.lerp(b, t) + d, r * 1.16, seg)


## Großes Blatt: Stiel bei p, Länge l nach +z, hängt am Ende.
static func leaf(k: MeshKit, p: Vector3, rot: Vector3, l: float, w: float, c := LEAFY, droop := 0.35, rib := true) -> void:
	k.push(p, rot)
	k.paint(c, 0.25).lit(0.85)
	for side in 2:
		var first := k.v.size()
		for i in 7:
			var t := i / 6.0
			var ww := w * sin(PI * pow(t, 0.75) * 0.96 + 0.06) * (1.0 - 0.15 * (i % 2))
			var y := -droop * l * t * t
			var nn := Vector3(0, 1, droop * 2.0 * t).normalized() * (1.0 if side == 0 else -1.0)
			for e: float in [-1.0, 0.0, 1.0]:
				k._vert(Vector3(e * ww, y + absf(e) * w * 0.22 - side * 0.012, l * t), (nn + Vector3(-e * 0.3, 0, 0)).normalized())
		k._grid(first, 3, 7)
	if rib:
		k.paint(c.lightened(0.18), 0.25).tube([Vector3(0, 0.012, 0), Vector3(0, 0.012 - droop * l * 0.25, l * 0.5), Vector3(0, 0.01 - droop * l * 0.9, l * 0.95)], [w * 0.09, w * 0.06, w * 0.02], 4, false)
	k.pop()


static func bush(k: MeshKit, p: Vector3, s: float, c := LEAFY, bloom := Color(0, 0, 0, 0)) -> void:
	for i in 9:
		var a := i * 2.4
		leaf(k, p, Vector3(-52 + 26 * (i % 3), rad_to_deg(a), 0), s * (0.62 + 0.12 * (i % 3)), s * 0.17, c.lightened(0.07 * (i % 3)), 0.45, s > 0.9)
	if bloom.a > 0.0:
		for i in 3:
			flower(k, p + Vector3(cos(i * 2.1) * s * 0.22, s * (0.30 + 0.07 * i), sin(i * 2.1) * s * 0.22), s * 0.18, bloom)


static func flower(k: MeshKit, p: Vector3, r: float, c: Color, rot := Vector3.ZERO) -> void:
	k.push(p, rot)
	for i in 5:
		var a := TAU * i / 5.0
		k.paint(c, 0.3).push(Vector3(cos(a) * r * 0.55, r * 0.12, sin(a) * r * 0.55), Vector3(0, -rad_to_deg(a), 26)).sph(Vector3(r * 0.52, r * 0.13, r * 0.36), 7, 4).pop()
	k.paint(SUNNY, 0.4).push(Vector3(0, r * 0.22, 0)).sph(Vector3(r * 0.22, r * 0.30, r * 0.22), 7, 5).pop()
	k.pop()


## Liane mit Blättern und Blüten, durchhängend.
static func vine(k: MeshKit, a: Vector3, b: Vector3, sag: float, n: int, bloom := BLOOM, s := 0.10) -> void:
	var pts := []
	for i in n + 1:
		var t := float(i) / n
		pts.push_back(a.lerp(b, t) - Vector3(0, sin(t * PI) * sag, 0))
	k.paint(LEAFY.darkened(0.2), 0.1).tube(pts, s * 0.20, 5, false)
	for i in n:
		var p: Vector3 = (pts[i] + pts[i + 1]) * 0.5
		if i % 4 == 2 and bloom.a > 0.0:
			flower(k, p, s * 1.1, bloom, Vector3(60, i * 50, 0))
		else:
			k.paint(LEAF2 if i % 2 else LEAFY, 0.2).push(p, Vector3(38 * sin(i * 2.1), i * 77, 50)).sph(Vector3(s * 1.15, s * 0.16, s * 0.55), 7, 4).pop()


## Palmdach: drei Lagen Blätter um eine Mitte. p = Traufhöhe Mitte, r = Radius
static func roof(k: MeshKit, p: Vector3, r: float, h: float, n := 14, c := LEAFY) -> void:
	k.paint(THATCH.darkened(0.1), 0.08).push(p).lathe([Vector2(r * 0.86, 0.02), Vector2(r * 0.80, 0.10), Vector2(0.06, h)], 14).pop()
	for q in 3:
		var y := h * q * 0.28
		var rr := r * (1.0 - q * 0.28)
		for i in n - q * 2:
			var a := TAU * (i + 0.5 * (q % 2)) / (n - q * 2)
			var l := rr * 0.92
			leaf(k, p + Vector3(sin(a) * rr * 0.18, y + h * 0.42, cos(a) * rr * 0.18), Vector3(rad_to_deg(atan2(h * 0.40, l)), rad_to_deg(a), 0), l * 1.12, r * 0.23, c.lightened(0.06 * ((i + q) % 3)), 0.16)
	flower(k, p + Vector3(0, h * 1.10, 0), r * 0.20, BLOOM)


static func torch(k: MeshKit, p: Vector3, h := 1.2) -> void:
	bamboo(k, p, p + Vector3(0, h, 0), 0.05, BAMB2)
	k.paint(TRUNK, 0.2).push(p + Vector3(0, h - 0.04, 0)).lathe([Vector2(0.05, 0), Vector2(0.12, 0.14), Vector2(0.13, 0.22), Vector2(0, 0.2)], 9).pop()
	k.paint(Color("ff9a3c"), 0.4, 1.6).push(p + Vector3(0, h + 0.14, 0)).lathe([Vector2(0.09, 0), Vector2(0.10, 0.10), Vector2(0.05, 0.26), Vector2(0, 0.38)], 8).pop()
	k.paint(Color("ffe08a"), 0.4, 1.8).push(p + Vector3(0.01, h + 0.15, 0.04)).lathe([Vector2(0.05, 0), Vector2(0.05, 0.08), Vector2(0, 0.22)], 7).pop()


## Laterne aus Bambus mit Glühwürmchenlicht, hängt bei p.
static func lantern(k: MeshKit, p: Vector3, s: float) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(TRUNK, 0.3).push(Vector3(0, -0.17, 0)).cyl(0.12, 0.05, 0.015, 9).pop()
	k.paint(Color("e9ff9a"), 0.5, 1.4).push(Vector3(0, -0.12, 0)).lathe([Vector2(0.085, 0), Vector2(0.125, 0.10), Vector2(0.10, 0.24)], 10).pop()
	for i in 6:
		var a := TAU * i / 6
		k.paint(BAMB, 0.35).tube([Vector3(cos(a) * 0.10, -0.13, sin(a) * 0.10), Vector3(cos(a) * 0.145, 0.0, sin(a) * 0.145), Vector3(cos(a) * 0.10, 0.13, sin(a) * 0.10)], 0.014, 4, false)
	for i in 6:
		var a := TAU * i / 6
		leaf(k, Vector3(0, 0.19, 0), Vector3(26, rad_to_deg(a), 0), 0.24, 0.07, LEAFY.lightened(0.08 * (i % 2)), 0.2)
	k.paint(TRUNK, 0.3).push(Vector3(0, 0.26, 0), Vector3(90, 0, 0)).torus(0.045, 0.012, 9, 4).pop()
	k.pop()


## Freundliche Holzmaske, schaut nach +z. s = halbe Höhe
static func mask(k: MeshKit, p: Vector3, s: float, c := ORA, yaw := 0.0) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	for i in 5:
		leaf(k, Vector3((i - 2) * 0.16, 0.75, -0.05), Vector3(-80, 0, (2 - i) * 17), 0.75, 0.16, [LEAFY, BLOOM, SUNNY, BLOOM, LEAFY][i], 0.05)
	k.paint(TRUNK, 0.25).sph(Vector3(0.70, 1.0, 0.24), 16, 11)
	k.paint(c, 0.3).push(Vector3(0, -0.02, 0.06)).sph(Vector3(0.60, 0.88, 0.22), 16, 10).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(F.CREAM, 0.4).push(Vector3(g * 0.25, 0.22, 0.22)).sph(Vector3(0.20, 0.20, 0.09), 12, 8).pop()
		k.paint(DARK, 0.8).push(Vector3(g * 0.23, 0.21, 0.29)).sph(Vector3(0.09, 0.11, 0.05), 10, 7).pop()
		k.paint(TRUNK.darkened(0.2), 0.2).push(Vector3(g * 0.25, 0.49, 0.20), Vector3(0, 0, -g * 14)).rbox(Vector3(0.40, 0.09, 0.12), 0.03, 1).pop()
		k.paint(SUNNY, 0.4).push(Vector3(g * 0.42, -0.12, 0.20), Vector3(0, g * 30, 0)).sph(Vector3(0.11, 0.07, 0.05), 8, 5).pop()
	k.paint(TRUNK, 0.3).push(Vector3(0, 0.02, 0.28)).sph(Vector3(0.11, 0.20, 0.10), 9, 7).pop()
	k.paint(DARK, 0.3).tube([Vector3(-0.30, -0.36, 0.20), Vector3(-0.17, -0.49, 0.235), Vector3(0, -0.535, 0.245), Vector3(0.17, -0.49, 0.235), Vector3(0.30, -0.36, 0.20)], [0.03, 0.075, 0.095, 0.075, 0.03], 8)
	k.paint(F.CREAM, 0.5)
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.056, -0.47, 0.30)).rbox(Vector3(0.095, 0.10, 0.07), 0.025, 1).pop()
	k.pop()


## Tropenhelm, sitzt auf dem Kopf bei (0, 0, 0). r = Kopfbreite.
static func cap(k: MeshKit, c: Color, r: float) -> void:
	k.push(Vector3(0, r * 0.42, 0), Vector3(-5, 0, 0))
	k.paint(Color("efe2b8"), 0.12).lathe([Vector2(r * 1.02, 0), Vector2(r * 1.46, -r * 0.13), Vector2(r * 1.48, -r * 0.05), Vector2(r * 1.04, r * 0.12), Vector2(r * 0.98, r * 0.42), Vector2(r * 0.72, r * 0.78), Vector2(r * 0.30, r * 0.96), Vector2(0, r * 0.98)], 20)
	k.paint(c, 0.15).push(Vector3(0, r * 0.17, 0)).torus(r * 1.03, r * 0.085, 20, 6).pop()
	k.paint(Color("efe2b8").darkened(0.08), 0.12).push(Vector3(0, r * 1.0, 0)).ball(r * 0.12, 7).pop()
	leaf(k, Vector3(r * 0.85, r * 0.22, r * 0.35), Vector3(-62, 40, 0), r * 0.85, r * 0.17, LEAFY, 0.1)
	k.pop()


static func stones(k: MeshKit, p: Vector3, size: Vector3, rows: int, cols: int, c := ROCK) -> void:
	var h := size.y / rows
	for i in rows:
		k.paint(c.darkened(0.05 * (i % 3)).lerp(MOSS, 0.12 * (i % 2)), 0.1).push(p + Vector3(0, h * (i + 0.5), 0)).rbox(Vector3(size.x + 0.05 * (i % 2), h * 0.96, size.z + 0.05 * (i % 2)), minf(0.09, h * 0.2), 1).pop()
	for i in rows:
		for j in cols:
			var x := (j + 0.5 * (i % 2)) / cols - 0.5
			k.paint(ROCK2.darkened(0.12), 0.1).push(p + Vector3(x * size.x, h * (i + 0.5), size.z * 0.5 + 0.018)).rbox(Vector3(0.035, h * 0.8, 0.03), 0.008, 1).pop()


static func _arch(w: float, h: float) -> PackedVector2Array:
	return DressSnow._arch(w, h)


static func window(k: MeshKit, p: Vector3, yaw := 0.0, s := 1.0, c := SUNNY) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	k.paint(Color("ffe39a"), 0.4, 1.1).push(Vector3(0, 0, 0.0)).prism(_arch(0.30, 0.80), 0.10).pop()
	for g: float in [-1.0, 1.0]:
		bamboo(k, Vector3(g * 0.33, -0.05, 0.05), Vector3(g * 0.33, 0.66, 0.05), 0.045)
		leaf(k, Vector3(g * 0.10, 0.80, 0.02), Vector3(32, g * 62, 0), 0.50, 0.13, LEAFY.lightened(0.05), 0.3)
	bamboo(k, Vector3(-0.42, -0.05, 0.07), Vector3(0.42, -0.05, 0.07), 0.05)
	leaf(k, Vector3(0, 0.78, 0.02), Vector3(30, 0, 0), 0.42, 0.13, LEAF2, 0.4)
	k.paint(c, 0.1).push(Vector3(0, 0.33, 0.055)).rbox(Vector3(0.58, 0.035, 0.03), 0.01, 1).pop()
	k.pop()


static func doorway(k: MeshKit, p: Vector3, c: Color, s := 1.0) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(TRUNK.darkened(0.1), 0.15).prism(_arch(0.62, 1.86), 0.16)
	k.paint(c, 0.25).push(Vector3(0, 0, 0.05)).prism(_arch(0.50, 1.70), 0.16).pop()
	for i in 5:
		bamboo(k, Vector3(-0.36 + i * 0.18, 0.05, 0.14), Vector3(-0.36 + i * 0.18, 1.18 + 0.20 * sin(i * PI / 4.0), 0.14), 0.05, BAMB if i % 2 else BAMB2, 6)
	k.paint(ORA, 0.6).push(Vector3(0.30, 0.78, 0.22)).ball(0.06, 8).pop()
	vine(k, Vector3(-0.66, 1.25, 0.14), Vector3(0.66, 1.25, 0.14), -0.62, 9, BLOOM, 0.12)
	k.pop()


# --- Buden: wird von ModelsFilm gerufen ----------------------------------------------------------------------------

static func counter(k: MeshKit, c1: Color, c2: Color) -> void:
	var a := c1.lerp(F.CREAM, 0.10)
	k.paint(ROCK.lightened(0.05), 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.94, 0.1, 1.94), 0.04).pop()
	k.paint(TRUNK.darkened(0.1), 0.1).push(Vector3(0, 0.46, -0.08)).rbox(Vector3(1.50, 0.74, 1.28), 0.04, 1).pop()
	for i in 10:                          # Bambusfront
		bamboo(k, Vector3(-0.77 + i * 0.171, 0.10, 0.585), Vector3(-0.77 + i * 0.171, 0.83 + 0.02 * (i % 2), 0.585), 0.083, BAMB if i % 3 else BAMB2, 6)
	for s: float in [-1.0, 1.0]:
		for i in 7:
			bamboo(k, Vector3(s * 0.78, 0.10, -0.68 + i * 0.185), Vector3(s * 0.78, 0.83, -0.68 + i * 0.185), 0.088, BAMB if i % 3 else BAMB2, 5)
	k.paint(TRUNK, 0.25).push(Vector3(0, 0.875, 0.30)).rbox(Vector3(1.86, 0.10, 0.90), 0.045, 2).pop()
	# Flechtmatte mit Zackenmuster
	k.paint(a, 0.12).push(Vector3(0, 0.90, 0.32)).rbox(Vector3(0.96, 0.07, 0.92), 0.02, 1).pop().push(Vector3(0, 0.64, 0.79)).rbox(Vector3(0.96, 0.50, 0.035), 0.014, 1).pop()
	for q in 2:
		for i in 8:
			k.paint([F.CREAM, c2.lerp(F.CREAM, 0.15)][q], 0.15).push(Vector3(-0.42 + i * 0.12, 0.74 - q * 0.20, 0.812), Vector3(0, 0, 45)).rbox(Vector3(0.075, 0.075, 0.02), 0.006, 1).pop()
	for i in 10:
		k.paint([SUNNY, LEAFY][i % 2], 0.15).push(Vector3(-0.43 + i * 0.096, 0.36, 0.79)).sph(Vector3(0.022, 0.055, 0.018), 6, 5).pop()
	for s: float in [-1.0, 1.0]:
		bush(k, Vector3(s * 0.80, 0.10, 0.76), 0.36, LEAFY)
		flower(k, Vector3(s * 0.70, 0.90, 0.66), 0.10, [BLOOM, ORA][int(s > 0)], Vector3(20, 0, 0))


## Dach aus Palmblättern auf Bambusstangen.
static func awning(k: MeshKit, y: float, c1: Color, _c2: Color) -> void:
	for x: float in [-0.84, 0.84]:
		for z: float in [-0.76, 0.76]:
			bamboo(k, Vector3(x, 0.08, z), Vector3(x, y + (0.18 if z < 0 else 0.0), z), 0.058)
	k.paint(THATCH.darkened(0.05), 0.08).push(Vector3(0, y + 0.12, 0.0), Vector3(6.5, 0, 0)).rbox(Vector3(2.02, 0.12, 2.02), 0.05, 1).pop()
	for row in 3:                          # Blätter überlappen von hinten nach vorn
		for i in 8:
			var x := -0.96 + i * 0.274 + 0.10 * (row % 2)
			leaf(k, Vector3(x, y + 0.31 - row * 0.06, -0.95 + row * 0.60), Vector3(1, 6 * sin(i * 2.0), 0), 0.86 if row == 2 else 0.98, 0.20, LEAFY.lightened(0.07 * ((i + row) % 3)), 0.10)
	for s: float in [-1.0, 1.0]:
		for i in 5:
			leaf(k, Vector3(s * 0.86, y + 0.27 - i * 0.02, -0.72 + i * 0.36), Vector3(14, s * 90, 0), 0.52, 0.18, LEAFY.lightened(0.07 * (i % 3)), 0.5)
	for i in 9:                            # Wimpel in der Farbe der Bude
		k.paint(c1.lerp(F.CREAM, 0.05) if i % 2 == 0 else F.CREAM, 0.12).push(Vector3(-0.80 + i * 0.20, y + 0.07, 1.00)).prism(PackedVector2Array([Vector2(-0.09, 0), Vector2(0, -0.20), Vector2(0.09, 0)]), 0.025).pop()
	for x: float in [-0.95, 0.95]:
		lantern(k, Vector3(x, y - 0.46, 0.92), 0.85)


static func booth(k: MeshKit, c1: Color, c2: Color) -> void:
	c1 = {0: RIVER, 1: BLOOM, 2: ORA}[int(c1.h * 5.0) % 3]
	c2 = c2.lerp(F.CREAM, 0.2)
	k.paint(ROCK, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.9, 0.1, 3.9), 0.05).pop()
	k.paint(TRUNK, 0.1).push(Vector3(0, 1.4, -1.78)).rbox(Vector3(5.4, 2.6, 0.12), 0.05, 1).pop()
	for i in 22:
		bamboo(k, Vector3(-2.62 + i * 0.25, 0.1, -1.66), Vector3(-2.62 + i * 0.25, 2.7, -1.66), 0.115, BAMB if i % 3 else BAMB2, 5)
	for s: float in [-1.0, 1.0]:
		k.paint(TRUNK, 0.1).push(Vector3(s * 2.72, 1.4, -0.4)).rbox(Vector3(0.10, 2.6, 2.8), 0.04, 1).pop()
		for i in 11:
			bamboo(k, Vector3(s * 2.64, 0.1, -1.6 + i * 0.25), Vector3(s * 2.64, 2.7, -1.6 + i * 0.25), 0.115, BAMB if i % 3 else BAMB2, 5)
		k.paint(TRUNK, 0.15).push(Vector3(s * 2.67, 0.1, 1.05)).cyl(0.17, 2.7, 0.03, 10).pop()
		mask(k, Vector3(s * 2.67, 1.75, 1.25), 0.42, [ORA, RIVER][int(s > 0)])
	for i in 21:
		bamboo(k, Vector3(-2.52 + i * 0.252, 0.12, 0.98), Vector3(-2.52 + i * 0.252, 0.92, 0.98), 0.115, BAMB if i % 3 else BAMB2, 5)
	k.paint(TRUNK, 0.3).push(Vector3(0, 0.95, 0.95)).rbox(Vector3(5.5, 0.12, 0.5), 0.05).pop()
	k.paint(c1, 0.12).push(Vector3(0, 0.60, 1.12)).rbox(Vector3(3.4, 0.56, 0.05), 0.02, 1).pop()
	for i in 13:
		k.paint([F.CREAM, c2, SUNNY][i % 3], 0.2).push(Vector3(-1.5 + i * 0.25, 0.62, 1.15), Vector3(0, 0, 45)).rbox(Vector3(0.16, 0.16, 0.03), 0.01, 1).pop()
	k.paint(THATCH.darkened(0.05), 0.08).push(Vector3(0, 2.84, -0.25), Vector3(8, 0, 0)).rbox(Vector3(5.8, 0.12, 3.3), 0.05, 1).pop()
	for row in 3:
		for i in 15:
			leaf(k, Vector3(-2.75 + i * 0.39 + 0.15 * (row % 2), 3.16 - row * 0.12, -1.8 + row * 1.08), Vector3(7, 7 * sin(i * 2.0 + row), 0), 1.55, 0.31, LEAFY.lightened(0.07 * ((i + row) % 3)), 0.14)
	for i in 14:
		k.paint(c1 if i % 2 == 0 else F.CREAM, 0.12).push(Vector3(-2.4 + i * 0.37, 2.55, 1.28)).prism(PackedVector2Array([Vector2(-0.17, 0), Vector2(0, -0.40), Vector2(0.17, 0)]), 0.04).pop()
	ModelsMore.seal(k, ModelsMore.slope(2.84, -0.25, 8.0, 0.06), 2.7, 2.66, -1.7, 0.98, TRUNK, TRUNK)
	for x: float in [-1.6, 0.0, 1.6]:
		lantern(k, Vector3(x, 2.05, 1.1), 1.0)


## Eingang der Bahnen: Trittsteine, Seil an Bambuspfosten.
static func queue(k: MeshKit, w: int, d: int, c1: Color, c2: Color) -> void:
	var hw := w * 1.0
	var zf := d * 1.0
	k.paint(Color("c9bb8e"), 0.1).push(Vector3(0, 0.035, zf - 1.0)).rbox(Vector3(w * 2 - 0.12, 0.07, 1.9), 0.03, 1).pop()
	for i in 12:
		k.paint(ROCK.lightened(0.05 * (i % 3)), 0.15).push(Vector3(-0.78 + (i % 4) * 0.52 + 0.09 * sin(i * 2.0), 0.075, zf - 1.62 + (i / 4) * 0.62), Vector3(0, i * 31, 0)).cyl(0.25, 0.06, 0.02, 7).pop()
	for s: float in [-1.0, 1.0]:
		var last := Vector3.ZERO
		var n := int((hw - 1.3) / 1.5) + 1
		for i in n + 1:
			var p := Vector3(s * lerpf(1.25, hw - 0.35, float(i) / n), 0.06, zf - 0.62)
			bamboo(k, p, p + Vector3(0, 0.70, 0), 0.062)
			k.paint([c1, c2][i % 2], 0.4).push(p + Vector3(0, 0.76, 0)).ball(0.085, 8).pop()
			if i > 0:
				vine(k, last + Vector3.UP * 0.56, p + Vector3.UP * 0.56, 0.16, 7, c1, 0.075)
			last = p


# --- Leute ---------------------------------------------------------------------------------------------------------

## Helfer: Tropenhelm, Halstuch und Safariweste mit Taschen.
static func _crew(o: Dictionary) -> void:
	for e: Array in [["cleaner", LEAFY, SUNNY], ["mechanic", Color("d9862f"), RIVER], ["guard", RIVER, ORA], ["watch", Color("574a94"), SUNNY]]:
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
		if e[0] != "watch":
			k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.88))
			for s: float in [-1.0, 1.0]:
				var first := k.v.size()
				k.paint(Color("cdb98a"), 0.15)
				for i in 9:
					var a := s * lerpf(0.40, PI, i / 8.0)
					for q: Vector2 in [Vector2(0.226, 0.385), Vector2(0.214, 0.46), Vector2(0.198, 0.55), Vector2(0.152, 0.632)]:
						k._vert(Vector3(sin(a) * q.x, q.y, cos(a) * q.x), Vector3(sin(a), 0.3, cos(a)).normalized())
				k._grid(first, 4, 9)
				k.paint(Color("b7a272"), 0.15).push(Vector3(s * 0.125, 0.455, 0.178), Vector3(-10, s * 34, 0)).rbox(Vector3(0.085, 0.075, 0.03), 0.012, 1).pop()
				k.paint(e[1], 0.5).push(Vector3(s * 0.129, 0.466, 0.197)).ball(0.011, 5).pop()
			k.pop()
		k.paint(e[2], 0.15).push(Vector3(0, 0.640, 0.0), Vector3(8, 0, 0)).torus(0.148, 0.036, 18, 6).pop()
		k.push(Vector3(0, 0.585, 0.165), Vector3(-14, 0, 0)).prism(PackedVector2Array([Vector2(-0.085, 0.04), Vector2(0, -0.10), Vector2(0.085, 0.04)]), 0.03).pop()
		ModelsFolk.fit(k, from)


# --- Essen und Trinken ----------------------------------------------------------------------------------------------

## Halbe Kokosnuss mit Strohhalm und Schirmchen, r = Radius, steht bei y = 0
static func coconut(k: MeshKit, r: float, c := BLOOM, drink := Color("fdf6e4")) -> void:
	k.push(Vector3(0, r * 0.92, 0), Vector3(8, 0, 0))
	k.paint(Color("7d5636"), 0.12).lathe([Vector2(0, -r * 0.92), Vector2(r * 0.52, -r * 0.80), Vector2(r * 0.88, -r * 0.42), Vector2(r, 0.0), Vector2(r * 0.94, r * 0.26), Vector2(r * 0.86, r * 0.27)], 18)
	k.paint(Color("fffaf0"), 0.4).lathe([Vector2(r * 0.87, r * 0.27), Vector2(r * 0.74, r * 0.22), Vector2(r * 0.70, r * 0.10)], 18)
	k.paint(drink, 0.8).push(Vector3(0, r * 0.08, 0)).cyl(r * 0.72, r * 0.03, 0.0, 18).pop()
	for i in 9:
		var a := i * 2.4
		k.paint(Color("9c7048"), 0.1).rod(Vector3(cos(a) * r * 0.90, -r * 0.50 + r * 0.06 * i, sin(a) * r * 0.90), Vector3(cos(a + 0.12) * r * 0.98, -r * 0.30 + r * 0.06 * i, sin(a + 0.12) * r * 0.98), r * 0.035, 4)
	k.paint(c, 0.5).rod(Vector3(r * 0.20, r * 0.05, 0), Vector3(r * 0.62, r * 1.45, -r * 0.1), r * 0.07, 7)
	k.push(Vector3(-r * 0.36, r * 0.22, r * 0.1), Vector3(10, 0, 22))
	k.paint(TRUNK, 0.2).rod(Vector3.ZERO, Vector3(0, r * 1.05, 0), r * 0.03, 5)
	k.push(Vector3(0, r * 0.82, 0)).lathe([Vector2(r * 0.62, 0), Vector2(r * 0.30, r * 0.20), Vector2(0, r * 0.32)], 10, [c, SUNNY]).pop()
	k.pop()
	k.pop()


static func banana(k: MeshKit, p: Vector3, rot: Vector3, l: float, c := Color("ffd84a")) -> void:
	k.push(p, rot, Vector3.ONE * l)
	k.paint(c, 0.4).tube([Vector3(-0.46, 0.20, 0), Vector3(-0.30, 0.02, 0), Vector3(0, -0.08, 0), Vector3(0.30, 0.02, 0), Vector3(0.46, 0.20, 0)], [0.05, 0.12, 0.145, 0.12, 0.05], 8)
	k.paint(Color("7d6a30"), 0.2).rod(Vector3(0.45, 0.19, 0), Vector3(0.52, 0.30, 0), 0.04, 5)
	k.pop()


static func _food(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Kokosnuss-Bar
	ModelsMore._stand(k, TRUNK, F.CREAM, LEAFY)
	k.push(Vector3(0, 2.16, 0.05))
	coconut(k, 0.72, BLOOM)
	k.pop()
	o["shop_cocoa"] = k
	k = MeshKit.new()                      # Mangosaft
	ModelsMore._stand(k, ORA, SUNNY, ORA)
	k.push(Vector3(0, 2.14, 0))
	k.paint(Color("ffb238"), 0.8, 0.12).lathe([Vector2(0, 0), Vector2(0.38, 0), Vector2(0.43, 0.06), Vector2(0.53, 1.02), Vector2(0, 1.02)], 22)
	k.paint(Color("e9f8f2"), 0.95).lathe([Vector2(0.53, 1.02), Vector2(0.55, 1.20), Vector2(0.58, 1.20), Vector2(0.55, 1.0)], 22)
	k.push(Vector3(0.42, 1.24, 0.10), Vector3(0, 0, -24))
	k.paint(Color("f58a3c"), 0.5).sph(Vector3(0.30, 0.36, 0.26), 15, 10)
	k.paint(Color("ffd24a"), 0.5).push(Vector3(-0.07, 0.03, 0.05)).sph(Vector3(0.27, 0.33, 0.24), 14, 9).pop()
	leaf(k, Vector3(0, 0.33, 0), Vector3(-30, 40, 0), 0.42, 0.10, LEAFY, 0.3)
	k.pop()
	k.paint(LEAFY, 0.5).rod(Vector3(-0.15, 0.9, 0), Vector3(-0.42, 1.80, -0.1), 0.05, 8)
	k.pop()
	o["shop_slush"] = k
	k = MeshKit.new()                      # Bananenspieße
	ModelsMore._stand(k, SUNNY, LEAFY, SUNNY)
	k.push(Vector3(0, 2.55, 0.05))
	for i in 6:
		banana(k, Vector3((i - 2.5) * 0.15, 0.14 + 0.05 * absf(i - 2.5), 0.06 * (i % 2)), Vector3(0, 90, 0) + Vector3(0, (i - 2.5) * 9, 0), 1.55, Color("ffd84a").darkened(0.03 * (i % 2)))
	k.paint(Color("7d6a30"), 0.2).push(Vector3(0, 0.52, -0.62), Vector3(-20, 0, 0)).cyl(0.14, 0.34, 0.03, 8).pop()
	k.pop()
	o["shop_fruit"] = k
	for n in 3:
		for what: String in ["held_", "toss_"]:
			for id: String in ["fruit", "cup"]:
				var key := "%s%s%s" % [what, id, str(n + 1) if what == "held_" or n != 1 else ""]
				if not o.has(key):
					continue
				k = MeshKit.new()
				if what == "held_":
					ModelsMore._hand(k)
				if id == "cup":
					k.push(Vector3(0, -0.05, 0))
					coconut(k, [0.075, 0.105, 0.145][n], [BLOOM, RIVER, ORA][n])
					k.pop()
				elif n == 0:
					banana(k, Vector3(0, 0.07, 0), Vector3(0, 0, 80), 0.24)
				else:
					k.paint(BAMB, 0.3).rod(Vector3(0, -0.09, 0), Vector3(0, 0.30 + 0.05 * n, 0), 0.009, 5)
					for i in 3 + n:
						k.paint([Color("ffe58a"), Color("ff8a5a"), Color("8fd06a"), Color("ffd84a"), BLOOM][i], 0.5).push(Vector3(0, 0.02 + i * 0.070, 0), Vector3(0, i * 40, 0)).cyl(0.048, 0.052, 0.016, 9).pop()
				if what == "held_":
					ModelsFolk.fit(k, 0)
				o[key] = k


# --- Dienste -------------------------------------------------------------------------------------------------------

static func _service(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Medizinhütte
	k.paint(ROCK, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.94, 0.1, 1.94), 0.04).pop()
	k.paint(Color("e6d6a8"), 0.1).push(Vector3(0, 0.92, -0.1)).rbox(Vector3(1.48, 1.68, 1.26), 0.06, 2).pop()
	for x: float in [-0.78, 0.78]:
		for z: float in [-0.76, 0.56]:
			bamboo(k, Vector3(x, 0.08, z), Vector3(x, 1.80, z), 0.09)
	for y: float in [0.18, 1.72]:
		bamboo(k, Vector3(-0.86, y, 0.58), Vector3(0.86, y, 0.58), 0.07)
	roof(k, Vector3(0, 1.74, -0.1), 1.22, 0.55, 12)
	var g := Color("3fa06a")
	k.push(Vector3(0, 2.72, 0.12), Vector3(0, 0, 14))
	k.paint(Color("f7a3a0"), 0.35).rbox(Vector3(1.45, 0.58, 0.20), 0.26, 4)
	k.paint(Color("fff1ea"), 0.25).rbox(Vector3(0.52, 0.52, 0.26), 0.07, 2)
	for i in 4:
		k.paint(Color("d9706e"), 0.2).push(Vector3([-0.52, -0.38, 0.38, 0.52][i], [0.1, -0.12, 0.12, -0.1][i], 0.10)).sph(Vector3(0.04, 0.04, 0.02), 8, 5).pop()
	k.pop()
	k.push(Vector3(0, 0.10, 0.56))
	k.paint(TRUNK, 0.2).prism(_arch(0.40, 1.24), 0.07)
	k.paint(g, 0.3).push(Vector3(0, 0, 0.02)).prism(_arch(0.32, 1.12), 0.07).pop()
	k.pop()
	k.push(Vector3(0, 1.50, 0.66)).paint(Color.WHITE, 0.4).rbox(Vector3(0.38, 0.38, 0.06), 0.08, 2)
	k.paint(g, 0.5, 0.2).push(Vector3(0, 0, 0.035)).rbox(Vector3(0.26, 0.09, 0.04), 0.03, 1).pop().push(Vector3(0, 0, 0.035)).rbox(Vector3(0.09, 0.26, 0.04), 0.03, 1).pop()
	k.pop()
	o["shop_firstaid"] = k
	k = MeshKit.new()                      # Parkplan
	k.paint(ROCK, 0.1).cyl(0.92, 0.1, 0.03, 20)
	for s: float in [-1.0, 1.0]:
		bamboo(k, Vector3(s * 0.74, 0.08, 0), Vector3(s * 0.74, 2.15, 0), 0.10)
		bush(k, Vector3(s * 0.74, 0.08, 0.15), 0.42, LEAFY, [BLOOM, ORA][int(s > 0)])
	k.paint(TRUNK, 0.12).push(Vector3(0, 1.28, 0)).rbox(Vector3(1.40, 1.22, 0.12), 0.05, 2).pop()
	k.paint(Color("e4efc0"), 0.1).push(Vector3(0, 1.28, 0.065)).rbox(Vector3(1.24, 1.06, 0.03), 0.02, 1).pop()
	k.paint(RIVER, 0.3).tube([Vector3(-0.45, 0.95, 0.09), Vector3(-0.25, 1.22, 0.09), Vector3(0.02, 1.12, 0.09), Vector3(0.18, 1.42, 0.09), Vector3(0.44, 1.56, 0.09)], 0.026, 5)
	for e: Array in [[-0.45, 0.95, ORA], [0.02, 1.12, SUNNY], [0.44, 1.56, BLOOM], [-0.30, 1.60, LEAFY], [0.36, 1.02, LEAFY]]:
		k.paint(e[2], 0.5).push(Vector3(e[0], e[1], 0.09)).sph(Vector3(0.07, 0.07, 0.03), 10, 6).pop()
	for i in 9:
		leaf(k, Vector3(-0.80 + i * 0.20, 2.22, -0.06), Vector3(24, 5 * sin(i), 0), 0.52, 0.15, LEAFY.lightened(0.07 * (i % 3)), 0.25)
	k.paint(RIVER, 0.6, 0.15).push(Vector3(0, 2.62, 0), Vector3(90, 0, 0)).push(Vector3(0, -0.06, 0)).cyl(0.32, 0.12, 0.04, 22).pop().pop()
	k.paint(BAMB, 0.5).push(Vector3(0, 2.62, 0), Vector3(90, 0, 0)).torus(0.32, 0.045, 22, 6).pop()
	k.paint(Color.WHITE, 0.6, 0.3).push(Vector3(0, 2.57, 0.075)).rbox(Vector3(0.09, 0.24, 0.04), 0.02, 1).pop().push(Vector3(0, 2.76, 0.075)).ball(0.055, 10).pop()
	o["shop_info"] = k
	k = MeshKit.new()                      # Steintopf mit Riesenblatt
	k.paint(ROCK2, 0.1).lathe([Vector2(0, 0), Vector2(0.26, 0), Vector2(0.38, 0.30), Vector2(0.36, 0.48), Vector2(0.30, 0.50), Vector2(0, 0.46)], 10)
	for s: float in [-1.0, 1.0]:
		k.paint(SUNNY, 0.4).push(Vector3(s * 0.11, 0.30, 0.34)).sph(Vector3(0.06, 0.06, 0.03), 8, 5).pop()
	k.paint(DARK, 0.2).push(Vector3(0, 0.15, 0.31)).rbox(Vector3(0.20, 0.05, 0.05), 0.02, 1).pop()
	for i in 9:
		var a := i * 2.4
		leaf(k, Vector3(0, 0.46, 0), Vector3(-66 + 9 * (i % 4), rad_to_deg(a), 0), 0.72 + 0.10 * (i % 3), 0.17, LEAFY.lightened(0.07 * (i % 3)), 0.55)
	for i in 3:
		k.paint(LEAFY, 0.2).rod(Vector3(0, 0.5, 0), Vector3(cos(i * 2.1) * 0.16, 0.92 + 0.09 * i, sin(i * 2.1) * 0.16), 0.02, 5)
		flower(k, Vector3(cos(i * 2.1) * 0.16, 0.92 + 0.09 * i, sin(i * 2.1) * 0.16), 0.13, [BLOOM, ORA, SUNNY][i], Vector3(18, 0, 14))
	o["deco_planter"] = k


# --- Klo, Tor, Zaun, Kasse -----------------------------------------------------------------------------------------

static func _toilet(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Baumhaus auf einem hohlen Stamm
	k.paint(ROCK, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.05).pop()
	k.paint(TRUNK, 0.1).push(Vector3(0, 0.95, -0.52)).rbox(Vector3(1.74, 1.8, 0.70), 0.22, 3).pop()
	for x: float in [-0.79, 0.0, 0.79]:
		k.paint(TRUNK.lightened(0.06), 0.1).push(Vector3(x, 0.08, 0.24)).push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 5.2)).cyl(0.10, 1.75, 0.02, 8).pop().pop()
		k.tube([Vector3(x, 0.45, 0.70), Vector3(x * 1.06, 0.18, 0.84), Vector3(x * 1.12, 0.04, 0.95)], [0.09, 0.10, 0.05], 6)
	k.paint(TRUNK.darkened(0.06), 0.1).push(Vector3(0, 1.74, 0.16)).rbox(Vector3(1.90, 0.24, 1.36), 0.10, 2).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("e9f3d2"), 0.3).lit(0.85).push(Vector3(s * 0.4, 0.95, -0.17)).rbox(Vector3(0.66, 1.4, 0.04), 0.01, 1).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.1, 0.12)).cyl(0.15, 0.34, 0.04, 14, 0.19).pop()
		k.paint([M.PINK, M.BLUE][int(s > 0)], 0.6).push(Vector3(s * 0.4, 0.47, 0.12), Vector3(90, 0, 0)).torus(0.13, 0.04, 16, 6).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.62, -0.08)).rbox(Vector3(0.34, 0.34, 0.14), 0.04, 1).pop()
	k.push(Vector3(0, 1.86, -0.10))        # das Häuschen obendrauf
	k.paint(BAMB, 0.2).push(Vector3(0, 0.36, 0)).rbox(Vector3(1.10, 0.72, 0.90), 0.05, 1).pop()
	for i in 7:
		bamboo(k, Vector3(-0.51 + i * 0.17, 0.02, 0.47), Vector3(-0.51 + i * 0.17, 0.72, 0.47), 0.075, BAMB if i % 2 else BAMB2, 5)
	k.paint(Color("ffe39a"), 0.4, 1.1).push(Vector3(0, 0.40, 0.55)).sph(Vector3(0.17, 0.17, 0.03), 12, 8).pop()
	roof(k, Vector3(0, 0.70, 0), 0.98, 0.52, 11)
	k.pop()
	vine(k, Vector3(-0.90, 1.62, 0.86), Vector3(0.90, 1.62, 0.86), 0.10, 11, BLOOM, 0.10)
	lantern(k, Vector3(0, 1.22, 0.92), 0.70)
	o["shop_toilet"] = k


static func _gate(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Tempeltor
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 3.2, 0, 0))
		for i in 6:
			var w := 2.35 - i * 0.16
			stones(k, Vector3(0, i * 0.78, 0), Vector3(w, 0.78, w), 1, 3, ROCK.darkened(0.03 * (i % 2)))
		k.paint(ROCK.lightened(0.05), 0.1).push(Vector3(0, 4.80, 0)).rbox(Vector3(2.0, 0.30, 2.0), 0.07, 1).pop().push(Vector3(0, 5.10, 0)).rbox(Vector3(1.5, 0.36, 1.5), 0.07, 1).pop()
		mask(k, Vector3(0, 2.55, 1.06), 1.02, [ORA, RIVER][int(s > 0)])
		mask(k, Vector3(0, 2.55, -1.06), 1.02, [RIVER, ORA][int(s > 0)], 180.0)
		roof(k, Vector3(0, 5.25, 0), 1.5, 0.95, 14)
		torch(k, Vector3(s * -1.35, 0.0, 1.15), 1.7)
		bush(k, Vector3(s * 0.95, 0.0, 1.35), 1.05, LEAFY, [BLOOM, SUNNY][int(s > 0)])
		bush(k, Vector3(s * -0.55, 0.0, 1.45), 0.75, LEAF2)
		for q in 3:                        # Lianen hängen herab
			vine(k, Vector3((q - 1) * 0.75, 4.85, 1.02), Vector3((q - 1) * 0.85, 3.5 - 0.35 * (q % 2), 1.12), 0.0, 6, Color(0, 0, 0, 0), 0.13)
		k.pop()
	for i in 15:
		var a := lerpf(-0.10, PI + 0.10, i / 14.0)
		k.paint(ROCK.darkened(0.06 * (i % 3)).lerp(MOSS, 0.15 * (i % 2)), 0.1).push(Vector3(-cos(a) * 2.10, 3.0 + sin(a) * 1.75, 0), Vector3(0, 0, -rad_to_deg(a))).rbox(Vector3(0.62, 0.48, 0.90), 0.08, 1).pop()
	k.paint(ROCK, 0.1).push(Vector3(0, 5.30, -0.02)).rbox(Vector3(4.9, 0.8, 0.62), 0.10, 2).pop()
	k.paint(Color("f6ecc8"), 0.3, 0.12).push(Vector3(0, 6.05, 0.05)).rbox(Vector3(6.2, 1.35, 0.3), 0.3, 3).pop()
	k.paint(TRUNK, 0.2).push(Vector3(0, 6.05, 0)).rbox(Vector3(6.5, 1.66, 0.28), 0.3, 3).pop()
	for y: float in [5.24, 6.86]:
		bamboo(k, Vector3(-3.3, y, 0.05), Vector3(3.3, y, 0.05), 0.12)
	vine(k, Vector3(-3.2, 6.95, 0.18), Vector3(3.2, 6.95, 0.18), 0.12, 26, BLOOM, 0.19)
	k.push(Vector3(2.35, 7.0, 0.1), Vector3(0, -24, 0))   # Papagei sitzt auf dem Schild
	parrot(k, 0.85, Color("e2494f"))
	k.pop()
	for x: float in [-1.0, 1.0]:
		lantern(k, Vector3(x * 1.1, 3.95, 0.0), 1.7)
	o["world_gate"] = k


static func _fence(o: Dictionary) -> void:
	var k := MeshKit.new()
	for i in 6:
		var x := -0.85 + i * 0.333
		k.paint(BAMB if i % 2 else BAMB2, 0.35).rod(Vector3(x, 0, 0.03), Vector3(x, 0.66 + 0.10 * (i % 2), 0.03), 0.052, 6)
		k.paint(BAMB2.darkened(0.12), 0.3).push(Vector3(x, 0.34 + 0.05 * (i % 2), 0.03)).cyl(0.060, 0.04, 0.0, 6).pop()
	for y: float in [0.22, 0.52]:
		k.paint(BAMB.lightened(0.06), 0.35).rod(Vector3(-1.0, y, 0.09), Vector3(1.0, y, 0.09), 0.040, 5)
	for i in 3:
		k.paint([LEAFY, LEAF2][i % 2], 0.2).push(Vector3(-0.6 + i * 0.62, 0.55, 0.14), Vector3(30, i * 50, 30)).sph(Vector3(0.14, 0.03, 0.07), 6, 4).pop()
	o["world_fence"] = k


static func _desk(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Kassenhütte
	k.paint(ROCK, 0.1).push(Vector3(0, 0.06, 0)).rbox(Vector3(2.3, 0.12, 2.0), 0.06, 2).pop()
	k.paint(TRUNK, 0.1).push(Vector3(0, 0.52, 0.1)).rbox(Vector3(1.86, 0.86, 1.22), 0.05, 1).pop()
	for i in 11:
		bamboo(k, Vector3(-0.95 + i * 0.19, 0.10, 0.75), Vector3(-0.95 + i * 0.19, 0.95, 0.75), 0.093, BAMB if i % 3 else BAMB2, 6)
	for i in 5:
		k.paint([ORA, SUNNY, RIVER][i % 3], 0.3).push(Vector3(-0.6 + i * 0.3, 0.55, 0.86), Vector3(0, 0, 45)).rbox(Vector3(0.18, 0.18, 0.03), 0.01, 1).pop()
	k.paint(TRUNK, 0.3).push(Vector3(0, 0.99, 0.42)).rbox(Vector3(2.16, 0.1, 0.92), 0.05, 2).pop()
	for i in 11:
		bamboo(k, Vector3(-0.92 + i * 0.184, 0.95, -0.74), Vector3(-0.92 + i * 0.184, 2.45, -0.74), 0.088, BAMB if i % 3 else BAMB2, 5)
	for x: float in [-0.95, 0.95]:
		bamboo(k, Vector3(x, 1.0, 0.72), Vector3(x, 2.5, 0.72), 0.065)
		lantern(k, Vector3(x * 1.22, 1.95, 0.95), 1.0)
	roof(k, Vector3(0, 2.42, 0), 1.72, 1.15, 16)
	k.paint(M.SUN, 0.5, 0.15).push(Vector3(0, 2.72, 1.46), Vector3(-10, 0, 0)).rbox(Vector3(1.9, 0.62, 0.12), 0.1, 2).pop()
	for s: float in [-1.0, 1.0]:
		flower(k, Vector3(s * 0.95, 2.74, 1.52), 0.22, BLOOM, Vector3(80, 0, 0))
	k.paint(M.CORAL, 0.6).push(Vector3(-0.72, 1.12, 0.5), Vector3(0, 0, 90)).cyl(0.13, 0.12, 0.02, 14).pop()
	o["desk_booth"] = k
	k = MeshKit.new()
	bamboo(k, Vector3.ZERO, Vector3(0, 1.08, 0), 0.10)
	k.paint(ORA, 0.4).push(Vector3(0, 1.16, 0)).ball(0.13, 10).pop()
	for i in 5:
		leaf(k, Vector3(0, 1.05, 0), Vector3(20, i * 72, 0), 0.26, 0.07, LEAFY, 0.3)
	o["desk_post"] = k


# --- Bank, Laterne, Fresspflanze, Beet --------------------------------------------------------------------------------

static func _street(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Baumstammbank
	k.paint(TRUNK, 0.12).push(Vector3(-0.80, 0.30, 0), Vector3(0, 0, -90)).cyl(0.25, 1.6, 0.03, 12).pop()
	k.paint(TRUNK.lightened(0.28), 0.12).push(Vector3(0, 0.42, 0.02)).rbox(Vector3(1.50, 0.10, 0.46), 0.04, 2).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(TRUNK.lightened(0.30), 0.1).push(Vector3(s * 0.805, 0.30, 0), Vector3(0, 0, 90)).push(Vector3(0, -0.01, 0)).cyl(0.20, 0.02, 0.0, 12).pop().pop()
		bamboo(k, Vector3(s * 0.62, 0.38, -0.24), Vector3(s * 0.62, 1.02, -0.34), 0.055)
		bush(k, Vector3(s * 0.86, 0.0, -0.18), 0.40, LEAFY)
	for y: float in [0.68, 0.90]:
		bamboo(k, Vector3(-0.78, y, -0.27 - (y - 0.68) * 0.2), Vector3(0.78, y, -0.27 - (y - 0.68) * 0.2), 0.062)
	k.paint(ORA, 0.12).push(Vector3(0.12, 0.475, 0.02)).rbox(Vector3(0.62, 0.04, 0.50), 0.015, 1).pop()
	for i in 4:
		k.paint([F.CREAM, SUNNY][i % 2], 0.15).push(Vector3(-0.08 + i * 0.135, 0.50, 0.02), Vector3(0, 45, 0)).rbox(Vector3(0.085, 0.02, 0.085), 0.006, 1).pop()
	flower(k, Vector3(-0.66, 0.98, -0.28), 0.11, BLOOM, Vector3(40, 0, 0))
	o["deco_bench"] = k
	k = MeshKit.new()                      # Bambuslaterne mit Glühwürmchen
	k.paint(ROCK, 0.1).push(Vector3(0, 0.04, 0)).lathe([Vector2(0.30, -0.04), Vector2(0.26, 0.12), Vector2(0.12, 0.18), Vector2(0, 0.18)], 9).pop()
	bamboo(k, Vector3(0, 0.12, 0), Vector3(0, 2.25, 0), 0.062)
	k.paint(BAMB, 0.35).tube([Vector3(0, 2.10, 0), Vector3(0, 2.38, 0.14), Vector3(0, 2.46, 0.40), Vector3(0, 2.34, 0.56)], [0.045, 0.042, 0.036, 0.024], 7)
	lantern(k, Vector3(0, 1.98, 0.54), 1.45)
	vine(k, Vector3(0.09, 0.3, 0), Vector3(-0.08, 1.95, 0.05), -0.02, 11, SUNNY, 0.09)
	for i in 5:
		leaf(k, Vector3(0, 2.24, 0), Vector3(-34, i * 72, 0), 0.46, 0.11, LEAFY.lightened(0.07 * (i % 2)), 0.5)
	o["deco_lamp"] = k
	k = MeshKit.new()                      # Fresspflanze schluckt Müll, Maul auf derselben Höhe wie beim Müllmonster
	k.paint(ROCK2, 0.1).lathe([Vector2(0, 0), Vector2(0.38, 0), Vector2(0.48, 0.18), Vector2(0.46, 0.30), Vector2(0.38, 0.32)], 11)
	for i in 8:
		leaf(k, Vector3(0, 0.26, 0), Vector3(-24 + 14 * (i % 2), i * 45 + 22, 0), 0.68, 0.18, LEAFY.lightened(0.07 * (i % 3)), 0.55)
	k.paint(LEAF2, 0.3).tube([Vector3(0, 0.28, -0.10), Vector3(0, 0.42, -0.22), Vector3(0, 0.58, -0.16)], [0.15, 0.13, 0.20], 10)
	k.paint(Color("8cc653"), 0.35).push(Vector3(0, 0.66, 0.04)).sph(Vector3(0.47, 0.34, 0.45), 20, 13).pop()       # Knolle
	k.paint(Color("8a2f52"), 0.2).push(Vector3(0, 0.62, 0.30)).sph(Vector3(0.34, 0.19, 0.20), 18, 10).pop()
	k.paint(Color("f08a9c"), 0.4).push(Vector3(0, 0.52, 0.42)).sph(Vector3(0.18, 0.06, 0.10), 12, 7).pop()
	k.paint(BLOOM, 0.4).push(Vector3(0, 0.62, 0.38), Vector3(90, 0, 0), Vector3(1.0, 1, 0.58)).torus(0.35, 0.055, 26, 7).pop()
	for i in 9:                            # stumpfe Zähnchen
		var a := TAU * i / 9
		k.paint(F.CREAM, 0.5).push(Vector3(cos(a) * 0.32, 0.62 + sin(a) * 0.185, 0.43), Vector3(0, 0, rad_to_deg(a) + 90)).lathe([Vector2(0.035, 0), Vector2(0.025, 0.05), Vector2(0, 0.075)], 6).pop()
	k.paint(Color("a5d86a"), 0.35).push(Vector3(0, 0.88, -0.02)).lathe([Vector2(0.42, 0), Vector2(0.40, 0.10), Vector2(0.24, 0.24), Vector2(0, 0.29)], 18).pop()
	for i in 6:
		k.paint(BLOOM.lightened(0.1), 0.4).push(Vector3(cos(i * 1.05 + 0.3) * 0.33, 0.97 + 0.02 * (i % 2), sin(i * 1.05 + 0.3) * 0.30 - 0.04)).sph(Vector3(0.06, 0.035, 0.06), 8, 5).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(LEAF2, 0.3).tube([Vector3(s * 0.14, 1.04, 0.06), Vector3(s * 0.20, 1.16, 0.12)], [0.05, 0.045], 7)
		k.paint(Color.WHITE, 0.3, -0.01).push(Vector3(s * 0.20, 1.21, 0.14)).ball(0.13, 14).pop()
		k.paint(DARK, 0.8, -0.01).push(Vector3(s * 0.19, 1.215, 0.24)).sph(Vector3(0.062, 0.070, 0.04), 12, 8).pop()
		k.paint(Color.WHITE, 0.3, 0.6).push(Vector3(s * 0.19 + 0.022, 1.24, 0.275)).ball(0.018, 6).pop()
	for i in 3:
		leaf(k, Vector3(0, 1.16, -0.05), Vector3(-60, 180 + (i - 1) * 50, 0), 0.34, 0.09, LEAFY, 0.4)
	o["deco_bin"] = k
	k = MeshKit.new()                      # Tropenbeet
	for i in 14:
		var a := TAU * i / 14
		k.paint(ROCK.darkened(0.06 * (i % 3)), 0.1).push(Vector3(cos(a) * 0.86, 0.07, sin(a) * 0.86), Vector3(0, -rad_to_deg(a), 0)).rbox(Vector3(0.18, 0.2, 0.36), 0.06, 2).pop()
	k.paint(Color("6d5a3c"), 0.05).push(Vector3(0, 0.05, 0)).lathe([Vector2(0.84, 0.03), Vector2(0.5, 0.12), Vector2(0, 0.16)], 20).pop()
	bush(k, Vector3(0, 0.12, 0), 0.95, LEAFY, BLOOM)
	for i in 5:
		var a := TAU * i / 5 + 0.4
		bush(k, Vector3(cos(a) * 0.55, 0.10, sin(a) * 0.55), 0.42, [LEAF2, Color("8fb84a"), LEAFY][i % 3], [ORA, SUNNY, BLOOM, Color("b07fe0"), ORA][i])
	o["deco_flowers"] = k


# --- Hotels ----------------------------------------------------------------------------------------------------------

static func _hotels(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Safarilager
	k.paint(Color("c9bb8e"), 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.8, 0.1, 5.8), 0.05, 1).pop()
	for e: Array in [[-1.6, -1.55, 28.0, ORA, 1.0], [1.6, -1.55, -28.0, RIVER, 1.0], [-1.95, 1.05, 74.0, SUNNY, 0.80], [1.95, 1.05, -74.0, BLOOM, 0.80]]:
		k.push(Vector3(e[0], 0.08, e[1]), Vector3(0, e[2], 0), Vector3.ONE * float(e[4]))
		k.paint(Color("e6d6a8"), 0.1).push(Vector3(0, 0.48, 0)).rbox(Vector3(1.9, 0.96, 1.7), 0.05, 1).pop()
		for g: float in [-1.0, 1.0]:
			k.paint(e[3], 0.12).push(Vector3(g * 0.62, 1.22, 0.05), Vector3(0, 0, -g * 36)).rbox(Vector3(1.50, 0.09, 2.15), 0.03, 1).pop()
			k.paint(F.CREAM, 0.12).push(Vector3(g * 1.16, 0.80, 0.05), Vector3(0, 0, -g * 36)).rbox(Vector3(0.18, 0.10, 2.17), 0.03, 1).pop()
			bamboo(k, Vector3(g * 1.05, 0, 1.02), Vector3(g * 1.05, 0.95, 1.02), 0.05)
		k.paint(Color("e6d6a8"), 0.1).push(Vector3(0, 0.95, 0.0)).prism(PackedVector2Array([Vector2(-0.95, 0), Vector2(0.95, 0), Vector2(0, 0.72)]), 1.68).pop()
		k.paint(DARK, 0.0).push(Vector3(0, 0.02, 0.86)).prism(PackedVector2Array([Vector2(-0.36, 0), Vector2(0.36, 0), Vector2(0.10, 1.25), Vector2(-0.10, 1.25)]), 0.04).pop()
		k.paint(Color("ffe39a"), 0.4, 1.3).push(Vector3(0, 0.42, 0.885)).sph(Vector3(0.12, 0.18, 0.02), 9, 6).pop()
		k.pop()
	for i in 6:
		var a := TAU * i / 6.0
		k.paint(ROCK2, 0.1).push(Vector3(cos(a) * 0.36, 0.16, 0.5 + sin(a) * 0.36)).sph(Vector3(0.13, 0.10, 0.12), 8, 5).pop()
	k.paint(Color("ff9a3c"), 0.4, 1.6).push(Vector3(0, 0.18, 0.5)).lathe([Vector2(0.20, 0), Vector2(0.23, 0.16), Vector2(0.10, 0.45), Vector2(0, 0.66)], 10).pop()
	bush(k, Vector3(0, 0.08, -2.3), 1.3, LEAFY, ORA)
	torch(k, Vector3(-0.8, 0.08, 2.5), 1.2)
	torch(k, Vector3(0.8, 0.08, 2.5), 1.2)
	o["hotel_tent"] = k
	k = MeshKit.new()                      # Baumhaus-Lodge
	k.paint(Color("c9bb8e"), 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.8, 0.1, 7.8), 0.05, 1).pop()
	k.paint(TRUNK, 0.1).push(Vector3(0, 0.05, -1.0)).lathe([Vector2(1.55, 0), Vector2(1.10, 0.5), Vector2(0.95, 2.4), Vector2(1.05, 4.6), Vector2(1.35, 5.1), Vector2(0, 5.2)], 16).pop()
	for i in 7:
		var a := TAU * i / 7.0 + 0.3
		k.paint(TRUNK.darkened(0.05), 0.1).tube([Vector3(cos(a) * 0.95, 0.9, -1.0 + sin(a) * 0.95), Vector3(cos(a) * 1.55, 0.28, -1.0 + sin(a) * 1.55), Vector3(cos(a) * 2.2, 0.06, -1.0 + sin(a) * 2.1)], [0.26, 0.24, 0.08], 7)
	for e: Array in [[Vector3(-1.35, 2.35, -0.35), 1.12, 1.25], [Vector3(1.35, 3.25, -0.65), 1.05, 1.2], [Vector3(-0.2, 4.95, -1.0), 1.25, 1.2]]:       # drei Hütten rund um den Stamm
		k.push(e[0])
		var r: float = e[1]
		k.paint(TRUNK.darkened(0.08), 0.15).push(Vector3(0, -0.14, 0)).cyl(r * 1.25, 0.16, 0.03, 16).pop()
		k.paint(BAMB, 0.2).cyl(r * 0.86, e[2], 0.02, 14)
		for i in 14:
			var a := TAU * i / 14.0
			bamboo(k, Vector3(cos(a) * r * 0.88, 0, sin(a) * r * 0.88), Vector3(cos(a) * r * 0.88, e[2], sin(a) * r * 0.88), 0.10, BAMB if i % 3 else BAMB2, 5)
			if i % 2 == 0:
				k.paint(BAMB2, 0.3).push(Vector3(cos(a) * r * 1.18, 0, sin(a) * r * 1.18)).cyl(0.035, 0.42, 0.0, 5).pop()
		k.paint(BAMB, 0.3).push(Vector3(0, 0.42, 0)).torus(r * 1.18, 0.04, 24, 5).pop()
		roof(k, Vector3(0, float(e[2]) - 0.05, 0), r * 1.42, 0.95, 14)
		for a: float in [-28.0, 28.0]:
			window(k, Vector3(sin(deg_to_rad(a)) * r * 0.96, 0.38, cos(deg_to_rad(a)) * r * 0.96), a, 0.80)
		k.pop()
	doorway(k, Vector3(0, 0.08, 0.14), LEAFY, 1.0)
	for i in 14:                           # Wendeltreppe
		var a := 0.9 + i * 0.30
		k.paint(TRUNK.lightened(0.15), 0.15).push(Vector3(cos(a) * 1.42, 0.35 + i * 0.27, -1.0 + sin(a) * 1.42), Vector3(0, -rad_to_deg(a), 0)).rbox(Vector3(0.80, 0.07, 0.30), 0.025, 1).pop()
	for i in 9:
		var a := i * 2.4
		leaf(k, Vector3(cos(a) * 0.3, 5.1, -1.0 + sin(a) * 0.3), Vector3(-10 + 8 * (i % 3), rad_to_deg(a), 0), 2.0, 0.42, LEAFY.lightened(0.06 * (i % 3)), 0.35)
	for g: float in [-1.0, 1.0]:
		bush(k, Vector3(g * 2.2, 0.08, 2.0), 1.1, LEAFY, [BLOOM, SUNNY][int(g > 0)])
		torch(k, Vector3(g * 1.05, 0.08, 1.5), 1.3)
	vine(k, Vector3(-1.3, 2.3, 0.75), Vector3(1.3, 3.2, 0.45), 0.5, 14, BLOOM, 0.13)
	o["hotel_shroom"] = k
	k = MeshKit.new()                      # Tempelpalast
	k.paint(Color("c9bb8e"), 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(9.8, 0.1, 7.8), 0.05, 1).pop()
	for i in 5:
		var w := 8.6 - i * 1.25
		var dd := 5.0 - i * 0.72
		k.push(Vector3(0, 0, -1.1))
		stones(k, Vector3(0, i * 1.35, 0), Vector3(w, 1.35, dd), 2, int(w / 0.8), ROCK.lightened(0.02 * i))
		k.paint(ROCK.lightened(0.10), 0.1).push(Vector3(0, (i + 1) * 1.35, 0)).rbox(Vector3(w + 0.22, 0.18, dd + 0.22), 0.05, 1).pop()
		k.pop()
		if i < 4:
			for g: float in [-1.0, 1.0]:
				for q in (3 - i if i < 3 else 1):
					window(k, Vector3(g * (1.35 + q * 1.05), i * 1.35 + 0.36, -1.1 + dd * 0.5 + 0.02), 0.0, 0.95, [SUNNY, ORA, BLOOM][q % 3])
				bush(k, Vector3(g * (w * 0.5 - 0.25), i * 1.35 + (0.0 if i == 0 else 0.05), -1.1 + dd * 0.5 + 0.25), 0.70, [LEAFY, LEAF2][i % 2], [BLOOM, ORA, SUNNY, BLOOM][i])
	k.paint(ROCK.darkened(0.04), 0.1)
	for i in 11:                           # große Treppe
		k.push(Vector3(0, 0.12 + i * 0.245, 2.55 - i * 0.22)).rbox(Vector3(1.9, 0.26, 0.40), 0.05, 1).pop()
	doorway(k, Vector3(0, 2.72, 0.42), RIVER, 0.92)
	mask(k, Vector3(0, 5.55, 0.10), 1.05, ORA)
	roof(k, Vector3(0, 6.75, -1.1), 2.2, 1.35, 18)
	for g: float in [-1.0, 1.0]:
		torch(k, Vector3(g * 1.25, 0.08, 2.75), 1.7)
		stones(k, Vector3(g * 4.25, 0.05, 2.4), Vector3(0.9, 1.3, 0.9), 2, 2)
		mask(k, Vector3(g * 4.25, 2.15, 2.4), 0.85, [RIVER, BLOOM][int(g > 0)])
		vine(k, Vector3(g * 0.6, 6.75, 0.35), Vector3(g * 3.6, 2.75, 1.0), 0.4, 18, BLOOM, 0.16)
		for q in 5:
			leaf(k, Vector3(g * 3.9, 0.1, -3.5), Vector3(-70 + q * 9, q * 72, 0), 3.0, 0.55, LEAFY.lightened(0.05 * (q % 3)), 0.5)
	o["hotel_castle"] = k


# --- Tiere -----------------------------------------------------------------------------------------------------------

## Papagei sitzt aufrecht, Höhe etwa 1, schaut nach +z.
static func parrot(k: MeshKit, s: float, c := Color("e2494f"), wing := Color("3f8fd8")) -> void:
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * s)
	k.paint(c, 0.35).push(Vector3(0, 0.40, 0), Vector3(-10, 0, 0)).sph(Vector3(0.24, 0.36, 0.23), 14, 10).pop()
	k.push(Vector3(0, 0.80, 0.05)).sph(Vector3(0.21, 0.20, 0.20), 14, 10).pop()
	k.paint(SUNNY, 0.35).push(Vector3(0, 0.38, 0.09), Vector3(-10, 0, 0)).sph(Vector3(0.17, 0.27, 0.17), 11, 8).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(F.CREAM, 0.4).push(Vector3(g * 0.10, 0.82, 0.17)).sph(Vector3(0.095, 0.10, 0.07), 10, 7).pop()
		k.paint(DARK, 0.9).push(Vector3(g * 0.105, 0.84, 0.235)).sph(Vector3(0.035, 0.042, 0.02), 8, 6).pop()
		k.paint(Color.WHITE, 0.9, 0.4).push(Vector3(g * 0.105 + 0.012, 0.855, 0.25)).ball(0.012, 5).pop()
		k.paint(wing, 0.35).push(Vector3(g * 0.235, 0.42, -0.04), Vector3(-14, 0, g * 9)).sph(Vector3(0.06, 0.29, 0.17), 10, 7).pop()
		k.paint(SUNNY, 0.35).push(Vector3(g * 0.262, 0.30, -0.05), Vector3(-14, 0, g * 9)).sph(Vector3(0.04, 0.15, 0.13), 8, 6).pop()
		k.paint(Color("8d8577"), 0.3).push(Vector3(g * 0.09, 0.04, 0.08)).sph(Vector3(0.06, 0.035, 0.09), 7, 5).pop()
	k.paint(Color("ffcf5a"), 0.5).push(Vector3(0, 0.78, 0.23), Vector3(24, 0, 0)).sph(Vector3(0.065, 0.075, 0.10), 10, 7).pop()
	k.paint(Color("4a4238"), 0.5).push(Vector3(0, 0.715, 0.245)).sph(Vector3(0.045, 0.04, 0.05), 8, 5).pop()
	for i in 3:
		k.paint([wing, c, SUNNY][i], 0.35).push(Vector3((i - 1) * 0.07, 0.10, -0.26), Vector3(-34, (1 - i) * 10, 0)).sph(Vector3(0.05, 0.05, 0.30), 8, 5).pop()
		k.paint([SUNNY, c, wing][i], 0.35).push(Vector3(0, 1.0 + 0.02 * i, -0.02 - i * 0.05), Vector3(-30 - i * 16, 0, 0)).lathe([Vector2(0.045, 0), Vector2(0, 0.17)], 6).pop()
	k.pop()


static func parrot_at(k: MeshKit, p: Vector3, s: float, c: Color, yaw := 0.0) -> void:
	k.push(p, Vector3(0, yaw, 0))
	parrot(k, s, c, SUNNY if c.h > 0.4 else Color("3f8fd8"))
	k.pop()


## Vierbeiner fürs Karussell: 0 Elefant, 1 Tiger, 2 Zebra
static func _beast(k: MeshKit, kind: int, cloth: Color) -> void:
	var c: Color = [Color("9fa9bd"), Color("f2a13f"), Color("f6f1e6")][kind]
	var fat := 1.18 if kind == 0 else 1.0
	k.paint(c, 0.2).push(Vector3(0, 0.62, -0.08)).sph(Vector3(0.25 * fat, 0.25 * fat, 0.47), 16, 11).pop()
	for s: float in [-1.0, 1.0]:
		for z: float in [0.24, -0.38]:
			k.paint(c.darkened(0.05), 0.2).tube([Vector3(s * 0.14, 0.52, z), Vector3(s * 0.15, 0.28, z + signf(z) * 0.08), Vector3(s * 0.15, 0.08, z + signf(z) * 0.18)], [0.09 * fat, 0.075 * fat, 0.07 * fat], 7)
			k.paint([Color("d8dce6"), F.CREAM, DARK][kind], 0.3).push(Vector3(s * 0.15, 0.05, z + signf(z) * 0.20)).sph(Vector3(0.075 * fat, 0.045, 0.085 * fat), 8, 5).pop()
	var hp := Vector3(0, 0.98, 0.52)
	k.paint(c, 0.2).tube([Vector3(0, 0.70, 0.28), Vector3(0, 0.84, 0.42)], [0.19, 0.17], 9)
	k.push(hp).sph(Vector3(0.24, 0.22, 0.22), 15, 10).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, hp + Vector3(s * 0.10, 0.07, 0.185), 0.050)
		k.paint(Color("f29a9a"), 0.2).push(hp + Vector3(s * 0.165, -0.04, 0.165)).sph(Vector3(0.04, 0.026, 0.02), 7, 4).pop()
	match kind:
		0:
			k.paint(c, 0.2).tube([hp + Vector3(0, -0.02, 0.18), hp + Vector3(0, -0.16, 0.33), hp + Vector3(0, -0.10, 0.46), hp + Vector3(0, 0.08, 0.50)], [0.095, 0.075, 0.06, 0.05], 9)
			for s: float in [-1.0, 1.0]:
				k.paint(c, 0.2).push(hp + Vector3(s * 0.30, 0.02, -0.06), Vector3(0, s * -24, 0)).sph(Vector3(0.20, 0.23, 0.045), 13, 9).pop()
				k.paint(Color("f0b6bd"), 0.2).push(hp + Vector3(s * 0.31, 0.01, -0.025), Vector3(0, s * -24, 0)).sph(Vector3(0.14, 0.17, 0.03), 11, 8).pop()
				k.paint(F.CREAM, 0.5).tube([hp + Vector3(s * 0.10, -0.12, 0.19), hp + Vector3(s * 0.13, -0.18, 0.30), hp + Vector3(s * 0.13, -0.12, 0.38)], [0.030, 0.026, 0.008], 6)
		1:
			k.paint(F.CREAM, 0.25).push(hp + Vector3(0, -0.07, 0.17)).sph(Vector3(0.13, 0.085, 0.09), 11, 7).pop()
			k.paint(DARK, 0.5).push(hp + Vector3(0, -0.02, 0.255)).sph(Vector3(0.036, 0.026, 0.02), 8, 5).pop()
			for i in 5:
				for s: float in [-1.0, 1.0]:
					k.paint(DARK, 0.2).push(Vector3(s * 0.17, 0.74, -0.42 + i * 0.16), Vector3(0, 0, s * -48)).sph(Vector3(0.09, 0.02, 0.022), 7, 4).pop()
			for s: float in [-1.0, 1.0]:
				k.paint(c, 0.2).push(hp + Vector3(s * 0.16, 0.19, -0.02)).ball(0.075, 9).pop()
				k.paint(DARK, 0.2).push(hp + Vector3(s * 0.19, 0.03, 0.10), Vector3(0, 0, s * 20)).sph(Vector3(0.055, 0.014, 0.05), 6, 4).pop()
			k.paint(c, 0.2).tube([Vector3(0, 0.66, -0.50), Vector3(0, 0.78, -0.70), Vector3(0, 1.00, -0.70)], [0.05, 0.045, 0.045], 7)
			k.paint(DARK, 0.2).push(Vector3(0, 1.04, -0.70)).ball(0.055, 7).pop()
		2:
			k.paint(c, 0.25).push(hp + Vector3(0, -0.07, 0.20), Vector3(14, 0, 0)).sph(Vector3(0.135, 0.12, 0.17), 12, 8).pop()
			k.paint(DARK, 0.25).push(hp + Vector3(0, -0.11, 0.31)).sph(Vector3(0.10, 0.075, 0.07), 10, 6).pop()
			for i in 6:
				for s: float in [-1.0, 1.0]:
					k.paint(DARK, 0.2).push(Vector3(s * 0.19, 0.70, -0.46 + i * 0.14), Vector3(0, 0, s * -58)).sph(Vector3(0.13, 0.02, 0.026), 7, 4).pop()
			for i in 6:
				k.paint([DARK, F.CREAM][i % 2], 0.2).push(Vector3(0, 0.90 + i * 0.065, 0.24 + i * 0.045), Vector3(-30, 0, 0)).sph(Vector3(0.035, 0.09, 0.05), 7, 5).pop()
			for s: float in [-1.0, 1.0]:
				k.paint(c, 0.2).push(hp + Vector3(s * 0.13, 0.22, -0.04), Vector3(0, 0, -s * 16)).sph(Vector3(0.05, 0.10, 0.03), 8, 6).pop()
	if kind != 0:
		M.smile(k, hp + Vector3(0, -0.10, [0, 0.245, 0.365][kind]), 0.05, 0.011, 0.02)
	k.paint(cloth, 0.3).push(Vector3(0, 0.66, -0.12)).sph(Vector3(0.275 * fat, 0.255 * fat, 0.25), 14, 9).pop()
	k.paint(F.GOLD, 0.7).push(Vector3(0, 0.90 * (1.0 + (fat - 1.0) * 0.28), -0.12)).rbox(Vector3(0.34, 0.09, 0.38), 0.04, 2).pop()
	for i in 4:
		for s: float in [-1.0, 1.0]:
			k.push(Vector3(s * 0.27 * fat, 0.54, -0.27 + i * 0.10)).ball(0.026, 6).pop()


# --- Heimat-Bahnen, die auch im Dschungel stehen dürfen ---------------------------------------------------------------

static func _rides(o: Dictionary) -> void:
	var k: MeshKit
	for e: Array in [["carousel_snail", 0, BLOOM], ["carousel_duck", 1, RIVER], ["carousel_bunny", 2, ORA]]:
		k = MeshKit.new()
		M._pole(k)
		_beast(k, e[1], e[2])
		o[e[0]] = k
	# Riesenrad: halbe Kokosnüsse unter einem Blätterschirm
	k = MeshKit.new()
	k.push(Vector3(0, -1.75, 0))
	k.paint(Color("7d5636"), 0.12).lathe([Vector2(0, -0.05), Vector2(0.42, 0.0), Vector2(0.72, 0.20), Vector2(0.80, 0.48), Vector2(0.72, 0.50), Vector2(0.62, 0.24), Vector2(0, 0.20)], 20)
	k.paint(Color("fffaf0"), 0.4).push(Vector3(0, 0.49, 0)).torus(0.76, 0.05, 24, 6).pop()
	for i in 10:
		var a := i * 2.4
		k.paint(Color("9c7048"), 0.1).rod(Vector3(cos(a) * 0.70, 0.14 + 0.02 * i, sin(a) * 0.70), Vector3(cos(a + 0.12) * 0.77, 0.26 + 0.02 * i, sin(a + 0.12) * 0.77), 0.016, 4)
	k.paint(LEAFY, 0.15).push(Vector3(0, 0.30, 0)).rbox(Vector3(0.98, 0.14, 0.40), 0.06, 2).pop()
	k.push(Vector3(0, 0.58, -0.26)).rbox(Vector3(0.98, 0.36, 0.10), 0.045, 2).pop()
	for g: float in [-1.0, 1.0]:
		bamboo(k, Vector3(g * 0.66, 0.40, 0), Vector3(g * 0.42, 1.42, 0), 0.032)
	for i in 9:
		leaf(k, Vector3(0, 1.62, 0), Vector3(20, i * 40, 0), 0.86, 0.22, LEAFY.lightened(0.07 * (i % 3)), 0.28)
	flower(k, Vector3(0, 1.64, 0), 0.22, BLOOM)
	k.pop()
	o["ferris_gondola"] = k
	for i in 3:                            # Drehtassen als Kokosnüsse
		k = MeshKit.new()
		var c: Color = [BLOOM, RIVER, ORA][i]
		for q in 7:
			leaf(k, Vector3(0, 0.06, 0), Vector3(-2, q * 360.0 / 7.0, 0), 1.25, 0.34, LEAFY.lightened(0.06 * (q % 3)), 0.03)
		k.paint(Color("7d5636"), 0.12).lathe([Vector2(0.45, 0.07), Vector2(0.84, 0.18), Vector2(1.02, 0.46), Vector2(0.99, 0.80), Vector2(0.90, 0.82), Vector2(0.82, 0.76), Vector2(0.80, 0.36), Vector2(0, 0.30)], 26)
		k.paint(Color("fffaf0"), 0.4).push(Vector3(0, 0.81, 0)).torus(0.92, 0.065, 28, 7).pop()
		for q in 16:
			var a := q * 2.4
			k.paint(Color("9c7048"), 0.1).rod(Vector3(cos(a) * 0.97, 0.26 + 0.022 * q, sin(a) * 0.97), Vector3(cos(a + 0.12) * 1.02, 0.42 + 0.022 * q, sin(a + 0.12) * 1.02), 0.02, 4)
		for q in 10:
			var a := TAU * q / 10
			k.paint([c, SUNNY][q % 2], 0.3).push(Vector3(cos(a) * 1.035, 0.55, sin(a) * 1.035), Vector3(0, -rad_to_deg(a), 0)).push(Vector3.ZERO, Vector3(45, 0, 0)).rbox(Vector3(0.05, 0.16, 0.16), 0.015, 1).pop().pop()
		k.paint(c, 0.4).rod(Vector3(-0.86, 0.70, 0.10), Vector3(-1.10, 1.50, 0.14), 0.05, 7)
		flower(k, Vector3(0.90, 0.88, 0.2), 0.20, c, Vector3(0, 0, -20))
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.3, 0)).cyl(0.05, 0.42, 0.01, 8).pop().push(Vector3(0, 0.74, 0)).torus(0.2, 0.035, 16, 6).pop()
		o["cups_cup%d" % i] = k
	for ci in 4:                           # Scooter als Schildkröten
		k = MeshKit.new()
		var c: Color = [Color("4f8f5a"), Color("c9713f"), Color("4d86b8"), Color("9a6bb0")][ci]
		var sk := Color("a7cf6a")
		k.paint(M.DARK, 0.4).push(Vector3(0, 0.12, 0)).rbox(Vector3(1.2, 0.16, 1.35), 0.08).pop()
		k.paint(c, 0.6).push(Vector3(0, 0.32, -0.10)).sph(Vector3(0.72, 0.34, 0.76), 22, 13).pop()
		k.paint(c.darkened(0.3), 0.3).push(Vector3(0, 0.5, -0.12)).sph(Vector3(0.42, 0.18, 0.42), 14, 8).pop()
		k.paint(c, 0.6).push(Vector3(0, 0.66, -0.5)).rbox(Vector3(0.8, 0.5, 0.18), 0.09).pop()
		k.paint(Color("e9dda6"), 0.3).push(Vector3(0, 0.25, -0.10)).torus(0.72, 0.06, 26, 6).pop()
		for i in 8:
			var a := TAU * i / 8 + 0.39
			if sin(a) < 0.72:
				k.paint(c.lightened(0.18), 0.5).push(Vector3(cos(a) * 0.57, 0.46, -0.10 + sin(a) * 0.60), Vector3(sin(a) * 40, 0, -cos(a) * 40)).cyl(0.15, 0.03, 0.01, 6).pop()
		k.paint(sk, 0.35).push(Vector3(0, 0.42, 0.72)).sph(Vector3(0.30, 0.26, 0.28), 16, 10).pop()
		for s: float in [-1.0, 1.0]:
			M.eye(k, Vector3(s * 0.15, 0.55, 0.90), 0.085)
			k.paint(Color("f29a9a"), 0.2).push(Vector3(s * 0.22, 0.37, 0.93), Vector3(0, s * 40, 0)).sph(Vector3(0.06, 0.035, 0.03), 7, 4).pop()
			for z: float in [0.42, -0.58]:
				k.paint(sk, 0.35).push(Vector3(s * 0.66, 0.17, z), Vector3(0, s * (30 if z > 0 else 150), 0)).sph(Vector3(0.15, 0.09, 0.27), 10, 6).pop()
		M.smile(k, Vector3(0, 0.34, 0.99), 0.11, 0.018, 0.03)
		o["bumper_car%d" % ci] = k
	_slide(o)


## Riesenrutsche: Um einen alten Baum ringelt sich eine freundliche Riesenschlange, auf ihrem Rücken geht es hinunter.
static func _slide(o: Dictionary) -> void:
	var MM := ModelsMore
	var H := ModelsMore.SLIDE_H
	var k := MeshKit.new()
	queue(k, 3, 4, SUNNY, BLOOM)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("8fae5a"), 0.06).push(Vector3(0, 0.06, 0)).rbox(Vector3(5.8, 0.12, 5.8), 0.06).pop()
	var prof := [Vector2(1.75, 0.06)]
	for i in 17:
		var t := i / 16.0
		prof.push_back(Vector2(lerpf(1.30, 0.92, t) + 0.05 * sin(t * 26.0), lerpf(0.5, H, t)))
	k.paint(TRUNK, 0.08).lathe(prof, 22)
	for i in 9:
		var a := TAU * i / 9
		k.paint(TRUNK.darkened(0.10), 0.08).tube([Vector3(cos(a) * 1.28, 0.5, sin(a) * 1.28), Vector3(cos(a + 0.2) * 1.18, H * 0.5, sin(a + 0.2) * 1.18), Vector3(cos(a + 0.4) * 0.95, H, sin(a + 0.4) * 0.95)], [0.13, 0.08, 0.06], 6)
	k.paint(TRUNK.lightened(0.12), 0.15).push(Vector3(0, H, 0)).lathe([Vector2(0.9, -0.1), Vector2(1.30, 0.10), Vector2(1.30, 0.30), Vector2(0, 0.30)], 22).pop()
	for i in 7:
		var a := TAU * i / 7
		bamboo(k, Vector3(cos(a) * 1.12, H + 0.28, sin(a) * 1.12), Vector3(cos(a) * 1.12, H + 1.5, sin(a) * 1.12), 0.055)
	roof(k, Vector3(0, H + 1.42, 0), 1.85, 1.25, 16)
	k.push(Vector3(0.55, H + 2.75, 0.1), Vector3(0, 20, 0))
	parrot(k, 0.75, Color("3fa85c"), ORA)
	k.pop()
	var n := 84
	var snake := Color("7cc24e")
	for side in 3:
		var first := k.v.size()
		k.paint([SUNNY.lerp(F.CREAM, 0.2), snake, snake][side], 0.6)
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
	var belly := []
	for i in n + 1:
		var p := MM.slide_point(float(i) / n)
		var out := Vector3(p.x, 0, p.z).normalized()
		rim.push_back(p + out * 0.50 + Vector3.UP * 0.30)
		belly.push_back(p + out * 0.02 + Vector3.DOWN * 0.26)
	k.paint(snake.darkened(0.06), 0.5).tube(belly, 0.44, 10)
	k.paint(snake.lightened(0.10), 0.5).tube(rim, 0.13, 8)
	for i in range(2, n - 3, 4):           # Rautenmuster außen
		var p := MM.slide_point(float(i) / n)
		var out := Vector3(p.x, 0, p.z).normalized()
		k.paint([BLOOM, SUNNY][(i / 4) % 2], 0.4).push(p + out * 0.52 + Vector3(0, 0.02, 0), Vector3(0, rad_to_deg(atan2(out.x, out.z)), 45)).rbox(Vector3(0.24, 0.24, 0.05), 0.01, 1).pop()
	var e := MM.slide_point(1.0)           # Kopf liegt unten neben dem Auslauf
	var eo := Vector3(e.x, 0, e.z).normalized()
	k.push(e + eo * 0.95 + Vector3(0, 0.05, 0), Vector3(0, 18, 0))
	k.paint(snake, 0.5).push(Vector3(0, 0.32, 0)).sph(Vector3(0.52, 0.36, 0.62), 20, 12).pop()
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.26, 0.62, 0.12)).ball(0.19, 12).pop()
		M.eye(k, Vector3(g * 0.26, 0.68, 0.24), 0.13)
		k.paint(snake, 0.5)
	M.smile(k, Vector3(0, 0.28, 0.60), 0.26, 0.03, 0.12)
	k.paint(Color("e2494f"), 0.5).tube([Vector3(0, 0.20, 0.60), Vector3(0, 0.14, 0.86), Vector3(0.08, 0.16, 1.02)], [0.04, 0.03, 0.012], 5)
	k.pop()
	k.push(Vector3(0.62, 0.06, 1.42), Vector3(-3, 24, 0))
	k.paint(TRUNK.darkened(0.2), 0.15).prism(_arch(0.48, 1.45), 0.12)
	k.paint(DARK, 0.2).push(Vector3(0, 0, 0.03)).prism(_arch(0.36, 1.26), 0.12).pop()
	k.pop()
	for q: Array in [[-2.4, 2.2, 0.9], [2.4, -2.4, 1.0], [-2.4, -2.3, 0.8]]:
		bush(k, Vector3(q[0], 0.1, q[1]), q[2], LEAFY, [BLOOM, SUNNY, ORA][int(absf(q[0] + q[1]) * 3.0) % 3])
	k.pop()
	o["slide_base"] = k


## Die übrigen Bahnen: Zirkusfarben werden Blatt, Holz, Blüte und Flusstürkis.
static func _wild(o: Dictionary) -> void:
	for id: String in ["train_base", "train_tail", "train_piece", "train_piecehi", "stage_base", "puppet_base", "fun_base", "game_race", "game_claw", "bumper_base", "carousel_base", "carousel_spin", "cups_base", "ferris_base", "ferris_wheel", "ferris_wheel2", "ferris_wheel3", "carousel_spin2", "carousel_spin3"]:
		if not o.has(id):
			continue
		var k: MeshKit = o[id]
		for i in k.c.size():
			var c := k.c[i]
			if id == "game_race" and k.v[i].y < 5.2 and absf(k.v[i].x) < 4.6 or id == "game_claw" and k.v[i].y > 1.36 and k.v[i].y < 3.5:
				continue
			if c.s < 0.16 or c.v < 0.22:
				continue
			if id == "bumper_base" and c.h > 0.55 and c.h < 0.80 and c.v < 0.75 and k.v[i].y < 0.4:
				k.c[i] = Color(Color("5f9a6a"), c.a)
				continue
			var to := LEAFY
			if c.h > 0.16 and c.h < 0.43:
				to = LEAFY if k.v[i].y > 0.16 else Color("8fae5a")
			elif c.h >= 0.43 and c.h < 0.56:
				to = RIVER
			elif c.h >= 0.56 and c.h < 0.70:
				to = TRUNK
			elif c.h >= 0.70 and c.h < 0.86:
				to = RIVER.darkened(0.1)
			elif c.h >= 0.86 or c.h < 0.03:
				to = LEAFY.lightened(0.06) if id.begins_with("carousel") else BLOOM.lerp(ORA, 0.55)
			else:
				continue
			var l := clampf(c.v / 0.9, 0.6, 1.15)
			k.c[i] = Color(to.r * l, to.g * l, to.b * l, c.a).lerp(c, 0.10)
