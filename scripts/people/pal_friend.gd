class_name PalFriend
extends Node3D
## Die Lieblingsfigur aus der Sammlung hüpft neben der eigenen Figur her.

var park: Park
var _mesh := MeshInstance3D.new()
var _is := -1
var _hop := 0.0


func _init(p: Park) -> void:
	park = p


func _ready() -> void:
	_mesh.material_override = park.world.toy
	_mesh.scale = Vector3.ONE * 0.42
	add_child(_mesh)
	visible = false


func _process(dt: float) -> void:
	dt *= Game.speed
	var p := park.crowd.player
	var i := int(Game.fair.get("fav", -1))
	if p == null or i < 0 or p.hidden or p.state == Guest.RIDE:
		visible = false
		return
	if i != _is:
		_is = i
		_mesh.mesh = Catalog.mesh("pal_%02d" % i)
	var to := p.pos - Vector3(sin(p.yaw + 0.9), 0, cos(p.yaw + 0.9)) * 1.0
	if not visible or position.distance_to(to) > 12.0:
		visible = true
		position = to
	var d := Vector3(to.x - position.x, 0, to.z - position.z)
	var v := clampf(d.length() * 2.6, 0.0, 9.0)
	if d.length() > 0.12:
		position += d.normalized() * minf(d.length(), v * dt)
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), minf(1.0, dt * 8.0))
		_hop += dt * (6.0 + v)
	else:
		rotation.y = lerp_angle(rotation.y, p.yaw, minf(1.0, dt * 3.0))
		_hop = lerpf(_hop, roundf(_hop / PI) * PI, minf(1.0, dt * 8.0))
	position.y = lerpf(position.y, p.pos.y, minf(1.0, dt * 6.0))
	var h := absf(sin(_hop))
	_mesh.position.y = h * 0.22
	_mesh.scale = Vector3(0.42 - h * 0.03, 0.42 + h * 0.05, 0.42 - h * 0.03)
