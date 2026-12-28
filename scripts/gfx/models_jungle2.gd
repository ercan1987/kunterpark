class_name ModelsJungle2
extends RefCounted
## Tempel der tausend Augen: der Stufentempel von außen, die Baumfrösche und die sieben Zimmer (j_… in HouseRooms).

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const W := preload("res://scripts/gfx/dress_jungle.gd")
const J := preload("res://scripts/gfx/models_jungle.gd")
const H := preload("res://scripts/gfx/models_house.gd")
const FROG := Color("7ccb4f")
const GLOW := Color("ffd45a")


static func add(o: Dictionary) -> void:
	_outside(o)
	_people(o)
	_rooms(o)
	_perches(o)
	_more(o)


## Steinauge im Mauerwerk, leuchtet sacht, schaut nach +z
static func eye(k: MeshKit, p: Vector3, r: float, c := GLOW, yaw := 0.0) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * r)
	k.paint(W.ROCK.lightened(0.10), 0.1).sph(Vector3(1.30, 0.86, 0.22), 18, 9)
	k.paint(Color("fff6d8"), 0.4, 0.25).push(Vector3(0, 0, 0.12)).sph(Vector3(0.98, 0.58, 0.18), 16, 8).pop()
	k.paint(c, 0.6, 0.55).push(Vector3(0, 0, 0.22)).sph(Vector3(0.46, 0.50, 0.12), 14, 8).pop()
	k.paint(W.DARK, 0.8).push(Vector3(0, 0, 0.30)).sph(Vector3(0.20, 0.32, 0.07), 11, 7).pop()
	k.paint(Color.WHITE, 0.8, 0.5).push(Vector3(0.10, 0.14, 0.36)).ball(0.06, 6).pop()
	k.pop()


static func _outside(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 4, W.ORA, W.RIVER)
	J.floor_(k, 5, 4)
	k.push(Vector3(0, 0, -1.0))
	for i in 4:                                        # Stufentempel
		var w := 8.6 - i * 1.75
		var y := i * 1.18
		k.push(Vector3(0, y + 0.05, -1.42 - i * 0.05))
		W.stones(k, Vector3.ZERO, Vector3(w, 1.18, 2.9 - i * 0.55), 2, int(w / 0.85), W.ROCK.lightened(0.02 * i))
		k.paint(W.ROCK.lightened(0.10), 0.1).push(Vector3(0, 1.18, 0)).rbox(Vector3(w + 0.20, 0.16, 3.08 - i * 0.55), 0.05, 1).pop()
		k.pop()
		var n: int = [0, 5, 3, 1][i]                   # die Augen
		for q in n:
			var x := (q - (n - 1) * 0.5) * 1.12
			eye(k, Vector3(x, y + 0.66, 0.08 - i * 0.30), [0, 0.30, 0.34, 0.50][i], [GLOW, Color("8fe3c0"), W.ORA][(q + i) % 3])
		for g: float in [-1.0, 1.0]:
			W.bush(k, Vector3(g * (w * 0.5 - 0.15), y + (1.26 if i < 3 else 1.2), -0.25 - i * 0.28), 0.62 - i * 0.05, [W.LEAFY, W.LEAF2][i % 2], [W.BLOOM, W.SUNNY, W.ORA, W.BLOOM][i])
	for g: float in [-1.0, 1.0]:                       # Tore: rechts hinein, links heraus
		k.push(Vector3(g * 3.45, 0, -0.35))
		for i in 3:
			k.paint(W.ROCK.darkened(0.05 * i), 0.1).push(Vector3(0, 0, -0.55 + i * 0.42)).prism(W._arch(1.06, 2.45), 0.44).pop()
		k.paint(Color("25302a"), 0.0).push(Vector3(0, 0, 0.30)).prism(W._arch(0.80, 2.05), 0.46).pop()
		k.push(Vector3(0, 2.62, 0.34))                 # Götterfratze über dem Tor
		W.mask(k, Vector3.ZERO, 0.52, [W.RIVER, W.ORA][int(g > 0)])
		k.pop()
		W.vine(k, Vector3(-1.05, 2.05, 0.52), Vector3(1.05, 2.05, 0.52), -0.42, 11, W.BLOOM, 0.13)
		k.pop()
		W.torch(k, Vector3(g * 2.2, 0.08, 0.55), 1.35)
	k.push(Vector3(0, 0.05, 0.38))                     # Stein mit Froschbild
	W.stones(k, Vector3.ZERO, Vector3(1.9, 0.95, 0.42), 1, 1, W.ROCK2.lightened(0.06))
	k.pop()
	k.push(Vector3(0, 1.0, 0.38))
	frog(k, 0.95, FROG, 1.0, W.ORA)
	k.pop()
	W.roof(k, Vector3(0, 4.85, -1.6), 1.75, 1.0, 14)
	var rail := []
	for i in 49:
		rail.push_back(ModelsMore.ghost_point(i / 48.0) + Vector3.UP * 0.1)
	k.paint(F.GOLD, 0.6).tube(rail, 0.06, 6, false)
	k.pop()
	o["temple_base"] = k
	k = MeshKit.new()                                  # Steinlore
	W.stones(k, Vector3(0, -0.10, 0), Vector3(1.04, 0.40, 1.02), 1, 2)
	for g: float in [-1.0, 1.0]:
		k.paint(W.TRUNK, 0.3)
		for z: float in [-0.32, 0.32]:
			k.push(Vector3(g * 0.46, -0.04, z), Vector3(0, 0, 90)).torus(0.12, 0.05, 14, 6).pop()
	k.paint(W.RIVER, 0.25).push(Vector3(0, 0.29, -0.04)).rbox(Vector3(1.0, 0.10, 0.84), 0.045, 2).pop()
	k.paint(W.ROCK, 0.1).push(Vector3(0, 0.62, -0.46), Vector3(-7, 0, 0)).rbox(Vector3(1.08, 0.68, 0.16), 0.07, 2).pop()
	eye(k, Vector3(0, 0.62, -0.58), 0.26, W.ORA, 180.0)
	k.paint(F.GOLD, 0.7).rod(Vector3(-0.48, 0.62, 0.42), Vector3(0.48, 0.62, 0.42), 0.035)
	for g: float in [-1.0, 1.0]:
		k.rod(Vector3(g * 0.48, 0.62, 0.42), Vector3(g * 0.48, 0.28, 0.46), 0.03)
		W.leaf(k, Vector3(g * 0.46, 0.90, -0.50), Vector3(-50, g * 60, 0), 0.36, 0.10, W.LEAF2, 0.4)
	o["temple_cart"] = k


