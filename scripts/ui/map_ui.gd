class_name MapUi
extends RefCounted
## Weltkarte: sieben Länder, Überfahrt, Ankunft.

signal sail

const SPOT := {"home": Vector2(0.08, 0.74), "desert": Vector2(0.185, 0.33), "snow": Vector2(0.29, 0.78), "jungle": Vector2(0.395, 0.32), "cloud": Vector2(0.50, 0.76), "deep": Vector2(0.605, 0.32), "dino": Vector2(0.71, 0.76), "spuk": Vector2(0.815, 0.32), "xmas": Vector2(0.92, 0.74)}
const TALL := {"home": Vector2(0.24, 0.89), "desert": Vector2(0.7, 0.80), "snow": Vector2(0.28, 0.69), "jungle": Vector2(0.72, 0.58), "cloud": Vector2(0.28, 0.48), "deep": Vector2(0.72, 0.37), "dino": Vector2(0.27, 0.27), "spuk": Vector2(0.72, 0.17), "xmas": Vector2(0.27, 0.08)}
const INK := {"home": Color("8fdc6a"), "desert": Color("f6cf82"), "snow": Color("e9f5ff"), "jungle": Color("4fb562"), "cloud": Color("f3dcff"), "deep": Color("4f9fd6"), "dino": Color("e08a4a"), "spuk": Color("a884e0"), "xmas": Color("e8706a")}

var hud: Hud
var _pick := ""


func _init(h: Hud) -> void:
	hud = h


func open(pick := "") -> void:
	if Game.mode == "tour":
		hud.tour.open()
		return
	_pick = pick if pick != "" else Game.isle
	var wide := hud.root.size.x > 900.0
	var v := hud.saves.page("Weltkarte", 940 if wide else 580)
	var sea := Panel.new()
	sea.add_theme_stylebox_override("panel", UiKit.box(Color("7fd3f5"), 26, 0, false))
	var room := hud.root.size.y - (330.0 if wide else 420.0)
	sea.custom_minimum_size = Vector2(0, clampf(room, 210.0, 330.0) if wide else clampf(room, 380.0, 520.0))
	sea.clip_contents = true
	v.add_child(sea)
	var spots: Dictionary = SPOT if wide else TALL
	var lines := Control.new()
	lines.set_anchors_preset(Control.PRESET_FULL_RECT)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.draw.connect(func() -> void:
		for i in Isles.LIST.size() - 1:
			var a: Vector2 = spots[Isles.LIST[i]] * lines.size
			var b: Vector2 = spots[Isles.LIST[i + 1]] * lines.size
			var on := Game.isle_done(Isles.LIST[i + 1]) >= 0
			for k in range(1, 12):
				lines.draw_circle(a.lerp(b, k / 12.0) + Vector2(0, sin(k * 0.52) * -14.0), 5.0, Color.WHITE if on else Color(1, 1, 1, 0.45)))
	sea.add_child(lines)
	for id: String in Isles.LIST:
		sea.add_child(_isle(id, spots[id]))
	_detail(v)


func _isle(id: String, at: Vector2) -> Button:
	var t: Dictionary = Isles.T[id]
	var been := Game.isle_done(id) >= 0
	var ready := been or Game.stars >= int(t.stars) or Game.free_mode()
	var b := Button.new()
	b.flat = true
	b.custom_minimum_size = Vector2(150, 118)
	b.anchor_left = at.x
	b.anchor_right = at.x
	b.anchor_top = at.y
	b.anchor_bottom = at.y
	b.offset_left = -75
	b.offset_right = 75
	b.offset_top = -62
	b.offset_bottom = 56
	b.tooltip_text = t.name
	b.focus_mode = Control.FOCUS_NONE
	for s: String in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	b.draw.connect(func() -> void:
		var c := Vector2(75, 62)
		var col: Color = INK[id] if ready else Color("a9b9c9")
		for e: Array in [[Vector2.ZERO, 46.0], [Vector2(-26, 6), 30.0], [Vector2(28, 5), 33.0]]:
			b.draw_circle(c + e[0], e[1] + 7.0, Color("ffe9b5") if ready and id != "cloud" else Color(1, 1, 1, 0.75))
		for e: Array in [[Vector2.ZERO, 46.0], [Vector2(-26, 6), 30.0], [Vector2(28, 5), 33.0]]:
			b.draw_circle(c + e[0], e[1], col)
		if id == _pick:
			b.draw_arc(c, 64.0, 0, TAU, 48, UiKit.PINK, 6.0, true))
	var p := UiKit.pic(Catalog.icon(t.icon), 62)
	p.position = Vector2(44, 28)
	p.size = Vector2(62, 62)
	p.modulate = Color.WHITE if ready else Color(0.3, 0.3, 0.45, 0.55)
	b.add_child(p)
	if not ready:
		var l := UiKit.icon("lock", 34)
		l.position = Vector2(88, 62)
		b.add_child(l)
	elif id == Game.isle:
		var h := UiKit.icon("flag" if ResourceLoader.exists("res://assets/icons/flag.png") else "home", 36)
		h.position = Vector2(92, 8)
		b.add_child(h)
	b.pressed.connect(func() -> void:
		Sfx.ui("click")
		open(id))
	return b


