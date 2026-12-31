class_name ModelsCloud
extends RefCounted
## Eigene Bahnen der Wolkeninsel: Blitz und Donner, Drachenflug, Einhornkarussell, Mondlift, Schäfchenhüpfer,
## Luftschiffschaukel, Windradflug. Das Traumland mit seinen Zimmern steht in models_cloud2.gd.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const W := preload("res://scripts/gfx/dress_cloud.gd")
const S := preload("res://scripts/gfx/models_snow.gd")
const GREY := Color("8f93b8")
const GREY2 := Color("a7abcc")
const NIGHT := Color("5d5596")


static func add(o: Dictionary) -> void:
	_storm(o)
	_drake(o)
	_unicorn(o)
	_moonlift(o)
	_lambs(o)
	_airship(o)
	_windmill(o)
	_more(o)


static func egg(k: MeshKit, p: Vector3, r: Vector3, c: Color, rot := Vector3.ZERO, gloss := 0.3, seg := 16) -> void:
	S.egg(k, p, r, c, rot, gloss, seg)


## Wolkenboden der Bahn mit weichem Rand
static func floor_(k: MeshKit, w: float, d: float, c := W.PUFF2) -> void:
	k.paint(c, 0.08).push(Vector3(0, 0.04, -1.0)).rbox(Vector3(w * 2.0 - 0.5, 0.12, d * 2.0 - 2.4), 0.05, 1).pop()
	var hw := w - 0.42
	var hd := d - 1.36
	for i in int((hw + hd) * 4.0 / 0.64):
		var t := i * 0.64
		var p := Vector3.ZERO
		if t < hw * 2.0:
			p = Vector3(-hw + t, 0, -hd)
		elif t < hw * 2.0 + hd * 2.0:
			p = Vector3(hw, 0, -hd + t - hw * 2.0)
		elif t < hw * 4.0 + hd * 2.0:
			p = Vector3(hw - (t - hw * 2.0 - hd * 2.0), 0, hd)
		else:
			p = Vector3(-hw, 0, hd - (t - hw * 4.0 - hd * 2.0))
		var r := 0.40 + 0.09 * sin(i * 2.7)
		k.paint(W.PUFF.lerp(W.PUFF2, 0.4 * (i % 2)), 0.06).push(p + Vector3(0, 0.08, -1.0)).sph(Vector3(r, r * 0.55, r), 9, 5).pop()


static func bolt(k: MeshKit, p: Vector3, s: float, c := W.GOLD, rot := Vector3.ZERO, glow := 0.7) -> void:
	k.push(p, rot, Vector3.ONE * s)
	k.paint(c, 0.6, glow).prism(PackedVector2Array([Vector2(-0.12, -1.0), Vector2(0.42, 0.10), Vector2(0.10, 0.10), Vector2(0.36, 0.95), Vector2(-0.30, 0.95), Vector2(-0.42, -0.10), Vector2(-0.08, -0.10)]), 0.22)
	k.pop()


## Freundliche Gewitterwolke mit Gesicht nach +z, r = halbe Breite
static func thunder(k: MeshKit, p: Vector3, r: float, yaw := 0.0, happy := true) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * r)
	for i in 10:
		var a := TAU * i / 10.0
		k.paint([GREY, GREY2][i % 2], 0.1).push(Vector3(cos(a) * 0.62, 0.05 + 0.10 * sin(i * 2.3), sin(a) * 0.42)).sph(Vector3(0.36, 0.34, 0.34), 11, 8).pop()
	for i in 5:
		k.paint([GREY2, GREY][i % 2], 0.1).push(Vector3((i - 2) * 0.27, 0.36 + 0.12 * cos((i - 2) * 0.8), -0.04)).sph(Vector3(0.32, 0.32, 0.33), 11, 8).pop()
	k.paint(GREY2, 0.1).push(Vector3(0, 0.10, 0.08)).sph(Vector3(0.68, 0.42, 0.52), 18, 11).pop()
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.22, 0.24, 0.575), 0.12)
		egg(k, Vector3(g * 0.42, 0.06, 0.52), Vector3(0.10, 0.06, 0.04), W.ROSE, Vector3(0, g * 30, 0), 0.2, 9)
		k.paint(GREY.darkened(0.3), 0.2).push(Vector3(g * 0.24, 0.43, 0.565), Vector3(-12, 0, g * (-14 if happy else 14))).rbox(Vector3(0.22, 0.05, 0.06), 0.02, 1).pop()
	if happy:
		M.smile(k, Vector3(0, 0.04, 0.60), 0.16, 0.024, 0.04)
	else:
		egg(k, Vector3(0, 0.0, 0.585), Vector3(0.15, 0.11, 0.05), Color("45395f"), Vector3.ZERO, 0.2, 12)
	k.pop()


# --- Blitz und Donner --------------------------------------------------------------------------------------------------------

const FLASH := [Vector3(-3.6, 5.2, -1.6), Vector3(1.4, 4.6, -1.5), Vector3(4.65, 5.7, -1.3)]      ## hier wohnen die Gewitterwolken

static func _storm(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 7, 6, M.LILAC, M.SUN)
	floor_(k, 7, 6)
	var back := RidePath.lay(o, "storm", k, func(k: MeshKit, r: RidePath) -> void:
		r.rails(k, 0.36, W.GOLD, NIGHT.lightened(0.15), 0.62), func(k: MeshKit, r: RidePath) -> void:
		for j in r.marks(2.4, 0.3):                        # Säulen mit Wolkenfuß
			var p := r.pos(j * 2.4 + 0.3)
			if p.y < 0.9:
				continue
			k.paint([NIGHT.lightened(0.30), W.LILA][j % 2], 0.4).push(Vector3(p.x, 0, p.z)).cyl(0.11, p.y - 0.12, 0.01, 9).pop()
			if j % 2 == 0:
				W.cloud(k, Vector3(p.x, 0.02, p.z), Vector3(0.9, 0.5, 0.9), 5, W.PUFF, 8)
			else:
				k.paint(W.GOLD, 0.7).push(Vector3(p.x, p.y * 0.5, p.z)).torus(0.14, 0.045, 11, 5).pop(), 6.2)
	thunder(k, FLASH[0], 1.25, 24.0)
	thunder(k, FLASH[1], 1.35, -10.0, false)
	thunder(k, FLASH[2], 1.0, -26.0)
	for i in 3:                                        # Halt für die Wolken
		var p: Vector3 = FLASH[i]
		k.paint(W.PUFF2, 0.5).push(Vector3(p.x, 0, p.z)).cyl(0.10, p.y - 0.2, 0.01, 9).pop()
	for i in 22:                                       # Regentropfen aus Glas an Schnüren
		var c: Vector3 = FLASH[i % 3]
		var p := c + Vector3(sin(i * 2.4) * 0.85, -0.55 - 0.55 * fposmod(i * 0.37, 1.0) - 0.2, cos(i * 1.7) * 0.45)
		k.paint(W.SKYB, 0.95, 0.2).push(p).lathe([Vector2(0, -0.10), Vector2(0.075, -0.03), Vector2(0.055, 0.05), Vector2(0, 0.16)], 7).pop()
	for g: float in [-1.0, 1.0]:                       # Blitztor vorn
		var s := RidePath.of("storm").at(5.4)
		k.push(Vector3(s.origin.x, 0, s.origin.z), Vector3(0, rad_to_deg(atan2(s.basis.z.x, s.basis.z.z)), 0))
		bolt(k, Vector3(g * 1.12, 1.75, 0), 1.30, W.GOLD, Vector3(0, 0, g * -6))
		W.cloud(k, Vector3(g * 1.12, 0.02, 0), Vector3(1.1, 0.55, 0.9), 6, W.PUFF, 9)
		if g > 0:
			thunder(k, Vector3(0, 3.15, 0), 1.0, 180.0)
			thunder(k, Vector3(0, 3.15, 0.0), 1.0)
		k.pop()
	for e: Array in [[-1.9, 0.05, -3.2, 2.2], [3.7, 0.05, 0.9, 1.4], [-5.2, 0.05, -5.0, 2.0], [0.2, 0.05, 1.3, 1.1]]:
		W.cloud(k, Vector3(e[0], e[1], e[2]), Vector3(1.0, 0.55, 0.8) * float(e[3]), 7, [GREY2.lightened(0.35), W.PUFF][int(e[3] < 2.0)], 11)
	o["storm_base"] = k
	k = MeshKit.new()                                  # Blitze, zucken auf und verschwinden; Ursprung = Wolkenmitte
	for i in 3:
		bolt(k, Vector3((i - 1) * 0.62, -1.15 - 0.2 * (i % 2), 0.1), 0.72 - 0.10 * (i % 2), Color("fff0a0"), Vector3(0, 0, (i - 1) * 12), 2.2)
	o["storm_flash"] = k
	for i in 3:                                        # Blitzwagen: Wölkchen mit goldenem Blitz am Bug
		k = MeshKit.new()
		var c: Color = [GREY2, W.LILA, W.SKYB][i]
		W.cloud(k, Vector3(0, 0.02, -0.05), Vector3(1.30, 0.66, 2.05), 10, c.lerp(W.PUFF, 0.35), 11)
		bolt(k, Vector3(0, 0.52, 0.86), 0.52, W.GOLD, Vector3(-66, 180, 0), 0.5)
		for g: float in [-1.0, 1.0]:
			bolt(k, Vector3(g * 0.60, 0.42, -0.35), 0.34, W.GOLD, Vector3(0, 90, 0), 0.4)
			M.eye(k, Vector3(g * 0.20, 0.42, 0.93), 0.085)
		k.paint(NIGHT.lightened(0.10), 0.35).push(Vector3(0, 0.44, -0.18)).rbox(Vector3(0.82, 0.14, 0.46), 0.055, 2).pop().push(Vector3(0, 0.78, -0.48), Vector3(-9, 0, 0)).rbox(Vector3(0.86, 0.62, 0.13), 0.06, 2).pop()
		k.paint(W.GOLD, 0.8).rod(Vector3(-0.40, 0.78, 0.24), Vector3(0.40, 0.78, 0.24), 0.032, 6)
		for g: float in [-1.0, 1.0]:
			k.rod(Vector3(g * 0.40, 0.46, 0.20), Vector3(g * 0.40, 0.78, 0.24), 0.028, 5)
		o["storm_car%d" % i] = k


