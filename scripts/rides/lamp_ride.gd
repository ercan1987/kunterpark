class_name LampRide
extends Ride
## Wunderlampe: Der Dschinni steigt aus der Lampe und hebt sein Tablett mit den Gästen hoch hinauf.

const LOW := 0.42
const AXIS := Vector3(0, 0, -2.45)      ## hier steht die Lampe, darum dreht er sich
var _g: Node3D
var _smoke_: Node3D
var _a := 0.0


func _build() -> void:
	nods = true
	cam_off = Vector3(0, 1.26, -0.50)
	cam_tilt = -0.36
	snap = Vector3(0.25, 2.1, 3.1)
	part("genie_base")
	_smoke_ = Node3D.new()
	_smoke_.position = AXIS + Vector3(0, 1.62, 0)
	add_child(_smoke_)
	part("genie_smoke", _smoke_)
	_g = Node3D.new()
	_g.position = AXIS
	add_child(_g)
	var b := Node3D.new()
	b.position = -AXIS
	_g.add_child(b)
	part("genie_djinn", b)
	for row in 2:
		for i in 4:
			seat(b, Vector3(-0.93 + i * 0.62, [0.76, 0.46][row], -0.25 - 0.50 + row * 0.92))
	_place(LOW)


func _top() -> float:
	return _by(4.2, 4.8, 5.4)


## Aufsteigen mit einem Zögern in der Mitte, oben zweimal wippen, sanft hinunter.
func _height(u: float) -> float:
	if u < 0.36:
		var h := u / 0.36
		return lerpf(LOW, _top(), 0.45 * smoothstep(0.0, 0.42, h) + 0.55 * smoothstep(0.52, 1.0, h))
	if u < 0.70:
		return _top() - (0.5 - 0.5 * cos((u - 0.36) / 0.34 * TAU * 2.0)) * _by(0.9, 1.1, 1.3)
	return lerpf(_top(), LOW, smoothstep(0.70, 0.98, u))


func _place(y: float) -> void:
	_g.position.y = y
	_g.rotation.y = _a
	var h := y + 0.92 - _smoke_.position.y       # bis zum Bauch
	_smoke_.visible = h > 0.02
	var w := lerpf(1.35, 0.95, smoothstep(0.0, 4.0, h))
	_smoke_.scale = Vector3(w, maxf(0.02, h), w)


func _run(dt: float) -> void:
	pw = _ease(2.0)
	var u := run_t / duration
	var y := _height(u)
	arms_up = y < _g.position.y - 0.012 and y > 1.5
	var free := smoothstep(2.2, 4.0, y)              # erst oben hat er Platz zum Drehen
	_a = sin((u - 0.30) * TAU * 1.6) * 0.95 * free
	_smoke_.rotation.y += dt * 1.5
	_g.rotation.z = sin(Game.gtime * 1.1) * 0.025 * free
	_place(y)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt)
	_a = lerp_angle(_a, 0.0, minf(1.0, dt * 2.0))
	_g.rotation.z = 0.0
	_smoke_.rotation.y += dt * 0.5
	_place(lerpf(_g.position.y, LOW + sin(Game.gtime * 1.6) * 0.02 * float(state == LOAD and rider_count() == 0), minf(1.0, dt * 3.0)))
