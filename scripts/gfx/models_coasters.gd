class_name ModelsCoasters
extends RefCounted
## Bahnhöfe und Wagen der Achterbahnen aus CoasterTypes: je Bahn <id>_station, <id>_head (nicht jede), <id>_car0, <id>_car1, dazu _top und _wing.
## Wagen: Ursprung auf Schienenhöhe, vorne ist +Z.

const M := preload("res://scripts/gfx/models.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const SK := preload("res://scripts/gfx/spuk_kit.gd")
const XK := preload("res://scripts/gfx/xmas_kit.gd")
const GOLD := Color("ffd23c")
const PINKY := Color("ff9fb8")


static func add(o: Dictionary) -> void:
	var me := ModelsCoasters.new()
	for id: String in CoasterTypes.T:
		var k := MeshKit.new()
		_station(k, id)
		o[id + "_station"] = k
		me.call("_" + id, o)
		_grow(o, id)


static func _new(o: Dictionary, n: String) -> MeshKit:
	var k := MeshKit.new()
	o[n] = k
	return k


# --- Bahnhof ---------------------------------------------------------------------------------------

static func _station(k: MeshKit, id: String) -> void:
	var t: Dictionary = CoasterTypes.T[id]
	var c: Array = t.roof
	var hang: bool = t.has("drop")
	var y := 4.75 if hang else 3.3
	M.queue(k, 5, 3, c[0], c[4])
	ModelsTrack._platform(k, c[3], c[4], (c[3] as Color).darkened(0.12))
	if not hang:
		k.paint(c[3], 0.3).push(Vector3(0, 0.35, -2.72)).rbox(Vector3(9.4, 0.7, 0.4), 0.1).pop()
	for x: float in [-4.2, 0.0, 4.2]:
		k.paint(c[2], 0.35).push(Vector3(x, 0.1, -2.85)).cyl(0.15, y, 0.04, 12).pop()
		k.paint(c[4], 0.4).push(Vector3(x, 0.5, -2.85)).cyl(0.19, 0.16, 0.04, 12).pop()
		if x != 0.0:
			k.paint(c[2], 0.35).push(Vector3(x, 0.6, 0.62)).cyl(0.15, y - 0.5, 0.04, 12).pop()
			k.paint(c[4], 0.4).push(Vector3(x, y - 0.25, 0.62)).cyl(0.2, 0.16, 0.04, 12).pop()
	if hang:                      # Tragbalken für die Schiene
		for x: float in [-4.2, 0.0, 4.2]:
			k.paint(c[4], 0.4).push(Vector3(x, float(t.y) + 0.5, -2.2)).rbox(Vector3(0.2, 0.2, 1.5), 0.05, 1).pop()
			k.push(Vector3(x, float(t.y) + 0.25, -1.6)).rbox(Vector3(0.16, 0.5, 0.16), 0.04, 1).pop()
	k.push(Vector3(0, y, -1.1))
	match str(t.land):
		"home": _gable(k, c[0], c[1])
		"desert": _tentroof(k, c[0], c[1])
		"snow": _gable(k, c[0], c[1], true)
		"jungle": _thatch(k, c[0], c[1])
		"cloud": _cloudroof(k, c[0], c[1])
		"deep": _shellroof(k, c[0], c[1])
		"dino": _boneroof(k, c[0], c[1], c[2])
		"spuk": _crookroof(k, c[0], c[1], c[2])
		"xmas": _gingerroof(k, c[0], c[1])
	k.pop()
	# große Figur auf dem Dach
	k.push(Vector3(0, y + {"home": 1.55, "desert": 1.5, "snow": 1.6, "jungle": 1.35, "cloud": 0.95, "deep": 1.3, "dino": 1.05, "spuk": 1.55, "xmas": 1.60}[t.land], -0.9), Vector3.ZERO, Vector3.ONE * 1.25)
	ModelsCoasters.new().call("_top_" + id, k)
	k.pop()


static func _gable(k: MeshKit, c1: Color, c2: Color, snow := false) -> void:
	for s: float in [-1.0, 1.0]:
		for i in 10:
			k.paint(c1 if i % 2 == 0 else c2, 0.3).push(Vector3(-4.5 + i, 0.72, s * 1.08), Vector3(s * 34, 0, 0)).rbox(Vector3(0.99, 0.12, 2.7), 0.04, 1).pop()
			if snow:
				k.paint(Color.WHITE, 0.12).push(Vector3(-4.5 + i, 0.84 + 0.03 * sin(i * 2.1), s * 1.02), Vector3(s * 34, 0, 0)).rbox(Vector3(1.02, 0.2, 2.2 + 0.25 * sin(i * 1.7)), 0.1, 2).pop()
	for x: float in [-4.9, 4.9]:
		k.paint(c2 if not snow else M.WOOD, 0.3).push(Vector3(x, 0.05, 0), Vector3(0, 90, 0)).prism(PackedVector2Array([Vector2(-1.9, 0), Vector2(1.9, 0), Vector2(0, 1.3)]), 0.12).pop()
	k.paint(c1.darkened(0.1), 0.3).push(Vector3(0, 1.5, 0)).rbox(Vector3(10.1, 0.2, 0.24), 0.08, 2).pop()
	for i in 10:
		k.paint(M.BULB, 0.6, 1.0).push(Vector3(-4.5 + i, -0.1, 2.24)).ball(0.075, 8).pop()


static func _tentroof(k: MeshKit, c1: Color, c2: Color) -> void:
	for x: float in [-3.3, 0.0, 3.3]:
		G._tent(k, Vector3(x, -0.1, 0), 2.15, 1.7 if x == 0.0 else 1.35, c1, c2, 14, 0.4)
		k.paint(GOLD, 0.8).push(Vector3(x, 1.75 if x == 0.0 else 1.4, 0)).ball(0.13, 10).pop()
	for i in 10:
		k.paint(GOLD, 0.6).push(Vector3(-4.5 + i, -0.22, 2.0)).sph(Vector3(0.12, 0.2, 0.05), 10, 6).pop()


static func _thatch(k: MeshKit, c1: Color, c2: Color) -> void:
	for s: float in [-1.0, 1.0]:
		for i in 19:
			for r in 2:
				k.paint([c1, c2, c1.darkened(0.08)][(i + r) % 3], 0.2).push(Vector3(-4.7 + i * 0.52, 0.95 - r * 0.55, s * (0.55 + r * 0.95)), Vector3(s * 32, 0, sin(i * 3.1) * 5)).sph(Vector3(0.36, 0.09, 1.05), 10, 6).pop()
	for i in 6:
		k.paint(Color("8a5a34"), 0.3).push(Vector3(-4.2 + i * 1.68, 1.28, 0), Vector3(0, 0, 90)).push(Vector3(0, -0.8, 0)).cyl(0.16, 1.6, 0.04, 10).pop().pop()


static func _cloudroof(k: MeshKit, c1: Color, c2: Color) -> void:
	k.paint(c1, 0.4).push(Vector3(0, 0.02, 0)).rbox(Vector3(9.9, 0.2, 4.2), 0.08, 2).pop()
	k.paint(c2, 0.5).push(Vector3(0, 0.02, 2.12)).rbox(Vector3(9.9, 0.26, 0.1), 0.04, 1).pop()
	for i in 15:
		var x := -4.5 + i * 0.64
		k.paint(Color("ffffff") if i % 3 != 1 else Color("f1ecff"), 0.1).push(Vector3(x, 0.32 + 0.16 * absf(sin(i * 1.9)), sin(i * 2.3) * 0.8)).sph(Vector3(0.85, 0.52 + 0.12 * sin(i * 1.3), 1.0), 14, 10).pop()


static func _shellroof(k: MeshKit, c1: Color, c2: Color) -> void:
	for i in 13:
		var x := -4.5 + i * 0.75
		var arc := []
		for j in 9:
			var a := PI * j / 8.0
			arc.push_back(Vector3(x, sin(a) * 1.2 - 0.05, cos(a) * 2.25))
		k.paint(c1 if i % 2 == 0 else c2, 0.5).tube(arc, 0.42, 8)
	for x: float in [-4.95, 4.95]:
		k.paint(Color("fffaf0"), 0.9, 0.1).push(Vector3(x, 0.55, 0)).ball(0.42, 14).pop()


static func _boneroof(k: MeshKit, c1: Color, c2: Color, c3: Color) -> void:
	for i in 11:
		k.paint([c1, c2, c1.darkened(0.08)][i % 3], 0.12).push(Vector3(-4.6 + i * 0.92, 0.2 + 0.05 * sin(i * 2.0), 0), Vector3(sin(i * 1.3) * 3, 0, 0)).rbox(Vector3(0.96, 0.26, 4.4 + 0.3 * sin(i * 2.7)), 0.12, 2).pop()
	k.paint(Color("f6ecd2"), 0.3)
	for x: float in [-4.6, 0.0, 4.6]:
		k.tube([Vector3(x, -0.35, 2.3), Vector3(x, 0.5, 2.0), Vector3(x, 0.95, 0.9), Vector3(x, 1.05, 0)], [0.06, 0.12, 0.12, 0.1], 8)
		k.tube([Vector3(x, -0.35, -2.3), Vector3(x, 0.5, -2.0), Vector3(x, 0.95, -0.9), Vector3(x, 1.05, 0)], [0.06, 0.12, 0.12, 0.1], 8)
	k.paint(c3, 0.2).push(Vector3(0, 0.0, 2.3)).rbox(Vector3(9.9, 0.16, 0.2), 0.06, 1).pop()


## Krummes Flickendach mit hängenden Kürbislaternen
static func _crookroof(k: MeshKit, c1: Color, c2: Color, c3: Color) -> void:
	for s: float in [-1.0, 1.0]:
		for i in 10:
			for r in 2:
				var x := -4.5 + i
				k.paint([c1, c2, c1.lightened(0.10), c1.darkened(0.06)][(i * 3 + r * 2 + int(s > 0.0)) % 4], 0.15).push(Vector3(x, 1.12 - r * 0.72 + 0.16 * sin(x * 1.1), s * (0.58 + r * 1.05)), Vector3(s * 35, 0, 7.0 * cos(x * 1.1))).rbox(Vector3(1.03, 0.13, 1.36), 0.05, 1).pop()
	var ridge := []
	for i in 13:
		var x := -5.1 + i * 0.85
		ridge.push_back(Vector3(x, 1.50 + 0.16 * sin(x * 1.1), 0))
	k.paint(c3, 0.15).tube(ridge, 0.13, 8)
	for i in 6:
		var x := -4.4 + i * 1.76
		k.paint(c3, 0.3).rod(Vector3(x, -0.02, 2.16), Vector3(x, -0.24, 2.16), 0.02, 4)
		SK.pumpkin(k, Vector3(x, -0.62, 2.16), 0.24, SK.ORANGE if i % 2 else SK.GOLD, 1 + i % 4, 0.0, true, 20)


## Lebkuchendach: zwei Farben Dachziegel, dicker Zuckerguss, Gummitropfen auf dem First, Lichterkette vorn
static func _gingerroof(k: MeshKit, c1: Color, c2: Color) -> void:
	for s: float in [-1.0, 1.0]:
		for i in 10:
			k.paint(c1 if i % 2 == 0 else c2, 0.3).push(Vector3(-4.5 + i, 0.72, s * 1.08), Vector3(s * 34, 0, 0)).rbox(Vector3(0.99, 0.14, 2.7), 0.05, 1).pop()
		for i in 27:                                 # Zuckergussnasen an der Traufe
			XK.ell(k, Vector3(-4.95 + i * 0.38, 0.02 - 0.05 * (i % 2), s * 2.18), Vector3(0.26, 0.14 + 0.10 * absf(sin(i * 1.7)), 0.20), XK.ICING, Vector3.ZERO, 8, 0.3)
		for x: float in [-4.9, 4.9]:
			for i in 7:
				XK.ell(k, Vector3(x, 0.12 + i * 0.215, s * (2.02 - i * 0.32)), Vector3(0.17, 0.18, 0.24), XK.ICING, Vector3.ZERO, 8, 0.3)
	for x: float in [-4.9, 4.9]:
		k.paint(XK.GINGER, 0.12).push(Vector3(x * 0.99, 0.05, 0), Vector3(0, 90, 0)).prism(PackedVector2Array([Vector2(-1.9, 0), Vector2(1.9, 0), Vector2(0, 1.3)]), 0.12).pop()
	for i in 11:
		XK.gumdrop(k, Vector3(-4.7 + i * 0.94, 1.44, 0), 0.24, XK.COATS[i % 7], 10)
	for i in 6:
		XK.bauble(k, Vector3(-4.4 + i * 1.76, -0.42, 2.16), 0.20, XK.COATS[i % 5], 12)
		k.paint(GOLD, 0.6).rod(Vector3(-4.4 + i * 1.76, -0.02, 2.16), Vector3(-4.4 + i * 1.76, -0.24, 2.16), 0.02, 4)


## Super: kleine Geschwister auf den Dachenden und Lichterketten. Mega: zwei Türme und die Figur riesengroß über dem Bahnhof.
static func _grow(o: Dictionary, id: String) -> void:
	var t: Dictionary = CoasterTypes.T[id]
	var c: Array = t.roof
	var y: float = 4.75 if t.has("drop") else 3.3
	var top: float = y + {"home": 1.2, "desert": 1.1, "snow": 1.25, "jungle": 1.0, "cloud": 0.7, "deep": 1.0, "dino": 0.85, "spuk": 1.25, "xmas": 1.30}[t.land]
	var me := ModelsCoasters.new()
	var k := _new(o, "grow_%s_2" % id)
	for s: float in [-1.0, 1.0]:
		k.paint(GOLD, 0.8).push(Vector3(s * 3.75, top - 0.35, -0.9)).cyl(0.62, 0.42, 0.08, 18).pop()
		k.push(Vector3(s * 3.75, top + 0.05, -0.9), Vector3(0, s * 24, 0), Vector3.ONE * 0.72)
		me.call("_top_" + id, k)
		k.pop()
		G._post(k, Vector3(s * 4.45, 0, 1.35), 3.4, 0.11, c[2], GOLD)
	G._line(k, Vector3(-4.45, 3.4, 1.35), Vector3(4.45, 3.4, 1.35), 0.7)
	k = _new(o, "grow_%s_3" % id)
	for s: float in [-1.0, 1.0]:
		G._turret(k, Vector3(s * 4.35, 0, 1.3), 0.42, 3.9, c[3], c[0], 1.7, GOLD)
		G._turret(k, Vector3(s * 4.3, y - 0.3, -1.5), 0.6, 2.4, c[3], c[0], 2.2, c[1])
	G._line(k, Vector3(-4.35, 3.8, 1.35), Vector3(4.35, 3.8, 1.35), 0.8)
	var h := y + 2.1
	G._turret(k, Vector3(0, y - 0.5, -2.3), 1.25, 2.5, c[3], c[0], 0.0)
	k.paint(GOLD, 0.8).push(Vector3(0, h - 0.05, -2.3)).cyl(1.6, 0.22, 0.08, 28).pop()
	G._bulbs(k, Vector3(0, h + 0.08, -2.3), 1.62, 18)
	k.push(Vector3(0, h + 0.16, -2.3), Vector3.ZERO, Vector3.ONE * 2.3)
	me.call("_top_" + id, k)
	k.pop()
	for s: float in [-1.0, 1.0]:
		G._line(k, Vector3(s * 4.3, y + 2.1, -1.5), Vector3(s * 1.5, h + 0.1, -2.1), 0.4)


# --- Bausteine für Wagen --------------------------------------------------------------------------------

## Offener Wagen mit Lehne und Bügel.
static func _tub(k: MeshKit, c1: Color, c2: Color, w := 1.16, l := 1.34) -> void:
	M._bogie(k)
	k.paint(c1, 0.55).push(Vector3(0, 0.38, 0)).rbox(Vector3(w, 0.48, l), 0.2, 3).pop()
	k.push(Vector3(0, 0.80, -l * 0.37)).rbox(Vector3(w - 0.08, 0.66, 0.26), 0.13, 3).pop()
	k.paint(c2, 0.4).push(Vector3(0, 0.66, 0.05)).rbox(Vector3(w - 0.26, 0.12, 0.7), 0.05).pop()
	k.paint(c1, 0.55).push(Vector3(0, 0.72, l * 0.43)).rbox(Vector3(w - 0.08, 0.32, 0.16), 0.07).pop()
	_bar(k, 1.02, w * 0.38, 0.4)


static func _bar(k: MeshKit, y: float, w: float, z: float) -> void:
	k.paint(M.DARK, 0.6).tube([Vector3(-w, y - 0.32, z + 0.08), Vector3(-w, y, z), Vector3(w, y, z), Vector3(w, y - 0.32, z + 0.08)], 0.04, 6)


## Laufwerk oben und Sessel darunter für hängende Bahnen. h: Tiefe der Sitzfläche.
static func _chair(k: MeshKit, h: float, c1: Color, c2: Color, arm := true) -> void:
	if arm:
		k.paint(M.DARK, 0.5).rod(Vector3(0, -0.1, -0.1), Vector3(0, h + 0.9, -0.34), 0.055, 8)
	for x: float in [-0.27, 0.27]:
		k.paint(c1, 0.5).push(Vector3(x, h + 0.22, -0.08)).rbox(Vector3(0.48, 0.14, 0.5), 0.06, 2).pop()
		k.push(Vector3(x, h + 0.58, -0.34), Vector3(-6, 0, 0)).rbox(Vector3(0.46, 0.7, 0.14), 0.06, 2).pop()
		k.paint(c2, 0.5).push(Vector3(x, h + 0.96, -0.36)).rbox(Vector3(0.3, 0.2, 0.15), 0.06, 2).pop()
	_bar(k, h + 0.62, 0.5, 0.18)


static func _hanger(o: Dictionary, id: String, c: Color) -> void:
	var k := _new(o, id + "_top")
	for z: float in [-0.32, 0.32]:
		k.paint(c, 0.5).push(Vector3(0, -0.02, z)).rbox(Vector3(0.62, 0.4, 0.22), 0.09, 2).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(M.DARK, 0.5).push(Vector3(s * 0.32, 0.16, z), Vector3(0, 0, 90)).push(Vector3(0, -0.05, 0)).cyl(0.12, 0.1, 0.03, 10).pop().pop()
	k.paint(c.darkened(0.15), 0.5).push(Vector3(0, -0.2, 0)).rbox(Vector3(0.26, 0.16, 0.9), 0.06, 2).pop()


static func _face(k: MeshKit, p: Vector3, w: float, r: float, mouth := 0.0) -> void:
	for s: float in [-1.0, 1.0]:
		M.eye(k, p + Vector3(s * w, 0, 0), r)
	if mouth > 0.0:
		M.smile(k, p + Vector3(0, -mouth, r * 0.35), w * 0.9, r * 0.16, r * 0.3)


## Reittier von der Seite: Rumpf, Hals, Kopf und vier Beine im Sprung.
static func _steed(k: MeshKit, c: Color, mane: Color, belly: Color, neck := 0.62, len_ := 0.62) -> void:
	k.paint(c, 0.25).push(Vector3(0, 0.78, -0.02)).sph(Vector3(0.27, 0.29, len_), 18, 12).pop()
	k.paint(belly, 0.2).push(Vector3(0, 0.68, 0.04)).sph(Vector3(0.22, 0.24, len_ * 0.85), 14, 8).pop()
	k.paint(c, 0.25).tube([Vector3(0, 0.88, 0.42), Vector3(0, 0.88 + neck * 0.5, 0.66), Vector3(0, 0.88 + neck, 0.76)], [0.22, 0.16, 0.13], 10)
	for s: float in [-1.0, 1.0]:
		k.paint(c, 0.25).tube([Vector3(s * 0.15, 0.68, 0.38), Vector3(s * 0.17, 0.42, 0.66), Vector3(s * 0.17, 0.30, 0.46)], [0.09, 0.065, 0.05], 7)
		k.tube([Vector3(s * 0.15, 0.68, -0.4), Vector3(s * 0.17, 0.40, -0.62), Vector3(s * 0.17, 0.22, -0.84)], [0.10, 0.07, 0.05], 7)
		k.paint(M.DARK, 0.4).push(Vector3(s * 0.17, 0.28, 0.44)).ball(0.06, 7).pop()
		k.push(Vector3(s * 0.17, 0.20, -0.86)).ball(0.06, 7).pop()
	k.paint(mane, 0.2)
	for i in 5:
		k.push(Vector3(0, 1.0 + neck * i / 5.0, 0.42 + i * 0.045), Vector3(-30, 0, 0)).sph(Vector3(0.05, 0.13, 0.12), 8, 6).pop()


static func _saddle(k: MeshKit, c: Color) -> void:
	k.paint(c, 0.4).push(Vector3(0, 1.04, -0.08)).sph(Vector3(0.25, 0.08, 0.32), 14, 6).pop()
	k.paint(GOLD, 0.8).push(Vector3(0, 1.1, 0.2)).rbox(Vector3(0.34, 0.05, 0.06), 0.02, 1).pop()
	k.paint(M.DARK, 0.5).rod(Vector3(0, 0.0, 0), Vector3(0, 0.55, 0), 0.07, 8)
	k.push(Vector3(0, 0.02, 0)).rbox(Vector3(0.44, 0.26, 0.8), 0.09, 2).pop()


# --- Heimat ------------------------------------------------------------------------------------------

func _holzwurm(o: Dictionary) -> void:
	var k := _new(o, "holzwurm_head")
	M._bogie(k)
	var c := Color("f0c98a")
	k.paint(c, 0.35).push(Vector3(0, 0.72, 0.18)).sph(Vector3(0.62, 0.58, 0.68), 24, 16).pop()
	k.paint(c.darkened(0.08), 0.35).push(Vector3(0, 0.62, -0.42)).sph(Vector3(0.56, 0.5, 0.4), 18, 12).pop()
	_face(k, Vector3(0, 0.92, 0.72), 0.24, 0.19)
	k.paint(Color.WHITE, 0.6)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.1, 0.42, 0.84), Vector3(8, 0, 0)).rbox(Vector3(0.17, 0.26, 0.07), 0.03, 1).pop()
		k.paint(PINKY, 0.3).push(Vector3(s * 0.42, 0.62, 0.62)).sph(Vector3(0.1, 0.07, 0.06), 8, 6).pop()
		k.paint(Color.WHITE, 0.6)
	k.paint(Color("3f7fc0"), 0.4).push(Vector3(0, 1.26, 0.05), Vector3(-8, 0, 0)).lathe([Vector2(0.44, 0), Vector2(0.42, 0.12), Vector2(0.34, 0.26), Vector2(0, 0.32)], 18).pop()          # Schirmmütze
	k.push(Vector3(0, 1.28, 0.42), Vector3(10, 0, 0)).sph(Vector3(0.34, 0.04, 0.26), 14, 5).pop()
	for i in 2:
		k = _new(o, "holzwurm_car%d" % i)
		_tub(k, [Color("c8553d"), Color("3f7fc0")][i], M.WOOD2)
		for y: float in [0.28, 0.48]:
			for s: float in [-1.0, 1.0]:
				k.paint(M.WOOD, 0.2).push(Vector3(s * 0.6, y, 0)).rbox(Vector3(0.05, 0.13, 1.2), 0.02, 1).pop()
		k.paint(GOLD, 0.7).push(Vector3(0, 0.74, 0.68)).prism(MeshKit.star(5, 0.13, 0.06), 0.04).pop()


