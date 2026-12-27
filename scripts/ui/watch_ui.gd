class_name WatchUi
extends RefCounted
## Kamerabilder: durch die Kameras im Park schauen, schwenken, Wachis losschicken und Frechdachse antippen.

var hud: Hud
var at := 0
var _ui: Control
var _title: Label
var _dot: Control
var _turn := 0.0                   ## eigener Schwenk mit dem Finger
var _old := []
var _drag := false
var _moved := 0.0
var _down := Vector2.ZERO


func _init(h: Hud) -> void:
	hud = h


func on() -> bool:
	return _ui != null


## Karte „Kamerabilder“ in der Helferleiste.
func card() -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(142, 172)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	UiKit.style_button(b, Color("e6dcff"), 22, 6)
	var v := UiKit.col(4)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_bottom = -9
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var ic := UiKit.icon("tv", 84)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(ic)
	var n := hud.park.cams.list.size()
	for t: String in ["Kamerabilder", "%d Kamera%s" % [n, "s" if n > 1 else ""]]:
		var l := UiKit.label(t, 18, UiKit.INK, UiKit.bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	b.add_child(v)
	b.pressed.connect(func() -> void:
		Sfx.ui("camera", 0.7)
		open(0))
	return b


func open(i: int) -> void:
	var n := hud.park.cams.list.size()
	if n == 0 or hud.rig.mode != CamRig.ORBIT:
		return
	hud.close_tray()
	hud.show_building(null)
	at = posmod(i, n)
	_turn = 0.0
	if _ui == null:
		var r := hud.rig
		_old = [r.focus, r.yaw, r.pitch, r.dist]
		_build()
		hud._show_game(false)
	_look(true)


func close() -> void:
	if _ui == null:
		return
	_ui.queue_free()
	_ui = null
	hud.rig.end_film(_old[0], _old[1], _old[2], _old[3])
	hud._show_game(true)


func _look(cut: bool) -> void:
	var c := hud.park.cams.list[at]
	var y := hud.park.cams.yaw_of(c) + _turn
	var f := Vector3(sin(y), 0, cos(y))
	hud.rig.film(Cams.eye(c) + Vector3.UP * 1.0 + f * 0.6, c.position + f * 9.5, 58.0, cut)
	_title.text = "Kamera %d von %d" % [at + 1, hud.park.cams.list.size()]


func tick(dt: float) -> void:
	if _ui == null:
		return
	if hud.park.cams.list.is_empty() or hud.rig.mode != CamRig.SCENE:
		var lost := hud.rig.mode != CamRig.SCENE
		if lost:
			_ui.queue_free()
			_ui = null
		else:
			close()
		return
	at = mini(at, hud.park.cams.list.size() - 1)
	if not _drag:
		_turn = lerpf(_turn, 0.0, minf(1.0, dt * 0.25))
	_look(false)
	_dot.modulate.a = 1.0 if fmod(Game.gtime, 1.2) < 0.7 else 0.15


func _step(d: int) -> void:
	Sfx.ui("camera", 0.6)
	at = posmod(at + d, hud.park.cams.list.size())
	_turn = 0.0
	_look(true)


## Der nächste freie Wachi läuft zu dieser Kamera.
func _call() -> void:
	var c := hud.park.cams.list[at]
	var to := hud.park.path_beside(c, hud.park.staff.list[0].cell if not hud.park.staff.list.is_empty() else Park.GATE_CELLS[0])
	var best: Staff.Helper = null
	for h in hud.park.staff.list:
		if h.type == "watch" and h.stage == "" and h.prey == null and (best == null or h.pos.distance_to(c.position) < best.pos.distance_to(c.position)):
			best = h
	if best == null or to.x < -900:
		hud.toast("Gerade hat kein Wachi Zeit." if hud.park.staff.count("watch") > 0 else "Du brauchst zuerst einen Wachi.", "info")
		Sfx.ui("error")
		return
	best.beat = to
	best.show("megaphone", 2.0)
	Sfx.ui("whistle", 0.5)
	hud.toast("%s ist unterwegs!" % best.name, "walk")


func _build() -> void:
	_ui = Control.new()
	_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui.mouse_filter = Control.MOUSE_FILTER_STOP
	_ui.gui_input.connect(_input)
	hud.root.add_child(_ui)
	hud.root.move_child(_ui, hud._toasts.get_index())
	# Bildrand wie auf einem Bildschirm
	var rim := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = Color("2a1d3a")
	sb.set_border_width_all(16)
	sb.set_corner_radius_all(34)
	sb.expand_margin_left = 8
	sb.expand_margin_right = 8
	sb.expand_margin_top = 8
	sb.expand_margin_bottom = 8
	rim.add_theme_stylebox_override("panel", sb)
	rim.set_anchors_preset(Control.PRESET_FULL_RECT)
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(rim)
	var p := UiKit.panel(Color("2a1d3a"), 18, 10)
	p.position = Vector2(28, 28)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(p)
	var r := UiKit.row(10)
	p.add_child(r)
	_dot = Panel.new()
	_dot.add_theme_stylebox_override("panel", UiKit.box(Color("ff4d4d"), 9, 0, false))
	_dot.custom_minimum_size = Vector2(18, 18)
	_dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.add_child(_dot)
	_title = UiKit.label("", 21, Color.WHITE, UiKit.bold)
	r.add_child(_title)
	var bar := UiKit.row(12)
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bar.offset_bottom = -26
	bar.offset_top = -26
	_ui.add_child(bar)
	if hud.park.cams.list.size() > 1:
		bar.add_child(_arrow("Zurück", -1))
	bar.add_child(UiKit.button("Wachi rufen", "megaphone", UiKit.YELLOW, _call, Vector2(196, 66), 20))
	if hud.park.cams.list.size() > 1:
		bar.add_child(_arrow("Weiter", 1))
	bar.add_child(UiKit.button("Fertig", "ok", UiKit.GREEN, close, Vector2(134, 66), 20))


func _arrow(t: String, d: int) -> Button:
	var b := UiKit.button("‹" if d < 0 else "›", "", UiKit.PAPER, _step.bind(d), Vector2(66, 66), 40, t)
	return b


## Ziehen schwenkt die Kamera, Tippen erwischt einen Frechdachs.
func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_drag = true
			_moved = 0.0
			_down = e.position
		else:
			_drag = false
			if _moved < 12.0:
				hud.park.rascals.tap(hud.rig.cam, _ui.get_global_transform_with_canvas() * e.position)
	elif e is InputEventMouseMotion and _drag:
		_moved += e.relative.length()
		if _moved >= 12.0:
			_turn = clampf(_turn - e.relative.x * 0.004, -PI, PI)
