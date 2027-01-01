extends Node3D
## Startpunkt: baut Welt, Park, Kamera und Oberfläche zusammen.

static var next := {}            ## Auftrag für den nächsten Szenenstart

var world := World.new()
var meadow: Meadow
var park := Park.new()
var rig := CamRig.new()
var tools := BuildTools.new()
var hud := Hud.new()
var meet := Meet.new()
var _save_t := 25.0
var _playing := false
static var _first := true


func _ready() -> void:
	var job := next
	next = {}
	if _first:
		Loc.start()
		Look.start()
		Pc.start()
	Look.settle()
	var d := {}
	var gift := {}
	if not (job.has("visit") and Meet.role in ["platz", "gast"]):
		Meet.role = ""
		Net.leave()
	if job.is_empty() and _first:
		# über einen geteilten Link gekommen: gleich in den Park
		var link := Web.take_hash()
		if link.begins_with("messen"):          # Riesenpark zum Messen: #messen am Ende der Adresse, Ergebnis in der Konsole
			job = {"mode": "free", "demo": false, "messen": true}
		var s := Share.read(link)
		gift = Gifts.read(link)
		if not s.is_empty() and Lands.have(Share.isle_of(s)):
			job = {"visit": s}
		elif not s.is_empty():
			_restart.call_deferred({"visit": s})
	_first = false
	Tour.now = Tour.stop(str(job.get("tour", "")))
	var zo: Array = Tour.now.get("zone", [])
	Park.zone = Rect2i(zo[0], zo[1], zo[2], zo[3]) if zo.size() == 4 else Rect2i()
	if job.has("load"):
		d = Saves.read()
		Game.apply(d)
	elif job.has("visit"):
		Game.reset("visit")
		Game.isle = Share.isle_of(job.visit)
		Game.park_name = Share.name_of(job.visit)
		Game.wear(Saves.read().get("look"))
		Game.hero = Hero.clean(Saves.read().get("hero", {}))
		Game.pack_bags(Saves.read())
		Game.stars = 99
	else:
		var land: String = str((job.look if job.has("look") else job).get("isle", "home"))
		Game.isle = land if land in Isles.LIST else "home"
	Catalog.land = Game.isle
	add_child(world)
	park.world = world
	if Game.isle in ["home", "cloud", "deep"]:
		meadow = Meadow.new()
		add_child(meadow)
		meadow.setup(park)
		world.meadow = meadow
	if Wilds.has(Game.isle):
		world.wilds = Wilds.new()
		world.add_child(world.wilds)
		world.wilds.setup(park)
		world.wilds.settle(world.land)
	add_child(park)
	rig.park = park
	add_child(rig)
	tools.park = park
	tools.rig = rig
	tools.world = world
	add_child(tools)
	hud.park = park
	hud.tools = tools
	hud.rig = rig
	add_child(hud)
	meet.park = park
	meet.rig = rig
	meet.tools = tools
	park.meet = meet
	add_child(meet)
	hud.meet.setup(meet)
	hud.wants_new.connect(func(job: Dictionary) -> void: _restart(job))
	hud.wants_load.connect(func() -> void: _restart({"load": true}))
	hud.saves.changed.connect(func() -> void: _restart({}))
	hud.friends.travel.connect(func(s: Dictionary) -> void: _restart({"visit": s}))
	hud.map.sail.connect(func() -> void: _restart({"load": true}))
	hud.wants_menu.connect(func() -> void: _restart({}))
	hud.apply_quality()
	if job.is_empty():
		_menu()
		if not gift.is_empty():
			hud.meet.arrived(gift)
	elif job.has("visit"):
		Share.build(park, job.visit)
		_play()
		hud.friends.arrive(job.visit)
	elif job.has("tour"):
		_travel(job)
	elif job.has("load"):
		if d.park.has("fresh"):
			park.start_layout()
			if Game.isle == "jungle":
				Isles.plant(park)
			for t: String in ["cleaner", "cleaner", "mechanic"]:
				park.staff.hire(t, true)
		else:
			park.from_dict(d.park)
		park.director.from_dict(d.get("director", {}))
		park.season.from_dict(d.park.get("season", {}))
		park.rank.from_dict(d.get("rank", {}))
		_play()
		if d.park.has("fresh"):
			hud.map.arrive()
	elif job.has("look"):
		var isle := Game.isle
		Game.reset("free")
		Game.isle = isle
		Game.day_auto = false
		Game.day = 0.2
		_forecourt()
		hud.maker.open(job.look)
	else:
		var isle := Game.isle
		Game.reset(job.mode)
		Game.isle = isle
		Game.difficulty = str(job.get("diff", "normal"))
		Game.park_name = str(job.get("name", "Mein Park"))
		if job.demo:
			if job.has("made"):
				park.from_dict(job.made)
			else:
				demo_park()
				park.crowd.prefill(110)
			park.season.shift = 1 if Game.isle == "home" else 0
			park.desk.level = 2
			park.desk._apply()
			park.desk.use_tips()
		else:
			park.start_layout()
		if job.has("messen"):
			ParkMaker.clear(park)
			ParkMaker.new(park).make({"isle": Game.isle, "size": Park.LANDS, "seed": 1000})
			park.crowd.prefill(Crowd.MOST)
			park.meter = [0, 0, 0, Time.get_ticks_msec()]
			_play()
			return
		_play()
		_welcome(job)


