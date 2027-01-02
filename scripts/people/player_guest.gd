class_name PlayerGuest
extends Guest
## Die eigene Figur im Besuchermodus. Kann alles, was ein Gast kann, und ein bisschen mehr.

signal play_game(shop: Shop)
signal said(who: String, text: String)
signal open_stall(shop: Shop)
signal go_home
signal cashier
signal perform
signal tale                        ## mit der Figur am Tor reden

var move := Vector2.ZERO           ## Steuerung, x rechts, y vorwärts
var cam_yaw := 0.0
var emote := 0
var vy := 0.0                      ## Tempo nach oben oder unten
var air := 0                       ## Sprünge seit dem letzten Boden
var scoot := false                 ## fährt gerade Roller
var float_t := 0.0                 ## so lange schwebt man noch an den Ballons
var _roll := Vector3.ZERO
var _door := 0                     ## gewählte Klotür
var patch := 0.0                   ## so lange schützt das Dino-Pflaster noch
var _queasy := 0.0                 ## so lange ist einem noch flau
var _tread := 0.0
var _off := Vector3.INF            ## dorthin gleitet man, wenn man über einem Haus herunterkommt
var _bench: Building
var _hammer := {}
var _told := false
var outdoors := false            ## vor dem Tor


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
	tired = 10.0
	brave = 0.7
	hat = -1
	state = FREE
	pos = Vector3(0, 0, 37)
	cell = Park.cell_of(pos)
	prev = cell
	yaw = PI


func dress() -> void:
	put_on(Game.look)


func quit() -> void:
	Game.pocket = money
	release()
	if held != "trash" and held != "" and not bitten():
		Game.bag_add(Catalog.thing_id(held, size) if held in Crowd.FOOD else held)
	if hat >= 0:
		Game.bag_add("hat%d" % hat)
	if balloon:
		Game.bag_add("balloon")
	if ride and is_instance_valid(ride):
		ride.queue.erase(self)
		for i in ride.riders.size():
			if ride.riders[i] == self:
				ride.riders[i] = null


func tick(dt: float) -> void:
	Game.pocket = money
	patch = maxf(0.0, patch - dt)
	if _queasy > 0.0:
		_queasy -= dt
		if _queasy <= 0.0:
			sick = false
			_told = false
	if state in [FREE, SIT, EMOTE]:
		hunger = minf(100.0, hunger + dt * 0.3)
		thirst = minf(100.0, thirst + dt * 0.4 * (2.0 if park.director.weather == "heat" else 1.0))
		toilet = minf(100.0, toilet + dt * 0.12)
		if state != SIT:
			tired = minf(100.0, tired + dt * (0.32 if move.length() > 0.1 else 0.08))
		mood.tick(dt)
		_make_face(dt)
		if icon_t > 0.0:
			icon_t -= dt
		ate = maxf(0.0, ate - dt)
		dizzy = maxf(0.0, dizzy - dt * 0.012)
		_munch(dt)
		_free(dt)
	else:
		super(dt)
		if state in [WALK, LEAVE, SHOP, GONE]:
			state = FREE
			goal = null
			pos.y = 0.0
			hidden = false
			if sick and not _told:
				_queasy = 60.0
				Game.toast.emit("Dir ist flau, das macht langsam. Hol dir ein Dino-Pflaster!" if doctor() else "Dir ist flau, das macht langsam. Gleich geht es wieder.", "sick")
			_told = sick


