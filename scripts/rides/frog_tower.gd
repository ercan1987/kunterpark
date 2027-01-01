class_name FrogTower
extends Ride

const LOW := 1.15
var _car: Node3D


func _build() -> void:
	cam_off = Vector3(0, 1.26, -0.32)
	cam_tilt = -0.42
	nods = true
	part("frog_base")
	_car = Node3D.new()
	_car.position = Vector3(0, LOW, -1.0)
	add_child(_car)
	part("frog_car", _car)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		seat(_car, Vector3(sin(a) * 1.12, 0.1, cos(a) * 1.12), a)


func _height(t: float) -> float:
	var top := Models.FROG_TOP - 0.7 + high
	# sechs sanfte Hüpfer nach oben, kurz schauen, langsam wieder hinunter
	var u := t / duration
	if u < 0.42:
		var hops := 6.0 + 3.0 * (tall - 1)
		var h := u / 0.42 * hops
		var k := minf(floorf(h), hops - 1.0)
		return lerpf(LOW, top, (k + smoothstep(0.0, 0.8, h - k)) / hops)
	if u < 0.55:
		return top
	if wild:
		return plunge((u - 0.55) * duration / pace(), top, LOW)
	return lerpf(top, LOW, smoothstep(0.55, 0.98, u))


func _run(_dt: float) -> void:
	var y := _height(run_t)
	arms_up = y < _car.position.y - 0.04
	_car.position.y = y
	_car.rotation.y = sin(run_t * 0.6) * 0.35


func _idle(dt: float) -> void:
	_car.position.y = lerpf(_car.position.y, LOW + sin(Game.gtime * 2.0) * 0.03, minf(1.0, dt * 3.0))
	_car.rotation.y = lerp_angle(_car.rotation.y, 0.0, minf(1.0, dt * 2.0))
	_car.scale = Vector3.ONE
