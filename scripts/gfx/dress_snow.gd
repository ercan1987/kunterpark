class_name DressSnow
extends RefCounted
## Das Winterkleid: Blockhütten, dicke Schneedächer, Eiszapfen, Lichterketten und Gestricktes.
## Aufbau wie DressDesert: Models.all("snow") baut damit, gebacken werden die Namen aus NAMES als „<name>__snow“.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const LOG := Color("b68b63")
const LOG2 := Color("916a4c")
const CUT := Color("e2bd8c")          ## Stirnholz
const SNOW := Color("f5faff")
const ICE := Color("a4d8ef")
const ICE2 := Color("d3effa")
const DEEP := Color("33466f")
const CRAN := Color("b9404f")
const PINE := Color("3d7159")
const SKYE := Color("5b8fc4")
const IRON := Color("56607e")
const FUR := Color("eef4fb")
const NAMES := ["hotel_", "staff_cleaner", "staff_mechanic", "staff_guard", "staff_watch", "shop_", "seller_shop_", "toilet_door", "world_gate", "world_fence", "desk_booth", "desk_post", "deco_bench", "deco_lamp", "deco_bin", "deco_flowers", "deco_planter",
	"ferris_base", "ferris_gondola", "carousel_base", "carousel_snail", "carousel_duck", "carousel_bunny", "cups_base", "cups_cup", "bumper_base", "bumper_car", "slide_base", "train_base", "train_tail", "train_piece", "train_piecehi", "stage_base", "puppet_base", "fun_base",
	"bob_base", "floe_base", "game_ducks", "game_cans", "game_wheel", "game_rings", "game_whack", "game_race", "game_claw", "held_donut", "toss_donut", "held_fruit", "toss_fruit", "held_cup", "toss_cup"]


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
	_frosty(o)


# --- Bausteine -----------------------------------------------------------------------------------------------------

## Blockhaus: Lage um Lage, die Enden stehen über Eck heraus. p = Mitte unten.
static func logs(k: MeshKit, p: Vector3, size: Vector3, rows: int, c := LOG) -> void:
	var h := size.y / rows
	for i in rows:
		var a := 0.09 if i % 2 == 0 else -0.05
		k.paint(c.darkened(0.05 * (i % 3)), 0.12).push(p + Vector3(0, h * (i + 0.5), 0)).rbox(Vector3(size.x + a, h * 1.02, size.z + (0.04 - a)), h * 0.44, 1).pop()
	for i in rows:
		if i % 2 == 1:
			for s: float in [-1.0, 1.0]:
				k.paint(CUT, 0.1).push(p + Vector3(s * (size.x * 0.5 - h * 0.55), h * (i + 0.5), size.z * 0.5 + 0.045)).sph(Vector3(h * 0.38, h * 0.38, 0.02), 9, 5).pop()


## Schneeklumpen und Eiszapfen an einer Dachkante, von a nach b.
static func eaves(k: MeshKit, a: Vector3, b: Vector3, n: int, big := 1.0, drip := true) -> void:
	for i in n:
		var t := (i + 0.5) / n
		var p := a.lerp(b, t)
		var r := (0.5 + 0.28 * sin(i * 2.7) + 0.12 * sin(i * 5.1)) * a.distance_to(b) / n * 1.35
		k.paint(SNOW, 0.12).push(p).sph(Vector3(r, minf(r, 0.15 * big) * (0.85 + 0.3 * sin(i * 1.9)), minf(r, 0.13 * big)), 8, 5).pop()
		if drip and i % 2 == 0:
			var l := (0.17 + 0.11 * sin(i * 3.3)) * big
			k.paint(ICE2, 0.95, 0.12).push(p + a.direction_to(b) * r * 0.7 - Vector3(0, 0.06 * big + l, 0)).lathe([Vector2(0, 0), Vector2(0.018 * big, l * 0.45), Vector2(0.038 * big, l)], 6).pop()


## Dicke Schneedecke mit weichem Rand. p = Mitte der Unterseite.
static func pillow(k: MeshKit, p: Vector3, size: Vector3, rot := Vector3.ZERO) -> void:
	k.paint(SNOW, 0.12).push(p + Vector3(0, size.y * 0.5, 0), rot).rbox(size, size.y * 0.49, 3).pop()


## Schneestern als Schmuck, schaut nach +z.
static func flake(k: MeshKit, p: Vector3, r: float, c := SNOW, yaw := 0.0, glow := 0.0) -> void:
	k.push(p, Vector3(0, yaw, 0))
	k.paint(c, 0.4, glow)
	for i in 3:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 60))
		F._slat(k, Vector3.ZERO, Vector3(r * 2.0, r * 0.17, r * 0.14))
		k.pop()
	for i in 6:
		var a := TAU * i / 6
		for s: float in [-1.0, 1.0]:
			k.push(Vector3(cos(a) * r * 0.68 + cos(a + s * 1.05) * r * 0.16, sin(a) * r * 0.68 + sin(a + s * 1.05) * r * 0.16, 0), Vector3(0, 0, rad_to_deg(a + s * 1.05)))
			F._slat(k, Vector3.ZERO, Vector3(r * 0.42, r * 0.13, r * 0.12))
			k.pop()
	k.pop()


## Lichterkette mit bunten Birnen.
static func lights(k: MeshKit, a: Vector3, b: Vector3, sag: float, n: int, size := 0.05) -> void:
	var pts := []
	for i in n + 1:
		var t := float(i) / n
		pts.push_back(a.lerp(b, t) - Vector3(0, sin(t * PI) * sag, 0))
	k.paint(PINE.darkened(0.2), 0.1).tube(pts, size * 0.22, 4, false)
	for i in n:
		var p: Vector3 = (pts[i] + pts[i + 1]) * 0.5
		k.paint([Color("ffd86b"), Color("ff8a7a"), Color("8fd8ff"), Color("9fe39a")][i % 4], 0.6, 1.3).push(p - Vector3(0, size * 1.1, 0)).sph(Vector3(size, size * 1.35, size), 6, 5).pop()


## Eiserne Laterne mit Schneehaube.
static func lantern(k: MeshKit, p: Vector3, s: float) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(IRON, 0.6).push(Vector3(0, -0.16, 0)).cyl(0.13, 0.05, 0.015, 6).pop()
	k.paint(F.GLOW, 0.5, 1.5).push(Vector3(0, -0.11, 0)).lathe([Vector2(0.09, 0), Vector2(0.115, 0.26)], 6).pop()
	for i in 6:
		var a := TAU * i / 6
		k.paint(IRON, 0.6).rod(Vector3(cos(a) * 0.10, -0.12, sin(a) * 0.10), Vector3(cos(a) * 0.125, 0.16, sin(a) * 0.125), 0.012, 4)
	k.push(Vector3(0, 0.15, 0)).lathe([Vector2(0.17, 0), Vector2(0.15, 0.04), Vector2(0.05, 0.16), Vector2(0, 0.17)], 6).pop()
	k.paint(SNOW, 0.12).push(Vector3(0, 0.22, 0)).sph(Vector3(0.15, 0.075, 0.15), 10, 6).pop()
	k.paint(IRON, 0.6).push(Vector3(0, 0.33, 0), Vector3(90, 0, 0)).torus(0.05, 0.012, 10, 4).pop()
	k.pop()


static func fir(k: MeshKit, p: Vector3, s: float, lit_ := false) -> void:
	k.push(p, Vector3(0, s * 700.0, 0), Vector3.ONE * s)
	k.paint(LOG2, 0.1).cyl(0.09, 0.4, 0.01, 7)
	for i in 3:
		var y := 0.28 + i * 0.42
		var r := 0.62 - i * 0.16
		k.paint(PINE.lightened(0.04 * i), 0.05).push(Vector3(0, y, 0)).lathe([Vector2(0, 0.02), Vector2(r, 0), Vector2(r * 0.94, 0.07), Vector2(0.07, 0.62)], 9).pop()
		var rg := func(h: float) -> float: return lerpf(r * 0.94, 0.07, (h - 0.07) / 0.55)
		k.paint(SNOW, 0.1).push(Vector3(0, y, 0)).lathe([Vector2(rg.call(0.24), 0.23), Vector2(rg.call(0.26) + 0.035, 0.27), Vector2(rg.call(0.44) + 0.035, 0.46), Vector2(0.03, 0.68)], 9).pop()
	if lit_:
		for i in 14:
			var a := i * 2.4
			var y := 0.34 + i * 0.075
			k.paint([Color("ffd86b"), Color("ff8a7a"), Color("8fd8ff")][i % 3], 0.6, 1.4).push(Vector3(cos(a), 0, sin(a)) * lerpf(0.60, 0.14, i / 13.0) + Vector3(0, y, 0)).ball(0.045, 6).pop()
		k.paint(F.GOLD, 0.8, 0.8).push(Vector3(0, 1.82, 0)).prism(MeshKit.star(5, 0.16, 0.07), 0.05).pop()
	k.pop()


## Strickmütze mit Bommel, sitzt auf dem Kopf bei (0, 0, 0). r = Kopfbreite.
static func cap(k: MeshKit, c: Color, r: float) -> void:
	k.paint(c, 0.08).push(Vector3(0, r * 0.38, -r * 0.03)).lathe([Vector2(r * 1.03, 0), Vector2(r * 1.02, r * 0.35), Vector2(r * 0.80, r * 0.72), Vector2(r * 0.40, r * 0.97), Vector2(0, r * 1.04)], 18).pop()
	k.paint(SNOW, 0.08).push(Vector3(0, r * 0.45, -r * 0.03)).torus(r * 0.98, r * 0.165, 20, 7).pop()
	for i in 12:
		var a := TAU * i / 12
		k.paint([SNOW, F.HONEY][i % 2], 0.1).push(Vector3(cos(a) * r * 0.955, r * 0.86, sin(a) * r * 0.955 - r * 0.03), Vector3(0, -rad_to_deg(a), 45)).rbox(Vector3(r * 0.12, r * 0.15, r * 0.15), r * 0.02, 1).pop()
	for i in 7:
		var a := i * 2.4
		k.paint(SNOW.darkened(0.03 * (i % 2)), 0.05).push(Vector3(cos(a) * r * 0.12, r * (1.50 + 0.05 * (i % 3)), sin(a) * r * 0.12)).ball(r * 0.22, 7).pop()


static func window(k: MeshKit, p: Vector3, yaw := 0.0, s := 1.0, c := CRAN) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	k.paint(CUT, 0.15).push(Vector3(0, 0.36, 0)).rbox(Vector3(0.72, 0.80, 0.10), 0.04, 1).pop()
	k.paint(Color("ffdf9a"), 0.4, 1.2).push(Vector3(0, 0.36, 0.03)).rbox(Vector3(0.56, 0.64, 0.10), 0.02, 1).pop()
	k.paint(CUT, 0.15).push(Vector3(0, 0.36, 0.07)).rbox(Vector3(0.58, 0.045, 0.04), 0.01, 1).pop().push(Vector3(0, 0.36, 0.07)).rbox(Vector3(0.045, 0.66, 0.04), 0.01, 1).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(c, 0.2).push(Vector3(g * 0.52, 0.36, 0.02)).rbox(Vector3(0.27, 0.80, 0.07), 0.025, 1).pop()
		k.paint(SNOW, 0.2).push(Vector3(g * 0.52, 0.38, 0.055)).prism(_heart(0.085), 0.03).pop()
	pillow(k, Vector3(0, -0.08, 0.06), Vector3(0.84, 0.13, 0.22))
	k.pop()


static func _heart(r: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in 14:
		var t := TAU * i / 14.0
		o.push_back(Vector2(16.0 * pow(sin(t), 3.0), 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)) * r / 15.0)
	o.reverse()
	return o


