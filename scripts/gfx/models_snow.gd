class_name ModelsSnow
extends RefCounted
## Eigene Bahnen der Frostnasen-Insel: Husky-Rennen, Eisangler, Schlittschuhreigen, Eisbärschaukel, Schneemannturm, Skilift,
## Nordlichtflieger. Das Iglu mit seinen Zimmern steht in models_snow2.gd.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const W := preload("res://scripts/gfx/dress_snow.gd")
const SNOW := W.SNOW
const ICE := W.ICE
const ICE2 := W.ICE2
const CRAN := W.CRAN
const PINE := W.PINE
const SKYE := W.SKYE
const NOSE := Color("353046")
const LAKE := Color("5aa9d6")


static func add(o: Dictionary) -> void:
	_husky(o)
	_angler(o)
	_skate(o)
	_polar(o)
	_tower(o)
	_lift(o)
	_aurora(o)
	_more(o)


static func egg(k: MeshKit, p: Vector3, r: Vector3, c: Color, rot := Vector3.ZERO, gloss := 0.62, seg := 16) -> void:
	k.paint(c, gloss).push(p, rot).sph(r, seg, maxi(5, seg * 2 / 3)).pop()


static func floor_(k: MeshKit, w: float, d: float) -> void:
	k.paint(SNOW, 0.12).push(Vector3(0, 0.04, -1.0)).rbox(Vector3(w * 2.0 - 0.12, 0.1, d * 2.0 - 2.1), 0.05, 1).pop()


static func drift(k: MeshKit, p: Vector3, r: Vector3) -> void:
	k.paint(SNOW, 0.1).push(p).sph(r, 14, 7).pop()


# --- Husky-Rennen ----------------------------------------------------------------------------------------------------

static func husky(k: MeshKit, c: Color, collar: Color, run := true) -> void:
	egg(k, Vector3(0, 0.46, -0.02), Vector3(0.17, 0.18, 0.34), c, Vector3.ZERO, 0.62, 14)
	egg(k, Vector3(0, 0.41, 0.10), Vector3(0.145, 0.16, 0.25), SNOW, Vector3.ZERO, 0.62, 12)
	k.paint(c, 0.62).tube([Vector3(0, 0.54, 0.22), Vector3(0, 0.66, 0.34)], [0.14, 0.13], 9)
	egg(k, Vector3(0, 0.76, 0.40), Vector3(0.175, 0.155, 0.165), c, Vector3.ZERO, 0.62, 14)
	egg(k, Vector3(0, 0.72, 0.53), Vector3(0.095, 0.075, 0.13), SNOW, Vector3.ZERO, 0.62, 11)
	for g: float in [-1.0, 1.0]:
		egg(k, Vector3(g * 0.085, 0.74, 0.48), Vector3(0.085, 0.085, 0.07), SNOW, Vector3.ZERO, 0.62, 9)
		egg(k, Vector3(g * 0.075, 0.825, 0.53), Vector3(0.028, 0.036, 0.02), Color("2b4a78"), Vector3.ZERO, 0.9, 9)
		k.paint(Color.WHITE, 0.9, 0.4).push(Vector3(g * 0.075 + 0.01, 0.838, 0.548)).ball(0.009, 5).pop()
		k.paint(c, 0.62).push(Vector3(g * 0.105, 0.88, 0.37), Vector3(-8, 0, -g * 14)).lathe([Vector2(0.065, 0), Vector2(0.045, 0.09), Vector2(0, 0.17)], 7).pop()
		k.paint(Color("f3b7b7"), 0.3).push(Vector3(g * 0.105, 0.89, 0.40), Vector3(-8, 0, -g * 14)).lathe([Vector2(0.035, 0), Vector2(0, 0.11)], 5).pop()
		var a := 0.20 if run else 0.0
		k.paint(SNOW, 0.62).tube([Vector3(g * 0.10, 0.38, 0.20), Vector3(g * 0.10, 0.20, 0.26 + a * (0.6 + g * 0.4)), Vector3(g * 0.10, 0.05, 0.22 + a * (1.0 + g * 0.6))], [0.065, 0.05, 0.045], 7)
		k.tube([Vector3(g * 0.10, 0.38, -0.24), Vector3(g * 0.10, 0.22, -0.32 - a * (0.6 - g * 0.4)), Vector3(g * 0.10, 0.05, -0.28 - a * (1.0 - g * 0.6))], [0.075, 0.05, 0.045], 7)
	egg(k, Vector3(0, 0.755, 0.655), Vector3(0.032, 0.025, 0.022), NOSE, Vector3.ZERO, 0.9, 8)
	k.paint(Color("f0828f"), 0.5).push(Vector3(0.012, 0.655, 0.62), Vector3(30, 0, 0)).sph(Vector3(0.028, 0.012, 0.05), 7, 4).pop()
	k.paint(c, 0.62).tube([Vector3(0, 0.56, -0.32), Vector3(0, 0.78, -0.42), Vector3(0, 0.84, -0.26), Vector3(0, 0.72, -0.20)], [0.06, 0.085, 0.075, 0.03], 8)
	k.paint(collar, 0.2).push(Vector3(0, 0.605, 0.285), Vector3(48, 0, 0)).torus(0.135, 0.032, 14, 6).pop()
	k.push(Vector3(0, 0.47, 0.02)).torus(0.01, 0.01, 4, 3).pop()


static func _husky(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 7, 5, SKYE, CRAN)
	floor_(k, 7, 5)
	var back := RidePath.lay(o, "husky", k, func(k: MeshKit, r: RidePath) -> void:
		r.ribbon(k.paint(SNOW, 0.12), [Vector2(-1.75, -1.35), Vector2(-1.02, 0.20), Vector2(-0.84, 0.26), Vector2(-0.70, 0.20), Vector2(-0.62, 0.0)])
		r.ribbon(k, [Vector2(0.62, 0.0), Vector2(0.70, 0.20), Vector2(0.84, 0.26), Vector2(1.02, 0.20), Vector2(1.75, -1.35)])
		r.ribbon(k.paint(ICE2, 0.88), [Vector2(-0.64, 0.01), Vector2(0.64, 0.01)])
		for g: float in [-1.0, 1.0]:                       # Kufenspuren
			r.ribbon(k.paint(ICE.lerp(SKYE, 0.2), 0.88), [Vector2(g * 0.30 - 0.035, 0.022), Vector2(g * 0.30 + 0.035, 0.022)])
		var st := RidePath.of("husky").length / 26.0
		for i in r.marks(st):                              # rot-weiße Pfosten am Rand
			var t := r.at(i * st)
			var side := Vector3(t.basis.x.x, 0, t.basis.x.z).normalized()
			var g := 1.0 if i % 2 else -1.0
			for q in 3:
				k.paint([CRAN, SNOW, CRAN][q], 0.62).push(t.origin + side * g * 0.88 + Vector3(0, 0.20 + q * 0.13, 0)).cyl(0.035, 0.13, 0.0, 6).pop(), Callable(), RidePath.of("husky").length / 26.0 * 4.0)
	# Zielbogen
	var s := RidePath.of("husky").at(4.0)
	k.push(s.origin, Vector3(0, rad_to_deg(atan2(s.basis.z.x, s.basis.z.z)), 0))
	for g: float in [-1.0, 1.0]:
		for q in 6:
			k.paint([CRAN, SNOW][q % 2], 0.62).push(Vector3(g * 1.12, -0.3 + q * 0.5, 0)).cyl(0.11, 0.5, 0.01, 10).pop()
		k.paint(F.GOLD, 0.8).push(Vector3(g * 1.12, 2.82, 0)).ball(0.17, 10).pop()
	k.paint(F.CREAM, 0.62).push(Vector3(0, 2.40, 0)).rbox(Vector3(2.35, 0.56, 0.08), 0.03, 1).pop()
	for x in 11:
		for y in 3:
			if (x + y) % 2 == 0:
				k.paint(NOSE, 0.62)
				for z: float in [0.045, -0.045]:
					k.push(Vector3(-1.05 + x * 0.21, 2.21 + y * 0.18, z), Vector3(0, 0 if z > 0 else 180, 0))
					F._slat(k, Vector3.ZERO, Vector3(0.21, 0.18, 0.02))
					k.pop()
	W.pillow(k, Vector3(0, 2.67, 0), Vector3(2.45, 0.15, 0.26))
	k.pop()
	# Hundehütten und Zuschauer in der Mitte
	k.push(Vector3(2.7, 0.08, -0.9), Vector3(0, -24, 0))
	for i in 2:
		k.push(Vector3(i * 1.15 - 0.5, 0, 0))
		W.logs(k, Vector3(0, 0, 0), Vector3(0.78, 0.55, 0.78), 4)
		for g: float in [-1.0, 1.0]:
			k.paint([CRAN, SKYE][i], 0.2).push(Vector3(g * 0.25, 0.74, 0), Vector3(0, 0, -g * 42)).rbox(Vector3(0.72, 0.07, 1.0), 0.02, 1).pop()
			k.paint(SNOW, 0.12).push(Vector3(g * 0.26, 0.81, 0), Vector3(0, 0, -g * 42)).rbox(Vector3(0.74, 0.12, 1.04), 0.055, 2).pop()
		k.paint(W.DEEP.darkened(0.3), 0.1).push(Vector3(0, 0.0, 0.40)).prism(W._arch(0.21, 0.46), 0.05).pop()
		k.pop()
	k.pop()
	k.push(Vector3(1.5, 0.08, 0.35), Vector3(0, 30, 0), Vector3.ONE * 0.95)
	husky(k, Color("6f7f9c"), F.HONEY, false)
	k.pop()
	snowman(k, Vector3(-3.4, 0.08, 0.1), 0.62, 0.0, SKYE)
	for e: Array in [[-2.2, -3.6, 1.0], [-1.6, 0.35, 0.75], [3.2, -2.3, 0.85], [6.4, 1.6, 0.8], [-6.4, -4.2, 1.05], [-0.6, -4.5, 0.7]]:
		W.fir(back if RidePath.lane("husky", e[0], e[1]) else k, Vector3(e[0], 0.05, e[1]), e[2])
	o["husky_base"] = k
	for i in 3:                                        # Schlitten
		k = MeshKit.new()
		var c: Color = [CRAN, SKYE, PINE][i]
		for g: float in [-1.0, 1.0]:
			k.paint(W.LOG, 0.65).tube([Vector3(g * 0.32, 0.05, -1.05), Vector3(g * 0.32, 0.04, 0.45), Vector3(g * 0.31, 0.14, 0.78), Vector3(g * 0.28, 0.42, 0.86), Vector3(g * 0.26, 0.56, 0.70)], 0.045, 7)
			for z: float in [-0.75, -0.15, 0.40]:
				k.rod(Vector3(g * 0.32, 0.05, z), Vector3(g * 0.33, 0.26, z), 0.035, 6)
		k.paint(c, 0.65).push(Vector3(0, 0.30, -0.22)).rbox(Vector3(0.84, 0.10, 1.56), 0.045, 2).pop()
		for g: float in [-1.0, 1.0]:
			k.push(Vector3(g * 0.42, 0.44, -0.26)).rbox(Vector3(0.08, 0.26, 1.40), 0.035, 2).pop()
			W.flake(k, Vector3(g * 0.468, 0.44, -0.25), 0.105, SNOW, g * 90.0)
		for z: float in [-0.92, -0.32]:
			k.paint(c.lightened(0.12), 0.65).push(Vector3(0, 0.66, z), Vector3(-8, 0, 0)).rbox(Vector3(0.78, 0.60, 0.11), 0.05, 2).pop()
			k.paint(F.CREAM, 0.65).push(Vector3(0, 0.38, z + 0.30)).rbox(Vector3(0.74, 0.09, 0.42), 0.04, 2).pop()
		k.paint(F.GOLD, 0.8).tube([Vector3(-0.36, 0.42, 0.44), Vector3(-0.34, 0.66, 0.46), Vector3(0.34, 0.66, 0.46), Vector3(0.36, 0.42, 0.44)], 0.026, 6)
		k.paint(c.darkened(0.2), 0.4).rod(Vector3(-0.22, 0.30, 0.80), Vector3(-0.24, 0.44, 1.52), 0.014, 4).rod(Vector3(0.22, 0.30, 0.80), Vector3(0.24, 0.44, 1.52), 0.014, 4)
		o["husky_sled%d" % i] = k
	for i in 3:
		k = MeshKit.new()
		husky(k, [Color("6f7f9c"), Color("a9774f"), Color("4a5068")][i], [CRAN, F.HONEY, PINE][i])
		o["husky_dog%d" % i] = k