# --- Drachenflug -----------------------------------------------------------------------------------------------------------------

const DRAGON := Color("7fd0b4")

static func _drake(o: Dictionary) -> void:
	var c := DRAGON
	var pale := Color("fdf0c4")
	var k := MeshKit.new()
	W.queue(k, 7, 6, M.LEAF, M.PINK)
	floor_(k, 7, 6)
	var back := RidePath.lay(o, "drake", k, func(k: MeshKit, r: RidePath) -> void:
		for i in r.marks(0.62):                     # Wolkenstraße unter dem Drachen
			var p := r.pos(i * 0.62)
			k.paint(W.PUFF.lerp([W.ROSE, W.SKYB, W.BUTTER][(i / 3) % 3], 0.22), 0.06).push(p + Vector3(0.10 * sin(i * 2.1), -0.42, 0.10 * cos(i * 1.7))).sph(Vector3(0.62, 0.24, 0.60), 10, 6).pop()
		var st := RidePath.of("drake").length / 16.0
		for i in r.marks(st):
			var t := r.at(i * st)
			if r.open or t.origin.y > 1.3:
				for g: float in [-1.0, 1.0]:
					W.star(k, t.origin + t.basis.x * g * 0.78 + Vector3(0, -0.28, 0), 0.13, W.GOLD, i * 30.0, 0.6), Callable(), 6.2)
	# Drachenburg auf dem Wolkenberg
	k.push(Vector3(0, 0, -1.2))
	for e: Array in [[0.0, 0.0, 0.0, 4.6, 1.2], [-0.5, 0.75, 0.1, 3.3, 1.1], [0.4, 1.4, -0.1, 2.4, 0.95]]:
		W.cloud(k, Vector3(e[0], e[1], e[2]), Vector3(e[3], e[4], float(e[3]) * 0.8), 9, W.PUFF, 13)
	k.push(Vector3(0.3, 1.95, -0.1))
	for e: Array in [[0.0, 0.0, 1.9, 0.72, W.ROSE], [-0.95, 0.35, 1.2, 0.46, W.SKYB], [0.95, 0.30, 1.35, 0.46, W.LILA]]:
		k.push(Vector3(e[0], 0, e[1]))
		k.paint((e[4] as Color).lerp(W.PUFF, 0.4), 0.2).lathe([Vector2(float(e[3]) * 1.08, 0), Vector2(e[3], 0.2), Vector2(float(e[3]) * 0.95, float(e[2]) - 0.2), Vector2(float(e[3]) * 1.12, e[2]), Vector2(0, e[2])], 18).pop()
		k.push(Vector3(e[0], 0, e[1]))
		W.window(k, Vector3(0, float(e[2]) * 0.42, float(e[3]) * 0.93), 0.0, 0.52)
		W.swirl(k, Vector3(0, e[2], 0), float(e[3]) * 1.45, float(e[3]) * 1.9, e[4], W.PUFF, 3)
		k.pop()
	W.star(k, Vector3(0, 3.65, 0), 0.32, W.GOLD, 0.0, 0.7, true)
	k.pop()
	k.pop()
	for e: Array in [[-3.6, 0.6], [3.7, 0.2]]:         # Dracheneier im Nest
		k.push(Vector3(e[0], 0.1, e[1]))
		W.cloud(k, Vector3.ZERO, Vector3(1.5, 0.5, 1.3), 8, W.PUFF, 9)
		for i in 3:
			egg(k, Vector3((i - 1) * 0.36, 0.46, 0.05 * (i % 2)), Vector3(0.22, 0.29, 0.22), [c, W.ROSE, W.BUTTER][i], Vector3(0, 0, (1 - i) * 10), 0.5, 13)
			for q in 4:
				egg(k, Vector3((i - 1) * 0.36 + 0.13 * cos(q * 1.6), 0.46 + 0.13 * sin(q * 2.3), 0.05 * (i % 2) + 0.17), Vector3(0.04, 0.05, 0.03), W.PUFF, Vector3.ZERO, 0.5, 6)
		k.pop()
	o["drake_base"] = k
	k = MeshKit.new()                                  # Kopf und Hals, Flug nach +z
	egg(k, Vector3(0, 0.30, -0.25), Vector3(0.52, 0.46, 0.80), c, Vector3.ZERO, 0.4, 20)
	egg(k, Vector3(0, 0.16, -0.18), Vector3(0.42, 0.38, 0.72), pale, Vector3.ZERO, 0.4, 16)
	k.paint(c, 0.4).tube([Vector3(0, 0.45, 0.25), Vector3(0, 0.85, 0.62), Vector3(0, 1.22, 0.78)], [0.40, 0.31, 0.30], 14)
	k.paint(pale, 0.4).tube([Vector3(0, 0.34, 0.38), Vector3(0, 0.76, 0.76), Vector3(0, 1.10, 0.93)], [0.31, 0.23, 0.21], 12)
	egg(k, Vector3(0, 1.45, 0.90), Vector3(0.46, 0.40, 0.44), c, Vector3.ZERO, 0.4, 20)
	egg(k, Vector3(0, 1.32, 1.30), Vector3(0.35, 0.25, 0.36), c.lightened(0.14), Vector3.ZERO, 0.4, 17)
	k.paint(W.INK, 0.4).tube([Vector3(-0.29, 1.29, 1.44), Vector3(-0.15, 1.21, 1.61), Vector3(0, 1.19, 1.66), Vector3(0.15, 1.21, 1.61), Vector3(0.29, 1.29, 1.44)], 0.016, 5)
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.22, 1.62, 1.20), 0.135)
		egg(k, Vector3(g * 0.11, 1.45, 1.63), Vector3(0.045, 0.035, 0.03), c.darkened(0.4), Vector3.ZERO, 0.4, 7)
		egg(k, Vector3(g * 0.36, 1.32, 1.24), Vector3(0.08, 0.05, 0.05), W.ROSE.darkened(0.05), Vector3(0, g * 45, 0), 0.2, 9)
		k.paint(W.GOLD.lightened(0.15), 0.6).tube([Vector3(g * 0.22, 1.76, 0.78), Vector3(g * 0.32, 2.0, 0.62), Vector3(g * 0.30, 2.22, 0.58)], [0.09, 0.06, 0.012], 8)
		k.paint(W.ROSE, 0.3).push(Vector3(g * 0.46, 1.58, 0.72), Vector3(0, g * -20, g * 28)).sph(Vector3(0.22, 0.12, 0.05), 10, 6).pop()
	_spines(k, [Vector3(0, 1.86, 0.70), Vector3(0, 1.60, 0.46), Vector3(0, 1.22, 0.32), Vector3(0, 0.90, 0.02), Vector3(0, 0.80, -0.35)])
	o["drake_head"] = k
	k = MeshKit.new()                                  # Flügel nach +x
	for i in 4:
		k.paint([W.ROSE, W.BUTTER, W.ROSE, W.BUTTER][i].lerp(W.PUFF, 0.15), 0.3).push(Vector3(0.62 + 0.10 * (i % 2), 0.10, 0.30 - i * 0.26), Vector3(0, 10 + i * 13, 10)).sph(Vector3(0.72 - i * 0.07, 0.035, 0.20), 12, 5).pop()
	k.paint(c, 0.4).tube([Vector3(0, 0, 0.2), Vector3(0.7, 0.20, 0.42), Vector3(1.40, 0.18, 0.20)], [0.09, 0.075, 0.03], 8)
	o["drake_wing"] = k
	for i in 3:                                        # Rumpfglied mit zwei Sitzen, das dritte trägt den Schwanz
		k = MeshKit.new()
		var c2: Color = [c, c.lightened(0.10), c][i]
		egg(k, Vector3(0, 0.26, 0), Vector3(0.55, 0.42, 1.08), c2, Vector3.ZERO, 0.4, 20)
		egg(k, Vector3(0, 0.12, 0.02), Vector3(0.44, 0.34, 0.98), pale, Vector3.ZERO, 0.4, 16)
		for g: float in [-1.0, 1.0]:
			egg(k, Vector3(g * 0.46, 0.02, 0.35), Vector3(0.15, 0.20, 0.20), c2.darkened(0.06), Vector3(0, 0, g * 20), 0.4, 11)
			for q in 3:
				egg(k, Vector3(g * 0.53, 0.32, -0.45 + q * 0.42), Vector3(0.03, 0.09, 0.09), [W.ROSE, W.BUTTER][q % 2], Vector3(0, 0, -g * 10), 0.4, 8)
		k.paint(W.ROSE, 0.3).push(Vector3(0, 0.62, 0.02)).rbox(Vector3(0.86, 0.12, 0.46), 0.05, 2).pop().push(Vector3(0, 0.92, -0.26), Vector3(-9, 0, 0)).rbox(Vector3(0.88, 0.58, 0.12), 0.055, 2).pop()
		k.paint(W.GOLD, 0.8).tube([Vector3(-0.42, 0.66, 0.20), Vector3(-0.38, 0.94, 0.30), Vector3(0.38, 0.94, 0.30), Vector3(0.42, 0.66, 0.20)], 0.030, 6)
		_spines(k, [Vector3(0, 0.66, -0.62), Vector3(0, 0.60, 0.62)])
		if i == 2:
			k.paint(c2, 0.4).tube([Vector3(0, 0.26, -0.80), Vector3(0.05, 0.30, -1.30), Vector3(0.10, 0.48, -1.75), Vector3(0.05, 0.72, -2.05)], [0.34, 0.21, 0.12, 0.05], 11)
			_spines(k, [Vector3(0.04, 0.50, -1.15), Vector3(0.08, 0.55, -1.52)])
			k.push(Vector3(0.05, 0.86, -2.12), Vector3(0, 90, 0))
			k.paint(W.ROSE, 0.4).prism(PackedVector2Array([Vector2(0, -0.26), Vector2(0.30, 0.06), Vector2(0.17, 0.26), Vector2(0, 0.15), Vector2(-0.17, 0.26), Vector2(-0.30, 0.06)]), 0.10)       # Herz am Schwanz
			k.pop()
		o["drake_part%d" % i] = k


