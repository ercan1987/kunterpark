class_name VolcanoRide
extends Ride
## Vulkan-Katapult: Eine Kugel schießt an Gummiseilen aus dem Krater.

const SIT := 2.45
const MID := 5.9
var _ball: Node3D
var _ropes: Array[Node3D] = []
var _boomed := false
var _burst := 0


func _build() -> void:
	cam_off = Vector3(0, 1.1, 0.15)
	part("volcano_base")
	_ball = Node3D.new()
	add_child(_ball)
	part("volcano_ball", _ball)
	for i in 2:
		var h := Node3D.new()
		h.rotation.y = PI * i
		_ball.add_child(h)
		for x: float in [-0.26, 0.26]:
			seat(h, Vector3(x, -0.4, 0.34))
		var r := Node3D.new()
		add_child(r)
		part("volcano_rope", r)
		_ropes.push_back(r)
	_place(SIT, 0.0)


func _place(y: float, turn: float, flip := 0.0) -> void:
	_ball.position = Vector3(0, y, -1.4)
	_ball.rotation = Vector3(flip, turn, sin(turn * 2.0) * 0.18)
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var from := Vector3(s * 4.4, 9.2, -1.4)
		var d := Vector3(s * 1.0, y, -1.4) - from
		var u := d.normalized()
		var x := Vector3.BACK.cross(u)
		_ropes[i].transform = Transform3D(Basis(x, d, x.cross(u)), from)


func _start() -> void:
	_boomed = false
	_burst = 0


func _run(_dt: float) -> void:
	if run_t < 2.0:
		_place(SIT - 0.12 * smoothstep(0.0, 2.0, run_t) + sin(run_t * 50.0) * 0.02 * run_t, 0.0)
		return
	if not _boomed:
		_boomed = true
		Sfx.at("boom", global_position, 0.7)
		Sfx.at("whee", global_position, 0.6)
		Fx.burst(park, global_transform * Vector3(0, 2.3, -1.4), "lava", 1.4)
	var t := run_t - 2.0
	var home := smoothstep(duration - 4.0, duration - 0.3, run_t)
	if level > 1:
		_eruptions(t, home)
		return
	var y := MID - (MID - SIT) * exp(-t * 0.13) * cos(t * 2.0)
	_place(lerpf(y, SIT, home), lerpf(t * 0.8, roundf((duration - 2.0) * 0.8 / TAU) * TAU, home))
	arms_up = t < 9.0


## Super: höher mit Saltos. Mega: drei Ausbrüche hintereinander, jeder bis hoch über die Türme.
func _eruptions(t: float, home: float) -> void:
	var n := int(_by(1.0, 2.0, 3.0))
	var c := (duration - 2.0) / n
	var k := mini(n - 1, int(t / c))
	if k != _burst:
		_burst = k
		if k > 0:
			Sfx.at("boom", global_position, 0.8)
			Sfx.at("whee", global_position, 0.7)
			Fx.burst(park, global_transform * Vector3(0, 2.3, -1.4), "lava", _by(1.0, 1.8, 2.6))
	var u := t - k * c
	var mid := _by(MID, 6.9, 8.6)
	var y := mid - (mid - SIT) * exp(-u * 0.16) * cos(u * 2.1)
	# vor dem nächsten Ausbruch zurück in den Krater gezogen
	var back := smoothstep(c - 1.7, c - 0.15, u) if k < n - 1 else home
	var turns := TAU * roundf(_by(0.0, 2.0, 4.0))
	_place(lerpf(maxf(y, SIT), SIT, back), TAU * 2.0 * smoothstep(0.0, c - 0.3, u), turns * smoothstep(0.1, c - 1.0, u))
	arms_up = back < 0.3


func _idle(_dt: float) -> void:
	if state == LOAD:
		_place(SIT, 0.0)
