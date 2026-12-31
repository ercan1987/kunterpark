class_name ModelsXmas
extends RefCounted
## Zehn Bahnen des Weihnachtswunderlands, Teil 1: Kugelflug, Plätzchendose, Rentier Rudi, Springgeschenke, Weihnachtspyramide,
## Nussknackerturm, Glockenschaukel, Spielzeugexpress, Kakaofahrt. Figuren aus xmas_kit.gd, Bewegung in kit_ride.gd und path_ride.gd.

const M := preload("res://scripts/gfx/models.gd")
const K := preload("res://scripts/gfx/spuk_kit.gd")
const X := preload("res://scripts/gfx/xmas_kit.gd")
const D := preload("res://scripts/gfx/dress_xmas.gd")
const W := preload("res://scripts/gfx/models_wild.gd")

const DEER_BACK := 2.90                ## Sitzhöhe auf dem Rentier
const DEER_NECK := Vector3(0, 3.05, 1.45)
const DEER_TAIL := Vector3(0, 2.95, -1.70)
const MUG := Vector3(1.75, 0.08, -1.55)       ## Riesenbecher der Kakaofahrt
const TIERS := [[0.45, 3.35, 6], [3.05, 2.35, 4], [5.45, 1.30, 0]]      ## Pyramide: Höhe, Halbmesser, Schlitten


static func add(o: Dictionary) -> void:
	_land(o)
	_baubles(o)
	_cookietin(o)
	_hopdeer(o)
	_jackbox(o)
	_xmaspyr(o)
	_nutcracker(o)
	_bellswing(o)
	_toytrain(o)
	_cocoaride(o)


