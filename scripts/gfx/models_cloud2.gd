class_name ModelsCloud2
extends RefCounted
## Traumland: das Riesenbett von außen, die Traumschafe und die sieben Zimmer (w_… in HouseRooms).

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const W := preload("res://scripts/gfx/dress_cloud.gd")
const C := preload("res://scripts/gfx/models_cloud.gd")
const H := preload("res://scripts/gfx/models_house.gd")


static func add(o: Dictionary) -> void:
	_outside(o)
	_people(o)
	_rooms(o)
	_perches(o)
	_more(o)


static func _outside(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 4, M.LILAC, M.PINK)
	C.floor_(k, 5, 4)
	k.push(Vector3(0, 0, -1.0))                        # Riesenbett: Decke vorn, dahinter das Kissen mit dem schlafenden Mond
	for i in 9:                                        # Flickendecke aus weichen Kissenfeldern
		for q in 3:
			var x := -3.72 + i * 0.93
			var y := 2.25 + 0.55 * sin((i + 0.5) / 9.0 * PI) - q * 0.02
			k.paint(W.BOW[(i + q * 2) % 6].lerp(W.PUFF, 0.22), 0.12).push(Vector3(x, y, -0.55 - q * 0.75), Vector3(0, 0, cos((i + 0.5) / 9.0 * PI) * 12.0)).rbox(Vector3(0.98, 0.42, 0.80), 0.20, 3).pop()
	for i in 9:                                        # Vorderseite der Decke
		var x := -3.72 + i * 0.93
		if absf(absf(x) - 3.45) < 0.9:
			continue
		for q in 3:
			k.paint(W.BOW[(i + q * 2 + 3) % 6].lerp(W.PUFF, 0.22), 0.12).push(Vector3(x, 0.42 + q * 0.74, -0.18)).rbox(Vector3(0.98, 0.80, 0.42), 0.18, 3).pop()
	k.paint(W.LILA.lerp(W.PUFF, 0.3), 0.15).push(Vector3(0, 1.1, -1.35)).rbox(Vector3(8.4, 2.1, 2.1), 0.3, 3).pop()
	for g: float in [-1.0, 1.0]:                       # Tore: rechts hinein, links heraus
		k.push(Vector3(g * 3.45, 0, -0.35))
		for i in 3:
			k.paint([W.PUFF, W.ROSE, W.PUFF][i], 0.2).push(Vector3(0, 0, -0.55 + i * 0.42)).prism(W._arch(1.06, 2.45), 0.44).pop()
		k.paint(Color("3b3560"), 0.0).push(Vector3(0, 0, 0.30)).prism(W._arch(0.80, 2.05), 0.46).pop()
		for i in 9:
			var a := PI * i / 8.0
			k.paint(W.PUFF.lerp(W.PUFF2, 0.4 * (i % 2)), 0.06).push(Vector3(cos(a) * 0.98, 1.42 + sin(a) * 0.95, 0.50)).sph(Vector3(0.25, 0.23, 0.20), 9, 6).pop()
		W.star(k, Vector3(0, 2.62, 0.55), 0.30, W.GOLD, 0.0, 0.6, true)
		k.pop()
		W.cane(k, Vector3(g * 4.35, 0.05, -2.75), 5.6, 0.16, [W.SKYB, W.ROSE][int(g > 0)], 18)       # Bettpfosten
		W.star(k, Vector3(g * 4.35, 5.98, -2.80), 0.42, W.GOLD, 0.0, 0.6)
	k.paint(W.LILA, 0.2).push(Vector3(0, 2.7, -2.85)).rbox(Vector3(8.5, 4.4, 0.28), 0.14, 3).pop()             # Kopfteil
	for i in 7:
		W.star(k, Vector3(-3.3 + i * 1.1, 4.25 + 0.25 * (i % 2), -2.69), 0.17, W.BUTTER, 0.0, 0.5)
	k.paint(W.PUFF, 0.12).push(Vector3(0, 3.15, -2.05), Vector3(-28, 0, 0)).rbox(Vector3(5.6, 1.7, 0.80), 0.38, 5).pop()      # Kissen
	k.push(Vector3(0, 3.55, -1.62), Vector3(-14, 0, -90))      # Mond schläft
	W.moon(k, Vector3.ZERO, 1.12, W.BUTTER, 0.0, true, 0.35)
	k.pop()
	k.push(Vector3(0, 1.0, 0.20))                      # Schild: schlafendes Schaf
	k.paint(W.PUFF, 0.2).push(Vector3(0, 0.06, 0)).rbox(Vector3(1.7, 0.95, 0.14), 0.12, 3).pop()
	k.push(Vector3(-0.05, -0.34, 0.10), Vector3(0, 62, 0), Vector3.ONE * 0.74)
	C.sheep(k, W.PUFF, Color("6b5b7c"), true)
	k.pop()
	k.pop()
	var rail := []
	for i in 49:
		rail.push_back(ModelsMore.ghost_point(i / 48.0) + Vector3.UP * 0.1)
	k.paint(W.GOLD, 0.6).tube(rail, 0.06, 6, false)
	k.pop()
	o["dreamland_base"] = k
	k = MeshKit.new()                                  # Wagen: ein Riesenpantoffel
	k.paint(W.ROSE, 0.15).push(Vector3(0, 0.02, 0.02)).rbox(Vector3(1.06, 0.20, 1.36), 0.09, 3).pop()
	k.paint(W.ROSE, 0.12).push(Vector3(0, 0.16, 0.54)).sph(Vector3(0.52, 0.32, 0.36), 18, 10).pop()
	for i in 13:                                       # Plüschrand
		var a := lerpf(-0.6, PI + 0.6, i / 12.0)
		k.paint(W.PUFF.lerp(W.PUFF2, 0.4 * (i % 2)), 0.05).push(Vector3(cos(a) * 0.50, 0.30 - 0.05 * sin(a), -0.05 - sin(a) * 0.52 + 0.30)).sph(Vector3(0.14, 0.12, 0.14), 8, 5).pop()
	k.paint(W.PUFF, 0.05).push(Vector3(0, 0.50, 0.60)).ball(0.19, 11).pop()
	k.paint(W.LILA, 0.25).push(Vector3(0, 0.29, -0.04)).rbox(Vector3(0.98, 0.10, 0.80), 0.045, 2).pop().push(Vector3(0, 0.62, -0.50), Vector3(-7, 0, 0)).rbox(Vector3(1.06, 0.68, 0.16), 0.075, 3).pop()
	W.star(k, Vector3(0, 0.62, -0.60), 0.22, W.GOLD, 180.0, 0.4)
	k.paint(F.GOLD, 0.7).rod(Vector3(-0.48, 0.62, 0.36), Vector3(0.48, 0.62, 0.36), 0.035)
	for g: float in [-1.0, 1.0]:
		k.rod(Vector3(g * 0.48, 0.62, 0.36), Vector3(g * 0.48, 0.28, 0.40), 0.03)
	o["dreamland_cart"] = k


