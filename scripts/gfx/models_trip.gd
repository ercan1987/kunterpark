class_name ModelsTrip
extends RefCounted
## Andenken von Theos Weltreise (Tour): kleine Denkmäler auf einem runden Sockel, je eins für jede Station.

const M := preload("res://scripts/gfx/models.gd")
const GOLD := Color("ffd23c")
const GOLD2 := Color("e8a51e")
const WOOD := Color("a86b3c")
const WOOD2 := Color("7c4a28")
const ICE := Color("bfe6f7")
const SAND := Color("eec98a")


static func add(o: Dictionary) -> void:
	for id: String in ["broom", "globe", "lolly", "hat", "shade", "camel", "clock", "cup", "mug", "bear", "shovel", "tree", "basket", "pig", "duck", "camera", "kite", "balloons", "rainbow", "drum", "shell", "whale", "bottle", "sub", "volcano", "egg", "bones", "theo", "kettle", "hatcat", "owl", "moon", "ginger", "sledge", "cracker", "santa"]:
		var k := MeshKit.new()
		_foot(k, {"broom": Color("6cc24a"), "globe": Color("4fb562"), "lolly": Color("ff9ec4"), "hat": Color("7a6bd0")}.get(id, SAND if id in ["shade", "camel", "clock", "cup"] else ICE if id in ["mug", "bear", "shovel", "tree"] else Color("5fae4e") if id in ["basket", "pig", "duck", "camera"]
			else Color("d9c4f5") if id in ["kite", "balloons", "rainbow", "drum"] else Color("4f9fd6") if id in ["shell", "whale", "bottle", "sub"] else Color("a884e0") if id in ["kettle", "hatcat", "owl", "moon"] else Color("e8434a") if id in ["ginger", "sledge", "cracker", "santa"] else Color("d9804a")))
		k.push(Vector3(0, 0.34, 0))
		ModelsTrip.new().call("_" + id, k)
		k.pop()
		o["deco_trip_" + id] = k


static func _foot(k: MeshKit, c: Color) -> void:
	k.paint(Color("efe3cf"), 0.3).lathe([Vector2(0, 0), Vector2(0.84, 0), Vector2(0.86, 0.05), Vector2(0.84, 0.1), Vector2(0.76, 0.12), Vector2(0.74, 0.22)], 28)
	k.paint(c, 0.35).lathe([Vector2(0.74, 0.22), Vector2(0.77, 0.26), Vector2(0.76, 0.32), Vector2(0.7, 0.34), Vector2(0, 0.34)], 28)
	k.paint(GOLD, 0.8).push(Vector3(0, 0.15, 0.78), Vector3(-8, 0, 0)).rbox(Vector3(0.5, 0.15, 0.05), 0.02, 1).pop()


func _broom(k: MeshKit) -> void:
	k.push(Vector3(0, 0.05, 0), Vector3(0, 0, -14))
	k.paint(WOOD, 0.4).push(Vector3(0, 0.7, 0)).cyl(0.055, 1.25, 0.02, 10).pop()
	k.paint(GOLD, 0.85).push(Vector3(0, 0.62, 0)).cyl(0.17, 0.14, 0.03, 16).pop()
	k.paint(GOLD, 0.85).push(Vector3(0, 1.98, 0)).ball(0.09, 10).pop()
	for i in 14:
		var a := i * TAU / 14.0
		k.paint(GOLD if i % 2 == 0 else GOLD2, 0.7).tube([Vector3(cos(a) * 0.1, 0.64, sin(a) * 0.1), Vector3(cos(a) * 0.22, 0.34, sin(a) * 0.15), Vector3(cos(a) * 0.32, 0.0, sin(a) * 0.2)], [0.05, 0.065, 0.03], 6)
	k.pop()
	for p: Vector3 in [Vector3(0.5, 1.2, 0.1), Vector3(-0.45, 1.5, 0.1), Vector3(0.42, 0.6, 0.35)]:
		k.paint(Color("fff6c9"), 0.6, 0.5).push(p).prism(MeshKit.star(4, 0.14, 0.04), 0.04).pop()


func _globe(k: MeshKit) -> void:
	k.paint(WOOD2, 0.4).cyl(0.46, 0.16, 0.04, 24)
	k.paint(Color("dff4ff"), 0.95).push(Vector3(0, 0.82, 0)).sph(Vector3(0.12, 0.12, 0.12), 8, 6).pop()
	# Kugel nur als Reifen und Glanz, damit man hineinschaut
	k.paint(Color("6cc24a"), 0.15).push(Vector3(0, 0.3, 0)).sph(Vector3(0.52, 0.16, 0.52), 22, 8).pop()
	for i in 3:
		k.paint(Color("cfeefa"), 0.95).push(Vector3(0, 0.78, 0), Vector3(90, 0, i * 60)).torus(0.63, 0.02, 34, 6).pop()
	k.paint(Color("cfeefa"), 0.95).push(Vector3(0, 0.78, 0)).torus(0.63, 0.02, 34, 6).pop()
	k.paint(M.RED, 0.3).push(Vector3(-0.2, 0.42, 0)).cyl(0.14, 0.24, 0.02, 12).pop()
	k.paint(M.CREAM, 0.3).push(Vector3(-0.2, 0.72, 0)).lathe([Vector2(0.2, 0), Vector2(0.0, 0.2)], 12).pop()
	k.paint(M.BLUE, 0.4).push(Vector3(0.18, 0.78, 0), Vector3(90, 0, 0)).torus(0.24, 0.03, 20, 6).pop()
	for i in 6:
		var a := i * TAU / 6.0
		k.paint([M.RED, M.SUN, M.PINK][i % 3], 0.4).push(Vector3(0.18 + cos(a) * 0.24, 0.78 + sin(a) * 0.24, 0)).ball(0.055, 8).pop()
	k.paint(Color("3f8f3a"), 0.15).push(Vector3(0.02, 0.44, 0.3)).lathe([Vector2(0.12, 0), Vector2(0, 0.3)], 8).pop()


func _lolly(k: MeshKit) -> void:
	k.paint(M.CREAM, 0.4).cyl(0.07, 1.0, 0.02, 12)
	k.push(Vector3(0, 1.38, 0))
	k.paint(Color("ff5f9a"), 0.75).push(Vector3.ZERO, Vector3(90, 0, 0)).cyl(0.6, 0.2, 0.09, 34).pop()
	for q: float in [-1.0, 1.0]:
		var pts := []
		var rad := []
		for i in 40:
			var t := i / 39.0
			pts.push_back(Vector3(cos(t * TAU * 2.6) * t * 0.52, sin(t * TAU * 2.6) * t * 0.52, q * 0.1))
			rad.push_back(0.045)
		k.paint(Color.WHITE, 0.7).push(Vector3(0, 0, 0.1)).tube(pts, rad, 6).pop()
	k.pop()
	k.paint(M.BLUE, 0.45).push(Vector3(0, 0.78, 0.08)).ball(0.08, 10).pop()
	for q: float in [-1.0, 1.0]:
		k.push(Vector3(q * 0.17, 0.8, 0.06), Vector3(0, 0, q * 20)).sph(Vector3(0.15, 0.1, 0.05), 12, 8).pop()


