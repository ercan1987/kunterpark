class_name DinoKit
extends RefCounted
## Saurier als Baukasten: rund, freundlich, große Augen. Alle schauen nach +z und stehen auf y = 0.
## Auch Eier, Knochen, Fußspuren und Nester. Benutzt von Landschaft, Kleid, Bahnen und Geschichte im Dinoland.

const M := preload("res://scripts/gfx/models.gd")
const LEAF := Color("6fae4e")
const TEAL := Color("3fa39a")
const SUN := Color("f3b13f")
const RUST := Color("d9683c")
const PLUM := Color("8d6bc0")
const SKY := Color("5aa5d8")
const ROSE := Color("ee7f8f")
const BELLY := Color("ffeec4")
const BONE := Color("fbf1da")
const HORN := Color("fff3d6")
const TONGUE := Color("f4848c")
const MOUTH := Color("8f3440")
const COATS := [LEAF, RUST, TEAL, SUN, PLUM, SKY, ROSE]


static func ell(k: MeshKit, p: Vector3, r: Vector3, c: Color, rot := Vector3.ZERO, seg := 12, gloss := 0.3) -> void:
	k.paint(c, gloss).push(p, rot).sph(r, seg, maxi(5, seg * 2 / 3)).pop()


## Dicker Schlauch mit hellem Bauch und dunklerem Rücken: Farbe nach Richtung der Fläche
static func hide(k: MeshKit, pts: Array, radii: Array, c: Color, belly := BELLY, seg := 14, from := -0.45) -> void:
	var first := k.v.size()
	k.paint(c, 0.3).tube(pts, radii, seg)
	for i in range(first, k.v.size()):
		var y := k.n[i].y
		var t := MeshKit.tune(belly) if MeshKit.recolor else belly
		k.c[i] = k.c[i].lerp(t, smoothstep(from + 0.12, from - 0.12, y)).darkened(0.07 * smoothstep(0.4, 0.95, y))


## Tupfen auf dem Rücken, entlang einer Linie
static func spots(k: MeshKit, pts: Array, radii: Array, c: Color, n := 9, size := 0.12) -> void:
	for i in n:
		var t := (i + 0.5) / n * (pts.size() - 1)
		var a := int(t)
		var p: Vector3 = (pts[a] as Vector3).lerp(pts[mini(a + 1, pts.size() - 1)], t - a)
		var r := lerpf(radii[a], radii[mini(a + 1, radii.size() - 1)], t - a)
		var w := sin(i * 2.4) * 1.0
		var d := Vector3(sin(w), cos(w), 0)
		k.paint(c, 0.3).push(p + d * r * 0.965, Vector3(0, 0, -rad_to_deg(w))).sph(Vector3(size, size * 0.25, size * (0.8 + 0.4 * absf(sin(i * 1.7)))) * minf(1.0, r * 2.6), 8, 4).pop()


## Säulenbein mit drei Zehen, p = Hüfte, h = bis zum Boden
static func leg(k: MeshKit, p: Vector3, h: float, r: float, c: Color, z := 0.0, claws := true) -> void:
	k.paint(c, 0.3).tube([p + Vector3(0, r * 0.4, 0), p + Vector3(0, -h * 0.45, z * 0.5), Vector3(p.x, p.y - h + r * 0.35, p.z + z)], [r * 1.12, r * 0.92, r * 0.86], 10)
	ell(k, Vector3(p.x, p.y - h + r * 0.38, p.z + z + r * 0.18), Vector3(r * 1.02, r * 0.42, r * 1.18), c, Vector3.ZERO, 11)
	if claws:
		for i in 3:
			ell(k, Vector3(p.x + (i - 1) * r * 0.62, p.y - h + r * 0.24, p.z + z + r * (1.22 if i == 1 else 1.05)), Vector3(r * 0.24, r * 0.22, r * 0.26), HORN, Vector3.ZERO, 7)


static func eyes(k: MeshKit, p: Vector3, r: float, look := Vector3(0.45, 0.05, 0.9), lid := Color(0, 0, 0, 0)) -> void:
	for g: float in [-1.0, 1.0]:
		var q := Vector3(p.x * g, p.y, p.z)
		if lid.a > 0.0:
			ell(k, q + Vector3(-g * r * 0.25, r * 0.12, -r * 0.35), Vector3.ONE * r * 1.22, lid, Vector3.ZERO, 11)
		M.eye(k, q, r, Vector3(look.x * g, look.y, look.z))


