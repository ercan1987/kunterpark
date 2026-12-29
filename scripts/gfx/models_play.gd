class_name ModelsPlay
extends RefCounted
## Alles fürs Abenteuer im Besuchermodus: Roller, Funken, goldene Fahrkarten, Ringe, Truhe, Spuren und Spielgeräte.

const M := preload("res://scripts/gfx/models.gd")


static func add(o: Dictionary) -> void:
	for n in 2:
		o["play_scooter%d" % n] = _scooter(n == 1)
	var k := MeshKit.new()
	k.paint(Color("ffd23f"), 0.8, 0.6).prism(MeshKit.star(5, 0.21, 0.1), 0.09)
	o["play_spark"] = k
	k = MeshKit.new()
	k.paint(Color("ff8ac5"), 0.8, 0.6).prism(MeshKit.star(5, 0.21, 0.1), 0.09)
	o["play_spark2"] = k
	for i in 2:                            # Fangsterne beim Mitfahren, mit hellem Rand
		k = MeshKit.new()
		k.paint(Color("fffdf8"), 0.5).push(Vector3(0, 0, -0.05)).prism(MeshKit.star(5, 0.4, 0.21), 0.03).pop()
		k.paint([Color("ffc21f"), Color("ff6fb5")][i], 0.5).prism(MeshKit.star(5, 0.31, 0.15), 0.05)
		for s: float in [-1.0, 1.0]:
			k.paint(Color("41305e"), 0.5).push(Vector3(s * 0.07, 0.03, 0.03)).ball(0.026, 8).pop()
		o["play_star%d" % i] = k
	o["play_gem"] = _gem()
	k = MeshKit.new()
	k.paint(Color("ff9f45"), 0.5, 0.3).push(Vector3.ZERO, Vector3(-90, 0, 0)).prism(PackedVector2Array([Vector2(-0.10, 0.3), Vector2(-0.10, -0.02), Vector2(-0.26, -0.02), Vector2(0, -0.34), Vector2(0.26, -0.02), Vector2(0.10, -0.02), Vector2(0.10, 0.3)]), 0.1).pop()
	o["play_arrow"] = k
	k = MeshKit.new()
	k.push(Vector3(0, 1.35, 0), Vector3(90, 0, 0)).torus(1.3, 0.11, 36, 9, [Color("ff6b8b"), Color("fffdf8"), Color("4aa8f0"), Color("fffdf8")]).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("ffc93c"), 0.4).push(Vector3(s * 1.3, 0, 0)).cyl(0.22, 0.12, 0.03, 14).pop().rod(Vector3(s * 1.3, 0.1, 0), Vector3(s * 1.3, 1.35, 0), 0.05, 8)
	k.paint(Color("ffc93c"), 0.7).push(Vector3(0, 2.75, 0)).prism(MeshKit.star(5, 0.24, 0.11), 0.1).pop()
	o["play_ring"] = k
	k = MeshKit.new()                      # Ballonstrauß zum Fliegen
	for i in 7:
		var a := i * 2.4
		var q := Vector3(cos(a) * 0.38 * float(i > 0), 1.95 + (i % 3) * 0.24, sin(a) * 0.38 * float(i > 0))
		k.paint(Color("fffdf8"), 0.3).rod(Vector3(0, 0.98, 0.06), q, 0.006, 4)
		k.paint([M.RED, M.SUN, M.SKY, M.LEAF, M.LILAC, M.PINK, M.ORANGE][i], 0.9, 0.05).push(q + Vector3(0, 0.27, 0)).sph(Vector3(0.24, 0.29, 0.24), 16, 11).pop()
	o["play_bunch"] = k
	o["play_chest"] = _chest(false)
	o["play_lid"] = _chest(true)
	k = MeshKit.new()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.13, 0.012, s * 0.16), Vector3(0, s * -6, 0))
		k.paint(Color("8a5cd6"), 0.3, 0.35).sph(Vector3(0.085, 0.012, 0.13), 12, 4)
		for i in 3:
			k.push(Vector3((i - 1) * 0.062, 0, 0.165 - absf(i - 1) * 0.02)).sph(Vector3(0.032, 0.011, 0.038), 8, 4).pop()
		k.pop()
	o["play_print"] = k
	_grounds(o)