func _top_holzwurm(k: MeshKit) -> void:
	k.paint(M.WOOD, 0.2).push(Vector3(-0.9, 0.1, 0), Vector3(0, 0, -90)).cyl(0.5, 1.8, 0.06, 18).pop()
	k.paint(Color("f2d8a8"), 0.2).push(Vector3(0.92, 0.1, 0), Vector3(0, 0, -90)).cyl(0.44, 0.03, 0.01, 18).pop()
	k.paint(Color("f0c98a"), 0.35).tube([Vector3(0.1, 0.4, 0.1), Vector3(0.15, 0.95, 0.2), Vector3(0.3, 1.3, 0.35)], [0.22, 0.26, 0.3], 12)
	_face(k, Vector3(0.32, 1.42, 0.62), 0.12, 0.1, 0.18)


func _kirsch(o: Dictionary) -> void:
	for i in 2:
		var k := _new(o, "kirsch_car%d" % i)
		var c: Color = [Color("e23b4e"), Color("c0233a")][i]
		M._bogie(k)
		k.paint(Color("7cc24a"), 0.4).push(Vector3(0, 0.18, 0)).cyl(0.42, 0.12, 0.04, 20).pop()
		k.paint(c, 0.8).push(Vector3(0, 0.28, 0)).lathe([Vector2(0.3, 0), Vector2(0.72, 0.12), Vector2(0.88, 0.42), Vector2(0.84, 0.62), Vector2(0.76, 0.62), Vector2(0.72, 0.4), Vector2(0.0, 0.3)], 26).pop()
		k.paint(Color("5fae4e"), 0.4).push(Vector3(0, 0.9, 0)).torus(0.8, 0.055, 26, 8).pop()
		k.paint(M.CREAM, 0.4)
		for a: float in [0.0, 2.1, -2.1]:
			k.push(Vector3(sin(a) * 0.5, 0.62, cos(a) * 0.5), Vector3(0, rad_to_deg(a), 0)).rbox(Vector3(0.5, 0.1, 0.36), 0.05, 2).pop()
		k.paint(M.DARK, 0.6).push(Vector3(0, 0.6, 0)).cyl(0.05, 0.5, 0.02, 8).pop()
		k.paint(GOLD, 0.7).push(Vector3(0, 1.1, 0)).torus(0.2, 0.035, 18, 6).pop()
		_face(k, Vector3(0, 0.62, 0.86), 0.2, 0.11, 0.16)
		k.paint(Color("5fae4e"), 0.4).tube([Vector3(0, 0.88, -0.8), Vector3(-0.04, 1.4, -0.86), Vector3(0.12, 1.8, -0.74)], [0.05, 0.04, 0.05], 7)
		k.push(Vector3(0.3, 1.72, -0.74), Vector3(0, 0, -20)).sph(Vector3(0.24, 0.04, 0.13), 12, 6).pop()