static func _spines(k: MeshKit, l: Array) -> void:
	for p: Vector3 in l:
		k.paint(W.ROSE, 0.4).push(p, Vector3(-24, 0, 0)).push(Vector3.ZERO, Vector3.ZERO, Vector3(0.55, 1, 1)).lathe([Vector2(0.14, -0.06), Vector2(0.09, 0.10), Vector2(0, 0.24)], 7).pop().pop()


# --- Einhornkarussell ---------------------------------------------------------------------------------------------------------------

const UR := 3.25

## Höhe der Regenbogenbahn über dem Winkel a
static func wave(a: float) -> float:
	return 0.52 + 0.34 * (0.5 - 0.5 * cos(a * 3.0))


## Einhorn im Galopp, Sattel bei y ≈ 0.98, schaut nach +z
static func unicorn(k: MeshKit, c: Color, mane: Array, saddle: Color, foal := false) -> void:
	egg(k, Vector3(0, 0.72, -0.08), Vector3(0.25, 0.26, 0.50), c, Vector3.ZERO, 0.3, 17)
	for g: float in [-1.0, 1.0]:
		k.paint(c, 0.3).tube([Vector3(g * 0.13, 0.62, 0.26), Vector3(g * 0.14, 0.36, 0.44 + 0.10 * g), Vector3(g * 0.14, 0.14, 0.40 + 0.22 * g)], [0.10, 0.075, 0.065], 8)
		k.tube([Vector3(g * 0.13, 0.62, -0.38), Vector3(g * 0.14, 0.36, -0.52 + 0.10 * g), Vector3(g * 0.14, 0.14, -0.50 + 0.22 * g)], [0.11, 0.075, 0.065], 8)
		egg(k, Vector3(g * 0.14, 0.10, 0.42 + 0.22 * g), Vector3(0.085, 0.065, 0.095), W.GOLD, Vector3.ZERO, 0.7, 8)
		egg(k, Vector3(g * 0.14, 0.10, -0.48 + 0.22 * g), Vector3(0.085, 0.065, 0.095), W.GOLD, Vector3.ZERO, 0.7, 8)
	k.paint(c, 0.3).tube([Vector3(0, 0.80, 0.28), Vector3(0, 1.06, 0.46), Vector3(0, 1.30, 0.52)], [0.20, 0.16, 0.16], 11)
	egg(k, Vector3(0, 1.38, 0.58), Vector3(0.21, 0.20, 0.22), c, Vector3.ZERO, 0.3, 15)
	egg(k, Vector3(0, 1.28, 0.78), Vector3(0.145, 0.125, 0.17), c.lerp(W.ROSE, 0.35), Vector3(16, 0, 0), 0.3, 13)
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.135, 1.43, 0.735), 0.060, Vector3(g * 0.5, 0, 1))
		egg(k, Vector3(g * 0.17, 1.32, 0.72), Vector3(0.045, 0.03, 0.02), W.ROSE.darkened(0.06), Vector3(0, g * 40, 0), 0.2, 7)
		egg(k, Vector3(g * 0.05, 1.32, 0.935), Vector3(0.016, 0.02, 0.012), W.INK, Vector3.ZERO, 0.4, 5)
		k.paint(c, 0.3).push(Vector3(g * 0.12, 1.55, 0.50), Vector3(-8, 0, -g * 18)).lathe([Vector2(0.055, 0), Vector2(0.045, 0.07), Vector2(0, 0.17)], 7).pop()
	M.smile(k, Vector3(0, 1.225, 0.935), 0.05, 0.010, 0.02)
	k.push(Vector3(0, 1.56, 0.68), Vector3(24, 0, 0))    # gedrehtes Horn
	k.paint(W.GOLD.lightened(0.12), 0.7, 0.35).lathe([Vector2(0.055, 0), Vector2(0.03, 0.20), Vector2(0, 0.38)], 9)
	for i in 4:
		k.paint(W.GOLD, 0.7).push(Vector3(0, 0.04 + i * 0.075, 0), Vector3(14, 0, 0)).torus(0.052 - i * 0.011, 0.010, 10, 4).pop()
	k.pop()
	for i in 7:                                        # Mähne in Regenbogenlocken
		var u := i / 6.0
		var p := Vector3(0.0, 1.60, 0.52).lerp(Vector3(0.0, 0.98, 0.20), u)
		egg(k, p + Vector3(0.05 * (1 if i % 2 else -1), 0.02 * sin(i * 2.0), -0.06), Vector3(0.105, 0.115, 0.115), mane[i % mane.size()], Vector3.ZERO, 0.25, 9)
	for i in 5:
		var u := i / 4.0
		egg(k, Vector3(0.05 * sin(u * 5.0), 0.82 - u * 0.22 + 0.16 * sin(u * PI), -0.58 - u * 0.36), Vector3(0.11, 0.11, 0.13) * (1.05 - 0.35 * absf(u - 0.4)), mane[i % mane.size()], Vector3.ZERO, 0.25, 9)
	if foal:
		return
	k.paint(saddle, 0.3).push(Vector3(0, 0.75, -0.10)).sph(Vector3(0.275, 0.26, 0.25), 15, 10).pop()
	k.paint(W.GOLD, 0.7).push(Vector3(0, 0.985, -0.10)).rbox(Vector3(0.34, 0.09, 0.40), 0.04, 2).pop().push(Vector3(0, 1.10, -0.30), Vector3(-10, 0, 0)).rbox(Vector3(0.36, 0.26, 0.07), 0.035, 2).pop()
	for g: float in [-1.0, 1.0]:                       # Flügelchen
		for i in 3:
			k.paint(W.PUFF.lerp(W.PUFF2, 0.2 * i), 0.3).push(Vector3(g * (0.32 + 0.03 * (2 - i)), 0.86 - i * 0.07, 0.02 - i * 0.10), Vector3(0, g * 62, g * (30 - i * 14))).sph(Vector3(0.26 - i * 0.035, 0.075, 0.035), 9, 5).pop()


