class_name FerrisWheel
extends Ride
## Törtchenrad: hält jede Gondel unten an, damit alle einsteigen können.

const CNT := 10
var cnt := CNT                    ## Gondeln, am großen Rad hängen mehr
var _r := Models.FERRIS_R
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
	_hang()
	_place()


static func radius(t: int) -> float:
	return Models.FERRIS_R * [1.0, 1.9, 2.85][t - 1]


func _hang() -> void:
	while _gondolas.size() < cnt:
		var g := Node3D.new()
		add_child(g)
		part("ferris_gondola", g)
		_gondolas.push_back(g)
		seat(g, Vector3(-0.24, -1.72, 0.02))
		seat(g, Vector3(0.24, -1.72, 0.02))


## Doppelt und dreimal so groß: mehr Gondeln, das Gestell wächst mit.
func _grown() -> void:
	cnt = [CNT, 16, 24][tall - 1]
	_r = radius(tall)
	while _gondolas.size() > cnt:
		_gondolas.pop_back().queue_free()
		seats.pop_back()
		seats.pop_back()
	_hang()
	riders.resize(seats.size())
	_wheel.position.y = _r + Models.FERRIS_Y - Models.FERRIS_R
	_wheel.scale = Vector3(_r / Models.FERRIS_R, _r / Models.FERRIS_R, 1.0)
	_angle = 0.0
	_place()


func _place() -> void:
	_wheel.rotation.z = _angle
	for i in cnt:
		var a := _angle - TAU * i / cnt
		_gondolas[i].position = _wheel.position + Vector3(cos(a), sin(a), 0) * _r
		_gondolas[i].rotation.z = sin(Game.gtime * 1.2 + i) * 0.03


func _target(g: int) -> float:
	return -PI * 0.5 + TAU * g / cnt


func seat_ready(i: int) -> bool:
	return absf(angle_difference(_angle, _target(i / 2))) < 0.03


## Je Stufe dreht sich das Rad nur ein wenig flotter.
func _run(dt: float) -> void:
	_vel = move_toward(_vel, _by(0.5, 0.55, 0.6) * [1.0, 0.72, 0.55][tall - 1] * smoothstep(0.0, 2.0, duration - run_t) + 0.1, dt * 0.3)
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
