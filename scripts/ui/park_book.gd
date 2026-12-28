class_name ParkBook
extends RefCounted
## Das Parkbuch: Heute, Kasse, Geld, Hitliste und Stimmung, mit Bildern statt Zahlenwüste.

const TABS := [["today", "Heute", "sun"], ["desk", "Kasse", "ticket"], ["money", "Geld", "coin"], ["lab", "Erfinden", "idea"], ["league", "Parkliga", "medal"], ["friends", "Freunde", "letter"], ["album", "Album", "album"], ["top", "Hitliste", "trophy"], ["mood", "Stimmung", "smile"], ["buzz", "Ruf", "megaphone"]]
const IN := [["gate", "Eintritt", "ticket"], ["ride", "Bahnen", "ride"], ["food", "Buden", "burger"], ["game", "Spielbuden", "target"], ["hotel", "Hotels", "bed"], ["prize", "Belohnungen", "medal"], ["travel", "Parken", "ticket"], ["loan", "Geliehen", "pig"], ["post", "Inselpost", "mail"]]
const OUT := [["build", "Bauen", "hammer"], ["wages", "Löhne", "staff"], ["upkeep", "Unterhalt", "wrench"], ["ads", "Werbung", "megaphone"], ["lab", "Erfindungen", "idea"], ["loan", "Kreditrate", "pig"], ["other", "Feiern", "party"]]
const WISH := {
	"toilet": ["toilet", "müssen mal und finden kein Klo", "Bau noch ein Klohäuschen."],
	"thirst": ["drink", "haben Durst", "Bau eine Limobude oder den Saftladen."],
	"hunger": ["burger", "haben Hunger", "Mehr Essensbuden machen satt."],
	"price": ["money", "finden etwas zu teuer", "Schau bei Kasse und Bahnen nach traurigen Gesichtern."],
	"bored": ["sleepy", "langweilen sich", "Eine neue Bahn oder ein Umbau hilft."],
	"dirty": ["trash", "finden es schmutzig", "Stell einen Putzi ein und Müllmonster auf."],
	"thief": ["cry", "wurden von Frechdachsen beklaut", "Ein Wachi passt auf, Kameras helfen ihm."],
	"broken": ["repair", "standen vor einer kaputten Bahn", "Ein Schraubi mehr oder ein eigener Arbeitsbereich hilft."],
	"line": ["clock", "stehen zu lange an", "Mehr Bahnen oder eine zweite Kasse."],
}
const FACE := ["cool", "smile", "meh", "sad"]
const WORD := ["Schnäppchen", "Passt genau", "Ganz schön teuer", "Viel zu teuer"]

var hud: Hud
var park: Park
var live: Array[Callable] = []     ## wird zweimal je Sekunde aufgerufen
var tab := "today"
var when := "today"                ## Geld: today oder last
var list := "ride"                 ## Hitliste: ride, shop, sad
var ever := false
var part := "say"                  ## Ruf: say, ads oder come
var wide := true


func _init(h: Hud) -> void:
	hud = h
	park = h.park


func fill(v: VBoxContainer, t: String, width: float) -> void:
	tab = t
	live.clear()
	wide = width > 820.0
	match t:
		"today": _today(v, width)
		"desk": _desk(v, width)
		"money": _money(v, width)
		"lab": _lab(v, width)
		"league": _league(v, width)
		"friends": hud.friends.page_friends(v, wide)
		"album": hud.friends.page_album(v, wide)
		"top": _top(v, width)
		"mood": _mood(v, width)
		"buzz": _buzz(v, width)


func refresh() -> void:
	for c in live:
		c.call()


# --- Bausteine ----------------------------------------------------------------------------

func _tile(to: Container, icon: String, text: String, get_: Callable, c: Color) -> void:
	var p := UiKit.panel(c, 22, 12)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	(p.get_theme_stylebox("panel") as StyleBoxFlat).shadow_size = 0
	to.add_child(p)
	var r := UiKit.row(10)
	p.add_child(r)
	var ic := UiKit.icon(icon, 54 if wide else 42)
	r.add_child(ic)
	var cv := UiKit.col(-4)
	r.add_child(cv)
	var n := UiKit.label("", 32 if wide else 26, UiKit.INK, UiKit.bold)
	cv.add_child(n)
	cv.add_child(UiKit.label(text, 17, UiKit.SOFT))
	var f := func() -> void:
		var o: Array = get_.call()
		n.text = o[0]
		if o.size() > 1:
			ic.texture = Catalog.icon(o[1])
	f.call()
	live.push_back(f)


func _advice(v: VBoxContainer) -> void:
	var p := UiKit.panel(Color("fff1c4"), 22, 12)
	(p.get_theme_stylebox("panel") as StyleBoxFlat).shadow_size = 0
	v.add_child(p)
	var r := UiKit.row(12)
	p.add_child(r)
	r.add_child(UiKit.pic(load("res://assets/thumbs/bommel.png"), 56))
	var l := UiKit.label("", 20)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size.x = 300
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.add_child(l)
	var f := func() -> void: l.text = advice()
	f.call()
	live.push_back(f)


