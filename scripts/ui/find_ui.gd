class_name FindUi
extends RefCounted
## „Finden“: ein Wort genügt. Sucht in allem, was man bauen, öffnen, einstellen oder im Park ansehen kann.

## Andere Wörter für dasselbe
const SAME := {
	"toilet": "klo wc pipi toilette pinkeln muss", "drink": "durst limo saft trinken getraenke cola", "slush": "durst trinken eis", "cocoa": "durst trinken kakao heiss", "drinkwell": "durst wasser trinken brunnen",
	"ice": "eis hunger essen", "fries": "pommes hunger essen", "burger": "hunger essen", "pizza": "hunger essen", "pretzel": "hunger essen", "donut": "hunger essen suess", "popcorn": "hunger essen", "fruit": "hunger essen apfel obst", "floss": "hunger essen suess",
	"bench": "bank sitzen muede ausruhen", "lounger": "sitzen muede ausruhen", "swingseat": "sitzen muede ausruhen", "bin": "muell eimer abfall sauber", "firstaid": "arzt pflaster krank uebel", "umbrella": "regen", "lamp": "licht nacht", "signpost": "schild", "info": "karte plan schild",
	"ferris": "riesenrad gondel", "carousel": "karussell pferd", "coaster": "achterbahn looping", "haunted": "geisterbahn spuk gespenst", "cam": "kamera ueberwachung", "crew": "pause helfer schule", "lab": "erfinden forschen", "land": "insel groesser platz",
	"cleaner": "putzen muell sauber", "mechanic": "reparieren kaputt", "watch": "dieb frechdachs wache polizei", "guard": "verkehr auto", "mascot": "schlange maskottchen",
}

var hud: Hud
var _box: VBoxContainer
var _field: LineEdit
var _q := ""


func _init(h: Hud) -> void:
	hud = h


static func plain(t: String) -> String:
	return t.to_lower().replace("ä", "ae").replace("ö", "oe").replace("ü", "ue").replace("ß", "ss")


static func _hit(q: String, name: String, words: String) -> int:
	q = plain(q.strip_edges())
	if q == "":
		return 0
	var n := plain(name)
	var s := 0
	if n.begins_with(q):
		s = 100
	elif (" " + n.replace("-", " ")).contains(" " + q):
		s = 85
	elif n.contains(q):
		s = 60
	for w in plain(words).split(" ", false):
		if w.begins_with(q):
			s = maxi(s, 55)
		elif q.length() > 3 and w.length() > 3 and q.begins_with(w):
			s = maxi(s, 45)
	return s


static func score(q: String, id: String) -> int:
	var d := Catalog.item(id)
	var s := _hit(q, Loc.t(d.name), Loc.t(str(SAME.get(id, ""))))
	if s == 0:
		var g := str(d.get("group", ""))
		var names := Loc.f("%s %s", [Catalog.CATS[d.cat].name if Catalog.CATS.has(d.cat) else "", {"ride": Catalog.RIDE_GROUPS, "shop": Catalog.GROUPS, "deco": Catalog.DECO_GROUPS}.get(d.cat, {}).get(g, "")])
		s = mini(20, _hit(q, names, names))
	if s == 0 and q.length() > 3 and plain(Loc.t(str(d.get("text", "")))).contains(plain(q)):
		s = 10
	return s


## Alles, was kein Bauteil ist: [Name, wo, Zeichen, Suchwörter, was passiert]
func park_rank() -> bool:
	return hud.park.rank.on()


