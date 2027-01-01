class_name SavesUi
extends RefCounted
## Hauptmenü-Knöpfe, Liste der drei Parks, Namen, Sicherung.

signal changed

var hud: Hud
var _page: Control


func _init(h: Hud) -> void:
	hud = h


## Seite in der Mitte mit Überschrift. Gibt die Spalte für den Inhalt zurück.
func page(title: String, width := 0.0, shut := true) -> VBoxContainer:
	close()
	_page = hud._dim()
	var p := Booth.new(title, 20, close if shut else Callable())
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	_page.add_child(p)
	var v := UiKit.col(10)
	v.custom_minimum_size.x = minf(width, hud.root.size.x - 80.0)
	p.add_child(v)
	return v


func close() -> void:
	if _page and is_instance_valid(_page):
		_page.queue_free()
	_page = null


func note(v: VBoxContainer, text: String, size := 19) -> Label:
	var l := UiKit.label(text, size, UiKit.SOFT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l)
	return l


func menu(bs: VBoxContainer) -> void:
	var last := Saves.info(Saves.slot)
	var any := range(1, Saves.SLOTS + 1).any(func(n: int) -> bool: return not Saves.info(n).is_empty())
	var h := 72 if any else 78
	if not last.is_empty():
		bs.add_child(UiKit.button(Loc.f("Weiter: %s", str(last.name)), "play", UiKit.GREEN, func() -> void: hud.wants_load.emit(), Vector2(440, h), 28))
	bs.add_child(UiKit.button("Abenteuer", "trophy", UiKit.PINK, _pick_level, Vector2(440, h), 30, "Mit Theos Aufgaben Sterne sammeln"))
	bs.add_child(UiKit.button("Theos Weltreise", "ship", UiKit.PLUM, hud.tour.open, Vector2(440, h), 30, "Kleine Parks auf der ganzen Welt brauchen Hilfe. Dazu jeden Tag der Park des Tages."))
	var two := UiKit.row(10)
	two.alignment = BoxContainer.ALIGNMENT_CENTER
	bs.add_child(two)
	two.add_child(UiKit.button("Freies Bauen", "palette", UiKit.BLUE, func() -> void: _name_it({"mode": "free", "demo": false}), Vector2(215, h), 21, "Alles frei, Geld ohne Ende"))
	two.add_child(UiKit.button("Fertiger Park", "gift", UiKit.ORANGE, func() -> void: hud.wants_new.emit({"look": ParkMaker.roll()}), Vector2(215, h), 21, "Land und Größe wählen, dann wird dein Park gewürfelt"))
	var r := UiKit.row(10)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	bs.add_child(r)
	r.add_child(UiKit.button("Meine Parks", "home", UiKit.PAPER, open_list, Vector2(215, 56), 20))
	r.add_child(UiKit.button("Freunde treffen", "globe", UiKit.PAPER, hud.meet.open, Vector2(215, 56), 20, "Andere Kinder treffen oder den Park von jemand anderem besuchen"))
	if Pc.on():
		bs.add_child(UiKit.button("Spiel beenden", "exit", UiKit.GREY, func() -> void: hud.get_tree().quit(), Vector2(440, 50), 19))
	if Web.install_state() in ["ios", "install"]:
		bs.add_child(UiKit.button("Auf den Startbildschirm", "star", UiKit.PAPER, open_install, Vector2(440, 52), 19))


func _pick_level() -> void:
	var v := page("Wie schwer soll es werden?")
	note(v, "Die ersten zwei Tage sind immer gemütlich.")
	for e: Array in [["easy", "Gemütlich", "smile", UiKit.GREEN], ["normal", "Normal", "cool", UiKit.BLUE], ["hard", "Knifflig", "fire", UiKit.PINK]]:
		v.add_child(UiKit.button(e[1], e[2], e[3], func() -> void: _name_it({"mode": "story", "demo": false, "diff": e[0]}), Vector2(420, 72), 28))
	v.add_child(UiKit.button("Zurück", "", UiKit.PAPER, close, Vector2(420, 54), 21))


