class_name Carousel
extends Ride

var _spin: Node3D
var _animals: Array[Node3D] = []
var _angle := 0.0
var _col: Node3D


func _build() -> void:
	cam_off = Vector3(0, 1.0, 0.55)
	part("carousel_base")
	_spin = Node3D.new()
	_spin.position = Vector3(0, 0, -1.0)
	add_child(_spin)
	part("carousel_spin", _spin)
	for i in 10:
		var a := TAU * i / 10.0
		var n := Node3D.new()
		var r := 2.75 if i % 2 == 0 else 2.55
		n.position = Vector3(sin(a) * r, 0.95, cos(a) * r)
		n.rotation.y = a + PI * 0.5
		_spin.add_child(n)
		part(["carousel_snail", "carousel_duck", "carousel_bunny"][i % 3], n)
		_animals.push_back(n)
		seat(n, Vector3(0, [0.7, 0.65, 0.6][i % 3], -0.16))


func _run(dt: float) -> void:
	pw = _ease(3.5)
	_move(dt)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt)
	_move(dt)


func _upgrade_parts() -> void:
	if level > 1:
		_col = _column(Vector3(0, 0.1, -1.0), 2.4)


## Super: das Karussell hebt ab, die Tiere galoppieren. Mega: hoch hinauf, kippt wie ein Kreisel.
func _move(dt: float) -> void:
	_angle += dt * _by(1.05, 1.6, 2.3) * pw
	var up := smoothstep(0.2, 1.0, pw) * _by(0.0, 0.9, 3.6)
	up += pw * _by(0.0, 0.25, 0.7) * sin(Game.gtime * 1.3)
	_spin.position.y = maxf(0.0, up)
	_stretch(_col, _spin.position.y)
	var tilt := pw * _by(0.0, 0.06, 0.2)
	_spin.basis = Basis(Vector3(cos(Game.gtime * 0.9), 0, sin(Game.gtime * 0.9)), tilt) * Basis(Vector3.UP, _angle)
	for i in _animals.size():
		_animals[i].position.y = 0.95 + (sin(_angle * _by(3.0, 3.0, 2.0) + i * 2.1) * _by(0.28, 0.42, 0.5) + _by(0.12, 0.3, 0.35)) * pw
		_animals[i].rotation.x = cos(_angle * _by(3.0, 3.0, 2.0) + i * 2.1) * _by(0.0, 0.22, 0.45) * pw
	arms_up = level > 1 and pw > 0.8


