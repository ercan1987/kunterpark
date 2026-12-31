class_name ModelsXmas2
extends RefCounted
## Weihnachtswunderland, zweiter Teil: das Haus vom Weihnachtsmann mit sieben Zimmern und die Umbauten der zehn Bahnen für Super und Mega.

const M := preload("res://scripts/gfx/models.gd")
const D := preload("res://scripts/gfx/dress_xmas.gd")
const K := preload("res://scripts/gfx/spuk_kit.gd")
const X := preload("res://scripts/gfx/xmas_kit.gd")
const S := preload("res://scripts/gfx/models_xmas.gd")
const H := preload("res://scripts/gfx/models_house.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const W := preload("res://scripts/gfx/models_wild.gd")


static func add(o: Dictionary) -> void:
	_outside(o)
	_people(o)
	K.fine = 0.7
	_rooms(o)
	_perches(o)
	K.fine = 1.0
	_grow(o)


# --- draußen ------------------------------------------------------------------------------------------------------------

static func _icing(k: MeshKit, a: Vector3, b: Vector3, r: float) -> void:      ## Zuckerguss mit Nasen entlang einer Kante
	var n := maxi(3, int(a.distance_to(b) / (r * 1.5)))
	for i in n + 1:
		X.ell(k, a.lerp(b, float(i) / n) - Vector3(0, r * 0.35 * (i % 2), 0), Vector3(r * 1.05, r * (0.75 + 0.45 * absf(sin(i * 1.7))), r), X.ICING, Vector3.ZERO, 9, 0.3)


static func _outside(o: Dictionary) -> void:
	var k := MeshKit.new()
	D.queue(k, 5, 4, M.CORAL, M.SUN)
	S.floor_(k, 5, 4)
	k.push(Vector3(0, 0, -1.0))
	k.paint(D.WOOD, 0.12).push(Vector3(0, 1.40, -1.80)).rbox(Vector3(8.6, 2.8, 1.7), 0.08, 1).pop()             # Lebkuchenhaus
	k.paint(D.WOOD, 0.12).push(Vector3(0, 2.75, -1.80)).prism(PackedVector2Array([Vector2(-2.5, 0), Vector2(2.5, 0), Vector2(2.5, 0.5), Vector2(0, 2.9), Vector2(-2.5, 0.5)]), 1.62).pop()      # Giebel in der Mitte
	for g: float in [-1.0, 1.0]:                        # Dächer: Seitenflügel und Giebel
		k.paint(X.RED, 0.3).push(Vector3(g * 3.15, 3.10, -1.72), Vector3(18, 0, 0)).rbox(Vector3(2.9, 0.20, 2.5), 0.07, 1).pop()
		_icing(k, Vector3(g * 1.80, 2.70, -0.50), Vector3(g * 4.55, 2.70, -0.50), 0.19)
		k.paint(X.RED, 0.3).push(Vector3(g * 1.42, 4.62, -1.72), Vector3(0, 0, -g * 43.8)).rbox(Vector3(3.95, 0.20, 2.35), 0.07, 1).pop()
		_icing(k, Vector3(g * 2.85, 3.22, -0.56), Vector3(0, 5.98, -0.56), 0.20)
		for i in 4:
			X.gumdrop(k, Vector3(g * (0.45 + i * 0.68), 5.86 - i * 0.65, -1.5), 0.26, X.COATS[(i * 2 + int(g > 0.0)) % 7], 11)
	X.striped(k, [Vector3(-4.35, 0.05, -0.90), Vector3(-4.35, 1.4, -0.90), Vector3(-4.35, 2.75, -0.90)], 0.13)
	X.striped(k, [Vector3(4.35, 0.05, -0.90), Vector3(4.35, 1.4, -0.90), Vector3(4.35, 2.75, -0.90)], 0.13)
	for g: float in [-1.0, 1.0]:                        # Eingang und Ausgang: runde Tore mit Zuckerstangenrand
		k.push(Vector3(g * 3.45, 0, -0.62))
		var arch := PackedVector2Array([Vector2(-0.98, 0)])
		var rim := [Vector3(-1.08, 0.02, 0.34)]
		for i in 13:
			var a := PI - PI * i / 12.0
			arch.push_back(Vector2(cos(a) * 0.98, 1.45 + sin(a) * 0.92))
			rim.push_back(Vector3(cos(a) * 1.08, 1.45 + sin(a) * 1.02, 0.34))
		arch.push_back(Vector2(0.98, 0))
		rim.push_back(Vector3(1.08, 0.02, 0.34))
		k.paint(Color("6b4636"), 0.0).push(Vector3(0, 0, 0.02)).prism(arch, 0.60).pop()
		X.striped(k, rim, 0.135, X.RED if g < 0.0 else X.GREEN, X.ICING, 15, 9)
		X.wreath(k, Vector3(0, 2.50, 0.44), 0.34)
		k.pop()
	D.doorway(k, Vector3(0, 0.10, -0.92), X.GREEN, 1.22)    # Haustür, davor der Hausherr
	for x: float in [-1.42, 1.42]:
		D.window(k, Vector3(x, 1.25, -0.92), 0.0, 1.10)
	D.window(k, Vector3(0, 3.55, -0.96), 0.0, 1.35)
	for g: float in [-1.0, 1.0]:
		D.bulbs(k, Vector3(g * 2.35, 3.25, -0.42), Vector3(0, 5.25, -0.42), 0.35, 12)
	k.push(Vector3(1.05, 0.10, -0.02), Vector3(0, -8, 0))
	X.santa(k, Vector3.ZERO, 0.98, 1)
	k.pop()
	X.elf(k, Vector3(-1.05, 0.10, 0.0), 0.95, X.GREEN, 1, 14.0)
	X.gift(k, Vector3(-1.95, 0.10, -0.25), Vector3(0.62, 0.52, 0.6), X.BLUE, X.GOLD, 18.0)
	k.paint(D.WOOD2, 0.12).push(Vector3(2.85, 4.1, -2.3)).rbox(Vector3(0.8, 2.3, 0.8), 0.06, 1).pop()       # Schornstein
	X.ell(k, Vector3(2.85, 5.28, -2.3), Vector3(0.56, 0.20, 0.56), X.ICING, Vector3.ZERO, 13)
	for i in 3:
		X.ell(k, Vector3(2.9 + 0.28 * i, 5.75 + 0.42 * i, -2.3), Vector3.ONE * (0.22 + 0.08 * i), X.ICING, Vector3.ZERO, 11, 0.1)
	X.star(k, Vector3(0, 6.42, -1.6), 0.46)
	var track := []
	for i in 49:
		track.push_back(ModelsMore.ghost_point(i / 48.0) + Vector3.UP * 0.1)
	k.paint(X.RED, 0.4).tube(track, 0.06, 6, false)
	k.pop()
	o["santahouse_base"] = k
	k = MeshKit.new()                                   # Wagen: kleiner Schlitten mit goldenen Kufen
	for g: float in [-1.0, 1.0]:
		k.paint(X.GOLD, 0.8)
		K.hose(k, [Vector3(g * 0.48, 0.10, -0.80), Vector3(g * 0.48, 0.04, -0.55), Vector3(g * 0.48, 0.04, 0.60), Vector3(g * 0.48, 0.14, 0.92), Vector3(g * 0.48, 0.40, 0.98), Vector3(g * 0.48, 0.46, 0.80)], 0.042, 7)
		k.paint(X.RED, 0.5).push(Vector3(g * 0.60, 0, 0), Vector3(0, 90, 0)).prism(PackedVector2Array([Vector2(0.78, 0.12), Vector2(-0.72, 0.12), Vector2(-0.92, 0.42), Vector2(-0.78, 0.62), Vector2(-0.40, 0.52), Vector2(0.20, 0.56), Vector2(0.60, 0.98), Vector2(0.86, 0.94)]), 0.08).pop()
		X.star(k, Vector3(g * 0.65, 0.34, 0.1), 0.14, Vector3(0, g * 90, 0), X.GOLD, 0.3)
	k.paint(X.RED.darkened(0.12), 0.3).push(Vector3(0, 0.16, 0.0)).rbox(Vector3(1.16, 0.10, 1.5), 0.03, 1).pop().push(Vector3(0, 0.36, 0.80), Vector3(-24, 0, 0)).rbox(Vector3(1.18, 0.46, 0.09), 0.03, 1).pop()
	k.paint(X.GREEN, 0.2).push(Vector3(0, 0.33, -0.10)).rbox(Vector3(1.04, 0.12, 0.62), 0.05, 2).pop()
	k.push(Vector3(0, 0.72, -0.56), Vector3(-10, 0, 0)).rbox(Vector3(1.06, 0.66, 0.14), 0.07, 2).pop()
	k.paint(X.ICING, 0.2).push(Vector3(0, 1.05, -0.62)).rbox(Vector3(1.12, 0.13, 0.18), 0.06, 2).pop()
	k.paint(X.GOLD, 0.7).rod(Vector3(-0.55, 0.70, 0.36), Vector3(0.55, 0.70, 0.36), 0.032, 7)
	X.deer_head(k, Vector3(0, 0.70, 0.98), X.FUR, X.RED, 0.62)
	o["santahouse_cart"] = k


# --- Bewohner -------------------------------------------------------------------------------------------------------------

## Weihnachtsmaus mit Zipfelmütze, etwa 0.8 hoch
static func mouse(k: MeshKit, c: Color, hat: Color) -> void:
	X.ell(k, Vector3(0, 0.0, 0), Vector3(0.40, 0.36, 0.36), c, Vector3.ZERO, 16, 0.15)
	for g: float in [-1.0, 1.0]:
		k.paint(c, 0.15).push(Vector3(g * 0.34, 0.30, -0.02), Vector3(80, g * 14, 0)).cyl(0.23, 0.07, 0.03, 15).pop()
		k.paint(X.PINK, 0.15).push(Vector3(g * 0.345, 0.30, 0.055), Vector3(80, g * 14, 0)).cyl(0.15, 0.03, 0.01, 13).pop()
		X.ell(k, Vector3(g * 0.23, -0.07, 0.30), Vector3(0.07, 0.05, 0.03), X.PINK, Vector3(0, g * 32, 0), 8)
		for q in 2:
			k.paint(X.INK, 0.2).rod(Vector3(g * 0.10, -0.03 - q * 0.05, 0.38), Vector3(g * 0.34, 0.0 - q * 0.10, 0.40), 0.008, 4)
	X.ell(k, Vector3(0, -0.05, 0.36), Vector3(0.12, 0.09, 0.10), X.CREAM, Vector3.ZERO, 11, 0.1)
	X.ell(k, Vector3(0, 0.0, 0.46), Vector3(0.045, 0.040, 0.035), Color("ff6a80"), Vector3.ZERO, 8, 0.6)
	X._eyes(k, Vector3(0.13, 0.09, 0.32), 0.062)
	X.cap(k, Vector3(0, 0.24, -0.02), 0.25, hat, Vector3(-8, 0, -8))


static func _people(o: Dictionary) -> void:
	var n := func(id: String) -> MeshKit:
		var k0 := MeshKit.new()
		o["xm_" + id] = k0
		return k0
	for i in 3:
		X.santa(n.call("santa%d" % i), Vector3.ZERO, 1.0, i)
	X.santa(n.call("sleeper"), Vector3.ZERO, 0.95, 0, 0.0, true, false)
	for i in 4:
		X.elf(n.call("elf%d" % i), Vector3.ZERO, 1.25, [X.GREEN, X.BLUE, X.RED, X.GOLD][i], [1, 0, 2, 1][i], 0.0, [X.RED, X.RED, X.GREEN, X.GREEN][i])
	var k: MeshKit = n.call("porter")                    # Wichtel trägt ein Paket über dem Kopf
	X.elf(k, Vector3.ZERO, 1.25, X.GREEN, 2)
	X.gift(k, Vector3(0, 1.72, 0.05), Vector3(1.0, 0.6, 0.7), X.RED, X.GOLD, 4.0)
	X.ginger(n.call("ginger"), Vector3.ZERO, 1.15, 2)
	X.deer(n.call("deer"), Vector3.ZERO, 1.35, 0.0)
	X.deer(n.call("deer2"), Vector3.ZERO, 1.15, 0.0, X.FUR.lightened(0.18), X.INK)
	X.cracker(n.call("cracker"), Vector3.ZERO, 0.72, X.RED)
	for i in 3:
		X.gift(n.call("gift%d" % i), Vector3(0, -0.3, 0), Vector3(0.75, 0.6, 0.7), [X.RED, X.BLUE, X.GREEN][i], [X.GOLD, X.ICING, X.GOLD][i])
	k = n.call("letter")                                 # Wunschzettel mit Siegel
	k.paint(X.CREAM, 0.15).rbox(Vector3(0.62, 0.42, 0.035), 0.015, 1)
	k.paint(X.CREAM.darkened(0.14), 0.15).push(Vector3(0, 0.04, 0.012)).prism(PackedVector2Array([Vector2(-0.30, 0.17), Vector2(0, -0.08), Vector2(0.30, 0.17)]), 0.03).pop()
	k.paint(X.RED, 0.6).push(Vector3(0, -0.04, 0.03), Vector3(90, 0, 0)).cyl(0.075, 0.02, 0.008, 12).pop()
	k = n.call("cookie")
	D.cookie(k, 0.30, 0, X.ICING)
	k = n.call("tree")
	D.cookie(k, 0.32, 1, Color("7ccf98"))
	k = n.call("sock")
	X.sock(k, Vector3.ZERO, 1.0, X.RED)
	k = n.call("bell")
	X.bell(k, Vector3.ZERO, 0.30)
	k = n.call("flake")
	k.paint(Color.WHITE, 0.5, 0.6).prism(MeshKit.star(6, 0.24, 0.09), 0.04)
	k = n.call("snore")                                  # Schlafblase: ein kleines Z
	k.paint(X.ICING, 0.4, 0.5).tube([Vector3(-0.16, 0.18, 0), Vector3(0.16, 0.18, 0), Vector3(-0.16, -0.18, 0), Vector3(0.16, -0.18, 0)], 0.045, 6)
	k = n.call("block")
	X.block(k, Vector3(0, -0.25, 0), 0.5, X.GOLD)
	for gold in 2:                                       # versteckte Mäuschen gucken aus einem Strumpf
		k = n.call("peek%d" % gold)
		mouse(k, Color("b9a08c") if gold == 0 else Color("f0b429"), X.RED if gold == 0 else X.GREEN)
		k.paint(X.GREEN if gold == 0 else X.RED, 0.12).push(Vector3(0, -0.78, 0)).lathe([Vector2(0.20, 0), Vector2(0.34, 0.12), Vector2(0.38, 0.46), Vector2(0, 0.46)], 16).pop()
		k.paint(X.ICING, 0.1).push(Vector3(0, -0.34, 0)).torus(0.36, 0.09, 20, 7).pop()
		if gold:
			for i in 4:
				k.paint(Color("fff0b0"), 0.6, 1.4).push(Vector3(cos(i * TAU / 4 + 0.7) * 0.66, 0.15 + sin(i * TAU / 4 + 0.7) * 0.50, 0)).prism(MeshKit.star(4, 0.09, 0.032), 0.03).pop()


# --- Zimmer -----------------------------------------------------------------------------------------------------------------

## Lebkuchenhaus von innen: Zuckerstangen als Balken, Fenster mit Zuckerguss, Girlanden und Sternlaternen
static func _dressup(k: MeshKit, seed_: float) -> void:
	for g: float in [-1.0, 1.0]:
		for i in 5:
			var z := 0.9 + i * 3.05
			X.striped(k, [Vector3(g * 4.74, 0, z), Vector3(g * 4.74, 2.45, z), Vector3(g * 4.74, 4.9, z)], 0.15, [X.RED, X.GREEN][(i + int(seed_)) % 2], X.ICING, 9, 8)
			if i < 4 and (i + int(seed_) + int(g > 0.0)) % 2 == 0:
				k.push(Vector3(g * 4.74, 2.60, z + 1.55), Vector3(0, -g * 90, 0))
				D.window(k, Vector3.ZERO, 0.0, 1.45)
				k.pop()
			if i < 4:
				D.garland(k, Vector3(g * 4.60, 4.55, z), Vector3(g * 4.60, 4.55, z + 3.05), 0.42, 0.12)
		_icing(k, Vector3(g * 4.62, 4.86, 0.4), Vector3(g * 4.62, 4.86, 13.6), 0.24)
	for i in 4:                                          # Sterne und Kugeln hängen herab
		var p := Vector3(2.7 * sin(i * 2.4 + seed_), 4.05 + 0.12 * sin(i * 3.0), 2.4 + i * 3.1)
		k.paint(D.DARK, 0.3).rod(p + Vector3(0, 0.2, 0), Vector3(p.x, 4.95, p.z), 0.02, 4)
		if i % 2:
			X.star(k, p, 0.36)
		else:
			X.bauble(k, p, 0.30, X.COATS[(i + int(seed_)) % 5], 14)


## Regalbrett mit Zuckerguss an der Wand
static func _board(k: MeshKit, g: float, y: float, z0: float, z1: float) -> void:
	k.paint(D.WOOD2, 0.15).push(Vector3(g * 4.30, y, (z0 + z1) * 0.5)).rbox(Vector3(0.78, 0.10, z1 - z0), 0.03, 1).pop()
	_icing(k, Vector3(g * 3.92, y, z0 + 0.1), Vector3(g * 3.92, y, z1 - 0.1), 0.085)


static func _room(o: Dictionary, id: String, wall: Color, rug: Color, seed_: float) -> MeshKit:
	var k := H._shell([wall, wall.lightened(0.06), D.WOOD, Color("e6c09a"), Color("d9ae84"), D.WOOD2], {"frame": X.RED, "sky": true})
	H._carpet(k, id, rug, X.GOLD, 1.7)
	H._rail(k, id, X.GOLD)
	_dressup(k, seed_)
	o["room_" + id] = k
	return k


static func _table(k: MeshKit, p: Vector3, w: float, d: float, h := 0.95) -> void:
	k.paint(D.WOOD3, 0.15).push(p + Vector3(0, h, 0)).rbox(Vector3(w, 0.13, d), 0.05, 1).pop()
	for x: float in [-0.42, 0.42]:
		for z: float in [-0.42, 0.42]:
			D.beam(k, p + Vector3(x * w, 0, z * d), p + Vector3(x * w, h - 0.04, z * d), 0.07, X.RED)


static func _bed(k: MeshKit, p: Vector3, yaw: float, w: float, l: float, c: Color) -> void:
	k.push(p, Vector3(0, yaw, 0))
	k.paint(D.WOOD, 0.12).push(Vector3(0, 0.38, 0)).rbox(Vector3(w, 0.32, l), 0.08, 2).pop()
	k.push(Vector3(0, 1.0, -l * 0.5)).rbox(Vector3(w + 0.1, 1.7, 0.18), 0.16, 2).pop()
	_icing(k, Vector3(-w * 0.5, 1.86, -l * 0.5), Vector3(w * 0.5, 1.86, -l * 0.5), 0.13)
	k.paint(X.ICING, 0.08).push(Vector3(0, 0.62, 0)).rbox(Vector3(w - 0.1, 0.26, l - 0.15), 0.10, 2).pop()
	k.paint(c, 0.08).push(Vector3(0, 0.80, l * 0.15)).rbox(Vector3(w, 0.30, l * 0.66), 0.13, 3).pop()
	for i in 6:
		k.paint(X.GOLD if c != X.GOLD else X.RED, 0.3).push(Vector3((-0.32 + 0.32 * (i % 3)) * w, 0.96, l * (0.0 + 0.27 * (i / 3))), Vector3(-90, 0, i * 20)).prism(MeshKit.star(5, 0.14, 0.06), 0.02).pop()
	k.paint(Color.WHITE, 0.08).push(Vector3(0, 0.88, -l * 0.34), Vector3(-14, 0, 2)).rbox(Vector3(w * 0.7, 0.28, 0.6), 0.13, 3).pop()
	k.pop()


static func _rooms(o: Dictionary) -> void:
	# 1. Geschenkefabrik: Förderbänder, Stempelpresse, Berge von Paketen
	var k := _room(o, "x_fact", Color("f7c9b8"), X.GREEN, 0.0)
	k.paint(Color("8fa3b8"), 0.4).push(Vector3(3.2, 0.62, 6.4)).rbox(Vector3(1.3, 0.24, 9.4), 0.10, 2).pop()
	for i in 12:
		k.paint(Color("6f8296"), 0.4).push(Vector3(3.2, 0.755, 2.1 + i * 0.78)).rbox(Vector3(1.24, 0.03, 0.10), 0.01, 1).pop()
	for i in 5:
		D.beam(k, Vector3(2.75, 0, 2.2 + i * 2.1), Vector3(2.75, 0.55, 2.2 + i * 2.1), 0.09, X.RED)
		D.beam(k, Vector3(3.65, 0, 2.2 + i * 2.1), Vector3(3.65, 0.55, 2.2 + i * 2.1), 0.09, X.RED)
	k.paint(X.RED, 0.45).push(Vector3(3.3, 2.05, 9.4)).rbox(Vector3(2.1, 1.6, 1.7), 0.18, 3).pop()                      # Schleifenmaschine mit Gesicht
	for g: float in [-1.0, 1.0]:
		D.beam(k, Vector3(3.3 + g * 0.95, 0, 9.4), Vector3(3.3 + g * 0.95, 1.4, 9.4), 0.13, X.GREEN)
		k.paint(Color.WHITE, 0.6).push(Vector3(3.3 + g * 0.42, 2.30, 8.54), Vector3(90, 0, 0)).cyl(0.26, 0.05, 0.02, 18).pop()
		k.paint(X.INK, 0.6).push(Vector3(3.3 + g * 0.40, 2.28, 8.50)).ball(0.12, 11).pop()
		K.hose(k, [Vector3(3.3, 3.2, 9.2), Vector3(3.3 + g * 0.55, 3.75, 9.2), Vector3(3.3 + g * 0.95, 3.45, 9.2), Vector3(3.3 + g * 0.5, 3.05, 9.2), Vector3(3.3, 3.15, 9.2)], 0.12, 8, 3)
	k.paint(X.GOLD, 0.6).tube([Vector3(2.95, 1.85, 8.52), Vector3(3.3, 1.70, 8.50), Vector3(3.65, 1.85, 8.52)], 0.045, 7)
	for i in 11:                                         # Paketberg links
		var r := i % 4
		var c := X.COATS[i % 7] as Color
		X.gift(k, Vector3(-3.95 + 0.25 * sin(i * 2.0), 0.0 if i < 5 else 0.85 if i < 9 else 1.6, (2.0 + i * 1.15) if i < 5 else (2.5 + (i - 5) * 1.2) if i < 9 else (3.2 + (i - 9) * 1.5)), Vector3(1.05, 0.80 + 0.05 * r, 0.95), c, X.ICING if i % 7 == 2 else X.GOLD, 14.0 * sin(i * 1.7))
	_table(k, Vector3(-3.5, 0, 10.2), 1.5, 2.6)          # Packtisch mit Papierrollen
	for i in 4:
		k.paint(X.COATS[i], 0.4).push(Vector3(-3.9, 1.16 + 0.24 * (i / 3), 9.3 + 0.42 * (i % 3)), Vector3(0, 0, 90)).push(Vector3(0, -0.6, 0)).cyl(0.13, 1.2, 0.03, 13).pop().pop()
	# 2. Plätzchenbäckerei: großer Ofen, Teigtisch, Bleche an der Wand
	k = _room(o, "x_bake", Color("ffe0b8"), X.RED, 1.0)
	k.push(Vector3(3.4, 0, 6.6), Vector3(0, -90, 0))
	k.paint(X.RED, 0.45).push(Vector3(0, 1.35, 0)).rbox(Vector3(3.0, 2.7, 1.7), 0.22, 3).pop()
	k.paint(Color("ffb24a"), 0.3, 1.2).push(Vector3(0, 0.95, 0.80)).rbox(Vector3(1.9, 1.0, 0.16), 0.16, 3).pop()
	k.paint(X.GOLD, 0.7).push(Vector3(0, 0.95, 0.88)).rbox(Vector3(2.0, 0.09, 0.08), 0.03, 1).pop().push(Vector3(0, 1.55, 0.92)).rbox(Vector3(1.5, 0.10, 0.12), 0.04, 1).pop()
	X._eyes(k, Vector3(0.55, 2.15, 0.90), 0.19)
	for i in 3:
		k.push(Vector3(-0.55 + i * 0.55, 0.72, 0.90))
		D.cookie(k, 0.20, i % 2, [X.ICING, Color("7ccf98"), X.PINK][i])
		k.pop()
	k.paint(Color("8fa3b8"), 0.5).push(Vector3(0.7, 2.7, -0.2)).cyl(0.28, 2.0, 0.04, 14).pop()
	k.pop()
	_table(k, Vector3(-3.3, 0, 6.2), 1.8, 4.6)
	k.paint(Color("ffe9c8"), 0.1).push(Vector3(-3.3, 1.03, 6.0)).rbox(Vector3(1.4, 0.05, 2.6), 0.02, 1).pop()            # ausgerollter Teig mit Ausstechern
	for i in 8:
		k.push(Vector3(-3.6 + 0.6 * (i % 2), 1.07, 4.9 + 0.62 * (i / 2)), Vector3(-90, i * 25, 0))
		D.cookie(k, 0.22, i % 2, [X.ICING, X.RED, Color("7ccf98"), X.PINK][i % 4])
		k.pop()
	k.paint(D.WOOD, 0.15).push(Vector3(-3.2, 1.18, 7.8), Vector3(90, 0, 14)).push(Vector3(0, -0.5, 0)).cyl(0.13, 1.0, 0.03, 13).pop().pop()
	for r in 2:                                          # Regale voller Plätzchen
		_board(k, -1.0, 2.5 + r * 1.05, 3.6, 8.8)
		for i in 7:
			k.push(Vector3(-4.35, 2.88 + r * 1.05, 4.1 + i * 0.7), Vector3(-8, 90, 0))
			D.cookie(k, 0.30, (i + r) % 2, [X.ICING, X.PINK, Color("7ccf98"), X.RED][(i + r) % 4])
			k.pop()
	X.mug(k, Vector3(-3.6, 0, 11.4), 0.95, X.GREEN, 1.5)
	for i in 3:                                          # Mehlsäcke
		X.ell(k, Vector3(3.7 - 0.5 * (i % 2), 0.55, 10.4 + i * 0.9), Vector3(0.55, 0.62, 0.50), X.CREAM.darkened(0.05), Vector3(0, i * 40, 6), 14, 0.08)
	# 3. Wunschzettelpost: Fächerwand, Riesenbriefkasten, Briefberge
	k = _room(o, "x_post", Color("c8dcf5"), X.BLUE, 2.0)
	for g: float in [-1.0, 1.0]:                         # Fächer mit Briefen
		var z0 := 1.6 if g < 0.0 else 7.4
		k.paint(D.WOOD, 0.12).push(Vector3(g * 4.45, 1.75, z0 + 2.4)).rbox(Vector3(0.5, 3.3, 5.0), 0.06, 1).pop()
		for x in 6:
			for y in 4:
				k.paint(D.WOOD2.darkened(0.15), 0.05).push(Vector3(g * 4.21, 0.62 + y * 0.76, z0 + 0.42 + x * 0.79)).rbox(Vector3(0.05, 0.62, 0.66), 0.02, 1).pop()
				for q in 1 + (x * 3 + y * 5) % 3:
					k.paint([X.CREAM, X.PINK.lightened(0.3), Color("dff0e0")][(x + y + q) % 3], 0.1).push(Vector3(g * (4.10 - 0.02 * q), 0.55 + y * 0.76 + 0.05 * q, z0 + 0.36 + x * 0.79 + 0.07 * q), Vector3(8 * q - 6, 0, 0)).rbox(Vector3(0.03, 0.34, 0.48), 0.01, 1).pop()
	k.push(Vector3(3.35, 0, 4.2), Vector3(0, -90, 0))     # Briefkasten mit Gesicht
	k.paint(X.RED, 0.5).push(Vector3(0, 0.0, 0)).lathe([Vector2(0.75, 0), Vector2(0.80, 0.12), Vector2(0.72, 0.22), Vector2(0.72, 2.0), Vector2(0.86, 2.08), Vector2(0.84, 2.22), Vector2(0.55, 2.52), Vector2(0, 2.62)], 24).pop()
	k.paint(X.INK, 0.2).push(Vector3(0, 1.35, 0.70)).rbox(Vector3(0.80, 0.14, 0.10), 0.05, 1).pop()
	k.paint(X.GOLD, 0.8).push(Vector3(0, 0.75, 0.72)).rbox(Vector3(0.52, 0.42, 0.06), 0.03, 1).pop()
	X._eyes(k, Vector3(0.24, 1.72, 0.68), 0.12)
	k.pop()
	for e: Array in [[-3.4, 9.6, 1.25], [3.2, 12.6, 0.85]]:      # Briefberge
		for i in 46:
			var a := i * 2.4
			var h := sqrt((i + 0.5) / 46.0)
			k.paint([X.CREAM, X.PINK.lightened(0.35), Color("dff0e0"), Color("dce8fa")][i % 4], 0.1).push(Vector3(float(e[0]) + cos(a) * h * float(e[2]) * 1.1, float(e[2]) * 0.95 * (1.0 - h * h) + 0.06, float(e[1]) + sin(a) * h * float(e[2]) * 1.2), Vector3(24 * sin(i * 1.3), i * 47, 22 * cos(i * 2.1))).rbox(Vector3(0.62, 0.035, 0.42), 0.012, 1).pop()
	# 4. Rentierstall: Boxen mit Namensschildern, Heu, Futtertröge
	k = _room(o, "x_stall", Color("f0cfa4"), Color("8fbf6a"), 3.0)
	for g: float in [-1.0, 1.0]:
		for i in 4:
			var z := 1.5 + i * 3.0
			k.paint(D.WOOD2, 0.12).push(Vector3(g * 3.75, 0.62, z)).rbox(Vector3(2.0, 1.24, 0.14), 0.05, 1).pop()
			_icing(k, Vector3(g * 2.85, 1.26, z), Vector3(g * 4.65, 1.26, z), 0.10)
			if i < 3:
				for q in 9:                                   # Heu
					var a := q * 2.4
					X.ell(k, Vector3(g * 3.8 + cos(a) * 0.55, 0.10, z + 1.5 + sin(a) * 0.9), Vector3(0.42, 0.14 + 0.05 * (q % 3), 0.36), [Color("ffd98a"), Color("f0c068")][q % 2], Vector3(0, q * 40, 0), 8, 0.05)
				k.paint(X.RED, 0.4).push(Vector3(g * 4.68, 1.75, z + 1.5), Vector3(0, -g * 90, 0)).rbox(Vector3(1.3, 0.44, 0.08), 0.05, 1).pop()
				X.star(k, Vector3(g * 4.60, 1.75, z + 1.5), 0.16, Vector3(0, -g * 90, 0), X.GOLD, 0.4)
	for i in 5:                                          # Möhrenkiste
		k.paint(Color("ff9640"), 0.3).push(Vector3(-2.5 + 0.18 * i, 0.55, 12.9), Vector3(160, 0, 14 * sin(i * 2.0))).lathe([Vector2(0.10, 0), Vector2(0.12, 0.06), Vector2(0, 0.62)], 9).pop()
	k.paint(D.WOOD, 0.12).push(Vector3(-2.2, 0.26, 12.9)).rbox(Vector3(1.4, 0.5, 0.8), 0.05, 1).pop()
	# 5. Schlittenwerkstatt: der große Schlitten auf der Hebebühne, Farbtöpfe, Werkzeugwand
	k = _room(o, "x_sled", Color("bfe3d4"), X.GOLD, 4.0)
	k.push(Vector3(3.0, 0, 7.4))
	k.paint(Color("8fa3b8"), 0.5).cyl(1.3, 0.18, 0.05, 26).push(Vector3(0, 0.18, 0)).cyl(0.24, 0.75, 0.03, 14).pop().push(Vector3(0, 0.98, 0)).rbox(Vector3(1.5, 0.14, 2.8), 0.05, 1).pop()
	X.sled(k, Vector3(0, 1.06, 0), 1.35, X.RED)
	k.pop()
	k.paint(D.WOOD3, 0.12).push(Vector3(-4.66, 2.25, 5.2)).rbox(Vector3(0.10, 2.2, 5.2), 0.03, 1).pop()                 # Werkzeugwand
	for i in 7:
		var z := 3.1 + i * 0.7
		var y := 2.3 + 0.35 * (i % 2)
		if i % 3 == 0:                                      # Hammer
			k.paint(D.WOOD2, 0.15).push(Vector3(-4.55, y - 0.15, z)).rbox(Vector3(0.09, 0.8, 0.10), 0.03, 1).pop()
			k.paint([X.RED, X.BLUE, X.GREEN][i / 3], 0.5).push(Vector3(-4.52, y + 0.28, z)).rbox(Vector3(0.20, 0.24, 0.52), 0.06, 1).pop()
		elif i % 3 == 1:                                    # Schraubenschlüssel
			k.paint(Color("aebccc"), 0.7).push(Vector3(-4.55, y - 0.1, z)).rbox(Vector3(0.06, 0.8, 0.12), 0.03, 1).pop().push(Vector3(-4.55, y + 0.34, z), Vector3(0, 0, 90)).torus(0.15, 0.06, 14, 6).pop()
		else:                                               # Pinsel
			k.paint(X.GOLD, 0.4).push(Vector3(-4.55, y - 0.2, z)).rbox(Vector3(0.07, 0.7, 0.07), 0.02, 1).pop()
			X.ell(k, Vector3(-4.55, y + 0.28, z), Vector3(0.08, 0.20, 0.13), X.PINK)
	_table(k, Vector3(-3.6, 0, 9.8), 1.4, 2.8)
	for i in 5:                                          # Farbtöpfe, einer kleckert
		var p := Vector3(-3.6 + 0.35 * sin(i * 2.0), 1.02, 8.8 + i * 0.5)
		k.paint(Color("c8d2dc"), 0.6).push(p).cyl(0.19, 0.34, 0.02, 14).pop()
		k.paint(X.COATS[i], 0.8).push(p + Vector3(0, 0.33, 0)).cyl(0.17, 0.02, 0.0, 14).pop()
	for i in 6:
		X.ell(k, Vector3(-2.7 + 0.3 * sin(i * 2.1), 0.02, 8.0 + i * 0.7), Vector3(0.26, 0.02, 0.20), X.COATS[i % 5], Vector3(0, i * 40, 0), 11, 0.8)
	for i in 3:                                          # Ersatzkufen
		k.paint(X.GOLD, 0.8)
		K.hose(k, [Vector3(4.2, 0.1 + i * 0.02, 1.4 + i * 0.35), Vector3(4.35, 1.6, 1.4 + i * 0.35), Vector3(4.2, 2.1, 1.5 + i * 0.35), Vector3(3.95, 2.0, 1.55 + i * 0.35)], 0.06, 7)
	# 6. Schlafzimmer: Riesenbett, Wichtelbettchen, Socken an der Leine
	k = _room(o, "x_bed", Color("b9c4f2"), X.PINK, 5.0)
	_bed(k, Vector3(3.1, 0, 6.2), -90.0, 2.9, 3.3, X.RED)
	for i in 3:
		_bed(k, Vector3(-3.75, 0, 3.2 + i * 2.5), 90.0, 1.25, 1.75, [X.GREEN, X.BLUE, X.GOLD][i])
	k.paint(Color("fff0b8"), 0.4, 0.9).push(Vector3(-3.0, 3.6, 12.6)).ball(0.80, 22).pop()                              # Mondlampe mit Zipfelmütze
	X.cap(k, Vector3(-3.0, 4.15, 12.6), 0.62, X.RED, Vector3(8, 0, 12))
	for i in 16:
		k.paint(Color("fff3b0"), 0.6, 1.3).push(Vector3(4.0 * sin(i * 2.4), 4.62, 0.9 + i * 0.8), Vector3(90, 0, i * 30)).prism(MeshKit.star(5, 0.12, 0.05), 0.02).pop()
	_table(k, Vector3(3.9, 0, 9.4), 0.9, 0.9, 0.8)
	X.mug(k, Vector3(3.9, 0.88, 9.4), 0.26, X.GREEN)
	# 7. Kaminstube: Kamin mit Socken, großer Christbaum, Ohrensessel
	k = _room(o, "x_fire", Color("f3b9a4"), X.RED, 6.0)
	k.push(Vector3(4.1, 0, 6.6), Vector3(0, -90, 0))
	for x in 7:                                          # gemauert aus Lebkuchensteinen
		for y in 6:
			if x > 1 and x < 5 and y < 4:
				continue
			k.paint([D.WOOD, D.WOOD2, D.WOOD3][(x + y * 2) % 3], 0.12).push(Vector3(-1.56 + x * 0.52 + (0.0 if y % 2 else 0.0), 0.24 + y * 0.46, 0)).rbox(Vector3(0.49, 0.43, 0.9), 0.06, 1).pop()
	k.paint(Color("6b4636"), 0.05).push(Vector3(0, 0.95, -0.25)).rbox(Vector3(1.6, 1.9, 0.3), 0.03, 1).pop()
	k.paint(D.WOOD2, 0.15).push(Vector3(0, 2.85, 0.08)).rbox(Vector3(4.0, 0.22, 1.2), 0.07, 1).pop()
	_icing(k, Vector3(-1.95, 2.86, 0.68), Vector3(1.95, 2.86, 0.68), 0.13)
	for i in 5:                                          # Feuer
		k.paint([Color("ff8a2a"), Color("ffc93c")][i % 2], 0.3, 1.5).push(Vector3(-0.48 + i * 0.24, 0.22, 0.05 + 0.1 * (i % 2))).lathe([Vector2(0.17, 0), Vector2(0.15, 0.16), Vector2(0, 0.62 + 0.22 * ((i * 2) % 3))], 8).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(D.WOOD2.darkened(0.2), 0.1).rod(Vector3(-0.6, 0.12, 0.05 + g * 0.12), Vector3(0.6, 0.18, 0.05 - g * 0.12), 0.10, 8)
	for i in 4:
		X.sock(k, Vector3(-1.35 + i * 0.9, 2.62, 0.78), 0.62, [X.RED, X.GREEN, X.BLUE, X.RED][i])
	X.wreath(k, Vector3(0, 3.70, 0.35), 0.55)
	for g: float in [-1.0, 1.0]:
		K.candle(k, Vector3(g * 1.6, 2.96, 0.1), 0.5, 0.10, [X.RED, X.ICING][int(g > 0.0)])
	k.pop()
	K.fine = 1.0
	X.tree(k, Vector3(-3.0, 0, 7.4), 4.4, 2, 1.0)
	K.fine = 0.7
	for i in 7:
		var a := i * 0.9
		X.gift(k, Vector3(-3.0 + cos(a) * 1.35, 0, 7.4 + sin(a) * 1.5), Vector3(0.62, 0.46 + 0.1 * (i % 3), 0.6), X.COATS[i], X.ICING if i == 2 else X.GOLD, i * 33.0)
	k.push(Vector3(3.2, 0, 10.6), Vector3(0, -120, 0))    # Ohrensessel
	k.paint(X.GREEN, 0.15).push(Vector3(0, 0.45, 0)).rbox(Vector3(1.5, 0.5, 1.3), 0.18, 3).pop().push(Vector3(0, 1.25, -0.52), Vector3(-8, 0, 0)).rbox(Vector3(1.5, 1.7, 0.34), 0.17, 3).pop()
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 0.72, 0.78, 0.02)).rbox(Vector3(0.32, 0.62, 1.25), 0.15, 3).pop()
	k.pop()