func _free(dt: float) -> void:
	if toilet >= 100.0 and state == FREE and bite_t <= 0.0 and park.is_path(cell):
		toilet = 10.0
		park.add_litter(cell, Vector3(pos.x, 0.012, pos.z), "pee")
		Fx.burst(park, pos + Vector3.UP * 0.3, "pee", 0.5)
		feel(-15.0, "sad")
		do_emote(5, 0.1)
		Game.toast.emit("Ups! Das war zu spät. Schnell aufwischen!", "droplet")
	var v := Basis(Vector3.UP, cam_yaw) * Vector3(move.x, 0, -move.y)
	if state != FREE and (v.length() > 0.1 or vy > 0.5):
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
		tired = maxf(0.0, tired - dt * (9.0 if _bench and is_instance_valid(_bench) and _bench.id == "lounger" else 6.5))
		return
	# müde Beine laufen langsamer
	var sp := 4.4 * lerpf(1.0, 0.62, smoothstep(75.0, 100.0, tired))
	if sick:
		sp *= 0.7
	if scoot:
		sp = 8.6 if Hero.has("super") else 7.6
	elif float_t > 0.0:
		sp = 4.8
	_roll = _roll.lerp(v * sp, minf(1.0, dt * (3.2 if scoot else 14.0)))
	if v.length() < 0.1 and _roll.length() < 0.25:
		_roll = Vector3.ZERO
	pose = 33 if scoot else 0
	_tread += _roll.length() * dt
	if _tread > (1.5 if not scoot else 5.0):
		_tread = 0.0
		if pos.y < 0.4:                 # Schritte: Pflaster klingt anders als Wiese, Sand und Schnee
			Sfx.own("skate" if scoot else "step" if park.is_path(cell) and not outdoors else "grass", pos, 0.3 if not scoot else 0.22)
	if _roll != Vector3.ZERO:
		if not scoot:
			pose = 1
		yaw = lerp_angle(yaw, atan2(_roll.x, _roll.z), minf(1.0, dt * (6.0 if scoot else 10.0)))
		for a: Vector3 in [Vector3(_roll.x, 0, 0), Vector3(0, 0, _roll.z)]:
			var n := pos + a * dt
			if _walkable(n + a.normalized() * 0.25):
				pos = Vector3(n.x, pos.y, n.z)
			elif scoot:
				_roll -= a * minf(1.0, dt * 9.0)
	outdoors = Outside.beyond(pos)
	cell = Park.GATE_CELLS[0 if pos.x < 0.0 else 1] if outdoors else Park.cell_of(pos).clamp(Park.area.position, Park.area.end - Vector2i.ONE)
	_fall(dt)


## Schwerkraft, Trampolin und Ballons.
func _fall(dt: float) -> void:
	var b := null if outdoors else park.building_at(cell)
	var g := Outside.floor_at(pos) if outdoors else _ground(b)
	if float_t > 0.0:
		float_t -= dt
		vy = 0.0
		pos.y = lerpf(pos.y, 4.9 + sin(Game.gtime * 2.0) * 0.25, minf(1.0, dt * 1.3))
		pose = 3
		return
	if pos.y <= g + 0.01 and vy <= 0.0:
		pos.y = g
		vy = 0.0
		air = 0
		_off = Vector3.INF
		if b and b.id == "trampoline" and g > 0.0:
			_boing(4.6)
		return
	# über einem Haus landet man nicht, sondern gleitet zur Seite hinunter
	if b and b.def.cat != "deco" and pos.y < float(b.def.h) + 0.4:
		if _off == Vector3.INF:
			_off = _free_spot()
		var way := _off - pos
		way.y = 0.0
		pos += (way.normalized() if way.length() > 0.1 else Vector3.BACK) * dt * 5.0
		vy = maxf(vy, -0.6)
		if pos.y < 0.5:                  # erst draußen aufsetzen
			vy = 0.3
	elif _off != Vector3.INF and pos.y < 1.0:
		_off = Vector3.INF
	vy = maxf(vy - dt * (10.5 if vy > 0.0 else 13.0), -9.0)
	var hard := -vy
	pos.y += vy * dt
	pose = 4 if vy > 0.5 and not scoot else pose
	if pos.y <= g and vy < 0.0:
		pos.y = g
		if b and b.id in ["trampoline", "mushroom"] and g > 0.0:
			_boing(clampf(hard * 0.75 + 2.6, 4.6, 8.4) if b.id == "trampoline" else 7.8)
			return
		vy = 0.0
		air = 0
		if hard > 3.0:
			Sfx.own("step", pos, 0.7)


## Der nächste freie Fleck (Weg oder Wiese) neben den Häusern.
func _free_spot() -> Vector3:
	var best := Vector3(pos.x, 0, pos.z)
	var bd := INF
	for r in range(1, 14):
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				if maxi(absi(x), absi(y)) != r:
					continue
				var c := cell + Vector2i(x, y)
				var q := Park.pos_of(c)
				if not Park.inside(c) or Park.clamp_pos(q, 0.5) != q or park.building_at(c):
					continue
				var d := Vector2(q.x - pos.x, q.z - pos.z).length()
				if d < bd:
					bd = d
					best = q
		if bd < INF:
			break
	return best