static func _nightcap(k: MeshKit, p: Vector3, s: float, c: Color) -> void:
	k.push(p, Vector3(-8, 0, -12), Vector3.ONE * s)
	k.paint(c, 0.15).tube([Vector3(0, -0.06, 0), Vector3(0.03, 0.20, 0), Vector3(0.18, 0.34, 0), Vector3(0.36, 0.24, 0.03)], [0.22, 0.17, 0.10, 0.035], 12)
	k.paint(W.PUFF, 0.1).push(Vector3(0, -0.05, 0)).torus(0.21, 0.055, 16, 6).pop().push(Vector3(0.39, 0.19, 0.04)).ball(0.08, 8).pop()
	k.pop()


## Schaf steht aufrecht, etwa 1.45 · s hoch, winkt; für die Zimmer
static func stand(k: MeshKit, s: float, wool: Color, up := 1.0, hat := Color(0, 0, 0, 0), shut := false) -> void:
	var face := Color("6b5b7c")
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * s)
	for i in 13:
		var y := 1.0 - 2.0 * (i + 0.5) / 13.0
		var a := i * 2.39996
		var q := sqrt(1.0 - y * y)
		k.paint(wool.lerp(W.PUFF2, 0.4 * (i % 2)), 0.05).push(Vector3(cos(a) * q * 0.26, 0.52 + y * 0.26, sin(a) * q * 0.24)).sph(Vector3(0.18, 0.17, 0.18), 9, 6).pop()
	k.paint(wool, 0.05).push(Vector3(0, 0.52, 0)).sph(Vector3(0.32, 0.34, 0.30), 13, 9).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(face, 0.3).push(Vector3(g * 0.15, 0, 0.03)).lathe([Vector2(0, 0), Vector2(0.075, 0), Vector2(0.06, 0.26), Vector2(0, 0.28)], 8).pop()
		C.egg(k, Vector3(g * 0.15, 0.04, 0.09), Vector3(0.085, 0.05, 0.12), face.darkened(0.12), Vector3.ZERO, 0.3, 8)
		k.paint(face, 0.3).tube([Vector3(g * 0.26, 0.62, 0.06), Vector3(g * 0.42, lerpf(0.46, 0.70, up), 0.14), Vector3(g * lerpf(0.34, 0.50, up), lerpf(0.34, 0.98, up), 0.20)], [0.06, 0.055, 0.065], 8)
		k.push(Vector3(g * 0.31, 1.08, 0.02), Vector3(0, g * 16, -g * 24)).sph(Vector3(0.16, 0.06, 0.09), 9, 6).pop()
	C.egg(k, Vector3(0, 1.04, 0.08), Vector3(0.245, 0.255, 0.22), face, Vector3.ZERO, 0.3, 16)
	C.egg(k, Vector3(0, 0.94, 0.23), Vector3(0.155, 0.12, 0.11), face.lightened(0.30), Vector3.ZERO, 0.3, 12)
	for i in 6:
		k.paint(wool, 0.05).push(Vector3((i - 2.5) * 0.09, 1.25 + 0.045 * (1 if i % 2 else 0), 0.02)).ball(0.11, 8).pop()
	for g: float in [-1.0, 1.0]:
		if shut:
			k.paint(W.PUFF, 0.4).tube([Vector3(g * 0.11 - 0.055, 1.10, 0.27), Vector3(g * 0.11, 1.07, 0.29), Vector3(g * 0.11 + 0.055, 1.10, 0.27)], 0.014, 5)
		else:
			M.eye(k, Vector3(g * 0.108, 1.09, 0.265), 0.070)
		C.egg(k, Vector3(g * 0.175, 0.97, 0.24), Vector3(0.045, 0.028, 0.02), W.ROSE, Vector3(0, g * 30, 0), 0.2, 7)
	M.smile(k, Vector3(0, 0.905, 0.335), 0.06, 0.011, 0.02)
	if hat.a > 0.0:
		_nightcap(k, Vector3(0, 1.36, 0.0), 1.0, hat)
	k.pop()