## Baumfrosch, etwa 1.15 · s hoch, schaut nach +z. up: 0 Arme unten … 1 oben
static func frog(k: MeshKit, s: float, c := FROG, up := 0.0, cloth := Color(0, 0, 0, 0)) -> void:
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * s)
	var pale := Color("f2f4c0")
	J.egg(k, Vector3(0, 0.36, 0), Vector3(0.28, 0.32, 0.24), c, Vector3.ZERO, 0.4, 15)
	J.egg(k, Vector3(0, 0.32, 0.07), Vector3(0.22, 0.26, 0.20), pale, Vector3.ZERO, 0.4, 13)
	J.egg(k, Vector3(0, 0.80, 0.03), Vector3(0.40, 0.25, 0.30), c, Vector3.ZERO, 0.4, 19)
	J.egg(k, Vector3(0, 0.71, 0.07), Vector3(0.35, 0.17, 0.27), pale, Vector3.ZERO, 0.4, 16)
	k.paint(W.DARK, 0.4).tube([Vector3(-0.27, 0.79, 0.215), Vector3(-0.15, 0.725, 0.30), Vector3(0, 0.71, 0.335), Vector3(0.15, 0.725, 0.30), Vector3(0.27, 0.79, 0.215)], 0.013, 5)
	for g: float in [-1.0, 1.0]:
		J.egg(k, Vector3(g * 0.20, 1.02, 0.07), Vector3(0.155, 0.155, 0.14), c, Vector3.ZERO, 0.4, 13)
		k.paint(Color.WHITE, 0.4).push(Vector3(g * 0.20, 1.03, 0.14)).sph(Vector3(0.12, 0.125, 0.09), 12, 8).pop()
		J.egg(k, Vector3(g * 0.195, 1.03, 0.215), Vector3(0.058, 0.074, 0.03), W.DARK, Vector3.ZERO, 0.9, 10)
		k.paint(Color.WHITE, 0.9, 0.4).push(Vector3(g * 0.195 + 0.02, 1.062, 0.238)).ball(0.02, 6).pop()
		J.egg(k, Vector3(g * 0.28, 0.76, 0.20), Vector3(0.055, 0.035, 0.03), Color("f29a9a"), Vector3(0, g * 40, 0), 0.3, 8)
		k.paint(c, 0.4).tube([Vector3(g * 0.22, 0.20, 0.0), Vector3(g * 0.42, 0.32, 0.08), Vector3(g * 0.34, 0.06, 0.14)], [0.12, 0.10, 0.07], 9)
		var hand := Vector3(g * lerpf(0.34, 0.50, up), lerpf(0.28, 0.98, up), lerpf(0.24, 0.10, up))
		k.tube([Vector3(g * 0.22, 0.54, 0.05), Vector3(g * lerpf(0.36, 0.44, up), lerpf(0.40, 0.68, up), 0.12), hand], [0.075, 0.06, 0.05], 8)
		for q in 3:
			J.egg(k, hand + Vector3((q - 1) * 0.06, 0.045 * up, 0.03), Vector3(0.036, 0.036, 0.036), W.ORA, Vector3.ZERO, 0.4, 7)
			J.egg(k, Vector3(g * 0.36 + (q - 1) * 0.085, 0.035, 0.27), Vector3(0.05, 0.032, 0.06), W.ORA, Vector3.ZERO, 0.4, 7)
	if cloth.a > 0.0:                                  # Blütenkette
		for i in 11:
			var a := TAU * i / 11.0
			k.paint([cloth, W.SUNNY][i % 2], 0.3).push(Vector3(sin(a) * 0.235, 0.565 - 0.05 * cos(a), cos(a) * 0.215)).ball(0.05, 7).pop()
	k.pop()


static func _leafhat(k: MeshKit, y: float, r: float, c := W.LEAFY) -> void:
	for i in 7:
		W.leaf(k, Vector3(0, y, -0.02), Vector3(16, i * 360.0 / 7.0, 0), r, r * 0.30, c.lightened(0.07 * (i % 3)), 0.35)
	W.flower(k, Vector3(0, y + 0.02, -0.02), r * 0.36, W.BLOOM)


