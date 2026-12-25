class_name Together
extends RefCounted
## Zusammen bauen im Park des Wirts. Gebaut wird immer beim Wirt: Der Helfer fragt an, der Wirt prüft, bezahlt aus
## seiner Kasse und stellt hin. Danach sehen es alle über denselben Abgleich, mit dem Gäste schon immer zuschauen (Meet).
## Es gehen nur Baunummern, Kacheln und Farben über die Leitung, keine Namen und keine freien Texte.

signal changed
signal wish(w: Dictionary)          ## ein Helfer möchte etwas Teures

enum { OK = 1, POOR, FULL, NO, BUSY }
const CATS := ["ride", "shop", "game", "hotel", "deco"]
const MOST := 300                  ## so viel darf ein Helfer bei einem Besuch hinstellen
const GOAL := 10                   ## so viele Sachen zusammen, dann gibt es etwas zu feiern
const EACH := 3                    ## und so viele davon mindestens von jeder Seite
const WHY := {POOR: "Dafür reicht das Geld in der Kasse noch nicht.", FULL: "Hier ist gerade etwas anderes hingekommen.", NO: "Der Parkchef möchte das lieber nicht.", BUSY: "Immer mit der Ruhe, eins nach dem anderen!"}

var meet: Meet
# beim Wirt
var helpers := {}                  ## Kennung -> {n, go, m, k}: gebaute Sachen, freie Anfragen, zuletzt gemeldete Kasse
var made := {}                     ## Building -> [Kennung, bezahlt]
var ways := {}                     ## Wegkachel -> Kennung
var wishes: Array = []             ## warten auf Ja oder Nein: {id, q, a, e, cost, t}
var own := 0
var party := false                 ## das gemeinsame Ziel ist schon gefeiert
# beim Helfer
var on := false                    ## darf hier gerade bauen
var total := 0
var mine := {}                     ## "x,y,art" -> true
var my_ways := {}
var _wait := {}                    ## Nummer -> {a, node, e, t}
var _new: Array[Building] = []     ## Baukasten-Bahnen, die der Wirt noch nicht kennt
var _q := 0
var _t := 0.0
var _odd := 0
var _away := 0.0
var _sum := ""


func _init(m: Meet) -> void:
	meet = m


func stop() -> void:
	helpers.clear()
	made.clear()
	ways.clear()
	wishes.clear()
	own = 0
	party = false
	if on:
		_off()
	changed.emit()


static func key(b: Building) -> String:
	return "%d,%d,%s" % [b.origin.x, b.origin.y, b.id]


## Wird hier gerade wirklich zu zweit gebaut?
func active() -> bool:
	return on or helpers.keys().any(func(id: String) -> bool: return Net.people.has(id))


func count() -> int:
	var n := own
	for id: String in helpers:
		n += int(helpers[id].n)
	return n if Meet.role == "wirt" else total


# --- Wirt ------------------------------------------------------------------------------------------------

func allow(id: String, yes: bool) -> void:
	if yes and not helpers.has(id):
		helpers[id] = {"n": made.values().filter(func(e: Array) -> bool: return e[0] == id).size(), "go": 12.0, "m": -1, "k": 0}
	elif not yes:
		helpers.erase(id)
		wishes = wishes.filter(func(w: Dictionary) -> bool: return w.id != id)
	tell(id, true)
	changed.emit()


## Dem Helfer sagen, was er darf und was in der Kasse ist.
func tell(id: String, all := false) -> void:
	if not helpers.has(id):
		Net.send({"k": "co", "to": id, "on": 0})
		return
	var h: Dictionary = helpers[id]
	var m := {"k": "co", "to": id, "on": 1, "m": Game.money, "f": int(Game.free_mode()), "n": count(), "s": Game.stars}
	if all or h.k != Game.stars:
		h.k = Game.stars
		m["l"] = Catalog.ITEMS.keys().filter(func(i: String) -> bool: return _kind(i) and Game.is_unlocked(i))
	h.m = Game.money
	Net.send(m)


static func _kind(id: String) -> bool:
	return Catalog.ITEMS.has(id) and Catalog.item(id).cat in CATS and not Catalog.item(id).has("fixed")


## Der Wirt hat selbst etwas hingestellt.
func built() -> void:
	if active() and Meet.role == "wirt":
		own += 1
		_cheer()