static func _people(o: Dictionary) -> void:
	var k := MeshKit.new()
	stand(k, 1.2, W.PUFF, 1.0, W.SKYB)
	o["drm_a"] = k
	k = MeshKit.new()
	stand(k, 1.2, W.ROSE.lerp(W.PUFF, 0.4), 0.0, W.LILA)
	o["drm_b"] = k
	k = MeshKit.new()                                  # springendes Schaf
	C.sheep(k, W.PUFF, Color("6b5b7c"))
	_nightcap(k, Vector3(0, 1.20, 0.56), 0.8, W.ROSE)
	o["drm_jump"] = k
	k = MeshKit.new()                                  # Schaf mit Putzlappen und Stern
	stand(k, 1.25, W.BUTTER.lerp(W.PUFF, 0.4), 0.45)
	W.star(k, Vector3(0, 0.62, 0.52), 0.34, W.GOLD, 0.0, 0.7)
	k.paint(W.SKYB, 0.2).push(Vector3(0.50, 0.86, 0.36), Vector3(20, 0, 20)).sph(Vector3(0.18, 0.05, 0.13), 9, 5).pop()
	o["drm_polish"] = k
	k = MeshKit.new()                                  # dirigiert
	stand(k, 1.25, W.LILA.lerp(W.PUFF, 0.4), 1.0)
	k.paint(W.INK, 0.4).rod(Vector3(0.62, 1.24, 0.28), Vector3(0.76, 1.68, 0.44), 0.018, 5)
	for g: float in [-1.0, 1.0]:
		k.paint(W.INK, 0.5).push(Vector3(g * 0.08, 0.98, 0.42), Vector3(0, 0, g * 90)).lathe([Vector2(0.03, 0), Vector2(0.09, 0.15), Vector2(0, 0.15)], 7).pop()
	o["drm_lead"] = k
	k = MeshKit.new()                                  # Stern mit Gesicht, schwebt
	W.star(k, Vector3.ZERO, 0.42, W.GOLD.lightened(0.1), 0.0, 0.8, true)
	o["drm_star"] = k
	k = MeshKit.new()                                  # schlafender Mond, groß
	W.moon(k, Vector3.ZERO, 1.35, W.BUTTER, 0.0, true, 0.7)
	_nightcap(k, Vector3(0.18, 1.32, 0), 2.1, W.LILA)
	o["drm_moon"] = k
	k = MeshKit.new()                                  # Tänzerin auf der Spieluhr
	k.paint(W.GOLD, 0.8).cyl(0.42, 0.14, 0.04, 20)
	k.paint(W.PUFF, 0.4).push(Vector3(0, 0.12, 0)).cyl(0.04, 0.55, 0.0, 7).pop()
	k.paint(W.ROSE, 0.2).push(Vector3(0, 0.62, 0)).lathe([Vector2(0.58, 0), Vector2(0.46, 0.09), Vector2(0.14, 0.16), Vector2(0.13, 0.42), Vector2(0, 0.46)], 18).pop()
	for i in 12:
		k.paint(W.ROSE.lerp(W.PUFF, 0.5), 0.2).push(Vector3(cos(TAU * i / 12) * 0.55, 0.62, sin(TAU * i / 12) * 0.55)).sph(Vector3(0.13, 0.05, 0.13), 7, 4).pop()
	W.star(k, Vector3(0, 1.38, 0.0), 0.36, W.GOLD.lightened(0.1), 0.0, 0.3, true)
	for g: float in [-1.0, 1.0]:
		k.paint(W.GOLD.lightened(0.1), 0.4).tube([Vector3(g * 0.10, 0.98, 0), Vector3(g * 0.38, 1.22, 0), Vector3(g * 0.26, 1.72, 0)], 0.035, 6)
	o["drm_dancer"] = k
	for i in 3:
		k = MeshKit.new()
		C.dragonet(k, [W.MINT, W.ROSE, W.SKYB][i])
		o["drm_drake%d" % i] = k
	k = MeshKit.new()                                  # Einhornfohlen
	C.unicorn(k, W.PUFF, [W.BOW[0], W.BOW[2], W.BOW[4]], W.ROSE, true)
	o["drm_foal"] = k
	k = MeshKit.new()                                  # fliegendes Kissen
	k.paint(W.PUFF, 0.12).rbox(Vector3(0.95, 0.34, 0.70), 0.16, 4)
	k.paint(W.SKYB, 0.3)
	for g: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			k.push(Vector3(g * 0.46, 0, z * 0.33)).ball(0.07, 7).pop()
	W.wings(k, Vector3(0, 0.12, -0.10), 0.85)
	o["drm_pillow"] = k
	k = MeshKit.new()                                  # Seifenblase
	k.paint(Color("dff4ff"), 0.95, 0.35).ball(0.22, 13)
	k.paint(Color.WHITE, 0.9, 0.8).push(Vector3(-0.08, 0.10, 0.17)).ball(0.04, 6).pop()
	o["drm_bubble"] = k
	k = MeshKit.new()                                  # Regentropfen, hüpft
	k.paint(W.SKYB, 0.9, 0.2).lathe([Vector2(0, 0), Vector2(0.24, 0.10), Vector2(0.30, 0.28), Vector2(0.18, 0.56), Vector2(0, 0.88)], 15)
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.10, 0.34, 0.255), 0.060)
	M.smile(k, Vector3(0, 0.23, 0.285), 0.07, 0.012, 0.03)
	o["drm_rain"] = k
	for gold in 2:
		k = MeshKit.new()
		k.push(Vector3(0, -1.04, 0), Vector3.ZERO, Vector3.ONE)
		var face := Color("6b5b7c") if gold == 0 else Color("d99a2c")
		var wool := W.PUFF if gold == 0 else Color("ffe9a0")
		C.egg(k, Vector3(0, 1.04, 0.08), Vector3(0.245, 0.255, 0.22), face, Vector3.ZERO, 0.3, 15)
		C.egg(k, Vector3(0, 0.94, 0.23), Vector3(0.155, 0.12, 0.11), face.lightened(0.30), Vector3.ZERO, 0.3, 11)
		for i in 9:
			k.paint(wool.lerp(W.PUFF2 if gold == 0 else W.GOLD, 0.3 * (i % 2)), 0.05).push(Vector3(cos(PI * i / 8.0) * 0.27, 1.12 + sin(PI * i / 8.0) * 0.20, 0.0)).ball(0.13, 8).pop()
		for g: float in [-1.0, 1.0]:
			k.paint(face, 0.3).push(Vector3(g * 0.33, 1.02, 0.02), Vector3(0, g * 16, -g * 24)).sph(Vector3(0.15, 0.06, 0.09), 9, 6).pop()
			M.eye(k, Vector3(g * 0.108, 1.09, 0.265), 0.072)
			C.egg(k, Vector3(g * 0.175, 0.97, 0.24), Vector3(0.045, 0.028, 0.02), W.ROSE, Vector3(0, g * 30, 0), 0.2, 7)
			C.egg(k, Vector3(g * 0.26, 0.80, 0.18), Vector3(0.075, 0.065, 0.07), face.darkened(0.1), Vector3.ZERO, 0.3, 8)
		M.smile(k, Vector3(0, 0.905, 0.335), 0.06, 0.011, 0.02)
		if gold:
			for i in 4:
				k.paint(Color("fff0b0"), 0.6, 1.4).push(Vector3(cos(i * TAU / 4 + 0.7) * 0.50, 1.05 + sin(i * TAU / 4 + 0.7) * 0.42, 0)).prism(MeshKit.star(4, 0.08, 0.028), 0.03).pop()
		k.pop()
		o["drm_peek%d" % gold] = k


