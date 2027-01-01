extends Node
## Töne im Park. Alles kommt aus echten Aufnahmen (tools/sounds.py, assets/audio/QUELLEN.md).
##
## Drei Regeln, damit es nicht nervt:
## 1. Ortsgebunden: at() ist nur in der Nähe zu hören, mit Seite links/rechts. Ab hear() Metern ist Schluss.
## 2. Viel los, aber nichts läuft im Kreis: von jedem Ton gibt es Fassungen, nie zweimal dieselbe hintereinander, und Pausen (WAIT).
## 3. Aus der Vogelperspektive hört man vor allem Natur. Je näher man herangeht, desto mehr hört man die Leute.

## Name -> wie viele Fassungen es gibt
const TAKES := {
	"yay": 4, "sneeze": 3, "eat": 4, "pour": 3, "snore": 4, "cry": 3, "sigh": 2, "applause": 3, "tap": 2, "knock": 1, "bark": 3, "meow": 3, "croak": 2, "rooster": 1,
	"honk": 3, "car": 3, "plane": 1, "saw": 3, "drill": 3, "chime": 3, "zip": 2, "whoosh": 3, "robot": 1,
	"giggle": 10, "cheer": 4, "whee": 5, "ooh": 2, "clap": 3, "sick": 5, "flush": 5, "splash": 3, "hammer": 4, "clank": 3, "clack": 4,
	"break": 2, "bell": 2, "horn": 2, "bus": 1, "coin": 3, "paper": 3, "camera": 1, "door": 2, "bin": 2, "bump": 3, "boom": 4, "step": 5,
	"grass": 4, "cash": 1, "drawer": 1, "printer": 1, "key": 3, "click": 3, "pop": 2, "place": 3, "error": 1, "page": 2, "swish": 2,
	"whistle": 3, "star": 3, "fixed": 2, "fanfare": 2, "sweep": 3, "boo": 2, "hello": 1, "pups": 3,
	"birds": 5, "sea": 3, "crickets": 2, "crowd": 3, "rain": 3,
	# zweite Lieferung (tools/sounds2.py); die Erkennungsmelodien heißen go_ und Bahn und haben je eine Fassung
	"creak": 5, "slosh": 4, "paddle": 2, "stream": 3, "plunge": 3, "bubble": 5, "buzz": 4, "motor": 4, "brakes": 2, "steam": 4, "toot": 4, "burner": 3,
	"fire": 3, "washer": 4, "propeller": 3, "bikebell": 5, "clink": 5, "ice": 4, "gulls": 2, "evil": 4, "clocktick": 3, "crow": 3, "robo": 1, "beeps": 5,
	"rattle": 4, "laughs": 5, "gasp": 3, "snap": 3, "can": 4, "sip": 3, "sizzle": 3, "cutlery": 2, "velcro": 3, "typing": 3, "keys": 2, "cow": 3,
	"sheep": 3, "pig": 3, "hen": 3, "duck": 1, "wind": 4, "jungle": 4, "deep": 4, "cicada": 3, "churchbell": 2, "snowstep": 5, "sandstep": 5, "skate": 1,
	"alarm": 2, "done": 5, "sparkle": 3, "tada": 3, "drumroll": 1, "uh": 2, "disco": 1, "boing": 4, "slideup": 3, "slidedown": 3, "troet": 3,
	"whalecall": 2, "womp": 1,
	"roar": 4, "rawr": 5, "stomp": 4, "volcano": 4,        # Dinoland (tools/sounds_dino.py)
	"owl": 3, "purr": 3, "huhu": 4, "haunt": 4,            # Halloweenland (tools/sounds_spuk.py)
	"jingles": 6, "bigbell": 4, "musicbox": 4, "hoho": 3, "jingle": 4,            # Weihnachtswunderland (tools/sounds_xmas.py)
	# dritte Lieferung (tools/sounds3.py)
	"scream": 9, "woo": 7, "woah": 3, "kidslaugh": 9, "hooray": 5, "fair": 4, "cafe": 3, "lift": 4, "hiss": 4, "latch": 4, "wheels": 4, "popcorn": 3, "fryer": 4,
	"icecubes": 5, "milk": 3, "balloonpop": 4, "burp": 6, "yawn": 4, "crunch": 7, "squeaktoy": 5, "rocket": 1, "crackle": 4, "windchime": 5, "thunderfar": 4, "macaw": 1, "monkey": 1,
	"wrench": 5, "wheel": 3, "baby": 5, "gallop": 4, "cancrash": 2, "register": 4, "windup": 4, "dunk": 4, "quack": 4,
}
## So viele Sekunden bleibt ein Ton danach mindestens still.
const WAIT := {
	"giggle": 2.4, "cheer": 7.0, "whee": 3.5, "ooh": 5.0, "clap": 7.0, "applause": 6.0, "yay": 3.0, "sick": 1.5, "flush": 1.2, "splash": 1.5, "hammer": 0.45, "clank": 1.5,
	"clack": 0.5, "break": 3.0, "bell": 9.0, "horn": 20.0, "bus": 8.0, "coin": 2.2, "paper": 2.0, "camera": 4.0, "door": 1.0, "bin": 2.0,
	"bump": 1.4, "boom": 0.35, "step": 0.2, "grass": 0.2, "boo": 8.0, "sweep": 1.2, "pop": 1.5, "place": 1.5, "fixed": 3.0, "cash": 6.0, "drawer": 4.0, "printer": 6.0,
	"sneeze": 6.0, "eat": 2.0, "pour": 2.5, "snore": 3.5, "cry": 3.5, "sigh": 5.0, "tap": 3.0, "knock": 4.0, "bark": 2.5, "meow": 2.5, "croak": 5.0, "rooster": 60.0,
	"wind": 9.0, "jungle": 9.0, "deep": 9.0, "gulls": 14.0, "stream": 5.0, "fire": 5.0, "motor": 3.0, "washer": 3.2, "propeller": 3.0, "steam": 2.6, "disco": 6.0, "evil": 7.0, "laughs": 7.0, "toot": 7.0, "whalecall": 7.0, "roar": 9.0, "rawr": 3.5, "stomp": 0.8, "volcano": 9.0, "owl": 9.0, "purr": 6.0, "huhu": 4.0, "haunt": 9.0, "jingles": 3.0, "bigbell": 3.0, "musicbox": 7.0, "hoho": 8.0, "jingle": 9.0,
	"cow": 9.0, "sheep": 9.0, "pig": 8.0, "hen": 8.0, "duck": 5.0, "crow": 10.0, "clocktick": 9.0, "churchbell": 60.0, "robo": 8.0, "troet": 4.5, "slideup": 5.0, "slidedown": 4.0, "sizzle": 4.0, "typing": 4.0, "can": 2.0,
	"scream": 2.6, "woo": 2.4, "woah": 6.0, "kidslaugh": 3.0, "hooray": 7.0, "lift": 1.1, "hiss": 2.0, "latch": 0.5, "wheels": 3.0, "popcorn": 5.0, "fryer": 4.0, "icecubes": 2.0, "milk": 5.0, "burp": 5.0, "yawn": 8.0, "crunch": 1.6, "squeaktoy": 3.0,
	"rocket": 0.8, "crackle": 1.6, "windchime": 14.0, "thunderfar": 12.0, "macaw": 9.0, "monkey": 14.0, "wrench": 0.6, "wheel": 2.0, "baby": 9.0, "gallop": 1.8, "cancrash": 0.6, "register": 5.0, "windup": 5.0, "dunk": 1.4, "quack": 5.0,
	"honk": 6.0, "car": 5.0, "plane": 12.0, "saw": 2.2, "drill": 2.4, "chime": 9.0, "zip": 1.0, "whoosh": 1.8, "robot": 3.0, "whistle": 5.0,
}
## Stimmen lassen sich gegenseitig kurz ausreden, sonst redet alles durcheinander.
const VOICES := ["giggle", "cheer", "whee", "ooh", "clap", "sick", "yay", "cry", "sigh", "sneeze", "scream", "woo", "woah", "kidslaugh", "hooray", "burp", "yawn", "baby", "hoho"]
## Wie weit ein Ton im Vergleich zu normalen Tönen trägt.
const FAR := {"whistle": 1.2, "whee": 1.25, "cheer": 1.2, "horn": 1.8, "boom": 5.0, "break": 1.4, "bell": 1.1, "step": 0.6, "coin": 0.6, "paper": 0.6, "door": 0.7, "pop": 0.6, "eat": 0.55, "sigh": 0.6, "snore": 0.6, "sneeze": 0.7, "pour": 0.65, "tap": 0.6, "zip": 0.5, "knock": 0.8, "flush": 0.75, "plane": 2.6, "car": 1.6, "honk": 1.6, "rooster": 1.6, "applause": 1.2, "toot": 1.4, "whalecall": 1.2, "evil": 1.1, "can": 0.6, "sip": 0.5, "sizzle": 0.6, "clink": 0.7, "typing": 0.6, "propeller": 1.3, "churchbell": 4.0, "roar": 1.4, "stomp": 0.9, "owl": 1.2, "purr": 0.5, "huhu": 1.0, "scream": 1.7, "woo": 1.4, "hooray": 1.3, "kidslaugh": 1.0, "lift": 0.9, "latch": 0.6, "wheels": 1.2, "popcorn": 0.6, "fryer": 0.6, "icecubes": 0.5, "milk": 0.6, "burp": 0.6, "yawn": 0.55, "crunch": 0.5, "squeaktoy": 0.6, "rocket": 4.0, "crackle": 5.0, "windchime": 0.8, "thunderfar": 9.0, "wrench": 0.7, "wheel": 0.7, "baby": 0.6, "gallop": 1.2, "cancrash": 0.8, "register": 0.6, "windup": 0.6}
const CFG := "user://ton.cfg"
const LEVELS := [0.0, 0.35, 0.65, 1.0]
const SLOT := 300.0                ## alle fünf Minuten das nächste Lied

