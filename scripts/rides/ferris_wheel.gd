class_name FerrisWheel
extends Ride
## Törtchenrad: hält jede Gondel unten an, damit alle einsteigen können.

const CNT := 10
var _wheel: Node3D
var _look: MeshInstance3D
var _gondolas: Array[Node3D] = []
var _angle := 0.0
var _vel := 0.0


func _build() -> void:
	cam_off = Vector3(0, 1.12, -0.34)
	cam_tilt = -0.3
	nods = true
	part("ferris_base")
	_wheel = Node3D.new()
	_wheel.position = Vector3(0, Models.FERRIS_Y, -1.0)
	add_child(_wheel)
	_look = part("ferris_wheel", _wheel)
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
		_gondolas[i].rotation.z = sin(Game.gtime * 1.2 + i) * 0.03


func _target(g: int) -> float:
	return -PI * 0.5 + TAU * g / CNT


func seat_ready(i: int) -> bool:
	return absf(angle_difference(_angle, _target(i / 2))) < 0.03


## Je Stufe dreht sich das Rad nur ein wenig flotter.
func _run(dt: float) -> void:
	_vel = move_toward(_vel, _by(0.5, 0.55, 0.6) * smoothstep(0.0, 2.0, duration - run_t) + 0.1, dt * 0.3)
	_angle += _vel * dt
	_place()


func _idle(dt: float) -> void:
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
		_vel = move_toward(_vel, clampf(d * 2.2, 0.0, 0.7), dt * 2.0)
		_angle += minf(_vel * dt, d)
	_place()


func _upgrade_parts() -> void:
	_look.mesh = Catalog.mesh("ferris_wheel" + ["", "2", "3"][level - 1])
