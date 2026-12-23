class_name Guest
extends RefCounted
## Ein Besucher mit Wünschen, Laune und Taschengeld.

enum { ARRIVE, WALK, QUEUE, BOARD, RIDE, LAND, SHOP, LEAVE, CHEER, SICK, GONE, FREE, SIT, EMOTE }  ## die letzten drei nur für die eigene Figur

const NAMES := ["Mia", "Ben", "Lina", "Emil", "Yusuf", "Ayla", "Oskar", "Frida", "Leo", "Nele", "Can", "Ida", "Paul", "Zoe", "Mats", "Elif", "Jonas", "Clara", "Finn", "Mila", "Anton", "Rosa", "Theo", "Lotte", "Kofi", "Amira", "Henri", "Pia", "Bruno", "Greta", "Deniz", "Luise"]
const SHIRTS := [Color("ff6b6b"), Color("ffc93c"), Color("4fc3f7"), Color("7ed957"), Color("b388ff"), Color("ff8ac5"), Color("ff9f45"), Color("37d3c0"), Color("ffffff"), Color("5b8def")]
const HAIRS := [Color("4a3123"), Color("2b2430"), Color("e8b04a"), Color("b5562e"), Color("8a5a3a"), Color("f2d38b"), Color("6b4a86")]

var park: Park
var crowd: Crowd
var name := ""
var pos := Vector3.ZERO
var yaw := 0.0
var state := ARRIVE
var cell := Vector2i.ZERO
var prev := Vector2i.ZERO
var goal: Building
var target := Vector3.ZERO
var way: Array[Vector3] = []
var off := Vector2.ZERO
var pace := 1.6
var money := 60
var hunger := 0.0
var thirst := 0.0
var toilet := 0.0
var happy := 75.0
var brave := 0.5
var age := 0.0
var stay := 260.0
var think_t := 0.0
var t := 0.0
var from := Vector3.ZERO
var ride: Ride
var seat := 0
var ridden := {}
var icon := ""
var icon_t := 0.0
var scale := 1.0
var shirt := Color.WHITE
var hair := Color.WHITE
var hair_type := 0
var skin := 0.0
var pants := 0.0
var phase := 0.0
var balloon := false
var balloon_col := Color.WHITE
var has_trash := 0.0
var ate := 0.0
var pose := 1                      ## Haltung für den Shader
var held := ""                     ## was in der Hand ist (siehe Crowd.HELD)
var held_t := 0.0
var hat := -1
var painted := false
var umbrella := false
var plush := false
var fav := ""
var sick := false
var eaten := {}
var knows_map := false
var bought := {}
var dance := 4
var is_player := false
var inspector := false
var _in_slot := false


func setup(p: Park, c: Crowd) -> void:
	park = p
	crowd = c
	name = NAMES.pick_random()
	var kid := randf() < 0.62
	scale = randf_range(0.74, 0.9) if kid else randf_range(1.02, 1.16)
	pace = randf_range(1.5, 2.1)
	shirt = SHIRTS.pick_random()
	hair = HAIRS.pick_random()
	hair_type = randi() % 4
	if hair_type == 3:
		hair = SHIRTS.pick_random()
	skin = pow(randf(), 1.5)
	pants = randf()
	phase = randf()
	brave = randf()
	money = randi_range(80, 170)
	hunger = randf_range(0, 40)
	thirst = randf_range(5, 45)
	toilet = randf_range(0, 35)
	stay = randf_range(200, 380)
	fav = Catalog.ids("shop").filter(func(k: String) -> bool: return Catalog.item(k).group == "food").pick_random()
	off = Vector2(randf_range(-0.62, 0.62), randf_range(-0.62, 0.62))


func show(i: String, secs := 2.6) -> void:
	icon = i
	icon_t = secs


func feel(d: float, i := "") -> void:
	happy = clampf(happy + d, 0.0, 100.0)
	if i != "":
		show(i)


