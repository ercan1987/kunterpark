class_name Hud
extends CanvasLayer
## Alles, was über der Welt liegt.

signal wants_new(job: Dictionary)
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
var _speed: Button
var _hello: Building               ## zuletzt begrüßte Bahn
var _info_gone := -9               ## Bild, in dem die Infotafel zuletzt verschwand
var _fulls: Array[Button] = []     ## Vollbildknöpfe: im Bau, zu Fuß und im Startmenü
var _top: Control
var _left: Control
var _bottom: Control
var _tray: PanelContainer
var _tray_box: HBoxContainer
var _tray_scroll: ScrollContainer
var _cat := ""
var _main := {}                    ## die großen Knöpfe unten
var _tabs := {}                    ## Reiter im Baumenü
var _bar: HBoxContainer
var _tab_row: HBoxContainer
var _tray_close: Button
var _tray_title: Label
var _last_cat := "ride"
var hammer_btn: Button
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
var _groups := {"shop": "food", "ride": "spin", "deco": "park", "out": "way"}   ## gewählte Untergruppe im Baumenü
var _chips: HBoxContainer
var _arrow_l: Button
var _arrow_r: Button
var _guest: Control                ## Anzeige im Besuchermodus
var _guest_ui := {}
var _acts: Array = [{}, {}, {}, {}]
var _book: Control
var _mini: MiniGame
var _pages: ParkBook
var _guide: Guide
var _lost_card: Button
var friends := FriendsUi.new(self)
var days := DayUi.new(self)
var saves := SavesUi.new(self)
var map := MapUi.new(self)
var team := TeamUi.new(self)
var watch := WatchUi.new(self)
var rooms := RoomsUi.new(self)
var maker := MakerUi.new(self)
var play := PlayUi.new(self)       ## Abenteuer im Besuchermodus
var town := TownUi.new(self)
var track := TrackUi.new(self)
var trouble := TroubleUi.new(self)
var meet := MeetUi.new(self)
var tale := TaleUi.new(self)
var _season_key := ""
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
	tools.coaster_changed.connect(track.refresh)
	tools.selected.connect(show_building)
	tools.guest_selected.connect(show_guest)
	tools.staff_selected.connect(func(h: Staff.Helper) -> void: if not guest_only(): team.show_helper(h))
	tools.cam_selected.connect(func(i: int) -> void: watch.open(i))
	tools.area_changed.connect(_on_tool)
	tools.site_selected.connect(func(plot: String) -> void: if not guest_only(): town.show_site(plot))
	tools.broke.connect(team.broke)
	tools.desk_selected.connect(func() -> void: if not guest_only(): open_park_book("desk"))
	park.director.day_over.connect(days.report)
	days.setup()
	trouble.setup()
	friends.setup()
	tale.setup()
	play.attach(park.play)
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
	_full_icon()
	var s := Vector2(get_window().size)
	var w := get_window()
	get_viewport().scaling_3d_scale = Look.scale(s)
	var base := Vector2i(1280, 720)
	if s.x < s.y:
		base = Vector2i(760, 1200)
	elif Game.touch or s.y < 560:
		base = Vector2i(1120, 630)
	if w.content_scale_size != base:
		w.content_scale_size = base
	var narrow := base.x < 1000
	for c: String in _main:
		(_main[c] as Button).custom_minimum_size = Vector2(132, 104) if narrow else Vector2(126, 100)
	_bommel.offset_top = 150.0 if narrow else 80.0
	_toasts.offset_top = (330.0 if narrow else 90.0) + (130.0 if _guide else 0.0)
	_fit_day()
	_tray_size.call_deferred()


## Der Tag steht gleich neben den Zahlen, auf schmalen Bildschirmen darunter.
func _fit_day() -> void:
	if _day_btn == null:
		return
	var narrow := root.size.x < 1000.0
	var dw := 236.0
	_day_btn.offset_top = 80.0 if narrow else 12.0
	_day_btn.offset_bottom = _day_btn.offset_top + 58.0
	_day_btn.offset_left = 14.0 if narrow else _left.size.x + 24.0
	_day_btn.custom_minimum_size.x = dw
	_day_btn.offset_right = _day_btn.offset_left + dw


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
	_left = left
	left.resized.connect(_fit_day)
	var r := UiKit.row(8)
	left.add_child(r)
	r.add_child(UiKit.icon("coin", 40))
	_money = UiKit.label("8.000", 28, UiKit.INK, UiKit.bold)
	_money.custom_minimum_size.x = 86
	r.add_child(_money)
	r.add_child(UiKit.icon("people", 38))
	_guests = UiKit.label("0", 26, UiKit.INK, UiKit.bold)
	_guests.custom_minimum_size.x = 44
	r.add_child(_guests)
	_mood_icon = UiKit.icon("smile", 38)
	r.add_child(_mood_icon)
	_mood = UiKit.label("80 %", 26, UiKit.INK, UiKit.bold)
	_mood.custom_minimum_size.x = 66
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
	_speed = UiKit.button("", "play", UiKit.PAPER, func() -> void: set_speed({1.0: 3.0, 3.0: 0.0}.get(Game.speed, 1.0)), Vector2(64, 58), 20, "Tempo: normal, schnell, Pause")
	right.add_child(_speed)
	right.add_child(_full_btn())
	right.add_child(UiKit.button("", "menu", UiKit.PAPER, open_more, Vector2(64, 58), 20, "Menü"))
	set_speed(1.0)


## Vollbild an oder aus, ein Klick genügt. iPhones erlauben das nur für Spiele vom Startbildschirm.
func full_screen() -> void:
	if OS.has_feature("web") and not bool(JavaScriptBridge.eval("!!(document.fullscreenEnabled || document.webkitFullscreenEnabled)", true)):
		toast("Dieser Browser erlaubt hier kein Vollbild. Leg das Spiel auf den Startbildschirm, dann füllt es alles aus.", "info", 7.0)
		return
	var on := DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if on else DisplayServer.WINDOW_MODE_FULLSCREEN)


func _full_btn() -> Button:
	var b := UiKit.button("", "full", UiKit.PAPER, full_screen, Vector2(64, 58), 20, "Vollbild an und aus")
	_fulls.push_back(b)
	b.tree_exiting.connect(func() -> void: _fulls.erase(b))
	_full_icon.call_deferred()
	return b


## Das Zeichen zeigt, was der nächste Klick macht.
func _full_icon() -> void:
	var on := DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	for b in _fulls:
		b.icon = Catalog.icon("window" if on else "full")


func set_speed(v: float) -> void:
	Game.speed = v
	_speed.icon = Catalog.icon({0.0: "pause", 1.0: "play"}.get(v, "fast"))
	UiKit.style_button(_speed, UiKit.PAPER if v == 1.0 else UiKit.YELLOW)


func _on_money(_a: int, delta: int) -> void:
	if meet.building():
		_money.text = "viel!" if Game.helper.get("free") else UiKit.num(int(Game.helper.get("money", 0)))
		_refresh_cards()
		return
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
	_stars.text = "alle" if Game.free_mode() and not (meet.building() and not Game.helper.free) else str(Game.helper.get("stars", Game.stars))
	_refresh_mission()
	_refresh_day()


