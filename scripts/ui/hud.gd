class_name Hud
extends CanvasLayer
## Alles, was über der Welt liegt.

signal wants_new(mode: String, demo: bool, difficulty: String)
signal wants_load
signal wants_menu

var park: Park
var tools: BuildTools
var rig: CamRig
var root := Control.new()

var _money: Label
var _guests: Label
var _mood: Label
var _mood_icon: TextureRect
var _stars: Label
var _speed: Array[Button] = []
var _top: Control
var _bottom: Control
var _tray: PanelContainer
var _tray_box: HBoxContainer
var _tray_scroll: ScrollContainer
var _cat := ""
var _cat_buttons := {}
var _bommel: Control
var _bubble: PanelContainer
var _bubble_text: Label
var _mission_bar: ProgressBar
var _mission_num: Label
var _mission_row: Control
var _say_t := 0.0
var _info: PanelContainer
var _info_b: Building
var _info_g: Guest
var _info_live: Array[Callable] = []
var _action: Control
var _special: Control
var _toasts: VBoxContainer
var _menu: Control
var _settings: Control
var _confirm: Control
var _live_t := 0.0
var _day_btn: Button
var _right: HBoxContainer
var _day_text: Label
var _day_bar: ProgressBar
var _day_icon: TextureRect
var _day_panel: Control
var _groups := {"shop": "food", "ride": "spin", "deco": "park"}   ## gewählte Untergruppe im Baumenü
var _chips: HBoxContainer
var _arrow_l: Button
var _arrow_r: Button
var _guest: Control                ## Anzeige im Besuchermodus
var _guest_ui := {}
var _act_key := ""
var _acts: Array = []
var _book: Control
var _mini: MiniGame
var _pages: ParkBook
var _party: Control
var _guide: Guide
var _lost_card: Button
var _season_key := ""
var _btn_walk: Button
var _bar_done: Button
var _bar_ok: Button
var _book_close: Button
var _ledger: Control               ## offenes Parkbuch
var _stall: Control                ## Speisekarte einer Bude
var _stall_shop: Shop
var _dark: ColorRect               ## Nacht im Hotel


func _ready() -> void:
	layer = 5
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_dark = ColorRect.new()
	_dark.color = Color(0.06, 0.05, 0.2, 0.0)
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_dark)
	_build_top()
	_build_bottom()
	_build_bommel()
	_toasts = UiKit.col(8)
	_toasts.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toasts.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toasts.offset_top = 96
	root.add_child(_toasts)
	Game.money_changed.connect(_on_money)
	Game.toast.connect(toast)
	Game.say.connect(say)
	Game.stats_changed.connect(_on_stats)
	Game.mission_changed.connect(_refresh_mission)
	Game.mission_done.connect(_on_mission_done)
	Game.unlocked.connect(_on_unlocked)
	tools.tool_changed.connect(_on_tool)
	tools.coaster_changed.connect(_refresh_track_bar)
	tools.selected.connect(show_building)
	tools.guest_selected.connect(show_guest)
	tools.desk_selected.connect(func() -> void: open_park_book("desk"))
	park.director.day_over.connect(_on_day_over)
	park.director.goal_changed.connect(_refresh_day)
	park.research.finished.connect(_invented)
	park.season.changed.connect(_season_news)
	park.season.found.connect(_hunt_news)
	park.crowd.child_lost.connect(_child_lost)
	park.crowd.lost_helped.connect(_lost_helped)
	park.crowd.lost_found.connect(_lost_found)
	park.director.weather_changed.connect(func(_k: String) -> void: _refresh_day())
	get_viewport().size_changed.connect(_fit)
	_fit()
	_show_game(false)


func _fit() -> void:
	var s := Vector2(get_window().size)
	var w := get_window()
	var base := Vector2i(1280, 720)
	if s.x < s.y:
		base = Vector2i(760, 1200)
	elif Game.touch or s.y < 560:
		base = Vector2i(1120, 630)
	if w.content_scale_size != base:
		w.content_scale_size = base
	var narrow := base.x < 1000
	for c: String in _cat_buttons:
		(_cat_buttons[c] as Button).custom_minimum_size = Vector2(82, 88) if narrow else Vector2(118, 98)
		((_cat_buttons[c] as Button).get_meta("label") as Label).add_theme_font_size_override("font_size", 11 if narrow else 16)
	_right.offset_top = 80.0 if narrow else 12.0
	_bommel.offset_top = 150.0 if narrow else 80.0
	_toasts.offset_top = (270.0 if narrow else 96.0) + (130.0 if _guide else 0.0)
	_day_btn.offset_top = 148.0 if narrow else 12.0
	_day_btn.offset_bottom = _day_btn.offset_top + 58.0
	_day_btn.offset_left = -290.0 if narrow else 500.0
	_day_btn.anchor_left = 1.0 if narrow else 0.0
	_day_btn.anchor_right = _day_btn.anchor_left
	var dw := 158.0 if base.x == 1120 else 276.0
	_day_btn.custom_minimum_size.x = dw
	_day_bar.visible = dw > 200.0
	_day_btn.offset_right = _day_btn.offset_left + dw
	_tray_size.call_deferred()


func _safe(c: Control, preset: int, l: float, t: float, r: float, b: float) -> void:
	c.set_anchors_preset(preset)
	c.offset_left = l
	c.offset_top = t
	c.offset_right = r
	c.offset_bottom = b


# --- Oben ----------------------------------------------------------------------

func _build_top() -> void:
	_top = Control.new()
	_top.set_anchors_preset(Control.PRESET_FULL_RECT)
	_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_top)
	var left := UiKit.panel(UiKit.PAPER, 30, 8)
	_safe(left, Control.PRESET_TOP_LEFT, 14, 12, 14, 12)
	_top.add_child(left)
	var r := UiKit.row(8)
	left.add_child(r)
	r.add_child(UiKit.icon("coin", 40))
	_money = UiKit.label("8.000", 28, UiKit.INK, UiKit.bold)
	_money.custom_minimum_size.x = 92
	r.add_child(_money)
	r.add_child(UiKit.icon("people", 38))
	_guests = UiKit.label("0", 26, UiKit.INK, UiKit.bold)
	_guests.custom_minimum_size.x = 44
	r.add_child(_guests)
	_mood_icon = UiKit.icon("smile", 38)
	r.add_child(_mood_icon)
	_mood = UiKit.label("80 %", 26, UiKit.INK, UiKit.bold)
	_mood.custom_minimum_size.x = 70
	r.add_child(_mood)
	r.add_child(UiKit.icon("star", 38))
	_stars = UiKit.label("0", 26, UiKit.INK, UiKit.bold)
	_stars.custom_minimum_size.x = 34
	r.add_child(_stars)

	_day_btn = Button.new()
	UiKit.style_button(_day_btn, UiKit.PAPER, 28, 8)
	_day_btn.custom_minimum_size = Vector2(276, 58)
	_day_btn.offset_bottom = 70
	_day_btn.pressed.connect(func() -> void:
		Sfx.ui("click")
		open_day())
	_top.add_child(_day_btn)
	var dr := UiKit.row(8)
	dr.set_anchors_preset(Control.PRESET_FULL_RECT)
	dr.offset_left = 12
	dr.offset_right = -10
	dr.offset_bottom = -6
	_day_btn.add_child(dr)
	_day_icon = UiKit.icon("calendar", 38)
	dr.add_child(_day_icon)
	_day_text = UiKit.label("Tag 1", 22, UiKit.INK, UiKit.bold)
	dr.add_child(_day_text)
	_day_bar = UiKit.bar(0, UiKit.BLUE, 110, 16)
	_day_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dr.add_child(_day_bar)

	var right := UiKit.row(8)
	_right = right
	right.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	right.offset_right = -14
	right.offset_left = -14
	right.offset_top = 12
	_top.add_child(right)
	var sp := [["pause", 0.0, "Pause"], ["play", 1.0, "Normal"], ["fast", 3.0, "Schnell"]]
	for i in 3:
		var v: float = sp[i][1]
		var b := UiKit.button("", sp[i][0], UiKit.PAPER, func() -> void: set_speed(v), Vector2(56, 58), 20, sp[i][2])
		b.set_meta("v", v)
		_speed.push_back(b)
		right.add_child(b)
	right.add_child(UiKit.button("", "chart", UiKit.PAPER, func() -> void: open_park_book("today"), Vector2(58, 58), 20, "Parkbuch: Kasse, Geld, Hitliste (B)"))
	right.add_child(UiKit.button("", "party", UiKit.PAPER, open_party, Vector2(58, 58), 20, "Feiern: Feuerwerk und Parade"))
	_btn_walk = UiKit.button("", "scooter", UiKit.PAPER, func() -> void: _enter_walk(), Vector2(58, 58), 20, "Selbst Besucher sein")
	right.add_child(_btn_walk)
	right.add_child(UiKit.button("", "menu", UiKit.PAPER, func() -> void: open_settings(), Vector2(58, 58), 20, "Einstellungen"))
	set_speed(1.0)


func set_speed(v: float) -> void:
	Game.speed = v
	for b in _speed:
		UiKit.style_button(b, UiKit.YELLOW if b.get_meta("v") == v else UiKit.PAPER)


func _on_money(_a: int, delta: int) -> void:
	_money.text = "viel!" if Game.free_mode() else UiKit.num(Game.money)
	if delta <= -100:
		UiKit.bounce(_money)
	if Game.money < 0 and not Game.free_mode():
		say(park.director.bail_out())
		_money.text = UiKit.num(Game.money)
		Sfx.ui("star")
	_refresh_cards()


func _on_stats() -> void:
	_guests.text = str(Game.guests)
	_mood.text = "%d %%" % int(round(Game.happiness))
	_mood_icon.texture = Catalog.icon("smile" if Game.happiness > 62 else "meh" if Game.happiness > 38 else "sad")
	_stars.text = "alle" if Game.free_mode() else str(Game.stars)
	_refresh_mission()
	_refresh_day()


## Feiern: Feuerwerk, Parade und die tägliche Abendparade.
func open_party() -> void:
	if _party:
		close_party()
		return
	close_tray()
	show_building(null)
	_party = UiKit.panel(UiKit.PAPER, 28, 14)
	_party.anchor_left = 1.0
	_party.anchor_right = 1.0
	_party.offset_left = -14
	_party.offset_right = -14
	_party.offset_top = 150 if root.size.x < 1000.0 else 84
	_party.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	root.add_child(_party)
	var v := UiKit.col(8)
	_party.add_child(v)
	v.add_child(UiKit.label("Lass uns feiern!", 24, UiKit.INK, UiKit.bold))
	v.add_child(UiKit.button("Feuerwerk   200", "firework", Color("6f6ad6"), func() -> void:
		_firework()
		close_party(), Vector2(310, 60), 21))
	v.add_child(UiKit.button("Parade   %s" % UiKit.num(park.parade.cost()), "parade", UiKit.PINK, _start_parade, Vector2(310, 60), 21))
	var b: Button
	b = UiKit.button(" ", "moon", UiKit.PAPER, func() -> void:
		park.parade.daily = not park.parade.daily
		b.text = "Jeden Abend: %s" % ("Ja" if park.parade.daily else "Nein")
		UiKit.style_button(b, UiKit.GREEN if park.parade.daily else UiKit.PAPER), Vector2(310, 54), 19)
	b.text = "Jeden Abend: %s" % ("Ja" if park.parade.daily else "Nein")
	UiKit.style_button(b, UiKit.GREEN if park.parade.daily else UiKit.PAPER)
	v.add_child(b)
	v.add_child(UiKit.label("Nach einer Parade kommen den\nganzen Tag mehr Besucher.", 16, UiKit.SOFT))
	UiKit.bounce.call_deferred(_party)


func close_party() -> void:
	if _party:
		_party.queue_free()
		_party = null


func _start_parade() -> void:
	if not Game.can_pay(park.parade.cost()):
		toast("Eine Parade kostet %s Münzen." % UiKit.num(park.parade.cost()), "money")
		Sfx.ui("error")
		return
	var err := park.parade.start()
	if err != "":
		toast(err, "path")
		return
	Game.pay(park.parade.cost(), "other")
	close_party()
	rig.follow = null
	rig.focus = Vector3(0, 0, 36)
	rig.dist = 30.0


func _firework() -> void:
	if not Game.can_pay(200):
		toast("Dafür reicht das Geld noch nicht!", "money")
		return
	Game.pay(200, "other")
	Fx.fireworks(park, 9, rig.focus)
	park.crowd.cheer_all()


# --- Unten ---------------------------------------------------------------------