static func cheeks(k: MeshKit, p: Vector3, r: float) -> void:
	for g: float in [-1.0, 1.0]:
		ell(k, Vector3(p.x * g, p.y, p.z), Vector3(r, r * 0.62, r * 0.35), ROSE.lerp(BELLY, 0.2), Vector3(0, g * 35, 0), 8, 0.2)


# --- Saurier -------------------------------------------------------------------------------------------------------

## Kopf des T-Rex: Mittelpunkt des Hinterkopfs in p, Größe s. jaw = Grad, wie weit das Maul offen ist
static func rex_head(k: MeshKit, p: Vector3, s: float, c: Color, jaw := 14.0, c2 := BELLY) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	ell(k, Vector3(0, 0.06, -0.02), Vector3(0.44, 0.42, 0.46), c, Vector3.ZERO, 18)
	k.paint(c, 0.3).push(Vector3(0, 0.02, 0.46), Vector3(-4, 0, 0)).rbox(Vector3(0.66, 0.42, 0.78), 0.19, 4).pop()
	for g: float in [-1.0, 1.0]:              # Nüstern, Brauen, Backenknochen
		ell(k, Vector3(g * 0.15, 0.225, 0.74), Vector3(0.075, 0.055, 0.075), c.lightened(0.08), Vector3.ZERO, 9)
		ell(k, Vector3(g * 0.165, 0.235, 0.80), Vector3(0.028, 0.020, 0.028), MOUTH, Vector3.ZERO, 7)
	k.push(Vector3(0, -0.10, 0.02), Vector3(jaw, 0, 0))      # Unterkiefer
	k.paint(c2.lerp(c, 0.25), 0.3).push(Vector3(0, -0.13, 0.40)).rbox(Vector3(0.58, 0.20, 0.74), 0.095, 3).pop()
	k.paint(MOUTH, 0.3).push(Vector3(0, -0.035, 0.40)).rbox(Vector3(0.48, 0.03, 0.66), 0.014, 1).pop()
	ell(k, Vector3(0, -0.010, 0.46), Vector3(0.17, 0.045, 0.27), TONGUE, Vector3(-4, 0, 0), 12, 0.5)
	for i in 7:
		var u := (i - 3) / 3.0
		k.paint(Color.WHITE, 0.6).push(Vector3(u * 0.225, -0.05, 0.73 - 0.20 * u * u)).lathe([Vector2(0.036, 0), Vector2(0.024, 0.055), Vector2(0, 0.095)], 7).pop()
	k.pop()
	k.paint(MOUTH, 0.3).push(Vector3(0, -0.165, 0.42), Vector3(-4, 0, 0)).rbox(Vector3(0.54, 0.05, 0.66), 0.02, 1).pop()
	for i in 9:
		var u := (i - 4) / 4.0
		k.paint(Color.WHITE, 0.6).push(Vector3(u * 0.275, -0.16, 0.80 - 0.42 * pow(absf(u), 2.6)), Vector3(180, 0, 0)).lathe([Vector2(0.040, 0), Vector2(0.028, 0.055), Vector2(0, 0.105)], 7).pop()
	eyes(k, Vector3(0.255, 0.33, 0.24), 0.135, Vector3(0.35, 0.02, 0.95), c)
	cheeks(k, Vector3(0.335, 0.0, 0.44), 0.075)
	for i in 4:                                # Zackenkamm
		k.paint(c.darkened(0.16), 0.3).push(Vector3(0, 0.44 - 0.08 * i * i * 0.35, 0.02 - i * 0.14), Vector3(-24 - i * 18, 0, 0)).lathe([Vector2(0.075, -0.05), Vector2(0, 0.16)], 7).pop()
	k.pop()


