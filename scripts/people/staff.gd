class_name Staff
extends Node3D
## Das Team: Putzi (Müll), Schraubi (Reparaturen), Flausch (Stimmung), Wachi (Frechdachse) und Winki (Schranke vor dem Tor).
## Arbeit dauert ihre Zeit. Mit einem Feld oder einer Route (turf) kümmert sich jemand nur um diesen Teil, sieht dort aber alles.
## Jeder hat einen Namen, drei Werte von 1 bis 5 und Energie. Müde Helfer gehen ins Pausenhaus.

class Helper:
	var id := 0
	var type := ""
	var name := ""
	var speed := 2                  ## wie schnell er läuft
	var skill := 2                  ## wie gut er arbeitet
	var stamina := 2                ## wie lange er durchhält
	var energy := 100.0
	var jobs := 0                   ## schon erledigt
	var stage := ""                 ## "", go, rest, school, nap
	var learn := ""                 ## lernt gerade: speed, skill oder stamina
	var t := 0.0
	var home: CrewHouse
	var place := -1
	var icon := ""
	var icon_t := 0.0
	var mood := Mood.new()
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
	var site := false               ## hilft auf einer Baustelle mit
	var way: Array[Vector3] = []    ## Arbeitsplätze auf dem Grundstück, dann zurück
	var hits := 0.0
	var back := false
	var each := 2.6                 ## so lange dauert eine Stelle beim Reparieren
	var zone := Rect2i()            ## eigenes Feld, leer = ganzer Park
	var route: Array[Vector2i] = [] ## Stationen, die er der Reihe nach abläuft
	var turf := {}                  ## alle Wegkacheln, um die er sich kümmert; leer = überall
	var beat := Vector2i(-1000, -1) ## dorthin läuft er, wenn gerade nichts zu tun ist
	var leg := 0
	var prey: Rascals.Rascal = null
	var pose := 1
	var hidden := false
	var phase := randf()

	func pace() -> float:
		return 2.1 * (0.8 + 0.1 * speed) * (0.7 if energy < 20.0 else 1.0)

	func power() -> float:
		return (0.7 + 0.15 * skill) * (0.6 if energy < 20.0 else 1.0) * EASE[Game.difficulty]

	func sum() -> int:
		return speed + skill + stamina

	func wage() -> int:
		return int(round(float(Catalog.item(type).wage) * (0.58 + 0.07 * sum())))

	func show(i: String, secs := 2.5) -> void:
		mood.show(i, secs)
		icon = i
		icon_t = secs


const TYPES := ["cleaner", "mechanic", "mascot", "watch", "guard"]
const SHIRT := {"cleaner": Color("3fc9a6"), "mechanic": Color("ff9838"), "mascot": Color("f2b35e"), "guard": Color("4a86e8"), "watch": Color("7a63c9")}
const NAMES := {
	"cleaner": ["Fegi", "Wischa", "Blitz", "Schrubbel", "Susi Sauber", "Glanzi", "Bürste", "Seifi", "Lappo", "Polli", "Schaumi", "Rubbel"],
	"mechanic": ["Mutter Müller", "Zange", "Hämmerlein", "Klopf", "Ölaf", "Bolzi", "Nagelbert", "Feile", "Muffe", "Werkel", "Drehmoment-Dora", "Schweißi"],
	"mascot": ["Knuffel", "Wuschel", "Hopsi", "Bärbel", "Kicher", "Tapsi", "Puschel", "Zausel", "Brummi", "Schnuff"],
	"watch": ["Adlerauge", "Aufpasser Olli", "Nachtlicht-Nele", "Pfiffi", "Wachsam-Willi", "Lupe", "Schnapp-Schorsch", "Kommissar Keks", "Taschenlampen-Tina", "Spürnase", "Blinzel", "Trudi Pfeif"],
	"guard": ["Winfried", "Stoppi", "Halt-Hanna", "Parker", "Kelle", "Schranki", "Vorfahrt-Vera", "Lotse Lars"],
}
const STAT := {"speed": ["Tempo", "speed"], "skill": ["Können", "wrench"], "stamina": ["Ausdauer", "muscle"]}
const EASE := {"easy": 1.4, "normal": 1.0, "hard": 0.9}
const SCHOOL := 45.0               ## so lange dauert ein Kurs
const MOST := 5
## Wie lange Arbeit dauert, in Sekunden bei zwei Sternen Können.
const SWEEP := {"cup": 2.0, "paper": 1.8, "peel": 2.1, "sick": 5.0, "pee": 4.0}
const SCRUB := 13.0                ## ein schmutziges Klo
const BIN := 5.0                   ## ein Müllmonster leeren
const CHECK := 7.0                 ## eine Bahn nachsehen, bevor sie kaputtgeht
const MEND := 8.0                  ## je Stelle an einer kaputten Bahn, davon gibt es drei
const SHOP := 14.0                 ## eine kaputte Bude
const SIGHT := 10                  ## so viele Felder weit sieht jemand ohne eigenen Bereich
const POSTS := 8                   ## so viele Stationen hat eine Route höchstens
const TINT := [Color("ff7aa8"), Color("4fb8f0"), Color("ffb02e"), Color("6cc95f"), Color("a987f5"), Color("ff8f4d"), Color("3fc9b4"), Color("e76fd0")]

