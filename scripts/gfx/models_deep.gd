class_name ModelsDeep
extends RefCounted
## Alles für die Unterwasserwelt: Landschaft, Tiere, die Walbahn und die anderen Bahnen. Das versunkene Schiff steht in models_deep2.gd.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const W := preload("res://scripts/gfx/dress_deep.gd")
const S := preload("res://scripts/gfx/models_snow.gd")
const WHALE := Color("6f9fd8")


static func add(o: Dictionary) -> void:
	_land(o)
	_back(o)
	_life(o)
	_race(o)
	_moby(o)
	_seahorses(o)
	_medusa(o)
	_clams(o)
	_manta(o)
	_puffer(o)
	_kraken(o)
	_turtles(o)
	_subs(o)


# --- Landschaft ----------------------------------------------------------------------------------------------------

static func _land(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Riff aus dicken Korallen
	W.rock(k, Vector3(0, -0.1, 0), Vector3(1.7, 0.9, 1.5), W.ROCK, 0.4)
	W.coral(k, Vector3(0.15, 0.35, 0.0), 1.75, W.CORAL, 0.7, 6)
	W.coral(k, Vector3(-0.62, 0.15, 0.30), 0.95, W.SUNNY, 2.0, 5)
	W.fan(k, Vector3(0.62, 0.2, 0.35), 1.05, W.LILA, 24.0)
	o["isle_reef"] = k
	k = MeshKit.new()                      # Tangwald
	W.weed(k, Vector3.ZERO, 4.4, W.KELP2, 7, 0.3)
	W.weed(k, Vector3(0.35, 0, 0.25), 2.9, W.KELP, 5, 1.4)
	o["isle_kelp"] = k
	k = MeshKit.new()                      # runde Steine mit Pilzkorallen
	W.rock(k, Vector3.ZERO, Vector3(2.0, 1.25, 1.7), W.ROCK, 1.0)
	W.rock(k, Vector3(0.9, 0, 0.5), Vector3(1.0, 0.7, 0.9), W.ROCK.lightened(0.1), 2.0)
	for e: Array in [[-0.35, 1.05, 0.25, 0.62, W.PINK], [0.25, 0.98, -0.30, 0.48, W.PEACH], [0.95, 0.52, 0.55, 0.38, W.LILA]]:
		k.paint(e[4], 0.3).push(Vector3(e[0], e[1], e[2])).lathe([Vector2(0.12, -0.3), Vector2(0.13, 0.0), Vector2(float(e[3]), 0.10), Vector2(float(e[3]) * 0.86, 0.24), Vector2(0, 0.30)], 15).pop()
	o["isle_stone"] = k
	k = MeshKit.new()                      # was die Strömung auf die Wege spült
	for i in 5:
		var a := i * 1.25
		var d := Vector3(cos(a), 0, sin(a))
		k.paint(W.KELP.lerp(W.KELP2, 0.5 * (i % 2)), 0.3).tube([d * 0.05 + Vector3(0, 0.05, 0), d * 0.26 + Vector3(d.z * 0.1, 0.09, -d.x * 0.1), d * 0.50 + Vector3(0, 0.04, 0)], [0.05, 0.075, 0.015], 5)
	W.shell(k, Vector3(0.05, 0.07, 0.0), 0.16, W.PINK, Vector3(-62, 20, 0), 0.3, W.PEARL, 5)
	o["litter_kelp"] = k


## Kulisse hinter dem Zaun: Felsbogen mit Korallen, davor versunkene Säulen
static func _back(o: Dictionary) -> void:
	var k := MeshKit.new()
	var c := W.ROCK.darkened(0.10)
	var pts := []
	var w := []
	for i in 19:
		var t := i / 18.0
		var a := PI * t
		pts.push_back(Vector3(-cos(a) * 17.0, sin(a) * 14.5 - 1.5, sin(t * 7.0) * 1.0))
		w.push_back(3.4 - 1.1 * sin(a) + 0.35 * sin(i * 2.3))
	k.paint(c, 0.08).tube(pts, w, 13)
	for i in 26:                           # Knubbel und Bewuchs
		var j := 1 + (i * 7) % 17
		var a := i * 2.4
		var p: Vector3 = pts[j] + Vector3(cos(a) * 0.4, absf(sin(a)) * 0.8 + 0.15, cos(a * 1.7)).normalized() * float(w[j]) * 0.86
		k.paint([c.lightened(0.07), W.KELP2.lerp(c, 0.45), W.LILA.lerp(c, 0.5)][i % 3], 0.1).push(p).sph(Vector3(1.6, 1.1, 1.5) * (0.6 + 0.4 * absf(sin(i * 1.3))), 9, 6).pop()
		if i % 2 == 0:
			W.coral(k, p + Vector3(0, 0.5, 0), 2.6 + (i % 3) * 0.7, W.REEF[(i / 2) % 6], i, 5)
	for i in 5:
		W.weed(k, Vector3(-9.0 + i * 4.2, 9.5 + 1.5 * sin(i * 1.8), 1.6), 3.4, W.KELP2, 4, i)
	for e: Array in [[-25.0, 5.0, 9.5, 0.0], [-20.5, 9.0, 7.0, 7.0], [24.5, 6.0, 10.5, -4.0], [29.0, 9.5, 5.0, 0.0], [20.0, 11.0, 3.4, 12.0]]:
		k.push(Vector3(e[0], -0.6, e[1]), Vector3(0, 0, e[3]))
		k.paint(W.PEARL2.darkened(0.06), 0.15).lathe([Vector2(1.9, 0), Vector2(1.9, 0.7), Vector2(1.25, 1.0), Vector2(1.05, float(e[2]) - 0.8), Vector2(1.4, float(e[2])), Vector2(0, float(e[2]))], 16)
		for i in 10:
			var a := TAU * i / 10.0
			k.paint(W.PEARL2.darkened(0.16), 0.1).rod(Vector3(cos(a) * 1.22, 1.1, sin(a) * 1.22), Vector3(cos(a) * 1.05, float(e[2]) - 0.9, sin(a) * 1.05), 0.10, 5)
		k.paint(W.PEARL2, 0.15).push(Vector3(0, float(e[2]) + 0.35, 0)).rbox(Vector3(3.2, 0.7, 3.2), 0.12, 1).pop()
		k.pop()
		W.coral(k, Vector3(float(e[0]) + 1.9, -0.3, float(e[1]) + 1.2), 2.6, W.REEF[int(absf(e[0])) % 6], e[0])
	o["isle_back_deep"] = k


# --- Tiere ---------------------------------------------------------------------------------------------------------

## Fisch, schaut nach +z, Länge ungefähr 1
static func fish(k: MeshKit, c: Color, c2: Color, kind := 0) -> void:
	match kind:
		0:                                     # Clownfisch
			k.paint(c, 0.45).sph(Vector3(0.17, 0.25, 0.40), 11, 7)
			for z: float in [0.16, -0.12]:
				k.paint(c2, 0.4).push(Vector3(0, 0, z), Vector3(90, 0, 0), Vector3(0.70, 1, 1.02)).torus(0.215, 0.045, 11, 5).pop()
		1:                                     # hoher Doktorfisch
			k.paint(c, 0.45).sph(Vector3(0.12, 0.36, 0.38), 11, 8)
			k.paint(c2, 0.4).push(Vector3(0, 0.02, -0.05)).sph(Vector3(0.128, 0.18, 0.20), 9, 6).pop()
			k.paint(c2, 0.4).push(Vector3(0, 0.38, -0.12), Vector3(-26, 0, 0)).sph(Vector3(0.025, 0.12, 0.24), 6, 4).pop().push(Vector3(0, -0.38, -0.12), Vector3(26, 0, 0)).sph(Vector3(0.025, 0.12, 0.24), 6, 4).pop()
		_:                                     # schlanker Schwarmfisch
			k.paint(c, 0.7).sph(Vector3(0.10, 0.15, 0.44), 9, 6)
			k.paint(c2, 0.6).push(Vector3(0, 0.05, 0)).sph(Vector3(0.104, 0.05, 0.38), 9, 5).pop()
	k.paint(c2, 0.4)
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(0, g * 0.11, -0.50), Vector3(g * 30, 0, 0)).sph(Vector3(0.025, 0.10, 0.18), 6, 4).pop()
		k.push(Vector3(g * 0.17, -0.06, 0.06), Vector3(0, g * -35, g * -30)).sph(Vector3(0.10, 0.02, 0.07), 6, 4).pop()
	k.push(Vector3(0, 0.25 if kind == 0 else 0.16, 0.0), Vector3(-14, 0, 0)).sph(Vector3(0.022, 0.09, 0.17), 6, 4).pop()
	for g: float in [-1.0, 1.0]:
		var e := Vector3(g * (0.125 if kind == 0 else 0.085), 0.07, 0.27)
		k.paint(Color.WHITE, 0.6).push(e).ball(0.062, 7).pop()
		k.paint(W.INK, 0.6).push(e + Vector3(g * 0.030, 0.004, 0.024)).ball(0.044, 6).pop()


## Wal, schaut nach +z, Länge l
static func whale(k: MeshKit, l: float, c := WHALE, smile := true, tail := true) -> void:
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * l)
	k.paint(c, 0.35).tube([Vector3(0, 0.0, 0.50), Vector3(0, 0.0, 0.46), Vector3(0, 0.005, 0.36), Vector3(0, 0.0, 0.16), Vector3(0, -0.005, -0.06), Vector3(0, 0.01, -0.28), Vector3(0, 0.04, -0.44)], [0.02, 0.10, 0.165, 0.195, 0.165, 0.085, 0.035], 22)
	k.paint(W.PEARL, 0.3).push(Vector3(0, -0.052, 0.20)).sph(Vector3(0.172, 0.145, 0.285), 22, 11).pop()
	for i in 5:                                # Bauchfalten
		var x := -0.10 + i * 0.05
		k.paint(W.PEARL.darkened(0.12), 0.2).tube([Vector3(x, -0.13, 0.40), Vector3(x * 1.2, -0.196 + absf(x) * 0.22, 0.22), Vector3(x, -0.165 + absf(x) * 0.2, 0.02)], 0.006, 5)
	if tail:
		for g: float in [-1.0, 1.0]:
			k.paint(c.darkened(0.05), 0.35).push(Vector3(g * 0.085, 0.05, -0.49), Vector3(0, g * 32, g * 6)).sph(Vector3(0.115, 0.018, 0.055), 14, 7).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(c.darkened(0.05), 0.35).push(Vector3(g * 0.225, -0.09, 0.17), Vector3(0, g * 24, g * -26)).sph(Vector3(0.12, 0.020, 0.058), 13, 7).pop()
		M.eye(k, Vector3(g * 0.150, 0.030, 0.375), 0.024, Vector3(g * 0.8, 0.0, 0.6))
		k.paint(W.PINK, 0.2).push(Vector3(g * 0.168, -0.012, 0.350)).sph(Vector3(0.012, 0.014, 0.024), 8, 5).pop()
		if smile:
			k.paint(W.INK, 0.4).tube([Vector3(g * 0.02, -0.028, 0.497), Vector3(g * 0.10, -0.035, 0.455), Vector3(g * 0.158, -0.018, 0.390)], 0.0055, 5)
	k.pop()


