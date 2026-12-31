class_name WildAir
extends Node3D
## Luft über der Wildnis: Nebel, Lichtstrahlen und Tiere, die von selbst unterwegs sind.

## [Modell, wie viele, Größe, Art im Schwimm-Shader (1 Flügel), Tempo, Ausschlag, Halbmesser der Bahn, Höhe, Bahntempo]
const FLY := {
	"jungle": [["parrot", 12, 1.5, 1, 9.0, 0.55, 26.0, 13.0, 0.10], ["butterfly", 34, 1.0, 1, 11.0, 0.40, 0.0, 1.8, 0.0]],
	"desert": [["vulture", 5, 1.7, 1, 1.2, 0.10, 20.0, 30.0, 0.06]],
	"dino": [["ptero", 11, 2.1, 1, 3.4, 0.42, 30.0, 17.0, 0.055]],
	"spuk": [["bat", 16, 1.5, 1, 6.5, 0.50, 26.0, 13.0, 0.075], ["wisp", 22, 1.0, 1, 2.0, 0.0, 0.0, 1.8, 0.0]],
	"xmas": [["sleigh", 1, 1.5, 1, 1.0, 0.0, 34.0, 26.0, 0.075], ["flake", 46, 1.0, 1, 2.0, 0.0, 0.0, 2.2, 0.0]],
	"cloud": [["swan", 8, 1.7, 1, 3.2, 0.35, 34.0, 20.0, 0.05], ["starlet", 40, 1.0, 1, 2.0, 0.0, 0.0, 1.8, 0.0]],
}
## Nebel: [Farbe, Stärke, Anzahl, Breite, Höhe, Lage y, Weg]; Strahlen: [Farbe, Anzahl]
const MIST := {"jungle": [Color("e6f5da"), 0.46, 34, 46.0, 9.0, 3.0, 34.0], "snow": [Color("f4faff"), 0.42, 30, 60.0, 11.0, 4.0, 70.0], "desert": [Color("f6d9a0"), 0.34, 26, 70.0, 7.0, 2.0, 80.0], "cloud": [Color("fff2fb"), 0.42, 34, 60.0, 12.0, 0.0, 30.0], "deep": [Color("8fd8ea"), 0.22, 20, 60.0, 14.0, 4.0, 30.0], "dino": [Color("ffd9b0"), 0.40, 30, 52.0, 10.0, 3.0, 50.0], "spuk": [Color("d9b8f0"), 0.40, 32, 54.0, 9.0, 2.0, 40.0], "xmas": [Color("ffe6dc"), 0.36, 28, 58.0, 10.0, 3.0, 55.0]}
const RAYS := {"xmas": [Color("ffdc9a"), 8], "spuk": [Color("ffcf8a"), 10], "dino": [Color("ffd79a"), 9], "jungle": [Color("fff0b4"), 15], "cloud": [Color("fff0d8"), 10]}

var _fly: Array = []
var _mist: MultiMeshInstance3D
var _rays: MultiMeshInstance3D
var _l := 0


func _ready() -> void:
	var isle := Game.isle
	for e: Array in FLY.get(isle, []):
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/swim.gdshader")
		m.set_shader_parameter("kind", e[3])
		m.set_shader_parameter("speed", e[4])
		m.set_shader_parameter("size", e[5])
		var mi := _multi(Catalog.mesh("wild_%s_%s" % [isle, e[0]]), m, e[1])
		for i in int(e[1]):
			mi.multimesh.set_instance_custom_data(i, Color(fposmod(i * 0.37, 1.0), 0, 0, 0))
			if e[0] == "butterfly":
				mi.multimesh.set_instance_color(i, [Color("4aa8ff"), Color("ff8a3a"), Color("ffe14a"), Color("ff6ab0"), Color("8affc0")][i % 5])
		_fly.push_back([e, mi.multimesh])
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	if MIST.has(isle):
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/mist.gdshader")
		m.set_shader_parameter("tint", MIST[isle][0])
		m.set_shader_parameter("strength", MIST[isle][1])
		_mist = _multi(q, m, MIST[isle][2])
	if RAYS.has(isle):
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/ray.gdshader")
		m.set_shader_parameter("tint", RAYS[isle][0])
		_rays = _multi(q, m, RAYS[isle][1])


