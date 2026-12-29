class_name ModelsHost
extends RefCounted
## Entwürfe für den neuen Helfer: Fuchs Theo, Flamingodame Flora, Drehorgel Oskar. Körper und Gesicht wie die Gäste,
## dadurch können sie alle Gefühle und Gesten. Rumpf und Arme in den alten Maßen (fit rückt sie zurecht), Kopf und Beine gleich in den echten.

const F := preload("res://scripts/gfx/models_film.gd")
const HEAD := Vector2(5, 6)
const TORSO := Vector2(0, 6)
const LEFT := Vector2(3, 6)
const RIGHT := Vector2(4, 6)
const RED := Color("df4a3a")
const GOLD := Color("f7c64c")
const CREAM := Color("fff3d6")
const PLUM := Color("6b3a5e")
const DRESS := {"theo": Color("e8823a"), "flora": Color("ff8ea6"), "oskar": Color("dfa040")}


static func add(o: Dictionary) -> void:
	_theo(o)
	_flora(o)
	_oskar(o)


static func _fig(o: Dictionary, name: String) -> MeshKit:
	var k := MeshKit.new()
	ModelsFolk.game_body(k, true, 0.86)
	for s in 2:
		for m: float in [2.0, 4.0, 11.0, 12.0]:
			ModelsFolk.strip(k, Vector2(1 + s, m))
	o["tale_" + name] = k
	return k


## Ab hier gelten die echten Maße: Kopf und Beine werden nicht mehr verschoben.
static func _real(k: MeshKit) -> void:
	ModelsFolk.fit(k, k.get_meta("from"))
	k.part = HEAD


static func _done(k: MeshKit) -> void:
	k.set_meta("from", k.v.size())


static func _e(k: MeshKit, p: Vector3, r: Vector3, c: Color, rot := Vector3.ZERO, seg := 18, gloss := 0.2) -> void:
	k.paint(c, gloss).push(p, rot).sph(r, seg, maxi(6, seg * 2 / 3)).pop()


static func _brows(k: MeshKit, c: Color, thick := 1.0, up := 0.0) -> void:
	k.part = Vector2(5, 13)
	k.paint(c, ModelsFolk.BROW)
	for g: float in [-1.0, 1.0]:
		k.tube([Vector3(g * 0.100, 0.927 + up, 0.254), Vector3(g * 0.134, 0.934 + up, 0.252), Vector3(g * 0.168, 0.917 + up, 0.242)], [0.0062 * thick, 0.0105 * thick, 0.0058 * thick], 9)
	k.part = HEAD


## Setzt den Mund auf eine Schnauze (Ellipsoid) statt auf das flache Gesicht.
static func _mouth_on(k: MeshKit, at: Vector3, r: Vector3) -> void:
	for i in k.v.size():
		if k.uv2[i] == Vector2(5, 7):
			var p := k.v[i]
			var q := 1.0 - pow((p.x - at.x) / r.x, 2.0) - pow((p.y - at.y) / r.y, 2.0)
			k.v[i].z = at.z + r.z * sqrt(maxf(q, 0.05)) + 0.004


## Jacke mit Schößen und goldenem Saum über dem Rumpf.
static func _coat(k: MeshKit, c: Color, trim: Color) -> void:
	k.part = TORSO
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.94))
	k.paint(c, 0.25).lathe([Vector2(0.235, 0.235), Vector2(0.240, 0.262), Vector2(0.222, 0.36), Vector2(0.196, 0.48), Vector2(0.158, 0.575), Vector2(0.10, 0.60)], 34)
	k.paint(trim, 0.6).push(Vector3(0, 0.243, 0)).torus(0.236, 0.013, 36, 8).pop()
	k.pop()


static func _sleeves(k: MeshKit, c: Color, trim: Color, glove := CREAM) -> void:
	for s: float in [-1.0, 1.0]:
		k.part = LEFT if s < 0.0 else RIGHT
		k.paint(c, 0.25).tube([Vector3(s * 0.130, 0.560, 0.0), Vector3(s * 0.175, 0.525, 0.003), Vector3(s * 0.212, 0.475, 0.008), Vector3(s * 0.245, 0.420, 0.014)], [0.062, 0.070, 0.074, 0.076], 18)
		k.paint(trim, 0.6).push(Vector3(s * 0.248, 0.416, 0.015), Vector3(0, 0, s * 34)).torus(0.066, 0.016, 24, 8).pop()
		_e(k, Vector3(s * 0.278, 0.360, 0.026), Vector3(0.064, 0.070, 0.062), glove)