## Rochen, schaut nach +z, Spannweite 2
static func manta(k: MeshKit, c := W.NAVY, c2 := W.PEARL, wings := true) -> void:
	k.paint(c, 0.4).push(Vector3(0, 0.02, 0)).sph(Vector3(0.36, 0.13, 0.52), 20, 10).pop()
	k.paint(c2, 0.35).push(Vector3(0, -0.035, 0.03)).sph(Vector3(0.33, 0.10, 0.47), 18, 8).pop()
	if wings:
		for g: float in [-1.0, 1.0]:
			ray_wing(k, g, c, c2)
	for g: float in [-1.0, 1.0]:
		k.paint(c, 0.4).tube([Vector3(g * 0.20, 0.0, 0.42), Vector3(g * 0.22, 0.02, 0.60), Vector3(g * 0.14, 0.01, 0.72)], [0.055, 0.045, 0.02], 7)
		M.eye(k, Vector3(g * 0.27, 0.07, 0.38), 0.055, Vector3(g * 0.6, 0.3, 0.7))
	M.smile(k, Vector3(0, -0.03, 0.515), 0.13, 0.014, 0.05)
	k.paint(c, 0.4).tube([Vector3(0, 0.02, -0.46), Vector3(0, 0.05, -0.85), Vector3(0, 0.0, -1.25)], [0.05, 0.025, 0.008], 6)
	for e: Array in [[0.0, 0.0], [0.14, -0.18], [-0.14, -0.18], [0.0, -0.32]]:
		k.paint(c2, 0.3).push(Vector3(e[0], 0.145 - 0.12 * Vector2(e[0], e[1]).length(), e[1])).sph(Vector3(0.05, 0.015, 0.05), 9, 4).pop()


## Rochenflügel ab der Schulter, zeigt nach g * x
static func ray_wing(k: MeshKit, g: float, c: Color, c2: Color) -> void:
	for side in 2:
		var first := k.v.size()
		k.paint(c if side == 0 else c2, 0.4)
		for i in 9:
			var u := i / 8.0
			var lead := lerpf(0.40, -0.16, pow(u, 1.5))
			var trail := lerpf(-0.42, -0.22, pow(u, 0.7))
			for q in 7:
				var t := q / 6.0
				var th := 0.075 * (1.0 - u * 0.92) * sin(t * PI) + 0.004
				k._vert(Vector3(g * (0.22 + u * 0.80), 0.01 + (th if side == 0 else -th), lerpf(lead, trail, t)), Vector3(0, 1.0 if side == 0 else -1.0, 0))
		k._grid(first, 7, 9)


## Schildkröte, schaut nach +z, Länge ungefähr 1.4. flippers false: Flossen bewegen sich einzeln
static func turtle(k: MeshKit, c := W.KELP, shellc := W.TEAL, flippers := true) -> void:
	k.paint(shellc, 0.4).push(Vector3(0, 0.08, 0)).sph(Vector3(0.46, 0.26, 0.56), 22, 12).pop()
	k.paint(W.SUNNY.lerp(W.PEARL, 0.4), 0.3).push(Vector3(0, -0.02, 0)).sph(Vector3(0.43, 0.15, 0.53), 20, 8).pop()
	k.paint(shellc.lightened(0.24), 0.35).push(Vector3(0, 0.02, 0), Vector3.ZERO, Vector3(0.84, 1, 1)).torus(0.545, 0.045, 28, 6).pop()
	for e: Array in [[0.0, 0.0, 0.17], [0.0, 0.31, 0.12], [0.0, -0.31, 0.12], [0.25, 0.15, 0.115], [-0.25, 0.15, 0.115], [0.25, -0.17, 0.115], [-0.25, -0.17, 0.115]]:
		var y := 0.08 + 0.262 * sqrt(maxf(0.0, 1.0 - pow(float(e[0]) / 0.46, 2.0) - pow(float(e[1]) / 0.56, 2.0)))
		k.paint(shellc.lightened(0.28), 0.35).push(Vector3(e[0], y - 0.012, e[1]), Vector3(float(e[1]) * 60, 0, float(e[0]) * -90)).cyl(e[2], 0.035, 0.012, 6).pop()
	k.paint(c, 0.35).tube([Vector3(0, 0.05, 0.46), Vector3(0, 0.13, 0.66), Vector3(0, 0.18, 0.78)], [0.12, 0.10, 0.11], 10).push(Vector3(0, 0.20, 0.82)).sph(Vector3(0.155, 0.14, 0.18), 15, 10).pop()
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.095, 0.26, 0.92), 0.048, Vector3(g * 0.3, 0.1, 0.9))
		if flippers:
			flipper(k, g, true, c)
			flipper(k, g, false, c)
	M.smile(k, Vector3(0, 0.15, 0.985), 0.06, 0.011, 0.03)


static func flipper(k: MeshKit, g: float, front: bool, c: Color) -> void:
	k.paint(c, 0.35)
	if front:
		k.push(Vector3(g * 0.38, 0.0, 0.34), Vector3(0, g * 28, g * -10)).push(Vector3(g * 0.30, 0, 0)).sph(Vector3(0.36, 0.045, 0.13), 13, 7).pop().pop()
	else:
		k.push(Vector3(g * 0.30, 0.0, -0.46), Vector3(0, g * 48, 0)).push(Vector3(g * 0.14, 0, 0)).sph(Vector3(0.20, 0.04, 0.10), 11, 6).pop().pop()


## Quallenglocke mit Fäden, Radius 1, Rand bei y = 0
static func jelly(k: MeshKit, c := W.PINK, arms := 8, long := 2.0) -> void:
	k.paint(c.lerp(W.PEARL, 0.25), 0.7, 0.35).lathe([Vector2(0.92, -0.06), Vector2(1.0, 0.06), Vector2(0.93, 0.40), Vector2(0.70, 0.72), Vector2(0.38, 0.90), Vector2(0, 0.96)], 26)
	k.paint(c.darkened(0.12), 0.5, 0.2).lathe([Vector2(0, 0.42), Vector2(0.55, 0.30), Vector2(0.92, -0.05)], 26)
	for i in 16:
		var a := TAU * i / 16.0
		k.paint(c, 0.6, 0.3).push(Vector3(cos(a) * 0.94, -0.05, sin(a) * 0.94)).ball(0.14, 8).pop()
	for i in 6:
		var a := TAU * i / 6.0 + 0.4
		k.paint(W.PEARL, 0.6, 0.35).push(Vector3(cos(a) * 0.55, 0.80, sin(a) * 0.55), Vector3(0, -rad_to_deg(a), -36)).sph(Vector3(0.13, 0.035, 0.13), 9, 5).pop()
	for i in arms:
		var a := TAU * i / arms
		var d := Vector3(cos(a), 0, sin(a)) * 0.62
		k.paint(c.lerp(W.PEARL, 0.35 * (i % 2)), 0.5, 0.25).tube([d + Vector3(0, 0.12, 0), d * 1.12 + Vector3(0, -long * 0.25, 0), d * 0.82 + Vector3(0, -long * 0.5, 0), d * 1.08 + Vector3(0, -long * 0.75, 0), d * 0.80 + Vector3(0, -long * (0.92 + 0.12 * (i % 2)), 0)], [0.10, 0.085, 0.07, 0.05, 0.015], 6)


static func _life(o: Dictionary) -> void:
	for i in 4:
		var k := MeshKit.new()
		fish(k, [W.CORAL, Color("5b7fd6"), W.SUNNY, W.AQUA.lerp(W.PEARL, 0.3)][i], [W.PEARL, W.SUNNY, W.LILA, W.TEAL][i], [0, 1, 1, 2][i])
		o["deep_fish%d" % i] = k
	var k := MeshKit.new()
	whale(k, 1.0)
	o["deep_whale"] = k
	k = MeshKit.new()
	manta(k)
	o["deep_manta"] = k
	k = MeshKit.new()
	turtle(k)
	o["deep_turtle"] = k
	k = MeshKit.new()
	jelly(k)
	o["deep_jelly"] = k
	k = MeshKit.new()                      # Seegrasbüschel für den Boden (Meadow)
	W.weed(k, Vector3.ZERO, 0.85, W.KELP, 5, 0.6)
	o["deep_tuft"] = k
	k = MeshKit.new()
	W.coral(k, Vector3.ZERO, 0.55, W.CORAL, 0.3, 4)
	o["deep_sprig"] = k
	k = MeshKit.new()
	W.shell(k, Vector3(0, 0.02, 0), 0.26, W.PEARL, Vector3(-58, 0, 0), 0.4, W.PINK, 6)
	o["deep_shell"] = k
	k = MeshKit.new()
	W.starfish(k, Vector3(0, 0.05, 0), 0.30, W.SUNNY, Vector3(-90, 0, 0))
	o["deep_star"] = k


