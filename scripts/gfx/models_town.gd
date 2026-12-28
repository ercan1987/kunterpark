class_name ModelsTown
extends RefCounted
## Neue Wegmöbel, das Pausenhaus und alles vor dem Tor: Bus, Parkplatz, Hafen, Wasserflugzeuge, Bahnhof, Straße.
## Bauten vor dem Tor schauen mit -Z zum Park und mit +Z zur Straße oder zum Meer. Ein Bauplatz ist 8,4 x 7 m groß.

const M := preload("res://scripts/gfx/models.gd")
const PANE := Color("a9e6ff")
const WARM := Color("ffe39a")
const TAR := Color("8c91a8")
const PAVE := Color("f4e2c4")


static func add(o: Dictionary) -> void:
	_gull(o)
	_street(o)
	_crew(o)
	_road(o)
	_bus(o)
	_cars(o)
	_harbor(o)
	_hangar(o)
	_station(o)


static func _box(k: MeshKit, p: Vector3, s: Vector3, r := 0.08, seg := 2) -> void:
	k.push(p).rbox(s, r, seg).pop()


static func _pole(k: MeshKit, p: Vector3, r: float, h: float) -> void:
	k.push(p).cyl(r, h, minf(0.03, r * 0.4), 10).pop()


# --- Für die Wege ------------------------------------------------------------------------------

static func _street(o: Dictionary) -> void:
	# Liegestuhl
	var k := MeshKit.new()
	for i in 6:
		k.paint(M.WHITE if i % 2 else M.CORAL, 0.2).push(Vector3(-0.35 + i * 0.14, 0.42, 0.16), Vector3(-6, 0, 0)).rbox(Vector3(0.14, 0.06, 0.95), 0.02, 1).pop()
		k.push(Vector3(-0.35 + i * 0.14, 0.72, -0.44), Vector3(-56, 0, 0)).rbox(Vector3(0.14, 0.06, 0.8), 0.02, 1).pop()
	k.paint(M.WOOD, 0.3)
	for s: float in [-1.0, 1.0]:
		k.rod(Vector3(s * 0.45, 0.0, 0.55), Vector3(s * 0.45, 1.05, -0.68), 0.045, 7)
		k.rod(Vector3(s * 0.45, 0.0, -0.55), Vector3(s * 0.45, 0.5, 0.62), 0.045, 7)
	k.paint(M.SUN, 0.3).push(Vector3(0, 0.98, -0.56), Vector3(-56, 0, 0)).rbox(Vector3(0.6, 0.12, 0.26), 0.06, 3).pop()
	o["deco_lounger"] = k
	# Schaukelbank unter einem Dach
	k = MeshKit.new()
	for s: float in [-1.0, 1.0]:
		k.paint(M.TEAL, 0.5).rod(Vector3(s * 0.85, 0, 0.45), Vector3(s * 0.8, 1.75, 0), 0.05, 8)
		k.rod(Vector3(s * 0.85, 0, -0.45), Vector3(s * 0.8, 1.75, 0), 0.05, 8)
		k.paint(M.CREAM, 0.4).rod(Vector3(s * 0.62, 1.72, 0.0), Vector3(s * 0.62, 0.55, 0.05), 0.022, 6)
	for i in 7:
		k.paint(M.WHITE if i % 2 else M.PINK, 0.25).push(Vector3(-0.81 + i * 0.27, 1.86 - absf(i - 3) * 0.03, 0), Vector3(0, 0, (3 - i) * 3)).rbox(Vector3(0.28, 0.09, 1.15), 0.04, 2).pop()
	k.paint(M.PINK, 0.3)
	_box(k, Vector3(0, 0.5, 0.06), Vector3(1.3, 0.13, 0.5), 0.06)
	k.push(Vector3(0, 0.8, -0.22), Vector3(-10, 0, 0)).rbox(Vector3(1.3, 0.5, 0.12), 0.06, 2).pop()
	o["deco_swingseat"] = k
	# Trinkbrunnen mit Froschkopf
	k = MeshKit.new()
	k.paint(M.STONE, 0.3).cyl(0.36, 0.12, 0.04, 16)
	k.paint(M.SKY, 0.5).push(Vector3(0, 0.1, 0)).lathe([Vector2(0.2, 0), Vector2(0.15, 0.3), Vector2(0.18, 0.55), Vector2(0.44, 0.72), Vector2(0.44, 0.8), Vector2(0.36, 0.8), Vector2(0.3, 0.72), Vector2(0, 0.7)], 20).pop()
	k.paint(Color("9be4ff"), 1.0, 0.15).push(Vector3(0, 0.85, 0)).cyl(0.35, 0.03, 0.01, 18).pop()
	k.paint(M.LEAF, 0.5).push(Vector3(0, 1.0, -0.26)).sph(Vector3(0.24, 0.17, 0.2), 14, 9).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.LEAF, 0.5).push(Vector3(s * 0.13, 1.14, -0.22)).ball(0.09, 9).pop()
		M.eye(k, Vector3(s * 0.13, 1.16, -0.17), 0.06)
	k.paint(Color("c8f3ff"), 1.0, 0.3).tube([Vector3(0, 0.98, -0.08), Vector3(0, 1.08, 0.05), Vector3(0, 0.88, 0.2)], 0.025, 6)
	o["deco_drinkwell"] = k
	# Blumenkübel
	k = MeshKit.new()
	k.paint(M.CORAL, 0.4).lathe([Vector2(0.3, 0), Vector2(0.42, 0.42), Vector2(0.46, 0.44), Vector2(0.46, 0.54), Vector2(0.38, 0.54), Vector2(0, 0.48)], 18)
	for i in 9:
		var a := i * 2.4
		var r := 0.11 * sqrt(float(i))
		var h := 0.86 - r * 0.6
		k.paint(M.LEAF, 0.2).push(Vector3(cos(a) * r, h - 0.22, sin(a) * r)).ball(0.13, 8).pop()
		k.paint([M.PINK, M.SUN, M.WHITE, M.LILAC][i % 4], 0.4).push(Vector3(cos(a) * r * 1.2, h, sin(a) * r * 1.2)).sph(Vector3(0.11, 0.07, 0.11), 9, 6).pop()
	o["deco_planter"] = k
	# Wegweiser
	k = MeshKit.new()
	k.paint(M.WOOD, 0.3)
	_pole(k, Vector3.ZERO, 0.08, 2.05)
	for e: Array in [[1.75, 20.0, M.CORAL, 1.0], [1.42, -35.0, M.SKY, -1.0], [1.09, 70.0, M.LEAF, 1.0]]:
		k.push(Vector3(0, e[0], 0), Vector3(0, e[1], 0))
		k.paint(e[2], 0.4).push(Vector3(0.36 * e[3], 0, 0.06)).prism(PackedVector2Array([Vector2(-0.5, -0.13), Vector2(0.36, -0.13), Vector2(0.55, 0), Vector2(0.36, 0.13), Vector2(-0.5, 0.13)] if e[3] > 0.0 else [Vector2(0.5, -0.13), Vector2(0.5, 0.13), Vector2(-0.36, 0.13), Vector2(-0.55, 0), Vector2(-0.36, -0.13)]), 0.07).pop()
		k.pop()
	k.paint(M.SUN, 0.5).push(Vector3(0, 2.12, 0)).ball(0.12, 10).pop()
	o["deco_signpost"] = k


