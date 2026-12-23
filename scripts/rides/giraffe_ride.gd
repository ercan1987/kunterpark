class_name GiraffeRide
extends Ride
## Giraffenturm: Ein Sitzring fährt langsam drehend den langen Hals hinauf.

const LOW := 0.34
const HIGH := 7.35
var _ring: Node3D


func _build() -> void:
	cam_off = Vector3(0, 1.05, 0.2)
	part("giraffe_base")
	_ring = Node3D.new()
	_ring.position = Vector3(0, LOW, -1.0)
	add_child(_ring)
	part("giraffe_ring", _ring)
	for i in 10:
		var a := TAU * i / 10.0
		seat(_ring, Vector3(sin(a) * 1.25, 0.19, cos(a) * 1.25), a)


func _run(dt: float) -> void:
	pw = smoothstep(0.0, 7.0, run_t) * smoothstep(0.0, 7.0, duration - run_t)
	_ring.position.y = lerpf(LOW, HIGH, pw)
	_ring.rotation.y += dt * 0.42 * _ease(2.0)
	arms_up = pw > 0.97 and fmod(run_t, 4.0) > 2.4


func _idle(_dt: float) -> void:
	_ring.position.y = LOW