func thought() -> String:
	if inspector:
		return "Hm. Ich schaue ganz genau hin."
	if state == RIDE:
		return "Juhuuu! Schneller, höher!" if ride and ride.thrill > 0.5 else "Ist das schön hier oben!"
	if state == QUEUE:
		return "Gleich bin ich dran!"
	if toilet > 70.0:
		return "Ich muss dringend mal aufs Klo!"
	if thirst > 70.0:
		return "Ich hab so einen Durst!"
	if hunger > 70.0:
		return "Mein Bauch knurrt. Wo gibt es was zu essen?"
	if state == LEAVE:
		return "Das war ein toller Tag!" if happy > 55.0 else "Ich will nach Hause."
	if money < 6:
		return "Mein Taschengeld ist alle."
	if goal != null and goal is Ride:
		return "Ich will zu: %s!" % goal.def.name
	if park.director.weather == "rain" and not umbrella:
		return "Ich werde ganz nass!"
	if park.director.weather == "heat" and thirst > 40.0:
		return "Puh, ist das heiß heute!"
	if painted and randf() < 0.3:
		return "Ich bin ein Tiger! Grrr!"
	if held != "" and randf() < 0.5:
		return "Mmmh, lecker!"
	if randf() < 0.25:
		return "Am liebsten esse ich hier: %s." % Catalog.item(fav).name
	if happy > 80.0:
		return "Das ist der beste Park der Welt!"
	if happy < 35.0:
		return "Mir ist ein bisschen langweilig."
	return "Was mach ich als Nächstes?"


# --- Ablauf --------------------------------------------------------------------

func tick(dt: float) -> void:
	age += dt
	var l := park.director.level()
	var need := sqrt(l)
	var w := park.director.weather
	hunger = minf(100.0, hunger + dt * 0.42 * need)
	thirst = minf(100.0, thirst + dt * 0.6 * need * (2.0 if w == "heat" else 1.0))
	toilet = minf(100.0, toilet + dt * 0.2)
	if held_t > 0.0:
		held_t -= dt
		if held_t <= 0.0:
			_finish_snack()
	ate = maxf(0.0, ate - dt)
	if icon_t > 0.0:
		icon_t -= dt
	var bad := maxf(0.0, hunger - 75.0) + maxf(0.0, thirst - 75.0) + maxf(0.0, toilet - 75.0)
	happy = clampf(happy - dt * (0.07 * l + bad * 0.012 + (0.16 if w == "rain" and not umbrella and state != RIDE else 0.0)), 0.0, 100.0)
	match state:
		ARRIVE, LEAVE:
			pose = 1
			if way.is_empty():
				_grid_walk(dt)
			elif _go(way[0], dt):
				way.pop_front()
				if way.is_empty():
					if state == LEAVE:
						state = GONE
					else:
						state = WALK
						cell = Park.GATE_CELLS[0] if pos.x < 0 else Park.GATE_CELLS[1]
						prev = cell
						target = pos
						Game.earn(15)
						money -= 15
						show("ticket", 1.6)
		WALK:
			pose = 1
			_grid_walk(dt)
		QUEUE:
			var i := ride.queue.find(self)
			if i < 0:
				_back_to_path()
				return
			_in_slot = _go(ride.slot_pos(i), dt, 1.25)
			pose = 0 if _in_slot else 1
			if _in_slot:
				yaw = lerp_angle(yaw, ride.rotation.y + PI, minf(1.0, dt * 4.0))
			t += dt
			happy = maxf(0.0, happy - dt * 0.12)
			if t > 75.0 / l and i > 4 and randf() < dt * 0.05 * l:
				ride.queue.erase(self)
				feel(-10.0, "clock")
				_back_to_path()
		BOARD:
			t += dt / 0.55
			var g := ride.seat_transform(seat)
			var k := minf(t, 1.0)
			pos = from.lerp(g.origin, k) + Vector3.UP * sin(k * PI) * 0.9
			yaw = lerp_angle(yaw, g.basis.get_euler().y, k)
			pose = 0
			if t >= 1.0:
				state = RIDE
		RIDE:
			pass
		LAND:
			t += dt / 0.7
			var k := minf(t, 1.0)
			pos = from.lerp(target, k) + Vector3.UP * sin(k * PI) * 1.1
			pose = 0
			if t >= 1.0:
				cell = ride.gate() if ride else Park.cell_of(pos)
				prev = cell
				_after_ride()
		SHOP:
			t -= dt
			pose = 0 if t < 1.5 else 1
			_go(target, dt)
			if t <= 0.0:
				_buy()
		CHEER:
			pose = dance
			t -= dt
			if t <= 0.0:
				state = WALK
				dance = 4
		SICK:
			pose = 0
			t -= dt
			if t <= 0.0:
				var p := pos + Vector3(sin(yaw), 0, cos(yaw)) * 0.5
				park.add_litter(cell, Vector3(p.x, 0.02, p.z), "rainbow")
				Sfx.at("bubble", pos, 0.6)
				feel(-8.0, "sick")
				state = WALK
				if sick:
					goal = _find_shop("sick")