var music := 2                     ## Lautstärke 0 bis 3
var sound := 3
var listener := Vector3.ZERO
var reach := 40.0
var raining := false
var log_: Array = []               ## nur für Tests: was wann wo gespielt wurde
var logging := false
var _pool: Array[AudioStreamPlayer3D] = []
var _flat: Array[AudioStreamPlayer] = []
var _bag := {}                     ## Name -> Reihenfolge der Fassungen
var _prev := {}
var _last := {}                    ## Name -> [Zeit, Stärke]
var _voice_t := -9.0
var _now := 0.0
var _music := AudioStreamPlayer.new()
var _tune := AudioStreamPlayer3D.new()
var _tune_v := 0.0
var _tune_song := ""
var _solo := false
var _roll := AudioStreamPlayer3D.new()
var _roll_v := 0.0
var _roll_p := Vector3.ZERO
var _amb := {}                     ## Name -> {p, t, v}
var _song := 0
var _slot := SLOT                  ## Sekunden, seit das letzte Lied angefangen hat
var _songs_left := {}              ## Land -> Lieder, die in dieser Runde noch nicht dran waren
var playing_song := -1             ## Nummer des Lieds im Land, -1 = Ruhe
var _asked := {}                   ## Länder, deren Liederpaket schon unterwegs ist
var _riding: Array = []            ## Töne, die mit etwas mitfahren: [Spieler, Knoten, Lautstärke, Reichweite]
var _started := false
var talk := true                    ## Theo spricht
var _mouth := AudioStreamPlayer.new()
var _words: Array[String] = []
var _said := ""
var _said_t := -99.0
var _jingle_t := -9.0
var _cut := RegEx.create_from_string("(?:[^.!?…]|\\.(?=\\d))+(?:[.!?…]+[“”\"]?|$)")
var _bad := RegEx.create_from_string("Oje|Oh nein|kaputt|müde|teuer|lang|Sturm|Achtung|Frechdachs|verlaufen|nötig|quietsch|finden nicht|Durst|Problem|schnell|[Bb]roken|tired|expensive|[Ss]torm|[Cc]areful|[Ww]atch out|[Rr]ascal|lost|urgent|squeak|thirsty|problem|Oh no|Oh dear")
const CALLS := {"good": ["Juhu!", "Hurra!", "Jippie!", "Wow!", "Super!", "Hihihi!", "Klasse!"], "bad": ["Oh nein!", "Oje, oje!", "Achtung!", "Uiuiui!", "Ach du liebe Zeit!"], "hey": ["Oh!", "Guck mal!", "Schau mal!", "Na so was!", "Huhu!"]}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 24:
		_pool.push_back(_space(AudioStreamPlayer3D.new()))
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_flat.push_back(p)
	var c := ConfigFile.new()
	if c.load(CFG) == OK:
		music = clampi(int(c.get_value("ton", "musik", music)), 0, 3)
		sound = clampi(int(c.get_value("ton", "sound", sound)), 0, 3)
		talk = bool(c.get_value("ton", "theo", c.get_value("ton", "bommel", talk)))
	add_child(_music)
	_space(_tune)
	_space(_roll)
	for i in ENGINES + 2:
		_eng.push_back([_space(AudioStreamPlayer3D.new()), 0, "", 0.0, 1.0, Vector3.ZERO])
	add_child(_mouth)
	_mouth.finished.connect(_next_word)
	for n: String in ["birds", "sea", "crickets", "crowd", "rain", "wind", "jungle", "cicada", "deep", "volcano", "haunt", "jingle", "fair"]:
		var p := AudioStreamPlayer.new()
		p.volume_db = -60.0
		add_child(p)
		_amb[n] = {"p": p, "t": randf_range(1.0, 7.0), "v": 0.0}


