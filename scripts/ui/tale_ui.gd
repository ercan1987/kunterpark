class_name TaleUi
extends RefCounted
## Geschichte auf dem Bildschirm: kleine Filmszenen mit Sprechblasen, der Knopf „… ist da!“, das Suchen und das Geschichtenbuch.
## Szenen starten nie von selbst (außer die allererste), sie lassen sich überspringen und später noch einmal ansehen.

signal go(what: int)

const SLOTS := [Vector3(-0.72, 0, 0.0), Vector3(0.78, 0, 0.42), Vector3(-1.95, 0, 0.5), Vector3(2.0, 0, 0.05), Vector3(0.1, 0, -1.0)]
const END_COINS := 40000

var hud: Hud
var park: Park
var stage: TaleStage
var playing := false
var _wait := 7.0                   ## Pause, bis die nächste Figur auftaucht
var _t := 0.0
var _said := ""                    ## Text des kleinen Knopfs
var _ui: Control
var _dark: ColorRect
var _box: PanelContainer
var _name: Label
var _name_box: PanelContainer
var _text: Label
var _next: Button
var _opts: BoxContainer
var _card: Control
var _tw: Tween
var _skip := false
var _cast := {}                    ## Figur -> Actor
var _slot := {}
var _prop: Node3D
var _extra: Array[Node3D] = []
var _view := ""


func _init(h: Hud) -> void:
	hud = h


func setup() -> void:
	park = hud.park
	stage = TaleStage.new(park)
	park.add_child(stage)
	park.tale = stage


# --- Zwischen den Szenen -------------------------------------------------------------------------------

func _free() -> bool:
	return not playing and hud._menu == null and hud._guide == null and hud._confirm == null and hud._settings == null and hud._ledger == null and hud._day_panel == null and hud._mini == null and not is_instance_valid(hud.saves._page) and park.trouble.id == "" and hud.tools.tool != BuildTools.TRACK


func tick(dt: float) -> void:
	if playing:
		if _prop:
			_prop.rotation.y = sin(Game.gtime * 1.5) * 0.55
		for i in _extra.size():
			if _extra[i].has_meta("orbit"):
				var a := Game.gtime * 0.9 + TAU * i / _extra.size()
				_extra[i].position = TaleStage.PLACE + Vector3(cos(a) * 1.5, 1.75 + sin(a * 2.0) * 0.1, sin(a) * 0.7)
				_extra[i].rotation.y = a
		return
	if not Tale.active() or hud._menu:
		return
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.4
	var t := Tale.task()
	if not t.is_empty():
		_task(t)
		return
	if not Tale.due():
		_say("")
		stage.dismiss()
		return
	if hud._guide or hud._day_panel or park.trouble.id != "":
		return
	_wait -= 0.4
	if _wait <= 0.0:
		var w: String = Tale.next().who
		if stage.waiting == null:
			stage.call_in(w)
			if hud.rig.mode == CamRig.ORBIT:
				Sfx.ui("bell", 0.7)
		_say(Loc.f("%s möchte mit dir reden", Tale.WHO[w][0]), "talk", start)


func _say(text: String, icon := "", cb := Callable()) -> void:
	if text == _said and (text == "" or hud.days.notes.has("tale")):
		return
	_said = text
	if text == "":
		hud.days.drop("tale")
	else:
		hud.days.note("tale", text, icon, Color("ffd9ec"), cb)


func _task(t: Dictionary) -> void:
	stage.dismiss()
	_say(Tale.task_text(), t.icon, _help)
	if t.k == "crowd":
		if Game.guests >= int(t.n) and Game.happiness >= float(t.mood):
			Tale.count(int(t.n))
			_solved("Wette gewonnen!")
		return
	if stage.things.size() < int(t.n) - Tale.got() and stage.things.is_empty():
		stage.hide_things(t.thing, int(t.n) - Tale.got())
	var p := park.crowd.player
	if p and p.state in [Guest.FREE, Guest.EMOTE] and stage.take(p.pos, 1.7):
		p.feel(8.0, "star")
		_found()


