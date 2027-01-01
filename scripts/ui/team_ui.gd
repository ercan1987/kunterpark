class_name TeamUi
extends RefCounted
## Helfer aussuchen, kennenlernen und ausbilden. Dazu die Sparschwein-Bank.

const DOES := {"cleaner": "macht sauber", "mechanic": "repariert und hilft beim Umbau", "mascot": "tröstet Leute in der Schlange", "watch": "fängt Frechdachse und passt auf", "guard": "regelt den Verkehr vor dem Tor"}

var hud: Hud
var park: Park
var shown: Staff.Helper
var learn_btn: Button              ## erster „+1“-Knopf auf der Karte
var area_btn: Button               ## „Bereich“ auf der Karte
var pick_btn: Button               ## mittlerer Bewerber, darauf zeigt Theos Hand


func _init(h: Hud) -> void:
	hud = h


func _stars(v: Container, n: int, size := 20) -> void:
	var r := UiKit.row(1)
	for i in Staff.MOST:
		var ic := UiKit.icon("star", size)
		ic.modulate = Color.WHITE if i < n else Color(0.4, 0.35, 0.5, 0.2)
		r.add_child(ic)
	v.add_child(r)


func _face(type: String, size: int) -> TextureRect:
	return UiKit.pic(load("res://assets/thumbs/%s.png" % type), size)


# --- Einstellen --------------------------------------------------------------------------------

func open_hire(type: String) -> void:
	park = hud.park
	hud.close_tray()
	var d := Catalog.item(type)
	var wide := hud.root.size.x > 900.0
	var v := hud.saves.page(Loc.f("Wer wird dein neuer %s?", d.name), 860 if wide else 600)
	hud.saves.note(v, Loc.f("%s %s. Mehr Sterne heißt: besser, aber auch teurer.", [d.name, DOES[type]]), 18)
	var box: BoxContainer = UiKit.row(12) if wide else UiKit.col(8)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(box)
	var list := park.staff.applicants(type)
	for i in list.size():
		var a: Dictionary = list[i]
		var p := UiKit.panel(Color("ffffff"), 24, 12)
		box.add_child(p)
		var c: BoxContainer = UiKit.col(6) if wide else UiKit.row(14)
		c.custom_minimum_size.x = 244 if wide else 560
		p.add_child(c)
		var hd := UiKit.col(0)
		c.add_child(hd)
		var f := _face(type, 104 if wide else 74)
		f.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		hd.add_child(f)
		var n := UiKit.label(a.name, 22 if str(a.name).length() < 14 else 18, UiKit.INK, UiKit.bold)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n.custom_minimum_size.x = 150
		hd.add_child(n)
		var st := UiKit.col(3)
		st.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.add_child(st)
		for k: String in Staff.STAT:
			var r := UiKit.row(6)
			var l := UiKit.label(Staff.STAT[k][0], 17)
			l.custom_minimum_size.x = 88
			r.add_child(l)
			_stars(r, a[k])
			st.add_child(r)
		var cost := Staff.fee(a)
		var b := UiKit.button(UiKit.num(cost), "coin", UiKit.GREEN, func() -> void:
			if not Game.can_pay(cost):
				hud.saves.close()
				broke(cost)
				return
			if Isles.forbids(type) != "":
				hud.toast(Isles.forbids(type), "sad")
				return
			var h := park.staff.hire(type, false, a)
			hud.saves.close()
			Sfx.ui("star")
			hud.toast(Loc.f("%s ist jetzt im Team!", h.name), "party")
			show_helper(h), Vector2(150, 56), 22)
		if not wide:
			b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		c.add_child(b)
		if i == 0:
			pick_btn = b
	v.add_child(UiKit.button("Zurück", "", UiKit.PAPER, func() -> void:
		hud.saves.close()
		hud.open_tray("staff"), Vector2(220, 52), 20))


# --- Arbeitsbereich ----------------------------------------------------------------------------------

