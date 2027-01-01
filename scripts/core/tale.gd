class_name Tale
extends RefCounted
## Die Geschichte: elf Kapitel über Tante Trudel, Gräfin Glitzer und die Lachlaterne, danach je ein Kapitel für
## jedes später dazugekommene Land (AFTER). Die stehen für sich und gehen vor und nach dem großen Finale. Hier stehen Stand und Regeln,
## die Texte stehen in TaleText. Der Stand liegt in Game.tale:
##   at     Insel -> so viele Szenen hat man dort gesehen
##   task   offene Aufgabe zwischen zwei Szenen: {got}
##   picks  was man in Szenen ausgesucht hat
## Aufgaben und Inseln laufen unabhängig weiter, die Geschichte wartet einfach, bis man sie antippt.

## Name, Bild für kleine Knöpfe, Farbe des Namensschilds, Stimmlage beim Vorlesen
const WHO := {
	"trudel": ["Tante Trudel", "heart", Color("8f6aa6"), 1.0], "gerti": ["Gräfin Glitzer", "crown", Color("d2608f"), 1.25], "uhu": ["Professor Uhu", "idea", Color("8d6446"), 0.75],
	"theo": ["Theo", "talk", Color("e0713a"), 1.6], "fennek": ["Fridolin", "desert", Color("c98a3f"), 1.45], "pinguin": ["Pia", "snowland", Color("4a62a0"), 1.7],
	"faultier": ["Fiete", "forest", Color("8a6f52"), 0.6], "schaf": ["Wilma", "cloud", Color("5f9cc4"), 1.35], "krake": ["Olli", "fish", Color("8a5fc0"), 1.2], "rexi": ["Rumpel", "dino", Color("5f9a3c"), 1.55], "geist": ["Hui", "ghost", Color("7d62b8"), 1.65], "wicht": ["Knopf", "gift", Color("c8404a"), 1.6], "du": ["Du", "smile", Color("57a35a"), 1.3], "all": ["Alle", "people", Color("57a35a"), 1.3],
}
const CHAPTERS := [
	["Das rostige Tor", "Tante Trudel schenkt dir eine Insel mit einem Geheimnis."],
	["Das zerrissene Foto", "Wer ist das zweite Mädchen auf dem alten Bild?"],
	["Die Spur aus Sternenstaub", "Professor Uhu findet heraus, was der Laterne fehlt."],
	["Die Wette", "Die Gräfin glaubt nicht, dass bei dir jemand lacht."],
	["Ein Brief an Gerti", "Manchmal braucht es nur ein paar mutige Worte."],
	["Theos Geheimnis", "Einer hat die ganze Zeit etwas verschwiegen."],
	["Gelb wie die Neugier", "Auf der Sandkorn-Insel wartet Fridolin, der alles wissen will."],
	["Blau wie der Mut", "Pia von der Frostnasen-Insel traut sich nicht."],
	["Grün wie die Geduld", "Fiete auf der Lianen-Insel hat es nie eilig."],
	["Rosa wie die Freundschaft", "Wilma auf der Wolkeninsel vermisst ihre Lämmchen."],
	["Das große Lachfest", "Vier Splitter, zwei Freundinnen und ein kleiner Fuchs."],
	["Das Lied der Singmuschel", "Olli hat acht Arme und trotzdem alles fallen gelassen."],
	["Das kleinste Brüllen der Welt", "Rumpel will brüllen wie ein T-Rex. Heraus kommt nur ein Miep."],
	["Das Gespenst, das keiner sah", "Hui ist so schüchtern, dass alle durch sie hindurchschauen."],
	["Das Geschenk ohne Namen", "Knopf packt für alle Geschenke ein. Eins bleibt übrig, und niemand vermisst es."],
]
## ch Kapitel, at so viele Aufgaben müssen auf der Insel geschafft sein, who wartet am Tor,
## task danach zu tun: hunt = suchen, crowd = viele fröhliche Gäste auf einmal
const BEATS := {
	"home": [
		{"id": "h1", "ch": 0, "at": 0, "who": "trudel"},
		{"id": "h2", "ch": 0, "at": 3, "who": "gerti"},
		{"id": "h3", "ch": 1, "at": 6, "who": "trudel", "task": {"k": "hunt", "thing": "photo", "n": 4, "name": "Fotoschnipsel", "icon": "photo"}},
		{"id": "h4", "ch": 1, "at": 6, "who": "trudel"},
		{"id": "h5", "ch": 2, "at": 13, "who": "uhu", "task": {"k": "hunt", "thing": "dust", "n": 5, "name": "Sternenstaub", "icon": "spark"}},
		{"id": "h6", "ch": 2, "at": 13, "who": "uhu"},
		{"id": "h7", "ch": 3, "at": 22, "who": "gerti", "task": {"k": "crowd", "n": 90, "mood": 75, "name": "fröhliche Gäste", "icon": "smile"}},
		{"id": "h8", "ch": 3, "at": 22, "who": "gerti"},
		{"id": "h9", "ch": 4, "at": 30, "who": "trudel"},
		{"id": "h10", "ch": 4, "at": 34, "who": "gerti"},
		{"id": "h11", "ch": 5, "at": 40, "who": "gerti"},
		{"id": "h12", "ch": 10, "at": 40, "who": "theo", "shards": 4},
	],
	"desert": [
		{"id": "d1", "ch": 6, "at": 0, "who": "fennek"},
		{"id": "d2", "ch": 6, "at": 3, "who": "fennek", "task": {"k": "hunt", "thing": "jar", "n": 5, "name": "Alte Krüge", "icon": "search"}},
		{"id": "d3", "ch": 6, "at": 3, "who": "fennek"},
	],
	"snow": [
		{"id": "s1", "ch": 7, "at": 0, "who": "pinguin"},
		{"id": "s2", "ch": 7, "at": 3, "who": "pinguin", "task": {"k": "hunt", "thing": "mitten", "n": 5, "name": "Handschuhe", "icon": "hand"}},
		{"id": "s3", "ch": 7, "at": 3, "who": "pinguin"},
	],
	"jungle": [
		{"id": "j1", "ch": 8, "at": 0, "who": "faultier"},
		{"id": "j2", "ch": 8, "at": 3, "who": "faultier", "task": {"k": "hunt", "thing": "coco", "n": 5, "name": "Kokosnüsse", "icon": "search"}},
		{"id": "j3", "ch": 8, "at": 3, "who": "faultier"},
	],
	"cloud": [
		{"id": "c1", "ch": 9, "at": 0, "who": "schaf"},
		{"id": "c2", "ch": 9, "at": 3, "who": "schaf", "task": {"k": "hunt", "thing": "lamb", "n": 5, "name": "Lämmchen", "icon": "heart"}},
		{"id": "c3", "ch": 9, "at": 3, "who": "schaf"},
	],
	"deep": [
		{"id": "u1", "ch": 11, "at": 0, "who": "krake"},
		{"id": "u2", "ch": 11, "at": 3, "who": "krake", "task": {"k": "hunt", "thing": "pearl", "n": 5, "name": "Singperlen", "icon": "gem"}},
		{"id": "u3", "ch": 11, "at": 3, "who": "krake"},
	],
	"dino": [
		{"id": "r1", "ch": 12, "at": 0, "who": "rexi"},
		{"id": "r2", "ch": 12, "at": 3, "who": "rexi", "task": {"k": "hunt", "thing": "echo", "n": 5, "name": "Echosteine", "icon": "volcano"}},
		{"id": "r3", "ch": 12, "at": 3, "who": "rexi"},
	],
	"spuk": [
		{"id": "g1", "ch": 13, "at": 0, "who": "geist"},
		{"id": "g2", "ch": 13, "at": 3, "who": "geist", "task": {"k": "hunt", "thing": "glim", "n": 5, "name": "Hüpfkerzen", "icon": "ghost"}},
		{"id": "g3", "ch": 13, "at": 3, "who": "geist"},
	],
	"xmas": [
		{"id": "x1", "ch": 14, "at": 0, "who": "wicht"},
		{"id": "x2", "ch": 14, "at": 3, "who": "wicht", "task": {"k": "hunt", "thing": "letter", "n": 5, "name": "Goldene Buchstaben", "icon": "gift"}},
		{"id": "x3", "ch": 14, "at": 3, "who": "wicht"},
	],
}
const SHARD_ISLES := ["desert", "snow", "jungle", "cloud"]
const FINALE := 10                 ## Kapitel mit dem Lachfest
const REWARD := 1000               ## je Kapitel, mal Nummer
const PULL := 1.1                  ## so viel mehr Gäste lockt die brennende Laterne


