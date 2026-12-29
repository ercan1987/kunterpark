class_name HornRide
extends Ride
## Schaukel-Dreihorn: ein riesiges Schaukeltier auf Kufen. Es rollt wirklich ab: vor, zurück, vor, zurück.

const AXIS := ModelsDino.ROCKER + 0.04
var _beast: Node3D
var _t := 0.0


func _build() -> void:
	nods = true
	cam_off = Vector3(0, 1.26, -0.50)
	cam_tilt = -0.20
	snap = Vector3(1.3, 1.1, 2.9)
	part("horns_base")
	_beast = Node3D.new()
	add_child(_beast)
	part("horns_beast", _beast)
	for z: float in ModelsDino.HORN_Z:
		for x: float in [-0.48, 0.0, 0.48]:
			seat(_beast, Vector3(x, ModelsDino.HORN_Y - ModelsDino.ROCKER, z))
	_place(0.0)


## Die Achse wandert mit, damit die Kufen nicht rutschen.
func _place(a: float) -> void:
	_beast.position = Vector3(a * (AXIS - 0.17), AXIS, -1.0)
	_beast.basis = Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, a)


func _run(dt: float) -> void:
	pw = _ease(5.0)
	_t += dt
	var a := sin(_t * 1.30) * _by(0.20, 0.23, 0.26) * pw
	arms_up = absf(a) > 0.17
	_place(a)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.5)
	_t += dt * 0.6
	_place(sin(_t * 0.8) * 0.012)
