class_name ModelsSnow2
extends RefCounted
## Iglu-Geheimnis: das große Iglu von außen, seine Bewohner und die sieben Zimmer (i_… in HouseRooms).

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const W := preload("res://scripts/gfx/dress_snow.gd")
const S := preload("res://scripts/gfx/models_snow.gd")
const H := preload("res://scripts/gfx/models_house.gd")
const SNOW := W.SNOW
const ICE := W.ICE
const ICE2 := W.ICE2
const CRAN := W.CRAN
const PINE := W.PINE
const SKYE := W.SKYE
const COAT := Color("2f3a5c")


static func add(o: Dictionary) -> void:
	_outside(o)
	_people(o)
	_rooms(o)
	_more(o)


static func _outside(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 4, SKYE, CRAN)
	S.floor_(k, 5, 4)
	k.push(Vector3(0, 0, -1.0))
	k.push(Vector3(0, 0, -1.40), Vector3.ZERO, Vector3(1.28, 1.0, 0.48))
	W.igloo(k, Vector3(0, 0.05, 0), 3.45, 6)
	k.pop()
	for g: float in [-1.0, 1.0]:                       # Tunnel: rechts hinein, links heraus
		k.push(Vector3(g * 3.45, 0, -0.35))
		for i in 3:
			k.paint([SNOW, ICE2, SNOW][i], 0.3).push(Vector3(0, 0, -0.55 + i * 0.42)).prism(W._arch(1.02, 2.35), 0.44).pop()
		k.paint(W.DEEP.darkened(0.45), 0.0).push(Vector3(0, 0, 0.30)).prism(W._arch(0.80, 2.05), 0.46).pop()
		for i in 7:                                    # Eisblöcke rund ums Tor
			var a := PI * i / 6.0
			k.paint([ICE, ICE2][i % 2], 0.92, 0.05).push(Vector3(cos(a) * 0.93, 1.45 + sin(a) * 0.80, 0.52), Vector3(0, 0, rad_to_deg(a))).rbox(Vector3(0.24, 0.38, 0.20), 0.06, 1).pop()
		k.pop()
		W.lantern(k, Vector3(g * 2.25, 1.75, 0.40), 1.0)
	# Fensterchen, Ofenrohr, Fischschild
	for e: Array in [[-1.45, 1.75, 0.16], [1.45, 1.75, 0.16]]:
		k.push(Vector3(e[0], e[1], e[2] - 0.02), Vector3(-18, signf(e[0]) * 14, 0))
		k.paint(W.CUT, 0.3).push(Vector3.ZERO, Vector3(90, 0, 0)).cyl(0.42, 0.12, 0.03, 20).pop()
		k.paint(Color("ffdf8a"), 0.4, 1.3).push(Vector3(0, 0, 0.04), Vector3(90, 0, 0)).cyl(0.33, 0.12, 0.02, 20).pop()
		k.paint(W.CUT, 0.3).push(Vector3(0, 0, 0.16)).rbox(Vector3(0.66, 0.05, 0.04), 0.01, 1).pop().push(Vector3(0, 0, 0.16)).rbox(Vector3(0.05, 0.66, 0.04), 0.01, 1).pop()
		k.pop()
	k.paint(W.IRON, 0.65).push(Vector3(1.9, 2.55, -1.7)).cyl(0.17, 1.25, 0.03, 10).pop().push(Vector3(1.9, 3.80, -1.7)).lathe([Vector2(0.30, 0), Vector2(0, 0.24)], 10).pop()
	for i in 3:
		k.paint(SNOW, 0.05).push(Vector3(2.0 + i * 0.16, 4.25 + i * 0.38, -1.7)).ball(0.16 + i * 0.06, 9).pop()
	k.push(Vector3(0, 0.95, 0.48))                     # Holzschild mit Fisch
	k.paint(W.LOG, 0.2).rbox(Vector3(1.55, 0.72, 0.12), 0.06, 2)
	_fish(k, Vector3(0, 0, 0.09), 0.40, Color("f0884a"), 90.0)
	k.pop()
	for g: float in [-0.55, 0.55]:
		k.paint(W.LOG2, 0.2).push(Vector3(g, 0.05, 0.45)).cyl(0.05, 0.9, 0.0, 7).pop()
	k.push(Vector3(-0.1, 3.42, -1.40), Vector3(0, 14, 0))    # Ausguck mit Fernrohr
	W.penguin(k, 1.15, CRAN)
	k.paint(F.GOLD, 0.85).push(Vector3(0.12, 1.06, 0.30), Vector3(82, 0, 0)).lathe([Vector2(0.05, 0), Vector2(0.05, 0.30), Vector2(0.07, 0.32), Vector2(0.075, 0.62), Vector2(0, 0.60)], 10).pop()
	k.pop()
	var rail := []
	for i in 49:
		rail.push_back(ModelsMore.ghost_point(i / 48.0) + Vector3.UP * 0.1)
	k.paint(SKYE, 0.88).tube(rail, 0.06, 6, false)
	k.pop()
	W.fir(k, Vector3(-4.55, 0.05, 1.35), 0.8)
	W.fir(k, Vector3(4.55, 0.05, 1.35), 0.65)
	o["iglu_base"] = k
	k = MeshKit.new()                                  # Wagen: Kistenschlitten
	W.logs(k, Vector3(0, -0.06, 0), Vector3(1.06, 0.34, 1.02), 2)
	for g: float in [-1.0, 1.0]:
		k.paint(CRAN, 0.4).tube([Vector3(g * 0.44, -0.04, -0.60), Vector3(g * 0.44, -0.05, 0.50), Vector3(g * 0.43, 0.06, 0.72), Vector3(g * 0.42, 0.24, 0.72)], 0.045, 7)
		k.push(Vector3(g * 0.33, 0.96, -0.50), Vector3(0, 0, -g * 16)).paint([SKYE, F.HONEY][int(g > 0)], 0.1).ball(0.13, 9).pop()
	k.paint(SKYE, 0.25).push(Vector3(0, 0.29, -0.04)).rbox(Vector3(1.02, 0.10, 0.84), 0.045, 2).pop().push(Vector3(0, 0.62, -0.46), Vector3(-7, 0, 0)).rbox(Vector3(1.06, 0.66, 0.14), 0.065, 2).pop()
	W.flake(k, Vector3(0, 0.62, -0.555), 0.20, SNOW, 180.0)
	k.paint(F.GOLD, 0.7).rod(Vector3(-0.48, 0.62, 0.42), Vector3(0.48, 0.62, 0.42), 0.035)
	for g: float in [-1.0, 1.0]:
		k.rod(Vector3(g * 0.48, 0.62, 0.42), Vector3(g * 0.48, 0.28, 0.46), 0.03)
	o["iglu_cart"] = k


