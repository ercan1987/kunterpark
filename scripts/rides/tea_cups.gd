class_name TeaCups
extends Ride

var _plate: Node3D
var _cups: Array[Node3D] = []
var _angle := 0.0


func _build() -> void:
	cam_off = Vector3(0, 1.1, -0.1)
	part("cups_base")
	_plate = Node3D.new()
	_plate.position = Vector3(0, 0, -1.0)
	add_child(_plate)
	part("cups_plate", _plate)
	for i in 6:
		var a := TAU * i / 6.0
		var c := Node3D.new()
		c.position = Vector3(sin(a) * 2.4, 0.32, cos(a) * 2.4)
		_plate.add_child(c)
		part("cups_cup%d" % (i % 3), c)
		_cups.push_back(c)
		for j in 3:
			var b := TAU * j / 3.0
			seat(c, Vector3(sin(b) * 0.5, 0.12, cos(b) * 0.5), b + PI)


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_turn(dt)
	arms_up = pw > 0.9 and fmod(run_t, 5.0) > 3.2


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.7)
	_turn(dt)


func _turn(dt: float) -> void:
	_angle += dt * 0.95 * pw
	_plate.rotation.y = _angle
	for i in _cups.size():
		_cups[i].rotation.y -= dt * pw * (2.3 + sin(Game.gtime * 0.7 + i * 1.7) * 1.5)