## Ganzer T-Rex, 2.45 hoch
static func rex(k: MeshKit, c := RUST, jaw := 14.0, c2 := BELLY) -> void:
	var pts := [Vector3(0, 0.62, -1.75), Vector3(0, 0.66, -1.25), Vector3(0, 0.82, -0.75), Vector3(0, 1.02, -0.18), Vector3(0, 1.26, 0.14), Vector3(0, 1.62, 0.22), Vector3(0, 1.90, 0.24)]
	var rad := [0.03, 0.13, 0.28, 0.50, 0.46, 0.33, 0.30]
	hide(k, pts, rad, c, c2, 18, -0.38)
	ell(k, Vector3(0, 1.10, 0.20), Vector3(0.36, 0.44, 0.38), c2, Vector3(-18, 0, 0), 16)
	spots(k, pts, rad, c.darkened(0.16), 9, 0.17)
	for i in 6:
		var q: Vector3 = (pts[1] as Vector3).lerp(pts[4], i / 5.0)
		k.paint(c.darkened(0.16), 0.3).push(Vector3(0, q.y + lerpf(0.13, 0.42, i / 5.0), q.z - 0.05), Vector3(-26, 0, 0)).lathe([Vector2(0.075, -0.05), Vector2(0, 0.15)], 7).pop()
	for g: float in [-1.0, 1.0]:
		ell(k, Vector3(g * 0.37, 0.84, -0.12), Vector3(0.22, 0.38, 0.32), c, Vector3(-14, 0, g * 6), 14)
		leg(k, Vector3(g * 0.38, 0.56, -0.06), 0.56, 0.17, c, 0.10)
		k.paint(c, 0.3).tube([Vector3(g * 0.36, 1.36, 0.40), Vector3(g * 0.46, 1.20, 0.58), Vector3(g * 0.38, 1.18, 0.74)], [0.085, 0.07, 0.055], 8)
		for i in 2:
			ell(k, Vector3(g * (0.35 + i * 0.07), 1.17, 0.80), Vector3(0.024, 0.024, 0.045), HORN, Vector3.ZERO, 6)
	rex_head(k, Vector3(0, 2.02, 0.30), 0.98, c, jaw, c2)


## Langhals. Länge ungefähr 3.4, Kopf auf 3.1. neck false: nur der Rumpf (der Hals bewegt sich einzeln)
static func longneck(k: MeshKit, c := TEAL, neck := true, c2 := BELLY) -> void:
	var pts := [Vector3(0, 0.50, -2.05), Vector3(0, 0.62, -1.55), Vector3(0, 0.88, -1.0), Vector3(0, 1.08, -0.42), Vector3(0, 1.10, 0.15), Vector3(0, 1.20, 0.58)]
	var rad := [0.03, 0.12, 0.30, 0.56, 0.56, 0.38]
	hide(k, pts, rad, c, c2, 18, -0.42)
	spots(k, pts, rad, c.darkened(0.15), 10, 0.19)
	for g: float in [-1.0, 1.0]:
		leg(k, Vector3(g * 0.32, 0.80, 0.34), 0.80, 0.19, c)
		leg(k, Vector3(g * 0.34, 0.80, -0.52), 0.80, 0.20, c)
	if neck:
		longneck_neck(k, Vector3(0, 1.22, 0.52), c, 1.0, c2)


## Hals mit Kopf ab Ansatz p, s = Größe; oben schaut der Kopf nach vorn
static func longneck_neck(k: MeshKit, p: Vector3, c := TEAL, s := 1.0, c2 := BELLY) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	var pts := [Vector3(0, -0.10, -0.10), Vector3(0, 0.35, 0.22), Vector3(0, 0.90, 0.40), Vector3(0, 1.45, 0.42), Vector3(0, 1.80, 0.50)]
	hide(k, pts, [0.36, 0.27, 0.20, 0.17, 0.17], c, c2, 14, -0.55)
	spots(k, pts, [0.36, 0.27, 0.20, 0.17, 0.17], c.darkened(0.15), 5, 0.11)
	longneck_head(k, Vector3(0, 1.93, 0.62), c, 1.0, c2)
	k.pop()


static func longneck_head(k: MeshKit, p: Vector3, c := TEAL, s := 1.0, c2 := BELLY) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	ell(k, Vector3(0, 0.02, -0.02), Vector3(0.23, 0.22, 0.25), c, Vector3.ZERO, 14)
	ell(k, Vector3(0, -0.05, 0.22), Vector3(0.20, 0.145, 0.21), c.lerp(c2, 0.45), Vector3.ZERO, 13)
	for g: float in [-1.0, 1.0]:
		ell(k, Vector3(g * 0.07, 0.035, 0.385), Vector3(0.020, 0.014, 0.014), MOUTH, Vector3.ZERO, 6)
	eyes(k, Vector3(0.145, 0.11, 0.13), 0.080, Vector3(0.4, 0.05, 0.9), c)
	cheeks(k, Vector3(0.185, -0.045, 0.23), 0.045)
	M.smile(k, Vector3(0, -0.075, 0.425), 0.085, 0.013, 0.04)
	k.pop()


