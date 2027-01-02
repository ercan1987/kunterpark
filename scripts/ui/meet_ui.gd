class_name MeetUi
extends RefCounted
## Fenster rund ums Treffen: Eltern fragen, Treffpunkt, Park öffnen, zum Freund reisen, Geschenke.

const PARK := Color("6b3563")

var hud: Hud
var meet: Meet
var _tap: Array = []               ## angetippte Bilder beim Reisen
var _await := 0.0                  ## Sekunden, die man schon vor einem Park wartet
var _asked := false
var _wait_l: Label
var _bar: Button
var _knock_open := ""
var _mail_t := 2.0                 ## bis zum nächsten Blick in den Briefkasten
var _was_on := false
var _given := 0                    ## so viele Geschenke hat man bei diesem Besuch schon dagelassen


func _init(h: Hud) -> void:
	hud = h


func setup(m: Meet) -> void:
	meet = m
	meet.changed.connect(refresh)
	meet.race.connect(hud.hear_race)
	meet.knock.connect(func(_id: String) -> void: Sfx.ui("bell"))
	meet.co.changed.connect(_co_changed)
	meet.co.wish.connect(func(_w: Dictionary) -> void:
		Sfx.ui("bell")
		refresh())
	Net.got.connect(_heard)
	Net.changed.connect(refresh)
	refresh.call_deferred()


func _center(v: VBoxContainer) -> HBoxContainer:
	var r := UiKit.row(12)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	return r


func _big(v: VBoxContainer, text: String, icon: String, c: Color, cb: Callable, tip := "") -> Button:
	var b := UiKit.button(text, icon, c, cb, Vector2(470, 68), 24, tip)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b)
	return b


# --- Hauptseite ------------------------------------------------------------------------------------------

func open() -> void:
	if Net.online() and Meet.role != "" and Game.mode != "" and hud._menu == null:
		_party()
		return
	var v := hud.saves.page("Freunde treffen", 620)
	var own := hud._menu == null and Game.mode != "visit"
	if Net.can():
		var r := _center(v)
		r.add_child(UiKit.icon("smile", 40))
		var l := UiKit.label(Loc.f("Du bist: %s", Net.my_name()), 22, UiKit.INK, UiKit.bold)
		r.add_child(l)
		r.add_child(UiKit.button("", "dice", UiKit.PAPER, func() -> void:
			Net.roll()
			Sfx.ui("pop")
			l.text = Loc.f("Du bist: %s", Net.my_name()), Vector2(58, 50), 18, "Anderer Name"))
		_big(v, "Zum Treffpunkt", "globe", UiKit.PINK, _ask.bind(plaza), "Hier triffst du andere Kinder, die gerade spielen")
		if own:
			_big(v, "Zusammen bauen", "hammer", UiKit.GREEN, _ask.bind(_invite), "Hol einen Freund in deinen Park, dann baut ihr zu zweit")
		_big(v, "Zu einem Freund reisen", "boat", UiKit.BLUE, _ask.bind(_travel))
		if not own and hud._menu:
			hud.saves.note(v, "Zusammen bauen: Öffne erst deinen Park, dann findest du es dort im Menü.", 16)
	else:
		hud.saves.note(v, "Sich live treffen geht nur in der Fassung im Browser:\nercan1987.github.io/kunterpark", 18)
	var r2 := _center(v)
	if own:
		r2.add_child(UiKit.button("Park als Link", "link", UiKit.PAPER, func() -> void: hud.friends.open_share(Game.to_dict()), Vector2(229, 58), 19, "Für Freunde, die gerade nicht spielen"))
	r2.add_child(UiKit.button("Code eingeben", "ticket", UiKit.PAPER, hud.friends.open_code, Vector2(229, 58), 19, "Park-Link oder Geschenk-Link"))
	var r3 := _center(v)
	if own and not Gifts.all().is_empty():
		r3.add_child(UiKit.button(Loc.f("Geschenke (%d)", Gifts.all().size()), "present", UiKit.YELLOW, box, Vector2(229, 58), 19))
	r3.add_child(UiKit.button("Zurück", "", UiKit.PAPER, hud.saves.close, Vector2(229, 58), 20))


