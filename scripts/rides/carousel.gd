class_name Carousel
extends Ride

var _spin: Node3D
var _animals: Array[Node3D] = []
var _angle := 0.0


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


func _move(dt: float) -> void:
	_angle += dt * 1.05 * pw
	_spin.rotation.y = _angle
	for i in _animals.size():
		_animals[i].position.y = 0.95 + (sin(_angle * 3.0 + i * 2.1) * 0.28 + 0.12) * pw
	arms_up = false
