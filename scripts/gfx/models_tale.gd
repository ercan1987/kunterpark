class_name ModelsTale
extends RefCounted
## Figuren und Dinge der Geschichte. Die Figuren haben dieselben Körperteile wie die Gäste (crowd.gdshader),
## deshalb können sie laufen, winken, jubeln, weinen und sprechen.

const F := preload("res://scripts/gfx/models_film.gd")
const G := preload("res://scripts/gfx/models_grow.gd")

const FIGURES := ["trudel", "gerti", "uhu", "fennek", "pinguin", "faultier", "schaf", "krake", "rexi", "geist", "wicht"]
const HEAD := Vector2(5, 6)
const TORSO := Vector2(0, 6)
const LEFT := Vector2(3, 6)
const RIGHT := Vector2(4, 6)
const SHARDS := [Color("ffcf4a"), Color("58b4ee"), Color("6fc46a"), Color("f58fc0")]


static func _fig(o: Dictionary, name: String, animal := false) -> MeshKit:
	var k := MeshKit.new()
	F.body(k, animal)
	o["tale_" + name] = k
	return k


static func _e(k: MeshKit, p: Vector3, r: Vector3, c: Color, rot := Vector3.ZERO, seg := 10) -> void:
	k.paint(c, 0.2).push(p, rot).sph(r, seg, maxi(5, seg * 2 / 3)).pop()


static func add(o: Dictionary) -> void:
	_trudel(o)
	_gerti(o)
	_uhu(o)
	_fennek(o)
	_pinguin(o)
	_faultier(o)
	_schaf(o)
	_krake(o)
	_rexi(o)
	_geist(o)
	_wicht(o)
	_things(o)
	_tower(o)


## Rock über den Beinen, hängt am Rumpf.
static func _skirt(k: MeshKit, c: Color, hem: Color, low: float, wide: float) -> void:
	k.part = TORSO
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.92))
	k.paint(c, 0.2).lathe([Vector2(wide * 0.98, low), Vector2(wide, low + 0.03), Vector2(wide * 0.86, low + 0.14), Vector2(0.222, 0.44), Vector2(0.2, 0.5)], 16)
	k.paint(hem, 0.2).push(Vector3(0, low + 0.015, 0)).torus(wide * 0.99, 0.017, 18, 5).pop()
	k.pop()


static func _trudel(o: Dictionary) -> void:
	var k := _fig(o, "trudel")
	var hair := Color("e4dcea")
	_skirt(k, Color("7f5f92"), Color("f3c763"), 0.1, 0.275)
	# Schürze mit Tasche
	k.paint(F.CREAM, 0.2)
	k.push(Vector3(0, 0.3, 0.205), Vector3(-14, 0, 0)).rbox(Vector3(0.27, 0.32, 0.03), 0.014, 1).pop()
	k.push(Vector3(0, 0.53, 0.168), Vector3(9, 0, 0)).rbox(Vector3(0.17, 0.15, 0.025), 0.012, 1).pop()
	k.paint(F.ROSE, 0.2).push(Vector3(0, 0.3, 0.232), Vector3(-14, 0, 0)).rbox(Vector3(0.13, 0.09, 0.018), 0.008, 1).pop()
	k.paint(F.BERRY, 0.3).push(Vector3(0, 0.625, 0.135)).torus(0.045, 0.018, 10, 5).pop()
	for s: float in [-1.0, 1.0]:
		_e(k, Vector3(s * 0.06, 0.625, 0.14), Vector3(0.05, 0.034, 0.018), F.BERRY, Vector3(0, 0, s * 14), 8)
	# weiches, helles Haar mit Dutt
	k.part = HEAD
	_e(k, Vector3(0, 0.89, -0.045), Vector3(0.272, 0.215, 0.225), hair, Vector3.ZERO, 14)
	for i in 7:
		var u := (i - 3) / 3.0
		_e(k, Vector3(u * 0.2, 1.035 - absf(u) * 0.085, 0.115 - absf(u) * 0.05), Vector3(0.062, 0.056, 0.062), hair, Vector3.ZERO, 8)
	for s: float in [-1.0, 1.0]:
		_e(k, Vector3(s * 0.25, 0.86, 0.02), Vector3(0.05, 0.09, 0.07), hair, Vector3.ZERO, 8)
		_e(k, Vector3(s * 0.262, 0.755, 0.02), Vector3(0.022, 0.03, 0.022), F.HONEY, Vector3.ZERO, 6)
	_e(k, Vector3(0, 1.15, -0.06), Vector3(0.13, 0.115, 0.125), hair, Vector3.ZERO, 12)
	k.paint(F.ROSE, 0.2).push(Vector3(0, 1.075, -0.055)).torus(0.085, 0.024, 14, 5).pop()
	k.paint(F.TIMBER, 0.3).rod(Vector3(-0.17, 1.24, -0.06), Vector3(0.17, 1.09, -0.06), 0.011, 5)
	_e(k, Vector3(-0.18, 1.245, -0.06), Vector3.ONE * 0.025, F.BERRY, Vector3.ZERO, 7)
	# runde Brille
	k.paint(Color("a8743c"), 0.5)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.093, 0.848, 0.222), Vector3(90 - 4, 0, -s * 14)).torus(0.077, 0.0095, 18, 5).pop()
		k.rod(Vector3(s * 0.168, 0.856, 0.205), Vector3(s * 0.248, 0.862, 0.03), 0.008, 4)
	k.rod(Vector3(-0.02, 0.853, 0.236), Vector3(0.02, 0.853, 0.236), 0.009, 4)
	_brows(k, Color("b9adc4"))


static func _brows(k: MeshKit, c: Color, lift := 0.0) -> void:
	k.part = HEAD
	k.paint(c, 0.2)
	for s: float in [-1.0, 1.0]:
		k.tube([Vector3(s * 0.050, 0.952 + lift, 0.2), Vector3(s * 0.098, 0.966 + lift * 1.6, 0.19), Vector3(s * 0.148, 0.936 + lift, 0.17)], [0.010, 0.014, 0.007], 5, false)


static func _gerti(o: Dictionary) -> void:
	var k := _fig(o, "gerti")
	var hair := Color("f3b7a2")
	var gown := Color("d86f9c")
	_skirt(k, gown, Color("f7d77f"), 0.03, 0.335)
	k.part = TORSO
	# funkelnde Steinchen auf dem Kleid
	for i in 22:
		var a := i * 2.399
		var y := 0.1 + (i % 7) * 0.052
		var r := lerpf(0.325, 0.232, (y - 0.03) / 0.4)
		k.paint(Color("ffe9a8"), 0.7, 0.35).push(Vector3(cos(a) * r, y, sin(a) * r * 0.92)).ball(0.0125, 5).pop()
	k.paint(Color("f7d77f"), 0.6).push(Vector3(0, 0.475, 0), Vector3.ZERO, Vector3(1, 1, 0.86)).torus(0.203, 0.02, 18, 5).pop()
	# weißer Pelzkragen
	for i in 13:
		var a := TAU * i / 13.0
		_e(k, Vector3(cos(a) * 0.165, 0.625 + sin(a) * -0.012, sin(a) * 0.15), Vector3(0.062, 0.052, 0.058), Color("fff8f0"), Vector3.ZERO, 7)
	k.paint(Color("8fd0e8"), 0.7, 0.3).push(Vector3(0, 0.585, 0.205)).sph(Vector3(0.034, 0.042, 0.018), 9, 6).pop()
	# lange Handschuhe
	for s: float in [-1.0, 1.0]:
		k.part = LEFT if s < 0.0 else RIGHT
		k.paint(Color("fff3f6"), 0.3).tube([Vector3(s * 0.232, 0.483, 0), Vector3(s * 0.278, 0.38, 0.012)], [0.056, 0.05], 7, false)
		_e(k, Vector3(s * 0.289, 0.344, 0.018), Vector3(0.056, 0.066, 0.056), Color("fff3f6"), Vector3.ZERO, 8)
	# Turmfrisur mit Krönchen
	k.part = HEAD
	_e(k, Vector3(0, 0.885, -0.05), Vector3(0.272, 0.21, 0.222), hair, Vector3.ZERO, 14)
	for i in 4:
		var y := 1.05 + i * 0.105
		_e(k, Vector3(0, y, -0.06 - i * 0.012), Vector3(0.21 - i * 0.03, 0.088, 0.2 - i * 0.03), hair if i % 2 == 0 else hair.lightened(0.12), Vector3(0, 0, 5 if i % 2 == 0 else -5), 13)
	_e(k, Vector3(0.02, 1.47, -0.1), Vector3(0.075, 0.07, 0.075), hair, Vector3.ZERO, 9)
	for s: float in [-1.0, 1.0]:
		k.paint(hair, 0.2).tube([Vector3(s * 0.225, 0.95, 0.05), Vector3(s * 0.285, 0.85, 0.06), Vector3(s * 0.255, 0.75, 0.08), Vector3(s * 0.29, 0.69, 0.07)], [0.05, 0.05, 0.036, 0.014], 7)
		_e(k, Vector3(s * 0.252, 0.742, 0.0), Vector3(0.026, 0.042, 0.026), Color("8fd0e8"), Vector3.ZERO, 7)
	k.paint(Color("f3c352"), 0.7, 0.12)
	k.push(Vector3(0, 1.035, 0.03), Vector3(12, 0, 0)).torus(0.205, 0.016, 22, 5).pop()
	for i in 5:
		var u := (i - 2) / 2.0
		var h := 0.13 - absf(u) * 0.045
		var a := u * 0.85
		k.push(Vector3(sin(a) * 0.205, 1.02, 0.03 + cos(a) * 0.205), Vector3(-8, rad_to_deg(a), 0)).lathe([Vector2(0.03, 0), Vector2(0.0, h)], 6).pop()
		k.paint(SHARDS[(i + 3) % 4] if i != 2 else Color("ff8fb6"), 0.7, 0.4).push(Vector3(sin(a) * 0.212, 1.03 + h, 0.03 + cos(a) * 0.195)).ball(0.02, 6).pop()
		k.paint(Color("f3c352"), 0.7, 0.12)
	_brows(k, Color("b5694f"), 0.012)
	_e(k, Vector3(0.128, 0.735, 0.196), Vector3.ONE * 0.0085, Color("5a3a3a"), Vector3.ZERO, 5)
	k.paint(Color("d86f9c"), 0.3)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.092, 0.905, 0.196), Vector3(-18, s * 14, 0)).sph(Vector3(0.056, 0.018, 0.02), 8, 4).pop()


