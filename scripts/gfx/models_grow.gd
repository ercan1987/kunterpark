class_name ModelsGrow
extends RefCounted
## Was Super und Mega an den Bahnen wachsen lässt. grow_<bahn>_2 kommt mit Super dazu, grow_<bahn>_3 mit Mega
## obendrauf (steht die Bahn in SWAP, ersetzt es das Super-Teil). grow_…_on hängt an einem bewegten Teil, siehe ON.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const ON := {"frog": "", "jelly": "jelly_top", "balloons": "balloons_top", "giraffe": "giraffe_head", "bees": "bees_hive", "octo": "octo_body",
	"floe": "floe_mid", "lily": "lily_mid", "dream": "dream_mid", "disco": "disco_plate", "space": "space_wheel", "panda": "panda_gondola", "cups": "cups_plate"}
const SWAP := ["cups", "bumper", "coaster", "mono", "river"]
const STONE := Color("d9cbb4")
const SNOW := Color("eef4fb")
const ICE := Color("a9d4ea")
const SEA := Color("6fb4cf")
const TEAL := Color("4c9497")
const NIGHT := Color("5a4a80")
const LAVA := Color("e8703a")


# --- Bausteine ---------------------------------------------------------------------------

static func _ball(k: MeshKit, p: Vector3, r: float, c: Color, gloss := 0.2, glow := 0.0, seg := 9) -> void:
	k.paint(c, gloss, glow).push(p).ball(r, seg).pop()


static func _egg(k: MeshKit, p: Vector3, r: Vector3, c: Color, rot := Vector3.ZERO, gloss := 0.2, glow := 0.0, seg := 10) -> void:
	k.paint(c, gloss, glow).push(p, rot).sph(r, seg, maxi(5, seg * 2 / 3)).pop()


static func _bulb(k: MeshKit, p: Vector3, r := 0.075) -> void:
	k.paint(F.GLOW, 0.6, 1.6).push(p).sph(Vector3.ONE * r, 6, 4).pop()


static func _bulbs(k: MeshKit, c: Vector3, r: float, n: int, s := 0.08) -> void:
	for i in n:
		var a := TAU * i / n
		_bulb(k, c + Vector3(cos(a) * r, 0, sin(a) * r), s)


static func _line(k: MeshKit, a: Vector3, b: Vector3, sag := 0.5) -> void:
	UpgradeKit._garland(k, a, b, sag)


static func _flag(k: MeshKit, p: Vector3, c: Color, s := 1.0) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	F._pennant(k, Vector3.ZERO, c)
	k.pop()


## Zeltdach mit Saum, Lichtern und Spitze.
static func _tent(k: MeshKit, p: Vector3, r: float, h: float, c1: Color, c2: Color, n := 12, tip := 0.8) -> void:
	k.push(p)
	F._dome(k, r, h, 0.0, c1, c2, n)
	F._bulb_ring(k, r + 0.09, 0.05, n * 2, 0.07)
	if tip > 0.0:
		F._finial(k, h - 0.05, tip)
	k.pop()


## Türmchen mit Fenstern unter einem Zeltdach.
static func _cupola(k: MeshKit, p: Vector3, r: float, h: float, c1: Color, c2: Color, n := 10) -> void:
	k.push(p)
	F._lantern(k, r, 0.0, h, n)
	k.pop()
	_tent(k, p + Vector3(0, h + 0.05, 0), r * 1.32, r * 1.25, c1, c2, n, minf(1.0, 0.45 + r * 0.35))


## Runder Turm: Mauer, leuchtende Fenster, Zinnen, Dach, Fahne.
static func _turret(k: MeshKit, p: Vector3, r: float, h: float, wall: Color, roof: Color, roof_h := 2.2, flag := Color.TRANSPARENT) -> void:
	k.push(p)
	k.paint(wall, 0.15).lathe([Vector2(r * 1.18, 0), Vector2(r * 1.18, 0.18), Vector2(r, 0.3), Vector2(r * 0.94, h - 0.35), Vector2(r * 1.16, h - 0.12), Vector2(r * 1.16, h + 0.1), Vector2(0, h + 0.1)], 16)
	k.paint(F.GOLD, 0.7).push(Vector3(0, h - 0.4, 0)).torus(r * 0.98, 0.045, 18, 5).pop()
	for j in maxi(1, int(h / 1.7)):
		for i in 4:
			var a := TAU * (i + 0.25 * (j % 2) * 2.0) / 4.0
			k.push(Vector3(sin(a) * r * 0.95, 0.95 + j * 1.55, cos(a) * r * 0.95), Vector3(0, rad_to_deg(a), 0))
			k.paint(F.CREAM, 0.2).push(Vector3(0, 0, -0.01)).sph(Vector3(r * 0.30, 0.36, 0.05), 9, 6).pop()
			k.paint(F.GLOW, 0.5, 1.2).push(Vector3(0, 0, 0.03)).sph(Vector3(r * 0.22, 0.28, 0.04), 9, 6).pop()
			k.pop()
	if roof_h > 0.0:
		k.paint(roof, 0.25).push(Vector3(0, h + 0.05, 0)).lathe([Vector2(r * 1.42, 0), Vector2(r * 1.0, roof_h * 0.28), Vector2(r * 0.46, roof_h * 0.66), Vector2(0.02, roof_h)], 16).pop()
		k.paint(roof.darkened(0.25), 0.1).push(Vector3(0, h + 0.05, 0)).lathe([Vector2(0, -0.01), Vector2(r * 1.42, 0.0)], 16).pop()
		_ball(k, Vector3(0, h + roof_h + 0.05, 0), 0.12, F.GOLD, 0.8)
		if flag.a > 0.0:
			F._pennant(k, Vector3(0, h + roof_h + 0.05, 0), flag)
	k.pop()


## Zwiebelkuppel auf schlankem Turm.
static func _onion(k: MeshKit, p: Vector3, r: float, h: float, c: Color, wall := Color("fbeed3")) -> void:
	_turret(k, p, r, h, wall, c, 0.0)
	k.push(p + Vector3(0, h + 0.1, 0))
	k.paint(c, 0.5).lathe([Vector2(r * 0.92, 0), Vector2(r * 1.32, r * 0.55), Vector2(r * 1.34, r * 0.95), Vector2(r * 0.95, r * 1.6), Vector2(r * 0.34, r * 2.1), Vector2(r * 0.12, r * 2.5), Vector2(0, r * 2.7)], 18)
	k.paint(F.GOLD, 0.85).push(Vector3(0, 0.03, 0)).torus(r * 0.98, 0.07, 20, 6).pop()
	_ball(k, Vector3(0, r * 2.75, 0), 0.11, F.GOLD, 0.8)
	k.paint(F.GOLD, 0.85).push(Vector3(0, r * 2.75 + 0.32, 0)).prism(_crescent(0.2), 0.05).pop()
	k.pop()


