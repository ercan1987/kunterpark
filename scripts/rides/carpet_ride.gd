class_name CarpetRide
extends Ride
## Fliegender Teppich: zwei Arme tragen ihn in einem großen, ruhigen Kreis. Er bleibt dabei immer waagerecht.

const ARM := 1.25
var _arms: Array[Node3D] = []
var _rug: Node3D
var _a := 0.0


func _build() -> void:
	cam_off = Vector3(0, 1.12, 0.1)
	part("carpet_base")
	for s: float in [-1.0, 1.0]:
		var n := Node3D.new()
		n.position = Vector3(s * 3.1, 2.62, -1.0)
		add_child(n)
		part("carpet_arm", n)
		_arms.push_back(n)
	_rug = Node3D.new()
	add_child(_rug)
	part("carpet_rug", _rug)
	for row in 2:
		for i in 6:
			seat(_rug, Vector3(-1.9 + i * 0.76, 0.37, -0.55 + row * 0.95))
	_place()


func _place() -> void:
	# erst schaukeln, dann ganz herum, am Ende wieder schaukeln
	for n in _arms:
		n.rotation.x = _a
	var y := 2.62 - cos(_a) * ARM * 1.0
	_rug.position = Vector3(0, y - 0.95, -1.0 - sin(_a) * ARM)
	_rug.rotation = Vector3(sin(Game.gtime * 0.9) * 0.025 * pw, 0, sin(Game.gtime * 0.7) * 0.02 * pw)


func _run(_dt: float) -> void:
	pw = _ease(2.5)
	var turns := roundf(duration * _by(0.095, 0.105, 0.115))
	var u := clampf(run_t / duration, 0.0, 1.0)
	_a = TAU * turns * (u * u * (3.0 - 2.0 * u))
	arms_up = fposmod(_a, TAU) > 2.4 and fposmod(_a, TAU) < 4.4 and pw > 0.8
	_place()


func _idle(_dt: float) -> void:
	pw = 0.0
	_a = 0.0
	_place()
