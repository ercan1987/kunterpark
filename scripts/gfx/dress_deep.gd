class_name DressDeep
extends RefCounted
## Das Unterwasserkleid: Muscheln, Korallen, Perlen, Schneckenhäuser, Seesterne und Bullaugen. Aufbau wie die anderen Kleider.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const PEARL := Color("fdf3ea")
const PEARL2 := Color("f0dfe6")
const SAND := Color("f2dfb8")
const ROCK := Color("a9a5bd")
const CORAL := Color("f58d7d")
const PINK := Color("f7a6c0")
const AQUA := Color("72cfe0")
const TEAL := Color("48b3b8")
const KELP := Color("77c79c")
const KELP2 := Color("4fa77f")
const LILA := Color("b39ce8")
const SUNNY := Color("f8d571")
const PEACH := Color("f9bd8c")
const DRIFT := Color("c79f78")
const GOLD := Color("efbb4a")
const NAVY := Color("46639f")
const INK := Color("2f3d63")
const REEF := [Color("f58d7d"), Color("f8d571"), Color("b39ce8"), Color("77c79c"), Color("f7a6c0"), Color("72cfe0")]
const NAMES := ["hotel_", "staff_cleaner", "staff_mechanic", "staff_guard", "staff_watch", "shop_", "seller_shop_", "toilet_door", "world_gate", "world_fence", "world_pier", "world_ferry", "world_ship", "out_sail", "desk_booth", "desk_post", "deco_bench", "deco_lamp", "deco_bin", "deco_flowers", "deco_planter",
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
	_ships(o)
	_desk(o)
	_street(o)
	_rides(o)
	_tint(o)


# --- Bausteine -----------------------------------------------------------------------------------------------------

## Fächermuschel: Schloss unten bei p, öffnet sich nach oben, Wölbung nach +z. bend = Tiefe
static func shell(k: MeshKit, p: Vector3, r: float, c := CORAL, rot := Vector3.ZERO, bend := 0.34, c2 := PEARL, ribs := 9, outer := false) -> void:
	k.push(p, rot, Vector3.ONE * r)
	var fine := r * k.xf.basis.get_scale().x > 0.62
	var nu := ribs * (4 if fine else 2) + 1
	var nv := 9 if fine else 5
	for side in 2:
		var first := k.v.size()
		for j in nv:
			var t := float(j) / (nv - 1)
			for i in nu:
				var u := float(i) / (nu - 1)
				var a := deg_to_rad(lerpf(-14.0, 194.0, u))
				var rib := 0.5 + 0.5 * cos(u * ribs * TAU)
				var rad := t * (0.93 + 0.07 * (1.0 - rib)) * (1.0 - 0.16 * pow(absf(u - 0.5) * 2.0, 3.0))
				var q := Vector3(cos(a) * rad, sin(a) * rad * 0.94, 0)
				q.z = bend * sin(minf(1.0, t * 1.15) * PI * 0.62) * (1.0 - 0.45 * pow(absf(u - 0.5) * 2.0, 2.0)) - bend * t * 0.55 + (0.035 * (1.0 - rib) * t)
				if side == 1:
					q.z -= 0.035
				var cc := c.lerp(c2, clampf(smoothstep(0.25, 1.0, t) * 0.42 + rib * 0.16 * t, 0.0, 1.0)) if (side == 0) != outer else c2
				k.paint(cc, 0.45)
				k._vert(q, Vector3(cos(a) * t * 0.6 + (rib - 0.5) * 0.0, sin(a) * t * 0.6, 1.0 if side == 0 else -1.0))
		k._grid(first, nu, nv)
	k.paint(c.darkened(0.08), 0.4).push(Vector3(0, 0.0, 0.0)).sph(Vector3(0.24, 0.09, 0.09), 12, 7).pop()
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.18, -0.01, 0)).sph(Vector3(0.13, 0.07, 0.06), 9, 6).pop()
	k.pop()


static func pearl(k: MeshKit, p: Vector3, r: float, c := PEARL, glow := 0.15) -> void:
	k.paint(c, 0.95, glow).push(p).ball(r, 14 if r > 0.18 else 9 if r > 0.09 else 6).pop()


## Spitzes Schneckenhaus als Dach: gewundene Wulst, p = Traufe Mitte
static func spire(k: MeshKit, p: Vector3, r: float, h: float, c := CORAL, c2 := PEARL, turns := 4.5) -> void:
	k.push(p)
	k.paint(c.lerp(c2, 0.25), 0.4).lathe([Vector2(r * 0.86, -0.02), Vector2(r * 0.50, h * 0.45), Vector2(r * 0.12, h * 0.93), Vector2(0, h)], 18)
	var pts := []
	var w := []
	var n := int(turns * 14.0)
	for i in n + 1:
		var u := float(i) / n
		var a := u * TAU * turns
		var q := pow(1.0 - u, 0.92)
		pts.push_back(Vector3(cos(a) * r * 0.76 * q, h * (0.05 + 0.93 * (1.0 - pow(1.0 - u, 1.15))), sin(a) * r * 0.76 * q))
		w.push_back(maxf(0.02, r * 0.30 * pow(1.0 - u, 0.8)))
	var first := k.v.size()
	k.paint(c, 0.45).tube(pts, w, 10)
	for i in range(first, k.v.size()):       # Streifen laufen quer über die Windung
		var u := float(i - first) / (k.v.size() - first)
		if sin(u * turns * TAU * 3.0) > 0.35:
			k.c[i] = MeshKit.tune(c2) if MeshKit.recolor else c2
	k.pop()


## Rundes Schneckenhaus von der Seite (Spirale liegt in der xy-Ebene), Mitte p
static func snail(k: MeshKit, p: Vector3, r: float, c := PEACH, c2 := PEARL, yaw := 0.0, turns := 2.4) -> void:
	k.push(p, Vector3(0, yaw, 0))
	var pts := []
	var w := []
	var n := int(turns * 20.0)
	for i in n + 1:
		var u := float(i) / n
		var a := -PI * 0.5 - u * TAU * turns
		var q := pow(1.0 - u, 1.15) * r * 0.62
		var ww := maxf(0.03 * r, r * 0.40 * pow(1.0 - u, 0.90))
		pts.push_back(Vector3(cos(a) * q, sin(a) * q, (0.40 * r - ww) * 1.22))
		w.push_back(ww)
	var first := k.v.size()
	k.paint(c, 0.45).tube(pts, w, 12)
	for i in range(first, k.v.size()):
		var u := float(i - first) / (k.v.size() - first)
		if sin(u * turns * TAU * 2.6) > 0.55:
			k.c[i] = MeshKit.tune(c2) if MeshKit.recolor else c2
	k.pop()


## Verzweigte Koralle mit runden Spitzen
static func coral(k: MeshKit, p: Vector3, h: float, c := CORAL, seed_ := 0.0, arms := 5) -> void:
	k.push(p, Vector3(0, seed_ * 57.0, 0), Vector3.ONE * h)
	k.paint(c, 0.3)
	var q := 7 if h > 0.9 else 5
	for i in arms:
		var a := TAU * i / arms + sin(i * 3.1 + seed_) * 0.35
		var t := 0.74 + 0.26 * sin(i * 2.3 + seed_ * 1.7)
		var d := Vector3(cos(a), 0, sin(a))
		var tip := d * (0.30 + 0.12 * (i % 2)) + Vector3.UP * t
		var mid := d * 0.20 + Vector3.UP * t * 0.45
		k.tube([Vector3.ZERO, mid, tip], [0.105, 0.080, 0.058], q, false).push(tip).ball(0.075, q + 1).pop()
		var side := Vector3(-d.z, 0, d.x) * (1.0 if i % 2 else -1.0)
		var tw := mid + side * 0.17 + d * 0.10 + Vector3.UP * 0.24 * t
		k.tube([mid, mid + side * 0.12 + Vector3.UP * 0.06, tw], [0.070, 0.062, 0.050], q, false).push(tw).ball(0.064, q).pop()
	k.paint(c.lightened(0.18), 0.3)
	k.push(Vector3(0, 0.0, 0)).sph(Vector3(0.20, 0.09, 0.20), 11, 6).pop()
	k.pop()


## Fächerkoralle, flach, schaut nach +z
static func fan(k: MeshKit, p: Vector3, h: float, c := LILA, yaw := 0.0) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * h)
	k.paint(c, 0.25)
	for i in 7:
		var a := deg_to_rad(20.0 + i * 23.3)
		var r := 0.86 + 0.12 * sin(i * 2.1)
		var d := Vector3(cos(a), sin(a), 0)
		k.tube([Vector3(0, 0.02, 0), d * r * 0.5 + Vector3(0, 0.05, 0.03), d * r], [0.055, 0.040, 0.028], 5)
	for q in 3:
		var arc := []
		for i in 13:
			var a := deg_to_rad(20.0 + i * 11.66)
			arc.push_back(Vector3(cos(a), sin(a), 0) * (0.40 + q * 0.24) + Vector3(0, 0.03, 0.01))
		k.tube(arc, 0.026, 5, false)
	k.pop()


## Seegras: wehende Blätter
static func weed(k: MeshKit, p: Vector3, h: float, c := KELP, n := 5, seed_ := 0.0) -> void:
	k.push(p)
	for i in n:
		var a := TAU * i / n + seed_
		var d := Vector3(cos(a), 0, sin(a))
		var hh := h * (0.72 + 0.28 * sin(i * 2.7 + seed_))
		var pts := []
		var w := []
		for q in 6:
			var u := q / 5.0
			pts.push_back(d * (0.05 + 0.10 * h * u) + Vector3(d.z, 0, -d.x) * sin(u * 5.0 + i) * 0.055 * h + Vector3.UP * hh * u)
			w.push_back(h * 0.040 * sin(clampf(0.18 + u * 0.82, 0.0, 1.0) * PI) + 0.006)
		k.paint(c.lerp(KELP2, 0.5 * (i % 2)), 0.25).tube(pts, w, 5)
	k.pop()


## Seeanemone: dicker Fuß, weiche Finger
static func anemone(k: MeshKit, p: Vector3, r: float, c := PINK, seed_ := 0.0) -> void:
	k.push(p, Vector3(0, seed_ * 40.0, 0), Vector3.ONE * r)
	k.paint(c.darkened(0.10), 0.3).lathe([Vector2(0.52, 0), Vector2(0.40, 0.35), Vector2(0.52, 0.72), Vector2(0, 0.76)], 14)
	for ring in 2:
		var n := [10, 6][ring] as int
		for i in n:
			var a := TAU * (i + ring * 0.5) / n
			var d: Vector3 = Vector3(cos(a), 0, sin(a)) * float([0.44, 0.22][ring])
			var tip: Vector3 = d * float([2.1, 1.7][ring]) + Vector3.UP * (1.28 + 0.14 * ring + 0.10 * sin(i * 2.0))
			k.paint(c.lerp(PEARL, 0.18 * (i % 2)), 0.35).tube([d + Vector3.UP * 0.68, d * 1.5 + Vector3.UP * 1.02, tip], [0.105, 0.095, 0.07], 5, false)
			k.paint(c.lerp(PEARL, 0.65), 0.4, 0.15).push(tip).ball(0.088, 6).pop()
	k.pop()