func _go(p: Vector3, dt: float, f := 1.0) -> bool:
	var d := Vector2(p.x - pos.x, p.z - pos.z)
	var l := d.length()
	var s := pace * f * dt
	pos.y = lerpf(pos.y, p.y, minf(1.0, s / maxf(l, 0.05)))
	if l <= s or l < 0.02:
		pos.x = p.x
		pos.z = p.z
		return true
	d /= l
	pos.x += d.x * s
	pos.z += d.y * s
	yaw = lerp_angle(yaw, atan2(d.x, d.y), minf(1.0, dt * 9.0))
	return false


func _spot(c: Vector2i) -> Vector3:
	var p := Park.pos_of(c)
	return Vector3(p.x + off.x, 0, p.z + off.y)


func _grid_walk(dt: float) -> void:
	if not _go(target, dt, 1.25 if state == LEAVE else 1.0):
		return
	# Kachel erreicht
	if not park.is_path(cell):
		_rescue()
		return
	var b := park.beauty[cell.y * Park.N + cell.x]
	if b > 0.0:
		feel(minf(b, 14.0) * 0.022)
	if park.litter.has(cell):
		feel(-1.2 * park.litter[cell].size(), "trash" if randf() < 0.12 else "")
	if inspector:
		crowd.inspect(self)
	if has_trash > 0.0:
		has_trash -= 1.0
		if has_trash <= 0.0:
			park.add_litter(cell, Vector3(pos.x, 0.0, pos.z), "cup")
	if state == LEAVE:
		if cell in Park.GATE_CELLS:
			_walk_home()
			return
		_to(park.step_toward(cell, Park.GATE_CELLS[0 if off.x < 0 else 1]))
		return
	if (age > stay or happy < 12.0 or money < 3) and state == WALK:
		state = LEAVE
		goal = null
		if inspector:
			crowd.inspector_done(self)
		show("heart" if happy > 60.0 else "sad" if happy < 30.0 else "hand", 4.0)
		_to(park.step_toward(cell, Park.GATE_CELLS[0]))
		return
	if goal != null:
		if not goal.is_open() or (goal is Ride and (goal as Ride).queue_full()):
			goal = null
		elif cell == goal.gate():
			_arrive_at_goal()
			return
		else:
			var n := park.step_toward(cell, goal.gate())
			if n == cell:
				goal = null
			else:
				_to(n)
				return
	think_t -= 1.0
	if think_t <= 0.0:
		think_t = randf_range(1.0, 4.0)
		_choose()
		if goal != null:
			target = pos
			return
	_wander()


func _to(n: Vector2i) -> void:
	prev = cell
	cell = n
	target = _spot(n)


func _wander() -> void:
	var opts: Array[Vector2i] = []
	for d in Park.DIRS:
		var q := cell + d
		if q != prev and park.is_path(q):
			opts.push_back(q)
	if opts.is_empty():
		if park.is_path(prev):
			_to(prev)
		return
	# gern geradeaus
	var ahead := cell + (cell - prev)
	if ahead in opts and randf() < 0.6:
		_to(ahead)
	else:
		_to(opts.pick_random())


func _rescue() -> void:
	# Weg unter den Füßen verschwunden: zum nächsten laufen
	for r in range(1, 40):
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				if maxi(absi(x), absi(y)) == r and park.is_path(cell + Vector2i(x, y)):
					_to(cell + Vector2i(x, y))
					return


func _back_to_path() -> void:
	state = LEAVE if age > stay else WALK
	if ride:
		cell = ride.gate()
	prev = cell
	target = _spot(cell)
	goal = null
	ride = null