static func _uhu(o: Dictionary) -> void:
	var k := _fig(o, "uhu", true)
	var c := Color("a5764e")
	k.part = TORSO
	_e(k, Vector3(0, 0.47, 0.055), Vector3(0.165, 0.2, 0.14), Color("f0dcb8"), Vector3.ZERO, 13)
	for r in 3:
		for i in 4 - r % 2:
			var x := (i - (3 - r % 2) * 0.5) * 0.075
			_e(k, Vector3(x, 0.56 - r * 0.075, 0.19 - absf(x) * 0.25 - r * 0.002), Vector3(0.026, 0.03, 0.012), Color("c99a66"), Vector3.ZERO, 6)
	k.paint(Color("d8574f"), 0.3).push(Vector3(0, 0.632, 0.14)).ball(0.024, 7).pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.052, 0.632, 0.135), Vector3(0, 0, s * 90)).lathe([Vector2(0.045, 0), Vector2(0.012, 0.055)], 7).pop()
	for s: float in [-1.0, 1.0]:          # Flügel über den Armen
		k.part = LEFT if s < 0.0 else RIGHT
		k.paint(c.darkened(0.16), 0.2)
		k.push(Vector3(s * 0.235, 0.45, -0.015), Vector3(0, 0, s * 20)).sph(Vector3(0.075, 0.18, 0.12), 10, 7).pop()
		for i in 3:
			_e(k, Vector3(s * (0.262 + i * 0.012), 0.315 + absf(i - 1) * 0.02, -0.06 + i * 0.05), Vector3(0.032, 0.065, 0.03), c.darkened(0.26), Vector3(0, 0, s * 20), 7)
	k.part = HEAD
	for s: float in [-1.0, 1.0]:          # Gesichtsscheiben, Ohrbüschel und Brille
		_e(k, Vector3(s * 0.095, 0.85, 0.135), Vector3(0.115, 0.12, 0.06), Color("f3e2c2"), Vector3(0, s * 14, 0), 12)
		k.paint(c.darkened(0.12), 0.2).push(Vector3(s * 0.15, 1.0, 0.0), Vector3(-8, 0, -s * 24)).lathe([Vector2(0.075, 0), Vector2(0.045, 0.11), Vector2(0, 0.22)], 8).pop()
		k.paint(Color("e3ad3f"), 0.6).push(Vector3(s * 0.094, 0.85, 0.222), Vector3(86, 0, -s * 13)).torus(0.088, 0.0125, 20, 5).pop()
	k.rod(Vector3(-0.014, 0.862, 0.24), Vector3(0.014, 0.862, 0.24), 0.011, 4)
	k.paint(Color("ef9a45"), 0.4).push(Vector3(0, 0.805, 0.2), Vector3(112, 0, 0)).lathe([Vector2(0.036, 0), Vector2(0.026, 0.05), Vector2(0, 0.1)], 8).pop()
	# Doktorhut
	k.paint(Color("4a3f63"), 0.2)
	k.push(Vector3(0, 0.985, -0.01)).lathe([Vector2(0.185, 0), Vector2(0.18, 0.1), Vector2(0, 0.1)], 14).pop()
	k.push(Vector3(0, 1.1, -0.01), Vector3(-5, 40, 3)).rbox(Vector3(0.4, 0.025, 0.4), 0.01, 1).pop()
	k.paint(Color("e3ad3f"), 0.3).tube([Vector3(0, 1.118, 0), Vector3(0.17, 1.11, 0.12), Vector3(0.21, 1.02, 0.15), Vector3(0.212, 0.95, 0.152)], 0.011, 5)
	_e(k, Vector3(0.212, 0.935, 0.152), Vector3(0.022, 0.034, 0.022), Color("e3ad3f"), Vector3.ZERO, 7)


static func _muzzle(k: MeshKit, c: Color, nose: Color, y := 0.768, z := 0.17) -> void:
	k.part = HEAD
	_e(k, Vector3(0, y - 0.012, z), Vector3(0.105, 0.072, 0.075), c, Vector3.ZERO, 12)
	_e(k, Vector3(0, y + 0.035, z + 0.076), Vector3(0.03, 0.022, 0.018), nose, Vector3.ZERO, 8)


static func _tail(k: MeshKit, pts: Array, radii: Array, c: Color) -> void:
	k.part = TORSO
	k.paint(c, 0.2).tube(pts, radii, 9)


static func _fennek(o: Dictionary) -> void:
	var k := _fig(o, "fennek", true)
	var c := Color("eeb877")
	var pale := Color("fff1dc")
	k.part = TORSO
	_e(k, Vector3(0, 0.47, 0.06), Vector3(0.14, 0.17, 0.125), pale, Vector3.ZERO, 12)
	_tail(k, [Vector3(0, 0.38, -0.14), Vector3(0.1, 0.36, -0.3), Vector3(0.2, 0.5, -0.38), Vector3(0.22, 0.68, -0.34)], [0.05, 0.095, 0.105, 0.05], c)
	_e(k, Vector3(0.22, 0.7, -0.335), Vector3(0.06, 0.09, 0.06), pale, Vector3(12, 0, -8), 9)
	# blaues Halstuch
	k.paint(Color("5b9fc4"), 0.2).push(Vector3(0, 0.632, 0.01), Vector3(6, 0, 0)).torus(0.125, 0.036, 16, 6).pop()
	k.push(Vector3(0, 0.6, 0.15), Vector3(188, 0, 0)).lathe([Vector2(0.075, 0), Vector2(0, 0.14)], 8).pop()
	k.part = HEAD
	for s: float in [-1.0, 1.0]:          # riesige Ohren
		k.push(Vector3(s * 0.17, 0.97, -0.02), Vector3(-6, s * 12, -s * 30))
		k.paint(c, 0.2).push(Vector3(0, 0.19, 0)).sph(Vector3(0.115, 0.255, 0.05), 12, 9).pop()
		k.paint(Color("f3b7a2"), 0.2).push(Vector3(0, 0.18, 0.028)).sph(Vector3(0.076, 0.2, 0.035), 11, 8).pop()
		k.pop()
		_e(k, Vector3(s * 0.16, 0.775, 0.12), Vector3(0.075, 0.068, 0.075), pale, Vector3.ZERO, 9)
	_muzzle(k, pale, Color("4a3436"))
	_brows(k, Color("c98a4a"))