static func area_text(h: Staff.Helper) -> String:
	if not h.route.is_empty():
		return Loc.f("Route mit %d Stationen", h.route.size()) if h.route.size() > 1 else "Eine Station"
	return "Eigenes Feld" if h.zone.has_area() else "Ganzer Park"


## Von oben auf den Park schauen und den Bereich aufziehen.
func edit_area(h: Staff.Helper) -> void:
	hud.show_building(null)
	hud.close_tray()
	var rig := hud.rig
	rig.follow_helper = null
	rig.pitch = 1.12
	rig.dist = clampf(rig.dist, 62.0, 90.0)
	if h.zone.has_area():
		rig.focus = Park.pos_of(h.zone.get_center())
	elif not h.route.is_empty():
		rig.focus = Park.pos_of(h.route[0])
	else:
		rig.focus = Vector3(h.pos.x * 0.5, 0, minf(h.pos.z, 24.0) * 0.6 + 6.0)
	hud.tools.start_area(h)


func area_bar(bar: Container) -> void:
	var h := hud.tools.who
	var wide := hud.root.size.x > 900.0
	var posts := hud.tools.posts
	if wide:
		bar.add_child(hud._hint(h.name, "Tippe Stationen auf den Wegen an." if posts else "Ziehe ein Feld über die Wege." if Game.touch else "Maus gedrückt halten und ein Feld ziehen.", load("res://assets/thumbs/%s.png" % h.type)))
	bar.add_child(UiKit.button("Feld", "ruler", UiKit.YELLOW if not posts else UiKit.PAPER, hud.tools.area_mode.bind(false), Vector2(126, 76), 20))
	bar.add_child(UiKit.button("Route", "path", UiKit.YELLOW if posts else UiKit.PAPER, hud.tools.area_mode.bind(true), Vector2(132, 76), 20))
	if not h.turf.is_empty():
		bar.add_child(UiKit.button("Überall", "island", UiKit.PAPER, func() -> void:
			hud.park.staff.set_zone(h, Rect2i())
			Sfx.ui("pop")
			hud._on_tool(), Vector2(142, 76), 20, Loc.f("%s kümmert sich wieder um den ganzen Park", h.name)))
	bar.add_child(UiKit.button("Fertig", "ok", UiKit.GREEN, func() -> void:
		hud.tools.set_tool(BuildTools.NONE)
		hud.toast(Loc.f("%s: %s", [h.name, area_text(h)]), "ok")
		show_helper(h), Vector2(134, 76), 20))


# --- Übersicht -----------------------------------------------------------------------------------

func open_list() -> void:
	open("list")


const TABS := [["list", "Mein Team", "people"], ["hire", "Einstellen", "plus"], ["watch", "Kameras", "camera"], ["house", "Häuser", "home"]]
var tab := ""
var cards := {}                    ## Beruf oder Bauteil -> Karte
var _tab_btn := {}


## „Team“: alle, die helfen, an einem Ort.
func open(t: String) -> void:
	if hud.guest_only():
		return
	park = hud.park
	hud.close_tray()
	hud.show_building(null)
	tab = t
	cards.clear()
	_tab_btn.clear()
	var wide := hud.root.size.x > 900.0
	var v := hud.saves.page("Team", 900 if wide else 640)
	var r := UiKit.row(8)
	v.add_child(r)
	for e: Array in TABS:
		var b := UiKit.button(e[1], e[2], UiKit.PINK if e[0] == t else UiKit.PAPER, open.bind(e[0]), Vector2(0, 50), 18 if wide else 16)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(b)
		_tab_btn[e[0]] = b
	var c := UiKit.col(10)
	c.custom_minimum_size.y = 430.0 if wide else 720.0
	v.add_child(c)
	match t:
		"list": _list(c, wide)
		"hire": _shelf(c, Catalog.ids("staff"), "Wen brauchst du? Tippe jemanden an, dann stellen sich drei Bewerber vor.")
		"watch":
			_shelf(c, ["cam"], "Kameras helfen den Wachis, Frechdachse zu finden.")
			if not park.cams.list.is_empty():
				c.add_child(UiKit.button(Loc.f("Kamerabilder ansehen  (%d)", park.cams.list.size()), "tv", UiKit.BLUE, func() -> void:
					hud.saves.close()
					Sfx.ui("camera", 0.7)
					hud.watch.open(0), Vector2(360, 60), 21))
		"house": _shelf(c, Catalog.ids("crew") + Catalog.ids("lab"), "Hier ruht sich dein Team aus, geht zur Schule und erfindet Neues.")


