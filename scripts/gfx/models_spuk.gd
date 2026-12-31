class_name ModelsSpuk
extends RefCounted
## Halloweenland: die eigenen Bahnen, dazu Bonbonpapier und das Renntier.

const F := preload("res://scripts/gfx/models_film.gd")
const M := preload("res://scripts/gfx/models.gd")
const W := preload("res://scripts/gfx/dress_spuk.gd")
const K := preload("res://scripts/gfx/spuk_kit.gd")
const L := preload("res://scripts/gfx/models_wild.gd")


const CAT_BACK := 2.72               ## Buckelkatze: Sitzhöhe, Hals und Schwanzansatz
const CAT_NECK := Vector3(0, 2.72, 1.70)
const CAT_TAIL := Vector3(0, 2.75, -1.55)
const KETTLE := Vector3(0.9, 0, -3.1)      ## Schleimfahrt: Mitte des Riesenkessels


static func add(o: Dictionary) -> void:
	_land(o)
	_brooms(o)
	_kettles(o)
	_hisscat(o)
	_booers(o)
	_spinni(o)
	_hattower(o)
	_batswing(o)
	_ghosttrain(o)
	_slimetub(o)


static func _land(o: Dictionary) -> void:
	var k := MeshKit.new()                 # Bonbonpapier
	for i in 5:
		var a := i * 2.4
		var p := Vector3(cos(a) * 0.075 * i, 0.055, sin(a) * 0.075 * i)
		if i % 2:
			K.candy(k, p, 0.075, K.COATS[i], Vector3(10, a * 57, 0))
		else:
			k.paint(K.COATS[(i + 3) % 7], 0.7).push(p - Vector3(0, 0.03, 0), Vector3(8, a * 57, 12)).rbox(Vector3(0.20, 0.02, 0.15), 0.006, 1).pop()
			k.paint(K.CREAM, 0.5).push(p + Vector3(0.02, -0.005, 0), Vector3(-10, a * 57 + 40, -8)).rbox(Vector3(0.13, 0.016, 0.13), 0.005, 1).pop()
	o["litter_candy"] = k
	k = MeshKit.new()                      # Rennkätzchen, schaut nach +x wie die anderen Renntiere
	k.push(Vector3.ZERO, Vector3(0, 90, 0), Vector3.ONE * 0.86)
	K.cat(k, Vector3.ZERO, 1.0, K.INK.lightened(0.1), 1, 0.0, K.GOLD)
	k.paint(K.ORANGE, 0.2).push(Vector3(0, 1.36, 0.02)).sph(Vector3(0.22, 0.06, 0.24), 11, 5).pop()
	k.pop()
	o["race_cat"] = k


# --- Gemeinsames ---------------------------------------------------------------------------------------------------

static func _new(o: Dictionary, n: String) -> MeshKit:
	var k := MeshKit.new()
	o[n] = k
	return k


## Boden unter der Bahn: lila Dielen, am Rand schiefe Latten, Kürbisse, Kerzen und Leuchtpilze
static func floor_(k: MeshKit, w: float, d: float, c := Color("a893bd")) -> void:
	k.paint(c, 0.05).push(Vector3(0, 0.05, -1.0)).rbox(Vector3(w * 2.0 - 0.16, 0.12, d * 2.0 - 2.1), 0.055, 1).pop()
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
				0: K.pumpkin(k, p, 0.24 + 0.06 * (n % 2), [K.ORANGE, K.GOLD, K.RUSTY][n / 7 % 3], 1 + n / 7 % 4, [90.0, -90.0, 180.0][side] + 180.0, true, 20)
				3: K.candle(k, p, 0.34 + 0.10 * (n % 2), 0.085, [K.CREAM, K.LILAC, K.ORANGE.lightened(0.3)][n / 7 % 3])
				5: K.shroom(k, p, 0.50, [K.TEAL, K.PINK, K.SLIME][n / 7 % 3], sin(n * 2.0) * 12.0)
				_: k.paint([W.WOOD, W.WOOD2, W.WOOD3][n % 3], 0.1).push(p + Vector3(0, 0.26, 0), Vector3(sin(n * 1.7) * 5, 0, sin(n * 2.3) * 7)).rbox(Vector3(0.09, 0.56, 0.30) if side < 2 else Vector3(0.30, 0.56, 0.09), 0.03, 1).pop()
	K.fine = 1.0


## Polsterbank mit Bügel, Sitzfläche bei p, schaut nach +z
static func bench(k: MeshKit, p: Vector3, w: float, c: Color, bar := true) -> void:
	k.paint(c, 0.25).push(p + Vector3(0, -0.10, 0)).rbox(Vector3(w, 0.15, 0.46), 0.06, 2).pop()
	k.push(p + Vector3(0, 0.22, -0.26), Vector3(-9, 0, 0)).rbox(Vector3(w, 0.56, 0.13), 0.06, 2).pop()
	k.paint(K.CREAM, 0.2).push(p + Vector3(0, 0.40, -0.215), Vector3(-9, 0, 0)).rbox(Vector3(w * 0.72, 0.16, 0.06), 0.025, 1).pop()
	if bar:
		k.paint(K.GOLD, 0.7).rod(p + Vector3(-w * 0.46, 0.24, 0.32), p + Vector3(w * 0.46, 0.24, 0.32), 0.030, 7)


## Krumme Stützen unter der Strecke
static func props(k: MeshKit, r: RidePath, every: float, skip: Callable) -> void:
	for j in r.marks(every):
		var p := r.pos(j * every)
		if p.y < 0.95 or skip.call(p):
			continue
		var side := Vector3(sin(j * 2.0), 0, cos(j * 2.0)) * 0.30
		W.beam(k, Vector3(p.x, 0.0, p.z) + side, p + Vector3(0, -0.12, 0), 0.12, [W.WOOD, W.WOOD2][j % 2])
		if j % 2:
			K.pumpkin(k, Vector3(p.x, 0.08, p.z) + side * 1.8, 0.24, K.ORANGE, 0, 0.0, true, 20)


# --- Hexenbesenflug --------------------------------------------------------------------------------------------------