static func _pinguin(o: Dictionary) -> void:
	var k := _fig(o, "pinguin", true)
	k.part = TORSO
	_e(k, Vector3(0, 0.465, 0.052), Vector3(0.158, 0.2, 0.14), Color("fffaf2"), Vector3.ZERO, 13)
	for s: float in [-1.0, 1.0]:
		k.part = LEFT if s < 0.0 else RIGHT
		k.paint(Color("3f4c70"), 0.25).push(Vector3(s * 0.235, 0.44, 0), Vector3(0, 0, s * 20)).sph(Vector3(0.042, 0.18, 0.09), 9, 7).pop()
		k.part = Vector2(1.0 if s < 0.0 else 2.0, 6)
		_e(k, Vector3(s * 0.105, 0.045, 0.065), Vector3(0.1, 0.05, 0.15), Color("f0a04b"), Vector3.ZERO, 9)
	k.part = HEAD
	for s: float in [-1.0, 1.0]:
		_e(k, Vector3(s * 0.085, 0.825, 0.112), Vector3(0.115, 0.135, 0.098), Color("fffaf2"), Vector3(0, s * 12, 0), 12)
	k.paint(Color("f0a04b"), 0.35).push(Vector3(0, 0.795, 0.2), Vector3(96, 0, 0)).lathe([Vector2(0.046, 0), Vector2(0.032, 0.055), Vector2(0, 0.105)], 9).pop()
	# rote Pudelmütze und Schal
	k.paint(Color("d8574f"), 0.2).push(Vector3(0, 0.955, -0.02), Vector3(-6, 0, 0)).lathe([Vector2(0.245, 0), Vector2(0.215, 0.09), Vector2(0.12, 0.17), Vector2(0, 0.195)], 16).pop()
	k.paint(Color("fff3e0"), 0.2).push(Vector3(0, 0.955, -0.02), Vector3(-6, 0, 0)).torus(0.236, 0.037, 18, 6).pop()
	_e(k, Vector3(0, 1.17, -0.04), Vector3.ONE * 0.062, Color("fff3e0"), Vector3.ZERO, 9)
	k.part = TORSO
	k.paint(Color("d8574f"), 0.2).push(Vector3(0, 0.635, 0.01), Vector3(6, 0, 0)).torus(0.13, 0.043, 16, 6).pop()
	k.push(Vector3(0.09, 0.53, 0.165), Vector3(-10, 0, 10)).rbox(Vector3(0.075, 0.2, 0.03), 0.014, 1).pop()
	k.paint(Color("fff3e0"), 0.2).push(Vector3(0.107, 0.445, 0.182), Vector3(-10, 0, 10)).rbox(Vector3(0.08, 0.03, 0.034), 0.01, 1).pop()


static func _faultier(o: Dictionary) -> void:
	var k := _fig(o, "faultier", true)
	var c := Color("b39878")
	var pale := Color("f3e5cb")
	k.part = TORSO
	_e(k, Vector3(0, 0.47, 0.06), Vector3(0.14, 0.175, 0.125), pale, Vector3.ZERO, 12)
	for s: float in [-1.0, 1.0]:          # lange Krallen
		k.part = LEFT if s < 0.0 else RIGHT
		_e(k, Vector3(s * 0.272, 0.41, 0.0), Vector3(0.068, 0.12, 0.068), c, Vector3(0, 0, s * 18), 9)
		for i in 3:
			k.paint(Color("5b4638"), 0.4).tube([Vector3(s * 0.288 + (i - 1) * 0.032, 0.31, 0.045), Vector3(s * 0.29 + (i - 1) * 0.034, 0.265, 0.075), Vector3(s * 0.285 + (i - 1) * 0.034, 0.235, 0.07)], [0.014, 0.012, 0.005], 5)
	k.part = HEAD
	_e(k, Vector3(0, 0.83, 0.095), Vector3(0.205, 0.17, 0.142), pale, Vector3.ZERO, 14)
	for s: float in [-1.0, 1.0]:          # müde Augenflecken
		_e(k, Vector3(s * 0.12, 0.835, 0.165), Vector3(0.095, 0.058, 0.06), Color("8a6a50"), Vector3(0, s * 24, -s * 24), 11)
		k.paint(Color("a5815f"), 0.2).push(Vector3(s * 0.092, 0.905, 0.19), Vector3(-24, s * 14, 0)).sph(Vector3(0.062, 0.036, 0.034), 9, 5).pop()
	_e(k, Vector3(0, 0.8, 0.228), Vector3(0.042, 0.03, 0.024), Color("4a3830"), Vector3.ZERO, 9)
	for i in 5:                            # Strubbelhaar mit Blatt und Blüte
		var u := (i - 2) / 2.0
		_e(k, Vector3(u * 0.15, 1.035 - absf(u) * 0.05, 0.03), Vector3(0.06, 0.065, 0.075), c.darkened(0.06), Vector3(0, 0, -u * 30), 8)
	_e(k, Vector3(0.12, 1.1, 0.0), Vector3(0.105, 0.016, 0.06), Color("6fa552"), Vector3(0, 24, 30), 9)
	for i in 5:
		var a := TAU * i / 5.0
		_e(k, Vector3(-0.13 + cos(a) * 0.036, 1.045 + sin(a) * 0.036, 0.085), Vector3(0.026, 0.026, 0.014), Color("f58fa8"), Vector3.ZERO, 6)
	_e(k, Vector3(-0.13, 1.045, 0.095), Vector3.ONE * 0.019, F.HONEY, Vector3.ZERO, 6)


static func _schaf(o: Dictionary) -> void:
	var k := _fig(o, "schaf", true)
	var wool := Color("fffaf2")
	k.part = TORSO
	for i in 26:                           # Wolle
		var a := i * 2.399
		var y := 0.36 + (i / 26.0) * 0.25
		var r := lerpf(0.2, 0.145, i / 26.0)
		_e(k, Vector3(cos(a) * r, y, sin(a) * r * 0.9), Vector3.ONE * 0.072, wool, Vector3.ZERO, 7)
	k.paint(Color("7db8dc"), 0.2).push(Vector3(0, 0.635, 0.01), Vector3(6, 0, 0)).torus(0.128, 0.026, 16, 5).pop()
	k.paint(Color("e9b34a"), 0.7).push(Vector3(0, 0.585, 0.17)).lathe([Vector2(0.05, 0), Vector2(0.036, 0.03), Vector2(0.024, 0.06), Vector2(0, 0.068)], 10).pop()
	k.part = HEAD
	for i in 20:
		var y := 1.0 - (i + 0.5) / 20.0 * 0.85
		var a := i * 2.399
		var r := sqrt(maxf(0.0, 1.0 - y * y))
		if sin(a) * r > 0.55 and y < 0.62:
			continue
		_e(k, Vector3(cos(a) * r * 0.225, 0.85 + y * 0.205, -0.03 + sin(a) * r * 0.2), Vector3.ONE * 0.085, wool, Vector3.ZERO, 7)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.27, 0.86, 0.02), Vector3(0, 0, -s * 112))
		k.paint(Color("f0d3bd"), 0.2).push(Vector3(0, 0.07, 0)).sph(Vector3(0.05, 0.1, 0.03), 9, 6).pop()
		k.paint(Color("f2a9a0"), 0.2).push(Vector3(0, 0.07, 0.018)).sph(Vector3(0.03, 0.07, 0.02), 8, 5).pop()
		k.pop()
	_muzzle(k, Color("fbe5d4"), Color("e58f94"))