static func _crescent(r: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in 13:
		var a := lerpf(-2.2, 2.2, i / 12.0) + PI
		o.push_back(Vector2(cos(a), sin(a)) * r)
	for i in 11:
		var a := lerpf(1.95, -1.95, (i + 0.5) / 11.0) + PI
		o.push_back(Vector2(cos(a) * 0.74 + 0.36, sin(a) * 0.80) * r)
	return o


## Säulengang im Kreis mit Bögen und Lichtern.
static func _colonnade(k: MeshKit, c: Vector3, r: float, n: int, h: float, col: Color, skip := []) -> void:
	for i in n:
		var a := TAU * i / n + PI * 0.5
		var d := Vector3(cos(a), 0, sin(a))
		if not i in skip:
			k.paint(F.CREAM, 0.25).push(c + d * r).lathe([Vector2(0.24, 0), Vector2(0.24, 0.14), Vector2(0.14, 0.26), Vector2(0.115, h - 0.3), Vector2(0.2, h - 0.12), Vector2(0.2, h), Vector2(0, h)], 10).pop()
			k.paint(col, 0.4).push(c + d * r + Vector3(0, h * 0.42, 0)).torus(0.15, 0.05, 10, 5).pop()
		for j in 5:
			var b := a + TAU / n * (j + 0.5) / 5.0
			_bulb(k, c + Vector3(cos(b) * r, h - 0.16 + absf(j - 2.0) * -0.09 + 0.12, sin(b) * r), 0.06)
	k.paint(F.CREAM, 0.25).push(c + Vector3(0, h + 0.08, 0)).torus(r, 0.13, 48, 6).pop()
	k.paint(col, 0.4).push(c + Vector3(0, h + 0.24, 0)).torus(r, 0.07, 48, 6).pop()


## Rechteckiges Stoffdach, geschwungen, mit Borte und Lichterkante. h = Firsthöhe über dem Rand.
static func _canopy(k: MeshKit, c: Vector3, sx: float, sz: float, h: float, c1: Color, c2: Color, n := 12) -> void:
	k.push(c)
	var w := sx / n
	for i in n:
		var col := c1 if i % 2 == 0 else c2
		var x0 := -sx * 0.5 + i * w
		for layer in 2:
			var first := k.v.size()
			for j in 13:
				var t := j / 12.0 * 2.0 - 1.0
				var y := h * pow(1.0 - absf(t), 1.35)
				for e in 3:
					k.paint(col if layer == 0 else col.darkened(0.14), 0.12)
					k._vert(Vector3(x0 + e * 0.5 * w, y + sin(e * 0.5 * PI) * 0.04 - layer * 0.04, t * sz * 0.5), Vector3((e * 0.5 - 0.5) * 0.4, 1.0, t * h / sz * 2.4).normalized() * (1.0 if layer == 0 else -1.0))
			k._grid(first, 3, 13)
		for s: float in [-1.0, 1.0]:
			k.paint(c2 if i % 2 == 0 else c1, 0.12).push(Vector3(x0 + w * 0.5, -0.05, s * sz * 0.5)).sph(Vector3(w * 0.52, 0.24, 0.035), 7, 6).pop()
			_bulb(k, Vector3(x0 + w * 0.5, 0.04, s * (sz * 0.5 + 0.04)), 0.065)
	for s: float in [-1.0, 1.0]:
		k.paint(F.TIMBER.lightened(0.15), 0.2).rod(Vector3(-sx * 0.5, 0, s * sz * 0.5), Vector3(sx * 0.5, 0, s * sz * 0.5), 0.05, 6)
		_ball(k, Vector3(s * sx * 0.5, h + 0.06, 0), 0.17, F.GOLD, 0.8)
	k.paint(F.GOLD, 0.8).rod(Vector3(-sx * 0.5, h + 0.02, 0), Vector3(sx * 0.5, h + 0.02, 0), 0.06, 7)
	k.pop()


static func _post(k: MeshKit, p: Vector3, h: float, r := 0.11, c := Color("fbeed3"), band := Color("e9b34a")) -> void:
	k.paint(c, 0.25).push(p).lathe([Vector2(r * 2.0, 0), Vector2(r * 2.0, 0.14), Vector2(r * 1.2, 0.26), Vector2(r, h - 0.2), Vector2(r * 1.7, h), Vector2(0, h)], 10).pop()
	k.paint(band, 0.6).push(p + Vector3(0, h * 0.5, 0)).torus(r * 1.15, 0.04, 10, 5).pop()


static func _rock(k: MeshKit, p: Vector3, s: Vector3, c: Color, seed_ := 1) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in 5:
		var q := Vector3(rng.randf_range(-0.5, 0.5) * s.x, rng.randf_range(0.1, 0.55) * s.y, rng.randf_range(-0.5, 0.5) * s.z)
		_egg(k, p + q, s * rng.randf_range(0.34, 0.6), c.darkened(rng.randf() * 0.12), Vector3(rng.randf() * 40, rng.randf() * 90, rng.randf() * 40), 0.05, 0.0, 7)


static func _bush(k: MeshKit, p: Vector3, s: float, bloom := Color.TRANSPARENT, c := Color("6f9f55")) -> void:
	for i in 4:
		var a := i * 2.4
		_egg(k, p + Vector3(cos(a) * 0.24, 0.26 + 0.1 * (i % 2), sin(a) * 0.24) * s, Vector3(0.34, 0.32, 0.34) * s, c.lightened(0.06 * (i % 3)), Vector3.ZERO, 0.05, 0.0, 7)
	if bloom.a > 0.0:
		for i in 9:
			var a := i * 2.4
			k.paint(bloom if i % 3 else F.CREAM, 0.15).push(p + Vector3(cos(a) * 0.46, 0.30 + (i % 4) * 0.1, sin(a) * 0.46) * s).sph(Vector3.ONE * 0.075 * s, 5, 3).pop()


static func _fir(k: MeshKit, p: Vector3, s: float, snow := false) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(Color("7d5940"), 0.1).cyl(0.13, 0.5, 0.02, 6)
	for i in 4:
		var r := 0.85 - i * 0.18
		k.paint(Color("4b8259").lerp(Color("8fb566"), i * 0.2), 0.05).push(Vector3(0, 0.34 + i * 0.48, 0), Vector3(0, i * 25, 0)).lathe([Vector2(r * 0.55, 0.06), Vector2(r, 0.0), Vector2(r * 0.42, 0.40), Vector2(0.0, 0.8)], 9).pop()
		if snow:
			k.paint(SNOW, 0.1).push(Vector3(0, 0.40 + i * 0.48, 0), Vector3(0, i * 25, 0)).lathe([Vector2(r * 0.80, 0.06), Vector2(r * 0.40, 0.40), Vector2(0.0, 0.78)], 9).pop()
	k.pop()


static func _palm(k: MeshKit, p: Vector3, h: float, lean := 0.4, turn := 0.0) -> void:
	k.push(p, Vector3(0, turn, 0))
	k.paint(Color("a9805a"), 0.1).tube([Vector3.ZERO, Vector3(lean * 0.25, h * 0.4, 0), Vector3(lean * 0.65, h * 0.75, 0), Vector3(lean, h, 0)], [0.2, 0.15, 0.12, 0.11], 7, false)
	for i in 8:
		var a := TAU * i / 8 + 0.2
		var d := Vector3(cos(a), 0, sin(a))
		var pts := [Vector3(lean, h, 0), Vector3(lean, h + 0.28, 0) + d * 0.5, Vector3(lean, h + 0.18, 0) + d * 1.0, Vector3(lean, h - 0.3, 0) + d * 1.42]
		for j in 3:
			var q: Vector3 = (pts[j] + pts[j + 1]) * 0.5
			var t: Vector3 = (pts[j + 1] - pts[j])
			k.paint(F.PINE.lightened(0.05 + 0.08 * (i % 2)), 0.1).push(q, Vector3(rad_to_deg(-asin(t.normalized().y)), rad_to_deg(atan2(t.x, t.z)), 0)).sph(Vector3(0.2 - j * 0.04, 0.035, t.length() * 0.62), 6, 4).pop()
	for i in 3:
		_ball(k, Vector3(lean + cos(i * 2.1) * 0.14, h - 0.06, sin(i * 2.1) * 0.14), 0.11, Color("8d6446"), 0.2, 0.0, 7)
	k.pop()


## Riesenblume: Stiel, Blätter, Blüte schaut nach vorne oben.
static func _flower(k: MeshKit, p: Vector3, h: float, r: float, c: Color, turn := 0.0, mid := Color("f3c763"), petals := 9) -> void:
	k.push(p, Vector3(0, turn, 0))
	k.paint(F.PINE, 0.1).tube([Vector3.ZERO, Vector3(0.05, h * 0.5, -0.06), Vector3(0, h, 0)], [0.07, 0.055, 0.05], 6, false)
	for s: float in [-1.0, 1.0]:
		_egg(k, Vector3(s * 0.28, h * (0.34 + 0.12 * s), 0), Vector3(0.32, 0.05, 0.14), F.PINE.lightened(0.08), Vector3(0, 0, s * 28), 0.1, 0.0, 7)
	k.push(Vector3(0, h, 0.04), Vector3(55, 0, 0))
	for i in petals:
		var a := TAU * i / petals
		k.paint(c.lightened(0.06 * (i % 2)), 0.15).push(Vector3(cos(a) * r * 0.62, 0.02, sin(a) * r * 0.62), Vector3(0, -rad_to_deg(a), 14)).sph(Vector3(r * 0.44, r * 0.09, r * 0.25), 8, 5).pop()
	_egg(k, Vector3(0, 0.05, 0), Vector3(r * 0.34, r * 0.16, r * 0.34), mid, Vector3.ZERO, 0.2, 0.0, 9)
	k.pop()
	k.pop()


static func _cloud(k: MeshKit, p: Vector3, s: float, c := Color("fffaf2")) -> void:
	for e: Array in [[0.0, 0.0, 0.52], [-0.55, -0.1, 0.38], [0.55, -0.08, 0.40], [-0.22, 0.24, 0.36], [0.25, 0.26, 0.38], [0.0, -0.05, 0.3]]:
		_egg(k, p + Vector3(e[0], e[1], 0.12 if e[2] < 0.35 else 0.0) * s, Vector3(e[2], e[2] * 0.82, e[2] * 0.8) * s, c, Vector3.ZERO, 0.05, 0.0, 9)


static func _crystal(k: MeshKit, p: Vector3, h: float, r: float, c: Color, tilt := Vector3.ZERO, glow := 0.15) -> void:
	k.paint(c, 0.8, glow).push(p, tilt).lathe([Vector2(r * 0.7, -0.1), Vector2(r, h * 0.55), Vector2(0.0, h)], 6).pop()


static func _lampion(k: MeshKit, p: Vector3, r: float, c: Color) -> void:
	k.paint(c, 0.3, 0.6).push(p).sph(Vector3(r, r * 0.86, r), 10, 7).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(F.GOLD, 0.7).push(p + Vector3(0, s * r * 0.82, 0)).torus(r * 0.36, r * 0.09, 10, 5).pop()
	k.paint(F.GOLD, 0.6).rod(p - Vector3(0, r * 0.8, 0), p - Vector3(0, r * 1.5, 0), r * 0.1, 5)


static func _balloon(k: MeshKit, p: Vector3, r: float, cols: Array) -> void:
	k.push(p).lathe([Vector2(r * 0.14, -r * 1.25), Vector2(r * 0.55, -r * 0.85), Vector2(r * 0.93, -r * 0.3), Vector2(r, r * 0.12), Vector2(r * 0.84, r * 0.6), Vector2(r * 0.45, r * 0.93), Vector2(0, r * 1.02)], 20, cols).pop()


## Welle, die sich nach +X überschlägt.
static func _wave(k: MeshKit, p: Vector3, turn: float, s: float) -> void:
	k.push(p, Vector3(0, turn, 0), Vector3.ONE * s)
	for i in 5:
		var z := (i - 2) * 0.42
		var h := 1.0 - 0.16 * absf(i - 2.0)
		k.paint(SEA.lerp(F.DUSK, 0.18 * (i % 2)), 0.5).tube([Vector3(-0.7, -0.05, z), Vector3(-0.35, 0.7 * h, z), Vector3(0.15, 1.25 * h, z), Vector3(0.62, 1.18 * h, z), Vector3(0.78, 0.82 * h, z)], [0.36, 0.33, 0.27, 0.2, 0.1], 8)
		for j in 3:
			_ball(k, Vector3(0.28 + j * 0.2, (1.42 - j * 0.12) * h, z + 0.08 * (j % 2)), 0.17 - j * 0.02, Color("f6fbff"), 0.1, 0.0, 7)
	k.pop()


static func _mushroom(k: MeshKit, p: Vector3, s: float, c := Color("cf5558")) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(F.CREAM, 0.15).lathe([Vector2(0.30, 0), Vector2(0.2, 0.3), Vector2(0.17, 0.8)], 10)
	k.paint(c, 0.4).push(Vector3(0, 0.72, 0)).lathe([Vector2(0.1, 0.02), Vector2(0.62, 0.0), Vector2(0.66, 0.08), Vector2(0.5, 0.34), Vector2(0.24, 0.5), Vector2(0, 0.54)], 16).pop()
	for i in 6:
		var a := i * 2.4
		k.paint(F.CREAM, 0.2).push(Vector3(cos(a) * 0.36, 1.06 + 0.06 * (i % 2), sin(a) * 0.36)).sph(Vector3(0.1, 0.05, 0.1), 6, 4).pop()
	k.pop()


static func _star(k: MeshKit, p: Vector3, r: float, c := Color("e9b34a"), rot := Vector3.ZERO, glow := 0.5) -> void:
	k.paint(c, 0.7, glow).push(p, rot).prism(MeshKit.star(5, r, r * 0.48), r * 0.32).pop()


static func _crown(k: MeshKit, p: Vector3, r: float) -> void:
	k.push(p)
	k.paint(F.GOLD, 0.9).lathe([Vector2(r * 0.86, 0), Vector2(r, r * 0.55), Vector2(r * 0.93, r * 0.55), Vector2(r * 0.8, 0.02)], 18)
	k.paint(F.BERRY, 0.3).push(Vector3(0, r * 0.3, 0)).sph(Vector3(r * 0.8, r * 0.55, r * 0.8), 12, 7).pop()
	for i in 7:
		var a := TAU * i / 7.0
		var d := Vector3(sin(a), 0, cos(a)) * r * 0.97
		k.paint(F.GOLD, 0.9).push(d + Vector3(0, r * 0.45, 0)).lathe([Vector2(r * 0.25, 0), Vector2(r * 0.12, r * 0.4), Vector2(0, r * 0.62)], 6).pop()
		_ball(k, d + Vector3(0, r * 1.12, 0), r * 0.1, [F.ROSE, SEA, F.LAV][i % 3], 0.8, 0.4, 7)
		_ball(k, d * 1.03 + Vector3(0, r * 0.26, 0), r * 0.085, [SEA, F.HONEY, F.ROSE][i % 3], 0.8, 0.3, 6)
	k.pop()


static func _rainbow(k: MeshKit, p: Vector3, r: float, th := 0.16, turn := 0.0) -> void:
	k.push(p, Vector3(0, turn, 0))
	var cs := [Color("dd6f66"), F.PEACH, F.HONEY, Color("8fbf74"), Color("7db8dc"), F.LAV]
	for i in 6:
		var pts := []
		for j in 25:
			var a := PI * j / 24.0
			pts.push_back(Vector3(cos(a), sin(a), 0) * (r - i * th * 1.7))
		k.paint(cs[i], 0.2).tube(pts, th, 7, false)
	k.pop()


static func _house(k: MeshKit, p: Vector3, s: Vector3, wall: Color, roof: Color, turn := 0.0) -> void:
	k.push(p, Vector3(0, turn, 0))
	k.paint(wall, 0.12).push(Vector3(0, s.y * 0.5, 0)).rbox(s, 0.06, 1).pop()
	k.paint(roof, 0.15).push(Vector3(0, s.y, 0), Vector3(0, 45, 0)).lathe([Vector2(maxf(s.x, s.z) * 0.86, 0), Vector2(0, s.x * 0.85)], 4).pop()
	var n := maxi(1, int(s.y / 0.85))
	for j in n:
		for i in 2:
			k.paint(F.CREAM, 0.2).push(Vector3((i - 0.5) * s.x * 0.48, 0.55 + j * 0.8, s.z * 0.5)).rbox(Vector3(s.x * 0.28, 0.46, 0.06), 0.02, 1).pop()
			k.paint(F.GLOW, 0.5, 1.1).push(Vector3((i - 0.5) * s.x * 0.48, 0.55 + j * 0.8, s.z * 0.5 + 0.02)).rbox(Vector3(s.x * 0.20, 0.36, 0.06), 0.02, 1).pop()
	k.pop()


static func _new(o: Dictionary, name: String) -> MeshKit:
	var k := MeshKit.new()
	o["grow_" + name] = k
	return k


# --- Die Bahnen --------------------------------------------------------------------------------

static func add(o: Dictionary) -> void:
	_stations(o)
	_spinners(o)
	_towers(o)
	_tracks(o)
	_waters(o)
	_shows(o)


## Bahnhöfe der selbst gebauten Bahnen: Achterbahn, Panoramabahn, Kanu.
static func _stations(o: Dictionary) -> void:
	var look := {"coaster": [Color("8bb35c"), F.BERRY, 5.0], "mono": [F.DUSK, F.HONEY, 4.7], "river": [Color("6f9a57"), F.PEACH, 5.1]}
	for id: String in look:
		var c: Color = look[id][0]
		var d: Color = look[id][1]
		var y: float = look[id][2]
		var wall: Color = F.TIMBER.lightened(0.12) if id == "river" else F.CREAM
		var k := _new(o, id + "_2")
		for s: float in [-1.0, 1.0]:
			_cupola(k, Vector3(s * 3.7, y - 0.75, -1.3), 0.62, 0.8, d, F.CREAM, 8)
			_post(k, Vector3(s * 4.45, 0, 1.35), 3.4)
		_line(k, Vector3(-4.45, 3.4, 1.35), Vector3(4.45, 3.4, 1.35), 0.7)
		k = _new(o, id + "_3")
		for s: float in [-1.0, 1.0]:
			_turret(k, Vector3(s * 4.2, y - 1.0, -1.4), 0.62, 2.3, wall, d, 2.3, c)
			_turret(k, Vector3(s * 4.35, 0, 1.3), 0.42, 3.9, wall, c, 1.7, F.HONEY)
		_line(k, Vector3(-4.2, y + 1.1, -1.4), Vector3(-0.8, y + 2.3, -1.5), 0.3)
		_line(k, Vector3(4.2, y + 1.1, -1.4), Vector3(0.8, y + 2.3, -1.5), 0.3)
		_line(k, Vector3(-4.35, 3.8, 1.35), Vector3(4.35, 3.8, 1.35), 0.8)
		# Uhrturm hinter dem Dach
		_turret(k, Vector3(0, y - 0.6, -2.2), 0.92, 3.9, wall, d, 2.9, F.HONEY)
		k.push(Vector3(0, y + 2.35, -1.26))
		k.paint(F.GOLD, 0.8).push(Vector3.ZERO, Vector3(90, 0, 0)).push(Vector3(0, -0.06, 0)).cyl(0.72, 0.14, 0.04, 24).pop().pop()
		k.paint(F.CREAM, 0.3, 0.3).push(Vector3(0, 0, 0.05), Vector3(90, 0, 0)).push(Vector3(0, -0.06, 0)).cyl(0.60, 0.14, 0.02, 24).pop().pop()
		k.paint(M.DARK, 0.3).push(Vector3(0, 0.17, 0.14)).rbox(Vector3(0.07, 0.40, 0.04), 0.015, 1).pop()
		k.push(Vector3(0.13, 0.0, 0.14), Vector3(0, 0, 90)).rbox(Vector3(0.07, 0.30, 0.04), 0.015, 1).pop()
		k.pop()


static func _spinners(o: Dictionary) -> void:
	var c := Vector3(0, 0, -1)
	# Drehtassen: Teepavillon, darüber wächst eine Riesenkanne
	var k := _new(o, "cups_2")
	_colonnade(k, c, 4.25, 8, 3.2, F.ROSE, [4])
	for i in 8:
		var a := TAU * i / 8 + PI * 0.5
		_line(k, c + Vector3(cos(a) * 4.25, 3.4, sin(a) * 4.25), c + Vector3(0, 4.9, 0), 0.35)
	_ball(k, c + Vector3(0, 4.95, 0), 0.3, F.GOLD, 0.8)
	k = _new(o, "cups_3")
	_colonnade(k, c, 4.25, 10, 3.5, F.ROSE)
	_tent(k, c + Vector3(0, 3.75, 0), 4.45, 1.5, F.LAV, F.CREAM, 20, 0.0)
	k.push(c + Vector3(0, 5.1, 0))      # Teekanne als Krone
	k.lathe([Vector2(0.55, 0), Vector2(1.15, 0.35), Vector2(1.4, 0.95), Vector2(1.15, 1.55), Vector2(0.62, 1.85)], 24, [F.CREAM, F.ROSE])
	k.paint(F.GOLD, 0.8).push(Vector3(0, 1.86, 0)).torus(0.62, 0.08, 22, 6).pop()
	k.paint(F.CREAM, 0.4).push(Vector3(0, 1.86, 0)).lathe([Vector2(0.6, 0), Vector2(0.4, 0.28), Vector2(0, 0.36)], 18).pop()
	_ball(k, Vector3(0, 2.32, 0), 0.17, F.GOLD, 0.8)
	k.paint(F.ROSE, 0.4).tube([Vector3(1.2, 0.7, 0), Vector3(1.75, 0.9, 0), Vector3(2.0, 1.5, 0), Vector3(2.35, 1.75, 0)], [0.32, 0.25, 0.18, 0.2], 10)
	k.tube([Vector3(-1.2, 1.45, 0), Vector3(-1.95, 1.6, 0), Vector3(-2.05, 0.8, 0), Vector3(-1.25, 0.5, 0)], 0.14, 8)
	k.pop()
	for i in 3:
		_egg(k, c + Vector3(2.45 + i * 0.12, 7.1 + i * 0.5, 0.1 * i), Vector3.ONE * (0.2 + i * 0.1), Color("fffaf2"), Vector3.ZERO, 0.05)

	# Quallenflieger: eine zweite und dritte Qualle, unten ein Riff
	k = _new(o, "jelly_2")
	for i in 7:
		var a := TAU * i / 7 + 0.35
		var p := c + Vector3(cos(a) * 3.4, 0.1, sin(a) * 3.4)
		for j in 4:
			var q := Vector3(cos(j * 1.7) * 0.25, 0, sin(j * 1.7) * 0.25)
			k.paint([F.ROSE, F.PEACH, F.LAV][i % 3], 0.2).tube([p + q * 0.3, p + q + Vector3(0, 0.4, 0), p + q * 1.7 + Vector3(0, 0.75 + 0.15 * (j % 2), 0)], [0.1, 0.08, 0.06], 6)
	k = _new(o, "jelly_2_on")
	_jelly(k, 2.0, 1.25, F.LAV)
	_bulbs(k, Vector3(0, 0.25, 0), 3.32, 30, 0.09)
	k = _new(o, "jelly_3")
	for i in 6:
		var a := TAU * i / 6 + 0.85
		var p := c + Vector3(cos(a) * 4.1, 0.05, sin(a) * 4.1)
		if p.z > 2.0:
			continue
		k.paint(TEAL.lightened(0.15 * (i % 2)), 0.1).tube([p, p + Vector3(0.12, 0.8, 0), p + Vector3(-0.1, 1.6, 0), p + Vector3(0.1, 2.3, 0)], [0.16, 0.13, 0.1, 0.03], 6)
		_egg(k, p + Vector3(0, 0.2, 0.3), Vector3(0.45, 0.32, 0.35), F.PEACH, Vector3.ZERO, 0.3)
	k = _new(o, "jelly_3_on")
	_jelly(k, 3.35, 0.8, F.ROSE)
	_crown(k, Vector3(0, 3.95, 0), 0.52)
	for i in 10:
		var a := TAU * i / 10
		_line(k, Vector3(cos(a) * 0.8, 3.4, sin(a) * 0.8), Vector3(cos(a) * 3.3, 0.4, sin(a) * 3.3), 0.15)

	# Ballonreise: Kranz aus Ballons, dann der ganz große
	k = _new(o, "balloons_2")
	for i in 6:
		var a := TAU * i / 6 + 0.5
		_bush(k, c + Vector3(cos(a) * 4.2, 0.02, sin(a) * 4.2), 1.1, [F.ROSE, F.HONEY, F.LAV][i % 3])
	k = _new(o, "balloons_2_on")
	for i in 7:
		var a := TAU * i / 7
		var p := Vector3(cos(a) * 1.35, 2.5 + 0.25 * (i % 2), sin(a) * 1.35)
		_balloon(k, p, 0.55, [[F.ROSE, F.CREAM], [F.HONEY, F.CREAM], [SEA, F.CREAM], [F.LAV, F.CREAM]][i % 4])
		k.paint(F.CREAM, 0.2).rod(p - Vector3(0, 0.68, 0), Vector3(cos(a) * 0.3, 0.9, sin(a) * 0.3), 0.02, 4)
	_bulbs(k, Vector3(0, 0.55, 0), 1.75, 18)
	k = _new(o, "balloons_3")
	for i in 5:
		var a := TAU * i / 5 + 0.2
		var p := c + Vector3(cos(a) * 3.2, 0.1, sin(a) * 3.2)
		k.paint(Color("a9805a"), 0.1).push(p).lathe([Vector2(0.28, 0), Vector2(0.38, 0.5), Vector2(0.3, 0.5), Vector2(0, 0.42)], 12).pop()
		for j in 5:
			_ball(k, p + Vector3(cos(j * 2.4) * 0.16, 0.5, sin(j * 2.4) * 0.16), 0.13, [F.ROSE, F.CREAM, F.HONEY][j % 3], 0.2, 0.0, 6)
	k = _new(o, "balloons_3_on")
	_balloon(k, Vector3(0, 5.6, 0), 2.1, [F.BERRY, F.HONEY, F.CREAM, SEA])
	k.paint(F.GOLD, 0.8).push(Vector3(0, 5.75, 0)).torus(2.12, 0.08, 40, 6).pop()
	_bulbs(k, Vector3(0, 5.75, 0), 2.2, 26, 0.09)
	_star(k, Vector3(0, 7.95, 0), 0.38)

	# Schlittenfahrt: Eiszapfen, dann der Eispalast
	k = _new(o, "sled_2")
	for s: float in [-1.0, 1.0]:
		_fir(k, Vector3(s * 4.4, 0.05, -4.5), 1.15, true)
		_fir(k, Vector3(s * 3.5, 0.05, -4.85), 0.75, true)
		_crystal(k, Vector3(s * 4.55, 0.05, 1.7), 1.7, 0.28, ICE)
		_crystal(k, Vector3(s * 4.3, 0.05, 2.1), 1.0, 0.2, ICE.lightened(0.2), Vector3(0, 0, s * -14))
		_crystal(k, Vector3(s * 4.65, 0.05, -3.5), 1.3, 0.24, ICE.lightened(0.1))
	_star(k, c + Vector3(0, 3.9, 0), 0.5)
	k = _new(o, "sled_3")
	_palace(k, c + Vector3(0, 1.5, 0), 1.0)

	# Bienenflug: Riesenblumen, dann Honigpalast
	k = _new(o, "bees_2")
	for i in 7:
		var a := TAU * i / 7 + 0.45
		var p := c + Vector3(cos(a) * 4.2, 0.05, sin(a) * 4.1)
		if p.z < 2.4:
			_flower(k, p, 1.5 + 0.5 * (i % 2), 0.62, [F.ROSE, F.CREAM, F.LAV, F.PEACH][i % 4], rad_to_deg(PI * 0.5 - a))
	k = _new(o, "bees_2_on")
	_crown(k, Vector3(0, 3.45, 0), 0.55)
	k = _new(o, "bees_3")
	for i in 4:
		var x: float = [-4.35, -3.1, 3.1, 4.35][i]
		_flower(k, Vector3(x, 0, -4.7 if absf(x) < 4.0 else -4.2), 4.9 if absf(x) < 4.0 else 3.4, 1.05, F.HONEY, 0, Color("8d5a3a"), 13)
	for s: float in [-1.0, 1.0]:
		for i in 6:
			var h := Vector3(s * 4.35, 0.32 + (i / 2) * 0.62, -2.6 + (i % 2) * 0.72 + (0.36 if (i / 2) % 2 else 0.0))
			k.paint(F.HONEY.darkened(0.04 * (i % 3)), 0.5, 0.1).push(h, Vector3(0, 0, 90)).push(Vector3(0, -0.2, 0)).lathe([Vector2(0.2, 0), Vector2(0.38, 0), Vector2(0.38, 0.4), Vector2(0.2, 0.4)], 6).pop().pop()

	# Krakenarme: Zylinder, dann Königskrone und Korallen
	k = _new(o, "octo_2")
	for i in 6:
		var a := TAU * i / 6 + 0.55
		var p := c + Vector3(cos(a) * 4.1, 0.05, sin(a) * 4.0)
		if p.z > 2.4:
			continue
		for j in 5:
			var q := Vector3(cos(j * 1.3) * 0.3, 0, sin(j * 1.3) * 0.3)
			k.paint([F.PEACH, F.ROSE, F.HONEY][i % 3], 0.2).tube([p + q * 0.3, p + q + Vector3(0, 0.5, 0), p + q * 1.8 + Vector3(0, 0.95 + 0.2 * (j % 2), 0)], [0.12, 0.1, 0.07], 6)
	k = _new(o, "octo_2_on")
	k.push(Vector3(0, 4.35, 0.05))
	k.paint(Color("3f3a52"), 0.4).lathe([Vector2(1.15, 0), Vector2(1.15, 0.1), Vector2(0.66, 0.14), Vector2(0.72, 1.35), Vector2(0, 1.38)], 22)
	k.paint(F.BERRY, 0.4).push(Vector3(0, 0.32, 0)).torus(0.68, 0.11, 22, 6).pop()
	_star(k, Vector3(0, 0.6, 0.74), 0.26)
	k.pop()
	k = _new(o, "octo_3")
	for s: float in [-1.0, 1.0]:
		var p := Vector3(s * 4.0, 0, -4.3)
		k.paint(NIGHT.lightened(0.25), 0.3).tube([p, p + Vector3(-s * 0.2, 1.6, 0), p + Vector3(s * 0.4, 3.0, 0.1), p + Vector3(-s * 0.3, 4.2, 0.2), p + Vector3(-s * 1.0, 4.4, 0.3)], [0.5, 0.42, 0.32, 0.22, 0.1], 10)
		for j in 5:
			_egg(k, p + Vector3(-s * 0.05 + s * [0.0, -0.1, 0.1, 0.3, 0.1][j], 0.6 + j * 0.65, 0.42 - j * 0.03), Vector3(0.14, 0.14, 0.07) * (1.0 - j * 0.1), F.PEACH, Vector3.ZERO, 0.3, 0.0, 8)
		_lampion(k, p + Vector3(-s * 1.05, 3.85, 0.3), 0.3, F.HONEY)
	k = _new(o, "octo_3_on")
	_crown(k, Vector3(0, 5.75, 0.05), 0.8)
	_bulbs(k, Vector3(0, 4.42, 0.05), 1.18, 16)

	# Eisschollen
	k = _new(o, "floe_2")
	for i in 7:
		var a := TAU * i / 7 + 0.4
		var p := c + Vector3(cos(a) * 4.45, -0.05, sin(a) * 4.25)
		if p.z < 2.4:
			_crystal(k, p, 1.3 + 0.7 * (i % 2), 0.36, ICE.lightened(0.15 * (i % 3)), Vector3(cos(a) * 6, 0, -sin(a) * 6))
			_egg(k, p, Vector3(0.6, 0.2, 0.5), SNOW, Vector3.ZERO, 0.05)
	k = _new(o, "floe_2_on")
	_crown(k, Vector3(0.0, 3.25, 0.05), 0.36)
	k = _new(o, "floe_3")
	for i in 3:
		var pts := []
		for j in 21:
			var t := j / 20.0
			pts.push_back(Vector3(lerpf(-4.3, 4.3, t), 0.6 + sin(t * PI) * (6.6 - i * 0.75) + sin(t * 9.0 + i) * 0.18, -4.6))
		k.paint([Color("8fd6b4"), Color("7db8dc"), F.LAV][i], 0.3, 0.7).tube(pts, 0.24, 7)
	for s: float in [-1.0, 1.0]:
		_palace(k, Vector3(s * 4.0, 0.0, -4.0), 0.55)

	# Seerosen
	k = _new(o, "lily_2")
	for i in 8:
		var a := TAU * i / 8 + 0.35
		var p := c + Vector3(cos(a) * 4.55, 0.1, sin(a) * 4.3)
		if p.z < 2.3:
			_post(k, p, 1.7, 0.05, Color("7a9a5a"))
			_lampion(k, p + Vector3(0, 1.95, 0), 0.24, [F.ROSE, F.HONEY, F.CREAM][i % 3])
	k = _new(o, "lily_2_on")
	_lotus(k, Vector3(0, 1.0, 0), 1.35, F.ROSE)
	k = _new(o, "lily_3")
	for i in 3:
		var x: float = [-3.4, 0.0, 3.4][i]
		_flower(k, Vector3(x, 0, -4.7), 3.9 + 0.8 * (1 if i == 1 else 0), 1.3, [F.LAV, F.ROSE, F.PEACH][i], 0, F.HONEY, 11)
	for s: float in [-1.0, 1.0]:
		_mushroom(k, Vector3(s * 4.3, 0, 1.3), 1.5, F.PEACH)
		_mushroom(k, Vector3(s * 4.5, 0, 0.3), 0.9, F.LAV)
	k = _new(o, "lily_3_on")
	_lotus(k, Vector3(0, 2.0, 0), 0.95, F.CREAM)
	_bulb(k, Vector3(0, 2.7, 0), 0.3)

	# Wolkenwalzer
	k = _new(o, "dream_2")
	for i in 6:
		var a := TAU * i / 6 + 0.5
		var p := c + Vector3(cos(a) * 4.0, 0.25, sin(a) * 3.9)
		if p.z < 2.4:
			_cloud(k, p, 0.9)
			_post(k, p, 1.8, 0.04)
			_star(k, p + Vector3(0, 2.1, 0), 0.3)
	k = _new(o, "dream_2_on")
	_cloud(k, Vector3(0, 3.0, 0), 1.0)
	_crown(k, Vector3(0, 5.55, 0), 0.42)
	k = _new(o, "dream_3")
	_rainbow(k, Vector3(0, 0.0, -4.5), 4.5, 0.17)
	for s: float in [-1.0, 1.0]:
		_cloud(k, Vector3(s * 3.7, 0.45, -4.2), 1.35)
	k.paint(F.HONEY, 0.4, 0.6).push(Vector3(0, 6.0, -4.5), Vector3(0, 0, -20)).prism(_crescent(1.1), 0.4).pop()

	# Pinguin-Disco
	k = _new(o, "disco_2")
	for s: float in [-1.0, 1.0]:
		_post(k, Vector3(s * 4.3, 0, -3.6), 4.6, 0.13)
	_line(k, Vector3(-4.3, 4.5, -3.6), Vector3(4.3, 4.5, -3.6), 0.4)
	_mirror(k, Vector3(0, 4.6, -3.6), 0.85)
	k.paint(F.GOLD, 0.8).tube([Vector3(-4.3, 4.6, -3.6), Vector3(-2.2, 5.6, -3.6), Vector3(0, 5.9, -3.6), Vector3(2.2, 5.6, -3.6), Vector3(4.3, 4.6, -3.6)], 0.1, 8)
	k = _new(o, "disco_2_on")
	_bulbs(k, Vector3(0, 0.12, 0), 3.72, 30, 0.1)
	k = _new(o, "disco_3")
	for i in 4:
		for s: float in [-1.0, 1.0]:
			var x := s * (4.2 - i * 0.75)
			var h := 6.4 - absf(i - 1.0) * 0.9
			for j in int(h / 0.5):
				k.paint([F.ROSE, F.HONEY, Color("86cdb4"), F.LAV][i].lerp(F.CREAM, 0.06 * j), 0.4, 0.45).push(Vector3(x, 0.3 + j * 0.5, -4.55)).rbox(Vector3(0.6, 0.42, 0.3), 0.08, 1).pop()
	_mirror(k, Vector3(0, 7.1, -4.4), 1.45)
	_star(k, Vector3(0, 9.0, -4.4), 0.45)

	# Weltraumrad
	k = _new(o, "space_2")
	for e: Array in [[-3.9, 1.9, -4.2, 0.55, F.ROSE], [3.9, 2.8, -4.2, 0.7, SEA], [-4.3, 1.1, 1.4, 0.38, F.HONEY], [4.3, 1.4, 1.4, 0.42, F.LAV]]:
		var p := Vector3(e[0], e[1], e[2])
		_post(k, Vector3(p.x, 0, p.z), p.y - e[3] * 0.8, 0.05)
		_ball(k, p, e[3], e[4], 0.4, 0.15, 16)
		k.paint(F.GOLD, 0.7).push(p, Vector3(18, 0, 16)).torus(e[3] * 1.55, e[3] * 0.10, 26, 5).pop()
	k = _new(o, "space_2_on")
	k.paint(F.GOLD, 0.8).push(Vector3(0, 0.35, 0), Vector3(12, 0, 0)).torus(1.75, 0.09, 36, 6).pop()
	_bulbs(k, Vector3(0, 0.35, 0), 1.75, 20, 0.1)
	k = _new(o, "space_3")
	k.push(Vector3(-4.35, 0, -4.45), Vector3.ZERO, Vector3.ONE * 0.62)       # Rakete auf der Rampe
	k.paint(F.CREAM, 0.4).lathe([Vector2(0.45, 0.9), Vector2(0.78, 1.8), Vector2(0.82, 3.4), Vector2(0.62, 4.7), Vector2(0.3, 5.5), Vector2(0, 5.9)], 20)
	k.paint(F.BERRY, 0.4).lathe([Vector2(0.66, 4.52), Vector2(0.33, 5.42), Vector2(0, 5.95)], 20)
	k.push(Vector3(0, 2.0, 0)).torus(0.82, 0.08, 24, 6).pop()
	for i in 3:
		var a := TAU * i / 3 + 0.5
		k.paint(F.BERRY, 0.4).push(Vector3(cos(a) * 0.85, 1.1, sin(a) * 0.85), Vector3(0, -rad_to_deg(a), 0)).rbox(Vector3(0.7, 1.6, 0.14), 0.06, 1).pop()
	k.paint(F.GOLD, 0.8).push(Vector3(0.1, 3.4, 0.78), Vector3(90, 0, 0)).torus(0.3, 0.07, 18, 6).pop()
	_egg(k, Vector3(0.1, 3.4, 0.76), Vector3(0.28, 0.28, 0.1), SEA, Vector3.ZERO, 0.8, 0.5)
	k.pop()
	var arc := []
	for i in 25:
		var a := PI * i / 24.0
		arc.push_back(Vector3(cos(a) * 4.75, 0.2 + sin(a) * 8.6, -4.7))
	k.paint(F.LAV, 0.4, 0.3).tube(arc, 0.1, 7)
	for i in 7:
		var q: Vector3 = arc[3 + i * 3]
		if i == 3:
			k.paint(F.HONEY, 0.4, 0.5).push(q, Vector3(0, 0, -18)).prism(_crescent(1.1), 0.4).pop()
		else:
			_star(k, q, 0.42)


static func _jelly(k: MeshKit, y: float, r: float, c: Color) -> void:
	k.push(Vector3(0, y, 0))
	k.paint(c, 0.4, 0.12).lathe([Vector2(r * 0.86, -0.08), Vector2(r, 0.08), Vector2(r * 0.94, r * 0.42), Vector2(r * 0.6, r * 0.78), Vector2(0, r * 0.92)], 22)
	for i in 10:
		var a := TAU * i / 10
		_egg(k, Vector3(cos(a) * r * 0.93, 0, sin(a) * r * 0.93), Vector3.ONE * r * 0.24, c.lightened(0.18 * (i % 2)), Vector3.ZERO, 0.3, 0.1, 8)
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * r * 0.34, r * 0.42, r * 0.80), r * 0.2)
	k.pop()


