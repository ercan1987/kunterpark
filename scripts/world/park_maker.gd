class_name ParkMaker
extends RefCounted
## Würfelt einen fertigen Park zusammen: Land, Größe und eine Zahl zum Würfeln. Gleiche Zahl, gleicher Park.

const SIZES := ["Klein", "Mittel", "Groß", "Riesig", "Gigantisch", "Weltpark"]
const GUESTS := [80, 150, 260, 420, 700, 1100]
const RIDES := [9, 16, 24, 32, 44, 58]
const SHOPS := [14, 22, 32, 42, 60, 80]
const GAMES := [2, 4, 6, 8, 11, 14]
const WORLDS := [1, 2, 3, 4, 5, 6]
const STYLES := {"grid": "Straßen wie in einer Stadt", "ring": "Ein großer Rundweg", "snake": "Ein Weg in Schlangenlinien", "clover": "Viele kleine Runden"}
## Welche Themenwelten zu einem Land passen, die ersten kommen am ehesten
const FITS := {"home": ["room", "garden", "fairy", "pirate", "sea", "space", "jungle"], "desert": [], "snow": ["fairy", "room", "space"],
	"jungle": ["jungle", "garden", "pirate"], "cloud": ["fairy", "space", "room", "garden"], "deep": ["sea", "sea", "pirate", "fairy"], "dino": ["jungle", "garden"], "spuk": ["fairy", "garden", "room"], "xmas": ["room", "fairy", "room", "garden"]}
const DECO := {"home": ["flowers", "gnome", "picnic", "mill", "flag", "speaker", "planter", "dino", "pond", "trampoline"], "desert": ["flowers", "fountain", "planter", "palm", "flag", "torch", "picnic", "pond", "chest", "trampoline"], "snow": ["flowers", "planter", "snowman", "snowman", "cane", "planter", "gnome", "flag", "speaker", "trampoline"],
	"jungle": ["flowers", "bloom", "torch", "idol", "monkey", "planter", "fountain", "bamboo", "pond", "trampoline"],
	"cloud": ["flowers", "planter", "rainbow", "unicorn", "heart", "fountain", "planter", "flag", "speaker", "trampoline"],
	"deep": ["coral", "coral", "seaweed", "pearl", "krakel", "diver", "bubbler", "flowers", "planter", "fountain", "chest"],
	"dino": ["dino", "dino", "torch", "flowers", "planter", "bloom", "fountain", "pond", "palm", "chest", "trampoline"],
	"spuk": ["flowers", "gnome", "planter", "fountain", "mushroom", "flag", "speaker", "trampoline", "chest", "mill"],
	"xmas": ["cane", "cane", "snowman", "gnome", "planter", "flowers", "blocks", "spintop", "fountain", "flag", "speaker", "trampoline"]}
const TREES := {"home": ["tree", "pine", "mushroom", "hedge", "flowers"], "desert": ["palm", "pine", "tree", "flowers", "palm", "hedge", "bench"], "snow": ["pine", "tree", "pine", "snowman", "hedge", "cane"],
	"jungle": ["palm", "fern", "tree", "bamboo", "bloom", "hedge"], "cloud": ["tree", "pine", "flowers", "palm", "unicorn", "hedge", "heart", "rainbow"], "deep": ["seaweed", "tree", "palm", "flowers", "pine", "hedge", "coral", "pearl"], "dino": ["palm", "fern", "tree", "pine", "bloom", "mushroom", "hedge", "dino"], "spuk": ["tree", "pine", "palm", "flowers", "mushroom", "hedge", "tree"], "xmas": ["tree", "pine", "palm", "flowers", "mushroom", "hedge", "cane", "pine"]}

var park: Park
var size := 0
var style := ""
var themes: Array = []
var _ways: Array[Vector2i] = []
var _L := 0
var _R := 0
var _T := 0


func _init(p: Park) -> void:
	park = p


static func roll(isle := "home", s := 1) -> Dictionary:
	return {"isle": isle, "size": s, "seed": randi() % 900000 + 100000}