## Die Entfernung rechnen wir selbst, der Spieler sorgt nur für links und rechts.
func _space(p: AudioStreamPlayer3D) -> AudioStreamPlayer3D:
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	p.attenuation_filter_cutoff_hz = 20500.0
	p.max_db = 0.0
	p.panning_strength = 0.8
	add_child(p)
	return p


func start() -> void:
	if _started:
		return
	_started = true
	_roll.stream = load("res://assets/audio/roll.ogg")
	(_roll.stream as AudioStreamOggVorbis).loop = true
	_slot = SLOT - 1.5


func remember() -> void:
	var c := ConfigFile.new()
	c.set_value("ton", "musik", music)
	c.set_value("ton", "sound", sound)
	c.set_value("ton", "theo", talk)
	c.save(CFG)


## So weit hört man, in Metern um die Bildmitte oder um die eigene Figur.
func hear() -> float:
	return clampf(6.0 + reach * 0.36, 10.0, 20.0)


## Lautstärke eines Tons an diesem Ort: in der Nähe 1, am Rand der Hörweite 0, dahinter nichts.
func gain(pos: Vector3, far := 1.0) -> float:
	var d := listener.distance_to(pos)
	var r := hear() * far
	if d >= r:
		return 0.0
	var near := 1.0 - d / r
	return near * near * (3.0 - 2.0 * near) * clampf(22.0 / reach, 0.3, 1.0)


