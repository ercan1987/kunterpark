class_name TroubleUi
extends RefCounted
## Fenster und Meldung zur Aufregung im Park (Trouble): fragen, Restzeit zeigen, zur Stelle fliegen.

var hud: Hud
var tr: Trouble
var _seen := ""


func _init(h: Hud) -> void:
	hud = h


func setup() -> void:
	tr = hud.park.trouble
	tr.changed.connect(_news)


func _news() -> void:
	if tr.id == "":
		hud.days.drop("trouble")
		if _seen != "":
			_seen = ""
			if _asking:
				hud.saves.close()
				_asking = false
		return
	if not hud.days.notes.has("trouble"):
		hud.days.note("trouble", tr.note_text(), Trouble.icon(tr.info().icon), Color("fde0d2"), _press)
	if _seen != tr.id:
		_seen = tr.id
		Sfx.ui("bell")


var _asking := false

func _press() -> void:
	if tr.id == "":
		return
	if tr.stage == "ask":
		open()
		return
	hud.show_building(null)
	hud.rig.follow = null
	hud.rig.follow_helper = null
	hud.rig.focus = tr.look() * Vector3(1, 0, 1)
	hud.rig.dist = minf(hud.rig.dist, 34.0)


## Jedes Bild: Zahl auf der Meldung, und das Fenster öffnen, sobald sonst nichts offen ist.
func tick() -> void:
	if tr == null or tr.id == "":
		return
	if hud.days.notes.has("trouble") and is_instance_valid(hud.days.notes.trouble):
		var b: Button = hud.days.notes.trouble
		if b.text != tr.note_text():
			b.text = tr.note_text()
	if tr.stage == "ask" and _seen == tr.id and not _asking and tr.t > 1.2 and tr.t < 6.0 and hud.rig.mode == CamRig.ORBIT and hud.tools.tool == BuildTools.NONE and hud._guide == null and hud._confirm == null and hud._settings == null and hud._ledger == null and hud._day_panel == null and not is_instance_valid(hud.saves._page) and not hud._tray.visible:
		open()
	if _asking and not is_instance_valid(hud.saves._page):
		_asking = false
	tr.hold = _asking


func open() -> void:
	var i := tr.info()
	var wide := hud.root.size.x > 900.0
	var v := hud.saves.page(i.title, 880 if wide else 560)
	_asking = true
	var r := UiKit.row(12)
	v.add_child(r)
	r.add_child(UiKit.icon(Trouble.icon(i.icon), 74))
	var l := UiKit.label(tr.text(), 21)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	r.add_child(l)
	Game.speak(Loc.f("%s %s", [i.title, tr.text()]))
	var box: BoxContainer = UiKit.row(12) if wide else UiKit.col(8)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(box)
	for k in (i.opts as Array).size():
		var o: Array = i.opts[k]
		var cost := tr.price(k)
		var b := Button.new()
		b.custom_minimum_size = Vector2(276, 214) if wide else Vector2(540, 112)
		UiKit.style_button(b, [Color("e4f1dc"), Color("e0efec"), Color("ffedb8")][k], 24, 8)
		var c: BoxContainer = UiKit.col(4) if wide else UiKit.row(12)
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.offset_left = 12
		c.offset_right = -12
		c.offset_top = 8
		c.offset_bottom = -12
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		b.add_child(c)
		var ic := UiKit.icon(o[0], 58)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		c.add_child(ic)
		var tx := UiKit.col(2)
		tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tx.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tx.alignment = BoxContainer.ALIGNMENT_CENTER
		c.add_child(tx)
		for e: Array in [[o[1], 20, UiKit.INK, UiKit.bold], [o[2], 16, UiKit.SOFT, null]]:
			var t: Label = UiKit.label(e[0], e[1], e[2], e[3]) if e[3] else UiKit.label(e[0], e[1], e[2])
			t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if wide else HORIZONTAL_ALIGNMENT_LEFT
			t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			tx.add_child(t)
		var pr := UiKit.row(4)
		pr.alignment = BoxContainer.ALIGNMENT_CENTER
		c.add_child(pr)
		if cost > 0:
			pr.add_child(UiKit.icon("coin", 26))
			pr.add_child(UiKit.label(UiKit.num(cost), 20, UiKit.INK if Game.can_pay(cost) else Color("c4322a"), UiKit.bold))
		else:
			pr.add_child(UiKit.label("mehr Lohn" if tr.id == "strike" and k == 0 else "kostenlos", 17, Color("b06a00") if tr.id == "strike" and k == 0 else Color("34803f"), UiKit.bold))
		b.pressed.connect(func() -> void:
			if tr.id == "" or tr.stage != "ask":
				hud.saves.close()
				return
			if not Game.can_pay(cost):
				hud.saves.close()
				_asking = false
				hud.team.broke(cost)
				return
			Sfx.ui("click")
			hud.saves.close()
			_asking = false
			tr.choose(k)
			if tr.id != "" and tr.left() > 0:
				_press())
		box.add_child(b)
	hud.saves.note(v, "Überleg in Ruhe. Machst du zu, passiert nach einer Weile das Letzte von allein.", 16)