static func _lotus(k: MeshKit, p: Vector3, r: float, c: Color) -> void:
	k.push(p)
	for ring in 3:
		var n := 9 - ring * 2
		for i in n:
			var a := TAU * (i + 0.5 * (ring % 2)) / n
			var rr := r * (0.72 - ring * 0.2)
			k.paint(c.lightened(0.10 * ring + 0.05 * (i % 2)), 0.25).push(Vector3(cos(a) * rr, r * (0.16 + ring * 0.20), sin(a) * rr), Vector3(0, -rad_to_deg(a), 38 + ring * 18)).sph(Vector3(r * 0.42, r * 0.07, r * 0.24), 9, 6).pop()
	_egg(k, Vector3(0, r * 0.34, 0), Vector3(r * 0.24, r * 0.2, r * 0.24), F.HONEY, Vector3.ZERO, 0.3, 0.3)
	k.pop()


static func _mirror(k: MeshKit, p: Vector3, r: float) -> void:
	k.push(p)
	k.paint(Color("b9c6da"), 0.9).ball(r * 0.96, 16)
	for y in 7:
		var a := PI * (y + 1) / 8.0
		var n := maxi(5, int(16.0 * sin(a)))
		for x in n:
			var b := TAU * (x + 0.5 * (y % 2)) / n
			var d := Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b))
			k.paint([Color("eef4fb"), F.LAV.lightened(0.3), ICE, F.PEACH.lightened(0.3)][(x + y * 3) % 4], 1.0, 0.35).push(d * r * 0.95, Vector3(0, 90.0 - rad_to_deg(b), 0))
			k.push(Vector3.ZERO, Vector3(-(90.0 - rad_to_deg(a)), 0, 0))
			F._slat(k, Vector3.ZERO, Vector3(r * 0.27, r * 0.27, r * 0.12))
			k.pop()
			k.pop()
	k.paint(F.GOLD, 0.8).rod(Vector3(0, r * 0.9, 0), Vector3(0, r * 1.5, 0), 0.05, 6)
	k.pop()