func _boing(v: float) -> void:
	vy = v
	air = 0
	Sfx.own("pop", pos, 0.55)
	if park.play:
		park.play.boing(v)


## Worauf steht man hier?
func _ground(b: Building) -> float:
	if b == null:
		return 0.0
	var d := Vector2(pos.x - b.position.x, pos.z - b.position.z).length()
	match b.id:
		"trampoline": return 0.5 if d < 0.95 else 0.0
		"mushroom": return 1.95 if d < 1.0 and pos.y > 1.3 else 0.0
	return 0.0


func stop_toys() -> void:
	scoot = false
	float_t = 0.0
	vy = 0.0
	_roll = Vector3.ZERO


func _walkable(p: Vector3) -> bool:
	if p.z > 39.3:
		return park.outside.passable(p)
	if not Park.inside(Park.cell_of(p)) or Park.clamp_pos(p, 0.5) != p:
		return false
	var b := park.building_at(Park.cell_of(p))
	return b == null or pos.y > float(b.def.h) or (b.def.cat == "deco" and (float(b.def.h) < 1.2 or b.id in ["rainbow", "lamp", "cane"])) or (not _walkable_now() )


## Steckt die Figur in einem Gebäude fest, darf sie überall hinaus.
func _walkable_now() -> bool:
	var b := park.building_at(Park.cell_of(pos))
	return b == null or b.def.cat == "deco"


func board(r: Ride, i: int) -> void:
	stop_toys()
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
	snack = {"cup": "cup", "fruit": "peel"}.get(held, "paper")
	var drunk := held == "cup"
	held = "trash"
	bites = 0
	Game.toast.emit(Loc.f("%s Bring den Müll zu einem Müllmonster.", ("Ausgetrunken!" if drunk else "Aufgegessen!")), "trash")


func bitten() -> bool:
	return held in Crowd.FOOD and (bites < size or bite_t > 0.0)


## Was eine Portion bei der eigenen Figur bewirkt. Aus dem Rucksack zählt die Bude, zu der es gehört.
static func food_of(id: String) -> Dictionary:
	var p := Catalog.portion(id)
	var shop: String = "drink" if p[0] == "cup" else p[0]
	var d: Dictionary = Catalog.item(shop) if Catalog.ITEMS.has(shop) else {"need": "hunger", "gain": 20, "dry": 4}
	return portion_of(d, p[1] - 1)


## Unfall und Übelkeit gibt es auch für die eigene Figur, aber ohne Weglaufen.
func thing_name() -> String:
	return Catalog.THINGS[held].name if Catalog.THINGS.has(held) else ""


# --- Rucksack ------------------------------------------------------------------------

## Neues kommt sofort in die Hand, auf den Kopf oder an die Schnur, wenn dort nichts ist, sonst in den Rucksack.
func receive(id: String) -> void:
	var kind: String = Catalog.THINGS[id].kind
	var what: String = Catalog.THINGS[id].name
	if held == "" and kind in ["eat", "drink"]:
		take_food(id, food_of(id))
		Game.toast.emit(Loc.f("%s: %s", [what, _bites_text()]), "drink" if held == "cup" else "eat")
	elif kind == "balloon" and not balloon:
		balloon = true
		balloon_col = SHIRTS.pick_random()
		Game.toast.emit("Dein Luftballon tanzt an der Schnur!", "balloon")
	elif kind == "hat" and hat < 0:
		hat = int(id.trim_prefix("hat"))
		Game.toast.emit(Loc.f("%s sitzt schon auf deinem Kopf!", what), "hat")
	elif kind == "toy" and held == "":
		held = id
		Game.toast.emit(Loc.f("%s ist in deiner Hand.", what), "hand")
	elif Game.bag_add(id):
		Game.toast.emit(Loc.f("%s ist im Rucksack.", what), "backpack")


