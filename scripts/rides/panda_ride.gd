class_name PandaRide
extends Ride
## Purzelpanda: Zwei Arme schaukeln eine lange Bank vor und zurück.

var _arms: Array[Node3D] = []
var _gondola: Node3D


func _build() -> void:
	cam_tilt = -0.42
	cam_off = Vector3(0, 1.32, -0.5)
	part("panda_base")
	for s: float in [-1.0, 1.0]:
		var a := Node3D.new()
		a.position = Vector3(s * 4.15, ModelsRides.PANDA_Y, -1.0)
		add_child(a)
		part("panda_arm", a)
		_arms.push_back(a)
	_gondola = Node3D.new()
	add_child(_gondola)
	part("panda_gondola", _gondola)
	for r in 2:
		for i in 8:
			seat(_gondola, Vector3(-2.8 + i * 0.8, -0.24, 0.56 - r * 0.95))
	_place(0.0, 0.0)


func _place(alpha: float, beta: float) -> void:
	for a in _arms:
		a.rotation.x = alpha
	_gondola.position = Vector3(0, ModelsRides.PANDA_Y - cos(alpha) * ModelsRides.PANDA_L, -1.0 - sin(alpha) * ModelsRides.PANDA_L)
	_gondola.rotation.x = beta


## Der Panda schaukelt gemütlich, die Bank bleibt dabei fast waagerecht.
func _run(_dt: float) -> void:
	pw = smoothstep(0.0, 6.0, run_t) * smoothstep(0.0, 5.0, duration - run_t)
	var a := sin(run_t * 1.3)
	arms_up = pw > 0.8 and absf(a) > 0.7
	_place(a * _by(0.5, 0.58, 0.66) * pw, a * 0.14 * pw)


func _idle(_dt: float) -> void:
	_place(0.0, 0.0)
