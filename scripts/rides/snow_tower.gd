class_name SnowTower
extends Ride
## Schneemannturm: Der Schal ist die Bahn. Er rutscht den Bauch hinauf bis zum Hals, dort lüpft der Schneemann den Hut, und es geht in Hüpfern hinunter.

const LOW := 0.75
const TOP := 4.35
const CLIMBS := 3
var _car: Node3D
var _head: Node3D
var _hat: Node3D
var _hello := 0.0
var _bow := false


func _build() -> void:
	cam_off = Vector3(0, 1.28, -0.34)
	cam_tilt = -0.32
	nods = true
	part("snowtower_base")
	_car = Node3D.new()
	_car.position = Vector3(0, LOW, -1.0)
	add_child(_car)
	part("snowtower_car", _car)
	for i in 10:
		var a := TAU * (i + 0.5) / 10.0
		seat(_car, Vector3(sin(a) * 1.68, 0.1, cos(a) * 1.68), a)
	_head = Node3D.new()
	_head.position = Vector3(0, 5.35, -1.0)
	add_child(_head)
	part("snowtower_head", _head)
	_hat = Node3D.new()
	_head.add_child(_hat)
	part("snowtower_hat", _hat)
	_lid(0.0)


func _lid(up: float) -> void:
	_hat.position = Vector3(up * 0.30, 0.72 + up * 0.55, -0.04)
	_hat.rotation.z = 0.10 - up * 0.45


## Höhe 0..1: ruhig hinauf, kurz verweilen, in drei weichen Hüpfern hinunter
func _height(t: float) -> float:
	var u := clampf(t / duration, 0.0, 0.9999) * CLIMBS
	var i := int(u)
	var f := u - i
	var top: float = [0.72, 0.88, 1.0][i]
	if f < 0.46:
		return top * smoothstep(0.02, 0.46, f)
	if f < 0.56:
		return top
	var g := (f - 0.56) / 0.40
	if g >= 1.0:
		return 0.0
	if wild:
		return plunge((f - 0.56) * duration / CLIMBS / pace(), top * 16.0, 0.0) / 16.0
	var steps := 3.0
	var s := floorf(g * steps)
	var q := g * steps - s
	return top * (1.0 - (s + q * q * (3.0 - 2.0 * q)) / steps) + sin(q * PI) * 0.035


func _run(dt: float) -> void:
	pw = _ease(2.0)
	var h := _height(run_t)
	var y := lerpf(LOW, TOP + high, h)
	arms_up = y < _car.position.y - 0.02 and h > 0.2
	_car.position.y = lerpf(_car.position.y, y, minf(1.0, dt * 8.0))
	_car.rotation.y += dt * _by(0.16, 0.20, 0.24) * pw
	var up := h > 0.70
	if up and not _bow:
		Sfx.at("slideup", _hat.global_position, 0.35)
	_bow = up
	_hello = move_toward(_hello, 1.0 if up else 0.0, dt * 1.6)
	_lid(smoothstep(0.0, 1.0, _hello))
	_head.rotation.y = sin(run_t * 0.6) * 0.45 * pw
	_head.rotation.x = 0.16 * _hello


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt)
	_car.position.y = lerpf(_car.position.y, LOW + sin(Game.gtime * 1.8) * 0.02, minf(1.0, dt * 3.0))
	_car.rotation.y = lerp_angle(_car.rotation.y, 0.0, minf(1.0, dt * 2.0))
	_hello = move_toward(_hello, 0.0, dt)
	_lid(smoothstep(0.0, 1.0, _hello))
	_head.rotation.y = lerpf(_head.rotation.y, sin(Game.gtime * 0.5) * 0.25, minf(1.0, dt * 2.0))
	_head.rotation.x = lerpf(_head.rotation.x, 0.0, minf(1.0, dt * 2.0))


func _grown() -> void:
	_head.position.y = 5.35 + high