## Auf welcher Insel spielt dieser Auftrag?
func _isle_of(job: Dictionary) -> String:
	if job.has("load"):
		return str(Saves.read().get("isle", "home"))
	if job.has("visit"):
		return Share.isle_of(job.visit)
	return str((job.look if job.has("look") else job).get("isle", "home"))


## Erst das Paket des Landes holen, dann weiter wie gewünscht.
func _fetch(isle: String, job: Dictionary) -> void:
	var d := hud._dim()
	var p := UiKit.panel(UiKit.PAPER, 34, 28)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	d.add_child(p)
	var v := UiKit.col(14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(v)
	var i := UiKit.icon(Isles.T[isle].icon, 92)
	i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(i)
	var t := UiKit.label(Loc.f("Koffer packen für die %s …", Isles.T[isle].name), 25, UiKit.INK, UiKit.bold)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	Lands.fetch(isle, func(ok: bool) -> void:
		if ok:
			_restart(job)
			return
		t.text = "Das hat nicht geklappt. Ist das Internet da?"
		var r := UiKit.row(12)
		r.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(r)
		r.add_child(UiKit.button("Zum Start", "", UiKit.PAPER, func() -> void: _restart({}), Vector2(190, 60), 21))
		r.add_child(UiKit.button("Nochmal", "", UiKit.GREEN, func() -> void:
			d.queue_free()
			_restart(job), Vector2(190, 60), 22)))


func _restart(job: Dictionary) -> void:
	var isle := _isle_of(job)
	if not Lands.have(isle):
		_fetch(isle, job)
		return
	if Game.mode == "visit" and _playing:
		Game.save_game()
	next = job
	Sfx.start()
	get_tree().reload_current_scene()


## Eine Station von Theos Weltreise: neu herrichten oder weiterspielen.
func _travel(job: Dictionary) -> void:
	var isle := Game.isle
	var s := Tour.now
	Game.reset("tour")
	var again := Tour.saved() if job.has("again") else {}
	if not again.is_empty():
		Game.apply(again)
	else:
		Game.money = int(s.money)
		Game.stars = int(s.stars)
		var mine := Saves.read()
		Game.wear(mine.get("look"))
		Game.hero = Hero.clean(mine.get("hero", {}))
	Game.isle = isle
	Game.park_name = str(s.name)
	Game.difficulty = "normal"
	park.tour = Tour.new(park)
	add_child(park.tour)
	if again.is_empty():
		park.tour.build()
	else:
		park.from_dict(again.park)
		park.director.from_dict(again.get("director", {}))
		park.tour.restore(again)
	park.season.shift = 0
	_play()
	hud.tour.arrive()


## Was auf der Reise verdient wurde, kommt im eigenen Park an.
func _unpack() -> void:
	if not park.rank.on():
		return
	var p := Tour.collect()
	if p.coins + p.cards == 0:
		return
	Game.earn(p.coins, "post")
	park.rank.gifts += p.cards
	park.rank.level += p.cards
	hud.tour.remind()
	hud.toast(Loc.f("Von der Reise mitgebracht: %s Münzen%s", [UiKit.num(p.coins), " und ein Geschenk" if p.cards == 1 else Loc.f(" und %d Geschenke", p.cards) if p.cards > 1 else ""]), "ship", 6.0)


func _menu() -> void:
	Game.reset("free")
	Game.day_auto = true
	demo_park()
	park.season.shift = 1
	park.season.update(true)
	park.crowd.prefill(150)
	rig.jump(Vector3(0, 1, 6), 0.4, 0.42, 58.0)
	rig.auto_spin = 0.035
	hud.open_menu()


func _play() -> void:
	_playing = true
	world.set_sign(Game.park_name)
	Web.keep()
	rig.auto_spin = 0.0
	rig.jump(Vector3(0, 0, 21), 0.12, 0.62, 52.0)
	rig.jump(Vector3(0, 0, 16), 0.32, 0.74, 44.0)
	Sfx.start()
	park.director.begin()
	hud.start_game()
	_unpack()


func _welcome(job: Dictionary) -> void:
	if job.demo:
		Game.say.emit("Willkommen! Hier ist schon alles aufgebaut. Tippe eine Bahn an und fahr mit!")
	elif job.mode == "free":
		Game.say.emit("Hallo, ich bin Theo! Hier darfst du alles bauen, was du willst.")
	else:
		hud.tale.begin()


func _process(dt: float) -> void:
	if Look.tick(dt):
		hud.apply_quality()
	if not _playing:
		return
	Lessons.tick(hud, dt)
	_save_t -= dt
	if _save_t <= 0.0:
		_save_t = 25.0
		if tools.tool != BuildTools.TRACK:
			Game.save_game()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_IN]:
		Pc.rest(what == NOTIFICATION_APPLICATION_FOCUS_OUT)
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if _playing and tools.tool != BuildTools.TRACK:
			Game.save_game()


