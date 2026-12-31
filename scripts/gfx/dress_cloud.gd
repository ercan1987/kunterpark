class_name DressCloud
extends RefCounted
## Das Wolkenkleid: Bauschwolken, Pastell, Zuckerwatte, goldene Sterne und Regenbögen. Aufbau wie DressDesert, DressSnow und DressJungle.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const PUFF := Color("fbf9ff")
const PUFF2 := Color("e6e4fa")
const ROSE := Color("f7b3cf")
const LILA := Color("c9b0ee")
const SKYB := Color("a5d4f7")
const MINT := Color("aee6cf")
const BUTTER := Color("fbe39a")
const PEACH := Color("fac6a4")
const GOLD := Color("f3c04b")
const INK := Color("4a4266")
const BOW := [Color("f58fa0"), Color("fab777"), Color("fae07c"), Color("9bdca0"), Color("8fc8f5"), Color("bfa2ea")]
const NAMES := ["hotel_", "staff_cleaner", "staff_mechanic", "staff_guard", "staff_watch", "shop_", "seller_shop_", "toilet_door", "world_gate", "world_fence", "desk_booth", "desk_post", "deco_bench", "deco_lamp", "deco_bin", "deco_flowers", "deco_planter",
	"ferris_base", "ferris_wheel", "ferris_gondola", "cups_base", "cups_cup", "bumper_base", "bumper_car", "slide_base", "train_base", "train_tail", "train_piece", "train_piecehi", "stage_base", "puppet_base", "fun_base",
	"comet_base", "dream_base", "game_ducks", "game_cans", "game_wheel", "game_rings", "game_whack", "game_race", "game_claw", "held_ice", "toss_ice", "held_donut", "toss_donut", "held_cup", "toss_cup"]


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
	_tint(o)


# --- Bausteine -----------------------------------------------------------------------------------------------------

## Bauschwolke, p = Mitte unten, w × h × d ungefähr. n Bäusche rundherum.
static func cloud(k: MeshKit, p: Vector3, size: Vector3, n := 7, c := PUFF, seg := 11) -> void:
	k.push(p)
	if maxf(size.x, size.z) > 4.0:         # große Wolke: Rand aus vielen runden Bäuschen statt aus flachen Fladen
		var b := clampf(size.y * 0.72, 0.42, 0.95)
		var m := int(PI * (size.x + size.z) * 0.5 / (b * 1.15))
		k.paint(c, 0.06).push(Vector3(0, size.y * 0.30, 0)).sph(Vector3(size.x * 0.49, size.y * 0.55, size.z * 0.49), 36, 9).pop()
		for i in m:
			var a := TAU * i / m
			var q := b * (0.86 + 0.24 * sin(i * 2.7))
			var d := Vector3(cos(a), 0, sin(a))
			var e := 1.0 / maxf(0.001, pow(pow(absf(d.x), 3.0) + pow(absf(d.z), 3.0), 1.0 / 3.0))
			k.paint(c.lerp(PUFF2, 0.35 * (i % 2)), 0.06).push(Vector3(d.x * e * (size.x * 0.5 - q * 0.7), q * 0.42, d.z * e * (size.z * 0.5 - q * 0.7))).sph(Vector3(q, q * 0.78, q), seg, seg * 2 / 3).pop()
		k.pop()
		return
	k.paint(c, 0.06).push(Vector3(0, size.y * 0.45, 0)).sph(Vector3(size.x * 0.36, size.y * 0.52, size.z * 0.38), seg + 3, seg * 2 / 3 + 1).pop()
	for i in n:
		var a := TAU * i / n + 0.3
		var r := 0.21 + 0.055 * sin(i * 2.7)
		k.paint(c.lerp(PUFF2, 0.35 * (i % 2)), 0.06).push(Vector3(cos(a) * size.x * 0.31, size.y * (0.30 + 0.08 * sin(i * 1.9)), sin(a) * size.z * 0.31)).sph(Vector3(size.x * r, size.y * (0.32 + 0.06 * (i % 2)), size.z * r), seg, seg * 2 / 3).pop()
	k.pop()


static func star(k: MeshKit, p: Vector3, r: float, c := GOLD, yaw := 0.0, glow := 0.25, face := false) -> void:
	k.push(p, Vector3(0, yaw, 0))
	k.paint(c, 0.6, glow).prism(MeshKit.star(5, r, r * 0.52), r * 0.30)
	if face:
		for g: float in [-1.0, 1.0]:
			M.eye(k, Vector3(g * r * 0.21, r * 0.10, r * 0.17), r * 0.12)
			k.paint(ROSE.darkened(0.05), 0.3).push(Vector3(g * r * 0.36, -r * 0.08, r * 0.155)).sph(Vector3(r * 0.09, r * 0.06, r * 0.03), 7, 4).pop()
		M.smile(k, Vector3(0, -r * 0.12, r * 0.165), r * 0.15, r * 0.03, r * 0.04)
	k.pop()


## Regenbogen, Fuß links und rechts bei y = p.y, Außenradius r, Bandbreite w
static func rainbow(k: MeshKit, p: Vector3, r: float, w: float, depth := 0.0, seg := 22, cap := true) -> void:
	for q in 6:
		var pts := []
		for i in seg + 1:
			var a := PI * i / seg
			pts.push_back(p + Vector3(-cos(a), sin(a), 0) * (r - w * (q + 0.5) / 6.0))
		k.paint(BOW[q], 0.45, 0.08).tube(pts, maxf(w / 11.5, depth), 7, false)
	if cap:
		for g: float in [-1.0, 1.0]:
			cloud(k, p + Vector3(g * (r - w * 0.5), -w * 0.45, 0), Vector3(w * 2.3, w * 1.25, w * 1.9), 6)


## Zuckerstange: gedrehte Säule in zwei Farben
static func cane(k: MeshKit, p: Vector3, h: float, r: float, c := ROSE, seg := 8) -> void:
	k.push(p)
	k.paint(PUFF, 0.5).cyl(r, h, r * 0.3, 10)
	for s in 2:
		var pts := []
		for i in seg * 2 + 1:
			var u := i / (seg * 2.0)
			var a := u * TAU * h / (r * 9.0) + s * PI
			pts.push_back(Vector3(cos(a) * r * 0.86, u * h, sin(a) * r * 0.86))
		k.paint(c, 0.5).tube(pts, r * 0.36, 5, false)
	k.paint(GOLD, 0.7).push(Vector3(0, h, 0)).lathe([Vector2(r * 1.35, -r * 0.4), Vector2(r * 1.35, r * 0.3), Vector2(0, r * 0.5)], 11).pop().push(Vector3(0, 0, 0)).lathe([Vector2(r * 1.5, 0), Vector2(r * 1.35, r * 0.6), Vector2(r * 0.9, r * 0.75)], 11).pop()
	k.pop()


## Laterne: leuchtender Stern in einer Glaskugel, hängt bei p
static func lantern(k: MeshKit, p: Vector3, s: float) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(Color("fff2b8"), 0.6, 1.5).push(Vector3(0, 0.0, -0.04)).prism(MeshKit.star(5, 0.17, 0.09), 0.09).pop()
	k.paint(GOLD, 0.8)
	for i in 4:
		var a := TAU * i / 4.0
		k.tube([Vector3(0, 0.20, 0), Vector3(cos(a) * 0.16, 0.12, sin(a) * 0.16), Vector3(cos(a) * 0.19, 0, sin(a) * 0.19), Vector3(cos(a) * 0.13, -0.14, sin(a) * 0.13), Vector3(0, -0.20, 0)], 0.012, 4, false)
	k.push(Vector3(0, 0.20, 0)).lathe([Vector2(0.09, 0), Vector2(0.05, 0.05), Vector2(0, 0.08)], 9).pop().push(Vector3(0, 0.31, 0), Vector3(90, 0, 0)).torus(0.04, 0.012, 9, 4).pop().push(Vector3(0, -0.23, 0)).ball(0.035, 6).pop()
	k.pop()


## Perlenschnur mit Sternchen, durchhängend
static func beads(k: MeshKit, a: Vector3, b: Vector3, sag: float, n: int, c := PUFF, s := 0.04) -> void:
	for i in n + 1:
		var t := float(i) / n
		var p := a.lerp(b, t) - Vector3(0, sin(t * PI) * sag, 0)
		if i % 4 == 2:
			k.paint(GOLD, 0.6, 0.35).push(p - Vector3(0, s * 1.4, s * 0.5)).prism(MeshKit.star(5, s * 2.1, s * 1.05), s).pop()
		else:
			k.paint([c, PUFF][i % 2], 0.6).push(p).ball(s, 6).pop()


