class_name ModelsRides
extends RefCounted
## Fahrgeschäfte 11 bis 30.

const M := preload("res://scripts/gfx/models.gd")
const WATER := Color("5fd0f5")
const ICE := Color("e6f6ff")


static func add(o: Dictionary) -> void:
	_flume(o)
	_raft(o)
	_splash(o)
	_mouse(o)
	_train(o)
	_cycle(o)
	_sled(o)
	_octo(o)
	_disco(o)
	_balloons(o)
	_bees(o)
	_space(o)
	_panda(o)
	_prop(o)
	_volcano(o)
	_giraffe(o)
	_washer(o)
	_pizza(o)
	_bus(o)
	_funhouse(o)


static func _floor(k: MeshKit, w: float, d: float, c: Color, y := 0.1) -> void:
	k.paint(c, 0.2).lit(0.7).push(Vector3(0, y * 0.5, -1.0)).rbox(Vector3(w * 2.0 - 0.2, y, (d - 1.0) * 2.0 - 0.2), 0.05).pop()


static func _bench(k: MeshKit, p: Vector3, w: float, c: Color) -> void:
	k.paint(c, 0.4).push(p).rbox(Vector3(w, 0.1, 0.42), 0.04, 1).pop()
	k.push(p + Vector3(0, 0.27, -0.22)).rbox(Vector3(w, 0.5, 0.1), 0.045, 1).pop()


static func _tree(k: MeshKit, p: Vector3, s := 1.0) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(M.WOOD2, 0.15).cyl(0.14, 0.5, 0.03, 7)
	for i in 3:
		k.paint(M.LEAF2.lerp(M.LEAF, i * 0.25), 0.15).push(Vector3(0, 0.35 + i * 0.5, 0)).lathe([Vector2(0.72 - i * 0.18, 0), Vector2(0.3 - i * 0.08, 0.7), Vector2(0, 0.85)], 10).pop()
	k.pop()


# 1 --- Biberbahn (Wildwasserbahn) -------------------------------------------------------

static func _flume(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 7, 6, M.WOOD, M.SKY)
	_floor(k, 7, 6, Color("a9dc7f"))
	var back := RidePath.lay(o, "flume", k, func(k: MeshKit, r: RidePath) -> void:
		k.paint(M.WOOD, 0.25)
		r.ribbon(k, [Vector2(-0.8, -0.3), Vector2(-0.8, 0.42), Vector2(-0.66, 0.42), Vector2(-0.66, 0.05)])
		r.ribbon(k, [Vector2(0.66, 0.05), Vector2(0.66, 0.42), Vector2(0.8, 0.42), Vector2(0.8, -0.3)])
		k.paint(M.WOOD2, 0.2)
		r.ribbon(k, [Vector2(0.8, -0.3), Vector2(-0.8, -0.3)])
		k.paint(WATER, 0.95, 0.15).lit(0.85)
		r.ribbon(k, [Vector2(-0.66, 0.08), Vector2(0.66, 0.08)]), func(k: MeshKit, r: RidePath) -> void:
		r.posts(k, M.WOOD, M.WOOD2, 1.9, 1.2, 0.15))
	# Platschbecken
	k.paint(WATER, 0.95, 0.15).lit(0.85).push(Vector3(-0.6, 0.12, 2.9)).rbox(Vector3(4.6, 0.2, 2.1), 0.1).pop()
	# Riesenbiber
	k.push(Vector3(0.4, 0.1, -1.6), Vector3(0, 8, 0))
	var f := Color("a8683c")
	k.paint(f, 0.25).push(Vector3(0, 1.15, 0)).sph(Vector3(1.05, 1.2, 0.95), 22, 14).pop()
	k.push(Vector3(0, 2.7, 0.15)).ball(0.82, 20).pop()
	k.paint(Color("e2b487"), 0.25).push(Vector3(0, 1.05, 0.35)).sph(Vector3(0.75, 0.9, 0.72), 18, 12).pop()
	k.push(Vector3(0, 2.5, 0.72)).sph(Vector3(0.42, 0.3, 0.32), 14, 9).pop()
	k.paint(M.WHITE, 0.6)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.1, 2.2, 0.94)).rbox(Vector3(0.17, 0.32, 0.08), 0.03, 1).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.33, 2.95, 0.78), 0.17)
		k.paint(f, 0.25).push(Vector3(s * 0.62, 3.3, 0)).ball(0.22, 10).pop()
		k.push(Vector3(s * 0.95, 1.5, 0.45), Vector3(-40, 0, s * 25)).sph(Vector3(0.24, 0.55, 0.24), 10, 8).pop()
	k.paint(M.DARK, 0.6).push(Vector3(0, 2.68, 1.02)).sph(Vector3(0.14, 0.1, 0.08), 8, 6).pop()
	k.paint(M.WOOD2, 0.3).push(Vector3(0, 0.45, -1.35), Vector3(50, 0, 0)).sph(Vector3(0.6, 0.12, 1.0), 16, 8).pop()
	k.pop()
	_tree(k, Vector3(3.4, 0.1, -2.6), 1.3)
	_tree(k, Vector3(-3.2, 0.1, -2.4), 1.5)
	_tree(k, Vector3(4.2, 0.1, -0.6), 1.0)
	o["flume_base"] = k
	k = MeshKit.new()
	k.paint(M.WOOD, 0.3).push(Vector3(0, 0.18, 0), Vector3(90, 0, 0)).push(Vector3(0, -1.35, 0)).cyl(0.5, 2.7, 0.12, 14).pop().pop()
	k.paint(Color("e2b487"), 0.3)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0.18, s * 1.34), Vector3(90, 0, 0)).push(Vector3(0, -0.04, 0)).cyl(0.4, 0.08, 0.03, 14).pop().pop()
	k.paint(M.WOOD2, 0.2).push(Vector3(0, 0.55, -0.05)).rbox(Vector3(0.62, 0.3, 2.1), 0.1).pop()
	for i in 4:
		k.paint([M.RED, M.SUN, M.SKY, M.LEAF][i], 0.4).push(Vector3(0, 0.86, -0.98 + i * 0.52)).rbox(Vector3(0.62, 0.34, 0.08), 0.03, 1).pop()
	o["flume_log"] = k


# 2 --- Strudel-Rafting ------------------------------------------------------------------

static func _raft(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 7, 6, M.TEAL, M.ORANGE)
	_floor(k, 7, 6, Color("d9c39a"))
	var back := RidePath.lay(o, "raft", k, func(k: MeshKit, r: RidePath) -> void:
		k.paint(Color("b98f63"), 0.15)
		r.ribbon(k, [Vector2(-1.35, -0.6), Vector2(-1.3, 0.3), Vector2(-1.02, 0.3), Vector2(-0.95, -0.1)])
		r.ribbon(k, [Vector2(0.95, -0.1), Vector2(1.02, 0.3), Vector2(1.3, 0.3), Vector2(1.35, -0.6)])
		k.paint(Color("6fd6fa"), 0.95, 0.15).lit(0.85)
		r.ribbon(k, [Vector2(-1.0, 0.0), Vector2(1.0, 0.0)])
		var st := RidePath.of("raft").length / 26.0
		for i in r.marks(st):
			var t := r.at(i * st)
			k.paint(M.WHITE, 0.6, 0.1).push(t * Vector3(sin(i * 2.3) * 0.6, 0.02, 0)).sph(Vector3(0.3, 0.05, 0.13), 8, 4).pop()
			if r.open or i > 2 and i < 24:
				k.paint(M.STONE.darkened(0.12 * (i % 3)), 0.15).push(t * Vector3(1.35 if i % 2 else -1.35, 0.15, 0), Vector3(i * 20, i * 50, 0)).rbox(Vector3(0.75, 0.6, 0.65), 0.2).pop(), Callable(), RidePath.of("raft").length / 26.0 * 5.0)
	# Berg mit Wasserfall
	k.push(Vector3(0, 0.05, -1.4))
	k.paint(Color("b0886a"), 0.12).lathe([Vector2(2.6, 0), Vector2(2.2, 0.9), Vector2(1.7, 1.5), Vector2(1.35, 2.7), Vector2(0.8, 3.4), Vector2(0, 3.7)], 11)
	k.paint(M.LEAF, 0.15).push(Vector3(0, 3.35, 0)).sph(Vector3(1.0, 0.45, 1.0), 12, 7).pop()
	k.paint(Color("9be6ff"), 0.95, 0.35).tube([Vector3(0.1, 3.4, 0.7), Vector3(0.15, 3.1, 1.25), Vector3(0.2, 1.8, 1.65), Vector3(0.25, 0.5, 2.3)], [0.25, 0.32, 0.4, 0.55], 9)
	k.pop()
	_tree(k, Vector3(-1.9, 0.9, -2.2), 0.9)
	_tree(k, Vector3(2.0, 0.7, -0.6), 0.8)
	o["raft_base"] = k
	for ci in 2:
		k = MeshKit.new()
		k.paint([M.ORANGE, M.SUN][ci], 0.5).push(Vector3(0, 0.12, 0)).torus(0.86, 0.22, 26, 10, []).pop()
		k.paint(M.DARK.lightened(0.2), 0.3).push(Vector3(0, 0.02, 0)).cyl(0.82, 0.12, 0.03, 22).pop()
		k.paint(M.WHITE, 0.5).push(Vector3(0, 0.14, 0)).cyl(0.2, 0.42, 0.04, 12).pop()
		k.paint(M.RED, 0.6).push(Vector3(0, 0.6, 0)).torus(0.24, 0.04, 16, 6).pop()
		for i in 6:
			var a := TAU * i / 6.0
			k.paint(M.TEAL, 0.4).push(Vector3(sin(a) * 0.78, 0.42, cos(a) * 0.78), Vector3(0, rad_to_deg(a), 0)).rbox(Vector3(0.42, 0.4, 0.1), 0.04, 1).pop()
		o["raft_boat%d" % ci] = k