func _answer(id: String, q: int, res: int) -> void:
	Net.send({"k": "done", "to": id, "q": q, "r": res})


func request(id: String, m: Dictionary) -> void:
	if not helpers.has(id):
		return
	var h: Dictionary = helpers[id]
	var q := Share._n(m.get("q"), 0, 1 << 30)
	if h.go < 1.0:
		_answer(id, q, BUSY)
		return
	h.go -= 1.0
	var a := str(m.get("a", ""))
	if a == "full":
		_send_all(id)
		return
	var e: Array = m.e if m.get("e") is Array else []
	if a == "way":
		_way(id, q, e, Share._n(m.get("on"), 0, 1) == 1)
		return
	var cost := _price(id, a, e)
	if cost < 0:
		_answer(id, q, -cost)
	elif not Game.can_pay(cost):
		_answer(id, q, POOR)
	elif not Game.free_mode() and cost > 0 and (a == "up" or cost > maxi(1500, Game.money * 3 / 10)):
		if wishes.filter(func(w: Dictionary) -> bool: return w.id == id).size() >= 3:
			_answer(id, q, BUSY)
			return
		var w := {"id": id, "q": q, "a": a, "e": e, "cost": cost, "t": 90.0}
		wishes.push_back(w)
		_answer(id, q, 0)          # 0 heißt: Der Parkchef wird gefragt
		wish.emit(w)
		changed.emit()
	else:
		_do(id, q, a, e, cost)


func decide(w: Dictionary, yes: bool) -> void:
	if not w in wishes:
		return
	wishes.erase(w)
	if not yes:
		_answer(w.id, w.q, NO)
	else:
		var cost := _price(w.id, w.a, w.e)
		if cost < 0 or not Game.can_pay(cost):
			_answer(w.id, w.q, -cost if cost < 0 else POOR)
		else:
			_do(w.id, w.q, w.a, w.e, cost)
	changed.emit()


func _find(e: Array) -> Building:
	if e.size() < 3:
		return null
	var c := Vector2i(Share._n(e[0], 0, Park.N - 1), Share._n(e[1], 0, Park.N - 1))
	for b: Building in [meet.park.building_at(c), meet.park.street.get(c)]:
		if b and b.origin == c and b.id == str(e[2]):
			return b
	return null


func _by(id: String, b: Building) -> bool:
	return made.has(b) and made[b][0] == id


## Preis der Anfrage, oder minus der Grund, warum es nicht geht.
func _price(id: String, a: String, e: Array) -> int:
	var park := meet.park
	if a == "put":
		if e.size() < 4 or not _kind(str(e[0])) or not Game.is_unlocked(str(e[0])) or int(helpers[id].n) >= MOST:
			return -NO
		var item := str(e[0])
		var o := Vector2i(Share._n(e[1], 0, Park.N - 1), Share._n(e[2], 0, Park.N - 1))
		var r := Share._n(e[3], 0, 3)
		if park.can_place(item, o, r) != "":
			return -FULL
		return int(Catalog.item(item).cost) + (_rails(item, o, r, e[7]) if e.size() > 7 and e[7] is Array else 0)
	var b := _find(e)
	if b == null:
		return -FULL
	match a:
		"up":
			return b.upgrade_cost() if b.level < Catalog.MAX_LEVEL and b.works <= 0.0 and b.def.cat != "deco" else -FULL
		"del", "tint":
			return 0 if _by(id, b) else -NO
		"rail":
			if not _by(id, b) or not b is Coaster or (b as Coaster).editing or e.size() < 4 or not e[3] is Array:
				return -NO
			return maxi(0, _rails(b.id, b.origin, b.rot, e[3]) - (b as Coaster).paid)
	return -NO


static func _rails(item: String, o: Vector2i, r: int, pts: Array) -> int:
	if not Coaster.SKIN.has(Catalog.item(item).get("style", "")):
		return 0
	var c := []
	for q: Variant in pts.slice(0, BuildTools.MOST):
		if q is Array and q.size() == 4:
			c.push_back({"p": Vector3(Buddy._f(q[0], -150, 150), Buddy._f(q[1], 0, 60), Buddy._f(q[2], -150, 150)), "loop": Share._n(q[3], 0, 1) == 1})
	var st: String = Catalog.item(item).style
	var s := Building.rotated_size(Catalog.item(item), r)
	return int(CoasterTrack.new(st).build(Transform3D(Basis(Vector3.UP, r * PI * 0.5), Building.center_of(o, s)), c).length * float(Coaster.SKIN[st].meter))