## Weiches Dach wie aufgetürmte Zuckerwatte, p = Traufe Mitte
static func swirl(k: MeshKit, p: Vector3, r: float, h: float, c := ROSE, c2 := PUFF, turns := 4) -> void:
	k.push(p)
	k.paint(c.darkened(0.08), 0.08).push(Vector3(0, -0.04, 0)).cyl(r * 0.94, 0.10, 0.03, 18).pop()
	for i in turns:
		var u := float(i) / turns
		var rr := r * pow(1.0 - u, 0.8)
		var th := h / turns * 0.70
		k.paint(c.lerp(c2, 0.30 * (i % 2)), 0.08).push(Vector3(0, h * u * 0.92 + th * 0.55, 0), Vector3(3 * (1 if i % 2 else -1), i * 40, 0)).push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.86, 1)).torus(rr * 0.70, rr * 0.34, 22, 9).pop().pop()
		k.push(Vector3(0, h * u * 0.92 + th * 0.55, 0)).sph(Vector3(rr * 0.75, th * 0.8, rr * 0.75), 12, 6).pop()
	k.paint(c.lerp(c2, 0.2), 0.08).push(Vector3(0, h * 0.86, 0)).lathe([Vector2(r * 0.24, 0), Vector2(r * 0.17, h * 0.12), Vector2(0, h * 0.24)], 11).pop()
	k.pop()


static func _arch(w: float, h: float) -> PackedVector2Array:
	return DressSnow._arch(w, h)


static func window(k: MeshKit, p: Vector3, yaw := 0.0, s := 1.0, c := SKYB) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	k.paint(PUFF, 0.3).push(Vector3(0, -0.03, -0.03)).prism(_arch(0.38, 0.92), 0.14).pop()
	k.paint(Color("fff0b4"), 0.4, 1.0).push(Vector3(0, 0.05, 0.0)).prism(_arch(0.28, 0.76), 0.16).pop()
	k.paint(c, 0.4).push(Vector3(0, 0.42, 0.10)).rbox(Vector3(0.56, 0.045, 0.04), 0.01, 1).pop().push(Vector3(0, 0.42, 0.10)).rbox(Vector3(0.045, 0.74, 0.04), 0.01, 1).pop()
	cloud(k, Vector3(0, -0.14, 0.08), Vector3(1.0, 0.26, 0.36), 5, PUFF, 8)
	k.pop()


static func doorway(k: MeshKit, p: Vector3, c: Color, s := 1.0) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(GOLD, 0.6).prism(_arch(0.62, 1.86), 0.16)
	k.paint(c, 0.4).push(Vector3(0, 0, 0.05)).prism(_arch(0.52, 1.72), 0.16).pop()
	k.paint(c.lightened(0.25), 0.4).push(Vector3(0, 0.12, 0.10)).prism(_arch(0.36, 1.34), 0.14).pop()
	star(k, Vector3(0, 1.10, 0.25), 0.20, BUTTER, 0.0, 0.8)
	k.paint(GOLD, 0.8).push(Vector3(0.34, 0.80, 0.26)).ball(0.065, 9).pop()
	k.pop()
	for g: float in [-1.0, 1.0]:
		cloud(k, p + Vector3(g * 0.78 * s, 0, 0.16), Vector3(0.62, 0.42, 0.5) * s, 5, PUFF, 9)


## Flügelpaar am Rücken, Ansatz bei p, öffnet sich nach ±x, leicht nach hinten (-z)
static func wings(k: MeshKit, p: Vector3, s: float, c := PUFF) -> void:
	for g: float in [-1.0, 1.0]:
		k.push(p, Vector3(0, g * 24, 0), Vector3.ONE * s)
		for i in 4:
			k.paint(c.lerp(PUFF2, 0.25 * i), 0.2).push(Vector3(g * (0.30 + 0.05 * (3 - i)), 0.16 - i * 0.13, -0.02 * i), Vector3(0, 0, g * (36 - i * 24))).sph(Vector3(0.34 - i * 0.045, 0.095, 0.05), 11, 6).pop()
		k.paint(c, 0.2).push(Vector3(g * 0.10, 0.02, 0.0)).sph(Vector3(0.13, 0.17, 0.07), 9, 6).pop()
		k.pop()


## Heiligenschein über dem Kopf und ein Wolkenhütchen, sitzt auf dem Kopf bei (0, 0, 0). r = Kopfbreite
static func cap(k: MeshKit, c: Color, r: float) -> void:
	k.push(Vector3(0, r * 0.62, -r * 0.10), Vector3(-9, 0, 0))
	for i in 8:
		var a := TAU * i / 8.0
		k.paint(PUFF.lerp(PUFF2, 0.4 * (i % 2)), 0.06).push(Vector3(cos(a) * r * 0.66, r * 0.03 * (i % 2), sin(a) * r * 0.62)).sph(Vector3(r * 0.33, r * 0.27, r * 0.32), 9, 6).pop()
	k.paint(PUFF, 0.06).push(Vector3(0, r * 0.14, 0)).sph(Vector3(r * 0.68, r * 0.42, r * 0.66), 14, 8).pop()
	star(k, Vector3(r * 0.42, r * 0.22, r * 0.74), r * 0.26, c, 24.0, 0.2)
	k.pop()
	k.paint(GOLD.lightened(0.1), 0.7, 0.9).push(Vector3(0, r * 1.62, -r * 0.12), Vector3(8, 0, 6)).torus(r * 0.62, r * 0.085, 24, 7).pop()


static func crescent(k: MeshKit, r: float, n := 16, sides := 16) -> void:      ## glatte Sichel, offen nach +x
	var pts := []
	var w := []
	for i in n + 1:
		var t := float(i) / n
		var a := deg_to_rad(lerpf(50.0, 310.0, t))
		pts.push_back(Vector3(cos(a) * 0.80 + 0.08, sin(a) * 0.95, 0) * r)
		w.push_back(r * (0.02 + 0.37 * pow(sin(t * PI), 0.8)))
	k.tube(pts, w, sides)


static func moon(k: MeshKit, p: Vector3, r: float, c := BUTTER, yaw := 0.0, asleep := false, glow := 0.35) -> void:      ## Mondsichel, Gesicht schaut nach +z
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * r)
	k.paint(c, 0.4, glow)
	crescent(k, 1.0, 14, 14)
	k.push(Vector3(-0.36, -0.05, 0.04)).sph(Vector3(0.17, 0.13, 0.13), 10, 7).pop()
	if asleep:
		k.paint(INK, 0.5).tube([Vector3(-0.72, 0.20, 0.36), Vector3(-0.60, 0.13, 0.36), Vector3(-0.48, 0.20, 0.32)], 0.022, 5)
	else:
		M.eye(k, Vector3(-0.60, 0.18, 0.345), 0.075)
	k.paint(ROSE, 0.2).push(Vector3(-0.72, -0.08, 0.35)).sph(Vector3(0.09, 0.06, 0.03), 8, 5).pop()
	M.smile(k, Vector3(-0.50, -0.20, 0.33), 0.12, 0.02, 0.05)
	k.pop()


# --- Buden: wird von ModelsFilm gerufen ----------------------------------------------------------------------------

static func counter(k: MeshKit, c1: Color, c2: Color) -> void:
	var a := soft(c1)
	var b := soft(c2)
	cloud(k, Vector3(0, -0.04, 0), Vector3(2.35, 0.26, 2.35), 10, PUFF, 10)
	k.paint(PUFF, 0.12).push(Vector3(0, 0.07, 0)).cyl(0.90, 0.10, 0.04, 20).pop()
	k.paint(a.lerp(PUFF, 0.35), 0.2).push(Vector3(0, 0.48, -0.02)).rbox(Vector3(1.62, 0.74, 1.42), 0.18, 3).pop()
	for i in 5:                            # weiche Streifen vorn
		k.paint([a, PUFF][i % 2], 0.25).push(Vector3(-0.60 + i * 0.30, 0.48, 0.66)).rbox(Vector3(0.29, 0.68, 0.09), 0.04, 2).pop()
	for s: float in [-1.0, 1.0]:
		for i in 4:
			k.paint([a, PUFF][i % 2], 0.25).push(Vector3(s * 0.79, 0.48, -0.48 + i * 0.30)).rbox(Vector3(0.07, 0.68, 0.29), 0.03, 1).pop()
	k.paint(PUFF, 0.35).push(Vector3(0, 0.895, 0.28)).rbox(Vector3(1.92, 0.12, 0.96), 0.055, 3).pop()
	k.paint(GOLD, 0.7).push(Vector3(0, 0.835, 0.755)).rbox(Vector3(1.86, 0.045, 0.05), 0.02, 1).pop()
	for i in 9:                            # Bogenkante
		k.paint([b, PUFF][i % 2], 0.25).push(Vector3(-0.80 + i * 0.20, 0.79, 0.755)).sph(Vector3(0.10, 0.10, 0.035), 9, 5).pop()
	star(k, Vector3(0, 0.44, 0.73), 0.24, GOLD, 0.0, 0.25, true)
	for s: float in [-1.0, 1.0]:
		star(k, Vector3(s * 0.52, 0.40, 0.725), 0.10, BUTTER, 0.0, 0.3)
		cloud(k, Vector3(s * 0.86, 0.02, 0.74), Vector3(0.62, 0.34, 0.44), 5, PUFF, 8)


