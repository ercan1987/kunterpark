class_name BrontoRide
extends Ride
## Langhalslift: Das Riesentier hält einen Blätterkorb im Maul und hebt ihn langsam über die Baumwipfel.

const TIP := 0.72                  ## so weit vor der Halsspitze hängt der Korb
var _neck: Node3D
var _head: Node3D
var _nest: Node3D
var _turn := 0.0
var _up := 0.0
var _t := 0.0
var _munch := false


func _build() -> void:
	nods = true
	whirls = true
	steer = "Links oder rechts drücken: den Korb drehen"
	cam_off = Vector3(0, 1.16, -0.30)
	snap = Vector3(0.9, 0.9, 2.8)
	part("bronto_base")
	_neck = Node3D.new()
	_neck.position = ModelsDino.SHOULDER
	add_child(_neck)
	part("bronto_neck", _neck)
	_head = Node3D.new()
	add_child(_head)
	part("bronto_head", _head)
	_nest = Node3D.new()
	add_child(_nest)
	part("bronto_nest", _nest)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		seat(_nest, Vector3(sin(a) * 0.60, -1.72, cos(a) * 0.60), a)
	_place()


func _place() -> void:
	var yaw := PI * 0.5 - 0.125 - _turn
	_neck.rotation = Vector3(-_up + 0.03, yaw, 0)
	var dir := _neck.basis.z.normalized()
	var tip := _neck.position + dir * ModelsDino.NECK
	var nod := sin(_t * 0.9) * 0.05
	_head.position = tip
	_head.rotation = Vector3(-_up * 0.25 + nod, yaw, 0)
	var hook := tip + _head.basis * Vector3(0, -0.16, TIP + 0.10)
	_nest.position = hook + Vector3(0, -0.10, 0)
	_nest.rotation = Vector3(sin(_t * 1.1) * 0.035 * pw, _nest.rotation.y, cos(_t * 0.9) * 0.035 * pw)


func _run(dt: float) -> void:
	pw = _ease(4.0)
	_t += dt
	var u := clampf(run_t / duration, 0.0, 1.0)
	_up = (smoothstep(0.04, 0.34, u) - smoothstep(0.68, 0.96, u)) * _by(0.78, 0.86, 0.94) + sin(_t * 0.8) * 0.03 * pw
	_turn = sin(smoothstep(0.28, 0.76, u) * TAU) * 0.42 - 0.10 * (smoothstep(0.04, 0.34, u) - smoothstep(0.68, 0.96, u))
	_nest.rotation.y += dt * (0.16 + 0.9 * drive.x * float(player_seat >= 0)) * pw
	if u > 0.40 and not _munch:
		_munch = true
		Sfx.at("eat", _head.global_position, 0.5)
	arms_up = u > 0.40 and u < 0.60
	_place()


func _start() -> void:
	_munch = false


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.5)
	_up = move_toward(_up, 0.0, dt * 0.2)
	_turn = move_toward(_turn, 0.0, dt * 0.2)
	_t += dt * 0.6
	_place()
