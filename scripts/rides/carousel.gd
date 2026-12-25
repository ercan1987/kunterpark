class_name Carousel
extends Ride

var _spin: Node3D
var _animals: Array[Node3D] = []
var _angle := 0.0
var _col: Node3D
var _look: MeshInstance3D


func _build() -> void:
	cam_off = Vector3(0, 1.0, 0.55)
	part("carousel_base")
	_spin = Node3D.new()
	_spin.position = Vector3(0, 0, -1.0)
	add_child(_spin)
	_look = part("carousel_spin", _spin)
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
	if Look.film:
		_look.mesh = Catalog.mesh("carousel_spin" + ["", "2", "3"][level - 1])
	if level > 1:
		_col = _column(Vector3(0, 0.1, -1.0), 2.4)


## Umbauten: Das Karussell hebt sich sanft ein Stück an.
func _move(dt: float) -> void:
	_angle += dt * _by(0.85, 0.92, 1.0) * pw
	var up := smoothstep(0.2, 1.0, pw) * _by(0.0, 0.5, 1.2)
	up += pw * _by(0.0, 0.0, 0.12) * sin(Game.gtime * 0.7)
	_spin.position.y = maxf(0.0, up)
	_stretch(_col, _spin.position.y)
	var tilt := pw * _by(0.0, 0.0, 0.025)
	_spin.basis = Basis(Vector3(cos(Game.gtime * 0.4), 0, sin(Game.gtime * 0.4)), tilt) * Basis(Vector3.UP, _angle)
	for i in _animals.size():
		_animals[i].position.y = 0.95 + (sin(_angle * 2.4 + i * 2.1) * _by(0.22, 0.25, 0.28) + _by(0.1, 0.12, 0.14)) * pw
		_animals[i].rotation.x = cos(_angle * 2.4 + i * 2.1) * _by(0.0, 0.05, 0.08) * pw
	arms_up = false