## Dreihorn, 2.2 lang, 1.35 hoch
static func trice(k: MeshKit, c := SUN, c2 := BELLY, frill := RUST) -> void:
	var pts := [Vector3(0, 0.38, -1.15), Vector3(0, 0.46, -0.85), Vector3(0, 0.66, -0.45), Vector3(0, 0.72, 0.05), Vector3(0, 0.72, 0.38)]
	var rad := [0.03, 0.14, 0.40, 0.46, 0.34]
	hide(k, pts, rad, c, c2, 17, -0.42)
	spots(k, pts, rad, c.darkened(0.14), 7, 0.15)
	for g: float in [-1.0, 1.0]:
		leg(k, Vector3(g * 0.27, 0.48, 0.24), 0.48, 0.145, c)
		leg(k, Vector3(g * 0.28, 0.48, -0.42), 0.48, 0.15, c)
	trice_head(k, Vector3(0, 0.80, 0.55), 1.0, c, c2, frill)


static func trice_head(k: MeshKit, p: Vector3, s: float, c := SUN, c2 := BELLY, frill := RUST) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.push(Vector3(0, 0.12, 0.02), Vector3(-24, 0, 0))       # Nackenschild
	k.paint(frill, 0.3).push(Vector3(0, 0.12, 0)).sph(Vector3(0.58, 0.50, 0.09), 22, 10).pop()
	k.paint(c2, 0.25).push(Vector3(0, 0.12, 0.035)).sph(Vector3(0.45, 0.38, 0.08), 20, 9).pop()
	for i in 9:
		var a := PI * (-0.06 + 1.12 * i / 8.0)
		ell(k, Vector3(cos(a) * 0.585, 0.12 + sin(a) * 0.505, 0.0), Vector3(0.085, 0.085, 0.07), HORN, Vector3.ZERO, 8)
	k.pop()
	ell(k, Vector3(0, 0.0, 0.18), Vector3(0.30, 0.28, 0.34), c, Vector3.ZERO, 16)
	ell(k, Vector3(0, -0.09, 0.45), Vector3(0.19, 0.18, 0.20), c.lerp(c2, 0.45), Vector3.ZERO, 13)
	ell(k, Vector3(0, -0.10, 0.62), Vector3(0.095, 0.11, 0.09), HORN.darkened(0.12), Vector3.ZERO, 10)
	k.paint(HORN, 0.4)
	for g: float in [-1.0, 1.0]:
		k.tube([Vector3(g * 0.16, 0.22, 0.22), Vector3(g * 0.21, 0.42, 0.36), Vector3(g * 0.20, 0.55, 0.60)], [0.072, 0.052, 0.012], 8)
	k.tube([Vector3(0, 0.04, 0.56), Vector3(0, 0.19, 0.68)], [0.062, 0.010], 8)
	eyes(k, Vector3(0.21, 0.10, 0.36), 0.080, Vector3(0.55, 0.02, 0.85), c)
	cheeks(k, Vector3(0.225, -0.06, 0.45), 0.045)
	M.smile(k, Vector3(0, -0.17, 0.655), 0.09, 0.013, 0.04)
	k.pop()


## Stachelplatten-Saurier, 2.4 lang, 1.5 hoch
static func stego(k: MeshKit, c := LEAF, plates := RUST, c2 := BELLY) -> void:
	var pts := [Vector3(0, 0.46, -1.40), Vector3(0, 0.50, -1.02), Vector3(0, 0.70, -0.55), Vector3(0, 0.80, -0.05), Vector3(0, 0.66, 0.42), Vector3(0, 0.56, 0.72)]
	var rad := [0.03, 0.13, 0.36, 0.44, 0.28, 0.17]
	hide(k, pts, rad, c, c2, 17, -0.42)
	for i in 8:
		var t := i / 7.0
		var q: Vector3 = (pts[1] as Vector3).lerp(pts[2], t / 0.35) if t < 0.35 else (pts[2] as Vector3).lerp(pts[3], (t - 0.35) / 0.35) if t < 0.7 else (pts[3] as Vector3).lerp(pts[4], (t - 0.7) / 0.3)
		var r := lerpf(0.14, 0.40, sin(t * PI * 0.8))
		var h := 0.15 + 0.17 * sin((t * 0.9 + 0.08) * PI)
		k.paint(plates.lerp(SUN, 0.25 * (i % 2)), 0.35).push(q + Vector3(0.10 * (1 if i % 2 else -1), r + h * 0.55, 0), Vector3(0, 90, 8 * (1 if i % 2 else -1))).sph(Vector3(h * 0.82, h * 1.15, 0.045), 9, 7).pop()
	for g: float in [-1.0, 1.0]:
		leg(k, Vector3(g * 0.25, 0.52, 0.24), 0.52, 0.13, c)
		leg(k, Vector3(g * 0.27, 0.56, -0.42), 0.56, 0.15, c)
		for i in 2:
			k.paint(HORN, 0.4).tube([Vector3(g * 0.05, 0.52, -1.10 - i * 0.16), Vector3(g * 0.26, 0.66, -1.20 - i * 0.18)], [0.04, 0.008], 6)
	k.push(Vector3(0, 0.62, 0.92), Vector3.ZERO, Vector3.ONE * 0.95)
	longneck_head(k, Vector3.ZERO, c, 1.0, c2)
	k.pop()