static func _unicorn(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, M.PINK, M.LILAC)
	floor_(k, 5, 5)
	k.push(Vector3(0, 0, -1.0))
	var n := 90
	for q in 6:                                        # gewellte Regenbogenbahn
		var first := k.v.size()
		k.paint(W.BOW[5 - q], 0.45, 0.06)
		for i in n + 1:
			var a := TAU * i / n
			var y := wave(a) - 0.02
			for e in 2:
				var rr := UR - 0.54 + (q + e) * 0.18
				k._vert(Vector3(sin(a) * rr, y, cos(a) * rr), Vector3(-cos(a) * 0.3 * sin(a * 3.0), 1, sin(a) * 0.3 * sin(a * 3.0)).normalized())
		k._grid(first, 2, n + 1)
	for s: float in [-0.54, 0.54]:                     # Ränder bis auf die Wolke
		var first := k.v.size()
		k.paint(W.PUFF, 0.3)
		for i in n + 1:
			var a := TAU * i / n
			var d := Vector3(sin(a), 0, cos(a))
			if s > 0:
				k._vert(d * (UR + s) + Vector3(0, wave(a) - 0.02, 0), d)
				k._vert(d * (UR + s + 0.06) + Vector3(0, 0.05, 0), d)
			else:
				k._vert(d * (UR + s - 0.06) + Vector3(0, 0.05, 0), -d)
				k._vert(d * (UR + s) + Vector3(0, wave(a) - 0.02, 0), -d)
		k._grid(first, 2, n + 1)
		var rim := []
		for i in n + 1:
			var a := TAU * i / n
			rim.push_back(Vector3(sin(a) * (UR + s), wave(a), cos(a) * (UR + s)))
		k.paint(W.GOLD, 0.6).tube(rim, 0.045, 6, false)
	for i in 9:
		var a := TAU * i / 9.0 + 0.2
		W.cloud(k, Vector3(sin(a) * 4.15, 0.02, cos(a) * 4.0), Vector3(1.3, 0.55 + 0.12 * (i % 3), 0.9), 6, W.PUFF, 9)
	W.cloud(k, Vector3(0, 0.02, 0), Vector3(3.6, 0.65, 3.6), 11, W.PUFF, 12)
	k.pop()
	o["unicorn_base"] = k
	k = MeshKit.new()                                  # Zuckerwatteturm dreht sich mit seinen Sternen
	k.paint(W.LILA.lerp(W.PUFF, 0.35), 0.2).lathe([Vector2(1.05, 0), Vector2(0.80, 0.4), Vector2(0.62, 2.2), Vector2(0.92, 2.7), Vector2(0, 2.75)], 24)
	for i in 3:
		k.paint([W.GOLD, W.PUFF][i % 2], 0.6).push(Vector3(0, 0.55 + i * 0.75, 0)).torus(0.80 - i * 0.07, 0.055, 24, 6).pop()
	W.swirl(k, Vector3(0, 2.70, 0), 1.75, 1.75, W.ROSE, W.PUFF, 4)
	W.star(k, Vector3(0, 4.95, 0), 0.42, W.GOLD, 0.0, 0.7, true)
	for i in 8:
		var a := TAU * i / 8.0
		var p := Vector3(sin(a) * 1.55, 2.62, cos(a) * 1.55)
		k.paint(W.GOLD, 0.7).rod(p, p - Vector3(0, 0.42 + 0.16 * (i % 2), 0), 0.012, 4)
		W.star(k, p - Vector3(0, 0.58 + 0.16 * (i % 2), 0), 0.17, [W.GOLD, W.ROSE, W.SKYB, W.MINT][i % 4], rad_to_deg(a), 0.6)
	o["unicorn_mid"] = k
	for i in 3:
		k = MeshKit.new()
		unicorn(k, [W.PUFF, Color("fdeef6"), Color("eef4ff")][i], [[W.BOW[0], W.BOW[1], W.BOW[2]], [W.BOW[3], W.BOW[4], W.BOW[5]], [W.BOW[5], W.BOW[0], W.BOW[4]]][i], [W.ROSE, W.SKYB, W.LILA][i])
		o["unicorn_horse%d" % i] = k
	k = MeshKit.new()
	unicorn(k, Color("fdf3d8"), [W.BOW[0], W.BOW[2], W.BOW[4]], W.ROSE, true)
	o["unicorn_foal"] = k


# --- Mondlift --------------------------------------------------------------------------------------------------------------------------

static func _moonlift(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 4, M.SUN, M.LILAC)
	floor_(k, 5, 4)
	k.push(Vector3(0, 0, -1.3))
	W.cloud(k, Vector3(0, 0.0, 0), Vector3(3.6, 0.6, 1.9), 11, W.PUFF, 11)
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 3.25, 0, 0))
		W.cloud(k, Vector3.ZERO, Vector3(2.0, 0.95, 1.9), 8, W.PUFF, 11)
		W.cane(k, Vector3(0, 0.3, 0), 6.6, 0.17, [W.ROSE, W.SKYB][int(g > 0)], 20)
		W.star(k, Vector3(0, 7.45, -0.07), 0.55, W.GOLD, 0.0, 0.7, true)
		for i in 5:                                    # Sternchen steigen am Mast hinauf
			W.star(k, Vector3(-g * 0.30, 1.5 + i * 1.1, 0.10), 0.13, W.BUTTER, 0.0, 0.8)
		k.pop()
	W.rainbow(k, Vector3(0, 6.05, -0.28), 3.25, 0.66, 0.09, 26, true)
	k.pop()
	for g: float in [-1.0, 1.0]:
		W.cloud(k, Vector3(g * 1.6, 0.03, -3.9), Vector3(2.0, 1.0, 1.2), 7, W.PUFF, 11)
		k.push(Vector3(g * 4.25, 0.1, 1.45), Vector3(0, -g * 20, 0))
		W.star(k, Vector3(0, 0.5, 0), 0.42, [W.ROSE, W.SKYB][int(g > 0)], 0.0, 0.2, true)
		k.pop()
	o["moonlift_base"] = k
	k = MeshKit.new()                                  # der Mond als Schiffchen, Aufhängung im Ursprung, Bänke 1.55 tiefer
	k.push(Vector3(0, -1.20, 0), Vector3(0, 0, 90))
	k.paint(W.BUTTER, 0.4, 0.22)
	W.crescent(k, 2.35, 26, 22)
	k.pop()
	for g: float in [-1.0, 1.0]:                       # Seile und Gesicht vorn
		k.paint(W.GOLD, 0.7).rod(Vector3(g * 2.55, 0.05, 0), Vector3(g * 1.80, 0.02, 0), 0.05, 7)
		k.push(Vector3(g * 2.62, 0.05, 0), Vector3(0, 90, 0)).push(Vector3.ZERO, Vector3(90, 0, 0)).torus(0.26, 0.07, 16, 7).pop().pop()
		k.paint(W.INK, 0.5).tube([Vector3(g * 0.30 - 0.16, -2.72, 0.90), Vector3(g * 0.30, -2.80, 0.93), Vector3(g * 0.30 + 0.16, -2.72, 0.90)], 0.030, 6)
		egg(k, Vector3(g * 0.62, -2.90, 0.83), Vector3(0.17, 0.10, 0.06), W.ROSE, Vector3(0, g * 16, 0), 0.2, 11)
	M.smile(k, Vector3(0, -2.92, 0.92), 0.20, 0.028, 0.05)
	for row in 2:
		var z := 0.40 - row * 0.82
		for i in 4:
			var x := -0.99 + i * 0.66
			var y := -1.90 + 0.10 * absf(i - 1.5) * absf(i - 1.5)
			k.paint([W.ROSE, W.SKYB, W.LILA, W.MINT][(i + row) % 4], 0.3).push(Vector3(x, y, z)).rbox(Vector3(0.60, 0.14, 0.44), 0.055, 2).pop().push(Vector3(x, y + 0.34, z - 0.22), Vector3(-8, 0, 0)).rbox(Vector3(0.60, 0.60, 0.11), 0.05, 2).pop()
		k.paint(W.GOLD, 0.8).tube([Vector3(-1.36, -1.40, z + 0.30), Vector3(-0.7, -1.50, z + 0.34), Vector3(0.7, -1.50, z + 0.34), Vector3(1.36, -1.40, z + 0.30)], 0.034, 6)
	k.push(Vector3(-1.72, 0.35, 0), Vector3(0, 0, 24))   # Schlafmütze auf der Spitze
	k.paint(W.LILA, 0.2).tube([Vector3(0, -0.42, 0), Vector3(-0.08, 0.05, 0), Vector3(-0.42, 0.22, 0), Vector3(-0.72, 0.02, 0)], [0.30, 0.22, 0.13, 0.05], 13)
	k.paint(W.PUFF, 0.1).push(Vector3(-0.75, -0.06, 0)).ball(0.13, 10).pop()
	k.pop()
	o["moonlift_car"] = k