func _top_kirsch(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		k.paint([Color("e23b4e"), Color("c0233a")][int(s > 0.0)], 0.85).push(Vector3(s * 0.62, 0.55, 0)).ball(0.58, 22).pop()
		_face(k, Vector3(s * 0.62, 0.66, 0.5), 0.17, 0.11, 0.2)
		k.paint(Color("5fae4e"), 0.4).tube([Vector3(s * 0.62, 1.1, 0), Vector3(s * 0.4, 1.7, 0), Vector3(0.05, 2.05, 0)], 0.05, 7)
	k.push(Vector3(0.4, 2.05, 0), Vector3(0, 0, -12)).sph(Vector3(0.42, 0.06, 0.2), 14, 6).pop()


func _schwalbe(o: Dictionary) -> void:
	_hanger(o, "schwalbe", Color("3f6fc0"))
	for i in 2:
		var k := _new(o, "schwalbe_car%d" % i)
		var c: Color = [Color("2f5fb5"), Color("4b86d8")][i]
		_bird(k, c, Color("fdf6ec"), Color("d86a4a"))
		_chair(k, -2.32, M.WHITE, c)
	var w := _new(o, "schwalbe_wing")
	w.paint(Color("2f5fb5"), 0.35).tube([Vector3(0, 0, 0), Vector3(0.62, 0.06, -0.02), Vector3(1.1, 0.02, -0.34), Vector3(1.42, -0.04, -0.72)], [0.12, 0.13, 0.08, 0.015], 8)
	for i in 4:
		w.push(Vector3(0.3 + i * 0.25, 0.02, -0.2 - i * 0.1), Vector3(0, -10 - i * 9, 0)).sph(Vector3(0.12, 0.025, 0.32), 10, 5).pop()


## Vogel, der über dem Sessel schwebt.
static func _bird(k: MeshKit, c: Color, belly: Color, throat: Color) -> void:
	k.push(Vector3(0, 0.27, 0))
	k.paint(c, 0.4).push(Vector3(0, -0.86, 0.02)).sph(Vector3(0.3, 0.27, 0.62), 20, 12).pop()
	k.paint(belly, 0.3).push(Vector3(0, -0.93, 0.06)).sph(Vector3(0.26, 0.24, 0.54), 16, 10).pop()
	k.paint(c, 0.4).push(Vector3(0, -0.76, 0.62)).ball(0.25, 16).pop()
	k.paint(throat, 0.3).push(Vector3(0, -0.88, 0.70)).sph(Vector3(0.17, 0.12, 0.14), 12, 8).pop()
	k.paint(Color("ffb02e"), 0.5).push(Vector3(0, -0.78, 0.86), Vector3(90, 0, 0)).lathe([Vector2(0.07, 0), Vector2(0, 0.2)], 8).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.13, -0.69, 0.80), 0.075)
		k.paint(c, 0.4).tube([Vector3(s * 0.06, -0.84, -0.5), Vector3(s * 0.16, -0.8, -0.95), Vector3(s * 0.3, -0.74, -1.3)], [0.1, 0.06, 0.012], 7)
	k.pop()


func _top_schwalbe(k: MeshKit) -> void:
	k.push(Vector3(0, 1.55, 0.1), Vector3.ZERO, Vector3.ONE * 1.25)
	_bird(k, Color("2f5fb5"), Color("fdf6ec"), Color("d86a4a"))
	for s: float in [-1.0, 1.0]:
		k.paint(Color("2f5fb5"), 0.35).tube([Vector3(s * 0.2, -0.8, 0), Vector3(s * 0.8, -0.35, -0.05), Vector3(s * 1.35, -0.1, -0.4)], [0.14, 0.15, 0.02], 8)
	k.pop()
	k.paint(Color("b98a54"), 0.1)
	for i in 10:
		var a := i * TAU / 10.0
		k.push(Vector3(cos(a) * 0.45, 0.1, sin(a) * 0.45), Vector3(0, -rad_to_deg(a), 20)).sph(Vector3(0.12, 0.08, 0.26), 8, 5).pop()


# --- Wüste ------------------------------------------------------------------------------------------------

func _lore(o: Dictionary) -> void:
	var k := _new(o, "lore_head")
	var c := Color("5a4a44")
	M._bogie(k)
	k.paint(c, 0.5).push(Vector3(0, 0.62, -0.42), Vector3(90, 0, 0)).cyl(0.4, 1.0, 0.05, 20).pop()
	k.paint(GOLD, 0.8)
	for z: float in [-0.3, 0.16, 0.5]:
		k.push(Vector3(0, 0.62, z), Vector3(90, 0, 0)).torus(0.41, 0.035, 22, 6).pop()
	k.paint(c.lightened(0.08), 0.5).push(Vector3(0, 0.62, 0.6)).sph(Vector3(0.36, 0.36, 0.1), 18, 8).pop()
	_face(k, Vector3(0, 0.72, 0.68), 0.15, 0.12, 0.2)
	k.paint(c, 0.5).push(Vector3(0, 0.96, 0.3)).lathe([Vector2(0.12, 0), Vector2(0.12, 0.34), Vector2(0.24, 0.52), Vector2(0.18, 0.54), Vector2(0, 0.4)], 14).pop()
	k.paint(Color("c8553d"), 0.4).push(Vector3(0, 0.78, -0.62)).rbox(Vector3(0.96, 0.9, 0.5), 0.08, 2).pop()
	k.push(Vector3(0, 1.34, -0.58)).rbox(Vector3(1.12, 0.1, 0.74), 0.04, 1).pop()
	k.paint(M.BULB, 0.6, 1.2).push(Vector3(0, 1.06, 0.62)).ball(0.13, 10).pop()
	k.paint(GOLD, 0.7).push(Vector3(0, 0.22, 0.74), Vector3(24, 0, 0)).prism(PackedVector2Array([Vector2(-0.5, -0.16), Vector2(0.5, -0.16), Vector2(0, 0.2)]), 0.06).pop()
	for i in 2:
		k = _new(o, "lore_car%d" % i)
		M._bogie(k)
		var w: Color = [Color("a9703f"), Color("8a5c38")][i]
		k.paint(w, 0.2).push(Vector3(0, 0.44, 0)).rbox(Vector3(1.14, 0.52, 1.36), 0.05, 1).pop()
		k.paint(w.lightened(0.1), 0.2).push(Vector3(0, 0.86, -0.5)).rbox(Vector3(1.06, 0.62, 0.16), 0.05, 1).pop()
		for z: float in [-0.56, 0.56]:
			k.paint(Color("6b6f80"), 0.6).push(Vector3(0, 0.44, z)).rbox(Vector3(1.2, 0.56, 0.1), 0.03, 1).pop()
		k.paint(Color("f2d8a8"), 0.2).push(Vector3(0, 0.66, 0.05)).rbox(Vector3(0.86, 0.12, 0.66), 0.05).pop()
		for q in 5:                      # Goldklumpen vorne in der Kiste
			k.paint(GOLD, 0.9).push(Vector3(-0.4 + q * 0.2, 0.78, 0.52), Vector3(q * 40, q * 70, 0)).rbox(Vector3(0.17, 0.15, 0.16), 0.05, 1).pop()
		_bar(k, 1.04, 0.42, 0.36)


func _top_lore(k: MeshKit) -> void:
	k.paint(Color("8a5c38"), 0.2).push(Vector3(0, 0.42, 0)).rbox(Vector3(1.7, 0.7, 1.0), 0.06, 2).pop()
	for i in 9:
		k.paint(GOLD, 0.9).push(Vector3(-0.6 + (i % 5) * 0.3, 0.86 + 0.2 * (i / 5), sin(i * 2.0) * 0.25), Vector3(i * 37, i * 61, 0)).rbox(Vector3(0.36, 0.3, 0.34), 0.09, 2).pop()
	for s: float in [-1.0, 1.0]:                  # gekreuzte Spitzhacken
		k.push(Vector3(0, 1.25, 0.56), Vector3(0, 0, s * 40))
		k.paint(M.WOOD, 0.3).push(Vector3(0, -0.6, 0)).cyl(0.05, 1.3, 0.02, 8).pop()
		k.paint(Color("8f97ad"), 0.7).tube([Vector3(-0.44, 0.52, 0), Vector3(0, 0.7, 0), Vector3(0.44, 0.52, 0)], [0.02, 0.08, 0.02], 7)
		k.pop()


func _renner(o: Dictionary) -> void:
	for i in 2:
		var k := _new(o, "renner_car%d" % i)
		var c: Color = [Color("a8683c"), Color("e9dcc8")][i]
		_steed(k, c, [Color("3a2620"), Color("d8b060")][i], c.lightened(0.15))
		_horse_head(k, c)
		_saddle(k, [Color("2fa8a0"), Color("c8413f")][i])
		k.paint([Color("3a2620"), Color("d8b060")][i], 0.2).tube([Vector3(0, 0.9, -0.58), Vector3(0, 0.98, -0.86), Vector3(0, 0.6, -1.06)], [0.06, 0.11, 0.03], 8)
		for s: float in [-1.0, 1.0]:              # Quasten am Sattel
			for q in 3:
				k.paint(GOLD, 0.6).push(Vector3(s * 0.27, 0.82, -0.28 + q * 0.2)).sph(Vector3(0.03, 0.08, 0.04), 6, 5).pop()


static func _horse_head(k: MeshKit, c: Color, y := 1.54, z := 0.84) -> void:
	k.paint(c, 0.25).push(Vector3(0, y, z), Vector3(24, 0, 0)).sph(Vector3(0.16, 0.17, 0.24), 14, 10).pop()
	k.push(Vector3(0, y - 0.13, z + 0.22), Vector3(28, 0, 0)).sph(Vector3(0.12, 0.11, 0.17), 12, 8).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(c, 0.25).push(Vector3(s * 0.09, y + 0.14, z - 0.06), Vector3(-10, 0, s * -10)).lathe([Vector2(0.05, 0), Vector2(0.04, 0.08), Vector2(0, 0.18)], 7).pop()
		M.eye(k, Vector3(s * 0.14, y + 0.03, z + 0.08), 0.06)
		k.paint(M.DARK, 0.4).push(Vector3(s * 0.05, y - 0.14, z + 0.38)).ball(0.02, 6).pop()


func _top_renner(k: MeshKit) -> void:
	k.push(Vector3(0, 0.0, -0.2), Vector3(-24, 55, 0), Vector3.ONE * 1.25)
	_steed(k, Color("e9dcc8"), GOLD, Color("fbf4e6"))
	_horse_head(k, Color("e9dcc8"))
	k.paint(Color("2fa8a0"), 0.4).push(Vector3(0, 1.04, -0.08)).sph(Vector3(0.27, 0.08, 0.34), 14, 6).pop()
	k.pop()


func _skorpion(o: Dictionary) -> void:
	var c := Color("e8703a")
	var d := Color("5a3a55")
	var k := _new(o, "skorpion_head")
	M._bogie(k)
	k.paint(c, 0.6).push(Vector3(0, 0.42, 0.1)).sph(Vector3(0.52, 0.34, 0.72), 22, 14).pop()
	_face(k, Vector3(0, 0.66, 0.62), 0.2, 0.17, 0.26)
	for s: float in [-1.0, 1.0]:
		k.paint(d, 0.5).tube([Vector3(s * 0.4, 0.36, 0.4), Vector3(s * 0.95, 0.4, 0.6), Vector3(s * 0.98, 0.46, 1.05)], [0.12, 0.12, 0.12], 8)
		for g: float in [-1.0, 1.0]:                # Schere
			k.paint(c, 0.6).push(Vector3(s * 0.98 + g * 0.12, 0.48, 1.34), Vector3(0, g * -14, 0)).sph(Vector3(0.11, 0.12, 0.34), 12, 8).pop()
	for i in 2:
		k = _new(o, "skorpion_car%d" % i)
		M._bogie(k)
		var e: Color = c if i == 0 else Color("d85a2c")
		k.paint(e, 0.6).push(Vector3(0, 0.38, 0)).sph(Vector3(0.44, 0.3, 0.8), 20, 12).pop()
		k.paint(d, 0.5).push(Vector3(0, 0.62, 0)).sph(Vector3(0.3, 0.12, 0.6), 14, 6).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(d, 0.5).rod(Vector3(s * 0.3, 0.3, -0.05), Vector3(s * 0.8, 0.26, -0.05), 0.08, 8)
			_wing_seat(k, s * 0.95, 0.12, e, d)
			for z: float in [-0.5, 0.5]:
				k.paint(d, 0.4).tube([Vector3(s * 0.36, 0.3, z), Vector3(s * 0.6, 0.12, z * 1.2), Vector3(s * 0.66, -0.2, z * 1.35)], [0.05, 0.04, 0.02], 6)


