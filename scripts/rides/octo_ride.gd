class_name OctoRide
extends Ride
## Krakenarme: Arme heben und senken sich, die Schalen drehen sich mit.

const CNT := 6
var _body: Node3D
var _arms: Array[Node3D] = []
var _cups: Array[Node3D] = []
var _angle := 0.0
var _twist := PackedFloat32Array()
var _col: Node3D


func _build() -> void:
	cam_off = Vector3(0, 1.12, 0.05)
	steer = "Links oder rechts drücken: Schale drehen"
	part("octo_base")
	_body = Node3D.new()
	_body.position = Vector3(0, 0, -1.0)
	add_child(_body)
	part("octo_body", _body)
	for i in CNT:
		var a := Node3D.new()
		a.position.y = 1.95
		_body.add_child(a)
		part("octo_arm", a)
		_arms.push_back(a)
		var c := Node3D.new()
		add_child(c)
		part("octo_cup%d" % (i % 3), c)
		_cups.push_back(c)
		_twist.push_back(0.0)
		for x: float in [-0.23, 0.23]:
			seat(c, Vector3(x, -0.37, -0.12))
	_place()


func _upgrade_parts() -> void:
	if level > 1:
		_col = _column(Vector3(0, 0.1, -1.0), 2.2)


## Super: weite Arme, der Krake wippt. Mega: Er springt tanzend hoch, und die Schalen schlagen Saltos.
func _place() -> void:
	_body.position.y = pw * _by(0.0, 0.2, 0.45) * (1.0 + 0.3 * sin(Game.gtime * 0.6))
	_stretch(_col, _body.position.y)
	_body.basis = Basis(Vector3(cos(Game.gtime * 0.4), 0, sin(Game.gtime * 0.4)), pw * _by(0.0, 0.01, 0.02)) * Basis(Vector3.UP, _angle)
	for i in CNT:
		var a := TAU * i / CNT
		var lift := lerpf(-0.36, _by(0.16, 0.2, 0.24) + sin(_angle + i * TAU / 3.0) * _by(0.26, 0.3, 0.34), pw)
		_arms[i].basis = Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -lift)
		var b := Basis(Vector3.UP, _angle + a + PI * 0.5 + _twist[i]) * Basis(Vector3.RIGHT, pw * 0.12)
		_cups[i].transform = Transform3D(b, _body.transform * _arms[i].transform * Vector3(0, 0.15, 2.9))


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_angle += dt * _by(0.75, 0.81, 0.87) * pw
	for i in CNT:
		var mine := player_seat / 2 == i and player_seat >= 0
		for g in 2:
			mine = mine or (riders[i * 2 + g] != null and riders[i * 2 + g].is_player)
		_twist[i] += dt * pw * (-drive.x * 1.4 if mine else sin(Game.gtime * 0.6 + i * 2.0) * 0.35)
	arms_up = pw > 0.9 and fmod(run_t, 5.0) > 3.0
	_place()


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_place()
