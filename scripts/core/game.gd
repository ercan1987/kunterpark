extends Node
## Spielstand und Ereignisse, die alle anderen Teile kennen dürfen.

signal money_changed(amount: int, delta: int)
signal toast(text: String, icon: String)
signal say(text: String)
signal mission_changed
signal mission_done(text: String, reward: int)
signal unlocked(ids: Array)
signal stats_changed

const SAVE := "user://kunterpark.save"

var mode := "story"
var money := 8000
var stars := 0
var mission := 0
var speed := 1.0
var gtime := 0.0
var day := 0.18       ## 0..1, 0 = Morgen, 0.5 = Abend, 0.75 = Nacht
var day_auto := true
var touch := false
var happiness := 80.0
var guests := 0
var ride_seen := false
var fireworks := 0
var earned := 0
var voice := false
var quality := 2

var park: Park
var _voice_id := ""

## Aufgaben im Abenteuer. "need" wird in progress() ausgewertet.
const MISSIONS := [
	{"id": "ride1", "text": "Baue dein erstes Fahrgeschäft!", "tip": "Tippe unten auf „Fahrgeschäfte“ und such dir eins aus. Der Eingang soll am Weg stehen.", "need": 1, "reward": 500},
	{"id": "shops", "text": "Baue eine Limobude, eine Eisbude und ein Klohäuschen", "tip": "Besucher bekommen Durst und Hunger, und dann müssen sie aufs Klo!", "need": 3, "reward": 800},
	{"id": "deco", "text": "Pflanze 10-mal Deko", "tip": "In einem schönen Park haben alle bessere Laune.", "need": 10, "reward": 900},
	{"id": "staff", "text": "Stelle Putzi und Schraubi ein", "tip": "Putzi macht sauber, Schraubi repariert.", "need": 2, "reward": 1500},
	{"id": "coaster", "text": "Baue die Rasende Raupe!", "tip": "Deine erste Achterbahn! Tippe Punkte auf die Wiese, oder nimm den Zauberstab.", "need": 1, "reward": 1200},
	{"id": "ridecam", "text": "Fahre selbst eine Runde mit!", "tip": "Tippe ein Fahrgeschäft an und drücke „Mitfahren“.", "need": 1, "reward": 600},
	{"id": "guests60", "text": "Hab 60 Besucher auf einmal im Park", "tip": "Mehr Fahrgeschäfte locken mehr Besucher an.", "need": 60, "reward": 1500},
	{"id": "loop", "text": "Baue eine Achterbahn mit Looping", "tip": "Beim Bauen gibt es einen Looping-Knopf. Drück ihn und tippe auf die Wiese.", "need": 1, "reward": 1500},
	{"id": "all5", "text": "Hab alle 5 Fahrgeschäfte im Park", "tip": "Karussell, Wal, Törtchenrad, Frosch und Raupe.", "need": 5, "reward": 2000},
	{"id": "guests120", "text": "120 Besucher und super Laune", "tip": "Du brauchst 120 Besucher und mindestens 75 % gute Laune.", "need": 120, "reward": 5000},
]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(dt: float) -> void:
	var t := dt * speed
	gtime += t
	RenderingServer.global_shader_parameter_set("gtime", gtime)
	if day_auto and speed > 0.0:
		day = fposmod(day + t / 420.0, 1.0)


func free_mode() -> bool:
	return mode == "free"


func is_unlocked(id: String) -> bool:
	return free_mode() or Catalog.item(id).get("stars", 0) <= stars


func can_pay(amount: int) -> bool:
	return free_mode() or money >= amount


func pay(amount: int) -> void:
	if amount == 0:
		return
	if not free_mode():
		money -= amount
	money_changed.emit(money, -amount)


func earn(amount: int) -> void:
	if amount <= 0:
		return
	money += amount
	earned += amount
	money_changed.emit(money, amount)


func progress() -> int:
	if mission >= MISSIONS.size() or park == null:
		return 0
	match MISSIONS[mission].id:
		"ride1": return mini(1, park.count_cat("ride", true))
		"shops": return mini(1, park.count("drink")) + mini(1, park.count("ice") + park.count("fries")) + mini(1, park.count("toilet"))
		"deco": return park.count_cat("deco")
		"staff": return mini(1, park.staff.count("cleaner")) + mini(1, park.staff.count("mechanic"))
		"coaster": return mini(1, park.count_open("coaster"))
		"ridecam": return 1 if ride_seen else 0
		"guests60", "guests120":
			if MISSIONS[mission].id == "guests120" and happiness < 75.0:
				return mini(guests, 119)
			return guests
		"loop": return park.count_loops()
		"all5":
			var n := 0
			for id: String in Catalog.ids("ride"):
				n += mini(1, park.count_open(id))
			return n
	return 0


func check_mission() -> void:
	if free_mode() or mission >= MISSIONS.size():
		return
	var m: Dictionary = MISSIONS[mission]
	if progress() >= m.need:
		mission += 1
		stars += 1
		earn(m.reward)
		mission_done.emit(m.text, m.reward)
		var news := Catalog.ITEMS.keys().filter(func(k: String) -> bool: return Catalog.ITEMS[k].get("stars", 0) == stars)
		if not news.is_empty():
			unlocked.emit(news)
		mission_changed.emit()
		if mission < MISSIONS.size():
			say.emit(MISSIONS[mission].tip)
		else:
			say.emit("Du hast alle Aufgaben geschafft! Du bist der beste Parkchef der Welt!")


# --- Vorlesen ----------------------------------------------------------------

func speak(text: String) -> void:
	if not voice:
		return
	if _voice_id == "":
		var v := DisplayServer.tts_get_voices_for_language("de")
		if v.is_empty():
			return
		_voice_id = v[0]
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(text, _voice_id, 80, 1.15, 1.0)


# --- Speichern ---------------------------------------------------------------

func has_save() -> bool:
	return FileAccess.file_exists(SAVE)


func save_game() -> bool:
	if park == null:
		return false
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({
		"v": 1, "mode": mode, "money": money, "stars": stars, "mission": mission, "day": day,
		"ride_seen": ride_seen, "earned": earned, "park": park.to_dict(),
	}))
	return true


func read_save() -> Dictionary:
	if not has_save():
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	return d if d is Dictionary and d.has("park") else {}


func reset(new_mode: String) -> void:
	mode = new_mode
	money = 8000
	stars = 0
	mission = 0
	speed = 1.0
	day = 0.18
	happiness = 80.0
	guests = 0
	ride_seen = false
	earned = 0


func apply(d: Dictionary) -> void:
	reset(str(d.get("mode", "story")))
	money = int(d.get("money", 8000))
	stars = int(d.get("stars", 0))
	mission = int(d.get("mission", 0))
	day = float(d.get("day", 0.18))
	ride_seen = bool(d.get("ride_seen", false))
	earned = int(d.get("earned", 0))
