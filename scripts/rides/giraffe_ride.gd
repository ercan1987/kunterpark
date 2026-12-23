class_name GiraffeRide
extends Ride
## Giraffenturm: Ein Sitzring fährt langsam drehend den langen Hals hinauf.

const LOW := 0.34
const HIGH := 7.35
var _ring: Node3D
var _neck: Node3D
var _head: Node3D


func _build() -> void:
	cam_off = Vector3(0, 1.05, 0.2)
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


## Super: oben kreiseln und fallen lassen. Mega: Der Hals wächst bis über die Wolkengrenze, dann dreimal freier Fall.
func _run(dt: float) -> void:
	var grow := _by(0.0, 0.0, 5.0) * smoothstep(0.0, 6.0, run_t) * smoothstep(0.0, 2.5, duration - run_t)
	_neck.scale.y = 1.0 + grow / ModelsRides.GIR_H
	_head.position.y = ModelsRides.GIR_H + grow
	_head.rotation.y = sin(run_t * 1.3) * 0.5 * float(level > 1)
	_head.rotation.z = sin(run_t * 2.1) * 0.12 * float(level > 1)
	var top := HIGH + grow
	if level == 1:
		pw = smoothstep(0.0, 7.0, run_t) * smoothstep(0.0, 7.0, duration - run_t)
	else:
		var climb := _by(1.0, 6.0, 6.0)
		if run_t < climb:
			pw = smoothstep(0.0, climb, run_t)
		else:
			# freie Fälle: unten federnd abfangen, wieder hoch
			var n := _by(1.0, 2.0, 3.0)
			var c := (duration - climb) / n
			var u := fmod(minf(run_t, duration - 0.001) - climb, c) / c
			var low := 0.0 if run_t > duration - c else 0.12
			if u < 0.18:
				pw = 1.0
			elif u < 0.18 + 0.95 / c:
				pw = lerpf(1.0, low, pow((u - 0.18) * c / 0.95, 2.0))
			elif run_t > duration - c:
				var v := (u - 0.18) * c - 0.95
				pw = absf(sin(v * 3.0)) * 0.22 * exp(-v * 1.3) * smoothstep(0.0, 0.8, duration - run_t)
			else:
				pw = lerpf(low, 1.0, smoothstep(0.18 + 0.95 / c, 1.0, u))
	var y := lerpf(LOW, top, pw)
	arms_up = y < _ring.position.y - 0.05 or (level == 1 and pw > 0.97 and fmod(run_t, 4.0) > 2.4)
	_ring.position.y = y
	_ring.rotation.y += dt * _by(0.42, 1.0, 1.7) * _ease(2.0)


func _idle(_dt: float) -> void:
	_ring.position.y = LOW
	_neck.scale.y = 1.0
	_head.position.y = ModelsRides.GIR_H
	_head.rotation = Vector3.ZERO


