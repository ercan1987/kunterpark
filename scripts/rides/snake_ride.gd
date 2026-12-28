class_name SnakeRide
extends Ride
## Schlangentanz: Eine lange Schlange zieht im Kreis und wiegt sich in Wellen zur Flöte des Erdmännchens.

const BITS := 9                    ## Körperstücke mit je zwei Sitzen
const SLOTS := 12                  ## Kopf, Körper, Schwanz, eine Lücke
const R := 2.92
const MID := Vector3(0, 0.10, -1.0)
var _cars: Array[Node3D] = []      ## 0 Kopf, dann Körper, zuletzt der Schwanz
var _piper: Node3D
var _a := 0.0
var _beat := 0.0


func _build() -> void:
	nods = true
	cam_off = Vector3(0, 1.36, -0.66)
	cam_tilt = -0.22
	snap = Vector3(-1.5, 1.4, 2.2)
	part("snake_base")
	_piper = Node3D.new()
	_piper.position = MID + Vector3(0, 0.86, 0)
	add_child(_piper)
	part("snake_piper", _piper)
	for i in BITS + 2:
		var n := Node3D.new()
		add_child(n)
		part("snake_head" if i == 0 else "snake_tail" if i == BITS + 1 else "snake_bit%d" % (i % 2), n)
		_cars.push_back(n)
		if i > 0 and i <= BITS:
			for x: float in [-0.24, 0.24]:
				seat(n, Vector3(x, 0.72, -0.10))
	_place(0.0)


## Höhe der Welle an einer Stelle des Kreises. Sie wandert vom Kopf nach hinten.
func _wave(back: float) -> float:
	var up := _by(0.62, 0.78, 0.95)
	return pw * up * (0.5 - 0.5 * cos(_beat - back * 1.15))


func _spot(back: float) -> Vector3:
	var a := _a - TAU * back / SLOTS
	var r := R + sin(_beat * 0.5 - back * 0.8) * 0.14 * pw
	return MID + Vector3(sin(a) * r, _wave(back), cos(a) * r)


func _place(dt: float) -> void:
	for i in _cars.size():
		var p := _spot(i)
		var f := (_spot(i - 0.35) - _spot(i + 0.35)).normalized()
		var r := Vector3.UP.cross(f).normalized()
		_cars[i].transform = Transform3D(Basis(r, f.cross(r), f), p)
	# der Kopf wiegt sich mit
	_cars[0].basis = _cars[0].basis * Basis(Vector3.UP, sin(_beat * 0.5) * 0.10 * pw)
	_piper.rotation.y = lerp_angle(_piper.rotation.y, _a + 0.35 if state == RUN else 0.0, minf(1.0, dt * 2.5))
	_piper.position.y = MID.y + 0.86 + absf(sin(_beat * 0.5)) * 0.07 * pw
	_piper.rotation.z = sin(_beat * 0.5) * 0.10 * pw


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_a += dt * _by(0.40, 0.44, 0.48) * pw
	_beat += dt * 1.9
	arms_up = fmod(run_t, 7.0) > 5.0
	_place(dt)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_beat += dt * 0.8
	_place(dt)
