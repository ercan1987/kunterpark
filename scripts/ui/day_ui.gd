class_name DayUi
extends RefCounted
## Tagesfenster mit den drei Zielen, Tagesbericht, Wünsche und Wettbewerb.

const MEDALS := ["bronze", "silver", "gold"]

var hud: Hud
var park: Park
var _news := []
var notes := {}                    ## kleine Knöpfe unten: Schlüssel -> Button


func _init(h: Hud) -> void:
	hud = h


func setup() -> void:
	park = hud.park
	park.director.wish_changed.connect(_wish_news)
	park.league.over.connect(func(won: bool, text: String) -> void:
		_news = [won, text]
		_late_result.call_deferred())
	park.league.changed.connect(_league_news)


## Läuft gerade kein Tagesbericht, kommt das Ergebnis als eigene Meldung.
func _late_result() -> void:
	if not _news.is_empty():
		_result(_news[0], _news[1])
		_news = []


# --- kleine Knöpfe unten in der Mitte ----------------------------------------------------------

func note(key: String, text: String, icon: String, c: Color, cb: Callable) -> void:
	drop(key)
	var b := UiKit.button(text, icon, c, cb, Vector2(330, 58), 19)
	b.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	b.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hud.root.add_child(b)
	hud.root.move_child(b, hud._toasts.get_index())
	notes[key] = b
	UiKit.bounce.call_deferred(b)


func drop(key: String) -> void:
	if notes.has(key) and is_instance_valid(notes[key]):
		notes[key].queue_free()
	notes.erase(key)


func place() -> void:
	if notes.is_empty():
		return
	var show: bool = hud._mini == null and hud._ledger == null and hud._day_panel == null and hud.rig.mode == CamRig.ORBIT and not hud._tray.visible and hud._top.visible and hud._info_g == null and hud.tools.tool != BuildTools.TRACK
	var y := -132.0
	if hud._lost_card and is_instance_valid(hud._lost_card) and hud._lost_card.visible:
		y -= 70.0
	for k: String in notes:
		var b: Button = notes[k]
		b.visible = show
		b.offset_bottom = y
		b.offset_top = y - 58.0
		y -= 66.0


# --- Ziele -------------------------------------------------------------------------------------

func _goals(v: VBoxContainer) -> void:
	var d := park.director
	var wide := hud.root.size.x > 900.0
	var may := d.medal == 0 and d.t < Director.DAY * 0.3
	var box: BoxContainer = UiKit.row(10) if wide else UiKit.col(6)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	var list: Array = d.offers if may and not d.offers.is_empty() else [d.goal]
	for o: Dictionary in list:
		var mine: bool = o.text == d.goal.text
		var b := Button.new()
		b.custom_minimum_size = Vector2(268, 190) if wide else Vector2(480, 96)
		UiKit.style_button(b, Color("d8f5cf") if mine else Color("eaf6ff"), 24, 8)
		var c: BoxContainer = UiKit.col(4) if wide else UiKit.row(10)
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.offset_left = 10
		c.offset_right = -10
		c.offset_top = 8
		c.offset_bottom = -12
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		b.add_child(c)
		var i := UiKit.icon(o.icon, 46)
		i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		c.add_child(i)
		var t := UiKit.label(d.goal_text(o if not mine else d.goal), 18, UiKit.INK, UiKit.bold)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.size_flags_vertical = Control.SIZE_EXPAND_FILL
		c.add_child(t)
		var r := UiKit.row(8)
		r.alignment = BoxContainer.ALIGNMENT_CENTER
		c.add_child(r)
		for m in 3:
			var p := UiKit.col(0)
			var ic := UiKit.icon(MEDALS[m], 30)
			ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			ic.modulate = Color.WHITE if not mine or m < d.medal or d.medal == 0 else Color(1, 1, 1, 0.45)
			p.add_child(ic)
			var l := UiKit.label(UiKit.num(o.steps[m]), 16, UiKit.SOFT if not (mine and m < d.medal) else UiKit.INK, UiKit.bold)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			p.add_child(l)
			r.add_child(p)
		if may and not mine:
			b.pressed.connect(func() -> void:
				Sfx.ui("click")
				d.take(o)
				_redraw.call())
		box.add_child(b)
	v.add_child(box)


var _redraw := func() -> void: pass


func _pay_text() -> String:
	var d := park.director
	return "Bronze bringt %s, Silber %s und Gold %s Münzen." % [UiKit.num(d.medal_pay(0)), UiKit.num(d.medal_pay(1)), UiKit.num(d.medal_pay(2))]