## Vor dem ersten Mal müssen die Eltern zustimmen.
func _ask(then: Callable) -> void:
	if Net.parents:
		then.call()
		return
	var v := hud.saves.page("Hol kurz deine Eltern!", 720)
	hud.saves.note(v, "Hier trifft dein Kind andere, die gerade spielen.\nZu sehen sind nur eine Spielfigur, ein ausgedachter Name wie „Flotter Fuchs“, Gesten, Geschenke aus dem Spiel und was zusammen gebaut wird. Es gibt keinen Chat, keine freien Texte und kein Konto. Freunde sehen außerdem den Namen, den dein Kind seinem Park gegeben hat.", 18)
	hud.saves.note(v, "Treffen, gemeinsames Bauen und Geschenke laufen über einen Server des Anbieters Supabase, der dabei wie jede Webseite die Internetadresse sieht. Geschenke warten dort höchstens 90 Tage. In den Einstellungen lässt sich das jederzeit abschalten.", 16)
	var a := randi_range(6, 9)
	var b := randi_range(6, 9)
	var q := UiKit.label(Loc.f("Zum Erlauben: Wie viel ist %d mal %d?", [a, b]), 22, UiKit.INK, UiKit.bold)
	q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(q)
	var r := _center(v)
	var o := [a * b, a * b + b, a * b - a, a * b + 10]
	o.shuffle()
	for n: int in o:
		r.add_child(UiKit.button(str(n), "", UiKit.BLUE, func() -> void:
			if n == a * b:
				Net.parents = true
				Net.save()
				_mail_t = 1.0
				Sfx.ui("star")
				then.call()
			else:
				Sfx.ui("error")
				_ask(then), Vector2(110, 62), 24))
	_center(v).add_child(UiKit.button("Lieber nicht", "", UiKit.PAPER, hud.saves.close, Vector2(220, 56), 20))


# --- Treffpunkt --------------------------------------------------------------------------------------------

func plaza() -> void:
	var s := Share.read(Platz.CODE)
	if s.is_empty():
		return
	if hud._menu == null and Game.mode != "visit":
		Game.save_game()
	Meet.role = "platz"
	var look: Variant = Saves.read().get("look")
	if Game.mode == "visit" or hud._menu != null:
		Game.wear(look)
	Net.enter(Meet.plaza_room(1), Meet.meta(false))
	hud.friends.travel.emit(s)


# --- Eigenen Park öffnen -------------------------------------------------------------------------------------

func _pics(v: VBoxContainer, code: Array, size := 92) -> void:
	var r := _center(v)
	for i in 4:
		var p := UiKit.panel(Color("ffedb8") if i < code.size() else Color("ead6ae"), 24, 10)
		p.custom_minimum_size = Vector2(size + 24, size + 24)
		if i < code.size():
			p.add_child(UiKit.icon(Net.PICS[code[i]], size))
		r.add_child(p)


func _invite() -> void:
	if Meet.role != "wirt" or not Net.online():
		meet.open_park()
	_party()


## Laufendes Treffen: Bilder, wer da ist, beenden.
func _party() -> void:
	var host := Meet.role == "wirt"
	var v := hud.saves.page("Dein Park ist offen!" if host else "Treffpunkt" if Meet.role == "platz" else Game.park_name, 640)
	if host:
		hud.saves.note(v, "Dein Freund tippt auf „Zu einem Freund reisen“ und dann auf diese Bilder:", 20)
		_pics(v, Meet.code)
	if Net.trouble != "" and not Net.on():
		hud.saves.note(v, Net.trouble, 18)
	elif not Net.on():
		hud.saves.note(v, "Verbinde …", 18)
	var ids := meet.names()
	if ids.is_empty() and Net.on():
		hud.saves.note(v, "Du kannst schon weiterbauen. Wenn jemand anklopft, klingelt es." if host else "Gerade ist noch niemand hier. Bleib ein bisschen, vielleicht kommt gleich jemand!", 18)
	for id: String in ids:
		var r := _center(v)
		var b: Buddy = meet.buddies.get(id)
		var dot := UiKit.panel(b.shirt if b else UiKit.GREY, 14, 0)
		dot.custom_minimum_size = Vector2(28, 28)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(dot)
		var l := UiKit.label(Net.people[id].name + ("  (Parkchef)" if Net.people[id].host else ""), 21 if not host else 19, UiKit.INK, UiKit.bold)
		l.custom_minimum_size.x = 300 if not host else 200
		r.add_child(l)
		if host:
			var may: bool = meet.co.helpers.has(id)
			r.add_child(UiKit.button("Baut mit" if may else "Schaut zu", "hammer" if may else "walk", UiKit.GREEN if may else UiKit.PAPER, _switch.bind(id), Vector2(170, 50), 18, "Antippen zum Umschalten"))
		r.add_child(UiKit.button("Ausblenden", "", UiKit.PAPER, func() -> void:
			meet.hide_one(id)
			_party(), Vector2(130 if host else 150, 46), 16, "Diese Figur nicht mehr sehen"))
	if meet.co.active():
		hud.saves.note(v, Loc.f("Zusammen gebaut: %d%s", [meet.co.count(), "" if meet.co.party else Loc.f(" von %d. Dann wird gefeiert!", Together.GOAL)]), 19)
	if not meet.stars.is_empty():
		hud.saves.note(v, Loc.f("Sterne gefunden: %d von %d. Sucht sie zusammen!", [meet.found(), meet.stars.size()]), 18)
	var e := _center(v)
	e.add_child(UiKit.button("Park zumachen" if host else "Heimreise", "exit", UiKit.PINK, func() -> void:
		if host:
			meet.close_all()
			hud.saves.close()
			hud.toast("Dein Park ist wieder zu.", "door")
		else:
			hud.saves.close()
			hud.wants_menu.emit(), Vector2(240, 62), 21))
	e.add_child(UiKit.button("Weiter", "play", UiKit.GREEN, hud.saves.close, Vector2(240, 62), 22))


