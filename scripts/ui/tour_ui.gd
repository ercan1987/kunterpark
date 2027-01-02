class_name TourUi
extends RefCounted
## Reisekarte, Aufgabe im Reisepark, Sterne und Andenken. Dazu die Geschenkkarten vom Park-Rang.

var hud: Hud
var land := ""


func _init(h: Hud) -> void:
	hud = h


static func star_row(n: int, size := 30, of := 3) -> HBoxContainer:
	var r := UiKit.row(3)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in of:
		var s := UiKit.icon("star", size)
		s.modulate = Color.WHITE if i < n else Color(0.35, 0.25, 0.3, 0.25)
		r.add_child(s)
	return r


# --- Reisekarte ---------------------------------------------------------------------------------------

func open(pick := "") -> void:
	hud.close_tray()
	var wide := hud.root.size.x > 900.0
	if pick != "":
		land = pick
	if land == "":
		land = "home"
		for l: String in Isles.LIST:
			if Tour.open_land(l) and Tour.STOPS.any(func(s: Dictionary) -> bool: return s.land == l and Tour.got(s.id) == 0):
				land = l
				break
	var w := 940.0 if wide else 640.0
	var v := hud.saves.page("Theos Weltreise", w)
	w = v.custom_minimum_size.x
	var head := UiKit.row(12)
	v.add_child(head)
	var hello := UiKit.label("Kleine Parks auf der ganzen Welt brauchen dich. Jeder hat eine andere Aufgabe!", 19, UiKit.SOFT)
	hello.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hello.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(hello)
	head.add_child(UiKit.icon("star", 34))
	head.add_child(UiKit.label(Loc.f("%d von %d", [Tour.total(), Tour.STOPS.size() * 3]), 24, UiKit.INK, UiKit.bold))
	var old := Tour.saved()
	if not old.is_empty() and Tour.now.is_empty():
		var s := Tour.stop(str(old.stop))
		v.add_child(UiKit.button(Loc.f("Weiterspielen: %s", s.name), "play", UiKit.GREEN, func() -> void: hud.wants_new.emit({"tour": s.id, "isle": s.land, "again": true}), Vector2(w, 60), 23))
	v.add_child(_daily(w))
	var tabs := HFlowContainer.new()
	tabs.add_theme_constant_override("h_separation", 6)
	tabs.add_theme_constant_override("v_separation", 6)
	tabs.alignment = FlowContainer.ALIGNMENT_CENTER
	v.add_child(tabs)
	for l: String in Isles.LIST:
		var on := Tour.open_land(l)
		var sum := 0
		for s: Dictionary in Tour.STOPS:
			sum += Tour.got(s.id) if s.land == l else 0
		var b := UiKit.button("%d/12" % sum if on else Loc.f("ab %d", Tour.NEED[l]), str(Isles.T[l].icon) if on else "lock", UiKit.YELLOW if l == land else UiKit.PAPER if on else UiKit.GREY, func() -> void: open(l), Vector2((w - 6.0 * Tour.NEED.size()) / Tour.NEED.size() if wide else 116.0, 54), 18, Isles.T[l].name)
		tabs.add_child(b)
	var g := GridContainer.new()
	g.columns = 4 if wide else 2
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(g)
	for s: Dictionary in Tour.STOPS:
		if s.land == land:
			g.add_child(_card(s, Vector2((w - 10.0 * (g.columns - 1)) / g.columns, 250 if wide else 226)))