## Seestern mit runden Armen, schaut nach +z
static func starfish(k: MeshKit, p: Vector3, r: float, c := CORAL, rot := Vector3.ZERO, face := false) -> void:
	k.push(p, rot, Vector3(r, r, r * 0.62))
	k.paint(c, 0.3).sph(Vector3(0.42, 0.42, 0.24), 16, 9)
	for i in 5:
		var a := PI * 0.5 + TAU * i / 5.0
		var d := Vector3(cos(a), sin(a), 0)
		k.paint(c, 0.3).tube([d * 0.20, d * 0.60, d * 0.95], [0.25, 0.185, 0.095], 7)
		for q in 3 if r > 0.32 else 0:
			k.paint(c.lerp(PEARL, 0.55), 0.3).push(d * (0.48 + q * 0.18) + Vector3(0, 0, 0.185 - q * 0.04)).ball(0.042, 6).pop()
	if face:
		for g: float in [-1.0, 1.0]:
			M.eye(k, Vector3(g * 0.17, 0.10, 0.22), 0.095)
			k.paint(c.darkened(0.14), 0.2).push(Vector3(g * 0.29, -0.05, 0.19)).sph(Vector3(0.075, 0.05, 0.03), 7, 4).pop()
		M.smile(k, Vector3(0, -0.07, 0.25), 0.12, 0.024, 0.03)
	k.pop()


static func bubble(k: MeshKit, p: Vector3, r: float) -> void:
	k.paint(Color("cdf3fa"), 0.95, 0.25).push(p).ball(r, 12 if r > 0.1 else 7).pop()
	k.paint(Color.WHITE, 0.9, 0.6).push(p + Vector3(-r * 0.42, r * 0.48, r * 0.62)).ball(r * 0.24, 6).pop()


static func bubbles(k: MeshKit, p: Vector3, n: int, h: float, s := 0.08) -> void:
	for i in n:
		bubble(k, p + Vector3(sin(i * 2.4) * s * 1.6, h * i / n, cos(i * 1.7) * s * 1.6), s * (0.55 + 0.45 * absf(sin(i * 1.9 + 0.6))))


## Tau, durchhängend, mit Muscheln daran
static func rope(k: MeshKit, a: Vector3, b: Vector3, sag: float, r := 0.035, c := SAND.darkened(0.12), hang := true) -> void:
	var pts := []
	for i in 9:
		var t := i / 8.0
		pts.push_back(a.lerp(b, t) - Vector3(0, sin(t * PI) * sag, 0))
	k.paint(c, 0.15).tube(pts, r, 6, false)
	if hang:
		for i in [2, 4, 6]:
			pearl(k, pts[i] - Vector3(0, r * 1.9, 0), r * 1.5, [PEARL, PINK, PEARL][int(i / 2) - 1])


## Bullauge: goldener Ring, dahinter warmes Licht
static func porthole(k: MeshKit, p: Vector3, r: float, yaw := 0.0, c := GOLD, lamp := true) -> void:
	k.push(p, Vector3(0, yaw, 0))
	var fine := r > 0.2
	k.paint(Color("fff0b4") if lamp else Color("bfeaf5"), 0.8, 0.95 if lamp else 0.2).push(Vector3(0, 0, 0.0)).sph(Vector3(r * 0.86, r * 0.86, r * 0.22), 18 if fine else 11, 8 if fine else 5).pop()
	k.paint(c, 0.75).push(Vector3(0, 0, r * 0.06), Vector3(90, 0, 0)).torus(r * 0.92, r * 0.17, 22 if fine else 13, 7 if fine else 5).pop()
	for i in 6 if fine else 0:
		var a := TAU * i / 6.0
		k.paint(c.lightened(0.2), 0.8).push(Vector3(cos(a) * r * 0.93, sin(a) * r * 0.93, r * 0.21)).ball(r * 0.075, 6).pop()
	k.pop()


## Quallenlaterne: leuchtende Glocke mit Fäden, hängt oder schwebt bei p
static func lantern(k: MeshKit, p: Vector3, s: float, c := PINK) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(c.lerp(Color("fff2c4"), 0.55), 0.7, 1.25).lathe([Vector2(0.20, -0.02), Vector2(0.215, 0.05), Vector2(0.17, 0.17), Vector2(0.08, 0.235), Vector2(0, 0.25)], 16)
	k.paint(c, 0.5, 0.5).push(Vector3(0, -0.01, 0)).torus(0.185, 0.035, 18, 6).pop()
	for i in 6:
		var a := TAU * i / 6.0
		var d := Vector3(cos(a), 0, sin(a)) * 0.13
		k.paint(c.lerp(PEARL, 0.3), 0.5, 0.45).tube([d, d * 1.15 + Vector3(0, -0.12, 0), d * 0.85 + Vector3(0, -0.22, 0), d * 1.2 + Vector3(0, -0.32 - 0.05 * (i % 2), 0)], [0.022, 0.018, 0.014, 0.006], 5)
	k.pop()


static func rock(k: MeshKit, p: Vector3, s: Vector3, c := ROCK, seed_ := 0.0) -> void:
	k.push(p, Vector3(0, seed_ * 50.0, 0))
	k.paint(c, 0.1).push(Vector3(0, s.y * 0.30, 0)).sph(Vector3(s.x * 0.5, s.y * 0.68, s.z * 0.5), 11, 7).pop()
	k.paint(c.lightened(0.08), 0.1).push(Vector3(s.x * 0.26, s.y * 0.16, s.z * 0.2)).sph(Vector3(s.x * 0.30, s.y * 0.42, s.z * 0.30), 9, 6).pop()
	k.paint(c.darkened(0.06), 0.1).push(Vector3(-s.x * 0.28, s.y * 0.14, -s.z * 0.1)).sph(Vector3(s.x * 0.28, s.y * 0.38, s.z * 0.30), 9, 6).pop()
	k.pop()


## Sandhügel am Fuß, mit Steinen und Muscheln
static func bed(k: MeshKit, w: float, d: float, h := 0.14, c := SAND) -> void:
	k.paint(c, 0.08).push(Vector3(0, h * 0.35, 0)).sph(Vector3(w * 0.5, h * 0.75, d * 0.5), 26, 7).pop()


static func _arch(w: float, h: float) -> PackedVector2Array:
	return DressSnow._arch(w, h)


static func doorway(k: MeshKit, p: Vector3, c: Color, s := 1.0) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(GOLD, 0.6).prism(_arch(0.62, 1.86), 0.16)
	k.paint(c, 0.4).push(Vector3(0, 0, 0.05)).prism(_arch(0.52, 1.72), 0.16).pop()
	k.paint(c.lightened(0.2), 0.4).push(Vector3(0, 0.12, 0.10)).prism(_arch(0.36, 0.72), 0.14).pop()
	porthole(k, Vector3(0, 1.18, 0.16), 0.25)
	k.paint(GOLD, 0.8).push(Vector3(0.36, 0.80, 0.20)).ball(0.065, 9).pop()
	k.pop()


## Taucherbrille mit Schnorchel, sitzt auf dem Kopf bei (0, 0, 0). r = Kopfbreite
static func mask(k: MeshKit, c: Color, r: float) -> void:
	k.push(Vector3(0, r * 0.40, r * 0.10), Vector3(-16, 0, 0))
	k.paint(c, 0.5).push(Vector3(0, 0, -r * 0.06), Vector3(8, 0, 0)).torus(r * 1.06, r * 0.085, 26, 6).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(c, 0.6).push(Vector3(g * r * 0.36, r * 0.16, r * 0.98), Vector3(90, 0, 0), Vector3(1.12, 1, 0.9)).torus(r * 0.30, r * 0.085, 18, 6).pop()
		k.paint(Color("c4f1fb"), 0.95, 0.35).push(Vector3(g * r * 0.36, r * 0.16, r * 0.98)).sph(Vector3(r * 0.32, r * 0.26, r * 0.08), 14, 7).pop()
	k.paint(SUNNY, 0.6).tube([Vector3(r * 1.10, -r * 0.55, r * 0.25), Vector3(r * 1.16, r * 0.3, r * 0.05), Vector3(r * 1.12, r * 1.30, -r * 0.15)], r * 0.085, 7)
	k.paint(CORAL, 0.6).push(Vector3(r * 1.12, r * 1.32, -r * 0.155)).ball(r * 0.13, 8).pop()
	k.pop()


## Verkäufer: Muschel als Hut, Perlenband
static func cap(k: MeshKit, c: Color, r: float) -> void:
	k.push(Vector3(0, r * 0.52, -r * 0.05), Vector3(-10, 0, 0))
	k.paint(c, 0.4).push(Vector3(0, r * 0.02, 0)).sph(Vector3(r * 1.04, r * 0.52, r * 1.02), 18, 9).pop()
	for i in 12:
		var a := TAU * i / 12.0
		pearl(k, Vector3(cos(a) * r * 1.02, r * 0.04, sin(a) * r * 1.0), r * 0.13)
	shell(k, Vector3(0, r * 0.30, r * 0.62), r * 0.85, CORAL if c.h > 0.1 and c.h < 0.9 else SUNNY, Vector3(-22, 0, 0), 0.3, PEARL, 7)
	k.pop()


# --- Buden: wird von ModelsFilm gerufen ----------------------------------------------------------------------------

static func counter(k: MeshKit, c1: Color, c2: Color) -> void:
	var a := soft(c1)
	var b := soft(c2)
	bed(k, 2.35, 2.35, 0.16)
	k.paint(PEARL2, 0.2).push(Vector3(0, 0.07, 0)).cyl(0.90, 0.10, 0.04, 20).pop()
	k.paint(a.lerp(PEARL, 0.25), 0.25).push(Vector3(0, 0.48, -0.02)).rbox(Vector3(1.60, 0.74, 1.40), 0.20, 3).pop()
	for i in 3:                            # drei Muscheln vorn, je zwei an der Seite
		shell(k, Vector3(-0.52 + i * 0.52, 0.17, 0.655), 0.30, [b, a, b][i], Vector3.ZERO, 0.22, PEARL, 6)
	for s: float in [-1.0, 1.0]:
		for i in 2:
			shell(k, Vector3(s * 0.785, 0.17, -0.36 + i * 0.60), 0.30, [a, b][i], Vector3(0, s * 90, 0), 0.22, PEARL, 6)
	k.paint(PEARL, 0.5).push(Vector3(0, 0.895, 0.28)).rbox(Vector3(1.92, 0.12, 0.96), 0.055, 3).pop()
	k.paint(GOLD, 0.7).push(Vector3(0, 0.830, 0.745)).rbox(Vector3(1.86, 0.045, 0.05), 0.02, 1).pop()
	for i in 11:
		pearl(k, Vector3(-0.80 + i * 0.16, 0.775, 0.735), 0.042)
	for s: float in [-1.0, 1.0]:
		coral(k, Vector3(s * 1.0, 0.02, 0.72), 0.42, [CORAL, LILA][int(s > 0)], s * 2.0, 4)
	weed(k, Vector3(0.95, 0.02, -0.82), 0.95, KELP, 4, 1.0)
	weed(k, Vector3(-0.98, 0.02, -0.70), 0.75, KELP, 4, 2.0)