## Menü: alles, was man nicht ständig braucht, auf großen Kacheln.
func open_more() -> void:
	close_tray()
	show_building(null)
	if meet.building():
		meet.open()
		return
	var wide := root.size.x > 900.0
	var v := saves.page("Menü", 690 if wide else 600)
	if Tale.active():
		var line := tale.line_now()
		v.add_child(UiKit.button("Geschichte" + (":  " + line if wide and line != "" else ""), "letter", Color("ffd9ec"), tale.open_book, Vector2(690 if wide else 600, 60), 20 if wide else 22))
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	v.add_child(g)
	var tile := func(text: String, icon: String, c: Color, cb: Callable) -> void:
		var b := Button.new()
		b.custom_minimum_size = Vector2(222 if wide else 192, 124)
		UiKit.style_button(b, c)
		var k := UiKit.col(2)
		k.set_anchors_preset(Control.PRESET_FULL_RECT)
		k.offset_bottom = -8
		k.alignment = BoxContainer.ALIGNMENT_CENTER
		var ic := UiKit.icon(icon, 62)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		k.add_child(ic)
		var l := UiKit.label(text, 20, Color.WHITE if c.get_luminance() < 0.72 else UiKit.INK, UiKit.bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		k.add_child(l)
		b.add_child(k)
		b.pressed.connect(func() -> void:
			Sfx.ui("click")
			saves.close()
			cb.call())
		g.add_child(b)
	tile.call("Feiern", "party", UiKit.PINK, open_party)
	tile.call("Weltkarte", "map", UiKit.BLUE, map.open)
	tile.call("Insel größer", "island", UiKit.GREEN, func() -> void: _pick_card("land"))
	tile.call("Sammelalbum", "album", UiKit.YELLOW, open_park_book.bind("album"))
	if Game.mode != "visit":
		tile.call("Freunde treffen", "globe", Color("c07bf0"), meet.open)
	tile.call("Einstellungen", "wrench", UiKit.PAPER, open_settings)
	var r := UiKit.row(12)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	r.add_child(UiKit.button("Hauptmenü", "home", UiKit.GREY, func() -> void:
		Game.save_game()
		wants_menu.emit(), Vector2(250, 62), 21))
	r.add_child(UiKit.button("Weiterspielen", "play", UiKit.GREEN, saves.close, Vector2(290, 62), 23))


## Feiern: Feuerwerk, Parade und die tägliche Abendparade.
func open_party() -> void:
	close_tray()
	show_building(null)
	var v := saves.page("Lass uns feiern!", 420)
	v.add_child(UiKit.button("Feuerwerk   200", "firework", Color("6f6ad6"), func() -> void:
		_firework()
		saves.close(), Vector2(400, 64), 22))
	v.add_child(UiKit.button("Parade   %s" % UiKit.num(park.parade.cost()), "parade", UiKit.PINK, _start_parade, Vector2(400, 64), 22))
	v.add_child(UiKit.switch(func() -> Array: return ["Jeden Abend: Ja", UiKit.GREEN] if park.parade.daily else ["Jeden Abend: Nein", UiKit.PAPER],
		func() -> void: park.parade.daily = not park.parade.daily, Vector2(400, 56), 20))
	v.add_child(UiKit.button("Wagen aussuchen", "brush", UiKit.PAPER, func() -> void:
		saves.close()
		friends.open_parade(), Vector2(400, 56), 20))
	saves.note(v, "Nach einer Parade kommen den ganzen Tag mehr Besucher.", 17)
	v.add_child(UiKit.button("Zurück", "", UiKit.PAPER, saves.close, Vector2(400, 50), 20))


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
	saves.close()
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
	var bar := UiKit.row(12)
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bar.offset_bottom = -14
	bar.offset_top = -14
	_bottom.add_child(bar)
	_bar = bar
	for e: Array in [["build", "Bauen", "hammer", UiKit.PINK], ["path", "Wege", "path", Color("d9a05f")], ["staff", "Helfer", "staff", UiKit.BLUE], ["book", "Parkbuch", "chart", UiKit.GREEN], ["walk", "Besuchen", "scooter", Color("c07bf0")]]:
		var b := Button.new()
		b.custom_minimum_size = Vector2(126, 100)
		UiKit.style_button(b, e[3], 28)
		b.pressed.connect(func() -> void:
			Sfx.ui("click")
			_on_cat(e[0]))
		var v := UiKit.col(0)
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.offset_bottom = -8
		v.offset_top = 4
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		var ic := UiKit.icon(e[2], 56)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(ic)
		var l := UiKit.label(e[1], 19, Color.WHITE, UiKit.bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		b.add_child(v)
		bar.add_child(b)
		_main[e[0]] = b
	_tray = UiKit.panel(UiKit.PAPER, 28, 12)
	_tray.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_tray.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_tray.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_tray.offset_bottom = -12
	_tray.offset_top = -12
	_tray_scroll = ScrollContainer.new()
	_tray_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tray_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var tv := UiKit.col(8)
	_tray.add_child(tv)
	_tab_row = UiKit.row(6)
	tv.add_child(_tab_row)
	_chips = UiKit.row(6)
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
	match c:
		"path":
			close_tray()
			tools.erase = false
			tools.set_tool(BuildTools.PATH)
		"trash":
			close_tray()
			tools.set_tool(BuildTools.TRASH)
		"book":
			open_park_book("today")
		"walk":
			_enter_walk()
		"build":
			open_tray(_last_cat)
		_:
			if tools.tool != BuildTools.NONE:
				tools.set_tool(BuildTools.NONE)
			open_tray(c)


## Welcher Knopf führt zu dieser Art Bau? Für Bommels Zeigehand.
func aim_for(cat: String) -> Control:
	if cat in ["staff", "crew", "lab"]:
		return _main.staff if not _tray.visible else _tray_close
	if _tray.visible:
		return _tabs.get(cat, _tray_close)
	return _main.build


## Reiter erscheinen erst, wenn es darin etwas zu bauen gibt.
func cat_open(k: String) -> bool:
	if Game.free_mode():
		return true
	if k == "out":
		return Game.stars >= int(Outside.T.road.stars) or park.outside.road > 0 or not park.outside.sites.is_empty()
	return Catalog.ids(k).any(func(id: String) -> bool: return Game.is_unlocked(id) and Isles.forbids(id) == "")


func close_tray() -> void:
	_tray.visible = false
	_bar.visible = true
	_cat = ""


func open_tray(c: String) -> void:
	var fresh := not _tray.visible     # nur beim Öffnen aufploppen, nicht bei jedem Reiter
	_cat = c
	_bar.visible = false
	for box: Container in [_tray_box, _chips, _tab_row]:
		for k in box.get_children():
			k.queue_free()
			box.remove_child(k)
	_tabs.clear()
	var wide := root.size.x > 900.0
	if c == "staff":
		var t := UiKit.label("Wer soll dir helfen?", 24, UiKit.INK, UiKit.bold)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_tab_row.add_child(t)
	else:
		_last_cat = c
		for k: String in Catalog.CATS:
			if not cat_open(k) and k != c or k == "out" and meet.building():
				continue
			var d: Dictionary = Catalog.CATS[k]
			var tab := UiKit.button(d.name if wide else "", d.icon, d.color if k == c else UiKit.PAPER, open_tray.bind(k), Vector2(UiKit.bold.get_string_size(d.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 66.0 if wide else 74.0, 52), 18, d.name)
			_tab_row.add_child(tab)
			_tabs[k] = tab
		var gap := Control.new()
		gap.custom_minimum_size.x = 10
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_tab_row.add_child(gap)
		_tab_row.add_child(UiKit.button("", "trash", UiKit.PAPER, _on_cat.bind("trash"), Vector2(56, 52), 18, "Abreißen"))
	_tray_close = UiKit.button("", "cancel", UiKit.PAPER, close_tray, Vector2(56, 52), 18, "Zu")
	_tab_row.add_child(_tray_close)
	var groups: Dictionary = {"shop": Catalog.GROUPS, "ride": Catalog.RIDE_GROUPS, "deco": Catalog.DECO_GROUPS, "out": Outside.GROUPS}.get(c, {})
	if c == "ride":   # Fächer, in denen es in diesem Land nichts gibt, weglassen
		var here := {}
		for id: String in Catalog.ids("ride"):
			if Isles.forbids(id) == "":
				here[Catalog.item(id).group] = true
		groups = groups.duplicate()
		for g: String in Catalog.RIDE_GROUPS:
			if not here.has(g):
				groups.erase(g)
		if not here.has(_groups.ride):
			_groups.ride = "spin"
	_chips.custom_minimum_size.y = 42   # die Zeile bleibt stehen, auch wenn es nichts zu wählen gibt
	for g: String in groups:
		if c == "deco" and Themes.T.has(g):
			_chips.add_child(_world_chip(g, wide))
			continue
		var chip := UiKit.button(groups[g], "", UiKit.YELLOW if g == _groups[c] else UiKit.PAPER, func() -> void:
			_groups[c] = g
			open_tray(c), Vector2(112, 42) if wide else Vector2(96, 42), 18 if wide else 15)
		chip.set_meta("group", g)
		_chips.add_child(chip)
	if c == "out":
		for k: String in Outside.T:
			if Outside.T[k].has("deco") == (_groups.out == "deco"):
				_tray_box.add_child(town.card(k))
	var ids := Catalog.ids(c) + (["cam"] + Catalog.ids("crew") + Catalog.ids("lab") if c == "staff" else [])
	if not groups.is_empty():
		ids = ids.filter(func(k: String) -> bool: return Catalog.item(k).get("group", "park") == _groups[c])
	ids = ids.filter(func(k: String) -> bool: return Isles.forbids(k) == "")
	var worth := func(k: String) -> int: return int(Catalog.item(k).get("stars", 0))
	ids.sort_custom(func(x: String, y: String) -> bool: return worth.call(x) < worth.call(y))
	var mine := ids.filter(func(k: String) -> bool: return Game.is_unlocked(k))
	# eigene Inselbauten zuerst; von den gesperrten nur die nächsten drei zeigen
	var own := mine.filter(func(k: String) -> bool: return Catalog.item(k).get("isle", "") == Game.isle)
	var shut := ids.filter(func(k: String) -> bool: return not Game.is_unlocked(k))
	if c == "staff":
		_tray_box.add_child(team.crew_card())
		if not park.cams.list.is_empty():
			_tray_box.add_child(watch.card())
	for id: String in own + mine.filter(func(k: String) -> bool: return not k in own) + shut.slice(0, 3):
		_tray_box.add_child(_card(id))
	if shut.size() > 3:
		var m := UiKit.label("und %d\nweitere" % (shut.size() - 3), 17, UiKit.SOFT)
		m.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		m.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		m.custom_minimum_size.x = 84
		_tray_box.add_child(m)
	_tray.visible = true
	_tray_scroll.scroll_horizontal = 0
	_tray_size()
	if fresh:
		UiKit.bounce.call_deferred(_tray)


## Themenwelten als Bildknopf, nur die gewählte zeigt ihren Namen. Gesperrte sieht man erst, wenn sie nahe sind.
func _world_chip(g: String, wide: bool) -> Control:
	var on: bool = g == _groups["deco"]
	var far := int(Catalog.item("mark_" + g).stars) > Game.stars + 6 and not Game.free_mode() and not on
	var b := UiKit.button("", Themes.T[g].icon, UiKit.YELLOW if on else UiKit.PAPER, func() -> void:
		_groups["deco"] = g
		open_tray("deco"), Vector2(54, 42), 17, Themes.T[g].name)
	b.set_meta("group", g)
	b.visible = not far
	return b


func _tray_size() -> void:
	if _tray == null or not _tray.visible:
		return
	# immer gleich breit, die Pfeile haben ihren Platz auch dann, wenn alles hineinpasst
	var room := minf(root.size.x - 60.0, 1180.0) - 112.0
	var more := _tray_box.get_combined_minimum_size().x > room
	for a: Button in [_arrow_l, _arrow_r]:
		a.modulate.a = 1.0 if more else 0.0
		a.disabled = not more
	_tray_scroll.custom_minimum_size = Vector2(room, 176.0)
	_tray.reset_size()


func _scroll_tray(d: int) -> void:
	var tw := create_tween()
	tw.tween_property(_tray_scroll, "scroll_horizontal", _tray_scroll.scroll_horizontal + d * int(_tray_scroll.size.x * 0.8), 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Wie viele davon stehen schon im Park oder vor dem Tor?
func built(id: String) -> int:
	if Outside.T.has(id) and not Outside.PAINT.has(id):
		return park.outside.sites.values().filter(func(s: Outside.Site) -> bool: return s.kind == id).size()
	return park.count(id)


## Häkchen mit Anzahl oben rechts auf der Karte. Ohne Häkchen: noch nicht gebaut.
func tick(b: Button, id: String) -> void:
	var n := built(id)
	if b.has_meta("tick"):
		var old: Control = b.get_meta("tick")
		if int(old.get_meta("n")) == n:
			return
		old.queue_free()
		b.remove_meta("tick")
	if n == 0:
		return
	var t := UiKit.panel(UiKit.PAPER, 14, 4)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	t.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	t.offset_right = -6
	t.offset_left = -6
	t.offset_top = 5
	var r := UiKit.row(3)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_child(UiKit.icon("ok", 20))
	r.add_child(UiKit.label(str(n), 18, UiKit.INK, UiKit.bold))
	t.add_child(r)
	t.set_meta("n", n)
	b.add_child(t)
	b.set_meta("tick", t)


func _refresh_cards() -> void:
	if not _tray.visible:
		return
	for b in _tray_box.get_children():
		if b.has_meta("id"):
			tick(b as Button, b.get_meta("id"))
		if b.has_meta("price"):
			(b.get_meta("price") as Label).add_theme_color_override("font_color", UiKit.INK if Game.can_pay(b.get_meta("cost")) else Color("e2455a"))


func _card(id: String) -> Control:
	var d := Catalog.item(id)
	var free := Game.is_unlocked(id)
	var cost := _cost(id)
	var owned := id == "land" and Park.land >= 3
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
	var p := UiKit.pic(Catalog.pic(id), 104)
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
		if d.cat == "staff":
			pr.text = "%d im Team" % park.staff.count(id) if park.staff.count(id) > 0 else "Bewerber"
			r.get_child(0).visible = false
			b.remove_meta("price")
	elif d.has("isle"):
		p.modulate = Color(0.25, 0.2, 0.4, 0.45)
		r.add_child(UiKit.icon("lock", 22))
		r.add_child(UiKit.icon(Isles.T[d.isle].icon, 26))
	elif d.has("tale"):
		p.modulate = Color(0.25, 0.2, 0.4, 0.45)
		r.add_child(UiKit.icon("lock", 22))
		r.add_child(UiKit.label("Geschichte", 16, UiKit.SOFT, UiKit.bold))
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
	tick(b, id)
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
	if Isles.forbids(id) != "":
		toast(Isles.forbids(id), "sad")
		Sfx.ui("error")
		return
	if not Game.is_unlocked(id) and d.has("isle"):
		toast("%s findest du %s. Schau auf die Weltkarte!" % [d.name, Isles.where(d.isle)], Isles.T[d.isle].icon)
		Sfx.ui("error")
		return
	if not Game.is_unlocked(id) and d.has("tale"):
		toast("Die Lachlaterne bekommst du am Ende der Geschichte.", "lock")
		Sfx.ui("error")
		return
	if not Game.is_unlocked(id):
		toast("%s gibt es ab %d Sternen. Löse Bommels Aufgaben!" % [d.name, d.stars], "lock")
		Sfx.ui("error")
		return
	if d.cat == "staff":
		team.open_hire(id)
		return
	if id == "land" and Park.land >= 3:
		toast("Größer geht die Insel nicht.", "ok")
		return
	if not Game.can_pay(_cost(id)):
		team.broke(_cost(id))
		return
	if d.has("fixed"):
		_ask_fixed(id)
		return
	close_tray()
	tools.set_tool(BuildTools.PLACE, id)


## Neues Land: erst fragen, dann zuschauen, wie es entsteht.
func _ask_fixed(id: String) -> void:
	var g: int = 40 + 2 * Island.GROW[Park.land + 1]
	_dialog("Insel vergrößern\nDie Insel wächst auf %d mal %d Felder.\nDas ist richtig viel neuer Platz!\n\nKostet %s Münzen" % [g, g, UiKit.num(_cost(id))], "island", "Kaufen!", func() -> void:
		close_tray()
		_grow_island(), true)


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
	Game.bommel("Deine Insel ist gewachsen!")
	Game.save_game()


# --- Werkzeugleisten --------------------------------------------------------------

func _on_tool() -> void:
	for c in _action.get_children():
		c.queue_free()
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
			bar.add_child(_hint(d.name if park.lifted == null else "%s versetzen" % d.name, "Tippe auf die Wiese, dann auf Bauen!" if Game.touch else "Klick zum Bauen, rechte Maustaste dreht.", Catalog.pic(tools.item)))
			bar.add_child(UiKit.button("Drehen", "rotate", UiKit.BLUE, tools.rotate_item, Vector2(150, 76)))
			if Game.touch:
				_bar_ok = UiKit.button("Bauen", "ok", UiKit.GREEN, tools.confirm, Vector2(150, 76))
				bar.add_child(_bar_ok)
			_bar_done = UiKit.button("Fertig" if park.lifted == null else "Lieber nicht", "", UiKit.PINK, done, Vector2(110 if park.lifted == null else 150, 76))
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
		BuildTools.AREA:
			team.area_bar(bar)
		BuildTools.TRASH:
			bar.add_child(_hint("Abreißen", "Tippe auf Deko, Buden oder Wege.", Catalog.icon("trash")))
			bar.add_child(UiKit.button("Fertig", "ok", UiKit.GREEN, done, Vector2(140, 76)))
		BuildTools.SITE:
			bar.add_child(_hint(Outside.T[tools.item].names[0], "Schieb es zurecht, dann auf Bauen!" if Game.touch else "Klick zum Bauen, rechte Maustaste dreht.", town.thumb(tools.item, 1)))
			bar.add_child(UiKit.button("Drehen", "rotate", UiKit.BLUE, tools.rotate_item, Vector2(150, 76)))
			if Game.touch:
				_bar_ok = UiKit.button("Bauen", "ok", UiKit.GREEN, tools.confirm, Vector2(150, 76))
				bar.add_child(_bar_ok)
			_bar_done = UiKit.button("Lieber nicht", "", UiKit.PINK, done, Vector2(150, 76))
			bar.add_child(_bar_done)
		BuildTools.LANE:
			bar.add_child(_hint(Outside.T[tools.item].names[0], "Ziehe mit dem Finger über die Felder." if Game.touch else "Halte die Maus gedrückt und ziehe.", town.thumb(tools.item, 1)))
			for e: Array in [["street", "Straße"], ["walk", "Gehweg"], ["clear", "Löschen"]]:
				if Outside.side_ok(e[0]) and (e[0] != "street" or park.outside.road > 0):
					bar.add_child(UiKit.button(e[1], "broom" if e[0] == "clear" else "path", UiKit.YELLOW if tools.item == e[0] else UiKit.PAPER, tools.set_tool.bind(BuildTools.LANE, e[0]), Vector2(140, 76)))
			bar.add_child(UiKit.button("Fertig", "ok", UiKit.GREEN, done, Vector2(130, 76)))
		BuildTools.TRACK:
			bar.queue_free()
			track.build(_action)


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


# --- Bommel und Aufgaben ------------------------------------------------------------

func _build_bommel() -> void:
	_bommel = UiKit.row(6)
	_safe(_bommel, Control.PRESET_TOP_LEFT, 10, 80, 10, 80)
	root.add_child(_bommel)
	var face := UiKit.pic(load("res://assets/thumbs/bommel.png"), 84)
	face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	face.mouse_filter = Control.MOUSE_FILTER_STOP
	face.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			Sfx.ui("swish")
			UiKit.bounce(face)
			if Game.mission < Game.missions().size() and not Game.free_mode():
				say(Game.missions()[Game.mission].tip, true)
			else:
				say(["Hihi, das kitzelt!", "Bau doch mal ein Feuerwerk!", "Ich hab heute schon drei Eis gegessen.", "Tippe auf „Besuchen“, dann läufst du selbst durch den Park!"].pick_random(), true))
	_bommel.add_child(face)
	_bubble = UiKit.panel(UiKit.PAPER, 22, 11)
	_bubble.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_bommel.add_child(_bubble)
	var v := UiKit.col(6)
	_bubble.add_child(v)
	_bubble_text = UiKit.label("", 18)
	_bubble_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bubble_text.custom_minimum_size.x = 236
	v.add_child(_bubble_text)
	_spot_btn = UiKit.button("Zeig mir, wo!", "search", UiKit.YELLOW, func() -> void: show_spot(_spot), Vector2(200, 46), 18)
	_spot_btn.visible = false
	v.add_child(_spot_btn)
	_mission_row = UiKit.row(8)
	v.add_child(_mission_row)
	_mission_bar = UiKit.bar(0, UiKit.GREEN, 170, 15)
	_mission_row.add_child(_mission_bar)
	_mission_num = UiKit.label("0/1", 18, UiKit.SOFT, UiKit.bold)
	_mission_row.add_child(_mission_num)


## Bommel sagt eins nach dem anderen. Kommt etwas Neues, während er noch redet, wartet es, bis er fertig ist.
var _queue: Array[Dictionary] = []
var _heard := {}                   ## Satz -> wann zuletzt gesagt
var _spot: Variant = null          ## wovon er gerade spricht
var _spot_btn: Button
var _say_age := 0.0
var news_log: Array[Dictionary] = []      ## die letzten Meldungen, zum Nachlesen

func say(text: String, force := false) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if not force and now - float(_heard.get(text, -INF)) < Game.AGAIN:
		return
	_heard[text] = now
	var e := {"text": text, "at": Game.say_at, "t": now}
	news_log.push_front(e)
	if news_log.size() > 12:
		news_log.pop_back()
	if force:
		_queue.clear()
		Sfx.hush()
		_speak(e)
	elif _say_t > 0.0 or Sfx.talking():
		_queue.push_back(e)
		if _queue.size() > 5:
			_queue.pop_front()
	else:
		_speak(e)


func _next_say() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	while not _queue.is_empty():
		var e: Dictionary = _queue.pop_front()
		if now - float(e.t) < 75.0:            # was zu lange gewartet hat, stimmt oft nicht mehr
			_speak(e)
			return


## Zur Stelle, von der die Rede ist: Die Kamera fliegt hin, dort steht ein Pfeil.
func show_spot(at: Variant) -> void:
	var p: Variant = SpotMark.place(at)
	if p == null:
		toast("Das hat sich schon erledigt!", "ok")
		return
	Sfx.ui("swish")
	SpotMark.put(park, at)
	match rig.mode:
		CamRig.ORBIT:
			close_tray()
			rig.follow = null
			rig.follow_helper = null
			rig.focus = Vector3(p.x, 0.0, p.z)
			var big := maxf((at as Building).size.x, (at as Building).size.y) * 2.2 if at is Building else 0.0
			rig.dist = 17.0 + big
			rig.pitch = 0.85
			if at is Building and not (at as Building).def.cat == "deco":
				show_building(at)
		CamRig.WALK:
			var d: Vector3 = p - rig.player.pos
			rig.walk_yaw = atan2(-d.x, -d.z)


func _speak(e: Dictionary) -> void:
	var text: String = e.text
	_say_t = 4.0 + text.length() * 0.075
	_say_age = 0.0
	_spot = e.at
	_spot_btn.visible = SpotMark.place(_spot) != null
	_bubble_text.text = text
	_mission_row.visible = false
	_bubble.visible = true
	_bubble.reset_size()
	UiKit.bounce.call_deferred(_bubble)
	Game.bommel(text)


func _refresh_mission() -> void:
	if _say_t > 0.0:
		return
	if Game.free_mode() or Game.mission >= Game.missions().size():
		_bubble.visible = false
		return
	var m: Dictionary = Game.missions()[Game.mission]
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


func toast(text: String, icon: String, secs := 3.0, at: Variant = Game.toast_at) -> void:
	for k in _toasts.get_children():       # dieselbe Meldung steht nie doppelt da
		if k.get_meta("text", "") == text and not k.is_queued_for_deletion() and k.modulate.a > 0.9:
			UiKit.bounce(k)
			return
	while _toasts.get_child_count() > 2:
		var o := _toasts.get_child(0)
		_toasts.remove_child(o)
		o.queue_free()
	var p := UiKit.panel(UiKit.PAPER, 24, 10)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.set_meta("text", text)
	var r := UiKit.row(8)
	p.add_child(r)
	r.add_child(UiKit.icon(icon, 34))
	var l := UiKit.label(text, 20)
	if root.size.x < 900:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 520
	r.add_child(l)
	if SpotMark.place(at) != null:
		secs = 7.0
		p.mouse_filter = Control.MOUSE_FILTER_STOP
		p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var go := UiKit.label("Zeig mir!", 18, Color("2f7fd0"), UiKit.bold)
		go.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.add_child(UiKit.icon("point", 26))
		r.add_child(go)
		p.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed:
				show_spot(at)
				p.queue_free())
	_toasts.add_child(p)
	UiKit.bounce.call_deferred(p)
	var tw := p.create_tween()
	tw.tween_interval(secs)
	tw.tween_property(p, "modulate:a", 0.0, 0.35)
	tw.tween_callback(p.queue_free)


# --- Infotafel -------------------------------------------------------------------

func _new_info() -> VBoxContainer:
	var fresh := _info == null and Engine.get_process_frames() - _info_gone > 2      # neu gezeichnet ist nicht neu geöffnet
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
	if fresh:
		UiKit.bounce.call_deferred(_info)
	_keep_info.call_deferred()
	return v


## Beim Mitbauen gehören Kasse, Helfer und Vorplatz dem Parkchef.
func guest_only() -> bool:
	if meet.building():
		toast("Darum kümmert sich der Parkchef.", "crown")
		return true
	return false


func show_building(b: Building) -> void:
	if _info:
		_info.queue_free()
		_info = null
		_info_gone = Engine.get_process_frames()
	if _info_b and is_instance_valid(_info_b):
		if _info_b is Landmark:
			(_info_b as Landmark).ring(false)
		_info_b.mat.set_shader_parameter("flash", 0.0)
	_info_b = b
	_info_g = null
	rig.follow = null
	rig.follow_helper = null
	team.shown = null
	if tools.tool != BuildTools.AREA:
		tools.turf.show_for(null)
	town.shown = ""
	if b == null:
		return
	close_tray()
	if b is Ride and _hello != b:
		Sfx.ui("go_" + b.id, 0.55)
	_hello = b
	b.mat.set_shader_parameter("flash", 0.35)
	var tw := b.create_tween()
	tw.tween_method(func(x: float) -> void: b.mat.set_shader_parameter("flash", x), 0.6, 0.0, 0.7)
	var v := _new_info()
	var head := UiKit.row(10)
	v.add_child(head)
	head.add_child(UiKit.pic(Catalog.pic(b.id), 72))
	var hv := UiKit.col(0)
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(hv)
	v.custom_minimum_size.x = 324      # immer gleich breit, lange Namen werden kleiner
	var tl := UiKit.label(b.title(), 24 if b.title().length() < 13 else 19 if b.title().length() < 18 else 16, UiKit.INK, UiKit.bold)
	tl.clip_text = true
	tl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hv.add_child(tl)
	if b.level > 1:
		var lr := UiKit.row(2)
		for i in b.level:
			lr.add_child(UiKit.icon("level", 24))
		hv.add_child(lr)
	head.custom_minimum_size.y = 80
	var stl := UiKit.label("", 17, UiKit.SOFT)
	stl.clip_text = true
	hv.add_child(stl)
	var x := UiKit.button("", "cancel", UiKit.PAPER, func() -> void: show_building(null), Vector2(46, 46))
	x.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	head.add_child(x)
	if meet.building():
		meet.info(v, b, stl)
		_update_info()
		return
	if b is Landmark:
		_landmark_info(v, b as Landmark, stl)
		return
	if b.def.cat == "deco":
		_deco_info(v, b, stl)
		return
	# Jede Zeile hat ihren festen Platz, egal was gerade los ist. Fehlt etwas, bleibt die Zeile leer.
	var main := _slot(v, 64)           # 1. großer Knopf
	var fix := UiKit.button("Selbst reparieren!", "repair", UiKit.ORANGE, func() -> void: _tap_repair(b), Vector2(0, 64), 22)
	_info_live.push_back(func() -> void: fix.visible = b.shut_reason() in ["broken", "dirty"] and (b is Ride or b is Shop) or b is Ride and (b as Ride).state == Ride.BROKEN)
	main.add_child(fix)
	hammer_btn = UiKit.button("Mithämmern!", "hammer", UiKit.ORANGE, func() -> void:
		b.hurry(1.5)
		Sfx.own(["hammer", "saw", "drill"].pick_random(), rig.focus, 0.8)
		Fx.burst(park, b.global_transform * Vector3(randf_range(-1, 1), 1.2, float(b.def.d) - 1.0), "sparks")
		if b.works <= 0.0:
			show_building(b), Vector2(0, 64), 23)
	hammer_btn.visible = b.works > 0.0
	main.add_child(hammer_btn)
	if b is Ride:
		var r := b as Ride
		var go := UiKit.button("Zuschauen!" if r is StageRide else "Mitfahren!", "camera", UiKit.PINK, func() -> void: _enter_ride(r), Vector2(0, 64), 25 if r.id != "stage" else 18)
		main.add_child(go)
		if r.id == "stage":
			main.add_child(UiKit.button("Auftreten!", "stage", UiKit.YELLOW, start_star, Vector2(0, 64), 18))
		_info_live.push_back(func() -> void:
			go.visible = r.state != Ride.BROKEN and r.works <= 0.0 and (not r is Coaster or (r as Coaster).finished_track)
			if r.shut_reason() in ["works", "closed"]:
				stl.text = "Noch %d Sekunden Umbau" % ceili(r.works) if r.works > 0.0 else "Geschlossen"
			elif not park.connected(r):
				stl.text = "Kein Weg zum Eingang!"
			elif r is Coaster and not (r as Coaster).finished_track:
				stl.text = "Strecke fehlt noch"
			else:
				stl.text = ["%d warten, steigt ein" % r.queue.size(), "Fährt! %d warten" % r.queue.size(), "Alle steigen aus", "Kaputt!"][r.state])
	elif b is Shop:
		var s := b as Shop
		_info_live.push_back(func() -> void:
			var why := s.shut_reason()
			fix.text = "Selbst putzen!" if why == "dirty" else "Selbst reparieren!"
			stl.text = {"works": "Noch %d Sekunden Umbau" % ceili(s.works), "broken": "Kaputt! Schraubi kommt", "dirty": "Zu schmutzig! Putzi kommt", "closed": "Geschlossen", "": "Offen, %d warten" % s.line.size() if park.connected(b) else "Kein Weg zum Eingang!"}[why])
	elif b is Hotel:
		_info_live.push_back(func() -> void: stl.text = "Kein Weg zum Eingang!" if not park.connected(b) else "%d von %d Betten belegt" % [(b as Hotel).sleepers.size(), (b as Hotel).beds()])
	elif b is Lab:
		main.add_child(UiKit.button("Was erfinden wir?", "idea", UiKit.PINK, open_park_book.bind("lab"), Vector2(0, 64), 22))
		_info_live.push_back(func() -> void: stl.text = "Kein Weg zum Eingang!" if not park.connected(b) else "Tüftelt an: %s" % Research.title(park.research.now) if park.research.busy() else "Wartet auf eine Idee")
	elif b is AirPad:
		_info_live.push_back(func() -> void: stl.text = "Bringt Besucher aus der Luft" if park.connected(b) else "Kein Weg zum Eingang!")
	elif b is CrewHouse:
		main.add_child(UiKit.button("Mein Team", "staff", UiKit.BLUE, team.open_list, Vector2(0, 64), 22))
		_info_live.push_back(func() -> void: stl.text = "Kein Weg zum Eingang!" if not park.connected(b) else "%d von %d Plätzen belegt" % [(b as CrewHouse).used.size(), (b as CrewHouse).places()])
	var fine := UiKit.label("Alles läuft!", 20, UiKit.SOFT)
	fine.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fine.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fine.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(fine)
	_info_live.push_back(func() -> void: fine.visible = not main.get_children().any(func(c: Control) -> bool: return c is Button and c.visible))
	var up := _slot(v, 54)             # 2. Umbau
	if b.works > 0.0:
		var bar := UiKit.bar(0.0, UiKit.ORANGE, 286, 24)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		up.add_child(bar)
		_info_live.push_back(func() -> void:
			if b.works <= 0.0:
				show_building.call_deferred(b)
				return
			bar.value = 1.0 - b.works / maxf(1.0, b.works_all))
	elif b.level < Catalog.MAX_LEVEL:
		up.add_child(UiKit.button("%s-Umbau  %s" % [["Super", "Mega"][b.level - 1], UiKit.num(b.upgrade_cost())], "level", UiKit.YELLOW if b.level == 1 else UiKit.PINK, func() -> void: _ask_upgrade(b), Vector2(0, 54), 20))
	else:
		var top := UiKit.button("Höchste Stufe", "level", Color("efebf5"), func() -> void: pass, Vector2(0, 54), 20)
		top.disabled = true
		up.add_child(top)
	var pr := _slot(v, 52)             # 3. Preis
	if b.def.get("price", 0) > 0:
		var row := _price_row(b)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pr.add_child(row)
	else:
		var free := UiKit.label("Kostet keinen Eintritt", 18, UiKit.SOFT)
		free.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pr.add_child(free)
	var st := _slot(v, 30)             # 4. Spaß und Zustand
	if b is Ride or b is Shop:
		var fb: ProgressBar
		if b is Ride:
			st.add_child(UiKit.icon("smile", 26))
			fb = UiKit.bar(0.5, UiKit.PINK, 96)
			fb.tooltip_text = "Spaß"
			st.add_child(fb)
		st.add_child(UiKit.icon("wrench", 26))
		var wb := UiKit.bar(0.5, UiKit.GREEN, 96)
		wb.tooltip_text = "Zustand"
		st.add_child(wb)
		_info_live.push_back(func() -> void:
			if b is Ride:
				fb.value = (b as Ride).joy() / 180.0
				wb.value = 0.02 if (b as Ride).state == Ride.BROKEN else 1.0 - (b as Ride).wear * 0.9
			else:
				var s := b as Shop
				wb.value = 0.02 if s.broken else 1.0 - (s.dirt / Shop.DIRTY if s.id == "toilet" else s.wear) * 0.95)
	var sr := _slot(v, 32)             # 5. Zahlen
	sr.add_child(UiKit.icon("people", 28))
	var nl := UiKit.label("0", 19)
	nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sr.add_child(nl)
	sr.add_child(UiKit.icon("coin", 28))
	var il := UiKit.label("0", 19)
	il.custom_minimum_size.x = 80
	sr.add_child(il)
	_info_live.push_back(func() -> void:
		nl.text = UiKit.num(b.visits)
		il.text = UiKit.num(b.income))
	var tools_ := _slot(v, 54)         # 6. immer dieselben vier Knöpfe
	var tile := func(icon: String, tip: String, c: Color, cb: Callable, ok := true) -> Button:
		var t := UiKit.button("", icon, c if ok else Color("efebf5"), cb, Vector2(0, 54), 18, tip)
		t.disabled = not ok
		if not ok:
			t.modulate.a = 0.35
		tools_.add_child(t)
		return t
	if b is HouseRide:
		tile.call("door", "Zimmer bauen", UiKit.BLUE, func() -> void: rooms.open(b as HouseRide), b.works <= 0.0 and Game.helper.is_empty())
	else:
		tile.call("ride", "Strecke bauen", UiKit.BLUE, func() -> void: tools.edit_track(b as Coaster), b is Coaster and b.works <= 0.0)
	tile.call("pencil", "Eigener Name", UiKit.PAPER, friends.rename.bind(b))
	tile.call("open" if b.closed else "closed", "Öffnen" if b.closed else "Schließen", UiKit.GREEN if b.closed else UiKit.PAPER, func() -> void:
		b.closed = not b.closed
		if b.closed:
			b.clear_out()
		b.cordon(b.shut_reason())
		Sfx.ui("place")
		show_building(b))
	tile.call("trash", "Abreißen, du bekommst %s zurück" % UiKit.num(int(b.def.cost) / 2), UiKit.PAPER, func() -> void: _ask_remove(b))
	v.add_child(_colors(b))            # 7. Farben, liegen immer bereit
	_update_info()


## Aufgebaute Deko: versetzen, drehen, noch eins davon, färben oder abreißen.
func _deco_info(v: VBoxContainer, b: Building, sub: Label) -> void:
	sub.text = "Macht den Park schön" if int(b.def.get("beauty", 0)) > 0 else "Steht im Park"
	if b.def.has("text"):
		var l := UiKit.label(b.def.text, 17, UiKit.SOFT)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 286
		v.add_child(l)
	var r := _slot(v, 58)
	r.add_child(UiKit.button("Versetzen", "hand", UiKit.BLUE, func() -> void:
		show_building(null)
		tools.lift(b), Vector2(0, 58), 20))
	var turn := UiKit.button("Drehen", "rotate", UiKit.PAPER, func() -> void: _turn_deco(b), Vector2(0, 58), 20)
	turn.disabled = b.on_way
	turn.modulate.a = 0.35 if b.on_way else 1.0
	r.add_child(turn)
	var q := _slot(v, 54)
	q.add_child(UiKit.button("Noch eins  %s" % UiKit.num(int(b.def.cost)), "plus", UiKit.GREEN, func() -> void:
		show_building(null)
		_pick_card(b.id), Vector2(0, 54), 19))
	q.add_child(UiKit.button("Weg damit", "trash", UiKit.PAPER, func() -> void: _ask_remove(b), Vector2(0, 54), 19, "Du bekommst %s zurück" % UiKit.num(int(b.def.cost) / 2)))
	v.add_child(_colors(b))
	_update_info()


## Um eine Vierteldrehung, wenn dort Platz ist.
func _turn_deco(b: Building) -> void:
	var to := (b.rot + 1) % 4
	park.lifted = b
	var why := park.can_place(b.id, b.origin, to)
	park.lifted = null
	if why != "":
		toast("Zum Drehen ist hier kein Platz.", "info")
		Sfx.ui("error")
		return
	var h := b.hue
	var o := b.origin
	var id := b.id
	park.remove(b, false)
	var n := park.place(id, o, to, true)
	n.set_hue(h)
	Sfx.ui("click")
	show_building(n)


func _colors(b: Building) -> HBoxContainer:
	var r := UiKit.row(6)
	r.custom_minimum_size.y = 40
	for i in 6:
		var h := i / 6.0
		var c := Button.new()
		c.custom_minimum_size = Vector2(42, 40)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UiKit.style_button(c, Color.from_hsv(fposmod(0.99 + h, 1.0), 0.6, 1.0), 20, 0)
		c.tooltip_text = "Farbe"
		c.pressed.connect(func() -> void:
			b.set_hue(h)
			Sfx.ui("pop"))
		r.add_child(c)
	return r


## Zeile mit fester Höhe in der Infotafel. Knöpfe darin teilen sich die Breite.
func _slot(v: VBoxContainer, h: float) -> HBoxContainer:
	var r := UiKit.row(8)
	r.custom_minimum_size = Vector2(286, h)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.child_entered_tree.connect(func(c: Node) -> void:
		if c is Button or c is Label:
			(c as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL)
	v.add_child(r)
	return r


func _ask_upgrade(b: Building) -> void:
	var c := b.upgrade_cost()
	if not Game.can_pay(c):
		team.broke(c)
		return
	var what := "Größer, schöner und beliebter. Alle zahlen gern mehr."
	if b is Ride:
		what = Catalog.UPGRADES[b.id][b.level - 1]
	_dialog("%s-%s\n%s\n\nKostet %s Münzen" % [["Super", "Mega"][b.level - 1], b.def.name, what, UiKit.num(c)], "level", "Umbauen!", func() -> void:
		if is_instance_valid(b):
			_upgrade(b), true)


## Umbau beginnen. Den Rest macht das Gebäude selbst, siehe Building.start_works().
func _upgrade(b: Building) -> void:
	var c := b.upgrade_cost()
	if not Game.can_pay(c) or b.level >= Catalog.MAX_LEVEL or b.works > 0.0:
		return
	Game.pay(c)
	Game.count_stat("upgrades")
	b.start_works()
	rig.focus = b.position
	rig.dist = clampf(maxf(maxf(b.size.x, b.size.y) * 5.0, float(b.def.h) * 2.6), 12.0, 48.0)
	show_building(b)
	toast("Umbau! Solange ist hier geschlossen.", "hammer")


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
		var p := UiKit.pic(Catalog.pic(id), 44)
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
	l.custom_minimum_size.x = 92
	r.add_child(l)
	var b := UiKit.bar(0.5, c, 184)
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
	if g.rare != "":
		friends.spot(g)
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
	var fc := UiKit.label("", 18, UiKit.SOFT)
	v.add_child(fc)
	var a := _stat_row(v, "Laune", UiKit.PINK)
	var b := _stat_row(v, "Satt", UiKit.ORANGE)
	var c := _stat_row(v, "Kein Durst", UiKit.BLUE)
	var d := _stat_row(v, "Klo", Color("b388ff"))
	var e := _stat_row(v, "Ausgeruht", UiKit.GREEN)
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
		fc.text = "Gefühl: %s" % Guest.FACE_NAME[g.face]
		a.value = g.happy / 100.0
		b.value = 1.0 - g.hunger / 100.0
		c.value = 1.0 - g.thirst / 100.0
		d.value = 1.0 - g.toilet / 100.0
		e.value = 1.0 - g.tired / 100.0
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
	c.child_entered_tree.connect(func(n: Node) -> void:
		if n is Control and n.get_parent() == c:
			UiKit.guard.call_deferred(n))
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
	rig.player.tale.connect(tale.start)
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
	_guest = _special
	# Bedürfnisse
	var p := UiKit.panel(UiKit.PAPER, 26, 12)
	_safe(p, Control.PRESET_TOP_LEFT, 14, 12, 14, 12)
	_special.add_child(p)
	var g := GridContainer.new()
	g.columns = 10 if root.size.x > 1000.0 else 6
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 5)
	p.add_child(g)
	for e: Array in [["happy", "smile", UiKit.PINK], ["hunger", "burger", UiKit.ORANGE], ["thirst", "drink", UiKit.BLUE], ["toilet", "toilet", Color("b388ff")], ["tired", "bed", UiKit.GREEN]]:
		g.add_child(UiKit.icon(e[1], 32))
		var b := UiKit.bar(0.5, e[2], 58, 15)
		g.add_child(b)
		_guest_ui[e[0]] = b
	var mr := UiKit.panel(UiKit.PAPER, 26, 8)
	var my := 72.0 if root.size.x > 1000.0 else 106.0
	var ml_ := UiKit.row(8)
	_safe(ml_, Control.PRESET_TOP_LEFT, 14, my, 14, my)
	ml_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_special.add_child(ml_)
	ml_.add_child(mr)
	play.build(_special, ml_)
	_guest_ui["needs"] = p
	_guest_ui["line"] = ml_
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
	_guest_ui["tools"] = tr
	var slim := root.size.x < 900.0
	var bb := UiKit.button("" if slim else "Rucksack", "backpack", UiKit.ORANGE, func() -> void: open_book("bag"), Vector2(64 if slim else 190, 60), 21, "Rucksack (R)")
	tr.add_child(bb)
	_guest_ui["bag"] = bb
	tr.add_child(UiKit.button("" if slim else "Mein Heft", "stamp", UiKit.YELLOW, func() -> void: open_book("hero"), Vector2(64 if slim else 165, 60), 21, "Heldenpass, Stempel, Fotos, Zimmer"))
	if meet.building():
		_guest_ui["chef"] = UiKit.button("Bauen", "hammer", UiKit.GREEN, leave_special, Vector2(150, 60), 22, "Beim Bauen helfen")
	else:
		_guest_ui["chef"] = UiKit.button("" if slim else "Parkchef" if Game.mode != "visit" else "Heimreise", "exit", UiKit.PINK, leave_special, Vector2(64 if slim else 165, 60), 21, "Zurück zum Bauen")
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
	play.row(er)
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
		h.add_child(UiKit.label("Laufen: W A S D oder Pfeile\nUmschauen: Maus ziehen\nAktion: E, 2, 3, 4\nHüpfen: Leertaste, Spielzeug: Q", 16, UiKit.SOFT))
		_special.add_child(h)
		var tw := h.create_tween()
		tw.tween_interval(14.0)
		tw.tween_property(h, "modulate:a", 0.0, 0.8)
	meet.bar(_special)
	_refresh_guest()


func _refresh_guest() -> void:
	var p := rig.player
	if p == null or not _guest_ui.has("money"):
		return
	_guest_ui.happy.value = p.happy / 100.0
	_guest_ui.hunger.value = 1.0 - p.hunger / 100.0
	_guest_ui.thirst.value = 1.0 - p.thirst / 100.0
	_guest_ui.toilet.value = 1.0 - p.toilet / 100.0
	_guest_ui.tired.value = 1.0 - p.tired / 100.0
	_guest_ui.money.text = str(p.money)
	var riding := p.state == Guest.RIDE
	_guest_ui.needs.visible = not riding
	_guest_ui.line.visible = not riding
	_guest_ui.tools.visible = not riding
	play.refresh()
	_guest_ui.trash.visible = p.held != ""
	if p.held != "":
		_guest_ui.trash.texture = Catalog.icon("trash") if p.held == "trash" else Catalog.thing_pic(Catalog.thing_id(p.held, p.size) if p.held in Crowd.FOOD else p.held)
	if root.size.x >= 900.0:
		_guest_ui.bag.text = "Rucksack %d" % Game.bag_count()
	if _stall and (not is_instance_valid(_stall_shop) or not _stall_shop.is_open() or Vector2(p.pos.x - _stall_shop.position.x, p.pos.z - _stall_shop.position.z).length() > 5.0):
		close_stall()
	_place_acts(p.actions())


const KEYS := "E234"
## Platz je Art: 0 der Ort vor dir, 1 Leute, 2 was du in der Hand hast, 3 was herumliegt oder herumsteht
const ACT_SLOT := {"talk": 1, "hand": 1, "handshake": 1, "spark": 1, "egg": 1, "paw": 1, "eat": 2, "trash": 2, "balloon": 2, "broom": 3, "seat": 3, "wish": 3, "droplet": 3, "dance": 3}

## Vier feste Plätze für das, was man gerade tun kann. Ein Knopf wandert nie, solange es ihn gibt.
func _place_acts(all: Array) -> void:
	if (_guest_ui.acts as Control).get_child_count() == 0:
		_acts = [{}, {}, {}, {}]
	var next := [{}, {}, {}, {}]
	var late := []
	for a: Dictionary in all:              # was schon da war, bleibt, wo es ist
		var old := -1
		for i in 4:
			if not (_acts[i] as Dictionary).is_empty() and _acts[i].text.get_slice(" (", 0) == a.text.get_slice(" (", 0) and next[i].is_empty():
				old = i
		if old >= 0:
			next[old] = a
		else:
			late.push_back(a)
	for a: Dictionary in late:
		var w: int = ACT_SLOT.get(a.icon, 0)
		if a.icon == "drink" and a.text.begins_with("Trinken"):
			w = 2
		for i: int in [w, 0, 3, 2, 1]:
			if next[i].is_empty():
				next[i] = a
				break
	_acts = next
	var av: VBoxContainer = _guest_ui.acts
	if av.get_child_count() == 0:
		for i in 4:                        # von oben nach unten 4, 3, 2, E: der wichtigste liegt beim Daumen
			var n := 3 - i
			var nb := UiKit.button(" ", "ok", UiKit.GREEN if n == 0 else UiKit.PAPER, _do_act.bind(n), Vector2(320, 66 if n == 0 else 54), 20 if n == 0 else 18)
			nb.clip_text = true
			av.add_child(nb)
	for i in 4:
		var b: Button = av.get_child(3 - i)
		var a: Dictionary = _acts[i]
		b.modulate.a = 0.0 if a.is_empty() else 1.0
		b.disabled = a.is_empty()
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE if a.is_empty() else Control.MOUSE_FILTER_STOP
		if a.is_empty():
			continue
		b.icon = Catalog.icon(a.icon)
		b.text = a.text if Game.touch else "%s   [%s]" % [a.text, KEYS[i]]
		b.add_theme_font_size_override("font_size", (20 if i == 0 else 18) if b.text.length() < 26 else 16 if b.text.length() < 34 else 14)


func _do_act(i: int) -> void:
	if rig.player == null or _mini or _book:
		return
	if i == 0 and _acts[0].is_empty():     # E nimmt sonst einfach das Erste, was geht
		for k in 4:
			if not _acts[k].is_empty():
				i = k
				break
	if _acts[i].is_empty():
		return
	(_acts[i]["do"] as Callable).call()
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
	if who == "Bommel":
		Game.bommel(text)
	else:
		Game.speak(text)
	var tw := p.create_tween()
	tw.tween_interval(3.2)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)


func _start_mini(shop: Shop) -> void:
	if _mini and is_instance_valid(_mini):
		return
	close_stall()
	var g := StallGame.new()
	_mini = g
	g.setup(shop.id, park.director.level())
	_wire_race(g)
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


## Tierrennen mit Freunden: Einladung, Mitmacher, Start und Spielstand laufen über das Treffen.
func _wire_race(g: StallGame) -> void:
	if g.kind != "game_race":
		return
	g.race_call.connect(func() -> void: Net.send({"k": "rq"}))
	g.race_say.connect(func(m: Dictionary) -> void: Net.send(m))


var _invite: Control

func hear_race(id: String, m: Dictionary) -> void:
	var g := _mini as StallGame if _mini is StallGame else null
	if g and g.kind != "game_race":
		g = null
	var who := str(Net.people[id].name) if Net.people.has(id) else "Ein Freund"
	match str(m.get("k", "")):
		"rq":
			if g == null and rig.player:
				_race_invite(id, who)
		"rj":
			if g and g.host == "" and g.lobby >= 0.0 and not g.peers.any(func(p: Dictionary) -> bool: return p.id == id) and g.peers.size() < 4:
				g.peers.push_back({"id": id, "name": who.left(12)})
				Sfx.ui("star")
		"rg":
			if g and g.host == id and g.phase == MiniGame.INTRO and m.get("p") is Array:
				var l := []
				for e: Variant in (m.p as Array).slice(0, 5):
					if e is Array and e.size() == 2:
						l.push_back({"id": str(e[0]).left(40), "name": str(e[1]).left(12)})
				if l.any(func(q: Dictionary) -> bool: return q.id == Net.me):
					g.start_with(l)
		"rp":
			if g:
				g.peer_at(id, Share._n(m.get("n"), 0, StallGame.GOAL))
		"rn":
			if g and g.host == id and m.get("a") is Array and m.get("o") is Array and m.a.size() == m.o.size() and m.a.size() <= 5:
				g.npcs_at(m.a.map(func(v: Variant) -> int: return Share._n(v, -1, StallGame.GOAL)), m.o)


## Zwölf Sekunden lang kann man mitrennen.
func _race_invite(id: String, who: String) -> void:
	if _invite and is_instance_valid(_invite):
		return
	var p := UiKit.panel(UiKit.PAPER, 26, 14)
	p.set_anchors_preset(Control.PRESET_CENTER_TOP)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.offset_top = 150
	root.add_child(p)
	_invite = p
	var r := UiKit.row(12)
	p.add_child(r)
	r.add_child(UiKit.pic(load("res://assets/thumbs/%s.png" % ModelsFair.RACERS.get(Game.isle, "race_horse")), 72))
	r.add_child(UiKit.label("%s startet ein Tierrennen!" % who, 24, UiKit.INK, UiKit.bold))
	r.add_child(UiKit.button("Mitrennen!", "ok", UiKit.GREEN, func() -> void:
		p.queue_free()
		if _mini and is_instance_valid(_mini):
			return
		var g := StallGame.new()
		_mini = g
		g.setup("game_race", park.director.level())
		g.host = id
		g.host_name = who.left(12)
		g.lobby = 18.0
		g._btns = []
		_wire_race(g)
		root.add_child(g)
		g.tree_exited.connect(func() -> void: _mini = null)
		g.finished.connect(func(prize: Dictionary) -> void:
			if rig.player:
				rig.player.won(prize))
		g.again.connect(g.queue_free)
		Net.send({"k": "rj", "to": id}), Vector2(190, 66), 22))
	Sfx.ui("bell")
	UiKit.bounce.call_deferred(p)
	var tw := p.create_tween()
	tw.tween_interval(11.0)
	tw.tween_callback(p.queue_free)


func start_guide(topic := "") -> void:
	if _guide:
		return
	_guide = Guide.new()
	root.add_child(_guide)
	_guide.setup(self, topic)
	guide_layout()


## Nur diese großen Knöpfe zeigen. Leer heißt: alle.
func show_main(names: Array) -> void:
	for k: String in _main:
		_main[k].visible = names.is_empty() or k in names
	_bar.reset_size.call_deferred()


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
	if park.crowd.player:
		park.crowd.player.receive(id)
	else:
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
	Game.bommel("Oh nein! %s hat sich verlaufen. Hilfst du suchen?" % n)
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
			p.receive("lolly")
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
	Game.bommel("Erfunden! " + Research.title(id))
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
	p.custom_minimum_size = Vector2(width, minf(640.0, root.size.y - 24.0) if width >= 820.0 else root.size.y - 200.0)
	_ledger.add_child(p)
	var v := UiKit.col(12)
	p.add_child(v)
	var tr := UiKit.row(8)
	tr.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(tr)
	var slim := width < 820.0
	for e: Array in ParkBook.TABS:
		var here: bool = e[0] == tab
		if slim:
			tr.add_child(UiKit.button("", e[2], UiKit.YELLOW if here else UiKit.PAPER, open_park_book.bind(e[0]), Vector2(54, 56), 19, e[1]))
			continue
		# jeder Reiter ist gleich breit und immer beschriftet: Bild oben, Name darunter
		var b := UiKit.button("", "", UiKit.YELLOW if here else UiKit.PAPER, open_park_book.bind(e[0]), Vector2((width - 170.0) / ParkBook.TABS.size(), 68), 15)
		var k := UiKit.col(0)
		k.set_anchors_preset(Control.PRESET_FULL_RECT)
		k.offset_bottom = -6
		k.alignment = BoxContainer.ALIGNMENT_CENTER
		b.add_child(k)
		var ic := UiKit.icon(e[2], 34)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		k.add_child(ic)
		var nl := UiKit.label(e[1], 14, UiKit.INK, UiKit.bold)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		k.add_child(nl)
		tr.add_child(b)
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
	sc.custom_minimum_size = Vector2(width - 36.0, minf(page.get_combined_minimum_size().y + 4.0, minf(640.0, root.size.y - 24.0) - 124.0 if not slim else root.size.y - 340.0))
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
	head.add_child(UiKit.pic(Catalog.pic(shop.id), 64))
	var t := UiKit.col(0)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	t.add_child(UiKit.label("Was darf es sein?", 26, UiKit.INK, UiKit.bold))
	t.add_child(UiKit.label(shop.title(), 17, UiKit.SOFT))
	head.add_child(UiKit.button("", "cancel", UiKit.PAPER, close_stall, Vector2(52, 52)))
	var menu: Array = Catalog.menu(shop.id)
	var g := GridContainer.new()
	g.columns = menu.size() if root.size.x > 900.0 or menu.size() < 4 else 3
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(g)
	for i in menu.size():
		var m: Array = menu[i]
		var id: String = m[4]
		var c := Button.new()
		c.custom_minimum_size = Vector2(158 if menu.size() < 5 else 118, 204 if shop.def.need in ["hunger", "thirst"] else 176)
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
			pic = UiKit.pic(Catalog.thing_pic(id), [62.0, 84.0, 104.0][Catalog.portion(id)[1] - 1] if shop.def.need in ["hunger", "thirst"] else 86.0)
		pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cv.add_child(pic)
		var n := UiKit.label(m[0], 17, UiKit.INK, UiKit.bold)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(n)
		if shop.def.need in ["hunger", "thirst"]:
			# so oft kann man abbeißen oder trinken
			var br := UiKit.row(2)
			br.alignment = BoxContainer.ALIGNMENT_CENTER
			for k in Catalog.portion(id)[1]:
				br.add_child(UiKit.icon("drink" if shop.def.need == "thirst" else "eat", 24))
			cv.add_child(br)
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
	if Game.mode == "visit":
		friends.leave()
		return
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
		on.add_child(_thing_card(Catalog.thing_id(p.held, p.size) if p.held in Crowd.FOOD else p.held, 1, 58))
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
	g.columns = 8 if root.size.x > 1050.0 else 6 if root.size.x > 900.0 else 4
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	var shelf := UiKit.panel(Color("d9a873"), 22, 16)
	shelf.add_child(g)
	var got := 0
	var all := 0
	for id: String in Catalog.THINGS:
		if not Catalog.THINGS[id].kind in ["toy", "hat", "balloon"]:
			continue
		all += 1
		var n: int = Game.home.get(id, 0)
		got += int(n > 0)
		var c := _thing_card(id, maxi(1, n), 92, n == 0)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(c)
	v.add_child(UiKit.scroll(shelf, _book_room()))
	var l := UiKit.label("Mein Zimmer: %d von %d verschiedenen Andenken" % [got, all], 21)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)