## Schneemann, Höhe etwa 2.4 · s
static func snowman(k: MeshKit, p: Vector3, s: float, yaw: float, scarf := CRAN, hat := true) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	egg(k, Vector3(0, 0.52, 0), Vector3(0.68, 0.60, 0.66), SNOW, Vector3.ZERO, 0.12, 18)
	egg(k, Vector3(0, 1.24, 0), Vector3(0.50, 0.46, 0.48), SNOW, Vector3.ZERO, 0.12, 16)
	egg(k, Vector3(0, 1.84, 0), Vector3(0.38, 0.36, 0.36), SNOW, Vector3.ZERO, 0.12, 16)
	k.paint(NOSE, 0.62)
	for i in 3:
		k.push(Vector3(0, 0.98 + i * 0.20, [0.50, 0.50, 0.44][i])).ball(0.05, 7).pop()
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.13, 1.92, 0.325)).ball(0.045, 8).pop()
		k.paint(W.LOG2, 0.2).tube([Vector3(g * 0.44, 1.30, 0), Vector3(g * 0.80, 1.55, 0.06), Vector3(g * 1.02, 1.86, 0.10)], [0.04, 0.032, 0.022], 6)
		k.rod(Vector3(g * 0.86, 1.62, 0.07), Vector3(g * 1.04, 1.60, 0.12), 0.02, 5)
		k.paint(NOSE, 0.62)
	M.smile(k, Vector3(0, 1.73, 0.355), 0.14, 0.022, 0.05)
	k.paint(Color("f08a3c"), 0.4).push(Vector3(0, 1.83, 0.33), Vector3(84, 0, 0)).lathe([Vector2(0.065, 0), Vector2(0.03, 0.22), Vector2(0, 0.38)], 9).pop()
	k.paint(scarf, 0.1).push(Vector3(0, 1.55, 0)).torus(0.33, 0.095, 18, 7).pop().push(Vector3(0.20, 1.28, 0.42), Vector3(-12, 12, 6)).rbox(Vector3(0.18, 0.50, 0.07), 0.03, 1).pop()
	if hat:
		k.paint(NOSE.lightened(0.08), 0.62).push(Vector3(0, 2.10, -0.03), Vector3(-6, 0, 7)).lathe([Vector2(0, 0), Vector2(0.46, 0), Vector2(0.46, 0.06), Vector2(0.28, 0.08), Vector2(0.30, 0.48), Vector2(0, 0.50)], 18).pop()
		k.paint(scarf, 0.62).push(Vector3(0, 2.22, -0.03), Vector3(-6, 0, 7)).torus(0.285, 0.04, 18, 5).pop()
	k.pop()


# --- Eisangler -------------------------------------------------------------------------------------------------------

static func walrus(k: MeshKit) -> void:
	var c := Color("9a7568")
	egg(k, Vector3(0, 0.72, -0.10), Vector3(0.74, 0.78, 0.78), c, Vector3.ZERO, 0.62, 22)
	egg(k, Vector3(0, 0.62, 0.16), Vector3(0.56, 0.60, 0.60), c.lightened(0.18), Vector3.ZERO, 0.62, 18)
	egg(k, Vector3(0, 1.66, 0.04), Vector3(0.54, 0.48, 0.48), c, Vector3.ZERO, 0.62, 20)
	for g: float in [-1.0, 1.0]:
		egg(k, Vector3(g * 0.17, 1.52, 0.44), Vector3(0.23, 0.18, 0.19), c.lightened(0.28), Vector3.ZERO, 0.62, 13)
		k.paint(Color("fff7e6"), 0.7).push(Vector3(g * 0.16, 1.44, 0.52), Vector3(188, 0, g * 5)).lathe([Vector2(0.06, 0), Vector2(0.045, 0.24), Vector2(0, 0.44)], 9).pop()
		M.eye(k, Vector3(g * 0.20, 1.80, 0.43), 0.075)
		egg(k, Vector3(g * 0.37, 1.60, 0.34), Vector3(0.09, 0.06, 0.05), Color("eba0a0"), Vector3(0, g * 40, 0), 0.62, 9)
		k.paint(NOSE, 0.4)
		for i in 3:
			k.rod(Vector3(g * 0.26, 1.56 - i * 0.05, 0.58), Vector3(g * 0.52, 1.62 - i * 0.08, 0.60), 0.011, 4)
		egg(k, Vector3(g * 0.66, 0.42, 0.42), Vector3(0.15, 0.09, 0.34), c.darkened(0.08), Vector3(0, g * 34, 0), 0.62, 11)
	egg(k, Vector3(0, 1.66, 0.61), Vector3(0.10, 0.07, 0.06), NOSE, Vector3.ZERO, 0.9, 10)
	k.push(Vector3(0, 1.80, 0.02))
	W.cap(k, SKYE, 0.47)
	k.pop()
	k.paint(CRAN, 0.1).push(Vector3(0, 1.24, 0.06)).torus(0.50, 0.12, 22, 8).pop()


