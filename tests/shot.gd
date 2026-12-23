extends Node
## Testfahrer: spielt Szenen ab und macht Bilder. godot res://tests/shot.tscn -- <name>
var main: Node3D
var H := 0.05
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	main = load("res://scenes/main.tscn").instantiate()
	(load("res://scripts/main.gd") as GDScript).set("next", {} if a[0] == "menu" else {"mode": "story" if a[0] == "story" else "free", "demo": a[0] == "demo", "diff": "normal"})
	add_child(main)
	if a.size() > 1:
		await call(a[1])
	get_tree().quit()
func sim(secs: float) -> void:
	# Spielzeit vorspulen, ohne zu zeichnen
	var n := int(secs / H)
	for i in n:
		for b in main.park.buildings: b.tick(H)
		main.park.crowd.tick(H)
		main.park.staff.tick(H)
		main.world._ferry(H)
		main.park.director.advance(H)
		Game.gtime += H
		if i % 10 == 0: Game.check_mission()
func shot(name: String, frames := 4) -> void:
	for i in frames: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/s/%s.png" % name)
	print("shot ", name)
func menu() -> void:
	sim(40); await shot("menu", 6)
func demo() -> void:
	print("Bahnen im Musterpark: ", main.park.buildings.filter(func(b): return b is Ride).map(func(b): return b.id))
	sim(90)
	main.rig.jump(Vector3(0, 0, 8), 0.35, 0.62, 58); await shot("d1", 6)
	main.rig.jump(Vector3(-16, 0, 20), 0.2, 0.42, 24); await shot("d2")
	main.rig.jump(Vector3(8, 0, 8), 0.5, 0.35, 30); await shot("d3")
	Game.day = 0.74; main.rig.jump(Vector3(0, 0, 10), -0.4, 0.5, 48); await shot("d4")
func _process(_d: float) -> void:
	pass

func search() -> void:
	var co: Coaster
	for b in main.park.buildings:
		if b is Coaster: co = b
	co.finished_track = false; main.park.update_low(co)
	var ok := 0; var best := 0.0; var bp := []
	var t0 := Time.get_ticks_msec()
	for i in 60:
		seed(i)
		var p := CoasterTrack.magic(co)
		var t := CoasterTrack.new().build(co.global_transform, p)
		if t.check(main.park, co) == 0:
			ok += 1
			if t.loops > 0 and t.fun > best: best = t.fun; bp = p
	print("magic ok ", ok, "/60 ms ", Time.get_ticks_msec() - t0, " best ", best, " ", bp)
func night() -> void:
	sim(30); Game.day = 0.74
	main.rig.jump(Vector3(-12, 0, 18), 0.2, 0.4, 28); await shot("n1", 5)
	main.world.env.glow_bloom = 0.4; main.world.env.glow_hdr_threshold = 0.3; await shot("n2", 5)

func ui() -> void:
	sim(60)
	main.hud._say_t = 0.01
	main.hud._on_cat("ride"); await shot("u1", 5)
	main.hud._on_cat("deco"); await shot("u2", 5)
	main.tools.set_tool(BuildTools.PLACE, "carousel"); main.tools.cell = Vector2i(12, 20); main.tools._move_ghost(); await shot("u3", 5)
	var co: Coaster; var fe: Ride
	for b in main.park.buildings:
		if b is Coaster: co = b
		if b is FerrisWheel: fe = b
	main.tools.set_tool(BuildTools.NONE); main.hud.show_building(fe); await shot("u4", 12)
	main.hud.show_guest(main.park.crowd.list[5]); await shot("u5", 12)
	main.tools.edit_track(co); main.tools.sel = 2; main.tools._refresh_handles(); await shot("u6", 20)
	main.tools.set_tool(0); main.hud.open_settings(); await shot("u7", 5)
func rides() -> void:
	sim(30)
	for b in main.park.buildings:
		if b is Ride:
			main.hud._enter_ride(b)
			sim(8.0)
			for i in 400:
				sim(0.5)
				if b.state == Ride.RUN and b.run_t > 6.5: break
			main.rig._blend = 1.0
			for i in 3: await get_tree().process_frame
			main.rig._blend = 1.0
			await shot("r_" + b.id, 2)
	main.hud._enter_walk(); main.rig._blend = 1.0; await shot("r_walk", 3)

func say_state(tag: String) -> void:
	print("%-14s Geld %6d  Gaeste %3d  Laune %3d  Sterne %d  Aufgabe %d (%d)  Muell %d" % [tag, Game.money, Game.guests, Game.happiness, Game.stars, Game.mission, Game.progress(), main.park.litter_count()])
func put(id: String, x: int, y: int, r: int) -> Building:
	var e: String = main.park.can_place(id, Vector2i(x, y), r)
	if e != "": print("FEHLER ", id, " ", e); return null
	if not Game.can_pay(Catalog.item(id).cost): print("zu teuer: ", id, " ", Game.money)
	if not Game.is_unlocked(id): print("gesperrt: ", id)
	return main.park.place(id, Vector2i(x, y), r)
func road(x0: int, y0: int, x1: int, y1: int) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			if main.park.can_path(Vector2i(x, y)):
				Game.pay(5); main.park.set_path(Vector2i(x, y), true)
	main.park.paths_changed()