# --- Schäfchenhüpfer --------------------------------------------------------------------------------------------------------------------

const HURDLES := 4

## Schaf, Rücken bei y ≈ 0.95 · s, schaut nach +z
static func sheep(k: MeshKit, wool: Color, face := Color("6b5b7c"), shut := false) -> void:
	k.paint(wool, 0.05).push(Vector3(0, 0.62, -0.05)).sph(Vector3(0.40, 0.34, 0.52), 16, 11).pop()
	for i in 14:
		var y := 1.0 - 2.0 * (i + 0.5) / 14.0
		var a := i * 2.39996
		var q := sqrt(1.0 - y * y)
		k.paint(wool.lerp(W.PUFF2, 0.4 * (i % 2)), 0.05).push(Vector3(cos(a) * q * 0.36, 0.62 + y * 0.28, -0.05 + sin(a) * q * 0.48)).sph(Vector3(0.20, 0.18, 0.20), 9, 6).pop()
	for g: float in [-1.0, 1.0]:
		for z: float in [0.26, -0.36]:
			k.paint(face, 0.3).push(Vector3(g * 0.19, 0.0, z)).lathe([Vector2(0, 0), Vector2(0.075, 0), Vector2(0.065, 0.36), Vector2(0, 0.38)], 8).pop()
		k.paint(face, 0.3).push(Vector3(g * 0.29, 0.94, 0.52), Vector3(0, g * 24, -g * 26)).sph(Vector3(0.15, 0.055, 0.08), 9, 6).pop()
	egg(k, Vector3(0, 0.88, 0.62), Vector3(0.215, 0.23, 0.20), face, Vector3.ZERO, 0.3, 15)
	egg(k, Vector3(0, 0.78, 0.76), Vector3(0.135, 0.11, 0.10), face.lightened(0.30), Vector3.ZERO, 0.3, 11)
	for i in 5:
		k.paint(wool, 0.05).push(Vector3((i - 2) * 0.09, 1.07 + 0.045 * (1 if i % 2 else 0), 0.56)).ball(0.105, 8).pop()
	for g: float in [-1.0, 1.0]:
		if shut:
			k.paint(W.PUFF, 0.4).tube([Vector3(g * 0.10 - 0.05, 0.94, 0.80), Vector3(g * 0.10, 0.915, 0.815), Vector3(g * 0.10 + 0.05, 0.94, 0.80)], 0.013, 5)
		else:
			M.eye(k, Vector3(g * 0.095, 0.93, 0.795), 0.060)
		egg(k, Vector3(g * 0.15, 0.82, 0.775), Vector3(0.04, 0.026, 0.02), W.ROSE, Vector3(0, g * 30, 0), 0.2, 7)
	M.smile(k, Vector3(0, 0.755, 0.855), 0.05, 0.010, 0.02)


static func _lambs(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, M.SKY, M.PINK)
	floor_(k, 5, 5)
	k.push(Vector3(0, 0, -1.0))
	k.paint(W.MINT.lerp(W.PUFF, 0.25), 0.1).push(Vector3(0, 0.07, 0)).cyl(3.95, 0.09, 0.03, 44).pop()       # Traumwiese
	k.paint(W.PUFF2, 0.1).push(Vector3(0, 0.10, 0)).lathe([Vector2(2.35, 0), Vector2(3.65, 0), Vector2(3.65, 0.075), Vector2(2.35, 0.075), Vector2(2.35, 0)], 44).pop()
	for i in HURDLES:                                  # Gatter
		var a := TAU * i / HURDLES + 0.4
		k.push(Vector3(sin(a) * 3.0, 0.12, cos(a) * 3.0), Vector3(0, rad_to_deg(a), 0))
		for g: float in [-0.68, 0.68]:
			k.paint([W.ROSE, W.SKYB, W.BUTTER, W.LILA][i], 0.4).push(Vector3(0, 0, g)).lathe([Vector2(0.09, 0), Vector2(0.075, 0.74), Vector2(0, 0.78)], 9).pop()
			W.star(k, Vector3(0, 0.92, g), 0.16, W.GOLD, 90.0, 0.3)
		for y: float in [0.26, 0.56]:
			k.paint(W.PUFF, 0.4).push(Vector3(0, y, 0)).rbox(Vector3(0.07, 0.13, 1.40), 0.03, 1).pop()
		k.pop()
	for i in 14:
		var a := i * 2.4
		var rr := 3.85 if i % 2 else 2.15
		W.starflower(k, Vector3(cos(a) * rr, 0.12, sin(a) * rr), 0.34, [W.ROSE, W.BUTTER, W.SKYB][i % 3], a)
	# Bett in der Mitte: Hier zählt ein Stern die Schafe und schläft dabei ein
	W.cloud(k, Vector3(0, 0.08, 0), Vector3(3.6, 0.75, 3.3), 11, W.PUFF, 12)
	k.paint(W.PUFF, 0.2).push(Vector3(0, 0.66, -0.55), Vector3(-24, 0, 0)).rbox(Vector3(1.7, 0.36, 0.95), 0.17, 4).pop()
	k.paint(W.LILA, 0.15).push(Vector3(0, 0.62, 0.45), Vector3(6, 0, 0)).rbox(Vector3(1.75, 0.44, 1.45), 0.20, 4).pop()
	k.paint(W.PUFF, 0.15).push(Vector3(0, 0.84, -0.17), Vector3(6, 0, 0)).rbox(Vector3(1.78, 0.10, 0.34), 0.045, 2).pop()
	k.pop()
	o["lambs_base"] = k
	k = MeshKit.new()                                  # der Schlafstern, Mitte im Ursprung, Gesicht nach oben vorn
	W.star(k, Vector3(0, 0, 0), 0.72, W.GOLD.lightened(0.08), 0.0, 0.30)
	for g: float in [-1.0, 1.0]:
		k.paint(W.INK, 0.5).tube([Vector3(g * 0.17 - 0.07, 0.10, 0.235), Vector3(g * 0.17, 0.06, 0.245), Vector3(g * 0.17 + 0.07, 0.10, 0.235)], 0.018, 5)
		egg(k, Vector3(g * 0.29, -0.04, 0.225), Vector3(0.075, 0.05, 0.02), W.ROSE.darkened(0.05), Vector3.ZERO, 0.2, 8)
	egg(k, Vector3(0, -0.09, 0.235), Vector3(0.055, 0.045, 0.02), W.INK, Vector3.ZERO, 0.4, 9)
	k.push(Vector3(0, 0.52, 0.10), Vector3(0, 0, -14))
	k.paint(W.SKYB, 0.2).tube([Vector3(0, -0.10, 0), Vector3(0.05, 0.22, 0), Vector3(0.26, 0.36, 0), Vector3(0.48, 0.24, 0.04)], [0.26, 0.20, 0.12, 0.04], 12)
	k.paint(W.PUFF, 0.1).push(Vector3(0, -0.08, 0)).torus(0.25, 0.065, 16, 6).pop().push(Vector3(0.50, 0.19, 0.05)).ball(0.09, 8).pop()
	k.pop()
	o["lambs_star"] = k
	for i in 4:                                        # Schafe mit Doppelsattel
		k = MeshKit.new()
		var c: Color = [W.PUFF, W.ROSE.lerp(W.PUFF, 0.45), W.SKYB.lerp(W.PUFF, 0.45), W.BUTTER.lerp(W.PUFF, 0.45)][i]
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 1.22)
		sheep(k, c, [Color("6b5b7c"), Color("7a5f78"), Color("5f6a8c"), Color("80695f")][i])
		k.pop()
		var sc: Color = [W.ROSE, W.LILA, W.BUTTER, W.SKYB][i]
		k.paint(sc, 0.3).push(Vector3(0, 1.17, -0.10)).rbox(Vector3(0.86, 0.13, 0.50), 0.055, 2).pop().push(Vector3(0, 1.48, -0.38), Vector3(-9, 0, 0)).rbox(Vector3(0.88, 0.58, 0.12), 0.055, 2).pop()
		k.paint(sc, 0.2).push(Vector3(0, 0.88, -0.08)).sph(Vector3(0.56, 0.36, 0.26), 18, 9).pop()
		k.paint(W.GOLD, 0.8).tube([Vector3(-0.42, 1.20, 0.12), Vector3(-0.38, 1.47, 0.20), Vector3(0.38, 1.47, 0.20), Vector3(0.42, 1.20, 0.12)], 0.030, 6)
		k.push(Vector3(0, 0.76, 0.74), Vector3(30, 0, 0)).torus(0.20, 0.035, 16, 5).pop().push(Vector3(0, 0.60, 0.90)).ball(0.075, 9).pop()
		o["lambs_sheep%d" % i] = k


