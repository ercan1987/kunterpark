class_name LostGuide
extends Node3D
## Zeigt, wo das verlorene Kind ist, und im Besuchermodus den Weg zu den Eltern.

var park: Park
var _mark: Sprite3D
var _ring: MeshInstance3D
var _arrow: MeshInstance3D


func _init(p: Park) -> void:
	park = p


func _ready() -> void:
	_mark = Sprite3D.new()
	_mark.texture = Catalog.icon("cry")
	_mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_mark.no_depth_test = true
	_mark.render_priority = 5
	_mark.pixel_size = 0.011
	add_child(_mark)
	_ring = MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.72
	t.outer_radius = 0.86
	t.rings = 28
	t.ring_segments = 6
	_ring.mesh = t
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("ffd23f")
	m.emission_enabled = true
	m.emission = Color("ffb300")
	m.emission_energy_multiplier = 0.6
	_ring.material_override = m
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ring)
	_arrow = MeshInstance3D.new()
	_arrow.mesh = load("res://assets/meshes/guide_arrow.res")
	_arrow.material_override = _mat()
	add_child(_arrow)


func _process(_dt: float) -> void:
	var f := park.crowd.lost
	var on := f != null and f.lost != null and f.stage != "run"
	visible = on
	if not on:
		return
	var k := f.lost
	var hop := sin(Time.get_ticks_msec() * 0.004)
	_mark.visible = f.stage == "cry"
	var cam := get_viewport().get_camera_3d()
	var near := clampf(cam.global_position.distance_to(k.pos) / 16.0, 0.2, 1.6) if cam else 1.0
	_mark.scale = Vector3.ONE * near
	_mark.position = k.pos + Vector3.UP * (1.7 + near * 0.8 + hop * 0.14)
	_ring.visible = f.stage == "cry" or f.helper == "player"
	var at: Vector3 = f.parent().pos if f.helper == "player" else k.pos
	_ring.position = at + Vector3.UP * 0.06
	_ring.scale = Vector3.ONE * (1.0 + hop * 0.12)
	var p := park.crowd.player
	_arrow.visible = p != null and (f.stage == "cry" or f.helper == "player") and p.pos.distance_to(at) > 3.0
	if _arrow.visible:
		var d := at - p.pos
		d.y = 0.0
		d = d.normalized()
		_arrow.position = p.pos + d * 1.35 + Vector3.UP * (0.5 + hop * 0.06)
		_arrow.rotation = Vector3(0, atan2(d.x, d.z), 0)


static func _mat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/toy.gdshader")
	return m
