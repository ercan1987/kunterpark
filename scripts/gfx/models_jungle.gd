class_name ModelsJungle
extends RefCounted
## Eigene Bahnen der Lianen-Insel: Affenbahn, Krokodilkanal, Wasserfallsturz, Tukanflug, Elefantendusche, Chamäleonkreisel,
## Wipfelturm. Der Tempel der tausend Augen mit seinen Zimmern steht in models_jungle2.gd.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const G := preload("res://scripts/gfx/models_grow.gd")
const W := preload("res://scripts/gfx/dress_jungle.gd")
const S := preload("res://scripts/gfx/models_snow.gd")
const LAKE := Color("43b8b0")
const FOAM := Color("e8fbf6")
const SAND := Color("cdbd8c")
const APE := Color("9a6240")
const FACE := Color("f0c9a0")
const NIGHT := Color("2b3a33")


static func add(o: Dictionary) -> void:
	_ape(o)
	_croc(o)
	_falls(o)
	_toucan(o)
	_jumbo(o)
	_chameleon(o)
	_treetop(o)
	_more(o)


static func floor_(k: MeshKit, w: float, d: float, c := Color("85a162")) -> void:
	k.paint(c, 0.08).push(Vector3(0, 0.04, -1.0)).rbox(Vector3(w * 2.0 - 0.12, 0.1, d * 2.0 - 2.1), 0.05, 1).pop()


## Urwaldbaum mit Schirmkrone, Lianen und Brettwurzeln
static func tree(k: MeshKit, p: Vector3, h: float, r: float, c := W.LEAFY, bloom := W.BLOOM) -> void:
	k.push(p)
	k.paint(W.TRUNK, 0.1).tube([Vector3(0, 0, 0), Vector3(0.05, h * 0.45, 0.04), Vector3(-0.04, h, 0)], [h * 0.055 + 0.08, h * 0.035 + 0.05, h * 0.03 + 0.04], 9)
	for i in 4:
		var a := i * 1.6 + 0.4
		k.tube([Vector3(cos(a) * 0.08, h * 0.16, sin(a) * 0.08), Vector3(cos(a) * 0.30, 0.10, sin(a) * 0.30), Vector3(cos(a) * 0.52, 0.0, sin(a) * 0.52)], [0.08, 0.075, 0.03], 5)
	for i in 5:
		var a := i * TAU / 5.0
		k.paint(c.lightened(0.05 * (i % 3)), 0.08).push(Vector3(cos(a) * r * 0.52, h + r * 0.06 * (i % 2), sin(a) * r * 0.52)).sph(Vector3(r * 0.60, r * 0.34, r * 0.60), 12, 7).pop()
	k.paint(c.lightened(0.12), 0.08).push(Vector3(0, h + r * 0.28, 0)).sph(Vector3(r * 0.66, r * 0.36, r * 0.66), 13, 8).pop()
	if bloom.a > 0.0:
		for i in 4:
			var a := i * 1.7 + 0.5
			W.flower(k, Vector3(cos(a) * r * 0.78, h + r * 0.26, sin(a) * r * 0.78), 0.15, bloom)
	k.pop()


static func egg(k: MeshKit, p: Vector3, r: Vector3, c: Color, rot := Vector3.ZERO, gloss := 0.3, seg := 16) -> void:
	S.egg(k, p, r, c, rot, gloss, seg)


# --- Affenbahn --------------------------------------------------------------------------------------------------------------

## Äffchen, etwa 1.25 · s hoch, schaut nach +z. up: 0 Arme unten … 1 Arme hoch
static func ape(k: MeshKit, s: float, up := 0.0, c := APE, sit := true, scarf := Color(0, 0, 0, 0)) -> void:
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * s)
	egg(k, Vector3(0, 0.36, 0), Vector3(0.25, 0.31, 0.21), c, Vector3.ZERO, 0.15, 14)
	egg(k, Vector3(0, 0.33, 0.08), Vector3(0.18, 0.23, 0.16), FACE, Vector3.ZERO, 0.15, 12)
	egg(k, Vector3(0, 0.90, 0.02), Vector3(0.34, 0.31, 0.29), c, Vector3.ZERO, 0.15, 18)
	for g: float in [-1.0, 1.0]:
		egg(k, Vector3(g * 0.34, 0.92, 0.0), Vector3(0.13, 0.14, 0.07), c, Vector3.ZERO, 0.15, 11)
		egg(k, Vector3(g * 0.35, 0.92, 0.04), Vector3(0.085, 0.095, 0.05), FACE.darkened(0.08), Vector3.ZERO, 0.15, 10)
		egg(k, Vector3(g * 0.11, 0.98, 0.18), Vector3(0.14, 0.145, 0.13), FACE, Vector3.ZERO, 0.15, 12)
		egg(k, Vector3(g * 0.115, 0.985, 0.295), Vector3(0.043, 0.062, 0.024), W.DARK, Vector3.ZERO, 0.9, 10)
		k.paint(Color.WHITE, 0.9, 0.4).push(Vector3(g * 0.115 + 0.014, 1.012, 0.315)).ball(0.014, 5).pop()
		egg(k, Vector3(g * 0.20, 0.85, 0.265), Vector3(0.045, 0.03, 0.02), Color("ef8f86"), Vector3(0, g * 30, 0), 0.2, 8)
		var hand := Vector3(g * lerpf(0.30, 0.42, up), lerpf(0.22, 1.24, up), lerpf(0.26, 0.10, up))
		k.paint(c, 0.15).tube([Vector3(g * 0.19, 0.55, 0.02), Vector3(g * lerpf(0.36, 0.44, up), lerpf(0.40, 0.84, up), 0.08), hand], [0.075, 0.065, 0.06], 8)
		egg(k, hand, Vector3(0.075, 0.075, 0.075), FACE, Vector3.ZERO, 0.15, 9)
		var foot := Vector3(g * 0.25, 0.08, 0.34) if sit else Vector3(g * 0.14, 0.05, 0.06)
		k.paint(c, 0.15).tube([Vector3(g * 0.14, 0.20, 0.05), Vector3(g * 0.24, 0.20 if sit else 0.14, 0.18 if sit else 0.06), foot], [0.09, 0.08, 0.06], 8)
		egg(k, foot + Vector3(0, 0, 0.05), Vector3(0.085, 0.055, 0.12), FACE, Vector3.ZERO, 0.15, 9)
	egg(k, Vector3(0, 0.80, 0.22), Vector3(0.20, 0.14, 0.13), FACE, Vector3.ZERO, 0.15, 14)
	egg(k, Vector3(0, 0.865, 0.335), Vector3(0.045, 0.028, 0.022), APE.darkened(0.45), Vector3.ZERO, 0.4, 8)
	M.smile(k, Vector3(0, 0.79, 0.345), 0.09, 0.014, 0.03)
	for i in 3:
		k.paint(c.darkened(0.1), 0.1).push(Vector3((i - 1) * 0.06, 1.17, 0.0), Vector3(-18, 0, (1 - i) * 24)).lathe([Vector2(0.04, 0), Vector2(0, 0.17)], 6).pop()
	k.paint(c, 0.15).tube([Vector3(0, 0.22, -0.17), Vector3(0.04, 0.20, -0.42), Vector3(0.16, 0.42, -0.52), Vector3(0.24, 0.62, -0.42), Vector3(0.16, 0.66, -0.34)], [0.045, 0.042, 0.04, 0.036, 0.03], 7)
	if scarf.a > 0.0:
		k.paint(scarf, 0.15).push(Vector3(0, 0.625, 0.01)).torus(0.19, 0.045, 16, 6).pop()
	k.pop()