## Seepferdchen, schaut nach +z, Sattel bei y = 0.05, Bauch in der Mitte. s = Größe
static func seahorse(k: MeshKit, c: Color, c2: Color, s := 1.0, saddle := W.CORAL) -> void:
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * s)
	k.paint(c, 0.4).tube([Vector3(0, 0.62, 0.36), Vector3(0, 0.40, 0.33), Vector3(0, 0.12, 0.26), Vector3(0, -0.20, 0.14), Vector3(0, -0.52, -0.08), Vector3(0, -0.80, -0.20), Vector3(0, -1.04, -0.14), Vector3(0, -1.14, 0.04), Vector3(0, -1.06, 0.18), Vector3(0, -0.94, 0.16), Vector3(0, -0.93, 0.06)], [0.15, 0.165, 0.245, 0.27, 0.19, 0.125, 0.095, 0.08, 0.065, 0.05, 0.03], 14)
	for i in 6:                                # Ringe am Bauch
		var t := i / 5.0
		k.paint(c2, 0.35).push(Vector3(0, 0.20 - t * 0.62, 0.40 - t * 0.17 - t * t * 0.10), Vector3(-16, 0, 0)).sph(Vector3(0.17 - 0.05 * absf(t - 0.4), 0.045, 0.13), 11, 6).pop()
	k.paint(c, 0.4).push(Vector3(0, 0.80, 0.42)).sph(Vector3(0.20, 0.19, 0.22), 16, 11).pop()
	k.tube([Vector3(0, 0.77, 0.52), Vector3(0, 0.72, 0.74), Vector3(0, 0.70, 0.90)], [0.105, 0.075, 0.085], 11)
	k.paint(c.darkened(0.25), 0.3).push(Vector3(0, 0.70, 0.905)).sph(Vector3(0.05, 0.05, 0.02), 9, 5).pop()
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.155, 0.85, 0.52), 0.075, Vector3(g * 0.75, 0.1, 0.6))
		k.paint(W.PINK, 0.2).push(Vector3(g * 0.165, 0.73, 0.56)).sph(Vector3(0.03, 0.03, 0.045), 8, 5).pop()
		k.paint(c2, 0.4).push(Vector3(g * 0.20, 0.62, 0.30), Vector3(0, g * 30, g * 20)).sph(Vector3(0.035, 0.10, 0.12), 9, 6).pop()
	for i in 5:                                # Krönchen und Kamm
		var a := deg_to_rad(20.0 + i * 38.0)
		k.paint(c2, 0.4).push(Vector3(0, 0.80, 0.40) + Vector3(0, sin(a), -cos(a) * -1.0 if i == 0 else -cos(PI - a)) * 0.20).ball(0.055, 8).pop()
	k.paint(c2, 0.35).push(Vector3(0, 0.02, -0.12), Vector3(24, 0, 0)).sph(Vector3(0.03, 0.22, 0.17), 11, 7).pop()          # Rückenflosse
	k.paint(saddle, 0.3).push(Vector3(0, 0.00, 0.02), Vector3(14, 0, 0)).rbox(Vector3(0.46, 0.12, 0.46), 0.055, 2).pop()
	k.paint(W.GOLD, 0.7).push(Vector3(0, 0.42, 0.33), Vector3(8, 0, 0)).torus(0.17, 0.022, 18, 5).pop()
	k.pop()


static func _race(o: Dictionary) -> void:      ## Rennseepferdchen, schaut nach +x wie die anderen Renntiere
	var k := MeshKit.new()
	k.push(Vector3(-0.06, 0.52, 0), Vector3(0, 90, 0))
	seahorse(k, W.SUNNY, W.CORAL, 0.46, W.TEAL)
	k.pop()
	o["race_seahorse"] = k


# --- Bahnen: gemeinsame Teile --------------------------------------------------------------------------------------

## Sandboden unter der Bahn, am Rand Muscheln, Steine und kleine Korallen
static func floor_(k: MeshKit, w: float, d: float, c := W.SAND) -> void:
	k.paint(c.lerp(W.PEARL, 0.55), 0.1).lit(0.9).push(Vector3(0, 0.05, -1.0)).rbox(Vector3(w * 2.0 - 0.16, 0.12, d * 2.0 - 2.1), 0.055, 1).pop()
	var hw := w - 0.18
	var z0 := -d + 0.18
	var z1 := d - 2.15
	var n := 0
	for side in 3:
		var l := z1 - z0 if side < 2 else hw * 2.0
		var m := int(l / 0.62)
		for i in m + 1:
			var t := lerpf(0.0, l, float(i) / m)
			var p := Vector3(-hw if side == 0 else hw, 0.06, z0 + t) if side < 2 else Vector3(-hw + t, 0.06, z0)
			n += 1
			match n % 5:
				0: W.shell(k, p, 0.30, [W.CORAL, W.PINK, W.LILA][n % 3], Vector3(-30, n * 50, 0), 0.34, W.PEARL, 6)
				1, 3: k.paint(W.ROCK.lerp(W.PEARL, 0.10 * (n % 4)), 0.1).push(p + Vector3(0, 0.06, 0), Vector3(0, n * 40, 0)).sph(Vector3(0.26, 0.20, 0.21), 9, 6).pop()
				2: W.pearl(k, p + Vector3(0, 0.12, 0), 0.15, [W.PEARL, W.PEARL2][n % 2])
				4: k.paint(W.ROCK.lightened(0.12), 0.1).push(p + Vector3(0, 0.05, 0), Vector3(0, n * 40, 0)).sph(Vector3(0.32, 0.17, 0.24), 9, 6).pop()


static func seatback(k: MeshKit, p: Vector3, w: float, c: Color) -> void:      ## Bank mit Muschellehne, schaut nach +z
	k.paint(c, 0.3).push(p + Vector3(0, -0.13, 0)).rbox(Vector3(w, 0.13, 0.46), 0.055, 2).pop()
	k.push(p + Vector3(0, 0.18, -0.26), Vector3(-8, 0, 0)).rbox(Vector3(w + 0.02, 0.56, 0.12), 0.055, 2).pop()
	k.paint(W.GOLD, 0.7).rod(p + Vector3(-w * 0.48, 0.24, 0.34), p + Vector3(w * 0.48, 0.24, 0.34), 0.030, 6)
	for g: float in [-1.0, 1.0]:
		k.rod(p + Vector3(g * w * 0.48, 0.24, 0.34), p + Vector3(g * w * 0.48, -0.10, 0.34), 0.026, 5)


# --- Walbahn -------------------------------------------------------------------------------------------------------

const BELLY := Vector3(0.0, 2.55, -0.9)      ## Mitte des Walbauchs, durch ihn führt die Strecke

static func _moby(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 7, 6, M.CORAL, M.SKY)
	floor_(k, 7, 6)
	var back := RidePath.lay(o, "moby", k, func(k: MeshKit, r: RidePath) -> void:
		r.rails(k, 0.30, W.CORAL, W.PEARL2, 0.85), func(k: MeshKit, r: RidePath) -> void:
		for j in r.marks(2.5):                      # Stützen: Korallenäste
			var p := r.pos(j * 2.5)
			if p.y < 1.0 or not r.open and absf(p.x) < 3.6 and p.z > -2.4 and p.z < 0.6 and p.y < 2.4:
				continue
			var side := Vector3(sin(j * 2.0), 0, cos(j * 2.0)) * 0.30
			k.paint([W.LILA, W.TEAL][j % 2], 0.3).tube([Vector3(p.x, 0.0, p.z) + side, Vector3(p.x, p.y * 0.5, p.z) - side * 0.4, p + Vector3(0, -0.10, 0)], [0.19, 0.13, 0.10], 8, false)
			k.push(Vector3(p.x, 0.05, p.z) + side).sph(Vector3(0.34, 0.14, 0.34), 10, 5).pop(), 5.95)
	# Der Wal: hohler Bauch, das Maul weit offen nach links, hinten geht es durch einen goldenen Ring wieder hinaus
	k.push(BELLY)
	var prof := [[-3.55, 0.10, 1.95, 1.62], [-3.1, 0.12, 2.12, 1.80], [-2.2, 0.10, 2.22, 1.92], [-1.0, 0.06, 2.22, 1.95], [0.3, 0.0, 2.12, 1.88], [1.4, -0.08, 1.92, 1.74], [2.35, -0.18, 1.62, 1.50]]
	for side in 2:
		var first := k.v.size()
		for e: Array in prof:
			for i in 33:
				var a := TAU * i / 32.0
				var rr := 1.0 if side == 0 else 0.93
				var p := Vector3(e[0], float(e[1]) + sin(a) * float(e[2]) * rr, cos(a) * float(e[3]) * rr)
				var n := Vector3(0.0, sin(a), cos(a))
				if side == 0:
					k.paint(WHALE if sin(a) > -0.36 else W.PEARL, 0.35)
				else:
					k.paint(W.PINK.lerp(W.CORAL, 0.25), 0.3, 0.10).lit(0.6)
				k._vert(p, n if side == 0 else -n)
		k._grid(first, 33, prof.size())
	for i in 34:                                       # Lippe
		var a := TAU * i / 33.0
		var b := TAU * (i + 1) / 33.0
		if i < 33:
			k.paint(WHALE.darkened(0.06) if sin(a) > -0.36 else W.PEARL, 0.4).rod(Vector3(-3.55, 0.10 + sin(a) * 1.88, cos(a) * 1.56), Vector3(-3.55, 0.10 + sin(b) * 1.88, cos(b) * 1.56), 0.145, 8)
	for i in 9:                                        # runde Zähnchen oben
		var a := deg_to_rad(28.0 + i * 15.5)
		k.paint(Color.WHITE, 0.6).push(Vector3(-3.44, 0.10 + sin(a) * 1.70, cos(a) * 1.40), Vector3(0, 0, 0)).sph(Vector3(0.13, 0.19, 0.17), 9, 6).pop()
	k.paint(W.GOLD, 0.75).push(Vector3(2.38, -0.18, 0), Vector3(0, 0, 90), Vector3(1.09, 1, 1.0)).torus(1.52, 0.16, 34, 8).pop()          # Ausgang wie ein Bullauge
	for i in 10:
		var a := TAU * i / 10.0
		k.paint(W.GOLD.lightened(0.2), 0.8).push(Vector3(2.52, -0.18 + sin(a) * 1.65, cos(a) * 1.52)).ball(0.10, 7).pop()
	k.paint(WHALE, 0.35).tube([Vector3(1.0, 1.35, 0), Vector3(2.0, 1.75, 0), Vector3(3.0, 2.45, 0), Vector3(3.7, 3.55, 0), Vector3(3.85, 4.45, 0)], [0.95, 0.92, 0.66, 0.42, 0.26], 18)          # Schwanz ringelt sich hoch
	for g: float in [-1.0, 1.0]:
		k.paint(WHALE.darkened(0.04), 0.35).push(Vector3(3.78, 4.62, g * 0.72), Vector3(g * -24, 0, 12)).sph(Vector3(0.40, 0.13, 0.86), 18, 9).pop()
		k.push(Vector3(-0.7, -0.75, g * 1.98), Vector3(g * 34, 26, 0)).sph(Vector3(0.62, 0.12, 0.98), 16, 8).pop()          # Brustflossen
		k.paint(WHALE.lightened(0.10), 0.35).push(Vector3(-2.25, 0.62, g * 1.72)).ball(0.42, 16).pop()
		M.eye(k, Vector3(-2.35, 0.66, g * 1.92), 0.34, Vector3(-0.35, 0.05, g))
		k.paint(W.PINK, 0.2).push(Vector3(-1.80, 0.02, g * 1.87), Vector3(0, 0, 0)).sph(Vector3(0.28, 0.17, 0.08), 12, 6).pop()
		k.paint(W.INK, 0.4).tube([Vector3(-3.30, -0.70, g * 1.60), Vector3(-2.7, -0.68, g * 1.80), Vector3(-2.15, -0.42, g * 1.90), Vector3(-1.85, -0.16, g * 1.93)], 0.045, 7)
		for i in 4:                                    # Bauchfalten
			k.paint(W.PEARL2.darkened(0.06), 0.2).tube([Vector3(-3.2, -1.02 - i * 0.24, g * (1.52 - i * 0.26)), Vector3(-1.4, -1.10 - i * 0.26, g * (1.66 - i * 0.28)), Vector3(0.8, -1.04 - i * 0.24, g * (1.58 - i * 0.28))], 0.045, 5)
	k.paint(W.INK.lightened(0.1), 0.3).push(Vector3(-0.8, 2.26, 0)).sph(Vector3(0.30, 0.07, 0.24), 12, 5).pop()          # Blasloch mit Blasenfontäne
	for i in 14:
		var a := i * 2.4
		var y := 0.25 + i * 0.13
		W.bubble(k, Vector3(-0.8 + cos(a) * (0.10 + y * 0.24), 2.3 + y, sin(a) * (0.10 + y * 0.24)), 0.13 + 0.06 * (i % 3))
	W.starfish(k, Vector3(0.55, 1.75, 1.18), 0.36, W.SUNNY, Vector3(-42, 0, 14), true)
	k.pop()
	for e: Array in [[-6.1, 1.4, 1.5, W.SUNNY], [6.3, 1.6, 1.3, W.PINK], [2.6, -3.4, 1.9, W.CORAL], [-2.6, -3.7, 1.6, W.LILA], [6.3, -5.2, 1.4, W.CORAL], [-6.3, -5.3, 1.7, W.SUNNY]]:
		W.coral(k, Vector3(e[0], 0.08, e[1]), e[2], e[3], e[0])
	for e: Array in [[4.6, -1.6, 2.7], [-4.6, -3.0, 2.3], [0.4, -3.6, 2.0], [4.2, 2.6, 1.1]]:
		W.weed(k, Vector3(e[0], 0.08, e[1]), e[2], W.KELP, 6, e[0])
	o["moby_base"] = k
	for i in 3:                                        # Wagen: dicke Fische
		k = MeshKit.new()
		fishcar(k, [W.CORAL, W.SUNNY, W.AQUA][i], [W.PEARL, W.LILA, W.CORAL][i])
		o["moby_car%d" % i] = k