static func _drum(k: MeshKit, p: Vector3, r: float, h: float, c: Color) -> void:
	k.push(p)
	k.paint(W.TRUNK, 0.2).lathe([Vector2(0, 0), Vector2(r * 0.72, 0), Vector2(r * 0.80, h * 0.3), Vector2(r, h), Vector2(0, h)], 18)
	k.paint(Color("f1dfb4"), 0.3).push(Vector3(0, h, 0)).sph(Vector3(r * 0.97, r * 0.09, r * 0.97), 18, 5).pop()
	k.paint(c, 0.3).push(Vector3(0, h, 0)).torus(r, r * 0.09, 20, 6).pop()
	for i in 10:
		var a := TAU * i / 10.0
		k.paint([c, W.SUNNY][i % 2], 0.3).push(Vector3(cos(a) * r * 0.90, h * 0.56, sin(a) * r * 0.90), Vector3(0, -rad_to_deg(a), 0)).push(Vector3.ZERO, Vector3(45, 0, 0)).rbox(Vector3(0.06, r * 0.30, r * 0.30), 0.012, 1).pop().pop()
	k.pop()


static func snake(k: MeshKit, c: Color, c2: Color) -> void:      ## aufgerichtet auf dem Ringel, etwa 2 hoch
	for i in 3:
		k.paint(c.darkened(0.03 * i), 0.4).push(Vector3(0, 0.17 + i * 0.25, 0)).torus(0.62 - i * 0.12, 0.17, 28, 9).pop()
	k.tube([Vector3(0, 0.70, -0.28), Vector3(0, 1.05, -0.32), Vector3(0, 1.42, -0.08), Vector3(0, 1.66, 0.12)], [0.19, 0.18, 0.17, 0.20], 12)
	for i in 14:
		var a := TAU * i / 14.0
		k.paint([c2, W.SUNNY][i % 2], 0.4).push(Vector3(cos(a) * 0.76, 0.22, sin(a) * 0.76), Vector3(0, 90 - rad_to_deg(a), 45)).rbox(Vector3(0.13, 0.13, 0.06), 0.012, 1).pop()
	J.egg(k, Vector3(0, 1.76, 0.24), Vector3(0.34, 0.25, 0.40), c, Vector3.ZERO, 0.4, 18)
	J.egg(k, Vector3(0, 1.68, 0.30), Vector3(0.29, 0.17, 0.35), Color("f2f4c0"), Vector3.ZERO, 0.4, 15)
	for g: float in [-1.0, 1.0]:
		J.egg(k, Vector3(g * 0.19, 1.95, 0.30), Vector3(0.13, 0.13, 0.12), c, Vector3.ZERO, 0.4, 11)
		M.eye(k, Vector3(g * 0.19, 1.98, 0.38), 0.095)
	M.smile(k, Vector3(0, 1.72, 0.645), 0.15, 0.02, 0.05)
	k.paint(Color("e2494f"), 0.5).tube([Vector3(0, 1.64, 0.64), Vector3(0, 1.60, 0.82), Vector3(0.05, 1.62, 0.92)], [0.025, 0.02, 0.008], 5)