func _build_bottom() -> void:
	_bottom = Control.new()
	_bottom.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_bottom)
	var bar := UiKit.row(10)
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bar.offset_bottom = -14
	bar.offset_top = -14
	_bottom.add_child(bar)
	for c: String in Catalog.CATS:
		var d: Dictionary = Catalog.CATS[c]
		var b := Button.new()
		b.custom_minimum_size = Vector2(124, 98)
		UiKit.style_button(b, d.color)
		b.pressed.connect(func() -> void:
			Sfx.ui("click")
			_on_cat(c))
		var v := UiKit.col(0)
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.offset_bottom = -7
		v.offset_top = 4
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		var ic := UiKit.icon(d.icon, 54)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(ic)
		var l := UiKit.label(d.name, 17, Color.WHITE, UiKit.bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		b.add_child(v)
		bar.add_child(b)
		b.set_meta("label", l)
		_cat_buttons[c] = b
	_tray = UiKit.panel(UiKit.PAPER, 28, 12)
	_tray.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_tray.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_tray.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_tray.offset_bottom = -124
	_tray.offset_top = -124
	_tray_scroll = ScrollContainer.new()
	_tray_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tray_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var tv := UiKit.col(8)
	_tray.add_child(tv)
	_chips = UiKit.row(8)
	_chips.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.add_child(_chips)
	var th := UiKit.row(6)
	tv.add_child(th)
	_arrow_l = UiKit.button("", "minus", UiKit.PAPER, func() -> void: _scroll_tray(-1), Vector2(44, 120), 20)
	_arrow_r = UiKit.button("", "minus", UiKit.PAPER, func() -> void: _scroll_tray(1), Vector2(44, 120), 20)
	_arrow_l.icon = null
	_arrow_r.icon = null
	_arrow_l.text = "<"
	_arrow_r.text = ">"
	th.add_child(_arrow_l)
	th.add_child(_tray_scroll)
	th.add_child(_arrow_r)
	_tray_box = UiKit.row(10)
	_tray_scroll.add_child(_tray_box)
	_tray.visible = false
	_bottom.add_child(_tray)
	_action = Control.new()
	_action.set_anchors_preset(Control.PRESET_FULL_RECT)
	_action.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_action)
	_special = Control.new()
	_special.set_anchors_preset(Control.PRESET_FULL_RECT)
	_special.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_special)


func _on_cat(c: String) -> void:
	show_building(null)
	if c == "path":
		close_tray()
		tools.erase = false
		tools.set_tool(BuildTools.NONE if tools.tool == BuildTools.PATH else BuildTools.PATH)
		return
	if c == "trash":
		close_tray()
		tools.set_tool(BuildTools.NONE if tools.tool == BuildTools.TRASH else BuildTools.TRASH)
		return
	if _tray.visible and _cat == c:
		close_tray()
		return
	if tools.tool != BuildTools.NONE:
		tools.set_tool(BuildTools.NONE)
	open_tray(c)


func close_tray() -> void:
	_tray.visible = false
	_cat = ""


func open_tray(c: String) -> void:
	_cat = c
	for k in _tray_box.get_children():
		k.queue_free()
		_tray_box.remove_child(k)
	for k in _chips.get_children():
		k.queue_free()
		_chips.remove_child(k)
	var groups: Dictionary = {"shop": Catalog.GROUPS, "ride": Catalog.RIDE_GROUPS, "deco": Catalog.DECO_GROUPS}.get(c, {})
	_chips.visible = not groups.is_empty()
	for g: String in groups:
		var fresh := Catalog.ids(c).filter(func(k: String) -> bool: return Catalog.item(k).get("group", "park") == g and Game.is_unlocked(k)).size()
		var chip := UiKit.button("%s %d" % [groups[g], fresh], "", UiKit.YELLOW if g == _groups[c] else UiKit.PAPER, func() -> void:
			_groups[c] = g
			open_tray(c), Vector2(130, 48) if root.size.x > 900.0 else Vector2(104, 46), 20 if root.size.x > 900.0 else 15)
		chip.set_meta("group", g)
		_chips.add_child(chip)
	var ids := Catalog.ids(c) + (Catalog.ids("lab") if c == "staff" else [])
	if not groups.is_empty():
		ids = ids.filter(func(k: String) -> bool: return Catalog.item(k).get("group", "park") == _groups[c])
	# Freigeschaltetes zuerst
	ids.sort_custom(func(x: String, y: String) -> bool: return Catalog.item(x).get("stars", 0) < Catalog.item(y).get("stars", 0))
	for id: String in ids:
		_tray_box.add_child(_card(id))
	_tray.visible = true
	_tray_scroll.scroll_horizontal = 0
	_tray_size()
	UiKit.bounce.call_deferred(_tray)


func _tray_size() -> void:
	if _tray == null or not _tray.visible:
		return
	var want := _tray_box.get_combined_minimum_size()
	var room := root.size.x - 60.0
	var more := want.x > room
	_arrow_l.visible = more
	_arrow_r.visible = more
	_tray_scroll.custom_minimum_size = Vector2(minf(want.x, room - (112.0 if more else 0.0)), want.y)
	_tray.reset_size()


