extends Node3D
## Startpunkt: baut Welt, Park, Kamera und Oberfläche zusammen.

static var next := {}            ## Auftrag für den nächsten Szenenstart

var world := World.new()
var park := Park.new()
var rig := CamRig.new()
var tools := BuildTools.new()
var hud := Hud.new()
var _save_t := 25.0
var _playing := false


func _ready() -> void:
	add_child(world)
	park.world = world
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
	hud.wants_new.connect(func(mode: String, demo: bool) -> void: _restart({"mode": mode, "demo": demo}))
	hud.wants_load.connect(func() -> void: _restart({"load": true}))
	hud.wants_menu.connect(func() -> void: _restart({}))
	hud.apply_quality()
	var job := next
	next = {}
	if job.is_empty():
		_menu()
	elif job.has("load"):
		var d := Game.read_save()
		Game.apply(d)
		park.from_dict(d.park)
		_play()
	else:
		Game.reset(job.mode)
		if job.demo:
			demo_park()
			park.crowd.prefill(70)
		else:
			park.start_layout()
		_play()
		_welcome(job)


func _restart(job: Dictionary) -> void:
	next = job
	Sfx.start()
	get_tree().reload_current_scene()


func _menu() -> void:
	Game.reset("free")
	Game.day_auto = true
	demo_park()
	park.crowd.prefill(110)
	rig.jump(Vector3(0, 1, 6), 0.4, 0.42, 58.0)
	rig.auto_spin = 0.035
	hud.open_menu()


func _play() -> void:
	_playing = true
	rig.auto_spin = 0.0
	rig.jump(Vector3(0, 0, 21), 0.12, 0.62, 52.0)
	rig.jump(Vector3(0, 0, 16), 0.32, 0.74, 44.0)
	Sfx.start()
	hud.start_game()


func _welcome(job: Dictionary) -> void:
	if job.demo:
		Game.say.emit("Willkommen! Hier ist schon alles aufgebaut. Tippe eine Bahn an und fahr mit!")
	elif job.mode == "free":
		Game.say.emit("Hallo, ich bin Bommel! Hier darfst du alles bauen, was du willst.")
	else:
		Game.say.emit("Hallo, ich bin Bommel! Zusammen bauen wir den tollsten Freizeitpark der Welt.")


func _process(dt: float) -> void:
	if not _playing:
		return
	_save_t -= dt
	if _save_t <= 0.0:
		_save_t = 25.0
		if tools.tool != BuildTools.TRACK:
			Game.save_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if _playing and tools.tool != BuildTools.TRACK:
			Game.save_game()


## Musterpark mit allen fünf Fahrgeschäften, auch Hintergrund fürs Menü.
func demo_park() -> void:
	park.start_layout()
	for r: Array in [[10, 20, 29, 30], [6, 34, 30, 31], [6, 7, 14, 31], [6, 33, 14, 15], [19, 20, 14, 30], [32, 33, 14, 31]]:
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
	for e: Array in [["ice", 15, 28, 0], ["drink", 17, 28, 0], ["fries", 23, 28, 0], ["toilet", 25, 28, 0], ["balloon", 21, 32, 2], ["drink", 8, 16, 0], ["toilet", 10, 13, 0], ["ice", 31, 20, 3]]:
		if park.can_place(e[0], Vector2i(e[1], e[2]), e[3]) == "":
			put.call(e[0], e[1], e[2], e[3])
	if park.can_place("fountain", Vector2i(17, 26), 0) == "":
		put.call("fountain", 17, 26, 0)
	var kinds := ["flowers", "tree", "pine", "lamp", "hedge", "mushroom", "flag", "bench", "flowers", "tree", "bin", "lamp"]
	for i in 150:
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
	for t: String in ["cleaner", "cleaner", "mechanic", "mascot"]:
		park.staff.hire(t, true)
	randomize()