# --- Pausenhaus und Parkwächter ------------------------------------------------------------------

static func _crew(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(Color("a7d86a"), 0.15).lit(0.9)
	_box(k, Vector3(0, 0.05, 0), Vector3(5.9, 0.1, 5.9), 0.05)
	k.paint(PAVE, 0.2).lit(0.9)
	_box(k, Vector3(0, 0.09, 1.9), Vector3(5.4, 0.08, 1.9), 0.04)
	# Häuschen
	k.paint(M.CREAM, 0.25)
	_box(k, Vector3(0, 1.3, -1.2), Vector3(4.6, 2.5, 2.9), 0.16, 3)
	k.paint(M.TEAL, 0.35)
	_box(k, Vector3(0, 0.35, -1.2), Vector3(4.7, 0.5, 3.0), 0.1)
	for s: float in [-1.0, 1.0]:
		for i in 5:
			k.paint(M.TEAL if i % 2 else M.MINT, 0.4).push(Vector3(-2.08 + i * 1.04, 3.05, -1.2 + s * 0.92), Vector3(s * 34, 0, 0)).rbox(Vector3(1.05, 0.16, 2.3), 0.07, 2).pop()
	k.paint(M.CORAL, 0.4).push(Vector3(2.65, 3.66, -1.2), Vector3(0, 0, 90)).cyl(0.14, 5.3, 0.05, 10).pop()
	k.paint(M.WOOD, 0.3)
	_box(k, Vector3(0, 0.95, 0.3), Vector3(0.95, 1.7, 0.12), 0.06)
	k.paint(M.GOLD, 0.8).push(Vector3(0.32, 0.95, 0.4)).ball(0.06, 8).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.WHITE, 0.4)
		_box(k, Vector3(s * 1.45, 1.45, 0.27), Vector3(1.0, 1.0, 0.1), 0.05)
		k.paint(WARM, 0.9, 0.9)
		_box(k, Vector3(s * 1.45, 1.45, 0.32), Vector3(0.82, 0.82, 0.06), 0.03)
		k.paint(M.WHITE, 0.4)
		_box(k, Vector3(s * 1.45, 1.45, 0.36), Vector3(0.06, 0.82, 0.04), 0.02, 1)
	# Riesentasse auf dem Dach
	k.push(Vector3(1.35, 3.35, -0.2), Vector3(0, 0, -6), Vector3.ONE * 1.25)
	k.paint(M.CORAL, 0.6).lathe([Vector2(0.24, 0), Vector2(0.4, 0.15), Vector2(0.44, 0.62), Vector2(0.38, 0.62), Vector2(0.34, 0.5), Vector2(0, 0.48)], 18)
	k.paint(Color("8a5a3a"), 0.8).push(Vector3(0, 0.54, 0)).cyl(0.36, 0.03, 0.01, 16).pop()
	k.paint(M.CORAL, 0.6).push(Vector3(0.48, 0.34, 0), Vector3(90, 0, 0)).torus(0.17, 0.05, 14, 7).pop()
	k.paint(M.WHITE, 0.2, 0.2).tube([Vector3(-0.1, 0.72, 0), Vector3(0.0, 0.95, 0), Vector3(-0.12, 1.15, 0), Vector3(0.0, 1.4, 0)], [0.05, 0.06, 0.05, 0.02], 7)
	k.pop()
	# Tisch, Hocker, Hängematte
	k.paint(M.SUN, 0.4).push(Vector3(-1.5, 0.12, 1.7)).cyl(0.07, 0.7, 0.02, 8).pop()
	k.push(Vector3(-1.5, 0.8, 1.7)).cyl(0.6, 0.09, 0.03, 18).pop()
	for i in 3:
		k.paint([M.CORAL, M.SKY, M.LILAC][i], 0.4).push(Vector3(-1.5 + cos(i * 2.1 + 0.6) * 0.95, 0.12, 1.7 + sin(i * 2.1 + 0.6) * 0.8)).cyl(0.24, 0.42, 0.06, 12).pop()
	k.paint(M.WHITE, 0.6).push(Vector3(-1.35, 0.9, 1.6)).cyl(0.09, 0.16, 0.02, 10).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(M.WOOD, 0.3)
		_pole(k, Vector3(1.6 + s * 1.05, 0.1, 1.9), 0.07, 1.3)
	for i in 7:
		var t := i / 6.0 * 2.0 - 1.0
		k.paint(M.LILAC if i % 2 else M.PINK, 0.2).push(Vector3(1.6 + t * 0.86, 0.62 + t * t * 0.5, 1.9), Vector3(0, 0, t * 48)).rbox(Vector3(0.32, 0.05, 0.62), 0.02, 1).pop()
	o["crew"] = k
	# Winki, der Parkwächter
	k = MeshKit.new()
	M._body(k)
	ModelsFolk.under(k, Color("c98a4a"))
	k.part = Vector2(5, 6)
	k.paint(M.BLUE, 0.4).push(Vector3(0, 0.9, 0)).lathe([Vector2(0.27, 0), Vector2(0.27, 0.08), Vector2(0.34, 0.2), Vector2(0.3, 0.26), Vector2(0, 0.28)], 18).pop()
	k.paint(M.DARK, 0.6).push(Vector3(0, 0.92, 0.23), Vector3(14, 0, 0)).sph(Vector3(0.18, 0.025, 0.13), 12, 6).pop()
	k.paint(M.GOLD, 0.8).push(Vector3(0, 1.06, 0.3)).prism(MeshKit.star(5, 0.07, 0.035), 0.03).pop()
	k.part = Vector2(4, 6)
	k.paint(M.WHITE, 0.4).rod(Vector3(0.3, 0.33, 0.05), Vector3(0.3, 0.42, 0.5), 0.022, 6)
	k.paint(M.RED, 0.5).push(Vector3(0.3, 0.44, 0.6), Vector3(12, 0, 0)).cyl(0.15, 0.03, 0.01, 16).pop()
	k.part = Vector2(0, 6)
	for s: float in [-1.0, 1.0]:
		k.paint(M.SUN, 0.5, 0.3).push(Vector3(s * 0.09, 0.46, 0.125), Vector3(-8, 0, 0)).rbox(Vector3(0.05, 0.3, 0.03), 0.01, 1).pop()
	o["staff_guard"] = k


# --- Straße ------------------------------------------------------------------------------------