static func _boots(k: MeshKit, leg: Color, boot: Color, sole: Color) -> void:
	for s: float in [-1.0, 1.0]:
		k.part = Vector2(1.0 if s < 0.0 else 2.0, 6)
		k.paint(leg, 0.25).tube([Vector3(s * 0.098, 0.300, 0), Vector3(s * 0.106, 0.200, 0), Vector3(s * 0.110, 0.085, 0.004)], [0.102, 0.094, 0.076], 18)
		k.paint(boot, 0.7).push(Vector3(s * 0.112, 0.058, 0.044)).sph(Vector3(0.092, 0.060, 0.132), 22, 14).pop()
		k.push(Vector3(s * 0.111, 0.078, 0.002)).lathe([Vector2(0.080, 0), Vector2(0.082, 0.05), Vector2(0.078, 0.064)], 20).pop()
		k.paint(sole, 0.3).push(Vector3(s * 0.112, 0.0, 0.044), Vector3.ZERO, Vector3(1, 1, 1.42)).cyl(0.094, 0.024, 0.008, 24).pop()


## Theo, der Fuchs von der Kasse: rote Livree, goldene Knöpfe, Schaffnermütze, buschiger Schwanz. Pfiffig, herzlich, immer auf Zack.
static func _theo(o: Dictionary) -> void:
	var k := _fig(o, "theo")
	var fur: Color = DRESS.theo
	var pale := Color("fff4e2")
	var dark := Color("6b3a2c")
	_coat(k, RED, GOLD)
	for i in 3:
		_e(k, Vector3(0, 0.492 - 0.066 * i, 0.196 + 0.013 * i), Vector3(0.017, 0.017, 0.011), GOLD, Vector3.ZERO, 12, 0.8)
	for s: float in [-1.0, 1.0]:                                       # Revers und Fliege
		k.paint(RED.darkened(0.16), 0.25).push(Vector3(s * 0.086, 0.470, 0.146), Vector3(-14, s * 24, s * 13)).rbox(Vector3(0.040, 0.225, 0.05), 0.018, 3).pop()
		k.paint(PLUM, 0.3).push(Vector3(s * 0.008, 0.572, 0.176), Vector3(0, 0, s * -90)).lathe([Vector2(0.014, 0), Vector2(0.046, 0.072), Vector2(0.026, 0.082), Vector2(0, 0.083)], 16).pop()
	_e(k, Vector3(0, 0.572, 0.186), Vector3.ONE * 0.022, GOLD, Vector3.ZERO, 12, 0.7)
	k.paint(Color("8a5a38"), 0.3).tube([Vector3(-0.150, 0.565, 0.090), Vector3(-0.09, 0.50, 0.185), Vector3(0.02, 0.40, 0.232), Vector3(0.13, 0.32, 0.225), Vector3(0.20, 0.27, 0.15)], 0.013, 8)      # Tasche für die Karten
	k.push(Vector3(0.232, 0.250, 0.115), Vector3(0, 40, -4)).paint(Color("a06a42"), 0.35).rbox(Vector3(0.13, 0.115, 0.06), 0.02, 3)
	k.paint(GOLD, 0.8).push(Vector3(0, -0.002, 0.034)).rbox(Vector3(0.032, 0.026, 0.014), 0.006, 2).pop()
	k.paint(Color("ffe08a"), 0.2).push(Vector3(0.018, 0.070, 0.0), Vector3(0, 0, -9)).rbox(Vector3(0.062, 0.065, 0.008), 0.003, 1).pop().pop()
	_sleeves(k, RED, GOLD)
	_real(k)
	k.part = TORSO                                                    # Schwanz
	k.paint(fur, 0.15).tube([Vector3(0, 0.27, -0.15), Vector3(0.09, 0.17, -0.30), Vector3(0.22, 0.20, -0.40), Vector3(0.33, 0.33, -0.41), Vector3(0.375, 0.47, -0.36)], [0.05, 0.095, 0.130, 0.138, 0.112], 22)
	k.paint(pale, 0.15).push(Vector3(0.380, 0.485, -0.355), Vector3(20, 0, -14)).lathe([Vector2(0.108, -0.03), Vector2(0.114, 0.02), Vector2(0.088, 0.09), Vector2(0.042, 0.155), Vector2(0, 0.185)], 22).pop()
	_boots(k, PLUM, dark, CREAM)
	k.part = HEAD
	var snout := Vector3(0, 0.768, 0.232)                               # Schnauze, der Mund sitzt darauf
	_e(k, snout, Vector3(0.128, 0.076, 0.096), pale, Vector3.ZERO, 28)
	_mouth_on(k, snout, Vector3(0.128, 0.076, 0.096))
	_e(k, Vector3(0, 0.818, 0.312), Vector3(0.032, 0.023, 0.022), Color("33222a"), Vector3.ZERO, 16, 0.9)
	for s: float in [-1.0, 1.0]:
		for i in 3:                                                   # Backenfell in drei Büscheln
			k.paint(pale, 0.15).push(Vector3(s * (0.262 - 0.010 * i), 0.780 - 0.042 * i, 0.105 + 0.006 * i), Vector3(12, s * -14, s * (-104 - 16 * i)), Vector3(1, 1, 1.8)).lathe([Vector2(0.044, -0.03), Vector2(0.036, 0.015), Vector2(0.016, 0.050), Vector2(0, 0.068)], 14).pop()
		k.push(Vector3(s * 0.205, 1.045, -0.015), Vector3(-6, s * -14, s * -17), Vector3(1, 1, 0.56))        # Ohren
		k.paint(fur, 0.15).lathe([Vector2(0.110, -0.05), Vector2(0.106, 0.04), Vector2(0.080, 0.12), Vector2(0.056, 0.17)], 24)
		k.paint(dark, 0.15).lathe([Vector2(0.0565, 0.170), Vector2(0.034, 0.215), Vector2(0.014, 0.246), Vector2(0, 0.252)], 24)
		k.paint(Color("ffd9c0"), 0.15).push(Vector3(0, 0.075, 0.066), Vector3(-15, 0, 0)).sph(Vector3(0.050, 0.092, 0.045), 16, 10).pop().pop()
	k.push(Vector3(0.0, 1.082, 0.030), Vector3(-5, 0, -4))              # Schaffnermütze
	k.paint(RED, 0.3).lathe([Vector2(0.158, -0.050), Vector2(0.162, 0.03), Vector2(0.200, 0.080), Vector2(0.203, 0.098), Vector2(0.185, 0.118), Vector2(0.10, 0.132), Vector2(0, 0.135)], 40)
	k.paint(GOLD, 0.8).push(Vector3(0, 0.014, 0)).torus(0.163, 0.015, 40, 8).pop()
	k.paint(dark.darkened(0.25), 0.8).push(Vector3(0, -0.016, 0.178), Vector3(19, 0, 0)).sph(Vector3(0.150, 0.016, 0.092), 32, 10).pop()
	k.paint(GOLD, 0.9).push(Vector3(0, 0.060, 0.184), Vector3(66, 0, 0)).lathe([Vector2(0.038, -0.010), Vector2(0.038, 0.008), Vector2(0.026, 0.016), Vector2(0, 0.017)], 18).pop()
	k.paint(RED, 0.9).push(Vector3(0, 0.066, 0.198)).ball(0.014, 10).pop().pop()
	_brows(k, dark, 1.2)
	_done(k)