var park: Park
var list: Array[Helper] = []
var picks := {}                    ## Bewerber je Beruf, bleiben einen Tag gleich
var _next := 1
var _mm := {}
var _moan := 60.0
var _stale := true                 ## Wege haben sich geändert: Bereiche neu ausrechnen
var _gap_t := 40.0


func _ready() -> void:
	park.changed.connect(func() -> void: _stale = true)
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
		mi.custom_aabb = AABB(Vector3(-260, -10, -330), Vector3(520, 90, 560))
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
		s += h.wage()
	return s


# --- Einstellen und ausbilden --------------------------------------------------------------------

static func _roll(type: String, good: int) -> Dictionary:
	var v := {"speed": 1, "skill": 1, "stamina": 1}
	for i in good:
		var k: String = v.keys().pick_random()
		if v[k] < 4:
			v[k] += 1
	return {"type": type, "name": (NAMES[type] as Array).pick_random(), "speed": v.speed, "skill": v.skill, "stamina": v.stamina, "phase": randf()}


## Drei Bewerber: ein Anfänger, ein Guter, ein Könner. Der kostet auch mehr.
func applicants(type: String) -> Array:
	if not picks.has(type):
		var o := []
		var used := list.map(func(h: Helper) -> String: return h.name)
		for good: int in [2, 4, 7]:
			var a := _roll(type, good)
			for i in 12:
				if not a.name in used:
					break
				a.name = (NAMES[type] as Array).pick_random()
			used.push_back(a.name)
			o.push_back(a)
		picks[type] = o
	return picks[type]


static func fee(a: Dictionary) -> int:
	return int(snappedf(float(Catalog.item(a.type).cost) * (0.4 + 0.16 * (int(a.speed) + int(a.skill) + int(a.stamina))), 10))


func hire(type: String, free := false, who := {}) -> Helper:
	if not free:
		Game.pay(fee(who) if not who.is_empty() else int(Catalog.item(type).cost), "wages")
	if who.is_empty():
		who = _roll(type, 3)
		for i in 12:
			if not list.any(func(o: Helper) -> bool: return o.name == who.name):
				break
			who.name = (NAMES[type] as Array).pick_random()
	var h := Helper.new()
	h.id = _next
	_next += 1
	h.type = type
	h.name = str(who.name)
	h.speed = clampi(int(who.speed), 1, MOST)
	h.skill = clampi(int(who.skill), 1, MOST)
	h.stamina = clampi(int(who.stamina), 1, MOST)
	h.energy = randf_range(75.0, 100.0)
	h.cell = Park.GATE_CELLS[randi() % 2]
	h.prev = h.cell
	h.pos = Park.pos_of(h.cell)
	h.target = h.pos
	list.push_back(h)
	picks.erase(type)
	_resize()
	return h


## Einen Bestimmten verabschieden.
func dismiss(h: Helper) -> void:
	_kit(h, false)
	_kits.erase(h)
	if h.job and is_instance_valid(h.job):
		h.job.fix = 0.0
	_leave_home(h)
	list.erase(h)
	_resize()


func fire(type: String) -> void:
	for i in range(list.size() - 1, -1, -1):
		if list[i].type == type:
			dismiss(list[i])
			return


func school_cost(h: Helper, what: String) -> int:
	return int(h.get(what)) * 250 + 150


func train(h: Helper, what: String) -> String:
	if int(h.get(what)) >= MOST:
		return Loc.f("%s ist darin schon Meister!", h.name)
	if h.learn != "":
		return Loc.f("%s lernt gerade schon.", h.name)
	if park.count("crew") == 0:
		return "Dafür brauchst du ein Pausenhaus. Dort ist auch die Schule."
	if not Game.can_pay(school_cost(h, what)):
		return "Dafür reicht das Geld noch nicht!"
	Game.pay(school_cost(h, what), "wages")
	h.learn = what
	h.show("idea")
	return ""


func _resize() -> void:
	for t: String in TYPES:
		_mm[t].instance_count = count(t)
	park.changed.emit()


# --- Ablauf ----------------------------------------------------------------------------------------