## Karten nebeneinander: Berufe und die Häuser fürs Team.
func _shelf(v: VBoxContainer, ids: Array, text: String) -> void:
	hud.saves.note(v, text, 18)
	var g := HFlowContainer.new()
	g.alignment = FlowContainer.ALIGNMENT_CENTER
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	v.add_child(g)
	for id: String in ids:
		if Isles.forbids(id) != "":
			continue
		var d := Catalog.item(id)
		var free := Game.is_unlocked(id)
		var b := BuildUi._blank(UiKit.PAPER if free else Color("efe0c0"))
		b.custom_minimum_size = Vector2(276, 160)
		var r := UiKit.row(10)
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.offset_left = 10
		r.offset_right = -10
		r.offset_bottom = -6
		b.add_child(r)
		var p := UiKit.pic(Catalog.pic(id), 96)
		p.modulate = Color.WHITE if free else Color(0.3, 0.18, 0.22, 0.42)
		r.add_child(p)
		var c := UiKit.col(2)
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(c)
		var nm := UiKit.label(d.name, 21 if str(d.name).length() < 12 else 17, UiKit.INK, UiKit.bold)
		nm.clip_text = true
		UiKit.fit(nm)
		c.add_child(nm)
		var l := UiKit.label(str(DOES.get(id, d.get("text", ""))), 14, UiKit.SOFT)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.max_lines_visible = 3
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		UiKit.fit(l)
		l.custom_minimum_size.x = 130
		c.add_child(l)
		var n := park.staff.count(id) if d.cat == "staff" else hud.built(id)
		if not free:
			c.add_child(UiKit.label(Loc.f("ab %d Sternen", int(d.stars)), 16, UiKit.BAD, UiKit.heavy))
		elif d.cat == "staff":
			c.add_child(UiKit.label(Loc.f("%d im Team", n) if n > 0 else "noch niemand", 16, UiKit.GREEN if n > 0 else UiKit.BAD, UiKit.heavy))
		else:
			c.add_child(UiKit.label(Loc.f("%s Münzen%s", [UiKit.num(int(d.cost)), Loc.f(", %d gebaut", n) if n > 0 else ""]), 16, UiKit.INK, UiKit.heavy))
		b.pressed.connect(func() -> void:
			Sfx.ui("click")
			hud.saves.close()
			hud._pick_card(id))
		g.add_child(b)
		cards[id] = b


## Wohin die Hand zeigen soll, um jemanden einzustellen oder ein Haus fürs Team zu bauen.
func aim(id: String) -> Control:
	if not is_instance_valid(hud.saves._page) or _tab_btn.is_empty() or not is_instance_valid(_tab_btn.list):
		return hud._main.staff
	var t := {"staff": "hire", "crew": "house", "lab": "house"}.get(Catalog.item(id).cat, "hire") as String
	return cards.get(id) if tab == t else _tab_btn[t]


