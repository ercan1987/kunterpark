class_name DressSpuk
extends RefCounted
## Das Halloweenkleid: schiefe lila Bretter, Hexenhut-Dächer, Kürbislaternen, Kerzen, Spinnweben. Aufbau wie die anderen Kleider.
## Figuren kommen aus spuk_kit.gd.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const K := preload("res://scripts/gfx/spuk_kit.gd")
const W := preload("res://scripts/gfx/models_wild.gd")
const WOOD := Color("9d7dc0")
const WOOD2 := Color("8467ac")
const WOOD3 := Color("bba0d8")
const DARK := Color("665990")
const STONE := Color("9a8bb4")
const FLOOR := Color("b7a4c9")
const CREAM := Color("fff4e0")
const GLOW := Color("ffd76a")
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

## Bretterwand aus schiefen Latten, Mitte unten bei p
static func wall(k: MeshKit, p: Vector3, w: float, h: float, d: float, size := 0.30, c := WOOD) -> void:
	k.paint(DARK, 0.05).push(p + Vector3(0, h * 0.5, 0)).rbox(Vector3(w - 0.06, h - 0.06, d * 0.6), 0.03, 1).pop()
	var n := maxi(2, roundi(w / size))
	for i in n:
		var q := i * 1.9 + p.x
		var hh := h * (1.0 + 0.05 * sin(q * 2.3))
		k.paint([c, c.darkened(0.12), c.lightened(0.10)][i % 3], 0.12).push(p + Vector3(-w * 0.5 + w / n * (i + 0.5), hh * 0.5, 0), Vector3(0, 0, sin(q * 1.7) * 1.6)).rbox(Vector3(w / n * 0.93, hh, d), 0.035, 1).pop()


static func beam(k: MeshKit, a: Vector3, b: Vector3, r: float, c := WOOD2) -> void:
	var m := (a + b) * 0.5 + Vector3(r * 0.5, 0, 0)
	k.paint(c, 0.12)
	K.hose(k, [a, a.lerp(m, 0.55), b.lerp(m, 0.5), b], [r * 1.15, r * 0.92, r * 1.0, r * 1.12], 8, 2)


static func bulbs(k: MeshKit, a: Vector3, b: Vector3, sag: float, n := 9) -> void:
	var pts := []
	for i in n + 1:
		var t := float(i) / n
		pts.push_back(a.lerp(b, t) - Vector3(0, sin(t * PI) * sag, 0))
	k.paint(DARK, 0.1).tube(pts, 0.016, 4)
	for i in range(1, n):
		k.paint([K.ORANGE, K.SLIME, K.PLUM.lightened(0.25)][i % 3], 0.5, 0.95).push((pts[i] as Vector3) - Vector3(0, 0.06, 0)).sph(Vector3(0.055, 0.075, 0.055), 7, 5).pop()


## Hängelaterne: kleiner leuchtender Kürbis
static func lantern(k: MeshKit, p: Vector3, s: float, face := 1) -> void:
	k.paint(DARK, 0.2).rod(p + Vector3(0, 0.12, 0) * s, p + Vector3(0, 0.36, 0) * s, 0.012 * s, 4)
	K.pumpkin(k, p - Vector3(0, 0.10, 0) * s, 0.145 * s, K.ORANGE, face, 0.0, true, 20)


## Kerzenständer statt Feuerschale
static func candles(k: MeshKit, p: Vector3, s: float) -> void:
	k.paint(STONE, 0.1).push(p).lathe([Vector2(0.30 * s, 0), Vector2(0.24 * s, 0.10 * s), Vector2(0, 0.10 * s)], 11).pop()
	for i in 4:
		var a := i * 2.4
		K.candle(k, p + Vector3(cos(a) * 0.06 * i, 0.08, sin(a) * 0.06 * i) * s, [0.62, 0.40, 0.50, 0.30][i] * s, 0.075 * s, [CREAM, K.LILAC, CREAM, K.ORANGE.lightened(0.3)][i])


static func grass(k: MeshKit, p: Vector3, s: float) -> void:
	for i in 7:
		W.leaf(k, p, i * 2.4, s * (0.55 + 0.1 * (i % 3)), s * 0.07, s * 0.62, s * 0.34, Color("5a3f86"), [Color("8f68c4"), Color("8a9a48")][i % 2], 4)


static func _arch(w: float, h: float) -> PackedVector2Array:
	return DressSnow._arch(w, h)


## Schiefe Tür mit Kürbisgesicht
static func doorway(k: MeshKit, p: Vector3, c: Color, s := 1.0) -> void:
	k.push(p, Vector3(0, 0, 2.0), Vector3.ONE * s)
	k.paint(DARK, 0.1).prism(_arch(1.18, 2.0), 0.14)
	k.paint(c, 0.2).push(Vector3(0, 0, 0.06)).prism(_arch(0.94, 1.80), 0.14).pop()
	for x: float in [-0.24, 0.0, 0.24]:
		k.paint(c.darkened(0.22), 0.1).push(Vector3(x, 0.72, 0.135)).rbox(Vector3(0.025, 1.4, 0.02), 0.005, 1).pop()
	k.paint(K.GOLD, 0.8).push(Vector3(0.32, 0.82, 0.18)).ball(0.055, 9).pop()
	K.pumpkin(k, Vector3(0, 1.10, 0.12), 0.20, K.ORANGE, 1, 0.0, true, 20)
	K.web(k, Vector3(-0.46, 1.72, 0.13), 0.34, Vector3.ZERO, 8, Color("efe6ff"), 0.010)
	k.pop()


static func window(k: MeshKit, p: Vector3, yaw := 0.0, s := 1.0, tilt := 4.0) -> void:
	k.push(p, Vector3(0, yaw, tilt), Vector3.ONE * s)
	k.paint(DARK, 0.1).prism(_arch(0.80, 0.98), 0.10)
	k.paint(GLOW, 0.4, 1.0).push(Vector3(0, 0.06, 0.03)).prism(_arch(0.62, 0.82), 0.10).pop()
	k.paint(DARK, 0.1).push(Vector3(0, 0.46, 0.09)).rbox(Vector3(0.055, 0.80, 0.03), 0.01, 1).pop().push(Vector3(0, 0.42, 0.09)).rbox(Vector3(0.62, 0.05, 0.03), 0.01, 1).pop()
	k.paint(WOOD3, 0.1).push(Vector3(0, -0.02, 0.10)).rbox(Vector3(0.94, 0.09, 0.20), 0.03, 1).pop()
	k.pop()


## Flickendach mit Zipfelrand: Mitte p, Breite w, Tiefe d. Vorn hängt es über
static func patch_roof(k: MeshKit, p: Vector3, w: float, d: float, c: Color, c2: Color, sag := 0.16) -> void:
	k.push(p)
	for side in 2:
		var first := k.v.size()
		for j in 10:
			var v := j / 9.0
			for i in 25:
				var u := i / 24.0
				var y := sag * 0.5 * cos((u - 0.5) * PI * 2.0) - sag * 0.5 - 0.10 * v - 0.30 * pow(maxf(0.0, (v - 0.78) / 0.22), 1.4) - (0.14 * absf(sin(u * PI * 6.0)) if j == 9 else 0.0)
				k.paint((c if int(u * 5.999) % 2 == 0 else c2).darkened(0.16 * side), 0.12)
				k._vert(Vector3((u - 0.5) * w, y - side * 0.035, (v - 0.5) * d), Vector3(0, 1.0 if side == 0 else -1.0, 0.3 if j > 7 else 0.0))
		k._grid(first, 25, 10)
	k.pop()


