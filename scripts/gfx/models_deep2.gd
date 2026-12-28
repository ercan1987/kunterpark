class_name ModelsDeep2
extends RefCounted
## Versunkenes Schiff: das Wrack von außen, die Krebse und die sieben Zimmer (u_… in HouseRooms). Dazu die Umbauten aller Unterwasserbahnen.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const W := preload("res://scripts/gfx/dress_deep.gd")
const D := preload("res://scripts/gfx/models_deep.gd")
const H := preload("res://scripts/gfx/models_house.gd")
const PLANK := Color("b88a62")


static func add(o: Dictionary) -> void:
	_outside(o)
	_people(o)
	_rooms(o)
	_perches(o)
	_more(o)


# --- Das Wrack -----------------------------------------------------------------------------------------------------

static func _outside(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 4, M.TEAL, M.CORAL)
	D.floor_(k, 5, 4)
	k.push(Vector3(0, 0, -1.0))
	for q in 7:                                        # Bordwand: Planken, zum Bug (links) hochgezogen, bauchig
		for i in 12:
			var u := (i + 0.5) / 12.0
			var x := lerpf(-4.65, 4.65, u)
			var y := 0.28 + q * 0.44
			if absf(absf(x) - 3.45) < 0.98 and y < 2.35:      # die beiden Lecks
				continue
			var lift := 0.55 * pow(maxf(0.0, -x / 4.65), 3.0) + 0.28 * pow(maxf(0.0, x / 4.65), 3.0)
			k.paint(PLANK.lerp([W.DRIFT, W.TEAL][q % 2], 0.10 + 0.10 * sin(i * 1.7 + q * 2.3)).darkened(0.05 * ((i + q) % 3)), 0.15).push(Vector3(x, y + lift * y / 3.2, -0.42 + 0.22 * sin(y / 3.2 * PI)), Vector3(-10 + q * 4, 0, -lift * 6 * signf(-x))).rbox(Vector3(0.80, 0.41, 0.22), 0.05, 1).pop()
	k.paint(PLANK.darkened(0.22), 0.1).push(Vector3(0, 1.55, -1.75)).rbox(Vector3(8.7, 3.0, 2.2), 0.3, 2).pop()          # Schiffsbauch dahinter
	var rail := []
	for i in 25:
		var u := i / 24.0
		var x := lerpf(-4.85, 4.75, u)
		rail.push_back(Vector3(x, 3.38 + 0.75 * pow(maxf(0.0, -x / 4.65), 3.0) + 0.35 * pow(maxf(0.0, x / 4.65), 3.0), -0.32))
	k.paint(W.CORAL, 0.35).tube(rail, 0.13, 8)
	k.paint(W.GOLD, 0.6).tube(rail.map(func(p: Vector3) -> Vector3: return p + Vector3(0, -0.34, 0.12)), 0.055, 6)
	for i in range(1, 24, 2):                          # Reling
		k.paint(W.PEARL, 0.3).push(rail[i]).lathe([Vector2(0.075, 0), Vector2(0.045, 0.12), Vector2(0.075, 0.26), Vector2(0.045, 0.42), Vector2(0, 0.42)], 8).pop()
	k.paint(W.CORAL, 0.35).tube(rail.map(func(p: Vector3) -> Vector3: return p + Vector3(0, 0.46, 0)), 0.07, 7)
	for g: float in [-1.0, 1.0]:                       # Lecks: rechts hinein, links heraus, rundherum gesplitterte Planken
		k.push(Vector3(g * 3.45, 0, -0.12))
		k.paint(Color("20354f"), 0.0).push(Vector3(0, 0, 0.06)).prism(W._arch(0.92, 2.22), 0.40).pop()
		for i in 11:
			var a := PI * i / 10.0
			k.paint(PLANK.lightened(0.05 * (i % 3)), 0.15).push(Vector3(cos(a) * 1.0, 1.32 + sin(a) * 1.02, 0.30), Vector3(0, 0, rad_to_deg(a) + 90 + 9 * sin(i * 2.7))).rbox(Vector3(0.24, 0.62 + 0.14 * sin(i * 1.9), 0.14), 0.04, 1).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(PLANK.darkened(0.08), 0.15).push(Vector3(s * 1.0, 0.66, 0.30), Vector3(0, 0, s * 3)).rbox(Vector3(0.24, 1.34, 0.16), 0.04, 1).pop()
		W.starfish(k, Vector3(0.05, 2.62, 0.42), 0.32, [W.CORAL, W.SUNNY][int(g > 0)], Vector3(0, 0, 12), true)
		W.lantern(k, Vector3(g * 1.28, 2.05, 0.62), 1.15, [W.PINK, W.AQUA][int(g > 0)])
		k.pop()
	k.push(Vector3(3.35, 3.55, -1.65))                 # Heckaufbau mit drei Fenstern
	k.paint(PLANK.lightened(0.06), 0.15).push(Vector3(0, 0.75, 0)).rbox(Vector3(2.5, 1.7, 2.0), 0.14, 2).pop()
	k.paint(W.GOLD, 0.6).push(Vector3(0, 1.62, 0)).rbox(Vector3(2.75, 0.16, 2.25), 0.06, 2).pop()
	for i in 3:
		W.porthole(k, Vector3(-0.78 + i * 0.78, 0.72, 1.02), 0.27)
	for i in 6:
		k.paint([W.CORAL, W.PEARL][i % 2], 0.3).push(Vector3(-1.1 + i * 0.44, 1.86, 1.0)).lathe([Vector2(0.10, -0.18), Vector2(0.06, 0.0), Vector2(0.10, 0.20), Vector2(0, 0.22)], 8).pop()
	W.lantern(k, Vector3(1.05, 2.35, 0.85), 1.7, W.SUNNY)
	k.paint(W.GOLD, 0.6).tube([Vector3(1.05, 1.6, 0.55), Vector3(1.05, 2.6, 0.5), Vector3(1.05, 2.82, 0.70), Vector3(1.05, 2.72, 0.85)], 0.04, 6)
	k.pop()
	k.push(Vector3(-0.6, 3.1, -1.6), Vector3(0, 0, 9)) # schiefer Mast mit Krähennest und zerrissenem Segel
	k.paint(W.DRIFT, 0.15).lathe([Vector2(0.22, 0), Vector2(0.17, 3.6), Vector2(0, 3.7)], 11)
	k.push(Vector3(0, 2.55, 0.12), Vector3(0, 0, 90)).push(Vector3(0, -1.75, 0)).cyl(0.09, 3.5, 0.03, 9).pop().pop()
	for side in 2:
		var first := k.v.size()
		for q in 7:
			var t := q / 6.0
			for i in 15:
				var u := i / 14.0
				var rag := (0.16 * sin(i * 1.7) + 0.10 * sin(i * 3.1)) if q == 6 else 0.0
				k.paint([W.PEARL, W.CORAL][(i / 2) % 2].lerp(W.TEAL, 0.10 + 0.10 * t), 0.15)
				k._vert(Vector3(lerpf(-1.55, 1.55, u), 2.45 - t * 1.75 + rag, 0.22 + 0.38 * sin(t * PI * 0.9) * sin(u * PI) - side * 0.02), Vector3(0, 0, 1.0 - 2.0 * side))
		k._grid(first, 15, 7)
	k.paint(PLANK, 0.15).push(Vector3(0, 3.25, 0)).lathe([Vector2(0.30, 0), Vector2(0.50, 0.5), Vector2(0.44, 0.5), Vector2(0.28, 0.08), Vector2(0, 0.08)], 14).pop()
	crab(k, Vector3(0, 3.36, 0.05), 0.52, W.CORAL, 1.0)
	k.pop()
	k.push(Vector3(-4.75, 3.7, -0.75), Vector3(0, 0, 28))      # Galionsfigur: goldener Fisch
	k.push(Vector3(-0.35, 0.10, 0), Vector3(0, -90, 0), Vector3.ONE * 1.5)
	D.fish(k, W.GOLD, W.GOLD.lightened(0.2), 0)
	k.pop()
	k.paint(W.DRIFT, 0.15).push(Vector3(0, 0, 0), Vector3(0, 0, 90)).cyl(0.10, 0.9, 0.03, 9).pop()
	k.pop()
	k.push(Vector3(0, 1.02, 0.18))                     # Schild: Krebs mit Hut
	k.paint(W.GOLD, 0.6).push(Vector3(0, 0.06, -0.02)).rbox(Vector3(2.0, 1.25, 0.12), 0.12, 3).pop()
	k.paint(W.TEAL.lerp(W.PEARL, 0.45), 0.25).push(Vector3(0, 0.06, 0.03)).rbox(Vector3(1.78, 1.05, 0.12), 0.10, 3).pop()
	crab(k, Vector3(0, -0.36, 0.14), 0.72, W.CORAL, 0.8, 1)
	k.pop()
	for e: Array in [[-1.5, 0.55, 1.1, W.PINK], [1.45, 0.55, 1.0, W.SUNNY], [-4.7, -2.6, 2.0, W.CORAL], [4.75, 0.35, 0.9, W.LILA], [-4.75, 0.35, 0.8, W.SUNNY]]:
		W.coral(k, Vector3(e[0], 0.06, e[1]), e[2], e[3], e[0])
	for e: Array in [[-1.95, 0.4, 2.0], [1.95, 0.4, 1.8], [4.6, -2.4, 2.6], [0.9, 0.45, 1.3]]:
		W.weed(k, Vector3(e[0], 0.06, e[1]), e[2], W.KELP, 5, e[0])
	k.push(Vector3(0.0, 0.10, 0.75), Vector3(-72, 0, 24), Vector3.ONE * 0.8)          # Anker im Sand
	anchor(k)
	k.pop()
	var track := []
	for i in 49:
		track.push_back(ModelsMore.ghost_point(i / 48.0) + Vector3.UP * 0.1)
	k.paint(W.GOLD, 0.6).tube(track, 0.06, 6, false)
	k.pop()
	o["wreck_base"] = k
	k = MeshKit.new()                                  # Wagen: eine offene Schatzkiste
	k.paint(PLANK, 0.2).push(Vector3(0, 0.12, 0.02)).rbox(Vector3(1.08, 0.40, 1.34), 0.07, 2).pop()
	k.paint(W.GOLD, 0.7)
	for x: float in [-0.44, 0.44]:
		k.push(Vector3(x, 0.12, 0.02)).rbox(Vector3(0.13, 0.44, 1.38), 0.035, 1).pop()
	k.push(Vector3(0, 0.30, 0.02)).rbox(Vector3(1.12, 0.07, 1.38), 0.03, 1).pop()
	k.paint(PLANK.lightened(0.05), 0.2).push(Vector3(0, 0.64, -0.58), Vector3(-10, 0, 0)).rbox(Vector3(1.08, 0.74, 0.16), 0.07, 2).pop()          # Deckel als Lehne
	k.paint(W.GOLD, 0.7).push(Vector3(0, 0.98, -0.63), Vector3(0, 0, 90)).push(Vector3(0, -0.55, 0)).cyl(0.10, 1.10, 0.04, 11).pop().pop()
	k.paint(W.CORAL, 0.25).push(Vector3(0, 0.33, -0.10)).rbox(Vector3(0.94, 0.11, 0.80), 0.05, 2).pop()
	for i in 16:
		var a := i * 2.4
		k.paint([W.GOLD, W.GOLD.lightened(0.15), W.AQUA, W.PINK][i % 4 if i % 5 == 0 else i % 2], 0.9, 0.2).push(Vector3(cos(a) * 0.10 * sqrt(i), 0.36 + 0.02 * (i % 3), 0.53 + sin(a) * 0.035 * sqrt(i)), Vector3(18 * sin(a), 0, 18 * cos(a))).cyl(0.085, 0.03, 0.01, 9).pop()
	k.paint(W.GOLD, 0.7).push(Vector3(0, 0.12, 0.70)).rbox(Vector3(0.24, 0.26, 0.08), 0.05, 2).pop()
	k.paint(F.GOLD, 0.7).rod(Vector3(-0.48, 0.62, 0.36), Vector3(0.48, 0.62, 0.36), 0.035)
	for g: float in [-1.0, 1.0]:
		k.rod(Vector3(g * 0.48, 0.62, 0.36), Vector3(g * 0.48, 0.28, 0.40), 0.03)
	o["wreck_cart"] = k


