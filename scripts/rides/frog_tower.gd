class_name FrogTower
extends Ride

const LOW := 1.15
var _car: Node3D
var _last_hop := 0


func _build() -> void:
	part("frog_base")
	_car = Node3D.new()
	_car.position = Vector3(0, LOW, -1.0)
	add_child(_car)
	part("frog_car", _car)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		seat(_car, Vector3(sin(a) * 1.12, 0.1, cos(a) * 1.12), a)


func _height(t: float) -> float:
	var top := Models.FROG_TOP - 0.7
	if level > 1:
		# Super: 3 Raketenstarts, Mega: 5, jeweils mit freiem Fall und hohem Abprall
		var c := duration / _by(1.0, 3.0, 5.0)
		var u := fmod(t, c)
		var rise := _by(1.0, 1.5, 0.95)
		if t > duration - 0.05:
			return LOW
		if u < rise:
			return lerpf(LOW, top, 1.0 - pow(1.0 - u / rise, 3.0))
		u -= rise
		if u < 0.55:
			return top + sin(u * 11.0) * 0.07
		u -= 0.55
		if u < 0.8:
			return lerpf(top, LOW + 0.2, pow(u / 0.8, 2.0))
		u -= 0.8
		var left := c - rise - 1.35
		return LOW + 0.2 * exp(-u) + absf(sin(u * PI * 2.0 / left)) * _by(0.0, 3.0, 3.6) * exp(-u * 0.7)
	# 6 Hüpfer nach oben, kurz warten, plumpsen, nachhopsen – zweimal
	var h := fmod(t, duration * 0.5)
	if h < 5.4:
		var s := h / 0.9
		var k := floorf(s)
		var f := s - k
		var e := ease(clampf(f / 0.55, 0, 1), 0.35)
		return lerpf(LOW, top, (k + e) / 6.0)
	h -= 5.4
	if h < 1.1:
		return top + sin(h * 9.0) * 0.06
	h -= 1.1
	if h < 0.85:
		return lerpf(top, LOW + 0.3, pow(h / 0.85, 2.0))
	h -= 0.85
	return LOW + 0.3 * exp(-h * 1.5) + absf(sin(h * 3.4)) * 2.6 * exp(-h * 0.95)


func _run(_dt: float) -> void:
	var y := _height(run_t)
	arms_up = y < _car.position.y - 0.04
	if arms_up and _last_hop == 0:
		Sfx.at("whee", global_position, 0.7)
		_last_hop = 1
	elif not arms_up:
		if _last_hop == 1 and y < LOW + 1.0:
			Sfx.at("boing", global_position, 0.6)
		_last_hop = 0
	var v := y - _car.position.y
	_car.position.y = y
	_car.scale = Vector3(1.0 - clampf(v, -0.2, 0.2) * 0.35, 1.0 + clampf(v, -0.2, 0.2) * 0.5, 1.0 - clampf(v, -0.2, 0.2) * 0.35)
	_car.rotation.y = sin(run_t * 0.6) * 0.35
	if level > 1:
		_car.rotation.y = TAU * _by(0.0, 2.0, 7.0) * smoothstep(0.0, duration, run_t)


func _idle(dt: float) -> void:
	_car.position.y = lerpf(_car.position.y, LOW + sin(Game.gtime * 2.0) * 0.03, minf(1.0, dt * 3.0))
	_car.rotation.y = lerp_angle(_car.rotation.y, 0.0, minf(1.0, dt * 2.0))
	_car.scale = Vector3.ONE
