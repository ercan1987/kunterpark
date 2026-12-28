class_name ModelsWildDesert
extends RefCounted
## Große Wüste: Riesendünen, Tafelberge, Felsbögen, Kakteenwald, Oase mit Palmen, Sphinx, Obelisken, Riesenskelett.

const W := preload("res://scripts/gfx/models_wild.gd")
const M := preload("res://scripts/gfx/models.gd")
const J := preload("res://scripts/gfx/models_wild_jungle.gd")
const D0 := Color("c98a52")          ## Sand im Schatten
const D1 := Color("e0ab68")
const D2 := Color("f4cd8c")
const R0 := Color("9c4a34")          ## roter Fels
const R1 := Color("cf7447")
const R2 := Color("eba56a")
const CAC := Color("4a7d5c")
const CAC2 := Color("8db77a")
const BONE := Color("f7ecd2")
const LIME := Color("e6c48c")


static func add(o: Dictionary) -> void:
	var was := MeshKit.recolor
	MeshKit.recolor = false
	for i in 2:
		o["wild_desert_ripple%d" % i] = _ripple(i)
	o["wild_desert_berm"] = _berm()
	o["wild_desert_saguaro"] = _saguaro()
	o["wild_desert_barrel"] = _barrel()
	o["wild_desert_pear"] = _pear()
	o["wild_desert_grass"] = _grass()
	o["wild_desert_aloe"] = _aloe()
	o["wild_desert_stone"] = _stone()
	o["wild_desert_skull"] = _skull()
	o["wild_desert_ribs"] = _ribs()
	o["wild_desert_jar"] = _jar()
	o["wild_desert_palm"] = J._palm(6.6, 11, 2.9)
	o["wild_desert_oasis"] = _oasis()
	o["wild_desert_sphinx"] = _sphinx()
	o["wild_desert_obelisk"] = _obelisk()
	o["wild_desert_arch"] = _arch()
	o["wild_desert_hoodoo"] = _hoodoo()
	for i in 2:
		o["wild_desert_butte%d" % i] = _butte(i)
	o["wild_desert_dune"] = _dune()
	o["wild_desert_cliff"] = _pyramids()
	o["wild_desert_vulture"] = _vulture()
	o["wild_desert_camels"] = _camels()
	MeshKit.recolor = was


static func _sandy(p: Vector3, n: Vector3, fine := 1.0) -> Color:
	var l := clampf(n.dot(Vector3(-0.50, 0.72, -0.48)), 0.0, 1.0)
	var rip := 0.5 + 0.5 * sin(p.x * 1.1 * fine + p.z * 2.6 * fine + 1.6 * sin(p.x * 0.35 * fine))
	return D0.lerp(D1, smoothstep(0.05, 0.55, l)).lerp(D2, smoothstep(0.50, 0.92, l) * (0.82 + 0.18 * rip))


static func _ripple(kind: int) -> MeshKit:         ## kleine Sichel- und Langdüne
	var k := MeshKit.new()
	var r := [Vector2(2.6, 2.1), Vector2(3.1, 1.6)][kind] as Vector2
	W.hill(k, r, 7, 20, func(x: float, z: float) -> float:
		var a := x / r.x
		var b := z / r.y
		var q := a * a + b * b
		var ridge := b - ([0.45 * a * a - 0.12, 0.18 * sin(a * 3.0)][kind] as float)
		var up := lerpf(0.0, 1.0, smoothstep(-0.95, 0.0, ridge)) if ridge < 0.0 else smoothstep(0.42, 0.0, ridge)
		return [0.78, 0.60][kind] * pow(maxf(0.0, 1.0 - q), 1.15) * (0.25 + 0.75 * up) - 0.05, func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return _sandy(p, n, 3.0))
	return k


static func _berm() -> MeshKit:                    ## vom Wind an Wege und Häuser gewehter Sand
	var k := MeshKit.new()
	W.sheet(k, 7, 5, func(u: float, w: float) -> Vector3:
		var x := lerpf(-1.10, 1.10, u)
		var z := lerpf(0.10, -1.25, w)
		return Vector3(x, (0.24 + 0.08 * sin(x * 2.9)) * sin(minf(1.0, w * 1.05) * PI) * lerpf(1.25, 0.7, w) - 0.02, z), func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return _sandy(p, n, 3.0), true)
	return k


static func _flute(k: MeshKit, pts: Array, r: float, c0: Color, c1: Color, ribs := 9) -> void:     ## gerippter Kaktusarm
	var first := k.v.size()
	var n := pts.size()
	for i in n:
		var t: Vector3 = ((pts[mini(i + 1, n - 1)] as Vector3) - (pts[maxi(i - 1, 0)] as Vector3)).normalized()
		var s := t.cross(Vector3.FORWARD).normalized()
		if s.length() < 0.1:
			s = Vector3.RIGHT
		var u := s.cross(t).normalized()
		var rr := r * (1.0 if i < n - 2 else 0.78 if i == n - 2 else 0.05)
		for x in ribs * 2 + 1:
			var a := TAU * x / (ribs * 2)
			var d := s * cos(a) + u * sin(a)
			k.paint(c1 if x % 2 == 0 else c0, 0.12)
			k._vert((pts[i] as Vector3) + d * rr * (1.0 if x % 2 == 0 else 0.80), (d + t * (0.0 if i < n - 2 else 0.9)).normalized())
	k._grid(first, ribs * 2 + 1, n)


