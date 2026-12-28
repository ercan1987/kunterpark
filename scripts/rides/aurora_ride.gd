class_name AuroraRide
extends Ride
## Nordlichtflieger: Acht Schneeeulen kreisen um den Eisturm, steigen in den bunten Schleier und gleiten wieder herunter.

const CNT := 8
const MID := Vector3(0, 0, -1.0)
var _hub: Node3D
var _veil: Node3D
var _owls: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _wings: Array[Node3D] = []
var _a := 0.0
var _t := 0.0
var _hy := 1.6


func _build() -> void:
	steer = "Vorwärts oder zurück drücken: höher oder tiefer fliegen"
	cam_off = Vector3(0, 1.32, -0.60)
	snap = Vector3(-1.2, 1.1, 2.6)
	part("aurora_base")
	_hub = Node3D.new()
	add_child(_hub)
	part("aurora_hub", _hub)
	_veil = Node3D.new()
	add_child(_veil)
	part("aurora_veil", _veil)
	for i in CNT:
		var arm := Node3D.new()
		add_child(arm)
		part("aurora_arm", arm)
		_arms.push_back(arm)
		var n := Node3D.new()
		add_child(n)
		part("aurora_owl%d" % (i % 2), n)
		_owls.push_back(n)
		for g: float in [1.0, -1.0]:
			var w := Node3D.new()
			w.position = Vector3(g * 0.36, 0.28, 0.12)
			w.scale.x = g
			n.add_child(w)
			part("aurora_wing", w)
			_wings.push_back(w)
		for x: float in [-0.23, 0.23]:
			seat(n, Vector3(x, 0.42, -0.10))
	_place(0.0)


func _lift(i: int) -> float:
	if state != RUN:
		return 0.0
	var u := run_t / duration
	var all := smoothstep(0.06, 0.34, u) * smoothstep(0.98, 0.76, u)
	return all * (2.35 + sin(_t * 0.62 + i * TAU / CNT * 2.0) * _by(0.85, 0.95, 1.05))


func _place(dt: float) -> void:
	_hy = lerpf(_hy, 1.5 + (2.3 if state == RUN else 0.0) * pw, minf(1.0, dt * 0.8)) if dt > 0.0 else 1.5
	_hub.position = MID + Vector3(0, _hy, 0)
	_hub.rotation.y = _a
	for i in CNT:
		var a := _a + TAU * i / CNT
		var mine := player_seat >= 0 and player_seat / 2 == i
		var y := 0.42 + _lift(i) + (drive.y * 0.7 * pw if mine else 0.0)
		var n := _owls[i]
		var py := lerpf(n.position.y, y, minf(1.0, dt * 1.8)) if dt > 0.0 else y
		var out := Vector3(sin(a), 0, cos(a))
		var fwd := Vector3.UP.cross(out).normalized()
		var climb := clampf((y - py) * 0.5, -0.24, 0.24)
		n.position = MID + out * 3.15 + Vector3(0, py, 0)
		n.basis = Basis.looking_at(-(fwd + Vector3.UP * climb), (Vector3.UP - out * 0.20 * pw).normalized())
		var from := _hub.position + out * 0.98
		var to := n.position + Vector3(0, 0.16, 0) - out * 0.38
		_arms[i].position = from
		_arms[i].basis = Basis.looking_at(-(to - from).normalized(), Vector3.UP).scaled_local(Vector3(1, 1, from.distance_to(to)))
		var flap := sin(_t * (3.2 + 1.4 * maxf(0.0, climb) * 4.0) + i * 1.7) * lerpf(0.10, 0.42, pw)
		_wings[i * 2].rotation.z = 0.12 + flap
		_wings[i * 2 + 1].rotation.z = -(0.12 + flap)
	_veil.position = MID + Vector3(0, 5.15 + sin(_t * 0.4) * 0.15, 0)
	_veil.rotation.y = -_t * 0.10
	var s := 1.0 + 0.05 * sin(_t * 0.7)
	_veil.scale = Vector3(s, 0.75 + 0.35 * pw + 0.10 * sin(_t * 0.9), s)


func _run(dt: float) -> void:
	pw = _ease(3.5)
	_t += dt
	_a += dt * _by(0.44, 0.48, 0.52) * pw
	arms_up = false
	_place(dt)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.5)
	_t += dt * 0.7
	_place(dt)
