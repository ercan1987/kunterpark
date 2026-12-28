class_name MantaRide
extends Ride
## Rochenflug: Drei Riesenrochen gleiten um das Riff, steigen mit kräftigem Flügelschlag und legen sich in die Kurve.

const CNT := 3
const LONG := 3.25
var _hub: Node3D
var _arms: Array[Node3D] = []
var _rays: Array[Node3D] = []
var _wings: Array[Node3D] = []
var _a := 0.0
var _t := 0.0


func _build() -> void:
	nods = true
	steer = "Vorwärts drücken: kräftiger mit den Flügeln schlagen"
	cam_off = Vector3(0, 1.24, -0.55)
	snap = Vector3(-1.5, 1.1, 2.9)
	part("manta_base")
	_hub = Node3D.new()
	_hub.position = Vector3(0, 3.55, -1.0)
	add_child(_hub)
	part("manta_hub", _hub)
	for i in CNT:
		var m := Node3D.new()
		_hub.add_child(m)
		part("manta_arm", m)
		_arms.push_back(m)
		var n := Node3D.new()
		add_child(n)
		_rays.push_back(n)
		part("manta_body%d" % i, n)
		for g: float in [1.0, -1.0]:
			var w := Node3D.new()
			w.position = Vector3(g * 0.42, 0.06, 0.0)
			w.scale.x = g
			n.add_child(w)
			part("manta_wing%d" % i, w)
			_wings.push_back(w)
		for z: float in [0.44, -0.44]:
			for x: float in [-0.22, 0.22]:
				seat(n, Vector3(x, 0.46, z))
	_place()


func _place() -> void:
	_hub.rotation.y = _a
	for i in CNT:
		var ph := _t * 0.62 + TAU * i / CNT
		var lift := lerpf(-0.86, -0.32 + sin(ph) * _by(0.36, 0.42, 0.48), smoothstep(0.0, 1.0, pw))
		var up := cos(ph) * pw                       # steigt gerade
		_arms[i].rotation = Vector3(-lift, TAU * i / CNT, 0)
		var a := _a + TAU * i / CNT
		var r := cos(lift) * LONG
		var n := _rays[i]
		n.position = Vector3(sin(a) * r, 3.55 + sin(lift) * LONG - 0.10, -1.0 + cos(a) * r)
		n.basis = Basis(Vector3.UP, a + PI * 0.5) * Basis(Vector3.RIGHT, -up * 0.20) * Basis(Vector3.BACK, lerpf(0.0, 0.20, pw))
		var beat := lerpf(0.10, 0.36 if up > 0.0 else 0.16, pw)
		if player_seat >= 0 and player_seat / 4 == i:
			beat += 0.16 * maxf(0.0, drive.y) * pw
		var f := sin(_t * lerpf(1.4, 2.9, pw) + i * 1.3) * beat + 0.06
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