static func anchor(k: MeshKit) -> void:
	k.paint(W.NAVY, 0.5).rod(Vector3(0, 0.1, 0), Vector3(0, 1.5, 0), 0.085, 9)
	k.push(Vector3(0, 1.64, 0), Vector3(90, 0, 0)).torus(0.17, 0.055, 16, 7).pop()
	k.rod(Vector3(-0.42, 1.28, 0), Vector3(0.42, 1.28, 0), 0.06, 8)
	k.tube([Vector3(-0.78, 0.62, 0), Vector3(-0.60, 0.22, 0), Vector3(0, 0.02, 0), Vector3(0.60, 0.22, 0), Vector3(0.78, 0.62, 0)], [0.05, 0.085, 0.10, 0.085, 0.05], 9)
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.80, 0.62, 0), Vector3(0, 0, g * -22)).lathe([Vector2(0.17, -0.06), Vector2(0, 0.26)], 8).pop()


# --- Krebse --------------------------------------------------------------------------------------------------------

## Krebs, etwa 1.35 · s hoch mit erhobenen Scheren. up: Scheren 0 unten bis 1 oben. hat: 0 keiner, 1 Matrose, 2 Kapitän, 3 Koch, 4 Hausmeister
static func crab(k: MeshKit, p: Vector3, s: float, c := W.CORAL, up := 1.0, hat := 0, neck := Color(0, 0, 0, 0)) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(c, 0.4).push(Vector3(0, 0.50, 0)).sph(Vector3(0.56, 0.36, 0.40), 22, 13).pop()
	k.paint(W.PEARL.lerp(c, 0.18), 0.35).push(Vector3(0, 0.40, 0.05)).sph(Vector3(0.50, 0.26, 0.375), 20, 9).pop()
	for i in 5:
		k.paint(c.lightened(0.16), 0.3).push(Vector3(-0.28 + i * 0.14, 0.80 - 0.035 * absf(i - 2.0), -0.06 + 0.04 * (i % 2))).sph(Vector3(0.05, 0.025, 0.05), 7, 4).pop()
	for g: float in [-1.0, 1.0]:
		for i in 3:                                    # Beinchen
			var z := 0.16 - i * 0.17
			k.paint(c.darkened(0.06), 0.35).tube([Vector3(g * 0.40, 0.36, z), Vector3(g * (0.66 + 0.04 * i), 0.34, z * 1.25), Vector3(g * (0.70 + 0.05 * i), 0.02, z * 1.45)], [0.075, 0.060, 0.030], 7)
		var el := Vector3(g * 0.78, lerpf(0.42, 0.66, up), 0.16)
		var ha := Vector3(g * lerpf(0.86, 0.90, up), lerpf(0.34, 1.02, up), lerpf(0.44, 0.24, up))
		k.paint(c, 0.4).tube([Vector3(g * 0.46, 0.52, 0.12), el, ha], [0.085, 0.080, 0.085], 8)
		k.push(ha + Vector3(0, lerpf(0.0, 0.14, up), lerpf(0.10, 0.0, up)), Vector3(lerpf(70, 0, up), 0, g * -8))        # Schere
		k.paint(c, 0.4).push(Vector3(0, 0.02, 0)).sph(Vector3(0.19, 0.19, 0.12), 14, 9).pop()
		for q: float in [-1.0, 1.0]:
			k.paint(c.lightened(0.05), 0.4).tube([Vector3(q * 0.10, 0.10, 0), Vector3(q * 0.17, 0.26, 0), Vector3(q * 0.05, 0.40, 0)], [0.085, 0.075, 0.015], 8)
		k.pop()
		k.paint(c, 0.4).rod(Vector3(g * 0.16, 0.74, 0.16), Vector3(g * 0.18, 0.96, 0.20), 0.045, 7)          # Stielaugen
		M.eye(k, Vector3(g * 0.18, 1.03, 0.21), 0.125)
		k.paint(W.PINK, 0.2).push(Vector3(g * 0.32, 0.50, 0.345), Vector3(0, g * 36, 0)).sph(Vector3(0.075, 0.045, 0.03), 8, 5).pop()
	M.smile(k, Vector3(0, 0.50, 0.405), 0.13, 0.020, 0.04)
	if neck.a > 0.0:                                   # Halstuch
		k.paint(neck, 0.25).push(Vector3(0, 0.33, 0.37), Vector3(18, 0, 0)).prism(PackedVector2Array([Vector2(-0.24, 0.06), Vector2(0.24, 0.06), Vector2(0, -0.20)]), 0.05).pop()
		k.push(Vector3(0, 0.38, 0.40)).ball(0.055, 7).pop()
	k.push(Vector3(0, 1.10, 0.10), Vector3(-6, 0, 0))
	match hat:
		1:
			k.paint(W.PEARL, 0.25).lathe([Vector2(0.21, 0.0), Vector2(0.31, 0.10), Vector2(0.29, 0.13), Vector2(0.17, 0.05), Vector2(0.15, 0.20), Vector2(0, 0.24)], 18)
			k.paint(W.NAVY, 0.3).push(Vector3(0, 0.05, 0)).torus(0.265, 0.018, 20, 5).pop()
		2:
			k.paint(W.NAVY, 0.4).lathe([Vector2(0.24, 0.0), Vector2(0.24, 0.10), Vector2(0.33, 0.24), Vector2(0, 0.30)], 20)
			k.paint(W.INK, 0.6).push(Vector3(0, 0.03, 0.18), Vector3(16, 0, 0)).sph(Vector3(0.22, 0.03, 0.15), 13, 5).pop()
			k.paint(W.GOLD, 0.7).push(Vector3(0, 0.055, 0)).torus(0.245, 0.022, 20, 5).pop()
			W.shell(k, Vector3(0, 0.09, 0.27), 0.13, W.GOLD, Vector3(-12, 0, 0), 0.24, W.SUNNY, 5)
		3:
			k.paint(W.PEARL, 0.15).cyl(0.20, 0.18, 0.03, 16)
			for i in 6:
				k.push(Vector3(cos(i * TAU / 6) * 0.15, 0.27, sin(i * TAU / 6) * 0.15)).ball(0.13, 9).pop()
			k.push(Vector3(0, 0.33, 0)).ball(0.16, 10).pop()
		4:
			k.paint(W.SUNNY, 0.4).lathe([Vector2(0.30, 0.0), Vector2(0.23, 0.03), Vector2(0.21, 0.16), Vector2(0, 0.22)], 18)
	k.pop()
	k.pop()