## Sessel neben der Schiene, die Füße hängen frei.
static func _wing_seat(k: MeshKit, x: float, y: float, c1: Color, c2: Color) -> void:
	k.paint(c1, 0.5).push(Vector3(x, y + 0.2, -0.04)).rbox(Vector3(0.52, 0.16, 0.54), 0.07, 2).pop()
	k.push(Vector3(x, y + 0.58, -0.34), Vector3(-6, 0, 0)).rbox(Vector3(0.52, 0.76, 0.16), 0.07, 2).pop()
	k.paint(c2, 0.5).push(Vector3(x, y + 1.0, -0.36)).rbox(Vector3(0.34, 0.22, 0.16), 0.07, 2).pop()
	k.paint(M.DARK, 0.6).tube([Vector3(x - 0.24, y + 0.3, 0.16), Vector3(x - 0.2, y + 0.62, 0.2), Vector3(x + 0.2, y + 0.62, 0.2), Vector3(x + 0.24, y + 0.3, 0.16)], 0.04, 6)


func _top_skorpion(k: MeshKit) -> void:
	var c := Color("e8703a")
	k.paint(c, 0.6).push(Vector3(0, 0.4, 0)).sph(Vector3(0.7, 0.42, 0.8), 22, 14).pop()
	_face(k, Vector3(0, 0.66, 0.66), 0.24, 0.17, 0.28)
	for s: float in [-1.0, 1.0]:
		k.paint(Color("5a3a55"), 0.5).tube([Vector3(s * 0.5, 0.4, 0.4), Vector3(s * 1.2, 0.5, 0.5), Vector3(s * 1.25, 0.9, 0.7)], 0.13, 8)
		for g: float in [-1.0, 1.0]:
			k.paint(c, 0.6).push(Vector3(s * 1.25 + g * 0.14, 1.2, 0.8), Vector3(20, 0, g * 14)).sph(Vector3(0.13, 0.36, 0.14), 12, 8).pop()
	var tail := [Vector3(0, 0.5, -0.6), Vector3(0, 1.0, -1.0), Vector3(0, 1.6, -0.9), Vector3(0, 1.9, -0.4), Vector3(0, 1.85, 0.1)]
	for i in 5:
		k.paint(c if i % 2 == 0 else Color("d85a2c"), 0.6).push(tail[i]).ball(0.24 - i * 0.02, 12).pop()
	k.paint(Color("5a3a55"), 0.6).push(Vector3(0, 1.8, 0.24), Vector3(110, 0, 0)).lathe([Vector2(0.12, 0), Vector2(0, 0.36)], 10).pop()


# --- Eisland ------------------------------------------------------------------------------------------------

func _rodel(o: Dictionary) -> void:
	for i in 2:
		var k := _new(o, "rodel_car%d" % i)
		var c: Color = [Color("c8413f"), Color("3f7fc0")][i]
		k.paint(M.DARK, 0.5).push(Vector3(0, 0.04, 0)).rbox(Vector3(0.6, 0.14, 1.2), 0.05, 1).pop()
		for s: float in [-1.0, 1.0]:                 # Kufen, vorne hochgebogen
			k.paint(c, 0.6).tube([Vector3(s * 0.36, 0.14, -0.9), Vector3(s * 0.36, 0.14, 0.7), Vector3(s * 0.36, 0.34, 1.0), Vector3(s * 0.3, 0.6, 0.98)], 0.05, 7)
			for z: float in [-0.6, 0.0, 0.55]:
				k.paint(M.WOOD2, 0.3).rod(Vector3(s * 0.36, 0.14, z), Vector3(s * 0.3, 0.34, z), 0.035, 6)
		for x in 5:
			k.paint(M.WOOD if x % 2 == 0 else M.WOOD.lightened(0.12), 0.25).push(Vector3(-0.28 + x * 0.14, 0.36, -0.05)).rbox(Vector3(0.12, 0.06, 1.7), 0.02, 1).pop()
		k.paint([Color("ffd84a"), Color("ff9ec4")][i], 0.15).push(Vector3(0, 0.42, -0.08)).rbox(Vector3(0.6, 0.1, 1.2), 0.05, 2).pop()
		k.paint(c, 0.5).push(Vector3(0, 0.66, -0.82), Vector3(-10, 0, 0)).rbox(Vector3(0.6, 0.56, 0.1), 0.05, 2).pop()
		k.paint(M.CREAM, 0.3).tube([Vector3(-0.3, 0.6, 0.96), Vector3(0, 0.72, 0.6), Vector3(0.3, 0.6, 0.96)], 0.025, 5)


func _top_rodel(k: MeshKit) -> void:
	for e: Array in [[Vector3(0, 0.5, -0.1), 0.6], [Vector3(0, 1.3, -0.05), 0.42]]:
		k.paint(Color.WHITE, 0.15).push(e[0]).ball(e[1], 20).pop()
	_face(k, Vector3(0, 1.4, 0.32), 0.13, 0.09)
	k.paint(Color("ff8a2b"), 0.4).push(Vector3(0, 1.28, 0.36), Vector3(90, 0, 0)).lathe([Vector2(0.07, 0), Vector2(0, 0.42)], 8).pop()
	k.paint(Color("c8413f"), 0.2).push(Vector3(0, 1.02, -0.02)).torus(0.36, 0.1, 20, 8).pop()
	k.push(Vector3(0, 1.62, -0.05)).lathe([Vector2(0.4, 0), Vector2(0.32, 0.24), Vector2(0, 0.46)], 16).pop()
	k.paint(Color.WHITE, 0.1).push(Vector3(0, 2.1, -0.05)).ball(0.13, 10).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.WOOD, 0.3).tube([Vector3(s * 0.5, 0.75, 0), Vector3(s * 1.0, 1.1, 0.1), Vector3(s * 1.25, 1.5, 0.1)], [0.05, 0.045, 0.03], 6)


func _springer(o: Dictionary) -> void:
	for i in 2:
		var k := _new(o, "springer_car%d" % i)
		var c: Color = [Color("4b8fd0"), Color("ff8a3c")][i]
		for x: float in [-0.3, 0.3]:                      # Skier, Spitzen hoch
			k.paint(c, 0.7).tube([Vector3(x, 0.09, -1.05), Vector3(x, 0.09, 0.8), Vector3(x, 0.2, 1.12), Vector3(x, 0.4, 1.28)], [0.09, 0.1, 0.09, 0.05], 6)
			k.paint(M.DARK, 0.5).push(Vector3(x, 0.16, 0)).rbox(Vector3(0.24, 0.08, 0.5), 0.03, 1).pop()
			k.paint(Color.WHITE, 0.5).push(Vector3(x, 0.2, 0.62)).prism(MeshKit.star(6, 0.09, 0.04), 0.03).pop()
		k.paint(M.DARK, 0.5).push(Vector3(0, 0.02, 0)).rbox(Vector3(0.3, 0.12, 1.3), 0.04, 1).pop()
		k.paint(Color("d8dde8"), 0.7).tube([Vector3(-0.58, 0.1, 0.36), Vector3(-0.58, 1.0, 0.42), Vector3(0.58, 1.0, 0.42), Vector3(0.58, 0.1, 0.36)], 0.045, 8)      # Haltebügel
		k.paint(c, 0.5).push(Vector3(0, 1.0, 0.42)).rbox(Vector3(0.9, 0.13, 0.13), 0.06, 2).pop()
		k.paint(Color("d8dde8"), 0.7).rod(Vector3(0, 0.1, -0.42), Vector3(0, 1.2, -0.46), 0.05, 8)
		k.paint(c, 0.4).push(Vector3(0, 1.0, -0.42)).rbox(Vector3(1.0, 0.5, 0.12), 0.06, 2).pop()


func _top_springer(k: MeshKit) -> void:
	k.push(Vector3(0, 0.62, 0), Vector3(-16, 40, 0))
	for x: float in [-0.24, 0.24]:
		k.paint(Color("ff8a3c"), 0.7).push(Vector3(0, 0, 0), Vector3(0, x * -40, 0)).tube([Vector3(x, 0, -1.1), Vector3(x, 0, 0.9), Vector3(x, 0.24, 1.3)], [0.08, 0.1, 0.05], 6).pop()
		k.paint(M.DARK, 0.3).tube([Vector3(x, 0.05, 0), Vector3(x * 0.9, 0.4, 0.1), Vector3(x * 0.7, 0.7, 0.3)], 0.12, 8)
	k.paint(M.DARK, 0.25).push(Vector3(0, 0.98, 0.5), Vector3(50, 0, 0)).sph(Vector3(0.34, 0.5, 0.3), 18, 12).pop()            # Pinguin im Flug
	k.paint(Color.WHITE, 0.25).push(Vector3(0, 0.9, 0.6), Vector3(50, 0, 0)).sph(Vector3(0.26, 0.42, 0.22), 16, 10).pop()
	k.paint(M.DARK, 0.25).push(Vector3(0, 1.34, 0.94)).ball(0.27, 16).pop()
	_face(k, Vector3(0, 1.4, 1.14), 0.11, 0.08)
	k.paint(Color("ffb02e"), 0.5).push(Vector3(0, 1.3, 1.18), Vector3(90, 0, 0)).lathe([Vector2(0.07, 0), Vector2(0, 0.2)], 8).pop()
	k.paint(Color("c8413f"), 0.3).tube([Vector3(-0.2, 1.12, 0.8), Vector3(0, 1.08, 0.96), Vector3(0.2, 1.12, 0.8), Vector3(0.5, 1.3, 0.2)], 0.07, 7)
	for s: float in [-1.0, 1.0]:
		k.paint(M.DARK, 0.25).push(Vector3(s * 0.45, 1.0, 0.4), Vector3(20, 0, s * -60)).sph(Vector3(0.09, 0.34, 0.16), 10, 6).pop()
	k.pop()


static func _dragon_head(k: MeshKit, c: Color, horn: Color, glow := 0.0) -> void:
	k.paint(c, 0.6, glow).push(Vector3(0, 0.76, 0.2)).sph(Vector3(0.52, 0.48, 0.62), 22, 14).pop()
	k.push(Vector3(0, 0.6, 0.74)).sph(Vector3(0.36, 0.26, 0.42), 18, 10).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.27, 1.02, 0.6), 0.16)
		k.paint(horn, 0.6).tube([Vector3(s * 0.26, 1.12, 0.1), Vector3(s * 0.42, 1.5, -0.12), Vector3(s * 0.4, 1.86, -0.42)], [0.1, 0.07, 0.012], 8)
		k.paint(M.DARK, 0.4).push(Vector3(s * 0.12, 0.72, 1.12)).ball(0.04, 6).pop()
		k.paint(horn, 0.5).push(Vector3(s * 0.5, 0.86, -0.1), Vector3(0, s * 40, s * -20)).sph(Vector3(0.06, 0.26, 0.2), 10, 6).pop()
	k.paint(Color.WHITE, 0.6)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.2, 0.46, 1.0), Vector3(180, 0, 0)).lathe([Vector2(0.05, 0), Vector2(0, 0.14)], 7).pop()


func _eisdrache(o: Dictionary) -> void:
	var c := Color("8fd4f0")
	var k := _new(o, "eisdrache_head")
	M._bogie(k)
	_dragon_head(k, c, Color("e9f7ff"))
	k.paint(c.darkened(0.06), 0.6).push(Vector3(0, 0.5, -0.45)).sph(Vector3(0.5, 0.42, 0.46), 16, 10).pop()
	for i in 2:
		k = _new(o, "eisdrache_car%d" % i)
		var e: Color = [c, Color("7a8fe0")][i]
		_tub(k, e, Color("e9f7ff"))
		for z: float in [-0.52]:
			for x: float in [-0.3, 0.0, 0.3]:
				G._crystal(k, Vector3(x, 1.02, z), 0.42 - absf(x) * 0.5, 0.09, Color("dff6ff"), Vector3(-14, 0, -x * 50), 0.25)
		for s: float in [-1.0, 1.0]:
			k.paint(Color("e9f7ff"), 0.6).push(Vector3(s * 0.58, 0.34, 0)).sph(Vector3(0.06, 0.18, 0.5), 12, 6).pop()


func _top_eisdrache(k: MeshKit) -> void:
	k.push(Vector3(0, -0.1, -0.1), Vector3.ZERO, Vector3.ONE * 1.15)
	_dragon_head(k, Color("8fd4f0"), Color("e9f7ff"))
	k.pop()
	for i in 6:
		G._crystal(k, Vector3(-1.6 + i * 0.64, 0.0, -0.5 - 0.2 * (i % 2)), 0.9 + 0.5 * absf(sin(i * 2.0)), 0.2, Color("bfeaff"), Vector3(0, 0, (i - 2.5) * -7), 0.2)


# --- Dschungel ---------------------------------------------------------------------------------------------------