func set_music(v: int) -> void:
	music = v
	if v == 0:
		_music.stop()
		_tune.stop()
		playing_song = -1
	else:
		_music.volume_db = _music_db()
		if not _music.playing:
			_slot = SLOT


func set_sound(v: int) -> void:
	sound = v
	if v == 0:
		_roll.stop()


## Theo spricht. Jeder feste Satz ist fertig aufgenommen (tools/theo.py); für Sätze mit Namen oder Zahlen ruft er etwas Passendes.
## Wahr, wenn er etwas sagt. Redet er schon, kommt der neue Satz danach dran; now unterbricht (Geschichte, Anleitung).
func say(text: String, now := false) -> bool:
	if not talk or sound == 0 or not _started:
		return false
	if text == _said and _now - _said_t < 25.0:
		return true
	_said = text
	_said_t = _now
	if now:
		_words.clear()
	elif _words.size() > 14:
		return true                    # so viel hat er noch vor, das liest man lieber
	var called := false
	var bad := _bad.search(text) != null
	text = Loc.t(text)
	for m in _cut.search_all(text.replace("\n", " ")):
		var s := m.get_string().strip_edges()
		var f := Loc.voice(s)
		if ResourceLoader.exists(f):
			_words.push_back(f)
		elif not called and s.length() > 2:
			called = true
			var w: String = (CALLS.bad if bad or _bad.search(text) else CALLS.good if text.contains("!") else CALLS.hey).pick_random()
			_words.push_back(Loc.voice(Loc.t(w)))
	if now or not _mouth.playing:
		_mouth.stop()
		_next_word()
	return true


func talking() -> bool:
	return _mouth.playing or not _words.is_empty()


func hush() -> void:
	_words.clear()
	_mouth.stop()


func _next_word() -> void:
	if _words.is_empty():
		return
	var f: String = _words.pop_front()
	if not ResourceLoader.exists(f):
		_next_word()
		return
	_mouth.stream = load(f)
	_mouth.volume_db = linear_to_db(0.95 * LEVELS[sound])
	_mouth.play()


## Derselbe Anlass klingt nicht immer gleich.
const MORE := {"fanfare": ["fanfare", "tada", "tada"], "star": ["star", "sparkle"], "error": ["error", "uh"], "pop": ["pop", "pop", "bubble"]}


## Bedienung: leise und immer in der Mitte.
func ui(name: String, vol := 1.0) -> void:
	if sound == 0:
		return
	name = (MORE[name] as Array).pick_random() if MORE.has(name) else name
	var l: Array = _last.get("ui_" + name, [-9.0, 0.0])
	if _now - float(l[0]) < (2.5 if name == "fanfare" else 0.07):
		return
	_last["ui_" + name] = [_now, vol]
	var p := _free_flat()
	p.stream = _take(name)
	p.volume_db = linear_to_db(vol * 0.55 * LEVELS[sound])
	p.pitch_scale = randf_range(0.97, 1.03)
	p.play()
	_note(name, listener, vol)


## Ein Ton an einem Ort im Park.
func at(name: String, pos: Vector3, vol := 1.0, far := 0.0) -> void:
	var v := vol * gain(pos, far if far > 0.0 else float(FAR.get(name, 1.0)))
	if v < 0.03 or sound == 0:
		return
	var l: Array = _last.get(name, [-99.0, 0.0])
	var gone: float = _now - float(l[0])
	# ein deutlich näherer Ton oder einer von ganz woanders darf früher
	var other: bool = l.size() > 2 and (l[2] as Vector3).distance_to(pos) > 5.0
	if gone < float(WAIT.get(name, 1.0)) * (0.4 if other or v > float(l[1]) * 2.5 else 1.0):
		return
	if name.begins_with("go_") or name == "done":        # Melodien der Bahnen: immer nur eine zur Zeit
		if _now - _jingle_t < 4.5:
			return
		_jingle_t = _now
	if name in VOICES:
		if _now - _voice_t < 0.55:
			return
		_voice_t = _now
	_last[name] = [_now, v, pos]
	_place(name, pos, v)