static func _saguaro() -> MeshKit:                 ## Riesenkaktus, fast 6 hoch
	var k := MeshKit.new()
	_flute(k, [Vector3(0, -0.2, 0), Vector3(0, 1.6, 0), Vector3(0.04, 3.6, 0), Vector3(0, 5.3, 0), Vector3(0, 5.62, 0)], 0.50, CAC, CAC2, 9)
	_flute(k, [Vector3(0.36, 2.0, 0), Vector3(1.05, 2.05, 0), Vector3(1.42, 2.5, 0), Vector3(1.45, 3.9, 0), Vector3(1.45, 4.15, 0)], 0.32, CAC, CAC2, 7)
	_flute(k, [Vector3(-0.36, 2.7, 0.05), Vector3(-0.95, 2.72, 0.1), Vector3(-1.25, 3.1, 0.1), Vector3(-1.27, 4.5, 0.1), Vector3(-1.27, 4.72, 0.1)], 0.29, CAC, CAC2, 7)
	_flute(k, [Vector3(0.0, 1.5, 0.36), Vector3(0.05, 1.55, 0.85), Vector3(0.05, 1.9, 1.10), Vector3(0.05, 2.7, 1.12), Vector3(0.05, 2.9, 1.12)], 0.24, CAC, CAC2, 6)
	for e: Array in [[Vector3(0, 5.6, 0), 0.20], [Vector3(1.45, 4.14, 0), 0.15], [Vector3(-1.27, 4.7, 0.1), 0.15]]:
		for i in 6:
			W.leaf(k, e[0], i * 1.05, float(e[1]) * 1.7, float(e[1]) * 0.55, float(e[1]) * 0.9, 0.0, Color("ff4f8a"), Color("ffc1da"), 2, 0.0, 0.4)
		k.paint(Color("ffd23e"), 0.3).push(e[0] + Vector3(0, 0.05, 0)).ball(float(e[1]) * 0.38, 6).pop()
	return k


static func _barrel() -> MeshKit:                  ## Kugelkakteen mit Blüten
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 0.62], [0.85, 0.35, 0.40], [-0.55, 0.65, 0.34], [0.35, -0.70, 0.28]]:
		var r: float = e[2]
		k.push(Vector3(e[0], 0, e[1]))
		_flute(k, [Vector3(0, -0.05, 0), Vector3(0, r * 0.35, 0), Vector3(0, r * 0.95, 0), Vector3(0, r * 1.45, 0), Vector3(0, r * 1.62, 0)], r, CAC.darkened(0.06), CAC2, 9)
		for i in 5:
			k.paint([Color("ff6a3a"), Color("ff4f8a"), Color("ffd23e")][int(r * 10.0) % 3], 0.3, 0.1).push(Vector3(cos(i * 1.26) * r * 0.36, r * 1.55, sin(i * 1.26) * r * 0.36)).sph(Vector3(0.10, 0.07, 0.10), 7, 5).pop()
		k.pop()
	return k


static func _pear() -> MeshKit:                    ## Feigenkaktus aus Scheiben
	var k := MeshKit.new()
	for e: Array in [[Vector3(0, 0.55, 0), 0.0, 0.0, 0.62], [Vector3(-0.42, 1.25, 0.05), 24.0, 20.0, 0.46], [Vector3(0.46, 1.22, -0.05), -30.0, -15.0, 0.48], [Vector3(0.02, 1.62, 0.12), -4.0, 60.0, 0.42], [Vector3(-0.78, 1.85, 0.10), 34.0, 10.0, 0.32], [Vector3(0.88, 1.75, -0.05), -42.0, 30.0, 0.34], [Vector3(0.34, 0.85, 0.42), -14.0, 85.0, 0.36]]:
		var r: float = e[3]
		k.push(e[0], Vector3(0, e[2], e[1]))
		k.paint(CAC.lerp(CAC2, 0.35 + r * 0.6), 0.2).sph(Vector3(r * 0.82, r, r * 0.22), 13, 9)
		for i in 7:
			k.paint(BONE, 0.2).push(Vector3(cos(i * 2.4) * r * 0.42, sin(i * 2.4) * r * 0.5, r * 0.20)).ball(0.022, 4).pop()
		for i in 3:
			k.paint(Color("e8386a"), 0.4).push(Vector3((i - 1) * r * 0.32, r * (0.98 - 0.08 * absf(i - 1.0)), 0)).sph(Vector3(0.075, 0.12, 0.075), 7, 5).pop()
		k.pop()
	return k