## Bommels Rat: das Wichtigste zuerst.
func advice() -> String:
	var d := park.director
	var w: Dictionary = d.today.get("wish", {})
	if park.count_cat("ride", true) == 0:
		return "Ohne Bahn kommt fast niemand. Bau zuerst ein Fahrgeschäft an den Weg!"
	if park.desk.mood("day") == 3:
		return "Der Eintritt ist viel zu teuer. Viele drehen an der Kasse wieder um!"
	var broken := park.buildings.filter(func(b: Building) -> bool: return b is Ride and (b as Ride).state == Ride.BROKEN)
	if broken.size() > 1:
		return "%d Bahnen sind kaputt. Mit mehr Schraubis geht es schneller." % broken.size()
	if park.litter_count() > 12:
		return "Es liegt viel Müll herum. Ein Putzi mehr macht alle froher."
	if park.desk.waiting() > 16 and park.desk.level < 3:
		return "An der Kasse stehen %d Leute an. %s hilft!" % [park.desk.waiting(), ["", "Eine zweite Kasse", "Die Schnellkasse"][park.desk.level]]
	var best := ""
	for k: String in w:
		if WISH.has(k) and (best == "" or w[k] > w[best]):
			best = k
	if best != "" and int(w[best]) > 6:
		return "Einige Besucher %s. %s" % [WISH[best][1], WISH[best][2]]
	if park.desk.mood("day") == 0 and Game.guests > 15:
		return "Der Eintritt ist ein Schnäppchen. Du könntest ruhig etwas mehr nehmen."
	if Game.happiness > 80.0:
		return "Alles läuft prima! Deine Besucher sind richtig glücklich."
	return "Sieht gut aus! Mit etwas mehr Deko und Abwechslung steigt die Laune noch weiter."


func _chips(v: Container, opts: Array, now: String, cb: Callable) -> void:
	var r := UiKit.row(8)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	for o: Array in opts:
		r.add_child(UiKit.button(o[1], o[2] if o.size() > 2 else "", UiKit.BLUE if o[0] == now else UiKit.PAPER, cb.bind(o[0]), Vector2(140 if wide else 118, 46) if str(o[1]).length() < 9 else Vector2(180 if wide else 150, 46), 18))


# --- Heute ----------------------------------------------------------------------------------

func _today(v: VBoxContainer, width: float) -> void:
	var g := GridContainer.new()
	g.columns = 4 if wide else 2
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	v.add_child(g)
	var d := park.director
	_tile(g, "people", "Besucher im Park", func() -> Array: return [str(Game.guests)], Color("dff1ff"))
	_tile(g, "smile", "gute Laune", func() -> Array: return ["%d %%" % int(round(Game.happiness)), "smile" if Game.happiness > 62 else "meh" if Game.happiness > 38 else "sad"], Color("fff1c4"))
	_tile(g, "ride", "Mal gefahren", func() -> Array:
		var n := 0
		for b in park.buildings:
			if b is Ride:
				n += b.visits - b.visits0
		return [UiKit.num(n)], Color("ffe3ea"))
	_tile(g, "coin", "heute übrig", func() -> Array:
		var n := Director.total(d.today.get("in")) - Director.total(d.today.get("out"))
		return [("+" if n > 0 else "") + UiKit.num(n)], Color("e2f7e4"))
	v.add_child(UiKit.label("So viele Besucher waren heute da", 20, UiKit.INK, UiKit.bold))
	var c := Chart.new("day", Vector2(0, 210 if wide else 230))
	c.steps = int(Director.DAY / Director.CURVE)
	v.add_child(c)
	var f := func() -> void:
		c.data = d.today.get("curve", [])
		c.before = d.history[-1].get("curve", []) if not d.history.is_empty() else []
		c.queue_redraw()
	f.call()
	live.push_back(f)
	_advice(v)


# --- Kasse ------------------------------------------------------------------------------------