func _hat(k: MeshKit) -> void:
	# Detektivmütze auf einer Lupe
	k.push(Vector3(0, 0.62, 0))
	k.paint(GOLD, 0.8).push(Vector3.ZERO, Vector3(90, 0, 0)).torus(0.46, 0.07, 32, 10).pop()
	k.paint(Color("cfeefa"), 0.95).push(Vector3.ZERO, Vector3(90, 0, 0)).cyl(0.44, 0.04, 0.01, 28).pop()
	k.paint(M.DARK, 0.5).push(Vector3(-0.12, 0.05, 0.05)).sph(Vector3(0.05, 0.07, 0.03), 8, 6).pop()
	k.push(Vector3(0.12, 0.05, 0.05)).sph(Vector3(0.05, 0.07, 0.03), 8, 6).pop()
	k.tube([Vector3(-0.13, -0.13, 0.05), Vector3(0, -0.2, 0.05), Vector3(0.13, -0.13, 0.05)], 0.02, 6)
	k.paint(WOOD2, 0.5).push(Vector3(0.36, -0.42, 0), Vector3(0, 0, 40)).cyl(0.08, 0.36, 0.03, 10).pop()
	k.pop()
	k.push(Vector3(0, 1.02, 0), Vector3(0, 0, -6))
	k.paint(Color("b98252"), 0.15).sph(Vector3(0.44, 0.34, 0.4), 22, 12)
	k.paint(Color("8f5f38"), 0.15).push(Vector3(0, -0.04, 0.4), Vector3(14, 0, 0)).sph(Vector3(0.28, 0.05, 0.24), 16, 6).pop()
	k.push(Vector3(0, -0.04, -0.4), Vector3(-14, 0, 0)).sph(Vector3(0.28, 0.05, 0.24), 16, 6).pop()
	k.paint(Color("6b4426"), 0.2).push(Vector3(0, 0.34, 0)).ball(0.06, 8).pop()
	k.tube([Vector3(-0.42, 0.02, 0), Vector3(-0.24, 0.28, 0), Vector3(0, 0.36, 0), Vector3(0.24, 0.28, 0), Vector3(0.42, 0.02, 0)], 0.035, 6)
	k.pop()


func _shade(k: MeshKit) -> void:
	k.paint(WOOD, 0.35).push(Vector3(0, 0, -0.1)).cyl(0.05, 1.45, 0.02, 10).pop()
	for i in 10:
		var a := i * 36.0
		k.paint(M.RED if i % 2 == 0 else M.CREAM, 0.3).push(Vector3(0, 1.36, -0.1), Vector3(0, a, 0)).tube([Vector3(0, 0.26, 0), Vector3(0, 0.18, 0.36), Vector3(0, 0, 0.72)], [0.03, 0.13, 0.22], 6).pop()
	k.paint(GOLD, 0.8).push(Vector3(0, 1.66, -0.1)).ball(0.07, 10).pop()
	k.push(Vector3(0.1, 0.0, 0.34))
	k.paint(Color("9fe0f0"), 0.9).lathe([Vector2(0.0, 0.02), Vector2(0.12, 0.02), Vector2(0.17, 0.42), Vector2(0.15, 0.42), Vector2(0, 0.36)], 16)
	k.paint(Color("ffb02e"), 0.6).push(Vector3(0.15, 0.44, 0), Vector3(90, 30, 0)).cyl(0.11, 0.03, 0.01, 16).pop()
	k.paint(M.PINK, 0.4).rod(Vector3(-0.02, 0.1, 0), Vector3(-0.12, 0.66, 0), 0.02, 6)
	k.pop()


func _camel(k: MeshKit) -> void:
	# drei Kamele hintereinander, jedes kleiner
	var x := -0.38
	for s: float in [1.0, 0.74, 0.52]:
		k.push(Vector3(0, 0, x), Vector3(0, 180, 0), Vector3.ONE * s * 0.78)
		var c := Color("d9a05b").lerp(Color("f0c98a"), 1.0 - s)
		k.paint(c, 0.12).push(Vector3(0, 0.66, 0)).sph(Vector3(0.24, 0.24, 0.42), 16, 10).pop()
		k.push(Vector3(0, 0.9, 0)).sph(Vector3(0.15, 0.24, 0.17), 12, 8).pop()
		for q: float in [-1.0, 1.0]:
			for z: float in [-0.26, 0.24]:
				k.push(Vector3(q * 0.13, 0, z)).cyl(0.055, 0.52, 0.02, 8).pop()
		k.tube([Vector3(0, 0.68, 0.36), Vector3(0, 0.72, 0.58), Vector3(0, 1.1, 0.64)], [0.13, 0.1, 0.09], 8)
		k.push(Vector3(0, 1.17, 0.74)).sph(Vector3(0.12, 0.12, 0.2), 12, 8).pop()
		for q: float in [-1.0, 1.0]:
			M.eye(k, Vector3(q * 0.09, 1.23, 0.76), 0.035)
			k.paint(c, 0.12).push(Vector3(q * 0.1, 1.28, 0.62)).ball(0.045, 6).pop()
		k.paint(M.RED, 0.3).push(Vector3(0, 0.82, 0.0)).sph(Vector3(0.22, 0.16, 0.24), 12, 8).pop()
		k.pop()
		x += 0.62 * s + 0.02


func _clock(k: MeshKit) -> void:
	for y: float in [0.0, 1.32]:
		k.paint(WOOD2, 0.45).push(Vector3(0, y, 0)).cyl(0.46, 0.12, 0.04, 24).pop()
	for i in 4:
		var a := PI * 0.25 + i * PI * 0.5
		k.paint(GOLD, 0.8).push(Vector3(cos(a) * 0.38, 0.12, sin(a) * 0.38)).cyl(0.045, 1.2, 0.01, 10).pop()
	k.paint(Color("d8f1fa"), 0.95).push(Vector3(0, 0.12, 0)).lathe([Vector2(0.2, 0.0), Vector2(0.33, 0.12), Vector2(0.34, 0.3), Vector2(0.06, 0.6), Vector2(0.34, 0.9), Vector2(0.33, 1.08), Vector2(0.2, 1.2)], 22).pop()
	k.paint(SAND, 0.2).push(Vector3(0, 0.13, 0)).lathe([Vector2(0.35, 0.0), Vector2(0.355, 0.2), Vector2(0.18, 0.34), Vector2(0, 0.4)], 20).pop()