## Erkennungsmelodie einer Bahn. Bahnen ohne eigene nehmen die der Achterbahn.
func jingle(id: String) -> String:
	return "go_" + (id if TAKES.has("go_" + id) else "coaster")


## Was die eigene Figur tut, hört man immer.
func own(name: String, pos: Vector3, vol := 1.0) -> void:
	if sound > 0:
		_last[name] = [_now, vol]
		_place(name, pos, vol)


## Ein Marimba-Ton, 0 bis 15 (zwei Oktaven C-Dur). Für Funkelspuren, Klavier und Tanzen.
func tone(i: int, vol := 0.7) -> void:
	if sound == 0:
		return
	var p := _free_flat()
	p.stream = load("res://assets/audio/note_%d.ogg" % clampi(i, 0, 15))
	p.volume_db = linear_to_db(vol * LEVELS[sound])
	p.pitch_scale = 1.0
	p.play()


## Wie at(), aber der Ton fährt mit: Der Jubel saust mit dem Wagen vorbei.
func on(name: String, node: Node3D, vol := 1.0) -> void:
	var before := _note_n
	at(name, node.global_position, vol)
	if _note_n != before:
		_riding.push_back([_newest, node, vol, float(FAR.get(name, 1.0)), _newest.stream])


func _ride_along() -> void:
	for i in range(_riding.size() - 1, -1, -1):
		var r: Array = _riding[i]
		var p: AudioStreamPlayer3D = r[0]
		if not p.playing or p.stream != r[4] or not is_instance_valid(r[1]):
			_riding.remove_at(i)
			continue
		var pos: Vector3 = (r[1] as Node3D).global_position
		p.global_position = _ear(pos)
		p.volume_db = linear_to_db(maxf(0.001, minf(1.0, float(r[2]) * gain(pos, r[3])) * LEVELS[sound]))


var _note_n := 0
var _newest: AudioStreamPlayer3D

func _place(name: String, pos: Vector3, v: float) -> void:
	var p := _free()
	p.stream = _take(name)
	p.volume_db = linear_to_db(minf(1.0, v) * LEVELS[sound])
	p.pitch_scale = randf_range(0.95, 1.06)
	p.global_position = _ear(pos)
	p.play()
	_newest = p
	_note_n += 1
	_note(name, pos, v)


## Lage im Verhältnis zur Kamera, damit links auch links klingt.
func _ear(pos: Vector3) -> Vector3:
	var c := get_viewport().get_camera_3d()
	if c == null:
		return pos
	var side := clampf(c.global_basis.x.dot(pos - listener) / hear(), -1.0, 1.0)
	return c.global_position + (c.global_basis.x * side - c.global_basis.z * 1.1) * 3.0


func _free() -> AudioStreamPlayer3D:
	for p in _pool:
		if not p.playing:
			return p
	return _pool[randi() % _pool.size()]


func _free_flat() -> AudioStreamPlayer:
	for p in _flat:
		if not p.playing:
			return p
	return _flat[randi() % _flat.size()]


## Fassungen wie Karten ziehen: erst alle einmal, nie zweimal dieselbe hintereinander.
func _take(name: String) -> AudioStream:
	if name == "grass":
		name = {"snow": "snowstep", "desert": "sandstep", "deep": "sandstep", "dino": "sandstep", "xmas": "snowstep"}.get(Game.isle, name)
	var n: int = TAKES.get(name, 1)
	var bag: Array = _bag.get(name, [])
	if bag.is_empty():
		bag = range(n)
		bag.shuffle()
		if n > 1 and bag.back() == _prev.get(name, -1):
			bag.push_front(bag.pop_back())
		_bag[name] = bag
	var i: int = bag.pop_back()
	_prev[name] = i
	return load("res://assets/audio/%s_%d.ogg" % [name, i])


func _note(name: String, pos: Vector3, v: float) -> void:
	if logging:
		log_.push_back([_now, name, int(_prev.get(name, 0)), listener.distance_to(pos), v])


## Fahrgeräusch einer Bahn: Motor, Räder, Wasser, Fahrtwind. Wer fährt, meldet sich in jedem Schritt mit seiner Lautstärke,
## wer sich nicht mehr meldet, verklingt. Die Lautstärke folgt der Bewegung, darum klingt nichts nach Dauerschleife.
const ENGINES := 7                 ## so viele Fahrgeräusche klingen höchstens zugleich
const KINDS := ["motor", "wood", "rail", "water", "air", "chain", "bubble", "hydro"]
var aboard: Ride = null            ## damit fährt man gerade selbst mit
var _eng: Array = []               ## [Spieler, Schlüssel, Art, Ziel, Tonhöhe, Ort]
var _want := {}                    ## Schlüssel -> [Art, Lautstärke, Tonhöhe, Ort]

