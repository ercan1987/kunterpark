class_name Tour
extends Node
## Theos Weltreise: kleine Parks auf der ganzen Welt brauchen Hilfe. Jeder hat eine Aufgabe in einem Satz und drei Sterne.
## Jeder Park spielt sich anders: mal zugemüllt, mal winzig, mal nur mit Süßem. Der erste Stern bringt ein Andenken für den eigenen Park.
## Dazu der „Park des Tages“: jeden Tag eine andere Aufgabe, für alle Kinder dieselbe.
## Der eigene Park bleibt dabei unberührt, das Reisebuch liegt für alle drei Spielstände gemeinsam auf dem Gerät.

const BOOK := "user://reise.cfg"
const SAVE := "user://reise.save"
## So viele Sterne braucht man, damit ein Land aufgeht.
const NEED := {"home": 0, "desert": 4, "snow": 10, "jungle": 17, "cloud": 25, "deep": 34, "dino": 44, "spuk": 55, "xmas": 66}

## kind: was zählt, siehe count(). of: worauf es sich bezieht. steps: für ein, zwei, drei Sterne.
## size: gewürfelter Park dieser Größe, -1 = nur Tor und Wege. zone: nur dieses Stück Land ist erlaubt.
## only/ban: welche Buden, Bahnen oder Helfer es gibt. stars: so weit ist das Baumenü offen.
const STOPS := [
	{"id": "h1", "land": "home", "name": "Der Müllpark", "icon": "broom", "say": "Ach du Schreck, hier hat wochenlang niemand geputzt! Hilfst du mir?",
		"text": "Mach den Park zu %s % sauber!", "kind": "clean", "steps": [60, 78, 92], "size": 0, "seed": 411, "money": 6000, "people": 30, "crowd": 0.35, "mess": 110, "ban": ["cleaner2"], "less": ["bin"], "stars": 12, "gift": "trip_broom"},
	{"id": "h2", "land": "home", "name": "Das kleinste Fleckchen", "icon": "fence", "say": "Nur so ein kleines Stück Wiese! Bekommst du hier trotzdem einen vollen Park hin?",
		"text": "Hab %s Besucher auf einmal im Park!", "kind": "guests", "steps": [60, 120, 190], "size": -1, "zone": [10, 20, 20, 20], "money": 26000, "stars": 14, "gift": "trip_globe"},
	{"id": "h3", "land": "home", "name": "Zuckerstadt", "icon": "donut", "say": "Hier isst man nur Süßes! Andere Buden sind verboten.",
		"text": "Verkaufe %s süße Sachen!", "kind": "sold", "of": ["ice", "donut", "floss", "popcorn"], "steps": [50, 110, 200], "size": 0, "seed": 77, "money": 9000, "people": 40, "gone": ["food", "drink", "fun"], "only": {"shop": ["ice", "donut", "floss", "popcorn", "drink", "toilet", "firstaid", "info"]}, "stars": 20, "gift": "trip_lolly"},
	{"id": "h4", "land": "home", "name": "Die Rüpelbande", "icon": "detective", "say": "Eine ganze Bande Frechdachse treibt hier ihr Unwesen. Schnapp sie dir!",
		"text": "Erwische %s Frechdachse!", "kind": "stat", "of": "rascals", "steps": [6, 16, 30], "size": 1, "seed": 902, "money": 9000, "people": 90, "gang": 7, "stars": 22, "gift": "trip_hat"},
	{"id": "d1", "land": "desert", "name": "Die große Hitze", "icon": "heat", "say": "Puh! Hier ist es immer heiß, und nirgends gibt es etwas zu trinken.",
		"text": "Hab %s % gute Laune mit mindestens 150 Besuchern!", "kind": "mood", "of": 150, "steps": [60, 70, 80], "size": 0, "seed": 31, "money": 9000, "people": 60, "sky": "heat", "gone": ["drink"], "less": ["ice"], "stars": 20, "gift": "trip_shade"},
	{"id": "d2", "land": "desert", "name": "Der schmale Streifen", "icon": "path", "say": "Links Sand, rechts Sand, und dazwischen nur ein schmaler Streifen für uns!",
		"text": "Bring %s verschiedene Fahrgeschäfte unter!", "kind": "kinds", "of": "ride", "steps": [6, 11, 16], "size": -1, "zone": [14, 2, 12, 38], "money": 45000, "stars": 40, "gift": "trip_camel"},
	{"id": "d3", "land": "desert", "name": "Nach dem Sandsturm", "icon": "repair", "say": "Der Sturm hat alles kaputt gemacht! Keine einzige Bahn fährt mehr.",
		"text": "Bring %s Bahnen wieder zum Fahren!", "kind": "works", "steps": [5, 11, 17], "few": true, "size": 1, "seed": 64, "money": 7000, "people": 60, "broken": true, "mess": 60, "stars": 22, "gift": "trip_clock"},
	{"id": "d4", "land": "desert", "name": "Der Achterbahn-Pokal", "icon": "trophy", "say": "Wer baut die spannendste Achterbahn der Wüste? Geld ist genug da!",
		"text": "Baue eine Achterbahn mit %s Punkten Spaß!", "kind": "track", "steps": [45, 60, 74], "size": -1, "money": 70000, "stars": 40, "gift": "trip_cup"},
	{"id": "s1", "land": "snow", "name": "Kalte Finger", "icon": "thermo", "say": "Brrr! Alle frieren und wollen nur eins: etwas Heißes in der Hand.",
		"text": "Verkaufe %s heiße Getränke!", "kind": "sold", "of": ["cocoa"], "steps": [60, 150, 300], "size": 0, "seed": 18, "money": 8000, "people": 55, "sky": "snow", "gone": ["drink"], "stars": 22, "gift": "trip_mug"},
	{"id": "s2", "land": "snow", "name": "Schlafmützenhausen", "icon": "bed", "say": "Gähn! Hier wollen alle übernachten, aber es gibt kein einziges Bett.",
		"text": "Lass %s Gäste bei dir übernachten!", "kind": "sleep", "steps": [12, 30, 60], "size": 0, "seed": 205, "money": 22000, "people": 60, "stars": 40, "gift": "trip_bear"},
	{"id": "s3", "land": "snow", "name": "Alle Helfer krank", "icon": "sick", "say": "Putzi und Schraubi liegen im Bett. Heute musst du selbst mit anpacken!",
		"text": "Räum als Besucher selbst %s Sachen weg!", "kind": "stat", "of": "trash", "steps": [12, 30, 55], "size": 0, "seed": 340, "money": 5000, "people": 50, "mess": 90, "only": {"staff": []}, "stars": 16, "gift": "trip_shovel"},
	{"id": "s4", "land": "snow", "name": "Das Lichterfest", "icon": "moon", "say": "Hier wird es nie hell. Machst du den Park zu einem Lichtermeer?",
		"text": "Stell %s Lichter auf!", "kind": "count", "of": ["lamp", "lantern", "torch", "glowflower", "campfire"], "steps": [30, 60, 100], "size": 0, "seed": 512, "money": 14000, "people": 50, "night": true, "gone": ["light"], "stars": 40, "gift": "trip_tree"},
	{"id": "j1", "land": "jungle", "name": "Der Markt im Urwald", "icon": "shop", "say": "Mitten im Dickicht soll ein bunter Markt entstehen. Alle wollen Abwechslung!",
		"text": "Hab %s verschiedene Buden!", "kind": "kinds", "of": "shop", "steps": [7, 12, 17], "size": -1, "money": 17000, "stars": 40, "gift": "trip_basket"},
	{"id": "j2", "land": "jungle", "name": "Der Sparfuchs", "icon": "pig", "say": "Die Kasse ist fast leer. Mach aus wenig ganz viel!",
		"text": "Spare %s Münzen!", "kind": "money", "steps": [15000, 35000, 70000], "size": 0, "seed": 88, "money": 1500, "people": 40, "stars": 26, "gift": "trip_pig"},
	{"id": "j3", "land": "jungle", "name": "Wasserratten", "icon": "duck", "say": "Hier wollen alle nur nass werden! Trockene Bahnen fährt niemand.",
		"text": "Lass %s Gäste mit Wasserbahnen fahren!", "kind": "served", "of": {"group": "water"}, "steps": [60, 160, 320], "size": -1, "money": 36000, "only": {"ride": ["group:water"]}, "stars": 60, "gift": "trip_duck"},
	{"id": "j4", "land": "jungle", "name": "Die Fotosafari", "icon": "camera", "say": "Geh selbst auf Entdeckungsreise und mach schöne Fotos vom Urwaldpark!",
		"text": "Mach als Besucher %s Fotos!", "kind": "stat", "of": "photos", "steps": [3, 7, 12], "size": 1, "seed": 733, "money": 6000, "people": 80, "stars": 20, "gift": "trip_camera"},
	{"id": "w1", "land": "cloud", "name": "Hoch, höher, Wolke", "icon": "up", "say": "In diesem Park darf nur stehen, was hoch hinausgeht!",
		"text": "Lass %s Gäste hoch hinausfahren!", "kind": "served", "of": {"group": "high"}, "steps": [60, 140, 260], "size": -1, "money": 40000, "only": {"ride": ["group:high"]}, "stars": 60, "gift": "trip_kite"},
	{"id": "w2", "land": "cloud", "name": "Alles gratis!", "icon": "gift", "say": "Der Bürgermeister sagt: Hier kosten Bahnen nichts. Verdiene trotzdem etwas!",
		"text": "Verdiene %s Münzen, obwohl alle Bahnen gratis sind!", "kind": "earn", "steps": [7000, 18000, 35000], "size": 0, "seed": 27, "money": 6000, "people": 50, "gratis": true, "stars": 34, "gift": "trip_balloons"},
	{"id": "w3", "land": "cloud", "name": "Der Traumgarten", "icon": "deco", "say": "Kahl wie ein Teller! Mach daraus den schönsten Garten über den Wolken.",
		"text": "Pflanze %s-mal Deko!", "kind": "deco", "steps": [40, 90, 150], "size": 0, "seed": 640, "money": 13000, "people": 45, "gone": ["deco"], "stars": 60, "gift": "trip_rainbow"},
	{"id": "w4", "land": "cloud", "name": "Parade über den Wolken", "icon": "parade", "say": "Hier hat noch nie jemand eine Parade gesehen. Das ändern wir!",
		"text": "Lass %s Paraden durch den Park ziehen!", "one": "Lass eine Parade durch den Park ziehen!", "kind": "stat", "of": "parades", "steps": [1, 2, 4], "size": 1, "seed": 96, "money": 9000, "people": 80, "stars": 30, "gift": "trip_drum"},
	{"id": "u1", "land": "deep", "name": "Alles super!", "icon": "up", "say": "Die alten Bahnen sind langweilig geworden. Bau sie zu Super-Bahnen um!",
		"text": "Verbessere %s-mal eine Bahn oder Bude!", "kind": "upped", "steps": [3, 6, 10], "size": 0, "seed": 150, "money": 45000, "people": 50, "plain": true, "stars": 40, "gift": "trip_shell"},
	{"id": "u2", "land": "deep", "name": "Der große Ansturm", "icon": "people", "say": "Hilfe, viel zu viele Leute auf einmal! Halte sie bei Laune.",
		"text": "Hab %s % gute Laune mit mindestens 220 Besuchern!", "kind": "mood", "of": 220, "steps": [66, 78, 88], "size": 0, "seed": 281, "money": 16000, "people": 150, "crowd": 1.7, "stars": 40, "gift": "trip_whale"},
	{"id": "u3", "land": "deep", "name": "Andenken für Omas", "icon": "plush", "say": "Heute kommen lauter Reisegruppen, und alle wollen ein Andenken.",
		"text": "Verkaufe %s Andenken!", "kind": "sold", "of": ["balloon", "hat", "plush", "shirt", "paint"], "steps": [12, 30, 55], "size": 0, "seed": 367, "money": 9000, "people": 60, "gone": ["fun"], "stars": 40, "gift": "trip_bottle"},
	{"id": "u4", "land": "deep", "name": "Professor Uhus Labor", "icon": "lab", "say": "Der Professor hat hundert Ideen und niemanden, der ihm hilft.",
		"text": "Lass den Professor %s Sachen erfinden!", "one": "Lass den Professor etwas erfinden!", "kind": "stat", "of": "inventions", "steps": [1, 2, 4], "size": 0, "seed": 472, "money": 45000, "people": 60, "stars": 40, "gift": "trip_sub"},
	{"id": "r1", "land": "dino", "name": "Ascheregen", "icon": "broom", "say": "Der Vulkan spuckt immerzu Asche. Bleibt es hier trotzdem sauber?",
		"text": "Halte den Park %s Tage lang sauber!", "one": "Halte den Park einen Tag lang sauber!", "kind": "days", "of": 72, "steps": [1, 2, 3], "size": 1, "seed": 555, "money": 12000, "people": 80, "ash": true, "stars": 30, "gift": "trip_volcano"},
	{"id": "r2", "land": "dino", "name": "Mutprobe", "icon": "ride", "say": "Traust du dich? Fahr selbst mit, so viel du kannst!",
		"text": "Fahre selbst mit %s verschiedenen Bahnen!", "kind": "stamps", "steps": [4, 8, 13], "size": 1, "seed": 318, "money": 6000, "people": 80, "stars": 30, "gift": "trip_egg"},
	{"id": "r3", "land": "dino", "name": "Die längste Bahn", "icon": "tracks", "say": "Urzeitriesen brauchen Riesenbahnen. Bau die längste, die es je gab!",
		"text": "Baue eine Strecke, die %s Meter lang ist!", "kind": "length", "steps": [150, 240, 350], "size": -1, "money": 160000, "stars": 40, "gift": "trip_bones"},
	{"id": "r4", "land": "dino", "name": "Der Weltpark", "icon": "crown", "say": "So viele wollten noch nie auf einmal herein. Zeig allen, was du auf der Reise gelernt hast!",
		"text": "Hab %s Besucher auf einmal im Park!", "kind": "guests", "steps": [180, 280, 400], "size": 1, "seed": 999, "money": 40000, "people": 70, "gang": 3, "stars": 60, "gift": "trip_theo"},
	{"id": "g1", "land": "spuk", "name": "Der Zaubertrankstand", "icon": "drink", "say": "Heute haben alle Durst auf etwas, das blubbert und leuchtet!",
		"text": "Schenke %s Zaubertränke aus!", "kind": "sold", "of": ["drink", "slush", "cocoa"], "steps": [40, 90, 160], "size": 0, "seed": 1310, "money": 9000, "people": 80, "gone": ["drink"], "stars": 40, "gift": "trip_kettle"},
	{"id": "g2", "land": "spuk", "name": "Einmal im Kreis herum", "icon": "carousel", "say": "Die Hexen haben gewettet: Wem wird zuletzt schwindlig? Bau alles, was sich dreht!",
		"text": "Lass %s Gäste im Kreis wirbeln!", "kind": "served", "of": {"group": "spin"}, "steps": [60, 140, 260], "size": 0, "seed": 1311, "money": 26000, "people": 80, "stars": 40, "gift": "trip_hatcat"},
	{"id": "g3", "land": "spuk", "name": "Der Hexenjahrmarkt", "icon": "target", "say": "An den Spielbuden warten kleine Hexen. Sie sagen, gegen sie gewinnt keiner!",
		"text": "Gewinne als Besucher %s-mal an den Spielbuden!", "one": "Gewinne als Besucher an einer Spielbude!", "kind": "stat", "of": "wins", "steps": [1, 3, 6], "size": 0, "seed": 1312, "money": 16000, "people": 60, "stars": 40, "gift": "trip_owl"},
	{"id": "g4", "land": "spuk", "name": "Die Halloweennacht", "icon": "moon", "say": "Heute kommen alle Gespenster, Hexen und Kürbisse der Welt. Alle auf einmal!",
		"text": "Hab %s Besucher auf einmal im Park!", "kind": "guests", "steps": [220, 340, 480], "size": 1, "seed": 1313, "money": 45000, "people": 90, "gang": 2, "stars": 68, "gift": "trip_moon"},
	{"id": "x1", "land": "xmas", "name": "Die Wichtelkantine", "icon": "burger", "say": "Alle Wichtel haben gleichzeitig Mittagspause, und in der Küche steht kein einziger Topf!",
		"text": "Verkaufe %s warme Mahlzeiten!", "kind": "sold", "of": ["burger", "pizza", "fries", "pretzel"], "steps": [50, 120, 220], "size": 0, "seed": 1410, "money": 14000, "people": 80, "gone": ["food"], "stars": 40, "gift": "trip_ginger"},
	{"id": "x2", "land": "xmas", "name": "Der Wald der Christbäume", "icon": "tree", "say": "Der Weihnachtsmann wünscht sich einen Wald voller Christbäume. Und Zuckerstangen dazwischen!",
		"text": "Stell %s Bäume und Zuckerstangen auf!", "kind": "count", "of": ["tree", "pine", "palm", "cane"], "steps": [40, 90, 150], "size": 0, "seed": 1411, "money": 16000, "people": 60, "stars": 60, "gift": "trip_sledge"},
	{"id": "x3", "land": "xmas", "name": "Die Spielzeugeisenbahn", "icon": "tracks", "say": "Unterm Christbaum fährt immer ein Zug im Kreis. Hier sollen alle selbst darin sitzen!",
		"text": "Lass %s Gäste auf Schienen fahren!", "kind": "served", "of": {"group": "track"}, "steps": [80, 200, 380], "size": -1, "money": 70000, "only": {"ride": ["group:track"]}, "stars": 60, "gift": "trip_cracker"},
	{"id": "x4", "land": "xmas", "name": "Der Weihnachtsabend", "icon": "gift", "say": "Heute feiern alle zusammen, wirklich alle! Schaffst du es, dass jeder strahlt?",
		"text": "Hab %s % gute Laune mit mindestens 300 Besuchern!", "kind": "mood", "of": 300, "steps": [70, 80, 90], "size": 1, "seed": 1413, "money": 50000, "people": 180, "crowd": 1.3, "stars": 76, "gift": "trip_santa"},
]
## Das kommt beim Park des Tages obendrauf.
const TWIST := [
	{"text": "Es regnet den ganzen Tag.", "sky": "rain", "not": ["deep", "snow"]}, {"text": "Heute ist es brütend heiß.", "sky": "heat", "not": ["snow", "deep"]}, {"text": "Alle Bahnen sind gratis.", "gratis": true},
	{"text": "Es sind doppelt so viele Leute da.", "crowd": 1.8, "people": 130}, {"text": "Eine Bande Frechdachse ist unterwegs.", "gang": 5}, {"text": "Es bleibt den ganzen Tag Abend.", "night": true}, {"text": "Überall liegt Müll.", "mess": 120},
	{"text": "Die Kasse ist prall gefüllt.", "more": 2.5}, {"text": "Du hast nur halb so viel Geld.", "more": 0.5},
]

