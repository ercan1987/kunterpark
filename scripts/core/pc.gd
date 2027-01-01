class_name Pc
extends RefCounted
## Alles rund um die Fassung für Windows und Mac: Fenster, Vollbild, Bildrate, Beenden, Dateien. Im Browser ist on() falsch.

const CFG := "user://fenster.cfg"
const RATES := [0, 60, 120, -1]                    ## 0 = so schnell wie der Bildschirm, -1 = ohne Grenze

static var full := true
static var rate := 0
static var _size := Vector2i.ZERO


static func on() -> bool:
	return OS.has_feature("pc") and DisplayServer.get_name() != "headless"


## Beim Start. Aus dem Editor und bei Proben (Debug) bleibt das Fenster, wie es ist.
static func start() -> void:
	if not on():
		return
	var c := ConfigFile.new()
	c.load(CFG)
	full = bool(c.get_value("fenster", "voll", true))
	rate = int(c.get_value("fenster", "rate", 0))
	_size = c.get_value("fenster", "size", Vector2i.ZERO)
	DisplayServer.window_set_min_size(Vector2i(960, 600))
	if OS.is_debug_build():
		return
	_rate()
	if full:
		set_full(true)
	else:
		_window()


static func save() -> void:
	var c := ConfigFile.new()
	c.set_value("fenster", "voll", full)
	c.set_value("fenster", "rate", rate)
	c.set_value("fenster", "size", _size)
	c.save(CFG)


static func is_full() -> bool:
	return DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]


static func set_full(yes: bool) -> void:
	if yes and not is_full() and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
		_size = DisplayServer.window_get_size()
	full = yes
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if yes else DisplayServer.WINDOW_MODE_WINDOWED)
	if not yes:
		_window()
	if on():
		save()


## Fenster in der Mitte, drei Viertel des Bildschirms oder so groß wie zuletzt
static func _window() -> void:
	var s := DisplayServer.window_get_current_screen()
	var room := DisplayServer.screen_get_usable_rect(s)
	var want := _size if _size.x >= 960 and _size.x <= room.size.x and _size.y <= room.size.y else Vector2i(Vector2(room.size) * 0.78)
	DisplayServer.window_set_size(want)
	DisplayServer.window_set_position(room.position + (room.size - want) / 2)


static func next_rate() -> void:
	rate = RATES[(RATES.find(rate) + 1) % RATES.size()]
	_rate()
	save()


static func rate_name() -> String:
	return {0: "Bildschirm", 60: "60", 120: "120", -1: "Frei"}.get(rate, "Bildschirm")


static func _rate() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if rate == 0 else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = maxi(rate, 0)


## Im Hintergrund langsamer zeichnen, das schont Akku und Lüfter.
static func rest(away: bool) -> void:
	if on() and not OS.is_debug_build():
		Engine.max_fps = 15 if away else maxi(rate, 0)


## F11 oder Alt und Eingabe
static func wants_full(e: InputEvent) -> bool:
	var k := e as InputEventKey
	return on() and k != null and k.pressed and not k.echo and (k.keycode == KEY_F11 or k.keycode == KEY_ENTER and k.alt_pressed)


## Das Dateifenster des Computers. done bekommt den Pfad; falsch heißt: Es gibt keins.
static func file(write: bool, name: String, done: Callable) -> bool:
	if not on() or not DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
		return false
	var mode := DisplayServer.FILE_DIALOG_MODE_SAVE_FILE if write else DisplayServer.FILE_DIALOG_MODE_OPEN_FILE
	return DisplayServer.file_dialog_show(Loc.t("Park sichern" if write else "Sicherung öffnen"), OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS), name, false, mode, ["*.txt;" + Loc.t("Kunterpark-Sicherung")],
		func(ok: bool, paths: PackedStringArray, _f: int) -> void:
			if ok and not paths.is_empty():
				done.call(paths[0])) == OK