## Alles abräumen, damit neu gewürfelt werden kann.
static func clear(p: Park) -> void:
	for b in p.buildings.duplicate():
		p.remove(b, false)
	p.path.fill(0)
	p.low.clear()
	p.litter.clear()
	p._litter_dirty = true
	p.crowd.drop_all()
	while not p.staff.list.is_empty():
		p.staff.dismiss(p.staff.list[0])
	p.paths_changed()


func make(spec: Dictionary) -> void:
	size = clampi(int(spec.size), 0, Park.LANDS)
	seed(int(spec.seed) * 7 + size * 3 + Isles.LIST.find(Game.isle))
	Park.set_land(size)
	park.world.set_land(size)
	park.start_layout()
	_L = Park.area.position.x
	_R = Park.area.end.x - 1
	_T = Park.area.position.y
	_streets()
	_worlds()
	_rides()
	_shops()
	_deco()
	if Game.isle == "jungle":
		Isles.plant(park)
	_levels()
	_people()
	randomize()


# --- Wege ----------------------------------------------------------------------------------------

func _line(a: Vector2i, b: Vector2i, w := 1) -> void:
	var d := Vector2i(signi(b.x - a.x), signi(b.y - a.y))
	var side := Vector2i(absi(d.y), absi(d.x))
	var c := a
	for i in maxi(absi(b.x - a.x), absi(b.y - a.y)) + 1:
		for k in w:
			var q := c + side * k
			if Park.inside(q) and q.x > _L and q.x < _R and q.y > _T:
				park.path[Park.ix(q)] = 1
		c += d


func _frame(x0: int, y0: int, x1: int, y1: int, w := 1) -> void:
	_line(Vector2i(x0, y0), Vector2i(x1, y0), w)
	_line(Vector2i(x0, y1), Vector2i(x1, y1), w)
	_line(Vector2i(x0, y0), Vector2i(x0, y1), w)
	_line(Vector2i(x1, y0), Vector2i(x1, y1 + w - 1), w)


## Zeilen für Querstraßen, von unten nach oben. Dazwischen ist Platz für Bahnen.
func _rows(from: int) -> Array[int]:
	var o: Array[int] = [from]
	while o[-1] - 7 > _T + 5:
		o.push_back(o[-1] - randi_range(7, 10))
	if o[-1] < _T + 3:
		o[-1] = _T + 3
	return o


