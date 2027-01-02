class_name BuildUi
extends RefCounted
## „Bauen“: die große Bude links. Rubriken untereinander, alle Karten auf einen Blick, Suchen und Filtern.

## Das unsichtbare Zeichen hinter „Bahnen“ trennt dieses Wort vom allgemeinen „Bahnen“: Englisch heißt das eine „Tracks“, das andere „Rides“.
const RAIL := [["ride", "Fahrten", "ferris"], ["track", "Bahnen\u200b", "ride"], ["shop", "Buden", "shop"], ["game", "Spiele", "target"], ["hotel", "Hotels", "bed"], ["deco", "Deko", "deco"], ["path", "Wege", "path"], ["out", "Land", "island"]]
const FILTER := [["all", "Alles"], ["can", "Kann ich zahlen"], ["new", "Neu"], ["last", "Zuletzt"]]
const SIZE := Vector2(560, 0)

var hud: Hud
var park: Park
var tab := "ride"
var filter := "all"
var query := ""
var cards := {}                    ## Bauteil -> Karte
var heads := {}                    ## Untergruppe -> Überschrift
var search: LineEdit
var _todo: Array = []              ## noch zu zeichnende Karten: [Raster, Bauteil]
var _rail: VBoxContainer
var _bar: HFlowContainer
var _list: VBoxContainer
var _was := {}                     ## Rubrik -> wie weit gerollt
var _goto := ""
var _ask: Button


func _init(h: Hud) -> void:
	hud = h


func wide() -> bool:
	return hud.root.size.x > 900.0


## Das Fenster einmal anlegen. Die alten Namen im Hud (Leiste, Reiter) zeigen hier hinein, damit Einführungen ihr Ziel finden.
func setup() -> void:
	park = hud.park
	var b := Booth.new("Bauen", 12, hud.close_tray)
	hud._tray = b
	hud._tray_close = b.x
	b.visible = false
	hud._bottom.add_child(b)
	var r := UiKit.row(10)
	b.add_child(r)
	_rail = UiKit.col(4)
	_rail.custom_minimum_size.x = 124
	r.add_child(_rail)
	var v := UiKit.col(8)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(v)
	v.add_child(_search_row())
	_bar = HFlowContainer.new()
	_bar.add_theme_constant_override("h_separation", 5)
	_bar.add_theme_constant_override("v_separation", 5)
	v.add_child(_bar)
	hud._chips = _bar
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sc)
	style_scroll(sc)
	sc.scroll_started.connect(func() -> void: sc.set_meta("dragging", true))
	sc.scroll_ended.connect(func() -> void: (func() -> void: sc.set_meta("dragging", false)).call_deferred())
	hud._tray_scroll = sc
	_list = UiKit.col(6)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_right", 15)
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.mouse_filter = Control.MOUSE_FILTER_PASS
	m.add_child(_list)
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	sc.add_child(m)
	hud._tray_box = _list


## Schieber in Holz und Gold.
static func style_scroll(sc: ScrollContainer) -> void:
	var bar := sc.get_v_scroll_bar()
	bar.custom_minimum_size.x = 10
	bar.add_theme_stylebox_override("scroll", UiKit.box(Color("ecd9b0"), 5, 0, false))
	for k: String in ["grabber", "grabber_highlight", "grabber_pressed"]:
		bar.add_theme_stylebox_override(k, UiKit.box(Color("a8714a") if k == "grabber" else Color("8a5230"), 5, 0, false))


static func field(hint: String, h := 46.0, glass := true) -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = hint
	e.custom_minimum_size.y = h
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	e.add_theme_font_override("font", UiKit.semi)
	e.add_theme_font_size_override("font_size", 19)
	e.add_theme_color_override("font_color", UiKit.INK)
	e.add_theme_color_override("font_placeholder_color", UiKit.SOFT)
	e.add_theme_color_override("caret_color", UiKit.BAD)
	e.context_menu_enabled = false
	for k: String in ["normal", "focus"]:
		var s := UiKit.box(UiKit.CARD, 12, 8, false)
		s.content_margin_left = 44 if glass else 16
		s.set_border_width_all(2)
		s.border_color = Color("dcb98a") if k == "normal" else UiKit.BAD
		e.add_theme_stylebox_override(k, s)
	if not glass:
		return e
	var i := UiKit.icon("search", 24)
	i.position = Vector2(12, (h - 24.0) * 0.5)
	i.size = Vector2(24, 24)
	e.add_child(i)
	return e