## Haibaby, schaut nach +z, etwa 1.1 lang
static func shark(k: MeshKit, c := Color("8fb0d8"), extra := 0) -> void:
	k.paint(c, 0.4).push(Vector3(0, 0.0, 0.05)).sph(Vector3(0.36, 0.34, 0.56), 22, 14).pop()
	k.paint(W.PEARL, 0.35).push(Vector3(0, -0.09, 0.08)).sph(Vector3(0.33, 0.26, 0.52), 20, 10).pop()
	k.paint(c, 0.4).push(Vector3(0, 0.38, -0.08), Vector3(-30, 0, 0)).sph(Vector3(0.04, 0.22, 0.14), 11, 7).pop()
	k.tube([Vector3(0, 0.0, -0.40), Vector3(0, 0.04, -0.62), Vector3(0, 0.10, -0.76)], [0.20, 0.11, 0.05], 10)
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0.12 + g * 0.17, -0.84), Vector3(g * -34, 0, 0)).sph(Vector3(0.035, 0.20, 0.09), 10, 6).pop()
		k.push(Vector3(g * 0.40, -0.10, 0.06), Vector3(0, g * 24, g * -26)).sph(Vector3(0.20, 0.035, 0.11), 10, 6).pop()
		M.eye(k, Vector3(g * 0.19, 0.12, 0.49), 0.095)
		k.paint(W.PINK, 0.2).push(Vector3(g * 0.29, -0.03, 0.46), Vector3(0, g * 40, 0)).sph(Vector3(0.06, 0.04, 0.03), 8, 5).pop()
		k.paint(c, 0.4)
	k.paint(Color("7b3f4f"), 0.2).push(Vector3(0, -0.12, 0.575)).sph(Vector3(0.15, 0.07, 0.05), 13, 7).pop()
	for i in 3:                                        # drei Milchzähne
		k.paint(Color.WHITE, 0.6).push(Vector3((i - 1) * 0.075, -0.080, 0.615), Vector3(180, 0, 0)).lathe([Vector2(0.030, 0), Vector2(0, 0.055)], 6).pop()
	match extra:
		1:                                             # Lätzchen
			k.paint(W.SUNNY, 0.2).push(Vector3(0, -0.33, 0.42), Vector3(40, 0, 0)).sph(Vector3(0.19, 0.03, 0.17), 13, 5).pop()
			W.starfish(k, Vector3(0, -0.345, 0.47), 0.08, W.CORAL, Vector3(48, 0, 0))
		2:                                             # Schleife
			for g: float in [-1.0, 1.0]:
				k.paint(W.PINK, 0.35).push(Vector3(g * 0.11, 0.36, 0.22), Vector3(0, 0, g * 20)).sph(Vector3(0.11, 0.075, 0.05), 9, 6).pop()
			k.push(Vector3(0, 0.36, 0.24)).ball(0.05, 7).pop()


static func _people(o: Dictionary) -> void:
	for e: Array in [["wrk_a", 1.05, W.CORAL, 1.0, 1, W.AQUA], ["wrk_b", 1.0, W.LILA, 0.0, 1, W.SUNNY], ["wrk_boy", 0.72, W.SUNNY, 1.0, 4, W.CORAL]]:
		var k0 := MeshKit.new()
		crab(k0, Vector3.ZERO, e[1], e[2], e[3], e[4], e[5])
		o[e[0]] = k0
	var k := MeshKit.new()                             # Käpt'n Krebs mit der Karte, verkehrt herum
	crab(k, Vector3.ZERO, 1.2, W.CORAL, 0.45, 2)
	k.push(Vector3(0, 0.62, 0.86), Vector3(-24, 0, 4))
	k.paint(Color("f6e3b4"), 0.1).rbox(Vector3(1.25, 0.85, 0.03), 0.01, 1)
	k.paint(W.AQUA, 0.2).push(Vector3(-0.2, 0.1, 0.02)).sph(Vector3(0.28, 0.18, 0.01), 12, 4).pop()
	k.paint(Color("d9534f"), 0.3).push(Vector3(0.32, -0.16, 0.022), Vector3(0, 0, 45)).rbox(Vector3(0.22, 0.05, 0.01), 0.004, 1).pop().push(Vector3(0.32, -0.16, 0.022), Vector3(0, 0, -45)).rbox(Vector3(0.22, 0.05, 0.01), 0.004, 1).pop()
	k.pop()
	o["wrk_captain"] = k
	k = MeshKit.new()                                  # Koch mit Kelle
	crab(k, Vector3.ZERO, 1.15, W.PEACH, 1.0, 3)
	k.paint(W.GOLD, 0.7).rod(Vector3(1.06, 1.25, 0.32), Vector3(1.20, 2.0, 0.40), 0.030, 6).push(Vector3(1.22, 2.08, 0.42)).sph(Vector3(0.17, 0.12, 0.17), 12, 7).pop()
	o["wrk_cook"] = k
	k = MeshKit.new()                                  # Orgelspieler
	W.octo(k, Vector3(0, 0.35, 0), 0.92, W.LILA)
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		var d := Vector3(cos(a), 0, sin(a))
		if d.z > 0.0:
			W.arm(k, [d * 0.45 + Vector3(0, 0.38, 0), d * 0.95 + Vector3(0, 0.16, 0), d * 1.35 + Vector3(0, 0.13, 0), d * 1.60 + Vector3(0, 0.36, 0)], 0.20, W.LILA, Vector3.DOWN)
		else:
			W.arm(k, [d * 0.45 + Vector3(0, 0.62, 0), d * 1.05 + Vector3(0, 1.05, 0), d * 1.50 + Vector3(0, 1.25 + 0.25 * (i % 2), 0), d * 1.75 + Vector3(0, 0.95 + 0.30 * (i % 2), 0)], 0.20, W.LILA, Vector3.DOWN)
	for g: float in [-1.0, 1.0]:                       # Fliege
		k.paint(W.INK, 0.4).push(Vector3(g * 0.14, 0.42, 0.86), Vector3(0, 0, g * 90)).lathe([Vector2(0.03, 0), Vector2(0.12, 0.20), Vector2(0, 0.20)], 8).pop()
	o["wrk_octo"] = k
	for i in 3:
		k = MeshKit.new()
		shark(k, [Color("8fb0d8"), W.LILA, W.TEAL.lerp(W.PEARL, 0.25)][i], i)
		o["wrk_shark%d" % i] = k
	for i in 3:
		k = MeshKit.new()
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.46)
		D.jelly(k, [W.PINK, W.AQUA, W.LILA][i], 7, 1.7)
		for g: float in [-1.0, 1.0]:
			M.eye(k, Vector3(g * 0.28, 0.42, 0.88), 0.15)
		M.smile(k, Vector3(0, 0.26, 0.99), 0.15, 0.028, 0.05)
		k.pop()
		o["wrk_jelly%d" % i] = k
	k = MeshKit.new()
	k.push(Vector3.ZERO, Vector3(0, 0, 0), Vector3.ONE * 0.9)
	D.fish(k, W.CORAL, W.PEARL, 0)
	k.pop()
	o["wrk_fish"] = k
	k = MeshKit.new()
	W.bubble(k, Vector3.ZERO, 0.20)
	o["wrk_bubble"] = k
	k = MeshKit.new()                                  # Münze
	k.paint(W.GOLD, 0.9, 0.35).push(Vector3.ZERO, Vector3(90, 0, 0)).push(Vector3(0, -0.03, 0)).cyl(0.22, 0.06, 0.02, 18).pop().pop()
	W.starfish(k, Vector3(0, 0, 0.03), 0.12, W.GOLD.lightened(0.25))
	o["wrk_coin"] = k
	k = MeshKit.new()                                  # Wasserball
	for i in 6:
		var a := TAU * i / 6.0
		var first := k.v.size()
		k.paint([W.CORAL, W.PEARL, W.AQUA, W.PEARL, W.SUNNY, W.PEARL][i], 0.5)
		for y in 9:
			for x in 4:
				var b := a + TAU / 6.0 * x / 3.0
				var h := PI * y / 8.0 - PI * 0.5
				var n := Vector3(cos(b) * cos(h), sin(h), sin(b) * cos(h))
				k._vert(n * 0.30, n)
		k._grid(first, 4, 9)
	o["wrk_ball"] = k
	k = MeshKit.new()                                  # Deckel einer Perlmuschel, Angel hinten
	W.shell(k, Vector3.ZERO, 1.0, W.PINK, Vector3(66, 0, 0), -0.40, W.PEARL, 9, true)
	o["wrk_lid"] = k
	for gold in 2:                                     # Versteckte Krebskinder
		k = MeshKit.new()
		k.push(Vector3(0, -0.42, 0), Vector3.ZERO, Vector3.ONE)
		crab(k, Vector3.ZERO, 0.70, W.CORAL if gold == 0 else Color("f0b429"), 1.0, 1 if gold == 0 else 0)
		if gold:
			for i in 4:
				k.paint(Color("fff0b0"), 0.6, 1.4).push(Vector3(cos(i * TAU / 4 + 0.7) * 0.66, 0.55 + sin(i * TAU / 4 + 0.7) * 0.50, 0)).prism(MeshKit.star(4, 0.09, 0.032), 0.03).pop()
		k.pop()
		o["wrk_peek%d" % gold] = k


