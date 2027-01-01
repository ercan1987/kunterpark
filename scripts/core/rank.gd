class_name Rank
extends RefCounted
## Der Park-Rang: Alles, was man tut, füllt einen Balken. Ist er voll, liegt ein Geschenk bereit: Man sucht sich eine von drei Karten aus.
## Die Karten gelten für immer und lassen sich bis zu fünfmal verstärken. So wird jeder Park anders.

## Name, Bild, Text (%d = Stärke in Prozent), Wirkung {Schlüssel: Schritt}. Schlüssel siehe factor().
const CARDS := {
	"honey": ["Fleißige Bienchen", "butterfly", "Alle Helfer arbeiten %d %% schneller", {"team": 0.12}],
	"broom": ["Goldener Besen", "broom", "Besucher werfen %d %% weniger Müll weg", {"litter": -0.14}],
	"oil": ["Zauberöl", "repair", "Bahnen verschleißen %d %% langsamer", {"wear": -0.14}],
	"lamp": ["Sparlampe", "idea", "Der Unterhalt kostet %d %% weniger", {"upkeep": -0.08}],
	"news": ["Mundpropaganda", "megaphone", "%d %% mehr Leute wollen herkommen", {"guests": 0.06}],
	"cookie": ["Glückskeks", "heart", "Alle sind den ganzen Tag etwas fröhlicher", {"happy": 0.8}],
	"carpet": ["Roter Teppich", "door", "Der Eintritt darf %d %% mehr kosten", {"gate": 0.09}],
	"cook": ["Meisterkoch", "burger", "Essen und Trinken bringt %d %% mehr ein", {"pay_food": 0.14}],
	"bear": ["Andenkenfieber", "plush", "Andenken bringen %d %% mehr ein", {"pay_fun": 0.22}],
	"ticket": ["Goldene Fahrkarten", "ticket", "Bahnen bringen %d %% mehr ein", {"pay_ride": 0.1}],
	"dice": ["Losglück", "target", "Spielbuden bringen %d %% mehr ein", {"pay_game": 0.22}],
	"pillow": ["Daunenkissen", "bed", "Hotels bringen %d %% mehr ein", {"pay_hotel": 0.25}],
	"calm": ["Drehwurm", "rotate", "Karussells und Drehbahnen machen %d %% mehr Spaß", {"joy_calm": 0.14}],
	"wild": ["Nervenkitzel", "ride", "Schienenbahnen machen %d %% mehr Spaß", {"joy_wild": 0.14}],
	"water": ["Wasserratte", "droplet", "Wasserbahnen machen %d %% mehr Spaß", {"joy_water": 0.2}],
	"high": ["Wolkenkratzer", "up", "Hohe Bahnen machen %d %% mehr Spaß", {"joy_high": 0.17}],
	"story": ["Märchenstunde", "letter", "Spaßbahnen und Shows machen %d %% mehr Spaß", {"joy_story": 0.2}],
	"eagle": ["Adlerauge", "detective", "Es kommen %d %% weniger Frechdachse", {"gang": -0.18}],
	"drum": ["Paradefieber", "parade", "Paraden kosten %d %% weniger", {"parade": -0.25}],
	"horn": ["Werbetrommel", "megaphone", "Werbung kostet %d %% weniger", {"ads": -0.15}],
	"idea": ["Geistesblitz", "idea", "Der Professor erfindet %d %% schneller", {"lab": 0.2}],
	"price": ["Großzügige Gäste", "coin", "Besucher finden %d %% höhere Preise in Ordnung", {"shop": 0.08}],
	"fun": ["Lachgas", "smile", "Alle Bahnen machen %d %% mehr Spaß", {"joy": 0.06}],
	"rain": ["Münzregen", "money", "Sofort %s Münzen", {}],
}
## Großes Bild auf der Karte: ein Ding aus dem Park
const PIC := {"honey": "mascot", "broom": "cleaner", "oil": "mechanic", "lamp": "lamp", "news": "speaker", "cookie": "donut", "carpet": "flag", "cook": "burger", "bear": "plush", "ticket": "coaster", "dice": "game_wheel", "pillow": "hotel_castle",
	"calm": "carousel", "wild": "mouse", "water": "flume", "high": "ferris", "story": "ghost", "eagle": "guard", "drum": "balloon", "horn": "speaker", "idea": "lab", "price": "atm", "fun": "fun", "rain": "fountain"}
const MOST := 5
const TITLES := ["Budenbesitzer", "Zirkusdirektor", "Parkwächter", "Karussellkapitän", "Achterbahnprofi", "Glücksbringer", "Parkkünstler", "Wundermacher", "Traumbauer", "Parkbaron", "Freudenminister", "Sternenfänger", "Weltmeister", "Parklegende", "Großmeister des Spaßes"]
## So viel ist ein selbst gemachter Handgriff wert, höchstens sechsmal am Tag
const WORTH := {"photos": 4, "trash": 2, "wins": 6, "rides": 6, "snacks": 3, "rascals": 8, "parades": 12, "upgrades": 14, "inventions": 16, "lost_kids": 16, "starred": 10, "hunts": 25, "inspector": 16, "troubles": 14, "gifts": 5, "cashed": 3, "trained": 8, "quests": 14, "rares": 8, "pet": 3, "mega": 10, "tickets": 2, "best_friends": 14, "stamp": 8, "wishes": 6, "fixed": 4, "cups": 10}

signal grown
signal full

var park: Park
var level := 1
var points := 0.0
var gifts := 0                     ## Karten, die man noch aussuchen darf
var cards := {}                    ## Karte -> Stärke
var offer: Array = []
var _day := {}                     ## heute schon gezählt
var _seen := {}                    ## Bauwerke, die schon einmal Punkte gebracht haben


