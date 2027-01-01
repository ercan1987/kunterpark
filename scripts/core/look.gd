class_name Look
extends RefCounted
## Einstellungen dieses Geräts. Grafik in vier Stufen: „Automatisch“ misst, wie flüssig es läuft, und stellt sich selbst darauf ein.
## 3 = schön, 2 = gut, 1 = schnell, 0 = Notfall ohne Schatten.

const CFG := "user://bild.cfg"
## höchstens so viele Millionen Bildpunkte in 3D, die Oberfläche bleibt immer scharf
const MEGA := [0.8, 1.2, 2.0, 4.0]

static var mode := "auto"          ## auto, cartoon (immer volle Pracht), klassisch (der Look bis Ende 2026), schnell
static var level := 3
static var _cap := 3
static var calm := false           ## Mitfahren: ruhiger Blick mit geradem Horizont
static var learned: Array = []     ## Einführungen, die dieses Gerät schon gezeigt hat
static var _sum := 0.0
static var _n := 0
static var _slow := 0
static var _fast := 0
static var _keep := -1             ## Stufe zum Merken, solange die aktuelle nur geschätzt ist
static var _rest := 5.0            ## nach jedem Wechsel erst zur Ruhe kommen


static func start() -> void:
	var c := ConfigFile.new()
	var known := c.load(CFG) == OK
	mode = str(c.get_value("bild", "mode", "auto"))
	if mode == "schoen":
		mode = "cartoon"
	if OS.has_environment("LOOK"):     # nur für Proben
		mode = OS.get_environment("LOOK")
	Game.voice = bool(c.get_value("bild", "voice", Game.voice))
	calm = bool(c.get_value("bild", "ruhig", false))
	Ride.wild = bool(c.get_value("bild", "schnell", false))
	learned = c.get_value("bild", "learned", [])
	var phone := DisplayServer.is_touchscreen_available()
	_cap = 2 if phone else 3
	level = clampi(int(c.get_value("bild", "stufe", 1 if phone else 3)), 0, _cap) if known or phone else 3
	if mode in ["cartoon", "schnell"]:
		level = 3 if mode == "cartoon" else 1
	dress()


## Gemalter Cartoon-Look oder der frühere, klassische?
static func cartoon() -> bool:
	return mode != "klassisch"


const SHADERS := ["toy", "wild", "laub", "ground", "blade", "crowd", "crowd_far", "sky", "water"]
static var _new := {}              ## Quelltext der neuen Shader, solange die alten eingesetzt sind
static var _old := false

## Alle Oberflächen auf einmal umziehen: Jedes Material benutzt dieselben Shader, darum genügt es, deren Quelltext zu tauschen.
static func dress() -> bool:
	var want := not cartoon()
	if want == _old:
		return false
	_old = want
	Catalog.classic = want
	for n: String in SHADERS:
		var s: Shader = load("res://shaders/%s.gdshader" % n)
		if not _new.has(n):
			_new[n] = s.code
		s.code = (load("res://shaders/alt/%s.gdshader" % n) as Shader).code if want else _new[n]
	return true


static func save() -> void:
	var c := ConfigFile.new()
	c.set_value("bild", "mode", mode)
	c.set_value("bild", "stufe", _keep if _keep >= 0 else level)   # hieß früher „level“ und war oft im Hintergrund falsch gemessen
	c.set_value("bild", "voice", Game.voice)
	c.set_value("bild", "ruhig", calm)
	c.set_value("bild", "schnell", Ride.wild)
	c.set_value("bild", "learned", learned)
	c.save(CFG)


static func learn(k: String) -> void:
	if not k in learned:
		learned.push_back(k)
		save()


static func choose(m: String) -> void:
	mode = m
	if m in ["cartoon", "schnell"]:
		level = 3 if m == "cartoon" else 1
	else:
		_cap = 2 if DisplayServer.is_touchscreen_available() else 3
	_reset()
	save()


static func _reset() -> void:
	_sum = 0.0
	_n = 0
	_slow = 0
	_fast = 0
	_rest = 4.0


## Nach dem Laden kurz warten, das Aufbauen ruckelt immer.
static func settle() -> void:
	_reset()
	_rest = 7.0


## Jedes Bild mit der echten Dauer rufen. true heißt: Stufe hat gewechselt.
static func tick(dt: float) -> bool:
	if not mode in ["auto", "klassisch"] or dt > 1.0:
		return false               # über einer Sekunde: Fenster war im Hintergrund
	if _rest > 0.0:
		_rest -= dt
		return false
	_sum += dt
	_n += 1
	if _sum < 2.5:
		return false
	var ms := _sum / _n * 1000.0
	_sum = 0.0
	_n = 0
	# Verdeckte oder nicht angeklickte Fenster bremst der Browser stark aus, das sagt nichts über das Gerät.
	if not Web.watched():
		_slow = 0
		_fast = 0
		return false
	var odd := ms > 250.0          # so langsam ist fast nur ein gebremstes Fenster: helfen, aber nicht merken
	_slow = _slow + 1 if ms > 31.0 else 0
	_fast = _fast + 1 if ms < 18.0 else 0
	if (_slow >= 2 or ms > 60.0) and level > 0:
		if odd:
			_keep = maxi(level, _keep)
		else:
			_cap = level - 1       # höher geht es in dieser Sitzung nicht mehr
			_keep = -1
		level -= 1
	elif _fast >= 6 and level < _cap:
		level += 1
		if level >= _keep:
			_keep = -1
	else:
		return false
	_reset()
	save()
	return true


## Wie fein 3D gerechnet wird. Handys haben sehr viele Bildpunkte, das kostet sonst am meisten.
static func scale(px: Vector2) -> float:
	return clampf(sqrt(MEGA[level] * 1e6 / maxf(1.0, px.x * px.y)), 0.45, 1.0)