## Wolkendach auf Zuckerstangen, unter dem Rand Regenbogenbögen
static func awning(k: MeshKit, y: float, c1: Color, c2: Color) -> void:
	var a := soft(c1)
	for x: float in [-0.82, 0.82]:
		for z: float in [-0.76, 0.76]:
			cane(k, Vector3(x, 0.08, z), y - 0.02, 0.055, a, 7)
	k.paint(PUFF, 0.1).push(Vector3(0, y + 0.10, 0)).rbox(Vector3(1.90, 0.16, 1.90), 0.07, 2).pop()
	for i in 5:                            # Bäusche oben, die Mitte bleibt flach für das Schild
		for q in 2:
			var s := -1.0 if q == 0 else 1.0
			k.paint(PUFF.lerp(PUFF2, 0.4 * ((i + q) % 2)), 0.06).push(Vector3(s * 0.86, y + 0.20 + 0.03 * (i % 2), -0.82 + i * 0.41)).sph(Vector3(0.30, 0.22, 0.29), 10, 7).pop()
			k.push(Vector3(-0.82 + i * 0.41, y + 0.20 + 0.03 * ((i + 1) % 2), s * 0.86)).sph(Vector3(0.29, 0.22, 0.29), 10, 7).pop()
	k.paint(PUFF, 0.06).push(Vector3(0, y + 0.16, 0)).sph(Vector3(0.86, 0.20, 0.86), 16, 7).pop()
	for i in 9:                            # Regenbogenkante
		k.paint(BOW[i % 6], 0.3).push(Vector3(-0.84 + i * 0.21, y + 0.02, 0.96)).sph(Vector3(0.105, 0.15, 0.04), 9, 6).pop()
	for s: float in [-1.0, 1.0]:
		for i in 9:
			k.paint(BOW[i % 6], 0.3).push(Vector3(s * 0.96, y + 0.02, -0.84 + i * 0.21)).sph(Vector3(0.04, 0.15, 0.105), 9, 6).pop()
		lantern(k, Vector3(s * 0.92, y - 0.42, 0.94), 0.80)


static func booth(k: MeshKit, c1: Color, c2: Color) -> void:
	c1 = soft(c1)
	c2 = soft(c2)
	cloud(k, Vector3(0, -0.06, 0), Vector3(6.6, 0.34, 4.6), 16, PUFF, 11)
	k.paint(PUFF, 0.1).push(Vector3(0, 0.07, 0)).rbox(Vector3(5.7, 0.12, 3.7), 0.05).pop()
	for i in 9:                            # Rückwand in weichen Streifen mit Sternen
		k.paint([c1.lerp(PUFF, 0.25), PUFF][i % 2], 0.2).push(Vector3(-2.42 + i * 0.605, 1.4, -1.74)).rbox(Vector3(0.60, 2.6, 0.16), 0.05, 2).pop()
	for i in 7:
		star(k, Vector3(-2.2 + i * 0.73, 2.15 + 0.22 * (i % 2), -1.62), 0.13, BUTTER, 0.0, 0.5)
	for s: float in [-1.0, 1.0]:
		for i in 4:
			k.paint([PUFF, c1.lerp(PUFF, 0.25)][i % 2], 0.2).push(Vector3(s * 2.70, 1.4, -1.40 + i * 0.62)).rbox(Vector3(0.16, 2.6, 0.61), 0.05, 2).pop()
		cane(k, Vector3(s * 2.70, 0.1, 1.06), 2.7, 0.14, c1, 12)
		star(k, Vector3(s * 2.70, 3.45, 1.30), 0.36, GOLD, 0.0, 0.4, true)
	k.paint(c1.lerp(PUFF, 0.3), 0.25).push(Vector3(0, 0.52, 0.95)).rbox(Vector3(5.2, 0.84, 0.16), 0.06, 2).pop()
	for i in 9:
		k.paint([PUFF, c2][i % 2], 0.25).push(Vector3(-2.36 + i * 0.59, 0.52, 1.03)).rbox(Vector3(0.52, 0.70, 0.07), 0.03, 2).pop()
	k.paint(PUFF, 0.35).push(Vector3(0, 0.96, 0.95)).rbox(Vector3(5.5, 0.14, 0.56), 0.065, 3).pop()
	for i in 4:
		star(k, Vector3(-1.77 + i * 1.18, 0.52, 1.10), 0.21, GOLD, 0.0, 0.25)
	k.paint(PUFF, 0.1).push(Vector3(0, 2.86, -0.25)).rbox(Vector3(5.7, 0.18, 3.4), 0.08, 2).pop()
	for i in 13:                           # Wolkendach
		var x := -2.72 + i * 0.453
		for z: float in [-1.85, 1.35]:
			k.paint(PUFF.lerp(PUFF2, 0.4 * (i % 2)), 0.06).push(Vector3(x, 3.02 + 0.05 * (i % 2), z)).sph(Vector3(0.40, 0.32, 0.40), 11, 7).pop()
	for i in 7:
		for s: float in [-1.0, 1.0]:
			k.paint(PUFF.lerp(PUFF2, 0.4 * (i % 2)), 0.06).push(Vector3(s * 2.76, 3.02, -1.7 + i * 0.48)).sph(Vector3(0.38, 0.32, 0.38), 11, 7).pop()
	k.paint(PUFF, 0.06).push(Vector3(0, 2.96, -0.25)).sph(Vector3(2.7, 0.26, 1.6), 20, 7).pop()
	for i in 19:
		k.paint(BOW[i % 6], 0.3).push(Vector3(-2.52 + i * 0.28, 2.70, 1.52)).sph(Vector3(0.14, 0.24, 0.05), 9, 6).pop()
	for x: float in [-1.6, 0.0, 1.6]:
		lantern(k, Vector3(x, 2.10, 1.15), 1.2)


## Eingang der Bahnen: Wolkenteppich, goldene Sternpfosten mit Perlenschnur
static func queue(k: MeshKit, w: int, d: int, c1: Color, c2: Color) -> void:
	var hw := w * 1.0
	var zf := d * 1.0
	k.paint(PUFF2, 0.1).push(Vector3(0, 0.035, zf - 1.0)).rbox(Vector3(w * 2 - 0.12, 0.08, 1.9), 0.035, 1).pop()
	for i in 6:
		k.paint(BOW[i], 0.3).push(Vector3(0, 0.082, zf - 1.62 + i * 0.25)).rbox(Vector3(1.9, 0.025, 0.24), 0.01, 1).pop()
	for s: float in [-1.0, 1.0]:
		var last := Vector3.ZERO
		var n := int((hw - 1.3) / 1.5) + 1
		for i in n + 1:
			var p := Vector3(s * lerpf(1.25, hw - 0.35, float(i) / n), 0.06, zf - 0.62)
			k.paint([soft(c1), soft(c2)][i % 2], 0.4).push(p).lathe([Vector2(0.13, 0), Vector2(0.10, 0.08), Vector2(0.045, 0.14), Vector2(0.045, 0.70), Vector2(0, 0.70)], 9).pop()
			star(k, p + Vector3(0, 0.80, -0.03), 0.15, GOLD, 0.0, 0.3)
			if i > 0:
				beads(k, last + Vector3.UP * 0.60, p + Vector3.UP * 0.60, 0.16, 11, soft(c1), 0.038)
			last = p


## Jede Farbe als Pastell
static func soft(c: Color) -> Color:
	if c.s < 0.14:
		return PUFF.lerp(c, 0.1)
	var t := hue(c)
	return t


static func hue(c: Color) -> Color:
	var h := c.h
	if h < 0.035 or h > 0.90:
		return ROSE
	if h < 0.095:
		return PEACH if c.v > 0.62 else LILA
	if h < 0.18:
		return BUTTER
	if h < 0.47:
		return MINT
	if h < 0.68:
		return SKYB
	return LILA


# --- Leute ---------------------------------------------------------------------------------------------------------

## Helfer: Heiligenschein, Wolkenhütchen und kleine Flügel.
static func _crew(o: Dictionary) -> void:
	for e: Array in [["cleaner", MINT.darkened(0.12), ROSE], ["mechanic", PEACH.darkened(0.08), SKYB], ["guard", SKYB.darkened(0.12), BUTTER], ["watch", LILA.darkened(0.12), BUTTER]]:
		var k: MeshKit = o["staff_" + e[0]]
		ModelsFolk.strip(k, Vector2(5, 6))
		if e[0] == "cleaner":
			ModelsFolk.strip(k, Vector2(0, 6))
		var from := k.v.size()
		k.part = Vector2(5, 6)
		k.push(Vector3(0, 0.90, 0))
		cap(k, GOLD, 0.252)
		k.pop()
		k.part = Vector2(0, 6)
		wings(k, Vector3(0, 0.48, -0.19), 0.62)
		k.paint(e[2], 0.15).push(Vector3(0, 0.640, 0.0), Vector3(8, 0, 0)).torus(0.148, 0.036, 18, 6).pop()
		star(k, Vector3(0, 0.565, 0.185), 0.062, GOLD, 0.0, 0.3)
		ModelsFolk.fit(k, from)


# --- Essen und Trinken ----------------------------------------------------------------------------------------------

