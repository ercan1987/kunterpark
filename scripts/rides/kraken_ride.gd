class_name KrakenRide
extends Ride
## Krakenschaukel: Käpt'n Krake hält ein altes Schiffchen an zwei Fangarmen und wiegt es hin und her.

var _ship: Node3D
var _t := 0.0


func _build() -> void:
	nods = true
	cam_off = Vector3(0, 1.26, -0.46)
	cam_tilt = -0.20
	snap = Vector3(0.7, 1.0, 2.7)
	part("kraken_base")
	_ship = Node3D.new()
	_ship.position = ModelsDeep.HOOK
	add_child(_ship)
	part("kraken_ship", _ship)
	for i in 4:
		var f := -1.0 if i < 2 else 1.0
		for z: float in [-0.27, 0.27]:
			seat(_ship, Vector3([-1.48, -0.52, 0.52, 1.48][i], -3.72, z), PI * 0.5 * f)


func _run(dt: float) -> void:
	pw = _ease(5.0)
	_t += dt
	var a := sin(_t * 1.36) * _by(0.36, 0.42, 0.48) * pw
	arms_up = absf(a) > 0.30
	_ship.rotation = Vector3(sin(_t * 0.7) * 0.03 * pw, 0, a)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.5)
	_t += dt
	_ship.rotation = _ship.rotation.lerp(Vector3.ZERO, minf(1.0, dt * 2.0))