func _desk(v: VBoxContainer, width: float) -> void:
	var d := park.desk
	for id: String in Desk.TICKETS:
		var t: Dictionary = Desk.TICKETS[id]
		var p := UiKit.panel(Color("f7f3fd"), 20, 8)
		(p.get_theme_stylebox("panel") as StyleBoxFlat).shadow_size = 0
		v.add_child(p)
		var box: BoxContainer = UiKit.row(10) if wide else UiKit.col(4)
		p.add_child(box)
		var a := UiKit.row(10)
		a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_child(a)
		a.add_child(UiKit.icon(t.icon, 48))
		var n := UiKit.col(-4)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n.alignment = BoxContainer.ALIGNMENT_CENTER
		a.add_child(n)
		n.add_child(UiKit.label(t.name, 23, UiKit.INK, UiKit.bold))
		var sub := UiKit.label(t.text, 16, UiKit.SOFT)
		n.add_child(sub)
		var b := UiKit.row(8)
		b.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_child(b)
		var face := UiKit.icon("smile", 40)
		var word := UiKit.label("", 16, UiKit.SOFT)
		word.custom_minimum_size.x = 130
		var num := UiKit.label("", 30, UiKit.INK, UiKit.bold)
		num.custom_minimum_size.x = 64
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var st: int = t.step
		var minus := UiKit.button("", "minus", UiKit.BLUE, func() -> void:
			d.set_price(id, int(d.price[id]) - st)
			refresh(), Vector2(56, 50))
		var plus := UiKit.button("", "plus", UiKit.BLUE, func() -> void:
			d.set_price(id, int(d.price[id]) + st)
			refresh(), Vector2(56, 50))
		b.add_child(minus)
		b.add_child(num)
		b.add_child(plus)
		b.add_child(face)
		b.add_child(word)
		var tog: Button
		if id != "day":
			tog = UiKit.button("An", "", UiKit.GREEN, func() -> void:
				d.on[id] = not d.on[id]
				refresh(), Vector2(74, 50), 19)
			b.add_child(tog)
		elif wide:
			var gap := Control.new()
			gap.custom_minimum_size.x = 74
			b.add_child(gap)
		var f := func() -> void:
			var m := d.mood(id)
			num.text = str(d.price[id])
			face.texture = Catalog.icon(FACE[m])
			word.text = WORD[m]
			sub.text = "%s  Heute: %d" % [t.text, int(d.today.get(id, 0))]
			var on: bool = d.on[id]
			for c: Control in [minus, plus, num, face, word]:
				c.modulate.a = 1.0 if on else 0.35
			if tog and tog.text != ("An" if on else "Aus"):
				tog.text = "An" if on else "Aus"
				UiKit.style_button(tog, UiKit.GREEN if on else UiKit.GREY)
		f.call()
		live.push_back(f)
	var info := UiKit.label("", 18, UiKit.SOFT)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(info)
	var fi := func() -> void:
		var s := "Gerade stehen %d Leute an." % d.waiting()
		if int(d.today.get("away", 0)) > 0:
			s += " %d fanden es heute zu teuer und sind umgekehrt." % int(d.today.away)
		info.text = s
	fi.call()
	live.push_back(fi)
	var r: BoxContainer = UiKit.row(10) if wide else UiKit.col(8)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	r.add_child(UiKit.button("Selbst kassieren!", "coin", UiKit.PINK, hud.start_till, Vector2(260, 62), 22))
	r.add_child(UiKit.button("Preise wie Bommel", "magic", UiKit.YELLOW, func() -> void:
		d.use_tips()
		refresh(), Vector2(260, 62), 21, "Bommel stellt faire Preise ein"))
	if d.level < 3:
		r.add_child(UiKit.button("%s  %s" % [["", "Zweite Kasse", "Schnellkasse"][d.level], UiKit.num(Desk.COST[d.level])], "level", UiKit.GREEN, func() -> void:
			if not Game.can_pay(Desk.COST[d.level]):
				hud.toast("Dafür brauchst du %s Münzen." % UiKit.num(Desk.COST[d.level]), "money")
				Sfx.ui("error")
			elif d.upgrade():
				hud.toast("Jetzt geht es an der Kasse schneller!", "ticket")
				hud.open_park_book.call_deferred("desk"), Vector2(290, 62), 21))


# --- Geld --------------------------------------------------------------------------------------

func _money(v: VBoxContainer, width: float) -> void:
	var d := park.director
	_chips(v, [["today", "Heute"], ["last", "Gestern"]], when, func(k: String) -> void:
		when = k
		hud.open_park_book("money"))
	var get_ := func() -> Dictionary:
		if when == "today":
			return d.today
		return d.history[-1] if not d.history.is_empty() else {}
	var cols: BoxContainer = UiKit.row(16) if wide else UiKit.col(8)
	v.add_child(cols)
	for side: Array in [["in", "Das kam rein", IN, Color("2f7fd6")], ["out", "Das ging raus", OUT, Color("e2793a")]]:
		var c := UiKit.col(5)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cols.add_child(c)
		var hr := UiKit.row(8)
		c.add_child(hr)
		var h := UiKit.label(side[1], 21, UiKit.INK, UiKit.bold)
		h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hr.add_child(h)
		var sum := UiKit.label("", 23, UiKit.INK, UiKit.bold)
		hr.add_child(sum)
		live.push_back(func() -> void: sum.text = UiKit.num(Director.total(get_.call().get(side[0]))))
		for e: Array in side[2]:
			var r := UiKit.row(8)
			c.add_child(r)
			r.add_child(UiKit.icon(e[2], 30))
			var l := UiKit.label(e[1], 18)
			l.custom_minimum_size.x = 112
			r.add_child(l)
			var b := UiKit.bar(0.0, side[3], 120, 18)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			r.add_child(b)
			var n := UiKit.label("", 18, UiKit.INK, UiKit.bold)
			n.custom_minimum_size.x = 66
			n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			r.add_child(n)
			live.push_back(func() -> void:
				# beide Seiten mit demselben Maßstab, damit man sie vergleichen kann
				var big := 1.0
				for q: String in ["in", "out"]:
					var dd: Variant = get_.call().get(q)
					if dd is Dictionary:
						for k: String in dd:
							big = maxf(big, dd[k])
				var x := int((get_.call().get(side[0], {}) as Dictionary).get(e[0], 0))
				b.value = x / big
				r.visible = x > 0 or e in side[2].slice(0, 3)
				n.text = UiKit.num(x))
	var p := UiKit.panel(Color("e2f7e4"), 20, 8)
	(p.get_theme_stylebox("panel") as StyleBoxFlat).shadow_size = 0
	v.add_child(p)
	var pr := UiKit.row(10)
	pr.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(pr)
	var face := UiKit.icon("smile", 40)
	pr.add_child(face)
	var left := UiKit.label("", 24, UiKit.INK, UiKit.bold)
	pr.add_child(left)
	live.push_back(func() -> void:
		var n := Director.total(get_.call().get("in")) - Director.total(get_.call().get("out"))
		face.texture = Catalog.icon("smile" if n >= 0 else "meh")
		left.text = ("Übrig geblieben: %s Münzen" if n >= 0 else "Mehr ausgegeben als eingenommen: %s Münzen") % UiKit.num(absi(n)))
	hud.team.bank_page(v, wide)
	v.add_child(UiKit.label("Was an den letzten Tagen übrig blieb", 19, UiKit.INK, UiKit.bold))
	var ch := Chart.new("cols", Vector2(0, 150))
	for h: Dictionary in d.history.slice(-10):
		ch.data.push_back({"day": int(h.day), "v": float(Director.total(h.get("in")) - Director.total(h.get("out")))})
	v.add_child(ch)
	refresh()


