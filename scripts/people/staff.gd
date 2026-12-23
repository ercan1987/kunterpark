class_name Staff
extends Node3D
## Putzi (Müll), Schraubi (Reparaturen) und Flausch (Stimmung).

class Helper:
	var type := ""
	var pos := Vector3.ZERO
	var yaw := 0.0
	var cell := Vector2i.ZERO
	var prev := Vector2i.ZERO
	var target := Vector3.ZERO
	var goal := Vector2i(-1, -1)
	var ride: Ride
	var work := 0.0
	var pose := 1
	var phase := randf()

const TYPES := ["cleaner", "mechanic", "mascot"]
const SHIRT := {"cleaner": Color("3fc9a6"), "mechanic": Color("ff9838"), "mascot": Color("f2b35e")}

var park: Park
var list: Array[Helper] = []
var _mm := {}
var _pay_t := 60.0


func _ready() -> void:
	for t: String in TYPES:
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/crowd.gdshader")
		m.set_shader_parameter("shirt", SHIRT[t])
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = Catalog.mesh("staff_" + t)
		mm.instance_count = 0
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = m
		mi.custom_aabb = AABB(Vector3(-120, -10, -120), Vector3(240, 60, 240))
		add_child(mi)
		_mm[t] = mm


func count(type: String) -> int:
	var n := 0
	for h in list:
		if h.type == type:
			n += 1
	return n


func wages() -> int:
	var s := 0
	for h in list:
		s += int(Catalog.item(h.type).wage)
	return s


func hire(type: String, free := false) -> void:
	if not free:
		Game.pay(Catalog.item(type).cost)
	var h := Helper.new()
	h.type = type
	h.cell = Park.GATE_CELLS[randi() % 2]
	h.prev = h.cell
	h.pos = Park.pos_of(h.cell)
	h.target = h.pos
	list.push_back(h)
	_resize()


func fire(type: String) -> void:
	for i in range(list.size() - 1, -1, -1):
		if list[i].type == type:
			list.remove_at(i)
			break
	_resize()


func _resize() -> void:
	for t: String in TYPES:
		_mm[t].instance_count = count(t)
	park.changed.emit()


func tick(dt: float) -> void:
	_pay_t -= dt
	if _pay_t <= 0.0:
		_pay_t = 60.0
		Game.pay(wages())
	for h in list:
		if h.work > 0.0:
			h.work -= dt
			h.pose = 4 if h.type == "mascot" else 5
			if h.work <= 0.0:
				_done(h)
			elif h.type == "mascot" and h.ride and is_instance_valid(h.ride):
				for g in h.ride.queue:
					g.feel(dt * 0.9)
			continue
		h.pose = 1
		if not _go(h, dt):
			continue
		if not park.is_path(h.cell):
			h.cell = Park.GATE_CELLS[0]
			h.pos = Park.pos_of(h.cell)
			h.target = h.pos
			continue
		_decide(h)


func _go(h: Helper, dt: float) -> bool:
	var d := Vector2(h.target.x - h.pos.x, h.target.z - h.pos.z)
	var l := d.length()
	var s := 2.3 * dt
	if l <= s:
		h.pos = h.target
		return true
	d /= l
	h.pos += Vector3(d.x, 0, d.y) * s
	h.yaw = lerp_angle(h.yaw, atan2(d.x, d.y), minf(1.0, dt * 9.0))
	return false


func _taken(h: Helper, c: Vector2i) -> bool:
	for o in list:
		if o != h and o.type == h.type and o.goal == c:
			return true
	return false


func _decide(h: Helper) -> void:
	match h.type:
		"cleaner":
			if park.litter.has(h.cell):
				h.work = 0.9 * park.litter[h.cell].size()
				h.goal = h.cell
				return
			var best := Vector2i(-1, -1)
			var bd := 9999
			for c: Vector2i in park.litter:
				var d := absi(c.x - h.cell.x) + absi(c.y - h.cell.y)
				if d < bd and not _taken(h, c):
					bd = d
					best = c
			h.goal = best
		"mechanic":
			var want: Ride = null
			var bs := 0.3
			for b in park.buildings:
				if b is Ride and not _taken(h, b.gate()):
					var r := b as Ride
					var s := r.wear + (5.0 if r.state == Ride.BROKEN else 0.0)
					if s > bs:
						bs = s
						want = r
			h.ride = want
			h.goal = want.gate() if want else Vector2i(-1, -1)
			if want and h.cell == h.goal:
				h.work = 5.0 if want.state == Ride.BROKEN else 3.0
				h.yaw = want.rotation.y + PI
				return
		"mascot":
			var q: Ride = null
			var bq := 2
			for b in park.buildings:
				if b is Ride and (b as Ride).queue.size() > bq and not _taken(h, b.gate()):
					bq = (b as Ride).queue.size()
					q = b as Ride
			h.ride = q
			h.goal = q.gate() if q else Vector2i(-1, -1)
			if (q and h.cell == h.goal) or (q == null and randf() < 0.06):
				h.work = randf_range(6, 11)
				if q:
					h.yaw = q.rotation.y + PI
				return
	if h.goal.x >= 0:
		var n := park.step_toward(h.cell, h.goal)
		if n != h.cell:
			_to(h, n)
			return
	# spazieren
	var opts: Array[Vector2i] = []
	for d in Park.DIRS:
		if park.is_path(h.cell + d) and h.cell + d != h.prev:
			opts.push_back(h.cell + d)
	if not opts.is_empty():
		_to(h, opts.pick_random())
	elif park.is_path(h.prev):
		_to(h, h.prev)


func _to(h: Helper, c: Vector2i) -> void:
	h.prev = h.cell
	h.cell = c
	h.target = Park.pos_of(c) + Vector3((h.phase - 0.5) * 0.9, 0, 0.3)


func _done(h: Helper) -> void:
	match h.type:
		"cleaner":
			park.clean(h.cell)
			Sfx.at("sweep", h.pos, 0.4)
		"mechanic":
			if h.ride and is_instance_valid(h.ride):
				h.ride.repair()
	h.goal = Vector2i(-1, -1)
	h.ride = null


func draw() -> void:
	var n := {"cleaner": 0, "mechanic": 0, "mascot": 0}
	for h in list:
		var i: int = n[h.type]
		n[h.type] += 1
		var s := 1.45 if h.type == "mascot" else 1.1
		var mm: MultiMesh = _mm[h.type]
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, h.yaw).scaled(Vector3.ONE * s), h.pos))
		mm.set_instance_color(i, Color.WHITE)
		mm.set_instance_custom_data(i, Color(h.phase, h.pose, 0.15, {"cleaner": 0.35, "mechanic": 0.62, "mascot": 0.05}[h.type]))


func to_dict() -> Dictionary:
	return {"cleaner": count("cleaner"), "mechanic": count("mechanic"), "mascot": count("mascot")}


func from_dict(d: Dictionary) -> void:
	for t: String in TYPES:
		for i in int(d.get(t, 0)):
			hire(t, true)