static func _palace(k: MeshKit, p: Vector3, s: float) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	for e: Array in [[0.0, 0.0, 0.75, 4.2], [-0.95, 0.15, 0.48, 2.9], [0.95, 0.15, 0.48, 2.7], [0.0, 0.95, 0.42, 2.0], [-0.55, -0.7, 0.4, 3.4], [0.55, -0.7, 0.4, 3.2]]:
		var q := Vector3(e[0], 0, e[1])
		var r: float = e[2]
		var h: float = e[3]
		k.paint(ICE.lerp(SNOW, 0.35), 0.75, 0.1).push(q).lathe([Vector2(r * 1.1, 0), Vector2(r * 0.86, h * 0.62), Vector2(r * 1.02, h * 0.68)], 8).pop()
		k.paint(ICE, 0.85, 0.2).push(q + Vector3(0, h * 0.68, 0)).lathe([Vector2(r * 1.12, 0), Vector2(r * 0.5, h * 0.2), Vector2(0, h * 0.42)], 8).pop()
		k.paint(F.GLOW, 0.5, 1.2).push(q + Vector3(0, h * 0.42, r * 0.93)).sph(Vector3(r * 0.2, r * 0.36, 0.06), 8, 6).pop()
		_ball(k, q + Vector3(0, h * 1.11, 0), 0.09, F.GOLD, 0.8, 0.0, 7)
	k.pop()