## Muscheldach auf Korallenpfosten
static func awning(k: MeshKit, y: float, c1: Color, c2: Color) -> void:
	var a := soft(c1)
	var b := soft(c2)
	for x: float in [-0.82, 0.82]:
		for z: float in [-0.76, 0.76]:
			k.paint(DRIFT.lerp(PEARL, 0.35), 0.15).tube([Vector3(x, 0.08, z), Vector3(x * 1.03, 0.8, z * 1.02), Vector3(x * 0.99, y + 0.04, z)], [0.075, 0.055, 0.065], 8, false)
			k.paint(SAND.darkened(0.1), 0.1).push(Vector3(x * 1.02, 1.42, z)).torus(0.068, 0.022, 10, 5).pop()
	var n := 32                            # flacher Fächer mit Rillen, rundum gebogter Rand
	var prof := [[0.0, 0.30], [0.35, 0.295], [0.72, 0.25], [0.98, 0.12], [1.12, -0.06]]
	for q in 2:
		var first := k.v.size()
		for e: Array in prof:
			for i in n * 2 + 1:
				var u := TAU * i / (n * 2.0)
				var rib := 0.5 + 0.5 * cos(i * PI * 0.5)
				var d := Vector3(cos(u), 0, sin(u))
				var sq := 1.0 / maxf(0.001, pow(pow(absf(d.x), 6.0) + pow(absf(d.z), 6.0), 1.0 / 6.0))
				var rr: float = float(e[0]) * sq * (1.0 + 0.030 * rib * float(e[0]))
				k.paint((a if (i / 4) % 2 == 0 else PEARL).lerp(PEARL, 0.12 * rib), 0.4)
				k._vert(Vector3(d.x * rr, y + float(e[1]) + 0.022 * rib * float(e[0]) - (0.03 if q else 0.0), d.z * rr), (d * float(e[0]) + Vector3.UP * (1.2 - float(e[0]) * 0.6)) * (-1.0 if q else 1.0))
		k._grid(first, n * 2 + 1, prof.size())
	for i in 28:
		var u := TAU * i / 28.0
		var d := Vector3(cos(u), 0, sin(u))
		var sq := 1.0 / maxf(0.001, pow(pow(absf(d.x), 6.0) + pow(absf(d.z), 6.0), 1.0 / 6.0))
		pearl(k, d * sq * 1.11 + Vector3(0, y - 0.09, 0), 0.055, [PEARL, b][i % 2])
	for s: float in [-1.0, 1.0]:
		starfish(k, Vector3(s * 0.88, y + 0.27, 0.90), 0.27, [CORAL, SUNNY][int(s > 0)], Vector3(-48, s * 38, s * 14), true)
		lantern(k, Vector3(s * 0.96, y - 0.36, 0.96), 0.80, [PINK, AQUA][int(s > 0)])


static func booth(k: MeshKit, c1: Color, c2: Color) -> void:
	c1 = soft(c1)
	c2 = soft(c2)
	bed(k, 6.8, 4.8, 0.18)
	k.paint(PEARL2, 0.1).push(Vector3(0, 0.07, 0)).rbox(Vector3(5.7, 0.12, 3.7), 0.05).pop()
	for i in 7:                            # Rückwand: Muschelfächer in zwei Reihen
		k.paint([c1.lerp(PEARL, 0.35), PEARL2][i % 2], 0.2).push(Vector3(-2.34 + i * 0.78, 1.4, -1.74)).rbox(Vector3(0.77, 2.6, 0.16), 0.06, 2).pop()
	for i in 6:
		shell(k, Vector3(-1.95 + i * 0.78, 1.72, -1.63), 0.36, [c2, c1][i % 2], Vector3.ZERO, 0.2, PEARL, 6)
	for s: float in [-1.0, 1.0]:
		for i in 4:
			k.paint([PEARL2, c1.lerp(PEARL, 0.35)][i % 2], 0.2).push(Vector3(s * 2.70, 1.4, -1.40 + i * 0.62)).rbox(Vector3(0.16, 2.6, 0.61), 0.05, 2).pop()
		k.paint(DRIFT.lerp(PEARL, 0.35), 0.15).tube([Vector3(s * 2.70, 0.1, 1.06), Vector3(s * 2.76, 1.4, 1.08), Vector3(s * 2.70, 2.85, 1.06)], [0.17, 0.13, 0.15], 9, false)
		starfish(k, Vector3(s * 2.70, 3.38, 1.36), 0.44, [CORAL, SUNNY][int(s > 0)], Vector3(-8, 0, s * 12), true)
		coral(k, Vector3(s * 3.0, 0.02, 1.5), 0.85, [LILA, PINK][int(s > 0)], s, 5)
		weed(k, Vector3(s * 2.98, 0.02, -1.6), 1.7, KELP, 5, s)
	k.paint(c1.lerp(PEARL, 0.3), 0.25).push(Vector3(0, 0.52, 0.95)).rbox(Vector3(5.2, 0.84, 0.16), 0.06, 2).pop()
	for i in 7:
		shell(k, Vector3(-2.13 + i * 0.71, 0.17, 1.00), 0.40, [c2, c1][i % 2], Vector3.ZERO, 0.2, PEARL, 7)
	k.paint(PEARL, 0.5).push(Vector3(0, 0.96, 0.95)).rbox(Vector3(5.5, 0.14, 0.56), 0.065, 3).pop()
	k.paint(PEARL, 0.2).push(Vector3(0, 2.86, -0.25)).rbox(Vector3(5.7, 0.18, 3.4), 0.08, 2).pop()
	var first := k.v.size()                # gewelltes Muscheldach
	var nx := 57
	for q in 5:
		var t := q / 4.0
		for i in nx:
			var x := lerpf(-3.0, 3.0, float(i) / (nx - 1))
			var rib := 0.5 + 0.5 * cos(i * PI * 0.5)
			var a := t * PI
			k.paint((c1 if (i / 4) % 2 == 0 else PEARL).lerp(PEARL, 0.12 * rib), 0.4)
			k._vert(Vector3(x, 2.90 + sin(a) * (0.62 + 0.06 * rib) - (0.10 + 0.05 * rib) * absf(cos(a)), -0.25 + cos(a) * (2.02 + 0.06 * rib)), Vector3(0, sin(a) + 0.25, cos(a)))
	k._grid(first, nx, 5)
	for s: float in [-1.0, 1.0]:
		k.paint(c1, 0.3).push(Vector3(s * 2.96, 2.90, -0.25), Vector3(0, 90, 0)).push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.32, 1)).cyl(0.01, 0.01, 0.0, 6).pop().prism(PackedVector2Array(range(13).map(func(i: int) -> Vector2: return Vector2(cos(PI * i / 12.0) * 2.0, sin(PI * i / 12.0) * 0.60))), 0.08).pop()
	for i in 24:
		pearl(k, Vector3(-2.88 + i * 0.25, 2.74, 1.80), 0.085, [PEARL, c2][i % 2])
	for x: float in [-1.6, 0.0, 1.6]:
		lantern(k, Vector3(x, 2.16, 1.15), 1.2, [PINK, AQUA, LILA][int(x * 0.7 + 1.5)])


## Eingang der Bahnen: Wellenteppich, Korallenpfosten mit Tau
static func queue(k: MeshKit, w: int, d: int, c1: Color, c2: Color) -> void:
	var hw := w * 1.0
	var zf := d * 1.0
	k.paint(SAND.lerp(PEARL, 0.4), 0.1).push(Vector3(0, 0.035, zf - 1.0)).rbox(Vector3(w * 2 - 0.12, 0.08, 1.9), 0.035, 1).pop()
	for i in 6:                            # blaue Wellen als Teppich
		var pts := []
		for q in 9:
			pts.push_back(Vector3(-0.95 + q * 0.2375, 0.080, zf - 1.62 + i * 0.25 + sin(q * PI * 0.5) * 0.045))
		k.paint([AQUA, PEARL, TEAL, PEARL, AQUA, TEAL][i], 0.3).push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 1)).tube(pts.map(func(q: Vector3) -> Vector3: return Vector3(q.x, 0.030, q.z)), 0.075, 6).pop()
	for s: float in [-1.0, 1.0]:
		var last := Vector3.ZERO
		var n := int((hw - 1.3) / 1.5) + 1
		for i in n + 1:
			var p := Vector3(s * lerpf(1.25, hw - 0.35, float(i) / n), 0.06, zf - 0.62)
			k.paint([soft(c1), soft(c2)][i % 2], 0.35).push(p).lathe([Vector2(0.14, 0), Vector2(0.10, 0.07), Vector2(0.055, 0.16), Vector2(0.048, 0.66), Vector2(0.075, 0.70), Vector2(0, 0.74)], 9).pop()
			if i % 2 == 0:
				pearl(k, p + Vector3(0, 0.80, 0), 0.105)
			else:
				starfish(k, p + Vector3(0, 0.84, 0), 0.17, soft(c1), Vector3(0, 0, 10))
			if i > 0:
				rope(k, last + Vector3.UP * 0.60, p + Vector3.UP * 0.60, 0.16, 0.028)
			last = p


## Jede Farbe in der Riffpalette
static func soft(c: Color) -> Color:
	if c.s < 0.14:
		return PEARL.lerp(c, 0.1)
	return hue(c)


static func hue(c: Color) -> Color:
	var h := c.h
	if h < 0.03 or h > 0.96:
		return CORAL
	if h > 0.86:
		return PINK
	if h < 0.095:
		return PEACH if c.v > 0.62 else DRIFT
	if h < 0.18:
		return SUNNY
	if h < 0.45:
		return KELP
	if h < 0.68:
		return AQUA
	return LILA


# --- Leute ---------------------------------------------------------------------------------------------------------

## Helfer: Taucherbrille auf der Stirn, Schnorchel und eine Luftflasche auf dem Rücken.
static func _crew(o: Dictionary) -> void:
	for e: Array in [["cleaner", TEAL, CORAL], ["mechanic", CORAL, SUNNY], ["guard", NAVY.lightened(0.15), SUNNY], ["watch", LILA.darkened(0.1), SUNNY]]:
		var k: MeshKit = o["staff_" + e[0]]
		ModelsFolk.strip(k, Vector2(5, 6))
		if e[0] == "cleaner":
			ModelsFolk.strip(k, Vector2(0, 6))
		var from := k.v.size()
		k.part = Vector2(5, 6)
		k.push(Vector3(0, 0.90, 0))
		mask(k, e[1], 0.252)
		k.pop()
		k.part = Vector2(0, 6)
		k.paint(e[2], 0.6).push(Vector3(0, 0.36, -0.235)).lathe([Vector2(0.07, 0), Vector2(0.082, 0.04), Vector2(0.082, 0.24), Vector2(0.045, 0.30), Vector2(0, 0.31)], 12).pop()
		k.paint(PEARL, 0.6).push(Vector3(0, 0.44, -0.235)).torus(0.084, 0.013, 14, 5).pop()
		k.paint(GOLD, 0.7).push(Vector3(0, 0.69, -0.235)).ball(0.035, 8).pop()
		for g: float in [-1.0, 1.0]:
			k.paint(e[1], 0.3).tube([Vector3(g * 0.095, 0.62, -0.13), Vector3(g * 0.115, 0.615, 0.10), Vector3(g * 0.105, 0.48, 0.165)], 0.018, 5)
		ModelsFolk.fit(k, from)


# --- Essen und Trinken ----------------------------------------------------------------------------------------------

