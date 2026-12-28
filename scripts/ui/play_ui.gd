class_name PlayUi
extends RefCounted
## Alles, was man vom Abenteuer sieht: Heldenabzeichen, Auftragszeile, Karten, Spielzeugleiste, Tanzknöpfe und Heldenpass.

var hud: Hud
var play: Play
var _badge: PanelContainer
var _lv: Label
var _bar: ProgressBar
var _task: PanelContainer
var _task_l: Label
var _task_i: TextureRect
var _clock: ProgressBar
var _row: HBoxContainer
var _toy: Button
var _tray: PanelContainer
var _offer: PanelContainer
var _dance: PanelContainer
var _dance_q: Variant
var _dance_b: Array[Button] = []
var _count: PanelContainer
var _count_l: Label
var _plus := 0
var _plus_l: Label
var _plus_t := 0.0
var _task_key := ""
var _feel: TextureRect             ## flau oder verarztet
var _edge: Edge


func _init(h: Hud) -> void:
	hud = h


func attach(pl: Play) -> void:
	play = pl
	pl.ui = self


## Links unter den Bedürfnissen: Taschengeld kommt vom Hud, daneben Stufe und Funken, darunter der Auftrag.
func build(root: Control, line: HBoxContainer) -> void:
	_offer = null
	_tray = null
	_dance = null
	_count = null
	_task_key = ""
	_badge = UiKit.panel(UiKit.PAPER, 26, 8)
	_badge.mouse_filter = Control.MOUSE_FILTER_STOP
	_badge.tooltip_text = "Dein Heldenpass"
	_badge.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			hud.open_book("hero"))
	line.add_child(_badge)
	var r := UiKit.row(6)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.add_child(r)
	r.add_child(UiKit.icon("spark", 32))
	_lv = UiKit.label("1", 24, UiKit.INK, UiKit.bold)
	r.add_child(_lv)
	_bar = UiKit.bar(0.0, UiKit.YELLOW, 84, 15)
	r.add_child(_bar)
	_plus_l = UiKit.label("", 20, Color("d98a00"), UiKit.bold)
	_plus_l.custom_minimum_size.x = 44   # sonst wackelt das Schild bei jedem Funken
	r.add_child(_plus_l)
	_feel = UiKit.icon("sick", 32)
	line.add_child(_feel)
	_task = UiKit.panel(UiKit.PAPER, 26, 9)
	var y := 126.0 if hud.root.size.x > 1000.0 else 160.0
	hud._safe(_task, Control.PRESET_TOP_LEFT, 14, y, 14, y)
	root.add_child(_task)
	var v := UiKit.col(4)
	_task.add_child(v)
	var tr := UiKit.row(8)
	v.add_child(tr)
	_task_i = UiKit.icon("star", 36)
	tr.add_child(_task_i)
	_task_l = UiKit.label("", 19, UiKit.INK, UiKit.bold)
	_task_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_task_l.custom_minimum_size.x = 250 if hud.root.size.x > 1000.0 else 220
	tr.add_child(_task_l)
	tr.add_child(UiKit.button("", "cancel", UiKit.PAPER, play.give_up, Vector2(40, 40), 14, "Auftrag beenden"))
	_clock = UiKit.bar(1.0, UiKit.ORANGE, 250, 11)
	v.add_child(_clock)
	_task.visible = false


## Unten in der Mitte: Hüpfen, Spielzeug, Foto, mehr
func row(r: HBoxContainer) -> void:
	_row = r
	r.add_child(UiKit.button("", "jump", UiKit.PAPER, func() -> void: hud.rig.player.hop(), Vector2(68, 68), 20, "Hüpfen (Leertaste)"))
	_toy = UiKit.button("", "bubbles", UiKit.YELLOW, func() -> void: play.use_toy(), Vector2(82, 82), 20, "Spielzeug benutzen (Q)")
	r.add_child(_toy)
	r.add_child(UiKit.button("", "photo", UiKit.PAPER, hud._photo, Vector2(68, 68), 20, "Foto machen (F)"))
	r.add_child(UiKit.button("", "gift", UiKit.PAPER, toggle_tray, Vector2(68, 68), 20, "Spielzeug und Gesten"))
	for c: Control in r.get_children():
		c.size_flags_vertical = Control.SIZE_SHRINK_END
	_show_toy()