static func _people(o: Dictionary) -> void:
	var k := MeshKit.new()
	frog(k, 1.2, FROG, 1.0, W.BLOOM)
	o["jng_a"] = k
	k = MeshKit.new()                                  # mit Blätterhut
	frog(k, 1.2, Color("5bbfb4"), 0.0, W.ORA)
	_leafhat(k, 1.34, 0.46)
	o["jng_b"] = k
	k = MeshKit.new()                                  # Trommler mit Schlägeln
	frog(k, 1.25, Color("e2a640"), 0.55, W.RIVER)
	for g: float in [-1.0, 1.0]:
		k.paint(W.TRUNK, 0.3).rod(Vector3(g * 0.52, 0.84, 0.22), Vector3(g * 0.34, 0.92, 0.72), 0.028, 6)
		k.paint(F.CREAM, 0.3).push(Vector3(g * 0.34, 0.92, 0.74)).ball(0.08, 9).pop()
	o["jng_drum"] = k
	k = MeshKit.new()                                  # Affe mit goldener Banane
	J.ape(k, 1.35, 1.0, J.APE, false, W.BLOOM)
	W.banana(k, Vector3(0.0, 1.84, 0.12), Vector3(0, 0, 180), 1.0, F.GOLD.lightened(0.15))
	o["jng_ape"] = k
	k = MeshKit.new()
	snake(k, Color("7cc24e"), W.BLOOM)
	o["jng_snake"] = k
	k = MeshKit.new()                                  # Krokodil taucht auf, Mitte Kopf im Ursprung
	J.croc_head(k, Color("5fb56a"), 1.0)
	J.egg(k, Vector3(0, -0.10, -0.55), Vector3(0.52, 0.34, 0.80), Color("5fb56a"), Vector3.ZERO, 0.4, 17)
	_leafhat(k, 0.46, 0.34)
	o["jng_croc"] = k
	k = MeshKit.new()                                  # Steinwächter
	W.stones(k, Vector3.ZERO, Vector3(1.0, 0.95, 0.75), 2, 1)
	W.mask(k, Vector3(0, 1.60, 0.0), 0.80, W.ORA)
	for g: float in [-1.0, 1.0]:
		k.paint(W.ROCK, 0.1).push(Vector3(g * 0.66, 0.62, 0.12)).rbox(Vector3(0.28, 0.78, 0.34), 0.09, 2).pop().push(Vector3(g * 0.24, 0.10, 0.22)).rbox(Vector3(0.36, 0.22, 0.56), 0.08, 2).pop()
	o["jng_guard"] = k
	k = MeshKit.new()                                  # Auge, das mitschaut
	k.paint(Color("fff6d8"), 0.4, 0.45).sph(Vector3(0.36, 0.36, 0.30), 18, 12)
	k.paint(GLOW, 0.6, 0.8).push(Vector3(0, 0, 0.18)).sph(Vector3(0.20, 0.22, 0.14), 14, 9).pop()
	k.paint(W.DARK, 0.9).push(Vector3(0, 0, 0.29)).sph(Vector3(0.09, 0.15, 0.05), 11, 7).pop()
	k.paint(Color.WHITE, 0.9, 0.6).push(Vector3(0.06, 0.08, 0.31)).ball(0.03, 6).pop()
	o["jng_eye"] = k
	k = MeshKit.new()
	W.mask(k, Vector3.ZERO, 0.62, W.RIVER)
	o["jng_mask"] = k
	k = MeshKit.new()                                  # Tukan im Flug
	J.toucan(k, Color("3c4452"), F.CREAM, [W.SUNNY, W.ORA, Color("d94b4b")])
	for g: float in [-1.0, 1.0]:
		k.paint(Color("4f5a6c"), 0.35).push(Vector3(g * 0.70, 0.32, 0.05), Vector3(0, g * 14, g * 16)).sph(Vector3(0.58, 0.06, 0.28), 13, 6).pop()
	o["jng_toucan"] = k
	k = MeshKit.new()                                  # Glühwürmchen
	k.paint(Color("f3ff9a"), 0.6, 2.0).push(Vector3(0, 0, -0.10)).sph(Vector3(0.13, 0.12, 0.16), 11, 7).pop()
	k.paint(W.DARK, 0.4).push(Vector3(0, 0.02, 0.10)).ball(0.09, 9).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(Color("e4fbff"), 0.9, 0.3).push(Vector3(g * 0.15, 0.13, 0), Vector3(0, 0, g * 24)).sph(Vector3(0.15, 0.015, 0.08), 8, 4).pop()
		M.eye(k, Vector3(g * 0.045, 0.06, 0.17), 0.035)
	o["jng_glow"] = k
	k = MeshKit.new()                                  # Eule
	J.egg(k, Vector3(0, 0.50, 0), Vector3(0.42, 0.52, 0.36), Color("9b7bb8"), Vector3.ZERO, 0.2, 17)
	J.egg(k, Vector3(0, 0.40, 0.10), Vector3(0.31, 0.38, 0.29), Color("e6d6ee"), Vector3.ZERO, 0.2, 14)
	for g: float in [-1.0, 1.0]:
		J.egg(k, Vector3(g * 0.17, 0.76, 0.24), Vector3(0.20, 0.20, 0.12), F.CREAM, Vector3.ZERO, 0.2, 13)
		k.paint(GLOW, 0.6, 0.8).push(Vector3(g * 0.16, 0.76, 0.33)).sph(Vector3(0.12, 0.12, 0.05), 12, 7).pop()
		k.paint(W.DARK, 0.9).push(Vector3(g * 0.155, 0.76, 0.37)).sph(Vector3(0.06, 0.07, 0.03), 9, 6).pop()
		k.paint(Color("9b7bb8"), 0.2).push(Vector3(g * 0.24, 0.96, 0.02), Vector3(0, 0, -g * 20)).lathe([Vector2(0.10, 0), Vector2(0, 0.24)], 7).pop()
		k.push(Vector3(g * 0.42, 0.46, 0), Vector3(0, 0, g * 10)).sph(Vector3(0.09, 0.36, 0.24), 11, 8).pop()
	k.paint(W.ORA, 0.4).push(Vector3(0, 0.66, 0.37), Vector3(110, 0, 0)).lathe([Vector2(0.055, 0), Vector2(0, 0.14)], 7).pop()
	o["jng_owl"] = k
	k = MeshKit.new()                                  # Goldmünze
	k.paint(F.GOLD, 0.85, 0.25).push(Vector3(0, 0, -0.03), Vector3(90, 0, 0)).cyl(0.17, 0.06, 0.02, 18).pop()
	k.paint(F.GOLD.lightened(0.3), 0.8, 0.3)
	for z: float in [0.032, -0.032]:
		k.push(Vector3(0, 0, z)).prism(MeshKit.star(5, 0.11, 0.05), 0.02).pop()
	o["jng_coin"] = k
	k = MeshKit.new()                                  # Wasserstreifen, Länge 1 nach unten
	k.paint(J.FOAM, 0.8, 0.5).sph(Vector3(0.07, 0.42, 0.05), 7, 6)
	o["jng_drop"] = k
	for gold in 2:
		k = MeshKit.new()
		k.push(Vector3(0, -0.88, 0), Vector3.ZERO, Vector3.ONE * 1.02)
		var c := FROG if gold == 0 else Color("f0b53a")
		J.egg(k, Vector3(0, 0.80, 0.03), Vector3(0.40, 0.25, 0.30), c, Vector3.ZERO, 0.4, 18)
		J.egg(k, Vector3(0, 0.71, 0.07), Vector3(0.35, 0.17, 0.27), Color("f2f4c0") if gold == 0 else Color("fff0b0"), Vector3.ZERO, 0.4, 15)
		k.paint(W.DARK, 0.4).tube([Vector3(-0.27, 0.79, 0.215), Vector3(-0.15, 0.725, 0.30), Vector3(0, 0.71, 0.335), Vector3(0.15, 0.725, 0.30), Vector3(0.27, 0.79, 0.215)], 0.013, 5)
		for g: float in [-1.0, 1.0]:
			J.egg(k, Vector3(g * 0.20, 1.02, 0.07), Vector3(0.155, 0.155, 0.14), c, Vector3.ZERO, 0.4, 12)
			k.paint(Color.WHITE, 0.4).push(Vector3(g * 0.20, 1.03, 0.14)).sph(Vector3(0.12, 0.125, 0.09), 11, 7).pop()
			J.egg(k, Vector3(g * 0.195, 1.03, 0.215), Vector3(0.058, 0.074, 0.03), W.DARK, Vector3.ZERO, 0.9, 9)
			for q in 3:
				J.egg(k, Vector3(g * 0.34 + (q - 1) * 0.06, 0.62, 0.26), Vector3(0.04, 0.05, 0.04), W.ORA, Vector3.ZERO, 0.4, 7)
		if gold:
			for i in 4:
				k.paint(Color("fff0b0"), 0.6, 1.4).push(Vector3(cos(i * TAU / 4 + 0.7) * 0.50, 0.9 + sin(i * TAU / 4 + 0.7) * 0.42, 0)).prism(MeshKit.star(4, 0.08, 0.028), 0.03).pop()
		k.pop()
		o["jng_peek%d" % gold] = k


