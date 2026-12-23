class_name BalloonRide
extends Ride
## Ballonreise: kleine Heißluftballons steigen auf und neigen sich beim Kreisen.

const LOW := 3.18
const HIGH := 5.45
var _top: Node3D
var _cars: Array[Node3D] = []
var _angle := 0.0
var _col: Node3D


func _build() -> void:
	cam_off = Vector3(0, 1.1, 0.25)
	part("balloons_base")
	_top = Node3D.new()
	add_child(_top)
	part("balloons_top", _top)
	for i in 6:
		var n := Node3D.new()
		add_child(n)
		part("balloons_car%d" % (i % 3), n)
		_cars.push_back(n)
		for x: float in [-0.2, 0.2]:
			seat(n, Vector3(x, -2.85, 0.0))
	_place()


func pose_of(i: int) -> int:
	return 9 if arms_up and i % 3 == 0 else 0


func _upgrade_parts() -> void:
	if level > 1:
		_col = _column(Vector3(0, 6.2, -1.0), 0.8)


## Super: höher, Körbe drehen sich. Mega: Die Ballons sausen auf 9 Meter, tauchen ab und wirbeln.
func _place() -> void:
	var y := lerpf(LOW, HIGH + _by(0.0, 1.6, 4.4), pw) + pw * _by(0.0, 0.5, 1.6) * sin(Game.gtime * 0.9)
	_top.position = Vector3(0, y, -1.0)
	_stretch(_col, y - 6.0 if y > 6.2 else 0.0)
	_top.basis = Basis(Vector3(cos(Game.gtime * 0.35), 0, sin(Game.gtime * 0.35)), _by(0.2, 0.28, 0.38) * pw) * Basis(Vector3.UP, _angle)
	for i in 6:
		var a := TAU * i / 6.0
		var p := _top.transform * Vector3(sin(a) * 2.75, 0.2, cos(a) * 2.75)
		p.y += pw * _by(0.0, 0.3, 0.9) * sin(Game.gtime * 2.1 + i * TAU / 3.0)
		var swing := _by(0.2, 0.4, 0.7) * pw
		_cars[i].transform = Transform3D(Basis(Vector3.UP, _angle + a) * Basis(Vector3.RIGHT, -swing) * Basis(Vector3.UP, _angle * _by(0.0, 1.5, 3.0)), p)


func _run(dt: float) -> void:
	pw = _ease(5.0)
	_angle += dt * _by(0.85, 1.2, 1.6) * pw
	arms_up = pw > 0.8
	_place()


func _idle(dt: float) -> void:
	if pw > 0.0:
		pw = move_toward(pw, 0.0, dt * 0.5)
		_place()