# --- Zimmer ------------------------------------------------------------------------------------------------------------------

## Sterne an Schnüren von der Decke
static func _hang(k: MeshKit, n: int, seed_: float, glow := 0.7) -> void:
	for i in n:
		var p := Vector3(sin(i * 12.9 + seed_) * 4.4, 5.0, fposmod(i * 3.77 + seed_, 13.2) + 0.4)
		if absf(p.x) < 1.4:
			p.x = 1.8 * signf(p.x + 0.01)
		var l := 0.6 + 0.9 * absf(sin(i * 2.3))
		k.paint(W.PUFF, 0.4).rod(p, p - Vector3(0, l, 0), 0.010, 4)
		W.star(k, p - Vector3(0, l + 0.16, 0.03), 0.17 + 0.05 * (i % 3), [W.GOLD, W.BUTTER, W.ROSE, W.SKYB][i % 4], i * 40.0, glow)


static func _puffs(k: MeshKit, big := 1.0) -> void:        ## Wolkenrand am Fuß der Wände
	for g: float in [-1.0, 1.0]:
		for i in 13:
			var r := (0.55 + 0.16 * sin(i * 2.7 + g)) * big
			k.paint(W.PUFF.lerp(W.PUFF2, 0.4 * (i % 2)), 0.06).push(Vector3(g * (4.72 - 0.10 * (i % 2)), r * 0.30, 0.6 + i * 1.07)).sph(Vector3(r, r * 0.72, r), 11, 7).pop()