## Tipp in den Park: Wartet dort jemand oder liegt da etwas?
func tap(at: Vector3) -> bool:
	if playing:
		return false
	if stage.waiting and Vector2(at.x - stage.waiting.position.x, at.z - stage.waiting.position.z).length() < 1.7:
		start()
		return true
	if stage.take(at, 1.5):
		_found()
		return true
	return false


func _found() -> void:
	var t := Tale.task()
	Sfx.ui("star")
	if Tale.count():
		_solved("Alles gefunden!")
	else:
		hud.toast(Tale.task_text(), t.icon, 3.0)
	_t = 0.0


func _solved(text: String) -> void:
	stage.clear()
	_wait = 2.0
	Sfx.ui("fanfare")
	hud.toast(Loc.f("%s Schau mal ans Tor.", text), "star", 4.0)
	Game.save_game()


## Knopf mit der offenen Aufgabe: zeigt, wo etwas liegt.
func _help() -> void:
	var t := Tale.task()
	if t.is_empty():
		return
	if t.k == "crowd":
		hud.toast(Loc.f("Gerade: %d Gäste und %d %% Laune. Neue Bahnen locken Gäste, Sauberkeit macht froh.", [Game.guests, int(Game.happiness)]), "smile", 5.0)
	elif not stage.things.is_empty():
		var m: MeshInstance3D = stage.things.pick_random()
		hud.rig.follow = null
		hud.rig.follow_helper = null
		hud.rig.focus = m.position
		hud.rig.dist = 17.0
		hud.rig.pitch = 0.85
		hud.toast("Da glitzert etwas! Tippe es an.", "search", 4.0)


func start() -> void:
	if not _free():
		hud.toast("Gleich! Mach erst das hier fertig.", "clock")
		return
	if Tale.due():
		play(Tale.next())


## Allererste Szene im neuen Abenteuer, danach kommt Theos Einstieg.
func begin() -> void:
	play(Tale.next(), false, hud.start_guide)


# --- Szene abspielen -------------------------------------------------------------------------------------

func play(b: Dictionary, again := false, after := Callable()) -> void:
	if playing or b.is_empty():
		return
	playing = true
	_skip = false
	_said = ""
	hud.days.drop("tale")
	hud.saves.close()
	hud.close_tray()
	hud.show_building(null)
	if hud.rig.mode != CamRig.ORBIT:
		hud.leave_special()
	hud.tools.set_tool(BuildTools.NONE)
	var rig := hud.rig
	var old := [rig.focus, rig.yaw, rig.pitch, rig.dist, Game.day, Game.speed, Game.day_auto]
	hud._show_game(false)
	hud._toasts.visible = false
	park.director.hold = true
	Game.speed = 1.0
	_build_ui(again)
	await _fade(1.0, 0.0 if after.is_valid() else 0.3)
	# in Szenen ist es immer hell
	Game.day_auto = false
	Game.day = 0.26
	stage.dismiss()
	stage.visible = true
	_set_cast(b.id)
	_view = ""
	_frame("", true)
	if Tale.opens(b) or again:
		await _title(int(b.ch))
	await _fade(0.0, 0.45)
	for line: Array in TaleText.scene(b.id):
		if _skip:
			break
		await _line(line, again)
	var last := false
	if not again:
		last = Tale.closes(b)
		Tale.advance()
		stage.refresh()
	await _fade(1.0, 0.35)
	for c in stage.get_children():         # auch wer gerade noch weggeht
		if c is Actor:
			c.queue_free()
	_cast.clear()
	_drop_prop()
	for e in _extra:
		e.queue_free()
	_extra.clear()
	stage.refresh()
	Game.day = old[4]
	Game.speed = old[5]
	Game.day_auto = old[6]
	park.director.hold = false
	rig.end_film(old[0], old[1], old[2], old[3])
	hud._toasts.visible = true
	hud._show_game(true)
	hud.guide_layout()
	await _fade(0.0, 0.35)
	_ui.queue_free()
	_ui = null
	playing = false
	_wait = 22.0
	_t = 0.0
	if again:
		return
	if last:
		_chapter_done(int(b.ch))
	Game.save_game()
	if after.is_valid():
		after.call()


