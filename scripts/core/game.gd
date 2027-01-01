extends Node
## Spielstand und Ereignisse, die alle anderen Teile kennen dürfen.

signal money_changed(amount: int, delta: int)
signal toast(text: String, icon: String)
signal say(text: String)
var say_at: Variant = null         ## Ort zum gerade gesagten Satz, siehe tell()
var toast_at: Variant = null
var _told := {}
const AGAIN := 300.0               ## so viele Sekunden kommt dieselbe Meldung nicht noch einmal


## Theo meldet etwas aus dem Park. key: Art der Meldung, at: wo es ist (Ort, Bauwerk, Figur). Falsch, wenn er das gerade erst gesagt hat.
func tell(key: String, text: String, at: Variant = null) -> bool:
	if not fresh(key):
		return false
	say_at = at
	say.emit(text)
	say_at = null
	return true


func fresh(key: String) -> bool:
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_told.get(key, -INF)) < AGAIN:
		return false
	_told[key] = now
	return true


## Kurze Nachricht am oberen Rand, die beim Antippen zur Stelle führt.
func news(text: String, icon: String, at: Variant) -> void:
	toast_at = at
	toast.emit(text, icon)
	toast_at = null
signal mission_changed
signal mission_done(text: String, reward: int)
signal unlocked(ids: Array)
signal stats_changed
signal post_came
signal egg_touched
signal rare_met(g: Guest)
signal did(id: String, n: int)     ## der Besucher hat etwas gemacht, siehe count_stat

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
var difficulty := "normal"     ## easy, normal, hard
var stats := {}                ## Zähler fürs Selbermachen (photos, wins, trash ...)
var stamps := {}
var pocket := 60               ## Taschengeld der eigenen Figur
var look := {"shirt": 0, "hair": 0, "style": 1, "skin": 1, "pants": 2, "eyes": 0, "pattern": 1, "short": 0, "shoes": 0}
var bag := {}                  ## Rucksack: Ding -> Anzahl
var home := {}                 ## Andenken zu Hause
var earned := 0
var voice := false

var park_name := "Mein Park"
var isle := "home"             ## auf dieser Insel wird gerade gespielt
var friends: Array = []        ## Stammgäste, siehe Regulars
var friend_day := 0
var post: Array = []           ## Postkarten, neueste zuerst
var album := {}                ## seltene Besucher: Name -> wie oft getroffen
var pet := {}                  ## Haustier: {kind, name, care, ...} oder {egg}
var loan := {}                 ## offener Kredit, siehe Bank
var floats: Array = []         ## selbst zusammengestellte Parade
var away := {}                 ## Inseln, die gerade warten: Insel -> {park, director, money, mission, income}

var hero := {}                     ## Heldenpass des Besuchers, siehe Hero
var fair := {}                 ## Lose, Sammelfiguren und Stufen an den Spielbuden, siehe Pals
var tale := {}                     ## Stand der Geschichte, siehe Tale
var helper := {}                   ## beim Mitbauen im Park eines Freundes: {money, free, ids}, siehe Together
var park: Park
var _voice_id := ""