static func _brooms(o: Dictionary) -> void:
	var k := _new(o, "brooms_base")
	W.queue(k, 6, 6, M.LILAC, M.SUN)
	floor_(k, 6, 6)
	k.push(Vector3(0, 0.08, -1.0))                 # Hexenhäuschen als Turm
	k.paint(W.WOOD, 0.1).lathe([Vector2(1.75, 0), Vector2(1.45, 0.9), Vector2(1.15, 2.2), Vector2(1.30, 3.35), Vector2(1.05, 3.6), Vector2(0, 3.6)], 20)
	for i in 10:
		var a := TAU * i / 10.0
		k.paint(W.WOOD2, 0.1).tube([Vector3(sin(a) * 1.76, 0, cos(a) * 1.76), Vector3(sin(a + 0.1) * 1.46, 0.95, cos(a + 0.1) * 1.46), Vector3(sin(a + 0.15) * 1.17, 2.2, cos(a + 0.15) * 1.17), Vector3(sin(a) * 1.31, 3.35, cos(a) * 1.31)], 0.07, 5)
	W.doorway(k, Vector3(0, 0, 1.52), K.RUSTY, 0.85)
	for a: float in [58.0, -58.0, 180.0]:
		var q := deg_to_rad(a)
		W.window(k, Vector3(sin(q) * 1.18, 1.75, cos(q) * 1.18), a, 0.85, 4.0 * signf(a))
	k.pop()
	K.cat(k, Vector3(2.1, 0.1, 1.6), 0.95, K.INK, 0, 20.0)
	K.cauldron(k, Vector3(-2.3, 0.1, 1.5), 0.62)
	k = _new(o, "brooms_hub")
	k.paint(K.GOLD, 0.7).push(Vector3(0, -0.42, 0)).lathe([Vector2(0.9, 0), Vector2(1.05, 0.20), Vector2(1.0, 0.62), Vector2(0, 0.62)], 20).pop()
	k.push(Vector3(0, 0.20, 0), Vector3.ZERO, Vector3(1, 0.92, 1))
	K.hat(k, Vector3.ZERO, 1.02, K.NIGHT, K.ORANGE, 1.0)
	k.pop()
	K.bat(k, Vector3(0.9, 2.75, 0.55), 0.62, K.PLUM, true, Vector3(0, 40, 0))
	k = _new(o, "brooms_arm")
	W.beam(k, Vector3(0, 0, 0.7), Vector3(0, 0, 3.35), 0.10, W.WOOD2)
	k.paint(K.GOLD, 0.7).push(Vector3(0, 0, 3.35)).ball(0.17, 12).pop()
	for i in 3:                                    # Reiter auf Besen, vorn sitzt ein Tier und lenkt
		k = _new(o, "brooms_car%d" % i)
		K.broom(k, Vector3(0, 0.36, 1.45), Vector3(0, 0.24, -1.75), 0.085, Color("8a5a3c"), [K.GOLD, K.ORANGE, K.LILAC][i])
		for z: float in [0.30, -0.32]:             # Sattel
			k.paint([K.PLUM, K.RUSTY, Color("5a9a3a")][i], 0.25).push(Vector3(0, 0.42, z)).sph(Vector3(0.24, 0.10, 0.27), 13, 7).pop()
			k.push(Vector3(0, 0.56, z - 0.27), Vector3(-12, 0, 0)).rbox(Vector3(0.36, 0.36, 0.08), 0.04, 2).pop()
			k.paint(K.GOLD, 0.7).rod(Vector3(-0.22, 0.62, z + 0.30), Vector3(0.22, 0.62, z + 0.30), 0.028, 6).rod(Vector3(0, 0.38, z + 0.30), Vector3(0, 0.62, z + 0.30), 0.024, 6)
		k.paint(K.GOLD, 0.7).rod(Vector3(0, 0.30, -0.02), Vector3(0, 0.06, -0.02), 0.05, 7)
		match i:
			0:
				K.cat(k, Vector3(0, 0.36, 1.05), 0.44, K.INK, 0)
				K.hat(k, Vector3(0.0, 0.97, 1.08), 0.105, K.PLUM, K.ORANGE, 1.0, Vector3(-6, 0, -10))
			1: K.owl(k, Vector3(0, 0.38, 1.05), 0.55)
			2: K.bat(k, Vector3(0, 0.72, 1.08), 0.52, K.PLUM, true)
		W.lantern(k, Vector3(0, 0.02, 1.42), 0.95, 1)


# --- Hexenkessel ------------------------------------------------------------------------------------------------------

static func _kettles(o: Dictionary) -> void:
	var k := _new(o, "kettles_base")
	W.queue(k, 5, 5, M.LILAC, M.SUN)
	floor_(k, 5, 5)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		var p := Vector3(cos(a) * 5.7, 0.1, -1.0 + sin(a) * 5.0) * Vector3(0.80, 1, 0.76)
		W.beam(k, p, p + Vector3(0, 3.1, 0), 0.10, W.WOOD2)
		K.pumpkin(k, p + Vector3(0, 3.02, 0), 0.30, K.ORANGE, 1 + i, 0.0, true, 30)
		var b := TAU * (i + 1.5) / 4.0
		W.bulbs(k, p + Vector3(0, 2.95, 0), Vector3(cos(b) * 5.7, 0.1, -1.0 + sin(b) * 5.0) * Vector3(0.80, 1, 0.76) + Vector3(0, 2.95, 0), 0.65, 14)
	k = _new(o, "kettles_disc")
	k.paint(W.WOOD2, 0.2).cyl(3.95, 0.14, 0.06, 40)
	for i in 24:
		var a := TAU * i / 24.0
		k.paint([K.ORANGE, K.PLUM, K.SLIME][i % 3], 0.2).push(Vector3(sin(a) * 3.5, 0.145, cos(a) * 3.5), Vector3(0, rad_to_deg(a), 0)).rbox(Vector3(0.62, 0.03, 0.34), 0.012, 1).pop()
	for i in 12:
		var a := TAU * i / 12.0
		K.pumpkin(k, Vector3(sin(a) * 3.9, 0.02, cos(a) * 3.9), 0.17, K.ORANGE, 0, 0.0, false, 20)
	k = _new(o, "kettles_mid")
	for i in 7:
		var a := TAU * i / 7.0
		k.paint([Color("ff8a2a"), Color("ffc93c")][i % 2], 0.3, 1.2).push(Vector3(cos(a) * 0.62, 0, sin(a) * 0.62)).lathe([Vector2(0.20, 0), Vector2(0.16, 0.16), Vector2(0, 0.52 + 0.14 * (i % 3))], 8).pop()
	K.cauldron(k, Vector3(0, 0.22, 0), 1.18)
	K.broom(k, Vector3(0.95, 3.4, -0.5), Vector3(0.40, 1.7, -0.25), 0.07)
	k = _new(o, "kettles_pop")                      # Gespenst steigt aus dem Kessel
	K.ghost(k, Vector3(0, 1.55, 0), 1.05, K.SLIME.lerp(K.CREAM, 0.72), 2)
	K.hat(k, Vector3(0.03, 2.82, -0.02), 0.27, K.NIGHT, K.ORANGE, 1.0, Vector3(-6, 0, -10))
	for i in 3:
		var c: Color = [K.PLUM, K.ORANGE, Color("5a9a3a")][i]
		k = _new(o, "kettles_car%d" % i)
		k.paint(Color("8a80bc"), 0.55).lathe([Vector2(0.30, 0), Vector2(0.72, 0.08), Vector2(0.94, 0.34), Vector2(0.96, 0.62), Vector2(0.88, 0.78), Vector2(1.0, 0.84), Vector2(1.0, 0.93), Vector2(0.85, 0.93), Vector2(0.80, 0.66), Vector2(0.72, 0.42), Vector2(0, 0.40)], 28)
		k.paint(c, 0.4).push(Vector3(0, 0.73, 0)).torus(0.955, 0.055, 28, 7).pop()
		for g: float in [-1.0, 1.0]:
			k.paint(K.GOLD, 0.7).push(Vector3(g * 1.0, 0.58, 0), Vector3(0, 0, 90)).torus(0.15, 0.04, 14, 6).pop()
		bench(k, Vector3(0, 0.62, -0.12), 1.10, c, false)
		k.paint(K.SLIME, 0.85, 0.4)
		for q in 7:
			var a := TAU * q / 7.0 + 0.3
			k.tube([Vector3(sin(a) * 0.90, 0.97, cos(a) * 0.90), Vector3(sin(a) * 1.03, 0.94, cos(a) * 1.03), Vector3(sin(a) * 1.03, 0.76 - 0.16 * (q % 2), cos(a) * 1.03)], [0.05, 0.065, 0.05], 7)
		k.paint(K.GOLD, 0.8).push(Vector3(0, 0.45, 0.34)).cyl(0.045, 0.42, 0.01, 8).pop().push(Vector3(0, 0.90, 0.34), Vector3(12, 0, 0)).torus(0.19, 0.032, 18, 6).pop()
		K.pumpkin(k, Vector3(0, 0.30, 0.93), 0.20, c.lightened(0.05) if i != 0 else K.GOLD, 1 + i, 0.0, true, 20)


