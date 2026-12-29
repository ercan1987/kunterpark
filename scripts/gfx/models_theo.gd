class_name ModelsTheo
extends RefCounted
## Theo, der Fuchs von der Kasse, hilft dem Parkchef. Körper und Gesicht wie bei den Gästen, dadurch kann er alle Gefühle und Gesten. Rumpf und Arme in den alten Maßen (fit rückt sie zurecht), Kopf und Beine gleich in den echten.

const F := preload("res://scripts/gfx/models_film.gd")
const HEAD := Vector2(5, 6)
const TORSO := Vector2(0, 6)
const LEFT := Vector2(3, 6)
const RIGHT := Vector2(4, 6)
const RED := Color("df4a3a")
const GOLD := Color("f7c64c")
const CREAM := Color("fff3d6")
const PLUM := Color("6b3a5e")
const FUR := Color("e8823a")


static func add(o: Dictionary) -> void:
	_theo(o)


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


## Rote Livree, goldene Knöpfe, Schaffnermütze, buschiger Schwanz. Pfiffig, herzlich, immer auf Zack.
static func _theo(o: Dictionary) -> void:
	var k := _fig(o, "theo")
	var fur := FUR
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
	_e(k, Vector3(0, 0.818, 0.312), Vector3(0.032, 0.023, 0.022), Color("33222a"), Vector3.ZERO, 16, 0.8)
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
	k.paint(GOLD, 0.8).push(Vector3(0, 0.058, 0.186), Vector3(72, 0, 0)).lathe([Vector2(0.038, -0.010), Vector2(0.038, 0.008), Vector2(0.026, 0.016), Vector2(0, 0.017)], 18).pop()
	k.paint(RED, 0.8).push(Vector3(0, 0.062, 0.200)).ball(0.014, 10).pop().pop()
	_brows(k, dark, 1.2)
	_done(k)