## Aufgaben im Abenteuer. "k" ist die Art, siehe progress().
const HOME_MISSIONS := [
	{"k": "rides", "need": 1, "reward": 500, "text": "Baue dein erstes Fahrgeschäft!", "tip": "Tippe unten auf „Bauen“ und such dir eine Bahn aus. Der Eingang soll am Weg stehen."},
	{"k": "basics", "need": 3, "reward": 800, "text": "Baue eine Limobude, eine Eisbude und ein Klohäuschen", "tip": "Besucher bekommen Durst und Hunger, und dann müssen sie aufs Klo!"},
	{"k": "deco", "need": 10, "reward": 900, "text": "Pflanze 10-mal Deko", "tip": "In einem schönen Park haben alle bessere Laune."},
	{"k": "staff", "need": 2, "reward": 1500, "text": "Stelle Putzi und Schraubi ein", "tip": "Tippe unten auf „Team“. Putzi macht sauber, Schraubi repariert."},
	{"k": "build", "id": "coaster", "need": 1, "reward": 1200, "text": "Baue die Rasende Raupe!", "tip": "Deine erste Achterbahn! Setze Stück für Stück an, oder nimm den Zauberstab."},
	{"k": "stat", "id": "snacks", "need": 1, "reward": 500, "text": "Geh selbst in den Park und kauf dir etwas", "tip": "Tippe unten auf „Besuchen“. Dann läufst du als Besucher durch deinen Park!"},
	{"k": "stat", "id": "rides", "need": 1, "reward": 600, "text": "Stell dich an und fahre selbst mit!", "tip": "Lauf als Besucher zum Eingang einer Bahn und drücke „Anstellen“."},
	{"k": "guests", "need": 60, "reward": 1500, "text": "Hab 60 Besucher auf einmal im Park", "tip": "Mehr Fahrgeschäfte und mehr verschiedene Buden locken mehr Besucher an."},
	{"k": "hotels", "need": 1, "reward": 2000, "text": "Baue eine Unterkunft für müde Besucher", "tip": "Bei „Bauen“ und „Hotels“ gibt es Zeltplatz, Pilzpension und Schlosshotel."},
	{"k": "stat", "id": "cashed", "need": 3, "reward": 900, "text": "Kassiere selbst 3 Gäste am Tor", "tip": "Tippe das Kassenhäuschen am Tor an und drücke „Selbst kassieren“. Vergiss das Wechselgeld nicht!"},
	{"k": "games", "need": 1, "reward": 700, "text": "Baue eine Spielbude", "tip": "Entenangeln macht auch dir Spaß. Du kannst nämlich selbst mitspielen!"},
	{"k": "stat", "id": "wins", "need": 1, "reward": 700, "text": "Gewinne selbst an einer Spielbude", "tip": "Lauf als Besucher zu einer Spielbude und spiel eine Runde."},
	{"k": "loops", "need": 1, "reward": 1500, "text": "Baue eine Achterbahn mit Looping", "tip": "Beim Bauen gibt es ein Looping-Stück. Setz es einfach an."},
	{"k": "shopkinds", "need": 6, "reward": 1200, "text": "Hab 6 verschiedene Buden", "tip": "Die Besucher mögen Abwechslung. Nicht alle wollen immer Eis."},
	{"k": "stat", "id": "upgrades", "need": 1, "reward": 900, "text": "Verbessere eine Bahn oder Bude", "tip": "Tippe ein Gebäude an und drücke „Super-Umbau“. Buden sind billiger als Bahnen."},
	{"k": "ridekinds", "need": 5, "reward": 2000, "text": "Hab 5 verschiedene Fahrgeschäfte", "tip": "Jede neue Bahn lockt andere Besucher an."},
	{"k": "build", "id": "crew", "need": 1, "reward": 1500, "text": "Baue ein Pausenhaus für deine Helfer", "tip": "Müde Helfer arbeiten langsam. Im Pausenhaus gibt es Kakao, eine Hängematte und Kurse. Du findest es bei den Helfern."},
	{"k": "stat", "id": "trained", "need": 1, "reward": 1500, "text": "Lass einen Helfer etwas lernen", "tip": "Tippe einen Helfer an und drücke auf „+1“. Dann geht er zum Kurs ins Pausenhaus."},
	{"k": "stat", "id": "inventions", "need": 1, "reward": 1500, "text": "Lass Professor Uhu etwas erfinden", "tip": "Die Erfinderwerkstatt findest du unter „Team“ bei den Häusern. Du suchst aus, was er bastelt!"},
	{"k": "stat", "id": "photos", "need": 3, "reward": 700, "text": "Mach 3 Fotos im Park", "tip": "Im Besuchermodus gibt es einen Foto-Knopf."},
	{"k": "stat", "id": "goals", "need": 3, "reward": 1500, "text": "Schaffe 3 Tagesziele", "tip": "Das Tagesziel siehst du oben, wenn du auf den Kalender tippst."},
	{"k": "stat", "id": "parades", "need": 1, "reward": 1500, "text": "Lass eine Parade durch den Park ziehen", "tip": "Tippe oben rechts auf das Menü, dann auf „Feiern“."},
	{"k": "guests", "need": 100, "reward": 2000, "text": "Hab 100 Besucher auf einmal im Park", "tip": "Bau neue Bahnen und halte alle bei guter Laune."},
	{"k": "travel", "need": 1, "reward": 3000, "text": "Schaffe einen neuen Anreiseweg", "tip": "Tippe auf Bauen und dann auf „Vor dem Tor“: Parkplatz, Bus, Hafen und mehr."},
	{"k": "barrier", "need": 1, "reward": 2500, "text": "Baue einen Parkplatz mit Schranke", "tip": "Erst die Landstraße, dann der Parkplatz. Tippe ihn an und bau die Schranke dazu."},
	{"k": "stat", "id": "trash", "need": 10, "reward": 900, "text": "Heb selbst 10-mal Müll auf", "tip": "Lauf durch den Park und hilf Putzi beim Saubermachen."},
	{"k": "stat", "id": "lost_kids", "need": 1, "reward": 1800, "text": "Bring ein verlorenes Kind zu seinen Eltern", "tip": "Ab und zu läuft ein Kind einem Schmetterling nach. Dann erscheint unten ein gelber Knopf."},
	{"k": "shopkinds", "need": 12, "reward": 2500, "text": "Hab 12 verschiedene Buden", "tip": "Essen, Trinken, Andenken und Service: Von allem etwas!"},
	{"k": "tracks", "need": 2, "reward": 4000, "text": "Hab 2 verschiedene Bahnen aus dem Baukasten", "tip": "Rasende Raupe, Panoramabahn und Kanufahrt kannst du Stück für Stück selbst bauen."},
	{"k": "stat", "id": "inspector", "need": 1, "reward": 2500, "text": "Bestehe die Prüfung von Frau Penibel", "tip": "Sie kommt jeden dritten Tag. Sauber, schön und nichts kaputt, das mag sie."},
	{"k": "world", "need": 3, "reward": 4000, "text": "Bring eine Themenwelt auf 3 Sterne", "tip": "Bau ein Wahrzeichen aus der Deko und stell passende Bahnen, Buden und Deko rundherum auf."},
	{"k": "mood", "need": 85, "with": 80, "reward": 2000, "text": "85 % gute Laune mit 80 Besuchern", "tip": "Kurze Schlangen, faire Preise und viel Deko helfen."},
	{"k": "stat", "id": "gifts", "need": 2, "reward": 1500, "text": "Verschenke 2 Dinge aus deinem Rucksack", "tip": "Stell dich zu einem Besucher, öffne den Rucksack und drücke „Verschenken“."},
	{"k": "stat", "id": "bumps", "need": 10, "reward": 1500, "text": "Remple 10-mal im Krabbenscooter", "tip": "Bau den Krabbenscooter und lenke selbst!"},
	{"k": "deco", "need": 50, "reward": 2000, "text": "50 Stück Deko im Park", "tip": "Blumen, Bäume, Zwerge. Mach es richtig hübsch!"},
	{"k": "stamps", "need": 15, "reward": 2500, "text": "Sammle 15 Stempel", "tip": "Jede Bude und jede Bahn, die du selbst besuchst, gibt einen Stempel."},
	{"k": "ridekinds", "need": 8, "reward": 4000, "text": "Hab 8 verschiedene Fahrgeschäfte", "tip": "Fast alles, was es gibt!"},
	{"k": "stat", "id": "starred", "need": 1, "reward": 3000, "text": "Tritt selbst auf der Bühne auf", "tip": "Bau die Showbühne, lauf als Besucher hin und drücke „Selbst auftreten!“."},
	{"k": "guests", "need": 150, "reward": 4000, "text": "Hab 150 Besucher auf einmal im Park", "tip": "Jetzt wird es richtig voll!"},
	{"k": "levels", "need": 3, "reward": 9000, "text": "Bring 3 Gebäude auf Mega", "tip": "Mega ist sehr teuer. Fang mit einer Bude an und spare dann auf eine Mega-Bahn!"},
	{"k": "stat", "id": "days", "need": 12, "reward": 5000, "text": "Halte bis Tag 12 durch", "tip": "Jeden Tag wird es ein bisschen schwerer. Du schaffst das!"},
	{"k": "stat", "id": "hunts", "need": 1, "reward": 5000, "text": "Finde an einem Festtag alle versteckten Sachen", "tip": "Feste gibt es an zwei Tagen in jeder Jahreszeit. Lauf als Besucher durch den Park und such am Wegrand."},
	{"k": "ridekinds", "need": 10, "reward": 6000, "text": "Hab 10 verschiedene Fahrgeschäfte", "tip": "Es gibt 30 verschiedene. Schau in alle Gruppen im Baumenü!"},
	{"k": "stamps", "need": 30, "reward": 6000, "text": "Sammle 30 Stempel", "tip": "Besuche selbst möglichst viele Bahnen und Buden."},
	{"k": "group", "id": "water", "need": 2, "reward": 6000, "text": "Baue 2 verschiedene Wasserbahnen", "tip": "Biberbahn, Strudel-Rafting oder Piratenspritzer. Hauptsache nass!"},
	{"k": "stat", "id": "targets", "need": 5, "reward": 4000, "text": "Triff 5 Zielscheiben beim Piratenspritzer", "tip": "Fahre selbst mit und drücke nach vorne, dann spritzt du."},
	{"k": "ridekinds", "need": 15, "reward": 8000, "text": "Hab 15 verschiedene Fahrgeschäfte", "tip": "Ab der neunten Bahn ist der Unterhalt viel billiger. Große Parks lohnen sich!"},
	{"k": "land", "need": 1, "reward": 25000, "text": "Vergrößere die Insel", "tip": "Das ist sehr teuer! Spare darauf und schau oben rechts im Menü."},
	{"k": "group", "id": "high", "need": 5, "reward": 8000, "text": "Baue 5 Bahnen, die hoch hinausgehen", "tip": "Schau im Baumenü unter „Hoch hinaus“."},
	{"k": "ridekinds", "need": 20, "reward": 12000, "text": "Hab 20 verschiedene Fahrgeschäfte", "tip": "So viele hat kaum ein Park auf der Welt!"},
	{"k": "stamps", "need": 56, "reward": 20000, "text": "Mach die Stempelkarte voll", "tip": "Besuche selbst jede Bahn und jede Bude. Zum Platzsparen darfst du auch mal umbauen."},
	{"k": "stat", "id": "mega", "need": 3, "reward": 15000, "text": "Fahre selbst mit 3 Mega-Fahrten", "tip": "Bau Bahnen auf Mega um und stell dich an. Gemütlich und schön hoch hinaus!"},
	{"k": "stat", "id": "home", "need": 6, "reward": 10000, "text": "Nimm 6 Andenken mit nach Hause", "tip": "Gewinne oder kaufe etwas, geh zum Tor und drücke „Nach Hause gehen“."},
	{"k": "stat", "id": "troubles", "need": 5, "reward": 10000, "text": "Meistere 5 Aufregungen im Park", "tip": "Stromausfall, Sturm oder freche Möwen: Entscheide schnell, was zu tun ist."},
]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Saves.setup()
	# jede neue Figur sieht anders aus, umziehen kann man sie jederzeit
	look = {"shirt": randi() % 8, "hair": randi() % 7, "style": randi() % 3, "skin": randi() % 5, "pants": randi() % 6, "eyes": randi() % 3, "pattern": randi() % 4, "short": randi() % 2, "shoes": randi() % 3}