func _places() -> Array:
	var h := hud
	var book := func(t: String) -> Callable: return h.open_park_book.bind(t)
	var l := [
		["Kasse und Eintritt", "Parkbuch", "ticket", "preise preis teuer eintritt kasse karten billig geld", book.call("desk")],
		["Heute im Park", "Parkbuch", "sun", "heute uebersicht besucher statistik zahlen parkbuch", book.call("today")],
		["Stimmung der Besucher", "Parkbuch", "smile", "laune stimmung traurig beschwerde wunsch zufrieden", book.call("mood")],
		["Geld und Ausgaben", "Parkbuch", "coin", "geld einnahmen ausgaben gewinn verlust loehne pleite", book.call("money")],
		["Kredit und Sparschwein", "Parkbuch", "pig", "kredit leihen bank schulden zinsen", book.call("money")],
		["Ruf und Bewertungen", "Parkbuch", "megaphone", "ruf bewertung bewertungen sterne meinung", book.call("buzz")],
		["Werbung schalten", "Parkbuch", "megaphone", "werbung plakat radio fernsehen mehr besucher", func() -> void:
			h.open_park_book("buzz")
			h._pages.part = "ads"
			h.open_park_book("buzz")],
		["Erfindungen", "Parkbuch", "idea", "erfinden forschung forschen neu labor", book.call("lab")],
		["Hitliste der Bahnen und Buden", "Parkbuch", "trophy", "hitliste beste beliebt einnahmen bahnen", book.call("top")],
		["Mein Team", "Team", "people", "team helfer personal mitarbeiter muede ausbildung lernen", h.team.open.bind("list")],
		["Helfer einstellen", "Team", "plus", "einstellen putzi schraubi wachi flausch winki personal neu helfer", h.team.open.bind("hire")],
		["Kameras ansehen", "Team", "camera", "kamera wache ueberwachung dieb", h.team.open.bind("watch")],
		["Park selbst besuchen", "Erleben", "walk", "besuchen laufen gehen gast spielen mitfahren", h._enter_walk],
		["Feuerwerk und Parade", "Erleben", "firework", "feuerwerk parade feiern fest party", h.open_party],
		["Sammelalbum", "Erleben", "album", "album seltene besucher sammeln", book.call("album")],
		["Stammgäste und Post", "Erleben", "letter", "stammgaeste post postkarte familie freunde", book.call("friends")],
		["Parkliga", "Erleben", "medal", "liga wettbewerb konkurrenz gegner", book.call("league")],
		["Haustier", "Erleben", "heart", "haustier tier ei hund", h.friends.open_egg],
		["Tagesziel", "Oben links", "calendar", "ziel tag aufgabe medaille gold bronze silber wetter", h.open_day],
		["Einstellungen", "Menü", "gear", "einstellungen musik laut leise ton geraeusche stimme lautstaerke grafik ruckelt nacht jahreszeit", h.open_settings],
		["Speichern", "Menü", "save", "speichern sichern", func() -> void: h.toast("Gespeichert!" if Game.save_game() else "Speichern geht hier leider nicht.", "save")],
		["Vollbild", "Oben rechts", "full", "vollbild gross bildschirm fenster", h.full_screen],
		["Wege bauen", "Bauen", "path", "weg wege gehweg strasse laufen", h._on_cat.bind("path")],
		["Versetzen", "Bauen", "hand", "versetzen verschieben umstellen umziehen bewegen anderer platz drehen", h._on_cat.bind("move")],
		["Abreißen", "Bauen", "trash", "abreissen loeschen weg entfernen verkaufen", h._on_cat.bind("trash")],
		["Hauptmenü", "Menü", "home", "hauptmenue beenden start anderer park", func() -> void:
			Game.save_game()
			h.wants_menu.emit()],
	]
	if Game.mode != "visit":
		l.push_back(["Freunde treffen", "Erleben", "globe", "freunde online zusammen mitspieler treffen", h.meet.open])
		l.push_back(["Weltkarte", "Erleben", "map", "welt karte reisen land insel wueste schnee dschungel wolken dino unterwasser", h.map.open])
	if Game.mode != "visit":
		l.push_back(["Theos Weltreise", "Erleben", "ship", "weltreise reise reisekarte herausforderung aufgabe sterne andenken park des tages taeglich", h.tour.open])
	if park_rank():
		l.push_back(["Park-Rang und Karten", "Erleben", "level", "rang karten geschenk balken level stufe", h.tour.cards])
	if Tale.active():
		l.push_back(["Geschichte", "Erleben", "letter", "geschichte kapitel abenteuer aufgabe", h.tale.open_book])
	return l


func open() -> void:
	hud.close_tray()
	hud.show_building(null)
	var wide := hud.root.size.x > 900.0
	var v := hud.saves.page("Finden", 760 if wide else 640)
	_field = BuildUi.field("Zum Beispiel: Klo, teuer, Müll, Musik …", 56.0)
	_field.add_theme_font_size_override("font_size", 22)
	v.add_child(_field)
	_box = UiKit.col(8)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size.y = 400.0 if wide else 720.0
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_box)
	BuildUi.style_scroll(sc)
	v.add_child(sc)
	_field.text_changed.connect(func(t: String) -> void:
		_q = t
		_fill())
	_field.text_submitted.connect(func(_t: String) -> void:
		var f := _find()
		if not f.is_empty():
			(f[0][4] as Callable).call())
	_q = ""
	_fill()
	if Game.touch:
		_field.editable = false
		_field.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed:
				_type())
	else:
		_field.grab_focus.call_deferred()


func _type() -> void:
	Web.ask(hud, "Was suchst du?", _q, func(t: String) -> void:
		_q = t
		if is_instance_valid(_field):
			_field.text = t
			_fill())


