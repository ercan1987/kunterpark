class_name Guide
extends Control
## Geführter Einstieg: Theo erklärt, eine Hand zeigt auf den nächsten Knopf oder die passende Stelle im Park.
## Jeder Schritt schaut selbst nach, ob er schon erledigt ist. Wer etwas anderes macht, wird nicht blockiert.

var hud: Hud
var step := 0
var _t := 0.0
var _panel: PanelContainer
var _text: Label
var _dots: Label
var _next: Button
var _from := Vector3.ZERO
var _spot := {}                    ## Bauteil -> vorgeschlagene Kachel
var _seen := false
var _at := Vector2(-999, -999)
var _steps: Array = []
var topic := ""                   ## leer = der große Einstieg, sonst eine kurze Einführung aus Lessons


func setup(h: Hud, what := "") -> void:
	hud = h
	topic = what
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 20
	_steps = [
		{"text": "Hallo, ich bin Theo! Ich zeige dir, wie man einen Freizeitpark baut. Folge einfach der Hand!", "next": "Los geht's!"},
		{"text": "Dein Park braucht ein Fahrgeschäft! Bau das Tierkarussell an den Weg.", "build": "carousel", "done": func() -> bool: return hud.park.count_cat("ride") > 0},
		{"text": "Prima! Fahren macht durstig. Bau eine Limobude.", "build": "drink", "done": func() -> bool: return hud.park.count("drink") > 0},
		{"text": "Wer trinkt, muss auch mal. Schnell, ein Klohäuschen!", "build": "toilet", "done": func() -> bool: return hud.park.count("toilet") > 0},
		{"text": "Damit alles sauber bleibt, stell einen Putzi ein. Such dir jemanden aus!", "build": "cleaner", "done": func() -> bool: return hud.park.staff.count("cleaner") > 0},
		{"text": "Am Tor bezahlen deine Besucher. Tippe das Kassenhäuschen an!", "look": Vector3(0, 0, 41), "aim": _aim_desk, "done": func() -> bool: return hud._ledger != null and hud._pages.tab == "desk"},
		{"text": "Hier stellst du die Preise ein. Lacht das Gesicht, passt der Preis. Mach das Buch dann wieder zu.", "aim": func() -> Vector2: return _mid(hud._book_close), "done": func() -> bool: return hud._ledger == null},
		{"text": "Jetzt das Beste: Geh selbst in deinen Park! Tippe auf „Besuchen“.", "aim": func() -> Vector2: return _mid(hud._main.walk), "done": func() -> bool: return hud.rig.mode == CamRig.WALK},
		{"text": "Lauf ein Stück! Hier kannst du alles, was deine Gäste auch können: fahren, essen, spielen.", "aim": _aim_walk, "done": _walked},
		{"text": "Zurück zum Bauen geht es mit „Parkchef“.", "aim": func() -> Vector2: return _mid(hud._guest_ui.get("chef")), "done": func() -> bool: return hud.rig.mode == CamRig.ORBIT},
		{"text": "Du kannst es! Unten rechts sage ich dir immer deine nächste Aufgabe. Und wenn du etwas suchst, tippe auf „Finden“! Zum Start schenke ich dir 500 Münzen.", "next": "Juhu!"},
	]
	if topic != "":
		_steps = Lessons.steps(self, topic)
	_panel = UiKit.panel(UiKit.PAPER, 28, 12)
	_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(_panel)
	var r := UiKit.row(12)
	_panel.add_child(r)
	r.add_child(TheoFace.new(96))
	var v := UiKit.col(6)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_child(v)
	_text = UiKit.label("", 21)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_text)
	var br := UiKit.row(10)
	v.add_child(br)
	_dots = UiKit.label("", 16, UiKit.SOFT)
	_dots.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	br.add_child(_dots)
	_next = UiKit.button("", "", UiKit.GREEN, func() -> void: _go(step + 1), Vector2(150, 46), 20)
	br.add_child(_next)
	br.add_child(UiKit.button("Alleine weiter" if topic == "" else "Kenn ich schon", "", UiKit.PAPER, func() -> void: finish(false), Vector2(150, 46), 17))
	_go(0)