func _process(dt: float) -> void:
	var t := dt * speed
	gtime += t
	RenderingServer.global_shader_parameter_set("gtime", gtime)


func free_mode() -> bool:
	return mode in ["free", "visit"]


## Jede Insel hat ihre eigenen Aufgaben.
func missions() -> Array:
	if mode == "tour":
		return []
	return HOME_MISSIONS if isle == "home" else Isles.MISSIONS[isle]


## So viele Aufgaben sind auf einer Insel geschafft, -1 heißt: noch nie dort gewesen.
func isle_done(id: String) -> int:
	return mission if id == isle else int(away[id].get("mission", 0)) if away.has(id) else -1


func is_unlocked(id: String) -> bool:
	if not helper.is_empty():
		return id in helper.ids
	var it := Catalog.item(id)
	if it.has("isle") and not free_mode():
		return isle_done(it.isle) >= int(it.isle_need)
	if it.has("tour"):
		return Tour.got(it.tour) > 0
	if it.has("tale"):
		return free_mode() or Tale.seen(it.tale)
	return free_mode() or Catalog.item(id).get("stars", 0) <= stars or (park != null and park.research != null and (park.research.has(id) or park.research.has("mark_" + str(Catalog.item(id).get("group", "")))))


func can_pay(amount: int) -> bool:
	if not helper.is_empty():
		return helper.free or int(helper.money) >= amount
	return free_mode() or money >= amount