## Hexenhut für Helfer und Verkäufer. r = Kopfbreite, Kopf bei (0, 0, 0)
static func cap(k: MeshKit, c: Color, r: float) -> void:
	K.hat(k, Vector3(0, r * 0.52, -r * 0.05), r * 0.86, c, K.ORANGE if c != K.ORANGE else K.PLUM, 0.9, Vector3(-9, 0, -6))


# --- Buden: wird von ModelsFilm gerufen ----------------------------------------------------------------------------

static func counter(k: MeshKit, c1: Color, c2: Color) -> void:
	k.paint(FLOOR, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.94, 0.1, 1.94), 0.04).pop()
	k.paint(DARK, 0.05).push(Vector3(0, 0.46, -0.08)).rbox(Vector3(1.44, 0.74, 1.22), 0.04, 1).pop()
	wall(k, Vector3(0, 0.08, 0.60), 1.72, 0.78, 0.22, 0.22)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.76, 0.08, -0.08), Vector3(0, 90, 0))
		wall(k, Vector3.ZERO, 1.30, 0.78, 0.20, 0.24)
		k.pop()
	k.paint(WOOD3, 0.2).push(Vector3(0, 0.885, 0.32)).rbox(Vector3(1.92, 0.13, 0.94), 0.05, 2).pop()
	# Tischtuch mit Zipfeln und Kürbisgesicht
	var a := spooky(c1)
	k.paint(a, 0.12).push(Vector3(0, 0.945, 0.36)).rbox(Vector3(0.98, 0.045, 0.92), 0.015, 1).pop()
	for i in 5:
		k.paint([a, spooky(c2)][i % 2], 0.12).push(Vector3(-0.39 + i * 0.195, 0.92, 0.80), Vector3(180, 0, 0), Vector3(1, 1, 0.22)).lathe([Vector2(0.098, 0), Vector2(0.098, 0.22), Vector2(0, 0.42)], 7).pop()
	K.pumpkin(k, Vector3(0.70, 0.94, 0.60), 0.17, K.ORANGE, 1, 0.0, true, 20)
	K.web(k, Vector3(-0.66, 0.66, 0.725), 0.26, Vector3.ZERO, 8, Color("efe6ff"), 0.008)
	for s: float in [-1.0, 1.0]:
		grass(k, Vector3(s * 0.84, 0.08, 0.84), 0.42)


## Flickendach auf krummen Pfosten, obendrauf eine Hutspitze
static func awning(k: MeshKit, y: float, c1: Color, c2: Color) -> void:
	for x: float in [-0.84, 0.84]:
		for z: float in [-0.76, 0.76]:
			beam(k, Vector3(x, 0.10, z), Vector3(x, y + 0.02 + (0.16 if z < 0 else 0.0), z), 0.062, WOOD2)
	for z: float in [-0.80, 0.80]:
		beam(k, Vector3(-1.04, y + (0.17 if z < 0 else 0.02), z), Vector3(1.04, y + (0.17 if z < 0 else 0.02), z), 0.055, WOOD2)
	patch_roof(k, Vector3(0, y + 0.40, 0.05), 2.12, 2.18, spooky(c1), spooky(c2) if spooky(c2) != spooky(c1) else CREAM)
	for x: float in [-0.92, 0.92]:
		lantern(k, Vector3(x, y - 0.40, 0.96), 1.0, 1 if x < 0.0 else 2)
	bulbs(k, Vector3(-0.92, y + 0.02, 1.02), Vector3(0.92, y + 0.02, 1.02), 0.20, 8)


static func booth(k: MeshKit, c1: Color, c2: Color) -> void:
	var a := spooky(c1)
	var b := spooky(c2) if spooky(c2) != a else CREAM
	k.paint(FLOOR, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.9, 0.1, 3.9), 0.05).pop()
	wall(k, Vector3(0, 0.1, -1.68), 5.4, 2.6, 0.26, 0.42)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 2.68, 0.1, -0.35), Vector3(0, 90, 0))
		wall(k, Vector3.ZERO, 2.7, 2.6, 0.26, 0.42)
		k.pop()
		beam(k, Vector3(s * 2.70, 0.1, 1.18), Vector3(s * 2.70, 2.85, 1.18), 0.13, WOOD2)
		K.pumpkin(k, Vector3(s * 2.70, 2.72, 1.16), 0.36, K.ORANGE, 1 if s < 0 else 2, s * 14.0, true, 30)
	wall(k, Vector3(0, 0.1, 0.98), 5.2, 0.80, 0.24, 0.30)
	k.paint(WOOD3, 0.2).push(Vector3(0, 0.95, 0.95)).rbox(Vector3(5.6, 0.14, 0.56), 0.05, 2).pop()
	for i in 13:
		k.paint([a, b][i % 2], 0.12).push(Vector3(-2.4 + i * 0.4, 1.0, 1.22), Vector3(180, 0, 0), Vector3(1, 1, 0.18)).lathe([Vector2(0.20, 0), Vector2(0.20, 0.30), Vector2(0, 0.62)], 8).pop()
	beam(k, Vector3(-3.05, 2.70, 1.16), Vector3(3.05, 2.70, 1.16), 0.12, WOOD2)
	patch_roof(k, Vector3(0, 3.14, -0.25), 6.0, 3.6, a, b, 0.20)
	var roof := func(x: float, z: float) -> float:
		var v := (z + 0.25) / 3.6 + 0.5
		return 3.10 + 0.10 * cos(x / 6.0 * PI * 2.0) - 0.10 - 0.10 * v - 0.30 * pow(maxf(0.0, (v - 0.78) / 0.22), 1.4)
	ModelsMore.seal(k, roof, 2.7, 2.68, -1.68, 1.05, WOOD2, WOOD2)
	bulbs(k, Vector3(-2.6, 2.62, 1.36), Vector3(2.6, 2.62, 1.36), 0.38, 16)
	K.web(k, Vector3(-2.15, 2.15, 1.05), 0.55, Vector3.ZERO, 8, Color("efe6ff"), 0.013)
	K.spider(k, Vector3(1.9, 2.05, 1.12), 0.34, K.PLUM, 0.7)
	k.paint(Color("efe6ff"), 0.3).rod(Vector3(1.9, 2.15, 1.08), Vector3(1.9, 2.70, 1.10), 0.010, 4)
	for s: float in [-1.0, 1.0]:
		candles(k, Vector3(s * 2.65, 0.1, 1.62), 0.95)


