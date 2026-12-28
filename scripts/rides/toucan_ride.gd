class_name ToucanRide
extends Ride
## Tukanflug: Sechs Tukane hängen an Lianen unter der drehenden Baumkrone. Sie fliegen los, die Lianen spannen sich, und die Krone neigt sich sacht.

const CNT := 6
const TOP := Vector3(0, ModelsJungle.PERCH, -1.0)
const HOOK := 1.74                 ## Bügel über dem Vogel
var _crown: Node3D
var _birds: Array[Node3D] = []
var _vines: Array[Node3D] = []
var _wings: Array[Node3D] = []
var _a := 0.0
var _t := 0.0


func _build() -> void:
	steer = "Vorwärts oder zurück drücken: höher oder tiefer fliegen"
	cam_off = Vector3(0, 1.30, -0.62)
	snap = Vector3(-1.2, 1.1, 2.8)
	part("toucan_base")
	_crown = Node3D.new()
	_crown.position = TOP
	add_child(_crown)
	part("toucan_crown", _crown)
	for i in CNT:
		var v := Node3D.new()
		add_child(v)
		part("toucan_vine", v)
		_vines.push_back(v)
		var n := Node3D.new()
		add_child(n)
		part("toucan_bird%d" % (i % 3), n)
		_birds.push_back(n)
		for g: float in [1.0, -1.0]:
			var w := Node3D.new()
			w.position = Vector3(g * 0.36, 0.26, 0.16)
			w.scale.x = g
			n.add_child(w)
			part("toucan_wing", w)
			_wings.push_back(w)
		for x: float in [-0.22, 0.22]:
			seat(n, Vector3(x, 0.46, -0.12))
	_place(0.0)


func _place(dt: float) -> void:
	var up := smoothstep(0.0, 1.0, pw) if state == RUN else pw * 0.4
	var lean := _by(0.07, 0.09, 0.11) * up
	_crown.basis = Basis(Vector3(cos(_t * 0.45), 0, sin(_t * 0.45)), lean) * Basis(Vector3.UP, _a)
	for i in CNT:
		var a := _a + TAU * i / CNT
		var out := Vector3(sin(a), 0, cos(a))
		var mine := player_seat >= 0 and player_seat / 2 == i
		var y := 0.42 + up * (1.55 + sin(_t * 0.7 + i * TAU / CNT * 2.0) * _by(0.55, 0.65, 0.75)) + (drive.y * 0.6 * pw if mine else 0.0)
		var n := _birds[i]
		var py := lerpf(n.position.y, y, minf(1.0, dt * 1.7)) if dt > 0.0 else y
		var fwd := Vector3.UP.cross(out).normalized()
		var climb := clampf((y - py) * 0.5, -0.22, 0.22)
		n.position = Vector3(0, py, -1.0) + out * lerpf(2.75, 3.4, up)
		n.basis = Basis.looking_at(-(fwd + Vector3.UP * climb), (Vector3.UP - out * 0.17 * up).normalized())
		var from := _crown.position + _crown.basis * (Vector3(sin(TAU * i / CNT), 0, cos(TAU * i / CNT)) * 2.7)
		var to := n.position + n.basis * Vector3(0, HOOK, -0.78)
		_vines[i].position = from
		_vines[i].basis = Basis.looking_at(-(to - from).normalized(), out).scaled_local(Vector3(1, 1, from.distance_to(to)))
		var flap := sin(_t * (3.0 + 5.0 * maxf(0.0, climb)) + i * 1.7) * lerpf(0.08, 0.44, up)
		_wings[i * 2].rotation.z = 0.10 + flap
		_wings[i * 2 + 1].rotation.z = -(0.10 + flap)


func _run(dt: float) -> void:
	pw = _ease(4.0)
	_t += dt
	_a += dt * _by(0.46, 0.50, 0.54) * pw
	arms_up = false
	_place(dt)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.5)
	_t += dt * 0.7
	_place(dt)
