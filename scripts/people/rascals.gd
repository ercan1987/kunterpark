class_name Rascals
extends Node3D
## Frechdachse: kleine Dachse, die Snacks mopsen, Müllmonster auskippen und an Bahnen schrauben.
## Wachis (Staff) laufen ihnen nach, Kameras (Cams) verraten sie, und man kann sie selbst antippen.

class Rascal:
	var pos := Vector3.ZERO
	var yaw := 0.0
	var cell := Vector2i.ZERO
	var target := Vector3.ZERO
	var state := 0
	var deed := ""                  ## snack, bin oder bolt
	var guest: Guest
	var thing: Building
	var goal := Vector2i(-1000, -1)
	var t := 0.0
	var wait := 0.0                 ## bis zum nächsten Streich
	var nerve := 100.0              ## so lange traut er sich noch
	var loot := 0
	var seen := 0.0                 ## so lange weiß die Wache noch, wo er ist
	var pose := 26
	var phase := randf()
	var icon := ""
	var icon_t := 0.0
	var mood := Mood.new()
	var ring: Sprite3D
	var fade := 1.0
	var gone := false

	func loose() -> bool:
		return state in [PROWL, DEED, RUN, OUT]

	func show(i: String, secs := 2.0) -> void:
		mood.show(i, secs)
		icon = i
		icon_t = secs


enum { PROWL, DEED, RUN, OUT, CAUGHT }

const MOST := 7
const SHY := 6.5                   ## so nah an einer Wache trauen sie sich nichts

var park: Park
var list: Array[Rascal] = []
var _mm: MultiMesh
var _next := 45.0
var _news := 0.0
var _met := false


func _init(p: Park) -> void:
	park = p


func _ready() -> void:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/crowd.gdshader")
	m.set_shader_parameter("shirt", Color("8f8a99"))
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.use_custom_data = true
	_mm.mesh = Catalog.mesh("rascal")
	_mm.instance_count = MOST
	_mm.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _mm
	mi.material_override = m
	mi.custom_aabb = AABB(Vector3(-260, -10, -330), Vector3(520, 90, 560))
	add_child(mi)


# --- Wann kommen sie? ------------------------------------------------------------------------------------

func due() -> bool:
	if Game.mode == "tour":
		return Tour.now.has("gang") and park.director.running
	if Game.mode == "visit" or park.director.hold or not park.director.running:
		return false
	var day: int = {"easy": 5, "normal": 3, "hard": 2}[Game.difficulty]
	return Game.guests >= 25 and (Game.free_mode() or park.director.day_no >= day and Game.stars >= 3)


## So viele sind höchstens gleichzeitig da. Große, volle Parks locken mehr an.
func most() -> int:
	if Game.mode == "tour":
		return int(Tour.now.get("gang", 0))
	return clampi(1 + int(Game.guests / (55.0 * park.roomy())) + int((park.director.level() - 1.0) * 0.8), 1, MOST)


func gap() -> float:
	if Game.mode == "tour":
		return randf_range(8.0, 16.0)
	var f: float = {"easy": 1.7, "normal": 1.0, "hard": 0.75}[Game.difficulty]
	return randf_range(26.0, 52.0) * f * (2.2 if Game.free_mode() else 1.0) / minf(2.2, park.director.level()) / park.rank.factor("gang")


func arrive() -> Rascal:
	var r := Rascal.new()
	r.cell = Park.GATE_CELLS[randi() % 2]
	r.pos = Park.pos_of(r.cell) + Vector3(0, 0, 3.0)
	r.target = Park.pos_of(r.cell)
	r.nerve = randf_range(85.0, 140.0)
	r.wait = randf_range(5.0, 11.0)
	r.ring = Sprite3D.new()
	r.ring.texture = Trouble._disc(true)
	r.ring.pixel_size = 0.0125
	r.ring.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	r.ring.no_depth_test = true
	r.ring.render_priority = 5
	r.ring.shaded = false
	r.ring.visible = false
	add_child(r.ring)
	list.push_back(r)
	return r


# --- Ablauf ------------------------------------------------------------------------------------------------

func tick(dt: float) -> void:
	_news -= dt
	if due():
		_next -= dt
		if _next <= 0.0:
			_next = gap()
			if list.size() < most():
				arrive()
	for i in range(list.size() - 1, -1, -1):
		_live(list[i], dt)
		if list[i].fade <= 0.0:
			list[i].ring.queue_free()
			list[i].gone = true
			list.remove_at(i)


