class_name KitRide
extends Ride
## Bahnen aus einem Baukasten: Die Tabelle sagt, was sich wie bewegt, die Modelle heißen <bahn>_base, _hub, _car0 …
## fly: Arme heben Reiter um einen Turm. cups: Gefäße kreiseln auf einer Scheibe. hop: ein großes Tier hüpft und wiegt sich.
## jets: Plätze steigen nacheinander auf. arms: Beine mit Gondeln wogen. tower: Ring fährt den Turm hinauf. swing: große Schaukel. tiers: drei Stockwerke drehen gegeneinander.

const KIT := {
	"brooms": {"move": "fly", "n": 5, "kinds": 3, "hub": 4.05, "long": 3.35, "seats": [[0, 0.40, 0.30], [0, 0.40, -0.32]], "cam": Vector3(0, 1.26, -0.62), "snap": Vector3(-1.5, 1.1, 2.9), "cry": "giggle"},
	"kettles": {"move": "cups", "n": 6, "kinds": 3, "r": 2.72, "seats": [[-0.24, 0.60, -0.10], [0.24, 0.60, -0.10]], "cam": Vector3(0, 1.22, -0.52), "snap": Vector3(0.7, 1.0, 2.7), "jump": "bubble"},
	"hisscat": {"move": "hop", "seats": [[-0.42, 0.0, 0.62], [0.42, 0.0, 0.62], [-0.42, 0.0, -0.04], [0.42, 0.0, -0.04], [-0.42, 0.0, -0.70], [0.42, 0.0, -0.70]], "seat_y": 0.62, "cam": Vector3(0, 1.26, -0.50), "snap": Vector3(1.3, 1.1, 2.9), "cry": "meow"},
	"booers": {"move": "jets", "n": 6, "kinds": 3, "r": 2.75, "low": 0.62, "seats": [[-0.24, 0.0, 0.0], [0.24, 0.0, 0.0]], "cam": Vector3(0, 1.24, -0.42), "snap": Vector3(0.7, 0.9, 2.7), "cry": "huhu"},
	"spinni": {"move": "arms", "n": 8, "kinds": 4, "hub": 2.35, "long": 3.75, "seats": [[-0.22, -0.42, -0.06], [0.22, -0.42, -0.06]], "cam": Vector3(0, 1.22, -0.50), "snap": Vector3(1.5, 1.9, 2.1), "cry": "giggle"},
	"hattower": {"move": "tower", "low": 0.75, "top": 5.6, "head": 7.0, "ring": 10, "r": 1.74, "cam": Vector3(0, 1.28, -0.34), "cry": "huhu"},
	"batswing": {"move": "swing", "hook": Vector3(0, 6.15, -1.0), "seats": [[-1.42, -4.72, -0.27, -90.0], [-1.42, -4.72, 0.27, -90.0], [-0.50, -4.80, -0.27, -90.0], [-0.50, -4.80, 0.27, -90.0], [0.50, -4.80, -0.27, 90.0], [0.50, -4.80, 0.27, 90.0], [1.42, -4.72, -0.27, 90.0], [1.42, -4.72, 0.27, 90.0]], "wings": Vector3(0.62, -2.05, -0.05), "cam": Vector3(0, 1.26, -0.46), "snap": Vector3(0.7, 1.0, 2.7), "cry": "whoosh"},
	"baubles": {"move": "fly", "n": 5, "kinds": 3, "hub": 4.05, "long": 3.45, "seats": [[-0.24, 0.0, -0.14], [0.24, 0.0, -0.14]], "cam": Vector3(0, 1.22, -0.50), "snap": Vector3(-1.5, 1.1, 2.9), "cry": "jingles"},
	"cookietin": {"move": "cups", "n": 6, "kinds": 3, "r": 2.72, "seats": [[-0.24, 0.60, -0.10], [0.24, 0.60, -0.10]], "cam": Vector3(0, 1.22, -0.52), "snap": Vector3(0.7, 1.0, 2.7)},
	"hopdeer": {"move": "hop", "neck": ModelsXmas.DEER_NECK, "tail": ModelsXmas.DEER_TAIL, "back": ModelsXmas.DEER_BACK, "seats": [[-0.42, 0.62, 0.62], [0.42, 0.62, 0.62], [-0.42, 0.62, -0.04], [0.42, 0.62, -0.04], [-0.42, 0.62, -0.70], [0.42, 0.62, -0.70]], "cam": Vector3(0, 1.26, -0.50), "snap": Vector3(1.3, 1.1, 2.9), "cry": "jingles"},
	"jackbox": {"move": "jets", "n": 6, "kinds": 3, "r": 2.75, "low": 0.62, "seats": [[-0.24, 0.0, 0.0], [0.24, 0.0, 0.0]], "cam": Vector3(0, 1.24, -0.42), "snap": Vector3(0.7, 0.9, 2.7), "cry": "boing"},
	"xmaspyr": {"move": "tiers", "top": 7.75, "cam": Vector3(0, 1.24, -0.46), "snap": Vector3(1.6, 1.0, 2.4), "cry": "jingles"},
	"nutcracker": {"move": "tower", "low": 0.75, "top": 5.6, "head": 7.25, "ring": 10, "r": 1.74, "cam": Vector3(0, 1.28, -0.34), "cry": "clack"},
	"bellswing": {"move": "swing", "hook": Vector3(0, 6.15, -1.0), "seats": [[-1.42, -4.72, -0.27, -90.0], [-1.42, -4.72, 0.27, -90.0], [-0.50, -4.80, -0.27, -90.0], [-0.50, -4.80, 0.27, -90.0], [0.50, -4.80, -0.27, 90.0], [0.50, -4.80, 0.27, 90.0], [1.42, -4.72, -0.27, 90.0], [1.42, -4.72, 0.27, 90.0]], "cam": Vector3(0, 1.26, -0.46), "snap": Vector3(0.7, 1.0, 2.7), "cry": "bigbell"},
}
var _k := {}
var _hub: Node3D
var _mid: Node3D
var _top: Node3D
var _tail: Node3D
var _head: Node3D
var _arms: Array[Node3D] = []
var _cars: Array[Node3D] = []
var _tips: Array[Node3D] = []
var _wings: Array[Node3D] = []
var _y: Array[float] = []
var _was: Array[bool] = []
var _a := 0.0
var _t := 0.0
var _up := 0.0
var _said := 0.0


