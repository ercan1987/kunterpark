class_name ModelsDino
extends RefCounted
## Dinoland: die Bahnen T-Rex-Express, Dino-Karussell, Flugsaurierflug, Eiertanz, Langhalslift, Schaukel-Dreihorn,
## Geysirhüpfer, Lavafahrt und Flitzerrennen, dazu Asche und Renntier. Die Knochenhöhle und die Umbauten stehen in models_dino2.gd.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const W := preload("res://scripts/gfx/dress_dino.gd")
const K := preload("res://scripts/gfx/dino_kit.gd")
const L := preload("res://scripts/gfx/models_wild.gd")
const EARTH := Color("e8b684")


static func add(o: Dictionary) -> void:
	_land(o)
	_trex(o)
	_dinos(o)
	_pteros(o)
	_eggs(o)
	_bronto(o)
	_horns(o)
	_geysers(o)
	_lavaboat(o)
	_raptors(o)


static func _land(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Aschehäufchen mit glimmenden Bröckchen
	for e: Array in [[0.0, 0.0, 0.30, 0.13], [0.24, 0.10, 0.20, 0.09], [-0.20, 0.14, 0.18, 0.08], [0.04, -0.22, 0.17, 0.07]]:
		k.paint(Color("8d8794").lerp(Color("c9c0c6"), 0.3 * float(e[2]) / 0.3), 0.05).push(Vector3(e[0], 0.0, e[1])).sph(Vector3(e[2], e[3], e[2]), 9, 6).pop()
	for i in 6:
		var a := i * 2.4
		k.paint([Color("ff8a3a"), Color("5d5866")][i % 2], 0.3, 0.6 * (1 - i % 2)).push(Vector3(cos(a) * 0.07 * i, 0.10 - 0.012 * i, sin(a) * 0.07 * i)).ball(0.030, 5).pop()
	o["litter_ash"] = k
	k = MeshKit.new()                      # Renn-Flitzer, schaut nach +x wie die anderen Renntiere
	k.push(Vector3.ZERO, Vector3(0, 90, 0), Vector3.ONE * 1.15)
	K.raptor(k, K.TEAL, K.RUST, 22.0)
	k.paint(K.RUST, 0.2).push(Vector3(0, 0.93, -0.08)).sph(Vector3(0.17, 0.05, 0.22), 11, 5).pop()
	k.pop()
	o["race_raptor"] = k


# --- Gemeinsames ---------------------------------------------------------------------------------------------------

## Boden unter der Bahn: gestampfte Erde, am Rand Findlinge, Farne und Eier
static func floor_(k: MeshKit, w: float, d: float, c := EARTH) -> void:
	k.paint(c, 0.05).push(Vector3(0, 0.05, -1.0)).rbox(Vector3(w * 2.0 - 0.16, 0.12, d * 2.0 - 2.1), 0.055, 1).pop()
	var hw := w - 0.24
	var z0 := -d + 0.24
	var z1 := d - 2.2
	var n := 0
	for side in 3:
		var l := z1 - z0 if side < 2 else hw * 2.0
		var m := int(l / 0.78)
		for i in m + 1:
			var t := lerpf(0.0, l, float(i) / m)
			var p := Vector3(-hw if side == 0 else hw, 0.08, z0 + t) if side < 2 else Vector3(-hw + t, 0.08, z0)
			n += 1
			match n % 6:
				0: K.egg(k, p, 0.42, W.CREAM, [K.TEAL, K.RUST, K.PLUM][n / 6 % 3], Vector3(9 * sin(n * 2.0), 0, 9 * cos(n * 1.7)), 9)
				3: W.fern(k, p, 0.55, W.FERN, 6)
				_: W.rock(k, p, Vector3(0.36, 0.24, 0.30) * (0.8 + 0.3 * absf(sin(n * 1.7))), n, [W.ROCK, W.ROCK2, W.ROCK3][n % 3], n % 2 == 0)


## Bank aus Holz und Fell mit Knochenbügel, Sitzfläche bei p, schaut nach +z
static func bench(k: MeshKit, p: Vector3, w: float, c: Color, bar := true) -> void:
	k.paint(c, 0.15).push(p + Vector3(0, -0.10, 0)).rbox(Vector3(w, 0.15, 0.46), 0.06, 2).pop()
	k.push(p + Vector3(0, 0.22, -0.26), Vector3(-9, 0, 0)).rbox(Vector3(w, 0.56, 0.13), 0.06, 2).pop()
	k.paint(W.HIDE, 0.1).push(p + Vector3(0, 0.40, -0.215), Vector3(-9, 0, 0)).rbox(Vector3(w * 0.72, 0.16, 0.06), 0.025, 1).pop()
	if bar:
		K.bone(k, p + Vector3(-w * 0.46, 0.24, 0.32), p + Vector3(w * 0.46, 0.24, 0.32), 0.036)


## Pfosten aus Stämmen mit Seil unter der Strecke
static func props(k: MeshKit, r: RidePath, every: float, skip: Callable) -> void:
	for j in r.marks(every):
		var p := r.pos(j * every)
		if p.y < 0.95 or skip.call(p):
			continue
		var side := Vector3(sin(j * 2.0), 0, cos(j * 2.0)) * 0.32
		if j % 3 == 1:
			K.bone(k, Vector3(p.x, 0.12, p.z) + side, p + Vector3(0, -0.22, 0), 0.13)
		else:
			W.beam(k, Vector3(p.x, 0.0, p.z) + side, p + Vector3(0, -0.10, 0), 0.115, [W.WOOD, W.WOOD2][j % 2], 0.82)
		W.rock(k, Vector3(p.x, 0.06, p.z) + side, Vector3(0.36, 0.20, 0.34), j, W.ROCK, true)


## Punkt auf einem Rippenbogen: 0 rechts unten, 0.5 oben, 1 links unten
static func bow(t: float, w: float, h: float) -> Vector2:
	var a := t * PI
	return Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.62) * w * (1.0 + 0.06 * sin(a * 2.0) * signf(cos(a))), pow(sin(a), 0.80) * h)


## Zwei Rippen, die sich oben treffen, quer in x
static func rib(k: MeshKit, z: float, w: float, h: float, r: float, c := K.BONE, foot := 0.05) -> void:
	var pts := []
	var rad := []
	for i in 23:
		var t := i / 22.0
		var p := bow(t, w, h)
		pts.push_back(Vector3(p.x, p.y + foot, z))
		rad.push_back(r * lerpf(1.12, 0.80, sin(t * PI)))
	k.paint(c, 0.25).tube(pts, rad, 9)


# --- T-Rex-Express -------------------------------------------------------------------------------------------------

const MID := -0.9          ## Mitte des Rexbauchs in z

