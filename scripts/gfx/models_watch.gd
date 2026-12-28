class_name ModelsWatch
extends RefCounted
## Wachi, Frechdachs und Kamera. Die Figuren haben dieselben Körperteile wie die Gäste (crowd.gdshader).

const F := preload("res://scripts/gfx/models_film.gd")
const HEAD := Vector2(5, 6)
const TORSO := Vector2(0, 6)
const LEFT := Vector2(3, 6)
const RIGHT := Vector2(4, 6)


static func _e(k: MeshKit, p: Vector3, r: Vector3, c: Color, rot := Vector3.ZERO, seg := 10) -> void:
	k.paint(c, 0.2).push(p, rot).sph(r, seg, maxi(5, seg * 2 / 3)).pop()


static func add(o: Dictionary) -> void:
	_watch(o)
	_rascal(o)
	_cam(o)


## Wachi: lila Uniform, Mütze mit Stern, Schärpe, Trillerpfeife und Taschenlampe
static func _watch(o: Dictionary) -> void:
	var k := MeshKit.new()
	F.body(k)
	ModelsFolk.under(k, Color("4a3123"))
	var navy := Color("574a94")
	var gold := Color("f3b73f")
	k.part = HEAD
	k.paint(navy, 0.3).push(Vector3(0, 0.915, -0.01), Vector3(-5, 0, 0)).lathe([Vector2(0.262, 0), Vector2(0.268, 0.065), Vector2(0.345, 0.17), Vector2(0.335, 0.215), Vector2(0.18, 0.255), Vector2(0, 0.262)], 20).pop()
	k.paint(gold, 0.6).push(Vector3(0, 0.948, -0.006), Vector3(-5, 0, 0)).torus(0.266, 0.013, 22, 5).pop()
	k.paint(Color("2c2540"), 0.8).push(Vector3(0, 0.925, 0.235), Vector3(18, 0, 0)).sph(Vector3(0.19, 0.022, 0.12), 14, 6).pop()
	k.paint(gold, 0.8).push(Vector3(0, 1.045, 0.292), Vector3(-14, 0, 0)).prism(MeshKit.star(5, 0.072, 0.036), 0.03).pop()
	k.part = TORSO
	# Schärpe von Schulter zu Hüfte, Gürtel mit Schnalle
	k.paint(gold, 0.3)
	for i in 9:
		var f := i / 8.0
		var x := lerpf(-0.125, 0.125, f)
		var y := lerpf(0.6, 0.41, f)
		k.push(Vector3(x, y, 0.166 - x * x * 1.6 + (1.0 - f) * -0.022), Vector3(-6, x * 90.0, 53)).rbox(Vector3(0.05, 0.062, 0.02), 0.008, 1).pop()
	k.paint(Color("3a2f55"), 0.4).push(Vector3(0, 0.372, 0), Vector3.ZERO, Vector3(1, 1, 0.86)).torus(0.208, 0.024, 20, 6).pop()
	k.paint(gold, 0.8).push(Vector3(0, 0.372, 0.196)).rbox(Vector3(0.07, 0.055, 0.02), 0.012, 1).pop()
	# Trillerpfeife an der Schnur
	k.paint(Color("e2574f"), 0.3).tube([Vector3(-0.07, 0.62, 0.12), Vector3(-0.09, 0.54, 0.175), Vector3(-0.085, 0.49, 0.19)], 0.007, 5)
	k.paint(Color("e8ecf4"), 0.9).push(Vector3(-0.085, 0.47, 0.197), Vector3(0, 0, 90)).cyl(0.024, 0.04, 0.006, 10).pop()
	# Taschenlampe
	k.part = RIGHT
	k.paint(Color("3a2f55"), 0.6).push(Vector3(0.29, 0.345, 0.02), Vector3(90, 0, 0)).cyl(0.026, 0.2, 0.008, 10).pop()
	k.push(Vector3(0.29, 0.345, 0.21), Vector3(90, 0, 0)).lathe([Vector2(0.026, 0), Vector2(0.048, 0.05), Vector2(0.048, 0.075), Vector2(0, 0.075)], 12).pop()
	k.paint(Color("fff1b0"), 0.6, 1.2).push(Vector3(0.29, 0.345, 0.288), Vector3(90, 0, 0)).cyl(0.04, 0.006, 0.0, 12).pop()
	o["staff_watch"] = k