## Flugsaurier, Spannweite 2.8. wings false: Flügel bewegen sich einzeln (ptero_wing)
static func ptero(k: MeshKit, c := PLUM, wings := true, c2 := BELLY) -> void:
	hide(k, [Vector3(0, 0.02, -0.62), Vector3(0, 0.0, -0.32), Vector3(0, 0.0, 0.05), Vector3(0, 0.10, 0.38), Vector3(0, 0.22, 0.58)], [0.03, 0.17, 0.24, 0.15, 0.11], c, c2, 13, -0.30)
	ptero_head(k, Vector3(0, 0.30, 0.68), 1.0, c)
	for g: float in [-1.0, 1.0]:
		k.paint(c.darkened(0.08), 0.3).tube([Vector3(g * 0.10, -0.10, -0.40), Vector3(g * 0.12, -0.18, -0.66)], [0.045, 0.02], 6)
		if wings:
			ptero_wing(k, g, c)


static func ptero_head(k: MeshKit, p: Vector3, s: float, c := PLUM) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	ell(k, Vector3.ZERO, Vector3(0.17, 0.16, 0.20), c, Vector3.ZERO, 13)
	k.paint(SUN, 0.45).push(Vector3(0, 0.0, 0.14), Vector3(94, 0, 0)).lathe([Vector2(0.115, 0), Vector2(0.075, 0.24), Vector2(0, 0.56)], 11).pop()
	k.paint(SUN.darkened(0.14), 0.45).push(Vector3(0, -0.07, 0.13), Vector3(104, 0, 0)).lathe([Vector2(0.085, 0), Vector2(0.05, 0.2), Vector2(0, 0.42)], 9).pop()
	k.paint(RUST, 0.35).push(Vector3(0, 0.13, -0.05), Vector3(-58, 0, 0)).lathe([Vector2(0.085, 0), Vector2(0.055, 0.2), Vector2(0, 0.46)], 9).pop()
	eyes(k, Vector3(0.115, 0.075, 0.10), 0.066, Vector3(0.6, 0.05, 0.8), c)
	k.pop()


## Flügel ab der Schulter (Ursprung), zeigt nach g * x
static func ptero_wing(k: MeshKit, g: float, c := PLUM, at := Vector3(0.16, 0.06, 0.12), s := 1.0) -> void:
	k.push(Vector3(at.x * g, at.y, at.z), Vector3.ZERO, Vector3.ONE * s)
	for side in 2:
		var first := k.v.size()
		for i in 13:
			var u := i / 12.0
			var lead := 0.10 + 0.10 * sin(u * PI) - 0.34 * u * u
			var trail := lerpf(-0.52, -0.50, u) + 0.17 * absf(sin(u * PI * 3.0)) - 0.02
			if i == 12:
				trail = lead - 0.03
			for q in 4:
				k.paint((SUN if q == 3 else c.lerp(SUN, 0.30 * q / 3.0)) if side == 0 else c.lerp(BELLY, 0.45), 0.3)
				k._vert(Vector3(g * u * 1.26, 0.03 * sin(u * PI) + (0.012 if side == 0 else -0.012), lerpf(lead, trail, q / 3.0)), Vector3(0, 1.0 if side == 0 else -1.0, 0))
		k._grid(first, 4, 13)
	var bone := []
	for i in 7:
		var u := i / 6.0
		bone.push_back(Vector3(g * u * 1.26, 0.03 * sin(u * PI), 0.10 + 0.10 * sin(u * PI) - 0.34 * u * u))
	k.paint(c.darkened(0.10), 0.3).tube(bone, [0.075, 0.062, 0.055, 0.050, 0.042, 0.032, 0.012], 8)
	for i in 3:
		ell(k, Vector3(g * (0.60 + i * 0.045), 0.03, 0.215 - i * 0.01), Vector3(0.018, 0.018, 0.045), HORN, Vector3.ZERO, 5)
	k.pop()


