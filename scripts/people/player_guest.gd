class_name PlayerGuest
extends Guest
## Die eigene Figur im Besuchermodus. Kann alles, was ein Gast kann, und ein bisschen mehr.

signal play_game(shop: Shop)
signal said(who: String, text: String)

var move := Vector2.ZERO           ## Steuerung, x rechts, y vorwärts
var cam_yaw := 0.0
var emote := 0
var jump := 0.0
var trash_hand := false
var _carry := 0
var _bench: Building
var _hammer := {}


func setup(p: Park, c: Crowd) -> void:
	super(p, c)
	is_player = true
	name = "Du"
	scale = 0.95
	dress()
	money = Game.pocket
	hunger = 25.0
	thirst = 25.0
	toilet = 10.0
	happy = 80.0
	brave = 0.7
	hat = -1
	state = FREE
	pos = Vector3(0, 0, 37)
	cell = Park.cell_of(pos)
	prev = cell
	yaw = PI


func dress() -> void:
	shirt = SHIRTS[Game.look.shirt % SHIRTS.size()]
	hair = HAIRS[Game.look.hair % HAIRS.size()]
	hair_type = Game.look.style % 4
	skin = [0.0, 0.2, 0.45, 0.7, 1.0][Game.look.skin % 5]
	pants = (Game.look.pants % 6) / 6.0


func quit() -> void:
	Game.pocket = money
	if ride and is_instance_valid(ride):
		ride.queue.erase(self)
		for i in ride.riders.size():
			if ride.riders[i] == self:
				ride.riders[i] = null


func tick(dt: float) -> void:
	Game.pocket = money
	if state in [FREE, SIT, EMOTE]:
		hunger = minf(100.0, hunger + dt * 0.3)
		thirst = minf(100.0, thirst + dt * 0.4 * (2.0 if park.director.weather == "heat" else 1.0))
		toilet = minf(100.0, toilet + dt * 0.12)
		if icon_t > 0.0:
			icon_t -= dt
		if held_t > 0.0:
			held_t -= dt
			if held_t <= 0.0:
				_finish_snack()
		_free(dt)
	else:
		super(dt)
		if state in [WALK, LEAVE, SHOP, GONE]:
			state = FREE
			goal = null


func _free(dt: float) -> void:
	var v := Basis(Vector3.UP, cam_yaw) * Vector3(move.x, 0, -move.y)
	if state != FREE and (v.length() > 0.1 or jump > 0.5):
		if state == SIT:
			pos.y = 0.0
		state = FREE
	if state == EMOTE:
		pose = emote
		t -= dt
		if t <= 0.0:
			state = FREE
		return
	if state == SIT:
		pose = 2
		feel(dt * 0.8)
		return
	var sp := 4.4 * dt
	pose = 0
	if v.length() > 0.1:
		pose = 1
		yaw = lerp_angle(yaw, atan2(v.x, v.z), minf(1.0, dt * 10.0))
		for a: Vector3 in [Vector3(v.x, 0, 0), Vector3(0, 0, v.z)]:
			var n := pos + a * sp
			if _walkable(n + a.normalized() * 0.25):
				pos = Vector3(n.x, pos.y, n.z)
	jump = maxf(0.0, jump - dt * 1.7)
	pos.y = sin(jump * PI) * 0.75
	cell = Park.cell_of(pos).clamp(Vector2i.ZERO, Vector2i(Park.N - 1, Park.N - 1))


func _walkable(p: Vector3) -> bool:
	if absf(p.x) > 39.5 or p.z < -39.5 or p.z > 39.5:
		return false
	var b := park.building_at(Park.cell_of(p))
	return b == null or (b.def.cat == "deco" and (float(b.def.h) < 1.2 or b.id in ["rainbow", "lamp", "cane"])) or (not _walkable_now() )


## Steckt die Figur in einem Gebäude fest, darf sie überall hinaus.
func _walkable_now() -> bool:
	var b := park.building_at(Park.cell_of(pos))
	return b == null or b.def.cat == "deco"


func board(r: Ride, i: int) -> void:
	super(r, i)
	if r.steer != "":
		Game.toast.emit(r.steer, "hand")


