class_name GeyserRide
extends Ride
## Geysirhüpfer: Sechs Steinplatten reiten auf Wassersäulen. Es blubbert, dann hebt der Geysir sie sanft hoch.

const CNT := 6
const R := 2.75
var _plates: Array[Node3D] = []
var _jets: Array[Node3D] = []
var _y: Array[float] = []
var _was: Array[bool] = []
var _t := 0.0


func _build() -> void:
	nods = true
	cam_off = Vector3(0, 1.24, -0.42)
	snap = Vector3(0.7, 0.9, 2.7)
	part("geysers_base")
	for i in CNT:
		var a := TAU * i / CNT
		var j := Node3D.new()
		j.position = Vector3(sin(a) * R, 0.16, -1.0 + cos(a) * R)
		add_child(j)
		part("geysers_jet", j)
		_jets.push_back(j)
		var n := Node3D.new()
		n.position = Vector3(sin(a) * R, 0, -1.0 + cos(a) * R)
		n.rotation.y = a
		add_child(n)
		part("geysers_seat%d" % (i % 3), n)
		_plates.push_back(n)
		_y.push_back(0.0)
		_was.push_back(false)
		for x: float in [-0.25, 0.25]:
			seat(n, Vector3(x, 0.0, -0.02))
	_place(0.0)


func _place(dt: float) -> void:
	for i in CNT:
		var u := fposmod(_t * 0.13 - (i * 2 % CNT) / float(CNT) - i / 12.0 * 0.0, 1.0)
		var want := smoothstep(0.08, 0.36, u) * smoothstep(0.98, 0.62, u) * _by(1.9, 2.2, 2.5) * pw
		_y[i] = lerpf(_y[i], want, minf(1.0, dt * 4.0)) if dt > 0.0 else 0.0
		var wave := sin(_t * 2.6 + i * 1.7) * 0.06 * smoothstep(0.2, 1.0, _y[i])
		_plates[i].position.y = 1.22 + _y[i] + wave
		var tilt := smoothstep(0.2, 1.4, _y[i])
		_plates[i].rotation = Vector3(sin(_t * 1.5 + i) * 0.045 * tilt, TAU * i / CNT, cos(_t * 1.2 + i * 2.0) * 0.045 * tilt)
		_jets[i].scale = Vector3(1.0 + 0.05 * sin(_t * 9.0 + i), maxf(0.05, _y[i] + wave + 0.34), 1.0 + 0.05 * cos(_t * 8.0 + i))
		_jets[i].rotation.y = _t * 1.6 + i
		_jets[i].visible = _y[i] > 0.05
		var high := _y[i] > 0.25
		if high and not _was[i] and state == RUN:
			Fx.burst(park, _jets[i].global_position + Vector3.UP * 0.4, "splash", 0.8)
			Sfx.at("steam", _jets[i].global_position, 0.30)
		_was[i] = high


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_t += dt
	arms_up = fmod(run_t, 7.0) > 5.0
	_place(dt)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_t += dt * 0.3
	_place(maxf(dt, 0.0001))