# 3 --- Piratenspritzer (Splash Battle) -----------------------------------------------------

static func _splash(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, M.RED, M.SKY)
	k.paint(WATER, 0.95, 0.12).lit(0.85).push(Vector3(0, 0.12, -1.0)).rbox(Vector3(9.4, 0.22, 7.4), 0.08).pop()
	for z: float in [-3.85, 3.85]:
		k.paint(M.WOOD, 0.3).push(Vector3(0, 0.22, z - 1.0)).rbox(Vector3(9.8, 0.44, 0.24), 0.1).pop()
	for x: float in [-4.78, 4.78]:
		k.paint(M.WOOD, 0.3).push(Vector3(x, 0.22, -1.0)).rbox(Vector3(0.24, 0.44, 7.8), 0.1).pop()
	# Schatzinsel
	k.push(Vector3(0, 0.1, -1.0))
	k.paint(Color("ffe3a3"), 0.15).sph(Vector3(1.9, 0.55, 1.15), 22, 10)
	k.paint(M.WOOD, 0.2).tube([Vector3(-0.7, 0.4, 0), Vector3(-0.6, 1.4, 0), Vector3(-0.3, 2.4, 0)], [0.17, 0.13, 0.11], 8)
	for i in 6:
		var a := TAU * i / 6
		k.paint(M.LEAF if i % 2 else M.LEAF2, 0.3).push(Vector3(-0.3 + cos(a) * 0.55, 2.4, sin(a) * 0.55), Vector3(0, -rad_to_deg(a), -22)).sph(Vector3(0.62, 0.06, 0.2), 9, 5).pop()
	k.paint(M.WOOD2, 0.3).push(Vector3(0.6, 0.65, 0.15), Vector3(0, -15, 0)).rbox(Vector3(0.9, 0.45, 0.55), 0.06).pop()
	k.push(Vector3(0.62, 1.05, -0.1), Vector3(-40, -15, 0)).rbox(Vector3(0.9, 0.16, 0.55), 0.06).pop()
	for i in 9:
		k.paint(M.GOLD, 0.9, 0.4).push(Vector3(0.35 + (i % 3) * 0.25, 0.92 + (i / 3) * 0.06, 0.1 + (i % 2) * 0.12)).ball(0.1, 7).pop()
	k.pop()
	# Zielscheiben
	for i in 4:
		var x: float = [-4.3, 4.3, -4.3, 4.3][i]
		var z: float = [-4.3, -4.3, 2.2, 2.2][i]
		k.paint(M.WHITE, 0.4).push(Vector3(x, 0.2, z)).cyl(0.07, 1.5, 0.02, 8).pop()
		for j in 3:
			k.paint([M.RED, M.WHITE, M.RED][j], 0.5).push(Vector3(x, 1.9, z), Vector3(90, -signf(x) * 45, 0)).cyl(0.5 - j * 0.16, 0.08 + j * 0.03, 0.02, 20).pop()
	o["splash_base"] = k
	for ci in 2:
		k = MeshKit.new()
		var c: Color = [M.RED, M.LILAC][ci]
		k.paint(M.WOOD, 0.3).push(Vector3(0, 0.25, 0)).sph(Vector3(0.62, 0.42, 1.05), 18, 10).pop()
		k.paint(c, 0.4).push(Vector3(0, 0.46, 0)).rbox(Vector3(1.15, 0.12, 1.75), 0.05).pop()
		_bench(k, Vector3(0, 0.6, -0.2), 0.95, c)
		k.paint(M.WOOD2, 0.3).push(Vector3(0, 0.5, -0.75)).cyl(0.05, 1.7, 0.01, 7).pop()
		k.paint(M.DARK, 0.3).prism(PackedVector2Array([Vector2(0.03, 1.4), Vector2(0.03, 2.15), Vector2(0.75, 1.78)]), 0.04)
		k.paint(M.GOLD, 0.7).push(Vector3(0, 0.72, 0.75), Vector3(60, 0, 0)).cyl(0.08, 0.5, 0.02, 10, 0.12).pop()
		o["splash_boat%d" % ci] = k


# 4 --- Käsemaus (Wilde Maus) -----------------------------------------------------------------

static func _mouse(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 7, 6, M.SUN, M.CORAL)
	_floor(k, 7, 6, Color("fff0c0"))
	var back := RidePath.lay(o, "mouse", k, func(k: MeshKit, r: RidePath) -> void:
		r.rails(k, 0.36, M.CORAL, M.CREAM, 0.8), func(k: MeshKit, r: RidePath) -> void:
		r.posts(k, M.SUN, M.WHITE, 2.1, 1.3, 0.1), 6.4)
	# Käseberg
	k.push(Vector3(-1.0, 0.05, -2.6))
	k.paint(Color("ffcf45"), 0.35).push(Vector3(0, 0.0, 0)).prism(PackedVector2Array([Vector2(-3.2, 0), Vector2(-3.2, 1.7), Vector2(3.4, 0.7), Vector2(3.4, 0)]), 3.0).pop()
	for i in 9:
		k.paint(Color("e9a92a"), 0.3).push(Vector3(-2.6 + (i % 5) * 1.25, 0.4 + (i % 3) * 0.3, 1.5)).sph(Vector3(0.27, 0.24, 0.07), 12, 7).pop()
	k.pop()
	# Riesenmaus
	k.push(Vector3(1.9, 0.05, 0.4), Vector3(0, 12, 0))
	var g := Color("b9b6cf")
	k.paint(g, 0.3).push(Vector3(0, 0.8, 0)).sph(Vector3(0.75, 0.85, 0.7), 18, 12).pop()
	k.push(Vector3(0, 1.75, 0.15)).sph(Vector3(0.58, 0.55, 0.62), 18, 12).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(g, 0.3).push(Vector3(s * 0.55, 2.3, -0.05), Vector3(90, 0, 0)).push(Vector3(0, -0.06, 0)).cyl(0.42, 0.12, 0.05, 18).pop().pop()
		k.paint(M.PINK, 0.3).push(Vector3(s * 0.55, 2.3, 0.04)).sph(Vector3(0.29, 0.29, 0.05), 14, 8).pop()
		M.eye(k, Vector3(s * 0.22, 1.92, 0.68), 0.13)
	k.paint(M.PINK, 0.6).push(Vector3(0, 1.68, 0.8)).ball(0.1, 10).pop()
	M.smile(k, Vector3(0, 1.5, 0.72), 0.15, 0.025, 0.03)
	k.paint(M.PINK, 0.3).tube([Vector3(0, 0.4, -0.6), Vector3(0.5, 0.3, -1.0), Vector3(1.0, 0.6, -0.9), Vector3(1.1, 1.0, -0.7)], 0.07, 7)
	k.pop()
	o["mouse_base"] = k
	for ci in 2:
		k = MeshKit.new()
		var c: Color = [g, Color("e0a57a")][ci]
		k.paint(c, 0.5).push(Vector3(0, 0.42, 0)).rbox(Vector3(1.0, 0.46, 1.25), 0.2, 3).pop()
		k.push(Vector3(0, 0.82, -0.52)).rbox(Vector3(0.95, 0.6, 0.18), 0.08).pop()
		k.push(Vector3(0, 0.42, 0.62)).sph(Vector3(0.42, 0.28, 0.4), 14, 9).pop()
		k.paint(M.DARK, 0.4).push(Vector3(0, 0.62, 0.02)).rbox(Vector3(0.8, 0.1, 0.7), 0.04, 1).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(c, 0.5).push(Vector3(s * 0.34, 0.82, 0.55)).sph(Vector3(0.2, 0.2, 0.05), 12, 7).pop()
			k.paint(M.PINK, 0.4).push(Vector3(s * 0.34, 0.82, 0.6)).sph(Vector3(0.12, 0.12, 0.03), 10, 6).pop()
			k.paint(M.DARK, 0.8).push(Vector3(s * 0.15, 0.55, 0.95)).ball(0.05, 7).pop()
		k.paint(M.PINK, 0.6).push(Vector3(0, 0.42, 1.03)).ball(0.07, 8).pop()
		o["mouse_car%d" % ci] = k


# 5 --- Bummelbahn ------------------------------------------------------------------------------