static func _trex(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 7, 6, M.CORAL, M.SUN)
	floor_(k, 7, 6)
	var back := RidePath.lay(o, "trex", k, func(k: MeshKit, r: RidePath) -> void:
		r.rails(k, 0.30, W.RUST, W.WOOD2, 0.85), func(k: MeshKit, r: RidePath) -> void:
		props(k, r, 2.4, func(p: Vector3) -> bool: return not r.open and absf(p.x) < 4.6 and p.z > -2.8 and p.z < 1.0 and p.y < 2.6), 5.95)
	var c := K.RUST
	k.push(Vector3(0, 0, MID))
	# Rumpf: hohl, der Zug fährt hinten unter dem Schwanz hinein und vorn aus dem Maul heraus
	var prof := [[-3.55, 2.75, 1.62, 1.45], [-3.1, 2.72, 1.92, 1.62], [-2.2, 2.65, 2.10, 1.74], [-1.0, 2.58, 2.12, 1.76], [0.2, 2.52, 2.02, 1.70], [1.2, 2.44, 1.86, 1.60], [1.9, 2.38, 1.72, 1.50]]
	for side in 2:
		var first := k.v.size()
		for e: Array in prof:
			for i in 33:
				var a := TAU * i / 32.0
				var rr := 1.0 if side == 0 else 0.92
				if side == 0:
					k.paint(c.darkened(0.05 * maxf(0.0, sin(a))) if sin(a) > -0.30 else K.BELLY, 0.3)
				else:
					k.paint(K.MOUTH.lerp(K.TONGUE, 0.45), 0.3, 0.10).lit(0.6)
				k._vert(Vector3(e[0], maxf(0.16, float(e[1]) + sin(a) * float(e[2]) * rr), cos(a) * float(e[3]) * rr), Vector3(0.0, sin(a), cos(a)) * (1.0 if side == 0 else -1.0))
		k._grid(first, 33, prof.size())
	for i in 32:                                       # Rand hinten
		var a := TAU * i / 32.0
		var b := TAU * (i + 1) / 32.0
		k.paint(c.darkened(0.10), 0.3).rod(Vector3(-3.55, 2.75 + sin(a) * 1.56, cos(a) * 1.39), Vector3(-3.55, 2.75 + sin(b) * 1.56, cos(b) * 1.39), 0.13, 7)
	k.paint(c, 0.3).tube([Vector3(-1.6, 3.9, 0), Vector3(-2.7, 4.35, 0), Vector3(-3.6, 5.0, 0.05), Vector3(-4.0, 5.9, 0.15), Vector3(-3.6, 6.7, 0.25), Vector3(-2.9, 6.95, 0.3)], [1.0, 0.86, 0.62, 0.42, 0.24, 0.06], 17)          # Schwanz ringelt sich hoch
	for i in 9:                                        # Zackenkamm
		var x := -2.0 + i * 0.52
		k.paint(K.SUN, 0.35).push(Vector3(x, 4.62 - 0.012 * i * i, 0), Vector3(0, 0, 8)).lathe([Vector2(0.24, -0.16), Vector2(0, 0.52)], 8).pop()
	for i in 12:                                       # Tupfen
		var a := deg_to_rad(28.0 + (i * 47) % 124)
		var x := -2.9 + (i * 0.41)
		k.paint(c.darkened(0.18), 0.3).push(Vector3(x, 2.6 + sin(a) * 2.02, cos(a) * 1.68), Vector3(90 - rad_to_deg(a), 0, 0)).sph(Vector3(0.30, 0.06, 0.24) * (0.7 + 0.4 * absf(sin(i * 2.0))), 10, 4).pop()
	for g: float in [-1.0, 1.0]:                       # Hinterbeine und Ärmchen
		K.ell(k, Vector3(-1.7, 1.55, g * 1.58), Vector3(1.15, 1.25, 0.50), c, Vector3(0, 0, -12), 18)
		K.ell(k, Vector3(-1.15, 0.36, g * 1.76), Vector3(1.05, 0.32, 0.38), c, Vector3.ZERO, 14)
		for i in 3:
			K.ell(k, Vector3(-0.14, 0.24, g * (1.56 + i * 0.20)), Vector3(0.22, 0.17, 0.11), K.HORN, Vector3.ZERO, 8)
		k.paint(c, 0.3).tube([Vector3(0.75, 1.95, g * 1.58), Vector3(1.05, 1.45, g * 1.86), Vector3(1.55, 1.38, g * 1.82)], [0.26, 0.21, 0.17], 10)
		for i in 2:
			K.ell(k, Vector3(1.74, 1.34, g * (1.74 + i * 0.16)), Vector3(0.15, 0.07, 0.07), K.HORN, Vector3.ZERO, 7)
	# Kopf
	K.ell(k, Vector3(2.0, 4.02, 0), Vector3(1.35, 0.98, 1.46), c, Vector3.ZERO, 24)
	k.paint(c, 0.3).push(Vector3(3.15, 3.66, 0), Vector3(0, 0, -3)).rbox(Vector3(2.5, 1.02, 2.62), 0.46, 5).pop()
	k.paint(K.MOUTH, 0.3).push(Vector3(3.05, 3.16, 0), Vector3(0, 0, -3)).rbox(Vector3(2.4, 0.10, 2.32), 0.04, 1).pop()
	for g: float in [-1.0, 1.0]:
		K.ell(k, Vector3(4.05, 4.10, g * 0.52), Vector3(0.26, 0.17, 0.24), c.lightened(0.08), Vector3.ZERO, 12)
		K.ell(k, Vector3(4.24, 4.14, g * 0.56), Vector3(0.08, 0.06, 0.09), K.MOUTH, Vector3.ZERO, 8)
		k.paint(c, 0.3).push(Vector3(2.35, 4.72, g * 0.92)).ball(0.56, 17).pop()
		M.eye(k, Vector3(2.62, 4.80, g * 1.04), 0.45, Vector3(0.85, 0.05, g * 0.35))
		K.ell(k, Vector3(3.0, 3.55, g * 1.30), Vector3(0.36, 0.22, 0.09), K.ROSE, Vector3.ZERO, 12)
		k.paint(c, 0.3).tube([Vector3(1.55, 3.3, g * 1.42), Vector3(1.95, 2.35, g * 1.52), Vector3(2.15, 1.35, g * 1.40)], [0.36, 0.34, 0.30], 11)          # Kiefergelenk
		for i in 7:
			k.paint(Color.WHITE, 0.6).push(Vector3(2.25 + i * 0.31, 3.16 - i * 0.016, g * (1.16 - 0.05 * maxf(0.0, i - 4.0))), Vector3(180, 0, 0)).lathe([Vector2(0.135, 0), Vector2(0.095, 0.20), Vector2(0, 0.42 if i % 2 else 0.34)], 8).pop()
		for i in 5:
			k.paint(Color.WHITE, 0.6).push(Vector3(2.35 + i * 0.32, 0.98, g * 1.06)).lathe([Vector2(0.12, 0), Vector2(0.085, 0.17), Vector2(0, 0.36)], 8).pop()
	for i in 5:
		k.paint(Color.WHITE, 0.6).push(Vector3(4.24, 3.10, (i - 2) * 0.44), Vector3(180, 0, 0)).lathe([Vector2(0.135, 0), Vector2(0.095, 0.20), Vector2(0, 0.40)], 8).pop()
	k.paint(K.BELLY.lerp(c, 0.25), 0.3).push(Vector3(2.85, 0.68, 0), Vector3(0, 0, 3)).rbox(Vector3(2.5, 0.62, 2.40), 0.28, 4).pop()
	k.paint(K.MOUTH, 0.3).push(Vector3(2.80, 0.97, 0), Vector3(0, 0, 3)).rbox(Vector3(2.3, 0.08, 2.05), 0.035, 1).pop()
	K.ell(k, Vector3(2.75, 0.99, 0), Vector3(1.10, 0.13, 0.70), K.TONGUE, Vector3(0, 0, 2), 18, 0.5)
	for i in 4:
		k.paint(K.SUN, 0.35).push(Vector3(2.05 - i * 0.42, 4.98 - 0.06 * i * i, 0), Vector3(0, 0, 14 + i * 7)).lathe([Vector2(0.22, -0.12), Vector2(0, 0.44)], 8).pop()
	k.pop()
	for e: Array in [[-6.2, 1.5, 1.25], [6.35, 1.7, 1.0], [1.8, -3.6, 1.3], [-2.4, -3.8, 1.5], [6.25, -5.1, 1.2], [-6.3, -5.2, 1.3]]:
		W.fern(k, Vector3(e[0], 0.10, e[1]), e[2], W.FERN, 9)
	K.nest(k, Vector3(4.9, 0.08, -2.6), 0.85, 28)
	K.egg(k, Vector3(4.65, 0.16, -2.55), 0.62, W.CREAM, K.RUST, Vector3(0, 0, 12), 13)
	K.hatchling(k, Vector3(5.15, 0.14, -2.45), 0.60, K.RUST, true, K.SUN)
	o["trex_base"] = k
	for i in 3:                                        # Wagen: runde Babysaurier
		k = MeshKit.new()
		var c2: Color = [K.LEAF, K.SUN, K.TEAL][i]
		k.paint(W.DARK, 0.4).push(Vector3(0, 0.10, 0)).rbox(Vector3(0.72, 0.14, 1.30), 0.05, 1).pop()
		K.ell(k, Vector3(0, 0.36, -0.02), Vector3(0.58, 0.32, 0.80), c2, Vector3.ZERO, 20)
		k.paint(c2.darkened(0.28), 0.2).push(Vector3(0, 0.53, -0.14)).sph(Vector3(0.43, 0.17, 0.46), 16, 7).pop()
		k.paint(c2, 0.3).push(Vector3(0, 0.80, -0.52), Vector3(-9, 0, 0)).rbox(Vector3(0.98, 0.66, 0.17), 0.08, 3).pop()
		for q in 4:
			k.paint([K.RUST, K.PLUM, K.SUN][i], 0.3).push(Vector3(-0.36 + q * 0.24, 1.10, -0.56)).lathe([Vector2(0.085, -0.04), Vector2(0, 0.15)], 6).pop()
		k.push(Vector3(0, 0.52, 0.82), Vector3.ZERO, Vector3.ONE * 0.52)
		K.rex_head(k, Vector3.ZERO, 1.0, c2, 8.0)
		k.pop()
		K.bone(k, Vector3(-0.44, 0.80, 0.24), Vector3(0.44, 0.80, 0.24), 0.036)
		k.paint(c2, 0.3).tube([Vector3(0, 0.38, -0.72), Vector3(0, 0.48, -1.02), Vector3(0.08, 0.66, -1.18)], [0.22, 0.12, 0.02], 9)
		o["trex_car%d" % i] = k