# --- Zimmer ------------------------------------------------------------------------------------------------------------------

static func _blocks(k: MeshKit, c: Color, moss := true) -> void:            ## Mauerfugen und Moos
	for g: float in [-1.0, 1.0]:
		k.paint(c, 0.1)
		for y in 4:
			H._flat(k, Vector3(g * 4.90, 1.75 + y * 0.85, 7.0), Vector3(0.03, 0.05, 14.0))
			for z in 9:
				H._flat(k, Vector3(g * 4.90, 2.17 + y * 0.85, 0.8 + z * 1.55 + 0.75 * (y % 2)), Vector3(0.03, 0.85, 0.05))
		if moss:
			for i in 9:
				k.paint(W.MOSS.darkened(0.05 * (i % 3)), 0.05).push(Vector3(g * 4.88, 0.35 + 3.6 * fposmod(i * 0.37 + 0.2 * g, 1.0), 0.9 + i * 1.45)).sph(Vector3(0.05, 0.20 + 0.07 * (i % 3), 0.42), 9, 5).pop()


static func _hang(k: MeshKit, n: int, seed_: float, bloom := W.BLOOM) -> void:      ## Lianen von der Decke
	for i in n:
		var p := Vector3(sin(i * 12.9 + seed_) * 4.6, 5.0, fposmod(i * 3.77 + seed_, 13.2) + 0.4)
		if absf(p.x) < 1.6:
			p.x = 2.0 * signf(p.x + 0.01)
		W.vine(k, p, p - Vector3(0.1 * sin(i), 0.9 + 0.9 * absf(sin(i * 2.3)), 0), 0.0, 6, bloom, 0.12)


static func _column(k: MeshKit, p: Vector3, h := 5.0, c := W.ROCK) -> void:
	for i in 6:
		k.paint(c.darkened(0.05 * (i % 2)), 0.1).push(p + Vector3(0, i * h / 6.0, 0)).cyl(0.40 + 0.03 * (i % 2), h / 6.0 - 0.01, 0.04, 12).pop()
	for y: float in [0.0, h - 0.30]:
		k.paint(c.lightened(0.08), 0.1).push(p + Vector3(0, y + 0.15, 0)).rbox(Vector3(1.05, 0.30, 1.05), 0.06, 1).pop()


static func _gold(k: MeshKit, p: Vector3, r: float, seed_: float) -> void:     ## Haufen aus Münzen und Edelsteinen
	k.paint(F.GOLD.darkened(0.06), 0.7, 0.10).push(p).sph(Vector3(r, r * 0.52, r), 18, 8).pop()
	for i in int(26 * r):
		var a := i * 2.4 + seed_
		var q := sqrt(fposmod(i * 0.618, 1.0)) * r * 0.96
		var y := r * 0.52 * sqrt(maxf(0.0, 1.0 - q * q / (r * r)))
		k.paint(F.GOLD.lightened(0.12 * (i % 3)), 0.8, 0.16).push(p + Vector3(cos(a) * q, y, sin(a) * q), Vector3(20 * sin(i * 1.3), i * 40, 20 * cos(i * 2.1))).cyl(0.13, 0.035, 0.01, 11).pop()
	for i in 4:
		var a := i * 1.7 + seed_
		k.paint([W.BLOOM, W.RIVER, Color("8a6be0"), W.LEAF2][i], 0.95, 0.35).push(p + Vector3(cos(a) * r * 0.62, r * 0.42, sin(a) * r * 0.62), Vector3(14, i * 50, 10)).lathe([Vector2(0, -0.14), Vector2(0.16, 0.04), Vector2(0.10, 0.13), Vector2(0, 0.13)], 7).pop()


static func _lily(k: MeshKit, p: Vector3, r: float, bloom := Color(0, 0, 0, 0)) -> void:
	k.paint(W.LEAF2, 0.35).push(p).lathe([Vector2(0, -0.01), Vector2(r * 0.94, -0.01), Vector2(r * 1.03, 0.09), Vector2(r * 0.99, 0.10), Vector2(r * 0.92, 0.03), Vector2(0, 0.03)], 20).pop()
	if bloom.a > 0.0:
		W.flower(k, p + Vector3(r * 0.62, 0.05, 0), r * 0.42, bloom)


