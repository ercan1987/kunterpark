class_name Models
extends RefCounted
## Alle Modelle des Spiels. Wird von tools/bake.gd in assets/meshes/ gebacken.
## Maße: 1 Kachel = 2 m, Besucher sind rund 1 m groß, vorne ist +Z.

const CREAM := Color("fff3d9")
const WHITE := Color("ffffff")
const CORAL := Color("ff6b5e")
const RED := Color("f0474f")
const SUN := Color("ffc832")
const ORANGE := Color("ff9838")
const MINT := Color("4fd8b8")
const TEAL := Color("18a5a7")
const SKY := Color("45b4ff")
const BLUE := Color("3a78f0")
const LILAC := Color("a77bff")
const PINK := Color("ff86c0")
const LEAF := Color("63c74f")
const LEAF2 := Color("3fa95a")
const WOOD := Color("c98a55")
const WOOD2 := Color("9a6240")
const DARK := Color("38304f")
const STONE := Color("cfd3e6")
const GOLD := Color("ffbf2b")
const BULB := Color("fff1b0")

static var fmap: Dictionary = {}


static func all() -> Dictionary:
	var o := {}
	_carousel(o)
	_ferris(o)
	_whale(o)
	_frog(o)
	_coaster(o)
	_shops(o)
	_deco(o)
	_world(o)
	_people(o)
	ModelsMore.add(o)
	ModelsRides.add(o)
	return o


# --- Bausteine -------------------------------------------------------------

static func eye(k: MeshKit, p: Vector3, r: float, look := Vector3(0, 0, 1)) -> void:
	k.paint(WHITE, 0.8, -0.01).push(p).ball(r).pop()
	k.paint(DARK, 0.9, -0.01).push(p + look.normalized() * r * 0.5).ball(r * 0.66).pop()
	k.paint(WHITE, 0.9, -0.01).push(p + look.normalized() * r * 0.98 + Vector3(r * 0.22, r * 0.3, 0)).ball(r * 0.2, 8).pop()


static func smile(k: MeshKit, p: Vector3, w: float, r: float, dep := 0.12) -> void:
	var pts := []
	for i in 9:
		var t := i / 8.0 * 2.0 - 1.0
		pts.push_back(p + Vector3(t * w, t * t * w * 0.5, -t * t * dep))
	k.paint(DARK, 0.6).tube(pts, r, 6)


static func queue(k: MeshKit, w: int, d: int, c1: Color, c2: Color) -> void:
	var hw := w * 1.0
	var zf := d * 1.0
	k.paint(CREAM, 0.2).push(Vector3(0, 0.05, zf - 1.0)).rbox(Vector3(w * 2 - 0.12, 0.1, 1.9), 0.05).pop()
	k.paint(c2.lerp(CREAM, 0.55), 0.2)
	for i in w * 2:
		if i % 2 == 0:
			k.push(Vector3(-hw + 0.5 + i, 0.075, zf - 1.0)).rbox(Vector3(0.9, 0.08, 1.8), 0.03, 1).pop()
	# Seilpfosten als Zuckerstangen
	var posts: Array[Vector3] = []
	for s: float in [-1.0, 1.0]:
		posts.assign([])
		var x := 1.05
		while x <= hw - 0.05:
			posts.push_back(Vector3(s * x, 0.1, zf - 0.14))
			x += (hw - 1.2) / maxf(1.0, roundf((hw - 1.2) / 1.4)) if hw > 1.8 else 9.0
		if posts.size() < 2:
			posts.push_back(Vector3(s * (hw - 0.15), 0.1, zf - 0.14))
		for i in posts.size():
			_candy_post(k, posts[i], 0.62, c1)
			if i > 0:
				_rope(k, posts[i - 1] + Vector3.UP * 0.55, posts[i] + Vector3.UP * 0.55, c2)
	# Eingangsbogen
	for s: float in [-1.0, 1.0]:
		k.paint(c1, 0.5).push(Vector3(s * 0.86, 0.08, zf - 0.14)).cyl(0.11, 1.75, 0.04, 12).pop()
		k.paint(GOLD, 0.7).push(Vector3(s * 0.86, 1.92, zf - 0.14)).ball(0.16, 12).pop()
	var arch := []
	for i in 13:
		var a := PI * i / 12.0
		arch.push_back(Vector3(-cos(a) * 0.86, 1.7 + sin(a) * 0.55, zf - 0.14))
	k.paint(c2, 0.5).tube(arch, 0.12, 8)
	k.paint(GOLD, 0.7, 0.6).push(Vector3(0, 2.38, zf - 0.12)).prism(MeshKit.star(5, 0.3, 0.15), 0.14).pop()


static func _candy_post(k: MeshKit, p: Vector3, h: float, c1: Color) -> void:
	for i in 4:
		k.paint(c1 if i % 2 == 0 else WHITE, 0.5).push(p + Vector3.UP * h * i / 4.0).cyl(0.055, h / 4.0 + 0.01, 0.01, 8).pop()
	k.paint(GOLD, 0.7).push(p + Vector3.UP * (h + 0.05)).ball(0.09, 10).pop()


static func _rope(k: MeshKit, a: Vector3, b: Vector3, color: Color) -> void:
	var pts := []
	for i in 7:
		var t := i / 6.0
		pts.push_back(a.lerp(b, t) + Vector3.DOWN * sin(t * PI) * 0.14)
	k.paint(color, 0.4).tube(pts, 0.03, 6, false)


static func _bulbs(k: MeshKit, r: float, y: float, cnt: int, size := 0.09) -> void:
	var cs := [BULB, Color("ffb3d4"), Color("b5ecff")]
	for i in cnt:
		var a := TAU * i / cnt
		k.paint(cs[i % 3], 0.6, 1.0).push(Vector3(cos(a) * r, y, sin(a) * r)).ball(size, 8).pop()


# --- Karussell ---------------------------------------------------------------

static func _carousel(o: Dictionary) -> void:
	var k := MeshKit.new()
	queue(k, 5, 5, CORAL, SKY)
	k.push(Vector3(0, 0, -1.0))
	k.paint(LILAC, 0.3).cyl(3.95, 0.22, 0.08, 40)
	k.paint(CREAM, 0.3).push(Vector3(0, 0.2, 0)).cyl(3.75, 0.1, 0.04, 40).pop()
	k.pop()
	o["carousel_base"] = k

	k = MeshKit.new()
	k.push(Vector3(0, 0.3, 0)).lathe([Vector2(0, 0.14), Vector2(3.4, 0.14), Vector2(3.55, 0.1), Vector2(3.6, 0.0)], 40, [SUN, CREAM]).pop()
	# Mittelsäule mit Spiegeln
	k.push(Vector3(0, 0.42, 0)).lathe([Vector2(1.15, 0), Vector2(1.15, 0.35), Vector2(0.95, 0.5), Vector2(0.95, 2.5), Vector2(1.25, 2.85)], 16, [CORAL, CREAM]).pop()
	for i in 8:
		var a := TAU * (i + 0.5) / 8
		k.push(Vector3(sin(a) * 0.96, 1.85, cos(a) * 0.96), Vector3(0, rad_to_deg(a), 0))
		k.paint(GOLD, 0.8).rbox(Vector3(0.52, 1.1, 0.1), 0.05, 1)
		k.paint(Color("c9f1ff"), 1.0, 0.35).push(Vector3(0, 0, 0.04)).rbox(Vector3(0.38, 0.94, 0.08), 0.04, 1).pop()
		k.pop()
	# Dach
	k.push(Vector3(0, 3.2, 0))
	k.lathe([Vector2(3.85, 0.0), Vector2(3.0, 0.62), Vector2(1.9, 1.15), Vector2(0.9, 1.65), Vector2(0.28, 2.3), Vector2(0.0, 2.4)], 40, [CORAL, CREAM])
	k.paint(SUN, 0.4).lathe([Vector2(0, -0.05), Vector2(3.7, -0.05), Vector2(3.86, 0.0)], 40)
	for i in 20:
		var a := TAU * (i + 0.5) / 20
		k.paint(SUN if i % 2 == 0 else SKY, 0.35).push(Vector3(cos(a) * 3.8, -0.06, sin(a) * 3.8), Vector3(0, 90 - rad_to_deg(a), 0))
		k.sph(Vector3(0.6, 0.38, 0.07), 14, 8).pop()
	_bulbs(k, 3.92, 0.08, 30, 0.085)
	k.paint(GOLD, 0.8, 0.5).push(Vector3(0, 2.75, 0)).prism(MeshKit.star(5, 0.48, 0.24), 0.2).pop()
	k.paint(GOLD, 0.8).push(Vector3(0, 2.25, 0)).ball(0.2).pop()
	k.pop()
	o["carousel_spin"] = k

	# Schnecke
	k = MeshKit.new()
	_pole(k)
	k.paint(Color("ffd08a"), 0.4)
	k.tube([Vector3(0, 0.1, -0.75), Vector3(0, 0.13, -0.4), Vector3(0, 0.16, 0.1), Vector3(0, 0.22, 0.5), Vector3(0, 0.5, 0.72), Vector3(0, 0.78, 0.76)], [0.05, 0.15, 0.2, 0.2, 0.18, 0.2], 12)
	for s: float in [-1.0, 1.0]:
		k.paint(Color("ffd08a"), 0.4).rod(Vector3(s * 0.08, 0.88, 0.76), Vector3(s * 0.16, 1.12, 0.82), 0.035)
		eye(k, Vector3(s * 0.17, 1.16, 0.83), 0.09)
	smile(k, Vector3(0, 0.72, 0.965), 0.08, 0.015, 0.03)
	k.push(Vector3(0, 0.55, -0.12), Vector3(0, 0, 90))
	k.paint(PINK, 0.5).sph(Vector3(0.44, 0.24, 0.44), 18, 10)
	k.paint(LILAC, 0.5).push(Vector3(0, 0.17, 0)).torus(0.24, 0.07, 20, 8).pop()
	k.push(Vector3(0, -0.17, 0)).torus(0.24, 0.07, 20, 8).pop()
	k.paint(SUN, 0.5).push(Vector3(0, 0.24, 0)).ball(0.1).pop()
	k.push(Vector3(0, -0.24, 0)).ball(0.1).pop()
	k.pop()
	k.paint(BLUE, 0.4).push(Vector3(0, 0.98, -0.12)).rbox(Vector3(0.36, 0.1, 0.5), 0.05).pop()
	o["carousel_snail"] = k

	# Ente
	k = MeshKit.new()
	_pole(k)
	k.paint(SUN, 0.45).push(Vector3(0, 0.55, -0.08)).sph(Vector3(0.36, 0.36, 0.58), 18, 12).pop()
	k.push(Vector3(0, 0.72, -0.62), Vector3(-38, 0, 0)).sph(Vector3(0.16, 0.1, 0.24)).pop()
	k.push(Vector3(0, 1.02, 0.5)).ball(0.29, 18).pop()
	k.push(Vector3(0, 0.8, 0.42)).ball(0.2).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(ORANGE.lerp(SUN, 0.6), 0.45).push(Vector3(s * 0.34, 0.6, -0.1), Vector3(-15, 0, 0)).sph(Vector3(0.09, 0.2, 0.34), 12, 8).pop()
		eye(k, Vector3(s * 0.13, 1.1, 0.72), 0.075)
		k.paint(ORANGE, 0.5).push(Vector3(s * 0.16, 0.14, 0.05)).sph(Vector3(0.13, 0.06, 0.2), 10, 6).pop()
		k.rod(Vector3(s * 0.16, 0.16, 0), Vector3(s * 0.14, 0.4, 0), 0.035)
	k.paint(ORANGE, 0.6).push(Vector3(0, 0.98, 0.82)).sph(Vector3(0.15, 0.06, 0.16), 12, 8).pop()
	k.paint(RED, 0.4).push(Vector3(0, 0.93, -0.1)).rbox(Vector3(0.38, 0.1, 0.46), 0.05).pop()
	o["carousel_duck"] = k

	# Häschen
	k = MeshKit.new()
	_pole(k)
	var bun := Color("f7f0ff")
	k.paint(bun, 0.3).push(Vector3(0, 0.55, -0.1)).sph(Vector3(0.3, 0.32, 0.55), 18, 12).pop()
	k.push(Vector3(0, 0.95, 0.5)).sph(Vector3(0.27, 0.25, 0.26), 18, 12).pop()
	k.push(Vector3(0, 0.62, -0.66)).ball(0.14).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(bun, 0.3).push(Vector3(s * 0.13, 1.32, 0.42), Vector3(-14, 0, -s * 12)).sph(Vector3(0.075, 0.26, 0.06), 12, 8).pop()
		k.paint(PINK, 0.3).push(Vector3(s * 0.135, 1.31, 0.46), Vector3(-14, 0, -s * 12)).sph(Vector3(0.045, 0.18, 0.04), 10, 8).pop()
		eye(k, Vector3(s * 0.11, 1.01, 0.69), 0.07)
		k.paint(PINK, 0.3).push(Vector3(s * 0.19, 0.9, 0.67)).ball(0.045, 8).pop()
		for z: float in [-0.42, 0.24]:
			k.paint(bun, 0.3).tube([Vector3(s * 0.16, 0.42, z), Vector3(s * 0.18, 0.2, z + signf(z) * 0.16), Vector3(s * 0.18, 0.12, z + signf(z) * 0.28)], [0.12, 0.08, 0.08], 8)
	k.paint(PINK, 0.5).push(Vector3(0, 0.94, 0.77)).ball(0.04, 8).pop()
	k.paint(MINT, 0.4).push(Vector3(0, 0.88, -0.12)).rbox(Vector3(0.38, 0.1, 0.46), 0.05).pop()
	o["carousel_bunny"] = k