## Sternenkeks mit Zuckerguss, r = Radius, schaut nach +z
static func cookie(k: MeshKit, r: float, c := ROSE) -> void:
	k.paint(Color("e2b06e"), 0.15).push(Vector3(0, 0, -r * 0.13)).prism(MeshKit.star(5, r, r * 0.62), r * 0.24).pop()
	k.paint(c, 0.5).push(Vector3(0, 0, r * 0.06)).prism(MeshKit.star(5, r * 0.82, r * 0.50), r * 0.12).pop()
	for i in 11:
		var a := i * 2.4
		var q := r * 0.15 * sqrt(i)
		k.paint([PUFF, BUTTER, SKYB, MINT][i % 4], 0.5).push(Vector3(cos(a) * q, sin(a) * q, r * 0.19), Vector3(0, 0, i * 50)).sph(Vector3(r * 0.075, r * 0.028, r * 0.03), 6, 4).pop()


## Wolkeneis in der Waffel, Spitze bei y = 0, h ungefähr 1
static func cone(k: MeshKit, s: float, n := 3) -> void:
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * s)
	k.paint(Color("e2b06e"), 0.15).lathe([Vector2(0.02, 0), Vector2(0.21, 0.46), Vector2(0.24, 0.48), Vector2(0.24, 0.54), Vector2(0, 0.52)], 14)
	for i in 6:
		var a := TAU * i / 6
		k.paint(Color("c88f4e"), 0.1).rod(Vector3(cos(a) * 0.03, 0.04, sin(a) * 0.03), Vector3(cos(a + 0.8) * 0.215, 0.47, sin(a + 0.8) * 0.215), 0.012, 4)
	for q in n:
		var c: Color = [ROSE, SKYB, PUFF][q % 3]
		cloud(k, Vector3(0, 0.48 + q * 0.21, 0), Vector3(0.78 - q * 0.17, 0.40, 0.78 - q * 0.17), 7, c, 9)
	star(k, Vector3(0.05, 0.60 + n * 0.21, 0), 0.12, GOLD, 0.0, 0.4)
	k.pop()


## Glas mit Regenbogenlimo, r = Radius, h = Höhe
static func soda(k: MeshKit, r: float, h: float) -> void:
	for i in 6:
		k.paint(BOW[5 - i], 0.85, 0.14).push(Vector3(0, h * i / 6.0, 0)).lathe([Vector2(r * (0.78 + 0.036 * i), 0), Vector2(r * (0.816 + 0.036 * i), h / 6.0), Vector2(0, h / 6.0)], 18).pop()
	k.paint(Color("eef6ff"), 0.95).push(Vector3(0, h, 0)).torus(r * 1.0, r * 0.05, 20, 5).pop()
	cloud(k, Vector3(0, h * 0.97, 0), Vector3(r * 1.9, r * 0.85, r * 1.9), 7, PUFF, 9)
	k.paint(ROSE, 0.5).rod(Vector3(r * 0.2, h * 0.9, 0), Vector3(r * 0.62, h * 1.62, 0), r * 0.09, 7)


static func _food(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Regenbogenlimo
	ModelsMore._stand(k, M.SKY, M.PINK, M.SKY)
	k.push(Vector3(0, 2.14, 0))
	soda(k, 0.52, 1.15)
	k.pop()
	o["shop_drink"] = k
	k = MeshKit.new()                      # Wolkeneis
	ModelsMore._stand(k, M.PINK, M.SKY, M.PINK)
	k.push(Vector3(0, 2.02, 0))
	cone(k, 1.65)
	k.pop()
	o["shop_ice"] = k
	k = MeshKit.new()                      # Sternenbäckerei
	ModelsMore._stand(k, M.LILAC, M.SUN, M.LILAC)
	k.push(Vector3(0, 2.92, 0.05), Vector3(-6, 0, 6))
	cookie(k, 0.82)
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
						k.push(Vector3(0, -0.07, 0))
						cone(k, 0.27 * s, n + 1)
						k.pop()
					"donut":
						for i in [1, 1, 3][n] as int:
							k.push(Vector3(0, 0.10 * s + i * 0.02, i * 0.035 - 0.03 * float(n == 2)), Vector3(0, 0, i * 24))
							cookie(k, 0.105 * (s if n < 2 else 1.15), [ROSE, SKYB, BUTTER][i])
							k.pop()
					"cup":
						k.push(Vector3(0, -0.06, 0))
						soda(k, 0.058 * s, 0.15 * s)
						k.pop()
				if what == "held_":
					ModelsFolk.fit(k, 0)
				o[key] = k


# --- Dienste -------------------------------------------------------------------------------------------------------

static func _service(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Schutzengelstation
	cloud(k, Vector3(0, -0.04, 0), Vector3(2.3, 0.28, 2.3), 10, PUFF, 10)
	k.paint(PUFF, 0.15).push(Vector3(0, 0.90, -0.05)).rbox(Vector3(1.54, 1.66, 1.38), 0.26, 4).pop()
	k.paint(ROSE, 0.2).push(Vector3(0, 0.34, -0.05)).rbox(Vector3(1.58, 0.42, 1.42), 0.10, 2).pop()
	swirl(k, Vector3(0, 1.74, -0.05), 1.10, 0.95, ROSE, PUFF, 3)
	k.push(Vector3(0, 2.98, 0.12), Vector3(0, 0, 12))
	k.paint(Color("f8bcae"), 0.35).rbox(Vector3(1.35, 0.54, 0.20), 0.25, 4)
	k.paint(Color("fff1ea"), 0.25).rbox(Vector3(0.48, 0.48, 0.26), 0.07, 2)
	for i in 4:
		k.paint(Color("e08d80"), 0.2).push(Vector3([-0.48, -0.36, 0.36, 0.48][i], [0.1, -0.12, 0.12, -0.1][i], 0.10)).sph(Vector3(0.04, 0.04, 0.02), 8, 5).pop()
	k.pop()
	wings(k, Vector3(0, 3.0, 0.02), 1.5)
	k.push(Vector3(0, 0.10, 0.62))
	k.paint(GOLD, 0.6).prism(_arch(0.40, 1.22), 0.08)
	k.paint(ROSE.darkened(0.08), 0.4).push(Vector3(0, 0, 0.02)).prism(_arch(0.32, 1.10), 0.08).pop()
	k.pop()
	k.push(Vector3(0, 1.50, 0.68)).paint(Color.WHITE, 0.4).rbox(Vector3(0.38, 0.38, 0.06), 0.08, 2)
	k.paint(Color("e76f86"), 0.5, 0.2).push(Vector3(0, 0, 0.035)).rbox(Vector3(0.26, 0.09, 0.04), 0.03, 1).pop().push(Vector3(0, 0, 0.035)).rbox(Vector3(0.09, 0.26, 0.04), 0.03, 1).pop()
	k.pop()
	o["shop_firstaid"] = k
	k = MeshKit.new()                      # Himmelskarte
	cloud(k, Vector3(0, -0.04, 0), Vector3(2.0, 0.30, 1.6), 9, PUFF, 10)
	for s: float in [-1.0, 1.0]:
		cane(k, Vector3(s * 0.72, 0.08, 0), 2.05, 0.075, [ROSE, SKYB][int(s > 0)], 9)
	k.paint(LILA, 0.2).push(Vector3(0, 1.28, 0)).rbox(Vector3(1.38, 1.22, 0.12), 0.10, 3).pop()
	k.paint(Color("fffaf0"), 0.1).push(Vector3(0, 1.28, 0.065)).rbox(Vector3(1.22, 1.06, 0.03), 0.06, 2).pop()
	k.paint(SKYB, 0.3).tube([Vector3(-0.45, 0.95, 0.09), Vector3(-0.25, 1.22, 0.09), Vector3(0.02, 1.12, 0.09), Vector3(0.18, 1.42, 0.09), Vector3(0.44, 1.56, 0.09)], 0.026, 5)
	for e: Array in [[-0.45, 0.95, GOLD], [0.02, 1.12, ROSE], [0.44, 1.56, GOLD], [-0.30, 1.60, MINT], [0.36, 1.02, LILA]]:
		star(k, Vector3(e[0], e[1], 0.085), 0.09, e[2], 0.0, 0.2)
	cloud(k, Vector3(0, 1.90, 0), Vector3(1.9, 0.42, 0.55), 8, PUFF, 10)
	k.paint(SKYB.darkened(0.12), 0.6, 0.15).push(Vector3(0, 2.62, 0), Vector3(90, 0, 0)).push(Vector3(0, -0.06, 0)).cyl(0.32, 0.12, 0.04, 22).pop().pop()
	k.paint(GOLD, 0.8).push(Vector3(0, 2.62, 0), Vector3(90, 0, 0)).torus(0.32, 0.045, 22, 6).pop()
	k.paint(Color.WHITE, 0.6, 0.3).push(Vector3(0, 2.57, 0.075)).rbox(Vector3(0.09, 0.24, 0.04), 0.02, 1).pop().push(Vector3(0, 2.76, 0.075)).ball(0.055, 10).pop()
	o["shop_info"] = k
	k = MeshKit.new()                      # Mondschale mit Sternblumen
	k.paint(LILA, 0.4).lathe([Vector2(0, 0), Vector2(0.22, 0), Vector2(0.38, 0.22), Vector2(0.40, 0.44), Vector2(0.34, 0.46), Vector2(0, 0.40)], 18)
	k.paint(GOLD, 0.7).push(Vector3(0, 0.45, 0)).torus(0.38, 0.035, 20, 5).pop()
	cloud(k, Vector3(0, 0.34, 0), Vector3(0.82, 0.30, 0.82), 7, PUFF, 9)
	for i in 6:
		var a := i * 1.05
		starflower(k, Vector3(cos(a) * 0.22, 0.46, sin(a) * 0.22), 0.42 + 0.12 * (i % 3), [ROSE, SKYB, BUTTER, LILA][i % 4], a)
	o["deco_planter"] = k


static func starflower(k: MeshKit, p: Vector3, h: float, c: Color, a := 0.0) -> void:
	var t := p + Vector3(cos(a) * h * 0.18, h, sin(a) * h * 0.18)
	k.paint(MINT.darkened(0.12), 0.2).tube([p, p.lerp(t, 0.6) + Vector3(0, h * 0.05, 0), t], h * 0.035 + 0.008, 5, false)
	k.push(t, Vector3(-52, 90 - rad_to_deg(a), 0))
	k.paint(c, 0.4, 0.12).prism(MeshKit.star(5, h * 0.26 + 0.05, h * 0.14 + 0.025), 0.05)
	k.paint(GOLD, 0.6, 0.3).push(Vector3(0, 0, 0.03)).sph(Vector3(0.06, 0.06, 0.04), 8, 5).pop()
	k.pop()


# --- Klo, Tor, Zaun, Kasse -----------------------------------------------------------------------------------------

static func _toilet(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Wolkenhäuschen
	k.paint(PUFF2, 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.05).pop()
	k.paint(PUFF, 0.1).push(Vector3(0, 0.95, -0.52)).rbox(Vector3(1.74, 1.8, 0.70), 0.22, 3).pop()
	for x: float in [-0.79, 0.0, 0.79]:
		k.paint([SKYB, ROSE, SKYB][int(x * 1.3 + 1.03)].lerp(PUFF, 0.35), 0.2).push(Vector3(x, 0.95, 0.12)).rbox(Vector3(0.18, 1.75, 1.12), 0.08, 2).pop()
	k.paint(PUFF, 0.1).push(Vector3(0, 1.74, 0.16)).rbox(Vector3(1.86, 0.24, 1.36), 0.10, 2).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("f3eefc"), 0.3).lit(0.85).push(Vector3(s * 0.4, 0.95, -0.17)).rbox(Vector3(0.66, 1.4, 0.04), 0.01, 1).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.1, 0.12)).cyl(0.15, 0.34, 0.04, 14, 0.19).pop()
		k.paint([M.PINK, M.BLUE][int(s > 0)], 0.6).push(Vector3(s * 0.4, 0.47, 0.12), Vector3(90, 0, 0)).torus(0.13, 0.04, 16, 6).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.62, -0.08)).rbox(Vector3(0.34, 0.34, 0.14), 0.04, 1).pop()
	cloud(k, Vector3(0, 1.66, -0.02), Vector3(2.75, 1.05, 2.35), 11, PUFF, 13)
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.27, 2.20, 1.10), 0.12)
		k.paint(ROSE, 0.2).push(Vector3(s * 0.50, 2.04, 1.12)).sph(Vector3(0.10, 0.06, 0.04), 9, 5).pop()
	M.smile(k, Vector3(0, 2.04, 1.14), 0.15, 0.024, 0.05)
	moon(k, Vector3(0.55, 2.95, -0.1), 0.36, BUTTER, 0.0, true)
	k.paint(GOLD, 0.7).rod(Vector3(0.32, 2.4, -0.1), Vector3(0.36, 2.66, -0.1), 0.025, 5)
	o["shop_toilet"] = k


