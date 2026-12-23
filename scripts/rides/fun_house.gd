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


func pose_of(i: int) -> int:
	return _pose[i]


func _place(t: float) -> void:
	for i in seats.size():
		var u := t - i * GAP
		var s := seats[i]
		if u <= 0.0:
			# in der Reihe warten, dann zum Eingang laufen
			var go := smoothstep(-1.5, 0.0, u)
			s.position = Vector3(-6.2 + i * 0.5, 0.1, 1.72).lerp(ModelsRides.fun_walk(0.0)[0], go)
			s.rotation.y = -PI * 0.5 if go > 0.0 and i > 1 else 0.0
			_pose[i] = 1 if go > 0.0 else 0
		elif u >= ModelsRides.FUN_TIME:
			var go := smoothstep(0.0, 1.5, u - ModelsRides.FUN_TIME)
			s.position = Vector3(5.9, 0.2, 2.4).lerp(Vector3(6.2 - i * 0.5, 0.1, 1.72), go)
			s.rotation.y = 0.0
			_pose[i] = 4 if go >= 1.0 else 1
		else:
			var w := ModelsRides.fun_walk(u)
			s.position = w[0]
			_pose[i] = w[1]
			s.rotation.y = lerp_angle(s.rotation.y, w[2], 0.25)


func _start() -> void:
	var last := 0
	for i in riders.size():
		if riders[i] != null or i == player_seat:
			last = i
	duration = ModelsRides.FUN_TIME + last * GAP + 1.8


func _run(_dt: float) -> void:
	_place(run_t)


func _idle(_dt: float) -> void:
	if state == LOAD:
		_place(0.0)
