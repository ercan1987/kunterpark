class_name AlarmUi
extends RefCounted
## „Was ist los?“: oben rechts steht, was gerade nicht stimmt, mit Anzahl. Ein Klick führt zur Stelle.

var hud: Hud
var panel: PanelContainer
var box: VBoxContainer             ## Zeilen der Probleme
var top: VBoxContainer             ## Post, Entscheidungen, Mitspieler (DayUi.note)
var _head: Button
var _rows := {}
var _t := 0.0
var _shut := false


func _init(h: Hud) -> void:
	hud = h


func setup() -> void:
	panel = UiKit.panel(UiKit.PAPER, 16, 7)
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -14
	panel.offset_right = -14
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	hud._top.add_child(panel)
	var v := UiKit.col(5)
	v.custom_minimum_size.x = 278
	panel.add_child(v)
	_head = UiKit.button("Was ist los?", "", UiKit.PAPER, func() -> void:
		_shut = not _shut
		_draw(), Vector2(0, 32), 20)
	_head.alignment = HORIZONTAL_ALIGNMENT_LEFT
	for s: String in ["normal", "hover", "pressed"]:
		_head.add_theme_stylebox_override(s, UiKit.box(Color(1, 1, 1, 0), 4, 4, false))
	v.add_child(_head)
	top = UiKit.col(5)
	v.add_child(top)
	box = UiKit.col(5)
	v.add_child(box)
	_shut = hud.root.size.x < 900.0


## [Anzahl, Farbe, Text, wo, Schlüssel, Suchwörter]
func issues() -> Array:
	var p := hud.park
	var out := []
	var add := func(n: int, c: Color, text: String, at: Variant, key: String, words: String) -> void:
		out.push_back([n, c, text, at, key, words])
	var f := p.crowd.lost
	if f and f.lost:
		add.call(1, UiKit.PINK, Loc.f("%s hat sich verlaufen", f.lost.name), f.lost, "lost", "verlaufen kind verloren suchen")
	var broken := []
	var alone := []
	var dirty := []
	for b in p.buildings:
		if b.def.cat in ["deco"] or b.works > 0.0 or b.closed:
			continue
		if not p.connected(b) and not b is Landmark:
			alone.push_back(b)
		elif b is Ride and (b as Ride).state == Ride.BROKEN or b is Shop and (b as Shop).shut_reason() == "broken":
			broken.push_back(b)
		elif b is Shop and (b as Shop).shut_reason() == "dirty":
			dirty.push_back(b)
	if not broken.is_empty():
		add.call(broken.size(), UiKit.PINK, Loc.f("%s ist kaputt", broken[0].title()) if broken.size() == 1 else "Kaputte Bahnen und Buden", broken[0], "broken", "kaputt defekt reparieren")
	if not alone.is_empty():
		add.call(alone.size(), UiKit.ORANGE, Loc.f("%s hat keinen Weg", alone[0].title()) if alone.size() == 1 else "Bauten ohne Weg", alone[0], "alone", "weg fehlt eingang")
	var bad := p.rascals.list
	if not bad.is_empty():
		add.call(bad.size(), UiKit.PLUM, "Ein Frechdachs treibt Unfug" if bad.size() == 1 else "Frechdachse treiben Unfug", bad[0], "rascal", "frechdachs dieb ruepel klauen")
	if not dirty.is_empty():
		add.call(dirty.size(), Color("7a4a2b"), Loc.f("%s ist zu schmutzig", dirty[0].title()) if dirty.size() == 1 else "Buden sind zu schmutzig", dirty[0], "dirty", "schmutzig putzen")
	var heaps := p.litter.size()
	if heaps >= 8:
		add.call(heaps, Color("7a4a2b"), "Müllhaufen auf den Wegen", p.crowd._dirtiest(), "trash", "muell abfall schmutz dreck")
	var need := {"toilet": [], "thirst": [], "hunger": [], "tired": []}
	for g in p.crowd.list:
		if g.hidden or g.is_player:
			continue
		if g.toilet > 82.0: need.toilet.push_back(g.pos)
		if g.thirst > 82.0: need.thirst.push_back(g.pos)
		if g.hunger > 82.0: need.hunger.push_back(g.pos)
		if g.tired > 84.0: need.tired.push_back(g.pos)
	var least := maxi(3, p.crowd.list.size() / 40)
	for e: Array in [["toilet", "Besucher suchen ein Klo", "klo toilette pipi"], ["thirst", "Besucher haben Durst", "durst trinken"], ["hunger", "Besucher haben Hunger", "hunger essen"], ["tired", "Besucher haben müde Beine", "muede bank sitzen"]]:
		var l: Array = need[e[0]]
		if l.size() >= least:
			add.call(l.size(), UiKit.BLUE, e[1], Crowd._thick(l), e[0], e[2])
	if p.desk.waiting() > 14:
		add.call(p.desk.waiting(), UiKit.BLUE, "Kasse voll, Boot und Bus warten" if p.desk.full > 0.0 else "Schlange an der Kasse", Vector3(3.75, 0, 43.4), "desk", "schlange kasse anstehen warten")
	return out


