class_name DinoRide
extends Ride
## Dino-Karussell: Sieben Saurier stapfen im Kreis um das große Nest, jeder in seinem eigenen Gang.

const CNT := 7
const KIND := [0, 1, 2, 3, 0, 1, 3]
const R := 3.0
const GAIT := [Vector2(3.0, 0.05), Vector2(2.2, 0.04), Vector2(2.6, 0.05), Vector2(4.6, 0.11)]     ## Schritte je Zeit, Hub
var _mid: Node3D
var _beasts: Array[Node3D] = []
var _a := 0.0
var _t := 0.0


func _build() -> void:
	cam_off = Vector3(0, 1.22, -0.55)
	snap = Vector3(-1.4, 1.0, 2.7)
	part("dinos_base")
	_mid = Node3D.new()
	_mid.position = Vector3(0, 0.12, -1.0)
	add_child(_mid)
	part("dinos_mid", _mid)
	for i in CNT:
		var n := Node3D.new()
		add_child(n)
		var kind: int = KIND[i]
		part("dinos_beast%d" % kind, n)
		_beasts.push_back(n)
		var s: Array = ModelsDino.SADDLE[kind]
		for z: float in [0.26, -0.30]:
			seat(n, Vector3(0, float(s[0]) + 0.08, float(s[1]) + z))
	_place()


func _place() -> void:
	_mid.rotation.y = -_a * 0.30
	for i in CNT:
		var g: Vector2 = GAIT[KIND[i]]
		var a := _a + TAU * i / CNT
		var u := _t * g.x + i * 1.7
		var hop := absf(sin(u)) * g.y * _by(1.0, 1.25, 1.5) * pw
		_beasts[i].position = Vector3(sin(a) * R, 0.20 + hop, -1.0 + cos(a) * R)
		_beasts[i].rotation = Vector3(cos(u * 2.0) * 0.025 * pw, a + PI * 0.5 + sin(u) * 0.05 * pw, sin(u) * 0.055 * pw)


func _run(dt: float) -> void:
	pw = _ease(3.5)
	_t += dt
	_a += dt * _by(0.36, 0.40, 0.44) * pw
	arms_up = false
	_place()


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_t += dt * 0.4
	_place()