# --- Fotos, Stempel, Figur ---------------------------------------------------------------

const PHOTOS := "user://fotos"

func _photo() -> void:
	park.play.photo_taken()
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


## So hoch darf der Inhalt einer Seite im Heft werden, darunter steht noch eine Zeile.
func _book_room() -> float:
	return (minf(612.0, root.size.y - 24.0) if root.size.x > 900.0 else root.size.y - 200.0) - 154.0


func open_book(tab: String) -> void:
	if _book:
		_book.queue_free()
	_book = _dim()
	var p := UiKit.panel(UiKit.PAPER, 32, 18)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	# immer gleich groß und an derselben Stelle, damit die Reiter nicht wandern
	p.custom_minimum_size = Vector2(minf(1090.0, root.size.x - 24.0), minf(612.0, root.size.y - 24.0) if root.size.x > 900.0 else root.size.y - 200.0)
	_book.add_child(p)
	var v := UiKit.col(12)
	p.add_child(v)
	var tr := UiKit.row(8)
	tr.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(tr)
	var slim := root.size.x < 900.0
	for e: Array in [["hero", "Held", "spark"], ["bag", "Rucksack", "backpack"], ["room", "Zimmer", "home"], ["stamps", "Stempel", "stamp"], ["pals", "Sammlung", "star"], ["wall", "Preise", "ticket"], ["photos", "Fotos", "album"], ["look", "Figur", "shirt"]]:
		tr.add_child(UiKit.button("" if slim else e[1], e[2], UiKit.YELLOW if e[0] == tab else UiKit.PAPER, open_book.bind(e[0]), Vector2(minf(62.0, (root.size.x - 170.0) / 8.0) if slim else 116, 56), 15, e[1]))
	tr.add_child(UiKit.button("", "cancel", UiKit.PAPER, func() -> void:
		_book.queue_free()
		_book = null, Vector2(56, 56)))
	var cols := 10 if root.size.x > 900 else 6
	close_stall()
	match tab:
		"hero": play.page(v)
		"pals": PalPage.new(self).album(v)
		"wall": PalPage.new(self).wall(v)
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
				var pic := UiKit.pic(Catalog.pic(id), 82)
				pic.modulate = Color.WHITE if got else Color(0.3, 0.25, 0.45, 0.25)
				c.add_child(pic)
				c.tooltip_text = Catalog.item(id).name
				c.mouse_filter = Control.MOUSE_FILTER_PASS
				g.add_child(c)
			var sc := ScrollContainer.new()
			sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			sc.add_child(g)
			v.add_child(sc)
			sc.custom_minimum_size = Vector2(0, minf(g.get_combined_minimum_size().y, root.size.y - (252.0 if root.size.x > 900.0 else 380.0)))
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
			for n: String in files.slice(0, 18):
				var img := Image.load_from_file(PHOTOS + "/" + n)
				if img:
					g.add_child(_polaroid(ImageTexture.create_from_image(img), 176, ""))
			v.add_child(UiKit.scroll(g, _book_room() + 36.0))
		"look":
			var lp := LookPage.new(root.size)
			lp.changed.connect(func() -> void:
				if rig.player:
					rig.player.dress()
				if Net.online():
					Net.send({"k": "look", "l": Guest.pack(Game.look)}))
			v.add_child(lp)


