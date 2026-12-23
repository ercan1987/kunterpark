class_name TowerSlide
extends Ride
## Riesenrutsche: innen hochklettern, außen auf der Matte runtersausen.

const GAP := 1.35
const CLIMB := 2.4
const DOWN := 6.6
var _done_x := [-1.4, 1.4, -0.7, 0.7, -2.1, 2.1, 0.0, 0.0]
var _yelled := 0


func _build() -> void:
	cam_off = Vector3(0, 0.95, 0.1)
	part("slide_base")
	for i in 8:
		var s := seat(self, Vector3.ZERO)
		var m := part("slide_mat", s)
		m.position.y = 0.26
	_place(0.0)


func _place(t: float) -> void:
	for i in seats.size():
		var s := seats[i]
		var u := t - i * GAP
		var p: Vector3
		var yaw := 0.0
		if u <= 0.0:
			p = Vector3(0.55, 0.0, 0.55)
		elif u < CLIMB:
			p = Vector3(0, u / CLIMB * ModelsMore.SLIDE_H, 0)
		elif u < CLIMB + DOWN:
			var f := (u - CLIMB) / DOWN
			f = f * 0.7 + f * f * 0.3
			p = ModelsMore.slide_point(f)
			var q := ModelsMore.slide_point(minf(1.0, f + 0.01)) - ModelsMore.slide_point(maxf(0.0, f - 0.01))
			yaw = atan2(q.x, q.z)
		else:
			p = Vector3(_done_x[i], 0.12, 2.35 + minf(0.3, (u - CLIMB - DOWN)))
		s.position = p + Vector3(0, -0.24, -1.0)
		s.rotation.y = yaw


func _run(_dt: float) -> void:
	_place(run_t)
	arms_up = true
	var n := int((run_t - CLIMB) / GAP)
	if n != _yelled and n >= 0 and n < 8 and riders[n] != null:
		_yelled = n
		Sfx.at("whee", global_position, 0.4)


func _idle(_dt: float) -> void:
	if state == LOAD:
		_place(0.0)


func _start() -> void:
	_yelled = -1
	# nur so lange laufen, wie Kinder drauf sind
	var last := 0
	for i in riders.size():
		if riders[i] != null or i == player_seat:
			last = i
	duration = CLIMB + DOWN + last * GAP + 0.5