static var now := {}               ## Station, die gerade läuft
static var _book: ConfigFile
var park: Park
var stars := 0                     ## in diesem Besuch geschafft
var _t := 0.0
var _clean_days := 0
var _day := 1

signal star(n: int)


# --- Reisebuch -------------------------------------------------------------------------------------

static func book() -> ConfigFile:
	if _book == null:
		_book = ConfigFile.new()
		_book.load(BOOK)
	return _book


static func got(id: String) -> int:
	return int(book().get_value("sterne", id, 0))


static func total() -> int:
	var n := 0
	for s: Dictionary in STOPS:
		n += got(s.id)
	return n


static func open_land(land: String) -> bool:
	return total() >= int(NEED[land])


static func stop(id: String) -> Dictionary:
	if id.begins_with("tag"):
		return daily()
	for s: Dictionary in STOPS:
		if s.id == id:
			return s
	return {}


## Welche Station schenkt dieses Andenken?
static func giver(gift: String) -> Dictionary:
	for s: Dictionary in STOPS:
		if s.gift == gift:
			return s
	return {}


static func today() -> String:
	return Time.get_date_string_from_system()


static func _days_since() -> int:
	return int(Time.get_unix_time_from_datetime_string(today()) / 86400.0)


## Der Park des Tages: gleiche Zahl, gleicher Park, überall auf der Welt.
static func daily() -> Dictionary:
	var n := _days_since()
	var s: Dictionary = (STOPS[(n * 11) % STOPS.size()] as Dictionary).duplicate(true)
	var w: Dictionary = TWIST[(n * 5 + n / 9) % TWIST.size()]
	var k := n
	while s.land in w.get("not", []) or w.has("people") and s.kind == "guests" or w.has("night") and s.has("night") or w.has("gratis") and s.has("gratis") or w.has("mess") and s.kind in ["clean", "days"]:
		k += 1
		w = TWIST[k % TWIST.size()]
	s.merge(w, true)
	s["text"] = STOPS[(n * 11) % STOPS.size()].text
	s["twist"] = w.text
	s["money"] = int(float(s.money) * float(w.get("more", 1.0)))
	if s.has("seed"):
		s["seed"] = 1000 + n % 5000
	s["id"] = "tag:" + today()
	s["name"] = "Park des Tages"
	s.erase("gift")
	return s


