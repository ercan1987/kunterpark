class_name Shop
extends Building
## Buden, Spielbuden und Toiletten. Was sie bewirken, steht im Katalog.
## Hier stehen auch Warteschlange, Kabinen und Pannen.

const LINE := [Vector2(0, 1.34), Vector2(0.12, 1.95), Vector2(0.62, 2.45), Vector2(-0.1, 2.7), Vector2(-0.72, 2.4)]
const STANDS := [Vector2(0, 2.45), Vector2(-1.5, 2.45), Vector2(1.5, 2.45)]
const DIRTY := 24.0              ## so viele Besuche hält ein Klo sauber

var line: Array[Guest] = []      ## wer ansteht, der Erste wird bedient
var stands: Array = [null, null, null]      ## Spielbuden: drei spielen gleichzeitig
var cabins: Array = [null, null]   ## links Mädchen, rechts Jungen
var wear := 0.0
var broken := false
var dirt := 0.0                  ## nur Toiletten
var _doors: Array[Node3D] = []
var _open := [0.0, 0.0]          ## Türen: 0 zu, 1 offen
var _want := [0.0, 0.0]
var _bounce := 0.0
var _model: MeshInstance3D
var _grow := 1.0
var _seller: Node3D              ## steht nur da, wenn die Bude läuft
var _hop := 0.0


func _build() -> void:
	_model = part(id if def.cat == "game" else "shop_" + id)
	if ResourceLoader.exists("res://assets/meshes/seller_shop_%s.res" % id):
		_seller = part("seller_shop_" + id, _model)
	if id == "toilet":
		for i in 2:
			var h := Node3D.new()
			h.position = Vector3([-0.72, 0.72][i], 0.1, 0.72)
			_model.add_child(h)
			part("toilet_door%d" % i, h)
			_doors.push_back(h)


func _refit() -> void:
	_grow = 1.0 + 0.13 * (level - 1)
	_model.scale = Vector3.ONE * _grow


func tick(dt: float) -> void:
	if level > 1 and _deco_top:
		_deco_top.rotation.y += dt * 2.2
	if _bounce > 0.0:
		_bounce = maxf(0.0, _bounce - dt * 2.5)
		var s := sin(_bounce * PI * 3.0) * _bounce * 0.07
		_model.scale = Vector3(1.0 - s, 1.0 + s, 1.0 - s) * _grow
	if _seller:
		var there := is_open()
		if there != _seller.visible:
			_seller.visible = there
			Fx.puff(park, global_transform * Vector3(0, 1.3, -0.25), Color("fffdf8"))
		_hop = maxf(0.0, _hop - dt * 1.6)
		_seller.position.y = absf(sin(_hop * PI * 2.0)) * 0.1 + sin(Game.gtime * 2.1 + position.x) * 0.012
		_seller.rotation.y = sin(Game.gtime * 0.7 + position.z) * 0.12
	for i in _doors.size():
		if _open[i] != _want[i]:
			_open[i] = move_toward(_open[i], _want[i], dt * 2.8)
			_doors[i].rotation.y = [-1.0, 1.0][i] * smoothstep(0.0, 1.0, _open[i]) * 1.75


func door(i: int, open: bool) -> void:
	if _want[i] != float(open):
		_want[i] = float(open)
		Sfx.at("door", global_position, 0.5)


func door_state(i: int) -> float:
	return _open[i]


func line_pos(i: int) -> Vector3:
	var p: Vector2 = LINE[mini(i, LINE.size() - 1)]
	return global_transform * Vector3(p.x, 0, p.y)


func stand_pos(i: int) -> Vector3:
	return global_transform * Vector3(STANDS[i].x, 0, STANDS[i].y)


func counter() -> Vector3:
	return global_transform * Vector3(0, 1.05, 0.55)


func cabin_pos(i: int, z: float) -> Vector3:
	return global_transform * Vector3([-0.4, 0.4][i] * _grow, 0.1 if z < 1.0 else 0.0, z)


func served(paid := -1) -> void:
	paid = price if paid < 0 else paid
	_bounce = 1.0
	_hop = 1.0
	visits += 1
	income += paid
	Game.earn(paid, "game" if def.cat == "game" else "food")
	if id == "toilet":
		dirt += 1.0 * minf(1.6, park.director.level()) / (1.0 + 0.5 * (level - 1))
		if dirt >= DIRTY:
			_shut()
	elif def.get("group", "") != "service":
		wear += 0.0045 * park.director.level() * [1.0, 0.7, 0.5][level - 1]
		if wear > 0.3 and randf() < (wear - 0.3) * 0.1:
			break_down()


func break_down() -> void:
	broken = true
	Sfx.at("break", global_position)
	Fx.burst(park, global_position + Vector3.UP * 2.0, "dust", 1.0)
	Game.toast.emit("%s ist kaputt!" % def.name, "repair")
	_shut()


func repair() -> void:
	if broken or dirt >= DIRTY:
		Sfx.at("fixed", global_position)
		Fx.burst(park, global_position + Vector3.UP * 2.5, "stars")
	broken = false
	wear = 0.0
	dirt = 0.0
	fix = 0.0


## Zumachen: alle Wartenden ziehen enttäuscht weiter.
func _shut() -> void:
	for g in line.duplicate():
		g.sent_away()
	for g: Variant in stands.duplicate():
		if g:
			(g as Guest).sent_away()


func clear_out() -> void:
	_shut()


func is_open() -> bool:
	return super() and not broken and dirt < DIRTY and not (id == "toilet" and park.trouble.dry)


func shut_reason() -> String:
	if works > 0.0:
		return "works"
	if broken or id == "toilet" and park.trouble.dry:
		return "broken"
	if dirt >= DIRTY:
		return "dirty"
	return super()


## Ist diese Bude heute besonders gefragt?
func hot() -> float:
	var f := 1.0
	if park.director:
		if park.director.trend == id:
			f *= 2.2
		if park.director.weather == "heat" and def.get("hot", false):
			f *= 2.0
		if park.director.weather in ["rain", "snow"] and def.get("rain", false):
			f *= 2.0
	return f


func to_dict() -> Dictionary:
	var d := super()
	d["w"] = wear
	d["b"] = broken
	d["di"] = dirt
	return d


func from_dict(d: Dictionary) -> void:
	super(d)
	wear = float(d.get("w", 0.0))
	broken = bool(d.get("b", false))
	dirt = float(d.get("di", 0.0))
