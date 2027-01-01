class_name Share
extends RefCounted
## Park als kurzer Code: nur was man sieht (Wege, Gebäude, Namen), kein Geld, kein Spielstand.
## Der Code steckt in der Adresse hinter #p= und läuft über keinen Server.

const HOME := "https://ercan1987.github.io/kunterpark/#p="
const MARK := "K1-"
const MOST := 1400                 ## so viele Gebäude nimmt ein fremder Park höchstens mit
const BIG := 600000


static func from_save(d: Dictionary) -> String:
	var p: Dictionary = d.park
	var way := []
	var w: Array = p.get("way", [])
	# Wege als Streifen: Zeile, Anfang, Länge
	var i := 0
	while i < w.size():
		var x := int(w[i])
		var y := int(w[i + 1])
		var n := 1
		while i + n * 2 < w.size() and int(w[i + n * 2]) == x + n and int(w[i + n * 2 + 1]) == y:
			n += 1
		way.append_array([y, x, n])
		i += n * 2
	var kinds := []
	var b := []
	for e: Dictionary in p.b:
		if not kinds.has(e.id):
			kinds.push_back(e.id)
		b.push_back(one(e, kinds.find(e.id)))
	var pet: Dictionary = d.get("pet", {})
	var o := {"n": d.get("name", ""), "i": d.get("isle", "home"), "l": int(p.get("land", 0)), "w": way, "k": kinds, "b": b, "o": _out(p.get("out", {})), "s": int(d.get("stars", 0)), "g": clampi(int(p.get("guests", 40)), 20, 160)}
	if pet.has("kind"):
		o["t"] = [pet.kind, pet.name, int(pet.get("care", 0))]
	if Net.mailing():
		o["m"] = Net.box()
	return encode(MARK, o)


static func encode(mark: String, o: Dictionary) -> String:
	var raw := JSON.stringify(o).to_utf8_buffer()
	return mark + str(raw.size()) + "-" + Marshalls.raw_to_base64(raw.compress(FileAccess.COMPRESSION_DEFLATE)).replace("+", ".").replace("/", "_").replace("=", "")


## Ein Gebäude in Kurzform: [Art, x, y, Drehung, Stufe, Farbe, Name, Strecke], hinten weggelassen, was normal ist.
static func one(e: Dictionary, kind: Variant) -> Array:
	var pts: Array = (e.get("pts", []) as Array).map(func(q: Array) -> Array: return [snappedf(q[0], 0.1), snappedf(q[1], 0.1), snappedf(q[2], 0.1), int(q[3])])
	if e.has("rooms"):                 # Zimmer von Spukvilla und Lachhaus stehen am Platz der Strecke
		pts = e.rooms
	if int(e.get("tall", 1)) > 1:      # höher gebaut: steht ebenfalls dort
		pts = [int(e.tall)]
	var more := [int(e.get("l", 1)), int(round(float(e.get("h", 0.0)) * 100.0)), str(e.get("n", "")), pts]
	var plain := [1, 0, "", []]
	while not more.is_empty() and more.back() == plain[more.size() - 1]:
		more.pop_back()
	return [kind, int(e.x), int(e.y), int(e.r)] + more


## Aus einem Code oder einem ganzen Link. Leer, wenn er nicht stimmt. Nichts daraus wird ungeprüft übernommen.
static func read(text: String) -> Dictionary:
	var d := decode(MARK, text)
	return d if d.get("w") is Array and d.get("b") is Array and d.get("k") is Array else {}


static func decode(mark: String, text: String) -> Dictionary:
	text = text.strip_edges().replace("\n", "").replace(" ", "")
	var at := text.find(mark)
	if at < 0:
		return {}
	var p := text.substr(at + mark.length()).split("-")
	if p.size() != 2 or not p[0].is_valid_int() or int(p[0]) < 10 or int(p[0]) > BIG or p[1].length() > BIG:
		return {}
	var s := p[1].replace(".", "+").replace("_", "/")
	var ok := RegEx.create_from_string("^[A-Za-z0-9+/]+$").search(s)
	if ok == null or s.length() % 4 == 1:
		return {}
	var raw := Marshalls.base64_to_raw(s + "=".repeat((4 - s.length() % 4) % 4))
	if raw.is_empty():
		return {}
	raw = raw.decompress(int(p[0]), FileAccess.COMPRESSION_DEFLATE)
	var j := JSON.new()
	if raw.is_empty() or j.parse(raw.get_string_from_utf8()) != OK or not j.data is Dictionary:
		return {}
	return j.data


static func _n(v: Variant, lo: int, hi: int) -> int:
	return clampi(int(v), lo, hi) if v is float or v is int else lo


static func name_of(d: Dictionary) -> String:
	var n := Saves.clean(str(d.get("n", "")))
	return n if n != "" else "Ein fremder Park"


static func isle_of(d: Dictionary) -> String:
	return str(d.get("i", "home")) if Isles.LIST.has(str(d.get("i", "home"))) else "home"