static func _towers(o: Dictionary) -> void:
	# Schaukelwal: Leuchtturm und Wellen, dann Segeldach und Riesenwellen
	var k := _new(o, "whale_2")
	k.push(Vector3(-4.1, 0, -3.1))
	k.lathe([Vector2(0.72, 0), Vector2(0.62, 1.1), Vector2(0.54, 2.2), Vector2(0.48, 3.3), Vector2(0.44, 4.2)], 20)
	for i in 4:
		k.paint(F.BERRY if i % 2 == 0 else F.CREAM, 0.25).push(Vector3(0, i * 1.1, 0)).lathe([Vector2(0.73 - i * 0.075, 0), Vector2(0.73 - (i + 1) * 0.075, 1.1)], 20).pop()
	k.pop()
	_cupola(k, Vector3(-4.1, 4.4, -3.1), 0.42, 0.65, F.BERRY, F.CREAM, 8)
	for e: Array in [[4.1, -3.2, 180, 0.95], [4.25, 1.2, 200, 0.7], [-4.3, 1.2, -20, 0.7]]:
		_wave(k, Vector3(e[0], 0, e[1]), e[2], e[3])
	k = _new(o, "whale_3")
	_canopy(k, Vector3(0, 6.75, -1.0), 7.6, 4.6, 1.5, SEA, F.CREAM, 14)
	for s: float in [-1.0, 1.0]:
		_flag(k, Vector3(s * 3.8, 8.25, -1.0), F.BERRY, 1.3)
		_line(k, Vector3(s * 3.8, 6.7, 1.3), Vector3(s * 4.75, 2.3, 3.7), 0.2)
	_wave(k, Vector3(2.4, 0, -3.5), 180, 1.5)
	_wave(k, Vector3(-1.9, 0, -3.6), 0, 1.35)
	_star(k, Vector3(0, 8.75, -1.0), 0.55)

	# Hüpffrosch: Ranken und Blüten, dann eine Krone aus Seerosen
	k = _new(o, "frog_2")
	for i in 6:
		var a := TAU * i / 6 + 0.5
		var p := Vector3(cos(a) * 2.15, 0.1, -1.0 + sin(a) * 2.15)
		_lotus(k, p, 0.55, [F.ROSE, F.CREAM, F.LAV][i % 3])
	for j in 3:
		var y := 10.9 - j * 0.0
		for i in 8:
			var a := TAU * (i + 0.33 * j) / 8
			if j == 0:
				_egg(k, Vector3(cos(a) * 2.3, y + 0.35, -1.0 + sin(a) * 2.3), Vector3(0.95, 0.09, 0.5), F.PEACH.lightened(0.06 * (i % 2)), Vector3(0, -rad_to_deg(a), 16), 0.2)
	_bulbs(k, Vector3(0, 11.15, -1.0), 2.0, 16, 0.1)
	k = _new(o, "frog_3")
	_lotus(k, Vector3(0, 11.5, -1.0), 2.0, F.ROSE)
	_crown(k, Vector3(0, 12.5, -1.0), 0.62)
	for i in 3:
		var pts := []
		for j in 25:
			var t := j / 24.0
			var a := t * TAU * 1.6 + TAU * i / 3
			pts.push_back(Vector3(cos(a) * (2.5 - t * 0.4), t * 10.9, -1.0 + sin(a) * (2.5 - t * 0.4)))
		k.paint(Color("7da05a"), 0.1).tube(pts, 0.075, 6, false)
		for j in 6:
			var q: Vector3 = pts[2 + j * 4]
			_egg(k, q, Vector3(0.36, 0.06, 0.2), F.PINE.lightened(0.1), Vector3(0, j * 70, 25), 0.1, 0.0, 7)
			_ball(k, q + Vector3(0, 0.12, 0), 0.13, [F.ROSE, F.HONEY, F.LAV][(i + j) % 3], 0.2, 0.0, 7)

	# Riesenrutsche: Zelt mit Balkon, dann Burg
	k = _new(o, "slide_2")
	k.push(Vector3(0, 0, -1.0))
	_bulbs(k, Vector3(0, 9.3, 0), 1.62, 18, 0.1)
	for i in 6:
		var a := TAU * i / 6 + 0.3
		_flag(k, Vector3(cos(a) * 1.55, 9.25, sin(a) * 1.55), [F.ROSE, F.HONEY, SEA][i % 3], 0.8)
	k.pop()
	for s: float in [-1.0, 1.0]:
		_turret(k, Vector3(s * 2.3, 0, -3.3), 0.42, 3.6, F.CREAM, F.LAV, 1.6, F.HONEY)
	_line(k, Vector3(-2.3, 3.4, -3.0), Vector3(2.3, 3.4, -3.0), 0.5)
	k = _new(o, "slide_3")
	_tent(k, Vector3(0, 11.0, -1.0), 1.25, 1.9, F.BERRY, F.HONEY, 10, 0.9)
	for i in 4:
		var a := TAU * i / 4 + PI / 4
		_turret(k, Vector3(cos(a) * 1.85, 8.0, -1.0 + sin(a) * 1.85), 0.34, 1.7, F.CREAM, [F.BERRY, SEA][i % 2], 1.3, F.HONEY)
		k.paint(F.CREAM.darkened(0.06), 0.15).push(Vector3(cos(a) * 1.85, 7.45, -1.0 + sin(a) * 1.85)).lathe([Vector2(0.03, 0), Vector2(0.42, 0.62)], 10).pop()
	for s: float in [-1.0, 1.0]:
		_line(k, Vector3(s * 1.3, 9.2, -2.2), Vector3(s * 2.3, 5.0, -3.3), 0.2)
		_bush(k, Vector3(s * 2.45, 0, -2.2), 0.8, F.ROSE)

	# Giraffe: Akazien und Blütenkranz, dann Krone und Giraffenkinder
	k = _new(o, "giraffe_2")
	for e: Array in [[-2.3, -3.2, 2.6], [2.35, -3.1, 3.1]]:
		var p := Vector3(e[0], 0, e[1])
		k.paint(Color("8d6446"), 0.1).tube([p, p + Vector3(0.1, e[2] * 0.6, 0), p + Vector3(-0.05, e[2], 0)], [0.17, 0.12, 0.1], 7, false)
		for j in 4:
			_egg(k, p + Vector3(cos(j * 1.6) * 0.5, e[2] + 0.15 * (j % 2), sin(j * 1.6) * 0.4), Vector3(0.75, 0.26, 0.62), Color("8fae5a").lightened(0.05 * j), Vector3.ZERO, 0.05, 0.0, 8)
	k = _new(o, "giraffe_2_on")
	for i in 12:
		var a := TAU * i / 12
		_ball(k, Vector3(cos(a) * 0.68, -0.42 + sin(a) * -0.08, sin(a) * 0.68), 0.2, [F.ROSE, F.CREAM, F.LAV, F.HONEY][i % 4], 0.2, 0.0, 8)
	k = _new(o, "giraffe_3")
	for e: Array in [[-2.2, 1.2, 1.0, 25], [2.2, 0.9, 1.25, -30], [2.3, -0.4, 0.8, -10]]:
		_calf(k, Vector3(e[0], 0, e[1]), e[2], e[3])
	k = _new(o, "giraffe_3_on")
	_crown(k, Vector3(0, 1.15, 0.0), 0.46)
	_bulbs(k, Vector3(0, -0.6, 0), 0.72, 12, 0.08)

	# Schaukelpanda: Bambuswald, dann Pagode
	k = _new(o, "panda_2")
	for i in 14:
		var side := -1.0 if i < 7 else 1.0
		var e: Vector2 = [Vector2(4.3, -3.6), Vector2(4.7, -3.3), Vector2(4.75, -2.1), Vector2(4.72, -2.7), Vector2(4.35, -2.4), Vector2(4.75, 0.4), Vector2(4.7, 1.7)][i % 7]
		var p := Vector3(side * e.x, 0, e.y)
		var h := (3.6 if i % 7 < 5 else 1.9) + 1.0 * ((i * 5) % 3) * (1.0 if i % 7 < 5 else 0.4)
		k.paint(Color("8fae5a").darkened(0.05 * (i % 3)), 0.3).push(p).cyl(0.12, h, 0.03, 8).pop()
		for j in int(h / 0.8):
			k.paint(Color("6f9a57"), 0.2).push(p + Vector3(0, 0.6 + j * 0.8, 0)).torus(0.135, 0.035, 8, 4).pop()
		for j in 4:
			_egg(k, p + Vector3(cos(j * 1.9) * 0.3, h - 0.3 - j * 0.35, sin(j * 1.9) * 0.2), Vector3(0.36, 0.04, 0.12), Color("9dbb58"), Vector3(0, j * 100, -20), 0.1, 0.0, 6)
	for s: float in [-1.0, 1.0]:
		_lampion(k, Vector3(s * 4.55, 2.2, 1.2), 0.32, F.BERRY)
		_post(k, Vector3(s * 4.55, 0, 1.2), 1.75, 0.05)
	k = _new(o, "panda_3")
	for lay in 2:
		var y := 7.4 + lay * 1.7
		var w := 5.0 - lay * 1.9
		k.push(Vector3(0, y, -1.0))
		for s: float in [-1.0, 1.0]:
			for i in 14:
				var t := (i + 0.5) / 14.0 * 2.0 - 1.0
				var lift := pow(absf(t), 3.0) * 0.55
				k.paint(F.BERRY.darkened(0.06 * (i % 2)), 0.25).push(Vector3(t * w, 0.35 + lift, s * 0.95), Vector3(s * 26, 0, t * 9)).rbox(Vector3(w / 7.0 + 0.03, 0.12, 2.1), 0.05, 1).pop()
		k.paint(F.GOLD, 0.8).rod(Vector3(-w * 0.86, 0.95, 0), Vector3(w * 0.86, 0.95, 0), 0.12, 8)
		for s: float in [-1.0, 1.0]:
			_ball(k, Vector3(s * w * 0.88, 1.0, 0), 0.22, F.GOLD, 0.8)
			for z: float in [-1.0, 1.0]:
				_lampion(k, Vector3(s * w * 0.86, 0.15, z * 1.7), 0.3, F.HONEY)
		if lay == 0:
			k.paint(F.CREAM, 0.2).push(Vector3(0, 1.3, 0)).rbox(Vector3(5.2, 1.1, 1.5), 0.08, 1).pop()
			for i in 5:
				k.paint(F.GLOW, 0.4, 1.0).push(Vector3(-2.0 + i, 1.35, 0.76)).rbox(Vector3(0.6, 0.6, 0.04), 0.02, 1).pop()
		k.pop()
	for s: float in [-1.0, 1.0]:
		for z: float in [-2.2, 0.2]:
			k.paint(F.BERRY, 0.3).push(Vector3(s * 4.55, 0, z)).cyl(0.17, 7.5, 0.04, 10).pop()

	# Riesenpropeller: Sonnenkranz, dann Diner mit Soßentürmen
	k = _new(o, "prop_2")
	k.push(Vector3(0, 5.3, -2.15))
	for i in 16:
		var a := TAU * i / 16
		k.paint(F.HONEY if i % 2 else F.PEACH, 0.3, 0.3).push(Vector3(cos(a), sin(a), 0) * 1.7, Vector3(0, 0, rad_to_deg(a) - 90)).prism(PackedVector2Array([Vector2(-0.26, -0.5), Vector2(0.26, -0.5), Vector2(0, 0.75 if i % 2 else 0.4)]), 0.12).pop()
		_bulb(k, Vector3(cos(a) * 1.12, sin(a) * 1.12, 0.1), 0.09)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 4.2, 0, 0.5))
		k.paint(F.BERRY if s < 0 else F.HONEY, 0.4).lathe([Vector2(0.5, 0), Vector2(0.55, 0.2), Vector2(0.55, 1.7), Vector2(0.4, 2.0), Vector2(0.24, 2.1)], 18)
		k.paint(F.CREAM, 0.3).push(Vector3(0, 2.05, 0)).lathe([Vector2(0.27, 0), Vector2(0.27, 0.2), Vector2(0.08, 0.75), Vector2(0, 0.78)], 14).pop()
		_egg(k, Vector3(0, 1.0, 0.5), Vector3(0.34, 0.42, 0.1), F.CREAM, Vector3.ZERO, 0.2)
		k.pop()
	k = _new(o, "prop_3")
	k.paint(F.CREAM, 0.2).push(Vector3(0, 1.35, -2.75)).rbox(Vector3(8.6, 2.7, 0.36), 0.08, 1).pop()
	for i in 9:
		k.paint(F.BERRY if i % 2 else SEA, 0.25).push(Vector3(-3.84 + i * 0.96, 2.95, -2.55)).sph(Vector3(0.5, 0.36, 0.3), 9, 6).pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 4.1, 0, -2.4))
		k.paint(F.CREAM, 0.3).lathe([Vector2(0.62, 0), Vector2(0.95, 4.2), Vector2(0.88, 4.2), Vector2(0.8, 3.9)], 20)
		k.lathe([Vector2(0.64, 0.02), Vector2(0.96, 4.1)], 20, [F.BERRY, F.CREAM])
		k.paint(Color("8d5a3a"), 0.6).push(Vector3(0, 3.95, 0)).lathe([Vector2(0.88, 0), Vector2(0, 0.1)], 18).pop()
		for i in 5:
			_egg(k, Vector3(cos(i * 1.25) * 0.42, 4.2 + 0.1 * (i % 2), sin(i * 1.25) * 0.42), Vector3(0.42, 0.34, 0.42), Color("fffaf2"), Vector3.ZERO, 0.1)
		_ball(k, Vector3(0, 4.72, 0), 0.24, F.BERRY, 0.7)
		k.paint(SEA, 0.4).rod(Vector3(0.3, 4.0, 0.2), Vector3(0.65, 5.6, 0.3), 0.08, 8)
		k.pop()
		_line(k, Vector3(s * 4.1, 4.3, -2.4), Vector3(0, 6.4, -2.2), 0.4)

	# Vulkan: Palmen und Fackeln, dann ein richtiger Berg
	k = _new(o, "volcano_2")
	for e: Array in [[-3.6, -3.0, 2.6, 0.5, 0], [3.5, -3.1, 3.0, 0.5, 180], [-3.9, 1.1, 1.9, 0.4, 40], [3.9, 1.1, 2.1, 0.4, 150]]:
		_palm(k, Vector3(e[0], 0, e[1]), e[2], e[3], e[4])
	for i in 6:
		var a := TAU * i / 6 + 0.3
		var p := Vector3(cos(a) * 2.7, 0, -1.4 + sin(a) * 2.2)
		_post(k, p, 0.9, 0.06, Color("8d6446"))
		k.paint(LAVA, 0.3, 1.4).push(p + Vector3(0, 0.9, 0)).lathe([Vector2(0.03, 0), Vector2(0.17, 0.16), Vector2(0.1, 0.38), Vector2(0, 0.58)], 8).pop()
	k = _new(o, "volcano_3")
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 2.5, 0, -3.35))
		k.paint(Color("8a5a44"), 0.05).lathe([Vector2(1.7, 0), Vector2(1.2, 1.5), Vector2(0.72, 3.4), Vector2(0.5, 4.3), Vector2(0.36, 4.15)], 11)
		k.paint(LAVA, 0.4, 1.5).push(Vector3(0, 4.1, 0)).lathe([Vector2(0.4, 0), Vector2(0, 0.12)], 10).pop()
		for i in 4:
			var a := i * 1.5 + 0.6
			k.paint(LAVA, 0.4, 1.0).tube([Vector3(cos(a) * 0.5, 4.25, sin(a) * 0.5), Vector3(cos(a) * 0.86, 3.2, sin(a) * 0.86), Vector3(cos(a + 0.2) * 1.2, 1.9, sin(a + 0.2) * 1.2)], [0.13, 0.12, 0.05], 6)
		for i in 5:
			_egg(k, Vector3(cos(i * 2.2) * 0.35 * (1 + i * 0.3), 4.9 + i * 0.5, sin(i * 2.2) * 0.3), Vector3.ONE * (0.34 + i * 0.09), Color("f3e6dc"), Vector3.ZERO, 0.05, 0.0, 14)
		k.pop()
		# Steinkopf
		k.push(Vector3(s * 4.2, 0, 0.0), Vector3(0, -s * 25, 0))
		k.paint(Color("a39684"), 0.05).push(Vector3(0, 0.9, 0)).rbox(Vector3(0.95, 1.8, 0.8), 0.18, 2).pop()
		k.push(Vector3(0, 1.35, 0.40)).rbox(Vector3(0.9, 0.2, 0.22), 0.08, 1).pop()
		k.push(Vector3(0, 0.95, 0.46)).rbox(Vector3(0.24, 0.66, 0.26), 0.08, 1).pop()
		for t: float in [-1.0, 1.0]:
			_egg(k, Vector3(t * 0.24, 1.12, 0.42), Vector3(0.12, 0.08, 0.05), F.HONEY, Vector3.ZERO, 0.4, 0.8)
		k.pop()

	# Verrückter Bus: bunte Straße, dann Großstadt
	k = _new(o, "bus_2")
	for i in 5:
		_house(k, Vector3(-3.9 + i * 1.95, 0, -2.75 + 0.0), Vector3(1.5, 2.2 + 0.7 * ((i * 2) % 3), 0.5), [F.ROSE, F.HONEY, F.CREAM, Color("86cdb4"), F.LAV][i], [F.DUSK, F.BERRY, TEAL, F.PEACH, F.DUSK][i])
	for s: float in [-1.0, 1.0]:
		_bush(k, Vector3(s * 4.45, 0, 0.7), 0.8, F.ROSE)
	k = _new(o, "bus_3")
	for i in 4:
		var x: float = [-3.0, -1.0, 1.0, 3.0][i]
		var h: float = [6.2, 7.6, 6.9, 5.7][i]
		_house(k, Vector3(x, 0, -2.95), Vector3(1.25, h, 0.42), [SEA, F.PEACH, F.LAV, F.CREAM][i], [F.BERRY, F.DUSK, F.HONEY, TEAL][i])
		_flag(k, Vector3(x, h + 0.9, -2.95), [F.HONEY, F.ROSE, SEA, F.LAV][i])
	_rainbow(k, Vector3(0, 4.6, -3.25), 4.0, 0.13)
	for s: float in [-1.0, 1.0]:
		_post(k, Vector3(s * 4.55, 0, 0.9), 3.3)
	_line(k, Vector3(-4.55, 3.2, 0.9), Vector3(4.55, 3.2, 0.9), 0.4)


