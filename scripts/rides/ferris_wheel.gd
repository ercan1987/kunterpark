class_name FerrisWheel
extends Ride
## Törtchenrad: hält jede Gondel unten an, damit alle einsteigen können.

const CNT := 10
var _wheel: Node3D
var _gondolas: Array[Node3D] = []
var _angle := 0.0
var _vel := 0.0
var _twirl := 0.0


func _build() -> void:
	cam_off = Vector3(0, 0.95, 1.0)
	part("ferris_base")
	_wheel = Node3D.new()
	_wheel.position = Vector3(0, Models.FERRIS_Y, -1.0)
	add_child(_wheel)
	part("ferris_wheel", _wheel)
	for i in CNT:
		var g := Node3D.new()
		add_child(g)
		part("ferris_gondola", g)
		_gondolas.push_back(g)
		seat(g, Vector3(-0.24, -1.72, 0.02))
		seat(g, Vector3(0.24, -1.72, 0.02))
	_place()


func _place() -> void:
	_wheel.rotation.z = _angle
	for i in CNT:
		var a := _angle - TAU * i / CNT
		_gondolas[i].position = _wheel.position + Vector3(cos(a), sin(a), 0) * Models.FERRIS_R
		var wild := clampf((_vel - 0.5) / 1.4, 0.0, 1.0) * float(level > 1)
		_gondolas[i].rotation = Vector3(0, wrapf(_twirl * (1.0 if i % 2 == 0 else -1.0), -PI, PI), sin(Game.gtime * _by(1.7, 2.6, 3.4) + i) * (0.05 + wild * _by(0.0, 0.35, 0.55)))


func _target(g: int) -> float:
	return -PI * 0.5 + TAU * g / CNT


func seat_ready(i: int) -> bool:
	return absf(angle_difference(_angle, _target(i / 2))) < 0.03


## Super: doppelt so schnell mit schwingenden Gondeln. Mega: rasendes Rad, die Gondeln kreiseln.
func _run(dt: float) -> void:
	_vel = move_toward(_vel, _by(0.62, 1.25, 1.95) * smoothstep(0.0, _by(2.0, 4.0, 6.0), duration - run_t) + 0.1, dt * _by(0.35, 0.5, 0.65))
	_angle += _vel * dt
	if level == 3:
		_twirl += dt * _vel * 2.2
	arms_up = level > 1 and _vel > 1.0
	_place()


func _idle(dt: float) -> void:
	_twirl = lerp_angle(_twirl, 0.0, minf(1.0, dt * 2.5))
	var want := -1
	if state == LOAD:
		want = _next_free()
		if want < 0 or (queue.is_empty() and rider_count() == 0):
			want = 0 if want < 0 else want
	else:
		for i in riders.size():
			if riders[i] != null:
				want = i
				break
	if want >= 0:
		# nur vorwärts drehen
		var d := fposmod(_target(want / 2) - _angle, TAU)
		if d > TAU - 0.03:
			d = 0.0
		_vel = move_toward(_vel, clampf(d * 2.2, 0.0, 0.9), dt * 2.0)
		_angle += minf(_vel * dt, d)
	_place()
