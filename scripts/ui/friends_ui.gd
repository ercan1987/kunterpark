class_name FriendsUi
extends RefCounted
## Postkarten, seltene Besucher, Haustier, Parade zusammenstellen, Namen vergeben.

signal travel(s: Dictionary)

var hud: Hud
var park: Park


func _init(h: Hud) -> void:
	hud = h


func setup() -> void:
	park = hud.park
	Game.post_came.connect(_post_news)
	Game.egg_touched.connect(open_egg)
	Game.rare_met.connect(spot)
	hud.tools.hud_tap = _tap


func _tap(at: Vector3) -> bool:
	if hud.tale.tap(at):
		return true
	if park.pet.visible and Vector2(at.x - park.pet.position.x, at.z - park.pet.position.z).length() < 1.3:
		if Pet.have():
			open_pet()
		else:
			open_egg()
		return true
	return false


func spot(g: Guest) -> void:
	var t := Rares.spot(g)
	if t != "":
		Sfx.ui("star")
		hud.toast(t, Rares.LIST[g.rare][1], 5.0)
		Fx.burst(park, g.pos + Vector3.UP * 1.4, "confetti", 0.8)


# --- Post --------------------------------------------------------------------------------------

func _post_news() -> void:
	var n := Regulars.unread()
	if n == 0:
		hud.days.drop("post")
		return
	hud.days.note("post", Loc.f("Post von Familie %s!", Game.post[0].from) if n == 1 else Loc.f("%d neue Postkarten!", n), "letter", Color("fde0d2"), func() -> void: open_card(_first_new()))
	Sfx.ui("page")


func _first_new() -> int:
	for i in range(Game.post.size() - 1, -1, -1):
		if Game.post[i].new:
			return i
	return 0


func open_card(i: int) -> void:
	if i >= Game.post.size():
		return
	var c: Dictionary = Game.post[i]
	c.new = false
	var wide := hud.root.size.x > 900.0
	var v := hud.saves.page("Postkarte", 700 if wide else 500)
	var p := UiKit.panel(Color("fffaf0"), 14, 16)
	v.add_child(p)
	var box: BoxContainer = UiKit.row(18) if wide else UiKit.col(8)
	p.add_child(box)
	var pic := UiKit.panel(Color("e0efec"), 10, 6)
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(pic)
	pic.add_child(UiKit.pic(Catalog.pic(c.pic), 210 if wide else 150) if Catalog.ITEMS.has(c.pic) else UiKit.icon("heart", 210 if wide else 150))
	var t := UiKit.col(8)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(t)
	var top := UiKit.row(8)
	t.add_child(top)
	var hi := UiKit.label(Loc.f("Liebes %s!", Game.park_name) if Game.park_name != "Mein Park" else "Lieber Parkchef!", 22, UiKit.INK, UiKit.bold)
	hi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(hi)
	top.add_child(UiKit.icon("smile" if int(c.get("mood", 70)) > 60 else "meh", 48))
	var l := UiKit.label(c.text, 22)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.add_child(l)
	var by := UiKit.label(Loc.f("Eure Familie %s", c.from), 20, Color("c4322a"), UiKit.bold)
	by.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	t.add_child(by)
	var f := Regulars.find(int(c.id))
	if not f.is_empty():
		var hr := UiKit.row(2)
		hr.alignment = BoxContainer.ALIGNMENT_END
		for k in 5:
			var h := UiKit.icon("heart", 24)
			h.modulate = Color.WHITE if k < int(f.hearts) else Color(0.4, 0.35, 0.5, 0.25)
			hr.add_child(h)
		t.add_child(hr)
	var r := UiKit.row(12)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	if int(c.coins) > 0:
		var n := int(c.coins)
		c.coins = 0
		Game.earn(n, "prize")
		Sfx.ui("fanfare")
		r.add_child(UiKit.icon("coin", 36))
		r.add_child(UiKit.label(Loc.f("+%s", UiKit.num(n)), 25, UiKit.INK, UiKit.bold))
	var more := Regulars.unread()
	r.add_child(UiKit.button(Loc.f("Nächste Karte (%d)", more) if more > 0 else "Schön!", "letter" if more > 0 else "heart", UiKit.GREEN, func() -> void:
		hud.saves.close()
		if more > 0:
			open_card(_first_new())
		elif hud._ledger:
			hud.open_park_book("friends"), Vector2(280, 62), 21))
	_post_news()