func _cup(k: MeshKit) -> void:
	k.paint(WOOD2, 0.5).rbox(Vector3(0.6, 0.16, 0.6), 0.04, 2)
	k.push(Vector3(0, 0.1, 0))
	k.paint(GOLD, 0.9).lathe([Vector2(0.24, 0), Vector2(0.24, 0.06), Vector2(0.09, 0.14), Vector2(0.07, 0.38), Vector2(0.18, 0.46), Vector2(0.4, 0.66), Vector2(0.46, 0.96), Vector2(0.48, 1.1), Vector2(0.43, 1.1), Vector2(0.36, 0.7), Vector2(0, 0.56)], 28)
	for q: float in [-1.0, 1.0]:
		k.tube([Vector3(q * 0.44, 1.0, 0), Vector3(q * 0.7, 0.98, 0), Vector3(q * 0.68, 0.72, 0), Vector3(q * 0.38, 0.62, 0)], 0.045, 8)
	k.paint(M.RED, 0.5).push(Vector3(0, 0.86, 0.43), Vector3(-10, 0, 0)).prism(MeshKit.star(5, 0.17, 0.075), 0.06).pop()
	k.pop()
	# kleine Schiene mit Wagen obenauf
	k.paint(M.BLUE, 0.6).tube([Vector3(-0.52, 1.22, 0), Vector3(-0.26, 1.42, 0), Vector3(0, 1.52, 0), Vector3(0.28, 1.38, 0), Vector3(0.52, 1.24, 0)], 0.035, 8)
	k.paint(M.PINK, 0.5).push(Vector3(0, 1.6, 0)).rbox(Vector3(0.3, 0.16, 0.2), 0.05, 2).pop()


func _mug(k: MeshKit) -> void:
	k.paint(M.RED, 0.5).lathe([Vector2(0, 0), Vector2(0.44, 0), Vector2(0.5, 0.06), Vector2(0.52, 0.8), Vector2(0.54, 0.86), Vector2(0.48, 0.86), Vector2(0.46, 0.74), Vector2(0, 0.74)], 28)
	k.tube([Vector3(0.5, 0.68, 0), Vector3(0.78, 0.66, 0), Vector3(0.8, 0.34, 0), Vector3(0.5, 0.22, 0)], 0.065, 8)
	k.paint(Color("6b3f22"), 0.6).push(Vector3(0, 0.72, 0)).cyl(0.46, 0.05, 0.01, 24).pop()
	for i in 6:
		var a := i * 1.05
		k.paint([Color.WHITE, Color("ffd9e6")][i % 2], 0.15).push(Vector3(cos(a) * 0.26, 0.82, sin(a) * 0.26), Vector3(i * 13, i * 40, 0)).rbox(Vector3(0.17, 0.15, 0.17), 0.05, 2).pop()
	k.paint(Color.WHITE, 0.3)
	for i in 5:
		k.push(Vector3(0, 0.42, 0), Vector3(0, i * 72 + 20, 0)).push(Vector3(0, 0, 0.51)).prism(MeshKit.star(6, 0.12, 0.05), 0.03).pop().pop()
	for i in 3:
		k.paint(Color(1, 1, 1), 0.1).tube([Vector3(-0.2 + i * 0.2, 0.98, 0), Vector3(-0.12 + i * 0.2, 1.16, 0), Vector3(-0.24 + i * 0.2, 1.34, 0), Vector3(-0.16 + i * 0.2, 1.56, 0)], [0.05, 0.06, 0.05, 0.01], 6)


func _bear(k: MeshKit) -> void:
	k.paint(WOOD, 0.4).push(Vector3(0, 0.16, 0)).rbox(Vector3(0.86, 0.14, 1.06), 0.05, 2).pop()
	k.push(Vector3(0, 0.42, -0.52)).rbox(Vector3(0.86, 0.72, 0.09), 0.04, 2).pop()
	k.paint(Color.WHITE, 0.15).push(Vector3(0, 0.3, -0.3)).sph(Vector3(0.36, 0.12, 0.2), 16, 8).pop()
	k.paint(M.BLUE, 0.15).push(Vector3(0, 0.3, 0.12)).rbox(Vector3(0.82, 0.26, 0.74), 0.12, 3).pop()
	k.paint(Color("ffe08a"), 0.3)
	for p: Vector2 in [Vector2(-0.22, 0), Vector2(0.18, 0.16), Vector2(0.02, 0.36)]:
		k.push(Vector3(p.x, 0.44, p.y), Vector3(-90, 0, 0)).prism(MeshKit.star(5, 0.1, 0.045), 0.03).pop()
	k.push(Vector3(0, 0.54, -0.26), Vector3(-22, 0, 0))
	k.paint(Color.WHITE, 0.15).sph(Vector3(0.27, 0.24, 0.24), 18, 12)
	for q: float in [-1.0, 1.0]:
		k.push(Vector3(q * 0.2, 0.19, -0.02)).ball(0.09, 10).pop()
	k.push(Vector3(0, -0.04, 0.2)).sph(Vector3(0.13, 0.1, 0.1), 12, 8).pop()
	k.paint(M.DARK, 0.5).push(Vector3(0, 0.0, 0.3)).sph(Vector3(0.05, 0.035, 0.03), 8, 6).pop()
	for q: float in [-1.0, 1.0]:
		k.tube([Vector3(q * 0.15, 0.07, 0.2), Vector3(q * 0.1, 0.04, 0.23), Vector3(q * 0.05, 0.07, 0.235)], 0.014, 5)
	k.paint(M.RED, 0.2).push(Vector3(0.04, 0.2, -0.04), Vector3(0, 0, -30)).lathe([Vector2(0.2, 0), Vector2(0.12, 0.2), Vector2(0.02, 0.42)], 14).pop()
	k.paint(Color.WHITE, 0.1).push(Vector3(0.26, 0.56, -0.04)).ball(0.07, 8).pop()
	k.pop()


func _shovel(k: MeshKit) -> void:
	k.paint(Color.WHITE, 0.15).push(Vector3(0, 0.1, 0)).sph(Vector3(0.56, 0.26, 0.5), 20, 8).pop()
	k.push(Vector3(0, 0.28, 0), Vector3(0, 0, 12))
	k.paint(GOLD, 0.9).push(Vector3(0, 0.05, 0)).rbox(Vector3(0.44, 0.5, 0.07), 0.05, 2).pop()
	k.paint(WOOD, 0.4).push(Vector3(0, 0.26, 0)).cyl(0.05, 0.95, 0.02, 10).pop()
	k.paint(M.RED, 0.5).push(Vector3(0, 1.34, 0), Vector3(90, 0, 0)).torus(0.15, 0.04, 18, 8).pop()
	k.paint(M.BLUE, 0.2).push(Vector3(0.0, 0.62, 0)).torus(0.09, 0.055, 14, 8).pop()
	k.tube([Vector3(0.08, 0.6, 0.04), Vector3(0.2, 0.48, 0.1), Vector3(0.24, 0.28, 0.1)], [0.05, 0.07, 0.07], 6)
	k.pop()


func _tree(k: MeshKit) -> void:
	k.paint(Color("5b4a63"), 0.4).cyl(0.1, 1.3, 0.03, 12)
	var n := 0
	for y: float in [0.62, 0.98, 1.3]:
		var r := 0.66 - (y - 0.62) * 0.5
		for i in 5:
			var a := i * TAU / 5.0 + y * 2.0
			var e := Vector3(cos(a) * r, y + 0.12, sin(a) * r)
			k.paint(Color("5b4a63"), 0.4).tube([Vector3(0, y - 0.05, 0), Vector3(cos(a) * r * 0.6, y + 0.14, sin(a) * r * 0.6), e], 0.03, 6)
			k.paint([Color("ffcf5a"), Color("ff8a5c"), Color("ff9ec4"), Color("a7e6ff")][n % 4], 0.6, 0.75).push(e + Vector3(0, -0.14, 0)).sph(Vector3(0.11, 0.14, 0.11), 12, 8).pop()
			k.paint(GOLD, 0.7).push(e + Vector3(0, -0.02, 0)).cyl(0.05, 0.04, 0.01, 8).pop()
			n += 1
	k.paint(Color("ffe9a0"), 0.6, 0.8).push(Vector3(0, 1.62, 0)).prism(MeshKit.star(5, 0.2, 0.09), 0.08).pop()