func leave_queue() -> void:
	if ride:
		ride.queue.erase(self)
	_back_to_path()


func _choose() -> void:
	var rain := park.director.weather == "rain"
	var want := ""
	if toilet > 62.0:
		want = "toilet"
	elif rain and not umbrella and randf() < 0.6:
		want = "rain"
	elif thirst > 58.0:
		want = "thirst"
	elif hunger > 58.0:
		want = "hunger"
	if want != "":
		var s := _find_shop(want)
		if s:
			goal = s
			return
		if want != "rain" and randf() < 0.35:
			show({"toilet": "toilet", "thirst": "drink", "hunger": "burger"}[want])
			crowd.wish(want)
	# Extras: Karte, Taschengeld, Andenken, Spielbuden, Naschen
	var extra := ""
	if not knows_map and age < 90.0 and randf() < 0.4:
		extra = "info"
	elif money < 16 and randf() < 0.5:
		extra = "cash"
	elif money > 22 and randf() < 0.16:
		extra = "treat"
	elif money > 14 and randf() < 0.17:
		extra = "game"
	elif money > 12 and hunger > 28.0 and randf() < 0.14:
		extra = "hunger"
	if extra != "":
		var s2 := _find_shop(extra)
		if s2:
			goal = s2
			return
	var l := park.director.level()
	var best: Building = null
	var bs := 8.0
	for b in park.buildings:
		if not b is Ride or not b.is_open():
			continue
		var r := b as Ride
		if r.queue_full() or r.price > money:
			continue
		var g := r.gate()
		var d := park.dist(g)[cell.y * Park.N + cell.x]
		if d < 0:
			continue
		var fair := fair_price(r) / (1.0 + 0.3 * (l - 1.0))
		if r.price > fair * 1.7:
			if randf() < 0.12:
				show("money")
				crowd.wish("price")
			continue
		var sc := r.joy() * (1.0 - 0.5 * absf(brave - r.thrill)) - d * (0.35 if knows_map else 0.55) - r.queue.size() * 1.6
		sc -= (r.price - fair) * 3.0 + int(ridden.get(r.get_instance_id(), 0)) * 16.0 * l
		sc += randf_range(-14, 14)
		if sc > bs:
			bs = sc
			best = r
	goal = best
	if best == null and randf() < 0.05 * l:
		show("sleepy")
		crowd.wish("bored")
		feel(-1.5 * l)


static func fair_price(r: Ride) -> float:
	# Für Super- und Mega-Fahrten zahlen alle gern deutlich mehr
	return 2.0 + r.joy() * 0.17 * [1.0, 1.25, 1.55][r.level - 1]


## Sucht die beste Bude für einen Wunsch: nah, beliebt, nicht schon dreimal dasselbe.
func _find_shop(need: String) -> Building:
	var best: Building = null
	var bs := -60.0
	var l := park.director.level()
	for b in park.buildings:
		if not b is Shop or b.def.need != need or b.price > money:
			continue
		if need == "treat" and bought.has(b.id):
			continue
		if need == "rain" and umbrella:
			continue
		if b.price > float(b.def.price) * (1.7 + 0.8 * (b.level - 1)) / (1.0 + 0.25 * (l - 1.0)) + 1.0:
			crowd.wish("price")
			continue
		var d := park.dist(b.gate())[cell.y * Park.N + cell.x]
		if d < 0:
			continue
		var sc := -d * (0.6 if knows_map else 1.0) + randf_range(0, 12) + (b as Shop).hot() * 6.0 - int(eaten.get(b.id, 0)) * 9.0
		if b.id == fav:
			sc += 9.0
		if sc > bs:
			bs = sc
			best = b
	return best


func _arrive_at_goal() -> void:
	if goal is Ride:
		ride = goal as Ride
		ride.queue.push_back(self)
		state = QUEUE
		t = 0.0
		_in_slot = false
	else:
		state = SHOP
		t = randf_range(1.6, 2.6)
		target = goal.global_transform * Vector3(randf_range(-0.6, 0.6), 0, 1.25)