static func _ape(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 7, 6, W.SUNNY, W.ORA)
	floor_(k, 7, 6)
	var back := RidePath.lay(o, "ape", k, func(k: MeshKit, r: RidePath) -> void:
		r.rails(k, 0.36, Color("e8b83c"), W.TRUNK, 0.62), func(k: MeshKit, r: RidePath) -> void:
		for j in r.marks(2.3, 0.4):                        # Bambusstützen, oben gegabelt
			var p := r.pos(j * 2.3 + 0.4)
			if p.y < 0.85:
				continue
			for g: float in [-1.0, 1.0]:
				var side := r.at(j * 2.3 + 0.4).basis.x * g * 0.30
				W.bamboo(k, Vector3(p.x, 0, p.z) + side * 1.5, p + side - Vector3(0, 0.12, 0), 0.085, W.BAMB if j % 2 else W.BAMB2, 6), 6.2)
	# Bananenstaude in der Mitte
	k.push(Vector3(0.9, 0.05, -1.45))
	k.paint(W.MOSS, 0.1).sph(Vector3(1.25, 0.42, 1.0), 16, 7)
	k.paint(Color("a9b65c"), 0.2).tube([Vector3(0, 0, 0), Vector3(0.05, 0.9, 0), Vector3(0, 1.9, 0)], [0.34, 0.26, 0.20], 10)
	for i in 9:
		W.leaf(k, Vector3(0, 1.85, 0), Vector3(-42 + 14 * (i % 3), i * 40, 0), 1.55, 0.40, W.LEAFY.lightened(0.07 * (i % 3)), 0.55)
	for i in 5:
		W.banana(k, Vector3(sin(i * 1.26) * 0.30, 1.42 - 0.05 * (i % 2), cos(i * 1.26) * 0.30), Vector3(-62, rad_to_deg(i * 1.26), 90), 0.62)
	k.pop()
	# Hängebrücke der Affen, Zuschauer und Bäume
	for e: Array in [[Vector3(-2.2, 0.08, -2.9), 20.0, 1.0, 1.0, W.APE_SCARF[0]], [Vector3(3.1, 0.08, 0.9), -24.0, 0.95, 0.0, W.APE_SCARF[1]], [Vector3(-1.4, 0.08, 1.35), 28.0, 0.85, 1.0, W.APE_SCARF[2]]]:
		k.push(e[0], Vector3(0, e[1], 0))
		ape(k, e[2], e[3], APE.lightened(0.05), false, e[4])
		k.pop()
	for e: Array in [[-6.3, -5.9, 2.9, 1.3], [6.3, -6.1, 3.4, 1.2], [-3.3, 1.35, 1.6, 0.85], [4.6, -0.6, 1.8, 0.9]]:
		tree(back if RidePath.lane("ape", e[0], e[1]) else k, Vector3(e[0], 0.05, e[1]), e[2], e[3], W.LEAFY.lerp(W.LEAF2, 0.3 * (int(absf(e[0])) % 2)))
	var s := RidePath.of("ape").at(5.6)                                 # Tor aus zwei Riesenbananen
	k.push(Vector3(s.origin.x, 0, s.origin.z), Vector3(0, rad_to_deg(atan2(s.basis.z.x, s.basis.z.z)), 0))
	for g: float in [-1.0, 1.0]:
		W.banana(k, Vector3(g * 1.02, 1.35, 0), Vector3(0, 0, g * 78.0 + (180.0 if g > 0 else 0.0)), 2.5)
	k.pop()
	o["ape_base"] = k
	for i in 3:                                        # Bananenwagen mit Affen am Bug
		k = MeshKit.new()
		var c: Color = [W.BLOOM, W.RIVER, W.ORA][i]
		k.paint(W.SUNNY, 0.45).tube([Vector3(0, 0.62, -1.02), Vector3(0, 0.38, -0.76), Vector3(0, 0.27, -0.25), Vector3(0, 0.27, 0.30), Vector3(0, 0.40, 0.78), Vector3(0, 0.66, 1.02)], [0.09, 0.30, 0.43, 0.42, 0.26, 0.07], 14)
		k.paint(Color("7d6a30"), 0.2).push(Vector3(0, 0.68, 1.03), Vector3(24, 0, 0)).cyl(0.07, 0.16, 0.02, 7).pop()
		for g: float in [-1.0, 1.0]:                   # Schalen hängen an der Seite
			k.paint(Color("ffe07a"), 0.45).push(Vector3(g * 0.46, 0.40, -0.18), Vector3(0, 0, -g * 26)).sph(Vector3(0.09, 0.30, 0.44), 12, 8).pop()
			for z: float in [-0.52, 0.46]:
				k.paint(W.TRUNK, 0.4).push(Vector3(g * 0.36, 0.12, z), Vector3(0, 0, 90)).torus(0.12, 0.05, 14, 6).pop()
		k.paint(c, 0.4).push(Vector3(0, 0.42, -0.22)).rbox(Vector3(0.80, 0.14, 0.46), 0.055, 2).pop().push(Vector3(0, 0.76, -0.52), Vector3(-9, 0, 0)).rbox(Vector3(0.84, 0.62, 0.13), 0.06, 2).pop()
		k.paint(F.GOLD, 0.8).rod(Vector3(-0.40, 0.76, 0.20), Vector3(0.40, 0.76, 0.20), 0.032, 6)
		for g: float in [-1.0, 1.0]:
			k.rod(Vector3(g * 0.40, 0.44, 0.16), Vector3(g * 0.40, 0.76, 0.20), 0.028, 5)
		k.push(Vector3(0, 0.56, 0.50))
		ape(k, 0.50, 0.15, APE, true, c)
		k.pop()
		o["ape_car%d" % i] = k


# --- Krokodilkanal --------------------------------------------------------------------------------------------------------------

## Kopf eines freundlichen Krokodils, Schnauze nach +z, Mitte im Ursprung
static func croc_head(k: MeshKit, c: Color, open := 0.0) -> void:
	var pale := Color("eef0b4")
	egg(k, Vector3(0, 0.04, 0), Vector3(0.40, 0.27, 0.40), c, Vector3.ZERO, 0.4, 18)
	k.push(Vector3(0, -0.02, 0.18), Vector3(-open * 16.0, 0, 0))
	egg(k, Vector3(0, 0.05, 0.50), Vector3(0.29, 0.14, 0.56), c, Vector3.ZERO, 0.4, 16)
	for g: float in [-1.0, 1.0]:
		egg(k, Vector3(g * 0.10, 0.17, 0.94), Vector3(0.085, 0.07, 0.08), c.lightened(0.08), Vector3.ZERO, 0.4, 9)
		egg(k, Vector3(g * 0.10, 0.20, 1.0), Vector3(0.025, 0.025, 0.02), NIGHT, Vector3.ZERO, 0.6, 6)
		for i in 4:
			k.paint(F.CREAM, 0.6).push(Vector3(g * (0.26 - 0.022 * i), 0.0, 0.34 + i * 0.17), Vector3(180, 0, 0)).lathe([Vector2(0.036, -0.02), Vector2(0.026, 0.05), Vector2(0, 0.085)], 6).pop()
	k.pop()
	k.push(Vector3(0, -0.06, 0.18), Vector3(open * 12.0, 0, 0))
	egg(k, Vector3(0, -0.06, 0.44), Vector3(0.27, 0.10, 0.52), pale, Vector3.ZERO, 0.4, 16)
	if open > 0.0:
		egg(k, Vector3(0, 0.01, 0.42), Vector3(0.21, 0.05, 0.44), Color("ee8a94"), Vector3.ZERO, 0.4, 14)
	k.pop()
	for g: float in [-1.0, 1.0]:
		egg(k, Vector3(g * 0.20, 0.27, 0.04), Vector3(0.16, 0.16, 0.15), c, Vector3.ZERO, 0.4, 13)
		M.eye(k, Vector3(g * 0.20, 0.32, 0.13), 0.105)
		egg(k, Vector3(g * 0.33, 0.0, 0.28), Vector3(0.06, 0.04, 0.04), Color("f0a08c"), Vector3(0, g * 50, 0), 0.3, 8)


static func _croc(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 7, 6, W.LEAF2, W.SUNNY)
	floor_(k, 7, 6)
	var back := RidePath.lay(o, "croc", k, func(k: MeshKit, r: RidePath) -> void:
		r.ribbon(k.paint(SAND, 0.08), [Vector2(-1.42, -0.36), Vector2(-1.06, 0.06), Vector2(-0.88, 0.09), Vector2(-0.80, -0.16)])
		r.ribbon(k, [Vector2(0.80, -0.16), Vector2(0.88, 0.09), Vector2(1.06, 0.06), Vector2(1.42, -0.36)])
		r.ribbon(k.paint(LAKE, 0.95, 0.10), [Vector2(-0.84, -0.12), Vector2(0.84, -0.12)])
		for g: float in [-1.0, 1.0]:
			r.ribbon(k.paint(FOAM, 0.8), [Vector2(g * 0.76 - 0.03, -0.11), Vector2(g * 0.76 + 0.03, -0.11)])
		var st := RidePath.of("croc").length / 44.0
		for i in r.marks(st, st * 0.5):                    # Ufersteine und Schilf
			var t := r.at((i + 0.5) * st)
			var side := Vector3(t.basis.x.x, 0, t.basis.x.z).normalized()
			var g := 1.0 if i % 2 else -1.0
			var p := t.origin + side * g * (1.02 + 0.06 * sin(i * 2.3))
			if p.z > 3.6 and not r.open:
				continue
			if i % 3 == 0:
				for q in 3:
					k.paint(W.LEAF2, 0.2).tube([p, p + Vector3((q - 1) * 0.09, 0.42 + 0.12 * q, 0.03), p + Vector3((q - 1) * 0.24, 0.66 + 0.10 * q, 0.06)], [0.028, 0.024, 0.008], 4)
				k.paint(W.TRUNK, 0.2).push(p + Vector3(0.02, 0.62, 0)).sph(Vector3(0.05, 0.14, 0.05), 7, 5).pop()
			else:
				k.paint(W.ROCK.darkened(0.06 * (i % 3)).lerp(W.MOSS, 0.12 * (i % 2)), 0.1).push(p + Vector3(0, 0.03, 0), Vector3(0, i * 40, 0)).sph(Vector3(0.24, 0.16, 0.19), 9, 5).pop(), Callable(), RidePath.of("croc").length / 44.0 * 6.0)
	# versunkener Tempelbogen über dem Kanal
	var r := RidePath.of("croc")
	var front := k
	for e: Array in [[0.29, W.ORA], [0.70, W.RIVER]]:
		var at := RidePath.of("croc").length * float(e[0])
		var s := r.at(at)
		k = front if at < RidePath.cut("croc").x or at > RidePath.cut("croc").y else back
		k.push(Vector3(s.origin.x, 0, s.origin.z), Vector3(0, rad_to_deg(atan2(s.basis.z.x, s.basis.z.z)), 0))
		for g: float in [-1.0, 1.0]:
			W.stones(k, Vector3(g * 1.26, 0, 0), Vector3(0.60, 2.4, 0.66), 4, 1)
			W.vine(k, Vector3(g * 0.98, 2.75, 0.36), Vector3(g * 1.0, 1.2, 0.40), 0.0, 6, W.BLOOM, 0.10)
		k.paint(W.ROCK.lightened(0.05), 0.1).push(Vector3(0, 2.62, 0)).rbox(Vector3(3.3, 0.46, 0.78), 0.09, 2).pop().push(Vector3(0, 2.98, 0)).rbox(Vector3(2.3, 0.30, 0.66), 0.08, 1).pop()
		for z: float in [0.42, -0.42]:
			W.mask(k, Vector3(0, 2.86, z), 0.50, e[1], 0.0 if z > 0 else 180.0)
		k.pop()
	k = front
	# Inselchen: links und rechts vom Mittelbogen
	for e: Array in [[Vector3(3.55, 0.06, -1.1), 2.6, 1.15], [Vector3(-3.75, 0.06, -0.9), 2.2, 1.05]]:
		tree(k, e[0], e[1], e[2], W.LEAFY.lerp(W.LEAF2, 0.25), [W.ORA, W.SUNNY][int((e[0] as Vector3).x > 0)])
	k.push(Vector3(3.75, 0.08, 0.65), Vector3(0, -30, 0))    # schlafendes Krokodil auf dem Sand
	croc_body(k, Color("5fb56a"))
	k.pop()
	k.push(Vector3(-3.7, 0.08, 0.9), Vector3(0, 24, 0))
	S.egg(k, Vector3(0, 0.10, 0), Vector3(1.0, 0.13, 0.7), SAND, Vector3.ZERO, 0.08, 14)
	for i in 4:                                        # Gelege
		egg(k, Vector3(-0.3 + i * 0.2, 0.30 + 0.02 * (i % 2), 0.05 * (i % 2)), Vector3(0.13, 0.17, 0.13), F.CREAM, Vector3(0, 0, 14 - i * 9), 0.4, 11)
	k.push(Vector3(-0.1, 0.40, 0.22), Vector3.ZERO, Vector3.ONE * 0.42)
	croc_head(k, Color("8ccf6a"), 0.8)
	k.pop()
	k.pop()
	for i in 6:
		W.bush(back if i == 0 else k, Vector3([-6.5, 6.5, -0.05, 0.2, -6.5, 6.5][i], 0.05, [-6.4, -6.4, 1.15, -5.6, 1.4, 1.2][i]), [1.0, 1.1, 0.75, 0.9, 0.5, 0.5][i], [W.LEAFY, W.LEAF2][i % 2], [W.BLOOM, W.ORA, W.SUNNY][i % 3])
	o["croc_base"] = k
	for i in 3:
		k = MeshKit.new()
		var c: Color = [Color("5fb56a"), Color("3fa69a"), Color("9dbb4a")][i]
		croc_body(k, c)
		k.paint(W.THATCH.darkened(0.12), 0.12).push(Vector3(0, 0.30, -0.02)).rbox(Vector3(0.98, 0.26, 1.72), 0.12, 2).pop()       # Korb
		for q in 9:
			k.paint(W.THATCH.lightened(0.08 * (q % 2)), 0.12)
			for g: float in [-1.0, 1.0]:
				k.push(Vector3(g * 0.50, 0.44, -0.78 + q * 0.19)).rbox(Vector3(0.09, 0.36, 0.17), 0.035, 1).pop()
		for z: float in [-0.90, 0.86]:
			k.paint(W.THATCH, 0.12).push(Vector3(0, 0.44, z)).rbox(Vector3(1.04, 0.36, 0.10), 0.04, 1).pop()
		k.paint([W.BLOOM, W.SUNNY, W.ORA][i], 0.3)
		for z: float in [0.32, -0.42]:
			k.push(Vector3(0, 0.36, z)).rbox(Vector3(0.84, 0.12, 0.40), 0.05, 2).pop().push(Vector3(0, 0.64, z - 0.23), Vector3(-8, 0, 0)).rbox(Vector3(0.86, 0.46, 0.10), 0.045, 2).pop()
		for g: float in [-1.0, 1.0]:
			W.vine(k, Vector3(g * 0.55, 0.62, -0.86), Vector3(g * 0.55, 0.62, 0.86), 0.10, 9, [W.BLOOM, W.SUNNY, W.ORA][(i + 1) % 3], 0.075)
		o["croc_boat%d" % i] = k