static func doorway(k: MeshKit, p: Vector3, c: Color, s := 1.0) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(CUT, 0.15).prism(_arch(0.62, 1.86), 0.16)
	k.paint(c, 0.25).push(Vector3(0, 0, 0.05)).prism(_arch(0.50, 1.70), 0.16).pop()
	for i in 3:
		k.paint(c.darkened(0.12), 0.2).push(Vector3(-0.25 + i * 0.25, 0.78, 0.135)).rbox(Vector3(0.03, 1.4, 0.02), 0.005, 1).pop()
	k.paint(IRON, 0.6).push(Vector3(0.34, 0.80, 0.15)).ball(0.05, 8).pop()
	wreath(k, Vector3(0, 1.22, 0.17), 0.24)
	k.pop()


static func _arch(w: float, h: float) -> PackedVector2Array:
	var o := PackedVector2Array([Vector2(w, 0)])
	for i in 11:
		var a := PI * i / 10.0
		o.push_back(Vector2(cos(a) * w, h - w * 0.8 + sin(a) * w * 0.8))
	o.push_back(Vector2(-w, 0))
	o.reverse()
	return o


static func wreath(k: MeshKit, p: Vector3, r: float) -> void:
	k.push(p)
	k.paint(PINE, 0.08).push(Vector3.ZERO, Vector3(90, 0, 0)).torus(r * 0.78, r * 0.26, 14, 6).pop()
	for i in 6:
		var a := TAU * (i + 0.5) / 6
		k.paint([CRAN, F.GOLD][i % 2], 0.6).push(Vector3(cos(a) * r * 0.78, sin(a) * r * 0.78, r * 0.24)).ball(r * 0.13, 6).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(CRAN, 0.2).push(Vector3(s * r * 0.24, -r * 0.80, r * 0.26), Vector3(0, 0, s * 24)).sph(Vector3(r * 0.27, r * 0.16, r * 0.10), 8, 5).pop()
	k.pop()


# --- Buden: wird von ModelsFilm gerufen ----------------------------------------------------------------------------

static func counter(k: MeshKit, c1: Color, c2: Color) -> void:
	var a := c1.lerp(F.CREAM, 0.10)
	k.paint(LOG2.lightened(0.1), 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.94, 0.1, 1.94), 0.04).pop()
	logs(k, Vector3(0, 0.09, -0.08), Vector3(1.58, 0.74, 1.38), 4)
	# Strickdecke hängt über der Theke, mit Norwegermuster
	k.paint(CUT, 0.3).push(Vector3(0, 0.875, 0.30)).rbox(Vector3(1.86, 0.09, 0.90), 0.04).pop()
	k.paint(a, 0.5).push(Vector3(0, 0.90, 0.32)).rbox(Vector3(1.02, 0.065, 0.92), 0.02, 1).pop()
	k.paint(a, 0.08).push(Vector3(0, 0.655, 0.775)).rbox(Vector3(1.02, 0.50, 0.035), 0.014, 1).pop()
	for y: float in [0.85, 0.47]:
		k.paint(SNOW, 0.08).push(Vector3(0, y, 0.785)).rbox(Vector3(1.02, 0.035, 0.03), 0.008, 1).pop()
	for i in 3:
		flake(k, Vector3(-0.33 + i * 0.33, 0.66, 0.80), 0.115, SNOW if i != 1 else F.HONEY)
	for i in 10:
		k.paint([SNOW, c2.lerp(F.CREAM, 0.2)][i % 2], 0.15).push(Vector3(-0.46 + i * 0.102, 0.375, 0.775)).sph(Vector3(0.022, 0.055, 0.018), 6, 5).pop()
	for s: float in [-1.0, 1.0]:      # Tannenzweig mit Beeren links und rechts
		for i in 4:
			k.paint(PINE.lightened(0.05 * (i % 2)), 0.05).push(Vector3(s * (0.60 + i * 0.085), 0.80 - i * 0.025, 0.76), Vector3(20, 0, s * (-20 - i * 14))).sph(Vector3(0.11, 0.05, 0.06), 7, 4).pop()
		k.paint(CRAN, 0.7)
		for i in 3:
			k.push(Vector3(s * (0.63 + i * 0.075), 0.79 - 0.03 * (i % 2), 0.82)).ball(0.032, 6).pop()


## Bretterdach unter einer dicken Schneedecke, vorn Wimpel, Eiszapfen und Lichter.
static func awning(k: MeshKit, y: float, c1: Color, _c2: Color) -> void:
	c1 = c1.lerp(F.CREAM, 0.08)
	for x: float in [-0.84, 0.84]:
		for z: float in [-0.76, 0.76]:
			var h := y - 0.02 + (0.16 if z < 0 else -0.02)
			k.paint(LOG, 0.12).push(Vector3(x, 0.08, z)).cyl(0.062, h, 0.02, 8).pop()
	for i in 7:
		k.paint(LOG2.lightened(0.05 * (i % 3)), 0.12).push(Vector3(-0.96 + i * 0.32, y + 0.10, 0.02), Vector3(6.5, 0, 0)).rbox(Vector3(0.315, 0.07, 2.16), 0.02, 1).pop()
	pillow(k, Vector3(0, y + 0.11, 0.02), Vector3(2.24, 0.20, 2.18), Vector3(6.5, 0, 0))
	eaves(k, Vector3(-1.06, y + 0.06, 1.12), Vector3(1.06, y + 0.06, 1.12), 11)
	for s: float in [-1.0, 1.0]:
		eaves(k, Vector3(s * 1.11, y + 0.09, 0.95), Vector3(s * 1.11, y + 0.26, -0.95), 8, 0.9, false)
	for i in 9:                        # Stoffwimpel in der Farbe der Bude
		k.paint(c1 if i % 2 == 0 else F.CREAM, 0.1).push(Vector3(-0.88 + i * 0.22, y + 0.02, 1.02)).prism(PackedVector2Array([Vector2(-0.10, 0), Vector2(0, -0.22), Vector2(0.10, 0)]), 0.025).pop()
	lights(k, Vector3(-0.96, y - 0.07, 1.13), Vector3(0.96, y - 0.07, 1.13), 0.10, 9, 0.042)


static func booth(k: MeshKit, c1: Color, c2: Color) -> void:
	c1 = {0: SKYE, 1: CRAN, 2: PINE}[int(c1.h * 5.0) % 3]
	c2 = c2.lerp(F.CREAM, 0.25)
	k.paint(LOG2.lightened(0.1), 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.9, 0.1, 3.9), 0.05).pop()
	logs(k, Vector3(0, 0.1, -1.7), Vector3(5.4, 2.6, 0.24), 8)
	for s: float in [-1.0, 1.0]:
		logs(k, Vector3(s * 2.65, 0.1, -0.4), Vector3(0.24, 2.6, 2.8), 8)
		k.paint(LOG, 0.12).push(Vector3(s * 2.67, 0.1, 1.05)).cyl(0.15, 2.75, 0.03, 10).pop()
		wreath(k, Vector3(s * 2.67, 1.75, 1.22), 0.30)
	logs(k, Vector3(0, 0.1, 0.98), Vector3(5.2, 0.84, 0.18), 3, LOG.lightened(0.08))
	k.paint(CUT, 0.4).push(Vector3(0, 0.95, 0.95)).rbox(Vector3(5.5, 0.1, 0.5), 0.05).pop()
	k.paint(c1, 0.08).push(Vector3(0, 0.62, 1.10)).rbox(Vector3(3.6, 0.56, 0.05), 0.02, 1).pop()
	for i in 7:
		flake(k, Vector3(-1.5 + i * 0.5, 0.64, 1.135), 0.17, [SNOW, c2][i % 2])
	for i in 18:
		k.paint([SNOW, c1][i % 2], 0.1).push(Vector3(-1.7 + i * 0.2, 0.30, 1.10)).sph(Vector3(0.035, 0.08, 0.03), 6, 5).pop()
	for i in 11:
		k.paint(LOG2.lightened(0.05 * (i % 3)), 0.12).push(Vector3(-2.75 + i * 0.55, 2.85, -0.25), Vector3(8, 0, 0)).rbox(Vector3(0.54, 0.08, 3.3), 0.03, 1).pop()
	ModelsMore.seal(k, ModelsMore.slope(2.85, -0.25, 8.0, 0.04), 2.7, 2.65, -1.7, 0.98, LOG2, LOG2)
	pillow(k, Vector3(0, 2.86, -0.25), Vector3(6.2, 0.30, 3.45), Vector3(8, 0, 0))
	eaves(k, Vector3(-3.0, 2.72, 1.46), Vector3(3.0, 2.72, 1.46), 19, 1.35)
	for i in 14:
		k.paint(c1 if i % 2 == 0 else F.CREAM, 0.1).push(Vector3(-2.6 + i * 0.4, 2.58, 1.34)).prism(PackedVector2Array([Vector2(-0.18, 0), Vector2(0, -0.42), Vector2(0.18, 0)]), 0.04).pop()
	lights(k, Vector3(-2.6, 2.24, 1.10), Vector3(2.6, 2.24, 1.10), 0.10, 20, 0.055)


## Eingang der Bahnen: Bohlen, Strickseil an Holzpfosten mit Schneemütze.
static func queue(k: MeshKit, w: int, d: int, c1: Color, c2: Color) -> void:
	var hw := w * 1.0
	var zf := d * 1.0
	k.paint(Color("cfd9e6"), 0.12).push(Vector3(0, 0.04, zf - 1.0)).rbox(Vector3(w * 2 - 0.12, 0.08, 1.9), 0.04, 1).pop()
	for i in 7:
		k.paint(LOG.lightened(0.04 * (i % 3)), 0.55).push(Vector3(0, 0.09, zf - 1.83 + i * 0.275)).rbox(Vector3(2.3, 0.07, 0.25), 0.03, 1).pop()
	for s: float in [-1.0, 1.0]:
		var last := Vector3.ZERO
		var n := int((hw - 1.3) / 1.5) + 1
		for i in n + 1:
			var p := Vector3(s * lerpf(1.25, hw - 0.35, float(i) / n), 0.06, zf - 0.62)
			k.paint(LOG, 0.12).push(p).cyl(0.075, 0.66, 0.02, 8).pop()
			k.paint(SNOW, 0.12).push(p + Vector3(0, 0.68, 0)).sph(Vector3(0.12, 0.085, 0.12), 10, 6).pop()
			if i > 0:
				for j in 8:
					var t := (j + 0.5) / 8.0
					var q := (last + Vector3.UP * 0.54).lerp(p + Vector3.UP * 0.54, t) - Vector3(0, sin(t * PI) * 0.16, 0)
					var q2 := (last + Vector3.UP * 0.54).lerp(p + Vector3.UP * 0.54, t + 0.07) - Vector3(0, sin((t + 0.07) * PI) * 0.16, 0)
					k.paint([c1, SNOW, c2, SNOW][j % 4], 0.08).push(q, Vector3(0, 0, rad_to_deg(atan2(q2.y - q.y, absf(q2.x - q.x))) * signf(q2.x - q.x))).sph(Vector3(last.distance_to(p) / 13.0, 0.052, 0.052), 7, 5).pop()
			last = p


# --- Leute ---------------------------------------------------------------------------------------------------------