## Muschelkeks, r = Radius, schaut nach +z
static func cookie(k: MeshKit, r: float, c := PINK) -> void:
	shell(k, Vector3(0, -r * 0.62, 0), r * 1.45, Color("cf8a4a"), Vector3.ZERO, 0.34, Color("f1c88c"), 7)
	k.paint(c, 0.6).tube([Vector3(-r * 1.0, r * 0.12, r * 0.10), Vector3(-r * 0.62, r * 0.60, r * 0.18), Vector3(0, r * 0.80, r * 0.22), Vector3(r * 0.62, r * 0.60, r * 0.18), Vector3(r * 1.0, r * 0.12, r * 0.10)], r * 0.17, 8)
	pearl(k, Vector3(0, -r * 0.42, r * 0.22), r * 0.24)


## Muscheleis: Kugeln in der Waffel, obendrauf ein kleiner Fischkeks
static func cone(k: MeshKit, s: float, n := 3) -> void:
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * s)
	k.paint(Color("e2b06e"), 0.15).lathe([Vector2(0.02, 0), Vector2(0.21, 0.46), Vector2(0.24, 0.48), Vector2(0.24, 0.54), Vector2(0, 0.52)], 14)
	for i in 6:
		var a := TAU * i / 6
		k.paint(Color("c88f4e"), 0.1).rod(Vector3(cos(a) * 0.03, 0.04, sin(a) * 0.03), Vector3(cos(a + 0.8) * 0.215, 0.47, sin(a + 0.8) * 0.215), 0.012, 4)
	for q in n:
		var c: Color = [AQUA, PINK, PEARL][q % 3]
		k.paint(c, 0.3).push(Vector3(0, 0.64 + q * 0.24, 0)).ball(0.27 - q * 0.045, 14).pop()
		for i in 7:
			var a := TAU * i / 7.0 + q
			k.push(Vector3(cos(a), 0, sin(a)) * (0.225 - q * 0.04) + Vector3(0, 0.53 + q * 0.24, 0)).ball(0.075 - q * 0.01, 7).pop()
	shell(k, Vector3(0.10, 0.70 + n * 0.22, -0.02), 0.20, CORAL, Vector3(-10, 0, -22), 0.3, PEARL, 6)
	k.pop()


## Blubberlimo: blau unten, hell oben, voller Blasen
static func soda(k: MeshKit, r: float, h: float) -> void:
	for i in 5:
		k.paint(Color("3f8fd8").lerp(Color("a8f0ee"), i / 4.0), 0.85, 0.14).push(Vector3(0, h * i / 5.0, 0)).lathe([Vector2(r * (0.78 + 0.044 * i), 0), Vector2(r * (0.824 + 0.044 * i), h / 5.0), Vector2(0, h / 5.0)], 18).pop()
	for i in 9:
		var a := i * 2.4
		bubble(k, Vector3(cos(a), 0, sin(a)) * r * 0.86 + Vector3(0, h * (0.12 + 0.09 * i), 0), r * (0.09 + 0.03 * (i % 3)))
	k.paint(Color("eef6ff"), 0.95).push(Vector3(0, h, 0)).torus(r * 1.0, r * 0.05, 20, 5).pop()
	for i in 8:
		var a := TAU * i / 8.0
		bubble(k, Vector3(cos(a) * r * 0.55, h * 1.02 + r * 0.08 * (i % 2), sin(a) * r * 0.55), r * 0.30)
	bubble(k, Vector3(0, h + r * 0.28, 0), r * 0.42)
	k.paint(CORAL, 0.5).rod(Vector3(r * 0.2, h * 0.9, 0), Vector3(r * 0.66, h * 1.72, 0), r * 0.09, 7)


static func _food(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Blubberlimo
	ModelsMore._stand(k, M.SKY, M.CORAL, M.SKY)
	k.push(Vector3(0, 2.14, 0))
	soda(k, 0.52, 1.15)
	k.pop()
	o["shop_drink"] = k
	k = MeshKit.new()                      # Muscheleis
	ModelsMore._stand(k, M.PINK, M.SKY, M.PINK)
	k.push(Vector3(0, 2.02, 0))
	cone(k, 1.65)
	k.pop()
	o["shop_ice"] = k
	k = MeshKit.new()                      # Muschelkekse
	ModelsMore._stand(k, M.CORAL, M.SKY, M.CORAL)
	k.push(Vector3(0, 2.72, 0.05), Vector3(-6, 0, 6))
	cookie(k, 0.62)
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
							cookie(k, 0.078 * (s if n < 2 else 1.15), [PINK, AQUA, SUNNY][i])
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
	var k := MeshKit.new()                 # Rettungsringstation
	bed(k, 2.3, 2.3, 0.16)
	k.paint(PEARL, 0.25).push(Vector3(0, 0.90, -0.05)).rbox(Vector3(1.54, 1.66, 1.38), 0.26, 4).pop()
	k.paint(CORAL, 0.3).push(Vector3(0, 0.34, -0.05)).rbox(Vector3(1.58, 0.42, 1.42), 0.10, 2).pop()
	spire(k, Vector3(0, 1.72, -0.05), 1.18, 1.25, CORAL, PEARL, 3.5)
	k.push(Vector3(0, 2.62, 0.85), Vector3(78, 0, 0))
	k.paint(CORAL, 0.5).torus(0.46, 0.155, 28, 10)
	for i in 4:
		var a := TAU * i / 4.0
		k.paint(PEARL, 0.4).push(Vector3(cos(a) * 0.46, 0, sin(a) * 0.46), Vector3(0, -rad_to_deg(a), 0), Vector3(1, 1, 1)).rbox(Vector3(0.36, 0.34, 0.20), 0.09, 2).pop()
	k.pop()
	k.push(Vector3(0, 0.10, 0.62))
	k.paint(GOLD, 0.6).prism(_arch(0.40, 1.22), 0.08)
	k.paint(TEAL, 0.4).push(Vector3(0, 0, 0.02)).prism(_arch(0.32, 1.10), 0.08).pop()
	k.pop()
	porthole(k, Vector3(0, 0.95, 0.69), 0.17)
	k.push(Vector3(0, 1.56, 0.68)).paint(Color.WHITE, 0.4).rbox(Vector3(0.38, 0.38, 0.06), 0.08, 2)
	k.paint(Color("e76f6f"), 0.5, 0.2).push(Vector3(0, 0, 0.035)).rbox(Vector3(0.26, 0.09, 0.04), 0.03, 1).pop().push(Vector3(0, 0, 0.035)).rbox(Vector3(0.09, 0.26, 0.04), 0.03, 1).pop()
	k.pop()
	coral(k, Vector3(-0.95, 0.03, 0.75), 0.55, PINK, 1.0, 5)
	weed(k, Vector3(0.98, 0.03, 0.60), 0.8, KELP, 4)
	o["shop_firstaid"] = k
	k = MeshKit.new()                      # Seekarte
	bed(k, 2.0, 1.6, 0.16)
	for s: float in [-1.0, 1.0]:
		k.paint(DRIFT, 0.15).tube([Vector3(s * 0.74, 0.02, 0), Vector3(s * 0.78, 1.0, 0.02), Vector3(s * 0.74, 2.1, 0)], [0.10, 0.075, 0.085], 8)
		pearl(k, Vector3(s * 0.74, 2.18, 0), 0.12)
		coral(k, Vector3(s * 0.88, 0.02, 0.22), 0.45, [CORAL, LILA][int(s > 0)], s, 4)
	k.paint(TEAL, 0.2).push(Vector3(0, 1.28, 0)).rbox(Vector3(1.38, 1.22, 0.12), 0.10, 3).pop()
	k.paint(Color("fbeec9"), 0.1).push(Vector3(0, 1.28, 0.065)).rbox(Vector3(1.22, 1.06, 0.03), 0.06, 2).pop()
	k.paint(AQUA.darkened(0.1), 0.3).tube([Vector3(-0.45, 0.95, 0.09), Vector3(-0.25, 1.22, 0.09), Vector3(0.02, 1.12, 0.09), Vector3(0.18, 1.42, 0.09), Vector3(0.44, 1.56, 0.09)], 0.026, 5)
	starfish(k, Vector3(-0.32, 1.58, 0.09), 0.14, CORAL)
	shell(k, Vector3(0.36, 0.92, 0.08), 0.15, PINK, Vector3.ZERO, 0.2, PEARL, 6)
	k.paint(Color("d9534f"), 0.4).push(Vector3(0.44, 1.56, 0.10), Vector3(0, 0, 45)).rbox(Vector3(0.18, 0.045, 0.02), 0.008, 1).pop().push(Vector3(0.44, 1.56, 0.10), Vector3(0, 0, -45)).rbox(Vector3(0.18, 0.045, 0.02), 0.008, 1).pop()
	shell(k, Vector3(0, 1.92, 0.0), 0.62, CORAL, Vector3.ZERO, 0.24, PEARL, 8)
	k.paint(NAVY, 0.6, 0.15).push(Vector3(0, 2.62, 0), Vector3(90, 0, 0)).push(Vector3(0, 0.03, 0)).cyl(0.32, 0.12, 0.04, 22).pop().pop()
	k.paint(GOLD, 0.8).push(Vector3(0, 2.62, 0.10), Vector3(90, 0, 0)).torus(0.32, 0.045, 22, 6).pop()
	k.paint(Color.WHITE, 0.6, 0.3).push(Vector3(0, 2.57, 0.175)).rbox(Vector3(0.09, 0.24, 0.04), 0.02, 1).pop().push(Vector3(0, 2.76, 0.175)).ball(0.055, 10).pop()
	o["shop_info"] = k
	k = MeshKit.new()                      # Muschelschale mit Anemonen
	bed(k, 1.2, 1.2, 0.10)
	for i in 3:
		var a := TAU * i / 3.0
		shell(k, Vector3(cos(a) * 0.12, 0.03, sin(a) * 0.12), 0.55, [LILA, PINK, AQUA][i], Vector3(30, 90 - rad_to_deg(a), 0), 0.42, PEARL, 7)
	k.paint(SAND, 0.1).push(Vector3(0, 0.26, 0)).sph(Vector3(0.34, 0.14, 0.34), 14, 6).pop()
	anemone(k, Vector3(0.02, 0.28, 0.05), 0.34, PINK)
	anemone(k, Vector3(-0.20, 0.26, -0.12), 0.25, SUNNY, 1.0)
	anemone(k, Vector3(0.22, 0.26, -0.10), 0.22, LILA, 2.0)
	o["deco_planter"] = k


# --- Klo, Tor, Zaun, Kasse -----------------------------------------------------------------------------------------

## Kopf einer Krake, Mitte p unten, Radius r, schaut nach +z
static func octo(k: MeshKit, p: Vector3, r: float, c := LILA, hat := false) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * r)
	k.paint(c, 0.35).push(Vector3(0, 0.86, -0.08), Vector3(-8, 0, 0)).sph(Vector3(1.0, 1.0, 0.94), 24, 16).pop()
	k.push(Vector3(0, 0.22, 0.05)).sph(Vector3(0.86, 0.42, 0.82), 20, 10).pop()
	for i in 6:
		var a := i * 1.9 + 0.5
		k.paint(c.lightened(0.20), 0.3).push(Vector3(cos(a) * 0.55, 1.45 + 0.16 * sin(i * 2.0), sin(a) * 0.42 - 0.2)).sph(Vector3(0.16, 0.10, 0.16), 9, 6).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(c, 0.35).push(Vector3(g * 0.36, 0.80, 0.72)).ball(0.31, 14).pop()
		M.eye(k, Vector3(g * 0.36, 0.84, 0.86), 0.225)
		k.paint(PINK.darkened(0.06), 0.2).push(Vector3(g * 0.66, 0.46, 0.68), Vector3(0, g * 40, 0)).sph(Vector3(0.15, 0.09, 0.05), 9, 5).pop()
	M.smile(k, Vector3(0, 0.44, 0.92), 0.24, 0.040, 0.06)
	k.pop()