## Krokodil liegt flach, schaut nach +z, Rücken bei y ≈ 0.35, Länge etwa 3.4
static func croc_body(k: MeshKit, c: Color) -> void:
	egg(k, Vector3(0, 0.08, -0.05), Vector3(0.56, 0.32, 1.10), c, Vector3.ZERO, 0.4, 20)
	egg(k, Vector3(0, -0.02, 0.0), Vector3(0.46, 0.26, 0.98), Color("eef0b4"), Vector3.ZERO, 0.4, 16)
	k.paint(c, 0.4).tube([Vector3(0, 0.08, -0.85), Vector3(0.05, 0.06, -1.30), Vector3(0.20, 0.08, -1.62), Vector3(0.42, 0.16, -1.80)], [0.38, 0.22, 0.13, 0.04], 11)
	for i in 5:
		k.paint(c.darkened(0.16), 0.3).push(Vector3(0.02 + 0.03 * i * i * 0.3, 0.34 - i * 0.055, -0.98 - i * 0.17), Vector3(-20, 0, 0)).lathe([Vector2(0.09 - i * 0.012, -0.03), Vector2(0, 0.17)], 6).pop()
	for g: float in [-1.0, 1.0]:
		for z: float in [0.62, -0.70]:
			egg(k, Vector3(g * 0.60, -0.04, z), Vector3(0.20, 0.10, 0.15), c.darkened(0.06), Vector3(0, g * -24, -g * 14), 0.4, 10)
	k.push(Vector3(0, 0.20, 1.12))
	croc_head(k, c, 0.35)
	k.pop()


# --- Wasserfallsturz --------------------------------------------------------------------------------------------------------------

static func _falls(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 7, 6, W.RIVER, W.BLOOM)
	floor_(k, 7, 6)
	var back := RidePath.lay(o, "falls", k, func(k: MeshKit, r: RidePath) -> void:
		r.ribbon(k.paint(W.ROCK, 0.1), [Vector2(-0.90, -0.40), Vector2(-0.90, 0.24), Vector2(-0.66, 0.24), Vector2(-0.62, -0.10)])
		r.ribbon(k, [Vector2(0.62, -0.10), Vector2(0.66, 0.24), Vector2(0.90, 0.24), Vector2(0.90, -0.40), Vector2(-0.90, -0.40)])
		r.ribbon(k.paint(LAKE, 0.95, 0.12), [Vector2(-0.64, -0.05), Vector2(0.64, -0.05)])
		for g: float in [-0.42, 0.0, 0.42]:
			r.ribbon(k.paint(FOAM, 0.85, 0.08), [Vector2(g - 0.028, -0.035), Vector2(g + 0.028, -0.035)]), func(k: MeshKit, r: RidePath) -> void:
		for j in r.marks(2.0):                      # Säulen
			var p := r.pos(j * 2.0)
			if p.y > 0.8 and r.open or p.y > 0.8 and p.z < -0.9 and not (absf(p.x) < 3.6 and p.z > -4.9):
				for q in int((p.y - 0.3) / 0.55) + 1:
					var y := minf(0.27 + q * 0.55, p.y - 0.62)
					k.paint(W.ROCK.darkened(0.05 * (q % 3)).lerp(W.MOSS, 0.12 * (q % 2)), 0.1).push(Vector3(p.x, y, p.z), Vector3(0, q * 9, 0)).rbox(Vector3(0.80, 0.54, 0.80), 0.09, 1).pop())
	# der Felsentempel, aus dem das Wasser stürzt
	k.push(Vector3(-1.6, 0, -3.55))
	for e: Array in [[-2.25, 1.3, 1.9, 4.2], [2.25, 1.3, 1.9, 4.2]]:
		W.stones(k, Vector3(e[0], 0, 0), Vector3(e[1], e[3], e[2]), 6, 2)
		k.paint(W.MOSS, 0.08).push(Vector3(e[0], e[3], 0)).sph(Vector3(0.80, 0.16, 1.05), 12, 6).pop()
		W.bush(k, Vector3(e[0], float(e[3]) + 0.05, 0.3), 0.85, W.LEAFY, [W.BLOOM, W.ORA][int(e[0] > 0)])
	k.pop()
	for g: float in [-1.0, 1.0]:                       # Wächterköpfe am Fuß
		W.stones(k, Vector3(-1.6 + g * 2.05, 0, -1.9), Vector3(1.0, 1.1, 1.0), 2, 1)
		W.mask(k, Vector3(-1.6 + g * 2.05, 1.85, -1.75), 0.88, [W.ORA, W.BLOOM][int(g > 0)], g * 8)
		k.push(Vector3(-1.6 + g * 1.25, 0, -2.5))
		W.stones(k, Vector3.ZERO, Vector3(0.62, 2.5, 1.1), 4, 1, W.ROCK.darkened(0.05))
		k.pop()
	k.paint(LAKE, 0.95, 0.12).push(Vector3(-3.5, 0.13, 0.55)).lathe([Vector2(1.55, 0), Vector2(0, 0.02)], 26).pop()   # Becken
	for i in 11:
		var a := TAU * i / 11.0
		k.paint(W.ROCK.darkened(0.06 * (i % 3)), 0.1).push(Vector3(-3.5 + cos(a) * 1.62, 0.14, 0.55 + sin(a) * 1.35), Vector3(0, i * 50, 0)).sph(Vector3(0.30, 0.20, 0.24), 9, 5).pop()
	for i in 9:                                        # Gischt am Fuß des Sturzes
		k.paint(FOAM, 0.4, 0.1).push(Vector3(-1.6 + sin(i * 2.1) * 0.95, 0.35, 0.30 + cos(i * 1.3) * 0.30)).ball(0.16 + 0.06 * (i % 3), 8).pop()
	for e: Array in [[2.2, -1.6, 3.4, 1.4], [3.6, 0.6, 2.4, 1.05], [-6.2, -5.9, 3.6, 1.2], [1.0, 0.7, 1.7, 0.8]]:
		tree(back if RidePath.lane("falls", e[0], e[1]) else k, Vector3(e[0], 0.05, e[1]), e[2], e[3], W.LEAFY.lerp(W.LEAF2, 0.2 * (int(absf(e[1])) % 2)), [W.ORA, W.BLOOM][int(e[0] > 0)])
	k.push(Vector3(3.0, 0.08, -3.2), Vector3(0, -34, 0))
	ape(k, 1.25, 1.0, APE, false, W.SUNNY)
	k.pop()
	W.bush(k, Vector3(0.8, 0.05, -4.0), 1.1, W.LEAF2, W.SUNNY)
	o["falls_base"] = k
	k = MeshKit.new()                                  # strömendes Wasser neben der Rinne: Muster wiederholt sich alle 0.8 nach unten
	for g: float in [-1.0, 1.0]:
		var x := g * 1.16
		k.paint(LAKE.lightened(0.12), 0.9, 0.12).push(Vector3(x, 0, 0)).rbox(Vector3(0.52, 0.02, 0.05), 0.005, 1).pop()
		for i in 7:
			for q in 5:
				k.paint([FOAM, LAKE.lightened(0.35), Color("8fe0dc")][(q + i) % 3], 0.85, 0.25).push(Vector3(x + (q - 2) * 0.115, i * 0.8 + 0.16 * ((q * 2) % 5), 0.03 * (q % 2))).sph(Vector3(0.05, 0.36, 0.04), 6, 5).pop()
	o["falls_flow"] = k
	for i in 3:                                        # Einbaum mit Maske am Bug
		k = MeshKit.new()
		var c: Color = [W.ORA, W.RIVER, W.BLOOM][i]
		k.paint(W.TRUNK, 0.2).tube([Vector3(0, 0.46, -1.24), Vector3(0, 0.22, -0.92), Vector3(0, 0.16, -0.2), Vector3(0, 0.16, 0.5), Vector3(0, 0.26, 1.0), Vector3(0, 0.50, 1.26)], [0.14, 0.40, 0.50, 0.49, 0.34, 0.12], 16)
		k.paint(W.TRUNK.lightened(0.30), 0.15).push(Vector3(0, 0.50, -0.08)).sph(Vector3(0.45, 0.17, 0.98), 18, 8).pop()
		for q in 6:
			for g: float in [-1.0, 1.0]:
				k.paint([W.SUNNY, F.CREAM, c][q % 3], 0.3).push(Vector3(g * 0.495, 0.28, -0.85 + q * 0.31), Vector3(45, 0, 0)).rbox(Vector3(0.05, 0.15, 0.15), 0.012, 1).pop()
		for z: float in [0.36, -0.40]:
			k.paint(c, 0.35).push(Vector3(0, 0.40, z)).rbox(Vector3(0.82, 0.12, 0.40), 0.05, 2).pop().push(Vector3(0, 0.70, z - 0.24), Vector3(-8, 0, 0)).rbox(Vector3(0.84, 0.50, 0.11), 0.05, 2).pop()
			k.paint(F.GOLD, 0.8).rod(Vector3(-0.40, 0.74, z + 0.34), Vector3(0.40, 0.74, z + 0.34), 0.028, 6)
			for g: float in [-1.0, 1.0]:
				k.rod(Vector3(g * 0.40, 0.44, z + 0.32), Vector3(g * 0.40, 0.74, z + 0.34), 0.025, 5)
		W.mask(k, Vector3(0, 0.50, 1.24), 0.36, c)
		o["falls_boat%d" % i] = k