## Rumpel: T-Rex-Kind mit riesigem Kopf, winzigen Ärmchen, Schwanz und einer Eierschale als Mütze
static func _rexi(o: Dictionary) -> void:
	var k := _fig(o, "rexi", true)
	var c := Color("a2d98e")
	var pale := Color("fff0c8")
	k.part = TORSO
	_e(k, Vector3(0, 0.40, 0.0), Vector3(0.215, 0.215, 0.195), c, Vector3.ZERO, 14)
	_e(k, Vector3(0, 0.41, 0.055), Vector3(0.165, 0.185, 0.155), pale, Vector3.ZERO, 13)
	_tail(k, [Vector3(0, 0.36, -0.10), Vector3(0, 0.22, -0.32), Vector3(0.03, 0.15, -0.52), Vector3(0.09, 0.19, -0.68)], [0.155, 0.115, 0.065, 0.015], c)
	for i in 4:                                # Zacken
		k.paint(Color("f3a13a"), 0.3).push([Vector3(0, 0.60, -0.15), Vector3(0, 0.47, -0.22), Vector3(0, 0.335, -0.33), Vector3(0.015, 0.235, -0.46)][i], Vector3(-50 - i * 9, 0, 0)).lathe([Vector2(0.050 - 0.006 * i, -0.02), Vector2(0, 0.10 - 0.012 * i)], 7).pop()
	k.paint(Color("e8604a"), 0.2).push(Vector3(0, 0.632, 0.01), Vector3(6, 0, 0)).torus(0.125, 0.034, 16, 6).pop()          # Halstuch
	k.push(Vector3(0, 0.6, 0.15), Vector3(188, 0, 0)).lathe([Vector2(0.075, 0), Vector2(0, 0.14)], 8).pop()
	for s: float in [-1.0, 1.0]:
		k.part = Vector2(1.0 if s < 0.0 else 2.0, 6)
		_e(k, Vector3(s * 0.115, 0.055, 0.05), Vector3(0.105, 0.06, 0.145), c, Vector3.ZERO, 10)
		for i in 3:
			_e(k, Vector3(s * 0.115 + (i - 1) * 0.055, 0.035, 0.185), Vector3(0.026, 0.026, 0.034), Color("fff6dc"), Vector3.ZERO, 6)
	k.part = HEAD
	_e(k, Vector3(0, 0.79, 0.165), Vector3(0.205, 0.105, 0.155), c.lightened(0.10), Vector3.ZERO, 14)          # breite Schnauze
	for s: float in [-1.0, 1.0]:
		_e(k, Vector3(s * 0.070, 0.855, 0.285), Vector3(0.020, 0.016, 0.014), Color("4d6b30"), Vector3.ZERO, 6)
		k.paint(Color.WHITE, 0.5).push(Vector3(s * 0.115, 0.752, 0.262), Vector3(180, 0, 0)).lathe([Vector2(0.022, 0), Vector2(0, 0.045)], 6).pop()
	for e: Array in [[-0.17, 1.02, -0.10, 0.034], [0.19, 0.98, -0.07, 0.028], [0.12, 1.10, -0.13, 0.026]]:
		_e(k, Vector3(e[0], e[1], e[2]), Vector3.ONE * float(e[3]), c.darkened(0.16), Vector3.ZERO, 7)
	k.push(Vector3(0.05, 1.075, -0.045), Vector3(-10, 0, -13), Vector3.ONE * 0.80)          # Eierschale
	DinoKit.half_egg(k, Vector3(0, 0.215, 0), 0.265, 0.235, Color("fff8e6"), Color("e8604a"), true, 7)
	k.pop()
	_brows(k, Color("5f8f3c"))


## Hui: kleines Gespenst mit welligem Saum, Zipfel auf dem Kopf und einem Schal aus Laub
static func _geist(o: Dictionary) -> void:
	var k := _fig(o, "geist", true)
	var c := Color("e8dcfb")
	k.part = TORSO
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.94))
	k.paint(c, 0.15, 0.10).lathe([Vector2(0.250, 0.10), Vector2(0.252, 0.16), Vector2(0.232, 0.30), Vector2(0.205, 0.46), Vector2(0.165, 0.60), Vector2(0, 0.64)], 20)
	k.pop()
	for i in 9:                                # welliger Saum
		var a := TAU * i / 9.0
		_e(k, Vector3(sin(a) * 0.215, 0.095 + 0.018 * (i % 2), cos(a) * 0.200), Vector3(0.088, 0.075, 0.085), c, Vector3.ZERO, 9)
	for i in 11:                               # Schal aus Herbstlaub
		var a := TAU * i / 11.0
		_e(k, Vector3(sin(a) * 0.135, 0.625 + 0.012 * (i % 2), cos(a) * 0.125 + 0.01), Vector3(0.060, 0.030, 0.044), [Color("f5872e"), Color("d8602a"), Color("ffc93c")][i % 3], Vector3(20, rad_to_deg(a), 14 * (1 if i % 2 else -1)), 7)
	k.part = HEAD
	_e(k, Vector3(0, 0.955, -0.045), Vector3(0.262, 0.215, 0.240), c, Vector3.ZERO, 16)
	k.paint(c, 0.15, 0.10).tube([Vector3(0, 1.10, -0.06), Vector3(0.02, 1.21, -0.09), Vector3(0.09, 1.27, -0.12), Vector3(0.15, 1.245, -0.12)], [0.115, 0.070, 0.036, 0.012], 9)
	for s: float in [-1.0, 1.0]:
		_e(k, Vector3(s * 0.165, 0.80, 0.175), Vector3(0.042, 0.028, 0.016), Color("ffaccb"), Vector3(0, s * 38, 0), 8)
	k.push(Vector3(-0.17, 1.10, 0.05), Vector3(0, 0, 24))      # Schleife
	for s: float in [-1.0, 1.0]:
		_e(k, Vector3(s * 0.055, 0, 0), Vector3(0.055, 0.042, 0.024), Color("f5872e"), Vector3(0, 0, s * 18), 8)
	_e(k, Vector3.ZERO, Vector3.ONE * 0.026, Color("ffc93c"), Vector3.ZERO, 7)
	k.pop()
	_brows(k, Color("9a86c4"))


## Knopf: kleiner Wichtel mit viel zu großer Zipfelmütze, spitzen Ohren und einem dicken goldenen Knopf auf dem Kittel
static func _wicht(o: Dictionary) -> void:
	var X := XmasKit
	var k := _fig(o, "wicht")
	k.part = TORSO
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.92))
	k.paint(X.GREEN, 0.2).lathe([Vector2(0.232, 0.19), Vector2(0.240, 0.25), Vector2(0.205, 0.42), Vector2(0.165, 0.58), Vector2(0, 0.62)], 20)      # Kittel
	k.paint(X.ICING, 0.1).push(Vector3(0, 0.205, 0)).torus(0.228, 0.036, 20, 6).pop()
	k.paint(X.INK, 0.4).push(Vector3(0, 0.355, 0)).torus(0.218, 0.024, 20, 5).pop()
	k.pop()
	for i in 9:                                # Zackenkragen
		var a := TAU * i / 9.0
		_e(k, Vector3(sin(a) * 0.140, 0.615, cos(a) * 0.130 + 0.005), Vector3(0.062, 0.024, 0.050), X.RED, Vector3(24, rad_to_deg(a), 0), 7)
	k.paint(X.GOLD, 0.8).push(Vector3(0, 0.475, 0.176), Vector3(78, 0, 0)).cyl(0.056, 0.024, 0.010, 16).pop()      # der Knopf
	for s: float in [-1.0, 1.0]:
		_e(k, Vector3(s * 0.017, 0.475, 0.203), Vector3(0.009, 0.009, 0.006), Color("a8741e"), Vector3.ZERO, 6)
	k.part = HEAD
	for s: float in [-1.0, 1.0]:                # spitze Ohren
		k.paint(X.SKIN, 0.2).push(Vector3(s * 0.235, 0.845, 0.0), Vector3(0, 0, -s * 66), Vector3(1, 1, 0.45)).lathe([Vector2(0.075, 0), Vector2(0.050, 0.10), Vector2(0, 0.20)], 9).pop()
		_e(k, Vector3(s * 0.165, 0.80, 0.180), Vector3(0.040, 0.028, 0.016), Color("ff9fae"), Vector3(0, s * 38, 0), 8)
	for i in 5:                                 # Haarfransen
		var u := (i - 2) / 2.0
		_e(k, Vector3(u * 0.155, 0.985 - absf(u) * 0.03, 0.178 - absf(u) * 0.055), Vector3(0.055, 0.040, 0.030), Color("e8a04a"), Vector3(0, u * 34, u * 14), 8)
	k.push(Vector3(0, 0.0, 0))
	X.cap(k, Vector3(0, 1.005, -0.035), 0.270, X.RED, Vector3(-10, 0, -6))
	k.pop()
	_brows(k, Color("c9812f"), -0.015)