## Aus dem Rucksack holen: essen, in die Hand nehmen, aufsetzen.
func use(id: String) -> void:
	if not Game.bag_take(id):
		return
	match Catalog.THINGS[id].kind:
		"hat":
			if hat >= 0:
				Game.bag_add("hat%d" % hat)
			hat = int(id.trim_prefix("hat"))
		"balloon":
			balloon = true
			balloon_col = SHIRTS.pick_random()
		_:
			if held == "trash":
				Game.bag_add(id)
				Game.toast.emit("Wirf erst den Müll weg!", "trash")
				return
			if bitten():
				Game.bag_add(id)
				Game.toast.emit("Iss erst auf, was du in der Hand hast!", "eat")
				return
			stow()
			if Catalog.THINGS[id].kind in ["eat", "drink"]:
				take_food(id, food_of(id))
			else:
				held = id
	Sfx.ui("pop")


func _bites_text() -> String:
	if held == "cup":
		return ["Leer!", "Ein Schluck, dann ist er leer.", "Reicht für zwei Schlucke.", "Reicht für drei große Schlucke!"][clampi(bites, 0, 3)]
	return ["Alle!", "Einmal abbeißen, dann ist es weg.", "Zweimal abbeißen.", "Dreimal abbeißen, so groß ist das!"][clampi(bites, 0, 3)]


## Was in der Hand ist, wieder einpacken.
func stow() -> void:
	if held == "" or held == "trash":
		return
	if bitten():
		Game.toast.emit("Angebissenes klebt im Rucksack. Iss erst auf!", "eat")
		return
	if Game.bag_add(Catalog.thing_id(held, size) if held in Crowd.FOOD else held):
		held = ""
		bites = 0


func take_off_hat() -> void:
	if hat >= 0 and Game.bag_add("hat%d" % hat):
		hat = -1


