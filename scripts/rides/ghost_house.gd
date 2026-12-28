class_name GhostHouse
extends HouseRide
## Spukvilla: vier Wagen fahren zwei Runden durchs Haus, drinnen springen Gespenster auf.
## Wer selbst mitfährt, fährt durch die Zimmer der Innenwelt.

var _carts: Array[Node3D] = []
var _spooks: Array[Node3D] = []
var _s := 0.0
var _boo := 0.0


func _skin() -> Dictionary:
	return {"base": "ghost_base", "cart": "ghost_cart", "pop": "ghost_spook", "cry": ["boo", "ooh"]}


func _build() -> void:
	part(_skin().base)
	for i in 4:
		var c := Node3D.new()
		add_child(c)
		part(_skin().cart, c)
		_carts.push_back(c)
		seat(c, Vector3(-0.26, 0.32, 0.0))
		seat(c, Vector3(0.26, 0.32, 0.0))
	for i in 5:
		var g := Node3D.new()
		g.position = Vector3(-3.0 + i * 1.5, -1.3, -3.45 if i % 2 == 0 else -1.75)
		g.rotation.y = 0.0 if i % 2 == 0 else PI
		add_child(g)
		part(_skin().pop, g).scale = Vector3.ONE * float(_skin().get("size", 1.0))
		_spooks.push_back(g)
	_place()


func _place() -> void:
	for i in _carts.size():
		_carts[i].visible = true
		var t := _s + (1.5 - i) * 0.062
		var p := ModelsMore.ghost_point(t)
		var q := ModelsMore.ghost_point(t + 0.008) - ModelsMore.ghost_point(t - 0.008)
		_carts[i].position = p + Vector3(0, 0, -1.0)
		_carts[i].rotation.y = atan2(q.x, q.z)


## Wo die Schiene im rechten Torbogen verschwindet und links wieder herauskommt
const DOOR := 0.2

func _way_in(part_: float) -> void:
	_s = DOOR * smoothstep(0.0, 1.0, part_ * 0.8) / smoothstep(0.0, 1.0, 0.8)
	_place()


func _way_out(part_: float) -> void:
	_s = 1.0 - DOOR * (1.0 - smoothstep(0.0, 1.0, 0.2 + part_ * 0.8)) / (1.0 - smoothstep(0.0, 1.0, 0.2))
	_place()


func _inside() -> void:
	arms_up = false
	var me := guest_of_honour() / 2
	for i in _carts.size():
		_carts[i].global_transform = tour.place_at((me - i) * gap())
		_carts[i].visible = i == me or riders[i * 2] != null or riders[i * 2 + 1] != null      # leere Wagen versperren nur die Sicht


func _outside(part_: float, dt: float) -> void:
	pw = _ease(1.5)
	var laps := 2.0
	_s = laps * smoothstep(0.0, 1.0, part_) * 0.35 + laps * part_ * 0.65
	_place()
	var inside := false
	for i in _spooks.size():
		var near := false
		for c in _carts:
			if Vector2(c.position.x - _spooks[i].position.x, c.position.z - _spooks[i].position.z).length() < 2.0:
				near = true
		inside = inside or near
		_spooks[i].position.y = lerpf(_spooks[i].position.y, 0.35 + sin(Game.gtime * 5.0 + i) * 0.12 if near else -1.3, minf(1.0, dt * 7.0))
	arms_up = inside
	_boo -= dt
	if inside and _boo <= 0.0:
		_boo = 4.5
		Sfx.at((_skin().cry as Array).pick_random(), global_position, 0.6)


func _idle(_dt: float) -> void:
	if state == LOAD:
		_s = 0.0
		_place()