## Fischwagen für zwei, schaut nach +z, Sitz bei (±0.2, 0.52, -0.16)
static func fishcar(k: MeshKit, c: Color, c2: Color) -> void:
	k.paint(W.INK.lightened(0.15), 0.4).push(Vector3(0, 0.10, 0)).rbox(Vector3(0.72, 0.12, 1.3), 0.05, 1).pop()
	k.paint(c, 0.5).push(Vector3(0, 0.36, 0.12)).sph(Vector3(0.56, 0.34, 0.92), 22, 12).pop()
	k.paint(W.PEARL, 0.4).push(Vector3(0, 0.26, 0.14)).sph(Vector3(0.545, 0.24, 0.88), 20, 9).pop()
	k.paint(c.darkened(0.25), 0.3).push(Vector3(0, 0.54, -0.12)).sph(Vector3(0.44, 0.15, 0.44), 14, 8).pop()
	seatback(k, Vector3(0, 0.52, -0.18), 0.92, c.lerp(W.PEARL, 0.25))
	for z: float in [0.46, 0.70]:
		k.paint(c2, 0.4).push(Vector3(0, 0.37, z), Vector3(90, 0, 0), Vector3(1.30, 1, 0.86)).torus([0.43, 0.355][int(z > 0.5)], 0.055, 22, 6).pop()
	k.paint(c2, 0.4).push(Vector3(0, 0.60, -0.98), Vector3(-22, 0, 0)).sph(Vector3(0.06, 0.36, 0.20), 11, 7).pop()
	k.push(Vector3(0, 0.22, -0.96), Vector3(26, 0, 0)).sph(Vector3(0.05, 0.24, 0.18), 11, 7).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(c2, 0.4).push(Vector3(g * 0.62, 0.32, 0.22), Vector3(0, g * 28, g * -28)).sph(Vector3(0.20, 0.05, 0.16), 10, 6).pop()
		M.eye(k, Vector3(g * 0.30, 0.54, 0.80), 0.135)
	k.paint(c2.darkened(0.05), 0.5).push(Vector3(0, 0.34, 1.02), Vector3(90, 0, 0), Vector3(1.25, 1, 0.8)).torus(0.10, 0.045, 16, 7).pop()


# --- Seepferdchen-Karussell ----------------------------------------------------------------------------------------

static func _seahorses(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, M.SUN, M.CORAL)
	floor_(k, 5, 5)
	k.push(Vector3(0, 0, -1.0))
	k.paint(W.TEAL.lerp(W.PEARL, 0.2), 0.3).push(Vector3(0, 0.08, 0)).lathe([Vector2(4.05, 0), Vector2(3.95, 0.20), Vector2(0, 0.22)], 44).pop()
	k.paint(W.PEARL, 0.4).push(Vector3(0, 0.24, 0)).torus(3.98, 0.10, 48, 7).pop()
	for i in 40:
		var a := TAU * i / 40.0
		W.pearl(k, Vector3(cos(a) * 3.98, 0.36, sin(a) * 3.98), 0.085, [W.PEARL, W.PINK, W.PEARL, W.SUNNY][i % 4], 0.3)
	for ring: float in [3.15, 1.75]:                   # Blasenbahnen auf dem Boden
		for i in int(ring * 9.0):
			var a := TAU * i / int(ring * 9.0)
			W.bubble(k, Vector3(cos(a) * (ring + 0.2 * sin(i * 2.1)), 0.32, sin(a) * (ring + 0.2 * sin(i * 2.1))), 0.07 + 0.045 * (i % 3))
	k.pop()
	o["seahorses_base"] = k
	k = MeshKit.new()                                  # Dach: eine riesige Qualle auf einem Korallenstamm
	k.paint(W.CORAL, 0.3).lathe([Vector2(0.62, 0), Vector2(0.40, 0.5), Vector2(0.34, 2.2), Vector2(0.46, 3.6), Vector2(0, 3.7)], 18)
	for i in 7:
		var a := i * 2.4
		var y := 0.6 + i * 0.42
		k.paint(W.CORAL.lightened(0.06), 0.3).tube([Vector3(cos(a) * 0.30, y, sin(a) * 0.30), Vector3(cos(a) * 0.62, y + 0.22, sin(a) * 0.62), Vector3(cos(a) * 0.70, y + 0.52, sin(a) * 0.70)], [0.13, 0.10, 0.07], 7).push(Vector3(cos(a) * 0.70, y + 0.54, sin(a) * 0.70)).ball(0.10, 8).pop()
	k.push(Vector3(0, 3.75, 0), Vector3.ZERO, Vector3(3.55, 1.95, 3.55))
	jelly(k, W.PINK, 0)
	k.pop()
	for i in 20:                                       # Rüschen und kurze Fäden
		var a := TAU * i / 20.0
		var d := Vector3(cos(a), 0, sin(a))
		k.paint([W.PINK, W.PEARL][i % 2], 0.5, 0.15).tube([d * 3.42 + Vector3(0, 3.70, 0), d * 3.50 + Vector3(0, 3.38, 0), d * 3.38 + Vector3(0, 3.12 - 0.14 * (i % 2), 0)], [0.17, 0.12, 0.03], 7)
	for i in 3:
		var a := TAU * i / 3.0
		k.push(Vector3(sin(a) * 2.55, 4.72, cos(a) * 2.55), Vector3(0, rad_to_deg(a), 0))
		for g: float in [-1.0, 1.0]:
			M.eye(k, Vector3(g * 0.46, 0.10, 0.52), 0.26)
			k.paint(W.CORAL, 0.2).push(Vector3(g * 0.86, -0.24, 0.50)).sph(Vector3(0.20, 0.12, 0.08), 10, 5).pop()
		M.smile(k, Vector3(0, -0.18, 0.78), 0.26, 0.042, 0.06)
		k.pop()
	W.pearl(k, Vector3(0, 5.86, 0), 0.34, W.PEARL, 0.4)
	o["seahorses_mid"] = k
	for i in 4:
		k = MeshKit.new()
		seahorse(k, [W.SUNNY, W.CORAL, W.AQUA, W.LILA][i], [W.CORAL, W.SUNNY, W.PEARL, W.PINK][i], 0.86, [W.TEAL, W.LILA, W.CORAL, W.SUNNY][i])
		var pts := []                                  # an diesem Fangarm hängt es
		for q in 9:                                    # im Bogen hinter dem Kopf vorbei, damit man beim Mitfahren freie Sicht hat
			pts.push_back(Vector3(0, [0.02, 0.05, 0.26, 0.62, 1.0, 1.4, 1.8, 2.15, 2.45][q], [-0.20, -0.52, -0.80, -0.90, -0.92, -0.90, -0.88, -0.86, -0.84][q]))
		k.paint(W.PINK.lerp(W.PEARL, 0.35), 0.5, 0.2).tube(pts, 0.040, 6, false)
		o["seahorses_horse%d" % i] = k