func give(id: String) -> void:
	var g := _nearest_guest(3.0)
	if g == null:
		Game.toast.emit("Stell dich zuerst zu einem Besucher.", "hand")
		return
	if not Game.bag_take(id):
		return
	Game.count_stat("gifts")
	crowd.toss(id if ResourceLoader.exists("res://assets/meshes/toss_%s.res" % id) else "plush", hand_pos(), g.hand_pos(), 0.5, 0.5)
	yaw = atan2(g.pos.x - pos.x, g.pos.z - pos.z)
	do_emote(10, 0.8)
	match Catalog.THINGS[id].kind:
		"hat": g.hat = int(id.trim_prefix("hat"))
		"balloon":
			g.balloon = true
			g.balloon_col = SHIRTS.pick_random()
		"eat", "drink":
			g.take_food(id, food_of(id))
		_: g.held = id if id != "umbrella" else ""
	g.feel(25.0, "heart")
	g.yaw = yaw + PI
	if g.state == WALK:
		g.state = CHEER
		g.t = 2.0
	happy = minf(100.0, happy + 8.0)
	said.emit(g.name, ["Für mich? Oh, danke!", "Du bist ja nett!", "Das ist mein neuer Schatz!"].pick_random())
	Sfx.ui("star")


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
		o.push_back({"text": "Aussteigen", "icon": "exit", "do": _jump_off})
		return o
	if state in [LINE, SERVE]:
		o.push_back({"text": "Nicht warten", "icon": "exit", "do": func() -> void:
			_leave_shop()
			state = FREE})
		return o
	if not state in [FREE, SIT, EMOTE]:
		return o
	if cell.y >= 38 and absi(cell.x * 2 - 39) <= 3 and pos.z < 47.0:
		o.push_back({"text": "An der Kasse helfen", "icon": "ticket", "do": func() -> void: cashier.emit()})
		o.push_back({"text": "Nach Hause gehen", "icon": "home", "do": func() -> void: go_home.emit()})
	var site: Outside.Site = park.outside.nearby(pos) if outdoors else null
	if site:
		match site.kind:
			"fountain": o.push_back({"text": "Im Brunnen planschen", "icon": "wish", "do": func() -> void:
				do_emote(5, 1.0)
				Fx.burst(park, site.pos() + Vector3.UP * 1.4, "splash", 0.8)
				Sfx.own("splash", site.pos(), 0.5)
				feel(4.0)})
			"statue", "letters": o.push_back({"text": "Davor posieren", "icon": "photo", "do": func() -> void:
				do_emote(13, 1.6)
				feel(3.0)})
	if park.tale and park.tale.waiting and park.tale.waiting.position.distance_to(pos) < 2.6:
		o.push_front({"text": Loc.f("Mit %s reden", Tale.WHO[park.tale.waiting.who][0]), "icon": "talk", "do": func() -> void: tale.emit()})
	for b in park.buildings:
		if b is Ride or b is Shop or b is Hotel:
			var g := Park.pos_of(b.gate())
			if Vector2(g.x - pos.x, g.z - pos.z).length() < 1.9:
				_building_actions(b, o)
		elif b.def.cat == "deco" and Vector2(b.position.x - pos.x, b.position.z - pos.z).length() < 1.5 + b.size.x * 0.6:
			match b.id:
				"bench", "picnic", "lounger", "swingseat":
					if state != SIT:
						o.push_back({"text": "Hinsetzen", "icon": "seat", "do": _sit.bind(b)})
				"bin":
					if held == "trash":
						o.push_front({"text": "Müll füttern", "icon": "trash", "do": _feed_bin.bind(b)})
				"fountain", "pond":
					o.push_back({"text": "Wünsch dir was (1)", "icon": "wish", "do": _wish.bind(b)})
				"drinkwell":
					o.push_back({"text": "Trinken!", "icon": "droplet", "do": func() -> void:
						do_emote(5, 0.8)
						thirst = maxf(0.0, thirst - 45.0)
						toilet = minf(100.0, toilet + 5.0)
						Sfx.own("tap", b.position, 0.7)})
				"speaker":
					o.push_back({"text": "Party!", "icon": "dance", "do": do_emote.bind(8)})
	for c: Vector2i in park.litter:
		if absi(c.x - cell.x) <= 1 and absi(c.y - cell.y) <= 1:
			o.push_back({"text": "Müll aufheben", "icon": "broom", "do": _pick_up.bind(c)})
			break
	if held in Crowd.FOOD and bites > 0 and bite_t <= 0.0 and not (park.play and park.play.quest is Quest.Ice):
		o.push_front({"text": Loc.f("Trinken (noch %d)" if held == "cup" else "Abbeißen (noch %d)", bites), "icon": "drink" if held == "cup" else "eat", "do": _bite})
	if held == "trash":
		o.push_back({"text": "Müll hinwerfen", "icon": "trash", "do": _litter})
	if balloon:
		o.push_back({"text": "Ballon fliegen lassen", "icon": "balloon", "do": _let_go})
	var f := crowd.lost
	if f and f.lost and f.stage == "cry" and f.lost.pos.distance_to(pos) < 2.6:
		o.push_front({"text": Loc.f("%s an die Hand nehmen", f.lost.name), "icon": "hand", "do": func() -> void:
			if state == SIT:
				pos.y = 0.0
			state = FREE
			f.bring("player")
			do_emote(9, 0.8)})
	var pt := park.pet
	if pt.visible and pt.position.distance_to(pos) < 2.0:
		if Pet.have():
			o.push_back({"text": Loc.f("%s streicheln", Game.pet.name), "icon": "paw", "do": func() -> void:
				do_emote(13, 1.2)
				Game.toast.emit(pt.care(false), "paw")})
		else:
			o.push_front({"text": "Das Ei anschauen", "icon": "egg", "do": func() -> void: Game.egg_touched.emit()})
	var bud := park.meet.near() if park.meet else null
	if bud:
		o.push_front({"text": Loc.f("Mit %s einschlagen", bud.name), "icon": "handshake", "do": func() -> void: park.meet.high_five(bud)})
	var near := _nearest_guest(1.7)
	if near and near.rare != "" and not near.met:
		o.push_front({"text": Loc.f("%s begrüßen", near.name), "icon": "spark", "do": func() -> void:
			do_emote(9, 1.4)
			Game.rare_met.emit(near)})
	elif near:
		o.push_back({"text": Loc.f("Mit %s reden", near.name), "icon": "talk", "do": _talk.bind(near)})
	if park.play:
		park.play.acts(o)              # zuletzt, damit der Auftrag ganz oben steht
	return o