func _streets() -> void:
	style = STYLES.keys().pick_random()
	var rows := _rows(30)
	match style:
		"grid":
			for i in rows.size():
				_line(Vector2i(_L + randi_range(2, 6), rows[i]), Vector2i(_R - randi_range(2, 6), rows[i]), 2 if i % 2 == 0 else 1)
				if i == 0:
					continue
				_line(Vector2i(19, rows[i]), Vector2i(19, rows[i - 1]), 2)
				var x := _L + randi_range(6, 9)
				while x < _R - 5:
					if absi(x - 19) > 5 and randf() < 0.8:
						_line(Vector2i(x, rows[i]), Vector2i(x, rows[i - 1]))
					x += randi_range(9, 13)
		"ring":
			var inset := randi_range(3, 5)
			var bottom := 31
			var n := 0
			while _R - _L - inset * 2 > 8 and bottom - (_T + inset) > 7:
				_frame(_L + inset, _T + inset, _R - inset - 1, bottom, 2 if n == 0 else 1)
				inset += randi_range(9, 11)
				bottom -= randi_range(9, 11)
				n += 1
			_line(Vector2i(19, 31), Vector2i(19, _T + 5), 2)
			var mid := (31 + _T) / 2
			_line(Vector2i(_L + 4, mid), Vector2i(_R - 5, mid))
		"snake":
			var l := _L + randi_range(3, 5)
			var r := _R - randi_range(3, 5)
			var left := randf() < 0.5
			for i in rows.size():
				_line(Vector2i(l, rows[i]), Vector2i(r, rows[i]), 2)
				if i > 0:
					var x := l if left else r - 1
					_line(Vector2i(x, rows[i]), Vector2i(x, rows[i - 1] + 1), 2)
					# eine Abkürzung, damit niemand ewig laufen muss
					_short(rows[i], rows[i - 1], l, r, left)
					left = not left
		"clover":
			_line(Vector2i(19, 31), Vector2i(19, _T + 4), 2)
			var y := 31
			while y - 8 > _T + 3:
				var h := randi_range(9, 12)
				for s: int in [-1, 1]:
					var w := randi_range(11, (_R - _L) / 2 - 4)
					var x0 := 19 if s < 0 else 20
					_frame(mini(x0, x0 + s * w), maxi(_T + 3, y - h), maxi(x0, x0 + s * w), y)
					if w > 19:
						_line(Vector2i(x0 + s * (w / 2), maxi(_T + 3, y - h)), Vector2i(x0 + s * (w / 2), y))
				y -= h
	# Platz mit Brunnen, wo sich die Hauptwege treffen
	var py: int = rows[mini(1, rows.size() - 1)] if style in ["grid", "snake"] else 31 - randi_range(9, 12)
	for yy in range(py - 2, py + 4):
		for xx in range(17, 23):
			park.path[Park.ix(Vector2i(xx, yy))] = 1
	for yy in range(py, py + 2):
		for xx in [19, 20]:
			park.path[Park.ix(Vector2i(xx, yy))] = 0
	_line(Vector2i(19, 31), Vector2i(19, py + 3), 2)
	if park.can_place("fountain", Vector2i(19, py), 0) == "":
		park.place("fountain", Vector2i(19, py), 0, true)
	park.paths_changed()
	for i in Park.N * Park.N:
		if park.path[i]:
			var c := Park.at_ix(i)
			if c.y < 37 and not (c.y > 33 and absi(c.x * 2 - 39) < 6):
				_ways.push_back(c)


func _short(a: int, b: int, l: int, r: int, left: bool) -> void:
	var x := randi_range((l + r) / 2, r - 8) if left else randi_range(l + 8, (l + r) / 2)
	_line(Vector2i(x, a), Vector2i(x, b))


# --- Bauen ------------------------------------------------------------------------------------------------

func _free(o: Vector2i, s: Vector2i) -> bool:
	for y in s.y:
		for x in s.x:
			var c := o + Vector2i(x, y)
			if not Park.inside(c) or park.is_path(c) or park.building_at(c) != null or park.low.has(c):
				return false
	return true


## Stellt etwas an einen Weg. near: am liebsten in dieser Gegend.
func _put(id: String, near := Vector2.INF, tries := 260) -> Building:
	if not Catalog.ITEMS.has(id) or Isles.forbids(id) != "":
		return null
	var d := Catalog.item(id)
	var cells := _ways.duplicate()
	cells.shuffle()
	if near != Vector2.INF:
		cells = cells.filter(func(c: Vector2i) -> bool: return Vector2(c).distance_to(near) < 9.5)
	var turns := [0, 1, 2, 3]
	turns.shuffle()
	for c: Vector2i in cells.slice(0, tries):
		for r: int in turns:
			var o := c - Building.gate_of(d, Vector2i.ZERO, r)
			if _free(o, Building.rotated_size(d, r)) and Building.gate_of(d, o, r) == c and park.can_place(id, o, r) == "":
				return park.place(id, o, r, true)
	return null