static func _calf(k: MeshKit, p: Vector3, s: float, turn: float) -> void:
	k.push(p, Vector3(0, turn, 0), Vector3.ONE * s)
	var c := F.HONEY
	for x: float in [-0.17, 0.17]:
		for z: float in [-0.3, 0.3]:
			k.paint(c, 0.2).push(Vector3(x, 0, z)).cyl(0.075, 0.75, 0.02, 7).pop()
			k.paint(Color("8d5a3a"), 0.2).push(Vector3(x, 0, z)).cyl(0.085, 0.12, 0.02, 7).pop()
	_egg(k, Vector3(0, 0.88, 0), Vector3(0.3, 0.3, 0.5), c)
	k.paint(c, 0.2).tube([Vector3(0, 1.0, 0.35), Vector3(0, 1.5, 0.52), Vector3(0, 1.95, 0.56)], [0.17, 0.13, 0.12], 8)
	_egg(k, Vector3(0, 2.05, 0.68), Vector3(0.19, 0.18, 0.28), c)
	_egg(k, Vector3(0, 1.99, 0.9), Vector3(0.15, 0.12, 0.13), F.CREAM)
	for t: float in [-1.0, 1.0]:
		M.eye(k, Vector3(t * 0.15, 2.13, 0.80), 0.075)
		k.paint(Color("8d5a3a"), 0.2).rod(Vector3(t * 0.08, 2.2, 0.6), Vector3(t * 0.1, 2.45, 0.56), 0.03, 5)
		_ball(k, Vector3(t * 0.1, 2.47, 0.56), 0.05, Color("8d5a3a"), 0.2, 0.0, 6)
		_egg(k, Vector3(t * 0.27, 2.12, 0.56), Vector3(0.13, 0.06, 0.05), c, Vector3(0, 0, t * 20))
		for j in 3:
			_egg(k, Vector3(t * 0.27, 0.85 + 0.12 * (j % 2), -0.26 + j * 0.24), Vector3(0.06, 0.1, 0.1), Color("a8683c"), Vector3.ZERO, 0.15, 0.0, 7)
	k.pop()


static func _tracks(o: Dictionary) -> void:
	# Spukvilla: Mittelturm und Zaun, dann Mond und Riesenkürbis
	var k := _new(o, "ghost_2")
	_turret(k, Vector3(0, 5.0, -2.6), 0.95, 3.0, NIGHT.lightened(0.12), Color("4a3d6b"), 2.6, F.PEACH)
	for s: float in [-1.0, 1.0]:
		for i in 6:
			var p := Vector3(s * (1.7 + i * 0.6), 0, 1.85)
			k.paint(Color("4a4258"), 0.3).push(p).cyl(0.04, 0.85, 0.01, 6).pop()
			k.push(p + Vector3(0, 0.85, 0)).lathe([Vector2(0.07, 0), Vector2(0, 0.2)], 6).pop()
		k.rod(Vector3(s * 1.7, 0.6, 1.85), Vector3(s * 4.7, 0.6, 1.85), 0.03, 5)
		_lampion(k, Vector3(s * 4.6, 1.5, 0.9), 0.3, F.PEACH)
		k.paint(Color("4a4258"), 0.3).tube([Vector3(s * 4.75, 0, 0.9), Vector3(s * 4.75, 1.8, 0.9), Vector3(s * 4.6, 2.05, 0.9)], 0.05, 6)
	k = _new(o, "ghost_3")
	k.paint(F.HONEY.lerp(F.CREAM, 0.3), 0.3, 0.9).push(Vector3(2.4, 11.2, -4.0)).sph(Vector3(1.5, 1.5, 0.35), 24, 14).pop()
	for e: Array in [[1.2, 10.4, 1.0], [3.3, 11.9, 0.8], [-1.9, 10.6, 0.9]]:
		k.push(Vector3(e[0], e[1], -3.55), Vector3.ZERO, Vector3.ONE * e[2])
		_egg(k, Vector3.ZERO, Vector3(0.16, 0.2, 0.12), Color("4a3d6b"))
		for s: float in [-1.0, 1.0]:
			k.paint(Color("4a3d6b"), 0.15).push(Vector3(s * 0.42, 0.1, 0), Vector3(0, 0, s * 16)).prism(PackedVector2Array([Vector2(-0.36, 0.06), Vector2(0, 0.16), Vector2(0.4, 0.05), Vector2(0.24, -0.12), Vector2(0.08, -0.03), Vector2(-0.1, -0.14), Vector2(-0.24, -0.04)]), 0.05).pop()
		k.pop()
	for s: float in [-1.0, 1.0]:
		_turret(k, Vector3(s * 4.3, 0, -3.3), 0.7, 8.6, NIGHT.lightened(0.18), Color("4a3d6b"), 3.0, F.PEACH)
		k.push(Vector3(s * 3.9, 0.7, 1.0))      # Kürbis mit Gesicht
		for i in 9:
			var a := TAU * i / 9
			_egg(k, Vector3(cos(a) * 0.42, 0, sin(a) * 0.42), Vector3(0.42, 0.66, 0.42), Color("ea8f45").darkened(0.05 * (i % 2)), Vector3.ZERO, 0.25)
		k.paint(F.PINE, 0.1).tube([Vector3(0, 0.55, 0), Vector3(0.05, 0.9, 0), Vector3(0.2, 1.05, 0)], [0.12, 0.09, 0.06], 6)
		for t: float in [-1.0, 1.0]:
			k.paint(F.GLOW, 0.4, 1.6).push(Vector3(t * 0.28, 0.16, 0.76)).prism(PackedVector2Array([Vector2(-0.14, -0.1), Vector2(0.14, -0.1), Vector2(0, 0.16)]), 0.14).pop()
		k.push(Vector3(0, -0.24, 0.80)).prism(PackedVector2Array([Vector2(-0.4, 0.12), Vector2(-0.2, 0.02), Vector2(-0.1, 0.1), Vector2(0.1, 0.0), Vector2(0.2, 0.08), Vector2(0.4, 0.12), Vector2(0.22, -0.16), Vector2(-0.22, -0.16)]), 0.12).pop()
		k.pop()

	# Bummelbahn: Bahnhof und Windmühle, dann eine Burg auf dem Berg
	k = _new(o, "train_2")
	_house(k, Vector3(-3.0, 0.05, 0.6), Vector3(1.7, 1.5, 1.1), F.CREAM, F.BERRY)
	_turret(k, Vector3(-1.9, 0.05, 0.6), 0.36, 2.6, F.CREAM, F.BERRY, 1.1, F.HONEY)
	k.push(Vector3(3.1, 0.05, 0.2))
	k.paint(F.CREAM, 0.15).lathe([Vector2(0.68, 0), Vector2(0.46, 2.1), Vector2(0, 2.1)], 12)
	k.paint(F.DUSK, 0.2).push(Vector3(0, 2.05, 0)).lathe([Vector2(0.6, 0), Vector2(0.3, 0.45), Vector2(0, 0.65)], 12).pop()
	for i in 4:
		var a := TAU * i / 4 + 0.4
		k.paint(TIMBER_(), 0.1).push(Vector3(cos(a) * 0.72, 2.0 + sin(a) * 0.72, 0.66), Vector3(0, 0, rad_to_deg(a))).rbox(Vector3(1.3, 0.3, 0.05), 0.02, 1).pop()
	_ball(k, Vector3(0, 2.0, 0.68), 0.12, F.GOLD, 0.8)
	k.pop()
	k = _new(o, "train_3")
	k.paint(Color("8fae5a"), 0.05).push(Vector3(0.2, 0, -1.4)).lathe([Vector2(2.6, 0), Vector2(2.2, 0.8), Vector2(1.3, 1.7), Vector2(0, 1.9)], 18).pop()
	for e: Array in [[0.2, -1.4, 0.8, 3.6, 2.0], [-0.95, -1.1, 0.5, 2.3, 1.5], [1.35, -1.1, 0.5, 2.6, 1.5], [0.2, -0.4, 0.4, 1.5, 1.1]]:
		_turret(k, Vector3(e[0], 1.35, e[1]), e[2], e[3], F.CREAM, [F.DUSK, F.BERRY][int(e[2] * 10) % 2], e[4], F.HONEY)
	for i in 7:
		_fir(k, Vector3(0.2, 0, -1.4) + Vector3(cos(i * 0.9 + 0.2) * 2.4, 0.3, sin(i * 0.9 + 0.2) * 2.0), 0.6 + 0.12 * (i % 3))

	# Käsemaus: Käseturm, dann Käseschloss
	k = _new(o, "mouse_2")
	_cheese(k, Vector3(-4.6, 0, 0.4), 1.5, 2.2, 30)
	_cheese(k, Vector3(3.7, 0, 0.4), 0.95, 1.5, -40)
	k = _new(o, "mouse_3")
	for e: Array in [[-2.1, 0.95, 0.78, 6.4, 2.4], [-3.5, 0.9, 0.55, 4.4, 1.8], [-0.8, 0.95, 0.52, 4.9, 1.8]]:
		_turret(k, Vector3(e[0], 0.6, e[1]), e[2], e[3], F.HONEY, F.BERRY, e[4], F.CREAM)
		for i in 6:
			_egg(k, Vector3(e[0] + sin(i * 2.4) * e[2] * 0.93, 1.6 + i * 0.6, e[1] + cos(i * 2.4) * e[2] * 0.93), Vector3(0.18, 0.2, 0.1), F.HONEY.darkened(0.22), Vector3(0, rad_to_deg(i * 2.4), 0), 0.1, 0.0, 7)

	# Kamelkarawane: Basar, dann Palast
	k = _new(o, "caravan_2")
	_tent(k, Vector3(-2.9, 2.0, -1.2), 1.25, 1.1, F.BERRY, F.CREAM, 10, 0.6)
	for i in 5:
		var a := TAU * i / 5
		_post(k, Vector3(-2.9 + cos(a) * 1.1, 0, -1.2 + sin(a) * 1.1), 2.05, 0.06)
	for e: Array in [[6.4, -4.5, 3.2, 180], [-6.5, 2.2, 2.4, 0], [6.5, 2.2, 2.6, 180]]:
		_palm(k, Vector3(e[0], 0, e[1]), e[2], 0.5, e[3])
	k = _new(o, "caravan_3")
	_onion(k, Vector3(1.0, 0, -1.5), 1.1, 3.9, TEAL)
	_onion(k, Vector3(-0.6, 0, -1.8), 0.52, 4.9, F.HONEY)
	_onion(k, Vector3(2.6, 0, -1.8), 0.52, 5.2, F.HONEY)
	for s: float in [-1.0, 1.0]:
		_onion(k, Vector3(s * 6.45, 0, -4.4), 0.36, 5.6, F.BERRY)
		_line(k, Vector3(s * 6.4, 6.4, -4.4), Vector3(1.0, 7.6, -1.5), 0.5)

	# Teppich
	k = _new(o, "carpet_2")
	for s: float in [-1.0, 1.0]:
		_onion(k, Vector3(s * 4.2, 0, -3.3), 0.48, 4.9, F.HONEY)
		_palm(k, Vector3(s * 4.3, 0, 1.0), 2.4, 0.45, 90 + s * 90)
	_line(k, Vector3(-4.2, 4.8, -3.2), Vector3(4.2, 4.8, -3.2), 0.6)
	k = _new(o, "carpet_3")
	_onion(k, Vector3(0, 5.2, -3.6), 1.15, 2.4, F.BERRY)
	for s: float in [-1.0, 1.0]:
		_onion(k, Vector3(s * 2.1, 2.4, -3.8), 0.6, 4.1, TEAL)
		_line(k, Vector3(s * 4.2, 6.6, -3.4), Vector3(s * 0.9, 8.2, -3.4), 0.3)
	k.paint(F.HONEY, 0.5, 0.6).push(Vector3(0, 11.6, -3.6), Vector3(0, 0, -15)).prism(_crescent(0.75), 0.28).pop()

	# Eisbob
	k = _new(o, "bob_2")
	for s: float in [-1.0, 1.0]:
		_fir(k, Vector3(s * 6.4, 0, -5.55), 1.2, true)
		_crystal(k, Vector3(s * 6.5, 0, 3.45), 1.9, 0.3, ICE)
		_crystal(k, Vector3(s * 6.15, 0, 3.6), 1.1, 0.22, ICE.lightened(0.2), Vector3(0, 0, s * -14))
		_fir(k, Vector3(s * 4.5, 0, 0.5), 0.85, true)
		_crystal(k, Vector3(s * 4.1, 0, 1.4), 1.5, 0.26, ICE)
	_star(k, Vector3(0.1, 5.3, -1.6), 0.45)
	k = _new(o, "bob_3")
	_palace(k, Vector3(0.1, 2.3, -2.0), 1.12)

	# Lianenbahn: Baumhäuser
	k = _new(o, "zip_2")
	_treehouse(k, Vector3(-0.6, 0, -0.6), 3.0, 1.0)
	for i in 6:
		_flower(k, Vector3(-5.8 + i * 2.2, 0, 4.0 - 0.3 * (i % 2)) if absf(-5.8 + i * 2.2) > 1.6 else Vector3(-6.2, 0, 1.0 - i), 0.9, 0.36, [F.ROSE, F.HONEY, F.LAV][i % 3])
	k = _new(o, "zip_3")
	_treehouse(k, Vector3(2.5, 0, -2.0), 5.2, 1.25)
	_treehouse(k, Vector3(-3.2, 0, 0.9), 4.1, 0.9)
	k.paint(TIMBER_(), 0.1).tube([Vector3(1.4, 5.3, -1.8), Vector3(-0.6, 4.4, -0.6), Vector3(-2.4, 4.3, 0.7)], 0.07, 6)
	_line(k, Vector3(2.5, 7.4, -2.0), Vector3(-3.2, 6.0, 0.9), 0.8)

	# Sternschnuppe
	k = _new(o, "comet_2")
	for e: Array in [[-4.45, 1.9, 0.6, 0.36, F.ROSE], [4.5, 2.1, 0.8, 0.40, SEA], [-6.5, 1.7, 3.4, 0.34, F.HONEY], [6.5, 1.9, 3.4, 0.36, F.LAV]]:
		var p := Vector3(e[0], e[1], e[2])
		_post(k, Vector3(p.x, 0, p.z), p.y - e[3] * 0.8, 0.05)
		_ball(k, p, e[3], e[4], 0.4, 0.15, 16)
		k.paint(F.GOLD, 0.7).push(p, Vector3(18, 0, -16)).torus(e[3] * 1.5, e[3] * 0.10, 26, 5).pop()
	for s: float in [-1.0, 1.0]:
		_post(k, Vector3(s * 6.6, 0, -5.65), 8.4, 0.09)
		_star(k, Vector3(s * 6.6, 8.9, -5.65), 0.42)
	_line(k, Vector3(-6.6, 8.3, -5.65), Vector3(6.6, 8.3, -5.65), 0.5)
	for i in 5:
		_star(k, Vector3(-4.4 + i * 2.2, 7.75 + 0.12 * absf(i - 2.0), -5.65), 0.32)
	k = _new(o, "comet_3")
	_cloud(k, Vector3(0, 4.2, -1.4), 2.6)
	for e: Array in [[0.0, -1.4, 0.7, 3.0, 1.9], [-1.1, -1.2, 0.45, 2.0, 1.4], [1.1, -1.2, 0.45, 2.2, 1.4]]:
		_turret(k, Vector3(e[0], 5.4, e[1]), e[2], e[3], F.CREAM, [F.LAV, F.ROSE][int(e[2] * 10) % 2], e[4], F.HONEY)
	k.paint(F.CREAM, 0.2).push(Vector3(0, 0, -1.4)).cyl(0.4, 4.0, 0.05, 12).pop()

	# Himmelsräder
	k = _new(o, "cycle_2")
	_rainbow(k, Vector3(0, 0, -1.2), 4.9, 0.18)
	for s: float in [-1.0, 1.0]:
		_cloud(k, Vector3(s * 4.2, 0.4, -1.0), 1.3)
	k = _new(o, "cycle_3")
	_cloud(k, Vector3(0, 5.7, -1.2), 2.2)
	for e: Array in [[0.0, 0.62, 2.6, 1.7], [-1.0, 0.42, 1.7, 1.3], [1.0, 0.42, 1.9, 1.3]]:
		_turret(k, Vector3(e[0], 6.6, -1.2), e[1], e[2], F.CREAM, [F.ROSE, SEA][int(e[1] * 10) % 2], e[3], F.HONEY)
	for s: float in [-1.0, 1.0]:
		_balloon(k, Vector3(s * 3.1, 9.6, -1.2), 0.95, [[F.ROSE, F.CREAM], [SEA, F.CREAM]][int(s > 0)])
		k.paint(Color("a9805a"), 0.1).push(Vector3(s * 3.1, 7.7, -1.2)).cyl(0.3, 0.4, 0.05, 10, 0.36).pop()
		for t: float in [-1.0, 1.0]:
			k.paint(F.CREAM, 0.1).rod(Vector3(s * 3.1 + t * 0.3, 8.05, -1.2), Vector3(s * 3.1 + t * 0.55, 8.8, -1.2), 0.02, 4)
		k.rod(Vector3(s * 1.4, 6.0, -1.2), Vector3(s * 3.1, 7.7, -1.2), 0.03, 5)

	# Rollpizza
	k = _new(o, "rollpizza_2")
	for s: float in [-1.0, 1.0]:
		_turret(k, Vector3(s * 5.9, 0, 0.8), 0.45, 2.6, Color("f0d9b0"), F.BERRY, 1.2, Color("7fa65a"))
		for i in 6:
			_egg(k, Vector3(s * (4.4 + 0.25 * i), 3.6 - i * 0.12, -3.0), Vector3(0.12, 0.3, 0.12), F.BERRY, Vector3(0, 0, 15 - i * 6), 0.5, 0.0, 7)
	_canopy(k, Vector3(0, 4.7, -3.2), 6.4, 1.6, 0.6, Color("7fa65a"), F.CREAM, 12)
	for s: float in [-1.0, 1.0]:
		_post(k, Vector3(s * 3.0, 0, -3.5), 4.7, 0.09)
	k = _new(o, "rollpizza_3")
	k.push(Vector3(0, 5.3, -3.2))      # Kochmütze mit Gesicht
	k.paint(Color("f0b48c"), 0.2).push(Vector3(0, 0.9, 0)).sph(Vector3(1.25, 1.15, 0.9), 20, 13).pop()
	k.paint(Color("fffaf2"), 0.1).push(Vector3(0, 1.5, 0)).cyl(1.1, 0.8, 0.1, 22).pop()
	for i in 7:
		var a := TAU * i / 7
		_ball(k, Vector3(cos(a) * 0.72, 2.6, sin(a) * 0.55), 0.62, Color("fffaf2"), 0.1, 0.0, 12)
	_ball(k, Vector3(0, 2.9, 0), 0.7, Color("fffaf2"), 0.1, 0.0, 12)
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.38, 1.05, 0.8), 0.22)
		_egg(k, Vector3(s * 0.36, 0.52, 0.92), Vector3(0.42, 0.15, 0.14), Color("5a3b2c"), Vector3(0, 0, -s * 14))
	_ball(k, Vector3(0, 0.78, 0.98), 0.2, Color("e59c78"), 0.3)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 5.9, 0, -3.0), Vector3(0, 0, -s * 4))
		for i in 6:
			k.paint(F.CREAM.darkened(0.04 * (i % 2)), 0.15).push(Vector3(0, i * 0.95, 0)).lathe([Vector2(0.62, 0), Vector2(0.62, 0.1), Vector2(0.5, 0.14), Vector2(0.5, 0.86), Vector2(0.64, 0.95), Vector2(0, 0.95)], 16).pop()
			for j in 8:
				var a := TAU * j / 8
				k.paint(F.PEACH, 0.2).push(Vector3(cos(a) * 0.58, i * 0.95 + 0.1, sin(a) * 0.58)).cyl(0.045, 0.8, 0.01, 5).pop()
		_flag(k, Vector3(0, 5.7, 0), [F.BERRY, Color("7fa65a")][int(s > 0)], 1.2)
		k.pop()

	# Fun House
	k = _new(o, "fun_2")
	for s: float in [-1.0, 1.0]:
		_turret(k, Vector3(s * 6.2, 0, -3.0), 0.62, 6.6, F.CREAM, [F.ROSE, SEA][int(s > 0)], 2.3, F.HONEY)
		for i in 12:
			_bulb(k, Vector3(s * 5.45, 0.8 + i * 0.5, -2.45), 0.1)
	k = _new(o, "fun_3")
	k.push(Vector3(0, 8.7, -2.9))       # Riesenzylinder für den Clown
	k.paint(F.DUSK, 0.35).lathe([Vector2(1.25, 0), Vector2(1.25, 0.12), Vector2(0.72, 0.16), Vector2(0.84, 1.5), Vector2(0, 1.54)], 24)
	k.paint(F.HONEY, 0.4).push(Vector3(0, 0.36, 0)).torus(0.75, 0.12, 24, 6).pop()
	k.pop()
	_flower(k, Vector3(0.55, 9.6, -2.6), 1.3, 0.5, F.ROSE)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 3.4, 7.2, -2.7), Vector3(0, 0, -s * 14))      # winkende Handschuhe
		k.paint(Color("fffaf2"), 0.2).push(Vector3(0, 0, 0)).sph(Vector3(0.62, 0.66, 0.34), 14, 9).pop()
		for i in 4:
			_egg(k, Vector3(-0.42 + i * 0.28, 0.72 - absf(i - 1.5) * 0.08, 0), Vector3(0.15, 0.42, 0.16), Color("fffaf2"), Vector3(0, 0, 14 - i * 9), 0.2)
		_egg(k, Vector3(-s * 0.66, 0.05, 0), Vector3(0.36, 0.15, 0.16), Color("fffaf2"), Vector3(0, 0, s * -30), 0.2)
		k.paint(F.BERRY, 0.3).push(Vector3(0, -0.66, 0)).cyl(0.42, 0.34, 0.06, 14).pop()
		k.paint(SEA, 0.2).push(Vector3(0, -2.0, 0)).cyl(0.26, 1.4, 0.03, 12).pop()
		k.pop()
		_line(k, Vector3(s * 6.2, 6.6, -2.4), Vector3(0, 9.0, -2.0), 0.7)

	# Autoscooter: Pavillon
	k = _new(o, "bumper_2")
	for s: float in [-1.0, 1.0]:
		_canopy(k, Vector3(s * 4.55, 3.9, -1.0), 0.9, 8.0, 0.35, F.BERRY, F.CREAM, 3)
	_line(k, Vector3(-4.5, 4.3, -4.8), Vector3(4.5, 4.3, -4.8), 0.4)
	_crab(k, Vector3(0, 4.4, -4.75), 1.0)
	for s: float in [-1.0, 1.0]:
		_post(k, Vector3(s * 1.6, 0, -4.8), 3.9, 0.08)
	k = _new(o, "bumper_3")
	_canopy(k, Vector3(0, 4.1, -1.0), 10.0, 8.6, 1.9, F.BERRY, F.CREAM, 16)
	for x in 3:
		for s: float in [-1.0, 1.0]:
			if not (x == 1 and s > 0.0):
				_post(k, Vector3((x - 1) * 4.7, 0, -1.0 + s * 4.1), 4.1, 0.1)
	_crab(k, Vector3(0, 6.7, -1.0), 1.9)