## Helfer: Strickmütze, Schal und Steppweste.
static func _crew(o: Dictionary) -> void:
	for e: Array in [["cleaner", PINE, CRAN], ["mechanic", Color("d9862f"), SKYE], ["guard", SKYE, F.HONEY], ["watch", Color("574a94"), CRAN]]:
		var k: MeshKit = o["staff_" + e[0]]
		ModelsFolk.strip(k, Vector2(5, 6))
		if e[0] == "cleaner":
			ModelsFolk.strip(k, Vector2(0, 6))
		var from := k.v.size()
		k.part = Vector2(5, 6)
		k.push(Vector3(0, 0.90, 0))
		cap(k, e[1], 0.262)
		k.pop()
		k.part = Vector2(0, 6)
		if e[0] != "watch":
			k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.88))
			for s: float in [-1.0, 1.0]:       # Steppweste: Wulst über Wulst, vorn offen
				for r in 4:
					var pts := []
					for i in 9:
						var a := s * lerpf(0.34, PI, i / 8.0)
						var q: float = [0.222, 0.214, 0.200, 0.172][r]
						pts.push_back(Vector3(sin(a) * q, 0.405 + r * 0.062, cos(a) * q))
					k.paint(e[1].lightened(0.05 * (r % 2)), 0.25).tube(pts, 0.036, 6)
			k.pop()
		k.paint(e[2], 0.08).push(Vector3(0, 0.642, 0.0), Vector3(8, 0, 0)).torus(0.150, 0.052, 18, 7).pop()
		k.push(Vector3(0.085, 0.53, 0.185), Vector3(-10, 0, 8)).rbox(Vector3(0.10, 0.22, 0.045), 0.02, 1).pop()
		k.paint(SNOW, 0.08).push(Vector3(0.098, 0.45, 0.212), Vector3(-10, 0, 8)).rbox(Vector3(0.105, 0.03, 0.045), 0.008, 1).pop()
		ModelsFolk.fit(k, from)


# --- Essen und Trinken ----------------------------------------------------------------------------------------------

static func _waffle(k: MeshKit, r: float, c := Color("e8ad5c")) -> void:
	k.paint(c, 0.62).rbox(Vector3(r * 1.9, r * 1.6, r * 0.24), r * 0.11, 2)
	for x in 4:
		for y in 3:
			k.paint(c.darkened(0.24), 0.62).push(Vector3((x - 1.5) * r * 0.43, (y - 1) * r * 0.46, 0))
			F._slat(k, Vector3.ZERO, Vector3(r * 0.32, r * 0.35, r * 0.25))
			k.pop()


## Tasse mit Strickhülle, oben heißer Inhalt. h = Höhe.
static func mug(k: MeshKit, h: float, c: Color, drink: Color, foam := true) -> void:
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * h)
	k.paint(F.CREAM, 0.6).lathe([Vector2(0, 0), Vector2(0.36, 0), Vector2(0.44, 0.08), Vector2(0.47, 0.98), Vector2(0.43, 1.0), Vector2(0.41, 0.86), Vector2(0, 0.86)], 18)
	k.paint(drink, 0.8).push(Vector3(0, 0.885, 0)).cyl(0.42, 0.02, 0.005, 18).pop()
	k.paint(c, 0.08).lathe([Vector2(0.45, 0.16), Vector2(0.495, 0.20), Vector2(0.505, 0.68), Vector2(0.47, 0.72)], 18)
	for i in 10:
		var a := TAU * i / 10
		k.paint(SNOW, 0.08).push(Vector3(cos(a) * 0.505, 0.44, sin(a) * 0.505), Vector3(0, -rad_to_deg(a), 0)).push(Vector3.ZERO, Vector3(45, 0, 0)).rbox(Vector3(0.03, 0.15, 0.15), 0.01, 1).pop().pop()
	k.paint(F.CREAM, 0.6).tube([Vector3(0.45, 0.78, 0), Vector3(0.74, 0.76, 0), Vector3(0.76, 0.36, 0), Vector3(0.45, 0.26, 0)], 0.065, 7)
	if foam:
		for i in 5:
			var a := i * 2.4
			k.paint([SNOW, Color("ffd6e2")][i % 2], 0.1).push(Vector3(cos(a) * 0.20, 0.96, sin(a) * 0.20), Vector3(i * 20, i * 40, 0)).rbox(Vector3(0.20, 0.16, 0.20), 0.05, 1).pop()
	k.pop()


static func _soup(k: MeshKit, r: float, c: Color) -> void:
	k.paint(c, 0.6).lathe([Vector2(0, 0), Vector2(r * 0.55, 0), Vector2(r * 0.95, r * 0.45), Vector2(r, r * 0.75), Vector2(r * 0.92, r * 0.77), Vector2(r * 0.88, r * 0.62), Vector2(0, r * 0.62)], 18)
	k.paint(Color("ec9a3f"), 0.7).push(Vector3(0, r * 0.62, 0)).cyl(r * 0.89, r * 0.04, r * 0.01, 18).pop()
	for i in 8:
		var a := i * 2.4
		var q := r * (0.22 + 0.07 * i)
		k.paint([Color("7dbb5a"), Color("f0703f"), F.CREAM][i % 3], 0.4).push(Vector3(cos(a) * q, r * 0.68, sin(a) * q), Vector3(0, i * 40, 0)).rbox(Vector3(r * 0.17, r * 0.08, r * 0.17), r * 0.03, 1).pop()


static func _food(o: Dictionary) -> void:
	# Kakao dampft in einer Tasse mit Strickhülle, statt Slush gibt es Beerenpunsch
	for e: Array in [["shop_cocoa", LOG2, Color("6e4128"), CRAN], ["shop_slush", CRAN, Color("a52c4c"), SKYE]]:
		var k := MeshKit.new()
		ModelsMore._stand(k, e[1], F.CREAM, e[1])
		k.push(Vector3(0, 2.12, 0))
		mug(k, 1.15, e[3], e[2], e[0] == "shop_cocoa")
		if e[0] == "shop_slush":
			for i in 7:
				var a := i * 2.4
				k.paint([Color("7c3f8f"), CRAN.lightened(0.1), Color("4b5fae")][i % 3], 0.7).push(Vector3(cos(a) * 0.07 * sqrt(i) * 1.7, 1.06, sin(a) * 0.07 * sqrt(i) * 1.7)).ball(0.12, 9).pop()
			k.paint(Color("8a5a3a"), 0.2).rod(Vector3(0.22, 0.95, 0.05), Vector3(0.42, 1.72, 0.0), 0.055, 8)
		for i in 3:                        # Dampf
			k.paint(SNOW, 0.05).tube([Vector3(-0.2 + i * 0.2, 1.25, -0.12), Vector3(-0.12 + i * 0.2, 1.45, -0.12), Vector3(-0.24 + i * 0.2, 1.65, -0.12), Vector3(-0.16 + i * 0.2, 1.85, -0.12)], [0.02, 0.045, 0.035, 0.005], 6)
		k.pop()
		o[e[0]] = k
	var k := MeshKit.new()                 # Waffelbude
	ModelsMore._stand(k, F.HONEY, CRAN, F.HONEY)
	k.push(Vector3(0, 2.98, 0.05), Vector3(-8, 0, 0))
	_waffle(k, 0.84)
	k.paint(SNOW, 0.1).push(Vector3(0, 0.12, 0.17)).sph(Vector3(0.30, 0.22, 0.12), 12, 8).pop().push(Vector3(0.02, 0.28, 0.19)).sph(Vector3(0.17, 0.15, 0.10), 10, 7).pop()
	for i in 5:
		k.paint([CRAN, Color("4b5fae")][i % 2], 0.7).push(Vector3([-0.28, 0.27, 0.0, -0.14, 0.18][i], [0.02, 0.05, 0.46, -0.08, -0.10][i], 0.24)).ball(0.085, 8).pop()
	k.pop()
	o["shop_donut"] = k
	k = MeshKit.new()                      # Suppenküche
	ModelsMore._stand(k, PINE, F.HONEY, PINE)
	k.push(Vector3(0, 2.18, 0))
	k.paint(SKYE, 0.7).lathe([Vector2(0, 0), Vector2(0.42, 0), Vector2(0.66, 0.24), Vector2(0.70, 0.56), Vector2(0.62, 0.78), Vector2(0.68, 0.84), Vector2(0.60, 0.86), Vector2(0.56, 0.74), Vector2(0, 0.74)], 24)
	k.paint(Color("ec9a3f"), 0.8, 0.1).push(Vector3(0, 0.75, 0)).cyl(0.58, 0.03, 0.01, 24).pop()
	for i in 10:
		var a := i * 2.4
		k.paint([Color("7dbb5a"), Color("f0703f"), F.CREAM][i % 3], 0.4).push(Vector3(cos(a) * (0.12 + i * 0.04), 0.80, sin(a) * (0.12 + i * 0.04)), Vector3(0, i * 40, 0)).rbox(Vector3(0.14, 0.08, 0.14), 0.03, 1).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(IRON, 0.7).push(Vector3(s * 0.72, 0.58, 0), Vector3(90, 0, 0)).torus(0.11, 0.03, 12, 5).pop()
	k.paint(LOG, 0.2).rod(Vector3(0.1, 0.7, 0.1), Vector3(0.62, 1.55, -0.12), 0.045, 7)
	for i in 3:
		k.paint(SNOW, 0.05).tube([Vector3(-0.3 + i * 0.25, 0.95, 0), Vector3(-0.2 + i * 0.25, 1.15, 0), Vector3(-0.34 + i * 0.25, 1.35, 0), Vector3(-0.24 + i * 0.25, 1.58, 0)], [0.02, 0.05, 0.04, 0.005], 6)
	k.pop()
	o["shop_fruit"] = k
	for n in 3:                            # und dasselbe in der Hand
		for what: String in ["held_", "toss_"]:
			for id: String in ["donut", "fruit", "cup"]:
				var key := "%s%s%s" % [what, id, str(n + 1) if what == "held_" or n != 1 else ""]
				if not o.has(key):
					continue
				k = MeshKit.new()
				if what == "held_":
					ModelsMore._hand(k)
				var s: float = [0.75, 1.0, 1.42][n]
				match id:
					"donut":
						if n == 2:
							for i in 3:
								k.push(Vector3(0, 0.03 + i * 0.05, 0), Vector3(90, i * 24, 0))
								_waffle(k, 0.105)
								k.pop()
							k.paint(SNOW, 0.1).push(Vector3(0, 0.17, 0)).sph(Vector3(0.05, 0.04, 0.05), 9, 6).pop()
							k.paint(CRAN, 0.7).push(Vector3(0, 0.215, 0)).ball(0.022, 7).pop()
						else:
							k.push(Vector3(0, 0.085 * s, 0))
							_waffle(k, 0.10 * s)
							k.pop()
					"fruit":
						k.push(Vector3(0, -0.02, 0))
						_soup(k, 0.098 * s, [CRAN, SKYE, PINE][n])
						k.pop()
						k.paint(LOG, 0.2).rod(Vector3(0.02, 0.05, 0), Vector3(0.09, 0.06 + 0.13 * s, -0.02), 0.009, 5)
					"cup":
						k.push(Vector3(0, -0.05, 0))
						mug(k, 0.155 * s, [CRAN, SKYE, PINE][n], Color("6e4128"), n > 0)
						k.pop()
				if what == "held_":
					ModelsFolk.fit(k, 0)
				o[key] = k


# --- Dienste -------------------------------------------------------------------------------------------------------