func _building_actions(b: Building, o: Array) -> void:
	if b is Ride:
		var r := b as Ride
		if r.state == Ride.BROKEN:
			o.push_front({"text": "Reparieren", "icon": "hammer", "do": _repair.bind(r)})
		elif r.is_open():
			o.push_front({"text": Loc.f("Zuschauen: %s (%d)" if r is StageRide else "Anstellen: %s (%d)", [r.def.name, r.price]), "icon": "ticket", "do": _queue_up.bind(r)})
			if r.id == "stage":
				o.push_front({"text": "Selbst auftreten!", "icon": "stage", "do": func() -> void: perform.emit()})
		return
	if b is Hotel:
		if (b as Hotel).has_room():
			o.push_front({"text": Loc.f("Übernachten: %s (%d)", [b.def.name, b.price]), "icon": "bed", "do": _sleep_at.bind(b)})
		return
	var s := b as Shop
	if s.broken or s.dirt >= Shop.DIRTY:
		o.push_front({"text": "Reparieren" if s.broken else "Klo putzen", "icon": "hammer" if s.broken else "bubbles", "do": _repair.bind(s)})
		return
	if not s.is_open():
		return
	var price := " (%d)" % s.price if s.price > 0 else ""
	match s.def.need:
		"game": o.push_front({"text": Loc.f("Spielen: %s%s", [s.def.name, price]), "icon": "target", "do": _play.bind(s)})
		"toilet":                          # man sucht sich selbst aus, durch welche Tür
			for c in [1, 0] if girl() else [0, 1]:
				o.push_front({"text": ["Mädchen-Klo", "Jungen-Klo"][c], "icon": "toilet", "do": func() -> void:
					_door = c
					_line_up(s)})
		"cash": o.push_front({"text": "Sparschwein leeren", "icon": "pig", "do": _cash.bind(s)})
		"sick": o.push_front({"text": "Pflaster holen", "icon": "bandage", "do": _plaster.bind(s)})
		_: o.push_front({"text": s.def.name, "icon": {"ice": "icecream", "fries": "fries", "pizza": "pizza", "donut": "donut", "popcorn": "popcorn", "hat": "hat", "shirt": "shirt", "plush": "plush", "balloon": "balloon", "paint": "palette", "info": "map"}.get(s.id, {"thirst": "drink", "hunger": "burger", "rain": "umbrella", "treat": "gift", "info": "map"}[s.def.need]), "do": func() -> void: open_stall.emit(s)})


func _afford(p: int) -> bool:
	if money >= p:
		return true
	Game.toast.emit("Dein Taschengeld reicht nicht. Heb Müll auf oder gewinne an einer Spielbude!", "money")
	Sfx.ui("error")
	return false


func menu_price(s: Shop, i: int) -> int:
	return int(round(s.price * float(Catalog.MENU[s.id][i][1])))


## Kauf an der Theke: Münze rüber, Ware zurück.
func buy(s: Shop, i: int) -> void:
	var m: Array = Catalog.menu(s.id)[i]
	var cost := menu_price(s, i)
	if not _afford(cost):
		return
	money -= cost
	s._bounce = 1.0
	s.visits += 1
	s.income += cost
	Game.earn(cost, "game" if s.def.cat == "game" else "food")
	park.director.sold(s.id)
	Game.stamp(s.id)
	yaw = s.rotation.y + PI
	do_emote(10, 1.0)
	if cost > 0:
		crowd.toss("coin", hand_pos(), s.counter(), 0.4, 0.4)
	Sfx.ui("coin" if cost > 0 else "pop")
	feel(float(s.def.fun) * float(m[3]), "heart")
	var id: String = m[4]
	if id.begins_with("shirt"):
		Game.look.shirt = [0, 1, 2, 3, 4, 5][int(id.right(1))]
		shirt = SHIRTS[Game.look.shirt]
		Fx.burst(park, pos + Vector3.UP, "stars", 0.6)
		return
	if id in ["tiger", "wash"]:
		painted = id == "tiger"
		Fx.burst(park, pos + Vector3.UP, "stars" if painted else "foam", 0.6)
		return
	if s.def.need in ["hunger", "thirst"]:
		Game.count_stat("snacks")
	var th := id if not id.begins_with("hat") and id != "balloon" else "coin"
	var tw := park.create_tween()
	tw.tween_interval(0.45)
	tw.tween_callback(func() -> void: crowd.toss(th, s.counter(), hand_pos(), 0.4, 0.4))
	tw.tween_interval(0.42)
	tw.tween_callback(func() -> void:
		if crowd.player == self:
			receive(id)
			if id == "map":
				Game.toast.emit(Loc.f("Hier gibt es %d Bahnen und %d Buden. Du hast %d Stempel.", [park.count_cat("ride", true), park.count_cat("shop", true), Game.stamps.size()]), "map"))