func _list(v: VBoxContainer, wide: bool) -> void:
	if park.staff.list.is_empty():
		hud.saves.note(v, "Noch hilft dir niemand. Such dir jemanden aus!", 21)
	else:
		hud.saves.note(v, Loc.f("Löhne: %s Münzen am Tag. Tippe jemanden an, dann kann er etwas lernen.", UiKit.num(int(park.staff.wages() * Director.DAY / 60.0))), 18)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(sc)
	var g := GridContainer.new()
	g.columns = 2 if wide else 1
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 8)
	sc.add_child(g)
	for h in park.staff.list:
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 88 if not h.turf.is_empty() and h.type != "guard" else 74)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		UiKit.style_button(b, Color("ffffff"), 20, 6)
		var r := UiKit.row(10)
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.offset_left = 10
		r.offset_right = -12
		r.offset_bottom = -6
		b.add_child(r)
		r.add_child(_face(h.type, 60))
		var c := UiKit.col(0)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		r.add_child(c)
		c.add_child(UiKit.label(h.name, 20, UiKit.INK, UiKit.bold))
		c.add_child(UiKit.label(doing(h), 15, UiKit.SOFT))
		if h.type != "guard" and not h.turf.is_empty():
			var ar := UiKit.row(4)
			var dot := UiKit.panel(Staff.tint(h), 6, 0)
			dot.add_theme_stylebox_override("panel", UiKit.box(Staff.tint(h), 6, 0, false))
			dot.custom_minimum_size = Vector2(14, 14)
			dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			ar.add_child(dot)
			ar.add_child(UiKit.label(area_text(h), 14, UiKit.SOFT))
			c.add_child(ar)
		var q := UiKit.col(4)
		q.alignment = BoxContainer.ALIGNMENT_CENTER
		r.add_child(q)
		var sr := UiKit.row(2)
		sr.add_child(UiKit.icon("star", 22))
		sr.add_child(UiKit.label(Loc.f("%d von 15", h.sum()), 16, UiKit.INK, UiKit.bold))
		q.add_child(sr)
		q.add_child(UiKit.bar(h.energy / 100.0, UiKit.GREEN if h.energy > 30.0 else UiKit.ORANGE, 92, 13))
		b.pressed.connect(func() -> void:
			Sfx.ui("click")
			hud.saves.close()
			show_helper(h))
		g.add_child(b)
	sc.custom_minimum_size.y = minf(g.get_combined_minimum_size().y, hud.root.size.y - 330.0)
	var r2 := UiKit.row(12)
	r2.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r2)
	if park.staff.list.any(func(h: Staff.Helper) -> bool: return h.type != "guard"):
		r2.add_child(UiKit.button("Park aufteilen", "magic", UiKit.YELLOW, func() -> void:
			var n := park.staff.share_out()
			hud.saves.close()
			Sfx.ui("star")
			hud.toast("Jeder hat jetzt seinen eigenen Teil vom Park." if n > 0 else "Dafür brauchst du mindestens zwei Helfer mit demselben Beruf.", "staff", 5.0), Vector2(240, 58), 21, "Jeder Helfer bekommt einen eigenen Bereich"))


static func doing(h: Staff.Helper) -> String:
	if h.stage == "school" or h.learn != "":
		return Loc.f("lernt: %s", Staff.STAT[h.learn][0]) if h.hidden else "geht zum Kurs"
	match h.stage:
		"rest": return "macht Pause"
		"nap": return "schläft im Park ein!"
	if h.energy < 24.0:
		return "ist müde"
	if h.type == "guard":
		return "winkt vor dem Tor"
	if h.prey:
		return "jagt einen Frechdachs!"
	if h.site:
		return "hilft beim Umbau"
	if h.work > 0.0 or h.job:
		return {"cleaner": "putzt gerade", "mechanic": "repariert gerade", "mascot": "tanzt gerade", "watch": "schimpft mit einem Frechdachs"}[h.type]
	return "läuft Streife" if h.type == "watch" else "ist unterwegs"


# --- Karte eines Helfers ---------------------------------------------------------------------------