func _chapter_done(ch: int) -> void:
	var pay := END_COINS if ch == Tale.FINALE else Tale.REWARD * (ch + 1)
	Game.earn(pay)
	hud._on_mission_done(Loc.f("Kapitel %d: %s", [ch + 1, Tale.CHAPTERS[ch][0]]), pay)
	if ch == Tale.FINALE:
		Game.unlocked.emit(["lantern"])
		hud.say("Die Lachlaterne brennt! Jetzt kommen noch mehr Gäste. Und du kannst kleine Laternen in deinem Park aufstellen.")
	elif ch > Tale.FINALE:
		hud.say(["Olli ist jetzt dein Freund. Hör mal, die Singmuschel singt wieder!", "Rumpel ist jetzt dein Freund. Wenn der Vulkan Miep macht, meint er euch zwei!", "Hui ist jetzt deine Freundin. Und durchsichtig wird sie nur noch beim Verstecken!", "Knopf ist jetzt dein Freund. Und sein Stern leuchtet ganz oben auf dem Baum!"][ch - Tale.FINALE - 1])
	elif ch >= 6:
		hud.say(Loc.f("Du hast einen Lichtsplitter! %s", ("Das war der letzte. Ab nach Hause, zur Heimatinsel!" if Tale.shards() == 4 else Loc.f("Jetzt sind es %d von 4.", Tale.shards()))))


func _set_cast(id: String) -> void:
	_slot.clear()
	var list: Array = TaleText.CAST[id].duplicate()
	for line: Array in TaleText.scene(id):       # wer später dazukommt, hat seinen Platz schon sicher
		if line.size() > 2 and line[2].has("in") and not line[2]["in"] in list:
			list.push_back("+" + str(line[2]["in"]))
	for i in list.size():
		var w: String = list[i]
		_slot[w.trim_prefix("+")] = SLOTS[i]
		if not w.begins_with("+"):
			_enter(w, false)


func _enter(w: String, walk: bool) -> void:
	if _cast.has(w) and is_instance_valid(_cast[w]):
		return
	var a := Actor.new(w)
	var to: Vector3 = TaleStage.PLACE + _slot[w]
	a.position = to
	a.look_to(TaleStage.PLACE + Vector3(0.05, 0, 2.3))
	a.rotation.y = a.face
	a.mood = 2 if w == "du" else 1
	stage.add_child(a)
	_cast[w] = a
	if walk:
		a.position = to + Vector3(4.2 if to.x > TaleStage.PLACE.x - 0.4 else -4.2, 0, 0.6)
		a.walk(to)


# --- Kamera ------------------------------------------------------------------------------------------------

## Wohin schaut die Kamera? who bekommt etwas mehr Platz im Bild.
func _frame(who: String, cut: bool) -> void:
	var s := hud.root.size
	var tall := s.y > s.x
	var c := TaleStage.PLACE
	var x := 0.0
	if who != "" and _slot.has(who):
		x = (_slot[who] as Vector3).x
	var many := _cast.size() > 3
	var back := (8.4 if tall else 5.5) + (1.5 if many or who == "" else 0.0)
	var pull := 0.72 if tall else 0.42
	hud.rig.film(c + Vector3(x * pull + 0.35, 1.45, back), c + Vector3(x * pull, 0.62 if not tall else 0.5, 0.0), 34.0 if who == "" or many or tall else 30.5, cut)


func _frame_lamp(cut: bool) -> void:
	var t := stage.tower
	var f := t.global_basis.z.normalized()
	var top := t.global_position + Vector3.UP * 10.2
	var k := 1.35 if hud.root.size.y > hud.root.size.x else 1.0
	hud.rig.film(top + f * 15.0 * k + Vector3(1.5, 0.6, 0), top + Vector3.DOWN * 1.3, 40.0, cut)


func _aim(o: Dictionary, who: String) -> void:
	var want: String = "lamp" if o.get("cam", "") == "lamp" and stage.tower else ""
	if want != _view:
		await _fade(1.0, 0.18)
		_view = want
		if want == "lamp":
			_frame_lamp(true)
		else:
			_frame(who, true)
		await hud.get_tree().process_frame
		_fade(0.0, 0.22)
	elif want == "":
		_frame("" if o.get("cam", "") == "all" else who, false)


# --- Eine Zeile --------------------------------------------------------------------------------------------