func _worlds() -> void:
	var l: Array = FITS[Game.isle].duplicate()
	if l.is_empty():
		return   # das Land hat sein eigenes Kleid, keine fremden Welten
	var first: Variant = l.pop_front()
	l.shuffle()
	l.insert(0 if randf() < 0.35 else mini(l.size(), 2), first)
	var spots: Array[Vector2] = []
	for t: String in l:
		if themes.size() >= WORLDS[size]:
			break
		var id := "mark_" + t
		var cells := _ways.duplicate()
		cells.shuffle()
		for c: Vector2i in cells.slice(0, 300):
			var r := randi() % 4
			var o := c + [Vector2i(-2, 1), Vector2i(1, -2), Vector2i(-2, -4), Vector2i(-4, -2)][r] as Vector2i
			if _free(o, Vector2i(4, 4)) and o.y < 30 and spots.all(func(s: Vector2) -> bool: return s.distance_to(Vector2(o)) > 14.0) and park.can_place(id, o, 0) == "":
				park.place(id, o, 0, true)
				spots.push_back(Vector2(o))
				themes.push_back(t)
				# gleich ein paar Bahnen, Buden und Deko, die dazugehören
				var fits: Array = Themes.T[t].fits.duplicate()
				fits.shuffle()
				var mid := Vector2(o) + Vector2(2, 2)
				for id2: String in fits.filter(func(k: String) -> bool: return Catalog.item(k).cat == "ride" and not Catalog.item(k).has("style") and park.count(k) == 0).slice(0, 2):
					_put(id2, mid)
				for id2: String in fits.filter(func(k: String) -> bool: return Catalog.item(k).cat in ["shop", "game"]).slice(0, 2):
					_put(id2, mid)
				_scatter(Themes.T[t].deco, 14, mid)
				break


func _track(id: String) -> void:
	var c := _put(id, Vector2.INF, 500) as Coaster
	if c == null:
		return
	c.points = CoasterTrack.magic(c)
	c.rebuild()
	if not c.valid():
		park.remove(c, false)
		return
	c.finished_track = true
	park.update_low(c)


## Eine Achterbahn, am liebsten eine, die es nur in diesem Land gibt.
func _coaster() -> String:
	var own := CoasterTypes.T.keys().filter(func(k: String) -> bool: return CoasterTypes.T[k].land == Game.isle and park.count(k) == 0)
	return "coaster" if own.is_empty() else str(own.pick_random())


func _rides() -> void:
	_track(_coaster())
	if size > 0:
		_track(["mono", "river"].pick_random() if Game.isle != "snow" else "mono")
	if size > 1:
		_track("river" if park.count("river") == 0 and Game.isle != "snow" else "mono" if park.count("mono") == 0 else _coaster())
	for i in size - 2:
		_track([_coaster(), "mono"][i % 2])
	var l := Catalog.ids("ride").filter(func(k: String) -> bool: return not Catalog.item(k).has("style") and park.count(k) == 0 and Isles.forbids(k) == "")
	l.shuffle()
	# Große zuerst, sonst finden sie keinen Platz mehr
	l = l.slice(0, RIDES[size] + 6)
	l.sort_custom(func(a: String, b: String) -> bool: return int(Catalog.item(a).w) * int(Catalog.item(a).d) > int(Catalog.item(b).w) * int(Catalog.item(b).d))
	for k: String in l:
		if park.count_cat("ride") >= RIDES[size]:
			break
		_put(k)
	for i in 40:                       # die ganz großen Parks haben manches doppelt
		if l.is_empty() or park.count_cat("ride") >= RIDES[size]:
			break
		_put(l.pick_random())


func _shops() -> void:
	for i in [1, 2, 4, 6, 9, 12][size]:
		_put("toilet")
	for i in [0, 0, 2, 3, 4, 6][size]:
		_put(["drink", "slush", "cocoa"][i % 3])
	for k: String in ["drink", "ice", "burger", "firstaid", "info"] + (["atm", "hotel_tent", "drink"] if size > 0 else []) + (["hotel_shroom", "toilet"] if size > 1 else []) + (["hotel_castle", "slush"] if size > 2 else []) + (["drink", "burger", "firstaid", "atm", "ice", "drink"] if size > 3 else []) + (["drink", "slush", "firstaid", "hotel_shroom", "burger"] if size > 4 else []):
		_put(k)
	var g := Catalog.ids("game")
	g.shuffle()
	for k: String in g:
		if park.count_cat("game") >= GAMES[size]:
			break
		_put(k)
	var l := Catalog.ids("shop")
	for turn in 5:
		l.shuffle()
		for k: String in l:
			if park.count_cat("shop") >= SHOPS[size]:
				return
			if park.count(k) <= turn:
				_put(k)