# --- Parktag ---------------------------------------------------------------------------

func _refresh_day() -> void:
	var d := park.director
	_day_text.text = "Tag %d" % d.day_no
	_day_icon.texture = Catalog.icon(park.season.icon() if d.weather in ["sun", "snow"] else d.weather)
	_day_bar.value = 1.0 if d.medal >= 3 else clampf(float(d.goal_progress()) / maxf(1.0, float(d.goal_need())), 0.0, 1.0)
	_day_bar.add_theme_stylebox_override("fill", UiKit.box([UiKit.BLUE, Color("d98a4a"), Color("aab4c8"), UiKit.YELLOW][d.medal], 8, 0, false))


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
	days.open()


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
	if Game.mode == "visit" and not meet.building():
		friends.leave()
		return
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
	saves.menu(bs)
	var fb := _full_btn()
	fb.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	fb.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	fb.offset_right = -14
	fb.offset_left = -78
	fb.offset_top = 12
	fb.offset_bottom = 70
	_menu.add_child(fb)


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
	_toggle(v, "Bommel spricht", "talk", func() -> bool: return Sfx.talk, func(on: bool) -> void:
		Sfx.talk = on
		Sfx.remember()
		if on:
			Game.bommel("Hallo! Ich bin Bommel!")
		else:
			Sfx.hush())
	_toggle(v, "Alle Texte vorlesen", "letter", func() -> bool: return Game.voice, func(on: bool) -> void:
		Game.voice = on
		Look.save()
		if on:
			Game.speak("Ab jetzt lese ich alles vor."))
	_toggle(v, "Ruhiger Blick beim Mitfahren", "ride", func() -> bool: return Look.calm, func(on: bool) -> void:
		Look.calm = on
		Look.save())
	_look_row(v)
	meet.row(v)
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
		toast("Gespeichert!" if Game.save_game() else "Speichern geht hier leider nicht.", "save"), Vector2(410, 60), 22))
	if not Game.free_mode() and _guide == null and rig.mode == CamRig.ORBIT:
		v.add_child(UiKit.button("Einführung zeigen", "point", UiKit.PAPER, func() -> void:
			_settings.queue_free()
			_settings = null
			start_guide(), Vector2(410, 52), 20))
	v.add_child(UiKit.button("Weiterspielen", "play", UiKit.GREEN, func() -> void:
		_settings.queue_free()
		_settings = null, Vector2(410, 74), 28))


