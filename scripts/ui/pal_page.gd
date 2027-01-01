class_name PalPage
extends RefCounted
## Zwei Seiten im Heft: das Sammelalbum und die Preiswand.

var hud: Hud
var _side: VBoxContainer
var _cells := {}


func _init(h: Hud) -> void:
	hud = h


func _slim() -> bool:
	return hud.root.size.x < 900.0


func album(v: VBoxContainer) -> void:
	var slim := _slim()
	var h := hud.root.size.y - (190.0 if not slim else 420.0)
	h = minf(h, 470.0) if not slim else h
	var r: BoxContainer = UiKit.row(14) if not slim else UiKit.col(8)
	v.add_child(r)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size = Vector2(minf(742.0, hud.root.size.x - 64.0), h if not slim else h - 250.0)
	_side = UiKit.col(6)
	_side.custom_minimum_size = Vector2(270, 0)
	_side.alignment = BoxContainer.ALIGNMENT_CENTER
	if slim:
		r.add_child(_side)
	r.add_child(sc)
	if not slim:
		r.add_child(_side)
	var list := UiKit.col(8)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(list)
	_cells.clear()
	var px := 88.0 if not slim else (hud.root.size.x - 110.0) / 6.0 - 6.0
	for s in 9:
		var ids := range(s * 6, mini(s * 6 + 6, Pals.count()))
		var full: bool = ids.all(func(i: int) -> bool: return Pals.have(i) > 0)
		var p := UiKit.panel(Color("ffedb8") if full else Color("ffffff"), 20, 8)
		list.add_child(p)
		var c := UiKit.col(4)
		p.add_child(c)
		var hr := UiKit.row(8)
		c.add_child(hr)
		if s < 8:
			hr.add_child(UiKit.pic(load("res://assets/thumbs/%s.png" % Pals.SETS[s][0]), 40))
		hr.add_child(UiKit.label(Loc.f("%s", Pals.SETS[s][1]) if s < 8 else "Geheimfiguren", 20, UiKit.INK, UiKit.bold))
		hr.add_child(UiKit.label(Loc.f("aus: %s", Catalog.item(Pals.SETS[s][0]).name) if s < 8 else "ganz selten in jeder Kapsel", 15, UiKit.SOFT))
		var n := 0
		for i: int in ids:
			n += 1 if Pals.have(i) > 0 else 0
		var sum := UiKit.label("%d / %d" % [n, ids.size()], 18, UiKit.PINK if full else UiKit.SOFT, UiKit.bold)
		sum.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sum.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		hr.add_child(sum)
		var g := UiKit.row(6)
		c.add_child(g)
		for i: int in ids:
			g.add_child(_cell(i, px))
	var fav := int(Pals.data().fav)
	var first := fav if fav >= 0 else -1
	if first < 0:
		for i in Pals.count():
			if Pals.have(i) > 0:
				first = i
				break
	_show(first)


func _cell(i: int, px: float) -> Control:
	var got := Pals.have(i) > 0
	var r := Pals.rarity(i)
	var b := Button.new()
	b.custom_minimum_size = Vector2(px, px)
	UiKit.style_button(b, Color(Pals.RARE[r][1]).lightened(0.62) if got else Color("f6e8cb"), 16, 4)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	var p := UiKit.pic(Pals.pic(i), px - 12.0)
	p.set_anchors_preset(Control.PRESET_FULL_RECT)
	p.offset_left = 5
	p.offset_right = -5
	p.offset_top = 3
	p.offset_bottom = -9
	p.modulate = Color.WHITE if got else Color(0.12, 0.08, 0.22, 0.32)
	b.add_child(p)
	if Pals.have(i) > 1:
		var l := UiKit.label("x%d" % Pals.have(i), 14, UiKit.INK, UiKit.bold)
		l.position = Vector2(px - 28, px - 30)
		b.add_child(l)
	b.pressed.connect(func() -> void:
		Sfx.ui("click")
		_show(i))
	_cells[i] = b
	return b