# --- Buckelkatze ------------------------------------------------------------------------------------------------------

static func _hisscat(o: Dictionary) -> void:
	var c := Color("7a68b4")
	var k := _new(o, "hisscat_base")
	W.queue(k, 5, 4, M.LILAC, M.SUN)
	floor_(k, 5, 4)
	k.paint(K.RUSTY, 0.2).push(Vector3(0, 0.10, -1.0), Vector3.ZERO, Vector3(1.55, 1, 1)).lathe([Vector2(2.3, 0), Vector2(2.35, 0.14), Vector2(1.9, 0.26), Vector2(0, 0.26)], 34).pop()       # Kissen
	k.paint(K.GOLD, 0.4).push(Vector3(0, 0.22, -1.0), Vector3.ZERO, Vector3(1.55, 1, 1)).torus(2.33, 0.07, 40, 6).pop()
	for g: float in [-1.0, 1.0]:                    # Beine stehen fest, der Rücken hüpft
		for x: float in [-1.45, 1.45]:
			k.paint(c, 0.3)
			K.hose(k, [Vector3(x, 2.3, -1.0 + g * 0.55), Vector3(x * 1.06, 1.3, -1.0 + g * 0.66), Vector3(x * 1.08, 0.45, -1.0 + g * 0.66)], [0.46, 0.38, 0.34], 12)
			K.ell(k, Vector3(x * 1.08 + 0.16, 0.42, -1.0 + g * 0.66), Vector3(0.46, 0.24, 0.36), c.lightened(0.2), Vector3.ZERO, 14)
	for e: Array in [[-4.0, 1.4, K.PINK], [4.0, 1.3, K.SLIME], [3.7, -3.9, K.ORANGE]]:      # Wollknäuel
		k.paint(e[2], 0.15).push(Vector3(e[0], 0.55, e[1])).ball(0.45, 18).pop()
		for i in 5:
			k.paint((e[2] as Color).darkened(0.12), 0.15).push(Vector3(e[0], 0.55, e[1]), Vector3(i * 36, i * 50, 0)).torus(0.43, 0.03, 20, 4).pop()
	k = _new(o, "hisscat_beast")                    # Rumpf, schaut nach +z; Sitze stehen im Buckel
	k.paint(c, 0.3)
	K.hose(k, [Vector3(0, 2.55, 1.75), Vector3(0, 2.62, 1.0), Vector3(0, 2.66, 0.0), Vector3(0, 2.60, -1.0), Vector3(0, 2.45, -1.75)], [0.62, 0.92, 0.98, 0.92, 0.60], 20)
	for i in 5:
		k.paint(c.lightened(0.16), 0.3).push(Vector3(0, 3.0, -1.55 + i * 0.05)).pop()
	for z: float in [0.62, -0.04, -0.70]:
		bench(k, Vector3(0, CAT_BACK + 0.62, z), 1.55, [K.ORANGE, K.PLUM, K.SLIME.darkened(0.15)][int(z < 0.5) + int(z < -0.5)])
	for z: float in [1.02, 0.30, -0.38, -1.05]:
		for g: float in [-1.0, 1.0]:                # Zackenfell
			k.paint(c.lightened(0.10), 0.2).push(Vector3(g * 0.88, 3.02, z), Vector3(0, 0, -g * 34)).lathe([Vector2(0.17, -0.08), Vector2(0, 0.42)], 7).pop()
	k = _new(o, "hisscat_head")
	k.paint(K.RUSTY, 0.3).push(Vector3(0, -0.10, 0.05), Vector3(62, 0, 0)).torus(0.66, 0.13, 26, 8).pop()
	K.cat_head(k, Vector3(0, 0.22, 0.72), 1.75, c, K.GOLD)
	K.hat(k, Vector3(0.34, 0.84, 0.70), 0.30, K.NIGHT, K.ORANGE, 1.0, Vector3(-4, 0, -20))
	K.pumpkin(k, Vector3(0, -0.78, 0.78), 0.24, K.ORANGE, 1, 0.0, true, 30)
	k = _new(o, "hisscat_tail")
	k.paint(c, 0.3)
	K.hose(k, [Vector3(0, -0.15, 0.2), Vector3(0, 0.35, -0.65), Vector3(0.1, 1.35, -0.95), Vector3(-0.1, 2.30, -0.70), Vector3(0.15, 3.05, -0.95)], [0.40, 0.34, 0.30, 0.26, 0.12], 12)