static func _rooms(o: Dictionary) -> void:
	var wall := Color("a3a78c")
	var opt := {"frame": F.GOLD}
	# 1. Augenhalle
	var k := H._shell([wall, wall.lightened(0.05), W.ROCK2, Color("bcb698"), Color("a9a386"), Color("6f7660")], opt)
	_blocks(k, W.ROCK2.darkened(0.12))
	H._carpet(k, "j_hall", W.BLOOM, W.SUNNY)
	H._rail(k, "j_hall", F.GOLD)
	for i in 15:
		for g: float in [-1.0, 1.0]:
			eye(k, Vector3(g * 4.86, 1.75 + 1.05 * (i % 3), 0.95 + i * 0.86), 0.20 + 0.05 * ((i + int(g > 0)) % 3), [GLOW, Color("8fe3c0"), W.ORA, Color("f2a0c0")][(i + int(g > 0)) % 4], -g * 90.0)
	for i in 3:
		for g: float in [-1.0, 1.0]:
			_column(k, Vector3(g * 4.15, 0, 2.6 + i * 4.3))
			W.torch(k, Vector3(g * 3.55, 0, 2.9 + i * 4.3), 1.7)
	_hang(k, 16, 0.0)
	o["room_j_hall"] = k
	# 2. Trommelkammer
	k = H._shell([Color("b9714f"), Color("c47c58"), W.TRUNK, Color("e0c08a"), Color("cfac74"), Color("7a4a38")], opt)
	H._carpet(k, "j_drum", W.RIVER, W.SUNNY)
	H._rail(k, "j_drum", F.GOLD)
	for e: Array in [[Vector3(3.2, 0, 5.0), 0.62, 0.85, W.RIVER], [Vector3(3.6, 0, 7.6), 0.85, 1.15, W.ORA], [Vector3(-3.3, 0, 6.6), 0.70, 0.95, W.BLOOM], [Vector3(-3.6, 0, 9.4), 0.90, 1.25, W.SUNNY], [Vector3(3.4, 0, 11.2), 0.66, 0.9, W.LEAF2]]:
		_drum(k, e[0], e[1], e[2], e[3])
	for i in 6:
		for g: float in [-1.0, 1.0]:                   # Zackenfries und Masken
			for q in 2:
				k.paint([W.SUNNY, W.RIVER, F.CREAM][(i + q) % 3], 0.2).push(Vector3(g * 4.89, 1.65 + q * 2.55, 1.2 + i * 2.3 + q * 1.1), Vector3(45, 0, 0)).rbox(Vector3(0.06, 0.62, 0.62), 0.02, 1).pop()
			if i % 2 == 0:
				W.mask(k, Vector3(g * 4.80, 2.95, 2.3 + i * 2.3), 0.66, [W.ORA, W.LEAF2, W.BLOOM][(i / 2 + int(g > 0)) % 3], -g * 90.0)
	for i in 4:
		W.torch(k, Vector3([-4.2, 4.2][i % 2], 0, [2.6, 3.0, 12.2, 12.8][i]), 1.7)
		W.lantern(k, Vector3([-1.7, 1.7][i % 2], 4.35, 2.4 + i * 3.0), 1.8)
	o["room_j_drum"] = k
	# 3. Schatzkammer
	k = H._shell([Color("8d7a9c"), Color("9886a8"), Color("6d5a80"), Color("cdb98a"), Color("bba677"), Color("55466a")], opt)
	_blocks(k, Color("6d5a80"), false)
	H._carpet(k, "j_gold", Color("8a4a9c"), F.GOLD)
	H._rail(k, "j_gold", F.GOLD)
	for e: Array in [[Vector3(3.6, 0, 5.0), 1.25], [Vector3(-3.7, 0, 7.6), 1.35], [Vector3(3.7, 0, 10.6), 1.15], [Vector3(-3.6, 0, 3.0), 0.9], [Vector3(-3.7, 0, 12.0), 0.95]]:
		_gold(k, e[0], e[1], (e[0] as Vector3).z)
	for e: Array in [[Vector3(3.9, 0, 7.6), -100.0, W.BLOOM], [Vector3(-4.0, 0, 5.1), 96.0, W.RIVER]]:        # offene Truhen
		k.push(e[0], Vector3(0, e[1], 0))
		k.paint(W.TRUNK, 0.3).push(Vector3(0, 0.40, 0)).rbox(Vector3(1.5, 0.8, 0.95), 0.07, 2).pop().push(Vector3(0, 1.10, -0.52), Vector3(-62, 0, 0)).rbox(Vector3(1.5, 0.16, 0.95), 0.07, 2).pop()
		k.paint(F.GOLD, 0.8)
		for x: float in [-0.55, 0.55]:
			k.push(Vector3(x, 0.40, 0)).rbox(Vector3(0.14, 0.84, 1.0), 0.03, 1).pop()
		_gold(k, Vector3(0, 0.74, 0), 0.50, 1.0)
		k.pop()
	for i in 4:
		for g: float in [-1.0, 1.0]:                   # Sonnenscheiben
			k.push(Vector3(g * 4.86, 3.3, 1.9 + i * 3.4), Vector3(0, -g * 90, 0))
			k.paint(F.GOLD, 0.8, 0.12).push(Vector3.ZERO, Vector3(90, 0, 0)).cyl(0.46, 0.08, 0.02, 24).pop()
			for q in 12:
				k.push(Vector3(cos(TAU * q / 12) * 0.62, sin(TAU * q / 12) * 0.62, 0.03), Vector3(0, 0, rad_to_deg(TAU * q / 12) - 90)).lathe([Vector2(0.09, 0), Vector2(0, 0.24)], 6).pop()
			M.eye(k, Vector3(-0.15, 0.08, 0.09), 0.07)
			M.eye(k, Vector3(0.15, 0.08, 0.09), 0.07)
			M.smile(k, Vector3(0, -0.10, 0.10), 0.16, 0.022, 0.0)
			k.pop()
	o["room_j_gold"] = k
	# 4. Seerosengrotte
	k = H._shell([Color("5f9c8c"), Color("69a797"), Color("3f7a70"), Color("4aa99c"), Color("449f93"), Color("2f5f58")], opt)
	_blocks(k, Color("4a8577"))
	H._carpet(k, "j_pond", W.THATCH, W.TRUNK, 2.2)
	H._rail(k, "j_pond", F.GOLD)
	for g: float in [-1.0, 1.0]:
		k.paint(Color("54cbb8"), 0.95, 0.30).lit(0.9)
		H._flat(k, Vector3(g * 3.25, 0.05, 7.0), Vector3(3.3, 0.08, 13.7))
		for i in 7:
			_lily(k, Vector3(g * (2.55 + 1.3 * absf(sin(i * 2.3 + g))), 0.11, 1.4 + i * 1.85), 0.52 + 0.14 * (i % 3), [W.BLOOM, Color(0, 0, 0, 0), W.SUNNY][i % 3])
		for i in 5:
			for q in 4:                                # Schilf
				var p := Vector3(g * (4.45 + 0.1 * q), 0.05, 2.0 + i * 2.6 + q * 0.16)
				k.paint(W.LEAF2.darkened(0.06 * q), 0.2).tube([p, p + Vector3(0.05 * sin(q), 1.1 + 0.25 * q, 0), p + Vector3(0.18 * sin(q * 2.0), 1.7 + 0.25 * q, 0)], [0.045, 0.04, 0.01], 5)
			k.paint(W.TRUNK, 0.2).push(Vector3(g * 4.4, 1.75, 2.1 + i * 2.6)).sph(Vector3(0.09, 0.28, 0.09), 9, 6).pop()
	_hang(k, 18, 2.0, W.SUNNY)
	o["room_j_pond"] = k
	# 5. Schlangengalerie
	k = H._shell([Color("8fae6a"), Color("9ab975"), Color("5f8a4a"), Color("d6cba0"), Color("c6ba8d"), Color("50703f")], opt)
	_blocks(k, Color("6f9450"))
	H._carpet(k, "j_snake", W.ORA, W.SUNNY)
	H._rail(k, "j_snake", F.GOLD)
	for i in 4:
		for g: float in [-1.0, 1.0]:                   # Säulen, um jede ringelt sich eine bunte Schlange
			var p := Vector3(g * 3.75, 0, 2.2 + i * 3.25)
			_column(k, p)
			var c: Color = [Color("7cc24e"), W.ORA, W.RIVER, W.BLOOM][(i + int(g > 0) * 2) % 4]
			var pts := []
			for q in 34:
				var a := q * 0.55 * g
				pts.push_back(p + Vector3(cos(a) * 0.56, 0.5 + q * 0.105, sin(a) * 0.56))
			k.paint(c, 0.4).tube(pts, 0.135, 8)
			for q in range(2, 33, 3):
				var a: float = q * 0.55 * g
				k.paint(W.SUNNY if q % 2 else F.CREAM, 0.4).push(p + Vector3(cos(a) * 0.685, 0.5 + q * 0.105, sin(a) * 0.685), Vector3(0, 90 - rad_to_deg(a), 45)).rbox(Vector3(0.10, 0.10, 0.04), 0.01, 1).pop()
			var h: Vector3 = pts[-1] + Vector3(-g * 0.35, 0.05, -0.1)
			J.egg(k, h, Vector3(0.22, 0.17, 0.27), c, Vector3(0, -g * 60 + 180, 0), 0.4, 13)
			for s: float in [-1.0, 1.0]:
				M.eye(k, h + Vector3(-g * 0.10 + s * 0.09, 0.13, -0.16 + s * g * 0.08), 0.065, Vector3(-g * 0.7, 0, -1))
	_hang(k, 14, 1.0)
	for i in 3:
		W.lantern(k, Vector3(0.0, 4.4, 2.8 + i * 3.9), 1.7)
	o["room_j_snake"] = k
	# 6. Glühwürmchennacht
	k = H._shell([Color("2f5560"), Color("355d68"), Color("24454d"), Color("4f7a52"), Color("47704b"), Color("1c3440")], {"frame": F.GOLD, "sky": true})
	H._carpet(k, "j_glow", Color("8c7a54"), Color("6a5c40"), 1.7)
	H._rail(k, "j_glow", F.GOLD)
	for i in 8:
		var g := 1.0 if i % 2 else -1.0
		var p := Vector3(g * (3.2 + 0.7 * absf(sin(i * 1.7))), 0, 1.5 + i * 1.6)
		k.paint(Color("4c4a44"), 0.1).tube([p, p + Vector3(0.1 * sin(i), 2.2, 0), p + Vector3(-0.12 * sin(i), 5.0, 0)], [0.42, 0.28, 0.24], 11)
		for q in 4:
			k.paint(Color("3a6e52").lightened(0.05 * (q % 2)), 0.08).push(p + Vector3(sin(q * 1.6) * 0.75, 4.55 + 0.12 * q, cos(q * 1.6) * 0.75)).sph(Vector3(0.85, 0.42, 0.85), 11, 6).pop()
		for q in 5:                                    # Leuchtpilze
			var c := [Color("7ff0d8"), Color("c8a0ff"), Color("ffe08a")][(i + q) % 3] as Color
			var m := p + Vector3(cos(q * 1.4) * (0.55 + 0.1 * q), 0, sin(q * 1.4) * (0.55 + 0.1 * q))
			k.paint(F.CREAM, 0.3).push(m).cyl(0.05, 0.22 + 0.06 * q, 0.01, 7).pop()
			k.paint(c, 0.5, 1.1).push(m + Vector3(0, 0.21 + 0.06 * q, 0)).lathe([Vector2(0.19, 0), Vector2(0.15, 0.10), Vector2(0, 0.16)], 11).pop()
	for i in 46:
		k.paint([Color("f3ff9a"), Color("fff3c0")][i % 2], 0.5, 1.7).push(Vector3(sin(i * 12.9) * 4.6, 2.2 + 2.6 * fposmod(i * 0.37, 1.0), fposmod(i * 3.77, 13.4) + 0.3)).ball(0.035 + 0.012 * (i % 3), 6).pop()
	for i in 6:
		W.bush(k, Vector3([-4.2, 4.3][i % 2], 0, 2.6 + i * 1.9), 0.9, Color("3f7a58"), [Color("9fd0ff"), Color("e0a0ff")][i % 2])
	k.push(Vector3(-4.7, 3.5, 10.6), Vector3(0, 90, 0))
	k.paint(Color("fff4cc"), 0.3, 1.5).push(Vector3(0, 0, 0.1)).sph(Vector3(0.85, 0.85, 0.12), 24, 14).pop()
	k.pop()
	o["room_j_glow"] = k
	# 7. Wasserfallhalle
	k = H._shell([Color("8fa08c"), Color("99aa96"), Color("6f826e"), Color("5cc2bd"), Color("55b8b4"), Color("5c6e5e")], opt)
	_blocks(k, Color("76886f"))
	H._carpet(k, "j_fall", W.THATCH, W.TRUNK, 2.2)
	H._rail(k, "j_fall", F.GOLD)
	for g: float in [-1.0, 1.0]:
		k.paint(Color("62d6d2"), 0.95, 0.35).lit(0.9)
		H._flat(k, Vector3(g * 3.25, 0.05, 7.0), Vector3(3.3, 0.08, 13.7))
		for i in 3:                                    # Fälle aus Maskenmäulern
			var z := 2.6 + i * 4.3
			k.paint(W.ROCK, 0.1).push(Vector3(g * 4.55, 4.2, z)).rbox(Vector3(0.9, 0.9, 2.1), 0.12, 2).pop()
			W.mask(k, Vector3(g * 4.05, 4.15, z), 0.55, [W.ORA, W.SUNNY, W.BLOOM][i], -g * 90.0)
			k.paint(Color("8ce6e4"), 0.9, 0.35).push(Vector3(g * 4.42, 1.95, z)).rbox(Vector3(0.10, 3.8, 1.5), 0.04, 1).pop()
			for q in 11:
				k.paint([J.FOAM, Color("b8f2ee")][q % 2], 0.8, 0.5).push(Vector3(g * 4.33, 0.6 + 2.9 * fposmod(q * 0.37, 1.0), z - 0.65 + q * 0.13)).sph(Vector3(0.05, 0.55, 0.05), 7, 5).pop()
			for q in 8:
				k.paint(J.FOAM, 0.4, 0.3).push(Vector3(g * (4.15 - 0.18 * (q % 3)), 0.14, z - 0.75 + q * 0.21)).ball(0.17 + 0.05 * (q % 3), 8).pop()
			_lily(k, Vector3(g * 2.7, 0.11, z + 2.1), 0.6, [W.BLOOM, W.SUNNY, W.ORA][i])
	_hang(k, 12, 3.0)
	o["room_j_fall"] = k