# --- Zimmer --------------------------------------------------------------------------------------------------------

## Schiffsbalken an Decke und Wänden
static func _ribs(k: MeshKit, c := PLANK) -> void:
	for i in 5:
		var z := 1.2 + i * 2.9
		k.paint(c.darkened(0.14), 0.15).push(Vector3(0, 4.82, z)).rbox(Vector3(9.8, 0.34, 0.36), 0.05, 1).pop()
		for g: float in [-1.0, 1.0]:
			k.push(Vector3(g * 4.74, 2.5, z)).rbox(Vector3(0.30, 5.0, 0.36), 0.05, 1).pop()
			k.push(Vector3(g * 4.20, 4.35, z), Vector3(0, 0, g * -45)).rbox(Vector3(0.24, 1.35, 0.28), 0.05, 1).pop()


static func _lamps(k: MeshKit, zs: Array) -> void:
	for i in zs.size():
		var x: float = [-1.7, 1.7][i % 2]
		k.paint(W.SAND.darkened(0.2), 0.1).rod(Vector3(x, 5.0, zs[i]), Vector3(x, 4.2, zs[i]), 0.02, 4)
		W.lantern(k, Vector3(x, 3.75, zs[i]), 2.0, [W.PINK, W.AQUA, W.SUNNY][i % 3])


static func _ports(k: MeshKit, zs: Array, y := 2.9, r := 0.62) -> void:      ## Bullaugen, dahinter blaues Meer
	for z: float in zs:
		for g: float in [-1.0, 1.0]:
			k.push(Vector3(g * 4.86, y, z), Vector3(0, -g * 90, 0))
			k.paint(Color("4aa8d8"), 0.6, 0.7).push(Vector3.ZERO, Vector3(90, 0, 0)).cyl(r, 0.05, 0.0, 26).pop()
			k.paint(W.GOLD, 0.75).push(Vector3(0, 0, 0.06), Vector3(90, 0, 0)).torus(r, r * 0.15, 28, 8).pop()
			for i in 8:
				var a := TAU * i / 8.0
				k.push(Vector3(cos(a) * r, sin(a) * r, 0.15)).ball(r * 0.075, 6).pop()
			k.push(Vector3(-0.1, 0.0, 0.06), Vector3(0, 90 * g, 0), Vector3.ONE * 0.62)
			D.fish(k, [W.SUNNY, W.CORAL][int(z) % 2], [W.LILA, W.PEARL][int(z) % 2], int(z) % 2)
			k.pop()
			k.pop()


static func _bush(k: MeshKit, n: int, seed_: float, h := 1.4) -> void:        ## Korallen und Tang an den Wänden entlang
	for i in n:
		var g := 1.0 if i % 2 else -1.0
		var p := Vector3(g * (4.1 + 0.4 * sin(i * 2.3 + seed_)), 0, 0.9 + i * 12.6 / n)
		if i % 3 == 2:
			W.weed(k, p, h * 1.6, W.KELP, 5, i)
		else:
			W.coral(k, p, h * (0.7 + 0.4 * absf(sin(i * 1.9 + seed_))), W.REEF[(i + int(seed_)) % 6], i, 5)


static func _barrel(k: MeshKit, p: Vector3, s := 1.0, c := PLANK, rot := Vector3.ZERO) -> void:
	k.push(p, rot, Vector3.ONE * s)
	k.paint(c, 0.2).lathe([Vector2(0.36, 0), Vector2(0.46, 0.35), Vector2(0.46, 0.65), Vector2(0.36, 1.0), Vector2(0, 1.0)], 16)
	k.paint(W.GOLD, 0.6)
	for y: float in [0.16, 0.84]:
		k.push(Vector3(0, y, 0)).torus(0.415, 0.030, 18, 5).pop()
	k.pop()


static func _heap(k: MeshKit, p: Vector3, r: float, h: float, n: int) -> void:       ## Goldhaufen
	k.paint(W.GOLD.darkened(0.05), 0.8, 0.12).push(p).sph(Vector3(r, h, r * 0.9), 20, 9).pop()
	for i in n:
		var a := i * 2.39996
		var q := sqrt((i + 0.5) / n)
		var y := h * sqrt(maxf(0.0, 1.0 - q * q))
		k.paint([W.GOLD, W.GOLD.lightened(0.18), W.GOLD.lightened(0.08)][i % 3], 0.9, 0.2).push(p + Vector3(cos(a) * q * r, y + 0.02, sin(a) * q * r * 0.9), Vector3(sin(a) * q * 60, i * 40, -cos(a) * q * 60)).cyl(0.15, 0.045, 0.012, 9).pop()
		if i % 9 == 4:
			k.paint(W.REEF[(i / 9) % 6], 0.95, 0.4).push(p + Vector3(cos(a) * q * r, y + 0.12, sin(a) * q * r * 0.9), Vector3(20, i * 30, 10)).lathe([Vector2(0, -0.12), Vector2(0.15, 0.03), Vector2(0.10, 0.10), Vector2(0, 0.10)], 6).pop()