static func _pole(k: MeshKit) -> void:
	k.paint(GOLD, 0.8).push(Vector3(0, -0.9, 0.16)).cyl(0.04, 3.2, 0.01, 8).pop()


# --- Riesenrad (Törtchenrad) ---------------------------------------------------

const FERRIS_R := 4.3
const FERRIS_Y := 5.5

static func _ferris(o: Dictionary) -> void:
	var k := MeshKit.new()
	queue(k, 5, 3, LILAC, PINK)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("8fdcf5"), 0.3).push(Vector3(0, 0.08, 0)).rbox(Vector3(9.8, 0.16, 3.8), 0.08).pop()
	k.paint(CREAM, 0.3).push(Vector3(0, 0.2, 0)).rbox(Vector3(4.6, 0.16, 3.2), 0.08).pop()
	for z: float in [-1.35, 1.35]:
		for s: float in [-1.0, 1.0]:
			k.paint(LILAC, 0.4).tube([Vector3(s * 2.6, 0.2, z * 1.05), Vector3(0, FERRIS_Y, z * 0.82)], [0.24, 0.17], 10)
			k.paint(GOLD, 0.7).push(Vector3(s * 2.6, 0.15, z * 1.05)).cyl(0.38, 0.22, 0.06, 14).pop()
		k.paint(CREAM, 0.4).rod(Vector3(-1.5, 2.45, z * 0.95), Vector3(1.5, 2.45, z * 0.95), 0.12)
		k.paint(SUN, 0.6, 0.35).push(Vector3(0, FERRIS_Y, z * 0.82 + signf(z) * 0.2)).prism(MeshKit.star(8, 0.72, 0.5), 0.16).pop()
		k.paint(CORAL, 0.6).push(Vector3(0, FERRIS_Y, z * 0.82 + signf(z) * 0.28)).ball(0.3).pop()
	k.pop()
	o["ferris_base"] = k

	k = MeshKit.new()
	for z: float in [-0.72, 0.72]:
		k.push(Vector3(0, 0, z), Vector3(90, 0, 0))
		k.torus(FERRIS_R, 0.11, 60, 8, [PINK, CREAM])
		k.paint(SUN, 0.5).torus(FERRIS_R * 0.55, 0.07, 40, 6)
		_bulbs(k, FERRIS_R, signf(z) * 0.14, 40, 0.09)
		k.pop()
		for i in 10:
			var a := TAU * i / 10
			var d := Vector3(cos(a), sin(a), 0)
			k.paint(CREAM if i % 2 else MINT, 0.4).rod(d * 0.3 + Vector3(0, 0, z), d * FERRIS_R + Vector3(0, 0, z), 0.06, 6)
	for i in 10:
		var a := TAU * i / 10
		var d := Vector3(cos(a), sin(a), 0) * FERRIS_R
		k.paint(GOLD, 0.7).rod(d + Vector3(0, 0, -0.85), d + Vector3(0, 0, 0.85), 0.07)
	k.push(Vector3(0, 0, -1.1), Vector3(90, 0, 0)).paint(LILAC, 0.5).cyl(0.34, 2.2, 0.06).pop()
	o["ferris_wheel"] = k

	# Gondel als Törtchen, Aufhängung im Ursprung
	k = MeshKit.new()
	k.push(Vector3(0, -1.75, 0))
	k.lathe([Vector2(0, 0), Vector2(0.46, 0), Vector2(0.68, 0.62), Vector2(0.6, 0.62), Vector2(0.44, 0.12), Vector2(0, 0.12)], 28, [WHITE, Color("ffd9ea")])
	k.paint(WOOD, 0.3).push(Vector3(0, 0.3, 0)).rbox(Vector3(1.0, 0.08, 0.36), 0.04).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(GOLD, 0.7).rod(Vector3(s * 0.6, 0.55, 0), Vector3(s * 0.5, 1.35, 0), 0.03, 6)
	k.paint(WHITE, 0.45)
	k.push(Vector3(0, 1.3, 0)).torus(0.42, 0.2, 24, 10).sph(Vector3(0.45, 0.14, 0.45)).pop()
	k.push(Vector3(0, 1.52, 0)).torus(0.24, 0.17, 20, 10).pop()
	k.push(Vector3(0, 1.7, 0)).sph(Vector3(0.2, 0.18, 0.2)).pop()
	k.paint(RED, 0.9).push(Vector3(0, 1.9, 0)).ball(0.12).pop()
	var sp := [SUN, SKY, LILAC, MINT, CORAL]
	for i in 14:
		var a := i * 2.4
		var r := 0.52 - (i % 3) * 0.14
		k.paint(sp[i % 5], 0.5).push(Vector3(cos(a) * r, 1.44 + (i % 3) * 0.13, sin(a) * r), Vector3(40, rad_to_deg(-a), 60)).rbox(Vector3(0.12, 0.035, 0.035), 0.017, 1).pop()
	k.pop()
	o["ferris_gondola"] = k


# --- Schaukelwal ---------------------------------------------------------------

const WHALE_Y := 6.4

