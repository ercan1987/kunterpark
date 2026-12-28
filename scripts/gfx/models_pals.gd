class_name ModelsPals
extends RefCounted
## Baut die Sammelfiguren aus der Tabelle PalList.L. Jede ist etwa 1 m hoch und schaut nach +Z.

const M := preload("res://scripts/gfx/models.gd")


static func all(o: Dictionary) -> void:
	for i in PalList.L.size():
		o["pal_%02d" % i] = one(i)
	for t in 3:
		var c := Color(PalList.CAPS[t][1])
		var k := MeshKit.new()       # Kapsel: untere Hälfte farbig, obere durchsichtig wirkend
		k.paint(c, 0.8).lathe([Vector2(0, -0.5), Vector2(0.3, -0.42), Vector2(0.47, -0.2), Vector2(0.5, 0.0), Vector2(0, 0.0)], 22)
		k.paint(Color("fbfbff"), 0.6).push(Vector3.ZERO).cyl(0.52, 0.07, 0.02, 22).pop()
		o["cap_%d_a" % t] = k
		k = MeshKit.new()
		k.paint(c.lightened(0.55), 1.0, 0.15).lathe([Vector2(0.5, 0.05), Vector2(0.47, 0.24), Vector2(0.3, 0.44), Vector2(0, 0.52)], 22)
		k.paint(Color.WHITE, 1.0, 0.6).push(Vector3(-0.2, 0.33, 0.24)).sph(Vector3(0.09, 0.07, 0.04), 9, 6).pop()
		o["cap_%d_b" % t] = k