# --- Dino-Karussell ------------------------------------------------------------------------------------------------

static func _dinos(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, M.MINT, M.CORAL)
	floor_(k, 5, 5)
	k.paint(W.ROCK3, 0.15).push(Vector3(0, 0.08, -1.0)).lathe([Vector2(4.25, 0), Vector2(4.2, 0.10), Vector2(0, 0.12)], 40).pop()
	for i in 26:                                       # Spuren rundherum
		var a := TAU * i / 26.0
		K.track(k, Vector3(sin(a) * (3.05 if i % 2 else 3.40), 0.205, -1.0 + cos(a) * (3.05 if i % 2 else 3.40)), 0.52, rad_to_deg(a) + 90.0, W.ROCK2)
	o["dinos_base"] = k
	k = MeshKit.new()                                  # Mitte: Steinsäule, Riesenei und Farnschirm mit Laternen
	for i in 7:
		var r := 1.02 - 0.10 * i + 0.12 * maxf(0.0, i - 4.0)
		for j in 6:
			var a := TAU * j / 6.0 + i * 0.5
			W.rock(k, Vector3(cos(a) * r * 0.62, 0.24 + i * 0.56, sin(a) * r * 0.62), Vector3(0.52, 0.34, 0.46) * (0.80 + 0.08 * sin(i + j * 2.0)), i * 6 + j, [W.ROCK, W.ROCK3, W.ROCK2][(i + j) % 3], i == 0)
	k.paint(W.ROCK2, 0.1).cyl(0.55, 5.2, 0.1, 12)
	for i in 8:                                        # Knochenrippen tragen das Dach
		var a := TAU * i / 8.0
		var d := Vector3(sin(a), 0, cos(a))
		k.paint(K.BONE, 0.25).tube([d * 0.45 + Vector3(0, 4.3, 0), d * 1.6 + Vector3(0, 5.05, 0), d * 3.0 + Vector3(0, 5.05, 0), d * 3.95 + Vector3(0, 4.45, 0)], [0.17, 0.14, 0.11, 0.04], 8)
		W.lantern(k, d * 3.55 + Vector3(0, 4.25, 0), 1.7)
	for q in 2:                                        # Fellplane in Tortenstücken
		for i in 16:
			var a0 := TAU * i / 16.0
			var a1 := TAU * (i + 1) / 16.0
			var first := k.v.size()
			for e: Array in [[0.0, 6.15], [1.4, 5.70], [2.8, 5.30], [4.1, 4.62]]:
				for a: float in [a0, a1]:
					k.paint([W.HIDE, K.RUST, W.CREAM, K.TEAL][i % 4].darkened(0.12 * q), 0.12)
					k._vert(Vector3(sin(a) * float(e[0]), float(e[1]) - 0.03 * q, cos(a) * float(e[0])), Vector3(sin(a) * 0.4, 1.0, cos(a) * 0.4) * (1.0 if q == 0 else -1.0))
			k._grid(first, 2, 4)
	for i in 16:
		var a := TAU * (i + 0.5) / 16.0
		k.paint([W.HIDE, K.RUST, W.CREAM, K.TEAL][i % 4], 0.12).push(Vector3(sin(a) * 4.06, 4.64, cos(a) * 4.06), Vector3(180, rad_to_deg(a), 0)).push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.18)).lathe([Vector2(0.74, 0), Vector2(0, 0.62)], 4).pop().pop()
	K.nest(k, Vector3(0, 6.02, 0), 0.80, 26)
	K.egg(k, Vector3(-0.30, 6.10, 0.10), 0.62, W.CREAM, K.PLUM, Vector3(0, 0, 14), 13)
	K.hatchling(k, Vector3(0.18, 6.08, 0.10), 0.80, K.SUN, true, K.RUST)
	o["dinos_mid"] = k
	for i in 4:
		k = MeshKit.new()
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * [0.95, 0.78, 0.92, 1.10][i])
		match i:
			0: K.trice(k, K.SUN)
			1: K.longneck(k, K.TEAL)
			2: _stego_saddle(k)
			3: K.raptor(k, K.ROSE, K.PLUM, 14.0)
		k.pop()
		# Fellsattel für zwei: Sitzhöhe SADDLE[i]
		var y: float = SADDLE[i][0]
		var z: float = SADDLE[i][1]
		k.paint([K.PLUM, K.SUN, K.TEAL, K.SUN][i], 0.12).push(Vector3(0, y - 0.09, z)).sph(Vector3([0.42, 0.44, 0.40, 0.30][i], 0.13, 0.58), 18, 8).pop()
		for q in 2:
			k.paint(W.HIDE, 0.12).push(Vector3(0, y + 0.02, z + 0.26 - q * 0.56)).sph(Vector3(0.27, 0.07, 0.20), 14, 6).pop()
		k.paint(W.HIDE2, 0.12).push(Vector3(0, y + 0.15, z - 0.58), Vector3(-16, 0, 0)).rbox(Vector3(0.52, 0.36, 0.11), 0.05, 2).pop()
		K.bone(k, Vector3(-0.21, y + 0.36, z + 0.60), Vector3(0.21, y + 0.36, z + 0.60), 0.032)
		k.paint(K.BONE, 0.2).rod(Vector3(0, y - 0.05, z + 0.60), Vector3(0, y + 0.36, z + 0.60), 0.030, 6)
		o["dinos_beast%d" % i] = k