static func _whale(o: Dictionary) -> void:
	var k := MeshKit.new()
	queue(k, 5, 4, TEAL, SUN)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("6fd3f2"), 0.8).push(Vector3(0, 0.07, 0)).rbox(Vector3(9.8, 0.14, 5.8), 0.07).pop()
	# Holzrahmen des Beckens und Wellen
	for z: float in [-2.8, 2.8]:
		k.paint(SUN, 0.4).push(Vector3(0, 0.16, z)).rbox(Vector3(9.8, 0.32, 0.26), 0.1).pop()
	for x: float in [-4.77, 4.77]:
		k.paint(SUN, 0.4).push(Vector3(x, 0.16, 0)).rbox(Vector3(0.26, 0.32, 5.8), 0.1).pop()
	for i in 9:
		k.paint(Color("c5f3ff"), 0.7).push(Vector3(-3.7 + (i % 3) * 3.6 + (i / 3) * 0.4, 0.15, -1.7 + (i / 3) * 1.7)).torus(0.42, 0.045, 18, 6).pop()
	for z: float in [-2.15, 2.15]:
		for s: float in [-1.0, 1.0]:
			k.paint(TEAL, 0.4).tube([Vector3(s * 3.1, 0.1, z * 1.12), Vector3(s * 0.12, WHALE_Y, z)], [0.27, 0.2], 10)
			for i in 4:
				var t := 0.16 + i * 0.2
				k.paint(BULB, 0.6, 1.0).push(Vector3(s * lerpf(3.1, 0.12, t), lerpf(0.1, WHALE_Y, t), z * lerpf(1.12, 1.0, t) + signf(z) * 0.26)).ball(0.1, 8).pop()
		k.paint(CORAL, 0.5).push(Vector3(0, WHALE_Y, z)).ball(0.42, 18).pop()
		k.paint(SUN, 0.6, 0.3).push(Vector3(0, WHALE_Y, z + signf(z) * 0.36)).prism(MeshKit.star(5, 0.42, 0.21), 0.14).pop()
	k.paint(SUN, 0.5).rod(Vector3(0, WHALE_Y, -2.15), Vector3(0, WHALE_Y, 2.15), 0.16, 12)
	k.pop()
	o["whale_base"] = k

	# Wal, Drehpunkt im Ursprung, schwingt um Z
	k = MeshKit.new()
	for z: float in [-1.45, 1.45]:
		for s: float in [-1.0, 1.0]:
			k.paint(SUN, 0.4).tube([Vector3(0, 0, z), Vector3(s * 1.7, -4.35, z * 0.86)], 0.1, 8)
	k.push(Vector3(0, -4.9, 0))
	var body := Color("4d9bf5")
	var pts := []
	var rad := []
	var rad2 := []
	for i in 17:
		var t := i / 16.0
		var x := lerpf(2.75, -2.5, t)
		pts.push_back(Vector3(x, 0.06 * x * x + maxf(0.0, -x - 1.4) * 0.45, 0))
		var r := 1.28 * pow(sin(clampf(t * 0.86 + 0.1, 0, 1) * PI), 0.55) if t < 0.96 else 0.35
		rad.push_back(maxf(0.24, r * (1.0 - maxf(0, t - 0.62) * 1.35)))
		rad2.push_back(rad[i] * 0.97)
	# oben offen: untere Halbschale + dickes Deck
	_hull(k, pts, rad, body, Color("e9f7ff"))
	k.paint(Color("2f7be0"), 0.5)
	var rim_l := []
	var rim_r := []
	for i in 17:
		rim_l.push_back(pts[i] + Vector3(0, 0.22, rad[i] * 0.99))
		rim_r.push_back(pts[i] + Vector3(0, 0.22, -rad[i] * 0.99))
	k.tube(rim_l, 0.09, 8)
	k.tube(rim_r, 0.09, 8)
	# Kopf rund schließen
	k.paint(body, 0.5).push(Vector3(2.3, 0.5, 0)).sph(Vector3(1.0, 0.95, 1.12), 22, 14).pop()
	for s: float in [-1.0, 1.0]:
		eye(k, Vector3(2.95, 0.72, s * 0.62), 0.24, Vector3(0.8, 0.1, s * 0.55))
		k.paint(PINK, 0.3).push(Vector3(2.93, 0.25, s * 0.78)).sph(Vector3(0.1, 0.13, 0.16), 10, 8).pop()
		k.paint(body, 0.5).push(Vector3(0.9, -0.35, s * 1.32), Vector3(s * 35, 0, 25)).sph(Vector3(0.62, 0.12, 0.34), 14, 8).pop()
	var m := []
	for i in 11:
		var t := i / 10.0 * 2.0 - 1.0
		m.push_back(Vector3(3.27 - t * t * 0.27, 0.22 + t * t * 0.14, t * 0.52))
	k.paint(DARK, 0.6).tube(m, 0.045, 6)
	# Fontäne
	for i in 5:
		var a := TAU * i / 5
		k.paint(Color("d8f6ff"), 0.9, 0.2).tube([Vector3(2.2, 1.4, 0), Vector3(2.2 + cos(a) * 0.15, 2.0, sin(a) * 0.15), Vector3(2.2 + cos(a) * 0.45, 2.1, sin(a) * 0.45), Vector3(2.2 + cos(a) * 0.6, 1.8, sin(a) * 0.6)], [0.06, 0.08, 0.09, 0.11], 7)
	# Schwanzflosse
	for s: float in [-1.0, 1.0]:
		k.paint(body, 0.5).push(Vector3(-3.05, 1.42, s * 0.5), Vector3(0, s * 38, 24)).sph(Vector3(0.42, 0.11, 0.66), 14, 8).pop()
	k.push(Vector3(-2.72, 1.05, 0)).sph(Vector3(0.4, 0.3, 0.26)).pop()
	# Sitzbänke
	var sc := [CORAL, SUN, MINT, PINK]
	for r in 4:
		var x := 1.15 - r * 0.92
		k.paint(sc[r], 0.4).push(Vector3(x, 0.32, 0)).rbox(Vector3(0.5, 0.16, 2.0 - r * 0.1), 0.07).pop()
		k.push(Vector3(x - 0.28, 0.62, 0)).rbox(Vector3(0.12, 0.6, 2.0 - r * 0.1), 0.05).pop()
	k.pop()
	o["whale_swing"] = k


static func _hull(k: MeshKit, pts: Array, rad: Array, c1: Color, belly: Color) -> void:
	var sides := 16
	for inner in 2:
		var first := k.v.size()
		for i in pts.size():
			for y in sides + 1:
				var a := PI + PI * y / sides
				var nn := Vector3(0, sin(a), cos(a))
				var r: float = rad[i] - inner * 0.1
				k.paint(belly if sin(a) < -0.72 and inner == 0 else (c1 if inner == 0 else WOOD), 0.45)
				var p: Vector3 = pts[i] + Vector3(0, 0.22, 0) + nn * r
				var slope := 0.0
				if i > 0 and i < pts.size() - 1:
					slope = (rad[i + 1] - rad[i - 1]) / maxf(0.1, absf(pts[i + 1].x - pts[i - 1].x))
				k._vert(p, (nn + Vector3(slope, 0, 0)) * (1.0 if inner == 0 else -1.0))
		k._grid(first, sides + 1, pts.size())
	k.paint(WOOD.lerp(CREAM, 0.3), 0.3).push(Vector3(-0.2, 0.08, 0)).rbox(Vector3(4.0, 0.08, 2.2), 0.03).pop()


# --- Hüpffrosch ----------------------------------------------------------------

const FROG_TOP := 10.4

static func _frog(o: Dictionary) -> void:
	var k := MeshKit.new()
	queue(k, 3, 4, LEAF, PINK)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("5cc8ee"), 0.85).push(Vector3(0, 0.06, 0)).rbox(Vector3(5.8, 0.12, 5.8), 0.06).pop()
	k.paint(LEAF, 0.35).push(Vector3(0, 0.1, 0)).cyl(2.5, 0.16, 0.07, 32).pop()
	k.paint(LEAF.lightened(0.25), 0.35).push(Vector3(0, 0.24, 0)).cyl(2.2, 0.06, 0.03, 32).pop()
	for i in 6:
		var a := TAU * i / 6 + 0.4
		var p := Vector3(cos(a) * 2.6, 0.16, sin(a) * 2.6)
		if absf(p.x) < 2.55 and absf(p.z) < 2.55:
			k.paint(WHITE, 0.4)
			for j in 6:
				var b := TAU * j / 6
				k.push(p + Vector3(cos(b) * 0.16, 0.12, sin(b) * 0.16)).sph(Vector3(0.13, 0.07, 0.13), 8, 6).pop()
			k.paint(SUN, 0.5).push(p + Vector3(0, 0.16, 0)).ball(0.1, 8).pop()
	# Stängel mit Blättern
	for i in 8:
		k.paint(LEAF2 if i % 2 == 0 else LEAF, 0.35).push(Vector3(0, 0.25 + i * 1.3, 0)).cyl(0.4, 1.32, 0.03, 16).pop()
		if i > 1:
			k.paint(SUN, 0.5, 0.7).push(Vector3(0, 0.25 + i * 1.3, 0)).torus(0.41, 0.05, 20, 6).pop()
	# Blume
	k.push(Vector3(0, FROG_TOP + 0.62, 0))
	k.paint(LEAF2, 0.35).push(Vector3(0, -0.45, 0)).lathe([Vector2(0.4, 0), Vector2(0.75, 0.4), Vector2(0, 0.45)], 18).pop()
	for i in 9:
		var a := TAU * i / 9
		k.paint(PINK if i % 2 == 0 else PINK.lightened(0.25), 0.4).push(Vector3(cos(a) * 1.05, 0.22, sin(a) * 1.05), Vector3(0, -rad_to_deg(a), 20)).sph(Vector3(0.78, 0.14, 0.42), 14, 8).pop()
	k.paint(SUN, 0.5, 0.5).push(Vector3(0, 0.3, 0)).sph(Vector3(0.62, 0.36, 0.62)).pop()
	k.pop()
	k.pop()
	o["frog_base"] = k

	k = MeshKit.new()
	var g := Color("6fd34a")
	k.paint(g, 0.5).torus(0.95, 0.42, 30, 14)
	k.paint(Color("e6f9b8"), 0.4).push(Vector3(0, -0.22, 0)).torus(0.95, 0.34, 30, 12).pop()
	k.paint(ORANGE, 0.4).push(Vector3(0, 0.36, 0)).lathe([Vector2(0.75, 0.05), Vector2(1.5, 0.05), Vector2(1.52, 0.0), Vector2(1.5, -0.08), Vector2(0.75, -0.08)], 30).pop()
	k.paint(LILAC, 0.4).push(Vector3(0, 0.4, 0)).lathe([Vector2(0.86, 0), Vector2(0.86, 0.6), Vector2(0.8, 0.66), Vector2(0.72, 0.6), Vector2(0.72, 0)], 26).pop()
	# Gesicht vorne
	k.push(Vector3(0, -0.05, 1.25))
	k.paint(g, 0.5).sph(Vector3(0.78, 0.5, 0.42), 20, 12)
	for s: float in [-1.0, 1.0]:
		k.paint(g, 0.5).push(Vector3(s * 0.42, 0.42, 0.05)).ball(0.27).pop()
		eye(k, Vector3(s * 0.43, 0.48, 0.2), 0.19)
		k.paint(PINK, 0.3).push(Vector3(s * 0.56, -0.02, 0.27)).sph(Vector3(0.11, 0.08, 0.05), 10, 6).pop()
		k.paint(DARK).push(Vector3(s * 0.08, 0.17, 0.4)).ball(0.022, 6).pop()
	smile(k, Vector3(0, -0.12, 0.42), 0.42, 0.028, 0.1)
	k.pop()
	# Beine
	for s: float in [-1.0, 1.0]:
		k.paint(g.darkened(0.06), 0.5).tube([Vector3(s * 1.0, -0.1, -0.5), Vector3(s * 1.55, 0.1, -0.35), Vector3(s * 1.35, -0.5, -0.2), Vector3(s * 1.55, -0.62, 0.1)], [0.3, 0.24, 0.14, 0.13], 10)
		for t: float in [-0.12, 0.0, 0.12]:
			k.paint(ORANGE, 0.5).push(Vector3(s * 1.56 + t, -0.66, 0.26)).ball(0.075, 8).pop()
		k.paint(g.darkened(0.06), 0.5).tube([Vector3(s * 0.8, -0.2, 1.1), Vector3(s * 0.95, -0.5, 1.35), Vector3(s * 0.9, -0.62, 1.5)], [0.15, 0.1, 0.1], 8)
	o["frog_car"] = k