static func _train(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 7, 6, M.RED, M.LEAF)
	_floor(k, 7, 6, Color("a9dc7f"))
	var back := RidePath.lay(o, "train", k, func(k: MeshKit, r: RidePath) -> void:
		k.paint(M.STONE.lerp(M.CREAM, 0.4), 0.1)
		r.ribbon(k, [Vector2(-0.62, -0.12), Vector2(-0.45, -0.08), Vector2(0.45, -0.08), Vector2(0.62, -0.12)])
		r.rails(k, 0.3, Color("8d97b8"), M.WOOD2, 0.6))
	# Tunnelberg hinten
	for x: float in [-1.5, 1.5]:
		k.paint(Color("8ccf63"), 0.12).push(Vector3(x, 0, -4.9)).lathe([Vector2(1.0, 0), Vector2(1.0, 0.0)], 4).pop()
	var n := 15
	for side in 2:
		k.paint(Color("8ccf63") if side == 0 else M.DARK, 0.12)
		var first := k.v.size()
		for i in n:
			var a := PI * i / (n - 1.0)
			var nn := Vector3(0, sin(a), cos(a)) * (1.0 if side == 0 else -1.0)
			var rad := 1.95 if side == 0 else 1.35
			for x: float in [-2.6, 2.6]:
				k._vert(Vector3(x, sin(a) * rad * (1.15 if side == 0 else 1.25), -4.9 + cos(a) * rad), nn)
		k._grid(first, 2, n)
	for x: float in [-2.6, 2.6]:
		var arc := []
		for i in n:
			var a := PI * i / (n - 1.0)
			arc.push_back(Vector3(x, sin(a) * 1.95, -4.9 + cos(a) * 1.62))
		k.paint(M.STONE, 0.2).tube(arc, 0.3, 8)
	for i in 5:
		k.paint(M.LEAF, 0.12).push(Vector3(-2.0 + i * 1.0, 2.15 + (i % 2) * 0.15, -4.9)).ball(0.42, 9).pop()
	# Dorf in der Mitte
	for i in 3:
		k.push(Vector3(-2.2 + i * 2.2, 0.1, -1.2 + (i % 2) * 0.6), Vector3(0, i * 25 - 25, 0))
		k.paint([M.CREAM, Color("ffd2b8"), Color("cfe9ff")][i], 0.2).push(Vector3(0, 0.55, 0)).rbox(Vector3(1.3, 1.1, 1.1), 0.06).pop()
		k.paint([M.CORAL, M.TEAL, M.LILAC][i], 0.3).push(Vector3(0, 1.1, 0), Vector3(0, 45, 0)).lathe([Vector2(1.12, 0), Vector2(0, 0.9)], 4).pop()
		k.paint(M.WOOD, 0.3).push(Vector3(0, 0.35, 0.56)).rbox(Vector3(0.32, 0.6, 0.06), 0.03, 1).pop()
		k.paint(Color("ffe06b"), 0.5, 1.0).push(Vector3(0.38, 0.7, 0.56)).rbox(Vector3(0.24, 0.24, 0.05), 0.02, 1).pop()
		k.pop()
	_tree(k, Vector3(-3.6, 0.1, -2.6), 1.2)
	_tree(k, Vector3(3.4, 0.1, 0.4), 1.0)
	_tree(k, Vector3(1.2, 0.1, 0.9), 0.8)
	o["train_base"] = k
	k = MeshKit.new()
	k.paint(M.RED, 0.6).push(Vector3(0, 0.42, 0.1)).rbox(Vector3(0.85, 0.22, 1.7), 0.08).pop()
	k.paint(M.LEAF2, 0.6).push(Vector3(0, 0.78, 0.4), Vector3(90, 0, 0)).push(Vector3(0, -0.55, 0)).cyl(0.36, 1.1, 0.06, 18).pop().pop()
	k.paint(M.RED, 0.5).push(Vector3(0, 1.0, -0.5)).rbox(Vector3(0.9, 1.1, 0.75), 0.1).pop()
	k.paint(M.SUN, 0.5).push(Vector3(0, 1.62, -0.5)).rbox(Vector3(1.1, 0.12, 0.95), 0.05).pop()
	k.paint(M.DARK, 0.5).push(Vector3(0, 1.08, 0.65)).cyl(0.11, 0.42, 0.03, 12, 0.19).pop()
	k.paint(M.GOLD, 0.8).push(Vector3(0, 1.1, 0.2)).sph(Vector3(0.14, 0.18, 0.14), 10, 7).pop()
	k.paint(M.CREAM, 0.5).push(Vector3(0, 0.78, 0.98)).sph(Vector3(0.33, 0.33, 0.06), 16, 9).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.13, 0.86, 1.02), 0.09)
		for z: float in [-0.45, 0.1, 0.6]:
			k.paint(M.DARK, 0.5).push(Vector3(s * 0.42, 0.24, z), Vector3(0, 0, 90)).push(Vector3(0, -0.05, 0)).cyl(0.22, 0.1, 0.03, 14).pop().pop()
	M.smile(k, Vector3(0, 0.66, 1.05), 0.12, 0.02, 0.02)
	o["train_loco"] = k
	for ci in 3:
		k = MeshKit.new()
		k.paint([M.SKY, M.SUN, M.PINK][ci], 0.5).push(Vector3(0, 0.48, 0)).rbox(Vector3(1.0, 0.42, 1.6), 0.1).pop()
		for z: float in [-0.38, 0.42]:
			_bench(k, Vector3(0, 0.72, z), 0.86, M.CREAM)
		for s: float in [-1.0, 1.0]:
			for z: float in [-0.45, 0.45]:
				k.paint(M.DARK, 0.5).push(Vector3(s * 0.42, 0.2, z), Vector3(0, 0, 90)).push(Vector3(0, -0.05, 0)).cyl(0.18, 0.1, 0.03, 12).pop().pop()
		o["train_wagon%d" % ci] = k


# 6 --- Himmelsräder ----------------------------------------------------------------------------

static func _cycle(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 7, 5, M.SKY, M.PINK)
	_floor(k, 7, 5, Color("c9eaff"))
	var back := RidePath.lay(o, "cycle", k, func(k: MeshKit, r: RidePath) -> void:
		r.rails(k, 0.32, M.PINK, M.WHITE, 0.9), func(k: MeshKit, r: RidePath) -> void:
		r.posts(k, M.WHITE, M.SKY, 2.4, 1.1, 0.13), 6.3)
	# Wolken unter der Bahn
	for i in 6:
		var x := -4.0 + i * 1.6
		k.paint(M.WHITE, 0.1).push(Vector3(x, 0.45 + (i % 2) * 0.35, -1.4 + (i % 3) * 0.55)).sph(Vector3(1.0, 0.6, 0.75), 12, 8).pop()
	var rb := [M.RED, M.ORANGE, M.SUN, M.LEAF, M.SKY, M.LILAC]
	for i in 6:
		var arc := []
		for j in 17:
			var a := PI * j / 16.0
			arc.push_back(Vector3(-cos(a) * (3.3 - i * 0.2), 0.5 + sin(a) * (3.2 - i * 0.2), -1.2))
		k.paint(rb[i], 0.5, 0.12).tube(arc, 0.11, 7)
	o["cycle_base"] = k
	for ci in 3:
		k = MeshKit.new()
		var c: Color = [M.RED, M.SUN, M.LEAF][ci]
		k.paint(c, 0.6).tube([Vector3(0, 0.25, -0.6), Vector3(0, 0.45, 0), Vector3(0, 0.3, 0.7)], 0.07, 7)
		k.paint(M.WHITE, 0.5).push(Vector3(0, 0.12, 0)).rbox(Vector3(0.7, 0.08, 1.4), 0.03, 1).pop()
		for s: float in [-1.0, 1.0]:
			_bench(k, Vector3(s * 0.27, 0.62, -0.25), 0.44, c)
			k.paint(M.DARK, 0.5).rod(Vector3(s * 0.27 - 0.17, 0.98, 0.32), Vector3(s * 0.27 + 0.17, 0.98, 0.32), 0.035)
			k.rod(Vector3(s * 0.27, 0.98, 0.32), Vector3(s * 0.2, 0.35, 0.45), 0.03)
			for z: float in [-0.5, 0.55]:
				k.paint(M.DARK, 0.4).push(Vector3(s * 0.34, 0.14, z), Vector3(0, 0, 90)).torus(0.17, 0.05, 16, 6).pop()
		k.paint(M.WHITE, 0.5).push(Vector3(0, 0.12, -0.45)).cyl(0.03, 1.75, 0.01, 6).pop()
		k.push(Vector3(0, 1.8, -0.2)).lathe([Vector2(0.85, 0), Vector2(0.6, 0.22), Vector2(0, 0.36)], 16, [c, M.WHITE]).pop()
		o["cycle_cart%d" % ci] = k


# 7 --- Schlittenfahrt ----------------------------------------------------------------------------

const SLED_R := 3.25

static func sled_y(a: float) -> float:
	return 0.42 + 0.42 * (1.0 - cos(a * 2.0)) * 0.75


static func _sled(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, M.BLUE, M.RED)
	_floor(k, 5, 5, ICE)
	k.push(Vector3(0, 0, -1.0))
	# Schneebahn
	for ring in 3:
		var first := k.v.size()
		k.paint([Color("f7fcff"), Color("bfe4f7"), Color("bfe4f7")][ring], 0.4)
		for i in 73:
			var a := TAU * i / 72.0
			var y := sled_y(a) - 0.16
			var d := Vector3(sin(a), 0, cos(a))
			match ring:
				0:
					k._vert(d * (SLED_R - 0.75) + Vector3.UP * y, Vector3.UP)
					k._vert(d * (SLED_R + 0.72) + Vector3.UP * (y + 0.12), Vector3.UP)
				1:
					k._vert(d * (SLED_R + 0.72) + Vector3.UP * (y + 0.12), d)
					k._vert(d * (SLED_R + 0.76), d)
				2:
					k._vert(d * (SLED_R - 0.75) + Vector3.UP * y, -d)
					k._vert(d * (SLED_R - 0.8), -d)
		k._grid(first, 2, 73)
	# Schneeberg mit Iglu und Tannen
	k.paint(M.WHITE, 0.3).lathe([Vector2(2.2, 0.1), Vector2(1.7, 0.8), Vector2(1.0, 2.0), Vector2(0.5, 3.0), Vector2(0, 3.4)], 14)
	k.paint(Color("9fb3cf"), 0.2).lathe([Vector2(2.24, 0.08), Vector2(1.73, 0.78), Vector2(1.25, 1.55)], 7)
	k.pop()
	for i in 4:
		var a := i * 1.57 + 0.8
		_tree(k, Vector3(sin(a) * 1.75, 0.55, -1.0 + cos(a) * 1.75), 0.75)
	for x: float in [-4.4, 4.4]:
		_tree(k, Vector3(x, 0.1, -4.4), 1.1)
	o["sled_base"] = k
	for ci in 2:
		k = MeshKit.new()
		var c: Color = [M.RED, M.BLUE][ci]
		k.paint(M.WOOD, 0.3).push(Vector3(0, 0.3, -0.1)).rbox(Vector3(1.05, 0.12, 1.2), 0.05).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(M.GOLD, 0.7).tube([Vector3(s * 0.42, 0.06, -0.75), Vector3(s * 0.42, 0.06, 0.5), Vector3(s * 0.42, 0.2, 0.85), Vector3(s * 0.42, 0.5, 0.85)], 0.05, 7)
		_bench(k, Vector3(0, 0.44, -0.3), 0.98, c)
		k.paint(c, 0.5).push(Vector3(0, 0.5, 0.42), Vector3(-20, 0, 0)).rbox(Vector3(1.0, 0.4, 0.1), 0.04, 1).pop()
		o["sled_car%d" % ci] = k


