class_name BeeRide
extends Ride
## Bienenflug: jede Biene fliegt auf ihrer eigenen Höhe. Der Spieler steuert seine selbst.

const CNT := 8
var _hive: Node3D
var _arms: Array[Node3D] = []
var _bees: Array[Node3D] = []
var _lift := PackedFloat32Array()
var _angle := 0.0
var _roll := PackedFloat32Array()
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
		steer = "Vorwärts: höher. Rückwärts: tiefer. Links oder rechts: Rolle!" if level == 3 else "Vorwärts: höher fliegen. Rückwärts: tiefer"


## Super: höher und wilder. Mega: Der ganze Bienenstock startet, und die Bienen fliegen Rollen.
func _place() -> void:
	_air = pw * _by(0.0, 0.5, 2.4)
	_hive.position.y = _air
	_stretch(_col, _air)
	_hive.rotation.y = _angle
	for i in CNT:
		if _roll.size() <= i:
			_roll.push_back(0.0)
		var a := TAU * i / CNT
		_arms[i].basis = Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -_lift[i])
		var b := Basis(Vector3.UP, _angle + a + PI * 0.5) * Basis(Vector3.BACK, -_by(0.25, 0.4, 0.4) * pw + _roll[i])
		var up := Vector3.UP * 0.55 * float(level == 3)
		_bees[i].transform = Transform3D(b, _hive.transform * _arms[i].transform * Vector3(0, 0.0, 2.75) + up - b * up)


func _run(dt: float) -> void:
	pw = _ease(2.5)
	_angle += dt * _by(1.05, 1.5, 1.85) * pw
	for i in CNT:
		var want := 0.22 + sin(run_t * _by(0.8, 1.2, 1.5) + i * 1.9) * _by(0.42, 0.6, 0.65)
		for g in 2:
			if (riders[i * 2 + g] != null and riders[i * 2 + g].is_player) or player_seat == i * 2 + g:
				want = _lift[i] + drive.y * 0.6
		_lift[i] = move_toward(_lift[i], lerpf(-0.32, clampf(want, -0.3, _by(0.75, 0.9, 1.0)), pw), dt * _by(0.7, 1.1, 1.5))
		if level == 3:
			var mine := player_seat / 2 == i and player_seat >= 0
			for g in 2:
				mine = mine or (riders[i * 2 + g] != null and riders[i * 2 + g].is_player)
			if mine and absf(drive.x) > 0.3:
				_roll[i] += drive.x * dt * 6.0
			else:
				var goal := roundf(_roll[i] / TAU) * TAU
				if not mine and run_t > 4.0 and run_t < duration - 5.0:
					goal = TAU * floorf((run_t + i * 0.7) / 3.2)
				_roll[i] = move_toward(_roll[i], goal, dt * 5.5)
	arms_up = pw > 0.9 and fmod(run_t, 6.0) > 4.0
	_place()


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	for i in CNT:
		if i < _roll.size():
			_roll[i] = lerp_angle(_roll[i], 0.0, minf(1.0, dt * 5.0))
		_lift[i] = move_toward(_lift[i], -0.32, dt * 0.8)
	_place()
