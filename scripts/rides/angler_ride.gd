class_name AnglerRide
extends Ride
## Eisangler: Walter Walross dreht sich mit sechs Angeln. An jeder zappelt ein Fisch mit zwei Plätzen: hinab zum Wasser, hinauf in die Luft.

const CNT := 6
const TIP := Vector3(0, 3.55, 2.55)
const MID := Vector3(0, 0.62, -1.0)
var _hub: Node3D
var _lines: Array[Node3D] = []
var _fish: Array[Node3D] = []
var _y: Array[float] = []
var _wet: Array[bool] = []
var _beat := 0.0


func _build() -> void:
	nods = true
	cam_off = Vector3(0, 1.28, -0.52)
	snap = Vector3(0.7, 1.35, 2.5)
	part("angler_base")
	_hub = Node3D.new()
	_hub.position = MID
	add_child(_hub)
	part("angler_mid", _hub)
	for i in CNT:
		var arm := Node3D.new()
		arm.rotation.y = TAU * i / CNT
		_hub.add_child(arm)
		part("angler_rod", arm)
		var l := Node3D.new()
		l.position = TIP
		arm.add_child(l)
		part("angler_line", l)
		_lines.push_back(l)
		var f := Node3D.new()
		f.rotation.y = PI * 0.5                # schaut in Fahrtrichtung
		arm.add_child(f)
		part("angler_fish%d" % (i % 3), f)
		_fish.push_back(f)
		_y.push_back(1.35)
		_wet.push_back(false)
		for x: float in [-0.22, 0.22]:
			seat(f, Vector3(x, 0.32, -0.02))
	_place(1.0)


## Länge der Schnur je Fisch
func _place(dt: float) -> void:
	for i in CNT:
		var want := 1.70
		if state == RUN:
			var u := _beat * 0.9 + i * TAU / CNT * 2.0
			want = lerpf(1.70, 1.35 - (0.5 + 0.5 * sin(u)) * _by(0.95, 1.05, 1.15) + (0.5 - 0.5 * sin(u)) * 0.72, pw)
			var twitch := maxf(0.0, sin(u * 0.5 + i)) * pw
			want += sin(_beat * 7.0 + i * 2.0) * 0.05 * twitch
		_y[i] = lerpf(_y[i], want, minf(1.0, dt * 3.5))
		var len_ := _y[i]
		_lines[i].scale.y = len_
		_fish[i].position = TIP - Vector3(0, len_ + 1.55, 0)
		_fish[i].rotation.x = clampf((want - _y[i]) * 0.5, -0.22, 0.22)
		_fish[i].rotation.z = sin(_beat * 1.6 + i * 1.3) * 0.05 * pw
		var low := _fish[i].position.y < 0.0
		if low and not _wet[i] and state == RUN:
			Fx.burst(park, _fish[i].global_position + Vector3.UP * 0.1, "splash", 0.6)
			Sfx.at("splash", _fish[i].global_position, 0.3)
		_wet[i] = low


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_hub.rotation.y += dt * _by(0.42, 0.46, 0.50) * pw
	_beat += dt * _by(1.0, 1.08, 1.16)
	arms_up = fmod(run_t, 6.0) > 4.4
	_place(dt)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_beat += dt * 0.5
	_place(dt)