# --- Zum Freund reisen ------------------------------------------------------------------------------------------

func _travel() -> void:
	_tap = []
	_grid()


func _grid() -> void:
	var v := hud.saves.page("Welche vier Bilder zeigt dein Freund?", 740)
	_pics(v, _tap, 60)
	var g := GridContainer.new()
	g.columns = 8 if hud.root.size.x > 900.0 else 6
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(g)
	for i in Net.PICS.size():
		var b := UiKit.button("", Net.PICS[i], UiKit.PAPER, func() -> void:
			_tap.push_back(i)
			Sfx.ui("pop")
			if _tap.size() >= 4:
				_go()
			else:
				_grid(), Vector2(80, 74), 20)
		g.add_child(b)
	var r := _center(v)
	r.add_child(UiKit.button("Zurück", "", UiKit.PAPER, open, Vector2(180, 56), 20))
	if not _tap.is_empty():
		r.add_child(UiKit.button("Letztes weg", "undo", UiKit.ORANGE, func() -> void:
			_tap.pop_back()
			_grid(), Vector2(220, 56), 20))


func _go() -> void:
	Game.wear(Saves.read().get("look"))
	Meet.role = "klopft"
	_await = 0.0
	_asked = false
	Net.enter(Net.room_of(_tap), Meet.meta(false))
	var v := hud.saves.page("Auf dem Weg …", 560)
	_pics(v, _tap, 72)
	_wait_l = hud.saves.note(v, "Suche den Park …", 21)
	v.add_child(UiKit.button("Abbrechen", "", UiKit.PAPER, func() -> void:
		_stop_wait()
		hud.saves.close(), Vector2(200, 56), 20))


func _stop_wait() -> void:
	if Meet.role == "klopft":
		Meet.role = ""
		Net.leave()


func _heard(id: String, m: Dictionary) -> void:
	if Meet.role != "klopft" or str(m.get("to", "")) != Net.me or id != Net.host():
		return
	match str(m.get("k", "")):
		"yes":
			var s := Share.read(str(m.get("p", "")))
			if s.is_empty():
				return
			if hud._menu == null and Game.mode != "visit":
				Game.save_game()
			Meet.role = "gast"
			hud.friends.travel.emit(s)
		"no":
			_stop_wait()
			var v := hud.saves.page("Gerade passt es nicht", 520)
			hud.saves.note(v, "Dein Freund hat gerade keine Zeit. Versuch es später noch einmal!", 20)
			v.add_child(UiKit.button("Gut", "", UiKit.GREEN, hud.saves.close, Vector2(200, 58), 21))


# --- Anzeige -------------------------------------------------------------------------------------------------------

