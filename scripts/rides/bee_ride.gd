class_name BeeRide
extends Ride
## Bienenflug: jede Biene fliegt auf ihrer eigenen Höhe. Der Spieler steuert seine selbst.

const CNT := 8
var _hive: Node3D
var _arms: Array[Node3D] = []
var _bees: Array[Node3D] = []
var _lift := PackedFloat32Array()
var _angle := 0.0
var _air := 0.0
var _col: Node3D


func _build() -> void:
	cam_off = Vector3(0, 1.12, 0.1)
	steer = "Vorwärts: höher fliegen. Rückwärts: tiefer"
	part("bees_base")
	_hive = Node3D.new()
	_hive.position = Vector3(0, 0, -1.0)
	add_child(_hive)
	part("bees_hive", _hive)
	for i in CNT:
		var a := Node3D.new()
		a.position.y = 1.55
		_hive.add_child(a)
		part("bees_arm", a)
		_arms.push_back(a)
		var b := Node3D.new()
		add_child(b)
		part("bees_bee", b)
		_bees.push_back(b)
		_lift.push_back(-0.32)
		for x: float in [-0.19, 0.19]:
			seat(b, Vector3(x, 0.24, -0.12))
	_place()


func _upgrade_parts() -> void:
	if level > 1:
		_col = _column(Vector3(0, 0.1, -1.0), 1.8)


## Super: höher und wilder. Mega: Der ganze Bienenstock startet, und die Bienen fliegen Rollen.
func _place() -> void:
	_air = pw * _by(0.0, 0.3, 0.7)
	_hive.position.y = _air
	_stretch(_col, _air)
	_hive.rotation.y = _angle
	for i in CNT:
		var a := TAU * i / CNT
		_arms[i].basis = Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -_lift[i])
		var b := Basis(Vector3.UP, _angle + a + PI * 0.5) * Basis(Vector3.BACK, -0.12 * pw)
		_bees[i].transform = Transform3D(b, _hive.transform * _arms[i].transform * Vector3(0, 0.0, 2.75))


func _run(dt: float) -> void:
	pw = _ease(2.5)
	_angle += dt * _by(0.75, 0.81, 0.87) * pw
	for i in CNT:
		var want := 0.22 + sin(run_t * 0.5 + i * 1.9) * _by(0.32, 0.36, 0.4)
		for g in 2:
			if (riders[i * 2 + g] != null and riders[i * 2 + g].is_player) or player_seat == i * 2 + g:
				want = _lift[i] + drive.y * 0.6
		_lift[i] = move_toward(_lift[i], lerpf(-0.32, clampf(want, -0.3, 0.75), pw), dt * 0.45)
	arms_up = pw > 0.9 and fmod(run_t, 6.0) > 4.0
	_place()


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	for i in CNT:
		_lift[i] = move_toward(_lift[i], -0.32, dt * 0.8)
	_place()