static func _angler(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, CRAN, SKYE)
	floor_(k, 5, 5)
	k.push(Vector3(0, 0.06, -1.0))
	k.paint(LAKE, 0.95, 0.12).cyl(3.75, 0.10, 0.02, 44)
	for i in 22:                                       # Eisrand
		var a := TAU * i / 22.0
		k.paint([ICE2, SNOW, ICE2.lerp(ICE, 0.4)][i % 3], 0.4).push(Vector3(cos(a) * 3.82, 0.10, sin(a) * 3.82), Vector3(0, -rad_to_deg(a) + 8 * sin(i * 2.0), 0)).rbox(Vector3(0.42 + 0.10 * sin(i * 1.7), 0.26, 1.02), 0.11, 2).pop()
	for i in 7:                                        # treibende Schollen
		var a := i * 0.9 + 0.3
		k.paint(ICE2.lerp(SNOW, 0.4), 0.5).push(Vector3(cos(a) * (2.0 + 0.5 * (i % 3)), 0.12, sin(a) * (2.0 + 0.5 * (i % 3))), Vector3(0, i * 50, 0)).cyl(0.26 + 0.06 * (i % 2), 0.07, 0.02, 7).pop()
	k.paint(ICE, 0.9).push(Vector3(0, 0.06, 0)).lathe([Vector2(1.36, 0), Vector2(1.30, 0.42), Vector2(1.12, 0.62), Vector2(0, 0.62)], 11).pop()
	k.paint(SNOW, 0.12).push(Vector3(0, 0.62, 0)).sph(Vector3(1.18, 0.20, 1.18), 18, 7).pop()
	k.pop()
	for g: float in [-1.0, 1.0]:
		W.fir(k, Vector3(g * 4.45, 0.05, -5.0), 0.95)
		k.push(Vector3(g * 4.4, 0.08, 2.35), Vector3(0, -g * 150, 0))
		W.penguin(k, 0.85, [SKYE, F.HONEY][int(g > 0)], 1.0)
		k.pop()
	o["angler_base"] = k
	k = MeshKit.new()                                  # Walter Walross dreht sich mit
	walrus(k)
	for i in 6:                                        # Rutenhalter
		var a := TAU * i / 6.0
		k.paint(W.LOG2, 0.3).push(Vector3(sin(a) * 0.86, 0.02, cos(a) * 0.86), Vector3(0, rad_to_deg(a), 0)).rbox(Vector3(0.22, 0.34, 0.22), 0.05, 1).pop()
	k.paint(F.GOLD, 0.7).push(Vector3(0, 0.12, 0)).torus(0.88, 0.06, 28, 6).pop()
	o["angler_mid"] = k
	k = MeshKit.new()                                  # Rute: von innen nach außen (+z), Spitze bei (0, 3.55, 2.55)
	k.paint(W.LOG, 0.4).tube([Vector3(0, 0.15, 0.86), Vector3(0, 1.40, 1.12), Vector3(0, 2.60, 1.62), Vector3(0, 3.35, 2.15), Vector3(0, 3.55, 2.55)], [0.085, 0.07, 0.055, 0.04, 0.03], 8)
	k.paint(CRAN, 0.5)
	for e: Array in [[1.40, 1.12], [2.60, 1.62]]:
		k.push(Vector3(0, e[0], e[1]), Vector3(22, 0, 0)).torus(0.07, 0.028, 10, 5).pop()
	k.paint(F.GOLD, 0.8).push(Vector3(0.10, 0.80, 0.98), Vector3(0, 0, 90)).cyl(0.13, 0.08, 0.02, 12).pop().push(Vector3(0, 3.55, 2.55)).ball(0.06, 7).pop()
	o["angler_rod"] = k
	k = MeshKit.new()                                  # Schnur, Länge 1, hängt nach unten
	k.paint(Color("e8f2fa"), 0.5).rod(Vector3.ZERO, Vector3(0, -1, 0), 0.016, 5)
	o["angler_line"] = k
	for i in 3:                                        # Fischgondel, Fahrt nach +z, Haken bei (0, 1.55, 0)
		k = MeshKit.new()
		var c: Color = [Color("f0884a"), Color("4fb0c8"), Color("d8658a")][i]
		k.paint(c, 0.75).push(Vector3(0, 0.12, 0.05), Vector3(90, 0, 0)).push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.80)).lathe([Vector2(0, -0.95), Vector2(0.26, -0.84), Vector2(0.50, -0.40), Vector2(0.55, 0.10), Vector2(0.38, 0.62), Vector2(0.12, 0.92), Vector2(0, 0.96)], 20).pop().pop()
		k.paint(c.lightened(0.30), 0.7).push(Vector3(0, -0.04, 0.12)).sph(Vector3(0.44, 0.34, 0.80), 16, 9).pop()
		k.paint(c.darkened(0.25), 0.62).push(Vector3(0, 0.36, -0.08)).sph(Vector3(0.40, 0.26, 0.52), 14, 8).pop()
		for g: float in [-1.0, 1.0]:
			M.eye(k, Vector3(g * 0.33, 0.30, 0.74), 0.12, Vector3(g * 0.55, 0.1, 1))
			k.paint(c.darkened(0.12), 0.7).push(Vector3(g * 0.55, 0.05, 0.02), Vector3(0, g * 24, -g * 28)).sph(Vector3(0.24, 0.05, 0.20), 10, 6).pop()
			k.push(Vector3(0, 0.30 + g * 0.17, -1.02), Vector3(g * -34, 0, 0)).sph(Vector3(0.05, 0.13, 0.30), 9, 7).pop()
			for q in 3:
				k.paint(c.lightened(0.18), 0.7).push(Vector3(g * 0.50, 0.12 - 0.02 * q, 0.34 - q * 0.26), Vector3(0, 0, -g * 10)).sph(Vector3(0.04, 0.10, 0.09), 7, 5).pop()
			k.paint(F.GOLD, 0.8).tube([Vector3(g * 0.46, 0.34, -0.05), Vector3(g * 0.40, 1.00, -0.03), Vector3(0, 1.48, 0)], 0.026, 6)
		M.smile(k, Vector3(0, 0.10, 0.955), 0.15, 0.022, 0.08)
		k.paint(F.CREAM, 0.65).push(Vector3(0, 0.42, -0.10)).rbox(Vector3(0.80, 0.09, 0.42), 0.04, 2).pop().push(Vector3(0, 0.68, -0.34), Vector3(-8, 0, 0)).rbox(Vector3(0.82, 0.50, 0.10), 0.045, 2).pop()
		k.paint(F.GOLD, 0.8).push(Vector3(0, 1.55, 0), Vector3(0, 90, 0)).push(Vector3.ZERO, Vector3(90, 0, 0)).torus(0.08, 0.025, 12, 5).pop().pop().rod(Vector3(-0.38, 0.74, 0.30), Vector3(0.38, 0.74, 0.30), 0.026, 6)
		for g: float in [-1.0, 1.0]:
			k.rod(Vector3(g * 0.38, 0.40, 0.28), Vector3(g * 0.38, 0.74, 0.30), 0.024, 5)
		o["angler_fish%d" % i] = k


# --- Schlittschuhreigen ------------------------------------------------------------------------------------------------

