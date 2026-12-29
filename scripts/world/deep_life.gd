class_name DeepLife
extends Node3D
## Was in der Unterwasserwelt von allein unterwegs ist: Fischschwärme, Wale, Rochen, Schildkröten, Quallen, Luftblasen und Sonnenstrahlen.

## [Modell, wie viele, Größe, Bewegungsart, Tempo der Flossen, Ausschlag]
const KINDS := [["fish0", 14, 0.95, 0, 7.0, 0.10], ["fish1", 16, 0.95, 0, 6.0, 0.08], ["fish2", 12, 0.85, 0, 6.5, 0.09], ["fish3", 34, 0.62, 0, 9.0, 0.10],
	["manta", 3, 3.4, 1, 1.7, 0.34], ["turtle", 4, 1.5, 1, 1.9, 0.20], ["jelly", 9, 1.1, 2, 1.8, 0.0], ["whale", 2, 22.0, 3, 0.8, 0.035]]
var _mm: Array[MultiMesh] = []
var _rays: MultiMeshInstance3D
var _bubbles: MultiMeshInstance3D
var land := 0


func _ready() -> void:
	for e: Array in KINDS:
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/swim.gdshader")
		m.set_shader_parameter("kind", e[3])
		m.set_shader_parameter("speed", e[4])
		m.set_shader_parameter("size", e[5])
		var mm := _multi(Catalog.mesh("deep_" + e[0]), m, e[1])
		for i in int(e[1]):
			mm.multimesh.set_instance_custom_data(i, Color(fposmod(i * 0.37, 1.0), 0, 0, 0))
		_mm.push_back(mm.multimesh)
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	var bm := ShaderMaterial.new()
	bm.shader = preload("res://shaders/rising.gdshader")
	_bubbles = _multi(q, bm, 210)
	var rm := ShaderMaterial.new()
	rm.shader = preload("res://shaders/ray.gdshader")
	_rays = _multi(q, rm, 13)
	settle(0)


func _multi(mesh: Mesh, mat: Material, n: int) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true                       # sonst zeichnet die einfache Grafik alles schwarz
	mm.mesh = mesh
	mm.instance_count = n
	for i in n:
		mm.set_instance_color(i, Color.WHITE)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-280, -20, -360), Vector3(560, 140, 600))
	add_child(mi)
	return mi


## Blasenquellen und Strahlen passend zur Größe des Landes verteilen
func settle(l: int) -> void:
	land = l
	var g := Island.GROW[l] * 2.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 210:                          # je sieben Blasen teilen sich eine Quelle
		if i % 7 == 0:
			rng.seed = 100 + i
		var spot := RandomNumberGenerator.new()
		spot.seed = 900 + i / 7
		var p := Vector3(spot.randf_range(-64.0 - g, 64.0 + g), -0.2, spot.randf_range(-62.0 - g * 2.0, 92.0))
		_bubbles.multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, p + Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5))))
		_bubbles.multimesh.set_instance_custom_data(i, Color(rng.randf(), rng.randf_range(12.0, 26.0), rng.randf_range(0.05, 0.10), rng.randf_range(0.16, 0.55)))
	for i in 13:
		var a := i * 2.4
		var r := (16.0 + 9.5 * i) * (1.0 + g / 90.0)
		_rays.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(rng.randf_range(5.0, 11.0), rng.randf_range(38.0, 56.0), 1.0)), Vector3(cos(a) * r * 0.62, 0.0, sin(a) * r * 0.7 - 8.0 - g * 0.5)))


func _process(_dt: float) -> void:
	_rays.visible = Look.level > 0
	var t := Game.gtime
	var g := Island.GROW[land] * 2.0
	for k in KINDS.size():
		var e: Array = KINDS[k]
		var mm := _mm[k]
		for i in mm.instance_count:
			var p: Vector3
			var q: Vector3
			match str(e[0]):
				"manta":
					p = _loop(t * 0.055 + i * 2.1, 52.0 + g + i * 9.0, 17.0 + i * 3.5, i)
					q = _loop(t * 0.055 + i * 2.1 + 0.03, 52.0 + g + i * 9.0, 17.0 + i * 3.5, i)
				"turtle":
					p = _loop(-t * 0.038 + i * 1.7, 34.0 + g * 0.6 + i * 10.0, 12.0 + i * 1.8, i + 3)
					q = _loop(-t * 0.038 + i * 1.7 - 0.03, 34.0 + g * 0.6 + i * 10.0, 12.0 + i * 1.8, i + 3)
				"whale":
					p = _loop(t * 0.016 * (1.0 if i == 0 else -1.0) + i * 3.6, 105.0 + g + i * 26.0, 34.0 + i * 11.0, i + 6)
					q = _loop((t + 2.0) * 0.016 * (1.0 if i == 0 else -1.0) + i * 3.6, 105.0 + g + i * 26.0, 34.0 + i * 11.0, i + 6)
				"jelly":
					var a := i * 2.4 + t * 0.012
					var r := 20.0 + i * 7.0 + g * 0.6
					p = Vector3(cos(a) * r, 11.0 + (i % 4) * 2.6 + sin(t * 0.35 + i * 1.9) * 1.8, sin(a) * r - 8.0)
					mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, i).scaled(Vector3.ONE * float(e[2]) * (0.8 + 0.12 * (i % 4))), p))
					continue
				_:                                     # Schwarm: alle folgen derselben Bahn, jeder ein wenig daneben
					var lag := i * 0.021 * (1.0 if k < 3 else 0.55)
					var off := Vector3(sin(i * 4.1 + k), sin(i * 2.7) * 0.7, cos(i * 3.3 + k)) * (1.5 if k < 3 else 1.9)
					var w: float = 0.085 * float([1.0, -0.8, 0.9, -1.15][k])
					var r := 30.0 + k * 9.0 + g * 0.5
					p = _loop((t * w + k * 1.6) - lag * signf(w), r, 13.0 + k * 1.7, k * 2) + off + Vector3(0, sin(t * 1.3 + i) * 0.25, 0)
					q = _loop((t * w + k * 1.6) - lag * signf(w) + 0.02 * signf(w), r, 13.0 + k * 1.7, k * 2) + off + Vector3(0, sin(t * 1.3 + i) * 0.25, 0)
			mm.set_instance_transform(i, Transform3D(Basis.looking_at(p - q, Vector3.UP).scaled_local(Vector3.ONE * float(e[2]) * (0.86 + 0.07 * (i % 5))), p))


## Geschlungene Bahn über dem Park
func _loop(a: float, r: float, h: float, n: int) -> Vector3:
	return Vector3(cos(a + n) * r + sin(a * 2.3 + n * 1.3) * r * 0.22, h + sin(a * 3.1 + n) * 2.2, sin(a + n) * r * 0.85 + cos(a * 1.7 + n) * r * 0.20 - 8.0)