## Stempel im Tagesbuch: wie viele Tage schon geschafft wurden. Ausgelassene Tage kosten nichts.
static func day_stamps() -> int:
	return book().get_section_keys("tage").size() if book().has_section("tage") else 0


static func daily_stars() -> int:
	return int(book().get_value("tage", today(), 0))


## Was auf der Reise verdient wurde und im eigenen Park noch nicht angekommen ist.
static func pending() -> Dictionary:
	return {"coins": int(book().get_value("post", "muenzen", 0)), "cards": int(book().get_value("post", "karten", 0))}


static func collect() -> Dictionary:
	var p := pending()
	if p.coins + p.cards > 0:
		book().set_value("post", "muenzen", 0)
		book().set_value("post", "karten", 0)
		book().save(BOOK)
	return p


static func _note(s: Dictionary, n: int) -> void:
	var b := book()
	var day: bool = str(s.id).begins_with("tag")
	var was := daily_stars() if day else got(s.id)
	if n <= was:
		return
	if day:
		b.set_value("tage", str(s.id).trim_prefix("tag:"), n)
	else:
		b.set_value("sterne", s.id, n)
	b.set_value("post", "muenzen", int(b.get_value("post", "muenzen", 0)) + 400 * (n - was))
	if was == 0:
		b.set_value("post", "karten", int(b.get_value("post", "karten", 0)) + 1)
	b.save(BOOK)


