class_name OrbitRide
extends Ride
## Sechs Gondeln kreisen um eine Figur in der Mitte: Eisschollen, Seerosen, Wolken.
## Was sie dabei machen, steht in KINDS und in _spot().

const CNT := 6
const KINDS := {
	"floe": {"r": 2.65, "y": 0.22, "seat": 0.43, "speed": 0.62},
	"lily": {"r": 2.6, "y": 0.22, "seat": 0.43, "speed": 0.42},
	"dream": {"r": 2.65, "y": 0.4, "seat": 0.47, "speed": 0.55},
}
var _c: Dictionary
var _mid: Node3D
var _cars: Array[Node3D] = []
var _angle := 0.0
var _turn := PackedFloat32Array()


func _build() -> void:
	_c = KINDS[id]
	if id == "floe":
		steer = "Links oder rechts drücken: Scholle drehen"
	part(id + "_base")
	_mid = Node3D.new()
	_mid.position = Vector3(0, 0.1, -1.0)
	add_child(_mid)
	part(id + "_mid", _mid)
	for i in CNT:
		var n := Node3D.new()
		add_child(n)
		part("%s_car%d" % [id, i % 3], n)
		_cars.push_back(n)
		_turn.push_back(0.0)
		for x: float in [-0.25, 0.25]:
			seat(n, Vector3(x, _c.seat, {"floe": -0.16, "lily": -0.28, "dream": -0.14}[id]))
	_place()


func _place() -> void:
	var t := Game.gtime
	for i in CNT:
		var a := _angle + TAU * i / CNT
		var r: float = _c.r
		var y: float = _c.y
		var tilt := Basis.IDENTITY
		var face := a + PI     # alle schauen dorthin, wohin es im Kreis geht
		match id:
			"floe":
				# zwei Schollen tanzen immer ein Stück umeinander herum
				r += pw * sin(_angle * 2.0 + i * PI) * 0.42
				y += sin(t * 1.3 + i * 1.7) * lerpf(0.02, _by(0.09, 0.12, 0.15), pw)
				tilt = Basis(Vector3.RIGHT, sin(t * 1.1 + i) * 0.05 * pw) * Basis(Vector3.BACK, cos(t * 0.9 + i * 2.0) * 0.05 * pw)
				face += _turn[i]
			"lily":
				# die Frösche hüpfen nacheinander, die Welle läuft im Kreis
				var u := fposmod(run_t * 0.5 - i / float(CNT), 1.0)
				y += pw * _by(0.8, 1.0, 1.2) * pow(sin(clampf(u / 0.85, 0.0, 1.0) * PI), 2.0)
			"dream":
				y += pw * (_by(1.7, 2.1, 2.5) + sin(_angle * 1.5 + i * TAU / 3.0) * _by(0.55, 0.65, 0.75))
				r += pw * 0.35
				tilt = Basis(Vector3.BACK, sin(t * 0.8 + i) * 0.04 * pw)
				face += sin(_angle * 1.5 + i) * 0.4 * pw
		_cars[i].transform = Transform3D(Basis(Vector3.UP, face) * tilt, Vector3(cos(a) * r, y, -1.0 - sin(a) * r))
	_mid.rotation.y = _angle * (-0.5 if id == "dream" else 0.35)
	_mid.position.y = 0.1 + (absf(sin(t * 1.3)) * 0.06 * pw if id == "floe" else 0.0)


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_angle += dt * float(_c.speed) * _by(1.0, 1.07, 1.14) * pw
	if id == "floe":
		for i in CNT:
			var mine := player_seat / 2 == i and player_seat >= 0
			for g in 2:
				mine = mine or (riders[i * 2 + g] != null and riders[i * 2 + g].is_player)
			_turn[i] += dt * pw * (-drive.x * 1.3 if mine else sin(Game.gtime * 0.5 + i * 2.0) * 0.3)
	arms_up = pw > 0.9 and fmod(run_t, 6.0) > 4.0
	_place()


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_place()