const SADDLE := [[1.17, -0.10], [1.34, -0.14], [1.21, -0.02], [1.08, -0.20]]      ## Sitzhöhe und Mitte in z je Tier

## Stachelsaurier mit Lücke zwischen den Platten, dort ist der Sattel
static func _stego_saddle(k: MeshKit) -> void:
	var from := k.v.size()
	var tri := k.idx.size()
	K.stego(k, K.LEAF)
	var keep := PackedInt32Array()
	for i in range(0, k.idx.size(), 3):
		if i >= tri:
			var c := Vector3.ZERO
			for e in 3:
				c += k.xf.affine_inverse() * k.v[k.idx[i + e]] / 3.0
			if c.y > 1.17 and c.z > -0.62 and c.z < 0.52:      # Platten über dem Sattel weglassen
				continue
		keep.append_array([k.idx[i], k.idx[i + 1], k.idx[i + 2]])
	k.idx = keep
	if from < 0:
		return


# --- Flugsaurierflug -----------------------------------------------------------------------------------------------

static func _pteros(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 6, 6, M.LILAC, M.SUN)
	floor_(k, 6, 6)
	k.push(Vector3(0, 0, -1.0))
	for i in 19:                                       # Basaltfelsen
		var ring := 0 if i == 0 else 1 if i < 7 else 2
		var a := TAU * (i - 1) / 6.0 if ring == 1 else TAU * (i - 7) / 12.0 + 0.26
		var d := [0.0, 0.62, 1.18][ring] as float
		var h := [3.35, 2.9, 1.7][ring] * (0.82 + 0.30 * absf(sin(i * 2.3))) as float
		k.paint(Color("6f6878").lerp(Color("a69ca6"), 0.2 + 0.5 * absf(sin(i * 1.7))), 0.12).push(Vector3(cos(a) * d, 0, sin(a) * d), Vector3(0, 30, 0)).cyl(0.35, minf(h, 3.35), 0.04, 6).pop()
		if ring == 2 and i % 3 == 0:
			W.fern(k, Vector3(cos(a) * d, h, sin(a) * d), 0.55, W.FERN, 6)
	k.pop()
	for e: Array in [[-4.6, -4.8], [4.7, 2.9], [-4.7, 2.8], [4.5, -4.8]]:
		K.nest(k, Vector3(e[0], 0.08, e[1]), 0.62, 22)
		K.egg(k, Vector3(float(e[0]) - 0.14, 0.14, float(e[1])), 0.46, W.CREAM, K.PLUM, Vector3(0, 0, 10), 11)
		K.egg(k, Vector3(float(e[0]) + 0.20, 0.14, float(e[1]) + 0.08), 0.40, W.CREAM, K.SUN, Vector3(8, 0, -9), 11)
	o["pteros_base"] = k
	k = MeshKit.new()                                  # Nabe: Riesennest mit wachsamer Mama
	k.paint(W.ROCK2, 0.1).push(Vector3(0, -0.35, 0)).lathe([Vector2(0.55, 0), Vector2(0.72, 0.28), Vector2(0.60, 0.50), Vector2(0, 0.52)], 16).pop()
	K.nest(k, Vector3(0, 0.12, 0), 0.92, 34)
	k.push(Vector3(0, 0.62, 0), Vector3.ZERO, Vector3.ONE * 0.95)
	K.ell(k, Vector3(0, 0.02, 0), Vector3(0.42, 0.40, 0.46), K.SKY, Vector3.ZERO, 15)
	K.ell(k, Vector3(0, -0.02, 0.10), Vector3(0.34, 0.33, 0.40), K.BELLY, Vector3.ZERO, 13)
	k.paint(K.SKY, 0.3).tube([Vector3(0, 0.25, 0.08), Vector3(0, 0.62, 0.12), Vector3(0, 0.86, 0.10)], [0.20, 0.14, 0.14], 11)
	K.ptero_head(k, Vector3(0, 1.0, 0.14), 1.25, K.SKY)
	for g: float in [-1.0, 1.0]:                       # angelegte Flügel
		K.ell(k, Vector3(g * 0.40, 0.08, -0.06), Vector3(0.12, 0.36, 0.42), K.SKY.darkened(0.10), Vector3(10, 0, g * -12), 12)
	k.pop()
	o["pteros_hub"] = k
	k = MeshKit.new()                                  # Tragarm: Baumstamm mit Seil, zeigt nach +z
	W.beam(k, Vector3(0, -0.06, 0.45), Vector3(0, -0.06, 3.20), 0.105, W.WOOD2, 0.86)
	K.bone(k, Vector3(0, 0.12, 0.55), Vector3(0, 0.02, 2.2), 0.055)
	o["pteros_arm"] = k
	for i in 3:
		var c: Color = [K.PLUM, K.TEAL, K.RUST][i]
		k = MeshKit.new()
		k.push(Vector3(0, 0, 0.05), Vector3.ZERO, Vector3.ONE * 1.75)
		K.ptero(k, c, false)
		k.pop()
		k.paint(W.HIDE2, 0.12).push(Vector3(0, 0.36, 0.0)).rbox(Vector3(0.98, 0.18, 1.62), 0.08, 2).pop()          # Korbsattel
		for z: float in [0.44, -0.44]:
			k.paint(W.HIDE, 0.12).push(Vector3(0, 0.44, z)).rbox(Vector3(0.88, 0.08, 0.40), 0.035, 1).pop()
			k.paint([K.SUN, K.RUST, K.SUN][i], 0.15).push(Vector3(0, 0.70, z - 0.30), Vector3(-10, 0, 0)).rbox(Vector3(0.94, 0.50, 0.11), 0.05, 2).pop()
			K.bone(k, Vector3(-0.42, 0.72, z + 0.33), Vector3(0.42, 0.72, z + 0.33), 0.032)
		k.paint(c, 0.3).tube([Vector3(0, 0.05, -1.05), Vector3(0, 0.12, -1.45), Vector3(0, 0.22, -1.70)], [0.10, 0.05, 0.02], 7).push(Vector3(0, 0.23, -1.78)).sph(Vector3(0.16, 0.03, 0.14), 9, 5).pop()
		o["pteros_body%d" % i] = k
		k = MeshKit.new()                              # Flügel ab der Schulter, zeigt nach +x
		K.ptero_wing(k, 1.0, c, Vector3(-0.06, 0.02, 0.10), 1.75)
		o["pteros_wing%d" % i] = k


# --- Eiertanz ------------------------------------------------------------------------------------------------------