## Stücke von 4 m Länge, längs X
static func _road(o: Dictionary) -> void:
	for l in [2, 3]:
		var hw: float = [0.0, 0.0, 2.6, 3.5][l]
		var k := MeshKit.new()
		k.paint(TAR, 0.1).lit(0.85)
		_box(k, Vector3(0, 0.02, 0), Vector3(4.02, 0.22, hw * 2.0), 0.03, 1)
		if l == 2:
			k.paint(M.CREAM, 0.3).lit(0.9)
			_box(k, Vector3(0, 0.135, 0.09), Vector3(4.02, 0.02, 0.08), 0.005, 1)
			_box(k, Vector3(0, 0.135, -0.09), Vector3(4.02, 0.02, 0.08), 0.005, 1)
		else:
			k.paint(M.LEAF, 0.2)
			_box(k, Vector3(0, 0.22, 0), Vector3(4.02, 0.26, 0.7), 0.06, 1)
			for i in 2:
				k.paint([M.PINK, M.SUN][i], 0.3).push(Vector3(-1.0 + i * 2.0, 0.45, 0)).sph(Vector3(0.36, 0.22, 0.26), 9, 6).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(M.CREAM, 0.3).lit(0.9)
			_box(k, Vector3(0, 0.135, s * hw * 0.55), Vector3(1.7, 0.02, 0.12), 0.005, 1)
			k.paint(M.SKY if l == 2 else M.BLUE, 0.4)
			_box(k, Vector3(0, 0.34, s * (hw - 0.12)), Vector3(4.02, 0.42, 0.2), 0.05, 1)
			k.paint(M.WHITE, 0.4)
			_box(k, Vector3(0, 0.6, s * (hw - 0.12)), Vector3(4.02, 0.1, 0.24), 0.04, 1)
		o["out_road%d" % l] = k
	var h := MeshKit.new()
	# Tunnel am Festland: hier kommen die Autos aus dem Berg
	for e: Array in [[Vector3(20, -2, 0), Vector3(18, 15, 17)], [Vector3(22, -2, -24), Vector3(19, 11, 18)], [Vector3(21, -2, 25), Vector3(20, 12.5, 19)], [Vector3(38, -2, 4), Vector3(22, 19, 24)], [Vector3(30, -2, -46), Vector3(18, 8, 16)], [Vector3(30, -2, 48), Vector3(20, 9, 18)]]:
		h.paint(M.LEAF.lerp(M.LEAF2, float(e[1].x) * 0.03 - 0.4), 0.1).push(e[0]).sph(e[1], 26, 14).pop()
	h.paint(Color("f1dfb4"), 0.1).push(Vector3(20, -2.4, 0)).cyl(23.0, 2.6, 0.8, 40).pop()
	h.push(Vector3(27, -2.4, -34)).cyl(21.0, 2.5, 0.8, 32).pop()
	h.push(Vector3(27, -2.4, 36)).cyl(22.0, 2.5, 0.8, 32).pop()
	h.paint(M.STONE, 0.2)
	_box(h, Vector3(3.0, 3.0, 0), Vector3(6.0, 7.4, 12.0), 0.5, 3)
	h.paint(Color("2a2438"), 0.0)
	_box(h, Vector3(1.0, 2.2, 0), Vector3(2.4, 4.6, 8.4), 0.6, 3)
	h.paint(M.CORAL, 0.3)
	_box(h, Vector3(-0.1, 5.4, 0), Vector3(0.5, 0.9, 9.6), 0.2, 2)
	for s: float in [-1.0, 1.0]:
		h.paint(M.CREAM, 0.3)
		_box(h, Vector3(-0.1, 2.4, s * 4.6), Vector3(0.6, 5.4, 0.9), 0.2, 2)
		h.paint(M.BULB, 0.6, 1.2).push(Vector3(-0.3, 4.6, s * 3.4)).ball(0.22, 8).pop()
	for i in 16:
		var ta := i * 2.4
		var tp := Vector3(20 + cos(ta) * (5 + i * 0.9), 0, sin(ta) * (8 + i * 2.2))
		h.paint(M.LEAF2, 0.1).push(tp + Vector3(0, 10.0 - absf(tp.z) * 0.13, 0)).sph(Vector3(2.0, 2.6, 2.0), 10, 7).pop()
	o["out_tunnel"] = h
	h = MeshKit.new()
	h.paint(M.STONE, 0.3)
	_box(h, Vector3(0, 0.12, 0), Vector3(2.2, 0.24, 2.2), 0.08, 2)
	h.paint(M.CREAM, 0.35)
	_box(h, Vector3(0, 0.6, 0), Vector3(1.5, 0.9, 1.5), 0.12, 3)
	h.paint(M.GOLD, 0.8)
	_box(h, Vector3(0, 0.62, 0.77), Vector3(0.9, 0.36, 0.05), 0.02, 1)
	h.paint(M.STONE, 0.3)
	_box(h, Vector3(0, 1.07, 0), Vector3(1.75, 0.14, 1.75), 0.05, 2)
	o["out_plinth"] = h
	h = MeshKit.new()
	h.paint(M.CREAM, 0.3)
	_box(h, Vector3(0, 0.16, 0), Vector3(11.6, 0.32, 1.7), 0.12, 2)
	for i in 14:
		for s: float in [-1.0, 1.0]:
			h.paint([M.PINK, M.SUN, M.CORAL][(i + (1 if s > 0 else 0)) % 3], 0.3).push(Vector3(-5.4 + i * 0.83, 0.38, s * 0.62)).sph(Vector3(0.22, 0.17, 0.18), 9, 6).pop()
			h.paint(M.LEAF, 0.2).push(Vector3(-5.0 + i * 0.77, 0.33, s * 0.6)).sph(Vector3(0.3, 0.13, 0.18), 8, 5).pop()
	o["out_podium"] = h
	# Laterne und blaues Schild für die Autobahn
	var k := MeshKit.new()
	k.paint(M.WHITE, 0.5)
	_pole(k, Vector3(0, 0, 0), 0.1, 5.4)
	for s: float in [-1.0, 1.0]:
		k.paint(M.WHITE, 0.5).tube([Vector3(0, 5.2, 0), Vector3(0, 5.7, s * 0.7), Vector3(0, 5.6, s * 1.6)], 0.07, 7)
		k.paint(M.BULB, 0.7, 1.4).push(Vector3(0, 5.5, s * 1.6)).sph(Vector3(0.22, 0.12, 0.4), 12, 7).pop()
	o["out_roadlamp"] = k
	k = MeshKit.new()
	k.paint(M.WHITE, 0.5)
	for s: float in [-1.0, 1.0]:
		_pole(k, Vector3(0, 0, s * 1.5), 0.09, 4.4)
	k.paint(M.BLUE, 0.4)
	_box(k, Vector3(-0.1, 3.7, 0), Vector3(0.12, 1.7, 4.0), 0.08)
	k.paint(M.WHITE, 0.5, 0.2)
	_box(k, Vector3(-0.17, 3.7, 0), Vector3(0.03, 1.55, 3.85), 0.03, 1)
	k.paint(M.BLUE, 0.4)
	_box(k, Vector3(-0.19, 3.7, 0), Vector3(0.03, 1.43, 3.73), 0.03, 1)
	# kleines Riesenrad als Zeichen
	k.paint(M.WHITE, 0.5, 0.3).push(Vector3(-0.23, 3.72, -0.9), Vector3(0, 0, 90)).torus(0.46, 0.05, 20, 6).pop()
	for i in 4:
		var a := i * PI / 4.0
		k.rod(Vector3(-0.23, 3.72 + sin(a) * 0.45, -0.9 + cos(a) * 0.45), Vector3(-0.23, 3.72 - sin(a) * 0.45, -0.9 - cos(a) * 0.45), 0.025, 5)
	k.push(Vector3(-0.23, 3.72, 0.75), Vector3(0, -90, 0)).prism(PackedVector2Array([Vector2(-0.7, -0.14), Vector2(0.15, -0.14), Vector2(0.15, -0.42), Vector2(0.75, 0), Vector2(0.15, 0.42), Vector2(0.15, 0.14), Vector2(-0.7, 0.14)]), 0.04).pop()
	o["out_roadsign"] = k


# --- Bus ---------------------------------------------------------------------------------------