# --- Speichern ----------------------------------------------------------------------------------------

## Angefangener Reisepark, {} wenn keiner da ist.
static func saved() -> Dictionary:
	var d := Saves._parse(SAVE)
	return d if not d.is_empty() and not stop(str(d.get("stop", ""))).is_empty() and (not str(d.stop).begins_with("tag") or str(d.stop) == "tag:" + today()) else {}


func save() -> bool:
	var d := Game.to_dict()
	d["stop"] = now.id
	d["tour"] = {"stars": stars, "days": _clean_days, "day": _day}
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(d))
	f.close()
	return true


static func drop() -> void:
	if FileAccess.file_exists(SAVE):
		DirAccess.remove_absolute(SAVE)


func restore(d: Dictionary) -> void:
	var t: Dictionary = d.get("tour", {})
	stars = int(t.get("stars", 0))
	_clean_days = int(t.get("days", 0))
	_day = int(t.get("day", 1))


# --- Regeln ---------------------------------------------------------------------------------------------

## Was in diesem Park nicht erlaubt ist, in einem Satz. Leer = erlaubt.
static func forbids(id: String) -> String:
	if now.is_empty():
		return ""
	var d := Catalog.item(id)
	for cat: String in now.get("only", {}):
		if d.cat != cat:
			continue
		var ok := false
		for k: String in now.only[cat]:
			ok = ok or k == id or k.begins_with("group:") and str(d.get("group", "")) == k.substr(6)
		if not ok:
			return "In diesem Park gibt es keine Helfer. Pack selbst an!" if cat == "staff" else Loc.f("%s passt nicht zur Aufgabe in diesem Park.", d.name)
	return ""