static func _skate(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 6, 5, PINE, CRAN)
	floor_(k, 6, 5)
	var r := RidePath.of("skate")
	var pts := PackedVector2Array()                    # Eisfläche
	for i in 40:
		var a := TAU * i / 40.0
		pts.push_back(Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.55) * 5.55, signf(sin(a)) * pow(absf(sin(a)), 0.55) * 3.55))
	pts.reverse()
	k.paint(ICE2.lerp(ICE, 0.35), 0.95).push(Vector3(0, 0.12, -1.0), Vector3(-90, 0, 0)).prism(pts, 0.08).pop()
	for g: float in [-1.0, 1.0]:                       # eingefahrene Achten
		r.ribbon(k.paint(SNOW, 0.86), [Vector2(g * 0.20 - 0.025, 0.015), Vector2(g * 0.20 + 0.025, 0.015)])
	for i in 40:                                       # Bande aus Schnee und Lämpchen
		var p := pts[i]
		if p.y < -2.9 and absf(p.x) < 1.5:
			continue
		k.paint(SNOW, 0.1).push(Vector3(p.x, 0.17, -1.0 - p.y)).sph(Vector3(0.42, 0.20 + 0.05 * sin(i * 2.3), 0.40), 10, 6).pop()
		if i % 2 == 0:
			k.paint([Color("ffd86b"), Color("ff8a7a"), Color("8fd8ff"), Color("9fe39a")][(i / 2) % 4], 0.7, 1.2).push(Vector3(p.x, 0.40, -1.0 - p.y)).ball(0.065, 7).pop()
	for g: float in [-1.0, 1.0]:                       # in jeder Schleife ein Baum im Eis
		k.paint(SNOW, 0.1).push(Vector3(g * 2.75, 0.12, -1.0)).sph(Vector3(0.92, 0.24, 0.60), 16, 6).pop()
		W.fir(k, Vector3(g * 2.75, 0.18, -1.0), 1.15, true)
	# Musikpavillon hinten
	k.push(Vector3(0, 0.08, -4.9))
	k.paint(W.LOG, 0.2).cyl(0.95, 0.24, 0.04, 8)
	for i in 6:
		var a := TAU * i / 6.0
		k.paint(SNOW, 0.62).push(Vector3(cos(a) * 0.80, 0.24, sin(a) * 0.80)).cyl(0.05, 1.75, 0.01, 7).pop()
	k.paint(CRAN, 0.2).push(Vector3(0, 1.98, 0)).lathe([Vector2(1.08, 0), Vector2(1.08, 0.06), Vector2(0, 0.70)], 8).pop()
	k.paint(SNOW, 0.12).push(Vector3(0, 2.03, 0)).lathe([Vector2(1.06, 0.02), Vector2(1.14, 0.10), Vector2(0.98, 0.24), Vector2(0.46, 0.56), Vector2(0, 0.82)], 16).pop()
	W.flake(k, Vector3(0, 3.10, 0), 0.24, F.GOLD, 0.0, 0.4)
	k.push(Vector3(0, 0.24, 0.05))
	W.penguin(k, 0.95, F.HONEY)
	k.pop()
	k.paint(W.LOG2, 0.4).push(Vector3(0.20, 0.62, 0.42), Vector3(-10, 0, -34)).rbox(Vector3(0.30, 0.16, 0.10), 0.05, 2).pop().rod(Vector3(0.26, 0.66, 0.44), Vector3(0.58, 0.92, 0.42), 0.022, 5)
	k.pop()
	o["skate_base"] = k
	for i in 3:                                        # Schwanenschlitten
		k = MeshKit.new()
		var c: Color = [CRAN, SKYE, PINE][i]
		for g: float in [-1.0, 1.0]:
			k.paint(Color("c6d2e2"), 0.9).tube([Vector3(g * 0.24, 0.03, -0.55), Vector3(g * 0.24, 0.02, 0.45), Vector3(g * 0.24, 0.12, 0.66)], 0.028, 6)
			for z: float in [-0.35, 0.25]:
				k.rod(Vector3(g * 0.24, 0.03, z), Vector3(g * 0.24, 0.22, z), 0.024, 5)
			egg(k, Vector3(g * 0.44, 0.44, -0.12), Vector3(0.12, 0.26, 0.56), SNOW, Vector3(8, 0, -g * 8), 0.65, 14)
			egg(k, Vector3(g * 0.50, 0.52, -0.42), Vector3(0.07, 0.18, 0.36), ICE2, Vector3(24, 0, -g * 10), 0.65, 11)
		egg(k, Vector3(0, 0.32, 0.02), Vector3(0.46, 0.20, 0.66), SNOW, Vector3.ZERO, 0.65, 18)
		k.paint(SNOW, 0.65).tube([Vector3(0, 0.36, 0.52), Vector3(0, 0.60, 0.78), Vector3(0, 0.92, 0.72), Vector3(0, 1.10, 0.76)], [0.17, 0.12, 0.09, 0.11], 11)
		egg(k, Vector3(0, 1.14, 0.80), Vector3(0.13, 0.12, 0.15), SNOW, Vector3.ZERO, 0.65, 12)
		k.paint(Color("f3a13f"), 0.62).push(Vector3(0, 1.11, 0.92), Vector3(96, 0, 0)).lathe([Vector2(0.055, 0), Vector2(0, 0.17)], 8).pop()
		for g: float in [-1.0, 1.0]:
			M.eye(k, Vector3(g * 0.085, 1.18, 0.88), 0.036)
		k.paint(F.GOLD, 0.85).push(Vector3(0, 1.25, 0.78)).lathe([Vector2(0.07, 0), Vector2(0.09, 0.07), Vector2(0, 0.05)], 8).pop()
		k.paint(c, 0.65).push(Vector3(0, 0.42, -0.02)).rbox(Vector3(0.78, 0.10, 0.50), 0.045, 2).pop().push(Vector3(0, 0.74, -0.32), Vector3(-9, 0, 0)).rbox(Vector3(0.80, 0.58, 0.11), 0.05, 2).pop()
		k.paint(F.GOLD, 0.8).tube([Vector3(-0.30, 0.86, -0.38), Vector3(-0.30, 0.88, -0.60), Vector3(0.30, 0.88, -0.60), Vector3(0.30, 0.86, -0.38)], 0.026, 6)
		o["skate_swan%d" % i] = k
	for i in 3:                                        # Pinguin auf Schlittschuhen, schiebt
		k = MeshKit.new()
		k.push(Vector3(0, 0.12, 0))
		W.penguin(k, 0.92, [F.HONEY, CRAN, SKYE][i])
		k.pop()
		for g: float in [-1.0, 1.0]:
			k.paint(W.LOG2, 0.4).push(Vector3(g * 0.13, 0.12, 0.08)).rbox(Vector3(0.15, 0.09, 0.26), 0.035, 1).pop()
			k.paint(Color("d5dfec"), 0.95).push(Vector3(g * 0.13, 0.045, 0.08)).rbox(Vector3(0.022, 0.09, 0.38), 0.01, 1).pop()
			k.paint(Color("2f3a5c"), 0.62).tube([Vector3(g * 0.22, 0.66, 0.06), Vector3(g * 0.26, 0.68, 0.24), Vector3(g * 0.24, 0.76, 0.40)], [0.065, 0.055, 0.035], 7)
		o["skate_pin%d" % i] = k


# --- Eisbärschaukel ------------------------------------------------------------------------------------------------------

static func bear_head(k: MeshKit, p: Vector3, s: float, shut := false, scarf := false) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	var c := Color("fdfaf2")
	k.paint(c, 0.12)
	ModelsFolk.blob(k, 26, 18, func(d: Vector3) -> Vector3:
		var q := d / pow(pow(absf(d.x), 2.5) + pow(absf(d.y), 2.5) + pow(absf(d.z), 2.5), 1.0 / 2.5)
		return Vector3(q.x * 1.08, q.y * 0.88, q.z * 0.86))
	egg(k, Vector3(0, -0.22, 0.72), Vector3(0.50, 0.36, 0.40), Color("fff7ea"), Vector3.ZERO, 0.12, 18)
	egg(k, Vector3(0, 0.0, 1.10), Vector3(0.17, 0.12, 0.09), NOSE, Vector3.ZERO, 0.9, 12)
	M.smile(k, Vector3(0, -0.30, 1.10), 0.20, 0.028, 0.10)
	for g: float in [-1.0, 1.0]:
		egg(k, Vector3(g * 0.80, 0.72, -0.10), Vector3(0.30, 0.28, 0.17), c, Vector3.ZERO, 0.12, 14)
		egg(k, Vector3(g * 0.80, 0.71, 0.03), Vector3(0.18, 0.17, 0.10), Color("f0b6bd"), Vector3.ZERO, 0.2, 12)
		if shut:
			k.paint(NOSE, 0.5).tube([Vector3(g * 0.24, 0.17, 0.84), Vector3(g * 0.42, 0.07, 0.82), Vector3(g * 0.60, 0.17, 0.74)], 0.03, 6)
		else:
			egg(k, Vector3(g * 0.40, 0.16, 0.80), Vector3(0.095, 0.14, 0.05), NOSE, Vector3(0, g * 14, 0), 0.9, 12)
			k.paint(Color.WHITE, 0.9, 0.4).push(Vector3(g * 0.40 + 0.03, 0.22, 0.85)).ball(0.032, 7).pop()
		egg(k, Vector3(g * 0.70, -0.14, 0.62), Vector3(0.15, 0.09, 0.06), Color("f6a9b4"), Vector3(0, g * 40, 0), 0.2, 10)
	if scarf:
		k.paint(CRAN, 0.1).push(Vector3(0, -0.84, -0.05)).torus(0.74, 0.20, 26, 9).pop()
	k.pop()


const BEAM := Vector3(0, 5.25, -1.25)       ## hier hängt die Schaukel