func _live(r: Rascal, dt: float) -> void:
	r.mood.tick(dt)
	r.icon_t = maxf(0.0, r.icon_t - dt)
	r.seen = maxf(0.0, r.seen - dt)
	r.wait -= dt
	r.nerve -= dt
	r.t += dt
	var p := park.crowd.player
	if p and r.loose() and not p.hidden and p.pos.distance_to(r.pos) < 1.25 and p.state in [Guest.FREE, Guest.EMOTE]:
		p.feel(8.0, "star")
		caught(r, null)
		return
	match r.state:
		PROWL:
			_prowl(r, dt)
		DEED:
			r.pose = 13 if r.deed == "bin" else 5
			if fmod(r.t, 0.7) < dt:
				Sfx.at("bin" if r.deed == "bin" else "clank", r.pos, 0.5)
				Fx.burst(park, r.pos + Vector3(sin(r.yaw) * 0.6, 0.6, cos(r.yaw) * 0.6), "dust" if r.deed == "bin" else "sparks", 0.4)
			if _scared(r):
				_flee(r)
			elif r.t > (3.2 if r.deed == "bin" else 5.0):
				_did(r)
		RUN:
			r.pose = 1
			if _step(r, 3.7, dt):
				if r.t > 4.5:
					r.state = PROWL
				_walk(r, _away(r))
		OUT:
			r.pose = 1 if r.seen > 0.0 else 26
			if _step(r, 3.4 if r.seen > 0.0 else 2.4, dt):
				if r.cell in Park.GATE_CELLS:
					_gone(r)
				else:
					_walk(r, park.step_toward(r.cell, Park.GATE_CELLS[0]))
		CAUGHT:
			r.pose = 15 if r.t < 2.6 else 1
			if r.t < 2.6 or not _step(r, 1.9, dt):
				return
			if r.cell in Park.GATE_CELLS:
				_gone(r)
			else:
				_walk(r, park.step_toward(r.cell, Park.GATE_CELLS[0]))


## Durchs Tor hinaus und weg.
func _gone(r: Rascal) -> void:
	if r.fade >= 1.0 and r.state == OUT and r.loot > 0:
		park.director.note("extra", "away")
	r.fade = 0.0


func _step(r: Rascal, v: float, dt: float) -> bool:
	var d := Vector3(r.target.x - r.pos.x, 0, r.target.z - r.pos.z)
	var l := d.length()
	if l <= v * dt or l < 0.02:
		r.pos = r.target
		return true
	r.pos += d / l * v * dt
	r.yaw = lerp_angle(r.yaw, atan2(d.x, d.z), minf(1.0, dt * 9.0))
	return false


func _walk(r: Rascal, c: Vector2i) -> void:
	if not park.is_path(r.cell):           # der Weg unter ihm wurde abgerissen
		r.fade = 0.0
		return
	r.cell = c
	r.target = Park.pos_of(c) + Vector3((r.phase - 0.5) * 1.1, 0, (fposmod(r.phase * 7.0, 1.0) - 0.5) * 1.1)


func _scared(r: Rascal) -> bool:
	for h in park.staff.list:
		if h.type == "watch" and h.stage == "" and h.pos.distance_to(r.pos) < SHY:
			return true
	return false


func _flee(r: Rascal) -> void:
	r.state = RUN
	r.t = 0.0
	r.guest = null
	r.thing = null
	r.goal = Vector2i(-1000, -1)
	r.wait = randf_range(6.0, 12.0)
	r.nerve -= 12.0


## Kachel, die ihn von der nächsten Wache wegbringt.
func _away(r: Rascal) -> Vector2i:
	var foe := Vector3.INF
	for h in park.staff.list:
		if h.type == "watch" and h.pos.distance_to(r.pos) < foe.distance_to(r.pos):
			foe = h.pos
	var best := r.cell
	var bs := -INF
	for d in Park.DIRS:
		var c := r.cell + d
		if park.is_path(c):
			var s := randf() * 1.5 + (Park.pos_of(c).distance_to(foe) if foe != Vector3.INF else 0.0)
			if s > bs:
				bs = s
				best = c
	return best


# --- Streiche ----------------------------------------------------------------------------------------------