static func _grass() -> MeshKit:                   ## trockene Büschel
	var k := MeshKit.new()
	for i in 13:
		W.leaf(k, Vector3(cos(i * 2.4) * 0.06, 0, sin(i * 2.4) * 0.06), i * 2.4, 0.42 + 0.12 * (i % 3), 0.030, 0.62 + 0.14 * (i % 4), 0.22, Color("b08a4a"), Color("f0d68a"), 3)
	return k


static func _aloe() -> MeshKit:
	var k := MeshKit.new()
	for ring in 3:
		for i in 8:
			W.leaf(k, Vector3(0, 0.03, 0), i * TAU / 8.0 + ring * 0.4, 0.95 - ring * 0.22, 0.13, 0.35 + ring * 0.42, 0.0, Color("3f8a72"), Color("8fd0a4"), 3, 0.0, -0.5)
	k.paint(Color("c9793a"), 0.2).tube([Vector3(0, 0.2, 0), Vector3(0.05, 1.7, 0)], [0.04, 0.02], 4)
	for i in 12:
		k.paint(Color("ff7a2e").lerp(Color("ffd23e"), i / 12.0), 0.3).push(Vector3(0.03 + cos(i * 2.4) * 0.09, 1.15 + i * 0.055, sin(i * 2.4) * 0.09), Vector3(0, 0, 0)).sph(Vector3(0.045, 0.09, 0.045), 5, 4).pop()
	return k


static func _stone() -> MeshKit:
	var k := MeshKit.new()
	for i in 4:
		var s: float = [1.0, 0.6, 0.45, 0.3][i]
		W.rockball(k, Vector3([0.0, 1.0, -0.8, 0.4][i], s * 0.35, [0.0, 0.5, 0.6, -0.9][i]), Vector3(0.95, 0.62, 0.8) * s, [R1, R2, R0, R1][i], i * 2.0, 8)
	return k


static func _skull() -> MeshKit:                   ## Büffelschädel
	var k := MeshKit.new()
	k.push(Vector3(0, 0.30, 0), Vector3(-24, 0, 6))
	k.paint(BONE, 0.2).sph(Vector3(0.40, 0.33, 0.42), 14, 9)
	k.push(Vector3(0, -0.12, 0.55)).sph(Vector3(0.23, 0.19, 0.48), 12, 8).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(Color("4a3428"), 0.1).push(Vector3(g * 0.25, 0.02, 0.30)).sph(Vector3(0.11, 0.12, 0.10), 9, 6).pop()
		k.push(Vector3(g * 0.08, -0.13, 0.98)).sph(Vector3(0.05, 0.06, 0.05), 7, 5).pop()
		k.paint(BONE.darkened(0.12), 0.3).tube([Vector3(g * 0.32, 0.16, -0.05), Vector3(g * 0.75, 0.22, -0.08), Vector3(g * 1.05, 0.45, 0), Vector3(g * 1.10, 0.85, 0.08)], [0.13, 0.11, 0.08, 0.015], 8)
	k.pop()
	return k


static func _ribs() -> MeshKit:                    ## Gerippe eines Riesentiers, man könnte hindurchlaufen
	var k := MeshKit.new()
	for i in 7:
		var z := -4.6 + i * 1.5
		var s := 1.0 - 0.09 * absf(i - 2.5) * absf(i - 2.5) * 0.35
		for g: float in [-1.0, 1.0]:
			k.paint(BONE.darkened(0.04 * (i % 2)), 0.25).tube([Vector3(0.1 * g, 4.0 * s, z), Vector3(g * 1.6 * s, 3.8 * s, z + 0.1), Vector3(g * 2.5 * s, 2.4 * s, z + 0.3), Vector3(g * 2.35 * s, 0.7, z + 0.5), Vector3(g * 1.8 * s, -0.6, z + 0.6)], [0.22, 0.26, 0.24, 0.20, 0.14], 7, false)
	for i in 13:
		var z := -7.2 + i * 1.0
		var y := 4.0 - 0.055 * pow(i - 7.0, 2.0)
		k.paint(BONE, 0.25).push(Vector3(0, y, z), Vector3(0, 0, 0)).sph(Vector3(0.32, 0.36, 0.42), 9, 6).pop()
		k.push(Vector3(0, y + 0.42, z), Vector3(-15, 0, 0)).lathe([Vector2(0.15, 0), Vector2(0, 0.6)], 6).pop()
	k.push(Vector3(0, 2.2, 6.6), Vector3(16, 0, 0))    # Schädel
	k.paint(BONE, 0.25).sph(Vector3(1.15, 0.95, 1.5), 18, 11)
	k.push(Vector3(0, -0.35, 1.7)).sph(Vector3(0.75, 0.50, 1.35), 15, 9).pop()
	k.push(Vector3(0, -1.0, 1.3), Vector3(12, 0, 0)).sph(Vector3(0.70, 0.22, 1.5), 13, 7).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(Color("5a4030"), 0.1).push(Vector3(g * 0.72, 0.22, 0.85)).sph(Vector3(0.34, 0.36, 0.30), 11, 7).pop()
		for i in 5:
			k.paint(Color.WHITE, 0.4).push(Vector3(g * (0.66 - i * 0.05), -0.70, 1.2 + i * 0.36), Vector3(180, 0, 0)).lathe([Vector2(0.10, 0), Vector2(0, 0.30)], 6).pop()
	k.pop()
	W.hill(k, Vector2(4.4, 7.4), 5, 20, func(x: float, z: float) -> float: return 0.75 * maxf(0.0, 1.0 - x * x / 19.0 - z * z / 55.0) - 0.1, func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return _sandy(p, n, 1.6))
	return k