func _scroll_tray(d: int) -> void:
	var tw := create_tween()
	tw.tween_property(_tray_scroll, "scroll_horizontal", _tray_scroll.scroll_horizontal + d * int(_tray_scroll.size.x * 0.8), 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _refresh_cards() -> void:
	if not _tray.visible:
		return
	for b in _tray_box.get_children():
		if b.has_meta("price"):
			(b.get_meta("price") as Label).add_theme_color_override("font_color", UiKit.INK if Game.can_pay(b.get_meta("cost")) else Color("e2455a"))


func _card(id: String) -> Control:
	var d := Catalog.item(id)
	var free := Game.is_unlocked(id)
	var cost := _cost(id)
	var owned := park.extras.has(id) or id == "land" and Park.land >= 3
	var b := Button.new()
	b.custom_minimum_size = Vector2(142, 172)
	b.set_meta("id", id)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	UiKit.style_button(b, Color("eaf6ff") if free else Color("e4e0ec"), 22, 6)
	b.tooltip_text = d.get("text", "")
	var v := UiKit.col(0)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_top = 4
	v.offset_bottom = -9
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var p := UiKit.pic(load("res://assets/thumbs/%s.png" % id), 104)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(p)
	var n := UiKit.label(d.name, 17, UiKit.INK, UiKit.bold)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(n)
	var r := UiKit.row(4)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	if free and owned:
		r.add_child(UiKit.icon("ok", 22))
		r.add_child(UiKit.label("Fertig", 18, UiKit.INK, UiKit.bold))
	elif free:
		r.add_child(UiKit.icon("coin", 22))
		var pr := UiKit.label(UiKit.num(cost), 18, UiKit.INK if Game.can_pay(cost) else Color("e2455a"), UiKit.bold)
		r.add_child(pr)
		b.set_meta("price", pr)
		b.set_meta("cost", cost)
		if d.cat == "staff" and park.staff.count(id) > 0:
			r.add_child(UiKit.label("  (%d da)" % park.staff.count(id), 16, UiKit.SOFT))
	else:
		p.modulate = Color(0.25, 0.2, 0.4, 0.45)
		r.add_child(UiKit.icon("lock", 22))
		r.add_child(UiKit.label("ab %d" % d.stars, 18, UiKit.SOFT, UiKit.bold))
		r.add_child(UiKit.icon("star", 22))
	v.add_child(r)
	b.add_child(v)
	if park.director.trend == id and free:
		var tl := UiKit.panel(UiKit.PINK, 12, 4)
		tl.position = Vector2(6, 4)
		tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tl.add_child(UiKit.label("Trend!", 15, Color.WHITE, UiKit.bold))
		b.add_child(tl)
	b.pressed.connect(func() -> void:
		if _tray_scroll.get_meta("dragging", false):
			return
		Sfx.ui("click")
		_pick_card(id))
	return b


func _cost(id: String) -> int:
	if id == "land":
		return Park.LAND_COST[mini(3, Park.land + 1)]
	return Catalog.item(id).cost


func _pick_card(id: String) -> void:
	var d := Catalog.item(id)
	if not Game.is_unlocked(id):
		toast("%s gibt es ab %d Sternen. Löse Bommels Aufgaben!" % [d.name, d.stars], "lock")
		Sfx.ui("error")
		return
	if park.extras.has(id) or id == "land" and Park.land >= 3:
		toast("Das hast du schon!" if id != "land" else "Größer geht die Insel nicht.", "ok")
		return
	if not Game.can_pay(_cost(id)):
		toast("Dafür brauchst du %s Münzen. Fleißig sparen!" % UiKit.num(_cost(id)), "money")
		Sfx.ui("error")
		return
	if d.has("fixed"):
		_ask_fixed(id)
		return
	if d.cat == "staff":
		park.staff.hire(id)
		Sfx.ui("star")
		toast("%s ist jetzt im Team!" % d.name, "party")
		open_tray("staff")
		return
	close_tray()
	tools.set_tool(BuildTools.PLACE, id)


## Anreisewege und neues Land: erst fragen, dann zuschauen, wie es entsteht.
func _ask_fixed(id: String) -> void:
	var d := Catalog.item(id)
	var what: String = d.text
	if id == "land":
		var g: int = 40 + 2 * Island.GROW[Park.land + 1]
		what = "Die Insel wächst auf %d mal %d Felder.\nDas ist richtig viel neuer Platz!" % [g, g]
	_dialog("%s\n%s\n\nKostet %s Münzen" % [d.name, what, UiKit.num(_cost(id))], "island" if id == "land" else "hotel", "Kaufen!", func() -> void:
		close_tray()
		if id == "land":
			_grow_island()
		elif Game.can_pay(d.cost):
			rig.focus = {"travel_bus": Vector3(16, 0, 46), "travel_train": Vector3(-18, 0, 46), "travel_ship": Vector3(0, 0, 60)}[id]
			rig.dist = 42.0
			rig.pitch = 0.5
			rig.yaw = 0.25
			park.add_extra(id)
			Sfx.ui("fanfare")
			Fx.fireworks(park, 3, rig.focus)
			toast("%s ist eröffnet!" % d.name, "party", 5.0)
			Game.save_game(), true)


func _grow_island() -> void:
	if not park.buy_land():
		return
	var g: float = Island.GROW[Park.land] * 2.0
	rig.focus = Vector3(0, 0, -g)
	rig.pitch = 0.85
	rig.yaw = 0.2
	rig.dist = 120.0 + g * 3.0
	Sfx.ui("horn")
	Sfx.ui("boom")
	for i in 14:
		var tw := park.create_tween()
		tw.tween_interval(i * 0.28)
		tw.tween_callback(func() -> void:
			var a := randf() * TAU
			Fx.burst(park, Vector3(cos(a) * (62.0 + g), 0.5, sin(a) * (62.0 + g) - g), "dust", 5.0)
			Sfx.ui("splash", 0.4))
	await get_tree().create_timer(5.2).timeout
	Fx.fireworks(park, 10, Vector3(0, 6, -g))
	Sfx.ui("fanfare")
	park.crowd.cheer_all()
	toast("Deine Insel ist gewachsen!", "island", 6.0)
	Game.speak("Deine Insel ist gewachsen!")
	Game.save_game()


# --- Werkzeugleisten --------------------------------------------------------------

func _on_tool() -> void:
	for c in _action.get_children():
		c.queue_free()
	for c: String in _cat_buttons:
		(_cat_buttons[c] as Button).modulate = Color.WHITE
	var on := tools.tool != BuildTools.NONE
	_bottom.visible = not on
	if not on:
		return
	show_building(null)
	close_tray()
	var bar := UiKit.row(12)
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bar.offset_bottom = -16
	bar.offset_top = -16
	_action.add_child(bar)
	var done := func() -> void: tools.set_tool(BuildTools.NONE)
	match tools.tool:
		BuildTools.PLACE:
			var d := Catalog.item(tools.item)
			bar.add_child(_hint(d.name, "Tippe auf die Wiese, dann auf Bauen!" if Game.touch else "Klick zum Bauen, rechte Maustaste dreht.", load("res://assets/thumbs/%s.png" % tools.item)))
			bar.add_child(UiKit.button("Drehen", "rotate", UiKit.BLUE, tools.rotate_item, Vector2(150, 76)))
			if Game.touch:
				_bar_ok = UiKit.button("Bauen", "ok", UiKit.GREEN, tools.confirm, Vector2(150, 76))
				bar.add_child(_bar_ok)
			_bar_done = UiKit.button("Fertig", "", UiKit.PINK, done, Vector2(110, 76))
			bar.add_child(_bar_done)
		BuildTools.PATH:
			bar.add_child(_hint("Wege", "Ziehe mit dem Finger über die Wiese." if Game.touch else "Halte die Maus gedrückt und ziehe einen Weg.", Catalog.icon("path")))
			var lay := UiKit.button("Malen", "path", UiKit.YELLOW if not tools.erase else UiKit.PAPER, func() -> void:
				tools.erase = false
				_on_tool(), Vector2(140, 76))
			var era := UiKit.button("Löschen", "broom", UiKit.YELLOW if tools.erase else UiKit.PAPER, func() -> void:
				tools.erase = true
				_on_tool(), Vector2(150, 76))
			bar.add_child(lay)
			bar.add_child(era)
			bar.add_child(UiKit.button("Fertig", "ok", UiKit.GREEN, done, Vector2(140, 76)))
		BuildTools.TRASH:
			bar.add_child(_hint("Abreißen", "Tippe auf Deko, Buden oder Wege.", Catalog.icon("trash")))
			bar.add_child(UiKit.button("Fertig", "ok", UiKit.GREEN, done, Vector2(140, 76)))
		BuildTools.TRACK:
			_build_track_bar(bar)


func _hint(title: String, text: String, t: Texture2D) -> Control:
	var p := UiKit.panel(UiKit.PAPER, 24, 10)
	var r := UiKit.row(10)
	p.add_child(r)
	r.add_child(UiKit.pic(t, 58))
	var v := UiKit.col(0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(UiKit.label(title, 22, UiKit.INK, UiKit.bold))
	v.add_child(UiKit.label(text, 16, UiKit.SOFT))
	r.add_child(v)
	return p


var _track_ui := {}

func _build_track_bar(bar: HBoxContainer) -> void:
	_track_ui.clear()
	bar.add_child(UiKit.button("Zauber-\nstrecke", "magic", Color("b388ff"), tools.track_magic, Vector2(172, 84), 20, "Baut dir eine fertige Strecke"))
	var lb := UiKit.button("Looping", "loop", UiKit.PAPER, tools.track_loop, Vector2(150, 84), 21, "Der nächste Punkt wird ein Looping")
	bar.add_child(lb)
	_track_ui["loop"] = lb
	var hp := UiKit.panel(UiKit.PAPER, 24, 8)
	var hr := UiKit.row(8)
	hp.add_child(hr)
	hr.add_child(UiKit.button("", "down", UiKit.BLUE, func() -> void: tools.track_height(-1.0), Vector2(64, 66)))
	var hv := UiKit.col(-4)
	hv.alignment = BoxContainer.ALIGNMENT_CENTER
	var hl := UiKit.label("5 m", 28, UiKit.INK, UiKit.bold)
	hl.custom_minimum_size.x = 70
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hv.add_child(hl)
	var hs := UiKit.label("Höhe", 15, UiKit.SOFT)
	hs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hv.add_child(hs)
	hr.add_child(hv)
	hr.add_child(UiKit.button("", "up", UiKit.BLUE, func() -> void: tools.track_height(1.0), Vector2(64, 66)))
	bar.add_child(hp)
	_track_ui["h"] = hl
	bar.add_child(UiKit.button("", "undo", UiKit.ORANGE, tools.track_undo, Vector2(76, 84), 20, "Punkt wegnehmen"))
	bar.add_child(UiKit.button("Fertig", "finish", UiKit.GREEN, tools.finish_track, Vector2(150, 84)))
	bar.add_child(UiKit.button("", "cancel", UiKit.PAPER, func() -> void: tools.set_tool(BuildTools.NONE), Vector2(66, 84), 20, "Später weiterbauen"))
	var st := UiKit.panel(UiKit.PAPER, 24, 10)
	st.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	st.grow_horizontal = Control.GROW_DIRECTION_BOTH
	st.grow_vertical = Control.GROW_DIRECTION_BEGIN
	st.offset_bottom = -116
	st.offset_top = -116
	var sr := UiKit.row(8)
	st.add_child(sr)
	_action.add_child(st)
	_track_ui["stats"] = sr
	_refresh_track_bar()


func _refresh_track_bar() -> void:
	if tools.tool != BuildTools.TRACK or tools.coaster == null or not _track_ui.has("h"):
		return
	var c := tools.coaster
	(_track_ui["h"] as Label).text = "%d m" % int(round(tools.cur_h))
	UiKit.style_button(_track_ui["loop"], UiKit.YELLOW if tools.loop_armed else UiKit.PAPER)
	var r: HBoxContainer = _track_ui["stats"]
	for k in r.get_children():
		k.queue_free()
	if c.points.size() < 3:
		r.add_child(UiKit.icon("info", 34))
		var txt := "Tippe auf die Wiese: Jeder Punkt macht die Strecke länger. Noch %d!" % (3 - c.points.size())
		if tools.loop_armed:
			txt = "Tippe dorthin, wo der Looping stehen soll."
		r.add_child(UiKit.label(txt, 20))
		return
	if c.track.bad_count > 0:
		r.add_child(UiKit.icon("warn", 34))
		r.add_child(UiKit.label("Rot = hier ist etwas im Weg. Baue dort höher!", 20, Color("d8354f"), UiKit.bold))
		return
	for e: Array in [["ruler", "%d m" % int(c.track.length)], ["height", "%d m hoch" % int(c.track.max_h)], ["speed", "%d km/h" % int(c.track.max_v * 3.6)], ["loop", str(c.track.loops)], ["coin", UiKit.num(maxi(0, int(c.track.length * 6.0) - c.paid))]]:
		r.add_child(UiKit.icon(e[0], 32))
		r.add_child(UiKit.label(e[1] + "  ", 20, UiKit.INK, UiKit.bold))
	r.add_child(UiKit.label("Spaß", 20))
	r.add_child(UiKit.bar(c.track.fun / 100.0, UiKit.PINK, 120))


# --- Bommel und Aufgaben ------------------------------------------------------------

func _build_bommel() -> void:
	_bommel = UiKit.row(6)
	_safe(_bommel, Control.PRESET_TOP_LEFT, 10, 80, 10, 80)
	root.add_child(_bommel)
	var face := UiKit.pic(load("res://assets/thumbs/bommel.png"), 104)
	face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	face.mouse_filter = Control.MOUSE_FILTER_STOP
	face.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			Sfx.ui("swish")
			UiKit.bounce(face)
			if Game.mission < Game.MISSIONS.size() and not Game.free_mode():
				say(Game.MISSIONS[Game.mission].tip)
			else:
				say(["Hihi, das kitzelt!", "Bau doch mal ein Feuerwerk!", "Ich hab heute schon drei Eis gegessen.", "Tippe oben auf das Männchen, dann bist du selbst Besucher!"].pick_random()))
	_bommel.add_child(face)
	_bubble = UiKit.panel(UiKit.PAPER, 24, 14)
	_bubble.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_bommel.add_child(_bubble)
	var v := UiKit.col(6)
	_bubble.add_child(v)
	_bubble_text = UiKit.label("", 19)
	_bubble_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bubble_text.custom_minimum_size.x = 262
	v.add_child(_bubble_text)
	_mission_row = UiKit.row(8)
	v.add_child(_mission_row)
	_mission_bar = UiKit.bar(0, UiKit.GREEN, 180)
	_mission_row.add_child(_mission_bar)
	_mission_num = UiKit.label("0/1", 18, UiKit.SOFT, UiKit.bold)
	_mission_row.add_child(_mission_num)


func say(text: String) -> void:
	_say_t = 4.0 + text.length() * 0.075
	_bubble_text.text = text
	_mission_row.visible = false
	_bubble.visible = true
	_bubble.reset_size()
	UiKit.bounce.call_deferred(_bubble)
	Game.speak(text)


func _refresh_mission() -> void:
	if _say_t > 0.0:
		return
	if Game.free_mode() or Game.mission >= Game.MISSIONS.size():
		_bubble.visible = false
		return
	var m: Dictionary = Game.MISSIONS[Game.mission]
	var p := Game.progress()
	_bubble.visible = true
	if _bubble_text.text != m.text:
		_bubble_text.text = m.text
		_bubble.reset_size()
	_mission_row.visible = true
	_mission_bar.value = float(p) / m.need
	_mission_num.text = "%d/%d" % [mini(p, m.need), m.need]


func _on_mission_done(text: String, reward: int) -> void:
	Sfx.ui("fanfare")
	var p := UiKit.panel(UiKit.YELLOW, 34, 22)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := UiKit.col(4)
	p.add_child(v)
	var s := UiKit.icon("star", 120)
	s.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(s)
	for e: Array in [["Geschafft!", 46], [text, 22]]:
		var l := UiKit.label(e[0], e[1], UiKit.INK, UiKit.bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	var r := UiKit.row(8)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_child(UiKit.icon("coin", 36))
	r.add_child(UiKit.label("+" + UiKit.num(reward), 30, UiKit.INK, UiKit.bold))
	v.add_child(r)
	root.add_child(p)
	UiKit.bounce.call_deferred(p)
	Fx.burst(park, rig.focus + Vector3.UP * 5.0, "confetti")
	var tw := p.create_tween()
	tw.tween_interval(3.0)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)


func _on_unlocked(ids: Array) -> void:
	await get_tree().create_timer(3.4).timeout
	var names := []
	for id: String in ids:
		names.push_back(Catalog.item(id).name)
	toast("Neu freigeschaltet: " + ", ".join(names), "gift", 6.0)
	Sfx.ui("page")


func toast(text: String, icon: String, secs := 3.0) -> void:
	while _toasts.get_child_count() > 2:
		var o := _toasts.get_child(0)
		_toasts.remove_child(o)
		o.queue_free()
	var p := UiKit.panel(UiKit.PAPER, 24, 10)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r := UiKit.row(8)
	p.add_child(r)
	r.add_child(UiKit.icon(icon, 34))
	var l := UiKit.label(text, 20)
	if root.size.x < 900:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 520
	r.add_child(l)
	_toasts.add_child(p)
	UiKit.bounce.call_deferred(p)
	var tw := p.create_tween()
	tw.tween_interval(secs)
	tw.tween_property(p, "modulate:a", 0.0, 0.35)
	tw.tween_callback(p.queue_free)


# --- Infotafel -------------------------------------------------------------------

func _new_info() -> VBoxContainer:
	if _info:
		_info.queue_free()
	_info_live.clear()
	_info = UiKit.panel(UiKit.PAPER, 28, 16)
	_info.anchor_left = 1.0
	_info.anchor_right = 1.0
	_info.offset_left = -14
	_info.offset_right = -14
	_info.offset_top = 84
	_info.offset_bottom = 84
	_info.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	root.add_child(_info)
	var v := UiKit.col(7)
	v.custom_minimum_size.x = 286
	_info.add_child(v)
	UiKit.bounce.call_deferred(_info)
	return v


func show_building(b: Building) -> void:
	if _info:
		_info.queue_free()
		_info = null
	if _info_b and is_instance_valid(_info_b):
		if _info_b is Landmark:
			(_info_b as Landmark).ring(false)
		_info_b.mat.set_shader_parameter("flash", 0.0)
	_info_b = b
	_info_g = null
	rig.follow = null
	if b == null:
		return
	close_tray()
	b.mat.set_shader_parameter("flash", 0.35)
	var tw := b.create_tween()
	tw.tween_method(func(x: float) -> void: b.mat.set_shader_parameter("flash", x), 0.6, 0.0, 0.7)
	var v := _new_info()
	var head := UiKit.row(10)
	v.add_child(head)
	head.add_child(UiKit.pic(load("res://assets/thumbs/%s.png" % b.id), 72))
	var hv := UiKit.col(0)
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(hv)
	hv.add_child(UiKit.label(b.title(), 24 if b.title().length() < 15 else 18, UiKit.INK, UiKit.bold))
	if b.level > 1:
		var lr := UiKit.row(2)
		for i in b.level:
			lr.add_child(UiKit.icon("level", 24))
		hv.add_child(lr)
	var stl := UiKit.label("", 17, UiKit.SOFT)
	hv.add_child(stl)
	var x := UiKit.button("", "cancel", UiKit.PAPER, func() -> void: show_building(null), Vector2(46, 46))
	x.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	head.add_child(x)
	if b is Landmark:
		_landmark_info(v, b as Landmark, stl)
		return
	if b is Ride:
		var r := b as Ride
		var fix := UiKit.button("Selbst reparieren!", "repair", UiKit.ORANGE, func() -> void: _tap_repair(r), Vector2(286, 66))
		v.add_child(fix)
		if r is StageRide and r.id == "stage":
			v.add_child(UiKit.button("Selbst auftreten!", "stage", UiKit.YELLOW, start_star, Vector2(286, 56), 23))
		var go := UiKit.button("Zuschauen!" if r is StageRide else "Mitfahren!", "camera", UiKit.PINK, func() -> void: _enter_ride(r), Vector2(286, 62), 27)
		v.add_child(go)
		if r is Coaster:
			v.add_child(UiKit.button("Strecke umbauen", "ride", UiKit.BLUE, func() -> void: tools.edit_track(r as Coaster), Vector2(286, 50), 20))
		_info_live.push_back(func() -> void:
			fix.visible = r.state == Ride.BROKEN
			go.visible = r.state != Ride.BROKEN and (not r is Coaster or (r as Coaster).finished_track)
			if r.shut_reason() in ["works", "closed"]:
				stl.text = "Umbau läuft" if r.works > 0.0 else "Geschlossen"
			elif not park.connected(r):
				stl.text = "Kein Weg zum Eingang!"
			elif r is Coaster and not (r as Coaster).finished_track:
				stl.text = "Strecke fehlt noch"
			else:
				stl.text = ["%d warten, steigt ein" % r.queue.size(), "Fährt! %d warten" % r.queue.size(), "Alle steigen aus", "Kaputt!"][r.state])
	elif b is Shop:
		var s := b as Shop
		var fix2 := UiKit.button("Selbst reparieren!", "repair", UiKit.ORANGE, func() -> void: _tap_repair(s), Vector2(286, 62))
		v.add_child(fix2)
		_info_live.push_back(func() -> void:
			var why := s.shut_reason()
			fix2.visible = why in ["broken", "dirty"]
			fix2.text = "Selbst reparieren!" if why == "broken" else "Selbst putzen!"
			stl.text = {"works": "Umbau läuft", "broken": "Kaputt! Schraubi kommt", "dirty": "Zu schmutzig! Putzi kommt", "closed": "Geschlossen", "": "Offen, %d warten" % s.line.size() if park.connected(b) else "Kein Weg zum Eingang!"}[why])
	elif b is Hotel:
		_info_live.push_back(func() -> void: stl.text = "Kein Weg zum Eingang!" if not park.connected(b) else "%d von %d Betten belegt" % [(b as Hotel).sleepers.size(), (b as Hotel).beds()])
	elif b is Lab:
		v.add_child(UiKit.button("Was erfinden wir?", "idea", UiKit.PINK, open_park_book.bind("lab"), Vector2(286, 62), 23))
		_info_live.push_back(func() -> void: stl.text = "Kein Weg zum Eingang!" if not park.connected(b) else "Tüftelt an: %s" % Research.title(park.research.now) if park.research.busy() else "Wartet auf eine Idee")
	elif b is AirPad:
		_info_live.push_back(func() -> void: stl.text = "Bringt Besucher aus der Luft" if park.connected(b) else "Kein Weg zum Eingang!")
	if b.level < Catalog.MAX_LEVEL and b.works <= 0.0:
		var up := UiKit.button("%s-Umbau  %s" % [["Super", "Mega"][b.level - 1], UiKit.num(b.upgrade_cost())], "level", UiKit.YELLOW if b.level == 1 else UiKit.PINK, func() -> void: _ask_upgrade(b), Vector2(286, 56), 21)
		v.add_child(up)
	if b.def.get("price", 0) > 0:
		v.add_child(_price_row(b))
	if b is Ride:
		var r := b as Ride
		var fb := _stat_row(v, "Spaß", UiKit.PINK)
		var wb := _stat_row(v, "Zustand", UiKit.GREEN)
		_info_live.push_back(func() -> void:
			fb.value = r.joy() / 180.0
			wb.value = 0.02 if r.state == Ride.BROKEN else 1.0 - r.wear * 0.9)
	var sr := UiKit.row(6)
	v.add_child(sr)
	sr.add_child(UiKit.icon("people", 28))
	var nl := UiKit.label("0", 19)
	nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sr.add_child(nl)
	sr.add_child(UiKit.icon("coin", 28))
	var il := UiKit.label("0", 19)
	sr.add_child(il)
	_info_live.push_back(func() -> void:
		nl.text = "%s %s" % [UiKit.num(b.visits), "Gast" if b.visits == 1 else "Gäste"]
		il.text = UiKit.num(b.income))
	# Farben
	var cr := UiKit.row(6)
	v.add_child(cr)
	for i in 6:
		var h := i / 6.0
		var cb := Button.new()
		cb.custom_minimum_size = Vector2(42, 42)
		UiKit.style_button(cb, Color.from_hsv(fposmod(0.99 + h, 1.0), 0.6, 1.0), 21, 0)
		cb.tooltip_text = "Farbe"
		cb.pressed.connect(func() -> void:
			b.set_hue(h)
			Sfx.ui("pop"))
		cr.add_child(cb)
	var two := UiKit.row(8)
	v.add_child(two)
	two.add_child(UiKit.button("Öffnen" if b.closed else "Schließen", "", UiKit.GREEN if b.closed else UiKit.PAPER, func() -> void:
		b.closed = not b.closed
		if b.closed and b is Shop:
			(b as Shop)._shut()
		b.cordon(b.shut_reason())
		Sfx.ui("place")
		show_building(b), Vector2(122, 46), 17))
	two.add_child(UiKit.button("Abreißen +%s" % UiKit.num(int(b.def.cost) / 2), "", UiKit.GREY, func() -> void: _ask_remove(b), Vector2(156, 46), 16))
	_update_info()


func _ask_upgrade(b: Building) -> void:
	var c := b.upgrade_cost()
	if not Game.can_pay(c):
		toast("Dafür brauchst du %s Münzen. Fleißig sparen!" % UiKit.num(c), "money")
		Sfx.ui("error")
		return
	var what := "Größer, schöner und beliebter. Alle zahlen gern mehr."
	if b is Ride:
		what = Catalog.UPGRADES[b.id][b.level - 1]
	_dialog("%s-%s\n%s\n\nKostet %s Münzen" % [["Super", "Mega"][b.level - 1], b.def.name, what, UiKit.num(c)], "level", "Umbauen!", func() -> void:
		if is_instance_valid(b):
			_upgrade(b), true)


## Der große Umbau: Staub, Kran-Gehämmer, dann springt die neue Bahn heraus und es kracht.
func _upgrade(b: Building) -> void:
	var c := b.upgrade_cost()
	if not Game.can_pay(c) or b.level >= Catalog.MAX_LEVEL:
		return
	Game.pay(c)
	Game.count_stat("upgrades")
	show_building(null)
	var mega := b.level == 2
	var size := maxf(b.size.x, b.size.y)
	rig.focus = b.position
	rig.dist = clampf(maxf(size * 5.0, float(b.def.h) * 2.6), 12.0, 48.0)
	if b is Ride:
		(b as Ride).evacuate()
	elif b is Shop:
		(b as Shop)._shut()
	b.works = 9.0 if mega else 6.0
	b.works_done = func() -> void: _upgraded(b, mega)
	b.cordon("works")
	toast("Umbau! Gleich ist es fertig.", "hammer")


func _upgraded(b: Building, mega: bool) -> void:
	# Preis zieht mit, sonst verschenkt man die Verbesserung
	var old := Guest.fair_price(b as Ride) if b is Ride else 1.4 + 0.7 * (b.level - 1)
	b.set_level(b.level + 1)
	var now := Guest.fair_price(b as Ride) if b is Ride else 1.4 + 0.7 * (b.level - 1)
	if b.price > 0:
		b.price = clampi(int(round(b.price * now / old)), 1, 90)
	if b is Ride:
		(b as Ride).wear *= 0.3
	b.cordon("")
	var tw := b.create_tween()
	tw.tween_property(b, "scale", Vector3(0.9, 1.2, 0.9), 0.16).set_ease(Tween.EASE_OUT)
	tw.tween_property(b, "scale", Vector3.ONE, 0.75).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	Sfx.ui("fanfare")
	var up := b.position + Vector3.UP * minf(6.0, float(b.def.h) * 0.6)
	Fx.burst(park, up, "stars", 1.0)
	Fx.burst(park, up, "confetti", 1.0)
	Fx.fireworks(park, 9 if mega else 3, b.position)
	park.crowd.cheer_all()
	toast("%s ist fertig!" % b.title(), "level", 5.0)
	Game.speak("%s ist fertig!" % b.title())
	Game.save_game()


## Themenwelt: Sterne, was noch fehlt und welche Bahnen gut passen.
func _landmark_info(v: VBoxContainer, m: Landmark, sub: Label) -> void:
	m.ring(true)
	var t: Dictionary = Themes.T[m.theme]
	sub.text = "Themenwelt"
	var sr := UiKit.row(4)
	sr.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(sr)
	var st: Array[TextureRect] = []
	for i in 5:
		st.push_back(UiKit.icon("star", 44))
		sr.add_child(st[i])
	var rows := []
	for g: Array in Themes.GOALS:
		var r := UiKit.row(8)
		v.add_child(r)
		var ic := UiKit.icon("ok", 28)
		r.add_child(ic)
		var l := UiKit.label(g[2], 18)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(l)
		var n := UiKit.label("", 18, UiKit.SOFT, UiKit.bold)
		r.add_child(n)
		rows.push_back([ic, n, g])
	_info_live.push_back(func() -> void:
		for i in 5:
			st[i].modulate = Color.WHITE if i < m.stars else Color(0.4, 0.35, 0.5, 0.22)
		for e: Array in rows:
			var have := int(m.have.get(e[2][0], 0))
			e[0].modulate = Color.WHITE if have >= e[2][1] else Color(0.4, 0.35, 0.5, 0.22)
			e[1].text = "%d/%d" % [mini(have, e[2][1]), e[2][1]])
	v.add_child(UiKit.label("Das passt hier besonders gut:", 17, UiKit.SOFT))
	var g := GridContainer.new()
	g.columns = 6
	v.add_child(g)
	for id: String in t.fits:
		var p := UiKit.pic(load("res://assets/thumbs/%s.png" % id), 44)
		p.tooltip_text = Catalog.item(id).name
		p.mouse_filter = Control.MOUSE_FILTER_PASS
		p.modulate.a = 1.0 if Game.is_unlocked(id) else 0.35
		g.add_child(p)
	v.add_child(UiKit.button("Passende Deko", "deco", UiKit.GREEN, func() -> void:
		show_building(null)
		_groups["deco"] = m.theme
		open_tray("deco"), Vector2(286, 54), 20))
	_update_info()


func _stat_row(v: VBoxContainer, text: String, c: Color) -> ProgressBar:
	var r := UiKit.row(8)
	var l := UiKit.label(text, 18)
	l.custom_minimum_size.x = 84
	r.add_child(l)
	var b := UiKit.bar(0.5, c, 186)
	r.add_child(b)
	v.add_child(r)
	return b


func _price_row(b: Building) -> Control:
	var p := UiKit.row(8)
	p.alignment = BoxContainer.ALIGNMENT_CENTER
	var ic := UiKit.icon("smile", 36)
	var l := UiKit.label("", 28, UiKit.INK, UiKit.bold)
	l.custom_minimum_size.x = 58
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var ch := func(d: int) -> void:
		b.price = clampi(b.price + d, 0, 90)
		_update_info()
	p.add_child(UiKit.button("", "minus", UiKit.PAPER, func() -> void: ch.call(-1), Vector2(54, 50)))
	p.add_child(UiKit.icon("coin", 34))
	p.add_child(l)
	p.add_child(UiKit.button("", "plus", UiKit.PAPER, func() -> void: ch.call(1), Vector2(54, 50)))
	p.add_child(ic)
	_info_live.push_back(func() -> void:
		l.text = "gratis" if b.price == 0 else str(b.price)
		var fair := (Guest.fair_price(b as Ride) / (1.0 + 0.3 * (park.director.level() - 1.0))) if b is Ride else float(b.def.price) * (1.4 + 0.7 * (b.level - 1)) / (1.0 + 0.25 * (park.director.level() - 1.0))
		ic.texture = Catalog.icon("smile" if b.price <= fair * 1.1 else "meh" if b.price <= fair * 1.6 else "sad"))
	return p


func _update_info() -> void:
	for c in _info_live:
		c.call()


var _taps := 0

func _tap_repair(r: Building) -> void:
	_taps += 1
	Sfx.own("sweep" if r is Shop and not (r as Shop).broken else "hammer", rig.focus, 0.8)
	var w := minf(2.0, r.def.w * 0.5)
	Fx.burst(park, r.global_transform * Vector3(randf_range(-w, w), 1.2, float(r.def.d) - 1.0), "sparks")
	r.fix = _taps / 5.0
	r.cordon(r.shut_reason())
	if _taps >= 5:
		_taps = 0
		r.call("repair")
		r.cordon("")
		toast("Repariert! Du bist ein super Mechaniker!", "trophy")
	else:
		toast("Noch %d-mal hämmern!" % (5 - _taps), "repair", 1.0)
	_update_info()


func show_guest(g: Guest) -> void:
	show_building(null)
	_info_g = g
	rig.follow = g
	rig.dist = minf(rig.dist, 16.0)
	Sfx.ui("pop")
	var v := _new_info()
	var head := UiKit.row(10)
	v.add_child(head)
	var ic := UiKit.icon("smile", 64)
	head.add_child(ic)
	var n := UiKit.label(g.name, 28, UiKit.INK, UiKit.bold)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(n)
	head.add_child(UiKit.button("", "cancel", UiKit.PAPER, func() -> void: show_building(null), Vector2(46, 46)))
	if g.fam:
		var fl := UiKit.row(6)
		fl.add_child(UiKit.icon("people", 26))
		fl.add_child(UiKit.label("Familie %s, %s" % [g.fam.name, ["", "allein", "zu zweit", "zu dritt", "zu viert", "zu fünft"][mini(g.fam.list.size(), 5)]], 18, UiKit.SOFT))
		v.add_child(fl)
		if g.fam.lost == g and g.fam.stage == "cry":
			v.add_child(UiKit.button("Zu den Eltern bringen", "heart", UiKit.GREEN, func() -> void:
				if g.fam and g.fam.lost == g and g.fam.stage == "cry":
					g.fam.bring("boss")
				show_guest(g), Vector2(286, 62), 21))
	var th := UiKit.label("", 20)
	th.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	th.custom_minimum_size = Vector2(286, 58)
	v.add_child(th)
	var a := _stat_row(v, "Laune", UiKit.PINK)
	var b := _stat_row(v, "Satt", UiKit.ORANGE)
	var c := _stat_row(v, "Kein Durst", UiKit.BLUE)
	var d := _stat_row(v, "Klo", Color("b388ff"))
	var mr := UiKit.row(6)
	mr.add_child(UiKit.icon("coin", 28))
	var ml := UiKit.label("", 19)
	mr.add_child(ml)
	if g.ticket != "":
		mr.add_child(UiKit.icon(Desk.TICKETS[g.ticket].icon, 28))
		mr.add_child(UiKit.label(Desk.TICKETS[g.ticket].name, 17, UiKit.SOFT))
	v.add_child(mr)
	_info_live.push_back(func() -> void:
		if g.state == Guest.GONE:
			show_building(null)
			return
		ic.texture = Catalog.icon("smile" if g.happy > 62 else "meh" if g.happy > 38 else "sad")
		th.text = "„%s“" % g.thought()
		a.value = g.happy / 100.0
		b.value = 1.0 - g.hunger / 100.0
		c.value = 1.0 - g.thirst / 100.0
		d.value = 1.0 - g.toilet / 100.0
		ml.text = "%d Münzen Taschengeld" % maxi(0, g.money))
	_update_info()


func _ask_remove(b: Building) -> void:
	_dialog("%s abreißen?" % b.def.name, "trash", "Ja, weg damit", func() -> void:
		if is_instance_valid(b):
			show_building(null)
			Fx.burst(park, b.position, "dust", maxf(b.size.x, b.size.y))
			Sfx.ui("place")
			park.remove(b))


func _dialog(text: String, icon: String, yes: String, cb: Callable, nice := false) -> void:
	if _confirm:
		_confirm.queue_free()
	_confirm = _dim()
	var p := UiKit.panel(UiKit.PAPER, 32, 24)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	_confirm.add_child(p)
	var v := UiKit.col(16)
	p.add_child(v)
	var i := UiKit.icon(icon, 84)
	i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(i)
	var l := UiKit.label(text, 28 if text.length() < 40 else 23, UiKit.INK, UiKit.bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if text.length() >= 40:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = minf(540.0, root.size.x - 110.0)
	v.add_child(l)
	var r := UiKit.row(14)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	var close := func() -> void:
		_confirm.queue_free()
		_confirm = null
	r.add_child(UiKit.button("Lieber nicht", "", (UiKit.GREY if nice else UiKit.GREEN), close, Vector2(190, 70)))
	r.add_child(UiKit.button(yes, "", (UiKit.GREEN if nice else UiKit.PINK), func() -> void:
		close.call()
		cb.call(), Vector2(190, 70)))


func _dim() -> Control:
	var c := ColorRect.new()
	c.color = Color(0.17, 0.1, 0.32, 0.45)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(c)
	return c


# --- Mitfahren und Spazieren --------------------------------------------------------

func _enter_ride(r: Ride) -> void:
	show_building(null)
	tools.set_tool(BuildTools.NONE)
	rig.start_ride(r)
	_special_ui(r.steer if r.steer != "" else "Ziehen zum Umschauen")


func _enter_walk() -> void:
	show_building(null)
	tools.set_tool(BuildTools.NONE)
	rig.start_walk()
	rig.player.said.connect(_guest_said)
	rig.player.play_game.connect(_start_mini)
	rig.player.cashier.connect(start_till)
	rig.player.perform.connect(start_star)
	rig.player.open_stall.connect(open_stall)
	rig.player.go_home.connect(_go_home)
	_build_guest()


# --- Besuchermodus -------------------------------------------------------------------

func _build_guest() -> void:
	_top.visible = false
	_bottom.visible = false
	_bommel.visible = false
	for c in _special.get_children():
		c.queue_free()
	_guest_ui.clear()
	_act_key = "-"
	_guest = _special
	# Bedürfnisse
	var p := UiKit.panel(UiKit.PAPER, 26, 12)
	_safe(p, Control.PRESET_TOP_LEFT, 14, 12, 14, 12)
	_special.add_child(p)
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 5)
	p.add_child(g)
	for e: Array in [["happy", "smile", UiKit.PINK], ["hunger", "burger", UiKit.ORANGE], ["thirst", "drink", UiKit.BLUE], ["toilet", "toilet", Color("b388ff")]]:
		g.add_child(UiKit.icon(e[1], 32))
		var b := UiKit.bar(0.5, e[2], 92, 16)
		g.add_child(b)
		_guest_ui[e[0]] = b
	var mr := UiKit.panel(UiKit.PAPER, 26, 8)
	_safe(mr, Control.PRESET_TOP_LEFT, 14, 104, 14, 104)
	_special.add_child(mr)
	var r := UiKit.row(8)
	mr.add_child(r)
	r.add_child(UiKit.icon("coin", 32))
	var ml := UiKit.label("60", 24, UiKit.INK, UiKit.bold)
	r.add_child(ml)
	_guest_ui["money"] = ml
	var hand := UiKit.icon("trash", 30)
	r.add_child(hand)
	_guest_ui["trash"] = hand
	# oben rechts
	var tr := UiKit.row(8)
	tr.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	tr.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tr.offset_left = -14
	tr.offset_right = -14
	tr.offset_top = 12
	_special.add_child(tr)
	var slim := root.size.x < 900.0
	var bb := UiKit.button("" if slim else "Rucksack", "backpack", UiKit.ORANGE, func() -> void: open_book("bag"), Vector2(64 if slim else 190, 60), 21, "Rucksack (R)")
	tr.add_child(bb)
	_guest_ui["bag"] = bb
	tr.add_child(UiKit.button("" if slim else "Mein Heft", "stamp", UiKit.YELLOW, func() -> void: open_book("stamps"), Vector2(64 if slim else 165, 60), 21, "Stempel, Fotos, Zimmer"))
	_guest_ui["chef"] = UiKit.button("" if slim else "Parkchef", "exit", UiKit.PINK, leave_special, Vector2(64 if slim else 165, 60), 21, "Zurück zum Bauen")
	tr.add_child(_guest_ui.chef)
	# Aktionen rechts unten
	var av := UiKit.col(8)
	av.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	av.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	av.grow_vertical = Control.GROW_DIRECTION_BEGIN
	av.offset_left = -16
	av.offset_right = -16
	var lift := -96.0 if root.size.x < 900.0 else -16.0
	av.offset_top = lift
	av.offset_bottom = lift
	_special.add_child(av)
	_guest_ui["acts"] = av
	# Gesten unten Mitte
	var er := UiKit.row(8)
	er.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	er.grow_horizontal = Control.GROW_DIRECTION_BOTH
	er.grow_vertical = Control.GROW_DIRECTION_BEGIN
	er.offset_top = -16
	er.offset_bottom = -16
	_special.add_child(er)
	for e: Array in [["jump", "Hüpfen (Leertaste)", func() -> void: rig.player.hop()], ["hand", "Winken (G)", func() -> void: rig.player.do_emote(9)], ["dance", "Tanzen (T)", func() -> void: rig.player.do_emote(8, 4.0)], ["photo", "Foto machen (F)", _photo], ["swap", "Blickwinkel (V)", _swap_view]]:
		er.add_child(UiKit.button("", e[0], UiKit.PAPER, e[2], Vector2(64, 64), 20, e[1]))
	if Game.touch or DisplayServer.is_touchscreen_available():
		var j := Joystick.new()
		j.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		j.offset_left = 26
		j.offset_right = 216
		j.offset_top = -226
		j.offset_bottom = -36
		j.moved.connect(func(v: Vector2) -> void: rig.stick = v)
		_special.add_child(j)
	else:
		var h := UiKit.panel(Color(1, 1, 1, 0.88), 20, 10)
		h.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		h.grow_vertical = Control.GROW_DIRECTION_BEGIN
		h.offset_left = 16
		h.offset_top = -16
		h.offset_bottom = -16
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(UiKit.label("Laufen: W A S D oder Pfeile\nUmschauen: Maus ziehen\nAktion: E, 2, 3, 4", 16, UiKit.SOFT))
		_special.add_child(h)
		var tw := h.create_tween()
		tw.tween_interval(14.0)
		tw.tween_property(h, "modulate:a", 0.0, 0.8)
	_refresh_guest()


func _refresh_guest() -> void:
	var p := rig.player
	if p == null or not _guest_ui.has("money"):
		return
	_guest_ui.happy.value = p.happy / 100.0
	_guest_ui.hunger.value = 1.0 - p.hunger / 100.0
	_guest_ui.thirst.value = 1.0 - p.thirst / 100.0
	_guest_ui.toilet.value = 1.0 - p.toilet / 100.0
	_guest_ui.money.text = "%d Taschengeld" % p.money
	_guest_ui.trash.visible = p.held != ""
	if p.held != "":
		_guest_ui.trash.texture = Catalog.icon("trash") if p.held == "trash" else Catalog.thing_pic(p.held)
	if root.size.x >= 900.0:
		_guest_ui.bag.text = "Rucksack %d" % Game.bag_count()
	if _stall and (not is_instance_valid(_stall_shop) or not _stall_shop.is_open() or Vector2(p.pos.x - _stall_shop.position.x, p.pos.z - _stall_shop.position.z).length() > 5.0):
		close_stall()
	_acts = p.actions().slice(0, 4)
	var key := ""
	for a: Dictionary in _acts:
		key += a.text + "|"
	if key == _act_key:
		return
	_act_key = key
	var av: VBoxContainer = _guest_ui.acts
	for c in av.get_children():
		c.queue_free()
		av.remove_child(c)
	for i in _acts.size():
		var a: Dictionary = _acts[i]
		var b := UiKit.button(a.text if Game.touch else "%s   [%s]" % [a.text, "E234"[i]], a.icon, UiKit.GREEN if i == 0 else UiKit.PAPER, _do_act.bind(i), Vector2(300, 66 if i == 0 else 54), 21 if i == 0 else 18)
		av.add_child(b)


func _do_act(i: int) -> void:
	if rig.player == null or _mini or _book or i >= _acts.size():
		return
	(_acts[i]["do"] as Callable).call()
	_act_key = "-"
	_refresh_guest.call_deferred()


func _swap_view() -> void:
	rig.first_person = not rig.first_person


func _guest_said(who: String, text: String) -> void:
	if _guest_ui.has("talk") and is_instance_valid(_guest_ui.talk):
		_guest_ui.talk.queue_free()
	var p := UiKit.panel(UiKit.PAPER, 28, 16)
	p.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	p.offset_top = -100
	p.offset_bottom = -100
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := UiKit.col(2)
	p.add_child(v)
	if who != "":
		v.add_child(UiKit.label(who, 18, UiKit.PINK, UiKit.bold))
	v.add_child(UiKit.label("„%s“" % text, 23))
	_special.add_child(p)
	_guest_ui["talk"] = p
	UiKit.bounce.call_deferred(p)
	Game.speak(text)
	var tw := p.create_tween()
	tw.tween_interval(3.2)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)