# --- Quallenlift ---------------------------------------------------------------------------------------------------

static func _medusa(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, M.PINK, M.TEAL)
	floor_(k, 5, 5)
	k.push(Vector3(0, 0, -1.0))
	k.paint(W.ROCK, 0.1).lathe([Vector2(1.5, 0), Vector2(1.05, 0.7), Vector2(0.80, 2.4), Vector2(0.72, 5.4), Vector2(0.95, 6.6), Vector2(0.55, 7.4), Vector2(0, 7.6)], 16)
	for i in 30:                                       # das Riff wächst rundherum
		var a := i * 2.39996
		var y := 0.4 + i * 0.235
		var d := Vector3(cos(a), 0, sin(a))
		var rr := lerpf(1.10, 0.74, clampf(y / 3.0, 0.0, 1.0))
		match i % 4:
			0: W.coral(k, d * rr * 0.92 + Vector3(0, y, 0), 0.75, W.REEF[(i / 4) % 6], i, 4)
			1: k.paint(W.REEF[(i / 4 + 2) % 6], 0.3).push(d * rr + Vector3(0, y, 0), Vector3(0, -rad_to_deg(a), 0)).lathe([Vector2(0.08, -0.16), Vector2(0.42, 0.0), Vector2(0.36, 0.12), Vector2(0, 0.16)], 13).pop()
			2: W.starfish(k, d * (rr + 0.05) + Vector3(0, y, 0), 0.26, W.REEF[(i / 4 + 4) % 6], Vector3(0, 90 - rad_to_deg(a), i * 20))
			3: k.paint(W.ROCK.lightened(0.10), 0.1).push(d * rr * 0.9 + Vector3(0, y, 0)).sph(Vector3(0.42, 0.34, 0.42), 9, 6).pop()
	W.anemone(k, Vector3(0, 7.35, 0), 0.85, W.PINK)
	W.shell(k, Vector3(0, 7.4, 0.55), 0.55, W.CORAL, Vector3(-20, 0, 0), 0.34)
	for i in 6:                                        # Blasenquellen unter jeder Qualle
		var a := TAU * i / 6.0
		var p := Vector3(sin(a), 0, cos(a)) * 2.75
		k.paint(W.ROCK.lightened(0.08), 0.1).push(p + Vector3(0, 0.08, 0)).lathe([Vector2(0.95, 0), Vector2(0.80, 0.16), Vector2(0.55, 0.20), Vector2(0.50, 0.10), Vector2(0, 0.10)], 20).pop()
		W.bubbles(k, p + Vector3(0, 0.25, 0), 5, 0.3, 0.16)
	k.pop()
	o["medusa_base"] = k
	for i in 3:                                        # Glocke, pulsiert einzeln; Rand bei y = 0
		k = MeshKit.new()
		var c: Color = [W.PINK, W.AQUA, W.LILA][i]
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1.18, 1.05, 1.18))
		jelly(k, c, 0)
		for g: float in [-1.0, 1.0]:
			M.eye(k, Vector3(g * 0.28, 0.42, 0.90), 0.145)
			k.paint(W.CORAL, 0.2).push(Vector3(g * 0.50, 0.24, 0.87)).sph(Vector3(0.11, 0.07, 0.04), 8, 5).pop()
		M.smile(k, Vector3(0, 0.26, 1.01), 0.14, 0.024, 0.04)
		k.pop()
		o["medusa_bell%d" % i] = k
		k = MeshKit.new()                              # Fäden und Bank, Sitz bei (±0.24, 0, 0)
		for q in 8:
			var a := TAU * q / 8.0 + PI / 8.0
			var d := Vector3(cos(a), 0, sin(a))
			if d.z > 0.5:                                  # vorn frei lassen, sonst hängen sie im Blick
				continue
			var foot := Vector3(d.x * 0.66, -0.05, d.z * 0.40 - 0.02)
			k.paint(c.lerp(W.PEARL, 0.35 * (q % 2)), 0.5, 0.15).tube([d * 0.95 + Vector3(0, 1.72, 0), d * 1.02 + Vector3(0, 1.15, 0), d * 0.88 + Vector3(0, 0.55, 0), foot, foot + Vector3(d.x * 0.10, -0.42, d.z * 0.10)], [0.050, 0.050, 0.046, 0.044, 0.010], 6)
		W.shell(k, Vector3(0, -0.24, -0.34), 0.86, c, Vector3(-8, 0, 0), 0.26, W.PEARL, 9)
		k.paint(c, 0.3).push(Vector3(0, -0.13, 0.02)).rbox(Vector3(1.16, 0.15, 0.58), 0.07, 3).pop()
		k.paint(W.PEARL, 0.3).push(Vector3(0, -0.22, 0.02)).sph(Vector3(0.66, 0.15, 0.42), 18, 7).pop()
		k.paint(W.GOLD, 0.7).rod(Vector3(-0.58, 0.24, 0.36), Vector3(0.58, 0.24, 0.36), 0.030, 6)
		for g: float in [-1.0, 1.0]:
			k.rod(Vector3(g * 0.58, 0.24, 0.36), Vector3(g * 0.55, -0.12, 0.26), 0.026, 5)
		o["medusa_seat%d" % i] = k


# --- Perlentanz ----------------------------------------------------------------------------------------------------

static func _clams(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, M.LILAC, M.PINK)
	floor_(k, 5, 5)
	o["clams_base"] = k
	k = MeshKit.new()                                  # Drehscheibe mit Muschelmuster, in der Mitte die große Perle
	k.paint(W.PEARL, 0.4).lathe([Vector2(4.0, 0.06), Vector2(3.95, 0.24), Vector2(0, 0.26)], 46)
	for i in 24:
		var a := TAU * i / 24.0
		k.paint([W.PINK, W.AQUA, W.LILA][i % 3].lerp(W.PEARL, 0.25), 0.4).push(Vector3(cos(a) * 3.62, 0.255, sin(a) * 3.62)).sph(Vector3(0.40, 0.025, 0.40), 12, 4).pop()
		W.pearl(k, Vector3(cos(a) * 3.98, 0.24, sin(a) * 3.98), 0.10)
	for i in 7:
		var a := TAU * i / 7.0
		W.coral(k, Vector3(cos(a) * 0.72, 0.25, sin(a) * 0.72), 0.95 + 0.25 * (i % 2), [W.CORAL, W.PINK][i % 2], i, 4)
	k.paint(W.CORAL, 0.3).push(Vector3(0, 0.2, 0)).lathe([Vector2(0.62, 0), Vector2(0.34, 0.5), Vector2(0.42, 1.0), Vector2(0, 1.05)], 16).pop()
	for i in 6:
		var a := TAU * i / 6.0
		W.shell(k, Vector3(cos(a) * 0.28, 1.12, sin(a) * 0.28), 0.95, [W.PINK, W.LILA][i % 2], Vector3(42, 90 - rad_to_deg(a), 0), 0.30, W.PEARL, 7)
	o["clams_disc"] = k
	k = MeshKit.new()
	W.pearl(k, Vector3.ZERO, 0.66, Color("fff6ee"), 0.55)
	k.paint(Color.WHITE, 0.9, 0.7).push(Vector3(-0.26, 0.32, 0.46)).sph(Vector3(0.12, 0.09, 0.06), 9, 5).pop()
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.20, 0.08, 0.60), 0.10)
		k.paint(W.PINK, 0.2).push(Vector3(g * 0.36, -0.08, 0.545)).sph(Vector3(0.08, 0.05, 0.03), 8, 5).pop()
	M.smile(k, Vector3(0, -0.07, 0.655), 0.10, 0.017, 0.03)
	o["clams_pearl"] = k
	for i in 3:
		var c: Color = [W.CORAL, W.LILA, W.AQUA][i]
		k = MeshKit.new()                              # untere Schale mit Bank, schaut nach +z, Sitz bei (±0.22, 0.62, -0.05)
		k.push(Vector3(0, 0.10, -0.92), Vector3(66, 0, 0))
		W.shell(k, Vector3.ZERO, 1.55, c, Vector3(0, 0, 0), -0.46, W.PINK.lerp(W.PEARL, 0.6), 11, true)
		k.pop()
		k.paint(c.darkened(0.05), 0.4).push(Vector3(0, 0.10, 0)).lathe([Vector2(0.55, 0), Vector2(0.42, 0.12), Vector2(0.55, 0.26), Vector2(0, 0.28)], 18).pop()
		k.paint(W.PINK.lerp(W.PEARL, 0.35), 0.3).push(Vector3(0, 0.42, -0.02)).sph(Vector3(0.78, 0.20, 0.66), 20, 9).pop()          # weiches Kissen
		seatback(k, Vector3(0, 0.64, -0.08), 1.06, W.PINK.lerp(W.PEARL, 0.15))
		for g: float in [-1.0, 1.0]:                   # Augen vorn am Muschelrand
			k.paint(c, 0.4).push(Vector3(g * 0.34, 0.30, 0.56)).ball(0.16, 11).pop()
			M.eye(k, Vector3(g * 0.35, 0.36, 0.64), 0.125)
		M.smile(k, Vector3(0, 0.22, 0.70), 0.13, 0.020, 0.05)
		o["clams_car%d" % i] = k
		k = MeshKit.new()                              # Deckel, Angel im Ursprung, offen nach oben (+y)
		W.shell(k, Vector3.ZERO, 1.62, c, Vector3.ZERO, -0.42, W.PINK.lerp(W.PEARL, 0.6), 11, true)
		o["clams_lid%d" % i] = k


# --- Rochenflug ----------------------------------------------------------------------------------------------------