## Eingang der Bahnen: lila Pflaster, krumme Pfosten mit Kürbissen, Lichterkette
static func queue(k: MeshKit, w: int, d: int, _c1: Color, _c2: Color) -> void:
	var hw := w * 1.0
	var zf := d * 1.0
	k.paint(FLOOR, 0.1).push(Vector3(0, 0.035, zf - 1.0)).rbox(Vector3(w * 2 - 0.12, 0.07, 1.9), 0.03, 1).pop()
	for i in 4:
		k.paint([STONE, K.ORANGE.lerp(CREAM, 0.35)][i % 2], 0.1).push(Vector3(0.12 * (1 if i % 2 else -1), 0.06, zf - 1.72 + i * 0.48), Vector3(0, i * 25, 0)).cyl(0.42, 0.05, 0.025, 8).pop()
	for s: float in [-1.0, 1.0]:
		var last := Vector3.ZERO
		var n := int((hw - 1.3) / 1.5) + 1
		for i in n + 1:
			var p := Vector3(s * lerpf(1.25, hw - 0.35, float(i) / n), 0.06, zf - 0.62)
			beam(k, p, p + Vector3(0.03, 0.78, 0), 0.048, WOOD2)
			if i % 2 == 0:
				K.pumpkin(k, p + Vector3(0.03, 0.74, 0), 0.15, K.ORANGE, 1 + (i / 2) % 2, 0.0, true, 20)
			else:
				K.candle(k, p + Vector3(0.03, 0.76, 0), 0.20, 0.05)
			if i > 0:
				bulbs(k, last + Vector3.UP * 0.66, p + Vector3.UP * 0.66, 0.16, 6)
			last = p


## Jede Farbe in der Halloweenpalette
static func spooky(c: Color) -> Color:
	if c.s < 0.14:
		return CREAM
	var h := c.h
	if h < 0.05 or h > 0.93:
		return K.RUSTY
	if h < 0.12:
		return K.ORANGE
	if h < 0.18:
		return K.GOLD
	if h < 0.44:
		return Color("8fc244")
	if h < 0.60:
		return K.TEAL
	if h < 0.80:
		return K.PLUM
	return K.PINK


# --- Leute ---------------------------------------------------------------------------------------------------------

## Helfer: Hexenhut, Umhang mit Zipfeln, Kürbisspange
static func _crew(o: Dictionary) -> void:
	for e: Array in [["cleaner", K.NIGHT, K.PLUM], ["mechanic", K.RUSTY, K.NIGHT], ["guard", Color("5a9a3a"), K.NIGHT], ["watch", K.PLUM, K.ORANGE]]:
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
				var y: float = [0.640, 0.56, 0.470, 0.42 - 0.045 * (i % 2)][q]
				var r: float = [0.150, 0.200, 0.220, 0.230][q]
				k.paint((e[2] as Color).darkened(0.14 if q == 3 else 0.0), 0.15)
				k._vert(Vector3(sin(a) * r, y, cos(a) * r), Vector3(sin(a), 0.4, cos(a)).normalized())
		k._grid(first, 4, 25)
		k.pop()
		K.pumpkin(k, Vector3(0, 0.535, 0.185), 0.045, K.ORANGE, 0, 0.0, true, 20)
		ModelsFolk.fit(k, from)


# --- Essen und Trinken ----------------------------------------------------------------------------------------------

## Hexenbrause: kleiner Kessel mit grünem Schaum und Strohhalm. r = Radius, h = Höhe
static func brew(k: MeshKit, r: float, h: float) -> void:
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, h / r / 1.46, 1))
	K.cauldron(k, Vector3.ZERO, r, K.SLIME, DARK)
	k.pop()
	for i in 4:
		k.paint([K.SLIME.lightened(0.25), CREAM][i % 2], 0.8, 0.3).push(Vector3(cos(i * 2.4) * r * 0.3, h * (1.10 + 0.10 * i), sin(i * 2.4) * r * 0.3)).ball(r * (0.20 - 0.025 * i), 9).pop()
	k.paint(K.PINK, 0.5).rod(Vector3(r * 0.12, h * 0.9, 0), Vector3(r * 0.62, h * 1.72, 0), r * 0.09, 7)


## Gespenstereis: Kugeln mit Gesicht in einer orangen Waffel
static func boo_ice(k: MeshKit, s: float, n := 3) -> void:
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * s)
	k.paint(K.ORANGE.lerp(Color("e2a55c"), 0.4), 0.15).lathe([Vector2(0.02, 0), Vector2(0.16, 0.24), Vector2(0.28, 0.46), Vector2(0.30, 0.52), Vector2(0, 0.50)], 16)
	for q in n:
		var c: Color = [CREAM, K.LILAC, K.SLIME.lerp(CREAM, 0.45)][q % 3]
		var p: Vector3 = [Vector3(-0.13, 0.62, 0.05), Vector3(0.14, 0.64, 0.0), Vector3(0.0, 0.88, 0.02)][q] if n > 1 else Vector3(0, 0.66, 0)
		k.paint(c, 0.35).push(p).ball(0.215, 14).pop()
		for i in 7:                                # tropfender Saum
			var a := TAU * i / 7.0
			k.push(p + Vector3(cos(a) * 0.17, -0.13, sin(a) * 0.17)).sph(Vector3(0.06, 0.07 + 0.03 * (i % 2), 0.06), 7, 5).pop()
		for g: float in [-1.0, 1.0]:
			k.paint(K.INK, 0.8).push(p + Vector3(g * 0.075, 0.04, 0.195)).sph(Vector3(0.032, 0.044, 0.02), 8, 5).pop()
	K.hat(k, Vector3(0.02, 0.86 + 0.095 * n, 0.0), 0.10, K.NIGHT, K.ORANGE, 1.0, Vector3(-6, 0, -12))
	k.pop()


## Kürbiskeks mit Zuckerguss-Gesicht, schaut nach +z, r = halbe Höhe
static func jack_cookie(k: MeshKit, r: float, c: Color) -> void:
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1.10, 0.92, 0.34) * r)
	for x: float in [-0.52, 0.0, 0.52]:
		k.paint(Color("e2a55c"), 0.15).push(Vector3(x, 0, 0)).sph(Vector3(0.56, 0.98 - 0.12 * absf(x), 0.95), 14, 10).pop()
		k.paint(c, 0.6).push(Vector3(x, 0, 0.18)).sph(Vector3(0.48, 0.86 - 0.12 * absf(x), 0.92), 14, 10).pop()
	k.pop()
	k.paint(K.STEM, 0.3).push(Vector3(0, r * 0.98, 0)).rbox(Vector3(0.22, 0.34, 0.24) * r, 0.05 * r, 1).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(K.INK, 0.6).push(Vector3(g * r * 0.36, r * 0.22, r * 0.355)).sph(Vector3(0.12, 0.15, 0.05) * r, 9, 5).pop()
	M.smile(k, Vector3(0, -r * 0.26, r * 0.375), r * 0.38, r * 0.065, r * 0.06)