func _prowl(r: Rascal, dt: float) -> void:
	r.pose = 26
	if _scared(r) and r.wait < 4.0:
		_flee(r)
		return
	# Gast gleich erreicht: zugreifen
	if r.guest:
		if not is_instance_valid(r.guest) or not r.guest in park.crowd.list or not _tasty(r.guest):
			r.guest = null
			r.goal = Vector2i(-1000, -1)
		elif r.guest.pos.distance_to(r.pos) < 1.3:
			_snatch(r)
			return
	if not _step(r, 2.9 if r.guest else 2.1, dt):
		return
	if r.nerve <= 0.0 or r.loot >= 3:
		r.state = OUT
		return
	if r.guest:
		r.goal = r.guest.cell
	if r.goal.x < -900 and r.wait <= 0.0:
		_plan(r)
	if r.thing and is_instance_valid(r.thing) and r.cell == r.goal:
		r.state = DEED
		r.t = 0.0
		r.yaw = atan2(r.thing.position.x - r.pos.x, r.thing.position.z - r.pos.z)
		return
	if r.goal.x > -900:
		var n := park.step_toward(r.cell, r.goal)
		if n != r.cell:
			_walk(r, n)
			return
		if r.thing:
			r.goal = Vector2i(-1000, -1)
			r.thing = null
	var opts: Array[Vector2i] = []
	for d in Park.DIRS:
		if park.is_path(r.cell + d) and Park.pos_of(r.cell + d).distance_to(r.pos) > 0.5:
			opts.push_back(r.cell + d)
	_walk(r, opts.pick_random() if not opts.is_empty() else r.cell)


static func _tasty(g: Guest) -> bool:
	return not g.is_player and not g.hidden and g.state in [Guest.WALK, Guest.QUEUE, Guest.SPOT, Guest.CHEER] and (g.held in Crowd.FOOD or g.plush)


func _plan(r: Rascal) -> void:
	r.wait = 5.0
	r.deed = ["snack", "snack", "snack", "bin", "bin", "bolt"].pick_random()
	r.thing = null
	r.guest = null
	match r.deed:
		"snack":
			var bd := 24.0
			for g in park.crowd.list:
				if _tasty(g) and g.pos.distance_to(r.pos) < bd:
					bd = g.pos.distance_to(r.pos)
					r.guest = g
			if r.guest:
				r.goal = r.guest.cell
		"bin":
			var near: Array = park.bins.keys().filter(func(b: Building) -> bool: return b.position.distance_to(r.pos) < 26.0 and park.bins[b] >= 2)
			if not near.is_empty():
				r.thing = near.pick_random()
				r.goal = park.path_beside(r.thing, r.cell)
		"bolt":
			var near := park.buildings.filter(func(b: Building) -> bool: return b is Ride and b.is_open() and (b as Ride).state != Ride.BROKEN and b.position.distance_to(r.pos) < 30.0)
			if not near.is_empty():
				r.thing = near.pick_random()
				r.goal = r.thing.gate()
	if r.goal.x < -900:
		r.thing = null


## Haps, weg ist das Eis!
func _snatch(r: Rascal) -> void:
	var g := r.guest
	var what: String = g.held if g.held in Crowd.FOOD else "plush"
	if what == "plush":
		g.plush = false
	else:
		g.held = ""
		g.bites = 0
		g.bite_t = 0.0
	park.crowd.toss(what, g.pos + Vector3.UP * 0.7, r.pos + Vector3.UP * 1.0, 0.35, 0.5)
	g.feel(-14.0, "cry")
	g.miss("thief", 2.5)
	for o in park.crowd.list:              # wer das sieht, erschrickt
		if o != g and o.state == Guest.WALK and o.pos.distance_to(g.pos) < 6.0:
			o.feel(-3.0, "sad" if randf() < 0.4 else "")
	Sfx.at("cry", g.pos, 0.7)
	Sfx.at("giggle", r.pos, 0.6)
	r.loot += 1
	r.show("star", 1.6)
	_tell("stolen", "Ein Frechdachs klaut den Besuchern Essen und Kuscheltiere!", r)
	_flee(r)


func _did(r: Rascal) -> void:
	var b := r.thing
	if is_instance_valid(b):
		if r.deed == "bin" and park.bins.has(b):
			for i in mini(5, 2 + int(park.bins[b]) / 3):
				var c: Vector2i = r.cell + ([Vector2i.ZERO] + Park.DIRS).pick_random()
				park.add_litter(c, Park.pos_of(c) + Vector3(randf_range(-0.7, 0.7), 0.012, randf_range(-0.7, 0.7)), ["cup", "paper", "peel"].pick_random())
			park.empty_bin(b)
			Fx.burst(park, b.position + Vector3.UP, "dust", 1.0)
			_tell("spilt", "Ein Frechdachs kippt die Müllmonster um!", r)
		elif r.deed == "bolt" and b is Ride:
			(b as Ride).wear = minf(1.0, (b as Ride).wear + 0.35)
			b.mark("wrench")
			_tell("loose", Loc.f("Ein Frechdachs dreht an den Schrauben von %s!", b.title()), r)
		r.loot += 1
		Sfx.at("giggle", r.pos, 0.7)
	_flee(r)