func _name_it(job: Dictionary) -> void:
	job["name"] = Saves.random_name()
	var v := page("Wie heißt dein Park?", 460)
	var l := UiKit.label(job.name, 40, UiKit.PINK, UiKit.bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var r := UiKit.row(12)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	r.add_child(UiKit.button("Würfeln", "dice", UiKit.YELLOW, func() -> void:
		job["name"] = Saves.random_name()
		l.text = job.name
		UiKit.bounce(l), Vector2(215, 62), 22))
	r.add_child(UiKit.button("Schreiben", "pencil", UiKit.PAPER, func() -> void:
		Web.ask(hud, "Wie heißt dein Park?", job.name, func(t: String) -> void:
			t = Saves.clean(t)
			if t != "":
				job["name"] = t
				l.text = t), Vector2(215, 62), 22))
	v.add_child(UiKit.button("Los geht's!", "play", UiKit.GREEN, func() -> void: _pick_slot(job), Vector2(445, 76), 30))
	v.add_child(UiKit.button("Zurück", "", UiKit.PAPER, close, Vector2(445, 52), 20))


func _pick_slot(job: Dictionary) -> void:
	var n := Saves.free_slot()
	if n > 0:
		_begin(job, n)
		return
	var v := page("Alle drei Plätze sind voll", 560)
	note(v, "Welcher Park soll dem neuen Platz machen?")
	for i in range(1, Saves.SLOTS + 1):
		var d := Saves.info(i)
		v.add_child(UiKit.button(Loc.f("%s (Tag %d)", [d.name, d.days]), "trash", UiKit.PAPER, func() -> void:
			hud._dialog(Loc.f("%s wird dann gelöscht. Wirklich?", d.name), "home", "Ersetzen", func() -> void: _begin(job, i)), Vector2(540, 66), 22))
	v.add_child(UiKit.button("Zurück", "", UiKit.GREEN, close, Vector2(540, 56), 21))


func _begin(job: Dictionary, n: int) -> void:
	Saves.erase(n)
	Saves.use(n)
	hud.wants_new.emit(job)


# --- Meine Parks ---------------------------------------------------------------------------

func open_list() -> void:
	var wide := hud.root.size.x > 900.0
	var v := page("Meine Parks", 760 if wide else 560)
	for n in range(1, Saves.SLOTS + 1):
		var d := Saves.info(n)
		var card := UiKit.panel(Color("ffffff") if not d.is_empty() else Color("f3eee2"), 22, 10)
		v.add_child(card)
		var box: BoxContainer = UiKit.row(10) if wide else UiKit.col(6)
		card.add_child(box)
		var t := UiKit.col(0)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_child(t)
		if d.is_empty():
			t.custom_minimum_size.y = 66
			t.add_child(UiKit.label(Loc.f("Platz %d ist frei", n), 22, UiKit.SOFT))
			continue
		t.add_child(UiKit.label(d.name, 25, UiKit.INK, UiKit.bold))
		t.add_child(UiKit.label(Loc.f("Tag %d, %s", [d.days, "freies Bauen" if d.mode == "free" else Loc.f("%d Sterne", d.stars)]), 17, UiKit.SOFT))
		var r := UiKit.row(6)
		box.add_child(r)
		r.add_child(UiKit.button("Spielen", "play", UiKit.GREEN, func() -> void:
			Saves.use(n)
			hud.wants_load.emit(), Vector2(150, 60), 20))
		r.add_child(UiKit.button("", "pencil", UiKit.PAPER, func() -> void: _rename(n), Vector2(60, 60), 20, "Umbenennen"))
		r.add_child(UiKit.button("", "link", UiKit.PAPER, func() -> void: hud.friends.open_share(Saves.read(n)), Vector2(60, 60), 20, "Park zeigen"))
		r.add_child(UiKit.button("", "save", UiKit.PAPER, func() -> void: _backup(n), Vector2(60, 60), 20, "Als Datei sichern"))
		r.add_child(UiKit.button("", "trash", UiKit.PAPER, func() -> void:
			hud._dialog(Loc.f("%s für immer löschen?", d.name), "trash", "Löschen", func() -> void:
				Saves.erase(n)
				changed.emit()), Vector2(60, 60), 20, "Löschen"))
	note(v, "Tipp für Eltern: Mit dem Disketten-Knopf wird der Park als Datei gesichert. So geht er nie verloren und zieht auf ein anderes Gerät um.", 17)
	var r2 := UiKit.row(10)
	r2.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r2)
	r2.add_child(UiKit.button("Sicherung öffnen", "backpack", UiKit.BLUE, func() -> void: Web.open_file(hud, _restore), Vector2(270, 60), 20))
	r2.add_child(UiKit.button("Zurück", "", UiKit.PAPER, close, Vector2(180, 60), 20))


func _rename(n: int) -> void:
	var d := Saves.read(n)
	Web.ask(hud, "Wie soll der Park heißen?", str(d.get("name", "Mein Park")), func(t: String) -> void:
		t = Saves.clean(t)
		if t != "":
			d["name"] = t
			Saves.write(d, n)
			open_list())


func _backup(n: int) -> void:
	var d := Saves.read(n)
	if d.is_empty():
		return
	var ok := Web.save_file(Loc.f("Kunterpark-%s.txt", str(d.get("name", "Mein Park")).validate_filename().replace(" ", "-")), Saves.pack(d))
	hud.toast("Hebe die Datei gut auf!" if ok else "Das hat leider nicht geklappt.", "save")


func _restore(text: String) -> void:
	var d := Saves.unpack(text)
	if d.is_empty():
		hud.toast("Das ist keine Sicherung von Kunterpark.", "sad", 5.0)
		return
	var n := Saves.free_slot()
	if n == 0:
		hud.toast("Alle Plätze sind voll. Lösche zuerst einen Park.", "home", 5.0)
		return
	Saves.write(d, n)
	Saves.use(n)
	hud.toast(Loc.f("%s ist wieder da!", d.get("name", "Dein Park")), "party", 5.0)
	open_list()


func open_code() -> void:
	hud.friends.open_code()


func open_install() -> void:
	if Web.install_state() == "install":
		Web.install()
		return
	var v := page("Kunterpark auf den Startbildschirm", 560)
	note(v, "1. Tippe in Safari auf das Teilen-Zeichen (Kasten mit Pfeil nach oben).\n2. Wähle „Zum Home-Bildschirm“.\n3. Öffne das Spiel ab dann über das neue Symbol.", 21)
	note(v, "Dort hat das Spiel eigene Spielstände. Sichere deinen Park vorher als Datei und öffne sie dort.", 18)
	v.add_child(UiKit.button("Verstanden", "", UiKit.GREEN, close, Vector2(300, 62), 22))