func _start_mini(shop: Shop) -> void:
	if _mini and is_instance_valid(_mini):
		return
	close_stall()
	_mini = MiniGame.new()
	_mini.setup(shop.id, park.director.level())
	root.add_child(_mini)
	_mini.tree_exited.connect(func() -> void: _mini = null)
	_mini.finished.connect(func(prize: Dictionary) -> void:
		if rig.player:
			rig.player.won(prize))
	_mini.again.connect(func() -> void:
		var old := _mini
		old.queue_free()
		await old.tree_exited
		if rig.player and is_instance_valid(shop):
			rig.player._play(shop))


## Einstieg mit Bommels Hand. Läuft bei jedem neuen Abenteuer einmal, später über die Einstellungen.
func start_guide() -> void:
	if _guide:
		return
	_guide = Guide.new()
	root.add_child(_guide)
	_guide.setup(self)
	guide_layout()


func guide_layout() -> void:
	_bommel.visible = _guide == null and _top.visible
	_fit()


# --- Parkbuch und Kasse -----------------------------------------------------------------

# --- Jahreszeiten ---------------------------------------------------------------------------------

func _season_news() -> void:
	_refresh_day()
	var se := park.season
	var key := se.now + str(se.fest)
	if key == _season_key or not _top.visible:
		_season_key = key
		return
	_season_key = key
	if se.fest:
		toast("%s! Am Abend gibt es ein Feuerwerk geschenkt." % se.title(), se.icon(), 6.0)
	else:
		toast("Es ist %s!" % se.title(), se.icon(), 4.5)


