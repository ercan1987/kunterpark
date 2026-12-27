class_name PropRide
extends Ride
## Riesenpropeller: ein langer Flügel mit einer Gondel an jedem Ende.

var _arm: Node3D
var _g: Array[Node3D] = []
var _angle := 0.0
var _vel := 0.0


func _build() -> void:
	cam_tilt = -0.42
	cam_off = Vector3(0, 1.32, -0.34)
	nods = true
	part("prop_base")
	_arm = Node3D.new()
	_arm.position = Vector3(0, ModelsRides.PROP_Y, -1.85)
	add_child(_arm)
	part("prop_arm", _arm)
	for i in 2:
		var n := Node3D.new()
		add_child(n)
		part("prop_gondola", n)
		_g.push_back(n)
		for x: float in [-0.6, 0.0, 0.6]:
			seat(n, Vector3(x, 0.06, 0.0))
	_place()


func _place() -> void:
	_arm.rotation.z = _angle
	for i in 2:
		var a := _angle + PI * i
		_g[i].position = _arm.position + Vector3(sin(a), -cos(a), 0) * ModelsRides.PROP_L + Vector3(0, 0, 0.95)
		_g[i].rotation.z = -clampf(_vel * 0.16, -0.5, 0.5) + sin(Game.gtime * 2.0 + i) * 0.05 * absf(_vel)


func seat_ready(i: int) -> bool:
	return absf(angle_difference(_angle, PI * (i / 3))) < 0.04


func _run(dt: float) -> void:
	_vel = move_toward(_vel, _by(0.75, 0.82, 0.9) * smoothstep(0.0, 4.0, duration - run_t) + 0.15, dt * 0.2)
	_angle += _vel * dt
	arms_up = _vel > 0.8
	_place()


func _idle(dt: float) -> void:
	var want := 0
	if state == LOAD:
		want = maxi(0, _next_free())
	else:
		for i in riders.size():
			if riders[i] != null:
				want = i
				break
	var d := fposmod(PI * (want / 3) - _angle, TAU)
	if d > TAU - 0.04:
		d = 0.0
	_vel = move_toward(_vel, clampf(d * 1.6, 0.0, 0.55), dt * 2.5)
	_angle += minf(_vel * dt, d)
	_place()
