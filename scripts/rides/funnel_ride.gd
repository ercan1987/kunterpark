class_name FunnelRide
extends Ride
## Sandwirbel: Sechs Krüge kreisen am Rand des Trichters, sinken in Spiralen zur Mitte und steigen wieder auf.
## In der Mitte wohnt Sandro, der freundliche Ameisenlöwe.

const CNT := 6
const MID := Vector3(0, 0.0, -1.0)
var _pots: Array[Node3D] = []
var _tubs: Array[Node3D] = []
var _lion: Node3D
var _a := 0.0
var _w := 0.0
var _up := -1.0


func _build() -> void:
	whirls = true
	steer = "Nach links oder rechts drücken: den Krug drehen"
	cam_off = Vector3(0, 1.30, -0.50)
	cam_tilt = -0.26
	snap = Vector3(0.9, 1.75, 1.9)
	part("funnel_base")
	_lion = Node3D.new()
	_lion.position = MID + Vector3(0, _up, 0)
	add_child(_lion)
	part("funnel_lion", _lion)
	for i in CNT:
		var n := Node3D.new()
		add_child(n)
		var b := Node3D.new()
		n.add_child(b)
		part("funnel_pot%d" % (i % 3), b)
		_pots.push_back(n)
		_tubs.push_back(b)
		for x: float in [-0.23, 0.23]:
			seat(b, Vector3(x, 0.10, -0.08))
	_place(0.0)


## Wie tief im Trichter: 0 am Rand, 1 unten.
func _deep() -> float:
	if state != RUN:
		return 0.0
	var u := run_t / duration
	return 0.92 * (smoothstep(0.10, 0.36, u) - smoothstep(0.44, 0.60, u)) + 1.0 * (smoothstep(0.62, 0.78, u) - smoothstep(0.80, 0.97, u))


func _place(dt: float) -> void:
	var deep := _deep()
	for i in CNT:
		var r := lerpf(3.28, 1.72, deep) + sin(_a * 1.7 + i * 2.1) * 0.10 * pw * (1.0 - deep)
		var a := _a + TAU * i / CNT
		var y := ModelsDesert2.bowl(r) + 0.02
		var tilt := atan2(ModelsDesert2.bowl(r + 0.3) - ModelsDesert2.bowl(r - 0.3), 0.6)
		var out := Vector3(sin(a), 0, cos(a))
		var up := (Vector3.UP - out * tan(tilt)).normalized()
		var fwd := Vector3.UP.cross(out).normalized()
		_pots[i].transform = Transform3D(Basis(up.cross(fwd).normalized(), up, fwd), MID + out * r + Vector3.UP * y)
		var mine := player_seat >= 0 and player_seat / 2 == i
		_tubs[i].rotation.y += dt * pw * ((0.35 if i % 2 == 0 else -0.35) + (drive.x * -1.1 if mine else 0.0))
		if state != RUN:
			_tubs[i].rotation.y = lerp_angle(_tubs[i].rotation.y, 0.0, minf(1.0, dt * 2.0))
	# Sandro taucht auf, wenn alle weit oben sind, und duckt sich vor ihnen
	var want := 0.12 if deep < 0.45 and state == RUN else -0.62
	_up = lerpf(_up, want + sin(Game.gtime * 2.4) * 0.05, minf(1.0, dt * 2.2)) if dt > 0.0 else want
	_lion.position.y = _up
	_lion.rotation.y += dt * (0.5 + pw * 0.6)


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_a += dt * _by(0.52, 0.57, 0.62) * pw * (1.0 + 0.55 * _deep())
	arms_up = _deep() > 0.55
	_place(dt)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_place(dt)
