class_name PteroRide
extends Ride
## Flugsaurierflug: Drei große Flugsaurier kreisen um den Nistfelsen. Beim Steigen schlagen sie, beim Sinken segeln sie.

const CNT := 3
const LONG := 3.25
const HUB := 3.62
var _hub: Node3D
var _arms: Array[Node3D] = []
var _birds: Array[Node3D] = []
var _wings: Array[Node3D] = []
var _a := 0.0
var _t := 0.0


func _build() -> void:
	nods = true
	steer = "Vorwärts drücken: kräftiger mit den Flügeln schlagen"
	cam_off = Vector3(0, 1.24, -0.55)
	snap = Vector3(-1.5, 1.1, 2.9)
	part("pteros_base")
	_hub = Node3D.new()
	_hub.position = Vector3(0, HUB, -1.0)
	add_child(_hub)
	part("pteros_hub", _hub)
	for i in CNT:
		var m := Node3D.new()
		_hub.add_child(m)
		part("pteros_arm", m)
		_arms.push_back(m)
		var n := Node3D.new()
		add_child(n)
		_birds.push_back(n)
		part("pteros_body%d" % i, n)
		for g: float in [1.0, -1.0]:
			var w := Node3D.new()
			w.position = Vector3(g * 0.40, 0.12, 0.05)
			w.scale.x = g
			n.add_child(w)
			part("pteros_wing%d" % i, w)
			_wings.push_back(w)
		for z: float in [0.44, -0.44]:
			for x: float in [-0.22, 0.22]:
				seat(n, Vector3(x, 0.50, z))
	_place()


func _place() -> void:
	_hub.rotation.y = _a
	for i in CNT:
		var ph := _t * 0.62 + TAU * i / CNT
		var lift := lerpf(-0.80, -0.26 + sin(ph) * _by(0.36, 0.42, 0.48), smoothstep(0.0, 1.0, pw))
		var up := cos(ph) * pw                       # steigt gerade
		_arms[i].rotation = Vector3(-lift, TAU * i / CNT, 0)
		var a := _a + TAU * i / CNT
		var r := cos(lift) * LONG
		var n := _birds[i]
		n.position = Vector3(sin(a) * r, HUB + sin(lift) * LONG - 0.10, -1.0 + cos(a) * r)
		n.basis = Basis(Vector3.UP, a + PI * 0.5) * Basis(Vector3.RIGHT, -up * 0.20) * Basis(Vector3.BACK, lerpf(0.0, 0.18, pw))
		var beat := lerpf(0.05, 0.42 if up > 0.0 else 0.08, pw)
		if player_seat >= 0 and player_seat / 4 == i:
			beat += 0.18 * maxf(0.0, drive.y) * pw
		var f := sin(_t * lerpf(1.4, 3.3, pw) + i * 1.3) * beat + lerpf(-0.10, 0.10, pw)
		_wings[i * 2].rotation.z = f
		_wings[i * 2 + 1].rotation.z = -f


func _run(dt: float) -> void:
	pw = _ease(4.0)
	_t += dt
	_a += dt * _by(0.44, 0.48, 0.52) * pw
	arms_up = false
	_place()


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.45)
	_t += dt * 0.5
	_place()
