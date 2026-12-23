class_name SpaceRide
extends Ride
## Weltraumrad: Raketen kreisen flach, dann neigt sich das ganze Rad sanft.

const CNT := 10
var _wheel: Node3D
var _arm: Node3D
var _rockets: Array[Node3D] = []
var _angle := 0.0
var _up := 0.0


func _build() -> void:
	cam_off = Vector3(0, 1.1, 0.15)
	part("space_base")
	_arm = Node3D.new()
	add_child(_arm)
	part("space_arm", _arm)
	_wheel = Node3D.new()
	add_child(_wheel)
	part("space_wheel", _wheel)
	for i in CNT:
		var n := Node3D.new()
		_wheel.add_child(n)
		part("space_rocket%d" % (i % 2), n)
		_rockets.push_back(n)
		for x: float in [-0.2, 0.2]:
			seat(n, Vector3(x, 0.24, -0.08))
	_place()


func _place() -> void:
	var tilt := _up * _by(0.32, 0.38, 0.45)
	var c := Vector3(0, 0.75 + sin(tilt) * 4.1, -1.0 - _up * 0.4)
	var b := Basis(Vector3.RIGHT, tilt)
	_wheel.transform = Transform3D(b * Basis(Vector3.UP, _angle), c)
	var from := Vector3(0, 0.5, -3.2)
	var to := c - b.y * 0.35
	var d := to - from
	var x := Vector3.RIGHT
	_arm.transform = Transform3D(Basis(x, d, x.cross(d.normalized())), from)
	for i in CNT:
		var a := TAU * i / CNT
		var out := Vector3(sin(a), 0, cos(a))
		var up := Vector3.UP.slerp(-out, _up * 0.18)
		var f := Vector3(cos(a), 0, -sin(a))
		_rockets[i].transform = Transform3D(Basis(up.cross(f), up, f), out * ModelsRides.SPACE_R + Vector3.UP * 0.4 * _up)


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_up = smoothstep(3.0, 7.5, run_t) * smoothstep(3.0, 7.5, duration - run_t)
	_angle += dt * _by(0.95, 1.02, 1.1) * pw
	arms_up = _up > 0.8
	_place()


func _idle(_dt: float) -> void:
	pass
