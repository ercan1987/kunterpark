class_name TaleStage
extends Node3D
## Alles, was die Geschichte in den Park stellt: den Laternenturm, die wartende Figur am Tor und die Dinge zum Suchen.

const PLACE := Vector3(-3.4, 0, 46.2)          ## Mitte der Bühne vor dem Tor
const HILL := Vector3(27.0, 0, -61.0)          ## Laternenhügel im Norden, wandert mit der Inselgröße

var park: Park
var tower: Node3D
var waiting: Actor                             ## steht am Tor und möchte erzählen
var things: Array[MeshInstance3D] = []
var _parts := {}
var _land := -1
var _look := ""


func _init(p: Park) -> void:
	park = p


static func hill(land: int) -> Vector3:
	var g := Island.GROW[land] * 2.0
	return HILL + Vector3(g * 0.6, 0, -g * 2.0)


func _ready() -> void:
	if Game.isle != "home":
		return
	tower = Node3D.new()
	add_child(tower)
	for k: String in ["tower", "ivy", "lamp0", "lamp1", "party"]:
		var m := MeshInstance3D.new()
		m.mesh = Catalog.mesh("tale_" + k)
		m.material_override = park.world.toy
		if k.begins_with("lamp"):
			m.position.y = 8.5
			m.scale = Vector3.ONE * 1.35
		tower.add_child(m)
		_parts[k] = m
	for i in 4:
		var s := MeshInstance3D.new()
		s.mesh = Catalog.mesh("tale_shard%d" % i)
		s.material_override = park.world.toy
		s.scale = Vector3.ONE * 1.5
		tower.add_child(s)
		_parts["shard%d" % i] = s
	refresh()


var _told := []


## Turm so zeigen, wie weit die Geschichte ist. bright: gerade eben angezündet.
func refresh(bright := false) -> void:
	if tower == null:
		return
	var on := bright or Tale.lit() or not Tale.active()
	_parts.lamp0.visible = not on
	_parts.lamp1.visible = on
	_parts.party.visible = on
	_parts.ivy.visible = not on and not Tale.seen("h4")
	for i in 4:
		_parts["shard%d" % i].visible = on or Tale.active() and Tale.has_shard(i)


func _process(dt: float) -> void:
	if tower:
		var now := [Tale.active(), Tale.at("home"), Tale.shards()]      # neues Spiel, geladen, weitererzählt
		if now != _told:
			_told = now
			refresh()
		if _land != park.world.land:
			_land = park.world.land
			tower.position = hill(_land)
			tower.position.y = Island.height(tower.position.x, tower.position.z, _land, Island.shape(_land)) + 0.7
			tower.rotation.y = atan2(-tower.position.x, 20.0 - tower.position.z)
		for i in 4:
			var a := Game.gtime * 0.35 + TAU * i / 4.0
			(_parts["shard%d" % i] as Node3D).position = Vector3(cos(a) * 2.7, 9.6 + sin(Game.gtime * 1.3 + i * 1.6) * 0.3, sin(a) * 2.7)
			(_parts["shard%d" % i] as Node3D).rotation.y = -a
		if (_parts.lamp1 as Node3D).visible:
			_parts.lamp1.rotation.z = sin(Game.gtime * 1.6) * 0.035
	if waiting and waiting.goal == Vector3.INF:
		var p := park.crowd.player
		waiting.look_to(p.pos if p and p.pos.distance_to(waiting.position) < 6.0 else PLACE + Vector3(0.8, 0, 4))
	for i in things.size():
		things[i].position.y = 0.16 + absf(sin(Game.gtime * 1.9 + i)) * 0.24
		things[i].rotation.y += dt * 0.9


# --- Wer wartet am Tor? ------------------------------------------------------------------------------

func call_in(who: String) -> void:
	if waiting and waiting.who == who:
		return
	dismiss()
	waiting = Actor.new(who)
	waiting.position = PLACE + Vector3(-1.2, 0, 5.5)
	waiting.mood = 2
	add_child(waiting)
	waiting.walk(PLACE)
	waiting.look_to(PLACE + Vector3(0.8, 0, 4))
	waiting.sign_("talk")


func dismiss() -> void:
	if waiting:
		waiting.queue_free()
	waiting = null


# --- Dinge zum Suchen ---------------------------------------------------------------------------------

func clear() -> void:
	for t in things:
		t.queue_free()
	things.clear()


func hide_things(kind: String, n: int) -> void:
	clear()
	var spots: Array[Vector3] = []
	for i in Park.N * Park.N:
		if park.path[i] == 0:
			var c := Park.at_ix(i)
			if Park.inside(c) and park.building_at(c) == null and not Isles.hole(c) and Park.DIRS.any(func(d: Vector2i) -> bool: return park.is_path(c + d)):
				spots.push_back(Park.pos_of(c))
	spots.shuffle()
	# ist der Park noch winzig, liegt der Rest vor dem Tor
	for x: float in [-4.6, 4.8, -5.2, 5.4, -4.9]:
		spots.push_back(Vector3(x, 0, 42.6 + absf(x) * 0.7))
	var last := maxi(0, spots.size() - 5)
	for gap: float in [13.0, 7.0, 1.5]:
		for i in spots.size():
			if things.size() >= n:
				return
			if i >= last and gap > 2.0:
				break
			var p := spots[i]
			if things.any(func(t: MeshInstance3D) -> bool: return Vector2(t.position.x - p.x, t.position.z - p.z).length() < gap):
				continue
			var m := MeshInstance3D.new()
			m.mesh = Catalog.mesh("tale_find_" + kind)
			m.material_override = park.world.toy
			m.position = p
			m.rotation.y = randf() * TAU
			m.scale = Vector3.ONE * 1.45
			var s := Sprite3D.new()
			s.texture = Catalog.icon("spark")
			s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			s.pixel_size = 0.004
			s.position.y = 1.05
			m.add_child(s)
			add_child(m)
			things.push_back(m)


## Liegt hier etwas? Wer es findet, hebt es auf.
func take(at: Vector3, r: float) -> bool:
	for m in things:
		if Vector2(m.position.x - at.x, m.position.z - at.z).length() < r:
			things.erase(m)
			Fx.burst(park, m.position + Vector3.UP * 0.6, "stars", 0.9)
			m.queue_free()
			return true
	return false