func drive(key: int, kind: String, pos: Vector3, vol: float, pitch := 1.0, mine := false) -> void:
	if sound == 0 or not _started or vol <= 0.0:
		return
	var v := vol
	if not mine:
		var d := listener.distance_to(pos)
		var r := maxf(18.0, hear() * 1.25)
		if d >= r:
			return
		var near := 1.0 - d / r
		v *= near * near * (3.0 - 2.0 * near) * clampf(36.0 / reach, 0.45, 1.2)
	if v > 0.02:
		_want[key] = [kind, v, pitch, pos]


func _engines(dt: float, run: bool) -> void:
	var l := _want.keys()
	if l.size() > ENGINES:
		l.sort_custom(func(a: int, b: int) -> bool: return _want[a][1] > _want[b][1])
		l.resize(ENGINES)
	var open := {}
	for k: int in l:
		open[k] = true
	for e: Array in _eng:
		var p: AudioStreamPlayer3D = e[0]
		if open.has(e[1]) and _want[e[1]][0] == e[2] and run:
			var w: Array = _want[e[1]]
			open.erase(e[1])
			e[3] = w[1]
			e[4] = lerpf(e[4], w[2], minf(1.0, dt * 4.0))
			e[5] = w[3]
		else:
			e[3] = 0.0
		if not p.playing:
			continue
		p.pitch_scale = clampf(e[4], 0.4, 2.0)
		p.global_position = _ear(e[5])
		var now := lerpf(db_to_linear(p.volume_db), float(e[3]) * LEVELS[sound], minf(1.0, dt * 5.0))
		p.volume_db = linear_to_db(maxf(0.0005, now))
		if e[3] == 0.0 and now < 0.008:
			p.stop()
			e[1] = 0
	if run:
		for k: int in open:
			for e: Array in _eng:
				var p: AudioStreamPlayer3D = e[0]
				if p.playing:
					continue
				var w: Array = _want[k]
				var o: AudioStreamOggVorbis = load("res://assets/audio/run_%s.ogg" % w[0])
				o.loop = true
				p.stream = o
				p.volume_db = -50.0
				p.pitch_scale = w[2]
				p.global_position = _ear(w[3])
				p.play(randf_range(0.0, 5.5))
				e[1] = k
				e[2] = w[0]
				e[3] = w[1]
				e[4] = w[2]
				e[5] = w[3]
				break
	_want.clear()


## Rollen auf Schienen: klingt nur, solange wirklich etwas in der Nähe fährt.
func rumble(pos: Vector3, speed: float) -> void:
	var v := clampf(speed / 9.0, 0.0, 1.0) * gain(pos, 1.2)
	if v > _roll_v:
		_roll_v = v
		_roll_p = pos


## Drehorgel am Karussell. Spielt die Melodie einmal je Fahrt, nur dort.
func tune(pos: Vector3, song_ := "music_waltz", far := 0.9) -> void:
	var v := gain(pos, far)
	if song_ == _tune_song and v > _tune_v:
		_tune_v = v
		_roll_tune(pos)


func _roll_tune(pos: Vector3) -> void:
	_tune.global_position = _ear(pos)


func tune_start(pos: Vector3, song_ := "music_waltz", far := 0.9) -> bool:
	if not _started or music == 0 or sound == 0 or _tune.playing or gain(pos, far) < 0.05 or _now - float(_last.get("tune", -99.0)) < 25.0:
		return false
	_last["tune"] = _now
	_tune_song = song_
	_tune.stream = load("res://assets/audio/%s.ogg" % song_)
	_tune.volume_db = -60.0
	_tune.play()
	return true


## Lied fürs Rhythmusspiel, ohne Ort. Leer = aus.
func song(name: String) -> void:
	_tune.stop()
	if name == "":
		if _solo:
			_solo = false
			_music.stop()
			_slot = maxf(_slot, SLOT - 60.0)
		return
	_solo = true
	_music.stream = load("res://assets/audio/%s.ogg" % name)
	_music.volume_db = linear_to_db(0.75 * LEVELS[maxi(1, music)])
	_music.play()


func _music_db() -> float:
	return linear_to_db(0.4 * LEVELS[music])


func _process(dt: float) -> void:
	_now += dt
	if not _started:
		return
	var run := Game.speed > 0.0 and sound > 0
	_fade(_roll, _roll_v * 0.55 * LEVELS[sound] if run else 0.0, dt * 4.0, true)
	if _roll_v > 0.0:
		_roll.global_position = _ear(_roll_p)
		_roll.pitch_scale = lerpf(0.85, 1.12, minf(1.0, _roll_v))
	_roll_v = 0.0
	_engines(dt, run)
	if _tune.playing:
		_fade(_tune, _tune_v * 0.4 * LEVELS[music] if run else 0.0, dt * 2.0)
	_tune_v = 0.0
	_songs(dt)
	_ride_along()
	_nature(dt, run)
	_around(dt, run)