func _show_toy() -> void:
	if _toy == null or not is_instance_valid(_toy):
		return
	for e: Array in Hero.LEVELS:
		if e[2] == Hero.data().toy:
			_toy.icon = Catalog.icon(e[4])


func toggle_tray() -> void:
	if _tray and is_instance_valid(_tray):
		_tray.queue_free()
		_tray = null
		return
	_tray = UiKit.panel(UiKit.PAPER, 30, 12)
	_tray.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_tray.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_tray.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_tray.offset_top = -112
	_tray.offset_bottom = -112
	hud._special.add_child(_tray)
	var v := UiKit.col(10)
	_tray.add_child(v)
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	for e: Array in Hero.toys():
		var b := UiKit.button("", e[4], UiKit.YELLOW if Hero.data().toy == e[2] else Color("fff1c4"), func() -> void:
			toggle_tray()
			play.use_toy(e[2])
			_show_toy(), Vector2(74, 74), 18, e[3])
		g.add_child(b)
	var l := Hero.level()
	if l < Hero.LEVELS.size():
		var n: Array = Hero.LEVELS[l]
		for k in range(l, Hero.LEVELS.size()):
			if not Hero.LEVELS[k][2] in Hero.PASSIVE:
				n = Hero.LEVELS[k]
				break
		if not Hero.has(n[2]):
			var lock := UiKit.button("", n[4], UiKit.GREY, func() -> void: pop("%s: ab Stufe %d" % [n[3], Hero.LEVELS.find(n) + 1], "lock"), Vector2(74, 74), 18, "%s, ab Stufe %d" % [n[3], Hero.LEVELS.find(n) + 1])
			lock.modulate = Color(1, 1, 1, 0.55)
			g.add_child(lock)
	var r := UiKit.row(8)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	for e: Array in [["hand", "Winken (G)", func() -> void: hud.rig.player.do_emote(9)], ["dance", "Tanzen (T)", func() -> void: hud.rig.player.do_emote(8, 4.0)], ["swap", "Blickwinkel (V)", hud._swap_view]]:
		r.add_child(UiKit.button("", e[0], UiKit.PAPER, func() -> void:
			toggle_tray()
			(e[2] as Callable).call(), Vector2(68, 60), 18, e[1]))
	UiKit.bounce(_tray)


