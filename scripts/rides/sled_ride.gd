class_name SledRide
extends Ride
## Schlittenfahrt: Schlitten sausen im Kreis über Schneehügel, erst vorwärts, dann rückwärts.

const CNT := 8
var _sleds: Array[Node3D] = []
var _angle := 0.0
var _ok: Array[bool] = [false, false, false, false, false, false, false, false]   ## darf gerade eine Schraube fliegen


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
		var air := absf(pw) * _by(0.0, 0.55, 2.4)
		var hop := func(x: float) -> float: return ModelsRides.sled_y(x) + air * pow(absf(sin(x)), 1.5)
		var f := Vector3(cos(a), (hop.call(a + 0.1) - hop.call(a - 0.1)) / (0.2 * r), -sin(a)).normalized()
		var side := Vector3.UP.cross(f).normalized()
		var roll := -pw * absf(pw) * _by(0.28, 0.45, 0.35)
		if level == 3:
			# je Runde zwei Schrauben, genau in der Luft
			var u := fposmod(a, PI) / PI
			if u < 0.2 or u > 0.8:
				_ok[i] = absf(pw) > 0.6 and run_t < duration - 3.6
			roll += TAU * smoothstep(0.22, 0.78, u) * float(_ok[i])
		var b := Basis(side, f.cross(side), f) * Basis(Vector3.BACK, roll)
		var up := Vector3.UP * 0.5
		_sleds[i].transform = Transform3D(b, Vector3(sin(a) * r, hop.call(a) - 0.12, -1.0 + cos(a) * r) + up - b * up)


func _run(dt: float) -> void:
	# pw < 0 heißt rückwärts
	var half := duration * 0.58
	pw = smoothstep(0.0, 3.0, run_t) * smoothstep(0.0, 1.6, half - run_t) if run_t < half else -0.75 * smoothstep(0.0, 1.8, run_t - half) * smoothstep(0.0, 2.4, duration - run_t)
	_angle += dt * _by(1.75, 2.2, 2.5) * pw
	arms_up = absf(pw) > 0.7
	_place()


func _idle(_dt: float) -> void:
	pw = 0.0
