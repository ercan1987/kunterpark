class_name EggRide
extends Ride
## Eiertanz: Sechs Eier drehen sich im Riesennest und wackeln, gleich schlüpft jemand. Mama Langhals schaut, ob alle da sind.

const CNT := 6
const R := 2.75
var _disc: Node3D
var _mom: Node3D
var _cars: Array[Node3D] = []
var _tips: Array[Node3D] = []
var _lids: Array[Node3D] = []
var _a := 0.0
var _t := 0.0


func _build() -> void:
	whirls = true
	steer = "Links oder rechts drücken: das Ei drehen"
	cam_off = Vector3(0, 1.20, -0.52)
	snap = Vector3(0.7, 1.0, 2.7)
	part("eggs_base")
	_disc = Node3D.new()
	_disc.position = Vector3(0, 0.08, -1.0)
	add_child(_disc)
	part("eggs_disc", _disc)
	_mom = Node3D.new()
	_mom.position.y = 0.22
	_disc.add_child(_mom)
	part("eggs_mom", _mom)
	for i in CNT:
		var a := TAU * i / CNT
		var n := Node3D.new()
		n.position = Vector3(sin(a) * R, 0.26, cos(a) * R)
		n.rotation.y = a
		_disc.add_child(n)
		_cars.push_back(n)
		var w := Node3D.new()                          # wackelt
		n.add_child(w)
		_tips.push_back(w)
		part("eggs_car%d" % (i % 3), w)
		var l := Node3D.new()
		l.position = Vector3(0, 0.84, -0.90)
		w.add_child(l)
		part("eggs_lid%d" % (i % 3), l)
		_lids.push_back(l)
		for x: float in [-0.23, 0.23]:
			seat(w, Vector3(x, 0.66, -0.06))
	_place(0.0)


func _place(dt: float) -> void:
	_disc.rotation.y = _a
	_mom.rotation.y = -_a + sin(_t * 0.55) * 1.3
	for i in CNT:
		if player_seat >= 0 and player_seat / 2 == i:
			_cars[i].rotation.y += drive.x * dt * 1.6 * pw
		_cars[i].rotation.y += dt * sin(_t * 0.5 + i * 1.9) * _by(0.70, 0.78, 0.86) * pw
		if state != RUN and dt > 0.0:                # zum Aussteigen wieder nach außen drehen
			_cars[i].rotation.y = lerp_angle(_cars[i].rotation.y, TAU * i / CNT, minf(1.0, dt * 1.6))
		# Alle paar Sekunden wackelt ein Ei, dann hebt sich der Deckel
		var u := fposmod(_t * 0.22 + i * 0.37, 1.0)
		var wob := sin(u * 60.0) * smoothstep(0.30, 0.38, u) * smoothstep(0.55, 0.47, u) * pw
		_tips[i].rotation = Vector3(0, 0, wob * _by(0.055, 0.065, 0.075))
		var open := lerpf(1.0, smoothstep(0.52, 0.60, u) + smoothstep(0.20, 0.08, u), pw)
		_lids[i].rotation.x = -lerpf(0.22, 0.72, clampf(open, 0.0, 1.0))


func _run(dt: float) -> void:
	pw = _ease(3.5)
	_t += dt
	_a += dt * _by(0.38, 0.42, 0.46) * pw
	arms_up = false
	_place(dt)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_t += dt * 0.4
	_place(dt)