# 8 --- Krakenarme (Polyp) ------------------------------------------------------------------------

static func _octo(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, M.LILAC, M.SUN)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("7fdcf0"), 0.6).cyl(3.95, 0.16, 0.07, 40)
	for i in 9:
		k.paint(Color("a8ecf8"), 0.6).push(Vector3(cos(i * 2.4) * 3.0, 0.17, sin(i * 2.4) * 3.0)).torus(0.35, 0.04, 16, 5).pop()
	k.pop()
	o["octo_base"] = k
	k = MeshKit.new()
	var c := Color("b06bf0")
	k.paint(c, 0.6).lathe([Vector2(1.15, 0.1), Vector2(0.95, 0.8), Vector2(0.9, 1.4), Vector2(1.25, 2.1), Vector2(1.35, 2.8), Vector2(1.05, 3.6), Vector2(0.5, 4.05), Vector2(0, 4.15)], 26)
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.48, 2.7, 1.12), 0.33)
		k.paint(M.PINK, 0.4).push(Vector3(s * 0.85, 2.15, 1.0)).sph(Vector3(0.18, 0.12, 0.08), 9, 6).pop()
	M.smile(k, Vector3(0, 2.05, 1.22), 0.35, 0.05, 0.12)
	k.paint(M.SUN, 0.5).push(Vector3(0, 4.05, 0), Vector3(0, 0, -8)).cyl(0.65, 0.1, 0.03, 20).push(Vector3(0, 0.05, 0)).cyl(0.4, 0.5, 0.05, 18).pop().pop()
	o["octo_body"] = k
	k = MeshKit.new()
	k.paint(c, 0.6).tube([Vector3(0, 0, 0.7), Vector3(0, 0.35, 1.4), Vector3(0, 0.45, 2.1), Vector3(0, 0.15, 2.9)], [0.3, 0.26, 0.2, 0.14], 10)
	for i in 4:
		k.paint(M.PINK, 0.5).push(Vector3(0, 0.02 + sin(i * 0.8) * 0.16, 1.2 + i * 0.45)).ball(0.1, 7).pop()
	o["octo_arm"] = k
	for ci in 3:
		k = MeshKit.new()
		k.lathe([Vector2(0, -0.62), Vector2(0.45, -0.6), Vector2(0.72, -0.3), Vector2(0.76, 0.05), Vector2(0.68, 0.05), Vector2(0.6, -0.25), Vector2(0, -0.4)], 22, [[M.SUN, M.CORAL, M.MINT][ci], M.WHITE])
		_bench(k, Vector3(0, -0.2, -0.22), 0.95, M.DARK.lightened(0.25))
		k.paint(M.GOLD, 0.7).rod(Vector3(-0.6, 0.12, 0.3), Vector3(0.6, 0.12, 0.3), 0.035)
		o["octo_cup%d" % ci] = k


# 9 --- Pinguin-Disco (Breakdance) -------------------------------------------------------------------

static func _disco(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, M.BLUE, M.MINT)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("5b72e0"), 0.6).lit(0.7).cyl(3.98, 0.2, 0.08, 44)
	M._bulbs(k, 3.9, 0.24, 36, 0.08)
	k.pop()
	# Rückwand mit Lichtern
	for i in 9:
		var a := PI * 0.75 + PI * 0.5 * i / 8.0
		k.push(Vector3(sin(a) * 4.0, 0, -1.0 + cos(a) * 4.0), Vector3(0, rad_to_deg(a), 0))
		k.paint([M.PINK, M.SUN, M.MINT][i % 3], 0.5, 0.35).push(Vector3(0, 1.1 + (i % 2) * 0.35, 0)).rbox(Vector3(0.62, 2.0 + (i % 2) * 0.7, 0.14), 0.07, 1).pop()
		k.pop()
	o["disco_base"] = k
	k = MeshKit.new()
	k.lit(0.8).lathe([Vector2(3.65, 0), Vector2(3.55, 0.14), Vector2(1.6, 0.14), Vector2(0, 0.14)], 36, [ICE, Color("a5d8f5")])
	# Pinguin mit Kopfhörern
	k.paint(M.DARK, 0.5).push(Vector3(0, 1.0, 0)).sph(Vector3(0.72, 0.92, 0.62), 20, 13).pop()
	k.push(Vector3(0, 2.05, 0.02)).ball(0.55, 18).pop()
	k.paint(M.WHITE, 0.4).push(Vector3(0, 0.95, 0.2)).sph(Vector3(0.54, 0.75, 0.48), 16, 11).pop()
	k.push(Vector3(0, 2.0, 0.18)).sph(Vector3(0.42, 0.4, 0.4), 14, 10).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.18, 2.15, 0.52), 0.12)
		k.paint(M.DARK, 0.5).push(Vector3(s * 0.85, 1.35, 0), Vector3(0, 0, s * 55)).sph(Vector3(0.14, 0.5, 0.26), 10, 8).pop()
		k.paint(M.ORANGE, 0.5).push(Vector3(s * 0.3, 0.2, 0.4)).sph(Vector3(0.24, 0.08, 0.32), 10, 6).pop()
		k.paint(M.PINK, 0.6).push(Vector3(s * 0.57, 2.08, 0)).sph(Vector3(0.12, 0.22, 0.22), 12, 8).pop()
	k.paint(M.ORANGE, 0.5).push(Vector3(0, 1.95, 0.62)).sph(Vector3(0.16, 0.08, 0.18), 10, 6).pop()
	var hb := []
	for i in 11:
		var a := PI * i / 10.0
		hb.push_back(Vector3(-cos(a) * 0.6, 2.1 + sin(a) * 0.58, 0))
	k.paint(M.PINK, 0.6).tube(hb, 0.06, 7)
	o["disco_plate"] = k
	k = MeshKit.new()
	k.paint(M.WHITE, 0.5).push(Vector3(0, 0.05, 0)).cyl(0.3, 0.22, 0.05, 14).pop()
	for i in 4:
		var a := TAU * i / 4.0
		k.rod(Vector3(0, 0.16, 0), Vector3(sin(a) * 0.85, 0.16, cos(a) * 0.85), 0.08)
	o["disco_cross"] = k
	for ci in 2:
		k = MeshKit.new()
		k.paint([M.MINT, M.CORAL][ci], 0.7).push(Vector3(0, 0.3, 0)).sph(Vector3(0.42, 0.26, 0.5), 16, 9).pop()
		_bench(k, Vector3(0, 0.44, -0.12), 0.55, M.DARK.lightened(0.3))
		o["disco_car%d" % ci] = k


# 10 --- Ballonreise ----------------------------------------------------------------------------------

static func _balloons(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, M.CORAL, M.LEAF)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("a9dc7f"), 0.3).cyl(3.95, 0.16, 0.07, 40)
	k.push(Vector3(0, 0.1, 0)).lathe([Vector2(0.9, 0), Vector2(0.42, 0.5), Vector2(0.36, 6.4), Vector2(0, 6.5)], 16, [M.SKY, M.WHITE]).pop()
	for i in 10:
		var a := i * 2.4
		k.paint([M.PINK, M.SUN, M.WHITE][i % 3], 0.4).push(Vector3(cos(a) * 1.5, 0.22, sin(a) * 1.5)).sph(Vector3(0.16, 0.08, 0.16), 7, 5).pop()
	k.pop()
	o["balloons_base"] = k
	k = MeshKit.new()
	k.paint(M.GOLD, 0.7).cyl(0.6, 0.5, 0.08, 18)
	k.push(Vector3(0, 0.45, 0)).lathe([Vector2(1.1, 0), Vector2(0.5, 0.5), Vector2(0, 0.9)], 18, [M.CORAL, M.CREAM]).pop()
	for i in 6:
		var a := TAU * i / 6.0
		k.paint(M.WHITE, 0.5).tube([Vector3(sin(a) * 0.4, 0.25, cos(a) * 0.4), Vector3(sin(a) * 1.8, 0.6, cos(a) * 1.8), Vector3(sin(a) * 2.75, 0.2, cos(a) * 2.75)], 0.09, 7)
	o["balloons_top"] = k
	for ci in 3:
		k = MeshKit.new()
		k.push(Vector3(0, -1.45, 0)).lathe([Vector2(0.24, 0), Vector2(0.62, 0.42), Vector2(0.86, 0.9), Vector2(0.88, 1.25), Vector2(0.7, 1.7), Vector2(0.36, 1.95), Vector2(0, 2.02)], 22, [[M.RED, M.SKY, M.LILAC][ci], [M.SUN, M.WHITE, M.PINK][ci]]).pop()
		k.paint(M.WOOD, 0.25).push(Vector3(0, -2.95, 0)).lathe([Vector2(0, 0), Vector2(0.55, 0), Vector2(0.66, 0.62), Vector2(0.58, 0.62), Vector2(0.5, 0.1)], 16).pop()
		for i in 4:
			var a := TAU * i / 4.0 + 0.78
			k.paint(M.CREAM).rod(Vector3(cos(a) * 0.6, -2.35, sin(a) * 0.6), Vector3(cos(a) * 0.24, -1.45, sin(a) * 0.24), 0.02, 5)
		o["balloons_car%d" % ci] = k