static func _service(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Pflasterhütte
	k.paint(LOG2.lightened(0.1), 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.94, 0.1, 1.94), 0.04).pop()
	logs(k, Vector3(0, 0.09, -0.1), Vector3(1.58, 1.70, 1.36), 8, LOG.lightened(0.1))
	pillow(k, Vector3(0, 1.76, -0.08), Vector3(2.0, 0.26, 1.80))
	eaves(k, Vector3(-0.92, 1.80, 0.80), Vector3(0.92, 1.80, 0.80), 9)
	var g := Color("3fa06a")
	k.push(Vector3(0, 2.40, 0.0), Vector3(0, 0, 14))
	k.paint(Color("f7a3a0"), 0.65).rbox(Vector3(1.55, 0.62, 0.20), 0.28, 4)
	k.paint(Color("fff1ea"), 0.65).rbox(Vector3(0.56, 0.56, 0.26), 0.07, 2)
	for i in 4:
		k.paint(Color("d9706e"), 0.2).push(Vector3([-0.55, -0.40, 0.40, 0.55][i], [0.1, -0.12, 0.12, -0.1][i], 0.10)).sph(Vector3(0.04, 0.04, 0.02), 8, 5).pop()
	k.pop()
	k.push(Vector3(0, 0.10, 0.60))
	k.paint(CUT, 0.2).prism(_arch(0.40, 1.24), 0.07)
	k.paint(g, 0.3).push(Vector3(0, 0, 0.02)).prism(_arch(0.32, 1.12), 0.07).pop()
	k.pop()
	k.push(Vector3(0, 1.50, 0.63)).paint(Color.WHITE, 0.4).rbox(Vector3(0.40, 0.40, 0.06), 0.08, 2)
	k.paint(g, 0.5, 0.2).push(Vector3(0, 0, 0.035)).rbox(Vector3(0.28, 0.10, 0.04), 0.03, 1).pop().push(Vector3(0, 0, 0.035)).rbox(Vector3(0.10, 0.28, 0.04), 0.03, 1).pop()
	k.pop()
	for s: float in [-1.0, 1.0]:
		lantern(k, Vector3(s * 0.64, 1.10, 0.74), 0.7)
	o["shop_firstaid"] = k
	k = MeshKit.new()                      # Parkplan
	k.paint(SNOW, 0.1).cyl(0.92, 0.1, 0.03, 20)
	for s: float in [-1.0, 1.0]:
		k.paint(LOG, 0.12).push(Vector3(s * 0.74, 0.08, 0)).cyl(0.11, 2.10, 0.02, 10).pop()
	k.paint(LOG2, 0.12).push(Vector3(0, 1.28, 0)).rbox(Vector3(1.40, 1.22, 0.12), 0.05, 2).pop()
	k.paint(Color("eaf4fb"), 0.1).push(Vector3(0, 1.28, 0.065)).rbox(Vector3(1.24, 1.06, 0.03), 0.02, 1).pop()
	k.paint(SKYE, 0.3).tube([Vector3(-0.45, 0.95, 0.09), Vector3(-0.25, 1.22, 0.09), Vector3(0.02, 1.12, 0.09), Vector3(0.18, 1.42, 0.09), Vector3(0.44, 1.56, 0.09)], 0.022, 5)
	for e: Array in [[-0.45, 0.95, PINE], [0.02, 1.12, F.HONEY], [0.44, 1.56, CRAN], [-0.30, 1.60, PINE], [0.36, 1.02, PINE]]:
		k.paint(e[2], 0.5).push(Vector3(e[0], e[1], 0.09)).sph(Vector3(0.07, 0.07, 0.03), 10, 6).pop()
	pillow(k, Vector3(0, 2.10, 0), Vector3(1.98, 0.20, 0.52))
	eaves(k, Vector3(-0.90, 2.14, 0.24), Vector3(0.90, 2.14, 0.24), 8, 0.8)
	k.paint(SKYE, 0.65, 0.15).push(Vector3(0, 2.62, 0), Vector3(90, 0, 0)).push(Vector3(0, -0.06, 0)).cyl(0.32, 0.12, 0.04, 22).pop().pop()
	k.paint(CUT, 0.7).push(Vector3(0, 2.62, 0), Vector3(90, 0, 0)).torus(0.32, 0.04, 22, 6).pop()
	k.paint(Color.WHITE, 0.6, 0.3).push(Vector3(0, 2.57, 0.075)).rbox(Vector3(0.09, 0.24, 0.04), 0.02, 1).pop().push(Vector3(0, 2.76, 0.075)).ball(0.055, 10).pop()
	o["shop_info"] = k
	k = MeshKit.new()                      # Kübel mit geschmückter Tanne
	k.paint(LOG, 0.12)
	for i in 12:
		var a := TAU * i / 12
		k.paint(LOG.darkened(0.06 * (i % 3)), 0.12).push(Vector3(cos(a) * 0.30, 0, sin(a) * 0.30)).cyl(0.085, 0.46 + 0.03 * (i % 2), 0.02, 7).pop()
	k.paint(IRON, 0.6).push(Vector3(0, 0.14, 0)).torus(0.375, 0.022, 20, 5).pop().push(Vector3(0, 0.36, 0)).torus(0.375, 0.022, 20, 5).pop()
	k.paint(SNOW, 0.1).push(Vector3(0, 0.44, 0)).sph(Vector3(0.33, 0.10, 0.33), 14, 6).pop()
	fir(k, Vector3(0, 0.42, 0), 0.62, true)
	o["deco_planter"] = k


# --- Klo, Tor, Zaun, Kasse -----------------------------------------------------------------------------------------

## Iglukuppel aus versetzten Schneeblöcken, p = Mitte unten. to: bis zu welchem Winkel (90 = ganz zu)
static func igloo(k: MeshKit, p: Vector3, r: float, rows := 5, squash := 1.0) -> void:
	k.push(p)
	for i in rows:
		var a0 := deg_to_rad(90.0 * i / rows)
		var a1 := deg_to_rad(90.0 * (i + 1) / rows)
		var n := maxi(6, int(14.0 * cos(a0)))
		k.push(Vector3.ZERO, Vector3(0, i * 180.0 / n, 0))
		k.gloss = 0.84
		k.lathe([Vector2(cos(a0) * r, sin(a0) * r * squash), Vector2(cos((a0 + a1) * 0.5) * r * 1.02, sin((a0 + a1) * 0.5) * r * 1.02 * squash), Vector2(cos(a1) * r, sin(a1) * r * squash)], n, [SNOW, ICE2.lerp(SNOW, 0.15)])
		k.pop()
		if i > 0:
			k.paint(ICE.lerp(SKYE, 0.12), 0.84).push(Vector3(0, sin(a0) * r * squash, 0)).torus(cos(a0) * r, r * 0.014, 24, 4).pop()
	k.pop()


static func _toilet(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(LOG2.lightened(0.1), 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.05).pop()
	k.paint(ICE2.lerp(SNOW, 0.4), 0.3).push(Vector3(0, 0.95, -0.52)).rbox(Vector3(1.74, 1.8, 0.70), 0.16, 3).pop()
	for x: float in [-0.79, 0.0, 0.79]:
		for i in 5:                        # Wände aus Schneeblöcken
			k.paint([SNOW, ICE2][i % 2], 0.3).push(Vector3(x, 0.27 + i * 0.35, 0.24)).rbox(Vector3(0.17, 0.34, 1.04), 0.06, 1).pop()
	k.paint(SNOW, 0.2).push(Vector3(0, 1.74, 0.16)).rbox(Vector3(1.80, 0.30, 1.24), 0.13, 3).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("e4f4fb"), 0.3).lit(0.85).push(Vector3(s * 0.4, 0.95, -0.17)).rbox(Vector3(0.66, 1.4, 0.04), 0.01, 1).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.1, 0.12)).cyl(0.15, 0.34, 0.04, 14, 0.19).pop()
		k.paint([M.PINK, M.BLUE][int(s > 0)], 0.6).push(Vector3(s * 0.4, 0.47, 0.12), Vector3(90, 0, 0)).torus(0.13, 0.04, 16, 6).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.62, -0.08)).rbox(Vector3(0.34, 0.34, 0.14), 0.04, 1).pop()
	igloo(k, Vector3(0, 1.84, -0.14), 0.92, 5, 0.92)
	k.paint(CRAN, 0.1).push(Vector3(0, 2.60, -0.14)).lathe([Vector2(0.40, 0), Vector2(0.34, 0.14), Vector2(0.18, 0.28), Vector2(0, 0.32)], 14).pop()
	k.paint(SNOW, 0.08).push(Vector3(0, 2.60, -0.14)).torus(0.40, 0.075, 18, 6).pop().push(Vector3(0, 2.96, -0.14)).ball(0.13, 9).pop()
	eaves(k, Vector3(-0.84, 1.66, 0.80), Vector3(0.84, 1.66, 0.80), 9, 0.9)
	lantern(k, Vector3(0, 1.26, 0.88), 0.62)
	o["shop_toilet"] = k


## Eiskristall, unten bei p.
static func shard(k: MeshKit, p: Vector3, h: float, r: float, tilt := Vector3.ZERO, c := ICE) -> void:
	k.push(p, tilt).paint(c, 0.95, 0.12).lathe([Vector2(r * 0.8, 0), Vector2(r, h * 0.62), Vector2(0, h)], 6).pop()


static func _gate(o: Dictionary) -> void:
	var k := MeshKit.new()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 3.2, 0, 0))
		k.paint(SNOW, 0.12).push(Vector3(0, 0.1, 0)).sph(Vector3(1.55, 0.42, 1.55), 18, 7).pop()
		for i in 9:                        # Turm aus Eisblöcken
			var n := 10
			var r := 0.98 - i * 0.012
			k.push(Vector3(0, 0.2 + i * 0.5, 0), Vector3(0, i * 18, 0))
			k.gloss = 0.9
			k.lathe([Vector2(r - 0.05, 0), Vector2(r, 0.06), Vector2(r, 0.44), Vector2(r - 0.05, 0.5)], n, [ICE, ICE2, ICE.lerp(SKYE, 0.18), ICE2])
			k.pop()
		k.paint(SNOW, 0.12).push(Vector3(0, 4.72, 0)).lathe([Vector2(0, 0), Vector2(1.12, 0), Vector2(1.22, 0.14), Vector2(1.10, 0.32), Vector2(0, 0.42)], 22).pop()
		for i in 12:
			var a := TAU * i / 12
			var l := 0.36 + 0.16 * sin(i * 3.1)
			k.paint(ICE2, 0.95, 0.12).push(Vector3(cos(a) * 1.10, 4.76 - l, sin(a) * 1.10)).lathe([Vector2(0, 0), Vector2(0.03, l * 0.5), Vector2(0.07, l)], 6).pop()
		shard(k, Vector3(0, 4.9, 0), 2.7, 0.50, Vector3.ZERO, ICE)
		for i in 5:
			var a := TAU * i / 5
			shard(k, Vector3(cos(a) * 0.5, 4.9, sin(a) * 0.5), 1.2 + 0.3 * (i % 2), 0.26, Vector3(sin(a) * 18, 0, -cos(a) * 18), [ICE2, SKYE.lightened(0.35)][i % 2])
		flake(k, Vector3(0, 7.95, 0), 0.42, SNOW, 0.0, 0.5)
		for f: float in [1.0, -1.0]:       # warmes Fenster
			k.push(Vector3(0, 1.9, 0), Vector3(0, 0 if f > 0 else 180, 0))
			k.paint(CUT, 0.2).push(Vector3(0, 0, 0.92)).prism(_arch(0.42, 1.24), 0.14).pop()
			k.paint(F.GLOW, 0.5, 1.1).push(Vector3(0, 0.09, 0.96)).prism(_arch(0.31, 1.04), 0.14).pop()
			k.paint(CUT, 0.2).push(Vector3(0, 0.55, 1.05)).rbox(Vector3(0.62, 0.05, 0.05), 0.01, 1).pop().push(Vector3(0, 0.58, 1.05)).rbox(Vector3(0.05, 1.0, 0.05), 0.01, 1).pop()
			pillow(k, Vector3(0, -0.06, 1.02), Vector3(1.0, 0.16, 0.3))
			k.pop()
		fir(k, Vector3(s * 1.55, 0, 1.0), 1.25, true)
		k.pop()
	for i in 19:                           # Bogen aus Eisblöcken
		var a := lerpf(-0.12, PI + 0.12, i / 18.0)
		k.paint([ICE, ICE2, ICE.lerp(SKYE, 0.25)][i % 3], 0.92, 0.05).push(Vector3(-cos(a) * 2.10, 3.0 + sin(a) * 1.75, 0), Vector3(0, 0, -rad_to_deg(a))).rbox(Vector3(0.62, 0.36, 0.86), 0.07, 1).pop()
	k.paint(ICE2, 0.9).push(Vector3(0, 5.30, -0.02)).rbox(Vector3(5.2, 0.9, 0.62), 0.14, 2).pop()
	k.paint(SNOW, 0.3, 0.12).push(Vector3(0, 6.05, 0.05)).rbox(Vector3(6.2, 1.35, 0.3), 0.3, 3).pop()
	k.paint(CRAN, 0.15).push(Vector3(0, 6.05, 0)).rbox(Vector3(6.55, 1.7, 0.28), 0.4, 3).pop()
	pillow(k, Vector3(0, 6.80, 0), Vector3(6.4, 0.34, 0.62))
	eaves(k, Vector3(-3.0, 6.86, 0.24), Vector3(3.0, 6.86, 0.24), 14, 1.1, false)
	for x: float in [-1.0, 1.0]:
		lantern(k, Vector3(x * 1.1, 3.95, 0.0), 1.6)
	lights(k, Vector3(-2.3, 5.05, 0.5), Vector3(2.3, 5.05, 0.5), 0.30, 16, 0.075)
	o["world_gate"] = k