func _do(id: String, q: int, a: String, e: Array, cost: int) -> void:
	var park := meet.park
	var b: Building = null if a == "put" else _find(e)
	match a:
		"put":
			# Stufe immer 1 und nie ein Name: freie Texte nimmt das Spiel nicht von anderen an
			var gate := Building.gate_of(Catalog.item(str(e[0])), Vector2i(Share._n(e[1], 0, Park.N - 1), Share._n(e[2], 0, Park.N - 1)), Share._n(e[3], 0, 3))
			var was := park.is_path(gate)
			b = Share.put(park, str(e[0]), [e[0], e[1], e[2], e[3], 1, e[5] if e.size() > 5 else 0, "", e[7] if e.size() > 7 else []])
			if b == null:
				_answer(id, q, FULL)
				return
			if b is Coaster and not _ready_track(b as Coaster):
				park.remove(b, false)
				if not was and park.is_path(gate):
					park.set_path(gate, false)
					park.paths_changed()
				_answer(id, q, FULL)
				return
			made[b] = [id, cost]
			helpers[id].n += 1
			Fx.burst(park, b.position, "dust", maxf(b.size.x, b.size.y) * 0.9)
			Sfx.at("place", b.position, 1.0, 1.6)
		"rail":
			var c := b as Coaster
			var old := c.points.duplicate(true)
			c.evacuate()
			Share._track(c, e[3])
			c.rebuild()
			if not _ready_track(c):
				c.points = old
				c.rebuild()
				_ready_track(c)
				_answer(id, q, FULL)
				return
			made[b][1] += cost
		"del":
			var back: int = made[b][1]
			made.erase(b)
			helpers[id].n = maxi(0, int(helpers[id].n) - 1)
			Fx.burst(park, b.position, "dust", 1.2)
			park.remove(b, false)
			_refund(back)
		"tint":
			b.set_hue(Share._n(e[3] if e.size() > 3 else 0, 0, 100) / 100.0)
		"up":
			if made.has(b):
				made[b][1] += cost
			Game.count_stat("upgrades")
			b.start_works()
	if cost > 0:
		Game.pay(cost)
	_answer(id, q, OK)
	meet.soon()
	_cheer()
	changed.emit()


## Baukasten-Bahn abnehmen: Strecke frei, Preis festhalten.
func _ready_track(c: Coaster) -> bool:
	c.finished_track = c.valid()
	if c.finished_track:
		c.paid += c.rest_price()
		c.price = int(round(Guest.fair_price(c)))
	meet.park.update_low(c)
	return c.finished_track


func _refund(n: int) -> void:
	Game.earn(n)
	Game.earned -= n


func _way(id: String, q: int, e: Array, lay: bool) -> void:
	var park := meet.park
	var bad := []
	var did := 0
	for i in mini(e.size() / 2, 90):
		var c := Vector2i(Share._n(e[i * 2], 0, Park.N - 1), Share._n(e[i * 2 + 1], 0, Park.N - 1))
		if lay and park.is_path(c):
			continue
		if lay and park.can_path(c) and Game.can_pay(Catalog.PATH_COST):
			Game.pay(Catalog.PATH_COST)
			park.set_path(c, true)
			ways[c] = id
			did += 1
		elif not lay and ways.get(c) == id and park.is_path(c):
			park.set_path(c, false)
			ways.erase(c)
			_refund(Catalog.PATH_COST)
			did += 1
		else:
			bad.append_array([c.x, c.y])
	if did > 0:
		park.paths_changed()
		meet.soon()
	Net.send({"k": "done", "to": id, "q": q, "r": OK if bad.is_empty() else FULL, "bad": bad})


## Alles wegräumen, was dieser Helfer gebaut hat. Die Münzen kommen zurück.
func clear(id: String) -> int:
	var park := meet.park
	var back := 0
	var n := 0
	for b: Variant in made.keys():
		if is_instance_valid(b) and made[b][0] == id:
			back += int(made[b][1])
			n += 1
			Fx.burst(park, b.position, "dust", 1.2)
			park.remove(b, false)
	for c: Vector2i in ways.keys():
		if ways[c] == id and park.is_path(c) and not park.street.has(c):
			park.set_path(c, false)
			back += Catalog.PATH_COST
			ways.erase(c)
	park.paths_changed()
	_tidy()
	if back > 0:
		_refund(back)
	meet.soon()
	return n


