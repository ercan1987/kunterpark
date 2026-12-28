class_name PolarRide
extends Ride
## Eisbärschaukel: Opa Eisbär hält den Balken, daran schwingt eine Eisscholle mit acht Plätzen. Er schaut jedem Schwung nach.

var _swing: Node3D
var _head: Node3D
var _t := 0.0
var _blink := 0.0


func _build() -> void:
	nods = true
	cam_off = Vector3(0, 1.30, -0.52)
	cam_tilt = -0.20
	snap = Vector3(0.6, 0.9, 3.0)
	part("polar_base")
	_head = Node3D.new()
	_head.position = Vector3(0, 3.55, -2.55)
	add_child(_head)
	part("polar_head", _head)
	_swing = Node3D.new()
	_swing.position = ModelsSnow.BEAM
	add_child(_swing)
	part("polar_swing", _swing)
	for row in 2:
		for i in 4:
			seat(_swing, Vector3(-1.23 + i * 0.82, -3.50, 0.42 - row * 0.95))


func _swing_to(a: float, dt: float) -> void:
	_swing.rotation.x = a
	_head.rotation.x = lerpf(_head.rotation.x, 0.10 - a * 0.45, minf(1.0, dt * 4.0))
	_head.rotation.z = sin(_t * 0.7) * 0.06 * pw


func _run(dt: float) -> void:
	pw = _ease(5.0)
	_t += dt
	var a := sin(_t * 1.55) * _by(0.34, 0.39, 0.44) * pw
	arms_up = absf(a) > 0.27
	_swing_to(-a, dt)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.5)
	_t += dt
	_swing_to(lerpf(_swing.rotation.x, 0.0, minf(1.0, dt * 2.0)), dt)