## Fünfmal in der Sekunde
func refresh() -> void:
	if _badge == null or not is_instance_valid(_badge):
		return
	_lv.text = str(Hero.level())
	_bar.value = Hero.part()
	_plus_t -= 0.2
	if _plus_t <= 0.0:
		_plus = 0
		_plus_l.text = ""
	var riding := play.p != null and play.p.state == Guest.RIDE
	_row.visible = not riding and _offer == null and _dance == null
	(hud._guest_ui.acts as Control).visible = _offer == null
	if riding and _tray:
		toggle_tray()
	var q := play.quest
	var text := q.line() if q else ""
	var next: Actor = play.waiting[0] if q == null and not play.waiting.is_empty() else null
	if next:
		text = "Geh zu %s: %s" % [next.get_meta("name"), Quest.LIST[next.get_meta("quest")].title]
	_feel.visible = play.p != null and (play.p.sick or play.p.patch > 0.0)
	if _feel.visible:
		_feel.texture = Catalog.icon("sick" if play.p.sick else "bandage")
		_feel.modulate.a = 1.0 if play.p.sick or play.p.patch > 10.0 or int(Game.gtime * 3.0) % 2 == 0 else 0.3
	_task.visible = text != "" and not riding
	if next and _task.visible:
		_task_l.text = text
		_clock.visible = false
		if _task_key != "next":
			_task_key = "next"
			_task_i.texture = Catalog.icon("talk")
			UiKit.bounce(_task)
	if q and _task.visible:
		_task_l.text = text
		if _task_key != q.id:
			_task_key = q.id
			_task_i.texture = Catalog.icon(Quest.LIST[q.id].icon)
			UiKit.bounce(_task)
		_clock.visible = q.time >= 0.0
		if q.time >= 0.0:
			_clock.value = q.time / q.full
	elif q == null and next == null:
		_task_key = ""
	if _offer and is_instance_valid(_offer):
		var a: Variant = _offer.get_meta("who")
		if not is_instance_valid(a) or play.p == null or (a as Actor).position.distance_to(play.p.pos) > 4.5:
			close_offer()
	if _dance and is_instance_valid(_dance) and _dance_q:
		for i in _dance_b.size():
			UiKit.style_button(_dance_b[i], [UiKit.PINK, UiKit.YELLOW, UiKit.BLUE, UiKit.GREEN][i] if _dance_q.hint == i or not _dance_q.showing else UiKit.GREY, 24, 8)
			_dance_b[i].scale = Vector2.ONE * (1.12 if _dance_q.hint == i else 1.0)


func plus(n: int, _big: bool) -> void:
	_plus += n
	_plus_t = 1.6
	if _plus_l and is_instance_valid(_plus_l):
		_plus_l.text = "+%d" % _plus


func pop(text: String, icon: String) -> void:
	Game.toast.emit(text, icon)


# --- Auftrag annehmen --------------------------------------------------------------------------------------

func offer(a: Actor) -> void:
	close_offer()
	if _tray:
		toggle_tray()
	hud.close_stall()
	var k: String = a.get_meta("quest")
	var d: Dictionary = Quest.LIST[k]
	_offer = UiKit.panel(UiKit.PAPER, 32, 18)
	_offer.set_meta("who", a)
	_offer.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_offer.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_offer.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_offer.offset_top = -20
	_offer.offset_bottom = -20
	hud._special.add_child(_offer)
	var v := UiKit.col(8)
	_offer.add_child(v)
	var r := UiKit.row(12)
	v.add_child(r)
	r.add_child(UiKit.icon(d.icon, 62))
	var t := UiKit.col(0)
	r.add_child(t)
	t.add_child(UiKit.label(a.get_meta("name"), 18, UiKit.SOFT, UiKit.bold))
	t.add_child(UiKit.label(d.title, 27, UiKit.INK, UiKit.bold))
	var s := UiKit.row(0)
	for i in 3:
		var ic := UiKit.icon("star", 26)
		ic.modulate = Color.WHITE if i < int(Hero.data().best.get(k, 0)) else Color(0.4, 0.35, 0.5, 0.2)
		s.add_child(ic)
	t.add_child(s)
	var l := UiKit.label(d.ask, 20)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = minf(470.0, hud.root.size.x - 90.0)
	v.add_child(l)
	var b := UiKit.row(12)
	b.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(b)
	b.add_child(UiKit.button("Später", "", UiKit.PAPER, close_offer, Vector2(110, 60), 21))
	if play.quest:                         # man hilft gerade schon jemandem
		var busy_ := UiKit.label("Gerade läuft noch: %s" % Quest.LIST[play.quest.id].title, 18, UiKit.SOFT)
		v.add_child(busy_)
		v.move_child(busy_, v.get_child_count() - 2)
		b.add_child(UiKit.button("Jetzt wechseln", "play", UiKit.YELLOW, func() -> void:
			close_offer()
			play.begin(a), Vector2(210, 60), 20))
		if not a in play.waiting:
			b.add_child(UiKit.button("Danach!", "check", UiKit.GREEN, yes, Vector2(160, 66), 23))
	else:
		b.add_child(UiKit.button("Klar, los!", "play", UiKit.GREEN, yes, Vector2(220, 66), 24))
	UiKit.bounce(_offer)
	a.talking = true
	Game.speak(d.ask)