## Gehört ein Bauwerk zu dieser Gruppe? Gemeint ist die Gruppe, die Art oder „light“ für alles, was leuchtet.
static func _is(b: Building, what: String) -> bool:
	if what == "light":
		return b.id in ["lamp", "lantern", "torch", "glowflower", "campfire"]
	return b.id == what or b.def.cat == what or str(b.def.get("group", "")) == what


func _init(p: Park) -> void:
	park = p


## Den Park so herrichten, wie ihn die Aufgabe braucht.
func build() -> void:
	var s := now
	if int(s.size) >= 0:
		ParkMaker.new(park).make({"isle": Game.isle, "size": s.size, "seed": s.seed})
	else:
		park.start_layout()
		if Game.isle == "jungle":
			Isles.plant(park)
		for t: String in ["cleaner", "mechanic"]:
			if not s.get("only", {}).has("staff"):
				park.staff.hire(t, true)
	for b: Building in park.buildings.duplicate():
		for k: String in s.get("gone", []):
			if _is(b, k) and not b is Landmark:
				park.remove(b, false)
				break
	for k: String in s.get("less", []):
		var n := 0
		for b: Building in park.buildings.duplicate():
			if b.id == k:
				n += 1
				if n % 4 != 0:
					park.remove(b, false)
	if s.get("only", {}).has("staff") or s.id == "h1":
		while not park.staff.list.is_empty():
			park.staff.dismiss(park.staff.list[0])
	if s.get("few", false):                # nur ein Schraubi und eine Putzi sind noch da
		var kept := {}
		for h: Staff.Helper in park.staff.list.duplicate():
			if kept.has(h.type) or not h.type in ["cleaner", "mechanic"]:
				park.staff.dismiss(h)
			kept[h.type] = true
	if s.get("plain", false):
		for b in park.buildings:
			if b.level > 1:
				b.set_level(1)
	park.desk.level = 1
	park.desk._apply()
	if s.has("people"):
		park.crowd.prefill(int(s.people))
	if s.get("broken", false):
		for b in park.buildings:
			if b is Ride:
				(b as Ride).wear = 1.0
				(b as Ride).break_down()
	if s.has("mess"):
		var ways: Array[Vector2i] = []
		for i in Park.N * Park.N:
			if park.path[i]:
				ways.push_back(Park.at_ix(i))
		for i in int(s.mess):
			var c: Vector2i = ways.pick_random()
			park.add_litter(c, Park.pos_of(c) + Vector3(randf_range(-0.7, 0.7), 0.012, randf_range(-0.7, 0.7)), ["cup", "paper", "peel", "cup", "paper"][i % 5])