static func _jar() -> MeshKit:                     ## halb verschüttete Krüge
	var k := MeshKit.new()
	for e: Array in [[Vector3(0, 0.1, 0), Vector3(14, 0, 12), 1.0, R1], [Vector3(0.95, -0.1, 0.3), Vector3(0, 0, -58), 0.8, Color("3f9f9c")], [Vector3(-0.7, -0.15, 0.55), Vector3(-10, 0, 30), 0.65, R2]]:
		k.push(e[0], e[1], Vector3.ONE * float(e[2]))
		k.paint(e[3], 0.35).lathe([Vector2(0.16, 0), Vector2(0.44, 0.35), Vector2(0.46, 0.62), Vector2(0.20, 1.0), Vector2(0.18, 1.12), Vector2(0.27, 1.22), Vector2(0.21, 1.22), Vector2(0.13, 1.08), Vector2(0, 1.0)], 15)
		k.paint(Color("ffd88a"), 0.3).push(Vector3(0, 0.62, 0)).torus(0.455, 0.03, 18, 5).pop()
		k.pop()
	return k


static func _oasis() -> MeshKit:                   ## Wasserloch mit Palmen, Schilf und Blüten, etwa 9 breit
	var k := MeshKit.new()
	k.paint(Color("78b04a"), 0.05).push(Vector3(0, 0.03, 0), Vector3.ZERO, Vector3(1, 1, 0.72)).cyl(5.6, 0.05, 0.02, 34).pop()
	k.paint(Color("e6c98a"), 0.05).push(Vector3(0, 0.07, 0), Vector3.ZERO, Vector3(1, 1, 0.72)).cyl(4.6, 0.04, 0.02, 34).pop()
	k.paint(Color("2fb7c4"), 0.98, 0.10).push(Vector3(0, 0.11, 0), Vector3.ZERO, Vector3(1, 1, 0.72)).cyl(4.1, 0.03, 0.01, 34).pop()
	k.paint(Color("8ff0ea"), 0.98, 0.15).push(Vector3(-0.7, 0.145, -0.3), Vector3.ZERO, Vector3(1, 1, 0.55)).cyl(2.1, 0.01, 0.004, 26).pop()
	for i in 9:
		var a := TAU * i / 9.0 + 0.2
		k.push(Vector3(cos(a) * 5.0, 0.0, sin(a) * 3.6), Vector3(0, i * 67.0, 0), Vector3.ONE * (0.62 + 0.30 * absf(sin(i * 1.9))))
		var h := 6.0
		var tr := []
		var rr := []
		for j in 7:
			var t := j / 6.0
			tr.push_back(Vector3(1.1 * t * t, h * t - 0.2, 0))
			rr.push_back(0.23 - 0.10 * t)
		k.paint(Color("a07a52"), 0.08).tube(tr, rr, 6, false)
		for f in 9:
			W.leaf(k, tr[6], TAU * f / 9.0, 2.6, 0.44, 0.9 + 0.2 * (f % 3), 1.7, Color("1f7a44"), Color("9fd45a"), 8, 0.52)
		for f in 4:
			k.paint(Color("c9682e"), 0.3).push(tr[6] + Vector3(cos(f * 1.6) * 0.28, -0.32, sin(f * 1.6) * 0.28)).sph(Vector3(0.15, 0.22, 0.15), 6, 5).pop()
		k.pop()
	for i in 34:
		var a := i * 2.4
		var r := 0.92 + 0.10 * sin(i * 1.7)
		W.leaf(k, Vector3(cos(a) * 4.5 * r, 0.05, sin(a) * 3.25 * r), a + 1.0, 0.35, 0.05, 1.1 + 0.5 * absf(sin(i * 2.1)), 0.12, Color("3a8a3c"), Color("b5dc5e"), 3)
	for i in 7:
		k.paint([Color("ff5fa2"), Color("ffffff"), Color("ffb02e")][i % 3], 0.3, 0.1).push(Vector3(cos(i * 2.2) * 4.9, 0.30, sin(i * 2.2) * 3.5)).ball(0.16, 7).pop()
	return k