static func _manta(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 6, 6, M.BLUE, M.SUN)
	floor_(k, 6, 6)
	k.push(Vector3(0, 0, -1.0))
	W.rock(k, Vector3(0, 0, 0), Vector3(3.2, 1.6, 3.0), W.ROCK, 0.3)
	k.paint(W.TEAL.lerp(W.PEARL, 0.3), 0.3).lathe([Vector2(0.95, 0.5), Vector2(0.52, 1.2), Vector2(0.44, 3.2), Vector2(0.62, 3.6), Vector2(0, 3.65)], 20)
	for i in 5:
		var a := TAU * i / 5.0 + 0.3
		W.coral(k, Vector3(cos(a) * 1.55, 0.25, sin(a) * 1.55), 1.35 + 0.35 * (i % 2), W.REEF[i], i)
		W.weed(k, Vector3(cos(a + 0.6) * 1.75, 0.15, sin(a + 0.6) * 1.75), 1.9, W.KELP, 5, i)
	for i in 3:
		k.paint([W.GOLD, W.PEARL][i % 2], 0.5).push(Vector3(0, 1.4 + i * 0.75, 0)).torus(0.50, 0.055, 20, 6).pop()
	for e: Array in [[-4.9, -4.0, 1.2, W.PINK], [4.9, -4.0, 1.4, W.SUNNY], [4.9, 3.4, 0.9, W.LILA], [-4.9, 3.4, 1.0, W.CORAL]]:
		W.coral(k, Vector3(e[0], 0.08, e[1]), e[2], e[3], e[0])
	k.pop()
	o["manta_base"] = k
	k = MeshKit.new()                                  # Nabe: Schneckenhaus mit Perle
	W.spire(k, Vector3(0, 0.05, 0), 0.95, 1.5, W.CORAL, W.PEARL, 4.0)
	W.pearl(k, Vector3(0, 1.62, 0), 0.20, W.PEARL, 0.4)
	k.paint(W.GOLD, 0.7).push(Vector3(0, -0.02, 0)).cyl(0.70, 0.16, 0.05, 22).pop()
	o["manta_hub"] = k
	k = MeshKit.new()                                  # Arm, von der Nabe nach +z, 3.25 lang: ein Fangarm
	var pts := []
	for i in 9:
		var u := i / 8.0
		pts.push_back(Vector3(0, -0.34 * sin(u * PI), 0.45 + u * 2.80))
	W.arm(k, pts, 0.21, W.CORAL, Vector3.DOWN, 0.62)
	k.paint(W.GOLD, 0.7).push(Vector3(0, 0, 3.25)).ball(0.20, 11).pop()
	o["manta_arm"] = k
	for i in 3:                                        # Rochen mit vier Plätzen, Flügel extra
		k = MeshKit.new()
		var c: Color = [W.NAVY.lightened(0.10), W.TEAL, W.LILA.darkened(0.06)][i]
		k.push(Vector3(0, 0.05, 0.10), Vector3.ZERO, Vector3(1.95, 2.0, 2.15))
		manta(k, c, W.PEARL, false)
		k.pop()
		for z: float in [0.46, -0.42]:
			seatback(k, Vector3(0, 0.46, z), 0.94, [W.SUNNY, W.CORAL, W.PINK][i])
			k.paint(c, 0.4).push(Vector3(0, 0.26, z)).rbox(Vector3(0.90, 0.22, 0.50), 0.08, 2).pop()
		o["manta_body%d" % i] = k
		k = MeshKit.new()                              # rechter Flügel, Schulter im Ursprung
		k.push(Vector3(-0.42, 0.0, 0.10), Vector3.ZERO, Vector3(1.95, 1.7, 2.15))
		ray_wing(k, 1.0, c, W.PEARL)
		k.pop()
		o["manta_wing%d" % i] = k


# --- Kugelfisch ----------------------------------------------------------------------------------------------------

static func _puffer(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, M.SUN, M.TEAL)
	floor_(k, 5, 5)
	k.push(Vector3(0, 0, -1.0))
	W.rock(k, Vector3.ZERO, Vector3(5.4, 1.2, 5.2), W.ROCK, 0.6)
	k.paint(W.GOLD, 0.7).push(Vector3(0, 0.45, 0)).lathe([Vector2(1.0, 0), Vector2(0.85, 0.3), Vector2(0.55, 0.42), Vector2(0.48, 0.30), Vector2(0, 0.30)], 22).pop()
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		if i % 2 == 0:
			W.coral(k, Vector3(cos(a) * 3.1, 0.08, sin(a) * 3.1), 0.95 + 0.2 * (i % 3), W.REEF[i % 6], i)
		else:
			W.anemone(k, Vector3(cos(a) * 3.15, 0.06, sin(a) * 3.15), 0.62, W.REEF[(i + 2) % 6], i)
	k.pop()
	o["puffer_base"] = k
	k = MeshKit.new()                                  # Körper, Radius 1.5, Mitte im Ursprung
	var c := W.SUNNY
	k.paint(c, 0.35).sph(Vector3(1.5, 1.42, 1.5), 34, 22)
	k.paint(W.PEARL, 0.35).push(Vector3(0, -0.24, 0.05)).sph(Vector3(1.44, 1.22, 1.46), 32, 16).pop()
	for i in 9:
		var a := i * 2.4
		k.paint(W.PEACH, 0.3).push(Vector3(cos(a) * 0.72, 1.16 - 0.10 * (i % 3), sin(a) * 0.72 - 0.15)).sph(Vector3(0.20, 0.10, 0.20), 10, 6).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(c, 0.35).push(Vector3(g * 0.62, 0.62, 1.06)).ball(0.42, 16).pop()
		M.eye(k, Vector3(g * 0.64, 0.68, 1.24), 0.33)
		k.paint(W.PINK, 0.2).push(Vector3(g * 1.0, 0.18, 1.10), Vector3(0, g * 42, 0)).sph(Vector3(0.20, 0.13, 0.06), 10, 6).pop()
	k.paint(W.CORAL, 0.4).push(Vector3(0, 0.12, 1.47), Vector3(90, 0, 0), Vector3(1.15, 1, 0.9)).torus(0.24, 0.105, 24, 9).pop()          # Kussmund
	k.paint(Color("7b3f4f"), 0.2).push(Vector3(0, 0.12, 1.46)).sph(Vector3(0.20, 0.15, 0.05), 12, 6).pop()
	for g: float in [-1.0, 1.0]:                       # Schwanz
		k.paint(W.PEACH, 0.35).push(Vector3(0, 0.25 + g * 0.26, -1.78), Vector3(g * -26, 0, 0)).sph(Vector3(0.09, 0.26, 0.44), 12, 7).pop()
	k.push(Vector3(0, 1.52, -0.35), Vector3(-24, 0, 0)).sph(Vector3(0.09, 0.36, 0.42), 12, 8).pop()
	o["puffer_body"] = k
	k = MeshKit.new()                                  # Stacheln, wachsen beim Aufpusten
	for i in 74:
		var y := 1.0 - 2.0 * (i + 0.5) / 74.0
		var a := i * 2.39996
		var q := sqrt(1.0 - y * y)
		var d := Vector3(cos(a) * q, y, sin(a) * q)
		if d.z > 0.60 and absf(d.x) < 0.75 and d.y > -0.45 or absf(d.y + 0.10) < 0.15 or y < -0.86:
			continue
		var b := Vector3(d.x * 1.46, d.y * 1.38, d.z * 1.46)
		k.paint(W.CORAL if y > -0.12 else W.PEARL2.darkened(0.08), 0.35).tube([b * 0.97, b * 1.10 + d * 0.05, b + d * 0.36], [0.085, 0.055, 0.008], 7)
	o["puffer_spikes"] = k
	k = MeshKit.new()                                  # Flosse
	k.paint(W.PEACH, 0.35)
	for i in 4:
		k.push(Vector3(0.20, 0.08 - i * 0.08, 0), Vector3(0, 0, 24 - i * 20)).sph(Vector3(0.27, 0.085, 0.04), 11, 6).pop()
	o["puffer_fin"] = k
	for i in 5:                                        # Platz: Muschel, schaut nach +z (außen), Sitz bei (0, 0, 0)
		k = MeshKit.new()
		var cc: Color = [W.CORAL, W.AQUA, W.LILA, W.KELP, W.PINK][i]
		W.shell(k, Vector3(0, -0.22, -0.30), 0.72, cc, Vector3(-10, 0, 0), 0.24, W.PEARL, 8)
		k.paint(cc, 0.3).push(Vector3(0, -0.13, 0)).rbox(Vector3(0.66, 0.15, 0.56), 0.07, 3).pop()
		k.paint(W.PEARL, 0.3).push(Vector3(0, -0.24, -0.05)).sph(Vector3(0.38, 0.16, 0.40), 14, 7).pop()
		k.paint(W.GOLD, 0.7).tube([Vector3(-0.32, -0.08, 0.10), Vector3(-0.32, 0.24, 0.32), Vector3(0.32, 0.24, 0.32), Vector3(0.32, -0.08, 0.10)], 0.030, 6)
		o["puffer_seat%d" % i] = k


# --- Krakenschaukel ------------------------------------------------------------------------------------------------

const HOOK := Vector3(0, 5.75, -1.15)        ## hier halten die Fangarme das Boot