static func _rooms(o: Dictionary) -> void:
	var opt := {"frame": W.GOLD}
	# 1. Kapitänskajüte
	var k := H._shell([Color("c99a6e"), Color("d1a47a"), Color("8f6546"), Color("d8b48a"), Color("cba67c"), Color("8a6248")], opt)
	H._carpet(k, "u_cabin", W.CORAL, W.GOLD)
	H._rail(k, "u_cabin", W.GOLD)
	_ribs(k)
	_ports(k, [2.7, 5.6, 8.5, 11.4])
	_lamps(k, [3.4, 7.0, 10.6])
	k.push(Vector3(3.1, 0, 8.6), Vector3(0, 60, 0))    # Schreibtisch mit Globus und Perle
	k.paint(PLANK.darkened(0.1), 0.35).push(Vector3(0, 0.85, 0)).rbox(Vector3(2.4, 0.16, 1.1), 0.06, 2).pop()
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.85, 0.40, 0)).rbox(Vector3(0.55, 0.8, 0.95), 0.06, 1).pop()
	k.paint(W.AQUA, 0.6).push(Vector3(-0.75, 1.42, 0)).ball(0.36, 18).pop()
	for i in 5:
		k.paint(W.KELP, 0.3).push(Vector3(-0.75, 1.42, 0) + Vector3(sin(i * 1.7), sin(i * 2.9) * 0.6, cos(i * 1.7)).normalized() * 0.33).sph(Vector3(0.13, 0.11, 0.13), 8, 5).pop()
	k.paint(W.GOLD, 0.8).push(Vector3(-0.75, 1.42, 0), Vector3(0, 0, 70)).torus(0.42, 0.025, 24, 5).pop().push(Vector3(-0.75, 0.93, 0)).cyl(0.18, 0.10, 0.03, 14).pop()
	W.pearl(k, Vector3(0.75, 1.10, 0.1), 0.17, W.PEARL, 0.5)
	k.pop()
	k.push(Vector3(-3.7, 0, 5.8), Vector3(0, 90, 0))   # Steuerrad
	k.paint(PLANK, 0.3).push(Vector3(0, 0.6, 0)).rbox(Vector3(0.5, 1.2, 0.4), 0.06, 1).pop()
	k.paint(W.DRIFT, 0.4).push(Vector3(0, 1.75, 0.30), Vector3(90, 0, 0)).torus(0.72, 0.085, 30, 8).pop()
	for i in 8:
		var a := TAU * i / 8.0
		k.rod(Vector3(0, 1.75, 0.30), Vector3(cos(a) * 0.98, 1.75 + sin(a) * 0.98, 0.30), 0.045, 6).push(Vector3(cos(a) * 0.98, 1.75 + sin(a) * 0.98, 0.30)).ball(0.075, 7).pop()
	k.paint(W.GOLD, 0.8).push(Vector3(0, 1.75, 0.34)).ball(0.15, 11).pop()
	k.pop()
	_barrel(k, Vector3(-3.8, 0, 11.2), 1.25)
	_barrel(k, Vector3(3.9, 0, 3.2), 1.15, W.DRIFT)
	_barrel(k, Vector3(3.95, 1.15, 3.2), 0.85)
	o["room_u_cabin"] = k
	# 2. Kombüse
	k = H._shell([Color("9fd0cf"), Color("abd8d6"), Color("cf8f74"), Color("f1e3cf"), Color("bfe0de"), Color("8a6248")], opt)
	H._rail(k, "u_galley", W.GOLD)
	_ribs(k)
	_lamps(k, [2.8, 6.4, 10.4])
	k.push(Vector3(-3.35, 0, 7.6))                     # Riesentopf auf dem Herd
	W.rock(k, Vector3(0, 0, 0), Vector3(3.0, 0.75, 3.0), W.ROCK, 0.5)
	for i in 5:
		k.paint([W.CORAL, W.SUNNY][i % 2], 0.4, 1.3).push(Vector3(cos(i * 1.25) * 0.75, 0.55, sin(i * 1.25) * 0.75)).lathe([Vector2(0.18, 0), Vector2(0.14, 0.2), Vector2(0, 0.5)], 7).pop()
	k.paint(W.NAVY, 0.5).push(Vector3(0, 0.8, 0)).lathe([Vector2(0.5, 0), Vector2(1.05, 0.25), Vector2(1.18, 0.75), Vector2(1.02, 1.15), Vector2(1.12, 1.22), Vector2(0.98, 1.22), Vector2(0.94, 1.05), Vector2(0, 1.05)], 28).pop()
	k.paint(W.KELP, 0.8, 0.35).push(Vector3(0, 1.87, 0)).cyl(0.96, 0.05, 0.0, 28).pop()
	for i in 7:
		W.bubble(k, Vector3(cos(i * 2.4) * 0.2 * sqrt(i), 1.96, sin(i * 2.4) * 0.2 * sqrt(i)), 0.13 + 0.05 * (i % 3))
	k.pop()
	k.paint(PLANK, 0.3).push(Vector3(3.75, 1.0, 7.0)).rbox(Vector3(1.7, 0.18, 8.0), 0.06, 2).pop()          # Theke rechts
	for i in 5:
		k.paint([W.CORAL, W.PEARL][i % 2], 0.25).push(Vector3(3.75, 0.48, 3.8 + i * 1.6)).rbox(Vector3(1.4, 0.95, 1.52), 0.07, 1).pop()
	for i in 6:
		k.push(Vector3(3.7 + 0.2 * (i % 2), 1.12, 3.8 + i * 1.25))
		if i % 2:
			k.paint(W.PEARL, 0.6).lathe([Vector2(0.12, 0), Vector2(0.34, 0.16), Vector2(0.30, 0.16), Vector2(0, 0.08)], 18)
			k.paint(W.KELP, 0.7, 0.1).push(Vector3(0, 0.13, 0)).cyl(0.27, 0.03, 0.0, 16).pop()
		else:
			for q in 3:
				k.paint([W.AQUA, W.PINK, W.SUNNY][q], 0.6).push(Vector3((q - 1) * 0.26, 0, 0.05 * q)).lathe([Vector2(0.10, 0), Vector2(0.11, 0.26), Vector2(0.05, 0.36), Vector2(0.055, 0.46), Vector2(0, 0.46)], 11).pop()
		k.pop()
	for i in 9:                                        # Pfannen und Kellen an der Leine
		var z := 2.4 + i * 1.15
		k.paint(W.GOLD, 0.7).rod(Vector3(4.55, 3.55, z), Vector3(4.55, 2.95, z), 0.03, 5)
		k.push(Vector3(4.50, 2.70, z), Vector3(0, 0, 90)).cyl(0.26 - 0.05 * (i % 3), 0.09, 0.03, 16).pop()
	k.paint(W.SAND.darkened(0.15), 0.1).rod(Vector3(4.55, 3.55, 1.8), Vector3(4.55, 3.55, 12.4), 0.03, 5)
	for i in 4:
		_barrel(k, Vector3(-4.0 + 0.3 * (i % 2), 0, [1.8, 3.3, 11.2, 12.5][i]), [1.1, 1.3, 1.25, 1.05][i], [PLANK, W.DRIFT][i % 2])
	W.weed(k, Vector3(-3.8, 1.35, 11.3), 1.3, W.KELP, 5)
	o["room_u_galley"] = k
	# 3. Schatzkammer
	k = H._shell([Color("6f8fb6"), Color("7a99bf"), Color("4f6d96"), Color("d9c49a"), Color("cdb78c"), Color("48648c")], opt)
	H._carpet(k, "u_gold", Color("b9506a"), W.GOLD)
	H._rail(k, "u_gold", W.GOLD)
	_ribs(k, Color("8a7a72"))
	_lamps(k, [2.4, 6.8, 11.2])
	for e: Array in [[-3.5, 3.2, 1.5, 1.25, 46], [3.6, 5.4, 1.6, 1.5, 54], [-3.6, 8.6, 1.6, 1.6, 54], [3.5, 11.4, 1.5, 1.2, 44]]:
		_heap(k, Vector3(e[0], 0, e[1]), e[2], e[3], e[4])
	for e: Array in [[-3.9, 5.9, 78.0], [3.9, 8.5, -78.0], [-3.8, 11.9, 110.0], [3.9, 2.3, -70.0]]:
		k.push(Vector3(e[0], 0, e[1]), Vector3(0, e[2], 0))
		k.paint(PLANK, 0.25).push(Vector3(0, 0.42, 0)).rbox(Vector3(1.5, 0.84, 0.95), 0.07, 2).pop()
		k.push(Vector3(0, 1.12, -0.52), Vector3(-24, 0, 0)).rbox(Vector3(1.5, 0.80, 0.16), 0.07, 2).pop()
		k.paint(W.GOLD, 0.8)
		for x: float in [-0.55, 0.55]:
			k.push(Vector3(x, 0.42, 0)).rbox(Vector3(0.14, 0.90, 1.0), 0.03, 1).pop()
		k.pop()
		k.push(Vector3(e[0], 0.72, e[1]), Vector3(0, e[2], 0))
		_heap(k, Vector3.ZERO, 0.66, 0.30, 20)
		k.pop()
	k.push(Vector3(0, 0, 0))                           # Krone auf einem Säulchen
	k.paint(W.PEARL2, 0.3).push(Vector3(-3.4, 0, 6.9)).lathe([Vector2(0.5, 0), Vector2(0.34, 0.2), Vector2(0.30, 1.3), Vector2(0.46, 1.5), Vector2(0, 1.5)], 18).pop()
	k.push(Vector3(-3.4, 1.55, 6.9))
	k.paint(W.GOLD, 0.9, 0.35).lathe([Vector2(0.34, 0), Vector2(0.40, 0.22), Vector2(0.36, 0.22), Vector2(0.30, 0.03), Vector2(0, 0.03)], 22)
	for i in 7:
		var a := TAU * i / 7.0
		k.paint(W.GOLD, 0.9, 0.35).push(Vector3(cos(a) * 0.37, 0.20, sin(a) * 0.37)).lathe([Vector2(0.10, 0), Vector2(0, 0.28)], 6).pop()
		W.pearl(k, Vector3(cos(a) * 0.37, 0.50, sin(a) * 0.37), 0.055)
	k.pop()
	k.pop()
	o["room_u_gold"] = k
	# 4. Perlengarten
	k = H._shell([Color("9fdcd8"), Color("abe3de"), Color("6fbfbd"), Color("f3e6c6"), Color("eadbb6"), Color("6fb9c4")], {"frame": W.GOLD, "sky": true})
	H._carpet(k, "u_pearl", W.SAND.lerp(W.PEARL, 0.5), W.PINK, 1.8)
	H._rail(k, "u_pearl", W.GOLD)
	_bush(k, 20, 0.0, 1.5)
	for i in 5:                                        # Perlmuscheln, Deckel extra in act
		var p := PEARLS[i] as Vector3
		k.push(p, Vector3(0, -signf(p.x) * 118, 0))
		W.rock(k, Vector3(0, -0.10, 0), Vector3(1.9, 0.42, 1.6), W.ROCK, i)
		k.push(Vector3(0, 0.42, -0.55), Vector3(90, 0, 0), Vector3(1.3, 1.3, 1.3))
		W.shell(k, Vector3.ZERO, 1.0, [W.PINK, W.LILA, W.CORAL, W.AQUA, W.PINK][i], Vector3.ZERO, 0.30, W.PEARL, 9)
		k.pop()
		k.paint(W.PINK.lerp(W.PEARL, 0.4), 0.3).push(Vector3(0, 0.36, 0.05)).sph(Vector3(0.62, 0.14, 0.48), 16, 7).pop()
		W.pearl(k, Vector3(0, 0.66, 0.05), 0.27, [W.PEARL, W.PEARL, Color("ffd9e6"), W.PEARL, Color("d9f0ff")][i], 0.6)
		k.pop()
	for i in 26:
		W.pearl(k, Vector3((1.0 if i % 2 else -1.0) * (1.7 + 0.5 * absf(sin(i * 2.1))), 0.07, 0.7 + i * 0.5), 0.07 + 0.03 * (i % 3), [W.PEARL, W.PINK, W.AQUA][i % 3])
	o["room_u_pearl"] = k
	# 5. Orgelsaal
	k = H._shell([Color("b9a2d8"), Color("c4aee0"), Color("8a70b0"), Color("efe2ea"), Color("d9c4dc"), Color("7a62a0")], opt)
	H._carpet(k, "u_organ", W.CORAL, W.GOLD)
	H._rail(k, "u_organ", W.GOLD)
	_ribs(k, Color("a5876f"))
	_lamps(k, [2.4, 5.6, 9.0, 12.4])
	k.push(Vector3(3.3, 0, 8.4), Vector3(0, -68, 0))   # Orgel aus Korallenrohren und Schneckenhäusern
	k.paint(PLANK, 0.35).push(Vector3(0, 0.55, -0.55)).rbox(Vector3(3.4, 1.1, 0.9), 0.08, 2).pop()
	for i in 14:
		k.paint([W.PEARL, W.PEARL, W.INK][i % 3], 0.6).push(Vector3(-1.3 + i * 0.2, 1.14, -0.18)).rbox(Vector3(0.17, 0.07, 0.42), 0.02, 1).pop()
	for i in 11:
		var h := 2.0 + 1.5 * (1.0 - absf(i - 5.0) / 5.0)
		k.paint([W.GOLD, W.CORAL, W.AQUA][i % 3], 0.6).push(Vector3(-1.5 + i * 0.30, 1.05, -0.85)).lathe([Vector2(0.08, 0), Vector2(0.115, 0.3), Vector2(0.115, h), Vector2(0.17, h + 0.12), Vector2(0.10, h + 0.05), Vector2(0, h * 0.9)], 12).pop()
	k.pop()
	for g: float in [-1.0, 1.0]:                       # Wandschmuck: Muscheln
		for i in 4:
			W.shell(k, Vector3(g * 4.84, 2.5, 1.6 + i * 3.6), 0.85, [W.PINK, W.AQUA, W.SUNNY, W.CORAL][i], Vector3(0, -g * 90, 0), 0.24, W.PEARL, 9)
	for i in 3:                                        # Podeste links
		k.paint([W.CORAL, W.SUNNY, W.AQUA][i], 0.4).push(Vector3(-3.5, 0, 4.4 + i * 3.0)).cyl(0.85, 0.35, 0.06, 24).pop()
	o["room_u_organ"] = k
	# 6. Quallendisco
	k = H._shell([Color("3f4d8c"), Color("4a5898"), Color("5d4a9c"), Color("5f6fb8"), Color("475398"), Color("2f3a74")], {"frame": W.GOLD, "sky": true})
	H._rail(k, "u_jelly", W.GOLD)
	for i in 34:                                       # Leuchtboden
		var x := (i % 5) - 2.0
		var z := 0.9 + (i / 5) * 1.95
		k.paint(W.REEF[(i * 3 + i / 5) % 6], 0.6, 0.55).push(Vector3(x * 1.92, 0.015, z)).rbox(Vector3(1.80, 0.03, 1.84), 0.012, 1).pop()
	k.paint(Color("dfe9ff"), 0.95, 0.5).push(Vector3(0, 4.0, 7.2)).ball(0.62, 18).pop()          # Perlenkugel
	k.paint(W.GOLD, 0.6).rod(Vector3(0, 5.0, 7.2), Vector3(0, 4.6, 7.2), 0.03, 5)
	for i in 44:
		var y := 1.0 - 2.0 * (i + 0.5) / 44.0
		var a := i * 2.39996
		var q := sqrt(1.0 - y * y)
		k.paint([Color.WHITE, W.AQUA, W.PINK][i % 3], 0.95, 0.9).push(Vector3(0, 4.0, 7.2) + Vector3(cos(a) * q, y, sin(a) * q) * 0.60).ball(0.075, 6).pop()
	for i in 14:
		var g := 1.0 if i % 2 else -1.0
		k.paint(W.REEF[i % 6], 0.5, 1.2).push(Vector3(g * (4.1 + 0.4 * sin(i * 2.0)), 0, 1.0 + i * 0.92)).lathe([Vector2(0.24, 0), Vector2(0.10, 0.25), Vector2(0.08, 1.0), Vector2(0.34, 1.12), Vector2(0.22, 1.34), Vector2(0, 1.42)], 12).pop()
	for g: float in [-1.0, 1.0]:                       # Boxen aus Muscheln
		k.paint(W.INK, 0.3).push(Vector3(g * 3.9, 1.1, 9.6), Vector3(0, -g * 60, 0)).rbox(Vector3(1.5, 2.2, 1.1), 0.12, 2).pop()
		for y: float in [0.65, 1.65]:
			k.push(Vector3(g * 3.9, y, 9.6), Vector3(0, -g * 60, 0))
			k.paint(W.PEARL, 0.5, 0.2).push(Vector3(0, 0, 0.56), Vector3(90, 0, 0)).torus(0.36, 0.07, 22, 7).pop()
			W.snail(k, Vector3(0, 0, 0.55), 0.30, [W.PINK, W.AQUA][int(y > 1.0)], W.PEARL, 0.0, 1.8)
			k.pop()
	o["room_u_jelly"] = k
	# 7. Haikindergarten
	k = H._shell([Color("f6e2b0"), Color("f9e9c0"), W.AQUA, Color("cfeaf0"), Color("bfe0ea"), Color("8fc6d8")], opt)
	H._carpet(k, "u_shark", W.CORAL, W.SUNNY)
	H._rail(k, "u_shark", W.GOLD)
	_ports(k, [2.4, 6.6, 10.8], 3.1, 0.52)
	for i in 14:                                       # Bauklötze
		var g := 1.0 if i < 7 else -1.0
		var q := i % 7
		k.paint(W.REEF[(i * 2 + 1) % 6], 0.4).push(Vector3(g * [3.5, 4.15, 3.85, 3.95, 3.8, 3.7, 4.2][q], [0.32, 0.32, 0.96, 1.60, 2.24, 0.32, 0.32][q], ([4.4, 4.5, 4.45, 4.4, 4.5, 11.8, 11.2] if g > 0 else [9.8, 9.7, 9.8, 9.7, 9.8, 2.2, 2.9])[q]), Vector3(0, i * 23, 0)).rbox(Vector3(0.64, 0.64, 0.64), 0.08, 2).pop()
	k.push(Vector3(-3.6, 0, 6.6))                      # Bällebad in einer Muschel
	k.push(Vector3(0, 0.15, -1.3), Vector3(90, 0, 0), Vector3(1.8, 1.8, 1.8))
	W.shell(k, Vector3.ZERO, 1.0, W.PINK, Vector3.ZERO, 0.42, W.PEARL, 11)
	k.pop()
	for i in 40:
		var a := i * 2.39996
		var q := sqrt(i / 40.0) * 1.05
		k.paint(W.REEF[i % 6], 0.5).push(Vector3(cos(a) * q, 0.52 + 0.10 * sin(i * 1.7), sin(a) * q - 0.1)).ball(0.18, 8).pop()
	k.pop()
	for i in 6:                                        # Mobile unter der Decke
		var p := Vector3(sin(i * 2.0) * 1.8, 4.0 - 0.3 * (i % 2), 2.0 + i * 2.0)
		k.paint(W.PEARL, 0.4).rod(p + Vector3(0, 0.95, 0), p, 0.012, 4)
		if i % 2:
			W.starfish(k, p - Vector3(0, 0.25, 0), 0.30, W.REEF[i], Vector3(0, 180, 0), true)
		else:
			k.push(p - Vector3(0, 0.2, 0), Vector3(0, i * 50, 0), Vector3.ONE * 0.8)
			D.fish(k, W.REEF[i], W.PEARL, i % 3)
			k.pop()
	o["room_u_shark"] = k