func open() -> void:
	if hud._day_panel:
		hud._close_day()
		return
	_redraw = func() -> void:
		hud._close_day()
		open()
	var d := park.director
	var v := hud._day_window("Tag %d" % d.day_no)
	var se := park.season
	var sl := "%s. Bald beginnt eine neue Jahreszeit!" % se.title()
	if se.fest:
		sl = "%s! Im Park sind %s versteckt. Such sie als Besucher." % [se.title(), Season.T[se.now][4]]
	elif Isles.now().season != "" or se.fix != "" or se.days_to_fest() == 1:
		sl = "%s. %s ist %s." % [se.title(), Season.T[se.now][2], "morgen" if se.days_to_fest() == 1 else "in 2 Tagen"]
	hud._line(v, se.icon(), sl)
	hud._line(v, "medal", ("Such dir ein Ziel aus!" if d.medal == 0 and d.t < Director.DAY * 0.3 else "Dein Ziel heute") + " " + _pay_text())
	_goals(v)
	hud._line(v, "chart", "Alle drei Medaillen geschafft!" if d.medal >= 3 else "Bis jetzt: %s von %s" % [UiKit.num(d.goal_progress()), UiKit.num(d.goal_need())])
	for b: Dictionary in d.buffs:
		hud._line(v, b.icon, ("%s: %s" if str(b.id).begins_with("t_") else "%s freut sich: %s") % [b.who, ", ".join(Wishes.lines(b.fx).map(func(x: Array) -> String: return x[0]))])
	hud._line(v, "fire", "Trend des Tages: %s. Unterhalt: %s in der Minute" % [Catalog.item(d.trend).name, UiKit.num(d.costs())])
	if d.debt > 0:
		hud._line(v, "pig", "Schulden bei Tante Trudel: %s" % UiKit.num(d.debt))
	var b2 := UiKit.button("Weiter geht's", "play", UiKit.GREEN, hud._close_day, Vector2(260, 60), 23)
	b2.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b2)


func report(rep: Dictionary) -> void:
	hud._refresh_day()
	if Game.mode == "visit" and hud.rig.mode == CamRig.ORBIT or not hud._top.visible and hud.rig.mode != CamRig.WALK:
		return
	if hud.rig.mode == CamRig.WALK:
		if hud.rig.player:
			hud.rig.player.money += 25
		hud.toast("Tag %d ist zu Ende! Du bekommst 25 Taschengeld." % rep.day, "calendar", 5.0)
		return
	if hud.tools.tool == BuildTools.TRACK:
		hud.toast("Tag %d ist zu Ende!" % rep.day, "calendar", 4.0)
		return
	_redraw = func() -> void: report(rep)
	var v := hud._day_window("Tag %d ist geschafft!" % rep.day)
	var sr := UiKit.row(6)
	sr.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 3:
		var s := UiKit.icon("star", 50)
		s.modulate = Color.WHITE if i < rep.grade else Color(0.4, 0.35, 0.5, 0.25)
		sr.add_child(s)
	v.add_child(sr)
	if not _news.is_empty():
		var p := UiKit.panel(Color("ffe08a") if _news[0] else Color("e4e0ec"), 22, 8)
		v.add_child(p)
		var pr := UiKit.row(10)
		p.add_child(pr)
		pr.add_child(UiKit.icon("trophy" if _news[0] else League.PARKS[park.league.foe][1], 54))
		var pl := UiKit.label(_news[1], 19, UiKit.INK, UiKit.bold)
		pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pr.add_child(pl)
		if _news[0]:
			Fx.fireworks(park, 6, Vector3(0, 6, 20))
		Sfx.ui("fanfare" if _news[0] else "womp")
		_news = []
	var m := int(rep.get("medal", 0))
	hud._line(v, MEDALS[m - 1] if m > 0 else "cancel", ["Diesmal keine Medaille. Morgen klappt es!", "Bronze! Morgen schaffst du vielleicht Silber.", "Silber! Ganz knapp an Gold vorbei.", "Gold! Einfach großartig."][m])
	hud._line(v, "coin", "%s eingenommen, %s Unterhalt. %s Gäste bedient, %d %% gute Laune" % [UiKit.num(rep.earn), UiKit.num(rep.costs), UiKit.num(rep.visits), rep.mood])
	var ex: Dictionary = rep.get("extra", {})
	var bad := int(ex.get("stolen", 0)) + int(ex.get("spilt", 0)) + int(ex.get("loose", 0))
	if bad + int(ex.get("caught", 0)) > 0:
		hud._line(v, "detective", "Frechdachse: %d erwischt, %s" % [int(ex.get("caught", 0)), "kein Streich hat geklappt!" if bad == 0 else "ein Streich hat geklappt." if bad == 1 else "%d Streiche haben geklappt." % bad])
	var ill := int(ex.get("sick", 0))
	var wet := int(ex.get("pee", 0))
	if ill + wet > 2:
		hud._line(v, "sick", "%d mal übergeben, %d mal in die Hose. %s" % [ill, wet, "Mehr Klos und kürzere Schlangen helfen." if wet > ill else "Mit vollem Bauch und nach wilden Bahnen wird vielen schlecht."])
	if int(ex.get("astray", 0)) > 0:
		hud._line(v, "question", "%d Leute haben den Eingang nicht gefunden. Vor dem Tor fehlt ein Gehweg!" % int(ex.astray))
	if int(ex.get("bored", 0)) > 3:
		hud._line(v, "sleepy", "%d Leute fanden eine Achterbahn langweilig. Bau die Strecke spannender um!" % int(ex.bored))
	if rep.news != "":
		hud._line(v, "rocket", rep.news)
	hud._line(v, "calendar", "Was nehmen wir uns für heute vor?")
	_goals(v)
	var b := UiKit.button("Auf in den neuen Tag!", "sun", UiKit.GREEN, hud._close_day, Vector2(330, 62), 23)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b)
	Sfx.ui("clap", 0.6)
	var pn := hud._day_panel
	await hud.get_tree().create_timer(40.0).timeout
	if is_instance_valid(pn) and pn == hud._day_panel:
		hud._close_day()