func _after_ride() -> void:
	var r := ride
	super()
	if r:
		Game.count_stat("rides")
		Game.stamp(r.id)
		if r.level == 3:
			Game.count_stat("mega")
		if r is BumperCrabs:
			Game.count_stat("bumps", (r as BumperCrabs).bumps)
			(r as BumperCrabs).bumps = 0
	yaw = (r.rotation.y if r else yaw)


func _finish_snack() -> void:
	held = ""
	trash_hand = true
	_carry += 1
	Game.toast.emit("Aufgegessen! Bring den Müll zu einem Müllmonster.", "trash")


func say_hint(text: String) -> void:
	said.emit("", text)


# --- Was man gerade tun kann ---------------------------------------------------------

func actions() -> Array:
	var o := []
	if state == QUEUE:
		if ride.queue.find(self) > 0:
			o.push_back({"text": "Chef-Pass", "icon": "crown", "do": _chef_pass})
		o.push_back({"text": "Nicht warten", "icon": "exit", "do": func() -> void:
			ride.queue.erase(self)
			ride = null
			state = FREE})
		return o
	if state == RIDE:
		if ride and ride.level > 1 and ride.state == Ride.RUN:
			# bleibt immer an erster Stelle, damit man beim schnellen Drücken nicht aus Versehen abspringt
			o.push_back({"text": "TURBO!" if ride.turbo_ready() else "Wuuusch!" if ride.turbo > 0.1 else "Turbo lädt …", "icon": "rocket", "do": ride.press_turbo})
		o.push_back({"text": "Abspringen", "icon": "exit", "do": _jump_off})
		return o
	if not state in [FREE, SIT, EMOTE]:
		return o
	for b in park.buildings:
		if b.def.cat in ["ride", "shop", "game"]:
			var g := Park.pos_of(b.gate())
			if Vector2(g.x - pos.x, g.z - pos.z).length() < 1.9:
				_building_actions(b, o)
		elif b.def.cat == "deco" and Vector2(b.position.x - pos.x, b.position.z - pos.z).length() < 1.5 + b.size.x * 0.6:
			match b.id:
				"bench", "picnic":
					if state != SIT:
						o.push_back({"text": "Hinsetzen", "icon": "seat", "do": _sit.bind(b)})
				"bin":
					if trash_hand:
						o.push_back({"text": "Müll füttern", "icon": "trash", "do": _feed_bin.bind(b)})
				"fountain", "pond":
					o.push_back({"text": "Wünsch dir was (1)", "icon": "wish", "do": _wish.bind(b)})
				"speaker":
					o.push_back({"text": "Party!", "icon": "dance", "do": do_emote.bind(8)})
	for c: Vector2i in park.litter:
		if absi(c.x - cell.x) <= 1 and absi(c.y - cell.y) <= 1:
			o.push_back({"text": "Müll aufheben", "icon": "broom", "do": _pick_up.bind(c)})
			break
	if held != "":
		o.push_back({"text": "Abbeißen" if held != "cup" else "Trinken", "icon": "eat", "do": _bite})
	if balloon:
		o.push_back({"text": "Ballon fliegen lassen", "icon": "balloon", "do": _let_go})
	var near := _nearest_guest(1.7)
	if near:
		o.push_back({"text": "Mit %s reden" % near.name, "icon": "talk", "do": _talk.bind(near)})
	return o


func _building_actions(b: Building, o: Array) -> void:
	if b is Ride:
		var r := b as Ride
		if r.state == Ride.BROKEN:
			o.push_front({"text": "Reparieren", "icon": "hammer", "do": _repair.bind(r)})
		elif r.is_open():
			o.push_front({"text": "Anstellen: %s (%d)" % [r.def.name, r.price], "icon": "ticket", "do": _queue_up.bind(r)})
		return
	var s := b as Shop
	var price := " (%d)" % s.price if s.price > 0 else ""
	match s.def.need:
		"game": o.push_front({"text": "Spielen: %s%s" % [s.def.name, price], "icon": "target", "do": _play.bind(s)})
		"toilet": o.push_front({"text": "Aufs Klo gehen", "icon": "toilet", "do": _buy_at.bind(s)})
		"cash": o.push_front({"text": "Sparschwein leeren", "icon": "pig", "do": _buy_at.bind(s)})
		"info": o.push_front({"text": "Karte ansehen", "icon": "map", "do": _buy_at.bind(s)})
		"sick": o.push_front({"text": "Pflaster holen", "icon": "bandage", "do": _buy_at.bind(s)})
		_: o.push_front({"text": "%s%s" % [s.def.name, price], "icon": {"ice": "icecream", "fries": "fries", "pizza": "pizza", "donut": "donut", "popcorn": "popcorn", "hat": "hat", "shirt": "shirt", "plush": "plush", "balloon": "balloon", "paint": "palette"}.get(s.id, {"thirst": "drink", "hunger": "burger", "rain": "umbrella", "treat": "gift"}[s.def.need]), "do": _buy_at.bind(s)})


