class_name Catalog
extends RefCounted
## Alle baubaren Dinge und ihre Werte. Hier wird die Balance eingestellt.
## w/d = Kacheln (Breite/Tiefe), h = Höhe in m, stars = ab so vielen Sternen frei.

const ITEMS := {
	# Fahrgeschäfte
	"carousel": {"name": "Tierkarussell", "cat": "ride", "w": 5, "d": 5, "h": 7.0, "cost": 1500, "price": 6, "fun": 42, "thrill": 0.1, "run": 16.0, "draw": 14, "stars": 0,
		"text": "Runde um Runde auf Schnecke, Ente und Hase."},
	"whale": {"name": "Schaukelwal", "cat": "ride", "w": 5, "d": 4, "h": 7.5, "cost": 2200, "price": 8, "fun": 55, "thrill": 0.55, "run": 17.0, "draw": 16, "stars": 0,
		"text": "Ein Wal, der so hoch schaukelt, dass der Bauch kribbelt."},
	"ferris": {"name": "Törtchenrad", "cat": "ride", "w": 5, "d": 3, "h": 10.5, "cost": 3000, "price": 9, "fun": 58, "thrill": 0.2, "run": 22.0, "draw": 18, "stars": 2,
		"text": "Riesenrad mit Törtchen-Gondeln und toller Aussicht."},
	"frog": {"name": "Hüpffrosch", "cat": "ride", "w": 3, "d": 4, "h": 12.0, "cost": 3600, "price": 11, "fun": 66, "thrill": 0.75, "run": 21.0, "draw": 18, "stars": 3,
		"text": "Hüpft den Blumenstängel hoch und plumpst wieder runter."},
	"coaster": {"name": "Rasende Raupe", "cat": "ride", "w": 5, "d": 3, "h": 6.0, "cost": 5000, "price": 14, "fun": 70, "thrill": 0.9, "run": 60.0, "draw": 30, "stars": 4,
		"text": "Achterbahn mit eigener Strecke, Hügeln und Loopings."},
	# Buden
	"ice": {"name": "Eisbude", "cat": "shop", "w": 1, "d": 1, "h": 4.3, "cost": 450, "price": 4, "need": "hunger", "gain": 45, "fun": 8, "litter": 0.35, "draw": 2, "stars": 0,
		"text": "Drei Kugeln machen satt und froh."},
	"drink": {"name": "Limobude", "cat": "shop", "w": 1, "d": 1, "h": 4.2, "cost": 400, "price": 3, "need": "thirst", "gain": 85, "fun": 5, "litter": 0.45, "draw": 2, "stars": 0,
		"text": "Gegen Durst. Danach muss man aber mal …"},
	"toilet": {"name": "Klohäuschen", "cat": "shop", "w": 1, "d": 1, "h": 3.2, "cost": 350, "price": 0, "need": "toilet", "gain": 100, "fun": 4, "litter": 0.0, "draw": 1, "stars": 0,
		"text": "Ganz wichtig! Sonst werden alle zappelig."},
	"fries": {"name": "Pommesbude", "cat": "shop", "w": 1, "d": 1, "h": 4.0, "cost": 550, "price": 5, "need": "hunger", "gain": 85, "fun": 6, "litter": 0.45, "draw": 2, "stars": 1,
		"text": "Macht richtig satt, aber auch durstig."},
	"balloon": {"name": "Ballonstand", "cat": "shop", "w": 1, "d": 1, "h": 4.2, "cost": 600, "price": 6, "need": "balloon", "gain": 100, "fun": 18, "litter": 0.0, "draw": 3, "stars": 2,
		"text": "Ein Luftballon macht richtig glücklich."},
	# Deko
	"tree": {"name": "Apfelbaum", "cat": "deco", "w": 1, "d": 1, "h": 2.9, "cost": 40, "beauty": 5, "stars": 0},
	"pine": {"name": "Sternentanne", "cat": "deco", "w": 1, "d": 1, "h": 3.2, "cost": 45, "beauty": 5, "stars": 0},
	"flowers": {"name": "Blumenbeet", "cat": "deco", "w": 1, "d": 1, "h": 0.7, "cost": 35, "beauty": 6, "stars": 0},
	"bin": {"name": "Müllmonster", "cat": "deco", "w": 1, "d": 1, "h": 1.4, "cost": 40, "beauty": 1, "stars": 0},
	"bench": {"name": "Bunte Bank", "cat": "deco", "w": 1, "d": 1, "h": 1.0, "cost": 50, "beauty": 3, "stars": 0},
	"lamp": {"name": "Laterne", "cat": "deco", "w": 1, "d": 1, "h": 2.6, "cost": 50, "beauty": 4, "stars": 0},
	"hedge": {"name": "Heckenhase", "cat": "deco", "w": 1, "d": 1, "h": 2.4, "cost": 90, "beauty": 9, "stars": 1},
	"flag": {"name": "Wimpel", "cat": "deco", "w": 1, "d": 1, "h": 3.5, "cost": 45, "beauty": 4, "stars": 1},
	"mushroom": {"name": "Riesenpilz", "cat": "deco", "w": 1, "d": 1, "h": 2.1, "cost": 110, "beauty": 10, "stars": 2},
	"fountain": {"name": "Fischbrunnen", "cat": "deco", "w": 2, "d": 2, "h": 2.6, "cost": 320, "beauty": 20, "stars": 1},
	# Personal
	"cleaner": {"name": "Putzi", "cat": "staff", "cost": 200, "wage": 12, "stars": 0, "text": "Räumt Müll und Regenbogenflecken weg."},
	"mechanic": {"name": "Schraubi", "cat": "staff", "cost": 300, "wage": 16, "stars": 0, "text": "Hält die Fahrgeschäfte in Schuss."},
	"mascot": {"name": "Flausch", "cat": "staff", "cost": 250, "wage": 14, "stars": 1, "text": "Tanzt und macht wartende Besucher froh."},
}

const CATS := {
	"ride": {"name": "Fahrgeschäfte", "icon": "ride", "color": Color("ff6b8b")},
	"shop": {"name": "Buden", "icon": "burger", "color": Color("ffa53a")},
	"path": {"name": "Wege", "icon": "path", "color": Color("d9a05f")},
	"deco": {"name": "Deko", "icon": "deco", "color": Color("5cc46a")},
	"staff": {"name": "Helfer", "icon": "staff", "color": Color("4aa8f0")},
	"trash": {"name": "Abreißen", "icon": "trash", "color": Color("a78bd8")},
}

const PATH_COST := 5


static func item(id: String) -> Dictionary:
	return ITEMS[id]


static func ids(cat: String) -> Array:
	return ITEMS.keys().filter(func(k: String) -> bool: return ITEMS[k].cat == cat)


static func mesh(name: String) -> Mesh:
	return load("res://assets/meshes/%s.res" % name)


static func icon(name: String) -> Texture2D:
	return load("res://assets/icons/%s.png" % name)