## Kleiner Knopf oben im Besuchermodus und Meldung im Baumodus.
func refresh() -> void:
	if meet == null or not is_instance_valid(hud) or hud._menu:
		return
	var n := meet.names().size()
	_wishes()
	if (Meet.role == "wirt" or building()) and Net.online():
		var t := Loc.f("Dein Park ist offen (%s)", ("noch keiner da" if n == 0 else "1 Besuch" if n == 1 else Loc.f("%d Freunde da", n)))
		if meet.co.active():
			t = Loc.t("Ihr baut zusammen") + ("" if meet.co.party else Loc.f("  ·  %d von %d", [mini(meet.co.count(), Together.GOAL), Together.GOAL]))
		if not hud.days.notes.has("treffen") or (hud.days.notes.treffen as Button).text != t:
			hud.days.note("treffen", t, "handshake" if meet.co.active() else "door", Color("e0efec"), _party)
	else:
		hud.days.drop("treffen")
	var g := Gifts.all().size()
	if g > 0 and Game.mode != "visit":
		if not hud.days.notes.has("kiste"):
			hud.days.note("kiste", "Du hast Geschenke bekommen!", "present", Color("ffd36a"), box)
	else:
		hud.days.drop("kiste")
	if _bar and is_instance_valid(_bar):
		_bar.visible = Net.online()
		_bar.text = ("Nur du" if n == 0 else Loc.f("%d hier", (n + 1))) + ("" if meet.stars.is_empty() else Loc.f("  ·  Sterne %d/%d", [meet.found(), meet.stars.size()])) if Net.on() else "Verbinde …"


## Beim Aufbau der Besucheranzeige aufgerufen.
func bar(parent: Control) -> void:
	_bar = UiKit.button("Nur du", "handshake", Color("ffedb8"), _party, Vector2(270, 48), 18, "Wer ist hier?")
	_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	var y := 80.0 if hud.root.size.x > 900.0 else 158.0
	_bar.offset_top = y
	_bar.offset_bottom = y + 48.0
	parent.add_child(_bar)
	if Game.mode == "visit" and Meet.role != "platz":
		var b := UiKit.button("" if hud.root.size.x < 900.0 else "Geschenk", "present", UiKit.PINK, give, Vector2(64 if hud.root.size.x < 900.0 else 165, 56), 20, "Etwas dalassen")
		b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		b.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		b.offset_left = -14
		b.offset_right = -14
		b.offset_top = 80
		b.offset_bottom = 136
		parent.add_child(b)
	refresh()


func tick(dt: float) -> void:
	if meet == null:
		return
	if hud._menu == null and Game.mode != "visit":
		_mail_t -= dt
		if _mail_t <= 0.0:
			_mail_t = 240.0
			look_in()
	if Meet.role == "klopft" and _wait_l and is_instance_valid(_wait_l):
		_await += dt
		if Net.on() and Net.host() != "":
			if not _asked:
				_asked = true
				Net.send({"k": "want", "to": Net.host()})
			_wait_l.text = Loc.f("%s hat dein Klopfen gehört. Gleich geht die Tür auf!", Net.people[Net.host()].name)
		elif Net.trouble != "" and not Net.on():
			_wait_l.text = Net.trouble
		elif _await > 9.0:
			_wait_l.text = "Da ist gerade kein offener Park. Stimmen die Bilder?"
	elif Meet.role == "klopft":
		_stop_wait()               # Fenster wurde anders geschlossen
	# Wer anklopft, bekommt sofort ein Fenster, wenn gerade nichts anderes offen ist
	if meet.asks.is_empty():
		_knock_open = ""
	elif _knock_open != meet.asks[0] and not is_instance_valid(hud.saves._page) and hud._confirm == null and hud._ledger == null and hud._day_panel == null and hud._book == null and hud._mini == null:
		_door(meet.asks[0])


## Post holen und in die Geschenkkiste legen.
func look_in() -> void:
	Net.fetch(func(list: Array) -> void:
		var n := 0
		for v: Variant in list.slice(0, 20):
			n += int(Gifts.keep(Gifts.check(v), Gifts.LOTS))
		if n > 0:
			Sfx.ui("bell")
			hud.toast("Post! Ein Freund hat dir etwas dagelassen." if n == 1 else Loc.f("Post! %d Geschenke sind angekommen.", n), "mailbox", 6.0)
			refresh())


