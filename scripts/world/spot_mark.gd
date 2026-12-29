class_name SpotMark
extends Node3D
## Zeigt eine Stelle im Park: ein Ring am Boden und ein hüpfender Pfeil darüber. Läuft mit, wenn sich das Ziel bewegt.

static var _now: SpotMark
var _at: Variant
var _arrow: Sprite3D
var _ring: MeshInstance3D
var _t := 0.0
var _life := 9.0
var _up := 2.0


## Wo ist das gerade? null, wenn es sich erledigt hat. Erlaubt: Ort, Bauwerk, Figur mit pos, Funktion.
static func place(at: Variant) -> Variant:
	if at is Callable:
		return place((at as Callable).call()) if (at as Callable).is_valid() else null
	if at is Vector3:
		return at
	if at is Object and is_instance_valid(at):
		if at is Node3D:
			return (at as Node3D).global_position
		var p: Variant = (at as Object).get("pos")
		return p if p is Vector3 and not bool((at as Object).get("gone")) else null
	return null


static func put(park: Park, at: Variant) -> void:
	if _now != null and is_instance_valid(_now):
		_now.queue_free()
	_now = SpotMark.new()
	_now._at = at if at is Building or not at is Callable else place(at)
	park.add_child(_now)


func _ready() -> void:
	_arrow = Sprite3D.new()
	_arrow.texture = Catalog.icon("point")
	_arrow.pixel_size = 0.085 / _arrow.texture.get_width()
	_arrow.fixed_size = true
	_arrow.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_arrow.no_depth_test = true
	_arrow.render_priority = 5
	add_child(_arrow)
	_ring = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.88
	tm.outer_radius = 1.0
	tm.rings = 48
	tm.ring_segments = 6
	_ring.mesh = tm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("ffd23e")
	m.no_depth_test = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring.material_override = m
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ring)
	if _at is Building:
		var b := _at as Building
		_up = float(b.def.h) + 0.8
		_ring.scale = Vector3.ONE * (maxf(b.size.x, b.size.y) * 1.15 + 0.4)
	_process(0.0)


func _process(dt: float) -> void:
	_t += dt
	var p: Variant = place(_at)
	if p == null or _t > _life:
		queue_free()
		return
	position = p
	_arrow.position.y = _up + absf(sin(_t * 3.6)) * 0.9
	var a := minf(1.0, (_life - _t) * 2.0)
	_arrow.modulate.a = a
	(_ring.material_override as StandardMaterial3D).albedo_color.a = a * (0.65 + 0.35 * sin(_t * 5.0))
	_ring.position.y = 0.14
