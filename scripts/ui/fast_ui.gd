class_name FastUi
extends RefCounted
## Schnelle Bahnen freischalten: erst eine Rechenaufgabe, die Antwort tippt man ein.

const PAUSE := 45.0                     ## so lange Pause nach drei falschen Antworten, in Sekunden

var hud: Hud
var _text := ""
var _want := 0
var _wrong := 0
var _until := 0.0


func _init(h: Hud) -> void:
	hud = h


## Schalter in den Einstellungen
func row(v: VBoxContainer) -> void:
	var r := UiKit.row(12)
	r.add_child(UiKit.icon("fast", 40))
	var l := UiKit.label("Schnelle Bahnen", 23)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(l)
	r.add_child(UiKit.switch(func() -> Array: return ["An", UiKit.GREEN] if Ride.wild else ["Aus", UiKit.GREY], func() -> void:
		if Ride.wild:
			set_wild(false)
		else:
			hud.close_settings()
			ask(), Vector2(118, 52), 21, "Volles Tempo wie in echt, für ältere Kinder und Erwachsene"))
	v.add_child(r)


func set_wild(on: bool) -> void:
	Ride.wild = on
	Look.save()
	for b in hud.park.buildings:
		if b is Coaster and not (b as Coaster).editing:
			(b as Coaster).rebuild()
	Game.toast.emit("Volles Tempo! Haltet euch gut fest!" if on else "Die Bahnen fahren wieder ruhig.", "fast" if on else "ride")
	Sfx.ui("star" if on else "click")


func ask() -> void:
	var wait := _until - Time.get_ticks_msec() / 1000.0
	var v := hud.saves.page("Schnelle Bahnen", 640)
	hud.saves.note(v, "Achterbahnen fahren dann mit echtem Schwung, Türme fallen frei, und vielen Gästen wird schneller schlecht. Das ist etwas für ältere Kinder und Erwachsene.", 18)
	if wait > 0.0:
		hud.saves.note(v, Loc.f("Dreimal daneben! Mach kurz Pause, in %d Sekunden gibt es eine neue Aufgabe.", ceili(wait)), 20)
		_mid(v).add_child(UiKit.button("Gut", "ok", UiKit.PAPER, hud.saves.close, Vector2(200, 56), 20))
		return
	var e := Brain.ask()
	_want = e[1]
	_text = ""
	var q := UiKit.label(Loc.f("%s = ?", e[0]), 36, UiKit.INK, UiKit.bold)
	q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	q.custom_minimum_size.x = 560
	v.add_child(q)
	var box := UiKit.panel(Color.WHITE, 16, 8)
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.custom_minimum_size = Vector2(190, 58)
	var out := UiKit.label("?", 32, UiKit.INK, UiKit.bold)
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(out)
	v.add_child(box)
	var type := func(c: String) -> void:
		if c == "<":
			_text = _text.left(-1)
		elif _text.length() < 5:
			_text += c
		out.text = _text if _text != "" else "?"
		Sfx.ui("click")
	var pad := GridContainer.new()
	pad.columns = 6
	pad.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pad.add_theme_constant_override("h_separation", 8)
	pad.add_theme_constant_override("v_separation", 8)
	v.add_child(pad)
	for c: String in ["1", "2", "3", "4", "5", "<", "6", "7", "8", "9", "0"]:
		pad.add_child(UiKit.button("" if c == "<" else c, "undo" if c == "<" else "", UiKit.PAPER, type.bind(c), Vector2(72, 60), 26, "Ziffer löschen" if c == "<" else ""))
	pad.add_child(UiKit.button("", "ok", UiKit.GREEN, _check, Vector2(72, 60), 24, "Fertig"))
	var keys := Keys.new()
	keys.type = type
	keys.done = _check
	v.add_child(keys)


func _mid(v: VBoxContainer) -> HBoxContainer:
	var r := UiKit.row(10)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	return r


func _check() -> void:
	if _text == "":
		return
	if int(_text) == _want:
		_wrong = 0
		hud.saves.close()
		set_wild(true)
		return
	_wrong += 1
	Sfx.ui("error")
	if _wrong >= 3:
		_wrong = 0
		_until = Time.get_ticks_msec() / 1000.0 + PAUSE
	Game.toast.emit("Leider falsch. Hier kommt eine neue Aufgabe!", "info")
	ask()


## Ziffern gehen auch über die Tastatur.
class Keys extends Control:
	var type: Callable
	var done: Callable

	func _input(e: InputEvent) -> void:
		var k := e as InputEventKey
		if k == null or not k.pressed:
			return
		var c := k.keycode
		if c >= KEY_0 and c <= KEY_9:
			type.call(str(c - KEY_0))
		elif c >= KEY_KP_0 and c <= KEY_KP_9:
			type.call(str(c - KEY_KP_0))
		elif c == KEY_BACKSPACE:
			type.call("<")
		elif c == KEY_ENTER or c == KEY_KP_ENTER:
			done.call()
		else:
			return
		get_viewport().set_input_as_handled()