static func _food(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Hexenbrause
	ModelsMore._stand(k, M.LILAC, M.SUN, M.LILAC)
	k.push(Vector3(0, 2.32, 0))
	brew(k, 0.66, 0.96)
	k.pop()
	o["shop_drink"] = k
	k = MeshKit.new()                      # Gespenstereis
	ModelsMore._stand(k, M.MINT, M.CREAM, M.MINT)
	k.push(Vector3(0, 2.20, 0))
	boo_ice(k, 1.65)
	k.pop()
	o["shop_ice"] = k
	k = MeshKit.new()                      # Kürbiskekse
	ModelsMore._stand(k, M.SUN, M.CORAL, M.SUN)
	k.push(Vector3(0, 3.02, 0.05), Vector3(-6, 0, 7))
	jack_cookie(k, 0.62, K.ORANGE)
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
						boo_ice(k, 0.25 * s, n + 1)
						k.pop()
					"donut":
						for i in [1, 1, 3][n] as int:
							k.push(Vector3(0, 0.10 * s + i * 0.02, i * 0.035 - 0.03 * float(n == 2)), Vector3(0, 0, i * 24))
							jack_cookie(k, 0.082 * (s if n < 2 else 1.15), [K.ORANGE, K.PLUM, Color("8fc244")][i])
							k.pop()
					"cup":
						k.push(Vector3(0, -0.06, 0))
						brew(k, 0.072 * s, 0.115 * s)
						k.pop()
				if what == "held_":
					ModelsFolk.fit(k, 0)
				o[key] = k


# --- Dienste -------------------------------------------------------------------------------------------------------

static func _service(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Rettungsgespenst mit Pflaster und Häubchen
	k.paint(FLOOR, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.94, 0.1, 1.94), 0.04).pop()
	K.ghost(k, Vector3(0, 0.10, -0.12), 2.05, CREAM, 1)
	k.push(Vector3(0.50, 2.42, 0.55), Vector3(-30, 24, 24))
	k.paint(Color("f7a3a0"), 0.35).rbox(Vector3(0.70, 0.27, 0.08), 0.035, 3)
	k.paint(Color("fff1ea"), 0.25).rbox(Vector3(0.25, 0.24, 0.10), 0.03, 2)
	k.pop()
	var g := Color("3fa06a")
	k.push(Vector3(0, 0.12, 0.90), Vector3(-4, 0, 0))
	k.paint(DARK, 0.1).prism(_arch(0.90, 1.12), 0.12)
	k.paint(g, 0.3).push(Vector3(0, 0, 0.03)).prism(_arch(0.70, 0.98), 0.12).pop()
	k.pop()
	k.push(Vector3(0, 2.90, 0.0), Vector3(-8, 0, 0)).paint(Color.WHITE, 0.4).rbox(Vector3(0.62, 0.34, 0.34), 0.12, 2)
	k.paint(g, 0.5, 0.2).push(Vector3(0, 0, 0.175)).rbox(Vector3(0.24, 0.08, 0.04), 0.03, 1).pop().push(Vector3(0, 0, 0.175)).rbox(Vector3(0.08, 0.24, 0.04), 0.03, 1).pop()
	k.pop()
	candles(k, Vector3(0.78, 0.1, 0.72), 0.75)
	o["shop_firstaid"] = k
	k = MeshKit.new()                      # Parkplan am Hexenbaum
	k.paint(FLOOR, 0.1).cyl(0.92, 0.1, 0.03, 20)
	for s: float in [-1.0, 1.0]:
		beam(k, Vector3(s * 0.80, 0.08, 0), Vector3(s * 0.74, 2.15, 0), 0.085, WOOD2)
		grass(k, Vector3(s * 0.74, 0.08, 0.22), 0.42)
	beam(k, Vector3(-0.98, 2.04, 0), Vector3(0.98, 2.00, 0), 0.07, WOOD2)
	k.paint(WOOD, 0.1).push(Vector3(0, 1.28, 0), Vector3(0, 0, 2)).rbox(Vector3(1.36, 1.26, 0.06), 0.025, 1).pop()
	k.paint(Color("fbe6bd"), 0.1).push(Vector3(0, 1.28, 0.03), Vector3(0, 0, 2)).rbox(Vector3(1.16, 1.04, 0.03), 0.012, 1).pop()
	k.paint(K.PLUM, 0.3).tube([Vector3(-0.42, 0.95, 0.055), Vector3(-0.22, 1.22, 0.055), Vector3(0.02, 1.12, 0.055), Vector3(0.18, 1.42, 0.055), Vector3(0.42, 1.56, 0.055)], 0.026, 5)
	for e: Array in [[-0.42, 0.95, K.ORANGE], [0.02, 1.12, K.GOLD], [0.42, 1.56, K.PLUM], [-0.30, 1.60, K.SLIME], [0.34, 1.02, K.TEAL]]:
		k.paint(e[2], 0.5).push(Vector3(e[0], e[1], 0.055)).sph(Vector3(0.07, 0.07, 0.03), 10, 6).pop()
	K.owl(k, Vector3(-0.35, 2.10, 0), 0.72, Color("a8744c"), 12.0)
	k.paint(WOOD2, 0.12).rod(Vector3(0.52, 2.02, -0.04), Vector3(0.52, 2.30, -0.04), 0.055, 7)
	k.paint(K.PLUM, 0.3).push(Vector3(0.52, 2.47, -0.06), Vector3(90, 0, 0)).cyl(0.29, 0.07, 0.02, 20).pop()
	k.paint(Color.WHITE, 0.6, 0.3).push(Vector3(0.52, 2.40, 0.02)).rbox(Vector3(0.09, 0.24, 0.04), 0.02, 1).pop().push(Vector3(0.52, 2.60, 0.02)).ball(0.055, 10).pop()
	o["shop_info"] = k
	k = MeshKit.new()                      # Kessel als Blumentopf
	K.cauldron(k, Vector3.ZERO, 0.40, Color("5f4a3a"), DARK, true, false)
	for i in 3:
		K.lolly(k, Vector3(cos(i * 2.1) * 0.12, 0.45, sin(i * 2.1) * 0.12), 0.42 + 0.12 * i, 0.15, [K.PINK, K.ORANGE, K.SLIME][i], CREAM, Vector3(10 * sin(i * 2.1), i * 30, -14 * cos(i * 2.1)))
	grass(k, Vector3(0, 0.50, 0), 0.62)
	o["deco_planter"] = k


# --- Klo, Tor, Zaun, Kasse -----------------------------------------------------------------------------------------

static func _toilet(o: Dictionary) -> void:
	var k := MeshKit.new()                 # zwei schiefe Häuschen unter einem Riesenhut
	k.paint(FLOOR, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.05).pop()
	k.paint(WOOD, 0.1).push(Vector3(0, 0.95, -0.52)).rbox(Vector3(1.78, 1.8, 0.70), 0.10, 2).pop()
	for x: float in [-0.80, 0.0, 0.80]:
		k.push(Vector3(x, 0.08, 0.30), Vector3(0, 90, 0))
		wall(k, Vector3.ZERO, 1.05, 1.72, 0.20, 0.30)
		k.pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("fff0cf"), 0.3).lit(0.85).push(Vector3(s * 0.4, 0.95, -0.17)).rbox(Vector3(0.66, 1.4, 0.04), 0.01, 1).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.1, 0.12)).cyl(0.15, 0.34, 0.04, 14, 0.19).pop()
		k.paint([M.PINK, M.BLUE][int(s > 0)], 0.6).push(Vector3(s * 0.4, 0.47, 0.12), Vector3(90, 0, 0)).torus(0.13, 0.04, 16, 6).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.62, -0.08)).rbox(Vector3(0.34, 0.34, 0.14), 0.04, 1).pop()
	k.paint(WOOD2, 0.1).push(Vector3(0, 1.88, 0.02)).rbox(Vector3(1.96, 0.20, 1.72), 0.08, 2).pop()
	k.push(Vector3(0, 2.02, -0.04), Vector3.ZERO, Vector3(1.0, 0.72, 0.92))
	K.hat(k, Vector3.ZERO, 0.62, K.NIGHT, K.ORANGE, 1.0)
	k.pop()
	K.bat(k, Vector3(0.62, 2.35, 0.62), 0.42, K.PLUM, true, Vector3(0, 14, 0))
	lantern(k, Vector3(0, 1.36, 0.98), 0.95, 2)
	for s: float in [-1.0, 1.0]:
		grass(k, Vector3(s * 0.90, 0.08, 0.86), 0.40)
	o["shop_toilet"] = k


