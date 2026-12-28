class_name PalView
extends SubViewportContainer
## Dreht eine Sammelfigur im eigenen kleinen Studio.

var _node: Node3D
var _spin := 0.0
var _born := 0.0


func _init(i: int, px: Vector2) -> void:
	stretch = true
	custom_minimum_size = px
	size = px
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := SubViewport.new()
	v.own_world_3d = true
	v.transparent_bg = true
	v.msaa_3d = Viewport.MSAA_4X
	add_child(v)
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color(0, 0, 0, 0)
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color("d5e2fa")
	e.environment.ambient_light_energy = 0.1
	v.add_child(e)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-34, 30, 0)
	sun.light_color = Color("fff0dc")
	sun.light_energy = 0.66
	v.add_child(sun)
	var c := Camera3D.new()
	c.fov = 28
	v.add_child(c)
	c.look_at_from_position(Vector3(0, 0.95, 3.35), Vector3(0, 0.62, 0))
	_node = Node3D.new()
	v.add_child(_node)
	var m := MeshInstance3D.new()
	m.mesh = Catalog.mesh("pal_%02d" % i)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/toy.gdshader")
	m.material_override = mat
	_node.add_child(m)


func _process(dt: float) -> void:
	_born += dt
	_spin += dt * 1.1
	_node.rotation.y = sin(_spin) * 0.75 + (1.0 - minf(1.0, _born * 1.4)) * TAU
	_node.scale = Vector3.ONE * lerpf(0.2, 1.0, minf(1.0, _born * 3.0)) * (1.0 + 0.18 * maxf(0.0, 1.0 - absf(_born - 0.4) * 5.0))
	_node.position.y = absf(sin(_spin * 2.4)) * 0.05