static func _fence(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Rundholzzaun mit Schneemützen
	for x: float in [-0.95, -0.05]:
		k.paint(LOG, 0.12).push(Vector3(x, 0, 0.03)).cyl(0.085, 0.74, 0.02, 7).pop()
		k.paint(SNOW, 0.1).push(Vector3(x, 0.76, 0.03)).sph(Vector3(0.125, 0.085, 0.125), 8, 5).pop()
	for y: float in [0.26, 0.52]:
		k.paint(LOG.darkened(0.06), 0.12).push(Vector3(0, y, 0.03), Vector3(0, 0, 90)).push(Vector3(0, -1.0, 0)).cyl(0.052, 2.0, 0.0, 6).pop().pop()
		k.paint(SNOW, 0.1).push(Vector3(0, y + 0.055, 0.03)).rbox(Vector3(2.0, 0.05, 0.10), 0.022, 1).pop()
	o["world_fence"] = k


static func _desk(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Kassenhütte
	k.paint(LOG2.lightened(0.1), 0.1).push(Vector3(0, 0.06, 0)).rbox(Vector3(2.3, 0.12, 2.0), 0.06, 2).pop()
	logs(k, Vector3(0, 0.1, 0.1), Vector3(1.92, 0.86, 1.30), 4)
	for i in 4:
		flake(k, Vector3(-0.66 + i * 0.44, 0.54, 0.80), 0.17, [SNOW, F.HONEY][i % 2])
	k.paint(CUT, 0.4).push(Vector3(0, 0.99, 0.42)).rbox(Vector3(2.16, 0.1, 0.92), 0.05, 2).pop()
	logs(k, Vector3(0, 0.95, -0.72), Vector3(1.92, 1.45, 0.14), 6)
	for x: float in [-0.95, 0.95]:
		k.paint(LOG, 0.12).push(Vector3(x, 1.0, 0.72)).cyl(0.07, 1.45, 0.01, 9).pop()
		k.paint(LOG, 0.12).push(Vector3(x, 0.1, -0.72)).cyl(0.07, 2.4, 0.01, 9).pop()
		lantern(k, Vector3(x * 1.25, 1.95, 0.95), 0.85)
	k.push(Vector3(0, 2.42, 0))            # spitzes Dach, dick verschneit
	k.paint(LOG2, 0.12).lathe([Vector2(1.55, 0), Vector2(1.55, 0.08), Vector2(0.1, 1.25), Vector2(0, 1.25)], 10)
	k.paint(SNOW, 0.12).lathe([Vector2(1.52, 0.06), Vector2(1.60, 0.16), Vector2(1.46, 0.36), Vector2(0.78, 0.92), Vector2(0.22, 1.42), Vector2(0, 1.50)], 16)
	k.pop()
	for i in 12:
		var a := TAU * i / 12
		var l := 0.22 + 0.10 * sin(i * 3.1)
		k.paint(ICE2, 0.95, 0.12).push(Vector3(cos(a) * 1.5, 2.46 - l, sin(a) * 1.5)).lathe([Vector2(0, 0), Vector2(0.02, l * 0.5), Vector2(0.045, l)], 6).pop()
	flake(k, Vector3(0, 4.22, 0), 0.30, F.GOLD, 0.0, 0.4)
	k.paint(M.SUN, 0.65, 0.15).push(Vector3(0, 2.74, 1.38), Vector3(-10, 0, 0)).rbox(Vector3(1.9, 0.62, 0.12), 0.1, 2).pop()
	for s: float in [-1.0, 1.0]:
		wreath(k, Vector3(s * 0.98, 2.74, 1.44), 0.20)
	k.paint(M.CORAL, 0.6).push(Vector3(-0.72, 1.12, 0.5), Vector3(0, 0, 90)).cyl(0.13, 0.12, 0.02, 14).pop()
	o["desk_booth"] = k
	k = MeshKit.new()
	k.paint(LOG, 0.12).cyl(0.11, 1.0, 0.02, 9)
	for i in 3:
		k.paint([CRAN, SNOW][i % 2], 0.08).push(Vector3(0, 0.62 + i * 0.075, 0)).torus(0.11, 0.045, 14, 6).pop()
	k.paint(SNOW, 0.12).push(Vector3(0, 1.04, 0)).sph(Vector3(0.18, 0.14, 0.18), 12, 7).pop()
	o["desk_post"] = k


# --- Bank, Laterne, Yeti, Beet ---------------------------------------------------------------------------------------

static func _street(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Schlittenbank mit Decke
	for s: float in [-1.0, 1.0]:
		k.paint(LOG2, 0.3).tube([Vector3(s * 0.62, 0.05, -0.34), Vector3(s * 0.62, 0.04, 0.24), Vector3(s * 0.62, 0.12, 0.42), Vector3(s * 0.62, 0.28, 0.44), Vector3(s * 0.62, 0.33, 0.36)], 0.045, 7)
		for z: float in [-0.22, 0.16]:
			k.rod(Vector3(s * 0.62, 0.05, z), Vector3(s * 0.62, 0.36, z), 0.04, 6)
	for i in 3:
		k.paint(LOG.lightened(0.05 * i), 0.15).push(Vector3(0, 0.39, -0.20 + i * 0.19)).rbox(Vector3(1.6, 0.07, 0.17), 0.03, 1).pop()
	for i in 2:
		k.push(Vector3(0, 0.62 + i * 0.20, -0.33 - i * 0.03), Vector3(-8, 0, 0)).rbox(Vector3(1.6, 0.16, 0.06), 0.028, 1).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(LOG2, 0.15).push(Vector3(s * 0.62, 0.64, -0.35), Vector3(-8, 0, 0)).rbox(Vector3(0.09, 0.62, 0.05), 0.02, 1).pop()
	k.paint(CRAN, 0.62).push(Vector3(0.10, 0.445, 0.0)).rbox(Vector3(0.80, 0.045, 0.60), 0.02, 1).pop()
	k.paint(CRAN, 0.08).push(Vector3(0.10, 0.36, 0.31)).rbox(Vector3(0.80, 0.20, 0.03), 0.012, 1).pop().push(Vector3(0.10, 0.72, -0.30), Vector3(-8, 0, 0)).rbox(Vector3(0.80, 0.56, 0.04), 0.015, 1).pop()
	for i in 3:
		flake(k, Vector3(-0.15 + i * 0.25, 0.74, -0.265), 0.09, SNOW)
	for i in 8:
		k.paint(SNOW, 0.1).push(Vector3(-0.26 + i * 0.103, 0.24, 0.31)).sph(Vector3(0.02, 0.045, 0.016), 5, 4).pop()
	pillow(k, Vector3(0, 0.92, -0.37), Vector3(1.62, 0.09, 0.14))
	o["deco_bench"] = k
	k = MeshKit.new()                      # Laterne mit Kranz und Schneehaube
	k.paint(SNOW, 0.12).push(Vector3(0, 0.02, 0)).sph(Vector3(0.36, 0.16, 0.36), 14, 6).pop()
	k.paint(IRON, 0.6).push(Vector3(0, 0.08, 0)).lathe([Vector2(0.14, 0), Vector2(0.11, 0.16), Vector2(0.055, 0.24), Vector2(0.045, 1.9), Vector2(0.08, 1.98), Vector2(0, 2.1)], 10).pop()
	k.tube([Vector3(-0.42, 2.02, 0), Vector3(-0.22, 2.16, 0), Vector3(0, 2.10, 0), Vector3(0.22, 2.16, 0), Vector3(0.42, 2.02, 0)], 0.032, 7)
	for s: float in [-1.0, 1.0]:
		lantern(k, Vector3(s * 0.42, 1.66, 0), 0.98)
	k.paint(SNOW, 0.12).push(Vector3(0, 2.20, 0)).sph(Vector3(0.13, 0.09, 0.10), 10, 6).pop()
	wreath(k, Vector3(0, 1.45, 0.05), 0.20)
	for i in 6:                            # Zuckerstangenstreifen
		k.paint(CRAN, 0.5).push(Vector3(0, 0.42 + i * 0.13, 0), Vector3(0, 0, 24)).torus(0.050, 0.018, 10, 5).pop()
	o["deco_lamp"] = k
	k = MeshKit.new()                      # Yeti als Müllschlucker, Mund auf derselben Höhe wie beim Müllmonster
	k.paint(FUR, 0.05).lathe([Vector2(0, 0), Vector2(0.40, 0), Vector2(0.47, 0.08), Vector2(0.49, 0.42), Vector2(0.46, 0.80), Vector2(0.42, 0.86)], 20)
	for r in 4:                            # Zotteln
		for i in 15:
			var a := TAU * (i + 0.5 * (r % 2)) / 15
			if cos(a - PI * 0.5) > 0.72 and r in [1, 2]:
				continue
			k.paint(FUR.darkened(0.045 * ((i + r) % 3)), 0.05).push(Vector3(cos(a) * 0.465, 0.12 + r * 0.22, sin(a) * 0.465), Vector3(0, 90 - rad_to_deg(a), 0)).push(Vector3.ZERO, Vector3(14, 0, 0)).lathe([Vector2(0, -0.13), Vector2(0.075, 0.05), Vector2(0.05, 0.14), Vector2(0, 0.16)], 5).pop().pop()
	k.paint(Color("8fc3e6"), 0.2).push(Vector3(0, 0.68, 0.31)).sph(Vector3(0.36, 0.30, 0.17), 18, 11).pop()
	k.paint(Color("33304a"), 0.1).push(Vector3(0, 0.60, 0.40)).sph(Vector3(0.28, 0.16, 0.10), 16, 9).pop()
	k.paint(Color("e88a86"), 0.3).push(Vector3(0, 0.51, 0.455)).sph(Vector3(0.16, 0.06, 0.05), 12, 7).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(SNOW, 0.5).push(Vector3(s * 0.12, 0.485, 0.50)).lathe([Vector2(0.04, 0), Vector2(0, 0.10)], 6).pop()
	k.paint(FUR, 0.05).push(Vector3(0, 0.83, 0)).lathe([Vector2(0.49, 0), Vector2(0.53, 0.07), Vector2(0.42, 0.26), Vector2(0.18, 0.36), Vector2(0, 0.38)], 20).pop()
	for i in 14:
		var a := TAU * i / 14
		k.paint(FUR.darkened(0.045 * (i % 3)), 0.05).push(Vector3(cos(a) * 0.49, 0.90, sin(a) * 0.49), Vector3(0, 90 - rad_to_deg(a), 0)).push(Vector3.ZERO, Vector3(22, 0, 0)).lathe([Vector2(0, -0.10), Vector2(0.07, 0.03), Vector2(0, 0.14)], 5).pop().pop()
	for i in 5:
		k.paint(FUR, 0.05).push(Vector3(-0.10 + i * 0.05, 1.18, 0.02), Vector3(0, 0, 24 - i * 12)).lathe([Vector2(0.045, 0), Vector2(0, 0.17)], 5).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("6e7fa8"), 0.5).tube([Vector3(s * 0.34, 1.02, 0), Vector3(s * 0.50, 1.10, 0), Vector3(s * 0.54, 1.28, 0.02)], [0.07, 0.055, 0.012], 7)
		k.paint(Color.WHITE, 0.62, -0.01).push(Vector3(s * 0.17, 1.06, 0.31)).ball(0.125, 14).pop()
		k.paint(DEEP.darkened(0.4), 0.8, -0.01).push(Vector3(s * 0.16, 1.06, 0.405)).sph(Vector3(0.060, 0.068, 0.04), 12, 8).pop()
		k.paint(Color.WHITE, 0.62, 0.6).push(Vector3(s * 0.16 + 0.022, 1.085, 0.44)).ball(0.018, 6).pop()
		k.paint(FUR, 0.05).tube([Vector3(s * 0.44, 0.66, 0.06), Vector3(s * 0.62, 0.48, 0.12), Vector3(s * 0.60, 0.30, 0.22)], [0.11, 0.10, 0.11], 8)
		k.push(Vector3(s * 0.22, 0.05, 0.30)).sph(Vector3(0.17, 0.09, 0.22), 10, 6).pop()
	k.paint(CRAN, 0.08).push(Vector3(0, 0.90, 0.0)).torus(0.50, 0.055, 24, 6).pop()
	o["deco_bin"] = k
	k = MeshKit.new()                      # Winterbeet: Christrosen und Beeren
	for i in 12:
		var a := TAU * i / 12
		k.paint(Color("9fb0c6").darkened(0.05 * (i % 3)), 0.1).push(Vector3(cos(a) * 0.86, 0.07, sin(a) * 0.86), Vector3(0, -rad_to_deg(a), 0)).rbox(Vector3(0.20, 0.2, 0.42), 0.07, 2).pop()
	k.paint(SNOW, 0.1).push(Vector3(0, 0.05, 0)).lathe([Vector2(0.84, 0.03), Vector2(0.5, 0.16), Vector2(0, 0.22)], 20).pop()
	for i in 13:
		var a := i * 2.4
		var r := 0.20 * sqrt(i)
		var p := Vector3(cos(a) * r, 0.20 - r * 0.10, sin(a) * r)
		k.paint(PINE.lightened(0.06 * (i % 3)), 0.55).push(p).sph(Vector3(0.15, 0.09, 0.15), 8, 5).pop()
		if i % 3 == 0:
			for j in 5:
				k.paint(CRAN, 0.75).push(p + Vector3(cos(j * 1.3) * 0.07, 0.10 + 0.05 * (j % 3), sin(j * 1.3) * 0.07)).ball(0.035, 6).pop()
		else:
			for j in 5:
				var b := TAU * j / 5
				k.paint([Color("fff4f6"), Color("f3c3d4"), Color("c9dcff")][i % 3], 0.62).push(p + Vector3(cos(b) * 0.065, 0.11, sin(b) * 0.065), Vector3(sin(b) * 20, 0, -cos(b) * 20)).sph(Vector3(0.062, 0.02, 0.062), 7, 4).pop()
			k.paint(F.HONEY, 0.65).push(p + Vector3(0, 0.125, 0)).ball(0.032, 6).pop()
	fir(k, Vector3(0, 0.10, 0), 0.42)
	o["deco_flowers"] = k


# --- Hotels ----------------------------------------------------------------------------------------------------------

static func _tunnel(k: MeshKit, p: Vector3, yaw: float, w: float, h: float) -> void:
	k.push(p, Vector3(0, yaw, 0))
	for i in 3:
		k.paint([SNOW, ICE2, SNOW][i], 0.25).push(Vector3(0, 0, -0.30 + i * 0.24)).prism(_arch(w, h), 0.25).pop()
	k.paint(DEEP.darkened(0.35), 0.0).push(Vector3(0, 0, 0.20)).prism(_arch(w * 0.68, h * 0.78), 0.26).pop()
	k.paint(Color("ffd98a"), 0.4, 1.3).push(Vector3(0, h * 0.28, 0.335)).sph(Vector3(w * 0.3, h * 0.20, 0.02), 9, 6).pop()
	k.pop()


static func _hotels(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Igludorf
	k.paint(SNOW, 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.8, 0.1, 5.8), 0.05, 1).pop()
	for e: Array in [[-1.55, -1.45, 32.0, 1.22, CRAN], [1.55, -1.45, -32.0, 1.22, SKYE], [-1.95, 1.2, 78.0, 0.92, F.HONEY], [1.95, 1.2, -78.0, 0.92, PINE]]:
		k.push(Vector3(e[0], 0.08, e[1]), Vector3(0, e[2], 0))
		igloo(k, Vector3.ZERO, e[3], 5)
		_tunnel(k, Vector3(0, 0, e[3] * 1.02), 0.0, e[3] * 0.42, e[3] * 0.72)
		k.paint(LOG, 0.2).rod(Vector3(0, e[3] * 0.9, 0), Vector3(0, e[3] + 0.62, 0), 0.03, 6)
		k.paint(e[4], 0.62).push(Vector3(0.20, e[3] + 0.50, 0)).rbox(Vector3(0.38, 0.22, 0.03), 0.01, 1).pop()
		k.pop()
	for i in 7:
		var a := TAU * i / 7.0
		k.paint(Color("8f9db5"), 0.62).push(Vector3(cos(a) * 0.36, 0.16, 0.5 + sin(a) * 0.36)).sph(Vector3(0.13, 0.10, 0.12), 8, 5).pop()
	k.paint(Color("ff9a3c"), 0.65, 1.6).push(Vector3(0, 0.18, 0.5)).lathe([Vector2(0.20, 0), Vector2(0.23, 0.16), Vector2(0.10, 0.45), Vector2(0, 0.66)], 10).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(LOG, 0.15).push(Vector3(s * 0.85, 0.22, 0.75), Vector3(0, s * 25, 90)).push(Vector3(0, -0.36, 0)).cyl(0.13, 0.72, 0.04, 9).pop().pop()
		k.paint([CRAN, SKYE][int(s > 0)], 0.62).push(Vector3(s * 0.85, 0.345, 0.75), Vector3(0, s * 25, 0)).rbox(Vector3(0.50, 0.05, 0.26), 0.02, 1).pop()
	fir(k, Vector3(0, 0.08, -2.35), 0.95, true)
	o["hotel_tent"] = k
	k = MeshKit.new()                      # Berghütte
	k.paint(SNOW, 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.8, 0.1, 7.8), 0.05, 1).pop()
	k.paint(Color("8f9db5"), 0.1).push(Vector3(0, 0.38, -0.9)).rbox(Vector3(4.5, 0.66, 4.3), 0.12, 2).pop()
	logs(k, Vector3(0, 0.66, -0.9), Vector3(4.2, 2.9, 4.0), 10)
	for z: float in [1.02, -2.82]:         # Giebel
		for i in 7:
			var w := 4.1 * (1.0 - (i + 0.5) / 7.2)
			k.paint(LOG.darkened(0.05 * (i % 3)), 0.12).push(Vector3(0, 3.72 + i * 0.30, z)).rbox(Vector3(w, 0.30, 0.16), 0.07, 1).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(LOG2, 0.12).push(Vector3(s * 1.28, 4.52, -0.9), Vector3(0, 0, -s * 45)).rbox(Vector3(3.75, 0.14, 5.1), 0.04, 1).pop()
		k.paint(SNOW, 0.12).push(Vector3(s * 1.36, 4.70, -0.9), Vector3(0, 0, -s * 45)).rbox(Vector3(3.95, 0.34, 5.2), 0.16, 3).pop()
		eaves(k, Vector3(s * 2.72, 3.34, 1.5), Vector3(s * 2.72, 3.34, -3.3), 13, 1.5)
	pillow(k, Vector3(0, 5.80, -0.9), Vector3(0.7, 0.34, 5.15))
	k.paint(LOG2, 0.12).push(Vector3(0, 2.18, 1.40)).rbox(Vector3(4.2, 0.12, 0.80), 0.04, 1).pop()      # Balkon
	for i in 11:
		k.paint([CUT, LOG][i % 2], 0.12).push(Vector3(-1.95 + i * 0.39, 2.48, 1.76)).rbox(Vector3(0.20, 0.52, 0.05), 0.02, 1).pop()
	k.paint(LOG2, 0.12).push(Vector3(0, 2.76, 1.76)).rbox(Vector3(4.2, 0.09, 0.12), 0.03, 1).pop()
	pillow(k, Vector3(0, 2.79, 1.76), Vector3(4.2, 0.11, 0.18))
	for i in 9:
		k.paint([CRAN, SNOW, PINE][i % 3], 0.6).push(Vector3(-1.7 + i * 0.42, 2.80, 1.86)).sph(Vector3(0.15, 0.12, 0.10), 8, 5).pop()
	for x: float in [-1.25, 1.25]:
		window(k, Vector3(x, 2.30, 1.10), 0.0, 1.0, CRAN)
		window(k, Vector3(x, 1.05, 1.10), 0.0, 0.95, PINE)
		for z: float in [-0.2, -2.0]:
			window(k, Vector3(signf(x) * 2.10, 1.9, z), signf(x) * 90.0, 1.0, CRAN)
	window(k, Vector3(0, 3.75, 1.08), 0.0, 0.95, CRAN)
	doorway(k, Vector3(0, 0.1, 1.14), PINE, 1.0)
	k.paint(Color("9a8f94"), 0.1).push(Vector3(1.35, 5.2, -2.0)).rbox(Vector3(0.62, 1.7, 0.62), 0.05, 1).pop()
	pillow(k, Vector3(1.35, 6.02, -2.0), Vector3(0.80, 0.22, 0.80))
	lights(k, Vector3(-2.2, 3.5, 1.72), Vector3(0, 5.65, 1.72), 0.12, 11, 0.07)
	lights(k, Vector3(0, 5.65, 1.72), Vector3(2.2, 3.5, 1.72), 0.12, 11, 0.07)
	fir(k, Vector3(-2.35, 0.08, 2.75), 1.25, true)
	for s: float in [-1.0, 1.0]:           # Ski lehnen an der Wand
		k.paint(SKYE, 0.7).push(Vector3(2.28 + s * 0.09, 0.95, 1.36), Vector3(-10, 0, s * 4)).rbox(Vector3(0.12, 1.7, 0.04), 0.018, 1).pop()
	o["hotel_shroom"] = k
	k = MeshKit.new()                      # Eisschloss
	k.paint(SNOW, 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(9.8, 0.1, 7.8), 0.05, 1).pop()
	for i in 8:
		k.paint([ICE, ICE2][i % 2], 0.9).lit(0.85).push(Vector3(0, 0.32 + i * 0.54, -1.1)).rbox(Vector3(6.5 - 0.1 * (i % 2), 0.54, 4.0 - 0.1 * (i % 2)), 0.10, 1).pop()
	pillow(k, Vector3(0, 4.35, -1.1), Vector3(6.9, 0.36, 4.4))
	eaves(k, Vector3(-3.0, 4.42, 1.05), Vector3(3.0, 4.42, 1.05), 15, 1.6)
	for i in 5:
		k.paint([ICE2, ICE][i % 2], 0.9).push(Vector3(0, 4.6 + i * 0.42, -1.5)).cyl(1.72 - i * 0.03, 0.44, 0.05, 12).pop()
	for i in 9:
		var a := TAU * i / 9.0
		if cos(a) > -0.3:
			window(k, Vector3(sin(a) * 1.70, 5.1, -1.5 + cos(a) * 1.70), rad_to_deg(a), 0.8, SKYE)
	k.paint(SNOW, 0.12).push(Vector3(0, 6.68, -1.5)).lathe([Vector2(0, 0), Vector2(1.95, 0), Vector2(2.05, 0.16), Vector2(1.7, 0.42), Vector2(0, 0.6)], 20).pop()
	shard(k, Vector3(0, 6.9, -1.5), 3.5, 0.95, Vector3.ZERO, ICE)
	for i in 7:
		var a := TAU * i / 7
		shard(k, Vector3(cos(a) * 0.95, 6.9, -1.5 + sin(a) * 0.95), 1.5 + 0.5 * (i % 2), 0.36, Vector3(sin(a) * 16, 0, -cos(a) * 16), [ICE2, SKYE.lightened(0.35)][i % 2])
	flake(k, Vector3(0, 10.75, -1.5), 0.45, SNOW, 0.0, 0.5)
	for x: float in [-3.75, 3.75]:
		for z: float in [0.7, -2.9]:
			var h := 5.0 if z > 0 else 6.2
			k.push(Vector3(x, 0.08, z))
			for i in int(h / 0.5):
				k.paint([ICE, ICE2, ICE.lerp(SKYE, 0.2)][i % 3], 0.9).push(Vector3(0, i * 0.5, 0), Vector3(0, i * 18, 0)).cyl(0.88 - i * 0.012, 0.5, 0.05, 10).pop()
			k.paint(SNOW, 0.12).push(Vector3(0, h, 0)).lathe([Vector2(0, 0), Vector2(1.0, 0), Vector2(1.06, 0.13), Vector2(0.9, 0.3), Vector2(0, 0.4)], 16).pop()
			shard(k, Vector3(0, h + 0.15, 0), 2.6, 0.58, Vector3.ZERO, [SKYE.lightened(0.3), ICE][int(z > 0)])
			for i in 4:
				var a := TAU * i / 4 + 0.4
				shard(k, Vector3(cos(a) * 0.5, h + 0.15, sin(a) * 0.5), 1.0, 0.22, Vector3(sin(a) * 18, 0, -cos(a) * 18), ICE2)
			if z > 0:
				for j in 2:
					window(k, Vector3(0, 1.1 + j * 1.6, 0.84), 0.0, 0.8, CRAN)
			k.pop()
	for i in 4:
		window(k, Vector3(-2.2 + i * 1.47, 2.75, 0.92), 0.0, 1.0, [CRAN, SKYE][i % 2])
		if i != 1 and i != 2:
			window(k, Vector3(-2.2 + i * 1.47, 1.10, 0.92), 0.0, 1.0, PINE)
	doorway(k, Vector3(0, 0.1, 0.94), CRAN, 1.22)
	k.paint(CRAN, 0.65).push(Vector3(0, 0.12, 2.4)).rbox(Vector3(1.3, 0.05, 2.9), 0.02, 1).pop()
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 1.5, 0.08, 3.0), Vector3(0, 0, 0))
		penguin(k, 0.9, CRAN if g < 0 else SKYE)
		k.pop()
		fir(k, Vector3(g * 3.6, 0.05, 2.9), 1.3, true)
	o["hotel_castle"] = k