static func _gate(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Regenbogentor
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 3.2, 0, 0))
		cloud(k, Vector3(0, -0.10, 0), Vector3(4.0, 0.95, 3.6), 11, PUFF, 14)
		k.paint([ROSE, SKYB][int(s > 0)].lerp(PUFF, 0.25), 0.2).push(Vector3(0, 0.3, 0)).lathe([Vector2(1.12, 0), Vector2(1.02, 0.4), Vector2(0.96, 3.25), Vector2(1.10, 3.6), Vector2(0, 3.7)], 26).pop()
		for i in 3:                        # Bänder aus Perlen
			k.paint([PUFF, GOLD][i % 2], 0.4).push(Vector3(0, 1.05 + i * 1.20, 0)).torus(1.0, 0.07, 26, 6).pop()
		for yaw: float in [0.0, 180.0]:
			window(k, Vector3(0, 2.38, 0.98 if yaw == 0.0 else -0.98), yaw, 1.05, [ROSE, SKYB][int(s > 0)])
			star(k, Vector3(0, 1.58, 1.02 if yaw == 0.0 else -1.02), 0.30, GOLD, yaw, 0.35, true)
		swirl(k, Vector3(0, 3.68, 0), 1.55, 1.35, [ROSE, SKYB][int(s > 0)], PUFF, 4)
		k.pop()
	rainbow(k, Vector3(0, 2.65, 0), 2.65, 0.95, 0.12, 26, false)
	k.paint(PUFF, 0.1).push(Vector3(0, 5.55, -0.02)).rbox(Vector3(4.6, 0.6, 0.5), 0.20, 3).pop()
	k.paint(Color("fffaf0"), 0.3, 0.12).push(Vector3(0, 6.05, 0.05)).rbox(Vector3(6.2, 1.35, 0.3), 0.3, 3).pop()
	k.paint(LILA, 0.3).push(Vector3(0, 6.05, 0)).rbox(Vector3(6.5, 1.66, 0.28), 0.4, 4).pop()
	for i in 13:
		var x := -3.1 + i * 0.52
		k.paint(PUFF.lerp(PUFF2, 0.4 * (i % 2)), 0.06).push(Vector3(x, 6.95 + 0.06 * (i % 2), 0)).sph(Vector3(0.44, 0.32, 0.38), 11, 7).pop()
	for i in 11:
		k.paint(PUFF.lerp(PUFF2, 0.4 * (i % 2)), 0.06).push(Vector3(-2.6 + i * 0.52, 5.20, 0)).sph(Vector3(0.36, 0.22, 0.34), 10, 6).pop()
	for x: float in [-1.0, 1.0]:
		lantern(k, Vector3(x * 1.05, 4.0, 0.0), 1.9)
	moon(k, Vector3(0.1, 7.75, 0.0), 0.72, BUTTER, 0.0, true)
	o["world_gate"] = k


static func _fence(o: Dictionary) -> void:
	var k := MeshKit.new()
	for i in 3:
		var x := -0.67 + i * 0.67
		k.paint([ROSE, SKYB, BUTTER][i].lerp(PUFF, 0.25), 0.3).push(Vector3(x, 0, 0.03)).lathe([Vector2(0.085, 0), Vector2(0.075, 0.62), Vector2(0, 0.66)], 8).pop()
		k.paint(GOLD, 0.6, 0.2).push(Vector3(x, 0.78, 0.0)).prism(MeshKit.star(5, 0.15, 0.08), 0.07).pop()
	for i in 4:
		k.paint(PUFF.lerp(PUFF2, 0.4 * (i % 2)), 0.06).push(Vector3(-0.78 + i * 0.52, 0.16, 0.04)).sph(Vector3(0.34, 0.22, 0.17), 8, 5).pop()
	k.paint(PUFF, 0.35).rod(Vector3(-1.0, 0.50, 0.05), Vector3(1.0, 0.50, 0.05), 0.045, 6)
	o["world_fence"] = k