static func _perches(o: Dictionary) -> void:       ## hoch versteckte Frösche hängen an einer Liane
	for id: String in HouseRooms.LIST:
		if HouseRooms.LIST[id].kind != "temple":
			continue
		for p: Vector3 in HouseRooms.LIST[id].peek:
			if p.y > 2.3:
				W.vine(o["room_" + id], Vector3(p.x, 5.0, p.z - 0.12), p + Vector3(0, 0.05, -0.12), 0.0, 8, W.BLOOM, 0.13)


static func _more(o: Dictionary) -> void:
	var k := G._new(o, "temple_2")
	for g: float in [-1.0, 1.0]:                       # zwei Froschwächter mit Speer aus Bambus und Blüte
		k.push(Vector3(g * 4.45, 0.05, 2.25), Vector3(0, -g * 18, 0))
		W.stones(k, Vector3.ZERO, Vector3(0.95, 0.45, 0.85), 1, 1)
		k.push(Vector3(0, 0.45, 0))
		frog(k, 1.15, [FROG, Color("5bbfb4")][int(g > 0)], 0.0, W.BLOOM)
		_leafhat(k, 1.28, 0.42)
		k.pop()
		W.bamboo(k, Vector3(g * 0.44, 0.45, 0.22), Vector3(g * 0.44, 2.5, 0.22), 0.045)
		W.flower(k, Vector3(g * 0.44, 2.5, 0.22), 0.22, W.SUNNY)
		k.pop()
	k = G._new(o, "temple_3")                          # das große goldene Auge schwebt über dem Tempel
	k.push(Vector3(0, 7.15, -2.6))
	eye(k, Vector3.ZERO, 1.05, W.RIVER)
	eye(k, Vector3.ZERO, 1.05, W.RIVER, 180.0)
	for i in 16:
		var a := TAU * i / 16.0
		k.paint(F.GOLD, 0.8, 0.5).push(Vector3(cos(a) * 1.62, sin(a) * 1.22, 0), Vector3(0, 0, rad_to_deg(a) - 90)).lathe([Vector2(0.13, 0), Vector2(0, 0.52 + 0.2 * (i % 2))], 7).pop()
	k.pop()
	k.paint(F.GOLD, 0.8).push(Vector3(0, 5.6, -2.6)).cyl(0.09, 0.75, 0.02, 9).pop()