func _node(at := Vector3.ZERO, under: Node3D = null) -> Node3D:
	var n := Node3D.new()
	n.position = at
	(under if under else self as Node3D).add_child(n)
	return n


func _has(what: String) -> bool:
	return ResourceLoader.exists("res://assets/meshes/%s_%s.res" % [id, what])


func _seats(n: Node3D, lift := 0.0) -> void:
	for p: Array in _k.seats:
		seat(n, Vector3(p[0], float(p[1]) + lift, p[2]), deg_to_rad(float(p[3])) if p.size() > 3 else 0.0)


func _build() -> void:
	_k = KIT[id]
	cam_off = _k.cam
	if _k.has("snap"):
		snap = _k.snap
	part(id + "_base")
	match _k.move:
		"fly", "arms":
			nods = _k.move == "fly"
			_hub = _node(Vector3(0, _k.hub, -1.0))
			part(id + "_hub", _hub)
			for i: int in _k.n:
				var m := _node(Vector3.ZERO, _hub)
				part(id + "_arm", m)
				_arms.push_back(m)
				var c := _node()
				part("%s_car%d" % [id, i % int(_k.kinds)], c)
				_cars.push_back(c)
				_seats(c)
		"cups":
			whirls = true
			steer = Loc.f("Links oder rechts drücken: %s drehen", ("die Dose" if id == "cookietin" else "den Kessel"))
			_hub = _node(Vector3(0, 0.08, -1.0))
			part(id + "_disc", _hub)
			_mid = _node(Vector3(0, 0.22, 0), _hub)
			part(id + "_mid", _mid)
			for i: int in _k.n:
				var a := TAU * i / float(_k.n)
				var c := _node(Vector3(sin(a) * float(_k.r), 0.26, cos(a) * float(_k.r)), _hub)
				c.rotation.y = a
				_cars.push_back(c)
				var w := _node(Vector3.ZERO, c)
				_tips.push_back(w)
				part("%s_car%d" % [id, i % int(_k.kinds)], w)
				_seats(w)
			if _has("pop"):
				_top = _node(Vector3.ZERO, _mid)
				part(id + "_pop", _top)
		"hop":
			nods = true
			cam_tilt = -0.16
			_hub = _node(Vector3(0, 0, -1.0))
			_hub.rotation.y = PI * 0.5
			_mid = _node(Vector3.ZERO, _hub)
			part(id + "_beast", _mid)
			_head = _node(_k.get("neck", ModelsSpuk.CAT_NECK), _mid)
			part(id + "_head", _head)
			_tail = _node(_k.get("tail", ModelsSpuk.CAT_TAIL), _mid)
			part(id + "_tail", _tail)
			_seats(_mid, _k.get("back", ModelsSpuk.CAT_BACK))
		"jets":
			nods = true
			for i: int in _k.n:
				var a := TAU * i / float(_k.n)
				var c := _node(Vector3(sin(a) * float(_k.r), 0, -1.0 + cos(a) * float(_k.r)))
				c.rotation.y = a
				part("%s_car%d" % [id, i % int(_k.kinds)], c)
				_cars.push_back(c)
				_y.push_back(0.0)
				_was.push_back(false)
				_seats(c)
		"tower":
			nods = true
			cam_tilt = -0.32
			_hub = _node(Vector3(0, _k.low, -1.0))
			part(id + "_car", _hub)
			for i: int in _k.ring:
				var a := TAU * (i + 0.5) / float(_k.ring)
				seat(_hub, Vector3(sin(a) * float(_k.r), 0.1, cos(a) * float(_k.r)), a)
			_head = _node(Vector3(0, _k.head, -1.0))
			part(id + "_head", _head)
			_top = _node(Vector3.ZERO, _head)
			part(id + "_hat", _top)
		"swing":
			nods = true
			cam_tilt = -0.20
			_hub = _node(_k.hook)
			part(id + "_ship", _hub)
			_seats(_hub)
		"tiers":
			nods = true
			for q in 3:
				var t: Array = ModelsXmas.TIERS[q]
				var n := _node(Vector3(0, t[0], -1.0))
				part("%s_tier%d" % [id, q], n)
				_cars.push_back(n)
				_y.push_back(float(t[0]))
				for i: int in int(t[2]):
					var a := TAU * i / float(t[2])
					var b := Basis(Vector3.UP, a + PI * 0.5)
					for x: float in [-0.22, 0.22]:
						seat(n, Vector3(sin(a) * float(t[1]), 0.0, cos(a) * float(t[1])) + b * Vector3(x, 0.58, -0.10), a + PI * 0.5)
			_top = _node(Vector3(0, _k.top, -1.0))
			part(id + "_wheel", _top)
	if _k.has("wings"):
		for g: float in [1.0, -1.0]:
			var w := _node((_k.wings as Vector3) * Vector3(g, 1, 1), _hub)
			w.scale.x = g
			part(id + "_wing", w)
			_wings.push_back(w)
	_place(0.0)