static func _scooter(gold: bool) -> MeshKit:
	var k := MeshKit.new()
	var c := Color("ffcf4a") if gold else Color("4aa8f0")
	k.paint(c, 0.6).push(Vector3(0, 0.13, 0.02)).rbox(Vector3(0.2, 0.05, 0.62), 0.02, 2).pop()
	k.paint(Color("443a4a"), 0.2).push(Vector3(0, 0.158, -0.02)).rbox(Vector3(0.15, 0.012, 0.44), 0.005, 1).pop()
	for z: float in [-0.34, 0.42]:
		k.paint(Color("443a4a"), 0.3).push(Vector3(0, 0.09, z), Vector3(0, 0, 90)).torus(0.065, 0.028, 18, 8).pop()
		k.paint(Color("fffdf8"), 0.5).push(Vector3(0, 0.09, z), Vector3(0, 0, 90)).push(Vector3(0, -0.022, 0)).cyl(0.045, 0.044, 0.008, 12).pop().pop()
	k.paint(Color("ff6b8b"), 0.5).push(Vector3(0, 0.17, 0.42)).sph(Vector3(0.05, 0.05, 0.11), 10, 6).pop()
	k.paint(Color("f4f1ea"), 0.7).rod(Vector3(0, 0.12, 0.42), Vector3(0, 0.62, 0.31), 0.026, 10)
	k.rod(Vector3(-0.23, 0.62, 0.31), Vector3(0.23, 0.62, 0.31), 0.022, 8)
	for s: float in [-1.0, 1.0]:
		k.paint(Color("ff6b8b"), 0.4).rod(Vector3(s * 0.15, 0.62, 0.31), Vector3(s * 0.25, 0.62, 0.31), 0.033, 10)
		for i in 4:                            # bunte Bänder an den Griffen
			k.paint([M.SUN, M.SKY, M.LEAF, M.LILAC][i], 0.4, 0.1).rod(Vector3(s * 0.25, 0.62, 0.31), Vector3(s * (0.29 + i * 0.012), 0.5 - i * 0.015, 0.24 - i * 0.03), 0.008, 4)
	k.paint(M.SUN, 0.7, 0.4).push(Vector3(0, 0.55, 0.35)).ball(0.045, 10).pop()
	return k


## Goldene Fahrkarte zum Sammeln: Abreißkante, Stern in der Mitte, violette Bänder
static func _gem() -> MeshKit:
	var k := MeshKit.new()
	var g := Color("ffc93c")
	k.push(Vector3(0, 0.36, 0), Vector3(0, 0, -14))
	var p := PackedVector2Array()
	for s: Array in [[-0.33, -0.19, 0.33, -0.19, 1.0], [0.33, -0.19, 0.33, 0.19, 0.0], [0.33, 0.19, -0.33, 0.19, 1.0], [-0.33, 0.19, -0.33, -0.19, 0.0]]:
		var a := Vector2(s[0], s[1])
		var b := Vector2(s[2], s[3])
		if s[4] > 0.5:
			p.append(a + (b - a) * 0.06)
			p.append(b - (b - a) * 0.06)
		else:                                   # Zacken an den kurzen Seiten
			for i in 6:
				p.append(a.lerp(b, (i + 0.5) / 6.0) + Vector2(signf(a.x) * (0.03 if i % 2 else 0.0), 0))
	k.paint(g, 0.9, 0.35).prism(p, 0.05)
	for z: float in [-1.0, 1.0]:
		k.paint(Color("fff1b8"), 0.8, 0.4).push(Vector3(0, 0, z * 0.027)).rbox(Vector3(0.50, 0.27, 0.012), 0.005, 1).pop()
		k.paint(Color("d9483a"), 0.6, 0.15)
		var star := PackedVector2Array()
		for i in 10:
			var w := i * TAU / 10.0 + PI * 0.5
			star.append(Vector2(cos(w), sin(w)) * (0.105 if i % 2 == 0 else 0.046))
		k.push(Vector3(0, 0, z * 0.034)).prism(star, 0.016).pop()
		for s: float in [-1.0, 1.0]:
			k.push(Vector3(s * 0.185, 0, z * 0.034)).rbox(Vector3(0.022, 0.21, 0.012), 0.004, 1).pop()
	k.pop()
	k.paint(Color("8a5cd6"), 0.5).cyl(0.20, 0.06, 0.02, 18)
	return k


static func _chest(lid: bool) -> MeshKit:
	var k := MeshKit.new()
	var w := Color("a86a3c")
	var g := Color("ffc93c")
	if not lid:
		k.paint(w, 0.3).push(Vector3(0, 0.24, 0)).rbox(Vector3(0.9, 0.46, 0.58), 0.05, 2).pop()
		for x: float in [-0.32, 0.32]:
			k.paint(g, 0.7).push(Vector3(x, 0.24, 0)).rbox(Vector3(0.09, 0.48, 0.61), 0.02, 1).pop()
		k.paint(g, 0.8, 0.5).push(Vector3(0, 0.45, 0)).sph(Vector3(0.38, 0.1, 0.23), 14, 6).pop()
		for i in 7:
			var a := i * 2.4
			k.paint([g, M.RED, M.SKY, M.LEAF][i % 4], 0.9, 0.4).push(Vector3(cos(a) * 0.24, 0.52, sin(a) * 0.12)).ball(0.055, 8).pop()
	else:
		# Scharnier liegt im Ursprung (hinten oben)
		k.push(Vector3(0, 0.0, 0.29), Vector3(0, 0, 90))
		var p := PackedVector2Array()
		for i in 9:
			var a := PI * i / 8.0
			p.push_back(Vector2(sin(a) * 0.24, cos(a) * 0.29))
		k.pop()
		k.push(Vector3(0, 0.0, 0.29), Vector3(0, 90, 0))
		var q := PackedVector2Array()
		for i in 9:
			var a := PI * i / 8.0
			q.push_back(Vector2(cos(a) * 0.29, sin(a) * 0.24))
		k.paint(w, 0.3).prism(q, 0.9)
		k.pop()
		for x: float in [-0.32, 0.32]:
			var q2 := PackedVector2Array()
			for i in 9:
				var a := PI * i / 8.0
				q2.push_back(Vector2(cos(a) * 0.305, sin(a) * 0.255))
			k.paint(g, 0.7).push(Vector3(x, 0.0, 0.29), Vector3(0, 90, 0)).prism(q2, 0.09).pop()
		k.paint(g, 0.8).push(Vector3(0, 0.02, 0.6)).rbox(Vector3(0.14, 0.16, 0.05), 0.02, 1).pop()
	return k