func apply_quality() -> void:
	var q := Look.level
	var sun := park.world.sun
	sun.shadow_enabled = q > 0
	park.world.plain = q == 0
	park.world._update_day()
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if q > 1 else DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = [60.0, 70.0, 100.0, 130.0][q]
	park.world.env.glow_enabled = q > 2
	get_viewport().msaa_3d = Viewport.MSAA_2X if q > 1 else Viewport.MSAA_DISABLED
	get_viewport().scaling_3d_scale = Look.scale(Vector2(get_window().size))
	get_viewport().mesh_lod_threshold = [14.0, 9.0, 5.0, 2.5][q]
	park.crowd.simple(q < 2)
	if park.world.meadow:
		park.world.meadow.detail(q)
	if park.world.wilds:
		park.world.wilds.detail(q)
	for m: MeshInstance3D in get_tree().get_nodes_in_group("moving"):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q > 1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	RenderingServer.directional_shadow_atlas_set_size(4096 if q > 2 else 2048, true)


## Grafik: automatisch, schön oder schnell.
func _look_row(v: VBoxContainer) -> void:
	var r := UiKit.row(12)
	r.add_child(UiKit.icon("rainbow", 40))
	var l := UiKit.label("Grafik", 23)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(l)
	var names := {"auto": "Automatisch", "schoen": "Schön", "schnell": "Schnell"}
	r.add_child(UiKit.switch(func() -> Array: return [names.get(Look.mode, "Automatisch"), UiKit.GREEN], func() -> void:
		Look.choose({"auto": "schoen", "schoen": "schnell"}.get(Look.mode, "auto"))
		apply_quality(), Vector2(170, 52), 21, "Automatisch passt sich an dein Gerät an"))
	v.add_child(r)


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
	r.add_child(UiKit.switch(func() -> Array: return ["An", UiKit.GREEN] if get_.call() else ["Aus", UiKit.GREY], func() -> void: set_.call(not get_.call())))
	v.add_child(r)