func spot(id: String) -> bool:
	# irgendwo am Weg einen freien Platz suchen
	var d := Catalog.item(id)
	for r in [0, 2, 1, 3]:
		for y in range(1, 39):
			for x in range(1, 39):
				var o := Vector2i(x, y)
				if main.park.count("coaster") == 0 and Game.mode == "story" and id != "coaster" and Rect2i(20, 14, 10, 13).intersects(Rect2i(o, Building.rotated_size(d, r))): continue
				if main.park.can_place(id, o, r) == "" and main.park.is_path(Building.gate_of(d, o, r)):
					main.park.place(id, o, r); return true
	return false
var full := {}
func buy(id: String) -> bool:
	if full.get(id, -9) > main.park.director.day_no - 3: return false
	if main.park.director.day_no >= 6 and main.park.count_kinds("ride") >= 9: return false   # ab hier sparen
	if not Game.is_unlocked(id) or Game.money < int(Catalog.item(id).cost) + 500: return false
	if spot(id): return true
	full[id] = main.park.director.day_no
	return false
func bot() -> void:
	# spielt wie ein halbwegs vernuenftiges Kind
	var pk: Park = main.park
	if pk.count("coaster") == 0 and Game.is_unlocked("coaster") and Game.money > 6500 and spot("coaster"):
		var co: Coaster = pk.buildings[-1]
		co.points = CoasterTrack.magic(co); co.rebuild(); co.finished_track = co.valid(); pk.update_low(co); Game.pay(int(co.track.length * 6)); co.price = int(Guest.fair_price(co))
		if not co.valid(): pk.remove(co)
		return
	if pk.count("coaster") == 0 and Game.is_unlocked("coaster") and Game.money < 6500 and pk.count_kinds("ride") > 3: return
	for id in ["carousel", "drink", "ice", "toilet", "whale", "slide", "info", "ferris", "frog", "cups", "game_ducks", "game_cans", "bumper", "jelly", "ghost"] + Catalog.ids("ride").filter(func(k): return k != "coaster") + Catalog.ids("shop") + Catalog.ids("game"):
		if pk.count(id) == 0 and buy(id): return
	for t in ["cleaner", "mechanic", "cleaner", "mechanic", "mascot", "cleaner", "mechanic"]:
		var want := ["cleaner", "mechanic", "mascot"].map(func(x): return pk.staff.count(x))
		if pk.staff.list.size() < pk.count_cat("ride") + 1 and Game.is_unlocked(t) and Game.money > 1500 and pk.staff.count(t) <= pk.staff.list.size() / 3: pk.staff.hire(t); return
	if pk.count_cat("deco") < 20 + pk.director.day_no * 4 and Game.money > 800:
		for i in 5:
			for k in 60:
				var c := Vector2i(randi_range(8, 32), randi_range(8, 38)); var near := false
				for d in Park.DIRS: near = near or pk.is_path(c + d)
				if near and pk.can_place("flowers", c, 0) == "": pk.place("flowers", c, 0); break
		return
	# spart auf den billigsten Bahn-Umbau
	var best: Building = null
	for b in pk.buildings:
		if b is Ride and b.level < 3 and (best == null or b.upgrade_cost() < best.upgrade_cost()): best = b
	if best and Game.money > best.upgrade_cost() + 1500:
		var of: float = Guest.fair_price(best); Game.pay(best.upgrade_cost()); best.set_level(best.level + 1)
		best.price = clampi(int(round(best.price * Guest.fair_price(best) / of)), 0, 40); Game.count_stat("upgrades")
		print("   Umbau ", best.title(), " neuer Preis ", best.price)
func story() -> void:
	H = 0.1
	seed(5)
	for id in ["snacks", "rides", "wins", "photos", "trash", "bumps"]: Game.stats[id] = 99
	Game.toast.connect(func(t, _i): if "Tagesziel" in t: print("  ", t))
	Game.say.connect(func(t): if "Penibel gibt" in t or "Trudel" in t: print("  ", t))
	main.park.director.day_over.connect(func(r):
		print("Tag %2d  Schwere %.2f  Einnahmen %5d  Kosten %5d  Gaeste %3d  Laune %2d  Ziel %s  Note %d  Kasse %6d  Sterne %2d  Bahnen %d Buden %d kaputt %d Muell %d" % [r.day, main.park.director.level(), r.earn, r.costs, Game.guests, r.mood, r.goal, r.grade, Game.money, Game.stars, main.park.count_kinds("ride"), main.park.count_kinds("shop"), main.park.buildings.filter(func(b): return b is Ride and b.state == 3).size(), main.park.litter_count()]))
	road(10, 13, 30, 14); road(10, 15, 11, 28); road(29, 15, 30, 28); road(12, 27, 14, 28); road(25, 27, 28, 28); road(19, 15, 20, 28); road(19, 7, 20, 12); road(4, 7, 35, 8)
	Game.money = 8000; Game.stats["days"] = 1
	var days := int(OS.get_cmdline_user_args()[2]) if OS.get_cmdline_user_args().size() > 2 else 15
	while main.park.director.day_no <= days:
		sim(7.0); bot()
	for b in main.park.buildings:
		if b.def.cat != "deco": print("  %-12s L%d Gaeste %5d Geld %6d" % [b.id, b.level, b.visits, b.income])
	var n: int = main.park.buildings.size(); var m := Game.money
	print("gespeichert ", Game.save_game())
	main.queue_free(); await get_tree().process_frame; await get_tree().process_frame
	(load("res://scripts/main.gd") as GDScript).set("next", {"load": true})
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	print("geladen: ", main.park.buildings.size() == n, " ", Game.money == m, " Tag ", main.park.director.day_no, " Stufen ", main.park.buildings.filter(func(b): return b.level > 1).size())
	sim(60)
	DirAccess.remove_absolute(Game.SAVE)