func show_helper(h: Staff.Helper) -> void:
	park = hud.park
	hud.show_building(null)
	shown = h
	hud.rig.follow_helper = h
	hud.rig.dist = minf(hud.rig.dist, 18.0)
	var v := hud._new_info()
	var head := UiKit.row(10)
	v.add_child(head)
	head.add_child(_face(h.type, 74))
	var c := UiKit.col(0)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(c)
	c.add_child(UiKit.label(h.name, 24 if h.name.length() < 13 else 18, UiKit.INK, UiKit.bold))
	var sub := UiKit.label("", 16, UiKit.SOFT)
	c.add_child(sub)
	var x := UiKit.button("", "cancel", UiKit.PAPER, func() -> void: hud.show_building(null), Vector2(46, 46))
	x.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	head.add_child(x)
	learn_btn = null
	var en: ProgressBar
	if h.type != "guard":
		en = hud._stat_row(v, "Energie", UiKit.GREEN)
	for k: String in Staff.STAT:
		var r := UiKit.row(6)
		v.add_child(r)
		var l := UiKit.label(Staff.STAT[k][0], 18)
		l.custom_minimum_size.x = 84
		r.add_child(l)
		_stars(r, h.get(k), 21)
		var gap := Control.new()
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(gap)
		if int(h.get(k)) < Staff.MOST and h.type != "guard":
			var cost := park.staff.school_cost(h, k)
			var plus := UiKit.button("+1", "", UiKit.YELLOW, func() -> void: _ask_train(h, k, cost), Vector2(58, 40), 18, Loc.f("Lernen für %s Münzen", UiKit.num(cost)))
			r.add_child(plus)
			if learn_btn == null or not is_instance_valid(learn_btn):
				learn_btn = plus
	if h.type != "guard":
		hud.tools.turf.show_for(h)
		var ab := UiKit.button("Bereich: überall", "map", Color("e0efec"), edit_area.bind(h), Vector2(286, 52), 18, Loc.f("Wo soll %s arbeiten?", h.name))
		v.add_child(ab)
		area_btn = ab
		hud._info_live.push_back(func() -> void: ab.text = Loc.f("Bereich: %s", {"Ganzer Park": "überall", "Eigenes Feld": "eigenes Feld"}.get(area_text(h), area_text(h))))
	var info := UiKit.label("", 17, UiKit.SOFT)
	v.add_child(info)
	v.add_child(UiKit.button("Verabschieden", "", UiKit.PAPER, func() -> void:
		hud._dialog(Loc.f("%s wirklich verabschieden?", h.name), "staff", "Ja, tschüss", func() -> void:
			if h in park.staff.list:
				hud.show_building(null)
				park.staff.dismiss(h)), Vector2(286, 44), 17))
	hud._info_live.push_back(func() -> void:
		if not h in park.staff.list:
			hud.show_building.call_deferred(null)
			return
		sub.text = Loc.f("%s %s", [Catalog.item(h.type).name, doing(h)])
		if en:
			en.value = h.energy / 100.0
		info.text = Loc.f("%d-mal geholfen, Lohn %d am Tag", [h.jobs, int(h.wage() * Director.DAY / 60.0)]) if h.type != "guard" else Loc.f("Lohn %d am Tag", int(h.wage() * Director.DAY / 60.0)))
	hud._update_info()


func _ask_train(h: Staff.Helper, k: String, cost: int) -> void:
	if park.count("crew") == 0:
		hud._dialog(Loc.f("Zum Lernen braucht %s ein Pausenhaus.\nDort gibt es auch Kakao und eine Hängematte.", h.name), "idea", "Bauen!", func() -> void: hud._pick_card("crew"), true)
		return
	if not Game.can_pay(cost):
		broke(cost)
		return
	hud._dialog(Loc.f("%s lernt: %s\n%s\n\nKostet %s Münzen", [h.name, Staff.STAT[k][0], {"speed": "Danach läuft er schneller.", "skill": "Danach ist er mit der Arbeit schneller fertig.", "stamina": "Danach wird er nicht so schnell müde."}[k], UiKit.num(cost)]), Staff.STAT[k][1], "Los geht's!", func() -> void:
		var err := park.staff.train(h, k)
		if err != "":
			hud.toast(err, "info")
			Sfx.ui("error")
		else:
			Sfx.ui("page")
			hud.toast(Loc.f("%s geht gleich zum Kurs.", h.name), "idea"), true)


