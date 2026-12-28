class_name ChameleonRide
extends Ride
## Chamäleonkreisel: Käferwagen auf einer schwankenden Blätterscheibe. In der Mitte schnappt ein Chamäleon nach einer Fliege, und bei jedem Schnapper wechselt es die Farbe.

const CNT := 8
const MID := Vector3(0, 0.92, -1.0)
const MOUTH := Vector3(0, 1.30, 1.62)
var _disc: Node3D
var _cham: Node3D
var _skins: Array[Node3D] = []
var _eyes: Array[Node3D] = []
var _look: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var _tongue: Node3D
var _tip: Node3D
var _fly: Node3D
var _hue := 0
var _t := 0.0
var _snap := 6.0                   ## Uhr bis zum nächsten Schnapper
var _pulse := 0.0
var _gaze := 0.0


func _build() -> void:
	cam_off = Vector3(0, 1.28, -0.58)
	snap = Vector3(-1.0, 1.1, 2.6)
	part("chameleon_base")
	part("chameleon_perch", self)
	(get_child(-1) as Node3D).position = Vector3(0, 0, -1.0)
	_disc = Node3D.new()
	_disc.position = MID
	add_child(_disc)
	part("chameleon_disc", _disc)
	for i in CNT:
		var a := TAU * i / CNT
		var n := Node3D.new()
		n.position = Vector3(sin(a), 0, cos(a)) * 2.72 + Vector3(0, 0.05, 0)
		n.rotation.y = a + PI * 0.5
		_disc.add_child(n)
		part("chameleon_bug%d" % (i % 3), n)
		for x: float in [-0.19, 0.19]:
			seat(n, Vector3(x, 0.40, -0.10))
	_cham = Node3D.new()
	_cham.position = Vector3(0, 1.42, -1.0)
	add_child(_cham)
	for i in 4:
		var s := Node3D.new()
		_cham.add_child(s)
		part("chameleon_skin%d" % i, s)
		s.visible = i == 0
		_skins.push_back(s)
	for g: float in [-1.0, 1.0]:
		var e := Node3D.new()
		e.position = Vector3(g * 0.42, 1.62, 1.02)
		_cham.add_child(e)
		part("chameleon_eye", e)
		_eyes.push_back(e)
	_tongue = Node3D.new()
	_cham.add_child(_tongue)
	part("chameleon_tongue", _tongue)
	_tip = Node3D.new()
	_cham.add_child(_tip)
	part("chameleon_tip", _tip)
	_fly = Node3D.new()
	add_child(_fly)
	part("chameleon_fly", _fly)
	_place(0.0)


func _place(dt: float) -> void:
	_disc.basis = Basis(Vector3(cos(_t * 0.55), 0, sin(_t * 0.55)), _by(0.075, 0.095, 0.115) * pw) * Basis(Vector3.UP, _disc_a)
	# Fliege kreist, das Chamäleon dreht sich ihr nach
	var fa := _t * 0.42
	var p := Vector3(sin(fa) * 2.7, 3.35 + sin(_t * 1.7) * 0.28, -1.0 + cos(fa) * 2.7)
	_fly.position = p
	_fly.rotation = Vector3(0, fa + PI * 0.5, sin(_t * 17.0) * 0.12)
	_cham.rotation.y = lerp_angle(_cham.rotation.y, fa, minf(1.0, dt * 1.4))
	_cham.position.y = 1.42 + sin(_t * 1.3) * 0.02
	_snap -= dt
	var q := 0.0
	if _snap < 0.0:
		var before := _snap + dt
		q = sin(clampf(-_snap / 0.55, 0.0, 1.0) * PI)
		if before > -0.27 and _snap <= -0.27:              # erwischt? Nein, die Fliege ist frecher
			_hue = (_hue + 1) % 4
			for i in 4:
				_skins[i].visible = i == _hue
			_pulse = 1.0
			Sfx.at("pop", _cham.global_position, 0.35)
			Fx.burst(park, _fly.global_position, "stars", 0.6)
		if _snap < -0.55:
			_snap = randf_range(4.0, 7.0) if state == RUN else randf_range(9.0, 14.0)
	var to := _cham.transform.affine_inverse() * p
	var dir := to - MOUTH
	_tongue.visible = q > 0.02
	_tip.visible = q > 0.02
	if q > 0.02:
		_tongue.position = MOUTH
		_tongue.basis = Basis.looking_at(-dir.normalized(), Vector3.UP).scaled_local(Vector3(1, 1, dir.length() * q))
		_tip.position = MOUTH + dir * q * 0.96
	_pulse = move_toward(_pulse, 0.0, dt * 1.8)
	_cham.scale = Vector3(1.0 + sin(_pulse * PI) * 0.06, 1.0 - sin(_pulse * PI) * 0.05, 1.0 + sin(_pulse * PI) * 0.06)
	_gaze -= dt
	if _gaze < 0.0:                                         # jedes Auge schaut woandershin
		_gaze = randf_range(0.7, 1.8)
		_look[randi() % 2] = Vector2(randf_range(-0.6, 0.5), randf_range(-0.5, 0.9))
	for i in 2:
		var g := -1.0 if i == 0 else 1.0
		_eyes[i].rotation = Vector3(lerpf(_eyes[i].rotation.x, _look[i].x, minf(1.0, dt * 6.0)), lerpf(_eyes[i].rotation.y, g * (0.55 + _look[i].y), minf(1.0, dt * 6.0)), 0)


var _disc_a := 0.0

func _run(dt: float) -> void:
	pw = _ease(3.0)
	_t += dt
	_disc_a += dt * _by(0.50, 0.55, 0.60) * pw
	arms_up = false
	_place(dt)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_t += dt * 0.6
	_place(dt)