# --- Raupenbahn ----------------------------------------------------------------

static func _coaster(o: Dictionary) -> void:
	var k := MeshKit.new()
	queue(k, 5, 3, ORANGE, LEAF)
	# Bahnsteig, Gleis läuft in X-Richtung bei z = -1.6
	k.paint(CREAM, 0.3).push(Vector3(0, 0.35, 0.05)).rbox(Vector3(9.4, 0.7, 1.7), 0.1).pop()
	k.paint(ORANGE, 0.4).push(Vector3(0, 0.72, -0.72)).rbox(Vector3(9.4, 0.08, 0.18), 0.03).pop()
	k.paint(CREAM, 0.3).push(Vector3(0, 0.35, -2.72)).rbox(Vector3(9.4, 0.7, 0.4), 0.1).pop()
	k.paint(Color("d8e8c0"), 0.2).push(Vector3(0, 0.05, -1.6)).rbox(Vector3(9.8, 0.1, 2.2), 0.05).pop()
	for i in 3:
		k.paint(ORANGE.lightened(0.2), 0.3).push(Vector3(0, 0.12 + i * 0.2, 1.22 - i * 0.16)).rbox(Vector3(1.6, 0.2, 0.3), 0.05).pop()
	for x: float in [-4.1, 0.0, 4.1]:
		k.paint(LEAF, 0.4).push(Vector3(x, 0.6, -2.72)).cyl(0.15, 2.9, 0.04, 12).pop()
		if x != 0.0:
			k.push(Vector3(x, 0.6, 0.62)).cyl(0.15, 2.9, 0.04, 12).pop()
	# Blattdach: gewölbt mit Zacken
	for i in 10:
		var x := -4.5 + i
		var first := k.v.size()
		k.paint(LEAF if i % 2 == 0 else Color("a5e36a"), 0.4)
		for layer in 2:
			first = k.v.size()
			for j in 13:
				var t := j / 12.0
				var a := PI * t
				var p := Vector3(0, 3.35 + sin(a) * 1.15 - layer * 0.1, -1.05 + cos(a) * 2.35)
				var nn := Vector3(0, sin(a) * 2.35, cos(a) * 1.15).normalized() * (1.0 if layer == 0 else -1.0)
				k._vert(p + Vector3(x - 0.5, 0, 0), nn)
				k._vert(p + Vector3(x + 0.5, 0, 0), nn)
			k._grid(first, 2, 13)
		for z: float in [-3.4, 1.3]:
			k.push(Vector3(x, 3.33, z)).sph(Vector3(0.5, 0.3, 0.07), 14, 8).pop()
	for x: float in [-5.0, 5.0]:
		var arc := []
		for j in 13:
			var a := PI * j / 12.0
			arc.push_back(Vector3(x, 3.32 + sin(a) * 1.12, -1.05 + cos(a) * 2.33))
		k.paint(SUN, 0.5).tube(arc, 0.12, 8)
		for j in range(0, 13, 2):
			k.paint(BULB, 0.6, 1.0).push(arc[j] + Vector3(signf(x) * 0.12, 0, 0)).ball(0.1, 8).pop()
	# Riesenapfel auf dem Dach
	k.push(Vector3(0, 5.15, -0.9))
	k.paint(RED, 0.8).sph(Vector3(0.95, 0.85, 0.95), 22, 14)
	k.paint(WOOD2).tube([Vector3(0, 0.7, 0), Vector3(0.05, 1.05, 0), Vector3(0.18, 1.25, 0)], 0.07, 7)
	k.paint(LEAF, 0.4).push(Vector3(0.45, 1.12, 0), Vector3(0, 0, 20)).sph(Vector3(0.36, 0.07, 0.2), 12, 6).pop()
	for s: float in [-1.0, 1.0]:
		eye(k, Vector3(s * 0.3, 0.12, 0.84), 0.17)
	smile(k, Vector3(0, -0.28, 0.9), 0.26, 0.035, 0.05)
	k.pop()
	o["coaster_station"] = k

	# Raupenkopf (fährt Richtung +Z), Ursprung auf Schienenhöhe
	var g := Color("8edb3f")
	k = MeshKit.new()
	_bogie(k)
	k.paint(ORANGE, 0.6).push(Vector3(0, 0.72, 0.25)).sph(Vector3(0.68, 0.62, 0.72), 24, 16).pop()
	k.paint(Color("ffd9a8"), 0.5).push(Vector3(0, 0.62, 0.6)).sph(Vector3(0.5, 0.42, 0.42), 18, 12).pop()
	for s: float in [-1.0, 1.0]:
		eye(k, Vector3(s * 0.26, 0.98, 0.74), 0.2)
		k.paint(PINK, 0.4).push(Vector3(s * 0.42, 0.62, 0.86)).sph(Vector3(0.1, 0.08, 0.06), 10, 6).pop()
		k.paint(DARK, 0.4).tube([Vector3(s * 0.2, 1.25, 0.2), Vector3(s * 0.3, 1.6, 0.15), Vector3(s * 0.46, 1.82, 0.3)], 0.04, 6)
		k.paint(SUN, 0.6, 0.8).push(Vector3(s * 0.48, 1.86, 0.32)).ball(0.13).pop()
	smile(k, Vector3(0, 0.56, 1.03), 0.24, 0.032, 0.07)
	k.paint(ORANGE.darkened(0.08), 0.5).push(Vector3(0, 0.45, -0.5)).rbox(Vector3(1.0, 0.5, 0.5), 0.2, 3).pop()
	o["coaster_head"] = k

	for ci in 2:
		k = MeshKit.new()
		_bogie(k)
		var c1: Color = [g, SUN][ci]
		k.paint(c1, 0.6)
		k.push(Vector3(0, 0.38, 0)).rbox(Vector3(1.18, 0.5, 1.36), 0.22, 3).pop()
		k.push(Vector3(0, 0.78, -0.5)).rbox(Vector3(1.1, 0.7, 0.3), 0.14, 3).pop()
		k.paint(c1.darkened(0.12), 0.5).push(Vector3(0, 0.66, 0.05)).rbox(Vector3(0.9, 0.12, 0.7), 0.05).pop()
		k.paint(c1, 0.6).push(Vector3(0, 0.72, 0.58)).rbox(Vector3(1.1, 0.34, 0.16), 0.07).pop()
		k.paint(DARK, 0.6).rod(Vector3(-0.44, 1.02, 0.42), Vector3(0.44, 1.02, 0.42), 0.04)
		for s: float in [-1.0, 1.0]:
			k.paint(DARK, 0.6).rod(Vector3(s * 0.44, 1.02, 0.42), Vector3(s * 0.44, 0.7, 0.5), 0.04)
			k.paint([SUN, CORAL][ci], 0.5).push(Vector3(s * 0.6, 0.42, 0.0)).sph(Vector3(0.05, 0.16, 0.16), 14, 8).pop()
			k.paint(ORANGE, 0.5)
			for z: float in [-0.4, 0.4]:
				k.push(Vector3(s * 0.6, 0.1, z)).sph(Vector3(0.1, 0.14, 0.12), 10, 8).pop()
		o["coaster_car%d" % ci] = k

	k = MeshKit.new()
	for i in 10:
		k.paint(CORAL if i % 2 == 0 else CREAM, 0.4).push(Vector3(0, i * 0.1, 0)).cyl(0.17, 0.101, 0.003, 12).pop()
	o["coaster_pillar"] = k
	k = MeshKit.new()
	k.paint(STONE, 0.2).cyl(0.38, 0.22, 0.07, 14)
	o["coaster_foot"] = k


static func _bogie(k: MeshKit) -> void:
	k.paint(DARK, 0.5).push(Vector3(0, 0.06, 0)).rbox(Vector3(0.62, 0.12, 1.1), 0.05).pop()
	for s: float in [-1.0, 1.0]:
		for z: float in [-0.4, 0.4]:
			k.push(Vector3(s * 0.38 - 0.05, 0.06, z), Vector3(0, 0, -90)).cyl(0.13, 0.1, 0.03, 10).pop()


# --- Buden ---------------------------------------------------------------------

static func _counter(k: MeshKit, c1: Color, c2: Color) -> void:
	k.paint(STONE.lerp(CREAM, 0.6), 0.2).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.05).pop()
	k.paint(c1, 0.4).push(Vector3(0, 0.45, -0.1)).rbox(Vector3(1.6, 0.8, 1.4), 0.14, 3).pop()
	for i in 4:
		k.paint(c2 if i % 2 == 0 else CREAM, 0.4).push(Vector3(-0.54 + i * 0.36, 0.45, 0.6)).rbox(Vector3(0.36, 0.7, 0.06), 0.025, 1).pop()
	k.paint(CREAM, 0.5).push(Vector3(0, 0.88, 0.32)).rbox(Vector3(1.72, 0.1, 0.85), 0.05).pop()


static func _seller(k: MeshKit, hat: Color) -> void:
	k.push(Vector3(0, 0.9, -0.3))
	k.paint(CREAM, 0.3).push(Vector3(0, 0.12, 0)).sph(Vector3(0.24, 0.32, 0.2)).pop()
	k.paint(Color("f2b48a"), 0.35).push(Vector3(0, 0.56, 0)).ball(0.24, 16).pop()
	k.paint(hat, 0.35).push(Vector3(0, 0.72, 0)).cyl(0.2, 0.16, 0.05).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(DARK, 0.8).push(Vector3(s * 0.085, 0.58, 0.215)).ball(0.035, 8).pop()
	smile(k, Vector3(0, 0.47, 0.225), 0.06, 0.012, 0.02)
	k.pop()