func _door(id: String) -> void:
	_knock_open = id
	var wide := hud.root.size.x > 900.0
	var v := hud.saves.page("Klopf, klopf!", 640)
	v.add_child(_pic("door", 96))
	hud.saves.note(v, Loc.f("%s möchte deinen Park besuchen.", (Net.people[id].name if Net.people.has(id) else "Jemand")), 22)
	hud.saves.note(v, "Lass nur Freunde herein, denen du die vier Bilder selbst gezeigt hast.", 17)
	var go := func(yes: bool, build: bool) -> void:
		hud.saves.close()
		meet.let_in(id, yes, build)
		if yes:
			Sfx.ui("star")
	_big(v, "Zusammen bauen!", "hammer", UiKit.GREEN, go.bind(true, true), "Dein Freund darf hier mitbauen")
	hud.saves.note(v, "Bezahlt wird aus deiner Kasse. Bei teuren Sachen wirst du gefragt, und was du gebaut hast, bleibt stehen.", 16)
	var r := _center(v)
	r.add_child(UiKit.button("Nur anschauen", "walk", UiKit.BLUE, go.bind(true, false), Vector2(229, 58), 20))
	r.add_child(UiKit.button("Nein", "cancel", UiKit.PAPER, go.bind(false, false), Vector2(229, 58), 20))


# --- Zusammen bauen -------------------------------------------------------------------------------------------------

## Baut man gerade im Park eines Freundes mit?
func building() -> bool:
	return meet != null and meet.co.on


## Der Wirt schaltet um: mitbauen oder nur zuschauen.
func _switch(id: String) -> void:
	if not meet.co.helpers.has(id):
		meet.co.allow(id, true)
		_party()
		return
	var n := meet.co.things_of(id)
	meet.co.allow(id, false)
	if n == 0:
		_party()
		return
	var v := hud.saves.page("Nur noch zuschauen", 560)
	hud.saves.note(v, Loc.f("Was soll mit den Sachen passieren, die %s gebaut hat?", Net.people.get(id, {"name": "dein Freund"}).name), 21)
	_big(v, "Stehen lassen", "heart", UiKit.GREEN, _party)
	_big(v, "Wegräumen, Münzen zurück", "broom", UiKit.PAPER, func() -> void:
		meet.co.clear(id)
		Sfx.ui("place")
		_party())


## Ein Helfer möchte etwas Teures: kleiner Knopf unten, damit niemand beim Bauen gestört wird.
func _wishes() -> void:
	if meet.co.wishes.is_empty():
		hud.days.drop("wunsch_bau")
		return
	var w: Dictionary = meet.co.wishes[0]
	var t := Loc.f("%s hat einen Bauwunsch", Net.people.get(w.id, {"name": "Dein Freund"}).name)
	if not hud.days.notes.has("wunsch_bau") or (hud.days.notes.wunsch_bau as Button).text != t:
		hud.days.note("wunsch_bau", t, "question", Color("ffd36a"), _wish)


func _wish() -> void:
	if meet.co.wishes.is_empty():
		return
	var w: Dictionary = meet.co.wishes[0]
	var item := str(w.e[0]) if w.a == "put" else str(w.e[2])
	var v := hud.saves.page("Darf ich das bauen?", 560)
	v.add_child(_pic2(Catalog.pic(item), 150))
	var b := meet.co._find(w.e) if w.a == "up" else null
	var what: String = Catalog.item(item).name
	if w.a == "up":
		what = Loc.f("%s-Umbau: %s", [["Super", "Mega"][mini(b.level if b else 1, 2) - 1], what])
	hud.saves.note(v, Loc.f("%s möchte: %s", [Net.people.get(w.id, {"name": "Dein Freund"}).name, what]), 22)
	hud.saves.note(v, Loc.f("Kostet %s Münzen. Du hast %s.", [UiKit.num(w.cost), UiKit.num(Game.money)]), 19)
	var r := _center(v)
	r.add_child(UiKit.button("Lieber nicht", "cancel", UiKit.PAPER, func() -> void:
		hud.saves.close()
		meet.co.decide(w, false), Vector2(220, 64), 21))
	r.add_child(UiKit.button("Ja, bauen!", "ok", UiKit.GREEN, func() -> void:
		hud.saves.close()
		meet.co.decide(w, true), Vector2(240, 64), 23))


## Erlaubnis kam oder ging: Knöpfe umstellen.
func _co_changed() -> void:
	if hud._menu:
		return
	var on := building()
	if on != _was_on:
		_was_on = on
		hud.close_tray()
		hud.show_building(null)
		for k: String in ["staff", "book", "find"]:
			(hud._main[k] as Button).visible = not on
		hud._day_btn.visible = not on
		hud._speed.visible = not on
		if on:
			Game.speed = 1.0
			hud.toast("Du darfst mitbauen! Tippe auf „Bauen“.", "hammer", 5.0)
			if hud.rig.mode == CamRig.WALK:
				hud._build_guest()
		elif Game.mode == "visit":
			hud.saves.close()
			if hud.rig.mode == CamRig.WALK:
				hud._build_guest()
			else:
				hud._enter_walk()
			hud.toast("Jetzt schaust du wieder zu.", "walk", 5.0)
	refresh()