## goldener Keksbuchstabe, h hoch, steht auf dem Boden
static func _letter(k: MeshKit, c: String, h: float) -> void:
	var w := h * 0.56
	var P: Array = {"K": [[0, 0, 0, 1], [0, 0.45, 1, 1], [0.25, 0.60, 1, 0]], "N": [[0, 0, 0, 1], [0, 1, 1, 0], [1, 0, 1, 1]], "O": [], "P": [[0, 0, 0, 1]], "F": [[0, 0, 0, 1], [0, 1, 1, 1], [0, 0.55, 0.8, 0.55]]}[c]
	var r := h * 0.095
	k.paint(Color("ffc93c"), 0.75, 0.25)
	for e: Array in P:
		k.tube([Vector3((float(e[0]) - 0.5) * w, r + float(e[1]) * (h - 2.0 * r), 0), Vector3((float(e[2]) - 0.5) * w, r + float(e[3]) * (h - 2.0 * r), 0)], r, 9)
	if c in ["O", "P"]:
		var pts := []
		for i in 18:
			var a := TAU * i / 16.0
			pts.push_back(Vector3(cos(a) * w * 0.52, h * 0.5 + sin(a) * (h * 0.5 - r), 0) if c == "O" else Vector3(clampf(cos(a - PI * 0.5) * w * 0.75, 0.0, 9.0) - w * 0.5 + cos(a - PI * 0.5) * 0.0, h * 0.72 + sin(a - PI * 0.5) * (h * 0.28 - r), 0))
		k.tube(pts, r, 9, false)


## Olli: großer weicher Kopf, sechs Arme als Rock, zwei zum Winken. Rote Fliege, Matrosenmütze.
static func _krake(o: Dictionary) -> void:
	var k := _fig(o, "krake", true)
	var c := Color("a98be0")
	var pale := Color("f3c8e6")
	k.part = TORSO
	_e(k, Vector3(0, 0.40, 0), Vector3(0.215, 0.15, 0.20), c, Vector3.ZERO, 13)
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		var d := Vector3(cos(a), 0, sin(a))
		var s := Vector3(-d.z, 0, d.x) * (1.0 if i % 2 else -1.0)
		var pts := [d * 0.10 + Vector3(0, 0.40, 0), d * 0.21 + Vector3(0, 0.27, 0), d * 0.27 + Vector3(0, 0.11, 0), d * 0.36 + s * 0.02 + Vector3(0, 0.045, 0), d * 0.45 + s * 0.05 + Vector3(0, 0.075, 0), d * 0.47 + s * 0.09 + Vector3(0, 0.145, 0), d * 0.425 + s * 0.09 + Vector3(0, 0.155, 0)]
		k.paint(c.darkened(0.04 * (i % 2)), 0.3).tube(pts, [0.092, 0.080, 0.066, 0.054, 0.042, 0.030, 0.018], 8)
		for j in 4:                              # Saugnäpfe
			var q: Vector3 = (pts[1] as Vector3).lerp(pts[3], j / 3.0)
			_e(k, q + d * (0.062 - 0.006 * j) + Vector3(0, 0.022, 0), Vector3.ONE * (0.022 - 0.002 * j), pale, Vector3.ZERO, 6)
	k.paint(Color("e8506a"), 0.25)
	for s: float in [-1.0, 1.0]:                # Fliege
		k.push(Vector3(s * 0.065, 0.585, 0.165), Vector3(0, 0, s * 90)).lathe([Vector2(0.018, 0), Vector2(0.055, 0.085), Vector2(0, 0.09)], 9).pop()
	_e(k, Vector3(0, 0.585, 0.17), Vector3.ONE * 0.027, Color("ffd45a"), Vector3.ZERO, 8)
	for s: float in [-1.0, 1.0]:
		k.part = LEFT if s < 0.0 else RIGHT
		for j in 3:
			_e(k, Vector3(s * (0.262 + 0.010 * j), 0.45 - 0.055 * j, 0.052), Vector3.ONE * 0.020, pale, Vector3.ZERO, 6)
	k.part = HEAD
	_e(k, Vector3(0, 0.99, -0.055), Vector3(0.288, 0.275, 0.262), c, Vector3(-10, 0, 0), 16)
	for e: Array in [[-0.16, 1.12, 0.12, 0.034], [-0.20, 1.02, 0.115, 0.022], [0.19, 1.06, 0.115, 0.030], [0.13, 0.98, 0.185, 0.018]]:
		_e(k, Vector3(e[0], e[1], e[2]), Vector3(e[3], e[3], float(e[3]) * 0.6), pale, Vector3.ZERO, 7)
	k.push(Vector3(0.09, 1.235, -0.03), Vector3(-8, 0, -16))      # Matrosenmütze
	k.paint(Color("fffaf0"), 0.2).lathe([Vector2(0.125, 0), Vector2(0.140, 0.028), Vector2(0.175, 0.055), Vector2(0.165, 0.088), Vector2(0, 0.100)], 16)
	k.paint(Color("3f78c8"), 0.25).push(Vector3(0, 0.022, 0)).torus(0.134, 0.016, 18, 5).pop()
	k.paint(Color("e8506a"), 0.3).push(Vector3(0, 0.108, 0)).ball(0.026, 7).pop()
	k.pop()
	_brows(k, Color("7d5fb8"))


# --- Dinge zum Suchen ---------------------------------------------------------------------------