static func _awning(k: MeshKit, y: float, c1: Color, c2: Color) -> void:
	for x: float in [-0.76, 0.76]:
		for z: float in [-0.7, 0.66]:
			k.paint(CREAM, 0.5).push(Vector3(x, 0.8, z)).cyl(0.045, y - 0.8, 0.01, 8).pop()
	for i in 6:
		var x := -0.8 + i * 0.32
		k.paint(c1 if i % 2 == 0 else c2, 0.35)
		k.push(Vector3(x, y, 0.05), Vector3(9, 0, 0)).rbox(Vector3(0.32, 0.09, 1.8), 0.03, 1).pop()
		k.push(Vector3(x, y - 0.18, 0.95)).sph(Vector3(0.16, 0.18, 0.04), 12, 6).pop()


static func _shops(o: Dictionary) -> void:
	# Eis
	var k := MeshKit.new()
	_counter(k, PINK, MINT)
	_seller(k, PINK)
	_awning(k, 1.95, MINT, WHITE)
	k.push(Vector3(0, 2.05, 0), Vector3(0, 0, 8))
	k.paint(Color("eeb565"), 0.3).lathe([Vector2(0, 0), Vector2(0.09, 0.02), Vector2(0.44, 0.95), Vector2(0.48, 1.0), Vector2(0.44, 1.05), Vector2(0, 1.05)], 20)
	for i in 8:
		var a := TAU * i / 8
		k.paint(Color("cf8f42"), 0.3).tube([Vector3(cos(a) * 0.1, 0.05, sin(a) * 0.1), Vector3(cos(a + 0.5) * 0.28, 0.5, sin(a + 0.5) * 0.28), Vector3(cos(a + 1.0) * 0.45, 0.96, sin(a + 1.0) * 0.45)], 0.018, 5, false)
	k.paint(Color("ffb1d5"), 0.45).push(Vector3(-0.2, 1.3, 0.08)).ball(0.4, 18).pop()
	k.paint(Color("a9ecd6"), 0.45).push(Vector3(0.24, 1.32, 0.0)).ball(0.38, 18).pop()
	k.paint(Color("fff0c4"), 0.45).push(Vector3(0.0, 1.72, 0.03)).ball(0.38, 18).pop()
	k.paint(RED, 0.9).push(Vector3(0.05, 2.12, 0.05)).ball(0.13).pop()
	k.pop()
	o["shop_ice"] = k

	# Pommes
	k = MeshKit.new()
	_counter(k, SUN, RED)
	_seller(k, RED)
	_awning(k, 1.95, RED, WHITE)
	k.push(Vector3(0, 2.0, 0))
	k.paint(RED, 0.5).push(Vector3(0, 0.5, 0)).rbox(Vector3(1.1, 1.0, 0.62), 0.12, 3).pop()
	k.paint(WHITE, 0.5).push(Vector3(0, 0.5, 0.31)).prism(MeshKit.heart(0.3), 0.06).pop()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 16:
		k.paint(Color("ffd35c").lerp(Color("f2ae3c"), rng.randf()), 0.35)
		k.push(Vector3(-0.42 + (i % 6) * 0.17, 1.0 + rng.randf() * 0.35, -0.18 + (i / 6) * 0.18), Vector3(rng.randf_range(-10, 10), 0, rng.randf_range(-12, 12))).rbox(Vector3(0.14, 0.95, 0.14), 0.03, 1).pop()
	k.pop()
	o["shop_fries"] = k

	# Limo
	k = MeshKit.new()
	_counter(k, SKY, ORANGE)
	_seller(k, SKY)
	_awning(k, 1.95, ORANGE, WHITE)
	k.push(Vector3(0, 2.0, 0))
	k.lathe([Vector2(0, 0), Vector2(0.4, 0), Vector2(0.44, 0.04), Vector2(0.58, 1.2)], 24, [SKY, WHITE])
	k.paint(WHITE, 0.7).push(Vector3(0, 1.2, 0)).lathe([Vector2(0.58, 0), Vector2(0.64, 0.03), Vector2(0.64, 0.1), Vector2(0.55, 0.16), Vector2(0, 0.2)], 24).pop()
	k.paint(RED, 0.6).tube([Vector3(0.1, 1.2, 0), Vector3(0.12, 1.8, 0), Vector3(0.42, 2.05, 0)], 0.06, 8)
	k.push(Vector3(-0.52, 1.35, 0.15), Vector3(70, 20, 0))
	k.paint(ORANGE, 0.5).cyl(0.36, 0.1, 0.03, 20)
	k.paint(Color("ffd08a"), 0.5).push(Vector3(0, 0.02, 0)).cyl(0.28, 0.11, 0.02, 20).pop()
	k.pop()
	k.pop()
	o["shop_drink"] = k

	# Toilette
	k = MeshKit.new()
	k.paint(STONE.lerp(CREAM, 0.6), 0.2).push(Vector3(0, 0.05, 0)).rbox(Vector3(1.92, 0.1, 1.92), 0.05).pop()
	k.paint(Color("8fd8ff"), 0.4).push(Vector3(0, 0.95, -0.05)).rbox(Vector3(1.7, 1.8, 1.6), 0.18, 3).pop()
	for s: float in [-1.0, 1.0]:
		k.paint([PINK, BLUE][int(s > 0)], 0.4).push(Vector3(s * 0.4, 0.75, 0.76)).rbox(Vector3(0.6, 1.3, 0.08), 0.06).pop()
		k.paint(GOLD, 0.8).push(Vector3(s * 0.2, 0.72, 0.84)).ball(0.05, 8).pop()
		k.paint(WHITE, 0.5, 0.4).push(Vector3(s * 0.4, 1.1, 0.8)).prism(MeshKit.heart(0.12), 0.04).pop()
	# Klorolle auf dem Dach
	k.push(Vector3(0, 2.4, -0.55), Vector3(90, 0, 0))
	k.paint(WHITE, 0.2).lathe([Vector2(0.24, 0), Vector2(0.55, 0), Vector2(0.6, 0.05), Vector2(0.6, 1.05), Vector2(0.55, 1.1), Vector2(0.24, 1.1), Vector2(0.24, 0)], 26)
	k.paint(Color("d9a873"), 0.2).lathe([Vector2(0.25, 0.02), Vector2(0.25, 1.09)], 18)
	k.pop()
	k.paint(WHITE, 0.2).push(Vector3(0.59, 2.05, 0.0)).rbox(Vector3(0.05, 0.8, 1.0), 0.02, 1).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(DARK, 0.7).push(Vector3(s * 0.4, 2.5, 0.56)).ball(0.06, 8).pop()
	o["shop_toilet"] = k

	# Luftballons
	k = MeshKit.new()
	_counter(k, LILAC, SUN)
	_seller(k, LILAC)
	_awning(k, 1.95, LILAC, WHITE)
	var cs := [RED, SUN, SKY, LEAF, PINK, LILAC, ORANGE, MINT]
	for i in 11:
		var a := i * 2.399
		var r := 0.2 + 0.26 * sqrt(i)
		var p := Vector3(cos(a) * r, 3.55 - r * r * 0.7, sin(a) * r)
		k.paint(cs[i % 8], 0.85, 0.12).push(p).sph(Vector3(0.3, 0.36, 0.3), 16, 12).pop()
		k.push(p + Vector3(0, -0.37, 0)).lathe([Vector2(0.0, 0.05), Vector2(0.06, -0.04), Vector2(0, -0.04)], 8).pop()
		k.paint(WHITE).rod(p + Vector3(0, -0.4, 0), Vector3(0, 2.0, 0), 0.012, 4)
	o["shop_balloon"] = k


# --- Deko ----------------------------------------------------------------------

static func _tuft(k: MeshKit, p: Vector3, r: float, color: Color, segs := 14) -> void:
	k.paint(color, 0.12).push(p).sph(Vector3(r, r * 0.9, r), segs, maxi(5, segs * 2 / 3)).pop()