static func _kraken(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 4, M.CORAL, M.LILAC)
	floor_(k, 5, 4)
	var c := W.LILA
	k.push(Vector3(0, 0, -2.85))
	W.rock(k, Vector3(0, 0, 0), Vector3(3.6, 1.0, 1.5), W.ROCK, 0.0)
	k.push(Vector3(0, 0.75, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.72))
	W.octo(k, Vector3.ZERO, 1.62, c)
	k.pop()
	k.pop()
	for g: float in [-1.0, 1.0]:                       # zwei Arme heben das Boot, die anderen stützen sich ab
		W.arm(k, [Vector3(g * 1.15, 1.15, -2.75), Vector3(g * 2.55, 1.55, -2.70), Vector3(g * 3.45, 3.10, -2.50), Vector3(g * 3.10, 4.85, -2.10), Vector3(g * 1.85, 6.05, -1.55), Vector3(g * 0.62, 6.10, -1.15), Vector3(g * 0.05, 5.68, -1.0)], 0.50, c, Vector3(-g, -0.4, 0.6), 0.40)
		W.arm(k, [Vector3(g * 1.0, 0.95, -2.5), Vector3(g * 2.3, 0.75, -2.2), Vector3(g * 3.6, 0.32, -2.0), Vector3(g * 4.35, 0.34, -1.1), Vector3(g * 4.45, 0.62, -0.2), Vector3(g * 4.25, 1.0, 0.05)], 0.42, c, Vector3(0, -1, 0.2), 0.24)
		W.arm(k, [Vector3(g * 0.7, 0.85, -2.2), Vector3(g * 1.5, 0.42, -1.4), Vector3(g * 2.4, 0.26, -0.5), Vector3(g * 3.0, 0.30, 0.6), Vector3(g * 2.6, 0.42, 1.1)], 0.36, c, Vector3(0, -1, 0), 0.24)
		W.coral(k, Vector3(g * 4.4, 0.08, -3.4), 1.6, [W.CORAL, W.SUNNY][int(g > 0)], g)
		W.weed(k, Vector3(g * 3.7, 0.08, -3.3), 2.4, W.KELP, 6, g)
	k.paint(W.GOLD, 0.8).push(HOOK + Vector3(0, -0.02, 0.12), Vector3(90, 0, 0)).torus(0.26, 0.085, 20, 8).pop()
	k.paint(W.NAVY, 0.4).push(Vector3(0, 3.50, -2.95), Vector3(-6, 0, 0)).lathe([Vector2(0.98, 0), Vector2(1.02, 0.10), Vector2(0.66, 0.16), Vector2(0.74, 0.62), Vector2(0, 0.74)], 22).pop()          # Kapitänsmütze
	W.shell(k, Vector3(0, 3.62, -2.18), 0.34, W.SUNNY, Vector3(-10, 0, 0), 0.24, W.GOLD, 7)
	o["kraken_base"] = k
	k = MeshKit.new()                                  # das Schiffchen hängt unter dem Haken (Ursprung)
	for g: float in [-1.0, 1.0]:                       # Taue zu Bug und Heck
		for z: float in [-0.52, 0.52]:
			k.paint(W.SAND.darkened(0.14), 0.15).rod(Vector3(0, -0.10, 0), Vector3(g * 1.0, -4.05, z * 1.35), 0.030, 6)
			k.rod(Vector3(0, -0.10, 0), Vector3(g * 1.95, -3.72, z * 1.25), 0.026, 6)
	k.paint(W.GOLD, 0.8).push(Vector3(0, -0.06, 0)).ball(0.17, 11).pop()
	var first := k.v.size()                            # Rumpf aus Planken
	for u in 25:
		var t := u / 24.0
		var x := lerpf(-2.45, 2.45, t)
		var w := 0.84 * pow(sin(clampf(t, 0.02, 0.98) * PI), 0.40)
		var lift := 0.72 * pow(absf(t - 0.5) * 2.0, 3.0)
		for e in 9:
			var a := PI + PI * e / 8.0
			k.paint([W.DRIFT, W.DRIFT.darkened(0.10)][int(e / 2) % 2], 0.2)
			k._vert(Vector3(x, -4.02 + lift + sin(a) * 0.80, -cos(a) * w), Vector3((t - 0.5) * 0.8, sin(a), -cos(a)).normalized())
	k._grid(first, 9, 25)
	k.paint(W.DRIFT.lightened(0.15), 0.2).push(Vector3(0, -4.16, 0)).rbox(Vector3(3.5, 0.10, 1.20), 0.04, 1).pop()
	for z: float in [-1.0, 1.0]:
		var rim := []
		for u in 25:
			var t := u / 24.0
			rim.push_back(Vector3(lerpf(-2.45, 2.45, t), -4.00 + 0.72 * pow(absf(t - 0.5) * 2.0, 3.0), z * 0.84 * pow(sin(clampf(t, 0.02, 0.98) * PI), 0.40)))
		k.paint(W.CORAL, 0.4).tube(rim, 0.075, 8)
		for i in 4:
			W.porthole(k, Vector3(-1.05 + i * 0.70, -4.34, z * 0.755), 0.16, 0.0 if z > 0 else 180.0)
	for g: float in [-1.0, 1.0]:
		k.paint(W.DRIFT.darkened(0.08), 0.2).push(Vector3(g * 2.42, -3.55, 0)).ball(0.26, 11).pop()
		W.shell(k, Vector3(g * 2.62, -3.72, 0), 0.42, W.SUNNY, Vector3(0, g * 90, 0), 0.26, W.PEARL, 7)
	for i in 4:                                        # vier Bänke, zwei schauen nach rechts, zwei nach links
		var x: float = [-1.48, -0.52, 0.52, 1.48][i]
		var f := -1.0 if i < 2 else 1.0
		k.push(Vector3(x, -3.80, 0), Vector3(0, 90.0 * f, 0))
		seatback(k, Vector3(0, 0.08, 0), 1.08, [W.AQUA, W.SUNNY, W.SUNNY, W.AQUA][i])
		k.paint(W.DRIFT, 0.2).push(Vector3(0, -0.18, 0)).rbox(Vector3(0.95, 0.24, 0.34), 0.05, 1).pop()
		k.pop()
	o["kraken_ship"] = k


# --- Schildkrötenreise ---------------------------------------------------------------------------------------------

static func _turtles(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 7, 6, M.LEAF, M.SKY)
	floor_(k, 7, 6)
	var back := RidePath.lay(o, "turtles", k, func(k: MeshKit, r: RidePath) -> void:
		r.ribbon(k.paint(Color("7fd8ea"), 0.9, 0.18).lit(0.8), [Vector2(-0.95, 0.10), Vector2(-0.62, -0.06), Vector2(0.0, -0.12), Vector2(0.62, -0.06), Vector2(0.95, 0.10)], 1)          # die Strömung
		r.ribbon(k.paint(W.TEAL, 0.5), [Vector2(0.95, 0.10), Vector2(0.80, -0.22), Vector2(0, -0.34), Vector2(-0.80, -0.22), Vector2(-0.95, 0.10)], 1)
		for q in 5:                                        # helle Wirbellinien
			r.line(k.paint(Color("e4fbff"), 0.8, 0.25), func(s: float) -> Vector2:
				var x := -0.62 + q * 0.31 + 0.12 * sin(s * TAU / 3.0 + q * 2.0)
				return Vector2(x, -0.075 + 0.11 * x * x), 0.024, 4)
		for s: float in [-1.0, 1.0]:                       # Schaumkrone am Rand
			for j in r.marks(0.4):
				var t := r.at(j * 0.4)
				var d := Vector3(t.basis.x.x, 0, t.basis.x.z).normalized()
				k.paint([Color("f4feff"), Color("c9f2fa")][j % 2], 0.7, 0.1).push(t.origin + d * s * 0.97 + Vector3(0, 0.10, 0)).ball(0.125 + 0.04 * (j % 3), 7).pop(), func(k: MeshKit, r: RidePath) -> void:
		for j in r.marks(2.7):                      # Steine tragen sie
			var p := r.pos(j * 2.7)
			if p.y > 0.9:
				W.rock(k, Vector3(p.x, 0.0, p.z), Vector3(1.0, p.y * 0.66, 0.95), W.ROCK.lerp(W.TEAL, 0.12 * (j % 3)), j), 6.0)
	for e: Array in [[-2.0, -1.2, 2.2, W.CORAL], [1.9, -1.3, 1.9, W.PINK], [0.2, -1.4, 1.5, W.SUNNY], [-6.4, 2.0, 1.2, W.LILA], [6.4, 2.2, 1.3, W.CORAL], [-6.4, -5.4, 1.5, W.PINK]]:
		W.coral(k, Vector3(e[0], 0.08, e[1]), e[2], e[3], e[0], 6)
	for e: Array in [[-3.0, -1.0, 2.8], [3.1, -1.0, 2.5], [0.9, -0.7, 1.7], [-1.0, -2.0, 2.4]]:
		W.weed(k, Vector3(e[0], 0.08, e[1]), e[2], W.KELP, 6, e[0])
	k.push(Vector3(0.4, 0.1, 0.3), Vector3(0, 35, 0))  # Insel mit einer alten Schildkröte, die winkt
	k.push(Vector3(0, 0.38, 0), Vector3(-14, 0, 0), Vector3.ONE * 1.25)
	turtle(k, W.KELP.lerp(W.SAND, 0.4), W.DRIFT.darkened(0.05))
	k.pop()
	k.pop()
	o["turtles_base"] = k
	for i in 3:                                        # Schildkröte mit Doppelsitz; Flossen extra
		k = MeshKit.new()
		var sc: Color = [W.TEAL, W.CORAL.darkened(0.04), W.LILA][i]
		k.push(Vector3(0, 0.22, 0.05), Vector3.ZERO, Vector3(1.45, 1.35, 1.55))
		turtle(k, W.KELP, sc, false)
		k.pop()
		seatback(k, Vector3(0, 0.74, -0.12), 0.94, [W.SUNNY, W.AQUA, W.PINK][i])
		k.paint(sc, 0.4).push(Vector3(0, 0.52, -0.12)).rbox(Vector3(0.90, 0.24, 0.50), 0.08, 2).pop()
		o["turtles_car%d" % i] = k
	k = MeshKit.new()                                  # Flosse rechts vorn, Schulter im Ursprung
	k.paint(W.KELP, 0.35).push(Vector3(0.36, 0, -0.05), Vector3(0, 24, 0)).sph(Vector3(0.52, 0.055, 0.19), 14, 7).pop()
	for i in 3:
		k.paint(W.KELP.lightened(0.18), 0.3).push(Vector3(0.18 + i * 0.20, 0.045, -0.02 - i * 0.08)).sph(Vector3(0.075, 0.02, 0.075), 8, 4).pop()
	o["turtles_fin"] = k


# --- Tauchboot-Reise -----------------------------------------------------------------------------------------------

const CHEST := Vector3(-0.6, 0.35, -0.7)