## Baut den fremden Park auf. Was nicht passt, wird ausgelassen.
static func build(park: Park, d: Dictionary) -> void:
	park.set_land(_n(d.get("l"), 0, Park.LANDS))
	park.world.set_land(park.land)
	if d.get("e") is Array:
		for e: Variant in (d.e as Array).slice(0, 5):
			park.outside.migrate(str(e))
	if d.get("o") is Array and (d.o as Array).size() > 0:
		var plots := {}
		var list := []
		var new_: bool = (d.o as Array).size() > 1 and d.o[1] is String     # ab Runde 20: eigenes Raster vor dem Tor
		for e: Variant in (d.o as Array).slice(2, 150) if new_ else []:
			if e is Array and e.size() == 6 and Outside.T.has(str(e[0])):
				list.push_back({"k": str(e[0]), "l": _n(e[1], 1, 3), "g": _n(e[2], 0, 1) == 1, "x": _n(e[3], 0, Outside.W), "y": _n(e[4], 0, Outside.H), "r": _n(e[5], 0, 3)})
		for e: Variant in (d.o as Array).slice(1, 10):
			if e is Array and e.size() == 4 and Outside.T.has(str(e[1])):
				plots[str(e[0])] = {"k": str(e[1]), "l": _n(e[2], 1, 3), "g": _n(e[3], 0, 1) == 1}
		var out := {"road": _n(d.o[0], 0, 3), "plots": plots, "list": list}
		if new_:
			out["map"] = str(d.o[1]).left(1200)
		park.outside.from_dict(out)
	var w: Array = d.w
	for i in mini(w.size() / 3, 4000):
		var o := Park.safe(w[i * 3 + 1], w[i * 3])
		for k in _n(w[i * 3 + 2], 0, Park.N):
			var c := Vector2i(o.x + k, o.y)
			if park.inside(c):
				park.path[Park.ix(c)] = 1
	park.paths_changed()
	Isles.old = true
	for e: Variant in (d.b as Array).slice(0, MOST):
		if not e is Array or e.size() < 4:
			continue
		var k := _n(e[0], 0, 100000)
		put(park, str(d.k[k]) if k < d.k.size() else "", e)
	Isles.old = false
	for b in park.buildings:
		if b is Coaster:
			var c := b as Coaster
			c.rebuild()
			if not c.valid():
				c.points = CoasterTrack.magic(c)
				c.rebuild()
			c.finished_track = c.valid()
			park.update_low(c)
	for t: String in ["cleaner", "cleaner", "cleaner", "mechanic", "mechanic", "mascot"]:
		park.staff.hire(t, true)
	Game.pet = {}
	var t: Variant = d.get("t")
	if t is Array and t.size() == 3 and Pet.KINDS.has(str(t[0])):
		Game.pet = {"kind": str(t[0]), "name": Saves.clean(str(t[1]), 14), "care": _n(t[2], 0, 999)}
	park.crowd.prefill(_n(d.get("g"), 20, 160))


static func grow(r: Ride, e: Array) -> void:
	var n := _n(e[0], 1, 3) if not e.is_empty() else 1
	if Tall.blocked(r, n) == "":
		r.set_tall(n)


## Ein einzelnes Gebäude aus fremder Hand hinstellen, wenn es dort wirklich passt.
static func put(park: Park, id: String, e: Array) -> Building:
	if e.size() < 4 or not Catalog.ITEMS.has(id) or Catalog.item(id).has("fixed") or not Catalog.item(id).cat in ["ride", "shop", "game", "deco", "hotel", "lab", "crew"]:
		return null
	var o := Park.safe(e[1], e[2])
	var r := _n(e[3], 0, 3)
	if park.can_place(id, o, r) != "" and not _over_path(park, id, o, r):
		return null
	var b := park.place(id, o, r, true)
	if e.size() > 5:
		b.set_hue(_n(e[5], 0, 100) / 100.0)
	if e.size() > 6 and e[6] is String:
		b.set_nick(Saves.clean(e[6]))
	if e.size() > 7 and e[7] is Array and b is Coaster:
		_track(b as Coaster, e[7])
		(b as Coaster).rebuild()
	if e.size() > 7 and e[7] is Array and not (e[7] as Array).is_empty() and b is PathRide and TrackExtra.fits(id):
		_track((b as PathRide).own_track(), e[7])
		(b as PathRide).extra.revive()
	if e.size() > 7 and b is Ride and Tall.fits(id) and e[7] is Array and (e[7] as Array).size() == 1:
		grow(b as Ride, e[7])
	if e.size() > 7 and b is HouseRide:
		(b as HouseRide).set_rooms(HouseRooms.clean((b as HouseRide).kind(), e[7]))
	var l := _n(e[4], 1, Catalog.MAX_LEVEL) if e.size() > 4 else 1
	if l > 1:
		b.set_level(l)
	return b


## Im fertigen Musterpark steht das Riesenrad ein Stück auf dem Weg. Das darf es auch im Besuch.
static func _over_path(park: Park, id: String, o: Vector2i, r: int) -> bool:
	var s := Building.rotated_size(Catalog.item(id), r)
	if Isles.forbids(id) != "":
		return false
	for y in s.y:
		for x in s.x:
			var c := o + Vector2i(x, y)
			if not park.inside(c) or park.building_at(c) != null:
				return false
	var g := Building.gate_of(Catalog.item(id), o, r)
	return park.inside(g) and park.building_at(g) == null


static func _out(d: Dictionary) -> Array:
	var a: Array = [int(d.get("road", 0)), str(d.get("map", ""))]
	for e: Dictionary in d.get("list", []):
		a.push_back([e.k, int(e.l), int(bool(e.g)), int(e.x), int(e.y), int(e.r)])
	return a


static func _track(c: Coaster, pts: Array) -> void:
	c.points = []
	for q: Variant in pts.slice(0, 80):
		if q is Array and q.size() == 4 and (q[0] is float or q[0] is int) and (q[1] is float or q[1] is int) and (q[2] is float or q[2] is int):
			c.points.push_back({"p": Vector3(clampf(q[0], -220, 220), clampf(q[1], 0, 60), clampf(q[2], -220, 220)), "loop": not c is TrackExtra and bool(int(q[3]) if q[3] is float or q[3] is int else 0)})
	if c is TrackExtra:
		TrackExtra.turned(c.points, pts)
