class_name BusRide
extends Ride
## Verrückter Bus: Der ganze Bus kreist hoch und runter und bleibt dabei gerade.

var _bus: Node3D
var _arms: Array[Node3D] = []


func _build() -> void:
	cam_off = Vector3(0, 1.1, 0.12)
	part("bus_base")
	for x: float in [-2.2, 2.2]:
		var a := Node3D.new()
		a.position = Vector3(x, ModelsRides.BUS_Y, -2.2)
		add_child(a)
		part("bus_arm", a)
		_arms.push_back(a)
	_bus = Node3D.new()
	add_child(_bus)
	part("bus_body", _bus)
	for i in 4:
		for z: float in [-0.48, 0.0, 0.48]:
			seat(_bus, Vector3(-1.95 + i * 1.25, -0.08, z), PI * 0.5)
	_place(PI)


func _place(a: float) -> void:
	for n in _arms:
		n.rotation.z = -a
	_bus.rotation.x = 0.0
	_bus.position = Vector3(sin(a) * ModelsRides.BUS_R, ModelsRides.BUS_Y + cos(a) * ModelsRides.BUS_R, -1.05)


func _run(_dt: float) -> void:
	# fünf Runden vorwärts, drei zurück
	var half := duration * 0.6
	var a := TAU * _by(5.0, 8.0, 10.0) * smoothstep(0.0, half, run_t) - TAU * _by(3.0, 5.0, 6.0) * smoothstep(half + 0.4, duration - 0.2, run_t)
	_place(PI + a)
	if level > 1:
		# oben macht der Bus eine Rolle: Super jede dritte Runde, Mega jede
		var lap := floori(a / TAU + 0.001)
		var off := angle_difference(0.0, a + PI)
		if level == 3 or posmod(lap, 3) == 0:
			_bus.rotation.x = TAU * smoothstep(-1.15, 1.15, off)
	arms_up = _bus.position.y > ModelsRides.BUS_Y + 0.4


func _idle(_dt: float) -> void:
	_place(PI)