func _afford(p: int) -> bool:
	if money >= p:
		return true
	Game.toast.emit("Dein Taschengeld reicht nicht. Heb Müll auf oder gewinne an einer Spielbude!", "money")
	Sfx.ui("error")
	return false


func _buy_at(s: Shop) -> void:
	if s.def.need in ["hunger", "thirst"] and held != "":
		Game.toast.emit("Iss erst auf, was du in der Hand hast!", "eat")
		return
	if not _afford(s.price):
		return
	if s.def.need == "cash":
		if not Game.can_pay(30):
			Game.toast.emit("Die Parkkasse ist leer.", "pig")
			return
		if money >= 100:
			Game.toast.emit("Deine Taschen sind schon voll!", "pig")
			return
		Game.pay(30)
		money += 30
		s._bounce = 1.0
		s.visits += 1
		Sfx.ui("coin")
		Game.stamp(s.id)
		return
	money -= s.price
	s.served()
	park.director.sold(s.id)
	var had := toilet
	apply_shop(s)
	Game.stamp(s.id)
	Sfx.ui("coin" if s.price > 0 else "pop")
	match s.def.need:
		"hunger", "thirst":
			Game.count_stat("snacks")
			held_t = 40.0
		"toilet": Game.toast.emit("Aaah, viel besser!" if had > 40.0 else "Hände waschen nicht vergessen!", "toilet")
		"info": Game.toast.emit("Hier gibt es %d Bahnen und %d Buden. Du hast %d Stempel." % [park.count_cat("ride", true), park.count_cat("shop", true), Game.stamps.size()], "map")
		"sick": Game.toast.emit("Ein Pflaster mit Dinos drauf!", "bandage")
		"treat": do_emote(4)


func _queue_up(r: Ride) -> void:
	if r.queue_full():
		Game.toast.emit("Die Schlange ist voll. Komm gleich wieder!", "clock")
		return
	if not _afford(r.price):
		return
	pos.y = 0.0
	ride = r
	r.queue.push_back(self)
	state = QUEUE
	t = 0.0
	_in_slot = false
	if held != "":
		_finish_snack()


func _chef_pass() -> void:
	ride.queue.erase(self)
	ride.queue.push_front(self)
	_in_slot = false
	Sfx.ui("star")
	Game.toast.emit("Platz da für den Parkchef!", "crown")


func _jump_off() -> void:
	var r := ride
	for i in r.riders.size():
		if r.riders[i] == self:
			r.riders[i] = null
	unboard(r)


func _sit(b: Building) -> void:
	state = SIT
	_bench = b
	yaw = b.rotation.y
	var off_ := Vector3(-0.35, 0.12, 0.12) if b.id == "bench" else Vector3(0.2, 0.08, 0.7)
	if b.id == "picnic":
		yaw += PI
	pos = b.transform * off_
	Sfx.ui("pop")


func _feed_bin(b: Building) -> void:
	trash_hand = false
	_carry = 0
	Sfx.at("bubble", b.position)
	Fx.burst(park, b.position + Vector3.UP * 1.4, "stars")
	money += 2
	Game.toast.emit("Rülps! Das Müllmonster sagt danke. +2", "trash")


func _pick_up(c: Vector2i) -> void:
	var n: int = park.litter[c].size()
	park.clean(c)
	money += n
	Game.count_stat("trash", n)
	Sfx.at("sweep", pos)
	Game.toast.emit("Sauber! +%d Taschengeld" % n, "broom")