static func one(i: int) -> MeshKit:
	var d: Array = PalList.L[i]
	var body := Color(d[1])
	var belly := Color(d[2])
	var rare := PalList.rarity(i)
	var gloss := [0.25, 0.35, 0.55, 0.8, 0.8][rare] as float
	var glow := [0.0, 0.0, 0.05, 0.12, 0.2][rare] as float
	var r: Vector3 = [Vector3(0.46, 0.44, 0.42), Vector3(0.37, 0.54, 0.35), Vector3(0.56, 0.40, 0.44), Vector3(0.44, 0.46, 0.42)][d[3]]
	var c := Vector3(0, r.y + 0.1, 0)
	var top := c.y + r.y
	var k := MeshKit.new()
	k.paint(body, gloss, glow).push(c).sph(r, 26, 18).pop()
	if d[3] == 3:
		k.push(Vector3(0, top - 0.12, 0)).cyl(0.3, 0.42, 0.02, 18, 0.03).pop()
		top += 0.22
	k.paint(belly, 0.25).push(c + Vector3(0, -0.07, r.z * 0.22)).sph(Vector3(r.x * 0.72, r.y * 0.72, r.z * 0.84), 22, 14).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(body.darkened(0.22), gloss).push(Vector3(s * r.x * 0.45, 0.07, 0.1)).sph(Vector3(0.14, 0.08, 0.19), 12, 8).pop()
		if d[6] != "arms":
			k.paint(body.darkened(0.08), gloss).push(c + Vector3(s * r.x * 0.98, -0.04, 0.06), Vector3(0, 0, s * 28)).sph(Vector3(0.08, 0.17, 0.09), 10, 8).pop()
	# Gesicht
	var ey := c.y + r.y * 0.26
	var fz := r.z * 0.9
	if d[4] != "eyes":
		match int(d[5]):
			1: M.eye(k, Vector3(0, ey, fz * 0.93), 0.17)
			2:
				for s: float in [-1.0, 1.0]:
					M.eye(k, Vector3(s * 0.155, ey, fz * 0.9), 0.115, Vector3(-s * 0.12, 0, 1))
			3:
				for e: Array in [[-0.2, 0.0, 0.09], [0.0, 0.1, 0.11], [0.2, 0.0, 0.09]]:
					M.eye(k, Vector3(e[0], ey + e[1], fz * 0.9), e[2])
	else:
		for s: float in [-1.0, 1.0]:
			k.paint(body, gloss).push(Vector3(s * 0.2, top - 0.02, 0.06)).ball(0.15, 14).pop()
			M.eye(k, Vector3(s * 0.2, top + 0.03, 0.15), 0.11)
	for s: float in [-1.0, 1.0]:
		k.paint(Color("ff8fa8"), 0.2).push(Vector3(s * r.x * 0.62, ey - 0.13, fz * 0.74)).sph(Vector3(0.07, 0.045, 0.04), 9, 6).pop()
	match str(d[6]):
		"beak": k.paint(Color("ff9a2e"), 0.5).push(Vector3(0, ey - 0.13, fz * 1.0)).sph(Vector3(0.15, 0.06, 0.13), 14, 8).pop()
		"snout":
			k.paint(body.darkened(0.12), 0.4).push(Vector3(0, ey - 0.12, fz * 0.98)).sph(Vector3(0.13, 0.09, 0.08), 14, 8).pop()
			for s: float in [-1.0, 1.0]:
				k.paint(body.darkened(0.45), 0.3).push(Vector3(s * 0.045, ey - 0.12, fz * 0.98 + 0.08)).ball(0.022, 7).pop()
		"teeth":
			M.smile(k, Vector3(0, ey - 0.2, fz * 0.99), 0.17, 0.026)
			for s: float in [-1.0, 1.0]:
				k.paint(Color.WHITE, 0.6).push(Vector3(s * 0.08, ey - 0.19, fz * 1.0), Vector3(180, 0, 0)).cyl(0.03, 0.08, 0.005, 7, 0.004).pop()
		_: M.smile(k, Vector3(0, ey - 0.19, fz * 0.99), 0.1, 0.022)
	match str(d[6]):
		"tail": k.paint(body.darkened(0.15), gloss).push(Vector3(0, 0.34, -r.z - 0.12), Vector3(-30, 0, 0)).sph(Vector3(0.2, 0.05, 0.2), 14, 8).pop()
		"shell":
			k.paint(belly.lerp(body, 0.4), 0.5).push(Vector3(0, c.y + 0.02, -r.z * 0.62)).sph(Vector3(r.x * 0.9, r.y * 0.85, 0.28), 20, 12).pop()
			for j in 5:
				k.paint(body.darkened(0.25), 0.4).push(Vector3(cos(j * 1.256) * 0.2, c.y + sin(j * 1.256) * 0.2, -r.z * 0.62 - 0.24)).ball(0.07, 8).pop()
		"patch": k.paint(belly.darkened(0.25), 0.1).push(c + Vector3(r.x * 0.5, r.y * 0.5, r.z * 0.45), Vector3(-35, 40, 0)).rbox(Vector3(0.2, 0.2, 0.05), 0.02, 1).pop()
		"arms":
			for s: float in [-1.0, 1.0]:
				k.paint(body, gloss, glow).tube([c + Vector3(s * r.x * 0.9, 0, 0.05), c + Vector3(s * (r.x + 0.2), 0.02, 0.08), c + Vector3(s * (r.x + 0.2), 0.26, 0.1)], [0.1, 0.13, 0.08], 10)
				k.push(c + Vector3(s * (r.x + 0.19), 0.33, 0.1)).ball(0.11, 12).pop()
		"star": k.paint(Color("ffd23f"), 0.8, 0.35).push(c + Vector3(0, -0.12, r.z * 1.04)).prism(MeshKit.star(5, 0.14, 0.065), 0.05).pop()
		"wings":
			for s: float in [-1.0, 1.0]:
				k.paint(Color.WHITE.lerp(belly, 0.35), 0.5, 0.15)
				for j in 3:
					k.push(c + Vector3(s * (r.x + 0.12 + j * 0.03), 0.16 - j * 0.13, -0.16), Vector3(0, s * -25, s * (-52 + j * 26))).sph(Vector3(0.08, 0.27 - j * 0.05, 0.035), 12, 8).pop()
		"dots":
			for j in 7:
				var a := j * 2.4
				var v := Vector3(cos(a) * 0.75, sin(a * 1.7) * 0.6, -0.35 + 0.1 * (j % 3))
				var n := v.normalized()
				k.paint(Color("30304a") if body.get_luminance() > 0.35 else belly, 0.3).push(c + Vector3(n.x * r.x, n.y * r.y, n.z * r.z)).ball(0.065, 8).pop()
		"cape":
			k.paint(Color("e8384f"), 0.3).push(Vector3(0, c.y - 0.02, -r.z * 0.95), Vector3(12, 0, 0)).rbox(Vector3(r.x * 1.7, r.y * 1.6, 0.06), 0.03, 2).pop()
			k.paint(Color("ffc832"), 0.8).push(Vector3(0, c.y + r.y * 0.62, 0)).torus(r.x * 0.78, 0.045, 22, 7).pop()
		"orbit": k.paint(Color("ffd86a"), 0.8, 0.2).push(c, Vector3(18, 0, 12)).torus(r.x + 0.2, 0.035, 30, 7).pop()
	_top(k, str(d[4]), top, body, belly, gloss, r)
	return k