static func _polar(o: Dictionary) -> void:
	var c := Color("fdfaf2")
	var k := MeshKit.new()
	W.queue(k, 5, 4, SKYE, F.HONEY)
	floor_(k, 5, 4)
	k.push(Vector3(0, 0, -2.75))                       # der Bär sitzt hinten und hält den Balken hoch
	egg(k, Vector3(0, 1.45, 0), Vector3(1.62, 1.55, 1.12), c, Vector3.ZERO, 0.12, 28)
	egg(k, Vector3(0, 1.30, 0.40), Vector3(1.18, 1.18, 0.86), Color("fff7ea"), Vector3.ZERO, 0.12, 22)
	for g: float in [-1.0, 1.0]:
		egg(k, Vector3(g * 1.42, 0.55, 0.75), Vector3(0.60, 0.52, 0.86), c, Vector3(0, g * 18, 0), 0.12, 18)
		egg(k, Vector3(g * 1.62, 0.60, 1.42), Vector3(0.44, 0.46, 0.16), Color("e8dfe2"), Vector3(0, g * 18, 0), 0.12, 14)
		for i in 3:
			egg(k, Vector3(g * 1.62 + (i - 1) * 0.22, 0.88, 1.49), Vector3(0.09, 0.09, 0.06), Color("f0b6bd"), Vector3.ZERO, 0.2, 8)
		egg(k, Vector3(g * 1.62, 0.50, 1.53), Vector3(0.20, 0.16, 0.06), Color("f0b6bd"), Vector3.ZERO, 0.2, 10)
		k.paint(c, 0.12).tube([Vector3(g * 1.25, 2.35, 0.1), Vector3(g * 2.05, 3.0, 0.45), Vector3(g * 2.35, 4.2, 1.0), Vector3(g * 2.30, 5.05, 1.42)], [0.62, 0.54, 0.46, 0.42], 16)
		egg(k, Vector3(g * 2.30, 5.25, 1.50), Vector3(0.46, 0.44, 0.46), c, Vector3.ZERO, 0.12, 16)
	k.pop()
	k.paint(W.LOG, 0.2).push(BEAM + Vector3(-3.1, 0, 0), Vector3(0, 0, -90)).cyl(0.17, 6.2, 0.04, 12).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(W.CUT, 0.2).push(BEAM + Vector3(g * 3.12, 0, 0), Vector3(0, 0, 90)).push(Vector3(0, -0.02, 0)).cyl(0.13, 0.04, 0.01, 12).pop().pop()
		k.paint(SNOW, 0.1).push(BEAM + Vector3(g * 2.85, 0.14, 0)).sph(Vector3(0.28, 0.13, 0.19), 10, 6).pop()
	W.pillow(k, BEAM + Vector3(0, 0.12, 0), Vector3(3.5, 0.16, 0.30))
	W.lights(k, BEAM + Vector3(-1.75, -0.12, 0.12), BEAM + Vector3(1.75, -0.12, 0.12), 0.18, 14, 0.06)
	for e: Array in [[-4.3, -3.7, 1.1], [4.3, -3.7, 1.0], [-4.45, 1.3, 0.7], [4.45, 1.3, 0.75]]:
		W.fir(k, Vector3(e[0], 0.05, e[1]), e[2])
	drift(k, Vector3(-3.6, 0.05, -2.2), Vector3(0.9, 0.35, 0.7))
	drift(k, Vector3(3.7, 0.05, -2.0), Vector3(0.8, 0.3, 0.8))
	o["polar_base"] = k
	k = MeshKit.new()
	bear_head(k, Vector3.ZERO, 1.12, false, true)
	o["polar_head"] = k
	k = MeshKit.new()                                  # Schaukel, Aufhängung im Ursprung, Sitze etwa 4 tiefer
	for x: float in [-1.75, 1.75]:
		for z: float in [-0.62, 0.62]:
			k.paint(W.LOG2.lightened(0.15), 0.2).rod(Vector3(x, 0, 0), Vector3(x, -3.55, z), 0.035, 6)
		k.paint(F.GOLD, 0.8).push(Vector3(x, 0, 0), Vector3(0, 0, 90)).torus(0.20, 0.05, 16, 6).pop()
		k.paint(CRAN, 0.1).push(Vector3(x, -3.1, 0.0)).rbox(Vector3(0.05, 0.05, 1.1), 0.02, 1).pop()
	k.paint(ICE2, 0.85).push(Vector3(0, -3.92, 0)).rbox(Vector3(3.95, 0.24, 2.05), 0.11, 2).pop()
	k.paint(SNOW, 0.12).push(Vector3(0, -3.80, 0)).rbox(Vector3(3.80, 0.10, 1.92), 0.045, 2).pop()
	W.eaves(k, Vector3(-1.85, -3.90, 1.02), Vector3(1.85, -3.90, 1.02), 13, 1.0)
	for row in 2:
		var z := 0.42 - row * 0.95
		for i in 4:
			var cc: Color = [CRAN, SKYE, F.HONEY, PINE][(i + row) % 4]
			k.paint(cc, 0.65).push(Vector3(-1.23 + i * 0.82, -3.52, z)).rbox(Vector3(0.74, 0.12, 0.46), 0.05, 2).pop()
			k.push(Vector3(-1.23 + i * 0.82, -3.18, z - 0.25), Vector3(-7, 0, 0)).rbox(Vector3(0.74, 0.62, 0.10), 0.045, 2).pop()
			k.paint(W.LOG, 0.2).push(Vector3(-1.23 + i * 0.82, -3.70, z)).rbox(Vector3(0.60, 0.24, 0.34), 0.03, 1).pop()
		k.paint(F.GOLD, 0.8).rod(Vector3(-1.62, -3.12, z + 0.33), Vector3(1.62, -3.12, z + 0.33), 0.032, 6)
		for x: float in [-1.62, 0.0, 1.62]:
			k.rod(Vector3(x, -3.78, z + 0.33), Vector3(x, -3.12, z + 0.33), 0.026, 5)
	o["polar_swing"] = k


# --- Schneemannturm --------------------------------------------------------------------------------------------------------

static func _tower(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 4, 4, CRAN, SKYE)
	floor_(k, 4, 4)
	k.push(Vector3(0, 0, -1.0))
	drift(k, Vector3(0, 0.08, 0), Vector3(2.5, 0.36, 2.3))
	k.paint(SNOW, 0.12)
	for e: Array in [[0.95, 1.18, 1.05], [2.45, 1.10, 0.98], [3.80, 0.98, 0.84]]:
		k.push(Vector3(0, e[0], 0)).sph(Vector3(e[1], e[2], e[1]), 26, 16).pop()
	k.push(Vector3(0, 0.3, 0)).cyl(0.92, 4.6, 0.05, 20).pop()
	k.paint(NOSE, 0.65)
	for i in 5:                                        # Knöpfe
		k.push(Vector3(0, 0.75 + i * 0.74, [1.16, 1.05, 1.08, 0.98, 0.95][i])).sph(Vector3(0.12, 0.12, 0.07), 11, 7).pop()
	for g: float in [-1.0, 1.0]:                       # Astarme hoch über der Bahn des Schals
		k.paint(W.LOG2, 0.2).tube([Vector3(g * 0.75, 4.45, 0), Vector3(g * 1.65, 5.05, 0.1), Vector3(g * 2.25, 5.95, 0.15)], [0.11, 0.09, 0.055], 8)
		k.rod(Vector3(g * 1.75, 5.18, 0.1), Vector3(g * 2.40, 5.20, 0.2), 0.045, 6).rod(Vector3(g * 1.95, 5.48, 0.12), Vector3(g * 1.75, 6.0, 0.2), 0.04, 6)
		k.paint([CRAN, SKYE][int(g > 0)], 0.1).push(Vector3(g * 2.28, 6.02, 0.15), Vector3(0, 0, -g * 24)).sph(Vector3(0.24, 0.30, 0.17), 12, 8).pop().push(Vector3(g * 2.22, 5.78, 0.15), Vector3(0, 0, -g * 24)).torus(0.15, 0.06, 12, 6).pop()
	W.fir(k, Vector3(-2.9, 0.1, -1.9), 1.0, true)
	W.fir(k, Vector3(2.9, 0.1, -1.9), 0.8, true)
	k.push(Vector3(2.75, 0.1, 1.6), Vector3(0, -150, 0))
	W.penguin(k, 0.7, F.HONEY, 1.0)
	k.pop()
	k.pop()
	o["snowtower_base"] = k
	k = MeshKit.new()                                  # Kopf, dreht sich; Mitte im Ursprung
	egg(k, Vector3.ZERO, Vector3(1.05, 0.95, 1.0), SNOW, Vector3.ZERO, 0.12, 28)
	for g: float in [-1.0, 1.0]:
		egg(k, Vector3(g * 0.34, 0.18, 0.90), Vector3(0.13, 0.17, 0.08), NOSE, Vector3(0, g * 18, 0), 0.9, 13)
		k.paint(Color.WHITE, 0.9, 0.4).push(Vector3(g * 0.34 + 0.04, 0.25, 0.97)).ball(0.035, 7).pop()
		egg(k, Vector3(g * 0.62, -0.18, 0.76), Vector3(0.17, 0.11, 0.06), Color("f6a9b4"), Vector3(0, g * 38, 0), 0.62, 11)
	M.smile(k, Vector3(0, -0.36, 0.93), 0.34, 0.045, 0.14)
	k.paint(Color("f08a3c"), 0.4).push(Vector3(0, -0.02, 0.92), Vector3(86, 0, 0)).lathe([Vector2(0.17, 0), Vector2(0.14, 0.10), Vector2(0.08, 0.52), Vector2(0, 0.92)], 12).pop()
	o["snowtower_head"] = k
	k = MeshKit.new()                                  # Zylinder, lüpft sich
	k.paint(NOSE.lightened(0.10), 0.65).lathe([Vector2(0, 0), Vector2(1.12, 0), Vector2(1.14, 0.10), Vector2(0.72, 0.15), Vector2(0.78, 1.15), Vector2(0, 1.18)], 28)
	k.paint(CRAN, 0.62).push(Vector3(0, 0.27, 0)).torus(0.735, 0.10, 26, 6).pop()
	k.paint(PINE, 0.62).push(Vector3(0.45, 0.32, 0.66), Vector3(0, 34, 20)).sph(Vector3(0.24, 0.10, 0.05), 9, 5).pop().push(Vector3(0.62, 0.42, 0.52), Vector3(0, 48, -30)).sph(Vector3(0.24, 0.10, 0.05), 9, 5).pop()
	k.paint(CRAN, 0.85).push(Vector3(0.54, 0.34, 0.66)).ball(0.08, 8).pop()
	k.paint(SNOW, 0.1).push(Vector3(0, 1.16, 0)).sph(Vector3(0.74, 0.17, 0.74), 18, 6).pop()
	o["snowtower_hat"] = k
	k = MeshKit.new()                                  # Schal mit zehn Sitzen
	for i in 20:
		var a0 := TAU * i / 20.0
		var a1 := TAU * (i + 1) / 20.0
		k.paint([CRAN, F.CREAM][i % 2], 0.12).tube([Vector3(sin(a0) * 1.38, 0.05, cos(a0) * 1.38), Vector3(sin((a0 + a1) * 0.5) * 1.39, 0.05, cos((a0 + a1) * 0.5) * 1.39), Vector3(sin(a1) * 1.38, 0.05, cos(a1) * 1.38)], 0.19, 9)
	for i in 10:
		var a := TAU * (i + 0.5) / 10.0
		k.push(Vector3(sin(a) * 1.68, 0, cos(a) * 1.68), Vector3(0, rad_to_deg(a), 0))
		var cc: Color = [SKYE, F.HONEY, PINE, Color("d8658a"), SKYE][i % 5]
		k.paint(cc, 0.65).push(Vector3(0, 0.0, 0.05)).rbox(Vector3(0.66, 0.12, 0.48), 0.05, 2).pop().push(Vector3(0, 0.36, -0.18)).sph(Vector3(0.34, 0.38, 0.10), 14, 9).pop()
		k.paint(F.GOLD, 0.75).tube([Vector3(-0.28, 0.10, 0.02), Vector3(-0.25, 0.34, 0.26), Vector3(0.25, 0.34, 0.26), Vector3(0.28, 0.10, 0.02)], 0.028, 6)
		k.pop()
	k.paint(CRAN, 0.12).push(Vector3(0.0, -0.42, 1.44), Vector3(-4, 0, 0)).rbox(Vector3(0.44, 0.86, 0.12), 0.05, 2).pop()
	for i in 5:
		k.paint(F.CREAM, 0.1).push(Vector3(-0.17 + i * 0.085, -0.92, 1.47)).sph(Vector3(0.03, 0.10, 0.03), 6, 5).pop()
	o["snowtower_car"] = k