# 11 --- Bienenflug (Flieger mit eigener Höhensteuerung) ------------------------------------------------

static func _bees(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, M.SUN, M.LEAF)
	k.push(Vector3(0, 0, -1.0))
	k.paint(Color("8ccf63"), 0.3).cyl(3.95, 0.16, 0.07, 40)
	for i in 12:
		var a := TAU * i / 12.0
		k.paint(M.WHITE, 0.4)
		for j in 5:
			var b := TAU * j / 5.0
			k.push(Vector3(sin(a) * 1.7 + cos(b) * 0.14, 0.24, cos(a) * 1.7 + sin(b) * 0.14)).sph(Vector3(0.11, 0.05, 0.11), 6, 4).pop()
		k.paint(M.SUN, 0.4).push(Vector3(sin(a) * 1.7, 0.27, cos(a) * 1.7)).ball(0.08, 6).pop()
	k.pop()
	o["bees_base"] = k
	k = MeshKit.new()
	k.paint(Color("e8a93a"), 0.35)
	for i in 6:
		k.paint(Color("e8a93a") if i % 2 == 0 else Color("f6c254"), 0.35).lit(0.7).push(Vector3(0, 0.35 + i * 0.42, 0)).torus([0.62, 0.78, 0.82, 0.72, 0.5, 0.22][i], 0.3, 22, 9).pop()
	k.paint(M.DARK, 0.3).push(Vector3(0, 0.75, 1.05)).sph(Vector3(0.26, 0.3, 0.08), 12, 8).pop()
	k.paint(M.GOLD, 0.8, 0.5).push(Vector3(0, 3.1, 0)).prism(MeshKit.star(5, 0.4, 0.2), 0.14).pop()
	o["bees_hive"] = k
	k = MeshKit.new()
	k.paint(M.WHITE, 0.5).tube([Vector3(0, 0, 0.5), Vector3(0, 0.05, 1.6), Vector3(0, 0, 2.75)], [0.13, 0.1, 0.09], 8)
	o["bees_arm"] = k
	k = MeshKit.new()
	for i in 5:
		k.paint(Color("ffdc4a") if i % 2 == 0 else M.DARK, 0.5).lit(0.75).push(Vector3(0, 0.02, -0.62 + i * 0.26)).sph(Vector3([0.3, 0.44, 0.48, 0.45, 0.36][i], [0.28, 0.4, 0.44, 0.42, 0.34][i], 0.2), 14, 8).pop()
	k.paint(Color("ffdc4a"), 0.5).lit(0.75).push(Vector3(0, 0.12, 0.78)).ball(0.36, 14).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.15, 0.22, 1.06), 0.11)
		k.paint(Color("dff4ff"), 0.9, 0.2).push(Vector3(s * 0.72, 0.42, -0.05), Vector3(0, s * 20, s * 22)).sph(Vector3(0.48, 0.04, 0.28), 12, 6).pop()
		k.paint(M.DARK, 0.4).rod(Vector3(s * 0.1, 0.42, 0.85), Vector3(s * 0.22, 0.72, 1.0), 0.025, 5)
		k.push(Vector3(s * 0.22, 0.74, 1.0)).ball(0.05, 6).pop()
	M.smile(k, Vector3(0, 0.02, 1.12), 0.1, 0.02, 0.03)
	_bench(k, Vector3(0, 0.42, -0.2), 0.78, M.CORAL)
	o["bees_bee"] = k


# 12 --- Weltraumrad (Enterprise) ---------------------------------------------------------------------------

const SPACE_R := 3.45

static func _space(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 5, M.BLUE, M.SUN)
	_floor(k, 5, 5, Color("3b4488"), 0.14)
	for i in 16:
		var a := i * 2.4
		k.paint(M.SUN if i % 3 else M.WHITE, 0.6, 1.0).push(Vector3(cos(a) * (1.2 + i * 0.2), 0.16, -1.0 + sin(a) * (0.8 + i * 0.1)), Vector3(90, 0, i * 30)).prism(MeshKit.star(5, 0.18, 0.08), 0.03).pop()
	k.paint(M.STONE, 0.5).push(Vector3(0, 0.1, -3.2)).rbox(Vector3(2.2, 0.7, 1.0), 0.15).pop()
	o["space_base"] = k
	k = MeshKit.new()
	k.paint(M.STONE, 0.6).cyl(0.2, 1.0, 0.001, 12, 0.16)
	o["space_arm"] = k
	k = MeshKit.new()
	k.push(Vector3(0, -0.2, 0), Vector3.ZERO).torus(SPACE_R - 0.35, 0.13, 40, 8, [M.LILAC, M.WHITE]).pop()
	for i in 10:
		var a := TAU * i / 10.0
		k.paint(M.WHITE if i % 2 else M.LILAC, 0.5).rod(Vector3(sin(a) * 0.4, -0.2, cos(a) * 0.4), Vector3(sin(a) * (SPACE_R - 0.35), -0.2, cos(a) * (SPACE_R - 0.35)), 0.07)
		k.paint(M.BULB, 0.6, 1.0).push(Vector3(sin(a + 0.31) * (SPACE_R - 0.35), -0.02, cos(a + 0.31) * (SPACE_R - 0.35))).ball(0.1, 7).pop()
	# Planet in der Mitte
	k.paint(M.ORANGE, 0.6, 0.15).push(Vector3(0, 0.1, 0)).ball(0.85, 22).pop()
	k.paint(M.SUN, 0.6, 0.2).push(Vector3(0, 0.1, 0), Vector3(12, 0, 10), Vector3(1, 0.25, 1)).torus(1.25, 0.14, 30, 7).pop()
	o["space_wheel"] = k
	for ci in 2:
		k = MeshKit.new()
		var c: Color = [M.WHITE, M.SKY][ci]
		k.paint(c, 0.7).push(Vector3(0, 0.2, 0)).sph(Vector3(0.5, 0.36, 0.95), 16, 10).pop()
		k.paint(M.RED, 0.6).push(Vector3(0, 0.2, 0.75)).sph(Vector3(0.3, 0.24, 0.42), 12, 8).pop()
		_bench(k, Vector3(0, 0.42, -0.15), 0.86, M.DARK.lightened(0.25))
		for s: float in [-1.0, 1.0]:
			k.paint(M.RED, 0.6).push(Vector3(s * 0.5, 0.2, -0.65), Vector3(0, s * 20, 0)).rbox(Vector3(0.3, 0.07, 0.5), 0.03, 1).pop()
		k.paint(M.ORANGE, 0.5, 0.8).push(Vector3(0, 0.2, -1.05), Vector3(-90, 0, 0)).lathe([Vector2(0.2, 0), Vector2(0, 0.4)], 9).pop()
		o["space_rocket%d" % ci] = k


# 13 --- Purzelpanda (Top Spin) -------------------------------------------------------------------------------

const PANDA_Y := 5.2
const PANDA_L := 4.15

static func _panda(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 4, M.LEAF2, M.CREAM)
	_floor(k, 5, 4, Color("cdeab0"))
	for s: float in [-1.0, 1.0]:
		for z: float in [-1.7, 1.7]:
			k.paint(M.LEAF, 0.4).tube([Vector3(s * 4.55, 0.1, -1.0 + z), Vector3(s * 4.55, PANDA_Y, -1.0)], [0.2, 0.15], 9)
			for i in 4:
				k.paint(M.LEAF2, 0.4).push(Vector3(s * 4.55, lerpf(0.1, PANDA_Y, (i + 1) * 0.2), -1.0 + z * (1.0 - (i + 1) * 0.2))).torus(0.19, 0.045, 12, 6).pop()
		k.paint(M.SUN, 0.6, 0.3).push(Vector3(s * 4.62, PANDA_Y, -1.0), Vector3(0, 90, 0)).prism(MeshKit.star(8, 0.55, 0.38), 0.3).pop()
		for i in 3:
			k.paint(M.LEAF, 0.3).push(Vector3(s * (3.6 - i * 0.3), 0.3 + i * 0.1, -3.4), Vector3(0, 0, s * (15 + i * 12))).sph(Vector3(0.08, 0.6, 0.18), 8, 6).pop()
	o["panda_base"] = k
	k = MeshKit.new()
	k.paint(M.LEAF2, 0.5).tube([Vector3(0, 0, 0), Vector3(0, -PANDA_L, 0)], [0.2, 0.15], 10)
	k.paint(M.SUN, 0.6).push(Vector3(0, -PANDA_L, 0)).ball(0.24, 10).pop()
	k.paint(M.DARK, 0.4).push(Vector3(0, 0.9, 0)).rbox(Vector3(0.35, 1.0, 0.8), 0.12).pop()
	o["panda_arm"] = k
	# Gondel, Drehpunkt in der Mitte
	k = MeshKit.new()
	k.paint(M.WHITE, 0.4).push(Vector3(0, -0.45, 0)).rbox(Vector3(7.6, 0.3, 1.9), 0.12).pop()
	for r in 2:
		_bench(k, Vector3(0, -0.06, 0.5 - r * 0.95), 7.0, [M.LEAF, M.CORAL][r])
		k.paint(M.DARK, 0.4).push(Vector3(0, -0.26, 0.5 - r * 0.95)).rbox(Vector3(7.0, 0.2, 0.36), 0.05, 1).pop()
	k.paint(M.WHITE, 0.4).push(Vector3(0, 0.35, -0.9)).rbox(Vector3(7.6, 1.6, 0.16), 0.07).pop()
	# Pandakopf oben auf der Lehne
	k.push(Vector3(0, 1.55, -0.85))
	k.paint(M.WHITE, 0.4).sph(Vector3(0.95, 0.82, 0.7), 22, 14)
	for s: float in [-1.0, 1.0]:
		k.paint(M.DARK, 0.3).push(Vector3(s * 0.72, 0.68, 0)).ball(0.3, 12).pop()
		k.push(Vector3(s * 0.34, 0.12, 0.55), Vector3(0, 0, s * 25)).sph(Vector3(0.22, 0.29, 0.14), 12, 8).pop()
		M.eye(k, Vector3(s * 0.32, 0.14, 0.66), 0.13)
	k.paint(M.DARK, 0.6).push(Vector3(0, -0.12, 0.7)).sph(Vector3(0.12, 0.08, 0.06), 9, 6).pop()
	M.smile(k, Vector3(0, -0.32, 0.66), 0.17, 0.028, 0.04)
	k.pop()
	o["panda_gondola"] = k