static func _eggs(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, M.SUN, M.CORAL)
	floor_(k, 5, 5)
	o["eggs_base"] = k
	k = MeshKit.new()                                  # Drehscheibe: ein riesiges flaches Nest
	k.paint(W.WOOD.darkened(0.08), 0.08).lathe([Vector2(4.0, 0.04), Vector2(3.95, 0.22), Vector2(0, 0.24)], 44)
	for i in 74:
		var a := i * 2.39996
		var r := 3.9 * sqrt((i + 0.5) / 74.0)
		var t := Vector3(-sin(a + 0.4 * sin(i * 3.0)), 0, cos(a + 0.4 * sin(i * 3.0)))
		var p := Vector3(cos(a) * r, 0.245, sin(a) * r)
		k.paint(Color("b98755").lerp(Color("e0b878"), 0.6 * absf(sin(i * 1.7))), 0.08).tube([p - t * 0.55, p + Vector3(0, 0.03, 0), p + t * 0.55], [0.02, 0.055, 0.02], 5)
	K.nest(k, Vector3(0, 0.05, 0), 3.95, 70)
	K.nest(k, Vector3(0, 0.22, 0), 1.10, 28)
	o["eggs_disc"] = k
	k = MeshKit.new()                                  # Mama Langhals sitzt in der Mitte und schaut sich um
	K.ell(k, Vector3(0, 0.62, 0), Vector3(0.78, 0.66, 0.92), K.TEAL, Vector3.ZERO, 20)
	K.ell(k, Vector3(0, 0.52, 0.14), Vector3(0.66, 0.54, 0.84), K.BELLY, Vector3.ZERO, 18)
	k.push(Vector3(0, 0.95, 0.25))
	K.longneck_neck(k, Vector3.ZERO, K.TEAL, 1.12)
	k.pop()
	for i in 7:
		var a := i * 0.9 - 2.7
		k.paint(K.TEAL.darkened(0.16), 0.3).push(Vector3(sin(a) * 0.60, 1.02 + 0.10 * cos(i * 2.0), -0.28 + cos(a) * 0.30), Vector3(0, 0, 0)).sph(Vector3(0.15, 0.06, 0.13), 9, 4).pop()
	W.J.flower(k, Vector3(0.20, 3.26, 0.72), 0.20, K.RUST, Vector3(20, 0, -20))
	o["eggs_mom"] = k
	for i in 3:
		var c: Color = [K.RUST, K.PLUM, K.TEAL][i]
		k = MeshKit.new()                              # untere Schale mit Bank, Sitz bei (±0.23, 0.64, -0.06)
		K.nest(k, Vector3(0, -0.02, 0), 0.74, 22)
		K.half_egg(k, Vector3(0, 0.04, 0), 0.98, 0.92, W.CREAM, c, false, 11)
		k.paint(c.lerp(W.CREAM, 0.25), 0.2).push(Vector3(0, 0.44, 0)).sph(Vector3(0.80, 0.18, 0.76), 20, 8).pop()
		bench(k, Vector3(0, 0.66, -0.10), 1.10, c, false)
		K.bone(k, Vector3(-0.52, 0.98, 0.42), Vector3(0.52, 0.98, 0.42), 0.040)
		o["eggs_car%d" % i] = k
		k = MeshKit.new()                              # Deckel, Angel im Ursprung (hinten), wölbt sich nach vorn oben
		k.push(Vector3(0, 0.0, 0.90))
		K.half_egg(k, Vector3(0, 1.42, 0), 0.96, 1.40, W.CREAM, c, true, 11)
		k.pop()
		o["eggs_lid%d" % i] = k


# --- Langhalslift --------------------------------------------------------------------------------------------------

const SHOULDER := Vector3(-1.75, 2.85, -1.6)       ## hier dreht der Hals
const NECK := 4.9

static func _bronto(o: Dictionary) -> void:
	var c := K.LEAF
	var k := MeshKit.new()
	W.queue(k, 6, 5, M.MINT, M.SKY)
	floor_(k, 6, 5)
	k.push(Vector3(SHOULDER.x - 1.55, 0.08, SHOULDER.z), Vector3(0, 90, 0), Vector3.ONE * 2.15)
	K.longneck(k, c, false)
	k.pop()
	W.beam(k, Vector3(4.6, 0.05, -4.2), Vector3(4.6, 5.6, -4.2), 0.24, W.WOOD, 0.2)          # Futterbaum
	for q in 3:
		W.fern(k, Vector3(4.6, 5.5 + 0.25 * q, -4.2), 2.0 - 0.4 * q, [W.FERN, W.FERN2, W.FERN][q], 9)
	for i in 5:
		var a := i * 1.26
		k.paint(K.RUST, 0.5).push(Vector3(4.6 + cos(a) * 0.55, 5.25, -4.2 + sin(a) * 0.55)).ball(0.19, 10).pop()
	k.paint(W.ROCK3, 0.15).push(Vector3(3.8, 0.08, -0.90)).cyl(1.55, 0.10, 0.04, 26).pop()          # Einstieg
	for i in 5:
		K.track(k, Vector3(-4.6 + i * 1.15, 0.125, 1.9 + 0.32 * (1 if i % 2 else -1)), 0.95, 90.0, EARTH.darkened(0.22))
	o["bronto_base"] = k
	k = MeshKit.new()                                  # Hals: Drehpunkt im Ursprung, zeigt nach +z
	var pts := [Vector3(0, -0.15, -0.55), Vector3(0, 0.0, 0.5), Vector3(0, 0.08, 1.8), Vector3(0, 0.05, 3.2), Vector3(0, 0.0, NECK - 0.15)]
	var rad := [0.86, 0.66, 0.50, 0.40, 0.37]
	K.hide(k, pts, rad, c, K.BELLY, 18, -0.55)
	K.spots(k, pts, rad, c.darkened(0.16), 9, 0.26)
	o["bronto_neck"] = k
	k = MeshKit.new()                                  # Kopf, hält das Seil im Maul
	K.longneck_head(k, Vector3(0, 0.12, 0.10), c, 2.05)
	k.paint(W.ROPE, 0.1).push(Vector3(0, -0.20, 0.72), Vector3(90, 0, 0)).torus(0.16, 0.055, 14, 6).pop()
	o["bronto_head"] = k
	k = MeshKit.new()                                  # Blätterkorb für sechs, hängt am Ursprung, Sitz bei y = -1.78
	k.paint(W.ROPE, 0.1)
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		k.tube([Vector3(0, -0.02, 0), Vector3(cos(a) * 0.55, -0.62, sin(a) * 0.55), Vector3(cos(a) * 1.10, -1.52, sin(a) * 1.10)], 0.030, 5)
	k.paint(W.WOOD2, 0.12).push(Vector3(0, -1.52, 0)).torus(1.12, 0.065, 28, 6).pop()
	k.paint(W.HIDE2, 0.12).push(Vector3(0, -2.36, 0)).lathe([Vector2(0, 0), Vector2(0.62, 0.02), Vector2(0.98, 0.26), Vector2(1.12, 0.62), Vector2(1.04, 0.62), Vector2(0.90, 0.34), Vector2(0, 0.24)], 26).pop()
	for i in 12:
		var a := TAU * i / 12.0
		L.leaf(k, Vector3(cos(a) * 0.72, -2.30, sin(a) * 0.72), a, 0.92, 0.26, 0.72, -0.10, W.FERN.darkened(0.12), W.FERN2, 5, 0.0, 0.2)
	k.paint(K.RUST, 0.15).push(Vector3(0, -1.98, 0)).cyl(0.36, 0.16, 0.06, 18).pop()
	k.paint(W.HIDE, 0.12).push(Vector3(0, -1.86, 0)).torus(0.58, 0.15, 26, 8).pop()
	k.paint(K.SUN, 0.15).push(Vector3(0, -1.82, 0)).lathe([Vector2(0.30, 0), Vector2(0.24, 0.55), Vector2(0, 0.62)], 14).pop()
	o["bronto_nest"] = k


# --- Schaukel-Dreihorn ---------------------------------------------------------------------------------------------

const ROCKER := 5.2                                ## so hoch über dem Boden liegt die gedachte Achse