# --- Tukanflug ----------------------------------------------------------------------------------------------------------------------

const PERCH := 6.1                                     ## so hoch sitzt die drehbare Krone

static func toucan(k: MeshKit, c: Color, chest: Color, beak: Array) -> void:
	egg(k, Vector3(0, 0.16, 0.0), Vector3(0.42, 0.32, 0.72), c, Vector3(-6, 0, 0), 0.35, 20)
	egg(k, Vector3(0, 0.40, 0.66), Vector3(0.28, 0.27, 0.27), c, Vector3.ZERO, 0.35, 17)
	k.paint(c, 0.35).tube([Vector3(0, 0.22, 0.40), Vector3(0, 0.38, 0.62)], [0.27, 0.25], 12)
	egg(k, Vector3(0, 0.25, 0.60), Vector3(0.24, 0.30, 0.26), chest, Vector3(-16, 0, 0), 0.3, 15)
	for g: float in [-1.0, 1.0]:
		egg(k, Vector3(g * 0.17, 0.47, 0.78), Vector3(0.125, 0.125, 0.09), Color("59c3e8"), Vector3(0, g * 30, 0), 0.35, 11)
		M.eye(k, Vector3(g * 0.19, 0.48, 0.83), 0.078, Vector3(g * 0.7, 0, 1))
		egg(k, Vector3(g * 0.13, -0.12, -0.05), Vector3(0.09, 0.05, 0.13), Color("6fb8d8"), Vector3.ZERO, 0.3, 8)
	# der Riesenschnabel in Farbstufen
	k.push(Vector3(0, 0.42, 0.86), Vector3(8, 0, 0))
	k.paint(beak[0], 0.6).tube([Vector3(0, 0.02, 0), Vector3(0, 0.05, 0.26)], [0.19, 0.185], 14)
	k.paint(beak[1], 0.6).tube([Vector3(0, 0.05, 0.25), Vector3(0, 0.05, 0.50), Vector3(0, 0.02, 0.68)], [0.186, 0.165, 0.14], 14)
	k.paint(beak[2], 0.6).tube([Vector3(0, 0.02, 0.67), Vector3(0, -0.06, 0.84), Vector3(0, -0.15, 0.92)], [0.141, 0.09, 0.02], 13)
	k.paint(NIGHT, 0.4).tube([Vector3(-0.187, -0.02, 0.06), Vector3(-0.165, -0.01, 0.45), Vector3(-0.09, -0.06, 0.74)], 0.012, 4)
	k.tube([Vector3(0.187, -0.02, 0.06), Vector3(0.165, -0.01, 0.45), Vector3(0.09, -0.06, 0.74)], 0.012, 4)
	k.pop()
	for i in 3:
		k.paint([c, chest, c][i], 0.35).push(Vector3((i - 1) * 0.13, 0.16, -0.92), Vector3(8, (1 - i) * -13, 0)).sph(Vector3(0.10, 0.05, 0.42), 9, 6).pop()
	for i in 3:
		k.paint(c, 0.35).push(Vector3((i - 1) * 0.05, 0.64, 0.58), Vector3(-34, 0, (1 - i) * 18)).lathe([Vector2(0.04, 0), Vector2(0, 0.17)], 6).pop()


static func _toucan(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, W.SUNNY, W.RIVER)
	floor_(k, 5, 5)
	k.push(Vector3(0, 0, -1.0))
	k.paint(W.MOSS, 0.08).push(Vector3(0, 0.08, 0)).sph(Vector3(2.1, 0.30, 2.0), 22, 7).pop()
	k.paint(W.TRUNK, 0.1).lathe([Vector2(1.45, 0.05), Vector2(0.92, 0.55), Vector2(0.66, 1.5), Vector2(0.55, 3.2), Vector2(0.60, 4.9), Vector2(0.80, 5.5), Vector2(0, 5.55)], 16)
	for i in 6:
		var a := TAU * i / 6.0 + 0.2
		k.paint(W.TRUNK.darkened(0.07), 0.1).tube([Vector3(cos(a) * 0.62, 1.2, sin(a) * 0.62), Vector3(cos(a) * 1.10, 0.42, sin(a) * 1.10), Vector3(cos(a) * 1.85, 0.05, sin(a) * 1.85)], [0.14, 0.18, 0.06], 7)
	for i in 3:                                        # Ranken winden sich hinauf
		var pts := []
		for q in 15:
			var a := i * 2.1 + q * 0.42
			var rr := lerpf(0.90, 0.58, q / 14.0)
			pts.push_back(Vector3(cos(a) * rr, 0.6 + q * 0.32, sin(a) * rr))
		k.paint(W.LEAFY.darkened(0.12), 0.15).tube(pts, 0.05, 5, false)
		for q in range(1, 14, 2):
			W.leaf(k, pts[q], Vector3(-20, rad_to_deg(i * 2.1 + q * 0.42) * -1.0 + 90.0, 0), 0.34, 0.10, W.LEAF2, 0.4)
	for i in 6:
		W.bush(k, Vector3(cos(i * 1.05 + 0.5) * 1.75, 0.15, sin(i * 1.05 + 0.5) * 1.7), 0.62, [W.LEAFY, W.LEAF2][i % 2], [W.BLOOM, W.SUNNY, W.ORA][i % 3])
	k.push(Vector3(0, 3.05, 0.56))                     # Baumgesicht
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.20, 0.10, 0.0), 0.12)
	egg(k, Vector3(0, -0.10, 0.06), Vector3(0.11, 0.16, 0.12), W.TRUNK.lightened(0.10), Vector3.ZERO, 0.2, 10)
	M.smile(k, Vector3(0, -0.34, 0.03), 0.18, 0.028, 0.04)
	k.pop()
	k.pop()
	for g: float in [-1.0, 1.0]:
		tree(k, Vector3(g * 4.35, 0.05, -5.3), 2.6, 1.05, W.LEAFY.lerp(W.LEAF2, 0.2), [W.ORA, W.BLOOM][int(g > 0)])
		W.bush(k, Vector3(g * 4.45, 0.05, 2.3), 0.55, W.LEAFY, W.SUNNY)
	o["toucan_base"] = k
	k = MeshKit.new()                                  # Krone dreht sich, Mitte im Ursprung
	for i in 16:
		var a := TAU * i / 16.0
		W.leaf(k, Vector3(sin(a) * 0.35, 0.10, cos(a) * 0.35), Vector3(4, rad_to_deg(a), 0), 2.55, 0.46, W.LEAFY.lightened(0.06 * (i % 3)), 0.20)
	for i in 11:
		var a := TAU * i / 11.0 + 0.2
		W.leaf(k, Vector3(sin(a) * 0.25, 0.30, cos(a) * 0.25), Vector3(-18, rad_to_deg(a), 0), 1.75, 0.38, W.LEAF2.lightened(0.05 * (i % 3)), 0.32)
	W.flower(k, Vector3(0, 0.55, 0), 0.75, W.BLOOM)
	W.flower(k, Vector3(0, 0.74, 0), 0.48, W.SUNNY)
	k.paint(W.TRUNK, 0.2).push(Vector3(0, -0.10, 0)).cyl(0.85, 0.20, 0.05, 20).pop()
	for i in 6:
		var a := TAU * i / 6.0
		k.paint(W.TRUNK.lightened(0.1), 0.2).rod(Vector3(0, 0.02, 0), Vector3(sin(a) * 2.7, 0.0, cos(a) * 2.7), 0.085, 7)
		k.paint(F.GOLD, 0.8).push(Vector3(sin(a) * 2.7, -0.02, cos(a) * 2.7)).ball(0.13, 9).pop()
	o["toucan_crown"] = k
	k = MeshKit.new()                                  # Liane, Länge 1 nach +z
	k.paint(W.LEAFY.darkened(0.2), 0.2).rod(Vector3.ZERO, Vector3(0, 0, 1), 0.035, 6)
	for i in 7:
		k.paint([W.LEAF2, W.LEAFY][i % 2], 0.2).push(Vector3(0.03, 0.03, 0.08 + i * 0.13), Vector3(20, i * 77, 40)).sph(Vector3(0.10, 0.018, 0.020), 6, 4).pop()
	o["toucan_vine"] = k
	for i in 3:
		k = MeshKit.new()
		toucan(k, [Color("3c4452"), Color("4b8f4f"), Color("3a6fa8")][i], [F.CREAM, W.SUNNY, F.CREAM][i], [[W.SUNNY, W.ORA, Color("d94b4b")], [Color("e2494f"), W.SUNNY, W.RIVER], [W.ORA, W.SUNNY, Color("3c4452")]][i])
		var c: Color = [W.BLOOM, W.ORA, W.RIVER][i]
		k.paint(c, 0.3).push(Vector3(0, 0.40, -0.16)).rbox(Vector3(0.88, 0.12, 0.48), 0.05, 2).pop().push(Vector3(0, 0.70, -0.44), Vector3(-9, 0, 0)).rbox(Vector3(0.90, 0.58, 0.12), 0.055, 2).pop()
		k.paint(W.TRUNK, 0.3).push(Vector3(0, 0.28, -0.14)).rbox(Vector3(0.70, 0.16, 0.44), 0.05, 1).pop()
		k.paint(F.GOLD, 0.8).tube([Vector3(-0.42, 0.44, 0.06), Vector3(-0.38, 0.70, 0.14), Vector3(0.38, 0.70, 0.14), Vector3(0.42, 0.44, 0.06)], 0.030, 6)
		k.push(Vector3(0, 1.64, -0.78), Vector3(0, 0, 0))                       # Bügel oben, hier greift die Liane
		for g: float in [-1.0, 1.0]:
			k.paint(W.BAMB, 0.35).tube([Vector3(g * 0.46, -1.20, 0.30), Vector3(g * 0.50, -0.45, 0.02), Vector3(g * 0.28, 0.0, 0), Vector3(0, 0.10, 0)], 0.034, 6)
		k.pop()
		o["toucan_bird%d" % i] = k
	k = MeshKit.new()                                  # Flügel nach +x
	for i in 5:
		k.paint([Color("4f5a6c"), Color("5a6679"), Color("67748a")][i % 3], 0.35).push(Vector3(0.40 + 0.11 * i, 0.0, -0.02 - i * 0.09), Vector3(0, 12 + i * 9, 0)).sph(Vector3(0.50 - i * 0.03, 0.045, 0.14), 11, 5).pop()
	egg(k, Vector3(0.24, 0.02, 0.04), Vector3(0.32, 0.075, 0.24), Color("4f5a6c"), Vector3.ZERO, 0.35, 12)
	k.paint(W.SUNNY, 0.35).push(Vector3(0.46, 0.05, 0.02)).sph(Vector3(0.26, 0.035, 0.07), 9, 5).pop()
	o["toucan_wing"] = k