static func _sphinx() -> MeshKit:                  ## freundliche Sphinx, 11 lang
	var k := MeshKit.new()
	var c := LIME
	k.paint(c, 0.05).push(Vector3(0, 0.45, 0.4)).rbox(Vector3(5.6, 0.9, 12.6), 0.15, 1).pop()
	k.paint(c.darkened(0.05), 0.05).push(Vector3(0, 2.6, -1.6)).rbox(Vector3(3.6, 3.4, 7.6), 1.1, 3).pop()
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 1.45, 1.55, 3.9)).rbox(Vector3(1.15, 1.3, 5.4), 0.42, 2).pop()
		k.push(Vector3(g * 1.85, 2.2, -3.6)).rbox(Vector3(1.5, 2.6, 3.2), 0.65, 2).pop()
		for i in 3:
			k.paint(c.darkened(0.16), 0.05).push(Vector3(g * 1.45 + (i - 1) * 0.34, 1.35, 6.56)).rbox(Vector3(0.08, 0.7, 0.12), 0.03, 1).pop()
		k.paint(c.darkened(0.05), 0.05)
	k.push(Vector3(0, 3.6, 1.7)).rbox(Vector3(2.9, 3.4, 2.4), 0.8, 2).pop()
	k.paint(c.lightened(0.05), 0.05).push(Vector3(0, 6.3, 2.3)).sph(Vector3(1.35, 1.50, 1.30), 18, 12).pop()
	for i in 7:                                    # gestreiftes Kopftuch
		var y := 7.55 - i * 0.55
		k.paint(Color("3f7fc0") if i % 2 else Color("ffc94a"), 0.25).push(Vector3(0, y, 1.75)).rbox(Vector3(2.7 + 0.34 * minf(i, 4.0), 0.56, 2.0), 0.18, 1).pop()
	k.paint(Color("ffc94a"), 0.7, 0.2).push(Vector3(0, 7.5, 3.0), Vector3(-15, 0, 0)).sph(Vector3(0.28, 0.5, 0.2), 9, 7).pop()
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.50, 6.5, 3.42), 0.26)
		k.paint(Color("3a3346"), 0.3).tube([Vector3(g * 0.22, 7.02, 3.52), Vector3(g * 0.52, 7.04, 3.46), Vector3(g * 0.88, 6.80, 3.26)], 0.06, 5)
	k.paint(c.darkened(0.06), 0.05).push(Vector3(0, 6.1, 3.62)).sph(Vector3(0.22, 0.30, 0.20), 9, 6).pop()
	M.smile(k, Vector3(0, 5.55, 3.56), 0.42, 0.055, 0.12)
	k.paint(Color("3f7fc0"), 0.25).push(Vector3(0, 4.7, 3.35)).rbox(Vector3(0.42, 1.0, 0.42), 0.12, 1).pop()
	W.hill(k, Vector2(6.0, 9.0), 5, 22, func(x: float, z: float) -> float: return 1.1 * maxf(0.0, 1.0 - x * x / 36.0 - z * z / 81.0) - 0.1, func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return _sandy(p, n, 1.4))
	return k


static func _obelisk() -> MeshKit:
	var k := MeshKit.new()
	k.paint(LIME.darkened(0.06), 0.05).push(Vector3(0, 0.4, 0)).rbox(Vector3(2.6, 0.9, 2.6), 0.12, 1).pop()
	k.push(Vector3(0, 0.8, 0), Vector3(0, 45, 0))
	k.paint(LIME, 0.08).lathe([Vector2(1.10, 0), Vector2(0.74, 7.6)], 4)
	k.paint(Color("ffc94a"), 0.8, 0.35).push(Vector3(0, 7.6, 0)).lathe([Vector2(0.76, 0), Vector2(0, 1.1)], 4).pop()
	k.pop()
	for side in 4:
		k.push(Vector3(0, 0.8, 0), Vector3(0, side * 90, 0))
		for i in 6:
			var c := [Color("c2503a"), Color("3f7fc0"), Color("3f9f7c")][(i + side) % 3] as Color
			var z := lerpf(0.78, 0.55, i / 6.0) + 0.02
			k.paint(c, 0.2).push(Vector3(0, 1.0 + i * 1.05, z), Vector3(-2.5, 0, 0))
			match (i + side) % 4:
				0: k.sph(Vector3(0.26, 0.26, 0.03), 12, 5)
				1: k.prism(MeshKit.star(5, 0.30, 0.13), 0.05)
				2: k.rbox(Vector3(0.52, 0.12, 0.05), 0.02, 1).push(Vector3(0, 0.22, 0)).rbox(Vector3(0.12, 0.3, 0.05), 0.02, 1).pop()
				_: k.prism(PackedVector2Array([Vector2(-0.28, -0.2), Vector2(0.28, -0.2), Vector2(0, 0.28)]), 0.05)
			k.pop()
		k.pop()
	return k


