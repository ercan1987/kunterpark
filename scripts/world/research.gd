class_name Research
extends RefCounted
## Forschung: Das Kind sucht aus, was Professor Uhu als Nächstes erfindet.

signal finished(id: String)

## Ideen ohne Gebäude: Name, Bild, Kosten, was es bringt
const IDEAS := {
	"whisper": ["Flüsterräder", "ride", 900, "Bahnen gehen viel seltener kaputt."],
	"broom": ["Turbo-Besen", "broom", 700, "Putzi wischt anderthalbmal so schnell."],
	"tool": ["Zauberschlüssel", "wrench", 900, "Schraubi repariert viel schneller."],
	"board": ["Hopp-Einstieg", "speed", 1200, "Alle steigen schneller ein. Mehr Fahrten!"],
	"recipe": ["Geheimrezept", "burger", 1000, "Essen und Trinken macht noch mehr Freude."],
	"app": ["Sprechender Plan", "map", 800, "Jeder Besucher kennt den kürzesten Weg."],
	"weather": ["Wetterfeen", "umbrella", 1100, "Regen und Hitze stören kaum noch."],
	"post": ["Flaschenpost", "ship", 1500, "Mehr Leute erfahren von deinem Park."],
	"glow": ["Leuchtende Wege", "moon", 1400, "Abends bleiben alle länger."],
	"magnet": ["Müllmagnet", "trash", 800, "In jedes Müllmonster passt doppelt so viel."],
	"gold": ["Glitzerkarten", "ticket", 2000, "Der Eintritt ist den Leuten mehr wert."],
	"drum": ["Trommelwirbel", "parade", 900, "Paraden kosten nur noch die Hälfte."],
}

var park: Park
var done := {}
var now := ""
var p := 0.0                       ## Sekunden Arbeit
var offer: Array = []


func _init(pk: Park) -> void:
	park = pk


func has(id: String) -> bool:
	return done.has(id)


func labs() -> Array:
	return park.buildings.filter(func(b: Building) -> bool: return b is Lab)


func busy() -> bool:
	return now != ""


func speed() -> float:
	var s := 0.0
	for b: Building in labs():
		if b.is_open():
			s += [1.0, 1.7, 2.8][b.level - 1] * (1.0 if s == 0.0 else 0.5)
	return s


static func title(id: String) -> String:
	return IDEAS[id][0] if IDEAS.has(id) else str(Catalog.item(id).name)


static func text(id: String) -> String:
	if IDEAS.has(id):
		return IDEAS[id][3]
	var d := Catalog.item(id)
	return d.get("text", "Neu im Baumenü!")


static func cost(id: String) -> int:
	return IDEAS[id][2] if IDEAS.has(id) else int(snappedf(300 + float(Catalog.item(id).cost) * 0.12, 50))


## Arbeitszeit in Sekunden bei einer kleinen Werkstatt.
static func work(id: String) -> float:
	return 130.0 if IDEAS.has(id) else 90.0 + float(Catalog.item(id).get("stars", 0)) * 5.0


## Drei Vorschläge: eine Bahn, etwas für Buden oder Welten und eine Idee.
func offers() -> Array:
	offer = offer.filter(func(id: String) -> bool: return not has(id) and not (Catalog.ITEMS.has(id) and (Game.is_unlocked(id) or Isles.forbids(id) != "")))
	if offer.size() < 3:
		shuffle()
	return offer


func shuffle() -> void:
	offer = []
	var lock := Catalog.ITEMS.keys().filter(func(k: String) -> bool: return not Game.is_unlocked(k) and Isles.forbids(k) == "")
	lock.sort_custom(func(a: String, b: String) -> bool: return Catalog.item(a).stars < Catalog.item(b).stars)
	var rides := lock.filter(func(k: String) -> bool: return Catalog.item(k).cat == "ride").slice(0, 6)
	var other := lock.filter(func(k: String) -> bool: return Catalog.item(k).cat in ["shop", "game", "hotel"] or Catalog.item(k).has("mark")).slice(0, 7)
	var ideas := IDEAS.keys().filter(func(k: String) -> bool: return not has(k))
	for l: Array in [rides, other, ideas]:
		if not l.is_empty():
			offer.push_back(l.pick_random())
	ideas.shuffle()
	for k: String in ideas:
		if offer.size() < 3 and not k in offer:
			offer.push_back(k)


func start(id: String) -> bool:
	if busy() or not Game.can_pay(cost(id)):
		return false
	Game.pay(cost(id), "lab")
	now = id
	p = 0.0
	return true


func share() -> float:
	return clampf(p / work(now), 0.0, 1.0) if busy() else 0.0


func tick(dt: float) -> void:
	if not busy():
		return
	p += dt * speed() * park.rank.factor("lab")
	if p >= work(now):
		var id := now
		now = ""
		done[id] = true
		offer = []
		Game.count_stat("inventions")
		for b: Building in labs():
			Fx.burst(park, b.position + Vector3.UP * 5.5, "stars", 1.2)
			Fx.burst(park, b.position + Vector3.UP * 5.5, "confetti", 1.0)
		if id == "app":
			for g in park.crowd.list:
				g.knows_map = true
		finished.emit(id)


func to_dict() -> Dictionary:
	return {"done": done.keys(), "now": now, "p": p}


func from_dict(d: Dictionary) -> void:
	for id: String in d.get("done", []):
		if IDEAS.has(id) or Catalog.ITEMS.has(id):
			done[id] = true
	now = str(d.get("now", ""))
	if not IDEAS.has(now) and not Catalog.ITEMS.has(now):
		now = ""
	p = float(d.get("p", 0.0))