# 14 --- Riesenpropeller (Booster) ---------------------------------------------------------------------------------

const PROP_Y := 5.35
const PROP_L := 4.35

static func _prop(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 3, M.CORAL, M.SKY)
	_floor(k, 5, 3, Color("d7dcf2"))
	for s: float in [-1.0, 1.0]:
		k.paint(M.CORAL, 0.5).tube([Vector3(s * 1.7, 0.1, -2.6), Vector3(0, PROP_Y, -2.3)], [0.24, 0.18], 10)
	k.paint(M.WHITE, 0.5).push(Vector3(0, PROP_Y, -2.5), Vector3(90, 0, 0)).cyl(0.36, 1.0, 0.08, 18).pop()
	k.paint(M.CORAL, 0.4).push(Vector3(0, 0.25, -2.6)).rbox(Vector3(4.2, 0.4, 0.6), 0.12).pop()
	o["prop_base"] = k
	k = MeshKit.new()
	for s: float in [-1.0, 1.0]:
		for i in 6:
			k.paint([M.SKY, M.WHITE][i % 2], 0.5).push(Vector3(0, s * (0.4 + i * 0.72), 0)).rbox(Vector3(0.5 - i * 0.03, 0.73, 0.28), 0.05, 1).pop()
			k.paint(M.BULB, 0.6, 1.1).push(Vector3(0, s * (0.4 + i * 0.72), 0.16)).ball(0.09, 7).pop()
	k.paint(M.SUN, 0.6, 0.3).push(Vector3(0, 0, 0.12)).prism(MeshKit.star(8, 0.85, 0.6), 0.3).pop()
	k.paint(M.CORAL, 0.6).push(Vector3(0, 0, 0.3)).ball(0.34, 14).pop()
	o["prop_arm"] = k
	k = MeshKit.new()
	k.paint(M.SUN, 0.6).lit(0.7).push(Vector3(0, -0.15, 0.1)).sph(Vector3(1.2, 0.5, 0.75), 20, 12).pop()
	k.paint(M.DARK, 0.3).push(Vector3(0, 0.12, 0.12)).rbox(Vector3(2.0, 0.3, 1.0), 0.12).pop()
	_bench(k, Vector3(0, 0.24, -0.05), 1.95, M.CORAL)
	k.paint(M.WHITE, 0.5).rod(Vector3(0, 0, -0.9), Vector3(0, 0, 0), 0.14)
	o["prop_gondola"] = k


# 15 --- Vulkan-Katapult ----------------------------------------------------------------------------------------------

static func _volcano(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 4, M.ORANGE, M.RED)
	_floor(k, 5, 4, Color("c8b29a"))
	k.push(Vector3(0, 0.05, -1.4))
	k.paint(Color("8a5a48"), 0.12).lathe([Vector2(2.35, 0), Vector2(1.85, 0.7), Vector2(1.45, 1.4), Vector2(1.2, 1.75), Vector2(0.95, 1.7), Vector2(0.85, 1.3)], 13)
	k.paint(M.ORANGE, 0.7, 1.2).push(Vector3(0, 1.3, 0)).cyl(0.95, 0.1, 0.02, 16).pop()
	for i in 5:
		var a := i * 1.26 + 0.4
		var d := Vector3(sin(a), 0, cos(a))
		k.paint(M.ORANGE if i % 2 else M.RED, 0.7, 1.1).tube([d * 1.12 + Vector3.UP * 1.72, d * 1.45 + Vector3.UP * 1.42, d * 1.88 + Vector3.UP * 0.75, d * 2.15 + Vector3.UP * 0.35], [0.12, 0.15, 0.13, 0.17], 7)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.STONE, 0.4)
		for i in 9:
			k.paint(M.RED if i % 2 else M.WHITE, 0.4).push(Vector3(s * 4.4, 0.1 + i, -1.4)).cyl(0.16, 1.005, 0.003, 10).pop()
		k.paint(M.GOLD, 0.7, 0.6).push(Vector3(s * 4.4, 9.3, -1.4)).ball(0.3, 12).pop()
	o["volcano_base"] = k
	k = MeshKit.new()
	k.paint(M.SUN, 0.6).torus(1.0, 0.09, 30, 8)
	k.push(Vector3.ZERO, Vector3(90, 0, 0)).torus(1.0, 0.09, 30, 8).pop()
	k.paint(M.RED, 0.5).push(Vector3(0, -0.5, 0)).cyl(0.8, 0.14, 0.05, 20).pop()
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0, s * 0.02), Vector3(0, 0 if s > 0 else 180, 0))
		_bench(k, Vector3(0, -0.22, 0.3), 1.1, M.SKY)
		k.pop()
	o["volcano_ball"] = k
	k = MeshKit.new()
	k.paint(M.CREAM, 0.3).cyl(0.045, 1.0, 0.001, 6)
	o["volcano_rope"] = k


# 16 --- Giraffenturm ------------------------------------------------------------------------------------------------------

const GIR_H := 10.6

static func _giraffe(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 3, 4, M.ORANGE, M.LEAF)
	_floor(k, 3, 4, Color("b7e58d"))
	var c := Color("ffcb52")
	var sp := Color("b8713a")
	k.push(Vector3(0, 0, -1.0))
	for s: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			k.paint(c, 0.35).push(Vector3(s * 1.55, 0.1, z * 1.55)).cyl(0.3, 0.9, 0.08, 12).pop()
			k.paint(sp, 0.35).push(Vector3(s * 1.55, 0.1, z * 1.55)).cyl(0.33, 0.24, 0.06, 12).pop()
	k.pop()
	o["giraffe_base"] = k
	k = MeshKit.new()
	for i in 20:
		k.paint(c, 0.35).lit(0.7).push(Vector3(0, i * GIR_H / 20.0, 0)).cyl(0.55, GIR_H / 20.0 + 0.004, 0.001, 18).pop()
	for i in 26:
		var a := i * 2.4
		k.paint(sp, 0.3).push(Vector3(sin(a) * 0.53, 1.2 + i * 0.355, cos(a) * 0.53), Vector3(0, rad_to_deg(a), i * 25)).sph(Vector3(0.2, 0.24, 0.06), 7, 5).pop()
	o["giraffe_neck"] = k
	k = MeshKit.new()
	# Kopf
	k.push(Vector3(0, 0.35, 0.1))
	k.paint(c, 0.4).sph(Vector3(0.75, 0.7, 0.7), 20, 13)
	k.push(Vector3(0, -0.15, 0.75)).sph(Vector3(0.52, 0.42, 0.6), 18, 11).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.42, 0.3, 0.52), 0.2)
		k.paint(sp, 0.4).push(Vector3(s * 0.28, 0.6, -0.1)).cyl(0.08, 0.5, 0.02, 8).pop()
		k.push(Vector3(s * 0.28, 1.15, -0.1)).ball(0.14, 9).pop()
		k.paint(c, 0.4).push(Vector3(s * 0.85, 0.35, -0.1), Vector3(0, 0, -s * 35)).sph(Vector3(0.38, 0.14, 0.2), 10, 7).pop()
		k.paint(M.DARK, 0.4).push(Vector3(s * 0.18, -0.05, 1.3)).ball(0.05, 6).pop()
	M.smile(k, Vector3(0, -0.32, 1.28), 0.25, 0.03, 0.12)
	k.pop()
	o["giraffe_head"] = k
	k = MeshKit.new()
	k.paint(M.CORAL, 0.5).lathe([Vector2(0.72, 0), Vector2(1.75, 0), Vector2(1.85, 0.08), Vector2(1.75, 0.16), Vector2(0.72, 0.16)], 30)
	k.paint(M.CREAM, 0.4).push(Vector3(0, 0.16, 0)).lathe([Vector2(1.02, 0), Vector2(1.02, 0.9), Vector2(0.85, 0.9)], 26).pop()
	k.paint(M.SKY, 0.4).push(Vector3(0, 0.34, 0)).lathe([Vector2(1.0, 0.08), Vector2(1.5, 0.08), Vector2(1.5, -0.04), Vector2(1.0, -0.04)], 26).pop()
	k.push(Vector3(0, 2.0, 0)).lathe([Vector2(2.0, 0), Vector2(1.2, 0.35), Vector2(0.72, 0.5)], 24, [M.CORAL, M.CREAM]).pop()
	for i in 8:
		var a := TAU * i / 8.0
		k.paint(M.GOLD, 0.7).rod(Vector3(sin(a) * 1.75, 0.1, cos(a) * 1.75), Vector3(sin(a) * 1.75, 2.05, cos(a) * 1.75), 0.035, 6)
	k.paint(M.GOLD, 0.7).push(Vector3(0, 0.75, 0)).torus(1.75, 0.04, 32, 6).pop()
	o["giraffe_ring"] = k