static func _monkey(k: MeshKit, p: Vector3, s: float, c: Color) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	var f := Color("f3d3a4")
	k.paint(c, 0.2).push(Vector3(0, 0, 0)).ball(0.32, 18).pop()
	k.paint(f, 0.2).push(Vector3(0, -0.04, 0.14)).sph(Vector3(0.25, 0.24, 0.2), 14, 10).pop()
	k.push(Vector3(0, -0.12, 0.28)).sph(Vector3(0.16, 0.11, 0.1), 12, 8).pop()
	for q: float in [-1.0, 1.0]:
		k.paint(c, 0.2).push(Vector3(q * 0.34, 0.02, 0)).sph(Vector3(0.12, 0.13, 0.07), 10, 8).pop()
		k.paint(f, 0.2).push(Vector3(q * 0.34, 0.02, 0.05)).sph(Vector3(0.07, 0.08, 0.04), 8, 6).pop()
		M.eye(k, Vector3(q * 0.1, 0.06, 0.29), 0.065)
	M.smile(k, Vector3(0, -0.14, 0.38), 0.1, 0.014, 0.03)
	k.pop()


func _affen(o: Dictionary) -> void:
	_hanger(o, "affen", Color("8a5a34"))
	for i in 2:
		var k := _new(o, "affen_car%d" % i)
		var c: Color = [Color("8a5a34"), Color("5f4030")][i]
		k.push(Vector3(0, 0, -0.34))
		k.paint(c, 0.2).push(Vector3(0, -0.98, -0.22)).sph(Vector3(0.3, 0.36, 0.26), 16, 12).pop()
		_monkey(k, Vector3(0, -0.62, -0.1), 1.05, c)
		for s: float in [-1.0, 1.0]:
			k.paint(c, 0.2).tube([Vector3(s * 0.24, -0.86, -0.2), Vector3(s * 0.52, -0.5, -0.08), Vector3(s * 0.16, -0.12, 0.0)], [0.1, 0.085, 0.07], 8)            # Arme zur Schiene
			k.tube([Vector3(s * 0.2, -1.2, -0.26), Vector3(s * 0.5, -1.5, -0.3), Vector3(s * 0.44, -2.05, -0.12)], [0.1, 0.08, 0.07], 8)        # Beine halten den Sessel
		k.tube([Vector3(0, -1.2, -0.44), Vector3(0.2, -1.4, -0.8), Vector3(0.5, -1.15, -0.95), Vector3(0.42, -0.85, -0.85)], [0.06, 0.05, 0.045, 0.03], 7)
		k.pop()
		_chair(k, -2.32, Color("b98a54"), Color("e8b83c"), false)


func _top_affen(k: MeshKit) -> void:
	k.paint(Color("8a5a34"), 0.2).push(Vector3(0, 0.55, -0.1)).sph(Vector3(0.45, 0.55, 0.4), 18, 12).pop()
	k.paint(Color("f3d3a4"), 0.2).push(Vector3(0, 0.5, 0.1)).sph(Vector3(0.3, 0.38, 0.26), 14, 10).pop()
	_monkey(k, Vector3(0, 1.4, 0), 1.5, Color("8a5a34"))
	k.paint(Color("ffd84a"), 0.4).tube([Vector3(0.55, 0.6, 0.35), Vector3(0.8, 0.9, 0.45), Vector3(0.78, 1.3, 0.4)], [0.05, 0.13, 0.04], 8)
	for s: float in [-1.0, 1.0]:
		k.paint(Color("8a5a34"), 0.2).tube([Vector3(s * 0.36, 0.85, 0), Vector3(s * 0.75, 0.7, 0.2), Vector3(s * 0.66, 0.62, 0.42)], 0.12, 8)


static func _cat_head(k: MeshKit, p: Vector3, c: Color, spot: Color, s := 1.0) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(c, 0.25).sph(Vector3(0.27, 0.24, 0.24), 18, 12)
	k.paint(Color("fff3e0"), 0.2).push(Vector3(0, -0.08, 0.18)).sph(Vector3(0.15, 0.1, 0.11), 12, 8).pop()
	k.paint(PINKY, 0.4).push(Vector3(0, -0.03, 0.29)).sph(Vector3(0.045, 0.03, 0.025), 8, 6).pop()
	for q: float in [-1.0, 1.0]:
		k.paint(c, 0.25).push(Vector3(q * 0.2, 0.2, -0.02)).sph(Vector3(0.09, 0.1, 0.05), 10, 8).pop()
		M.eye(k, Vector3(q * 0.11, 0.06, 0.2), 0.065)
		k.paint(spot, 0.2).push(Vector3(q * 0.17, 0.14, 0.12)).sph(Vector3(0.04, 0.04, 0.03), 7, 5).pop()
	k.pop()


func _leopard(o: Dictionary) -> void:
	for i in 2:
		var k := _new(o, "leopard_car%d" % i)
		var c: Color = [Color("eeb04a"), Color("4a4658")][i]                    # Leopard und schwarzer Panther
		var spot: Color = [Color("5a3a24"), Color("2f2c3a")][i]
		_steed(k, c, c, c.lightened(0.25), 0.2, 0.74)
		_cat_head(k, Vector3(0, 1.16, 0.92), c, spot, 1.15)
		for q in 14:
			var a := q * 2.4
			k.paint(spot, 0.2).push(Vector3(sin(a) * 0.255, 0.80 + cos(a) * 0.2, -0.55 + q * 0.075), Vector3(0, 0, rad_to_deg(-a))).sph(Vector3(0.05, 0.03, 0.055), 7, 5).pop()
		k.paint(c, 0.25).tube([Vector3(0, 0.88, -0.7), Vector3(0, 1.1, -1.0), Vector3(0.06, 1.42, -1.06), Vector3(0.0, 1.6, -0.94)], [0.07, 0.055, 0.05, 0.06], 7)
		_saddle(k, [Color("2f8f5a"), Color("e8d23c")][i])
		k.paint(M.DARK, 0.6).tube([Vector3(-0.3, 1.24, 0.42), Vector3(-0.1, 1.2, 0.5), Vector3(0.1, 1.2, 0.5), Vector3(0.3, 1.24, 0.42)], 0.035, 6)      # Lenker


func _top_leopard(k: MeshKit) -> void:
	var c := Color("eeb04a")
	k.push(Vector3(0, -0.2, -0.2), Vector3(-12, 48, 0), Vector3.ONE * 1.25)
	_steed(k, c, c, c.lightened(0.25), 0.2, 0.74)
	_cat_head(k, Vector3(0, 1.2, 0.95), c, Color("5a3a24"), 1.3)
	for q in 14:
		var a := q * 2.4
		k.paint(Color("5a3a24"), 0.2).push(Vector3(sin(a) * 0.255, 0.80 + cos(a) * 0.2, -0.55 + q * 0.075)).sph(Vector3(0.05, 0.04, 0.055), 7, 5).pop()
	k.paint(c, 0.25).tube([Vector3(0, 0.88, -0.7), Vector3(0, 1.1, -1.0), Vector3(0.06, 1.42, -1.06), Vector3(0.0, 1.6, -0.94)], [0.07, 0.055, 0.05, 0.06], 7)
	k.pop()


static func _snake_head(k: MeshKit, c: Color, d: Color) -> void:
	k.paint(c, 0.6).push(Vector3(0, 0.62, 0.2)).sph(Vector3(0.6, 0.42, 0.78), 24, 14).pop()
	k.paint(d, 0.5).push(Vector3(0, 0.48, 0.24)).sph(Vector3(0.54, 0.32, 0.74), 20, 10).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.32, 0.94, 0.52), 0.17)
		k.paint(M.DARK, 0.4).push(Vector3(s * 0.12, 0.7, 0.96)).ball(0.035, 6).pop()
	k.paint(Color("e23b4e"), 0.5).tube([Vector3(0, 0.44, 0.9), Vector3(0, 0.42, 1.24)], 0.035, 6)
	for s: float in [-1.0, 1.0]:
		k.tube([Vector3(0, 0.42, 1.22), Vector3(s * 0.1, 0.46, 1.42)], 0.025, 5)
	for i in 3:
		k.paint(Color("e8d23c"), 0.5).push(Vector3(0, 1.0 - i * 0.03, 0.2 - i * 0.26), Vector3(-90, 0, 0)).prism(PackedVector2Array([Vector2(-0.14, 0), Vector2(0, -0.12), Vector2(0.14, 0), Vector2(0, 0.12)]), 0.06).pop()


func _anakonda(o: Dictionary) -> void:
	var c := Color("2f8f5a")
	var d := Color("cfe08a")
	var k := _new(o, "anakonda_head")
	M._bogie(k)
	_snake_head(k, c, d)
	k.paint(c, 0.6).push(Vector3(0, 0.52, -0.46)).sph(Vector3(0.48, 0.36, 0.4), 16, 10).pop()
	for i in 2:
		k = _new(o, "anakonda_car%d" % i)
		M._bogie(k)
		var e: Color = [c, Color("3fa86a")][i]
		k.paint(e, 0.6).push(Vector3(0, 0.36, 0)).lathe([Vector2(0.4, 0), Vector2(0.62, 0.12), Vector2(0.66, 0.32), Vector2(0.58, 0.44), Vector2(0.5, 0.42), Vector2(0, 0.32)], 22).pop()
		k.push(Vector3(0, 0.44, 0)).sph(Vector3(0.62, 0.28, 0.74), 20, 10).pop()
		k.paint(d, 0.5).push(Vector3(0, 0.7, 0.05)).rbox(Vector3(0.84, 0.1, 0.56), 0.05, 2).pop()
		k.paint(e, 0.6).push(Vector3(0, 0.94, -0.44)).sph(Vector3(0.48, 0.34, 0.12), 16, 10).pop()
		for q in 3:
			for s: float in [-1.0, 1.0]:
				k.paint(Color("e8d23c"), 0.5).push(Vector3(s * 0.6, 0.46, -0.4 + q * 0.4)).sph(Vector3(0.05, 0.1, 0.13), 8, 6).pop()
		_bar(k, 1.0, 0.4, 0.34)


func _top_anakonda(k: MeshKit) -> void:
	var pts := []
	for i in 40:
		var a := i * 0.36
		pts.push_back(Vector3(cos(a) * (1.35 - i * 0.022), 0.16 + i * 0.026, sin(a) * (1.0 - i * 0.016)))
	k.paint(Color("2f8f5a"), 0.6).tube(pts, 0.24, 10)
	k.push(Vector3(0.1, 0.9, 0.2), Vector3.ZERO, Vector3.ONE * 0.95)
	_snake_head(k, Color("2f8f5a"), Color("cfe08a"))
	k.pop()


# --- Wolken --------------------------------------------------------------------------------------------------------

func _sternflug(o: Dictionary) -> void:
	for i in 2:
		var k := _new(o, "sternflug_car%d" % i)
		M._bogie(k)
		var c: Color = [Color("ffe07a"), Color("ffc4e1")][i]
		k.paint(c, 0.7, 0.18).push(Vector3(0, 0.5, 0.1), Vector3(-90, 0, 0)).prism(MeshKit.star(5, 0.92, 0.46), 0.26).pop()
		_face(k, Vector3(0, 0.72, 0.42), 0.17, 0.12)
		k.paint(Color("5a6fd0"), 0.5)
		for s: float in [-1.0, 1.0]:
			k.rod(Vector3(s * 0.2, 0.3, -0.06), Vector3(s * 0.9, 0.24, -0.06), 0.08, 8)
			_wing_seat(k, s * 1.0, 0.1, Color("5a6fd0"), c)
			k.paint(Color("5a6fd0"), 0.5)
		for q in 3:                                            # Schweif
			k.paint([Color("ff9ec4"), Color("ffe9a0"), Color("a7e6ff")][q], 0.6, 0.25).tube([Vector3(-0.2 + q * 0.2, 0.5, -0.5), Vector3(-0.24 + q * 0.24, 0.56, -0.95), Vector3(-0.28 + q * 0.28, 0.5, -1.3)], [0.09, 0.06, 0.01], 7)


func _top_sternflug(k: MeshKit) -> void:
	k.paint(Color("ffe07a"), 0.7, 0.2).push(Vector3(0, 1.0, 0.2)).prism(MeshKit.star(5, 1.05, 0.55), 0.4).pop()
	_face(k, Vector3(0, 1.08, 0.46), 0.2, 0.15, 0.22)
	for i in 4:
		k.paint([Color("ff9ec4"), Color("ffe9a0"), Color("a7e6ff"), Color("b48cf0")][i], 0.6, 0.25).tube([Vector3(-0.5, 1.2 - i * 0.22, 0), Vector3(-1.4, 1.3 - i * 0.26, -0.1), Vector3(-2.3, 1.0 - i * 0.2, -0.1)], [0.13, 0.1, 0.02], 7)