# --- Sparschwein-Bank ----------------------------------------------------------------------------------

## Das Geld reicht nicht: Kann die Bank helfen?
func broke(cost: int) -> void:
	Sfx.ui("error")
	if hud.meet.building():
		hud.toast(Together.WHY[Together.POOR], "money")
		return
	var need := cost - Game.money
	var i := Bank.offer_for(need)
	if i < 0:
		hud.toast(Loc.f("Dafür brauchst du %s Münzen. Fleißig sparen!", UiKit.num(cost)), "money")
		return
	ask_loan(i, Loc.f("Dir fehlen %s Münzen.", UiKit.num(need)))


func ask_loan(i: int, why := "") -> void:
	var o: Array = Bank.OFFERS[i]
	hud._dialog(Loc.f("%s Die Sparschwein-Bank leiht dir %s Münzen.\nDu zahlst %d Tage lang jeden Abend %s zurück, zusammen %s.", [why, UiKit.num(o[0]), Bank.DAYS, UiKit.num(Bank.rate(o)), UiKit.num(Bank.back(o))]), "pig", "Leihen!", func() -> void:
		Bank.take(i)
		Sfx.ui("star")
		hud.toast(Loc.f("%s Münzen geliehen!", UiKit.num(o[0])), "pig")
		if hud._ledger:
			hud.open_park_book("money"), true)


## Abschnitt im Parkbuch unter „Geld“.
func bank_page(v: VBoxContainer, wide: bool) -> void:
	if Game.free_mode():
		return
	var p := UiKit.panel(Color("fde0d2"), 22, 12)
	v.add_child(p)
	var c := UiKit.col(8)
	p.add_child(c)
	var r := UiKit.row(10)
	c.add_child(r)
	r.add_child(UiKit.icon("pig", 46))
	var t := UiKit.label("Sparschwein-Bank", 21, UiKit.INK, UiKit.bold)
	r.add_child(t)
	if Bank.open():
		t.text = Loc.f("Noch %s Münzen zurückzahlen", UiKit.num(Game.loan.left))
		c.add_child(UiKit.label(Loc.f("Jeden Abend gehen %s Münzen an die Bank.", UiKit.num(Game.loan.rate)), 18, UiKit.SOFT))
		c.add_child(UiKit.button("Alles auf einmal zurückzahlen", "ok", UiKit.GREEN, func() -> void:
			if Bank.pay_off():
				Sfx.ui("fanfare")
				hud.toast("Juhu! Der Kredit ist abbezahlt.", "pig")
				hud.open_park_book("money")
			else:
				hud.toast("Dafür reicht das Geld noch nicht!", "money")
				Sfx.ui("error"), Vector2(360, 52), 19))
		return
	c.add_child(UiKit.label(Loc.f("Zu wenig Geld? Leih dir etwas und zahle es in %d Tagen mit Zinsen zurück.", Bank.DAYS) if wide else Loc.f("Leihen und in %d Tagen mit Zinsen zurückzahlen.", Bank.DAYS), 18, UiKit.SOFT))
	var g := GridContainer.new()
	g.columns = 4 if wide else 2
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 8)
	c.add_child(g)
	for i in Bank.OFFERS.size():
		var o: Array = Bank.OFFERS[i]
		var ok: bool = Game.stars >= int(o[2])
		var b := UiKit.button(Loc.f("%s\nzurück %s", [UiKit.num(o[0]), UiKit.num(Bank.back(o))]) if ok else Loc.f("ab %d Sternen", o[2]), "coin" if ok else "lock", UiKit.PAPER, ask_loan.bind(i), Vector2(212, 66), 17)
		b.disabled = not ok
		g.add_child(b)
