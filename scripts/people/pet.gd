class_name Pet
extends Node3D
## Haustier: schlüpft aus einem Ei, läuft im Park herum, folgt der eigenen Figur und wird größer, wenn man sich kümmert.

const KINDS := {"dog": ["Hündchen", "dog", "Wuff"], "cat": ["Kätzchen", "cat", "Miau"], "dragon": ["Drachenbaby", "dragon", "Fauch"], "penguin": ["Pinguin", "penguin", "Watschel"]}
const LEVEL := [0, 3, 8, 16, 30]   ## so oft gekümmert, so groß

var park: Park
var cell := Vector2i(19, 36)
var _to := Vector3.ZERO
var _mesh: MeshInstance3D
var _hop := 0.0
var _mood := 0.0                   ## freut sich gerade
var _egg := false
var _bubble: Sprite3D


func _init(p: Park) -> void:
	park = p


static func have() -> bool:
	return not Game.pet.is_empty() and Game.pet.get("kind", "") != ""


static func grown() -> int:
	var n := 1
	for i in LEVEL.size():
		if int(Game.pet.get("care", 0)) >= LEVEL[i]:
			n = i + 1
	return n


func _ready() -> void:
	_mesh = MeshInstance3D.new()
	add_child(_mesh)
	_bubble = Sprite3D.new()
	_bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_bubble.pixel_size = 0.004
	_bubble.visible = false
	add_child(_bubble)
	refresh()


func refresh() -> void:
	_mesh.material_override = park.world.toy
	visible = have() or Game.pet.has("egg")
	_egg = Game.pet.has("egg") and not have()
	if have():
		_mesh.mesh = Catalog.mesh("pet_" + str(Game.pet.kind))
		_mesh.scale = Vector3.ONE * (0.62 + grown() * 0.1)
	elif _egg:
		_mesh.mesh = Catalog.mesh("pet_egg")
		_mesh.scale = Vector3.ONE
		position = Vector3(1.4, 0, 33.0)


func place() -> void:
	cell = Vector2i(19, 36)
	position = Park.pos_of(cell)
	_to = position


## Das Tier meldet sich.
func voice(v := 0.7) -> void:
	Sfx.at({"dog": "bark", "cat": "meow", "dragon": "croak", "penguin": "giggle"}[Game.pet.kind], position, v)


func show_icon(i: String) -> void:
	_bubble.texture = Catalog.icon(i)
	_mood = 2.2


func _process(dt: float) -> void:
	dt = minf(dt, 0.1)
	if not visible:
		return
	_mood = maxf(0.0, _mood - dt)
	_bubble.visible = _mood > 0.0
	_bubble.position = Vector3(0, 1.5 + sin(Game.gtime * 5.0) * 0.05, 0)
	if _egg:
		_mesh.rotation.z = sin(Time.get_ticks_msec() * 0.012) * 0.12 * float(fmod(Time.get_ticks_msec() * 0.001, 3.0) < 0.9)
		return
	if randf() < dt * 0.05:
		voice(0.5)
	var p := park.crowd.player if Game.mode != "visit" else null
	var speed := 1.7
	if p:
		var back := p.pos - Vector3(sin(p.yaw - 0.7), 0, cos(p.yaw - 0.7)) * 1.05
		_to = Vector3(back.x, 0, back.z)
		var far := position.distance_to(_to)
		if far > 14.0:
			position = _to
		speed = clampf(far * 2.4, 0.0, 6.5)
		cell = Park.cell_of(position)
	else:
		if Game.speed <= 0.0:
			return
		if Vector2(position.x - _to.x, position.z - _to.z).length() < 0.15 and randf() < dt * 0.9:
			var o: Array[Vector2i] = []
			for d in Park.DIRS:
				if park.is_path(cell + d):
					o.push_back(cell + d)
			if o.is_empty() and not park.is_path(cell):
				place()
			elif not o.is_empty():
				cell = o.pick_random()
				_to = Park.pos_of(cell) + Vector3(randf_range(-0.5, 0.5), 0, randf_range(-0.5, 0.5))
	var d := _to - position
	d.y = 0.0
	if d.length() > 0.08:
		position += d.normalized() * minf(d.length(), speed * dt)
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), minf(1.0, dt * 8.0))
		_hop += dt * 9.0
	elif _mood > 0.0:
		_hop += dt * 8.0
	else:
		_hop = lerpf(_hop, roundf(_hop / PI) * PI, minf(1.0, dt * 8.0))
	_mesh.position.y = absf(sin(_hop)) * (0.16 if _mood > 0.0 else 0.09)
	_mesh.rotation.x = sin(_hop * 2.0) * 0.05


## Streicheln oder füttern. Zählt je Tag nur ein paarmal.
func care(food: bool) -> String:
	if Game.mode == "visit":
		show_icon("heart")
		Fx.burst(park, position + Vector3.UP * 0.8, "hearts", 0.7)
		return Loc.f("%s mag dich!", Game.pet.name)
	var day := park.director.day_no
	var g := Game.pet
	var key := "fed" if food else "petted"
	if int(g.get(key, 0)) == day:
		show_icon("sleepy" if food else "smile")
		return Loc.f("%s ist %s.", [g.name, "pappsatt" if food else "schon ganz glücklich"])
	g[key] = day
	var before := grown()
	g["care"] = int(g.get("care", 0)) + (2 if food else 1)
	show_icon("heart")
	voice()
	Fx.burst(park, position + Vector3.UP * 0.8, "hearts", 0.7)
	Game.count_stat("pet")
	if grown() > before:
		refresh()
		return Loc.f("%s ist gewachsen! Jetzt bringt es dir jeden Tag etwas mit.", g.name) if before == 1 else Loc.f("%s ist wieder ein Stück gewachsen!", g.name)
	return Loc.f("%s, %s! %s hat dich lieb.", [KINDS[g.kind][2], Loc.t(KINDS[g.kind][2]).to_lower(), g.name])


## Morgens bringt das Tier etwas mit, je größer, desto mehr.
func morning() -> void:
	if not have() or grown() < 2 or Game.free_mode():
		return
	var n := [0, 0, 200, 450, 900, 1600][grown()] as int
	Game.earn(n, "prize")
	Game.toast.emit(Loc.f("%s hat %d Münzen im Gebüsch gefunden!", [Game.pet.name, n]), KINDS[Game.pet.kind][1])