func _daily(w: float) -> Button:
	var s := Tour.daily()
	var n := Tour.daily_stars()
	var b := UiKit.button("", "", UiKit.PLUM, func() -> void: show(s), Vector2(w, 74), 20)
	var r := UiKit.row(12)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.offset_left = 16
	r.offset_right = -16
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(r)
	r.add_child(UiKit.icon("calendar", 42, UiKit.GOLD))
	var v := UiKit.col(0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(v)
	v.add_child(UiKit.label("Park des Tages", 23, UiKit.CREAM, UiKit.bold))
	var t := UiKit.label(Loc.f("%s %s", [Tour.text_of(s, mini(n, 2)), s.twist]), 16, UiKit.CREAM)
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	UiKit.fit(t)
	t.clip_text = true
	v.add_child(t)
	if Tour.day_stamps() > 0:
		r.add_child(UiKit.icon("stamp", 28, UiKit.GOLD))
		r.add_child(UiKit.label(str(Tour.day_stamps()), 22, UiKit.CREAM, UiKit.bold))
	r.add_child(star_row(n, 30))
	return b


func _card(s: Dictionary, size: Vector2) -> Button:
	var on := Tour.open_land(s.land)
	var n := Tour.got(s.id)
	var b := UiKit.button("", "", UiKit.PAPER if on else UiKit.GREY, func() -> void:
		if on:
			show(s)
		else:
			Sfx.ui("error")
			hud.toast(Loc.f("Dieses Land öffnet sich ab %d Reisesternen.", Tour.NEED[s.land]), "lock"), size, 20)
	var v := UiKit.col(3)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 10
	v.offset_right = -10
	v.offset_top = 8
	v.offset_bottom = -10
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var p := UiKit.pic(Catalog.pic(s.gift), 104 if size.y > 240 else 84)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.modulate = Color.WHITE if n > 0 else Color(0.3, 0.18, 0.22, 0.4)
	v.add_child(p)
	for e: Array in [[s.name, 20, UiKit.INK, UiKit.bold], [Tour.text_of(s, mini(n, 2)), 15, UiKit.SOFT, null]]:
		var l := UiKit.label(e[0], e[1], e[2], e[3])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
	v.add_child(star_row(n, 28))
	return b


## Eine Station genauer ansehen und hinreisen.
func show(s: Dictionary) -> void:
	var day := str(s.id).begins_with("tag")
	var n := Tour.daily_stars() if day else Tour.got(s.id)
	var v := hud.saves.page(s.name, 560)
	var r := UiKit.row(16)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	var p := UiKit.pic(Catalog.pic(s.gift) if s.has("gift") else Catalog.icon(Isles.T[s.land].icon), 130)
	r.add_child(p)
	var c := UiKit.col(6)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_child(c)
	var say := UiKit.label(s.say, 20, UiKit.INK)
	say.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	say.custom_minimum_size.x = 380
	c.add_child(say)
	if s.has("gift"):
		var g := UiKit.label(Loc.f("Andenken: %s" if n > 0 else "Zu gewinnen: %s", Catalog.item(s.gift).name), 17, UiKit.SOFT, UiKit.bold)
		c.add_child(g)
	for i in 3:
		var l := UiKit.row(12)
		v.add_child(l)
		l.add_child(star_row(i + 1, 26))
		var t := UiKit.label(Tour.text_of(s, i), 20, UiKit.INK if n <= i else UiKit.SOFT)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.add_child(t)
		if n > i:
			l.add_child(UiKit.icon("ok", 28))
	if day:
		hud._line(v, "calendar", Loc.f("Besonderheit heute: %s", str(s.twist)))
		hud.saves.note(v, "Alle Kinder haben heute denselben Park. Morgen gibt es einen neuen.", 17)
	v.add_child(UiKit.button("Los geht die Reise!" if n == 0 else "Noch einmal hin", "ship", UiKit.GREEN, func() -> void: go(s), Vector2(560, 72), 27))
	v.add_child(UiKit.button("Zurück", "", UiKit.PAPER, func() -> void: open(), Vector2(560, 52), 20))


func go(s: Dictionary) -> void:
	if Game.mode != "tour" and hud.playing():
		Game.save_game()
	Tour.drop()
	Sfx.ui("horn")
	hud.wants_new.emit({"tour": s.id, "isle": s.land})


# --- Im Reisepark -------------------------------------------------------------------------------------------

func arrive() -> void:
	(hud._stars.get_parent().get_parent() as Control).visible = false      # die Aufgabensterne gehören zum eigenen Park
	hud.park.tour.star.connect(_star)
	hud._refresh_mission()
	hud._refresh_day()
	if hud.park.tour.stars == 0:
		hud.say(str(Tour.now.say))


func _star(n: int) -> void:
	hud._refresh_day()
	hud._refresh_mission()
	Fx.fireworks(hud.park, 3 + n * 2, hud.rig.focus + Vector3(0, 4, 0))
	Sfx.ui("fanfare")
	if n < 3:
		_cheer(n)
		hud.days.note("tour", "Stern geschafft! Weiter?", "ship", UiKit.GREEN, status)
	else:
		hud.days.drop("tour")
		status()


func _cheer(n: int) -> void:
	var p := UiKit.panel(UiKit.YELLOW, 34, 22)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := UiKit.col(6)
	p.add_child(v)
	v.add_child(star_row(n, 80))
	if n == 1 and Tour.now.has("gift"):
		var i := UiKit.pic(Catalog.pic(Tour.now.gift), 130)
		i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(i)
	for e: Array in [["Geschafft!", 42], [Loc.f("Dein Andenken: %s", Catalog.item(Tour.now.gift).name) if n == 1 and Tour.now.has("gift") else Loc.f("Der %d. Stern gehört dir!", n), 21]]:
		var l := UiKit.label(e[0], e[1], UiKit.INK, UiKit.bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	hud.root.add_child(p)
	UiKit.bounce.call_deferred(p)
	var tw := p.create_tween()
	tw.tween_interval(3.4)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)


## Wie weit bin ich hier, und wie komme ich weiter?
func status() -> void:
	hud.close_tray()
	var t: Tour = hud.park.tour
	var v := hud.saves.page("Alles geschafft!" if t.stars == 3 else str(Tour.now.name), 520)
	v.add_child(star_row(t.stars, 74))
	for i in 3:
		var l := UiKit.row(12)
		v.add_child(l)
		l.add_child(UiKit.icon("ok" if t.stars > i else "star", 28))
		var x := UiKit.label(Tour.text_of(Tour.now, i), 20, UiKit.SOFT if t.stars > i else UiKit.INK)
		x.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.add_child(x)
	if t.stars < 3:
		hud._line(v, "chart", Loc.f("Bis jetzt: %s von %s", [UiKit.num(int(t.count())), UiKit.num(t.goal())]))
	elif Tour.now.has("gift"):
		hud.saves.note(v, Loc.f("„%s“ wartet im Baumenü von deinem eigenen Park, bei Deko unter Reiseandenken.", Catalog.item(Tour.now.gift).name), 18)
	if t.stars > 0:
		v.add_child(UiKit.button("Weiterreisen", "ship", UiKit.GREEN, func() -> void:
			hud.saves.close()
			open(""), Vector2(520, 66), 25))
	v.add_child(UiKit.button("Hierbleiben", "play", UiKit.PAPER if t.stars > 0 else UiKit.GREEN, hud.saves.close, Vector2(520, 58), 21))
	v.add_child(UiKit.button("Zurück zu meinem Park" if not Saves.read().is_empty() else "Zum Hauptmenü", "home", UiKit.PAPER, home, Vector2(520, 58), 21))


func home() -> void:
	Game.save_game()
	if Saves.read().is_empty():
		hud.wants_menu.emit()
	else:
		hud.wants_load.emit()


# --- Park-Rang ------------------------------------------------------------------------------------------------

func setup_rank() -> void:
	var r: Rank = hud.park.rank
	r.full.connect(func() -> void:
		Sfx.ui("tada")
		remind())
	r.grown.connect(hud._refresh_rank)
	hud._refresh_rank()
	remind()


## Ein Geschenk wartet: Hinweis am festen Platz oben rechts.
func remind() -> void:
	var r: Rank = hud.park.rank
	if r.gifts > 0 and r.on():
		hud.days.note("rank", "Geschenk! Such dir eine Karte aus." if r.gifts == 1 else Loc.f("%d Geschenke warten auf dich!", r.gifts), "gift", UiKit.YELLOW, cards)
	else:
		hud.days.drop("rank")


func cards() -> void:
	var r: Rank = hud.park.rank
	if r.gifts <= 0:
		rank()
		return
	hud.close_tray()
	var wide := hud.root.size.x > 900.0
	var gold := r.golden()
	var v := hud.saves.page("Goldenes Geschenk!" if gold else "Dein Geschenk", 900 if wide else 640)
	var w: float = v.custom_minimum_size.x
	hud.saves.note(v, Loc.f("Such dir eine Karte aus. Sie wirkt für immer%s.", (" und zählt doppelt" if gold else "")), 20)
	var g: BoxContainer = UiKit.row(12) if wide else UiKit.col(10)
	v.add_child(g)
	for k: String in r.three():
		g.add_child(_gift(k, r, Vector2((w - 24.0) / 3.0, 330) if wide else Vector2(w, 170), wide, gold))


func _gift(k: String, r: Rank, size: Vector2, tall: bool, gold: bool) -> Button:
	var c: Array = Rank.CARDS[k]
	var b := UiKit.button("", "", UiKit.YELLOW if gold else UiKit.PAPER, func() -> void:
		r.take(k)
		Sfx.ui("star")
		hud.saves.close()
		remind()
		hud.toast(Loc.f("%s: %s", [c[0], Loc.f(c[2], UiKit.num(r.coins())) if k == "rain" else r.text(k, int(r.cards[k]))]), c[1], 5.0), size, 20)
	var v: BoxContainer = UiKit.col(8) if tall else UiKit.row(14)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 14
	v.offset_right = -14
	v.offset_top = 12
	v.offset_bottom = -14
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var p := UiKit.pic(Catalog.pic(Rank.PIC[k]), 150 if tall else 116)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_child(p)
	var t := UiKit.col(4)
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(t)
	var have := int(r.cards.get(k, 0))
	var then := mini(Rank.MOST, have + (2 if gold else 1))
	for e: Array in [[c[0], 25, UiKit.INK, UiKit.bold], [r.text(k, then), 18, UiKit.INK, null]]:
		var l := UiKit.label(e[0], e[1], e[2], e[3])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.add_child(l)
	if k != "rain":
		t.add_child(star_row(then, 22, Rank.MOST))
	return b


## Alle Karten, die schon wirken, und wie weit es bis zur nächsten ist.
func rank() -> void:
	hud.close_tray()
	var r: Rank = hud.park.rank
	var v := hud.saves.page(Loc.f("Rang %d: %s", [r.level, r.title()]), 640)
	var b := UiKit.bar(r.points / r.need(), UiKit.YELLOW, 600, 24)
	v.add_child(b)
	hud.saves.note(v, "Alles füllt diesen Balken: Neues bauen, Aufgaben, Medaillen, selbst mitmachen und gute Laune. Ist er voll, bekommst du ein Geschenk.", 18)
	if r.gifts > 0:
		v.add_child(UiKit.button("Geschenk auspacken", "gift", UiKit.GREEN, cards, Vector2(600, 62), 24))
	if r.cards.is_empty():
		hud.saves.note(v, "Noch hast du keine Karten.", 19)
	var l := UiKit.col(6)
	for k: String in r.cards:
		var x := UiKit.row(12)
		x.add_child(UiKit.pic(Catalog.pic(Rank.PIC[k]), 46))
		var t := UiKit.label(Loc.f("%s: %s", [Rank.CARDS[k][0], r.text(k, r.cards[k])]), 18)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		x.add_child(t)
		x.add_child(star_row(r.cards[k], 18, Rank.MOST))
		l.add_child(x)
	l.custom_minimum_size.x = 600
	v.add_child(UiKit.scroll(l, 330.0))
	v.add_child(UiKit.button("Zurück", "", UiKit.PAPER, hud.saves.close, Vector2(600, 52), 20))