# --- Luftschiffschaukel --------------------------------------------------------------------------------------------------------------------

const PIVOT := Vector3(0, 6.05, -1.1)

static func _airship(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 4, M.CORAL, M.SKY)
	floor_(k, 5, 4)
	for z: float in [-1.55, 1.40]:                     # zwei Böcke aus Zuckerstangen
		for g: float in [-1.0, 1.0]:
			var a := Vector3(g * 2.05, 0.1, PIVOT.z + z)
			var b := PIVOT + Vector3(0, 0, z)
			k.paint(W.PUFF, 0.5).rod(a, b, 0.14, 10)
			for q in 7:
				var p := a.lerp(b, (q + 0.6) / 7.6)
				k.push(p, Vector3(0, 0, rad_to_deg(atan2(-(b - a).x, (b - a).y)))).paint([W.ROSE, W.SKYB][int(z > 0)], 0.5).torus(0.135, 0.05, 11, 6).pop()
			W.cloud(k, Vector3(a.x, 0.0, a.z), Vector3(1.4, 0.7, 1.2), 6, W.PUFF, 10)
		W.star(k, PIVOT + Vector3(0, 0.0, z + (0.12 if z > 0 else -0.22)), 0.46, W.GOLD, 0.0 if z > 0 else 180.0, 0.5, z > 0)
	k.paint(W.GOLD, 0.7).rod(PIVOT + Vector3(0, 0, -1.55), PIVOT + Vector3(0, 0, 1.40), 0.10, 10)
	W.cloud(k, PIVOT + Vector3(0, 0.12, -0.08), Vector3(3.4, 0.95, 3.0), 10, W.PUFF, 12)
	for g: float in [-1.0, 1.0]:
		W.cloud(k, Vector3(g * 3.9, 0.03, -3.7), Vector3(1.6, 0.9, 1.3), 7, W.PUFF, 10)
	o["airship_base"] = k
	k = MeshKit.new()                                  # Luftschiff, hängt im Ursprung, Fahrt nach ±x; Bänke etwa 4.6 tiefer
	for i in 12:                                       # gestreifter Ballon
		var a0 := TAU * i / 12.0
		var first := k.v.size()
		k.paint([W.ROSE, W.PUFF, W.SKYB, W.PUFF][i % 4], 0.45)
		for u in 17:
			var t := u / 16.0
			var x := lerpf(-2.35, 2.35, t)
			var r := 0.98 * pow(sin(t * PI), 0.62)
			for e in 4:
				var a := a0 + TAU / 12.0 * e / 3.0
				k._vert(Vector3(x, -1.85 + sin(a) * r, cos(a) * r), Vector3((t - 0.5) * 1.6, sin(a), cos(a)).normalized())
		k._grid(first, 4, 17)
	for g: float in [-1.0, 1.0]:
		k.paint(W.GOLD, 0.8).push(Vector3(g * 2.33, -1.85, 0), Vector3(0, 0, -g * 90)).lathe([Vector2(0.24, -0.08), Vector2(0.16, 0.08), Vector2(0, 0.22)], 12).pop()
		k.rod(Vector3(g * 0.8, -0.95, 0), Vector3(0, 0, 0), 0.055, 7)
		for z: float in [-0.52, 0.52]:
			for x: float in [-1.0, 0.0, 1.0]:
				if g > 0:
					k.paint(W.GOLD, 0.7).rod(Vector3(x, -2.62 - 0.10 * absf(x), z * 1.0), Vector3(x, -4.35, z * 1.45), 0.020, 5)
		k.paint(W.LILA, 0.4).push(Vector3(g * 1.95, -1.20, 0), Vector3(0, 0, g * 12)).rbox(Vector3(0.62, 0.95, 0.07), 0.03, 1).pop()
	W.star(k, Vector3(0, -1.85, 0.98), 0.46, W.GOLD, 0.0, 0.4, true)
	for g: float in [-1.0, 1.0]:                       # Sternlaterne am Bug
		k.paint(W.GOLD, 0.7).push(Vector3(g * 2.42, -4.02, 0)).sph(Vector3(0.15, 0.36, 0.30), 12, 8).pop()
		k.rod(Vector3(g * 2.42, -3.90, 0), Vector3(g * 2.52, -3.52, 0), 0.03, 6)
		W.star(k, Vector3(g * 2.55, -3.36, 0), 0.20, W.GOLD, 90.0 * g, 0.7)
	# Rumpf
	var first := k.v.size()
	k.paint(W.LILA, 0.4)
	for u in 25:
		var t := u / 24.0
		var x := lerpf(-2.45, 2.45, t)
		var w := 0.80 * pow(sin(clampf(t, 0.02, 0.98) * PI), 0.42)
		var lift := 0.55 * pow(absf(t - 0.5) * 2.0, 3.0)
		for e in 7:
			var a := PI + PI * e / 6.0
			k._vert(Vector3(x, -4.35 + lift + sin(a) * 0.72, -cos(a) * w), Vector3((t - 0.5) * 0.8, sin(a), -cos(a)).normalized())
	k._grid(first, 7, 25)
	k.paint(W.PUFF, 0.3).push(Vector3(0, -4.45, 0)).rbox(Vector3(3.3, 0.10, 1.10), 0.04, 1).pop()
	for z: float in [-1.0, 1.0]:
		var rim := []
		for u in 25:
			var t := u / 24.0
			rim.push_back(Vector3(lerpf(-2.45, 2.45, t), -4.33 + 0.55 * pow(absf(t - 0.5) * 2.0, 3.0), z * 0.80 * pow(sin(clampf(t, 0.02, 0.98) * PI), 0.42)))
		k.paint(W.GOLD, 0.7).tube(rim, 0.055, 7)
		for i in 5:
			W.star(k, Vector3(-1.3 + i * 0.65, -4.66, z * 0.66 - 0.04), 0.12, W.BUTTER, 0.0 if z > 0 else 180.0, 0.4)
	for i in 4:                                        # vier Bänke, zwei schauen nach rechts, zwei nach links
		var x: float = [-1.48, -0.52, 0.52, 1.48][i]
		var f := -1.0 if i < 2 else 1.0                # Blick nach außen
		k.push(Vector3(x, -4.12, 0), Vector3(0, 90.0 * f, 0))
		k.paint([W.ROSE, W.SKYB, W.SKYB, W.ROSE][i], 0.3).rbox(Vector3(1.10, 0.13, 0.46), 0.055, 2).push(Vector3(0, 0.32, -0.26), Vector3(-8, 0, 0)).rbox(Vector3(1.12, 0.58, 0.11), 0.05, 2).pop()
		k.paint(W.PUFF2, 0.2).push(Vector3(0, -0.17, 0)).rbox(Vector3(0.95, 0.26, 0.34), 0.05, 1).pop()
		k.paint(W.GOLD, 0.8).rod(Vector3(-0.52, 0.34, 0.33), Vector3(0.52, 0.34, 0.33), 0.03, 6)
		k.pop()
	o["airship_hull"] = k
	k = MeshKit.new()                                  # Propeller, dreht um x
	for i in 3:
		k.push(Vector3.ZERO, Vector3(120 * i, 0, 0)).paint([W.ROSE, W.BUTTER, W.SKYB][i], 0.5).push(Vector3(0, 0.34, 0), Vector3(0, 24, 0)).sph(Vector3(0.05, 0.32, 0.13), 10, 7).pop().pop()
	k.paint(W.GOLD, 0.8).ball(0.12, 10)
	o["airship_prop"] = k