# --- Elefantendusche -----------------------------------------------------------------------------------------------------------------

## Elefant, etwa 1.9 · s hoch, schaut nach +z, Rüssel als eigenes Teil. Rückenhöhe 1.30 · s
static func elephant(k: MeshKit, c: Color, blanket: Color) -> void:
	egg(k, Vector3(0, 0.84, -0.12), Vector3(0.52, 0.50, 0.66), c, Vector3.ZERO, 0.2, 22)
	for g: float in [-1.0, 1.0]:
		for z: float in [0.24, -0.48]:
			k.paint(c.darkened(0.04), 0.2).push(Vector3(g * 0.28, 0, z)).lathe([Vector2(0, 0), Vector2(0.18, 0), Vector2(0.19, 0.06), Vector2(0.165, 0.30), Vector2(0.20, 0.75)], 12).pop()
			for i in 3:
				egg(k, Vector3(g * 0.28 + (i - 1) * 0.085, 0.06, z + 0.165), Vector3(0.042, 0.045, 0.03), F.CREAM, Vector3.ZERO, 0.5, 7)
		k.paint(c, 0.2).push(Vector3(g * 0.56, 1.24, 0.46), Vector3(0, g * -34, g * 6)).sph(Vector3(0.36, 0.40, 0.065), 18, 11).pop()
		k.paint(Color("f2b8bd"), 0.2).push(Vector3(g * 0.575, 1.23, 0.505), Vector3(0, g * -34, g * 6)).sph(Vector3(0.27, 0.31, 0.04), 15, 9).pop()
	egg(k, Vector3(0, 1.22, 0.62), Vector3(0.40, 0.39, 0.36), c, Vector3.ZERO, 0.2, 20)
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.20, 1.30, 0.90), 0.085)
		egg(k, Vector3(g * 0.29, 1.14, 0.86), Vector3(0.075, 0.05, 0.035), Color("f29a9a"), Vector3(0, g * 34, 0), 0.2, 9)
		k.paint(F.CREAM, 0.6).tube([Vector3(g * 0.17, 1.02, 0.84), Vector3(g * 0.21, 0.92, 1.02), Vector3(g * 0.20, 0.99, 1.16)], [0.052, 0.044, 0.012], 8)
	M.smile(k, Vector3(0, 0.98, 0.93), 0.12, 0.018, 0.02)
	k.paint(c, 0.2).tube([Vector3(0, 0.92, -0.74), Vector3(0.05, 0.70, -0.86), Vector3(0.08, 0.50, -0.82)], [0.05, 0.035, 0.03], 6)
	k.paint(c.darkened(0.35), 0.1).push(Vector3(0.08, 0.44, -0.82)).sph(Vector3(0.05, 0.09, 0.05), 7, 5).pop()
	k.paint(blanket, 0.2).push(Vector3(0, 0.90, -0.16)).sph(Vector3(0.545, 0.47, 0.42), 22, 12).pop()
	k.paint(F.GOLD, 0.7)
	for i in 5:
		for g: float in [-1.0, 1.0]:
			k.push(Vector3(g * 0.53, 0.78, -0.46 + i * 0.15)).ball(0.035, 6).pop()
	for i in 3:
		W.flower(k, Vector3((i - 1) * 0.15, 1.60 - absf(i - 1) * 0.03, 0.66), 0.11, [W.BLOOM, W.SUNNY, W.ORA][i], Vector3(20, 0, (1 - i) * 16))


static func trunk(k: MeshKit, c: Color, s := 1.0) -> void:      ## Rüssel, Ansatz im Ursprung, nach vorn oben gebogen; Spitze (0, 0.62, 0.62) · s
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * s)
	k.paint(c, 0.2).tube([Vector3(0, 0.02, -0.12), Vector3(0, -0.10, 0.14), Vector3(0, -0.10, 0.36), Vector3(0, 0.10, 0.54), Vector3(0, 0.36, 0.58), Vector3(0, 0.62, 0.62)], [0.17, 0.155, 0.13, 0.115, 0.10, 0.105], 12)
	k.paint(c.darkened(0.10), 0.2)
	for e: Array in [[-0.10, 0.22, 100.0, 0.148], [-0.06, 0.42, 66.0, 0.128], [0.12, 0.545, 22.0, 0.116], [0.28, 0.572, 8.0, 0.106]]:
		k.push(Vector3(0, e[0], e[1]), Vector3(e[2], 0, 0)).torus(e[3], 0.014, 14, 4).pop()
	k.paint(Color("f2b8bd"), 0.3).push(Vector3(0, 0.625, 0.622), Vector3(4, 0, 0)).cyl(0.075, 0.03, 0.01, 11).pop()
	k.pop()