## Fisch, schwimmt nach +z, r = halbe Länge
static func _fish(k: MeshKit, p: Vector3, r: float, c: Color, yaw := 0.0) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * r)
	k.paint(c, 0.75).sph(Vector3(0.30, 0.42, 0.80), 14, 9)
	k.paint(c.lightened(0.3), 0.7).push(Vector3(0, -0.10, 0.08)).sph(Vector3(0.27, 0.32, 0.66), 12, 8).pop()
	k.paint(c.darkened(0.15), 0.6)
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(0, g * 0.16, -0.92), Vector3(g * -36, 0, 0)).sph(Vector3(0.07, 0.13, 0.32), 9, 6).pop()
		M.eye(k, Vector3(g * 0.21, 0.10, 0.52), 0.11, Vector3(g, 0, 0.6))
		k.paint(c.darkened(0.15), 0.6)
	k.push(Vector3(0, 0.42, -0.05)).sph(Vector3(0.05, 0.16, 0.30), 9, 6).pop()
	k.pop()


static func _present(k: MeshKit, p: Vector3, s: float, c: Color, band: Color, yaw := 0.0) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3.ONE * s)
	k.paint(c, 0.4).push(Vector3(0, 0.30, 0)).rbox(Vector3(0.66, 0.60, 0.66), 0.05, 2).pop()
	k.paint(band, 0.5).push(Vector3(0, 0.305, 0)).rbox(Vector3(0.14, 0.62, 0.68), 0.03, 1).pop().push(Vector3(0, 0.305, 0)).rbox(Vector3(0.68, 0.62, 0.14), 0.03, 1).pop()
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.13, 0.70, 0), Vector3(0, 0, g * -34)).sph(Vector3(0.16, 0.10, 0.08), 10, 6).pop()
	k.push(Vector3(0, 0.66, 0)).ball(0.06, 8).pop()
	k.pop()


static func _seal(k: MeshKit, c := Color("9fb0c8")) -> void:
	S.egg(k, Vector3(0, 0.34, -0.10), Vector3(0.36, 0.32, 0.62), c, Vector3(-14, 0, 0), 0.65, 18)
	S.egg(k, Vector3(0, 0.80, 0.34), Vector3(0.31, 0.29, 0.30), c, Vector3.ZERO, 0.65, 16)
	S.egg(k, Vector3(0, 0.42, 0.12), Vector3(0.28, 0.32, 0.36), SNOW, Vector3(-14, 0, 0), 0.65, 14)
	for g: float in [-1.0, 1.0]:
		S.egg(k, Vector3(g * 0.09, 0.71, 0.58), Vector3(0.12, 0.09, 0.10), SNOW, Vector3.ZERO, 0.65, 10)
		S.egg(k, Vector3(g * 0.15, 0.86, 0.57), Vector3(0.055, 0.075, 0.03), S.NOSE, Vector3.ZERO, 0.9, 10)
		k.paint(Color.WHITE, 0.9, 0.4).push(Vector3(g * 0.15 + 0.015, 0.89, 0.60)).ball(0.018, 6).pop()
		S.egg(k, Vector3(g * 0.38, 0.18, 0.22), Vector3(0.24, 0.05, 0.13), c.darkened(0.08), Vector3(0, g * 26, -g * 12), 0.65, 10)
		S.egg(k, Vector3(g * 0.13, 0.16, -0.78), Vector3(0.10, 0.05, 0.22), c.darkened(0.08), Vector3(0, -g * 26, 0), 0.65, 9)
	S.egg(k, Vector3(0, 0.765, 0.665), Vector3(0.05, 0.035, 0.03), S.NOSE, Vector3.ZERO, 0.9, 8)


