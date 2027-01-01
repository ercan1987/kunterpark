class_name MedusaRide
extends Ride
## Quallenlift: Sechs Quallen pumpen sich mit jedem Glockenschlag ein Stück höher und lassen sich dann langsam sinken.

const CNT := 6
const R := 2.75
const RING := 3.35                 ## Höhe der Glocke über dem Sitz: Rand bei 1.72
var _pods: Array[Node3D] = []
var _bells: Array[Node3D] = []
var _a := 0.0
var _t := 0.0
var _beat: Array[int] = []


func _build() -> void:
	nods = true
	cam_off = Vector3(0, 1.10, -0.30)
	cam_tilt = -0.26
	snap = Vector3(0.7, 0.8, 3.0)
	part("medusa_base")
	for i in CNT:
		var n := Node3D.new()
		add_child(n)
		_pods.push_back(n)
		var b := Node3D.new()
		b.position.y = 1.72
		n.add_child(b)
		part("medusa_bell%d" % (i % 3), b)
		_bells.push_back(b)
		part("medusa_seat%d" % (i % 3), n)
		_beat.push_back(0)
		for x: float in [-0.25, 0.25]:
			seat(n, Vector3(x, 0.0, 0.0))
	_place()


## Höhe 0..1: je zwei Quallen steigen gemeinsam, dreimal pumpen, dann gleiten sie hinab
func _rise(i: int) -> float:
	var u := fposmod(_t * 0.085 + (i % 3) / 3.0, 1.0)
	if u < 0.5:
		var s := u * 2.0 * 4.0
		var f := s - floorf(s)
		return (floorf(s) + 1.0 - pow(1.0 - f, 2.4)) / 4.0
	return 1.0 - smoothstep(0.0, 1.0, (u - 0.5) * 2.0)


func _place() -> void:
	for i in CNT:
		var a := _a + TAU * i / CNT
		var h := _rise(i) * (_by(3.7, 4.1, 4.5) + high) * pw
		var n := _pods[i]
		n.position = Vector3(sin(a) * R, 0.72 + h + sin(_t * 1.2 + i) * 0.05, -1.0 + cos(a) * R)
		n.rotation = Vector3(0, a, sin(_t * 0.9 + i * 1.7) * 0.035 * pw)
		var u := fposmod(_t * 0.085 + (i % 3) / 3.0, 1.0)
		var pump := 0.0
		if u < 0.5:
			var f := fposmod(u * 8.0, 1.0)
			pump = sin(minf(1.0, f * 2.2) * PI)
			if state == RUN and int(u * 8.0) != _beat[i]:
				_beat[i] = int(u * 8.0)
				if i < 3:
					Sfx.at("bubble", n.global_position + Vector3.UP * 1.7, 0.35)
		pump = lerpf(0.35 * sin(_t * 1.5 + i), pump, pw)
		_bells[i].scale = Vector3(1.0 - 0.15 * pump, 1.0 + 0.16 * pump, 1.0 - 0.15 * pump)


func _run(dt: float) -> void:
	pw = _ease(4.0)
	_t += dt
	_a += dt * _by(0.10, 0.12, 0.14) * pw
	arms_up = false
	_place()


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.4)
	_t += dt * 0.5
	_place()