## Fürs Parkbuch zählen. Beim ersten Mal und danach selten sagt Theo etwas.
func _tell(key: String, text: String, at: Variant = null) -> void:
	park.director.note("extra", key)
	if _news > 0.0:
		return
	if park.staff.count("watch") > 0:
		if Game.fresh("dachs_" + key):
			_news = 60.0
			Game.news(text, "warn", at)
	elif Game.tell("dachs_" + key, text + (" Stell einen Wachi ein, oder tippe den Dachs selbst an." if Game.is_unlocked("watch") else " Tippe ihn schnell an!"), at):
		_news = 60.0


## Der frechste Dachs, der gerade unterwegs ist, am besten in der Nähe.
func busiest(near: Variant) -> Variant:
	var best: Variant = near
	var bd := INF
	for r in list:
		if r.loose():
			var d: float = r.pos.distance_to(near) if near is Vector3 else -float(r.loot)
			if d < bd:
				bd = d
				best = r
	return best


# --- Erwischt! -----------------------------------------------------------------------------------------------

## Welchen Frechdachs sieht dieser Wachi? Auch die, die eine Kamera gerade zeigt.
func spotted_by(h: Staff.Helper) -> Rascal:
	var best: Rascal = null
	var bd := INF
	for r in list:
		if not r.loose() or not park.staff._mine(h, r.cell):
			continue
		var d := h.pos.distance_to(r.pos)
		if d > park.staff.sight(h) and r.seen <= 0.0:
			continue
		if d < bd and not park.staff.list.any(func(o: Staff.Helper) -> bool: return o != h and o.prey == r):
			bd = d
			best = r
	if best:
		best.seen = maxf(best.seen, 3.0)
	return best


## h ist der Wachi, der ihn gefangen hat. Ohne h war man es selbst.
func caught(r: Rascal, h: Staff.Helper) -> void:
	if not r.loose():
		return
	r.state = CAUGHT
	r.t = 0.0
	r.cell = Park.cell_of(r.pos)
	if not park.is_path(r.cell):
		r.cell = h.cell if h else Park.GATE_CELLS[0]
	r.target = r.pos
	r.show("sad", 3.0)
	park.director.note("extra", "caught")
	Game.count_stat("rascals")
	Fx.burst(park, r.pos + Vector3.UP * 0.8, "stars", 0.7)
	Sfx.at("yay", r.pos, 0.6)
	# Beute zurück: Alle in der Nähe freuen sich
	for g in park.crowd.list:
		if g.pos.distance_to(r.pos) < 7.0 and g.state == Guest.WALK:
			g.feel(5.0 + 2.0 * r.loot, "clap" if "clap" in Crowd.ICONS else "smile")
	r.loot = 0
	if h == null:
		Sfx.own("whistle", r.pos, 0.8)
		var pay := int(snappedf(30.0 * park.director.level(), 5.0))
		Game.earn(pay, "prize")
		Game.toast.emit(Loc.f("Frechdachs erwischt! +%d Münzen", pay), "medal")


## Tippt der Finger auf einen Frechdachs?
func tap(cam: Camera3D, screen: Vector2) -> bool:
	var best: Rascal = null
	var bd := 46.0 if Game.touch else 34.0
	for r in list:
		var p := r.pos + Vector3.UP * 0.6
		if not r.loose() or cam.is_position_behind(p):
			continue
		var d := cam.unproject_position(p).distance_to(screen)
		if d < bd:
			bd = d
			best = r
	if best == null:
		return false
	caught(best, null)
	return true


# --- Zeichnen ------------------------------------------------------------------------------------------------

func draw() -> void:
	var n := 0
	var cam := get_viewport().get_camera_3d()
	for r in list:
		if n >= MOST:
			break
		_mm.set_instance_transform(n, Transform3D(Basis(Vector3.UP, r.yaw).scaled(Vector3.ONE * 0.98), r.pos))
		_mm.set_instance_color(n, Color.WHITE)
		_mm.set_instance_custom_data(n, Color(r.phase + (0.0 if r.state == CAUGHT else 2.0), r.pose, 0.6, 0.62))
		n += 1
		r.ring.visible = r.seen > 0.0 and r.loose()
		r.ring.position = r.pos + Vector3.UP * 0.62
		if cam:                            # aus der Nähe klein, von weit oben gut zu sehen
			r.ring.pixel_size = clampf(cam.global_position.distance_to(r.pos) * 0.00042, 0.0045, 0.026)
		r.ring.scale = Vector3.ONE * (1.0 + 0.12 * sin(Game.gtime * 7.0))
	_mm.visible_instance_count = n