## wofür: build, wages, upkeep, lab, other
func pay(amount: int, what := "build") -> void:
	if amount == 0 or not helper.is_empty():
		return                     # beim Mitbauen bezahlt der Parkchef
	if not free_mode():
		money -= amount
	if park and park.director:
		park.director.note("out", what, amount)
	money_changed.emit(money, -amount)


## woher: gate, ride, food, game, hotel, prize
func earn(amount: int, from := "prize") -> void:
	if amount <= 0:
		return
	earned += amount
	if park and park.director:
		park.director.note("in", from, amount)
	if park and park.director and park.director.debt > 0:
		var back := mini(park.director.debt, int(ceil(amount * 0.2)))
		park.director.debt -= back
		amount -= back
		if park.director.debt <= 0:
			say.emit("Hurra, du hast Tante Trudel alles zurückgezahlt!")
	money += amount
	money_changed.emit(money, amount)


func progress() -> int:
	if mission >= missions().size() or park == null:
		return 0
	var m: Dictionary = missions()[mission]
	match m.k:
		"rides": return park.count_cat("ride", true)
		"games": return park.count_cat("game", true)
		"deco": return park.count_cat("deco")
		"basics": return mini(1, park.count("drink")) + mini(1, park.count("ice")) + mini(1, park.count("toilet"))
		"staff": return mini(1, park.staff.count("cleaner")) + mini(1, park.staff.count("mechanic"))
		"build": return park.count_open(m.id)
		"stat": return int(stats.get(m.id, 0))
		"stamps": return stamps.size()
		"guests": return guests
		"mood": return int(happiness) if guests >= int(m["with"]) else mini(int(happiness), 84)
		"loops": return park.count_loops()
		"shopkinds": return park.count_kinds("shop")
		"ridekinds": return park.count_kinds("ride")
		"group": return park.count_group(m.id)
		"barrier": return park.outside.sites.values().filter(func(o: Outside.Site) -> bool: return o.gate).size()
		"tracks": return (["coaster", "mono", "river"] + CoasterTypes.T.keys()).filter(func(k: String) -> bool: return park.count_open(k) > 0).size()
		"hotels": return park.count_hotels()
		"travel": return park.count_travel()
		"land": return Park.land
		"world": return park.themes.best()
		"drinks": return park.buildings.filter(func(b: Building) -> bool: return b.def.get("need", "") == "thirst").size()
		"food": return park.buildings.filter(func(b: Building) -> bool: return b.def.get("need", "") == "hunger").size()
		"clean": return park.swept
		"levels": return park.buildings.filter(func(b: Building) -> bool: return b.level >= 3).size()
	return 0


