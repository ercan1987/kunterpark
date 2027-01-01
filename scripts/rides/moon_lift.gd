class_name MoonLift
extends Ride
## Mondlift: Der Mond ist ein Schiffchen. Er schwebt zwischen zwei Sternmasten hinauf zum Regenbogen und wiegt sich dabei sacht.

const LOW := 3.95
const TOP := 6.95
const CLIMBS := 2
var _moon: Node3D
var _t := 0.0


func _build() -> void:
	nods = true
	cam_off = Vector3(0, 1.28, -0.50)
	cam_tilt = -0.30
	snap = Vector3(0.5, 0.9, 3.2)
	part("moonlift_base")
	_moon = Node3D.new()
	_moon.position = Vector3(0, LOW, -1.3)
	add_child(_moon)
	part("moonlift_car", _moon)
	for row in 2:
		for i in 4:
			seat(_moon, Vector3(-0.99 + i * 0.66, -1.82 + 0.10 * absf(i - 1.5) * absf(i - 1.5), 0.42 - row * 0.82))


func _height(u: float) -> float:
	var f := fposmod(u * CLIMBS, 1.0) if u < 1.0 else 1.0
	var top := 0.8 if u * CLIMBS < 1.0 else 1.0
	return top * smoothstep(0.02, 0.46, f) * smoothstep(1.0, 0.62, f)


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_t += dt
	var y := lerpf(LOW, TOP + high, _height(clampf(run_t / duration, 0.0, 1.0)))
	arms_up = y < _moon.position.y - 0.02
	_moon.position.y = lerpf(_moon.position.y, y, minf(1.0, dt * 6.0))
	_moon.rotation.z = sin(_t * 1.05) * _by(0.10, 0.13, 0.16) * pw


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_t += dt * 0.6
	_moon.position.y = lerpf(_moon.position.y, LOW + sin(_t * 1.4) * 0.03, minf(1.0, dt * 2.5))
	_moon.rotation.z = lerpf(_moon.rotation.z, 0.0, minf(1.0, dt * 2.0))