# --- Zählen ------------------------------------------------------------------------------------------------

func count() -> float:
	var s := now
	match s.kind:
		"clean": return floorf(park.cleanness())
		"guests": return Game.guests
		"money": return Game.money
		"earn": return Game.earned
		"mood": return floorf(_mood) if Game.guests >= int(s.of) else 0.0
		"stat": return float(Game.stats.get(s.of, 0))
		"stamps": return Game.stamps.keys().filter(func(k: String) -> bool: return Catalog.item(k).cat == "ride").size()
		"kinds": return park.count_kinds(s.of)
		"deco": return park.count_cat("deco")
		"days": return _clean_days
	var n := 0.0
	for b in park.buildings:
		match s.kind:
			"sold": n += b.visits if b.id in s.of else 0
			"served": n += b.visits if b is Ride and str(b.def.get("group", "")) == s.of.group else 0
			"sleep": n += b.visits if b is Hotel else 0
			"count": n += 1.0 if b.id in s.of else 0.0
			"works": n += 1.0 if b is Ride and (b as Ride).state != Ride.BROKEN and b.is_open() else 0.0
			"upped": n += b.level - 1 if b.def.cat in ["ride", "shop", "hotel", "game"] else 0
			"track": n = maxf(n, floorf((b as Coaster).track.fun)) if b is Coaster and (b as Coaster).finished_track else n
			"length": n = maxf(n, floorf((b as Coaster).track.length)) if b is Coaster and (b as Coaster).finished_track else n
	return n