# --- Gespensterhüpfen ----------------------------------------------------------------------------------------------------

static func _booers(o: Dictionary) -> void:
	var k := _new(o, "booers_base")
	W.queue(k, 5, 5, M.LILAC, M.SUN)
	floor_(k, 5, 5)
	for i in 6:                                      # aufgeschnittene Kürbisse, daraus steigen die Gespenster
		var a := TAU * i / 6.0
		var p := Vector3(sin(a) * 2.45, 0.10, -1.0 + cos(a) * 2.45)
		k.paint([K.ORANGE, K.GOLD, K.RUSTY][i % 3], 0.4)
		for q in 10:
			var b := TAU * q / 10.0
			K.hose(k, [p + Vector3(sin(b) * 0.40, 0.02, cos(b) * 0.40), p + Vector3(sin(b) * 0.86, 0.16, cos(b) * 0.86), p + Vector3(sin(b) * 0.95, 0.50, cos(b) * 0.95), p + Vector3(sin(b) * 0.80, 0.78, cos(b) * 0.80)], [0.16, 0.29, 0.29, 0.13], 7, 2)
		k.paint(Color("ffd98a"), 0.3, 0.4).push(p + Vector3(0, 0.40, 0)).cyl(0.74, 0.08, 0.02, 18).pop()
	k.push(Vector3(0, 0.1, -1.0))                    # in der Mitte ein krummer Baum voller Lampions
	k.paint(W.WOOD2, 0.1)
	K.hose(k, [Vector3.ZERO, Vector3(0.25, 1.4, 0), Vector3(-0.15, 2.9, 0), Vector3(0.1, 4.0, 0)], [0.52, 0.36, 0.28, 0.14], 11)
	for i in 6:
		var a := TAU * i / 6.0 + 0.5
		var d := Vector3(sin(a), 0, cos(a))
		k.paint(W.WOOD2, 0.1)
		K.hose(k, [Vector3(0, 2.6 + 0.2 * (i % 2), 0), d * 0.9 + Vector3(0, 3.3, 0), d * 1.7 + Vector3(0, 4.1 + 0.3 * (i % 2), 0), d * 1.6 + Vector3(0, 4.6, 0)], [0.16, 0.12, 0.08, 0.02], 7)
		W.lantern(k, d * 1.55 + Vector3(0, 3.45 + 0.3 * (i % 2), 0), 1.7, 1 + i % 2)
	K.owl(k, Vector3(0.35, 3.45, 0.35), 0.75, Color("a8744c"), 20.0)
	k.pop()
	for i in 3:
		k = _new(o, "booers_car%d" % i)
		var c: Color = [K.CREAM, K.LILAC.lerp(K.CREAM, 0.55), K.SLIME.lerp(K.CREAM, 0.68)][i]
		k.push(Vector3(0, -0.42, -0.72))
		K.ghost(k, Vector3.ZERO, 1.42, c, 0)
		k.pop()
		for g: float in [-1.0, 1.0]:                 # Arme halten die Bank
			k.paint(c, 0.15, 0.10)
			K.hose(k, [Vector3(g * 0.52, 0.68, -0.52), Vector3(g * 0.82, 0.42, -0.20), Vector3(g * 0.70, 0.06, 0.16)], [0.19, 0.17, 0.13], 10)
		bench(k, Vector3(0, 0.02, 0.0), 1.15, [K.PLUM, K.ORANGE, K.PINK][i])


# --- Spinne Spinni ----------------------------------------------------------------------------------------------------------

static func _spinni(o: Dictionary) -> void:
	var k := _new(o, "spinni_base")
	W.queue(k, 6, 6, M.LILAC, M.SUN)
	floor_(k, 6, 6)
	k.paint(Color("efe6ff"), 0.4, 0.15)              # Netz auf dem Boden
	for i in 12:
		var a := TAU * i / 12.0
		k.rod(Vector3(0, 0.14, -1.0), Vector3(sin(a) * 4.7, 0.14, -1.0 + cos(a) * 4.7), 0.035, 4)
	for j in 4:
		var q := 1.4 + j * 1.05
		for i in 12:
			var a := TAU * i / 12.0
			var b := TAU * (i + 1) / 12.0
			var m := (a + b) * 0.5
			k.tube([Vector3(sin(a) * q, 0.14, -1.0 + cos(a) * q), Vector3(sin(m) * q * 0.88, 0.14, -1.0 + cos(m) * q * 0.88), Vector3(sin(b) * q, 0.14, -1.0 + cos(b) * q)], 0.028, 4)
	k.paint(W.WOOD2, 0.2).push(Vector3(0, 0.1, -1.0)).lathe([Vector2(1.0, 0), Vector2(0.62, 0.35), Vector2(0.50, 1.4), Vector2(0, 1.4)], 18).pop()
	k = _new(o, "spinni_hub")
	var c := K.PLUM
	k.push(Vector3(0, 0.15, 0), Vector3.ZERO, Vector3.ONE * 2.45)
	K.ell(k, Vector3(0, 0.04, -0.20), Vector3(0.48, 0.43, 0.46), c, Vector3.ZERO, 26)
	for i in 3:
		K.ell(k, Vector3(0, 0.40 - i * 0.07, -0.10 - i * 0.18), Vector3(0.13 - 0.02 * i, 0.04, 0.09), K.SLIME, Vector3(-10 - i * 26, 0, 0), 11, 0.4, 0.2)
	K.ell(k, Vector3(0, 0.10, 0.18), Vector3(0.42, 0.38, 0.36), c, Vector3.ZERO, 26)
	K.eyes(k, Vector3(0.17, 0.20, 0.45), 0.15)
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.35, 0.32, 0.32), 0.075, Vector3(g * 0.6, 0.2, 0.7))
	K.cheeks(k, Vector3(0.30, 0.0, 0.445), 0.06)
	M.smile(k, Vector3(0, -0.04, 0.535), 0.14, 0.018, 0.05)
	K.hat(k, Vector3(0.0, 0.45, 0.10), 0.25, K.NIGHT, K.ORANGE, 1.0, Vector3(-6, 0, -10))
	k.pop()
	k = _new(o, "spinni_arm")                        # Bein: Knie hoch, unten hängt die Gondel
	k.paint(c.darkened(0.10), 0.3)
	K.hose(k, [Vector3(0, 0, 0.55), Vector3(0, 0.85, 1.7), Vector3(0, 0.75, 2.9), Vector3(0, 0.10, 3.75)], [0.24, 0.19, 0.16, 0.12], 10)
	for z: Array in [[1.75, 0.87], [2.6, 0.86]]:
		k.paint(K.ORANGE, 0.3).push(Vector3(0, z[1], z[0]), Vector3(90, 0, 0)).torus(0.17, 0.055, 14, 6).pop()
	K.ell(k, Vector3(0, 0.05, 3.75), Vector3(0.17, 0.15, 0.17), K.ORANGE, Vector3.ZERO, 12)
	for i in 4:                                       # Gondeln: Bonbonkörbe
		var q: Color = [K.ORANGE, K.SLIME.darkened(0.12), K.PINK, K.TEAL][i]
		k = _new(o, "spinni_car%d" % i)
		for g: float in [-1.0, 1.0]:
			k.paint(K.CREAM, 0.4).tube([Vector3(0.95, 0.0, 0), Vector3(0.93, -0.18, g * 0.16), Vector3(0.62, -0.42, g * 0.42)], 0.045, 6)
		k.paint(q, 0.4).push(Vector3(0, -1.0, 0)).lathe([Vector2(0.26, 0), Vector2(0.62, 0.12), Vector2(0.78, 0.40), Vector2(0.80, 0.62), Vector2(0.70, 0.62), Vector2(0.64, 0.38), Vector2(0, 0.34)], 24).pop()
		k.paint(K.CREAM, 0.4).push(Vector3(0, -0.40, 0)).torus(0.75, 0.055, 24, 6).pop()
		bench(k, Vector3(0, -0.42, -0.08), 0.96, K.CREAM.lerp(q, 0.35))
		K.pumpkin(k, Vector3(0, -0.98, 0.70), 0.22, K.ORANGE if i else K.GOLD, 1 + i, 0.0, true, 20)