func tick(dt: float) -> void:
	_moan -= dt
	if _stale:
		_stale = false
		for h in list:
			_survey(h)
	_gap_t -= dt
	if _gap_t <= 0.0:
		_gap_t = 45.0
		_gaps()
	for h in list:
		h.mood.tick(dt)
		if h.icon_t > 0.0:
			h.icon_t -= dt
		if h.type == "guard":
			_guard(h, dt)
			continue
		if park.trouble.strike:
			_protest(h, dt)
			continue
		if h.stage in ["rest", "school", "nap"]:
			_break(h, dt)
			continue
		h.energy = maxf(0.0, h.energy - dt * 0.46 / (0.62 + 0.19 * h.stamina))
		if h.type == "mechanic" and (h.job != null or not h.way.is_empty()):
			_mend(h, dt)
			continue
		if h.work > 0.0:
			h.work -= dt * h.power() * park.roomy() * _calm() * park.director.fx("team") * (1.5 if h.type == "cleaner" and park.research.has("broom") else 1.6 if h.type == "mechanic" and park.research.has("tool") else 1.0)
			if h.type == "cleaner":
				_scrub(h, dt)
			h.pose = 4 if h.type == "mascot" else 9 if h.type == "watch" else 5
			if h.work <= 0.0:
				_done(h)
			elif h.type == "mascot" and h.ride and is_instance_valid(h.ride):
				for g in h.ride.queue:
					g.feel(dt * 0.9 * h.power())
			continue
		h.pose = 1
		if h.type == "watch" and _chase(h, dt):
			continue
		if not _go(h, dt):
			continue
		if not park.is_path(h.cell):
			h.cell = Park.GATE_CELLS[0]
			h.pos = Park.pos_of(h.cell)
			h.target = h.pos
			continue
		if _wants_break(h):
			continue
		_decide(h)


## In den ersten drei Tagen geht alles noch etwas leichter von der Hand.
func _calm() -> float:
	return 1.3 if park.director.day_no <= 3 else 1.0


func _go(h: Helper, dt: float) -> bool:
	var d := Vector2(h.target.x - h.pos.x, h.target.z - h.pos.z)
	var l := d.length()
	var s := h.pace() * dt * sqrt(park.roomy())       # auf großen Inseln sind alle etwas flotter unterwegs
	if l <= s:
		h.pos = h.target
		return true
	d /= l
	h.pos += Vector3(d.x, 0, d.y) * s
	h.pos.y = move_toward(h.pos.y, h.target.y, dt * 2.0)
	h.yaw = lerp_angle(h.yaw, atan2(d.x, d.y), minf(1.0, dt * 9.0))
	return false


# --- Streik ------------------------------------------------------------------------------------------

## Alle lassen liegen, was sie gerade tun.
func down_tools() -> void:
	for h in list:
		if h.type == "guard":
			continue
		if h.job and is_instance_valid(h.job):
			h.job.fix = 0.0
		h.job = null
		h.ride = null
		h.site = false
		h.back = false
		h.way.clear()
		h.work = 0.0
		h.prey = null
		h.goal = Vector2i(-1000, -1)
		_kit(h, false)
		_leave_home(h)


## Mit lauten Rufen am Hauptweg stehen.
func _protest(h: Helper, dt: float) -> void:
	var i := list.find(h)
	h.target = Vector3(-2.4 + (i % 4) * 1.6, 0, 29.0 + (i / 4) * 1.5)
	h.pose = 1
	if not _go(h, dt):
		return
	h.yaw = lerp_angle(h.yaw, 0.0, minf(1.0, dt * 5.0))
	h.pose = 9 if fmod(Game.gtime + h.phase * 5.0, 3.0) < 2.0 else 4
	if h.icon_t <= 0.0:
		h.show("megaphone", 2.0)
	if randf() < dt * 0.05:
		Sfx.at("crowd", h.pos, 0.5)


func back_to_work() -> void:
	for h in list:
		if h.type != "guard":
			h.cell = Park.cell_of(h.pos)
			if not park.is_path(h.cell):
				h.cell = Vector2i(19, 30) if park.is_path(Vector2i(19, 30)) else Park.GATE_CELLS[0]
			h.prev = h.cell
			h.target = Park.pos_of(h.cell)


# --- Pause und Schule --------------------------------------------------------------------------------

## Müde oder zum Kurs angemeldet? Dann ab ins Pausenhaus. true heißt: er ist schon beschäftigt.
func _wants_break(h: Helper) -> bool:
	if h.learn == "" and h.energy > 24.0:
		h.home = null
		return false
	if h.home == null or not is_instance_valid(h.home) or not h.home.is_open():
		h.home = null
		var bd := 9999
		for b in park.buildings:
			if b is CrewHouse and b.is_open() and ((b as CrewHouse).room() or h.learn != ""):
				var d := park.dist(b.gate())[Park.ix(h.cell)]
				if d >= 0 and d < bd:
					bd = d
					h.home = b as CrewHouse
	if h.home == null:
		if h.energy < 4.0:
			# kein Pausenhaus: Nickerchen mitten im Park
			h.stage = "nap"
			h.goal = Vector2i(-1000, -1)
			h.job = null
			h.t = 0.0
			h.show("sleepy", 4.0)
			if _moan <= 0.0:
				_moan = 90.0
				Game.tell("nap", Loc.f("%s ist so müde und schläft mitten im Park ein! Ein Pausenhaus für die Helfer wäre toll.", h.name), h)
			return true
		return false
	if h.cell == h.home.gate():
		if h.learn != "":
			h.stage = "school"
			h.hidden = false
			h.t = 0.0
			return true
		h.place = h.home.take(h)
		if h.place < 0:
			h.home = null
			return false
		h.stage = "rest"
		h.t = 0.0
		h.goal = Vector2i(-1000, -1)
		return true
	var n := park.step_toward(h.cell, h.home.gate())
	if n == h.cell:
		h.home = null
		return false
	h.goal = Vector2i(-1000, -1)       # die Arbeit darf jetzt ein anderer übernehmen
	h.job = null
	h.ride = null
	_to(h, n)
	return true