func _place(dt: float) -> void:
	match _k.move:
		"fly": _fly()
		"arms": _wave()
		"cups": _cups(dt)
		"hop": _hop()
		"jets": _jets(dt)
		"tower": _spire(dt)
		"swing": _swing(dt)
		"tiers": _tiers()


func _fly() -> void:
	_hub.rotation.y = _a
	var hub: float = _k.hub
	for i in _cars.size():
		var ph := _t * 0.66 + TAU * i * 2.0 / _cars.size()
		var lift := lerpf(-0.86, -0.22 + sin(ph) * _by(0.38, 0.44, 0.50), smoothstep(0.0, 1.0, pw))
		var up := cos(ph) * pw
		var a := _a + TAU * i / _cars.size()
		_arms[i].rotation = Vector3(-lift, TAU * i / _cars.size(), 0)
		var r := cos(lift) * float(_k.long)
		_cars[i].position = Vector3(sin(a) * r, hub + sin(lift) * float(_k.long) - 0.10, -1.0 + cos(a) * r)
		_cars[i].basis = Basis(Vector3.UP, a + PI * 0.5) * Basis(Vector3.RIGHT, -up * 0.30) * Basis(Vector3.BACK, lerpf(0.0, 0.20, pw) + sin(_t * 2.1 + i) * 0.05 * pw)