func _line(line: Array, again: bool) -> void:
	var who: String = line[0]
	var o: Dictionary = line[2] if line.size() > 2 else {}
	_drop_prop()
	if o.has("out") and _cast.has(o.out) and is_instance_valid(_cast[o.out]):
		var g: Actor = _cast[o.out]
		g.pose = 0
		g.walk(g.position + Vector3(-7.0, 0, 1.2), true)
		_cast.erase(o.out)
	if o.has("in"):
		_enter(o["in"], true)
		Sfx.ui("pop")
	_box.visible = false
	await _aim(o, who)
	if _skip:
		return
	_box.visible = true
	_act(o.get("do", ""), again)
	if o.has("show"):
		_show(o.show)
	_paper(o)
	for w: String in _cast:
		var a: Actor = _cast[w]
		if not is_instance_valid(a):
			continue
		var on := w == who or who == "all"
		a.talking = on
		a.pose = int(o.get("p", 0)) if on else 0
		if o.get("do", "") == "party":
			a.pose = [8, 4, 8, 4][a.get_index() % 4]
		if on:
			a.mood = int(o.get("m", a.mood))
	if o.get("p", 0) == 15:
		Sfx.ui("sigh", 0.6)
	elif o.get("m", 1) == 2 and o.get("p", 0) in [4, 8]:
		Sfx.ui("giggle", 0.5)
	await _speak(who, TaleText.fill(line[1]), o.has("opts"))
	if _skip or not o.has("opts"):
		return
	var pick := await _ask(o.opts)
	if _skip:
		return
	if o.has("pick") and not again:
		if not Game.tale.has("picks"):
			Game.tale["picks"] = {}
		Game.tale.picks[o.pick] = pick
	if _cast.has("du"):
		(_cast.du as Actor).pose = 4
	if _cast.has("theo"):                # ein liebes Wort hilft immer
		_cast.theo.mood = 2
	if o.opts[pick][1] != "":
		for a: Actor in _cast.values():
			a.talking = a.who == who
		if _cast.has(who):
			_cast[who].pose = 0
			_cast[who].mood = maxi(1, _cast[who].mood)
		await _speak(who, o.opts[pick][1], false)


## Text erscheint nach und nach. Ein Tipp zeigt ihn ganz, der nächste geht weiter.
func _speak(who: String, text: String, ask: bool) -> void:
	var w: Array = Tale.WHO[who]
	_name.text = w[0]
	_name_box.add_theme_stylebox_override("panel", Enamel.make(Enamel.SIGN, (w[2] as Color).darkened(0.25) if not UiKit.dark(w[2]) else w[2], 12, 8, 3.0))
	_text.text = text
	_text.visible_ratio = 0.0
	_next.visible = false
	_opts.visible = false
	if who == "theo":
		Game.theo(text, true)
	else:
		Sfx.hush()
		Game.speak(text, w[3])
	if _tw:
		_tw.kill()
	_tw = _text.create_tween()
	_tw.tween_property(_text, "visible_ratio", 1.0, text.length() * 0.022)
	var full := func() -> void:
		_text.visible_ratio = 1.0
		_next.visible = not ask
	_tw.tween_callback(func() -> void:
		full.call()
		if ask:
			go.emit(-1))
	while not _skip:
		await go
		if _skip:
			return
		if _text.visible_ratio < 1.0:
			_tw.kill()
			full.call()
			if ask:
				return
		else:
			for a: Actor in _cast.values():
				if is_instance_valid(a) and ask:
					a.talking = false
			if not ask:
				Sfx.ui("page", 0.6)
			return


