class_name ClamRide
extends Ride
## Perlentanz: Sechs Riesenmuscheln drehen sich auf der Scheibe und klappen im Takt auf und zu. In der Mitte hüpft die Perle.

const CNT := 6
const R := 2.75
var _disc: Node3D
var _pearl: Node3D
var _cars: Array[Node3D] = []
var _lids: Array[Node3D] = []
var _a := 0.0
var _t := 0.0


func _build() -> void:
	whirls = true
	steer = "Links oder rechts drücken: die Muschel drehen"
	cam_off = Vector3(0, 1.20, -0.52)
	snap = Vector3(0.7, 1.0, 2.7)
	part("clams_base")
	_disc = Node3D.new()
	_disc.position = Vector3(0, 0.08, -1.0)
	add_child(_disc)
	part("clams_disc", _disc)
	_pearl = Node3D.new()
	_disc.add_child(_pearl)
	part("clams_pearl", _pearl)
	for i in CNT:
		var a := TAU * i / CNT
		var n := Node3D.new()
		n.position = Vector3(sin(a) * R, 0.24, cos(a) * R)
		n.rotation.y = a
		_disc.add_child(n)
		part("clams_car%d" % (i % 3), n)
		_cars.push_back(n)
		var l := Node3D.new()
		l.position = Vector3(0, 0.34, -0.92)
		n.add_child(l)
		part("clams_lid%d" % (i % 3), l)
		_lids.push_back(l)
		for x: float in [-0.23, 0.23]:
			seat(n, Vector3(x, 0.64, -0.06))
	_place(0.0)


func _place(dt: float) -> void:
	_disc.rotation.y = _a
	var hop := absf(sin(_t * 2.1)) * pw
	_pearl.position = Vector3(0, 2.05 + hop * 0.75, 0)
	_pearl.rotation.y = -_a + sin(_t * 0.7) * 0.6
	for i in CNT:
		var mine := player_seat >= 0 and player_seat / 2 == i
		if mine:
			_cars[i].rotation.y += drive.x * dt * 1.6 * pw
		_cars[i].rotation.y += dt * sin(_t * 0.5 + i * 1.9) * _by(0.70, 0.78, 0.86) * pw
		if state != RUN and dt > 0.0:                # zum Aussteigen wieder nach außen drehen
			_cars[i].rotation.y = lerp_angle(_cars[i].rotation.y, TAU * i / CNT, minf(1.0, dt * 1.6))
		# offen 14 Grad nach hinten, zu höchstens so weit, dass der Rand über den Köpfen bleibt
		var shut := (0.5 - 0.5 * cos(_t * 2.1 + i * PI)) * pw
		_lids[i].rotation.x = lerpf(-0.42, 0.02, shut)


func _run(dt: float) -> void:
	pw = _ease(3.5)
	_t += dt
	_a += dt * _by(0.40, 0.44, 0.48) * pw
	arms_up = false
	_place(dt)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_t += dt * 0.4
	_place(dt)