func _detail(v: VBoxContainer) -> void:
	var t: Dictionary = Isles.T[_pick]
	var done := Game.isle_done(_pick)
	var all: int = Game.HOME_MISSIONS.size() if _pick == "home" else Isles.MISSIONS[_pick].size()
	var l := UiKit.label(t.name, 25, UiKit.INK, UiKit.bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	hud.saves.note(v, t.rule, 19)
	var r := UiKit.row(12)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	for id: String in Catalog.ITEMS:
		if Catalog.ITEMS[id].get("isle", "") == _pick:
			var p := UiKit.pic(Catalog.pic(id), 62)
			p.tooltip_text = Catalog.item(id).name
			p.mouse_filter = Control.MOUSE_FILTER_PASS
			p.modulate = Color.WHITE if Game.is_unlocked(id) else Color(0.25, 0.2, 0.4, 0.5)
			r.add_child(p)
	if done >= 0 and not Game.free_mode():
		r.add_child(UiKit.icon("star", 30))
		r.add_child(UiKit.label(Loc.f("%d von %d Aufgaben", [mini(done, all), all]), 19, UiKit.SOFT))
		if _pick != Game.isle:
			r.add_child(UiKit.icon("mail", 30))
			r.add_child(UiKit.label(Loc.f("+%s am Tag", UiKit.num(int(Game.away[_pick].get("income", 0)))), 19, UiKit.SOFT))
	var b := UiKit.row(12)
	b.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(b)
	if _pick == Game.isle:
		b.add_child(UiKit.label("Hier bist du gerade.", 21, UiKit.SOFT))
	elif done >= 0:
		b.add_child(UiKit.button("Abtauchen" if _pick == "deep" else "Ab in die Urzeit" if _pick == "dino" else "Süßes oder Saures!" if _pick == "spuk" else "Ab zum Weihnachtsmann" if _pick == "xmas" else "Hinfahren", "boat", UiKit.GREEN, _go, Vector2(260, 64), 24))
	elif Game.stars < int(t.stars) and not Game.free_mode():
		b.add_child(UiKit.icon("lock", 34))
		b.add_child(UiKit.label(Loc.f("Ab %d Sternen (du hast %d)", [t.stars, Game.stars]), 21, UiKit.SOFT))
	else:
		b.add_child(UiKit.button(Loc.t("Entdecken") + ("" if Game.free_mode() else Loc.f("   %s", UiKit.num(t.cost))), "boat", UiKit.YELLOW if Game.can_pay(t.cost) else UiKit.GREY, func() -> void:
			if Game.can_pay(t.cost):
				_go()
			else:
				Sfx.ui("error")
				hud.toast(Loc.f("Die Überfahrt kostet %s Münzen. Fleißig sparen!", UiKit.num(t.cost)), "money"), Vector2(330, 64), 24))
	b.add_child(UiKit.button("Schließen", "", UiKit.PAPER, hud.saves.close, Vector2(170, 64), 20))


func _go() -> void:
	if hud.rig.mode != CamRig.ORBIT:
		hud.leave_special()
	if not Game.travel(_pick):
		hud.toast("Die Überfahrt hat nicht geklappt.", "sad")
		return
	Sfx.ui("horn")
	hud.saves.close()
	hud._dark.color.a = 0.0
	var tw := hud.create_tween()
	tw.tween_property(hud._dark, "color:a", 1.0, 0.7)
	tw.tween_callback(sail.emit)


## Erste Ankunft auf einer neuen Insel.
func arrive() -> void:
	Game.away.erase("")
	var t: Dictionary = Isles.T[Game.isle]
	var v := hud.saves.page(Loc.f("Willkommen auf der %s!", t.name), 600)
	var i := UiKit.pic(Catalog.icon(t.icon), 120)
	i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(i)
	hud.saves.note(v, t.rule, 23)
	if not Game.away.is_empty():
		hud.saves.note(v, "Dein alter Park wartet auf dich und schickt jeden Tag Münzen. Über die Weltkarte im Menü kommst du immer zurück.", 19)
	v.add_child(UiKit.button("Los geht's!", "play", UiKit.GREEN, func() -> void:
		hud.saves.close()
		if not Game.free_mode():
			hud.say(Game.missions()[Game.mission].tip), Vector2(400, 72), 27))
	Sfx.ui("fanfare")