static func _base(k: MeshKit, c: Color) -> void:
	k.paint(c, 0.15).lit(0.9)
	_box(k, Vector3(0, 0.04, 0), Vector3(8.4, 0.12, 7.0), 0.05, 1)
	k.paint(M.WHITE, 0.2).lit(0.9)
	for s: float in [-1.0, 1.0]:
		_box(k, Vector3(s * 4.12, 0.1, 0), Vector3(0.16, 0.16, 7.0), 0.04, 1)


static func _shelter(k: MeshKit, p: Vector3, w: float, c: Color) -> void:
	k.push(p)
	k.paint(PANE, 0.9, 0.12)
	_box(k, Vector3(0, 1.15, -0.55), Vector3(w - 0.2, 1.7, 0.08), 0.03, 1)
	k.paint(c, 0.5).push(Vector3(0, 2.3, 0), Vector3(7, 0, 0)).rbox(Vector3(w + 0.3, 0.18, 1.8), 0.08, 2).pop()
	k.paint(M.WHITE, 0.5)
	for s: float in [-1.0, 1.0]:
		_pole(k, Vector3(s * w * 0.48, 0, 0.55), 0.06, 2.2)
		_pole(k, Vector3(s * w * 0.48, 0, -0.55), 0.06, 2.3)
	k.paint(M.WOOD, 0.3)
	_box(k, Vector3(0, 0.45, -0.2), Vector3(w - 0.7, 0.1, 0.46), 0.04)
	k.paint(M.WHITE, 0.4)
	for s: float in [-1.0, 1.0]:
		_box(k, Vector3(s * (w * 0.5 - 0.7), 0.22, -0.2), Vector3(0.1, 0.4, 0.36), 0.03, 1)
	k.pop()


static func _buspole(k: MeshKit, p: Vector3) -> void:
	k.push(p)
	k.paint(M.SUN, 0.5)
	_pole(k, Vector3.ZERO, 0.06, 2.6)
	k.paint(M.LEAF2, 0.5, 0.3).push(Vector3(0, 2.8, 0), Vector3(90, 0, 0)).cyl(0.4, 0.08, 0.02, 20).pop()
	k.paint(M.SUN, 0.5, 0.5).push(Vector3(0, 2.8, 0.09)).prism(MeshKit.star(5, 0.26, 0.12), 0.05).pop()
	k.pop()


static func _bus(o: Dictionary) -> void:
	var k := MeshKit.new()
	_base(k, PAVE)
	_shelter(k, Vector3(0, 0.1, 1.2), 3.4, M.CORAL)
	_buspole(k, Vector3(2.7, 0.1, 2.4))
	M._tuft(k, Vector3(-3.2, 0.5, -1.6), 0.55, M.LEAF, 12)
	o["out_bus1"] = k
	k = MeshKit.new()
	_base(k, PAVE)
	for s: float in [-1.0, 1.0]:
		_shelter(k, Vector3(s * 2.05, 0.1, 1.2), 3.3, M.CORAL if s < 0 else M.SUN)
	_buspole(k, Vector3(0, 0.1, 2.6))
	k.paint(M.CORAL, 0.4)
	_pole(k, Vector3(0, 0, -1.6), 0.14, 3.4)
	k.paint(M.WHITE, 0.6, 0.4).push(Vector3(0, 3.75, -1.6), Vector3(90, 0, 0)).cyl(0.6, 0.3, 0.06, 24).pop()
	k.paint(M.DARK, 0.4).rod(Vector3(0, 3.75, -1.92), Vector3(0, 4.12, -1.92), 0.04, 5)
	k.rod(Vector3(0, 3.75, -1.92), Vector3(-0.26, 3.66, -1.92), 0.04, 5)
	o["out_bus2"] = k
	k = MeshKit.new()
	_base(k, PAVE)
	k.paint(M.WHITE, 0.3)
	_box(k, Vector3(0, 1.4, -1.1), Vector3(7.4, 2.6, 2.6), 0.22, 3)
	for i in 5:
		k.paint(PANE, 0.9, 0.5)
		_box(k, Vector3(-2.8 + i * 1.4, 1.35, 0.22), Vector3(1.1, 1.7, 0.08), 0.05, 1)
		_box(k, Vector3(-2.8 + i * 1.4, 1.35, -2.42), Vector3(1.1, 1.7, 0.08), 0.05, 1)
	for i in 9:
		k.paint(M.CORAL if i % 2 else M.CREAM, 0.45).push(Vector3(-3.6 + i * 0.9, 3.0 + 0.5 * sin(PI * (i + 0.5) / 9.0), 0.1), Vector3(0, 0, -cos(PI * (i + 0.5) / 9.0) * -12)).rbox(Vector3(0.94, 0.2, 5.6), 0.08, 2).pop()
	k.paint(M.WHITE, 0.5)
	for x: float in [-3.4, 0.0, 3.4]:
		_pole(k, Vector3(x, 0, 2.6), 0.1, 3.0)
	k.paint(M.SUN, 0.4)
	_box(k, Vector3(0, 4.05, 1.4), Vector3(3.4, 0.9, 0.3), 0.14, 3)
	_buspole(k, Vector3(3.8, 0.1, 3.0))
	for x: float in [-1.7, 1.7]:
		k.paint(M.WOOD, 0.3)
		_box(k, Vector3(x, 0.5, 1.6), Vector3(2.2, 0.12, 0.5), 0.05)
	o["out_bus3"] = k


# --- Autos und Parkhaus --------------------------------------------------------------------------