static func _tree(k: MeshKit, p: Vector3, h: float, r: float, c: Color) -> void:      ## Zuckerwattebaum
	W.cane(k, p, h, 0.13, c, 10)
	for i in 7:
		var a := TAU * i / 7.0
		k.paint(c.lerp(W.PUFF, 0.20 * (i % 3)), 0.05).push(p + Vector3(cos(a) * r * 0.48, h + r * (0.12 + 0.14 * (i % 2)), sin(a) * r * 0.48)).sph(Vector3(r * 0.58, r * 0.50, r * 0.58), 11, 7).pop()
	k.paint(c, 0.05).push(p + Vector3(0, h + r * 0.55, 0)).sph(Vector3(r * 0.66, r * 0.52, r * 0.66), 12, 8).pop()


static func _pillow(k: MeshKit, p: Vector3, s: float, c: Color, rot := Vector3.ZERO) -> void:
	k.push(p, rot, Vector3.ONE * s)
	k.paint(c, 0.12).rbox(Vector3(1.5, 0.50, 1.05), 0.24, 4)
	k.paint(W.GOLD, 0.6)
	for g: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			k.push(Vector3(g * 0.72, 0, z * 0.50)).ball(0.075, 7).pop()
	k.pop()


static func _rooms(o: Dictionary) -> void:
	var opt := {"frame": W.GOLD}
	# 1. Kissenberg
	var k := H._shell([Color("cfc4f0"), Color("d9d0f5"), W.LILA, Color("f3edfb"), Color("e6def8"), Color("a99ad8")], opt)
	H._carpet(k, "w_bed", W.ROSE, W.PUFF)
	H._rail(k, "w_bed", W.GOLD)
	_puffs(k)
	for i in 24:
		var g := 1.0 if i % 2 else -1.0
		var row := (i / 2) % 3
		_pillow(k, Vector3(g * (3.9 - row * 0.62 + 0.1 * sin(i * 2.0)), 0.30 + 0.52 * (2 - row), 1.6 + (i / 6) * 3.3 + 0.8 * row * 0.6), 1.0 + 0.12 * (i % 3), W.BOW[i % 6].lerp(W.PUFF, 0.3), Vector3(8 * sin(i * 1.3), i * 33, 10 * cos(i * 2.1)))
	_hang(k, 20, 0.0)
	o["room_w_bed"] = k
	# 2. Sternenwerkstatt
	k = H._shell([Color("6d78bc"), Color("7782c4"), Color("565f9f"), Color("d9c6a8"), Color("cbb798"), Color("4a5290")], {"frame": W.GOLD, "sky": true})
	H._carpet(k, "w_stars", Color("8a94d6"), W.GOLD)
	H._rail(k, "w_stars", W.GOLD)
	for g: float in [-1.0, 1.0]:                       # Werkbänke mit Sternen in Arbeit
		k.paint(W.LILA, 0.3).push(Vector3(g * 3.7, 0.92, 7.2)).rbox(Vector3(1.6, 0.16, 7.2), 0.06, 2).pop()
		for z: float in [4.2, 7.2, 10.2]:
			k.paint(W.LILA.darkened(0.15), 0.3).push(Vector3(g * 3.7, 0.45, z)).rbox(Vector3(1.2, 0.9, 0.2), 0.05, 1).pop()
		for i in 7:
			k.push(Vector3(g * (3.55 + 0.25 * (i % 2)), 1.06, 4.2 + i * 1.0), Vector3(-90, i * 50, 0))
			W.star(k, Vector3.ZERO, 0.32, [W.GOLD, W.PUFF, W.BUTTER][i % 3], 0.0, [0.5, 0.05, 0.3][i % 3])
			k.pop()
		for i in 3:                                    # Farbtöpfe
			k.paint(W.PUFF, 0.5).push(Vector3(g * 4.25, 1.0, 4.8 + i * 2.1)).cyl(0.17, 0.30, 0.03, 12).pop()
			k.paint(W.BOW[(i * 2 + int(g > 0)) % 6], 0.7, 0.2).push(Vector3(g * 4.25, 1.30, 4.8 + i * 2.1)).sph(Vector3(0.17, 0.05, 0.17), 11, 5).pop()
	for i in 40:                                       # Regal voller fertiger Sterne
		var g := 1.0 if i % 2 else -1.0
		W.star(k, Vector3(g * 4.84, 2.0 + 0.72 * ((i / 2) % 4), 0.9 + (i / 8) * 2.75 + 0.6 * ((i / 2) % 4) * 0.5), 0.20 + 0.05 * (i % 3), [W.GOLD, W.BUTTER, W.ROSE, W.SKYB][i % 4], -g * 90.0, 0.7)
	_hang(k, 22, 2.0, 1.1)
	o["room_w_stars"] = k
	# 3. Zuckerwattewald
	k = H._shell([Color("f6c6dc"), Color("f9d2e4"), W.ROSE, Color("e6f3dc"), Color("d9ecd0"), Color("e39abf")], opt)
	H._carpet(k, "w_candy", W.PUFF, W.ROSE, 1.9)
	H._rail(k, "w_candy", W.GOLD)
	_puffs(k, 0.8)
	for i in 12:
		var g := 1.0 if i % 2 else -1.0
		_tree(k, Vector3(g * (2.7 + 1.35 * absf(sin(i * 1.9))), 0, 1.2 + i * 1.08), 1.7 + 0.8 * absf(sin(i * 2.7)), 0.85 + 0.2 * (i % 3), [W.ROSE, W.SKYB, W.LILA, W.BUTTER][i % 4])
	for i in 9:                                        # Lollis
		var g := 1.0 if i % 2 else -1.0
		var p := Vector3(g * (2.2 + 0.25 * (i % 3)), 0, 2.0 + i * 1.25)
		k.paint(W.PUFF, 0.5).push(p).cyl(0.035, 0.85, 0.0, 6).pop()
		k.push(p + Vector3(0, 1.08, 0), Vector3(90, 0, 0))
		for q in 3:
			k.paint(W.BOW[(i + q) % 6], 0.7).push(Vector3(0, -0.05 - q * 0.006, 0)).cyl(0.28 - q * 0.09, 0.10 + q * 0.012, 0.03, 16).pop()
		k.pop()
	o["room_w_candy"] = k
	# 4. Mondzimmer
	k = H._shell([Color("5a5f9e"), Color("646aa9"), Color("484d88"), Color("8f8fc8"), Color("8383bd"), Color("3a3f78")], {"frame": W.GOLD, "sky": true})
	H._carpet(k, "w_moon", Color("a9a4e0"), W.BUTTER, 1.4)
	H._rail(k, "w_moon", W.GOLD)
	_puffs(k, 1.1)
	W.cloud(k, Vector3(3.2, 0.0, 7.6), Vector3(3.4, 1.35, 3.6), 11, W.PUFF, 13)      # hier liegt der Mond
	for i in 46:
		k.paint(Color("ffeeb0"), 0.5, 1.5).push(Vector3(sin(i * 12.9) * 4.6, 4.93, fposmod(i * 3.77, 13.4) + 0.3), Vector3(90, i * 30, 0)).prism(MeshKit.star(5, 0.10 + 0.05 * (i % 3), 0.05), 0.04).pop()
	k.push(Vector3(-3.6, 0, 9.4), Vector3(0, 128, 0))   # Fernrohr
	for i in 3:
		k.paint(W.GOLD, 0.7).rod(Vector3(0, 1.3, 0), Vector3(cos(i * TAU / 3) * 0.6, 0, sin(i * TAU / 3) * 0.6), 0.05, 6)
	k.paint(W.LILA, 0.5).push(Vector3(0, 1.4, 0), Vector3(58, 0, 0)).push(Vector3(0, -0.8, 0)).lathe([Vector2(0.13, 0), Vector2(0.14, 0.7), Vector2(0.20, 0.72), Vector2(0.23, 1.8), Vector2(0, 1.78)], 16).pop().pop()
	k.pop()
	for z: float in [3.6, 6.6]:                        # Himmelsfenster links
		k.push(Vector3(-4.86, 2.9, z), Vector3(0, 90, 0))
		k.paint(W.PUFF, 0.4).push(Vector3.ZERO, Vector3(90, 0, 0)).cyl(1.0, 0.06, 0.0, 28).pop()
		k.paint(Color("7f8de0"), 0.5, 0.5).push(Vector3(0, 0, 0.04), Vector3(90, 0, 0)).cyl(0.86, 0.06, 0.0, 28).pop()
		for i in 6:
			W.star(k, Vector3(cos(i * 2.4) * 0.5, sin(i * 2.4) * 0.5, 0.10), 0.10 + 0.04 * (i % 2), W.BUTTER, 0.0, 1.4)
		k.pop()
	o["room_w_moon"] = k
	# 5. Spieluhrensaal
	k = H._shell([Color("f8dcc0"), Color("fbe5cd"), W.PEACH, Color("f6e6f2"), Color("eed8ea"), Color("d9a88c")], opt)
	H._carpet(k, "w_music", W.SKYB, W.GOLD)
	H._rail(k, "w_music", W.GOLD)
	for e: Array in [[Vector3(3.4, 0, 4.6), W.ROSE], [Vector3(-3.4, 0, 7.2), W.SKYB], [Vector3(3.5, 0, 9.8), W.LILA]]:       # drei Spieldosen
		k.push(e[0])
		k.paint(e[1], 0.4).push(Vector3(0, 0.42, 0)).rbox(Vector3(1.9, 0.84, 1.9), 0.14, 3).pop()
		k.paint(W.GOLD, 0.7)
		for y: float in [0.10, 0.76]:
			k.push(Vector3(0, y, 0)).rbox(Vector3(1.96, 0.07, 1.96), 0.03, 1).pop()
		for q in 4:
			W.star(k, Vector3(sin(q * PI * 0.5) * 0.97, 0.42, cos(q * PI * 0.5) * 0.97), 0.24, W.GOLD, q * 90.0, 0.3)
		k.paint(W.GOLD, 0.8).push(Vector3(signf(-(e[0] as Vector3).x) * 1.0, 0.45, 0.45)).rod(Vector3.ZERO, Vector3(signf(-(e[0] as Vector3).x) * 0.28, 0, 0), 0.04, 6).pop()
		k.pop()
	for i in 7:                                        # Notenschlangen an den Wänden
		for g: float in [-1.0, 1.0]:
			var p := Vector3(g * 4.84, 2.6 + 0.6 * sin(i * 1.1 + g), 1.3 + i * 1.9)
			C.egg(k, p, Vector3(0.05, 0.17, 0.22), W.BOW[(i + int(g > 0)) % 6], Vector3(20, 0, 0), 0.4, 11)
			k.rod(p + Vector3(0, 0.05, 0.20 * -g), p + Vector3(0, 0.85, 0.20 * -g), 0.03, 5).rod(p + Vector3(0, 0.85, 0.20 * -g), p + Vector3(0, 0.62, 0.20 * -g + 0.3 * -g), 0.045, 5)
	for g: float in [-1.0, 1.0]:
		k.paint(W.GOLD, 0.6).tube([Vector3(g * 4.84, 1.9, 0.4), Vector3(g * 4.84, 2.5, 3.5), Vector3(g * 4.84, 1.9, 7.0), Vector3(g * 4.84, 2.5, 10.5), Vector3(g * 4.84, 1.9, 13.6)], 0.035, 5)
	for i in 4:
		W.lantern(k, Vector3([-1.7, 1.7][i % 2], 4.3, 2.4 + i * 3.0), 2.0)
	o["room_w_music"] = k
	# 6. Drachenkinderzimmer
	k = H._shell([Color("bfe8d8"), Color("caeee0"), W.MINT, Color("f9efc9"), Color("f2e4b4"), Color("8cc6b0")], opt)
	H._carpet(k, "w_drake", W.BUTTER, W.MINT.darkened(0.15))
	H._rail(k, "w_drake", W.GOLD)
	for i in 5:                                        # Bauklötze und Nester
		var g := 1.0 if i % 2 else -1.0
		k.push(Vector3(g * 3.9, 0, 2.6 + i * 2.2))
		if i in [0, 4]:
			for q in 5:
				k.paint(W.BOW[(q + i) % 6], 0.4).push(Vector3([-0.45, 0.35, -0.05, 0.1, 0.0][q], [0.3, 0.3, 0.9, 1.5, 2.1][q], 0), Vector3(0, q * 23, 0)).rbox(Vector3(0.60, 0.60, 0.60), 0.08, 2).pop()
		else:
			W.cloud(k, Vector3.ZERO, Vector3(2.3, 0.75, 2.2), 10, W.PUFF, 11)
			for q in 3:
				C.egg(k, Vector3((q - 1) * 0.48, 0.80, 0.45 + 0.1 * (q % 2)), Vector3(0.20, 0.27, 0.20), [W.ROSE, W.SKYB, W.BUTTER][q], Vector3(0, 0, (1 - q) * 9), 0.5, 13)
		k.pop()
	for g: float in [-1.0, 1.0]:                       # Bilder: Schloss, Herz, Stern
		for i in 3:
			H._frame(k, Vector3(g * 4.84, 2.9, 2.6 + i * 4.2), -g * 90.0, 1.7, 1.5, [W.ROSE, W.SKYB, W.LILA][i], W.PUFF)
			W.star(k, Vector3(g * 4.74, 2.9, 2.6 + i * 4.2), 0.44, W.BOW[(i * 2 + int(g > 0)) % 6], -g * 90.0, 0.2, true)
	_hang(k, 14, 1.0, 0.4)
	o["room_w_drake"] = k
	# 7. Regenbogenbrücke
	k = H._shell([Color("a9d4f4"), Color("b5dbf6"), Color("8fc2ec"), Color("dff0fc"), Color("d2e9fa"), Color("7fb4e2")], {"frame": W.GOLD, "sky": true})
	H._rail(k, "w_bow", W.GOLD)
	var cv := HouseRooms.curve(["w_bow"])
	var ln := cv.get_baked_length()
	for q in 6:                                        # der Weg selbst ist der Regenbogen
		var first := k.v.size()
		k.paint(W.BOW[q], 0.4, 0.10)
		for i in 41:
			var s := ln * i / 40.0
			var d := cv.sample_baked(minf(ln, s + 0.2)) - cv.sample_baked(maxf(0.0, s - 0.2))
			var side := Vector3(d.z, 0, -d.x).normalized()
			var p := cv.sample_baked(s) + Vector3.UP * 0.02
			k._vert(p + side * (0.96 - q * 0.32), Vector3.UP)
			k._vert(p + side * (0.96 - (q + 1) * 0.32), Vector3.UP)
		k._grid(first, 2, 41)
	_puffs(k, 1.25)
	for i in 9:
		var g := 1.0 if i % 2 else -1.0
		W.cloud(k, Vector3(g * (2.8 + 0.9 * absf(sin(i * 2.1))), 0.0, 1.3 + i * 1.4), Vector3(1.7, 0.7, 1.5), 7, W.PUFF, 10)
		W.cloud(k, Vector3(-g * (3.2 + 0.8 * absf(sin(i * 1.3))), 3.9 + 0.3 * (i % 2), 1.0 + i * 1.5), Vector3(1.8, 0.7, 1.2), 7, W.PUFF, 10)
	for z: float in [4.6, 9.4]:
		W.rainbow(k, Vector3(0, 0.0, z), 4.4, 0.95, 0.09, 26, false)
	o["room_w_bow"] = k


