class_name UnicornRide
extends Ride
## Einhornkarussell: Zehn Einhörner galoppieren über einen gewellten Regenbogen, innen laufen drei Fohlen in die andere Richtung.

const CNT := 10
const FOALS := 3
var _horses: Array[Node3D] = []
var _foals: Array[Node3D] = []
var _mid: Node3D
var _a := 0.0
var _t := 0.0


func _build() -> void:
	cam_off = Vector3(0, 1.20, -0.62)
	snap = Vector3(-1.2, 1.0, 2.5)
	nods = true
	part("unicorn_base")
	_mid = Node3D.new()
	_mid.position = Vector3(0, 0.35, -1.0)
	add_child(_mid)
	part("unicorn_mid", _mid)
	for i in CNT:
		var n := Node3D.new()
		add_child(n)
		part("unicorn_horse%d" % (i % 3), n)
		_horses.push_back(n)
		seat(n, Vector3(0, 1.02, -0.10))
	for i in FOALS:
		var n := Node3D.new()
		add_child(n)
		part("unicorn_foal", n)
		_foals.push_back(n)
	_place()


func _place() -> void:
	for i in CNT:
		var a := _a + TAU * i / CNT
		var hop := absf(sin(_t * 3.4 + i * 1.3)) * _by(0.13, 0.17, 0.21) * pw
		var out := Vector3(sin(a), 0, cos(a))
		var fwd := Vector3(cos(a), (ModelsCloud.wave(a + 0.06) - ModelsCloud.wave(a - 0.06)) / (0.12 * ModelsCloud.UR), -sin(a)).normalized()
		var n := _horses[i]
		n.position = out * ModelsCloud.UR + Vector3(0, ModelsCloud.wave(a) + hop - 0.03, -1.0)
		n.basis = Basis.looking_at(-fwd, Vector3.UP) * Basis(Vector3.RIGHT, cos(_t * 6.8 + i * 2.6) * 0.07 * pw)
	for i in FOALS:
		var a := -_a * 1.35 + TAU * i / FOALS
		var out := Vector3(sin(a), 0, cos(a))
		_foals[i].position = out * 1.95 + Vector3(0, 0.42 + absf(sin(_t * 4.4 + i)) * 0.16 * pw, -1.0)
		_foals[i].basis = Basis.looking_at(Vector3(cos(a), 0, -sin(a)), Vector3.UP).scaled(Vector3.ONE * 0.58) * Basis(Vector3.RIGHT, cos(_t * 8.8 + i) * 0.09 * pw)
	_mid.rotation.y = -_a * 0.5


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_t += dt * lerpf(0.4, 1.0, pw)
	_a += dt * _by(0.40, 0.44, 0.48) * pw
	arms_up = false
	_place()


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.7)
	_t += dt * 0.4
	_place()
