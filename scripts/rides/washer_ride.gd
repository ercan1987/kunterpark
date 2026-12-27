class_name WasherRide
extends Ride
## Waschtrommel: Dreht so schnell, dass alle an der Wand kleben. Dann sinkt der Boden.

const TOP := 1.0
var _drum: Node3D
var _floor: Node3D
var _spin := 0.0
var _col: Node3D


func _build() -> void:
	whirls = true
	cam_off = Vector3(0.34, 1.26, -0.5)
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


func _upgrade_parts() -> void:
	if level > 1:
		_col = _column(Vector3(0, 0.1, -1.0), 3.2)


## Umbauten: Die Trommel hebt sich ein wenig aus dem Gehäuse.
func _run(dt: float) -> void:
	pw = _ease(5.0)
	_spin += dt * _by(1.5, 1.6, 1.7) * pw
	var up := smoothstep(4.0, 7.5, run_t) * smoothstep(4.0, 7.5, duration - run_t)
	_floor.position.y = lerpf(TOP, TOP - 0.5, up)
	var h := up * _by(0.0, 0.4, 0.9)
	_drum.position.y = 0.15 + h
	_stretch(_col, h)
	_drum.basis = Basis(Vector3.UP, _spin)


func _idle(_dt: float) -> void:
	_floor.position.y = TOP
	_drum.position = Vector3(0, 0.15, -1.0)
	_drum.basis = Basis(Vector3.UP, _spin)
	_stretch(_col, 0.0)
	for s in seats:
		s.position.y = TOP + 0.1