func _init(p: Park) -> void:
	park = p


func on() -> bool:
	return not Game.mode in ["visit", "tour"] and Game.helper.is_empty()


func need() -> float:
	return minf(40.0 + 14.0 * (level - 1), 260.0)


func title() -> String:
	return TITLES[mini((level - 1) / 2, TITLES.size() - 1)]


func add(n: float) -> void:
	if not on():
		return
	points += n
	while points >= need():
		points -= need()
		level += 1
		gifts += 1
		full.emit()
	grown.emit()


func did(id: String, n: int) -> void:
	var w: int = WORTH.get(id, 0)
	if w == 0 or int(_day.get(id, 0)) >= 6:
		return
	_day[id] = int(_day.get(id, 0)) + 1
	add(w * mini(n, 3))


## Zum ersten Mal etwas Neues gebaut: Das zählt am meisten.
func built(id: String) -> void:
	if _seen.has(id) or not Catalog.ITEMS.has(id):
		return
	_seen[id] = true
	add({"ride": 18.0, "hotel": 12.0, "shop": 8.0, "game": 8.0}.get(Catalog.item(id).cat, 2.0))


func tick(dt: float) -> void:
	if Game.guests >= 10:
		add(dt * (0.05 + 0.15 * clampf((Game.happiness - 40.0) / 50.0, 0.0, 1.0)))


func new_day() -> void:
	_day.clear()
	add(10.0)


# --- Karten ---------------------------------------------------------------------------------------

## Jede fünfte Karte ist golden und wirkt doppelt.
func golden() -> bool:
	return (level - gifts) % 5 == 4


func three() -> Array:
	if offer.size() == 3:
		return offer
	var l := CARDS.keys().filter(func(k: String) -> bool: return int(cards.get(k, 0)) < MOST and k != "rain")
	# was im Park gar nicht vorkommt, wird selten angeboten
	var use := {"pillow": park.count_hotels() > 0, "water": park.count_group("water") > 0, "high": park.count_group("high") > 0, "dice": park.count_cat("game") > 0, "idea": int(Game.stats.get("inventions", 0)) > 0,
		"horn": park.director.day_no > 3, "eagle": int(Game.stats.get("rascals", 0)) > 0, "drum": int(Game.stats.get("parades", 0)) > 0, "honey": not park.staff.list.is_empty()}
	l = l.filter(func(k: String) -> bool: return bool(use.get(k, true)) or randf() < 0.15)
	l.shuffle()
	offer = l.slice(0, 3)
	if randf() < 0.3 or offer.size() < 3:
		offer = offer.slice(0, 2) + ["rain"]
	return offer


func coins() -> int:
	return int(snappedf(maxf(800.0, park.director.usual_day() * 0.45), 50)) * (2 if golden() else 1)


func text(k: String, n: int) -> String:
	if k == "rain":
		return Loc.f(CARDS.rain[2], UiKit.num(coins()))
	var fx: Dictionary = CARDS[k][3]
	var v: float = fx.values()[0]
	var t: String = CARDS[k][2]
	return Loc.f(t, int(round(absf(_f(v, n) - 1.0) * 100.0))) if "%d" in t else t


func take(k: String) -> void:
	if gifts <= 0 or not k in offer:
		return
	if k == "rain":
		Game.earn(coins(), "prize")
	else:
		cards[k] = mini(MOST, int(cards.get(k, 0)) + (2 if golden() else 1))
	gifts -= 1
	offer = []
	park.director._fx.clear()
	Game.count_stat("cards")
	grown.emit()


static func _f(step: float, n: int) -> float:
	return 1.0 + step * n if step > 0.0 else 1.0 / (1.0 - step * n)


## Wirkung aller Karten. Schlüssel: die der Wünsche (Wishes) und dazu pay_…, joy_…, gang, parade, ads, lab. „happy“ wird addiert.
func factor(what: String) -> float:
	var sum := what == "happy"
	var f := 0.0 if sum else 1.0
	for k: String in cards:
		var fx: Dictionary = CARDS[k][3]
		if fx.has(what):
			f = f + float(fx[what]) * int(cards[k]) if sum else f * _f(fx[what], cards[k])
	return f


func joy(r: Ride) -> float:
	if cards.is_empty():
		return 1.0
	var g := str(r.def.get("group", ""))
	return factor({"spin": "joy_calm", "track": "joy_wild", "fun": "joy_story", "show": "joy_story"}.get(g, "joy_" + g))


func pay(amount: int, from: String) -> int:
	if cards.is_empty() or not from in ["ride", "food", "fun", "game", "hotel"]:
		return amount
	var v := amount * factor("pay_" + from)
	return int(v) + int(randf() < v - floorf(v))


# --- Speichern -----------------------------------------------------------------------------------

func to_dict() -> Dictionary:
	return {"l": level, "p": points, "g": gifts, "c": cards, "o": offer, "d": _day, "s": _seen.keys()}


func from_dict(d: Dictionary) -> void:
	if d.is_empty():
		# Park von früher: was schon steht, zählt nicht mehr, dafür liegen ein paar Karten bereit
		for b in park.buildings:
			_seen[b.id] = true
		gifts = clampi(int(Game.stars / 7), 0, 6)
		level = 1 + gifts
		return
	level = maxi(1, int(d.get("l", 1)))
	points = float(d.get("p", 0.0))
	gifts = clampi(int(d.get("g", 0)), 0, 99)
	for k: String in d.get("c", {}):
		if CARDS.has(k):
			cards[k] = clampi(int(d.c[k]), 0, MOST)
	offer = d.get("o", []).filter(func(k: String) -> bool: return CARDS.has(k))
	for k: String in d.get("d", {}):
		_day[k] = int(d.d[k])
	for k: String in d.get("s", []):
		_seen[k] = true