## Lange Tafeln bleiben ganz auf dem Bildschirm.
func _keep_info() -> void:
	if _info and is_instance_valid(_info):
		var top := 84.0 if root.size.x > 900.0 else 146.0
		var y := clampf(root.size.y - _info.size.y - 126.0, 12.0, top)
		_info.offset_top = y
		_info.offset_bottom = y


func _place_lost() -> void:
	if _lost_card == null or not is_instance_valid(_lost_card):
		return
	_lost_card.visible = _mini == null and _ledger == null and rig.mode in [CamRig.ORBIT, CamRig.WALK] and not _tray.visible and not (_info_g and _info_g.fam and _info_g.fam.lost == _info_g)
	var y := (-98.0 if root.size.x >= 900.0 else -250.0) if rig.mode == CamRig.WALK else -134.0
	_lost_card.offset_bottom = y
	_lost_card.offset_top = y - 62.0


func _process(dt: float) -> void:
	_place_lost()
	days.place()
	trouble.tick()
	meet.tick(get_process_delta_time())
	tale.tick(dt)
	watch.tick(dt)
	if _say_t <= 0.0 and not _queue.is_empty() and not Sfx.talking():
		_next_say()
	if _say_t > 0.0:
		_say_t -= dt
		_say_age += dt
		if not _queue.is_empty() and not Sfx.talking() and _say_age > 2.2 + _bubble_text.text.length() * 0.05:
			_say_t = 0.0
		if _say_t <= 0.0 and Sfx.talking():
			_say_t = 0.4                   # solange er redet, bleibt der Satz auch stehen
		if _say_t <= 0.0:
			_spot_btn.visible = false
			if _queue.is_empty():
				_refresh_mission()
			else:
				_next_say()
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
			_keep_info()
		if _ledger and _pages:
			_pages.refresh()
	if rig.mode == CamRig.ORBIT and _special.get_child_count() > 0 and not _top.visible:
		leave_special()


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and rig.mode == CamRig.ORBIT and _top.visible and not _mini:
		if e.physical_keycode == KEY_B and Game.mode != "visit":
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
			KEY_E, KEY_ENTER, KEY_1:
				if play.busy():
					play.yes()
				else:
					_do_act(0)
			KEY_2: _do_act(1)
			KEY_3: _do_act(2)
			KEY_4: _do_act(3)
			KEY_SPACE: rig.player.hop()
			KEY_G: rig.player.do_emote(9)
			KEY_T: rig.player.do_emote(8, 4.0)
			KEY_F: _photo()
			KEY_Q: park.play.use_toy()
			KEY_V: _swap_view()
			KEY_R: open_book("bag")
	if e.is_action_pressed("ui_cancel") and escape():
		get_viewport().set_input_as_handled()