func _cash(s: Shop) -> void:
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
	do_emote(10, 0.8)
	for i in 3:
		crowd.toss("coin", s.counter(), hand_pos() + Vector3(i * 0.05, 0, 0), 0.4 + i * 0.12, 0.5)
	Sfx.ui("coin")
	Game.stamp(s.id)


func _plaster(s: Shop) -> void:
	s.served()
	sick = false
	_told = false
	_queasy = 0.0
	patch = 120.0
	dizzy = 0.0
	Game.stamp(s.id)
	do_emote(4, 1.2)
	feel(10.0, "heart")
	Game.toast.emit("Ein Dino-Pflaster! Zwei Minuten lang wird dir von nichts schlecht.", "bandage")


## Anstellen wie alle anderen, zum Beispiel vor dem Klo.
func cabin() -> int:
	return _door


func _line_up(s: Shop) -> void:
	if s.line.size() >= Shop.LINE.size():
		Game.toast.emit("Die Schlange ist voll. Komm gleich wieder!", "clock")
		return
	stop_toys()
	pos.y = 0.0
	goal = s
	cell = s.gate()
	s.line.push_back(self)
	state = LINE
	step = 0
	t = 0.0
	Game.stamp(s.id)


func _sleep_at(h: Hotel) -> void:
	if not _afford(h.price):
		return
	pos.y = 0.0
	goal = h
	cell = h.gate()
	state = SLEEP
	step = 0
	t = 0.0
	Game.count_stat("nights")


func _queue_up(r: Ride) -> void:
	if r.queue_full():
		Game.toast.emit("Die Schlange ist voll. Komm gleich wieder!", "clock")
		return
	if not _afford(r.price):
		return
	pos.y = 0.0
	stop_toys()
	ride = r
	r.queue.push_back(self)
	state = QUEUE
	t = 0.0
	_in_slot = false
	if held in Crowd.FOOD:
		stow()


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
	yaw = b.rotation.y + (PI if b.id == "picnic" else 0.0)
	pos = Guest.seat_on(b, 0)
	Sfx.ui("pop")


func _feed_bin(b: Building) -> void:
	yaw = atan2(b.position.x - pos.x, b.position.z - pos.z)
	do_emote(10, 0.7)
	crowd.toss("trash", hand_pos(), park.bin_mouth(b, pos), 0.42, 0.12, true)
	held = ""
	park.feed_bin(b)
	Sfx.own("bin", b.position, 0.7)
	Fx.burst(park, b.position + Vector3.UP * 1.4, "stars")
	money += 2
	Game.count_stat("trash")
	Game.toast.emit("Rülps! Das Müllmonster sagt danke. +2", "trash")


func _pick_up(c: Vector2i) -> void:
	var n: int = park.litter[c].filter(func(l: Dictionary) -> bool: return not l.get("own", false)).size()
	var l0: Dictionary = park.litter[c][0]
	yaw = atan2(l0.p.x - pos.x, l0.p.z - pos.z)
	do_emote(5, 0.9)
	if l0.kind in ["sick", "pee"]:
		Fx.burst(park, l0.p + Vector3.UP * 0.1, "foam")
	park.clean(c)
	money += n
	Game.count_stat("trash", n)
	Sfx.own("sweep", pos, 0.8)
	Game.toast.emit(Loc.f("Sauber! +%d Taschengeld", n) if n > 0 else "Schon besser! Deinen eigenen Müll räumst du gratis weg.", "broom")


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
	if bites > 0 and bite_t <= 0.0:
		if move.length() < 0.1 and state in [FREE, EMOTE]:
			yaw = cam_yaw + 0.55        # zur Kamera drehen, dann sieht man es auch
		start_bite()


## Das nächste offene Pflasterhaus
func doctor() -> Building:
	var o := park.buildings.filter(func(b: Building) -> bool: return b.id == "firstaid" and b.is_open() and park.connected(b))
	o.sort_custom(func(a: Building, b: Building) -> bool: return a.position.distance_squared_to(pos) < b.position.distance_squared_to(pos))
	return o[0] if not o.is_empty() else null


func _throw_up() -> void:
	if patch > 0.0:
		dizzy *= 0.4
		ate *= 0.6
		Game.toast.emit("Puh! Das Dino-Pflaster hat geholfen.", "bandage")
		return
	super()


