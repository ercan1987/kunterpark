class_name SeahorseRide
extends Ride
## Seepferdchen-Karussell: Zwei Ringe schwimmen in entgegengesetzte Richtungen, jedes Seepferdchen hängt an einem Fangarm der Qualle.

const OUTER := 9
const INNER := 5
var _horses: Array[Node3D] = []
var _mid: Node3D
var _a := 0.0
var _t := 0.0


func _build() -> void:
	nods = true
	cam_off = Vector3(0, 1.18, -0.52)
	snap = Vector3(-1.2, 0.9, 2.6)
	part("seahorses_base")
	_mid = Node3D.new()
	_mid.position = Vector3(0, 0.25, -1.0)
	add_child(_mid)
	part("seahorses_mid", _mid)
	for i in OUTER + INNER:
		var n := Node3D.new()
		add_child(n)
		part("seahorses_horse%d" % (i % 4), n)
		_horses.push_back(n)
		seat(n, Vector3(0, 0.10, -0.02))
	_place()


func _place() -> void:
	for i in _horses.size():
		var out := i < OUTER
		var way := 1.0 if out else -1.0
		var a := (_a if out else -_a * 1.25) + TAU * i / (OUTER if out else INNER)
		var r := 3.15 if out else 1.75
		var ph := _t * 1.15 + i * 2.1
		var y := 1.60 + (0.42 + sin(ph) * _by(0.42, 0.50, 0.58)) * smoothstep(0.0, 1.0, pw)
		_horses[i].position = Vector3(sin(a) * r, y, -1.0 + cos(a) * r)
		_horses[i].rotation = Vector3(-cos(ph) * 0.16 * pw, a + PI * 0.5 * way, 0)
	_mid.rotation.y = _a * 0.35
	_mid.scale = Vector3(1.0 + sin(_t * 1.6) * 0.012, 1.0, 1.0 + sin(_t * 1.6) * 0.012)


func _run(dt: float) -> void:
	pw = _ease(3.5)
	_t += dt
	_a += dt * _by(0.38, 0.42, 0.46) * pw
	arms_up = false
	_place()


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_t += dt * 0.4
	_place()