func _hunt_news(n: int, all: int) -> void:
	var se := park.season
	if n < all:
		toast("%d von %d gefunden!" % [n, all], Season.T[se.now][3])
		return
	var id := "hat%d" % se.hat()
	Game.bag_add(id)
	Game.earn(600, "prize")
	Sfx.ui("fanfare")
	Fx.burst(park, rig.player.pos + Vector3.UP * 1.5, "confetti", 1.2)
	_guest_said("Bommel", "Du hast alle %s gefunden! Dafür gibt es: %s und 600 Münzen für den Park." % [Season.T[se.now][4], Catalog.THINGS[id].name])


# --- Verlorenes Kind ------------------------------------------------------------------------------

func _child_lost(f: Family) -> void:
	_drop_lost()
	Sfx.ui("hello")
	var n := f.lost.name
	Game.speak("Oh nein! %s hat sich verlaufen. Hilfst du suchen?" % n)
	_lost_card = UiKit.button("%s hat sich verlaufen!" % n, "cry", UiKit.YELLOW, _show_lost, Vector2(330, 62), 20)
	_lost_card.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_lost_card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_lost_card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(_lost_card)
	root.move_child(_lost_card, _toasts.get_index())
	UiKit.bounce.call_deferred(_lost_card)


func _drop_lost() -> void:
	if _lost_card and is_instance_valid(_lost_card):
		_lost_card.queue_free()
	_lost_card = null