## Flora, die Flamingodame mit dem Zylinder: Parkdirektorin von Beruf, theatralisch, warm und mit großem Herzen.
static func _flora(o: Dictionary) -> void:
	var k := _fig(o, "flora")
	var pink: Color = DRESS.flora
	var deep := Color("f2708f")
	var teal := Color("3e9aa3")
	k.part = TORSO
	_e(k, Vector3(0, 0.345, -0.02), Vector3(0.232, 0.185, 0.225), pink, Vector3(8, 0, 0), 26)
	for i in 7:                                                       # Federbürzel
		var a := (i - 3) * 0.27
		k.paint(deep if i % 2 else pink.lightened(0.25), 0.15).push(Vector3(sin(a) * 0.12, 0.385, -0.205), Vector3(-52 + absf(a) * 18, 0, -rad_to_deg(a))).lathe([Vector2(0.040, -0.03), Vector2(0.052, 0.07), Vector2(0.040, 0.15), Vector2(0, 0.20)], 14).pop()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.94))            # kurze Direktorenjacke
	k.paint(teal, 0.25).lathe([Vector2(0.250, 0.375), Vector2(0.246, 0.41), Vector2(0.205, 0.52), Vector2(0.158, 0.585), Vector2(0.10, 0.605)], 36)
	k.paint(GOLD, 0.8).push(Vector3(0, 0.380, 0)).torus(0.248, 0.013, 38, 8).pop().pop()
	k.push(Vector3(0, 0.487, 0.146), Vector3(-21, 0, 0)).paint(CREAM, 0.2).rbox(Vector3(0.105, 0.195, 0.08), 0.035, 4).pop()
	for i in 3:
		for s: float in [-1.0, 1.0]:
			_e(k, Vector3(s * 0.078, 0.548 - 0.052 * i, 0.156 + 0.021 * i), Vector3.ONE * 0.014, GOLD, Vector3.ZERO, 11, 0.8)
		k.paint(GOLD, 0.7).tube([Vector3(-0.074, 0.548 - 0.052 * i, 0.162 + 0.021 * i), Vector3(0, 0.538 - 0.052 * i, 0.192 + 0.020 * i), Vector3(0.074, 0.548 - 0.052 * i, 0.162 + 0.021 * i)], 0.006, 7)
	for i in 14:                                                      # Federboa
		var a := TAU * i / 14.0
		_e(k, Vector3(sin(a) * 0.150, 0.612 - 0.012 * cos(a), cos(a) * 0.145), Vector3(0.050, 0.038, 0.050), pink.lightened(0.35) if i % 2 else Color("fff2f2"), Vector3(0, rad_to_deg(a), 0), 11)
	for s: float in [-1.0, 1.0]:
		k.part = LEFT if s < 0.0 else RIGHT
		k.paint(teal, 0.25).tube([Vector3(s * 0.130, 0.560, 0.0), Vector3(s * 0.175, 0.525, 0.003), Vector3(s * 0.212, 0.475, 0.008), Vector3(s * 0.235, 0.440, 0.012)], [0.064, 0.074, 0.080, 0.082], 18)
		k.paint(GOLD, 0.6).push(Vector3(s * 0.238, 0.434, 0.012), Vector3(0, 0, s * 34)).torus(0.071, 0.014, 24, 8).pop()
		for i in 4:                                                   # Flügelfedern als Hand
			_e(k, Vector3(s * (0.262 + 0.010 * i), 0.375 - 0.014 * i, 0.054 - 0.034 * i), Vector3(0.046, 0.092 - 0.006 * i, 0.030), deep if i % 2 else pink, Vector3(8 - i * 9, 0, s * 26), 14)
	_real(k)
	for s: float in [-1.0, 1.0]:                                       # dünne Beine mit Schwimmfüßen
		k.part = Vector2(1.0 if s < 0.0 else 2.0, 6)
		k.paint(deep, 0.3).tube([Vector3(s * 0.090, 0.27, 0.0), Vector3(s * 0.094, 0.145, 0.0), Vector3(s * 0.094, 0.03, 0.0)], [0.034, 0.026, 0.026], 14)
		_e(k, Vector3(s * 0.094, 0.150, 0.0), Vector3(0.040, 0.034, 0.040), deep, Vector3.ZERO, 14)
		for i in 3:
			var a := (i - 1) * 0.46
			_e(k, Vector3(s * 0.098 + sin(a) * 0.075, 0.020, 0.030 + cos(a) * 0.060), Vector3(0.030, 0.019, 0.082), deep, Vector3(0, rad_to_deg(a), 0), 14)
		_e(k, Vector3(s * 0.098, 0.013, 0.065), Vector3(0.080, 0.012, 0.068), deep.lightened(0.15), Vector3.ZERO, 16)
	k.part = HEAD
	k.paint(Color("ffc56b"), 0.4).tube([Vector3(0, 0.815, 0.225), Vector3(0, 0.826, 0.300), Vector3(0, 0.823, 0.366)], [0.080, 0.062, 0.049], 26)      # geknickter Schnabel
	k.paint(Color("453a4a"), 0.7).tube([Vector3(0, 0.8235, 0.360), Vector3(0, 0.819, 0.386), Vector3(0, 0.800, 0.410), Vector3(0, 0.776, 0.420), Vector3(0, 0.756, 0.415)], [0.0525, 0.046, 0.036, 0.023, 0.009], 26)
	for s: float in [-1.0, 1.0]:
		_e(k, Vector3(s * 0.030, 0.866, 0.288), Vector3(0.007, 0.006, 0.014), Color("d9a58e"), Vector3.ZERO, 8)
		for i in 3:                                                   # Wimpern
			k.paint(Color("453a4a"), 0.3).tube([Vector3(s * (0.150 + 0.010 * i), 0.880 - 0.014 * i, 0.258 - 0.004 * i), Vector3(s * (0.166 + 0.017 * i), 0.896 - 0.012 * i, 0.262 - 0.006 * i), Vector3(s * (0.176 + 0.021 * i), 0.915 - 0.012 * i, 0.258 - 0.010 * i)], [0.007, 0.0055, 0.002], 7)
	k.push(Vector3(0.045, 1.078, -0.005), Vector3(-5, 0, -11))          # Zylinder mit Feder
	k.paint(teal, 0.45).lathe([Vector2(0, -0.012), Vector2(0.222, -0.012), Vector2(0.232, 0.0), Vector2(0.222, 0.010), Vector2(0.136, 0.018), Vector2(0.131, 0.13), Vector2(0.150, 0.215), Vector2(0.144, 0.230), Vector2(0, 0.236)], 40)
	k.paint(GOLD, 0.7).push(Vector3(0, 0.022, 0)).cyl(0.141, 0.044, 0.008, 36).pop()
	k.paint(RED, 0.8).push(Vector3(0.100, 0.046, 0.108)).ball(0.027, 16).pop()
	for q: Array in [[Vector3(0.115, 0.05, 0.080), 0.0, deep], [Vector3(0.130, 0.05, 0.055), -0.06, pink.lightened(0.45)]]:
		var p: Vector3 = q[0]
		k.paint(q[2], 0.15).tube([p, p + Vector3(0.062, 0.12, -0.02), p + Vector3(0.090, 0.23 + float(q[1]), -0.07), p + Vector3(0.062, 0.315 + float(q[1]), -0.13), p + Vector3(0.0, 0.34 + float(q[1]), -0.17)], [0.012, 0.040, 0.054, 0.044, 0.008], 14)
	k.pop()
	_brows(k, Color("c44f72"), 0.9)
	_done(k)