func _basket(k: MeshKit) -> void:
	k.paint(Color("c98d4f"), 0.2).lathe([Vector2(0, 0), Vector2(0.42, 0), Vector2(0.56, 0.42), Vector2(0.52, 0.42), Vector2(0, 0.34)], 24)
	for i in 4:
		k.paint(WOOD2 if i % 2 == 0 else Color("e0ab6c"), 0.25).push(Vector3(0, 0.06 + i * 0.115, 0)).torus(0.44 + i * 0.038, 0.035, 26, 6).pop()
	k.paint(WOOD2, 0.25).tube([Vector3(-0.54, 0.4, 0), Vector3(-0.42, 0.98, 0), Vector3(0, 1.22, 0), Vector3(0.42, 0.98, 0), Vector3(0.54, 0.4, 0)], 0.045, 8)
	k.paint(Color("ff8a2b"), 0.4).push(Vector3(-0.22, 0.54, 0.12)).ball(0.19, 14).pop()
	k.paint(M.RED, 0.5).push(Vector3(0.18, 0.54, 0.22)).ball(0.18, 14).pop()
	k.paint(Color("7cc24a"), 0.4).push(Vector3(0.26, 0.54, -0.18)).sph(Vector3(0.2, 0.17, 0.2), 14, 10).pop()
	k.paint(Color("ffd84a"), 0.4)
	for i in 3:
		k.tube([Vector3(-0.12 + i * 0.1, 0.46, -0.28), Vector3(-0.2 + i * 0.12, 0.76, -0.2), Vector3(-0.12 + i * 0.13, 0.98, -0.02)], [0.05, 0.075, 0.03], 7)
	k.paint(Color("d9923e"), 0.2).push(Vector3(0, 0.66, 0.02)).sph(Vector3(0.17, 0.24, 0.17), 14, 10).pop()
	for i in 5:
		k.paint(Color("3f9a3f"), 0.3).push(Vector3(0, 0.86, 0.02), Vector3(28, i * 72, 0)).lathe([Vector2(0.05, 0), Vector2(0, 0.26)], 6).pop()


func _pig(k: MeshKit) -> void:
	k.push(Vector3(0, 0.62, 0))
	k.paint(GOLD, 0.85).sph(Vector3(0.48, 0.44, 0.56), 26, 16)
	for q: float in [-1.0, 1.0]:
		k.paint(GOLD, 0.85)
		for z: float in [-0.28, 0.28]:
			k.push(Vector3(q * 0.24, -0.58, z)).cyl(0.11, 0.28, 0.03, 12).pop()
		k.push(Vector3(q * 0.24, 0.42, 0.26), Vector3(20, q * 20, q * -18)).lathe([Vector2(0.13, 0), Vector2(0.1, 0.12), Vector2(0, 0.24)], 10).pop()
		M.eye(k, Vector3(q * 0.18, 0.14, 0.52), 0.065)
	k.paint(GOLD2, 0.8).push(Vector3(0, -0.02, 0.56), Vector3(90, 0, 0)).cyl(0.17, 0.12, 0.04, 18).pop()
	k.paint(M.DARK, 0.4)
	for q: float in [-1.0, 1.0]:
		k.push(Vector3(q * 0.06, -0.02, 0.69)).sph(Vector3(0.028, 0.045, 0.012), 8, 6).pop()
	k.push(Vector3(0, 0.44, -0.04)).rbox(Vector3(0.05, 0.03, 0.3), 0.01, 1).pop()
	k.paint(GOLD, 0.85).tube([Vector3(0, 0.06, -0.54), Vector3(0.1, 0.12, -0.64), Vector3(0.0, 0.2, -0.66), Vector3(-0.08, 0.12, -0.7)], 0.03, 6)
	k.push(Vector3(0, 0.62, -0.04), Vector3(0, 90, 0)).push(Vector3.ZERO, Vector3(90, 0, 0)).cyl(0.2, 0.05, 0.015, 24).pop().pop()
	k.pop()


func _duck(k: MeshKit) -> void:
	k.paint(Color("6fc8ee"), 0.8).push(Vector3(0, 0.06, 0)).cyl(0.62, 0.1, 0.04, 28).pop()
	k.paint(Color("ffd23e"), 0.55).push(Vector3(0, 0.42, -0.04)).sph(Vector3(0.42, 0.32, 0.5), 22, 14).pop()
	k.tube([Vector3(0, 0.5, -0.4), Vector3(0, 0.66, -0.56), Vector3(0, 0.8, -0.6)], [0.18, 0.12, 0.02], 8)
	k.push(Vector3(0, 0.94, 0.2)).ball(0.31, 20).pop()
	for q: float in [-1.0, 1.0]:
		k.paint(Color("ffd23e"), 0.55)
		k.push(Vector3(q * 0.4, 0.46, -0.04), Vector3(10, q * -10, q * 12)).sph(Vector3(0.09, 0.2, 0.3), 12, 8).pop()
		M.eye(k, Vector3(q * 0.13, 1.02, 0.45), 0.06)
	k.paint(Color("ff8a2b"), 0.5).push(Vector3(0, 0.9, 0.52)).sph(Vector3(0.15, 0.05, 0.14), 14, 8).pop()
	k.push(Vector3(0, 0.85, 0.5)).sph(Vector3(0.11, 0.035, 0.1), 12, 6).pop()
	k.paint(GOLD, 0.9).push(Vector3(0, 1.22, 0.18))
	k.lathe([Vector2(0.19, 0), Vector2(0.2, 0.12), Vector2(0.17, 0.12), Vector2(0.16, 0.0)], 18)
	for i in 6:
		var a := i * TAU / 6.0
		k.push(Vector3(cos(a) * 0.185, 0.1, sin(a) * 0.185)).lathe([Vector2(0.06, 0), Vector2(0, 0.16)], 6).pop()
	k.pop()


func _camera(k: MeshKit) -> void:
	for i in 3:
		var a := i * TAU / 3.0 + 0.5
		k.paint(WOOD2, 0.4).rod(Vector3(cos(a) * 0.42, 0, sin(a) * 0.42), Vector3(cos(a) * 0.06, 0.86, sin(a) * 0.06), 0.035, 8)
	k.push(Vector3(0, 1.12, 0))
	k.paint(Color("3b3f55"), 0.4).rbox(Vector3(0.92, 0.56, 0.36), 0.09, 3)
	k.paint(Color("d8dbe6"), 0.6).push(Vector3(0, 0.2, 0)).rbox(Vector3(0.94, 0.16, 0.38), 0.06, 2).pop()
	k.push(Vector3(0, 0.34, 0)).rbox(Vector3(0.32, 0.16, 0.26), 0.05, 2).pop()
	k.paint(M.RED, 0.6).push(Vector3(0.32, 0.32, 0)).cyl(0.075, 0.07, 0.02, 12).pop()
	k.paint(Color("23263a"), 0.6).push(Vector3(0, -0.03, 0.18), Vector3(90, 0, 0)).cyl(0.25, 0.2, 0.03, 24).pop()
	k.paint(GOLD, 0.8).push(Vector3(0, -0.03, 0.36), Vector3(90, 0, 0)).torus(0.22, 0.03, 24, 8).pop()
	k.paint(Color("7fd3f5"), 0.95).push(Vector3(0, -0.03, 0.36)).sph(Vector3(0.18, 0.18, 0.05), 18, 8).pop()
	k.paint(Color.WHITE, 0.9, 0.3).push(Vector3(-0.07, 0.05, 0.41)).ball(0.035, 8).pop()
	k.paint(Color("fff0b0"), 0.8, 0.3).push(Vector3(0, 0.35, 0.135)).rbox(Vector3(0.22, 0.09, 0.02), 0.01, 1).pop()
	k.pop()