static func _land(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Geschenkpapier: zerknüllt, dazu eine Schleife
	for i in 4:
		var a := i * 2.4
		var p := Vector3(cos(a) * 0.09 * i, 0.03, sin(a) * 0.09 * i)
		k.paint([X.RED, X.GREEN, X.BLUE, X.GOLD][i], 0.6).push(p, Vector3(12 - 7 * i, a * 57, 10 * (1 if i % 2 else -1))).rbox(Vector3(0.24, 0.022, 0.19), 0.008, 1).pop()
		k.paint(X.ICING, 0.5).push(p + Vector3(0, 0.014, 0), Vector3(12 - 7 * i, a * 57, 10 * (1 if i % 2 else -1))).rbox(Vector3(0.045, 0.022, 0.19), 0.006, 1).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(X.GOLD, 0.6).push(Vector3(g * 0.055 + 0.05, 0.08, 0.05), Vector3(90, 0, g * 30), Vector3(1.2, 1, 1)).torus(0.045, 0.014, 10, 5).pop()
	o["litter_wrap"] = k
	k = MeshKit.new()                      # Rennrentier, schaut nach +x wie die anderen Renntiere
	k.push(Vector3.ZERO, Vector3(0, 90, 0))
	X.deer(k, Vector3.ZERO, 0.92, 0.0, X.FUR, X.RED, 0.7)
	k.paint(X.RED, 0.25).push(Vector3(0, 1.02, -0.05)).sph(Vector3(0.24, 0.08, 0.26), 11, 5).pop()
	k.pop()
	o["race_reindeer"] = k


# --- Gemeinsames ---------------------------------------------------------------------------------------------------

static func _new(o: Dictionary, n: String) -> MeshKit:
	var k := MeshKit.new()
	o[n] = k
	return k


## Boden unter der Bahn: Lebkuchenplatte mit Zuckergussrand, am Rand Zuckerstangen, Geschenke, Tännchen und Gummitropfen
static func floor_(k: MeshKit, w: float, d: float, c := Color("e9bd8c")) -> void:
	k.paint(c, 0.08).push(Vector3(0, 0.05, -1.0)).rbox(Vector3(w * 2.0 - 0.16, 0.12, d * 2.0 - 2.1), 0.055, 1).pop()
	K.fine = 0.5
	var hw := w - 0.24
	var z0 := -d + 0.24
	var z1 := d - 2.2
	var n := 0
	for side in 3:
		var l := z1 - z0 if side < 2 else hw * 2.0
		var m := int(l / 0.62)
		for i in m + 1:
			var t := lerpf(0.0, l, float(i) / m)
			var p := Vector3(-hw if side == 0 else hw, 0.08, z0 + t) if side < 2 else Vector3(-hw + t, 0.08, z0)
			n += 1
			match n % 7:
				0: X.gift(k, p, Vector3(0.44, 0.40 + 0.08 * (n % 2), 0.44), X.COATS[n / 7 % 5], X.ICING if n / 7 % 5 == 2 else X.GOLD, n * 17.0)
				3: X.tree(k, p, 0.85 + 0.2 * (n % 2), 1, float(n))
				5: X.gumdrop(k, p, 0.22, X.COATS[n / 7 % 5], 10)
				_: D.beam(k, p, p + Vector3(0, 0.62, 0), 0.055, [X.RED, X.GREEN][n % 2])
	for side in 3:                                # Zuckergussleiste verbindet die Stangen
		var a := Vector3(-hw if side != 1 else hw, 0.52, z0)
		var b := Vector3(-hw if side == 0 else hw, 0.52, z1 if side < 2 else z0)
		k.paint(X.ICING, 0.35).rod(a, b, 0.035, 6)
	K.fine = 1.0


## Polsterbank mit Bügel, Sitzfläche bei p, schaut nach +z
static func bench(k: MeshKit, p: Vector3, w: float, c: Color, bar := true) -> void:
	k.paint(c, 0.25).push(p + Vector3(0, -0.10, 0)).rbox(Vector3(w, 0.15, 0.46), 0.06, 2).pop()
	k.push(p + Vector3(0, 0.22, -0.26), Vector3(-9, 0, 0)).rbox(Vector3(w, 0.56, 0.13), 0.06, 2).pop()
	k.paint(X.ICING, 0.2).push(p + Vector3(0, 0.47, -0.25), Vector3(-9, 0, 0)).rbox(Vector3(w * 1.02, 0.12, 0.16), 0.055, 2).pop()
	if bar:
		k.paint(X.GOLD, 0.7).rod(p + Vector3(-w * 0.46, 0.24, 0.32), p + Vector3(w * 0.46, 0.24, 0.32), 0.030, 7)


## Zuckerstangen als Stützen unter der Strecke
static func props(k: MeshKit, r: RidePath, every: float, skip: Callable) -> void:
	for j in r.marks(every):
		var p := r.pos(j * every)
		if p.y < 0.95 or skip.call(p):
			continue
		D.beam(k, Vector3(p.x, 0.0, p.z), p + Vector3(0, -0.12, 0), 0.11, [X.RED, X.GREEN][j % 2])
		X.gumdrop(k, Vector3(p.x, 0.06, p.z), 0.24, [X.GOLD, X.ICING][j % 2], 10)


# --- Kugelflug -------------------------------------------------------------------------------------------------------

static func _baubles(o: Dictionary) -> void:
	var k := _new(o, "baubles_base")
	D.queue(k, 6, 6, M.CORAL, M.SUN)
	floor_(k, 6, 6)
	k.push(Vector3(0, 0.08, -1.0))                 # großer Baumständer voller Geschenke
	k.paint(X.RED, 0.4).lathe([Vector2(1.9, 0), Vector2(1.75, 0.35), Vector2(1.2, 0.8), Vector2(0.75, 1.1), Vector2(0, 1.1)], 22).pop()
	k.push(Vector3(0, 0.08, -1.0))
	k.paint(X.GOLD, 0.7).push(Vector3(0, 0.34, 0)).torus(1.76, 0.08, 30, 7).pop()
	D.beam(k, Vector3(0, 1.0, 0), Vector3(0, 3.8, 0), 0.42, X.RED)
	for i in 7:
		var a := TAU * i / 7.0 + 0.2
		X.gift(k, Vector3(sin(a) * 2.35, 0, cos(a) * 2.35), Vector3(0.80 + 0.2 * (i % 2), 0.62 + 0.24 * (i % 3), 0.8), X.COATS[i % 7], X.ICING if i % 7 == 2 else X.GOLD, i * 31.0)
	k.pop()
	X.elf(k, Vector3(3.2, 0.1, 1.7), 1.1, X.GREEN, 1, 10.0)
	k = _new(o, "baubles_hub")                     # der Baum dreht sich mit
	k.paint(X.GOLD, 0.7).push(Vector3(0, -0.40, 0)).lathe([Vector2(0.7, 0), Vector2(1.0, 0.16), Vector2(1.0, 0.60), Vector2(0, 0.60)], 22).pop()
	for i in 10:
		var a := TAU * i / 10.0
		k.paint(X.GLOW, 0.5, 1.2).push(Vector3(sin(a) * 1.0, 0.0, cos(a) * 1.0)).ball(0.10, 8).pop()
	X.tree(k, Vector3(0, -0.55, 0), 4.7, 2, 1.0)
	k = _new(o, "baubles_arm")
	D.beam(k, Vector3(0, 0, 0.8), Vector3(0, 0, 2.62), 0.095, X.RED)
	for i in 3:                                    # Gondeln: offene Christbaumkugeln, die Krone schwebt am Bügel darüber
		var c: Color = [X.RED, X.BLUE, X.GREEN][i]
		k = _new(o, "baubles_car%d" % i)
		k.paint(c, 0.85).push(Vector3(0, -0.72, 0)).lathe([Vector2(0, 0), Vector2(0.46, 0.08), Vector2(0.80, 0.36), Vector2(0.92, 0.74), Vector2(0.90, 1.02), Vector2(0.84, 1.04), Vector2(0.80, 0.72), Vector2(0.60, 0.46), Vector2(0, 0.42)], 30).pop()
		k.paint(X.GOLD, 0.8).push(Vector3(0, 0.31, 0)).torus(0.875, 0.055, 30, 7).pop()
		for q in 10:                                 # Glitzerband
			var a := TAU * q / 10.0
			X.star(k, Vector3(sin(a) * 0.915, 0.02, cos(a) * 0.915), 0.115, Vector3(0, rad_to_deg(a), 0), X.GOLD if q % 2 else X.ICING, 0.25)
		bench(k, Vector3(0, 0.0, -0.16), 1.06, X.ICING.lerp(c, 0.22), false)
		k.paint(X.GOLD, 0.7).rod(Vector3(-0.78, 0.33, 0.30), Vector3(0.78, 0.33, 0.30), 0.032, 7)
		k.paint(X.GOLD, 0.8)
		K.hose(k, [Vector3(0, 0.25, -0.88), Vector3(0, 1.10, -0.86), Vector3(0, 1.68, -0.48), Vector3(0, 1.82, 0.0)], [0.055, 0.05, 0.045, 0.045], 8)
		k.push(Vector3(0, 1.62, 0)).cyl(0.20, 0.22, 0.03, 16).pop()
		k.push(Vector3(0, 1.93, 0), Vector3(90, 0, 0)).torus(0.10, 0.028, 14, 6).pop()
		k.paint(c, 0.85).push(Vector3(0, 1.46, 0)).lathe([Vector2(0.52, 0), Vector2(0.40, 0.12), Vector2(0.20, 0.18), Vector2(0, 0.18)], 22).pop()


# --- Plätzchendose ---------------------------------------------------------------------------------------------------

static func _cookietin(o: Dictionary) -> void:
	var k := _new(o, "cookietin_base")
	D.queue(k, 5, 5, M.CORAL, M.SUN)
	floor_(k, 5, 5)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		var p := Vector3(cos(a) * 4.55, 0.1, -1.0 + sin(a) * 3.8)
		D.beam(k, p, p + Vector3(0, 3.1, 0), 0.10, [X.RED, X.GREEN][i % 2])
		X.star(k, p + Vector3(0, 3.32, 0), 0.32)
		var b := TAU * (i + 1.5) / 4.0
		D.bulbs(k, p + Vector3(0, 2.95, 0), Vector3(cos(b) * 4.55, 3.05, -1.0 + sin(b) * 3.8), 0.65, 14)
	k = _new(o, "cookietin_disc")                   # Backblech voller Plätzchen
	k.paint(Color("d8dee6"), 0.7).cyl(3.95, 0.14, 0.06, 40).push(Vector3(0, 0.13, 0)).torus(3.88, 0.07, 44, 6).pop()
	for i in 12:
		var a := TAU * i / 12.0
		k.push(Vector3(sin(a) * 3.45, 0.155, cos(a) * 3.45), Vector3(-90, rad_to_deg(a), 0))
		D.cookie(k, 0.36, i % 2, [X.ICING, Color("7ccf98"), X.RED, X.PINK][i % 4])
		k.pop()
	k = _new(o, "cookietin_mid")                    # in der Mitte dampft der Kakao
	X.mug(k, Vector3(0, 0.05, 0), 1.18, X.RED, 2.15)
	X.striped(k, [Vector3(0.35, 1.7, -0.5), Vector3(0.62, 2.7, -0.75), Vector3(0.90, 3.6, -1.0)], 0.09)
	k = _new(o, "cookietin_pop")                    # ein Wichtel taucht aus der Sahne auf
	X.elf(k, Vector3(0, 1.55, 0), 1.45, X.GREEN, 2)
	for i in 3:
		var c: Color = [X.RED, X.GREEN, X.BLUE][i]
		k = _new(o, "cookietin_car%d" % i)          # runde Dosen, der Deckel lehnt hinten
		k.paint(c, 0.6).lathe([Vector2(0.30, 0), Vector2(0.90, 0.02), Vector2(0.96, 0.08), Vector2(0.96, 0.86), Vector2(1.0, 0.90), Vector2(0.96, 0.94), Vector2(0.86, 0.92), Vector2(0.86, 0.42), Vector2(0, 0.40)], 30)
		k.paint(X.GOLD, 0.8).push(Vector3(0, 0.12, 0)).torus(0.965, 0.040, 30, 6).pop().push(Vector3(0, 0.80, 0)).torus(0.965, 0.040, 30, 6).pop()
		for q in 8:
			var a := TAU * (q + 0.5) / 8.0
			k.paint(X.ICING, 0.5).push(Vector3(sin(a) * 0.965, 0.46, cos(a) * 0.965), Vector3(0, rad_to_deg(a), 0)).prism(MeshKit.star(6, 0.17, 0.065), 0.04).pop()
		bench(k, Vector3(0, 0.62, -0.12), 1.10, X.ICING.lerp(c, 0.25), false)
		k.paint(X.GOLD, 0.8).push(Vector3(0, 0.45, 0.34)).cyl(0.045, 0.42, 0.01, 8).pop().push(Vector3(0, 0.90, 0.34), Vector3(12, 0, 0)).torus(0.19, 0.032, 18, 6).pop()
		k.push(Vector3(0, 0.92, -0.98), Vector3(-72, 0, 0))
		k.paint(c, 0.6).cyl(0.98, 0.14, 0.05, 30)
		k.paint(X.GOLD, 0.8).push(Vector3(0, 0.13, 0)).torus(0.90, 0.035, 30, 6).pop()
		k.paint(X.ICING, 0.5).push(Vector3(0, 0.145, 0), Vector3(-90, 0, 0)).prism(MeshKit.star(6, 0.62, 0.24), 0.04).pop()
		k.pop()
		for q in 5:                                  # Plätzchen schauen heraus
			var a := deg_to_rad(-64.0 + q * 32.0)
			k.push(Vector3(sin(a) * 0.84, 0.98, cos(a) * 0.84), Vector3(-14, rad_to_deg(a), 14 * sin(q * 2.0)))
			D.cookie(k, 0.20, q % 2, [X.ICING, Color("7ccf98"), X.PINK][q % 3])
			k.pop()


# --- Rentier Rudi ------------------------------------------------------------------------------------------------------

static func _hopdeer(o: Dictionary) -> void:
	var c := X.FUR
	var k := _new(o, "hopdeer_base")
	D.queue(k, 5, 4, M.CORAL, M.SUN)
	floor_(k, 5, 4)
	k.paint(X.GREEN, 0.2).push(Vector3(0, 0.10, -1.0), Vector3.ZERO, Vector3(1.55, 1, 1)).lathe([Vector2(2.3, 0), Vector2(2.35, 0.14), Vector2(1.9, 0.26), Vector2(0, 0.26)], 34).pop()       # Kissen
	k.paint(X.GOLD, 0.4).push(Vector3(0, 0.22, -1.0), Vector3.ZERO, Vector3(1.55, 1, 1)).torus(2.33, 0.07, 40, 6).pop()
	for g: float in [-1.0, 1.0]:                    # Beine stehen fest, der Rücken hüpft
		for x: float in [-1.25, 1.35]:
			k.paint(c, 0.15)
			K.hose(k, [Vector3(x, 2.4, -1.0 + g * 0.55), Vector3(x * 1.05, 1.35, -1.0 + g * 0.64), Vector3(x * 1.06, 0.55, -1.0 + g * 0.64)], [0.44, 0.31, 0.24], 12)
			k.paint(Color("6b4636"), 0.4).push(Vector3(x * 1.06, 0.30, -1.0 + g * 0.64)).lathe([Vector2(0.34, 0), Vector2(0.30, 0.30), Vector2(0.24, 0.36), Vector2(0, 0.36)], 14).pop()
			X.bell(k, Vector3(x * 1.06 + 0.24, 0.92, -1.0 + g * 0.64), 0.10)
	X.sled(k, Vector3(-3.6, 0.1, 1.2), 0.95, X.RED, 60.0)
	X.gift(k, Vector3(3.9, 0.1, 1.3), Vector3(0.9, 0.8, 0.9), X.BLUE, X.GOLD, 20.0)
	X.tree(k, Vector3(3.9, 0.1, -3.9), 2.6, 2, 2.0)
	k = _new(o, "hopdeer_beast")                    # Rumpf, schaut nach +z
	k.paint(c, 0.15)
	K.hose(k, [Vector3(0, 2.45, 1.70), Vector3(0, 2.52, 1.0), Vector3(0, 2.54, 0.0), Vector3(0, 2.52, -1.0), Vector3(0, 2.46, -1.70)], [0.66, 0.92, 0.95, 0.94, 0.66], 20)
	X.ell(k, Vector3(0, 2.18, 0.1), Vector3(0.80, 0.68, 1.65), X.CREAM.lerp(c, 0.25), Vector3.ZERO, 20, 0.1)
	for i in 13:                                     # rote Satteldecke mit Zuckergussborte
		var a := deg_to_rad(-84.0 + i * 14.0)
		k.paint(X.RED, 0.25).push(Vector3(sin(a) * 0.96, 2.54 + cos(a) * 0.96, -0.02), Vector3(0, 0, -rad_to_deg(a))).rbox(Vector3(0.27, 0.07, 2.35), 0.03, 1).pop()
		for z: float in [-1.20, 1.16]:
			X.ell(k, Vector3(sin(a) * 0.98, 2.54 + cos(a) * 0.98, z), Vector3(0.14, 0.09, 0.09), X.ICING, Vector3(0, 0, -rad_to_deg(a)), 8, 0.2)
	for g: float in [-1.0, 1.0]:
		for z: float in [-0.75, 0.0, 0.75]:
			X.star(k, Vector3(g * 1.01, 2.62, z), 0.24, Vector3(0, g * 90, 0), X.GOLD, 0.3)
	for z: float in [0.62, -0.04, -0.70]:
		bench(k, Vector3(0, DEER_BACK + 0.62, z), 1.55, [X.GREEN, X.GOLD, X.BLUE][int(z < 0.5) + int(z < -0.5)])
	k = _new(o, "hopdeer_head")
	k.paint(c, 0.15)
	K.hose(k, [Vector3(0, -0.55, -0.25), Vector3(0, 0.10, 0.20), Vector3(0, 0.70, 0.45)], [0.66, 0.52, 0.44], 14)
	k.paint(X.RED, 0.3).push(Vector3(0, 0.05, 0.12), Vector3(38, 0, 0)).torus(0.56, 0.13, 26, 8).pop()
	X.bell(k, Vector3(0, -0.42, 0.72), 0.25)
	X.deer_head(k, Vector3(0, 1.05, 0.58), c, X.RED, 2.25)
	k = _new(o, "hopdeer_tail")
	X.ell(k, Vector3(0, 0.05, -0.18), Vector3(0.24, 0.40, 0.28), c, Vector3(-28, 0, 0), 14, 0.1)
	X.ell(k, Vector3(0, -0.02, -0.30), Vector3(0.18, 0.32, 0.20), X.ICING, Vector3(-28, 0, 0), 12, 0.1)


# --- Springgeschenke -----------------------------------------------------------------------------------------------------

static func _jackbox(o: Dictionary) -> void:
	var k := _new(o, "jackbox_base")
	D.queue(k, 5, 5, M.CORAL, M.SUN)
	floor_(k, 5, 5)
	for i in 6:                                      # offene Pakete, daraus springen die Sitze
		var a := TAU * i / 6.0
		var c: Color = X.COATS[i % 5]
		var rib := X.ICING if i % 5 == 2 else X.GOLD
		k.push(Vector3(sin(a) * 2.75, 0.10, -1.0 + cos(a) * 2.75), Vector3(0, rad_to_deg(a), 0))
		for g: float in [-1.0, 1.0]:
			k.paint(c, 0.35).push(Vector3(g * 0.80, 0.42, -0.05)).rbox(Vector3(0.10, 0.84, 1.60), 0.03, 1).pop().push(Vector3(0, 0.42 if g < 0.0 else 0.24, -0.05 + g * 0.80)).rbox(Vector3(1.68, 0.84 if g < 0.0 else 0.48, 0.10), 0.03, 1).pop()
			k.paint(rib, 0.6).push(Vector3(g * 0.86, 0.42, -0.05)).rbox(Vector3(0.02, 0.85, 0.30), 0.008, 1).pop()
		k.paint(rib, 0.6).push(Vector3(0, 0.24, 0.81)).rbox(Vector3(0.30, 0.49, 0.02), 0.008, 1).pop()
		k.paint(c, 0.35).push(Vector3(0, 0.95, -1.12), Vector3(-66, 0, 0)).rbox(Vector3(1.78, 0.14, 1.70), 0.05, 1).pop()      # Deckel
		k.paint(rib, 0.6).push(Vector3(0, 0.96, -1.115), Vector3(-66, 0, 0)).rbox(Vector3(0.30, 0.16, 1.72), 0.02, 1).pop()
		k.pop()
	k.push(Vector3(0, 0.1, -1.0))                    # in der Mitte ein Turm aus Paketen mit Stern
	X.gift(k, Vector3.ZERO, Vector3(1.7, 1.3, 1.7), X.GREEN, X.GOLD, 15.0, false)
	X.gift(k, Vector3(0, 1.4, 0), Vector3(1.3, 1.05, 1.3), X.RED, X.ICING, -12.0, false)
	X.gift(k, Vector3(0, 2.52, 0), Vector3(0.95, 0.8, 0.95), X.BLUE, X.GOLD, 22.0)
	X.star(k, Vector3(0, 4.25, 0), 0.55)
	k.pop()
	for i in 3:
		var c: Color = [X.GREEN, X.RED, X.BLUE][i]
		k = _new(o, "jackbox_car%d" % i)
		var coil := []                                 # Sprungfeder reicht bis in die Schachtel
		for q in 57:
			coil.push_back(Vector3(cos(q * 0.7) * 0.40, -0.25 - q * 0.062, -0.10 + sin(q * 0.7) * 0.40))
		k.paint(Color("dfe6ee"), 0.85).tube(coil, 0.050, 6)
		k.paint(c, 0.4).push(Vector3(0, -0.30, -0.12)).cyl(0.72, 0.16, 0.06, 24).pop()
		k.paint(X.GOLD, 0.7).push(Vector3(0, -0.22, -0.12)).torus(0.72, 0.045, 24, 6).pop()
		match i:                                        # wer aus der Schachtel springt, hält die Bank im Arm
			0: X.elf(k, Vector3(0, -0.42, -0.62), 1.55, X.GREEN, 2)
			1: X.ginger(k, Vector3(0, -0.52, -0.66), 1.42, 2)
			2: X.elf(k, Vector3(0, -0.42, -0.62), 1.55, X.BLUE, 2, 0.0, X.GOLD)
		bench(k, Vector3(0, 0.02, 0.0), 1.15, c.lerp(X.ICING, 0.12))


# --- Weihnachtspyramide ----------------------------------------------------------------------------------------------------

static func _xmaspyr(o: Dictionary) -> void:
	var k := _new(o, "xmaspyr_base")
	D.queue(k, 6, 6, M.CORAL, M.SUN)
	floor_(k, 6, 6)
	k.push(Vector3(0, 0.08, -1.0))
	k.paint(D.WOOD2, 0.2).cyl(4.35, 0.20, 0.06, 44)
	D.beam(k, Vector3(0, 0, 0), Vector3(0, 7.2, 0), 0.16, X.RED)
	for i in 8:                                        # Kerzen rundherum und Bögen dazwischen
		var a := TAU * (i + 0.5) / 8.0
		var p := Vector3(sin(a) * 4.45, 0.1, cos(a) * 4.45)
		k.paint(X.GOLD, 0.7).push(p).lathe([Vector2(0.34, 0), Vector2(0.38, 0.10), Vector2(0.20, 0.22), Vector2(0, 0.22)], 14).pop()
		K.candle(k, p + Vector3(0, 0.18, 0), 0.95, 0.15, [X.RED, X.ICING][i % 2])
	k.pop()
	for q in 3:                                        # die drei Stockwerke, jedes ein Teller mit Figuren
		var r: float = TIERS[q][1]
		k = _new(o, "xmaspyr_tier%d" % q)
		k.paint(D.WOOD3, 0.2).push(Vector3(0, -0.10, 0)).cyl(r + 0.45, 0.13, 0.05, 40).pop()
		k.paint([X.RED, X.GREEN, X.GOLD][q], 0.4).push(Vector3(0, -0.04, 0)).torus(r + 0.45, 0.085, 44, 7).pop()
		k.paint(X.ICING, 0.35).push(Vector3(0, -0.12, 0)).torus(r + 0.36, 0.06, 44, 6).pop()
		var m: int = TIERS[q][2]
		for i in m:
			var a := TAU * i / m
			k.push(Vector3(sin(a) * r, 0.0, cos(a) * r), Vector3(0, rad_to_deg(a) + 90.0, 0))       # Schlitten fahren im Kreis
			X.sled(k, Vector3(0, 0.03, 0), 0.74, X.COATS[(i + q) % 5])
			bench(k, Vector3(0, 0.60, -0.10), 0.98, X.ICING.lerp(X.COATS[(i + q) % 5], 0.3))
			k.pop()
			var b := TAU * (i + 0.5) / m                 # dazwischen stehen Figuren
			var p := Vector3(sin(b) * r, 0.03, cos(b) * r)
			match (i + q) % 4:
				0: X.cracker(k, p, 0.44, X.COATS[i % 2], rad_to_deg(b))
				1: X.deer(k, p, 0.62, rad_to_deg(b) + 90.0, X.FUR, X.RED if i == 1 else X.INK)
				2: X.ginger(k, p, 0.78, 1, rad_to_deg(b))
				3: X.elf(k, p, 0.82, X.GREEN, 1, rad_to_deg(b))
		if m == 0:
			X.santa(k, Vector3(0, 0.03, 0.62), 0.62, 1)
			X.tree(k, Vector3(0.85, 0.03, -0.3), 1.35, 2, 1.0)
			X.gift(k, Vector3(-0.80, 0.03, -0.2), Vector3(0.6, 0.5, 0.6), X.BLUE, X.GOLD, 20.0)
			X.elf(k, Vector3(-0.35, 0.03, -0.95), 0.72, X.GREEN, 2, 200.0)
		else:                                          # Säulen tragen das nächste Stockwerk
			for i in 6:
				var a := TAU * (i + 0.5) / 6.0
				var r1: float = float(TIERS[q + 1][1]) * 0.72
				D.beam(k, Vector3(sin(a) * r1 * 1.06, 0.0, cos(a) * r1 * 1.06), Vector3(sin(a) * r1, float(TIERS[q + 1][0]) - float(TIERS[q][0]) - 0.35, cos(a) * r1), 0.075, [X.RED, X.GREEN][i % 2])
	k = _new(o, "xmaspyr_wheel")                       # Flügelrad, von der Kerzenwärme getrieben
	k.paint(X.GOLD, 0.8).push(Vector3(0, -0.12, 0)).lathe([Vector2(0.34, 0), Vector2(0.38, 0.14), Vector2(0.20, 0.34), Vector2(0, 0.36)], 16).pop()
	for i in 10:
		var a := TAU * i / 10.0
		k.push(Vector3.ZERO, Vector3(0, rad_to_deg(a), 0))
		k.paint(D.WOOD, 0.2).rod(Vector3(0, 0, 0.25), Vector3(0, 0, 1.0), 0.05, 6)
		k.paint([D.WOOD3, X.RED][i % 2], 0.25).push(Vector3(0, 0, 1.75), Vector3(0, 0, 34)).rbox(Vector3(0.66, 0.05, 1.75), 0.02, 1).pop()
		k.pop()
	X.star(k, Vector3(0, 0.75, 0), 0.52)


# --- Nussknackerturm --------------------------------------------------------------------------------------------------------

static func _nutcracker(o: Dictionary) -> void:
	var k := _new(o, "nutcracker_base")
	D.queue(k, 5, 5, M.CORAL, M.SUN)
	floor_(k, 5, 5)
	k.push(Vector3(0, 0.08, -1.0))
	k.paint(X.GREEN, 0.3).lathe([Vector2(2.0, 0), Vector2(1.85, 0.30), Vector2(1.45, 0.42), Vector2(0, 0.42)], 28).pop()
	k.push(Vector3(0, 0.08, -1.0))
	for g: float in [-1.0, 1.0]:                       # Stiefel und Hosen
		k.paint(X.INK, 0.6).push(Vector3(g * 0.52, 0.40, 0)).lathe([Vector2(0.50, 0), Vector2(0.50, 0.50), Vector2(0.44, 1.15), Vector2(0, 1.15)], 18).pop()
		k.paint(X.INK, 0.6).push(Vector3(g * 0.52, 0.60, 0.42)).sph(Vector3(0.42, 0.24, 0.42), 14, 8).pop()
		k.paint(X.ICING, 0.25).push(Vector3(g * 0.52, 1.50, 0)).cyl(0.44, 0.95, 0.04, 18).pop()
	var coat := X.RED                                  # langer Uniformrock mit goldenen Tressen
	k.paint(coat, 0.35).push(Vector3(0, 2.25, 0)).lathe([Vector2(1.18, 0), Vector2(1.10, 0.30), Vector2(1.02, 1.2), Vector2(1.10, 2.6), Vector2(1.16, 3.6), Vector2(1.02, 4.1), Vector2(0.60, 4.3), Vector2(0, 4.3)], 28).pop()
	k.paint(X.GOLD, 0.8).push(Vector3(0, 2.32, 0)).torus(1.16, 0.075, 30, 7).pop()
	k.paint(X.INK, 0.5).push(Vector3(0, 3.40, 0)).torus(1.03, 0.12, 30, 7).pop()
	k.paint(X.GOLD, 0.8).push(Vector3(0, 3.40, 1.08)).rbox(Vector3(0.50, 0.40, 0.12), 0.05, 1).pop()
	k.paint(X.ICING, 0.3).push(Vector3(0, 5.05, 1.02)).rbox(Vector3(0.70, 1.9, 0.16), 0.06, 2).pop()
	for i in 4:
		var y := 4.35 + i * 0.45
		k.paint(X.GOLD, 0.8).rod(Vector3(-0.42, y, 1.10), Vector3(0.42, y, 1.10), 0.045, 6)
		for g: float in [-1.0, 1.0]:
			k.push(Vector3(g * 0.44, y, 1.09)).ball(0.10, 9).pop()
	for g: float in [-1.0, 1.0]:                       # Epauletten
		k.paint(X.GOLD, 0.8).push(Vector3(g * 1.02, 6.30, 0)).sph(Vector3(0.46, 0.18, 0.46), 16, 7).pop()
		for i in 7:
			var a := deg_to_rad(-90.0 + i * 30.0) * g
			k.push(Vector3(g * 1.02 + cos(a) * 0.40 * g, 6.14, sin(a) * 0.40)).cyl(0.045, 0.20, 0.02, 6).pop()
	k.pop()
	X.gift(k, Vector3(-3.7, 0.1, 1.3), Vector3(1.0, 0.9, 1.0), X.GREEN, X.GOLD, 16.0)
	X.cracker(k, Vector3(3.8, 0.1, 1.2), 0.62, X.GREEN, -10.0)
	k = _new(o, "nutcracker_car")                      # Ring aus Lebkuchen, darauf die Sitze
	k.paint(D.WOOD, 0.2).push(Vector3(0, -0.10, 0)).torus(1.62, 0.17, 40, 9).pop()
	k.paint(X.ICING, 0.4).push(Vector3(0, 0.02, 0)).torus(1.60, 0.12, 40, 7).pop()
	k.paint(X.GOLD, 0.7).push(Vector3(0, 0.10, 0)).torus(1.34, 0.06, 36, 6).pop()
	for i in 10:
		var a := TAU * (i + 0.5) / 10.0
		k.push(Vector3(sin(a) * 1.74, 0.0, cos(a) * 1.74), Vector3(0, rad_to_deg(a), 0))
		k.paint(X.COATS[i % 5], 0.3).push(Vector3(0, 0.02, 0)).rbox(Vector3(0.66, 0.16, 0.46), 0.06, 2).pop()
		k.push(Vector3(0, 0.40, -0.25), Vector3(-6, 0, 0)).rbox(Vector3(0.66, 0.74, 0.13), 0.06, 2).pop()
		k.paint(X.ICING, 0.3).push(Vector3(0, 0.77, -0.28), Vector3(-6, 0, 0)).rbox(Vector3(0.70, 0.13, 0.18), 0.06, 2).pop()
		k.paint(X.GOLD, 0.7).tube([Vector3(-0.27, 0.12, 0.16), Vector3(-0.24, 0.42, 0.26), Vector3(0.24, 0.42, 0.26), Vector3(0.27, 0.12, 0.16)], 0.026, 6)
		k.pop()
		var b := TAU * i / 10.0
		X.bauble(k, Vector3(sin(b) * 1.76, -0.44, cos(b) * 1.76), 0.18, X.COATS[(i + 2) % 5], 11)
	k = _new(o, "nutcracker_head")
	k.push(Vector3(0, 0.45, 0), Vector3.ZERO, Vector3.ONE * 2.1)
	X.cracker_head(k, Vector3.ZERO, 0.0, X.BLUE, false)
	k.pop()
	X.elf(k, Vector3(0, 1.10, 0), 0.95, X.GREEN, 2)      # unterm Hut wohnt ein Wichtel
	k = _new(o, "nutcracker_hat")
	k.push(Vector3(0, 0.45, 0), Vector3.ZERO, Vector3.ONE * 2.1)
	X.cracker_hat(k, Vector3.ZERO, X.BLUE)
	k.pop()


# --- Glockenschaukel --------------------------------------------------------------------------------------------------------

static func _bellswing(o: Dictionary) -> void:
	var k := _new(o, "bellswing_base")
	D.queue(k, 5, 4, M.CORAL, M.SUN)
	floor_(k, 5, 4)
	for z: float in [-3.0, 1.0]:                        # Tor aus Riesen-Zuckerstangen
		for g: float in [-1.0, 1.0]:
			X.striped(k, [Vector3(g * 3.9, 0.05, z), Vector3(g * 3.2, 2.2, z * 0.85 - 0.15), Vector3(g * 2.3, 4.3, z * 0.6 - 0.4), Vector3(g * 1.0, 5.9, z * 0.3 - 0.7), Vector3(0, 6.20, -1.0)], 0.22, X.RED if g < 0.0 else X.GREEN, X.ICING, 15, 11)
			X.gumdrop(k, Vector3(g * 3.9, 0.08, z), 0.42, X.GOLD)
	for g: float in [-1.0, 1.0]:                        # große Schleife ganz oben
		k.paint(X.RED, 0.4)
		K.hose(k, [Vector3(0, 6.45, -0.75), Vector3(g * 0.9, 7.15, -0.75), Vector3(g * 1.5, 6.75, -0.75), Vector3(g * 1.0, 6.25, -0.75), Vector3(0, 6.42, -0.75)], 0.20, 10, 3)
		K.hose(k, [Vector3(g * 0.1, 6.35, -0.72), Vector3(g * 0.55, 5.75, -0.55), Vector3(g * 0.65, 5.15, -0.45)], [0.16, 0.18, 0.05], 8)
	X.ell(k, Vector3(0, 6.45, -0.72), Vector3(0.34, 0.30, 0.30), X.RED.lightened(0.1), Vector3.ZERO, 14, 0.4)
	D.garland(k, Vector3(-3.3, 2.4, 0.85), Vector3(3.3, 2.4, 0.85), 0.9, 0.13)
	D.bulbs(k, Vector3(-3.3, 2.1, 0.9), Vector3(3.3, 2.1, 0.9), 1.0, 18)
	k = _new(o, "bellswing_ship")                       # die Glocke schwingt, unten hängt der Schlittenkorb
	k.paint(X.GOLD, 0.7).rod(Vector3(0, 0, 0), Vector3(0, -0.6, 0), 0.12, 9)
	k.push(Vector3(0, -3.25, 0))
	k.paint(X.GOLD, 0.85).lathe([Vector2(1.55, 0), Vector2(1.60, 0.14), Vector2(1.30, 0.42), Vector2(1.08, 1.1), Vector2(0.92, 1.9), Vector2(0.62, 2.45), Vector2(0.24, 2.70), Vector2(0, 2.72)], 34)
	k.paint(Color("c98a2a"), 0.4).push(Vector3(0, 0.02, 0)).cyl(1.48, 0.03, 0.0, 30).pop()
	k.paint(X.RED, 0.4).push(Vector3(0, 0.50, 0)).torus(1.26, 0.075, 34, 7).pop()
	for i in range(1, 6):
		var a := TAU * i / 6.0
		X.star(k, Vector3(sin(a) * 1.10, 1.12, cos(a) * 1.10), 0.26, Vector3(-14, rad_to_deg(a), 0), X.ICING, 0.25)
	X._eyes(k, Vector3(0.32, 1.66, 0.96), 0.13)            # sie hat ein freundliches Gesicht
	M.smile(k, Vector3(0, 1.36, 1.02), 0.22, 0.030, 0.04)
	k.pop()
	for g: float in [-1.0, 1.0]:
		k.paint(X.GOLD, 0.7)
		K.hose(k, [Vector3(g * 1.2, -3.15, 0), Vector3(g * 1.6, -3.8, 0), Vector3(g * 1.95, -4.45, 0)], [0.08, 0.07, 0.07], 7)
		K.hose(k, [Vector3(g * 0.12, -3.20, 0), Vector3(g * 0.08, -3.9, 0), Vector3(g * 0.05, -4.5, 0)], [0.09, 0.07, 0.07], 7)
	k.paint(X.RED, 0.5).push(Vector3(0, -5.42, 0), Vector3.ZERO, Vector3(2.2, 1, 0.92)).lathe([Vector2(0, 0), Vector2(0.62, 0.02), Vector2(0.90, 0.24), Vector2(1.0, 0.70), Vector2(0.96, 0.95), Vector2(0.88, 0.95), Vector2(0.84, 0.62), Vector2(0, 0.42)], 34).pop()
	for i in 22:                                          # Zuckergussrand
		var a := TAU * i / 22.0
		X.ell(k, Vector3(sin(a) * 2.10, -4.48 - 0.05 * (i % 2), cos(a) * 0.88), Vector3(0.24, 0.11 + 0.06 * (i % 2), 0.13), X.ICING, Vector3(0, rad_to_deg(a), 0), 8, 0.3)
	for g: float in [-1.0, 1.0]:                          # goldene Kufen
		k.paint(X.GOLD, 0.8)
		K.hose(k, [Vector3(-2.3, -5.10, g * 0.45), Vector3(-1.9, -5.55, g * 0.45), Vector3(0, -5.62, g * 0.45), Vector3(1.9, -5.55, g * 0.45), Vector3(2.5, -5.10, g * 0.45), Vector3(2.35, -4.80, g * 0.45)], 0.065, 8)
		for x: float in [0.50, 1.42]:
			k.push(Vector3(g * x, -4.72 if x > 1.0 else -4.80, 0), Vector3(0, g * 90, 0))
			bench(k, Vector3.ZERO, 1.05, [X.GREEN, X.GOLD][int(x > 1.0)])
			k.pop()
	X.wreath(k, Vector3(0, -4.98, 0.93), 0.32)


# --- Spielzeugexpress ----------------------------------------------------------------------------------------------------------

static func _toytrain(o: Dictionary) -> void:
	var k := _new(o, "toytrain_base")
	D.queue(k, 7, 6, M.CORAL, M.SUN)
	floor_(k, 7, 6)
	var c := Vector3(-0.3, 0.05, -1.2)
	var back := RidePath.lay(o, "toytrain", k, func(k: MeshKit, r: RidePath) -> void:
		r.rails(k, 0.30, X.RED, D.WOOD, 0.85), func(k: MeshKit, r: RidePath) -> void:
		props(k, r, 2.3, func(p: Vector3) -> bool: return not r.open and absf(p.x - c.x) < 3.0 and absf(p.z - c.z) < 1.9 and p.y < 3.2), 5.95)
	k.push(c)                                               # Tunnel durch ein Riesenpaket, darauf und daneben der Geschenkeberg
	var lo := Vector3(2.5, 0, 1.65)
	for g: float in [-1.0, 1.0]:
		k.paint(X.RED, 0.35).push(Vector3(0, 1.75, g * lo.z)).rbox(Vector3(lo.x * 2.0, 3.5, 0.16), 0.05, 1).pop()       # lange Seiten
		k.paint(X.GOLD, 0.6).push(Vector3(0, 1.75, g * (lo.z + 0.09))).rbox(Vector3(0.62, 3.52, 0.03), 0.01, 1).pop()
		k.paint(X.RED, 0.35)                                 # Stirnseiten mit rundem Tor
		var arch := PackedVector2Array([Vector2(-1.65, 0), Vector2(-1.12, 0), Vector2(-1.12, 2.35)])
		for i in 11:
			var a := PI - PI * i / 10.0
			arch.push_back(Vector2(cos(a) * 1.12, 2.35 + sin(a) * 0.72))
		arch.append_array([Vector2(1.12, 0), Vector2(1.65, 0), Vector2(1.65, 3.5), Vector2(-1.65, 3.5)])
		k.push(Vector3(g * lo.x, 0, 0), Vector3(0, 90, 0)).prism(arch, 0.16).pop()
		k.paint(X.ICING, 0.35)
		var rim := []
		for i in 15:
			var a := PI - PI * i / 14.0
			rim.push_back(Vector3(g * (lo.x + 0.10), 2.35 + sin(a) * 0.74, cos(a) * 1.15))
		k.tube([Vector3(g * (lo.x + 0.10), 0.05, -1.15)] + rim + [Vector3(g * (lo.x + 0.10), 0.05, 1.15)], 0.10, 7)
	k.paint(X.RED, 0.35).push(Vector3(0, 3.62, 0)).rbox(Vector3(5.4, 0.42, 3.75), 0.08, 1).pop()
	k.paint(X.GOLD, 0.6).push(Vector3(0, 3.63, 0)).rbox(Vector3(0.64, 0.45, 3.79), 0.02, 1).rbox(Vector3(5.44, 0.45, 0.64), 0.02, 1).pop()
	X.gift(k, Vector3(-1.15, 3.83, -0.55), Vector3(1.8, 1.35, 1.6), X.GREEN, X.GOLD, 10.0)
	X.gift(k, Vector3(1.05, 3.83, -0.40), Vector3(1.4, 1.0, 1.4), X.BLUE, X.ICING, -16.0)
	X.gift(k, Vector3(0.15, 3.83, 0.95), Vector3(0.95, 0.72, 0.9), X.GOLD, X.RED, 24.0)
	X.ginger(k, Vector3(1.75, 3.83, 0.85), 1.05, 1, 14.0)
	X.cracker(k, Vector3(-1.95, 3.83, 0.75), 0.60, X.RED, 12.0)
	k.pop()
	for i in 6:                                              # im Tunnel hängen Lichter
		k.paint(X.COATS[i % 5].lightened(0.15), 0.5, 1.3).push(c + Vector3(-1.9 + i * 0.76, 3.18, 0.62 * (1 if i % 2 else -1))).ball(0.13, 9).pop()
	X.block(k, Vector3(5.2, 0.08, -4.6), 0.95, X.GOLD, Vector3(0, 16, 0))
	X.block(k, Vector3(4.2, 0.08, -4.8), 0.80, X.GREEN, Vector3(0, -12, 0))
	X.block(k, Vector3(4.8, 1.05, -4.7), 0.75, X.RED, Vector3(0, 40, 0))
	X.tree(k, Vector3(-4.9, 0.08, -4.6), 3.0, 2, 1.0)
	X.tree(k, Vector3(2.7, 0.08, -3.9), 2.2, 1, 2.0)
	k = _new(o, "toytrain_car0")                             # Lok aus Bauklötzen, der Weihnachtsmann fährt
	k.paint(X.GREEN, 0.4).push(Vector3(0, 0.12, 0)).rbox(Vector3(0.74, 0.18, 1.55), 0.06, 1).pop()
	k.paint(X.RED, 0.5).push(Vector3(0, 0.55, -0.30), Vector3(90, 0, 0)).cyl(0.36, 0.95, 0.06, 20).pop()
	k.paint(X.GOLD, 0.8)
	for z: float in [-0.18, 0.18, 0.52]:
		k.push(Vector3(0, 0.55, z), Vector3(90, 0, 0)).torus(0.365, 0.032, 22, 6).pop()
	X.star(k, Vector3(0, 0.55, 0.70), 0.27)
	X.striped(k, [Vector3(0, 0.84, 0.32), Vector3(0, 1.08, 0.32), Vector3(0, 1.32, 0.32)], 0.105, X.RED, X.ICING, 5, 11)
	k.paint(X.GOLD, 0.8).push(Vector3(0, 1.30, 0.32)).lathe([Vector2(0.11, 0), Vector2(0.20, 0.12), Vector2(0.16, 0.14), Vector2(0, 0.06)], 13).pop()
	for g: float in [-1.0, 1.0]:                             # Zuckerräder
		for z: float in [-0.5, 0.0, 0.5]:
			X.pepper(k, Vector3(g * 0.41, 0.16, z), 0.20, [X.RED, X.GREEN][int(z == 0.0)], Vector3(0, 0, -g * 90), 0.05)
	X.santa(k, Vector3(0, 0.22, -0.52), 0.52, 1, 0.0, false, false)
	for i in 3:                                              # Wagen: Spielzeugkisten
		var q: Color = [X.GREEN, X.BLUE, X.GOLD][i]
		k = _new(o, "toytrain_car%d" % (i + 1))
		k.paint(D.WOOD2, 0.4).push(Vector3(0, 0.12, 0)).rbox(Vector3(0.74, 0.18, 1.35), 0.06, 1).pop()
		for g: float in [-1.0, 1.0]:
			k.paint(q, 0.45).push(Vector3(g * 0.50, 0.46, 0)).rbox(Vector3(0.10, 0.52, 1.36), 0.04, 1).pop()
			k.paint(X.ICING, 0.4).push(Vector3(g * 0.50, 0.73, 0)).rbox(Vector3(0.15, 0.07, 1.42), 0.03, 1).pop()
			X.star(k, Vector3(g * 0.555, 0.46, 0.0), 0.18, Vector3(0, g * 90, 0), X.ICING if q != X.ICING else X.RED, 0.2)
			k.paint(q, 0.45).push(Vector3(0, 0.40, g * 0.64)).rbox(Vector3(1.04, 0.40, 0.09), 0.03, 1).pop()
			for z: float in [-0.42, 0.42]:
				X.pepper(k, Vector3(g * 0.41, 0.16, z), 0.20, [X.RED, X.GREEN][int(z > 0.0)], Vector3(0, 0, -g * 90), 0.05)
		bench(k, Vector3(0, 0.62, -0.16), 0.86, X.ICING.lerp(X.RED, 0.75))
		match i:
			0: X.block(k, Vector3(0.0, 0.62, 0.62), 0.30, X.RED, Vector3(0, 20, 0))
			1: X.gift(k, Vector3(0, 0.60, 0.62), Vector3(0.36, 0.28, 0.30), X.RED, X.GOLD, 12.0)
			2: X.ginger(k, Vector3(0, 0.60, 0.62), 0.42, 2)


# --- Kakaofahrt ------------------------------------------------------------------------------------------------------------------

static func _cocoaride(o: Dictionary) -> void:
	var k := _new(o, "cocoaride_base")
	D.queue(k, 7, 6, M.CORAL, M.SUN)
	floor_(k, 7, 6)
	var back := RidePath.lay(o, "cocoaride", k, func(k: MeshKit, r: RidePath) -> void:
		k.paint(D.WOOD, 0.1)                                      # Rinne aus Lebkuchen, darin warmer Kakao
		r.ribbon(k, [Vector2(-0.98, -0.42), Vector2(-0.98, 0.20), Vector2(-0.76, 0.20), Vector2(-0.72, -0.16)])
		r.ribbon(k, [Vector2(0.72, -0.16), Vector2(0.76, 0.20), Vector2(0.98, 0.20), Vector2(0.98, -0.42), Vector2(-0.98, -0.42)])
		var first := k.v.size()
		k.paint(X.COCOA, 0.85, 0.10)
		r.ribbon(k, [Vector2(-0.74, -0.02), Vector2(0.74, -0.02)])
		for i in range(first, k.v.size()):
			var p := k.v[i]
			k.n[i] = Vector3.UP
			var q := W.ns(p.x * 1.6 + 3.0, p.z * 1.6 + p.y)
			k.c[i] = Color("a86f48").lerp(Color("a86f48").lerp(Color("e8c4a0"), smoothstep(0.55, 0.85, q)).lerp(Color("8a5636"), smoothstep(0.42, 0.15, q)), r.calm(p))
		for j in r.marks(0.62):                             # Zuckergussnasen auf dem Rand
			var t := r.at(j * 0.62)
			for g: float in [-1.0, 1.0]:
				var d := Vector3(t.basis.x.x, 0, t.basis.x.z).normalized() * g
				X.ell(k, t.origin + d * 0.90 + Vector3(0, 0.19 - 0.04 * (j % 2), 0), Vector3(0.20, 0.09 + 0.05 * (j % 2), 0.36), X.ICING, Vector3(0, rad_to_deg(atan2(d.x, d.z)) + 90.0, 0), 7, 0.3), func(k: MeshKit, r: RidePath) -> void:
		for j in r.marks(2.2):
			var p := r.pos(j * 2.2)
			if p.y < 1.0:
				continue
			var t := r.at(j * 2.2)
			for g: float in [-1.0, 1.0]:
				var d := Vector3(t.basis.x.x, 0, t.basis.x.z).normalized() * g
				D.beam(k, Vector3(p.x, 0.05, p.z) + d * 0.95, p + d * 0.70 - Vector3(0, 0.40, 0), 0.10, [X.RED, X.GREEN][j % 2]), 6.2)
	k.push(MUG)                                               # Riesenbecher mit Sahnehaube
	X.mug(k, Vector3.ZERO, 1.65, X.RED, 2.9)
	X.striped(k, [Vector3(0.5, 2.4, -0.7), Vector3(0.9, 3.8, -1.0), Vector3(1.3, 5.0, -1.3)], 0.13)
	X.elf(k, Vector3(-0.55, 2.55, 0.45), 1.05, X.GREEN, 2, 8.0)
	for i in 4:
		X.ell(k, Vector3(0.2 * sin(i * 2.0), 4.4 + i * 0.5, 0.0), Vector3.ONE * (0.32 - 0.05 * i), X.ICING, Vector3.ZERO, 9, 0.1)
	k.pop()
	for e: Array in [[-4.7, -3.9, 0.62], [-5.2, -2.7, 0.45], [-4.0, -4.7, 0.42], [-4.4, -1.9, 0.36]]:       # Marshmallowberg
		X.marsh(k, Vector3(e[0], 0.08 + float(e[2]) * 0.8, e[1]), e[2], [X.ICING, X.PINK, X.MINT, X.ICING][int(absf(e[1])) % 4], Vector3(10, float(e[0]) * 40, 8))
	X.tree(k, Vector3(-5.7, 0.08, -4.6), 2.4, 2, 1.0)
	X.ginger(k, Vector3(4.3, 0.08, 1.2), 1.15, 1, -10.0)
	for i in 3:                                               # Boote: ausgehöhlte Marshmallows mit Rettungsring aus Pfefferminz
		var c: Color = [X.PINK, X.ICING, X.MINT][i]
		var c2: Color = [X.RED, X.GREEN, X.BLUE][i]
		k = _new(o, "cocoaride_boat%d" % i)
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3(0.62, 1, 1.28))
		k.paint(c, 0.12).lathe([Vector2(0, -0.14), Vector2(0.74, -0.12), Vector2(0.94, 0.06), Vector2(0.98, 0.36), Vector2(0.92, 0.56), Vector2(0.82, 0.58), Vector2(0.78, 0.26), Vector2(0, 0.16)], 28)
		k.pop()
		for z: float in [0.38, -0.38]:
			bench(k, Vector3(0, 0.46, z), 0.90, c2, false)
			k.paint(X.GOLD, 0.7).rod(Vector3(-0.44, 0.72, z + 0.32), Vector3(0.44, 0.72, z + 0.32), 0.028, 6)
		for g: float in [-1.0, 1.0]:
			X.pepper(k, Vector3(g * 0.62, 0.30, 0.0), 0.28, c2, Vector3(0, 0, -g * 90), 0.10)
		match i:                                                # Galionsfigur
			0: X.ginger(k, Vector3(0, 0.36, 1.10), 0.52, 2)
			1: X.deer_head(k, Vector3(0, 0.78, 1.16), X.FUR, X.RED, 0.62)
			2: X.elf(k, Vector3(0, 0.36, 1.08), 0.56, X.GREEN, 2)
		X.cane(k, Vector3(0, 0.34, -1.14), 1.15, 0.055, 90.0, c2)