func _go(i: int) -> void:
	step = i
	_seen = false
	_t = 0.0
	if i >= _steps.size():
		finish(true)
		return
	var s: Dictionary = _steps[i]
	_text.custom_minimum_size.x = minf(560.0, hud.root.size.x - 170.0)
	_text.text = s.text
	_dots.text = Loc.f("Schritt %d von %d", [i + 1, _steps.size()]) if _steps.size() > 1 else ""
	if topic == "":
		# am Anfang nur die Knöpfe zeigen, die schon dran waren
		hud.show_main([["-"], ["build"], ["build"], ["build"], ["build", "staff"], ["build", "staff"], ["build", "staff"], ["build", "staff", "book", "walk"]][mini(i, 7)] if i < _steps.size() - 1 else [])
	if s.has("follow"):
		hud.rig.follow_helper = s.follow
		hud.rig.dist = 18.0
	_next.visible = s.has("next")
	_next.text = s.get("next", "")
	_panel.offset_top = 150.0 if hud.root.size.x < 1000.0 else 82.0
	_fit_panel.call_deferred()
	Game.theo(s.text, true)
	if i > 0:
		Sfx.ui("page")
	if s.has("look"):
		hud.close_tray()
		hud.show_building(null)
		hud.rig.follow = null
		hud.rig.focus = s.look
		hud.rig.dist = 26.0
	if hud.rig.player:
		_from = hud.rig.player.pos


func _fit_panel() -> void:
	await get_tree().process_frame
	_panel.reset_size()
	_panel.offset_top = 150.0 if hud.root.size.x < 1000.0 else 82.0
	UiKit.bounce(_panel)


func finish(all: bool, learned := true) -> void:
	hud._guide = null
	hud.show_main([])
	hud.guide_layout()
	if topic != "":
		if learned:
			Look.learn(topic)
			if all:
				Sfx.ui("star")
		Lessons._pause = 25.0
		queue_free()
		return
	Game.stats["guide"] = 1
	if all:
		Game.earn(500)
		Fx.fireworks(hud.park, 3, Vector3(0, 0, 24))
		Sfx.ui("fanfare")
	if Game.mission < Game.missions().size() and not Game.free_mode():
		hud.say(Game.missions()[Game.mission].tip)
	queue_free()


## Steht rechts eine Infotafel, rückt der Text nach links daneben.
func _dodge() -> void:
	var x := (size.x - _panel.size.x) * 0.5
	if hud._info and is_instance_valid(hud._info) and size.x > 1000.0:
		x = minf(x, hud._info.position.x - _panel.size.x - 12.0)
	if hud._tray.visible and size.x > 1000.0:
		x = minf(hud._tray.position.x + hud._tray.size.x + 12.0, size.x - _panel.size.x - 8.0)
	_panel.position.x = maxf(8.0, x)
	# Liegt ein Buch offen, steht der Text darunter statt auf den Preisen
	var top := 150.0 if size.x < 1000.0 else 82.0
	_panel.position.y = size.y - _panel.size.y - 14.0 if hud._ledger != null else top


## So viel Platz brauchen Meldungen zusätzlich, damit sie unter dem Text erscheinen
func room() -> float:
	return 0.0 if hud._ledger != null else maxf(130.0, _panel.size.y + 18.0)


func _process(dt: float) -> void:
	_t += dt
	_dodge()
	var s: Dictionary = _steps[step] if step < _steps.size() else {}
	if s.is_empty():
		return
	if s.has("while") and not (s.while as Callable).call() and not (s.done as Callable).call():
		finish(false, step > 1)        # weggeklickt: beim nächsten Mal noch einmal
		return
	if s.has("skip") and _t > 7.0 and (s.skip as Callable).call():
		finish(true)
		return
	if s.has("done") and (s.done as Callable).call():
		_go(step + 1)
		return
	var p := Vector2(-999, -999)
	if hud._confirm == null and hud._settings == null:
		if s.has("build"):
			p = _aim_build(s.build)
		elif s.has("aim"):
			p = (s.aim as Callable).call()
		elif s.has("next"):
			p = _mid(_next)
	_at = p if _at.x < -900.0 or p.x < -900.0 else _at.lerp(p, minf(1.0, dt * 9.0))
	queue_redraw()