static func _gate(o: Dictionary) -> void:
	var k := MeshKit.new()                 # zwei Türme aus gestapelten Riesenkürbissen, darüber Hexenhüte, das Schild hängt dazwischen
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 3.2, 0, 0))
		k.paint(STONE, 0.1).push(Vector3(0, 0.05, 0)).cyl(1.25, 0.34, 0.1, 18).pop()
		K.pumpkin(k, Vector3(0, 0.30, 0), 1.24, K.ORANGE, 4 if s < 0 else 1, -s * 10.0, false, 50)
		K.pumpkin(k, Vector3(0.05 * s, 2.10, 0), 1.02, K.GOLD, 3 if s < 0 else 2, -s * 12.0, false, 40)
		K.pumpkin(k, Vector3(-0.04 * s, 3.58, 0), 0.84, K.RUSTY, 1, -s * 10.0, false, 40)
		K.hat(k, Vector3(0, 4.78, 0), 0.86, K.NIGHT if s < 0 else K.PLUM, K.ORANGE if s < 0 else K.SLIME, s * 1.0)
		candles(k, Vector3(s * 1.45, 0.02, 1.30), 1.7)
		grass(k, Vector3(s * -0.90, 0.0, 1.45), 0.85)
		K.pumpkin(k, Vector3(s * 0.85, 0.0, 1.65), 0.34, K.GOLD, 0, 0.0, true, 20)
		k.pop()
	beam(k, Vector3(-3.35, 5.26, 0.05), Vector3(3.35, 5.26, 0.05), 0.15, WOOD2)
	beam(k, Vector3(-3.05, 6.86, 0.0), Vector3(3.05, 6.86, 0.0), 0.13, WOOD2)
	k.paint(WOOD2, 0.15).push(Vector3(0, 6.05, 0.0)).rbox(Vector3(5.7, 1.50, 0.24), 0.12, 2).pop()
	k.paint(Color("fbe6bd"), 0.2, 0.10).push(Vector3(0, 6.05, 0.05)).rbox(Vector3(5.4, 1.22, 0.3), 0.14, 3).pop()
	K.cat(k, Vector3(-1.55, 6.94, 0.0), 0.80, K.INK, 0, 10.0)
	K.ghost(k, Vector3(1.55, 6.98, 0.0), 0.95, CREAM, 1, true, -8.0)
	K.pumpkin(k, Vector3(0, 6.92, 0.0), 0.52, K.ORANGE, 2)
	bulbs(k, Vector3(-2.75, 5.12, 0.25), Vector3(2.75, 5.12, 0.25), 0.62, 17)
	for x: float in [-1.0, 1.0]:
		K.bat(k, Vector3(x * 1.25, 4.25, 0.35), 0.62, K.PLUM, true, Vector3(0, -x * 12.0, -x * 8.0))
	o["world_gate"] = k
	k = MeshKit.new()                      # Zaun: schiefe Latten, auf jeder dritten ein Kürbis
	for i in 5:
		var x := -0.80 + i * 0.40
		var h := 0.66 + 0.10 * (i % 2)
		k.push(Vector3(x, 0, 0.03), Vector3(0, 0, [3.0, -4.0, 2.0, 5.0, -3.0][i]))
		k.paint(WOOD if i % 2 else WOOD2, 0.12).push(Vector3(0, h * 0.5, 0)).rbox(Vector3(0.19, h, 0.07), 0.02, 1).pop()
		k.push(Vector3(0, h, 0)).lathe([Vector2(0.095, -0.01), Vector2(0, 0.15)], 4).pop()
		k.pop()
	K.pumpkin(k, Vector3(0.0, 0.72, 0.03), 0.15, K.ORANGE, 1, 180.0, true, 20)
	for y: float in [0.24, 0.50]:
		k.paint(WOOD2.darkened(0.1), 0.12).push(Vector3(0, y, 0.09)).rbox(Vector3(2.0, 0.085, 0.045), 0.015, 1).pop()
	o["world_fence"] = k