func _search_row() -> Control:
	search = field("Was suchst du?")
	search.text_changed.connect(func(t: String) -> void:
		query = t.strip_edges().to_lower()
		fill())
	if Game.touch:                 # auf Handys kommt die Tastatur vom Gerät
		search.editable = false
		search.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed:
				Web.ask(hud, "Was suchst du?", search.text, func(t: String) -> void:
					search.text = t
					query = t.strip_edges().to_lower()
					fill()))
	return search


## Größe und Platz: links zwischen Zahlen und Knöpfen, auf schmalen Bildschirmen die untere Hälfte.
func place() -> void:
	var t: Control = hud._tray
	var s := hud.root.size
	if wide():
		t.position = Vector2(14, 82)
		t.size = Vector2(SIZE.x, s.y - 82.0 - 116.0)
	else:
		t.position = Vector2(8, s.y * 0.40)
		t.size = Vector2(s.x - 16.0, s.y * 0.60 - 128.0)


func tab_of(id: String) -> String:
	if Outside.T.has(id) or id == "land":
		return "out"
	var d := Catalog.item(id)
	return "track" if d.cat == "ride" and d.get("group", "") == "track" else str(d.cat)


func open(c: String, group := "") -> void:
	if c in ["staff", "crew", "lab"]:
		hud.team.open("hire")
		return
	if c == "trash":
		hud._on_cat("trash")
		return
	var fresh: bool = not hud._tray.visible
	if fresh and hud.tools.tool != BuildTools.NONE:
		hud.tools.set_tool(BuildTools.NONE)
	if query != "":
		query = ""
		search.text = ""
	_keep()
	tab = c
	_goto = group
	hud._cat = c
	hud._last_cat = c
	hud._tray.visible = true
	place()
	_draw_rail()
	fill()
	if fresh:
		Sfx.ui("page")


func close() -> void:
	_keep()
	_todo.clear()
	hud._tray.visible = false
	hud._cat = ""
	if search:
		search.release_focus()


func _keep() -> void:
	if hud._tray.visible and query == "":
		_was[tab] = hud._tray_scroll.scroll_vertical


func _draw_rail() -> void:
	for k in _rail.get_children():
		_rail.remove_child(k)
		k.queue_free()
	hud._tabs.clear()
	for e: Array in RAIL:
		if not hud.cat_open(e[0]) and e[0] != tab or e[0] == "out" and hud.meet.building():
			continue
		_rail.add_child(_rail_btn(e[0], e[1], e[2], e[0] == tab and query == ""))
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rail.add_child(gap)
	if not hud.meet.building():
		_rail.add_child(UiKit.button("Versetzen", "hand", UiKit.PAPER, hud._on_cat.bind("move"), Vector2(124, 44), 16))
	var t := UiKit.button("Abreißen", "trash", UiKit.PAPER, hud._on_cat.bind("trash"), Vector2(124, 44), 16)
	_rail.add_child(t)


func _rail_btn(k: String, text: String, icon: String, on: bool) -> Button:
	var b := UiKit.button(text, icon, UiKit.PINK if on else UiKit.PAPER, open.bind(k), Vector2(124, 44), 16)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_constant_override("icon_max_width", 25)
	b.add_theme_constant_override("h_separation", 7)
	b.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b.size_flags_stretch_ratio = 3.0
	if not on:                     # nur Schrift und Zeichen, die gewählte Rubrik ist das Schild
		for s: String in ["normal", "disabled"]:
			var f := UiKit.box(Color(1, 1, 1, 0.0), 12, 8, false)
			f.content_margin_bottom = 12
			b.add_theme_stylebox_override(s, f)
	hud._tabs[k] = b
	return b


# --- Inhalt --------------------------------------------------------------------------------

