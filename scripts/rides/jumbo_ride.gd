class_name JumboRide
extends Ride
## Elefantendusche: Sechs kleine Elefanten stapfen um den Teich, Mama duscht alle nass. Wer mitfährt, spritzt selbst.

const CNT := 6
const R := 3.05
var _calves: Array[Node3D] = []
var _noses: Array[Node3D] = []
var _jets: Array[CPUParticles3D] = []
var _mama: Node3D
var _nose: Node3D
var _a := 0.0
var _t := 0.0


func _build() -> void:
	steer = "Vorwärts drücken: mit dem Rüssel spritzen!"
	cam_off = Vector3(0, 1.32, -0.58)
	snap = Vector3(-1.4, 1.2, 2.9)
	part("jumbo_base")
	_mama = Node3D.new()
	_mama.position = Vector3(0, 0.66, -1.0)
	add_child(_mama)
	part("jumbo_mama", _mama)
	_nose = Node3D.new()
	_nose.position = Vector3(0, 1.67, 1.31)
	_mama.add_child(_nose)
	part("jumbo_nose", _nose)
	_jet(_nose, Vector3(0, 0.98, 0.95), 1.0)
	for i in CNT:
		var n := Node3D.new()
		add_child(n)
		part("jumbo_calf%d" % (i % 3), n)
		_calves.push_back(n)
		var t := Node3D.new()
		t.position = Vector3(0, 1.15, 0.90)
		n.add_child(t)
		part("jumbo_trunk%d" % (i % 3), t)
		_noses.push_back(t)
		_jet(t, Vector3(0, 0.66, 0.64), 0.75)
		for x: float in [-0.21, 0.21]:
			seat(n, Vector3(x, 1.55, -0.14))
	_place(0.0)


func _jet(to: Node3D, at: Vector3, s: float) -> void:
	var j := Fx.jet()
	j.position = at
	j.rotation.x = -0.75
	j.scale = Vector3.ONE * s
	j.emitting = false
	to.add_child(j)
	_jets.push_back(j)


func _place(dt: float) -> void:
	_mama.rotation.y = -_a * 0.6 + sin(_t * 0.5) * 0.2
	_nose.rotation.x = sin(_t * 0.8) * 0.12 - 0.10 * pw
	_mama.position.y = 0.66 + absf(sin(_t * 1.1)) * 0.03
	for i in CNT:
		var a := _a + TAU * i / CNT
		var out := Vector3(sin(a), 0, cos(a))
		var n := _calves[i]
		var step := _t * 2.4 + i * 1.9
		n.position = Vector3(0, 0.13 + absf(sin(step)) * _by(0.07, 0.09, 0.11) * pw, -1.0) + out * R
		n.basis = Basis.looking_at(-Vector3.UP.cross(out).normalized(), Vector3.UP) * Basis(Vector3.BACK, sin(step) * 0.045 * pw) * Basis(Vector3.RIGHT, cos(step * 2.0) * 0.02 * pw)
		var mine := false
		for g in 2:
			mine = mine or player_seat == i * 2 + g or not riders.is_empty() and riders[i * 2 + g] != null and riders[i * 2 + g].is_player
		var on := state == RUN and pw > 0.6 and (drive.length() > 0.2 if mine else fmod(_t + i * 1.7, 6.0) < 1.7)
		_jets[i + 1].emitting = on
		_noses[i].rotation.x = lerpf(_noses[i].rotation.x, -0.22 if on else 0.55 + sin(_t * 1.3 + i) * 0.14, minf(1.0, dt * 5.0)) if dt > 0.0 else 0.55
	_jets[0].emitting = state == RUN and pw > 0.5 and fmod(_t, 7.0) < 4.2


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_t += dt
	_a += dt * _by(0.40, 0.44, 0.48) * pw
	arms_up = fmod(_t, 7.0) < 1.6
	_place(dt)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.7)
	_t += dt * 0.6
	_place(dt)
