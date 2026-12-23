class_name DiscoRide
extends Ride
## Pinguin-Disco: große Scheibe, vier Drehkreuze darauf, darauf wieder drehende Sitze.

var _plate: Node3D
var _cross: Array[Node3D] = []
var _cars: Array[Node3D] = []
var _angle := 0.0
var _col: Node3D


func _build() -> void:
	cam_off = Vector3(0, 1.1, 0.0)
	part("disco_base")
	_plate = Node3D.new()
	_plate.position = Vector3(0, 0.2, -1.0)
	add_child(_plate)
	part("disco_plate", _plate)
	for i in 4:
		var a := TAU * i / 4.0 + 0.785
		var c := Node3D.new()
		c.position = Vector3(sin(a) * 2.3, 0.13, cos(a) * 2.3)
		_plate.add_child(c)
		part("disco_cross", c)
		_cross.push_back(c)
		for j in 4:
			var b := TAU * j / 4.0
			var n := Node3D.new()
			n.position = Vector3(sin(b) * 0.85, 0.02, cos(b) * 0.85)
			n.rotation.y = b + PI * 0.5
			c.add_child(n)
			part("disco_car%d" % (j % 2), n)
			_cars.push_back(n)
			seat(n, Vector3(0, 0.27, -0.06))


func _upgrade_parts() -> void:
	if level > 1:
		_col = _column(Vector3(0, 0.15, -1.0), 2.2)


## Super: Tanzfläche hebt und neigt sich. Mega: hoch in die Luft, steil gekippt, Kreuze fliegen auseinander.
func _turn(dt: float) -> void:
	_angle += dt * pw * (1.0 + 0.5 * sin(Game.gtime * 0.5)) * _by(1.0, 1.35, 1.6)
	var h := smoothstep(0.1, 1.0, pw) * _by(0.0, 1.1, 2.9)
	_plate.position.y = 0.2 + h
	_stretch(_col, h)
	_plate.basis = Basis(Vector3(cos(Game.gtime * 0.7), 0, sin(Game.gtime * 0.7)), pw * _by(0.0, 0.2, 0.42)) * Basis(Vector3.UP, _angle)
	for i in 4:
		_cross[i].rotation.y -= dt * pw * (2.6 + 1.2 * sin(Game.gtime * 0.8 + i)) * _by(1.0, 1.25, 1.5)
		_cross[i].position.y = 0.13 + pw * _by(0.0, 0.0, 0.7) * (1.0 + sin(Game.gtime * 2.6 + i * PI * 0.5))


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_turn(dt)
	for i in _cars.size():
		_cars[i].rotation.y = TAU * (i % 4) / 4.0 + PI * 0.5 + pw * sin(Game.gtime * 2.3 + i * 1.3) * 0.9
	arms_up = pw > 0.9 and fmod(run_t, 4.0) > 2.2


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.7)
	if pw > 0.0:
		_turn(dt)