# --- Wünsche -----------------------------------------------------------------------------------

func _wish_news() -> void:
	if park.director.wish == "":
		drop("wish")
		return
	Sfx.ui("hello")
	note("wish", "Zwei Wünsche! Wer hat recht?", "scale", Color("d9c8ff"), open_wish)


func open_wish() -> void:
	var d := park.director
	if d.wish == "":
		drop("wish")
		return
	var w: Dictionary = Wishes.LIST[d.wish]
	var wide := hud.root.size.x > 900.0
	var v := hud.saves.page("Du entscheidest!", 820 if wide else 520)
	hud.saves.note(v, "Beide geht nicht. Deine Wahl gilt zwei Tage.", 18)
	var box: BoxContainer = UiKit.row(14) if wide else UiKit.col(10)
	v.add_child(box)
	for k in 2:
		var who: Array = w.a if k == 0 else w.b
		var fx: Dictionary = w.fa if k == 0 else w.fb
		var p := UiKit.panel(Color("eaf6ff") if k == 0 else Color("fff1c4"), 26, 14)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_child(p)
		var c := UiKit.col(6)
		p.add_child(c)
		var top := UiKit.row(10)
		c.add_child(top)
		top.add_child(UiKit.icon(who[0], 64))
		var t := UiKit.col(0)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(t)
		t.add_child(UiKit.label(who[1], 21, UiKit.INK, UiKit.bold))
		var l := UiKit.label("„%s“" % who[2], 18)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.add_child(l)
		for e: Array in Wishes.lines(fx):
			var r := UiKit.row(6)
			r.add_child(UiKit.icon("plus" if e[2] else "minus", 22))
			r.add_child(UiKit.icon(e[1], 26))
			r.add_child(UiKit.label(e[0], 17, Color("2c8a4a") if e[2] else Color("c23b52")))
			c.add_child(r)
		var b := UiKit.button("Ja, so machen wir es", "check", UiKit.GREEN, func() -> void:
			hud.saves.close()
			d.decide(k == 0)
			Sfx.ui("fanfare", 0.6)
			hud.toast("%s freut sich riesig!" % who[1], who[0], 4.0), Vector2(250, 58), 19)
		c.add_child(b)
	v.add_child(UiKit.button("Später", "", UiKit.PAPER, hud.saves.close, Vector2(200, 48), 18))


# --- Parkliga ----------------------------------------------------------------------------------

func _league_news() -> void:
	var g := park.league
	if not g.on:
		drop("league")
		return
	if not notes.has("league"):
		var p: Array = League.PARKS[g.foe]
		note("league", "Heute: Wettbewerb gegen %s!" % p[0], p[1], Color("ffd9a0"), func() -> void: hud.open_park_book("league"))


func _result(won: bool, text: String) -> void:
	Sfx.ui("fanfare" if won else "womp")
	Game.bommel(text)
	var g := park.league
	var p := UiKit.panel(Color("fff1c4") if won else Color("e4e0ec"), 34, 22)
	p.set_anchors_preset(Control.PRESET_CENTER_TOP)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.offset_top = 90
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.z_index = 5
	var r := UiKit.row(12)
	p.add_child(r)
	r.add_child(UiKit.icon("trophy" if won else League.PARKS[g.foe][1], 84))
	var l := UiKit.label(text, 21, UiKit.INK, UiKit.bold)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = minf(480.0, hud.root.size.x - 190.0)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	r.add_child(l)
	hud.root.add_child(p)
	UiKit.bounce.call_deferred(p)
	if won:
		Fx.fireworks(park, 6, Vector3(0, 6, 20))
	var tw := p.create_tween()
	tw.tween_interval(6.0)
	tw.tween_property(p, "modulate:a", 0.0, 0.6)
	tw.tween_callback(p.queue_free)