static func _layers(y: float, s: float) -> Color:
	var b := 0.5 + 0.5 * sin(y * 1.9 + s) * sin(y * 0.77 + s * 2.0)
	return R0.lerp(R1, smoothstep(0.15, 0.5, b)).lerp(R2, smoothstep(0.55, 0.9, b))


static func _arch() -> MeshKit:                    ## Felsbogen aus rotem Sandstein, 11 hoch
	var k := MeshKit.new()
	var first := k.v.size()
	var pts := []
	var rad := []
	for i in 21:
		var t := PI * i / 20.0
		pts.push_back(Vector3(-cos(t) * 6.6, sin(t) * 9.4 - 0.8, 0.8 * sin(t * 2.0)))
		rad.push_back(2.5 - 1.15 * sin(t) + 0.30 * sin(i * 1.9))
	k.paint(R1, 0.05).tube(pts, rad, 13, false)
	for i in range(first, k.v.size()):
		var p := k.v[i]
		k.v[i] = p + k.n[i] * 0.35 * (W.ns(p.x * 0.8 + 3.0, p.y * 1.7) - 0.4)
		k.c[i] = _layers(p.y * 1.2 + 0.4 * sin(p.x * 0.5), 1.0).lightened(0.10 * clampf(k.n[i].y, 0.0, 1.0))
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 6.6, 0, 0))
		W.hill(k, Vector2(4.6, 4.0), 5, 16, func(x: float, z: float) -> float: return 1.6 * maxf(0.0, 1.0 - x * x / 21.0 - z * z / 16.0) - 0.1, func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return _sandy(p, n, 1.6))
		k.pop()
	return k


static func _hoodoo() -> MeshKit:                  ## Pilzfelsen
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 1.0], [2.4, 0.8, 0.68], [-1.8, 1.4, 0.52]]:
		var s: float = e[2]
		k.push(Vector3(e[0], -0.1, e[1]), Vector3(0, s * 200.0, 0), Vector3.ONE * s)
		var prof := [Vector2(1.35, 0), Vector2(1.0, 0.7), Vector2(0.78, 1.5), Vector2(0.92, 2.2), Vector2(0.62, 3.0), Vector2(0.70, 3.7), Vector2(0.50, 4.3), Vector2(1.45, 4.6), Vector2(1.55, 5.1), Vector2(1.0, 5.7), Vector2(0, 5.9)]
		var first := k.v.size()
		k.paint(R1, 0.05).lathe(prof, 11)
		for i in range(first, k.v.size()):
			var y := (k.v[i].y + 0.1) / s
			k.c[i] = _layers(y * 1.7, s * 4.0) if y < 4.4 else R0.lerp(R1, 0.35 + 0.4 * clampf(k.n[i].y, 0.0, 1.0))
		k.pop()
	return k


static func _butte(kind: int) -> MeshKit:          ## Tafelberg, 30 bis 48 hoch
	var k := MeshKit.new()
	for e: Array in [[[0.0, 0.0, 15.0, 11.0, 44.0], [21.0, 5.0, 5.5, 5.0, 33.0]], [[0.0, 0.0, 25.0, 14.0, 30.0], [-31.0, 4.0, 4.5, 4.5, 38.0]]][kind]:
		var h: float = e[4]
		k.push(Vector3(e[0], -2, e[1]))
		var at := func(u: float, w: float) -> Vector3:
			var a := u * TAU
			var y := h * (1.0 - w)
			var rib := 0.90 + 0.13 * absf(sin(a * 7.0 + kind)) + 0.16 * W.ns(cos(a) * 2.0 + h, sin(a) * 2.0)
			var talus := 1.0 + 1.15 * pow(maxf(0.0, (w - 0.62) / 0.38), 1.6)
			var ledge := 1.0 + 0.055 * signf(sin(y * 0.85))
			return Vector3(cos(a) * float(e[2]) * rib * talus * ledge, y, sin(a) * float(e[3]) * rib * talus * ledge)
		W.sheet(k, 34, 15, at, func(_u: float, w: float, p: Vector3, n: Vector3) -> Color:
			return _layers(p.y * 0.42, kind).lerp(_sandy(p, n, 0.5), smoothstep(0.72, 1.0, w)))
		W.sheet(k, 34, 2, func(u: float, w: float) -> Vector3:
			var p: Vector3 = at.call(u, 0.0)
			return Vector3(p.x * (1.0 - w), h + 0.6 * w, p.z * (1.0 - w)), func(_u: float, _w: float, _p: Vector3, _n: Vector3) -> Color: return R2.lerp(D2, 0.35), true)
		k.pop()
	return k