## Gibt es hier überhaupt eine Geschichte? Nur im eigenen Abenteuer.
static func active() -> bool:
	return Game.mode == "story"


static func at(isle: String) -> int:
	return int(Game.tale.get("at", {}).get(isle, 0))


static func beats() -> Array:
	return BEATS.get(Game.isle, [])


## Nächste Szene auf dieser Insel, {} wenn alles erzählt ist.
static func next() -> Dictionary:
	var i := at(Game.isle)
	return beats()[i] if i < beats().size() else {}


static func task() -> Dictionary:
	var i := at(Game.isle) - 1
	if i < 0 or not open_task() or not beats()[i].has("task"):
		return {}
	return beats()[i].task


static func got() -> int:
	return int(Game.tale.get("task", {}).get(Game.isle, 0))


## Kann die nächste Szene jetzt gezeigt werden?
static func due() -> bool:
	var b := next()
	return active() and not b.is_empty() and task().is_empty() and Game.mission >= int(b.at) and shards() >= int(b.get("shards", 0))


static func seen(id: String) -> bool:
	for isle: String in BEATS:
		for i in BEATS[isle].size():
			if BEATS[isle][i].id == id:
				return at(isle) > i
	return false


static func has_shard(i: int) -> bool:
	return at(SHARD_ISLES[i]) >= (BEATS[SHARD_ISLES[i]] as Array).size()