## Musterpark mit allen fünf Fahrgeschäften, auch Hintergrund fürs Menü.
func demo_park() -> void:
	park.start_layout()
	for r: Array in [[10, 20, 29, 30], [6, 34, 30, 31], [6, 7, 14, 31], [6, 33, 14, 15], [19, 20, 14, 30], [32, 33, 14, 31], [19, 20, 7, 13], [4, 35, 7, 8]]:
		for y in range(r[2], r[3] + 1):
			for x in range(r[0], r[1] + 1):
				park.set_path(Vector2i(x, y), true)
	park.paths_changed()
	var put := func(id: String, x: int, y: int, r: int) -> Building: return park.place(id, Vector2i(x, y), r, true)
	put.call("carousel", 8, 32, 2)
	put.call("whale", 25, 32, 2)
	put.call("ferris", 9, 27, 0)
	put.call("frog", 28, 26, 0)
	var co: Coaster = put.call("coaster", 24, 16, 2)
	seed(21)
	co.points = [
		{"p": Vector3(0.8, 12.1, 0.2), "loop": false},
		{"p": Vector3(3.5, 8.8, 7), "loop": false},
		{"p": Vector3(11.5, 11, 10.1), "loop": false},
		{"p": Vector3(19.2, 1.4, 6.5), "loop": true},
		{"p": Vector3(25.2, 7.7, 6.5), "loop": false},
		{"p": Vector3(26.2, 6.5, -0.3), "loop": false},
	]
	co.rebuild()
	if not co.valid():
		co.points = CoasterTrack.magic(co)
		co.rebuild()
	co.finished_track = co.valid()
	park.update_low(co)
	co.price = int(round(Guest.fair_price(co)))
	for e: Array in [["cups", 8, 19, 3], ["bumper", 14, 18, 1], ["jelly", 8, 9, 0], ["ghost", 14, 10, 0], ["slide", 21, 10, 0],
			["game_ducks", 25, 12, 0], ["game_cans", 29, 12, 0], ["game_wheel", 4, 18, 1], ["game_strong", 4, 24, 1],
			["ice", 15, 28, 0], ["drink", 17, 28, 0], ["fries", 23, 28, 0], ["toilet", 25, 28, 0], ["balloon", 21, 32, 2], ["toilet", 33, 13, 0], ["ice", 31, 20, 3], ["popcorn", 13, 32, 2], ["floss", 15, 32, 2], ["info", 17, 32, 2], ["hat", 23, 32, 2], ["donut", 30, 32, 2], ["umbrella", 32, 32, 2],
			["pizza", 34, 17, 1], ["burger", 34, 19, 1], ["slush", 34, 21, 1], ["plush", 34, 23, 1], ["shirt", 34, 25, 1], ["paint", 34, 27, 1], ["atm", 34, 29, 1],
			["pretzel", 21, 21, 1], ["cocoa", 21, 23, 1], ["fruit", 8, 16, 3], ["firstaid", 8, 25, 3], ["toilet", 13, 13, 0]]:
		var r: int = e[3]
		if park.can_place(e[0], Vector2i(e[1], e[2]), r) != "" or not park.is_path(Building.gate_of(Catalog.item(e[0]), Vector2i(e[1], e[2]), r)):
			r = -1
			for k in 4:
				if park.can_place(e[0], Vector2i(e[1], e[2]), k) == "" and park.is_path(Building.gate_of(Catalog.item(e[0]), Vector2i(e[1], e[2]), k)):
					r = k
		if r >= 0:
			put.call(e[0], e[1], e[2], r)
	_forecourt()
	# so viele weitere Bahnen, wie noch an einen Weg passen
	for id: String in ["flume", "raft", "mouse", "cycle", "fun", "octo", "bees", "giraffe", "volcano", "bus", "sled", "washer", "prop", "balloons", "panda", "disco", "space", "splash"]:
		_squeeze(id)
	for id: String in ["game_race", "game_claw", "game_whack", "game_rings"]:
		_squeeze(id)
	for id: String in ["hotel_shroom", "hotel_tent"]:
		_squeeze(id)
	if park.can_place("fountain", Vector2i(17, 26), 0) == "":
		put.call("fountain", 17, 26, 0)
	var kinds := ["flowers", "tree", "palm", "lamp", "hedge", "mushroom", "flag", "bench", "flowers", "gnome", "bin", "lamp", "bench", "picnic", "dino", "speaker", "pine", "mill", "flowers", "tree"]
	for i in 260:
		var c := Vector2i(randi_range(3, 36), randi_range(8, 38))
		var id: String = kinds[i % kinds.size()]
		var near := false
		for d in Park.DIRS:
			near = near or park.is_path(c + d)
		if (near or id in ["tree", "pine", "mushroom"]) and park.can_place(id, c, 0) == "":
			var r := 0
			for k in 4:
				var d: Vector2i = [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)][k]
				if park.is_path(c + d):
					r = k
			put.call(id, c.x, c.y, r)
	for b in park.buildings:
		var l: int = {"carousel": 3, "octo": 3, "ferris": 2, "volcano": 3, "bees": 2, "ice": 3, "drink": 2, "whale": 3, "coaster": 2, "cups": 3, "giraffe": 3, "hat": 2}.get(b.id, 1)
		if l > 1:
			b.set_level(l)
			if b is Ride:
				b.price = int(round(Guest.fair_price(b as Ride)))
	# Müllmonster in Reichweite, damit nicht alles auf dem Weg landet
	for i in Park.N * Park.N:
		if park.path[i]:
			var c := Park.at_ix(i)
			if (c.x * 3 + c.y * 5) % 13 == 0:
				for d in Park.DIRS:
					if park.can_place("bin", c + d, 0) == "":
						put.call("bin", c.x + d.x, c.y + d.y, 0)
						break
	for t: String in ["cleaner", "cleaner", "cleaner", "mechanic", "mechanic", "mascot"]:
		park.staff.hire(t, true)
	randomize()
	# ein bisschen Arbeit für Putzi liegt schon herum
	var ways: Array[Vector2i] = []
	for i in Park.N * Park.N:
		if park.path[i]:
			ways.push_back(Park.at_ix(i))
	for i in 16:
		var c: Vector2i = ways.pick_random()
		park.add_litter(c, Park.pos_of(c) + Vector3(randf_range(-0.6, 0.6), 0.012, randf_range(-0.6, 0.6)), ["cup", "paper", "peel", "cup", "paper", "sick", "pee"][i % 7])


