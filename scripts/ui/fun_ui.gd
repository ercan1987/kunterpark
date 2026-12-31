class_name FunUi
extends RefCounted
## „Erleben“: alles, was Spaß macht und nicht gebaut wird.

var hud: Hud


func _init(h: Hud) -> void:
	hud = h


func open() -> void:
	hud.close_tray()
	hud.show_building(null)
	if hud.meet.building():
		hud.meet.open()
		return
	var wide := hud.root.size.x > 900.0
	var v := hud.saves.page("Erleben", 760 if wide else 640)
	var go := func(cb: Callable) -> Callable: return func() -> void:
		hud.saves.close()
		cb.call()
	var w := 760.0 if wide else 640.0
	var big := UiKit.row(12)
	v.add_child(big)
	big.add_child(UiKit.tile("Park selbst besuchen", "Laufen, fahren, naschen, spielen", "walk", UiKit.PINK, go.call(hud._enter_walk), Vector2((w - 12.0) * 0.5, 132)))
	if Game.mode == "tour":
		big.add_child(UiKit.tile("Theos Weltreise", "Aufgabe, Sterne und Reisekarte", "ship", UiKit.PLUM, go.call(hud.tour.status), Vector2((w - 12.0) * 0.5, 132)))
	elif Tale.active():
		big.add_child(UiKit.tile("Geschichte", hud.tale.line_now() if hud.tale.line_now() != "" else "Dein Geschichtenbuch", "letter", UiKit.PLUM, go.call(hud.tale.open_book), Vector2((w - 12.0) * 0.5, 132)))
	else:
		big.add_child(UiKit.tile("Weltkarte", "Reise in andere Länder", "map", UiKit.PLUM, go.call(hud.map.open), Vector2((w - 12.0) * 0.5, 132)))
	var g := GridContainer.new()
	g.columns = 4 if wide else 3
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	v.add_child(g)
	var s := Vector2((w - 12.0 * (g.columns - 1)) / g.columns, 118)
	var list := [["Feiern", "party", UiKit.ORANGE, hud.open_party], ["Weltkarte", "map", UiKit.BLUE, hud.map.open], ["Sammelalbum", "album", UiKit.GREEN, hud.open_park_book.bind("album")], ["Haustier", "heart", UiKit.PINK, hud.friends.open_egg],
		["Stammgäste", "mailbox", UiKit.BLUE, hud.open_park_book.bind("friends")], ["Parkliga", "medal", UiKit.GREEN, hud.open_park_book.bind("league")], ["Tagesziel", "calendar", UiKit.ORANGE, hud.open_day]]
	if Game.mode == "tour":
		list = [["Feiern", "party", UiKit.ORANGE, hud.open_party], ["Reisekarte", "map", UiKit.BLUE, hud.tour.open], ["Sammelalbum", "album", UiKit.GREEN, hud.open_park_book.bind("album")], ["Mein Park", "home", UiKit.PINK, hud.tour.home]]
	elif Game.mode != "visit":
		list.push_back(["Theos Weltreise", "ship", UiKit.PLUM, hud.tour.open])
		list.push_back(["Park-Rang", "level", UiKit.YELLOW, hud.tour.cards])
	if not Tale.active() and Game.mode != "tour":
		list.remove_at(1)
		list.push_back(["Park zeigen", "link", UiKit.BLUE, func() -> void: hud.friends.open_share(Game.to_dict())])
	if not Game.mode in ["visit", "tour"]:
		list.push_back(["Freunde treffen", "globe", UiKit.PLUM, hud.meet.open])
	for e: Array in list:
		g.add_child(UiKit.tile(e[0], "", e[1], e[2], go.call(e[3]), s))