func _show(i: int) -> void:
	for k in _side.get_children():
		k.queue_free()
		_side.remove_child(k)
	var c := func(t: String, fs: int, col := UiKit.INK, f: Font = null) -> void:
		var l := UiKit.label(t, fs, col, f if f else UiKit.bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 260
		_side.add_child(l)
	c.call(Loc.f("%d von %d Figuren", [Pals.found(), Pals.count()]), 22, UiKit.PINK)
	if i < 0:
		c.call("Spiel an den Spielbuden! Für gute Runden gibt es Kapseln mit Sammelfiguren.", 19, UiKit.SOFT)
		return
	var r := Pals.rarity(i)
	if Pals.have(i) > 0:
		var pv := PalView.new(i, Vector2(210, 210) if not _slim() else Vector2(140, 140))
		pv.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_side.add_child(pv)
		c.call(Pals.title(i), 28)
		c.call(Pals.RARE[r][0], 19, Color(Pals.RARE[r][1]).darkened(0.12))
		var on := int(Pals.data().fav) == i
		var b := UiKit.button("Läuft mit dir mit" if on else "Soll mitlaufen", "ok" if on else "paw", UiKit.GREEN if on else UiKit.YELLOW, func() -> void:
			Pals.data().fav = -1 if on else i
			_show(i), Vector2(230, 54), 19)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_side.add_child(b)
	else:
		var p := UiKit.pic(Pals.pic(i), 170)
		p.modulate = Color(0.12, 0.08, 0.22, 0.4)
		p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_side.add_child(p)
		c.call("???", 28)
		c.call(Pals.RARE[r][0], 19, Color(Pals.RARE[r][1]).darkened(0.12))
		c.call(Loc.f("Steckt in Kapseln von: %s", Catalog.item(Pals.SETS[i / 6][0]).name) if i < 48 else "Ganz selten in blauen und goldenen Kapseln.", 17, UiKit.SOFT)


# --- Preiswand ---------------------------------------------------------------------------------

func wall(v: VBoxContainer) -> void:
	var top := UiKit.row(10)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(top)
	top.add_child(UiKit.icon("ticket", 44))
	top.add_child(UiKit.label(Loc.f("%s Lose", UiKit.num(int(Pals.data().t))), 30, UiKit.PINK, UiKit.bold))
	top.add_child(UiKit.label("Lose gewinnst du an den Spielbuden.", 18, UiKit.SOFT))
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var g := GridContainer.new()
	g.columns = 7 if not _slim() else maxi(2, int((hud.root.size.x - 60.0) / 152.0))
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	sc.add_child(g)
	for id: String in Pals.WALL:
		var e: Array = Pals.WALL[id]
		var can: bool = int(Pals.data().t) >= int(e[1])
		var b := Button.new()
		b.custom_minimum_size = Vector2(142, 176)
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		UiKit.style_button(b, Color("ffffff") if can else Color("f9efd6"), 20, 5)
		var c := UiKit.col(0)
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.offset_top = 6
		c.offset_bottom = -10
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		b.add_child(c)
		var p: Control
		if id.begins_with("cap"):
			p = Cap.new()
			(p as Cap).tier = int(id.right(1))
			p.custom_minimum_size = Vector2(88, 88)
		elif id == "party":
			p = UiKit.icon("party", 80)
		else:
			p = UiKit.pic(load("res://assets/thumbs/%s.png" % e[2]), 92)
		p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(p)
		var n := UiKit.label(e[0], 15, UiKit.INK, UiKit.bold)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(n)
		var r := UiKit.row(4)
		r.alignment = BoxContainer.ALIGNMENT_CENTER
		c.add_child(r)
		r.add_child(UiKit.icon("ticket", 24))
		r.add_child(UiKit.label(str(e[1]), 19, UiKit.INK if can else Color("c4322a"), UiKit.bold))
		b.pressed.connect(_buy.bind(id))
		g.add_child(b)
	sc.custom_minimum_size = Vector2(0, minf(g.get_combined_minimum_size().y, hud.root.size.y - 330.0))
	var o := UiKit.label(Loc.f("Chancen in der grauen, blauen und goldenen Kapsel:  selten %d, %d, %d %%   super selten %s, %s, %s %%   ultra selten %s, %s, %s %%", [Pals.ODDS[0][1], Pals.ODDS[1][1], Pals.ODDS[2][1], _pc(0, 2), _pc(1, 2), _pc(2, 2), _pc(0, 3), _pc(1, 3), _pc(2, 3)]), 15, UiKit.SOFT)
	o.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	o.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(o)


func _pc(t: int, r: int) -> String:
	return ("%.1f" % Pals.ODDS[t][r]).replace(".0", "").replace(".", Loc.point())


func _buy(id: String) -> void:
	if not Pals.buy(id):
		Sfx.ui("error")
		if int(Pals.data().t) < int(Pals.WALL[id][1]):
			hud.toast(Loc.f("Dafür fehlen dir noch %d Lose.", (int(Pals.WALL[id][1]) - int(Pals.data().t))), "ticket")
		return
	Sfx.ui("star")
	var me: PlayerGuest = hud.park.crowd.player
	if me and Catalog.THINGS.has(id) and Game.bag_take(id):
		me.receive(id)          # gleich in die Hand oder auf den Kopf, wenn dort Platz ist
	if id.begins_with("cap"):
		var g := StallGame.new()
		g.unwrap(int(id.right(1)))
		hud.root.add_child(g)
		g.tree_exited.connect(func() -> void:
			if hud._book:
				hud.open_book("wall"))
		return
	if id == "party":
		var p := hud.rig.player.pos if hud.rig.player else Vector3(0, 0, 20)
		Fx.fireworks(hud.park, 14, p + Vector3(0, 0, -6))
		hud.toast("Schau in den Himmel!", "party")
	else:
		hud.toast(Loc.f("%s ist im Rucksack.", Catalog.THINGS[id].name), "backpack")
	hud.open_book("wall")


class Cap extends Control:
	var tier := 0

	func _draw() -> void:
		var c := Color(Pals.CAPS[tier][1])
		var p := size * 0.5
		var r := minf(size.x, size.y) * 0.42
		var up := PackedVector2Array()
		var low := PackedVector2Array()
		for i in 25:
			var a := PI * i / 24.0
			up.push_back(p + Vector2(cos(a), -sin(a)) * r)
			low.push_back(p + Vector2(cos(a), sin(a)) * r)
		draw_colored_polygon(low, c)
		draw_colored_polygon(up, c.lightened(0.62))
		draw_line(p + Vector2(-r, 0), p + Vector2(r, 0), c.darkened(0.3), 4.0, true)
		draw_circle(p + Vector2(-r * 0.35, -r * 0.42), r * 0.16, Color(1, 1, 1, 0.9), true, -1.0, true)