func fill() -> void:
	for k in _list.get_children():
		_list.remove_child(k)
		k.queue_free()
	for k in _bar.get_children():
		_bar.remove_child(k)
		k.queue_free()
	cards.clear()
	heads.clear()
	_todo.clear()
	for f: Array in FILTER:
		var on: bool = f[0] == filter
		var b := UiKit.button(f[1], "", Enamel.PLUM if on else Color("f3dcb2"), func() -> void:
			filter = f[0]
			fill(), Vector2(0, 34), 15)
		_slim(b)
		_bar.add_child(b)
	if query != "":
		_draw_rail()
		_found()
	else:
		_sections()
	_run(9)
	hud._tray_scroll.scroll_vertical = 0
	var back := int(_was.get(tab, 0)) if query == "" and _goto == "" and filter == "all" else 0
	if back > 0 or _goto != "":
		_run(999)
		_scroll_to.call_deferred(back)


static func _slim(b: Button) -> void:
	for s: String in ["normal", "hover", "pressed"]:
		var e: Enamel = b.get_theme_stylebox(s)
		e.radius = 17
		e.lip = 2.0
		e.content_margin_left = 12
		e.content_margin_right = 12
		e.content_margin_top = 4
		e.content_margin_bottom = 6


func _scroll_to(y: int) -> void:
	await hud.get_tree().process_frame
	if _goto != "" and heads.has(_goto) and is_instance_valid(heads[_goto]):
		y = int((heads[_goto] as Control).position.y)
	_goto = ""
	hud._tray_scroll.scroll_vertical = y


## Alle Untergruppen der Rubrik nacheinander, mit Überschrift. Was noch gesperrt ist, steht ganz unten.
func _sections() -> void:
	var groups := {}
	var ids: Array = []
	match tab:
		"path":
			_head("Gehwege")
			var g := _grid()
			g.add_child(_tool_card("Weg bauen", "path", func() -> void: hud._on_cat("path")))
			g.add_child(_tool_card("Weg löschen", "broom", func() -> void:
				hud._on_cat("path")
				hud.tools.erase = true
				hud._on_tool()))
			groups = {"way": "Am Weg"}
			ids = Catalog.ids("deco").filter(func(k: String) -> bool: return Catalog.item(k).get("group", "") == "way")
		"out":
			_head("Deine Insel")
			_todo.push_back([_grid(), "land"])
			for g: String in Outside.GROUPS:
				_head(Outside.GROUPS[g], g)
				var gr := _grid()
				for k: String in Outside.T:
					if Outside.T[k].has("deco") == (g == "deco") and _passes(k):
						_todo.push_back([gr, k])
			return
		"ride", "track":
			groups = Catalog.RIDE_GROUPS
			ids = Catalog.ids("ride").filter(func(k: String) -> bool: return tab_of(k) == tab)
		"shop":
			groups = Catalog.GROUPS
			ids = Catalog.ids("shop")
		"deco":
			groups = Catalog.DECO_GROUPS
			ids = Catalog.ids("deco")
		_:
			ids = Catalog.ids(tab)
	ids = ids.filter(func(k: String) -> bool: return Isles.forbids(k) == "" and k != "land")
	var worth := func(k: String) -> int: return int(Catalog.item(k).get("stars", 0))
	ids.sort_custom(func(x: String, y: String) -> bool: return worth.call(x) < worth.call(y))
	var mine := ids.filter(func(k: String) -> bool: return Game.is_unlocked(k) and _passes(k))
	var own := mine.filter(func(k: String) -> bool: return Catalog.item(k).get("isle", "") == Game.isle and Game.isle != "home")
	var shut := ids.filter(func(k: String) -> bool: return not Game.is_unlocked(k) and not Catalog.item(k).has("tour")) if filter == "all" else []
	if not own.is_empty():
		_head("Nur hier im Land", "own")
		var g := _grid()
		for id: String in own:
			_todo.push_back([g, id])
	if groups.is_empty():
		groups = {"": ""}
	for k: String in groups:
		var part := mine.filter(func(id: String) -> bool: return not id in own and (k == "" or Catalog.item(id).get("group", "park") == k))
		if part.is_empty():
			continue
		if k != "" and groups.size() > 1:
			_head(groups[k], k, Themes.T[k].icon if Themes.T.has(k) else "")
		var g := _grid()
		for id: String in part:
			_todo.push_back([g, id])
	if mine.is_empty() and shut.is_empty() and tab != "path":
		_none({"can": "Dafür reicht das Geld gerade nicht. Spar noch ein bisschen!", "new": "Hier hast du schon alles einmal gebaut. Toll!", "last": "Hier hast du zuletzt nichts gebaut."}.get(filter, "Hier gibt es noch nichts."))
	if not shut.is_empty():
		_head("Kommt noch")
		var g := _grid()
		for id: String in shut.slice(0, 6):
			_todo.push_back([g, id])
		if shut.size() > 6:
			_none(Loc.f("und %d weitere, wenn du mehr Sterne hast", (shut.size() - 6)))


