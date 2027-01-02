class_name Regulars
extends RefCounted
## Stammgäste: Familien, die wiederkommen, sich erinnern und Post schicken. Alles liegt in Game.friends und Game.post.

const MOST := 12                   ## je Insel
const KEEP := 24                   ## so viele Karten bleiben im Kasten

const HAPPY := ["Das war der schönste Tag überhaupt! {fav} ist einfach das Beste.", "Wir reden immer noch von {fav}. Bald kommen wir wieder!", "{kid} will in {fav} einziehen. Können wir das bitte verhindern?",
	"Zu Hause haben wir {fav} aus Kissen nachgebaut.", "{kid} hat das ganze Auto lang von {fav} erzählt."]
const OKAY := ["Es war schön bei euch. Nur das Anstehen war lang.", "Wir hatten Spaß. {kid} hat unterwegs geschlafen.", "Ganz nett! Nächstes Mal bringen wir Oma mit."]
const SAD := ["Diesmal war {kid} ein bisschen traurig. Vielleicht wird es beim nächsten Mal besser?", "Puh, war das voll. Wir brauchen mehr Pausen und Bänke."]
const GONE := "Oh nein! Wo ist {fav} geblieben? Das war doch unser Liebling. Schnief."


## Freunde, die auf diese Insel kommen.
static func here_now() -> Array:
	return Game.friends.filter(func(f: Dictionary) -> bool: return str(f.get("isle", "home")) == Game.isle)


static func find(id: int) -> Dictionary:
	for f: Dictionary in Game.friends:
		if int(f.id) == id:
			return f
	return {}


## Kommt eine bekannte Familie vorbei? Leer heißt: diesmal nicht.
static func returning(crowd: Crowd) -> Dictionary:
	if Game.friends.is_empty() or randf() > 0.45:
		return {}
	var here := crowd.families().map(func(f: Family) -> int: return f.friend)
	var o := Game.friends.filter(func(f: Dictionary) -> bool: return str(f.get("isle", "home")) == Game.isle and not int(f.id) in here and int(f.get("last", 0)) != _today(crowd))
	return o.pick_random() if not o.is_empty() else {}


static func _today(crowd: Crowd) -> int:
	return crowd.park.director.day_no


static func look(g: Guest, big: bool) -> Dictionary:
	return {"big": big, "name": g.name, "s": g.scale, "shirt": g.shirt.to_html(false), "hair": g.hair.to_html(false), "ht": g.hair_type, "skin": g.skin, "pants": g.pants}


static func dress(g: Guest, l: Dictionary) -> void:
	g.name = str(l.name)
	g.scale = float(l.s)
	g.shirt = Color(str(l.shirt))
	g.hair = Color(str(l.hair))
	g.hair_type = int(l.ht)
	g.skin = float(l.skin)
	g.pants = float(l.pants)


## Die Familie geht nach Hause. Daraus wird Freundschaft und manchmal eine Postkarte.
static func goodbye(f: Family) -> void:
	if f.list.size() < 2 or Game.mode == "visit":
		return
	var mood := 0.0
	for g in f.list:
		mood += g.happy / f.list.size()
	var day := f.park.director.day_no
	var e := find(f.friend)
	if e.is_empty():
		if mood < 62.0 or f.rode.is_empty() or here_now().size() >= MOST or day - Game.friend_day < (0 if Game.friends.size() < 3 else 1):
			return
		Game.friend_day = day
		var known := Game.friends.map(func(x: Dictionary) -> String: return x.name)
		if f.name in known:
			var free := Family.NAMES.filter(func(n: String) -> bool: return not n in known)
			if free.is_empty():
				return
			f.name = free.pick_random()
		var id := 1
		while not find(id).is_empty():
			id += 1
		e = {"id": id, "name": f.name, "hearts": 0, "visits": 0, "fav": "", "last": 0, "since": day, "who": f.list.map(func(g: Guest) -> Dictionary: return look(g, not f.kid(g))), "wish": "", "isle": Game.isle}
		Game.friends.push_back(e)
	e.visits = int(e.visits) + 1
	e.last = day
	var best := str(e.fav)
	for id: String in f.rode:
		if best == "" or float(f.rode[id]) > float(f.rode.get(best, 0.0)) * 1.15:
			best = id
	var old := str(e.fav)
	var gone := old != "" and f.park.count(old) == 0
	if gone:
		e.fav = best if best != old and f.park.count(best) > 0 else ""
	else:
		e.fav = best
	var h := int(e.hearts)
	e.hearts = clampi(h + (1 if mood > 66.0 and not gone else -1 if mood < 42.0 or gone else 0), 0, 5)
	var kids: Array = f.list.filter(f.kid)
	var kid: String = kids[0].name if not kids.is_empty() else f.list[0].name
	var text: String = GONE if gone else (HAPPY if mood > 66.0 else OKAY if mood > 48.0 else SAD).pick_random()
	var pic := old if gone else str(e.fav)
	if pic == "":
		pic = "carousel"
	text = Loc.t(text).replace("{fav}", Loc.f("„%s“", name_of(f.park, pic))).replace("{kid}", kid)
	var card := {"from": e.name, "id": e.id, "day": day, "pic": pic, "text": text, "new": true, "coins": 0, "mood": int(mood)}
	# Wunsch erfüllt?
	if str(e.wish) != "" and f.park.count(e.wish) > 0:
		card.coins = 1500
		card.text = Loc.f("Ihr habt wirklich „%s“ gebaut! Danke, danke, danke! Wir haben für euch gesammelt.", Catalog.item(e.wish).name)
		card.pic = e.wish
		e.hearts = mini(5, int(e.hearts) + 1)
		e.wish = ""
	elif int(e.hearts) >= 2 and str(e.wish) == "" and randf() < 0.55:
		var w := Catalog.ITEMS.keys().filter(func(k: String) -> bool: return Catalog.ITEMS[k].cat in ["ride", "shop"] and Game.is_unlocked(k) and f.park.count(k) == 0 and Isles.forbids(k) == "")
		if not w.is_empty():
			e.wish = w.pick_random()
			card.text += Loc.f(" PS: Baut ihr mal „%s“? Das wäre toll!", Catalog.item(e.wish).name)
	if int(e.hearts) == 5 and h < 5 and not e.get("best", false):
		e.best = true
		card.coins = int(card.coins) + 4000
		card.text = "Ihr seid unsere besten Freunde! Wir schenken euch unser ganzes Sparschwein."
		Game.count_stat("best_friends")
	# nicht jede Familie schreibt jedes Mal
	if int(e.visits) == 1 or int(card.coins) > 0 or gone or randf() < 0.6:
		send(card)


static func send(card: Dictionary) -> void:
	Game.post.push_front(card)
	while Game.post.size() > KEEP:
		var c: Dictionary = Game.post.pop_back()
		if int(c.coins) > 0:
			Game.earn(int(c.coins), "prize")
	Game.post_came.emit()


static func unread() -> int:
	return Game.post.filter(func(c: Dictionary) -> bool: return c.new).size()


static func name_of(park: Park, id: String) -> String:
	for b in park.buildings:
		if b.id == id and b.nick != "":
			return b.nick
	return Catalog.item(id).name if Catalog.ITEMS.has(id) else "das Karussell"