func tick(dt: float) -> void:
	var on: bool = hud._info == null and hud._guide == null and hud.rig.mode == CamRig.ORBIT and hud.tools.tool == BuildTools.NONE and hud._mini == null and Game.mode != "visit"
	if hud.root.size.x < 900.0 and hud._tray.visible:
		on = false
	_t -= dt
	if _t <= 0.0 and on:
		_t = 1.2
		_draw()
	panel.visible = on and (top.get_child_count() > 0 or box.get_child_count() > 0 or _shut and not _rows.is_empty())
	var y := 82.0 if hud.root.size.x > 900.0 else 148.0
	panel.offset_top = y
	panel.offset_bottom = y
	panel.reset_size()


func _draw() -> void:
	var l := issues()
	var seen := {}
	var room := 5 - mini(3, top.get_child_count())
	_head.text = "Was ist los?" if not _shut else Loc.f("Was ist los?   %d", (l.size() + top.get_child_count()))
	top.visible = not _shut
	box.visible = not _shut
	for e: Array in l.slice(0, room):
		seen[e[4]] = true
		if not _rows.has(e[4]):
			_rows[e[4]] = _row(e)
			box.add_child(_rows[e[4]])
		var b: Button = _rows[e[4]]
		(b.get_meta("n") as Label).text = str(mini(e[0], 99))
		(b.get_meta("t") as Label).text = e[2]
		b.set_meta("at", e[3])
	for k: String in _rows.keys():
		if not seen.has(k):
			_rows[k].queue_free()
			box.remove_child(_rows[k])
			_rows.erase(k)


func _row(e: Array) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, 48)
	UiKit.style_button(b, UiKit.PAPER, 10, 4)
	var r := UiKit.row(8)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.offset_left = 8
	r.offset_right = -8
	r.offset_bottom = -4
	b.add_child(r)
	var d := PanelContainer.new()
	d.add_theme_stylebox_override("panel", UiKit.box(e[1], 15, 0, false))
	d.custom_minimum_size = Vector2(30, 30)
	d.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var n := UiKit.label("", 16, UiKit.CREAM, UiKit.heavy)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	d.add_child(n)
	r.add_child(d)
	var t := UiKit.label("", 15)
	t.clip_text = true
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	UiKit.fit(t)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.size_flags_vertical = Control.SIZE_FILL
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	r.add_child(t)
	r.add_child(UiKit.icon("play", 14, UiKit.BAD))
	b.set_meta("n", n)
	b.set_meta("t", t)
	var key: String = e[4]
	b.pressed.connect(func() -> void:
		Sfx.ui("click")
		if key == "lost":
			hud._show_lost()
		else:
			hud.show_spot(b.get_meta("at")))
	return b