static func _jumbo(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, W.RIVER, W.ORA)
	floor_(k, 5, 5)
	k.push(Vector3(0, 0, -1.0))
	k.paint(SAND, 0.08).push(Vector3(0, 0.05, 0)).cyl(4.15, 0.08, 0.02, 44).pop()
	for i in 26:                                       # Fußspuren im Sand
		var a := TAU * i / 26.0
		k.paint(SAND.darkened(0.10), 0.05).push(Vector3(cos(a) * (3.05 + 0.24 * (1 if i % 2 else -1)), 0.135, sin(a) * (3.05 + 0.24 * (1 if i % 2 else -1)))).cyl(0.17, 0.012, 0.0, 10).pop()
	k.paint(LAKE, 0.95, 0.12).push(Vector3(0, 0.08, 0)).cyl(1.95, 0.10, 0.02, 36).pop()
	for i in 18:
		var a := TAU * i / 18.0
		k.paint(W.ROCK.darkened(0.05 * (i % 3)).lerp(W.MOSS, 0.12 * (i % 2)), 0.1).push(Vector3(cos(a) * 2.02, 0.16, sin(a) * 2.02), Vector3(0, -rad_to_deg(a), 0)).rbox(Vector3(0.34, 0.26, 0.66), 0.11, 2).pop()
	for i in 5:
		var a := i * 1.3
		k.paint(W.LEAF2, 0.3).push(Vector3(cos(a) * 1.55, 0.20, sin(a) * 1.55)).cyl(0.26, 0.025, 0.01, 12).pop()
		if i % 2 == 0:
			W.flower(k, Vector3(cos(a) * 1.55, 0.23, sin(a) * 1.55), 0.17, W.BLOOM)
	W.stones(k, Vector3(0, 0.05, 0), Vector3(1.7, 0.62, 1.7), 1, 2)
	k.pop()
	for e: Array in [[-4.35, -5.35, 2.6], [4.35, -5.35, 3.0]]:
		tree(k, Vector3(e[0], 0.05, e[1]), e[2], 1.05, W.LEAFY, [W.SUNNY, W.BLOOM][int(e[0] > 0)])
	for g: float in [-1.0, 1.0]:                       # Seifen- und Bürstenständer
		W.bush(k, Vector3(g * 4.45, 0.05, 2.35), 0.6, W.LEAF2, W.ORA)
	o["jumbo_base"] = k
	k = MeshKit.new()                                  # Mama Elefant in der Mitte
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * 1.45)
	elephant(k, Color("9aa6bd"), W.BLOOM)
	k.pop()
	k.push(Vector3(0, 2.42, 0.80), Vector3(-8, 0, 0))    # Duschhaube
	k.paint(Color("bff0f2"), 0.7).push(Vector3(0, -0.06, 0)).sph(Vector3(0.52, 0.36, 0.48), 20, 10).pop()
	k.paint(F.CREAM, 0.4).push(Vector3(0, -0.12, 0)).torus(0.50, 0.07, 24, 6).pop()
	for i in 7:
		k.paint([W.BLOOM, W.SUNNY][i % 2], 0.4).push(Vector3(cos(i * 2.4) * 0.34, 0.14 + 0.03 * (i % 3), sin(i * 2.4) * 0.32)).ball(0.05, 7).pop()
	k.pop()
	o["jumbo_mama"] = k
	k = MeshKit.new()
	trunk(k, Color("9aa6bd"), 1.5)
	o["jumbo_nose"] = k
	for i in 3:
		k = MeshKit.new()
		var c: Color = [Color("a9b3c9"), Color("b7aecb"), Color("9dbdc4")][i]
		var b: Color = [W.ORA, W.RIVER, W.SUNNY][i]
		elephant(k, c, b)
		k.paint(W.THATCH.darkened(0.1), 0.12).push(Vector3(0, 1.40, -0.18)).rbox(Vector3(0.98, 0.18, 0.86), 0.08, 2).pop()       # Korbsitz
		for g: float in [-1.0, 1.0]:
			k.paint(W.THATCH, 0.12).push(Vector3(g * 0.47, 1.58, -0.18)).rbox(Vector3(0.10, 0.34, 0.86), 0.045, 2).pop()
		k.paint(b, 0.25).push(Vector3(0, 1.51, -0.12)).rbox(Vector3(0.84, 0.10, 0.48), 0.045, 2).pop().push(Vector3(0, 1.80, -0.54), Vector3(-8, 0, 0)).rbox(Vector3(0.96, 0.58, 0.12), 0.055, 2).pop()
		k.paint(F.GOLD, 0.8).rod(Vector3(-0.46, 1.84, 0.20), Vector3(0.46, 1.84, 0.20), 0.030, 6)
		for g: float in [-1.0, 1.0]:
			k.rod(Vector3(g * 0.46, 1.60, 0.22), Vector3(g * 0.46, 1.84, 0.20), 0.026, 5)
		o["jumbo_calf%d" % i] = k
		k = MeshKit.new()
		trunk(k, c)
		o["jumbo_trunk%d" % i] = k


# --- Chamäleonkreisel ---------------------------------------------------------------------------------------------------------------

const HUES := ["6cc24a", "f0903c", "35b3a4", "d95f9c"]

## sitzt auf seinem Ast, schaut nach +z; Augen und Zunge sind eigene Teile
static func _cham_body(k: MeshKit, c: Color) -> void:
	var c2 := c.lightened(0.28)
	egg(k, Vector3(0, 0.95, -0.25), Vector3(0.52, 0.66, 0.98), c, Vector3(-10, 0, 0), 0.4, 24)
	egg(k, Vector3(0, 0.72, -0.10), Vector3(0.43, 0.46, 0.80), c2, Vector3(-10, 0, 0), 0.4, 18)
	for i in 9:                                        # Rückenkamm
		var u := i / 8.0
		k.paint(c.darkened(0.18), 0.35).push(Vector3(0, 1.48 + 0.16 * sin(u * PI), 0.42 - u * 1.42), Vector3(-10 - u * 26, 0, 0)).lathe([Vector2(0.10, -0.06), Vector2(0, 0.19)], 6).pop()
	for i in 7:                                        # Tupfen
		for g: float in [-1.0, 1.0]:
			egg(k, Vector3(g * 0.475, 1.0 + 0.24 * sin(i * 1.9), 0.38 - i * 0.20), Vector3(0.06, 0.115, 0.10), [c2, c.darkened(0.16)][i % 2], Vector3(0, 0, -g * 8), 0.4, 9)
	k.paint(c, 0.4).tube([Vector3(0, 1.02, 0.45), Vector3(0, 1.34, 0.86)], [0.40, 0.38], 14)
	egg(k, Vector3(0, 1.45, 1.06), Vector3(0.50, 0.42, 0.56), c, Vector3.ZERO, 0.4, 22)
	k.paint(c.darkened(0.10), 0.4).push(Vector3(0, 1.62, 0.78), Vector3(-34, 0, 0)).push(Vector3.ZERO, Vector3.ZERO, Vector3(0.62, 1, 1)).lathe([Vector2(0.46, -0.05), Vector2(0.38, 0.26), Vector2(0.15, 0.58), Vector2(0, 0.64)], 14).pop().pop()
	egg(k, Vector3(0, 1.32, 1.22), Vector3(0.43, 0.25, 0.48), c2, Vector3.ZERO, 0.4, 18)
	k.paint(NIGHT, 0.4).tube([Vector3(-0.42, 1.42, 1.28), Vector3(-0.28, 1.31, 1.60), Vector3(0, 1.28, 1.70), Vector3(0.28, 1.31, 1.60), Vector3(0.42, 1.42, 1.28)], 0.022, 5)
	for g: float in [-1.0, 1.0]:
		egg(k, Vector3(g * 0.07, 1.52, 1.60), Vector3(0.025, 0.02, 0.02), NIGHT, Vector3.ZERO, 0.4, 6)
		for z: float in [0.42, -0.72]:
			k.paint(c.darkened(0.05), 0.4).tube([Vector3(g * 0.36, 0.72, z), Vector3(g * 0.74, 0.62, z + 0.10), Vector3(g * 0.50, 0.24, z + 0.16), Vector3(g * 0.24, 0.08, z + 0.14)], [0.17, 0.14, 0.12, 0.13], 10)
	var tail := []                                     # Ringelschwanz
	var rad := []
	for i in 26:
		var u := i / 25.0
		var a := u * TAU * 1.7
		var rr := lerpf(0.62, 0.10, u)
		tail.push_back(Vector3(0.10 * u, 0.98 - 0.62 + rr * cos(a) + 0.0, -1.38 - rr * sin(a) - 0.0))
		rad.push_back(lerpf(0.24, 0.07, u))
	k.paint(c, 0.4).tube([Vector3(0, 0.92, -0.95), tail[0]], [0.36, 0.24], 11)
	k.tube(tail, rad, 10)