## Abgerissenes vergessen.
func _tidy() -> void:
	for b: Variant in made.keys():
		if not is_instance_valid(b) or b.is_queued_for_deletion():
			made.erase(b)


func things_of(id: String) -> int:
	_tidy()
	return made.values().filter(func(e: Array) -> bool: return e[0] == id).size() + int(ways.values().has(id))


func _cheer() -> void:
	var they := count() - own
	if not party and count() >= GOAL and own >= EACH and they >= EACH:
		party = true
		for id: String in helpers:
			Net.send({"k": "yay", "to": id})
		_yay()


func _yay() -> void:
	Fx.fireworks(meet.park, 6, meet.rig.focus)
	Sfx.ui("fanfare")
	meet.park.crowd.cheer_all()
	var got := Gifts.keep({"t": "coins", "id": "", "s": 0})
	Game.say.emit("Ihr seid ein tolles Bauteam! %d Sachen zusammen gebaut.%s" % [GOAL, " Dafür wartet zu Hause ein Sternenbeutel auf dich." if got and Meet.role == "gast" else " Schau in deine Geschenkkiste!" if got else ""])
	changed.emit()


func _send_all(id: String) -> void:
	var s := meet._state()
	meet.inside[id] = s
	var w := []
	for i in Park.N * Park.N:
		if s.w[i]:
			w.push_back(i)
	Net.send({"k": "full", "to": id, "b": s.b.values(), "w": w})


# --- Helfer ------------------------------------------------------------------------------------------------

func hear(m: Dictionary) -> void:
	match str(m.get("k", "")):
		"co":
			if Share._n(m.get("on"), 0, 1) == 0:
				if on:
					_off()
				return
			total = Share._n(m.get("n"), 0, 99999)
			if not on and not m.get("l") is Array:
				return             # die Liste, was man bauen darf, kommt gleich noch
			var ids: Array = Game.helper.get("ids", [])
			if m.get("l") is Array:
				ids = (m.l as Array).slice(0, 400).map(func(v: Variant) -> String: return str(v)).filter(_kind)
			Game.helper = {"money": Share._n(m.get("m"), -999999, 1 << 40), "free": Share._n(m.get("f"), 0, 1) == 1, "ids": ids, "stars": Share._n(m.get("s"), 0, 9999)}
			Game.money_changed.emit(Game.helper.money, 0)
			var first := not on
			on = true
			if first:
				Sfx.ui("star")
			changed.emit()
		"done":
			_done(m)
		"yay":
			if on and not party:
				party = true
				_yay()
		"full":
			_take_all(m)
		"sum":
			_check(str(m.get("s", "")))


func _off() -> void:
	meet.tools.set_tool(BuildTools.NONE)
	on = false
	Game.helper = {}
	for q: int in _wait.keys():
		_forget(q)
	for b in _new:
		if is_instance_valid(b):
			meet.park.remove(b, false)
	_new.clear()
	changed.emit()


func _ask(a: String, e: Array, more := {}) -> int:
	_q += 1
	var m := {"k": "do", "to": Net.host(), "q": _q, "a": a, "e": e}
	m.merge(more)
	Net.send(m)
	if a == "full":
		return _q                  # darauf kommt der ganze Stand statt einer Antwort
	_wait[_q] = {"a": a, "e": e, "node": null, "t": 0.0, "asked": false, "on": more.get("on", 1)}
	return _q


## Der Bauplan steht schon da, bis der Wirt zugestimmt hat.
func place(item: String, o: Vector2i, r: int) -> void:
	var g := Buddy.plan_of(meet.park, item, o, r, Color("9fe8ff"))
	meet.add_child(g)
	_wait[_ask("put", [item, o.x, o.y, r])].node = g


## Liegt dort schon ein eigener Bauplan?
func taken(item: String, o: Vector2i, r: int) -> bool:
	var a := Rect2i(o, Building.rotated_size(Catalog.item(item), r))
	for q: int in _wait:
		var n: Building = _wait[q].node
		if n and Rect2i(n.origin, n.size).intersects(a):
			return true
	return false


func start_track(b: Building) -> void:
	_new.push_back(b)