static func _things(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Fotoschnipsel
	k.push(Vector3(0, 0.42, 0), Vector3(-14, 0, 8))
	k.paint(Color("fff8ea"), 0.2).prism(PackedVector2Array([Vector2(-0.3, -0.24), Vector2(0.27, -0.26), Vector2(0.32, 0.04), Vector2(0.2, 0.1), Vector2(0.26, 0.24), Vector2(-0.05, 0.28), Vector2(-0.12, 0.2), Vector2(-0.31, 0.26)]), 0.03)
	k.paint(Color("8cc9da"), 0.2).push(Vector3(-0.02, 0.05, 0.02)).rbox(Vector3(0.42, 0.24, 0.02), 0.01, 1).pop()
	k.paint(Color("8bb35c"), 0.2).push(Vector3(-0.02, -0.12, 0.022)).rbox(Vector3(0.42, 0.12, 0.02), 0.01, 1).pop()
	k.paint(Color("f2c75c"), 0.3, 0.3).push(Vector3(0.06, 0.06, 0.035)).ball(0.055, 8).pop()
	k.pop()
	o["tale_find_photo"] = k
	k = MeshKit.new()                      # Leuchtstaub
	for i in 9:
		var a := i * 2.399
		G._star(k, Vector3(cos(a) * 0.05 * i, 0.12 + (i * 5 % 9) * 0.09, sin(a) * 0.05 * i), 0.13 - i * 0.007, SHARDS[i % 4], Vector3(0, i * 40, i * 25), 0.9)
	o["tale_find_dust"] = k
	k = MeshKit.new()                      # Krug
	k.paint(Color("c97b50"), 0.25).lathe([Vector2(0, 0), Vector2(0.16, 0), Vector2(0.27, 0.16), Vector2(0.28, 0.3), Vector2(0.17, 0.47), Vector2(0.13, 0.54), Vector2(0.18, 0.61), Vector2(0.14, 0.62), Vector2(0.1, 0.5)], 16)
	k.paint(Color("fbeed3"), 0.2).push(Vector3(0, 0.29, 0)).torus(0.281, 0.02, 18, 5).pop()
	k.paint(Color("4c9497"), 0.2).push(Vector3(0, 0.2, 0)).torus(0.278, 0.014, 18, 5).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("c97b50"), 0.25).tube([Vector3(s * 0.14, 0.55, 0), Vector3(s * 0.31, 0.53, 0), Vector3(s * 0.3, 0.39, 0), Vector3(s * 0.24, 0.35, 0)], 0.028, 6)
	o["tale_find_jar"] = k
	k = MeshKit.new()                      # Handschuh
	k.push(Vector3(0, 0.36, 0), Vector3(0, 0, -10))
	k.paint(Color("5f82c6"), 0.2).push(Vector3(0, 0.05, 0)).sph(Vector3(0.18, 0.24, 0.1), 13, 9).pop()
	k.push(Vector3(0.19, -0.02, 0), Vector3(0, 0, -40)).sph(Vector3(0.07, 0.13, 0.07), 9, 7).pop()
	k.paint(Color("fff8f0"), 0.2).push(Vector3(0, -0.19, 0)).torus(0.12, 0.055, 14, 6).pop()
	G._star(k, Vector3(-0.01, 0.07, 0.095), 0.09, Color("f2c75c"), Vector3.ZERO, 0.2)
	k.pop()
	o["tale_find_mitten"] = k
	k = MeshKit.new()                      # Kokosnuss
	k.paint(Color("8d6446"), 0.15).push(Vector3(0, 0.27, 0)).ball(0.26, 14).pop()
	for i in 12:
		var a := i * 2.399
		k.paint(Color("a57a55"), 0.1).push(Vector3(cos(a) * 0.23, 0.14 + (i % 4) * 0.09, sin(a) * 0.23), Vector3(0, -rad_to_deg(a), 60)).sph(Vector3(0.012, 0.07, 0.012), 5, 4).pop()
	for i in 3:
		k.paint(Color("5b4030"), 0.1).push(Vector3([-0.07, 0.07, 0.0][i], [0.34, 0.34, 0.24][i], 0.235)).ball(0.035, 7).pop()
	o["tale_find_coco"] = k
	k = MeshKit.new()                      # Lämmchen
	for i in 12:
		var y := 1.0 - (i + 0.5) / 6.0
		var a := i * 2.399
		var r := sqrt(maxf(0.0, 1.0 - y * y))
		_e(k, Vector3(cos(a) * r * 0.16, 0.3 + y * 0.13, sin(a) * r * 0.2 - 0.04), Vector3.ONE * 0.11, Color("fffaf2"), Vector3.ZERO, 7)
	_e(k, Vector3(0, 0.45, 0.2), Vector3(0.12, 0.115, 0.115), Color("fbe5d4"), Vector3.ZERO, 11)
	_e(k, Vector3(0, 0.55, 0.16), Vector3(0.09, 0.06, 0.08), Color("fffaf2"), Vector3.ZERO, 8)
	for s: float in [-1.0, 1.0]:
		_e(k, Vector3(s * 0.045, 0.47, 0.3), Vector3(0.018, 0.026, 0.014), Color("3a2c30"), Vector3.ZERO, 7)
		_e(k, Vector3(s * 0.13, 0.47, 0.17), Vector3(0.055, 0.026, 0.03), Color("f0d3bd"), Vector3(0, 0, -s * 24), 7)
		for z: float in [0.1, -0.16]:
			_e(k, Vector3(s * 0.085, 0.09, z), Vector3(0.036, 0.1, 0.036), Color("e6c8b2"), Vector3.ZERO, 7)
	_e(k, Vector3(0, 0.42, 0.312), Vector3(0.022, 0.016, 0.012), Color("e58f94"), Vector3.ZERO, 6)
	o["tale_find_lamb"] = k
	k = MeshKit.new()                      # Medaillon
	k.paint(Color("e9b34a"), 0.7, 0.15).push(Vector3(0, 0.36, 0), Vector3(90, 0, 0)).cyl(0.2, 0.06, 0.025, 20).pop()
	k.push(Vector3(0, 0.36, 0.035)).prism(MeshKit.heart(0.13), 0.03).pop()
	k.push(Vector3(0, 0.6, 0), Vector3(90, 0, 0)).torus(0.05, 0.014, 12, 5).pop()
	o["tale_locket"] = k
	k = MeshKit.new()                      # Brief
	k.push(Vector3(0, 0.3, 0), Vector3(-12, 0, 4))
	k.paint(Color("fff6e4"), 0.2).rbox(Vector3(0.62, 0.42, 0.03), 0.012, 1)
	k.paint(Color("ead9bd"), 0.2).tube([Vector3(-0.3, 0.2, 0.018), Vector3(0, -0.02, 0.022), Vector3(0.3, 0.2, 0.018)], 0.009, 5)
	k.paint(Color("d8574f"), 0.3).push(Vector3(0, -0.02, 0.03)).prism(MeshKit.heart(0.07), 0.02).pop()
	k.pop()
	o["tale_letter"] = k
	k = MeshKit.new()                      # Echostein: rund, mit leuchtender Spirale
	DinoKit.boulder(k, Vector3(0, 0.17, 0), Vector3(0.20, 0.17, 0.15), Color("8f8290"), 2.0, Color(0, 0, 0, 0), 14)
	var spiral := []
	for i in 26:
		var t := i / 25.0
		spiral.push_back(Vector3(cos(t * TAU * 2.2) * (0.015 + 0.105 * t), 0.18 + sin(t * TAU * 2.2) * (0.015 + 0.095 * t), 0.150 - 0.035 * t * t))
	k.paint(Color("ffb63a"), 0.6, 1.1).tube(spiral, 0.017, 6)
	o["tale_find_echo"] = k
	k = MeshKit.new()                      # das Urhorn: riesige Muschelspirale auf zwei Knochen
	DinoKit.bone(k, Vector3(-0.34, 0.03, 0.10), Vector3(-0.12, 0.50, 0.0), 0.045)
	DinoKit.bone(k, Vector3(-0.34, 0.03, -0.14), Vector3(-0.12, 0.50, 0.0), 0.045)
	DinoKit.bone(k, Vector3(0.22, 0.03, 0.12), Vector3(0.10, 0.52, 0.0), 0.045)
	k.paint(Color("f6dcae"), 0.45).tube([Vector3(-0.62, 0.86, 0), Vector3(-0.44, 0.66, 0), Vector3(-0.14, 0.58, 0), Vector3(0.16, 0.66, 0), Vector3(0.40, 0.86, 0)], [0.035, 0.060, 0.095, 0.140, 0.200], 16)
	k.paint(Color("e2a35c"), 0.4)
	for e: Array in [[-0.44, 0.66, 0.068, -30.0], [-0.14, 0.58, 0.103, 2.0], [0.16, 0.66, 0.148, 30.0]]:
		k.push(Vector3(e[0], e[1], 0), Vector3(0, 0, float(e[3]) - 90.0)).torus(float(e[2]), 0.018, 16, 5).pop()
	k.push(Vector3(0.40, 0.86, 0), Vector3(0, 0, -48)).paint(Color("fff0cc"), 0.45).lathe([Vector2(0.19, -0.02), Vector2(0.24, 0.10), Vector2(0.34, 0.20), Vector2(0.30, 0.20), Vector2(0.19, 0.10), Vector2(0, 0.02)], 20).pop()
	o["tale_horn"] = k
	k = MeshKit.new()                      # Hüpfkerze mit Gesicht und Füßchen
	SpukKit.candle(k, Vector3(0, 0.07, 0), 0.34, 0.12, Color("fff4e0"))
	for s: float in [-1.0, 1.0]:
		_e(k, Vector3(s * 0.07, 0.05, 0.03), Vector3(0.06, 0.045, 0.085), Color("f5872e"), Vector3.ZERO, 8)
		_e(k, Vector3(s * 0.045, 0.27, 0.112), Vector3(0.018, 0.026, 0.010), Color("4a3b60"), Vector3.ZERO, 7)
		_e(k, Vector3(s * 0.078, 0.225, 0.098), Vector3(0.020, 0.012, 0.010), Color("ffaccb"), Vector3.ZERO, 6)
	k.paint(Color("4a3b60"), 0.2).tube([Vector3(-0.028, 0.225, 0.118), Vector3(0, 0.212, 0.122), Vector3(0.028, 0.225, 0.118)], 0.007, 5)
	o["tale_find_glim"] = k
	for lit in 2:                          # Huis Riesenlaterne, dunkel und angezündet
		k = MeshKit.new()
		SpukKit.pumpkin(k, Vector3(0, 0.10, 0), 0.52, Color("f5872e") if lit else Color("c98a5c"), 1 if lit else 0)
		if not lit:
			for s: float in [-1.0, 1.0]:
				_e(k, Vector3(s * 0.19, 0.52, 0.42), Vector3(0.075, 0.075, 0.05), Color("6a4a6a"), Vector3(0, s * 22, 0), 10)
			k.paint(Color("6a4a6a"), 0.2).tube([Vector3(-0.22, 0.33, 0.42), Vector3(-0.10, 0.25, 0.49), Vector3(0.10, 0.25, 0.49), Vector3(0.22, 0.33, 0.42)], 0.035, 7)
		k.paint(Color("8467ac"), 0.2).cyl(0.34, 0.12, 0.04, 18)
		k.paint(Color("8467ac"), 0.2).tube([Vector3(-0.50, 0.55, 0), Vector3(-0.42, 1.05, 0), Vector3(0, 1.28, 0), Vector3(0.42, 1.05, 0), Vector3(0.50, 0.55, 0)], 0.026, 6)
		for i in 5:
			var a := PI * (i + 0.5) / 5.0
			_e(k, Vector3(cos(a) * 0.47, 0.62 + sin(a) * 0.60, 0.03), Vector3.ONE * 0.050, [Color("9be04a"), Color("ff8fc0"), Color("ffc93c"), Color("4fc7b4"), Color("b795e8")][i], Vector3.ZERO, 8)
		o["tale_lampion" + ("2" if lit else "")] = k
	k = MeshKit.new()                      # ein goldener Buchstabe steckt schief im Boden
	k.push(Vector3(0, 0.0, 0), Vector3(-8, 14, 10))
	_letter(k, "K", 0.62)
	k.pop()
	for i in 5:
		_e(k, Vector3(cos(i * 1.257) * 0.17, 0.02, sin(i * 1.257) * 0.14), Vector3(0.10, 0.045, 0.09), XmasKit.ICING, Vector3.ZERO, 8)
	o["tale_find_letter"] = k
	for i in 5:
		k = MeshKit.new()
		_letter(k, "KNOPF"[i], 0.66)
		o["tale_letter%d" % i] = k
	k = MeshKit.new()                      # das Geschenk ohne Namen, vorn hängt ein leeres Schild
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 0.74)
	XmasKit.gift(k, Vector3(0, 0, 0), Vector3(0.95, 0.78, 0.85), XmasKit.RED, XmasKit.GOLD, 0.0)
	k.push(Vector3(0.22, 0.52, 0.47), Vector3(-4, 0, -9)).paint(XmasKit.CREAM, 0.15).rbox(Vector3(0.52, 0.27, 0.03), 0.02, 1)
	k.paint(Color("d9c4a0"), 0.1)
	for i in 5:                                # helle Flecken, wo die Buchstaben klebten
		k.push(Vector3(-0.18 + i * 0.09, 0, 0.016)).rbox(Vector3(0.055, 0.10, 0.006), 0.004, 1).pop()
	k.pop()
	k.pop()
	o["tale_paket"] = k
	k = MeshKit.new()                      # ausgepackt: Papier offen, darüber schwebt der leuchtende Stern voller Unterschriften
	for s: float in [-1.0, 1.0]:
		k.paint(XmasKit.RED, 0.4).push(Vector3(s * 0.44, 0.22, 0)).rbox(Vector3(0.06, 0.44, 0.84), 0.02, 1).pop().push(Vector3(0, 0.22, s * 0.40)).rbox(Vector3(0.92, 0.44, 0.06), 0.02, 1).pop()
		k.push(Vector3(s * 0.62, 0.42, 0), Vector3(0, 0, -s * 58)).rbox(Vector3(0.05, 0.42, 0.80), 0.02, 1).pop()
	for i in 6:
		var a := TAU * i / 6.0
		_e(k, Vector3(cos(a) * 0.27, 0.40, sin(a) * 0.24), Vector3(0.17, 0.10, 0.15), XmasKit.ICING, Vector3.ZERO, 8)
	XmasKit.star(k, Vector3(0, 0.98, 0), 0.52)
	k.paint(Color("c8872a"), 0.2)
	for e: Array in [[-0.12, 1.06, 0.16], [0.10, 1.03, 0.13], [-0.05, 0.94, 0.20], [0.08, 0.86, 0.12], [-0.12, 0.83, 0.10]]:
		var z := 0.135
		k.tube([Vector3(e[0], e[1], z), Vector3(float(e[0]) + float(e[2]) * 0.3, float(e[1]) + 0.025, z), Vector3(float(e[0]) + float(e[2]) * 0.6, float(e[1]) - 0.015, z), Vector3(float(e[0]) + float(e[2]), float(e[1]) + 0.012, z)], 0.008, 4)
	o["tale_paket2"] = k
	k = MeshKit.new()                      # Singperle auf kleiner Muschel
	for half: float in [0.0, 1.0]:           # unten flach, oben aufgeklappt
		k.push(Vector3(0, 0.06, -0.10), Vector3(-6 - half * 66, 0, 0))
		for i in 9:
			var u := (i - 4) / 4.0
			k.paint([Color("ff9a8a"), Color("ffcdb8")][i % 2], 0.35).push(Vector3(u * 0.10, 0.0, 0.0), Vector3(0, u * 58, 0)).push(Vector3(0, 0, 0.16)).sph(Vector3(0.058, 0.036, 0.19), 8, 6).pop().pop()
		k.pop()
	k.paint(Color("fff4fb"), 1.0, 0.45).push(Vector3(0, 0.19, 0.05)).ball(0.115, 14).pop()
	o["tale_find_pearl"] = k
	k = MeshKit.new()                      # die große Singmuschel, eine gewundene Schnecke mit rosa Trichter
	k.push(Vector3(0, 0.30, 0), Vector3(0, 0, 14), Vector3.ONE * 0.66)
	for i in 34:
		var t := i / 33.0
		var a := t * TAU * 2.7
		var r := lerpf(0.30, 0.02, pow(t, 0.8))
		k.paint(Color("ffe2bf").lerp(Color("ff9fae"), 0.5 + 0.5 * sin(t * 30.0)), 0.6).push(Vector3(0.12 - t * 0.62, sin(a) * r * 0.55, cos(a) * r * 0.55)).ball(lerpf(0.27, 0.05, t), 10).pop()
	for i in 9:                            # Zacken
		var t := i / 8.0
		k.paint(Color("fff0d8"), 0.5).push(Vector3(0.10 - t * 0.55, lerpf(0.36, 0.10, t), 0), Vector3(0, 0, 14)).lathe([Vector2(0.05 - 0.03 * t, 0), Vector2(0, 0.16 - 0.10 * t)], 7).pop()
	k.paint(Color("ff8fb4"), 0.8, 0.1).push(Vector3(0.20, -0.04, 0.06), Vector3(0, 0, -78)).lathe([Vector2(0.10, 0), Vector2(0.20, 0.12), Vector2(0.33, 0.24), Vector2(0.36, 0.30), Vector2(0.30, 0.27), Vector2(0.14, 0.12), Vector2(0, 0.05)], 20).pop()
	k.pop()
	o["tale_conch"] = k
	for i in 4:                            # Lichtsplitter
		k = MeshKit.new()
		k.paint(SHARDS[i], 0.8, 0.75)
		k.lathe([Vector2(0, 0), Vector2(0.17, 0.26), Vector2(0.19, 0.42), Vector2(0, 0.86)], 6)
		k.push(Vector3(0.13, 0.05, 0.03), Vector3(0, 30, -28)).lathe([Vector2(0, 0), Vector2(0.08, 0.13), Vector2(0, 0.42)], 6).pop()
		k.push(Vector3(-0.11, 0.05, -0.04), Vector3(0, 80, 24)).lathe([Vector2(0, 0), Vector2(0.07, 0.12), Vector2(0, 0.36)], 6).pop()
		o["tale_shard%d" % i] = k
	# kleine Lachlaterne für den eigenen Park
	k = MeshKit.new()
	k.paint(F.TIMBER, 0.25).push(Vector3.ZERO).lathe([Vector2(0.34, 0), Vector2(0.34, 0.08), Vector2(0.16, 0.16), Vector2(0.11, 0.3), Vector2(0.1, 1.2), Vector2(0.2, 1.32)], 14).pop()
	k.push(Vector3(0, 1.3, 0), Vector3.ZERO, Vector3.ONE * 0.34)
	_lamp(k, true)
	k.pop()
	o["deco_lantern"] = k