func _mid(c: Variant) -> Vector2:
	if is_instance_valid(c) and c is Control and (c as Control).is_visible_in_tree():
		return (c as Control).get_global_rect().get_center()
	return Vector2(-999, -999)


func _screen(p: Vector3) -> Vector2:
	var c := hud.rig.cam
	if c.is_position_behind(p):
		return Vector2(-999, -999)
	return c.unproject_position(p)


## Vom Knopf über die Karte bis zur Wiese, je nachdem, wie weit das Kind schon ist.
func _aim_build(id: String) -> Vector2:
	var d := Catalog.item(id)
	if hud.tools.tool == BuildTools.PLACE:
		if hud.tools.item != id:
			return _mid(hud._bar_done)
		var c := suggest(id)
		if Game.touch and hud.tools.ghost and hud.tools.ghost_ok:
			return _mid(hud._bar_ok)
		return _screen(Building.center_of(c, Vector2i(d.w, d.d)))
	if hud.tools.tool != BuildTools.NONE:
		return _mid(hud._bar_done)
	if hud.team.pick_btn and is_instance_valid(hud.team.pick_btn):
		return _mid(hud.team.pick_btn)
	if d.cat in ["staff", "crew", "lab"]:
		return _mid(hud.team.aim(id))
	var cat := hud.build.tab_of(id)
	if not hud._tray.visible or hud._cat != cat:
		return _mid(hud.aim_for(cat))
	return _mid(hud.build.card_of(id))


## Ein guter Bauplatz nah am Hauptweg.
func suggest(id: String) -> Vector2i:
	if _spot.has(id) and hud.park.can_place(id, _spot[id], 0) == "":
		return _spot[id]
	var d := Catalog.item(id)
	if id in Catalog.STREET:
		# auf den Weg, wo am meisten los ist
		for y in range(20, 36):
			for x in range(12, 28):
				if hud.park.is_path(Vector2i(x, y)) and hud.park.can_place(id, Vector2i(x, y), 0) == "":
					_spot[id] = Vector2i(x, y)
					return _spot[id]
	var best := Vector2i(19, 24)
	var bd := 9999.0
	for area: Rect2i in [Rect2i(8, 18, 24, 20), Rect2i(1, 1, Park.N - 2, Park.N - 2)]:
		for y in range(area.position.y, area.end.y):
			for x in range(area.position.x, area.end.x):
				var o := Vector2i(x, y)
				for r in 4:
					if hud.park.is_path(Building.gate_of(d, o, r)) and hud.park.can_place(id, o, r) == "":
						var e := Building.center_of(o, Building.rotated_size(d, r)).distance_to(Vector3(0, 0, 24))
						if e < bd:
							bd = e
							best = o
		# erst wenn am Hauptweg alles voll ist, im ganzen Park suchen
		if bd < 9000.0:
			break
	_spot[id] = best
	return best


func _aim_desk() -> Vector2:
	return _screen(Vector3(3.75, 1.6, 43.4))


func _aim_walk() -> Vector2:
	if Game.touch:
		return Vector2(120, size.y - 130)
	return Vector2(-999, -999)


func _walked() -> bool:
	var p := hud.rig.player
	if p == null:
		return hud.rig.mode == CamRig.ORBIT
	if not _seen:
		_seen = true
		_from = p.pos
	return p.pos.distance_to(_from) > 5.0


func _draw() -> void:
	if _at.x < -900.0:
		return
	var k := fmod(_t, 1.2) / 1.2
	draw_arc(_at, 30.0 + k * 26.0, 0, TAU, 40, Color(1.0, 0.8, 0.2, 1.0 - k), 7.0, true)
	draw_arc(_at, 30.0, 0, TAU, 40, Color(1.0, 0.8, 0.2, 0.9), 5.0, true)
	var b := absf(sin(_t * 4.5)) * 14.0
	# zeigt von unten, am unteren Rand von oben
	var low := _at.y > size.y - 120.0
	var tip := _at + (Vector2(6, -34 - b) if low else Vector2(6, 30 + b))
	draw_set_transform(tip, PI if low else 0.0, Vector2.ONE)
	draw_texture_rect(Catalog.icon("point"), Rect2(-37, 0, 74, 74), false)
	draw_set_transform(Vector2.ZERO)