func _ask(opts: Array) -> int:
	for c in _opts.get_children():
		c.queue_free()
	_opts.visible = true
	for i in opts.size():
		var b := UiKit.button(opts[i][0], "", [UiKit.GREEN, UiKit.BLUE, UiKit.YELLOW][i], func() -> void: go.emit(100 + i), Vector2(0, 58), 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_opts.add_child(b)
	while true:
		var k: int = await go
		if _skip:
			return 0
		if k >= 100:
			_opts.visible = false
			return k - 100
	return 0


func _drop_prop() -> void:
	if _prop:
		_prop.queue_free()
	_prop = null
	if _card:
		_card.queue_free()
	_card = null


## Ein goldener Buchstabe aus der Schrift des Spiels
func _gold(c: String, at: Vector3) -> MeshInstance3D:
	var t := TextMesh.new()
	t.text = c
	t.font = UiKit.bold
	t.font_size = 64
	t.pixel_size = 0.0066
	t.depth = 0.13
	t.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("ffc93c")
	m.metallic = 0.25
	m.roughness = 0.35
	m.emission_enabled = true
	m.emission = Color("c98a12")
	m.emission_energy_multiplier = 0.35
	t.material = m
	var n := MeshInstance3D.new()
	n.mesh = t
	stage.add_child(n)
	n.position = at
	return n


func _mesh(name: String, p: Vector3, s: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Catalog.mesh("tale_" + name)
	m.material_override = park.world.toy
	m.position = p
	m.scale = Vector3.ONE * s
	stage.add_child(m)
	return m


func _show(name: String) -> void:
	_prop = _mesh(name, TaleStage.PLACE + Vector3(0.04, 0.8, 0.85), 0.8)
	Fx.burst(stage, _prop.position + Vector3.UP * 0.3, "stars", 0.6)


## Foto, Karte oder Brief groß im Bild.
func _paper(o: Dictionary) -> void:
	var kind := str(o.get("cam", ""))
	if not kind in ["photo", "map", "letter"]:
		return
	var p := UiKit.panel(Color("fffaf0"), 14 if kind == "photo" else 26, 16)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	p.offset_top = -190.0 if kind == "map" else -112.0
	p.offset_bottom = p.offset_top
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	match kind:
		"photo":
			var t := UiKit.pic(load("res://assets/tale/foto.jpg"), 360)
			t.custom_minimum_size = Vector2(0.77, 1.0) * clampf(hud.root.size.y - 330.0, 240.0, 390.0)
			p.add_child(t)
			p.rotation = -0.035
		"map":
			var r := UiKit.row(16)
			p.add_child(r)
			for i in 4:
				var v := UiKit.col(4)
				r.add_child(v)
				var box := UiKit.panel(ModelsTale.SHARDS[i].lerp(Color.WHITE, 0.25), 40, 12)
				box.add_child(UiKit.icon(Isles.T[Tale.SHARD_ISLES[i]].icon, 84))
				v.add_child(box)
				var l := UiKit.label(["Gelb", "Blau", "Grün", "Rosa"][i], 20, UiKit.INK, UiKit.bold)
				l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				v.add_child(l)
		"letter":
			var v := UiKit.col(8)
			v.custom_minimum_size = Vector2(420, 0)
			p.add_child(v)
			var picks: Dictionary = Game.tale.get("picks", {})
			v.add_child(UiKit.label("Liebe Gerti!", 26, Color("6a4a86"), UiKit.bold))
			for i in 2:
				var known: bool = o.get("pick", "") == "" or o.pick == "b2" and i == 0 and picks.has("b1")
				v.add_child(UiKit.label(TaleText.fill("{%d}" % (i + 1)) if known else "…", 22, Color("6a4a86")))
			v.add_child(UiKit.label("Deine Trudel", 24, Color("6a4a86"), UiKit.bold))
			p.rotation = 0.02
	_ui.add_child(p)
	_ui.move_child(p, 2)
	_card = p
	UiKit.bounce.call_deferred(p)


func _act(what: String, again: bool) -> void:
	match what:
		"coins":
			Fx.burst(stage, TaleStage.PLACE + Vector3(0, 1.2, 0.5), "coins", 1.0)
			Sfx.ui("coin")
			if not again:
				Game.earn(3000)
		"hug":
			var mid := TaleStage.PLACE + Vector3(-1.3, 0, 0.25)
			for e: Array in [["trudel", -0.42], ["gerti", 0.42]]:
				if _cast.has(e[0]):
					_cast[e[0]].walk(mid + Vector3(e[1], 0, 0))
			Fx.burst(stage, mid + Vector3.UP * 1.6, "hearts", 1.2)
			Sfx.ui("fanfare")
		"shards":
			for i in 4:
				var m := _mesh("shard%d" % i, TaleStage.PLACE, 0.62)
				m.set_meta("orbit", true)
				_extra.push_back(m)
			Sfx.ui("star")
		"light":
			for e in _extra:
				e.queue_free()
			_extra.clear()
			stage.refresh(true)
			var top := stage.tower.global_position + Vector3.UP * 11.0 if stage.tower else TaleStage.PLACE
			for i in 3:
				Fx.burst(stage, top + Vector3(randf_range(-2, 2), randf_range(-1, 2), randf_range(0, 2)), ["stars", "hearts", "confetti"][i], 2.2)
			Fx.fireworks(stage, 5, top + Vector3(0, 0, 3))
			Sfx.ui("fanfare")
		"party":
			Fx.burst(stage, TaleStage.PLACE + Vector3.UP * 2.2, "confetti", 1.6)
			park.crowd.cheer_all()
			Sfx.ui("cheer", 0.7)
		"song":                            # die Muschel singt: Noten, Blasen, alle freuen sich
			var m := _mesh("conch", TaleStage.PLACE + Vector3(0.15, 0, 0.75), 1.0)
			_extra.push_back(m)
			for i in 4:
				Fx.burst(stage, TaleStage.PLACE + Vector3(-1.4 + i * 0.95, 1.3 + 0.3 * (i % 2), 0.6), ["stars", "splash", "stars", "splash"][i], 1.1)
			park.crowd.cheer_all()
			Sfx.ui("fanfare", 0.8)
		"roar":                            # Rumpel macht Miep, der Vulkan antwortet mit Funken
			var m := _mesh("horn", TaleStage.PLACE + Vector3(-0.05, 0, 0.95), 0.62)
			_extra.push_back(m)
			Sfx.ui("rawr", 0.7)
			for i in 5:
				Fx.burst(stage, TaleStage.PLACE + Vector3(-1.6 + i * 0.8, 1.6 + 0.5 * (i % 2), 0.4), ["stars", "dust", "confetti", "dust", "stars"][i], 1.1)
			park.crowd.cheer_all()
			stage.get_tree().create_timer(1.1).timeout.connect(func() -> void: Sfx.ui("roar", 0.35))
		"glow":                            # Huis Laterne geht an, die fünf Kerzen hüpfen daneben
			_drop_prop()
			var m := _mesh("lampion2", TaleStage.PLACE + Vector3(0.12, 0, 0.95), 0.62)
			_extra.push_back(m)
			for i in 5:
				_extra.push_back(_mesh("find_glim", TaleStage.PLACE + Vector3(-1.9 + i * 0.95, 0, 1.45 + 0.25 * (i % 2)), 0.8))
				Fx.burst(stage, TaleStage.PLACE + Vector3(-1.7 + i * 0.85, 1.4 + 0.4 * (i % 2), 0.5), ["stars", "hearts", "stars", "confetti", "stars"][i], 1.1)
			park.crowd.cheer_all()
			Sfx.ui("huhu", 0.8)
			stage.get_tree().create_timer(0.8).timeout.connect(func() -> void: Sfx.ui("fanfare", 0.7))
		"letters":                         # die goldenen Buchstaben schweben nebeneinander: KNOPF
			_drop_prop()
			var name_ := Loc.t("KNOPF")     # in anderen Sprachen heißt der Wichtel anders, dann entstehen die Buchstaben hier
			var mid := (name_.length() - 1) * 0.5
			for i in name_.length():
				var at := TaleStage.PLACE + Vector3(-0.11 + (i - mid) * 0.42, 1.34 - 0.07 * absf(i - mid), 0.1)      # im Bogen über den Köpfen
				_extra.push_back(_mesh("letter%d" % i, at, 0.74) if Loc.lang == "de" else _gold(name_[i], at))
				Fx.burst(stage, at + Vector3(0, 0.3, 0), "stars", 0.6)
			Sfx.ui("jingles", 0.8)
		"unwrap":                          # das Paket geht auf, darin leuchtet der Stern
			for e in _extra:
				e.queue_free()
			_extra.clear()
			_extra.push_back(_mesh("paket2", TaleStage.PLACE + Vector3(0.12, 0, 0.95), 0.66))
			for i in 5:
				Fx.burst(stage, TaleStage.PLACE + Vector3(-1.7 + i * 0.85, 1.4 + 0.4 * (i % 2), 0.5), ["stars", "hearts", "stars", "confetti", "hearts"][i], 1.1)
			park.crowd.cheer_all()
			Sfx.ui("jingles", 0.8)
			stage.get_tree().create_timer(0.7).timeout.connect(func() -> void: Sfx.ui("fanfare", 0.7))
		"lambs":
			for i in 5:
				var m := _mesh("find_lamb", TaleStage.PLACE + Vector3(-2.2 + i * 0.95, 0, 1.15 + (i % 2) * 0.35), 0.75)
				m.rotation.y = (i - 2) * -0.3
				_extra.push_back(m)


# --- Oberfläche der Szene -----------------------------------------------------------------------------------

func _build_ui(again: bool) -> void:
	_ui = Control.new()
	_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.mouse_filter = Control.MOUSE_FILTER_STOP
	_ui.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			go.emit(0))
	hud.root.add_child(_ui)
	for top: bool in [true, false]:
		var bar := ColorRect.new()
		bar.color = Color("2a1d3a")
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
		if top:
			bar.offset_bottom = 34.0
		else:
			bar.offset_top = -34.0
		_ui.add_child(bar)
	var wide := hud.root.size.x > 900.0
	_box = UiKit.panel(UiKit.PAPER, 30, 20)
	_box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_box.offset_bottom = -22.0 if wide else -46.0
	_box.offset_top = -22.0 if wide else -46.0
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_box)
	var v := UiKit.col(10)
	v.custom_minimum_size.x = minf(860.0, hud.root.size.x - 72.0)
	_box.add_child(v)
	var top_row := UiKit.row(10)
	v.add_child(top_row)
	_name_box = UiKit.panel(UiKit.PINK, 18, 6)
	_name_box.add_theme_stylebox_override("panel", UiKit.box(UiKit.PINK, 18, 6, false))
	_name = UiKit.label("", 20, Color.WHITE, UiKit.bold)
	_name_box.add_child(_name)
	top_row.add_child(_name_box)
	var mid := UiKit.row(14)
	v.add_child(mid)
	_text = UiKit.label("", 25)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.custom_minimum_size.y = 72.0 if wide else 108.0
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mid.add_child(_text)
	_next = UiKit.button("", "play", UiKit.GREEN, func() -> void: go.emit(0), Vector2(72, 72), 24, "Weiter")
	_next.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mid.add_child(_next)
	_opts = BoxContainer.new()
	_opts.vertical = not wide
	_opts.add_theme_constant_override("separation", 10)
	_opts.visible = false
	v.add_child(_opts)
	var s := UiKit.button("Zumachen" if again else "Überspringen", "fast" if not again else "cancel", UiKit.PAPER, func() -> void:
		_skip = true
		go.emit(0), Vector2(180, 48), 17)
	s.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	s.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	s.offset_left = -196.0
	s.offset_right = -16.0
	s.offset_top = 44.0
	s.offset_bottom = 92.0
	_ui.add_child(s)
	_dark = ColorRect.new()
	_dark.color = Color(0.13, 0.08, 0.2, 0.0)
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_dark)
	_box.visible = false


