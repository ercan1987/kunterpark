class_name PropRide
extends Ride
## Riesenpropeller: ein langer Flügel mit einer Gondel an jedem Ende.

var _arm: Node3D
var _g: Array[Node3D] = []
var _angle := 0.0
var _vel := 0.0
var _flip := 0.0
var _col: Node3D


func _build() -> void:
	cam_off = Vector3(0, 1.1, 0.2)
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


func _upgrade_parts() -> void:
	if level > 1:
		_col = _column(Vector3(0, ModelsRides.PROP_Y - 0.2, -2.45), 0.75)


func _place() -> void:
	# damit beim Überschlag keiner den Boden streift
	var up := clampf((_vel - 1.0) / 1.5, 0.0, 1.0) * _by(0.0, 1.5, 2.2)
	_arm.position.y = ModelsRides.PROP_Y + up
	_stretch(_col, up)
	_arm.rotation.z = _angle
	for i in 2:
		var a := _angle + PI * i
		_g[i].position = _arm.position + Vector3(sin(a), -cos(a), 0) * ModelsRides.PROP_L + Vector3(0, 0, 0.95)
		_g[i].rotation.z = -clampf(_vel * 0.16, -0.5, 0.5) + sin(Game.gtime * 2.0 + i) * 0.05 * absf(_vel)
		_g[i].rotation.x = wrapf(_flip * (1.0 if i == 0 else -1.0), -PI, PI)


func seat_ready(i: int) -> bool:
	return absf(angle_difference(_angle, PI * (i / 3))) < 0.04


func _run(dt: float) -> void:
	_vel = move_toward(_vel, _by(2.3, 3.0, 3.6) * smoothstep(0.0, _by(4.0, 5.5, 6.5), duration - run_t) + 0.25, dt * _by(0.75, 1.0, 1.15))
	# Super und Mega: Gondeln überschlagen sich selbst
	_flip = TAU * _by(0.0, 3.0, 9.0) * smoothstep(5.0, duration - 5.0, run_t)
	_angle += _vel * dt
	arms_up = _vel > 1.6
	_place()


func _idle(dt: float) -> void:
	_flip = 0.0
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
	_vel = move_toward(_vel, clampf(d * 2.0, 0.0, 1.3), dt * 2.5)
	_angle += minf(_vel * dt, d)
	_place()
