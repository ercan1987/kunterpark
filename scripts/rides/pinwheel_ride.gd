class_name PinwheelRide
extends Ride
## Windradflug: Acht Papierflieger an den Armen eines Riesenwindrads. Der Mast fährt aus, und die Scheibe legt sich sanft in die Schräge.

const CNT := 8
const MID := Vector3(0, 0, -1.0)
var _mast: Node3D
var _disc: Node3D
var _sails: Node3D
var _planes: Array[Node3D] = []
var _a := 0.0
var _t := 0.0
var _h := 1.0                      ## Höhe der Nabe


func _build() -> void:
	steer = "Links oder rechts drücken: in die Kurve legen"
	cam_off = Vector3(0, 1.26, -0.58)
	snap = Vector3(-1.2, 1.0, 2.7)
	part("windmill_base")
	_mast = Node3D.new()
	add_child(_mast)
	part("windmill_mast", _mast)
	_disc = Node3D.new()
	add_child(_disc)
	part("windmill_disc", _disc)
	_sails = Node3D.new()
	_disc.add_child(_sails)
	_sails.position = Vector3(0, 0.38, 0)
	part("windmill_sails", _sails)
	for i in CNT:
		var a := TAU * i / CNT
		var n := Node3D.new()
		n.position = Vector3(sin(a), 0, cos(a)) * 3.05 + Vector3(0, -0.05, 0)
		_disc.add_child(n)
		part("windmill_plane%d" % (i % 4), n)
		_planes.push_back(n)
		for x: float in [-0.21, 0.21]:
			seat(n, Vector3(x, 0.32, -0.14))
	_place(0.0)


func _place(dt: float) -> void:
	var up := smoothstep(0.0, 1.0, pw) if state == RUN else pw * 0.6
	_h = lerpf(_h, lerpf(1.0, _by(3.0, 3.15, 3.3), up), minf(1.0, dt * 1.6)) if dt > 0.0 else 1.0
	var tilt := clampf((_h - 1.5) / 1.5, 0.0, 1.0) * _by(0.30, 0.34, 0.38)
	_mast.position = MID + Vector3(0, _h - 0.05, 0)
	_disc.position = MID + Vector3(0, _h, 0)
	_disc.basis = Basis(Vector3(cos(_t * 0.18), 0, sin(_t * 0.18)), tilt) * Basis(Vector3.UP, _a)
	_sails.rotation.y = -_a * 2.4 - _t * 0.3
	for i in CNT:
		var mine := player_seat >= 0 and player_seat / 2 == i
		var bank := (-0.16 + sin(_t * 0.9 + i * 1.3) * 0.08) * up + (-drive.x * 0.30 * pw if mine else 0.0)
		var q := _planes[i]
		q.rotation = Vector3(0, TAU * i / CNT + PI * 0.5, lerpf(q.rotation.z, bank, minf(1.0, dt * 4.0)) if dt > 0.0 else 0.0)


func _run(dt: float) -> void:
	pw = _ease(4.0)
	_t += dt
	_a += dt * _by(0.48, 0.53, 0.58) * pw
	arms_up = false
	_place(dt)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.5)
	_t += dt * 0.4
	_place(dt)