func _break(h: Helper, dt: float) -> void:
	h.t += dt
	if h.stage == "nap":
		h.pose = 2
		h.pos.y = 0.0
		h.energy = minf(100.0, h.energy + dt * 2.2)
		if fmod(h.t, 5.0) < dt:
			h.show("sleepy", 2.0)
			Sfx.at("snore", h.pos, 0.6)
		if h.energy > 55.0:
			h.stage = ""
		return
	if h.home == null or not is_instance_valid(h.home):
		h.stage = ""
		h.hidden = false
		h.home = null
		h.target = Park.pos_of(h.cell)
		return
	if h.stage == "school":
		var door := h.home.door_pos()
		h.target = door
		if not h.hidden and _go(h, dt):
			h.hidden = true
			h.t = 0.0
		if h.hidden:
			h.home.lesson = 1.0 - h.t / SCHOOL
			if h.t > SCHOOL / (1.0 + 0.35 * (h.home.level - 1)):
				h.hidden = false
				Game.count_stat("trained")
				h.set(h.learn, mini(MOST, int(h.get(h.learn)) + 1))
				Game.toast.emit(Loc.f("%s kann jetzt mehr: %s %d!", [h.name, STAT[h.learn][0], int(h.get(h.learn))]), "medal")
				Fx.burst(park, h.pos + Vector3.UP, "stars", 0.8)
				Sfx.at("yay", h.pos, 0.7)
				h.learn = ""
				h.home.lesson = 0.0
				h.show("star", 3.0)
				h.stage = ""
				h.energy = minf(100.0, h.energy + 35.0)
				h.target = Park.pos_of(h.cell)
				h.home = null
		return
	var seat := h.home.spot(h.place)
	h.target = seat.origin
	if h.pos.distance_to(seat.origin) > 0.05:
		h.pose = 1
		if _go(h, dt):
			h.pos = seat.origin
		return
	h.pose = 2
	h.yaw = lerp_angle(h.yaw, seat.basis.get_euler().y, minf(1.0, dt * 6.0))
	h.energy = minf(100.0, h.energy + dt * (5.0 + 2.0 * h.home.level))
	if fmod(h.t, 6.0) < dt:
		h.show(["sleepy", "drink", "smile", "music"].pick_random() if h.energy < 90.0 else "smile", 1.8)
		Sfx.at("snore" if h.place == 3 else "pour", h.pos, 0.4)
	if h.energy >= 99.0:
		_leave_home(h)
		h.target = Park.pos_of(h.cell)


func _leave_home(h: Helper) -> void:
	if h.home and is_instance_valid(h.home):
		h.home.leave(h)
	h.home = null
	h.stage = ""
	h.hidden = false
	h.pos.y = 0.0


## Das Pausenhaus wird abgerissen oder umgebaut.
func send_out(c: CrewHouse) -> void:
	for h in list:
		if h.home == c:
			_leave_home(h)
			h.target = Park.pos_of(h.cell)


## Winki steht vor dem Tor an der Schranke. Ohne Schranke winkt er am Eingang.
func _guard(h: Helper, dt: float) -> void:
	var n := 0
	for o in list:
		if o == h:
			break
		n += int(o.type == "guard")
	var p := park.outside.guard_spot(n) if park.outside else Transform3D(Basis.IDENTITY, Vector3(3.0 + n, 0, 43.0))
	h.target = p.origin
	if h.pos.distance_to(p.origin) > 0.1:
		h.pose = 1
		_go(h, dt)
		return
	h.yaw = lerp_angle(h.yaw, p.basis.get_euler().y, minf(1.0, dt * 5.0))
	h.pose = 9 if fmod(Game.gtime + h.phase * 9.0, 7.0) < 2.6 else 0


func _taken(h: Helper, c: Vector2i) -> bool:
	for o in list:
		if o != h and o.type == h.type and o.goal == c:
			return true
	return false