static func _chameleon(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, W.ORA, W.LEAF2)
	floor_(k, 5, 5)
	k.push(Vector3(0, 0, -1.0))
	k.paint(W.MOSS, 0.08).push(Vector3(0, 0.08, 0)).cyl(4.05, 0.07, 0.02, 40).pop()
	k.paint(W.TRUNK, 0.1).lathe([Vector2(1.7, 0.05), Vector2(1.18, 0.28), Vector2(0.95, 0.70), Vector2(0, 0.72)], 16)
	for i in 14:
		var a := TAU * i / 14.0
		W.bush(k, Vector3(cos(a) * 3.88, 0.10, sin(a) * 3.88), 0.42, [W.LEAFY, W.LEAF2][i % 2], [W.BLOOM, W.SUNNY, W.ORA, Color("b07fe0")][i % 4])
	k.pop()
	for g: float in [-1.0, 1.0]:
		tree(k, Vector3(g * 4.4, 0.05, -5.35), 2.5, 1.0, W.LEAFY.lerp(W.LEAF2, 0.3), [W.SUNNY, W.BLOOM][int(g > 0)])
	o["chameleon_base"] = k
	k = MeshKit.new()                                  # Blätterscheibe mit Käferplätzen, Mitte im Ursprung
	for i in 10:
		W.leaf(k, Vector3(0, 0.0, 0), Vector3(-1, i * 36, 0), 3.55, 0.98, W.LEAFY.lightened(0.05 * (i % 3)), 0.02)
	k.paint(W.TRUNK, 0.15).push(Vector3(0, -0.16, 0)).lathe([Vector2(0, 0), Vector2(0.9, 0), Vector2(1.35, 0.14), Vector2(1.35, 0.26), Vector2(0, 0.28)], 22).pop()
	k.paint(W.TRUNK.lightened(0.24), 0.15).push(Vector3(0, 0.12, 0)).cyl(1.26, 0.03, 0.01, 22).pop()
	k.paint(W.BAMB, 0.35).push(Vector3(0, 0.06, 0)).torus(3.42, 0.06, 48, 6).pop()
	o["chameleon_disc"] = k
	k = MeshKit.new()                                  # Aststumpf, auf dem es hockt
	k.paint(W.TRUNK, 0.12).push(Vector3(0, 0.6, 0)).cyl(0.52, 0.86, 0.06, 14).pop().push(Vector3(0, 1.40, 1.0), Vector3(-90, 0, 0)).cyl(0.17, 2.1, 0.05, 10).pop()
	W.leaf(k, Vector3(0.1, 1.42, 0.9), Vector3(-20, 70, 0), 0.5, 0.14, W.LEAF2, 0.4)
	o["chameleon_perch"] = k
	for i in 3:                                        # Marienkäferwagen, Fahrt nach +z
		k = MeshKit.new()
		var c: Color = [Color("e2494f"), W.SUNNY, W.RIVER][i]
		k.paint(NIGHT, 0.4).push(Vector3(0, 0.12, 0)).sph(Vector3(0.50, 0.16, 0.62), 16, 7).pop()
		for g: float in [-1.0, 1.0]:
			k.paint(c, 0.6).push(Vector3(g * 0.42, 0.34, -0.10), Vector3(0, 0, -g * 20)).sph(Vector3(0.17, 0.32, 0.62), 16, 10).pop()
			for q in 3:
				egg(k, Vector3(g * 0.575, 0.38 + 0.08 * (q % 2), -0.42 + q * 0.30), Vector3(0.035, 0.085, 0.085), NIGHT, Vector3(0, 0, -g * 18), 0.5, 9)
			k.paint(NIGHT, 0.4).tube([Vector3(g * 0.10, 0.56, 0.66), Vector3(g * 0.18, 0.80, 0.76), Vector3(g * 0.26, 0.84, 0.86)], 0.022, 5).push(Vector3(g * 0.26, 0.85, 0.87)).ball(0.05, 7).pop()
			M.eye(k, Vector3(g * 0.14, 0.42, 0.82), 0.085)
		egg(k, Vector3(0, 0.36, 0.62), Vector3(0.32, 0.26, 0.26), NIGHT.lightened(0.12), Vector3.ZERO, 0.4, 15)
		k.paint(F.CREAM, 0.3).push(Vector3(0, 0.34, -0.10)).rbox(Vector3(0.78, 0.12, 0.44), 0.05, 2).pop()
		k.paint(c, 0.6).push(Vector3(0, 0.64, -0.40), Vector3(-9, 0, 0)).rbox(Vector3(0.84, 0.60, 0.13), 0.06, 2).pop()
		k.paint(F.GOLD, 0.8).rod(Vector3(-0.38, 0.64, 0.24), Vector3(0.38, 0.64, 0.24), 0.028, 6)
		o["chameleon_bug%d" % i] = k
	for i in 4:
		k = MeshKit.new()
		_cham_body(k, Color(HUES[i]))
		o["chameleon_skin%d" % i] = k
	k = MeshKit.new()                                  # Drehauge, schaut nach +z, Mitte im Ursprung
	k.paint(Color("f3e08a"), 0.4).sph(Vector3(0.25, 0.25, 0.24), 15, 10)
	k.paint(Color("e2b84a"), 0.4).push(Vector3(0, 0, 0.10), Vector3(90, 0, 0)).torus(0.19, 0.035, 18, 5).pop()
	k.paint(Color.WHITE, 0.4).push(Vector3(0, 0, 0.17)).sph(Vector3(0.15, 0.15, 0.10), 13, 8).pop()
	k.paint(W.DARK, 0.9).push(Vector3(0, 0, 0.245)).sph(Vector3(0.075, 0.085, 0.04), 11, 7).pop()
	k.paint(Color.WHITE, 0.9, 0.5).push(Vector3(0.028, 0.035, 0.28)).ball(0.022, 6).pop()
	o["chameleon_eye"] = k
	k = MeshKit.new()                                  # Zunge, Länge 1 nach +z
	k.paint(Color("f0708c"), 0.6).rod(Vector3.ZERO, Vector3(0, 0, 0.94), 0.055, 8)
	o["chameleon_tongue"] = k
	k = MeshKit.new()
	k.paint(Color("f0708c"), 0.6).ball(0.13, 11)
	o["chameleon_tip"] = k
	k = MeshKit.new()                                  # die freche Fliege
	k.paint(NIGHT, 0.5).sph(Vector3(0.13, 0.12, 0.17), 11, 8)
	for g: float in [-1.0, 1.0]:
		k.paint(Color("d8f6ff"), 0.9, 0.15).push(Vector3(g * 0.17, 0.12, -0.05), Vector3(0, g * -30, g * 24)).sph(Vector3(0.18, 0.015, 0.09), 9, 4).pop()
		M.eye(k, Vector3(g * 0.07, 0.06, 0.15), 0.055)
	o["chameleon_fly"] = k


# --- Wipfelturm ------------------------------------------------------------------------------------------------------------------------

static func _treetop(o: Dictionary) -> void:
	var k := MeshKit.new()
	W.queue(k, 5, 5, W.LEAF2, W.BLOOM)
	floor_(k, 5, 5)
	k.push(Vector3(0, 0, -1.0))
	k.paint(W.MOSS, 0.08).push(Vector3(0, 0.08, 0)).sph(Vector3(2.7, 0.22, 2.6), 24, 7).pop()
	var prof := []
	for i in 19:
		var u := i / 18.0
		prof.push_back(Vector2(lerpf(1.15, 0.72, pow(u, 0.6)) + 0.05 * sin(u * 30.0) + 0.75 * exp(-u * 16.0), 0.05 + u * 7.2))
	k.paint(W.TRUNK, 0.08).lathe(prof, 20)
	for i in 8:
		var a := TAU * i / 8.0 + 0.39
		k.paint(W.TRUNK.darkened(0.09), 0.08).tube([Vector3(cos(a) * 2.1, 0.06, sin(a) * 2.1), Vector3(cos(a) * 1.25, 0.55, sin(a) * 1.25), Vector3(cos(a) * 0.92, 2.6, sin(a) * 0.92), Vector3(cos(a) * 0.74, 7.0, sin(a) * 0.74)], [0.08, 0.20, 0.12, 0.09], 7)
	for i in 4:                                        # Führungsseile der Nester
		var a := TAU * i / 4.0 + PI * 0.25
		for g: float in [-0.32, 0.32]:
			var side := Vector3(cos(a), 0, -sin(a)) * g
			k.paint(W.THATCH.darkened(0.15), 0.2).rod(Vector3(sin(a) * 1.28, 0.2, cos(a) * 1.28) + side, Vector3(sin(a) * 1.28, 6.9, cos(a) * 1.28) + side, 0.045, 5)
		k.paint(W.TRUNK, 0.1).tube([Vector3(sin(a) * 0.6, 6.7, cos(a) * 0.6), Vector3(sin(a) * 1.5, 7.0, cos(a) * 1.5), Vector3(sin(a) * 2.5, 7.35, cos(a) * 2.5)], [0.24, 0.19, 0.11], 8)
	for i in 10:                                       # Krone
		var a := TAU * i / 10.0
		var rr := 2.0 + 0.45 * (i % 2)
		k.paint(W.LEAFY.lerp(W.LEAF2, 0.4 * (i % 3) * 0.5), 0.08).push(Vector3(sin(a) * rr, 7.75 + 0.28 * (i % 3), cos(a) * rr)).sph(Vector3(1.25, 0.72, 1.25), 14, 8).pop()
	k.paint(W.LEAF2, 0.08).push(Vector3(0, 8.35, 0)).sph(Vector3(1.9, 0.80, 1.9), 18, 9).pop()
	for i in 9:
		var a := i * 2.4
		W.flower(k, Vector3(sin(a) * 2.55, 8.45 + 0.1 * (i % 3), cos(a) * 2.55), 0.28, [W.BLOOM, W.SUNNY, W.ORA][i % 3], Vector3(cos(a) * 18, 0, -sin(a) * 18))
	for i in 8:
		var a := TAU * i / 8.0
		W.vine(k, Vector3(sin(a) * 2.9, 7.5, cos(a) * 2.9), Vector3(sin(a) * 2.95, 6.9 - 0.3 * (i % 2), cos(a) * 2.95), 0.0, 6, Color(0, 0, 0, 0), 0.13)
	k.push(Vector3(0, 0, 1.18))                        # Türchen unten
	k.paint(W.TRUNK.darkened(0.25), 0.15).push(Vector3(0, 0.1, -0.05)).prism(W._arch(0.42, 1.25), 0.14).pop()
	k.paint(W.ORA, 0.3).push(Vector3(0, 0.1, 0.0)).prism(W._arch(0.33, 1.12), 0.14).pop()
	k.paint(F.GOLD, 0.8).push(Vector3(0.18, 0.60, 0.09)).ball(0.05, 7).pop()
	k.pop()
	k.pop()
	for g: float in [-1.0, 1.0]:
		W.bush(k, Vector3(g * 4.2, 0.05, -5.0), 1.2, W.LEAFY, [W.BLOOM, W.SUNNY][int(g > 0)])
		W.bush(k, Vector3(g * 4.35, 0.05, 2.2), 0.6, W.LEAF2, W.ORA)
	o["treetop_base"] = k
	for i in 2:                                        # Nest mit drei Plätzen, Blick nach +z, Stamm liegt bei z = -1.15
		k = MeshKit.new()
		var c: Color = [W.BLOOM, W.RIVER][i]
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3(1.28, 1, 0.80))
		k.paint(W.THATCH.darkened(0.10), 0.1).lathe([Vector2(0, -0.34), Vector2(0.55, -0.28), Vector2(0.90, 0.02), Vector2(0.98, 0.30), Vector2(0.86, 0.32), Vector2(0.80, 0.10), Vector2(0, 0.06)], 22)
		k.pop()
		for q in 34:                                   # Zweige
			var a := q * 2.39996
			var y := -0.18 + 0.50 * fposmod(q * 0.37, 1.0)
			var rr := lerpf(0.72, 0.97, clampf((y + 0.2) / 0.4, 0.0, 1.0))
			var p := Vector3(cos(a) * rr * 1.28, y, sin(a) * rr * 0.80)
			var t := Vector3(-sin(a) * 1.28, 0.25 * sin(q * 1.7), cos(a) * 0.80).normalized() * 0.42
			k.paint([W.THATCH, W.TRUNK.lightened(0.15), W.BAMB][q % 3], 0.1).rod(p - t, p + t, 0.035, 5)
		k.paint(c, 0.3).push(Vector3(0, 0.12, 0.02)).rbox(Vector3(2.0, 0.14, 0.46), 0.06, 2).pop().push(Vector3(0, 0.46, -0.30), Vector3(-7, 0, 0)).rbox(Vector3(2.05, 0.64, 0.12), 0.055, 2).pop()
		k.paint(F.GOLD, 0.8).tube([Vector3(-1.02, 0.30, 0.18), Vector3(-0.95, 0.50, 0.42), Vector3(0.95, 0.50, 0.42), Vector3(1.02, 0.30, 0.18)], 0.034, 6)
		for g: float in [-1.0, 1.0]:                   # Halterung am Stamm und ein Ei
			k.paint(W.TRUNK, 0.2).rod(Vector3(g * 0.32, 0.55, -0.42), Vector3(g * 0.32, 0.62, -1.02), 0.06, 6)
			W.leaf(k, Vector3(g * 1.05, 0.25, 0.1), Vector3(-10, g * 80, 0), 0.55, 0.15, W.LEAFY, 0.4)
		egg(k, Vector3(1.08, 0.40, -0.16), Vector3(0.13, 0.17, 0.13), F.CREAM, Vector3(0, 0, -14), 0.4, 11)
		egg(k, Vector3(-1.08, 0.40, -0.16), Vector3(0.13, 0.17, 0.13), c.lightened(0.45), Vector3(0, 0, 14), 0.4, 11)
		o["treetop_nest%d" % i] = k
	k = MeshKit.new()                                  # Papageienmama oben
	W.parrot(k, 1.5, Color("e2494f"))
	o["treetop_mama"] = k