func _zeppelin(o: Dictionary) -> void:
	_hanger(o, "zeppelin", Color("f08aa8"))
	for i in 2:
		var k := _new(o, "zeppelin_car%d" % i)
		var c: Color = [Color("ffb3c7"), Color("a7d8f5")][i]
		for q in 8:                                          # gestreifter Ballonkörper
			var a := q * 45.0
			k.push(Vector3(0, -0.84, 0), Vector3(0, 0, a))
			k.paint(c if q % 2 == 0 else Color("fff3e0"), 0.5).tube([Vector3(0, 0.06, -1.2), Vector3(0, 0.34, -0.7), Vector3(0, 0.42, 0.1), Vector3(0, 0.3, 0.85), Vector3(0, 0.05, 1.25)], [0.06, 0.16, 0.2, 0.15, 0.06], 8)
			k.pop()
		k.paint(c, 0.5).push(Vector3(0, -0.84, 0)).sph(Vector3(0.44, 0.44, 1.15), 18, 12).pop()
		_face(k, Vector3(0, -0.78, 1.16), 0.15, 0.11, 0.14)
		for a: float in [0.0, 120.0, 240.0]:
			k.paint(GOLD, 0.5).push(Vector3(0, -0.84, -1.1), Vector3(0, 0, a)).push(Vector3(0, 0.36, 0)).sph(Vector3(0.05, 0.26, 0.2), 10, 6).pop().pop()
		k.paint(M.WOOD, 0.3).push(Vector3(0, -2.06, 0)).rbox(Vector3(1.2, 0.34, 1.9), 0.14, 3).pop()                 # Gondel
		k.paint(GOLD, 0.6).push(Vector3(0, -1.88, 0)).rbox(Vector3(1.26, 0.08, 1.96), 0.03, 1).pop()
		for x: float in [-0.5, 0.5]:
			for z: float in [-0.8, 0.8]:
				k.paint(M.CREAM, 0.3).rod(Vector3(x, -1.9, z), Vector3(x * 0.6, -1.1, z * 0.8), 0.025, 5)
		for z: float in [0.42, -0.4]:
			k.paint(Color("fff3e0"), 0.4).push(Vector3(0, -2.0, z)).rbox(Vector3(1.0, 0.14, 0.5), 0.05, 2).pop()
			k.push(Vector3(0, -1.72, z - 0.3)).rbox(Vector3(1.0, 0.5, 0.1), 0.04, 2).pop()


func _top_zeppelin(k: MeshKit) -> void:
	k.push(Vector3(0, 2.0, 0), Vector3(0, 62, 0), Vector3.ONE * 1.2)
	for q in 8:
		k.push(Vector3(0, -0.7, 0), Vector3(0, 0, q * 45.0))
		k.paint(Color("ffb3c7") if q % 2 == 0 else Color("fff3e0"), 0.5).tube([Vector3(0, 0.06, -1.2), Vector3(0, 0.34, -0.7), Vector3(0, 0.42, 0.1), Vector3(0, 0.3, 0.85), Vector3(0, 0.05, 1.25)], [0.06, 0.16, 0.2, 0.15, 0.06], 8)
		k.pop()
	_face(k, Vector3(0, -0.64, 1.16), 0.15, 0.11, 0.14)
	k.paint(M.WOOD, 0.3).push(Vector3(0, -1.32, 0)).rbox(Vector3(0.4, 0.24, 0.8), 0.08, 2).pop()
	k.pop()


func _pegasus(o: Dictionary) -> void:
	for i in 2:
		var k := _new(o, "pegasus_car%d" % i)
		var m: Color = [Color("ff9ec4"), Color("8fc8f5")][i]
		_steed(k, Color("fdfaff"), m, Color("ffffff"))
		_horse_head(k, Color("fdfaff"))
		k.paint(GOLD, 0.8, 0.2).push(Vector3(0, 1.66, 0.9), Vector3(38, 0, 0)).lathe([Vector2(0.05, 0), Vector2(0, 0.36)], 8).pop()
		_saddle(k, m)
		k.paint(m, 0.25).tube([Vector3(0, 0.9, -0.58), Vector3(0, 1.08, -0.9), Vector3(0, 0.72, -1.2)], [0.07, 0.14, 0.03], 8)
	var w := _new(o, "pegasus_wing")
	for i in 5:
		w.paint(Color("ffffff") if i % 2 == 0 else Color("efe9ff"), 0.2).push(Vector3(0.1 + i * 0.2, 0.06 + i * 0.05, -0.06 - i * 0.05), Vector3(0, -12 - i * 14, 14)).push(Vector3(0.12, 0, -0.26 - i * 0.05)).sph(Vector3(0.13, 0.035, 0.38 + i * 0.05), 10, 6).pop().pop()
	w.paint(Color("ffffff"), 0.2).tube([Vector3(0, 0, 0), Vector3(0.5, 0.18, 0.04), Vector3(1.0, 0.3, -0.1)], [0.1, 0.09, 0.05], 8)


func _top_pegasus(k: MeshKit) -> void:
	k.push(Vector3(0, -0.1, -0.1), Vector3(-26, 48, 0), Vector3.ONE * 1.25)
	_steed(k, Color("fdfaff"), Color("ff9ec4"), Color("ffffff"))
	_horse_head(k, Color("fdfaff"))
	k.paint(GOLD, 0.8, 0.2).push(Vector3(0, 1.66, 0.9), Vector3(38, 0, 0)).lathe([Vector2(0.05, 0), Vector2(0, 0.36)], 8).pop()
	for s: float in [-1.0, 1.0]:
		for i in 4:
			k.paint(Color("ffffff"), 0.2).push(Vector3(s * (0.24 + i * 0.16), 1.1 + i * 0.2, -0.1 - i * 0.08), Vector3(-20, s * -20, s * -30)).sph(Vector3(0.11, 0.05, 0.42), 10, 6).pop()
	k.pop()


# --- Unterwasser -----------------------------------------------------------------------------------------------------

func _welle(o: Dictionary) -> void:
	for i in 2:
		var k := _new(o, "welle_car%d" % i)
		var c: Color = [Color("ff8f7a"), Color("ffd84a")][i]
		var poly := PackedVector2Array()
		for j in 24:
			var a := TAU * j / 24.0
			poly.push_back(Vector2(sin(a) * 0.42, cos(a) * 1.25 + (0.16 if cos(a) > 0.7 else 0.0)))
		if Geometry2D.is_polygon_clockwise(poly):
			poly.reverse()
		k.paint(c, 0.8).push(Vector3(0, 0.16, 0), Vector3(90, 0, 0)).prism(poly, 0.13).pop()                           # Surfbrett
		k.paint(Color.WHITE, 0.7).push(Vector3(0, 0.235, 0)).rbox(Vector3(0.12, 0.02, 2.2), 0.01, 1).pop()
		for z: float in [-0.5, 0.45]:
			k.paint(Color("2fa8c8"), 0.6).push(Vector3(0, 0.24, z), Vector3(-90, 0, 0)).prism(MeshKit.star(5, 0.16, 0.07), 0.03).pop()
		k.paint(c.darkened(0.2), 0.5).push(Vector3(0, 0.0, -1.0)).sph(Vector3(0.03, 0.2, 0.16), 8, 6).pop()
		k.paint(M.DARK, 0.5).push(Vector3(0, 0.02, 0)).rbox(Vector3(0.3, 0.16, 0.9), 0.05, 1).pop()
		k.paint(Color("d8dde8"), 0.7).tube([Vector3(0.36, 0.2, -0.8), Vector3(0.46, 1.0, -0.6), Vector3(0.46, 1.0, 0.6), Vector3(0.36, 0.2, 0.8)], 0.045, 8)       # Haltestange
		for g: float in [-1.0, 1.0]:                                                                              # Gischt am Rand
			for q in 5:
				k.paint(Color.WHITE, 0.2).push(Vector3(g * (0.5 + 0.05 * sin(q * 2.0)), 0.08, -0.9 + q * 0.42)).ball(0.13 + 0.03 * sin(q * 3.0), 8).pop()


func _top_welle(k: MeshKit) -> void:
	for i in 7:                                                                 # brechende Welle
		var x := -1.5 + i * 0.5
		var h := 1.1 + 0.8 * sin((i + 0.5) / 7.0 * PI)
		k.paint([Color("2fa8c8"), Color("4fc4e0")][i % 2], 0.8).tube([Vector3(x, 0, -0.6), Vector3(x, h * 0.6, -0.6), Vector3(x, h, -0.2), Vector3(x, h * 0.86, 0.3)], [0.34, 0.3, 0.24, 0.14], 10)
		k.paint(Color.WHITE, 0.2).push(Vector3(x, h * 0.86, 0.36)).ball(0.2, 10).pop()
	k.paint(Color("ff8f7a"), 0.8).push(Vector3(0.1, 0.62, 0.5), Vector3(-16, 0, 20)).sph(Vector3(0.95, 0.08, 0.28), 18, 6).pop()
	k.paint(Color("8a6a4a"), 0.2).push(Vector3(0.1, 1.12, 0.52)).sph(Vector3(0.26, 0.34, 0.24), 14, 10).pop()                 # Seeotter surft
	k.push(Vector3(0.1, 1.56, 0.56)).ball(0.24, 16).pop()
	_face(k, Vector3(0.1, 1.62, 0.76), 0.1, 0.075, 0.1)


static func _shark(k: MeshKit, c: Color) -> void:
	k.paint(c, 0.6).push(Vector3(0, 0.62, 0.16)).sph(Vector3(0.52, 0.46, 0.86), 24, 14).pop()
	k.paint(Color("eef4fa"), 0.5).push(Vector3(0, 0.48, 0.2)).sph(Vector3(0.46, 0.36, 0.8), 20, 10).pop()
	k.paint(Color("7a2f3a"), 0.4).push(Vector3(0, 0.44, 0.76)).sph(Vector3(0.3, 0.12, 0.22), 14, 8).pop()
	k.paint(Color.WHITE, 0.6)
	for i in 7:
		var a := (i - 3) * 0.3
		k.push(Vector3(sin(a) * 0.32, 0.52, 0.72 + cos(a) * 0.24), Vector3(180, 0, 0)).lathe([Vector2(0.045, 0), Vector2(0, 0.1)], 5).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.33, 0.84, 0.62), 0.12)
		k.paint(c, 0.6).push(Vector3(s * 0.56, 0.44, 0.0), Vector3(0, s * 30, s * -24)).sph(Vector3(0.36, 0.05, 0.2), 12, 6).pop()
	k.push(Vector3(0, 1.1, -0.06), Vector3(-28, 0, 0)).sph(Vector3(0.05, 0.4, 0.26), 10, 8).pop()


func _hai(o: Dictionary) -> void:
	var c := Color("6f86a0")
	var k := _new(o, "hai_head")
	M._bogie(k)
	_shark(k, c)
	for i in 2:
		k = _new(o, "hai_car%d" % i)
		M._bogie(k)
		var e: Color = [c, Color("5a7088")][i]
		k.paint(e, 0.6).push(Vector3(0, 0.26, -0.1)).sph(Vector3(0.3, 0.2, 0.7), 16, 8).pop()
		for x: float in [-0.3, 0.3]:                                    # offene Schalensitze, kein Boden
			k.paint(Color("e0564a"), 0.5).push(Vector3(x, 0.56, -0.04)).rbox(Vector3(0.5, 0.14, 0.5), 0.07, 2).pop()
			k.push(Vector3(x, 0.92, -0.32), Vector3(-6, 0, 0)).rbox(Vector3(0.5, 0.74, 0.14), 0.07, 2).pop()
			k.paint(Color("ffd84a"), 0.5).tube([Vector3(x - 0.16, 1.24, -0.24), Vector3(x - 0.17, 0.98, 0.14), Vector3(x + 0.17, 0.98, 0.14), Vector3(x + 0.16, 1.24, -0.24)], 0.045, 7)
		k.paint(e, 0.6).push(Vector3(0, 1.42, -0.46), Vector3(-28, 0, 0)).sph(Vector3(0.05, 0.38, 0.24), 10, 8).pop()


func _top_hai(k: MeshKit) -> void:
	k.push(Vector3(0, 0.1, -0.1), Vector3(-10, 38, 0), Vector3.ONE * 1.35)
	_shark(k, Color("6f86a0"))
	k.paint(Color("6f86a0"), 0.6).tube([Vector3(0, 0.62, -0.5), Vector3(0.1, 0.62, -1.0), Vector3(0.3, 0.64, -1.3)], [0.3, 0.16, 0.08], 10)
	k.push(Vector3(0.36, 0.84, -1.42), Vector3(24, 0, 0)).sph(Vector3(0.05, 0.36, 0.14), 10, 8).pop()
	k.pop()


func _qualle(o: Dictionary) -> void:
	_hanger(o, "qualle", Color("b48cf0"))
	for i in 2:
		var k := _new(o, "qualle_car%d" % i)
		var c: Color = [Color("ff9ed2"), Color("a7b8ff")][i]
		_jelly(k, Vector3(0, -0.92, 0), 0.88, c)
		k.paint(Color("ffd9f0"), 0.4).push(Vector3(0, -2.0, 0)).cyl(0.7, 0.14, 0.05, 24).pop()                  # runde Sitzbank
		k.paint(c, 0.5).push(Vector3(0, -1.9, 0)).cyl(0.2, 0.9, 0.05, 14).pop()
		k.paint(GOLD, 0.7).push(Vector3(0, -1.34, 0)).torus(0.62, 0.035, 26, 6).pop()