func _show_lost() -> void:
	var f := park.crowd.lost
	if f == null or f.lost == null:
		_drop_lost()
		return
	if rig.mode == CamRig.WALK:
		toast("Folge dem gelben Pfeil!", "point")
	elif rig.mode == CamRig.ORBIT:
		close_tray()
		show_guest(f.lost)
		rig.dist = 13.0


func _lost_helped(f: Family) -> void:
	var n := f.lost.name
	if f.helper == "player":
		toast("%s geht mit dir. Der Pfeil zeigt zu den Eltern!" % n, "hand", 5.0)
	elif f.helper == "bommel":
		toast("Bommel hat %s gefunden und hilft beim Suchen!" % n, "heart", 4.0)
	if f.helper != "player":
		_drop_lost()
	elif _lost_card:
		_lost_card.text = "Bring %s zu den Eltern!" % n


func _lost_found(f: Family, g: Guest, who: String) -> void:
	_drop_lost()
	if who == "":
		toast("Familie %s hat %s wiedergefunden." % [f.name, g.name], "heart")
		return
	Sfx.ui("star")
	if who in ["player", "boss"]:
		Game.count_stat("lost_kids")
		park.desk.talk = maxf(0.0, park.desk.talk - 0.25)
	if who == "player":
		var p := park.crowd.player
		if p:
			p.money += 25
			p.feel(25.0, "heart")
			p.do_emote(4, 2.0)
			Game.bag_add("lolly")
		_guest_said("Familie %s" % f.name, "Danke, danke, danke! Hier sind 25 Münzen und ein Lolli für dich!")
	else:
		var r := 150 + int(50 * park.director.level())
		Game.earn(r, "prize")
		toast("Familie %s ist überglücklich! +%d Münzen" % [f.name, r], "heart", 4.5)


func _invented(id: String) -> void:
	Sfx.ui("fanfare")
	var p := UiKit.panel(Color("fff1c4"), 34, 22)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := UiKit.col(4)
	p.add_child(v)
	v.add_child(_pages._inv_pic(id, 150) if _pages else ParkBook.new(self)._inv_pic(id, 150))
	for e: Array in [["Erfunden!", 44], [Research.title(id), 27], [Research.text(id) if Research.IDEAS.has(id) else "Gibt es jetzt im Baumenü!", 20]]:
		var l := UiKit.label(e[0], e[1], UiKit.INK, UiKit.bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	root.add_child(p)
	UiKit.bounce.call_deferred(p)
	Game.speak("Erfunden! " + Research.title(id))
	var tw := p.create_tween()
	tw.tween_interval(3.4)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)


func close_park_book() -> void:
	if _ledger:
		_ledger.queue_free()
		_ledger = null


func open_park_book(tab: String) -> void:
	var fresh := _ledger == null
	close_park_book()
	close_tray()
	show_building(null)
	if _pages == null:
		_pages = ParkBook.new(self)
	_ledger = _dim()
	var width := minf(root.size.x - 36.0, 980.0)
	var p := UiKit.panel(UiKit.PAPER, 32, 18)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	p.custom_minimum_size.x = width
	_ledger.add_child(p)
	var v := UiKit.col(12)
	p.add_child(v)
	var tr := UiKit.row(8)
	tr.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(tr)
	var slim := width < 820.0
	for e: Array in ParkBook.TABS:
		tr.add_child(UiKit.button("" if slim else e[1], e[2], UiKit.YELLOW if e[0] == tab else UiKit.PAPER, open_park_book.bind(e[0]), Vector2(84 if slim else 136, 56), 17, e[1]))
	_book_close = UiKit.button("", "cancel", UiKit.PAPER, close_park_book, Vector2(56, 56))
	tr.add_child(_book_close)
	if slim:
		var t := UiKit.label(str(ParkBook.TABS.filter(func(e: Array) -> bool: return e[0] == tab)[0][1]), 28, UiKit.INK, UiKit.bold)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(t)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var page := UiKit.col(10)
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(page)
	_pages.fill(page, tab, width)
	sc.custom_minimum_size = Vector2(width - 36.0, minf(page.get_combined_minimum_size().y + 4.0, root.size.y - (190.0 if slim else 140.0)))
	if fresh:
		Sfx.ui("page")
		UiKit.bounce.call_deferred(p)


## Selbst auf die Bühne.
func start_star() -> void:
	_solo_game(StarGame.new(), "star", "Gage", start_star)


## Selbst an die Kasse: als Parkchef oder als Besucher.
func start_till() -> void:
	_solo_game(TillGame.new(), "till", "Trinkgeld", start_till)


## Spiele, die Münzen bringen statt Preise.
func _solo_game(g: MiniGame, kind: String, what: String, redo: Callable) -> void:
	if _mini and is_instance_valid(_mini):
		return
	close_park_book()
	close_stall()
	show_building(null)
	_mini = g
	_mini.setup(kind, park.director.level())
	root.add_child(_mini)
	_mini.tree_exited.connect(func() -> void: _mini = null)
	_mini.finished.connect(func(prize: Dictionary) -> void:
		var n := int(prize.get("money", 0))
		if kind == "star":
			Game.count_stat("starred")
		if rig.player:
			rig.player.money += maxi(1, n / 8)
			toast("Du bekommst %d Taschengeld!" % maxi(1, n / 8), "coin")
		else:
			Game.earn(n, "prize")
			toast("%d Münzen %s für die Parkkasse!" % [n, what], "coin"))
	_mini.again.connect(func() -> void:
		var old := _mini
		old.queue_free()
		await old.tree_exited
		redo.call())


# --- Bude: Speisekarte ----------------------------------------------------------------

func close_stall() -> void:
	if _stall:
		_stall.queue_free()
		_stall = null


func open_stall(shop: Shop) -> void:
	close_stall()
	_stall_shop = shop
	var p := UiKit.panel(UiKit.PAPER, 32, 16)
	p.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	p.offset_top = -96
	p.offset_bottom = -96
	_special.add_child(p)
	_stall = p
	var v := UiKit.col(10)
	p.add_child(v)
	var head := UiKit.row(10)
	v.add_child(head)
	head.add_child(UiKit.pic(load("res://assets/thumbs/%s.png" % shop.id), 64))
	var t := UiKit.col(0)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	t.add_child(UiKit.label("Was darf es sein?", 26, UiKit.INK, UiKit.bold))
	t.add_child(UiKit.label(shop.title(), 17, UiKit.SOFT))
	head.add_child(UiKit.button("", "cancel", UiKit.PAPER, close_stall, Vector2(52, 52)))
	var menu: Array = Catalog.MENU[shop.id]
	var g := GridContainer.new()
	g.columns = menu.size() if root.size.x > 900.0 or menu.size() < 4 else 3
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(g)
	for i in menu.size():
		var m: Array = menu[i]
		var id: String = m[4]
		var c := Button.new()
		c.custom_minimum_size = Vector2(158 if menu.size() < 5 else 118, 176)
		UiKit.style_button(c, Color("fff1c4"), 24, 6)
		var cv := UiKit.col(0)
		cv.set_anchors_preset(Control.PRESET_FULL_RECT)
		cv.offset_top = 4
		cv.offset_bottom = -10
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		c.add_child(cv)
		var pic: Control
		if id.begins_with("shirt"):
			pic = UiKit.pic(Catalog.icon("shirt_white"), 88)
			pic.modulate = Guest.SHIRTS[int(id.right(1))]
		elif id in ["tiger", "wash"]:
			pic = UiKit.pic(Catalog.icon("palette" if id == "tiger" else "bubbles"), 88)
		else:
			pic = UiKit.pic(Catalog.thing_pic(id), clampf(86.0 + (float(m[2]) - 1.0) * 26.0, 70.0, 106.0))
		pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cv.add_child(pic)
		var n := UiKit.label(m[0], 17, UiKit.INK, UiKit.bold)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(n)
		var r := UiKit.row(4)
		r.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_child(r)
		var cost := rig.player.menu_price(shop, i)
		if cost > 0:
			r.add_child(UiKit.icon("coin", 24))
		r.add_child(UiKit.label(str(cost) if cost > 0 else "gratis", 20, UiKit.INK, UiKit.bold))
		c.pressed.connect(func() -> void:
			UiKit.bounce(c)
			if rig.player and is_instance_valid(shop):
				rig.player.buy(shop, i))
		g.add_child(c)
	UiKit.bounce.call_deferred(p)


# --- Nach Hause ---------------------------------------------------------------------------

func _go_home() -> void:
	var keep := 0
	for k: String in Game.bag:
		if Catalog.THINGS[k].kind in ["toy", "hat", "balloon"]:
			keep += int(Game.bag[k])
	if rig.player:
		keep += int(rig.player.hat >= 0) + int(Catalog.THINGS.get(rig.player.held, {}).get("kind", "") == "toy")
	_dialog("Nach Hause gehen?\n%s" % ("Du nimmst %d Andenken mit in dein Zimmer." % keep if keep > 0 else "Dein Rucksack ist noch leer. Gewinne oder kaufe etwas!"), "home", "Ab nach Hause", func() -> void:
		if rig.player:
			rig.player.stow()
			rig.player.take_off_hat()
		var n := Game.take_home()
		Sfx.ui("fanfare" if n > 0 else "pop")
		open_book("room")
		if n > 0:
			toast("%d Andenken stehen jetzt in deinem Zimmer!" % n, "home", 5.0)
		Game.save_game(), true)


func _thing_card(id: String, n: int, big: int, dim := false) -> PanelContainer:
	var c := UiKit.panel(Color("efebf5") if dim else Color("ffe9a8"), 18, 6)
	var cv := UiKit.col(0)
	c.add_child(cv)
	var pic := UiKit.pic(Catalog.thing_pic(id), big)
	pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pic.modulate = Color(0.3, 0.25, 0.45, 0.22) if dim else Color.WHITE
	cv.add_child(pic)
	var l := UiKit.label(("%s  x%d" % [Catalog.THINGS[id].name, n]) if n > 1 else str(Catalog.THINGS[id].name), 15, UiKit.SOFT if dim else UiKit.INK, UiKit.bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cv.add_child(l)
	return c


## Rucksack: antippen und entscheiden, was damit passiert.
func _bag_page(v: VBoxContainer) -> void:
	var p := rig.player
	if p == null:
		return
	var reload := func() -> void: open_book("bag")
	var on := UiKit.row(10)
	on.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(on)
	if p.held != "" and p.held != "trash":
		on.add_child(_thing_card(p.held, 1, 58))
		on.add_child(UiKit.button("In den Rucksack", "backpack", UiKit.BLUE, func() -> void:
			p.stow()
			reload.call(), Vector2(200, 56), 19))
	if p.hat >= 0:
		on.add_child(_thing_card("hat%d" % p.hat, 1, 58))
		on.add_child(UiKit.button("Absetzen", "hat", UiKit.BLUE, func() -> void:
			p.take_off_hat()
			reload.call(), Vector2(150, 56), 19))
	if on.get_child_count() == 0:
		on.add_child(UiKit.label("Deine Hände sind frei." if p.held == "" else "Du hältst Müll in der Hand. Ab zum Müllmonster!", 19, UiKit.SOFT))
	var g := GridContainer.new()
	g.columns = 6 if root.size.x > 900.0 else 4
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.add_child(g)
	v.add_child(sc)
	if Game.bag.is_empty():
		g.columns = 1
		g.add_child(UiKit.label("Noch leer. An den Buden und Spielbuden gibt es viel zu holen!", 22))
	for id: String in Game.bag:
		var c := _thing_card(id, Game.bag[id], 84)
		var cv: VBoxContainer = c.get_child(0)
		var kind: String = Catalog.THINGS[id].kind
		cv.add_child(UiKit.button({"eat": "Essen", "drink": "Trinken", "hat": "Aufsetzen", "balloon": "Nehmen", "toy": "In die Hand"}[kind], "", UiKit.GREEN, func() -> void:
			p.use(id)
			reload.call(), Vector2(128, 40), 16))
		cv.add_child(UiKit.button("Verschenken", "", UiKit.PINK, func() -> void:
			_book.queue_free()
			_book = null
			p.give(id), Vector2(128, 40), 16))
		g.add_child(c)
	sc.custom_minimum_size = Vector2(0, minf(g.get_combined_minimum_size().y, root.size.y - 330.0))
	var foot := UiKit.row(12)
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(foot)
	foot.add_child(UiKit.label("%d von %d Plätzen" % [Game.bag_count(), Game.BAG_MAX], 19, UiKit.SOFT))
	foot.add_child(UiKit.button("Alles nach Hause bringen", "home", UiKit.YELLOW, _go_home, Vector2(290, 56), 19))


## Mein Zimmer: Regal mit allem, was man je mitgenommen hat.
func _room_page(v: VBoxContainer) -> void:
	var g := GridContainer.new()
	g.columns = 6 if root.size.x > 900.0 else 4
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	var shelf := UiKit.panel(Color("d9a873"), 22, 16)
	shelf.add_child(g)
	v.add_child(shelf)
	var got := 0
	var all := 0
	for id: String in Catalog.THINGS:
		if not Catalog.THINGS[id].kind in ["toy", "hat", "balloon"]:
			continue
		all += 1
		var n: int = Game.home.get(id, 0)
		got += int(n > 0)
		g.add_child(_thing_card(id, maxi(1, n), 92, n == 0))
	var l := UiKit.label("Mein Zimmer: %d von %d verschiedenen Andenken" % [got, all], 21)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)