func _kite(k: MeshKit) -> void:
	k.paint(Color.WHITE, 0.1)
	for p: Array in [[Vector3(-0.2, 0.12, 0), 0.26], [Vector3(0.18, 0.1, 0.06), 0.24], [Vector3(0, 0.22, -0.06), 0.28]]:
		k.push(p[0]).ball(p[1], 14).pop()
	k.paint(M.CREAM, 0.3).tube([Vector3(0, 0.3, 0), Vector3(0.16, 0.62, 0.02), Vector3(0.02, 0.92, 0.0)], 0.014, 5)
	k.push(Vector3(0, 1.34, 0), Vector3(-10, 0, 14))
	for e: Array in [[M.RED, [Vector2(0, 0), Vector2(0, 0.42), Vector2(-0.36, 0.06)]], [M.SUN, [Vector2(0, 0), Vector2(0.36, 0.06), Vector2(0, 0.42)]], [M.BLUE, [Vector2(0, 0), Vector2(-0.36, 0.06), Vector2(0, -0.56)]], [Color("6cc24a"), [Vector2(0, 0), Vector2(0, -0.56), Vector2(0.36, 0.06)]]]:
		var pts: Array = e[1]
		var poly := PackedVector2Array(pts)
		if Geometry2D.is_polygon_clockwise(poly):
			poly.reverse()
		k.paint(e[0], 0.35).prism(poly, 0.05)
	k.paint(WOOD, 0.4).rod(Vector3(0, -0.56, 0.035), Vector3(0, 0.42, 0.035), 0.018, 5)
	k.rod(Vector3(-0.36, 0.06, 0.035), Vector3(0.36, 0.06, 0.035), 0.018, 5)
	k.pop()
	for i in 3:
		k.paint([M.PINK, M.SUN, M.BLUE][i], 0.3).push(Vector3(0.2 - absf(i - 1) * 0.06, 0.46 + i * 0.15, 0.02), Vector3(0, 0, 30 * (i - 1))).rbox(Vector3(0.2, 0.07, 0.03), 0.02, 1).pop()


func _balloons(k: MeshKit) -> void:
	k.paint(WOOD, 0.35).rbox(Vector3(0.44, 0.34, 0.44), 0.06, 2)
	k.paint(Color("e0ab6c"), 0.3).push(Vector3(0, 0.17, 0)).torus(0.24, 0.04, 20, 6).pop()
	var cols := [M.RED, M.SUN, M.BLUE, Color("6cc24a"), M.PINK, Color("a77bff"), Color("ff8a2b")]
	for i in 7:
		var a := i * TAU / 6.0
		var p := Vector3(cos(a) * 0.36, 1.1 + 0.08 * (i % 2), sin(a) * 0.36) if i < 6 else Vector3(0, 1.42, 0)
		k.paint(M.CREAM, 0.3).rod(Vector3(0, 0.2, 0), p + Vector3(0, -0.24, 0), 0.01, 4)
		k.paint(cols[i], 0.75).push(p).sph(Vector3(0.22, 0.26, 0.22), 16, 12).pop()
		k.push(p + Vector3(0, -0.27, 0)).lathe([Vector2(0.05, 0), Vector2(0, 0.06)], 6).pop()


func _rainbow(k: MeshKit) -> void:
	var cols := [Color("ff6b6b"), Color("ffb04a"), Color("ffe066"), Color("7ed069"), Color("6fb8f5"), Color("b48cf0")]
	for i in 6:
		var r := 0.98 - i * 0.105
		var pts := []
		for j in 17:
			var a := PI * j / 16.0
			pts.push_back(Vector3(cos(a) * r * 0.72, 0.12 + sin(a) * r * 1.25, 0))
		k.paint(cols[i], 0.4).tube(pts, 0.058, 7)
	k.paint(Color.WHITE, 0.1)
	for q: float in [-1.0, 1.0]:
		for p: Array in [[Vector3(q * 0.5, 0.12, 0.04), 0.2], [Vector3(q * 0.66, 0.08, -0.02), 0.15], [Vector3(q * 0.36, 0.08, 0.08), 0.14]]:
			k.push(p[0]).ball(p[1], 12).pop()


func _drum(k: MeshKit) -> void:
	k.push(Vector3(0, 0.1, 0))
	k.paint(M.RED, 0.45).cyl(0.52, 0.6, 0.02, 30)
	for y: float in [0.03, 0.57]:
		k.paint(GOLD, 0.85).push(Vector3(0, y, 0)).torus(0.53, 0.05, 30, 8).pop()
	k.paint(M.CREAM, 0.3).push(Vector3(0, 0.6, 0)).cyl(0.5, 0.03, 0.01, 28).pop()
	for i in 8:
		var a := i * TAU / 8.0
		var b := (i + 0.5) * TAU / 8.0
		k.paint(Color.WHITE, 0.4).rod(Vector3(cos(a) * 0.54, 0.05, sin(a) * 0.54), Vector3(cos(b) * 0.54, 0.55, sin(b) * 0.54), 0.018, 5)
		k.rod(Vector3(cos(b) * 0.54, 0.55, sin(b) * 0.54), Vector3(cos(a + TAU / 8.0) * 0.54, 0.05, sin(a + TAU / 8.0) * 0.54), 0.018, 5)
	for q: float in [-1.0, 1.0]:
		k.push(Vector3(0, 0.7, 0), Vector3(0, q * 32, 0)).push(Vector3.ZERO, Vector3(78, 0, 0))
		k.paint(WOOD, 0.45).push(Vector3(q * 0.05, -0.36, 0)).cyl(0.03, 0.72, 0.01, 8).pop()
		k.paint(M.CREAM, 0.3).push(Vector3(q * 0.05, 0.42, 0)).ball(0.08, 10).pop()
		k.pop().pop()
	k.pop()
	for e: Array in [[Vector3(-0.42, 1.16, 0), M.BLUE], [Vector3(0.4, 1.32, 0.05), M.PINK]]:
		k.paint(e[1], 0.5).push(e[0], Vector3(0, 0, 20)).sph(Vector3(0.09, 0.07, 0.05), 10, 6).pop()
		k.rod(e[0] + Vector3(0.08, 0, 0), e[0] + Vector3(0.1, 0.32, 0), 0.016, 5)
		k.tube([e[0] + Vector3(0.1, 0.32, 0), e[0] + Vector3(0.2, 0.26, 0), e[0] + Vector3(0.2, 0.16, 0)], [0.03, 0.03, 0.01], 5)