# 17 --- Waschtrommel (Rotor) --------------------------------------------------------------------------------------------------

static func _washer(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 3, 4, M.SKY, M.WHITE)
	_floor(k, 3, 4, Color("d5effb"))
	k.push(Vector3(0, 0, -1.0))
	for s: float in [-1.0, 1.0]:
		k.paint(M.WHITE, 0.6).push(Vector3(s * 2.62, 1.55, 0)).rbox(Vector3(0.3, 3.0, 5.4), 0.12).pop()
		k.push(Vector3(s * 1.75, 1.55, 2.62)).rbox(Vector3(1.9, 3.0, 0.3), 0.12).pop()
	k.push(Vector3(0, 1.55, -2.62)).rbox(Vector3(5.4, 3.0, 0.3), 0.12).pop()
	k.push(Vector3(0, 2.7, 2.62)).rbox(Vector3(5.4, 0.75, 0.32), 0.12).pop()
	# Bedienleiste
	k.paint(Color("c5d3ee"), 0.6).push(Vector3(0, 3.35, 2.5)).rbox(Vector3(5.4, 0.7, 0.5), 0.14).pop()
	k.paint(M.CORAL, 0.6).push(Vector3(1.9, 3.35, 2.78), Vector3(90, 0, 0)).cyl(0.24, 0.14, 0.04, 18).pop()
	for i in 4:
		k.paint([M.LEAF, M.SUN, M.SKY, M.PINK][i], 0.6, 0.7).push(Vector3(-0.2 + i * 0.4, 3.35, 2.78)).ball(0.1, 8).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(-1.75 + s * 0.35, 3.45, 2.78), 0.2)
	M.smile(k, Vector3(-1.75, 3.15, 2.78), 0.22, 0.03, 0.02)
	k.pop()
	o["washer_base"] = k
	k = MeshKit.new()
	k.lathe([Vector2(2.38, 0), Vector2(2.38, 3.2)], 30, [Color("aebfe0"), Color("d3def2")])
	k.lit(0.75).lathe([Vector2(2.3, 3.2), Vector2(2.3, 0)], 30, [Color("bccbe8"), Color("e6edf9")])
	k.paint(M.SKY, 0.6).push(Vector3(0, 3.2, 0)).torus(2.34, 0.11, 36, 8).pop()
	for i in 15:
		var a := TAU * i / 15.0
		k.paint(M.DARK.lightened(0.35), 0.4).push(Vector3(sin(a) * 2.28, 2.5, cos(a) * 2.28)).ball(0.07, 6).pop()
	o["washer_drum"] = k
	k = MeshKit.new()
	k.lit(0.8).lathe([Vector2(2.24, 0), Vector2(2.24, 0.1), Vector2(0, 0.1)], 28, [M.SKY, M.WHITE])
	o["washer_floor"] = k


# 18 --- Rollpizza (Disk'O) --------------------------------------------------------------------------------------------------------

const PIZZA_R := 6.6

static func _pizza(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 7, 4, M.LEAF, M.RED)
	_floor(k, 7, 4, Color("f7e3c0"))
	for z: float in [-0.62, 0.62]:
		var pts := []
		for i in 31:
			var a := lerpf(-1.0, 1.0, i / 30.0)
			pts.push_back(Vector3(sin(a) * PIZZA_R, 0.55 + (1.0 - cos(a)) * PIZZA_R, -1.0 + z))
		k.paint(M.RED, 0.6).tube(pts, 0.13, 9)
	for i in 9:
		var a := lerpf(-0.95, 0.95, i / 8.0)
		var p := Vector3(sin(a) * PIZZA_R, 0.45 + (1.0 - cos(a)) * PIZZA_R, -1.0)
		k.paint(M.WHITE, 0.5).rod(p + Vector3(0, 0, -0.62), p + Vector3(0, 0, 0.62), 0.07)
		if p.y > 0.8:
			for z: float in [-0.62, 0.62]:
				k.paint(M.LEAF2, 0.4).push(Vector3(p.x, 0.05, -1.0 + z)).cyl(0.12, p.y - 0.05, 0.01, 9).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.RED, 0.7).push(Vector3(s * 5.6, 4.0, -1.0)).ball(0.42, 14).pop()
		k.paint(M.LEAF, 0.4).push(Vector3(s * 5.6, 4.42, -1.0)).prism(MeshKit.star(5, 0.32, 0.12), 0.1).pop()
	o["pizza_base"] = k
	# Mega-Umbau: Die Schiene wird zum ganzen Looping
	k = MeshKit.new()
	for z: float in [-0.62, 0.62]:
		var ring := []
		for i in 61:
			var a := lerpf(0.98, TAU - 0.98, i / 60.0)
			ring.push_back(Vector3(sin(a) * PIZZA_R, 0.55 + (1.0 - cos(a)) * PIZZA_R, -1.0 + z))
		k.paint(M.RED, 0.8).tube(ring, 0.15, 8)
	for i in 30:
		var a := lerpf(1.0, TAU - 1.0, i / 29.0)
		var p := Vector3(sin(a) * (PIZZA_R + 0.02), 0.55 + PIZZA_R - cos(a) * (PIZZA_R + 0.02), -1.0)
		k.paint(Color.WHITE, 0.6, 2.0 + i / 30.0).rod(p + Vector3(0, 0, -0.62), p + Vector3(0, 0, 0.62), 0.09)
	for s: float in [-1.0, 1.0]:
		for z: float in [-1.7, 1.7]:
			k.paint(M.WHITE, 0.8).rod(Vector3(s * 6.75, 0.05, -1.0 + z), Vector3(s * 6.7, 0.55 + PIZZA_R, -1.0 + signf(z) * 0.75), 0.13, 9)
	o["pizza_loop"] = k
	k = MeshKit.new()
	k.paint(M.STONE, 0.5).push(Vector3(0, -0.35, 0)).cyl(0.55, 0.35, 0.08, 18).pop()
	k.paint(Color("dd9f50"), 0.35).lathe([Vector2(0, 0), Vector2(1.7, 0), Vector2(1.95, 0.12), Vector2(1.95, 0.26), Vector2(1.75, 0.34), Vector2(1.55, 0.24)], 32)
	k.paint(Color("ffd45e"), 0.5).push(Vector3(0, 0.14, 0)).cyl(1.6, 0.12, 0.03, 30).pop()
	for i in 8:
		var a := i * 2.4
		k.paint([M.RED, M.LEAF2, M.WHITE][i % 3], 0.5).push(Vector3(cos(a) * (0.3 + (i % 3) * 0.24), 0.25, sin(a) * (0.3 + (i % 3) * 0.24))).cyl(0.17, 0.06, 0.02, 12).pop()
	for i in 12:
		var a := TAU * i / 12.0
		k.paint([M.CORAL, M.SKY, M.LEAF][i % 3], 0.5).push(Vector3(sin(a) * 1.42, 0.5, cos(a) * 1.42), Vector3(0, rad_to_deg(a), 0)).rbox(Vector3(0.42, 0.24, 0.56), 0.07).pop()
		k.push(Vector3(sin(a) * 1.2, 0.8, cos(a) * 1.2), Vector3(0, rad_to_deg(a), 0)).rbox(Vector3(0.42, 0.55, 0.1), 0.04, 1).pop()
	o["pizza_disc"] = k


# 19 --- Verrückter Bus ------------------------------------------------------------------------------------------------------------------

const BUS_R := 1.75
const BUS_Y := 3.0

