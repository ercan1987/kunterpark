class_name GhostHouse
extends Ride
## Spukvilla: vier Wagen fahren zwei Runden durchs Haus, drinnen springen Gespenster auf.

var _carts: Array[Node3D] = []
var _spooks: Array[Node3D] = []
var _s := 0.0
var _boo := 0.0
var _wild := 0.0


func _build() -> void:
	cam_off = Vector3(0, 1.1, 0.1)
	part("ghost_base")
	for i in 4:
		var c := Node3D.new()
		add_child(c)
		part("ghost_cart", c)
		_carts.push_back(c)
		seat(c, Vector3(-0.26, 0.32, 0.0))
		seat(c, Vector3(0.26, 0.32, 0.0))
	for i in 5:
		var g := Node3D.new()
		g.position = Vector3(-3.0 + i * 1.5, -1.3, -3.45 if i % 2 == 0 else -1.75)
		g.rotation.y = 0.0 if i % 2 == 0 else PI
		add_child(g)
		part("ghost_spook", g)
		_spooks.push_back(g)
	_place()


func _place() -> void:
	for i in _carts.size():
		var t := _s + (1.5 - i) * 0.062
		var p := ModelsMore.ghost_point(t)
		var q := ModelsMore.ghost_point(t + 0.008) - ModelsMore.ghost_point(t - 0.008)
		_carts[i].position = p + Vector3(0, 0, -1.0)
		var b := Basis(Vector3.UP, atan2(q.x, q.z))
		var h := 0.0
		if level == 2:
			# Super: Die Wagen drehen Pirouetten und hüpfen
			b *= Basis(Vector3.UP, TAU * 2.0 * smoothstep(0.1, 0.9, fposmod(t, 1.0)) * _wild)
			h = absf(sin(t * TAU * 3.0)) * 0.45 * _wild
		elif level == 3:
			# Mega: Der Spuk lässt die Wagen schweben, durchs Dach hinaus und in Schrauben ums Haus
			h = _wild * (4.6 + 4.2 * sin(t * TAU - 1.2))
			b *= Basis(Vector3.BACK, TAU * smoothstep(0.15, 0.55, fposmod(t, 1.0)) * float(floorf(t) >= 1.0 and floorf(t) <= 2.0))
			_carts[i].position.x *= 1.0 + 0.18 * _wild
		_carts[i].basis = b
		var up := Vector3.UP * 0.6
		_carts[i].position += Vector3.UP * maxf(0.0, h) + up - b * up


func _run(dt: float) -> void:
	pw = _ease(1.5)
	var laps := _by(2.0, 3.0, 4.0)
	_s = laps * smoothstep(0.0, 1.0, run_t / duration) * 0.35 + laps * (run_t / duration) * 0.65
	_wild = 0.0 if level == 1 else smoothstep(2.5, 6.0, run_t) * smoothstep(1.0, 4.5, duration - run_t)
	_place()
	var inside := false
	for i in _spooks.size():
		var near := false
		for c in _carts:
			if Vector2(c.position.x - _spooks[i].position.x, c.position.z - _spooks[i].position.z).length() < 2.0:
				near = true
		inside = inside or near
		_spooks[i].position.y = lerpf(_spooks[i].position.y, 0.35 + sin(Game.gtime * 5.0 + i) * 0.12 if near else -1.3, minf(1.0, dt * 7.0))
	arms_up = inside or _wild > 0.7
	_boo -= dt
	if inside and _boo <= 0.0:
		_boo = 4.5
		Sfx.at("boo", global_position, 0.7)


func _idle(_dt: float) -> void:
	if state == LOAD:
		_s = 0.0
		_wild = 0.0
		_place()
