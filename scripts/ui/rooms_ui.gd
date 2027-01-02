class_name RoomsUi
extends RefCounted
## Zimmer von Spukvilla und Lachhaus aussuchen: Reihenfolge ändern, umgestalten, anbauen, Probefahrt.

var hud: Hud
var _pick := 0
var _choose := ""                  ## "" Übersicht, "add" oder "swap": gerade wird ein Zimmer ausgesucht


func _init(h: Hud) -> void:
	hud = h


func open(r: HouseRide, pick := 0, choose := "") -> void:
	_pick = clampi(pick, 0, r.rooms.size() - 1)
	_choose = choose
	var wide := hud.root.size.x > 900.0
	var v := hud.saves.page(Loc.f("Zimmer: %s", r.title()), 940 if wide else 640)
	if choose != "":
		_shop(v, r, wide)
	else:
		_plan(v, r, wide)


## Bild eines Zimmers mit Namen, als Knopf.
func _card(id: String, big: float, on: bool, cb: Callable, no := 0) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(big, big * 0.5625 + 38.0)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	UiKit.style_button(b, UiKit.YELLOW if on else UiKit.PAPER, 18, 5)
	var k := UiKit.col(0)
	k.set_anchors_preset(Control.PRESET_FULL_RECT)
	k.offset_left = 6
	k.offset_right = -6
	k.offset_top = 6
	k.offset_bottom = -8
	b.add_child(k)
	var t := TextureRect.new()
	t.texture = load("res://assets/thumbs/room_%s.png" % id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.size_flags_vertical = Control.SIZE_EXPAND_FILL
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.add_child(t)
	var l := UiKit.label(("%d. " % no if no > 0 else "") + str(HouseRooms.LIST[id].name), 15, UiKit.INK, UiKit.bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	k.add_child(l)
	b.pressed.connect(func() -> void:
		Sfx.ui("click")
		cb.call())
	return b


func _grid(wide: bool) -> GridContainer:
	var g := GridContainer.new()
	g.columns = 5 if wide else 3
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 12)
	return g


func _plan(v: VBoxContainer, r: HouseRide, wide: bool) -> void:
	hud.saves.note(v, "Diese Zimmer erlebst du der Reihe nach, wenn du selbst mitkommst. Tipp eins an, um es zu ändern." , 17)
	var g := _grid(wide)
	var big := 172.0 if wide else 196.0
	for i in r.rooms.size():
		g.add_child(_card(r.rooms[i], big, i == _pick, open.bind(r, i), i + 1))
	if r.rooms.size() < HouseRooms.MOST:
		var price := r.room_price()
		g.add_child(UiKit.button(Loc.f("Anbauen\n%s", UiKit.num(price)), "", UiKit.GREEN, func() -> void:
			if not Game.can_pay(price):
				hud.toast(Loc.f("Ein Zimmer mehr kostet %s Münzen.", UiKit.num(price)), "money")
				Sfx.ui("error")
				return
			open(r, _pick, "add"), Vector2(big, big * 0.5625 + 38.0), 21))
	v.add_child(UiKit.scroll(g, hud.root.size.y - (330.0 if wide else 480.0)))
	var id: String = r.rooms[_pick]
	hud.saves.note(v, Loc.f("%s: %s", [HouseRooms.LIST[id].name, HouseRooms.LIST[id].text]), 18)
	var t := UiKit.row(10)
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(t)
	var shift := func(d: int) -> void:
		var l := r.rooms.duplicate()
		var to := clampi(_pick + d, 0, l.size() - 1)
		var x: String = l[_pick]
		l[_pick] = l[to]
		l[to] = x
		r.set_rooms(l)
		open(r, to)
	var back := UiKit.button("Früher", "", UiKit.PAPER, shift.bind(-1), Vector2(112, 54), 19)
	back.disabled = _pick == 0
	t.add_child(back)
	var on := UiKit.button("Später", "", UiKit.PAPER, shift.bind(1), Vector2(112, 54), 19)
	on.disabled = _pick == r.rooms.size() - 1
	t.add_child(on)
	t.add_child(UiKit.button(Loc.f("Umgestalten  %s", UiKit.num(HouseRooms.SWAP)), "brush", UiKit.ORANGE, func() -> void:
		if not Game.can_pay(HouseRooms.SWAP):
			hud.toast(Loc.f("Umgestalten kostet %s Münzen.", UiKit.num(HouseRooms.SWAP)), "money")
			Sfx.ui("error")
			return
		open(r, _pick, "swap"), Vector2(262, 54), 19))
	var f := UiKit.row(10)
	f.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(f)
	f.add_child(UiKit.button("Selbst erleben!", "ride", UiKit.PINK, func() -> void:
		hud.saves.close()
		hud._enter_ride(r), Vector2(250, 60), 22))
	f.add_child(UiKit.button("Fertig", "", UiKit.GREEN, hud.saves.close, Vector2(180, 60), 22))


func _shop(v: VBoxContainer, r: HouseRide, wide: bool) -> void:
	hud.saves.note(v, "Welches Zimmer soll es sein? Jedes darf auch zweimal vorkommen.", 17)
	var g := _grid(wide)
	var big := 172.0 if wide else 196.0
	for id: String in HouseRooms.of(r.kind()):
		var b := _card(id, big, id in r.rooms, func() -> void: _take(r, id))
		b.tooltip_text = HouseRooms.LIST[id].text
		g.add_child(b)
	v.add_child(UiKit.scroll(g, hud.root.size.y - (230.0 if wide else 340.0)))
	hud.saves.note(v, "Gelb: Das Zimmer gibt es bei dir schon.", 16)
	var f := UiKit.row(10)
	f.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(f)
	f.add_child(UiKit.button("Zurück", "", UiKit.PAPER, open.bind(r, _pick), Vector2(180, 54), 20))


func _take(r: HouseRide, id: String) -> void:
	var l := r.rooms.duplicate()
	var price := r.room_price() if _choose == "add" else HouseRooms.SWAP
	if _choose == "add" and l.size() >= HouseRooms.MOST or not Game.can_pay(price):
		return
	Game.pay(price)
	if _choose == "add":
		l.push_back(id)
		_pick = l.size() - 1
	else:
		l[_pick] = id
	r.set_rooms(l)
	Sfx.ui("fixed")
	hud.toast(Loc.f("%s ist fertig!", HouseRooms.LIST[id].name), "hammer")
	Game.save_game()
	open(r, _pick)