# --- Tiere -----------------------------------------------------------------------------------------------------------

## Stehender Pinguin mit Schal, Höhe etwa 1, schaut nach +z.
static func penguin(k: MeshKit, s: float, scarf := CRAN, wave := 0.0) -> void:
	var c := Color("2f3a5c")
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * s)
	k.paint(c, 0.62).push(Vector3(0, 0.40, 0)).sph(Vector3(0.29, 0.38, 0.27), 16, 11).pop()
	k.push(Vector3(0, 0.84, 0.01)).sph(Vector3(0.235, 0.215, 0.215), 14, 10).pop()
	k.paint(SNOW, 0.4).push(Vector3(0, 0.36, 0.055)).sph(Vector3(0.235, 0.32, 0.235), 14, 9).pop()
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.085, 0.83, 0.065)).sph(Vector3(0.125, 0.145, 0.165), 11, 8).pop()
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.095, 0.89, 0.195), 0.044)
		k.paint(Color("f6a5b5"), 0.2).push(Vector3(g * 0.155, 0.80, 0.175)).sph(Vector3(0.035, 0.024, 0.02), 7, 4).pop()
		k.paint(c, 0.62)
		var up := wave if g > 0 else 0.0
		k.tube([Vector3(g * 0.25, 0.60, 0), Vector3(g * (0.36 + up * 0.04), 0.46 + up * 0.22, 0.03), Vector3(g * (0.38 + up * 0.08), 0.30 + up * 0.58, 0.07)], [0.07, 0.065, 0.03], 7)
		k.paint(Color("f3a13f"), 0.4).push(Vector3(g * 0.13, 0.03, 0.12)).sph(Vector3(0.10, 0.035, 0.15), 9, 5).pop()
	k.paint(Color("f3a13f"), 0.4).push(Vector3(0, 0.815, 0.245)).sph(Vector3(0.055, 0.032, 0.085), 9, 6).pop()
	k.paint(scarf, 0.08).push(Vector3(0, 0.665, 0.01)).torus(0.205, 0.055, 18, 6).pop()
	k.push(Vector3(0.13, 0.54, 0.235), Vector3(-10, 14, 6)).rbox(Vector3(0.10, 0.24, 0.04), 0.016, 1).pop()
	k.pop()


