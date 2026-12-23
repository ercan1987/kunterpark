class_name WhaleSwing
extends Ride

var _swing: Node3D
var _phase := 0.0


func _build() -> void:
	cam_off = Vector3(0, 1.55, -0.55)
	part("whale_base")
	_swing = Node3D.new()
	_swing.position = Vector3(0, Models.WHALE_Y, -1.0)
	add_child(_swing)
	part("whale_swing", _swing)
	for r in 4:
		for c in 3:
			seat(_swing, Vector3(1.18 - r * 0.92, -4.5, (c - 1) * 0.58), PI * 0.5)


func _run(dt: float) -> void:
	pw = smoothstep(0.0, duration * 0.45, run_t) * smoothstep(0.0, 4.0, duration - run_t)
	_phase += dt * 1.75
	_swing.rotation.z = sin(_phase) * 1.05 * pw
	arms_up = pw > 0.6
	if arms_up and absf(sin(_phase)) > 0.98 and randf() < dt * 5.0:
		Sfx.at("whee", global_position, 0.4)


func _start() -> void:
	_phase = 0.0


func _idle(dt: float) -> void:
	_swing.rotation.z = lerpf(_swing.rotation.z, sin(Game.gtime * 0.9) * 0.015, minf(1.0, dt * 3.0))
