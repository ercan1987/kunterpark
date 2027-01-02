extends Node
## Testfahrer: spielt Szenen ab und macht Bilder. godot res://tests/shot.tscn -- <name>
var main: Node3D
var H := 0.05
static var stufe2 := {}        ## Auftrag für den zweiten Teil einer Probe nach dem Neuladen
static var merk := []
var CHOICE := int(OS.get_environment("WAHL")) if OS.get_environment("WAHL") != "" else -1
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	main = load("res://scenes/main.tscn").instantiate()
	var trip := Meet.role in ["platz", "gast"]
	if not stufe2.is_empty(): (load("res://scripts/main.gd") as GDScript).set("next", stufe2); trip = true
	elif a[0] == "look": (load("res://scripts/main.gd") as GDScript).set("next", {"look": {"isle": a[2], "size": int(a[3]), "seed": 4711}})
	elif a[0] == "tour": (load("res://scripts/main.gd") as GDScript).set("next", {"tour": a[2], "isle": Tour.stop(a[2]).land})
	elif not trip: (load("res://scripts/main.gd") as GDScript).set("next", {} if a[0] == "menu" else {"mode": "story" if a[0] == "story" else "free", "demo": a[0] == "demo" or OS.get_environment("VOLL") != "", "isle": OS.get_environment("LAND") if OS.get_environment("LAND") != "" else "home", "diff": OS.get_environment("DIFF") if OS.get_environment("DIFF") != "" else "normal"})
	Look.mode = "test"; Look.level = int(OS.get_environment("STUFE")) if OS.get_environment("STUFE") != "" else 3
	add_child(main)
	Look.mode = "test"; Look.level = int(OS.get_environment("STUFE")) if OS.get_environment("STUFE") != "" else 3; main.hud.apply_quality()
	main.park.season.fix = OS.get_environment("ZEIT") if OS.get_environment("ZEIT") != "" else "summer"; main.park.season.update(true)
	RenderingServer.render_loop_enabled = OS.get_environment("DAUER") != ""
	if a.size() > 1:
		await call(a[1] + ("_da" if trip else ""))
	get_tree().quit()
func sim(secs: float) -> void:
	# Spielzeit vorspulen, ohne zu zeichnen
	var n := int(secs / H)
	for i in n:
		for b in main.park.buildings:
			b.tick_works(H); b.tick(H)
		main.park.crowd.tick(H)
		main.park.staff.tick(H); main.park.rascals.tick(H); main.park.cams.tick(H); main.park.outside.tick(H)
		main.world._ferry(H)
		main.park.director.advance(H)
		Game.gtime += H
		if i % 10 == 0: Game.check_mission()
func shot(name: String, frames := 4) -> void:
	RenderingServer.render_loop_enabled = true          # nur für Fotos zeichnen, das Warten dazwischen kostet dann nichts
	for i in maxi(frames, 5): await get_tree().process_frame
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	if OS.has_environment("SPRACHE") and main.hud: _zu_lang(main.hud.root, name)
	get_viewport().get_texture().get_image().save_png("/tmp/s/%s.png" % name)
	RenderingServer.render_loop_enabled = OS.get_environment("DAUER") != ""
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
	if randf() < 0.2: pk.desk.use_tips()
	var tr: Trouble = pk.trouble
	if tr.id != "" and tr.stage == "ask":
		var i: int = CHOICE if CHOICE >= 0 else [0, 1, 2].filter(func(k): return tr.price(k) < Game.money * 0.4).pick_random()
		print("   ", tr.id, " -> ", tr.info().opts[i][1], " ", tr.price(i))
		if not tr.choose(i): tr.choose(2)
	if tr.id != "" and CHOICE != 2 and randf() < 0.5:
		if tr.id == "rival" and tr.taps > 0: tr.end(true, true)
		else: for s in tr.spots.duplicate().slice(0, 2): tr.mine += 1; tr.hit(s)
	if Game.isle != "home" and Game.mission < Game.missions().size() and Game.missions()[Game.mission].k == "build":
		if pk.count(Game.missions()[Game.mission].id) == 0:
			if Game.money > Catalog.item(Game.missions()[Game.mission].id).cost: buy(Game.missions()[Game.mission].id)
			return
	if pk.desk.level < 3 and (Game.isle == "home" or pk.count_kinds("ride") > 5) and pk.desk.waiting() > 16 and Game.money > Desk.COST[pk.desk.level] + 1000: pk.desk.upgrade(); return
	if pk.count("coaster") == 0 and Game.is_unlocked("coaster") and Game.money > 6500 and spot("coaster"):
		var co: Coaster = pk.buildings[-1]
		co.points = CoasterTrack.magic(co); co.rebuild(); co.finished_track = co.valid(); pk.update_low(co); Game.pay(int(co.track.length * 6)); co.price = int(Guest.fair_price(co))
		if not co.valid(): pk.remove(co)
		return
	if pk.count("coaster") == 0 and Game.is_unlocked("coaster") and Game.money < 6500 and pk.count_kinds("ride") > 3: return
	for id in ["carousel", "drink", "ice", "toilet", "whale", "slide", "info", "ferris", "frog", "cups", "game_ducks", "game_cans", "bumper", "jelly", "ghost"] + Catalog.ids("ride").filter(func(k): return k != "coaster") + Catalog.ids("shop") + Catalog.ids("game"):
		if pk.count(id) == 0 and buy(id): return
	if pk.count("toilet") < 1 + Game.guests / 60 and Game.money > 900 and spot("toilet"): return
	if pk.bins.size() < 1 + Game.guests / 12 and Game.money > 600:
		for k in 80:
			var c := Vector2i(randi_range(6, 34), randi_range(6, 34)); var near := false
			for d in Park.DIRS: near = near or pk.is_path(c + d)
			if near and pk.can_place("bin", c, 0) == "" and pk.find_bin(c, 4).is_empty(): pk.place("bin", c, 0); break
	if Game.is_unlocked("hotel_tent") and pk.count("hotel_tent") == 0 and Game.mission >= 8 and Game.money > 3600 and spot("hotel_tent"): return
	if Game.mission >= 14 and pk.outside.road == 0 and pk.outside.road_works <= 0.0 and Game.stars >= 3 and Game.money > 5000: pk.outside.build_road(); return
	if pk.outside.road > 0 and Game.money > 6000:
		for q in pk.outside.sites.values(): if q.kind == "park" and not q.gate: pk.outside.add_gate(q)
		for k in ["park", "bus", "harbor", "hangar", "station"]:
			if pk.outside.why_not(k) == "" and not pk.outside.sites.values().any(func(s): return s.kind == k): pk.outside.put(k, 1, false); return
	if pk.staff.list.size() > 3 and pk.count("crew") == 0 and Game.money > 4000 and spot("crew"): return
	if OS.get_environment("BEREICH") == "1" and randf() < 0.1: pk.staff.share_out()
	if Game.mission >= 23: Game.stats["gifts"] = 9
	if Game.mission < Game.missions().size() and Game.missions()[Game.mission].k == "world":
		if Game.money > 9500: Game.pay(9000); Game.money += 4000; Game.mission += 1; Game.stars += 1; print("   Themenwelt gebaut")
	if OS.get_environment("FAUL") == "1" and pk.staff.list.size() >= 2: return      # stellt niemanden mehr ein
	if Game.money > 900 and pk.cleanness() < 78.0 and pk.staff.count("cleaner") < 1 + Game.guests / 25: pk.staff.hire("cleaner"); return
	if Game.money > 1200 and pk.buildings.filter(func(b): return b is Ride and b.state == Ride.BROKEN).size() >= 2 and pk.staff.count("mechanic") < 1 + pk.count_cat("ride") / 3: pk.staff.hire("mechanic"); return
	for t in ["cleaner", "mechanic", "cleaner", "mechanic", "watch", "mascot", "cleaner", "mechanic"]:
		if OS.get_environment("WACHE") == "0" and t == "watch": continue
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
		best.price = clampi(int(round(best.price * Guest.fair_price(best) / of)), 0, 90); Game.count_stat("upgrades")
		print("   Umbau ", best.title(), " neuer Preis ", best.price)
func story() -> void:
	H = 0.1
	seed(5)
	for id in ["snacks", "rides", "wins", "photos", "trash", "bumps", "cashed", "inventions", "parades", "lost_kids", "starred", "hunts", "trained"]: Game.stats[id] = 99
	Game.toast.connect(func(t, _i): if "Tagesziel" in t: print("  ", t))
	Game.say.connect(func(t): if "Penibel gibt" in t or "Trudel" in t: print("  ", t))
	main.park.director.day_over.connect(func(r):
		print("   Medaille ", r.medal, " (", main.park.director.goal.kind, " danach)  Platz ", main.park.league.place(), " Pokale ", main.park.league.cups); print("   Rang ", main.park.rank.level, " Geschenke ", main.park.rank.gifts); print("Tag %2d  Schwere %.2f  Einnahmen %5d  Kosten %5d  Gaeste %3d  Laune %2d  Ziel %s  Note %d  Kasse %6d  Eintritt %3d Band %3d Karten %s Herkunft %s  Sterne %2d  Bahnen %d Buden %d kaputt %d Muell %d" % [r.day, main.park.director.level(), r.earn, r.costs, Game.guests, r.mood, r.goal, r.grade, Game.money, main.park.desk.price.day, main.park.desk.price.band, str(main.park.director.history[-1].came) + "/" + str(main.park.desk.level), str(main.park.director.history[-1]["in"]) + str(main.park.director.history[-1].out), Game.stars, main.park.count_kinds("ride"), main.park.count_kinds("shop"), main.park.buildings.filter(func(b): return b is Ride and b.state == 3).size(), main.park.litter_count()]))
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
	Saves.erase(Saves.slot)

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
	RenderingServer.render_loop_enabled = true
	var tri := func(tag: String) -> void:
		await get_tree().process_frame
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
	p.bites = 1; p.start_bite(); await get_tree().process_frame; sim(2.0); print("Muell in Hand ", p.held)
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
		pk.crowd.drop_all()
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
		pk.crowd.drop_all()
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
			pk.crowd.drop_all()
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
			pk.crowd.drop_all()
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
		for i in 6: await get_tree().process_frame
		print(id, " Turbo gedrückt ", pressed, " Schub ", r.get("turbo"), " Tempo ", r.get("speed"), " Hinweis ", r.get("steer"))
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
		pk.crowd.drop_all()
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

func insel() -> void:
	sim(20)
	main.hud.root.visible = false
	for l in 4:
		if l > 0:
			Park.set_land(l); main.world.set_land(l); main.park.paths_changed()
		main.rig.jump(Vector3(0, 0, 4 - l * 12), 0.3, 0.75, 120 + l * 45); await shot("i%d" % l, 4)
	main.rig.jump(Vector3(-30, 0, -60), 0.5, 0.5, 60); main.world.ground_mat.set_shader_parameter("grid", 1.0); await shot("i_grid", 4)
	main.park.place("carousel", Vector2i(-12, -28), 0, true); main.park.place("tree", Vector2i(-15, -31), 0, true)
	print(main.park.can_place("carousel", Vector2i(-18, -28), 0), " ", main.park.can_place("carousel", Vector2i(-5, -28), 0))

func leben() -> void:
	# Musterpark mit Hotels und allen Anreisewegen: Was tun die Leute, bleibt jemand hängen?
	var pk: Park = main.park
	for e in ["travel_bus", "travel_ship", "travel_train"]: pk.outside.migrate(e)
	Park.set_land(1); main.world.set_land(1); pk.paths_changed()
	print("Hotels: ", main.park.buildings.filter(func(b): return b is Hotel).size())
	for x in range(4, 36): pk.set_path(Vector2i(x, -1), true)
	for y in range(-1, 8): pk.set_path(Vector2i(19, y), true)
	pk.paths_changed()
	for e in [["hotel_shroom", 6, -5], ["hotel_castle", 11, -5], ["travel_zeppelin", 22, -4], ["hotel_tent", 27, -4]]:
		print(e[0], " ", pk.can_place(e[0], Vector2i(e[1], e[2]), 0))
		if pk.can_place(e[0], Vector2i(e[1], e[2]), 0) == "": pk.place(e[0], Vector2i(e[1], e[2]), 0, true)
	var seen := {}; var maxt := {}; var since := {}; var names := Guest.new()
	var S := ["ARRIVE", "WALK", "QUEUE", "BOARD", "RIDE", "LAND", "SHOP", "LEAVE", "CHEER", "SICK", "GONE", "FREE", "SIT", "EMOTE", "LINE", "SERVE", "INSIDE", "PLAY", "SPOT", "OOPS", "SLEEP", "TICKET"]
	var spots := {}; var lit := {}; var broke := {}; var arr := {}
	for i in 1200:
		sim(0.5)
		for g in pk.crowd.list:
			var k: String = S[g.state]
			seen[k] = int(seen.get(k, 0)) + 1
			if g.state == Guest.SPOT: spots[g.spot.get("kind", "?")] = int(spots.get(g.spot.get("kind", "?"), 0)) + 1
			var id := g.get_instance_id()
			if not since.has(id) or since[id][0] != g.state: since[id] = [g.state, i]
			else: maxt[k] = maxf(maxt.get(k, 0.0), (i - since[id][1]) * 0.5)
		if i % 20 == 0:
			for c in pk.litter:
				for l in pk.litter[c]: lit[l.kind] = int(lit.get(l.kind, 0)) + 1
		for b in pk.buildings:
			var w: String = b.shut_reason()
			if w != "": broke[b.id + ":" + w] = int(broke.get(b.id + ":" + w, 0)) + 1
		if i % 150 == 149:
			print("%4d s  Gäste %d  Laune %d  Müll %d  Bins %s  Betten %s  Geld %d" % [i / 2, pk.crowd.list.size(), Game.happiness, pk.litter_count(), pk.bins.values(), pk.buildings.filter(func(b): return b is Hotel).map(func(b): return b.sleepers.size()), Game.earned])
	print("Zustände ", seen); print("längste Zeit ", maxt); print("Plätze ", spots); print("Schmutz ", lit); print("Zu ", broke)
	print("Hotels ", pk.buildings.filter(func(b): return b is Hotel).map(func(b): return [b.id, b.visits, b.income]))

func bilder() -> void:
	var pk: Park = main.park
	var pick := OS.get_cmdline_user_args().slice(2)
	var want := func(n: String) -> bool: return pick.is_empty() or n in pick
	main.hud._say_t = 0.01
	for i in 60: sim(1.0)
	main.hud.root.visible = false
	var of := func(id: String) -> Building:
		for b in pk.buildings: if b.id == id: return b
		return null
	var see := func(p: Vector3, yaw: float, d: float, pitch := 0.45) -> void: main.rig.jump(p, yaw, pitch, d)
	if want.call("klo"):
		var t: Shop = of.call("toilet"); see.call(t.position + t.global_basis.z * 1.2, t.rotation.y + 0.5, 9.0)
		for i in 400:
			sim(0.1)
			if t._open[0] > 0.6 or t._open[1] > 0.6: break
		await shot("b_klo", 3)
	if want.call("bude"):
		var t: Shop
		for i in 900:
			sim(0.1)
			for b in pk.buildings:
				if b is Shop and b.id != "toilet" and b.line.size() >= 3 and b.line[0].state == Guest.SERVE and b.line[0].step == 1: t = b
			if t: break
		see.call(t.position + t.global_basis.z * 1.4, t.rotation.y + 0.7, 9.0)
		for i in 3: sim(0.05); await get_tree().process_frame
		await shot("b_bude", 1)
	if want.call("spiel"):
		var t: Shop = of.call("game_cans"); see.call(t.position + t.global_basis.z * 1.4, t.rotation.y + 0.6, 12.0)
		for i in 2000:
			sim(0.1)
			if t.stands.filter(func(g): return g != null and g.step > 1).size() >= 1: break
		sim(0.3); await shot("b_spiel", 2)
	if want.call("platz"):
		var n := 0
		for k in ["sit", "trash", "photo"]:
			for i in 2000:
				sim(0.1)
				var gg: Guest = null
				for g in pk.crowd.list:
					if g.state == Guest.SPOT and g.spot.kind == k and g.step >= 1 and g.t > 0.35 and g.t < 0.6: gg = g
				if gg:
					see.call(gg.pos, gg.yaw + 0.6, 6.5); await shot("b_" + k, 2); break
	if want.call("dreck"):
		var c := Vector2i(20, 30)
		for i in 5: pk.add_litter(c + Vector2i(i - 2, 0), Park.pos_of(c + Vector2i(i - 2, 0)) + Vector3(randf_range(-.5, .5), 0.012, randf_range(-.5, .5)), ["cup", "paper", "sick", "pee", "peel"][i])
		see.call(Park.pos_of(c), 0.2, 11.0, 0.7); await shot("b_dreck", 3)
		see.call(Park.pos_of(c), 0.2, 40.0, 0.7); await shot("b_dreck_weit", 3)
		for i in 300:
			sim(0.1)
			if pk.staff.list.any(func(h): return h.type == "cleaner" and h.work > 0.5 and h.pos.distance_to(Park.pos_of(c)) < 5.0): break
		for h in pk.staff.list:
			if h.type == "cleaner" and h.work > 0.0: see.call(h.pos, 0.6, 9.0)
		for i in 3: sim(0.1); await get_tree().process_frame
		await shot("b_putzi", 2)
	if want.call("panne"):
		var r: Ride = of.call("whale")
		for i in 900:
			sim(0.1)
			if r.state == Ride.LOAD: break
		r.break_down(); r.evacuate(); sim(1.5); await get_tree().create_timer(0.7).timeout
		see.call(r.position + r.global_basis.z * 2, r.rotation.y + 0.45, 20.0); await shot("b_kaputt", 4)
		for i in 1500:
			sim(0.1)
			if r.fix > 0.3: break
		for i in 4: sim(0.1); await get_tree().process_frame
		await get_tree().create_timer(0.6).timeout
		var hm: Vector3 = r.position
		for h in pk.staff.list: if h.job == r: hm = h.pos
		see.call(hm + Vector3.UP * 0.5, r.rotation.y + 0.7, 11.0); await shot("b_schraubi", 4)
	if want.call("zu"):
		var t: Shop = of.call("pizza"); t.break_down()
		var u: Shop = of.call("burger"); u.closed = true
		var w: Building = of.call("cups"); w.works = 5.0
		await get_tree().create_timer(0.7).timeout
		see.call(t.position + t.global_basis.z * 1.4 + Vector3(0, 0, 2), t.rotation.y + 0.3, 13.0); await shot("b_zu", 3)
		see.call(w.position, w.rotation.y + 0.5, 24.0); await shot("b_umbau", 3)
	if want.call("hotel"):
		var h: Hotel = of.call("hotel_shroom")
		for i in 900:
			sim(0.2)
			if h.sleepers.size() > 1: break
		see.call(h.position, h.rotation.y + 0.4, 21.0); await shot("b_hotel", 3)
	if want.call("reise"):
		for q in pk.outside.sites.values(): q.t = 6.0
		for i in 26: sim(0.1)
		see.call(Vector3(-2, 1, 47), 0.1, 40.0, 0.35); await shot("b_reise", 3)
		main.world.ferry_t = 5.0
		for i in 25: sim(0.1)
		see.call(Vector3(0, 1, 62), 0.5, 40.0, 0.35); await shot("b_schiff", 3)
		var z := pk.place("travel_zeppelin", Vector2i(24, 35), 0, true) if pk.can_place("travel_zeppelin", Vector2i(24, 35), 0) == "" else null
		if z:
			z._t = 7.6; sim(0.1); see.call(z.position + Vector3.UP * 4, 0.5, 30.0, 0.3); await shot("b_zeppelin", 3)

func besuch() -> void:
	# als Besucher: Bude, Rucksack, Klo, Hotel, Verschenken, nach Hause
	var pk: Park = main.park
	for i in 30: sim(1.0)
	main.hud._say_t = 0.01
	main.hud._enter_walk(); main.rig._blend = 1.0
	await get_tree().process_frame
	var p: PlayerGuest = main.rig.player
	var by := func(id: String) -> Building:
		for b in pk.buildings: if b.id == id: return b
		return null
	var act := func(t: String) -> bool:
		for a in p.actions():
			if t in a.text: a["do"].call(); return true
		print("FEHLT: ", t, " in ", p.actions().map(func(a): return a.text)); return false
	var goto := func(b: Building) -> void:
		p.state = Guest.FREE; p.pos = Park.pos_of(b.gate()); p.cell = b.gate(); p.vy = 0.0
		main.rig.walk_yaw = b.rotation.y - 0.5; p.yaw = b.rotation.y + PI
	p.money = 500
	goto.call(by.call("ice")); act.call("Eisbude"); await shot("g_eis", 8)
	main.hud._stall_shop = by.call("ice"); p.buy(by.call("ice"), 1)
	for i in 12: await get_tree().process_frame; sim(0.05)
	await shot("g_kauf", 1)
	for i in 40: await get_tree().process_frame; sim(0.05)
	await get_tree().create_timer(1.2).timeout
	print("Hand ", p.held, " Bisse ", p.bites, " Hunger ", p.hunger)
	for i in 3: act.call("Abbeißen")
	print("nach Essen: Hand ", p.held, " Hunger ", p.hunger)
	for id in ["plush", "hat", "balloon", "burger"]:
		goto.call(by.call(id)); act.call(by.call(id).def.name)
		for i in Catalog.MENU[id].size(): p.buy(by.call(id), i)
		await get_tree().create_timer(1.3).timeout
	print("Rucksack ", Game.bag)
	var bin: Building = pk.bins.keys()[0]; p.pos = Park.pos_of(pk.path_beside(bin, Vector2i(20, 30))); p.cell = Park.cell_of(p.pos); p.state = Guest.FREE
	act.call("Müll füttern"); print("Hand ", p.held)
	p.use("hat2"); p.use("plush")
	main.hud.open_book("bag"); await shot("g_sack", 8)
	main.hud._book.queue_free(); main.hud._book = null
	p.state = Guest.FREE
	var g: Guest = pk.crowd.list.filter(func(x): return x != p and x.state == Guest.WALK)[0]
	p.pos = g.pos + Vector3(0.8, 0, 0); p.cell = Park.cell_of(p.pos)
	p.give("duck"); for i in 3: await get_tree().process_frame
	print("verschenkt: ", g.name, " hat ", g.held, " / ", Game.stats.get("gifts", 0))
	goto.call(by.call("toilet")); p.toilet = 80.0; act.call("Klo")
	for i in 600:
		sim(0.05)
		if p.state == Guest.FREE: break
	print("Klo: Drang ", p.toilet, " Zustand ", p.state, " versteckt ", p.hidden, " nach ", 0)
	goto.call(by.call("hotel_shroom")); p.happy = 40.0; act.call("Übernachten")
	for i in 900:
		sim(0.05)
		if p.state == Guest.FREE: break
	print("Hotel: Laune ", p.happy, " Zustand ", p.state, " versteckt ", p.hidden)
	p.pos = Vector3(0, 0, 38); p.cell = Park.cell_of(p.pos); act.call("Nach Hause")
	await shot("g_heim", 8)
	main.hud._confirm.queue_free(); main.hud._confirm = null
	p.stow(); p.take_off_hat(); Game.take_home(); main.hud.open_book("room"); await shot("g_zimmer", 8)
	print("Zimmer ", Game.home, " ", Game.stats)
	main.hud.leave_special(); sim(1.0)

func spiele() -> void:
	main.hud.root.visible = true; main.hud._show_game(false)
	for k in ["game_ducks", "game_cans", "game_wheel", "game_strong"]:
		var m := MiniGame.new(); m.setup(k, 1.0); main.hud.root.add_child(m)
		m.set_process(false); var got := []
		m.finished.connect(func(p): got.push_back(p))
		await shot("s_%s_0" % k, 3)
		m.press(Vector2(450, 494)); m.release(Vector2(450, 494))
		var n := 0; var t := 0.0
		while m.phase == MiniGame.PLAY and t < 60.0:
			m.step(1.0 / 60.0); t += 1.0 / 60.0; n += 1
			match k:
				"game_ducks":
					# eine mittelgute Spielerin: zielt auf die nächste Ente, tippt, wenn sie nah dran ist
					var best := {}; var bd := 9e9
					for d in m._ducks:
						var q: float = m._duck_pos(d).distance_to(m._hook)
						if q < bd: bd = q; best = d
					m._mouse = m._duck_pos(best) - Vector2(0, 26)
					if bd < 34.0 and n % 24 == 0: m.press(m._mouse); m.release(m._mouse)
				"game_cans":
					if n % 150 == 40: m.press(m._ball_home())
					if n % 150 > 40 and n % 150 < 100:
						m._mouse = m._ball_home() + Vector2([0, 40, -40, 10, -20][5 - m._balls] if m._balls > 0 else 0, 34 + 6 * (m._balls % 2)) ; m._dragged()
					if n % 150 == 100: m.release(m._mouse)
				"game_wheel":
					if n == 20: m.press(Vector2(560, 300)); m._spin = 9.0
					if n == 24 or (n > 60 and not m._spun and n % 60 == 0): m._grab = true; m._spin = 10.0; m.release(Vector2(600, 400))
				"game_strong":
					if n > 40 and absf(m._bar - m._zone) < 0.06 and n % 3 == 0: m.press(Vector2(100, 300))
			if n == (330 if k == "game_cans" else 150): m.queue_redraw(); await shot("s_%s_1" % k, 2)
		print(k, ": ", t, " s, Punkte ", m._score, " Sterne ", m._stars, " ", m._msg)
		for i in 160: m.step(1.0 / 60.0)
		m.queue_redraw(); await shot("s_%s_2" % k, 2)
		if m.phase == MiniGame.STARS:
			var r: Rect2 = m._btns[0].r; m.press(r.get_center()); m.release(r.get_center())
		for i in 30: m.step(1.0 / 60.0)
		m.queue_redraw(); await shot("s_%s_3" % k, 2)
		var r2: Rect2 = m._btns[1].r; m.press(r2.get_center())
		print("  Preis ", got); await get_tree().process_frame

func tafeln() -> void:
	sim(30); main.hud._say_t = 0.01
	main.hud._on_cat("hotel"); await shot("t_reise", 10)
	main.hud._pick_card("land"); await shot("t_land", 8)
	main.hud._confirm.queue_free(); main.hud._confirm = null; main.hud.close_tray()
	var by := func(id: String) -> Building:
		for b in main.park.buildings: if b.id == id: return b
		return null
	for id in ["ferris", "coaster", "burger", "hotel_shroom"]:
		var b: Building = by.call(id)
		if id == "burger": b.break_down(); b.cordon("broken")
		main.hud.show_building(b); main.rig.jump(b.position, 0.4, 0.5, 30.0); await shot("t_" + id, 8)
	main.hud.show_building(null)
	main.hud._grow_island()
	for i in 60: await get_tree().process_frame
	await shot("t_waechst", 1)
	await get_tree().create_timer(6.5).timeout
	await shot("t_gross", 2)
	print("Land ", Park.land, " ", Park.area)

func alt() -> void:
	# alten Spielstand (v2, 40x40-Raster) laden und wieder speichern
	var pk: Park = main.park
	var old := []
	for i in Park.N * Park.N:
		if pk.path[i]:
			var c := Park.at_ix(i); old.push_back(c.y * 40 + c.x)
	var d := pk.to_dict(); d.erase("way"); d.erase("land"); d["extras"] = ["travel_bus", "travel_ship"]; d.erase("out"); d["staff"] = {"cleaner": 2, "mechanic": 1}; d["path"] = old
	for b in d.b: b.erase("cl"); b.erase("di"); b.erase("b")
	var n := pk.buildings.size(); var w := old.size()
	var p2 := Park.new(); var w2 := World.new(); p2.world = w2
	add_child(w2); add_child(p2)
	p2.from_dict(JSON.parse_string(JSON.stringify(d)))
	var c2 := 0
	for i in p2.path: c2 += i
	print("Gebäude ", n, " -> ", p2.buildings.size(), "  Wege ", w, " -> ", c2, "  verbunden ", p2.buildings.filter(func(b): return b.def.cat != "deco" and not p2.connected(b)).map(func(b): return b.id))
	Game.apply({"v": 2, "mission": 21, "park": {}}); print("Aufgabe 21 alt -> ", Game.missions()[Game.mission].text)
	Game.apply({"v": 2, "mission": 33, "park": {}}); print("Aufgabe 33 alt -> ", Game.missions()[Game.mission].text)
	for e in [[4, 15], [4, 16], [4, 17], [4, 18], [4, 20], [4, 21], [4, 30]]: Game.apply({"v": e[0], "mission": e[1], "park": {}}); print("v4 Aufgabe ", e[1], " -> ", Game.missions()[Game.mission].text)
	Game.apply({"v": 2, "mission": 5, "park": {}}); print("Aufgabe 5 alt -> ", Game.missions()[Game.mission].text)
	# neuer Stand mit größerer Insel
	Game.park = p2
	Park.set_land(2); p2.paths_changed(); p2.set_path(Vector2i(-9, -19), true); p2.place("carousel", Vector2i(-9, -15), 0, true); p2.outside.migrate("travel_bus"); p2.bins.keys()[0]
	Game.bag = {"plush": 2}; Game.home = {"duck": 1}
	var j: Dictionary = JSON.parse_string(JSON.stringify(p2.to_dict()))
	var p3 := Park.new(); var w3 := World.new(); p3.world = w3; add_child(w3); add_child(p3); p3.from_dict(j)
	print("neu: Land ", Park.land, " Gebäude ", p2.buildings.size(), " -> ", p3.buildings.size(), " Extra ", p3.outside.to_dict(), " Weg ", p3.is_path(Vector2i(-9, -19)))

func handy() -> void:
	Game.touch = true
	var tag: String = OS.get_cmdline_user_args()[2]
	sim(20); main.hud._fit(); main.hud._say_t = 0.01
	main.hud._on_cat("hotel"); await shot(tag + "_1", 8); main.hud.close_tray()
	var b: Building
	for x in main.park.buildings: if x.id == "coaster": b = x
	main.hud.show_building(b); await shot(tag + "_2", 8); main.hud.show_building(null)
	main.hud._enter_walk(); main.rig._blend = 1.0
	for x in main.park.buildings: if x.id == "shirt": b = x
	var p: PlayerGuest = main.rig.player
	p.pos = Park.pos_of(b.gate()); p.cell = b.gate(); main.rig.walk_yaw = b.rotation.y; main.hud.open_stall(b); await shot(tag + "_3", 8); main.hud.close_stall()
	for k in ["plush", "duck", "hat0", "burger", "cup", "pokal", "map"]: Game.bag_add(k)
	main.hud.open_book("bag"); await shot(tag + "_4", 8)
	main.hud._book.queue_free(); main.hud._book = null
	var m := MiniGame.new(); m.setup("game_cans", 1.0); main.hud.root.add_child(m); m._begin(); await shot(tag + "_5", 8)

func bau() -> void:
	# Umbau-Baustelle, Schließen, Pannen und Reparatur ohne Bilder
	sim(40); var pk: Park = main.park
	for id in ["whale", "burger", "hotel_tent", "ghost"]:
		var b: Building
		for x in pk.buildings: if x.id == id: b = x
		var l := b.level; var pr := b.price
		if l == 3: b.set_level(2); l = 2
		main.hud._upgrade(b); var open := b.is_open(); var w := b.works; var n := 0
		while b.works > 0.0 and n < 400: sim(0.05); n += 1
		print(id, " Baustelle offen=", open, " ", w, " s, danach Stufe ", l, " -> ", b.level, " Preis ", pr, " -> ", b.price, " offen=", b.is_open())
	for id in ["ferris", "ice"]:
		var b: Building
		for x in pk.buildings: if x.id == id: b = x
		b.closed = true; var v := b.visits; sim(60); var v2 := b.visits; b.closed = false; sim(60); print(id, " zu: +", v2 - v, " Gäste, wieder offen: +", b.visits - v2)
	for id in ["cups", "drink"]:
		var b: Building
		for x in pk.buildings: if x.id == id: b = x
		if b is Ride:
			while b.state != Ride.LOAD: sim(0.5)
		b.call("break_down"); var t := 0.0
		while not b.is_open() and t < 200.0: sim(0.5); t += 0.5
		print(id, " kaputt, repariert nach ", t, " s")
	var tl: Shop
	for x in pk.buildings: if x.id == "toilet": tl = x
	tl.dirt = 30.0; var t := 0.0
	while not tl.is_open() and t < 200.0: sim(0.5); t += 0.5
	print("Klo dreckig, geputzt nach ", t, " s")

func besucht() -> void:
	sim(300)
	for b in main.park.buildings:
		if b.def.cat != "deco": print("%-14s L%d Preis %2d fair %4.1f  Gäste %3d  offen %s verbunden %s Schlange %d" % [b.id, b.level, b.price, Guest.fair_price(b) if b is Ride else 0.0, b.visits, b.is_open(), main.park.connected(b), b.queue.size() if b is Ride else (b.line.size() if b is Shop else 0)])

func toene() -> void:
	# Welche Töne hört man wo? Läuft in echter Spielzeit (Bilder mit festem Takt).
	Sfx.start(); sim(60); Sfx.logging = true
	var co: Building = null
	for b in main.park.buildings:
		if b.id == "coaster": co = b
	for v in [["Übersicht", Vector3(0, 0, 8), 60.0], ["Achterbahn", co.position, 22.0], ["andere Ecke", Vector3(-co.position.x, 0, -co.position.z), 22.0], ["Tor", Vector3(0, 0, 38), 20.0]]:
		main.rig.jump(v[1], 0.3, 0.6, v[2])
		for i in 30: await get_tree().process_frame
		Sfx.log_.clear(); var t0: float = Sfx._now; var doubles := 0
		for i in 2400: await get_tree().process_frame
		var c := {}; var far := {}; var last := {}
		for e in Sfx.log_:
			c[e[1]] = int(c.get(e[1], 0)) + 1; far[e[1]] = maxf(far.get(e[1], 0.0), e[3])
			if last.get(e[1], -1) == e[2] and Sfx.TAKES[e[1]] > 1: doubles += 1
			last[e[1]] = e[2]
		print("%-12s %3.0f s, Hörweite %.0f m, %d Töne, gleiche Fassung nacheinander: %d" % [v[0], Sfx._now - t0, Sfx.hear(), Sfx.log_.size(), doubles])
		for k in c: print("      %-8s %3dx  weitester %4.1f m" % [k, c[k], far[k]])

func tor() -> void:
	sim(70)
	main.rig.jump(Vector3(0, 0, 41), 0.35, 0.5, 17); await shot("tor1", 8)
	main.rig.jump(Vector3(0, 0, 46), 0.0, 0.85, 26); await shot("tor2", 6)
	main.rig.jump(Vector3(-3, 0, 41), -0.6, 0.3, 11); await shot("tor3", 6)

func buch() -> void:
	sim(int(OS.get_cmdline_user_args()[2]) if OS.get_cmdline_user_args().size() > 2 else 420)
	print(main.park.desk.to_dict(), " fair ", main.park.desk.fair())
	print("in ", main.park.director.today["in"], " out ", main.park.director.today["out"], " Wünsche ", main.park.director.today.wish, " Tage ", main.park.director.history.size())
	for e in ParkBook.TABS:
		main.hud.open_park_book(e[0]); await shot("buch_" + e[0], 12)
	main.hud.close_park_book()

func till() -> void:
	seed(4); sim(20)
	main.hud.start_till(); await shot("till0", 6)
	var m: TillGame = main.hud._mini
	m.press(Vector2(450, 490)); m.release(Vector2(450, 490))
	var n := 0
	while m.phase == MiniGame.PLAY and n < 4000:
		n += 1
		m.step(0.05)
		if n % 14: continue
		if m._part == 0:
			if m._n == 4 and not m._typed.is_empty() or m._n == 2: await shot("till1_%d" % m._n, 2)
			for i in m._prices.size():
				var id: String = m._prices.keys()[i]
				if int(m._typed.get(id, 0)) < int(m._want.get(id, 0)): m.press(m._key(i).get_center()); m.release(Vector2.ZERO); break
		elif m._part == 1:
			for i in 6:
				if m._laid() + TillGame.CASH[i] <= m._change(): m.press(m._money_rect(i).get_center()); m.release(Vector2.ZERO); break
			if m._n == 3 or m._n == 5: await shot("till2_%d" % m._n, 2)
		elif m._n == 3: await shot("till3", 2)
	print("Runde fertig: Punkte ", m._score, " Sterne ", m._stars, " Gäste ", m._ok, " Zeit ", n * 0.05)
	for i in 60: m.step(0.05)
	await shot("till4", 2)
	var g := Game.earned
	m._btns[1].cb.call(); print("Trinkgeld ", Game.earned - g)

func tarif() -> void:
	# Jede Bahn mit gleicher Stufe: wie viele fahren, was bringt sie?
	var l := int(OS.get_cmdline_user_args()[2])
	Game.money = 999999
	for b in main.park.buildings:
		if b is Ride and b.level != l: b.set_level(l)
		if b is Ride: b.price = int(round(Guest.fair_price(b)))
	main.park.desk.use_tips()
	sim(120)
	for b in main.park.buildings: b.visits = 0; b.income = 0
	var e: Dictionary = main.park.director.today["in"].duplicate(); sim(200)
	var sum := 0
	for b in main.park.buildings:
		if b is Ride: print("%-13s L%d Preis %3d  Gäste/min %5.1f  Geld/min %5d  Plätze %d" % [b.id, b.level, b.price, b.visits * 0.3, b.income * 0.3, b.riders.size()]); sum += b.visits
	print("Bahnen gesamt %d Fahrten, Besucher %d, Laune %d, Eintritt %d, Band %d, Kasten: %s" % [sum, Game.guests, Game.happiness, main.park.desk.price.day, main.park.desk.price.band, main.park.director.today["in"]])

func womit() -> void:
	# Womit verbringen die Besucher ihre Zeit?
	var n := {}; var all := 0
	var names := ["ARRIVE","WALK","QUEUE","BOARD","RIDE","LAND","SHOP","LEAVE","CHEER","SICK","GONE","FREE","SIT","EMOTE","LINE","SERVE","INSIDE","PLAY","SPOT","OOPS","SLEEP","TICKET"]
	sim(100)
	for i in 40:
		sim(5)
		for g in main.park.crowd.list:
			var k: String = names[g.state]
			if k == "WALK": k += "->" + (g.goal.def.cat if g.goal and is_instance_valid(g.goal) else "Müll" if g.held == "trash" else "Ziel" if not g.spot.is_empty() else "bummelt")
			n[k] = int(n.get(k, 0)) + 1; all += 1
	var ks := n.keys(); ks.sort_custom(func(a, b): return n[a] > n[b])
	for k in ks: print("%-18s %4.1f %%" % [k, 100.0 * n[k] / all])

func preis() -> void:
	# Lohnt sich ein fairer Preis? Eintritt in Vielfachen von Theos Vorschlag.
	var f := float(OS.get_cmdline_user_args()[2]); var d: Desk = main.park.desk
	seed(3); d.use_tips()
	for id in Desk.TICKETS: d.price[id] = int(d.tip(id) * f)
	sim(500); d.today = {}; main.park.director.today["in"] = {}; main.park.director.today["came"] = 0
	var worst := 0
	for i in 80: sim(7.5); worst = maxi(worst, d.waiting())
	print("x%.2f  Eintritt %3d  Karten %s  gekommen %d  Besucher %d  Laune %d  längste Schlange %d  Geld %s = %d" % [f, d.price.day, d.today, main.park.director.today.came, Game.guests, Game.happiness, worst, main.park.director.today["in"], Director.total(main.park.director.today["in"])])

func hoerprobe() -> void:
	# Mit --write-movie laufen lassen: nimmt den gemischten Ton an vier Orten auf, je 40 s.
	sim(60); Sfx.start(); Sfx.set_music(0); main.visible = false; main.park.visible = false; main.world.visible = false; main.hud.visible = false
	get_viewport().scaling_3d_scale = 0.25
	var co: Building = null; var ka: Building = null
	for b in main.park.buildings:
		if b.id == "coaster": co = b
		if b.id == "carousel": ka = b
	for v in [[Vector3(0, 0, 8), 60.0], [co.position, 20.0], [Vector3(0, 0, 41), 16.0], [ka.position, 14.0]]:
		if v[1] == 14.0: Sfx.set_music(2); Sfx._slot = -999.0
		main.rig.jump(v[0], 0.3, 0.6, v[1])
		for i in 800: await get_tree().process_frame
	Sfx.set_sound(0); Sfx.set_music(2); Sfx._slot = 999.0
	for i in 800: await get_tree().process_frame

func kasse() -> void:
	main.park.desk.level = 2; main.park.desk._apply()
	for i in 200:
		sim(0.5)
		if main.park.desk.waiting() > 14: break
	print("Schlange ", main.park.desk.waiting())
	main.rig.jump(Vector3(2.6, 0.6, 43.6), -1.35, 0.2, 5.5); main.hud._top.visible = false; main.hud._bottom.visible = false; main.hud._theo.visible = false
	sim(3.0); await shot("k1", 8)
	main.rig.jump(Vector3(0, 0, 46), 0.0, 0.5, 20); sim(0.5); await shot("k2", 8)
	main.hud._enter_walk(); main.rig.player.pos = Vector3(0.5, 0, 38.5); main.rig.player.cell = Park.cell_of(main.rig.player.pos)
	main.hud._refresh_guest(); await shot("k3", 8)
	print(main.hud._acts.map(func(a): return a.text)); main.hud._do_act(0); print("Kassenspiel offen: ", main.hud._mini != null)
	main.hud._mini.queue_free(); await get_tree().process_frame; main.hud.leave_special()
	Game.day = 0.72; main.rig.jump(Vector3(0, 0, 44), 0.5, 0.45, 16); await shot("k4", 8)

func einst() -> void:
	main.hud.open_settings(); await shot("einst", 8)
	Sfx.set_sound(1); Sfx.set_music(0); print(Sfx.music, Sfx.sound)

func fuehrung() -> void:
	# spielt den Einstieg durch, indem es genau dorthin tippt, wohin die Hand zeigt
	await tale_skip()
	if main.hud._guide == null: main.hud.start_guide()
	var g: Guide = main.hud._guide; var n := 0; var last := -1
	if OS.get_cmdline_user_args().size() > 2: g._go(int(OS.get_cmdline_user_args()[2]))
	while main.hud._guide and n < 260:
		n += 1
		await ruhe(45)
		if main.hud._guide and main.hud._guide._at.x > -900: await get_tree().create_timer(0.8).timeout      # die Hand gleitet erst noch hin
		g = main.hud._guide
		if g == null: break
		if g.step != last:
			last = g.step; print("Schritt ", g.step + 1, ": ", g._text.text.left(60)); await shot("f_%02d" % g.step, 3)
		if main.rig.mode == CamRig.WALK and g.step == 8:
			main.rig.stick = Vector2(0, 1); sim(0.4); if n % 10 == 0: print("Spieler ", main.rig.player.pos, g._from, main.rig.player.state)
			continue
		main.rig.stick = Vector2.ZERO
		if n < 20 and g.step in [1, 2]: print("%02d" % n, " ", g._at, " Leiste ", main.hud._tray.visible, " ", main.hud._cat, " ", main.hud._groups.get("shop"), " Werkzeug ", main.tools.tool, " ", main.tools.item)
		if g._at.x > -900: await click(get_viewport().get_final_transform() * g._at)
	print("fertig: ", main.hud._guide == null, " nach ", n, " Runden, Bahnen ", main.park.count_cat("ride"), " Buden ", main.park.count_cat("shop"), " Helfer ", main.park.staff.list.size())

func welten() -> void:
	# vier Welten in den fertigen Park setzen
	var pk: Park = main.park
	for b in pk.buildings.duplicate():
		if b.def.cat == "deco" and b.id != "bin": pk.remove(b, false)
	seed(8)
	for e in [["pirate", 12, 12], ["jungle", 27, 11], ["space", 11, 26], ["fairy", 28, 25]]:
		var best := Vector2i(-99, 0); var bd := 99.0
		for y in range(2, 37):
			for x in range(2, 37):
				if pk.can_place("mark_" + e[0], Vector2i(x, y), 0) == "":
					var d := Vector2(x + 1.5, y + 1.5).distance_to(Vector2(e[1], e[2]))
					if d < bd: bd = d; best = Vector2i(x, y)
		if best.x < 0: print("kein Platz ", e); continue
		var m: Landmark = pk.place("mark_" + e[0], best, 0, true); var n := 0
		for k in 900:
			var c := best + Vector2i(randi_range(-7, 9), randi_range(-7, 9)); var id: String = Themes.T[e[0]].deco[n % 6]
			var near := false
			for d in Park.DIRS: near = near or pk.is_path(c + d)
			if n < 22 and (near or k > 500) and pk.can_place(id, c, 0) == "" and pk.themes.near(Vector2(c) + Vector2(0.5, 0.5)) == m: pk.place(id, c, randi() % 4, true); n += 1
	sim(30)
	pk.themes.count()
	for m in pk.themes.marks: print(m.theme, " ", m.stars, " Sterne ", m.have, " bei ", m.position)
	main.hud._theo.visible = false
	for m in pk.themes.marks:
		main.rig.jump(m.position + Vector3(0, 1, 2), 0.5, 0.52, 34); await shot("t_" + m.theme, 6)
	main.hud.show_building(pk.themes.marks[0]); await shot("t_info", 6); main.hud.show_building(null)
	main.rig.jump(Vector3(0, 0, 0), 0.0, 0.9, 80); await shot("t_alle", 6)
	Game.day = 0.74; main.rig.jump(pk.themes.marks[2].position, 0.3, 0.45, 28); await shot("t_nacht", 8)

func shows() -> void:
	var pk: Park = main.park
	for b in pk.buildings.duplicate():
		if b.def.cat == "deco" and b.id != "bin": pk.remove(b, false)
	for id in ["stage", "puppet"]: main._squeeze(id); print(id, " ", pk.count(id))
	if pk.count("stage") == 0:
		for b in pk.buildings.duplicate():
			if b.id in ["giraffe", "bees", "cups", "bumper"]: pk.remove(b, false)
		main._squeeze("stage"); print("stage ", pk.count("stage"))
	pk.place("mark_pirate", Vector2i(-99, -99), 0, true) if false else null
	sim(40)
	var st: StageRide = pk.buildings.filter(func(b): return b.id == "stage")[0]; var pu: StageRide = pk.buildings.filter(func(b): return b.id == "puppet")[0]
	main.hud._theo.visible = false
	for a in 3:
		for i in 900:
			sim(0.1)
			if st.state == Ride.RUN and st.run_t > 6 and st.act == a: break
		main.rig.jump(st.position + Vector3(0, 1.5, 0), st.rotation.y + 0.35, 0.42, 17); await shot("s_akt%d" % a, 5)
	for i in 900:
		sim(0.1)
		if pu.state == Ride.RUN and pu.run_t > 5: break
	main.rig.jump(pu.position + Vector3(0, 1, 0), pu.rotation.y + 0.3, 0.35, 12); await shot("s_kasper", 5)
	print("Bühne Gäste ", st.visits, " Geld ", st.income, " Kasper ", pu.visits)
	print("Parade: '", pk.parade.start(), "' Länge ", pk.parade._cum[-1], " Wagen ", pk.parade._floats.size())
	Game.day = 0.2; Game.day_auto = false
	for i in 260: sim(0.1); pk.parade.tick(0.1)
	main.rig.jump(pk.parade.at(pk.parade._s - 8).origin, 0.6, 0.4, 20); await shot("s_parade1", 5)
	for i in 200: sim(0.1); pk.parade.tick(0.1)
	main.rig.jump(pk.parade.at(pk.parade._s - 8).origin, -0.5, 0.6, 30); await shot("s_parade2", 5)
	var n := 0
	while pk.parade.active and n < 4000: sim(0.1); pk.parade.tick(0.1); n += 1
	print("Parade zu Ende nach ", 46 + n * 0.1, " s, Laune ", Game.happiness)
	main.hud.open_party(); await shot("s_menue", 5); main.hud.saves.close()

func star() -> void:
	main.hud.start_star(); var m: StarGame = main.hud._mini
	m._begin(); var n := 0; m.set_process(false)
	while m.phase == MiniGame.PLAY and n < 3000:
		n += 1; m.step(0.025)
		for q in m._notes:
			if q.hit == 0 and m._beat > q.t - 0.01 and randf() < 0.9: m.tap(q.lane)
		if n == 700: m.queue_redraw(); await shot("star1", 3)
	print("Bühnenstar: ", m._hits, "/", m._notes.size(), " Punkte ", m._score, " Sterne ", m._stars, " Zeit ", n * 0.025)
	for i in 80: m.step(0.05)
	m.queue_redraw(); await shot("star2", 3)

func forschung() -> void:
	var pk: Park = main.park; var q := pk.research
	Game.mode = "story"; Game.stars = 5; Game.money = 50000
	for b in pk.buildings.duplicate():
		if b.def.cat == "deco" and b.id != "bin": pk.remove(b, false)
	main.hud.open_park_book("lab"); await shot("l_ohne", 5)
	main._squeeze("lab"); print("Werkstatt ", pk.count("lab"), " Tempo ", q.speed())
	main.hud.open_park_book("lab"); await shot("l_wahl", 5)
	print("Vorschläge ", q.offers(), " Kosten ", q.offers().map(func(x): return Research.cost(x)), " Zeit ", q.offers().map(func(x): return Research.work(x)))
	var pick: String = q.offers()[0]; print("gesperrt vorher: ", not Game.is_unlocked(pick)); q.start(pick)
	for i in 600: q.tick(0.1); q.labs()[0].tick(0.1)
	main.hud.open_park_book("lab"); await shot("l_arbeit", 5); main.hud.close_park_book()
	main.hud.visible = false
	main.rig.jump(q.labs()[0].position + Vector3(0, 1.5, 0), q.labs()[0].rotation.y + 0.4, 0.4, 15); await shot("l_haus", 5)
	main.hud.visible = true
	for i in 2400: q.tick(0.1)
	await shot("l_fertig", 5); print("danach frei: ", Game.is_unlocked(pick))
	for id in Research.IDEAS: q.done[id] = true
	sim(120); print("mit allen Ideen: Gäste ", Game.guests, " Laune ", Game.happiness, " Müllmonster fasst ", pk.bin_max(), " wert ", pk.desk.fair())
	var d = JSON.parse_string(JSON.stringify(pk.to_dict())); print("gespeichert ", d.research.done.size(), " ", d.parade)

func familien() -> void:
	var pk: Park = main.park; var cr := pk.crowd
	Game.stars = 6
	var f := cr.families(); print("Familien ", f.size(), " von ", cr.list.size())
	for k in 12:
		sim(20); f = cr.families()
		var tog := 0; var st := {}
		for x in f:
			if x.together(): tog += 1
			for g in x.list: st[g.state] = int(st.get(g.state, 0)) + 1
		var hand := 0
		for g in cr.list:
			if g.fam and g.pose == 1 and g.fam.hands(g) > 0: hand += 1
		print("t", (k + 1) * 20, " Familien ", f.size(), " beisammen ", tog, " Hand ", hand, " Zustände ", st, " Laune ", int(Game.happiness), " Karten ", pk.desk.today)

func verlaufen() -> void:
	var pk: Park = main.park; var cr := pk.crowd
	Game.stars = 6; sim(30)
	for who in ["", "boss", "player"]:
		cr._lose_t = 0.0; cr.lost = null
		var n := 0
		while cr.lost == null and n < 400: sim(0.5); n += 1
		var f := cr.lost
		if f == null: print("kein Kind"); return
		print(who, " weg: ", f.lost.name, " Familie ", f.name, " ", f.list.size())
		n = 0
		while f.stage != "cry" and n < 200: sim(0.5); n += 1
		print("  weint nach ", n * 0.5, " Abstand ", f.lost.pos.distance_to(f.lead.pos))
		main.rig.jump(f.lost.pos, 0.6, 0.45, 9.0); await shot("v_%s_weint" % who, 6)
		if who == "boss":
			main.hud._show_lost(); await shot("v_karte", 6); f.bring("boss")
		elif who == "player":
			main.hud._enter_walk(); await shot("v_pfeil", 8)
			var p := cr.player; p.pos = f.lost.pos + Vector3(0.6, 0, 0.6); p.cell = Park.cell_of(p.pos); main.hud._refresh_guest()
			print("  Aktionen ", p.actions().map(func(a): return a.text)); p.actions()[0]["do"].call()
			await shot("v_hand0", 6)
			n = 0
			while f.lost and n < 1500:
				var c := pk.step_toward(p.cell, f.lead.cell); var t := Park.pos_of(c)
				p.pos = p.pos.move_toward(Vector3(t.x, 0, t.z), 0.3); p.yaw = atan2(t.x - p.pos.x, t.z - p.pos.z) if p.pos.distance_to(t) > 0.1 else p.yaw; p.cell = Park.cell_of(p.pos); sim(0.1); n += 1
				if n == 25: await shot("v_hand", 4)
			await shot("v_da", 6); print("  Taschengeld ", p.money)
		var m := Game.money; n = 0
		while f.lost and n < 600: sim(0.5); n += 1
		print("  gefunden nach ", n * 0.5, " +", Game.money - m, " Stat ", Game.stats.get("lost_kids", 0))
	main.hud.leave_special()

func famfoto() -> void:
	var pk: Park = main.park; var cr := pk.crowd
	sim(25); main.hud.visible = false
	var i := 0
	for f in cr.families():
		if f.list.size() >= 3 and f.together() and f.lead.state == Guest.WALK and f.lead.goal != null:
			sim(0.6); main.rig.jump(f.lead.pos + Vector3(0, 0.4, 0), f.lead.yaw + 0.5, 0.35, 6.0); await shot("fam%d" % i, 3); i += 1
			if i > 3: return

func jahr() -> void:
	var pk: Park = main.park
	for s in Season.LIST:
		pk.season.fix = s; pk.season.shift = 1; pk.season.update(true); sim(4)
		main.hud.visible = false
		main.rig.jump(Vector3(0, 1, 34), 0.25, 0.32, 26); await shot("j_%s_tor" % s, 40)
		main.rig.jump(Vector3(0, 0, 4), 0.5, 0.62, 62); await shot("j_%s_weit" % s, 6)
	print("versteckt ", pk.season.hunt.size())

func suchen() -> void:
	var pk: Park = main.park; var se := pk.season
	se.fix = "winter"; se.shift = 1; se.update(true)
	main.hud.open_day(); await shot("s_tag", 4); main.hud._close_day()
	main.hud.open_settings(); await shot("s_einst", 4); main.hud._settings.queue_free(); main.hud._settings = null
	main.hud._enter_walk(); var p := pk.crowd.player
	var n := 0
	while not se.hunt.is_empty() and n < 20:
		p.pos = se.hunt[0].position + Vector3(2.2, 0, 1.0); p.pos.y = 0; 
		if n == 0: main.rig.yaw = 0.8; await shot("s_fund", 6)
		p.pos = se.hunt[0].position; p.pos.y = 0; await get_tree().process_frame; n += 1
	await shot("s_alle", 6)
	print("gefunden ", se.got, " Rucksack ", Game.bag, " Stat ", Game.stats.get("hunts", 0))
	pk.director.day_no = 3; se.fix = ""; se.update(); print("Tag 3: ", se.now, " Fest ", se.fest); pk.director.day_no = 4; se.update(); print("Tag 4: ", se.now, " Fest ", se.fest, " noch ", se.days_to_fest())
	var d = JSON.parse_string(JSON.stringify(pk.to_dict())); print(d.season)
	pk.director._set_weather("snow"); await shot("s_schnee", 90)

func baum() -> void:
	var pk: Park = main.park
	for b in pk.buildings:
		if b.id in ["tree", "palm", "pine"]:
			print(b.id, " leafy ", b.mat.get_shader_parameter("leafy"), " Teile ", b.get_children().map(func(c): return [c.get_class(), c.mesh.resource_path if c is MeshInstance3D else "", c.material_override == b.mat if c is MeshInstance3D else null])); break

func klein() -> void:
	Game.mission = 49
	var pk: Park = main.park; var h = main.hud
	Game.touch = true; h._fit(); Game.mode = "story"; Game.stars = 40; Game.money = 90000
	pk.season.fix = "winter"; pk.season.shift = 1; pk.season.update(true); sim(5)
	await shot("h_start", 6)
	h.open_tray("ride"); await shot("h_bahnen", 4); h.open_tray("deco"); await shot("h_deko", 4); h.open_tray("staff"); await shot("h_helfer", 4); h.close_tray()
	h.open_party(); await shot("h_feier", 4); h.saves.close()
	main._squeeze("lab"); h.open_park_book("lab"); await shot("h_erfinden", 4); h.close_park_book()
	h.open_settings(); await shot("h_einst", 4); h._settings.queue_free(); h._settings = null
	h.open_day(); await shot("h_tag", 4); h._close_day()
	pk.crowd._lose_t = 0.0; var n := 0
	while (pk.crowd.lost == null or pk.crowd.lost.stage != "cry") and n < 200: sim(0.5); n += 1
	h._place_lost(); await shot("h_kind", 6); h._show_lost(); await shot("h_kind2", 6)
	h._enter_walk(); await shot("h_besuch", 8)

func rechnen() -> void:
	sim(90)
	var cr: Crowd = main.park.crowd; var a := Time.get_ticks_usec()
	for i in 200: cr.tick(0.016)
	var b := Time.get_ticks_usec()
	for i in 200: cr.draw()
	print("Leute ", cr.list.size(), " denken ", (b - a) / 200000.0, " ms, zeichnen ", (Time.get_ticks_usec() - b) / 200000.0, " ms je Bild")

func plaetze() -> void:
	# Spielstände: umziehen, sichern, beschädigen, wiederherstellen
	for n in 3: Saves.erase(n + 1)
	Game.mode = "story"; Game.mission = 99; Game.park_name = "Glitzerhausen"; Game.stars = 7; Saves.use(2); main.world.set_sign(Game.park_name)
	print("gespeichert ", Game.save_game(), " ", Saves.info(2)); Game.save_game()
	var t := Saves.pack(Saves.read(2)); print("Sicherung ", t.length(), " Zeichen, roh ", JSON.stringify(Saves.read(2)).length())
	print("zurück ", JSON.stringify(Saves.unpack(t + "\n")) == JSON.stringify(Saves.read(2)), " Unsinn ", Saves.unpack("hallo"), Saves.unpack(Saves.MARK + "20:abcd"), Saves.unpack(Saves.MARK + "99:%%%"))
	var f := FileAccess.open(Saves.path(2), FileAccess.WRITE); f.store_string("{kaputt"); f.close()
	print("aus Kopie ", Saves.info(2).get("name"), " frei ", Saves.free_slot(), " Name ", Saves.clean("  <b>Theo's Wüsten-Park 2000 Ü!"))
	f = FileAccess.open(Saves.OLD, FileAccess.WRITE); f.store_string(JSON.stringify({"v": 5, "mission": 3, "stars": 3, "park": {"b": []}})); f.close(); Saves.setup()
	print("alt übernommen ", Saves.info(1), " ", FileAccess.file_exists(Saves.OLD))
	main.rig.jump(Vector3(0, 4, 38), 0.0, 0.2, 18); main.hud.visible = false; await shot("p_tor", 6); main.hud.visible = true
	main.hud._show_game(false); main.hud.open_menu(); await shot("p_menu", 5)
	main.hud.saves.open_list(); await shot("p_liste", 5)
	main.hud.saves._name_it({"mode": "free", "demo": false}); await shot("p_name", 5)
	Saves.write(Saves.read(2), 3); main.hud.saves._pick_slot({}); await shot("p_voll", 5)
	for n in 3: Saves.erase(n + 1)

func _reload(job := {"load": true}) -> void:
	main.queue_free(); await get_tree().process_frame; await get_tree().process_frame
	(load("res://scripts/main.gd") as GDScript).set("next", job)
	main = load("res://scenes/main.tscn").instantiate(); add_child(main)

func fern() -> void:
	var ids: Array = Array(OS.get_cmdline_user_args()).slice(2)
	Saves.use(3); Game.stars = 60
	for id: String in ids:
		Game.stars = 60; Game.money = 900000; print(id, " Überfahrt ", Game.travel(id)); await _reload()
		await shot("i_%s_an" % id, 8)
		main.hud.saves.close(); main.hud.visible = false
		var pk: Park = main.park; Game.mode = "free"
		for r in [[10, 11, 14, 30], [28, 29, 14, 30], [10, 29, 29, 30], [10, 29, 14, 15], [19, 20, 14, 30]]:
			for y in range(r[2], r[3] + 1):
				for x in range(r[0], r[1] + 1):
					var c := Vector2i(x, y); var b := pk.building_at(c)
					if b: pk.remove(b, false)
					pk.set_path(c, true)
		pk.paths_changed()
		if ids.size() == 1 and id == "jungle": Saves.erase(3); return
		for b in ["husky", "angler", "skate", "polar", "snowtower", "skilift", "aurora", "iglu", "cactus", "snake", "funnel", "oasis", "fennek", "caravan", "carpet", "scarab", "genie", "pyramid", "bob", "floe", "zip", "lily", "comet", "dream", "drink", "fries", "toilet"]:
			if Catalog.item(b).get("isle", id) != id: continue
			if id == "jungle":
				for k in pk.buildings.duplicate():
					if k.def.cat == "deco" and k.origin.x < 30 and k.origin.y > 6: pk.remove(k, false)
			print("  ", b, " ", main._squeeze(b))
		pk.crowd.prefill(80); pk.storm(Isles.now().mess) if Isles.now().has("mess") else null; sim(25)
		main.rig.jump(Vector3(0, 0, 4), 0.4, 0.55, 62); await shot("i_%s_weit" % id, 6)
		main.rig.jump(Vector3(0, 2, 12), 0.15, 0.2, 52); await shot("i_%s_flach" % id, 4)
		for b in pk.buildings:
			if b.def.has("isle"): main.rig.jump(b.position + Vector3(0, 1.8, 0), b.rotation.y + 0.45, 0.42, 17); sim(4); await shot("i_%s" % b.id, 3)
	Saves.erase(3)

func karte() -> void:
	Game.mode = "story"; Game.mission = 30; Game.stars = 30; Game.money = 42000
	main.hud.map.open(); await shot("k_1", 5); main.hud.map.open("desert"); await shot("k_2", 5); main.hud.map.open("deep"); await shot("k_3", 5)
	Saves.use(3); print("Reise ", Game.travel("desert"), " Geld ", Game.money); await _reload(); await shot("k_4", 6)
	print("jetzt ", Game.isle, " Aufgabe ", Game.missions()[Game.mission].text, " Geld ", Game.money, " wartet ", Game.away.keys(), " Post ", Game.away.home.income, " Kamele frei ", Game.is_unlocked("caravan"), " Teppich ", Game.is_unlocked("carpet"), " Bob ", Game.is_unlocked("bob"))
	main.hud.saves.close(); main.hud.open_tray("ride"); await shot("k_5", 4)
	print("zurück ", Game.travel("home")); await _reload(); print("daheim ", Game.isle, " Gebäude ", main.park.buildings.size(), " Aufgabe ", Game.mission, " Geld ", Game.money)
	Saves.erase(3)

func inselspiel() -> void:
	# der Roboter spielt auf einer fernen Insel: inselspiel desert 8
	var a := OS.get_cmdline_user_args(); H = 0.1; Saves.use(3); seed(4)
	Game.mode = "story"; Game.mission = 30; Game.stars = {"desert": 22, "snow": 30, "jungle": 38, "cloud": 46, "deep": 54, "dino": 62, "spuk": 70, "xmas": 78}[a[2]]; Game.money = 900000
	print("Reise ", Game.travel(a[2])); await _reload(); main.hud.saves.close()
	for id in ["snacks", "rides", "wins", "photos", "trash", "bumps", "cashed", "inventions", "parades", "lost_kids", "starred", "hunts", "trained"]: Game.stats[id] = 99
	Game.mission_done.connect(func(t, r): print("  geschafft: ", t, " +", r, " Tag ", main.park.director.day_no, " Sterne ", Game.stars))
	Game.say.connect(func(t): if "sturm" in t or "geschneit" in t or "Ranken" in t or "Wölkchen" in t or "Algen" in t: print("  ", t, " Haufen ", main.park.litter_count()))
	for r in [[10, 13, 30, 14], [10, 15, 11, 28], [29, 15, 30, 28], [12, 27, 14, 28], [25, 27, 28, 28], [19, 15, 20, 28], [19, 7, 20, 12], [4, 7, 35, 8]]:
		for y in range(r[1], r[3] + 1): for x in range(r[0], r[2] + 1):
			var b: Building = main.park.building_at(Vector2i(x, y))
			if b: main.park.remove(b, false)
	if a[2] == "jungle":
		pass
	road(10, 13, 30, 14); road(10, 15, 11, 28); road(29, 15, 30, 28); road(12, 27, 14, 28); road(25, 27, 28, 28); road(19, 15, 20, 28); road(19, 7, 20, 12); road(4, 7, 35, 8)
	main.park.director.day_over.connect(func(r): print("Tag ", r.day, " ein ", r.earn, " aus ", r.costs, " Gäste ", Game.guests, " Laune ", r.mood, " Kasse ", Game.money, " Haufen ", main.park.litter_count(), " gefegt ", main.park.swept, " Bahnen ", main.park.count_kinds("ride"), " Deko ", main.park.count_cat("deco")))
	while main.park.director.day_no <= int(a[3]): sim(7.0); bot()
	print("Post wäre ", Isles.worth(main.park.director.history)); Saves.erase(3)

func tagui() -> void:
	var pk: Park = main.park; var d := pk.director; var h = main.hud
	Game.mode = "story"; Game.mission = 99; Game.stars = 60; Game.money = 90000; sim(8)
	h.open_day(); await shot("t_tag", 5); h._close_day()
	d.day_no = 5; for i in 4: d.history.push_back({"day": i, "in": {"gate": 6000, "ride": 3000}, "visits": 600, "peak": 130, "mood": 74})
	d.t = 329.0; d.advance(1.5); await shot("t_bericht", 6); h._close_day()
	print("Liga heute ", pk.league.on, " ", pk.league.kind, " ", pk.league.foe, " Ziel ", pk.league.target)
	for w in Wishes.LIST: d.wish = w; h.days.open_wish(); await get_tree().process_frame
	await shot("t_wunsch", 5); h.saves.close(); d.wish_changed.emit(); await shot("t_knoepfe", 5)
	d.decide(true); print("Wirkung Gäste ", d.fx("guests"), " Laune ", d.fx("happy"), " ", d.buffs)
	d.t = 150.0; sim(5); h.open_park_book("league"); await shot("t_liga", 5); pk.league.help("tv"); h.close_park_book()
	print("mit Fernsehspot ", d.fx("guests"), " ich ", pk.league.mine(), " Gegner ", pk.league.theirs())
	pk.league.target = 1.0; d.t = 329.5; d.advance(1.0); await shot("t_sieg", 8); h._close_day()
	h.open_park_book("league"); await shot("t_liga2", 5); print("Platz ", pk.league.place(), " Pokale ", pk.league.cups)
	var s = JSON.parse_string(JSON.stringify(d.to_dict())); d.from_dict(s); print("geladen Platz ", pk.league.place(), " Ziel ", d.goal_text(), " ", d.goal.steps)


func freunde() -> void:
	var pk: Park = main.park; var h = main.hud
	Game.mode = "story"; Game.stars = 40; Game.mission = 99; Game.money = 50000
	Game.post_came.connect(func() -> void: pass)
	for k in 40:
		pk.crowd._rare_t = minf(pk.crowd._rare_t, 30.0)
		sim(25)
		if k % 10 == 9:
			pk.director.day_no += 1
			print("t", (k + 1) * 25, " Freunde ", Game.friends.size(), " Besuche ", Game.friends.map(func(f): return [f.name, f.visits, f.hearts, f.fav, f.wish]), " Post ", Game.post.size(), " bekannt im Park ", pk.crowd.families().filter(func(f): return f.friend > 0).size())
	print("Selten da: ", pk.crowd.list.filter(func(g): return g.rare != "").map(func(g): return g.name))
	for c in Game.post.slice(0, 8): print("  ", c.from, ": ", c.text, " +", c.coins)
	h._close_day(); await shot("f_knopf", 4)
	h.friends.open_card(0); await shot("f_karte", 6); h.saves.close()
	h.open_park_book("friends"); await shot("f_freunde", 6)
	for id in ["mia", "wolle", "blech", "zwinker", "schlapp"]: Game.album[id] = 2
	h.open_park_book("album"); await shot("f_album", 6); h.close_park_book()
	Game.pet = {"egg": 1}; pk.pet.refresh(); main.rig.jump(Vector3(1.4, 0, 33), 0.3, 0.5, 9.0); await shot("f_ei", 6)
	h.friends.open_egg(); await shot("f_egg", 6)
	h.friends._hatch("dragon"); await shot("f_pet", 6); print(pk.pet.care(true), " ", pk.pet.care(false), " ", pk.pet.care(false)); h.saves.close()
	h._close_day(); main.rig.jump(pk.pet.position, 0.3, 0.5, 9.0); await shot("f_tier", 10)
	await click(get_viewport().get_visible_rect().size * 0.5); await shot("f_tippen", 6); h.saves.close()
	var ra: Guest = pk.crowd.list[5]; Rares.dress(ra, "maeh"); ra.fam = null; ra.pos = pk.pet.position + Vector3(1, 0, 0.5); ra.met = false; pk.crowd._rare_t = 0.0; pk.crowd._rare(0.1); await shot("f_selten", 5)
	h.friends.open_parade(); await shot("f_parade", 6); h.saves.close()
	var c: Building = null
	for b in pk.buildings:
		if b.id == "carousel": c = b
	c.set_nick("Theos Wirbelwind"); main.rig.jump(c.position, 0.2, 0.35, 24.0); await shot("f_name", 6)
	for b in pk.buildings:
		if b.id in ["ferris", "ice", "octo"]: b.set_nick({"ferris": "Omas Riesenrad", "ice": "Schleckerladen", "octo": "Ööö"}[b.id]); c = b if b.id == "ferris" else c
	main.rig.jump(c.position, 0.2, 0.5, 34.0); await shot("f_name3", 6)
	h.show_building(c); await shot("f_name2", 6)
	h.friends.open_share(Game.to_dict()); await shot("f_teilen", 6); h.saves.close()
	var s = JSON.parse_string(JSON.stringify(Game.to_dict())); Game.apply(s); print("geladen ", Game.friends.size(), " ", Game.post.size(), " ", Game.album.size(), " ", Game.pet)


func teilen() -> void:
	Game.pet = {"kind": "cat", "name": "Socke", "care": 9}; Game.park_name = "Theos Rummel"; main.park.buildings[0].set_nick("Lila Laune")
	var d := Game.to_dict(); var code := Share.from_save(d)
	FileAccess.open("/tmp/code.txt", FileAccess.WRITE).store_string(code)
	print("Code ", code.length(), " Zeichen, Gebäude ", main.park.buildings.size(), " Wege ", main.park.path.count(1))
	var s := Share.read("schau mal " + Share.HOME + code + "\n"); print("gelesen ", not s.is_empty())
	for bad in ["", "K1-", "K1-99-AAAA", code.left(200), code.replace("a", "b"), "K1-999999999-AAAA", "K1-20-....", "hallo"]: print("Müll leer: ", Share.read(bad).is_empty())
	var evil := {"n": "<b>[url]x", "i": 7, "l": 99, "w": [1, 2, "x", 5, 5, 900, null], "k": ["carousel", "cleaner", "gibtsnicht", "coaster"], "b": [[0, 1e9, -5, 9], ["x", 1, 2, 3], 5, [2, 1, 1, 0], [3, 20, 20, 0, 99, -4, {}, [[1, 2], [1e30, 0, 0, 1], ["a", 0, 0, 0]]]], "e": [1, "travel_bus", null], "t": ["dog", 5, "x"], "g": "viel"}
	var n0: int = main.park.buildings.size()
	await _reload({"visit": s}); var pk: Park = main.park
	var left := {}
	for e in d.park.b: left["%s %d %d" % [e.id, e.x, e.y]] = true
	for b in pk.buildings: left.erase("%s %d %d" % [b.id, b.origin.x, b.origin.y])
	print("fehlt ", left.keys(), " ", pk.can_place("ferris", Vector2i(9, 27), 0))
	print("im Besuch: ", Game.mode, " ", Game.park_name, " Gebäude ", pk.buildings.size(), "/", n0, " Wege ", pk.path.count(1), " Name ", pk.buildings[0].nick, " Tier ", Game.pet, " Spieler ", pk.crowd.player != null)
	sim(30); await shot("v_da", 8); print("gespeichert? ", Game.save_game())
	main.hud.leave_special(); await shot("v_heim", 5); main.hud.saves.close()
	main.hud.friends.ask_travel(s); await shot("v_frage", 5)
	await _reload({"visit": evil}); print("böser Code: Gebäude ", main.park.buildings.size(), " Name ", Game.park_name, " Insel ", Game.isle, " Land ", main.park.land); sim(20); print("läuft")


func handy2() -> void:
	# neue Fenster auf kleinen Bildschirmen; Seitenrand prüfen
	var pk: Park = main.park; var h = main.hud; var tag := "h" if get_viewport().get_visible_rect().size.x < get_viewport().get_visible_rect().size.y else "q"
	Game.mode = "story"; Game.stars = 40; Game.mission = 99; Game.money = 50000; Game.pet = {"kind": "penguin", "name": "Fips", "care": 9}; pk.pet.refresh()
	for i in 6: Game.friends.push_back({"id": i + 1, "name": "Pusteblume", "hearts": i, "visits": i, "fav": "carousel", "last": 0, "who": [], "wish": "" if i % 2 else "whale"}); Game.post.push_back({"from": "Pusteblume", "id": i + 1, "day": 1, "pic": "whale", "text": "Das war der schönste Tag überhaupt! „Schaukelwal“ ist einfach das Beste. PS: Baut ihr mal „Weltraumrad“? Das wäre toll!", "new": true, "coins": 1500, "mood": 80})
	h._close_day()
	var todo := {"karte": func(): h.friends.open_card(0), "freunde": func(): h.open_park_book("friends"), "album": func(): h.open_park_book("album"), "liga": func(): h.open_park_book("league"), "tier": func(): h.friends.open_pet(), "ei": func(): Game.pet = {"egg": 1}; h.friends.open_egg(), "parade": func(): h.friends.open_parade(), "teilen": func(): h.friends.open_share(Game.to_dict()), "liste": func(): h.saves.open_list(), "welt": func(): h.map.open(), "tag": func(): h.open_day(), "wunsch": func(): pk.director.wish = Wishes.LIST.keys()[0]; h.days.open_wish(), "einst": func(): h.open_settings()}
	for k in todo:
		todo[k].call(); await shot(tag + "_" + k, 5)
		h.saves.close(); h.close_park_book(); h._close_day()
		for p in ["close"]: if h.map.has_method(p): h.map.close()
	await _reload({}); await shot(tag + "_menu", 8)


func schilder() -> void:
	var pk: Park = main.park; var c: Building
	main.hud._close_day()
	for b in pk.buildings:
		if b.id in ["ferris", "ice", "octo", "carousel"]: b.set_nick({"ferris": "Omas Riesenrad", "ice": "Schleckerladen", "octo": "Ööö", "carousel": "Theos Wirbelwind"}[b.id]); c = b if b.id == "ferris" else c
	main.rig.jump(c.position, 0.2, 0.5, 34.0); await shot("f_name3", 6)


func moebel() -> void:
	var pk: Park = main.park; main.hud._close_day(); var n := 0
	for x in range(8, 32):
		var c := Vector2i(x, 30)
		if pk.is_path(c) and n < 9:
			var id: String = ["bench", "lamp", "bin", "swingseat", "planter", "lounger", "drinkwell", "signpost", "bench"][n]
			print(id, " ", c, " ", pk.can_place(id, c, 2)); 
			if pk.can_place(id, c, 2) == "": pk.place(id, c, 2, true); n += 1
	for g in pk.crowd.list: g.tired = 80.0
	for i in 5: pk.add_litter(Vector2i(19, 32 + i % 3), Park.pos_of(Vector2i(19, 32 + i % 3)) + Vector3(0.3 * i - 0.5, 0, 0.2), ["cup", "paper", "sick", "peel", "pee"][i])
	sim(25)
	for g in pk.crowd.list: if g.state == Guest.SPOT: print(g.spot.kind, " ", g.spot.b.id, " müde ", int(g.tired))
	var f := Park.pos_of(Vector2i(15, 31))
	main.rig.jump(f, 0.15, 0.6, 17); await shot("s_nah", 6)
	for g in pk.crowd.list: g.show(["heart", "sleepy", "burger", "sick", "toilet", "seat"].pick_random(), 9.0)
	main.rig.jump(f, 0.15, 0.5, 11); await shot("s_blase", 4)
	main.rig.jump(f + Vector3(6, 0, 3), 0.15, 0.9, 30); await shot("s_mittel", 4)
	main.rig.jump(f + Vector3(6, 0, 3), 0.15, 0.9, 80); await shot("s_weit", 4)
	sim(120); print("im Schnitt müde ", pk.crowd.list.reduce(func(a, g): return a + g.tired, 0.0) / pk.crowd.list.size(), " sitzen ", pk.crowd.list.filter(func(g): return g.state == Guest.SPOT and g.spot.get("kind", "") == "sit").size())
	var d = JSON.parse_string(JSON.stringify(pk.to_dict())); print("Straße ", pk.street.size())
	pk.set_path(Vector2i(pk.street.keys()[0]), false); pk.paths_changed(); print("nach Wegabriss ", pk.street.size())
func vortor() -> void:
	var o: Outside = main.park.outside
	for i in 10:
		sim(12.0)
		print("t ", i, " Gäste ", main.park.crowd.list.size(), " gebracht ", o.brought, " Autos ", o.cars.size(), " geparkt ", o.cars.filter(func(c): return c.stage == "parked").size(), " Leute je Bau ", o.sites.values().map(func(s): return "%s %d" % [s.kind, s.full]))
	main.hud._top.visible = false; main.hud._bottom.visible = false; main.hud._theo.visible = false
	for e in [["v_alles", Vector3(0, 0, 50), 0.0, 0.62, 78.0], ["v_rechts", Vector3(22, 0, 51), 0.35, 0.5, 38.0], ["v_links", Vector3(-20, 0, 51), -0.4, 0.5, 40.0], ["v_meer", Vector3(-14, 0, 60), 2.6, 0.4, 46.0]]:
		main.rig.jump(e[1], e[2], e[3], e[4]); await shot(e[0], 4)
func team() -> void:
	var pk: Park = main.park
	if pk.count("crew") == 0: print("Pausenhaus: ", spot("crew"))
	for i in 10:
		sim(20.0)
		print(pk.staff.list.map(func(h): return "%s %d %s %d/%d" % [h.name, h.energy, h.stage, h.jobs, h.wage()]))

func flaeche() -> void:
	# alle neuen Tafeln: <Vorsilbe>
	var a := OS.get_cmdline_user_args(); var t: String = a[2] if a.size() > 2 else "o"
	var h: Hud = main.hud; var pk: Park = main.park
	sim(30); h._close_day()
	await shot(t + "_start", 8)
	h._on_cat("build"); await shot(t + "_bau", 6)
	h.open_tray("out"); await shot(t + "_tor", 6)
	h.town.pick("hangar"); await shot(t + "_platz", 10); main.tools.set_tool(0)
	h.open_tray("staff"); await shot(t + "_helfer", 6)
	h.team.open_hire("cleaner"); await shot(t + "_bewerber", 6); h.saves.close()
	h.team.open_list(); await shot(t + "_team", 6); h.saves.close()
	h.team.show_helper(pk.staff.list[0]); await shot(t + "_person", 8)
	h.town.show_site(pk.outside.sites.values().filter(func(q): return q.kind == "park")[0].plot); await shot(t + "_parkhaus", 8)
	for b in pk.buildings: if b.id == "ferris": h.show_building(b); main.rig.focus = b.position; main.rig.dist = 40.0
	await shot(t + "_bahn", 8); h._more = true; h.show_building(h._info_b); await shot(t + "_mehr", 8)
	h._upgrade(h._info_b) if h._info_b.level < 3 else null; sim(4); await shot(t + "_umbau", 8); h._more = false; h.show_building(null)
	h.show_guest(pk.crowd.list[5]); await shot(t + "_gast", 8); h.show_building(null)
	h.open_more(); await shot(t + "_menue", 6); h.saves.close(); h.open_party(); await shot(t + "_feiern", 6); h.saves.close()
	Game.mode = "story"; Game.money = 900; Game.stars = 9; Game.mission = 50; h.open_park_book("money"); await shot(t + "_geld", 6); h.close_park_book()
	h.team.broke(3000); await shot(t + "_leihen", 6); h._confirm.queue_free(); h._confirm = null
	h._enter_walk(); await shot(t + "_besuch", 10); h.leave_special(); await get_tree().process_frame
	for b in pk.buildings: if b is Coaster: main.tools.edit_track(b)
	await shot(t + "_baukasten", 10); main.tools.select_point(2); await shot(t + "_ball", 10)

func baukasten() -> void:
	# Bahn aus Teilen: <coaster|mono|river>
	var a := OS.get_cmdline_user_args(); var id: String = a[2] if a.size() > 2 else "coaster"
	var pk: Park = main.park; var t: BuildTools = main.tools; main.hud._close_day()
	var c := pk.place(id, Vector2i(10, 30), 2, true) as Coaster
	t.edit_track(c); await shot("b_%s0" % id, 6)
	for k in ["up", "up", "", "left", "left", "down", "left", "left", "hump"] + (["loop"] if id == "coaster" else []) + ["", "right"]:
		t.track_piece(k); await get_tree().process_frame
		print(k, " Punkte ", c.points.size(), " rot ", c.track.bad_count, " Länge ", int(c.track.length))
	await shot("b_%s1" % id, 40)
	t.track_piece("home"); await shot("b_%s2" % id, 50)
	print("heim: rot ", c.track.bad_count, " Spaß ", c.track.fun, " Länge ", c.track.length, " km/h ", c.track.max_v * 3.6, " Preis ", c.rest_price())
	if c.track.bad_count > 0: t.track_heal(); await shot("b_%s3" % id, 10); print("geheilt: rot ", c.track.bad_count)
	t.select_point(3); await shot("b_%s4" % id, 10)
	t.select_point(-1); t.finish_track(); print("fertig ", c.finished_track, " bezahlt ", c.paid)
	sim(12.0); main.rig.jump(c.position, 0.5, 0.45, 40); await shot("b_%s5" % id, 8)
	var ok := 0; var t0 := Time.get_ticks_msec()
	for i in 25: seed(i); c.points = CoasterTrack.magic(c); c.rebuild(); ok += int(c.valid())
	print("Zauberstab ok ", ok, "/25 in ", Time.get_ticks_msec() - t0, " ms Spaß ", c.track.fun, " Tempo ", c.track.max_v)
	c.finished_track = true; await shot("b_%s6" % id, 8)
	if c.points.size() > 2: main.hud._enter_ride(c); c.state = Ride.LOAD; c._begin() if c.has_method("_begin") else null; await shot("b_%s7" % id, 40)

func ziehen() -> void:
	# Baukasten mit der Maus: Teil, Schiene antippen, Pfeil ziehen, Ball ziehen, zurücknehmen
	var pk: Park = main.park; var t: BuildTools = main.tools; main.hud._close_day()
	var c := pk.place("coaster", Vector2i(14, 16), 0, true) as Coaster
	t.edit_track(c); t.track_magic(); await shot("z0", 60); var n := c.points.size()
	main.rig.jump(c.position + Vector3(0, 0, -6), 0.0, 0.7, 44); await shot("z0", 20)
	var k := 0
	for i in range(40, c.track.pos.size()): if c.track.seg[i] == 3 and not c.track.in_loop[i]: k = i; break
	await click(main.rig.cam.unproject_position(c.track.pos[k + 4])); await shot("z1", 8); print("geteilt ", n, " -> ", c.points.size(), " gewählt ", t.sel)
	var y: float = c.points[t.sel].p.y; var q: Vector2 = main.rig.cam.unproject_position(t._pole.position + Vector3.UP * 1.4)
	await click(q, Vector2(0, -70)); await shot("z2", 8); print("Pfeil: ", y, " -> ", c.points[t.sel].p.y, " gewählt ", t.sel)
	var p: Vector3 = c.points[t.sel].p; await click(main.rig.cam.unproject_position(p), Vector2(60, 0)); print("Ball: ", p, " -> ", c.points[t.sel].p); await shot("z3", 8)
	var h := t._hist.size(); t.track_undo(); t.track_undo(); t.track_undo(); t.track_undo(); await shot("z4", 8); print("zurück ", h, " -> ", t._hist.size(), " Punkte ", c.points.size())
	t.track_magic(); t.cancel_track(); print("abgebrochen: Punkte ", c.points.size(), " fertig ", c.finished_track)

func nahtor() -> void:
	var pk: Park = main.park; var o: Outside = pk.outside; main.hud._close_day()
	pk.season.choose("summer"); pk.staff.hire("guard", true); pk.staff.hire("guard", true)
	print("Pausenhaus ", spot("crew")); var cr: CrewHouse
	for b in pk.buildings: if b is CrewHouse: cr = b
	for h in pk.staff.list: h.energy = 20.0
	pk.staff.list[0].learn = "speed"; pk.staff.list[1].learn = "skill"
	for i in 8: sim(5.0); print(o.cars.map(func(c): return c.stage), " Pause ", cr.used.size(), " lernt ", pk.staff.list[0].hidden, pk.staff.list[1].hidden)
	main.hud._top.visible = false; main.hud._bottom.visible = false; main.hud._theo.visible = false; main.hud._toasts.visible = false
	main.rig.jump(cr.position, cr.rotation.y + 0.3, 0.5, 13.0); await shot("n_pause", 6)
	main.rig.jump(Vector3(20, 0, 51), 0.25, 0.42, 26.0); await shot("n_park", 6)
	main.rig.jump(Vector3(10, 0, 50), -0.3, 0.4, 22.0); o.sites.R1.t = 7.2; sim(2.5); await shot("n_bus", 6)
	main.rig.jump(Vector3(-15, 0, 58), 0.2, 0.42, 34.0); for q in o.sites.values(): q.t = 6.5
	sim(3.0); await shot("n_meer", 6)
	main.rig.jump(Vector3(0, 0, 46), 0.0, 0.5, 60.0); sim(4.0); await shot("n_alles", 6)
	Game.day = 0.74; await shot("n_nacht", 10)
	print("Stufe 3: "); for q in o.sites.values(): if not q.deco(): q.level = 3; o._dress(q)
	o.road = 3; o._dress_road(); Game.day = 0.25; sim(8.0); main.rig.jump(Vector3(0, 0, 52), 0.0, 0.55, 66.0); await shot("n_mega", 10)

func last() -> void:
	# Wie viel muss die Grafikkarte zeichnen? Je Stufe
	main.hud._close_day()
	for q in [0, 1, 2, 3]:
		if true: Look.level = q
		else: pass
		main.hud.apply_quality()
		for e in [["weit", Vector3(0, 0, 10), 70.0], ["nah", Vector3(0, 0, 16), 24.0]]:
			main.rig.jump(e[1], 0.3, 0.7, e[2]); for i in 6: await get_tree().process_frame
			await shot("l_%s%d" % [e[0], q], 2)
			print("Stufe ", q, " ", e[0], " Aufrufe ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " Dreiecke ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " Dinge ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME))
	for t in ["TEXTURE", "BUFFER", "VIDEO"]: print(t, " MB ", RenderingServer.get_rendering_info(RenderingServer.get("RENDERING_INFO_%s_MEM_USED" % t)) / 1048576.0)

func lehre() -> void:
	# kurze Einführungen: folgt der Hand. <track|works|outside|crew|school|bench>
	var a := OS.get_cmdline_user_args(); var pk: Park = main.park; var h: Hud = main.hud
	for k in a.slice(2):
		Look.learned = []; Lessons._pause = 0.0; Lessons._tries = {}; Game.mode = "story"; Game.stars = 12; Game.money = 90000; Game.mission = 20; h.show_building(null); h.close_tray(); h._close_day()
		match k:
			"track": main.tools.edit_track(pk.place("coaster", Vector2i(24, 16), 2, true))
			"works":
				var b := pk.place("carousel", Vector2i(8, 32), 2, true); h._upgrade(b)
			"outside": h.open_tray("out")
			"crew": pk.staff.hire("cleaner", true).energy = 15.0
			"school":
				if pk.count("crew") == 0: spot("crew")
				pk.staff.hire("cleaner", true)
			"watch":
				pk.director.day_no = 5; Game.stars = 12; pk.director.note("extra", "stolen"); var ra := pk.rascals.arrive(); ra.wait = 999.0; ra.nerve = 999.0
			"area":
				Game.stats["trained"] = 2; pk.director.day_no = 5; for q in 3: pk.staff.hire(["cleaner", "mechanic", "watch"][q], true).energy = 100.0
				if pk.count("crew") == 0: spot("crew")
			"bench":
				for b in pk.benches.duplicate(): pk.remove(b)
				pk.crowd.prefill(30); for g in pk.crowd.list: g.tired = 90.0
		var last := -1; var n := 0; var seen := false
		while n < 70:
			n += 1
			await ruhe(40)
			var g: Guide = h._guide
			if g == null:
				if seen: break
				Lessons.tick(h, 0.6); continue
			seen = true
			if h._confirm:
				for q in h._confirm.find_children("*", "Button", true, false): if q.text == "Los geht's!": await click(get_viewport().get_final_transform() * q.get_global_rect().get_center())
				continue
			if g.step != last: last = g.step; print(k, " ", g.step + 1, "/", g._steps.size(), ": ", g._text.text.left(70), " ", g._at.round()); await shot("le_%s%d" % [k, g.step], 3)
			if n > 12 and n % 6 == 0: print("  hängt: ", g._at, " Text ", g._panel.get_global_rect(), " Knopf ", g._next.get_global_rect(), " frage ", h._confirm)
			if k == "area" and g.step == 2 and n % 3 == 0:
				if h.tools.who.turf.is_empty(): await click(at(Vector2i(17, 26)), at(Vector2i(23, 34)) - at(Vector2i(17, 26)))
				else: h.tools.set_tool(0)
			if g._at.x > -900: await click(get_viewport().get_final_transform() * g._at)
			sim(0.5)
		print("== ", k, " gezeigt ", seen, " beendet ", h._guide == null, " gelernt ", Look.learned, " Runden ", n)
		if h._guide: h._guide.finish(false)
		main.tools.set_tool(0)


func aufregung() -> void:
	# jede Aufregung mit jedem Ausweg einmal durchspielen
	sim(40)
	Game.money = 200000
	var pk: Park = main.park
	for k in Trouble.LIST:
		for i in 3:
			print("- ", k, " ", pk.trouble._fits(k))
			pk.trouble.start(k)
			sim(4.0)
			var ev: int = Game.money
			print("   gewählt ", pk.trouble.choose(i), " ", pk.trouble.info().opts[i][1] if pk.trouble.id != "" else "fertig", " Kosten ", ev - Game.money, " offen ", pk.trouble.left(), " Meldung: ", pk.trouble.note_text())
			var t := 0
			while pk.trouble.id != "" and t < 260: sim(2.0); t += 2
			print("   Ende nach ", t, " s, Wirkungen ", pk.director.buffs.map(func(b): return [b.who, b.fx, b.until]), " dark ", pk.trouble.dark, " dry ", pk.trouble.dry, " strike ", pk.trouble.strike, " Kinder ", pk.trouble.spots.size())
			pk.director.buffs.clear()

func aufbild() -> void:
	# Bilder: Fenster und Szene
	sim(40)
	Game.money = 20000
	var pk: Park = main.park; var h: Hud = main.hud
	for k in Trouble.LIST:
		pk.trouble.start(k); sim(3.0)
		h.trouble.open(); await get_tree().create_timer(0.6).timeout; await shot("tr_%s_a" % k)
		h.saves.close(); h.trouble._asking = false
		pk.trouble.hold = false; pk.trouble.t = 8.0
		if k in ["power", "pipe", "gulls", "rival", "storm"]: pk.trouble.choose(0 if k in ["gulls", "storm"] else 1)
		h.trouble._press(); await get_tree().create_timer(0.8).timeout; 
		h.saves.close(); h.trouble._asking = false
		if k == "strike": main.rig.jump(Vector3(0, 0, 29), 0.35, 0.5, 20.0)
		if k == "gulls": main.rig.jump(pk.trouble.spots[0].p, 0.35, 0.5, 18.0)
		sim(2.0 if k != "strike" else 30.0); await get_tree().create_timer(0.3).timeout; await shot("tr_%s_b" % k)
		pk.trouble.end(false); pk.director.buffs.clear()

func aufklein() -> void:
	# kleine Bildschirme: Entscheidung und Einstellungen
	sim(30); Game.money = 20000
	var w := str(int(main.hud.root.size.x))
	main.park.trouble.start("strike"); sim(1.0); main.hud.trouble.open()
	await get_tree().create_timer(0.6).timeout; await shot("ak_%s_a" % w)
	main.hud.saves.close(); main.park.trouble.hold = false; main.park.trouble.t = 9.0
	main.rig.jump(Vector3(0, 0, 29), 0.35, 0.5, 22.0); sim(25.0); await get_tree().create_timer(0.4).timeout; await shot("ak_%s_b" % w)
	main.park.trouble.end(true)
	main.hud.open_settings(); await get_tree().create_timer(0.6).timeout; await shot("ak_%s_c" % w)

func lehreplatz() -> void:
	# findet die Hand auch im vollen Park einen Platz? Heilt die Zauber-Hilfe die Bahn?
	var pk: Park = main.park; var h: Hud = main.hud
	Game.money = 90000
	h.start_guide("crew")
	var g: Guide = h._guide
	for id in ["crew", "bench", "carousel", "drink"]:
		var c := g.suggest(id)
		print(id, " ", c, " '", [0, 1, 2, 3].map(func(r): return pk.can_place(id, c, r)))
	h.tools.set_tool(BuildTools.PLACE, "crew") if h.tools.has_method("set_tool") else null
	for i in 5: await get_tree().process_frame
	var c := g.suggest("crew")
	h.tools.cell = c; h.tools._move_ghost()
	print("Geist ", h.tools.ghost.origin if h.tools.ghost else null, " Ziel ", c, " Hand ", g._aim_build("crew"), " Dist ", main.rig.dist, " Fokus ", main.rig.focus)
	h.tools.confirm(); print("gebaut ", pk.count("crew"))
	h.tools.set_tool(0)
	main.tools.edit_track(pk.place("coaster", Vector2i(24, 16), 2, true))
	for k in ["up", "left", "left", "left", "home"]: main.tools.track_piece(k)
	print("schlecht ", main.tools.coaster.track.bad_count)
	main.tools.track_heal(); print("nach Hilfe ", main.tools.coaster.track.bad_count, " gültig ", main.tools.coaster.valid())
	main.tools.track_magic(); print("nach Zauberstab ", main.tools.coaster.track.bad_count); main.tools.finish_track(); print("Werkzeug ", main.tools.tool)

func eigene() -> void:
	# die drei eigenen Welten in den fertigen Park setzen
	var pk: Park = main.park
	for b in pk.buildings.duplicate():
		if b.def.cat == "deco" and b.id != "bin": pk.remove(b, false)
	pk.season.shift = 0; Game.day = 0.35
	print("Jahreszeit ", pk.season.kind() if pk.season.has_method("kind") else "?")
	pk.season.update(true)
	seed(8)
	for e in [["room", 12, 26], ["garden", 27, 11], ["sea", 28, 26]]:
		var best := Vector2i(-99, 0); var bd := 99.0
		for y in range(2, 37):
			for x in range(2, 37):
				if pk.can_place("mark_" + e[0], Vector2i(x, y), 0) == "":
					var d := Vector2(x + 1.5, y + 1.5).distance_to(Vector2(e[1], e[2]))
					if d < bd: bd = d; best = Vector2i(x, y)
		if best.x < 0: print("kein Platz ", e); continue
		var m: Landmark = pk.place("mark_" + e[0], best, 0, true); var n := 0
		for k in 900:
			var c := best + Vector2i(randi_range(-7, 9), randi_range(-7, 9)); var id: String = Themes.T[e[0]].deco[n % 6]
			var near := false
			for d in Park.DIRS: near = near or pk.is_path(c + d)
			if n < 26 and (near or k > 500) and pk.can_place(id, c, 0) == "" and pk.themes.near(Vector2(c) + Vector2(0.5, 0.5)) == m: pk.place(id, c, randi() % 4, true); n += 1
	sim(30)
	pk.themes.count()
	for m in pk.themes.marks: print(m.theme, " ", m.stars, " Sterne ", m.have, " bei ", m.position)
	main.hud._theo.visible = false
	for m in pk.themes.marks:
		main.rig.jump(m.position + Vector3(0, 1, 2), 0.5, 0.52, 34); await shot("e_" + m.theme, 6)
		main.rig.jump(m.position + Vector3(0, 2, 2), -0.4, 0.3, 17); await shot("e_%s2" % m.theme, 6)
	main.hud._groups["deco"] = "garden"; main.hud.open_tray("deco"); await get_tree().create_timer(0.5).timeout; await shot("e_menu", 6); main.hud.close_tray()
	main.hud.show_building(pk.themes.marks[1]); await shot("e_info", 6)

func platzbau() -> void:
	# baut den Treffpunkt und schreibt scripts/core/platz.gd
	var pk: Park = main.park
	for r in [[18, 21, 24, 37], [18, 21, 6, 28], [5, 34, 20, 22], [5, 6, 8, 32], [33, 34, 8, 32], [5, 34, 7, 8], [5, 17, 31, 32], [22, 34, 31, 32], [16, 23, 17, 25]]: road(r[0], r[2], r[1], r[3])
	seed(4)
	var near := func(id: String, at: Vector2) -> Building:
		var best := []; var bd := 999.0
		for y in range(1, 39):
			for x in range(1, 39):
				for k in 4:
					var o := Vector2i(x, y); var d := Vector2(o).distance_to(at)
					if d < bd and pk.can_place(id, o, k) == "" and (Catalog.item(id).cat == "deco" or pk.is_path(Building.gate_of(Catalog.item(id), o, k))): bd = d; best = [o, k]
		if best.is_empty(): print("kein Platz ", id); return null
		return pk.place(id, best[0], best[1], true)
	near.call("mark_room", Vector2(9, 26)); near.call("mark_garden", Vector2(11, 12)); near.call("mark_sea", Vector2(27, 25))
	for q in [Vector2i(19, 21), Vector2i(20, 21), Vector2i(19, 22), Vector2i(20, 22)]: pk.set_path(q, false)
	pk.paths_changed(); print("Brunnen '", pk.can_place("fountain", Vector2i(19, 21), 0), "'"); pk.place("fountain", Vector2i(19, 21), 0, true)
	for q in [[17, 18, "bench", 0], [22, 18, "bench", 0], [17, 24, "bench", 2], [22, 24, "bench", 2], [16, 19, "spintop", 0], [23, 19, "krakel", 0], [16, 23, "daisy", 0], [23, 23, "toybot", 0], [15, 21, "lamp", 0], [24, 21, "lamp", 0]]:
		if pk.can_place(q[2], Vector2i(q[0], q[1]), q[3]) == "": pk.place(q[2], Vector2i(q[0], q[1]), q[3], true)
	for e in [["carousel", 8, 30, 3], ["train", 10, 23, 1], ["cups", 13, 28, 2], ["bees", 8, 10, 2], ["frog", 13, 16, 2], ["giraffe", 9, 16, 2], ["octo", 24, 28, 2], ["whale", 30, 28, 2], ["bumper", 28, 18, 1], ["ferris", 29, 12, 3], ["balloons", 24, 11, 2], ["stage", 24, 4, 1]]:
		var b: Building = near.call(e[0], Vector2(e[1], e[2]))
		if b and e[3] > 1: b.set_level(e[3])
	var c: Coaster = near.call("river", Vector2(28, 33))
	if c:
		c.points = CoasterTrack.magic(c); c.rebuild(); c.finished_track = c.valid(); pk.update_low(c); print("Kanu ", c.valid())
	for e in [["ice", 16, 30], ["drink", 23, 30], ["hat", 16, 33], ["paint", 23, 33], ["balloon", 16, 35], ["plush", 23, 35], ["toilet", 7, 19], ["toilet", 32, 23], ["fries", 17, 13], ["donut", 22, 13], ["game_ducks", 17, 10], ["game_cans", 22, 10], ["game_wheel", 7, 23], ["popcorn", 32, 19], ["info", 16, 27], ["floss", 23, 27]]: near.call(e[0], Vector2(e[1], e[2]))
	for w in [["room", 9, 26], ["garden", 11, 12], ["sea", 27, 25]]:
		var n := 0
		for k in 2500:
			var o := Vector2i(int(w[1]) + randi_range(-8, 8), int(w[2]) + randi_range(-8, 8)); var id: String = Themes.T[w[0]].deco[n % 6]; var by := false
			for d in Park.DIRS: by = by or pk.is_path(o + d)
			var lm: Landmark = pk.themes.near(Vector2(o) + Vector2(0.5, 0.5))
			if n < 40 and lm and lm.theme == w[0] and not pk.is_path(o) and (by or k > 900) and pk.can_place(id, o, 0) == "": pk.place(id, o, randi() % 4, true); n += 1
	for i in 14:
		var o := Vector2i([17, 22][i % 2], 8 + i * 2)
		if pk.is_path(o) and pk.can_place(["bench", "lamp", "bin", "planter"][i / 2 % 4], o, 0) == "": pk.place(["bench", "lamp", "bin", "planter"][i / 2 % 4], o, 1 if i % 2 == 0 else 3, true)
	for k in 1500:
		var o := Vector2i(randi_range(2, 37), randi_range(4, 37))
		if pk.buildings.size() < 330 and pk.can_place("tree", o, 0) == "" and pk.themes.near(Vector2(o)) == null and randf() < 0.2: pk.place(["tree", "flowers", "pine", "mushroom"].pick_random(), o, 0, true)
	pk.outside.from_dict({"road": 2, "plots": {"R1": {"k": "bus", "l": 2}, "R2": {"k": "park", "l": 2, "g": true}, "L1": {"k": "harbor", "l": 2}, "L2": {"k": "hangar", "l": 1}}})
	var d := Game.to_dict(); d.name = "Treffpunkt"; d.park["guests"] = 45; d.stars = 0; d.pet = {}
	var code := Share.from_save(d)
	print("Gebäude ", pk.buildings.size(), " Code ", code.length(), " lesbar ", not Share.read(code).is_empty())
	var s := FileAccess.get_file_as_string("res://scripts/core/platz.gd")
	var a := s.find("const CODE := "); s = s.left(a) + "const CODE := \"%s\"\n" % code
	var f := FileAccess.open("res://scripts/core/platz.gd", FileAccess.WRITE); f.store_string(s); f.close()
	pk.season.shift = 0
	main.rig.jump(Vector3(0, 0, 4), 0.0, 0.95, 78); sim(20); await shot("platz0", 6)
	for m in pk.themes.marks:
		main.rig.jump(m.position + Vector3(0, 1, 2), 0.5, 0.5, 32); await shot("platz_" + m.theme, 6)

func warte(f: Callable, secs := 20.0) -> bool:
	# echte Zeit laufen lassen, bis etwas eintritt
	var t := 0.0
	while t < secs:
		if f.call(): return true
		await get_tree().create_timer(0.1).timeout; t += 0.1
	return false

func wirt() -> void:
	# Treffen, Teil 1: öffnet den eigenen Park. Braucht tools/treffen_server.js und --relay=
	Net.parents = true; Game.money = 90000
	var pk: Park = main.park; var h: Hud = main.hud
	main.meet.open_park()
	Net.leave(); Meet.code = [0, 1, 2, 3]; Meet.role = "wirt"; Net.enter(Net.room_of([0, 1, 2, 3]), Meet.meta(true))
	print("WIRT verbunden ", await warte(func(): return Net.on()), " als ", Net.my_name())
	h.meet._party(); await shot("m_offen", 8); h.saves.close()
	print("WIRT klopft ", await warte(func(): return not main.meet.asks.is_empty(), 60.0))
	await get_tree().create_timer(0.6).timeout; await shot("m_klopf", 4)
	var id: String = main.meet.asks[0]; h.saves.close(); main.meet.let_in(id, true)
	print("WIRT Gast läuft ", await warte(func(): return main.meet.buddies.has(id), 60.0), " ", Net.people.get(id, {}).get("name"))
	h._enter_walk(); main.rig.player.pos = Vector3(1, 0, 33)
	await get_tree().create_timer(3.0).timeout
	var b: Buddy = main.meet.buddies[id]
	print("WIRT sieht Gast bei ", b.pos.round(), " Haltung ", b.pose)
	main.rig.player.pos = b.pos + Vector3(1.2, 0, 0.2); await get_tree().create_timer(1.2).timeout; await shot("m_wirt", 4)
	print("WIRT Aktionen ", main.rig.player.actions().map(func(x): return x.text)); main.meet.high_five(b); await shot("m_five", 4)
	# umbauen, während der Gast zuschaut
	print("WIRT Gebäude ", pk.buildings.size()); var pc := Vector2i.ZERO
	for i in Park.N * Park.N:
		if pc == Vector2i.ZERO and Park.inside(Park.at_ix(i)) and pk.can_path(Park.at_ix(i)): pc = Park.at_ix(i)
	pk.set_path(pc, true); print("WIRT Pfad ", pc, pk.is_path(pc), " Wege ", Array(pk.path).count(1)); pk.paths_changed()
	var o := Vector2i(-1, 0)
	for y in range(3, 36):
		for x in range(3, 36):
			if o.x < 0 and pk.can_place("teddy", Vector2i(x, y), 0) == "": o = Vector2i(x, y)
	pk.place("teddy", o, 0); var weg: Building = pk.buildings.filter(func(q): return q.id == "tree" or q.id == "flowers")[0]; print("WIRT baut teddy ", o, " entfernt ", weg.id, weg.origin); pk.remove(weg)
	print("WIRT Geschenk ", await warte(func(): return not Gifts.all().is_empty(), 40.0), " ", Gifts.all())
	h.leave_special(); await get_tree().create_timer(0.8).timeout; await shot("m_noten", 4)
	h.meet.box(); await shot("m_kiste", 6)
	print("WIRT sieht Gast fahren ", await warte(func(): return b.state == Guest.RIDE, 120.0), " Sterne ", main.meet.found()); if b.ride: main.rig.jump(b.ride.position + Vector3.UP * 2, 0.4, 0.4, 14); await shot("m_fahrt", 4)
	print("WIRT Gast weg ", await warte(func(): return not Net.people.has(id), 60.0), " Figuren ", main.meet.buddies.size())
	var g: Dictionary = Gifts.all().filter(func(q): return q.t == "ride")[0] if Gifts.all().any(func(q): return q.t == "ride") else {}
	h.saves.close()
	if not g.is_empty():
		main.tools.unpack(g); var sp := Vector2i(-1, 0)
		for y in range(2, 36):
			for x in range(2, 36):
				for r in 4:
					if sp.x < 0 and pk.can_place(g.id, Vector2i(x, y), r) == "": sp = Vector2i(x, y); main.tools.rot = r
		print("WIRT Platz ", sp); main.tools.magnet = false; main.tools.cell = sp + Building.rotated_size(Catalog.item(g.id), main.tools.rot) / 2; main.tools._move_ghost()
		var m := Game.money; main.tools.confirm(); var c: Coaster = pk.buildings[-1]; print("WIRT Bahn steht ", c.id, " gültig ", c.valid(), " offen ", c.finished_track, " Kosten ", m - Game.money, " übrig ", Gifts.all().size())
	main.meet.close_all()

func kommt() -> void:
	# Treffen, Teil 2: klopft an und kommt herein
	Net.parents = true
	var h: Hud = main.hud
	h.meet.open(); await shot("m_menue", 8)
	h.meet._tap = [0, 1]; h.meet._grid(); await shot("m_bilder", 6)
	h.meet._tap = [0, 1, 2, 3]; h.meet._go()
	print("GAST verbunden ", await warte(func(): return Net.on())); await get_tree().create_timer(1.0).timeout; await shot("m_warten", 4)
	await get_tree().create_timer(200.0).timeout
	print("GAST kam nie an")

func kommt_da() -> void:
	var pk: Park = main.park; var h: Hud = main.hud
	print("GAST ist da: ", Game.park_name, " Gebäude ", pk.buildings.size(), " an ", Net.on(), " Rolle ", Meet.role)
	var pl: PlayerGuest = main.rig.player
	print("GAST sieht Wirt ", await warte(func(): return not main.meet.buddies.is_empty(), 40.0))
	for i in 40:
		pl.move = Vector2(0, 1) if i < 25 else Vector2.ZERO; main.rig.stick = pl.move; await get_tree().create_timer(0.1).timeout
	main.rig.stick = Vector2.ZERO
	print("GAST steht bei ", pl.pos.round(), " Sterne ", main.meet.stars.size())
	await get_tree().create_timer(3.0).timeout; await shot("m_gast", 4)
	print("GAST sieht teddy ", await warte(func(): return pk.count("teddy") > 0, 40.0), " Figuren ", main.meet.buddies.size(), " Wege ", Array(pk.path).count(1))
	h.meet._what = "ride"; h.meet.give(); await shot("m_schenk", 6); h.saves.close()
	main.meet.give({"t": "thing", "id": "plush", "a": [1, 2], "s": 1}); await get_tree().create_timer(7.0).timeout
	var c: Coaster = pk.buildings.filter(func(b): return b is Coaster and b.finished_track)[0]
	print("GAST prüft Bahn ", Gifts.check({"t": "ride", "id": c.id, "pts": Share.one(c.to_dict(), "")[7], "h": 30, "a": [1, 2], "s": 2}))
	main.meet.give({"t": "ride", "id": c.id, "pts": Share.one(c.to_dict(), "")[7], "h": 30, "a": [1, 2], "s": 2})
	main.meet.give({"t": "coins", "id": ""})      # darf nicht ankommen
	for i in main.meet.stars.size():
		if main.meet.stars[i].by == "" and pl.state == Guest.FREE: pl.pos = main.meet.stars[i].p; await get_tree().create_timer(0.3).timeout
	print("GAST Sterne ", main.meet.found(), " eigene ", main.meet.mine)
	# Bahn fahren
	var r: Ride = pk.buildings.filter(func(b): return b.id == "carousel")[0]
	pl.pos = Park.pos_of(r.gate()); pl.money = 500; pl._queue_up(r); await get_tree().create_timer(8.0).timeout
	await warte(func(): return pl.state == Guest.RIDE, 30.0); print("GAST Zustand ", pl.state); await get_tree().create_timer(9.0).timeout
	await get_tree().create_timer(2.0).timeout
	Net.leave()

func platz() -> void:
	Net.parents = false
	main.hud.meet._ask(func(): pass); await shot("p_eltern", 8)
	Net.parents = true; main.hud.saves.close()
	main.hud.meet.plaza(); await get_tree().create_timer(60.0).timeout; print("PLATZ nie angekommen")

func platz_da() -> void:
	var pk: Park = main.park; var h: Hud = main.hud; var pl: PlayerGuest = main.rig.player
	print("PLATZ da als ", Net.my_name(), " ", Net.me, " Gebäude ", pk.buildings.size(), " Raum ", Net.room, " an ", await warte(func(): return Net.on()))
	print("PLATZ andere ", await warte(func(): return not main.meet.buddies.is_empty(), 60.0), " ", Net.people.size())
	var t0 := Time.get_ticks_msec(); var f0 := Engine.get_process_frames()
	for i in 60:
		main.rig.stick = Vector2(sin(i * 0.2), 1.0) if i < 50 else Vector2.ZERO; await get_tree().create_timer(0.1).timeout
	print("PLATZ Bilder/s ", (Engine.get_process_frames() - f0) * 1000.0 / (Time.get_ticks_msec() - t0))
	var b: Buddy = main.meet.buddies.values()[0]
	pl.pos = b.pos + Vector3(1.0, 0, -0.6); await get_tree().create_timer(1.0).timeout; await shot("p_nah", 4)
	h.meet._party(); await shot("p_wer", 6); h.saves.close()
	await get_tree().create_timer(20.0).timeout
	print("PLATZ Raum ", Net.room, " Leute ", Net.people.size(), " Figuren ", main.meet.buddies.size(), " Sterne ", main.meet.stars.size(), " Kiste ", Gifts.all().size(), " Orte ", main.meet.buddies.values().map(func(x): return x.pos.round()))

func treffklein() -> void:
	# alle neuen Fenster auf kleinen Bildschirmen, ohne Verbindung
	var h: Hud = main.hud; var w := str(int(h.root.size.x)); sim(10)
	Net.parents = false; h.meet._ask(func(): pass); await shot("k%s_eltern" % w, 6)
	Net.parents = true; Gifts.keep(Gifts.check({"t": "deco", "id": "teddy", "a": [3, 4], "s": 2})); h.meet.open(); await shot("k%s_open" % w, 6)
	Meet.role = "wirt"; Meet.code = [3, 7, 21, 22]; h.meet._party(); await shot("k%s_offen" % w, 6)
	h.meet._tap = [3, 7]; h.meet._grid(); await shot("k%s_bilder" % w, 6)
	h.meet._what = "deco"; h.meet.give(); await shot("k%s_deko" % w, 6)
	h.meet._what = "thing"; h.meet.give(); await shot("k%s_ding" % w, 6)
	h.meet._wrap({"t": "deco", "id": "krakel"}); await shot("k%s_pack" % w, 6)
	h.meet.box(); await shot("k%s_kiste" % w, 6); h.saves.close(); Meet.role = ""
	h._groups["deco"] = "sea"; h.open_tray("deco"); await shot("k%s_menu" % w, 8); h.close_tray()
	h.open_settings(); await shot("k%s_einst" % w, 6); h._settings.queue_free(); h._settings = null
	Game.mode = "visit"; h._enter_walk(); h.meet._bar.visible = true; Net.room = "x"; await shot("k%s_lauf" % w, 6); Net.room = ""
	# Geschenk-Link hin und zurück
	var g := {"t": "ride", "id": "river", "pts": [[1.0, 2.0, 3.0, 0], [4.5, 2.0, 9.0, 0], [8.0, 3.0, 2.0, 0]], "h": 12, "a": [2, 3], "s": 1}
	print("Link ", Gifts.read(Gifts.HOME + Gifts.code(g)), " falsch ", Gifts.read("G1-20-abc"), Gifts.read(""), Gifts.check({"t": "deco", "id": "mark_sea"}), Gifts.check({"t": "coins"}), Gifts.check({"t": "thing", "id": "../x"}))

func briefkasten() -> void:
	# Geschenk über den Server dalassen und abholen. Braucht tools/treffen_server.js und --relay=
	var h: Hud = main.hud
	print("ohne Eltern im Code: ", Share.read(Share.from_save(Game.to_dict())).has("m"))
	Net.parents = true; h.friends.open_share(Game.to_dict()); await get_tree().create_timer(1.0).timeout; await shot("b_link", 6); h.saves.close()
	var s := Share.read(Share.from_save(Game.to_dict())); print("im Code: ", Net.is_box(s.get("m")), " eigener ", s.m == Net.box(), " Geheimnis nicht im Code ", not JSON.stringify(s).contains(Net._key))
	Game.mode = "visit"; h.friends._seen = s
	h.meet._wrap({"t": "deco", "id": "krakel"}); await shot("b_packen", 6)
	for i in 3: h.meet._post(s.m, {"t": "deco" if i < 2 else "thing", "id": ["krakel", "teddy", "../boese"][i], "a": [2, 3], "s": 2}); await get_tree().create_timer(0.6).timeout
	print("dagelassen ", h.meet._given); h.meet._wrap({"t": "deco", "id": "krakel"}); await shot("b_genug", 6); h.meet._given = 0
	h.meet._post("0".repeat(64), {"t": "deco", "id": "krakel"}); await get_tree().create_timer(0.6).timeout; await shot("b_weg", 6); h.saves.close()
	Game.mode = "free"; h.meet._mail_t = 0.1; await get_tree().create_timer(1.5).timeout; await shot("b_post", 6)
	print("Kiste ", Gifts.all())
	h.meet.box(); await shot("b_box", 6)
	Net._mail = "http://127.0.0.1:1/"; Net.post("0".repeat(64), {}, func(r): print("Störung '", r, "'")); Net.fetch(func(l): print("Störung Liste ", l)); await get_tree().create_timer(2.0).timeout

func blick() -> void:
	# ehrlicher Blick aufs Gesamtbild: Sommer, drei Entfernungen
	main.park.season.fix = "summer"; main.park.season.update(true); Game.day = 0.3; sim(20)
	main.hud.root.visible = false
	main.rig.jump(Vector3(0, 0, 10), 0.35, 0.62, 58.0); await shot("bl_weit", 8)
	main.rig.jump(Vector3(-6, 0, 22), 0.5, 0.45, 26.0); await shot("bl_mittel", 8)
	main.rig.jump(Vector3(0, 0, 26), 0.3, 0.25, 11.0); await shot("bl_nah", 8)

## Probe-Ecke: immer dieselben Kameras, damit Vorher und Nachher vergleichbar sind. STUFE=3 schön … 0 Notfall
func ecke() -> void:
	seed(5)
	Look.mode = "test"; Look.level = int(OS.get_environment("STUFE")) if OS.get_environment("STUFE") != "" else 3
	main.hud.apply_quality()
	main.park.season.fix = "summer"; main.park.season.update(true); Game.day = 0.36
	sim(24)
	Game.day = 0.36; main.world._update_day()
	main.hud.root.visible = false
	if main.meadow: main.meadow.all_now()
	var tag := OS.get_environment("TAG")
	if OS.get_environment("GLOW") != "": main.world.env.glow_enabled = OS.get_environment("GLOW") == "1"
	var cams := {"a": [Vector3(-15.5, 2.2, 21), 0.62, 0.36, 26.0], "b": [Vector3(-14, 1.2, 20.0), 1.30, 0.17, 15.0], "c": [Vector3(-21.5, 1.9, 25.5), 2.35, 0.17, 12.0], "d": [Vector3(-9, 0.6, 20), 0.9, 0.10, 4.0], "e": [Vector3(-15, 0, 20), 3.5, 0.5, 30.0], "f": [Vector3(-46, 3.0, 4), 1.9, 0.16, 15.0], "g": [Vector3(-4, 0, 78), 0.75, 0.20, 34.0], "h": [Vector3(0, 0, 8), 0.35, 0.62, 58.0]}
	for c: String in cams:
		if OS.get_environment("NUR") == "" or c in OS.get_environment("NUR"):
			main.rig.jump.callv(cams[c]); await shot(tag + "_" + c, 6)
			if OS.get_environment("TMS") != "":      # mehrere Tonkurven in einem Lauf: "Art,Weiß,Helligkeit,Sättigung;…"
				var j := 0
				for t: String in OS.get_environment("TMS").split(";"):
					var u := t.split_floats(","); var ev: Environment = main.world.env; main.world.tm = t.split(","); main.world._update_day()
					if u.size() > 4: ev.ssao_enabled = u[4] > 0.0; ev.ssao_radius = u[4]; ev.ssao_intensity = u[5]
					await shot(tag + "_" + c + str(j), 5); j += 1
			print("LAST ", c, " Dreiecke ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " Aufrufe ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))

## Nahaufnahme von Gästen, von vorn und mit der Sonne.
func leute() -> void:
	seed(5)
	Look.mode = "test"; Look.level = 3; main.hud.apply_quality()
	main.park.season.fix = "summer"; main.park.season.update(true); Game.day = 0.36
	sim(24); Game.day = 0.36; main.world._update_day()
	main.hud.root.visible = false
	if main.meadow: main.meadow.all_now()
	var tag := OS.get_environment("TAG")
	var l: Array = main.park.crowd.list.filter(func(g): return g.state == Guest.WALK or g.state == Guest.ARRIVE)
	for i in 6:
		var g: Guest = l[i]
		g.pos = Vector3(-10.6 + i * 0.72, 0, 20.6 + 0.25 * (i % 2)); g.yaw = 0.5 + 0.1 * i
		g.pose = [0, 4, 9, 0, 3, 0][i]; g.held = ""; g.balloon = i == 3; g.hidden = false; g.happy = [80, 90, 80, 55, 90, 25][i]
		g.skin = [0.0, 1.0, 0.45, 0.1, 0.7, 0.0][i]; g.shirt = Guest.SHIRTS[[0, 1, 2, 3, 5, 9][i]]; g.hair = Guest.HAIRS[[3, 1, 0, 2, 1, 5][i]]; g.hair_type = [2, 1, 0, 1, 2, 0][i]; g.hat = -1; g.painted = false; g.scale = [0.82, 0.86, 1.1, 0.95, 0.8, 1.0][i]; g.pants = [0.1, 0.4, 0.6, 0.3, 0.8, 0.15][i]; g.phase = 0.13 * i + 0.07; g.fam = null
	Game.speed = 0.0
	main.set_process(false); main.park.crowd.set_process(false)
	main.rig.jump(Vector3(-8.7, 0.75, 20.8), 0.55, 0.07, 4.4)
	get_tree().paused = false
	main.process_mode = Node.PROCESS_MODE_DISABLED
	main.rig.process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 3: await get_tree().process_frame
	main.park.crowd.draw()
	await shot(tag + "_p", 5)

func wiese() -> void:
	sim(1); main.meadow.all_now()
	for f in main.meadow._fields:
		var e = main.meadow._fields[f]
		print(f, " ", e.grass.multimesh.instance_count, " ", e.bloom.multimesh.instance_count, " ", e.grass.get_aabb(), " ", e.sig.slice(0, 64))

## Schaufenster: jede Bahn normal, Super und Mega nebeneinander, in Fahrt. Env NUR="whale,frog", TAG.
func schau() -> void:
	Look.mode = "test"; Look.level = 3; main.hud.apply_quality()
	main.park.season.fix = "summer"; main.park.season.update(true); Game.day = 0.3
	main.hud.root.visible = false
	main.world.ferry.position.x = 900.0; main.world.set_process(false)
	var ids: Array = Array(OS.get_environment("NUR").split(",")) if OS.get_environment("NUR") != "" else Catalog.ITEMS.keys().filter(func(i): return Catalog.item(i).cat == "ride")
	for id: String in ids:
		var d := Catalog.item(id)
		var made := []
		for l in 3:
			var x := 20 - int(d.w * 1.6) + (l - 1) * (int(d.w) + 3) + int(d.w * 1.6) - int(d.w) / 2
			var b: Building = main.park.place(id, Vector2i(x, 18), 0, true)
			b.set_level(l + 1); made.push_back(b)
		if main.meadow: main.meadow.all_now()
		for b in made:
			if b is Ride and not b.valid_now() if b.has_method("valid_now") else false: pass
			if b is Ride and d.cat == "ride":
				b._start(); b.state = Ride.RUN; b.run_t = 0.0
		for i in 160:
			for b in made:
				if b is Ride:
					b.pw = 1.0; b._run(0.05); b.run_t += 0.05
			Game.gtime += 0.05
		Game.day = 0.3
		var w := float(d.w) * 3.0 + 6.0
		main.rig.jump(Vector3(0, float(d.h) * 0.42, 0.0), 0.0, 0.30, maxf(w * 0.92, float(d.h) * 1.75)); main.process_mode = Node.PROCESS_MODE_DISABLED; main.rig.process_mode = Node.PROCESS_MODE_ALWAYS
		await shot("sch_" + id, 5)
		main.process_mode = Node.PROCESS_MODE_INHERIT
		for b in made: main.park.remove(b, false)

func masse() -> void:
	for id: String in Catalog.ITEMS:
		if Catalog.item(id).cat != "ride": continue
		var b: Building = main.park.place(id, Vector2i(14, 14), 0, true)
		if b == null: print(id, " ?"); continue
		await get_tree().process_frame
		print("== %s %dx%d h%.1f" % [id, b.def.w, b.def.d, b.def.h])
		var seen := {}
		_walk(b, b, seen, 0)
		main.park.remove(b, false)
func _walk(root: Node3D, n: Node, seen: Dictionary, deep: int) -> void:
	for c in n.get_children():
		if c is MeshInstance3D and c.mesh:
			var nm: String = c.mesh.resource_path.get_file().get_basename()
			if not seen.has(nm):
				seen[nm] = true
				var a: AABB = c.mesh.get_aabb()
				var o: Vector3 = root.global_transform.affine_inverse() * c.global_position
				print("  %s at %.1v box %.1v .. %.1v parent %s" % [nm, o, a.position, a.end, c.get_parent().get_index() if c.get_parent() != root else -1])
		if c is Node3D: _walk(root, c, seen, deep + 1)

func abend() -> void:
	main.hud.root.visible = false; sim(20); Game.speed = 0.0; main.process_mode = Node.PROCESS_MODE_DISABLED; main.rig.process_mode = Node.PROCESS_MODE_ALWAYS
	for e in [["ab_1", 0.55, Vector3(-13, 2, 20), 0.6, 0.36, 28.0], ["ab_2", 0.75, Vector3(-13, 2, 20), 0.6, 0.36, 28.0], ["ab_3", 0.75, Vector3(0, 0, 4), 0.5, 0.6, 60.0], ["ab_4", 0.3, Vector3(24, 1, 8), -0.9, 0.35, 17.0], ["ab_5", 0.3, Vector3(16, 3, 27), 0.3, 0.3, 22.0], ["ab_6", 0.3, Vector3(4, 2, 2), 0.5, 0.35, 24.0]]:
		Game.day = e[1]; main.world._update_day(); main.rig.jump(e[2], e[3], e[4], e[5]); await shot(e[0], 5)

## Stößt jemand während der Fahrt an etwas Neues? Prüft Kopf und Bauch aller Sitze gegen die Aufbauten.
func frei() -> void:
	for id: String in Catalog.ITEMS:
		if Catalog.item(id).cat != "ride": continue
		for lvl in [2, 3]:
			var b: Ride = main.park.place(id, Vector2i(14, 14), 0, true)
			b.set_level(lvl)
			var pts := PackedVector3Array(); var tri: Array[TriangleMesh] = []
			for n in b._dress:
				if n is MeshInstance3D and n.get_parent() == b and n.mesh and (n.mesh.resource_path.contains("grow_") or true):
					if n.has_meta("w"): continue
					var f: PackedVector3Array = n.mesh.get_faces(); var o := PackedVector3Array()
					for v in f: o.push_back(n.transform * v)
					var tm := TriangleMesh.new(); tm.create_from_faces(o); tri.push_back(tm); pts.append_array(o)
			var grid := {}
			for v in pts: grid[Vector3i((v * 2.0).floor())] = true
			b._start(); b.state = Ride.RUN; b.run_t = 0.0
			var bad := {}; var last := {}
			for i in 900:
				b.pw = 1.0; b._run(0.06); b.run_t += 0.06; Game.gtime += 0.06
				if i % 2: continue
				for s in b.seats.size():
					var t := b.global_transform.affine_inverse() * b.seat_transform(s)
					for h in [0.35, 0.85]:
						var p: Vector3 = t * Vector3(0, h, 0)
						for dv in [Vector3(0.3, 0, 0), Vector3(-0.3, 0, 0), Vector3(0, 0.3, 0), Vector3(0, 0, 0.3), Vector3(0, 0, -0.3)]:
							for tm in tri:
								if not tm.intersect_segment(p, p + dv).is_empty(): bad[Vector3i((p).round())] = bad.get(Vector3i(p.round()), 0) + 1
			if not bad.is_empty(): print("STOSS ", id, " ", lvl, " ", bad)
			main.park.remove(b, false)
	print("fertig")

func mega() -> void:
	main.world.ferry.position.x = 900.0; main.hud.root.visible = false
	var ids: Array = Array(OS.get_environment("NUR").split(",")) if OS.get_environment("NUR") != "" else Catalog.ITEMS.keys().filter(func(i): return Catalog.item(i).cat == "ride")
	for id: String in ids:
		var d := Catalog.item(id)
		var b: Ride = main.park.place(id, Vector2i(17, 17), 0, true); b.set_level(3)
		main.meadow.all_now()
		b._start(); b.state = Ride.RUN; b.run_t = 0.0
		for i in 140: b.pw = 1.0; b._run(0.05); b.run_t += 0.05; Game.gtime += 0.05
		main.process_mode = Node.PROCESS_MODE_DISABLED; main.rig.process_mode = Node.PROCESS_MODE_ALWAYS; Game.day = 0.33
		main.rig.jump(b.position + Vector3(0, float(d.h) * 0.55, 0), 0.45, 0.32, maxf(d.w * 2.6, float(d.h) * 2.0)); await shot("mg_" + id, 4)
		main.process_mode = Node.PROCESS_MODE_INHERIT; main.park.remove(b, false)

func bahnkarte() -> void:
	for id: String in OS.get_environment("NUR").split(","):
		var b: Ride = main.park.place(id, Vector2i(14, 14), 0, true); b.set_level(3)
		var low := {}
		b._start(); b.state = Ride.RUN; b.run_t = 0.0
		for i in 1500:
			b.pw = 1.0; b._run(0.05); b.run_t += 0.05; Game.gtime += 0.05
			for s in b.seats:
				var t := b.global_transform.affine_inverse() * s.global_transform
				for q in [Vector3(0, 0, 0), Vector3(0.5, 0, 0), Vector3(-0.5, 0, 0), Vector3(0, 0, 0.8), Vector3(0, 0, -0.8)]:
					var p: Vector3 = t * q; var c := Vector2i(floori(p.x), floori(p.z))
					low[c] = minf(low.get(c, 99.0), p.y)
		print("== ", id, "  Spalten x von ", -b.def.w, " bis ", b.def.w - 1, ", Zahl = tiefster Sitz")
		for z in range(-int(b.def.d) - 1, int(b.def.d) + 1):
			var l := "%3d |" % z
			for x in range(-int(b.def.w), int(b.def.w)): l += (" %3.1f" % low[Vector2i(x, z)]) if low.has(Vector2i(x, z)) else "  . "
			print(l)
		main.park.remove(b, false)


func grafikstufe() -> void:
	# Automatische Grafikstufe: gebremst (Hintergrund), flüssig, mäßig, wieder flüssig
	Look.mode = "auto"; Look.level = 3; Look._cap = 3; Look._rest = 0.0
	for w in [[0.6, 40.0], [0.016, 90.0], [0.04, 40.0], [0.016, 60.0]]:
		var t := 0.0
		while t < w[1]: Look.tick(w[0]); t += w[0]
		print("Bild alle %d ms, %d s: Stufe %d, höchstens %d, merken %d" % [w[0] * 1000, w[1], Look.level, Look._cap, Look._keep])


func bauwirt() -> void:
	# Zusammen bauen, Teil 1 (Wirt, Modus story). Teil 2: menu helfer. Braucht tools/treffen_server.js und --relay=
	var pk: Park = main.park; var h: Hud = main.hud; var co: Together = main.meet.co
	if h._guide: h._guide.queue_free(); h._guide = null
	Net.parents = true; Game.stars = 14; Game.money = 20000; h._on_money(0, 0); h._show_game(true)
	main.meet.open_park(); Net.leave(); Meet.code = [4, 5, 6, 7]; Meet.role = "wirt"; Net.enter(Net.room_of([4, 5, 6, 7]), Meet.meta(true))
	print("WIRT an ", await warte(func(): return Net.on()), " klopft ", await warte(func(): return not main.meet.asks.is_empty(), 90.0))
	await get_tree().create_timer(0.6).timeout; await shot("z_klopf", 4)
	var id: String = main.meet.asks[0]; h.saves.close(); main.meet.let_in(id, true, true)
	print("WIRT Helfer ", co.helpers.keys().size())
	var g0 := Game.money
	print("WIRT sieht Bauplan ", await warte(func(): return main.meet.buddies.has(id) and main.meet.buddies[id].plan != null, 90.0))
	if main.meet.buddies.has(id): main.rig.jump(main.meet.buddies[id]._dest, 0.3, 0.7, 26)
	await get_tree().create_timer(0.5).timeout; await shot("z_plan", 4)
	print("WIRT Bude da ", await warte(func(): return pk.count("ice") > 0, 60.0), " bezahlt ", g0 - Game.money); await shot("z_bude", 4)
	var log_ := func(t: String) -> void: print("WIRT %.0fs " % (Time.get_ticks_msec() / 1000.0), t)
	print("WIRT Wunsch ", await warte(func(): return not co.wishes.is_empty(), 90.0)); await get_tree().create_timer(0.6).timeout; await shot("z_wunsch", 4)
	h.meet._wish(); await shot("z_frage", 6); h.saves.close()
	# ab hier antwortet der Wirt von selbst: Tassen nein, alles andere ja
	var auto := func(w: Dictionary) -> void:
		var m0 := Game.money; var yes: bool = str(w.e[0]) != "cups"
		log_.call("Wunsch %s %s Preis %d, Kasse %d" % [w.a, str(w.e.slice(0, 3)), w.cost, m0]); co.decide(w, yes); log_.call("  %s, bezahlt %d" % [yes, m0 - Game.money])
	co.wish.connect(func(w): auto.call_deferred(w))
	for w in co.wishes.duplicate(): auto.call(w)
	log_.call("Achterbahn %s" % await warte(func(): return pk.count("coaster") > 0, 90.0))
	log_.call("Bahn offen %s" % [pk.buildings.filter(func(b): return b is Coaster).map(func(c): return [c.finished_track, c.valid(), c.price, c.paid])])
	# der Wirt baut auch: erst ohne, dann mit dem Bauwerkzeug
	for n in 4:
		var o := Vector2i(-1, 0)
		for y in range(20, 36):
			for x in range(3, 36):
				if o.x < 0 and pk.can_place("tree", Vector2i(x, y), 0) == "": o = Vector2i(x, y)
		main.tools.set_tool(BuildTools.PLACE, "tree"); main.tools.magnet = false; main.tools.cell = o; main.tools._move_ghost(); main.tools.confirm()
	main.tools.set_tool(BuildTools.NONE); Game.money = 200000
	var ka: Building = pk.buildings.filter(func(b): return b.id == "carousel")[0]
	log_.call("eigene %d zusammen %d, Umbau %s" % [co.own, co.count(), await warte(func(): return ka.works > 0.0, 60.0)])
	await get_tree().create_timer(5.0).timeout; ka.hurry(999.0); log_.call("Stufe %d" % ka.level)
	print("WIRT gefeiert ", await warte(func(): return co.party, 60.0), " zusammen ", co.count(), " Kiste ", Gifts.all()); await shot("z_fest", 4)
	h.meet._party(); await shot("z_wer", 6)
	print("WIRT Stand ", co._mark(main.meet._state())); await get_tree().create_timer(12.0).timeout
	print("WIRT Gebäude ", pk.buildings.size(), " Stand ", co._mark(main.meet._state()), " vom Helfer ", co.things_of(id))
	h.meet._switch(id); await shot("z_aus", 6); h.saves.close(); g0 = Game.money; print("WIRT räumt ", co.clear(id), " zurück ", Game.money - g0, " Gebäude ", pk.buildings.size())
	await get_tree().create_timer(8.0).timeout; main.meet.close_all(); print("WIRT Ende ", co.helpers, co.made.size())

func helfer() -> void:
	Net.parents = true; await get_tree().create_timer(3.0).timeout
	main.hud.meet._tap = [4, 5, 6, 7]; main.hud.meet._go(); await get_tree().create_timer(150.0).timeout; print("GAST kam nie an")

func helfer_da() -> void:
	var pk: Park = main.park; var h: Hud = main.hud; var co: Together = main.meet.co; var t: BuildTools = main.tools
	print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "darf bauen ", await warte(func(): return co.on, 40.0), " Kasse ", Game.helper.get("money"), " frei ", Game.helper.get("ids", []).size(), " alle ", Catalog.ITEMS.size())
	await shot("y_laufen", 6); h.leave_special(); await get_tree().create_timer(1.5).timeout; await shot("y_bauen", 6)
	h._on_cat("build"); await shot("y_menue", 6); h.close_tray()
	var spot := func(id: String) -> Array:
		for r in 4:
			for y in range(18, 37):
				for x in range(3, 36):
					var o := Vector2i(x, y)
					if pk.can_place(id, o, r) == "" and pk.is_path(Building.gate_of(Catalog.item(id), o, r)): return [o, r]
		return []
	var put := func(id: String, s: Array) -> void:
		t.set_tool(BuildTools.PLACE, id); t.magnet = false; t.rot = s[1]; t.cell = s[0] + Building.rotated_size(Catalog.item(id), s[1]) / 2; t._move_ghost()
	var s: Array = spot.call("ice"); put.call("ice", s); await get_tree().create_timer(4.0).timeout; await shot("y_plan", 4)
	t.confirm(); print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "gefragt ", co._wait.size()); await shot("y_wartet", 2); print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "Bude ", await warte(func(): return pk.count("ice") > 0, 20.0), " mein ", co.mine)
	await get_tree().create_timer(6.0).timeout
	s = spot.call("carousel"); put.call("carousel", s); t.confirm(); print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "Karussell ", await warte(func(): return pk.count("carousel") > 0, 60.0))
	s = spot.call("cups"); put.call("cups", s); t.confirm(); await get_tree().create_timer(4.0).timeout; print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "Tassen abgelehnt ", pk.count("cups"), " offen ", co._wait.size())
	# Baukasten
	s = []
	for y in range(8, 30):
		for x in range(6, 30):
			if s.is_empty() and pk.can_place("coaster", Vector2i(x, y), 0) == "": s = [Vector2i(x, y), 0]
	put.call("coaster", s); t.confirm(); print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "baut Strecke ", t.tool == BuildTools.TRACK); t.track_magic(); await get_tree().create_timer(0.5).timeout; await shot("y_strecke", 4)
	t.finish_track(); print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "Bahn unterwegs ", co._new.size()); print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "Bahn fertig ", await warte(func(): return co._new.is_empty(), 60.0), " ", pk.buildings.filter(func(b): return b is Coaster).map(func(c): return c.finished_track))
	# Weg, eigenes und fremdes Wegräumen
	var row: Array[Vector2i] = []
	for y in range(16, 34):
		for x in range(4, 30):
			if row.is_empty() and range(5).all(func(k): return pk.can_path(Vector2i(x + k, y))): row.assign(range(5).map(func(k): return Vector2i(x + k, y)))
	t.set_tool(BuildTools.PATH); t._path_cells.assign(row); t._apply_line(); await get_tree().create_timer(2.0).timeout; print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "Weg liegt ", row.map(func(c): return pk.is_path(c)), " offen ", co._wait.size())
	t.set_tool(BuildTools.TRASH); t._path_cells.assign([row[0]]); t._apply_line(); t._path_cells.assign([Vector2i(19, 36)]); t._apply_line(); await get_tree().create_timer(2.0).timeout
	print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "eigenes Stück weg ", not pk.is_path(row[0]), " fremder Weg bleibt ", pk.is_path(Vector2i(19, 36)))
	for n in 5:
		var o := Vector2i(-1, 0)
		for y in range(8, 30):
			for x in range(3, 36):
				if o.x < 0 and pk.can_place("flowers", Vector2i(x, y), 0) == "" and not co.taken("flowers", Vector2i(x, y), 0): o = Vector2i(x, y)
		put.call("flowers", [o, 0]); t.confirm(); await get_tree().create_timer(0.4).timeout
	t.set_tool(BuildTools.NONE); await get_tree().create_timer(2.0).timeout; print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "Blumen ", pk.count("flowers"), " Bäume vom Wirt ", await warte(func(): return pk.count("tree") > 0, 20.0))
	var ka: Building = pk.buildings.filter(func(b): return b.id == "carousel")[0]
	h.show_building(ka); await shot("y_info", 6); h.show_building(null); co.tint(ka, 0.5); co.upgrade(ka)
	print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "Umbau ", await warte(func(): return is_instance_valid(ka) and ka.works > 0.0, 40.0), " Stufe 2 ", await warte(func(): return is_instance_valid(ka) and ka.level == 2, 40.0), " Farbe ", ka.hue if is_instance_valid(ka) else -1.0)
	# etwas Verbotenes direkt schicken: fremdes abreißen, gesperrtes bauen, Unsinn
	var tree: Building = pk.buildings.filter(func(b): return b.id == "tree")[0]
	co._ask("del", [tree.origin.x, tree.origin.y, "tree"]); co._ask("put", ["land", 5, 5, 0]); co._ask("put", ["quatsch"]); co._ask("rail", [{}, "x", null, "y"]); co._ask("zzz", [1])
	await get_tree().create_timer(3.0).timeout; print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "Verbotenes offen ", co._wait.size(), " Baum steht ", is_instance_valid(tree))
	# absichtlich aus dem Takt bringen
	pk.remove(tree, false); print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "Stand kaputt ", co._mark(co._seen())); await get_tree().create_timer(9.0).timeout; print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "Stand geheilt ", co._mark(co._seen()), " Kiste ", Gifts.all()); await shot("y_ende", 4)
	print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "ausgeschaltet ", await warte(func(): return not co.on, 40.0), " Modus ", main.rig.mode); await get_tree().create_timer(4.0).timeout; await shot("y_aus", 4); print("GAST %.0fs " % (Time.get_ticks_msec() / 1000.0), "Gebäude ", pk.buildings.size(), " Karussell ", pk.count("carousel"))
	await warte(func(): return Net.host() == "", 20.0)


func bauregeln() -> void:
	# Regeln des Wirts ohne Verbindung prüfen (Modus demo): Was darf ein Helfer, was kostet der Abgleich?
	var pk: Park = main.park; var co: Together = main.meet.co; Meet.role = "wirt"
	Game.mode = "story"; Game.stars = 5; Game.money = 3000; co.helpers["a"] = {"n": 0, "go": 999.0, "m": -1, "k": 0}
	var t0 := Time.get_ticks_usec(); for i in 10: main.meet._state()
	print("Abgleich ", (Time.get_ticks_usec() - t0) / 10000.0, " ms bei ", pk.buildings.size(), " Gebäuden, Prüfsumme ", co._mark(main.meet._state()))
	var o := Vector2i(-1, 0)
	for y in range(3, 36):
		for x in range(3, 36):
			if o.x < 0 and pk.can_place("ice", Vector2i(x, y), 0) == "": o = Vector2i(x, y)
	var names := {-1: "kein Geld", -2: "arm", -3: "voll", -4: "darf nicht"}
	var tree: Building = pk.buildings.filter(func(b): return b.id == "tree")[0]; var ride: Building = pk.buildings.filter(func(b): return b is Ride and b.level < 3)[0]
	for c in [["put", ["ice", o.x, o.y, 0]], ["put", ["ice", ride.origin.x, ride.origin.y, 0]], ["put", ["zeppelin", 1, 1, 0]], ["put", ["land", 1, 1, 0]], ["put", ["cleaner", 1, 1, 0]], ["put", ["mark_space", o.x, o.y, 0]], ["put", []], ["put", ["coaster", 1, 1, 0, 1, 0, "", [[1, 2], "x", [{}, 1, 2, 3]]]],
			["del", [tree.origin.x, tree.origin.y, "tree"]], ["up", [ride.origin.x, ride.origin.y, ride.id]], ["up", [tree.origin.x, tree.origin.y, "tree"]], ["tint", [ride.origin.x, ride.origin.y, ride.id, 50]], ["rail", [1, 1, "x", []]], ["hack", [1, 2, "x"]]]:
		var p := co._price("a", c[0], c[1]); print(c[0], " ", str(c[1]).left(50), " -> ", names.get(p, p))
	var n := pk.buildings.size(); var m0 := Game.money
	co.request("a", {"a": "put", "q": 1, "e": ["ice", o.x, o.y, 0, 3, 0, "Böser Name"]}); var b: Building = pk.buildings[-1]
	print("gebaut ", pk.buildings.size() - n, " ", b.id, " Stufe ", b.level, " Name [", b.nick, "] bezahlt ", m0 - Game.money, " vermerkt ", co.made.has(b))
	co.request("a", {"a": "del", "q": 2, "e": [o.x, o.y, "ice"]}); print("abgerissen ", pk.buildings.size() - n, " Geld ", Game.money == m0)
	Game.money = ride.upgrade_cost() - 100; co.request("a", {"a": "up", "q": 3, "e": [ride.origin.x, ride.origin.y, ride.id]}); print("Umbau zu teuer: Wünsche ", co.wishes.size(), " Preis ", ride.upgrade_cost()); Game.money = 90000
	co.request("a", {"a": "up", "q": 3, "e": [ride.origin.x, ride.origin.y, ride.id]}); print("Wünsche ", co.wishes.size()); co.decide(co.wishes[0], false); print("abgelehnt: Baustelle ", ride.works, " Geld ", Game.money)
	co.request("a", {"a": "up", "q": 4, "e": [ride.origin.x, ride.origin.y, ride.id]}); co.decide(co.wishes[0], true); print("erlaubt: Baustelle ", ride.works, " Geld ", Game.money)
	co.helpers["a"].go = 3.0; for i in 9: co.request("a", {"a": "put", "q": 9, "e": []}); print("Bremse ", co.helpers["a"].go)
	co.request("b", {"a": "put", "q": 1, "e": ["ice", o.x, o.y, 0]}); print("Fremder baut nicht ", pk.building_at(o) == null)
	# Fenster auf kleinen Bildschirmen
	var w := str(int(main.hud.root.size.x)); Net.people["a"] = {"name": "Glitzernder Schmetterling", "look": [0, 0, 0, 0, 0], "host": false}; main.meet.inside["a"] = {}; Meet.code = [1, 2, 3, 4]
	main.hud.saves.close(); main.hud.meet._door("a"); await shot("b%s_tuer" % w, 6); main.hud.meet._party(); await shot("b%s_wer" % w, 6)
	co.wishes = [{"id": "a", "q": 1, "a": "up", "e": [ride.origin.x, ride.origin.y, ride.id], "cost": 5000, "t": 90.0}]; main.hud.meet._wish(); await shot("b%s_frage" % w, 6); main.hud.saves.close(); main.hud.meet.refresh(); await shot("b%s_noten" % w, 8)
	co.wishes = []; co.made[tree] = ["a", 5]; main.hud.meet._switch("a"); await shot("b%s_aus" % w, 6)


func figuren() -> void:
	# Figuren der Geschichte und der Laternenturm (Modus story)
	await tale_skip()
	main.hud._show_game(false); main.hud._toasts.visible = false; if main.hud._guide: main.hud._guide.queue_free()
	var st: TaleStage = main.park.tale; var i := 0
	for w in ["trudel", "gerti", "uhu", "theo", "fennek", "pinguin", "faultier", "schaf", "krake", "rexi", "geist"]:
		var a := Actor.new(w); a.position = TaleStage.PLACE + Vector3(-3.9 + i * 1.1, 0, 1.2); a.mood = 2; a.talking = i % 2 == 0; st.add_child(a); i += 1
	main.rig.film(TaleStage.PLACE + Vector3(0, 1.3, 9.0), TaleStage.PLACE + Vector3(0, 0.8, 0), 34.0, true); await get_tree().create_timer(1.0).timeout; await shot("t_figuren", 6)
	for k in 4: main.rig.film(TaleStage.PLACE + Vector3(-2.8 + k * 2.2, 1.1, 4.4), TaleStage.PLACE + Vector3(-3.35 + k * 2.2, 0.78, 0), 32.0, true); await shot("t_nah%d" % k, 6)
	main.hud.tale._frame_lamp(true); await shot("t_lampe1", 6)
	st._parts.lamp0.visible = true; st._parts.lamp1.visible = false; st._parts.party.visible = false; st._parts.ivy.visible = true; for q in 4: st._parts["shard%d" % q].visible = false
	await shot("t_lampe0", 6)
	main.rig.end_film(Vector3(0, 0, 16), 0.32, 0.74, 44.0); await shot("t_blick", 8)
	i = 0
	for k in ["photo", "dust", "jar", "mitten", "coco", "lamb"]: st._parts["x" + k] = main.hud.tale._mesh("find_" + k, TaleStage.PLACE + Vector3(-2.5 + i, 0, 2), 1.4); i += 1
	i = 0
	for k in ["locket", "letter", "shard0", "shard1", "shard2", "shard3"]: main.hud.tale._mesh(k, TaleStage.PLACE + Vector3(-2.5 + i, 1.2, 2), 0.95); i += 1
	main.rig.film(TaleStage.PLACE + Vector3(0, 1.6, 8.0), TaleStage.PLACE + Vector3(0, 1.0, 2), 34.0, true); await shot("t_dinge", 6)


func erzaehl_foto() -> void:
	# altes Foto: zwei Mädchen vor der Laterne (Hintergrund: Hügel). Danach assets/tale/foto.jpg
	await tale_skip(); main.hud._show_game(false); main.hud._toasts.visible = false; if main.hud._guide: main.hud._guide.queue_free()
	var st: TaleStage = main.park.tale; st.refresh(true); st._parts.party.visible = false; for q in 4: st._parts["shard%d" % q].scale = Vector3.ZERO
	var f := st.tower.global_basis.z.normalized(); var r := f.cross(Vector3.UP); var c := st.tower.global_position + f * 3.7
	for e in [["kid_trudel", -0.62], ["kid_gerti", 0.62]]:
		var a := Actor.new(e[0]); a.position = c + r * e[1]; a.position.y = st.tower.global_position.y + 0.55; st.add_child(a); a.face = atan2(f.x, f.z) - e[1] * 0.3; a.rotation.y = a.face; a.mood = 2; a.pose = 4 if e[1] > 0 else 9
	main.rig.film(c + f * 4.6 + Vector3(0, 1.3, 0), c + Vector3(0, 3.0, 0), 76.0, true); await get_tree().create_timer(0.7).timeout; await shot("t_foto", 6)


func szenen() -> void:
	var a := OS.get_cmdline_user_args(); var which: String = a[2] if a.size() > 2 else ""
	# alle Szenen der Geschichte abspielen, je Zeile ein Bild (ohne "which" nur die erste und letzte Zeile)
	var ui: TaleUi = main.hud.tale
	await tale_skip()
	for isle in Tale.BEATS:
		for b in Tale.BEATS[isle]:
			if which != "" and not b.id in which.split(","): continue
			ui.play(b, true)
			while ui._box == null or not ui.playing: await get_tree().process_frame
			await get_tree().create_timer(0.4).timeout; ui.go.emit(0)
			var n := 0; var last := ""
			while ui.playing:
				await get_tree().create_timer(0.25).timeout
				if not ui.playing or not is_instance_valid(ui._text) or ui._ui == null: break
				if ui._text.text != last and ui._box.visible:
					last = ui._text.text; await get_tree().create_timer(0.75).timeout
					if ui._text.visible_ratio < 1.0: ui.go.emit(0)
					await get_tree().process_frame
					if which != "": await shot("z_%s_%02d" % [b.id, n], 3)
					n += 1
				if not is_instance_valid(ui._opts): break
				if ui._opts.visible and ui._opts.get_child_count() > 0: ui.go.emit(100 + n % ui._opts.get_child_count())
				else: ui.go.emit(0)
			print("SZENE ", b.id, " Zeilen ", n, " Kamera ", main.rig.mode, " angehalten ", main.park.director.hold)


func tale_skip() -> void:
	# laufende Szene überspringen und den geführten Einstieg wegräumen
	var ui: TaleUi = main.hud.tale
	while ui.playing:
		ui._skip = true; ui.go.emit(0); await get_tree().create_timer(0.1).timeout
	if is_instance_valid(main.hud._guide): main.hud._guide.queue_free(); main.hud._guide = null
	main.hud._show_game(true)


func erzaehlt(bild := "") -> void:
	# offene Szenen dieser Insel wirklich spielen: warten, antippen, durchklicken, suchen
	var ui: TaleUi = main.hud.tale; var guard := 0
	while guard < 60:
		guard += 1; ui = main.hud.tale
		var b := Tale.next()
		if Tale.task().is_empty() and not Tale.due(): break
		if not Tale.task().is_empty():
			var t := Tale.task(); ui._t = 0.0; await get_tree().create_timer(0.2).timeout
			if t.k == "crowd": Game.guests = 95; Game.happiness = 80.0; ui._t = 0.0; ui._task(t); print("   Wette offen ", not Tale.task().is_empty()); continue
			var spots: Array = main.park.tale.things.map(func(m): return Vector2i(m.position.x, m.position.z)); print("   suche ", t.name, " liegen ", spots)
			if bild != "": main.rig.focus = main.park.tale.things[0].position; main.rig.dist = 15.0; await get_tree().create_timer(0.8).timeout; await shot("%s_such_%s" % [bild, b.id], 4); ui._help(); await get_tree().create_timer(1.0).timeout; await shot("%s_hilfe_%s" % [bild, b.id], 4)
			var spot: Vector3 = main.park.tale.things[0].position; ui.tap(spot)
			continue
		if main.hud._day_panel: main.hud._close_day()
		ui._wait = 0.0; ui._t = 0.0; await get_tree().create_timer(0.5).timeout
		if main.park.tale.waiting == null: print("   niemand da? ", b.id, " frei ", ui._free()); await get_tree().create_timer(1.0).timeout; continue
		if bild != "": main.rig.focus = TaleStage.PLACE; main.rig.dist = 15.0; await get_tree().create_timer(1.2).timeout; await shot("%s_wartet_%s" % [bild, b.id], 4)
		var geld := Game.money
		if not ui.tap(main.park.tale.waiting.position): print("   Tipp daneben"); break
		if not ui.playing: print("   startet nicht ", b.id); break
		while ui.playing:
			await get_tree().create_timer(0.12).timeout
			if ui._ui and is_instance_valid(ui._opts) and ui._opts.visible and ui._opts.get_child_count() > 0: ui.go.emit(100)
			else: ui.go.emit(0)
		print("  ", b.id, " erzählt, Münzen ", geld, " > ", Game.money, "  Laterne ", Tale.lit(), " Splitter ", Tale.shards(), " | ", ui.line_now())


func durchlauf() -> void:
	# die ganze Geschichte von vorn bis hinten, über alle Inseln
	Saves.use(3); H = 0.1; await tale_skip(); print("nach h1: ", Tale.at("home"), " ", main.hud.tale.line_now())
	road(19, 15, 20, 28); road(10, 20, 30, 21)
	Game.money = 200000; await erzaehlt()
	for m in [3, 7, 12, 17, 22, 30, 34, 40]: Game.mission = m; await erzaehlt("dl" if m == 7 else "")
	Game.stars = 60; print("Kapitel ", range(Tale.CHAPTERS.size()).map(func(i): return Tale.state(i)), " Zeile: ", main.hud.tale.line_now())
	for isle in ["desert", "snow", "jungle", "cloud", "deep", "dino", "spuk", "xmas"]:
		Game.stars = 99; Game.money = 9000000; print("Reise ", isle, " ", Game.travel(isle)); await _reload(); await get_tree().process_frame; main.hud.saves.close()
		await get_tree().create_timer(1.0).timeout; Game.money = 50000
		await erzaehlt("dl"); Game.mission = 3; await erzaehlt("dl" if isle in ["desert", "cloud"] else "")
	print("Heim ", Game.travel("home")); await _reload(); main.hud.saves.close(); await get_tree().create_timer(1.0).timeout
	await erzaehlt("dl"); print("Kapitel ", range(Tale.CHAPTERS.size()).map(func(i): return Tale.state(i)), " Laterne frei ", Game.is_unlocked("lantern"), " Zug ", main.park.crowd.wanted())
	await get_tree().create_timer(1.0).timeout; await shot("dl_fertig", 4)
	Game.save_game(); var t0 := str(Game.tale); await _reload(); print("nach Laden gleich: ", t0 == str(Game.tale), " ", Game.tale)
	main.hud.saves.close(); main.hud.open_more(); await shot("dl_menue", 6); main.hud.tale.open_book(); await shot("dl_buch", 6); main.hud.tale._open_chapter(3); await shot("dl_kapitel", 6)


func kapitelbilder() -> void:
	# Bilder fürs Geschichtenbuch: k_1 … k_11 (danach verkleinern nach assets/tale/chN.jpg)
	Saves.use(3); await tale_skip(); Game.stars = 60; Game.money = 90000
	var L := {"home": [[1, ["trudel", "du", "theo"], "", [9, 0, 0]], [2, ["gerti", "du"], "", [25, 0]], [3, ["trudel", "du", "theo"], "find_photo", [25, 0, 0]], [4, ["uhu", "du", "theo"], "find_dust", [25, 0, 0]], [5, ["trudel", "du"], "letter", [4, 0]], [6, ["gerti", "du", "trudel", "theo"], "", [25, 0, 25, 15]], [11, [], "", []]],
		"desert": [[7, ["fennek", "du"], "shard0", [4, 0]]], "snow": [[8, ["pinguin", "du"], "shard1", [9, 0]]], "jungle": [[9, ["faultier", "du"], "shard2", [9, 0]]], "cloud": [[10, ["schaf", "du"], "shard3", [4, 0]]], "deep": [[12, ["krake", "du", "theo"], "conch", [9, 0, 0]]], "dino": [[13, ["rexi", "du", "theo"], "horn", [9, 0, 0]]], "spuk": [[14, ["geist", "du", "theo"], "lampion2", [9, 0, 0]]], "xmas": [[15, ["wicht", "du", "theo"], "paket", [9, 0, 0]]]}
	if OS.get_environment("NUR") != "": L = {OS.get_environment("NUR"): L[OS.get_environment("NUR")]}
	for isle in L:
		if isle != "home":
			Game.stars = 99; Game.money = 9000000; print("Reise ", isle, " ", Game.travel(isle)); await _reload(); main.hud.saves.close(); await get_tree().create_timer(0.6).timeout
		var ui: TaleUi = main.hud.tale
		for e in L[isle]:
			main.hud._show_game(false); main.hud._toasts.visible = false; Game.day_auto = false; Game.day = 0.26
			for a in ui._cast.values(): a.queue_free()
			ui._cast.clear(); ui._slot.clear(); ui._drop_prop()
			for i in e[1].size():
				ui._slot[e[1][i]] = TaleUi.SLOTS[i]; ui._enter(e[1][i], false); ui._cast[e[1][i]].pose = e[3][i]; ui._cast[e[1][i]].mood = 0 if e[3][i] == 15 else 2
			if e[2] != "": ui._show(e[2])
			if e[0] == 11: main.park.tale.refresh(true); ui._frame_lamp(true)
			else: main.rig.film(TaleStage.PLACE + Vector3(0.1, 1.2, 5.0 if e[1].size() < 4 else 6.4), TaleStage.PLACE + Vector3(-0.05 if e[1].size() < 3 else -0.45 if e[1].size() == 3 else 0.0, 0.72, 0), 28.0, true)
			await get_tree().create_timer(1.0).timeout; await shot("k_%d" % e[0], 4)


func laterne() -> void:
	# kleine Lachlaternen im Park (Modus free), Turm im freien Spiel, eine Figur suchen im Besuchermodus
	var h: Hud = main.hud; print("frei ", Game.is_unlocked("lantern")); road(16, 20, 24, 21)
	for i in 5: main.park.place("lantern", Vector2i(16 + i * 2, 19), 0)
	main.rig.focus = Vector3(0.5, 0, 0); main.rig.dist = 16.0; main.rig.pitch = 0.6; Game.day_auto = false; Game.day = 0.3; await get_tree().create_timer(1.0).timeout; await shot("la_tag", 6)
	Game.day = 0.83; await get_tree().create_timer(1.0).timeout; await shot("la_nacht", 6)
	h.open_tray("deco"); await shot("la_menue", 6)


func altegeschichte() -> void:
	# alter Spielstand ohne Geschichte, Beginn mit Übersprungenem, Einsammeln zu Fuß, kein Start bei offenen Fenstern
	Saves.use(3); await get_tree().create_timer(1.0).timeout
	print("neu: Szene läuft ", main.hud.tale.playing, " Uhr hält ", main.park.director.hold); var ui: TaleUi = main.hud.tale
	while ui.playing: ui._skip = true; ui.go.emit(0); await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(0.3).timeout; print("danach Einstieg ", is_instance_valid(main.hud._guide), " Uhr hält ", main.park.director.hold, " Szene 1 gesehen ", Tale.seen("h1")); await shot("ag_einstieg", 6)
	if is_instance_valid(main.hud._guide): main.hud._guide.queue_free(); main.hud._guide = null
	Game.mission = 25; Game.stars = 20; Game.tale = {}; road(19, 15, 20, 28); Game.save_game()
	await _reload(); main.hud.saves.close(); ui = main.hud.tale; await get_tree().create_timer(1.0).timeout
	print("alt: läuft von selbst ", ui.playing, " fällig ", Tale.due(), " ", Tale.next().get("id"), " Text ", TaleText.scene("h1")[0][1])
	ui._wait = 0.0; ui._t = 0.0; await get_tree().create_timer(0.6).timeout; main.hud.open_more(); ui.start(); print("bei offenem Menü gestartet ", ui.playing); main.hud.saves.close()
	Game.tale = {"at": {"home": 3}, "task": {"home": 0}}; main.park.tale.dismiss(); ui._t = 0.0; await get_tree().create_timer(0.6).timeout
	main.hud._enter_walk(); await get_tree().create_timer(1.0).timeout
	var p := main.park.crowd.player as PlayerGuest; print("Spieler ", p != null, " Dinge ", main.park.tale.things.size())
	if p:
		p.pos = main.park.tale.things[0].position; await get_tree().create_timer(1.0).timeout; print("zu Fuß gefunden: ", Tale.got()); await shot("ag_zufuss", 4)
		Game.tale = {"at": {"home": 3}}; main.park.tale.clear(); ui._wait = 0.0; await get_tree().create_timer(1.0).timeout
		p.pos = TaleStage.PLACE + Vector3(0.6, 0, 1.0); print("Aktionen ", p.actions().map(func(x): return x.text)); await get_tree().create_timer(0.6).timeout; await shot("ag_reden", 4)
	print("kaputt gelesen ", Tale.clean({"at": {"home": 99, "x": 3, "snow": "a"}, "task": {"home": -4, "desert": 7}, "picks": {"b1": 7}}), " Brief ", TaleText.fill("{1}"))


func gefahr() -> void:
	# Messlauf: wie sauber und heil bleibt der Park? Werte je Tag, zum Vergleich vor und nach Änderungen an den Helfern
	H = 0.1; seed(int(OS.get_environment("SAAT")) if OS.get_environment("SAAT") != "" else 5)
	for id in ["snacks", "rides", "wins", "photos", "trash", "bumps", "cashed", "inventions", "parades", "lost_kids", "starred", "hunts", "trained"]: Game.stats[id] = 99
	road(10, 13, 30, 14); road(10, 15, 11, 28); road(29, 15, 30, 28); road(12, 27, 14, 28); road(25, 27, 28, 28); road(19, 15, 20, 28); road(19, 7, 20, 12); road(4, 7, 35, 8)
	Game.money = 8000; Game.stats["days"] = 1
	var a := OS.get_cmdline_user_args(); var days := int(a[2]) if a.size() > 2 else 9
	var pk: Park = main.park; var s := {"n": 0, "clean": 0.0, "low": 100.0, "kap": 0, "zu": 0.0, "busy": {}, "wear": 0.0, "team": 0, "laune": 0.0, "lz": 0.0}; var was := {}
	var leer := s.duplicate(true)
	pk.director.day_over.connect(func(r):
		var ex: Dictionary = r.get("extra", {}); var b := ""
		for t in s.busy: b += " %s %d%%" % [t, 100.0 * s.busy[t][0] / maxf(1, s.busy[t][1])]
		print("Tag %2d  Sauber %3d (tief %3d)  Pannen %2d  Ausfall %4.1f%%  laengste %3ds  Verschleiss %.2f  Laune %2d  Gaeste %3d  Bahnen %d  Helfer %s  zu tun:%s  Ein %5d Aus %5d Kasse %6d  Extra %s" % [pk.director.day_no, s.clean / s.n, s.low, s.kap, 100.0 * s.zu / maxf(1, s.n), s.lz, s.wear / s.n, s.laune / s.n, Game.guests, pk.count_cat("ride"), Staff.TYPES.map(func(t): return pk.staff.count(t)), b, int(r.earn), int(r.get("costs", 0)) if r is Dictionary else 0, Game.money, ex])
		s.merge(leer.duplicate(true), true))
	while pk.director.day_no <= days:
		for k in 7:
			pk.director.hold = false; sim(1.0); s.n += 1; var c := pk.cleanness(); s.clean += c; s.low = minf(s.low, c); s.laune += Game.happiness
			var rides := pk.buildings.filter(func(x): return x is Ride); var w := 0.0; var z := 0.0
			for r in rides:
				w += r.wear
				if was.get(r, 0) in [150, 300]: print("   HAENGT ", r.id, " Tor ", r.gate(), " verbunden ", pk.connected(r), " auf Weg ", pk.is_path(r.gate()), " ", pk.staff.list.filter(func(h): return h.type == "mechanic").map(func(h): return [h.name, h.stage, int(h.energy), h.cell, h.goal, h.job.id if h.job else "-", h.site, h.zone, h.turf.has(r.gate()), snappedf(h.work, 0.1), h.way.size()]))
				if r.state == Ride.BROKEN: z += 1.0; was[r] = was.get(r, 0) + 1; s.lz = maxf(s.lz, was[r]); s.kap += int(was[r] == 1)
				else: was.erase(r)
			s.wear += w / maxf(1, rides.size()); s.zu += z / maxf(1, rides.size())
			for h in pk.staff.list:
				if not s.busy.has(h.type): s.busy[h.type] = [0, 0]
				s.busy[h.type][1] += 1; s.busy[h.type][0] += int(h.work > 0.0 or h.job != null or h.goal.x > -900)
		bot()
	Saves.erase(Saves.slot)


func wache() -> void:
	# Wachi, Frechdachs und Kamera von nahem, dann eine echte Verfolgung (Modus demo)
	var pk: Park = main.park; main.hud._show_game(false); main.hud._toasts.visible = false; Game.day_auto = false; Game.day = 0.28; sim(20)
	for h in pk.staff.list.duplicate(): pk.staff.dismiss(h)
	var w := pk.staff.hire("watch", true); w.cell = Vector2i(19, 30); w.pos = Park.pos_of(w.cell); w.target = w.pos; w.work = 90.0; w.yaw = 0.2
	var r := pk.rascals.arrive(); r.cell = Vector2i(20, 30); r.pos = Park.pos_of(r.cell); r.target = r.pos; r.yaw = 0.0
	var c := pk.place("cam", Vector2i(18, 30), 0, true); pk.set_process(false); pk.staff.draw(); pk.rascals.draw(); pk.cams.draw()
	pk.staff._mm.watch.set_instance_custom_data(0, Color(2.2, 0, 0.15, 0.62))
	main.rig.film(Park.pos_of(Vector2i(19, 30)) + Vector3(1.0, 1.5, 6.0), Park.pos_of(Vector2i(19, 30)) + Vector3(0.7, 0.85, 0), 34.0, true); await shot("w_figuren", 6)
	main.rig.film(r.pos + Vector3(0.9, 1.1, 2.6), r.pos + Vector3(0, 0.6, 0), 30.0, true); await shot("w_dachs", 4)
	r.yaw = PI * 0.8; pk.rascals.draw(); await shot("w_dachs2", 4)
	main.rig.film(w.pos + Vector3(0.4, 1.2, 2.6), w.pos + Vector3(0, 0.65, 0), 30.0, true); await shot("w_wachi", 4)
	main.rig.film(c.position + Vector3(1.6, 3.4, 4.2), c.position + Vector3(0, 2.2, 0), 34.0, true); await shot("w_kamera", 4)
	main.rig.end_film(r.pos, 0.3, 0.7, 26.0); pk.set_process(true); w.work = 0.0; r.pos = Park.pos_of(Vector2i(24, 29)); r.cell = Vector2i(24, 29); r.target = r.pos; await get_tree().create_timer(0.5).timeout; await shot("w_jagd", 1)
	for i in 20:
		await get_tree().create_timer(0.3).timeout
		if r.state == Rascals.CAUGHT: break
	print("gefangen ", r.state == Rascals.CAUGHT, " von ", w.name, " Einsätze ", w.jobs); await get_tree().create_timer(0.3).timeout; await shot("w_gefasst", 1)
	r.nerve = 200.0
	for i in 60: sim(1.0)
	print("Dachs weg ", not r in pk.rascals.list, " heute ", pk.director.today.get("extra", {}))


func bereich() -> void:
	# Arbeitsbereiche: Feld ziehen, Route tippen, aufteilen, Kamerabild, Lagern und Laden (Modus demo)
	var pk: Park = main.park; var h: Hud = main.hud; var a := OS.get_cmdline_user_args(); var t: String = a[2] if a.size() > 2 else "b"
	sim(30); Game.money = 90000
	for i in 2: pk.staff.hire("watch", true)
	var f := pk.staff.list[0]; h.team.show_helper(f); await get_tree().create_timer(1.0).timeout; await shot(t + "_karte", 6)
	h.team.edit_area(f); await get_tree().create_timer(1.6).timeout; await shot(t + "_leer", 4)
	var p := at(Vector2i(10, 12)); var q := at(Vector2i(20, 26)); await click(p, q - p); await get_tree().create_timer(0.3).timeout
	print("Feld ", f.zone, " Kacheln ", f.turf.size()); await shot(t + "_feld", 6)
	h.tools.area_mode(true)
	for c in [Vector2i(19, 32), Vector2i(19, 26), Vector2i(12, 28), Vector2i(29, 27)]: await click(at(c)); await get_tree().create_timer(0.1).timeout
	print("Route ", f.route, " Kacheln ", f.turf.size(), " Fahnen ", h.tools.turf._flags.map(func(x): return x.position)); await shot(t + "_route", 6)
	h.tools.set_tool(0); h.team.open_list(); await shot(t + "_team", 6); h.saves.close()
	print("aufgeteilt ", pk.staff.share_out(), " ", pk.staff.list.map(func(x): return [x.type, x.zone, x.turf.size()]))
	h.team.edit_area(f); await get_tree().create_timer(1.4).timeout; await shot(t + "_alle", 6); h.tools.set_tool(0)
	# bleiben sie in ihrem Bereich?
	var out := 0; var all := 0
	for i in 90:
		sim(1.0)
		for x in pk.staff.list:
			if x.turf.is_empty() or x.stage != "" or x.energy < 26.0: continue
			all += 1; out += int(not x.turf.has(Park.cell_of(x.pos)) and x.job == null)
	print("außerhalb ", out, " von ", all)
	pk.staff.set_route(f, [Vector2i(19, 32), Vector2i(12, 29)]); f.energy = 100.0; var seen := {}
	for c in pk.litter.keys(): pk.clean(c)
	for i in 160: sim(0.5); seen[Park.cell_of(f.pos)] = true; pk.litter.clear()
	print("Stationen besucht ", seen.has(Vector2i(19, 32)), " ", seen.has(Vector2i(12, 29)))
	var d := pk.staff.to_dict(); var n := pk.staff.list.size(); var z := pk.staff.list.map(func(x): return [x.zone, x.route.duplicate()])
	for x in pk.staff.list.duplicate(): pk.staff.dismiss(x)
	pk.staff.from_dict(JSON.parse_string(JSON.stringify(d))); sim(0.2); print("gespeichert gleich ", pk.staff.list.size() == n and pk.staff.list.map(func(x): return [x.zone, x.route.duplicate()]) == z, " Bereiche da ", pk.staff.list[1].turf.size() > 0)
	pk.staff.from_dict({"team": [{"t": "cleaner", "n": "X", "z": "quatsch", "r": [1, 2, 3]}, {"t": "watch", "z": [900, -4, 99999, -1], "r": [500, 500]}, {"t": "boese"}]}); sim(5.0); print("kaputte Daten überlebt ", pk.staff.list.size())
	h.open_tray("staff"); await shot(t + "_leiste", 6); h.close_tray()
	for c in [Vector2i(18, 30), Vector2i(12, 12), Vector2i(30, 20)]:
		var k: Vector2i = c
		while pk.can_place("cam", k, 0) != "" : k += Vector2i(1, 0)
		pk.place("cam", k, 0, true)
	var r := pk.rascals.arrive(); r.cell = Vector2i(20, 29); r.pos = Park.pos_of(r.cell); r.target = r.pos; r.wait = 99.0
	h.watch.open(0); await get_tree().create_timer(1.6).timeout; await shot(t + "_kamera", 2); print("gesehen ", r.seen > 0.0)
	h.watch._step(1); await get_tree().create_timer(0.6).timeout; await shot(t + "_kamera2", 3); h.watch._call(); h.watch.close(); await get_tree().create_timer(0.3).timeout; print("wieder normal ", main.rig.mode == CamRig.ORBIT)
	var s2 := pk.rascals.list.size(); r.pos = main.rig.focus; r.target = r.pos; await get_tree().process_frame; await click(main.rig.cam.unproject_position(r.pos + Vector3.UP * 0.6)); print("angetippt ", r.state == Rascals.CAUGHT, " ", s2)
	h.show_building(null); h.days.report({"day": 5, "earn": 12000, "costs": 3000, "visits": 400, "mood": 74, "grade": 2, "medal": 1, "news": "", "extra": {"caught": 6, "stolen": 2, "spilt": 1}}); await shot(t + "_tag", 8)


func alarm() -> void:
	# Müll-Alarm und Pannen-Alarm: kommen sie von selbst, und helfen die drei Auswege? (Modus demo, hier als Abenteuer)
	var pk: Park = main.park; Game.mode = "story"; pk.director.day_no = 5; sim(60); Game.money = 90000; Game.stars = 20
	for h in pk.staff.list.duplicate(): pk.staff.dismiss(h)
	for k in ["filth", "unsafe"]:
		for i in 3:
			pk.trouble._peace = 0.0; pk.trouble._bad = {"filth": 0.0, "unsafe": 0.0}; pk.director.plan.clear(); var t := 0
			while pk.trouble.id != k and t < 200:
				if k == "filth":
					for c in pk.trouble._ways(60): pk.add_litter(c, Park.pos_of(c), "paper")
				else:
					var n := 0
					for b in pk.buildings:
						if b is Ride and b.state != Ride.BROKEN and n < 14: b.state = Ride.BROKEN; n += 1
				if pk.trouble.id != "": pk.trouble.end(false)
				if k == "unsafe": pk.trouble._peace = 0.0; pk.litter.clear()
				sim(2.0); t += 2
			print(k, " nach ", t, " s, sauber ", int(pk.cleanness()), " Punkte ", pk.trouble.spots.size(), " Text ", pk.trouble.note_text())
			if pk.trouble.id != k: continue
			if i == 1:
				pk.trouble.choose(1); await get_tree().create_timer(0.4).timeout; main.rig.jump(Vector3(0, 0, 8), 0.3, 0.8, 50.0); await shot("al_" + k, 5)
				while pk.trouble.id == k: pk.trouble.mine += 1; pk.trouble.hit(pk.trouble.spots.back())
			else: pk.trouble.choose(i)
			sim(1.0); print("   Ausweg ", i, " sauber ", int(pk.cleanness()), " kaputt ", pk.buildings.filter(func(b): return b is Ride and b.state == Ride.BROKEN).size(), " Wirkung ", pk.director.buffs.map(func(b): return [b.who, b.fx]), " locken ", pk.crowd.wanted()); pk.director.buffs.clear()



func dachslauf() -> void:
	# als Besucher einen Frechdachs fangen, einer klaut wirklich, Wache weit weg wird per Kamera gerufen
	var pk: Park = main.park; sim(30); for h in pk.staff.list.duplicate(): pk.staff.dismiss(h)
	var r := pk.rascals.arrive(); var g: Guest = pk.crowd.list.filter(func(x): return x.state == Guest.WALK)[0]; g.held = "ice"
	r.cell = g.cell; r.pos = g.pos + Vector3(0.9, 0, 0); r.target = r.pos; r.guest = g; r.wait = 0.0; pk.rascals.tick(0.05); print("geklaut ", g.held == "", " Beute ", r.loot, " ", pk.director.today.extra)
	main.hud._enter_walk(); await get_tree().create_timer(0.5).timeout; var p: PlayerGuest = main.rig.player; p.pos = r.pos + Vector3(0.6, 0, 0); pk.rascals.tick(0.05); print("zu Fuß gefangen ", r.state == Rascals.CAUGHT); main.hud.leave_special()
	var w := pk.staff.hire("watch", true); w.energy = 100.0; w.cell = Vector2i(19, 38); w.pos = Park.pos_of(w.cell); w.target = w.pos
	var c := Vector2i(12, 12); while pk.can_place("cam", c, 0) != "": c += Vector2i(1, 0)
	var k := pk.place("cam", c, 0, true); var q := pk.rascals.arrive(); q.cell = pk.cams.spot(k); q.pos = Park.pos_of(q.cell); q.target = q.pos; q.wait = 999.0; q.nerve = 999.0
	print("Abstand ", int(w.pos.distance_to(q.pos)), " sieht selbst bis ", pk.staff.sight(w)); var t := 0.0
	while q.state != Rascals.CAUGHT and t < 60.0: sim(0.2); t += 0.2
	pk.staff.set_zone(w, Rect2i()); w.beat = pk.cams.spot(k); w.work = 0.0; w.cell = Vector2i(19, 38); w.pos = Park.pos_of(w.cell); w.target = w.pos; w.energy = 100.0; var near := false
	for i in 400:
		sim(0.2); near = near or w.cell == pk.cams.spot(k)
	print("gerufen und angekommen ", near, " ", [w.cell, w.beat, w.stage, int(w.energy), w.prey != null, pk.rascals.list.size()])
	print("per Kamera gefangen ", q.state == Rascals.CAUGHT, " nach ", snappedf(t, 0.1), " s")

func richtung() -> void:
	# Zeigt der Sitz dorthin, wohin man gerade fährt? Winkel zwischen Sitz und Bewegung, je Bahn
	H = 1.0 / 30.0
	var only := OS.get_cmdline_user_args().slice(2)
	for id in (Catalog.ids("ride") if only.is_empty() else only):
		var pk: Park = main.park
		for b in pk.buildings.duplicate(): pk.remove(b, false)
		pk.crowd.drop_all()
		road(4, 22, 35, 23)
		var d := Catalog.item(id)
		var r: Ride = pk.place(id, Vector2i(20 - d.w / 2, 22 - d.d), 0, true)
		if r is Coaster:
			r.points = CoasterTrack.magic(r); r.rebuild(); r.finished_track = true
		main.rig.start_ride(r); main.rig._blend = 1.0
		var g0: Guest = pk.crowd.spawn(); var si := r._next_free(); r.riders[si] = g0; g0.board(r, si)
		var last := Vector3.INF; var sum := 0.0; var w := 0.0; var vm := 0.0; var up := 0.0; var cam := 0.0; var n := 0; var spin := 0.0; var ly := 0.0; var flat := 0.0; var fw := 0.0
		for k in 6000:
			r.tick(H); pk.crowd.tick(H); Game.gtime += H; main.rig._process(H)
			if r.state != Ride.RUN:
				if n > 60: break
				continue
			var x := r.seat_transform(main.rig.seat).orthonormalized(); n += 1
			if last != Vector3.INF:
				var v := (x.origin - last) / H; var l := v.length()
				vm = maxf(vm, l); up += absf(v.y) * H
				var yy := atan2(x.basis.z.x, x.basis.z.z); spin = maxf(spin, absf(angle_difference(ly, yy)) / H)
				if l > 0.5:
					sum += rad_to_deg(x.basis.z.angle_to(v)) * l; w += l
					cam += rad_to_deg((-main.rig.cam.global_basis.z).angle_to(v)) * l
					var h := Vector3(v.x, 0, v.z)
					if h.length() > 0.5: flat += rad_to_deg(absf(angle_difference(yy, atan2(h.x, h.z)))) * h.length(); fw += h.length()
			ly = atan2(x.basis.z.x, x.basis.z.z); last = x.origin
		main.rig.stop_special()
		print("%-10s Sitz/Fahrt %3.0f Grad (waagerecht %3.0f)  Kamera/Fahrt %3.0f  max %4.1f m/s  Sitz dreht max %3.0f Grad/s  auf und ab %5.1f m" % [id, sum / maxf(w, 0.01), flat / maxf(fw, 0.01), cam / maxf(w, 0.01), vm, rad_to_deg(spin), up])

func sitzblick() -> void:
	# Bilder aus dem Sitz: je Bahn drei Augenblicke der Fahrt
	main.hud.root.visible = false
	H = 1.0 / 30.0
	Look.calm = false
	var only := OS.get_cmdline_user_args().slice(2)
	for id in (Catalog.ids("ride") if only.is_empty() else only):
		var pk: Park = main.park
		for b in pk.buildings.duplicate(): pk.remove(b, false)
		pk.crowd.drop_all()
		road(4, 22, 35, 23)
		var d := Catalog.item(id)
		var r: Ride = pk.place(id, Vector2i(20 - d.w / 2, 22 - d.d), 0, true)
		if r is Coaster:
			r.points = CoasterTrack.magic(r); r.rebuild(); r.finished_track = true
		for i in r.riders.size():
			var g: Guest = pk.crowd.spawn(); r.riders[i] = g; g.board(r, i)
		main.rig.start_ride(r); main.rig.seat = mini(1, r.seats.size() - 1); r.player_seat = main.rig.seat; main.rig._blend = 1.0
		RenderingServer.render_loop_enabled = false
		var n := 0; var up := 1.0
		for k in 5000:
			r.tick(H); pk.crowd.tick(H); Game.gtime += H; main.rig._process(H)
			if r.state != Ride.RUN:
				if n > 60: break
				continue
			n += 1
			var uy := r.seat_transform(main.rig.seat).basis.orthonormalized().y.y
			var sec := n * H
			var hit := -1
			for j in 3:
				if absf(sec - r.duration * [0.25, 0.5, 0.72][j]) < H * 0.51: hit = j
			if r is Coaster and uy < -0.5 and up >= -0.5: hit = 3
			up = uy
			if hit >= 0:
				RenderingServer.render_loop_enabled = true
				await shot("b_%s_%d" % [id, hit], 3)
				RenderingServer.render_loop_enabled = false
		main.rig.stop_special(); main.rig._blend = 1.0
	RenderingServer.render_loop_enabled = true

func portionen() -> void:
	# Essen in der Hand: drei Größen nebeneinander, dann ein Biss in fünf Bildern
	main.hud.root.visible = false
	sim(3); main.hud._enter_walk(); main.rig._blend = 1.0
	await get_tree().process_frame
	var p: PlayerGuest = main.rig.player
	var pk: Park = main.park
	pk.crowd.only(pk.crowd.list.filter(func(g: Guest) -> bool: return g.is_player))
	pk.director.hold = true
	p.pos = Vector3(-30, 0, 10); p.hidden = true
	var i := 0
	for id: String in ["ice", "fries", "pizza", "burger", "donut", "floss", "popcorn", "pretzel", "fruit", "lolly", "cup"]:
		for n in 3:
			for part in 2:
				var g: Guest = pk.crowd.spawn()
				g.scale = 0.9; g.hat = -1; g.umbrella = false; g.balloon = false; g.fam = null; g.hair_type = 0
				g.pos = Vector3(-7.5 + i * 1.5, 0, 12 + n * 1.5 + part * 5.2); g.yaw = 0.0; g.state = Guest.WALK; g.pose = 0; g.age = 500; g.plush = false
				g.held = id; g.size = n + 1; g.bites = n + 1 if part == 0 else maxi(0, n); g.bite_t = 0.0 if part == 0 else g.bite_len() * 0.5
				g.icon_t = 0.0
		i += 1
	Game.speed = 0.0
	pk.crowd.process_mode = Node.PROCESS_MODE_DISABLED
	var film := func(eye: Vector3, at_: Vector3, name: String) -> void:
		main.rig.film(eye, at_, 40.0, true)
		for g in pk.crowd.list:
			if g.fam: g.fam = null
			if not g.is_player: g.pose = 0
		pk.crowd.draw()
		await shot(name, 2)
	for k in 3:
		await film.call(Vector3(-5.0 + k * 5.0, 2.6, 19.6), Vector3(-5.0 + k * 5.0, 0.6, 13.2), "p_ganz%d" % k)
		await film.call(Vector3(-5.0 + k * 5.0, 2.6, 24.8), Vector3(-5.0 + k * 5.0, 0.6, 18.4), "p_biss%d" % k)
	# eine Figur nah, Ablauf
	for id: String in ["burger", "cup", "ice"]:
		var g: Guest = pk.crowd.list[-1]
		for o in pk.crowd.list:
			if o != g: o.pos = Vector3(-30, 0, 20)
		g.pos = Vector3(0, 0, 30); g.held = id; g.size = 3; g.yaw = 0.5; g._tasted = true; g.toilet = 0.0
		for k in 5:
			g.bites = 3 if k < 2 else 1
			g.bite_t = g.bite_len() * (1.0 - [0.02, 0.2, 0.45, 0.62, 0.95][k])
			await film.call(Vector3(0.5, 1.2, 32.4), Vector3(0, 0.72, 30), "p_%s%d" % [id, k])
			print(id, k, " Haltung ", g.pose, " act ", g.act, " weg ", g.gone())

func naschen() -> void:
	# Besucher: jede Größe kaufen, abbeißen, Wirkung, Müll hinwerfen, Wachi, Übelkeit, Unfall, Rucksack
	H = 0.05
	sim(20); main.hud._say_t = 0.01
	main.hud._enter_walk(); main.rig._blend = 1.0
	for i in 3: await get_tree().process_frame
	var pk: Park = main.park
	var p: PlayerGuest = main.rig.player
	var near := func(id: String) -> Building:
		for b in pk.buildings:
			if b.id == id:
				p.pos = Park.pos_of(b.gate()); p.cell = b.gate(); p.state = Guest.FREE
				return b
		print("FEHLT ", id); return null
	var act := func(t: String) -> bool:
		for a in p.actions():
			if t in a.text: a["do"].call(); return true
		print("KEINE AKTION ", t, " in ", p.actions().map(func(x): return x.text)); return false
	for id: String in ["burger", "drink", "ice"]:
		var s: Shop = near.call(id)
		for n in 3:
			p.money = 90; p.hunger = 95.0; p.thirst = 95.0; p.toilet = 10.0; p.ate = 0.0
			near.call(id)
			if n == 1:
				main.hud._refresh_guest(); main.hud.open_stall(s); await shot("n_theke_" + id, 4); main.hud.close_stall()
			var m0 := p.money
			p.buy(s, n); 
			await get_tree().create_timer(1.4).timeout
			var bites := 0
			var log_ := "%s Größe %d: Hand %s/%d kostet %d " % [id, n + 1, p.held, p.size, m0 - p.money]
			while p.held in Crowd.FOOD and bites < 6:
				p.state = Guest.FREE
				if not act.call("noch"): break
				bites += 1
				if n == 2 and bites == 2:
					sim(0.65); main.rig._blend = 1.0; await shot("n_biss_" + id, 3)
				sim(1.8)
			print(log_, "Bissen ", bites, " Hunger ", int(p.hunger), " Durst ", int(p.thirst), " Klo ", int(p.toilet), " Bauch ", int(p.ate), " danach ", p.held)
			if n < 2: p.held = ""
	# hinwerfen
	p.pos = Vector3(0, 0, 25); p.cell = Park.cell_of(p.pos); p.state = Guest.FREE
	var c0 := pk.litter_count()
	for h in pk.staff.list: h.pos = Vector3(-60, 0, 0)
	act.call("Müll hinwerfen"); print("hingeworfen: ", pk.litter_count() - c0, " Hand '", p.held, "' Geld ", p.money)
	await shot("n_wurf", 5)
	sim(1.0); var geld := p.money; act.call("Müll aufheben"); print("eigenen Müll aufheben bringt ", p.money - geld)
	# Wachi
	pk.staff.list.clear(); p.state = Guest.FREE
	pk.staff.hire("watch", true)
	for h in pk.staff.list: h.pos = p.pos + Vector3(1, 0, 0)
	p.held = "trash"; geld = p.money
	act.call("Müll hinwerfen"); print("mit Wachi (%d) kostet " % pk.staff.list.size(), geld - p.money)
	# Rucksack: große Portion einpacken und wieder nehmen
	p.state = Guest.FREE; p.held = ""; p.receive("popcorn3"); p.stow(); print("Rucksack ", Game.bag, " Hand '", p.held, "'"); p.use("popcorn3"); print("wieder in der Hand ", p.held, p.size, " Bissen ", p.bites)
	act.call("noch"); sim(1.6); p.stow(); print("angebissen einpacken: Hand ", p.held)
	# vollgestopft Achterbahn fahren
	var sick := 0
	for i in 40:
		p.held = ""; p.state = Guest.RIDE; p.ate = 130.0; p.dizzy = 1.0; p.sick = false
		for r in pk.buildings:
			if r is Coaster: p.ride = r
		p._after_ride()
		if p.state == Guest.SICK: sick += 1
		if i == 39:
			p._throw_up(); sim(1.4); main.rig.walk_yaw = p.yaw + PI + 0.9; await shot("n_uebel", 3); sim(3.0)
	print("vollgestopft: %d von 40 mal schlecht, danach Zustand frei: %s" % [sick, p.state == Guest.FREE])
	p.pos = Vector3(0, 0, 25); p.cell = Park.cell_of(p.pos); p.toilet = 100.0; p.state = Guest.FREE; var c1 := pk.litter_count(); sim(0.2); print("Unfall: Pfützen +", pk.litter_count() - c1)
	# Ich-Sicht beim Essen
	main.rig.first_person = true; p.state = Guest.FREE; p.take_food("ice3", PlayerGuest.food_of("ice3")); p.start_bite(); sim(0.5); main.rig._blend = 1.0; await shot("n_ich", 4)
	main.rig.first_person = false
	main.hud.leave_special()
	main.director_rep() if main.has_method("director_rep") else null

func klein16() -> void:
	# Theke und Einstellungen auf kleinen Bildschirmen
	sim(5); main.hud._say_t = 0.01; main.hud._enter_walk(); main.rig._blend = 1.0
	for i in 3: await get_tree().process_frame
	var p: PlayerGuest = main.rig.player
	for b in main.park.buildings:
		if b.id == "popcorn": p.pos = Park.pos_of(b.gate()); main.hud.open_stall(b)
	await shot("k16_theke", 5); main.hud.close_stall()
	p.take_food("floss3", PlayerGuest.food_of("floss3")); await shot("k16_hand", 5)
	p.held = "trash"; await shot("k16_muell", 5)
	main.hud.leave_special(); main.hud.open_settings() if main.hud.has_method("open_settings") else main.hud._open_settings(); await shot("k16_einst", 6)
	print(main.hud._settings.get_global_rect() if main.hud._settings else "-", " ", main.hud.root.size)

func _spieler() -> PlayerGuest:
	sim(12); main.hud._say_t = 0.01
	main.hud._enter_walk(); main.rig._blend = 1.0
	for i in 4: await get_tree().process_frame
	return main.rig.player

func auftraege() -> void:
	# Jeden Auftrag von einem Roboter spielen lassen: läuft zum Ziel, drückt Knöpfe. a[2]: nur dieser, a[3] = bild
	var a2 := OS.get_cmdline_user_args(); var only := a2[2] if a2.size() > 2 and a2[2] != "alle" else ""; var pic := a2.size() > 3
	var p: PlayerGuest = await _spieler()
	var pl: Play = main.park.play
	Game.hero = {"xp": 600, "toy": "bubbles", "best": {}, "done": {}, "gems": {}}
	for lap in (1 if pic else 2):
		for k: String in Quest.LIST:
			if only != "" and k != only: continue
			if not Quest.fits(k, pl): print("PASST NICHT ", k); continue
			for g in pl.givers: g.queue_free()
			pl.givers.clear()
			var a := Actor.new(Quest.LIST[k].who) if Quest.LIST[k].who != "gast" else Actor.somebody()
			a.position = p.pos + Vector3(1.5, 0, 0); a.set_meta("quest", k); a.set_meta("name", Quest.LIST[k].name if Quest.LIST[k].name != "" else "Mia")
			pl.add_child(a); pl.givers.push_back(a); pl._mark(a, true)
			if pic: main.hud.play.offer(a); await shot("q_%s_0" % k, 5)
			main.hud.play.close_offer(); p.state = Guest.FREE; p.pos.y = 0.0; p.money = 90
			pl.begin(a)
			var t := 0.0; var done := int(Hero.data().done.get(k, 0)); var x0 := int(Hero.data().xp); var shot_ := false
			while pl.quest and t < 400.0:
				var dt := get_process_delta_time(); t += dt
				var q := pl.quest
				var to := q.aim()
				if q is Quest.Hide: to = q.theo.position
				if q is Quest.Thief: to = q.thief.position
				if q is Quest.Teddy and not q.got: to = q.bear.position
				if q is Quest.Riddle and q.i < q.want.size(): to = Park.pos_of(q.want[q.i].gate())
				if q is Quest.Tracks and not q.chest.visible and q.i < q.prints.size(): to = q.prints[q.i].position
				if q is Quest.Dance:
					if not q.showing and int(t * 10) % 4 == 0: q.press(q.seq[q.at])
				if q is Quest.Clean or q is Quest.Tracks or q is Quest.Riddle:
					for c in p.actions():
						if c.text in ["Müll aufheben", "Truhe öffnen", "Hier ist es!"]: c["do"].call(); break
				if q is Quest.Water and pl._toy_t <= 0.0:
					for g in main.park.crowd.list:
						if g != p and g.state == Guest.WALK and g.pos.distance_to(p.pos) < 5.0 and Game.gtime - float(pl._wet.get(g, -99.0)) > 6.0:
							p.cam_yaw = atan2(g.pos.x - p.pos.x, g.pos.z - p.pos.z) - PI; pl._toy_t = 0.28; pl.shoot(); break
				if q is Quest.Photo and q.i < q.want.size():
					var b: Building = q.want[q.i]
					if q.near(b.position, 9.0):
						var h := b.position + Vector3.UP * float(b.def.h) * 0.45
						main.rig.cam.global_transform = Transform3D(Basis.IDENTITY, p.pos + Vector3.UP).looking_at(h, Vector3.UP); q.photo(main.rig.cam)
				if q is Quest.Sterne:
					if p.state == Guest.FREE and q.near(Park.pos_of(q.b.gate()), 1.8):
						for c in p.actions():
							if "Anstellen" in c.text: c["do"].call(); break
					for c in p.actions():
						if c.text == "Chef-Pass": c["do"].call(); break
					Game.speed = 3.0 if p.state == Guest.QUEUE else 1.0
					for s in pl._stars.duplicate():
						if s.t > 1.5: pl._catch(s)
					if int(t * 60) % 900 == 0: print("  fahrt: Zustand ", p.state, " Bahn ", p.ride.id if p.ride else "-", " will ", q.b.id, " lauf ", p.ride.run_t if p.ride else 0.0, " Sterne ", pl._caught, "/", pl._seen)
				if to != Vector3.INF and p.state in [Guest.FREE, Guest.EMOTE] and not (q is Quest.Sterne and q.near(to, 1.0)):
					var d := to - p.pos; d.y = 0.0
					p.pos += d.normalized() * minf(d.length(), 4.6 * dt * (1.7 if p.scoot else 1.0)); p.yaw = atan2(d.x, d.z)
					p.cell = Park.cell_of(p.pos)
					if q is Quest.Balloon and randf() < 0.08: p.hop()
				if pic and not shot_ and t > {"race": 5.5, "tracks": 9.0, "dance": 2.2, "ride": 30.0, "ice": 2.5}.get(k, 3.0):
					shot_ = true; main.rig.walk_yaw = p.yaw + PI; await shot("q_%s_1" % k, 4)
				await get_tree().process_frame
			Game.speed = 1.0
			print("AUFTRAG %-8s %s nach %5.1f s  Sterne %d  Funken +%d" % [k, "geschafft" if int(Hero.data().done.get(k, 0)) > done else "NICHT GESCHAFFT", t, int(Hero.data().best.get(k, 0)), int(Hero.data().xp) - x0])
			if pl.quest: print("   Zeile: ", pl.quest.line()); pl.give_up()
			if pic: await shot("q_%s_2" % k, 5)
			for i in 3: await get_tree().process_frame
	print("Kinder im Play ", pl.get_child_count(), " Stufe ", Hero.level())

func spielzeug() -> void:
	# Funkelspur, Roller, Sprung, Ballons, Wasser, Seifenblasen, Konfetti, Spielgeräte, goldener Theo, Pass, Fahrt
	var p: PlayerGuest = await _spieler()
	var pl: Play = main.park.play; var pk: Park = main.park
	Game.hero = {"xp": 1400, "toy": "bubbles", "best": {"hide": 3, "race": 2, "ice": 1}, "done": {"hide": 2, "race": 1, "ice": 1}, "gems": {"home": [1, 4]}}
	p.pos = Vector3(0, 0, 24); p.cell = Park.cell_of(p.pos); main.rig.walk_yaw = 0.0
	for i in 5: await get_tree().process_frame
	print("Funken sichtbar ", pl._spark_mm.visible_instance_count, " Spuren ", pl._trails.map(func(t): return t.pts.size()), " Theo ", pl._gems.map(func(g): return g.position))
	if not pl._trails[0].pts.is_empty():
		var a: Vector3 = pl._trails[0].pts[0]; var b: Vector3 = pl._trails[0].pts[-1]; var d := (b - a) * Vector3(1, 0, 1)
		p.pos = a * Vector3(1, 0, 1) - d.normalized() * 2.5; main.rig.walk_yaw = atan2(-d.x, -d.z); p.yaw = atan2(d.x, d.z)
	await shot("z_spur", 4)
	p.pos = Vector3(0, 0, 30); p.cell = Park.cell_of(p.pos); main.rig.walk_yaw = 0.7
	pl.use_toy("scooter"); p.move = Vector2(0, 1); p.cam_yaw = 0.7
	for i in 12: main.rig.stick = Vector2(0, 1); await get_tree().process_frame
	main.rig.stick = Vector2.ZERO; main.rig.walk_yaw = 2.2; await shot("z_roller", 2); p.stop_toys()
	for t in ["bubbles", "water", "confetti"]:
		p.state = Guest.FREE; pl._toy_t = 0.0; p.pos = Vector3(0, 0, 26); main.rig.walk_yaw = 0.8; pl.use_toy(t); await shot("z_" + t, 7)
	p.state = Guest.FREE; pl._toy_t = 0.0; pl.use_toy("balloons")
	for i in 60: await get_tree().process_frame
	main.rig.walk_pitch = -0.5; await shot("z_ballon", 3); p.stop_toys(); main.rig.walk_pitch = -0.22
	# Spielgeräte in die Wiese
	var spots := []
	for id in ["trampoline", "piano", "spray"]:
		for i in 3000:
			var c := Vector2i(randi() % 38, randi() % 38)
			if pk.can_place(id, c, 0) == "": var bd := pk.place(id, c, 0, true); spots.push_back(bd); break
	for b: Building in spots:
		p.state = Guest.FREE; p.pos = b.position + Vector3(0.3, 0, 0); p.cell = Park.cell_of(p.pos); main.rig.walk_yaw = 0.5; main.rig.walk_pitch = -0.45
		var hi := 0.0
		for i in 50: await get_tree().process_frame; hi = maxf(hi, p.pos.y)
		print(b.id, " höchster Punkt ", snappedf(hi, 0.01)); await shot("z_" + b.id, 2)
	var g: MeshInstance3D = pl._gems[0]; p.pos = g.position * Vector3(1, 0, 1) + Vector3(0, g.position.y - 0.4, 2.2); main.rig.walk_yaw = 0.0; p.float_t = 1.0; await shot("z_bommel", 2); p.stop_toys()
	p.pos = Vector3(0, 0, 26); p.state = Guest.FREE; main.hud.play.toggle_tray(); await shot("z_leiste", 6); main.hud.play.toggle_tray()
	main.hud.open_book("hero"); await shot("z_pass", 5); main.hud._book.queue_free(); main.hud._book = null
	for id in ["coaster", "whale", "carousel"]:
		for b in pk.buildings:
			if b.id == id:
				var r: Ride = b
				p.pos = Park.pos_of(r.gate()); p.cell = r.gate(); p.state = Guest.FREE; p.money = 90; p._queue_up(r); p._chef_pass()
				RenderingServer.render_loop_enabled = false
				var n := 0
				while n < 6000 and not (p.state == Guest.RIDE and r.state == Ride.RUN and r.run_t > r.duration * 0.4): n += 1; Game.speed = 3.0; await get_tree().process_frame
				Game.speed = 1.0; RenderingServer.render_loop_enabled = true
				for i in 10: await get_tree().process_frame
				await shot("z_fahrt_" + id, 2)
				for i in 200:
					for s in pl._stars.duplicate():
						if s.t > 2.0: pl._catch(s)
					await get_tree().process_frame
					if p.state != Guest.RIDE: break
				if p.state == Guest.RIDE: p._jump_off(); 
				for i in 12: await get_tree().process_frame
				await shot("z_foto_" + id, 6)
				for i in 60: await get_tree().process_frame
				break

func fahrtest() -> void:
	# Als Besucher auf der Achterbahn: Sterne, Antippen, Foto, Karte
	var p: PlayerGuest = await _spieler(); var pl: Play = main.park.play; var pk: Park = main.park
	var a2 := OS.get_cmdline_user_args()
	for id in (a2.slice(2) if a2.size() > 2 else ["coaster"]):
		var r: Ride = pk.buildings.filter(func(b): return b.id == id and b.is_open())[0]
		r.queue.clear(); p.money = 90; p.ate = 0.0; p.dizzy = 0.0; p.toilet = 0.0; p.pos = Park.pos_of(r.gate()); p.cell = r.gate(); p.state = Guest.FREE
		p._queue_up(r); p._chef_pass(); var t := 0.0; var shots := 0; var last := -1; var tapped := 0
		print(id, " Dauer ", r.duration, " Zustand ", p.state)
		while t < 260.0:
			var dt := get_process_delta_time(); t += dt
			if p.state != last: last = p.state; print("  t ", snappedf(t, 0.1), " Zustand ", p.state, " run ", snappedf(r.run_t, 0.1))
			Game.speed = 3.0 if p.state in [Guest.QUEUE, Guest.BOARD] or r.state != Ride.RUN else 1.0
			if p.state == Guest.RIDE and pl._stars.size() > 0 and pl._stars[0].t > 1.6:
				if shots < 3: await shot("f_%s_%d" % [id, shots], 1); shots += 1
				if pl._stars.size() > 0:
					var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true
					e.position = get_viewport().get_camera_3d().unproject_position((pl._stars[0].n as Node3D).global_position); e.global_position = e.position
					var c0 := pl._caught; Input.parse_input_event(e); await get_tree().process_frame; tapped += int(pl._caught > c0)
					e = e.duplicate(); e.pressed = false; Input.parse_input_event(e)
			if shots > 0 and p.state == Guest.FREE: break
			await get_tree().process_frame
		print("  gefangen durch Antippen ", tapped)
		await shot("f_%s_karte" % id, 14)

func fahrtfotos() -> void:
	# Fahrtfoto jeder Bahn
	main.hud.root.visible = false; H = 1.0 / 30.0
	main.hud._enter_walk(); await get_tree().process_frame
	var p: PlayerGuest = main.rig.player; var pl: Play = main.park.play; var pk: Park = main.park
	var only := OS.get_cmdline_user_args().slice(2)
	DirAccess.make_dir_recursive_absolute("/tmp/s")
	for id in (Catalog.ids("ride") if only.is_empty() else only):
		if id in ["stage", "puppet"]: continue
		for b in pk.buildings.duplicate(): pk.remove(b, false)
		pk.crowd.only([p] as Array[Guest])
		road(4, 22, 35, 23)
		var d := Catalog.item(id)
		var r: Ride = pk.place(id, Vector2i(20 - d.w / 2, 22 - d.d), 0, true)
		if r is Coaster: r.points = CoasterTrack.magic(r); r.rebuild(); r.finished_track = true
		for i in r.riders.size():
			if i != mini(1, r.riders.size() - 1): var g: Guest = pk.crowd.spawn(); r.riders[i] = g; g.board(r, i)
		p.seat = mini(1, r.riders.size() - 1)
		RenderingServer.render_loop_enabled = false
		for k in 400:
			r.tick(H); pk.crowd.tick(H); Game.gtime += H
			if r.state == Ride.RUN and r.run_t > minf(r.duration * 0.42, 7.5): break
		RenderingServer.render_loop_enabled = true
		pk.crowd.draw(); pl._snap = null; pl._take_snap(r)
		for i in 8: await get_tree().process_frame
		if pl._snap: pl._snap.save_png("/tmp/s/ph_%s.png" % id)

func handy17() -> void:
	Game.touch = true
	var p: PlayerGuest = await _spieler(); var pl: Play = main.park.play
	Game.hero = {"xp": 1400, "toy": "scooter", "best": {"hide": 3, "race": 2, "ice": 1}, "done": {"hide": 2, "race": 1, "ice": 1}, "gems": {"home": [1, 4]}}
	p.pos = Vector3(0, 0, 25); p.cell = Park.cell_of(p.pos); main.rig.walk_yaw = 0.0
	for i in 60: await get_tree().process_frame
	await shot("h_frei", 3)
	main.hud.play.toggle_tray(); await shot("h_leiste", 5); main.hud.play.toggle_tray()
	for k in ["riddle", "dance"]:
		var a := Actor.new(Quest.LIST[k].who); a.position = p.pos + Vector3(-0.6, 0, -1.4); a.set_meta("quest", k); a.set_meta("name", Quest.LIST[k].name); pl.add_child(a); pl.givers.push_back(a); pl._mark(a, true)
		main.hud.play.offer(a); await shot("h_%s_0" % k, 5); main.hud.play.close_offer(); pl.begin(a)
		for i in 90: await get_tree().process_frame
		await shot("h_%s_1" % k, 2); pl.finish(3, "Probe!"); await shot("h_%s_2" % k, 14)
	main.hud.open_book("hero"); await shot("h_pass", 5)

func speichern17() -> void:
	sim(5)
	Game.hero = {"xp": 500, "toy": "water", "best": {"hide": 3}, "done": {"hide": 2}, "gems": {"home": [1, 4]}}
	var s := JSON.stringify(Game.to_dict()); var d: Dictionary = JSON.parse_string(s)
	Game.hero = {}; Game.apply(d); print("wieder da: ", Game.hero)
	for bad in [{}, {"xp": "viel"}, {"xp": 50, "best": 3, "done": {"gibtsnicht": 4, "ice": "2"}, "gems": {"home": "x", "mond": [1]}}, 7, null, {"xp": -5}]:
		print(bad, " -> ", Hero.clean(bad))
	main.hud._enter_walk()
	for i in 20: await get_tree().process_frame
	print("Kinder ", main.park.play.get_child_count()); main.hud.leave_special(); 
	for i in 5: await get_tree().process_frame
	print("nach dem Gehen ", main.park.play.get_child_count(), " an ", main.park.play.on)

func landen() -> void:
	# Aus der Luft über jedem Gebäude loslassen: Man muss immer im Freien landen. Dazu Roller gegen Wände
	var p: PlayerGuest = await _spieler(); var bad := []; var n := 0; var slow := 0.0
	for b: Building in main.park.buildings:
		if b.def.cat == "deco" and not b is Landmark: continue
		p.stop_toys(); p.state = Guest.FREE; p.pos = b.position + Vector3(0.1, 5.0, 0); p.cell = Park.cell_of(p.pos); p.vy = -0.1
		var t := 0.0
		while t < 14.0 and (p.pos.y > 0.01 or t < 0.2): p._free(0.03); t += 0.03
		slow = maxf(slow, t); n += 1
		var u: Building = main.park.building_at(p.cell)
		if p.pos.y > 0.01 or (u and u.def.cat != "deco"): bad.push_back([b.id, p.pos, u.id if u else "-"])
	print("Landungen ", n, " im Haus gelandet ", bad, " längste ", snappedf(slow, 0.1))
	var stuck := 0
	for k in 60:
		p.stop_toys(); p.state = Guest.FREE; p.scoot = true; p.pos = Vector3(randf_range(-20, 20), 0, 26); p.cell = Park.cell_of(p.pos)
		var a := randf() * TAU; p.cam_yaw = a; p.move = Vector2(0, 1)
		for i in 120: p._free(0.03)
		var u: Building = main.park.building_at(p.cell)
		if u and u.def.cat != "deco": stuck += 1
	print("Roller im Haus ", stuck, " von 60, letzter Ort ", p.pos)

func ankunft() -> void:
	# So sieht der erste Augenblick als Besucher aus
	var p: PlayerGuest = await _spieler()
	for i in 45: await get_tree().process_frame
	await shot("an_0", 3)
	for i in 60: await get_tree().process_frame
	for a: Actor in main.park.play.givers: print("GEBER ", a.get_meta("quest"), " Abstand ", snappedf(a.position.distance_to(p.pos), 0.1), " vor der Kamera ", not main.rig.cam.is_position_behind(a.position), " Bild ", main.rig.cam.unproject_position(a.position + Vector3.UP), " du ", p.pos)
	await shot("an_1", 3)

func anprobe() -> void:
	# Figur-Seite: Vorschau, Auswahl, Handy quer und hoch; Netzform hin und zurück
	var p: PlayerGuest = await _spieler()
	Game.look = {"shirt": 2, "hair": 3, "style": 1, "skin": 1, "pants": 2, "eyes": 1, "pattern": 1, "short": 1, "shoes": 0}
	main.hud.open_book("look")
	for i in 12: await get_tree().process_frame
	await shot("lk_0", 4)
	var lp: LookPage = main.hud._book.find_children("*", "LookPage", true, false)[0]
	for e in [["skin", 4], ["style", 2], ["hair", 1], ["shirt", 5], ["pattern", 3], ["pants", 5], ["short", 0], ["shoes", 2], ["eyes", 2]]:
		for c in lp._chips:
			if c.key == e[0] and c.val == e[1]: c.pressed.emit()
	lp._doll.turn = 0.6
	for i in 90: await get_tree().process_frame
	await shot("lk_1", 2)
	print("LOOK ", Game.look, " Netz ", Guest.unpack(Guest.pack(Game.look)) == Game.look, " Spieler ", p.cut, " ", Guest.cut_of(Game.look), " Fenster ", lp.get_parent().get_parent().get_global_rect(), " von ", main.hud.root.size)
	for k in 200:
		lp._roll()
		if Guest.unpack(Guest.pack(Game.look)) != Game.look: print("NETZ FALSCH ", Game.look)
	for i in 60: await get_tree().process_frame
	await shot("lk_2", 2)
	main.hud._book.queue_free(); main.hud._book = null
	main.rig.walk_yaw = p.yaw + 0.3
	for i in 20: await get_tree().process_frame
	await shot("lk_park", 2)

func sterne18() -> void:
	# Sterne hängen fest im Park: Wer nur in die Mitte klickt, fängt kaum etwas; wer hinschaut, die meisten
	var p: PlayerGuest = await _spieler(); var pl: Play = main.park.play; var pk: Park = main.park
	var a2 := OS.get_cmdline_user_args(); var sum := {}
	for how in ["mitte", "ohne", "umschauen"]:
		for id in (a2.slice(2) if a2.size() > 2 else ["coaster", "carousel", "whale", "ferris", "cups"]):
			var rs := pk.buildings.filter(func(b): return b.id == id and b.is_open())
			if rs.is_empty(): continue
			var r: Ride = rs[0]
			r.queue.clear(); p.money = 90; p.ate = 0.0; p.dizzy = 0.0; p.toilet = 0.0; p.patch = 120.0; p.pos = Park.pos_of(r.gate()); p.cell = r.gate(); p.state = Guest.FREE
			p._queue_up(r); p._chef_pass(); var t := 0.0; var got := 0; var seen := 0; var wide := []; var click := 0.0; var shot_ := 0
			while t < 200.0:
				var dt := get_process_delta_time(); t += dt; click -= dt
				Game.speed = 3.0 if p.state in [Guest.QUEUE, Guest.BOARD] or r.state != Ride.RUN else 1.0
				if p.state == Guest.RIDE and r.state == Ride.RUN:
					got = pl._caught; seen = pl._seen
					var c := get_viewport().get_camera_3d(); var s := get_viewport().get_visible_rect().size
					if pl._stars.size() > 0 and click <= 0.0:
						var st: Dictionary = pl._stars[0]; var q := c.global_transform.affine_inverse() * (st.n as Node3D).global_position
						var u := c.unproject_position((st.n as Node3D).global_position)
						if how == "mitte": pl._tap(s * 0.5); click = 0.25
						elif q.z < 0.0 and Rect2(Vector2.ZERO, s).has_point(u) and st.t > 0.7:
							if how == "ohne" and a2.size() > 2 and shot_ < 2: await shot("st_%s_%d" % [id, shot_], 1); shot_ += 1
							pl._tap(u); click = 0.6
						elif how == "umschauen": main.rig.drag_look(Vector2(signf(q.x) * 14.0 if absf(q.x) > 1.0 or q.z > 0.0 else 0.0, clampf(-q.y, -1, 1) * 5.0))
				elif seen > 0: break
				if t > 150.0 and seen == 0: print("  hängt: Zustand ", p.state, " Bahn ", r.state, " offen ", r.is_open(), " Schlange ", r.queue.size()); break
				await get_tree().process_frame
			sum[how] = sum.get(how, []) + [got, seen]
			print("STERNE %-10s %-9s %d von %d" % [how, id, got, seen])
			# wieder raus: jede Fahrt fängt frisch an
			for i in r.riders.size(): if r.riders[i] == p: r.riders[i] = null
			r.queue.clear(); p.ride = null; p.goal = null; p.state = Guest.FREE; p.pos = Vector3(0, 0, 26)
			for i in 30: await get_tree().process_frame

func merken() -> void:
	# Mehrere Aufträge: ansprechen, merken, wechseln, danach hinführen
	var p: PlayerGuest = await _spieler(); var pl: Play = main.park.play; var ui: PlayUi = main.hud.play
	Game.hero = {"xp": 300, "toy": "bubbles", "best": {}, "done": {}, "gems": {}}
	p.pos = Vector3(0, 0, 26); p.cell = Park.cell_of(p.pos)
	for g in pl.givers: g.queue_free()
	pl.givers.clear()
	var i := 0
	for k in ["ice", "teddy", "water", "clean", "race"]:
		var a := Actor.new(Quest.LIST[k].who) if Quest.LIST[k].who != "gast" else Actor.somebody()
		a.position = Vector3(-1 + (i % 2) * 2, 0, 22 - i * 4); i += 1; a.set_meta("quest", k); a.set_meta("name", Quest.LIST[k].name if Quest.LIST[k].name != "" else "Mia"); pl.add_child(a); pl.givers.push_back(a); pl._mark(a, true)
	var gs := pl.givers.duplicate()
	var talk := func(a: Actor) -> bool:
		p.pos = a.position + Vector3(1.2, 0, 0.8); p.cell = Park.cell_of(p.pos); p.state = Guest.FREE
		for c in p.actions():
			if "braucht dich" in c.text: c["do"].call(); return ui.busy()
		return false
	print("reden 1 ", talk.call(gs[0])); ui.yes(); print("läuft ", pl.quest.id)
	for f in 4: await get_tree().process_frame
	print("reden 2 ", talk.call(gs[1])); for f in 20: await get_tree().process_frame
	var t0 := pl.quest.time; await shot("mk_0", 5); print("Uhr steht beim Reden ", is_equal_approx(t0, pl.quest.time)); ui.yes(); print("gemerkt ", pl.waiting.size(), " läuft ", pl.quest.id)
	for j in [2, 3]: talk.call(gs[j]); ui.yes()
	talk.call(gs[4]); ui.yes(); print("höchstens drei: ", pl.waiting.size())
	talk.call(gs[4]); ui.close_offer(); pl.begin(gs[4]); print("gewechselt zu ", pl.quest.id, " wartend ", pl.waiting.map(func(a): return a.get_meta("quest")))
	for f in 10: await get_tree().process_frame
	pl.finish(3, "Test"); for f in 20: await get_tree().process_frame
	ui.refresh(); print("Zeile: ", ui._task_l.text, " Pfeil ", pl._arrow.visible, " Wartende ", pl.waiting.size()); await shot("mk_1", 5)
	print("reden 3 ", talk.call(pl.waiting[0])); ui.yes(); print("läuft ", pl.quest.id, " wartend ", pl.waiting.size())
	pl.give_up(); pl.give_up(); print("abgelehnt, wartend ", pl.waiting.size())

func pflaster() -> void:
	var p: PlayerGuest = await _spieler()
	var d := p.doctor(); print("Pflasterhaus ", d != null)
	p.pos = Vector3(0, 0, 26); p.cell = Park.cell_of(p.pos); p._throw_up(); print("übel ", p.sick, " ", p.state == Guest.SICK)
	for i in 400:
		await get_tree().process_frame
		if p.state == Guest.FREE and i > 5: break
	main.hud.play.refresh(); for i in 5: await get_tree().process_frame
	print("frei ", p.state == Guest.FREE, " flau ", p.sick, " noch ", p._queasy, " Zeichen ", main.hud.play._feel.visible); await shot("pf_0", 5)
	p.pos = Park.pos_of(d.gate()); p.cell = d.gate(); p._plaster(d); print("danach übel ", p.sick, " Schutz ", p.patch)
	p.state = Guest.FREE; p._throw_up(); print("mit Pflaster übel ", p.sick, " ", p.state == Guest.SICK)
	main.hud.play.refresh(); await shot("pf_1", 5)

func draussen() -> void:
	# Von oben: Vorplatz mit allen Bauten, dazu begehbare Punkte
	main.hud.root.visible = false
	var o: Outside = main.park.outside
	for k in o.sites.keys(): o.tear_down(o.sites[k])
	o.road = clampi(int(OS.get_cmdline_user_args()[2]) if OS.get_cmdline_user_args().size() > 2 else 3, 1, 3); o._starter(); o._dress_road()
	var lv: int = o.road
	for k in ["park", "park", "bus", "harbor", "hangar", "station", "letters", "fountain", "statue", "trees", "flags", "lights"]: o.put(k, lv if not Outside.T[k].has("deco") else 1)
	for q in o.sites.values(): if q.kind == "park": q.gate = true; o._dress(q)
	main.world.ferry_t = 8.0; sim(60)
	print("Bauten ", o.sites.values().map(func(q): return [q.kind, q.cell, q.rot, q.lone]), " Autos ", o.cars.size())
	var c := Camera3D.new(); add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 72.0; c.far = 200; c.make_current()
	main.rig.set_process(false)
	c.global_transform = Transform3D(Basis.IDENTITY, Vector3(6, 80, 72)).looking_at(Vector3(6, 0, 71.999), Vector3.FORWARD); await shot("dr_oben", 6)
	var im := ImmediateMesh.new(); var mi := MeshInstance3D.new(); mi.mesh = im; add_child(mi)
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color.RED; m.no_depth_test = true; mi.material_override = m
	var g := PlayerGuest.new(); g.park = main.park; g.crowd = main.park.crowd
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	for x in range(-124, 125):
		for z in range(76, 212):
			var p := Vector3(x * 0.5, 0, z * 0.5); g.pos = p
			if g._walkable(p):
				im.surface_add_vertex(p + Vector3(-0.12, 6, 0)); im.surface_add_vertex(p + Vector3(0.12, 6, 0))
	im.surface_end(); await shot("dr_wege", 6); mi.queue_free()
	c.projection = Camera3D.PROJECTION_PERSPECTIVE; c.fov = 45; c.far = 900
	for e in [["dr_gesamt", Vector3(10, 46, 128), Vector3(8, 0, 60)], ["dr_kreisel", Vector3(8, 9, 82), Vector3(24, 0, 62)], ["dr_tor", Vector3(-9, 6, 66), Vector3(2, 2, 42)], ["dr_bruecke", Vector3(48, 10, 84), Vector3(110, 0, 66)], ["dr_ufer", Vector3(2, 14, 112), Vector3(-26, 0, 78)]]:
		c.global_transform = Transform3D(Basis.IDENTITY, e[1]).looking_at(e[2], Vector3.UP); await shot(e[0], 6)

func vorplatz() -> void:
	# Beispielpark von vorn, Baumenü, Bau-Geist, Straße malen, Karte, Versetzen, zu Fuß hinaus
	var o: Outside = main.park.outside; var h: Hud = main.hud; sim(40)
	main.rig.jump(Vector3(10, 0, 62), 0.0, 0.62, 62.0); await shot("vo_0", 8)
	h.open_tray("out"); await shot("vo_1", 6); h._groups.out = "deco"; h.open_tray("out"); await shot("vo_2", 6); h._groups.out = "way"
	h.town.pick("park"); await shot("vo_3", 12); main.tools.set_tool(0)
	h.town.pick("street"); main.tools.fore.draw(Vector2i(18, 7), Vector2i(24, 9)); await shot("vo_4", 10)
	print("Kosten ", main.tools.fore.cost, " gemalt ", main.tools.fore.apply(), " verbunden ", o.linked.size()); main.tools.set_tool(0)
	var q = o.sites.values().filter(func(x): return x.kind == "park")[0]
	h.town.show_site(q.plot); await shot("vo_5", 12)
	main.tools.move_site(q); main.tools.fore.hover(Vector3(-30, 0, 60)); await shot("vo_6", 10); main.tools.confirm(); print("versetzt ", q.cell, " ohne Straße ", q.lone); await shot("vo_7", 10)
	h.show_building(null)
	var p: PlayerGuest = await _spieler()
	p.pos = Vector3(0, 0, 38); p.move = Vector2(0, 0); var ways = [[Vector2(0, -1), 90], [Vector2(1, 0), 60], [Vector2(0, -1), 160]]
	p.cam_yaw = 0.0
	for w in ways:
		p.move = w[0]
		for i in w[1]: p.tick(0.05)
		print("zu Fuß ", p.pos, " ", p.actions().map(func(x): return x.text))
	p.move = Vector2.ZERO; await shot("vo_8", 20)
	p.pos = Vector3(0, 0, 100); p.tick(0.05); await shot("vo_9", 20)

func vorsichern() -> void:
	# Speichern und Laden, Park-Code, alter Spielstand mit festen Plätzen
	var o: Outside = main.park.outside; var d := JSON.parse_string(JSON.stringify(o.to_dict())) as Dictionary
	var neu := func(x: Dictionary) -> Outside:
		var p2 := Park.new(); p2.world = main.world; var q := Outside.new(); q.park = main.park; q.world = main.world; main.park.add_child(q); q.setup(main.park); q.from_dict(x); return q
	var a: Outside = neu.call(d); var e := a.to_dict()
	print("gleich nach Laden: ", JSON.stringify(e.map) == JSON.stringify(d.map), " ", a.sites.size(), "/", o.sites.size(), " Karte ", d.map.length(), " Zeichen")
	var code: String = Share.from_save({"name": "T", "isle": "home", "park": main.park.to_dict()})
	var got := Share.read(code); print("Code ", code.length(), " vorn ", str(got.get("o", [])).left(260))
	for q in main.get_tree().root.find_children("*", "Outside", true, false): pass
	for q in o.sites.values(): if q.kind == "park": q.gate = true
	var alt := {"road": 3, "plots": {"R1": {"k": "bus", "l": 2, "g": false}, "R2": {"k": "park", "l": 3, "g": true, "f": 7}, "R3": {"k": "park", "l": 1, "g": false}, "R4": {"k": "park", "l": 2, "g": false, "w": 12.0, "a": 40.0}, "L1": {"k": "harbor", "l": 3}, "L2": {"k": "hangar", "l": 1}, "L3": {"k": "station", "l": 2}, "L4": {"k": "harbor", "l": 1}}}
	var b: Outside = neu.call(alt)
	print("alt: ", b.sites.values().map(func(q): return [q.kind, q.level, q.cell, q.gate, q.fee, q.works, q.lone]))
	var c: Outside = neu.call({"road": 0, "plots": {}}); print("leer: ", c.sites.size(), " Straße ", c.road)
	c.build_road(true); print("erste Straße: ", c.linked.size(), " Felder, Kreisel ", c.rings)

func ziehhandy() -> void:
	Game.touch = true; main.hud.start_game(); for i in 30: await get_tree().process_frame
	var c: Coaster = main.park.place("coaster", Vector2i(18, 24), 0, true); main.tools.edit_track(c); main.tools.track_magic(); if main.hud._guide: main.hud._guide.finish(false)
	await shot("zh_%d" % get_viewport().size.x, 20); print(main.hud.root.size)

func ziehbahn() -> void:
	# Strecke mit der Maus ziehen, in den Ring, Berge, Extras, Teile, Ball, Fertig
	main.hud.start_game(); for i in 30: await get_tree().process_frame
	var t: BuildTools = main.tools; var pk: Park = main.park; Game.money = 90000
	for st in ["coaster", "mono", "river"]:
		var c: Coaster = pk.place(st, Vector2i(18, 24), 0, true); t.edit_track(c); main.rig.jump(c.position - Vector3(0, 0, 10), 0.0, 0.85, 62.0)
		for i in 4: await get_tree().process_frame
		if st == "coaster": await shot("zi_0", 6)
		var path := [Vector3(20, 0, 12), Vector3(22, 0, -4), Vector3(10, 0, -14), Vector3(-6, 0, -12), Vector3(-20, 0, -8), Vector3(-22, 0, 4), t.pen.goal()]
		var from: Vector2 = main.rig.cam.unproject_position(t.pen.tip())
		await maus(from, true)
		var q := t.pen.tip(); q.y = 0
		var n := 0
		for g in path:
			var a := q
			for i in 14:
				q = a.lerp(g, (i + 1) / 14.0); await maus(main.rig.cam.unproject_position(q), null); n += 1
			if st == "coaster" and g == path[3]: await shot("zi_1", 4)
		await maus(main.rig.cam.unproject_position(t.pen.goal()), false)
		for i in 6: await get_tree().process_frame
		print(st, " gezogen: Punkte ", c.points.size(), " Länge ", int(c.track.length), " rot ", c.track.bad_count, " zu ", t.pen.closed(), " Spaß ", int(c.track.fun))
		await shot("zi_2" + st, 6)
		if st == "coaster":
			t.pen.mode = "lift"; main.hud.track.refresh()
			var s: Vector2 = main.rig.cam.unproject_position(c.points[6].p); var y0: float = c.points[6].p.y
			await click(s, Vector2(0, -70)); print("Berg: ", y0, " -> ", c.points[6].p.y); await shot("zi_3", 6)
			t.pen.mode = "extra"; main.hud.track.refresh(); var tr := c.track
			await click(main.rig.cam.unproject_position(tr.pos[tr.pos.size() / 2])); for i in 3: await get_tree().process_frame
			print("Looping: ", c.track.loops); await shot("zi_4", 6)
			t.pen.mode = "parts"; main.hud.track.refresh(); await shot("zi_5", 6)
			t.pen.mode = "draw"; await click(main.rig.cam.unproject_position(c.points[2].p)); await shot("zi_6", 6); print("Ball ", t.sel)
			t.track_undo()
		t.finish_track(); print("  fertig ", c.finished_track, " gültig ", c.valid(), " Rest ", c.rest_price(), " Geld ", Game.money, " Punkte ", c.points.size(), " rot ", c.track.bad_count, " Werkzeug ", t.tool); sim(20); print("  läuft ", c.state); pk.remove(c)

func maus(p: Vector2, down) -> void:
	if down == null:
		var d := InputEventMouseMotion.new(); d.position = p; d.button_mask = MOUSE_BUTTON_MASK_LEFT; Input.parse_input_event(d)
	else:
		var m := InputEventMouseMotion.new(); m.position = p; Input.parse_input_event(m); await get_tree().process_frame
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = p; Input.parse_input_event(e)
	await get_tree().process_frame

func roboter(m: StallGame, noise: float, react: float, pics := "") -> Array:
	# spielt eine Runde. noise: Zielfehler in Punkten, react: Reaktionszeit
	var dt := 1.0 / 60.0; var t := 0.0; var wait := 0.6; var snap := 0
	m._begin()
	while m.phase == MiniGame.PLAY and t < 140.0:
		t += dt; wait -= dt
		var n := func() -> Vector2: return Vector2(randfn(0, noise), randfn(0, noise))
		match m.kind:
			"game_ducks":
				if not m._dipping and m._catch.is_empty():
					var best = null; var bd := 1e9
					for d in m._ducks:
						if d.has("bad"): continue
						var q: Vector2 = m._duck_pos(d) - Vector2(0, 26); var w: float = q.distance_to(m._hook) - d.pts * 25.0
						if w < bd: bd = w; best = d
					if best == null: m.step(dt); continue
					var d2: Dictionary = best.duplicate(); d2.u = fposmod(d2.u + d2.v * 0.22 * [1.0, -1.25, 1.7][d2.lane], 1.0)
					m._mouse = m._duck_pos(d2) - Vector2(0, 26)
					if wait <= 0.0 and m._hook.distance_to(m._mouse) < 9.0 + noise: m._mouse += n.call(); m._dip_now(); wait = 0.55 + react
			"game_cans", "game_rings":
				if wait <= 0.0:
					var goal := Vector2.ZERO
					if m.kind == "game_cans":
						if m._ball.is_empty() and m._balls > 0:
							var l = m._cans.filter(func(c): return not c.down); if l.is_empty(): m.step(dt); continue
							l.sort_custom(func(x, y): return x.p.y > y.p.y); goal = l[0].p + Vector2(m._slide(), 0); m._throw(goal + n.call() + Vector2(sin(m._t * 2.1), cos(m._t * 2.9)) * (4.0 + m.lv * 1.5)); wait = 1.0 + react
					elif m._ring.is_empty() and m._rings > 0:
						var l = m._bottles.filter(func(b): return not b.on); l.sort_custom(func(x, y): return x.p > y.p); goal = m._bottle_pos(l[0]) - Vector2(0, 46)
						m._rings -= 1; m._ring = {"to": goal + n.call() + Vector2(sin(m._t * 2.3), cos(m._t * 3.1)) * 6.0, "t": 0.0}; wait = 1.0 + react
			"game_strong":
				if wait <= 0.0 and m._puck == 0.0 and absf(m._bar - m._zone) < 0.03 + noise * 0.004: m._strike(); wait = 1.0
			"game_race":
				if wait <= 0.0 and m._count <= 0.0 and m._cool <= 0.0:
					# zielt mit Vorhalt; Gute versuchen oft den Dreier, Schwache nehmen, was kommt
					var l = m._pits(StallGame.ROLL + randfn(0.0, noise * 0.006)); var p = l[8][0] if noise < 14.0 and randf() < 0.45 and m._lid <= 0.0 else l[5 + randi() % 3][0] if randf() < 0.65 else l[randi() % 5][0]
					var to: Vector2 = p + n.call(); m._flick = Vector2((to.x - 450.0) / 1.15, (to.y - 556.0) / 0.98); m._roll_ball(); wait = 0.45 + react
			"game_whack":
				if wait <= 0.0:
					for i in 9:
						var h = m._holes[i]
						if h.k != "" and h.k != "theo" and h.bonk <= 0.0 and h.t > react:
							m._whack(m._hole(i) - Vector2(0, 30) + n.call()); wait = 0.16 + react * 0.4; break
			"game_claw":
				if m._cs == "move" and m._tries > 0:
					var l = m._pile.filter(func(c): return c.row >= 1); l.sort_custom(func(x, y): return x.c > y.c); m._mouse = l[0].p + Vector2(sin(float(m._tries) * 2.4 + float(m._pile.size())) * noise * 0.75, 0)
					if wait <= 0.0 and absf(m._cx - m._mouse.x) < 3.0 + noise * 0.6 and absf(m._swing) < 0.02 + noise * 0.003: m._drop_claw(); wait = 1.0
			"game_wheel":
				if not m._spun and wait <= 0.0: m._spin = randf_range(7, 15); m._spun = true
		m.step(dt)
		if pics != "" and snap < 2 and t > [5.0, 9.0][snap]:
			m.set_process(false); m.queue_redraw(); await shot("%s_%d" % [pics, snap], 2); snap += 1
	return [m._stars, m._score, snappedf(t, 0.1), m.lose, m.caps.duplicate()]

func greifertest() -> void:
	# Woran liegt es beim Greifer? Fehler in x beim Zupacken je Können
	for lv in [1, 8]:
		for sk in [["gut", 7.0], ["schwach", 26.0]]:
			var dx := []; var got := [0, 0, 0]; var held := [0, 0, 0]; var leer := 0
			for r in 40:
				Pals.data().lv["game_claw"] = [lv, 0]; var m := StallGame.new(); m.setup("game_claw", 1.0); m._begin(); var t := 0.0; var was := ""
				var aim := {}
				while m.phase == MiniGame.PLAY and t < 90.0:
					t += 1.0 / 60.0
					if m._cs == "move" and m._tries > 0:
						var l = m._pile.filter(func(c): return c.row >= 1); l.sort_custom(func(x, y): return x.c > y.c); aim = l[0]; m._mouse = aim.p
						if absf(m._cx - m._mouse.x) < 3.0 + sk[1] * 0.6 and absf(m._swing) < 0.02 + sk[1] * 0.003: m._drop_claw()
					was = m._cs; m.step(1.0 / 60.0)
					if was == "grip" and m._cs == "up":
						dx.push_back(absf(m._claw_tip().x - aim.p.x))
						if m._hold.is_empty(): leer += 1
						else: got[m._hold.c] += 1; held[m._hold.c] += int(m._slip < 0.0)
				m.free()
			dx.sort(); print("Stufe ", lv, " ", sk[0], " Fehler x Mitte ", snappedf(dx[dx.size() / 2], 0.1), " 90% ", snappedf(dx[dx.size() * 9 / 10], 0.1), " gefasst ", got, " gehalten ", held, " leer ", leer)

func budentest() -> void:
	# Wie schwer sind die Buden? Gut und mittel, auf Stufe 1, 4 und 8
	Game.fair = {}
	for k in Pals.SETS.map(func(e): return e[0]):
		if OS.get_cmdline_user_args().size() > 2 and k != OS.get_cmdline_user_args()[2]: continue
		for lv in [1, 2, 4, 6, 8, 10]:
			var o := "%-12s Stufe %d " % [k, lv]
			for sk in ([["gut", 7.0, 0.2], ["geübt", 10.5, 0.3], ["mittel", 15.0, 0.45], ["schwach", 26.0, 0.8]] if k == "game_race" else [["gut", 7.0, 0.2], ["mittel", 15.0, 0.45], ["schwach", 26.0, 0.8]]):
				var st := [0, 0, 0, 0]; var sc := 0.0
				for r in 12:
					Pals.data().lv[k] = [lv, 0]
					var m := StallGame.new(); m.setup(k, 1.0); var e = await roboter(m, sk[1], sk[2]); st[e[0]] += 1; sc += e[1]; m.free()
				o += "  %s %s Ø%d" % [sk[0], st, sc / 12.0]
			print(o)
	# Sammeln: wie lange dauert es?
	Game.fair = {}; var marks := {}
	for i in 4000:
		Pals.open(0 if i % 5 < 2 else 1 if i % 5 < 4 else 2, Pals.SETS[(i / 5) % 8][0])
		for g in [10, 20, 30, 40, 44, 48, 50]: if Pals.found() >= g and not marks.has(g): marks[g] = i + 1
	print("Kapseln bis zur n-ten Figur: ", marks, " Lose ", Pals.data().t)

func budenbilder() -> void:
	main.hud._close_day() if main.hud.has_method("_close_day") else null
	Game.fair = {}
	for k in OS.get_cmdline_user_args().slice(2):
		Pals.data().lv[k] = [2, 40]
		var m := StallGame.new(); m.setup(k, 1.0); main.hud.root.add_child(m); m.set_process(false); m.queue_redraw(); await shot("bb_%s_i" % k, 3)
		await roboter(m, 9.0, 0.3, "bb_" + k)
		m.caps = [2]; for i in 200: m.step(0.02)
		m.queue_redraw(); await shot("bb_%s_e" % k, 3)
		m._open(); for i in 90: m.step(0.02)
		m.queue_redraw(); await shot("bb_%s_f" % k, 30); m.free()

func mitnehmen() -> void:
	# demo: speichern, Freunde besuchen, dort eine Figur gewinnen, zu Hause ist sie da
	Pals.data().t = 40; Pals.data().p = {"3": 2}; Game.bag["bear"] = 1; var alt := Saves.slot; Saves.slot = 3
	print("gespeichert ", Game.save_game()); var full := Saves.read()
	Game.reset("visit"); Game.pack_bags(Saves.read()); print("dort ", Game.fair, Game.bag)
	Pals.data().p["7"] = 1; Pals.data().t = 90; print("heim ", Game.save_game())
	var d := Saves.read(); print("Spielstand ", d.fair, d.bag, " sonst gleich ", full.keys().all(func(k): return k in ["fair", "bag", "home"] or JSON.stringify(full[k]) == JSON.stringify(d[k])))
	Saves.erase(3); print("ohne Spielstand ", Game.save_game()); Saves.slot = alt

func rennwirt() -> void:
	# Tierrennen zu zweit, Teil 1 (Wirt, Modus story). Teil 2: menu renngast
	var pk: Park = main.park; var h: Hud = main.hud
	if h._guide: h._guide.queue_free(); h._guide = null
	Net.parents = true; Game.stars = 14; Game.money = 90000; h._show_game(true)
	var o := Vector2i(17, 30); for y in range(24, 36): for x in range(12, 26): if pk.can_place("game_race", Vector2i(x, y), 0) == "": o = Vector2i(x, y)
	var st: Shop = pk.place("game_race", o, 0, true)
	main.meet.open_park(); Net.leave(); Meet.code = [4, 5, 6, 7]; Meet.role = "wirt"; Net.enter(Net.room_of([4, 5, 6, 7]), Meet.meta(true))
	print("WIRT an ", await warte(func(): return Net.on()), " klopft ", await warte(func(): return not main.meet.asks.is_empty(), 90.0))
	var id: String = main.meet.asks[0]; h.saves.close(); main.meet.let_in(id, true, false); await _spieler()
	print("WIRT Freund da ", await warte(func(): return not main.meet.buddies.is_empty(), 60.0)); await get_tree().create_timer(4.0).timeout
	h._start_mini(st); await get_tree().process_frame; var g: StallGame = h._mini
	print("WIRT Knöpfe ", g._btns.map(func(b): return b.text)); g.call_friends()
	print("WIRT Mitmacher ", await warte(func(): return not g.peers.is_empty(), 12.0), " ", g.peers.map(func(p): return p.name)); await shot("rw_0", 2); await get_tree().create_timer(1.0).timeout; g._go_online()
	await warte(func(): return g.phase == MiniGame.PLAY, 20.0); print("WIRT Feld ", g.run.map(func(r): return [r.name, r.kind]))
	while g.phase == MiniGame.PLAY:
		if g._count <= 0.0 and g._cool <= 0.0: g._flick = Vector2((g._pits()[randi() % 9][0].x - 450.0) / 1.15, (g._pits()[randi() % 9][0].y - 556.0) / 0.98); g._roll_ball()
		await get_tree().create_timer(0.7).timeout
		if g._pt > 14.0 and g._pt < 14.8: await shot("rw_1", 2)
	print("WIRT Ende ", g._msg, " ", g.run.map(func(r): return [r.name, r.n, r.end])); await get_tree().create_timer(25.0).timeout

func renngast() -> void:
	Net.parents = true; await get_tree().create_timer(3.0).timeout
	main.hud.meet._tap = [4, 5, 6, 7]; main.hud.meet._go(); await get_tree().create_timer(150.0).timeout; print("GAST kam nie an")

func renngast_da() -> void:
	var h: Hud = main.hud
	print("GAST Einladung ", await warte(func(): return h._invite != null and is_instance_valid(h._invite), 90.0)); await shot("rg_0", 4)
	for b in h._invite.find_children("*", "Button", true, false): b.pressed.emit()
	await get_tree().process_frame; var g: StallGame = h._mini; await shot("rg_1", 4)
	print("GAST Start ", await warte(func(): return g.phase == MiniGame.PLAY, 20.0), " Feld ", g.run.map(func(r): return [r.name, r.kind]))
	while g.phase == MiniGame.PLAY:
		if g._count <= 0.0 and g._cool <= 0.0: var q = g._pits()[randi() % 9][0]; g._flick = Vector2((q.x - 450.0) / 1.15, (q.y - 556.0) / 0.98); g._roll_ball()
		await get_tree().create_timer(0.5).timeout
		if g._pt > 14.0 and g._pt < 14.6: await shot("rg_2", 2)
	print("GAST Ende ", g._msg, " ", g.run.map(func(r): return [r.name, r.n, r.end])); await get_tree().create_timer(6.0).timeout

func rennfeld() -> void:
	# demo: ein volles Rennen in der Bude, von vorn
	main.hud.root.visible = false; var pk: Park = main.park; sim(40); var b: Shop = pk.buildings.filter(func(q): return q.id == "game_race")[0]
	var l = pk.crowd.list.filter(func(g): return g.state == Guest.WALK and not g.is_player and g.fam == null).slice(0, 5)
	for g in l: g.goal = b; g.cell = b.gate(); g.pos = b.position + b.global_transform.basis.z * 5.0; g.target = g.pos
	var most := 0
	for i in 60:
		sim(0.25); most = maxi(most, 5 - b.stands.count(null))
		if most >= 4: break
	sim(3.0); print("am Rennen ", most, " ", b.stands.size(), " Lauf ", b._run)
	var f: Vector3 = b.global_transform.basis.z.rotated(Vector3.UP, 0.2); main.rig.set_process(false)
	main.rig.cam.global_transform = Transform3D(Basis.IDENTITY, b.position + f * 10.0 + Vector3.UP * 5.0).looking_at(b.position + Vector3.UP * 2.9, Vector3.UP); await shot("rf_0", 4)

func hausfahrt() -> void:
	# free: Fahrt durch die Zimmer. hausfahrt <ghost|fun> <zimmer,zimmer,...> [alle x sekunden] [abstand z]
	var a := OS.get_cmdline_user_args(); var k := a[2]; var pk: Park = main.park; var h: Hud = main.hud; Game.money = 90000; Game.stars = 40
	var r: HouseRide = pk.place(k, Vector2i(14, 18), 0, true)
	if a.size() > 3 and a[3] != "alle": r.rooms = Array(a[3].split(","))
	elif a.size() > 3: r.rooms = HouseRooms.of(k)
	h._enter_ride(r); await get_tree().process_frame
	r._start(); r.state = Ride.RUN; r.run_t = 0.0; Game.speed = 0.0; main.rig._blend = 1.0
	print("Zimmer ", r.rooms.size(), " Dauer ", snappedf(r.duration / Ride.CALM[0], 0.1), " s, Tour ", r._planned)
	var every := float(a[4]) if a.size() > 4 else 0.0; var next := HouseRide.IN + 0.2; var last := -1; var n := 0
	if every == 0.0: h.root.visible = false
	while r.run_t < r.duration:
		r.run_t += 0.08; r._run(0.08)
		if every > 0.0:
			if r.run_t >= next: next += every; await shot("hf_%02d" % n, 3); n += 1
		elif r.tour:
			# je Zimmer zwei Bilder: kurz hinter der Tür und vor der Szene
			var z := r.tour._z - r.tour.room * 14.0; var id: String = r.rooms[r.tour.room]; var st: float = HouseRooms.LIST[id].stop
			var q := r.tour.room * 2 + (0 if z < (st if st > 0.0 else 7.0) - 0.1 else 1)
			if h.root.visible == false: r.tour._sign.visible = false
			if q != last and z > 1.9: last = q; n += 1; if n in [2, 4]: print("Lichter ", get_tree().root.find_children("*", "Light3D", true, false).filter(func(l): return l.is_visible_in_tree()).map(func(l): return [l.get_class(), l.light_energy, l.shadow_enabled]))
			if q == last and not FileAccess.file_exists("/tmp/s/hr_%s_%d.png" % [id, q % 2]): await shot("hr_%s_%d" % [id, q % 2], 3)
func fenster() -> void:
	# demo: alle Fenster aufmachen und messen, ob etwas über den Bildschirm hinausragt. fenster [bild]
	var h: Hud = main.hud; if h._guide: h._guide.queue_free(); h._guide = null
	var pic := OS.get_cmdline_user_args().size() > 2; h._close_day(); Game.money = 90000
	for id in Catalog.THINGS: Game.home[id] = 1
	for i in 26: Game.bag_add(Catalog.THINGS.keys()[(i * 3) % Catalog.THINGS.size()])
	for i in 50: Pals.data().p[str(i)] = 1 + i % 3
	await _spieler()
	var im := Image.create(560, 420, false, Image.FORMAT_RGB8); im.fill(Color("88aacc")); DirAccess.make_dir_recursive_absolute(Hud.PHOTOS); for i in 14: im.save_jpg("%s/%d.jpg" % [Hud.PHOTOS, i])
	var jobs := []
	for t in ["hero", "bag", "room", "stamps", "pals", "wall", "photos", "look"]: jobs.push_back(["Heft " + t, h.open_book.bind(t)])
	var close := func() -> void:
		h.saves.close(); h.close_park_book(); h.close_tray()
		if h._book: h._book.queue_free(); h._book = null
		if h._settings: h._settings.queue_free(); h._settings = null
		if h._confirm: h._confirm.queue_free(); h._confirm = null
	var run := func(l: Array) -> void:
		for j in l:
			if OS.has_environment("NUR") and not str(j[0]).to_lower().replace(" ", "_") in OS.get_environment("NUR").split(","): continue
			close.call(); await get_tree().process_frame; (j[1] as Callable).call(); for i in 5: await get_tree().process_frame
			for dim in h.root.get_children():
				if dim is ColorRect and dim.is_visible_in_tree() and not dim.is_queued_for_deletion():
					for p in dim.get_children():
						if p is Control and p.size.x > 60.0:
							var r: Rect2 = p.get_global_rect(); var full := Rect2(Vector2.ZERO, h.root.size)
							var out := not full.grow(1.0).encloses(r); var cut := 0
							for q in p.find_children("*", "Button", true, false) + p.find_children("*", "Label", true, false):
								if q.is_visible_in_tree() and not p.get_global_rect().grow(4.0).encloses(q.get_global_rect()) and not _im_rollfeld(q, p): cut += 1
							print("%-26s %4d x %4d  Maß %.2f %s%s" % [j[0], r.size.x, r.size.y, p.scale.x, "RAGT HINAUS " if out else "", "%d Teile außerhalb" % cut if cut else ""])
			_zu_lang(h.root, str(j[0]))
			if pic: await shot("fe_" + str(j[0]).replace(" ", "_"), 2)
	await run.call(jobs); close.call(); h.leave_special(); for i in 4: await get_tree().process_frame
	jobs = [["Menü", h.open_more], ["Pause", h.open_pause], ["Einstellungen", h.open_settings], ["Feiern", h.open_party], ["Weltkarte", h.map.open], ["Freunde", h.meet.open], ["Eltern", h.meet._ask.bind(func(): pass)], ["Geschichtenbuch", h.tale.open_book], ["Team", h.team.open_list], ["Einstellen", h.team.open_hire.bind("cleaner")], ["Parade", h.friends.open_parade], ["Park zeigen", h.friends.open_share.bind(Game.to_dict())], ["Code", h.friends.open_code]]
	for e in ParkBook.TABS: jobs.push_back(["Parkbuch " + e[0], h.open_park_book.bind(e[0])])
	await run.call(jobs); close.call()

func _merk(t: String, f := "/tmp/s/zulang.txt") -> void:
	var a := FileAccess.open(f, FileAccess.READ_WRITE if FileAccess.file_exists(f) else FileAccess.WRITE); a.seek_end(); a.store_line(t.replace("\n", " ")); a.close()

## Texte, die nicht in ihr Feld passen (wichtig für andere Sprachen)
func _zu_lang(top: Node, wo: String) -> void:
	for q in top.find_children("*", "Label", true, false) + top.find_children("*", "Button", true, false):
		if not (q as Control).is_visible_in_tree() or str(q.text) == "": continue
		var t := Loc.t(str(q.text)); _merk(t, "/tmp/s/gezeigt.txt"); var fo: Font = q.get_theme_font("font"); var fs: int = q.get_theme_font_size("font_size"); var w: float = q.size.x
		if q is Button:
			if (q as Button).autowrap_mode != TextServer.AUTOWRAP_OFF: continue
			var sb: StyleBox = q.get_theme_stylebox("normal"); w -= sb.get_minimum_size().x + (30.0 if (q as Button).icon else 0.0)
			if not (q as Button).clip_text and (q as Button).text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING: continue
		elif (q as Label).autowrap_mode != TextServer.AUTOWRAP_OFF:
			if (q as Label).get_visible_line_count() < (q as Label).get_line_count(): _merk("ABGESCHNITTEN %s: %s" % [wo, t.left(70)])
			continue
		elif not (q as Label).clip_text and (q as Label).text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING: continue
		var need := fo.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if need > w + 2.0: _merk("ZU LANG %s: %s %d > %d" % [wo, t.left(70), need, w])

func _im_rollfeld(q: Node, top: Node) -> bool:
	while q != top and q: q = q.get_parent(); if q is ScrollContainer: return true
	return false

func schalter() -> void:
	# free: jeden Knopf der Einstellungen mit echten Mausklicks bedienen und danach Text, Farbe und Zustand ansehen
	var h: Hud = main.hud; if h._guide: h._guide.queue_free(); h._guide = null
	h._close_day(); h.open_settings(); await shot("sw_0", 6)
	var find := func(t: String) -> Array: return h._settings.find_children("*", "Button", true, false).filter(func(b): return t == "" or b.text == t)
	for step in ["Aus", "An", "Schön", "Automatisch", "Schnell", "I", "III"]:
		for q: Button in find.call(step):
			var row: String = q.get_parent().find_children("*", "Label", true, false).map(func(l): return l.text).reduce(func(x, y): return x + y, "")
			if row.begins_with("Freunde"): continue
			var at: Vector2 = q.get_global_rect().get_center() * Vector2(get_window().size) / h.root.size
			for down in [true, false]:
				var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = at; e.global_position = at; get_viewport().push_input(e, false); await get_tree().process_frame; await get_tree().process_frame
			print("%-28s %-12s -> %-12s gedrückt %s Farbe %s" % [row, step, q.text, q.is_pressed() or q.get_draw_mode() in [BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED], (q.get_theme_stylebox("normal") as StyleBoxFlat).bg_color.to_html(false)])
	await shot("sw_1", 6)

func zimmer() -> void:
	# free: Zimmer aussuchen, bezahlen, speichern, teilen; dann als Besucher mitfahren und Geister antippen. zimmer <ghost|fun>
	var k := OS.get_cmdline_user_args()[2]; var pk: Park = main.park; var h: Hud = main.hud; if h._guide: h._guide.queue_free(); h._guide = null
	h._close_day(); Game.mode = "story"; Game.money = 90000; Game.stars = 40; h._show_game(true)
	var o := Vector2i(17, 28); for y in range(24, 34): for x in range(10, 26): if pk.can_place(k, Vector2i(x, y), 0) == "" and pk.is_path(Building.gate_of(Catalog.item(k), Vector2i(x, y), 0)): o = Vector2i(x, y)
	var r: HouseRide = pk.place(k, o, 0, true)
	for i in 3: pk.set_path(r.gate() + Vector2i(0, i), true) if pk.has_method("set_path") else null
	h.show_building(r); await shot("zi_0", 8); h.show_building(null)
	h.rooms.open(r); await shot("zi_1", 6); h.rooms.open(r, 0, "add"); await shot("zi_2", 6)
	var m0 := Game.money; h.rooms._take(r, HouseRooms.of(k)[4]); print("Zimmer ", r.rooms, " bezahlt ", m0 - Game.money); h.rooms.open(r, 1, "swap"); m0 = Game.money; h.rooms._take(r, HouseRooms.of(k)[mini(8, HouseRooms.of(k).size() - 1)]); print("getauscht ", r.rooms, " bezahlt ", m0 - Game.money); h.saves.close()
	var d := r.to_dict(); var l := r.rooms.duplicate(); r.rooms = []; r.from_dict(d); print("Spielstand gleich ", r.rooms == l)
	var c := Share.one(d, 0); print("Code ", c); var alt := Share.put(pk, k, [0, 8, 8, 0] + c.slice(4)); print("geteilt gleich ", alt != null and (alt as HouseRide).rooms == l, " kaputt ", HouseRooms.clean(k, [99, "x", -3, null]) == HouseRooms.START[k])
	if alt: pk.remove(alt)
	var p: PlayerGuest = await _spieler(); p.pos = Park.pos_of(r.gate()); p.cell = r.gate()
	for g in pk.crowd.list.slice(0, 5): if not g.is_player: g.goal = r; g.cell = r.gate(); g.pos = Park.pos_of(r.gate()); g.ticket = "band"
	r.queue.push_back(p); p.ride = r; r.queue.pop_back(); r.riders[2] = p; p.board(r, 2)
	var t := 0.0; while r.state != Ride.RUN and t < 60.0: sim(0.25); t += 0.25
	print("fährt ", r.state == Ride.RUN, " Mitfahrer ", r.rider_count(), " Dauer ", snappedf(r.duration / Ride.CALM[0], 0.1)); var n := 0; var pics := 0; var play: Play = pk.play
	while r.state == Ride.RUN and t < 400.0:
		sim(0.1); t += 0.1; await get_tree().process_frame
		if r.tour and play._stars.size() > 0:
			var s: Dictionary = play._stars[0]
			if s.t > 0.8 and randf() < 0.05: play._tap(get_viewport().get_camera_3d().unproject_position(s.n.global_position)); n += 1
		if int(t / 9.0) > pics: pics = int(t / 9.0); await shot("zf_%02d" % pics, 1)
	print("getippt ", n, " Punkte ", play._caught, " von ", play._seen, " Sonne ", pk.world.sun.visible, " drinnen ", pk.world.inside, " Tour weg ", r.tour == null, " Ort ", p.pos); sim(2.0); await shot("zi_9", 10)

func woistspuk() -> void:
	await get_tree().create_timer(2.0).timeout
	for b in main.park.buildings: if b.id in ["ghost", "fun"]: print(b.id, " ", main.rig.cam.unproject_position(b.global_position + Vector3.UP * 3.0))

func wuerfel() -> void:
	# free: viele Parks würfeln, Zeit und Inhalt messen. Nur auf der Heimatinsel (andere Länder: vorschau)
	var pk: Park = main.park
	var a := OS.get_cmdline_user_args(); var only := int(a[2]) if a.size() > 2 else -1       # free wuerfel <größe> [anzahl]
	for s in 6:
		if only >= 0 and s != only: continue
		for n in (int(a[3]) if a.size() > 3 else 5):
			for b in pk.buildings.duplicate(): pk.remove(b, false)
			pk.path.fill(0); pk.paths_changed(); var t0 := Time.get_ticks_msec(); var m := ParkMaker.new(pk); m.make({"isle": "home", "size": s, "seed": 1000 + n * 37})
			var ab := pk.buildings.filter(func(b): return b.def.cat in ["ride", "shop", "game", "hotel"] and not pk.connected(b)).map(func(b): return b.id)
			print("Größe %d %-7s %5d ms " % [s, m.style, Time.get_ticks_msec() - t0], m.summary(), " alles ", pk.buildings.size(), " Wege ", m._ways.size(), " ohne Weg ", ab, " Strecken ", pk.buildings.filter(func(b): return b is Coaster).map(func(c): return [c.id, c.valid()]))
			if n < 2: main.hud.root.visible = false; main.rig.jump(Vector3(0, 0, -Island.GROW[s] * 2.0), 0.0, 1.35, 88.0 + Island.GROW[s] * 4.0); await shot("wu_%d_%d" % [s, n], 6)

func vorschau() -> void:
	# look: Vorschau in einem Land, neu würfeln, nehmen, vergleichen. look vorschau <land> <größe>
	var h: Hud = main.hud; var a := OS.get_cmdline_user_args(); await shot("vo_%s_%s" % [a[2], a[3]], 12); print("Inhalt ", h.maker.maker.summary(), " Gebäude ", main.park.buildings.size(), " Haltung ", main.park.staff.list.size())
	var t0 := Time.get_ticks_msec(); h.maker.spec = ParkMaker.roll(a[2], int(a[3])); h.maker.build(); print("neu in ", Time.get_ticks_msec() - t0, " ms ", h.maker.maker.summary(), " Gebäude ", main.park.buildings.size(), " Personal ", main.park.staff.list.size()); await shot("vn_%s_%s" % [a[2], a[3]], 12)
	var c := []; h.wants_new.connect(func(j): c.push_back(j)); h.maker._take(); await shot("vt_%s" % a[2], 5)
	var job := {"mode": "free", "demo": true, "isle": a[2], "name": "Testland", "made": JSON.parse_string(JSON.stringify(main.park.to_dict()))}; job.made["guests"] = 80
	merk = [main.park.buildings.map(func(b): return [b.id, b.origin, b.rot, b.level]), main.park.path.duplicate()]; stufe2 = job; get_tree().reload_current_scene(); await get_tree().create_timer(60.0).timeout

func vorschau_da() -> void:
	var a := OS.get_cmdline_user_args(); var pk: Park = main.park
	print("übernommen gleich: Gebäude ", merk[0] == pk.buildings.map(func(b): return [b.id, b.origin, b.rot, b.level]), " Wege ", merk[1] == pk.path, " Insel ", Game.isle, " Land ", Park.land, " Gäste ", pk.crowd.list.size(), " Spielart ", Game.mode)
	await shot("vs_%s_%s" % [a[2], a[3]], 12); main.rig.jump(Vector3(0, 0, 58), 0.3, 0.6, 60.0); await shot("vf_%s" % a[2], 8); main.hud.map.open(); await shot("vk_%s" % a[2], 6); main.hud.saves.close(); sim(60); print("nach 60 s Gäste ", pk.crowd.list.size(), " Laune ", snappedf(Game.happiness, 1), " Fahrten ", pk.buildings.filter(func(b): return b is Ride and b.visits > 0).size()); print("gespeichert ", Game.to_dict().park.b.size(), " ", Share.from_save(Game.to_dict()).length())

func anzahl() -> void:
	# demo: Wie viele stehen schon? Häkchen auf den Karten
	var h = main.hud
	for c in ["ride", "shop", "deco", "out", "staff", "hotel", "game"]:
		if not Catalog.CATS.has(c) and c != "staff": print("fehlt ", c); continue
		h.open_tray(c); await shot("an_" + c, 5)
		print(c, " ", h.build.cards.keys().map(func(k): return [k, h.built(k)]))

func wueste() -> void:
	# free: Kreisel mit Straßen direkt darüber und darunter, Zebrastreifen, auf Wüstenboden mit Raster
	var o: Outside = main.park.outside; main.hud.root.visible = false; o.from_dict({"road": 2}); main.park.world.ground_mat.set_shader_parameter("biome", 1)
	var form := ["..............................", "..................w...........", "...............XXXwXXXX.......", "...............XXXXXXXX.......", "................X.X...........", "................XXXXXXXXXXXXXX", "..........XXXXXXXXXXXXX..w....", "....................w....w....", "....................w.........", ".............................."]
	for y in Outside.H: for x in Outside.W: o.ground[y * Outside.W + x] = {"X": Outside.STREET, "w": Outside.PATH, ".": Outside.GRASS}[form[y][x]]
	for q in [Vector2i(18, 2), Vector2i(25, 5)]: o.ground[q.y * Outside.W + q.x] = Outside.STREET
	o.ground[4 * Outside.W + 25] = Outside.PATH
	for s in o.sites.values().duplicate(): o.tear_down(s)
	main.tools.set_tool(BuildTools.LANE, "street"); o._net(); main.rig.jump(Vector3(20, 0, 66), 0.0, 1.1, 46.0); await shot("wu_1", 6); main.rig.jump(Vector3(8, 0, 64), 0.3, 0.8, 24.0); await shot("wu_2", 6)

func dekotipp() -> void:
	# demo: jede Deko antippen, versetzen, drehen, färben, abreißen
	var t = main.tools; var pk: Park = main.park; var seen := {}; var miss := []
	for b in pk.buildings.duplicate():
		if b.def.cat != "deco" or seen.has(b.id): continue
		seen[b.id] = true
		main.rig.jump(b.position, 0.4, 0.8, 16.0); main.rig.cam.force_update_transform(); await get_tree().process_frame; await get_tree().process_frame
		var h: Building = t.pick(main.rig.cam.unproject_position(b.position + Vector3.UP * minf(0.9, b.def.h * 0.5)))
		if h != b: miss.push_back([b.id, h.id if h else "-"])
	print("Deko-Sorten ", seen.size(), " nicht getroffen ", miss)
	var f: Building = pk.buildings.filter(func(b): return b.id == "hedge" or b.id == "gnome")[0]
	main.rig.jump(f.position, 0.4, 0.8, 16.0); main.hud.show_building(f); await shot("de_1", 6)
	var n0: int = pk.buildings.size(); var g0: int = Game.money
	f.set_hue(0.5); t.lift(f); await shot("de_2", 6)
	t.set_tool(BuildTools.NONE); print("abgebrochen: noch da ", f.visible, " ", pk.buildings.size() == n0, " lifted ", pk.lifted)
	t.lift(f); var was: Vector2i = f.origin; var free := Vector2i(-1, -1)
	for x in range(4, 36):
		for y in range(4, 30):
			if free.x < 0 and pk.can_place(f.id, Vector2i(x, y), 0) == "": free = Vector2i(x, y)
	t.cell = free; t._move_ghost(); t.confirm(); await get_tree().process_frame
	var n: Building = main.hud._info_b
	print("versetzt ", was, " -> ", n.origin, " gewollt ", free, " Farbe ", n.hue, " Anzahl gleich ", pk.buildings.size() == n0, " Geld gleich ", Game.money == g0, " alter Platz frei ", pk.building_at(was) == null)
	main.rig.jump(n.position, 0.4, 0.8, 16.0); await shot("de_3", 8)
	var r0: int = n.rot; main.hud._turn_deco(n); print("gedreht ", r0, " -> ", main.hud._info_b.rot)
	var way: Array = pk.buildings.filter(func(b): return b.on_way)
	if not way.is_empty(): main.hud.show_building(way[0]); main.rig.jump(way[0].position, 0.4, 0.8, 14.0); await shot("de_4", 6); t.lift(way[0]); print("Wegmöbel darf auf eigenen Platz ", pk.can_place(way[0].id, way[0].origin, 0) == ""); t.set_tool(BuildTools.NONE)
	var m: Array = pk.buildings.filter(func(b): return b is Landmark)
	if not m.is_empty(): main.hud.show_building(m[0]); await shot("de_5", 6)

func bahnurteil() -> void:
	# demo: Wie gut sind Zauberstab-Bahnen, eine einfache und eine richtig gute?
	var pk: Park = main.park; Game.mode = "free"
	for b in pk.buildings.duplicate():
		if b.origin.y < 29: pk.remove(b, false)
	for id in ["coaster", "river", "mono"]:
		var co: Coaster = pk.place(id, Vector2i(18, 24), 0, true) as Coaster; var l := []; var sum := {}
		for k in 24:
			co.points = CoasterTrack.magic(co); co.rebuild(); l.push_back(int(co.track.fun))
			for q in co.track.parts + co.track.faults: sum[q[0]] = float(sum.get(q[0], 0.0)) + q[1] / 24.0
		l.sort(); print(id, " Zauberstab ", l, " ", sum)
		# Wie weit kommt man höchstens? Kleine Verbesserungen, bis nichts mehr geht
		var best: Array = co.points; var bf: float = 0.0
		for run in 3:
			var cur: Array = CoasterTrack.magic(co); var cf := 0.0
			for k in 1400:
				var c: Array = cur.duplicate(true); var r := randf()
				if r < 0.15 and c.size() < 24: var j := randi_range(0, c.size()); var a: Vector3 = c[j - 1].p if j > 0 else c[0].p; var e: Vector3 = c[j].p if j < c.size() else c[-1].p; c.insert(j, {"p": CoasterTrack._clamp((a + e) * 0.5 + Vector3(randf_range(-6, 6), randf_range(-5, 6), randf_range(-6, 6))), "loop": false})
				elif r < 0.2 and c.size() > 4: c.remove_at(randi() % c.size())
				elif r < 0.27 and id == "coaster": var q: Dictionary = c.pick_random(); q.loop = not q.loop; q.p.y = 1.5 if q.loop else q.p.y
				else: var q: Dictionary = c.pick_random(); q.p = CoasterTrack._clamp(q.p + Vector3(randf_range(-4, 4), randf_range(-4, 4), randf_range(-4, 4)))
				var f := CoasterTrack._score(co, co.global_transform, c)
				if f > cf: cf = f; cur = c
			if cf > bf: bf = cf; best = cur
		co.points = best; co.rebuild(); print(id, " bestes ", snappedf(bf, 1), " Punkte ", best.size(), " Länge ", int(co.track.length), " ", co.track.parts.map(func(q): return "%s %d/%d" % [q[0], q[1], q[2]]), co.track.faults.map(func(q): return "%s -%d" % [q[0], q[1]]))
		main.hud.root.visible = false; main.rig.jump(Vector3(0, 0, -4), 0.5, 0.75, 70.0); await shot("bu_" + id, 6)
		pk.remove(co, false); await get_tree().process_frame

func ratlos() -> void:
	# demo: Vor dem Tor ohne Gehweg: Fragezeichen, Laune, heimfahren; dann Weg legen
	var o: Outside = main.park.outside; Game.mode = "story"; Game.money = 50000
	print("Beispielpark ohne Gehweg: ", o.sites.values().filter(func(s): return s.cut).map(func(s): return s.kind))
	main.hud.root.visible = true; main.rig.jump(Vector3(6, 0, 66), 0.0, 1.2, 84.0); await shot("ra_0", 6)
	for y in Outside.H: for x in Outside.W: if o.at(Vector2i(x, y)) == Outside.PATH and not Outside.fixed(Vector2i(x, y)): o.ground[y * Outside.W + x] = Outside.GRASS
	o._net(); print("abgeschnitten: ", o.sites.values().filter(func(s): return s.cut).map(func(s): return s.kind))
	for g in main.park.crowd.list.duplicate(): if not g.is_player: main.park.crowd.drop(g)
	var says := []; Game.say.connect(func(t): says.push_back(t)); var most := 0; var m0: float = Game.happiness
	for k in 1600:
		sim(0.05); most = maxi(most, main.park.crowd.list.filter(func(g): return g.astray).size())
		if k == 900:
			var a = main.park.crowd.list.filter(func(g): return g.astray and g.icon == "question")
			if not a.is_empty(): main.rig.jump(a[0].pos, 0.2, 0.7, 24.0); await shot("ra_1", 6)
	print("irren umher bis ", most, " Laune ", m0, " -> ", Game.happiness, " heute verirrt ", main.park.director.today.get("extra", {}), " Theo: ", says)
	var s: Outside.Site = o.sites.values().filter(func(q): return q.kind == "harbor")[0]
	main.hud.town.show_site(s.plot); await shot("ra_2", 6); var g0: int = Game.money; var plan := o.pave_plan(s); o.pave(s); print("Weg ", plan.size(), " Felder, bezahlt ", g0 - Game.money, " verbunden ", not s.cut)
	for q in o.sites.values(): if q.cut: print(q.kind, " Plan ", o.pave_plan(q).size(), " geht ", o.pave(q))
	main.rig.jump(Vector3(6, 0, 66), 0.0, 1.2, 84.0); await shot("ra_3", 6); var in0: int = main.park.crowd.list.filter(func(g): return g.inside()).size(); sim(90); print("im Park ", in0, " -> ", main.park.crowd.list.filter(func(g): return g.inside()).size(), " noch ratlos ", main.park.crowd.list.filter(func(g): return g.astray).size())

func zonen() -> void:
	# free: grün und grau vor dem Tor
	var o: Outside = main.park.outside; o.from_dict({"road": 1}); Game.mode = "free"
	for k in ["harbor", "park", "bed", "walk"]:
		main.tools.set_tool(BuildTools.LANE if k == "walk" else BuildTools.SITE, k); await get_tree().create_timer(0.8).timeout
		if k != "harbor": main.rig.jump(Vector3(4, 0, 66), 0.0, 1.1, 84.0)
		await shot("zo_" + k, 6)
	for q in 4: Game.toast.emit("Doppelt?", "warn")
	print("Meldungen ", main.hud._toasts.get_child_count())

func stege() -> void:
	# free: jede Stufe von Hafen, Hangar und Bahnhof von oben, mit den Wegen der Leute als Punkte
	var o: Outside = main.park.outside; main.hud.root.visible = false; o.from_dict({"road": 1})
	for lv in 3:
		for s in o.sites.values().duplicate(): o.tear_down(s)
		var x := 11
		for k in ["harbor", "hangar", "station"]:
			var s: Outside.Site = o.build(k, Vector2i(x, 8), 0, lv + 1, true); x -= 4
			if s == null: print("nicht gebaut ", k); continue
			for off in [Vector2(-0.6, -0.6), Vector2(0.6, 0.6)]:
				var from: Vector3 = {"harbor": Vector3(1.4, 0.32, 21.0), "hangar": Vector3(-0.5, 0.05, 9.5), "station": Vector3(0.6, 1.24, 0.0)}[k]
				for w in [[s.xf() * from] + o._inside(s).map(func(p): return s.xf() * p), o.home_way(s.plot, off)]:
					for j in w.size() - 1:
						for q in 10:
							var m := MeshInstance3D.new(); m.mesh = SphereMesh.new(); m.scale = Vector3.ONE * 0.35; m.position = (w[j] as Vector3).lerp(w[j + 1], q / 10.0) + Vector3.UP * 0.4; o.add_child(m)
		main.rig.jump(Vector3(-24, 0, 88), 0.0, 1.25, 50.0); await shot("sg_%d" % (lv + 1), 5)

func ufer() -> void:
	# demo: Schwebt am Ufer jemand über dem Wasser?
	var o: Outside = main.park.outside; var bad := {}; var n := 0
	for k in 5000:
		sim(0.05)
		if k % 4: continue
		for g in main.park.crowd.list:
			if g.hidden or g.is_player: continue
			var e: float = Island.edge(g.pos.x, g.pos.z, Island.shape(Park.land))
			if e > 5.0 or absf(g.pos.x) < 3.6: continue
			n += 1; var best := INF; var who := ""
			for s in o.sites.values():
				if not Outside.shore(s.kind): continue
				var q: Vector3 = s.xf().affine_inverse() * g.pos; var w: Array = {"harbor": [1.4, 1.3], "hangar": [0.0, 1.7], "station": [0.0, 1.6]}[s.kind]
				var d: float = maxf(0.0, absf(q.x - w[0]) - w[1])
				if d < best: best = d; who = "%s%d %s" % [s.kind, s.level, ["ARRIVE","?","","","","","","LEAVE"][g.state] if g.state < 8 else str(g.state)]
			if best > 0.05:
				if not bad.has(who): bad[who] = [0, 0.0, null]
				bad[who][0] += 1
				if best > bad[who][1]: bad[who][1] = best; bad[who][2] = [g.pos, g.off, g.fam != null, g.way.slice(0, 3)]
	print("am Ufer gezählt ", n)
	for b in bad: print("  daneben ", b, " ", bad[b])

func baukasten2() -> void:
	# free: Höhenstange, geschlossene Runde, Urteil und Gesichter
	Game.mode = "free"; main.hud.town
	var t = main.tools; t.set_tool(BuildTools.PLACE, "coaster"); t.cell = Vector2i(20, 24); t._move_ghost(); t.confirm(); await get_tree().process_frame
	print("Werkzeug ", t.tool, " ", t.coaster != null)
	for lv in [0, 3]:
		t.pen.level = lv; main.hud.track.refresh(); await get_tree().create_timer(0.7).timeout; await shot("bk_h%d" % lv, 4)
	t.track_magic(); t.pen.mode = "draw"; main.hud.track.refresh(); await get_tree().create_timer(0.4).timeout; await shot("bk_zu", 5)
	print("zu ", t.pen.closed(), " Spaß ", int(t.coaster.track.fun), " ", TrackJudge.grade(t.coaster.track.fun), " Tipps ", TrackJudge.tips(t.coaster.track, 3))
	t.pen.reopen(); await get_tree().create_timer(0.3).timeout; print("wieder offen ", not t.pen.closed(), " Punkte ", t.coaster.points.size()); await shot("bk_auf", 5)
	t.track_magic(); t.finish_track(); await shot("bk_ende", 5); print("Vollbildknöpfe ", main.hud._fulls.size())

func klang() -> void:
	# demo: gibt es alle Töne, und wie abwechslungsreich klingt eine Minute an verschiedenen Stellen?
	var miss := []
	for id in RideSounds.RUN:
		if id != "carousel" and not ResourceLoader.exists("res://assets/audio/go_%s_0.ogg" % id): miss.push_back("go_" + id)
		for e in RideSounds.RUN[id]: if not Sfx.TAKES.has(e[0]): miss.push_back(e[0])
	for n in RideSounds.SHOP.values() + Sfx.LIVES.values().map(func(q): return q[0]): if not Sfx.TAKES.has(n): miss.push_back(n)
	for n in Sfx.TAKES: for k in Sfx.TAKES[n]: if not ResourceLoader.exists("res://assets/audio/%s_%d.ogg" % [n, k]): miss.push_back("%s_%d" % [n, k])
	print("fehlende Töne ", miss, " Töne ", Sfx.TAKES.size(), " Fassungen ", Sfx.TAKES.values().reduce(func(a, b): return a + b))
	Sfx.start(); Sfx.logging = true; var all := {}
	for b in main.park.buildings.filter(func(q): return q is Ride).slice(0, 14):
		Sfx.log_.clear(); main.rig.jump(b.position, 0.3, 0.7, 16.0); var t := 0.0
		while t < 60.0: sim(0.05); Sfx.listener = b.position; Sfx.reach = 16.0; Sfx._process(0.05); t += 0.05
		var c := {}
		for e in Sfx.log_: c[e[1]] = int(c.get(e[1], 0)) + 1; all[e[1]] = true
		print(b.id, ": ", Sfx.log_.size(), " Töne je Minute, ", c.size(), " verschiedene ", c)
	print("insgesamt verschieden ", all.size())
	var said := 0; var texts := []
	for m in Game.missions(): texts.push_back(m.tip)
	for x in texts: if Sfx.say(x) and not Sfx._words.is_empty() or Sfx._mouth.stream: said += 1
	print("Theo sagt ", said, " von ", texts.size())

func busweg() -> void:
	# free: wo wendet der Bus? Mehrere Straßenformen, Haltestelle oben und unten an der Straße
	var o: Outside = main.park.outside; main.hud.root.visible = false; var n := 0
	for form in [
			["..............................", "..............................", "..............................", "..............................", ".............XXX..............", ".............X.XXXXXXXXXXXXXXX", ".............XXX..............", "..............................", "..............................", ".............................."],
			["..............................", "..............................", "..............................", "..............................", "..............................", "..................XXXXXXXXXXXX", "..............................", "..............................", "..............................", ".............................."],
			["..............................", "..............................", "..................XXX.........", "..................X.X.........", "..................XXX.........", ".............XXXXXXXXXXXXXXXXX", "..............................", "..............................", "..............................", ".............................."],
			["..............................", "..............................", ".................XXXXXXXXX....", ".................X.......X....", ".................X.......X....", ".................XXXXXXXXXXXXX", "..............................", "..............................", "..............................", ".............................."],
			["..............................", "..............................", "......................X.......", "......................X.......", "......................X.......", "......................XXXXXXXX", "..............................", "..............................", "..............................", ".............................."]]:
		o.from_dict({"road": 2})
		for y in Outside.H: for x in Outside.W: o.ground[y * Outside.W + x] = Outside.STREET if form[y][x] == "X" else Outside.GRASS
		for s in o.sites.values().duplicate(): o.tear_down(s)
		o._net()
		for e in [[Vector2i(23, 3), 0], [Vector2i(22, 6), 2], [Vector2i(20, 2), 1]]:
			if not o.fits("bus", e[0], e[1]): continue
			var s: Outside.Site = o.build("bus", e[0], e[1], 1, true); o._net()
			if s.lone: print("Form ", n, " ", e, " ohne Straße"); o.tear_down(s); o._net(); continue
			var h: Array = o._halt(s)
			var hin: Array = o._loop(Outside.ENTRY, Vector2i.LEFT, h[0], h[2]); var weg: Array = o._loop(h[1], h[2], Outside.ENTRY, Vector2i.RIGHT); var turns := []
			for w in [[hin, Vector2i.LEFT, h[2]], [weg, h[2], Vector2i.RIGHT]]:
				var last: Vector2i = w[1]
				for i in w[0].size():
					var nx: Vector2i = w[0][i + 1] - w[0][i] if i + 1 < w[0].size() else w[2]
					if nx == -last: turns.push_back([w[0][i], "Sackgasse" if o._turn_cost(w[0][i]) < 9 else "MITTEN"])
					last = nx
			print("Form ", n, " Haltestelle ", e, " hin ", hin.size(), " weg ", weg.size(), " wendet ", turns)
			for p in o._bus_in(s) + o._bus_out(s):
				var m := MeshInstance3D.new(); m.mesh = SphereMesh.new(); m.position = p + Vector3.UP * 0.6; o.add_child(m); m.add_to_group("punkte"); m.scale = Vector3.ONE * 0.9
			main.rig.jump(Vector3(32, 0, 66), 0.0, 1.3, 58.0); await shot("bw_%d%d" % [n, e[1]], 4)
			for m in get_tree().get_nodes_in_group("punkte"): m.free()
			o.tear_down(s); o._net()
		n += 1
	# und einmal wirklich fahren lassen
	o.from_dict({"road": 2}); var s: Outside.Site = o.build("bus", Vector2i(23, 3), 0, 1, true); o._net(); var t := 0.0; var trips := 0; var had := false; var flip := 0; var spin := 0.0; var was := 0.0
	while t < 400.0:
		sim(0.05); t += 0.05
		var on := s.ride.has("node")
		if had and not on: trips += 1
		if on:
			var ry: float = s.ride.node.rotation.y
			if had and s.ride.node.position.x < 66.0 and absf(angle_difference(was, ry)) / 0.05 > spin: spin = absf(angle_difference(was, ry)) / 0.05; print("dreht bei ", Outside.field(s.ride.node.position), s.ride.stage)
			was = ry
		had = on
	print("Fahrten in 400 s ", trips, " schnellste Drehung ", snappedf(rad_to_deg(spin), 1), " Grad/s, gebracht ", o.brought)

func strassen() -> void:
	# free: viele Straßenformen malen und von oben ansehen
	var o: Outside = main.park.outside; main.hud.root.visible = false; o.from_dict({"road": 2})
	var n := 0
	for form in [
			["..............................", "........XXXXX...XXX...........", "...XXX..XXXXX...X.X..XXX......", "...X.X..XX.XX...XXX..X.X..X...", "...XXX..XXXXX....X...XXX..X...", "....X...XXXXX....X....X...X...", "....XXXXXXXXXXXXXXXXXXXXXXXXXX", "....X.....X...........X..XX...", "..XXXX....XXX...XX.X..X..XX...", ".............................."],
			["..............................", ".XXX...XXXX..XXX..............", ".X.X...X..X..X.XXXX...........", ".XXX...X..X..XXX..X..XXX......", "..X....XXXX...X...X..X.X......", "..XXXXXX..XXXXXXXXXXXXXXXXXXXX", ".XXX...XXX....X......XXX......", ".X.X...X.X..X.X.X.....X.......", ".XXX...XXX..XXXXX....XXX......", "..X......X...................."],
			["..............................", "................XXX...........", "................XXX...........", "................X.X...........", "................XXXXXXXXXXXXX.", "...............XXXX.XXXXXXXXXX", "................XXX...........", "................XXX...........", "..............................", ".............................."]]:
		for y in Outside.H: for x in Outside.W: o.ground[y * Outside.W + x] = Outside.STREET if form[y][x] == "X" else Outside.GRASS
		for s in o.sites.values().duplicate(): o.tear_down(s) if o.has_method("tear_down") else null
		o._net(); print("Kreisel ", o.rings); main.rig.jump(Vector3(0, 0, 66), 0.0, 1.45, 92.0); await shot("st_%d" % n, 6); main.rig.jump(Vector3(o.center(o.rings[0]).x + 4 if not o.rings.is_empty() else 0, 0, o.center(o.rings[0]).z), 0.0, 1.45, 30.0); await shot("sn_%d" % n, 6); n += 1

func rennbude() -> void:
	# Die neuen Buden im Park, Gäste spielen daran, Renntiere laufen
	main.hud.root.visible = false; var pk: Park = main.park; sim(60)
	print("Buden ", ["game_race", "game_claw", "game_whack", "game_rings"].map(func(k): return pk.count(k)))
	var most := 0; var n := 0
	for id in ["game_race", "game_claw", "game_whack", "game_rings"]:
		for b in pk.buildings:
			if b.id == id:
				for i in 400:
					sim(0.25); if id == "game_race": most = maxi(most, 5 - b.stands.count(null))
					if b.stands.count(null) <= (1 if id == "game_race" else 1): break
				sim(1.5)
				var f: Vector3 = b.global_transform.basis.z.rotated(Vector3.UP, 0.35); main.rig.set_process(false)
				main.rig.cam.global_transform = Transform3D(Basis.IDENTITY, b.position + f * (12.0 if id == "game_race" else 9.0) + Vector3.UP * 5.0).looking_at(b.position + Vector3.UP * 2.2, Vector3.UP); await shot("rb_" + id, 6); break
	print("gleichzeitig am Rennen: ", most, " gespielt ", pk.buildings.filter(func(b): return b.id.begins_with("game_")).map(func(b): return [b.id, b.visits]))

func album() -> void:
	Game.fair = {}; for i in 120: Pals.open([0, 1, 1, 2][i % 4], Pals.SETS[i % 8][0])
	Pals.data().t = 420; Pals.data().fav = 5
	var p: PlayerGuest = await _spieler(); p.pos = Vector3(0, 0, 30); await shot("al_0", 40)
	main.hud.open_book("pals"); await shot("al_1", 30); main.hud.open_book("wall"); await shot("al_2", 6)

func verkehr() -> void:
	# Fahren die Autos sauber? Stau, Durchfahren, Abstand; kommen alle Leute an und wieder heim?
	var o: Outside = main.park.outside
	print("alt geladen: ", o.sites.values().map(func(q): return [q.kind, q.cell, q.rot, q.lone, q.level]))
	var hit := 0; var stuck := {}; var seen := {}; var on_grass := 0; var n := 0; var home := 0
	for i in 6000:
		sim(0.05)
		for c in o.cars:
			seen[c.id] = 1
			if c.node == null: continue
			n += 1
			if c.get("wait", 0.0) > 5.9: stuck[c.id] = 1
			var f := Outside.field(c.node.position)
			if c.node.position.x < 60 and o.at(f) != Outside.STREET and o.site_at(f) != c.site: on_grass += 1
			for d in o.cars:
				if d != c and d.node and d.id > c.id and d.node.position.distance_to(c.node.position) < 1.0: hit += 1
	print("Autos ", seen.size(), " fahrend gezählt ", n, " Überschneidungen ", hit, " steckengeblieben ", stuck.size(), " auf der Wiese ", on_grass, " gebracht ", o.brought, " Gäste ", main.park.crowd.list.size())
	var far = main.park.crowd.list.filter(func(g): return g.pos.z > 46.0).size()
	print("draußen unterwegs ", far, " Zustände ", main.park.crowd.list.filter(func(g): return g.pos.z > 46.0).map(func(g): return g.state))

func buden18() -> void:
	# Kaputte Bude ohne Verkäufer, Müll ins Maul, zwei Klotüren
	var p: PlayerGuest = await _spieler(); var pk: Park = main.park
	var s: Shop = pk.buildings.filter(func(b): return b.id == "ice")[0]
	var cam := func(b: Node3D, d: float, h: float, a := 0.35) -> void:
		var f := b.global_transform.basis.z.rotated(Vector3.UP, a)
		main.rig.set_process(false); main.rig.cam.global_transform = Transform3D(Basis.IDENTITY, b.position + f * d + Vector3.UP * h).looking_at(b.position + Vector3.UP * h * 0.55, Vector3.UP)
	main.hud.root.visible = false; pk.crowd.player = null
	cam.call(s, 5.5, 2.4); s.repair(); await shot("bu_0", 8); s.break_down(); for i in 40: await get_tree().process_frame
	await shot("bu_1", 4); print("Verkäufer bei Panne sichtbar: ", s._seller.visible); s.repair(); for i in 4: await get_tree().process_frame
	print("nach Reparatur: ", s._seller.visible)
	var b: Building = pk.bins.keys()[0]; cam.call(b, 3.0, 1.2, 0.9)
	p.pos = b.position + Vector3(1.0, 0, 0.6); p.held = "trash"; pk.crowd.player = p; p.state = Guest.FREE; p.cell = Park.cell_of(p.pos); Game.speed = 0.5
	p._feed_bin(b); for i in 3: await shot("bu_m%d" % i, 1)
	Game.speed = 1.0
	for i in 80: await get_tree().process_frame
	await shot("bu_m3", 2); print("Größe danach ", b.scale)
	var k: Shop = pk.buildings.filter(func(x): return x.id == "toilet")[0]; cam.call(k, 5.0, 1.9, 0.15); await shot("bu_klo", 5)
	print("Aktionen ", p.actions().size())

func klotuer() -> void:
	# Jeder geht durch die richtige Tür, und niemand blockiert die andere
	sim(10); var n := [0, 0]; var bad := 0; var was := {}; var wait := 0; var most := 0
	for i in 9000:
		sim(0.05)
		for b in main.park.buildings:
			if b.id == "toilet":
				most = maxi(most, b.line.size())
				for c in 2:
					var g = b.cabins[c]
					if g and was.get([b, c]) != g: n[c] += 1; bad += int(g.girl() != (c == 0))
					was[[b, c]] = g
				if b.line.size() > 0 and b.line.all(func(g): return b.cabins[g.cabin()] == null) and b.line[0].pos.distance_to(b.line_pos(0)) < 0.3: wait += 1
	print("Klo Mädchen ", n[0], " Jungen ", n[1], " falsche Tür ", bad, " längste Schlange ", most, " unnötig gewartet ", wait)

func hinweis() -> void:
	var p: PlayerGuest = await _spieler(); var r: Ride = main.park.buildings.filter(func(b): return b.id == "ferris")[0]
	p.pos = Park.pos_of(r.gate()) + Vector3(0.8, 0, 2.5); p.cell = Park.cell_of(p.pos); main.rig.walk_yaw = atan2(p.pos.x - r.position.x, p.pos.z - r.position.z); main.rig.walk_pitch = 0.05
	for i in 6: await get_tree().process_frame
	Fx.hint(main.park, p.pos + Vector3.UP * 1.55, "+3", "spark"); Fx.hint(main.park, Park.pos_of(r.gate()) + Vector3.UP * 2.3, "Los geht’s!", "ride"); await get_tree().process_frame; Game.speed = 0.0; await shot("hi_0", 1); Game.speed = 1.0; return
	main.hud.root.visible = false; main.rig.set_process(false)
	for l in [1, 3]:
		r.level = l; r._upgrade_parts()
		for k in 2:
			r._angle = k * PI / 10.0 + 0.05; r._place(); r.set_process(false)
			main.rig.cam.global_transform = Transform3D(Basis.IDENTITY, r.position + r.global_basis * Vector3(1.5, 2.2, 9.0)).looking_at(r.position + Vector3(0, 1.4, 0), Vector3.UP); Game.speed = 0.0
			await shot("fe_%d%d" % [l, k], 2)

func esctaste() -> void:
	var h: Hud = main.hud
	var esc := func() -> void:
		for d in [true, false]:
			var e := InputEventKey.new(); e.keycode = KEY_ESCAPE; e.physical_keycode = KEY_ESCAPE; e.pressed = d; Input.parse_input_event(e)
		for i in 4: await get_tree().process_frame
	var open := func() -> bool: return h.saves._page != null and is_instance_valid(h.saves._page)
	h._say_t = 0.01; await esc.call(); print("Parkchef: Menü ", open.call()); await shot("es_0", 3); await esc.call(); print("  wieder zu ", not open.call())
	h.open_settings(); await esc.call(); print("  Einstellungen zu ", h._settings == null, " Menü ", open.call())
	h.open_tray("ride"); await esc.call(); print("  Bauleiste zu ", not h._tray.visible, " Menü ", open.call())
	h.show_building(main.park.buildings[0]); await esc.call(); print("  Infotafel zu ", h._info == null)
	main.tools.set_tool(BuildTools.PLACE); await esc.call(); print("  Werkzeug weg ", main.tools.tool == BuildTools.NONE, " Menü ", open.call())
	var p: PlayerGuest = await _spieler(); await esc.call(); print("Besucher: Menü ", open.call(), " noch Besucher ", main.rig.mode == CamRig.WALK); await shot("es_1", 3); await esc.call(); print("  wieder zu ", not open.call())
	h.open_book("look"); await esc.call(); print("  Heft zu ", h._book == null, " noch Besucher ", main.rig.mode == CamRig.WALK)
	h.open_pause(); h.saves.close(); h.leave_special(); print("  zurück ", main.rig.mode == CamRig.ORBIT)

func fest() -> void:
	# Reiter und Fenster bleiben an ihrem Platz
	var p: PlayerGuest = await _spieler(); var h: Hud = main.hud
	var pos := {}
	for t in ["hero", "bag", "room", "stamps", "photos", "look"]:
		h.open_book(t); for i in 6: await get_tree().process_frame
		var pn: Control = h._book.get_child(0); var tr: Control = pn.get_child(0).get_child(0)
		pos[t] = [pn.get_global_rect(), tr.get_child(0).global_position, tr.get_child(6).global_position]
		await shot("ft_" + t, 2)
	print("HEFT ", pos.values().all(func(e): return e == pos.hero), " ", pos)
	h._book.queue_free(); h._book = null; h.leave_special(); for i in 4: await get_tree().process_frame
	pos = {}
	for t in ParkBook.TABS if "TABS" in ParkBook else ["today", "money", "desk", "goals", "album"]:
		h.open_park_book(t if t is String else t[0]); for i in 6: await get_tree().process_frame
		pos[str(t)] = (h._ledger.get_child(0) as Control).get_global_rect(); await shot("pb_" + (t if t is String else t[0]), 2)
	print("BUCH ", pos)

func festplatz() -> void:
	# Feste Plätze: Infotafel, Bauleiste und Aktionen vergleichen
	var h: Hud = main.hud; h._say_t = 0.01; var pk: Park = main.park; var rs := {}
	var find := func(id: String) -> Building: return pk.buildings.filter(func(b): return b.id == id)[0]
	var i := 0
	for id in ["whale", "coaster", "ice", "toilet", "firstaid"]:
		var b: Building = find.call(id)
		if id == "ice": b.break_down()
		h.show_building(b); for k in 5: await get_tree().process_frame
		var v: Control = h._info.get_child(0); rs[id] = v.get_children().map(func(c): return snappedf(c.global_position.y, 1.0)); rs[id].push_back(h._info.size)
		await shot("pl_%d" % i, 2); i += 1
	for k in rs: print("TAFEL ", k, " ", rs[k])
	find.call("whale").start_works(); h.show_building(find.call("whale")); for k in 5: await get_tree().process_frame
	print("TAFEL Umbau ", h._info.get_child(0).get_children().map(func(c): return snappedf(c.global_position.y, 1.0))); await shot("pl_bau", 2)
	h.show_building(null); i = 0
	for c in ["ride", "shop", "game", "hotel", "deco", "out"]:
		h.open_tray(c); for k in 4: await get_tree().process_frame
		print("LEISTE ", c, " ", h._tray.get_global_rect(), " ", h._tabs.values().map(func(t): return snappedf(t.global_position.x, 1.0)), " zu ", h._tray_close.global_position); await shot("tr_%d" % i, 2); i += 1
	h.close_tray()
	var p: PlayerGuest = await _spieler(); i = 0
	for id in ["ice", "toilet", "bench", "game_cans"]:
		var b: Building = find.call(id)
		if b is Shop: b.repair()
		p.state = Guest.FREE; p.pos = (Park.pos_of(b.gate()) if b is Shop else b.position + Vector3(0, 0, 1)); p.cell = Park.cell_of(p.pos); p.held = "burger" if i % 2 else ""; p.bites = 3; p.size = 3
		h._refresh_guest(); for k in 4: await get_tree().process_frame
		print("AKTION ", id, " ", h._acts.map(func(a): return a.get("text", "-")), " ", h._guest_ui.acts.get_children().map(func(c): return snappedf(c.global_position.y, 1.0))); await shot("ak_%d" % i, 2); i += 1

func wolken() -> void:
	# Ein paar Blicke auf eine Insel: wolken cloud
	var a := OS.get_cmdline_user_args(); var isle: String = a[2] if a.size() > 2 else "cloud"; Saves.use(3)
	Game.mode = "story"; Game.mission = 30; Game.stars = 60; Game.money = 400000
	print("Reise ", Game.travel(isle)); await _reload(); main.hud.saves.close()
	road(19, 8, 20, 30); road(6, 18, 34, 19)
	for e in [["carousel", 8, 13], ["whale", 23, 13], ["ice", 17, 17], ["comet", 9, 21], ["ferris", 24, 21]]:
		if main.park.can_place(e[0], Vector2i(e[1], e[2]), 0) == "": main.park.place(e[0], Vector2i(e[1], e[2]), 0, true)
		else: print(e[0], ": ", main.park.can_place(e[0], Vector2i(e[1], e[2]), 0))
	sim(30); main.meadow.all_now() if main.meadow else null; main.hud.root.visible = false; main.rig.set_process(false)
	var c: Camera3D = main.rig.cam; var i := 0
	for e in [[Vector3(0, 0, 0), 62.0, 0.9], [Vector3(-6, 0, -4), 26.0, 0.75], [Vector3(4, 0, 6), 14.0, 0.45], [Vector3(-10, 0, -10), 40.0, 1.35]]:
		var d: float = e[1]; c.global_transform = Transform3D(Basis.IDENTITY, e[0] + Vector3(0, sin(e[2]) * d, cos(e[2]) * d)).looking_at(e[0], Vector3.UP); await shot("wo_%d" % i, 4); i += 1
	Saves.erase(3)

func trocken() -> void:
	# free: welche Felder sind auf welcher Insel bebaubar, und sagt das Spiel, warum nicht?
	var o: Outside = main.park.outside; main.hud.root.visible = false
	Game.toast.connect(func(t, _k): print("Hinweis: ", t))
	for land in 4:
		Park.set_land(land); main.park.world.set_land(land); o.from_dict({"road": 1})
		for y in [8, 9]:
			var l := ""
			for x in Outside.W: l += "%5.1f" % Outside.dry(Vector2i(x, y))
			print("L", land, " Z", y, l)
		main.tools.set_tool(BuildTools.LANE, "walk")
		main.tools.fore.draw(Vector2i(24, 9), Vector2i(29, 9)); print("Kosten ", main.tools.fore.cost, " ", main.tools.fore.line.map(func(q): return o.can_paint(q, 1)))
		main.rig.jump(Vector3(48, 0, 76), 0.0, 0.95, 42.0); await shot("tr_%d" % land, 6)
		if land == 3: o.paint(Vector2i(0, 9), 1); o.paint(Vector2i(1, 9), 1); o.paint(Vector2i(13, 9), 1); o.paint(Vector2i(12, 9), 1)
		main.tools.fore.apply(); await shot("tw_%d" % land, 4)
		for q in [Vector2i(29, 9), Vector2i(14, 0), Vector2i(29, 5), Vector2i(31, 4)]:
			main.tools.fore.draw(q, q); main.tools.fore.apply()
		main.tools.set_tool(BuildTools.NONE)
	o._net(); main.rig.jump(Vector3(-30, 0, 80), 0.0, 1.2, 60.0); await shot("tr_w", 6); main.rig.jump(Vector3(50, 0, 80), 0.0, 1.2, 40.0); await shot("tr_e", 6)
func andrang() -> void:
	# Rechenzeit je Schritt bei vielen Gästen
	await get_tree().process_frame
	var c: Crowd = main.park.crowd
	sim(60)
	for n: int in [100, 200, 300, 400, 500]:
		while c.list.size() > n: c.list.pop_back()
		c.prefill(n - c.list.size())
		sim(1)
		var a := Time.get_ticks_usec()
		for i in 60: c.tick(0.05)
		var b := Time.get_ticks_usec()
		for i in 60: c.draw()
		print("Gäste %d (ist %d) tick %.2f ms draw %.2f ms, gewünscht %d" % [n, c.list.size(), (b - a) / 60000.0, (Time.get_ticks_usec() - b) / 60000.0, c.wanted()])

func ruf() -> void:
	# Bewertungen, Werbung und Andrang nach zwei Parktagen; am Ende Bilder
	await get_tree().process_frame
	var p: Park = main.park; var tab := func(n: String) -> void:
		var o: Dictionary = p.crowd.pulls()
		print("%s: Tag %d Gäste %d will %d Platz %d Laune %d Ruf %.2f (%d) Werbung %.2f Geld %d" % [n, p.director.day_no, Game.guests, o.want, o.cap, Game.happiness, p.buzz.rating, p.buzz.votes, o.ads, Game.money])
	Game.money = 400000
	sim(float(OS.get_environment("VOR")) if OS.get_environment("VOR") != "" else 180.0); tab.call("a"); sim(180); tab.call("b")
	print("Lob ", p.buzz.top(true), " Ärger ", p.buzz.top(false), " ", p.buzz.bad)
	for e: Dictionary in p.buzz.posts.slice(0, 14): print("P ", e.stars, " ", e.who, ": ", e.text)
	for k: String in Buzz.ADS: print("Preis ", k, " ", p.buzz.price(k), " Wirkung ", p.buzz.gain(k))
	print("Warnung: ", p.buzz.warning())
	print("gebucht ", p.buzz.book("radio"), " noch mal ", p.buzz.book("radio"))
	sim(120); tab.call("c Radio"); sim(240); tab.call("d"); print("danach ", p.buzz.gain("radio"))
	var d := p.director.to_dict(); p.buzz = Buzz.new(p); p.buzz.from_dict(JSON.parse_string(JSON.stringify(d.buzz))); tab.call("geladen")
	for e: String in ["say", "ads", "come"]:
		if main.hud._pages == null: main.hud._pages = ParkBook.new(main.hud)
		main.hud._pages.part = e; main.hud.open_park_book("buzz"); await shot("ruf_" + e, 14)

func neubahn() -> void:
	# free neubahn <id…>: jede Bahn von außen (U: Anteile der Fahrt, L: Stufen) und aus der Mitfahrt. Beispiel: LAND=desert
	main.hud.root.visible = false; main.hud._enter_walk(); await get_tree().process_frame
	var pk: Park = main.park
	var us := Array((OS.get_environment("U") if OS.get_environment("U") != "" else "0.0,0.3,0.55").split(",")).map(func(x): return float(x))
	var ls := Array((OS.get_environment("L") if OS.get_environment("L") != "" else "1,3").split(",")).map(func(x): return int(x))
	for id in OS.get_cmdline_user_args().slice(2):
		for l in ls:
			for b in pk.buildings.duplicate(): pk.remove(b, false)
			pk.crowd.only([] as Array[Guest])
			road(8, 22, 31, 23)
			var d := Catalog.item(id)
			var r: Ride = pk.place(id, Vector2i(20 - d.w / 2, 22 - d.d), 0, true)
			for i in range(2, l + 1): r.set_level(i)
			for i in r.riders.size():
				var g: Guest = pk.crowd.spawn(); r.riders[i] = g; g.board(r, i)
			RenderingServer.render_loop_enabled = false
			r._start(); r.state = Ride.RUN; r.run_t = 0.0
			var n := 0
			for u: float in us:
				while r.run_t < u * r.duration:
					r.run_t += H; Game.gtime += H; r._run(H)
				for i in 30: pk.crowd.tick(0.05)
				RenderingServer.render_loop_enabled = true
				var c := r.position + Vector3(0, d.h * 0.42, 0)
				main.rig.cam.fov = 40; main.rig.set_process(false)
				main.rig.cam.global_position = c + Vector3(6.5 + d.w * 0.35, d.h * 0.55 + 2.0, 12.0 + d.w * 0.9); main.rig.cam.look_at(c)
				pk.crowd.draw(); await shot("nb_%s_%d_%d" % [id, l, n], 3)
				var st: Transform3D = r.seat_transform(mini(1, r.seats.size() - 1))
				main.rig.cam.fov = 70
				main.rig.cam.global_transform = Transform3D(st.basis.rotated(st.basis.x, r.cam_tilt), st * r.cam_off).looking_at(st * r.cam_off + (st.basis.rotated(st.basis.x, -r.cam_tilt) * Vector3(0, 0, 1)) * 5.0)
				await shot("nb_%s_%d_%d_i" % [id, l, n], 2)
				RenderingServer.render_loop_enabled = false
				n += 1
	RenderingServer.render_loop_enabled = true

func landschau() -> void:
	# look landschau <land> <größe>: fertiger Park im Kleid des Landes, dazu Nahaufnahmen
	for c in main.hud.get_children(): if c is CanvasItem: c.visible = false
	main.rig.set_process(false); main.set_process(false)
	var pk: Park = main.park; sim(40)
	if OS.get_environment("TAG") != "": Game.day = float(OS.get_environment("TAG")); main.world._update_day()
	if main.world.wilds: main.world.wilds.all_now()
	print("Bahnen ", pk.buildings.filter(func(b): return b is Ride).map(func(b): return b.id))
	var see := func(n: String, p: Vector3, off: Vector3, fov := 40.0) -> void:
		main.rig.cam.fov = fov; main.rig.cam.global_position = p + off; main.rig.cam.look_at(p); pk.crowd.draw(); await shot(n, 4)
	await see.call("bl_weit", Vector3(0, 0, 4), Vector3(14, 34, 44))
	print("Dreiecke im Bild ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " Aufrufe ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	await see.call("bl_tor", Vector3(0, 3.2, 40), Vector3(5, 2.5, 17))
	var n := 0
	for id in (OS.get_environment("NUR").split(",") if OS.get_environment("NUR") != "" else ["drink", "burger", "toilet", "ferris", "carousel", "cups", "bumper", "slide"]):
		if OS.get_environment("DAZU") != "": pk.place(id, Vector2i(24 if n % 2 else 14, 4 + 6 * (n / 2)), 0, true)
		var l := pk.buildings.filter(func(b): return b.id == id)
		if l.is_empty(): print("fehlt ", id); continue
		var b: Building = l[0]; var h := float(b.def.get("h", 2.4)); var w := float(b.def.w)
		await see.call("bl_%d" % n, b.position + Vector3(0, h * 0.42, 0), b.basis * Vector3(w * 0.5 + 1.0, h * 0.35 + 1.0, w * 1.4 + h * 0.7 + 2.0)); n += 1

func landregeln() -> void:
	# story landregeln: was darf wo stehen, Freischaltung, alte Parks, Bilder vom Baumenü in der Wüste
	Saves.use(3); Game.mode = "story"; Game.mission = 30; Game.stars = 40; Game.money = 900000
	print("daheim verboten ", Catalog.ids("ride").filter(func(k): return Isles.forbids(k) != ""))
	Game.travel("desert"); await _reload(); main.hud.saves.close()
	print("Wüste erlaubt ", Catalog.ids("ride").filter(func(k): return Isles.forbids(k) == ""), " | ", Isles.forbids("frog"), " | ", Isles.forbids("comet"))
	for m in 6:
		Game.mission = m; print(" Ziel ", m, " frei ", ["caravan", "scarab", "genie", "carpet", "pyramid"].filter(func(k): return Game.is_unlocked(k)))
	var pk: Park = main.park
	var f := pk.place("frog", Vector2i(8, 20), 0, true)
	print("Frosch versetzen vorher '", pk.can_place("frog", Vector2i(8, 20), 0), "'"); pk.lifted = f; print("  beim Versetzen '", pk.can_place("frog", Vector2i(8, 20), 0), "'"); pk.lifted = null
	Game.mission = 5; await shot("lr_0", 3)
	for c in ["ride", "shop", "deco", "game"]: main.hud.open_tray(c); await shot("lr_" + c, 6)
	main.hud.close_tray()
	var c: Building = pk.place("cocoa", Vector2i(18, 22), 0, true); main.hud.show_building(c); await shot("lr_info", 6)
	print("Karte ", Catalog.menu("cocoa"))
	Saves.erase(3)

func puppen() -> void:
	# free puppen: neue Figuren im Park, aus der Nähe, an der Bude, im Sitzen, von oben
	seed(4); Look.mode = "test"; Look.level = 3; main.hud.apply_quality()
	main.park.season.fix = "summer"; main.park.season.update(true)
	sim(60); Game.day = 0.36; main.world._update_day(); main.hud.root.visible = false
	if main.meadow: main.meadow.all_now()
	var pk: Park = main.park; main.set_process(false); main.rig.set_process(false); main.rig.cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	var l: Array = pk.crowd.list.filter(func(g): return g.state == Guest.WALK or g.state == Guest.ARRIVE)
	var c := Vector3(-10.6, 0, 20.6)
	for i in 9:
		var g: Guest = l[i]; g.pos = c + Vector3(i * 0.80, 0, 0.3 * (i % 2)); g.yaw = 0.15; g.pose = [0, 1, 9, 6, 4, 0, 0, 27, 0][i]; g.held = "ice" if i in [3, 7] else ""; g.size = 3
		g.hidden = false; g.happy = 85; g.hair_type = i % 7; g.hat = [-1, -1, -1, -1, -1, -1, -1, 5, 13][i]; g.scale = 1.12 if i in [1, 5, 6] else 0.86; g.hair = Guest.HAIRS[i % 7] if i not in [5, 6] else Guest.GREY[i % 3]; g.fam = null
	var see := func(n: String, p: Vector3, off: Vector3, fov := 35.0) -> void:
		main.rig.cam.fov = fov; main.rig.cam.global_position = p + off; main.rig.cam.look_at(p); pk.crowd.draw(); await shot(n, 4)
	await see.call("pu_a", c + Vector3(3.2, 0.62, 0), Vector3(0.0, 0.35, 6.4), 32.0)
	await see.call("pu_b", c + Vector3(1.4, 0.75, 0), Vector3(0.3, 0.2, 2.6), 36.0)
	await see.call("pu_c", c + Vector3(4.8, 0.75, 0), Vector3(-0.3, 0.2, 2.6), 36.0)
	var n := 0
	for id in ["ice", "burger", "cups", "coaster", "carousel"]:
		var bs := pk.buildings.filter(func(b): return b.id == id); if bs.is_empty(): print("fehlt ", id); continue
		var b: Building = bs[0]
		if b is Ride:
			var s: Array = pk.crowd.list.filter(func(g): return g.state == Guest.RIDE and g.ride == b)
			print(id, " Gäste ", s.size()); if s.is_empty(): continue
			var x: Transform3D = b.seat_transform(s[0].seat); await see.call("pu_%d" % n, x.origin + Vector3.UP * 0.55, x.basis.z.normalized() * 2.6 + x.basis.x.normalized() * 1.3 + Vector3.UP * 0.6, 42.0)
		else: await see.call("pu_%d" % n, b.position + Vector3.UP * 1.25, b.basis * Vector3(0.5, 0.25, 3.0), 36.0)
		n += 1
	await see.call("pu_oben", Vector3(0, 0, 24), Vector3(0, 17, 20), 40.0)
	await see.call("pu_desk", Vector3(1.5, 0.8, 41), Vector3(4, 1.4, 6), 36.0)

func nahbau() -> void:
	# free nahbau <id…>: leere Insel, jede Sache einzeln von vorn und schräg oben (L Stufe), Bilder nb2_<id>_<0|1>
	main.hud.root.visible = false; var pk: Park = main.park; main.rig.set_process(false); main.rig.cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	for id in OS.get_cmdline_user_args().slice(2):
		for b in pk.buildings.duplicate(): pk.remove(b, false)
		pk.crowd.drop_all()
		var d := Catalog.item(id); var b: Building = pk.place(id, Vector2i(20 - d.w / 2, 20 - d.d), 0, true)
		for i in range(2, 1 + (int(OS.get_environment("L")) if OS.get_environment("L") != "" else 1)): b.set_level(i)
		if b is Ride:
			for i in b.riders.size(): var g: Guest = pk.crowd.spawn(); b.riders[i] = g; g.board(b, i)
			b._start(); b.state = Ride.RUN; b.run_t = 0.0
			var u := float(OS.get_environment("U")) if OS.get_environment("U") != "" else 0.4
			while b.run_t < b.duration * u: b.run_t += H; Game.gtime += H; b._run(H)
			for i in 30: pk.crowd.tick(0.05)
		var c := b.position + Vector3(0, d.h * 0.40, 0); var s := maxf(d.w, d.h * 0.6)
		main.rig.cam.fov = 38
		for k in 2:
			if OS.has_environment("AUGE"):      # so wie man selbst davorsteht: vorn und hinten, Augenhöhe, Blick hinauf
				main.rig.cam.fov = 70; main.rig.cam.global_position = b.position + [Vector3(s * 0.30, 1.25, s * 0.62 + 1.6), Vector3(-s * 0.45, 1.25, -s * 0.70 - 1.4)][k]; main.rig.cam.look_at(b.position + Vector3(0, d.h * 0.42, 0)); pk.crowd.draw(); await shot("au_%s%s_%d" % [OS.get_environment("TAG"), id, k], 3); continue
			main.rig.cam.global_position = c + [Vector3(s * 0.35, d.h * 0.12 + 0.5, s * 1.75 + 3.0), Vector3(-s * 0.7, s * 1.3 + 1.0, s * 1.2 + 2.0)][k]; main.rig.cam.look_at(c); pk.crowd.draw(); await shot("nb2_%s_%d" % [id, k], 3)

func gelaende() -> void:
	# free gelaende: LAND, das leere Land ohne Park. Bilder gl_<land>_0 weit, 1 Startblick, 2 am Tor, 3 im Gelände, 4 Rand, 5 Spieleraugen
	for c in main.hud.get_children(): if c is CanvasItem: c.visible = false
	main.rig.set_process(false); main.set_process(false); var pk: Park = main.park; var n := OS.get_environment("LAND")
	if OS.get_environment("VOLL") == "":
		for b in pk.buildings.duplicate(): pk.remove(b, false)
	if main.meadow: main.meadow.all_now()
	if main.world.wilds: main.world.wilds.refresh(); main.world.wilds.all_now()
	Game.day = float(OS.get_environment("TAG")) if OS.get_environment("TAG") != "" else 0.3; main.world._update_day()
	var cam: Camera3D = main.rig.cam; cam.projection = Camera3D.PROJECTION_PERSPECTIVE; var i := 0; var want := OS.get_environment("NUR")
	for e in [[Vector3(24, 58, 92), Vector3(0, 0, -6), 45], [Vector3(-10, 24, 44), Vector3(0, 0, 2), 42], [Vector3(6, 4.5, 60), Vector3(0, 4, 20), 50], [Vector3(-8, 3.2, 18), Vector3(4, 2.2, -20), 60], [Vector3(18, 7, -14), Vector3(52, 4, -44), 55], [Vector3(-20, 1.6, 6), Vector3(-44, 4.0, -16), 65]]:
		if want == "" or str(i) in want:
			cam.global_position = e[0]; cam.look_at(e[1]); cam.fov = e[2]; RenderingServer.global_shader_parameter_set("focus", e[1] if i < 2 else e[0] - cam.global_basis.z * 0.3); pk.crowd.draw(); await shot("gl_%s_%d" % [n, i], 5)
			if i in [0, 3]: print(n, " Bild ", i, " Dreiecke ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " Aufrufe ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		i += 1

func wildzahl() -> void:
	var w: Wilds = main.world.wilds
	for b in main.park.buildings.duplicate(): main.park.remove(b, false)
	w.refresh(); w.all_now()
	for f in w._fields: print(f, " ", w._fields[f].nodes.keys().map(func(n): return "%s %d" % [n, w._fields[f].nodes[n].multimesh.instance_count]))
	for y in range(36, 66): print(y, " ", "".join(range(-16, 56).map(func(x): return str(w._kind(Vector2i(x, y))))))

func wildtest() -> void:
	if OS.has_environment("KURZ"): main.world.wilds.all_now()
	# look wildtest <land> <größe>: Rechenzeit, Ducken beim Bauen, Blick beim Spazieren, Nacht
	var w: Wilds = main.world.wilds; var pk: Park = main.park
	for c in main.hud.get_children(): if c is CanvasItem: c.visible = false
	w.refresh(); var n := w._todo.size(); var t0 := Time.get_ticks_usec(); w.all_now(); print("nochmal ohne Änderung ", n, " Felder ", (Time.get_ticks_usec() - t0) / 1000.0, " ms")
	for f in w._fields: w._fields[f].sig = PackedByteArray()
	w.refresh(); t0 = Time.get_ticks_usec(); w.all_now(); print("alles neu ", (Time.get_ticks_usec() - t0) / 1000.0, " ms, Knoten ", w._fields.values().map(func(r): return r.nodes.size()).reduce(func(a, b): return a + b, 0))
	t0 = Time.get_ticks_usec(); w.settle(main.world.land); print("Umgebung ", (Time.get_ticks_usec() - t0) / 1000.0, " ms, Knoten ", w._out.size())
	var l := OS.get_cmdline_user_args()[2]
	if OS.has_environment("NUR"): return
	var idle := func(k: int) -> void:
		RenderingServer.render_loop_enabled = false
		for i in k: await get_tree().process_frame
		RenderingServer.render_loop_enabled = true
	main.rig.jump(Vector3(0, 0, 14), 0.35, 0.72, 36.0); sim(20)
	w.duck(true); await idle.call(40); await shot("wt_%s_0" % l, 4)
	w.duck(false); await idle.call(40)
	main.rig.focus = Vector3(-6, 0, 10); main.rig.start_walk()
	await idle.call(60); main.rig.walk_yaw = 1.2; await idle.call(40); await shot("wt_%s_1" % l, 4)
	main.rig.walk_yaw = 3.4; main.rig.walk_pitch = -0.1; await idle.call(40); await shot("wt_%s_2" % l, 4)
	Game.day = 0.76; await idle.call(40); await shot("wt_%s_3" % l, 4)

func landkapitel() -> void:
	# story landkapitel <land>: nur das Kapitel eines Landes durchspielen
	var l := OS.get_cmdline_user_args()[2]; Saves.use(3); H = 0.1; await tale_skip(); Game.stars = 99; Game.money = 9000000
	print("Reise ", Game.travel(l)); await _reload(); main.hud.saves.close(); await get_tree().create_timer(1.0).timeout; Game.money = 50000
	await erzaehlt(); print("nach 1: ", Tale.at(l), " ", main.hud.tale.line_now()); Game.mission = 3; await erzaehlt()
	print("fertig ", Tale.at(l), " Kapitel ", range(Tale.CHAPTERS.size()).map(func(i): return Tale.state(i)), " Geld ", Game.money, " ", main.hud.tale.line_now())
	var t0 := str(Game.tale); Game.save_game(); await _reload(); print("nach Laden gleich ", t0 == str(Game.tale)); Saves.erase(3)


func bahnwald() -> void:
	# free bahnwald: LAND. Strecke mitten durch Bäume und Büsche ziehen, abbrechen, noch einmal, fertig. Bilder bw_0 vorher, 1 beim Ziehen, 2 fertig, 3 Nähe
	main.hud.root.visible = false; main.rig.set_process(false); var pk: Park = main.park; Game.money = 200000
	for b in pk.buildings.duplicate(): pk.remove(b, false)
	var co: Coaster = pk.place("coaster", Vector2i(18, 24), 0, true); var n := 0
	for i in 160:
		var c := Vector2i(6 + (i * 7) % 28, 6 + (i * 11) % 17)
		var id: String = ["tree", "pine", "hedge", "flowers", "lamp"][i % 5]
		if pk.can_place(id, c, 0) == "": pk.place(id, c, 0, true); n += 1
	var w: Wilds = main.world.wilds
	if w: w.refresh(); w.all_now()
	var zahl := func() -> int: return 0 if w == null else w._fields.values().reduce(func(s, f): return s + f.nodes.values().reduce(func(t, m): return t + m.multimesh.instance_count, 0), 0)
	var cam: Camera3D = main.rig.cam; cam.projection = Camera3D.PROJECTION_PERSPECTIVE; cam.fov = 45
	cam.global_position = Vector3(6, 34, 34); cam.look_at(Vector3(0, 0, -8)); pk._draw_deco(); await shot("bw_0", 4); print("Deko ", n, " Pflanzen ", zahl.call())
	for runde in 2:
		var m0 := Game.money; var vor := pk.buildings.size()
		main.tools.edit_track(co); co.points = [Vector3(14, 2, 2), Vector3(17, 2, -8), Vector3(9, 2, -17), Vector3(-4, 5, -19), Vector3(-14, 2, -13), Vector3(-15, 2, -3)].map(func(p): return {"p": p, "loop": false}) if runde == 0 else co.points; co.rebuild(); print("im Weg ", co.track.bad_count, " weicht ", co.track.soft.size())
		await ruhe(60)
		pk._draw_deco(); await shot("bw_1", 4); print("beim Ziehen Pflanzen ", zahl.call(), " unsichtbar ", pk._aside.size())
		if runde == 0:
			var p := co.points.duplicate(true); main.tools.cancel_track(); await ruhe(60)
			print("abgebrochen: Bauten gleich ", vor == pk.buildings.size(), " unsichtbar ", pk._aside.size(), " Pflanzen ", zahl.call()); co.points = p
		else:
			main.tools.finish_track(); await ruhe(90)
			print("fertig ", co.finished_track, " Bauten ", vor, " > ", pk.buildings.size(), " Geld ", m0, " > ", Game.money, " Pflanzen ", zahl.call())
	pk._draw_deco(); await shot("bw_2", 4)
	var t := co.track.at(co.track.length * 0.4); cam.global_position = t.origin + Vector3.UP * 1.2; cam.look_at(cam.global_position + t.basis.z); await shot("bw_3", 4)

func ruhe(n: int) -> void:
	RenderingServer.render_loop_enabled = false
	for i in n: await get_tree().process_frame
	RenderingServer.render_loop_enabled = true


func tipps() -> void:
	# demo tipps: Theo redet nacheinander, gleiche Meldung erst nach 5 Minuten, "Zeig mir, wo!" fliegt hin, Emojis bleiben 10 Sekunden
	var h: Hud = main.hud; if h._guide: h._guide.queue_free(); h._guide = null
	h._close_day(); h._say_t = 0.0; h._queue.clear(); var pk: Park = main.park; h._heard.clear(); Game._told.clear()
	var said := []; var last := ""
	var ride: Ride = pk.buildings.filter(func(b): return b is Ride)[3]; ride.break_down()
	var c := Vector2i(20, 20); for y in range(16, 30): for x in range(12, 28): if pk.is_path(Vector2i(x, y)): c = Vector2i(x, y)
	for i in 14: pk.add_litter(c, Park.pos_of(c) + Vector3(randf_range(-0.8, 0.8), 0.012, randf_range(-0.8, 0.8)), "cup")
	print("tell ", Game.tell("trash", "Iih, hier liegt viel Müll! Stell noch einen Putzi ein oder bau Müllmonster auf.", pk.crowd._dirtiest()), " noch mal ", Game.tell("trash", "Iih, hier liegt viel Müll!", null))
	Game.tell("broken", "Viele wollten mit einer Bahn fahren, die kaputt ist. Hämmere selbst mit, oder stell einen Schraubi mehr ein!", ride)
	Game.tell("tired", "Viele Beine sind müde! Stell Bänke an die Wege. Sie passen jetzt auch direkt auf den Weg.", Vector3(4, 0, 4))
	await shot("tp_0", 4); print("Müll bei ", pk.crowd._dirtiest(), " erwartet ", Park.pos_of(c))
	h.show_spot(h._spot); await ruhe(50); await shot("tp_1", 4)
	RenderingServer.render_loop_enabled = false
	var t := 0.0; Engine.time_scale = 1.0
	while t < 45.0:
		await get_tree().process_frame; t += get_process_delta_time()
		if h._bubble_text.text != last: last = h._bubble_text.text; said.push_back([snappedf(t, 0.1), last.left(40), h._spot_btn.visible, Sfx.talking()])
	RenderingServer.render_loop_enabled = true
	for s in said: print(s)
	h.show_spot(ride); await ruhe(50); await shot("tp_2", 4)
	var m := Mood.new(); m.show("smile"); var log_ := []
	for i in 200:
		if i == 5: m.show("trash")
		if i == 60: m.show("heart")
		m.tick(0.1); if log_.is_empty() or log_[-1][1] != (m.icon if m.t > 0 else ""): log_.push_back([i * 0.1, m.icon if m.t > 0 else ""])
	print("Emoji ", log_)

func ballon() -> void:
	# look ballon: stehend, gehend, sitzend, gerade angehalten; dazu Probe, was sofort in die Hand kommt
	var p: PlayerGuest = await _spieler()
	for id in ["plush", "duck", "hat3", "hat11", "balloon", "balloon", "umbrella"]:
		p.receive(id); print(id, " -> Hand ", p.held, " Hut ", p.hat, " Ballon ", p.balloon, " Rucksack ", Game.bag)
	p.held = ""; p.receive("fries3"); print("Hand ", p.held, " ", p.bites)
	main.rig.stop_special(); main.rig._blend = 1.0
	seed(5); Look.mode = "test"; Look.level = 3; main.hud.apply_quality(); main.park.season.fix = "summer"; main.park.season.update(true)
	sim(20); Game.day = 0.36; main.world._update_day(); main.hud.root.visible = false
	var l: Array = main.park.crowd.list.filter(func(g): return (g.state == Guest.WALK or g.state == Guest.ARRIVE) and not g is PlayerGuest)
	Game.speed = 0.0; main.set_process(false); main.park.crowd.set_process(false)
	for i in 5:
		var g: Guest = l[i]
		g.pos = Vector3(-11.0 + i * 1.15, 0, 20.6); g.yaw = [0.3, PI / 2, 0.2, PI / 2, -0.4][i]; g.pose = [0, 1, 3, 0, 1][i]; g.held = ""; g.balloon = true; g.hidden = false; g.happy = 85
		g.balloon_col = Guest.SHIRTS[[0, 1, 2, 3, 5][i]]; g.hat = -1; g.umbrella = false; g.scale = 0.9; g.fam = null; g.phase = 0.13 * i + 0.07
	main.rig.jump(Vector3(-8.7, 1.15, 20.6), 0.0, 0.14, 4.6)
	main.process_mode = Node.PROCESS_MODE_DISABLED; main.rig.process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 3: await get_tree().process_frame
	for k in 150:
		Game.gtime += 1.0 / 60.0
		l[1].pos.x += 1.6 / 60.0 * (0.0 if k < 90 else 1.0)
		l[3].pos.x += 1.6 / 60.0 * (1.0 if k > 60 and k < 128 else 0.0)
		l[4].pos += Vector3(-0.4, 0, 0.9) * 1.6 / 60.0 * (0.0 if k < 100 else 1.0)
		main.park.crowd.draw()
		if k == 149 or k == 128: RenderingServer.global_shader_parameter_set("gtime", Game.gtime); await shot("bal_%d" % k, 3)
	print("Hänger ", l[0].lag, l[1].lag, l[3].lag, l[4].lag)

func gesichter() -> void:
	# demo gesichter: alle Gemütszustände nebeneinander, nah, von schräg oben und beim Gehen; dazu Zählung im Park
	seed(5); main.park.season.fix = "summer"; main.park.season.update(true)
	sim(60); var n := {}
	for g: Guest in main.park.crowd.list: n[Guest.FACE_NAME[g.face]] = int(n.get(Guest.FACE_NAME[g.face], 0)) + 1
	print("im Park ", n); var un: int = main.park.crowd.list.filter(func(g): return g.mood.t > 0.0).size(); print("mit Emoji ", un, " von ", main.park.crowd.list.size())
	Game.day = 0.36; main.world._update_day(); main.hud.root.visible = false
	var l: Array = main.park.crowd.list.filter(func(g): return g.state == Guest.WALK or g.state == Guest.ARRIVE)
	Game.speed = 0.0; main.set_process(false); main.park.crowd.set_process(false)
	for g: Guest in main.park.crowd.list: g.mood.t = -1.0; if g.pos.distance_to(Vector3(-8.7, 0, 20.6)) < 8.0: g.hidden = true
	for i in 13:
		var g: Guest = l[i]
		g.pos = Vector3(-10.9 + (i % 7) * 0.72 + (0.36 if i > 6 else 0.0), 0, 20.9 if i > 6 else 19.6); g.yaw = 0.0; g.pose = 0; g.held = ""; g.balloon = false; g.hidden = false; g.face = i
		g.hat = -1; g.painted = false; g.umbrella = false; g.scale = 0.95; g.fam = null; g.phase = 0.13 + 0.05 * i; g.skin = [0.0, 0.5, 0.2, 0.9][i % 4]; g.hair_type = [0, 1, 2, 4, 5][i % 5]; g.hair = Guest.HAIRS[[1, 3, 0, 2, 5][i % 5]]
	main.process_mode = Node.PROCESS_MODE_DISABLED; main.rig.process_mode = Node.PROCESS_MODE_ALWAYS
	for e in [["ges_a", Vector3(-8.7, 1.0, 20.3), 0.0, 0.18, 4.4], ["ges_b", Vector3(-8.7, 0.6, 20.3), 0.0, 0.75, 9.0]]:
		main.rig.jump(e[1], e[2], e[3], e[4])
		for i in 3: await get_tree().process_frame
		Game.gtime += 0.21; main.park.crowd.draw(); RenderingServer.global_shader_parameter_set("gtime", Game.gtime)
		await shot(e[0], 3)
	for i in 13: l[i].pose = 1
	Game.gtime += 0.33; main.park.crowd.draw(); RenderingServer.global_shader_parameter_set("gtime", Game.gtime)
	await shot("ges_c", 3)

func wachstum() -> void:
	# free wachstum <größe 0-5> <ausbau 1-3> <anreise 0-3> [tage]: Wie voll wird so ein Park, was verdient er, wo klemmt es? DIFF=easy|normal|hard, TAG=Parktag
	var a2 := OS.get_cmdline_user_args(); var sz := int(a2[2]); var lv := int(a2[3]); var ow := int(a2[4]); var days := float(a2[5]) if a2.size() > 5 else 1.0
	var pk: Park = main.park; ParkMaker.clear(pk); var m := ParkMaker.new(pk); m.make({"isle": Game.isle, "size": sz, "seed": 1000}); Game.mode = "story"
	pk.desk.level = [1, 2, 3, 4, 5, 5][sz] if OS.get_environment("KASSE") == "" else int(OS.get_environment("KASSE")); pk.desk._apply()
	var worth := 0
	for b in pk.buildings.duplicate():
		if b is Ride: b.level = lv; b.price = int(round(Guest.fair_price(b)))
		worth += int(b.def.cost)
	var o: Outside = pk.outside
	if ow > 0:
		for q in o.sites.values().duplicate(): o.tear_down(q)
		o.from_dict({"road": ow}); o._net()
		for k: String in ["park", "bus", "harbor", "hangar", "station"].slice(0, 5 if ow == 3 else 3 if ow == 2 else 2):
			for y in Outside.H:
				for x in range(Outside.W - 1, -1, -1):
					if o.has_kind(k) if o.has_method("has_kind") else o.sites.values().any(func(q: Outside.Site) -> bool: return q.kind == k): break
					for r in 4:
						if o.fits(k, Vector2i(x, y), r): var q: Outside.Site = o.build(k, Vector2i(x, y), r, ow, true); o._net(); break
	for y in Outside.H: for x in Outside.W: if o.at(Vector2i(x, y)) == Outside.GRASS and o.site_at(Vector2i(x, y)) == null: o.ground[y * Outside.W + x] = Outside.PATH
	o._net(); print("WACHS ohne Weg: ", o.sites.values().filter(func(q: Outside.Site) -> bool: return q.cut).size())
	for t: String in ["cleaner", "mechanic", "guard", "mascot"]:
		var soll := ceili([m.numbers()[0] / 3.5, m.numbers()[0] / 4.0, m.numbers()[0] / 12.0, m.numbers()[0] / 12.0][["cleaner", "mechanic", "guard", "mascot"].find(t)]) if m.has_method("numbers") else ceili(pk.count_cat("ride") / {"cleaner": 3.0, "mechanic": 4.0, "guard": 12.0, "mascot": 12.0}[t])
		while pk.staff.list.filter(func(h: Staff.Helper) -> bool: return h.type == t).size() < soll: pk.staff.hire(t, true)
	pk.director.day_no = int(OS.get_environment("TAG")) if OS.get_environment("TAG") != "" else 3 + sz * 5
	pk.desk.use_tips(); Game.money = 10000000; Game.happiness = 65
	sim(1); var q0 := pk.crowd.pulls()
	if days <= 0.0: print("WACHS größe %d ausbau %d anreise %d: Bahnen %d (%d) Buden %d Deko %d Anreise %d Summe %d Tor %.2f -> will %d Platz %d, Bauwert %d, Eintritt %d" % [sz, lv, ow, pk.count_cat("ride"), q0.rides, q0.shops, q0.deco, q0.stay, q0.base, q0.gate, q0.want, q0.cap, worth, pk.desk.price.day]); return
	pk.crowd.prefill(int(minf(q0.want, pk.crowd.cap()) * (0.7 if OS.get_environment("LEER") == "" else 0.1))); sim(330.0 * 0.8)
	var t0 := Time.get_ticks_msec(); var st := {}; var n := 0; var g0 := 0; var hist0 := pk.director.day_no; var e0: int = Game.earned; var mood := 0.0; var line := 0; var full := 0; var came0: int = int(Game.stats.get("tickets", 0)); var out0 := Game.money; var walk := 0.0; var icons := {}
	for i in int(33 * days):
		sim(10); n += 1
		if i % 8 == 0: print("WACHS t%03d Gäste %d davon Heimweg %d Kasse %d will %d Laune %d" % [i * 10, pk.crowd.list.size(), pk.crowd.list.size() - pk.crowd.staying(), pk.desk.waiting(), pk.crowd.wanted(), Game.happiness])
		g0 += pk.crowd.list.size(); mood += Game.happiness; line += pk.desk.waiting()
		for g in pk.crowd.list: st[g.state] = st.get(g.state, 0) + 1; icons[g.icon if g.icon_t > 0 else "-"] = icons.get(g.icon if g.icon_t > 0 else "-", 0) + 1
		for b in pk.buildings: if b is Ride: full += b.queue.size()
	var p := pk.crowd.pulls(); for k in st: st[k] = st[k] / n
	for k in icons: icons[k] = icons[k] / n
	var c: Dictionary = pk.director.bills()
	print("WACHS größe %d ausbau %d anreise %d (%d Orte): Bahnen %.0f Buden %.0f Deko %.0f Anreise %.0f Summe %.0f | Laune %.2f Tor %.2f Ruf %.2f Werbung %.2f sonst %.2f -> will %d Platz %d | Gäste im Mittel %d Laune %d" % [sz, lv, ow, o.count(), p.rides, p.shops, p.deco, p.stay, p.base, p.mood, p.gate, p.fame, p.ads, p.more, p.want, p.cap, g0 / n, mood / n])
	print("WACHS  je Tag: Einnahmen %d, Unterhalt+Löhne %d, Karten %d, an der Kasse %d, in Bahnschlangen %d, Eintritt %d, Bauwert %d, Personal %d, Müll %d, kaputt %d" % [(Game.earned - e0) / days, (c.upkeep + c.wages) * 5.5, (int(Game.stats.get("tickets", 0)) - came0) / days, line / n, full / n, pk.desk.price.day, worth, pk.staff.list.size(), pk.litter.size(), pk.buildings.filter(func(b: Building) -> bool: return b is Ride and b.state == Ride.BROKEN).size()])
	var need := {}; var dd := {}; var geld := [0, 0, 0, 0]
	for g in pk.crowd.list:
		geld[clampi(g.money / 20, 0, 3)] += 1
		if g.state == Guest.WALK and g.goal and (g.fam == null or g.fam.lead == g):
			var k: String = "Bahn" if g.goal is Ride else str(g.goal.def.get("need", g.goal.def.cat)); need[k] = need.get(k, 0) + 1; dd[k] = dd.get(k, 0) + pk.dist(g.goal.gate())[Park.ix(g.cell)]
	for k in dd: dd[k] = dd[k] / need[k]
	print("WACHS  Ziele genau ", need, " Restweg ", dd, " Geld unter 20/40/60/mehr ", geld)
	print("WACHS  Zustände ", st, " Bilder ", icons, " Wünsche ", pk.crowd.wishes, " Ziele ", pk.crowd.list.filter(func(g: Guest) -> bool: return g.state == Guest.WALK).reduce(func(a: Dictionary, g: Guest) -> Dictionary: var k: String = "folgt" if g.fam and g.fam.lead != g else "Fleck" if not g.spot.is_empty() else "bummelt" if g.goal == null else "Bahn" if g.goal is Ride else "Bude"; a[k] = a.get(k, 0) + 1; return a, {}), " weg ", pk.desk.today.get("away", 0), " echte Sekunden ", (Time.get_ticks_msec() - t0) / 1000)

func riesig() -> void:
	# free riesig: volle Riesenparks von nah bis fern, Kasse mit Automaten; Bilder rie_*
	var pk: Park = main.park; ParkMaker.clear(pk); var m := ParkMaker.new(pk); m.make({"isle": Game.isle, "size": 5, "seed": 1000}); main.hud.root.visible = false
	pk.desk.level = 5; pk.desk._apply(); sim(1); RenderingServer.render_loop_enabled = false; pk.crowd.prefill(1900); Game.guests = 900; sim(20); RenderingServer.render_loop_enabled = true; pk.set_process(false)
	for e in [["kasse", Vector3(0, 0, 47), 0.5, 0.45, 17.0], ["weit", Vector3(0, 0, -30), 0.3, 0.62, 70.0], ["mitte", Vector3(0, 0, -10), 0.6, 0.5, 38.0], ["laufen", Vector3(0, 0, 14), 0.0, 0.16, 8.0]]:
		main.rig.jump(e[1], e[2], e[3], e[4])
		for i in 6: await get_tree().process_frame; pk.crowd.draw()
		await shot("rie_" + e[0], 2); print("RIESIG ", e[0], " nah ", pk.crowd._close.size(), " Grenze ", pk.crowd._reach)

func ruckeln() -> void:
	# demo ruckeln <Gäste>: Springen die Leute in der Ferne, wenn sie neu eingetragen werden? Vergleicht die gezeigten Orte von Bild zu Bild
	var a2 := OS.get_cmdline_user_args(); var pk: Park = main.park; var c: Crowd = pk.crowd; sim(60); c.prefill(int(a2[2]) if a2.size() > 2 else 250); main.set_process(false); pk.set_process(false)
	var was := {}; var n := 0; var big := {}; var worst := 0.0; var sumd := 0.0; var dt := 1.0 / 60.0; var ex := []
	for i in 1200:
		Game.gtime += dt; pk._process(dt)
		if i < 300: continue
		var now := {}
		for g in c.list:
			if g.near or g.slot < 0 or g.hidden: continue
			var o := g.slot * 20; var b: PackedFloat32Array = c._tb; var w := Game.gtime - c._since
			var p := Vector2(b[o + 3] + b[o + 1] * 20.0 * w, b[o + 11] + b[o + 9] * 20.0 * w); now[g] = [p, g.state]
			if was.has(g) and g.state != Guest.RIDE and was[g][1] != Guest.RIDE:
				var d: float = p.distance_to(was[g][0]); n += 1; sumd += d; worst = maxf(worst, d)
				if d > 0.12:
					big[g.state] = big.get(g.state, 0) + 1
					if ex.size() < 24 and randf() < 0.05: ex.push_back([g.state, was[g][1], snappedf(d, 0.01), g.vel, g.over, g.pose])
		was = now
	print("RUCK Bilder ", n, " Weg je Bild im Mittel ", sumd / n, " größter ", worst, " Sprünge über 0.12 je Zustand ", big, " ", ex)

func menge() -> void:
	# demo menge <Gäste>: Was kostet ein Bild? Millisekunden je Teil des Parks, mit so vielen Gästen (headless rechnet nur, mit Bild auch das Zeichnen)
	var a2 := OS.get_cmdline_user_args(); var want := int(a2[2]) if a2.size() > 2 else 250
	var pk: Park = main.park; var c: Crowd = pk.crowd; sim(60); main.set_process(false)
	var spots := range(Park.N * Park.N).filter(func(i: int) -> bool: return pk.path[i] == 1)
	while c.list.size() < want:
		var g := c.spawn_any(4); g.state = Guest.WALK; g.cell = Park.at_ix(spots.pick_random()); g.prev = g.cell; g.pos = Park.pos_of(g.cell); g.target = g.pos; g.age = randf() * 60; g.ticket = "band"; g.stay = 900.0
		if g.fam: c.fam_done()
	pk.set_process(false)
	var tt := Time.get_ticks_msec(); print("LAST Start nach ", tt)
	for i in 300: c.tick(0.05); for b in pk.buildings: if b is Ride or b is Shop: b.tick(0.05)
	print("LAST eingelaufen in ", Time.get_ticks_msec() - tt)
	var st := {}; for g in c.list: st[g.state] = st.get(g.state, 0) + 1
	print("LAST Gäste ", c.list.size(), " Zustände ", st, " nah ", c._close.size(), " Fahrer ", c._riders.size(), " Blasen ", c._moods.size(), " Ballons ", c._balls.size(), " Stufe ", Look.level, " Schlag ", c.beat)
	var parts := {"crowd": func() -> void: c.tick(0.05), "draw": func() -> void: c.draw(), "bauten": func() -> void: for b in pk.buildings: b.tick(0.05), "staff": func() -> void: pk.staff.tick(0.05), "staffdraw": func() -> void: pk.staff.draw(), "rascals": func() -> void: pk.rascals.tick(0.05), "cams": func() -> void: pk.cams.tick(0.05), "outside": func() -> void: pk.outside.tick(0.05), "rest": func() -> void: pk.themes.tick(0.05); pk.parade.tick(0.05); pk.research.tick(0.05)}
	var sum := {}; var top := {}
	for i in 200:
		for k: String in parts:
			var t := Time.get_ticks_usec(); parts[k].call(); var d := Time.get_ticks_usec() - t; sum[k] = sum.get(k, 0) + d; top[k] = maxi(top.get(k, 0), d)
		if i % 20 == 0: await get_tree().process_frame
	for k: String in sum: print("LAST %-10s im Mittel %6.2f ms, höchstens %6.2f ms" % [k, sum[k] / 200000.0, top[k] / 1000.0])
	var by := {}; var cnt := {}
	for i in 60:
		for g in c.list.duplicate():
			var s0: int = g.state; var t := Time.get_ticks_usec(); g.tick(0.05); by[s0] = by.get(s0, 0) + Time.get_ticks_usec() - t; cnt[s0] = cnt.get(s0, 0) + 1
	for k: int in by: print("LAST Zustand %d: %d mal, je %.1f µs" % [k, cnt[k], float(by[k]) / cnt[k]])

func gross() -> void:
	# free gross <größe> <gäste>: großer fertiger Park, Dreiecke und Zeichenaufrufe je Ansicht und wer sie verursacht. Bilder gr_<größe>_<ansicht>
	RenderingServer.render_loop_enabled = true
	var a2 := OS.get_cmdline_user_args(); var sz := int(a2[2]); var n := int(a2[3]); var pk: Park = main.park; ParkMaker.clear(pk)
	var m := ParkMaker.new(pk); m.make({"isle": Game.isle, "size": sz, "seed": 1000}); main.hud.root.visible = false
	pk.crowd.prefill(n); sim(20); Game.speed = 0.0; main.set_process(false)
	var g := Island.GROW[sz] * 2.0; var v := get_viewport().get_viewport_rid()
	var lese := func() -> Array:
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		return [Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.viewport_get_render_info(v, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1e6]
	var groups := {"Bahnen": pk.buildings.filter(func(b: Building) -> bool: return b is Ride), "Buden": pk.buildings.filter(func(b: Building) -> bool: return b.def.cat in ["shop", "game", "hotel"]), "Dekogebäude": pk.buildings.filter(func(b: Building) -> bool: return b.def.cat == "deco"), "Dekolisten": pk._deco_mm.values(), "Gäste": [pk.crowd], "Personal": [pk.staff], "Vorplatz": [pk.outside], "Welt": [main.world]}
	for e in [["alles", Vector3(0, 0, -g), 0.3, 0.9, 110.0 + g * 2.5], ["bauen", Vector3(0, 0, -g * 0.7), 0.3, 0.74, 60.0], ["nah", Vector3(0, 0, 10), 0.3, 0.6, 26.0], ["gehen", Vector3(0, 0, 18), 0.0, 0.18, 9.0]]:
		main.rig.jump(e[1], e[2], e[3], e[4]); var all: Array = await lese.call(); await shot("gr_%d_%s" % [sz, e[0]], 1)
		print("GROSS %s %s: %.2f Mio Dreiecke (Schatten %.2f), %d Aufrufe, Gäste %d, Bauten %d" % [sz, e[0], all[0], all[2], all[1], pk.crowd.list.size(), pk.buildings.size()])
		if e[0] == "nah": continue
		for k: String in groups:
			var was := []
			for x: Node3D in groups[k]: was.push_back(x.visible); x.visible = false
			var r: Array = await lese.call(); print("GROSS    %-12s %.2f Mio, %d Aufrufe, Schatten %.2f" % [k, all[0] - r[0], all[1] - r[1], all[2] - r[2]])
			for i in was.size(): groups[k][i].visible = was[i]

func theo() -> void:
	# demo theo: der Helfer überall, Sprechblase in fünf Stimmungen, Statue, Paradewagen, goldene Fahrkarte
	var h: Hud = main.hud; sim(40); h._say_t = 0.01; if h._guide: h._guide.queue_free(); h._guide = null
	Lessons._pause = 9999.0; h._close_day(); h.saves.close(); await ruhe(4)
	var i := 0
	for t in ["Dein Park braucht ein Fahrgeschäft!", "Hurra, das Riesenrad ist fertig!", "Oh nein, das Riesenrad ist kaputt!", "Oje, dein Helfer ist müde und wird immer langsamer.", "Was wohl darin ist?"]:
		h.say(t, true); await ruhe(20); i += 1; await shot("th_sagt%d" % i, 3)
	var pk: Park = main.park; h.root.visible = false
	var st := Node3D.new(); pk.add_child(st); st.position = Vector3(-9.8, 0, 20.2); pk.outside._adorn("statue", st)
	main.rig.jump(Vector3(-9.8, 1.4, 20.2), 0.0, 0.3, 8.0); await ruhe(10); await shot("th_statue", 3); st.queue_free()
	pk.parade.start(); for n in 200: sim(0.1); pk.parade.tick(0.1)
	main.rig.jump(pk.parade._floats[0].global_position + Vector3.UP, pk.parade._floats[0].rotation.y + 0.5, 0.25, 9); await ruhe(4); await shot("th_parade", 3)
	var g := MeshInstance3D.new(); g.mesh = Catalog.mesh("play_gem"); g.material_override = main.world.toy; pk.add_child(g); g.position = Vector3(-9.8, 0.4, 20.2)
	main.rig.jump(Vector3(-9.8, 0.6, 20.2), 0.0, 0.2, 3.0); await ruhe(4); await shot("th_karte", 3)

func leer() -> void:
	# demo leer: der Park ohne Oberfläche, als Grund für Entwürfe
	sim(60); Game.day = 0.36; main.world._update_day(); main.hud.root.visible = false
	main.rig.jump(Vector3(4, 0, 12), 0.35, 0.62, 40.0); await shot("leer_a", 5)
	main.rig.jump(Vector3(-2, 0, 20), -0.3, 0.55, 30.0); await shot("leer_b", 5)

func jahrmarkt() -> void:
	# demo jahrmarkt [a|b|c]: die Fenster der neuen Oberfläche; VOLL/LAND wie sonst, W und H für schmale Bildschirme
	var h: Hud = main.hud; var t := OS.get_environment("TAG"); var part := OS.get_environment("TEIL")
	sim(70); h._say_t = 0.01; if h._guide: h._guide.queue_free(); h._guide = null
	Lessons._pause = 9999.0; h._close_day(); h.saves.close(); await ruhe(4)
	var ride: Ride = main.park.buildings.filter(func(b): return b is Ride)[3]; ride.break_down()
	for i in 40: main.park.add_litter(Vector2i(14 + i % 9, 20), Park.pos_of(Vector2i(14 + i % 9, 20)), "cup")
	if part in ["", "a"]:
		h.say("Neben dem Riesenrad ist noch viel Platz!", true); await ruhe(80); await shot(t + "ja_1", 6)
		h.open_tray("ride"); await ruhe(12); await shot(t + "ja_2", 6)
		h.open_tray("deco"); await ruhe(30); await shot(t + "ja_3", 6)
		h.open_tray("out"); await ruhe(12); await shot(t + "ja_4", 6)
		h.build.search.text = "klo"; h.build.query = "klo"; h.build.fill(); await ruhe(8); await shot(t + "ja_5", 6); h.close_tray()
		h.show_building(ride); await ruhe(8); await shot(t + "ja_6", 6); h.show_building(null)
	if part in ["", "b"]:
		for e in ["list", "hire", "watch", "house"]: h.team.open(e); await ruhe(6); await shot(t + "jb_" + e, 6)
		h.saves.close()
		for e in ["today", "desk", "money", "buzz", "top", "album"]: h.open_park_book(e); await ruhe(30); await shot(t + "jb_" + e, 6)
		h.close_park_book()
	if part in ["", "c"]:
		h.fun.open(); await ruhe(6); await shot(t + "jc_1", 6); h.saves.close()
		h.find.open(); await ruhe(6); await shot(t + "jc_2", 6)
		h.find._q = "klo"; h.find._field.text = "klo"; h.find._fill(); await ruhe(4); await shot(t + "jc_3", 6)
		for q in ["teuer", "müll", "achterb", "laut", "dieb", "pipi"]: h.find._q = q; print(q, " ", h.find._find().slice(0, 5).map(func(e): return [e[0], e[1], e[5]]))
		h.saves.close(); h.open_more(); await ruhe(6); await shot(t + "jc_4", 6); h.saves.close()
		h.open_settings(); await ruhe(6); await shot(t + "jc_5", 6); h._settings.queue_free(); h._settings = null
		h.open_day(); await ruhe(6); await shot(t + "jc_6", 6); h._close_day()
		h.open_party(); await ruhe(6); await shot(t + "jc_7", 6); h.saves.close()
		h.tools.set_tool(BuildTools.PATH); await ruhe(6); await shot(t + "jc_8", 6); h.tools.set_tool(BuildTools.NONE)

func markt2() -> void:
	# demo markt2: Startmenü ausgenommen, alle übrigen Tafeln im neuen Kleid
	var h: Hud = main.hud; var t := OS.get_environment("TAG"); var p: Park = main.park
	sim(40); h._say_t = 0.01; if h._guide: h._guide.queue_free(); h._guide = null
	Lessons._pause = 9999.0; h._close_day(); h.saves.close(); await ruhe(4)
	var go := func(n: String) -> void: await ruhe(8); await shot(t + "mk_" + n, 6)
	h.team.open_hire("cleaner"); await go.call("wahl"); h.saves.close()
	h.team.show_helper(p.staff.list[0]); await go.call("helfer"); h.show_building(null)
	h.map.open(); await go.call("karte"); h.saves.close()
	h.friends.open_egg(); await go.call("ei"); h.saves.close()
	h.friends.open_parade(); await go.call("parade"); h.saves.close()
	h.meet.open(); await go.call("treffen"); h.saves.close()
	h.saves.open_list(); await go.call("parks"); h.saves.close()
	h._ask_upgrade(p.buildings.filter(func(b): return b is Ride and b.level < 3)[0]); await go.call("frage"); h._confirm.queue_free(); h._confirm = null
	h.open_park_book("lab"); await go.call("lab"); h.open_park_book("league"); await go.call("liga"); h.open_park_book("mood"); await go.call("stimmung"); h.close_park_book()
	h.show_building(p.buildings.filter(func(b): return b.def.cat == "deco")[0]); await go.call("deko"); h.show_building(null)
	h.tools.set_tool(BuildTools.PLACE, "carousel"); await go.call("bauen"); h.tools.set_tool(BuildTools.NONE)
	p.trouble.start("strike") if p.trouble.has_method("start") else null; await go.call("not"); h.saves.close()
	h.days.report(p.director.history[-1] if not p.director.history.is_empty() else p.director.today); await go.call("bericht"); h._close_day(); h.saves.close()
	h._enter_walk(); main.rig._blend = 1.0; await go.call("gast")
	h.rig.player.pos = Vector3(-6, 0, 21); await go.call("gast2")
	for s in ["hero", "bag", "stamps", "look", "wall", "pals"]: h.open_book(s); await go.call("heft_" + s)
	h._book.queue_free(); h._book = null
	h.open_stall(p.buildings.filter(func(b): return b.id == "ice")[0]); await shot(t + "mk_bude", 3); h.close_stall()
	h.play.toggle_tray(); await go.call("spielzeug"); h.play.toggle_tray(); h.open_pause(); await go.call("pause"); h.saves.close()

func markt3() -> void:
	# story markt3: Erzählung, Meldungen, Notfall, Tagesbericht im neuen Kleid
	var h: Hud = main.hud; var t := OS.get_environment("TAG"); var p: Park = main.park
	await ruhe(10); await shot(t + "mx_guide", 6)
	await tale_skip(); if h._guide: h._guide.queue_free(); h._guide = null; h.show_main([]); h.guide_layout()
	Lessons._pause = 9999.0; Game.money = 90000; Game.stars = 12; Game.mission = 20; sim(30); h._close_day(); h.saves.close(); await ruhe(8); await shot(t + "mx_spiel", 6)
	h.fun.open(); await ruhe(8); await shot(t + "mx_erleben", 6); h.saves.close()
	h.open_tray("ride"); await ruhe(10); await shot(t + "mx_bauen", 6); h.close_tray()
	h.tale.start(); await ruhe(60); await shot(t + "mx_szene", 8)

func sicht() -> void:
	# demo sicht: Wie viel vom Park sieht man wirklich? Gäste und Bauten im Bild, Dreiecke und Aufrufe je Ansicht
	sim(150); var pk: Park = main.park; var cam: Camera3D = main.rig.cam
	var mess := func(n: String) -> void:
		for i in 5: await get_tree().process_frame
		var g := 0; var b := 0
		for x in pk.crowd.list: g += int(cam.is_position_in_frustum(x.pos + Vector3.UP * 0.5))
		for x in pk.buildings: b += int(cam.is_position_in_frustum(x.position + Vector3.UP))
		var v := get_viewport().get_viewport_rid()
		print("SICHT ", n, ": Gäste im Bild %d von %d, Bauten %d von %d, Dreiecke %.2f Mio, davon Schatten %.2f, Aufrufe %d" % [g, pk.crowd.list.size(), b, pk.buildings.size(), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, RenderingServer.viewport_get_render_info(v, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1e6, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	main.rig.jump(Vector3(0, 0, 14), 0.3, 0.74, 70.0); await mess.call("Bauen, ganzer Park")
	main.rig.jump(Vector3(0, 0, 14), 0.3, 0.74, 28.0); await mess.call("Bauen, nah")
	var p: PlayerGuest = await _spieler()
	for e in [[Vector3(0, 0, 30), PI], [Vector3(0, 0, 14), 0.0], [Vector3(-10, 0, 20), PI / 2]]:
		p.pos = e[0]; main.rig.walk_yaw = e[1]; for i in 10: await get_tree().process_frame
		await mess.call("Besuchen %s" % e[0])


## Schreie an der Achterbahn und der Liederwechsel alle fünf Minuten.
func jubel() -> void:
	for isle in ["home"]:
		pass
	main._playing = true
	var c := {}
	Sfx.start(); Sfx.logging = true; Sfx.set_music(2)
	for b in main.park.buildings:
		if b is Coaster or b is PathRide:
			main.rig.jump(b.position, 0.3, 0.7, 16.0); Sfx.log_.clear(); c = {}
			for i in b.riders.size(): pass
			var t := 0.0
			while t < 90.0: sim(0.05); Sfx.listener = b.position; Sfx.reach = 30.0; Sfx._process(0.05); t += 0.05
			for e in Sfx.log_: c[e[1]] = int(c.get(e[1], 0)) + 1
			print(b.id, " ", b.rider_count(), " ", c)
	var was := -2; var t2 := 0.0
	print("Lieder da: ", Lands.has_music(Game.isle), " ", Songs.path(Game.isle, 0))
	while t2 < 3300.0:
		Sfx._process(0.5); t2 += 0.5
		if fmod(t2, 300.0) == 150.0: Sfx._music.stop()
		if Sfx.playing_song != was and Sfx.playing_song >= 0: print("%5.0f s Lied %d %s" % [t2, Sfx.playing_song, Sfx.song_name()])
		was = Sfx.playing_song
	print("mitfahrend ", Sfx._riding.size())


## Ein Reisepark: tour reise <Station>. Wie sieht er am Anfang aus, was passiert ohne Zutun?
func reise() -> void:
	H = 0.1
	var t: Tour = main.park.tour
	print(Tour.now.id, " ", Tour.now.name, " | ", t.text(), " | Start ", t.count(), " Ziel ", t.goal(), " Leute ", Game.guests, " Geld ", Game.money, " Bauwerke ", main.park.buildings.size())
	var c := []
	for i in 6:
		for k in 120: sim(0.5); t._t = 0.0; t._process(0.6)
		if i == 0: _reisebot()
		c.push_back("%d:%d/%d★" % [int(t.count()), Game.guests, t.stars])
	print("   je Minute ", c, " Laune ", int(Game.happiness), " Geld ", Game.money, " sauber ", int(main.park.cleanness()))
	Game.save_game(); print("   gespeichert ", not Tour.saved().is_empty())
	Tour.drop()
	if DisplayServer.get_name() != "headless":
		main.rig.jump(Vector3(0, 0, 8), 0.4, 0.7, 55.0); await shot("reise_" + Tour.now.id, 10)

func karten() -> void:
	main.park.rank.gifts = 2; main.park.rank.level = 3; main.hud.tour.remind()
	await shot("kt_hud", 10); main.hud.tour.cards(); await shot("kt_wahl", 10)
	var k: String = main.park.rank.offer[0]; main.park.rank.take(k); main.park.rank.level = 5; main.park.rank.gifts = 1; main.hud.tour.cards(); await shot("kt_gold", 10)
	main.park.rank.cards = {"honey": 2, "wild": 1, "cook": 3}; main.park.rank.gifts = 0; main.hud.tour.rank(); await shot("kt_rang", 10)
	main.hud.saves.close(); Tour.book().set_value("sterne", "h1", 3); Tour.book().set_value("sterne", "h2", 1); main.hud.tour.open("home"); await shot("kt_reise", 10)
	main.hud.tour.show(Tour.STOPS[2]); await shot("kt_station", 10); main.hud.tour.show(Tour.daily()); await shot("kt_tag", 10)
	main.hud.saves.close(); main.hud.fun.open(); await shot("kt_erleben", 10)

## Baut, was ein Kind bauen würde, und bezahlt es auch.
func _reisebot() -> void:
	var buy: Array = {"h1": ["*cleaner", "*cleaner", "*cleaner", "*cleaner", "bin", "bin", "bin", "bin", "bin", "bin", "bin", "bin"], "h3": ["ice", "donut", "floss", "popcorn", "ice", "donut", "drink"], "s1": ["cocoa", "cocoa", "cocoa"], "d1": ["drink", "slush", "drink", "cocoa", "drink", "ice", "drink"], "d3": ["*mechanic", "*mechanic"], "s2": ["hotel_tent", "hotel_tent", "hotel_shroom"],
		"h4": ["*watch", "*watch", "*watch"], "u3": ["balloon", "hat", "plush", "shirt", "balloon"], "u2": ["toilet", "drink", "fries", "toilet", "burger", "*cleaner", "*mechanic"], "j2": ["drink", "ice", "fries"], "w2": ["drink", "ice", "fries", "popcorn", "burger"], "r1": ["*cleaner", "*cleaner", "*cleaner", "bin", "bin", "bin", "bin"], "r4": ["drink", "ice", "fries", "toilet", "carousel"]}.get(Tour.now.id, [])
	if int(Tour.now.size) < 0:
		var z := Park.area; road(maxi(z.position.x + 2, 5), 24, mini(z.end.x - 3, 34), 24); road(19, 24, 20, 30); road(maxi(z.position.x + 2, 5), 14, mini(z.end.x - 3, 34), 14); road(19, 10, 20, 24)
		var rides := Catalog.ids("ride").filter(func(k): return Isles.forbids(k) == "" and Game.is_unlocked(k) and not Catalog.item(k).has("style")); rides.sort_custom(func(a, b): return Catalog.item(a).cost < Catalog.item(b).cost)
		buy = rides.slice(0, 6) + ["drink", "ice", "fries", "toilet", "popcorn", "donut", "pizza", "balloon", "hat"] + rides.slice(6, 12)
	var done := []
	for k: String in buy:
		var id := k.trim_prefix("*"); var c := int(Catalog.item(id).cost)
		if not Game.can_pay(c) or not Game.is_unlocked(id) or Isles.forbids(id) != "": continue
		if k.begins_with("*"): main.park.staff.hire(id); done.push_back(id)
		elif main._squeeze(id): Game.pay(c); done.push_back(id)
	print("   gebaut ", done, " übrig ", Game.money)

func strecken() -> void:
	# Wie lang und wie spannend wird eine Zauberbahn? Und wie lange braucht der Professor?
	road(5, 24, 34, 24)
	for id in Catalog.ids("ride").filter(func(k): return Catalog.item(k).has("style") and Isles.forbids(k) == ""):
		for n in 6:
			var c: Coaster = main.park.place(id, Vector2i(14, 20 - 4), 0, true)
			c.points = CoasterTrack.magic(c); c.rebuild()
			print("%s %d: Länge %d, Spaß %d, gültig %s, Punkte %d" % [id, n, int(c.track.length), int(c.track.fun), c.valid(), c.points.size()]); main.park.remove(c, false)
	for k in ["board", "whisper", "broom"]: print(k, " ", Research.work(k), " Kosten ", Research.cost(k), " Tempo ", main.park.research.speed())
	print(main.park.research.offer)

func reisebild() -> void:
	main.rig.jump(Vector3(0, 0, 12), 0.3, 0.75, 52.0); await shot("rb_" + Tour.now.id, 14)
	if OS.get_environment("ENDE") != "":
		main.park.tour.stars = 1; Tour._note(Tour.now, 1); main.park.tour.star.emit(1); await shot("rb_stern", 40)
		main.park.tour.stars = 3; Tour._note(Tour.now, 3); main.park.tour.star.emit(3); await shot("rb_ende", 14); main.hud.saves.close(); main.hud.fun.open(); await shot("rb_erleben", 8)
	Tour.drop()

func reisemenue() -> void:
	Tour.book().set_value("sterne", "h1", 3); Tour.book().set_value("sterne", "h2", 1)
	await shot("rm_haupt", 10); main.hud.tour.open(); await shot("rm_karte", 10); main.hud.saves.close()


## Zusatzstrecken an festen Bahnen: free laenger <Bahn …>
func laenger() -> void:
	H = 1.0 / 30.0
	for y in [30, 10]: road(-8, y, 47, y)
	for id: String in OS.get_cmdline_user_args().slice(2):
		var b := main.park.place(id, Vector2i(16, 24), 0, true) as PathRide
		var l0: float = b._path.length; var f0 := b.fun
		var e := b.own_track(); main.tools.edit_track(e)
		e.points = CoasterTrack.magic(e); e.rebuild()
		print(id, " gültig ", e.valid(), " Punkte ", e.points.size(), " rot ", e.track.bad_count, " Anschluss ", e.track.pos[0].snapped(Vector3.ONE * 0.1), " ", e.track.pos[e.track.station()].snapped(Vector3.ONE * 0.1))
		for i in e.track.pos.size():
			if e.track.bad[i]: print("   rot ", i, "/", e.track.pos.size(), " bei ", e.track.pos[i].snapped(Vector3.ONE * 0.1) - b.position, " Feld ", Park.cell_of(e.track.pos[i]), " eigene ", b.origin, b.size, " st ", e.track.station())
		main.hud.show_building(null)
		main.tools.finish_track(); main.hud.show_building(null)
		print("   fertig ", e.finished_track, " Weg ", int(l0), " -> ", int(b._path.length), " m, eigene ", int(e.meters()), " Spaß ", int(f0), " -> ", int(b.fun), " (Strecke ", int(e.track.fun), ") Preis ", b.price, " bezahlt ", e.paid)
		main.park.crowd.prefill(40)
		var jump := 0.0; var last := []; var t := 0.0
		b._start(); b.state = Ride.RUN
		while t < 240.0 and not b._finished():
			b.run_t = t; b._run(H); t += H
			for i in b._cars.size():
				if last.size() > i: jump = maxf(jump, b._cars[i].position.distance_to(last[i]))
			last = b._cars.map(func(c): return c.position)
		print("   Fahrzeit ", int(t), " s, größter Schritt ", snappedf(jump * 30.0, 0.1), " m/s")
		var d := b.to_dict(); var c2: Dictionary = JSON.parse_string(JSON.stringify(d))
		if DisplayServer.get_name() != "headless":
			main.rig.jump(b.position + Vector3(0, 0, -8), 0.5, 0.75, 46.0); b._start(); main.hud.show_building(null)
			for i in 200: b.run_t += H; b._run(H)
			await shot("lang_" + id, 8)
			main.rig.jump(b.position + Vector3(0, 3, -7), PI + 0.4, 0.45, 24.0); await shot("lang2_" + id, 6)
		main.park.remove(b); print("   gespeichert ", (c2.pts as Array).size(), " übrige Strecken ", main.park.tracks().size(), " niedrige Felder ", main.park.low.size())


## Übergang Bahn -> eigene Strecke von nah: free nahtlos <Bahn …> (LAND). nt_<id>_0 von hinten, _1 und _2 die beiden Enden, _3 Mitfahrt am Ende, _4 im Baukasten
func nahtlos() -> void:
	H = 1.0 / 30.0
	road(-8, 30, 47, 30)
	main.hud.root.visible = false; main.hud._enter_walk(); await get_tree().process_frame; main.rig.set_process(false)
	for id: String in OS.get_cmdline_user_args().slice(2):
		var b := main.park.place(id, Vector2i(16, 30 - int(Catalog.item(id).d)), 0, true) as PathRide
		var e := b.own_track(); main.tools.edit_track(e); seed(5)
		e.points = CoasterTrack.magic(e); e.rebuild(); print(id, " rot ", e.track.bad_count, " Punkte ", e.points.size())
		var cam: Camera3D = main.rig.cam; cam.fov = 45
		var g := e.global_transform; var l := RidePath.leads(id)
		var eye := func(c: Vector3, off: Vector3) -> void:
			cam.global_position = g * (c + off); cam.look_at(g * c)
		eye.call(Vector3(0, 2, -7), Vector3(9, 13, -24)); await shot("nt_%s_4" % id, 3)
		main.tools.finish_track(); main.hud.show_building(null)
		var t0 := Time.get_ticks_usec(); e.rebuild(); print("   Neubau ", (Time.get_ticks_usec() - t0) / 1000, " ms, ", int(e.meters()), " m, Punkte im Modell ", e._rail.mesh.surface_get_array_len(0))
		b.open_back(true); cam.fov = 45
		eye.call(Vector3(0, 2, -7), Vector3(9, 13, -24)); await shot("nt_%s_0" % id, 3)
		eye.call(l[0][0], Vector3(7, 4.5, 1.5)); await shot("nt_%s_1" % id, 3)
		eye.call(l[3][0], Vector3(-7 if not RidePath.CORNER.has(id) else 3.0, 5.5, 1.5 if not RidePath.CORNER.has(id) else -8.0)); await shot("nt_%s_2" % id, 3)
		b._start(); b.state = Ride.RUN; var t := 0.0
		while b._s[0] + float(b._c.at) < RidePath.cut(id).x - 1.0: b.run_t = t; b._run(H); t += H
		var st := b.eye_seat(4 if id in ["train", "drake", "ghosttrain", "toytrain"] else 0); cam.fov = 70
		cam.global_transform = Transform3D(st.basis, st * b.cam_off).looking_at(st * b.cam_off + st.basis.z * 5.0); await shot("nt_%s_3" % id, 2)
		main.park.remove(b)


## Dieselben Bahnen ohne Anbau (gz_<id>_0), auf höchster Stufe (_1) und um 90 Grad gedreht mit Anbau (_2): free ganz <Bahn …> (LAND)
func ganz() -> void:
	road(-8, 30, 47, 30)
	main.hud.root.visible = false; main.hud._enter_walk(); await get_tree().process_frame; main.rig.set_process(false)
	var cam: Camera3D = main.rig.cam
	for id: String in OS.get_cmdline_user_args().slice(2):
		var b := main.park.place(id, Vector2i(16, 30 - int(Catalog.item(id).d)), 0, true) as PathRide
		var look := func() -> void:
			cam.fov = 45; cam.global_position = b.global_transform * Vector3(8, 11, -17); cam.look_at(b.global_transform * Vector3(0, 1.5, -2))
		look.call(); await shot("gz_%s_0" % id, 3)
		if b.has_method("set_level"): b.set_level(3)
		look.call(); await shot("gz_%s_1" % id, 3)
		main.park.remove(b)
		b = main.park.place(id, Vector2i(16, 30 - int(Catalog.item(id).w)), 1, true) as PathRide
		var e := b.own_track(); main.tools.edit_track(e); seed(5); e.points = CoasterTrack.magic(e); e.rebuild(); print(id, " gedreht rot ", e.track.bad_count)
		if e.track.bad_count > 0: print("  ", range(e.track.pos.size()).filter(func(i): return e.track.bad[i] == 1).map(func(i): return [i, e.track.pos.size(), e.track.pos[i], Park.cell_of(e.track.pos[i])]), " aus ", e.way_out(), " ein ", e.way_in(), " Ort ", b.cells()[0], b.cells()[-1], " Lücke ", e.track.drop)
		main.tools.finish_track(); main.hud.show_building(null)
		look.call(); await shot("gz_%s_2" % id, 3)
		b.set_level(3); cam.global_position = b.global_transform * Vector3(-9, 13, -19); cam.look_at(b.global_transform * Vector3(0, 2, -2)); await shot("gz_%s_3" % id, 3)
		main.park.remove(b)


func laenger_save() -> void:
	road(-8, 30, 47, 30); road(-8, 12, 47, 12)
	var b := main.park.place("flume", Vector2i(16, 24), 0, true) as PathRide; var c := main.park.place("mouse", Vector2i(30, 24), 0, true) as PathRide
	for r: PathRide in [b, c]:
		var e := r.own_track(); main.tools.edit_track(e); e.points = CoasterTrack.magic(e); e.rebuild(); main.tools.finish_track()
	print("vorher ", main.park.tracks().map(func(t): return [int(t.meters()), t.finished_track, t.paid]), " Spaß ", int(b.fun), " Länge ", int(b._path.length))
	var d: Dictionary = JSON.parse_string(JSON.stringify(main.park.to_dict()))
	ParkMaker.clear(main.park); print("leer ", main.park.tracks().size(), " niedrig ", main.park.low.size())
	main.park.from_dict(d); var b2 := main.park.buildings.filter(func(x): return x.id == "flume")[0] as PathRide
	print("nachher ", main.park.tracks().map(func(t): return [int(t.meters()), t.finished_track, t.paid]), " Spaß ", int(b2.fun), " Länge ", int(b2._path.length), " niedrig ", main.park.low.size())
	var e2 := b2.extra; main.tools.edit_track(e2); e2.points = []; e2.rebuild(); var m := Game.money; main.tools.finish_track()
	print("abgebaut: ", b2.extra.finished_track, " Länge ", int(b2._path.length), " zurück ", Game.money - m)


## Die Achterbahnen je Land: free raupen <id …> (LAND). Prüft Zauberstrecken, mit Bild auch Bahnhof, Zug, Fahrt und Mitfahrt.
func raupen() -> void:
	H = 1.0 / 30.0
	var see := DisplayServer.get_name() != "headless"
	road(-8, 30, 47, 30)
	if see: main.hud.root.visible = false; main.hud._enter_walk(); await get_tree().process_frame; main.rig.set_process(false)
	var ids := OS.get_cmdline_user_args().slice(2)
	if ids.is_empty(): ids = PackedStringArray(CoasterTypes.T.keys())
	for id: String in ids:
		var d := Catalog.item(id); var e := main.park.place(id, Vector2i(16, 30 - d.d), 0, true) as Coaster
		var ok := 0; var N := 1 if see else 6; var len := 0; var fun := 0; var low := 99.0; var hi := 0.0
		for k in N:
			main.tools.edit_track(e); seed(k * 7 + 3); e.points = CoasterTrack.magic(e); e.rebuild()
			if e.valid(): ok += 1
			len += int(e.track.length); fun += int(e.track.fun)
			for i in e.track.pos.size(): low = minf(low, e.track.pos[i].y); hi = maxf(hi, e.track.pos[i].y)
			if k == N - 1: main.tools.finish_track()
		main.hud.show_building(null)
		for l in range(2, int(OS.get_environment("STUFE")) + 1): e.set_level(l)
		if OS.get_environment("STUFE") != "":
			main.rig.cam.fov = 40; var c3 := e.position + Vector3(0, 4.6, 0); main.rig.cam.global_position = c3 + Vector3(8, 4, 22); main.rig.cam.look_at(c3); main.park.crowd.draw(); await shot("st_%s_%d" % [id, e.level], 3); main.park.remove(e); continue
		for i in e.riders.size():
			var g: Guest = main.park.crowd.spawn(); e.riders[i] = g; g.board(e, i)
		var jump := 0.0; var last := []; var t := 0.0; var pics := 0; var top_v := 0.0
		e._start(); e.state = Ride.RUN
		while t < 240.0 and not e._finished():
			var v0 := e.s
			e.run_t = t; e._run(H); t += H; Game.gtime += H; top_v = maxf(top_v, (e.s - v0) / H)
			for i in e._train.size():
				if last.size() > i: jump = maxf(jump, e._train[i].global_position.distance_to(last[i]))
			last = e._train.map(func(c): return c.global_position)
			if see:
				var u := e.s / e.track.length
				if pics < 4 and u > [0.0, 0.3, 0.52, 0.72][pics]:
					for q in 8: main.park.crowd.tick(0.05)
					var c: Vector3; var off: Vector3; main.rig.cam.fov = 40
					match pics:
						0: c = e.position + Vector3(0, 2.6, 0); off = Vector3(6, 5, 15)
						_:
							c = e._train[2].global_position; var fw: Vector3 = e._train[2].global_basis.z; off = fw.cross(Vector3.UP).normalized() * (6.5 if pics != 2 else -6.5) + fw * 5.0 + Vector3(0, 2.0, 0)
					main.rig.cam.global_position = c + off; main.rig.cam.look_at(c); main.park.crowd.draw(); await shot("bk_%s_%d" % [id, pics], 3)
					if pics > 0:
						var st: Transform3D = e.eye_seat(0); main.rig.cam.fov = 70
						main.rig.cam.global_transform = Transform3D(st.basis, st * e.cam_off).looking_at(st * e.cam_off + st.basis.z * 5.0); Engine.time_scale = 0.0; await shot("bk_%s_i%s" % [id, ["", "1", "2", ""][pics]], 2); Engine.time_scale = 1.0      # sonst fährt der Zug während des Fotos weiter
					pics += 1
		if see:
			main.rig.cam.fov = 42; var c2 := e.position + Vector3(0, 4, -9); main.rig.cam.global_position = c2 + Vector3(16, 17, 34); main.rig.cam.look_at(c2); await shot("bk_%s_w" % id, 3)
		print("%-12s gültig %d/%d  %3d m  Spaß %d  Höhe %.1f–%.1f  Fahrt %d s  höchstens %.1f m/s  Schritt %.1f" % [id, ok, N, len / N, fun / N, low, hi, int(t), top_v, jump / H])
		main.park.remove(e)


## free raupenpark: welche Achterbahnen stehen in fertigen Parks (LAND)? Dazu Speichern, Laden, Park-Code und ein Tag Betrieb.
func raupenpark() -> void:
	H = 0.1
	var pk: Park = main.park
	for n in 3:
		ParkMaker.clear(pk); var m := ParkMaker.new(pk); m.make({"isle": Game.isle, "size": 3, "seed": 1000 + n})
		print(Game.isle, " ", n, ": ", pk.buildings.filter(func(b): return b is Coaster).map(func(b): return b.id))
	var c := pk.buildings.filter(func(b): return b is Coaster and CoasterTypes.has(b.id))[0] as Coaster
	c.set_level(3)
	for i in 6: sim(60)
	print(c.id, " gefahren ", c.served if "served" in c else "?", " Zustand ", c.state, " Preis ", c.price)
	var d: Dictionary = JSON.parse_string(JSON.stringify(pk.to_dict())); ParkMaker.clear(pk); pk.from_dict(d)
	var c2 := pk.buildings.filter(func(b): return b is Coaster and b.id == c.id)[0] as Coaster
	print("geladen ", c2.id, " Stufe ", c2.level, " fertig ", c2.finished_track, " Punkte ", c2.points.size())


## Landkarte und Weltreise mit einem bestimmten Land offen: story kartenland spuk
func kartenland() -> void:
	var l := OS.get_cmdline_user_args()[2]
	Game.mission = 30; Game.stars = 90; Game.money = 9000000
	main.hud.map.open(); await shot("kl_karte", 8); main.hud.map.open(l); await shot("kl_land", 8); main.hud.saves.close()
	main.hud.tour.open(l); await shot("kl_reise", 8); main.hud.saves.close()


# --- Landschaft prüfen -------------------------------------------------------------------------------------------

## Insel in dieser Größe hinstellen, ohne Übergang
func stelle_insel(s: int) -> void:
	var pk: Park = main.park
	pk.set_land(s); main.world.set_land(s); pk.outside._net(); pk.paths_changed()
	if main.meadow: main.meadow.all_now()
	if main.world.wilds: main.world.wilds.refresh(); main.world.wilds.all_now()
	for i in 3: await get_tree().process_frame


var _teil := {}
## Zusammenhängende Teile eines Modells: je Teil die tiefsten Punkte. Dazu Höhe und Punkte für den Umriss
func mesh_teile(m: Mesh) -> Dictionary:
	if _teil.has(m): return _teil[m]
	var arr := m.surface_get_arrays(0); var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(v.size()))
	var same := {}; var par := PackedInt32Array(range(v.size()))
	var root := func(i: int) -> int:
		while par[i] != i: par[i] = par[par[i]]; i = par[i]
		return i
	for i in v.size():
		var k := Vector3i((v[i] * 200.0).round())
		if same.has(k): par[root.call(i)] = root.call(same[k])
		else: same[k] = i
	for i in range(0, ix.size(), 3):
		var a: int = root.call(ix[i])
		for j in [1, 2]: par[root.call(ix[i + j])] = a
	var by := {}
	for i in v.size(): (by.get_or_add(root.call(i), []) as Array).push_back(v[i])
	var o := []
	for k: int in by:
		var l: Array = by[k]; l.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.y < b.y)
		o.push_back({"low": l.slice(0, 8), "n": l.size(), "hi": l[-1].y})
	_teil[m] = {"parts": o, "box": m.get_aabb(), "v": v}
	return _teil[m]


func umriss(v: PackedVector3Array, t: Transform3D, y0: float, y1: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in range(0, v.size(), maxi(1, v.size() / 1500)):
		var q := t * v[i]
		if q.y > y0 and q.y < y1: p.push_back(Vector2(q.x, q.z))
	return Geometry2D.convex_hull(p) if p.size() > 2 else PackedVector2Array()


func umriss_groesse(p: PackedVector2Array) -> float:
	var s := 0.0
	for i in p.size(): var a := p[i]; var b := p[(i + 1) % p.size()]; s += a.x * b.y - b.x * a.y
	return absf(s) * 0.5


## free landpruef [Größen]: LAND. Schwebt etwas, ist etwas versunken, steckt etwas ineinander, ragt etwas in den Park oder auf die Fahrwege?
func landpruef() -> void:
	var pk: Park = main.park; var w: World = main.world
	for b in pk.buildings.duplicate(): pk.remove(b, false)
	var sizes := Array(OS.get_cmdline_user_args().slice(2)).map(func(s): return int(s)); if sizes.is_empty(): sizes = range(6)
	for s: int in sizes:
		await stelle_insel(s); var sh := Island.shape(s); var a := Park.area
		var fence := Rect2(Park.pos_of(a.position).x - 1.2, Park.pos_of(a.position).z - 1.2, a.size.x * 2.0 + 0.4, a.size.y * 2.0 + 0.4)
		var all := []; var nodes: Array = w._nature.duplicate()
		if w.wilds: nodes.append_array(w.wilds._out)
		for n: Node3D in nodes:
			if n is MultiMeshInstance3D:
				for t: Transform3D in n.get_meta("list", []): all.push_back([n.multimesh.mesh, n.transform * t])
			elif n is MeshInstance3D: all.push_back([n.mesh, n.transform])
		var sum := {}; var worst := {}
		var tell := func(kind: String, id: String, amount: float, at: Vector3, more := "") -> void:
			var k := kind + " " + id; sum[k] = sum.get(k, 0) + 1
			if amount > float(worst.get(k, [0.0])[0]): worst[k] = [amount, at, more]
		var solid := []
		for e: Array in all:
			var id: String = (e[0] as Mesh).resource_path.get_file().get_basename()
			if id.begins_with("world_fence"): continue
			var t: Transform3D = e[1]; var d := mesh_teile(e[0]); var box: AABB = d.box; var h: float = box.end.y * t.basis.y.length()
			var ring: bool = t.origin.y == World.SEA or Island.edge(t.origin.x, t.origin.z, sh) < 0.0
			if not ring:
				for q: Dictionary in d.parts:
					if q.low[0].y > 0.12 or q.n < 6: continue
					var gap := INF; var at := Vector3.ZERO
					for p: Vector3 in q.low:
						var g := t * p; var c := g.y - Island.floor_at(g.x, g.z, s)
						if c < gap: gap = c; at = g
					if gap > 0.10: tell.call("SCHWEBT", id, gap, at, "")
				var foot := umriss(d.v, t, -99, t.origin.y + 1.2); var seen := 0; var step := maxi(1, d.v.size() / 120)
				for i in range(0, d.v.size(), step):
					var g: Vector3 = t * d.v[i]; if g.y > Island.floor_at(g.x, g.z, s) + 0.02: seen += 1
				var share: float = float(seen) * step / d.v.size(); if share < 0.35: tell.call("VERSUNKEN", id, 1.0 - share, t.origin, "")
				var inn := 0.0
				for p in foot:
					if fence.has_point(p): inn = maxf(inn, minf(minf(p.x - fence.position.x, fence.end.x - p.x), minf(p.y - fence.position.y, fence.end.y - p.y)))
				if inn > 0.15: tell.call("IM PARK", id, inn, t.origin, "")
				var crown := umriss(d.v, t, t.origin.y + 1.2, 999.0); inn = 0.0
				for p in crown:
					if fence.has_point(p): inn = maxf(inn, minf(minf(p.x - fence.position.x, fence.end.x - p.x), minf(p.y - fence.position.y, fence.end.y - p.y)))
				if inn > 1.4: tell.call("KRONE IM PARK", id, inn, t.origin, "")
				if foot.size() > 2 and h > 0.9: solid.push_back([id, foot, t.origin, h, umriss_groesse(foot)])
				for p in foot:
					if Island.edge(p.x, p.y, sh) < 0.0: tell.call("IM WASSER", id, -Island.edge(p.x, p.y, sh), t.origin, ""); break
			else:
				var foot := umriss(d.v, t, -1.5, 3.0)
				for p in foot:
					var c := Vector3(p.x, 0, p.y)
					if Island.edge(p.x, p.y, sh) > 1.5: tell.call("FERNE AN LAND", id, Island.edge(p.x, p.y, sh), t.origin, ""); break
				for p in foot:
					if p.x > 58 and absf(p.y - 68.0) < 6.0: tell.call("AUF DER BRÜCKE", id, 1.0, t.origin, ""); break
				for p in foot:
					if p.x > -20 and p.x < 200 and absf(p.y - 107.0 - 0.12 * absf(p.x)) < 7.0: tell.call("IN DER FAHRRINNE", id, 1.0, t.origin, ""); break
		# stecken feste Dinge ineinander?
		var grid := {}
		for i in solid.size():
			var o: Vector3 = solid[i][2]; (grid.get_or_add(Vector2i(floori(o.x / 12.0), floori(o.z / 12.0)), []) as Array).push_back(i)
		for i in solid.size():
			var o: Vector3 = solid[i][2]; var c := Vector2i(floori(o.x / 12.0), floori(o.z / 12.0))
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					for j: int in grid.get(c + Vector2i(dx, dy), []):
						if j <= i: continue
						var x := 0.0
						for q in Geometry2D.intersect_polygons(solid[i][1], solid[j][1]): x += umriss_groesse(q)
						var part: float = x / maxf(0.01, minf(solid[i][4], solid[j][4]))
						if part > 0.25 and not (["drift", "ripple", "heap", "bump", "leaves"].any(func(x: String) -> bool: return x in solid[i][0] or x in solid[j][0])): var two := [solid[i][0], solid[j][0]]; two.sort(); tell.call("INEINANDER", " + ".join(two), part, solid[j][2], "")
		var keys := sum.keys(); keys.sort()
		for k: String in keys: print("%s Größe %d  %s: %d  schlimmste %.2f bei (%.0f, %.1f, %.0f)" % [Game.isle, s, k, sum[k], worst[k][0], worst[k][1].x, worst[k][1].y, worst[k][1].z])


## free landbild [Größen]: LAND, NUR=abc…, LEER=0 behält den Park. lb_<land>_<größe>_<ansicht>: o ganz oben, l r b schräg von innen auf den Rand, v vorn, 1..4 Augenhöhe am Zaun
func landbild() -> void:
	var pk: Park = main.park; var w: World = main.world
	for c in main.hud.get_children(): if c is CanvasItem: c.visible = false
	main.rig.set_process(false); main.set_process(false)
	for b in pk.buildings.duplicate(): pk.remove(b, false)
	Game.day = 0.3; var cam: Camera3D = main.rig.cam; var want := OS.get_environment("NUR")
	for a in OS.get_cmdline_user_args().slice(2):
		var s := int(a); await stelle_insel(s); w._update_day(); var g := Island.GROW[s] * 2.0; var hx := 40.0 + g; var bz := -40.0 - g * 2.0; var mz := (40.0 + bz) * 0.5
		var see := func(k: String, from: Vector3, to: Vector3, fov: float) -> void:
			if want != "" and not k in want: return
			cam.projection = Camera3D.PROJECTION_PERSPECTIVE; cam.fov = fov; cam.global_position = from; cam.look_at(to, Vector3.UP if absf(from.x - to.x) + absf(from.z - to.z) > 0.1 else Vector3.FORWARD); cam.far = 900.0
			var fog := w.env.fog_enabled; if k == "o": w.env.fog_enabled = false
			RenderingServer.global_shader_parameter_set("focus", to if from.y > 10.0 else from + (to - from).normalized()); await shot("lb_%s_%d_%s" % [Game.isle, s, k], 3); w.env.fog_enabled = fog
		var span := maxf(hx * 2.0 + 110.0, (40.0 - bz + 150.0))
		await see.call("o", Vector3(0, span * 1.35, mz + 8.0), Vector3(0, 0, mz + 8.0), 40.0)
		await see.call("l", Vector3(-hx + 34.0, 30, mz), Vector3(-hx - 14.0, 0, mz), 75.0)
		await see.call("r", Vector3(hx - 34.0, 30, mz), Vector3(hx + 14.0, 0, mz), 75.0)
		await see.call("b", Vector3(0, 30, bz + 34.0), Vector3(0, 2, bz - 16.0), 75.0)
		await see.call("v", Vector3(0, 40, 112), Vector3(0, 0, 40), 75.0)
		await see.call("1", Vector3(-hx + 16.0, 2.2, 20), Vector3(-hx - 8.0, 2.5, 4), 70.0)
		await see.call("2", Vector3(-hx + 12.0, 2.2, bz + 14.0), Vector3(-hx - 6.0, 3.0, bz - 8.0), 70.0)
		await see.call("3", Vector3(hx - 12.0, 2.2, bz + 14.0), Vector3(hx + 6.0, 3.0, bz - 8.0), 70.0)
		await see.call("4", Vector3(hx - 16.0, 2.2, 20), Vector3(hx + 8.0, 2.5, 4), 70.0)


## free baupruef: LAND. Jedes Bauteil auf Stufe 1 bis 3: Ragt es über seine Felder hinaus (Körperhöhe oder ganz), schwebt es, steckt es im Boden?
func baupruef() -> void:
	var pk: Park = main.park
	for b in pk.buildings.duplicate(): pk.remove(b, false)
	RenderingServer.render_loop_enabled = false
	for cat: String in ["ride", "shop", "game", "hotel", "deco"]:
		for id: String in Catalog.ids(cat):
			var d := Catalog.item(id)
			if id == "land" or d.has("isle") and d.isle != Game.isle or Isles.forbids(id) != "": continue
			var b := pk.place(id, Vector2i(14, 12), 0, true)
			if b == null: print("nicht gebaut ", id); continue
			for l in ([1, 2, 3] if cat != "deco" else [1]):
				if l > 1: b.set_level(l)
				await get_tree().process_frame; await get_tree().process_frame
				var w := float(b.def.w); var dd := float(b.def.d); var low := 99.0; var out := {}; var inv := b.global_transform.affine_inverse()
				for n: Node in b.find_children("*", "MeshInstance3D", true, false):
					var m := n as MeshInstance3D
					if m.mesh == null or not m.is_visible_in_tree() or m.mesh is PrimitiveMesh: continue
					var t := inv * m.global_transform; var arr := m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array
					for i in range(0, arr.size(), maxi(1, arr.size() / 3000)):
						var q := t * arr[i]; low = minf(low, q.y)
						var over := maxf(absf(q.x) - w, absf(q.z) - dd)
						if q.y > 0.05 and q.y < 2.2 and over > float(out.get("tief", [0.45])[0]): out.tief = [over, m.mesh.resource_path.get_file().get_basename(), q.round()]
						if q.y >= 2.2 and over > float(out.get("hoch", [1.6])[0]): out.hoch = [over, m.mesh.resource_path.get_file().get_basename(), q.round()]
				if not out.is_empty() or low > 0.12 and low < 90.0: print("%s %s Stufe %d (%dx%d) %s%s" % [Game.isle, id, l, b.def.w, b.def.d, "SCHWEBT %.2f " % low if low > 0.12 else "", out])
			pk.remove(b, false)


## free baubild <id:stufe …>: LAND. Zwei Bilder je Bau, bb_<land>_<id><stufe>_0 von vorn und _1 von hinten
func baubild() -> void:
	var pk: Park = main.park; var cam: Camera3D = main.rig.cam
	for c in main.hud.get_children(): if c is CanvasItem: c.visible = false
	main.rig.set_process(false)
	for b in pk.buildings.duplicate(): pk.remove(b, false)
	road(-2, 22, 42, 22)
	for a in OS.get_cmdline_user_args().slice(2):
		var id := a.get_slice(":", 0); var d := Catalog.item(id)
		var b := pk.place(id, Vector2i(16, 22 - int(d.d)), 0, true); b.set_level(int(a.get_slice(":", 1)))
		if main.world.wilds: main.world.wilds.refresh(); main.world.wilds.all_now()
		for k in 2:
			var s := maxf(d.w, float(d.h) * 0.6); var c := b.position + Vector3(0, float(d.h) * 0.35, 0); cam.fov = 40
			cam.global_position = c + [Vector3(s * 0.9, s * 1.1 + 2.0, s * 2.2 + 3.0), Vector3(-s * 1.3, s * 1.4 + 2.0, -s * 2.0 - 3.0)][k]; cam.look_at(c); await shot("bb_%s_%s_%d" % [Game.isle, a.replace(":", ""), k], 3)
		pk.remove(b, false)


## free parkbild <Größen>: LAND. Fertiger Park je Größe: pb_<land>_<größe>_0 schräg von vorn, _1 und _2 auf Augenhöhe, _3 Ecke hinten
func parkbild() -> void:
	var pk: Park = main.park; var cam: Camera3D = main.rig.cam
	for c in main.hud.get_children(): if c is CanvasItem: c.visible = false
	main.rig.set_process(false); main.set_process(false)
	for a in OS.get_cmdline_user_args().slice(2):
		var s := int(a); ParkMaker.clear(pk)
		var m := ParkMaker.new(pk); m.make({"isle": Game.isle, "size": s, "seed": 1000 + s}); pk.crowd.prefill(40 + 60 * s)
		if OS.get_environment("STRASSE") != "": pk.outside.road = int(OS.get_environment("STRASSE")); pk.outside._dress_road(); pk.outside._net()
		sim(8)
		if main.meadow: main.meadow.all_now()
		if main.world.wilds: main.world.wilds.refresh(); main.world.wilds.all_now()
		Game.day = 0.3 if OS.get_environment("TAG") == "" else float(OS.get_environment("TAG")); Game.day_auto = false; if OS.get_environment("TAG") != "": Game.set_process(false); pk.set_process(false); pk.director.set_process(false)
		main.world._update_day(); var g := Island.GROW[s] * 2.0
		var at := [[Vector3(20 + g * 0.5, 44 + g * 0.8, 66), Vector3(0, 0, -g * 0.6 - 4), 48], [Vector3(0.5, 2.6, 37), Vector3(-3, 2.9, 10), 65], [Vector3(-20 - g * 0.5, 9, 10 - g), Vector3(4, 1, -14 - g), 60], [Vector3(24 + g, 14, -20 - g * 2.0), Vector3(-4, 0, -30 - g), 55], [Vector3(-10, 46, 128), Vector3(10, 0, 58), 60], [Vector3(118, 26, 104), Vector3(84, 0, 60), 60], [Vector3(-70, 30, 120), Vector3(-34, 0, 66), 60]]
		for i in at.size():
			if OS.get_environment("NUR") != "" and not str(i) in OS.get_environment("NUR"): continue
			cam.fov = at[i][2]; cam.global_position = at[i][0]; cam.look_at(at[i][1]); RenderingServer.global_shader_parameter_set("focus", at[i][1] if i != 1 else at[i][0]); pk.crowd.draw(); pk._draw_deco(); await shot("pb_%s_%d_%d" % [Game.isle, s, i], 4)


## free waechst: LAND. Insel fünfmal im Spiel vergrößern, wie es der Spieler tut. wa_<land>_<stufe>
func waechst() -> void:
	var pk: Park = main.park; Game.money = 90000000; main.hud.root.visible = false; RenderingServer.render_loop_enabled = false
	for i in 5:
		print("gekauft ", pk.buy_land(), " Stufe ", pk.land)
		for k in 420: await get_tree().process_frame
		var w: Wilds = main.world.wilds
		if w: print("   Felder ", w._fields.size(), " offen ", w._todo.size(), " Pflanzen ", w._fields.values().reduce(func(s, f): return s + f.nodes.values().reduce(func(t, m): return t + m.multimesh.instance_count, 0), 0), " Umgebung ", w._out.size())
		main.rig.jump(Vector3(0, 0, -Island.GROW[pk.land]), 0.5, 0.6, 70.0 + Island.GROW[pk.land] * 4.0); await shot("wa_%s_%d" % [Game.isle, pk.land], 5)

## Reine Zeichenzeit je Bild (auf dem Prozessor gerechnet, nur zum Vergleichen zweier Fassungen)
func tempo() -> void:
	seed(5); sim(24); Game.day = 0.36; main.world._update_day()
	if main.meadow: main.meadow.all_now()
	main.rig.jump(Vector3(-14, 1.2, 20.0), 1.30, 0.17, 15.0); Game.speed = 0.0
	RenderingServer.render_loop_enabled = true
	for i in 8: await get_tree().process_frame
	var t := Time.get_ticks_usec()
	for i in 12: await get_tree().process_frame
	print("TEMPO Stufe ", Look.level, " ", (Time.get_ticks_usec() - t) / 12000, " ms")
	if OS.get_environment("GENAU") == "": return
	var env: Environment = main.world.env
	for e: Array in [["ohne SSAO", func(): env.ssao_enabled = false], ["ohne Glanz im Bild", func(): env.glow_enabled = false], ["ohne Unebenheit", func(): RenderingServer.global_shader_parameter_set("muster", 0.6)], ["ohne Muster", func(): RenderingServer.global_shader_parameter_set("muster", 0.0)], ["ohne Schatten", func(): main.world.sun.shadow_enabled = false], ["ohne Leute", func(): main.park.crowd.visible = false], ["ohne Wiese", func(): main.world.meadow.visible = false], ["ohne Boden", func(): main.world._ground.visible = false], ["ohne Bäume", func(): main.world._nature.map(func(n): n.visible = false)], ["ohne Bahnen", func(): main.park.buildings.map(func(n): n.visible = false)]]:
		(e[1] as Callable).call()
		for i in 3: await get_tree().process_frame
		t = Time.get_ticks_usec()
		for i in 6: await get_tree().process_frame
		print("TEMPO ", e[0], " ", (Time.get_ticks_usec() - t) / 6000, " ms")


## free kassenschlange [stufe der Kasse]: LAND. Voller Ansturm: Wo stehen die Leute? Keiner darf auf dem Steg oder im Wasser anstehen.
func kassenschlange() -> void:
	var pk: Park = main.park; var a := OS.get_cmdline_user_args(); main.hud.root.visible = false
	ParkMaker.clear(pk); ParkMaker.new(pk).make({"isle": Game.isle, "size": 3, "seed": 1003})
	pk.desk.level = int(a[2]) if a.size() > 2 else 2; pk.desk._apply(); pk.desk.use_tips(); Game.happiness = 80
	for b in pk.buildings: if b is Ride: b.level = 3
	var far := 0.0; var most := 0; var wet := 0
	for i in 60:
		sim(5)
		for l: Array in pk.desk.lines: for g: Guest in l:
			if g._in_slot: far = maxf(far, g.pos.z)
			if g._in_slot and g.pos.z > 86.0: wet += 1
		most = maxi(most, pk.desk.waiting())
		if i % 10 == 9: print("ANDRANG t%d Gäste %d von %d, Kasse %d (%d/%d), zurückgehalten %s, Reihen %s" % [i * 5 + 5, Game.guests, pk.crowd.wanted(), pk.desk.waiting(), pk.desk.lines[0].size(), pk.desk.lines[1].size(), pk.desk.full > 0.0, pk.desk._rows])
	print("ANDRANG längste Schlange ", most, ", hinterster bei z ", far, ", am Wasser ", wet, ", passen ", Desk._fits)
	Game.day = 0.3; main.world._update_day(); pk.crowd.draw()
	main.rig.jump(Vector3(0, 0, 49), 0.25, 0.75, 21.0); await shot("an_%s_1" % Game.isle, 6)
	main.rig.jump(Vector3(0, 0, 62), 0.1, 0.6, 44.0); await shot("an_%s_2" % Game.isle, 6)


## demo regal name,name,…: Modelle nebeneinander im Spiellicht, alle gleich groß gezeigt -> regal.png
func regal() -> void:
	for c in main.hud.get_children(): if c is CanvasItem: c.visible = false
	main.rig.set_process(false); main.set_process(false); Game.day = 0.3; main.world._update_day()
	var l: PackedStringArray = OS.get_cmdline_user_args()[2].split(","); var n := int(OS.get_environment("SPALTEN")) if OS.get_environment("SPALTEN") != "" else 6
	for i in l.size():
		var q := Catalog.mesh(l[i])
		if not q: print("fehlt ", l[i]); continue
		var b := q.get_aabb(); var s := 1.7 / maxf(b.size.y, maxf(b.size.x, b.size.z) * 0.9); var m := MeshInstance3D.new(); m.mesh = q; m.material_override = main.world.toy; add_child(m)
		m.scale = Vector3.ONE * s; m.rotation.y = 0.45; m.position = Vector3((i % n - (n - 1) * 0.5) * 2.0, 300.0 - (i / n) * 2.0, 0) - m.basis * (b.position + b.size * 0.5)
	var rows := ceili(l.size() / float(n)); var cam: Camera3D = main.rig.cam; cam.fov = 20.0; cam.global_position = Vector3(0, 300.0 - (rows - 1) + 1.2, maxf(rows * 2.1, n * 2.1 * 9.0 / 16.0) / (2.0 * tan(deg_to_rad(10.0)))); cam.look_at(Vector3(0, 300.0 - (rows - 1), 0)); await shot("regal", 5)


## demo lookwechsel: im Spiel vom Cartoon-Look zum klassischen und zurück, dazu die Einstellungen. lw_0..2, lw_e
func lookwechsel() -> void:
	var h: Hud = main.hud; main.rig.set_process(false); main.set_process(false); Game.day = 0.3; main.world._update_day()
	var cam: Camera3D = main.rig.cam; cam.fov = 45.0; cam.global_position = Vector3(16, 13, 34); cam.look_at(Vector3(-2, 1, 8))
	for i in 3:
		if i > 0: Look.choose(["", "klassisch", "cartoon"][i]); print("getauscht ", Look.dress()); main.park.restyle(); h.apply_quality()
		await shot("lw_%d" % i, 6)
	h.open_settings(); await shot("lw_e", 6); Look.choose("auto")


## free bahnform [wie viele]: dieselben Punkte mit der alten und der neuen Linie. Wie schnell kippt das Gleis, wie eng sind Kurven, schlägt die Strecke Kringel?
func bahnform() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); seed(3)
	var a := OS.get_cmdline_user_args(); var n := int(a[2]) if a.size() > 2 else 12; var all := {}
	var b: Coaster = pk.place("coaster", Vector2i(18, 20), 0, true)
	for i in n:
		var pts := []
		if i % 2 == 0: pts = CoasterTrack.magic(b)
		else:
			for k in randi_range(4, 10): pts.push_back({"p": CoasterTrack._clamp(b.position + Vector3(randf_range(-16, 16), randf_range(1.4, 14), randf_range(-24, -3))), "loop": randf() < 0.1})
		for old in [true, false]:
			var t := CoasterTrack.new("coaster"); t.old_line = old; t.build(b.global_transform, pts); var c := t.pos.size(); var roll := 0.0; var tight := 99.0; var curl := 0; var jump := 0.0; var steep := 0.0
			for q in range(1, c):
				var u0 := t.up[q - 1]; u0 = (u0 - t.tan_[q] * u0.dot(t.tan_[q])).normalized()
				if not t.in_loop[q] and not t.in_loop[q - 1]: roll = maxf(roll, rad_to_deg(u0.angle_to(t.up[q])) / t.pos[q].distance_to(t.pos[q - 1]))
				jump = maxf(jump, rad_to_deg(t.tan_[q].angle_to(t.tan_[q - 1]))); steep = maxf(steep, rad_to_deg(asin(clampf(-t.tan_[q].y, -1, 1))) if not t.in_loop[q] else 0.0)
				if q > 3 and not t.in_loop[q]: var x := Vector2(t.tan_[q - 2].x, t.tan_[q - 2].z); var y := Vector2(t.tan_[q].x, t.tan_[q].z); tight = minf(tight, 1.0 / maxf(0.01, absf(x.angle_to(y))))
				if q % 4 == 0 and not t.in_loop[q]:
					var w := 0.0
					for e in range(q, mini(q + 20, c - 1)): w += Vector2(t.tan_[e].x, t.tan_[e].z).angle_to(Vector2(t.tan_[e + 1].x, t.tan_[e + 1].z))
					if absf(w) > 4.6: curl += 1
			var k := ("magic " if i % 2 == 0 else "wild ") + ("alt" if old else "neu"); var l: Array = all.get(k, []); var off := 0.0
			for q in pts:
				var near := 99.0
				for x in t.pos: near = minf(near, x.distance_to(q.p))
				off = maxf(off, near)
			l.push_back([roll, tight, curl, jump, t.fun, t.length, off, steep]); all[k] = l
	for k in all:
		var l: Array = all[k]; var o := "%-10s" % k
		for j in 8:
			var v: Array = l.map(func(e): return float(e[j])); o += "  %s %.1f/%.1f/%.1f" % [["kippt°/m", "eng m", "Kringel", "Knick°", "Spaß", "Länge", "daneben", "steil"][j], v.min(), v.reduce(func(x, y): return x + y) / v.size(), v.max()]
		print(o)


func bahnform2() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); seed(3)
	var b: Coaster = pk.place("coaster", Vector2i(18, 20), 0, true)
	for i in 8:
		var pts := CoasterTrack.magic(b); var t := CoasterTrack.new("coaster").build(b.global_transform, pts); var c := t.pos.size(); var bad := []
		for q in range(1, c):
			var near := false
			for e in range(-4, 5): near = near or t.in_loop[(q + e + c) % c] == 1
			var k := rad_to_deg(t.tan_[q].angle_to(t.tan_[q - 1])); var u0 := t.up[q - 1]; u0 = (u0 - t.tan_[q] * u0.dot(t.tan_[q])).normalized(); var r := rad_to_deg(u0.angle_to(t.up[q])) / t.pos[q].distance_to(t.pos[q - 1])
			if k > 14.0 or r > 15.0: bad.push_back([q, t.seg[q], "L" if near else "-", snappedf(k, 1), snappedf(r, 1), snappedf(t.tan_[q].y, 0.01)])
		print("BAHN ", c, " letzte ", t.seg[c - 1], " ", bad)


## free bahnbild: gleiche Punkte, links die alte, rechts die neue Linie -> bb_<n>_<alt|neu>
func bahnbild() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); for c in main.hud.get_children(): if c is CanvasItem: c.visible = false
	main.rig.set_process(false); main.set_process(false); var cam: Camera3D = main.rig.cam; cam.fov = 45.0
	var b: Coaster = pk.place("coaster", Vector2i(18, 20), 0, true); var sets := [
		[[9, 9, -2, 0], [12, 4, -9, 0], [6, 7, -14, 0], [0, 1.4, -12, 1], [-7, 8, -15, 0], [-10, 2, -9, 0], [-6, 5, -6, 0], [-12, 3, -3, 0]],
		[[7, 11, -4, 0], [7, 2, -10, 0], [2, 8, -14, 0], [-3, 2, -9, 0], [-8, 10, -12, 0], [-9, 3, -17, 0], [-14, 6, -12, 0], [-12, 2, -4, 0]],
		[[10, 6, -5, 0], [10, 12, -9, 0], [8, 3, -12, 0], [3, 6, -9, 0], [-1, 6, -14, 0], [-4, 2, -8, 0], [-10, 7, -8, 0], [-10, 3, -3, 0]]]
	for i in sets.size():
		b.points = sets[i].map(func(q): return {"p": b.position + Vector3(q[0], q[1], q[2]), "loop": q[3] == 1})
		for old in [true, false]:
			var t := CoasterTrack.new("coaster"); t.old_line = old; t.build(b.global_transform, b.points); b.track = t; b._rail.mesh = t.mesh(); b._stand(); b.s = 30.0; b._place_train()
			cam.global_position = b.position + Vector3(4, 17, 15); cam.look_at(b.position + Vector3(-1, 3.5, -8)); await shot("bb_%d_%s" % [i, "alt" if old else "neu"], 4)


## free zaubertempo: Wie lange rechnet der Zauberstab, und eine einzelne Strecke?
func zaubertempo() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); seed(4)
	for id in ["coaster", "river", "mono"]:
		var b: Coaster = pk.place(id, Vector2i(18, 20), 0, true); var t := Time.get_ticks_msec(); var l := []
		for i in 8: var t0 := Time.get_ticks_msec(); b.points = CoasterTrack.magic(b); l.push_back(Time.get_ticks_msec() - t0)
		t = Time.get_ticks_usec(); for i in 20: CoasterTrack.new(id).build(b.global_transform, b.points)
		print(id, " Zauber ms ", l, "  eine Strecke ", (Time.get_ticks_usec() - t) / 20000.0, " ms"); t = Time.get_ticks_usec(); for i in 10: b.rebuild()
		print("   Umbau ", (Time.get_ticks_usec() - t) / 10000.0, " ms"); t = Time.get_ticks_usec(); for i in 10: b._gear_up()
		print("   davon Technik ", (Time.get_ticks_usec() - t) / 10000.0, " ms, Prüfung: "); t = Time.get_ticks_usec(); for i in 10: b.track.check(pk, b)
		print("   ", (Time.get_ticks_usec() - t) / 10000.0, " ms"); pk.remove(b, false)


## free riesenbahn [id …]: LAND. Strecke bis 42 m, hoch gemessen und von drei Seiten fotografiert -> rb_<id>_0..2
func riesenbahn() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); pk.set_land(3); for c in main.hud.get_children(): if c is CanvasItem: c.visible = false
	main.rig.set_process(false); main.set_process(false); var cam: Camera3D = main.rig.cam; cam.fov = 50.0
	for id: String in OS.get_cmdline_user_args().slice(2):
		var b: Coaster = pk.place(id, Vector2i(18, 28), 0, true)
		b.points = [[12, 14, -5, 0], [20, 32, -16, 0], [18, 42, -30, 0], [6, 22, -44, 0], [-4, 3, -40, 0], [-12, 2, -28, 1 if b.can_loop() else 0], [-22, 25, -14, 0], [-30, 12, -26, 0], [-24, 4, -38, 0], [-12, 16, -48, 0], [4, 5, -30, 0], [-4, 10, -18, 0], [-16, 3, -8, 0]].map(func(q): return {"p": Park.clamp_pos(b.position + Vector3(q[0], maxf(q[1], b.floor_y()), q[2])), "loop": q[3] == 1})
		var t0 := Time.get_ticks_usec(); b.rebuild(); var t := b.track
		print("RIESE ", id, " ms ", (Time.get_ticks_usec() - t0) / 1000, " Höhe ", snappedf(t.max_h, 0.1), " Länge ", int(t.length), " Tempo ", snappedf(t.max_v * 3.6, 1), " km/h rot ", t.bad_count, " Spaß ", int(t.fun), " Knick ", snappedf(t.kink, 0.1), " Preis ", t.cost(), " Dauer ", int(t.duration), " ", t.parts.map(func(p): return "%s %d/%d" % [p[0], p[1], p[2]]), " ", t.faults.map(func(p): return [p[0], int(p[1])]), " Stützen ", t.spots_for_posts.size())
		b.s = 70.0; b._place_train()
		if DisplayServer.get_name() == "headless": pk.remove(b, false); continue
		for v in [[Vector3(34, 26, 30), Vector3(-2, 15, -22)], [Vector3(-44, 12, 8), Vector3(-6, 14, -28)], [Vector3(8, 2.5, 6), Vector3(8, 16, -30)]]:
			cam.global_position = b.position + v[0]; cam.look_at(b.position + v[1]); await shot("rb_%s_%d" % [id, [Vector3(34, 26, 30), Vector3(-44, 12, 8), Vector3(8, 2.5, 6)].find(v[0])], 4)
		pk.remove(b, false)


## free hoch <Bahn …>: Türme und Riesenrad normal, doppelt und dreifach nebeneinander, in der Fahrt -> ho_<id>; dazu Speichern und Laden
func hoch() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); pk.set_land(3); for c in main.hud.get_children(): if c is CanvasItem: c.visible = false
	main.rig.set_process(false); main.set_process(false); Game.set_process(false); var cam: Camera3D = main.rig.cam; cam.fov = 42.0
	for id: String in OS.get_cmdline_user_args().slice(2):
		var l: Array = []; var t0 := Time.get_ticks_msec()
		for n in 3:
			var r := pk.place(id, Vector2i([8, 20, 33][n], 22), 0, true) as Ride; var no := Tall.blocked(r, n + 1); r.set_tall(n + 1); if n == 2 and OS.get_environment("MEGA") != "": r.set_level(3)
			l.push_back(r); print(id, " ", n + 1, " hoch ", r.def.h, " Spaß ", snappedf(r.joy(), 1), " Dauer ", r.duration, " Plätze ", r.seats.size(), " Preis nächste ", Tall.cost(r), " blockiert: ", no, " faire ", snappedf(Guest.fair_price(r), 1)); var top := 0.0
			r._start(); r.state = Ride.RUN; r.run_t = 0.0; var step := 0.0; var last := r.seat_transform(0).origin
			while r.run_t < r.duration: r.run_t += 0.05; r._run(0.05); var p := r.seat_transform(0).origin; step = maxf(step, p.distance_to(last) / 0.05); last = p; top = maxf(top, p.y)
			print("    Sitz bis ", snappedf(top, 0.1), " m, schnellste Bewegung ", snappedf(step, 0.1), " m/s"); r.run_t = 0.0; while r.run_t < r.duration * (0.48 if id != "ferris" else 0.3): r.run_t += 0.05; r._run(0.05)
			r.set_process(false)
		print("   ms ", Time.get_ticks_msec() - t0); var d: Dictionary = JSON.parse_string(JSON.stringify((l[2] as Ride).to_dict())); print("   gespeichert tall ", d.get("tall"), " Code ", Share.one((l[2] as Ride).to_dict(), 0))
		if DisplayServer.get_name() != "headless":
			cam.global_position = Vector3(2, 17, 78); cam.look_at(Vector3(2, 14, 6)); await shot("ho_" + id, 4)
		for r in l: pk.remove(r, false)


## free schnell: Rechenaufgaben, Schalter samt falscher und richtiger Antwort, und dieselben Bahnen ruhig und schnell. sn_*
func schnell() -> void:
	var h: Hud = main.hud; var pk: Park = main.park; Game.money = 90000000
	for k in 3:
		for i in 2000:
			var e := Brain.ask(k); var q: PackedStringArray = String(e[0]).split(" "); var x := int(q[0]); var y := int(q[2])
			if int(e[1]) != [x + y, x - y, x * y][k] or x < 10 or x > 99 or y > 99 or (k < 2 and y < 10) or int(e[1]) <= 0: print("SCHLECHT ", e)
		print("Aufgaben ", range(6).map(func(_i): return Brain.ask(k)))
	h.open_settings(); await shot("sn_einst", 5); h.close_settings(); await get_tree().process_frame; h.fast.ask(); await shot("sn_frage", 5)
	h.fast._text = "1"; h.fast._want = 99; h.fast._check(); print("nach falsch: ", Ride.wild); h.fast._text = str(h.fast._want); h.fast._check(); print("nach richtig: ", Ride.wild); h.fast.set_wild(false)
	ParkMaker.clear(pk); pk.set_land(3); main.rig.set_process(false); main.set_process(false)
	for w in [false, true]:
		Ride.wild = w; seed(2); print("== ", "schnell" if w else "ruhig")
		for id in ["frog", "hattower", "snowtower", "whale", "carousel", "cups", "train"]:
			var r := pk.place(id, Vector2i(20, 20), 0, true) as Ride; if Tall.fits(id): r.set_tall(3)
			r._start(); r.state = Ride.RUN; r.run_t = 0.0; var top := 0.0; var fall := 0.0; var last := r.seat_transform(0).origin; var real := 0.0
			while not r._finished() and real < 200.0: var d := 0.02 * r.pace(); r.run_t += d; r._run(d); real += 0.02; var p := r.seat_transform(0).origin; top = maxf(top, p.distance_to(last) / 0.02); fall = maxf(fall, (last.y - p.y) / 0.02); last = p
			print("   ", id, " ", snappedf(real, 1), " s, höchstens ", snappedf(top, 0.1), " m/s, hinunter ", snappedf(fall, 0.1), " m/s"); pk.remove(r, false)
		var b: Coaster = pk.place("eisdrache" if Game.isle == "snow" else "coaster", Vector2i(18, 28), 0, true)
		b.points = [[12, 14, -5, 0], [20, 32, -16, 0], [18, 42, -30, 0], [6, 22, -44, 0], [-4, 3, -40, 0], [-12, 2, -28, 1], [-22, 25, -14, 0], [-30, 12, -26, 0], [-24, 4, -38, 0], [-12, 16, -48, 0], [4, 5, -30, 0], [-4, 10, -18, 0], [-16, 3, -8, 0]].map(func(q): return {"p": Park.clamp_pos(b.position + Vector3(q[0], q[1], q[2])), "loop": q[3] == 1})
		b.rebuild(); b._start(); b.state = Ride.RUN; b.run_t = 0.0; var t := 0.0; var fast := 0.0; var s0 := b.s
		while not b._finished() and t < 200.0: var d := 0.02 * b.pace(); b.run_t += d; b._run(d); t += 0.02; fast = maxf(fast, (b.s - s0) / 0.02) if b.s > s0 else fast; s0 = b.s
		print("   Riesenachterbahn ", snappedf(t, 1), " s, höchstens ", snappedf(fast * 3.6, 1), " km/h, Spaß ", int(b.fun)); pk.remove(b, false)
	Ride.wild = false


## free hochpark: Türme und Riesenrad im Betrieb, Tempo mitten in der Fahrt umschalten, speichern und laden, Dialog, sechs Höhenstufen. hp_*
func hochpark() -> void:
	var h: Hud = main.hud; var pk: Park = main.park; Game.money = 90000000; Game.mode = "free"
	ParkMaker.clear(pk); ParkMaker.new(pk).make({"isle": Game.isle, "size": 3, "seed": 1003})
	var ids: Array = []
	for id in ["ferris", "frog", "giraffe"]:
		for b in pk.buildings: if b.id == id and b is Ride and Tall.blocked(b as Ride, 2) == "": (b as Ride).set_tall(2); ids.push_back(id); if Tall.blocked(b as Ride, 3) == "": (b as Ride).set_tall(3)
		if not id in ids: print(id, " gebaut ", spot(id))
		for b in pk.buildings: if b.id == id and (b as Ride).tall == 1: (b as Ride).set_tall(3)
	var show := func() -> Array: return pk.buildings.filter(func(b): return b is Ride and (b as Ride).tall > 1).map(func(r): return [r.id, r.tall, snappedf(r.def.h, 0.1), r.seats.size(), r.state, r.riders.size()])
	print("hoch: ", show.call()); sim(60); print("nach 60 s ", show.call())
	h.fast.set_wild(true); sim(90); print("schnell ", show.call(), " Gäste ", pk.crowd.list.size(), " zufrieden ", int(Game.happiness)); h.fast.set_wild(false); sim(20); h.fast.set_wild(true); sim(30)
	var bad := 0
	for g: Guest in pk.crowd.list: if not g.pos.is_finite() or g.pos.y > 60.0 or g.pos.y < -8.0: bad += 1
	print("Gäste an unmöglicher Stelle: ", bad)
	var c: Coaster = null
	for b in pk.buildings: if b is Coaster: c = b
	if c: print("Bahn ", c.id, " ", int(c.track.top_v * 3.6), " km/h")
	var a: Dictionary = JSON.parse_string(JSON.stringify(pk.to_dict())); var was: Array = show.call()
	ParkMaker.clear(pk); pk.from_dict(a); print("geladen gleich: ", was.map(func(x): return x.slice(0, 4)) == show.call().map(func(x): return x.slice(0, 4)), " ", show.call()); sim(20)
	Ride.wild = false
	for b in pk.buildings: if b.id == "frog": (b as Ride).set_tall(1); main.rig.jump(b.position, 0.4, 0.4, 24.0); h.show_building(b); await shot("hp_karte", 6); h._ask_taller(b as Ride); await shot("hp_frage", 6); break
	ParkMaker.clear(pk); var t: BuildTools = main.tools; h._close_day(); for q in h.get_children(): pass
	var n := pk.place("coaster", Vector2i(18, 28), 0, true) as Coaster; t.edit_track(n); t.pen.level = 5; t.track_magic(); t.pen.mode = "draw"; h.track.refresh(); await get_tree().create_timer(0.6).timeout; await shot("hp_bau", 6)


## free hochbau: nur das Baufenster mit den sechs Höhenstufen. hb_*
func hochbau() -> void:
	var h: Hud = main.hud; var pk: Park = main.park; Game.money = 90000000; Game.mode = "free"; var t: BuildTools = main.tools; h._close_day()
	var n := pk.place("coaster", Vector2i(18, 28), 0, true) as Coaster; t.edit_track(n); t.pen.level = 5; h.track.refresh(); await get_tree().create_timer(0.8).timeout; await shot("hb_1", 6)
	t.track_magic(); t.pen.mode = "draw"; h.track.refresh(); await get_tree().create_timer(0.8).timeout; await shot("hb_2", 6)


## free tempourteil: Zauberstrecken in beiden Tempos. Das Urteil muss gleich bleiben, und nichts darf haken.
func tempourteil() -> void:
	var pk: Park = main.park; ParkMaker.clear(pk); pk.set_land(3); Game.money = 90000000
	for id in ["coaster", "coaster", "river", "mono"]:
		var c := pk.place(id, Vector2i(18, 28), 0, true) as Coaster; c.points = CoasterTrack.magic(c); var l: Array = []
		for w in [false, true]:
			Ride.wild = w; c.rebuild(); c._start(); c.state = Ride.RUN; c.run_t = 0.0; var t := 0.0
			while not c._finished() and t < 300.0: var d := 0.02 * c.pace(); c.run_t += d; c._run(d); t += 0.02
			var g := 0.0; for i in range(1, c.track.up.size() - 1): g = maxf(g, rad_to_deg(c.track.up[i].angle_to(c.track.up[i - 1])))
			l.push_back([int(c.track.fun), c.track.bad_count, int(c.track.top_v * 3.6), int(c.track.duration), snappedf(t, 1), snappedf(g, 1), c.track.drops])
		print(id, " [Spaß, rot, km/h, Dauer, gefahren, Grad je Schritt, Abfahrten] ", l); pk.remove(c, false)
	Ride.wild = false


## free mitrasen: Mitfahrt auf der Riesenachterbahn im schnellen Modus: Bildwinkel, Ruckeln, Bild oben, im Fall und im Looping. mr_*
func mitrasen() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); pk.set_land(3); Ride.wild = true; main.hud.root.visible = false
	var b: Coaster = pk.place("coaster", Vector2i(18, 28), 0, true)
	b.points = [[12, 14, -5, 0], [20, 32, -16, 0], [18, 42, -30, 0], [6, 22, -44, 0], [-4, 3, -40, 0], [-12, 2, -28, 1], [-22, 25, -14, 0], [-30, 12, -26, 0], [-24, 4, -38, 0], [-12, 16, -48, 0], [4, 5, -30, 0], [-4, 10, -18, 0], [-16, 3, -8, 0]].map(func(q): return {"p": Park.clamp_pos(b.position + Vector3(q[0], q[1], q[2])), "loop": q[3] == 1})
	b.rebuild(); main.set_process(false); Game.set_process(false); var rig: CamRig = main.rig; rig.start_ride(b); rig.set_process(false); b._start(); b.state = Ride.RUN; b.run_t = 0.0
	var t := 0.0; var wide := 0.0; var turn := 0.0; var far := 0.0; var old := Basis.IDENTITY; var made := {}
	while not b._finished() and t < 120.0:
		var d := 1.0 / 60.0; b.run_t += d * b.pace(); b._run(d * b.pace()); Game.gtime += d; rig._process(d); t += d
		var q: Basis = rig.cam.global_basis.orthonormalized(); var now_t := rad_to_deg(old.get_rotation_quaternion().angle_to(q.get_rotation_quaternion())); old = q
		if t > 2.0: turn = maxf(turn, now_t)
		if t > 2.0 and now_t > 6.0: print("   dreht ", snappedf(now_t, 1), " bei ", snappedf(t, 0.1), " s, Looping ", b.track.in_loop[int(b.s / b.track.length * b.track.pos.size()) % b.track.pos.size()])
		var gone := rig.cam.global_position.distance_to(b.eye_seat(rig.seat).origin); if t > 2.0: far = maxf(far, gone)
		wide = maxf(wide, rig.cam.fov); var i := int(b.s / b.track.length * b.track.pos.size()) % b.track.pos.size()
		if DisplayServer.get_name() == "headless": continue
		if not made.has("oben") and b.track.pos[i].y > 40.5: made.oben = 1; await shot("mr_oben", 2)
		if made.has("oben") and not made.has("fall") and b.track.pos[i].y < 22.0: made.fall = 1; await shot("mr_fall", 2)
		if not made.has("loop") and b.track.in_loop[i] == 1 and b.track.up[i].y < -0.3: made.loop = 1; await shot("mr_loop", 2)
	print("Fahrt ", snappedf(t, 1), " s, Bildwinkel bis ", snappedf(wide, 0.1), ", stärkste Drehung je Bild ", snappedf(turn, 0.1), " Grad, Kamera vom Sitz weg bis ", snappedf(far, 0.1), " m")


## free hochcode: Parkcode mit hohen Türmen und Himmelsbahn hin und zurück, und Übelkeit und Verschleiß in beiden Tempos
func hochcode() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); pk.set_land(3); road(1, 30, 38, 30)
	for e in [["ferris", 4], ["frog", 14], ["giraffe", 24]]: var r := pk.place(e[0], Vector2i(e[1], 24), 0, true) as Ride; if r: r.set_tall(3)
	var b: Coaster = pk.place("coaster", Vector2i(18, 32), 0, true)
	b.points = [[12, 14, -5], [20, 42, -16], [6, 22, -30], [-12, 2, -28], [-22, 25, -14]].map(func(q): return {"p": Park.clamp_pos(b.position + Vector3(q[0], q[1], q[2])), "loop": false}); b.rebuild(); b.finished_track = true
	var show := func() -> Array: return pk.buildings.filter(func(x): return x is Ride).map(func(r): return [r.id, r.tall, snappedf(r.def.h, 0.1)] + ([int(r.track.max_h)] if r is Coaster else []))
	var was: Array = show.call(); var code := Share.from_save(JSON.parse_string(JSON.stringify({"park": pk.to_dict(), "isle": Game.isle, "mode": "free", "game": Game.to_dict()})))
	print("Code ", code.length(), " ", was); var d := Share.read(code); print("gelesen ", not d.is_empty()); ParkMaker.clear(pk)
	if not d.is_empty(): Share.build(pk, d); print("gebaut ", show.call())


## free fahrklang [Abstand]: Was hört man von jeder Bahn? Lautstärke der Fahrgeräusche neben der Bahn, aus der Höhe und beim Mitfahren
func fahrklang() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); pk.set_land(4); Sfx.start(); main.set_process(false); main.rig.set_process(false); Sfx.set_process(false); Game.set_process(false)
	var ids: Array = Catalog.ITEMS.keys().filter(func(i): return Catalog.item(i).get("cat", "") == "ride" and not Catalog.item(i).has("style") or i in ["coaster", "holzwurm", "river", "mono", "skorpion"])
	var silent := []; var t0 := 0.0
	for id: String in ids:
		var r := pk.place(id, Vector2i(18, 22), 0, true) as Ride
		if r == null: print("geht nicht ", id); continue
		if r is Coaster: (r as Coaster).points = CoasterTrack.magic(r); (r as Coaster).rebuild(); (r as Coaster).finished_track = true
		var out := []
		for view in [[14.0, 9.0], [34.0, 6.0], [0.0, 0.0]]:
			Sfx.aboard = r if view[0] == 0.0 else null; Sfx.reach = maxf(14.0, view[0]); Sfx.listener = r.position + Vector3(0, 0, view[1]); r._start(); r.state = Ride.RUN; r.run_t = 0.0; var sum := 0.0; var top := 0.0; var n := 0
			while not r._finished() and n < 1200:
				var d := 0.05 * r.pace(); r.run_t += d; r._run(d); r._voices(0.05); r._engine(0.05); Sfx._now += 0.05
				var v := 0.0; for w in Sfx._want.values(): v += w[1] * w[1]
				v = sqrt(v); sum += v; top = maxf(top, v); n += 1; Sfx._engines(0.05, true)
			out.push_back("%.2f/%.2f" % [sum / maxi(1, n), top]); if sum / maxi(1, n) < 0.05: silent.push_back([id, view[0]])
		print(id.rpad(12), " ", " ".join(out), "  ", RideSounds.hum(id, r.def.group, r.kind_of_sound()).map(func(e): return e[0])); r.state = Ride.LOAD; pk.remove(r, false); await get_tree().process_frame
	print("zu leise: ", silent)


## Umriss aller Netze unter n in Weltmaß, ohne Teilchen
func _box_of(n: Node, skip: Array = []) -> AABB:
	var o := AABB(); var first := true
	var l: Array = [n]
	while not l.is_empty():
		var x: Node = l.pop_back()
		if x in skip or x is Node3D and not (x as Node3D).visible: continue
		l.append_array(x.get_children())
		if x is MeshInstance3D and (x as MeshInstance3D).mesh:
			var b: AABB = (x as MeshInstance3D).global_transform * (x as MeshInstance3D).mesh.get_aabb(); o = b if first else o.merge(b); first = false
	return o


## free freiraum: Ragen Bauten über ihre angegebene Höhe oder Grundfläche hinaus (auch in Bewegung)? Und wie groß sind die Wagen?
func freiraum() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); pk.set_land(4); main.set_process(false); Game.set_process(false)
	for st in ["coaster", "mono", "river"] + CoasterTypes.T.keys():
		var c: Coaster = null
		for id in Catalog.ITEMS: if Catalog.item(id).get("style", "") == st: c = pk.place(id, Vector2i(18, 22), 0, true) as Coaster
		if c == null: continue
		var w := 0.0; var top := 0.0; var low := 0.0; var ln := 0.0
		for i in c._train.size():
			c._train[i].global_transform = Transform3D.IDENTITY; var b := _box_of(c._train[i]); w = maxf(w, maxf(b.end.x, -b.position.x)); top = maxf(top, b.end.y); low = minf(low, b.position.y); ln = maxf(ln, maxf(b.end.z, -b.position.z))
		var seat := 0.0; for s in c.seats: seat = maxf(seat, s.global_position.y)
		print("WAGEN ", st.rpad(12), " halb ", snappedf(w, 0.01), " oben ", snappedf(top, 0.01), " Sitz ", snappedf(seat, 0.01), " unten ", snappedf(low, 0.01), " lang ", snappedf(ln, 0.01), " drop ", CoasterTrack.new(st).drop, " Bahnhof ", snappedf(_box_of(c, c._train + [c._rail]).end.y, 0.1), "/", c.def.h); pk.remove(c, false)
	for id: String in Catalog.ITEMS:
		var d := Catalog.item(id); if d.has("style") or not d.has("w"): continue
		if pk.can_place(id, Vector2i(18, 22), 0) != "" and d.get("cat", "") != "ride" : continue
		var b := pk.place(id, Vector2i(18, 22), 0, true); if b == null: continue
		for lev in ([1, 3] if b is Ride else [1]):
			if b is Ride: (b as Ride).set_level(lev)
			var o := _box_of(b)
			if b is Ride: 
				var r := b as Ride; r._start(); r.state = Ride.RUN; r.run_t = 0.0; var n := 0
				while not r._finished() and n < 400: r.run_t += 0.1; r._run(0.1); n += 1; o = o.merge(_box_of(b)) if n % 3 == 0 else o
				r.state = Ride.LOAD
			var hx := float(b.size.x) * 0.5; var hz := float(b.size.y) * 0.5; var over := maxf(maxf(o.end.x - b.position.x - hx, b.position.x - o.position.x - hx), maxf(o.end.z - b.position.z - hz, b.position.z - o.position.z - hz))
			if o.end.y > float(b.def.h) + 0.35 or over > 0.45: print("RAGT ", id, " Stufe ", lev, " hoch ", snappedf(o.end.y, 0.1), " statt ", b.def.h, " seitlich +", snappedf(over, 0.1))
		pk.remove(b, false)


var _pts := {}
func _points_of(m: Mesh) -> PackedVector3Array:
	if _pts.has(m): return _pts[m]
	var got := {}; var f := m.get_faces()
	for i in range(0, f.size(), 3):
		var a := f[i]; var b := f[i + 1]; var c := f[i + 2]; var n := clampi(ceili(maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a))) / 0.45), 1, 60)
		for u in n + 1: for v in n + 1 - u:
			var p := a + (b - a) * u / n + (c - a) * v / n; var k := Vector3i((p / 0.35).round())
			if not got.has(k) or got[k].y < p.y: got[k] = p
	_pts[m] = PackedVector3Array(got.values()); return _pts[m]


## free umrisse: misst, wie hoch jeder Bau auf jedem Quadratmeter ragt, und schreibt assets/umrisse.res
func umrisse() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); pk.set_land(4); main.set_process(false); Game.set_process(false); main.rig.set_process(false)
	var out := Bulk.new(); var o0 := Vector2i(18, 22)
	for id: String in Catalog.ITEMS:
		var d := Catalog.item(id); if not d.has("w"): continue
		var b := pk.place(id, o0, 0, true); if b == null or not is_instance_valid(b): print("fehlt ", id); continue
		var talls := 3 if Tall.fits(id) else 1; await get_tree().process_frame
		for tl in range(1, talls + 1):
			if tl > 1: (b as Ride).set_tall(tl)
			var h := {}; var skip: Array = []
			if b is Coaster: skip = (b as Coaster)._train + [(b as Coaster)._rail]
			for lev in ([1, 2, 3] if b is Ride else [1]):
				if b is Ride and lev > 1: (b as Ride).set_level(lev)
				var old := {}; var r := b as Ride; var n := 0
				if r and not b is Coaster: r._start(); r.state = Ride.RUN; r.run_t = 0.0
				while true:
					var l: Array = [b]
					while not l.is_empty():
						var x: Node = l.pop_back()
						if x in skip or x is Node3D and not (x as Node3D).visible: continue
						l.append_array(x.get_children())
						if x is MeshInstance3D and (x as MeshInstance3D).mesh:
							var t: Transform3D = (x as MeshInstance3D).global_transform
							if old.get(x) == t: continue
							old[x] = t
							for p in _points_of((x as MeshInstance3D).mesh):
								var q: Vector3 = t * p - b.position; var k := Vector2i(floori(q.x), floori(q.z)); if q.y > h.get(k, 0.25): h[k] = q.y
					n += 1
					if r == null or b is Coaster or r._finished() or n > 260: break
					var dt := r.duration / 130.0 if lev == 1 else r.duration / 60.0; r.run_t += dt; r._run(dt)
				if r: r.state = Ride.LOAD
			if h.is_empty() and ResourceLoader.exists("res://assets/meshes/deco_%s.res" % id):      # Deko wird gesammelt gezeichnet
				for p in _points_of(Catalog.mesh("deco_" + id)): var k := Vector2i(floori(p.x), floori(p.z)); if p.y > h.get(k, 0.25): h[k] = p.y
			if b is Ride: (b as Ride).set_level(1)
			var ex := 1; var ez := 1
			for k: Vector2i in h: ex = maxi(ex, maxi(k.x + 1, -k.x)); ez = maxi(ez, maxi(k.y + 1, -k.y))
			ex = mini(ex, 14); ez = mini(ez, 14); var by := PackedByteArray(); by.resize(ex * ez * 4); var top := 0.0
			for k: Vector2i in h: if absi(k.x) <= ex and absi(k.y) <= ez and k.x < ex and k.y < ez: by[(k.y + ez) * ex * 2 + k.x + ex] = clampi(ceili(h[k] * 5.0), 1, 255); top = maxf(top, h[k])
			out.w[id if talls == 1 else "%s/%d" % [id, tl]] = [ex * 2, ez * 2, by]
			print("UMRISS ", id, " ", tl, " ", ex * 2, "x", ez * 2, " Grund ", b.size * 2, " hoch ", snappedf(top, 0.1), " statt ", b.def.h)
		pk.remove(b, false)
	# Wagen: [halbe Breite, unten, oben], gemessen von der Schiene. Oben zählt auch, wer drinsitzt und die Arme hebt, und die Kamera beim Mitfahren
	for id: String in Catalog.ITEMS:
		var d := Catalog.item(id); var st: String = d.get("style", "ext_" + id)
		if out.cars.has(st) or not d.has("style") and not TrackExtra.fits(id): continue
		var r := pk.place(id, o0, 0, true) as Ride; await get_tree().process_frame; var l: Array = (r as Coaster)._train if r is Coaster else (r as PathRide)._cars
		var wide := 0.0; var low := -0.5; var hi := 0.0
		for c: Node3D in l:
			c.global_transform = Transform3D.IDENTITY; var q := _box_of(c); wide = maxf(wide, maxf(q.end.x, -q.position.x)); hi = maxf(hi, q.end.y); low = minf(low, q.position.y)
		for x in r.seats: hi = maxf(hi, x.global_position.y + 1.45)
		if CoasterTrack.new(st).drop == 0.0: hi = maxf(hi, r.cam_off.y + 0.3)
		else: hi = 0.6; wide += 0.3
		for e: Array in Coaster.skin_for(st).get("look", {}).get("rib", []): for q: Array in e[3]: wide = maxf(wide, absf(q[0])); low = minf(low, q[1])
		out.cars[st] = [minf(wide, 1.7), low, hi]; print("WAGEN ", st, " ", out.cars[st]); pk.remove(r, false)
	print("gespeichert ", ResourceSaver.save(out, "res://assets/umrisse.res", ResourceSaver.FLAG_COMPRESS), " ", out.w.size())


## free durchfahrt [Zahl]: Fertige Parks samt Achterbahnen abfahren und mit Strahlen durch den Zug messen, ob dort irgendein Netz im Weg ist. Env LAND, BILD
func durchfahrt() -> void:
	var pk: Park = main.park; var a := OS.get_cmdline_user_args(); Game.money = 90000000; main.hud.root.visible = false; var all := 0; var bad := 0; main.set_process(false)
	for k in range(int(a[3]) if a.size() > 3 else 0, int(a[2]) if a.size() > 2 else 2):
		ParkMaker.clear(pk); ParkMaker.new(pk).make({"isle": Game.isle, "size": 3, "seed": 1003 + k * 7})
		# dazu zwei eigene Bahnen mit dem Zauberstab, kreuz und quer, und ein paar hoch gebaute Türme
		for b in pk.buildings: if b is Ride and Tall.fits(b.id) and Tall.blocked(b, 2) == "": (b as Ride).set_tall(2)
		for b in pk.buildings: if b is Ride and not b is Coaster: (b as Ride).set_level(3)
		for n in 2: spot("coaster" if n == 0 else "holzwurm")
		for b in pk.buildings: if b is Coaster and not (b as Coaster).finished_track: var c := b as Coaster; c.points = CoasterTrack.magic(c); c.rebuild(); c.finished_track = c.track.bad_count == 0; print("   neu ", b.id, " rot ", c.track.bad_count); pk.update_low(c)
		for i in 30: await get_tree().process_frame
		var boxes := []; var l: Array = [pk]
		while not l.is_empty():
			var x: Node = l.pop_back()
			if x is Node3D and not (x as Node3D).visible or x is Crowd: continue
			l.append_array(x.get_children())
			if x is MeshInstance3D and (x as MeshInstance3D).mesh: boxes.push_back([(x as MeshInstance3D).global_transform * (x as MeshInstance3D).mesh.get_aabb(), (x as MeshInstance3D).global_transform, (x as MeshInstance3D).mesh, x])
			elif x is MultiMeshInstance3D and (x as MultiMeshInstance3D).multimesh and (x as MultiMeshInstance3D).multimesh.mesh:
				var mm := (x as MultiMeshInstance3D).multimesh
				for i in (mm.instance_count if mm.visible_instance_count < 0 else mm.visible_instance_count): var t: Transform3D = (x as MultiMeshInstance3D).global_transform * mm.get_instance_transform(i); boxes.push_back([t * mm.mesh.get_aabb(), t, mm.mesh, x])
		var tri := {}
		for c: Coaster in pk.tracks():
			if not c.finished_track: continue
			var t := c.track; var car := Bulk.car(c.style()); var hits := {}; var cnt := t.pos.size(); var own := []; var w: float = float(car[0]) * 0.85
			for n in c._train: own.append_array(n.find_children("*", "MeshInstance3D", true, false))
			var st := t.station() + 9
			var near: Array = boxes.filter(func(e): return e[0].intersects(t.box().grow(1.0)) and not e[3] in own)
			for i in range(st, cnt - 10):
				var side := t.tan_[i].cross(t.up[i]); var j := (i + 1) % cnt; var s2 := t.tan_[j].cross(t.up[j]); var lo: float = float(car[1]) + 0.55 if t.drop > 0.0 else 0.35; var hi: float = float(car[2]) - (0.9 if t.drop > 0.0 else 0.1)
				var segs := []
				for g: float in [-w, 0.0, w]: for h: float in [lo, (lo + hi) * 0.5, hi]: segs.push_back([t.pos[i] + side * g + t.up[i] * h, t.pos[j] + s2 * g + t.up[j] * h])
				segs.push_back([t.pos[i] + side * -w + t.up[i] * lo, t.pos[i] + side * w + t.up[i] * hi]); segs.push_back([t.pos[i] + side * w + t.up[i] * lo, t.pos[i] + side * -w + t.up[i] * hi])
				var bb := AABB(segs[0][0], Vector3.ZERO); for e in segs: bb = bb.expand(e[0]).expand(e[1])
				for e in near:
					if not (e[0] as AABB).intersects(bb): continue
					if not tri.has(e[2]): tri[e[2]] = (e[2] as Mesh).generate_triangle_mesh()
					if tri[e[2]] == null: continue
					var inv: Transform3D = (e[1] as Transform3D).affine_inverse()
					for sg in segs:
						if not (tri[e[2]] as TriangleMesh).intersect_segment(inv * (sg[0] as Vector3), inv * (sg[1] as Vector3)).is_empty():
							var who: Node = e[3]; while who and not who is Building and who.get_parent() != pk: who = who.get_parent()
							var nm := str((who as Building).id) + ("*" if who == c else "") + " " + ((e[2] as Mesh).resource_path.get_file() if (e[2] as Mesh).resource_path != "" else "Gleis" if c._rail == e[3] else "Technik" if e[3].get_parent() is TrackGear else str(e[3].name)) + str(c.to_local(inv.affine_inverse() * ((tri[e[2]] as TriangleMesh).intersect_segment(inv * (sg[0] as Vector3), inv * (sg[1] as Vector3)).position as Vector3)).snappedf(0.1)) if who is Building else str(who.name if who else "?") + ":" + (e[2] as Mesh).resource_path.get_file()
							if not hits.has(nm): hits[nm] = []
							hits[nm].push_back(i); break
			all += 1; if not hits.is_empty(): bad += 1
			print("PARK ", k, " ", c.id, " ", "Anbau" if c is TrackExtra else "", " rot ", t.bad_count, " Länge ", int(t.length), " Treffer ", hits.keys().map(func(q): return "%s ×%d (%d)" % [q, hits[q].size(), hits[q][0]]))
			if not hits.is_empty() and OS.get_environment("BILD") != "" and DisplayServer.get_name() != "headless":
				var i0: int = hits.values()[0][0]; main.rig.set_process(false); var cam: Camera3D = main.rig.cam; cam.fov = 60; cam.global_position = t.pos[i0] - t.tan_[i0] * 5.0 + Vector3(0, 2.5, 0) + t.tan_[i0].cross(Vector3.UP) * 2.0; cam.look_at(t.pos[i0] + Vector3.UP); await shot("df_%d_%s" % [k, c.id], 4)
	print("Bahnen ", all, " mit Treffern ", bad)


## free zauberrot: Woran scheitern Zauberentwürfe auf leerer Wiese?
func zauberrot() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); pk.set_land(3); seed(4)
	for id in ["coaster", "skorpion", "pegasus", "schwalbe"]:
		var b: Coaster = pk.place(id, Vector2i(18, 20), 0, true); var n := 0; var funs := []; var why := {}; var t0 := Time.get_ticks_msec(); var kink := 0
		for k in 6:
			b.points = CoasterTrack.magic(b); b.rebuild(); funs.push_back(int(b.fun)); if b.track.bad_count > 0: n += 1
			for i in b.track.pos.size(): if b.track.bad[i]: var s := "loop" if b.track.in_loop[i] else "seg%d/%d" % [b.track.seg[i], b.points.size()]; why[s] = why.get(s, 0) + 1
		print(id, " rot bei ", n, "/6 ", why, " ms je ", (Time.get_ticks_msec() - t0) / 6, " Spaß ", funs, " Loopings ", b.track.loops); pk.remove(b, false)


## free altlast: Ein alter Spielstand mit zwei Bahnen, die durcheinander und durch ein Gebäude fahren. Nach dem Laden muss alles frei sein.
func altlast() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); pk.set_land(3); road(1, 38, 38, 38); var l: Array = []
	for e in [["coaster", 16, 30], ["holzwurm", 16, 18]]:
		var c := pk.place(e[0], Vector2i(e[1], e[2]), 0, true) as Coaster; l.push_back(c)
		c.points = [[14, 8, -6], [14, 10, -16], [4, 5, -20], [-8, 7, -18], [-16, 4, -8]].map(func(q): return {"p": Park.clamp_pos(c.position + Vector3(q[0], q[1], q[2] + (8 if e[0] == "holzwurm" else 0))), "loop": false}); c.rebuild(); c.finished_track = true; pk.update_low(c)
	var tw := pk.place("frog", Vector2i(24, 22), 0, true); print("Turm ", tw != null)
	for c in l: c.track.check(pk, c); print(c.id, " vorher rot ", c.track.bad_count, " Meter ", int(c.track.length))
	var d: Dictionary = JSON.parse_string(JSON.stringify(pk.to_dict())); ParkMaker.clear(pk); var t0 := Time.get_ticks_msec(); pk.from_dict(d); print("geladen in ms ", Time.get_ticks_msec() - t0)
	for c in pk.tracks(): c.track.check(pk, c); print(c.id, " nachher rot ", c.track.bad_count, " Meter ", int(c.track.length), " alt ", c.old_line, " offen ", c.rest_price(), " hoch ", snappedf(c.track.max_h, 0.1))
	for i in 5: await get_tree().process_frame
	print("Stützen ", pk.tracks().map(func(c): return c.track.spots_for_posts.size()), " Warteschlange ", pk._posts.size())


## free werimweg <x> <y> <r>: Zauberstab im Startpark, woran hängt es?
func werimweg() -> void:
	var a := OS.get_cmdline_user_args(); var pk: Park = main.park; Game.money = 90000000
	var c := pk.place("coaster", Vector2i(int(a[2]), int(a[3])), int(a[4]), true) as Coaster; print("Bau ", pk.buildings.size())
	for k in 4:
		c.points = CoasterTrack.magic(c); c.rebuild(); print(" rot ", c.track.bad_count, " von ", c.track.pos.size()); var d: Dictionary = c.track.get("dbg") if c.track.get("dbg") is Dictionary else {}
		for x in d: print("    ", x, " ", (d[x] as Array).slice(0, 6))


## free werimweg2 <id…>: dasselbe für Zusatzstrecken
func werimweg2() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); pk.set_land(3); road(-8, 30, 47, 30)
	for id: String in OS.get_cmdline_user_args().slice(2):
		var r := pk.place(id, Vector2i(16, 24), 0, true) as PathRide; var e := r.own_track(); main.tools.edit_track(e)
		for k in 3:
			e.points = CoasterTrack.magic(e); e.rebuild(); print(id, " rot ", e.track.bad_count, " von ", e.track.pos.size(), " Halt ", e.track.station()); var d: Dictionary = e.track.get("dbg") if e.track.get("dbg") is Dictionary else {}
			for x in d: print("    ", x, " ", (d[x] as Array).slice(0, 5))
		pk.remove(r, false)


## free physik: Tempo entlang der Riesenachterbahn: Höhe, Tempo, Antrieb, in beiden Einstellungen
func physik() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); pk.set_land(3); seed(3)
	for id in ["coaster", "riese", "river"]:
		var b: Coaster = pk.place("coaster" if id == "riese" else id, Vector2i(18, 28), 0, true)
		b.points = CoasterTrack.magic(b) if id != "riese" else [[12, 14, -5, 0], [20, 32, -16, 0], [18, 42, -30, 0], [6, 22, -44, 0], [-4, 3, -40, 0], [-12, 2, -28, 1], [-22, 25, -14, 0], [-30, 12, -26, 0], [-24, 4, -38, 0], [-12, 16, -48, 0], [4, 5, -30, 0], [-4, 10, -18, 0], [-16, 3, -8, 0]].map(func(q): return {"p": Park.clamp_pos(b.position + Vector3(q[0], q[1], q[2])), "loop": q[3] == 1})
		for w in [false, true]:
			Ride.wild = w; b.rebuild(); var t := b.track; var o := ""; var jump := 0.0
			for i in range(1, t.vel.size()): jump = maxf(jump, absf(t.vel[i] * t.vel[i] - t.vel[i - 1] * t.vel[i - 1]) / (2.0 * t.length / t.pos.size()))
			for i in range(0, t.pos.size(), maxi(1, t.pos.size() / 30)): o += "%d:%d%s " % [int(t.pos[i].y), int(t.vel[i] * 3.6), ["", "K", "B", "r", "x"][t.lift[i]]]
			print(id, " ", "schnell" if w else "ruhig", " Spaß ", int(t.fun), " Dauer ", int(t.duration), " s, bis ", int(t.top_v * 3.6), " km/h, stärkste Beschleunigung ", snappedf(jump, 0.1), " m/s²\n   Höhe:km/h ", o)
		Ride.wild = false; pk.remove(b, false)


## free technik <id…>: Lifthügel, Motorhaus, Antriebsräder und Bremsen aus der Nähe und beim Mitfahren. te_*
func technik() -> void:
	var pk: Park = main.park; Game.money = 90000000; ParkMaker.clear(pk); pk.set_land(3); main.hud.root.visible = false; main.rig.set_process(false); main.set_process(false); var cam: Camera3D = main.rig.cam; cam.fov = 50.0
	for id: String in OS.get_cmdline_user_args().slice(2):
		var b: Coaster = pk.place(id, Vector2i(18, 28), 0, true)
		b.points = [[12, 12, -5, 0], [18, 18, -16, 0], [6, 9, -26, 0], [-4, 3, -24, 0], [-12, 4, -20, 1 if b.can_loop() else 0], [-22, 12, -14, 0], [-16, 4, -6, 0]].map(func(q): return {"p": Park.clamp_pos(b.position + Vector3(q[0], maxf(q[1], b.floor_y()), q[2])), "loop": q[3] == 1}); b.rebuild(); b.finished_track = true
		var t := b.track; var at := {}; for i in t.pos.size(): if t.lift[i] > 0 and not at.has(t.lift[i]): at[t.lift[i]] = i
		var last := 0; for i in t.pos.size(): if t.lift[i] == 1 and i < (at.get(1, 0) as int) + 80: last = i
		print(id, " rot ", t.bad_count, " Stellen ", at, " Kette bis ", last, " Dreiecke ", b._gear._fix.mesh.get_faces().size() / 3, " Glieder ", b._gear._chain.multimesh.instance_count if b._gear._chain.multimesh else 0); b._gear.turn(0.03, 3.0)
		for e in [["fuss", at.get(1, 30), 6.0], ["haus", last, 5.0], ["rad", at.get(2, at.get(3, 40)), 5.0], ["bremse", at.get(4, t.pos.size() - 12), 5.0]]:
			var i: int = e[1]; var s := t.tan_[i].cross(Vector3.UP).normalized(); cam.global_position = t.pos[i] + s * e[2] * 0.8 - t.tan_[i] * e[2] * 0.6 + Vector3.UP * 1.6; cam.look_at(t.pos[i]); b.s = 400.0; await shot("te_%s_%s" % [id, e[0]], 3)
		b.s = (last - 14) * t.length / t.pos.size(); b._place_train(); var e0 := b.eye_seat(4); cam.global_position = e0 * b.cam_off; cam.look_at(cam.global_position + e0.basis.z * 5.0, e0.basis.y); await shot("te_%s_fahrt" % id, 3)
		pk.remove(b, false)


## free umzug: Alles versetzen: Stufe, Preis, Name, Zahlen, Höhe und Strecke müssen mitkommen, und wo es nicht passt, bleibt alles beim Alten. uz_*
func umzug() -> void:
	var pk: Park = main.park; var h: Hud = main.hud; var t: BuildTools = main.tools; Game.money = 90000000; Game.mode = "free"; h._close_day(); ParkMaker.clear(pk); pk.set_land(4); road(-20, 36, 50, 36)
	var plain := func(b: Building) -> Dictionary:
		var d := b.to_dict(); for k in ["x", "y", "r", "pts", "paid"]: d.erase(k)
		return d
	for id: String in ["pizza", "toilet", "hotel", "crew", "lab", "carousel", "frog", "ferris", "ghost", "balltoss", "bin", "coaster", "mono", "river", "schwalbe", "mouse"]:
		if not Catalog.ITEMS.has(id): print("gibt es nicht ", id); continue
		var b := pk.place(id, Vector2i(0, 20), 0, true); b.price = 7 if b.price > 0 else 0; b.visits = 123; b.income = 456; b.set_hue(0.3)
		if b.def.cat != "deco": b.set_level(2); b.set_nick("Otto")
		if b is Ride and Tall.fits(id): (b as Ride).set_tall(2)
		var c: Coaster = b as Coaster if b is Coaster else (b as PathRide).own_track() if b is PathRide and TrackExtra.fits(id) else null
		if c: c.points = CoasterTrack.magic(c); c.rebuild(); c.finished_track = c.valid(); pk.update_low(c); if c is TrackExtra: (b as PathRide).reroute()
		var was: Dictionary = plain.call(b); var m0 := c.track.length if c else 0.0; var money := Game.money; var n0 := pk.buildings.size(); var t0 := Time.get_ticks_msec()
		var ok := 0; var at := Vector2i(30, 14)
		for k in 4:
			var r := k % 4; var o := at + Vector2i(k * 2, k); pk.lifted = b; var why := pk.can_place(id, o, r); pk.lifted = null
			if why != "": print("   ", id, " ", o, " ", r, ": ", why); continue
			var n := pk.move(b, o, r); if n == null: print("   ", id, " Strecke passt nicht ", o, " ", r); b = pk.buildings.filter(func(x): return x.id == id).back(); continue
			b = n; ok += 1
		c = b as Coaster if b is Coaster else (b as PathRide).extra if b is PathRide else null
		print(id.rpad(10), " versetzt ", ok, "/4 gleich ", str(was) == str(plain.call(b)), " Geld ", Game.money - money, " Bauten ", pk.buildings.size() - n0, (" Strecke %d -> %d m, rot %d, fertig %s" % [m0, c.track.length, c.track.bad_count, c.finished_track]) if c else "", " ms ", (Time.get_ticks_msec() - t0) / 4)
		if str(was) != str(plain.call(b)): print("     ", was, "\n     ", plain.call(b))
		pk.remove(b, false); await get_tree().process_frame
	# über die Oberfläche
	var b := pk.place("coaster", Vector2i(4, 20), 0, true) as Coaster; b.points = CoasterTrack.magic(b); b.rebuild(); b.finished_track = true; pk.update_low(b); pk.place("pizza", Vector2i(16, 28), 0, true); main.rig.jump(b.position, 0.4, 0.7, 60.0)
	h.show_building(b); await shot("uz_karte", 5); h._on_cat("move"); await shot("uz_werkzeug", 5); t.lift(b, true); t.rot = 1; t.magnet = false; t.cell = Vector2i(32, 18); var t1 := Time.get_ticks_usec(); t._move_ghost(); print("Geist ms ", (Time.get_ticks_usec() - t1) / 1000.0, " passt ", t.ghost_ok); await shot("uz_geist", 5); t.confirm(); print("danach Werkzeug Versetzen: ", t.tool == BuildTools.MOVE, " Bahnen ", pk.count("coaster")); await shot("uz_danach", 5)
	h.show_building(pk.buildings.filter(func(x): return x.id == "pizza")[0]); await shot("uz_bude", 5); t.set_tool(0); h._on_cat("shop"); await shot("uz_menue", 5)


## free umzug2: Versetzen im laufenden, vollen Park, abbrechen, und Strecken, die am neuen Platz nicht passen
func umzug2() -> void:
	var pk: Park = main.park; var t: BuildTools = main.tools; Game.money = 90000000; Game.mode = "free"; ParkMaker.clear(pk); ParkMaker.new(pk).make({"isle": Game.isle, "size": 3, "seed": 1003}); sim(90); seed(5); var ok := 0; var no := 0; var back := 0; var n0 := pk.buildings.size()
	var t0 := Time.get_ticks_msec()
	for k in 60:
		var l := pk.buildings.filter(func(b): return not b.def.has("fixed") and pk.why_stuck(b) == "" and (b.def.cat != "deco" or k % 6 == 0)); var b: Building = l.pick_random(); var id := b.id; var at := b.origin; var len := (b as Coaster).track.length if b is Coaster else 0.0
		t.lift(b); if not pk.lifted: print("nicht gehoben ", id); continue
		if k % 7 == 0:
			t.set_tool(0)
			if not b.visible or pk.lifted or not b.is_open() and not b.closed and b.def.cat == "ride" and not b is Coaster: print("Abbruch kaputt ", id)
		else:
			for q in 40:
				t.rot = randi() % 4; t.magnet = false; t.cell = Vector2i(randi_range(Park.area.position.x, Park.area.end.x), randi_range(Park.area.position.y, Park.area.end.y)); t._move_ghost(); if t.ghost_ok: break
			if not t.ghost_ok: no += 1; t.set_tool(0); sim(2); continue
			t.confirm(); if pk.lifted or t.ghost: print("hängt ", id)
			var n := pk.buildings.back() as Building; if n.origin == at: back += 1
			else: ok += 1
			if n is Coaster and (not (n as Coaster).finished_track or absf((n as Coaster).track.length - len) > 40.0): print("Strecke ", id, " ", len, " -> ", (n as Coaster).track.length, " ", (n as Coaster).finished_track)
		sim(2)
	var bad := 0; for g: Guest in pk.crowd.list: if not g.pos.is_finite() or g.pos.y > 60.0 or g.goal != null and not is_instance_valid(g.goal): bad += 1
	var occ := 0; for c in pk.occ: if c != null and not is_instance_valid(c): occ += 1
	print("versetzt ", ok, ", zurückgestellt ", back, ", kein Platz ", no, ", Bauten ", n0, " -> ", pk.buildings.size(), ", Gäste ", pk.crowd.list.size(), " kaputt ", bad, ", tote Felder ", occ, ", ", Time.get_ticks_msec() - t0, " ms"); sim(60)
	main.hud.show_building(null)
	var d: Dictionary = JSON.parse_string(JSON.stringify(pk.to_dict())); ParkMaker.clear(pk); pk.from_dict(d); print("nach Laden ", pk.buildings.size(), " rote Bahnen ", pk.tracks().filter(func(c): return c.track.bad_count > 0 and c.finished_track).size())


## free fein: LAND, TAG, NUR (Ansicht 0..2). Nur mit Vulkan: dieselbe Ansicht mit einzeln abgeschalteten PC-Effekten. fe_<nr>
func fein() -> void:
	var pk: Park = main.park; var w: World = main.world; var env := w.env; var cam: Camera3D = main.rig.cam
	for c in main.hud.get_children(): if c is CanvasItem: c.visible = false
	main.rig.set_process(false); main.set_process(false)
	ParkMaker.clear(pk); ParkMaker.new(pk).make({"isle": Game.isle, "size": 1, "seed": 1001}); pk.crowd.prefill(90); sim(8)
	if main.meadow: main.meadow.all_now()
	if w.wilds: w.wilds.refresh(); w.wilds.all_now()
	Game.day = 0.3 if OS.get_environment("TAG") == "" else float(OS.get_environment("TAG")); Game.day_auto = false; Game.set_process(false); pk.set_process(false); pk.director.set_process(false)
	w._update_day(); pk._light_map(); var g := 14.0
	var at: Array = [[Vector3(20 + g * 0.5, 44 + g * 0.8, 66), Vector3(0, 0, -g * 0.6 - 4), 48], [Vector3(0.5, 2.6, 37), Vector3(-3, 2.9, 10), 65], [Vector3(-20 - g * 0.5, 9, 10 - g), Vector3(4, 1, -14 - g), 60]][int(OS.get_environment("NUR"))]
	cam.fov = at[2]; cam.global_position = at[0]; cam.look_at(at[1]); pk.crowd.draw(); pk._draw_deco(); await shot("fe_0", 5)
	var all := {"glow": func() -> void: env.glow_enabled = false, "vol": func() -> void: env.volumetric_fog_enabled = false, "fog": func() -> void: env.fog_enabled = false, "ssil": func() -> void: env.ssil_enabled = false, "ssr": func() -> void: env.ssr_enabled = false, "ssao": func() -> void: env.ssao_enabled = false, "ton": func() -> void: env.tonemap_mode = Environment.TONE_MAPPER_LINEAR}
	for v in OS.get_environment("MIX").split(";", false):
		Fine.mix = Array(v.split(",")).map(func(x): return float(x)); w._update_day(); await shot("fe_mix_" + v.replace(",", "_"), 3)
	if OS.get_environment("FLECK") != "":       # wer macht die weißen Flecken? nacheinander alles ausblenden
		var hide := {"leute": func() -> void: pk.crowd.visible = false, "wiese": func() -> void: w.meadow.visible = false if w.meadow else false, "deko": func() -> void: pk._deco_mm.values().map(func(m): m.visible = false), "bau": func() -> void: pk.buildings.map(func(b): b.visible = false), "natur": func() -> void: w._nature.map(func(m): m.visible = false)}
		for k: String in hide: (hide[k] as Callable).call(); await shot("fe_ohne_" + k, 3); print("Fleck ohne ", k, " ", _flecken())
		return
	if OS.get_environment("MIX") != "": return
	for k: String in (OS.get_cmdline_user_args().slice(2) if OS.get_cmdline_user_args().size() > 2 else all.keys()): (all[k] as Callable).call(); await shot("fe_" + k, 3)

func _flecken() -> Array:
	var im := get_viewport().get_texture().get_image(); var out := []
	for y in range(8, im.get_height() - 8):
		for x in range(8, im.get_width() - 8):
			if im.get_pixel(x, y).get_luminance() < 0.1 and im.get_pixel(x + 4, y).get_luminance() > 0.97 and im.get_pixel(x - 4, y).get_luminance() > 0.97 and im.get_pixel(x, y + 4).get_luminance() > 0.97: out.push_back(Vector2i(x, y))
	return out

## free pcui: Hauptmenü, Einstellungen und Pausenmenü der PC-Fassung
func pcui() -> void:
	main.hud.open_settings(); await shot("pc_ein", 4); main.hud.close_settings()
	main.hud.open_pause(); await shot("pc_pause", 4)

## free schliessen: Fenster zu heißt gespeichert
func schliessen() -> void:
	var p := Saves.path(Saves.slot); Saves.erase(Saves.slot); main._playing = true; Game.mode = "free"
	main.get_window().propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST); print("nach Schließen gespeichert ", FileAccess.file_exists(p)); Saves.erase(Saves.slot)
	main.notification(NOTIFICATION_APPLICATION_FOCUS_OUT); print("nach Wegklicken gespeichert ", FileAccess.file_exists(p)); Saves.erase(Saves.slot)

func stimmprobe() -> void:
	# free: Findet das Spiel zu Theos Sätzen die Aufnahmen? Mit SPRACHE=en für Englisch
	var n := 0; var miss := []
	var texts := []
	for id in TaleText.S:
		for l in TaleText.S[id]:
			if l[0] == "theo": texts.push_back(l[1])
	for m in Game.missions(): texts.push_back(m.get("tip", ""))
	for l in [Sfx.CALLS.good, Sfx.CALLS.bad, Sfx.CALLS.hey]: texts.append_array(l)
	for t in texts:
		for m in Sfx._cut.search_all(Loc.t(t).replace("\n", " ")):
			var s: String = m.get_string().strip_edges(); if s.length() < 3: continue
			n += 1; if not ResourceLoader.exists(Loc.voice(s)): miss.push_back(s)
	print("Sätze ", n, " ohne Aufnahme ", miss)

func sprachwahl() -> void:
	# menu: Knopf oben links, Liste, umschalten. Mit SPRACHE=en starten
	var h: Hud = main.hud; var b: Button = h._menu.find_children("*", "Button", true, false).filter(func(x): return x.text == Loc.ALL[Loc.lang])[0]
	var at: Vector2 = b.get_global_rect().get_center() * Vector2(get_window().size) / h.root.size
	for down in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = at; e.global_position = at; get_viewport().push_input(e, false); await get_tree().process_frame; await get_tree().process_frame
	await shot("sprachwahl", 6)
	var l := h.root.find_children("*", "Button", true, false).filter(func(x): return x.is_visible_in_tree() and x.text == "Deutsch"); print("Liste zeigt Deutsch ", l.size())
	h.wants_menu.connect(func(): print("neu laden, Sprache jetzt ", Loc.lang, ", gemerkt ", FileAccess.get_file_as_string(Loc.CFG).strip_edges().replace("\n", " ")))
	l[0].pressed.emit()

func hutprobe() -> void:
	# demo hutprobe: alle Hüte auf allen Frisuren, im Stehen, Gehen und mit Gefühlen; von vorn, Seite und hinten. Dazu Teil-Nummern der Hüte
	for h in 25:
		var me: Mesh = Catalog.mesh("hat%d" % h); var t := {}; var box := me.get_aabb()
		var a: Array = me.surface_get_arrays(0); var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]; var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; var eye := 0
		for i in u.size(): t[int(u[i].x + 0.5)] = true; eye += int(uv[i].x > 0.85)
		print("hat%d Teil %s Höhe %.2f bis %.2f, als Auge behandelt %d von %d" % [h, t.keys(), box.position.y, box.end.y, eye, u.size()])
	seed(5); main.park.season.fix = "summer"; main.park.season.update(true); sim(60); Game.day = 0.36; main.world._update_day(); main.hud.root.visible = false
	var l: Array = main.park.crowd.list.filter(func(g): return g.state == Guest.WALK or g.state == Guest.ARRIVE)
	Game.speed = 0.0; main.set_process(false); main.park.crowd.set_process(false); var o := Vector3(-8.7, 0, 20.6)
	for g: Guest in main.park.crowd.list: g.mood.t = -1.0; if g.pos.distance_to(o) < 9.0: g.hidden = true
	main.process_mode = Node.PROCESS_MODE_DISABLED; main.rig.process_mode = Node.PROCESS_MODE_ALWAYS
	for b in main.park.buildings: b.visible = false
	for page in 3:
		for i in 9:
			var g: Guest = l[i]; var h := page * 9 + i
			g.pos = o + Vector3(-2.9 + i * 0.72, 0, 0); g.yaw = 0.0; g.pose = [0, 1, 4][i % 3]; g.held = ""; g.balloon = false; g.hidden = h > 24; g.face = [2, 3, 5, 0, 10, 4, 6, 11, 1][i]
			g.hat = h if h <= 24 else -1; g.painted = false; g.umbrella = false; g.scale = 0.95; g.fam = null; g.phase = 0.07 + 0.1 * i; g.skin = [0.0, 0.5, 0.2, 0.9][i % 4]; g.hair_type = (i + page) % 9; g.hair = Guest.HAIRS[[1, 3, 0, 2, 5][i % 5]]
		for e in [["v", 0.0], ["s", 1.35], ["h", 3.14]]:
			for i in 9: l[i].yaw = e[1]
			main.rig.jump(o + Vector3(0, 0.9, 0), 0.0, 0.12, 5.2)
			for i in 3: await get_tree().process_frame
			Game.gtime += 0.37; main.park.crowd.draw(); RenderingServer.global_shader_parameter_set("gtime", Game.gtime)
			await shot("hut%s%d_%s" % [OS.get_environment("TAG"), page, e[0]], 3)

func loecher() -> void:
	# free loecher [anfang…]: jedes Modell von sechs Seiten. Pink = Rückseite zu sehen (offene Stelle). Schreibt /tmp/s/loecher.csv. LOD=0.02 prüft die vereinfachten Fassungen
	RenderingServer.render_loop_enabled = true; main.process_mode = Node.PROCESS_MODE_DISABLED
	var pre := Array(OS.get_cmdline_user_args()).slice(2); var lod := float(OS.get_environment("LOD")) if OS.get_environment("LOD") != "" else 1.0
	var l: Array = Array(DirAccess.get_files_at("res://assets/meshes")).filter(func(f): return f.ends_with(".res") and not f.begins_with("island") and not f.begins_with("land_") and (pre.is_empty() or pre.any(func(p): return f.begins_with(p)))).map(func(f): return f.trim_suffix(".res"))
	var vp := SubViewport.new(); vp.size = Vector2i(1600, 1200); vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.transparent_bg = false; vp.positional_shadow_atlas_size = 0; add_child(vp)
	var we := WorldEnvironment.new(); we.environment = Environment.new(); we.environment.background_mode = Environment.BG_COLOR; we.environment.background_color = Color.BLACK; we.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR; vp.add_child(we)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 12.0; cam.position = Vector3(0, 0, 50); cam.far = 100.0; vp.add_child(cam)
	var sh := Shader.new(); sh.code = "shader_type spatial; render_mode unshaded, cull_disabled; void fragment() { ALBEDO = FRONT_FACING ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0); }"
	var mat := ShaderMaterial.new(); mat.shader = sh; var C := 16; var R := 12; var out := FileAccess.open("/tmp/s/loecher%s.csv" % OS.get_environment("TAG"), FileAccess.WRITE)
	var views := [Basis.IDENTITY, Basis(Vector3.UP, PI * 0.5), Basis(Vector3.UP, PI), Basis(Vector3.UP, -PI * 0.5), Basis(Vector3.RIGHT, 0.75) * Basis(Vector3.UP, 0.6), Basis(Vector3.RIGHT, 0.75) * Basis(Vector3.UP, 0.6 + PI), Basis(Vector3.RIGHT, -0.35) * Basis(Vector3.UP, 0.6)]
	for page in ceili(l.size() / float(C * R)):
		var mi := []
		for i in C * R:
			var n := page * C * R + i
			if n >= l.size(): break
			var me := load("res://assets/meshes/%s.res" % l[n]) as Mesh
			if me == null: continue
			var m := MeshInstance3D.new(); m.mesh = me; m.material_override = mat; m.lod_bias = lod; vp.add_child(m); m.set_meta("n", l[n]); m.set_meta("i", i); m.set_meta("red", []); mi.push_back(m)
		for v: Basis in views:
			for m: MeshInstance3D in mi:
				var b := m.mesh.get_aabb(); var s := 0.90 / maxf(0.001, b.size.length()); var i: int = m.get_meta("i")
				m.transform = Transform3D(v.scaled(Vector3.ONE * s), Vector3(i % C - 7.5, 5.5 - i / C, 0) - v * (b.get_center() * s))
			for k in 2: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var im := vp.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var d := im.get_data()
			for m: MeshInstance3D in mi:
				var i: int = m.get_meta("i"); var r := 0; var g := 0; var x0: int = (i % C) * 100; var y0: int = (i / C) * 100
				for y in range(y0, y0 + 100, 2):
					var o := (y * 1600 + x0) * 3
					for x in 50:
						if d[o] > 127: r += 1
						elif d[o + 1] > 127: g += 1
						o += 6
				(m.get_meta("red") as Array).push_back([r, g])
		for m: MeshInstance3D in mi:
			out.store_line("%s;%s" % [m.get_meta("n"), ";".join((m.get_meta("red") as Array).map(func(e): return "%d/%d" % e))]); m.queue_free()
		await get_tree().process_frame
	out.close(); print("geprüft ", l.size())

func lodprobe() -> void:
	# demo lodprobe: Wie viele Dreiecke kostet welche Genauigkeit, und wie sieht es aus?
	seed(5); sim(60); Game.day = 0.36; main.world._update_day(); main.hud.root.visible = false; Game.speed = 0.0; RenderingServer.render_loop_enabled = true
	for v in [["weit", Vector3(0, 0, 8), 0.35, 0.62, 58.0], ["nah", Vector3(-8, 0, 18), 0.4, 0.45, 22.0]]:
		main.rig.jump(v[1], v[2], v[3], v[4])
		for t in [14.0, 9.0, 6.0, 5.0, 3.0, 2.5, 1.5, 1.0, 0.7]:
			get_viewport().mesh_lod_threshold = t
			for i in 4: await get_tree().process_frame
			print("LOD %s %4.1f  Dreiecke %8d" % [v[0], t, RenderingServer.viewport_get_render_info(get_viewport().get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)])
			if t in [14.0, 5.0, 2.5, 1.0]: await shot("lod_%s_%d" % [v[0], t * 10], 3)
	for q in 4: main.hud.apply_quality.callv([]) if q > 9 else null

func figurseite() -> void:
	# demo figurseite: die Seite „Figur“, mit laufendem Bild wie im Spiel
	var h: Hud = main.hud; if h._guide: h._guide.queue_free(); h._guide = null
	h._close_day(); await _spieler(); RenderingServer.render_loop_enabled = true
	for i in 10: await get_tree().process_frame
	h.open_book("look")
	for i in 20: await get_tree().process_frame
	await shot("figur")
