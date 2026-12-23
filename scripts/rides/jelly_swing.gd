class_name JellySwing
extends Ride
## Quallenflieger: Kettenkarussell, das beim Losfahren hochsteigt.

const LOW := 3.85
var _top: Node3D
var _arms: Array[Node3D] = []
var _angle := 0.0
var _sway := 0.0


func _build() -> void:
	cam_off = Vector3(0, 1.15, 0.15)
	part("jelly_base")
	_top = Node3D.new()
	_top.position = Vector3(0, LOW, -1.0)
	add_child(_top)
	part("jelly_top", _top)
	for i in 12:
		var a := TAU * i / 12.0
		var n := Node3D.new()
		n.position = Vector3(sin(a), -0.1, cos(a)) * Vector3(ModelsMore.JELLY_R, 1, ModelsMore.JELLY_R)
		_top.add_child(n)
		part("jelly_seat", n)
		_arms.push_back(n)
		seat(n, Vector3(0, -3.62, 0.0))
	_pose()


func _pose() -> void:
	_top.position.y = lerpf(LOW, ModelsMore.JELLY_Y, smoothstep(0.0, 0.7, pw))
	_top.rotation.y = _angle
	for i in _arms.size():
		var a := TAU * i / 12.0
		var tilt := pw * 0.72 + sin(Game.gtime * 1.6 + i) * 0.03
		_arms[i].basis = Basis(Vector3.UP, a + PI * 0.5) * Basis(Vector3.BACK, -tilt)


func _run(dt: float) -> void:
	pw = _ease(5.0)
	_angle += dt * 1.75 * pw
	arms_up = pw > 0.8
	_pose()


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_angle += dt * 1.75 * pw
	_pose()