## Was in der Nähe steht, macht ab und zu Geräusche: Brunnen, Mühle, Backofen, Bett.
const LIVES := {"fountain": ["stream", 0.4], "pond": ["quack", 0.4], "mill": ["creak", 0.4], "windmill": ["creak", 0.4], "pizza": ["fire", 0.3], "pretzel": ["fire", 0.25], "burger": ["fryer", 0.4], "fries": ["fryer", 0.4],
	"popcorn": ["popcorn", 0.4], "drink": ["icecubes", 0.35], "slush": ["icecubes", 0.35], "cocoa": ["milk", 0.35], "balloon": ["squeaktoy", 0.3], "plush": ["squeaktoy", 0.35], "firstaid": ["yawn", 0.2], "toilet": ["door", 0.3], "hotel_tent": ["fire", 0.4], "hotel_shroom": ["clocktick", 0.3], "hotel_castle": ["churchbell", 0.35], "lab": ["bubble", 0.45], "atm": ["typing", 0.3],
	"game_ducks": ["quack", 0.4], "game_strong": ["hammer", 0.3], "game_wheel": ["wheel", 0.4], "game_cans": ["cancrash", 0.35], "game_race": ["gallop", 0.35], "game_throw": ["boing", 0.3], "game_claw": ["windup", 0.35], "dino": ["cow", 0.3], "snowman": ["bikebell", 0.25], "campfire": ["fire", 0.5]}
const ALSO := {"balloon": "balloonpop", "pizza": "cafe", "burger": "cafe", "fries": "cafe", "cocoa": "cafe", "drink": "cafe"}
const AROUND := {"cloud": [["windchime", 0.4]], "jungle": [["macaw", 0.35], ["monkey", 0.35], ["croak", 0.3]]}
var _near_t := 2.0

func _around(dt: float, run: bool) -> void:
	_near_t -= dt
	if _near_t > 0.0 or not run or Game.park == null:
		return
	_near_t = randf_range(0.7, 1.9)
	for i in 6:
		var b: Building = Game.park.buildings.pick_random() if not Game.park.buildings.is_empty() else null
		if b and LIVES.has(b.id) and b.works <= 0.0 and b.position.distance_to(listener) < hear():
			at(ALSO[b.id] if ALSO.has(b.id) and randf() < 0.35 else LIVES[b.id][0], b.position, LIVES[b.id][1])
			return
	# sonst meldet sich ab und zu das Land selbst, irgendwo in der Nähe
	if randf() < 0.3:
		var far: Array = AROUND.get(Game.isle, [])
		if raining and Game.isle != "snow" and randf() < 0.5:
			far = [["thunderfar", 0.35]]
		if not far.is_empty():
			var c: Array = far.pick_random()
			var w := randf() * TAU
			at(c[0], listener + Vector3(cos(w), 0.3, sin(w)) * randf_range(6.0, 16.0), c[1])


## Gleitet auf die Lautstärke. auto: schaltet den Ton ganz ab, wenn er nicht gebraucht wird.
func _fade(p: Node, v: float, k: float, auto := false) -> void:
	var now := lerpf(db_to_linear(p.volume_db), v, minf(1.0, k))
	if auto:
		if v > 0.02 and not p.playing:
			p.play(randf_range(0.0, 8.0))
			now = 0.01
		elif p.playing and v <= 0.0 and now < 0.01:
			p.stop()
	p.volume_db = linear_to_db(maxf(0.001, now))


## Alle fünf Minuten beginnt das nächste Lied des Landes, zwischendurch hört man den Park. Erst wenn alle zehn dran waren, fängt die Runde neu an.
## Die Lieder liegen je Land in einem eigenen Paket und kommen im Hintergrund nach (Lands.music). Bis dahin spielt die Drehorgel.
func _songs(dt: float) -> void:
	if music == 0 or _solo:
		return
	_slot += dt
	if _music.playing:
		# am Karussell macht die Parkmusik Platz
		_music.volume_db = lerpf(_music.volume_db, _music_db() - (9.0 if _mouth.playing else 0.0) - (6.0 if aboard else 0.0) - (24.0 if _tune.playing and db_to_linear(_tune.volume_db) > 0.05 else 0.0), minf(1.0, dt * 2.0))
		return
	playing_song = -1
	if Game.park and not _asked.has(Game.isle) and _slot > SLOT - 1.0:
		_asked[Game.isle] = true
		Lands.music(Game.isle, func(_ok: bool) -> void: _slot = maxf(_slot, SLOT - 2.0))
		_slot = SLOT - 25.0        # so lange darf das Paket brauchen
	if _slot >= SLOT:
		next_song()