func close_offer() -> void:
	if _offer and is_instance_valid(_offer):
		var a: Variant = _offer.get_meta("who")
		if is_instance_valid(a):
			(a as Actor).talking = false
		_offer.queue_free()
	_offer = null


func busy() -> bool:
	return _offer != null


## Menü, Heft oder ein Gespräch offen: Dann läuft keine Auftragsuhr.
func paused() -> bool:
	return busy() or hud._book != null or hud._settings != null or hud.saves._page != null and is_instance_valid(hud.saves._page)


func yes() -> void:
	if _offer:
		var a: Actor = _offer.get_meta("who")
		close_offer()
		if play.quest == null:
			play.begin(a)
		elif play.remember(a):
			Sfx.ui("star")
			pop("%s wartet auf dich, bis du fertig bist." % a.get_meta("name"), "check")
		else:
			pop("Drei warten schon auf dich. Mach erst einen davon fertig!", "clock")


# --- Tanzen --------------------------------------------------------------------------------------------------

func dance(q: Variant) -> void:
	_dance_q = q
	if _dance and is_instance_valid(_dance):
		_dance.queue_free()
	_dance = null
	_dance_b.clear()
	if q == null or not is_instance_valid(hud._special):
		return
	_dance = UiKit.panel(UiKit.PAPER, 34, 14)
	_dance.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_dance.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_dance.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_dance.offset_top = -18
	_dance.offset_bottom = -18
	hud._special.add_child(_dance)
	var r := UiKit.row(12)
	_dance.add_child(r)
	for i in 4:
		var m: Array = Quest.Dance.MOVES[i]
		var b := UiKit.button("", m[1], UiKit.GREY, q.press.bind(i), Vector2(minf(104.0, (hud.root.size.x - 90.0) / 4.0), 96), 18, m[2])
		b.pivot_offset = Vector2(52, 48)
		r.add_child(b)
		_dance_b.push_back(b)


# --- Karten ----------------------------------------------------------------------------------------------------

func card(title: String, text: String, icon: String, stars: int, pic: Texture2D = null) -> void:
	var p := UiKit.panel(UiKit.PAPER, 34, 18)
	p.set_anchors_preset(Control.PRESET_CENTER_TOP)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.offset_top = 96
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.root.add_child(p)
	var v := UiKit.col(6)
	p.add_child(v)
	if pic:
		var im := hud._polaroid(pic, 260, title)
		im.rotation = -0.04
		im.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(im)
	else:
		var r := UiKit.row(10)
		r.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(r)
		r.add_child(UiKit.icon(icon, 52))
		r.add_child(UiKit.label(title, 28, UiKit.INK, UiKit.bold))
	if stars > 0:
		var s := UiKit.row(4)
		s.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(s)
		for i in 3:
			var ic := UiKit.icon("star", 54)
			ic.modulate = Color.WHITE if i < stars else Color(0.4, 0.35, 0.5, 0.18)
			ic.pivot_offset = Vector2(27, 27)
			s.add_child(ic)
			if i < stars:
				ic.scale = Vector2.ZERO
				var t := ic.create_tween()
				t.tween_interval(0.25 + i * 0.28)
				t.tween_callback(Sfx.tone.bind(4 + i * 3, 0.7))
				t.tween_property(ic, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if text != "":
		var l := UiKit.label(text, 20)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = minf(400.0, hud.root.size.x - 80.0)
		v.add_child(l)
	UiKit.bounce(p)
	var tw := p.create_tween()
	tw.tween_interval(3.6 if pic == null else 5.0)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)