static func _bus(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 5, 3, M.SUN, M.BLUE)
	_floor(k, 5, 3, Color("8a90a8"))
	for i in 5:
		k.paint(M.WHITE, 0.3).push(Vector3(-3.6 + i * 1.8, 0.11, -1.0)).rbox(Vector3(0.9, 0.03, 0.16), 0.01, 1).pop()
	for x: float in [-2.2, 2.2]:
		k.paint(M.CORAL, 0.5).push(Vector3(x, 0.1, -2.55)).cyl(0.26, BUS_Y - 0.1, 0.05, 14).pop()
		k.paint(M.SUN, 0.6).push(Vector3(x, BUS_Y, -2.55)).ball(0.34, 14).pop()
	for x: float in [-4.5, 4.5]:
		k.paint(M.DARK, 0.4).push(Vector3(x, 0.1, 0.4)).cyl(0.08, 1.9, 0.02, 8).pop()
		k.push(Vector3(x, 2.25, 0.4)).rbox(Vector3(0.34, 0.85, 0.24), 0.08).pop()
		for i in 3:
			k.paint([M.RED, M.SUN, M.LEAF][i], 0.6, 1.0).push(Vector3(x, 2.5 - i * 0.25, 0.53)).ball(0.1, 8).pop()
	o["bus_base"] = k
	k = MeshKit.new()
	k.paint(M.WHITE, 0.5).tube([Vector3.ZERO, Vector3(0, BUS_R, 0)], [0.17, 0.13], 9)
	k.paint(M.SUN, 0.6).push(Vector3(0, BUS_R, 0)).ball(0.2, 10).pop()
	o["bus_arm"] = k
	# Bus, Drehpunkte hinten auf Höhe 0
	k = MeshKit.new()
	var c := Color("ffc93c")
	k.paint(c, 0.6).lit(0.75).push(Vector3(0, -0.35, 0)).rbox(Vector3(6.0, 0.75, 1.9), 0.18, 3).pop()
	k.paint(M.WHITE, 0.5).push(Vector3(0, 1.75, 0)).rbox(Vector3(6.0, 0.18, 1.95), 0.08).pop()
	for x: float in [-2.85, -1.4, 0.0, 1.4, 2.75]:
		for z: float in [-0.88, 0.88]:
			k.paint(c, 0.6).push(Vector3(x, -0.05, z)).cyl(0.07, 1.8, 0.01, 8).pop()
	for i in 4:
		k.push(Vector3(-2.0 + i * 1.25, 0.1, 0), Vector3(0, 90, 0))
		_bench(k, Vector3(0, 0, 0), 1.5, [M.CORAL, M.SKY, M.LEAF, M.PINK][i])
		k.pop()
	for x: float in [-1.9, 1.9]:
		for z: float in [-0.95, 0.95]:
			k.paint(M.DARK, 0.4).push(Vector3(x, -0.72, z), Vector3(90, 0, 0)).push(Vector3(0, -0.09, 0)).cyl(0.36, 0.18, 0.06, 18).pop().pop()
			k.paint(M.STONE, 0.6).push(Vector3(x, -0.72, z + signf(z) * 0.09)).sph(Vector3(0.17, 0.17, 0.05), 10, 6).pop()
	# Gesicht vorne (+X)
	k.paint(c, 0.6).push(Vector3(3.0, -0.15, 0)).sph(Vector3(0.32, 0.45, 0.85), 14, 9).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(3.2, 0.12, s * 0.42), 0.24, Vector3(1, 0, s * 0.1))
	var m := []
	for i in 9:
		var t := i / 8.0 * 2.0 - 1.0
		m.push_back(Vector3(3.33 - t * t * 0.1, -0.3 + t * t * 0.14, t * 0.42))
	k.paint(M.DARK, 0.5).tube(m, 0.04, 6)
	o["bus_body"] = k


# 20 --- Lachhaus (Laufgeschäft) ----------------------------------------------------------------------------------------------------------------

## Weg der Gäste durchs Haus. Gibt [Ort, Haltung, Blickrichtung] zurück.
static func fun_walk(t: float) -> Array:
	if t < 6.0:
		var u := t / 6.0
		return [Vector3(lerpf(-5.8, 5.2, u), 0.45 + absf(sin(u * 22.0)) * 0.16, 0.9), 1, PI * 0.5]
	t -= 6.0
	if t < 1.8:
		var u := t / 1.8
		return [Vector3(5.6, lerpf(0.45, 2.55, u), lerpf(0.9, -0.1, u)), 1, PI]
	t -= 1.8
	if t < 6.0:
		var u := t / 6.0
		return [Vector3(lerpf(5.4, -5.2, u), 2.55 + (absf(sin(u * 9.0)) * 0.3 if u > 0.55 else 0.0), -0.1), 1, -PI * 0.5]
	t -= 6.0
	if t < 1.8:
		var u := t / 1.8
		return [Vector3(-5.6, lerpf(2.55, 4.65, u), lerpf(-0.1, -1.1, u)), 1, PI]
	t -= 1.8
	if t < 4.4:
		var u := t / 4.4
		return [Vector3(lerpf(-5.4, 3.4, u), 4.65, -1.1), 4 if u > 0.4 and u < 0.65 else 1, PI * 0.5]
	t -= 4.4
	var u2 := minf(1.0, t / 1.6)
	return [Vector3(lerpf(3.4, 5.9, minf(1.0, u2 * 1.4)), lerpf(4.65, 0.2, u2 * u2), lerpf(-1.1, 2.4, u2)), 2 if u2 < 1.0 else 0, 0.5]


const FUN_TIME := 21.6

static func _funhouse(o: Dictionary) -> void:
	var k := MeshKit.new()
	M.queue(k, 7, 4, M.PINK, M.SUN)
	_floor(k, 7, 4, Color("ffe1ef"))
	# Hauswand hinten und drei Etagen
	for i in 14:
		k.paint([Color("ffd9ea"), Color("d9c8ff")][i % 2], 0.3).push(Vector3(-6.05 + i * 0.93, 3.3, -2.6)).rbox(Vector3(0.95, 6.5, 0.2), 0.04, 1).pop()
	for i in 3:
		var y: float = [0.32, 2.42, 4.52][i]
		var z: float = [0.9, -0.1, -1.1][i]
		var c: Color = [M.SKY, M.SUN, M.MINT][i]
		k.paint(c, 0.35).push(Vector3(0, y, z)).rbox(Vector3(12.6, 0.2, 1.1), 0.07).pop()
		if i > 0:
			for x: float in [-5.9, -2.0, 2.0, 5.9]:
				k.paint(M.WHITE, 0.4).push(Vector3(x, 0.1, z)).cyl(0.09, y - 0.1, 0.01, 8).pop()
		k.paint(c.darkened(0.15), 0.4).rod(Vector3(-6.2, y + 0.75, z + 0.52), Vector3(6.2, y + 0.75, z + 0.52), 0.045)
		for j in 9:
			k.rod(Vector3(-6.2 + j * 1.55, y, z + 0.52), Vector3(-6.2 + j * 1.55, y + 0.75, z + 0.52), 0.035, 6)
	# Wackelplatten unten
	for j in 9:
		k.paint([M.CORAL, M.WHITE][j % 2], 0.4).push(Vector3(-4.6 + j * 1.1, 0.46, 0.9), Vector3(0, 0, 8 if j % 2 else -8)).rbox(Vector3(0.95, 0.1, 0.95), 0.04, 1).pop()
	# Drehtonne in der Mitte
	k.push(Vector3(1.6, 3.35, -0.1), Vector3(0, 0, 90)).push(Vector3(0, -1.1, 0))
	k.lathe([Vector2(0.98, 0), Vector2(0.98, 2.2)], 24, [M.RED, M.WHITE, M.SUN])
	k.lathe([Vector2(0.92, 2.2), Vector2(0.92, 0)], 24, [M.SUN, M.WHITE, M.RED])
	k.pop().pop()
	# Zerrspiegel und Hüpfbälle
	for j in 3:
		k.paint(M.GOLD, 0.7).push(Vector3(-1.4 - j * 1.35, 3.5, -0.52)).rbox(Vector3(0.95, 1.6, 0.08), 0.2).pop()
		k.paint(Color("d8f3ff"), 1.0, 0.25).push(Vector3(-1.4 - j * 1.35, 3.5, -0.47)).sph(Vector3([0.25, 0.4, 0.3][j], 0.68, 0.04), 12, 8).pop()
	for j in 5:
		k.paint([M.RED, M.SKY, M.SUN, M.LEAF, M.PINK][j], 0.6).push(Vector3(-1.3 + j * 0.55, 4.8, -1.35 - (j % 2) * 0.2)).ball(0.24, 10).pop()
	# Treppen
	for j in 7:
		k.paint(M.CORAL, 0.4).push(Vector3(5.7, 0.5 + j * 0.3, 0.75 - j * 0.14)).rbox(Vector3(1.0, 0.1, 0.34), 0.03, 1).pop()
		k.paint(M.LILAC, 0.4).push(Vector3(-5.7, 2.6 + j * 0.3, -0.25 - j * 0.14)).rbox(Vector3(1.0, 0.1, 0.34), 0.03, 1).pop()
	# Rutsche nach draußen
	var sl := []
	for j in 12:
		var u := j / 11.0
		sl.push_back(Vector3(lerpf(3.4, 5.9, minf(1.0, u * 1.4)), lerpf(4.65, 0.2, u * u) - 0.05, lerpf(-1.1, 2.4, u)))
	k.paint(M.SKY, 0.8).tube(sl, 0.3, 10)
	# Lachgesicht oben
	k.push(Vector3(-0.6, 7.2, -2.3))
	k.paint(M.SUN, 0.5, 0.15).sph(Vector3(1.5, 1.4, 0.7), 26, 16)
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.5, 0.35, 0.6), 0.3)
		k.paint(M.CORAL, 0.4).push(Vector3(s * 0.95, -0.15, 0.5)).sph(Vector3(0.24, 0.18, 0.08), 10, 6).pop()
		k.paint([M.LILAC, M.PINK][int(s > 0)], 0.3).push(Vector3(s * 1.35, 0.8, -0.1)).ball(0.55, 12).pop()
	k.paint(M.RED, 0.7).push(Vector3(0, 0.02, 0.75)).ball(0.26, 14).pop()
	k.paint(M.DARK, 0.3).push(Vector3(0, -0.55, 0.52)).sph(Vector3(0.68, 0.34, 0.14), 16, 9).pop()
	k.paint(M.WHITE, 0.5).push(Vector3(0, -0.4, 0.6)).rbox(Vector3(0.85, 0.16, 0.1), 0.05, 1).pop()
	k.pop()
	for i in 13:
		k.paint([M.BULB, Color("ffb3d4"), Color("b5ecff")][i % 3], 0.6, 1.1).push(Vector3(-6.0 + i, 6.6, -2.45)).ball(0.11, 8).pop()
	o["fun_base"] = k