func _passes(k: String) -> bool:
	match filter:
		"can": return Game.can_pay(hud._cost(k) if not Outside.T.has(k) or Outside.PAINT.has(k) and Catalog.ITEMS.has(k) else int(Outside.T[k].cost[0]))
		"new": return hud.built(k) == 0
		"last": return k in recent()
	return true


static func recent() -> Array:
	return Game.stats.get("recent", [])


static func remember(id: String) -> void:
	var l: Array = recent().duplicate()
	l.erase(id)
	l.push_front(id)
	Game.stats["recent"] = l.slice(0, 16)


## Suche über alle Rubriken.
func _found() -> void:
	var hit := []
	for c: String in ["ride", "shop", "game", "hotel", "deco"]:
		for id: String in Catalog.ids(c):
			if Isles.forbids(id) == "" and id != "land" and _score(id) > 0 and _passes(id):
				hit.push_back(id)
	hit.sort_custom(func(a: String, b: String) -> bool: return _score(a) + int(Game.is_unlocked(a)) * 5 > _score(b) + int(Game.is_unlocked(b)) * 5)
	if hit.is_empty():
		_none(Loc.f("„%s“ finde ich hier nicht. Unten bei „Finden“ suche ich im ganzen Spiel.", search.text))
		return
	_head("Gefunden")
	var g := _grid()
	for id: String in hit.slice(0, 30):
		_todo.push_back([g, id])


func _score(id: String) -> int:
	return FindUi.score(query, id)


func _head(text: String, key := "", icon := "") -> void:
	var r := UiKit.row(8)
	r.custom_minimum_size.y = 28
	if icon != "":
		r.add_child(UiKit.icon(icon, 26))
	r.add_child(UiKit.label(text, 19, UiKit.BAD, UiKit.bold))
	var l := ColorRect.new()
	l.color = Color("e6cb97")
	l.custom_minimum_size.y = 2
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_child(l)
	_list.add_child(r)
	if key != "":
		heads[key] = r


func _grid() -> GridContainer:
	var g := GridContainer.new()
	g.columns = 3 if wide() else maxi(3, int((hud.root.size.x - 200.0) / 128.0))
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 7)
	g.add_theme_constant_override("v_separation", 7)
	g.mouse_filter = Control.MOUSE_FILTER_PASS
	_list.add_child(g)
	return g


func _none(text: String) -> void:
	var l := UiKit.label(text, 17, UiKit.SOFT)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(280, 40)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_list.add_child(l)


## Karten entstehen in kleinen Häppchen, damit das Fenster sofort da ist.
func _run(n: int) -> void:
	while n > 0 and not _todo.is_empty():
		var e: Array = _todo.pop_front()
		n -= 1
		if not is_instance_valid(e[0]):
			continue
		var b: Button = hud.town.card(e[1]) if Outside.T.has(e[1]) else card(e[1])
		b.custom_minimum_size = Vector2(0, 148)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		(e[0] as Control).add_child(b)
		cards[e[1]] = b


func tick() -> void:
	if hud._tray.visible and not _todo.is_empty():
		_run(6)


## Karte eines Bauteils, für die Einführung auch herbeigerollt.
func card_of(id: String) -> Control:
	if not cards.has(id):
		_run(999)
	var c: Control = cards.get(id)
	if c and is_instance_valid(c):
		var sc: ScrollContainer = hud._tray_scroll
		if not sc.get_global_rect().has_point(c.get_global_rect().get_center()):
			sc.ensure_control_visible(c)
		return c
	return null