## Flitzer (Raptor), 1.35 hoch, mit Federschopf
static func raptor(k: MeshKit, c := SKY, crest := RUST, run := 0.0, c2 := BELLY, legs := true) -> void:
	var pts := [Vector3(0, 0.86, -1.10), Vector3(0, 0.80, -0.70), Vector3(0, 0.72, -0.30), Vector3(0, 0.74, 0.06), Vector3(0, 0.96, 0.30), Vector3(0, 1.16, 0.38)]
	var rad := [0.02, 0.075, 0.20, 0.22, 0.13, 0.12]
	hide(k, pts, rad, c, c2, 14, -0.35)
	for i in 6:                                # Streifen
		var q: Vector3 = (pts[1] as Vector3).lerp(pts[3], i / 5.0)
		k.paint(c.darkened(0.22), 0.3).push(q + Vector3(0, lerpf(0.07, 0.195, i / 5.0), 0)).sph(Vector3(lerpf(0.05, 0.13, i / 5.0), 0.022, 0.035), 8, 4).pop()
	if legs:
		for g: float in [-1.0, 1.0]:
			raptor_leg(k, g, c, run * g)
	for g: float in [-1.0, 1.0]:
		k.paint(c, 0.3).tube([Vector3(g * 0.15, 0.84, 0.18), Vector3(g * 0.22, 0.70, 0.28), Vector3(g * 0.17, 0.72, 0.42)], [0.055, 0.045, 0.03], 7)
	k.push(Vector3(0, 1.27, 0.46))
	ell(k, Vector3.ZERO, Vector3(0.155, 0.15, 0.18), c, Vector3.ZERO, 13)
	ell(k, Vector3(0, -0.035, 0.20), Vector3(0.115, 0.085, 0.18), c.lerp(c2, 0.35), Vector3.ZERO, 12)
	eyes(k, Vector3(0.105, 0.07, 0.08), 0.062, Vector3(0.5, 0.05, 0.85), c)
	M.smile(k, Vector3(0, -0.055, 0.365), 0.06, 0.010, 0.05)
	for i in 5:
		k.paint([crest, SUN][i % 2], 0.3).push(Vector3((i - 2) * 0.03, 0.13, -0.05 - 0.02 * i), Vector3(-34 - i * 7, 0, (2 - i) * 12)).sph(Vector3(0.026, 0.13, 0.045), 7, 5).pop()
	k.pop()


static func raptor_leg(k: MeshKit, g: float, c: Color, swing := 0.0, at := Vector3(0.17, 0.66, -0.16)) -> void:
	k.push(Vector3(g * at.x, at.y, at.z), Vector3(swing, 0, 0))
	ell(k, Vector3(0, -0.08, 0.02), Vector3(0.095, 0.19, 0.14), c, Vector3(-16, 0, 0), 10)
	k.paint(c, 0.3).tube([Vector3(0, -0.20, 0.06), Vector3(0, -0.40, -0.06), Vector3(0, -0.61, 0.02)], [0.065, 0.045, 0.042], 7)
	for i in 3:
		ell(k, Vector3((i - 1) * 0.055, -0.625, 0.10), Vector3(0.030, 0.026, 0.085), c.darkened(0.1), Vector3(0, (i - 1) * 18, 0), 7)
	k.pop()


# --- Eier, Knochen, Spuren -----------------------------------------------------------------------------------------

## Ei mit Tupfen, steht auf p, Höhe h
static func egg(k: MeshKit, p: Vector3, h: float, c := BELLY, dots := TEAL, tilt := Vector3.ZERO, seg := 18) -> void:
	k.push(p, tilt, Vector3.ONE * h)
	k.paint(c, 0.45).lathe([Vector2(0, 0), Vector2(0.17, 0.015), Vector2(0.30, 0.11), Vector2(0.365, 0.28), Vector2(0.355, 0.46), Vector2(0.29, 0.68), Vector2(0.18, 0.87), Vector2(0.08, 0.97), Vector2(0, 1.0)], seg)
	for i in 9:
		var a := i * 2.4
		var y := 0.18 + 0.075 * i
		var r := 0.365 * sqrt(maxf(0.0, 1.0 - pow((y - 0.34) / (0.68 if y > 0.34 else 0.36), 2.0)))
		k.paint(dots, 0.4).push(Vector3(cos(a) * r, y, sin(a) * r), Vector3(0, 90 - rad_to_deg(a), 0)).sph(Vector3(0.075, 0.065, 0.018) * (0.7 + 0.5 * absf(sin(i * 2.1))), 9, 5).pop()
	k.pop()


