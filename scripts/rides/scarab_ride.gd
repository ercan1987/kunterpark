class_name ScarabRide
extends Ride
## Skarabäus-Karussell: Die Käfer krabbeln im Kreis, klappen die Flügeldecken auf und heben ab. Wer lenkt, fliegt höher oder tiefer.

const CNT := 6
const R := 2.62
var _mid: Node3D
var _cars: Array[Node3D] = []
var _wings: Array[Node3D] = []      ## je Käfer: Decke links, rechts, Schleier links, rechts
var _angle := 0.0
var _up := PackedFloat32Array()
var _mine := 0.0


func _build() -> void:
	steer = "Vorwärts oder rückwärts drücken: höher oder tiefer fliegen"
	nods = true
	part("scarab_base")
	_mid = Node3D.new()
	_mid.position = Vector3(0, 0.12, -1.0)
	add_child(_mid)
	part("scarab_mid", _mid)
	for i in CNT:
		var n := Node3D.new()
		add_child(n)
		part("scarab_car%d" % (i % 3), n)
		for w in 2:
			var h := Node3D.new()
			h.position = Vector3([-0.10, 0.10][w], 0.58, 0.30)
			n.add_child(h)
			part("scarab_wing%d%d" % [i % 3, w], h)
			_wings.push_back(h)
		for w in 2:
			var h := Node3D.new()
			h.position = Vector3([-0.34, 0.34][w], 0.62, -0.06)
			n.add_child(h)
			part("scarab_veil%d" % w, h)
			_wings.push_back(h)
		_cars.push_back(n)
		_up.push_back(0.0)
		for x: float in [-0.22, 0.22]:
			seat(n, Vector3(x, 0.58, -0.18))
	_place(0.0)


## 0 am Boden, 1 in der Luft: Käfer i startet und landet etwas später als der davor.
func _air(i: int) -> float:
	var u := run_t / duration
	return smoothstep(0.20 + i * 0.018, 0.36 + i * 0.018, u) * (1.0 - smoothstep(0.80 - i * 0.010, 0.94 - i * 0.006, u))


func _place(dt: float) -> void:
	var t := Game.gtime
	for i in CNT:
		var air := _air(i) * pw if state == RUN else 0.0
		var a := _angle + TAU * i / CNT
		var mine := player_seat >= 0 and player_seat / 2 == i
		for g in (2 if riders.size() == CNT * 2 else 0):
			mine = mine or (riders[i * 2 + g] != null and riders[i * 2 + g].is_player)
		if mine:
			_mine = clampf(_mine + drive.y * dt * 0.9, -0.55, 0.9)
		var y := air * (_by(1.45, 1.75, 2.1) + sin(_angle * 1.4 + i * 1.9) * _by(0.35, 0.42, 0.5) + (_mine if mine else 0.0))
		_up[i] = lerpf(_up[i], y, minf(1.0, dt * 4.0)) if dt > 0.0 else y
		var crawl := pw * (1.0 - air)
		var hop := absf(sin(_angle * 9.0 + i)) * 0.045 * crawl
		var tilt := Basis(Vector3.RIGHT, cos(_angle * 1.4 + i * 1.9) * -0.10 * air) * Basis(Vector3.BACK, sin(_angle * 9.0 + i) * 0.035 * crawl + 0.07 * air)
		_cars[i].transform = Transform3D(Basis(Vector3.UP, a + PI) * tilt, Vector3(cos(a) * R, 0.16 + _up[i] + hop, -1.0 - sin(a) * R))
		for w in 2:
			var g := -1.0 + w * 2.0
			var open := smoothstep(0.0, 0.5, air)
			_wings[i * 4 + w].rotation = Vector3(open * 0.10, g * open * 1.0, g * open * 0.30)
			var v := _wings[i * 4 + 2 + w]
			v.scale = Vector3(maxf(0.02, smoothstep(0.15, 0.6, air)), 1, maxf(0.02, smoothstep(0.1, 0.5, air)))
			v.rotation.z = g * (0.18 + sin(t * 26.0 + i * 1.3) * 0.34) * open
	_mid.rotation.y = -_angle * 0.4


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_angle += dt * _by(0.50, 0.54, 0.58) * pw * (0.7 + 0.3 * _air(0))
	arms_up = _air(0) > 0.9 and fmod(run_t, 6.0) > 4.0
	_place(dt)


func _start() -> void:
	_mine = 0.0


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_place(dt)