static func _people(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.penguin(k, 1.2, CRAN, 1.0)
	o["pin_a"] = k
	k = MeshKit.new()
	W.penguin(k, 1.2, F.HONEY)
	k.push(Vector3(0, 1.055, -0.045), Vector3(-13, 0, 0))
	W.cap(k, PINE, 0.265)
	k.pop()
	o["pin_b"] = k
	k = MeshKit.new()                                  # Koch mit Kelle
	W.penguin(k, 1.25, F.CREAM)
	k.paint(Color.WHITE, 0.2).push(Vector3(0, 1.24, 0.0)).cyl(0.24, 0.20, 0.04, 16).pop()
	for i in 7:
		var a := TAU * i / 7
		k.push(Vector3(cos(a) * 0.17, 1.52, sin(a) * 0.17)).ball(0.15, 9).pop()
	k.push(Vector3(0, 0.44, 0.30)).sph(Vector3(0.23, 0.28, 0.08), 12, 8).pop()
	k.paint(W.LOG, 0.3).rod(Vector3(0.50, 0.38, 0.16), Vector3(0.64, 1.10, 0.30), 0.03, 6)
	k.paint(Color("c3cddb"), 0.9).push(Vector3(0.66, 1.16, 0.32)).sph(Vector3(0.13, 0.09, 0.13), 11, 7).pop()
	o["pin_cook"] = k
	k = MeshKit.new()                                  # rutscht auf dem Bauch, nach +z
	k.push(Vector3(0, 0.30, -0.55), Vector3(82, 0, 0))
	W.penguin(k, 1.15, SKYE, 0.4)
	k.pop()
	o["pin_slide"] = k
	k = MeshKit.new()                                  # trägt ein Geschenk
	W.penguin(k, 1.2, PINE)
	k.push(Vector3(0, 1.055, -0.045), Vector3(-13, 0, 0))
	W.cap(k, CRAN, 0.265)
	k.pop()
	_present(k, Vector3(0, 0.30, 0.46), 0.62, F.HONEY, CRAN, 14)
	o["pin_gift"] = k
	k = MeshKit.new()                                  # DJ mit Kopfhörern
	W.penguin(k, 1.3, Color("a56fd0"), 1.0)
	k.paint(CRAN, 0.6).tube([Vector3(-0.31, 1.12, 0), Vector3(-0.24, 1.36, 0), Vector3(0, 1.45, 0), Vector3(0.24, 1.36, 0), Vector3(0.31, 1.12, 0)], 0.035, 7)
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.32, 1.09, 0.01), Vector3(0, 0, 90)).cyl(0.12, 0.08, 0.02, 14).pop()
	o["pin_dj"] = k
	k = MeshKit.new()                                  # schlafender Bär unter der Decke, liegt längs z
	S.egg(k, Vector3(0, 0.45, -0.5), Vector3(0.92, 0.70, 1.25), Color("fdfaf2"), Vector3.ZERO, 0.12, 24)
	k.paint(CRAN, 0.1).push(Vector3(0, 0.50, -0.72)).sph(Vector3(0.99, 0.74, 1.14), 24, 14).pop()
	for i in 5:
		W.flake(k, Vector3(sin(i * 1.2 - 2.4) * 0.62, 1.12 - absf(sin(i * 1.2 - 2.4)) * 0.22, -0.55 - i * 0.12), 0.16, SNOW)
	S.bear_head(k, Vector3(0, 0.92, 0.72), 0.74, true)
	k.push(Vector3(0, 1.28, 0.58), Vector3(-8, 0, 8))
	k.paint(SKYE, 0.1).tube([Vector3(0, 0, 0), Vector3(0.08, 0.50, -0.05), Vector3(0.42, 0.72, 0), Vector3(0.78, 0.50, 0.1)], [0.50, 0.36, 0.20, 0.08], 16)
	k.paint(SNOW, 0.1).torus(0.50, 0.11, 22, 7).push(Vector3(0.84, 0.42, 0.12)).ball(0.15, 10).pop()
	k.pop()
	for g: float in [-1.0, 1.0]:
		S.egg(k, Vector3(g * 0.62, 0.42, 1.02), Vector3(0.26, 0.20, 0.34), Color("fdfaf2"), Vector3.ZERO, 0.12, 13)
	o["pin_bear"] = k
	k = MeshKit.new()                                  # kleiner Bär
	S.egg(k, Vector3(0, 0.42, 0), Vector3(0.42, 0.44, 0.36), Color("fdfaf2"), Vector3.ZERO, 0.12, 16)
	S.bear_head(k, Vector3(0, 1.02, 0.05), 0.40)
	k.paint(F.HONEY, 0.1).push(Vector3(0, 0.73, 0.03)).torus(0.30, 0.08, 18, 7).pop()
	for g: float in [-1.0, 1.0]:
		S.egg(k, Vector3(g * 0.24, 0.10, 0.30), Vector3(0.15, 0.12, 0.20), Color("fdfaf2"), Vector3.ZERO, 0.12, 10)
		k.paint(Color("fdfaf2"), 0.12).tube([Vector3(g * 0.32, 0.62, 0.02), Vector3(g * 0.52, 0.70, 0.12), Vector3(g * 0.56, 0.92, 0.18)], [0.13, 0.12, 0.11], 9)
	o["pin_cub"] = k
	k = MeshKit.new()                                  # Robbe mit Ball
	_seal(k)
	o["pin_seal"] = k
	k = MeshKit.new()
	k.lathe([Vector2(0, -0.30), Vector2(0.15, -0.26), Vector2(0.26, -0.15), Vector2(0.30, 0), Vector2(0.26, 0.15), Vector2(0.15, 0.26), Vector2(0, 0.30)], 18, [CRAN, SNOW, SKYE, SNOW, F.HONEY, SNOW])
	o["pin_ball"] = k
	for i in 2:
		k = MeshKit.new()
		_fish(k, Vector3.ZERO, 0.42, [Color("f0884a"), Color("4fb0c8")][i])
		o["pin_fish%d" % i] = k
	k = MeshKit.new()                                  # Wal hinter der Eisscheibe
	S.egg(k, Vector3.ZERO, Vector3(0.75, 0.80, 1.75), Color("4d7fb5"), Vector3.ZERO, 0.65, 26)
	S.egg(k, Vector3(0, -0.22, 0.25), Vector3(0.66, 0.62, 1.50), Color("cfe3f2"), Vector3.ZERO, 0.65, 22)
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.62, 0.18, 1.05), 0.12, Vector3(g, 0, 0.4))
		k.paint(Color("44729f"), 0.65).push(Vector3(g * 0.80, -0.30, 0.35), Vector3(0, g * 20, -g * 30)).sph(Vector3(0.44, 0.08, 0.26), 12, 7).pop()
		k.push(Vector3(g * 0.34, 0.24, -1.95), Vector3(0, -g * 38, 0)).sph(Vector3(0.24, 0.08, 0.44), 11, 6).pop()
	o["pin_whale"] = k
	for i in 3:
		k = MeshKit.new()
		_present(k, Vector3.ZERO, 0.85, [CRAN, SKYE, PINE][i], [F.HONEY, SNOW, CRAN][i])
		o["pin_box%d" % i] = k
	k = MeshKit.new()                                  # Discokugel
	k.paint(Color("dfe8f6"), 0.95).ball(0.50, 20)
	for i in 60:
		var y := 1.0 - 2.0 * (i + 0.5) / 60.0
		var a := i * 2.39996
		var q := sqrt(1.0 - y * y)
		k.paint([Color("ffd0ec"), Color("c8f4ff"), Color("fff0b8"), Color("d8ffd8")][i % 4], 0.95, 0.9).push(Vector3(cos(a) * q, y, sin(a) * q) * 0.49, Vector3(0, 90 - rad_to_deg(a), 0)).push(Vector3.ZERO, Vector3(-rad_to_deg(asin(y)), 0, 0)).rbox(Vector3(0.11, 0.11, 0.04), 0.01, 1).pop().pop()
	k.paint(W.IRON, 0.6).rod(Vector3(0, 0.48, 0), Vector3(0, 1.6, 0), 0.02, 5)
	o["pin_disco"] = k
	k = MeshKit.new()                                  # Eiszapfen, der klirrt; hängt im Ursprung
	k.paint(ICE2, 0.95, 0.35).push(Vector3(0, -1.5, 0)).lathe([Vector2(0, 0), Vector2(0.10, 0.6), Vector2(0.24, 1.5)], 7).pop()
	o["pin_icicle"] = k
	for gold in 2:
		k = MeshKit.new()
		k.push(Vector3(0, -0.80, 0), Vector3.ZERO, Vector3.ONE * 1.0)
		var c := COAT if gold == 0 else Color("e8a92e")
		k.paint(c, 0.62).push(Vector3(0, 0.84, 0.01)).sph(Vector3(0.30, 0.275, 0.27), 16, 11).pop()
		k.paint(SNOW if gold == 0 else Color("fff0b0"), 0.4)
		for g: float in [-1.0, 1.0]:
			k.push(Vector3(g * 0.11, 0.83, 0.085)).sph(Vector3(0.16, 0.18, 0.21), 12, 8).pop()
		for g: float in [-1.0, 1.0]:
			M.eye(k, Vector3(g * 0.12, 0.90, 0.255), 0.056)
			k.paint(Color("f6a5b5"), 0.2).push(Vector3(g * 0.20, 0.79, 0.225)).sph(Vector3(0.045, 0.03, 0.025), 7, 4).pop()
		k.paint(Color("f3a13f"), 0.4).push(Vector3(0, 0.81, 0.31)).sph(Vector3(0.07, 0.04, 0.11), 10, 6).pop()
		k.push(Vector3(0, 0.955, -0.035), Vector3(-14, 0, 0))
		W.cap(k, [CRAN, Color("fff0b0")][gold], 0.30)
		k.pop()
		if gold:
			for i in 4:
				k.paint(Color("fff0b0"), 0.6, 1.4).push(Vector3(cos(i * TAU / 4 + 0.7) * 0.48, 0.9 + sin(i * TAU / 4 + 0.7) * 0.42, 0)).prism(MeshKit.star(4, 0.08, 0.028), 0.03).pop()
		k.pop()
		o["pin_peek%d" % gold] = k