## Untere oder obere Eierschale mit Zackenrand; r Radius, h Höhe, offen nach oben (oder umgedreht)
static func half_egg(k: MeshKit, p: Vector3, r: float, h: float, c := BELLY, dots := TEAL, lid := false, n := 9) -> void:
	k.push(p, Vector3(180 if lid else 0, 0, 0), Vector3(r, h, r))
	for side in 2:
		var first := k.v.size()
		var s := 1.0 if side == 0 else 0.94
		k.paint(c if side == 0 else c.darkened(0.10), 0.45)
		for j in 8:
			var t := j / 7.0
			for i in n * 4 + 1:
				var a := TAU * i / (n * 4)
				var z := 0.13 * (absf(fposmod(i / 4.0, 1.0) - 0.5) * 2.0) if j == 7 else 0.0
				var rr := sin((0.08 + t * 0.92) * PI * 0.5) * (1.0 if not lid else 0.98)
				k._vert(Vector3(cos(a) * rr * s, (1.0 - cos(t * PI * 0.5)) * (0.92 if side == 0 else 0.93) + z + (0.03 if side == 1 else 0.0), sin(a) * rr * s), Vector3(cos(a) * rr, -0.4 * (1.0 - t), sin(a) * rr) * (1.0 if side == 0 else -1.0))
		k._grid(first, n * 4 + 1, 8)
	k.paint(c, 0.45).push(Vector3(0, 0.005, 0)).sph(Vector3(0.15, 0.022, 0.15), 14, 4).pop()
	for i in 8:
		var a := i * 2.4
		var t := 0.45 + 0.05 * i
		k.paint(dots, 0.4).push(Vector3(cos(a) * sin(t * PI * 0.5) * 0.995, (1.0 - cos(t * PI * 0.5)) * 0.92, sin(a) * sin(t * PI * 0.5) * 0.995), Vector3(0, 90 - rad_to_deg(a), 0)).sph(Vector3(0.14, 0.14 / h * r, 0.03), 9, 5).pop()
	k.pop()


## Schlüpfling: Köpfchen und Händchen, sitzt in einer Eierschale der Breite 1
static func hatchling(k: MeshKit, p: Vector3, s: float, c := LEAF, hat := true, dots := TEAL) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	half_egg(k, Vector3.ZERO, 0.42, 0.50, BELLY, dots, false, 8)
	ell(k, Vector3(0, 0.52, 0), Vector3(0.28, 0.28, 0.26), c, Vector3.ZERO, 13)
	ell(k, Vector3(0, 0.84, 0.04), Vector3(0.29, 0.26, 0.27), c, Vector3.ZERO, 14)
	ell(k, Vector3(0, 0.77, 0.26), Vector3(0.18, 0.12, 0.13), c.lerp(BELLY, 0.45), Vector3.ZERO, 12)
	eyes(k, Vector3(0.135, 0.92, 0.23), 0.085, Vector3(0.25, 0.05, 0.95), c)
	cheeks(k, Vector3(0.21, 0.79, 0.255), 0.045)
	M.smile(k, Vector3(0, 0.75, 0.385), 0.075, 0.013, 0.04)
	for g: float in [-1.0, 1.0]:
		ell(k, Vector3(g * 0.27, 0.52, 0.22), Vector3(0.065, 0.055, 0.075), c, Vector3.ZERO, 8)
	if hat:
		half_egg(k, Vector3(0.03, 1.02, -0.01), 0.29, 0.26, BELLY, dots, true, 7)
	k.pop()


static func bone(k: MeshKit, a: Vector3, b: Vector3, r: float, c := BONE) -> void:
	var d := (b - a).normalized()
	var s := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	k.paint(c, 0.25).tube([a, a.lerp(b, 0.5), b], [r, r * 0.78, r], 9 if r > 0.1 else 7)
	for e: Vector3 in [a, b]:
		for g: float in [-1.0, 1.0]:
			k.push(e + s * g * r * 0.85 + d * r * (0.35 if e == b else -0.35)).ball(r * 1.18, 9 if r > 0.1 else 7).pop()