func _fade(a: float, secs: float) -> void:
	if secs <= 0.0:
		_dark.color.a = a
		return
	var t := _dark.create_tween()
	t.tween_property(_dark, "color:a", a, secs)
	await t.finished


## Kapitelbild auf dunklem Grund.
func _title(ch: int) -> void:
	var v := UiKit.col(6)
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH
	v.grow_vertical = Control.GROW_DIRECTION_BOTH
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for e: Array in [[Loc.f("Kapitel %d", (ch + 1)), 28, Color("ffd97a")], [Tale.CHAPTERS[ch][0], 52 if hud.root.size.x > 900.0 else 40, Color.WHITE]]:
		var l := UiKit.label(e[0], e[1], e[2], UiKit.bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	_ui.add_child(v)
	v.modulate.a = 0.0
	Sfx.ui("page")
	Game.speak(Loc.f("Kapitel %d. %s", [ch + 1, Tale.CHAPTERS[ch][0]]))
	var t := v.create_tween()
	t.tween_property(v, "modulate:a", 1.0, 0.3)
	t.tween_interval(1.5)
	t.tween_property(v, "modulate:a", 0.0, 0.3)
	t.tween_callback(func() -> void: go.emit(-2))
	while true:
		var k: int = await go
		if k == -2 or k == 0 or _skip:
			break
	v.queue_free()


# --- Geschichtenbuch --------------------------------------------------------------------------------------

func line_now() -> String:
	var t := Tale.task()
	if not t.is_empty():
		return Tale.task_text()
	var b := Tale.next()
	if b.is_empty():
		return "Die Laterne lacht wieder!" if Tale.lit() and Game.isle == "home" else "Hier ist alles erzählt."
	if Tale.due():
		return Loc.f("%s wartet am Tor!", Tale.WHO[b.who][0])
	if Game.mission >= int(b.at):
		return Loc.f("Lichtsplitter: %d von 4. Fahr zu den anderen Inseln!", Tale.shards())
	var n := int(b.at) - Game.mission
	return Loc.f("Noch %s, dann geht es weiter.", ("eine Aufgabe" if n == 1 else Loc.f("%d Aufgaben", n)))


func open_book() -> void:
	var wide := hud.root.size.x > 900.0
	var v := hud.saves.page("Geschichtenbuch", 880 if wide else 640)
	hud.saves.note(v, line_now(), 20)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size.y = minf(430.0, hud.root.size.y - 270.0)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var g := GridContainer.new()
	g.columns = 3 if wide else 2
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	sc.add_child(g)
	for ch in Tale.CHAPTERS.size():
		g.add_child(_chapter(ch, 276.0 if wide else 306.0))
	var r := UiKit.row(12)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	r.add_child(UiKit.button("Zurück", "", UiKit.PAPER, hud.saves.close, Vector2(180, 56), 20))
	if Tale.due() and _free_page():
		r.add_child(UiKit.button("Weiter erzählen", "play", UiKit.GREEN, func() -> void:
			hud.saves.close()
			play(Tale.next()), Vector2(280, 56), 21))


func _free_page() -> bool:
	return park.trouble.id == "" and hud._guide == null


func _chapter(ch: int, w: float) -> Control:
	var st := Tale.state(ch)
	var b := Button.new()
	b.custom_minimum_size = Vector2(w, w * 0.56 + 58.0)
	UiKit.style_button(b, [Color("e6dff0"), Color("ffe9b8"), Color("d9f2d4")][st], 22)
	var c := UiKit.col(4)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(c)
	var p := TextureRect.new()
	if st > 0:
		p.texture = load("res://assets/tale/ch%d.jpg" % (ch + 1))
	else:
		UiKit.put(p, "question")
	p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if st > 0 else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p.custom_minimum_size = Vector2(w - 16.0, (w - 16.0) * 0.56)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(p)
	var l := UiKit.label(Loc.f("%d. %s", [ch + 1, Tale.CHAPTERS[ch][0] if st > 0 else "Noch ein Geheimnis"]), 17, UiKit.INK if st > 0 else UiKit.SOFT, UiKit.bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(l)
	b.disabled = st == 0
	b.pressed.connect(_open_chapter.bind(ch))
	return b


## Szenen eines Kapitels noch einmal ansehen.
func _open_chapter(ch: int) -> void:
	Sfx.ui("page")
	var v := hud.saves.page(Tale.CHAPTERS[ch][0], 600)
	hud.saves.note(v, Tale.CHAPTERS[ch][1], 21)
	var n := 0
	for isle: String in Tale.BEATS:
		for i in Tale.BEATS[isle].size():
			var b: Dictionary = Tale.BEATS[isle][i]
			if b.ch != ch or Tale.at(isle) <= i:
				continue
			n += 1
			var k := UiKit.button(Loc.f("Teil %d ansehen", n), "play", UiKit.YELLOW, func() -> void: play(b, true), Vector2(340, 58), 21)
			k.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			v.add_child(k)
	var back := UiKit.button("Zurück", "", UiKit.PAPER, open_book, Vector2(180, 54), 19)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(back)