static func _jelly(k: MeshKit, p: Vector3, r: float, c: Color) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * r)
	k.paint(c, 0.85, 0.22).lathe([Vector2(0.0, 0.0), Vector2(0.72, -0.04), Vector2(0.92, 0.0), Vector2(0.9, 0.24), Vector2(0.72, 0.56), Vector2(0.38, 0.76), Vector2(0, 0.82)], 26)
	for i in 9:
		var a := i * TAU / 9.0 + 0.35
		k.paint(c.lightened(0.3), 0.6, 0.35).push(Vector3(sin(a) * 0.86, 0.02, cos(a) * 0.86)).ball(0.09, 8).pop()
		k.paint(c.lightened(0.18), 0.7, 0.2).tube([Vector3(sin(a) * 0.84, 0, cos(a) * 0.84), Vector3(sin(a + 0.1) * 0.95, -0.4, cos(a + 0.1) * 0.95), Vector3(sin(a - 0.05) * 0.86, -0.8, cos(a - 0.05) * 0.86)], [0.045, 0.035, 0.012], 5)
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.24, 0.28, 0.84), 0.13)
		k.paint(PINKY, 0.4).push(Vector3(s * 0.44, 0.12, 0.8)).sph(Vector3(0.09, 0.05, 0.04), 8, 6).pop()
	M.smile(k, Vector3(0, 0.14, 0.92), 0.14, 0.022, 0.04)
	k.pop()


func _top_qualle(k: MeshKit) -> void:
	_jelly(k, Vector3(0, 1.0, 0), 1.0, Color("ff9ed2"))


# --- Dinoland -----------------------------------------------------------------------------------------------------------

func _libelle(o: Dictionary) -> void:
	_hanger(o, "libelle", Color("3fae9a"))
	for i in 2:
		var k := _new(o, "libelle_car%d" % i)
		var c: Color = [Color("3fae9a"), Color("e8a83c")][i]
		_dragonfly(k, c)
		_chair(k, -2.32, Color("c79a62"), c)
	var w := _new(o, "libelle_wing")
	for q in 2:
		w.paint(Color("c7f5ef"), 0.9, 0.12).push(Vector3(0.75, 0.02 + q * 0.03, 0.16 - q * 0.42), Vector3(0, 8 - q * 22, 0)).sph(Vector3(0.78, 0.015, 0.15), 16, 5).pop()
		w.paint(Color("6fc8b8"), 0.6).tube([Vector3(0, 0.02 + q * 0.03, 0.1 - q * 0.3), Vector3(0.8, 0.05 + q * 0.03, 0.18 - q * 0.38), Vector3(1.46, 0.03 + q * 0.03, 0.06 - q * 0.62)], [0.03, 0.02, 0.012], 5)


static func _dragonfly(k: MeshKit, c: Color) -> void:
	k.push(Vector3(0, 0.27, 0))
	k.paint(c, 0.6).push(Vector3(0, -0.82, 0.12)).sph(Vector3(0.22, 0.24, 0.34), 16, 10).pop()
	for i in 6:
		k.paint(c if i % 2 == 0 else c.darkened(0.18), 0.6).push(Vector3(0, -0.84 + i * 0.02, -0.3 - i * 0.22)).sph(Vector3(0.12 - i * 0.008, 0.12 - i * 0.008, 0.15), 10, 8).pop()
	k.paint(c.lightened(0.1), 0.5).push(Vector3(0, -0.8, 0.54)).ball(0.18, 14).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("c8413f"), 0.9).push(Vector3(s * 0.15, -0.74, 0.62)).ball(0.14, 14).pop()
		k.paint(Color.WHITE, 0.9).push(Vector3(s * 0.17, -0.69, 0.74)).ball(0.04, 7).pop()
	M.smile(k, Vector3(0, -0.88, 0.71), 0.07, 0.012, 0.02)
	k.pop()


func _top_libelle(k: MeshKit) -> void:
	k.push(Vector3(0, 2.1, 0.1), Vector3(-10, 40, 0), Vector3.ONE * 1.5)
	_dragonfly(k, Color("3fae9a"))
	for s: float in [-1.0, 1.0]:
		for q in 2:
			k.paint(Color("c7f5ef"), 0.9, 0.12).push(Vector3(s * 0.85, -0.6, 0.2 - q * 0.42), Vector3(0, s * (-8 + q * 22), s * 14)).sph(Vector3(0.78, 0.02, 0.17), 16, 5).pop()
	k.pop()
	k.paint(Color("6cc24a"), 0.3).tube([Vector3(0.1, 0, 0), Vector3(0.05, 0.5, 0), Vector3(0, 0.95, 0)], 0.05, 6)


func _steinzeit(o: Dictionary) -> void:
	for i in 2:
		var k := _new(o, "steinzeit_car%d" % i)
		var stone := Color("a8957c")
		for z: float in [-0.62, 0.62]:                          # Steinwalzen
			k.paint(stone, 0.12).push(Vector3(-0.62, 0.2, z), Vector3(0, 0, -90)).cyl(0.24, 1.24, 0.07, 14).pop()
			for s: float in [-1.0, 1.0]:
				k.paint(M.WOOD2, 0.2).push(Vector3(s * 0.64, 0.2, z), Vector3(0, 0, 90)).push(Vector3(0, -0.04, 0)).cyl(0.09, 0.08, 0.02, 10).pop().pop()
		for s: float in [-1.0, 1.0]:
			k.paint(M.WOOD, 0.2).push(Vector3(s * 0.58, 0.52, -0.95), Vector3(90, 0, 0)).cyl(0.13, 1.9, 0.04, 12).pop()
		k.paint([Color("d9b06a"), Color("b98a54")][i], 0.1).push(Vector3(0, 0.6, 0)).rbox(Vector3(1.06, 0.16, 1.6), 0.06, 2).pop()
		for z: float in [0.3, -0.38]:
			k.paint([Color("c8553d"), Color("3fae9a")][i], 0.12).push(Vector3(0, 0.78, z)).rbox(Vector3(0.96, 0.12, 0.46), 0.05, 2).pop()
			k.paint(M.WOOD, 0.2).push(Vector3(-0.5, 1.06, z - 0.3), Vector3(0, 0, -90)).cyl(0.09, 1.0, 0.03, 10).pop()
		for x: float in [-0.56, 0.56]:                         # Fellzelt auf Knochenstangen
			for z: float in [-0.85, 0.85]:
				k.paint(Color("f6ecd2"), 0.3).push(Vector3(x, 0.6, z)).cyl(0.045, 1.35, 0.02, 8).pop()
		k.paint([Color("eeb04a"), Color("d8a878")][i], 0.12).push(Vector3(0, 1.98, 0)).rbox(Vector3(1.36, 0.1, 1.98), 0.05, 2).pop()
		for q in 6:
			k.paint(Color("5a3a24"), 0.1).push(Vector3(sin(q * 2.4) * 0.45, 2.035, -0.75 + q * 0.3)).sph(Vector3(0.12, 0.02, 0.09), 8, 4).pop()


func _top_steinzeit(k: MeshKit) -> void:
	k.paint(Color("a8957c"), 0.12).push(Vector3(0, 0.85, -0.12), Vector3(90, 0, 0)).cyl(0.85, 0.34, 0.1, 22).pop()
	k.paint(M.WOOD2, 0.2).push(Vector3(0, 0.85, 0.2), Vector3(90, 0, 0)).cyl(0.18, 0.1, 0.03, 12).pop()
	for s: float in [-1.0, 1.0]:                                      # zwei Knochen über Kreuz
		k.push(Vector3(s * 1.45, 0.7, 0), Vector3(0, 0, s * 24))
		k.paint(Color("f6ecd2"), 0.35).push(Vector3(0, -0.55, 0)).cyl(0.11, 1.1, 0.03, 10).pop()
		for y: float in [-0.6, 0.6]:
			for g: float in [-1.0, 1.0]:
				k.push(Vector3(g * 0.12, y, 0)).ball(0.16, 10).pop()
		k.pop()


static func _thunder_head(k: MeshKit) -> void:
	var c := Color("5f6f9a")
	k.paint(c, 0.4).push(Vector3(0, 0.76, 0.1)).sph(Vector3(0.6, 0.52, 0.66), 24, 14).pop()
	k.push(Vector3(0, 0.62, 0.66)).sph(Vector3(0.42, 0.3, 0.42), 18, 10).pop()
	k.paint(Color("ffb04a"), 0.5, 0.1).push(Vector3(0, 0.44, 0.5)).sph(Vector3(0.4, 0.2, 0.5), 16, 8).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.3, 1.0, 0.52), 0.17)
		k.paint(Color("f6ecd2"), 0.4).tube([Vector3(s * 0.3, 1.14, 0.2), Vector3(s * 0.5, 1.5, 0.4), Vector3(s * 0.46, 1.76, 0.72)], [0.12, 0.08, 0.012], 8)
		k.paint(M.DARK, 0.4).push(Vector3(s * 0.13, 0.74, 1.05)).ball(0.045, 6).pop()
	k.paint(Color("f6ecd2"), 0.4).push(Vector3(0, 0.84, 0.94), Vector3(-34, 0, 0)).lathe([Vector2(0.1, 0), Vector2(0, 0.32)], 8).pop()
	for i in 7:                                                          # Nackenschild mit Blitzen
		var a := (i - 3) * 0.42
		k.paint(Color("ff7a2b"), 0.5, 0.25).push(Vector3(sin(a) * 0.72, 0.94 + cos(a) * 0.5, -0.24), Vector3(0, 0, rad_to_deg(-a))).lathe([Vector2(0.14, 0), Vector2(0, 0.36)], 6).pop()
	k.paint(c.darkened(0.1), 0.4).push(Vector3(0, 0.92, -0.28)).sph(Vector3(0.76, 0.6, 0.14), 20, 10).pop()


func _donnerechse(o: Dictionary) -> void:
	var c := Color("5f6f9a")
	var k := _new(o, "donnerechse_head")
	M._bogie(k)
	_thunder_head(k)
	for i in 2:
		k = _new(o, "donnerechse_car%d" % i)
		M._bogie(k)
		var e: Color = [c, Color("51608a")][i]
		k.paint(e, 0.4).push(Vector3(0, 0.48, 0)).rbox(Vector3(1.16, 0.56, 1.4), 0.26, 3).pop()
		k.paint(Color("ffb04a"), 0.4).push(Vector3(0, 0.78, 0.05)).rbox(Vector3(0.88, 0.1, 0.66), 0.05, 2).pop()
		k.paint(e, 0.4).push(Vector3(0, 0.98, -0.52)).rbox(Vector3(1.06, 0.6, 0.24), 0.12, 3).pop()
		for x: float in [-0.34, 0.0, 0.34]:                             # Rückenplatten
			k.paint(Color("ff7a2b"), 0.5, 0.25).push(Vector3(x, 1.24, -0.54), Vector3(-10, 0, -x * 40)).lathe([Vector2(0.15, 0), Vector2(0.12, 0.16), Vector2(0, 0.46 - absf(x) * 0.4)], 6).pop()
		for s: float in [-1.0, 1.0]:                                      # Blitz an der Seite
			k.paint(GOLD, 0.6, 0.35).push(Vector3(s * 0.6, 0.5, 0.1), Vector3(0, 90, 0)).prism(PackedVector2Array([Vector2(-0.06, -0.2), Vector2(0.12, 0.02), Vector2(0.02, 0.02), Vector2(0.1, 0.2), Vector2(-0.12, -0.02), Vector2(-0.02, -0.02)]), 0.05).pop()
			k.paint(e.darkened(0.12), 0.4).push(Vector3(s * 0.56, 0.24, 0.34)).sph(Vector3(0.12, 0.16, 0.18), 10, 8).pop()
		_bar(k, 1.14, 0.44, 0.38)


func _top_donnerechse(k: MeshKit) -> void:
	k.push(Vector3(0, -0.1, 0.1), Vector3(-6, 0, 0), Vector3.ONE * 1.45)
	_thunder_head(k)
	k.pop()


# --- Halloweenland -----------------------------------------------------------------------------------------------------

func _kuerbis(o: Dictionary) -> void:
	var k := _new(o, "kuerbis_head")                 # großer Kürbis grinst voraus
	M._bogie(k)
	k.push(Vector3(0, 0.12, 0.05), Vector3(-6, 0, 0))
	SK.pumpkin(k, Vector3.ZERO, 0.86, SK.ORANGE, 4)
	k.pop()
	for i in 2:
		k = _new(o, "kuerbis_car%d" % i)
		M._bogie(k)
		var c: Color = [SK.ORANGE, SK.GOLD][i]
		for q in 14:
			var a := TAU * q / 14.0
			var e := Vector3(sin(a) * 0.62, 0, cos(a) * 0.74)
			k.paint(c if q % 2 else c.darkened(0.10), 0.45)
			SK.hose(k, [e * 0.66 + Vector3(0, 0.16, 0), e * 0.96 + Vector3(0, 0.30, 0), e + Vector3(0, 0.56, 0), e * 0.88 + Vector3(0, 0.78, 0)], [0.10, 0.17, 0.17, 0.07], 7, 2)
		k.paint(SK.PLUM, 0.3).push(Vector3(0, 0.42, 0.02)).rbox(Vector3(0.92, 0.14, 0.80), 0.06, 2).pop()
		k.push(Vector3(0, 0.92, -0.46), Vector3(-8, 0, 0)).rbox(Vector3(0.98, 0.84, 0.20), 0.10, 3).pop()
		k.paint(SK.STEM, 0.2)                          # Ranke hinten hoch
		SK.hose(k, [Vector3(0, 0.95, -0.62), Vector3(0.06, 1.42, -0.62), Vector3(0.22, 1.56, -0.55)], [0.09, 0.07, 0.08], 7)
		for g: float in [-1.0, 1.0]:
			SK.ell(k, Vector3(g * 0.24, 1.32, -0.62), Vector3(0.22, 0.04, 0.14), Color("7cb33a"), Vector3(0, g * 20, g * 16), 9)
		_bar(k, 1.10, 0.42, 0.40)