## Freundlicher Saurierschädel, schaut nach +z
static func skull(k: MeshKit, p: Vector3, s: float, rot := Vector3.ZERO, horns := false) -> void:
	k.push(p, rot, Vector3.ONE * s)
	ell(k, Vector3(0, 0.36, -0.05), Vector3(0.40, 0.36, 0.42), BONE, Vector3.ZERO, 16, 0.2)
	k.paint(BONE, 0.2).push(Vector3(0, 0.27, 0.42)).rbox(Vector3(0.46, 0.30, 0.62), 0.13, 3).pop()
	k.paint(BONE.darkened(0.06), 0.2).push(Vector3(0, 0.06, 0.36), Vector3(5, 0, 0)).rbox(Vector3(0.42, 0.11, 0.66), 0.05, 2).pop()
	for g: float in [-1.0, 1.0]:
		ell(k, Vector3(g * 0.25, 0.44, 0.24), Vector3(0.125, 0.135, 0.09), Color("6b4a3c"), Vector3(0, g * 38, 0), 11, 0.1)
		ell(k, Vector3(g * 0.09, 0.40, 0.715), Vector3(0.035, 0.05, 0.03), Color("6b4a3c"), Vector3.ZERO, 7, 0.1)
		if horns:
			k.paint(HORN, 0.35).tube([Vector3(g * 0.22, 0.62, 0.05), Vector3(g * 0.34, 0.86, 0.20), Vector3(g * 0.32, 1.02, 0.46)], [0.085, 0.06, 0.012], 8)
	for i in 6:
		var u := (i - 2.5) / 2.5
		k.paint(Color.WHITE, 0.4).push(Vector3(u * 0.18, 0.15, 0.70 - 0.22 * absf(u * u * u)), Vector3(180, 0, 0)).lathe([Vector2(0.034, 0), Vector2(0, 0.085)], 6).pop()
	k.pop()


## Fußabdruck im Boden, drei Zehen
static func track(k: MeshKit, p: Vector3, s: float, yaw := 0.0, c := Color("7a4630")) -> void:
	k.push(p, Vector3(0, yaw, 0), Vector3(s, 1, s))
	k.paint(c, 0.1)
	k.push(Vector3(0, 0.0, -0.10)).sph(Vector3(0.24, 0.014, 0.26), 11, 4).pop()
	for i in 3:
		k.push(Vector3((i - 1) * 0.21, 0.0, 0.24 - 0.06 * absf(i - 1.0)), Vector3(0, (i - 1) * 24, 0)).sph(Vector3(0.095, 0.013, 0.24), 9, 4).pop()
	k.pop()


## Nest aus Zweigen, Radius r
static func nest(k: MeshKit, p: Vector3, r: float, n := 34, c := Color("a8774a")) -> void:
	for i in n:
		var a := i * 2.399
		var y := 0.05 + 0.055 * (i % 5)
		var rr := r * (0.92 + 0.10 * sin(i * 1.7) + 0.03 * (i % 5))
		var q := p + Vector3(cos(a) * rr, y * r * 1.2, sin(a) * rr)
		var t := Vector3(-sin(a), 0.16 * sin(i * 2.9), cos(a)).normalized()
		k.paint(c.lerp(Color("d6a866"), 0.5 * absf(sin(i * 1.3))), 0.08).tube([q - t * r * 0.34 - Vector3(cos(a), 0, sin(a)) * r * 0.04, q, q + t * r * 0.34 - Vector3(cos(a), 0, sin(a)) * r * 0.04], [0.02 * r, 0.055 * r, 0.02 * r], 5)
	k.paint(c.darkened(0.12), 0.05).push(p).lathe([Vector2(r * 0.94, 0), Vector2(r * 1.02, 0.10 * r), Vector2(r * 0.80, 0.16 * r), Vector2(0, 0.09 * r)], 18).pop()


## Große runde Findlinge, auch zum Bauen
static func boulder(k: MeshKit, p: Vector3, r: Vector3, c: Color, seed_ := 0.0, moss := Color(0, 0, 0, 0), seg := 10) -> void:
	var W := preload("res://scripts/gfx/models_wild.gd")
	W.rockball(k, p, r, c, seed_, seg, moss)