static func _reindeer(k: MeshKit, cloth: Color, coat: Color) -> void:
	k.paint(coat, 0.2).push(Vector3(0, 0.62, -0.08)).sph(Vector3(0.24, 0.24, 0.46), 16, 11).pop()
	k.paint(SNOW, 0.15).push(Vector3(0, 0.60, 0.28)).sph(Vector3(0.19, 0.21, 0.17), 12, 8).pop()
	k.paint(coat, 0.2).tube([Vector3(0, 0.68, 0.32), Vector3(0, 0.88, 0.48), Vector3(0, 1.06, 0.54)], [0.15, 0.12, 0.10], 9)
	k.push(Vector3(0, 1.14, 0.60), Vector3(14, 0, 0)).sph(Vector3(0.145, 0.135, 0.20), 13, 9).pop()
	k.paint(coat.lightened(0.35), 0.25).push(Vector3(0, 1.08, 0.74)).sph(Vector3(0.105, 0.085, 0.11), 10, 7).pop()
	k.paint(Color("e23f45"), 0.8, 0.5).push(Vector3(0, 1.12, 0.845)).ball(0.052, 9).pop()
	k.paint(SNOW, 0.15).push(Vector3(0, 0.72, -0.52)).sph(Vector3(0.08, 0.10, 0.07), 8, 6).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.09, 1.215, 0.715), 0.050)
		k.paint(coat.darkened(0.1), 0.2).push(Vector3(s * 0.17, 1.22, 0.54), Vector3(0, 0, -s * 60)).sph(Vector3(0.045, 0.10, 0.03), 7, 5).pop()
		k.paint(CUT.darkened(0.12), 0.3).tube([Vector3(s * 0.07, 1.25, 0.54), Vector3(s * 0.20, 1.44, 0.48), Vector3(s * 0.22, 1.66, 0.50)], [0.032, 0.027, 0.014], 6)
		k.tube([Vector3(s * 0.18, 1.42, 0.485), Vector3(s * 0.33, 1.50, 0.52), Vector3(s * 0.38, 1.62, 0.55)], [0.024, 0.020, 0.010], 6)
		k.tube([Vector3(s * 0.12, 1.32, 0.52), Vector3(s * 0.16, 1.40, 0.62)], [0.022, 0.010], 6)
		for z: float in [0.22, -0.38]:
			k.paint(coat.darkened(0.06), 0.2).tube([Vector3(s * 0.13, 0.52, z), Vector3(s * 0.14, 0.30, z + signf(z) * 0.10), Vector3(s * 0.14, 0.10, z + signf(z) * 0.22)], [0.075, 0.052, 0.045], 7)
			k.paint(DEEP.darkened(0.3), 0.3).push(Vector3(s * 0.14, 0.07, z + signf(z) * 0.24)).sph(Vector3(0.055, 0.05, 0.065), 7, 5).pop()
	M.smile(k, Vector3(0, 1.035, 0.835), 0.05, 0.011, 0.02)
	k.paint(cloth, 0.62).push(Vector3(0, 0.67, -0.12)).sph(Vector3(0.262, 0.245, 0.26), 14, 9).pop()
	k.paint(F.GOLD, 0.7).push(Vector3(0, 0.90, -0.12)).rbox(Vector3(0.34, 0.09, 0.38), 0.04, 2).pop()
	for s: float in [-1.0, 1.0]:
		flake(k, Vector3(s * 0.262, 0.68, -0.12), 0.10, SNOW, s * 90.0)
	k.paint(cloth, 0.1).push(Vector3(0, 0.90, 0.47), Vector3(38, 0, 0)).torus(0.125, 0.038, 14, 6).pop()
	k.paint(F.GOLD, 0.8).push(Vector3(0, 0.78, 0.60)).ball(0.05, 8).pop()


# --- Heimat-Bahnen, die auch im Schnee stehen dürfen -----------------------------------------------------------------

