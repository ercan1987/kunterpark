class_name WasherRide
extends Ride
## Waschtrommel: Dreht so schnell, dass alle an der Wand kleben. Dann sinkt der Boden.

const TOP := 1.0
var _drum: Node3D
var _floor: Node3D
var _spin := 0.0
var _col: Node3D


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


func _upgrade_parts() -> void:
	if level > 1:
		_col = _column(Vector3(0, 0.1, -1.0), 3.2)


## Super: Trommel hebt sich und eiert. Mega: Sie schießt aus dem Gehäuse und kippt auf die Seite wie beim Schleudern.
func _run(dt: float) -> void:
	pw = _ease(4.0)
	_spin += dt * _by(4.2, 5.2, 5.6) * pw
	_floor.position.y = lerpf(TOP, 0.05, smoothstep(3.6, 5.6, run_t) * smoothstep(3.6, 5.6, duration - run_t))
	var up := smoothstep(4.5, 7.5, run_t) * smoothstep(4.5, 7.5, duration - run_t)
	var h := up * _by(0.0, 1.3, 4.6)
	_drum.position.y = 0.15 + h
	_stretch(_col, h)
	var tilt := up * _by(0.0, 0.16, 1.15)
	var way := Game.gtime * 1.2 if level == 2 else sin((run_t - 6.0) * 0.9) * 0.7
	var ax := Vector3(cos(way), 0, sin(way)) if level == 2 else Vector3(cos(way), 0, sin(way) * 0.6).normalized()
	var mid := Vector3.UP * 1.6
	var b := Basis(ax, tilt)
	_drum.transform = Transform3D(b * Basis(Vector3.UP, _spin), Vector3(0, 0.15 + h, -1.0) + mid - b * mid)
	for i in seats.size():
		seats[i].position.y = TOP + 0.1 + _by(0.12, 0.45, 0.6) * pw * sin(i * 2.4 + run_t * _by(0.0, 1.4, 1.8))


func _idle(_dt: float) -> void:
	_floor.position.y = TOP
	_drum.position = Vector3(0, 0.15, -1.0)
	_drum.basis = Basis(Vector3.UP, _spin)
	_stretch(_col, 0.0)
	for s in seats:
		s.position.y = TOP + 0.1