static func _cars(o: Dictionary) -> void:
	# Auto mit Gesicht, fährt in Richtung +Z. Die Farbe kommt über den Farbton des Materials.
	for v in 3:
		var k := MeshKit.new()
		var c: Color = [M.CORAL, M.SKY, M.SUN][v]
		k.paint(c, 0.7)
		_box(k, Vector3(0, 0.42, 0), Vector3(1.02, 0.42, 2.0), 0.18, 2)
		_box(k, Vector3(0, 0.78, -0.12 if v < 2 else -0.24), Vector3(0.9, 0.5, 1.05 if v < 2 else 1.4), 0.18, 2)
		k.paint(PANE, 1.0, 0.25)
		_box(k, Vector3(0, 0.79, -0.12 if v < 2 else -0.24), Vector3(0.94, 0.3, 0.78 if v < 2 else 1.1), 0.05, 1)
		k.push(Vector3(0, 0.79, 0.37 if v < 2 else 0.42), Vector3(-14, 0, 0)).rbox(Vector3(0.7, 0.3, 0.1), 0.03, 1).pop()
		for z: float in [-0.6, 0.62]:
			for s: float in [-1.0, 1.0]:
				k.paint(M.DARK, 0.3).push(Vector3(s * 0.44, 0.22, z), Vector3(0, 0, 90)).cyl(0.22, 0.14, 0.03, 8).pop()
				k.paint(M.WHITE, 0.5).push(Vector3(s * 0.52, 0.22, z), Vector3(0, 0, 90)).cyl(0.1, 0.05, 0.01, 6).pop()
		for s: float in [-1.0, 1.0]:
			k.paint(M.WHITE, 0.8).push(Vector3(s * 0.28, 0.54, 0.96)).ball(0.13, 8).pop()
			k.paint(M.DARK, 0.9).push(Vector3(s * 0.28, 0.54, 1.04)).ball(0.08, 6).pop()
		if v == 1:
			k.paint(M.WOOD, 0.3)
			_box(k, Vector3(0, 1.1, -0.15), Vector3(0.6, 0.18, 0.8), 0.06)
			k.paint(M.CORAL, 0.3)
			_box(k, Vector3(0.1, 1.24, -0.2), Vector3(0.36, 0.16, 0.4), 0.05)
		o["out_car%d" % v] = k
	for l in 3:
		var k := MeshKit.new()
		_base(k, TAR)
		for i in 5:
			for s: float in [-1.0, 1.0]:
				k.paint(M.WHITE, 0.3).lit(0.9)
				_box(k, Vector3(s * 2.75, 0.115, -2.7 + (i + 0.5) * 1.35 - 0.0), Vector3(2.3, 0.02, 0.08), 0.005, 1)
		var top := l * 2.3
		for f in l:
			var y := 2.3 * (f + 1)
			k.paint(M.CREAM, 0.25)
			_box(k, Vector3(0, y, 0), Vector3(8.4, 0.24, 7.0), 0.06, 1)
			for s: float in [-1.0, 1.0]:
				for e: Array in [[Vector3(s * 4.1, y + 0.36, 0), Vector3(0.16, 0.55, 7.0)], [Vector3(0, y + 0.36, s * 3.4), Vector3(8.4, 0.55, 0.16)]]:
					k.paint([M.SKY, M.CORAL][f], 0.4)
					_box(k, e[0], e[1], 0.05, 1)
				for z: float in [-3.2, 0.0, 3.2]:
					k.paint(M.WHITE, 0.4)
					_pole(k, Vector3(s * 3.95, y - 2.25, z), 0.16, 2.2)
			# Rampe hinten in der Mitte
			k.paint(TAR, 0.15).push(Vector3(0, y - 1.12, 0.6), Vector3(22, 0, 0)).rbox(Vector3(1.9, 0.14, 5.6), 0.03, 1).pop()
		if l > 0:
			for f in range(1, l + 1):
				for i in 5:
					for s: float in [-1.0, 1.0]:
						k.paint(M.WHITE, 0.3).lit(0.9)
						_box(k, Vector3(s * 2.75, 2.3 * f + 0.13, -2.7 + (i + 0.5) * 1.35), Vector3(2.3, 0.02, 0.08), 0.005, 1)
		# großes P
		var py := top + (2.2 if l > 0 else 2.6)
		k.push(Vector3(-3.5, py, -3.25))
		k.paint(M.WHITE, 0.5)
		_pole(k, Vector3(0, -py if l == 0 else -1.9, 0), 0.08, py if l == 0 else 1.9)
		k.paint(M.BLUE, 0.4, 0.15)
		_box(k, Vector3.ZERO, Vector3(1.2, 1.2, 0.18), 0.16, 3)
		k.paint(M.WHITE, 0.5, 0.5)
		for z: float in [-0.12, 0.12]:
			var f2 := signf(z)
			_box(k, Vector3(-0.2 * f2, 0, z), Vector3(0.16, 0.8, 0.05), 0.02, 1)
			k.push(Vector3(0.04 * f2, 0.18, z), Vector3(90, 0, 0)).torus(0.2, 0.08, 16, 6).pop()
		k.pop()
		o["out_park%d" % (l + 1)] = k
	# Wärterhäuschen mit Schranke (der Balken ist ein eigenes Teil)
	var k := MeshKit.new()
	k.paint(M.CORAL, 0.35)
	_box(k, Vector3(1.75, 0.6, 0), Vector3(1.0, 1.1, 1.0), 0.1, 2)
	k.paint(PANE, 0.9, 0.3)
	_box(k, Vector3(1.75, 1.5, 0), Vector3(0.9, 0.8, 0.9), 0.06, 1)
	k.paint(M.WHITE, 0.4)
	for a: float in [-1.0, 1.0]:
		for b: float in [-1.0, 1.0]:
			_pole(k, Vector3(1.75 + a * 0.44, 1.05, b * 0.44), 0.05, 0.95)
	k.paint(M.SUN, 0.45).push(Vector3(1.75, 1.95, 0)).lathe([Vector2(0.85, 0), Vector2(0.8, 0.1), Vector2(0.2, 0.5), Vector2(0, 0.55)], 4).pop()
	k.paint(M.STONE, 0.4)
	_box(k, Vector3(1.05, 0.45, 0), Vector3(0.24, 0.85, 0.26), 0.06)
	o["out_gate"] = k
	k = MeshKit.new()
	for i in 7:
		k.paint(M.RED if i % 2 == 0 else M.WHITE, 0.4)
		_box(k, Vector3(-0.2 - i * 0.36, 0, 0), Vector3(0.36, 0.12, 0.1), 0.02, 1)
	k.paint(M.STONE, 0.4)
	_box(k, Vector3(0.25, 0, 0), Vector3(0.4, 0.24, 0.2), 0.05)
	o["out_gatebar"] = k
	# leerer Bauplatz: Rahmen mit Pfählen
	k = MeshKit.new()
	for s: float in [-1.0, 1.0]:
		k.paint(M.WHITE, 0.4, 0.4)
		_box(k, Vector3(0, 0.08, s * 3.4), Vector3(8.2, 0.08, 0.2), 0.03, 1)
		_box(k, Vector3(s * 4.0, 0.08, 0), Vector3(0.2, 0.08, 6.8), 0.03, 1)
		for z: float in [-3.4, 3.4]:
			k.paint(M.SUN, 0.5)
			_pole(k, Vector3(s * 4.0, 0, z), 0.12, 0.9)
			k.paint(M.CORAL, 0.5, 0.4).push(Vector3(s * 4.0, 1.0, z)).ball(0.18, 10).pop()
	o["out_plot"] = k


# --- Hafen --------------------------------------------------------------------------------------

static func _jetty(k: MeshKit, x: float, z0: float, z1: float, w: float) -> void:
	var n := int((z1 - z0) / 0.5)
	for i in n:
		k.paint(M.WOOD.lerp(M.CREAM, 0.15 + (i * 5 % 4) * 0.08), 0.15).push(Vector3(x, 0.24, z0 + (i + 0.5) * 0.5)).rbox(Vector3(w, 0.14, 0.44), 0.05, 1).pop()
	for i in int((z1 - z0) / 3.6) + 1:
		for s: float in [-1.0, 1.0]:
			k.paint(M.WOOD2, 0.15).push(Vector3(x + s * w * 0.48, -2.6, z0 + 0.4 + i * 3.5)).cyl(0.17, 3.7, 0.05, 9).pop()
			k.paint(M.WHITE, 0.3).push(Vector3(x + s * w * 0.48, 0.92, z0 + 0.4 + i * 3.5)).torus(0.17, 0.05, 10, 6).pop()