static func _top(k: MeshKit, kind: String, y: float, body: Color, belly: Color, gloss: float, r: Vector3) -> void:
	var gold := Color("ffc832")
	match kind:
		"tuft":
			for j in 3:
				k.paint(body.darkened(0.1), gloss).push(Vector3((j - 1) * 0.07, y + 0.05, 0), Vector3(0, 0, (1 - j) * 28)).sph(Vector3(0.045, 0.13, 0.045), 9, 7).pop()
		"hair":
			for j in 9:
				var a := j * 0.7
				k.paint(body.darkened(0.2), 0.2).tube([Vector3(cos(a) * 0.1, y - 0.05, sin(a) * 0.1), Vector3(cos(a) * 0.24, y + 0.12, sin(a) * 0.22), Vector3(cos(a + 0.6) * 0.36, y + 0.06, sin(a + 0.6) * 0.3)], [0.035, 0.03, 0.012], 6)
		"ears":
			for s: float in [-1.0, 1.0]:
				k.paint(body, gloss).push(Vector3(s * 0.2, y + 0.08, 0), Vector3(0, 0, s * -16)).sph(Vector3(0.09, 0.22, 0.06), 12, 8).pop()
				k.paint(belly, 0.2).push(Vector3(s * 0.2, y + 0.08, 0.035), Vector3(0, 0, s * -16)).sph(Vector3(0.05, 0.15, 0.04), 10, 7).pop()
		"pig":
			for s: float in [-1.0, 1.0]:
				k.paint(body.darkened(0.1), gloss).push(Vector3(s * 0.26, y - 0.02, 0.05), Vector3(25, 0, s * -30)).cyl(0.11, 0.17, 0.02, 10, 0.02).pop()
		"horns":
			for s: float in [-1.0, 1.0]:
				k.paint(Color("fff0d0"), 0.5).tube([Vector3(s * 0.2, y - 0.07, 0), Vector3(s * 0.3, y + 0.1, 0), Vector3(s * 0.25, y + 0.26, 0.02)], [0.075, 0.055, 0.012], 8)
		"antenna":
			for s: float in [-1.0, 1.0]:
				k.paint(body.darkened(0.3), 0.4).rod(Vector3(s * 0.1, y - 0.04, 0), Vector3(s * 0.2, y + 0.24, 0), 0.02, 6)
				k.paint(gold, 0.8, 0.5).push(Vector3(s * 0.2, y + 0.27, 0)).ball(0.065, 10).pop()
		"leaf":
			k.paint(Color("3fae4a"), 0.3).rod(Vector3(0, y - 0.04, 0), Vector3(0, y + 0.14, 0), 0.022, 6)
			for j in 4:
				var a := j * TAU / 4.0 + 0.78
				k.paint(Color("58cc5a"), 0.4).push(Vector3(cos(a) * 0.11, y + 0.19, sin(a) * 0.11)).sph(Vector3(0.1, 0.04, 0.1), 10, 6).pop()
		"fin": k.paint(body.darkened(0.15), gloss).push(Vector3(0, y + 0.04, -0.03)).sph(Vector3(0.03, 0.2, 0.17), 12, 8).pop()
		"bow":
			for s: float in [-1.0, 1.0]:
				k.paint(Color("ff4f7b"), 0.5).push(Vector3(s * 0.12, y + 0.03, 0.05), Vector3(0, 0, s * 20)).sph(Vector3(0.12, 0.08, 0.05), 11, 7).pop()
			k.push(Vector3(0, y + 0.03, 0.06)).ball(0.055, 9).pop()
		"cap":
			k.paint(Color.WHITE, 0.4).push(Vector3(0, y - 0.05, 0)).cyl(0.24, 0.16, 0.05, 20).pop()
			k.paint(Color("27346b"), 0.5).push(Vector3(0, y - 0.05, 0.05)).cyl(0.255, 0.06, 0.02, 20).pop()
			k.push(Vector3(0, y - 0.04, 0.24)).sph(Vector3(0.16, 0.025, 0.11), 12, 6).pop()
			k.paint(gold, 0.9).push(Vector3(0, y + 0.04, 0.24)).prism(MeshKit.star(5, 0.06, 0.03), 0.03).pop()
		"crown":
			k.paint(gold, 0.9, 0.2).push(Vector3(0, y - 0.06, 0)).cyl(0.22, 0.13, 0.02, 20).pop()
			for j in 6:
				var a := j * TAU / 6.0
				k.paint(gold, 0.9, 0.2).push(Vector3(cos(a) * 0.19, y + 0.05, sin(a) * 0.19)).cyl(0.05, 0.15, 0.005, 7, 0.006).pop()
				k.paint([Color("ff4f7b"), Color("4aa8f0")][j % 2], 0.9, 0.4).push(Vector3(cos(a) * 0.19, y + 0.21, sin(a) * 0.19)).ball(0.035, 8).pop()
		"lid":
			k.paint(Color("e8edf6"), 0.9).push(Vector3(0, y - 0.06, 0)).cyl(0.26, 0.06, 0.02, 22).pop()
			k.push(Vector3(0.05, y + 0.02, 0), Vector3(-20, 0, 0)).torus(0.07, 0.018, 14, 6).pop()
		"band":
			k.paint(Color("ff4f5e"), 0.4).push(Vector3(0, y - r.y * 0.36, 0)).torus(r.x * 0.84, 0.05, 24, 7).pop()
			k.paint(body.darkened(0.3), 0.3)
			for j in 4:
				k.push(Vector3((j - 1.5) * 0.08, y + 0.03, 0)).sph(Vector3(0.04, 0.1, 0.04), 8, 6).pop()
		"helmet":
			k.paint(Color("ffc93c"), 0.7).push(Vector3(0, y - 0.13, 0)).lathe([Vector2(0.36, 0), Vector2(0.31, 0.02), Vector2(0.27, 0.16), Vector2(0.13, 0.25), Vector2(0, 0.27)], 20).pop()
		"mohawk":
			for j in 5:
				k.paint(belly.lerp(Color("ff5aa0"), 0.6), 0.4).push(Vector3(0, y + 0.05 - absf(j - 1.5) * 0.045, 0.2 - j * 0.12)).sph(Vector3(0.05, 0.17, 0.09), 9, 7).pop()
		"humps":
			for s: float in [-1.0, 1.0]:
				k.paint(body, gloss).push(Vector3(s * 0.22, y + 0.02, -0.06)).sph(Vector3(0.17, 0.2, 0.17), 14, 9).pop()
		"unicorn":
			k.paint(Color("ffe38a"), 0.9, 0.35).push(Vector3(0, y - 0.05, 0.14), Vector3(18, 0, 0)).cyl(0.07, 0.4, 0.005, 12, 0.006).pop()
			for j in 5:
				k.paint([Color("ff8ac5"), Color("ffd23f"), Color("7edc8a"), Color("6ac8ff"), Color("b388ff")][j], 0.5).push(Vector3(0, y + 0.03 - j * 0.06, -0.08 - j * 0.07)).sph(Vector3(0.09, 0.12, 0.1), 10, 7).pop()
		"ring": k.paint(Color("ff4f5e"), 0.6).push(Vector3(0, y + 0.02, 0), Vector3(12, 0, 8)).torus(0.24, 0.06, 24, 8).pop()
		"sprinkles":
			k.paint(Color("ff8ac5"), 0.7).push(Vector3(0, y - 0.1, 0)).sph(Vector3(r.x * 0.72, 0.13, r.z * 0.72), 20, 8).pop()
			for j in 14:
				var a := j * 2.4
				k.paint([Color.WHITE, gold, Color("6ac8ff"), Color("7edc8a")][j % 4], 0.5).push(Vector3(cos(a) * (0.05 + j * 0.018), y + 0.02 - j * 0.004, sin(a) * (0.05 + j * 0.017)), Vector3(0, j * 50, 90)).cyl(0.014, 0.06, 0.004, 5).pop()
		"orbit":
			k.paint(Color("ffd86a"), 0.8, 0.2).push(Vector3(0, y - r.y, 0), Vector3(16, 0, 14)).torus(r.x + 0.17, 0.045, 32, 7).pop()
			k.push(Vector3(r.x + 0.17, y - r.y + 0.14, 0)).ball(0.08, 10).pop()
		"halo": k.paint(Color("ffe98a"), 0.9, 0.8).push(Vector3(0, y + 0.17, 0), Vector3(10, 0, 0)).torus(0.2, 0.035, 24, 7).pop()
		"flame":
			for e: Array in [[0.0, 0.34, Color("ff6a2c")], [-0.1, 0.2, Color("ffa93c")], [0.1, 0.2, Color("ffa93c")]]:
				k.paint(e[2], 0.5, 0.5).push(Vector3(e[0], y - 0.05, -0.02)).cyl(0.09, e[1], 0.01, 10, 0.006).pop()
		"star": k.paint(Color("ffd23f"), 0.8, 0.6).push(Vector3(0, y + 0.18, 0)).prism(MeshKit.star(5, 0.22, 0.1), 0.09).pop()
		"sun":
			for j in 11:
				var a := j * TAU / 11.0
				k.paint(Color("ff9a1c") if j % 2 else gold, 0.7, 0.4).push(Vector3(cos(a) * r.x * 1.02, y - r.y + sin(a) * r.y * 1.05, -0.08), Vector3(0, 0, rad_to_deg(a) - 90)).cyl(0.085, 0.26, 0.01, 7, 0.006).pop()
		"rainbow":
			for j in 5:
				var pts := []
				for q in 11:
					var a := PI * q / 10.0
					pts.push_back(Vector3(cos(a) * (0.36 - j * 0.05), y - 0.08 + sin(a) * (0.36 - j * 0.05), -0.05))
				k.paint([Color("ff5a5a"), Color("ffb03c"), Color("ffe84a"), Color("5ad07a"), Color("5aa8ff")][j], 0.6, 0.35).tube(pts, 0.03, 7)
			for s: float in [-1.0, 1.0]:
				k.paint(Color.WHITE, 0.3, 0.1).push(Vector3(s * 0.27, y - 0.05, -0.03)).ball(0.1, 10).pop()
