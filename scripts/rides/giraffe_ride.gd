class_name GiraffeRide
extends Ride
## Giraffenturm: Ein Sitzring fährt langsam drehend den langen Hals hinauf.

const LOW := 0.34
const HIGH := 7.35
var _ring: Node3D
var _neck: Node3D
var _head: Node3D


func _build() -> void:
	cam_off = Vector3(0, 1.26, -0.32)
	cam_tilt = -0.42
	nods = true
	part("giraffe_base")
	_neck = Node3D.new()
	_neck.position = Vector3(0, 0, -1.0)
	add_child(_neck)
	part("giraffe_neck", _neck)
	_head = Node3D.new()
	_head.position = Vector3(0, ModelsRides.GIR_H, -1.0)
	add_child(_head)
	part("giraffe_head", _head)
	_ring = Node3D.new()
	_ring.position = Vector3(0, LOW, -1.0)
	add_child(_ring)
	part("giraffe_ring", _ring)
	for i in 10:
		var a := TAU * i / 10.0
		seat(_ring, Vector3(sin(a) * 1.25, 0.19, cos(a) * 1.25), a)


## Umbauten: Der Hals wächst ein Stück, die Aussicht wird noch schöner.
func _run(dt: float) -> void:
	var grow := _by(0.0, 1.2, 2.6) * smoothstep(0.0, 9.0, run_t) * smoothstep(0.0, 9.0, duration - run_t)
	_neck.scale.y = 1.0 + grow / (ModelsRides.GIR_H + high)
	_head.position.y = ModelsRides.GIR_H + high + grow
	_head.rotation.y = sin(run_t * 0.5) * 0.3
	pw = smoothstep(0.0, 9.0, run_t) * smoothstep(0.0, 9.0, duration - run_t)
	_ring.position.y = lerpf(LOW, HIGH + high + grow, pw)
	_ring.rotation.y += dt * _by(0.3, 0.33, 0.36) * _ease(2.0)
	arms_up = pw > 0.97 and fmod(run_t, 4.0) > 2.4


func _idle(_dt: float) -> void:
	_ring.position.y = LOW
	_neck.scale.y = 1.0
	_head.position.y = ModelsRides.GIR_H + high
	_head.rotation = Vector3.ZERO