# --- Hexenturm ----------------------------------------------------------------------------------------------------------------

static func _hattower(o: Dictionary) -> void:
	var k := _new(o, "hattower_base")
	W.queue(k, 5, 5, M.LILAC, M.SUN)
	floor_(k, 5, 5)
	k.push(Vector3(0, 0.08, -1.0))
	var first := k.v.size()
	k.paint(W.STONE, 0.1).lathe([Vector2(1.95, 0), Vector2(1.55, 0.35), Vector2(1.18, 0.75), Vector2(1.12, 3.5), Vector2(1.20, 6.1), Vector2(1.62, 6.55), Vector2(1.62, 6.95), Vector2(0, 6.95)], 24)
	for v in range(first, k.v.size()):
		k.c[v] = k.c[v].lerp(W.WOOD3, 0.5 * L.ns(k.v[v].x * 2.0 + k.v[v].y * 1.3, k.v[v].z * 2.0))
	for i in 9:
		var a := i * 2.0
		W.window(k, Vector3(sin(a) * 1.13, 1.05 + i * 0.56, cos(a) * 1.13), rad_to_deg(a), 0.56, 5.0 * sin(i * 2.0))
	for i in 8:                                       # Zinnen
		var a := TAU * i / 8.0
		k.paint(W.WOOD2, 0.1).push(Vector3(sin(a) * 1.50, 7.05, cos(a) * 1.50), Vector3(0, rad_to_deg(a), 0)).rbox(Vector3(0.52, 0.42, 0.22), 0.05, 1).pop()
	k.paint(K.STEM, 0.2)                              # Ranke
	var vine := []
	for i in 26:
		var a := i * 0.55
		vine.push_back(Vector3(sin(a) * 1.22, 0.5 + i * 0.23, cos(a) * 1.22))
	k.tube(vine, 0.055, 6)
	for i in range(2, 26, 3):
		K.pumpkin(k, (vine[i] as Vector3) * Vector3(1.10, 1, 1.10) - Vector3(0, 0.12, 0), 0.15, K.ORANGE, 0, 0.0, true, 20)
	k.pop()
	K.ghost(k, Vector3(-3.7, 0.15, 1.3), 0.95, K.CREAM, 1, true, 20.0)
	k = _new(o, "hattower_car")                       # Ring aus Kürbissen, darauf die Sitze
	k.paint(W.WOOD2, 0.2).push(Vector3(0, -0.10, 0)).torus(1.62, 0.17, 40, 9).pop()
	k.paint(K.GOLD, 0.7).push(Vector3(0, 0.10, 0)).torus(1.34, 0.06, 36, 6).pop()
	for i in 10:
		var a := TAU * (i + 0.5) / 10.0
		k.push(Vector3(sin(a) * 1.74, 0.0, cos(a) * 1.74), Vector3(0, rad_to_deg(a), 0))
		var c: Color = [K.ORANGE, K.PLUM, K.SLIME.darkened(0.15), K.PINK, K.GOLD][i % 5]
		k.paint(c, 0.3).push(Vector3(0, 0.02, 0)).rbox(Vector3(0.66, 0.16, 0.46), 0.06, 2).pop()
		k.push(Vector3(0, 0.40, -0.25), Vector3(-6, 0, 0)).rbox(Vector3(0.66, 0.74, 0.13), 0.06, 2).pop()
		k.paint(K.CREAM, 0.3).push(Vector3(0, 0.66, -0.175), Vector3(-6, 0, 0)).rbox(Vector3(0.40, 0.22, 0.06), 0.03, 1).pop()
		k.paint(K.GOLD, 0.7).tube([Vector3(-0.27, 0.12, 0.16), Vector3(-0.24, 0.42, 0.26), Vector3(0.24, 0.42, 0.26), Vector3(0.27, 0.12, 0.16)], 0.026, 6)
		k.pop()
		var b := TAU * i / 10.0
		K.pumpkin(k, Vector3(sin(b) * 1.80, -0.42, cos(b) * 1.80), 0.20, K.ORANGE, 1 + i % 4, rad_to_deg(b), false, 20)
	k = _new(o, "hattower_head")                      # unter dem Hut wohnt ein Gespenst mit Fledermäusen
	K.ghost(k, Vector3(0, 0.02, 0), 1.05, K.CREAM, 2)
	for g: float in [-1.0, 1.0]:
		K.bat(k, Vector3(g * 1.05, 0.75, 0.55), 0.52, K.PLUM, true, Vector3(0, g * 24, 0))
	k = _new(o, "hattower_hat")
	K.hat(k, Vector3.ZERO, 1.32, K.NIGHT, K.ORANGE, 1.0)
	K.web(k, Vector3(0.9, 0.62, 0.98), 0.45, Vector3(-24, 40, 0), 8, Color("efe6ff"), 0.014)