# --- Fotos, Stempel, Figur ---------------------------------------------------------------

const PHOTOS := "user://fotos"

func _photo() -> void:
	visible = false
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	visible = true
	var w := mini(img.get_width(), img.get_height() * 4 / 3)
	img = img.get_region(Rect2i((img.get_width() - w) / 2, 0, w, w * 3 / 4))
	img.resize(560, 420, Image.INTERPOLATE_BILINEAR)
	DirAccess.make_dir_recursive_absolute(PHOTOS)
	var files := _photo_files()
	while files.size() >= 18:
		DirAccess.remove_absolute(PHOTOS + "/" + files.pop_front())
	img.save_jpg("%s/%d.jpg" % [PHOTOS, int(Time.get_unix_time_from_system() * 10.0)], 0.85)
	Game.count_stat("photos")
	Sfx.ui("camera")
	var flash := ColorRect.new()
	flash.color = Color.WHITE
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(flash)
	var f := flash.create_tween()
	f.tween_property(flash, "color:a", 0.0, 0.5)
	f.tween_callback(flash.queue_free)
	var p := _polaroid(ImageTexture.create_from_image(img), 300, "Mein Foto Nr. %d" % int(Game.stats.photos))
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	p.rotation = -0.06
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(p)
	var tw := p.create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)


func _photo_files() -> Array:
	var o := []
	var d := DirAccess.open(PHOTOS)
	if d:
		for n in d.get_files():
			if n.ends_with(".jpg"):
				o.push_back(n)
	o.sort()
	return o