# --- Zimmer ------------------------------------------------------------------------------------------------------------------

static func _icicles(k: MeshKit, n: int, seed_: float, big := 1.0) -> void:
	for i in n:
		var p := Vector3(sin(i * 12.9 + seed_) * 4.6, 5.0, fposmod(i * 3.77 + seed_, 13.4) + 0.3)
		if absf(p.x) < 1.2:
			p.x = 1.5 * signf(p.x + 0.01)
		var l := (0.5 + 0.55 * absf(sin(i * 2.3))) * big
		k.paint([ICE, ICE2][i % 2], 0.95, 0.30).push(p - Vector3(0, l, 0)).lathe([Vector2(0, 0), Vector2(0.06 * big, l * 0.45), Vector2(0.15 * big, l)], 6).pop()


static func _blocks(k: MeshKit) -> void:            ## Fugen der Schneeblöcke an den Wänden
	k.paint(ICE, 0.5, 0.10)
	for g: float in [-1.0, 1.0]:
		for y in 4:
			H._flat(k, Vector3(g * 4.90, 1.75 + y * 0.85, 7.0), Vector3(0.03, 0.045, 14.0))
			for z in 9:
				H._flat(k, Vector3(g * 4.90, 2.17 + y * 0.85, 0.8 + z * 1.55 + 0.75 * (y % 2)), Vector3(0.03, 0.85, 0.045))