func level_up(l: int) -> void:
	var e: Array = Hero.LEVELS[l - 1]
	if not e[2] in Hero.PASSIVE:
		Hero.data().toy = e[2]
	_show_toy()
	Sfx.ui("fanfare")
	# erst die Karte vom Auftrag zeigen, dann den Aufstieg
	var tw := hud.create_tween()
	tw.tween_interval(3.9 if play.quest == null else 0.6)
	tw.tween_callback(func() -> void:
		card("Stufe %d: %s" % [l, e[1]], "Neu für dich: %s! %s" % [e[3], e[5]], e[4], 0)
		if play.p:
			Fx.fireworks(play.park, 3, play.p.pos))
	Game.save_game()


func stars(n: int, of: int) -> void:
	if _count == null or not is_instance_valid(_count):
		_count = UiKit.panel(UiKit.PAPER, 28, 10)
		_count.set_anchors_preset(Control.PRESET_CENTER_TOP)
		_count.grow_horizontal = Control.GROW_DIRECTION_BOTH
		_count.offset_top = 14
		_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud._special.add_child(_count)
		var r := UiKit.row(8)
		_count.add_child(r)
		r.add_child(UiKit.icon("star", 44))
		_count_l = UiKit.label("", 32, UiKit.INK, UiKit.bold)
		r.add_child(_count_l)
	_count_l.text = str(n)
	UiKit.bounce(_count)


## Kleine Sterne am Bildrand zeigen, wohin man schauen muss.
func edge(list: Array, cam: Camera3D) -> void:
	if _edge == null or not is_instance_valid(_edge):
		if list.is_empty() or not is_instance_valid(hud._special):
			return
		_edge = Edge.new()
		_edge.set_anchors_preset(Control.PRESET_FULL_RECT)
		_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud._special.add_child(_edge)
	_edge.at.clear()
	var s := _edge.size
	for e: Dictionary in list:
		var q := cam.global_transform.affine_inverse() * (e.n as Node3D).global_position
		var u := cam.unproject_position((e.n as Node3D).global_position)
		if q.z < 0.0 and Rect2(Vector2.ZERO, s).grow(-24.0).has_point(u):
			continue
		var d := Vector2(q.x, -q.y).normalized() if q.z >= 0.0 else (u - s * 0.5).normalized()
		var room := s * 0.5 - Vector2(48, 48)
		_edge.at.push_back([s * 0.5 + d * minf(room.x / maxf(0.001, absf(d.x)), room.y / maxf(0.001, absf(d.y))), d, e.gold])
	_edge.queue_redraw()


class Edge extends Control:
	var at := []

	func _draw() -> void:
		for e: Array in at:
			var d: Vector2 = e[1]
			var n := d.orthogonal()
			var c: Vector2 = e[0]
			draw_circle(c, 27.0, Color("fffdf8", 0.92), true, -1.0, true)
			draw_colored_polygon([c + d * 42.0, c + d * 24.0 + n * 14.0, c + d * 24.0 - n * 14.0], Color("fffdf8", 0.92))
			draw_texture_rect(Catalog.icon("star"), Rect2(c - Vector2(19, 19), Vector2(38, 38)), false, Color.WHITE if e[2] else Color(1, 1, 1, 0.85))


func ride_card(r: Ride, got: int, of: int, st: int, snap: Image) -> void:
	if _count and is_instance_valid(_count):
		_count.queue_free()
	_count = null
	var tex: Texture2D = null
	if snap and not snap.is_empty():
		tex = ImageTexture.create_from_image(snap)
		DirAccess.make_dir_recursive_absolute(Hud.PHOTOS)
		var files := hud._photo_files()
		while files.size() >= 18:
			DirAccess.remove_absolute(Hud.PHOTOS + "/" + files.pop_front())
		snap.save_jpg("%s/%d.jpg" % [Hud.PHOTOS, int(Time.get_unix_time_from_system() * 10.0)], 0.85)
	card(r.def.name, "%d von %d %s" % [got, of, "Punkten: Geister entdeckt!" if r.id == "ghost" else "Punkten: Füchse entdeckt!" if r.id == "fennek" else "Punkten: Pinguine entdeckt!" if r.id == "iglu" else "Punkten: Frösche entdeckt!" if r.id == "temple" else "Punkten: Schäfchen entdeckt!" if r.id == "dreamland" else "Punkten: Krebse entdeckt!" if r.id == "wreck" else "Punkten: Nasen gestupst!" if r.id == "fun" else "Sternen gefangen"], "ride", st, tex)