func _polaroid(t: Texture2D, w: int, text: String) -> PanelContainer:
	var p := UiKit.panel(Color.WHITE, 10, 10)
	var v := UiKit.col(4)
	p.add_child(v)
	var r := UiKit.pic(t, w)
	r.custom_minimum_size = Vector2(w, w * 3 / 4)
	v.add_child(r)
	var l := UiKit.label(text, maxi(13, w / 15), UiKit.SOFT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	return p


func open_book(tab: String) -> void:
	if _book:
		_book.queue_free()
	_book = _dim()
	var p := UiKit.panel(UiKit.PAPER, 32, 18)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	_book.add_child(p)
	var v := UiKit.col(12)
	p.add_child(v)
	var tr := UiKit.row(8)
	tr.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(tr)
	var slim := root.size.x < 900.0
	for e: Array in [["bag", "Rucksack", "backpack"], ["room", "Mein Zimmer", "home"], ["stamps", "Stempel", "stamp"], ["photos", "Fotos", "album"], ["look", "Figur", "shirt"]]:
		tr.add_child(UiKit.button("" if slim else e[1], e[2], UiKit.YELLOW if e[0] == tab else UiKit.PAPER, open_book.bind(e[0]), Vector2(78 if slim else 160, 56), 19, e[1]))
	tr.add_child(UiKit.button("", "cancel", UiKit.PAPER, func() -> void:
		_book.queue_free()
		_book = null, Vector2(56, 56)))
	var cols := 10 if root.size.x > 900 else 6
	close_stall()
	match tab:
		"bag": _bag_page(v)
		"room": _room_page(v)
		"stamps":
			var g := GridContainer.new()
			g.columns = cols
			g.add_theme_constant_override("h_separation", 8)
			g.add_theme_constant_override("v_separation", 8)
			var n := 0
			for id: String in Catalog.ids("ride") + Catalog.ids("game") + Catalog.ids("shop"):
				n += 1
				var got: bool = Game.stamps.has(id)
				var c := UiKit.panel(Color("ffe9a8") if got else Color("efebf5"), 16, 4)
				var pic := UiKit.pic(load("res://assets/thumbs/%s.png" % id), 82)
				pic.modulate = Color.WHITE if got else Color(0.3, 0.25, 0.45, 0.25)
				c.add_child(pic)
				c.tooltip_text = Catalog.item(id).name
				c.mouse_filter = Control.MOUSE_FILTER_PASS
				g.add_child(c)
			var sc := ScrollContainer.new()
			sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			sc.add_child(g)
			v.add_child(sc)
			sc.custom_minimum_size = Vector2(0, minf(g.get_combined_minimum_size().y, root.size.y - 230.0))
			var l := UiKit.label("%d von %d Stempeln. Besuche Bahnen und Buden selbst!" % [Game.stamps.size(), n], 20)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			v.add_child(l)
		"photos":
			var files := _photo_files()
			files.reverse()
			if files.is_empty():
				v.add_child(UiKit.label("Noch keine Fotos. Drück im Park auf die Kamera!", 22))
			var g := GridContainer.new()
			g.columns = 4 if root.size.x > 900 else 3
			g.add_theme_constant_override("h_separation", 10)
			g.add_theme_constant_override("v_separation", 10)
			v.add_child(g)
			for n: String in files.slice(0, 12):
				var img := Image.load_from_file(PHOTOS + "/" + n)
				if img:
					g.add_child(_polaroid(ImageTexture.create_from_image(img), 176, ""))
		"look":
			for e: Array in [["shirt", "Pulli", Guest.SHIRTS.size()], ["style", "Frisur", 4], ["hair", "Haarfarbe", Guest.HAIRS.size()], ["skin", "Haut", 5], ["pants", "Hose", 6]]:
				var r := UiKit.row(14)
				r.alignment = BoxContainer.ALIGNMENT_CENTER
				v.add_child(r)
				var step := func(d: int) -> void:
					Game.look[e[0]] = posmod(int(Game.look[e[0]]) + d, e[2])
					if rig.player:
						rig.player.dress()
				var lb := UiKit.button("<", "", UiKit.BLUE, func() -> void: step.call(-1), Vector2(70, 56), 28)
				r.add_child(lb)
				var l := UiKit.label(e[1], 24, UiKit.INK, UiKit.bold)
				l.custom_minimum_size.x = 170
				l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				r.add_child(l)
				r.add_child(UiKit.button(">", "", UiKit.BLUE, func() -> void: step.call(1), Vector2(70, 56), 28))
			# Fenster zur Seite, damit man die Figur sieht
			p.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
			p.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			p.offset_right = -20
			p.offset_left = -20
			(_book as ColorRect).color.a = 0.0
			if rig.player:
				rig.player.yaw = rig.walk_yaw


# --- Parktag ---------------------------------------------------------------------------

func _refresh_day() -> void:
	var d := park.director
	_day_text.text = "Tag %d" % d.day_no
	_day_icon.texture = Catalog.icon(park.season.icon() if d.weather in ["sun", "snow"] else d.weather)
	_day_bar.value = 1.0 if d.goal_done else clampf(float(d.goal_progress()) / maxf(1.0, float(d.goal.get("need", 1))), 0.0, 1.0)
	_day_bar.add_theme_stylebox_override("fill", UiKit.box(UiKit.GREEN if d.goal_done else UiKit.BLUE, 8, 0, false))


func _line(v: VBoxContainer, icon: String, text: String, size := 21) -> void:
	var r := UiKit.row(10)
	r.add_child(UiKit.icon(icon, 36))
	var l := UiKit.label(text, size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 470
	r.add_child(l)
	v.add_child(r)


func _day_window(title: String) -> VBoxContainer:
	if _day_panel:
		_day_panel.queue_free()
	_day_panel = UiKit.panel(UiKit.PAPER, 32, 22)
	_day_panel.set_anchors_preset(Control.PRESET_CENTER)
	_day_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_day_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	root.add_child(_day_panel)
	var v := UiKit.col(10)
	_day_panel.add_child(v)
	var l := UiKit.label(title, 34, UiKit.INK, UiKit.bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	UiKit.bounce.call_deferred(_day_panel)
	return v


func _close_day() -> void:
	if _day_panel:
		_day_panel.queue_free()
		_day_panel = null


func open_day() -> void:
	if _day_panel:
		_close_day()
		return
	var d := park.director
	var v := _day_window("Tag %d" % d.day_no)
	var se := park.season
	var sl := "%s. Bald beginnt eine neue Jahreszeit!" % se.title()
	if se.fest:
		sl = "%s! Im Park sind %s versteckt. Such sie als Besucher." % [se.title(), Season.T[se.now][4]]
	elif se.fix != "" or se.days_to_fest() == 1:
		sl = "%s. %s ist %s." % [se.title(), Season.T[se.now][2], "morgen" if se.days_to_fest() == 1 else "in 2 Tagen"]
	_line(v, se.icon(), sl)
	_line(v, "medal", "Tagesziel: %s" % d.goal_text())
	_line(v, "ok" if d.goal_done else "chart", "Geschafft!" if d.goal_done else "Bis jetzt: %s von %s. Belohnung: %s Münzen" % [UiKit.num(d.goal_progress()), UiKit.num(d.goal.need), UiKit.num(d.goal.reward)])
	_line(v, "fire", "Trend des Tages: %s" % Catalog.item(d.trend).name)
	_line(v, "coin", "Unterhalt und Löhne: %s Münzen pro Minute" % UiKit.num(d.costs()))
	if d.debt > 0:
		_line(v, "pig", "Schulden bei Tante Trudel: %s" % UiKit.num(d.debt))
	if not Game.free_mode():
		_line(v, "rocket", "Schwierigkeit: %d %%" % int(round(d.level() * 100.0)) + (" (ab Tag %d wird es schwerer)" % (Director.EASY_DAYS + 1) if d.day_no <= Director.EASY_DAYS else ", morgen steigt sie weiter"))
	var b := UiKit.button("Weiter geht's", "play", UiKit.GREEN, _close_day, Vector2(260, 64), 24)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b)


func _on_day_over(rep: Dictionary) -> void:
	_refresh_day()
	if not _top.visible and rig.mode != CamRig.WALK:
		return
	if rig.mode == CamRig.WALK:
		if rig.player:
			rig.player.money += 25
		toast("Tag %d ist zu Ende! Du bekommst 25 Taschengeld." % rep.day, "calendar", 5.0)
		return
	if tools.tool == BuildTools.TRACK:
		toast("Tag %d ist zu Ende!" % rep.day, "calendar", 4.0)
		return
	var v := _day_window("Tag %d ist geschafft!" % rep.day)
	var sr := UiKit.row(6)
	sr.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 3:
		var s_ := UiKit.icon("star", 62)
		s_.modulate = Color.WHITE if i < rep.grade else Color(0.4, 0.35, 0.5, 0.25)
		sr.add_child(s_)
	v.add_child(sr)
	_line(v, "coin", "%s eingenommen, %s Unterhalt" % [UiKit.num(rep.earn), UiKit.num(rep.costs)])
	_line(v, "people", "%s Gäste bedient, %d %% gute Laune" % [UiKit.num(rep.visits), rep.mood])
	_line(v, "medal" if rep.goal else "cancel", "Tagesziel geschafft!" if rep.goal else "Tagesziel nicht geschafft. Morgen klappt es!")
	if rep.news != "":
		_line(v, "rocket", rep.news)
	_line(v, "calendar", "Neues Ziel: %s" % park.director.goal_text())
	var b := UiKit.button("Auf in den neuen Tag!", "sun", UiKit.GREEN, _close_day, Vector2(330, 66), 24)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b)
	Sfx.ui("clap", 0.6)
	var pn := _day_panel
	await get_tree().create_timer(25.0).timeout
	if is_instance_valid(pn) and pn == _day_panel:
		_close_day()


func _special_ui(text: String) -> void:
	_top.visible = false
	_bottom.visible = false
	_bommel.visible = false
	for c in _special.get_children():
		c.queue_free()
	var bar := UiKit.row(14)
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bar.offset_bottom = -18
	bar.offset_top = -18
	_special.add_child(bar)
	bar.add_child(UiKit.button("Aussteigen", "exit", UiKit.PINK, leave_special, Vector2(190, 76)))
	var h := UiKit.panel(Color(1, 1, 1, 0.85), 20, 10)
	h.set_anchors_preset(Control.PRESET_CENTER_TOP)
	h.grow_horizontal = Control.GROW_DIRECTION_BOTH
	h.offset_top = 16
	h.add_child(UiKit.label(text, 19))
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_special.add_child(h)
	var tw := h.create_tween()
	tw.tween_interval(4.0)
	tw.tween_property(h, "modulate:a", 0.0, 0.6)


func leave_special() -> void:
	rig.stick = Vector2.ZERO
	if _mini:
		_mini.queue_free()
		_mini = null
	if _book:
		_book.queue_free()
		_book = null
	_guest_ui.clear()
	close_stall()
	rig.stop_special()
	for c in _special.get_children():
		c.queue_free()
	_top.visible = true
	_bottom.visible = true
	_bommel.visible = _guide == null


# --- Menüs -----------------------------------------------------------------------

func _show_game(on: bool) -> void:
	_top.visible = on
	_bottom.visible = on
	_bommel.visible = on
	tools.enabled = on


func start_game() -> void:
	if _menu:
		_menu.queue_free()
		_menu = null
	_show_game(true)
	_on_money(0, 0)
	_on_stats()


func open_menu() -> void:
	_show_game(false)
	_menu = Control.new()
	_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	_menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_menu)
	var v := UiKit.col(14)
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH
	v.grow_vertical = Control.GROW_DIRECTION_BOTH
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_menu.add_child(v)
	var title := UiKit.row(0)
	title.alignment = BoxContainer.ALIGNMENT_CENTER
	var cols := [UiKit.PINK, UiKit.ORANGE, UiKit.YELLOW, UiKit.GREEN, UiKit.BLUE, Color("a77bff")]
	var word := "KUNTERPARK"
	for i in word.length():
		var h := Control.new()
		var l := UiKit.label(word[i], 118 if root.size.x > 900 else 92, cols[i % 6], UiKit.bold)
		l.add_theme_constant_override("outline_size", 30)
		l.add_theme_color_override("font_outline_color", Color.WHITE)
		l.add_theme_color_override("font_shadow_color", Color(0.25, 0.12, 0.4, 0.35))
		l.add_theme_constant_override("shadow_offset_y", 9)
		l.add_theme_constant_override("shadow_offset_x", 0)
		l.add_theme_constant_override("shadow_outline_size", 30)
		h.add_child(l)
		var fs := 118 if root.size.x > 900 else 92
		var ls := UiKit.bold.get_string_size(word[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		h.custom_minimum_size = ls + Vector2(3, 0)
		l.pivot_offset = ls * 0.5
		l.rotation = [-0.09, 0.05, -0.04, 0.07, -0.05][i % 5]
		l.position.y = [-6, 5, -3, 6, 0][i % 5]
		title.add_child(h)
		var tw := l.create_tween().set_loops()
		tw.tween_interval(0.12 * i + 0.01)
		tw.tween_property(l, "position:y", l.position.y - 11, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(l, "position:y", l.position.y, 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		tw.tween_interval(3.4 - 0.12 * i)
	v.add_child(title)
	var sub := UiKit.panel(Color(1, 1, 1, 0.9), 22, 10)
	sub.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sub.add_child(UiKit.label("Bau dir deinen eigenen Freizeitpark!", 24))
	v.add_child(sub)
	var bs := UiKit.col(12)
	bs.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(bs)
	if not Game.read_save().is_empty():
		bs.add_child(UiKit.button("Weiterspielen", "play", UiKit.GREEN, func() -> void: wants_load.emit(), Vector2(400, 78), 32))
	bs.add_child(UiKit.button("Abenteuer", "trophy", UiKit.PINK, _pick_level, Vector2(400, 78), 32, "Mit Bommels Aufgaben Sterne sammeln"))
	bs.add_child(UiKit.button("Freies Bauen", "palette", UiKit.BLUE, func() -> void: _ask_new("free", false), Vector2(400, 78), 32, "Alles frei, Geld ohne Ende"))
	bs.add_child(UiKit.button("Fertiger Park", "gift", UiKit.ORANGE, func() -> void: _ask_new("free", true), Vector2(400, 78), 32, "Gleich losspielen in einem Park, der schon steht"))


func _pick_level() -> void:
	var d := _dim()
	var p := UiKit.panel(UiKit.PAPER, 32, 24)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	d.add_child(p)
	var v := UiKit.col(12)
	p.add_child(v)
	var l := UiKit.label("Wie schwer soll es werden?", 32, UiKit.INK, UiKit.bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var l2 := UiKit.label("Die ersten zwei Tage sind immer gemütlich.", 20, UiKit.SOFT)
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l2)
	for e: Array in [["easy", "Gemütlich", "smile", UiKit.GREEN], ["normal", "Normal", "cool", UiKit.BLUE], ["hard", "Knifflig", "fire", UiKit.PINK]]:
		v.add_child(UiKit.button(e[1], e[2], e[3], func() -> void:
			d.queue_free()
			_ask_new("story", false, e[0]), Vector2(420, 72), 28))
	v.add_child(UiKit.button("Zurück", "", UiKit.PAPER, d.queue_free, Vector2(420, 54), 21))


func _ask_new(mode: String, demo: bool, difficulty := "normal") -> void:
	if Game.read_save().is_empty():
		wants_new.emit(mode, demo, difficulty)
	else:
		_dialog("Neu anfangen? Dein alter Park wird dann ersetzt.", "home", "Neu anfangen", func() -> void: wants_new.emit(mode, demo, difficulty))


func open_settings() -> void:
	if _settings:
		return
	_settings = _dim()
	var p := UiKit.panel(UiKit.PAPER, 32, 24)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	_settings.add_child(p)
	var v := UiKit.col(12)
	p.add_child(v)
	var t := UiKit.label("Einstellungen", 34, UiKit.INK, UiKit.bold)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	_loud(v, "Musik", "music", func() -> int: return Sfx.music, Sfx.set_music)
	_loud(v, "Geräusche", "sound", func() -> int: return Sfx.sound, Sfx.set_sound)
	_toggle(v, "Bommel liest vor", "talk", func() -> bool: return Game.voice, func(on: bool) -> void:
		Game.voice = on
		if on:
			Game.speak("Hallo! Ich bin Bommel!"))
	_toggle(v, "Schöne Grafik", "rainbow", func() -> bool: return Game.quality > 1, func(on: bool) -> void:
		Game.quality = 2 if on else 1
		apply_quality())
	# flache Bildschirme: zwei Spalten nebeneinander
	if root.size.y < 760.0 and root.size.x > 900.0:
		var two := UiKit.row(34)
		p.remove_child(v)
		p.add_child(two)
		two.add_child(v)
		v = UiKit.col(12)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		two.add_child(v)
	var r := UiKit.row(10)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	r.add_child(UiKit.button("Tag", "sun", UiKit.YELLOW, func() -> void:
		Game.day = 0.22
		Game.day_auto = false, Vector2(130, 62), 21))
	r.add_child(UiKit.button("Nacht", "moon", Color("6f6ad6"), func() -> void:
		Game.day = 0.74
		Game.day_auto = false, Vector2(130, 62), 21))
	r.add_child(UiKit.button("Wechsel", "clock", UiKit.PAPER, func() -> void: Game.day_auto = true, Vector2(150, 62), 21))
	var rs := UiKit.row(8)
	rs.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(rs)
	for s: String in [""] + Season.LIST:
		var sb := UiKit.button("", "calendar" if s == "" else Season.T[s][1], UiKit.GREEN if park.season.fix == s else UiKit.PAPER, func() -> void:
			park.season.choose(s)
			_settings.queue_free()
			_settings = null
			open_settings(), Vector2(76, 60), 20, "Jahreszeiten wechseln von selbst" if s == "" else "Immer " + Season.T[s][0])
		rs.add_child(sb)
	var r2 := UiKit.row(10)
	r2.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r2)
	r2.add_child(UiKit.button("Speichern", "save", UiKit.BLUE, func() -> void:
		toast("Gespeichert!" if Game.save_game() else "Speichern geht hier leider nicht.", "save"), Vector2(200, 66), 22))
	r2.add_child(UiKit.button("Hauptmenü", "home", UiKit.GREY, func() -> void:
		Game.save_game()
		wants_menu.emit(), Vector2(200, 66), 22))
	if not Game.free_mode() and _guide == null and rig.mode == CamRig.ORBIT:
		v.add_child(UiKit.button("Einführung zeigen", "point", UiKit.PAPER, func() -> void:
			_settings.queue_free()
			_settings = null
			start_guide(), Vector2(410, 52), 20))
	v.add_child(UiKit.button("Weiterspielen", "play", UiKit.GREEN, func() -> void:
		_settings.queue_free()
		_settings = null, Vector2(410, 74), 28))


func apply_quality() -> void:
	var hi := Game.quality > 1
	park.world.sun.directional_shadow_max_distance = 130.0 if hi else 70.0
	park.world.env.glow_enabled = hi
	get_viewport().msaa_3d = Viewport.MSAA_2X if hi else Viewport.MSAA_DISABLED
	get_viewport().scaling_3d_scale = 1.0 if hi else 0.75
	get_viewport().mesh_lod_threshold = 2.0 if hi else 4.0
	for m: MeshInstance3D in get_tree().get_nodes_in_group("moving"):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if hi else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	RenderingServer.directional_shadow_atlas_set_size(4096 if hi else 2048, true)


## Lautstärke in vier Stufen: aus, leise, mittel, laut.
func _loud(v: VBoxContainer, text: String, icon: String, get_: Callable, set_: Callable) -> void:
	var r := UiKit.row(6)
	r.add_child(UiKit.icon(icon, 40))
	var l := UiKit.label(text, 23)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(l)
	var bs: Array[Button] = []
	for i in 4:
		var b := UiKit.button(["Aus", "I", "II", "III"][i], "", UiKit.GREY, func() -> void:
			set_.call(i)
			Sfx.remember()
			for k in 4:
				UiKit.style_button(bs[k], UiKit.GREEN if k == int(get_.call()) else UiKit.PAPER), Vector2(68 if i == 0 else 54, 52), 21)
		UiKit.style_button(b, UiKit.GREEN if i == int(get_.call()) else UiKit.PAPER)
		bs.push_back(b)
		r.add_child(b)
	v.add_child(r)


func _toggle(v: VBoxContainer, text: String, icon: String, get_: Callable, set_: Callable) -> void:
	var r := UiKit.row(12)
	r.add_child(UiKit.icon(icon, 40))
	var l := UiKit.label(text, 23)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(l)
	var b: Button
	b = UiKit.button("An", "", UiKit.GREEN, func() -> void:
		set_.call(not get_.call())
		b.text = "An" if get_.call() else "Aus"
		UiKit.style_button(b, UiKit.GREEN if get_.call() else UiKit.GREY), Vector2(96, 52), 21)
	b.text = "An" if get_.call() else "Aus"
	UiKit.style_button(b, UiKit.GREEN if get_.call() else UiKit.GREY)
	r.add_child(b)
	v.add_child(r)


func _place_lost() -> void:
	if _lost_card == null or not is_instance_valid(_lost_card):
		return
	_lost_card.visible = _mini == null and _ledger == null and rig.mode in [CamRig.ORBIT, CamRig.WALK] and not _tray.visible and not (_info_g and _info_g.fam and _info_g.fam.lost == _info_g)
	var y := (-98.0 if root.size.x >= 900.0 else -250.0) if rig.mode == CamRig.WALK else -132.0
	_lost_card.offset_bottom = y
	_lost_card.offset_top = y - 62.0


func _process(dt: float) -> void:
	_place_lost()
	if _say_t > 0.0:
		_say_t -= dt
		if _say_t <= 0.0:
			_refresh_mission()
	var asleep := rig.player != null and rig.player.hidden and rig.player.state == Guest.SLEEP
	_dark.color.a = move_toward(_dark.color.a, 0.92 if asleep else 0.0, dt * 1.4)
	_live_t -= dt
	if _live_t <= 0.0:
		_live_t = 0.2
		if rig.mode == CamRig.WALK:
			_refresh_guest()
		if _info_b and not is_instance_valid(_info_b):
			show_building(null)
		if _info:
			_update_info()
		if _ledger and _pages:
			_pages.refresh()
	if rig.mode == CamRig.ORBIT and _special.get_child_count() > 0 and not _top.visible:
		leave_special()


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and rig.mode == CamRig.ORBIT and _top.visible and not _mini:
		if e.physical_keycode == KEY_B:
			if _ledger:
				close_park_book()
			else:
				open_park_book("today")
			return
		if e.physical_keycode == KEY_ESCAPE and _ledger:
			close_park_book()
			return
	if rig.mode == CamRig.WALK and rig.player and e is InputEventKey and e.pressed and not e.echo and not _mini and not _book:
		match e.physical_keycode:
			KEY_E, KEY_ENTER, KEY_1: _do_act(0)
			KEY_2: _do_act(1)
			KEY_3: _do_act(2)
			KEY_4: _do_act(3)
			KEY_SPACE: rig.player.hop()
			KEY_G: rig.player.do_emote(9)
			KEY_T: rig.player.do_emote(8, 4.0)
			KEY_F: _photo()
			KEY_V: _swap_view()
			KEY_R: open_book("bag")
	if e.is_action_pressed("ui_cancel") and rig.mode != CamRig.ORBIT:
		leave_special()