static func _desk(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Kassenwölkchen
	cloud(k, Vector3(0, -0.05, 0), Vector3(2.9, 0.40, 2.6), 11, PUFF, 11)
	k.paint(PUFF, 0.1).push(Vector3(0, 0.08, 0)).rbox(Vector3(2.0, 0.12, 1.8), 0.05, 2).pop()
	k.paint(ROSE.lerp(PUFF, 0.3), 0.25).push(Vector3(0, 0.52, 0.1)).rbox(Vector3(1.90, 0.86, 1.24), 0.16, 3).pop()
	for i in 5:
		k.paint([PUFF, SKYB][i % 2], 0.25).push(Vector3(-0.72 + i * 0.36, 0.52, 0.72)).rbox(Vector3(0.33, 0.70, 0.08), 0.035, 2).pop()
	star(k, Vector3(0, 0.52, 0.80), 0.27, GOLD, 0.0, 0.3, true)
	k.paint(PUFF, 0.35).push(Vector3(0, 0.99, 0.42)).rbox(Vector3(2.16, 0.12, 0.92), 0.055, 3).pop()
	k.paint(SKYB.lerp(PUFF, 0.4), 0.2).push(Vector3(0, 1.72, -0.74)).rbox(Vector3(1.86, 1.55, 0.14), 0.06, 2).pop()
	for i in 5:
		star(k, Vector3(-0.7 + i * 0.35, 1.9 + 0.2 * (i % 2), -0.64), 0.09, BUTTER, 0.0, 0.6)
	for x: float in [-0.95, 0.95]:
		cane(k, Vector3(x, 1.0, 0.72), 1.5, 0.065, ROSE, 7)
		lantern(k, Vector3(x * 1.20, 1.98, 0.95), 1.05)
	swirl(k, Vector3(0, 2.52, 0), 1.60, 1.45, ROSE, PUFF, 4)
	k.paint(M.SUN, 0.5, 0.15).push(Vector3(0, 2.78, 1.46), Vector3(-10, 0, 0)).rbox(Vector3(1.9, 0.62, 0.12), 0.1, 2).pop()
	k.paint(M.CORAL, 0.6).push(Vector3(-0.72, 1.12, 0.5), Vector3(0, 0, 90)).cyl(0.13, 0.12, 0.02, 14).pop()
	o["desk_booth"] = k
	k = MeshKit.new()
	k.paint(SKYB, 0.4).lathe([Vector2(0.20, 0), Vector2(0.16, 0.10), Vector2(0.06, 0.18), Vector2(0.06, 1.05), Vector2(0, 1.05)], 11)
	star(k, Vector3(0, 1.18, -0.04), 0.20, GOLD, 0.0, 0.3)
	o["desk_post"] = k


# --- Bank, Laterne, Gewitterwolke, Beet --------------------------------------------------------------------------------

static func _street(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Wolkenbank mit Regenbogenlehne
	cloud(k, Vector3(0, 0.0, 0.0), Vector3(2.1, 0.56, 0.95), 10, PUFF, 11)
	k.paint(ROSE, 0.2).push(Vector3(0, 0.44, 0.05)).rbox(Vector3(1.50, 0.12, 0.52), 0.055, 3).pop()
	rainbow(k, Vector3(0, 0.42, -0.26), 0.80, 0.46, 0.052, 16, false)
	for s: float in [-1.0, 1.0]:
		cloud(k, Vector3(s * 0.74, 0.34, -0.16), Vector3(0.52, 0.36, 0.46), 5, PUFF, 9)
	o["deco_bench"] = k
	k = MeshKit.new()                      # Mondlaterne
	cloud(k, Vector3(0, -0.04, 0), Vector3(0.95, 0.34, 0.95), 7, PUFF, 9)
	cane(k, Vector3(0, 0.12, 0), 1.95, 0.06, LILA, 11)
	moon(k, Vector3(0.10, 2.46, 0), 0.40, Color("fff0b0"), 0.0, false, 1.1)
	k.paint(GOLD, 0.7).rod(Vector3(0.36, 2.80, 0), Vector3(0.36, 2.55, 0), 0.010, 4)
	star(k, Vector3(0.36, 2.44, -0.03), 0.12, Color("fff2b8"), 0.0, 1.4)
	o["deco_lamp"] = k
	k = MeshKit.new()                      # Gewitterwolke schluckt Müll, Maul auf derselben Höhe wie beim Müllmonster
	var g1 := Color("8f93b8")
	var g2 := Color("a7abcc")
	for i in 3:                            # Blitze als Beine
		var a := i * TAU / 3.0 + 0.5
		k.push(Vector3(cos(a) * 0.24, 0.0, sin(a) * 0.20), Vector3(0, -30 + i * 30, 0))
		k.paint(GOLD, 0.6, 0.6).prism(PackedVector2Array([Vector2(0.02, 0), Vector2(0.16, 0.19), Vector2(0.07, 0.19), Vector2(0.18, 0.40), Vector2(-0.10, 0.40), Vector2(-0.14, 0.15), Vector2(-0.03, 0.15)]), 0.08)
		k.pop()
	k.paint(g1, 0.12).push(Vector3(0, 0.66, 0)).sph(Vector3(0.46, 0.38, 0.40), 20, 13).pop()
	for i in 9:
		var a := TAU * i / 9.0
		k.paint([g1, g2][i % 2], 0.12).push(Vector3(cos(a) * 0.36, 0.60 + 0.06 * sin(i * 2.0), sin(a) * 0.30 - 0.04)).sph(Vector3(0.21, 0.20, 0.20), 11, 8).pop()
	for i in 6:
		var a := TAU * i / 6.0 + 0.4
		k.paint([g2, g1][i % 2], 0.12).push(Vector3(cos(a) * 0.22, 0.93, sin(a) * 0.18 - 0.05)).sph(Vector3(0.22, 0.20, 0.21), 11, 8).pop()
	k.paint(Color("45395f"), 0.2).push(Vector3(0, 0.62, 0.31)).sph(Vector3(0.32, 0.18, 0.19), 18, 10).pop()
	k.paint(ROSE, 0.4).push(Vector3(0, 0.53, 0.42)).sph(Vector3(0.17, 0.055, 0.09), 12, 7).pop()
	k.paint(g2.lightened(0.12), 0.2).push(Vector3(0, 0.62, 0.37), Vector3(90, 0, 0), Vector3(1.0, 1, 0.58)).torus(0.33, 0.055, 26, 7).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(Color.WHITE, 0.3, -0.01).push(Vector3(g * 0.17, 1.03, 0.24)).ball(0.14, 14).pop()
		k.paint(INK, 0.8, -0.01).push(Vector3(g * 0.155, 1.03, 0.35)).sph(Vector3(0.062, 0.070, 0.04), 12, 8).pop()
		k.paint(Color.WHITE, 0.3, 0.6).push(Vector3(g * 0.155 + 0.022, 1.055, 0.385)).ball(0.018, 6).pop()
		k.paint(g1.darkened(0.25), 0.2).push(Vector3(g * 0.18, 1.18, 0.29), Vector3(0, 0, -g * 14)).rbox(Vector3(0.20, 0.05, 0.06), 0.025, 1).pop()
		k.paint(ROSE, 0.2).push(Vector3(g * 0.36, 0.84, 0.30), Vector3(0, g * 40, 0)).sph(Vector3(0.07, 0.045, 0.03), 8, 5).pop()
		k.push(Vector3(g * 0.50, 0.80, 0.05), Vector3(0, 0, g * -18))
		k.paint(GOLD, 0.6, 0.6).prism(PackedVector2Array([Vector2(0.02, -0.16), Vector2(0.10, 0.0), Vector2(0.04, 0.0), Vector2(0.10, 0.17), Vector2(-0.07, 0.17), Vector2(-0.09, -0.03), Vector2(-0.02, -0.03)]), 0.06)
		k.pop()
	o["deco_bin"] = k
	k = MeshKit.new()                      # Sternblumenbeet
	cloud(k, Vector3(0, -0.05, 0), Vector3(2.3, 0.46, 2.3), 12, PUFF, 11)
	for i in 19:
		var a := i * 2.4
		var r := 0.17 * sqrt(i)
		starflower(k, Vector3(cos(a) * r, 0.26 - r * 0.12, sin(a) * r), 0.52 + 0.16 * (i % 3) - r * 0.15, [ROSE, SKYB, BUTTER, LILA, PEACH][i % 5], a)
	o["deco_flowers"] = k


# --- Hotels ----------------------------------------------------------------------------------------------------------

static func _hotels(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Wolkenbettchen: drei Himmelbetten unter Sternen
	cloud(k, Vector3(0, -0.15, 0), Vector3(6.6, 0.75, 6.4), 18, PUFF, 13)
	k.paint(PUFF, 0.08).push(Vector3(0, 0.30, 0)).cyl(2.5, 0.12, 0.05, 30).pop()
	for e: Array in [[-1.55, -1.0, 26.0, ROSE], [1.55, -1.0, -26.0, SKYB], [0.0, 1.35, 0.0, LILA]]:
		k.push(Vector3(e[0], 0.36, e[1]), Vector3(0, e[2], 0))
		var c: Color = e[3]
		k.paint(PUFF, 0.3).push(Vector3(0, 0.26, 0)).rbox(Vector3(1.70, 0.30, 2.05), 0.12, 3).pop()
		k.paint(c, 0.15).push(Vector3(0, 0.46, 0.22)).rbox(Vector3(1.76, 0.24, 1.50), 0.11, 3).pop()
		for i in 7:
			star(k, Vector3(-0.55 + (i % 3) * 0.55, 0.585, -0.2 + (i / 3) * 0.42), 0.08, BUTTER, 0.0, 0.1)
		for g: float in [-1.0, 1.0]:
			k.paint(PUFF, 0.1).push(Vector3(g * 0.40, 0.52, -0.72), Vector3(-14, 0, 0)).rbox(Vector3(0.66, 0.20, 0.44), 0.095, 3).pop()
			for z: float in [-0.98, 0.98]:
				cane(k, Vector3(g * 0.82, 0.0, z), 1.75, 0.05, c, 6)
		k.paint(c.lerp(PUFF, 0.35), 0.15).push(Vector3(0, 0.75, -1.03)).rbox(Vector3(1.60, 0.85, 0.12), 0.055, 2).pop()
		cloud(k, Vector3(0, 1.62, 0), Vector3(2.35, 0.62, 2.55), 10, PUFF, 11)
		for g: float in [-1.0, 1.0]:                   # Vorhang
			for i in 4:
				k.paint(c.lerp(PUFF, 0.25 * (i % 2)), 0.15).push(Vector3(g * 0.84, 0.95, -0.80 + i * 0.20)).sph(Vector3(0.05, 0.78, 0.13), 8, 7).pop()
		star(k, Vector3(0, 2.42, 0.1), 0.24, GOLD, 0.0, 0.5, true)
		k.pop()
	for g: float in [-1.0, 1.0]:
		lantern(k, Vector3(g * 1.45, 1.45, 2.05), 1.3)
		k.paint(GOLD, 0.7).tube([Vector3(g * 1.85, 0.2, 2.05), Vector3(g * 1.85, 1.75, 2.05), Vector3(g * 1.65, 1.98, 2.05), Vector3(g * 1.45, 1.88, 2.05)], 0.04, 6)
	o["hotel_tent"] = k
	k = MeshKit.new()                      # Mondhotel
	cloud(k, Vector3(0, -0.15, 0), Vector3(6.6, 0.95, 8.6), 18, PUFF, 13)
	k.push(Vector3(0.35, 3.75, -0.9), Vector3.ZERO, Vector3(1, 1, 1))
	k.paint(BUTTER, 0.35, 0.18)
	crescent(k, 3.3, 30, 26)
	for e: Array in [[-1.95, 1.25, 1.13], [-2.45, -0.05, 1.18], [-1.62, 0.05, 0.98], [-2.05, -1.40, 1.13]]:
		window(k, Vector3(e[0], e[1], e[2]), 0.0, 0.82, [ROSE, SKYB, LILA][int(absf(e[1]) * 3) % 3])
	k.pop()
	k.push(Vector3(1.15, 0.45, 0.2))                   # Türmchen in der Sichel
	k.paint(ROSE.lerp(PUFF, 0.3), 0.2).lathe([Vector2(1.18, 0), Vector2(1.10, 0.2), Vector2(1.04, 2.6), Vector2(1.16, 2.8), Vector2(0, 2.85)], 24)
	for i in 3:
		k.paint([PUFF, GOLD][i % 2], 0.4).push(Vector3(0, 0.25 + i * 1.22, 0)).torus(1.12, 0.06, 26, 6).pop()
	swirl(k, Vector3(0, 2.82, 0), 1.55, 1.75, SKYB, PUFF, 4)
	star(k, Vector3(0, 4.95, 0), 0.38, GOLD, 0.0, 0.6, true)
	doorway(k, Vector3(0, 0.05, 1.02), LILA, 0.92)
	for g: float in [-1.0, 1.0]:
		window(k, Vector3(sin(g * 0.75) * 1.06, 1.75, cos(0.75) * 1.06), g * 43.0, 0.72, ROSE)
	k.pop()
	k.push(Vector3(1.75, 7.05, -0.9), Vector3(0, 0, -30))                   # Schlafmütze auf der Spitze
	k.paint(LILA, 0.15).tube([Vector3(-0.35, -0.25, 0), Vector3(0.10, 0.45, 0), Vector3(0.75, 0.55, 0), Vector3(1.15, 0.05, 0)], [0.72, 0.52, 0.28, 0.08], 16)
	k.paint(PUFF, 0.1).push(Vector3(1.18, -0.05, 0)).ball(0.22, 11).pop()
	k.pop()
	for i in 6:
		beads(k, Vector3(0.6 + i * 0.32, 6.5, -0.5), Vector3(0.6 + i * 0.32, 5.7 - 0.25 * (i % 3), -0.5), 0.0, 6, SKYB, 0.045)
	for g: float in [-1.0, 1.0]:
		cloud(k, Vector3(g * 2.1, 0.2, 2.4), Vector3(1.7, 0.9, 1.5), 7, PUFF, 11)
	o["hotel_shroom"] = k
	k = MeshKit.new()                      # Himmelsschloss
	cloud(k, Vector3(0, -0.2, 0), Vector3(11.0, 1.15, 8.8), 24, PUFF, 14)
	k.paint(PUFF, 0.15).push(Vector3(0, 2.1, -1.5)).rbox(Vector3(6.4, 3.6, 3.2), 0.30, 4).pop()
	k.paint(ROSE.lerp(PUFF, 0.35), 0.15).push(Vector3(0, 0.75, -1.5)).rbox(Vector3(6.55, 1.0, 3.35), 0.20, 3).pop()
	for i in 10:
		k.paint(PUFF, 0.2).push(Vector3(-2.9 + i * 0.645, 4.02, 0.0)).rbox(Vector3(0.40, 0.46, 0.34), 0.12, 2).pop()
	for i in 5:
		if i != 2:
			window(k, Vector3(-2.5 + i * 1.25, 1.75, 0.13), 0.0, 1.0, [ROSE, SKYB, LILA][i % 3])
			window(k, Vector3(-2.5 + i * 1.25, 2.95, 0.13), 0.0, 0.80, [LILA, ROSE, SKYB][i % 3])
	doorway(k, Vector3(0, 0.55, 0.16), SKYB, 1.25)
	star(k, Vector3(0, 3.42, 0.18), 0.46, GOLD, 0.0, 0.5, true)
	for e: Array in [[-3.55, -0.2, 5.0, 1.02, ROSE], [3.55, -0.2, 5.0, 1.02, SKYB], [-2.1, -2.9, 6.6, 0.95, LILA], [2.1, -2.9, 6.6, 0.95, MINT], [0.0, -2.2, 8.0, 1.25, ROSE]]:
		var c: Color = e[4]
		var hh: float = e[2]
		var r: float = e[3]
		k.push(Vector3(e[0], 0.25, e[1]))
		k.paint(c.lerp(PUFF, 0.45), 0.15).lathe([Vector2(r * 1.12, 0), Vector2(r, 0.3), Vector2(r * 0.94, hh - 0.6), Vector2(r * 1.12, hh - 0.2), Vector2(0, hh - 0.1)], 22)
		for y: float in [0.35, hh * 0.55, hh - 0.35]:
			k.paint([PUFF, GOLD][int(y > 1.0)], 0.5).push(Vector3(0, y, 0)).torus(r * 1.03, 0.065, 24, 6).pop()
		window(k, Vector3(0, hh * 0.62, r * 0.93), 0.0, 0.92, c)
		swirl(k, Vector3(0, hh - 0.1, 0), r * 1.45, r * 2.1, c, PUFF, 4)
		star(k, Vector3(0, hh + r * 2.25, -0.06), r * 0.36, GOLD, 0.0, 0.6)
		k.pop()
	rainbow(k, Vector3(0, 6.1, -3.2), 3.3, 0.85, 0.10, 26, false)
	for i in 6:                            # Wolkentreppe
		k.paint(PUFF, 0.1).push(Vector3(0, 0.10 + i * 0.09, 3.5 - i * 0.52)).rbox(Vector3(2.3 - i * 0.08, 0.20, 0.60), 0.09, 2).pop()
	for g: float in [-1.0, 1.0]:
		cloud(k, Vector3(g * 2.0, 0.2, 2.2), Vector3(2.0, 1.0, 1.7), 8, PUFF, 12)
		lantern(k, Vector3(g * 1.35, 1.95, 1.7), 1.6)
		k.paint(GOLD, 0.7).tube([Vector3(g * 1.75, 0.6, 1.7), Vector3(g * 1.75, 2.3, 1.7), Vector3(g * 1.55, 2.55, 1.7), Vector3(g * 1.35, 2.42, 1.7)], 0.045, 6)
	o["hotel_castle"] = k


# --- Heimat-Bahnen, die auch in den Wolken stehen dürfen ---------------------------------------------------------------

static func _rides(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Riesenrad: Wölkchengondeln
	k.push(Vector3(0, -1.75, 0))
	cloud(k, Vector3(0, -0.12, 0), Vector3(2.15, 0.72, 1.75), 9, PUFF, 12)
	k.paint(ROSE, 0.2).push(Vector3(0, 0.40, 0)).rbox(Vector3(1.02, 0.16, 0.44), 0.07, 2).pop()
	k.push(Vector3(0, 0.68, -0.28)).rbox(Vector3(1.02, 0.42, 0.13), 0.06, 2).pop()
	k.paint(GOLD, 0.7)
	for g: float in [-1.0, 1.0]:
		k.tube([Vector3(g * 0.68, 0.40, 0), Vector3(g * 0.66, 1.05, 0), Vector3(g * 0.32, 1.52, 0), Vector3(0, 1.66, 0)], 0.032, 6)
		M.eye(k, Vector3(g * 0.17, 0.20, 0.80), 0.07)
		k.paint(ROSE, 0.2).push(Vector3(g * 0.34, 0.10, 0.77)).sph(Vector3(0.08, 0.05, 0.03), 8, 5).pop()
		k.paint(GOLD, 0.7)
	M.smile(k, Vector3(0, 0.09, 0.815), 0.10, 0.016, 0.03)
	for i in 6:
		k.paint(BOW[i], 0.3, 0.05).push(Vector3(0, 1.48 - i * 0.03, 0)).lathe([Vector2(1.02 - i * 0.14, 0.02), Vector2(0.90 - i * 0.14, 0.15 + i * 0.025), Vector2(maxf(0.0, 0.62 - i * 0.14), 0.24 + i * 0.035)], 18).pop()
	k.pop()
	o["ferris_gondola"] = k
	for i in 3:                            # Drehtassen: Wolkentassen
		k = MeshKit.new()
		var c: Color = [ROSE, SKYB, LILA][i]
		cloud(k, Vector3(0, -0.02, 0), Vector3(2.7, 0.30, 2.7), 12, PUFF, 10)
		k.paint(c, 0.6).lathe([Vector2(0.45, 0.12), Vector2(0.80, 0.18), Vector2(1.0, 0.42), Vector2(1.04, 0.80), Vector2(0.98, 0.84), Vector2(0.92, 0.80), Vector2(0.86, 0.40), Vector2(0, 0.32)], 30)
		for q in 14:                       # Schaum am Rand
			var a := TAU * q / 14.0
			k.paint(PUFF.lerp(PUFF2, 0.4 * (q % 2)), 0.06).push(Vector3(cos(a) * 1.0, 0.86, sin(a) * 1.0)).sph(Vector3(0.24, 0.13, 0.24), 9, 6).pop()
		for q in 9:
			var a := TAU * q / 9.0
			k.push(Vector3(cos(a) * 1.02, 0.52, sin(a) * 1.02), Vector3(0, 90 - rad_to_deg(a), 0))
			k.paint(GOLD, 0.6, 0.2).prism(MeshKit.star(5, 0.13, 0.065), 0.06)
			k.pop()
		k.paint(c, 0.6).push(Vector3(1.16, 0.52, 0)).torus(0.22, 0.06, 14, 7).pop()
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.3, 0)).cyl(0.05, 0.42, 0.01, 8).pop().push(Vector3(0, 0.74, 0)).torus(0.2, 0.035, 16, 6).pop()
		o["cups_cup%d" % i] = k
	for ci in 4:                           # Scooter als Sterne
		k = MeshKit.new()
		var c: Color = [BUTTER.darkened(0.03), ROSE, SKYB, LILA][ci]
		k.paint(INK.lightened(0.2), 0.4).push(Vector3(0, 0.12, 0)).rbox(Vector3(1.2, 0.16, 1.35), 0.08).pop()
		k.paint(c.darkened(0.12), 0.5).push(Vector3(0, 0.14, -0.05), Vector3(-90, 0, 0)).prism(MeshKit.star(5, 0.98, 0.70), 0.22).pop()
		k.paint(c, 0.6).push(Vector3(0, 0.34, -0.05), Vector3(-90, 0, 0)).prism(MeshKit.star(5, 0.92, 0.64), 0.24).pop()
		k.paint(c, 0.6).push(Vector3(0, 0.44, -0.08)).sph(Vector3(0.58, 0.20, 0.58), 18, 9).pop()
		k.paint(c.darkened(0.3), 0.3).push(Vector3(0, 0.54, -0.12)).sph(Vector3(0.42, 0.14, 0.42), 14, 8).pop()
		k.paint(c, 0.6).push(Vector3(0, 0.70, -0.5)).rbox(Vector3(0.8, 0.52, 0.18), 0.09).pop()
		star(k, Vector3(0, 0.78, -0.62), 0.20, GOLD, 180.0, 0.4)
		k.paint(c.lightened(0.12), 0.6).push(Vector3(0, 0.44, 0.66)).sph(Vector3(0.34, 0.26, 0.24), 16, 10).pop()
		for s: float in [-1.0, 1.0]:
			M.eye(k, Vector3(s * 0.15, 0.52, 0.86), 0.085)
			k.paint(Color("f29aae"), 0.2).push(Vector3(s * 0.25, 0.40, 0.84), Vector3(0, s * 40, 0)).sph(Vector3(0.06, 0.035, 0.03), 7, 4).pop()
		M.smile(k, Vector3(0, 0.38, 0.90), 0.10, 0.018, 0.03)
		o["bumper_car%d" % ci] = k
	_slide(o)


## Riesenrutsche: Rutschbahn aus einem Regenbogen, sie windet sich um einen Zuckerwatteturm.
static func _slide(o: Dictionary) -> void:
	var MM := ModelsMore
	var H := ModelsMore.SLIDE_H
	var k := MeshKit.new()
	queue(k, 3, 4, ROSE, SKYB)
	k.push(Vector3(0, 0, -1.0))
	cloud(k, Vector3(0, -0.05, 0), Vector3(6.2, 0.55, 6.2), 16, PUFF, 12)
	k.paint(PUFF, 0.1).push(Vector3(0, 0.10, 0)).cyl(2.6, 0.10, 0.04, 30).pop()
	k.paint(LILA.lerp(PUFF, 0.35), 0.15).lathe([Vector2(1.45, 0.1), Vector2(1.22, 0.5), Vector2(1.05, H * 0.5), Vector2(0.98, H), Vector2(0, H)], 26)
	for i in 6:
		k.paint([PUFF, GOLD][i % 2], 0.4).push(Vector3(0, 0.7 + i * (H - 0.8) / 5.5, 0)).torus(1.12 - i * 0.022, 0.06, 26, 6).pop()
	k.paint(PUFF, 0.2).push(Vector3(0, H, 0)).lathe([Vector2(0.9, -0.1), Vector2(1.30, 0.10), Vector2(1.30, 0.30), Vector2(0, 0.30)], 24).pop()
	for i in 7:
		var a := TAU * i / 7
		cane(k, Vector3(cos(a) * 1.10, H + 0.28, sin(a) * 1.10), 1.25, 0.055, [ROSE, SKYB][i % 2], 6)
	swirl(k, Vector3(0, H + 1.55, 0), 1.55, 1.75, ROSE, PUFF, 4)
	star(k, Vector3(0, H + 3.75, 0), 0.46, GOLD, 0.0, 0.6, true)
	var n := 84
	for q in 6:                            # sechs Farbbänder
		var first := k.v.size()
		k.paint(BOW[q], 0.6, 0.06)
		for i in n + 1:
			var p := MM.slide_point(float(i) / n)
			var out := Vector3(p.x, 0, p.z).normalized()
			k._vert(p + out * (-0.42 + q * 0.14), Vector3.UP)
			k._vert(p + out * (-0.42 + (q + 1) * 0.14), Vector3.UP)
		k._grid(first, 2, n + 1)
	for side in 2:
		var first := k.v.size()
		k.paint(PUFF, 0.4)
		for i in n + 1:
			var p := MM.slide_point(float(i) / n)
			var out := Vector3(p.x, 0, p.z).normalized()
			if side == 0:
				k._vert(p + out * 0.42 + Vector3.DOWN * 0.12, -out)
				k._vert(p + out * 0.46 + Vector3.UP * 0.3, -out)
			else:
				var u := 6.0 * i / (n + 1.0)
				k.paint(BOW[int(u)].lerp(BOW[mini(5, int(u) + 1)], u - floorf(u)), 0.5)
				k._vert(p + out * 0.5 + Vector3.UP * 0.3, out)
				k._vert(p + out * 0.5 + Vector3.DOWN * 0.22, out)
		k._grid(first, 2, n + 1)
	var rim := []
	var under := []
	for i in n + 1:
		var p := MM.slide_point(float(i) / n)
		var out := Vector3(p.x, 0, p.z).normalized()
		rim.push_back(p + out * 0.50 + Vector3.UP * 0.30)
		under.push_back(p + out * 0.02 + Vector3.DOWN * 0.22)
		if i % 5 == 2 and p.y > 0.5:
			k.paint(PUFF.lerp(PUFF2, 0.4 * (i % 2)), 0.06).push(p + out * 0.05 + Vector3(0, -0.34, 0)).sph(Vector3(0.52, 0.27, 0.52), 9, 6).pop()
	k.paint(PUFF, 0.2).tube(under, 0.38, 8)
	k.paint(GOLD, 0.6).tube(rim, 0.09, 7)
	doorway(k, Vector3(0.62, 0.12, 1.20), SKYB, 0.78)
	for q: Array in [[-2.35, 2.1, 1.3], [2.35, -2.3, 1.5], [-2.35, -2.2, 1.2]]:
		cloud(k, Vector3(q[0], 0.05, q[1]), Vector3(1.3, 0.75, 1.2) * float(q[2]), 7, PUFF, 11)
	k.pop()
	o["slide_base"] = k


## Die übrigen Bahnen: Zirkusfarben werden zu Pastell, Holz zu Flieder.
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
			if c.s < 0.16:
				k.c[i] = Color(PUFF.r * c.v, PUFF.g * c.v, PUFF.b * c.v, c.a).lerp(c, 0.4)
				continue
			var to := hue(c)
			var l := clampf(0.62 + c.v * 0.42, 0.72, 1.04)
			k.c[i] = Color(to.r * l, to.g * l, to.b * l, c.a).lerp(c, 0.06)