# --- Erfinden ------------------------------------------------------------------------------------

func _lab(v: VBoxContainer, width: float) -> void:
	var q := park.research
	if q.labs().is_empty():
		var c := UiKit.col(10)
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(c)
		var p := UiKit.pic(load("res://assets/thumbs/lab.png"), 190)
		p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		c.add_child(p)
		var l := UiKit.label("Professor Uhu braucht zuerst eine Werkstatt.\nDu findest sie bei den Helfern%s." % ("" if Game.is_unlocked("lab") else ", ab 2 Sternen"), 21)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
		if Game.is_unlocked("lab"):
			var b := UiKit.button("Werkstatt bauen", "idea", UiKit.GREEN, func() -> void:
				hud.close_park_book()
				hud._pick_card("lab"), Vector2(280, 62), 22)
			b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			c.add_child(b)
		return
	if q.busy():
		var id := q.now
		var c := UiKit.col(8)
		v.add_child(c)
		var h := UiKit.label("Professor Uhu tüftelt an: %s" % Research.title(id), 25, UiKit.INK, UiKit.bold)
		h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(h)
		var p := _inv_pic(id, 170)
		c.add_child(p)
		var bar := UiKit.bar(0.0, UiKit.GREEN, 420, 30)
		bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		c.add_child(bar)
		var l := UiKit.label("", 19, UiKit.SOFT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
		live.push_back(func() -> void:
			if q.now != id:
				hud.open_park_book.call_deferred("lab")
				return
			bar.value = q.share()
			p.modulate = Color(0.25, 0.2, 0.4, 0.5).lerp(Color.WHITE, q.share())
			l.text = "Fertig zu %d %%" % int(q.share() * 100.0) + ("" if q.speed() > 0.0 else ". Die Werkstatt ist gerade zu!"))
	else:
		var l := UiKit.label("Was soll Professor Uhu als Nächstes erfinden?", 24, UiKit.INK, UiKit.bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		var r: BoxContainer = UiKit.row(14) if wide else UiKit.col(10)
		r.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(r)
		var list_ := q.offers()
		if list_.is_empty():
			l.text = "Unglaublich! Alles ist schon erfunden."
		for id: String in list_:
			r.add_child(_inv_card(id))
		var s := UiKit.button("Andere Vorschläge", "rotate", UiKit.PAPER, func() -> void:
			q.shuffle()
			hud.open_park_book("lab"), Vector2(270, 50), 19)
		s.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(s)
	var got := q.done.keys()
	if not got.is_empty():
		v.add_child(UiKit.label("Schon erfunden: %d" % got.size(), 18, UiKit.SOFT))
		var g := GridContainer.new()
		g.columns = 14 if wide else 9
		v.add_child(g)
		for id: String in got:
			var p := _inv_pic(id, 48)
			p.tooltip_text = "%s: %s" % [Research.title(id), Research.text(id)]
			p.mouse_filter = Control.MOUSE_FILTER_PASS
			g.add_child(p)
	refresh()


func _inv_pic(id: String, size: int) -> TextureRect:
	var p := UiKit.pic(Catalog.icon(Research.IDEAS[id][1]) if Research.IDEAS.has(id) else Catalog.pic(id), size)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return p


func _inv_card(id: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(286, 272) if wide else Vector2(400, 128)
	UiKit.style_button(b, Color("fff1c4") if Research.IDEAS.has(id) else Color("eaf6ff"), 26, 10)
	var box: BoxContainer = UiKit.col(4) if wide else UiKit.row(12)
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 10
	box.offset_right = -10
	box.offset_top = 6
	box.offset_bottom = -12
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	b.add_child(box)
	box.add_child(_inv_pic(id, 116 if wide else 92))
	var t := UiKit.col(2)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(t)
	for e: Array in [[Research.title(id), 22, UiKit.INK], [Research.text(id), 16, UiKit.SOFT]]:
		var l := UiKit.label(e[0], e[1], e[2], UiKit.bold if e[1] > 20 else null)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.add_child(l)
	var c := UiKit.row(4)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	t.add_child(c)
	c.add_child(UiKit.icon("coin", 24))
	c.add_child(UiKit.label(UiKit.num(Research.cost(id)), 20, UiKit.INK if Game.can_pay(Research.cost(id)) else Color("e2455a"), UiKit.bold))
	b.pressed.connect(func() -> void:
		if park.research.start(id):
			Sfx.ui("star")
			hud.toast("Professor Uhu legt los!", "idea")
			hud.open_park_book("lab")
		else:
			Sfx.ui("error")
			hud.toast("Dafür brauchst du %s Münzen." % UiKit.num(Research.cost(id)), "money"))
	return b


# --- Parkliga ------------------------------------------------------------------------------------

func _league(v: VBoxContainer, _width: float) -> void:
	var g := park.league
	if Game.free_mode():
		v.add_child(UiKit.label("Die Parkliga gibt es im Abenteuer.", 22, UiKit.SOFT))
		return
	var box: BoxContainer = UiKit.row(16) if wide else UiKit.col(10)
	v.add_child(box)
	var t := UiKit.col(4)
	box.add_child(t)
	for i in g.table.size():
		var id: String = g.table[i]
		var me := id == "me"
		var p := UiKit.panel(UiKit.YELLOW if me else (Color("ffe3c2") if g.on and id == g.foe else Color("eef4fb")), 14, 4)
		p.custom_minimum_size.x = 330 if wide else 460
		var r := UiKit.row(8)
		p.add_child(r)
		var no := UiKit.label(str(i + 1), 20, UiKit.INK, UiKit.bold)
		no.custom_minimum_size.x = 26
		no.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		r.add_child(no)
		r.add_child(UiKit.icon("star" if me else League.PARKS[id][1], 30))
		r.add_child(UiKit.label(Game.park_name if me else League.PARKS[id][0], 19, UiKit.INK, UiKit.bold if me else null))
		t.add_child(p)
	var c := UiKit.col(8)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(c)
	if not g.on:
		var n := g.next_in()
		var foe: Array = League.PARKS[g.rival()]
		var r := UiKit.row(10)
		c.add_child(r)
		r.add_child(UiKit.icon(foe[1], 74))
		var l := UiKit.label("%s:\n„%s“" % [foe[2], foe[4][0]], 20)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(l)
		c.add_child(_para("Der nächste Wettbewerb ist %s. %s Wer gewinnt, rückt einen Platz nach oben." % ["morgen" if n == 1 else "in %d Tagen" % (n if n > 0 else 3), "Du verteidigst Platz 1!" if g.place() == 1 else "Dein Gegner ist %s." % foe[0]]))
		c.add_child(_para("Gewonnene Pokale: %d" % g.cups))
		return
	var f: Array = League.PARKS[g.foe]
	c.add_child(UiKit.label(League.KINDS[g.kind][0], 25, UiKit.INK, UiKit.bold))
	var bars := []
	for e: Array in [[Game.park_name, "star", UiKit.GREEN], [f[0], f[1], UiKit.PINK]]:
		var r := UiKit.row(8)
		c.add_child(r)
		r.add_child(UiKit.icon(e[1], 40))
		var b := UiKit.bar(0.0, e[2], 250, 28)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(b)
		var l := UiKit.label("", 21, UiKit.INK, UiKit.bold)
		l.custom_minimum_size.x = 82
		r.add_child(l)
		bars.push_back([b, l])
	var say := _para("%s: „%s“" % [f[2], g.say()])
	c.add_child(say)
	live.push_back(func() -> void:
		var a := g.mine()
		var o := g.theirs()
		var top := maxf(1.0, maxf(maxf(a, o), g.target))
		if g.kind in ["mood", "clean"]:
			top = 100.0
		for k in 2:
			var x: float = [a, o][k]
			bars[k][0].value = x / top
			bars[k][1].text = UiKit.num(int(x)) + (" %" if g.kind in ["mood", "clean"] else ""))
	c.add_child(UiKit.label("Hilfe für heute", 18, UiKit.SOFT))
	var hr := GridContainer.new()
	hr.columns = 2
	hr.add_theme_constant_override("h_separation", 8)
	hr.add_theme_constant_override("v_separation", 8)
	c.add_child(hr)
	for id: String in League.HELP:
		var h: Array = League.HELP[id]
		var used := g.used.has(id)
		var b := UiKit.button("%s\n%s" % [h[0], "läuft!" if used else UiKit.num(g.help_cost(id))], h[1], UiKit.GREEN if used else UiKit.PAPER, func() -> void:
			if g.used.has(id):
				return
			if g.help(id):
				Sfx.ui("star")
				hud.toast("%s: %s!" % [h[0], h[3]], h[1])
				hud.open_park_book("league")
			else:
				Sfx.ui("error")
				hud.toast("Dafür brauchst du %s Münzen." % UiKit.num(g.help_cost(id)), "money"), Vector2(214, 64), 17, h[3])
		hr.add_child(b)
	refresh()


func _para(text: String) -> Label:
	var l := UiKit.label(text, 19, UiKit.SOFT)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


# --- Hitliste ------------------------------------------------------------------------------------

func _top(v: VBoxContainer, width: float) -> void:
	_chips(v, [["ride", "Bahnen", "ride"], ["shop", "Buden", "burger"], ["sad", "Leer", "sleepy"]], list, func(k: String) -> void:
		list = k
		hud.open_park_book("top"))
	var all := park.buildings.filter(func(b: Building) -> bool: return (b is Ride if list == "ride" else b is Shop if list == "shop" else (b is Ride or b is Shop)) and b.id != "toilet")
	var count := func(b: Building) -> int: return b.visits if ever else b.visits - b.visits0
	all.sort_custom(func(a: Building, b: Building) -> bool: return count.call(a) > count.call(b) if list != "sad" else count.call(a) < count.call(b))
	if all.is_empty():
		var l := UiKit.label("Hier ist noch nichts gebaut.", 22, UiKit.SOFT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	var most := 1.0
	for b: Building in all:
		most = maxf(most, count.call(b))
	for i in mini(5, all.size()):
		var b: Building = all[i]
		var r := UiKit.row(10)
		v.add_child(r)
		var place := UiKit.label("%d." % (i + 1), 26, UiKit.INK, UiKit.bold)
		place.custom_minimum_size.x = 38
		if list == "sad":
			r.add_child(UiKit.icon("sleepy", 38))
		elif i == 0:
			r.add_child(UiKit.icon("trophy", 38))
		else:
			r.add_child(place)
		r.add_child(UiKit.pic(load("res://assets/thumbs/%s.png" % b.id), 58))
		var c := UiKit.col(1)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		r.add_child(c)
		c.add_child(UiKit.label(b.title(), 20, UiKit.INK, UiKit.bold))
		var bar := UiKit.bar(0.0, Color("2f7fd6"), 120, 14)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.add_child(bar)
		var n := UiKit.label("", 18)
		n.custom_minimum_size.x = 96
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		r.add_child(n)
		if wide:
			r.add_child(UiKit.icon("coin", 26))
			var m := UiKit.label("", 18)
			m.custom_minimum_size.x = 66
			r.add_child(m)
			live.push_back(func() -> void:
				if is_instance_valid(b):
					m.text = UiKit.num(b.income if ever else b.income - b.income0))
		live.push_back(func() -> void:
			if is_instance_valid(b):
				var x: int = count.call(b)
				bar.value = x / most
				n.text = "%s %s" % [UiKit.num(x), "Gast" if x == 1 else "Gäste"])
		r.add_child(UiKit.button("", "search", UiKit.PAPER, func() -> void:
			if is_instance_valid(b):
				hud.close_park_book()
				hud.rig.focus = b.position
				hud.rig.dist = minf(hud.rig.dist, 30.0)
				hud.show_building(b), Vector2(50, 46), 18, "Hinfliegen"))
	_chips(v, [["today", "Heute"], ["ever", "Seit Eröffnung"]], "ever" if ever else "today", func(k: String) -> void:
		ever = k == "ever"
		hud.open_park_book("top"))
	refresh()


# --- Stimmung ---------------------------------------------------------------------------------------

func _mood(v: VBoxContainer, width: float) -> void:
	v.add_child(UiKit.label("So geht es deinen Besuchern gerade", 20, UiKit.INK, UiKit.bold))
	var g := GridContainer.new()
	g.columns = 20 if wide else 10
	g.add_theme_constant_override("h_separation", 4)
	g.add_theme_constant_override("v_separation", 4)
	v.add_child(g)
	var faces: Array[TextureRect] = []
	for i in 20:
		var ic := UiKit.icon("smile", 38 if wide else 46)
		ic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		faces.push_back(ic)
		g.add_child(ic)
	var l := UiKit.label("", 18, UiKit.SOFT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var f := func() -> void:
		var n := [0, 0, 0]
		for q in park.crowd.list:
			if q.inside() and not q.is_player:
				n[0 if q.happy > 62.0 else 1 if q.happy > 38.0 else 2] += 1
		var all: int = maxi(1, n[0] + n[1] + n[2])
		var a := int(round(20.0 * n[0] / all))
		var b := mini(20 - a, int(ceil(20.0 * n[1] / all)))
		for i in 20:
			faces[i].texture = Catalog.icon("smile" if i < a else "meh" if i < a + b else "sad")
		l.text = "%d sind fröhlich, %d geht so, %d sind traurig" % n
	f.call()
	live.push_back(f)
	v.add_child(UiKit.label("Das wünschen sie sich heute", 20, UiKit.INK, UiKit.bold))
	var box := UiKit.col(7)
	v.add_child(box)
	var w: Dictionary = park.director.today.get("wish", {})
	var keys := w.keys().filter(func(k: String) -> bool: return WISH.has(k))
	keys.sort_custom(func(a: String, b: String) -> bool: return w[a] > w[b])
	if keys.is_empty():
		box.add_child(UiKit.label("Niemand beschwert sich. Super gemacht!", 20, UiKit.SOFT))
	for k: String in keys.slice(0, 5):
		var r := UiKit.row(10)
		box.add_child(r)
		r.add_child(UiKit.icon(WISH[k][0], 40))
		var n := UiKit.label("%s-mal" % UiKit.num(int(w[k])), 21, UiKit.INK, UiKit.bold)
		n.custom_minimum_size.x = 84
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		r.add_child(n)
		var c := UiKit.col(-3)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(c)
		c.add_child(UiKit.label("Besucher %s" % WISH[k][1], 19))
		c.add_child(UiKit.label(WISH[k][2], 16, UiKit.SOFT))
	_advice(v)


# --- Ruf: Bewertungen, Werbung, Andrang -----------------------------------------------------

func _buzz(v: VBoxContainer, width: float) -> void:
	_chips(v, [["say", "Bewertungen", "star"], ["ads", "Werbung", "megaphone"], ["come", "Andrang", "people"]], part, func(p: String) -> void:
		part = p
		hud.open_park_book("buzz"))
	match part:
		"say": _say(v)
		"ads": _ads(v)
		"come": _come(v, width)


static func stars(n: float, size: int) -> HBoxContainer:
	var r := UiKit.row(1)
	for i in 5:
		var s := UiKit.icon("star", size)
		s.modulate.a = 1.0 if n >= i + 0.75 else 0.62 if n >= i + 0.25 else 0.16
		r.add_child(s)
	return r


func _say(v: VBoxContainer) -> void:
	var b := park.buzz
	if b.posts.is_empty():
		v.add_child(_para("Noch hat niemand etwas geschrieben. Wer nach Hause geht, bewertet deinen Park: was toll war und was genervt hat."))
		return
	var head := UiKit.row(14)
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(head)
	head.add_child(UiKit.label(("%.1f" % b.rating).replace(".", ","), 44, UiKit.INK, UiKit.bold))
	var hc := UiKit.col(-2)
	hc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(hc)
	hc.add_child(stars(b.rating, 32))
	hc.add_child(UiKit.label("%s Bewertungen" % UiKit.num(b.votes), 16, UiKit.SOFT))
	# Lob und Ärger nebeneinander
	var two: Container = UiKit.row(10) if wide else UiKit.col(8)
	v.add_child(two)
	for nice: bool in [true, false]:
		var p := UiKit.panel(Color("e2f7e4") if nice else Color("ffe3ea"), 20, 12)
		(p.get_theme_stylebox("panel") as StyleBoxFlat).shadow_size = 0
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		two.add_child(p)
		var c := UiKit.col(5)
		p.add_child(c)
		c.add_child(UiKit.label("Das loben sie" if nice else "Das nervt sie", 19, UiKit.INK, UiKit.bold))
		var t := b.top(nice)
		if t.is_empty():
			c.add_child(UiKit.label("Noch nichts Besonderes." if nice else "Nichts! Weiter so.", 17, UiKit.SOFT))
		for k: String in t:
			var r := UiKit.row(8)
			c.add_child(r)
			r.add_child(UiKit.pic(load("res://assets/thumbs/%s.png" % k.get_slice(":", 1)), 40) if ":" in k else UiKit.icon(b.icon_of(k, nice), 32))
			var tc := UiKit.col(-3)
			tc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			r.add_child(tc)
			var n := b.name_of(k) if nice else str(Buzz.BAD[k][1])
			tc.add_child(UiKit.label(n.left(1).to_upper() + n.substr(1), 18))
			if not nice:
				var h := _para(Buzz.BAD[k][3])
				h.add_theme_font_size_override("font_size", 15)
				h.add_theme_color_override("font_color", UiKit.SOFT)
				tc.add_child(h)
	for e: Dictionary in b.posts.slice(0, 12):
		v.add_child(_post(e))
	b.read()


func _post(e: Dictionary) -> Control:
	var p := UiKit.panel(Color("ffffff"), 20, 10)
	var box := p.get_theme_stylebox("panel") as StyleBoxFlat
	box.shadow_size = 0
	if e.get("new", false):
		box.border_color = UiKit.YELLOW
		box.set_border_width_all(3)
	var r := UiKit.row(12)
	p.add_child(r)
	var n := int(e.stars)
	r.add_child(UiKit.icon("smile" if n >= 4 else "meh" if n == 3 else "sad", 46))
	var c := UiKit.col(0)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(c)
	var top := UiKit.row(8)
	c.add_child(top)
	top.add_child(UiKit.label(str(e.who), 18, UiKit.INK, UiKit.bold))
	top.add_child(stars(n, 20))
	var day := park.director.day_no - int(e.day)
	top.add_child(UiKit.label("heute" if day <= 0 else "gestern" if day == 1 else "vor %d Tagen" % day, 15, UiKit.SOFT))
	c.add_child(_para(str(e.text)))
	var l := UiKit.row(3)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.add_child(l)
	l.add_child(UiKit.icon("heart", 22))
	l.add_child(UiKit.label(str(int(e.likes)), 16, UiKit.SOFT))
	return p


func _ads(v: VBoxContainer) -> void:
	var b := park.buzz
	v.add_child(_para("Werbung holt für kurze Zeit mehr Leute. Dieselbe Werbung direkt noch mal wirkt schwächer."))
	var w := b.warning()
	if w != "":
		var wp := UiKit.panel(Color("ffe3ea"), 20, 10)
		(wp.get_theme_stylebox("panel") as StyleBoxFlat).shadow_size = 0
		v.add_child(wp)
		var wr := UiKit.row(10)
		wp.add_child(wr)
		wr.add_child(UiKit.icon("warn", 38))
		var wl := _para(w)
		wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wr.add_child(wl)
	for k: String in Buzz.ADS:
		var a: Array = Buzz.ADS[k]
		var on := b.running(k)
		var p := UiKit.panel(Color("fff1c4") if on else Color("ffffff"), 20, 12)
		(p.get_theme_stylebox("panel") as StyleBoxFlat).shadow_size = 0
		v.add_child(p)
		var r := UiKit.row(12)
		p.add_child(r)
		r.add_child(UiKit.icon(a[1], 48))
		var c := UiKit.col(0)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.add_child(c)
		var g := int(round((float(b.ads.get(k + "_g", 0.0)) if on else b.gain(k)) * 100.0))
		c.add_child(UiKit.label("%s: etwa %s%d %% Gäste" % [a[0], "+" if g >= 0 else "", g], 20, UiKit.INK if g >= 0 else UiKit.PINK, UiKit.bold))
		c.add_child(_para(a[6]))
		if on:
			var left := UiKit.label("", 18, UiKit.INK, UiKit.bold)
			left.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			r.add_child(left)
			var f := func() -> void: left.text = "läuft noch %d %%" % int(100.0 * maxf(0.0, float(b.ads[k]) - b.now()) / (float(a[4]) * Director.DAY))
			f.call()
			live.push_back(f)
		else:
			var price := b.price(k)
			var bt := UiKit.button(UiKit.num(price), "coin", UiKit.GREEN if Game.can_pay(price) else UiKit.PAPER, func() -> void:
				if b.book(k):
					Sfx.ui("fanfare")
					hud.open_park_book("buzz")
				else:
					Sfx.ui("uh"), Vector2(150, 56), 20)
			bt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bt.disabled = Game.mode == "visit" or not Game.can_pay(price)
			r.add_child(bt)


## Warum kommen gerade so viele und nicht mehr?
func _come(v: VBoxContainer, _width: float) -> void:
	var o := park.crowd.pulls()
	v.add_child(UiKit.label("So viele Leute lockt dein Park an", 20, UiKit.INK, UiKit.bold))
	var most: float = maxf(1.0, maxf(o.rides, maxf(o.shops, maxf(o.deco, o.stay))))
	for e: Array in [["ride", "Bahnen", o.rides], ["shop", "Buden", o.shops], ["deco", "Deko und Themen", o.deco], ["hotel", "Hotels und Anreise", o.stay]]:
		var r := UiKit.row(10)
		v.add_child(r)
		r.add_child(UiKit.icon(e[0], 34))
		var l := UiKit.label(e[1], 18)
		l.custom_minimum_size.x = 190
		r.add_child(l)
		var bar := UiKit.bar(float(e[2]) / most, UiKit.BLUE, 120, 18)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(bar)
		var n := UiKit.label(str(int(e[2])), 18, UiKit.INK, UiKit.bold)
		n.custom_minimum_size.x = 52
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		r.add_child(n)
	v.add_child(UiKit.label("Das macht mehr oder weniger daraus", 20, UiKit.INK, UiKit.bold))
	var g := GridContainer.new()
	g.columns = 5 if wide else 3
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	for e: Array in [["smile", "Laune", o.mood], ["ticket", "Eintritt", o.gate], ["star", "Ruf", o.fame], ["megaphone", "Werbung", o.ads], ["party", "Feste und mehr", o.more]]:
		var pc := int(round((float(e[2]) - 1.0) * 100.0))
		_tile(g, e[0], e[1], func() -> Array: return [("+" if pc > 0 else "") + "%d %%" % pc], Color("e2f7e4") if pc > 0 else Color("ffe3ea") if pc < 0 else Color("f3ecdd"))
	var full: bool = int(o.want) >= int(o.cap)
	v.add_child(_para("Zusammen möchten %d Leute hier sein, Platz ist für %d. Jetzt sind %d da." % [int(o.want), int(o.cap), Game.guests]))
	var tip := "Dein Park ist voll! " + ("Eine größere Insel macht Platz für mehr." if Park.land < 3 and Look.level > 1 else "Auf diesem Gerät ist hier Schluss, damit alles flüssig bleibt." if park.crowd.cap() < Crowd.ROOM[clampi(Park.land, 0, 3)] else "Mehr passen wirklich nicht hinein. Jetzt zählen gute Laune und Einnahmen.") if full else ""
	if tip == "":
		tip = "Eine neue Art von Bahn lockt voll an, eine zweite von derselben Art nur noch halb. " + ("Du hast %d doppelte." % int(o.same) if int(o.same) > 0 else "Bei dir ist jede anders, prima!")
		if float(o.mood) < 1.1:
			tip = "Bessere Laune bringt gerade am meisten. Unter „Bewertungen“ steht, was die Leute nervt."
	v.add_child(_para(tip))