static func _deco(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(WOOD2, 0.15).tube([Vector3(0, 0, 0), Vector3(0, 0.5, 0), Vector3(0.04, 1.1, 0)], [0.26, 0.17, 0.14], 9)
	_tuft(k, Vector3(0, 1.7, 0), 0.85, LEAF)
	_tuft(k, Vector3(0.45, 1.45, 0.25), 0.55, LEAF.darkened(0.05))
	_tuft(k, Vector3(-0.45, 1.5, 0.1), 0.52, LEAF.lightened(0.06))
	_tuft(k, Vector3(0.05, 2.25, -0.05), 0.55, LEAF.lightened(0.12))
	for i in 7:
		var a := i * 2.4
		k.paint(RED, 0.7).push(Vector3(cos(a) * 0.76, 1.55 + (i % 3) * 0.28, sin(a) * 0.76)).ball(0.1, 8).pop()
	o["deco_tree"] = k

	k = MeshKit.new()
	k.paint(WOOD2, 0.15).cyl(0.16, 0.6, 0.03, 9)
	for i in 4:
		k.paint(LEAF2.lerp(LEAF, i * 0.18), 0.12).push(Vector3(0, 0.42 + i * 0.52, 0)).lathe([Vector2(0, 0.05), Vector2(0.82 - i * 0.17, 0), Vector2(0.86 - i * 0.17, 0.08), Vector2(0.3 - i * 0.06, 0.75), Vector2(0.0, 0.9)], 14).pop()
	k.paint(GOLD, 0.7, 0.5).push(Vector3(0, 2.98, 0)).prism(MeshKit.star(5, 0.2, 0.1), 0.09).pop()
	o["deco_pine"] = k

	k = MeshKit.new()
	k.paint(WHITE, 0.3).push(Vector3(0, 0.12, 0)).rbox(Vector3(1.8, 0.24, 1.8), 0.1).pop()
	k.paint(Color("8a5a3c"), 0.1).push(Vector3(0, 0.2, 0)).rbox(Vector3(1.56, 0.14, 1.56), 0.05).pop()
	var cs := [PINK, SUN, CORAL, LILAC, WHITE]
	for i in 13:
		var x := -0.58 + (i % 4) * 0.39 + (0.19 if (i / 4) % 2 else 0.0)
		var p := Vector3(minf(x, 0.62), 0.27, -0.56 + (i / 4) * 0.37)
		var h := 0.24 + (i * 7 % 5) * 0.05
		k.paint(LEAF2, 0.2).rod(p, p + Vector3(0, h, 0), 0.025, 5)
		k.push(p + Vector3(0.05, 0.08, 0), Vector3(0, i * 40, 30)).sph(Vector3(0.12, 0.03, 0.06), 8, 5).pop()
		for j in 5:
			var a := TAU * j / 5
			k.paint(cs[i % 5], 0.35).push(p + Vector3(cos(a) * 0.085, h + 0.02, sin(a) * 0.085)).sph(Vector3(0.075, 0.045, 0.075), 6, 3).pop()
		k.paint(ORANGE if i % 5 == 1 else SUN, 0.4).push(p + Vector3(0, h + 0.05, 0)).ball(0.055, 6).pop()
	o["deco_flowers"] = k

	# Heckenhase
	k = MeshKit.new()
	k.paint(ORANGE, 0.35).push(Vector3(0, 0, 0)).cyl(0.42, 0.4, 0.05, 18, 0.55).pop()
	_tuft(k, Vector3(0, 0.8, 0), 0.58, LEAF)
	_tuft(k, Vector3(0, 1.45, 0.08), 0.42, LEAF.lightened(0.05))
	_tuft(k, Vector3(0, 0.7, -0.55), 0.18, LEAF.lightened(0.2))
	for s: float in [-1.0, 1.0]:
		k.paint(LEAF, 0.12).push(Vector3(s * 0.2, 2.02, 0.03), Vector3(0, 0, -s * 12)).sph(Vector3(0.12, 0.38, 0.1), 10, 8).pop()
		_tuft(k, Vector3(s * 0.35, 0.95, 0.42), 0.17, LEAF.lightened(0.08), 10)
		eye(k, Vector3(s * 0.16, 1.54, 0.42), 0.085)
	k.paint(PINK, 0.4).push(Vector3(0, 1.42, 0.5)).ball(0.06, 8).pop()
	o["deco_hedge"] = k

	k = MeshKit.new()
	k.paint(TEAL, 0.5).cyl(0.24, 0.2, 0.06, 14)
	k.cyl(0.07, 2.2, 0.02, 10)
	k.tube([Vector3(0, 2.1, 0), Vector3(0, 2.45, 0.05), Vector3(0, 2.55, 0.3), Vector3(0, 2.4, 0.5)], 0.055, 7)
	k.paint(TEAL, 0.5).push(Vector3(0, 2.32, 0.5)).cyl(0.18, 0.1, 0.03, 12).pop()
	k.paint(BULB, 0.6, 1.6).push(Vector3(0, 2.15, 0.5)).ball(0.21).pop()
	k.paint(PINK, 0.4).push(Vector3(0, 1.5, 0)).torus(0.1, 0.05, 12, 6).pop()
	o["deco_lamp"] = k

	k = MeshKit.new()
	for i in 3:
		k.paint([CORAL, SUN, SKY][i], 0.4).push(Vector3(0, 0.42, 0.24 - i * 0.2)).rbox(Vector3(1.5, 0.08, 0.17), 0.04).pop()
		k.push(Vector3(0, 0.6 + i * 0.17, -0.3 - i * 0.04), Vector3(-12, 0, 0)).rbox(Vector3(1.5, 0.14, 0.08), 0.04).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(TEAL, 0.5).push(Vector3(s * 0.6, 0.2, 0.0)).rbox(Vector3(0.1, 0.4, 0.6), 0.04).pop()
		k.push(Vector3(s * 0.6, 0.68, -0.36), Vector3(-12, 0, 0)).rbox(Vector3(0.1, 0.62, 0.08), 0.03).pop()
	o["deco_bench"] = k

	# Mülleimer als Monster
	k = MeshKit.new()
	k.paint(MINT, 0.45).cyl(0.38, 0.85, 0.1, 20, 0.46)
	k.paint(DARK, 0.2).push(Vector3(0, 0.62, 0.38)).sph(Vector3(0.3, 0.16, 0.1), 14, 8).pop()
	for i in 4:
		k.paint(WHITE, 0.6).push(Vector3(-0.17 + i * 0.115, 0.72, 0.45), Vector3(0, 0, 180)).lathe([Vector2(0.05, 0), Vector2(0, 0.1)], 6).pop()
	k.paint(MINT.darkened(0.08), 0.45).push(Vector3(0, 0.83, 0)).lathe([Vector2(0.5, 0), Vector2(0.52, 0.06), Vector2(0.35, 0.22), Vector2(0, 0.28)], 20).pop()
	for s: float in [-1.0, 1.0]:
		eye(k, Vector3(s * 0.17, 1.12, 0.22), 0.14)
	o["deco_bin"] = k

	# Springbrunnen (2x2)
	k = MeshKit.new()
	k.paint(STONE, 0.35).lathe([Vector2(1.72, 0), Vector2(1.8, 0.06), Vector2(1.8, 0.46), Vector2(1.72, 0.54), Vector2(1.52, 0.54), Vector2(1.46, 0.46), Vector2(1.46, 0.2)], 36)
	k.paint(Color("5fd0f5"), 0.95, 0.25).push(Vector3(0, 0.36, 0)).lathe([Vector2(1.5, 0), Vector2(0, 0.02)], 30).pop()
	k.paint(LILAC, 0.4).push(Vector3(0, 0.2, 0)).cyl(0.26, 0.95, 0.05, 14, 0.18).pop()
	k.paint(STONE, 0.35).push(Vector3(0, 1.1, 0)).lathe([Vector2(0.15, 0), Vector2(0.72, 0.22), Vector2(0.8, 0.3), Vector2(0.72, 0.32), Vector2(0.6, 0.26), Vector2(0, 0.24)], 28).pop()
	k.paint(Color("5fd0f5"), 0.95, 0.25).push(Vector3(0, 1.38, 0)).lathe([Vector2(0.7, 0), Vector2(0, 0.02)], 24).pop()
	k.paint(LILAC, 0.4).push(Vector3(0, 1.3, 0)).cyl(0.13, 0.45, 0.04, 12).pop()
	# Goldfisch oben
	k.push(Vector3(0, 2.05, 0), Vector3(-55, 0, 0))
	k.paint(ORANGE, 0.7).sph(Vector3(0.24, 0.27, 0.42), 16, 10)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.12, 0, -0.5), Vector3(0, s * 25, 0)).sph(Vector3(0.12, 0.07, 0.22), 10, 6).pop()
		eye(k, Vector3(s * 0.15, 0.12, 0.27), 0.08, Vector3(s * 0.5, 0.2, 0.8))
	k.pop()
	o["deco_fountain"] = k

	# Riesenpilz
	k = MeshKit.new()
	k.paint(CREAM, 0.25).lathe([Vector2(0.42, 0), Vector2(0.34, 0.3), Vector2(0.28, 0.9), Vector2(0.34, 1.25)], 16)
	k.paint(RED, 0.55).push(Vector3(0, 1.15, 0)).lathe([Vector2(0.3, 0.02), Vector2(0.95, 0.0), Vector2(1.02, 0.08), Vector2(0.95, 0.36), Vector2(0.66, 0.68), Vector2(0.3, 0.84), Vector2(0, 0.88)], 26).pop()
	for i in 9:
		var a := i * 2.4
		var r := 0.25 + (i % 3) * 0.28
		k.paint(WHITE, 0.4).push(Vector3(cos(a) * r, 1.15 + 0.88 - r * r * 0.62, sin(a) * r)).sph(Vector3(0.14, 0.07, 0.14), 10, 6).pop()
	for s: float in [-1.0, 1.0]:
		eye(k, Vector3(s * 0.12, 0.78, 0.26), 0.075)
	smile(k, Vector3(0, 0.6, 0.3), 0.08, 0.014, 0.02)
	o["deco_mushroom"] = k

	# Wimpelfahne
	k = MeshKit.new()
	for i in 6:
		k.paint(CORAL if i % 2 == 0 else WHITE, 0.5).push(Vector3(0, i * 0.55, 0)).cyl(0.07, 0.56, 0.005, 10).pop()
	k.paint(GOLD, 0.8).push(Vector3(0, 3.35, 0)).ball(0.13).pop()
	var tri := PackedVector2Array([Vector2(0.05, 3.2), Vector2(1.15, 2.85), Vector2(0.05, 2.5)])
	k.paint(SKY, 0.4).prism(tri, 0.05)
	k.paint(SUN, 0.5, 0.3).push(Vector3(0.4, 2.85, 0)).prism(MeshKit.star(5, 0.17, 0.08), 0.09).pop()
	o["deco_flag"] = k


# --- Welt ----------------------------------------------------------------------

