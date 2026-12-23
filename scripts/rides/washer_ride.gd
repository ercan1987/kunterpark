class_name WasherRide
extends Ride
## Waschtrommel: Dreht so schnell, dass alle an der Wand kleben. Dann sinkt der Boden.

const TOP := 1.0
var _drum: Node3D
var _floor: Node3D


func _build() -> void:
	cam_off = Vector3(0, 1.05, 0.1)
	part("washer_base")
	_drum = Node3D.new()
	_drum.position = Vector3(0, 0.15, -1.0)
	add_child(_drum)
	part("washer_drum", _drum)
	_floor = Node3D.new()
	_floor.position.y = TOP
	_drum.add_child(_floor)
	part("washer_floor", _floor)
	for i in 12:
		var a := TAU * i / 12.0
		seat(_drum, Vector3(sin(a) * 1.98, TOP + 0.1, cos(a) * 1.98), a + PI)


func pose_of(i: int) -> int:
	return (9 if (i + int(run_t * 0.7)) % 3 == 0 else 0) if state == RUN else 0


func _run(dt: float) -> void:
	pw = _ease(4.0)
	_drum.rotation.y += dt * 4.2 * pw
	_floor.position.y = lerpf(TOP, 0.05, smoothstep(3.6, 5.6, run_t) * smoothstep(3.6, 5.6, duration - run_t))
	for i in seats.size():
		seats[i].position.y = TOP + 0.1 + 0.12 * pw * sin(i * 2.4)


func _idle(_dt: float) -> void:
	_floor.position.y = TOP