func _wave() -> void:
	var hub: float = _k.hub
	_hub.position.y = hub + pw * (0.12 + 0.10 * sin(_t * 1.7)) * _by(1.0, 1.3, 1.6)
	_hub.basis = Basis(Vector3(cos(_t * 0.5), 0, sin(_t * 0.5)), pw * 0.03) * Basis(Vector3.UP, _a)
	for i in _cars.size():
		var a := TAU * i / _cars.size()
		var lift := lerpf(-0.30, 0.02 + sin(_t * 1.25 + i * PI * 0.75) * _by(0.24, 0.28, 0.32), pw)      # je zwei Beine im Wechsel, wie beim Laufen
		_arms[i].basis = Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -lift)
		_cars[i].transform = Transform3D(Basis(Vector3.UP, _a + a + PI * 0.5) * Basis(Vector3.RIGHT, pw * 0.10), _hub.transform * _arms[i].transform * Vector3(0, 0.0, float(_k.long)))
		_cars[i].position -= _cars[i].basis.x * 0.95        # der Korb hängt außen neben dem Fuß


func _cups(dt: float) -> void:
	_hub.rotation.y = _a
	_mid.rotation.y = -_a * 1.4
	for i in _cars.size():
		if player_seat >= 0 and player_seat / 2 == i:
			_cars[i].rotation.y += drive.x * dt * 1.6 * pw
		_cars[i].rotation.y += dt * sin(_t * 0.5 + i * 1.9) * _by(0.70, 0.78, 0.86) * pw
		if state != RUN and dt > 0.0:                # zum Aussteigen wieder nach außen drehen
			_cars[i].rotation.y = lerp_angle(_cars[i].rotation.y, TAU * i / _cars.size(), minf(1.0, dt * 1.6))
		_tips[i].position.y = absf(sin(_t * 1.9 + i * 1.1)) * 0.10 * pw
		_tips[i].rotation = Vector3(sin(_t * 2.3 + i) * 0.045, 0, cos(_t * 1.9 + i * 2.0) * 0.045) * pw
	if _top:                                        # in der Mitte taucht jemand auf und wieder ab
		var u := fposmod(_t * 0.09, 1.0)
		_up = smoothstep(0.10, 0.18, u) * smoothstep(0.52, 0.44, u) * pw
		_top.position.y = lerpf(-1.25, 0.0, _up) + 0.06 * sin(_t * 2.0)
		_top.rotation.y = _a * 0.4 + sin(_t) * 0.4
		_top.visible = _up > 0.02


func _hop() -> void:
	var u := _t * 1.65
	var h := pow(absf(sin(u)), 0.9) * _by(0.52, 0.62, 0.72) * pw
	_mid.position.y = h
	_mid.rotation = Vector3(-cos(u) * signf(sin(u)) * 0.17 * pw, sin(_t * 0.5) * 0.10 * pw, sin(_t * 0.9) * 0.05 * pw)
	_head.rotation = Vector3(cos(u) * signf(sin(u)) * 0.12 * pw + sin(_t * 0.7) * 0.05, sin(_t * 0.8) * 0.24, 0)
	_tail.rotation = Vector3(sin(_t * 1.3) * 0.12, 0, sin(_t * 1.9) * 0.26)


func _jets(dt: float) -> void:
	var n := _cars.size()
	for i in n:
		var u := fposmod(_t * 0.13 - float(i * 2 % n) / n - (0.08 if i >= n / 2 else 0.0), 1.0)
		var want := smoothstep(0.08, 0.32, u) * smoothstep(0.98, 0.58, u) * _by(2.0, 2.3, 2.6) * pw
		_y[i] = lerpf(_y[i], want, minf(1.0, dt * 4.0)) if dt > 0.0 else 0.0
		var free := smoothstep(0.2, 1.2, _y[i])
		_cars[i].position.y = float(_k.low) + _y[i] + sin(_t * 2.4 + i * 1.7) * 0.07 * free
		_cars[i].rotation = Vector3(sin(_t * 1.4 + i) * 0.05 * free, TAU * i / n + sin(_t * 0.9 + i) * 0.35 * free, cos(_t * 1.2 + i * 2.0) * 0.07 * free)
		var high := _y[i] > 0.4
		if high and not _was[i] and state == RUN:
			Sfx.at(_k.cry, _cars[i].global_position, 0.30)
		_was[i] = high