static func _sail(k: MeshKit, c: Color) -> void:
	var pts := PackedVector2Array([Vector2(-0.75, -1.9), Vector2(0.75, -1.9), Vector2(0.85, 0.4), Vector2(0.5, 1.6), Vector2(0, 2.3), Vector2(-0.5, 1.6), Vector2(-0.85, 0.4)])
	k.paint(c, 0.5).push(Vector3(0, 0.3, 0), Vector3(90, 0, 0)).prism(pts, 0.7).pop()
	k.paint(M.WHITE, 0.5).push(Vector3(0, 0.68, 0), Vector3(90, 0, 0), Vector3(1.06, 1.04, 1)).prism(pts, 0.12).pop()
	k.paint(M.WOOD, 0.3)
	_pole(k, Vector3(0, 0.6, 0.2), 0.06, 4.0)
	k.paint(M.WHITE, 0.25).push(Vector3(0, 0, 0.1), Vector3(0, -90, 0)).prism(PackedVector2Array([Vector2(-1.75, 1.05), Vector2(-0.02, 1.05), Vector2(-0.02, 4.3)]), 0.05).pop()
	k.paint(c, 0.25).push(Vector3(0, 0, 0.3), Vector3(0, -90, 0)).prism(PackedVector2Array([Vector2(0.05, 1.2), Vector2(1.45, 1.05), Vector2(0.05, 3.9)]), 0.05).pop()
	for s: float in [-1.0, 1.0]:
		M.eye(k, Vector3(s * 0.42, 0.42, 1.72), 0.17, Vector3(s * 0.5, 0.05, 0.8))


static func _harbor(o: Dictionary) -> void:
	var k := MeshKit.new()
	_sail(k, M.CORAL)
	o["out_sail"] = k
	# Stufe 1: Bootssteg mit Hütte
	k = MeshKit.new()
	_base(k, Color("f6dfae"))
	k.paint(M.SKY, 0.3)
	for i in 6:
		k.paint(M.SKY if i % 2 else M.WHITE, 0.25)
		_box(k, Vector3(-2.9 + i * 0.44, 1.15, -0.8), Vector3(0.45, 2.1, 2.4), 0.04, 1)
	k.paint(M.CORAL, 0.4).push(Vector3(-1.8, 2.5, -0.8), Vector3(0, 0, 0)).rbox(Vector3(3.1, 0.2, 3.0), 0.08, 2).pop()
	k.paint(M.WHITE, 0.5).push(Vector3(-1.8, 1.4, 0.46), Vector3(90, 0, 0)).torus(0.4, 0.11, 18, 8, [M.RED, M.WHITE, M.WHITE, M.RED, M.RED, M.WHITE, M.WHITE, M.RED, M.RED, M.WHITE, M.WHITE, M.RED, M.RED, M.WHITE, M.WHITE, M.RED, M.RED, M.WHITE]).pop()
	_jetty(k, 1.4, 2.6, 25.0, 2.4)
	o["out_harbor1"] = k
	# Stufe 2: Hafen mit Leuchtturm
	k = MeshKit.new()
	_base(k, Color("f6dfae"))
	k.push(Vector3(-2.7, 0, 1.6))
	k.paint(M.STONE, 0.2).cyl(1.25, 0.5, 0.1, 20)
	for i in 5:
		var r := 0.95 - i * 0.09
		k.paint(M.RED if i % 2 == 0 else M.WHITE, 0.4).push(Vector3(0, 0.45 + i * 1.05, 0)).cyl(r, 1.06, 0.02, 20, r - 0.09).pop()
	k.paint(M.WHITE, 0.4).push(Vector3(0, 5.7, 0)).cyl(0.78, 0.16, 0.05, 20).pop()
	k.paint(WARM, 0.9, 1.6).push(Vector3(0, 5.85, 0)).cyl(0.36, 0.7, 0.05, 14).pop()
	k.paint(M.RED, 0.4).push(Vector3(0, 6.55, 0)).lathe([Vector2(0.6, 0), Vector2(0.5, 0.12), Vector2(0, 0.62)], 18).pop()
	k.pop()
	k.paint(M.CREAM, 0.3)
	_box(k, Vector3(1.6, 1.25, -1.2), Vector3(4.2, 2.3, 2.6), 0.14, 3)
	k.paint(M.BLUE, 0.4)
	_box(k, Vector3(1.6, 2.6, -1.2), Vector3(4.7, 0.3, 3.1), 0.12, 2)
	for i in 3:
		k.paint(PANE, 0.9, 0.5).push(Vector3(0.4 + i * 1.2, 1.4, 0.12)).sph(Vector3(0.36, 0.36, 0.06), 14, 7).pop()
		k.paint(M.GOLD, 0.7).push(Vector3(0.4 + i * 1.2, 1.4, 0.13), Vector3(90, 0, 0)).torus(0.38, 0.05, 18, 6).pop()
	_jetty(k, 1.4, 2.6, 25.0, 3.2)
	o["out_harbor2"] = k
	# Stufe 3: Kreuzfahrthafen
	k = MeshKit.new()
	_base(k, Color("f6dfae"))
	for i in 3:
		k.paint([M.WHITE, M.CREAM, M.WHITE][i], 0.35)
		_box(k, Vector3(-0.3 + i * 0.3, 1.2 + i * 1.7, -0.9), Vector3(7.4 - i * 1.5, 1.6, 3.8 - i * 0.6), 0.2, 3)
		k.paint(M.BLUE, 0.4)
		_box(k, Vector3(-0.3 + i * 0.3, 2.05 + i * 1.7, -0.9), Vector3(7.8 - i * 1.5, 0.18, 4.2 - i * 0.6), 0.07, 2)
		for j in 5 - i:
			k.paint(PANE, 0.9, 0.7).push(Vector3(-2.9 + i * 1.0 + j * 1.3, 1.25 + i * 1.7, 1.02 - i * 0.3)).sph(Vector3(0.4, 0.34, 0.05), 14, 7).pop()
	for x: float in [-1.4, 0.9]:
		k.paint(M.RED, 0.5).push(Vector3(x, 5.4, -1.0), Vector3(6, 0, 0)).cyl(0.42, 1.5, 0.05, 16).pop()
		k.paint(M.WHITE, 0.5).push(Vector3(x, 6.3, -0.9), Vector3(6, 0, 0)).cyl(0.44, 0.3, 0.02, 16).pop()
	k.paint(M.GOLD, 0.8).push(Vector3(3.3, 0.1, 2.0), Vector3(0, 20, 0))
	k.push(Vector3(0, 1.9, 0), Vector3(90, 0, 0)).torus(0.24, 0.08, 14, 7).pop()
	k.rod(Vector3(0, 0.4, 0), Vector3(0, 1.7, 0), 0.1, 8)
	k.tube([Vector3(-0.8, 0.85, 0), Vector3(-0.5, 0.4, 0), Vector3(0, 0.25, 0), Vector3(0.5, 0.4, 0), Vector3(0.8, 0.85, 0)], [0.04, 0.1, 0.12, 0.1, 0.04], 8)
	k.pop()
	_jetty(k, 1.4, 2.6, 25.0, 4.2)
	o["out_harbor3"] = k


# --- Wasserflugzeuge --------------------------------------------------------------------------------

static func _halfpipe(k: MeshKit, x: float, z: float, r: float, len_: float, c1: Color, c2: Color) -> void:
	var n := 11
	for i in n:
		var a := PI * (i + 0.5) / n
		k.paint(c1 if i % 2 else c2, 0.4).push(Vector3(x - cos(a) * r, 0.1 + sin(a) * r * 1.05, z), Vector3(0, 0, 90 - rad_to_deg(a))).rbox(Vector3(PI * r / n + 0.08, 0.16, len_), 0.06, 1).pop()
	k.paint(M.CREAM, 0.3).push(Vector3(x, 0.1, z - len_ * 0.5 + 0.12)).prism(_arc(r), 0.14).pop()
	k.paint(M.DARK.lerp(M.BLUE, 0.3), 0.1).push(Vector3(x, 0.1, z + len_ * 0.5 - 1.1)).prism(_arc(r * 0.94), 0.05).pop()
	k.paint(M.WHITE, 0.45).push(Vector3(x, 0.1, z + len_ * 0.5), Vector3(0, 0, 0)).tube(_arcline(r), 0.13, 8).pop()