static func _subs(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 7, 6, M.SUN, M.TEAL)
	floor_(k, 7, 6)
	var back := RidePath.lay(o, "subs", k, func(k: MeshKit, r: RidePath) -> void:
		r.rails(k, 0.34, W.GOLD, W.DRIFT, 0.9), func(k: MeshKit, r: RidePath) -> void:
		for j in r.marks(2.3):
			var p := r.pos(j * 2.3)
			if p.y > 0.9:
				k.paint(W.DRIFT, 0.15).push(Vector3(p.x, 0, p.z)).lathe([Vector2(0.24, 0), Vector2(0.14, 0.2), Vector2(0.12, p.y - 0.12), Vector2(0, p.y - 0.12)], 9).pop()
				k.paint(W.GOLD, 0.6).push(Vector3(p.x, p.y * 0.6, p.z)).torus(0.135, 0.03, 11, 5).pop(), 6.3)
	for side in 2:                                     # Höhle hinten: ein buckliger Felsrücken, innen dunkel und voller Leuchtkristalle
		var first := k.v.size()
		for q in 15:
			var u := q / 14.0
			for i in 17:
				var a := PI * i / 16.0
				var b := 1.0 + 0.10 * sin(q * 1.3 + i * 0.9) + 0.07 * sin(q * 2.9 - i * 1.7) - 0.22 * pow(absf(u - 0.5) * 2.0, 4.0)
				var t := 1.0 if side == 0 else 0.0
				k.paint((W.ROCK.lerp(W.LILA, 0.18 + 0.18 * sin(q * 0.8 + i * 0.6)) if side == 0 else Color("5d5a8c")), 0.1).lit(0.45)
				k._vert(Vector3(lerpf(-3.5, 3.5, u) + 0.10 * sin(i * 2.0 + q), sin(a) * lerpf(3.1, 3.75 * b, t), -4.45 - cos(a) * lerpf(1.32, 1.90 * b, t)), Vector3(0.0, sin(a), -cos(a)) * (1.0 if side == 0 else -1.0))
		k._grid(first, 17, 15)
	for g: float in [-1.0, 1.0]:                       # runde Steine säumen die Eingänge
		for i in 11:
			var a := PI * i / 10.0
			k.paint(W.ROCK.lightened(0.06 * (i % 3)), 0.1).push(Vector3(g * 3.45, sin(a) * 3.02 + 0.1, -4.45 - cos(a) * 1.42), Vector3(0, i * 40, 0)).sph(Vector3(0.42, 0.36, 0.40) * (1.0 + 0.16 * sin(i * 2.4)), 10, 7).pop()
	for i in 9:
		var a := i * 2.4
		W.coral(k, Vector3(-3.0 + i * 0.75, 3.55 + 0.2 * sin(a), -4.45 + 0.9 * sin(a)), 1.0 + 0.4 * (i % 3), W.REEF[i % 6], i, 5)
	for i in 8:                                        # Leuchtkristalle an der Höhlenwand
		k.paint([W.AQUA, W.LILA, W.KELP][i % 3], 0.7, 1.3).push(Vector3(-2.8 + i * 0.8, 1.0 + 0.6 * sin(i * 2.0), -5.35), Vector3(20, i * 40, 14)).lathe([Vector2(0.12, 0), Vector2(0.15, 0.24), Vector2(0, 0.52)], 6).pop()
	k.push(CHEST)                                      # Schatztruhe, Deckel extra
	k.paint(W.DRIFT.darkened(0.12), 0.2).push(Vector3(0, 0.40, 0)).rbox(Vector3(1.9, 0.95, 1.20), 0.08, 2).pop()
	k.paint(W.GOLD, 0.8)
	for x: float in [-0.72, 0.0, 0.72]:
		k.push(Vector3(x, 0.40, 0)).rbox(Vector3(0.16, 1.0, 1.26), 0.04, 1).pop()
	for i in 26:                                       # Gold und Edelsteine
		var a := i * 2.4
		var q := 0.13 * sqrt(i)
		k.paint([W.GOLD, W.GOLD.lightened(0.15), W.CORAL, W.AQUA][i % 4 if i % 5 == 0 else i % 2], 0.9, 0.3).push(Vector3(cos(a) * q * 1.25, 0.98 - q * 0.10 - 0.02 * (i % 3), sin(a) * q * 0.72), Vector3(20 * sin(a), 0, 20 * cos(a))).cyl(0.13, 0.045, 0.012, 10).pop()
	k.pop()
	W.rock(k, CHEST + Vector3(0, -0.4, 0), Vector3(3.2, 0.75, 2.4), W.ROCK, 1.0)
	for e: Array in [[2.0, -0.9, 1.6, W.CORAL], [-2.9, -0.9, 1.3, W.SUNNY], [6.3, 1.7, 1.2, W.PINK], [-6.3, 1.8, 1.3, W.LILA], [6.3, -5.3, 1.6, W.SUNNY]]:
		W.coral(k, Vector3(e[0], 0.08, e[1]), e[2], e[3], e[0])
	for e: Array in [[2.8, -1.4, 2.6], [-3.5, 0.2, 1.6], [1.4, 0.4, 1.3]]:
		W.weed(k, Vector3(e[0], 0.08, e[1]), e[2], W.KELP, 6, e[0])
	o["subs_base"] = k
	k = MeshKit.new()                                  # Truhendeckel, Angel hinten im Ursprung
	k.push(Vector3(0, 0, 0.60), Vector3(0, 0, 90))
	k.paint(W.DRIFT.darkened(0.06), 0.2).push(Vector3(0, -0.95, 0)).lathe([Vector2(0.0, 0), Vector2(0.60, 0.0), Vector2(0.60, 1.9), Vector2(0, 1.9)], 18).pop()
	for y: float in [-0.80, -0.08, 0.64]:
		k.paint(W.GOLD, 0.8).push(Vector3(0, y, 0)).cyl(0.64, 0.16, 0.03, 18).pop()
	k.pop()
	for i in range(k.v.size() - 1, -1, -1):            # untere Hälfte flach drücken
		if k.v[i].y < 0.0:
			k.v[i].y *= 0.06
	k.paint(W.GOLD, 0.8).push(Vector3(0, 0.02, 1.24)).rbox(Vector3(0.34, 0.36, 0.10), 0.05, 2).pop()
	o["subs_lid"] = k
	k = MeshKit.new()                                  # Anglerfisch: schwimmt in der Höhle und leuchtet
	k.paint(W.NAVY, 0.4).sph(Vector3(0.46, 0.44, 0.58), 20, 13)
	k.paint(Color("6b3b52"), 0.2).push(Vector3(0, -0.12, 0.42)).sph(Vector3(0.34, 0.18, 0.18), 16, 8).pop()
	for i in 6:
		k.paint(Color.WHITE, 0.6).push(Vector3(-0.25 + i * 0.10, -0.02 - 0.02 * absf(i - 2.5), 0.55 - 0.03 * absf(i - 2.5))).sph(Vector3(0.04, 0.07, 0.03), 7, 5).pop()
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.21, 0.24, 0.42), 0.115)
		k.paint(W.TEAL, 0.4).push(Vector3(g * 0.48, -0.02, 0.0), Vector3(0, g * 30, g * -16)).sph(Vector3(0.20, 0.05, 0.14), 10, 6).pop()
		k.push(Vector3(0, g * 0.16, -0.70), Vector3(g * -28, 0, 0)).sph(Vector3(0.05, 0.12, 0.24), 10, 6).pop()
	k.paint(W.NAVY, 0.4).tube([Vector3(0, 0.40, 0.10), Vector3(0, 0.78, 0.32), Vector3(0, 0.72, 0.68)], 0.028, 6)
	k.paint(Color("fff2a8"), 0.6, 1.8).push(Vector3(0, 0.66, 0.72)).ball(0.12, 11).pop()
	o["subs_angler"] = k
	for i in 3:                                        # offenes Tauchboot für vier, schaut nach +z
		k = MeshKit.new()
		var c: Color = [W.TEAL, W.CORAL, W.LILA][i]
		var c2: Color = [W.CORAL, W.SUNNY, W.AQUA][i]
		k.paint(W.INK.lightened(0.15), 0.4).push(Vector3(0, 0.08, 0)).rbox(Vector3(0.80, 0.12, 1.8), 0.05, 1).pop()
		k.paint(c, 0.6).push(Vector3(0, 0.42, 0)).sph(Vector3(0.66, 0.38, 1.34), 26, 13).pop()
		k.paint(W.PEARL, 0.5).push(Vector3(0, 0.32, 0)).sph(Vector3(0.645, 0.28, 1.30), 24, 10).pop()
		k.paint(c2, 0.5).push(Vector3(0, 0.66, -0.06), Vector3.ZERO, Vector3(0.62, 1, 1)).torus(0.93, 0.065, 30, 7).pop()          # Rand der Luke
		k.paint(W.INK.lightened(0.2), 0.3).push(Vector3(0, 0.63, -0.06)).sph(Vector3(0.55, 0.10, 0.90), 18, 6).pop()
		seatback(k, Vector3(0, 0.62, 0.36), 0.92, c2)
		seatback(k, Vector3(0, 0.62, -0.46), 0.92, c2)
		W.porthole(k, Vector3(0, 0.44, 1.18), 0.30, 0.0, W.GOLD, false)
		for g: float in [-1.0, 1.0]:
			for z: float in [-0.42, 0.10, 0.60]:
				W.porthole(k, Vector3(g * 0.615, 0.40, z), 0.125, g * 90.0)
			k.paint(Color("fff2b8"), 0.7, 1.2).push(Vector3(g * 0.36, 0.64, 1.08)).ball(0.11, 10).pop()
			k.paint(c2, 0.5).push(Vector3(g * 0.52, 0.42, -1.14), Vector3(0, g * -20, 0)).rbox(Vector3(0.44, 0.07, 0.32), 0.03, 1).pop()
		k.paint(c2, 0.5).push(Vector3(0, 0.80, -1.18), Vector3(-18, 0, 0)).rbox(Vector3(0.07, 0.48, 0.32), 0.03, 1).pop()
		k.paint(W.GOLD, 0.7).tube([Vector3(0.40, 0.66, 0.86), Vector3(0.40, 1.16, 0.86), Vector3(0.40, 1.24, 0.98)], 0.050, 8)          # Sehrohr
		k.paint(Color("c4f1fb"), 0.9, 0.5).push(Vector3(0.40, 1.25, 1.02)).ball(0.055, 7).pop()
		o["subs_car%d" % i] = k
	k = MeshKit.new()                                  # Schraube
	for i in 4:
		k.paint(W.GOLD, 0.8).push(Vector3.ZERO, Vector3(0, 0, 90 * i)).push(Vector3(0, 0.17, 0), Vector3(0, 32, 0)).sph(Vector3(0.075, 0.17, 0.028), 8, 6).pop().pop()
	k.ball(0.07, 8)
	o["subs_prop"] = k
