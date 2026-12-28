class_name PufferRide
extends Ride
## Kugelfisch: Er holt tief Luft und wird kugelrund, die Sitze schweben mit nach außen und oben. Dann macht es pffft.

const CNT := 10
var _fish: Node3D
var _spikes: Node3D
var _fins: Array[Node3D] = []
var _pods: Array[Node3D] = []
var _a := 0.0
var _t := 0.0
var _big := 0.0                    ## 0 schlank, 1 aufgepustet
var _up := false


func _build() -> void:
	nods = true
	cam_off = Vector3(0, 1.18, -0.36)
	snap = Vector3(0.6, 0.9, 2.8)
	part("puffer_base")
	_fish = Node3D.new()
	add_child(_fish)
	part("puffer_body", _fish)
	_spikes = Node3D.new()
	_fish.add_child(_spikes)
	part("puffer_spikes", _spikes)
	for g: float in [1.0, -1.0]:
		var f := Node3D.new()
		f.position = Vector3(g * 1.36, 0.62, 0.36)
		f.scale.x = g
		_fish.add_child(f)
		part("puffer_fin", f)
		_fins.push_back(f)
	for i in CNT:
		var n := Node3D.new()
		add_child(n)
		part("puffer_seat%d" % (i % 5), n)
		_pods.push_back(n)
		seat(n, Vector3.ZERO)
	_place()


func _place() -> void:
	var s := lerpf(1.0, _by(1.36, 1.42, 1.48), _big)
	var y := lerpf(1.95, _by(3.0, 3.25, 3.5), smoothstep(0.0, 1.0, _big) * pw) + sin(_t * 1.4) * 0.06
	var tilt := Basis(Vector3(cos(_t * 0.5), 0, sin(_t * 0.5)).normalized(), 0.10 * pw)
	var mid := Vector3(0, y, -1.0)
	_fish.position = mid
	_fish.basis = tilt * Basis(Vector3.UP, _a) * Basis.from_scale(Vector3(s, s * lerpf(1.0, 0.98, _big), s))
	_spikes.scale = Vector3.ONE * lerpf(0.90, 1.0, _big)
	for i in 2:
		_fins[i].rotation = Vector3(0, sin(_t * lerpf(2.5, 7.0, pw)) * 0.5 * (1.0 if i == 0 else -1.0), 0)
	for i in CNT:
		var a := _a * 0.6 + TAU * i / CNT
		var r := 1.5 * s + 0.62
		var b := tilt * Basis(Vector3.UP, a)
		_pods[i].position = mid + b * Vector3(0, -0.28 * s, r) + Vector3(0, sin(_t * 1.8 + i * 1.3) * 0.05 * pw, 0)
		_pods[i].basis = b


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_t += dt
	_a += dt * _by(0.26, 0.30, 0.34) * pw
	var u := fposmod(run_t * 0.125, 1.0)             # acht Sekunden: Luft holen, halten, pffft
	var want := (smoothstep(0.05, 0.48, u) if u < 0.66 else 1.0 - smoothstep(0.66, 0.82, u)) * pw
	if want > 0.02 and u < 0.2 and not _up:
		_up = true
		Sfx.at("slideup", global_position + Vector3.UP * 2.0, 0.35)
	if u > 0.67 and _up:
		_up = false
		Sfx.at("steam", global_position + Vector3.UP * 2.0, 0.5)
		Fx.burst(park, _fish.global_transform * Vector3(0, 0.12, 1.7), "splash", 1.2)
	arms_up = _big > 0.92
	_big = move_toward(_big, want, dt * 0.9)
	_place()


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.6)
	_big = move_toward(_big, 0.05 + 0.05 * sin(_t * 1.2), dt * 0.5)
	_up = false
	_t += dt * 0.7
	_place()