static func _perches(o: Dictionary) -> void:             ## hoch versteckte Mäuschen sitzen auf einem Regal mit Kissen
	for id: String in HouseRooms.LIST:
		if HouseRooms.LIST[id].kind != "santahouse":
			continue
		for p: Vector3 in HouseRooms.LIST[id].peek:
			if p.y > 2.0:
				var k := o["room_" + id] as MeshKit
				k.paint(D.WOOD2, 0.1).push(p + Vector3(signf(p.x) * 0.35, -0.92, 0)).rbox(Vector3(1.5, 0.12, 1.2), 0.04, 1).pop()
				k.paint(X.RED, 0.05).push(p + Vector3(0, -0.82, 0)).sph(Vector3(0.52, 0.12, 0.50), 14, 6).pop()


# --- Umbauten ------------------------------------------------------------------------------------------------------------------

## Zuckerstange mit Sternlaterne
static func _post(k: MeshKit, p: Vector3, h: float, s := 1.6) -> void:
	D.beam(k, p, p + Vector3(0, h, 0), 0.10, X.RED if p.x < 0.0 else X.GREEN)
	X.gumdrop(k, p, 0.26, X.GOLD, 11)
	D.lantern(k, p + Vector3(0, h + 0.20, 0), s, 1 + int(p.x > 0.0))