func _scatter(kinds: Array, n: int, near := Vector2.INF) -> void:
	for i in n * 6:
		if n <= 0:
			return
		var c: Vector2i = _ways.pick_random() + Vector2i(randi_range(-3, 3), randi_range(-3, 3))
		if near != Vector2.INF:
			c = Vector2i(near) + Vector2i(randi_range(-7, 7), randi_range(-7, 7))
		var id: String = kinds[n % kinds.size()]
		if Park.inside(c) and park.can_place(id, c, 0) == "" and not _door(c):
			var r := randi() % 4
			for k in 4:
				if park.is_path(c + ([Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)][k] as Vector2i)):
					r = k
			park.place(id, c, r, true)
			n -= 1


## Steht das Feld direkt vor einem Eingang?
func _door(c: Vector2i) -> bool:
	return park.buildings.any(func(b: Building) -> bool: return b.def.cat != "deco" and b.gate() == c)


## Kleine Haine auf den freien Wiesen zwischen den Wegen
func _groves() -> void:
	var a := Park.area
	for i in [14, 24, 38, 56, 80, 110][size]:
		var mid := a.position + Vector2i(randi_range(2, a.size.x - 3), randi_range(2, a.size.y - 6))
		var kind: String = TREES[Game.isle].pick_random()
		for k in randi_range(3, 7):
			var c := mid + Vector2i(randi_range(-2, 2), randi_range(-2, 2))
			var id: String = kind if randf() < 0.7 else TREES[Game.isle].pick_random()
			if Park.inside(c) and park.can_place(id, c, 0) == "" and not _door(c):
				park.place(id, c, randi() % 4, true)


func _deco() -> void:
	# am Wegrand: Mülleimer, Bänke und Laternen in festem Abstand
	var i := 0
	var ways := _ways.duplicate()
	ways.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x * 3 + a.y * 5 < b.x * 3 + b.y * 5)
	for c: Vector2i in ways:
		i += 1
		if i % 6:
			continue
		for k in 4:
			var q: Vector2i = c + ([Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)][k] as Vector2i)
			var id: String = ["bin", "bench", "lamp", "bin", "flowers", "bench", "lantern" if Game.isle == "home" else "lamp"][(i / 6) % 7]
			if park.can_place(id, q, 0) == "" and not _door(q):
				park.place(id, q, (k + 2) % 4, true)
				break
	_groves()
	_scatter(TREES[Game.isle], [50, 80, 115, 150, 200, 260][size])
	_scatter(DECO.get(Game.isle, DECO.home), [16, 26, 38, 50, 66, 84][size])


func _levels() -> void:
	for b in park.buildings:
		if b.def.cat in ["ride", "shop"] and randf() < 0.3:
			b.set_level(3 if randf() < 0.35 else 2)
		if b is Ride:
			b.price = int(round(Guest.fair_price(b as Ride)))


func _people() -> void:
	for t: String in ["cleaner", "cleaner", "mechanic", "mascot"] + ["cleaner", "mechanic", "guard"].slice(0, size * 3) + (["cleaner", "cleaner", "mechanic", "mascot"] if size > 1 else []) + (["cleaner", "cleaner", "mechanic", "guard"] if size > 2 else []) + (["cleaner", "cleaner", "cleaner", "mechanic", "mechanic", "mascot", "guard"] if size > 3 else []) + (["cleaner", "cleaner", "cleaner", "cleaner", "mechanic", "mechanic", "mechanic", "mascot", "guard"] if size > 4 else []):
		park.staff.hire(t, true)


## Was drin ist, für die Vorschau
func summary() -> Array:
	return [park.count_cat("ride"), park.count_cat("shop"), park.count_cat("game"), park.count_hotels(), themes.map(func(t: String) -> String: return Themes.T[t].name)]