func _wish(b: Building) -> void:
	if not _afford(1):
		return
	money -= 1
	Sfx.ui("star")
	Fx.burst(park, b.position + Vector3.UP * 1.5, "stars")
	match randi() % 5:
		0:
			money += 15
			Game.toast.emit("Im Brunnen lagen 15 Münzen! Dein Wunsch hat geklappt.", "wish")
		1:
			Fx.fireworks(park, 4, pos)
			Game.toast.emit("Du hast dir ein Feuerwerk gewünscht!", "firework")
		2:
			hat = randi() % 3
			Game.toast.emit("Huch, auf einmal hast du einen Hut auf!", "hat")
		3:
			park.crowd.cheer_all()
			Game.toast.emit("Alle freuen sich. Einfach so!", "party")
		4: Game.toast.emit("Pssst. Wünsche darf man nicht verraten.", "wish")


func _bite() -> void:
	held_t -= 12.0
	feel(2.0, "heart")
	Sfx.ui("pop", 0.6)
	if held_t <= 0.0:
		held_t = 0.0
		_finish_snack()


func _let_go() -> void:
	balloon = false
	Fx.balloon(park, pos + Vector3.UP * 1.6, balloon_col)
	Sfx.ui("whee", 0.5)


func _nearest_guest(r: float) -> Guest:
	var best: Guest = null
	for g in crowd.list:
		if g != self and g.state in [WALK, CHEER, SHOP, QUEUE] and g.pos.distance_to(pos) < r:
			r = g.pos.distance_to(pos)
			best = g
	return best


func _talk(g: Guest) -> void:
	said.emit(g.name, g.thought())
	g.yaw = atan2(pos.x - g.pos.x, pos.z - g.pos.z)
	yaw = g.yaw + PI
	if g.state == WALK:
		g.state = CHEER
		g.t = 1.5
	g.feel(4.0, "heart")
	Sfx.ui("bubble", 0.5)


func _repair(r: Ride) -> void:
	var k := r.get_instance_id()
	_hammer[k] = int(_hammer.get(k, 0)) + 1
	do_emote(5, 0.5)
	Sfx.at("clack", pos, 2.0)
	Fx.burst(park, r.global_position + Vector3(randf_range(-2, 2), 2, randf_range(-2, 2)), "stars")
	if _hammer[k] >= 5:
		_hammer.erase(k)
		r.repair()
		money += 10
		Game.toast.emit("Repariert! +10 Taschengeld", "hammer")


func _play(s: Shop) -> void:
	if not _afford(s.price):
		return
	money -= s.price
	s.served()
	park.director.sold(s.id)
	Game.stamp(s.id)
	play_game.emit(s)


func won(prize: Dictionary) -> void:
	money += int(prize.get("money", 0))
	plush = plush or prize.get("plush", false)
	if prize.get("hat", false):
		hat = 2
	if prize.get("win", false):
		Game.count_stat("wins")
		do_emote(4)
		feel(12.0, "party")
		Fx.burst(park, pos + Vector3.UP * 2.0, "confetti")


# --- Gesten: 4 hüpfen/jubeln, 8 tanzen, 9 winken ---------------------------------------

func do_emote(e: int, secs := 2.4) -> void:
	if not state in [FREE, EMOTE]:
		return
	pos.y = 0.0
	state = EMOTE
	emote = e
	t = secs
	if e == 5:
		return
	# andere machen mit
	for g in crowd.list:
		if g != self and g.state == WALK and g.pos.distance_to(pos) < (6.0 if e == 8 else 4.5):
			g.state = CHEER
			g.dance = e
			g.t = randf_range(1.2, 2.6)
			g.yaw = atan2(pos.x - g.pos.x, pos.z - g.pos.z)
			g.feel(2.0 if e == 9 else 3.0, "heart" if randf() < 0.5 else "")


func hop() -> void:
	if state == FREE and jump <= 0.0:
		jump = 1.0
		Sfx.ui("boing", 0.35)


func in_hand() -> String:
	if state in [SIT, EMOTE] or trash_hand and held == "" and not plush and not (umbrella and park.director.weather == "rain"):
		return ""
	return super()
