class_name Buddy
extends Guest
## Ein anderes Kind, das gerade auch hier ist. Bewegt sich nach dem, was über das Netz kommt.

const MAY_POSE := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17]

var id := ""
var chef := false                  ## baut gerade und läuft nicht selbst herum
var _dest := Vector3.ZERO
var _v := Vector3.ZERO
var _yaw := 0.0
var _pose := 0
var _age := 0.0
var _fresh := true
var tag: Label3D
var crown: Sprite3D
var plan: Building                 ## Bauplan, den der andere gerade in der Hand hält
var _plan := ""


func dress_up(who: Dictionary) -> void:
	name = who.name
	var l: Array = who.look
	shirt = SHIRTS[int(l[0]) % SHIRTS.size()]
	hair = HAIRS[int(l[1]) % HAIRS.size()]
	hair_type = int(l[2]) % 4
	skin = [0.0, 0.2, 0.45, 0.7, 1.0][int(l[3]) % 5]
	pants = (int(l[4]) % 6) / 6.0
	scale = 0.95
	happy = 80.0
	hat = -1
	fam = null
	state = FREE
	hidden = true
	pos = Vector3(0, 0, 37)
	cell = Park.cell_of(pos)
	tag = Label3D.new()
	tag.text = name
	tag.font = UiKit.bold
	tag.font_size = 44
	tag.outline_size = 16
	tag.modulate = Color("fff6d8")
	tag.outline_modulate = Color("5a3a8a")
	tag.pixel_size = 0.0048
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.render_priority = 3
	tag.outline_render_priority = 2
	park.add_child(tag)
	crown = Sprite3D.new()
	crown.texture = Catalog.icon("crown")
	crown.pixel_size = 0.011
	crown.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	crown.no_depth_test = true
	crown.visible = false
	park.add_child(crown)


## Durchscheinendes Gebäude an einer Stelle, noch nicht gebaut.
static func plan_of(p: Park, item: String, o: Vector2i, r: int, c: Color) -> Building:
	var b := Park.make(item)
	b.setup(p, item, o, r)
	if b.def.cat == "deco" and not b is Landmark:
		b.part("deco_" + item)
	b.mat.set_shader_parameter("ghost", 1.0)
	b.mat.set_shader_parameter("ghost_col", c)
	_move_plan(b, o, r)
	return b


static func _move_plan(b: Building, o: Vector2i, r: int) -> void:
	b.origin = o
	b.rot = r
	b.size = Building.rotated_size(b.def, r)
	if b.id in Catalog.STREET and b.park.is_path(o):
		b.transform = Building.way_spot(o, r).translated(Vector3.UP * 0.04)
	else:
		b.transform = Transform3D(Basis(Vector3.UP, r * PI * 0.5), Building.center_of(o, b.size) + Vector3.UP * 0.04)


func _show_plan(m: Dictionary) -> void:
	var t := str(m.get("t", "")) if chef else ""
	var g: Array = m.g if m.get("g") is Array and m.g.size() == 3 else []
	if g.is_empty() or not Together._kind(t):
		if plan:
			plan.queue_free()
			plan = null
		_plan = t
		return
	var o := Vector2i(Share._n(g[0], 0, Park.N - 1), Share._n(g[1], 0, Park.N - 1))
	var r := Share._n(g[2], 0, 3)
	if plan == null or _plan != t:
		if plan:
			plan.queue_free()
		plan = plan_of(park, t, o, r, shirt.lerp(Color.WHITE, 0.25))
		park.meet.add_child(plan)
	else:
		_move_plan(plan, o, r)
	_plan = t


func quit() -> void:
	if plan:
		plan.queue_free()
		plan = null
	tag.queue_free()
	crown.queue_free()
	crowd.list.erase(self)


static func _f(v: Variant, lo: float, hi: float) -> float:
	return clampf(float(v), lo, hi) if (v is float or v is int) and is_finite(float(v)) else 0.0