func _multi(mesh: Mesh, mat: Material, n: int) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = n
	for i in n:
		mm.set_instance_color(i, Color.WHITE)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-280, -20, -360), Vector3(560, 160, 600))
	add_child(mi)
	return mi


func detail(q: int) -> void:
	if _mist:
		_mist.multimesh.visible_instance_count = -1 if q > 1 else [0, _mist.multimesh.instance_count / 3][q]
	if _rays:
		_rays.visible = q > 1


func settle(l: int) -> void:
	_l = l
	var g := Island.GROW[l] * 2.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	if _mist:
		var e: Array = MIST[Game.isle]
		for i in int(e[2]):                    # vor allem am Rand und in der Ferne, über dem Park bleibt es klar
			var a := i * 2.4
			var r := lerpf(58.0, 125.0, fposmod(i * 0.618, 1.0)) + g
			var p := Vector3(cos(a) * r, float(e[5]) + rng.randf_range(-1.0, 6.0), sin(a) * r * 0.95 - 12.0 - g * 0.5)
			if p.z > 40.0:
				p.z = 120.0 + rng.randf() * 50.0
			_mist.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(float(e[3]) * rng.randf_range(0.7, 1.4), float(e[4]) * rng.randf_range(0.7, 1.5), 1.0)), p))
			_mist.multimesh.set_instance_custom_data(i, Color(rng.randf(), rng.randf_range(0.008, 0.016), e[6], 0))
	if _rays:
		for i in _rays.multimesh.instance_count:
			var a := i * 2.4
			var r := lerpf(30.0, 66.0, fposmod(i * 0.618, 1.0)) + g
			_rays.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(rng.randf_range(3.0, 8.0), rng.randf_range(26.0, 40.0), 1.0)), Vector3(cos(a) * r, 0.0, sin(a) * r - 10.0 - g * 0.5)))


func _process(_dt: float) -> void:
	var t := Game.gtime
	var g := Island.GROW[_l] * 2.0
	for f: Array in _fly:
		var e: Array = f[0]
		var mm: MultiMesh = f[1]
		for i in mm.instance_count:
			var p: Vector3
			var q: Vector3
			if e[0] in ["butterfly", "starlet", "wisp", "flake"]:   # flattern im Zickzack über den Blumen
				var home := Vector3(cos(i * 2.4) * (8.0 + i * 1.1), 0, sin(i * 2.4) * (8.0 + i * 1.1))
				p = home + _flit(t * 0.55 + i * 3.7)
				q = home + _flit(t * 0.55 + i * 3.7 - 0.05)
			else:
				var grp := i / 4
				var w: float = float(e[8]) * (1.0 if grp % 2 == 0 else -1.0)
				var off := Vector3(sin(i * 4.1), sin(i * 2.7) * 0.6, cos(i * 3.3)) * 2.6
				var r: float = float(e[6]) + grp * 13.0 + g * 0.6
				p = _loop(t * w + grp * 2.2 - (i % 4) * 0.035 * signf(w), r, float(e[7]) + grp * 2.5, grp) + off
				q = _loop(t * w + grp * 2.2 - (i % 4) * 0.035 * signf(w) - 0.02 * signf(w), r, float(e[7]) + grp * 2.5, grp) + off
			if e[0] == "wisp":                   # Gespenster bleiben aufrecht
				q.y = p.y
			if (p - q).length_squared() > 0.000001:
				mm.set_instance_transform(i, Transform3D(Basis.looking_at(q - p, Vector3.UP).scaled_local(Vector3.ONE * float(e[2]) * (0.86 + 0.07 * (i % 5))), p))


func _flit(a: float) -> Vector3:
	return Vector3(sin(a) * 4.0 + sin(a * 2.7) * 1.6, 1.8 + sin(a * 3.1) * 0.7 + sin(a * 7.3) * 0.22, cos(a * 0.9) * 4.0 + cos(a * 2.3) * 1.6)


func _loop(a: float, r: float, h: float, n: int) -> Vector3:
	return Vector3(cos(a + n) * r + sin(a * 2.3 + n * 1.3) * r * 0.22, h + sin(a * 3.1 + n) * 2.2, sin(a + n) * r * 0.85 + cos(a * 1.7 + n) * r * 0.20 - 8.0)