## Oskar, die lebendige Drehorgel: Messingkopf mit Glühbirne, Orgelpfeifen im Bauch, Kurbel an der Seite. Alt, weise, ein bisschen verschroben.
static func _oskar(o: Dictionary) -> void:
	var k := _fig(o, "oskar")
	var brass: Color = DRESS.oskar
	var wood := Color("a8643e")
	k.part = TORSO
	k.push(Vector3(0, 0.41, 0)).paint(RED, 0.4).rbox(Vector3(0.435, 0.375, 0.330), 0.055, 4)                 # Orgelkasten
	k.paint(wood, 0.35).push(Vector3(0, -0.185, 0)).rbox(Vector3(0.475, 0.050, 0.370), 0.02, 3).pop().push(Vector3(0, 0.185, 0)).rbox(Vector3(0.465, 0.042, 0.360), 0.018, 3).pop()
	k.paint(CREAM, 0.2).push(Vector3(0, 0.0, 0.150)).rbox(Vector3(0.330, 0.285, 0.04), 0.03, 3).pop()
	for i in 7:                                                       # Pfeifen
		var h := 0.215 - absf(i - 3) * 0.030
		k.paint(GOLD, 0.95).push(Vector3((i - 3) * 0.043, -0.118, 0.180)).cyl(0.0185, h, 0.005, 16).pop()
		k.paint(PLUM, 0.2).push(Vector3((i - 3) * 0.043, -0.068, 0.198)).rbox(Vector3(0.018, 0.013, 0.006), 0.002, 1).pop()
	k.paint(RED.darkened(0.15), 0.3).push(Vector3(0, -0.132, 0.182)).rbox(Vector3(0.320, 0.036, 0.045), 0.012, 2).pop()
	for i in 6:                                                       # Lämpchen
		k.paint(Color("ffe9a0"), 0.5, 0.9).push(Vector3((i - 2.5) * 0.072, 0.186, 0.182)).ball(0.015, 12).pop()
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.part = LEFT if s < 0.0 else RIGHT
		for i in 5:                                                   # Schlaucharme
			k.paint(brass.darkened(0.14 if i % 2 else 0.0), 0.85).push(Vector3(s * (0.198 + 0.017 * i), 0.545 - 0.032 * i, 0.004 + 0.004 * i), Vector3(0, 0, s * 42)).torus(0.040, 0.026, 24, 10).pop()
		_e(k, Vector3(s * 0.292, 0.355, 0.026), Vector3(0.066, 0.070, 0.064), CREAM, Vector3.ZERO, 20)
	_real(k)
	k.part = RIGHT                                                    # Kurbel
	k.paint(GOLD, 0.9).rod(Vector3(0.300, 0.318, 0.03), Vector3(0.395, 0.318, 0.03), 0.013, 12).rod(Vector3(0.395, 0.318, 0.03), Vector3(0.395, 0.218, 0.03), 0.013, 12)
	_e(k, Vector3(0.395, 0.318, 0.03), Vector3.ONE * 0.016, GOLD, Vector3.ZERO, 12, 0.9)
	k.paint(RED, 0.6).push(Vector3(0.420, 0.218, 0.03), Vector3(0, 0, 90)).sph(Vector3(0.028, 0.042, 0.028), 18, 12).pop()
	for s: float in [-1.0, 1.0]:                                       # Räder statt Schuhe
		k.part = Vector2(1.0 if s < 0.0 else 2.0, 6)
		k.paint(brass.darkened(0.2), 0.8).tube([Vector3(s * 0.100, 0.26, 0), Vector3(s * 0.104, 0.13, 0.0)], [0.044, 0.040], 16)
		k.paint(PLUM, 0.4).push(Vector3(s * 0.108, 0.155, 0.012)).rbox(Vector3(0.118, 0.07, 0.15), 0.03, 3).pop()
		k.push(Vector3(s * 0.108, 0.094, 0.012), Vector3(0, 0, 90))
		k.paint(wood, 0.4).torus(0.076, 0.019, 32, 10)
		k.paint(GOLD, 0.8).push(Vector3(0, -0.028, 0)).cyl(0.024, 0.056, 0.008, 18).pop()
		for i in 3:
			k.push(Vector3.ZERO, Vector3(0, i * 60, 0)).rod(Vector3(-0.072, 0, 0), Vector3(0.072, 0, 0), 0.009, 8).pop()
		k.pop()
	k.part = HEAD
	k.paint(brass.darkened(0.2), 0.8).push(Vector3(0, 0.565, 0)).cyl(0.115, 0.05, 0.01, 26).pop()
	for i in 9:                                                       # Naht aus Nieten über der Stirn
		var x := (i - 4) * 0.056
		var p := ModelsFolk.face(x / ModelsFolk.GROW, 0.74) * ModelsFolk.GROW
		_e(k, p, Vector3.ONE * 0.011, Color("fff0b8"), Vector3.ZERO, 9, 0.9)
	var plate := Vector3(0, 0.762, 0.222)                                # helle Mundplatte
	_e(k, plate, Vector3(0.150, 0.068, 0.058), Color("fff0cf"), Vector3.ZERO, 26)
	_mouth_on(k, plate, Vector3(0.150, 0.068, 0.058))
	for s: float in [-1.0, 1.0]:
		k.paint(GOLD, 0.95).push(Vector3(s * 0.285, 0.835, 0.0), Vector3(0, 0, s * -90)).lathe([Vector2(0.030, -0.03), Vector2(0.034, 0.02), Vector2(0.056, 0.07), Vector2(0.098, 0.100), Vector2(0.102, 0.092), Vector2(0.040, 0.045), Vector2(0, 0.03)], 28).pop()       # Trichterohren
		k.paint(Color("7a4630"), 0.3).tube([Vector3(s * 0.006, 0.792, 0.280), Vector3(s * 0.040, 0.802, 0.284), Vector3(s * 0.085, 0.793, 0.276), Vector3(s * 0.128, 0.785, 0.262), Vector3(s * 0.160, 0.803, 0.250), Vector3(s * 0.158, 0.826, 0.252)], [0.018, 0.025, 0.023, 0.016, 0.010, 0.003], 14)      # gezwirbelter Bart
	k.paint(GOLD, 0.95).push(Vector3(0, 1.066, 0)).cyl(0.066, 0.066, 0.012, 26).pop()
	for i in 2:
		k.push(Vector3(0, 1.092 + 0.022 * i, 0)).torus(0.064, 0.007, 26, 6).pop()
	k.paint(Color("fff0b0"), 0.5, 0.85).push(Vector3(0, 1.130, 0)).lathe([Vector2(0.040, 0), Vector2(0.050, 0.025), Vector2(0.078, 0.062), Vector2(0.092, 0.100), Vector2(0.086, 0.140), Vector2(0.060, 0.172), Vector2(0.026, 0.188), Vector2(0, 0.190)], 30).pop()
	_brows(k, Color("7a4630"), 1.7, 0.006)
	_done(k)