# --- Laternenturm auf dem Hügel ------------------------------------------------------------------

## Laternenkopf mit Gesicht, Fuß bei y = 0, rund 3 m hoch.
static func _lamp(k: MeshKit, awake: bool) -> void:
	var glass := Color("ffe08a") if awake else Color("a99f98")
	var gold := Color("e9b34a") if awake else Color("9a8264")
	k.paint(gold, 0.5).lathe([Vector2(0.95, 0), Vector2(1.0, 0.12), Vector2(0.8, 0.26)], 18)
	k.paint(glass, 0.5, 0.85 if awake else 0.0).push(Vector3(0, 1.25, 0)).sph(Vector3(1.06, 1.08, 1.06), 24, 16).pop()
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		k.paint(gold, 0.5).tube([Vector3(cos(a) * 0.82, 0.24, sin(a) * 0.82), Vector3(cos(a) * 1.1, 0.9, sin(a) * 1.1), Vector3(cos(a) * 1.1, 1.6, sin(a) * 1.1), Vector3(cos(a) * 0.76, 2.24, sin(a) * 0.76)], 0.055, 6)
	k.push(Vector3(0, 2.18, 0)).lathe([Vector2(1.12, 0), Vector2(1.14, 0.08), Vector2(0.75, 0.36), Vector2(0.3, 0.72), Vector2(0.09, 0.95), Vector2(0, 1.0)], 20, [Color("d8574f"), Color("fbeed3")] if awake else [Color("8f6a62"), Color("b3a595")]).pop()
	k.paint(gold, 0.6, 0.2 if awake else 0.0).push(Vector3(0, 3.24, 0)).ball(0.15, 10).pop()
	# Gesicht nach vorn: schläft oder lacht
	var ink := Color("5a3f33")
	for s: float in [-1.0, 1.0]:
		var pts := []
		for i in 7:
			var u := i / 6.0 * 2.0 - 1.0
			var x := s * 0.4 + u * 0.19
			var y := 1.42 + (0.13 * (1.0 - u * u) if awake else -0.1 * (1.0 - u * u))
			pts.push_back(Vector3(x, y, sqrt(maxf(0.0, 1.16 - x * x - (y - 1.25) * (y - 1.25))) + 0.02))
		k.paint(ink, 0.3).tube(pts, 0.042, 6)
		if awake:
			k.paint(Color("f29a8a"), 0.2, 0.25).push(Vector3(s * 0.62, 1.12, 0.85), Vector3(0, s * 34, 0)).sph(Vector3(0.15, 0.1, 0.05), 9, 6).pop()
	if awake:
		var mouth := PackedVector2Array()
		for i in 9:
			mouth.push_back(Vector2(lerpf(-0.34, 0.34, i / 8.0), 0.0))
		for i in range(1, 8):
			var a := PI * i / 8.0
			mouth.push_back(Vector2(cos(a) * 0.34, -sin(a) * 0.32))
		k.paint(Color("8e3a3f"), 0.3).push(Vector3(0, 1.12, 1.045), Vector3(3, 0, 0)).prism(mouth, 0.06).pop()
		_e(k, Vector3(0, 0.89, 1.06), Vector3(0.17, 0.08, 0.04), Color("ef8f8a"), Vector3.ZERO, 9)
	else:
		k.paint(ink, 0.3).tube([Vector3(-0.17, 0.96, 1.05), Vector3(0, 0.99, 1.07), Vector3(0.17, 0.96, 1.05)], 0.036, 6)


