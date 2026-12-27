class_name Hero
extends RefCounted
## Der Heldenpass: Alles, was man als Besucher erlebt, bringt Funken. Damit steigt man auf und bekommt neues Spielzeug.
## Gespeichert in Game.hero: {xp, toy, best: {Auftrag: Sterne}, done: {Auftrag: Anzahl}, gems: {Insel: [Nummern]}}

## ab so vielen Funken, Titel, Belohnung (Kennung, Name, Bild, kurzer Satz)
const LEVELS := [
	[0, "Parkneuling", "bubbles", "Seifenblasen", "bubbles", "Alle um dich herum freuen sich."],
	[40, "Entdecker", "scooter", "Roller", "walk", "Damit flitzt du durch den Park."],
	[120, "Spürnase", "water", "Wasserspritze", "droplet", "Spritz deine Freunde nass und putz Pfützen weg."],
	[240, "Hüpfer", "boots", "Sprungstiefel", "jump", "Du springst höher, und in der Luft gleich noch mal."],
	[420, "Spaßvogel", "confetti", "Konfettikanone", "party", "Bumm! Und alle tanzen."],
	[650, "Überflieger", "balloons", "Ballonflug", "balloon", "Schwebe über den Park."],
	[950, "Glückspilz", "magnet", "Funkelmagnet", "magic", "Funken fliegen ganz von allein zu dir."],
	[1350, "Rennprofi", "super", "Regenbogenroller", "rainbow", "Noch flotter, mit buntem Schweif."],
	[1850, "Abenteurer", "crown", "Heldenkrone", "crown", "Für den Kopf, funkelt den ganzen Tag."],
	[2500, "Parkheld", "gold", "Goldene Funken", "trophy", "Alles zählt doppelt. Du bist eine Legende!"],
]
const PASSIVE := ["boots", "magnet", "super", "crown", "gold"]
const GEMS := 10


static func clean(d: Variant) -> Dictionary:
	if not d is Dictionary or not d.has("xp"):
		return {}
	var o := {"xp": clampi(int(d.xp), 0, 99999), "toy": str(d.get("toy", "bubbles")), "best": {}, "done": {}, "gems": {}}
	for k: String in ["best", "done"]:
		if d.get(k) is Dictionary:
			for q: String in d[k]:
				if Quest.LIST.has(q):
					o[k][q] = int(d[k][q])
	if d.get("gems") is Dictionary:
		for i: String in d.gems:
			if Isles.T.has(i) and d.gems[i] is Array:
				o.gems[i] = d.gems[i].map(func(x: Variant) -> int: return int(x))
	return o


static func data() -> Dictionary:
	if not Game.hero.has("xp"):
		Game.hero = {"xp": 0, "toy": "bubbles", "best": {}, "done": {}, "gems": {}}
	return Game.hero


static func level(xp := -1) -> int:
	var x := int(data().xp) if xp < 0 else xp
	var n := 0
	for i in LEVELS.size():
		if x >= int(LEVELS[i][0]):
			n = i + 1
	return n


## 0 bis 1 bis zur nächsten Stufe
static func part() -> float:
	var l := level()
	if l >= LEVELS.size():
		return 1.0
	var a := float(LEVELS[l - 1][0])
	return (float(data().xp) - a) / (float(LEVELS[l][0]) - a)


static func has(id: String) -> bool:
	var l := level()
	for i in mini(l, LEVELS.size()):
		if LEVELS[i][2] == id:
			return true
	return false


## Spielzeug zum Benutzen, soweit freigeschaltet.
static func toys() -> Array:
	return LEVELS.slice(0, level()).filter(func(e: Array) -> bool: return not e[2] in PASSIVE)


static func gems() -> Array:
	var d := data()
	if not d.gems.has(Game.isle):
		d.gems[Game.isle] = []
	return d.gems[Game.isle]
