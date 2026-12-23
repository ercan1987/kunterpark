class_name PizzaRide
extends Ride
## Rollpizza: Eine drehende Pizza rollt auf einer Halfpipe hin und her.

var _disc: Node3D
var _spin := 0.0


func _build() -> void:
	cam_off = Vector3(0, 1.1, 0.12)
	part("pizza_base")
	_disc = Node3D.new()
	add_child(_disc)
	part("pizza_disc", _disc)
	for i in 12:
		var a := TAU * i / 12.0
		seat(_disc, Vector3(sin(a) * 1.44, 0.39, cos(a) * 1.44), a)
	_place(0.0)


func _upgrade_parts() -> void:
	if level == 3:
		_deco(Catalog.mesh("pizza_loop"))


func _place(phi: float) -> void:
	var r := ModelsRides.PIZZA_R - 0.48
	_disc.transform = Transform3D(Basis(Vector3.BACK, phi) * Basis(Vector3.UP, _spin), Vector3(sin(phi) * r, 0.55 + ModelsRides.PIZZA_R - cos(phi) * r, -1.0))


func _run(dt: float) -> void:
	pw = _ease(5.0)
	_spin += dt * _by(1.6, 2.6, 2.2) * pw
	if level < 3:
		_place(_by(0.76, 0.98, 0.0) * pw * sin(run_t * _by(1.45, 1.75, 0.0)))
	else:
		# Mega: Schwung holen, dann vier ganze Loopings, zum Schluss auspendeln
		var a := 5.6
		var e := duration - 4.5
		var phi := sin(run_t * TAU / 2.8) * 1.25 * smoothstep(0.0, 4.0, run_t) if run_t < a else TAU * 4.0 * smoothstep(a, e, run_t)
		if run_t > e:
			phi = sin((run_t - e) * TAU / 2.25) * 0.8 * smoothstep(duration, e, run_t)
		_place(phi)
	arms_up = pw > 0.7


func _idle(_dt: float) -> void:
	pass