static func _rides(o: Dictionary) -> void:
	var k: MeshKit
	for e: Array in [["carousel_snail", CRAN, Color("a8744a")], ["carousel_duck", PINE, Color("d6bd9e")], ["carousel_bunny", SKYE, Color("7f5640")]]:
		k = MeshKit.new()
		M._pole(k)
		_reindeer(k, e[1], e[2])
		o[e[0]] = k
	# Riesenrad: Gondeln als Schneekugeln, vorn offen
	k = MeshKit.new()
	k.push(Vector3(0, -1.75, 0))
	k.paint(CRAN, 0.6).lathe([Vector2(0, 0.0), Vector2(0.56, 0.0), Vector2(0.74, 0.10), Vector2(0.70, 0.34), Vector2(0.62, 0.36), Vector2(0.60, 0.18), Vector2(0, 0.18)], 22)
	for i in 8:
		var a := TAU * i / 8
		flake(k, Vector3(sin(a) * 0.735, 0.21, cos(a) * 0.735), 0.10, SNOW, rad_to_deg(a))
	k.paint(SNOW, 0.15).push(Vector3(0, 0.17, 0)).sph(Vector3(0.58, 0.07, 0.58), 16, 5).pop()
	k.paint(LOG, 0.15).push(Vector3(0, 0.30, 0)).rbox(Vector3(0.98, 0.14, 0.40), 0.05, 2).pop()
	k.push(Vector3(0, 0.56, -0.24)).rbox(Vector3(0.98, 0.36, 0.10), 0.04, 2).pop()
	for i in 6:                            # Reifen der Kugel statt Glas, damit man die Leute sieht
		var a := TAU * i / 6
		var pts := []
		for j in 9:
			var b := lerpf(0.0, PI * 0.5, j / 8.0)
			pts.push_back(Vector3(cos(a) * cos(b) * 0.70, 0.36 + sin(b) * 1.18, sin(a) * cos(b) * 0.70))
		k.paint(ICE2, 0.95, 0.15).tube(pts, 0.022, 5, false)
	k.paint(SNOW, 0.12).push(Vector3(0, 1.36, 0)).lathe([Vector2(0, 0.0), Vector2(0.42, 0.0), Vector2(0.44, 0.06), Vector2(0.28, 0.20), Vector2(0, 0.26)], 18).pop()
	for i in 8:
		var a := TAU * i / 8
		k.paint(ICE2, 0.95, 0.1).push(Vector3(cos(a) * 0.40, 1.22 - 0.03 * (i % 2), sin(a) * 0.40)).lathe([Vector2(0, 0), Vector2(0.028, 0.16)], 5).pop()
	k.paint(F.GOLD, 0.85).push(Vector3(0, 1.68, 0)).ball(0.08, 9).pop()
	k.pop()
	o["ferris_gondola"] = k
	for i in 3:                            # Drehtassen als Kakaobecher
		k = MeshKit.new()
		var c: Color = [CRAN, SKYE, PINE][i]
		k.paint(LOG, 0.4).lathe([Vector2(0, 0), Vector2(0.7, 0), Vector2(1.10, 0.10), Vector2(1.08, 0.16), Vector2(0.6, 0.09)], 26)
		k.paint(F.CREAM, 0.65).lathe([Vector2(0.55, 0.07), Vector2(0.90, 0.12), Vector2(0.97, 0.24), Vector2(0.98, 0.78), Vector2(0.90, 0.82), Vector2(0.84, 0.76), Vector2(0.80, 0.34), Vector2(0, 0.30)], 28)
		k.paint(c, 0.08).lathe([Vector2(0.96, 0.22), Vector2(1.03, 0.27), Vector2(1.035, 0.62), Vector2(0.97, 0.67)], 28)
		for j in 10:
			var a := TAU * j / 10
			flake(k, Vector3(sin(a) * 1.045, 0.445, cos(a) * 1.045), 0.125, [SNOW, F.HONEY][j % 2], rad_to_deg(a))
		k.paint(F.CREAM, 0.65).tube([Vector3(-0.96, 0.66, 0), Vector3(-1.36, 0.70, 0), Vector3(-1.38, 0.30, 0), Vector3(-0.97, 0.24, 0)], 0.08, 8)
		for j in 3:                        # Marshmallows auf dem Rand
			var a := 2.2 + j * 0.42
			k.paint([SNOW, Color("ffd6e2"), SNOW][j], 0.1).push(Vector3(cos(a) * 0.90, 0.90, sin(a) * 0.90), Vector3(j * 14, j * 30, 10)).rbox(Vector3(0.24, 0.20, 0.24), 0.06, 2).pop()
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.3, 0)).cyl(0.05, 0.42, 0.01, 8).pop().push(Vector3(0, 0.74, 0)).torus(0.2, 0.035, 16, 6).pop()
		o["cups_cup%d" % i] = k
	for ci in 4:                           # Scooter als rutschende Pinguine
		k = MeshKit.new()
		var c: Color = [Color("2f3a5c"), Color("415f8f"), Color("5a4a78"), Color("2f5a5e")][ci]
		var sc: Color = [CRAN, F.HONEY, PINE.lightened(0.15), Color("e58a4a")][ci]
		k.paint(M.DARK, 0.4).push(Vector3(0, 0.12, 0)).rbox(Vector3(1.2, 0.16, 1.35), 0.08).pop()
		k.paint(c, 0.7).push(Vector3(0, 0.34, -0.10)).sph(Vector3(0.70, 0.32, 0.74), 22, 13).pop()
		k.paint(c.darkened(0.3), 0.62).push(Vector3(0, 0.5, -0.12)).sph(Vector3(0.42, 0.18, 0.42), 14, 8).pop()
		k.paint(c, 0.7).push(Vector3(0, 0.66, -0.5)).rbox(Vector3(0.8, 0.5, 0.18), 0.09).pop()
		k.push(Vector3(0, 0.42, 0.60)).sph(Vector3(0.36, 0.29, 0.29), 18, 11).pop()
		k.paint(SNOW, 0.62)
		for s: float in [-1.0, 1.0]:
			k.push(Vector3(s * 0.13, 0.41, 0.70)).sph(Vector3(0.19, 0.20, 0.21), 13, 8).pop()
		k.paint(Color("f3a13f"), 0.62).push(Vector3(0, 0.38, 0.93)).sph(Vector3(0.10, 0.055, 0.15), 11, 7).pop()
		k.paint(sc, 0.08).push(Vector3(0, 0.38, 0.38), Vector3(78, 0, 0)).torus(0.40, 0.075, 22, 7).pop()
		for s: float in [-1.0, 1.0]:
			M.eye(k, Vector3(s * 0.14, 0.51, 0.86), 0.075)
			k.paint(c, 0.7).push(Vector3(s * 0.70, 0.32, -0.02), Vector3(0, s * 22, s * -12)).sph(Vector3(0.20, 0.06, 0.36), 12, 7).pop()
			k.paint(Color("f3a13f"), 0.62).push(Vector3(s * 0.28, 0.20, -0.86)).sph(Vector3(0.15, 0.05, 0.20), 9, 5).pop()
		o["bumper_car%d" % ci] = k
	_slide(o)


## Riesenrutsche: ein Eisberg, oben warten Pinguine. Die Bahn bleibt dieselbe.
static func _slide(o: Dictionary) -> void:
	var MM := ModelsMore
	var H := ModelsMore.SLIDE_H
	var k := MeshKit.new()
	queue(k, 3, 4, SKYE, CRAN)
	k.push(Vector3(0, 0, -1.0))
	k.paint(SNOW, 0.06).push(Vector3(0, 0.06, 0)).rbox(Vector3(5.8, 0.12, 5.8), 0.06).pop()
	for i in 13:                           # der Berg: versetzte Eisschichten
		var t := i / 13.0
		k.paint(ICE.lerp(ICE2, 0.5 + 0.5 * sin(i * 2.1)).lerp(SKYE, 0.10 * (i % 3)), 0.88).push(Vector3(0, t * H, 0), Vector3(0, i * 37, 0)).lathe([Vector2(0, 0), Vector2(lerpf(1.72, 1.02, t), 0), Vector2(lerpf(1.60, 0.96, t), H / 13.0 + 0.01), Vector2(0, H / 13.0 + 0.01)], 9).pop()
	k.paint(SNOW, 0.12).push(Vector3(0, H, 0)).lathe([Vector2(0.98, -0.05), Vector2(1.30, 0.10), Vector2(1.30, 0.26), Vector2(1.18, 0.32), Vector2(0, 0.32)], 22).pop()
	for i in 10:
		var a := TAU * i / 10
		var l := 0.34 + 0.14 * sin(i * 3.1)
		k.paint(ICE2, 0.95, 0.1).push(Vector3(cos(a) * 1.24, H + 0.10 - l, sin(a) * 1.24)).lathe([Vector2(0, 0), Vector2(0.03, l * 0.5), Vector2(0.06, l)], 6).pop()
	for i in 7:
		var a := TAU * i / 7
		k.paint(LOG, 0.15).push(Vector3(cos(a) * 1.10, H + 0.28, sin(a) * 1.10)).cyl(0.06, 1.2, 0.01, 8).pop()
	k.paint(LOG2, 0.12).push(Vector3(0, H + 1.42, 0)).cyl(1.36, 0.10, 0.03, 22).pop()
	k.paint(SNOW, 0.12).push(Vector3(0, H + 1.50, 0)).lathe([Vector2(1.36, 0), Vector2(1.48, 0.10), Vector2(1.36, 0.34), Vector2(0.80, 0.90), Vector2(0.24, 1.42), Vector2(0, 1.5)], 20).pop()
	flake(k, Vector3(0, H + 3.35, 0), 0.40, F.GOLD, 0.0, 0.4)
	for i in 10:
		var a := TAU * (i + 0.5) / 10
		k.paint([Color("ffd86b"), Color("ff8a7a"), Color("8fd8ff")][i % 3], 0.65, 1.3).push(Vector3(cos(a) * 1.40, H + 1.36, sin(a) * 1.40)).ball(0.075, 7).pop()
	var n := 84
	for side in 3:
		var first := k.v.size()
		k.paint([ICE2, SKYE, SKYE][side], 0.92)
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
	k.paint(SKYE.darkened(0.15), 0.6)
	for i in n + 1:
		var p := MM.slide_point(float(i) / n)
		var out := Vector3(p.x, 0, p.z).normalized()
		rim.push_back(p + out * 0.48 + Vector3.UP * 0.32)
		k._vert(p - out * 0.42 + Vector3.DOWN * 0.2, Vector3.DOWN)
		k._vert(p + out * 0.5 + Vector3.DOWN * 0.2, Vector3.DOWN)
	k._grid(under, 2, n + 1)
	k.paint(SNOW, 0.12).tube(rim, 0.095, 7)
	for i in range(3, n - 4, 7):           # Zapfen unter dem Rand
		var p := MM.slide_point(float(i) / n)
		var out := Vector3(p.x, 0, p.z).normalized()
		var l := 0.24 + 0.12 * sin(i * 1.3)
		k.paint(ICE2, 0.95, 0.1).push(p + out * 0.5 + Vector3(0, -0.20 - l, 0)).lathe([Vector2(0, 0), Vector2(0.045, l)], 5).pop()
	k.push(Vector3(0.62, 0.06, 1.50), Vector3(-3, 24, 0))
	k.paint(CUT, 0.15).prism(_arch(0.48, 1.45), 0.12)
	k.paint(DEEP, 0.2).push(Vector3(0, 0, 0.03)).prism(_arch(0.36, 1.26), 0.12).pop()
	k.pop()
	for e: Array in [[-2.35, 2.25, 0.85, 150.0, CRAN], [2.45, -2.3, 0.75, -40.0, F.HONEY], [-2.4, -2.2, 0.65, 60.0, PINE]]:
		k.push(Vector3(e[0], 0.12, e[1]), Vector3(0, e[3] - 180.0 if e[1] > 0 else e[3], 0))
		penguin(k, e[2], e[4], 1.0)
		k.pop()
	k.pop()
	o["slide_base"] = k


## Die übrigen Bahnen: Wiese wird Schnee, Bonbonfarben werden Preiselbeer, Tanne und Eisblau.
static func _frosty(o: Dictionary) -> void:
	for id: String in ["train_base", "train_tail", "train_piece", "train_piecehi", "stage_base", "puppet_base", "fun_base", "game_race", "game_claw", "bumper_base", "carousel_base", "cups_base", "ferris_base"]:
		var k: MeshKit = o[id]
		for i in k.c.size():
			var c := k.c[i]
			if id == "game_race" and k.v[i].y < 5.2 and absf(k.v[i].x) < 4.6 or id == "game_claw" and k.v[i].y > 1.36 and k.v[i].y < 3.5:
				continue
			if id == "bumper_base" and c.h > 0.55 and c.h < 0.80 and c.v < 0.75 and k.v[i].y < 0.4:      # Fahrfläche aus Eis
				k.c[i] = Color(ICE.lerp(SKYE, 0.25), c.a)
				continue
			if c.s < 0.16 or c.v < 0.22:
				continue
			var to := SNOW
			if c.h > 0.16 and c.h < 0.43:
				to = SNOW if id == "train_base" or k.v[i].y < 0.16 else PINE
			elif c.h >= 0.43 and c.h < 0.70:
				to = SKYE
			elif c.h >= 0.70 and c.h < 0.86:
				to = DEEP.lightened(0.15)
			elif c.h >= 0.86 or c.h < 0.03:
				to = CRAN
			else:
				continue
			var l := clampf(c.v / 0.9, 0.9 if to == SNOW else 0.6, 1.2)
			k.c[i] = Color(to.r * l, to.g * l, to.b * l, c.a).lerp(c, 0.10)