# --- Fledermausschaukel -----------------------------------------------------------------------------------------------------

static func _batswing(o: Dictionary) -> void:
	var k := _new(o, "batswing_base")
	W.queue(k, 5, 4, M.LILAC, M.SUN)
	floor_(k, 5, 4)
	for z: float in [-3.0, 1.0]:                      # Tor aus zwei krummen Bäumen
		for g: float in [-1.0, 1.0]:
			k.paint(W.WOOD2, 0.1)
			K.hose(k, [Vector3(g * 3.7, 0.05, z), Vector3(g * 3.0, 2.2, z * 0.85 - 0.15), Vector3(g * 2.2, 4.3, z * 0.6 - 0.4), Vector3(g * 0.8, 5.9, z * 0.3 - 0.7), Vector3(0, 6.15, -1.0)], [0.34, 0.25, 0.22, 0.20, 0.22], 10)
			for i in 3:
				var p := Vector3(g * (3.35 - i * 0.55), 1.3 + i * 1.4, z * (0.92 - 0.14 * i) - 0.1 - 0.12 * i)
				k.paint(W.WOOD2, 0.1)
				K.hose(k, [p, p + Vector3(g * 0.55, 0.45, 0), p + Vector3(g * 0.75, 1.0, 0)], [0.12, 0.08, 0.02], 7)
				if i < 2:
					W.lantern(k, p + Vector3(g * 0.52, 0.0, 0), 1.25, 1 + i)
	k.paint(K.GOLD, 0.8).push(Vector3(0, 6.15, -1.0), Vector3(90, 0, 0)).push(Vector3(0, -0.5, 0)).cyl(0.26, 1.0, 0.06, 18).pop().pop()
	W.bulbs(k, Vector3(-3.2, 2.3, 0.75), Vector3(3.2, 2.3, 0.75), 0.9, 16)
	k = _new(o, "batswing_ship")                      # die Fledermaus hängt kopfüber und hält den Korb
	k.paint(W.DARK, 0.4).rod(Vector3(0, 0, 0), Vector3(0, -1.15, 0), 0.10, 9)
	k.push(Vector3(0, -2.05, 0.0), Vector3.ZERO, Vector3.ONE * 2.2)
	K.bat(k, Vector3.ZERO, 1.0, K.PLUM, false)
	k.pop()
	for g: float in [-1.0, 1.0]:
		k.paint(W.DARK, 0.4)
		K.hose(k, [Vector3(g * 0.35, -2.75, 0), Vector3(g * 0.95, -3.4, 0), Vector3(g * 1.85, -4.35, 0)], [0.075, 0.065, 0.065], 7)
		K.hose(k, [Vector3(g * 0.20, -2.80, 0), Vector3(g * 0.10, -3.6, 0), Vector3(g * 0.05, -4.5, 0)], [0.075, 0.065, 0.065], 7)
	k.paint(K.ORANGE, 0.4).push(Vector3(0, -5.42, 0), Vector3.ZERO, Vector3(2.2, 1, 0.92)).lathe([Vector2(0, 0), Vector2(0.62, 0.02), Vector2(0.92, 0.28), Vector2(1.0, 0.70), Vector2(0.94, 0.95), Vector2(0.86, 0.95), Vector2(0.84, 0.62), Vector2(0, 0.42)], 34).pop()
	for i in 12:                                      # Kürbisrippen
		var a := TAU * i / 12.0
		k.paint(K.RUSTY, 0.4).tube([Vector3(sin(a) * 1.36, -5.40, cos(a) * 0.57), Vector3(sin(a) * 2.04, -5.13, cos(a) * 0.86), Vector3(sin(a) * 2.22, -4.72, cos(a) * 0.94), Vector3(sin(a) * 2.09, -4.47, cos(a) * 0.88)], 0.05, 5)
	k.paint(K.GOLD, 0.7).push(Vector3(0, -4.46, 0), Vector3.ZERO, Vector3(2.2, 1, 0.92)).torus(0.94, 0.05, 36, 6).pop()
	for g: float in [-1.0, 1.0]:
		for x: float in [0.50, 1.42]:
			k.push(Vector3(g * x, -4.72 if x > 1.0 else -4.80, 0), Vector3(0, g * 90, 0))
			bench(k, Vector3.ZERO, 1.05, [K.PLUM, K.SLIME.darkened(0.15)][int(x > 1.0)])
			k.pop()
	K.pumpkin(k, Vector3(0, -5.30, 0.90), 0.34, K.GOLD, 1, 0.0, true, 30)
	k = _new(o, "batswing_wing")
	K.bat_wing(k, 1.0, 2.3, K.PLUM, Vector3.ZERO)


# --- Gespensterexpress --------------------------------------------------------------------------------------------------------