static func _rooms(o: Dictionary) -> void:
	var wall := Color("b9d9ee")
	var opt := {"frame": F.GOLD}
	# 1. Eiszapfenhalle
	var k := H._shell([wall, wall.lightened(0.08), SKYE, ICE2, Color("bfe2f3"), Color("8fb4d8")], opt)
	_blocks(k)
	H._carpet(k, "i_hall", CRAN, F.CREAM)
	H._rail(k, "i_hall", F.GOLD)
	_icicles(k, 46, 0.0, 1.35)
	for i in 5:
		for g: float in [-1.0, 1.0]:
			W.shard(k, Vector3(g * 4.35, 0, 1.6 + i * 2.7), 2.1 + 0.6 * ((i + int(g > 0)) % 2), 0.36, Vector3(0, 0, g * 6), ICE)
			W.shard(k, Vector3(g * 3.95, 0, 2.0 + i * 2.7), 1.1, 0.24, Vector3(0, 0, g * 20), ICE2)
			W.lantern(k, Vector3(g * 4.7, 3.0, 2.9 + i * 2.6), 1.2)
	o["room_i_hall"] = k
	# 2. Fischküche
	k = H._shell([Color("e8c79a"), Color("f0d3aa"), W.LOG, Color("f3ead8"), Color("b9d3e6"), W.LOG2], opt)
	H._rail(k, "i_kitchen", F.GOLD)
	k.push(Vector3(2.9, 0, 7.2))                       # Herd mit Riesentopf
	k.paint(W.IRON, 0.6).push(Vector3(0, 0.55, 0)).rbox(Vector3(2.0, 1.1, 1.8), 0.10, 2).pop()
	k.paint(Color("ff9a3c"), 0.4, 1.7).push(Vector3(-1.0, 0.48, 0)).rbox(Vector3(0.06, 0.55, 1.0), 0.02, 1).pop()
	k.paint(CRAN, 0.7).push(Vector3(0, 1.10, 0)).lathe([Vector2(0.62, 0), Vector2(0.80, 0.16), Vector2(0.80, 0.82), Vector2(0.88, 0.90), Vector2(0.78, 0.92), Vector2(0.74, 0.74), Vector2(0, 0.74)], 26).pop()
	k.paint(Color("ffb55a"), 0.8, 0.4).push(Vector3(0, 1.84, 0)).cyl(0.75, 0.03, 0.01, 24).pop()
	for i in 9:
		k.paint([Color("7dbb5a"), Color("f0703f"), F.CREAM][i % 3], 0.4).push(Vector3(cos(i * 2.4) * 0.45, 1.90, sin(i * 2.4) * 0.45), Vector3(0, i * 40, 0)).rbox(Vector3(0.17, 0.10, 0.17), 0.04, 1).pop()
	k.paint(W.IRON, 0.6).push(Vector3(0.5, 1.1, -0.6)).cyl(0.16, 3.9, 0.02, 10).pop()
	k.pop()
	k.paint(W.LOG, 0.3).push(Vector3(-3.4, 0.95, 6.4)).rbox(Vector3(1.8, 0.14, 5.4), 0.05, 1).pop()       # Tisch mit Fischen und Schüsseln
	for z: float in [4.1, 8.7]:
		k.push(Vector3(-3.4, 0.45, z)).rbox(Vector3(1.3, 0.9, 0.2), 0.05, 1).pop()
	for i in 6:
		if i % 2 == 0:
			_fish(k, Vector3(-3.2, 1.16, 4.3 + i * 0.85), 0.42, [Color("f0884a"), Color("4fb0c8"), Color("d8658a")][i / 2], 60.0 + i * 25)
		else:
			k.push(Vector3(-3.5, 1.02, 4.3 + i * 0.85))
			W._soup(k, 0.36, [CRAN, SKYE, PINE][i / 2])
			k.pop()
	H._shelf(k, Vector3(-4.72, 2.0, 6.6), 90, 4.4, 1.9, W.LOG, 9, true)
	H._shelf(k, Vector3(4.72, 1.5, 11.2), -90, 2.6, 2.4, W.LOG, 4, true)
	for i in 9:                                        # Fische an der Leine
		_fish(k, Vector3(-3.6 + i * 0.9, 4.15 - 0.25 * sin(i / 8.0 * PI), 10.4), 0.34, [Color("f0884a"), Color("4fb0c8"), F.HONEY, Color("d8658a")][i % 4], 90.0)
	k.paint(W.LOG2, 0.2).tube([Vector3(-4.8, 4.6, 10.4), Vector3(0, 4.3, 10.4), Vector3(4.8, 4.6, 10.4)], 0.025, 5)
	for i in 4:
		W.lantern(k, Vector3([-1.6, 1.6][i % 2], 4.4, 2.4 + i * 2.8), 1.5)
	o["room_i_kitchen"] = k
	# 3. Winterschlaf
	k = H._shell([Color("5a6ca0"), Color("6274aa"), Color("48548a"), Color("a9b8d8"), Color("98a8cc"), Color("3a477c")], opt)
	H._carpet(k, "i_sleep", Color("7f8fd0"), F.CREAM, 1.3)
	H._rail(k, "i_sleep", F.GOLD)
	for i in 34:
		k.paint(Color("ffeeb0"), 0.5, 1.5).push(Vector3(sin(i * 12.9) * 4.6, 4.93, fposmod(i * 3.77, 13.4) + 0.3), Vector3(90, i * 30, 0)).prism(MeshKit.star(5, 0.10 + 0.05 * (i % 3), 0.05), 0.04).pop()
	k.paint(W.LOG, 0.25).push(Vector3(3.0, 0.22, 7.0)).rbox(Vector3(3.0, 0.44, 4.6), 0.12, 2).pop()        # Bärenbett
	k.push(Vector3(3.0, 1.0, 9.3)).rbox(Vector3(3.2, 2.0, 0.24), 0.10, 2).pop()
	k.paint(W.SNOW, 0.1).push(Vector3(3.0, 0.55, 7.0)).rbox(Vector3(2.8, 0.30, 4.3), 0.13, 2).pop()
	for i in 3:
		k.paint([SKYE, F.HONEY, PINE][i], 0.1).push(Vector3(2.0 + i * 1.0, 0.95, 8.7), Vector3(-20, 0, 0)).sph(Vector3(0.52, 0.36, 0.20), 14, 8).pop()
	for e: Array in [[Vector3(-3.6, 0, 4.4), 1.3], [Vector3(-3.7, 0, 10.4), 1.4]]:
		S.drift(k, e[0], Vector3(1.35, 0.5, 1.1) * float(e[1]) * 0.8)
	k.push(Vector3(-4.7, 3.1, 7.6), Vector3(0, 90, 0))
	k.paint(Color("fff4cc"), 0.3, 1.6).push(Vector3(0, 0, 0.1)).sph(Vector3(0.80, 0.80, 0.12), 24, 14).pop()
	k.paint(Color("5a6ca0"), 0.1).push(Vector3(0.36, 0.14, 0.16)).sph(Vector3(0.68, 0.68, 0.12), 22, 12).pop()
	k.pop()
	o["room_i_sleep"] = k
	# 4. Nordlichtdisco
	k = H._shell([Color("34406e"), Color("3c4a7e"), Color("26305a"), Color("6f7fd0"), Color("4a5aa8"), Color("1f2850")], {"frame": F.GOLD, "sky": true})
	H._rail(k, "i_disco", F.GOLD)
	for ring in 3:
		for i in 54:
			var z := 0.5 + i * 0.245
			var x := (ring - 1) * 2.9 + 0.75 * sin(i * 0.23 + ring * 2.0)
			var u := 0.5 + 0.5 * sin(i * 0.17 + ring)
			var h := 0.75 + 0.35 * sin(i * 0.6 + ring)
			var c1 := Color("6ff0b0").lerp(Color("62c8f4"), u)
			k.paint(c1, 0.6, 1.3).tube([Vector3(x, 3.85, z), Vector3(x, 3.85 + h * 0.5, z)], [0.055, 0.05], 4, false)
			k.paint(c1.lerp(Color("c58cf5"), 0.7), 0.6, 1.0).tube([Vector3(x, 3.85 + h * 0.5, z), Vector3(x, 3.85 + h, z)], [0.05, 0.008], 4, false)
	for x in 3:                                        # Leuchtboden
		for z in 5:
			for g: float in [-1.0, 1.0]:
				k.paint([Color("ff8fc0"), Color("8fe0ff"), Color("ffe08a"), Color("b0f0b0")][(x + z + int(g > 0)) % 4], 0.8, 0.75).push(Vector3(g * (1.9 + x * 1.0), 0.03, 3.6 + z * 1.9)).rbox(Vector3(0.90, 0.05, 1.75), 0.02, 1).pop()
	k.paint(W.DEEP, 0.4).push(Vector3(3.6, 0.65, 11.6), Vector3(0, -30, 0)).rbox(Vector3(2.2, 1.3, 0.8), 0.10, 2).pop()      # Pult
	for g: float in [-0.5, 0.5]:
		k.paint(NOSE_, 0.8).push(Vector3(3.6 + g * 0.9, 1.33, 11.6 + g * 0.5)).cyl(0.34, 0.05, 0.02, 22).pop()
		k.paint(CRAN, 0.6).push(Vector3(3.6 + g * 0.9, 1.39, 11.6 + g * 0.5)).cyl(0.11, 0.03, 0.01, 14).pop()
	for g: float in [-1.0, 1.0]:                       # Boxentürme
		for i in 2:
			k.paint(W.DEEP.lightened(0.1), 0.4).push(Vector3(g * 4.3, 0.75 + i * 1.5, 2.2)).rbox(Vector3(1.0, 1.45, 0.9), 0.08, 2).pop()
			k.paint(Color("8fe0ff"), 0.6, 0.7).push(Vector3(g * 4.3, 0.75 + i * 1.5, 2.66), Vector3(90, 0, 0)).torus(0.36, 0.05, 22, 6).pop()
	o["room_i_disco"] = k
	# 5. Unter dem Eis
	k = H._shell([Color("3f87b0"), Color("4892bb"), Color("2f6a94"), Color("5fb6d8"), Color("54a8cc"), Color("2a5a86")], opt)
	H._carpet(k, "i_lake", SNOW, ICE, 2.4)
	H._rail(k, "i_lake", F.GOLD)
	k.paint(Color("62c4e8"), 0.95, 0.45).lit(0.9)
	for g: float in [-1.0, 1.0]:
		H._flat(k, Vector3(g * 3.25, 0.05, 7.0), Vector3(3.3, 0.08, 13.7))
		for i in 4:                                    # Bullaugen ins Meer
			k.push(Vector3(g * 4.86, 2.7, 2.2 + i * 3.2), Vector3(0, -g * 90, 0))
			k.paint(Color("4fb2dc"), 0.95, 0.55).push(Vector3.ZERO, Vector3(90, 0, 0)).cyl(0.92, 0.05, 0.0, 28).pop()
			k.paint([ICE2, F.GOLD][i % 2], 0.85).push(Vector3(0, 0, 0.06), Vector3(90, 0, 0)).torus(0.95, 0.12, 28, 8).pop()
			_fish(k, Vector3(-0.35 + 0.2 * i, 0.15 * sin(i * 2.0), 0.10), 0.30, [Color("f0884a"), F.HONEY, Color("d8658a"), Color("8fe3c0")][i], 90.0)
			for b in 4:
				k.paint(Color("dff6ff"), 0.95, 0.6).push(Vector3(0.45 + 0.07 * sin(b * 2.0), -0.45 + b * 0.27, 0.10)).ball(0.035 + 0.012 * b, 6).pop()
			k.pop()
	for i in 9:
		var g := 1.0 if i % 2 else -1.0
		k.paint(SNOW, 0.3).push(Vector3(g * (2.7 + 0.8 * absf(sin(i * 2.7))), 0.10, 1.6 + i * 1.35), Vector3(0, i * 40, 0)).cyl(0.52 + 0.14 * (i % 3), 0.12, 0.04, 8).pop()
	_icicles(k, 26, 2.0, 1.1)
	o["room_i_lake"] = k
	# 6. Geschenkelager
	k = H._shell([Color("c9606c"), Color("d46c78"), W.LOG, Color("e3c79c"), Color("d2b486"), Color("7c3c4a")], opt)
	H._carpet(k, "i_gift", PINE, F.GOLD)
	H._rail(k, "i_gift", F.GOLD)
	for e: Array in [[Vector3(3.8, 0, 4.2), 5], [Vector3(-3.9, 0, 6.2), 6], [Vector3(3.9, 0, 11.4), 6], [Vector3(-3.8, 0, 11.8), 4]]:
		for i: int in e[1]:
			_present(k, (e[0] as Vector3) + Vector3([-0.6, 0.55, 0.0, -0.45, 0.5, 0.05][i], [0.0, 0.0, 0.0, 0.88, 0.82, 1.65][i], [0.3, 0.1, -0.9, 0.1, -0.1, 0.0][i]), [1.40, 1.30, 1.2, 1.25, 1.1, 1.0][i], [CRAN, SKYE, PINE, F.HONEY, Color("a56fd0"), CRAN][(i + int(absf((e[0] as Vector3).z))) % 6], [F.HONEY, SNOW, F.GOLD, CRAN, SNOW][i % 5], i * 23.0)
	W.fir(k, Vector3(-3.7, 0, 3.2), 1.7, true)
	k.paint(W.IRON, 0.4).push(Vector3(3.1, 0.72, 7.8)).rbox(Vector3(1.3, 0.12, 3.8), 0.04, 1).pop()       # Packtisch mit Band
	k.paint(W.LOG2, 0.3)
	for z: float in [6.3, 9.3]:
		k.push(Vector3(3.1, 0.35, z)).rbox(Vector3(1.0, 0.7, 0.2), 0.04, 1).pop()
	for i in 12:
		k.paint([W.IRON.lightened(0.25), W.IRON][i % 2], 0.6).push(Vector3(3.1, 0.80, 6.1 + i * 0.31)).rbox(Vector3(1.2, 0.05, 0.27), 0.02, 1).pop()
	W.lights(k, Vector3(-4.7, 4.2, 1.5), Vector3(-4.7, 4.2, 12.5), 0.7, 26, 0.10)
	W.lights(k, Vector3(4.7, 4.2, 1.5), Vector3(4.7, 4.2, 12.5), 0.7, 26, 0.10)
	for i in 4:
		W.lantern(k, Vector3([-1.7, 1.7][i % 2], 4.6, 2.6 + i * 2.9), 1.5)
	o["room_i_gift"] = k
	# 7. Rutschsaal
	k = H._shell([wall.lerp(SKYE, 0.15), wall, SKYE.darkened(0.1), ICE2, Color("c6e6f5"), Color("7fa8d0")], opt)
	_blocks(k)
	H._rail(k, "i_slide", F.GOLD)
	for g: float in [-1.0, 1.0]:                       # zwei Wellenrutschen
		var first := k.v.size()
		k.paint([SKYE, CRAN][int(g > 0)], 0.6)
		var top := []
		for i in 33:
			var u := i / 32.0
			var y := 1.45 * pow(1.0 - u, 1.3) + 0.22 * absf(sin(u * PI * 3.0)) * (1.0 - u * 0.6) + 0.14
			top.push_back(Vector3(g * 3.35, y, 1.4 + u * 11.4 if g < 0 else 12.8 - u * 11.4))
		for q in 5:
			var qx: float = [-0.75, -0.70, 0.0, 0.70, 0.75][q]
			var qy: float = [0.38, 0.05, 0.0, 0.05, 0.38][q] * (0.35 if qx * g < 0.0 else 1.0)       # zum Gang hin niedrig, damit man hineinsieht
			for p: Vector3 in top:
				k._vert(p + Vector3(qx, qy, 0), Vector3(-signf(qx) * 0.5, 1.0, 0).normalized())
		k._grid(first, 33, 5)
		var back := k.v.size()
		k.paint(ICE.lerp([SKYE, CRAN][int(g > 0)], 0.25), 0.5)
		for q in 2:
			for p: Vector3 in top:
				k._vert(Vector3(p.x - g * 0.76, p.y + 0.13 if q == 0 else 0.0, p.z), Vector3(-g, 0, 0))
		k._grid(back, 33, 2)
		var back2 := k.v.size()
		for q in 2:
			for p: Vector3 in top:
				k._vert(Vector3(p.x - g * 0.77, 0.0 if q == 0 else p.y + 0.13, p.z), Vector3(-g, 0, 0))
		k._grid(back2, 33, 2)
		for s2: float in [-0.76, 0.76]:
			var rim := []
			for p: Vector3 in top:
				rim.push_back(p + Vector3(s2, 0.15 if s2 * g < 0.0 else 0.40, 0))
			k.paint(SNOW, 0.2).tube(rim, 0.07, 6)
	_icicles(k, 24, 1.0, 1.0)
	for i in 5:
		for g: float in [-1.0, 1.0]:
			k.paint([CRAN, F.HONEY, PINE, SKYE][(i + int(g > 0)) % 4], 0.3).push(Vector3(g * 4.86, 4.2, 1.8 + i * 2.6), Vector3(0, -g * 90, 0)).prism(PackedVector2Array([Vector2(-0.5, 0.3), Vector2(0, -0.6), Vector2(0.5, 0.3)]), 0.05).pop()
	o["room_i_slide"] = k