func flash() -> void:
	var f := ColorRect.new()
	f.color = Color(1, 1, 1, 0.75)
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.root.add_child(f)
	var tw := f.create_tween()
	tw.tween_property(f, "color:a", 0.0, 0.45)
	tw.tween_callback(f.queue_free)


# --- Heldenpass im Heft -----------------------------------------------------------------------------------------

func page(v: VBoxContainer) -> void:
	var d := Hero.data()
	var l := Hero.level()
	var w := minf(860.0, hud.root.size.x - 90.0)
	var top := UiKit.row(14)
	v.add_child(top)
	top.add_child(UiKit.icon(Hero.LEVELS[l - 1][4], 64))
	var t := UiKit.col(2)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	t.add_child(UiKit.label("Stufe %d: %s" % [l, Hero.LEVELS[l - 1][1]], 28, UiKit.INK, UiKit.bold))
	var b := UiKit.bar(Hero.part(), UiKit.YELLOW, 260, 18)
	t.add_child(b)
	t.add_child(UiKit.label("Noch %d Funken bis: %s" % [int(Hero.LEVELS[l][0]) - int(d.xp), Hero.LEVELS[l][3]] if l < Hero.LEVELS.size() else "Höchste Stufe! %d Funken" % d.xp, 18, UiKit.SOFT))
	var g := UiKit.row(6)
	g.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(g)
	g.add_child(UiKit.icon("search", 34))
	var gl := UiKit.col(0)
	g.add_child(gl)
	gl.add_child(UiKit.label("%d von %d" % [Hero.gems().size(), Hero.GEMS], 21, UiKit.INK, UiKit.bold))
	gl.add_child(UiKit.label("goldene Bommel", 15, UiKit.SOFT))
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var gr := GridContainer.new()
	gr.columns = maxi(2, int(w / 168.0))
	gr.add_theme_constant_override("h_separation", 8)
	gr.add_theme_constant_override("v_separation", 8)
	sc.add_child(gr)
	for k: String in Quest.LIST:
		var q: Dictionary = Quest.LIST[k]
		var done := int(d.done.get(k, 0))
		var c := UiKit.panel(Color("fff1c4") if done > 0 else Color("efebf5"), 20, 8)
		c.custom_minimum_size = Vector2(158, 112)
		gr.add_child(c)
		var cv := UiKit.col(0)
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		c.add_child(cv)
		var ic := UiKit.icon(q.icon, 44)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ic.modulate = Color.WHITE if done > 0 else Color(0.3, 0.25, 0.45, 0.3)
		cv.add_child(ic)
		var n := UiKit.label(q.title if done > 0 else "?", 15, UiKit.INK if done > 0 else UiKit.SOFT, UiKit.bold)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(n)
		var s := UiKit.row(0)
		s.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_child(s)
		for i in 3:
			var si := UiKit.icon("star", 22)
			si.modulate = Color.WHITE if i < int(d.best.get(k, 0)) else Color(0.4, 0.35, 0.5, 0.16)
			s.add_child(si)
	sc.custom_minimum_size = Vector2(w, minf(gr.get_combined_minimum_size().y, hud.root.size.y - 300.0))
	var h := UiKit.label("Sprich mit Figuren, die ein gelbes ! über dem Kopf haben.", 18, UiKit.SOFT)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(h)
