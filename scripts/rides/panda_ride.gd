class_name PandaRide
extends Ride
## Purzelpanda: Zwei Arme tragen eine Bank, die oben einen Purzelbaum macht.

var _arms: Array[Node3D] = []
var _gondola: Node3D


func _build() -> void:
	cam_off = Vector3(0, 1.12, 0.15)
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


## Super: drei Purzelbäume. Mega: Doppelschwung mit sechs Purzelbäumen, auch mitten im Flug.
func _run(_dt: float) -> void:
	var t := run_t * 17.0 / duration
	var alpha := _by(1.05, 1.5, 1.7) * smoothstep(0.0, 2.6, t) * smoothstep(6.0, 4.4, t) * sin(t * TAU / 3.0)
	if level == 3:
		alpha += TAU * smoothstep(5.0, 10.2, t) + TAU * smoothstep(10.2, 15.8, t)
	else:
		alpha += PI * smoothstep(5.4, 9.0, t) + PI * smoothstep(12.0, 15.8, t)
	var beta := TAU * _by(1.0, 3.0, 0.0) * smoothstep(_by(8.8, 8.0, 0.0), _by(12.2, 13.0, 1.0), t) + 0.35 * sin(t * 1.9) * smoothstep(0.0, 2.0, t) * smoothstep(16.4, 13.5, t)
	if level == 3:
		beta += TAU * 3.0 * smoothstep(6.4, 9.0, t) - TAU * 3.0 * smoothstep(11.7, 14.4, t)
	arms_up = t > 6.5 and t < 15.0
	_place(alpha, beta)


func _idle(_dt: float) -> void:
	_place(0.0, 0.0)