static func _ghosttrain(o: Dictionary) -> void:
	var k := _new(o, "ghosttrain_base")
	W.queue(k, 7, 6, M.LILAC, M.SUN)
	floor_(k, 7, 6)
	var c := Vector3(-0.4, 0.05, -1.35)
	var back := RidePath.lay(o, "ghosttrain", k, func(k: MeshKit, r: RidePath) -> void:
		r.rails(k, 0.30, K.SLIME.darkened(0.2), W.WOOD2, 0.85), func(k: MeshKit, r: RidePath) -> void:
		props(k, r, 2.3, func(p: Vector3) -> bool: return not r.open and Vector2(p.x - c.x, p.z - c.z).length() < 3.7 and p.y < 2.9), 5.95)
	# Riesenkürbis mit zwei Toren: Der Zug fährt links hinein und kommt rechts durch den Mund heraus
	k.push(c, Vector3(0, 90, 0), Vector3(1.0, 0.92, 1.0) * 3.15)
	for side in 2:
		var first := k.v.size()
		for j in 22:
			for i in 61:
				var a := TAU * i / 60.0
				var v := j / 21.0
				var q := K.skin(a, v) * (1.0 if side == 0 else 0.93)
				k.paint(K.ORANGE.darkened(0.20 * pow(absf(cos(a * 5.0)), 5.0) + 0.10 * (1.0 - v)) if side == 0 else Color("ffb34a"), 0.45 if side == 0 else 0.2, 0.0 if side == 0 else 0.35)
				k._vert(q, (q - Vector3(0, 0.78, 0)).normalized() * (1.0 if side == 0 else -1.0))
		for j in 21:
			for i in 60:
				var a := TAU * (i + 0.5) / 60.0
				var y := K.skin(a, (j + 0.5) / 21.0)
				if absf(y.x) < 0.34 and y.y > 0.32 and y.y < 1.02 and absf(y.z) > 0.5:      # Löcher vorn und hinten
					continue
				var n0 := first + j * 61 + i
				k._tri(n0, n0 + 1, n0 + 61)
				k._tri(n0 + 1, n0 + 62, n0 + 61)
				k._tri(n0, n0 + 61, n0 + 1)
				k._tri(n0 + 1, n0 + 61, n0 + 62)
	k.paint(K.GLOW, 0.4, 1.25)
	for g: float in [-1.0, 1.0]:
		K._dot(k, g * 0.42, 0.735, 0.155, 0.155)
	k.paint(K.CREAM, 0.5)
	for q: Array in [[-0.17, 1.0, 180.0], [0.17, 1.0, 180.0], [0.0, 0.36, 0.0]]:                     # Zähnchen
		k.push(Vector3(q[0], q[1], sqrt(maxf(0.0, 0.97 - float(q[0]) * float(q[0])))), Vector3(0, 0, q[2])).rbox(Vector3(0.12, 0.17, 0.07), 0.025, 1).pop()
	k.paint(K.STEM, 0.2)
	K.hose(k, [Vector3(0, 1.43, 0), Vector3(0.03, 1.62, 0.01), Vector3(0.14, 1.82, 0.04), Vector3(0.30, 1.90, 0.08)], [0.21, 0.13, 0.11, 0.13], 10)
	k.push(Vector3.ZERO, Vector3(0, -90, 0))           # zweites Gesicht zum Weg hin
	k.paint(K.GLOW, 0.4, 1.25)
	for g: float in [-1.0, 1.0]:
		K._dot(k, g * 0.36, 0.665, 0.15, 0.16)
	K._on(k, [[-0.58, 0.50], [-0.40, 0.41], [-0.15, 0.37], [0.15, 0.37], [0.40, 0.41], [0.58, 0.50]], 0.075)
	k.pop()
	for i in 4:                                        # drinnen hängen Laternen, Fledermäuse gucken zu
		var z := -0.55 + i * 0.36
		K.pumpkin(k, Vector3(0.30 * (1.0 if i % 2 else -1.0), 1.03, z), 0.075, K.GOLD, 1, 180.0, true, 20)
		K.bat(k, Vector3(0.52 * (-1.0 if i % 2 else 1.0), 0.92, z), 0.16, K.PLUM, true, Vector3(0, 180, 0))
	k.pop()
	K.ghost(k, Vector3(-5.6, 0.2, 0.2), 1.05, K.CREAM, 1, true, 40.0)
	K.cat(k, Vector3(1.6, 4.62, -1.0), 0.95, K.INK, 1, 60.0)
	for e: Array in [[5.6, -5.0, 0.62, 1], [-5.6, -5.1, 0.55, 3], [2.8, -3.9, 0.75, 2]]:
		K.pumpkin(k, Vector3(e[0], 0.08, e[1]), e[2], [K.ORANGE, K.GOLD, K.RUSTY][int(e[3]) % 3], e[3], 0.0, true, 30)
	k = _new(o, "ghosttrain_car0")                    # Lok: ein Gespenst mit Schaffnermütze auf einem Kessel
	k.paint(W.DARK, 0.4).push(Vector3(0, 0.12, 0)).rbox(Vector3(0.74, 0.18, 1.55), 0.06, 1).pop()
	k.paint(K.PLUM, 0.5).push(Vector3(0, 0.55, -0.30), Vector3(90, 0, 0)).cyl(0.36, 0.95, 0.06, 20).pop()
	k.paint(K.GOLD, 0.8)
	for z: float in [-0.18, 0.18, 0.52]:
		k.push(Vector3(0, 0.55, z), Vector3(90, 0, 0)).torus(0.365, 0.032, 22, 6).pop()
	K.pumpkin(k, Vector3(0, 0.20, 0.62), 0.42, K.ORANGE, 4, 0.0, false, 30)
	k.paint(W.DARK, 0.5).push(Vector3(0, 0.86, 0.32)).lathe([Vector2(0.11, 0), Vector2(0.11, 0.34), Vector2(0.21, 0.52), Vector2(0.16, 0.54), Vector2(0, 0.42)], 13).pop()
	k.push(Vector3(0, 0.34, -0.52), Vector3.ZERO, Vector3.ONE * 0.86)
	K.ghost(k, Vector3.ZERO, 1.0, K.CREAM, 1)
	k.paint(K.PLUM, 0.3).push(Vector3(0, 1.22, 0.02), Vector3(-8, 0, 6)).lathe([Vector2(0.30, 0), Vector2(0.34, 0.16), Vector2(0, 0.20)], 18).pop()
	k.paint(K.GOLD, 0.6).push(Vector3(0, 1.26, 0.27)).sph(Vector3(0.26, 0.03, 0.15), 14, 5).pop()
	k.pop()
	for i in 3:                                       # Wagen: Kürbis, Bonbonglas, Kessel
		var q: Color = [K.ORANGE, K.PINK, K.SLIME.darkened(0.15)][i]
		k = _new(o, "ghosttrain_car%d" % (i + 1))
		k.paint(W.DARK, 0.4).push(Vector3(0, 0.12, 0)).rbox(Vector3(0.74, 0.18, 1.35), 0.06, 1).pop()
		for a in 12:
			var b := TAU * a / 12.0
			k.paint(q if a % 2 else q.darkened(0.12), 0.45)
			K.hose(k, [Vector3(sin(b) * 0.36, 0.16, cos(b) * 0.40), Vector3(sin(b) * 0.55, 0.32, cos(b) * 0.66), Vector3(sin(b) * 0.55, 0.58, cos(b) * 0.66), Vector3(sin(b) * 0.47, 0.72, cos(b) * 0.56)], [0.10, 0.17, 0.17, 0.08], 7, 2)
		bench(k, Vector3(0, 0.62, -0.16), 0.90, K.CREAM.lerp(K.PLUM, 0.55))
		K.pumpkin(k, Vector3(0, 0.28, 0.70), 0.21, K.GOLD, 1 + i, 0.0, true, 20)


# --- Schleimfahrt -------------------------------------------------------------------------------------------------------------