func _decide(h: Helper) -> void:
	match h.type:
		"cleaner":
			if park.litter.has(h.cell) and _mine(h, h.cell):
				h.work = 1.0
				for l: Dictionary in park.litter[h.cell]:
					h.work += float(SWEEP.get(l.kind, 1.1))
				h.total = h.work
				h.goal = h.cell
				h.job = null
				var l0: Dictionary = park.litter[h.cell][0]
				h.yaw = atan2(l0.p.x - h.pos.x, l0.p.z - h.pos.z)
				return
			if h.job and is_instance_valid(h.job) and h.cell == h.goal:
				h.work = SCRUB if h.job is Shop else BIN
				h.total = h.work
				h.yaw = atan2(h.job.position.x - h.pos.x, h.job.position.z - h.pos.z)
				return
			var best := Vector2i(-1000, -1)
			var bd := 9999
			h.job = null
			for c: Vector2i in park.litter:
				var d := absi(c.x - h.cell.x) + absi(c.y - h.cell.y)
				if d < bd and _sees(h, c, d) and not _taken(h, c):
					bd = d
					best = c
			# verdreckte Klos zuerst, volle Müllmonster nebenbei
			for b in park.buildings:
				if b.id == "toilet" and (b as Shop).dirt >= Shop.DIRTY * 0.7:
					var g := b.gate()
					var far := absi(g.x - h.cell.x) + absi(g.y - h.cell.y)
					var d := far - (30 if not b.is_open() else 4)
					if d < bd and _sees(h, g, far - 9) and not _taken(h, g):
						bd = d
						best = g
						h.job = b
			for b: Building in park.bins:
				if park.bins[b] >= 6:
					var g := park.path_beside(b, h.cell)
					var far := absi(g.x - h.cell.x) + absi(g.y - h.cell.y)
					var d := far - (8 if park.bins[b] >= park.bin_max() else 0)
					if g.x > -900 and d < bd and _sees(h, g, far) and not _taken(h, g):
						bd = d
						best = g
						h.job = b
			h.goal = best
		"mechanic":
			var want: Building = null
			var bs := 0.0
			for b in park.buildings:
				var g := b.gate()
				# bei einem großen Schaden springt auch jemand aus einem anderen Bereich ein
				if b.def.cat != "deco" and (_mine(h, g) or b is Ride and (b as Ride).grave) and not _taken(h, g):
					var far := absi(g.x - h.cell.x) + absi(g.y - h.cell.y)
					var s := 0.0
					var wear := 0.0
					if b.works > 6.0:
						s = 2.0        # auf der Baustelle mit anpacken
					elif b is Ride:
						wear = (b as Ride).wear
						s = (5.0 if _mine(h, g) else 1.5) if (b as Ride).state == Ride.BROKEN else 0.0
					elif b is Shop:
						wear = (b as Shop).wear * 0.9
						s = 4.0 if (b as Shop).broken else 0.0
					# Kaputtes spricht sich herum, Quietschen hört man nur in der Nähe
					if s == 0.0 and wear > 0.5 and _sees(h, g, far):
						s = wear
					if s > 0.0:
						s -= far * 0.02
						if s > bs and park.connected(b):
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
				if b is Ride and (b as Ride).queue.size() > bq and _mine(h, b.gate()) and not _taken(h, b.gate()):
					bq = (b as Ride).queue.size()
					q = b as Ride
			h.ride = q
			h.goal = q.gate() if q else Vector2i(-1000, -1)
			if (q and h.cell == h.goal) or (q == null and randf() < 0.06):
				h.work = randf_range(6, 11)
				if q:
					h.yaw = q.rotation.y + PI
				return
	var to := h.goal if h.goal.x > -900 else _next_beat(h)
	if to.x > -900:
		var n := park.step_toward(h.cell, to)
		if n != h.cell:
			_to(h, n)
			return
		h.beat = Vector2i(-1000, -1)
	# spazieren
	var opts: Array[Vector2i] = []
	for d in Park.DIRS:
		if park.is_path(h.cell + d) and h.cell + d != h.prev:
			opts.push_back(h.cell + d)
	if not opts.is_empty():
		_to(h, opts.pick_random())
	elif park.is_path(h.prev):
		_to(h, h.prev)


# --- Arbeitsbereich ----------------------------------------------------------------------------------

## Gehört diese Kachel zu seinem Bereich?
func _mine(h: Helper, c: Vector2i) -> bool:
	return h.turf.is_empty() or h.turf.has(c)


## Im eigenen Bereich kennt er jede Ecke, ohne Bereich sieht er nur, was in der Nähe liegt.
func _sees(h: Helper, c: Vector2i, d: int) -> bool:
	return h.turf.has(c) if not h.turf.is_empty() else d <= SIGHT + h.skill + Park.land * 2


static func tint(h: Helper) -> Color:
	return TINT[h.id % TINT.size()]


func set_zone(h: Helper, r: Rect2i) -> void:
	h.zone = r
	h.route.clear()
	_survey(h)


func set_route(h: Helper, posts: Array) -> void:
	h.zone = Rect2i()
	h.route.assign(posts.slice(0, POSTS))
	h.leg = 0
	_survey(h)