## [Name, wo, Zeichen oder "", Bild oder null, Aufruf, Punkte]
func _find() -> Array:
	var out := []
	for e: Array in _places():
		var s := _hit(_q, e[0], e[3])
		if s > 0:
			out.push_back([e[0], e[1], e[2], null, _go.bind(e[0], e[4]), s + 4])
	for id: String in Catalog.ITEMS:
		var d := Catalog.item(id)
		if d.has("tour") and not Game.is_unlocked(id) or Isles.forbids(id) != "" or d.has("isle") and not Game.is_unlocked(id):
			continue
		var s := score(_q, id)
		if s > 0:
			var built := hud.built(id)
			var rail := BuildUi.RAIL.filter(func(r: Array) -> bool: return r[0] == hud.build.tab_of(id))
			var where: String = "Team" if rail.is_empty() else rail[0][1]
			out.push_back([d.name, Loc.f("%s%s", [where, Loc.f(", steht %d-mal im Park", built) if built > 0 else "" if Game.is_unlocked(id) else Loc.f(", ab %d Sternen", int(d.get("stars", 0)))]), "", Catalog.pic(id), _go.bind(id, hud._pick_card.bind(id)), s - (0 if Game.is_unlocked(id) else 30)])
			if built > 0 and s >= 45 and not d.cat in ["staff", "deco"]:
				var b: Building = hud.park.buildings.filter(func(x: Building) -> bool: return x.id == id)[0]
				out.push_back([d.name, "im Park ansehen", "", Catalog.pic(id), _go.bind("", hud.show_spot.bind(b)), s - 3])
	for e: Array in hud.alarm.issues():
		var s := _hit(_q, e[2], e[5])
		if s > 0:
			out.push_back([e[2], Loc.f("jetzt im Park, %d-mal", e[0]) if e[0] > 1 else "jetzt im Park", "pin", null, _go.bind("", hud.show_spot.bind(e[3])), s + 20])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[5] > b[5])
	if not out.is_empty() and out[0][5] > 40:          # gibt es echte Treffer, fallen die vagen weg
		out = out.filter(func(a: Array) -> bool: return a[5] > 14)
	return out


func _go(key: String, cb: Callable) -> void:
	if key != "":
		var l: Array = (Game.stats.get("found", []) as Array).duplicate()
		l.erase(key)
		l.push_front(key)
		Game.stats["found"] = l.slice(0, 6)
	hud.saves.close()
	cb.call()


func _fill() -> void:
	for k in _box.get_children():
		_box.remove_child(k)
		k.queue_free()
	if _q.strip_edges() != "":
		var f := _find()
		if f.is_empty():
			var l := UiKit.label("Dazu finde ich nichts. Versuch es mit einem anderen Wort!", 20, UiKit.SOFT)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.custom_minimum_size.y = 80
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			_box.add_child(l)
		var g := _cols()
		for e: Array in f.slice(0, 16):
			g.add_child(_row(e))
		return
	var last: Array = Game.stats.get("found", [])
	var all := _places()
	if not last.is_empty():
		_title("Zuletzt benutzt")
		var g := _cols()
		for k: String in last:
			var p := all.filter(func(e: Array) -> bool: return e[0] == k)
			if not p.is_empty():
				g.add_child(_row([p[0][0], p[0][1], p[0][2], null, _go.bind(k, p[0][4])]))
			elif Catalog.ITEMS.has(k):
				g.add_child(_row([Catalog.item(k).name, "Bauen", "", Catalog.pic(k), _go.bind(k, hud._pick_card.bind(k))]))
	_title("Wird oft gesucht")
	var g := _cols()
	for k: String in ["Kasse und Eintritt", "Wege bauen", "Helfer einstellen", "Werbung schalten", "Speichern", "Einstellungen", "Stimmung der Besucher", "Weltkarte"]:
		for e: Array in all:
			if e[0] == k and not k in last:
				g.add_child(_row([e[0], e[1], e[2], null, _go.bind(k, e[4])]))


func _title(t: String) -> void:
	_box.add_child(UiKit.label(t, 20, UiKit.BAD, UiKit.bold))


func _cols() -> GridContainer:
	var g := GridContainer.new()
	g.columns = 2 if hud.root.size.x > 900.0 else 1
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	_box.add_child(g)
	return g


func _row(e: Array) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, 64)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	UiKit.style_button(b, UiKit.PAPER, 12, 4)
	var r := UiKit.row(11)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.offset_left = 12
	r.offset_right = -10
	r.offset_bottom = -4
	b.add_child(r)
	r.add_child(UiKit.icon(e[2], 34) if e[2] != "" else UiKit.pic(e[3], 48))
	var c := UiKit.col(-3)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(c)
	for t: Array in [[e[0], 18, UiKit.INK, UiKit.heavy], [e[1], 14, UiKit.SOFT, UiKit.semi]]:
		var l := UiKit.label(t[0], t[1], t[2], t[3])
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		UiKit.fit(l)
		c.add_child(l)
	b.pressed.connect(func() -> void:
		Sfx.ui("click")
		(e[4] as Callable).call())
	return b