static func _arc(r: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 17:
		p.push_back(Vector2(cos(PI * i / 16.0) * r, sin(PI * i / 16.0) * r * 1.05))
	return p


static func _arcline(r: float) -> Array:
	var p := []
	for i in 17:
		p.push_back(Vector3(cos(PI * i / 16.0) * r, sin(PI * i / 16.0) * r * 1.05, 0))
	return p


static func _ramp(k: MeshKit, x: float, w: float) -> void:
	# folgt dem Strand bis unter die Wasserlinie
	var sh := Island.shape(0)
	for i in 17:
		var z := 3.4 + i
		var y0 := Island.height(0.0, 50.0 + z, 0, sh)
		var y1 := Island.height(0.0, 51.0 + z, 0, sh)
		k.paint(M.STONE.lerp(M.CREAM, 0.5), 0.15).lit(0.9).push(Vector3(x, (y0 + y1) * 0.5 - 0.03, z + 0.5), Vector3(rad_to_deg(atan2(y0 - y1, 1.0)), 0, 0)).rbox(Vector3(w, 0.24, 1.06), 0.04, 1).pop()
		if i % 3 == 1:
			k.paint(M.SUN, 0.3).lit(0.9).push(Vector3(x, (y0 + y1) * 0.5 + 0.095, z + 0.5), Vector3(rad_to_deg(atan2(y0 - y1, 1.0)), 0, 0)).rbox(Vector3(0.24, 0.03, 0.9), 0.01, 1).pop()

static func _hangar(o: Dictionary) -> void:
	var k := MeshKit.new()
	_base(k, Color("e4e6f2"))
	_halfpipe(k, 0, 0, 3.0, 5.6, M.LEAF, M.MINT)
	_ramp(k, 0, 3.4)
	k.paint(M.WHITE, 0.5)
	_pole(k, Vector3(3.8, 0, 2.8), 0.06, 4.2)
	k.paint(M.ORANGE, 0.3).push(Vector3(3.8, 4.0, 3.1), Vector3(100, 0, 0)).lathe([Vector2(0.28, 0), Vector2(0.24, 0.4), Vector2(0.17, 0.9), Vector2(0.1, 1.3)], 12, [M.ORANGE, M.WHITE]).pop()
	o["out_hangar1"] = k
	k = MeshKit.new()
	_base(k, Color("e4e6f2"))
	for s: float in [-1.0, 1.0]:
		_halfpipe(k, s * 2.05, 0, 2.0, 5.8, M.SUN if s > 0 else M.SKY, M.CREAM)
	_ramp(k, 0, 5.4)
	k.paint(M.CORAL, 0.4)
	_box(k, Vector3(0, 3.0, 2.6), Vector3(3.0, 0.8, 0.24), 0.14, 3)
	k.paint(M.WHITE, 0.5, 0.4).push(Vector3(0, 3.0, 2.76), Vector3(0, 0, 0)).prism(PackedVector2Array([Vector2(-1.0, 0.0), Vector2(-0.2, 0.1), Vector2(0.0, 0.3), Vector2(0.2, 0.1), Vector2(1.0, 0.0), Vector2(0.2, -0.08), Vector2(0.0, -0.22), Vector2(-0.2, -0.08)]), 0.05).pop()
	o["out_hangar2"] = k
	k = MeshKit.new()
	_base(k, Color("e4e6f2"))
	_halfpipe(k, 1.3, 0.2, 2.75, 6.0, M.CORAL, M.CREAM)
	_ramp(k, 1.0, 5.4)
	# Turm
	k.push(Vector3(-2.9, 0.05, -1.6))
	k.paint(M.WHITE, 0.35).lathe([Vector2(0.95, 0), Vector2(0.75, 0.5), Vector2(0.62, 4.6), Vector2(1.15, 5.4)], 20)
	for i in 3:
		k.paint(M.CORAL, 0.4).push(Vector3(0, 1.2 + i * 1.2, 0)).cyl(0.74 - i * 0.03, 0.4, 0.03, 20).pop()
	k.paint(PANE, 0.95, 0.7).push(Vector3(0, 5.4, 0)).cyl(1.15, 1.0, 0.05, 12, 1.35).pop()
	k.paint(M.CORAL, 0.4).push(Vector3(0, 6.4, 0)).lathe([Vector2(1.6, 0), Vector2(1.5, 0.2), Vector2(0.4, 0.55), Vector2(0, 0.6)], 20).pop()
	k.paint(M.RED, 0.6, 1.2).push(Vector3(0, 7.8, 0)).ball(0.13, 9).pop()
	k.paint(M.WHITE, 0.5)
	_pole(k, Vector3(0, 6.9, 0), 0.04, 0.9)
	k.pop()
	k.paint(M.WHITE, 0.3)
	_box(k, Vector3(-2.7, 1.0, 1.5), Vector3(2.4, 1.8, 2.8), 0.16, 3)
	k.paint(PANE, 0.9, 0.6)
	_box(k, Vector3(-2.7, 1.15, 2.92), Vector3(1.9, 1.0, 0.08), 0.04, 1)
	_box(k, Vector3(-3.92, 1.15, 1.5), Vector3(0.08, 1.0, 2.2), 0.04, 1)
	o["out_hangar3"] = k
	# Wasserflugzeug mit Gesicht, fliegt in Richtung +Z, Propeller ist ein eigenes Teil
	k = MeshKit.new()
	k.paint(M.CORAL, 0.6).push(Vector3(0, 1.45, 0), Vector3(90, 0, 0)).lathe([Vector2(0, -2.7), Vector2(0.2, -2.6), Vector2(0.45, -1.6), Vector2(0.8, -0.2), Vector2(0.88, 0.8), Vector2(0.75, 1.6), Vector2(0.4, 2.0), Vector2(0, 2.05)], 18).pop()
	k.paint(PANE, 1.0, 0.4).push(Vector3(0, 2.05, 0.45)).sph(Vector3(0.56, 0.5, 0.8), 16, 10).pop()
	k.paint(M.WHITE, 0.5)
	_box(k, Vector3(0, 2.55, 0.25), Vector3(6.4, 0.16, 1.25), 0.07, 2)
	k.paint(M.CORAL, 0.5)
	for s: float in [-1.0, 1.0]:
		_box(k, Vector3(s * 2.85, 2.56, 0.25), Vector3(0.6, 0.2, 1.3), 0.08, 2)
		k.paint(M.WHITE, 0.4).rod(Vector3(s * 0.7, 1.4, 0.3), Vector3(s * 2.1, 2.5, 0.25), 0.05, 6)
		k.paint(M.CORAL, 0.5)
	_box(k, Vector3(0, 2.05, -2.35), Vector3(0.14, 1.1, 0.75), 0.06, 2)
	k.paint(M.WHITE, 0.5)
	_box(k, Vector3(0, 1.65, -2.3), Vector3(2.2, 0.12, 0.65), 0.05, 2)
	for s: float in [-1.0, 1.0]:
		k.paint(M.SUN, 0.5).push(Vector3(s * 0.85, 0.22, 0.2)).sph(Vector3(0.26, 0.24, 1.6), 12, 9).pop()
		k.paint(M.WHITE, 0.4).rod(Vector3(s * 0.8, 0.35, 0.7), Vector3(s * 0.45, 1.1, 0.6), 0.045, 6)
		k.rod(Vector3(s * 0.8, 0.35, -0.5), Vector3(s * 0.4, 1.1, -0.4), 0.045, 6)
		M.eye(k, Vector3(s * 0.42, 1.82, 1.62), 0.27, Vector3(s * 0.2, 0.05, 1))
	M.smile(k, Vector3(0, 1.2, 1.72), 0.26, 0.035, 0.1)
	k.paint(M.SUN, 0.6).push(Vector3(0, 1.45, 2.1)).ball(0.16, 10).pop()
	o["out_plane"] = k
	k = MeshKit.new()
	for i in 3:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 120))
		k.paint(M.WOOD, 0.4).push(Vector3(0, 0.5, 0), Vector3(0, 24, 0)).rbox(Vector3(0.2, 1.0, 0.05), 0.02, 1).pop()
		k.pop()
	o["out_prop"] = k