# --- Skilift -----------------------------------------------------------------------------------------------------------------

static func _lift(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 7, 6, SKYE, CRAN)
	floor_(k, 7, 6)
	var r := RidePath.of("skilift")
	k.paint(W.IRON, 0.5)
	var cable := []
	for i in 72:
		cable.push_back(r.pos(r.length * i / 71.0))
	k.tube(cable, 0.045, 6, false)
	# Berg mit Piste
	k.paint(Color("8896b4"), 0.12)
	ModelsFolk.blob(k, 34, 20, func(d: Vector3) -> Vector3:
		var a := atan2(d.z, d.x)
		var h := clampf(d.y, 0.0, 1.0)
		var w := (1.0 - pow(h, 1.35) * 0.80) * (1.0 + 0.09 * sin(a * 5.0) + 0.05 * sin(a * 9.0 + 1.0))
		return Vector3(0.2 + cos(a) * w * 4.0 * minf(1.0, Vector2(d.x, d.z).length() * 3.0), h * 4.7, -1.75 + sin(a) * w * 2.75 * minf(1.0, Vector2(d.x, d.z).length() * 3.0)))
	k.paint(SNOW, 0.12)
	ModelsFolk.blob(k, 34, 16, func(d: Vector3) -> Vector3:
		var a := atan2(d.z, d.x)
		var h := clampf(d.y, 0.0, 1.0)
		var w := (1.0 - pow(h, 1.35) * 0.80) * (1.0 + 0.09 * sin(a * 5.0) + 0.05 * sin(a * 9.0 + 1.0))
		var low := 0.42 + 0.10 * sin(a * 6.0) + 0.06 * sin(a * 11.0) - 0.40 * exp(-pow(angle_difference(a, PI * 0.5) * 2.2, 2.0))   # vorn reicht der Schnee bis unten
		var hh := maxf(h, clampf(low, 0.0, 0.9))
		w = (1.0 - pow(hh, 1.35) * 0.80) * (1.0 + 0.09 * sin(a * 5.0) + 0.05 * sin(a * 9.0 + 1.0))
		var f := minf(1.0, Vector2(d.x, d.z).length() * 3.0)
		return Vector3(0.2 + cos(a) * w * 4.07 * f, hh * 4.72 + 0.05, -1.75 + sin(a) * w * 2.82 * f))
	for i in 7:                                        # Slalomtore auf der Piste
		var t := 0.12 + i * 0.105
		var x := 0.2 + (0.55 - t * 0.35) * (1.0 if i % 2 else -1.0)
		var z := -1.75 + (1.0 - pow(t, 1.35) * 0.80) * 2.86
		k.paint([CRAN, SKYE][i % 2], 0.65).push(Vector3(x, t * 4.7, z)).cyl(0.025, 0.55, 0.0, 6).pop()
		k.push(Vector3(x + 0.13, t * 4.7 + 0.44, z)).rbox(Vector3(0.26, 0.17, 0.02), 0.006, 1).pop()
	# Bergstation und Stützen, der Mast steht immer innen neben dem Seil
	for e: Array in [[0.13], [0.24], [0.36], [0.62], [0.75], [0.87]]:
		var t := r.at(r.length * float(e[0]))
		var inn := Vector3(0.2 - t.origin.x, 0, -1.4 - t.origin.z).normalized()
		var foot := t.origin + inn * 1.0
		k.paint(W.LOG2, 0.2).rod(Vector3(foot.x, 0, foot.z), Vector3(foot.x, t.origin.y + 0.32, foot.z), 0.11, 9)
		k.paint(W.LOG, 0.2).rod(Vector3(foot.x, t.origin.y + 0.16, foot.z) + inn * 0.25, t.origin + Vector3(0, 0.16, 0) - inn * 0.2, 0.07, 7)
		k.paint(W.IRON, 0.7).push(t.origin + Vector3(0, 0.04, 0)).ball(0.10, 8).pop()
		k.paint(SNOW, 0.1).push(Vector3(foot.x, t.origin.y + 0.36, foot.z)).sph(Vector3(0.20, 0.12, 0.20), 10, 6).pop()
	var top := r.pos(r.length * 0.49)
	k.push(Vector3(top.x, 0, top.z))
	W.logs(k, Vector3(0, top.y - 2.55, 1.35), Vector3(1.9, 1.25, 0.9), 5)
	for g: float in [-1.0, 1.0]:
		k.paint(CRAN, 0.2).push(Vector3(0, top.y - 0.95, 1.35 + g * 0.36), Vector3(g * 32, 0, 0)).rbox(Vector3(2.3, 0.08, 0.92), 0.02, 1).pop()
		k.paint(SNOW, 0.12).push(Vector3(0, top.y - 0.85, 1.35 + g * 0.37), Vector3(g * 32, 0, 0)).rbox(Vector3(2.4, 0.16, 0.96), 0.07, 2).pop()
	k.pop()
	# Talstation vorn
	for x: float in [-1.7, 1.7]:
		k.paint(W.LOG, 0.2).push(Vector3(x, 0.08, 3.95)).cyl(0.12, 3.0, 0.02, 9).pop()
		k.rod(Vector3(x, 2.55, 3.95), Vector3(x, 2.55, 3.0), 0.08, 7)
	k.paint(CRAN, 0.2).push(Vector3(0, 3.12, 3.55), Vector3(-10, 0, 0)).rbox(Vector3(4.3, 0.10, 1.5), 0.03, 1).pop()
	W.pillow(k, Vector3(0, 3.16, 3.55), Vector3(4.5, 0.24, 1.62), Vector3(-10, 0, 0))
	W.eaves(k, Vector3(-2.1, 3.02, 4.34), Vector3(2.1, 3.02, 4.34), 13)
	for e: Array in [[-5.4, -5.0, 1.2], [5.6, -5.1, 1.1], [-4.6, 0.9, 0.9], [4.4, 1.0, 1.0], [-3.4, 1.6, 0.7]]:
		W.fir(k, Vector3(e[0], 0.05, e[1]), e[2])
	o["skilift_base"] = k
	for i in 3:                                        # Sessel, Seil im Ursprung
		k = MeshKit.new()
		var c: Color = [CRAN, SKYE, F.HONEY][i]
		k.paint(W.IRON, 0.7).push(Vector3(0, 0.02, 0)).rbox(Vector3(0.14, 0.18, 0.34), 0.05, 1).pop()
		k.tube([Vector3(0, 0, 0), Vector3(0, -0.40, -0.30), Vector3(0, -0.95, -0.44), Vector3(0, -1.15, -0.42)], 0.04, 7)
		k.rod(Vector3(-0.52, -1.15, -0.42), Vector3(0.52, -1.15, -0.42), 0.04, 6)
		k.paint(c, 0.65).push(Vector3(0, -1.42, -0.36), Vector3(-7, 0, 0)).rbox(Vector3(1.10, 0.62, 0.11), 0.05, 2).pop().push(Vector3(0, -1.72, -0.06)).rbox(Vector3(1.10, 0.13, 0.58), 0.055, 2).pop()
		k.paint(SNOW, 0.12).push(Vector3(0, -1.12, -0.41)).rbox(Vector3(1.04, 0.09, 0.15), 0.04, 1).pop()
		W.flake(k, Vector3(0, -1.42, -0.435), 0.16, SNOW, 180.0)
		k.paint(F.GOLD, 0.8)
		for g: float in [-1.0, 1.0]:
			k.tube([Vector3(g * 0.56, -1.20, -0.36), Vector3(g * 0.58, -1.32, 0.10), Vector3(g * 0.54, -1.36, 0.30)], 0.032, 6)
		k.rod(Vector3(-0.54, -1.36, 0.30), Vector3(0.54, -1.36, 0.30), 0.032, 6)
		for x: float in [-0.25, 0.25]:                 # Ski
			k.paint([SKYE, CRAN, PINE][i], 0.8).push(Vector3(x, -2.18, 0.42), Vector3(8, 0, 0)).rbox(Vector3(0.13, 0.035, 1.15), 0.015, 1).pop()
		o["skilift_car%d" % i] = k


# --- Nordlichtflieger ---------------------------------------------------------------------------------------------------------