const PEARLS := [Vector3(-3.1, 0, 3.9), Vector3(3.1, 0, 5.8), Vector3(-3.1, 0, 7.8), Vector3(3.1, 0, 9.8), Vector3(-3.0, 0, 11.8)]


static func _perches(o: Dictionary) -> void:       ## hoch versteckte Krebskinder sitzen auf einer Pilzkoralle
	for id: String in HouseRooms.LIST:
		if HouseRooms.LIST[id].kind != "wreck":
			continue
		for p: Vector3 in HouseRooms.LIST[id].peek:
			if p.y > 2.0:
				(o["room_" + id] as MeshKit).paint(W.REEF[int(absf(p.x * 3.0)) % 6], 0.3).push(p + Vector3(0, -0.60, -0.05)).lathe([Vector2(0.10, -0.30), Vector2(0.60, 0.0), Vector2(0.52, 0.16), Vector2(0, 0.20)], 15).pop()


# --- Umbauten: was bei Super und Mega dazukommt --------------------------------------------------------------------

static func _more(o: Dictionary) -> void:
	var k := G._new(o, "moby_2")                       # Walkinder
	for e: Array in [[-5.4, 4.5, 2.3, 1.7, 118.0], [5.2, 5.0, 3.0, 1.45, 64.0]]:
		k.push(Vector3(e[0], e[1], e[2]), Vector3(-6, e[4], 0))
		D.whale(k, float(e[3]) * 1.15, [W.AQUA, W.LILA][int(e[0] > 0)])
		k.pop()
		W.bubbles(k, Vector3(e[0], float(e[1]) + 0.9, e[2]), 6, 1.4, 0.13)
	k = G._new(o, "moby_3")                            # Krone für den Wal
	k.push(D.BELLY + Vector3(-2.5, 2.10, 0), Vector3(0, 0, 4))
	k.paint(W.GOLD, 0.9, 0.2).lathe([Vector2(1.02, 0), Vector2(1.20, 0.62), Vector2(1.10, 0.62), Vector2(0.94, 0.08), Vector2(0, 0.08)], 30)
	for i in 9:
		var a := TAU * i / 9.0
		k.paint(W.GOLD, 0.9, 0.2).push(Vector3(cos(a) * 1.13, 0.55, sin(a) * 1.13)).lathe([Vector2(0.28, 0), Vector2(0, 0.72)], 8).pop()
		W.pearl(k, Vector3(cos(a) * 1.13, 1.33, sin(a) * 1.13), 0.16, W.PEARL, 0.4)
		k.paint(W.REEF[i % 6], 0.9, 0.35).push(Vector3(cos(a + 0.35) * 1.13, 0.30, sin(a + 0.35) * 1.13)).ball(0.13, 9).pop()
	k.pop()
	k = G._new(o, "seahorses_2")
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var p := Vector3(sin(a) * 4.45, 0.05, -1.0 + cos(a) * 4.45)
		if absf(p.x) > 4.7 or p.z > 2.6 or p.z < -4.8:
			p = p.move_toward(Vector3(0, 0.05, -1.0), 0.35)
		k.paint(W.LILA, 0.35).push(p).lathe([Vector2(0.20, 0), Vector2(0.10, 0.2), Vector2(0.09, 1.0), Vector2(0.17, 1.1), Vector2(0, 1.12)], 11).pop()
		if i % 2:
			W.pearl(k, p + Vector3(0, 1.36, 0), 0.26, W.PEARL, 0.7)
		else:
			W.starfish(k, p + Vector3(0, 1.42, 0), 0.34, W.SUNNY, Vector3(0, rad_to_deg(a), 0), true)
	k = G._new(o, "seahorses_3")                       # Korallenbögen
	for g: float in [-1.0, 1.0]:
		var pts := []
		for i in 13:
			var t := i / 12.0 * PI
			pts.push_back(Vector3(g * 4.55, 0.1 + sin(t) * 6.6, -1.0 - cos(t) * 3.7))
		k.paint(W.CORAL, 0.35, 0.15).tube(pts, 0.22, 10)
		for i in range(1, 12):
			W.pearl(k, pts[i] + Vector3(g * 0.10, 0.10, 0), 0.20, [W.PEARL, W.SUNNY][i % 2], 0.9)
			if i % 3 == 0:
				W.coral(k, pts[i], 0.9, W.PINK, i, 4)
	k.paint(W.GOLD, 0.8).push(Vector3(0, 6.35, -1.0)).lathe([Vector2(0.5, 0), Vector2(0.62, 0.22), Vector2(0, 0.24)], 18).pop()
	W.pearl(k, Vector3(0, 7.15, -1.0), 0.78, Color("fff4ea"), 0.8)
	k = G._new(o, "medusa_2")
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		var p := Vector3(sin(a) * 4.1, 1.7 + 0.5 * (i % 2), -1.0 + cos(a) * 3.6)
		k.paint(W.TEAL, 0.3).tube([Vector3(p.x, 0.05, p.z), Vector3(p.x + 0.08, p.y * 0.6, p.z), Vector3(p.x, p.y + 0.6, p.z), Vector3(p.x * 0.95, p.y + 0.72, p.z)], [0.08, 0.055, 0.045, 0.03], 7)
		W.lantern(k, Vector3(p.x * 0.93, p.y + 0.28, p.z), 1.9, W.REEF[i])
	k = G._new(o, "medusa_3")                          # Thron und Dreizack oben auf dem Riff
	k.push(Vector3(0, 8.0, -1.0))
	W.shell(k, Vector3(0, 0.0, -0.45), 1.5, W.SUNNY, Vector3(-6, 0, 0), 0.26, W.PEARL, 11)
	k.paint(W.GOLD, 0.8, 0.15).lathe([Vector2(0.95, -0.30), Vector2(1.10, 0.0), Vector2(0, 0.05)], 24)
	trident(k, Vector3(0.95, -0.1, 0.2), 2.6)
	crab(k, Vector3(0, 0.05, 0.1), 0.95, W.CORAL, 1.0)
	k.pop()
	k = G._new(o, "clams_2")
	for i in 6:
		var a := TAU * i / 6.0
		W.starfish(k, Vector3(sin(a) * 4.42, 0.72, -1.0 + cos(a) * minf(4.3, 3.62 if cos(a) > 0.8 else 4.2)), 0.52, W.REEF[i], Vector3(-8, rad_to_deg(a), 12 * (1 if i % 2 else -1)), true)
	k = G._new(o, "clams_3")                           # Muschelbogen
	var pts2 := []
	for i in 17:
		var t := i / 16.0 * PI
		pts2.push_back(Vector3(-cos(t) * 4.5, 0.1 + sin(t) * 5.6, -1.0))
	k.paint(W.LILA, 0.4).tube(pts2, 0.17, 10)
	for i in range(1, 16):
		W.shell(k, pts2[i] + Vector3(0, -0.10, 0.10), 0.52, W.REEF[i % 6], Vector3(0, 0, -90 + rad_to_deg(PI - i / 16.0 * PI)), 0.3, W.PEARL, 7)
		W.pearl(k, pts2[i] + Vector3(0, 0, 0.22), 0.11, W.PEARL, 0.9)
	k = G._new(o, "manta_2")
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		var p := Vector3(5.2 * signf(sin(a)), 4.6 + 0.6 * (i % 2), -1.1 + 4.2 * signf(cos(a)))
		k.push(p, Vector3(-8, rad_to_deg(a) + 90, 14), Vector3.ONE * 0.72)
		D.manta(k, [W.AQUA, W.PINK, W.LILA, W.TEAL, W.CORAL][i])
		k.pop()
		k.paint(W.PEARL, 0.7).rod(Vector3(p.x, 0.05, p.z), p, 0.018, 4)
	k = G._new(o, "manta_3")                           # versunkener Tempel
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var p := Vector3(sin(a) * 5.35, 0.05, -1.0 + cos(a) * 4.55)
		if p.z > 3.0:
			p.z = 3.0
		var hh := 5.4 if i % 3 != 1 else 3.2
		k.push(p)
		k.paint(W.PEARL2, 0.25).lathe([Vector2(0.52, 0), Vector2(0.50, 0.22), Vector2(0.33, 0.34), Vector2(0.27, hh - 0.25), Vector2(0.44, hh), Vector2(0, hh)], 16)
		k.paint(W.GOLD, 0.7).push(Vector3(0, hh - 0.22, 0)).torus(0.34, 0.05, 16, 5).pop()
		if hh > 4.0:
			W.pearl(k, Vector3(0, hh + 0.26, 0), 0.30, W.PEARL, 0.7)
		else:
			W.anemone(k, Vector3(0, hh, 0), 0.5, W.PINK, i)
		k.pop()
	k = G._new(o, "puffer_2")
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		k.push(Vector3(sin(a) * 4.7, 0.95 + 0.3 * (i % 2), -1.0 + cos(a) * 4.2), Vector3(0, rad_to_deg(a), 0), Vector3.ONE * 0.42)
		_puff_kid(k, [W.CORAL, W.AQUA, W.LILA, W.PINK][i])
		k.pop()
		W.bubbles(k, Vector3(sin(a) * 4.7, 0.1, -1.0 + cos(a) * 4.2), 3, 0.5, 0.10)
	k = G._new(o, "puffer_3")                          # Blasenkranz und Dreizacke
	for g: float in [-1.0, 1.0]:
		trident(k, Vector3(g * 4.5, 0.05, -4.6), 6.0)
		trident(k, Vector3(g * 4.5, 0.05, 2.2), 3.6)
	for i in 26:
		var a := TAU * i / 26.0
		W.bubble(k, Vector3(sin(a) * 4.0, 6.0 + 0.45 * sin(a * 3.0), -1.0 + cos(a) * 3.8), 0.30 + 0.12 * (i % 3))
	k = G._new(o, "kraken_2")
	for g: float in [-1.0, 1.0]:
		_barrel(k, Vector3(g * 4.45, 0.08, 1.35), 0.95)
		_barrel(k, Vector3(g * 3.75, 0.45, 1.55), 0.80, W.DRIFT, Vector3(90, g * 30, 0))
		k.paint(W.DRIFT, 0.2).tube([Vector3(g * 4.55, 0.05, 0.75), Vector3(g * 4.55, 2.3, 0.75), Vector3(g * 4.35, 2.55, 0.75), Vector3(g * 4.10, 2.45, 0.75)], 0.06, 7)
		W.lantern(k, Vector3(g * 4.10, 2.05, 0.75), 1.6, [W.PINK, W.AQUA][int(g > 0)])
	k = G._new(o, "kraken_3")                          # zwei Leuchttürme, dazwischen eine Goldkette
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 4.35, 0.05, -3.25))
		for i in 5:
			k.paint([W.CORAL, W.PEARL][i % 2], 0.35).push(Vector3(0, 0.1 + i * 1.1, 0)).lathe([Vector2(0.62 - i * 0.06, 0), Vector2(0.56 - i * 0.06, 1.1), Vector2(0, 1.1)], 18).pop()
		k.paint(W.GOLD, 0.7).push(Vector3(0, 5.6, 0)).cyl(0.52, 0.14, 0.04, 18).pop()
		k.paint(Color("fff2b0"), 0.7, 1.6).push(Vector3(0, 5.75, 0)).cyl(0.28, 0.62, 0.05, 14).pop()
		W.spire(k, Vector3(0, 6.38, 0), 0.58, 0.85, W.TEAL, W.PEARL, 3.0)
		W.porthole(k, Vector3(0, 2.6, 0.45), 0.20)
		k.pop()
	for i in 23:
		var t := i / 22.0
		k.paint(W.GOLD, 0.85, 0.2).push(Vector3(lerpf(-4.0, 4.0, t), 6.55 - sin(t * PI) * 0.55, -3.2), Vector3(90 * (i % 2), 0, 90)).torus(0.17, 0.05, 12, 5).pop()
	k = G._new(o, "turtles_2")
	for i in 5:
		var p: Vector3 = [Vector3(-3.4, 0.1, 0.4), Vector3(2.4, 0.1, 0.5), Vector3(-1.0, 0.1, -1.9), Vector3(6.3, 0.1, -1.0), Vector3(-6.4, 0.1, -1.5)][i]
		W.bed(k.push(p), 1.3, 1.2, 0.30)
		k.push(Vector3(0, 0.22, 0), Vector3(-28, i * 71, 0), Vector3.ONE * 0.62)
		D.turtle(k, W.KELP, W.REEF[i])
		k.pop()
		k.pop()
	k = G._new(o, "turtles_3")                         # Korallentor
	for x: float in [-1.5, 1.2]:                       # quer über der Rinne: Man schwimmt hindurch
		var arc := []
		for i in 15:
			var t := i / 14.0 * PI
			arc.push_back(Vector3(x, 0.1 + sin(t) * 7.0, -4.9 - cos(t) * 1.25))
		k.paint(W.PINK if x < 0.0 else W.CORAL, 0.35).tube(arc, 0.26, 10)
		for i in range(4, 11):
			W.coral(k, arc[i] + Vector3(0, 0.12, 0), 0.9 + 0.3 * (i % 2), W.REEF[i % 6], i, 4)
		for i in range(1, 14):
			for g: float in [-1.0, 1.0]:
				W.pearl(k, arc[i] + Vector3(g * 0.27, 0, 0), 0.11, W.PEARL, 0.9)
	k = G._new(o, "subs_2")
	for i in 6:
		var p: Vector3 = [Vector3(-6.4, 3.9, 3.0), Vector3(6.4, 3.8, 3.5), Vector3(-2.6, 2.6, 0.4), Vector3(2.8, 2.7, 0.4), Vector3(-3.9, 6.0, -2.9), Vector3(3.9, 5.7, -2.9)][i]
		k.push(p, Vector3(6, i * 60, 8), Vector3.ONE * 0.55)
		D.jelly(k, W.REEF[(i * 2 + 2) % 6], 7, 1.8)
		k.pop()
		k.paint(W.PEARL, 0.7).rod(Vector3(p.x, 0.05, p.z), p, 0.016, 4)
	k = G._new(o, "subs_3")                            # Kuppelstadt hinter der Höhle
	for e: Array in [[-3.6, 6.6, 0.9, W.TEAL], [-1.3, 8.0, 1.15, W.LILA], [1.3, 7.2, 1.0, W.CORAL], [3.6, 6.2, 0.85, W.SUNNY]]:
		k.push(Vector3(e[0], 3.7, -4.9))                 # sitzt auf dem Riff, darunter fahren die Boote
		var r: float = e[2]
		var hh: float = float(e[1]) - 3.7
		k.paint((e[3] as Color).lerp(W.PEARL, 0.35), 0.3).lathe([Vector2(r * 0.78, 0), Vector2(r * 0.62, 0.5), Vector2(r * 0.60, hh - r * 1.1), Vector2(r * 0.95, hh - r * 0.8), Vector2(0, hh - r * 0.8)], 18)
		k.paint(Color("bff0f8"), 0.95, 0.45).push(Vector3(0, hh - r * 0.8, 0)).lathe([Vector2(r * 0.86, 0), Vector2(r * 0.84, r * 0.35), Vector2(r * 0.55, r * 0.78), Vector2(0, r * 0.95)], 22).pop()
		k.paint(W.GOLD, 0.7).push(Vector3(0, hh - r * 0.78, 0)).torus(r * 0.90, 0.08, 24, 6).pop()
		for i in 3:
			W.porthole(k, Vector3(0, hh - r * 1.3 - i * 0.75, r * 0.60), 0.22)
		k.pop()
	k = G._new(o, "wreck_2")
	for g: float in [-1.0, 1.0]:                       # Wachkrebse mit Laterne
		k.push(Vector3(g * 4.40, 0.10, 2.10), Vector3(0, -g * 18, 0))
		crab(k, Vector3.ZERO, 0.95, [W.CORAL, W.LILA][int(g > 0)], 0.6, 1, W.SUNNY)
		k.paint(W.GOLD, 0.7).tube([Vector3(g * -0.86, 0.5, 0.25), Vector3(g * -0.86, 1.85, 0.25), Vector3(g * -0.74, 2.05, 0.25), Vector3(g * -0.58, 1.98, 0.25)], 0.032, 6)
		W.lantern(k, Vector3(g * -0.58, 1.62, 0.25), 1.05, [W.PINK, W.AQUA][int(g > 0)])
		k.pop()
	k = G._new(o, "wreck_3")                           # volle Segel und Gold am Heck
	for e: Array in [[-2.9, 3.4, 4.6, W.CORAL], [1.25, 3.2, 5.2, W.TEAL]]:
		k.push(Vector3(e[0], e[1], -2.95))
		k.paint(W.DRIFT, 0.2).lathe([Vector2(0.17, 0), Vector2(0.12, e[2]), Vector2(0, float(e[2]) + 0.1)], 10)
		for q in 2:
			var w: float = [1.45, 1.05][q]
			for side in 2:
				var first := k.v.size()
				for a in 7:
					for i in 13:
						var u := i / 12.0
						var t := a / 6.0
						k.paint([W.PEARL, e[3]][(i / 2) % 2], 0.2)
						k._vert(Vector3(lerpf(-w, w, u) * (1.0 - 0.10 * t), 2.5 + q * 1.75 - t * 1.6, 0.20 + 0.55 * sin(t * PI * 0.85 + 0.2) * sin(u * PI) - side * 0.02), Vector3(0, 0, 1.0 - 2.0 * side))
				k._grid(first, 13, 7)
			k.paint(W.DRIFT, 0.2).push(Vector3(0, 2.55 + q * 1.75, 0.12), Vector3(0, 0, 90)).push(Vector3(0, -w - 0.1, 0)).cyl(0.06, w * 2.0 + 0.2, 0.02, 8).pop().pop()
		k.paint(e[3], 0.3).push(Vector3(0.42, float(e[2]) + 0.05, 0)).prism(PackedVector2Array([Vector2(-0.42, -0.22), Vector2(0.48, 0.0), Vector2(-0.42, 0.24)]), 0.04).pop()
		k.pop()
	_heap(k, Vector3(3.3, 5.22, -2.65), 1.0, 0.75, 34)