## Frechdachs: graues Fell, schwarz-weißes Dachsgesicht, rotes Halstuch und ein Beutel auf dem Rücken
static func _rascal(o: Dictionary) -> void:
	var k := MeshKit.new()
	F.body(k, true)
	var dark := Color("3d3746")
	var pale := Color("fbf5ea")
	var fur := Color("8f8a99")
	k.part = TORSO
	_e(k, Vector3(0, 0.46, 0.058), Vector3(0.145, 0.17, 0.13), dark, Vector3.ZERO, 12)
	k.paint(fur, 0.2).tube([Vector3(0, 0.38, -0.15), Vector3(0, 0.35, -0.27), Vector3(0, 0.4, -0.36)], [0.06, 0.075, 0.03], 9)
	# Halstuch mit Punkten
	k.paint(Color("e2574f"), 0.2).push(Vector3(0, 0.63, 0.01), Vector3(6, 0, 0)).torus(0.128, 0.038, 16, 6).pop()
	k.push(Vector3(0, 0.605, 0.15), Vector3(188, 0, 0), Vector3(1.25, 1, 0.5)).lathe([Vector2(0.09, 0), Vector2(0, 0.15)], 9).pop()
	for p: Vector2 in [Vector2(-0.035, 0.57), Vector2(0.04, 0.565), Vector2(0.0, 0.525)]:
		_e(k, Vector3(p.x, p.y, 0.202 - (0.6 - p.y) * 0.25), Vector3(0.013, 0.013, 0.007), pale, Vector3.ZERO, 6)
	# Beutel mit Flicken
	k.paint(Color("c99a66"), 0.1).push(Vector3(0.05, 0.56, -0.25), Vector3(0, 0, -10)).sph(Vector3(0.19, 0.2, 0.155), 14, 9).pop()
	k.push(Vector3(0.09, 0.76, -0.22), Vector3(14, 0, -16)).lathe([Vector2(0.05, 0), Vector2(0.035, 0.03), Vector2(0.085, 0.1), Vector2(0, 0.085)], 9).pop()
	k.paint(Color("7d5a42"), 0.2).push(Vector3(0.088, 0.765, -0.22), Vector3(14, 0, -16)).torus(0.045, 0.014, 10, 5).pop()
	k.paint(Color("5b9fc4"), 0.1).push(Vector3(-0.02, 0.53, -0.4), Vector3(-6, 10, 12)).rbox(Vector3(0.1, 0.09, 0.02), 0.01, 1).pop()
	for s: float in [-1.0, 1.0]:           # dunkle Pfoten
		k.part = LEFT if s < 0.0 else RIGHT
		_e(k, Vector3(s * 0.287, 0.345, 0.018), Vector3(0.056, 0.064, 0.056), dark, Vector3.ZERO, 8)
	k.part = HEAD
	# weißes Gesicht, zwei dunkle Streifen über die Augen bis hinter die Ohren
	_e(k, Vector3(0, 0.835, 0.03), Vector3(0.232, 0.222, 0.206), pale, Vector3.ZERO, 16)
	for s: float in [-1.0, 1.0]:
		k.paint(dark, 0.2)
		k.push(Vector3(s * 0.108, 0.89, 0.085), Vector3(0, 0, -s * 12)).sph(Vector3(0.068, 0.135, 0.122), 12, 9).pop()
		k.push(Vector3(s * 0.112, 0.99, -0.045), Vector3(0, 0, -s * 10)).sph(Vector3(0.062, 0.085, 0.14), 10, 7).pop()
		_e(k, Vector3(s * 0.188, 1.0, -0.02), Vector3(0.062, 0.066, 0.036), dark, Vector3(0, 0, -s * 20), 10)
		_e(k, Vector3(s * 0.19, 1.002, 0.006), Vector3(0.036, 0.04, 0.02), pale, Vector3(0, 0, -s * 20), 8)
		# freche Augenbrauen
		k.paint(pale, 0.2).push(Vector3(s * 0.098, 0.944, 0.226), Vector3(-14, 0, -s * 20)).rbox(Vector3(0.072, 0.016, 0.018), 0.006, 1).pop()
	_e(k, Vector3(0, 0.77, 0.185), Vector3(0.078, 0.058, 0.082), pale, Vector3.ZERO, 11)
	_e(k, Vector3(0, 0.802, 0.262), Vector3(0.034, 0.025, 0.02), Color("2a2430"), Vector3.ZERO, 8)
	o["rascal"] = k