## Seite „Freunde“ im Parkbuch
func page_friends(v: VBoxContainer, wide: bool) -> void:
	var all := Regulars.here_now()
	if all.is_empty():
		v.add_child(_para("Noch keine Stammgäste. Wenn eine Familie glücklich nach Hause geht, kommt sie vielleicht wieder und schreibt dir!"))
		return
	var g := GridContainer.new()
	g.columns = 3 if wide else 2
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	for f: Dictionary in all:
		var p := UiKit.panel(Color("ffffff"), 18, 9)
		p.custom_minimum_size.x = 302 if wide else 262
		g.add_child(p)
		var r := UiKit.row(8)
		p.add_child(r)
		r.add_child(UiKit.pic(Catalog.pic(f.fav), 60) if str(f.fav) != "" else UiKit.icon("people", 60))
		var c := UiKit.col(-2)
		r.add_child(c)
		c.add_child(UiKit.label(Loc.f("Fam. %s", f.name), 17, UiKit.INK, UiKit.bold))
		var hr := UiKit.row(1)
		for k in 5:
			var h := UiKit.icon("heart", 19)
			h.modulate = Color.WHITE if k < int(f.hearts) else Color(0.4, 0.35, 0.5, 0.25)
			hr.add_child(h)
		c.add_child(hr)
		c.add_child(UiKit.label(Loc.f("%d-mal da", f.visits) if str(f.wish) == "" else Loc.f("Wunsch: %s", Catalog.item(f.wish).name), 14, UiKit.SOFT if str(f.wish) == "" else Color("c4322a")))
	if Game.post.is_empty():
		return
	v.add_child(UiKit.label("Postkasten", 21, UiKit.INK, UiKit.bold))
	var pg := GridContainer.new()
	pg.columns = 8 if wide else 5
	pg.add_theme_constant_override("h_separation", 8)
	pg.add_theme_constant_override("v_separation", 8)
	v.add_child(pg)
	for i in Game.post.size():
		var c: Dictionary = Game.post[i]
		var b := UiKit.button("", "letter", Color("fde0d2") if c.new else UiKit.PAPER, open_card.bind(i), Vector2(98, 74), 14, Loc.f("Familie %s, Tag %d", [c.from, c.day]))
		if Catalog.ITEMS.has(c.pic) and not c.new:
			b.icon = Catalog.pic(c.pic)
		pg.add_child(b)