## Spielgeräte zum Bauen
static func _grounds(o: Dictionary) -> void:
	# Trampolin
	var k := MeshKit.new()
	for i in 6:
		var a := TAU * i / 6.0
		k.paint(Color("8a5cd6"), 0.5).rod(Vector3(cos(a) * 0.88, 0, sin(a) * 0.88), Vector3(cos(a) * 0.86, 0.46, sin(a) * 0.86), 0.05, 8)
	k.push(Vector3(0, 0.47, 0)).torus(0.88, 0.085, 36, 10, [Color("ff6b8b"), Color("fffdf8"), Color("ffc93c"), Color("4aa8f0"), Color("fffdf8"), Color("63c74f")]).pop()
	k.paint(Color("4c4666"), 0.4).push(Vector3(0, 0.45, 0)).cyl(0.82, 0.025, 0.008, 32).pop()
	k.paint(Color("ffc93c"), 0.5, 0.15).push(Vector3(0, 0.485, 0), Vector3(90, 0, 0)).prism(MeshKit.star(5, 0.42, 0.2), 0.012).pop()
	o["deco_trampoline"] = k
	# Hüpfklavier: acht bunte Tasten, vier Meter lang
	k = MeshKit.new()
	k.paint(Color("574a94"), 0.4).push(Vector3(0, 0.05, 0)).rbox(Vector3(3.96, 0.1, 1.86), 0.04, 2).pop()
	for i in 8:
		k.paint([M.RED, M.ORANGE, M.SUN, M.LEAF, Color("4fd8b8"), M.SKY, M.LILAC, M.PINK][i], 0.6, 0.08).push(Vector3(-1.68 + i * 0.48, 0.12, 0.05)).rbox(Vector3(0.44, 0.07, 1.6), 0.03, 2).pop()
	k.paint(Color("fffdf8"), 0.5)
	for x: float in [-1.7, 1.7]:
		k.push(Vector3(x, 0.55, -0.86), Vector3(0, 0, 0)).ball(0.16, 12).pop()
		k.rod(Vector3(x + 0.13, 0.55, -0.86), Vector3(x + 0.13, 1.05, -0.86), 0.03, 6)
		k.push(Vector3(x + 0.2, 1.0, -0.86), Vector3(0, 0, -30)).sph(Vector3(0.12, 0.05, 0.04), 8, 5).pop()
		k.rod(Vector3(x, 0.08, -0.86), Vector3(x, 0.45, -0.86), 0.035, 6)
	o["deco_piano"] = k
	# Wasserspielplatz: Blume, Frosch und Düsen im Boden
	k = MeshKit.new()
	k.paint(Color("6fc6e8"), 0.8, 0.1).push(Vector3(0, 0.02, 0)).cyl(1.86, 0.05, 0.02, 40).pop()
	k.paint(Color("fffdf8"), 0.4).push(Vector3(0, 0.05, 0)).torus(1.84, 0.075, 44, 8).pop()
	for i in 6:
		var a := TAU * i / 6.0
		k.paint([M.CORAL, M.SUN, M.LILAC][i % 3], 0.6).push(Vector3(cos(a) * 1.15, 0.06, sin(a) * 1.15)).cyl(0.17, 0.05, 0.02, 14).pop()
		k.paint(Color("443a4a"), 0.4).push(Vector3(cos(a) * 1.15, 0.1, sin(a) * 1.15)).cyl(0.05, 0.02, 0.004, 8).pop()
	k.paint(M.LEAF, 0.4).rod(Vector3.ZERO, Vector3(0, 1.5, 0), 0.08, 10)
	for i in 7:
		var a := TAU * i / 7.0
		k.paint(M.PINK, 0.5).push(Vector3(cos(a) * 0.36, 1.62, sin(a) * 0.36), Vector3(0, rad_to_deg(-a), 14)).sph(Vector3(0.26, 0.05, 0.15), 12, 6).pop()
	k.paint(M.SUN, 0.6, 0.2).push(Vector3(0, 1.64, 0)).sph(Vector3(0.2, 0.12, 0.2), 14, 8).pop()
	o["deco_spray"] = k