func count_stat(id: String, n := 1) -> void:
	stats[id] = int(stats.get(id, 0)) + n
	did.emit(id, n)


# --- Rucksack ------------------------------------------------------------------------

const BAG_MAX := 16

func bag_count() -> int:
	var n := 0
	for k: String in bag:
		n += int(bag[k])
	return n


func bag_add(id: String) -> bool:
	if bag_count() >= BAG_MAX:
		toast.emit("Dein Rucksack ist voll! Bring etwas nach Hause.", "backpack")
		return false
	bag[id] = int(bag.get(id, 0)) + 1
	return true


func bag_take(id: String) -> bool:
	if int(bag.get(id, 0)) < 1:
		return false
	bag[id] -= 1
	if bag[id] <= 0:
		bag.erase(id)
	return true


## Andenken wandern ins Zimmer, Essen wird unterwegs verputzt.
func take_home() -> int:
	var n := 0
	for k: String in bag:
		if Catalog.THINGS[k].kind in ["toy", "hat", "balloon"]:
			home[k] = int(home.get(k, 0)) + int(bag[k])
			n += int(bag[k])
	bag = {}
	count_stat("home", n)
	return n


## Stempel für die Stempelkarte, wenn der Spieler etwas selbst besucht hat.
func stamp(id: String) -> void:
	if stamps.has(id):
		return
	stamps[id] = true
	did.emit("stamp", 1)
	toast.emit(Loc.f("Neuer Stempel: %s", Catalog.item(id).name), "stamp")
	Sfx.ui("star")