static func trident(k: MeshKit, p: Vector3, h: float) -> void:
	var s := h / 3.0
	k.push(p)
	k.paint(W.GOLD, 0.85, 0.2).rod(Vector3.ZERO, Vector3(0, h, 0), 0.050 * s + 0.02, 8)
	k.tube([Vector3(-0.36 * s, h, 0), Vector3(-0.34 * s, h - 0.38 * s, 0), Vector3(0, h - 0.52 * s, 0), Vector3(0.34 * s, h - 0.38 * s, 0), Vector3(0.36 * s, h, 0)], 0.05 * s + 0.01, 8)
	for x: float in [-0.36, 0.0, 0.36]:
		k.push(Vector3(x * s, h - (0.02 if x != 0.0 else -0.10) * s, 0)).lathe([Vector2(0.12 * s, 0), Vector2(0, 0.26 * s)], 7).pop()
	k.pop()


static func _puff_kid(k: MeshKit, c: Color) -> void:       ## kleiner Kugelfisch, Radius 1
	k.paint(c, 0.35).sph(Vector3(1.0, 0.94, 1.0), 20, 13)
	k.paint(W.PEARL, 0.35).push(Vector3(0, -0.16, 0.04)).sph(Vector3(0.96, 0.80, 0.97), 18, 10).pop()
	for i in 26:
		var y := 1.0 - 2.0 * (i + 0.5) / 26.0
		var a := i * 2.39996
		var q := sqrt(1.0 - y * y)
		var d := Vector3(cos(a) * q, y, sin(a) * q)
		if d.z > 0.55 and absf(d.x) < 0.8:
			continue
		k.paint(c.darkened(0.15), 0.35).tube([d * 0.92, d * 1.28], [0.075, 0.006], 5)
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.40, 0.36, 0.78), 0.24)
		k.paint(c.lightened(0.15), 0.35).push(Vector3(g * 1.10, 0.05, 0.0), Vector3(0, g * 20, g * 14)).sph(Vector3(0.30, 0.22, 0.05), 9, 6).pop()
	k.paint(W.CORAL, 0.4).push(Vector3(0, 0.02, 0.98), Vector3(90, 0, 0)).torus(0.16, 0.075, 16, 7).pop()
