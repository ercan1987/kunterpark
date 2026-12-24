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
	var goal := Vector2i(-1000, -1)
	var ride: Ride
	var work := 0.0
	var total := 1.0
	var job: Building               ## Bude, Klo oder Müllmonster
	var way: Array[Vector3] = []    ## Arbeitsplätze auf dem Grundstück, dann zurück
	var hits := 0.0
	var back := false
	var pose := 1
	var phase := randf()

const TYPES := ["cleaner", "mechanic", "mascot"]
const SHIRT := {"cleaner": Color("3fc9a6"), "mechanic": Color("ff9838"), "mascot": Color("f2b35e")}

var park: Park
var list: Array[Helper] = []
var _mm := {}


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
		mi.custom_aabb = AABB(Vector3(-200, -10, -220), Vector3(400, 80, 400))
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
		Game.pay(Catalog.item(type).cost, "wages")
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
			_kit(list[i], false)
			if list[i].job and is_instance_valid(list[i].job):
				list[i].job.fix = 0.0
			list.remove_at(i)
			break
	_resize()


func _resize() -> void:
	for t: String in TYPES:
		_mm[t].instance_count = count(t)
	park.changed.emit()


func tick(dt: float) -> void:
	for h in list:
		if h.type == "mechanic" and (h.job != null or not h.way.is_empty()):
			_mend(h, dt)
			continue
		if h.work > 0.0:
			h.work -= dt * park.director.fx("team") * (1.5 if h.type == "cleaner" and park.research.has("broom") else 1.6 if h.type == "mechanic" and park.research.has("tool") else 1.0)
			if h.type == "cleaner":
				_scrub(h, dt)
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
	h.pos.y = 0.0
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
				h.work = 0.7 * park.litter[h.cell].size() + 0.7
				h.total = h.work
				h.goal = h.cell
				h.job = null
				var l0: Dictionary = park.litter[h.cell][0]
				h.yaw = atan2(l0.p.x - h.pos.x, l0.p.z - h.pos.z)
				return
			if h.job and is_instance_valid(h.job) and h.cell == h.goal:
				h.work = 4.5 if h.job is Shop else 1.6
				h.total = h.work
				h.yaw = atan2(h.job.position.x - h.pos.x, h.job.position.z - h.pos.z)
				return
			var best := Vector2i(-1000, -1)
			var bd := 9999
			h.job = null
			for c: Vector2i in park.litter:
				var d := absi(c.x - h.cell.x) + absi(c.y - h.cell.y)
				if d < bd and not _taken(h, c):
					bd = d
					best = c
			# verdreckte Klos zuerst, volle Müllmonster nebenbei
			for b in park.buildings:
				if b.id == "toilet" and (b as Shop).dirt >= Shop.DIRTY * 0.7:
					var g := b.gate()
					var d := absi(g.x - h.cell.x) + absi(g.y - h.cell.y) - (30 if not b.is_open() else 4)
					if d < bd and not _taken(h, g):
						bd = d
						best = g
						h.job = b
			for b: Building in park.bins:
				if park.bins[b] >= 6:
					var g := park.path_beside(b, h.cell)
					var d := absi(g.x - h.cell.x) + absi(g.y - h.cell.y) - (8 if park.bins[b] >= park.bin_max() else 0)
					if g.x > -900 and d < bd and not _taken(h, g):
						bd = d
						best = g
						h.job = b
			h.goal = best
		"mechanic":
			var want: Building = null
			var bs := 0.42
			for b in park.buildings:
				if (b is Ride or b is Shop) and not _taken(h, b.gate()):
					var s := -1.0
					if b is Ride:
						s = (b as Ride).wear + (5.0 if (b as Ride).state == Ride.BROKEN else 0.0)
					else:
						s = (b as Shop).wear * 0.9 + (4.0 if (b as Shop).broken else 0.0)
					if s > bs:
						bs = s
						want = b
			h.goal = want.gate() if want else Vector2i(-1000, -1)
			if want and h.cell == h.goal:
				_start_mend(h, want)
				return
		"mascot":
			var q: Ride = null
			var bq := 2
			for b in park.buildings:
				if b is Ride and (b as Ride).queue.size() > bq and not _taken(h, b.gate()):
					bq = (b as Ride).queue.size()
					q = b as Ride
			h.ride = q
			h.goal = q.gate() if q else Vector2i(-1000, -1)
			if (q and h.cell == h.goal) or (q == null and randf() < 0.06):
				h.work = randf_range(6, 11)
				if q:
					h.yaw = q.rotation.y + PI
				return
	if h.goal.x > -900:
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
	if h.type == "cleaner":
		if h.job and is_instance_valid(h.job):
			if h.job is Shop:
				(h.job as Shop).repair()
			else:
				park.empty_bin(h.job)
				Sfx.at("bin", h.pos, 0.5)
				Fx.burst(park, h.job.position + Vector3.UP * 1.2, "stars", 0.5)
		else:
			park.clean(h.cell)
			Sfx.at("sweep", h.pos, 0.4)
	h.job = null
	h.goal = Vector2i(-1000, -1)
	h.ride = null


