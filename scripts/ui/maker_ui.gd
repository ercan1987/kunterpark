class_name MakerUi
extends RefCounted
## „Fertiger Park“: Land und Größe wählen, den gewürfelten Park von oben ansehen, neu würfeln, nehmen.

var hud: Hud
var spec := {}
var maker: ParkMaker
var _box: VBoxContainer
var _panel: PanelContainer
var _busy := false


func _init(h: Hud) -> void:
	hud = h


func open(s: Dictionary) -> void:
	spec = s
	hud._show_game(false)
	hud._menu = Control.new()
	hud._menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud._menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.root.add_child(hud._menu)
	var wide := hud.root.size.x > 900.0
	_panel = UiKit.panel(UiKit.PAPER, 32, 18)
	if wide:
		_panel.set_anchors_preset(Control.PRESET_CENTER_LEFT)
		_panel.offset_left = 18
		_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
		_panel.custom_minimum_size.x = 396
	else:
		_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
		_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_panel.offset_bottom = -14
		_panel.custom_minimum_size.x = minf(700.0, hud.root.size.x - 28.0)
	hud._menu.add_child(_panel)
	UiKit.guard.call_deferred(_panel)
	_box = UiKit.col(9)
	_panel.add_child(_box)
	build()


## Würfelt den Park und richtet die Kamera so aus, dass man alles sieht.
func build() -> void:
	ParkMaker.clear(hud.park)
	maker = ParkMaker.new(hud.park)
	maker.make(spec)
	hud.park.crowd.prefill([50, 80, 120, 170, 240, 320][spec.size])
	var g := Island.GROW[int(spec.size)] * 2.0
	var wide := hud.root.size.x > 900.0
	hud.rig.jump(Vector3(-13.0 - g * 0.3 if wide else 0.0, 0, 3.0 - g if wide else 14.0 - g * 0.6), 0.32, 0.92, (84.0 if wide else 112.0) + g * 2.5)
	hud.rig.auto_spin = 0.0
	_fill()


func _head(t: String) -> void:
	_box.add_child(UiKit.label(t, 19, UiKit.SOFT, UiKit.bold))


func _fill() -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	var t := UiKit.label("Dein fertiger Park", 30, UiKit.INK, UiKit.bold)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(t)
	_head(Loc.f("Land: %s", Isles.T[spec.isle].name))
	var r := UiKit.row(6)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	_box.add_child(r)
	for id: String in Isles.LIST:
		r.add_child(UiKit.button("", Isles.T[id].icon, UiKit.YELLOW if id == spec.isle else UiKit.PAPER, func() -> void:
			if id != spec.isle:
				_go(func() -> void:
					var s := ParkMaker.roll(id, spec.size)
					hud.wants_new.emit({"look": s})), Vector2(57, 60), 20, Isles.T[id].name))
	_head("Größe")
	var q := GridContainer.new()
	q.columns = 3
	q.add_theme_constant_override("h_separation", 6)
	q.add_theme_constant_override("v_separation", 6)
	q.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_box.add_child(q)
	for i in ParkMaker.SIZES.size():
		q.add_child(UiKit.button(ParkMaker.SIZES[i], "", UiKit.YELLOW if i == int(spec.size) else UiKit.PAPER, func() -> void:
			if i != int(spec.size):
				spec = ParkMaker.roll(spec.isle, i)
				_go(build), Vector2(116, 46), 17))
	var s := maker.summary()
	var card := UiKit.panel(Color("ffffff"), 22, 10)
	_box.add_child(card)
	var cv := UiKit.col(4)
	card.add_child(cv)
	var line := UiKit.row(6)
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_child(line)
	for e: Array in [["ride", s[0], "Bahnen"], ["burger", s[1], "Buden"], ["ball", s[2], "Spielbuden"], ["hotel", s[3], "Hotels"]]:
		var ic := UiKit.icon(e[0], 34)
		ic.tooltip_text = e[2]
		line.add_child(ic)
		var n := UiKit.label(str(e[1]), 24, UiKit.INK, UiKit.bold)
		n.custom_minimum_size.x = 36
		line.add_child(n)
	for x: String in [ParkMaker.STYLES[maker.style]] + ([Loc.list(s[4])] if not s[4].is_empty() else []):
		var l := UiKit.label(x, 16, UiKit.SOFT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 300
		cv.add_child(l)
	_box.add_child(UiKit.button("Neu würfeln", "dice", UiKit.ORANGE, func() -> void:
		spec = ParkMaker.roll(spec.isle, spec.size)
		Sfx.ui("pop")
		_go(build), Vector2(340, 62), 24))
	_box.add_child(UiKit.button("Diesen Park nehmen!", "ok", UiKit.GREEN, _take, Vector2(340, 66), 24))
	_box.add_child(UiKit.button("Zurück", "", UiKit.PAPER, func() -> void: hud.wants_menu.emit(), Vector2(340, 48), 19))


## Kurz abblenden, dann bauen: So sieht man nicht, wie der alte Park verschwindet.
func _go(what: Callable) -> void:
	if _busy:
		return
	_busy = true
	var f := ColorRect.new()
	f.color = Color(1.0, 0.97, 0.9, 0.0)
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud._menu.add_child(f)
	hud._menu.move_child(f, 0)
	var tw := f.create_tween()
	tw.tween_property(f, "color:a", 1.0, 0.18)
	tw.tween_interval(0.05)
	tw.tween_callback(func() -> void:
		what.call()
		_busy = false)
	tw.tween_property(f, "color:a", 0.0, 0.35)
	tw.tween_callback(f.queue_free)


## Der Park kommt genau so, wie er zu sehen ist: Er wird als Ganzes mitgegeben.
func _take() -> void:
	var made := hud.park.to_dict()
	made["guests"] = ParkMaker.GUESTS[int(spec.size)]
	hud.saves._name_it({"mode": "free", "demo": true, "isle": spec.isle, "made": made})