# --- Windradflug ---------------------------------------------------------------------------------------------------------------------------

static func _windmill(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, M.SUN, M.SKY)
	floor_(k, 5, 5)
	k.push(Vector3(0, 0, -1.0))
	k.paint(W.SKYB.lerp(W.PUFF, 0.5), 0.2).push(Vector3(0, 0.08, 0)).cyl(3.7, 0.08, 0.03, 40).pop()
	W.cloud(k, Vector3(0, 0.05, 0), Vector3(3.6, 0.9, 3.6), 11, W.PUFF, 12)
	k.paint(W.PUFF, 0.4).push(Vector3(0, 0.3, 0)).lathe([Vector2(0.62, 0), Vector2(0.46, 0.35), Vector2(0.42, 1.55), Vector2(0.52, 1.7), Vector2(0, 1.72)], 18).pop()
	for i in 12:
		var a := TAU * i / 12.0
		W.star(k, Vector3(cos(a) * 3.35, 0.17, sin(a) * 3.35), 0.16, W.BOW[i % 6], -rad_to_deg(a), 0.2)
	k.pop()
	for g: float in [-1.0, 1.0]:                       # kleine Windräder am Rand
		for z: float in [-5.0, 1.9]:
			var p := Vector3(g * 4.3, 0.05, z)
			k.paint(W.PUFF, 0.5).push(p).cyl(0.045, 1.7, 0.01, 7).pop()
			W.cloud(k, p, Vector3(0.9, 0.4, 0.8), 6, W.PUFF, 8)
			k.push(p + Vector3(0, 1.7, 0.08))
			sails(k, 0.52, 6)
			k.pop()
	o["windmill_base"] = k
	k = MeshKit.new()                                  # Mast, fährt aus
	k.paint(W.LILA, 0.4).push(Vector3(0, -2.6, 0)).cyl(0.34, 2.6, 0.03, 16).pop()
	for i in 5:
		k.paint([W.GOLD, W.PUFF][i % 2], 0.6).push(Vector3(0, -2.3 + i * 0.5, 0)).torus(0.35, 0.05, 18, 6).pop()
	k.paint(W.GOLD, 0.8).ball(0.42, 16)
	o["windmill_mast"] = k
	k = MeshKit.new()                                  # Scheibe mit acht Armen, Mitte im Ursprung
	for i in 8:
		var a := TAU * i / 8.0
		var e := Vector3(sin(a), 0, cos(a))
		k.paint(W.BOW[i % 6], 0.5).tube([e * 0.5 + Vector3(0, 0.05, 0), e * 1.7 + Vector3(0, 0.22, 0), e * 3.05 + Vector3(0, 0.02, 0)], [0.13, 0.10, 0.075], 9)
		k.paint(W.GOLD, 0.8).push(e * 3.05 + Vector3(0, 0.02, 0)).ball(0.13, 9).pop()
	k.paint(W.PUFF, 0.4).push(Vector3(0, 0.10, 0)).lathe([Vector2(0, -0.12), Vector2(0.72, -0.06), Vector2(0.80, 0.08), Vector2(0.55, 0.24), Vector2(0, 0.30)], 22).pop()
	o["windmill_disc"] = k
	k = MeshKit.new()                                  # großes Windrad obendrauf, liegt in der Scheibenebene
	k.push(Vector3(0, 0.0, 0), Vector3(-90, 0, 0))
	sails(k, 2.15, 8)
	k.pop()
	o["windmill_sails"] = k
	for i in 4:                                        # Papierflieger, Flug nach +z
		k = MeshKit.new()
		var c: Color = [W.ROSE, W.SKYB, W.BUTTER, W.MINT][i]
		for g: float in [-1.0, 1.0]:
			_tri(k, Vector3(0, 0.12, 1.45), Vector3(g * 1.02, 0.30, -0.95), Vector3(g * 0.10, 0.10, -0.95), W.PUFF.lerp(c, 0.30))
			_tri(k, Vector3(0, 0.12, 1.45), Vector3(g * 0.10, 0.10, -0.95), Vector3(0, -0.32, -0.85), c)
			k.paint(c, 0.5).tube([Vector3(0, 0.13, 1.42), Vector3(g * 1.02, 0.31, -0.95)], 0.032, 5)
			k.push(Vector3(g * 0.58, 0.27, -0.55), Vector3(-90, 0, 0))
			W.star(k, Vector3.ZERO, 0.17, c, 0.0, 0.2)
			k.pop()
		k.paint(c, 0.3).push(Vector3(0, 0.24, -0.20)).rbox(Vector3(0.86, 0.16, 0.50), 0.06, 2).pop().push(Vector3(0, 0.56, -0.50), Vector3(-9, 0, 0)).rbox(Vector3(0.88, 0.58, 0.12), 0.055, 2).pop()
		k.paint(W.GOLD, 0.8).tube([Vector3(-0.42, 0.28, 0.04), Vector3(-0.38, 0.56, 0.12), Vector3(0.38, 0.56, 0.12), Vector3(0.42, 0.28, 0.04)], 0.030, 6)
		o["windmill_plane%d" % i] = k