static func _world(o: Dictionary) -> void:
	# Leichte Bäume für draußen
	var k0 := MeshKit.new()
	k0.paint(WOOD2, 0.15).tube([Vector3(0, 0, 0), Vector3(0.04, 1.1, 0)], [0.24, 0.14], 6, false)
	_tuft(k0, Vector3(0, 1.7, 0), 0.9, LEAF, 9)
	_tuft(k0, Vector3(0.45, 1.45, 0.25), 0.55, LEAF.darkened(0.05), 7)
	_tuft(k0, Vector3(-0.1, 2.3, -0.05), 0.6, LEAF.lightened(0.12), 8)
	o["world_tree"] = k0
	k0 = MeshKit.new()
	k0.paint(WOOD2, 0.15).cyl(0.16, 0.6, 0.03, 6)
	for i in 4:
		k0.paint(LEAF2.lerp(LEAF, i * 0.18), 0.12).push(Vector3(0, 0.42 + i * 0.52, 0)).lathe([Vector2(0.82 - i * 0.17, 0), Vector2(0.86 - i * 0.17, 0.08), Vector2(0.3 - i * 0.06, 0.75), Vector2(0.0, 0.9)], 9).pop()
	o["world_pine"] = k0
	# Zaunfeld (2 m)
	var k := MeshKit.new()
	for y: float in [0.3, 0.62]:
		k.paint(CREAM, 0.3).push(Vector3(0, y, 0)).rbox(Vector3(2.0, 0.09, 0.06), 0.001, 1).pop()
	for i in 4:
		var x := -0.75 + i * 0.5
		var plank := PackedVector2Array([Vector2(-0.12, 0), Vector2(-0.12, 0.84), Vector2(-0.085, 0.93), Vector2(0, 0.97), Vector2(0.085, 0.93), Vector2(0.12, 0.84), Vector2(0.12, 0)])
		k.paint([CREAM, Color("ffe1a6")][i % 2], 0.3).push(Vector3(x, 0.0, 0.03)).prism(plank, 0.07).pop()
	o["world_fence"] = k

	# Eingangstor
	k = MeshKit.new()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 3.2, 0, 0))
		k.paint(STONE, 0.2).cyl(1.05, 0.3, 0.08, 24)
		k.lathe([Vector2(0.85, 0.25), Vector2(0.85, 4.2), Vector2(1.0, 4.35), Vector2(1.0, 4.6), Vector2(0.9, 4.7)], 24, [SKY, CREAM])
		k.push(Vector3(0, 4.65, 0)).lathe([Vector2(1.15, 0), Vector2(0.75, 0.75), Vector2(0.32, 1.7), Vector2(0, 2.4)], 24, [CORAL, SUN]).pop()
		k.paint(GOLD, 0.8, 0.5).push(Vector3(0, 7.25, 0)).prism(MeshKit.star(5, 0.38, 0.18), 0.16).pop()
		_bulbs(k, 1.12, 4.62, 12, 0.09)
		k.paint(Color("c9f1ff"), 0.9, 0.8).push(Vector3(0, 2.9, 0.82)).sph(Vector3(0.32, 0.46, 0.1), 16, 10).pop()
		k.paint(GOLD, 0.7).push(Vector3(0, 2.9, 0.82), Vector3(90, 0, 0), Vector3(0.72, 1, 1)).torus(0.46, 0.06, 22, 6).pop()
		k.pop()
	var arch := []
	for i in 17:
		var a := PI * i / 16.0
		arch.push_back(Vector3(-cos(a) * 2.5, 3.5 + sin(a) * 1.6, 0))
	k.paint(CORAL, 0.45).tube(arch, 0.34, 12)
	for i in range(1, 16):
		k.paint([BULB, Color("ffb3d4"), Color("b5ecff")][i % 3], 0.6, 1.0).push(arch[i] + Vector3(0, 0, 0.35)).ball(0.12, 10).pop()
	k.paint(CREAM, 0.4, 0.15).push(Vector3(0, 6.05, 0.05)).rbox(Vector3(6.2, 1.35, 0.3), 0.3, 3).pop()
	k.paint(CORAL, 0.4).push(Vector3(0, 6.05, 0)).rbox(Vector3(6.55, 1.7, 0.28), 0.4, 3).pop()
	o["world_gate"] = k

	# Steg
	k = MeshKit.new()
	for i in 32:
		k.paint(WOOD.lerp(CREAM, 0.15 + (i * 5 % 4) * 0.08), 0.15).push(Vector3(0, 0.32, -7.75 + i * 0.5)).rbox(Vector3(4.6, 0.14, 0.44), 0.05, 1).pop()
	for i in 5:
		for s: float in [-1.0, 1.0]:
			var z := -7.3 + i * 3.6
			k.paint(WOOD2, 0.15).push(Vector3(s * 2.25, -2.5, z)).cyl(0.18, 3.8, 0.06, 10).pop()
			k.paint(WHITE, 0.3).push(Vector3(s * 2.25, 1.0, z)).torus(0.18, 0.05, 12, 6).pop()
			if i > 0:
				_rope(k, Vector3(s * 2.25, 1.05, z), Vector3(s * 2.25, 1.05, z - 3.6), CREAM)
	o["world_pier"] = k

	# Fähre, Bug zeigt nach +X
	k = MeshKit.new()
	var first := k.v.size()
	var prof := [Vector2(0.0, -0.5), Vector2(1.25, -0.45), Vector2(1.75, 0.3), Vector2(1.9, 1.15)]
	for j in prof.size():
		for i in 33:
			var a := TAU * i / 32.0
			var cx := cos(a)
			var ex: float = signf(cx) * pow(absf(cx), 0.8) * (2.2 * prof[j].x + (0.6 if cx > 0 else 0.0) * prof[j].x)
			var p := Vector3(ex, prof[j].y + (0.35 if j == 3 and cx > 0.6 else 0.0) * (cx - 0.6) * 2.0, sin(a) * prof[j].x)
			k.paint(RED if j < 2 else WHITE, 0.5)
			k._vert(p, Vector3(cx * 0.6, -0.35 if j < 2 else 0.05, sin(a)))
	k._grid(first, 33, prof.size())
	k.paint(WOOD.lerp(CREAM, 0.3), 0.2).push(Vector3(0.2, 0.95, 0), Vector3.ZERO, Vector3(2.35, 1, 1)).cyl(1.78, 0.12, 0.02, 30).pop()
	k.paint(WHITE, 0.4).push(Vector3(-0.9, 1.75, 0)).rbox(Vector3(3.6, 1.5, 2.2), 0.3, 3).pop()
	k.paint(SKY, 0.4).push(Vector3(-0.9, 2.55, 0)).rbox(Vector3(4.0, 0.2, 2.6), 0.09).pop()
	k.paint(WHITE, 0.4).push(Vector3(-0.2, 3.1, 0)).rbox(Vector3(1.5, 1.0, 1.6), 0.25, 3).pop()
	k.paint(CORAL, 0.4).push(Vector3(-0.2, 3.65, 0)).rbox(Vector3(1.8, 0.18, 1.9), 0.08).pop()
	k.paint(CORAL, 0.5).push(Vector3(-1.9, 2.6, 0)).cyl(0.4, 1.5, 0.06, 18).pop()
	k.paint(WHITE, 0.5).push(Vector3(-1.9, 3.5, 0)).cyl(0.41, 0.3, 0.02, 18).pop()
	for i in 4:
		for s: float in [-1.0, 1.0]:
			k.paint(GOLD, 0.7).push(Vector3(-2.2 + i * 0.85, 1.85, s * 1.09), Vector3(90, 0, 0)).torus(0.26, 0.05, 16, 6).pop()
			k.paint(Color("a9e6ff"), 1.0, 0.7).push(Vector3(-2.2 + i * 0.85, 1.85, s * 1.08)).sph(Vector3(0.24, 0.24, 0.04), 12, 6).pop()
	for s: float in [-1.0, 1.0]:
		eye(k, Vector3(4.35, 0.78, s * 1.0), 0.36, Vector3(0.75, 0.1, s * 0.6))
	o["world_ferry"] = k

	# Wolke
	k = MeshKit.new()
	for b: Array in [[0, 0, 0, 2.2], [2.1, -0.3, 0.3, 1.6], [-2.2, -0.4, -0.2, 1.7], [0.9, 0.9, -0.4, 1.5], [-1.0, 0.8, 0.4, 1.4], [3.4, -0.7, 0, 1.0], [-3.6, -0.8, 0.2, 1.0]]:
		k.paint(WHITE, 0.0, 0.0).push(Vector3(b[0], b[1], b[2])).sph(Vector3(b[3], b[3] * 0.75, b[3]), 16, 10).pop()
	o["world_cloud"] = k

	# Heißluftballon
	k = MeshKit.new()
	k.push(Vector3(0, 2.2, 0)).lathe([Vector2(0.45, 0), Vector2(0.85, 0.45), Vector2(1.3, 1.0), Vector2(1.72, 1.65), Vector2(1.98, 2.3), Vector2(2.1, 3.0), Vector2(2.02, 3.65), Vector2(1.75, 4.25), Vector2(1.32, 4.75), Vector2(0.72, 5.1), Vector2(0, 5.2)], 32, [CORAL, SUN]).pop()
	k.paint(WOOD, 0.2).cyl(0.5, 0.75, 0.08, 14, 0.6)
	for i in 4:
		var a := TAU * i / 4 + 0.78
		k.paint(CREAM).rod(Vector3(cos(a) * 0.5, 0.7, sin(a) * 0.5), Vector3(cos(a) * 0.45, 2.25, sin(a) * 0.45), 0.025, 5)
	o["world_airballoon"] = k

	k = MeshKit.new()
	k.paint(STONE.darkened(0.12), 0.15)
	k.push(Vector3(0, 0.25, 0), Vector3(8, 20, 5)).rbox(Vector3(1.3, 0.9, 1.0), 0.32, 3).pop()
	k.push(Vector3(0.8, 0.12, 0.35), Vector3(0, 50, 12)).rbox(Vector3(0.7, 0.55, 0.6), 0.2, 3).pop()
	o["world_rock"] = k

	# Müll: Becher und Regenbogenfleck
	k = MeshKit.new()
	k.push(Vector3(0, 0.09, 0), Vector3(0, 0, 80)).lathe([Vector2(0, 0), Vector2(0.07, 0), Vector2(0.1, 0.26), Vector2(0.09, 0.26), Vector2(0.06, 0.03)], 12, [RED, WHITE]).pop()
	k.paint(CREAM, 0.1).push(Vector3(-0.22, 0.05, 0.12), Vector3(10, 30, 15)).rbox(Vector3(0.24, 0.05, 0.2), 0.02, 1).pop()
	o["litter_cup"] = k
	k = MeshKit.new()
	var rb := [RED, ORANGE, SUN, LEAF, SKY, LILAC]
	for i in 6:
		k.paint(rb[i], 0.8).push(Vector3(0, 0.02 + i * 0.012, 0)).lathe([Vector2(0.5 - i * 0.08, 0), Vector2(0.44 - i * 0.08, 0.022), Vector2(0, 0.026)], 18).pop()
	for i in 4:
		k.paint(rb[i], 0.8).push(Vector3(cos(i * 1.9) * 0.56, 0.02, sin(i * 1.9) * 0.56)).sph(Vector3(0.09, 0.03, 0.09), 8, 5).pop()
	o["litter_rainbow"] = k


# --- Figuren -------------------------------------------------------------------
# part.x: 0 Rumpf, 1/2 Beine, 3/4 Arme, 5 Kopf   part.y: 0 Shirt, 1 Haut, 2 Hose, 3 dunkel, 4 weiß, 5 rosa, 6 Vertexfarbe

