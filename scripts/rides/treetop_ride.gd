class_name TreetopRide
extends Ride
## Wipfelturm: Vier Vogelnester am Urwaldriesen. Zwei schweben hinauf zur Krone, während die anderen beiden sinken.

const LOW := 0.62
const TOP := 5.05
const R := 2.36
var _nests: Array[Node3D] = []
var _mama: Node3D
var _t := 0.0


func _build() -> void:
	cam_off = Vector3(0, 1.28, -0.30)
	cam_tilt = -0.32
	nods = true
	snap = Vector3(-0.6, 1.0, 3.0)
	part("treetop_base")
	_mama = Node3D.new()
	_mama.position = Vector3(0, 9.05, -1.0)
	add_child(_mama)
	part("treetop_mama", _mama)
	for i in 4:
		var a := TAU * i / 4.0 + PI * 0.25
		var n := Node3D.new()
		n.position = Vector3(sin(a) * R, LOW, -1.0 + cos(a) * R)
		n.rotation.y = a
		add_child(n)
		part("treetop_nest%d" % (i % 2), n)
		_nests.push_back(n)
		for x: float in [-0.64, 0.0, 0.64]:
			seat(n, Vector3(x, 0.19, 0.0))


## Höhe 0..1: das zweite Paar folgt dem ersten eine halbe Runde später.
func _height(i: int, u: float) -> float:
	var c := clampf(u * 2.5 - 0.5 * (i % 2), 0.0, 2.0)
	var h := (0.5 - 0.5 * cos(TAU * c)) * (0.82 if c < 1.0 else 1.0)
	return h + sin(c * TAU * 4.0) * 0.012 * h


func _run(dt: float) -> void:
	pw = _ease(2.0)
	_t += dt
	arms_up = false
	for i in 4:
		var y := lerpf(LOW, TOP + high, _height(i, clampf(run_t / duration, 0.0, 1.0)))
		arms_up = arms_up or y < _nests[i].position.y - 0.012
		_nests[i].position.y = lerpf(_nests[i].position.y, y, minf(1.0, dt * 8.0))
		_nests[i].rotation.z = sin(_t * 1.1 + i * 1.5) * _by(0.03, 0.04, 0.05) * pw
	_bird()


func _bird() -> void:
	_mama.rotation.y = sin(_t * 0.5) * 0.9
	_mama.rotation.z = sin(_t * 1.6) * 0.05
	_mama.position.y = 9.05 + high + absf(sin(_t * 1.6)) * 0.06


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt)
	_t += dt * 0.7
	for n in _nests:
		n.position.y = lerpf(n.position.y, LOW + sin(_t * 1.6 + n.position.x) * 0.02, minf(1.0, dt * 2.5))
		n.rotation.z = lerpf(n.rotation.z, 0.0, minf(1.0, dt * 2.0))
	_bird()