static func _aurora(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, W.DEEP.lightened(0.25), Color("8fe3c0"))
	floor_(k, 5, 5)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("3c4f86"), 0.88).push(Vector3(0, 0.08, 0)).cyl(3.9, 0.07, 0.02, 44).pop()
	for i in 26:
		var a := i * 2.4
		var q := 0.75 * sqrt(i)
		k.paint(Color("fff3c0"), 0.8, 0.8).push(Vector3(cos(a) * q, 0.165, sin(a) * q), Vector3(-90, 0, i * 30)).prism(MeshKit.star(5, 0.13 + 0.05 * (i % 3), 0.06), 0.03).pop()
	for i in 12:                                       # Eisturm
		k.paint([ICE, ICE2, ICE.lerp(SKYE, 0.25)][i % 3], 0.92, 0.05).push(Vector3(0, 0.1 + i * 0.40, 0), Vector3(0, i * 21, 0)).lathe([Vector2(1.05 - i * 0.045, 0), Vector2(1.02 - i * 0.045, 0.40), Vector2(0, 0.40)], 8).pop()
	for i in 9:
		var a := TAU * i / 9.0
		W.shard(k, Vector3(cos(a) * 1.05, 0.05, sin(a) * 1.05), 1.1 + 0.55 * (i % 3), 0.24, Vector3(sin(a) * 16, 0, -cos(a) * 16), [ICE2, ICE, SKYE.lightened(0.35)][i % 3])
	W.shard(k, Vector3(0, 4.85, 0), 2.6, 0.42, Vector3.ZERO, ICE)
	k.pop()
	for g: float in [-1.0, 1.0]:
		W.fir(k, Vector3(g * 4.4, 0.05, -5.1), 1.1)
		W.fir(k, Vector3(g * 4.5, 0.05, 2.3), 0.7)
	o["aurora_base"] = k
	k = MeshKit.new()                                  # Ring am Turm, an dem die Arme sitzen
	k.paint(F.GOLD, 0.85).torus(0.95, 0.12, 28, 8)
	for i in 8:
		var a := TAU * i / 8.0
		k.paint(Color("fff3c0"), 0.8, 0.7).push(Vector3(sin(a) * 1.04, 0, cos(a) * 1.04), Vector3(0, rad_to_deg(a), 0)).prism(MeshKit.star(5, 0.16, 0.07), 0.08).pop()
	o["aurora_hub"] = k
	k = MeshKit.new()                                  # Arm der Länge 1 nach +z
	k.paint(Color("c9d6ec"), 0.85).rod(Vector3.ZERO, Vector3(0, 0, 1), 0.05, 7)
	o["aurora_arm"] = k
	k = MeshKit.new()                                  # Schleier: viele dünne Lichtstreifen in Wellen
	for ring in 2:
		for i in 74:
			var a := TAU * i / 74.0 * 0.82 + ring * 2.6
			var rr := 2.35 + ring * 0.75 + 0.38 * sin(a * 4.0 + ring)
			var h := 1.05 + 0.45 * sin(a * 7.0 + ring * 2.0) + 0.22 * sin(a * 17.0)
			var u := 0.5 + 0.5 * sin(a * 2.0 + ring * 1.4)
			var c1 := Color("6ff0b0").lerp(Color("62c8f4"), u)
			var y := ring * 0.35 + 0.22 * sin(a * 3.0)
			var p := Vector3(cos(a) * rr, y, sin(a) * rr)
			k.paint(c1, 0.7, 1.05).tube([p, p + Vector3(0, h * 0.55, 0)], [0.10, 0.085], 5, false)
			k.paint(c1.lerp(Color("c58cf5"), 0.65), 0.7, 0.75).tube([p + Vector3(0, h * 0.55, 0), p + Vector3(0, h * 0.85, 0), p + Vector3(0, h, 0)], [0.085, 0.055, 0.0], 5, false)
	o["aurora_veil"] = k
	for i in 2:                                        # Schneeeule, fliegt nach +z
		k = MeshKit.new()
		var c: Color = [Color("fbfdff"), Color("e4e9f4")][i]
		egg(k, Vector3(0, 0.18, -0.10), Vector3(0.50, 0.38, 0.78), c, Vector3.ZERO, 0.62, 20)
		egg(k, Vector3(0, 0.46, 0.66), Vector3(0.42, 0.38, 0.36), c, Vector3.ZERO, 0.62, 18)
		for g: float in [-1.0, 1.0]:
			egg(k, Vector3(g * 0.165, 0.47, 0.90), Vector3(0.18, 0.19, 0.12), Color("ffffff"), Vector3(0, g * 12, 0), 0.62, 13)
			egg(k, Vector3(g * 0.165, 0.49, 0.995), Vector3(0.095, 0.105, 0.04), Color("ffcf4d"), Vector3(0, g * 12, 0), 0.8, 12)
			egg(k, Vector3(g * 0.165, 0.49, 1.022), Vector3(0.055, 0.065, 0.03), NOSE, Vector3(0, g * 12, 0), 0.9, 10)
			k.paint(Color.WHITE, 0.9, 0.4).push(Vector3(g * 0.165 + 0.02, 0.52, 1.048)).ball(0.016, 6).pop()
			k.paint(c, 0.62).push(Vector3(g * 0.26, 0.76, 0.60), Vector3(0, 0, -g * 20)).lathe([Vector2(0.09, 0), Vector2(0, 0.20)], 7).pop()
			k.paint(Color("f3a13f"), 0.62).push(Vector3(g * 0.18, -0.20, -0.20)).sph(Vector3(0.08, 0.05, 0.13), 8, 5).pop()
		k.paint(Color("f3a13f"), 0.65).push(Vector3(0, 0.40, 1.02), Vector3(130, 0, 0)).lathe([Vector2(0.055, 0), Vector2(0, 0.13)], 7).pop()
		for q in 9:
			egg(k, Vector3(sin(q * 2.4) * 0.38, 0.34 + 0.08 * cos(q * 2.4), -0.65 + q * 0.09), Vector3(0.05, 0.03, 0.07), Color("8b95b5"), Vector3.ZERO, 0.62, 7)
		k.paint(c, 0.62)
		for q in 5:
			k.push(Vector3((q - 2) * 0.15, 0.16, -0.98), Vector3(-8, (q - 2) * -11, 0)).sph(Vector3(0.11, 0.04, 0.34), 9, 5).pop()
		k.paint([W.DEEP.lightened(0.2), CRAN][i], 0.65).push(Vector3(0, 0.50, -0.14)).rbox(Vector3(0.88, 0.12, 0.52), 0.05, 2).pop().push(Vector3(0, 0.80, -0.42), Vector3(-8, 0, 0)).rbox(Vector3(0.88, 0.58, 0.11), 0.05, 2).pop()
		k.paint(F.GOLD, 0.8).rod(Vector3(-0.40, 0.86, 0.22), Vector3(0.40, 0.86, 0.22), 0.028, 6)
		for g: float in [-1.0, 1.0]:
			k.rod(Vector3(g * 0.40, 0.50, 0.18), Vector3(g * 0.40, 0.86, 0.22), 0.026, 5)
		k.paint(Color("8fe3c0"), 0.1).push(Vector3(0, 0.22, 0.44), Vector3(76, 0, 0)).torus(0.36, 0.07, 18, 7).pop()
		o["aurora_owl%d" % i] = k
	k = MeshKit.new()                                  # Flügel, Gelenk im Ursprung, zeigt nach +x
	k.paint(Color("f4f8ff"), 0.62)
	for q in 6:
		k.push(Vector3(0.30 + q * 0.13, 0.0, -0.10 - q * 0.05), Vector3(0, 12 + q * 9, 0)).sph(Vector3(0.12, 0.045, 0.44 - q * 0.02), 10, 6).pop()
	k.push(Vector3(0.42, 0.03, 0.10), Vector3(0, 12, 0)).sph(Vector3(0.52, 0.075, 0.18), 14, 7).pop()
	k.paint(Color("8b95b5"), 0.62)
	for q in 4:
		k.push(Vector3(0.36 + q * 0.17, 0.05, -0.30 - q * 0.05), Vector3(0, 20 + q * 9, 0)).sph(Vector3(0.05, 0.02, 0.09), 7, 4).pop()
	o["aurora_wing"] = k


# --- Super und Mega --------------------------------------------------------------------------------------------------------------

static func _flag(k: MeshKit, p: Vector3, h: float, c: Color) -> void:
	for q in 5:
		k.paint([c, SNOW][q % 2], 0.65).push(p + Vector3(0, h * q / 5.0, 0)).cyl(0.07, h / 5.0, 0.0, 8).pop()
	k.paint(F.GOLD, 0.8).push(p + Vector3(0, h + 0.08, 0)).ball(0.13, 9).pop()
	k.paint(c, 0.62).push(p + Vector3(0.42, h - 0.25, 0)).prism(PackedVector2Array([Vector2(-0.38, -0.24), Vector2(0.38, 0.0), Vector2(-0.38, 0.24)]), 0.04).pop()