# --- Bahnhof -----------------------------------------------------------------------------------------

static func _station(o: Dictionary) -> void:
	for l in 3:
		var k := MeshKit.new()
		_base(k, PAVE)
		# Bahnsteig längs Z, die Schiene liegt links davon
		k.paint(M.CREAM, 0.25).lit(0.85)
		_box(k, Vector3(0.9, 0.62, 0.3), Vector3(2.2, 1.2, 6.2), 0.1)
		k.paint(M.SUN, 0.4)
		_box(k, Vector3(-0.1, 1.23, 0.3), Vector3(0.16, 0.06, 6.2), 0.02, 1)
		k.paint(M.WOOD, 0.2).lit(0.85).push(Vector3(0.9, 0.6, -3.4 + 0.1), Vector3(-34, 0, 0)).rbox(Vector3(1.9, 0.14, 2.1), 0.04, 1).pop()
		var c: Color = [M.SKY, M.CORAL, M.LILAC][l]
		if l < 2:
			for z: float in [-2.0, 0.4, 2.8]:
				k.paint(M.CORAL if l == 0 else M.WHITE, 0.5)
				_pole(k, Vector3(1.7, 1.2, z), 0.1, 2.7)
			k.paint(c, 0.4).push(Vector3(0.7, 4.0, 0.4), Vector3(0, 0, 6)).rbox(Vector3(3.2, 0.2, 6.8), 0.09, 2).pop()
			k.paint(M.WHITE, 0.4).push(Vector3(0.7, 4.14, 0.4), Vector3(0, 0, 6)).rbox(Vector3(2.4, 0.14, 6.0), 0.06, 2).pop()
			if l == 1:
				k.paint(M.CREAM, 0.3)
				_box(k, Vector3(3.0, 1.5, 0.5), Vector3(1.9, 2.9, 4.6), 0.16, 3)
				k.paint(M.CORAL, 0.4)
				_box(k, Vector3(3.0, 3.05, 0.5), Vector3(2.2, 0.24, 5.0), 0.1, 2)
				for i in 3:
					k.paint(WARM, 0.9, 0.8)
					_box(k, Vector3(3.97, 1.6, -0.9 + i * 1.4), Vector3(0.06, 1.1, 0.8), 0.04, 1)
		else:
			# Glashalle über Gleis und Bahnsteig
			for i in 6:
				var z := -2.8 + i * 1.25
				var pts := []
				for j in 13:
					var a := PI * j / 12.0
					pts.push_back(Vector3(cos(a) * 3.9, 0.1 + sin(a) * 5.2, z))
				k.paint(M.WHITE, 0.5).tube(pts, 0.11, 7)
			for j in 12:
				var a := PI * (j + 0.5) / 12.0
				if j % 2 == 0 or j in [5, 6]:
					k.paint(c if j % 4 == 0 else PANE, 0.8, 0.1).push(Vector3(cos(a) * 3.9, 0.1 + sin(a) * 5.2, 0.33), Vector3(0, 0, rad_to_deg(atan2(cos(a) * 5.2, -sin(a) * 3.9)))).rbox(Vector3(1.05, 0.07, 6.3), 0.03, 1).pop()
			k.paint(M.WHITE, 0.6, 0.5).push(Vector3(0, 6.0, -2.9), Vector3(90, 0, 0)).cyl(0.75, 0.24, 0.05, 24).pop()
			k.paint(M.GOLD, 0.7).push(Vector3(0, 6.0, -2.95), Vector3(90, 0, 0)).torus(0.76, 0.1, 24, 7).pop()
			k.paint(M.DARK, 0.4).rod(Vector3(0, 6.0, -3.1), Vector3(0, 6.48, -3.1), 0.05, 5)
			k.rod(Vector3(0, 6.0, -3.1), Vector3(-0.32, 5.85, -3.1), 0.05, 5)
		if l < 2:
			k.paint(M.WHITE, 0.6, 0.5).push(Vector3(1.62, 3.3, -2.0), Vector3(90, 0, 0)).cyl(0.42, 0.12, 0.03, 22).pop()
		k.paint(M.WOOD, 0.3)
		_box(k, Vector3(1.5, 1.6, 0.4), Vector3(0.5, 0.1, 1.8), 0.04)
		o["out_station%d" % (l + 1)] = k


static func _gull(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(M.WHITE, 0.4).push(Vector3(0, 0.36, 0), Vector3(-14, 0, 0)).sph(Vector3(0.24, 0.22, 0.38), 16, 10).pop()
	k.push(Vector3(0, 0.66, 0.24)).ball(0.18, 14).pop()
	for s: float in [-1.0, 1.0]:
		k.paint(Color("aebccb"), 0.3).push(Vector3(s * 0.23, 0.4, -0.08), Vector3(-16, s * 8, 0)).sph(Vector3(0.06, 0.16, 0.38), 12, 8).pop()
		k.paint(M.DARK, 0.3).push(Vector3(s * 0.2, 0.33, -0.46), Vector3(-16, 0, 0)).sph(Vector3(0.04, 0.06, 0.12), 8, 6).pop()
		M.eye(k, Vector3(s * 0.09, 0.72, 0.37), 0.055)
		k.paint(M.ORANGE, 0.3).push(Vector3(s * 0.09, 0.0, 0.05)).cyl(0.025, 0.2, 0.005, 6).pop()
		k.push(Vector3(s * 0.09, 0.02, 0.11)).sph(Vector3(0.07, 0.02, 0.1), 8, 4).pop()
	k.paint(M.SUN, 0.5).push(Vector3(0, 0.63, 0.44), Vector3(90, 0, 0)).cyl(0.065, 0.2, 0.01, 10, 0.02).pop()
	# stibitzte Pommes
	k.paint(Color("ffd24a"), 0.3).push(Vector3(0.0, 0.62, 0.62), Vector3(0, 0, 80)).rbox(Vector3(0.05, 0.34, 0.05), 0.01, 1).pop()
	o["gull"] = k