## Kameramast. Der Kopf ist ein eigenes Teil, denn er schwenkt.
static func _cam(o: Dictionary) -> void:
	var k := MeshKit.new()
	var post := Color("4f7d74")
	k.paint(Color("e9e1cf"), 0.2).push(Vector3(0, 0, 0)).lathe([Vector2(0.27, 0), Vector2(0.26, 0.09), Vector2(0.15, 0.15), Vector2(0, 0.15)], 14).pop()
	k.paint(post, 0.4).push(Vector3(0, 0.12, 0)).lathe([Vector2(0.1, 0), Vector2(0.066, 0.12), Vector2(0.055, 2.45), Vector2(0.085, 2.5), Vector2(0.085, 2.58), Vector2(0, 2.6)], 11).pop()
	k.paint(Color("f3b73f"), 0.4).push(Vector3(0, 1.62, 0.075)).rbox(Vector3(0.44, 0.44, 0.05), 0.07, 2).pop()
	k.paint(Color("fffaf0"), 0.3).push(Vector3(0, 1.62, 0.105)).sph(Vector3(0.15, 0.1, 0.014), 16, 6).pop()
	k.paint(Color("4a78c4"), 0.4).push(Vector3(0, 1.62, 0.118)).sph(Vector3(0.068, 0.068, 0.012), 12, 5).pop()
	k.paint(Color("201a28"), 0.6).push(Vector3(0, 1.62, 0.128)).sph(Vector3(0.034, 0.034, 0.01), 9, 5).pop()
	o["deco_cam"] = k
	k = MeshKit.new()
	k.paint(post.darkened(0.2), 0.4).push(Vector3(0, -0.2, 0)).cyl(0.045, 0.16, 0.01, 9).pop()
	k.paint(Color("fbf5ea"), 0.4).push(Vector3(0, 0.06, 0.02), Vector3(16, 0, 0)).rbox(Vector3(0.34, 0.3, 0.6), 0.09, 3).pop()
	k.paint(Color("7a63c9"), 0.4).push(Vector3(0, 0.235, 0.03), Vector3(16, 0, 0)).rbox(Vector3(0.4, 0.05, 0.72), 0.025, 2).pop()
	k.paint(Color("3a2f55"), 0.6).push(Vector3(0, -0.028, 0.32), Vector3(106, 0, 0)).cyl(0.125, 0.12, 0.02, 16).pop()
	k.paint(Color("6fb6ea"), 0.9, 0.25).push(Vector3(0, -0.062, 0.438), Vector3(106, 0, 0)).sph(Vector3(0.095, 0.035, 0.095), 14, 7).pop()
	k.paint(Color("ff4d4d"), 0.5, 1.4).push(Vector3(0.105, 0.125, 0.32)).ball(0.03, 8).pop()
	o["cam_head"] = k