static func _tower(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Hügel und Turm
	k.paint(Color("9bb765"), 0.1).lit(0.7).push(Vector3(0, -1.4, 0)).lathe([Vector2(8.6, 0), Vector2(7.2, 1.1), Vector2(5.0, 1.75), Vector2(3.6, 1.95), Vector2(0, 2.0)], 26).pop()
	for i in 10:
		var a := i * 2.399
		G._rock(k, Vector3(cos(a) * (4.2 + i % 3), 0.05 - (i % 3) * 0.4, sin(a) * (4.2 + i % 3)), Vector3(0.7, 0.5, 0.6) * (0.7 + (i % 4) * 0.16), Color("c9bca6"), i + 3)
	k.push(Vector3(0, 0.5, 0))
	k.paint(Color("e6d9c0"), 0.15).lathe([Vector2(2.35, -0.3), Vector2(2.3, 0.35), Vector2(1.95, 0.5), Vector2(1.55, 3.6), Vector2(1.28, 7.2), Vector2(1.3, 7.4), Vector2(1.9, 7.8), Vector2(1.95, 8.05), Vector2(0, 8.05)], 28)
	for r in 6:                            # einzelne Steine
		for i in 7:
			var a := TAU * (i + 0.5 * (r % 2)) / 7.0 + r * 0.3
			if (i * 3 + r * 5) % 4 == 0:
				continue
			var y := 1.0 + r * 1.05
			var rr := lerpf(1.9, 1.3, y / 7.2)
			var side := absf(wrapf(a, -PI, PI))      # Tür und Fenster frei lassen
			if side < 0.62 and (y < 2.6 or absf(y - 3.3) < 0.6 or absf(y - 5.4) < 0.6) or absf(side - 2.1) < 0.45 and absf(y - 4.3) < 0.6:
				continue
			k.paint(Color("cdbd9f"), 0.1).push(Vector3(sin(a) * rr, y, cos(a) * rr), Vector3(0, rad_to_deg(a), 0)).rbox(Vector3(0.62, 0.34, 0.16), 0.06, 1).pop()
	k.paint(Color("fbeed3"), 0.15).push(Vector3(0, 1.22, 1.72), Vector3(-6, 0, 0)).rbox(Vector3(1.4, 2.0, 0.5), 0.24, 3).pop()
	k.paint(Color("b0764c"), 0.2).push(Vector3(0, 1.16, 1.86), Vector3(-6, 0, 0)).rbox(Vector3(1.04, 1.74, 0.32), 0.14, 3).pop()
	for i in 2:
		k.paint(Color("8d5a38"), 0.1).push(Vector3(0, 0.75 + i * 0.85, 2.05 - i * 0.09), Vector3(-6, 0, 0)).rbox(Vector3(0.96, 0.12, 0.05), 0.02, 1).pop()
	k.paint(Color("ffc94d"), 0.6).push(Vector3(0.34, 1.15, 2.05)).ball(0.08, 8).pop()
	for i in 3:
		k.paint(Color("cdbd9f"), 0.1).push(Vector3(0, 0.36 - i * 0.2, 2.3 + i * 0.36)).rbox(Vector3(1.5 + i * 0.2, 0.2, 0.5), 0.05, 1).pop()
	for e: Array in [[3.3, 0.0], [5.4, 0.0], [4.3, 2.1], [4.3, -2.1]]:
		var rr := lerpf(1.95, 1.26, float(e[0]) / 7.2)
		k.push(Vector3(sin(e[1]) * rr, e[0], cos(e[1]) * rr), Vector3(-4, rad_to_deg(e[1]), 0))
		k.paint(Color("fbeed3"), 0.2).push(Vector3.ZERO, Vector3(90, 0, 0)).torus(0.32, 0.07, 16, 6).pop()
		k.paint(Color("6b7c96"), 0.6).sph(Vector3(0.29, 0.29, 0.06), 12, 6)
		k.pop()
	for i in 14:                           # Geländer oben
		var a := TAU * i / 14.0
		k.paint(Color("8d6446"), 0.2).rod(Vector3(cos(a) * 1.82, 8.05, sin(a) * 1.82), Vector3(cos(a) * 1.82, 8.6, sin(a) * 1.82), 0.045, 5)
	k.push(Vector3(0, 8.62, 0)).torus(1.82, 0.055, 30, 6).pop()
	k.pop()
	o["tale_tower"] = k
	k = MeshKit.new()                      # Efeu und Bretter, solange niemand aufgeräumt hat
	for i in 74:
		var a := 0.7 + sin(i * 1.7) * 1.15 + (i % 3) * 2.0
		var y := 0.5 + (i / 74.0) * 7.2
		var rr := lerpf(1.95, 1.34, y / 7.6)
		var s := 0.2 + (i * 7 % 5) * 0.045
		_e(k, Vector3(sin(a) * rr, y + 0.4, cos(a) * rr), Vector3(s, s * 0.85, 0.12), Color("6f9f55").darkened((i % 4) * 0.06), Vector3(0, rad_to_deg(a), i * 31), 7)
	for i in 3:
		k.paint(Color("a07a58").darkened(i * 0.05), 0.1).push(Vector3(0, 1.0 + i * 0.5, 2.16 - i * 0.055), Vector3(-6, 0, [14, -9, 6][i])).rbox(Vector3(1.65, 0.24, 0.08), 0.02, 1).pop()
	o["tale_ivy"] = k
	k = MeshKit.new()
	_lamp(k, false)
	o["tale_lamp0"] = k
	k = MeshKit.new()
	_lamp(k, true)
	o["tale_lamp1"] = k
	k = MeshKit.new()                      # Fähnchen und Blumen für das Fest
	for i in 16:
		var a := TAU * i / 16.0
		G._flower(k, Vector3(cos(a) * 3.3, 0.55, sin(a) * 3.3), 0.4 + (i % 3) * 0.1, 0.24, SHARDS[i % 4], i * 40.0)
	for j in 4:
		var a := TAU * (j + 0.5) / 4.0
		var last := Vector3(sin(a) * 1.9, 8.9, cos(a) * 1.9)
		var end := Vector3(sin(a) * 6.4, 0.6, cos(a) * 6.4)
		for i in range(1, 13):
			var u := i / 12.0
			var q := (Vector3(sin(a) * 1.9, 8.9, cos(a) * 1.9)).lerp(end, u) + Vector3.DOWN * sin(u * PI) * 1.0
			k.paint(Color("fbeed3"), 0.1).rod(last, q, 0.022, 4)
			if i < 12:
				k.paint(SHARDS[(i + j) % 4], 0.2).push(q, Vector3(180, rad_to_deg(a) + 90, 0)).lathe([Vector2(0.17, 0), Vector2(0, 0.34)], 4).pop()
			last = q
	o["tale_party"] = k
