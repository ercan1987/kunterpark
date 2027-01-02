class_name Web
extends RefCounted
## Brücke zum Browser: Texteingabe (auch auf dem Handy), Dateien, Zwischenablage, Adresse.

static var _cb: JavaScriptObject    ## muss leben, solange der Browser antworten kann


static func on() -> bool:
	return OS.has_feature("web") and JavaScriptBridge.get_interface("KP") != null


static func _wait(done: Callable) -> JavaScriptObject:
	_cb = JavaScriptBridge.create_callback(func(a: Array) -> void:
		var v: Variant = a[0] if not a.is_empty() else null
		if v != null:
			done.call_deferred(str(v)))
	return _cb


## Holt das Paket eines Landes. done bekommt „ok“ oder „fehler“.
static func land(isle: String, done: Callable) -> void:
	if on():
		JavaScriptBridge.get_interface("KP").land(isle, _wait(done))
	else:
		done.call("fehler")


## Fragt nach einem Text. Bei Abbruch passiert nichts.
static func ask(hud: Hud, title: String, value: String, done: Callable, long := false) -> void:
	if on():
		JavaScriptBridge.get_interface("KP").ask(Loc.t(title), value, long, _wait(done))
		return
	var d := hud._dim()
	var p := UiKit.panel(UiKit.PAPER, 32, 24)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	d.add_child(p)
	var v := UiKit.col(12)
	p.add_child(v)
	v.add_child(UiKit.label(title, 26, UiKit.INK, UiKit.bold))
	var e := BuildUi.field("", 60.0, false)
	e.text = value
	e.max_length = 0 if long else 18
	e.custom_minimum_size.x = 440
	e.add_theme_font_size_override("font_size", 26)
	v.add_child(e)
	var ok := func(_t := "") -> void:
		d.queue_free()
		done.call(e.text)
	e.text_submitted.connect(ok)
	var r := UiKit.row(12)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	r.add_child(UiKit.button("Abbrechen", "", UiKit.PAPER, d.queue_free, Vector2(190, 60), 21))
	r.add_child(UiKit.button("Fertig", "", UiKit.GREEN, ok, Vector2(190, 60), 22))
	e.grab_focus()
	e.select_all()


static func save_file(name: String, text: String) -> bool:
	if on():
		JavaScriptBridge.get_interface("KP").save(name, text)
		return true
	if Pc.file(true, name, func(path: String) -> void:
			var o := FileAccess.open(path, FileAccess.WRITE)
			if o:
				o.store_string(text)):
		return true
	var f := FileAccess.open("user://" + name, FileAccess.WRITE)
	if f:
		f.store_string(text)
	return f != null


static func open_file(hud: Hud, done: Callable) -> void:
	if on():
		JavaScriptBridge.get_interface("KP").open(_wait(done))
	elif not Pc.file(false, "", func(path: String) -> void: done.call(FileAccess.get_file_as_string(path))):
		ask(hud, "Sicherung hier einfügen", "", done, true)


static func copy(text: String) -> void:
	if on():
		JavaScriptBridge.get_interface("KP").copy(text)
	else:
		DisplayServer.clipboard_set(text)


## Wie copy, sagt aber, ob es geklappt hat: "kopiert" oder "fehler".
static func copy_to(text: String, done: Callable) -> void:
	if on():
		JavaScriptBridge.get_interface("KP").copyTo(text, _wait(done))
	else:
		copy(text)
		done.call("kopiert")


## Teilen-Fenster des Geräts, sonst Zwischenablage. done("geteilt" oder "kopiert").
static func share(title: String, url: String, done: Callable) -> void:
	if on():
		JavaScriptBridge.get_interface("KP").share(title, url, _wait(done))
	else:
		copy(url)
		done.call("kopiert")


## Text hinter dem # in der Adresse, wird dabei weggeräumt.
static func take_hash() -> String:
	if not on():
		return ""
	return str(JavaScriptBridge.eval("KP.hash()", true))


## Schaut gerade jemand auf dieses Fenster? Verdeckte Fenster laufen gebremst.
static func watched() -> bool:
	return DisplayServer.window_is_focused() if not on() else bool(JavaScriptBridge.eval("!document.hidden && document.hasFocus()", true))


## Bittet den Browser, den Spielstand nicht von selbst zu löschen.
static func keep() -> void:
	if on():
		JavaScriptBridge.eval("KP.keep()", true)


## "app" läuft vom Startbildschirm, "ios", "install" (Browser bietet es an) oder "".
static func install_state() -> String:
	return str(JavaScriptBridge.eval("KP.state()", true)) if on() else ""


static func install() -> void:
	if on():
		JavaScriptBridge.eval("KP.install()", true)