## Vorplatz des Beispielparks: Zufahrt mit Kreisel, Parkplätze auf beiden Seiten, Bus, Hafen und Schmuck.
func _forecourt() -> void:
	var o := park.outside
	o.from_dict({"road": 2 if Outside.side_ok("road") else 0})
	for e: Array in [["bus", 20, 3, 0, 2], ["park", 22, 3, 0, 3], ["park", 24, 3, 0, 1], ["park", 22, 6, 2, 2], ["harbor", 11, 8, 0, 2], ["hangar", 8, 8, 0, 1], ["station", 5, 8, 0, 2],
			["letters", 9, 1, 0, 1], ["fountain", 17, 0, 0, 1], ["statue", 12, 2, 0, 1], ["trees", 19, 1, 0, 1], ["trees", 11, 3, 0, 1], ["trees", 16, 7, 0, 1], ["trees", 20, 7, 0, 1], ["lights", 16, 3, 0, 1], ["lights", 13, 4, 0, 1], ["flags", 16, 4, 1, 1], ["flags", 16, 6, 1, 1], ["bed", 13, 3, 0, 1], ["bed", 13, 6, 0, 1], ["bed", 19, 2, 0, 1]]:
		var c := Vector2i(e[1], e[2])
		if Outside.side_ok(e[0]) and o.fits(e[0], c, e[3]):
			var s := o.build(e[0], c, e[3], e[4], true)
			if s.kind == "park" and s.level > 1:
				s.gate = true
				o._dress(s)
	for s: Outside.Site in o.sites.values():
		if s.cut:
			o.pave(s, true)


func _squeeze(id: String) -> bool:
	# erst der schnelle Blick auf den Weg, die genaue Prüfung ist langsam
	var d := Catalog.item(id)
	for r in 4:
		for y in range(40):
			for x in range(40):
				var o := Vector2i(x, y)
				if park.is_path(Building.gate_of(d, o, r)) and park.can_place(id, o, r) == "":
					park.place(id, o, r, true)
					return true
	return false


## Schon der erste Fingertipp auf einen Knopf zählt, damit später die Knöpfe für Finger da sind.
func _input(e: InputEvent) -> void:
	if Pc.wants_full(e):
		hud.full_screen()
		get_viewport().set_input_as_handled()
		return
	if e is InputEventScreenTouch and (not Game.touch or not e.pressed and get_window().content_scale_size.x == 1280):
		Game.touch = true
		if not e.pressed:
			hud._fit.call_deferred()      # erst nach dem Loslassen, sonst rutscht der Knopf weg