## Flaches Dreieck, von beiden Seiten sichtbar
static func _tri(k: MeshKit, a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	k.paint(col, 0.35)
	for s: float in [1.0, -1.0]:
		var i := k.v.size()
		for p: Vector3 in [a, b, c]:
			k._vert(p + n * 0.012 * s, n * s)
		k._vert(c + n * 0.012 * s, n * s)
		k._grid(i, 2, 2)


## Windradflügel in der xy-Ebene, schaut nach +z
static func sails(k: MeshKit, r: float, n: int) -> void:
	for i in n:
		k.push(Vector3.ZERO, Vector3(0, 0, 360.0 * i / n))
		k.paint(W.BOW[i % 6], 0.45).push(Vector3(r * 0.14, r * 0.52, r * 0.035), Vector3(0, 26, -14)).sph(Vector3(r * 0.23, r * 0.50, r * 0.030), 11, 7).pop()
		k.paint(W.BOW[i % 6].lerp(W.PUFF, 0.5), 0.45).push(Vector3(r * 0.05, r * 0.40, r * 0.09), Vector3(0, -18, -4)).sph(Vector3(r * 0.10, r * 0.34, r * 0.025), 9, 6).pop()
		k.pop()
	k.paint(W.GOLD, 0.8, 0.2).push(Vector3(0, 0, r * 0.10)).sph(Vector3(r * 0.13, r * 0.13, r * 0.09), 12, 8).pop()


# --- Super und Mega -----------------------------------------------------------------------------------------------------------------------

static func _more(o: Dictionary) -> void:
	var k := G._new(o, "storm_2")
	for i in 4:
		bolt(k, Vector3([-6.5, -2.2, 2.2, 6.5][i], 1.5, [-6.2, -6.4, -6.4, -6.2][i]), 1.15, W.GOLD, Vector3(0, 0, [-8, 6, -6, 8][i]))
		W.cloud(k, Vector3([-6.5, -2.2, 2.2, 6.5][i], 0, [-6.2, -6.4, -6.4, -6.2][i]), Vector3(1.4, 0.6, 1.0), 6, GREY2.lightened(0.3), 9)
	k = G._new(o, "storm_3")                           # der Donnergott: eine Riesenwolke mit Krone
	thunder(k, Vector3(-0.4, 7.7, -3.6), 1.9)
	k.paint(W.GOLD, 0.85, 0.2).push(Vector3(-0.4, 8.75, -3.6)).lathe([Vector2(0.72, 0), Vector2(0.80, 0.38), Vector2(0.70, 0.38), Vector2(0.62, 0.0)], 18).pop()
	for i in 6:
		var a := TAU * i / 6.0
		bolt(k, Vector3(-0.4 + cos(a) * 0.76, 9.32, -3.6 + sin(a) * 0.76), 0.26, W.GOLD, Vector3(0, 90 - rad_to_deg(a), 180))

	k = G._new(o, "drake_2")
	for i in 3:                                        # Drachenkinder schauen zu
		k.push(Vector3([-4.4, 4.5, 0.0][i], 0.15, [-1.6, -1.9, 1.4][i]), Vector3(0, [40, -40, 0][i], 0), Vector3.ONE * 0.72)
		dragonet(k, [W.ROSE, W.SKYB, W.BUTTER][i])
		k.pop()
	k = G._new(o, "drake_3")
	W.rainbow(k, Vector3(0, 4.2, -5.9), 4.6, 0.95, 0.12, 28, true)
	for i in 5:
		W.star(k, Vector3(-3.4 + i * 1.7, 9.0 + 0.5 * sin(i * 0.8), -5.8), 0.38, W.GOLD, 0.0, 0.8, i % 2 == 0)

	k = G._new(o, "unicorns_2")
	for i in 5:
		var a := PI + PI * i / 4.0
		var p := Vector3(cos(a) * 4.45, 0.05, -1.0 + sin(a) * 4.1)
		W.cane(k, p, 2.5, 0.09, W.BOW[i], 9)
		W.star(k, p + Vector3(0, 2.95, 0), 0.34, W.GOLD, 0.0, 0.6, true)
		if i > 0:
			var b := PI + PI * (i - 1) / 4.0
			W.beads(k, Vector3(cos(b) * 4.45, 2.6, -1.0 + sin(b) * 4.1), p + Vector3(0, 2.55, 0), 0.5, 18, W.ROSE, 0.07)
	k = G._new(o, "unicorns_3")                         # großer Regenbogen über dem Turm
	W.rainbow(k, Vector3(0, 3.4, -1.0), 4.2, 0.80, 0.10, 28, true)

	k = G._new(o, "moonlift_2")
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 4.3, 0.1, -0.5), Vector3(0, -g * 26, 0), Vector3.ONE * 1.1)
		sheep(k, [W.PUFF, W.ROSE.lerp(W.PUFF, 0.4)][int(g > 0)], Color("6b5b7c"), true)
		k.pop()
	k = G._new(o, "moonlift_3")
	for i in 13:                                       # Sternenhimmel über dem Regenbogen
		var a := lerpf(0.15, PI - 0.15, i / 12.0)
		W.star(k, Vector3(-cos(a) * 4.1, 6.3 + sin(a) * 3.8 + 0.25 * (i % 2), -1.6), 0.24 + 0.10 * (i % 3), [W.GOLD, W.ROSE, W.SKYB][i % 3], 0.0, 0.9, i % 3 == 0)

	k = G._new(o, "lambs_2")
	for i in 3:
		k.push(Vector3([-4.3, 4.3, 4.4][i], 0.1, [-5.2, -5.2, 2.2][i]), Vector3(0, [30, -30, 200][i], 0), Vector3.ONE * 0.85)
		sheep(k, W.PUFF, Color("6b5b7c"), i == 1)
		k.pop()
	k = G._new(o, "lambs_3")                           # Mond und Sterne über dem Bett
	W.moon(k, Vector3(0.25, 5.6, -1.0), 1.25, W.BUTTER, 0.0, true, 0.4)
	k.paint(W.GOLD, 0.7)
	for i in 6:
		var a := TAU * i / 6.0
		W.star(k, Vector3(cos(a) * 2.7, 4.7 + 0.3 * (i % 2), -1.0 + sin(a) * 2.7), 0.26, [W.GOLD, W.ROSE][i % 2], 90.0 - rad_to_deg(a), 0.7)
	for g: float in [-1.0, 1.0]:
		W.cloud(k, Vector3(g * 1.3, 4.35, -1.1), Vector3(1.6, 0.6, 1.0), 7, W.PUFF, 10)

	k = G._new(o, "airship_2")
	for g: float in [-1.0, 1.0]:                       # kleine Ballons
		for i in 2:
			var p := Vector3(g * (4.1 + 0.2 * i), 2.6 + i * 1.2, -4.2 + i * 1.0)
			egg(k, p, Vector3(0.42, 0.50, 0.42), W.BOW[int(g > 0) * 3 + i], Vector3.ZERO, 0.5, 15)
			k.paint(W.GOLD, 0.6).rod(p - Vector3(0, 0.45, 0), p - Vector3(0, 0.85, 0), 0.02, 4).push(p - Vector3(0, 0.98, 0)).rbox(Vector3(0.26, 0.20, 0.26), 0.05, 1).pop()
	k = G._new(o, "airship_3")
	W.rainbow(k, PIVOT + Vector3(0, 0.35, -1.9), 3.6, 0.85, 0.10, 28, true)

	k = G._new(o, "windmill_2")
	for i in 5:
		var a := PI + PI * i / 4.0
		var p := Vector3(cos(a) * 4.5, 0.05, -1.0 + sin(a) * 4.1)
		k.paint(W.PUFF, 0.5).push(p).cyl(0.06, 2.8, 0.01, 8).pop()
		k.push(p + Vector3(0, 2.8, 0.1))
		sails(k, 0.80, 6)
		k.pop()
	k = G._new(o, "windmill_3")
	for i in 20:
		var a := TAU * i / 20.0
		W.star(k, Vector3(cos(a) * 4.0, 6.0 + 0.3 * sin(i * 1.9), -1.0 + sin(a) * 4.0), 0.20 + 0.07 * (i % 3), W.BOW[i % 6], 90.0 - rad_to_deg(a), 0.7)


## Drachenkind, sitzt, etwa 1.7 hoch
static func dragonet(k: MeshKit, c: Color) -> void:
	var pale := Color("fdf0c4")
	egg(k, Vector3(0, 0.50, 0), Vector3(0.44, 0.50, 0.40), c, Vector3.ZERO, 0.4, 18)
	egg(k, Vector3(0, 0.46, 0.12), Vector3(0.33, 0.40, 0.32), pale, Vector3.ZERO, 0.4, 15)
	egg(k, Vector3(0, 1.22, 0.06), Vector3(0.44, 0.38, 0.38), c, Vector3.ZERO, 0.4, 19)
	egg(k, Vector3(0, 1.08, 0.34), Vector3(0.28, 0.20, 0.20), c.lightened(0.16), Vector3.ZERO, 0.4, 14)
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.18, 1.32, 0.38), 0.115)
		egg(k, Vector3(g * 0.08, 1.16, 0.53), Vector3(0.03, 0.022, 0.02), c.darkened(0.4), Vector3.ZERO, 0.4, 6)
		egg(k, Vector3(g * 0.32, 1.10, 0.34), Vector3(0.07, 0.045, 0.04), W.ROSE.darkened(0.06), Vector3(0, g * 40, 0), 0.2, 8)
		k.paint(W.GOLD, 0.6).push(Vector3(g * 0.18, 1.55, -0.02), Vector3(-10, 0, -g * 14)).lathe([Vector2(0.07, 0), Vector2(0, 0.24)], 7).pop()
		egg(k, Vector3(g * 0.26, 0.08, 0.26), Vector3(0.16, 0.10, 0.24), c.darkened(0.05), Vector3(0, g * 18, 0), 0.4, 11)
		k.paint(c, 0.4).tube([Vector3(g * 0.34, 0.72, 0.10), Vector3(g * 0.50, 0.62, 0.28), Vector3(g * 0.42, 0.62, 0.42)], [0.11, 0.09, 0.07], 8)
		for i in 3:
			k.paint(W.BUTTER, 0.3).push(Vector3(g * (0.48 + 0.04 * (2 - i)), 0.86 - i * 0.12, -0.22), Vector3(0, g * 20, g * (34 - i * 26))).sph(Vector3(0.30 - i * 0.04, 0.10, 0.03), 9, 5).pop()
	M.smile(k, Vector3(0, 1.03, 0.53), 0.10, 0.016, 0.03)
	_spines(k, [Vector3(0, 1.62, -0.10), Vector3(0, 1.42, -0.34), Vector3(0, 0.86, -0.40)])
	k.paint(c, 0.4).tube([Vector3(0, 0.22, -0.30), Vector3(0.18, 0.14, -0.66), Vector3(0.48, 0.20, -0.80)], [0.22, 0.13, 0.05], 9)
