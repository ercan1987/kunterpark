extends Node
## Testfahrer: spielt Szenen ab und macht Bilder. godot res://tests/shot.tscn -- <name>
var main: Node3D
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	main = load("res://scenes/main.tscn").instantiate()
	(load("res://scripts/main.gd") as GDScript).set("next", {} if a[0] == "menu" else {"mode": "story" if a[0] == "story" else "free", "demo": a[0] == "demo"})
	add_child(main)
	if a.size() > 1:
		await call(a[1])
	get_tree().quit()
func sim(secs: float) -> void:
	# Spielzeit vorspulen, ohne zu zeichnen
	var n := int(secs / 0.05)
	for i in n:
		for b in main.park.buildings: b.tick(0.05)
		main.park.crowd.tick(0.05)
		main.park.staff.tick(0.05)
		main.world._ferry(0.05)
		Game.gtime += 0.05
		if i % 10 == 0: Game.check_mission()
func shot(name: String, frames := 4) -> void:
	for i in frames: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/s/%s.png" % name)
	print("shot ", name)
func menu() -> void:
	sim(40); await shot("menu", 6)
func demo() -> void:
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
func story() -> void:
	seed(5)
	var say := func(t): print("  Bommel: ", t)
	Game.say.connect(say)
	Game.toast.connect(func(t, _i): print("  Toast: ", t))
	put("carousel", 14, 24, 0); say_state("Karussell")
	sim(45); say_state("45 s")
	put("drink", 21, 28, 0); put("ice", 22, 28, 0); put("toilet", 23, 28, 0)
	sim(60); say_state("+60 s")
	put("whale", 24, 25, 0)
	for i in 10: put("flowers", 14 + i, 32 if i < 5 else 33, 0) if i < 5 else put("tree", 20 + i - 4, 33, 0)
	sim(60); say_state("+60 s Wal")
	main.park.staff.hire("cleaner"); main.park.staff.hire("mechanic")
	sim(60); say_state("+60 s Helfer")
	for i in 20:
		if Game.money > 6500 and Game.is_unlocked("coaster"): break
		sim(20)
	say_state("vor Raupe")
	road(19, 14, 20, 28); road(10, 13, 30, 14)
	var co: Coaster = put("coaster", 22, 15, 2)
	if co:
		co.points = CoasterTrack.magic(co); co.rebuild(); co.finished_track = co.valid(); main.park.update_low(co); Game.pay(int(co.track.length * 6)); co.price = int(Guest.fair_price(co))
		print("Strecke ok ", co.valid(), " ", int(co.track.length), " m, Loopings ", co.track.loops, ", Spass ", co.track.fun, " Dauer ", co.track.duration)
	sim(60); say_state("+60 s Raupe")
	Game.ride_seen = true
	for i in 6:
		sim(60); say_state("+60 s")
	put("ferris", 10, 15, 2); put("frog", 11, 9, 0); put("fries", 21, 12, 0); put("toilet", 23, 12, 0); put("drink", 25, 12, 0)
	main.park.staff.hire("cleaner")
	for i in 8:
		sim(60); say_state("+60 s alles")
	for b in main.park.buildings:
		if b.def.cat != "deco": print("  ", b.id, " Gaeste ", b.visits, " Geld ", b.income, " Schlange ", b.queue.size() if b is Ride else 0, " Abnutzung ", snappedf(b.wear, 0.01) if b is Ride else 0)
	# Speichern, Laden, Vergleich
	var n: int = main.park.buildings.size(); var m := Game.money
	assert(Game.save_game())
	var d := Game.read_save()
	print("Speicher ", JSON.stringify(d).length(), " Bytes")
	main.queue_free(); await get_tree().process_frame; await get_tree().process_frame
	(load("res://scripts/main.gd") as GDScript).set("next", {"load": true})
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)
	print("geladen: ", main.park.buildings.size() == n, " ", Game.money == m, " Bahn faehrt: ", main.park.count_open("coaster"))
	sim(60); say_state("nach Laden")
	# Abriss waehrend des Betriebs
	for b in main.park.buildings.duplicate():
		if b.def.cat != "deco": main.park.remove(b); sim(1)
	for c in range(0, 1600):
		if main.park.path[c] and randf() < 0.5 and c / 40 < 39: main.park.set_path(Vector2i(c % 40, c / 40), false)
	main.park.paths_changed(); sim(60); say_state("Abriss")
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
