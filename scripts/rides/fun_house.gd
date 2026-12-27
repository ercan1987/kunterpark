class_name FunHouse
extends Ride
## Lachhaus: Hier wird gelaufen! Wackelplatten, Drehtonne, Zerrspiegel, Bällebad und Rutsche.

const GAP := 1.6
var _pose := PackedInt32Array()


func _build() -> void:
	snap = Vector3.ZERO                    # innen ist es zu eng für ein Foto
	part("fun_base")
	for i in 10:
		seat(self, Vector3.ZERO)
		_pose.push_back(0)
	_place(0.0)


func _air() -> float:
	return _by(0.0, 0.7, 0.7)


func _land() -> Vector3:
	return Vector3(5.9, 0.2, 2.4) if level == 1 else Vector3(5.0, 0.1, 1.9)


func pose_of(i: int) -> int:
	return _pose[i]


func _place(t: float) -> void:
	var fast := 1.0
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
			if level > 1:
				var h := s.position
				if h.y < 2.0 and u * fast < 6.0:
					# Wackelplatten werfen einen hoch
					s.position.y += absf(sin(u * fast * PI)) * _by(0.0, 0.1, 0.16)
					_pose[i] = 4
				if u > total:
					# Die Rutsche endet als Sprungschanze
					var g := (u - total) / _air()
					s.position = Vector3(5.9, 0.2, 2.4).lerp(_land(), g) + Vector3.UP * sin(g * PI) * _by(0.0, 0.35, 0.5)
					_pose[i] = 3
			s.rotation.y = lerp_angle(s.rotation.y, w[2], 0.25)


func _start() -> void:
	var last := 0
	for i in riders.size():
		if riders[i] != null or i == player_seat:
			last = i
	duration = ModelsRides.FUN_TIME / 1.0 + _air() + last * GAP + 1.8


func _run(_dt: float) -> void:
	_place(run_t)


func _idle(_dt: float) -> void:
	if state == LOAD:
		_place(0.0)