static func _dune() -> MeshKit:                    ## Riesendüne mit scharfem Kamm, 70 breit, 17 hoch
	var k := MeshKit.new()
	W.hill(k, Vector2(38, 27), 15, 40, func(x: float, z: float) -> float:
		var a := x / 38.0
		var b := z / 27.0
		var q := a * a + b * b
		var ridge := b - 0.42 * sin(a * 2.7 + 0.5) - 0.10 * sin(a * 7.0)
		var up := pow(smoothstep(-1.1, 0.0, ridge), 1.1) if ridge < 0.0 else smoothstep(0.50, 0.0, ridge)
		return 18.0 * pow(maxf(0.0, 1.0 - q), 0.55) * up * (0.8 + 0.3 * sin(a * 3.3 + 1.0)) - 1.0,
		func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return _sandy(p, n, 0.55))
	return k


## Kulisse hinter dem Park: drei große Stufenpyramiden, Tempeltor mit Königsfiguren und Prozessionsweg
static func _pyramids() -> MeshKit:
	var k := MeshKit.new()
	for e: Array in [[-13.0, -12.0, 34.0, 27.0], [21.0, -7.0, 23.0, 18.0], [39.0, -2.0, 13.0, 10.0]]:
		k.push(Vector3(e[0], -1, e[1]), Vector3(0, 8.0 * sin(float(e[0])), 0))
		var n := 13
		for i in n:
			var f := 1.0 - float(i) / n
			k.paint(LIME.lerp(D1, 0.25 + 0.22 * (i % 2)).lightened(0.03 * (i % 3)), 0.05).push(Vector3(0, float(e[3]) * (i + 0.5) / n, 0)).rbox(Vector3(float(e[2]) * f, float(e[3]) / n + 0.05, float(e[2]) * f), 0.12, 1).pop()
		k.paint(Color("ffc94a"), 0.9, 0.5).push(Vector3(0, float(e[3]) - 0.4, 0), Vector3(0, 45, 0)).lathe([Vector2(float(e[2]) * 0.095, 0), Vector2(0, float(e[2]) * 0.10)], 4).pop()
		k.paint(LIME.lightened(0.10), 0.05).push(Vector3(0, float(e[3]) * 0.24, float(e[2]) * 0.40), Vector3(-atan2(float(e[2]) * 0.5, float(e[3])) * 57.3, 0, 0)).rbox(Vector3(float(e[2]) * 0.10, 0.6, float(e[3]) * 0.62), 0.1, 1).pop()
		k.pop()
	k.push(Vector3(-13.0, -0.5, 13.0))                  # Pylone mit Tor
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 6.2, 0, 0))
		k.push(Vector3.ZERO, Vector3(0, 45, 0), Vector3(1.55, 1, 0.75) * 1.0).pop()
		for i in 6:
			var f := 1.0 - i * 0.045
			k.paint(LIME.darkened(0.03 * (i % 2)), 0.05).push(Vector3(0, 0.95 + i * 1.8, 0)).rbox(Vector3(7.4 * f, 1.85, 3.4 * f), 0.10, 1).pop()
		k.paint(Color("3f7fc0"), 0.25).push(Vector3(0, 11.2, 0)).rbox(Vector3(6.4, 0.5, 3.4), 0.1, 1).pop()
		k.paint(Color("ffc94a"), 0.6, 0.2).push(Vector3(0, 11.65, 0)).rbox(Vector3(6.8, 0.4, 3.7), 0.1, 1).pop()
		for i in 3:
			k.paint([Color("c2503a"), Color("3f7fc0"), Color("3f9f7c")][i], 0.2).push(Vector3(-2.0 + i * 2.0, 7.4, 1.52), Vector3(-2, 0, 0)).sph(Vector3(0.55, 0.75, 0.05), 12, 6).pop()
		k.paint(Color("c2503a"), 0.3).push(Vector3(g * 2.4, 10.8, 2.0)).rod(Vector3.ZERO, Vector3(0, 5.6, 0), 0.10, 6).push(Vector3(0, 4.8, 0)).prism(PackedVector2Array([Vector2(0, 0.6), Vector2(2.4, 0.2), Vector2(0, -0.6)]), 0.05).pop().pop()
		k.push(Vector3(-g * 0.6, 0.3, 3.8))             # sitzende Königsfigur
		k.paint(LIME.lightened(0.04), 0.05).push(Vector3(0, 1.1, 0)).rbox(Vector3(2.4, 2.2, 2.6), 0.25, 1).pop().push(Vector3(0, 3.4, -0.4)).rbox(Vector3(2.0, 2.8, 1.4), 0.4, 2).pop().push(Vector3(0, 5.6, -0.2)).sph(Vector3(0.85, 0.95, 0.85), 14, 9).pop()
		k.paint(Color("ffc94a"), 0.3).push(Vector3(0, 5.8, -0.5)).rbox(Vector3(2.2, 2.0, 1.0), 0.35, 2).pop()
		for q: float in [-1.0, 1.0]:
			k.paint(Color("3a3346"), 0.3).push(Vector3(q * 0.32, 5.65, 0.58)).ball(0.10, 7).pop()
			k.paint(LIME.lightened(0.04), 0.05).push(Vector3(q * 0.65, 2.3, 1.0)).rbox(Vector3(0.7, 0.7, 2.2), 0.2, 1).pop()
		k.pop()
		k.pop()
	k.paint(LIME, 0.05).push(Vector3(0, 6.6, 0)).rbox(Vector3(5.6, 1.6, 2.8), 0.1, 1).pop()
	k.paint(Color("ffc94a"), 0.7, 0.35).push(Vector3(0, 6.7, 1.5)).sph(Vector3(0.65, 0.65, 0.12), 14, 8).pop()
	for g: float in [-1.0, 1.0]:
		k.paint(Color("3f7fc0"), 0.25).push(Vector3(g * 1.5, 6.7, 1.45), Vector3(0, 0, g * 8)).sph(Vector3(1.0, 0.26, 0.08), 12, 6).pop()
	k.pop()
	for i in 5:
		k.push(Vector3(-46.0 + i * 24.0, -0.6, 4.0 - 6.0 * (i % 2)))
		W.hill(k, Vector2(15, 7), 7, 22, func(x: float, z: float) -> float:
			var ridge := z / 7.0 - 0.35 * sin(x * 0.2 + i)
			return 3.6 * pow(maxf(0.0, 1.0 - x * x / 225.0 - z * z / 49.0), 0.6) * (smoothstep(-1.1, 0.0, ridge) if ridge < 0.0 else smoothstep(0.55, 0.0, ridge)) - 0.1,
			func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return _sandy(p, n, 0.9))
		k.pop()
	return k