func is_new(b: Building) -> bool:
	return b in _new


func may_edit(b: Building) -> bool:
	return b in _new or mine.has(key(b))


## Baukasten geschlossen: fertige Strecken anmelden, angefangene wieder wegnehmen.
func end_track(c: Coaster, was: Array) -> void:
	var e := Share.one(c.to_dict(), c.id)
	if c in _new:
		if c.finished_track:
			_wait[_ask("put", e)]["track"] = c
			c.finished_track = false          # bis zum Ja des Parkchefs nur ein Bauplan
			c.mat.set_shader_parameter("ghost", 1.0)
			c.mat.set_shader_parameter("ghost_col", Color("9fe8ff"))
		else:
			_drop_new.call_deferred(c)
	elif c.finished_track and c.points != was:
		_wait[_ask("rail", [c.origin.x, c.origin.y, c.id, e[7] if e.size() > 7 else []])]["old"] = was


func _drop_new(c: Building) -> void:
	_new.erase(c)
	if is_instance_valid(c):
		var g := c.gate()
		meet.park.remove(c, false)
		if meet.park.is_path(g):
			_ask("full", [])       # der Weg vor dem Eingang war nur für diese Bahn


func lay(cells: Array, yes: bool) -> void:
	var e := []
	for c: Vector2i in cells:
		e.append_array([c.x, c.y])
		meet.park.set_path(c, yes)
		if yes:
			my_ways[c] = true
		else:
			my_ways.erase(c)
	if not e.is_empty():
		_ask("way", e, {"on": int(yes)})


func remove(b: Building) -> void:
	_ask("del", [b.origin.x, b.origin.y, b.id])


func tint(b: Building, h: float) -> void:
	b.set_hue(h)
	_ask("tint", [b.origin.x, b.origin.y, b.id, int(round(h * 100.0))])


func upgrade(b: Building) -> void:
	_ask("up", [b.origin.x, b.origin.y, b.id])


func _forget(q: int) -> void:
	if _wait.has(q):
		if _wait[q].node:
			_wait[q].node.queue_free()
		_wait.erase(q)


func _done(m: Dictionary) -> void:
	var q := Share._n(m.get("q"), 0, 1 << 30)
	if not _wait.has(q):
		return
	var w: Dictionary = _wait[q]
	var res := Share._n(m.get("r"), 0, BUSY)
	var park := meet.park
	if res == 0:
		w.asked = true
		Game.toast.emit("Das ist teuer! Der Parkchef wird gefragt …", "question")
		return
	if w.a == "way":
		_fix_way(w, m)
	elif res == OK:
		match w.a:
			"put":
				var b: Building = w.get("track")
				if b == null:
					b = Share.put(park, str(w.e[0]), w.e)
					if b:
						Fx.burst(park, b.position, "dust", maxf(b.size.x, b.size.y) * 0.9)
						Sfx.ui("place")
						if b.def.cat != "deco" and not park.connected(b):
							Game.toast.emit("Jetzt fehlt noch ein Weg bis zum Eingang.", "path")
				else:
					var c := b as Coaster
					c.mat.set_shader_parameter("ghost", 0.0)
					c.paid += c.rest_price()
					c.finished_track = true
					park.update_low(c)
					Sfx.ui("fanfare")
					Fx.burst(park, b.position + Vector3.UP * 5.0, "confetti")
					Game.say.emit("Wow, %d Meter %s! Tippe sie an und fahr gleich mal mit!" % [int(c.track.length), c.skin().word])
					_new.erase(b)
				mine["%d,%d,%s" % [int(w.e[1]), int(w.e[2]), w.e[0]]] = true
			"del":
				var b := _find(w.e)
				if b:
					Fx.burst(park, b.position, "dust", 1.2)
					park.remove(b, false)
				mine.erase("%d,%d,%s" % w.e.slice(0, 3))
			"up":
				Game.toast.emit("Der Umbau beginnt!", "hammer")
		if w.asked:
			Game.toast.emit("Der Parkchef hat Ja gesagt!", "ok")
	else:
		Sfx.ui("error")
		Game.toast.emit(WHY[res], "sad")
		if w.has("track"):
			_drop_new(w.track)
		elif w.has("old"):
			var c := _find(w.e) as Coaster
			if c:
				c.points = w.old
				c.rebuild()
				park.update_low(c)
	_forget(q)
	changed.emit()