## Fangarm mit Saugnäpfen: pts Mittellinie, dicker Anfang r
static func arm(k: MeshKit, pts: Array, r: float, c := LILA, down := Vector3.DOWN, tip := 0.22) -> void:
	var raw := pts                         # zwischen den Punkten weich runden
	pts = []
	for i in raw.size() - 1:
		for q in 4:
			pts.push_back((raw[i] as Vector3).cubic_interpolate(raw[i + 1], raw[maxi(0, i - 1)], raw[mini(raw.size() - 1, i + 2)], q / 4.0))
	pts.push_back(raw[-1])
	var w := []
	var n := pts.size()
	for i in n:
		w.push_back(r * lerpf(1.0, tip, pow(float(i) / (n - 1), 0.85)))
	k.paint(c, 0.35).tube(pts, w, 11)
	for i in range(2, n - 1, 2):
		var t: Vector3 = (pts[i + 1] - pts[i - 1]).normalized()
		var d := (down - t * down.dot(t)).normalized()
		k.paint(c.lerp(PEARL, 0.60), 0.35).push(pts[i] + d * w[i] * 0.86).ball(w[i] * 0.36, 7).pop()


static func _toilet(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Häuschen mit einer Krake auf dem Dach
	k.paint(SAND.lerp(PEARL, 0.4), 0.1).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.05).pop()
	k.paint(PEARL, 0.2).push(Vector3(0, 0.95, -0.52)).rbox(Vector3(1.74, 1.8, 0.70), 0.22, 3).pop()
	for x: float in [-0.79, 0.0, 0.79]:
		k.paint([AQUA, PINK, AQUA][int(x * 1.3 + 1.03)].lerp(PEARL, 0.30), 0.25).push(Vector3(x, 0.95, 0.12)).rbox(Vector3(0.18, 1.75, 1.12), 0.08, 2).pop()
	k.paint(PEARL, 0.25).push(Vector3(0, 1.78, 0.10)).rbox(Vector3(1.96, 0.26, 1.60), 0.11, 2).pop()
	for i in 10:
		pearl(k, Vector3(-0.81 + i * 0.18, 1.67, 0.90), 0.055, [PEARL, AQUA][i % 2])
	for s: float in [-1.0, 1.0]:
		k.paint(Color("eef6f8"), 0.3).lit(0.85).push(Vector3(s * 0.4, 0.95, -0.17)).rbox(Vector3(0.66, 1.4, 0.04), 0.01, 1).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.1, 0.12)).cyl(0.15, 0.34, 0.04, 14, 0.19).pop()
		k.paint([M.PINK, M.BLUE][int(s > 0)], 0.6).push(Vector3(s * 0.4, 0.47, 0.12), Vector3(90, 0, 0)).torus(0.13, 0.04, 16, 6).pop()
		k.paint(M.WHITE, 0.8).lit(0.8).push(Vector3(s * 0.4, 0.62, -0.08)).rbox(Vector3(0.34, 0.34, 0.14), 0.04, 1).pop()
	octo(k, Vector3(0, 1.84, -0.05), 0.62, LILA)
	for i in 6:                            # Arme hängen über die Dachkante
		var a := deg_to_rad([-18.0, 18.0, 82.0, -82.0, 140.0, -140.0][i])
		var d := Vector3(sin(a), 0, cos(a))
		var e: float = 0.98 if absf(d.x) > 0.7 else 0.92
		var s := Vector3(d.z, 0, -d.x)
		arm(k, [Vector3(0, 1.98, -0.05) + d * 0.40, Vector3(0, 2.00, 0) + d * 0.72, Vector3(0, 1.92, 0) + d * e, Vector3(0, 1.62, 0) + d * (e + 0.10), Vector3(0, 1.38, 0) + d * (e + 0.10) + s * 0.08, Vector3(0, 1.32, 0) + d * (e + 0.18) + s * 0.20], 0.17, LILA, -d)
	coral(k, Vector3(-0.90, 0.08, 0.84), 0.36, CORAL, 0.6, 4)
	o["shop_toilet"] = k


static func _gate(o: Dictionary) -> void:
	var k := MeshKit.new()                 # zwei Schneckentürme, darüber Welle und Muschel
	for s: float in [-1.0, 1.0]:
		var c: Color = [CORAL, AQUA][int(s > 0)]
		k.push(Vector3(s * 3.2, 0, 0))
		bed(k, 4.0, 3.6, 0.30)
		k.paint(c.lerp(PEARL, 0.55), 0.2).push(Vector3(0, 0.0, 0)).lathe([Vector2(1.25, 0), Vector2(1.06, 0.5), Vector2(0.94, 2.2), Vector2(1.00, 3.25), Vector2(1.16, 3.6), Vector2(0, 3.7)], 26).pop()
		for i in 3:
			k.paint([c, GOLD][i % 2], 0.4).push(Vector3(0, 0.62 + i * 1.42, 0)).torus(1.02 - 0.03 * (i % 2), 0.075, 26, 6).pop()
		for yaw: float in [0.0, 180.0]:
			var g := 1.0 if yaw == 0.0 else -1.0
			porthole(k, Vector3(0, 2.72, 0.97 * g), 0.42, yaw)
			shell(k, Vector3(0, 1.02, 0.98 * g), 0.52, c, Vector3(0, yaw, 0), 0.3)
		spire(k, Vector3(0, 3.66, 0), 1.48, 2.5, c, PEARL, 4.5)
		pearl(k, Vector3(0, 6.22, 0), 0.20)
		for e: Array in [[1.35, 1.1, 1.25, CORAL], [-1.45, 0.9, 0.95, LILA], [1.3, -1.2, 1.1, SUNNY]]:
			coral(k, Vector3(float(e[0]) * s, 0.05, e[1]), e[2], e[3], float(e[0]), 5)
		weed(k, Vector3(-0.75 * s, 0.05, 1.45), 1.7, KELP, 5, s)
		weed(k, Vector3(1.6 * s, 0.05, -0.3), 2.4, KELP, 6, s * 2.0)
		k.pop()
	var arc := []                          # Bogen aus zwei Fangarmen, die sich in der Mitte treffen
	for i in 13:
		var t := i / 12.0
		var a := PI * t
		arc.push_back(Vector3(-cos(a) * 2.25, 3.0 + sin(a) * 1.55, 0))
	k.paint(TEAL.lerp(PEARL, 0.15), 0.4).tube(arc, 0.26, 10)
	for i in range(1, 12):
		k.paint(PEARL, 0.5).push(arc[i] + Vector3(0, -0.02, 0.24)).ball(0.10, 8).pop().push(arc[i] + Vector3(0, -0.02, -0.24)).ball(0.10, 8).pop()
	k.paint(Color("fffaf0"), 0.3, 0.12).push(Vector3(0, 6.05, 0.05)).rbox(Vector3(6.2, 1.35, 0.3), 0.3, 3).pop()
	k.paint(TEAL, 0.3).push(Vector3(0, 6.05, 0)).rbox(Vector3(6.5, 1.66, 0.28), 0.4, 4).pop()
	k.paint(PEARL, 0.2).push(Vector3(0, 5.08, -0.02)).rbox(Vector3(4.2, 0.36, 0.44), 0.16, 3).pop()
	for i in 21:                           # Perlen rundherum
		pearl(k, Vector3(-3.0 + i * 0.30, 6.88, 0.0), 0.115, [PEARL, PINK][i % 2])
		if absf(-3.0 + i * 0.30) < 2.9:
			pearl(k, Vector3(-3.0 + i * 0.30, 5.24, 0.12), 0.095, [PEARL, AQUA][i % 2])
	for g: float in [1.0, -1.0]:
		shell(k, Vector3(0, 6.90, 0.03 * g), 1.05, CORAL, Vector3(0, 0 if g > 0 else 180, 0), 0.24, PEARL, 11)
		starfish(k, Vector3(2.55 * g, 7.20, 0.02), 0.42, SUNNY, Vector3(0, 0, -10 * g), true)
	pearl(k, Vector3(0, 7.14, 0.30), 0.24)
	for x: float in [-1.0, 1.0]:
		lantern(k, Vector3(x * 1.05, 3.85, 0.0), 1.9, [PINK, AQUA][int(x > 0)])
	o["world_gate"] = k
	k = MeshKit.new()                      # Zaun: Treibholz, Tau und Muscheln
	for i in 3:
		var x := -0.67 + i * 0.67
		k.paint([DRIFT, DRIFT.lerp(PEARL, 0.35), DRIFT][i], 0.15).push(Vector3(x, 0, 0.03), Vector3(0, 0, [3, -4, 2][i])).lathe([Vector2(0.10, 0), Vector2(0.075, 0.30), Vector2(0.085, 0.74), Vector2(0, 0.79)], 7).pop()
		if i == 1:
			shell(k, Vector3(x - 0.05, 0.74, 0.05), 0.21, CORAL, Vector3.ZERO, 0.3, PEARL, 6)
		else:
			pearl(k, Vector3(x, 0.84, 0.03), 0.085)
	for y: float in [0.30, 0.60]:
		var pts := []
		for q in 13:
			var x := -1.0 + q / 6.0
			pts.push_back(Vector3(x, y - 0.05 * absf(sin((x + 0.67) / 0.67 * PI)), 0.10))
		k.paint(SAND.darkened(0.10), 0.1).tube(pts, 0.032, 5)
	k.paint(SAND, 0.08).push(Vector3(0, 0.0, 0.03)).sph(Vector3(1.0, 0.10, 0.24), 14, 5).pop()
	o["world_fence"] = k