# --- Super und Mega -----------------------------------------------------------------------------------------------------------------------

static func _more(o: Dictionary) -> void:
	var k := G._new(o, "ape_2")
	for i in 3:
		k.push(Vector3([-4.6, 0.6, 5.2][i], 0.08, [1.3, -6.3, -5.9][i]), Vector3(0, [20, 0, -30][i], 0))
		ape(k, 1.15, 1.0, APE.lightened(0.04 * i), false, W.APE_SCARF[i])
		k.pop()
	k = G._new(o, "ape_3")                             # König Banane thront über der Bahn
	W.stones(k, Vector3(-1.75, 0, -4.15), Vector3(1.3, 1.5, 1.2), 2, 2)
	k.push(Vector3(-1.75, 1.5, -4.15), Vector3(0, 12, 0))
	ape(k, 2.0, 0.35, APE, true, W.BLOOM)
	k.paint(F.GOLD, 0.85).push(Vector3(0, 2.32, -0.02)).lathe([Vector2(0.40, 0), Vector2(0.42, 0.20), Vector2(0.37, 0.20), Vector2(0.36, 0.0)], 18).pop()
	for i in 7:
		var a := TAU * i / 7.0
		k.push(Vector3(cos(a) * 0.40, 2.50, -0.02 + sin(a) * 0.40)).lathe([Vector2(0.09, 0), Vector2(0, 0.26)], 6).pop()
	k.pop()

	k = G._new(o, "croc_2")
	for g: float in [-1.0, 1.0]:
		for z: float in [1.6, -6.4]:
			W.torch(k, Vector3(g * 6.6, 0.05, z), 1.9)
	W.vine(k, Vector3(-6.6, 1.8, -6.4), Vector3(6.6, 1.8, -6.4), 0.5, 40, W.BLOOM, 0.17)
	k = G._new(o, "croc_3")                            # Riesenkrokodil gähnt hinten in der Mitte
	k.push(Vector3(0.0, 1.05, -6.15), Vector3(-6, 0, 0), Vector3.ONE * 2.3)
	croc_head(k, Color("6fbf5c"), 1.3)
	k.pop()
	k.paint(F.GOLD, 0.85).push(Vector3(0, 1.55, -6.45), Vector3(-10, 0, 0)).lathe([Vector2(0.46, 0), Vector2(0.56, 0.42), Vector2(0.48, 0.42), Vector2(0.40, 0.05)], 18).pop()

	k = G._new(o, "falls_2")
	for g: float in [-1.0, 1.0]:
		W.torch(k, Vector3(-1.6 + g * 2.25, 4.25, -2.9), 1.0)
	W.parrot_at(k, Vector3(0.62, 4.25, -3.9), 1.0, Color("e2494f"))
	W.parrot_at(k, Vector3(-3.82, 4.25, -3.9), 1.0, Color("3f8fd8"))
	k = G._new(o, "falls_3")                           # Regenbogen über dem Wasserfall
	for i in 5:
		var pts := []
		for q in 23:
			var a := PI * q / 22.0
			var rr := 3.3 - i * 0.22
			pts.push_back(Vector3(-1.6 - cos(a) * rr, 3.4 + sin(a) * rr * 0.95, -3.0))
		k.paint([Color("ef5f6b"), Color("f8a24a"), Color("f8d85a"), Color("6fcf74"), Color("5aa9ea")][i], 0.5, 0.3).tube(pts, 0.12, 7, false)

	k = G._new(o, "toucan_2")
	for i in 5:
		var a := PI + PI * i / 4.0
		var p := Vector3(cos(a) * 4.5, 0, -1.0 + sin(a) * 4.0)
		W.bamboo(k, p, p + Vector3(0, 2.7, 0), 0.08)
		W.flower(k, p + Vector3(0, 2.72, 0), 0.46, [W.BLOOM, W.ORA, W.SUNNY][i % 3])
	k = G._new(o, "toucan_3")                          # goldenes Nest mit Eiern ganz oben
	k.push(Vector3(0, PERCH + 0.95, -1.0))
	k.paint(F.GOLD, 0.8).lathe([Vector2(0.4, 0), Vector2(0.95, 0.22), Vector2(1.05, 0.55), Vector2(0.92, 0.55), Vector2(0.6, 0.25), Vector2(0, 0.2)], 22)
	for i in 3:
		egg(k, Vector3(sin(i * 2.1) * 0.36, 0.62, cos(i * 2.1) * 0.36), Vector3(0.30, 0.40, 0.30), [W.BLOOM, W.RIVER, W.SUNNY][i].lightened(0.3), Vector3(cos(i * 2.1) * 12, 0, -sin(i * 2.1) * 12), 0.6, 15)
	k.pop()

	k = G._new(o, "jumbo_2")
	for i in 9:                                        # Seifenblasenbogen hinten
		var a := PI * i / 8.0
		k.paint(Color("dff8ff").lerp([Color("ffd0ec"), Color("c8f4ff"), Color("fff0b8")][i % 3], 0.5), 0.95, 0.25).push(Vector3(-cos(a) * 4.0, 1.4 + sin(a) * 3.4, -5.0)).ball(0.34 + 0.12 * (i % 3), 13).pop()
	k = G._new(o, "jumbo_3")                           # Elefantendenkmal mit Fontäne
	for g: float in [-1.0, 1.0]:
		W.stones(k, Vector3(g * 3.6, 0, -4.9), Vector3(1.2, 1.2, 1.2), 2, 1)
		k.push(Vector3(g * 3.6, 1.2, -5.0), Vector3(0, -g * 24, 0), Vector3.ONE * 1.1)
		elephant(k, F.GOLD.lightened(0.12), W.BLOOM)
		k.push(Vector3(0, 1.15, 0.90))
		trunk(k, F.GOLD.lightened(0.12))
		k.pop()
		k.pop()

	k = G._new(o, "chameleon_2")
	for i in 5:
		var a := PI + PI * i / 4.0
		var p := Vector3(cos(a) * 4.45, 0.05, -1.0 + sin(a) * 4.1)
		k.paint(F.CREAM, 0.3).push(p).lathe([Vector2(0.20, 0), Vector2(0.14, 1.0 + 0.4 * (i % 2)), Vector2(0, 1.05 + 0.4 * (i % 2))], 10).pop()        # Riesenpilze
		k.paint(Color(HUES[i % 4]), 0.4).push(p + Vector3(0, 0.95 + 0.4 * (i % 2), 0)).lathe([Vector2(0.72, 0), Vector2(0.66, 0.22), Vector2(0.36, 0.44), Vector2(0, 0.52)], 16).pop()
		for q in 5:
			k.paint(F.CREAM, 0.3).push(p + Vector3(cos(q * 1.3) * 0.44, 1.30 + 0.4 * (i % 2), sin(q * 1.3) * 0.44)).sph(Vector3(0.09, 0.06, 0.09), 7, 4).pop()
	k = G._new(o, "chameleon_3")                       # Farbkleckse regnen als Regenbogenring
	for i in 24:
		var a := TAU * i / 24.0
		k.paint(Color(HUES[i % 4]).lightened(0.1), 0.6, 0.4).push(Vector3(cos(a) * 4.0, 4.5 + 0.22 * sin(i * 1.6), -1.0 + sin(a) * 4.0)).ball(0.19 + 0.06 * (i % 2), 10).pop()
	for i in 4:
		var a := TAU * i / 4.0 + 0.78
		W.bamboo(k, Vector3(cos(a) * 4.1, 0, -1.0 + sin(a) * 4.1), Vector3(cos(a) * 4.0, 4.5, -1.0 + sin(a) * 4.0), 0.07)

	k = G._new(o, "treetop_2")
	for g: float in [-1.0, 1.0]:                       # Baumhäuschen in der Krone
		k.push(Vector3(g * 2.65, 7.75, 0.55), Vector3(0, g * 20, 0))
		k.paint(W.BAMB, 0.2).cyl(0.62, 0.85, 0.03, 12)
		k.paint(Color("ffe39a"), 0.4, 1.2).push(Vector3(0, 0.45, 0.60)).sph(Vector3(0.18, 0.20, 0.04), 11, 7).pop()
		W.roof(k, Vector3(0, 0.80, 0), 0.98, 0.62, 10)
		k.pop()
	k = G._new(o, "treetop_3")
	for i in 14:                                       # Sternfrüchte leuchten rund um die Krone
		var a := TAU * i / 14.0
		k.paint(F.GOLD, 0.8, 0.9).push(Vector3(sin(a) * 3.55, 7.5 + 0.35 * sin(i * 2.1), -1.0 + cos(a) * 3.55), Vector3(0, rad_to_deg(a), 0)).prism(MeshKit.star(5, 0.30, 0.14), 0.10).pop()
	for i in 4:
		var a := TAU * i / 4.0
		W.torch(k, Vector3(sin(a) * 3.3, 0.05, -1.0 + cos(a) * 3.0 + (0.0 if i else 0.0)), 1.4)
