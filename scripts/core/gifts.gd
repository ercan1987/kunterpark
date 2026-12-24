class_name Gifts
extends RefCounted
## Geschenke von Freunden und Belohnungen aus dem Treffen. Sie liegen auf diesem Gerät in einer Kiste,
## bis man in den eigenen Park kommt. Verschickt werden sie direkt beim Treffen oder als Link (#g=).

const FILE := "user://geschenke.json"
const MARK := "G1-"
const HOME := "https://ercan1987.github.io/kunterpark/#g="
const MOST := 12
const GREET := ["Viel Spaß damit!", "Dein Park ist toll!", "Danke für den schönen Besuch!", "Komm mich auch mal besuchen!", "Du bist super!", "Damit wird dein Park noch bunter!"]
const TOYS := ["plush", "duck", "pinwheel", "camera", "lolly", "hat0", "hat1", "hat2", "hat3", "hat6"]
## Briefkasten auf dem Server, damit Geschenke auch ankommen, wenn der andere gerade nicht spielt.
## Braucht backend/kunterpark_online.sql in der Datenbank. Solange aus, geht es live oder als Link.
const MAIL := false

static var _box: Array = []
static var _read := false


static func all() -> Array:
	if not _read:
		_read = true
		var j := JSON.new()
		if FileAccess.file_exists(FILE) and j.parse(FileAccess.get_file_as_string(FILE)) == OK and j.data is Array:
			for g: Variant in j.data:
				var c := check(g, true)
				if not c.is_empty() and _box.size() < MOST:
					_box.push_back(c)
	return _box


static func _save() -> void:
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(_box))


## Legt ein Geschenk in die Kiste. Falsch, wenn sie voll ist.
static func keep(g: Dictionary) -> bool:
	if g.is_empty() or all().size() >= MOST:
		return false
	_box.push_back(g)
	_save()
	return true


static func drop(g: Dictionary) -> void:
	_box.erase(g)
	_save()


## Lässt nur durch, was es im Spiel wirklich gibt. Münzen gibt es nur aus der eigenen Sternensuche (mine).
static func check(v: Variant, mine := false) -> Dictionary:
	if not v is Dictionary:
		return {}
	var g: Dictionary = v
	var id := str(g.get("id", ""))
	var o := {"t": str(g.get("t", "")), "id": id, "s": Share._n(g.get("s"), 0, GREET.size() - 1)}
	if g.get("a") is Array and g.a.size() == 2:
		o["a"] = [Share._n(g.a[0], 0, Net.HOW.size() - 1), Share._n(g.a[1], 0, Net.WHO.size() - 1)]
	match o.t:
		"thing":
			if id in TOYS:
				return o
		"deco":
			if Catalog.ITEMS.has(id) and Catalog.item(id).cat == "deco" and not Catalog.item(id).has("mark") and not Catalog.item(id).has("fixed"):
				return o
		"ride":
			if Coaster.SKIN.has(id) and g.get("pts") is Array:
				var c := []
				for q: Variant in (g.pts as Array).slice(0, BuildTools.MOST):
					if q is Array and q.size() == 4:
						c.push_back([Buddy._f(q[0], -90, 90), Buddy._f(q[1], 0, 30), Buddy._f(q[2], -90, 90), Share._n(q[3], 0, 1)])
				if c.size() >= 3:
					o["pts"] = c
					o["h"] = Share._n(g.get("h"), 0, 100)
					return o
		"coins":
			if mine:
				return o
	return {}


static func title(g: Dictionary) -> String:
	match str(g.t):
		"thing": return Catalog.THINGS[g.id].name
		"coins": return "Sternenbeutel"
		"ride": return "Selbst gebaute " + Coaster.SKIN[g.id].word
	return Catalog.item(g.id).name


static func pic(g: Dictionary) -> Texture2D:
	match str(g.t):
		"thing": return Catalog.thing_pic(g.id)
		"coins": return Catalog.icon("star")
	return Catalog.pic(g.id)


static func from(g: Dictionary) -> String:
	return Net.name_of(g.a[0], g.a[1]) if g.has("a") else "Treffpunkt"


static func code(g: Dictionary) -> String:
	return Share.encode(MARK, g)


static func read(text: String) -> Dictionary:
	return check(Share.decode(MARK, text))


## Was ein Sternenbeutel wert ist: wächst mit dem Park, bleibt aber ein kleiner Zuschuss.
static func coins(p: Park) -> int:
	return int(snappedf(clampf(p.director._usual("earn", 3000.0) * 0.05, 200.0, 25000.0), 50.0))


## Alle Bahnen aus dem Baukasten, die auf diesem Gerät schon einmal gebaut wurden.
static func my_rides() -> Array:
	var o := []
	for n in range(1, Saves.SLOTS + 1):
		var d := Saves.read(n)
		if d.is_empty():
			continue
		for p: Variant in [d.get("park", {})] + (d.get("away", {}) as Dictionary).values().map(func(a: Dictionary) -> Variant: return a.get("park", {})):
			if not p is Dictionary:
				continue
			for e: Variant in p.get("b", []):
				if e is Dictionary and Coaster.SKIN.has(str(e.get("id", ""))) and (e.get("pts", []) as Array).size() >= 3:
					var s := Share.one(e, "")
					o.push_back({"t": "ride", "id": str(e.id), "pts": s[7], "h": s[5], "nick": str(e.get("n", ""))})
	return o.slice(0, 8)
