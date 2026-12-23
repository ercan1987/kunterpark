class_name FunHouse
extends Ride
## Lachhaus: Hier wird gelaufen! Wackelplatten, Drehtonne, Zerrspiegel, Bällebad und Rutsche.

const GAP := 1.6
var _pose := PackedInt32Array()


func _build() -> void:
	cam_off = Vector3(0, 1.0, 0.2)
	part("fun_base")
	for i in 10:
		seat(self, Vector3.ZERO)
		_pose.push_back(0)
	_place(0.0)


func _air() -> float:
	return _by(0.0, 1.3, 2.0)


func _land() -> Vector3:
	return Vector3(5.9, 0.2, 2.4) if level == 1 else Vector3(3.0, 0.1, 1.9)


func pose_of(i: int) -> int:
	return _pose[i]


func _place(t: float) -> void:
	var fast := _by(1.0, 1.3, 1.55)
	var total := ModelsRides.FUN_TIME / fast
	for i in seats.size():
		var u := t - i * GAP
		var s := seats[i]
		if u <= 0.0:
			# in der Reihe warten, dann zum Eingang laufen
			var go := smoothstep(-1.5, 0.0, u)
			s.position = Vector3(-6.2 + i * 0.5, 0.1, 1.72).lerp(ModelsRides.fun_walk(0.0)[0], go)
			s.rotation.y = -PI * 0.5 if go > 0.0 and i > 1 else 0.0
			_pose[i] = 1 if go > 0.0 else 0
		elif u >= total + _air():
			var go := smoothstep(0.0, 1.5, u - total - _air())
			s.position = _land().lerp(Vector3(6.2 - i * 0.5, 0.1, 1.72), go)
			s.rotation.y = 0.0
			_pose[i] = 4 if go >= 1.0 else 1
		else:
			var w := ModelsRides.fun_walk(minf(u, total) * fast)
			s.position = w[0]
			_pose[i] = w[1]
			var turn := Basis.IDENTITY
			if level > 1:
				var h := s.position
				if h.y < 2.0 and u * fast < 6.0:
					# Wackelplatten werfen einen hoch
					s.position.y += absf(sin(u * fast * PI)) * _by(0.0, 0.7, 1.1)
					_pose[i] = 4
				elif level == 3 and h.x > 0.3 and h.x < 2.9 and absf(h.y - 2.55) < 0.1:
					# durch die Drehtonne einmal über Kopf
					var g := (2.9 - h.x) / 2.6
					turn = Basis(Vector3.RIGHT, TAU * g)
					s.position += Vector3.UP * 0.8 - turn * (Vector3.UP * 0.8)
				if u > total:
					# Die Rutsche endet als Sprungschanze
					var g := (u - total) / _air()
					s.position = Vector3(5.9, 0.2, 2.4).lerp(_land(), g) + Vector3.UP * sin(g * PI) * _by(0.0, 2.6, 6.5)
					turn = Basis(Vector3.RIGHT, -TAU * _by(0.0, 1.0, 3.0) * smoothstep(0.05, 0.95, g))
					s.position += Vector3.UP * 0.5 - turn * (Vector3.UP * 0.5)
					_pose[i] = 3
			if turn != Basis.IDENTITY:
				s.basis = turn if u > total else turn * Basis(Vector3.UP, w[2])
				continue
			s.rotation.x = 0.0
			s.rotation.z = 0.0
			s.rotation.y = lerp_angle(s.rotation.y, w[2], 0.25)


func _start() -> void:
	var last := 0
	for i in riders.size():
		if riders[i] != null or i == player_seat:
			last = i
	duration = ModelsRides.FUN_TIME / _by(1.0, 1.3, 1.55) + _air() + last * GAP + 1.8


func _run(_dt: float) -> void:
	_place(run_t)


func _idle(_dt: float) -> void:
	if state == LOAD:
		_place(0.0)