static func shards() -> int:
	return range(4).filter(has_shard).size()


## Brennt die Laterne wieder?
static func lit() -> bool:
	return seen("h12")


## Szene ist zu Ende: merken und die Aufgabe dazu stellen.
static func advance() -> void:
	var b := next()
	if b.is_empty():
		return
	if not Game.tale.has("at"):
		Game.tale["at"] = {}
	Game.tale.at[Game.isle] = at(Game.isle) + 1
	if b.has("task"):
		# Aufgaben zählen je Insel, damit eine Überfahrt nichts durcheinanderbringt
		var t: Dictionary = Game.tale.get("task", {})
		t[Game.isle] = 0
		Game.tale["task"] = t


static func open_task() -> bool:
	return Game.tale.get("task", {}).has(Game.isle)


static func count(n := 1) -> bool:
	var t := task()
	if t.is_empty():
		return false
	Game.tale.task[Game.isle] = got() + n
	if got() >= int(t.n):
		Game.tale.task.erase(Game.isle)
		return true
	return false


static func task_text() -> String:
	var t := task()
	if t.is_empty():
		return ""
	if t.k == "crowd":
		return Loc.f("Wette: %d Gäste und %d %% Laune", [t.n, t.mood])
	return Loc.f("%s: %d von %d", [t.name, got(), t.n])


## Kapitel: 0 noch zu, 1 läuft, 2 geschafft
static func state(ch: int) -> int:
	var any := false
	var all := true
	for isle: String in BEATS:
		for i in BEATS[isle].size():
			if BEATS[isle][i].ch == ch:
				if at(isle) > i:
					any = true
				else:
					all = false
	return 2 if all else 1 if any else 0


## Letzte Szene eines Kapitels?
static func closes(b: Dictionary) -> bool:
	var list: Array = beats()
	var i := list.find(b)
	return i == list.size() - 1 or list[i + 1].ch != b.ch


static func opens(b: Dictionary) -> bool:
	var i := beats().find(b)
	return i == 0 or beats()[i - 1].ch != b.ch


static func clean(v: Variant) -> Dictionary:
	if not v is Dictionary:
		return {}
	var o := {}
	var a: Variant = v.get("at", {})
	if a is Dictionary:
		o["at"] = {}
		for isle: String in BEATS:
			if a.has(isle) and (a[isle] is float or a[isle] is int):
				o.at[isle] = clampi(int(a[isle]), 0, BEATS[isle].size())
	var t: Variant = v.get("task", {})
	if t is Dictionary and o.has("at"):
		o["task"] = {}
		for isle: String in BEATS:
			var i: int = int(o.at.get(isle, 0)) - 1
			if t.has(isle) and i >= 0 and BEATS[isle][i].has("task"):
				o.task[isle] = clampi(int(t[isle]), 0, int(BEATS[isle][i].task.n) - 1)
	var p: Variant = v.get("picks", {})
	if p is Dictionary:
		o["picks"] = {}
		for k: Variant in p:
			if p[k] is float or p[k] is int:
				o.picks[str(k)] = int(p[k])
	return o