static func _slimetub(o: Dictionary) -> void:
	var k := _new(o, "slimetub_base")
	W.queue(k, 7, 6, M.LILAC, M.SUN)
	floor_(k, 7, 6)
	var back := RidePath.lay(o, "slimetub", k, func(k: MeshKit, r: RidePath) -> void:
		k.paint(W.WOOD, 0.1)                               # Holzrinne, darin leuchtet der Schleim
		r.ribbon(k, [Vector2(-0.98, -0.42), Vector2(-0.98, 0.20), Vector2(-0.76, 0.20), Vector2(-0.72, -0.16)])
		r.ribbon(k, [Vector2(0.72, -0.16), Vector2(0.76, 0.20), Vector2(0.98, 0.20), Vector2(0.98, -0.42), Vector2(-0.98, -0.42)])
		var first := k.v.size()
		k.paint(K.SLIME, 0.85, 0.35)
		r.ribbon(k, [Vector2(-0.74, -0.02), Vector2(0.74, -0.02)])
		for i in range(first, k.v.size()):
			var p := k.v[i]
			k.n[i] = Vector3.UP
			var q := L.ns(p.x * 1.6 + 3.0, p.z * 1.6 + p.y)
			k.c[i] = K.SLIME.lerp(K.SLIME.lerp(Color("dcff9a"), smoothstep(0.45, 0.8, q)).lerp(Color("6fae2e"), smoothstep(0.42, 0.15, q)), r.calm(p))
		for j in r.marks(1.1):                       # Schleimnasen über den Rand
			var t := r.at(j * 1.1)
			var g := 1.0 if j % 2 else -1.0
			var d := Vector3(t.basis.x.x, 0, t.basis.x.z).normalized() * g
			var p := t.origin + d * 0.94 + Vector3(0, 0.20, 0)
			k.paint(K.SLIME, 0.85, 0.3).tube([p - d * 0.14, p + d * 0.10, p + d * 0.12 - Vector3(0, 0.22 + 0.24 * absf(sin(j * 1.9)), 0)], [0.09, 0.10, 0.075], 7), func(k: MeshKit, r: RidePath) -> void:
		for j in r.marks(2.2):
			var p := r.pos(j * 2.2)
			if p.y < 1.0:
				continue
			for g: float in [-1.0, 1.0]:
				var t := r.at(j * 2.2)
				var d := Vector3(t.basis.x.x, 0, t.basis.x.z).normalized() * g
				W.beam(k, Vector3(p.x, 0.05, p.z) + d * 0.95, p + d * 0.70 - Vector3(0, 0.40, 0), 0.11, [W.WOOD, W.WOOD2][j % 2]), 6.6)
	# Riesenkessel überm Feuer, die Hexenkatze rührt
	k.push(KETTLE)
	for i in 8:
		var a := TAU * i / 8.0
		k.paint([Color("ff8a2a"), Color("ffc93c")][i % 2], 0.3, 1.2).push(Vector3(cos(a) * 0.95, 0.1, sin(a) * 0.95)).lathe([Vector2(0.26, 0), Vector2(0.20, 0.22), Vector2(0, 0.70 + 0.2 * (i % 3))], 8).pop()
	K.cauldron(k, Vector3(0, 0.45, 0), 1.55)
	K.broom(k, Vector3(-0.7, 4.9, 0.2), Vector3(-0.1, 2.6, 0.1), 0.09)
	for i in 5:
		K.ell(k, Vector3(cos(i * 2.4) * 0.7, 3.2 + i * 0.36, sin(i * 2.4) * 0.6), Vector3.ONE * (0.24 - 0.03 * i), K.SLIME.lightened(0.2), Vector3.ZERO, 10, 0.9, 0.4)
	k.pop()
	K.cat(k, Vector3(3.3, 0.08, -1.7), 1.05, K.INK, 0, -20.0)
	K.hat(k, Vector3(3.27, 1.60, -1.62), 0.25, K.PLUM, K.ORANGE, 1.0, Vector3(-4, 0, -10))
	for e: Array in [[-3.4, -2.4, 0.72, 1], [4.3, 0.6, 0.5, 2], [-3.9, -3.6, 0.45, 0]]:
		K.pumpkin(k, Vector3(e[0], 0.08, e[1]), e[2], [K.ORANGE, K.GOLD, K.RUSTY][int(e[3]) % 3], e[3], 0.0, true, 30)
	for i in 3:                                         # Boote: Badewannen mit Schaum und Entchen
		var c: Color = [K.PLUM, K.ORANGE, K.PINK][i]
		k = _new(o, "slimetub_boat%d" % i)
		k.push(Vector3.ZERO, Vector3.ZERO, Vector3(0.62, 1, 1.28))
		k.paint(c, 0.6).lathe([Vector2(0, -0.14), Vector2(0.66, -0.10), Vector2(0.92, 0.16), Vector2(1.0, 0.50)], 26)
		k.paint(K.CREAM, 0.6).lathe([Vector2(1.0, 0.50), Vector2(1.06, 0.56), Vector2(1.0, 0.62), Vector2(0.92, 0.56), Vector2(0.80, 0.22), Vector2(0, 0.16)], 26)
		k.pop()
		for z: float in [0.38, -0.38]:
			bench(k, Vector3(0, 0.46, z), 0.90, c.lightened(0.15), false)
			k.paint(K.GOLD, 0.7).rod(Vector3(-0.44, 0.72, z + 0.32), Vector3(0.44, 0.72, z + 0.32), 0.028, 6)
		k.paint(K.GOLD, 0.8)                             # Wasserhahn am Heck
		K.hose(k, [Vector3(0, 0.40, -1.24), Vector3(0, 0.98, -1.26), Vector3(0, 1.12, -1.06), Vector3(0, 0.96, -0.94)], 0.055, 8)
		for q in 9:
			var a := TAU * q / 9.0
			k.paint(Color("f4ffe4"), 0.6).push(Vector3(cos(a) * 0.60, 0.60, sin(a) * 1.22)).ball(0.13 + 0.04 * (q % 2), 9).pop()
		k.push(Vector3(0, 0.56, 1.24), Vector3.ZERO, Vector3.ONE)      # Galionsfigur
		match i:
			0: K.ghost(k, Vector3(0, -0.05, 0), 0.52, K.CREAM, 1)
			1: K.pumpkin(k, Vector3(0, -0.02, 0), 0.32, K.ORANGE, 1, 0.0, true, 30)
			2: K.cat_head(k, Vector3(0, 0.28, 0), 0.62, K.INK)
		k.pop()