static func _perches(o: Dictionary) -> void:       ## hoch versteckte Schäfchen sitzen auf einem Wölkchen
	for id: String in HouseRooms.LIST:
		if HouseRooms.LIST[id].kind != "dreamland":
			continue
		for p: Vector3 in HouseRooms.LIST[id].peek:
			if p.y > 2.0:
				W.cloud(o["room_" + id], p + Vector3(0, -0.52, -0.05), Vector3(1.25, 0.46, 0.8), 7, W.PUFF, 9)


static func _more(o: Dictionary) -> void:
	var k := G._new(o, "dreamland_2")
	for g: float in [-1.0, 1.0]:                       # zwei Schafe mit Laterne
		k.push(Vector3(g * 4.45, 0.12, 2.15), Vector3(0, -g * 18, 0))
		stand(k, 1.25, [W.PUFF, W.ROSE.lerp(W.PUFF, 0.4)][int(g > 0)], 0.0, [W.SKYB, W.LILA][int(g > 0)])
		k.paint(W.GOLD, 0.7).tube([Vector3(g * 0.50, 0.0, 0.25), Vector3(g * 0.50, 1.75, 0.25), Vector3(g * 0.62, 1.98, 0.25), Vector3(g * 0.78, 1.90, 0.25)], 0.032, 6)
		W.lantern(k, Vector3(g * 0.78, 1.52, 0.25), 1.05)
		k.pop()
	k = G._new(o, "dreamland_3")                       # Betthimmel mit Regenbogen
	W.rainbow(k, Vector3(0, 5.7, -3.75), 4.35, 0.90, 0.11, 28, true)
	W.cloud(k, Vector3(-2.2, 6.2, -3.7), Vector3(2.3, 0.85, 1.4), 8, W.PUFF, 11)
	W.cloud(k, Vector3(2.3, 6.7, -3.7), Vector3(2.0, 0.75, 1.3), 8, W.PUFF, 11)
	for i in 7:
		W.star(k, Vector3(-2.7 + i * 0.9, 6.5 + 1.3 * sin((i + 0.5) / 7.0 * PI), -3.4), 0.30, [W.GOLD, W.ROSE, W.SKYB][i % 3], 0.0, 0.8, i == 3)