func check_mission() -> void:
	if free_mode() or mission >= missions().size():
		return
	var m: Dictionary = missions()[mission]
	if progress() >= m.need:
		mission += 1
		stars += 1
		earn(m.reward)
		mission_done.emit(m.text, m.reward)
		var news := Catalog.ITEMS.keys().filter(func(k: String) -> bool: return Catalog.ITEMS[k].get("stars", 0) == stars and stars > 0 and not Catalog.ITEMS[k].has("isle") and not Catalog.ITEMS[k].has("tale") or Catalog.ITEMS[k].get("isle", "") == isle and Catalog.ITEMS[k].isle_need == mission).filter(func(k: String) -> bool: return Isles.forbids(k) == "")
		if not news.is_empty():
			unlocked.emit(news)
		mission_changed.emit()
		if mission < missions().size():
			say.emit(missions()[mission].tip)
		else:
			say.emit("Du hast alle Aufgaben geschafft! Schau auf die Weltkarte: Dort warten neue Inseln!" if isle != Isles.LIST.back() else "Vom Wüstensand bis in die Urzeit: Du bist der beste Parkchef aller Zeiten!")


# --- Vorlesen ----------------------------------------------------------------

## Theo sagt etwas: mit seiner eigenen Stimme, sonst liest der Browser vor.
func theo(text: String, now := false) -> void:
	if voice and now:
		DisplayServer.tts_stop()
	if not Sfx.say(text, now):
		speak(text)


func speak(text: String, pitch := 1.15) -> void:
	if not voice:
		return
	if _voice_id == "":
		var v := DisplayServer.tts_get_voices_for_language(Loc.lang)
		if v.is_empty():
			return
		_voice_id = v[0]
	DisplayServer.tts_speak(Loc.t(text), _voice_id, 80, clampf(pitch, 0.5, 2.0), 1.0)


# --- Speichern ---------------------------------------------------------------

func to_dict() -> Dictionary:
	return {
		"v": 7, "name": park_name, "when": int(Time.get_unix_time_from_system()), "mode": mode, "money": money, "stars": stars, "mission": mission, "difficulty": difficulty,
		"earned": earned, "stats": stats, "stamps": stamps, "pocket": pocket, "look": look, "bag": bag, "home": home,
		"isle": isle, "away": away, "friends": friends, "friend_day": friend_day, "post": post, "album": album, "pet": pet, "floats": floats, "loan": loan, "tale": tale, "hero": hero, "fair": fair,
		"director": park.director.to_dict(), "park": park.to_dict(), "rank": park.rank.to_dict(),
	}


## Auf eine andere Insel umziehen. Die alte wartet und schickt jeden Tag Post mit Münzen.
func travel(to: String) -> bool:
	var fresh := not away.has(to)
	var price := int(Isles.T[to].cost) if fresh else 0
	if to == isle or not can_pay(price):
		return false
	pay(price, "other")
	var d := to_dict()
	d.away = away.duplicate()
	d.away[isle] = {"park": d.park, "director": d.director, "money": money, "mission": mission, "income": Isles.worth(park.director.history), "guests": guests}
	var a: Dictionary = d.away.get(to, {"park": {"b": [], "fresh": true}, "director": {}, "money": 25000, "mission": 0})
	d.away.erase(to)
	d.isle = to
	for k: String in ["park", "director", "money", "mission"]:
		d[k] = a[k]
	return Saves.write(d)


func save_game() -> bool:
	if mode == "visit":
		return _bring_home()
	if mode == "tour":
		return park != null and park.tour != null and park.tour.save()
	return park != null and Saves.write(to_dict())


