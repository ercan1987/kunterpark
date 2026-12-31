class_name VolcanoRide
extends Ride
## Vulkan-Katapult: Eine Kugel wippt an Gummiseilen über dem Krater.

const SIT := 2.45
const MID := 5.9
var _ball: Node3D
var _ropes: Array[Node3D] = []
var _boomed := false


func _build() -> void:
	cam_off = Vector3(0, 1.26, -0.32)
	cam_tilt = -0.38
	nods = true
	part("volcano_base")
	_ball = Node3D.new()
	add_child(_ball)
	part("volcano_ball", _ball)
	for i in 2:
		var h := Node3D.new()
		h.rotation.y = PI * i
		_ball.add_child(h)
		for x: float in [-0.26, 0.26]:
			seat(h, Vector3(x, -0.4, 0.34))
		var r := Node3D.new()
		add_child(r)
		part("volcano_rope", r)
		_ropes.push_back(r)
	_place(SIT, 0.0)


func _place(y: float, turn: float, flip := 0.0) -> void:
	_ball.position = Vector3(0, y, -1.4)
	_ball.rotation = Vector3(flip, turn, 0.0)
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var from := Vector3(s * 4.4, 9.2, -1.4)
		var d := Vector3(s * 1.0, y, -1.4) - from
		var u := d.normalized()
		var x := Vector3.BACK.cross(u)
		_ropes[i].transform = Transform3D(Basis(x, d, x.cross(u)), from)


func _start() -> void:
	_boomed = false


func _run(_dt: float) -> void:
	if run_t < 2.0:
		_place(SIT, 0.0)
		return
	if not _boomed:
		_boomed = true
		Sfx.at("boom", global_position, 0.3, 1.2)
		Sfx.at("scream" if rider_count() > 3 else "woo", global_position, 0.6)
		Fx.burst(park, global_transform * Vector3(0, 2.3, -1.4), "lava", 1.0)
	var t := run_t - 2.0
	var home := smoothstep(duration - 4.0, duration - 0.3, run_t)
	var mid := _by(5.4, 5.8, 6.2)
	var y := mid - (mid - SIT) * exp(-t * 0.28) * cos(t * 0.95)
	_place(lerpf(y, SIT, home), TAU * smoothstep(0.0, duration - 3.0, t))
	arms_up = t < 9.0


func _idle(_dt: float) -> void:
	if state == LOAD:
		_place(SIT, 0.0)