static func _horns(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 4, M.SUN, M.CORAL)
	floor_(k, 5, 4)
	k.paint(W.ROCK3, 0.15).push(Vector3(0, 0.10, -1.0)).rbox(Vector3(8.6, 0.10, 3.6), 0.05, 1).pop()
	for g: float in [-1.0, 1.0]:                       # Rinnen, in denen die Kufen rollen
		k.paint(W.ROCK2.darkened(0.12), 0.1).push(Vector3(0, 0.155, -1.0 + g * 0.95)).rbox(Vector3(7.6, 0.03, 0.40), 0.012, 1).pop()
		for q in 2:
			W.bowl(k, Vector3((q * 2 - 1) * 4.35, 0.08, -1.0 + g * 1.9), 1.15)
	for x: float in [-4.3, 4.3]:
		W.fern(k, Vector3(x, 0.10, -1.0), 0.95, W.FERN, 8)
	o["horns_base"] = k
	k = MeshKit.new()                                  # Das Tier auf Kufen, schaut nach +z; Ursprung liegt auf der Achse
	k.push(Vector3(0, -ROCKER, 0))
	for g: float in [-1.0, 1.0]:
		var pts := []
		for i in 15:
			var a := deg_to_rad(-34.0 + 68.0 * i / 14.0)
			pts.push_back(Vector3(g * 0.95, ROCKER - cos(a) * (ROCKER - 0.28), sin(a) * (ROCKER - 0.28)))
		k.paint(W.WOOD2, 0.15).tube(pts, 0.15, 9)
		k.paint(K.RUST, 0.3).push(pts[0]).ball(0.24, 11).pop().push(pts[14]).ball(0.24, 11).pop()
	for z: float in [-1.3, 0.75]:
		W.beam(k, Vector3(-1.10, 0.52, z), Vector3(1.10, 0.52, z), 0.10, W.WOOD, 0.12)
	k.push(Vector3(0, 0.42, -0.10), Vector3.ZERO, Vector3.ONE * 2.35)
	K.trice(k, K.SUN, K.BELLY, K.RUST)
	k.pop()
	k.paint(K.TEAL, 0.12).push(Vector3(0, 2.78, -0.85)).sph(Vector3(1.22, 0.30, 1.75), 24, 9).pop()          # Satteldecke mit vier Bänken
	for i in 12:
		var a := TAU * i / 12.0
		k.paint([K.RUST, W.CREAM][i % 2], 0.2).push(Vector3(sin(a) * 1.16, 2.74, -0.85 + cos(a) * 1.66)).ball(0.10, 7).pop()
	for i in 3:
		bench(k, Vector3(0, HORN_Y, HORN_Z[i]), 1.52, [K.RUST, K.PLUM, K.RUST][i])
	k.pop()
	o["horns_beast"] = k


const HORN_Y := 3.22                               ## Sitzfläche über dem Boden, drei Reihen zu dritt
const HORN_Z := [0.10, -0.78, -1.66]


# --- Geysirhüpfer --------------------------------------------------------------------------------------------------

static func _geysers(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, M.SKY, M.SUN)
	floor_(k, 5, 5, Color("e8c088"))
	k.push(Vector3(0, 0.12, -1.0))
	ModelsWildDino._pool(k, 4.1, 0.02, 8)
	for i in 6:                                        # Sprudellöcher mit Sinterrand
		var a := TAU * i / 6.0
		var p := Vector3(sin(a) * 2.75, 0, cos(a) * 2.75)
		k.paint(Color("fff0d2"), 0.3).push(p).lathe([Vector2(0.95, 0), Vector2(0.86, 0.20), Vector2(0.66, 0.30), Vector2(0.50, 0.26), Vector2(0.46, 0.02)], 18).pop()
		for j in 9:
			var b := TAU * j / 9.0
			k.paint([Color("ffb84a"), Color("f08040"), Color("fff0d2")][j % 3], 0.4).push(p + Vector3(cos(b) * 0.82, 0.12, sin(b) * 0.82)).sph(Vector3(0.16, 0.14, 0.16), 7, 5).pop()
	for i in 6:                                        # Mitte: Sinterkegel mit badendem Langhals
		var h := 1.5 - i * 0.24
		k.paint(Color("ffe9c4").lerp(Color("f2a65a"), 0.16 * i), 0.25).lathe([Vector2(0.62 + i * 0.16, -0.05), Vector2(0.56 + i * 0.16, h)], 20)
	k.paint(Color("6fd6e0"), 0.9, 0.1).push(Vector3(0, 1.5, 0)).cyl(0.52, 0.04, 0.01, 18).pop()
	k.push(Vector3(0, 1.25, -0.05), Vector3.ZERO, Vector3.ONE * 0.95)
	K.ell(k, Vector3(0, 0.22, 0), Vector3(0.44, 0.34, 0.46), K.PLUM, Vector3.ZERO, 14)
	K.longneck_neck(k, Vector3(0, 0.36, 0.08), K.PLUM, 0.82)
	k.pop()
	k.pop()
	o["geysers_base"] = k
	k = MeshKit.new()                                  # Wassersäule, 1 hoch, wird gestreckt
	for i in 3:
		k.paint([Color("d8f8ff"), Color("8fe4f0"), Color("ffffff")][i], 0.8, 0.25).push(Vector3.ZERO, Vector3(0, i * 40, 0)).lathe([Vector2(0.42 - i * 0.10, 0), Vector2(0.30 - i * 0.07, 0.25 + 0.04 * i), Vector2(0.34 - i * 0.07, 0.6), Vector2(0.46 - i * 0.10, 0.94 + 0.02 * i), Vector2(0, 1.0)], 11 - i).pop()
	o["geysers_jet"] = k
	for i in 3:                                        # Steinplatte mit Bank, Sitz im Ursprung
		var c: Color = [K.RUST, K.TEAL, K.PLUM][i]
		k = MeshKit.new()
		k.push(Vector3(0, -0.66, 0))
		W.rock(k, Vector3.ZERO, Vector3(0.98, 0.26, 0.86), i * 2.0, W.ROCK, true)
		k.paint(W.ROCK3, 0.15).push(Vector3(0, 0.14, 0)).cyl(0.82, 0.12, 0.05, 9).pop()
		k.paint(W.ROCK2, 0.1).push(Vector3(0, 0.26, -0.08)).rbox(Vector3(0.98, 0.36, 0.42), 0.12, 2).pop()
		k.pop()
		bench(k, Vector3(0, -0.04, -0.04), 1.16, c)
		for g: float in [-1.0, 1.0]:                   # Foam-Kragen
			K.ell(k, Vector3(g * 0.58, -0.52, 0.46), Vector3(0.10, 0.075, 0.13), K.HORN, Vector3.ZERO, 7)
			W.fern(k, Vector3(g * 0.70, -0.52, -0.42), 0.34, W.FERN, 5)
		o["geysers_seat%d" % i] = k


# --- Lavafahrt -----------------------------------------------------------------------------------------------------

const CRATER := Vector3(-0.6, 0.0, -3.6)