## Esc: schließt, was gerade offen ist, sonst geht das Menü auf. Falsch heißt: Das Bauwerkzeug kümmert sich selbst.
func escape() -> bool:
	if _menu and is_instance_valid(_menu) or rig.mode == CamRig.SCENE:
		return false
	if _settings:
		_settings.queue_free()
		_settings = null
	elif _confirm and is_instance_valid(_confirm):
		_confirm.queue_free()
		_confirm = null
	elif saves._page and is_instance_valid(saves._page):
		saves.close()
	elif _mini:
		_mini.queue_free()
	elif _book:
		_book.queue_free()
		_book = null
	elif _stall:
		close_stall()
	elif play.busy():
		play.close_offer()
	elif play._tray and is_instance_valid(play._tray):
		play.toggle_tray()
	elif _ledger:
		close_park_book()
	elif _day_panel:
		_close_day()
	elif tools.tool != BuildTools.NONE:
		return false
	elif _tray.visible:
		close_tray()
	elif _info:
		show_building(null)
	elif rig.mode == CamRig.ORBIT:
		if not _top.visible:
			return false
		open_more()
	else:
		open_pause()
	return true


## Menü für unterwegs, als Besucher und beim Mitfahren.
func open_pause() -> void:
	var v := saves.page("Menü", 420)
	var go := func(cb: Callable) -> void:
		saves.close()
		cb.call()
	v.add_child(UiKit.button("Weiterspielen", "play", UiKit.GREEN, saves.close, Vector2(420, 70), 25))
	if rig.player:
		v.add_child(UiKit.button("Mein Heft", "backpack", UiKit.YELLOW, go.bind(open_book.bind("hero")), Vector2(420, 60), 22))
	v.add_child(UiKit.button("Einstellungen", "wrench", UiKit.PAPER, go.bind(open_settings), Vector2(420, 60), 22))
	v.add_child(UiKit.button("Zurück" if Game.mode == "visit" else "Zurück zum Parkchef", "exit", UiKit.PINK, go.bind(leave_special), Vector2(420, 60), 22))
	if Game.mode != "visit":
		v.add_child(UiKit.button("Speichern und Hauptmenü", "home", UiKit.GREY, go.bind(func() -> void:
			leave_special()
			Game.save_game()
			wants_menu.emit()), Vector2(420, 56), 20))