static func TIMBER_() -> Color:
	return Color("b98658")


static func _cheese(k: MeshKit, p: Vector3, r: float, h: float, turn: float) -> void:
	k.push(p, Vector3(0, turn, 0))
	k.paint(F.HONEY, 0.25).push(Vector3(0, h * 0.5, 0), Vector3(90, 0, 0)).prism(PackedVector2Array([Vector2(-r, -r * 0.7), Vector2(r, -r * 0.7), Vector2(0, r * 1.1)]), h).pop()
	for i in 7:
		_egg(k, Vector3(-r * 0.7 + (i % 4) * r * 0.45, h * (0.25 + 0.5 * ((i * 3) % 4) / 4.0), -r * 0.7), Vector3(0.2, 0.22, 0.09), F.HONEY.darkened(0.22), Vector3.ZERO, 0.1, 0.0, 7)
	k.pop()


static func _treehouse(k: MeshKit, p: Vector3, h: float, s: float) -> void:
	k.push(p, Vector3.ZERO, Vector3(s, 1, s))
	k.paint(Color("8d6446"), 0.1).tube([Vector3.ZERO, Vector3(0.05, h * 0.5, 0), Vector3(0, h + 1.2, 0)], [0.55, 0.38, 0.3], 9, false)
	k.paint(TIMBER_(), 0.12).push(Vector3(0, h, 0)).cyl(1.35, 0.14, 0.03, 12).pop()
	k.paint(Color("d3a672"), 0.12).push(Vector3(0, h + 0.1, 0)).lathe([Vector2(0.95, 0), Vector2(0.95, 1.25)], 9).pop()
	for i in 4:
		var a := TAU * i / 4 + 0.3
		k.paint(F.GLOW, 0.5, 1.2).push(Vector3(sin(a) * 0.93, h + 0.75, cos(a) * 0.93), Vector3(0, rad_to_deg(a), 0)).sph(Vector3(0.24, 0.28, 0.06), 9, 6).pop()
	k.paint(Color("8fae5a"), 0.05).push(Vector3(0, h + 1.25, 0)).lathe([Vector2(1.55, 0), Vector2(1.0, 0.45), Vector2(0.4, 1.0), Vector2(0, 1.45)], 11).pop()
	for i in 9:
		var a := TAU * i / 9
		k.paint(TIMBER_(), 0.1).push(Vector3(cos(a) * 1.28, h + 0.1, sin(a) * 1.28)).cyl(0.035, 0.5, 0.0, 5).pop()
	k.push(Vector3(0, h + 0.6, 0)).torus(1.28, 0.035, 20, 4).pop()
	for i in 5:
		var a := TAU * i / 5
		_lampion(k, Vector3(cos(a) * 1.4, h - 0.32, sin(a) * 1.4), 0.17, [F.HONEY, F.ROSE][i % 2])
	k.pop()


static func _crab(k: MeshKit, p: Vector3, s: float) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	var c := Color("dd6552")
	_egg(k, Vector3(0, 0.3, 0), Vector3(0.75, 0.46, 0.55), c, Vector3.ZERO, 0.4, 0.0, 16)
	for t: float in [-1.0, 1.0]:
		k.paint(c, 0.4).rod(Vector3(t * 0.24, 0.6, 0.3), Vector3(t * 0.28, 0.95, 0.36), 0.05, 6)
		M.eye(k, Vector3(t * 0.28, 1.05, 0.38), 0.17)
		k.paint(c, 0.4).tube([Vector3(t * 0.6, 0.3, 0.2), Vector3(t * 1.0, 0.45, 0.25), Vector3(t * 1.15, 0.85, 0.25)], [0.11, 0.1, 0.1], 7)
		_egg(k, Vector3(t * 1.06, 1.12, 0.25), Vector3(0.15, 0.32, 0.17), c.lightened(0.05), Vector3(0, 0, t * 18), 0.4)
		_egg(k, Vector3(t * 1.34, 1.08, 0.25), Vector3(0.11, 0.26, 0.14), c.lightened(0.05), Vector3(0, 0, -t * 22), 0.4)
		for i in 3:
			k.paint(c, 0.4).tube([Vector3(t * 0.55, 0.15, 0.2 - i * 0.22), Vector3(t * 0.95, 0.2, 0.2 - i * 0.3), Vector3(t * 1.05, -0.12, 0.2 - i * 0.34)], 0.05, 5)
	M.smile(k, Vector3(0, 0.26, 0.54), 0.2, 0.03, 0.05)
	k.pop()