static func _lavaboat(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 7, 6, M.CORAL, M.SUN)
	floor_(k, 7, 6, Color("a8765a"))
	var r := RidePath.of("lavaboat")
	# Rinne aus dunklem Stein, innen glüht es
	var back := RidePath.lay(o, "lavaboat", k, func(k: MeshKit, r: RidePath) -> void:
		k.paint(Color("6d6070"), 0.1)
		r.ribbon(k, [Vector2(-0.98, -0.42), Vector2(-0.98, 0.20), Vector2(-0.74, 0.20), Vector2(-0.70, -0.16)])
		r.ribbon(k, [Vector2(0.70, -0.16), Vector2(0.74, 0.20), Vector2(0.98, 0.20), Vector2(0.98, -0.42), Vector2(-0.98, -0.42)])
		var first := k.v.size()
		k.paint(W.LAVA, 0.5, 0.75)
		r.ribbon(k, [Vector2(-0.72, -0.02), Vector2(0.72, -0.02)])
		for i in range(first, k.v.size()):
			var p := k.v[i]
			k.v[i] = p
			k.n[i] = Vector3.UP
			var q := L.ns(p.x * 1.6 + 3.0, p.z * 1.6 + p.y)
			k.c[i] = W.LAVA.lerp(W.LAVA.lerp(W.GLOW, smoothstep(0.45, 0.8, q)).lerp(Color("c93a1a"), smoothstep(0.42, 0.15, q)), r.calm(p))
		for j in r.marks(0.62):                     # Findlinge auf dem Rand
			var t := r.at(j * 0.62)
			for g: float in [-1.0, 1.0]:
				if (j + int(g > 0)) % 3 == 0:
					W.rock(k, t.origin + Vector3(t.basis.x.x, 0, t.basis.x.z).normalized() * g * 0.88 + Vector3(0, 0.18, 0), Vector3(0.24, 0.17, 0.22), j + g, [Color("7d6f78"), Color("95858a"), W.ROCK2][j % 3], false), func(k: MeshKit, r: RidePath) -> void:
		for j in r.marks(2.6):
			var p := r.pos(j * 2.6)
			if p.y < 1.2 or not r.open and Vector2(p.x - CRATER.x, p.z - CRATER.z).length() < 3.2:
				continue
			var n := int(p.y / 0.62)
			for i in n:
				W.rock(k, Vector3(p.x, 0.26 + i * (p.y - 0.55) / n, p.z), Vector3(0.46, 0.38, 0.44) * (1.12 - 0.22 * i / n), i + j, [Color("7d6f78"), W.ROCK2, Color("95858a")][i % 3], i == 0), 6.2)
	# Vulkan
	k.push(CRATER)
	L.sheet(k, 56, 20, func(u: float, w: float) -> Vector3:
		var a := u * TAU
		var q := lerpf(1.55, 4.15, pow(w, 1.3))
		var rib := 1.0 + (0.05 * sin(a * 8.0) + 0.07 * L.ns(cos(a) * 3.0, sin(a) * 3.0)) * smoothstep(0.05, 0.4, w)
		var p := Vector3(cos(a) * q * rib, 4.55 * pow(1.0 - w, 1.1), sin(a) * q * rib)
		for e in r.p:                                  # unter der Rinne bleibt der Berg flacher
			var d := Vector2(e.x - CRATER.x - p.x, e.z - CRATER.z - p.z).length()
			if d < 1.5:
				p.y = minf(p.y, maxf(0.0, e.y - 0.40 + smoothstep(1.0, 1.5, d) * 1.6))
		return p, func(u: float, w: float, p: Vector3, n: Vector3) -> Color:
			var c := W.ROCK2.lerp(W.ROCK, smoothstep(0.2, 0.9, n.y + 0.3 * sin(p.y * 3.0))).lerp(Color("5d5866"), smoothstep(0.55, 0.05, w) * 0.85)
			return c.lerp(W.FERN2, smoothstep(0.70, 0.95, w) * smoothstep(0.4, 0.7, L.ns(u * 22.0, w * 9.0))), true, false, 0.08)
	k.paint(W.LAVA, 0.4, 1.0).push(Vector3(0, 4.28, 0)).lathe([Vector2(1.55, 0), Vector2(0.9, 0.14), Vector2(0, 0.2)], 22).pop()
	for i in 11:
		var a := TAU * i / 11.0 + 0.2
		var d := Vector3(cos(a), 0, sin(a))
		var at := CRATER + d * 1.72
		if r.p.duplicate().size() > 0 and _near(r, at, 1.15):
			continue
		W.rock(k, d * 1.72 + Vector3(0, 4.55, 0), Vector3(0.44, 0.34, 0.40), i, Color("6d6070"), false)
	for e: Array in [[0.95, 5.05, 0.50], [1.45, 5.50, 0.60], [0.90, 5.85, 0.62], [1.55, 6.25, 0.55], [1.10, 6.70, 0.46], [1.55, 7.05, 0.32]]:      # Rauchwolke
		var from := k.v.size()
		k.paint(Color.WHITE, 0.05).push(Vector3(e[0], e[1], -0.7 - 0.1 * float(e[2]))).sph(Vector3(1.15, 0.92, 1.05) * float(e[2]), 13, 8).pop()
		for i in range(from, k.v.size()):
			k.c[i] = Color("b89aa6").lerp(Color("ffeee0"), clampf(k.n[i].y * 0.5 + 0.55, 0.0, 1.0)).lerp(W.LAVA, 0.6 * smoothstep(5.6, 4.7, k.v[i].y) * clampf(0.3 - k.n[i].y, 0.0, 1.0))
	for i in 6:                                        # Lavatropfen in der Luft
		var a := i * 1.05
		k.paint(W.GLOW, 0.4, 1.2).push(Vector3(1.1 + cos(a) * 0.45, 5.0 + 0.32 * (i % 3), -0.6 + sin(a) * 0.4)).ball(0.13, 7).pop()
	k.pop()
	k.push(Vector3(3.3, 0.10, -1.1), Vector3(0, 150, 0), Vector3.ONE * 1.15)          # ein Dreihorn wärmt sich
	K.trice(k, K.TEAL, K.BELLY, K.SUN)
	k.pop()
	for e: Array in [[2.4, 1.2, 0.9], [-4.4, -0.6, 0.9], [5.0, -5.0, 1.1], [-5.9, -4.9, 1.4], [4.6, 0.9, 0.7]]:
		W.fern(k, Vector3(e[0], 0.10, e[1]), e[2], W.FERN, 8)
	o["lavaboat_base"] = k
	for i in 3:                                        # Boote: ausgehöhlte Steine mit Saurierkopf
		var c: Color = [K.LEAF, K.PLUM, K.SKY][i]
		k = MeshKit.new()
		k.paint(Color("8d7f88"), 0.12).push(Vector3(0, 0.0, 0), Vector3.ZERO, Vector3(0.66, 1, 1.30)).lathe([Vector2(0, -0.14), Vector2(0.62, -0.10), Vector2(0.94, 0.16), Vector2(1.0, 0.46), Vector2(0.88, 0.48), Vector2(0.80, 0.22), Vector2(0, 0.16)], 24).pop()
		for q in 9:
			var a := TAU * q / 9.0
			W.rock(k, Vector3(cos(a) * 0.62, 0.44, sin(a) * 1.22), Vector3(0.13, 0.075, 0.17), q, [Color("9f9098"), Color("7d6f78")][q % 2], false)
		for z: float in [0.38, -0.38]:
			bench(k, Vector3(0, 0.44, z), 0.90, c, false)
			K.bone(k, Vector3(-0.42, 0.70, z + 0.32), Vector3(0.42, 0.70, z + 0.32), 0.030)
		k.push(Vector3(0, 0.46, 1.24), Vector3.ZERO, Vector3.ONE * 0.95)
		k.paint(c, 0.3).tube([Vector3(0, -0.36, -0.10), Vector3(0, -0.05, 0.05), Vector3(0, 0.12, 0.06)], [0.24, 0.19, 0.18], 11)
		K.longneck_head(k, Vector3(0, 0.24, 0.10), c, 1.12)
		k.pop()
		k.paint(c, 0.3).tube([Vector3(0, 0.30, -1.10), Vector3(0, 0.46, -1.42), Vector3(0, 0.70, -1.52)], [0.20, 0.11, 0.02], 9)
		o["lavaboat_boat%d" % i] = k