func goal() -> int:
	return int(now.steps[mini(stars, 2)])


func share() -> float:
	return clampf(count() / maxf(1.0, goal()), 0.0, 1.0) if stars < 3 else 1.0


static func text_of(s: Dictionary, n := 0) -> String:
	if int(s.steps[clampi(n, 0, 2)]) == 1:
		return s.one
	return Loc.t(str(s.text)).replace("%s", UiKit.num(int(s.steps[clampi(n, 0, 2)]))).replace(" % ", Loc.t(" Prozent "))


func text() -> String:
	return text_of(now, stars)


func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0 or park.director == null or not park.director.running:
		return
	_t = 0.5
	var s := now
	var d := park.director
	_mood = lerpf(_mood, Game.happiness, minf(1.0, 0.5 * Game.speed / 25.0))      # gute Laune muss eine Weile halten
	if s.has("sky") and d.weather != s.sky:
		d._set_weather(s.sky)
	if s.has("sky"):
		d._weather_t = 9999.0
	if s.get("night", false):
		Game.day_auto = false
		Game.day = 0.575        # goldener Abend, damit man noch alles gut sieht
	if s.get("gratis", false):
		for b in park.buildings:
			if b is Ride:
				b.price = 0
	if s.get("ash", false) and randf() < 0.02 * Game.speed:
		park.storm("ash")
	if d.day_no != _day:
		_day = d.day_no
		if s.kind == "days":
			var yes := _clean_avg >= float(s.of)
			_clean_days += 1 if yes else 0
			Game.toast.emit("Den ganzen Tag sauber! Super gemacht." if yes else "Heute war es zu schmutzig. Morgen klappt es!", "broom" if yes else "trash")
	_clean_avg = float(d.today.get("clean", 0.0)) / maxf(1.0, float(d.today.get("n", 0.0)))
	while stars < 3 and count() >= goal():
		stars += 1
		_note(s, stars)
		star.emit(stars)

var _clean_avg := 0.0
var _mood := 30.0