## Putzi schrubbt: Schaum, Besengeräusch, und das Schild am Klo zählt hoch.
func _scrub(h: Helper, dt: float) -> void:
	h.hits -= dt
	if h.hits <= 0.0:
		h.hits = 0.55
		Sfx.at("sweep", h.pos, 0.35)
		var front := h.pos + Vector3(sin(h.yaw) * 0.5, 0.15, cos(h.yaw) * 0.5)
		if h.job == null or h.job is Shop:
			Fx.burst(park, front, "foam", 0.5)
	if h.job is Shop:
		h.job.fix = clampf(1.0 - h.work / h.total, 0.02, 1.0)


# --- Reparieren: Schraubi läuft ans Gerät, hämmert an drei Stellen, und die Funken fliegen ---

func _start_mend(h: Helper, b: Building) -> void:
	h.job = b
	h.hits = 0.0
	h.back = false
	var w: float = b.def.w
	var d: float = b.def.d
	var broken := b.shut_reason() == "broken"
	var spots: Array[Vector3] = []
	if w > 1.0:
		spots = [Vector3(-w + 0.75, 0, d - 2.2), Vector3(w - 0.75, 0, d - 2.2), Vector3(0.9, 0, d - 1.7)]
		if not broken:
			# nur nachschauen, die Bahn läuft weiter
			spots = [Vector3(-w + 0.6, 0, d - 0.4)]
	else:
		spots = [Vector3(0.75, 0, 1.25)]
	h.way.clear()
	for s in spots:
		h.way.push_back(b.global_transform * s)
	h.total = float(spots.size()) * (2.6 if broken else 2.4)
	h.work = h.total
	h.goal = h.cell


func _mend(h: Helper, dt: float) -> void:
	var b := h.job
	if b == null or not is_instance_valid(b):
		# zurück auf den Weg
		h.job = null
		_kit(h, false)
		h.pose = 1
		h.target = Park.pos_of(h.cell)
		if _go(h, dt):
			h.way.clear()
			h.back = false
			h.work = 0.0
			h.goal = Vector2i(-1000, -1)
		return
	if not h.back:
		h.target = h.way[0]
		h.pose = 1
		if _go(h, dt):
			h.back = true
			h.hits = 0.2
			_kit(h, true)
		return
	# an der Arbeit
	var each := 2.6 if h.total > 7.0 or b is Shop else 2.4
	h.pose = 5
	var c := b.global_position
	h.yaw = lerp_angle(h.yaw, atan2(c.x - h.pos.x, c.z - h.pos.z), minf(1.0, dt * 8.0))
	h.work -= dt
	h.hits -= dt
	if h.hits <= 0.0:
		h.hits = 0.5
		Sfx.at("hammer", h.pos, 0.7)
		Fx.burst(park, h.pos + Vector3(sin(h.yaw) * 0.6, 0.7, cos(h.yaw) * 0.6), "sparks")
	b.fix = clampf(1.0 - h.work / h.total, 0.02, 1.0)
	if h.work <= float(h.way.size() - 1) * each:
		h.way.pop_front()
		h.back = false
		_kit(h, false)
		if h.way.is_empty():
			b.fix = 0.0
			if b is Ride:
				(b as Ride).repair()
			else:
				(b as Shop).repair()
			h.job = null
			h.way.push_back(h.pos)      # damit er noch zurückläuft


var _kits := {}

func _kit(h: Helper, on: bool) -> void:
	if on and not _kits.has(h):
		_kits[h] = park.world.prop("work_kit", Vector3.ZERO)
	if _kits.has(h):
		var k: Node3D = _kits[h]
		k.visible = on
		k.position = h.pos + Vector3(cos(h.yaw), 0, -sin(h.yaw)) * 0.75
		k.position.y = 0.05
		k.rotation.y = h.yaw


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