static func _desk(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Kasse unterm Riesenkürbis
	k.paint(FLOOR, 0.1).push(Vector3(0, 0.06, 0)).rbox(Vector3(2.3, 0.12, 2.0), 0.06, 2).pop()
	k.paint(DARK, 0.1).push(Vector3(0, 0.52, 0.1)).rbox(Vector3(1.80, 0.86, 1.16), 0.05, 1).pop()
	wall(k, Vector3(0, 0.10, 0.70), 2.0, 0.84, 0.20, 0.26)
	k.paint(WOOD3, 0.2).push(Vector3(0, 0.99, 0.42)).rbox(Vector3(2.20, 0.13, 0.94), 0.05, 2).pop()
	wall(k, Vector3(0, 1.0, -0.76), 1.95, 1.45, 0.22, 0.34)
	for i in 7:
		k.paint([K.ORANGE, K.PLUM][i % 2], 0.12).push(Vector3(-0.66 + i * 0.22, 1.02, 0.86), Vector3(180, 0, 0), Vector3(1, 1, 0.2)).lathe([Vector2(0.11, 0), Vector2(0.11, 0.20), Vector2(0, 0.44)], 7).pop()
	for x: float in [-0.95, 0.95]:
		beam(k, Vector3(x, 1.05, 0.72), Vector3(x, 2.46, 0.72), 0.068, WOOD2)
		lantern(k, Vector3(x * 1.18, 1.98, 0.95), 1.15, 1 if x < 0 else 2)
	k.paint(WOOD2, 0.1).push(Vector3(0, 2.50, 0.0)).rbox(Vector3(2.5, 0.16, 2.2), 0.06, 2).pop()
	K.pumpkin(k, Vector3(0, 2.52, 0.0), 1.12, K.ORANGE, 1, 0.0, true, 50)
	k.paint(M.CORAL, 0.6).push(Vector3(-0.72, 1.14, 0.5), Vector3(0, 0, 90)).cyl(0.13, 0.12, 0.02, 14).pop()
	grass(k, Vector3(1.05, 0.1, 0.92), 0.45)
	o["desk_booth"] = k
	k = MeshKit.new()
	beam(k, Vector3(0, 0.0, 0), Vector3(0, 1.02, 0), 0.085, WOOD2)
	K.pumpkin(k, Vector3(0, 0.98, 0), 0.20, K.ORANGE, 1, 0.0, true, 20)
	o["desk_post"] = k


# --- Bank, Laterne, Eimer, Beet --------------------------------------------------------------------------------------

static func _street(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Bank: Latten zwischen zwei Kürbissen, die Lehne ist eine Fledermaus
	for s: float in [-1.0, 1.0]:
		K.pumpkin(k, Vector3(s * 0.62, 0.0, 0.0), 0.27, K.ORANGE if s < 0 else K.GOLD, 0, 0.0, false, 20)
	for z: float in [-0.13, 0.04, 0.21]:
		k.paint([WOOD, WOOD3][int(z > 0.0 and z < 0.1)], 0.12).push(Vector3(0, 0.45, z)).rbox(Vector3(1.62, 0.075, 0.15), 0.025, 1).pop()
	for g: float in [-1.0, 1.0]:
		K.bat_wing(k, g, 0.56, K.PLUM, Vector3(g * 0.10, 0.80, -0.26))
	K.bat(k, Vector3(0, 0.90, -0.24), 0.52, K.PLUM, false)
	for s: float in [-1.0, 1.0]:
		k.paint(WOOD2, 0.12).rod(Vector3(s * 0.42, 0.44, -0.22), Vector3(s * 0.45, 0.86, -0.29), 0.04, 6)
	o["deco_bench"] = k
	k = MeshKit.new()                      # Laterne: krummer Ast mit Kürbislicht
	k.paint(STONE, 0.1).push(Vector3(0, 0.02, 0)).lathe([Vector2(0.30, 0), Vector2(0.24, 0.14), Vector2(0.12, 0.18)], 11).pop()
	k.paint(WOOD2, 0.12)
	K.hose(k, [Vector3(0, 0.05, -0.04), Vector3(0.06, 0.9, -0.10), Vector3(-0.05, 1.8, -0.02), Vector3(0, 2.40, 0.22), Vector3(0, 2.36, 0.52), Vector3(0, 2.52, 0.62)], [0.095, 0.080, 0.070, 0.055, 0.035, 0.015], 8)
	lantern(k, Vector3(0, 2.0, 0.46), 1.75)
	k.paint(K.ORANGE, 0.2).push(Vector3(0.02, 0.62, -0.075)).torus(0.095, 0.032, 12, 6).pop()
	grass(k, Vector3(0.12, 0.10, 0.14), 0.36)
	o["deco_lamp"] = k
	k = MeshKit.new()                      # Müllgespenst mit weit offenem Mund, auf derselben Höhe wie das Müllmonster
	k.paint(STONE, 0.1).push(Vector3.ZERO).lathe([Vector2(0.52, 0), Vector2(0.44, 0.07), Vector2(0, 0.07)], 16).pop()
	k.push(Vector3(0, 0.03, -0.06), Vector3.ZERO, Vector3(1.0, 0.94, 0.94))
	K.ghost(k, Vector3.ZERO, 0.90, CREAM, 2, false)
	k.pop()
	k.paint(Color("a83a5a"), 0.2).push(Vector3(0, 0.62, 0.32)).sph(Vector3(0.33, 0.20, 0.16), 18, 10).pop()
	k.paint(K.PINK, 0.4).push(Vector3(0, 0.51, 0.42)).sph(Vector3(0.18, 0.055, 0.09), 12, 7).pop()
	k.paint(CREAM.darkened(0.06), 0.35).push(Vector3(0, 0.62, 0.38), Vector3(90, 0, 0), Vector3(1.0, 1, 0.60)).torus(0.335, 0.050, 26, 7).pop()
	K.hat(k, Vector3(0.03, 1.12, -0.06), 0.24, K.NIGHT, K.ORANGE, 1.0, Vector3(-6, 0, -12))
	o["deco_bin"] = k
	k = MeshKit.new()                      # Kürbisbeet
	k.paint(WOOD2, 0.1).push(Vector3(0, 0.02, 0)).torus(0.86, 0.10, 26, 7).pop()
	k.paint(Color("6a4a4a"), 0.05).push(Vector3(0, 0.06, 0)).lathe([Vector2(0.84, 0.0), Vector2(0.5, 0.08), Vector2(0, 0.10)], 18).pop()
	K.pumpkin(k, Vector3(0.0, 0.12, 0.0), 0.36, K.ORANGE, 1, 0.0, true, 30)
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		var p := Vector3(cos(a) * 0.58, 0.12, sin(a) * 0.58)
		if i % 2 == 0:
			K.pumpkin(k, p, 0.17, [K.GOLD, K.RUSTY, CREAM][i / 2], 0, 0.0, true, 20)
		else:
			K.shroom(k, p, 0.40, [K.TEAL, K.PINK, K.SLIME][i / 2], sin(i * 2.0) * 10)
		grass(k, Vector3(cos(a + 0.5) * 0.62, 0.10, sin(a + 0.5) * 0.62), 0.36)
	o["deco_flowers"] = k


# --- Hotels ----------------------------------------------------------------------------------------------------------

static func _hotels(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Kürbisbettchen: vier aufgeschnittene Riesenkürbisse als Betten
	k.paint(FLOOR, 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.8, 0.1, 5.8), 0.05, 1).pop()
	for e: Array in [[-1.55, -1.5, K.PLUM, 1.18], [1.55, -1.5, K.TEAL, 1.18], [-1.75, 1.15, K.PINK, 1.0], [1.75, 1.15, K.GOLD, 1.0]]:
		k.push(Vector3(e[0], 0.08, e[1]), Vector3(0, float(e[0]) * -14.0, 0), Vector3.ONE * float(e[3]))
		k.paint(K.ORANGE, 0.4)
		for i in 10:                              # Schale aus Rippen
			var a := TAU * i / 10.0
			var back := maxf(0.0, -cos(a))
			K.hose(k, [Vector3(sin(a) * 0.35, 0.05, cos(a) * 0.35), Vector3(sin(a) * 0.84, 0.18, cos(a) * 0.84), Vector3(sin(a) * 0.92, 0.50 + 0.45 * back, cos(a) * 0.92), Vector3(sin(a) * 0.80, 0.62 + 0.95 * back, cos(a) * 0.80)], [0.14, 0.27, 0.27, 0.12], 8, 2)
		k.paint(e[2], 0.15).push(Vector3(0, 0.50, 0.10)).sph(Vector3(0.74, 0.20, 0.70), 18, 8).pop()
		k.paint(Color("fff8ea"), 0.2).push(Vector3(0, 0.66, -0.32)).sph(Vector3(0.40, 0.14, 0.20), 13, 7).pop()
		k.pop()
	candles(k, Vector3(0, 0.06, 0.2), 1.7)
	K.ghost(k, Vector3(0, 1.0, -2.2), 1.25, CREAM, 2)
	for g: float in [-1.0, 1.0]:
		beam(k, Vector3(g * 2.7, 0.08, 2.6), Vector3(g * 2.7, 2.3, 2.6), 0.08, WOOD2)
		grass(k, Vector3(g * 0.95, 0.08, 2.35), 0.62)
	bulbs(k, Vector3(-2.7, 2.25, 2.6), Vector3(2.7, 2.25, 2.6), 0.55, 15)
	o["hotel_tent"] = k
	k = MeshKit.new()                      # Hexenhut-Pension
	k.paint(FLOOR, 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(5.8, 0.1, 7.8), 0.05, 1).pop()
	k.push(Vector3(0, 0.1, -0.7), Vector3(0, 0, -2))
	k.paint(WOOD, 0.1).lathe([Vector2(2.45, 0.0), Vector2(2.30, 1.2), Vector2(2.35, 2.6), Vector2(2.55, 3.5)], 26)
	for i in 13:
		var a := TAU * i / 13.0
		k.paint(WOOD2, 0.1).tube([Vector3(sin(a) * 2.47, 0, cos(a) * 2.47), Vector3(sin(a + 0.08) * 2.33, 1.4, cos(a + 0.08) * 2.33), Vector3(sin(a) * 2.57, 3.5, cos(a) * 2.57)], 0.09, 6)
	k.push(Vector3(0, 3.55, 0), Vector3.ZERO, Vector3(1, 0.82, 1))
	K.hat(k, Vector3.ZERO, 1.72, K.NIGHT, K.ORANGE, 1.0)
	k.pop()
	for g: float in [-1.0, 1.0]:
		window(k, Vector3(g * 1.52, 0.95, 1.78), g * 42.0, 1.05, g * 4.0)
		window(k, Vector3(g * 1.05, 2.25, 2.10), g * 26.0, 0.88, -g * 5.0)
		window(k, Vector3(g * 0.72, 5.00, 0.98), g * 30.0, 0.62, g * 4.0)
	doorway(k, Vector3(0, 0.0, 2.36), K.RUSTY, 1.05)
	k.pop()
	K.cat(k, Vector3(2.05, 0.1, 2.35), 1.05, K.INK, 0, -14.0)
	K.broom(k, Vector3(-1.75, 2.35, 1.75), Vector3(-2.15, 0.12, 2.35), 0.06)
	for g: float in [-1.0, 1.0]:
		candles(k, Vector3(g * 1.05, 0.08, 2.95), 1.25)
		grass(k, Vector3(g * 2.45, 0.08, -3.1), 0.9)
	o["hotel_shroom"] = k
	k = MeshKit.new()                      # Schlummerschloss: schiefe Türme mit Hutdächern um einen Riesenkürbis
	k.paint(FLOOR, 0.08).push(Vector3(0, 0.05, 0)).rbox(Vector3(9.8, 0.1, 7.8), 0.05, 1).pop()
	k.push(Vector3(0, 0.05, -0.9))
	K.pumpkin(k, Vector3(0, 0, 0), 3.05, K.ORANGE, 0, 0.0, false, 60)
	k.paint(WOOD, 0.1).push(Vector3(0, 3.9, -0.2)).lathe([Vector2(1.55, 0), Vector2(1.42, 1.2), Vector2(1.62, 2.3)], 20).pop()
	K.hat(k, Vector3(0, 6.2, -0.2), 1.28, K.NIGHT, K.ORANGE, 0.8)
	for g: float in [-1.0, 1.0]:
		window(k, Vector3(g * 0.62, 4.55, 1.20), g * 22.0, 0.95, g * 4.0)
		window(k, Vector3(g * 1.55, 2.05, 2.52), g * 30.0, 1.12, -g * 4.0)
		window(k, Vector3(g * 2.55, 1.35, 1.72), g * 56.0, 0.95, g * 4.0)
		k.push(Vector3(g * 3.65, 0, 0.35), Vector3(0, 0, -g * 4.0))
		k.paint(WOOD if g < 0 else WOOD3, 0.1).lathe([Vector2(1.05, 0), Vector2(0.90, 1.6), Vector2(0.92, 3.4), Vector2(1.12, 4.4)], 18)
		K.hat(k, Vector3(0, 4.45, 0), 0.88, K.PLUM, K.SLIME if g > 0 else K.ORANGE, g)
		window(k, Vector3(0, 1.15, 0.92), 0.0, 0.92)
		window(k, Vector3(0, 2.80, 0.92), 0.0, 0.80, -4.0)
		k.pop()
		bulbs(k, Vector3(g * 3.4, 4.35, 1.2), Vector3(g * 0.9, 5.9, 1.35), 0.4, 9)
	k.pop()
	doorway(k, Vector3(0, 0.08, 2.18), K.PLUM, 1.30)
	K.ghost(k, Vector3(-1.75, 5.05, 1.35), 1.05, CREAM, 1, true, 12.0)
	K.cat(k, Vector3(3.55, 0.08, 2.65), 1.10, K.INK, 1, -40.0)
	K.pumpkin(k, Vector3(-3.6, 0.08, 2.6), 0.62, K.GOLD, 1, 14.0)
	for g: float in [-1.0, 1.0]:
		candles(k, Vector3(g * 1.55, 0.08, 3.05), 1.5)
		grass(k, Vector3(g * 4.2, 0.08, -2.9), 1.3)
	o["hotel_castle"] = k


# --- Bahnen von daheim -------------------------------------------------------------------------------------------------

static func _rides(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Riesenrad: Kürbisgondeln unter einem Hexenhut
	k.push(Vector3(0, -1.75, 0))
	k.paint(K.ORANGE, 0.4)
	for i in 10:
		var a := TAU * i / 10.0
		K.hose(k, [Vector3(sin(a) * 0.35, -0.10, cos(a) * 0.30), Vector3(sin(a) * 0.80, 0.02, cos(a) * 0.68), Vector3(sin(a) * 0.90, 0.38, cos(a) * 0.76), Vector3(sin(a) * 0.80, 0.62, cos(a) * 0.68)], [0.14, 0.26, 0.26, 0.12], 8, 2)
	k.paint(WOOD3, 0.15).push(Vector3(0, 0.36, 0)).rbox(Vector3(1.02, 0.16, 0.44), 0.07, 2).pop()
	k.push(Vector3(0, 0.66, -0.28)).rbox(Vector3(1.02, 0.42, 0.13), 0.06, 2).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(DARK, 0.25).tube([Vector3(g * 0.84, 0.50, 0), Vector3(g * 0.82, 1.05, 0), Vector3(g * 0.42, 1.52, 0), Vector3(0, 1.66, 0)], [0.05, 0.044, 0.040, 0.05], 7)
	k.push(Vector3(0, 1.44, 0), Vector3.ZERO, Vector3(1, 0.62, 1))
	K.hat(k, Vector3.ZERO, 0.62, K.NIGHT, K.ORANGE, 1.0)
	k.pop()
	k.pop()
	o["ferris_gondola"] = k
	for i in 3:                            # Drehtassen: Hexenkessel, aus jedem guckt ein Gespensterchen
		k = MeshKit.new()
		var c: Color = [K.PLUM, Color("5a9a3a"), K.RUSTY][i]
		k.paint(DARK, 0.5).push(Vector3(0, 0.04, 0)).lathe([Vector2(0.35, 0), Vector2(0.80, 0.06), Vector2(1.04, 0.30), Vector2(1.06, 0.56), Vector2(0.98, 0.74), Vector2(1.10, 0.80), Vector2(1.10, 0.88), Vector2(0.94, 0.88), Vector2(0.90, 0.60), Vector2(0.80, 0.24), Vector2(0, 0.20)], 28).pop()
		k.paint(c, 0.4).push(Vector3(0, 0.66, 0)).torus(1.06, 0.07, 28, 7).pop()
		for q in 5:
			var a := TAU * q / 5.0 + 0.4
			k.paint(K.SLIME, 0.8, 0.35).tube([Vector3(sin(a) * 0.98, 0.93, cos(a) * 0.98), Vector3(sin(a) * 1.13, 0.90, cos(a) * 1.13), Vector3(sin(a) * 1.13, 0.90 - 0.18 - 0.14 * (q % 2), cos(a) * 1.13)], [0.06, 0.075, 0.06], 7)
		K.ghost(k, Vector3(1.02, 0.62, 0.30), 0.46, CREAM, 2, true, 74.0)
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.3, 0)).cyl(0.05, 0.42, 0.01, 8).pop().push(Vector3(0, 0.74, 0)).torus(0.2, 0.035, 16, 6).pop()
		o["cups_cup%d" % i] = k
	for ci in 4:                           # Scooter: runde Kätzchen
		k = MeshKit.new()
		var c: Color = [Color("5a4a86"), K.ORANGE, Color("e9dcd0"), K.PLUM][ci]
		var c3: Color = [K.ORANGE, K.PLUM, K.PINK, K.SLIME][ci]
		k.paint(DARK, 0.4).push(Vector3(0, 0.12, 0)).rbox(Vector3(1.25, 0.17, 1.45), 0.08).pop()
		K.ell(k, Vector3(0, 0.36, -0.06), Vector3(0.68, 0.34, 0.80), c, Vector3.ZERO, 22)
		K.ell(k, Vector3(0, 0.27, -0.02), Vector3(0.66, 0.22, 0.78), c.lightened(0.25), Vector3.ZERO, 20)
		k.paint(c.darkened(0.3), 0.3).push(Vector3(0, 0.56, -0.12)).sph(Vector3(0.42, 0.14, 0.44), 14, 8).pop()
		k.paint(c3, 0.4).push(Vector3(0, 0.72, -0.52)).rbox(Vector3(0.8, 0.50, 0.18), 0.09).pop()
		K.cat_head(k, Vector3(0, 0.50, 0.62), 0.78, c, K.GOLD)
		for g: float in [-1.0, 1.0]:
			for z: float in [0.40, -0.52]:
				K.ell(k, Vector3(g * 0.58, 0.17, z), Vector3(0.19, 0.15, 0.22), c.darkened(0.06), Vector3.ZERO, 10)
		k.paint(c, 0.4)
		K.hose(k, [Vector3(0, 0.40, -0.80), Vector3(0.10, 0.70, -1.00), Vector3(-0.06, 1.05, -0.96), Vector3(0.10, 1.34, -1.02)], [0.12, 0.10, 0.09, 0.05], 8)
		o["bumper_car%d" % ci] = k
	_slide(o)


## Riesenrutsche: Hexenturm, um den sich eine grüne Schleimrutsche windet
static func _slide(o: Dictionary) -> void:
	var MM := ModelsMore
	var H := ModelsMore.SLIDE_H
	var k := MeshKit.new()
	queue(k, 3, 4, M.LILAC, M.SUN)
	k.push(Vector3(0, 0, -1.0))
	k.paint(FLOOR, 0.06).push(Vector3(0, 0.06, 0)).rbox(Vector3(5.8, 0.12, 5.8), 0.06).pop()
	k.paint(WOOD, 0.1).lathe([Vector2(1.45, 0.1), Vector2(1.16, 0.6), Vector2(1.0, H * 0.5), Vector2(1.04, H), Vector2(0, H)], 22)
	for i in 12:
		var a := TAU * i / 12.0
		k.paint(WOOD2, 0.1).tube([Vector3(sin(a) * 1.44, 0.1, cos(a) * 1.44), Vector3(sin(a + 0.1) * 1.17, 0.7, cos(a + 0.1) * 1.17), Vector3(sin(a + 0.2) * 1.02, H * 0.5, cos(a + 0.2) * 1.02), Vector3(sin(a) * 1.05, H, cos(a) * 1.05)], 0.06, 5)
	for i in 5:
		var a := i * 1.9
		var y := 1.2 + i * (H - 1.6) / 5.0
		window(k, Vector3(sin(a) * 1.04, y, cos(a) * 1.04), rad_to_deg(a), 0.62, 5.0 * sin(i * 2.0))
	k.paint(WOOD3, 0.2).push(Vector3(0, H, 0)).lathe([Vector2(0.9, -0.1), Vector2(1.34, 0.10), Vector2(1.34, 0.30), Vector2(0, 0.30)], 22).pop()
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		beam(k, Vector3(cos(a) * 1.10, H + 0.30, sin(a) * 1.10), Vector3(cos(a) * 1.10, H + 1.58, sin(a) * 1.10), 0.06, WOOD2)
	k.push(Vector3(0, H + 1.55, 0), Vector3.ZERO, Vector3(1, 0.86, 1))
	K.hat(k, Vector3.ZERO, 0.96, K.NIGHT, K.ORANGE, 1.0)
	k.pop()
	var c := Color("8fd63a")
	var n := 84
	var first := k.v.size()
	for i in n + 1:
		var p := MM.slide_point(float(i) / n)
		var out := Vector3(p.x, 0, p.z).normalized()
		for q in 5:
			var u := q / 4.0 * 2.0 - 1.0
			k.paint(K.SLIME.lightened(0.18 * (1.0 - absf(u))), 0.85, 0.18)
			k._vert(p + out * u * 0.42 + Vector3.UP * 0.05 * u * u, Vector3.UP - out * u * 0.3)
	k._grid(first, 5, n + 1)
	for side in 2:
		first = k.v.size()
		k.paint(c, 0.6, 0.08)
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
		if i % 4 == 2 and i < n - 4:                 # Schleimnasen am Rand
			var l := 0.35 + 0.30 * absf(sin(i * 1.7))
			k.paint(c, 0.8, 0.12).tube([p + out * 0.50 + Vector3.UP * 0.28, p + out * 0.60 + Vector3.UP * 0.16, p + out * 0.60 + Vector3.UP * (0.16 - l)], [0.10, 0.10, 0.075], 7)
	k.paint(DARK, 0.3).tube(under, 0.36, 9)
	k.paint(c.lightened(0.10), 0.7, 0.12).tube(rim, 0.10, 7)
	doorway(k, Vector3(0.62, 0.12, 1.26), K.RUSTY, 0.78)
	K.cauldron(k, Vector3(-2.25, 0.12, 2.1), 0.42)
	for q: Array in [[2.35, -2.3, 0.44], [-2.35, -2.2, 0.36]]:
		K.pumpkin(k, Vector3(q[0], 0.1, q[1]), q[2], K.ORANGE, 1, 0.0, true, 30)
	k.pop()
	o["slide_base"] = k


## Die übrigen Bahnen: Zirkusfarben werden Lila, Orange, Gold und Schleimgrün.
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
			var to := spooky(c)
			if c.g > c.r and c.g > c.b and k.v[i].y < 0.2:
				to = Color("8f7ca8")
			var l := clampf(0.62 + c.v * 0.42, 0.72, 1.04)
			k.c[i] = Color(to.r * l, to.g * l, to.b * l, c.a).lerp(c, 0.06)
