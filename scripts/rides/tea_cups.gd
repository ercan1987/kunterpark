class_name TeaCups
extends Ride

var _plate: Node3D
var _cups: Array[Node3D] = []
var _angle := 0.0
var _pist: Array[Node3D] = []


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


func _upgrade_parts() -> void:
	_pist.clear()
	if level > 1:
		for c in _cups:
			var n := _column(Vector3(c.position.x, 0.3, c.position.z), 0.8)
			n.reparent(_plate, false)
			_pist.push_back(n)
	if _cups.size() > 0:
		_turn(0.0)


## Super: Teller kippelt, Tassen hüpfen. Mega: Tassen schießen auf Kolben hoch und wirbeln.
func _turn(dt: float) -> void:
	_angle += dt * _by(0.95, 1.35, 1.7) * pw
	_plate.basis = Basis(Vector3(cos(Game.gtime), 0, sin(Game.gtime)), pw * _by(0.0, 0.07, 0.12)) * Basis(Vector3.UP, _angle)
	for i in _cups.size():
		_cups[i].rotation.y -= dt * pw * (2.3 + sin(Game.gtime * 0.7 + i * 1.7) * 1.5) * _by(1.0, 1.5, 2.0)
		var h := pw * _by(0.0, 0.6, 1.9) * (0.5 + 0.5 * sin(Game.gtime * _by(1.0, 1.9, 1.7) + i * TAU / 3.0))
		_cups[i].position.y = 0.32 + h
		_cups[i].rotation.x = pw * _by(0.0, 0.08, 0.28) * sin(Game.gtime * 1.7 + i)
		if i < _pist.size():
			_stretch(_pist[i], h)