## Seite „Album“ im Parkbuch
func page_album(v: VBoxContainer, wide: bool) -> void:
	v.add_child(_para(Loc.f("Seltene Besucher: %d von %d entdeckt. Wenn über jemandem Sterne funkeln, tippe ihn schnell an!", [Game.album.size(), Rares.LIST.size()])))
	var g := GridContainer.new()
	g.columns = 7 if wide else 4
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	var hint := _para("Tippe auf ein Bild.")
	hint.custom_minimum_size.y = 52
	for id: String in Rares.LIST:
		var r: Array = Rares.LIST[id]
		var got := Game.album.has(id)
		var b := Button.new()
		b.custom_minimum_size = Vector2(124 if wide else 142, 128)
		UiKit.style_button(b, Color("ffedb8") if got else Color("f6e8cb"), 18, 5)
		var c := UiKit.col(0)
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.offset_top = 3
		c.offset_bottom = -8
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		b.add_child(c)
		var p := UiKit.pic(load("res://assets/thumbs/rare_%s.png" % id), 88)
		p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		p.modulate = Color.WHITE if got else Color(0.12, 0.08, 0.25, 0.42)
		c.add_child(p)
		var l := UiKit.label(str(r[0]).get_slice(" ", str(r[0]).get_slice_count(" ") - 1) if got else "???", 14, UiKit.INK, UiKit.bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
		b.pressed.connect(func() -> void:
			Sfx.ui("click")
			hint.text = Loc.f("%s: „%s“ (%d-mal getroffen)", [r[0], r[6], Game.album[id]]) if got else Loc.f("Hinweis: %s", r[5]))
		g.add_child(b)
	v.add_child(hint)


func _para(text: String) -> Label:
	var l := UiKit.label(text, 19, UiKit.SOFT)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


# --- Haustier ----------------------------------------------------------------------------------

func open_egg() -> void:
	if Pet.have():
		open_pet()
		return
	var v := hud.saves.page("Knack! Da schlüpft jemand!", 620)
	hud.saves.note(v, "Welches Tier wünschst du dir?", 21)
	var r: Container = UiKit.row(10) if hud.root.size.x > 900.0 else GridContainer.new()
	if r is GridContainer:
		(r as GridContainer).columns = 2
	else:
		(r as BoxContainer).alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	for k: String in Pet.KINDS:
		var b := Button.new()
		b.custom_minimum_size = Vector2(158, 178)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UiKit.style_button(b, Color("ffffff"), 24, 6)
		var c := UiKit.col(0)
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.offset_bottom = -10
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		b.add_child(c)
		var p := UiKit.pic(load("res://assets/thumbs/pet_%s.png" % k), 124)
		p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		c.add_child(p)
		var l := UiKit.label(Pet.KINDS[k][0], 18, UiKit.INK, UiKit.bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
		b.pressed.connect(func() -> void: _hatch(k))
		r.add_child(b)
	v.add_child(UiKit.button("Später", "", UiKit.PAPER, hud.saves.close, Vector2(200, 50), 18))


func _hatch(kind: String) -> void:
	Game.pet = {"kind": kind, "name": ["Krümel", "Flitzi", "Knopf", "Muffin", "Socke", "Pünktchen", "Fips", "Mops", "Keks"].pick_random(), "care": 0}
	var at := park.pet.position
	park.pet.refresh()
	if park.crowd.player == null:
		park.pet.place()
	Fx.burst(park, at + Vector3.UP * 0.6, "confetti", 1.2)
	Sfx.ui("fanfare")
	open_pet()


func open_pet() -> void:
	var g := Game.pet
	var v := hud.saves.page(g.name, 480)
	var p := UiKit.pic(load("res://assets/thumbs/pet_%s.png" % g.kind), 150)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(p)
	var n := Pet.grown()
	var row := UiKit.row(3)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 5:
		var h := UiKit.icon("paw", 30)
		h.modulate = Color.WHITE if i < n else Color(0.4, 0.35, 0.5, 0.25)
		row.add_child(h)
	v.add_child(row)
	hud.saves.note(v, "Kümmere dich jeden Parktag darum, dann wächst es und bringt dir Münzen mit." if n < 5 else "Ausgewachsen und dein bester Freund!", 18)
	var r := UiKit.row(10)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	for food in [false, true]:
		r.add_child(UiKit.button("Füttern" if food else "Streicheln", "bone" if food else "hand", UiKit.ORANGE if food else UiKit.PINK, func() -> void:
			hud.toast(park.pet.care(food), "paw", 4.0)
			Sfx.ui("pop")
			open_pet(), Vector2(200, 62), 21))
	var r2 := UiKit.row(10)
	r2.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r2)
	r2.add_child(UiKit.button("Name", "pencil", UiKit.PAPER, func() -> void:
		Web.ask(hud, "Wie heißt dein Tier?", g.name, func(t: String) -> void:
			t = Saves.clean(t, 14)
			if t != "":
				g["name"] = t
				open_pet()), Vector2(150, 52), 18))
	r2.add_child(UiKit.button("Schließen", "", UiKit.GREEN, hud.saves.close, Vector2(180, 52), 18))


# --- Parade und Namen --------------------------------------------------------------------------

func open_parade() -> void:
	hud.saves.close()
	var pa := park.parade
	var have := pa.owned()
	var row: Array = pa.lineup()
	var v := hud.saves.page("Deine Parade", 660)
	hud.saves.note(v, "Tippe die Wagen in der Reihenfolge an, in der sie fahren sollen. Höchstens sechs.", 18)
	var g := GridContainer.new()
	g.columns = 4 if hud.root.size.x > 900.0 else 3
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	v.add_child(g)
	for k: String in Parade.WAGONS:
		var i := row.find(k)
		var ok := k in have
		var b := Button.new()
		b.custom_minimum_size = Vector2(152, 122)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UiKit.style_button(b, Color("e4f1dc") if i >= 0 else Color("ffffff") if ok else Color("efe0c0"), 20, 5)
		b.tooltip_text = "" if ok else "Kommt mit dem Wahrzeichen dieser Themenwelt"
		var c := UiKit.col(0)
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.offset_bottom = -9
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		b.add_child(c)
		var p := UiKit.icon({"theo": "party", "band": "music", "cake": "present", "swan": "heart", "room": "bear", "garden": "ladybug", "sea": "fish", "pirate": "pirate", "jungle": "jungle", "space": "rocket", "fairy": "fairy"}[k], 58)
		p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		p.modulate = Color.WHITE if ok else Color(0.3, 0.25, 0.45, 0.4)
		c.add_child(p)
		var l := UiKit.label(Parade.WAGONS[k], 15, UiKit.INK, UiKit.bold)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
		if i >= 0:
			var no := UiKit.panel(UiKit.GREEN, 14, 3)
			no.position = Vector2(6, 5)
			no.mouse_filter = Control.MOUSE_FILTER_IGNORE
			no.add_child(UiKit.label(" %d " % (i + 1), 17, Color.WHITE, UiKit.bold))
			b.add_child(no)
		b.pressed.connect(func() -> void:
			if not ok:
				hud.toast("Diesen Wagen gibt es mit dem passenden Wahrzeichen.", "lock")
				return
			Sfx.ui("click")
			var o := row.duplicate()
			if i >= 0:
				if o.size() > 1:
					o.erase(k)
			elif o.size() < Parade.MOST:
				o.push_back(k)
			else:
				hud.toast("Sechs Wagen sind genug.", "parade")
			Game.floats = o
			open_parade())
		g.add_child(b)
	var r := UiKit.row(10)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	r.add_child(UiKit.button(Loc.f("Losfahren!  %s", UiKit.num(pa.cost())), "parade", UiKit.PINK, func() -> void:
		hud.saves.close()
		hud._start_parade(), Vector2(270, 60), 21))
	r.add_child(UiKit.button("Fertig", "", UiKit.GREEN, hud.saves.close, Vector2(170, 60), 20))


func rename(b: Building) -> void:
	Web.ask(hud, "Wie soll es heißen?", b.nick if b.nick != "" else b.def.name, func(t: String) -> void:
		if is_instance_valid(b):
			t = Saves.clean(t)
			b.set_nick("" if t == b.def.name else t)
			Sfx.ui("star")
			hud.show_building(b))


# --- Parks teilen und besuchen -----------------------------------------------------------------

func open_share(d: Dictionary) -> void:
	if d.is_empty():
		return
	var code := Share.from_save(d)
	hud.meet.look_in()             # meldet den Briefkasten an, dessen Adresse im Link steht
	var v := hud.saves.page("Park zeigen", 620)
	hud.saves.note(v, "Schick deinen Park an Freunde oder Oma. Sie können darin spazieren und mitfahren, aber nichts verändern.", 20)
	var state := UiKit.label("", 20, Color("2f8f4e"), UiKit.bold)
	state.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(UiKit.button("Link verschicken", "link", UiKit.GREEN, func() -> void:
		Web.share(Loc.f("Besuch %s!", str(d.get("name", "meinen Park"))), Share.HOME + code, func(r: String) -> void:
			state.text = {"kopiert": "Link kopiert! Jetzt in eine Nachricht einfügen.", "geteilt": "Verschickt!"}.get(r, "")
			if r == "fehler":
				_by_hand(Share.HOME + code)
			Sfx.ui("star")), Vector2(400, 70), 25))
	v.add_child(UiKit.button("Nur den Code kopieren", "save", UiKit.PAPER, func() -> void:
		Web.copy_to(code, func(r: String) -> void:
			state.text = "Code kopiert!" if r == "kopiert" else ""
			if r == "fehler":
				_by_hand(code)
			Sfx.ui("star")), Vector2(400, 56), 20))
	v.add_child(state)
	hud.saves.note(v, "Für Eltern: Im Link stehen nur Gebäude und die Namen aus dem Spiel. Es gibt kein Konto und keinen Chat. Freunde können darüber Geschenke dalassen." if Net.mailing() else "Für Eltern: Im Link stehen nur Gebäude und die Namen aus dem Spiel. Es gibt kein Konto und keinen Chat. Nichts wird hochgeladen.", 16)
	v.add_child(UiKit.button("Zurück", "", UiKit.PAPER, hud.saves.close, Vector2(180, 54), 20))


## Der Browser lässt uns nicht kopieren: Text zum Markieren zeigen.
func _by_hand(text: String) -> void:
	Web.ask(hud, "Bitte alles markieren und kopieren", text, func(_t: String) -> void: pass, true)


func open_code() -> void:
	Web.ask(hud, "Link oder Code vom anderen Park", "", func(t: String) -> void:
		var g := Gifts.read(t)
		if not g.is_empty():
			hud.meet.arrived(g)
			return
		var s := Share.read(t)
		if s.is_empty():
			hud.toast("Der Code stimmt nicht ganz. Kopiere ihn noch einmal vollständig.", "question", 6.0)
			Sfx.ui("error")
			return
		ask_travel(s), true)


func ask_travel(s: Dictionary) -> void:
	var v := hud.saves.page(Share.name_of(s), 520)
	var i := UiKit.icon(Isles.T[Share.isle_of(s)].icon, 110)
	i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(i)
	hud.saves.note(v, Isles.T[Share.isle_of(s)].name + (Loc.f("\n%d Sterne", Share._n(s.get("s"), 0, 999)) if Share._n(s.get("s"), 0, 999) > 0 else ""), 21)
	var r := UiKit.row(12)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	r.add_child(UiKit.button("Lieber nicht", "", UiKit.PAPER, hud.saves.close, Vector2(180, 66), 20))
	r.add_child(UiKit.button("Besuchen!", "boat", UiKit.GREEN, func() -> void: travel.emit(s), Vector2(240, 66), 24))


var _seen := {}


func arrive(s: Dictionary) -> void:
	_seen = s
	hud._enter_walk()
	# nicht alle auf demselben Fleck ankommen
	var pl := hud.rig.player
	for i in 12:
		var q := pl.pos + Vector3(randf_range(-5.0, 5.0), 0, randf_range(-4.0, 4.0))
		if park.is_path(Park.cell_of(q)) and Meet.role != "":
			pl.pos = q
			break
	Game.say.emit(Loc.f("Willkommen in %s! Schau dich um und fahr mit, so oft du magst.", Game.park_name))


func leave() -> void:
	var v := hud.saves.page("Zurück nach Hause?", 520)
	hud.saves.note(v, Loc.f("Schön war es in %s!", Game.park_name), 21)
	v.add_child(UiKit.button("Hier bleiben", "heart", UiKit.PAPER, hud.saves.close, Vector2(340, 60), 21))
	v.add_child(UiKit.button("Heimreise", "home", UiKit.GREEN, func() -> void: hud.wants_menu.emit(), Vector2(340, 66), 23))