## Bogen aus Punkten, w halbe Breite, h Höhe
static func _arc(c: Vector3, w: float, h: float, n: int, side := false) -> Array:
	var o := []
	for i in n:
		var t := i / (n - 1.0) * PI
		o.push_back(c + (Vector3(0, sin(t) * h, -cos(t) * w) if side else Vector3(-cos(t) * w, sin(t) * h, 0)))
	return o


static func _grow(o: Dictionary) -> void:
	var k := G._new(o, "baubles_2")                      # Lichterkranz auf Zuckerstangen
	var ring := []
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var p := Vector3(clampf(sin(a) * 6.2, -5.5, 5.5), 0.05, clampf(-1.0 + cos(a) * 5.6, -5.5, 3.3))
		ring.push_back(p + Vector3(0, 2.5, 0))
		_post(k, p, 2.3)
	for i in 8:
		if i != 0 and i != 7 or true:
			D.bulbs(k, ring[i], ring[(i + 1) % 8], 0.55, 12)
	k = G._new(o, "baubles_3")                            # Riesenstern mit Schweif hinter dem Baum
	for g: float in [-1.0, 1.0]:
		D.beam(k, Vector3(g * 1.6, 0.05, -5.2), Vector3(g * 0.9, 8.0, -5.2), 0.20, X.RED if g < 0.0 else X.GREEN)
	X.star(k, Vector3(0, 9.6, -5.1), 2.1)
	for q in 5:
		var tail := []
		for i in 12:
			var t := i / 11.0
			tail.push_back(Vector3(1.0 + t * 4.4, 9.5 + 0.38 * q - 0.7 - t * t * (3.4 - 0.30 * q), -5.15))
		k.paint([X.GOLD, X.ICING, X.PINK, X.ICING, X.GOLD][q], 0.5, 0.6).tube(tail, 0.10, 6)
	k = G._new(o, "cookietin_2")                          # Schneeflocken auf Stäben
	for i in 14:
		var a := TAU * i / 14.0
		var p := Vector3(clampf(sin(a) * 4.7, -4.5, 4.5), 0.1, clampf(-1.0 + cos(a) * 4.4, -4.6, 2.6))
		var h := 1.1 + 0.8 * absf(sin(i * 1.7))
		k.paint(X.ICING, 0.4).rod(p, p + Vector3(0, h, 0), 0.03, 5)
		k.paint([Color.WHITE, Color("bfe6ff"), X.PINK.lightened(0.3)][i % 3], 0.5, 0.5).push(p + Vector3(0, h, 0), Vector3(0, i * 30, 0)).prism(MeshKit.star(6, 0.34, 0.12), 0.05).pop()
	k = G._new(o, "cookietin_3")                          # Riesenlebkuchen mit Plätzchenbogen
	X.ginger(k, Vector3(0, 0.1, -4.3), 3.9, 2)
	for i in 13:
		var t := (0.06 + 0.88 * i / 12.0) * PI
		k.push(Vector3(-cos(t) * 4.2, 1.2 + sin(t) * 6.6, -4.45), Vector3(0, 0, i * 20))
		D.cookie(k, 0.62, i % 2, [X.ICING, Color("7ccf98"), X.PINK, X.RED][i % 4])
		k.pop()
	var arc := _arc(Vector3(0, 1.2, -4.62), 4.2, 6.6, 21)
	X.striped(k, arc, 0.13, X.RED, X.ICING, 27, 8)
	k = G._new(o, "hopdeer_2")                            # zwei Rentierkinder, Lichterketten an Stangen
	X.deer(k, Vector3(-3.3, 0.10, 2.0), 0.95, 40.0, X.FUR.lightened(0.12), X.INK)
	X.deer(k, Vector3(3.2, 0.10, 2.1), 0.85, -30.0, X.FUR.lightened(0.22), X.RED)
	for x: float in [-4.5, 4.5]:
		_post(k, Vector3(x, 0.05, 0.3), 3.1)
	D.bulbs(k, Vector3(-4.5, 3.3, 0.3), Vector3(-2.2, 6.1, -3.8), 0.7, 14)
	D.bulbs(k, Vector3(4.5, 3.3, 0.3), Vector3(2.2, 6.1, -3.8), 0.7, 14)
	k = G._new(o, "hopdeer_3")                            # Schlitten mit Rentieren fliegt über einen Lichterbogen
	var arc3 := _arc(Vector3(0, 0.1, -3.9), 4.5, 7.3, 21)
	X.striped(k, arc3, 0.18, X.RED, X.ICING, 31, 9)
	for i in range(1, 20):
		X.star(k, (arc3[i] as Vector3) + Vector3(0, 0, 0.22), 0.26, Vector3(0, 0, i * 20), X.GOLD if i % 2 else X.ICING, 0.8)
	k.push(Vector3(0.4, 7.75, -3.9), Vector3(0, 90, 0), Vector3.ONE * 0.92)
	X.sled(k, Vector3(0, 0.15, -2.6), 1.0)
	X.santa(k, Vector3(0, 0.38, -2.7), 0.62, 1, 0.0, false, false)
	for i in 2:
		X.deer(k, Vector3(0, 0.05 + 0.25 * i, -0.5 + i * 1.9), 0.85, 0.0, X.FUR, X.RED if i else X.INK, 1.0)
	k.pop()
	k = G._new(o, "jackbox_2")                            # Schleifen flattern um die Pakete
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		var p := Vector3(clampf(sin(a) * 4.5, -4.4, 4.4), 0.10, clampf(-1.0 + cos(a) * 4.3, -4.5, 2.6))
		X.gift(k, p, Vector3(0.95, 0.80 + 0.2 * (i % 2), 0.95), X.COATS[(i + 2) % 7], X.ICING if (i + 2) % 7 == 2 else X.RED if (i + 2) % 7 != 0 else X.GOLD, rad_to_deg(a))
		k.paint(X.COATS[i], 0.5)
		K.hose(k, [p + Vector3(0, 1.4, 0), p + Vector3(0.25, 1.9, 0), p + Vector3(-0.2, 2.4, 0.1), p + Vector3(0.2, 2.9, 0)], [0.10, 0.11, 0.09, 0.02], 7, 3)
	k = G._new(o, "jackbox_3")                            # Bogen voller Geschenke mit goldenem Stern
	var arc4 := _arc(Vector3(0, 0.1, -4.5), 4.3, 7.0, 21)
	k.paint(X.GOLD, 0.8, 0.15).tube(arc4, 0.18, 9)
	for i in range(1, 20):
		X.gift(k, (arc4[i] as Vector3) + Vector3(0, -0.28, 0.1), Vector3(0.62, 0.52, 0.58), X.COATS[i % 7], X.ICING if i % 7 == 2 else X.GOLD, i * 27.0)
	X.star(k, Vector3(0, 8.1, -4.4), 0.95)
	k = G._new(o, "xmaspyr_2")                            # Schwibbögen: Lichterbögen an drei Seiten
	for e: Array in [[Vector3(0, 0.05, -5.5), 0.0], [Vector3(-5.6, 0.05, -1.0), 90.0], [Vector3(5.6, 0.05, -1.0), 90.0]]:
		k.push(e[0], Vector3(0, e[1], 0))
		for r: float in [3.2, 2.6]:
			k.paint(D.WOOD, 0.2).tube(_arc(Vector3.ZERO, r, r * 0.78, 17), 0.10, 7)
		for i in 7:
			var t := (0.10 + 0.80 * i / 6.0) * PI
			K.candle(k, Vector3(-cos(t) * 3.2, sin(t) * 2.5, 0), 0.42, 0.075, [X.RED, X.ICING][i % 2])
		for i in 3:
			X.tree(k, Vector3(-1.3 + i * 1.3, 0, 0), 1.1 + 0.5 * (i % 2), 1, float(i))
		k.pop()
	k = G._new(o, "xmaspyr_3")                            # vier Riesenkerzen an den Ecken, verbunden mit Girlanden
	var tops := []
	for e: Array in [[-5.2, -5.2], [5.2, -5.2], [5.2, 2.7], [-5.2, 2.7]]:
		var p := Vector3(e[0], 0.05, e[1])
		var hh := 6.6 if float(e[1]) < 0.0 else 3.6
		k.paint(X.GOLD, 0.8).push(p).lathe([Vector2(0.95, 0), Vector2(1.0, 0.22), Vector2(0.55, 0.50), Vector2(0, 0.5)], 18).pop()
		K.candle(k, p + Vector3(0, 0.45, 0), hh, 0.46, X.RED if tops.size() % 2 else X.ICING)
		tops.push_back(p + Vector3(0, hh - 0.2, 0))
	for i in 4:
		if i != 2:
			D.garland(k, tops[i], tops[(i + 1) % 4], 1.0, 0.16)
	k = G._new(o, "nutcracker_2")                         # zwei Wachen
	for g: float in [-1.0, 1.0]:
		X.cracker(k, Vector3(g * 4.05, 0.08, -0.4), 1.05, X.GREEN if g < 0.0 else X.BLUE, -g * 10.0, 0.0, X.RED)
		_post(k, Vector3(g * 4.45, 0.05, 1.9), 2.0)
	k = G._new(o, "nutcracker_3")                         # Festungstor mit zwei Türmen und Konfettikanonen
	for g: float in [-1.0, 1.0]:
		var p := Vector3(g * 3.75, 0.05, -3.9)
		for q in 8:
			k.paint([X.RED, X.ICING][q % 2], 0.4).push(p + Vector3(0, q * 0.72, 0)).cyl(0.78, 0.72, 0.03, 20).pop()
		k.paint(X.GOLD, 0.8).push(p + Vector3(0, 5.76, 0)).lathe([Vector2(0.98, 0), Vector2(1.02, 0.18), Vector2(0.55, 0.9), Vector2(0, 1.9)], 20).pop()
		X.star(k, p + Vector3(0, 7.95, 0), 0.36)
		k.push(Vector3(g * 2.3, 0.35, -4.2), Vector3(-42, -g * 16, 0))
		k.paint(X.GREEN, 0.5).push(Vector3.ZERO, Vector3(90, 0, 0)).lathe([Vector2(0.30, -0.4), Vector2(0.36, 0), Vector2(0.28, 1.3), Vector2(0.36, 1.42), Vector2(0, 1.42)], 16).pop()
		for i in 12:
			k.paint(X.COATS[i % 7], 0.5).push(Vector3(sin(i * 2.4) * 0.12 * i * 0.5, cos(i * 2.4) * 0.12 * i * 0.5, 1.7 + i * 0.22), Vector3(i * 40, i * 60, 0)).rbox(Vector3(0.16, 0.03, 0.12), 0.01, 1).pop()
		k.pop()
		D.bulbs(k, p + Vector3(-g * 0.7, 5.6, 0.4), Vector3(g * 1.2, 7.4, -1.5), 0.5, 10)
	k = G._new(o, "bellswing_2")                          # Glöckchenreihe vorn
	D.garland(k, Vector3(-4.4, 2.75, 0.86), Vector3(4.4, 2.75, 0.86), 0.55, 0.09)
	for i in 7:
		X.bell(k, Vector3(-3.0 + i * 1.0, 1.85 - 0.55 * sin(i / 6.0 * PI) + 0.35, 0.86), 0.24, [X.GOLD, X.RED, X.GREEN][i % 3], Vector3(0, 0, 10 * sin(i * 2.0)))
	for x: float in [-4.4, 4.4]:
		_post(k, Vector3(x, 0.05, 2.3), 1.9)
	k = G._new(o, "bellswing_3")                          # goldener Glockenbogen hinter der Schaukel
	var arc5 := _arc(Vector3(0, 0.1, -4.5), 4.3, 7.8, 25)
	X.striped(k, arc5, 0.20, X.GOLD, X.ICING, 31, 9)
	for i in range(2, 23, 2):
		X.bell(k, (arc5[i] as Vector3) + Vector3(0, -0.55, 0.05), 0.40 + 0.10 * sin(i / 24.0 * PI), X.GOLD, Vector3(0, 0, 8 * sin(i * 1.3)))
	X.star(k, Vector3(0, 8.7, -4.4), 0.90)
	k = G._new(o, "toytrain_2")                           # Bogen aus Bauklötzen über der vorderen Strecke, Signale
	var arc6 := _arc(Vector3(4.0, 0.1, 2.25), 1.75, 3.3, 13, true)
	k.paint(X.GOLD, 0.5).tube(arc6, 0.10, 7)
	for i in range(0, 13):
		X.block(k, (arc6[i] as Vector3) - Vector3(0, 0.22, 0), 0.46, X.COATS[i % 5], Vector3(i * 9, i * 14, 0))
	for x: float in [-6.5, 6.6]:
		_post(k, Vector3(x, 0.05, 3.75), 2.0)
	k = G._new(o, "toytrain_3")                           # Teddy und Bauklotztor thronen über dem Paket
	for g: float in [-1.0, 1.0]:
		for q in 6:
			X.block(k, Vector3(g * 4.6 - 0.3, 0.08 + q * 0.92, -3.0), 0.92, X.COATS[(q + int(g > 0.0) * 2) % 5], Vector3(0, 8 * sin(q * 2.0 + g), 0))
	for i in 10:
		X.block(k, Vector3(-4.85 + i * 1.0, 5.6 + 0.6 * sin(i / 9.0 * PI), -3.0), 0.92, X.COATS[(i * 2) % 5], Vector3(0, 0, 14 * cos(i / 9.0 * PI)))
	X.star(k, Vector3(-0.3, 8.0, -3.0), 0.85)
	X.santa(k, Vector3(-0.3, 5.1, -1.6), 1.25, 2)
	k = G._new(o, "cocoaride_2")                          # Marshmallows am Ufer, Kakaobrunnen
	for e: Array in [[-6.35, 3.95], [6.35, 3.95]]:
		X.mug(k, Vector3(e[0], 0.08, e[1]), 0.42, X.RED if float(e[0]) < 0.0 else X.GREEN)
		for i in 3:
			X.ell(k, Vector3(float(e[0]) + 0.10 * sin(i * 2.0), 1.25 + 0.26 * i, e[1]), Vector3.ONE * (0.15 - 0.03 * i), X.ICING, Vector3.ZERO, 9, 0.1)
	for i in 5:
		X.marsh(k, Vector3(-1.0 + i * 0.95, 0.34, 1.15 + 0.25 * (i % 2)), 0.32, [X.PINK, X.ICING, X.MINT][i % 3], Vector3(12, i * 40, 10))
	k = G._new(o, "cocoaride_3")                          # Zuckergussregenbogen, darauf ein Weihnachtsmann mit Kanne
	for q in 5:
		k.paint([X.RED, X.GOLD, X.GREEN, X.BLUE, X.PINK][q], 0.5, 0.15).tube(_arc(Vector3(1.0, 0.1, -4.15), 4.6 - q * 0.26, 8.0 - q * 0.30, 27), 0.15, 7)
	for g: float in [-1.0, 1.0]:
		for i in 4:
			X.ell(k, Vector3(1.0 + g * (4.1 + 0.4 * sin(i * 2.0)), 0.3 + 0.12 * i, -4.1 + 0.3 * cos(i * 2.0)), Vector3(0.62, 0.42, 0.50), X.ICING, Vector3.ZERO, 11, 0.1)
	X.santa(k, Vector3(1.0, 8.05, -4.15), 1.05, 2)
	k = G._new(o, "santahouse_2")                         # Wichtel begrüßen, Zuckerstangen am Weg
	for g: float in [-1.0, 1.0]:
		X.elf(k, Vector3(g * 4.40, 0.10, 2.05), 1.35, [X.RED, X.BLUE][int(g > 0.0)], 1, -g * 18.0, X.GREEN)
		X.cane(k, Vector3(g * 3.50, 0.05, 2.25), 1.9, 0.095, 90.0 + g * 90.0, X.RED)
	k = G._new(o, "santahouse_3")                         # Mond mit Zipfelmütze, davor der Schlitten, Lichterketten hinauf
	k.paint(Color("ffe9a8"), 0.4, 0.55).push(Vector3(1.3, 8.6, -3.6), Vector3(90, 0, 0)).push(Vector3(0, -0.12, 0)).cyl(2.0, 0.24, 0.08, 40).pop().pop()
	X.cap(k, Vector3(1.05, 10.1, -3.6), 1.35, X.RED, Vector3(0, 0, 10))
	D.beam(k, Vector3(1.6, 5.2, -3.7), Vector3(1.4, 6.8, -3.7), 0.18, X.RED)
	k.push(Vector3(1.4, 8.1, -3.1), Vector3(-6, 90, 0), Vector3.ONE * 0.52)
	X.sled(k, Vector3(0, 0, -2.2), 1.1)
	X.santa(k, Vector3(0, 0.25, -2.3), 0.66, 1, 0.0, false, false)
	for i in 2:
		X.deer(k, Vector3(0, 0.1 + 0.2 * i, 0.0 + i * 1.9), 0.9, 0.0, X.FUR, X.RED if i else X.INK, 1.0)
	k.pop()
	for g: float in [-1.0, 1.0]:
		D.bulbs(k, Vector3(g * 4.3, 2.9, -1.4), Vector3(1.3 + g * 1.3, 7.4, -3.3), 0.7, 20)