## Tauchboot nach +x, Rumpf liegt auf y = 0, Länge ungefähr l
static func sub(k: MeshKit, l: float, r: float, c := SUNNY, c2 := CORAL, windows := 4) -> void:
	k.push(Vector3(0, r + 0.12, 0))
	k.paint(c, 0.6).push(Vector3.ZERO, Vector3(0, 0, -90)).lathe([Vector2(0, -l * 0.5), Vector2(r * 0.42, -l * 0.485), Vector2(r * 0.78, -l * 0.40), Vector2(r, -l * 0.22), Vector2(r, l * 0.20), Vector2(r * 0.86, l * 0.36), Vector2(r * 0.50, l * 0.47), Vector2(0, l * 0.5)], 26).pop()
	for x: float in [-0.21, 0.19]:
		k.paint(c2, 0.5).push(Vector3(x * l, 0, 0), Vector3(0, 0, 90)).torus(r * 1.0, r * 0.065, 28, 6).pop()
	k.paint(c.lerp(PEARL, 0.65), 0.4).push(Vector3(0, -r * 0.46, 0)).sph(Vector3(l * 0.40, r * 0.62, r * 0.92), 24, 10).pop()
	for i in windows:
		for g: float in [-1.0, 1.0]:
			porthole(k, Vector3(lerpf(-0.13, 0.12, float(i) / maxf(1.0, windows - 1.0)) * l, r * 0.22, r * 0.965 * g), r * 0.24, 0.0 if g > 0 else 180.0)
	porthole(k, Vector3(l * 0.445, 0.0, 0), r * 0.44, 90.0, GOLD, false)
	k.paint(c2, 0.5).push(Vector3(l * 0.02, r * 0.86, 0)).lathe([Vector2(r * 0.60, 0), Vector2(r * 0.52, r * 0.62), Vector2(r * 0.40, r * 0.74), Vector2(0, r * 0.76)], 20).pop()
	k.paint(GOLD, 0.7).push(Vector3(l * 0.02, r * 1.56, 0)).torus(r * 0.44, r * 0.06, 20, 6).pop()
	k.tube([Vector3(l * 0.02, r * 1.5, 0), Vector3(l * 0.02, r * 2.25, 0), Vector3(l * 0.02 + r * 0.30, r * 2.35, 0)], r * 0.085, 8)
	k.paint(Color("c4f1fb"), 0.9, 0.5).push(Vector3(l * 0.02 + r * 0.32, r * 2.35, 0)).ball(r * 0.10, 8).pop()
	for a: float in [0.0, 90.0, 180.0, 270.0]:             # Leitwerk
		k.push(Vector3(-l * 0.43, 0, 0), Vector3(a, 0, 0))
		k.paint(c2, 0.5).push(Vector3(0, r * 0.62, 0), Vector3(0, 0, 24)).rbox(Vector3(l * 0.10, r * 0.78, r * 0.10), r * 0.045, 2).pop()
		k.pop()
	for i in 3:                                            # Schraube
		k.paint(GOLD, 0.8).push(Vector3(-l * 0.515, 0, 0), Vector3(120 * i, 0, 0)).push(Vector3(0, r * 0.30, 0), Vector3(0, 30, 0)).sph(Vector3(r * 0.06, r * 0.30, r * 0.14), 9, 6).pop().pop()
	k.push(Vector3(-l * 0.52, 0, 0)).ball(r * 0.12, 9).pop()
	k.pop()