## Höhe 0..1: in Schleifen ruhig hinauf, oben verweilen, in weichen Hüpfern hinunter
func _height(t: float) -> float:
	var u := clampf(t / duration, 0.0, 0.9999) * 2.0
	var i := int(u)
	var f := u - i
	var top: float = [0.80, 1.0][i]
	if f < 0.50:
		return top * smoothstep(0.02, 0.50, f)
	if f < 0.60:
		return top
	var g := (f - 0.60) / 0.36
	if g >= 1.0:
		return 0.0
	if wild:
		return plunge((f - 0.60) * duration * 0.5 / pace(), top * 20.0, 0.0) / 20.0
	var s := floorf(g * 4.0)
	var q := g * 4.0 - s
	return top * (1.0 - (s + q * q * (3.0 - 2.0 * q)) / 4.0) + sin(q * PI) * 0.03


func _grown() -> void:
	if _head:
		_head.position.y = float(_k.head) + high


func _spire(dt: float) -> void:
	var low: float = _k.low
	var h := _height(run_t) if state == RUN else 0.0
	var y := lerpf(low, float(_k.top) + high, h)
	arms_up = state == RUN and y < _hub.position.y - 0.02 and h > 0.2
	_hub.position.y = lerpf(_hub.position.y, y, minf(1.0, dt * 8.0)) if dt > 0.0 else low
	_hub.rotation.y = _a * 0.45 if state == RUN else lerp_angle(_hub.rotation.y, 0.0, minf(1.0, dt * 2.0))
	var open := h > 0.62
	if open and _up <= 0.0:
		Sfx.at("slideup", _top.global_position, 0.35)
	_up = move_toward(_up, 1.0 if open else 0.0, dt * 1.4)
	var o := smoothstep(0.0, 1.0, _up)
	_top.position = Vector3(o * 0.55, o * 1.05, 0)
	_top.rotation.z = -o * 0.42
	_head.rotation.y = sin(_t * 0.5) * 0.35


func _swing(_dt: float) -> void:
	var a := sin(_t * 1.32) * _by(0.36, 0.42, 0.48) * pw
	arms_up = absf(a) > 0.30
	_hub.rotation = Vector3(sin(_t * 0.7) * 0.03 * pw, 0, a)
	for i in _wings.size():
		var g := 1.0 if i % 2 == 0 else -1.0
		_wings[i].rotation.z = g * (0.10 + sin(_t * 2.64) * 0.30 * pw + sin(_t * 0.9) * 0.05)
		_wings[i].rotation.y = -g * 0.10


## Weihnachtspyramide: jedes Stockwerk dreht andersherum und wiegt sich leise auf und ab
func _tiers() -> void:
	for q in _cars.size():
		_cars[q].rotation.y = _a * [1.0, -1.25, 1.6][q]
		_cars[q].position.y = _y[q] + pw * (0.10 + 0.10 * sin(_t * 1.1 + q * 1.7)) * _by(0.8, 1.0, 1.3)
	_top.rotation.y = -_t * 0.5 - _a * 1.2


func _run(dt: float) -> void:
	pw = _ease(3.5)
	_t += dt
	_a += dt * _by(0.42, 0.46, 0.50) * pw
	if not _k.move in ["tower", "swing"]:
		arms_up = _k.move in ["arms", "hop"] and fmod(run_t, 7.0) > 5.0
	_place(dt)
	_said -= dt
	if _k.has("cry") and _k.move != "jets" and _said <= 0.0 and pw > 0.8:
		_said = randf_range(7.0, 12.0)
		Sfx.at(_k.cry, global_position + Vector3.UP * 3.0, 0.35)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.5)
	_t += dt * 0.4
	arms_up = false
	_place(maxf(dt, 0.0001))