## Neue Angaben. Nichts davon wird ungeprüft übernommen.
func hear(m: Dictionary) -> void:
	_dest = Park.clamp_pos(Vector3(_f(m.get("x"), -150, 150), 0, _f(m.get("z"), -150, 150)))
	_dest.y = _f(m.get("y"), 0, 3)
	var v: Array = m.v if m.get("v") is Array and m.v.size() == 2 else [0, 0]
	_v = Vector3(_f(v[0], -6, 6), 0, _f(v[1], -6, 6))
	_yaw = _f(m.get("w"), -7, 7)
	var p := Share._n(m.get("o"), 0, 17)
	_pose = p if p in MAY_POSE else 0
	chef = Share._n(m.get("c"), 0, 1) == 1
	var h := str(m.get("e", ""))
	var po := Catalog.portion(h)
	held = po[0] if po[0] in Crowd.HELD else ""
	size = po[1]
	var fo: Variant = m.get("f")
	if held in Crowd.FOOD and fo is Array and fo.size() == 2:
		bites = Share._n(fo[0], 0, 3)
		if Share._n(fo[1], 0, 1) == 1 and bite_t <= 0.0:
			bite_t = bite_len()
	else:
		bites = size
	hat = Share._n(m.get("h"), -1, Crowd.HATS - 1)
	balloon = Share._n(m.get("b"), 0, 1) == 1
	_show_plan(m)
	_age = 0.0
	ride = null
	state = FREE
	if m.get("r") is Array and m.r.size() == 3:
		var b := park.building_at(Vector2i(Share._n(m.r[0], 0, Park.N - 1), Share._n(m.r[1], 0, Park.N - 1)))
		if b is Ride and not (b as Ride).riders.is_empty():
			ride = b
			seat = _seat(Share._n(m.r[2], 0, 200) % ride.riders.size())
			state = RIDE
	if _fresh or pos.distance_to(_dest) > 9.0:
		_fresh = false
		pos = _dest
		yaw = _yaw
	hidden = chef


## Sitzt dort schon jemand, den nächsten freien Platz nehmen.
func _seat(k: int) -> int:
	for i in ride.riders.size():
		var s := (k + i) % ride.riders.size()
		if ride.riders[s] == null:
			return s
	return k


func tick(dt: float) -> void:
	_age += dt
	if icon_t > 0.0:
		icon_t -= dt
	bite_t = maxf(0.0, bite_t - dt)
	if state == RIDE:
		if ride == null or not is_instance_valid(ride) or seat >= ride.riders.size():
			state = FREE
			ride = null
		elif ride.riders[seat] != null:
			seat = _seat(seat)
	if state != RIDE:
		state = FREE
		var goal_ := _dest + _v * minf(_age, 1.6)
		goal_ = Park.clamp_pos(goal_) + Vector3.UP * _dest.y
		pos = pos.lerp(goal_, minf(1.0, dt * 7.0))
		var fast := Vector2(goal_.x - pos.x, goal_.z - pos.z).length() > 0.25 or _v.length() > 0.2 and _age < 1.6
		pose = 1 if fast and _pose in [0, 1] else _pose if _pose != 1 else 0
		yaw = lerp_angle(yaw, atan2(_v.x, _v.z) if _v.length() > 0.2 else _yaw, minf(1.0, dt * 9.0))
		cell = Park.cell_of(pos).clamp(Park.area.position, Park.area.end - Vector2i.ONE)
	var top := pos
	if plan:
		top = plan.position + Vector3.UP * (float(plan.def.h) * 0.8 + 0.6)
	tag.visible = true
	tag.position = top + Vector3.UP * (1.95 if not chef else 2.7)
	crown.visible = chef
	crown.texture = Catalog.icon("crown" if Net.people.get(id, {}).get("host", false) else "hammer")
	crown.position = top + Vector3.UP * (1.6 + sin(Game.gtime * 2.0) * 0.15)