static func _near(r: RidePath, q: Vector3, d: float) -> bool:
	for p in r.p:
		if p.y > 3.6 and Vector2(p.x - q.x, p.z - q.z).length() < d:
			return true
	return false


# --- Flitzerrennen -------------------------------------------------------------------------------------------------

static func _raptors(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 7, 5, M.SKY, M.CORAL)
	floor_(k, 7, 5, Color("9db25a"))
	var r := RidePath.of("raptors")
	var back := RidePath.lay(o, "raptors", k, func(k: MeshKit, r: RidePath) -> void:
		k.paint(Color("e6b782"), 0.05)                     # Sandpiste
		r.ribbon(k, [Vector2(-0.88, -0.12), Vector2(-0.82, -0.015), Vector2(0.82, -0.015), Vector2(0.88, -0.12)])
		k.paint(W.ROCK2, 0.05)
		r.ribbon(k, [Vector2(-1.02, -0.95), Vector2(-0.88, -0.12)])
		r.ribbon(k, [Vector2(0.88, -0.12), Vector2(1.02, -0.95)])
		for j in r.marks(0.9):                      # Trittspuren und Kiesel
			var t := r.at(j * 0.9)
			k.push(t.origin + Vector3(0, 0.0, 0), Vector3(rad_to_deg(asin(clampf(-t.basis.z.y, -1, 1))), rad_to_deg(atan2(t.basis.z.x, t.basis.z.z)), 0))
			K.track(k, Vector3(0.30 * (1 if j % 2 else -1), 0.0, 0), 0.42, 0.0, Color("b07e54"))
			k.pop()
			var side := Vector3(t.basis.x.x, 0, t.basis.x.z).normalized() * (1.0 if j % 2 else -1.0)
			W.rock(k, t.origin + side * 0.94 + Vector3(0, -0.04, 0), Vector3(0.21, 0.15, 0.19), j, [W.ROCK, W.ROCK3, W.ROCK2][j % 3], j % 3 == 0), Callable(), 5.4)
	var front := k
	for e: Array in [[4.9, -3.2, 40.0, 3.3], [-4.7, -3.45, -50.0, 3.2]]:      # Rippenbögen über der Strecke
		var at := _closest(r, Vector3(e[0], 0, e[1]))
		k = front if at < RidePath.cut("raptors").x or at > RidePath.cut("raptors").y else back
		var p := r.pos(at)
		var f := r.at(at)
		k.push(Vector3(p.x, p.y - 0.4, p.z), Vector3(0, rad_to_deg(atan2(f.basis.z.x, f.basis.z.z)), 0))
		for q in 3:
			rib(k, (q - 1) * 0.76, 1.42, float(e[3]) - 0.1 * q + 0.5, 0.115, K.BONE.darkened(0.04 * q), -0.5)
			K.ell(k, Vector3(0, float(e[3]) - 0.1 * q, (q - 1) * 0.72), Vector3(0.24, 0.20, 0.27), K.BONE, Vector3.ZERO, 9, 0.2)
		k.pop()
	k = front
	K.nest(k, Vector3(2.4, 0.08, -1.0), 1.15, 32)      # Nest in der Innenkurve mit drei Zuschauern
	for i in 3:
		K.hatchling(k, Vector3(1.95 + i * 0.45, 0.20, -0.95 + 0.25 * (i % 2)), 0.62, [K.SKY, K.ROSE, K.LEAF][i], i != 1, [K.RUST, K.TEAL, K.SUN][i])
	for e: Array in [[-2.8, -0.2, 1.0], [0.4, -3.9, 1.0], [6.2, -4.2, 1.1], [-6.2, 1.9, 0.8], [2.6, -2.6, 0.9]]:
		W.fern(back if RidePath.lane("raptors", e[0], e[1]) else k, Vector3(e[0], 0.10, e[1]), e[2], W.FERN, 8)
	k.push(Vector3(-2.3, 0.08, -3.9), Vector3(0, 60, 0), Vector3.ONE * 0.95)
	K.stego(k, K.LEAF)
	k.pop()
	o["raptors_base"] = k
	for i in 3:                                        # Schlitten auf Knochenkufen
		var c: Color = [K.RUST, K.TEAL, K.PLUM][i]
		k = MeshKit.new()
		for g: float in [-1.0, 1.0]:
			k.paint(K.BONE, 0.3).tube([Vector3(g * 0.40, 0.06, -1.0), Vector3(g * 0.40, 0.05, 0.1), Vector3(g * 0.40, 0.09, 0.62), Vector3(g * 0.38, 0.36, 0.86)], [0.05, 0.055, 0.052, 0.035], 7)
			k.paint(W.ROPE, 0.1).tube([Vector3(g * 0.32, 0.38, 0.62), Vector3(g * 0.28, 0.52, 1.10), Vector3(g * 0.24, 0.66, 1.45)], 0.020, 5)
		k.paint(W.WOOD2, 0.12).push(Vector3(0, 0.20, -0.20)).rbox(Vector3(0.94, 0.16, 1.58), 0.06, 2).pop()
		k.paint(W.WOOD, 0.12).push(Vector3(0, 0.42, 0.50), Vector3(16, 0, 0)).rbox(Vector3(0.94, 0.40, 0.12), 0.05, 2).pop()
		k.push(Vector3(0, 0.40, 0.60), Vector3(106, 0, 0))
		K.track(k, Vector3.ZERO, 0.50, 0.0, W.CREAM)
		k.pop()
		for z: float in [0.0, -0.60]:
			bench(k, Vector3(0, 0.38, z), 0.88, c, false)
		for g: float in [-1.0, 1.0]:
			k.paint(W.WOOD2, 0.12).push(Vector3(g * 0.45, 0.42, -0.24)).rbox(Vector3(0.07, 0.32, 1.36), 0.03, 1).pop()
		k.paint([K.SUN, K.RUST, K.SUN][i], 0.2).push(Vector3(0, 1.0, -0.96), Vector3(0, 90, 8)).prism(PackedVector2Array([Vector2(0, 0), Vector2(0.44, 0.10), Vector2(0, 0.30)]), 0.03).pop()
		k.paint(K.BONE, 0.2).rod(Vector3(0, 0.4, -0.94), Vector3(0, 1.36, -0.94), 0.028, 6)
		o["raptors_sled%d" % i] = k
		k = MeshKit.new()
		K.raptor(k, [K.SKY, K.SUN, K.ROSE][i], [K.RUST, K.TEAL, K.PLUM][i], 0.0, K.BELLY, false)
		k.paint(W.HIDE2, 0.12).push(Vector3(0, 0.76, 0.02), Vector3(90, 0, 0)).torus(0.225, 0.035, 14, 5).pop()
		o["raptors_runner%d" % i] = k
		k = MeshKit.new()                              # ein Bein, dreht um die Hüfte
		K.raptor_leg(k, 1.0, [K.SKY, K.SUN, K.ROSE][i], 0.0, Vector3.ZERO)
		o["raptors_leg%d" % i] = k


static func _closest(r: RidePath, q: Vector3) -> float:
	var best := 0
	for i in r.p.size():
		if Vector2(r.p[i].x - q.x, r.p[i].z - q.z).length() < Vector2(r.p[best].x - q.x, r.p[best].z - q.z).length():
			best = i
	return r.length * best / r.n