## Wegkacheln von einer Station zur nächsten, ohne den Anfang.
func trail(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var o: Array[Vector2i] = []
	var c := a
	while c != b and o.size() < 220:
		var n := _straight(c, b, o[-2] if o.size() > 1 else a)
		if n == c:
			break
		c = n
		o.push_back(c)
	return o


## Wie Park.step_toward, aber immer derselbe Weg: möglichst geradeaus.
func _straight(c: Vector2i, to: Vector2i, before: Vector2i) -> Vector2i:
	var d := park.dist(to)
	var bd := d[Park.ix(c)]
	var best := c
	if bd < 0:
		return c
	for k: Vector2i in [c - before] + Park.DIRS:
		var q := c + k
		if absi(k.x) + absi(k.y) == 1 and Park.inside(q) and d[Park.ix(q)] >= 0 and d[Park.ix(q)] < bd:
			bd = d[Park.ix(q)]
			best = q
			break
	return best


## Ausrechnen, welche Kacheln zum Feld oder zur Route gehören.
func _survey(h: Helper) -> void:
	h.turf.clear()
	h.beat = Vector2i(-1000, -1)
	if not h.route.is_empty():
		var line: Array[Vector2i] = [h.route[0]]
		for i in range(1, h.route.size()):
			line.append_array(trail(h.route[i - 1], h.route[i]))
		for c in line:
			for y in range(-2, 3):
				for x in range(-2, 3):
					if park.is_path(c + Vector2i(x, y)):
						h.turf[c + Vector2i(x, y)] = true
	elif h.zone.has_area():
		for y in range(h.zone.position.y, h.zone.end.y):
			for x in range(h.zone.position.x, h.zone.end.x):
				if park.is_path(Vector2i(x, y)):
					h.turf[Vector2i(x, y)] = true


## Nichts zu tun: Stationen der Reihe nach ablaufen oder irgendwohin im eigenen Feld.
func _next_beat(h: Helper) -> Vector2i:
	if h.turf.is_empty():
		return h.beat if h.type == "watch" and h.beat.x > -900 and h.beat != h.cell else Vector2i(-1000, -1)
	if h.beat.x < -900 or h.beat == h.cell or not park.is_path(h.beat):
		if h.route.size() > 1:
			h.leg = (h.leg + 1) % (h.route.size() * 2 - 2)      # hin und wieder zurück
			h.beat = h.route[h.leg if h.leg < h.route.size() else h.route.size() * 2 - 2 - h.leg]
		else:
			h.beat = h.turf.keys().pick_random()
	return h.beat


## Den Park gerecht unter allen mit demselben Beruf aufteilen.
func share_out() -> int:
	var ways: Array[Vector2i] = []
	for i in Park.N * Park.N:
		if park.path[i]:
			ways.push_back(Park.at_ix(i))
	var n := 0
	for t: String in TYPES:
		var team := list.filter(func(h: Helper) -> bool: return h.type == t and t != "guard")
		if team.is_empty():
			continue
		if team.size() == 1:
			set_zone(team[0], Rect2i())
			continue
		var spots: Array[Vector2i] = []
		if t in ["mechanic", "mascot"]:       # hier zählen die Bahnen, nicht die Wege
			for b in park.buildings:
				if b is Ride or b is Shop and t == "mechanic":
					for i in 4 if b is Ride else 1:
						spots.push_back(b.gate())
		var parts := _split(spots if spots.size() >= 8 else ways, Park.area, team.size())
		# jeder bekommt das Feld, das ihm am nächsten liegt
		for r: Rect2i in parts:
			var m := Vector2(r.get_center())
			team.sort_custom(func(a: Helper, b: Helper) -> bool: return Vector2(a.cell).distance_squared_to(m) < Vector2(b.cell).distance_squared_to(m))
			set_zone(team.pop_front(), r)
			n += 1
	return n


static func _split(ways: Array[Vector2i], r: Rect2i, n: int) -> Array[Rect2i]:
	if n <= 1 or ways.size() < 8:
		var o: Array[Rect2i] = []
		for i in n:
			o.push_back(r)
		return o
	var wide := r.size.x >= r.size.y
	var s := ways.duplicate()
	s.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x if wide else a.y < b.y)
	var k := n / 2
	var mid: Vector2i = s[clampi(s.size() * k / n, 1, s.size() - 2)]
	var at := clampi((mid.x - r.position.x) if wide else (mid.y - r.position.y), 3, (r.size.x if wide else r.size.y) - 3)
	var a := Rect2i(r.position, Vector2i(at, r.size.y) if wide else Vector2i(r.size.x, at))
	var b := Rect2i(r.position + (Vector2i(at, 0) if wide else Vector2i(0, at)), r.size - (Vector2i(at, 0) if wide else Vector2i(0, at)))
	return _split(ways.filter(func(c: Vector2i) -> bool: return a.has_point(c)), a, k) + _split(ways.filter(func(c: Vector2i) -> bool: return b.has_point(c)), b, n - k)