static func _body(k: MeshKit, mascot := false) -> void:
	for s in 2:
		var x := -0.105 + s * 0.21
		k.part = Vector2(1 + s, 2)
		k.push(Vector3(x, 0, 0)).tube([Vector3(0, 0.34, 0), Vector3(0, 0.1, 0)], [0.1, 0.085], 7, false).pop()
		k.part = Vector2(1 + s, 4)
		k.push(Vector3(x, 0.055, 0.035)).sph(Vector3(0.088, 0.062, 0.13), 8, 5).pop()
	k.part = Vector2(0, 0)
	k.push(Vector3(0, 0.47, 0)).sph(Vector3(0.215, 0.215, 0.175), 12, 8).pop()
	k.part = Vector2(0, 2)
	k.push(Vector3(0, 0.345, 0)).sph(Vector3(0.2, 0.115, 0.168), 10, 5).pop()
	for s in 2:
		var sg := -1.0 + s * 2.0
		k.part = Vector2(3 + s, 0)
		k.tube([Vector3(sg * 0.17, 0.56, 0), Vector3(sg * 0.255, 0.45, 0.0)], [0.075, 0.062], 6, false)
		k.part = Vector2(3 + s, 1 if not mascot else 0)
		k.tube([Vector3(sg * 0.255, 0.45, 0), Vector3(sg * 0.29, 0.35, 0.02)], [0.052, 0.06], 6)
	k.part = Vector2(5, 1 if not mascot else 0)
	k.push(Vector3(0, 0.82, 0)).sph(Vector3(0.235, 0.225, 0.22), 14, 10).pop()
	if not mascot:
		k.push(Vector3(0, 0.79, 0.215)).ball(0.035, 6).pop()
		for s: float in [-1.0, 1.0]:
			k.push(Vector3(s * 0.23, 0.81, 0)).ball(0.045, 6).pop()
	for s: float in [-1.0, 1.0]:
		k.part = Vector2(5, 3)
		k.push(Vector3(s * 0.085, 0.845, 0.2)).sph(Vector3(0.032, 0.045, 0.02), 7, 5).pop()
		k.part = Vector2(5, 4)
		k.push(Vector3(s * 0.085 + 0.01, 0.862, 0.217)).ball(0.011, 4).pop()
		k.part = Vector2(5, 5)
		k.push(Vector3(s * 0.145, 0.775, 0.17)).sph(Vector3(0.035, 0.022, 0.015), 6, 4).pop()
	k.part = Vector2(5, 3)
	var pts := []
	for i in 5:
		var t := i / 4.0 * 2.0 - 1.0
		pts.push_back(Vector3(t * 0.055, 0.735 + t * t * 0.025, 0.205 - t * t * 0.01))
	k.tube(pts, 0.009, 4, false)


static func _people(o: Dictionary) -> void:
	var k := MeshKit.new()
	_body(k)
	o["guest_body"] = k
	# Einfache Form, die nur den Schatten wirft
	k = MeshKit.new()
	k.push(Vector3(0, 0.42, 0)).sph(Vector3(0.22, 0.36, 0.17), 7, 4).pop()
	k.push(Vector3(0, 0.84, 0)).sph(Vector3(0.24, 0.24, 0.22), 7, 4).pop()
	for s: float in [-0.1, 0.1]:
		k.push(Vector3(s, 0.17, 0)).sph(Vector3(0.09, 0.2, 0.1), 5, 3).pop()
	o["guest_shadow"] = k
	# Haare (Instanzfarbe) – vier Frisuren
	for h in 4:
		k = MeshKit.new()
		k.part = Vector2(5, 0)
		k.push(Vector3(0, 0.875, -0.035)).sph(Vector3(0.25, 0.2, 0.225), 12, 7).pop()
		match h:
			0:
				for i in 5:
					k.push(Vector3(-0.14 + i * 0.07, 0.98, 0.13 - absf(i - 2) * 0.02), Vector3(30, 0, 0)).ball(0.065, 8).pop()
			1:
				k.push(Vector3(0, 0.78, -0.09)).sph(Vector3(0.265, 0.24, 0.18), 10, 7).pop()
				k.push(Vector3(0.05, 0.99, 0.12)).sph(Vector3(0.17, 0.06, 0.08), 10, 7).pop()
			2:
				for s: float in [-1.0, 1.0]:
					k.push(Vector3(s * 0.28, 0.9, -0.05)).ball(0.105, 12).pop()
					k.push(Vector3(s * 0.31, 0.76, -0.05)).sph(Vector3(0.07, 0.1, 0.07), 10, 8).pop()
				k.push(Vector3(0, 0.985, 0.12)).sph(Vector3(0.17, 0.055, 0.075), 10, 7).pop()
			3:
				k.push(Vector3(0, 0.93, 0.0)).sph(Vector3(0.255, 0.165, 0.245), 12, 6).pop()
				k.push(Vector3(0, 0.915, 0.24), Vector3(10, 0, 0)).sph(Vector3(0.17, 0.025, 0.14), 14, 6).pop()
				k.push(Vector3(0, 1.1, 0)).ball(0.035, 8).pop()
		o["guest_hair%d" % h] = k
	# Luftballon zum Festhalten
	k = MeshKit.new()
	k.part = Vector2(4, 0)
	k.push(Vector3(0.34, 1.75, 0.02)).sph(Vector3(0.2, 0.24, 0.2), 14, 10).pop()
	k.part = Vector2(4, 4)
	k.rod(Vector3(0.29, 0.38, 0.02), Vector3(0.34, 1.52, 0.02), 0.008, 4)
	o["guest_balloon"] = k

	# Putzi
	k = MeshKit.new()
	_body(k)
	k.part = Vector2(5, 6)
	k.paint(MINT).push(Vector3(0, 0.95, 0)).sph(Vector3(0.25, 0.14, 0.24), 16, 8).pop()
	k.push(Vector3(0, 0.93, 0.22), Vector3(10, 0, 0)).sph(Vector3(0.17, 0.025, 0.13), 12, 6).pop()
	k.part = Vector2(4, 6)
	k.paint(WOOD).rod(Vector3(0.3, 0.95, 0.2), Vector3(0.3, 0.12, 0.28), 0.02, 6)
	k.paint(SUN).push(Vector3(0.3, 0.07, 0.29)).rbox(Vector3(0.28, 0.16, 0.1), 0.03, 1).pop()
	k.part = Vector2(0, 6)
	k.paint(WHITE).push(Vector3(0, 0.45, 0.1)).sph(Vector3(0.15, 0.17, 0.1), 12, 8).pop()
	o["staff_cleaner"] = k
	# Schraubi
	k = MeshKit.new()
	_body(k)
	k.part = Vector2(5, 6)
	k.paint(SUN, 0.6).push(Vector3(0, 0.91, 0)).lathe([Vector2(0.32, 0), Vector2(0.31, 0.03), Vector2(0.25, 0.04), Vector2(0.21, 0.15), Vector2(0, 0.21)], 18).pop()
	k.part = Vector2(4, 6)
	k.paint(Color("8d97b8"), 0.8).rod(Vector3(0.3, 0.33, 0.0), Vector3(0.3, 0.38, 0.38), 0.03, 6)
	k.push(Vector3(0.3, 0.39, 0.43), Vector3(90, 0, 0)).torus(0.06, 0.028, 10, 6).pop()
	k.part = Vector2(3, 6)
	k.paint(RED, 0.5).push(Vector3(-0.31, 0.22, 0)).rbox(Vector3(0.14, 0.16, 0.32), 0.03, 1).pop()
	o["staff_mechanic"] = k
	# Flausch, das Maskottchen (Bär im Party-Look)
	k = MeshKit.new()
	_body(k, true)
	k.part = Vector2(5, 0)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.18, 1.02, -0.02)).ball(0.085, 10).pop()
	k.part = Vector2(5, 4)
	k.push(Vector3(0, 0.765, 0.17)).sph(Vector3(0.1, 0.075, 0.08), 12, 8).pop()
	k.part = Vector2(5, 3)
	k.push(Vector3(0, 0.8, 0.245)).sph(Vector3(0.035, 0.025, 0.02), 8, 6).pop()
	k.part = Vector2(0, 4)
	k.push(Vector3(0, 0.46, 0.07)).sph(Vector3(0.155, 0.16, 0.12), 12, 8).pop()
	k.part = Vector2(5, 6)
	k.push(Vector3(0, 1.03, 0)).lathe([Vector2(0.1, 0), Vector2(0.05, 0.16), Vector2(0, 0.3)], 12, [LILAC, SUN]).pop()
	k.paint(RED).push(Vector3(0, 1.34, 0)).ball(0.04, 8).pop()
	o["staff_mascot"] = k

	# Bommel, das Helferwesen (auch als Bild im HUD)
	k = MeshKit.new()
	var f := Color("ff8a4c")
	k.paint(f, 0.3).push(Vector3(0, 0.6, 0)).sph(Vector3(0.56, 0.54, 0.5), 26, 18).pop()
	for i in 60:
		var y := 1.0 - (i + 0.5) / 30.0
		var a := i * 2.399
		var r := sqrt(maxf(0, 1.0 - y * y))
		var d := Vector3(cos(a) * r, y, sin(a) * r)
		if d.z < 0.55:
			k.paint(f.lightened(0.05 * (i % 3)), 0.2).push(Vector3(0, 0.6, 0) + d * Vector3(0.52, 0.5, 0.46)).ball(0.12, 8).pop()
	k.paint(Color("ffe2c2"), 0.35).push(Vector3(0, 0.55, 0.2)).sph(Vector3(0.4, 0.38, 0.34), 20, 14).pop()
	for s: float in [-1.0, 1.0]:
		eye(k, Vector3(s * 0.17, 0.72, 0.47), 0.14)
		k.paint(PINK, 0.4).push(Vector3(s * 0.31, 0.52, 0.44)).sph(Vector3(0.07, 0.05, 0.04), 10, 6).pop()
		k.paint(f.darkened(0.08), 0.3).push(Vector3(s * 0.2, 0.07, 0.12)).sph(Vector3(0.15, 0.09, 0.2), 12, 8).pop()
		k.tube([Vector3(s * 0.5, 0.6, 0.1), Vector3(s * 0.7, 0.7 + s * 0.12, 0.2), Vector3(s * 0.74, 0.82 + s * 0.22, 0.24)], [0.09, 0.08, 0.1], 9)
	smile(k, Vector3(0, 0.47, 0.55), 0.13, 0.022, 0.04)
	k.push(Vector3(0, 1.1, 0), Vector3(0, 0, -8)).lathe([Vector2(0.24, 0), Vector2(0.12, 0.35), Vector2(0, 0.7)], 16, [SKY, SUN]).pop()
	k.paint(RED, 0.4).push(Vector3(0.1, 1.78, 0)).ball(0.09).pop()
	o["bommel"] = k