const NOSE_ := Color("2a2d45")

static func _more(o: Dictionary) -> void:
	var k := G._new(o, "iglu_2")
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 4.35, 0.05, 2.35), Vector3(0, -g * 20, 0))
		W.penguin(k, 1.35, [SKYE, CRAN][int(g > 0)])
		k.push(Vector3(0, 1.19, -0.05), Vector3(-13, 0, 0))
		W.cap(k, [CRAN, PINE][int(g > 0)], 0.30)
		k.pop()
		k.paint(W.LOG, 0.3).rod(Vector3(g * 0.48, 0, 0.12), Vector3(g * 0.48, 1.9, 0.12), 0.035, 7)
		W.flake(k, Vector3(g * 0.48, 2.05, 0.12), 0.22, F.GOLD, 0.0, 0.5)
		k.pop()
		W.shard(k, Vector3(g * 4.65, 0, -3.6), 2.6, 0.36, Vector3.ZERO, ICE)
		W.shard(k, Vector3(g * 4.25, 0, -3.8), 1.5, 0.24, Vector3(0, 0, g * 14), ICE2)
	k = G._new(o, "iglu_3")
	k.push(Vector3(0, 1.85, -2.40), Vector3.ZERO, Vector3(1.28, 1.0, 0.48))       # riesige Bommelmütze
	k.paint(CRAN, 0.1).lathe([Vector2(3.02, 0), Vector2(2.72, 0.85), Vector2(2.0, 1.65), Vector2(1.0, 2.12), Vector2(0, 2.25)], 34)
	k.paint(SNOW, 0.1).push(Vector3(0, 0.10, 0)).torus(3.02, 0.30, 38, 8).pop()
	for i in 22:
		var a := TAU * i / 22.0
		k.paint([SNOW, F.HONEY][i % 2], 0.1).push(Vector3(cos(a) * 2.62, 1.05, sin(a) * 2.62), Vector3(0, -rad_to_deg(a), 0)).push(Vector3.ZERO, Vector3(45, 0, 0)).rbox(Vector3(0.16, 0.44, 0.44), 0.05, 1).pop().pop()
	k.pop()
	for i in 9:
		var a := i * 2.4
		k.paint(SNOW.darkened(0.03 * (i % 2)), 0.05).push(Vector3(cos(a) * 0.28, 4.40 + 0.14 * (i % 3), -2.40 + sin(a) * 0.28)).ball(0.42, 10).pop()
	for i in 8:
		k.paint(F.HONEY, 0.5, 1.0).push(Vector3(-3.6 + i * 1.03, 5.2 + 0.4 * sin(i * 2.2), -2.6), Vector3(0, 0, i * 25)).prism(MeshKit.star(5, 0.22, 0.10), 0.08).pop()