## Haben alle einen Bereich und irgendwo ist trotzdem niemand zuständig, dann sagt Theo Bescheid.
func _gaps() -> void:
	for t: String in ["cleaner", "mechanic"]:
		var team := list.filter(func(h: Helper) -> bool: return h.type == t)
		if team.is_empty() or team.any(func(h: Helper) -> bool: return h.turf.is_empty()):
			continue
		var free := func(c: Vector2i) -> bool: return not team.any(func(h: Helper) -> bool: return h.turf.has(c))
		if t == "cleaner":
			var n := 0
			var l := []
			for c: Vector2i in park.litter:
				if free.call(c):
					n += (park.litter[c] as Array).size()
					l.push_back(Park.pos_of(c))
			if n >= 8 and Game.tell("gap_c", "Da liegt Müll, wo kein Putzi zuständig ist. Zieh einen Arbeitsbereich größer!", Crowd._thick(l)):
				return
		else:
			for b in park.buildings:
				if b is Ride and (b as Ride).state == Ride.BROKEN and (b as Ride).timer > 25.0 and free.call(b.gate()):
					if Game.tell("gap_m", Loc.f("%s ist kaputt, aber dort ist kein Schraubi zuständig. Ändere einen Arbeitsbereich!", b.title()), b):
						return


# --- Wachi -------------------------------------------------------------------------------------------

func sight(h: Helper) -> float:
	return 8.0 + 1.6 * h.skill


## Einen Frechdachs entdeckt? Dann hinterher! true heißt: Er rennt gerade.
func _chase(h: Helper, dt: float) -> bool:
	var rs := park.rascals
	if h.prey and (not h.prey in rs.list or not h.prey.loose() or not _mine(h, h.prey.cell) and h.prey.pos.distance_to(h.pos) > 9.0):
		h.prey = null
		h.cell = Park.cell_of(h.pos)
		h.target = Park.pos_of(h.cell)
	if h.prey == null:
		h.prey = rs.spotted_by(h)
		if h.prey == null:
			return false
		h.show("megaphone", 1.6)
		Sfx.at("whistle", h.pos, 0.8)
		h.cell = Park.cell_of(h.pos)
	var r := h.prey
	var run := h.pace() * 1.65 * dt
	var near := h.pos.distance_to(r.pos)
	if near < 0.95:
		rs.caught(r, h)
		h.prey = null
		h.jobs += 1
		h.cell = Park.cell_of(h.pos)
		h.target = Park.pos_of(h.cell)
		h.work = 3.2
		h.total = h.work
		h.yaw = atan2(r.pos.x - h.pos.x, r.pos.z - h.pos.z)
		return true
	h.energy = maxf(0.0, h.energy - dt * 0.5)
	if near < 2.6:
		h.target = Vector3(r.pos.x, 0, r.pos.z)
	elif h.pos.distance_to(h.target) < 0.12:
		if not park.is_path(h.cell):
			h.cell = r.cell
		h.prev = h.cell
		h.cell = park.step_toward(h.cell, r.cell)
		h.target = Park.pos_of(h.cell)
	var d := h.target - h.pos
	d.y = 0.0
	if d.length() > 0.01:
		h.pos += d.normalized() * minf(run, d.length())
		h.yaw = lerp_angle(h.yaw, atan2(d.x, d.z), minf(1.0, dt * 10.0))
	return true


func _to(h: Helper, c: Vector2i) -> void:
	h.prev = h.cell
	h.cell = c
	h.target = Park.pos_of(c) + Vector3((h.phase - 0.5) * 0.9, 0, 0.3)


func _done(h: Helper) -> void:
	h.jobs += 1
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
	if h.job is Shop and not h.job.is_open():
		h.job.fix = clampf(1.0 - h.work / h.total, 0.02, 1.0)


# --- Reparieren: Schraubi läuft ans Gerät, hämmert an drei Stellen, und die Funken fliegen ---