func _top_kuerbis(k: MeshKit) -> void:
	SK.pumpkin(k, Vector3(0, 0, 0.1), 1.12, SK.ORANGE, 2)
	SK.hat(k, Vector3(-0.05, 1.42, 0.05), 0.46, SK.NIGHT, SK.GOLD, 1.0, Vector3(-4, 0, 9))


func _fleder(o: Dictionary) -> void:
	_hanger(o, "fleder", SK.PLUM)
	for i in 2:
		var k := _new(o, "fleder_car%d" % i)
		var c: Color = [SK.PLUM, SK.TEAL][i]
		SK.bat(k, Vector3(0, -0.62, 0.10), 1.02, c, false)
		_chair(k, -2.32, SK.ORANGE, c)
	var w := _new(o, "fleder_wing")
	SK.bat_wing(w, 1.0, 1.15, SK.PLUM.lightened(0.08), Vector3.ZERO)


func _top_fleder(k: MeshKit) -> void:
	SK.bat(k, Vector3(0, 1.05, 0.1), 1.9, SK.PLUM, true)


## Besen mit zwei Sätteln, vorn sitzt eine Katze oder Eule
func _hexe(o: Dictionary) -> void:
	for i in 2:
		var k := _new(o, "hexe_car%d" % i)
		M._bogie(k)
		k.paint(SK.GOLD, 0.7).rod(Vector3(0, 0.2, 0.35), Vector3(0, 0.80, 0.35), 0.07, 8).rod(Vector3(0, 0.2, -0.45), Vector3(0, 0.76, -0.45), 0.07, 8)
		SK.broom(k, Vector3(0, 0.90, 1.12), Vector3(0, 0.76, -1.50), 0.085, Color("8a5a3c"), [SK.GOLD, SK.PINK][i])
		for z: float in [0.16, -0.46]:
			k.paint([SK.PLUM, SK.RUSTY][i], 0.25).push(Vector3(0, 0.93, z)).sph(Vector3(0.24, 0.09, 0.26), 13, 7).pop()
			k.push(Vector3(0, 1.10, z - 0.27), Vector3(-12, 0, 0)).rbox(Vector3(0.38, 0.42, 0.08), 0.04, 2).pop()
			k.paint(SK.GOLD, 0.7).rod(Vector3(-0.24, 1.16, z + 0.30), Vector3(0.24, 1.16, z + 0.30), 0.03, 6).rod(Vector3(0, 0.9, z + 0.30), Vector3(0, 1.16, z + 0.30), 0.026, 6)
		if i == 0:
			SK.cat(k, Vector3(0, 0.90, 0.86), 0.50, SK.INK, 0)
			SK.hat(k, Vector3(0, 1.62, 0.89), 0.12, SK.PLUM, SK.ORANGE, 1.0, Vector3(-6, 0, -10))
		else:
			SK.owl(k, Vector3(0, 0.92, 0.86), 0.62, Color("a8744c"))


func _top_hexe(k: MeshKit) -> void:
	SK.hat(k, Vector3(0, 0.05, 0), 1.25, SK.NIGHT, SK.ORANGE)
	k.push(Vector3(0, 0.62, 0.95), Vector3(0, 90, 14))
	SK.broom(k, Vector3(0, 0, 1.25), Vector3(0, 0, -1.25), 0.075, Color("8a5a3c"), SK.GOLD)
	k.pop()


# --- Weihnachtswunderland -------------------------------------------------------------------------------------------------

func _xsled(o: Dictionary) -> void:
	var k := _new(o, "xsled_head")                   # zwei Rentiere ziehen
	M._bogie(k)
	k.paint(GOLD, 0.7).rod(Vector3(0, 0.2, 0.2), Vector3(0, 0.5, 0.2), 0.08, 8).rod(Vector3(-0.42, 0.5, 0.2), Vector3(0.42, 0.5, 0.2), 0.06, 7)
	for g: float in [-1.0, 1.0]:
		XK.deer(k, Vector3(g * 0.40, 0.16, 0.10), 0.82, 0.0, XK.FUR.lightened(0.10 * float(g > 0.0)), XK.RED if g < 0.0 else XK.INK, 1.0)
	k.paint(XK.RED, 0.3).rod(Vector3(-0.40, 0.92, -0.45), Vector3(0, 0.62, -0.95), 0.03, 5).rod(Vector3(0.40, 0.92, -0.45), Vector3(0, 0.62, -0.95), 0.03, 5)
	for i in 2:
		k = _new(o, "xsled_car%d" % i)
		M._bogie(k)
		var c: Color = [XK.RED, XK.GREEN][i]
		for g: float in [-1.0, 1.0]:
			k.paint(GOLD, 0.8)
			SK.hose(k, [Vector3(g * 0.44, 0.22, -0.80), Vector3(g * 0.44, 0.17, -0.5), Vector3(g * 0.44, 0.17, 0.55), Vector3(g * 0.44, 0.27, 0.86), Vector3(g * 0.44, 0.50, 0.90), Vector3(g * 0.44, 0.56, 0.74)], 0.040, 7)
			k.paint(c, 0.5).push(Vector3(g * 0.56, 0.08, -0.02), Vector3(0, 90, 0)).prism(PackedVector2Array([Vector2(0.74, 0.20), Vector2(-0.68, 0.20), Vector2(-0.86, 0.48), Vector2(-0.74, 0.70), Vector2(-0.36, 0.58), Vector2(0.18, 0.62), Vector2(0.52, 1.10), Vector2(0.78, 1.06)]), 0.09).pop()
			XK.star(k, Vector3(g * 0.615, 0.48, 0.10), 0.15, Vector3(0, g * 90, 0), GOLD, 0.3)
		k.paint(c.darkened(0.12), 0.3).push(Vector3(0, 0.27, 0)).rbox(Vector3(1.10, 0.10, 1.4), 0.03, 1).pop().push(Vector3(0, 0.50, 0.74), Vector3(-24, 0, 0)).rbox(Vector3(1.12, 0.46, 0.09), 0.03, 1).pop()
		k.paint(XK.CREAM, 0.2).push(Vector3(0, 0.42, 0.02)).rbox(Vector3(0.98, 0.14, 0.74), 0.06, 2).pop()
		k.paint([XK.GREEN, XK.RED][i], 0.2).push(Vector3(0, 0.90, -0.46), Vector3(-8, 0, 0)).rbox(Vector3(1.0, 0.82, 0.18), 0.09, 3).pop()
		k.paint(XK.ICING, 0.15).push(Vector3(0, 1.32, -0.53)).rbox(Vector3(1.08, 0.16, 0.24), 0.08, 2).pop()
		if i == 0:                                    # hinten drauf ein Sack oder Pakete
			XK.ell(k, Vector3(0, 0.88, -0.74), Vector3(0.40, 0.46, 0.24), Color("a8744c"), Vector3.ZERO, 13, 0.1)
		else:
			XK.gift(k, Vector3(0, 0.55, -0.76), Vector3(0.62, 0.50, 0.34), XK.BLUE, GOLD, 0.0)
		_bar(k, 1.10, 0.42, 0.40)


func _top_xsled(k: MeshKit) -> void:
	XK.santa(k, Vector3(0, -0.1, 0.15), 0.98, 1, 0.0, false, false)


## bunter Kreisel mit drei Plätzen, dreht sich um sich selbst
func _xtop(o: Dictionary) -> void:
	for i in 2:
		var k := _new(o, "xtop_car%d" % i)
		var c: Color = [XK.BLUE, XK.RED][i]
		M._bogie(k)
		k.paint(GOLD, 0.7).push(Vector3(0, 0.14, 0)).cyl(0.16, 0.16, 0.03, 14).pop()
		k.paint(c, 0.75).push(Vector3(0, 0.24, 0)).lathe([Vector2(0.16, 0), Vector2(0.55, 0.12), Vector2(0.92, 0.38), Vector2(0.94, 0.56), Vector2(0.80, 0.62), Vector2(0.74, 0.40), Vector2(0, 0.30)], 30).pop()
		k.paint(GOLD, 0.8).push(Vector3(0, 0.70, 0)).torus(0.92, 0.060, 30, 8).pop()
		for q in 8:
			var a := TAU * q / 8.0
			XK.star(k, Vector3(sin(a) * 0.70, 0.44, cos(a) * 0.70), 0.14, Vector3(38, rad_to_deg(a), 0), XK.ICING if q % 2 else GOLD, 0.2)
		k.paint(XK.CREAM, 0.3)
		for a: float in [0.0, 2.1, -2.1]:
			k.push(Vector3(sin(a) * 0.5, 0.62, cos(a) * 0.5), Vector3(0, rad_to_deg(a), 0)).rbox(Vector3(0.5, 0.1, 0.36), 0.05, 2).pop()
		XK.striped(k, [Vector3(0, 0.55, 0), Vector3(0, 1.0, 0), Vector3(0, 1.45, 0)], 0.065, c, XK.ICING, 5, 9)      # Griff in der Mitte
		k.paint(GOLD, 0.8).push(Vector3(0, 1.10, 0)).torus(0.24, 0.035, 18, 6).pop().push(Vector3(0, 1.52, 0)).ball(0.13, 12).pop()


func _top_xtop(k: MeshKit) -> void:
	k.push(Vector3(0, -0.1, 0), Vector3(0, 0, 12))
	k.paint(XK.BLUE, 0.75).lathe([Vector2(0, 0), Vector2(0.22, 0.12), Vector2(1.05, 0.95), Vector2(1.10, 1.22), Vector2(0.62, 1.50), Vector2(0, 1.58)], 32)
	k.paint(GOLD, 0.8).push(Vector3(0, 1.10, 0)).torus(1.10, 0.085, 34, 8).pop()
	for q in 9:
		var a := TAU * q / 9.0
		XK.star(k, Vector3(sin(a) * 0.80, 0.70, cos(a) * 0.80), 0.22, Vector3(42, rad_to_deg(a), 0), XK.ICING if q % 2 else GOLD, 0.25)
	XK.striped(k, [Vector3(0, 1.55, 0), Vector3(0, 1.95, 0), Vector3(0, 2.35, 0)], 0.10, XK.RED, XK.ICING, 5, 10)
	k.paint(GOLD, 0.8).push(Vector3(0, 2.42, 0)).ball(0.19, 14).pop()
	k.pop()


## Sitz an einer Zuckerstange, die oben über die Schiene greift
func _xcane(o: Dictionary) -> void:
	_hanger(o, "xcane", XK.RED)
	for i in 2:
		var k := _new(o, "xcane_car%d" % i)
		var c: Color = [XK.RED, XK.GREEN][i]
		for g: float in [-1.0, 1.0]:
			XK.striped(k, [Vector3(g * 0.10, -0.25, 0), Vector3(g * 0.46, -0.42, -0.05), Vector3(g * 0.62, -0.95, -0.12), Vector3(g * 0.62, -1.60, -0.20), Vector3(g * 0.60, -2.25, -0.26)], 0.075, c, XK.ICING, 11, 9)
		XK.bell(k, Vector3(0, -0.62, 0.08), 0.24)
		k.paint(XK.RED if i else XK.GREEN, 0.3)
		for g: float in [-1.0, 1.0]:
			SK.hose(k, [Vector3(0, -0.34, 0.12), Vector3(g * 0.26, -0.18, 0.14), Vector3(g * 0.42, -0.34, 0.14), Vector3(g * 0.22, -0.42, 0.14), Vector3(0, -0.36, 0.12)], 0.060, 7, 3)
		_chair(k, -2.32, c, XK.CREAM)


func _top_xcane(k: MeshKit) -> void:
	XK.cane(k, Vector3(-0.35, -0.2, 0.1), 2.7, 0.21, 0.0, XK.RED, 8.0)
	XK.cane(k, Vector3(0.35, -0.2, 0.0), 2.7, 0.21, 180.0, XK.GREEN, 8.0)
	for g: float in [-1.0, 1.0]:
		k.paint(GOLD, 0.6)
		SK.hose(k, [Vector3(0, 0.62, 0.36), Vector3(g * 0.52, 1.0, 0.38), Vector3(g * 0.86, 0.72, 0.38), Vector3(g * 0.46, 0.46, 0.38), Vector3(0, 0.60, 0.36)], 0.12, 8, 3)
	XK.ell(k, Vector3(0, 0.62, 0.40), Vector3(0.20, 0.18, 0.18), GOLD, Vector3.ZERO, 12, 0.6)