## Als Besucher bei Freunden: Figuren, Lose und Rucksack gehören mir und kommen in meinen eigenen Spielstand.
func _bring_home() -> bool:
	var d := Saves.read()
	if d.is_empty():
		return false
	d.fair = fair
	d.bag = bag
	d.home = home
	return Saves.write(d)


## Das Gegenstück beim Ankommen.
func pack_bags(d: Dictionary) -> void:
	fair = Pals.clean(d.get("fair", {}))
	for k: String in d.get("bag", {}):
		if Catalog.THINGS.has(k):
			bag[k] = int(d.bag[k])
	for k: String in d.get("home", {}):
		if Catalog.THINGS.has(k):
			home[k] = int(d.home[k])


func reset(new_mode: String) -> void:
	helper = {}
	mode = new_mode
	money = 8000
	stars = 0
	mission = 0
	speed = 1.0
	day = 0.18
	happiness = 80.0
	guests = 0
	earned = 0
	stats = {}
	stamps = {}
	bag = {}
	home = {}
	pocket = 60
	park_name = "Mein Park"
	isle = "home"
	away = {}
	friends = []
	friend_day = 0
	post = []
	album = {}
	pet = {}
	loan = {}
	tale = {}
	hero = {}
	fair = {}
	floats = []


## Aussehen der eigenen Figur aus einem Spielstand übernehmen.
func wear(l: Variant) -> void:
	if l is Dictionary:
		for k: String in look:
			if l.has(k) and (l[k] is float or l[k] is int):
				look[k] = int(l[k])


func apply(d: Dictionary) -> void:
	reset(str(d.get("mode", "story")))
	money = int(d.get("money", 8000))
	stars = int(d.get("stars", 0))
	mission = int(d.get("mission", 0))
	if int(d.get("v", 2)) < 3:
		# vier neue Aufgaben sind dazwischengerückt
		for at: int in [8, 18, 23, 36]:
			if mission >= at:
				mission += 1
	if int(d.get("v", 2)) < 4 and mission >= 9:
		mission += 1     # „Kassiere selbst“ ist neu
	if int(d.get("v", 2)) < 5:
		# sechs neue Aufgaben: Erfinden, Parade, verlorenes Kind, Themenwelt, Bühne, Suchspiel
		for at: int in [16, 19, 23, 26, 33, 37]:
			if mission >= at:
				mission += 1
	if int(d.get("v", 2)) < 7:
		# vier neue Aufgaben: Pausenhaus, Kurs, Parkplatz, Baukasten
		for at: int in [16, 17, 24, 28]:
			if mission >= at:
				mission += 1
	park_name = Saves.clean(str(d.get("name", "")))
	if park_name == "":
		park_name = "Mein Park"
	isle = str(d.get("isle", "home"))
	away = d.get("away", {})
	friends = d.get("friends", [])
	friend_day = int(d.get("friend_day", 0))
	post = d.get("post", [])
	album = d.get("album", {})
	pet = d.get("pet", {})
	if not Pet.KINDS.has(pet.get("kind", "")) and not pet.has("egg"):
		pet = {}
	loan = d.get("loan", {})
	if not (loan.has("left") and loan.has("rate")):
		loan = {}
	hero = Hero.clean(d.get("hero", {}))
	fair = Pals.clean(d.get("fair", {}))
	tale = Tale.clean(d.get("tale", {}))
	floats = d.get("floats", []).map(func(k: String) -> String: return "theo" if k == "bommel" else k).filter(func(k: String) -> bool: return Parade.WAGONS.has(k))
	earned = int(d.get("earned", 0))
	difficulty = str(d.get("difficulty", "normal"))
	stats = d.get("stats", {})
	stamps = d.get("stamps", {})
	pocket = int(d.get("pocket", 60))
	for k: String in d.get("bag", {}):
		if Catalog.THINGS.has(k):
			bag[k] = int(d.bag[k])
	for k: String in d.get("home", {}):
		if Catalog.THINGS.has(k):
			home[k] = int(d.home[k])
	var l: Dictionary = d.get("look", {})
	for k: String in l:
		look[k] = int(l[k])