func _tool_card(text: String, icon: String, cb: Callable) -> Button:
	var b := _blank(UiKit.PAPER)
	var v := _inside(b)
	var i := UiKit.icon(icon, 64)
	i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	i.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(i)
	v.add_child(_name(text))
	b.custom_minimum_size = Vector2(0, 120)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(func() -> void:
		Sfx.ui("click")
		cb.call())
	return b


static func _blank(c: Color) -> Button:
	var b := Button.new()
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	UiKit.style_button(b, c, 12, 4)
	return b


static func _inside(b: Button) -> VBoxContainer:
	var v := UiKit.col(0)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 3
	v.offset_right = -3
	v.offset_top = 3
	v.offset_bottom = -9
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	b.add_child(v)
	return v


static func _name(text: String) -> Label:
	var n := UiKit.label(text, 15 if text.length() < 14 else 13, UiKit.INK, UiKit.heavy)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.clip_text = true
	n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	UiKit.fit(n)
	return n


func card(id: String) -> Button:
	var d := Catalog.item(id)
	var free := Game.is_unlocked(id)
	var cost := hud._cost(id)
	var b := _blank(UiKit.PAPER if free else Color("efe0c0"))
	b.set_meta("id", id)
	b.tooltip_text = Loc.f("%s\n%s", [d.name, d.get("text", "")])
	var v := _inside(b)
	var p := UiKit.pic(Catalog.pic(id), 92)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(p)
	v.add_child(_name(d.name))
	var r := UiKit.row(4)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	if free and id == "land" and Park.land >= Park.LANDS:
		r.add_child(UiKit.icon("ok", 20))
		r.add_child(UiKit.label("Fertig", 17, UiKit.INK, UiKit.bold))
	elif free:
		r.add_child(UiKit.icon("coin", 18))
		var pr := UiKit.label(UiKit.num(cost), 19, Color("6b2420") if Game.can_pay(cost) else UiKit.BAD, UiKit.bold)
		r.add_child(pr)
		b.set_meta("price", pr)
		b.set_meta("cost", cost)
	else:
		p.modulate = Color(0.30, 0.18, 0.22, 0.42)
		r.add_child(UiKit.icon("lock", 19))
		if d.has("isle"):
			r.add_child(UiKit.icon(Isles.T[d.isle].icon, 24))
		elif d.has("tour"):
			r.add_child(UiKit.label("Weltreise", 14, UiKit.SOFT))
		elif d.has("tale"):
			r.add_child(UiKit.label("Geschichte", 14, UiKit.SOFT))
		else:
			r.add_child(UiKit.label(Loc.f("ab %d", d.stars), 16, UiKit.SOFT, UiKit.bold))
			r.add_child(UiKit.icon("star", 19))
	v.add_child(r)
	if free and not Game.can_pay(cost):
		p.modulate = Color(1, 1, 1, 0.55)
	if park.director.trend == id and free:
		b.add_child(_tag("Trend!", UiKit.BLUE))
	elif free and Game.mode == "story" and hud.built(id) == 0 and int(d.get("stars", 0)) > 0 and int(d.stars) >= Game.stars - 1:
		b.add_child(_tag("Neu", UiKit.PINK))
	hud.tick(b, id)
	b.pressed.connect(func() -> void:
		if hud._tray_scroll.get_meta("dragging", false):
			return
		Sfx.ui("click")
		hud._pick_card(id))
	return b


static func _tag(text: String, c: Color) -> Control:
	var t := UiKit.panel(c, 8, 3)
	var s: Enamel = t.get_theme_stylebox("panel")
	s.content_margin_left = 9
	s.content_margin_right = 9
	s.lip = 2.0
	t.position = Vector2(-3, -3)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.add_child(UiKit.label(text, 14, UiKit.CREAM, UiKit.bold))
	return t


func refresh() -> void:
	for id: String in cards:
		var b: Button = cards[id]
		if not is_instance_valid(b):
			continue
		hud.tick(b, id)
		if b.has_meta("price"):
			(b.get_meta("price") as Label).add_theme_color_override("font_color", Color("6b2420") if Game.can_pay(b.get_meta("cost")) else UiKit.BAD)