static func _ships(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Anlegeplatz: Steg auf Korallenstein, seitlich Muscheln
	for i in 12:
		var z := -8.0 + i * 1.42
		k.paint([PEARL2, SAND.lerp(PEARL, 0.4)][i % 2], 0.2).push(Vector3(0, 0.30, z)).rbox(Vector3(5.6, 0.18, 1.36), 0.06, 2).pop()
	for s: float in [-1.0, 1.0]:
		for i in 5:
			rock(k, Vector3(s * 2.4, -2.2, -7.0 + i * 3.4), Vector3(1.6, 2.9, 1.7), ROCK, i)
			k.paint(DRIFT, 0.15).push(Vector3(s * 2.72, 0.2, -7.4 + i * 3.55)).cyl(0.12, 1.0, 0.03, 8).pop()
			pearl(k, Vector3(s * 2.72, 1.30, -7.4 + i * 3.55), 0.15)
			if i > 0:
				rope(k, Vector3(s * 2.72, 1.05, -7.4 + (i - 1) * 3.55), Vector3(s * 2.72, 1.05, -7.4 + i * 3.55), 0.24, 0.045)
		coral(k, Vector3(s * 3.4, -1.0, -4.0), 1.9, [CORAL, LILA][int(s > 0)], s)
		weed(k, Vector3(s * 3.3, -1.2, 1.5), 3.0, KELP, 6, s)
		lantern(k, Vector3(s * 2.72, 2.35, 6.8), 1.7, [PINK, AQUA][int(s > 0)])
	o["world_pier"] = k
	k = MeshKit.new()                      # die Fähre ist ein Tauchboot
	sub(k, 13.0, 2.3, TEAL, CORAL, 5)
	o["world_ferry"] = k
	k = MeshKit.new()
	sub(k, 7.0, 1.25, LILA, SUNNY, 3)
	for i in k.v.size():                   # out_sail schaut nach -z statt nach +x
		k.v[i] = Vector3(k.v[i].z, k.v[i].y, -k.v[i].x)
		k.n[i] = Vector3(k.n[i].z, k.n[i].y, -k.n[i].x)
	o["out_sail"] = k
	k = MeshKit.new()
	sub(k, 24.0, 3.9, CORAL, SUNNY, 7)
	o["world_ship"] = k


static func _desk(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Kasse in einer großen Muschel
	bed(k, 2.9, 2.6, 0.22)
	k.paint(PEARL2, 0.2).push(Vector3(0, 0.08, 0)).rbox(Vector3(2.0, 0.12, 1.8), 0.05, 2).pop()
	k.paint(PINK.lerp(PEARL, 0.35), 0.25).push(Vector3(0, 0.52, 0.1)).rbox(Vector3(1.90, 0.86, 1.24), 0.16, 3).pop()
	for i in 3:
		shell(k, Vector3(-0.60 + i * 0.60, 0.16, 0.715), 0.36, [AQUA, CORAL, AQUA][i], Vector3.ZERO, 0.22, PEARL, 7)
	k.paint(PEARL, 0.5).push(Vector3(0, 0.99, 0.42)).rbox(Vector3(2.16, 0.12, 0.92), 0.055, 3).pop()
	k.paint(AQUA.lerp(PEARL, 0.45), 0.2).push(Vector3(0, 1.72, -0.74)).rbox(Vector3(1.86, 1.55, 0.14), 0.06, 2).pop()
	porthole(k, Vector3(-0.45, 1.85, -0.66), 0.26)
	porthole(k, Vector3(0.45, 1.85, -0.66), 0.26)
	for x: float in [-0.95, 0.95]:
		k.paint(DRIFT.lerp(PEARL, 0.35), 0.15).tube([Vector3(x, 0.9, 0.72), Vector3(x * 1.04, 1.7, 0.74), Vector3(x, 2.52, 0.72)], [0.085, 0.065, 0.08], 8, false)
		lantern(k, Vector3(x * 1.20, 2.02, 0.95), 1.05, [PINK, AQUA][int(x > 0)])
	spire(k, Vector3(0, 2.50, 0), 1.78, 1.75, PINK, PEARL, 3.6)
	k.paint(M.SUN, 0.5, 0.15).push(Vector3(0, 2.78, 1.62), Vector3(-10, 0, 0)).rbox(Vector3(1.9, 0.62, 0.12), 0.1, 2).pop()
	k.paint(M.CORAL, 0.6).push(Vector3(-0.72, 1.12, 0.5), Vector3(0, 0, 90)).cyl(0.13, 0.12, 0.02, 14).pop()
	coral(k, Vector3(-1.20, 0.05, 0.85), 0.75, CORAL, 1.0)
	weed(k, Vector3(1.22, 0.05, 0.75), 1.2, KELP, 5)
	o["desk_booth"] = k
	k = MeshKit.new()
	k.paint(AQUA, 0.4).lathe([Vector2(0.20, 0), Vector2(0.16, 0.10), Vector2(0.06, 0.18), Vector2(0.06, 1.05), Vector2(0, 1.05)], 11)
	pearl(k, Vector3(0, 1.14, 0), 0.13)
	o["desk_post"] = k


# --- Bank, Laterne, Müllfisch, Beet --------------------------------------------------------------------------------

static func _street(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Muschelbank
	bed(k, 2.1, 1.0, 0.10)
	for s: float in [-1.0, 1.0]:
		rock(k, Vector3(s * 0.60, 0.0, 0.02), Vector3(0.44, 0.52, 0.56), ROCK.lightened(0.1), s)
	k.paint(PEARL, 0.4).push(Vector3(0, 0.44, 0.05)).rbox(Vector3(1.70, 0.13, 0.56), 0.06, 3).pop()
	for i in 3:
		shell(k, Vector3(-0.54 + i * 0.54, 0.46, -0.24), 0.40 + 0.10 * (i % 2), [PINK, CORAL, PINK][i], Vector3(-12, 0, 0), 0.26, PEARL, 8)
	for s: float in [-1.0, 1.0]:
		pearl(k, Vector3(s * 0.84, 0.56, 0.10), 0.085)
	o["deco_bench"] = k
	k = MeshKit.new()                      # Quallenlaterne
	bed(k, 0.95, 0.95, 0.12)
	coral(k, Vector3(0.12, 0.02, 0.10), 0.42, CORAL, 0.4, 4)
	k.paint(TEAL, 0.35).tube([Vector3(0, 0, 0), Vector3(0.03, 0.9, 0), Vector3(-0.03, 1.8, 0), Vector3(0.02, 2.42, 0), Vector3(0.18, 2.66, 0), Vector3(0.36, 2.60, 0)], [0.085, 0.060, 0.052, 0.045, 0.038, 0.030], 8)
	for i in 4:
		k.paint(GOLD, 0.6).push(Vector3(0.02 - 0.012 * i, 0.55 + i * 0.5, 0)).torus(0.062, 0.018, 10, 5).pop()
	lantern(k, Vector3(0.40, 2.28, 0), 1.35, PINK)
	o["deco_lamp"] = k
	k = MeshKit.new()                      # Kugelfisch schluckt Müll, Maul auf derselben Höhe wie beim Müllmonster
	var c := SUNNY
	bed(k, 1.2, 1.1, 0.10)
	coral(k, Vector3(-0.42, 0.0, 0.20), 0.30, CORAL, 0.2, 4)
	k.paint(ROCK, 0.1).push(Vector3(0, 0.10, 0)).sph(Vector3(0.34, 0.18, 0.30), 14, 7).pop()
	k.paint(c, 0.35).push(Vector3(0, 0.66, 0)).sph(Vector3(0.50, 0.47, 0.46), 24, 16).pop()
	k.paint(PEARL, 0.35).push(Vector3(0, 0.55, 0.04)).sph(Vector3(0.46, 0.37, 0.44), 22, 12).pop()
	for i in 34:                           # Stacheln
		var y := 1.0 - 1.72 * i / 33.0
		var a := i * 2.4
		var q := sqrt(maxf(0.0, 1.0 - y * y))
		var d := Vector3(cos(a) * q, y, sin(a) * q)
		if d.z > 0.62 and d.y < 0.75:
			continue
		var b := Vector3(d.x * 0.49, 0.66 + d.y * 0.46, d.z * 0.45)
		k.paint(c.darkened(0.12) if y > -0.1 else PEARL2.darkened(0.05), 0.3).tube([b, b + d * 0.10], [0.032, 0.004], 5)
	k.paint(Color("6b3b52"), 0.2).push(Vector3(0, 0.62, 0.36)).sph(Vector3(0.26, 0.17, 0.12), 18, 10).pop()
	k.paint(PINK, 0.4).push(Vector3(0, 0.53, 0.43)).sph(Vector3(0.15, 0.05, 0.07), 12, 7).pop()
	k.paint(CORAL, 0.4).push(Vector3(0, 0.62, 0.42), Vector3(90, 0, 0), Vector3(1.0, 1, 0.66)).torus(0.27, 0.055, 26, 7).pop()
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.21, 0.98, 0.32), 0.135)
		k.push(Vector3(g * 0.50, 0.66, 0.02), Vector3(0, g * 20, g * 18))
		k.paint(PEACH, 0.35).sph(Vector3(0.17, 0.12, 0.035), 11, 6)
		k.pop()
		k.paint(PINK, 0.2).push(Vector3(g * 0.38, 0.74, 0.29), Vector3(0, g * 45, 0)).sph(Vector3(0.07, 0.045, 0.03), 8, 5).pop()
	k.paint(PEACH, 0.35).push(Vector3(0, 1.14, -0.10), Vector3(-30, 0, 0)).sph(Vector3(0.035, 0.14, 0.15), 9, 6).pop()
	k.push(Vector3(0, 0.70, -0.52)).sph(Vector3(0.035, 0.18, 0.14), 9, 6).pop()
	o["deco_bin"] = k
	k = MeshKit.new()                      # Anemonenbeet
	bed(k, 2.3, 2.3, 0.26)
	for e: Array in [[0.0, 0.05, 0.62, 0], [0.62, 0.35, 0.42, 1], [-0.60, 0.30, 0.46, 2], [0.42, -0.58, 0.44, 3], [-0.46, -0.52, 0.40, 4], [0.05, 0.80, 0.32, 5], [-0.92, -0.12, 0.26, 1], [0.95, -0.18, 0.28, 2]]:
		anemone(k, Vector3(e[0], 0.10, e[1]), e[2], [PINK, SUNNY, LILA, CORAL, AQUA, PEACH][e[3]], e[3])
	weed(k, Vector3(-0.15, 0.10, -0.85), 0.9, KELP, 4)
	shell(k, Vector3(0.62, 0.10, 0.82), 0.20, CORAL, Vector3(-50, 20, 0), 0.3, PEARL, 6)
	starfish(k, Vector3(-0.62, 0.17, 0.80), 0.20, SUNNY, Vector3(-82, 0, 20))
	o["deco_flowers"] = k


# --- Hotels ----------------------------------------------------------------------------------------------------------

static func _hotels(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Muschelbettchen: drei aufgeklappte Muscheln
	bed(k, 6.6, 6.4, 0.30)
	for e: Array in [[-1.55, -0.9, 24.0, PINK], [1.55, -0.9, -24.0, AQUA], [0.0, 1.45, 0.0, LILA]]:
		var c: Color = e[3]
		k.push(Vector3(e[0], 0.14, e[1]), Vector3(0, e[2], 0))
		k.push(Vector3(0, 0.10, -0.95), Vector3(-90, 180, 0), Vector3(1, 1.18, 1))          # untere Schale liegt
		shell(k, Vector3.ZERO, 1.72, c, Vector3(0, 180, 180), 0.30, PEARL, 11)
		k.pop()
		k.push(Vector3(0, 0.22, -1.0), Vector3(18, 0, 0))                                    # obere steht als Himmel dahinter
		shell(k, Vector3.ZERO, 1.78, c, Vector3.ZERO, -0.42, PEARL, 11)
		k.pop()
		k.paint(PEARL, 0.3).push(Vector3(0, 0.40, 0.10)).rbox(Vector3(1.60, 0.30, 1.86), 0.14, 3).pop()
		k.paint(c, 0.15).push(Vector3(0, 0.54, 0.34)).rbox(Vector3(1.66, 0.22, 1.36), 0.10, 3).pop()
		for i in 5:
			pearl(k, Vector3(-0.60 + i * 0.30, 0.60, -0.30), 0.065)
		for g: float in [-1.0, 1.0]:
			k.paint(PEARL, 0.1).push(Vector3(g * 0.38, 0.62, -0.60), Vector3(-14, 0, 0)).rbox(Vector3(0.62, 0.20, 0.42), 0.095, 3).pop()
		pearl(k, Vector3(0, 2.18, -0.72), 0.24, Color("fff0c0"), 1.1)
		k.pop()
	for g: float in [-1.0, 1.0]:
		coral(k, Vector3(g * 2.5, 0.05, 1.7), 1.15, [CORAL, SUNNY][int(g > 0)], g)
		weed(k, Vector3(g * 2.7, 0.05, -2.3), 2.3, KELP, 6, g)
	lantern(k, Vector3(0, 2.7, -1.6), 1.6, PINK)
	k.paint(TEAL, 0.3).tube([Vector3(0, 0.1, -2.3), Vector3(0.05, 1.8, -2.3), Vector3(0, 3.05, -2.0), Vector3(0, 3.08, -1.62)], [0.08, 0.06, 0.05, 0.04], 7)
	o["hotel_tent"] = k
	k = MeshKit.new()                      # Schneckenhaus-Pension
	bed(k, 6.6, 8.6, 0.34)
	snail(k, Vector3(0.15, 3.35, -0.9), 3.35, PEACH, PEARL, 0.0, 2.6)
	k.push(Vector3(0.0, 0.1, 1.15))                    # Eingang unten in der Öffnung
	k.paint(PEARL, 0.25).lathe([Vector2(1.36, 0), Vector2(1.28, 0.3), Vector2(1.18, 2.0), Vector2(1.36, 2.3), Vector2(0, 2.4)], 26)
	k.paint(GOLD, 0.6).push(Vector3(0, 0.35, 0)).torus(1.30, 0.06, 26, 6).pop()
	spire(k, Vector3(0, 2.32, 0), 1.72, 1.55, CORAL, PEARL, 3.6)
	pearl(k, Vector3(0, 3.98, 0), 0.20)
	doorway(k, Vector3(0, 0.05, 1.20), TEAL, 0.95)
	for g: float in [-1.0, 1.0]:
		porthole(k, Vector3(sin(g * 0.78) * 1.20, 1.45, cos(0.78) * 1.20), 0.30, g * 44.7)
		lantern(k, Vector3(g * 1.25, 2.05, 1.28), 1.2, [PINK, AQUA][int(g > 0)])
	k.pop()
	for e: Array in [[-1.95, 2.6, 0.42], [-1.85, 4.3, 0.38], [-0.3, 5.75, 0.42], [1.75, 4.9, 0.40], [2.2, 3.2, 0.36]]:       # Bullaugen in den Windungen
		porthole(k, Vector3(e[0], e[1], 0.42), e[2])
	for e: Array in [[-2.5, 2.4, 1.5, CORAL], [2.5, 2.6, 1.25, LILA], [2.7, -2.8, 1.7, SUNNY], [-2.6, -2.9, 1.4, PINK]]:
		coral(k, Vector3(e[0], 0.06, e[1]), e[2], e[3], e[0])
	weed(k, Vector3(-2.7, 0.06, 0.6), 2.6, KELP, 6)
	weed(k, Vector3(2.75, 0.06, 0.4), 2.1, KELP, 6, 1.0)
	o["hotel_shroom"] = k
	k = MeshKit.new()                      # Neptunpalast
	bed(k, 11.0, 8.8, 0.42)
	shell(k, Vector3(0, 2.6, -3.3), 5.2, CORAL, Vector3.ZERO, 0.14, PEARL, 13)
	k.paint(PEARL, 0.25).push(Vector3(0, 2.1, -1.5)).rbox(Vector3(6.4, 3.6, 3.2), 0.30, 4).pop()
	k.paint(AQUA.lerp(PEARL, 0.35), 0.2).push(Vector3(0, 0.75, -1.5)).rbox(Vector3(6.55, 1.0, 3.35), 0.20, 3).pop()
	for i in 9:
		pearl(k, Vector3(-2.9 + i * 0.725, 4.10, 0.0), 0.24, [PEARL, PINK][i % 2])
	for i in 5:
		if i != 2:
			porthole(k, Vector3(-2.5 + i * 1.25, 1.95, 0.10), 0.36)
			porthole(k, Vector3(-2.5 + i * 1.25, 3.10, 0.10), 0.28)
	doorway(k, Vector3(0, 0.55, 0.16), TEAL, 1.25)
	shell(k, Vector3(0, 3.05, 0.16), 0.75, PINK, Vector3.ZERO, 0.3)
	for e: Array in [[-3.55, -0.2, 5.0, 1.02, CORAL], [3.55, -0.2, 5.0, 1.02, AQUA], [-2.1, -2.7, 6.4, 0.95, LILA], [2.1, -2.7, 6.4, 0.95, PINK], [0.0, -2.0, 7.4, 1.25, PEACH]]:
		var c: Color = e[4]
		var hh: float = e[2]
		var r: float = e[3]
		k.push(Vector3(e[0], 0.25, e[1]))
		k.paint(c.lerp(PEARL, 0.6), 0.25).lathe([Vector2(r * 1.12, 0), Vector2(r, 0.3), Vector2(r * 0.90, hh * 0.5), Vector2(r * 0.94, hh - 0.6), Vector2(r * 1.14, hh - 0.2), Vector2(0, hh - 0.1)], 22)
		for y: float in [0.35, hh * 0.45, hh - 0.35]:
			k.paint([PEARL, GOLD][int(y > 1.0)], 0.5).push(Vector3(0, y, 0)).torus(r * 1.02, 0.065, 24, 6).pop()
		porthole(k, Vector3(0, hh * 0.68, r * 0.92), r * 0.34)
		spire(k, Vector3(0, hh - 0.15, 0), r * 1.42, r * 2.7, c, PEARL, 4.2)
		pearl(k, Vector3(0, hh - 0.15 + r * 2.78, 0), r * 0.18)
		k.pop()
	k.push(Vector3(0, 11.2, -2.0))                     # Dreizack auf dem höchsten Turm
	k.paint(GOLD, 0.8, 0.2).rod(Vector3(0, -0.4, 0), Vector3(0, 1.45, 0), 0.075, 8)
	k.tube([Vector3(-0.42, 1.30, 0), Vector3(-0.40, 0.75, 0), Vector3(0, 0.55, 0), Vector3(0.40, 0.75, 0), Vector3(0.42, 1.30, 0)], 0.07, 8)
	for x: float in [-0.42, 0.0, 0.42]:
		k.push(Vector3(x, 1.28 + (0.18 if x == 0.0 else 0.0), 0)).lathe([Vector2(0.15, 0), Vector2(0, 0.30)], 8).pop()
	k.pop()
	for i in 5:                            # Muscheltreppe
		k.paint([PEARL, PEARL2][i % 2], 0.3).push(Vector3(0, 0.10 + i * 0.11, 3.3 - i * 0.55)).rbox(Vector3(2.7 - i * 0.12, 0.22, 0.64), 0.09, 2).pop()
	for g: float in [-1.0, 1.0]:
		for e: Array in [[2.1, 2.1, 1.7, CORAL], [4.6, 1.9, 1.5, SUNNY], [4.7, -3.0, 2.2, PINK]]:
			coral(k, Vector3(g * float(e[0]), 0.08, e[1]), e[2], e[3], g * float(e[0]))
		weed(k, Vector3(g * 3.2, 0.08, 2.6), 2.6, KELP, 6, g)
		k.paint(TEAL, 0.35).tube([Vector3(g * 1.75, 0.2, 1.9), Vector3(g * 1.80, 1.6, 1.9), Vector3(g * 1.70, 2.55, 1.9), Vector3(g * 1.38, 2.70, 1.9)], [0.09, 0.065, 0.05, 0.04], 7)
		lantern(k, Vector3(g * 1.35, 2.35, 1.9), 1.6, [PINK, AQUA][int(g > 0)])
	o["hotel_castle"] = k


# --- Heimat-Bahnen, die auch im Meer stehen dürfen ---------------------------------------------------------------------

static func _rides(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Riesenrad: aufgeklappte Muscheln als Gondeln
	k.push(Vector3(0, -1.75, 0))
	k.push(Vector3(0, 0.05, 0), Vector3.ZERO, Vector3(1.08, 0.62, 0.90))
	k.paint(CORAL, 0.45).lathe([Vector2(0, 0), Vector2(0.55, 0.04), Vector2(0.95, 0.42), Vector2(1.04, 0.86), Vector2(0.94, 0.86), Vector2(0.80, 0.40), Vector2(0, 0.30)], 26)
	k.pop()
	for i in 13:
		var a := TAU * i / 13.0
		pearl(k, Vector3(cos(a) * 1.08, 0.60, sin(a) * 0.90), 0.085, [PEARL, PINK][i % 2])
	k.paint(PINK, 0.2).push(Vector3(0, 0.40, 0)).rbox(Vector3(1.02, 0.16, 0.44), 0.07, 2).pop()
	k.push(Vector3(0, 0.68, -0.28)).rbox(Vector3(1.02, 0.42, 0.13), 0.06, 2).pop()
	k.paint(GOLD, 0.7)
	for g: float in [-1.0, 1.0]:
		k.tube([Vector3(g * 0.92, 0.55, 0), Vector3(g * 0.86, 1.05, 0), Vector3(g * 0.42, 1.52, 0), Vector3(0, 1.66, 0)], 0.034, 6)
		M.eye(k, Vector3(g * 0.20, 0.33, 0.80), 0.08)
		k.paint(GOLD, 0.7)
	M.smile(k, Vector3(0, 0.22, 0.80), 0.10, 0.016, 0.03)
	spire(k, Vector3(0, 1.50, 0), 1.12, 0.80, CORAL, PEARL, 3.0)
	pearl(k, Vector3(0, 2.34, 0), 0.11)
	k.pop()
	o["ferris_gondola"] = k
	for i in 3:                            # Drehtassen: Schneckenhäuser
		k = MeshKit.new()
		var c: Color = [CORAL, AQUA, LILA][i]
		k.paint(PEARL2, 0.4).lathe([Vector2(0, 0), Vector2(1.18, 0.02), Vector2(1.30, 0.10), Vector2(1.16, 0.12), Vector2(0, 0.10)], 28)
		k.paint(PEARL, 0.6).lathe([Vector2(0.45, 0.12), Vector2(0.80, 0.18), Vector2(1.0, 0.42), Vector2(1.04, 0.80), Vector2(0.98, 0.84), Vector2(0.92, 0.80), Vector2(0.86, 0.40), Vector2(0, 0.32)], 30)
		var pts := []                      # die Windung läuft außen hoch
		var w := []
		for q in 61:
			var u := q / 60.0
			var a := u * TAU * 2.6
			pts.push_back(Vector3(cos(a), 0, sin(a)) * lerpf(0.66, 1.02, sqrt(u)) + Vector3(0, 0.16 + u * 0.62, 0))
			w.push_back(lerpf(0.10, 0.17, u))
		k.paint(c, 0.5).tube(pts, w, 9)
		snail(k, Vector3(1.34, 0.62, 0.12), 0.40, c, PEARL, 90.0, 1.8)
		for q in 12:
			var a := TAU * q / 12.0
			pearl(k, Vector3(cos(a) * 1.02, 0.90, sin(a) * 1.02), 0.07)
		k.paint(F.GOLD, 0.8).push(Vector3(0, 0.3, 0)).cyl(0.05, 0.42, 0.01, 8).pop().push(Vector3(0, 0.74, 0)).torus(0.2, 0.035, 16, 6).pop()
		o["cups_cup%d" % i] = k
	for ci in 4:                           # Scooter als dicke Fische
		k = MeshKit.new()
		var c: Color = [SUNNY, CORAL, AQUA, LILA][ci]
		var c3: Color = [CORAL, SUNNY, PINK, AQUA][ci]
		k.paint(INK.lightened(0.15), 0.4).push(Vector3(0, 0.12, 0)).rbox(Vector3(1.25, 0.17, 1.45), 0.08).pop()
		k.paint(c, 0.5).push(Vector3(0, 0.36, 0.02)).sph(Vector3(0.66, 0.34, 0.86), 24, 12).pop()
		k.paint(PEARL, 0.4).push(Vector3(0, 0.27, 0.05)).sph(Vector3(0.64, 0.23, 0.82), 22, 9).pop()
		k.paint(c.darkened(0.3), 0.3).push(Vector3(0, 0.56, -0.12)).sph(Vector3(0.42, 0.14, 0.44), 14, 8).pop()
		k.paint(c, 0.5).push(Vector3(0, 0.72, -0.52)).rbox(Vector3(0.8, 0.50, 0.18), 0.09).pop()
		for z: float in [-0.22, 0.28]:
			for g: float in [-1.0, 1.0]:
				k.paint(c3, 0.4).push(Vector3(g * 0.58, 0.40, z), Vector3(0, 0, g * -18)).sph(Vector3(0.10, 0.24, 0.08), 9, 7).pop()
		k.paint(c3, 0.4).push(Vector3(0, 0.55, -0.98), Vector3(20, 0, 0)).sph(Vector3(0.06, 0.40, 0.22), 11, 7).pop()          # Schwanz
		for g: float in [-1.0, 1.0]:
			k.push(Vector3(0, 0.55 + g * 0.20, -1.06), Vector3(-g * 34, 0, 0)).sph(Vector3(0.05, 0.14, 0.27), 10, 6).pop()
			k.push(Vector3(g * 0.70, 0.34, 0.12), Vector3(0, g * 24, g * -30)).sph(Vector3(0.05, 0.20, 0.15), 9, 6).pop()
			M.eye(k, Vector3(g * 0.30, 0.56, 0.68), 0.135)
			k.paint(c3, 0.4)
		k.paint(c3.darkened(0.04), 0.5).push(Vector3(0, 0.34, 0.86), Vector3(90, 0, 0), Vector3(1.2, 1, 0.8)).torus(0.11, 0.05, 16, 7).pop()
		o["bumper_car%d" % ci] = k
	_slide(o)


## Krakenrutsche: Die Rutschbahn ist ein Fangarm, oben auf dem Turm sitzt die Krake.
static func _slide(o: Dictionary) -> void:
	var MM := ModelsMore
	var H := ModelsMore.SLIDE_H
	var c := LILA
	var k := MeshKit.new()
	queue(k, 3, 4, CORAL, AQUA)
	k.push(Vector3(0, 0, -1.0))
	bed(k, 6.4, 6.4, 0.34)
	k.paint(PEARL2, 0.1).push(Vector3(0, 0.10, 0)).cyl(2.6, 0.10, 0.04, 30).pop()
	k.paint(AQUA.lerp(PEARL, 0.45), 0.2).lathe([Vector2(1.5, 0.1), Vector2(1.20, 0.6), Vector2(1.03, H * 0.5), Vector2(1.02, H), Vector2(0, H)], 26)
	for i in 6:
		k.paint([PEARL, GOLD][i % 2], 0.4).push(Vector3(0, 0.7 + i * (H - 0.8) / 5.5, 0)).torus(1.12 - i * 0.022, 0.06, 26, 6).pop()
	for i in 5:
		var a := 0.6 + i * 1.9
		porthole(k, Vector3(sin(a) * 1.05, 1.4 + i * 0.95, cos(a) * 1.05), 0.26, rad_to_deg(a))
	k.paint(PEARL, 0.3).push(Vector3(0, H, 0)).lathe([Vector2(0.9, -0.1), Vector2(1.34, 0.10), Vector2(1.34, 0.30), Vector2(0, 0.30)], 24).pop()
	for i in 7:                            # Käfig: sieben Fangarme halten die Krake
		var a := TAU * i / 7 + 0.2
		var d := Vector3(cos(a), 0, sin(a))
		arm(k, [d * 0.85 + Vector3(0, H + 1.72, 0), d * 1.24 + Vector3(0, H + 1.46, 0), d * 1.20 + Vector3(0, H + 0.95, 0), d * 1.12 + Vector3(0, H + 0.50, 0), d * 1.30 + Vector3(0, H + 0.30, 0)], 0.19, c, d, 0.5)
	octo(k, Vector3(0, H + 1.45, 0), 1.32, c)
	k.paint(GOLD, 0.8, 0.15).push(Vector3(0, H + 3.70, -0.18), Vector3(-6, 0, 0)).lathe([Vector2(0.52, 0), Vector2(0.62, 0.34), Vector2(0.55, 0.34), Vector2(0.46, 0.06), Vector2(0, 0.06)], 20).pop()
	for i in 6:
		var a := TAU * i / 6.0
		k.paint(GOLD, 0.8, 0.15).push(Vector3(cos(a) * 0.57, H + 4.02, sin(a) * 0.57 - 0.22)).lathe([Vector2(0.13, 0), Vector2(0, 0.30)], 7).pop()
		pearl(k, Vector3(cos(a) * 0.57, H + 4.34, sin(a) * 0.57 - 0.22), 0.07)
	var n := 84
	var first := k.v.size()                # glatte Rinne
	for i in n + 1:
		var p := MM.slide_point(float(i) / n)
		var out := Vector3(p.x, 0, p.z).normalized()
		for q in 5:
			var u := q / 4.0 * 2.0 - 1.0
			k.paint(c.lerp(PEARL, 0.72 - 0.25 * absf(u)), 0.7)
			k._vert(p + out * u * 0.42 + Vector3.UP * 0.05 * u * u, Vector3.UP - out * u * 0.3)
	k._grid(first, 5, n + 1)
	for side in 2:
		first = k.v.size()
		k.paint(c, 0.4)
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
		if i % 3 == 1:                     # Saugnäpfe außen
			k.paint(c.lerp(PEARL, 0.6), 0.4).push(p + out * 0.53 + Vector3(0, 0.0, 0)).ball(0.105, 8).pop()
	k.paint(c, 0.35).tube(under, 0.42, 9)
	k.paint(c.lightened(0.15), 0.5).tube(rim, 0.10, 7)
	doorway(k, Vector3(0.62, 0.12, 1.20), TEAL, 0.78)
	for q: Array in [[-2.35, 2.1, 1.3, CORAL], [2.35, -2.3, 1.5, SUNNY], [-2.35, -2.2, 1.2, PINK]]:
		coral(k, Vector3(q[0], 0.06, q[1]), q[2], q[3], q[0])
	weed(k, Vector3(2.5, 0.06, 1.7), 2.0, KELP, 5)
	k.pop()
	o["slide_base"] = k


## Die übrigen Bahnen: Zirkusfarben werden zu Rifffarben.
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
				k.c[i] = Color(PEARL.r * c.v, PEARL.g * c.v, PEARL.b * c.v, c.a).lerp(c, 0.4)
				continue
			var to := hue(c)
			if id == "train_base" and c.g > c.r and c.g > c.b:      # Wiese wird Sand, der Hügel ein Riff
				to = SAND if k.v[i].y < 0.16 else LILA
			var l := clampf(0.62 + c.v * 0.42, 0.72, 1.04)
			k.c[i] = Color(to.r * l, to.g * l, to.b * l, c.a).lerp(c, 0.06)