func _start_mend(h: Helper, b: Building) -> void:
	h.job = b
	h.site = b.works > 0.0
	h.hits = 0.0
	h.back = false
	var w: float = b.def.w
	var d: float = b.def.d
	var broken := b.shut_reason() == "broken"
	var spots: Array[Vector3] = []
	if h.site:
		spots = [Vector3(-w + 0.75, 0, d - 0.3) if w > 1.0 else Vector3(0.75, 0, 1.25)]
	elif w > 1.0:
		spots = [Vector3(-w + 0.75, 0, d - 2.2), Vector3(w - 0.75, 0, d - 2.2), Vector3(0.9, 0, d - 1.7)]
		if not broken:
			# nur nachschauen, die Bahn läuft weiter
			spots = [Vector3(-w + 0.6, 0, d - 0.4)]
	else:
		spots = [Vector3(0.75, 0, 1.25)]
	h.way.clear()
	for s in spots:
		h.way.push_back(b.global_transform * s)
	# große und aufgemotzte Bahnen brauchen länger, ein großer Schaden erst recht
	h.each = SHOP if w <= 1.0 else MEND * clampf(0.7 + float(b.def.cost) / 9000.0, 0.8, 1.5) * (1.0 + 0.15 * (b.level - 1))
	if not broken:
		h.each = CHECK * (0.6 if w <= 1.0 else 1.0)
	elif b is Ride and (b as Ride).grave:
		h.each *= 1.4
	h.total = float(spots.size()) * h.each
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
	h.pose = 5
	var c := b.global_position
	h.yaw = lerp_angle(h.yaw, atan2(c.x - h.pos.x, c.z - h.pos.z), minf(1.0, dt * 8.0))
	h.hits -= dt
	if h.hits <= 0.0:
		h.hits = 0.5
		Sfx.at(["hammer", "saw", "drill"].pick_random() if h.site else ["hammer", "wrench", "wrench"].pick_random(), h.pos, 0.7)
		Fx.burst(park, h.pos + Vector3(sin(h.yaw) * 0.6, 0.7, cos(h.yaw) * 0.6), "sparks")
	if h.site:
		# jeder Helfer macht den Umbau schneller fertig
		b.hurry(dt * h.power() * park.roomy())
		if b.works <= 0.0 or h.energy < 8.0:
			h.site = false
			h.jobs += 1
			h.job = null
			h.back = false
			_kit(h, false)
			h.way.assign([h.pos])
		return
	h.work -= dt * h.power() * park.roomy() * _calm() * park.director.fx("team") * (1.6 if park.research.has("tool") else 1.0)
	b.fix = clampf(1.0 - h.work / h.total, 0.02, 1.0)
	if h.work <= float(h.way.size() - 1) * h.each:
		h.way.pop_front()
		h.back = false
		_kit(h, false)
		if h.way.is_empty():
			b.fix = 0.0
			h.jobs += 1
			if b is Ride and (b as Ride).state != Ride.BROKEN:
				(b as Ride).wear = maxf(0.0, (b as Ride).wear - 0.3 - 0.08 * h.skill)     # nachgezogen, nicht wie neu
			elif b is Ride:
				(b as Ride).repair()
				(b as Ride).wear = maxf(0.0, 0.15 - 0.03 * h.skill)
			elif b is Shop:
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


func pick(cam: Camera3D, screen: Vector2) -> Helper:
	var best: Helper = null
	var bd := 28.0
	for h in list:
		var p := h.pos + Vector3.UP * 0.6
		if h.hidden or cam.is_position_behind(p):
			continue
		var d := cam.unproject_position(p).distance_to(screen)
		if d < bd:
			bd = d
			best = h
	return best


func draw() -> void:
	var n := {}
	for t: String in TYPES:
		n[t] = 0
	for h in list:
		var i: int = n[h.type]
		n[h.type] += 1
		var s := 0.001 if h.hidden else 1.45 if h.type == "mascot" else 1.1
		var mm: MultiMesh = _mm[h.type]
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, h.yaw).scaled(Vector3.ONE * s), h.pos))
		mm.set_instance_color(i, Color.WHITE)
		mm.set_instance_custom_data(i, Color(minf(h.phase, 0.99) + (5.0 if h.energy < 22.0 else 3.0 if h.type == "mascot" else 2.0), h.pose, 0.15, {"cleaner": 0.35, "mechanic": 0.62, "mascot": 0.05, "guard": 0.6, "watch": 0.62}[h.type]))


func to_dict() -> Dictionary:
	return {"team": list.map(func(h: Helper) -> Dictionary: return {"t": h.type, "n": h.name, "s": h.speed, "k": h.skill, "a": h.stamina, "e": int(h.energy), "j": h.jobs, "l": h.learn, "z": [h.zone.position.x, h.zone.position.y, h.zone.size.x, h.zone.size.y] if h.zone.has_area() else [], "r": _flat(h.route)})}


static func _flat(a: Array[Vector2i]) -> Array:
	var o := []
	for c in a:
		o.push_back(c.x)
		o.push_back(c.y)
	return o


func from_dict(d: Dictionary) -> void:
	for e: Dictionary in d.get("team", []):
		if not str(e.get("t", "")) in TYPES:
			continue
		var h := hire(e.t, true, {"name": Saves.clean(str(e.get("n", "Helfer"))), "speed": e.get("s", 2), "skill": e.get("k", 2), "stamina": e.get("a", 2)})
		h.energy = clampf(float(e.get("e", 100)), 0.0, 100.0)
		h.jobs = int(e.get("j", 0))
		h.learn = str(e.get("l", "")) if STAT.has(str(e.get("l", ""))) else ""
		var z: Variant = e.get("z", [])
		if z is Array and z.size() == 4:
			h.zone = Rect2i(int(z[0]), int(z[1]), clampi(int(z[2]), 0, Park.N), clampi(int(z[3]), 0, Park.N))
		var r: Variant = e.get("r", [])
		if r is Array:
			for i in mini(r.size() / 2, POSTS):
				h.route.push_back(Vector2i(int(r[i * 2]), int(r[i * 2 + 1])))
	# alte Spielstände kannten nur die Anzahl
	for t: String in TYPES:
		for i in int(d.get(t, 0)):
			hire(t, true)
