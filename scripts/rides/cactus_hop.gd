class_name CactusHop
extends Ride
## Kaktushüpfer: Der Blütenring hüpft am großen Kaktus hinauf, mal hoch, mal nur ein bisschen, und plumpst weich zurück.

const LOW := 0.72
const TOP := 3.05
var _car: Node3D
var _hops: Array = []              ## Höhen, bei jeder Fahrt andere


func _build() -> void:
	cam_off = Vector3(0, 1.26, -0.32)
	cam_tilt = -0.34
	nods = true
	part("cactus_base")
	_car = Node3D.new()
	_car.position = Vector3(0, LOW, -1.0)
	add_child(_car)
	part("cactus_car", _car)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		seat(_car, Vector3(sin(a) * 1.12, 0.1, cos(a) * 1.12), a)
	_roll()


func _roll() -> void:
	_hops = [0.25]
	for i in 7:
		_hops.push_back(clampf(float(_hops[-1]) + randf_range(0.15, 0.4) * (1.0 if float(_hops[-1]) < 0.45 or randf() < 0.45 else -1.0), 0.2, 0.9))
	_hops[4] = 1.0
	_hops[7] = 0.45


func _start() -> void:
	_roll()


func _height(t: float) -> float:
	var u := clampf(t / duration, 0.0, 0.999) * _hops.size()
	var i := int(u)
	var f := u - i
	var a := 0.0 if i == 0 else float(_hops[i - 1]) * 0.55
	var b := 0.0 if i == _hops.size() - 1 else float(_hops[i]) * 0.55
	var h := lerpf(a, b, smoothstep(0.0, 1.0, f)) + (float(_hops[i]) - maxf(a, b)) * sin(f * PI)
	return lerpf(LOW, TOP, clampf(h, 0.0, 1.0))


func _run(dt: float) -> void:
	pw = _ease(2.0)
	var y := _height(run_t)
	arms_up = y < _car.position.y - 0.02 and y > LOW + 0.5
	_car.position.y = lerpf(_car.position.y, y, minf(1.0, dt * 9.0))
	_car.rotation.y = sin(run_t * 0.5) * _by(0.45, 0.6, 0.8) * pw


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt)
	_car.position.y = lerpf(_car.position.y, LOW + sin(Game.gtime * 2.0) * 0.03, minf(1.0, dt * 3.0))
	_car.rotation.y = lerp_angle(_car.rotation.y, 0.0, minf(1.0, dt * 2.0))