func next_song() -> void:
	if music == 0 or _solo or not _started:
		return
	_slot = 0.0
	var isle := Game.isle
	if not Lands.has_music(isle):
		_song += 1
		playing_song = -1
		_music.stream = load("res://assets/audio/%s.ogg" % ["music_waltz", "music_stroll"][_song % 2])
	else:
		var left: Array = _songs_left.get(isle, [])
		if left.is_empty():
			left = range(Songs.COUNT)
			left.shuffle()
			if left.back() == playing_song:
				left.push_front(left.pop_back())
		# abends lieber die ruhigen
		var n: int = left.back()
		if Game.day > 0.6 and Game.day < 0.95:
			for k: int in left:
				if k in Songs.CALM.get(isle, []):
					n = k
		left.erase(n)
		_songs_left[isle] = left
		playing_song = n
		_music.stream = load(Songs.path(isle, n))
	_music.volume_db = _music_db()
	_music.play()


## Titel des laufenden Lieds oder "".
func song_name() -> String:
	return Loc.t(Songs.TITLES[Game.isle][playing_song]) if _music.playing and playing_song >= 0 and Songs.TITLES.has(Game.isle) else ""


## Natur und Stimmengewirr kommen in einzelnen, langen Stücken mit Pausen dazwischen.
func _nature(dt: float, run: bool) -> void:
	var dark := Game.day > 0.55 and Game.day < 0.95
	var far := clampf((reach - 14.0) / 40.0, 0.0, 1.0)
	var coast := 0.0
	var people := 0.0
	if Game.park:
		var e := Island.edge(listener.x, listener.z, Island.shape(Park.land))
		coast = clampf(1.0 - e / 26.0, 0.0, 1.0)
		if Game.park.crowd:
			people = Game.park.crowd.near(listener, hear())
	else:
		coast = 0.5
	var want := {
		"birds": 0.0 if dark or raining else lerpf(0.22, 0.3, far) * float({"desert": 0.25, "snow": 0.4, "jungle": 0.5, "cloud": 0.0, "deep": 0.0, "dino": 0.3, "spuk": 0.15, "xmas": 0.3}.get(Game.isle, 1.0)),
		"crickets": 0.3 * float({"snow": 0.0, "cloud": 0.0, "deep": 0.0, "spuk": 0.0, "xmas": 0.0}.get(Game.isle, 1.0)) if dark and not raining else 0.0,
		"wind": float({"desert": 0.34, "snow": 0.4, "cloud": 0.36, "deep": 0.0}.get(Game.isle, 0.06)) * lerpf(0.7, 1.0, far),
		"jungle": 0.42 if Game.isle == "jungle" and not raining else 0.0,
		"cicada": 0.2 if Game.isle in ["desert", "jungle", "dino"] and not raining else 0.0,
		"deep": 0.5 if Game.isle == "deep" else 0.0,
		"volcano": 0.42 if Game.isle == "dino" else 0.0,
		"haunt": 0.46 if Game.isle == "spuk" and not raining else 0.0,
		"jingle": 0.40 if Game.isle == "xmas" and not raining else 0.0,
		"sea": 0.5 * coast * float(Game.isle != "deep"),
		"crowd": 0.55 * clampf(people / 28.0, 0.0, 1.0) * lerpf(1.0, 0.45, far),
		"fair": 0.4 * clampf((people - 12.0) / 30.0, 0.0, 1.0) * lerpf(1.0, 0.6, far) * float(not dark),
		"rain": 0.42 if raining else 0.0,
	}
	for n: String in _amb:
		var a: Dictionary = _amb[n]
		var p: AudioStreamPlayer = a.p
		var v: float = want[n] * LEVELS[sound] if run else 0.0
		if p.playing:
			_fade(p, v, dt * 1.2)
			continue
		a.t -= dt * (1.0 if v > 0.02 else 0.0)
		if a.t <= 0.0:
			a.t = {"birds": randf_range(7.0, 24.0), "sea": randf_range(2.0, 9.0), "crickets": randf_range(5.0, 14.0), "crowd": randf_range(3.0, 10.0), "rain": 0.05, "wind": randf_range(3.0, 12.0), "jungle": randf_range(2.0, 8.0), "cicada": randf_range(8.0, 22.0), "deep": randf_range(1.0, 5.0), "volcano": randf_range(4.0, 12.0), "haunt": randf_range(3.0, 11.0), "jingle": randf_range(3.0, 11.0), "fair": randf_range(5.0, 16.0)}[n]
			p.stream = _take(n)
			p.pitch_scale = randf_range(0.94, 1.06)
			p.volume_db = linear_to_db(maxf(0.001, v))
			p.play()