func at_slot() -> bool:
	return state == QUEUE and (_in_slot or t > 2.0)


func board(r: Ride, i: int) -> void:
	money -= r.price
	ride = r
	seat = i
	from = pos
	t = 0.0
	state = BOARD
	goal = null


func unboard(r: Ride) -> void:
	from = pos
	t = 0.0
	ride = r
	state = LAND
	target = _spot(r.gate())


func _after_ride() -> void:
	state = WALK
	target = pos
	if ride == null:
		return
	var k := ride.get_instance_id()
	ridden[k] = int(ridden.get(k, 0)) + 1
	var match_ := 1.0 - 0.6 * absf(brave - ride.thrill)
	feel(ride.joy() * 0.24 * match_ / (0.6 + 0.4 * int(ridden[k]) * park.director.level()))
	think_t = randf_range(0.0, 2.0)
	if ride.thrill > 0.45 and ate > 0.0 and randf() < ride.thrill * 0.35:
		state = SICK
		sick = true
		t = 1.4
		show("sick", 1.6)
	elif randf() < 0.55:
		state = CHEER
		t = randf_range(0.8, 1.8)
		show("heart" if match_ > 0.75 else "smile")
	ride = null


func _buy() -> void:
	var s := goal as Shop
	state = WALK
	target = pos
	goal = null
	if s == null or not is_instance_valid(s):
		return
	if s.price > money:
		feel(-3.0, "money")
		return
	money -= s.price
	s.served()
	park.director.sold(s.id)
	apply_shop(s)


## Wirkung einer Bude, gilt für Gäste und die eigene Figur.
func apply_shop(s: Shop) -> void:
	var d := s.def
	var boost := 1.0 + 0.45 * (s.level - 1)
	match d.need:
		"hunger":
			hunger = maxf(0.0, hunger - d.gain * boost)
			thirst = clampf(thirst + d.dry, 0.0, 100.0)
			toilet = minf(100.0, toilet + 10.0)
			ate = 0.0 if d.get("healthy", false) else 45.0
			eaten[s.id] = int(eaten.get(s.id, 0)) + 1
		"thirst":
			thirst = maxf(0.0, thirst - d.gain * boost)
			toilet = minf(100.0, toilet + 22.0)
			ate = 20.0
			eaten[s.id] = int(eaten.get(s.id, 0)) + 1
		"toilet":
			toilet = 0.0
			Sfx.at("flush", s.global_position, 0.5)
		"treat":
			bought[s.id] = true
			match s.id:
				"balloon":
					balloon = true
					balloon_col = SHIRTS.pick_random()
				"hat": hat = randi() % 3
				"shirt": shirt = Color.from_hsv(randf(), 0.55, 1.0)
				"paint": painted = true
				"plush": plush = true
		"rain": umbrella = true
		"sick":
			sick = false
			ate = 0.0
		"cash":
			money += 50
		"info":
			knows_map = true
			stay += 50.0
		"game":
			if randf() < float(d.win) + 0.12 * (s.level - 1):
				feel(10.0, "party")
				plush = plush or randf() < 0.4
	if d.held != "" and d.need in ["hunger", "thirst"]:
		held = d.held
		held_t = randf_range(12.0, 22.0)
	if not is_player and randf() < d.litter * minf(1.6, park.director.level()):
		has_trash = randi_range(4, 10)
	var again := int(eaten.get(s.id, 1))
	feel(float(d.fun) * boost * minf(1.6, s.hot()) / (0.5 + 0.5 * again) + (6.0 if s.id == fav else 0.0), "heart" if randf() < 0.35 else "")


func _finish_snack() -> void:
	held = ""


## Was gerade in der Hand zu sehen ist.
func in_hand() -> String:
	if state in [RIDE, BOARD, LAND]:
		return ""
	if umbrella and park.director.weather == "rain":
		return "umbrella"
	if held != "":
		return held
	return "plush" if plush else ""


func _walk_home() -> void:
	way = [Vector3(signf(off.x) * 1.0 + off.x, 0, 43.5), Vector3(off.x * 2.0, 0.0, 56.0), Vector3(off.x * 2.0, 0.29, 58.0), Vector3(off.x * 2.0, 0.29, 71.6)]
