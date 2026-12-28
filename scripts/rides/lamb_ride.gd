class_name LambRide
extends Ride
## Schäfchenhüpfer: Acht Schafe traben im Kreis und springen über die Gatter. In der Mitte zählt ein Stern mit und schläft dabei ein.

const CNT := 8
const R := 3.0
const JUMP := 0.36                  ## halber Winkel eines Sprungs
var _sheep: Array[Node3D] = []
var _star: Node3D
var _zs: Array[Node3D] = []
var _a := 0.4 + PI / 8.0
var _t := 0.0
var _air: Array[bool] = []


func _build() -> void:
	nods = true
	cam_off = Vector3(0, 1.30, -0.58)
	snap = Vector3(-1.2, 1.1, 2.8)
	part("lambs_base")
	_star = Node3D.new()
	_star.position = Vector3(0, 1.10, -1.55)
	_star.rotation.x = -0.75
	add_child(_star)
	part("lambs_star", _star)
	for i in 2:
		var z := Node3D.new()
		add_child(z)
		part("fen_zzz", z)
		_zs.push_back(z)
	for i in CNT:
		var n := Node3D.new()
		add_child(n)
		part("lambs_sheep%d" % (i % 4), n)
		_sheep.push_back(n)
		_air.push_back(false)
		for x: float in [-0.21, 0.21]:
			seat(n, Vector3(x, 1.17, -0.06))
	_place()


func _place() -> void:
	for i in CNT:
		var a := _a + TAU * i / CNT
		# Winkel bis zum nächsten Gatter
		var d := fposmod(a - 0.4 + PI / ModelsCloud.HURDLES, TAU / ModelsCloud.HURDLES) - PI / ModelsCloud.HURDLES
		var u := clampf(1.0 - pow(d / JUMP, 2.0), 0.0, 1.0)
		var step := _t * 4.6 + i * 2.1
		var y := 0.16 + u * _by(0.92, 1.02, 1.12) + absf(sin(step)) * 0.06 * pw * (1.0 - u)
		var n := _sheep[i]
		var up := -d * 1.6 * (1.0 if u > 0.0 else 0.0)
		n.position = Vector3(sin(a) * R, y, -1.0 + cos(a) * R)
		n.basis = Basis.looking_at(-Vector3(cos(a), up, -sin(a)).normalized(), Vector3.UP) * Basis(Vector3.BACK, sin(step) * 0.04 * pw * (1.0 - u))
		if u > 0.25 and not _air[i] and state == RUN and pw > 0.6:
			Sfx.at("sheep" if randf() < 0.25 else "boing", n.global_position, 0.22)
		_air[i] = u > 0.25
	_star.scale = Vector3.ONE * (1.0 + 0.03 * sin(_t * 1.5))
	for i in _zs.size():
		var q := fposmod(_t * 0.24 + i * 0.5, 1.0)
		_zs[i].position = Vector3(0.75 + 0.18 * sin(q * 7.0), 1.6 + q * 1.7, -1.5)
		_zs[i].scale = Vector3.ONE * (0.5 + q) * smoothstep(1.0, 0.9, q)


func _run(dt: float) -> void:
	pw = _ease(3.0)
	_t += dt
	_a += dt * _by(0.36, 0.40, 0.44) * pw
	arms_up = false
	for b in _air:
		arms_up = arms_up or b
	_place()


## Zum Einsteigen soll kein Schaf über einem Gatter hängen: Sie trotten weiter, bis alle zwischen den Gattern stehen.
func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.7)
	_t += dt * 0.5
	var gap := TAU / CNT
	var rest := fposmod(gap * 0.5 + 0.4 - _a, gap)
	if rest > 0.002 and rest < gap - 0.002:
		_a += minf(rest, dt * minf(0.36, rest * 2.0 + 0.04))
	_place()