func _shell(k: MeshKit) -> void:
	var c := Color("ffc7d6")
	k.push(Vector3(0, 0.08, -0.34), Vector3(-14, 0, 0))
	for i in 9:
		var a := (i - 4) * 19.0
		k.paint(c if i % 2 == 0 else Color("ff9fbb"), 0.5).push(Vector3.ZERO, Vector3(0, 0, a)).tube([Vector3(0, 0, 0), Vector3(0, 0.6, -0.06), Vector3(0, 1.22, 0.06)], [0.06, 0.12, 0.17], 8).pop()
	k.pop()
	for i in 7:
		var a := (i - 3) * 22.0
		k.paint(c if i % 2 == 0 else Color("ff9fbb"), 0.5).push(Vector3(0, 0.06, -0.3), Vector3(88, 0, a)).tube([Vector3(0, 0, 0), Vector3(0, 0.45, 0.02), Vector3(0, 0.82, -0.04)], [0.05, 0.1, 0.14], 8).pop()
	k.paint(M.PINK, 0.2).push(Vector3(0, 0.24, 0.02)).sph(Vector3(0.36, 0.12, 0.28), 18, 8).pop()
	k.paint(Color("fffaf0"), 0.95, 0.15).push(Vector3(0, 0.46, 0.04)).ball(0.18, 18).pop()


func _whale(k: MeshKit) -> void:
	var c := Color("4b8fd0")
	k.push(Vector3(0, 0.56, 0))
	k.paint(c, 0.5).sph(Vector3(0.46, 0.42, 0.62), 26, 16)
	k.paint(Color("e9f5ff"), 0.4).push(Vector3(0, -0.1, 0.08)).sph(Vector3(0.42, 0.36, 0.58), 22, 12).pop()
	k.paint(c, 0.5).tube([Vector3(0, 0.02, -0.46), Vector3(0, 0.22, -0.74), Vector3(0, 0.56, -0.78)], [0.26, 0.14, 0.07], 10)
	for q: float in [-1.0, 1.0]:
		k.paint(c, 0.5)
		k.push(Vector3(q * 0.18, 0.66, -0.76), Vector3(0, 0, q * -28)).sph(Vector3(0.22, 0.06, 0.12), 12, 6).pop()
		k.push(Vector3(q * 0.48, -0.16, 0.1), Vector3(0, 0, q * -32)).sph(Vector3(0.2, 0.05, 0.14), 12, 6).pop()
		M.eye(k, Vector3(q * 0.33, 0.1, 0.46), 0.06)
	for i in 5:
		var a := i * TAU / 5.0
		k.paint(Color("a7e6ff"), 0.9).tube([Vector3(0, 0.38, 0.08), Vector3(cos(a) * 0.05, 0.66, 0.08 + sin(a) * 0.05), Vector3(cos(a) * 0.2, 0.84, 0.08 + sin(a) * 0.2), Vector3(cos(a) * 0.3, 0.7, 0.08 + sin(a) * 0.3)], [0.05, 0.04, 0.045, 0.02], 6)
	k.pop()


func _bottle(k: MeshKit) -> void:
	k.paint(SAND, 0.1).push(Vector3(0, 0.02, 0)).sph(Vector3(0.62, 0.16, 0.56), 20, 8).pop()
	k.push(Vector3(-0.1, 0.18, 0), Vector3(0, 0, -34))
	k.paint(Color("8fd9b8"), 0.95).lathe([Vector2(0, 0), Vector2(0.24, 0.0), Vector2(0.27, 0.06), Vector2(0.27, 0.66), Vector2(0.1, 0.92), Vector2(0.09, 1.16), Vector2(0.12, 1.18), Vector2(0.12, 1.24), Vector2(0, 1.24)], 24)
	k.paint(Color("c89058"), 0.2).push(Vector3(0, 1.22, 0)).cyl(0.08, 0.16, 0.02, 12).pop()
	k.paint(M.CREAM, 0.2).push(Vector3(0, 0.36, 0.27)).rbox(Vector3(0.3, 0.32, 0.03), 0.02, 1).pop()
	k.paint(M.RED, 0.4).push(Vector3(0, 0.36, 0.295)).prism(MeshKit.heart(0.16), 0.02).pop()
	k.pop()
	k.paint(Color("ff8a5c"), 0.3).push(Vector3(-0.38, 0.2, 0.36), Vector3(-70, 20, 0)).prism(MeshKit.star(5, 0.2, 0.09), 0.07).pop()


func _sub(k: MeshKit) -> void:
	k.push(Vector3(0, 0.72, 0))
	k.paint(Color("ffc93a"), 0.55).sph(Vector3(0.38, 0.38, 0.64), 24, 16)
	k.paint(M.RED, 0.5).push(Vector3(0, 0.38, -0.02)).cyl(0.17, 0.2, 0.05, 18).pop()
	k.tube([Vector3(0, 0.52, -0.06), Vector3(0, 0.78, -0.06), Vector3(0, 0.8, 0.1)], 0.035, 8)
	for q: float in [-1.0, 1.0]:
		for z: float in [-0.18, 0.16]:
			k.paint(GOLD2, 0.8).push(Vector3(q * 0.355, 0.04, z), Vector3(0, 0, 90)).torus(0.11, 0.03, 18, 6).pop()
			k.paint(Color("9fe0f0"), 0.95).push(Vector3(q * 0.35, 0.04, z)).sph(Vector3(0.04, 0.1, 0.1), 10, 8).pop()
		k.paint(M.RED, 0.5).push(Vector3(q * 0.3, 0, -0.52), Vector3(0, q * 20, 0)).rbox(Vector3(0.26, 0.05, 0.2), 0.02, 1).pop()
	k.paint(GOLD2, 0.8).push(Vector3(0, 0, 0.55), Vector3(90, 0, 0)).torus(0.2, 0.04, 22, 8).pop()
	k.paint(Color("9fe0f0"), 0.95).push(Vector3(0, 0, 0.55)).sph(Vector3(0.18, 0.18, 0.12), 16, 10).pop()
	for i in 3:
		k.paint(GOLD, 0.85).push(Vector3(0, 0, -0.68), Vector3(0, 0, i * 120)).push(Vector3(0, 0.14, 0), Vector3(0, 28, 0)).sph(Vector3(0.07, 0.15, 0.03), 8, 6).pop().pop()
	k.pop()
	k.paint(Color("8a93a8"), 0.5).rod(Vector3(-0.16, 0, 0.2), Vector3(-0.1, 0.42, 0.2), 0.04, 8)
	k.rod(Vector3(0.16, 0, -0.2), Vector3(0.1, 0.42, -0.2), 0.04, 8)