func _fix_way(w: Dictionary, m: Dictionary) -> void:
	var bad: Array = m.bad if m.get("bad") is Array else w.e if Share._n(m.get("r"), 0, BUSY) != OK else []
	for i in mini(bad.size() / 2, 90):
		var c := Vector2i(Share._n(bad[i * 2], 0, Park.N - 1), Share._n(bad[i * 2 + 1], 0, Park.N - 1))
		if int(w.on) == 1:
			my_ways.erase(c)
			meet.park.set_path(c, false)
		elif meet.park.can_path(c):
			meet.park.set_path(c, true)
	if not bad.is_empty():
		meet.park.paths_changed()
		if int(w.on) == 1:
			Game.toast.emit("Ein Stück vom Weg ging hier nicht.", "path")


# --- Haben beide denselben Park? ------------------------------------------------------------------------------

func _mark(s: Dictionary) -> String:
	var k: Array = s.b.keys()
	k.sort()
	return "%d-%d" % [hash("|".join(k)), hash(s.w)]


## Ohne die Bahnen, an denen der Helfer gerade noch baut.
func _seen() -> Dictionary:
	var s := meet._state()
	for b in _new:
		if is_instance_valid(b):
			s.b.erase(key(b))
	return s


func _check(sum: String) -> void:
	if not _wait.is_empty() or not _new.is_empty() or meet.tools.tool == BuildTools.TRACK:
		return
	if _mark(_seen()) == sum:
		_odd = 0
	else:
		_odd += 1
		# einmal kann es am Laufweg der Nachrichten liegen, danach gibt es den ganzen Stand, aber nicht ständig
		if _odd == 2 or _odd > 2 and sum != _sum:
			_ask("full", [])
			_sum = sum


func _take_all(m: Dictionary) -> void:
	if not (m.get("b") is Array and m.get("w") is Array):
		return
	var here := _seen()
	var there := {}
	for e: Variant in (m.b as Array).slice(0, Share.MOST):
		if e is Array and e.size() >= 4:
			there["%d,%d,%s" % [Share._n(e[1], 0, Park.N - 1), Share._n(e[2], 0, Park.N - 1), str(e[0])]] = e
	var del := []
	var add := []
	for k: String in here.b:
		if not there.has(k):
			del.push_back([here.b[k][1], here.b[k][2], here.b[k][0]])
	for k: String in there:
		if not here.b.has(k) or here.b[k] != there[k]:
			add.push_back(there[k])
	var on_ := PackedByteArray()
	on_.resize(Park.N * Park.N)
	for v: Variant in m.w:
		on_[Share._n(v, 0, Park.N * Park.N - 1)] = 1
	var way := []
	for i in Park.N * Park.N:
		if on_[i] != here.w[i]:
			way.append_array([i, on_[i]])
	meet._rebuild({"del": del, "add": add, "way": way})


# --- Jedes Bild ---------------------------------------------------------------------------------------------------

func tick(dt: float) -> void:
	if Meet.role == "wirt":
		for id: String in helpers:
			helpers[id].go = minf(12.0, helpers[id].go + dt * 5.0)
		for w: Dictionary in wishes.duplicate():
			w.t -= dt
			if w.t <= 0.0 or not Net.people.has(w.id):
				decide(w, false)
		_t -= dt
		if _t <= 0.0 and active():
			_t = 3.0
			var sum := ""
			for id: String in helpers:
				if Net.people.has(id):
					if helpers[id].m != Game.money or helpers[id].k != Game.stars:
						tell(id)
					if sum == "":
						sum = _mark(meet._state())
					Net.send({"k": "sum", "to": id, "s": sum})
	elif on:
		_away = 0.0 if Net.host() != "" or Net.state in [Net.DIAL, Net.JOIN] else _away + dt
		if _away > 6.0:            # der Wirt ist wirklich weg, nicht nur kurz neu verbunden
			_off()
			return
		for q: int in _wait.keys():
			var w: Dictionary = _wait[q]
			w.t += dt
			if w.t > (100.0 if w.asked else 12.0):
				if w.a == "put" and not w.has("track"):
					Game.toast.emit("Dein Freund macht gerade eine Pause. Versuch es gleich noch einmal!", "clock")
				if w.has("track"):
					_drop_new(w.track)
				_forget(q)