## Infotafel beim Mitbauen: nur, was ein Helfer darf.
func info(v: VBoxContainer, b: Building, sub: Label) -> void:
	var mine: bool = meet.co.may_edit(b)
	if b is Ride:
		var r := b as Ride
		var go := UiKit.button("Mitfahren!", "camera", UiKit.PINK, func() -> void: hud._enter_ride(r), Vector2(286, 62), 27)
		v.add_child(go)
		hud._info_live.push_back(func() -> void: go.visible = r.is_open() and r.state != Ride.BROKEN)
		if mine and r is Coaster:
			v.add_child(UiKit.button("Strecke bauen", "ride", UiKit.BLUE, func() -> void: hud.tools.edit_track(r as Coaster), Vector2(286, 50), 20))
	hud._info_live.push_back(func() -> void:
		sub.text = Loc.f("Noch %d Sekunden Umbau", ceili(b.works)) if b.works > 0.0 else "Kein Weg zum Eingang!" if b.def.cat != "deco" and not hud.park.connected(b) else "Hast du gebaut" if mine else "Gehört zum Park")
	if b.level < Catalog.MAX_LEVEL and b.works <= 0.0 and b.def.cat != "deco":
		v.add_child(UiKit.button(Loc.f("%s-Umbau  %s", [["Super", "Mega"][b.level - 1], UiKit.num(b.upgrade_cost())]), "level", UiKit.YELLOW if b.level == 1 else UiKit.PINK, func() -> void:
			if not Game.can_pay(b.upgrade_cost()):
				hud.team.broke(b.upgrade_cost())
				return
			hud.show_building(null)
			meet.co.upgrade(b), Vector2(286, 56), 21))
	if not mine:
		return
	var cr := UiKit.row(6)
	v.add_child(cr)
	for i in 6:
		var h := i / 6.0
		var cb := Button.new()
		cb.custom_minimum_size = Vector2(42, 42)
		UiKit.style_button(cb, Color.from_hsv(fposmod(0.99 + h, 1.0), 0.6, 1.0), 21, 0)
		cb.tooltip_text = "Farbe"
		cb.pressed.connect(func() -> void:
			meet.co.tint(b, h)
			Sfx.ui("pop"))
		cr.add_child(cb)
	v.add_child(UiKit.button("Wieder abreißen", "trash", UiKit.PAPER, func() -> void:
		hud.show_building(null)
		meet.co.remove(b), Vector2(286, 48), 18))


func _pic(icon: String, s: int) -> Control:
	var i := UiKit.icon(icon, s)
	i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return i


# --- Geschenke -----------------------------------------------------------------------------------------------------------

var _what := "thing"
var _greet := 0

