class_name SledRide
extends Ride
## Schlittenfahrt: Schlitten sausen im Kreis über Schneehügel, erst vorwärts, dann rückwärts.

const CNT := 8
var _sleds: Array[Node3D] = []
var _angle := 0.0


func _build() -> void:
	cam_off = Vector3(0, 1.1, 0.12)
	part("sled_base")
	for i in CNT:
		var n := Node3D.new()
		add_child(n)
		part("sled_car%d" % (i % 2), n)
		_sleds.push_back(n)
		for x: float in [-0.24, 0.24]:
			seat(n, Vector3(x, 0.26, -0.24))
	_place()


## Super: echte Sprünge über die Hügel. Mega: Die Schlitten heben ab und drehen Schrauben.
func _place() -> void:
	var r := ModelsRides.SLED_R
	for i in CNT:
		var a := _angle + TAU * i / CNT
		var air := absf(pw) * _by(0.0, 0.12, 0.25)
		var hop := func(x: float) -> float: return ModelsRides.sled_y(x) + air * pow(absf(sin(x)), 1.5)
		var f := Vector3(cos(a), (hop.call(a + 0.1) - hop.call(a - 0.1)) / (0.2 * r), -sin(a)).normalized()
		var side := Vector3.UP.cross(f).normalized()
		var roll := -pw * absf(pw) * 0.16
		var b := Basis(side, f.cross(side), f) * Basis(Vector3.BACK, roll)
		var up := Vector3.UP * 0.5
		_sleds[i].transform = Transform3D(b, Vector3(sin(a) * r, hop.call(a) - 0.12, -1.0 + cos(a) * r) + up - b * up)


func _run(dt: float) -> void:
	# pw < 0 heißt rückwärts
	var half := duration * 0.58
	pw = smoothstep(0.0, 3.0, run_t) * smoothstep(0.0, 1.6, half - run_t) if run_t < half else -0.75 * smoothstep(0.0, 1.8, run_t - half) * smoothstep(0.0, 2.4, duration - run_t)
	_angle += dt * _by(1.1, 1.18, 1.26) * pw
	arms_up = absf(pw) > 0.7
	_place()


func _idle(_dt: float) -> void:
	pw = 0.0