func magicmany() -> void:
	# Zauberstab in zufaelligen, zugebauten Parks
	var ok := 0; var n := 0; var t := 0; var worst := 0
	for i in 60:
		seed(i)
		var r := randi() % 4
		var o := Vector2i(randi_range(6, 28), randi_range(6, 28))
		if main.park.can_place("coaster", o, r) != "": continue
		var co: Coaster = main.park.place("coaster", o, r, true)
		n += 1
		var t0 := Time.get_ticks_msec()
		co.points = CoasterTrack.magic(co); co.rebuild()
		t0 = Time.get_ticks_msec() - t0; t += t0; worst = maxi(worst, t0)
		if co.valid(): ok += 1
		main.park.remove(co)
	print("Zauberstab: %d von %d, im Schnitt %d ms, max %d" % [ok, n, t / maxi(n, 1), worst])

func perf() -> void:
	sim(60)
	var tri := func(tag: String) -> void:
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		print("  %-26s %5d k  %4d Aufrufe" % [tag, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	main.rig.jump(Vector3(0,0,8), 0.35, 0.62, 58.0)
	await tri.call("alles")
	for th in [2.0, 4.0]:
		get_viewport().mesh_lod_threshold = th; await tri.call("LOD-Schwelle %.0f" % th)
	get_viewport().mesh_lod_threshold = 1.0
	for b in main.park.buildings: if b is Ride: b.visible = false
	await tri.call("ohne Bahnen")
	main.park.crowd.visible = false; await tri.call("auch ohne Leute"); main.park.crowd.visible = true
	for b in main.park.buildings: b.visible = true
	for v in [[Vector3(0,0,8), 0.35, 0.62, 58.0], [Vector3(0,0,16), 0.32, 0.74, 44.0], [Vector3(0,0,0), 0.3, 0.3, 100.0]]:
		main.rig.jump(v[0], v[1], v[2], v[3])
		for i in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		print("Zeichenaufrufe %d  Dreiecke %d k" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	var t := Time.get_ticks_usec(); sim(5.0); print("Simulation je 50-ms-Schritt: %.2f ms bei %d Gaesten" % [(Time.get_ticks_usec() - t) / 100000.0, main.park.crowd.list.size()])
	t = Time.get_ticks_usec()
	for i in 100: main.park.crowd.draw()
	print("Zeichnen vorbereiten: %.2f ms" % ((Time.get_ticks_usec() - t) / 100000.0))

func click(p: Vector2, drag := Vector2.ZERO, btn := MOUSE_BUTTON_LEFT) -> void:
	# echte Eingabe-Ereignisse in Fensterkoordinaten
	var m := InputEventMouseMotion.new(); m.position = p; m.global_position = p; Input.parse_input_event(m)
	await get_tree().process_frame
	for down in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = btn; e.pressed = down
		e.position = p if down else p + drag; e.global_position = e.position; Input.parse_input_event(e)
		await get_tree().process_frame
		if down and drag != Vector2.ZERO:
			for i in 6:
				var d := InputEventMouseMotion.new(); d.position = p + drag * (i + 1) / 6.0; d.relative = drag / 6.0; d.button_mask = MOUSE_BUTTON_MASK_LEFT; Input.parse_input_event(d)
				await get_tree().process_frame
	await get_tree().process_frame
func at(c: Vector2i) -> Vector2:
	return main.rig.cam.unproject_position(Park.pos_of(c))
func input() -> void:
	main.hud.start_game()
	for i in 30: await get_tree().process_frame
	var t: BuildTools = main.tools; var pk: Park = main.park
	main.hud._pick_card("carousel"); await click(at(Vector2i(14, 28)))
	print("Karussell per Klick: ", pk.count("carousel"), " angeschlossen: ", pk.count("carousel") > 0 and pk.connected(pk.buildings[-1])); await shot("i1", 8)
	main.hud._on_cat("path"); await click(at(Vector2i(24, 30)), at(Vector2i(28, 24)) - at(Vector2i(24, 30)))
	print("Weg gezogen: ", pk.is_path(Vector2i(28, 24)))
	t.set_tool(0)
	main.hud._pick_card("coaster"); await click(at(Vector2i(24, 21))); print("Raupe: ", pk.count("coaster"), " Werkzeug ", t.tool)
	for c in [Vector2i(30, 16), Vector2i(26, 12)]: await click(at(c))
	main.tools.track_height(1); main.tools.track_height(1); main.tools.track_height(1)
	await click(at(Vector2i(20, 11))); t.track_loop(); await click(at(Vector2i(15, 15)))
	print("Punkte: ", t.coaster.points.size(), " gueltig: ", t.coaster.valid(), " schlecht ", t.coaster.track.bad_count, " Loop ", t.coaster.track.loops); await shot("i2", 6)
	t.track_undo(); await get_tree().process_frame; await get_tree().process_frame; print("nach Zurueck: ", t.coaster.points.size())
	t.track_magic(); await get_tree().process_frame; await get_tree().process_frame; t.finish_track(); print("fertig, Werkzeug ", t.tool, " offen: ", pk.count_open("coaster")); await shot("i3", 10)
	sim(30); var before: int = pk.buildings.size()
	main.hud.show_building(null); await click(main.rig.cam.unproject_position(pk.buildings[-1].position + Vector3.UP * 3))
	print("angetippt: ", main.hud._info_b)
	Fx.fireworks(pk, 6, main.rig.focus); Game.day = 0.74
	for i in 26: await get_tree().process_frame
	await shot("i4", 2)
func boom() -> void:
	sim(40); Game.day = 0.74; main.hud._say_t = 0.01
	main.rig.jump(Vector3(0, 0, 8), 0.35, 0.5, 52)
	for i in 6: await get_tree().process_frame
	for i in 5: Fx.burst(main.park, Vector3(-14 + i * 8, 12 + i % 2 * 5, 4 - i % 3 * 6), "firework")
	main.park.crowd.cheer_all()
	for i in 3: await get_tree().process_frame
	await shot("boom", 2)

func minis() -> void:
	main.hud._enter_walk()
	for k in ["game_ducks", "game_cans", "game_strong"]:
		var s := Shop.new(); s.id = k; main.hud._start_mini(s); await shot("m_" + k, 4); main.hud._mini.queue_free(); main.hud._mini = null; s.free()
func gast() -> void:
	H = 0.05
	print("Bahnen ", main.park.count_kinds("ride"), " Buden ", main.park.count_kinds("shop"), " Spiele ", main.park.count_kinds("game"))
	sim(40); main.hud._say_t = 0.01
	main.rig.jump(Vector3(-6, 0, 2), 0.3, 0.75, 66); await shot("g0", 6)
	main.rig.focus = Vector3(0, 0, 21); main.hud._enter_walk(); main.rig._blend = 1.0
	for i in 5: await get_tree().process_frame
	var p: PlayerGuest = main.rig.player
	var near := func(id: String) -> Building:
		for b in main.park.buildings:
			if b.id == id:
				p.pos = Park.pos_of(b.gate()); p.cell = b.gate(); p.state = Guest.FREE
				return b
		print("FEHLT ", id); return null
	var act := func(t: String) -> bool:
		for a in p.actions():
			if t in a.text: a["do"].call(); return true
		print("KEINE AKTION ", t, " in ", p.actions().map(func(x): return x.text)); return false
	near.call("floss"); main.hud._refresh_guest(); act.call("Zuckerwatte"); print("Hand ", p.held, " Geld ", p.money)
	main.rig.walk_yaw = 0.6; p.yaw = 2.0; await shot("g1", 6)
	p.held_t = 0.05; await get_tree().process_frame; sim(0.2); print("Muell in Hand ", p.trash_hand)
	near.call("toilet"); act.call("Klo")
	near.call("hat"); act.call("Hutladen"); near.call("paint"); p.money = 80; act.call("Schmink"); near.call("plush"); act.call("Kuschel")
	p.state = Guest.FREE; p.do_emote(8, 5.0); main.rig.walk_yaw = 0.0; await shot("g2", 6)
	for id in ["bumper", "jelly", "cups", "slide", "ghost"]:
		p.money = 90
		var r: Ride = near.call(id); act.call("Anstellen"); sim(0.3); if p.ride and p.ride.queue.find(p) > 0: act.call("Chef-Pass")
		for i in 900:
			sim(0.1)
			if p.state == Guest.RIDE and r.state == Ride.RUN and r.run_t > {"slide": 5.0, "ghost": 8.5}.get(id, 7.0): break
		print(id, " Zustand ", p.state, " faehrt ", r.run_t)
		await shot("gr_" + id, 3)
		for i in 900:
			sim(0.1)
			if p.state == Guest.FREE: break
		print("  wieder frei: ", p.state == Guest.FREE)
	print("Stempel ", Game.stamps.keys(), " Statistik ", Game.stats)
	var s: Shop = near.call("game_ducks"); act.call("Spielen")
	for i in 3: await get_tree().process_frame
	main.hud._mini._score = 4; await shot("m_ducks", 4)
	for k in ["game_cans", "game_wheel", "game_strong"]:
		main.hud._mini.queue_free(); main.hud._mini = null; p.money = 50
		near.call(k); act.call("Spielen"); main.hud._mini.press(Vector2(640, 380)); await shot("m_" + k, 3)
	main.hud._mini.queue_free(); main.hud._mini = null
	near.call("info"); p.do_emote(9); main.rig.walk_yaw = 2.4; await get_tree().process_frame
	await main.hud._photo(); await shot("g3", 3)
	main.hud.open_book("stamps"); await shot("g4", 3); main.hud.open_book("photos"); await shot("g5", 3); main.hud.open_book("look"); await shot("g6", 5)
	main.hud._book.queue_free(); main.hud._book = null
	main.park.director._set_weather("rain"); main.park.director._weather_t = 60; p.umbrella = true; for i in 40: main.world._wet = 1.0
	for i in 12: await get_tree().process_frame
	await shot("g7", 3)
	main.hud.leave_special(); main.rig._blend = 1.0; main.rig.jump(Vector3(0, 0, 20), 0.2, 0.5, 34); main.hud.open_day(); await shot("g8", 6); main.hud._close_day()
	main.hud._on_cat("shop"); await shot("g9", 5)
	for i in 6: main.park.director.t = Director.DAY; sim(0.1)
	await shot("g10", 6)

func mobil() -> void:
	Game.touch = true
	sim(20); main.hud._fit(); main.hud._say_t = 0.01; await shot("h0", 6)
	main.hud._on_cat("ride"); await shot("h1", 6); main.hud.close_tray()
	main.hud._enter_walk(); main.rig._blend = 1.0; main.rig.stick = Vector2(0, 1)
	var z: float = main.rig.player.pos.z
	for i in 8: await get_tree().process_frame
	print("gelaufen: ", z - main.rig.player.pos.z); await shot("h2", 4)
	main.rig.stick = Vector2.ZERO; main.hud.open_book("stamps"); await shot("h3", 4)

const NEW := ["flume", "raft", "splash", "mouse", "train", "cycle", "sled", "octo", "disco", "balloons", "bees", "space", "panda", "prop", "volcano", "giraffe", "washer", "rollpizza", "bus", "fun"]
func neue() -> void:
	# jede neue Bahn einzeln aufstellen, mit Kindern füllen, zwei Bilder von außen und eins von innen
	main.hud.root.visible = false
	var pick := OS.get_cmdline_user_args().slice(2)
	for id in (NEW if pick.is_empty() else pick):
		var pk: Park = main.park
		for b in pk.buildings.duplicate(): pk.remove(b, false)
		pk.crowd.list.clear()
		road(4, 22, 35, 23)
		var d := Catalog.item(id)
		var r: Ride = pk.place(id, Vector2i(20 - d.w / 2, 22 - d.d), 0, true)
		var fill := func():
			for i in r.riders.size():
				if r.riders[i] == null:
					var g: Guest = pk.crowd.spawn(); r.riders[i] = g; g.board(r, i)
		fill.call(); sim(2.0)
		var c := r.position + Vector3(0, float(d.h) * 0.42, -0.5)
		var di: float = maxf(d.w * 2.6, d.h * 1.9) + 5.0
		main.rig.jump(c, 0.45, 0.42, di)
		await shot("w_%s_0" % id, 3)
		for i in 600:
			sim(0.05)
			if r.state == Ride.RUN and r.run_t > {"flume": 13.2, "mouse": 11.0, "space": 10.0, "panda": 9.8, "volcano": 3.5, "fun": 17.0, "train": 11.0, "washer": 7.5, "giraffe": 10.0}.get(id, 7.6): break
		await shot("w_%s_1" % id, 3)
		main.rig.start_ride(r); r.player_seat = -1; main.rig.seat = 1 if r.seats.size() > 1 else 0; r.player_seat = main.rig.seat; main.rig._blend = 1.0
		await shot("w_%s_2" % id, 3)
		main.rig.stop_special(); main.rig._blend = 1.0

func pruef() -> void:
	# 3 volle Fahrten je Bahn: Dauer, größte Sitz-Geschwindigkeit, Sitze unter dem Boden, alle wieder draußen
	H = 0.05
	var only := OS.get_cmdline_user_args().slice(2)
	for id in (Catalog.ids("ride") if only.is_empty() else only):
		if id == "coaster": continue
		var pk: Park = main.park
		for b in pk.buildings.duplicate(): pk.remove(b, false)
		pk.crowd.list.clear()
		road(4, 22, 35, 23)
		var d := Catalog.item(id)
		var r: Ride = pk.place(id, Vector2i(20 - d.w / 2, 22 - d.d), 0, true)
		var out := 0; var tmax := 0.0; var vmax := 0.0; var low := 9.0; var side := 0.0; var amax := 0.0
		for lap in 3:
			for i in r.riders.size():
				var g: Guest = pk.crowd.spawn(); r.riders[i] = g; g.board(r, i)
			var last := []; var lv := []
			var ran := false
			for n in 4000:
				r.tick(H); pk.crowd.tick(H); Game.gtime += H
				if r.state == Ride.RUN:
					ran = true; tmax = maxf(tmax, r.run_t)
					for i in r.seats.size():
						var p := r.seat_transform(i).origin
						low = minf(low, p.y)
						var l := r.to_local(p); side = maxf(side, maxf(absf(l.x) - d.w, maxf(l.z - d.d, -d.d - l.z)))
						if last.size() > i:
							var v: float = p.distance_to(last[i]) / H
							vmax = maxf(vmax, v)
							if lv.size() > i: amax = maxf(amax, absf(v - lv[i]) / H)
							if lv.size() > i: lv[i] = v
							else: lv.push_back(v)
							last[i] = p
						else: last.push_back(p)
				elif ran and r.rider_count() == 0: break
				if r.state == Ride.BROKEN: r.repair()
			out += int(r.rider_count() == 0 and ran)
		print("%-10s Plaetze %2d  Fahrten ok %d/3  Dauer %5.1f s  max %4.1f m/s  Ruck %5.0f  tiefster Sitz %5.2f  Ueberstand %5.2f" % [id, r.seats.size(), out, tmax, vmax, amax, low, side])

func kasten() -> void:
	sim(5); main.hud._say_t = 0.01
	for g in Catalog.RIDE_GROUPS:
		main.hud._groups["ride"] = g; main.hud.open_tray("ride"); await shot("k_" + g, 4)
	main.hud._enter_walk(); main.rig._blend = 1.0
	for id in Catalog.ids("ride"): Game.stamps[id] = true
	main.hud.open_book("stamps"); await shot("k_book", 4)

func mitfahr() -> void:
	# als Besucher in jede neue Bahn: anstellen, fahren, steuern, wieder raus, Stempel
	H = 0.05
	sim(5); main.hud._say_t = 0.01
	main.hud._enter_walk(); main.rig._blend = 1.0
	await get_tree().process_frame
	var p: PlayerGuest = main.rig.player
	var a2 := OS.get_cmdline_user_args(); var lvl := int(a2[2]) if a2.size() > 2 else 1
	for id in (NEW if lvl == 1 else Catalog.ids("ride").filter(func(k): return k != "coaster")):
		var pk: Park = main.park
		for b in pk.buildings.duplicate(): pk.remove(b, false)
		road(4, 22, 35, 23)
		var d := Catalog.item(id)
		var r: Ride = pk.place(id, Vector2i(20 - d.w / 2, 22 - d.d), 0, true)
		r.set_level(lvl); r.price = int(round(Guest.fair_price(r)))
		p.money = 90; p.pos = Park.pos_of(r.gate()); p.cell = r.gate(); p.state = Guest.FREE
		var did := false
		for a in p.actions():
			if "Anstellen" in a.text: a["do"].call(); did = true; break
		var hi := -9.0; var lo := 9.0; var ran := 0.0; var seat0 := -1
		for i in 3000:
			main.rig.stick = Vector2(0.0, 1.0)
			if p.state == Guest.RIDE: r.drive = Vector2(1.0, 1.0); seat0 = p.seat
			sim(H)
			if lvl > 1 and p.state == Guest.RIDE and i % 40 == 0:
				var ac: Dictionary = p.actions()[0]
				if "TURBO" in ac.text: ac["do"].call()
			if p.state == Guest.RIDE:
				ran = maxf(ran, r.run_t); hi = maxf(hi, p.ride.seat_transform(p.seat).origin.y)
			if ran > 0.0 and p.state == Guest.FREE: break
		print("%-10s angestellt %s gefahren %5.1f s  hoch %4.1f  frei %s  Stempel %s  Turbo %s  Hinweis: %s  Treffer %s" % [id, did, ran, hi, p.state == Guest.FREE, Game.stamps.has(id), Game.stats.get("turbo", 0), r.steer, Game.stats.get("targets", 0)])

func randzauber() -> void:
	# Zauberstab dort, wo der Bot baut: erster freier Platz am Weg, leerer Park
	road(10, 13, 30, 14); road(10, 15, 11, 28); road(29, 15, 30, 28); road(12, 27, 14, 28); road(25, 27, 28, 28); road(19, 15, 20, 28); road(19, 7, 20, 12); road(4, 7, 35, 8)
	var bad := {}; var n := 0
	for r in 4:
		for y in range(1, 39, 2):
			for x in range(1, 39, 2):
				var o := Vector2i(x, y)
				if main.park.can_place("coaster", o, r) != "" or not main.park.is_path(Building.gate_of(Catalog.item("coaster"), o, r)): continue
				var co: Coaster = main.park.place("coaster", o, r, true)
				co.points = CoasterTrack.magic(co); co.rebuild(); n += 1
				if not co.valid(): bad["%s r%d" % [o, r]] = co.track.bad_count
				main.park.remove(co)
	print("Plaetze ", n, " misslungen ", bad.size(), " ", bad)

func stufen() -> void:
	# jede Bahn auf Stufe 1, 2, 3: Tempo, Sprünge zwischen zwei Schritten, tiefster und höchster Kopf
	H = 1.0 / 60.0
	var only := OS.get_cmdline_user_args().slice(2)
	for id in (Catalog.ids("ride") if only.is_empty() else only):
		if id == "coaster": continue
		for lv in [1, 2, 3]:
			var pk: Park = main.park
			for b in pk.buildings.duplicate(): pk.remove(b, false)
			pk.crowd.list.clear()
			road(4, 22, 35, 23)
			var d := Catalog.item(id)
			var r: Ride = pk.place(id, Vector2i(20 - d.w / 2, 22 - d.d), 0, true)
			r.set_level(lv)
			Game.day = 0.3
			for i in r.riders.size():
				var g: Guest = pk.crowd.spawn(); r.riders[i] = g; g.board(r, i)
			var last := []; var tilt := 0.0; var vy := 0.0; var acc := 0.0; var lv3 := []; var vmax := 0.0; var vs := 0.0; var cnt := 0; var low := 99.0; var hi := -9.0; var jump := 0.0; var jt := 0.0; var ran := false; var dur := 0.0; var flip := 0; var was := []
			for n in 9000:
				r.tick(H); pk.crowd.tick(H); Game.gtime += H
				if r.state == Ride.RUN: ran = true; dur = r.run_t
				if ran:
					for i in r.seats.size():
						var x := r.seat_transform(i); var p := x.origin; var head := x * Vector3(0, 0.95, 0)
						low = minf(low, minf(p.y, head.y)); hi = maxf(hi, p.y)
						tilt = maxf(tilt, acos(clampf(x.basis.y.normalized().y, -1.0, 1.0)))
						if last.size() > i:
							vy = maxf(vy, absf(p.y - last[i].y) / H)
							var v: float = p.distance_to(last[i]) / H
							if v > vmax: vmax = v
							if v * H > jump: jump = v * H; jt = r.run_t
							if r.state == Ride.RUN: vs += v; cnt += 1
							last[i] = p
							var u := x.basis.y.y < -0.3
							if u and not was[i]: flip += 1
							was[i] = u
						else: last.push_back(p); was.push_back(false)
				if ran and r.state == Ride.LOAD: break
				if ran and r.state == Ride.BROKEN: break
			print("%-10s L%d  %5.1f s  Tempo Schnitt %4.1f max %5.1f  Kopf tief %5.2f  hoch %5.1f  Neigung %3.0f°  hoch/runter %4.1f m/s  Überkopf %4.1f %s" % [id, lv, dur, vs / maxf(1, cnt), vmax, low, hi, rad_to_deg(tilt), vy, float(flip) / r.seats.size(), "" if jump < 0.42 else "SPRUNG %.2f m bei %.1f s" % [jump, jt]])

const PEAK := {"whale": 13.0, "panda": 12.0, "rollpizza": 11.4, "space": 12.0, "volcano": 3.2, "flume": 8.2, "raft": 8.0, "train": 14.0, "cycle": 9.0, "mouse": 9.0, "slide": 8.9, "fun": 16.8, "giraffe": 8.0, "ghost": 11.0, "octo": 8.0, "bus": 6.2, "bumper": 10.0, "frog": 7.5}
func stufenbild() -> void:
	main.hud.root.visible = false
	var pick := OS.get_cmdline_user_args().slice(2)
	for id in pick:
		for lv in [1, 2, 3]:
			var pk: Park = main.park
			for b in pk.buildings.duplicate(): pk.remove(b, false)
			pk.crowd.list.clear()
			road(4, 22, 35, 23)
			var d := Catalog.item(id)
			var r: Building = pk.place(id, Vector2i(20 - d.w / 2, 22 - d.d), 0, true)
			r.set_level(lv)
			Game.day = 0.3
			var c := r.position + Vector3(0, minf(5.0, float(d.h) * 0.5), -0.5)
			main.rig.jump(c, 0.4, 0.3, maxf(d.w * 2.9, d.h * 2.1) + 6.0)
			if r is Ride:
				for i in r.riders.size():
					var g: Guest = pk.crowd.spawn(); r.riders[i] = g; g.board(r, i)
				var peak: float = PEAK.get(id, 7.6)
				for n in 1500:
					sim(0.05)
					if r.state == Ride.RUN and r.run_t >= peak: break
			else: sim(0.1)
			for f in 6:
				await get_tree().process_frame
				sim(0.02)
			await shot("v_%s_%d" % [id, lv], 2)

func umbau() -> void:
	# Umbau-Dialog, Umbau-Show, Buden, Mitfahren mit Turbo als Besucher und als Chef
	sim(20); main.hud._say_t = 0.01
	var pk: Park = main.park
	var by := func(id: String) -> Building:
		for b in pk.buildings: if b.id == id: return b
		return null
	var j: Building = by.call("jelly"); var old: int = j.price
	main.hud.show_building(j); main.hud._ask_upgrade(j); await shot("x_dialog", 14)
	main.hud._confirm.queue_free(); main.hud._confirm = null
	for n in 2:
		main.hud._upgrade(j)
		for i in 90:
			await get_tree().process_frame
			if j.level == n + 2: break
		if n == 1: await shot("x_show", 3)
		for i in 40: await get_tree().process_frame
	print("Quallenflieger Stufe ", j.level, " Preis ", old, " -> ", j.price, " Groesse ", j.scale)
	main.rig.jump(Vector3(4, 0, 12), 0.5, 0.35, 26); await shot("x_buden", 6)
	main.rig.jump(Vector3(0, 0, 4), 0.35, 0.55, 60); await shot("x_park", 6)
	main.hud._enter_walk(); main.rig._blend = 1.0
	await get_tree().process_frame
	var p: PlayerGuest = main.rig.player
	for id in ["whale", "volcano", "jelly", "bees"]:
		var r: Ride = by.call(id)
		r.set_level(3)
		p.money = 90; p.pos = Park.pos_of(r.gate()); p.cell = r.gate(); p.state = Guest.FREE; p.ride = null
		for a in p.actions(): if "Anstellen" in a.text: a["do"].call(); break
		sim(0.3)
		if p.ride and p.ride.queue.find(p) > 0: p._chef_pass()
		var pressed := false
		for i in 3000:
			sim(0.05)
			if p.state == Guest.RIDE and r.state == Ride.RUN and r.run_t > {"whale": 9.0, "volcano": 3.4, "jelly": 7.0, "bees": 6.0}[id]:
				if not pressed:
					for a in p.actions(): if "TURBO" in a.text: a["do"].call(); pressed = true
				break
		sim(0.8); main.rig._blend = 1.0
		for i in 14: await get_tree().process_frame
		print(id, " Turbo gedrückt ", pressed, " Schub ", r.turbo, " Tempo ", r.speed, " Hinweis ", r.steer)
		await shot("x_mit_" + id, 2)
		for i in 2000:
			sim(0.05)
			if p.state == Guest.FREE: break
	print("Statistik ", Game.stats)
	main.hud.leave_special()
	var co: Coaster = by.call("coaster"); co.set_level(3); co.evacuate()
	for i in co.riders.size():
		var g: Guest = pk.crowd.spawn(); co.riders[i] = g; g.board(co, i)
	var vm := 0.0; var ran := false; var js := 0.0; var lp := Vector3.INF
	for i in 12000:
		co.tick(1.0 / 60.0); pk.crowd.tick(1.0 / 60.0)
		if co.state == Ride.RUN:
			ran = true
			var q := co.seat_transform(0).origin
			if lp != Vector3.INF: vm = maxf(vm, q.distance_to(lp) * 60.0)
			lp = q
			if i % 20 == 0 and co.run_t > 13.0 and js == 0.0:
				js = 1.0; main.rig._blend = 1.0; var x := co._train[0].global_position; main.rig.jump(x, 0.5, 0.3, 17); await shot("x_raupe", 2)
		elif ran: break
	print("Raupe Mega: Fahrt ", co.run_t, " s, max ", vm, " m/s, Strecke ", co.track.length)

func raupe() -> void:
	var co: Coaster
	for b in main.park.buildings: if b is Coaster: co = b
	for lv in [1, 2, 3]:
		co.set_level(lv); co.state = Ride.LOAD; co.evacuate()
		for i in co.riders.size():
			var g: Guest = main.park.crowd.spawn(); co.riders[i] = g; g.board(co, i)
		var lp := Vector3.INF; var worst := 0.0; var at_t := 0.0; var at_s := 0.0; var n := 0; var ran := false
		for i in 20000:
			co.tick(1.0 / 60.0); main.park.crowd.tick(1.0 / 60.0)
			if co.state == Ride.RUN:
				ran = true
				var q := co.seat_transform(0).origin
				if lp != Vector3.INF and q.distance_to(lp) > worst: worst = q.distance_to(lp); at_t = co.run_t; at_s = co.s
				lp = q
			elif ran: break
		print("Raupe Stufe ", lv, " Dauer ", co.run_t, " schnellster Schritt ", worst * 60.0, " m/s bei ", at_t, " s=", at_s, " Laenge ", co.track.length)

func zeit() -> void:
	sim(30)
	var o := {}
	for k in 200:
		for b in main.park.buildings:
			var t := Time.get_ticks_usec(); b.tick(0.05); o[b.id] = o.get(b.id, 0) + Time.get_ticks_usec() - t
		var t2 := Time.get_ticks_usec(); main.park.crowd.tick(0.05); o["LEUTE"] = o.get("LEUTE", 0) + Time.get_ticks_usec() - t2
		Game.gtime += 0.05
	var l := o.keys(); l.sort_custom(func(a, b): return o[a] > o[b])
	for id in l.slice(0, 12): print("%-10s %.3f ms" % [id, o[id] / 200000.0])

func ruhig() -> void:
	# Wie ruhig ist die Mitfahr-Kamera? Drehung pro Sekunde, Rollen, senkrechtes Tempo, je Bahn auf Mega
	H = 1.0 / 60.0
	var only := OS.get_cmdline_user_args().slice(2)
	for id in (Catalog.ids("ride") if only.is_empty() else only):
		var pk: Park = main.park
		for b in pk.buildings.duplicate(): pk.remove(b, false)
		pk.crowd.list.clear()
		road(4, 22, 35, 23)
		var d := Catalog.item(id)
		var r: Ride = pk.place(id, Vector2i(20 - d.w / 2, 22 - d.d), 0, true)
		if r is Coaster:
			r.points = CoasterTrack.magic(r); r.rebuild(); r.finished_track = true
		r.set_level(3)
		main.rig.start_ride(r); main.rig._blend = 1.0
		var g0: Guest = pk.crowd.spawn(); var si := r._next_free(); r.riders[si] = g0; g0.board(r, si)
		var last := Transform3D.IDENTITY; var turn := 0.0; var roll := 0.0; var vy := 0.0; var v := 0.0; var n := 0; var st := 0.0
		for k in 9000:
			r.tick(H); pk.crowd.tick(H); Game.gtime += H; main.rig._process(H)
			if r.state != Ride.RUN:
				if n > 60: break
				continue
			var x: Transform3D = main.rig.cam.global_transform; n += 1
			if n > 1:
				var w := x.basis.get_rotation_quaternion().angle_to(last.basis.get_rotation_quaternion()) / H
				turn = maxf(turn, w); st += w
				roll = maxf(roll, absf(x.basis.x.y)); vy = maxf(vy, absf(x.origin.y - last.origin.y) / H); v = maxf(v, x.origin.distance_to(last.origin) / H)
			last = x
		main.rig.stop_special()
		print("%-10s %4.1f s  Kamera dreht max %3.0f Grad/s, Schnitt %3.0f  Rollen %.2f  Tempo max %4.1f  hoch/runter max %4.1f" % [id, n * H, rad_to_deg(turn), rad_to_deg(st / maxi(1, n)), roll, v, vy])