func _volcano(k: MeshKit) -> void:
	k.paint(Color("7a5546"), 0.15).lathe([Vector2(0.68, 0), Vector2(0.6, 0.2), Vector2(0.42, 0.62), Vector2(0.26, 0.98), Vector2(0.18, 0.98), Vector2(0.14, 0.84), Vector2(0, 0.82)], 16)
	k.paint(Color("ff7a2b"), 0.6, 0.7).push(Vector3(0, 0.86, 0)).cyl(0.17, 0.06, 0.02, 14).pop()
	for i in 4:
		var a := i * 1.6 + 0.4
		var pts := []
		for e: Array in [[0.2, 1.0], [0.29, 0.9], [0.45, 0.6], [0.6, 0.26 + 0.1 * (i % 2)]]:
			pts.push_back(Vector3(cos(a) * e[0], e[1], sin(a) * e[0]))
		k.tube(pts, [0.06, 0.07, 0.07, 0.05], 7)
	k.paint(Color("ffb04a"), 0.5, 0.6)
	for p: Vector3 in [Vector3(0.1, 1.2, 0), Vector3(-0.12, 1.34, 0.06), Vector3(0.04, 1.46, -0.08)]:
		k.push(p).ball(0.06, 8).pop()
	# schläft und lächelt
	for q: float in [-1.0, 1.0]:
		k.paint(Color("3a2620"), 0.4).tube([Vector3(q * 0.22, 0.52, 0.45), Vector3(q * 0.15, 0.48, 0.48), Vector3(q * 0.08, 0.52, 0.47)], 0.018, 5)
	k.tube([Vector3(-0.1, 0.38, 0.52), Vector3(0, 0.33, 0.55), Vector3(0.1, 0.38, 0.52)], 0.02, 5)


func _egg(k: MeshKit) -> void:
	k.paint(Color("c99a5a"), 0.1)
	for i in 14:
		var a := i * TAU / 14.0
		k.tube([Vector3(cos(a) * 0.6, 0.1 + 0.05 * (i % 2), sin(a) * 0.6), Vector3(cos(a + 0.4) * 0.52, 0.2, sin(a + 0.4) * 0.52), Vector3(cos(a + 0.8) * 0.6, 0.1, sin(a + 0.8) * 0.6)], 0.045, 5)
	k.paint(Color("fff1d0"), 0.5).push(Vector3(0, 0.1, 0)).lathe([Vector2(0.0, 0), Vector2(0.3, 0.06), Vector2(0.42, 0.34), Vector2(0.4, 0.56), Vector2(0.36, 0.52), Vector2(0, 0.48)], 14).pop()
	for i in 7:
		var a := i * TAU / 7.0
		k.push(Vector3(cos(a) * 0.37, 0.62, sin(a) * 0.37), Vector3(0, -rad_to_deg(a), 14)).lathe([Vector2(0.13, 0), Vector2(0, 0.17)], 5).pop()
		k.paint([Color("6cc24a"), Color("ff8a5c")][i % 2], 0.4).push(Vector3(cos(a + 0.2) * 0.4, 0.42, sin(a + 0.2) * 0.4)).sph(Vector3(0.06, 0.06, 0.06), 8, 6).pop()
		k.paint(Color("fff1d0"), 0.5)
	var c := Color("6cc06a")
	k.paint(c, 0.25).push(Vector3(0, 0.76, 0)).sph(Vector3(0.24, 0.26, 0.22), 14, 10).pop()
	k.push(Vector3(0, 1.16, 0.06)).sph(Vector3(0.28, 0.25, 0.27), 18, 12).pop()
	k.push(Vector3(0, 1.08, 0.28)).sph(Vector3(0.19, 0.13, 0.15), 14, 8).pop()
	for q: float in [-1.0, 1.0]:
		M.eye(k, Vector3(q * 0.14, 1.24, 0.27), 0.075)
		k.paint(c, 0.25).push(Vector3(q * 0.28, 0.72, 0.18), Vector3(-40, q * -20, 0)).sph(Vector3(0.06, 0.14, 0.06), 8, 6).pop()
		k.paint(M.DARK, 0.4).push(Vector3(q * 0.06, 1.13, 0.42)).ball(0.018, 6).pop()
	k.paint(Color("fff1d0"), 0.5).push(Vector3(0.05, 1.36, 0), Vector3(0, 0, -10)).lathe([Vector2(0.27, 0), Vector2(0.2, 0.12), Vector2(0, 0.18)], 9).pop()


func _bones(k: MeshKit) -> void:
	# Schienenstück, das in einem Saurierskelett endet
	var bone := Color("f6ecd2")
	var spine := []
	for i in 9:
		var t := i / 8.0
		spine.push_back(Vector3(0, 0.34 + sin(t * PI) * 0.62 + t * 0.34, -0.66 + t * 1.12))
	k.paint(bone, 0.35).tube(spine, [0.03, 0.05, 0.065, 0.075, 0.08, 0.075, 0.07, 0.06, 0.06], 8)
	for i: int in [2, 4, 6]:
		var p: Vector3 = spine[i]
		var w := 0.14 + 0.16 * sin(i / 7.0 * PI)
		for q: float in [-1.0, 1.0]:
			k.tube([p, p + Vector3(q * w, -0.06, 0), p + Vector3(q * w * 1.05, -0.3, 0.02), p + Vector3(q * w * 0.4, -0.42, 0.04)], [0.03, 0.035, 0.03, 0.015], 6)
	k.push(spine[8] + Vector3(0, 0.08, 0.14))
	k.sph(Vector3(0.17, 0.16, 0.2), 14, 10)
	k.push(Vector3(0, -0.04, 0.22)).sph(Vector3(0.12, 0.08, 0.17), 12, 8).pop()
	k.push(Vector3(0, -0.14, 0.18), Vector3(16, 0, 0)).sph(Vector3(0.1, 0.03, 0.17), 12, 6).pop()
	k.paint(M.DARK, 0.3)
	for q: float in [-1.0, 1.0]:
		k.push(Vector3(q * 0.12, 0.05, 0.12)).sph(Vector3(0.04, 0.055, 0.05), 8, 6).pop()
	k.pop()
	for z: Array in [[2, 0.12], [5, 0.12]]:
		for q: float in [-1.0, 1.0]:
			k.paint(bone, 0.35).tube([spine[z[0]] + Vector3(q * z[1], -0.05, 0), Vector3(q * 0.2, 0.34, spine[z[0]].z + 0.05), Vector3(q * 0.2, 0.02, spine[z[0]].z - 0.02)], [0.04, 0.05, 0.045], 7)