func _tile(g: GridContainer, tex: Texture2D, text: String, cb: Callable, c := Color("ffffff")) -> void:
	var b := Button.new()
	b.custom_minimum_size = Vector2(122, 116)
	UiKit.style_button(b, c, 20, 5)
	var k := UiKit.col(0)
	k.set_anchors_preset(Control.PRESET_FULL_RECT)
	k.offset_bottom = -9
	k.alignment = BoxContainer.ALIGNMENT_CENTER
	b.add_child(k)
	var p := UiKit.pic(tex, 68)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	k.add_child(p)
	var l := UiKit.label(text, 14, UiKit.INK, UiKit.bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.clip_text = true
	k.add_child(l)
	b.pressed.connect(cb)
	g.add_child(b)


## Aussuchen, was man dalässt oder als Link verschickt.
func give() -> void:
	var v := hud.saves.page("Was möchtest du schenken?", 800)
	var r := _center(v)
	for e: Array in [["thing", "Andenken", "backpack"], ["deco", "Deko", "deco"], ["ride", "Meine Bahnen", "ride"]]:
		r.add_child(UiKit.button(e[1], e[2], UiKit.YELLOW if _what == e[0] else UiKit.PAPER, func() -> void:
			_what = e[0]
			give(), Vector2(200, 52), 19))
	var list: Array = []
	match _what:
		"thing": list = Gifts.TOYS.map(func(k: String) -> Dictionary: return {"t": "thing", "id": k})
		"deco":
			for w: String in ["room", "garden", "sea"]:
				for k: String in (Themes.T[w].deco as Array).slice(0, 4):
					list.push_back({"t": "deco", "id": k})
		"ride": list = Gifts.my_rides()
	var g := GridContainer.new()
	g.columns = 6 if hud.root.size.x > 900.0 else 4
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	for e: Dictionary in list:
		_tile(g, Gifts.pic(e), str(e.get("nick", "")) if str(e.get("nick", "")) != "" else Catalog.item(e.id).name if e.t != "thing" else Gifts.title(e), _wrap.bind(e))
	if list.is_empty():
		hud.saves.note(v, "Du hast noch keine eigene Bahn gebaut. Bau zu Hause eine Rasende Raupe, eine Panoramabahn oder eine Kanufahrt, dann kannst du sie hier verschenken!", 19)
	_center(v).add_child(UiKit.button("Zurück", "", UiKit.PAPER, hud.saves.close, Vector2(180, 54), 20))


func _wrap(e: Dictionary) -> void:
	var g := e.duplicate()
	g.erase("nick")
	g["a"] = [Net.how, Net.who]
	g["s"] = _greet
	var v := hud.saves.page("Geschenk einpacken", 640)
	v.add_child(_pic2(Gifts.pic(g), 120))
	hud.saves.note(v, Gifts.title(g), 21)
	var gr := _center(v)
	gr.add_child(UiKit.label("Dazu ein Gruß:", 19, UiKit.SOFT))
	gr.add_child(UiKit.button(Loc.f("„%s“", Gifts.GREET[_greet]), "", Color("ffedb8"), func() -> void:
		_greet = (_greet + 1) % Gifts.GREET.size()
		_wrap(e), Vector2(400, 54), 18, "Antippen für einen anderen Gruß"))
	var r := _center(v)
	r.add_child(UiKit.button("Zurück", "", UiKit.PAPER, give, Vector2(160, 64), 20))
	var live := Meet.role == "gast" and Net.host() != "" and Net.on()
	var mail: String = hud.friends._seen.m if Game.mode == "visit" and Net.can() and Net.is_box(hud.friends._seen.get("m")) and not live else ""
	if _given >= 3 and (live or mail != ""):
		hud.saves.note(v, "Du hast schon drei Geschenke dagelassen. Heb dir etwas für den nächsten Besuch auf!", 18)
		return
	if mail != "":
		r.add_child(UiKit.button("Dalassen!", "mailbox", UiKit.GREEN, _ask.bind(_post.bind(mail, g)), Vector2(300, 64), 23))
		hud.saves.note(v, "Dein Freund findet es, wenn er das nächste Mal spielt.", 16)
		return
	r.add_child(UiKit.button("Schenken!" if live else "Link verschicken", "present" if live else "link", UiKit.GREEN, func() -> void:
		if live:
			hud.saves.close()
			meet.give(g)
			_given += 1
			Sfx.ui("fanfare")
			hud.toast("Dein Geschenk ist angekommen!", "present")
		else:
			_link(g), Vector2(300, 64), 23))
	if not live:
		hud.saves.note(v, "Dein Freund öffnet den Link, dann liegt das Geschenk in seinem Park.", 16)


func _post(to: String, g: Dictionary) -> void:
	var v := hud.saves.page("Geschenk einpacken", 520)
	v.add_child(_pic("mailbox", 96))
	hud.saves.note(v, "Die Post ist unterwegs …", 21)
	Net.post(to, g, func(res: String) -> void:
		if res == "ok":
			_given += 1
			hud.saves.close()
			Sfx.ui("fanfare")
			hud.toast(Loc.f("Dein Geschenk liegt im Briefkasten von %s!", Game.park_name), "mailbox", 6.0)
			return
		var w := hud.saves.page("Das hat nicht geklappt", 560)
		hud.saves.note(w, {"voll": "Der Briefkasten ist schon randvoll. Dein Freund muss erst auspacken!", "weg": "Dein Freund war lange nicht mehr da, sein Briefkasten ist abgebaut."}.get(res, "Die Post kommt gerade nicht durch. Versuch es gleich noch einmal!"), 20)
		var r := _center(w)
		r.add_child(UiKit.button("Zurück", "", UiKit.PAPER, hud.saves.close, Vector2(180, 60), 20))
		r.add_child(UiKit.button("Lieber als Link", "link", UiKit.GREEN, func() -> void: _link(g), Vector2(270, 60), 21)))


func _link(g: Dictionary) -> void:
	var url := Gifts.HOME + Gifts.code(g)
	Web.share("Ein Geschenk für deinen Freizeitpark!", url, func(res: String) -> void:
		if res == "fehler":
			hud.friends._by_hand(url)
		else:
			hud.saves.close()
			hud.toast("Verschickt!" if res == "geteilt" else "Link kopiert! Schick ihn deinem Freund.", "present", 6.0))


func _pic2(tex: Texture2D, s: int) -> Control:
	var p := UiKit.pic(tex, s)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return p


## Geschenkkiste im eigenen Park.
func box() -> void:
	var all := Gifts.all()
	if all.is_empty():
		hud.saves.close()
		return
	var g: Dictionary = all[0]
	var v := hud.saves.page("Ein Geschenk!" if all.size() == 1 else Loc.f("%d Geschenke", all.size()), 580)
	v.add_child(_pic2(Gifts.pic(g), 130))
	hud.saves.note(v, Gifts.title(g), 24)
	if g.t == "coins":
		hud.saves.note(v, "Den habt ihr zusammen verdient.", 18)
	else:
		hud.saves.note(v, Loc.f("„%s“\nvon %s", [Gifts.GREET[g.s], Gifts.from(g)]), 20)
	var r := _center(v)
	r.add_child(UiKit.button("Später", "", UiKit.PAPER, hud.saves.close, Vector2(150, 64), 20))
	match str(g.t):
		"coins":
			var n := Gifts.coins(hud.park)
			r.add_child(UiKit.button(Loc.f("+%s Münzen", UiKit.num(n)), "coin", UiKit.GREEN, func() -> void:
				Gifts.drop(g)
				Game.earn(n, "prize")
				Sfx.ui("fanfare")
				refresh()
				box(), Vector2(280, 64), 23))
		"thing":
			r.add_child(UiKit.button("In den Rucksack", "backpack", UiKit.GREEN, func() -> void:
				if Game.bag_add(g.id):
					Gifts.drop(g)
					Sfx.ui("star")
				refresh()
				box(), Vector2(280, 64), 23))
		_:
			r.add_child(UiKit.button("Aufstellen", "hammer", UiKit.GREEN, func() -> void:
				if g.t == "ride" and int(Game.stats.get("gift_day", -1)) == hud.park.director.day_no:
					hud.toast("Heute hast du schon eine geschenkte Bahn aufgebaut. Morgen ist diese dran!", "present", 5.0)
					return
				hud.saves.close()
				hud.show_building(null)
				hud.tools.unpack(g), Vector2(280, 64), 23))
	if all.size() > 1:
		v.add_child(UiKit.button("Das nächste anschauen", "", UiKit.PAPER, func() -> void:
			all.push_back(all.pop_front())
			box(), Vector2(280, 48), 17))


## Geschenk-Link geöffnet.
func arrived(g: Dictionary) -> void:
	if Gifts.keep(g):
		Sfx.ui("fanfare")
		var v := hud.saves.page("Du hast ein Geschenk bekommen!", 560)
		v.add_child(_pic2(Gifts.pic(g), 130))
		hud.saves.note(v, Loc.f("%s\n„%s“\nvon %s", [Gifts.title(g), Gifts.GREET[g.s], Gifts.from(g)]), 20)
		hud.saves.note(v, "Es wartet in deinem Park auf dich.", 18)
		v.add_child(UiKit.button("Danke!", "heart", UiKit.GREEN, func() -> void:
			hud.saves.close()
			refresh(), Vector2(220, 62), 22))
	else:
		hud.toast("Deine Geschenkkiste ist voll. Pack erst etwas aus!", "present", 5.0)


## Zeile in den Einstellungen.
func row(v: VBoxContainer) -> void:
	if not Net.can():
		return
	var r := UiKit.row(12)
	r.add_child(UiKit.icon("globe", 40))
	var l := UiKit.label("Freunde treffen", 23)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(l)
	r.add_child(UiKit.switch(func() -> Array: return ["Erlaubt", UiKit.GREEN] if Net.parents else ["Aus", UiKit.GREY], func() -> void:
		if Net.parents:
			Net.parents = false
			Net.save()
			if Meet.role == "wirt":
				meet.close_all()
		else:                          # gleich hier die Eltern fragen, danach geht es zurück zu den Einstellungen
			hud._settings.queue_free()
			hud._settings = null
			_ask(func() -> void:
				hud.saves.close()
				hud.open_settings()), Vector2(170, 52), 21))
	v.add_child(r)