static func _vulture() -> MeshKit:                 ## kreist hoch oben
	var k := MeshKit.new()
	k.paint(Color("5a4238"), 0.15).sph(Vector3(0.20, 0.17, 0.50), 10, 7)
	k.paint(Color("ffd9c0"), 0.2).push(Vector3(0, 0.03, 0.55)).ball(0.13, 8).pop()
	k.paint(BONE, 0.1).push(Vector3(0, 0.0, 0.40), Vector3(90, 0, 0)).torus(0.13, 0.06, 10, 5).pop()
	k.paint(Color("e8a83a"), 0.4).push(Vector3(0, 0.0, 0.66), Vector3(110, 0, 0)).lathe([Vector2(0.06, 0), Vector2(0, 0.16)], 6).pop()
	for g: float in [-1.0, 1.0]:
		for j in 5:
			W.leaf(k, Vector3(g * 0.12, 0.05, 0.26 - j * 0.13), (0.0 if g > 0.0 else PI) + g * 0.10 * (j - 1), 1.75 - 0.14 * j, 0.16, 0.06, 0.0, Color("5a4238"), Color("33262a"), 3, 0.0, 0.1)
	for j in 3:
		W.leaf(k, Vector3(0, 0, -0.35), -PI * 0.5 + (j - 1) * 0.3, 0.55, 0.12, 0.0, 0.0, Color("5a4238"), Color("33262a"), 2)
	return k


static func _camels() -> MeshKit:                  ## rastende Kamele
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 1.0, 20.0, Color("d8433f")], [2.6, 0.9, 0.92, -40.0, Color("3f9f9c")], [-1.7, 2.0, 0.6, 60.0, Color("ffc94a")]]:
		k.push(Vector3(e[0], 0, e[1]), Vector3(0, e[3], 0), Vector3.ONE * float(e[2]) * 1.25)
		var c := Color("dba362")
		k.paint(c, 0.12).push(Vector3(0, 0.55, 0)).sph(Vector3(0.52, 0.46, 1.0), 15, 10).pop()
		for z: float in [0.35, -0.45]:
			k.push(Vector3(0, 1.0, z)).sph(Vector3(0.28, 0.42, 0.27), 11, 8).pop()
		k.tube([Vector3(0, 0.6, 0.85), Vector3(0, 0.75, 1.25), Vector3(0, 1.25, 1.4), Vector3(0, 1.65, 1.42)], [0.24, 0.18, 0.14, 0.13], 9)
		k.push(Vector3(0, 1.74, 1.58), Vector3(12, 0, 0)).sph(Vector3(0.18, 0.17, 0.31), 11, 8).pop()
		for g: float in [-1.0, 1.0]:
			M.eye(k, Vector3(g * 0.13, 1.86, 1.66), 0.06)
			k.paint(c.darkened(0.08), 0.12).push(Vector3(g * 0.45, 0.14, 0.5)).sph(Vector3(0.16, 0.14, 0.5), 8, 5).pop().push(Vector3(g * 0.45, 0.14, -0.6)).sph(Vector3(0.17, 0.15, 0.5), 8, 5).pop()
			k.push(Vector3(g * 0.17, 1.92, 1.38)).sph(Vector3(0.05, 0.10, 0.04), 6, 4).pop()
		k.paint(e[4], 0.3).push(Vector3(0, 0.72, -0.05)).sph(Vector3(0.56, 0.40, 0.42), 13, 8).pop()
		k.pop()
	return k