static func _more(o: Dictionary) -> void:
	var k := G._new(o, "husky_2")
	for i in 4:
		_flag(k, Vector3([-6.5, -2.4, 2.4, 6.5][i], 0, [-4.4, -4.75, -4.75, -4.4][i]), 3.0, [CRAN, SKYE, F.HONEY, PINE][i])
	for i in 3:
		k.push(Vector3([-0.9, 0.1, 5.0][i], 0.08, [0.4, -0.6, -4.5][i]), Vector3(0, [20, -10, 160][i], 0))
		W.penguin(k, 0.8, [CRAN, F.HONEY, PINE][i], 1.0)
		k.pop()
	k = G._new(o, "husky_3")                           # riesiger Husky aus Schnee
	k.push(Vector3(4.7, 0, -1.2), Vector3(0, -62, 0), Vector3.ONE * 1.0)
	k.pop()
	k.push(Vector3(-2.6, 0.05, -2.45), Vector3(0, 20, 0), Vector3.ONE * 2.1)
	husky(k, Color("8fa0bf"), CRAN, false)
	k.paint(F.GOLD, 0.85).push(Vector3(0, 0.52, 0.45), Vector3(70, 0, 0)).cyl(0.09, 0.03, 0.01, 14).pop()
	k.pop()
	for i in 6:
		k.paint(F.GOLD, 0.8, 0.7).push(Vector3(-4.0 + i * 1.6, 4.2 + 0.3 * sin(i * 2.0), -4.4), Vector3(0, 0, i * 20)).prism(MeshKit.star(5, 0.28, 0.12), 0.09).pop()

	k = G._new(o, "angler_2")
	for i in 5:
		var a := PI + PI * i / 4.0
		_flag(k, Vector3(cos(a) * 4.5, 0, -1.0 + sin(a) * 4.1), 2.6, [CRAN, SKYE, F.HONEY][i % 3])
	k = G._new(o, "angler_3")                          # Wal taucht hinten auf
	k.push(Vector3(0, 0.1, -4.35))
	egg(k, Vector3(0, 0.75, 0), Vector3(2.1, 1.25, 1.05), Color("4d7fb5"), Vector3.ZERO, 0.8, 26)
	egg(k, Vector3(0, 0.42, 0.30), Vector3(1.85, 0.92, 0.95), Color("cfe3f2"), Vector3.ZERO, 0.8, 22)
	M.smile(k, Vector3(0, 0.75, 1.20), 0.7, 0.045, 0.20)
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 1.10, 1.15, 0.80), 0.17, Vector3(g * 0.4, 0, 1))
	for i in 9:
		var a := TAU * i / 9.0
		k.paint(Color("c8ecff"), 0.95, 0.4).tube([Vector3(0, 1.9, -0.1), Vector3(cos(a) * 0.25, 3.1, sin(a) * 0.25), Vector3(cos(a) * 0.80, 3.6, sin(a) * 0.80), Vector3(cos(a) * 1.20, 3.1, sin(a) * 1.20)], [0.10, 0.09, 0.08, 0.05], 6)
	k.pop()

	k = G._new(o, "skate_2")
	for g: float in [-1.0, 1.0]:
		for z: float in [-4.8, 2.7]:
			k.paint(W.IRON, 0.65).push(Vector3(g * 5.6, 0, z)).cyl(0.07, 3.3, 0.02, 8).pop()
			W.flake(k, Vector3(g * 5.6, 3.55, z), 0.34, F.GOLD, 0.0, 0.8)
		W.lights(k, Vector3(g * 5.6, 3.2, -4.8), Vector3(g * 5.6, 3.2, 2.7), 0.6, 18, 0.08)
	W.lights(k, Vector3(-5.6, 3.2, -4.8), Vector3(5.6, 3.2, -4.8), 0.5, 26, 0.08)
	k = G._new(o, "skate_3")                           # Eiskönigin aus Eis dreht hinten ihre Pirouette
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 3.6, 0.1, -4.75))
		W.shard(k, Vector3.ZERO, 2.4, 0.42, Vector3.ZERO, ICE)
		for i in 5:
			var a := TAU * i / 5.0
			W.shard(k, Vector3(cos(a) * 0.45, 0, sin(a) * 0.45), 1.1 + 0.4 * (i % 2), 0.22, Vector3(sin(a) * 20, 0, -cos(a) * 20), [ICE2, SKYE.lightened(0.3)][i % 2])
		k.pop()
	for i in 8:
		W.flake(k, Vector3(-4.2 + i * 1.2, 4.6 + 0.4 * sin(i * 2.1), -4.8), 0.34 + 0.12 * (i % 2), [SNOW, F.GOLD][i % 2], 0.0, 0.9)

	k = G._new(o, "polar_2")
	for g: float in [-1.0, 1.0]:                       # zwei kleine Eisbären schauen zu
		k.push(Vector3(g * 3.55, 0.08, 0.3), Vector3(0, -g * 42, 0))
		egg(k, Vector3(0, 0.45, 0), Vector3(0.46, 0.48, 0.40), Color("fdfaf2"), Vector3.ZERO, 0.12, 16)
		bear_head(k, Vector3(0, 1.12, 0.06), 0.42)
		k.paint([SKYE, F.HONEY][int(g > 0)], 0.1).push(Vector3(0, 0.80, 0.03)).torus(0.32, 0.085, 18, 7).pop()
		for s: float in [-1.0, 1.0]:
			egg(k, Vector3(s * 0.28, 0.12, 0.38), Vector3(0.17, 0.15, 0.22), Color("fdfaf2"), Vector3.ZERO, 0.12, 10)
		k.pop()
	k = G._new(o, "polar_3")                           # Mondbogen über dem Bären
	for i in 26:
		var a := lerpf(0.10, PI - 0.10, i / 25.0)
		k.paint([ICE, ICE2, SKYE.lightened(0.3)][i % 3], 0.92, 0.15).push(Vector3(-cos(a) * 3.7, 3.6 + sin(a) * 3.6, -3.2), Vector3(0, 0, -rad_to_deg(a))).rbox(Vector3(0.55, 0.40, 0.40), 0.10, 1).pop()
	for i in 7:
		var a := lerpf(0.35, PI - 0.35, i / 6.0)
		k.paint(F.GOLD, 0.8, 0.9).push(Vector3(-cos(a) * 4.35, 3.6 + sin(a) * 4.25, -3.2), Vector3(0, 0, i * 15)).prism(MeshKit.star(5, 0.32, 0.14), 0.10).pop()

	k = G._new(o, "snowtower_2")
	for g: float in [-1.0, 1.0]:
		snowman(k, Vector3(g * 2.75, 0.1, 0.45), 0.72, -g * 24.0, [SKYE, F.HONEY][int(g > 0)])
	k = G._new(o, "snowtower_3")                       # Lichterspirale um den Turm bis nach oben
	for g: float in [-1.0, 1.0]:
		k.paint(W.IRON, 0.65).push(Vector3(g * 3.4, 0, -3.4)).cyl(0.08, 7.2, 0.02, 8).pop()
		W.flake(k, Vector3(g * 3.4, 7.5, -3.4), 0.50, F.GOLD, 0.0, 0.9)
		W.lights(k, Vector3(g * 3.4, 7.0, -3.4), Vector3(g * 3.4, 2.4, 1.6), 0.5, 20, 0.08)
	W.lights(k, Vector3(-3.4, 7.0, -3.4), Vector3(3.4, 7.0, -3.4), 0.9, 24, 0.09)

	k = G._new(o, "skilift_2")
	for i in 4:                                        # Pinguine wedeln die Piste hinunter
		var t := 0.16 + i * 0.17
		k.push(Vector3(0.2 + 0.42 * (1.0 if i % 2 else -1.0), t * 4.72 + 0.02, -1.75 + (1.0 - pow(t, 1.35) * 0.80) * 2.92), Vector3(18, 26 * (1.0 if i % 2 else -1.0), 0))
		W.penguin(k, 0.62, [CRAN, F.HONEY, PINE, SKYE][i], 1.0)
		for g: float in [-1.0, 1.0]:
			k.paint([SKYE, CRAN][i % 2], 0.8).push(Vector3(g * 0.09, 0.0, 0.08)).rbox(Vector3(0.07, 0.025, 0.72), 0.01, 1).pop()
		k.pop()
	k = G._new(o, "skilift_3")                         # goldenes Gipfelkreuz aus Eis und Feuerwerkssterne
	W.flake(k, Vector3(0.2, 6.2, -1.75), 0.95, F.GOLD, 0.0, 0.9)
	k.paint(F.GOLD, 0.85).push(Vector3(0.2, 4.5, -1.75)).cyl(0.09, 1.2, 0.02, 8).pop()
	for i in 6:
		W.shard(k, Vector3(0.2 + cos(i * 1.05) * 0.5, 4.4, -1.75 + sin(i * 1.05) * 0.4), 1.0 + 0.3 * (i % 2), 0.18, Vector3(sin(i * 1.05) * 22, 0, -cos(i * 1.05) * 22), [ICE, ICE2][i % 2])

	k = G._new(o, "aurora_2")
	for i in 5:
		var a := PI + PI * i / 4.0
		k.push(Vector3(cos(a) * 4.45, 0, -1.0 + sin(a) * 4.0))
		W.shard(k, Vector3.ZERO, 2.2, 0.32, Vector3.ZERO, [ICE, SKYE.lightened(0.3)][i % 2])
		W.shard(k, Vector3(0.3, 0, 0.1), 1.2, 0.2, Vector3(0, 0, -16), ICE2)
		W.shard(k, Vector3(-0.3, 0, 0.1), 1.0, 0.2, Vector3(0, 0, 16), ICE2)
		k.pop()
	k = G._new(o, "aurora_3")
	for i in 14:
		var a := i * 2.4
		k.paint([Color("fff3c0"), Color("c9f5e2"), Color("dcc8ff")][i % 3], 0.8, 1.0).push(Vector3(cos(a) * (1.4 + 0.22 * i), 7.6 + 0.35 * sin(i * 1.7), -1.0 + sin(a) * (1.4 + 0.18 * i)), Vector3(0, i * 25, i * 15)).prism(MeshKit.star(5, 0.24 + 0.08 * (i % 2), 0.11), 0.08).pop()
	W.flake(k, Vector3(0, 8.4, -1.0), 0.8, SNOW, 0.0, 1.0)