func _theo(k: MeshKit) -> void:
	# goldener Theo mit Globus
	var c := GOLD
	k.push(Vector3(0, 0, 0), Vector3.ZERO, Vector3.ONE * 0.92)
	for q: float in [-1.0, 1.0]:
		k.paint(c, 0.85).push(Vector3(q * 0.13, 0, 0.02)).cyl(0.1, 0.34, 0.03, 12).pop()
		k.push(Vector3(q * 0.14, 0.05, 0.09)).sph(Vector3(0.12, 0.08, 0.17), 12, 8).pop()
	k.push(Vector3(0, 0.56, 0)).sph(Vector3(0.27, 0.34, 0.23), 20, 14).pop()
	k.push(Vector3(0, 1.12, 0.02)).sph(Vector3(0.33, 0.29, 0.29), 22, 14).pop()
	k.push(Vector3(0, 1.04, 0.28)).sph(Vector3(0.14, 0.1, 0.17), 14, 8).pop()
	for q: float in [-1.0, 1.0]:
		k.paint(c, 0.85)
		k.push(Vector3(q * 0.21, 1.32, -0.02), Vector3(0, 0, q * -16)).lathe([Vector2(0.12, 0), Vector2(0.09, 0.14), Vector2(0, 0.3)], 10).pop()
		M.eye(k, Vector3(q * 0.13, 1.17, 0.28), 0.055)
	k.paint(M.DARK, 0.5).push(Vector3(0, 1.08, 0.45)).ball(0.045, 8).pop()
	k.paint(GOLD2, 0.8).push(Vector3(0, 1.38, -0.02)).cyl(0.17, 0.12, 0.03, 18).pop()
	k.push(Vector3(0, 1.38, 0.12)).sph(Vector3(0.17, 0.025, 0.12), 14, 5).pop()
	k.paint(c, 0.85).tube([Vector3(0, 0.36, -0.2), Vector3(-0.3, 0.42, -0.42), Vector3(-0.5, 0.78, -0.34)], [0.08, 0.16, 0.05], 10)
	k.tube([Vector3(-0.22, 0.74, 0.04), Vector3(-0.34, 0.6, 0.16), Vector3(-0.22, 0.52, 0.28)], 0.06, 8)
	k.tube([Vector3(0.22, 0.74, 0.04), Vector3(0.42, 0.9, 0.12), Vector3(0.52, 1.14, 0.16)], 0.06, 8)
	k.paint(Color("4b9fe0"), 0.6).push(Vector3(0.55, 1.36, 0.16)).ball(0.19, 18).pop()
	k.paint(Color("6cc24a"), 0.4)
	for p: Vector3 in [Vector3(0.05, 0.08, 0.15), Vector3(-0.09, -0.02, 0.14), Vector3(0.1, -0.09, 0.1), Vector3(0.0, 0.17, 0.02)]:
		k.push(Vector3(0.55, 1.36, 0.16) + p).sph(Vector3(0.07, 0.06, 0.045), 8, 6).pop()
	k.pop()


func _kettle(k: MeshKit) -> void:
	SpukKit.cauldron(k, Vector3(0, 0.02, 0), 0.52)
	SpukKit.ghost(k, Vector3(0.02, 0.80, 0), 0.62, Color("e9ffd0"), 2)


func _hatcat(k: MeshKit) -> void:
	k.push(Vector3(0, 0.02, 0), Vector3.ZERO, Vector3(1, 0.62, 1))
	SpukKit.hat(k, Vector3.ZERO, 0.44, SpukKit.NIGHT, SpukKit.ORANGE, 0.0)
	k.pop()
	SpukKit.cat(k, Vector3(0, 0.52, 0), 0.66, SpukKit.INK, 0)
	SpukKit.hat(k, Vector3(0, 1.48, 0.03), 0.16, SpukKit.PLUM, SpukKit.GOLD, 1.0, Vector3(-6, 0, -10))


func _owl(k: MeshKit) -> void:
	SpukKit.owl(k, Vector3(0, 0.30, 0), 1.15, Color("a8744c"))
	for i in 3:                              # sitzt auf dicken Büchern
		k.paint([Color("7c55b8"), Color("f5872e"), Color("4fc7b4")][i], 0.3).push(Vector3(0, 0.05 + i * 0.10, 0), Vector3(0, -12 + i * 14, 0)).rbox(Vector3(0.82 - i * 0.08, 0.095, 0.56 - i * 0.04), 0.02, 1).pop()
		k.paint(Color("fff4e0"), 0.1).push(Vector3(0, 0.05 + i * 0.10, 0.02), Vector3(0, -12 + i * 14, 0)).rbox(Vector3(0.78 - i * 0.08, 0.065, 0.57 - i * 0.04), 0.01, 1).pop()


func _moon(k: MeshKit) -> void:
	var pts := []
	var rr := []
	for i in 13:                             # Mondsichel mit Schlafmütze
		var a := deg_to_rad(-128.0 + 256.0 * i / 12.0)
		pts.push_back(Vector3(-cos(a) * 0.50 + 0.14, 0.86 + sin(a) * 0.62, 0))
		rr.push_back(0.03 + 0.19 * sin(PI * i / 12.0))
	k.paint(Color("ffe08a"), 0.4, 0.25).tube(pts, rr, 14)
	for y: float in [1.00]:
		k.paint(Color("7a5a2a"), 0.3).tube([Vector3(-0.30, y, 0.21), Vector3(-0.23, y - 0.05, 0.21), Vector3(-0.16, y, 0.19)], 0.018, 5)
	k.tube([Vector3(-0.27, 0.80, 0.21), Vector3(-0.21, 0.76, 0.215), Vector3(-0.15, 0.79, 0.20)], 0.018, 5)
	SpukKit.ell(k, Vector3(-0.38, 0.87, 0.18), Vector3(0.055, 0.035, 0.02), Color("ffb08a"))
	k.paint(Color("7c55b8"), 0.2)
	SpukKit.hose(k, [Vector3(-0.02, 1.38, 0), Vector3(0.22, 1.58, 0), Vector3(0.48, 1.50, 0.02), Vector3(0.56, 1.20, 0.03)], [0.20, 0.14, 0.08, 0.02], 11)
	SpukKit.ell(k, Vector3(0.57, 1.14, 0.03), Vector3(0.07, 0.07, 0.07), Color("fff4e0"))
	for e: Array in [[0.42, 0.62, 0.14], [0.52, 0.28, 0.10], [-0.52, 0.30, 0.11]]:
		k.paint(Color("fff0a0"), 0.6, 0.9).rod(Vector3(e[0], 0.0, 0.02), Vector3(e[0], e[1], 0.02), 0.012, 4).push(Vector3(e[0], e[1], 0.02)).prism(MeshKit.star(5, e[2], float(e[2]) * 0.45), 0.05).pop()


func _ginger(k: MeshKit) -> void:
	XmasKit.hut(k, Vector3(0, 0, -0.05), 1.0, XmasKit.RED)
	XmasKit.gumdrop(k, Vector3(-0.42, 0, 0.42), 0.11, XmasKit.GREEN, 10)
	XmasKit.cane(k, Vector3(0.46, 0, 0.40), 0.62, 0.035, 180.0)


func _sledge(k: MeshKit) -> void:
	XmasKit.sled(k, Vector3(0, 0.02, 0), 0.62, GOLD, 62.0)
	for i in 3:
		XmasKit.gift(k, Vector3(-0.16 + i * 0.15, 0.30 + 0.24 * (i % 2), -0.06 * i), Vector3(0.30, 0.26, 0.28), [XmasKit.RED, XmasKit.GREEN, XmasKit.BLUE][i], XmasKit.ICING, i * 24.0)
	XmasKit.star(k, Vector3(0, 1.12, -0.05), 0.17)


func _cracker(k: MeshKit) -> void:
	XmasKit.cracker(k, Vector3(0, 0, 0), 0.50, XmasKit.RED, 0.0)


func _santa(k: MeshKit) -> void:
	XmasKit.santa(k, Vector3(0, 0, 0), 0.62, 1)
	XmasKit.gift(k, Vector3(-0.48, 0, 0.30), Vector3(0.30, 0.26, 0.28), XmasKit.GREEN, XmasKit.GOLD, 18.0)