func _taste() -> void:
	super()
	if state == SICK:
		Game.toast.emit("Uff, das war viel zu viel auf einmal!", "sick")


## Darf man das? Nun ja. Es bleibt liegen, andere machen es nach, und Wachis sehen es gar nicht gern.
func _litter() -> void:
	var p := pos + Vector3(sin(yaw), 0, cos(yaw)) * 0.75
	if not park.is_path(Park.cell_of(p)):
		p = pos
	if not park.is_path(Park.cell_of(p)):
		Game.toast.emit("Hier auf der Wiese lieber nicht.", "trash")
		return
	do_emote(10, 0.6)
	crowd.toss("trash", hand_pos(), p, 0.35, 0.3)
	held = ""
	var n := (park.litter.get(Park.cell_of(p), []) as Array).size()
	park.add_litter(Park.cell_of(p), Vector3(p.x, 0.0, p.z), snack if snack != "" else "paper", true)
	if (park.litter.get(Park.cell_of(p), []) as Array).size() == n:
		Game.toast.emit("Hier liegt schon alles voll!", "trash")
	Sfx.own("paper", pos, 0.6)
	Game.count_stat("littered")
	var guard: Staff.Helper = null
	for h in park.staff.list:
		if h.type == "watch" and not h.hidden and h.pos.distance_to(pos) < 9.0:
			guard = h
	if guard or park.cams.watched(pos):
		var fine := mini(money, 3)
		money -= fine
		if guard:
			guard.show("megaphone")
		Sfx.at("whistle", guard.pos if guard else pos, 0.8)
		said.emit(guard.name if guard else "Kamera", Loc.t("Halt! Müll gehört ins Müllmonster!") + (Loc.f(" Das kostet %d Taschengeld.", fine) if fine > 0 else ""))
		return
	var copy := 0
	for g in crowd.list:
		if g != self and g.state == WALK and g.pos.distance_to(pos) < 5.0:
			g.feel(-3.0, "trash")
			if g.held == "trash" and copy < 2:
				g.carry = 1             # „Der Chef macht das doch auch!“
				copy += 1
	Game.toast.emit(["Platsch. Das räumt jetzt jemand für dich weg.", "Hihi. Aber schön sieht das nicht aus.", "Ein Müllmonster guckt ganz traurig."].pick_random(), "trash")


func _let_go() -> void:
	balloon = false
	Fx.balloon(park, pos + Vector3.UP * 1.6, balloon_col)
	Sfx.ui("swish")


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
	Sfx.ui("swish")


func _repair(b: Building) -> void:
	var k := b.get_instance_id()
	_hammer[k] = int(_hammer.get(k, 0)) + 1
	var scrub := b is Shop and not (b as Shop).broken
	do_emote(5, 0.5)
	Sfx.own("sweep" if scrub else "hammer", pos, 0.8)
	yaw = atan2(b.position.x - pos.x, b.position.z - pos.z)
	Fx.burst(park, pos + Vector3(sin(yaw) * 0.6, 0.7, cos(yaw) * 0.6), "foam" if scrub else "sparks")
	b.fix = _hammer[k] / 5.0
	b.cordon(b.shut_reason())
	if _hammer[k] >= 5:
		_hammer.erase(k)
		if b is Ride:
			(b as Ride).repair()
		else:
			(b as Shop).repair()
		b.cordon("")
		money += 10
		Game.count_stat("fixed")
		Game.toast.emit("Blitzsauber! +10 Taschengeld" if scrub else "Repariert! +10 Taschengeld", "bubbles" if scrub else "hammer")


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
	for id: String in prize.get("things", []):
		receive(id)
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
	if e in [5, 10, 14]:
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
	if state == SIT:
		pos.y = 0.0
		state = FREE
	if state != FREE or float_t > 0.0:
		return
	var boots := Hero.has("boots")
	if air >= (2 if boots else 1):
		return
	air += 1
	vy = (7.4 if air == 1 else 6.4) if boots else 4.3
	Sfx.ui("swish", 0.6)


func in_hand() -> String:
	if state == SIT or hidden:
		return ""
	if held == "" and int(Game.bag.get("umbrella", 0)) > 0 and park.director.weather == "rain":
		return "umbrella"
	return super() if held == "" else held