## Rahsegel, gestreift und vom Wind nach +X gebläht. p = Mitte.
static func _sail(k: MeshKit, p: Vector3, w: float, h: float, c1: Color, c2: Color) -> void:
	k.push(p)
	k.paint(TIMBER_(), 0.1).rod(Vector3(0, h * 0.5, -w * 0.55), Vector3(0, h * 0.5, w * 0.55), 0.05, 6)
	for i in 7:
		for back in 2:
			var first := k.v.size()
			for y in 5:
				for e in 2:
					var u := (i + e) / 7.0 * 2.0 - 1.0
					var v := y / 4.0
					var bulge := (1.0 - u * u) * sin(v * PI * 0.85 + 0.2) * 0.42
					k.paint(c1 if i % 2 == 0 else c2, 0.08)
					k._vert(Vector3(bulge - back * 0.02, h * (0.5 - v), u * w * 0.5 * (1.0 - 0.10 * sin(v * PI))), Vector3(1.0, 0.1, u * 0.5).normalized() * (1.0 - back * 2.0))
			k._grid(first, 2, 5)
	k.pop()


static func _waters(o: Dictionary) -> void:
	# Piratenspritzer: Schatzinsel, dann das Piratenschiff
	var k := _new(o, "splash_2")
	for e: Array in [[-4.3, -4.3, 2.4, 20], [4.3, -4.3, 2.7, 160]]:
		_palm(k, Vector3(e[0], 0.3, e[1]), e[2], 0.5, e[3])
		_rock(k, Vector3(e[0], 0.2, e[1]), Vector3(1.1, 0.8, 1.0), STONE, int(e[2] * 10))
	for i in 4:
		_flag(k, Vector3(-3.0 + i * 2.0, 0.4, -4.75), [F.BERRY, F.HONEY][i % 2], 1.7)
	k = _new(o, "splash_3")
	k.push(Vector3(0, 0.0, -1.0))
	k.push(Vector3(0, 0.25, 0), Vector3(0, 0, -4))
	k.paint(Color("9a6a44"), 0.15).push(Vector3(0, 0.75, 0)).sph(Vector3(1.9, 0.75, 0.8), 18, 10).pop()
	k.push(Vector3(0, 1.0, 0)).rbox(Vector3(3.0, 0.5, 1.35), 0.2, 2).pop()
	k.push(Vector3(-1.45, 1.6, 0)).rbox(Vector3(1.1, 0.9, 1.3), 0.12, 2).pop()
	k.paint(F.GOLD, 0.7).push(Vector3(0, 1.28, 0)).rbox(Vector3(3.3, 0.1, 1.45), 0.04, 1).pop()
	k.push(Vector3(-1.45, 2.08, 0)).rbox(Vector3(1.25, 0.1, 1.45), 0.04, 1).pop()
	for x: float in [-0.35, 0.95]:
		var h := 5.4 if x < 0 else 4.4
		k.paint(Color("8d6446"), 0.1).push(Vector3(x, 1.2, 0)).cyl(0.09, h - 1.2, 0.02, 8).pop()
		for j in 2:
			var y := h - 1.0 - j * 1.45
			_sail(k, Vector3(x + 0.1, y, 0), 2.1 - j * -0.3, 1.25, F.BERRY, F.CREAM)
		_flag(k, Vector3(x, h, 0), Color("4a4258"), 0.9)
	k.paint(F.CREAM, 0.2, 0.0).rod(Vector3(1.7, 1.2, 0), Vector3(2.8, 1.9, 0), 0.07, 6)
	k.pop()
	k.pop()

	# Biberbahn: Wasserrad, dann Sägewerk
	k = _new(o, "flume_2")
	for s: float in [-1.0, 1.0]:
		_fir(k, Vector3(s * 3.9 - 0.4, 0, 1.0 if s < 0.0 else 0.3), 1.3)
	_house(k, Vector3(-3.2, 0, -0.9), Vector3(1.4, 1.6, 1.2), Color("b98658"), Color("6f9a57"))
	k.push(Vector3(-2.2, 1.25, -0.9), Vector3(0, 0, 90))
	k.paint(Color("8d6446"), 0.1).torus(1.0, 0.08, 22, 6)
	for i in 8:
		var a := TAU * i / 8
		k.rod(Vector3.ZERO, Vector3(cos(a), 0, sin(a)) * 1.0, 0.05, 5)
		k.push(Vector3(cos(a) * 1.05, 0, sin(a) * 1.05), Vector3(0, -rad_to_deg(a), 0)).rbox(Vector3(0.34, 0.5, 0.06), 0.02, 1).pop()
	k.pop()
	k = _new(o, "flume_3")
	k.paint(Color("a07a55"), 0.12)
	for i in 9:
		k.push(Vector3(2.6, 0.25 + i * 0.44, -2.85), Vector3(0, 0, 90)).push(Vector3(0, -1.5, 0)).cyl(0.23, 3.0, 0.04, 9).pop().pop()
		k.push(Vector3(1.25, 0.25 + i * 0.44, -2.85), Vector3(90, 0, 0)).push(Vector3(0, -1.1, 0)).cyl(0.22, 2.2, 0.04, 9).pop().pop()
	_canopy(k, Vector3(2.5, 4.2, -2.85), 3.8, 2.7, 1.7, Color("6f9a57"), Color("7fa863"), 8)
	_cupola(k, Vector3(2.5, 5.7, -2.85), 0.55, 0.9, F.BERRY, F.CREAM, 8)
	for t: float in [-0.7, 0.7]:
		k.paint(F.GLOW, 0.5, 1.2).push(Vector3(2.5 + t, 2.6, -2.6)).rbox(Vector3(0.7, 0.8, 0.2), 0.05, 1).pop()
	for i in 5:
		_fir(k, Vector3(-4.3 + i * 1.0, 0, -3.1 + 0.35 * (i % 2)), 1.4 + 0.3 * (i % 3))

	# Strudel-Rafting: Tempel
	k = _new(o, "raft_2")
	for e: Array in [[-6.5, -5.6, 3.0, 0], [6.5, -5.6, 3.3, 180], [-6.5, 3.5, 2.3, 60]]:
		_palm(k, Vector3(e[0], 0, e[1]), e[2], 0.55, e[3])
	for s: float in [-1.0, 1.0]:
		_post(k, Vector3(s * 1.7, 3.3, -0.8), 1.7, 0.12, STONE)
	k.paint(STONE, 0.05).push(Vector3(0, 5.1, -0.8)).rbox(Vector3(4.3, 0.34, 0.8), 0.08, 1).pop()
	_star(k, Vector3(0, 5.65, -0.8), 0.4)
	k = _new(o, "raft_3")
	for i in 5:
		var w := 3.3 - i * 0.55
		k.paint(STONE.darkened(0.05 * (i % 2)), 0.05).push(Vector3(0, 5.5 + i * 0.62, -1.4)).rbox(Vector3(w, 0.64, w * 0.72), 0.06, 1).pop()
		for j in 3:
			k.paint([TEAL, F.PEACH][i % 2], 0.3).push(Vector3((j - 1) * w * 0.3, 5.5 + i * 0.62, -1.4 + w * 0.36)).rbox(Vector3(0.24, 0.24, 0.06), 0.03, 1).pop()
	k.paint(F.GOLD, 0.85).push(Vector3(0, 8.9, -1.4)).ball(0.42, 14).pop()
	for i in 10:
		var a := TAU * i / 10
		k.push(Vector3(cos(a) * 0.72, 8.9 + sin(a) * 0.72, -1.4), Vector3(0, 0, rad_to_deg(a) - 90)).lathe([Vector2(0.13, 0), Vector2(0, 0.36)], 6).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(SEA.lightened(0.2), 0.7, 0.1).tube([Vector3(s * 1.3, 5.6, -0.4), Vector3(s * 1.75, 5.0, 0.1), Vector3(s * 1.95, 2.0, 0.5), Vector3(s * 2.1, 0.5, 0.8)], [0.22, 0.3, 0.38, 0.5], 9)
		_ball(k, Vector3(s * 2.1, 0.55, 0.9), 0.5, Color("f6fbff"), 0.1)
		_ball(k, Vector3(s * 2.5, 0.45, 0.8), 0.34, Color("f6fbff"), 0.1)

	# Waschtrommel: Seifenblasen, dann Schaumberg und Wäscheleine
	k = _new(o, "washer_2")
	for i in 14:
		var a := i * 2.4
		var r := 1.0 + (i % 4) * 0.45
		_egg(k, Vector3(cos(a) * r, 3.9 + (i % 5) * 0.42, -1.0 + sin(a) * r), Vector3.ONE * (0.22 + 0.09 * (i % 4)), ICE.lerp(F.LAV, 0.3 * (i % 3)).lightened(0.25), Vector3.ZERO, 0.95, 0.2)
	k = _new(o, "washer_3")
	for i in 26:
		var a := i * 2.4
		var r := 2.75 if i % 2 else 2.35
		_ball(k, Vector3(cos(a) * r * 1.0, 3.75 + 0.3 * (i % 3), -1.0 + sin(a) * r), 0.5 + 0.12 * (i % 3), Color("fbfdff"), 0.15, 0.0, 9)
	for s: float in [-1.0, 1.0]:
		_post(k, Vector3(s * 2.5, 3.6, -3.4), 3.4, 0.08)
	k.paint(F.CREAM, 0.1).tube([Vector3(-2.5, 6.9, -3.4), Vector3(0, 6.6, -3.4), Vector3(2.5, 6.9, -3.4)], 0.025, 4)
	for i in 5:
		var x := -1.9 + i * 0.95
		var cc: Color = [F.ROSE, SEA, F.HONEY, F.LAV, Color("86cdb4")][i]
		if i % 2 == 0:
			k.paint(cc, 0.1).push(Vector3(x, 6.15, -3.4)).rbox(Vector3(0.56, 0.8, 0.12), 0.05, 1).pop()
			for t: float in [-1.0, 1.0]:
				k.push(Vector3(x + t * 0.36, 6.32, -3.4), Vector3(0, 0, t * 38)).rbox(Vector3(0.36, 0.26, 0.1), 0.04, 1).pop()
		else:
			k.paint(cc, 0.1).tube([Vector3(x, 6.6, -3.4), Vector3(x, 6.0, -3.4), Vector3(x + 0.1, 5.85, -3.4), Vector3(x + 0.36, 5.8, -3.4)], 0.15, 8)
			k.paint(F.CREAM, 0.1).push(Vector3(x, 6.5, -3.4)).torus(0.15, 0.05, 10, 5).pop()


static func _shows(o: Dictionary) -> void:
	var k := _new(o, "puppet_2")
	for s: float in [-1.0, 1.0]:
		_turret(k, Vector3(s * 2.75, 0, -2.6), 0.5, 3.6, F.CREAM, [F.DUSK, F.LAV][int(s > 0)], 1.8, F.HONEY)
	_line(k, Vector3(-2.75, 3.5, -2.0), Vector3(2.75, 3.5, -2.0), 0.35)
	k = _new(o, "puppet_3")
	_cupola(k, Vector3(0, 5.2, -2.6), 0.75, 1.0, F.BERRY, F.CREAM, 10)
	for s: float in [-1.0, 1.0]:
		_turret(k, Vector3(s * 3.55, 0, -3.6), 0.6, 5.6, F.CREAM, [F.LAV, F.DUSK][int(s > 0)], 2.2, F.ROSE)
		_line(k, Vector3(s * 3.4, 5.4, -3.1), Vector3(0, 6.4, -2.2), 0.4)
		_bush(k, Vector3(s * 3.3, 0, 0.6), 0.9, F.ROSE)

	k = _new(o, "stage_2")
	for i in 7:
		var a := PI * (i + 0.5) / 7.0
		_star(k, Vector3(cos(a) * 5.0, 3.2 + sin(a) * 4.9, -3.4), 0.42)
	var pts := []
	for i in 21:
		var a := PI * i / 20.0
		pts.push_back(Vector3(cos(a) * 5.3, 2.6 + sin(a) * 4.9, -3.6))
	k.paint(F.GOLD, 0.8).tube(pts, 0.13, 8)
	for s: float in [-1.0, 1.0]:
		k.paint(F.CREAM, 0.2).push(Vector3(s * 5.3, 0, -3.6)).cyl(0.3, 2.65, 0.06, 12).pop()
		for i in 3:
			k.paint(Color("4a4258"), 0.2).push(Vector3(s * 5.2, 0.6 + i * 1.0, -1.7)).rbox(Vector3(0.95, 0.95, 0.8), 0.08, 1).pop()
			k.paint(F.HONEY, 0.3).push(Vector3(s * 5.2, 0.6 + i * 1.0, -1.3), Vector3(90, 0, 0)).torus(0.32, 0.05, 16, 5).pop()
	k = _new(o, "stage_3")
	for i in 11:       # Muschel hinter der Bühne
		var a := PI * (i + 0.5) / 11.0
		k.paint([F.ROSE, F.PEACH, F.HONEY, F.LAV][i % 4].lerp(F.CREAM, 0.15), 0.25, 0.15).push(Vector3(cos(a) * 3.6, 3.0 + sin(a) * 3.9, -4.55), Vector3(0, 0, rad_to_deg(a))).sph(Vector3(3.3, 0.72, 0.3), 14, 7).pop()
		_bulb(k, Vector3(cos(a) * 7.0 * 0.96, 3.0 + sin(a) * 7.0, -4.3), 0.15)
	for s: float in [-1.0, 1.0]:
		_turret(k, Vector3(s * 5.4, 0, 0.6), 0.4, 3.3, F.CREAM, F.BERRY, 1.5, F.HONEY)
	_mirror(k, Vector3(0, 8.0, -2.2), 0.7)
