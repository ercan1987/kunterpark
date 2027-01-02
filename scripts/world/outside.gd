class_name Outside
extends Node3D
## Alles vor dem Tor. Ein eigenes Raster aus 4 m großen Feldern: Hier malt man Straßen und Gehwege und
## stellt Parkplätze, Haltestellen, Häfen und Schmuck frei auf. Autos und Leute suchen ihren Weg selbst.

signal changed

const C := 4.0                     ## Feldgröße
const W := 30
const H := 10
const X0 := -60.0                  ## linke obere Ecke des Rasters
const Z0 := 46.0
const WALK := 44.6                 ## Weg vor dem Zaun
const ENTRY := Vector2i(29, 5)     ## hier kommt die Brücke an
const ROAD := 68.0                 ## Mitte der Brücke
const FAR := 178.0                 ## Tunnel am Festland
const SHORE := 8                   ## Hafen, Hangar und Bahnhof stehen in den letzten zwei Reihen
const DRY := 4.5                   ## so weit muss alles vom Wasser weg sein
const LANE := 0.95                 ## Abstand der Fahrspur von der Mitte
enum { GRASS, PATH, STREET }
const PAINT := {"street": STREET, "walk": PATH, "clear": GRASS}
const GROUPS := {"way": "Anreise", "deco": "Schmuck"}
const T := {
	"road": {"stars": 3, "names": ["Landstraße", "Schnellstraße", "Autobahn"], "cost": [2500, 11000, 38000], "draw": [2, 5, 10], "icon": "path",
		"text": "Eine Brücke zum Festland. Ohne Straße kommen keine Autos und keine Busse."},
	"street": {"stars": 3, "names": ["Straße malen"], "cost": [90], "draw": [0], "text": "Male Straßen, Kurven, Kreuzungen und Kreisel. Autos finden den Weg selbst."},
	"walk": {"stars": 3, "names": ["Gehweg malen"], "cost": [WALK_COST], "draw": [0], "text": "Ohne Gehweg findet niemand zum Tor. Kreuzt er eine Straße, gibt es Zebrastreifen."},
	"clear": {"stars": 3, "names": ["Wegwischen"], "cost": [0], "draw": [0], "text": "Macht aus Straßen und Gehwegen wieder Wiese."},
	"park": {"stars": 3, "names": ["Parkplatz", "Parkdeck", "Parkhaus"], "cost": [3000, 13000, 42000], "draw": [8, 15, 24], "h": [3.0, 4.6, 6.8], "icon": "ticket",
		"text": "Familien kommen mit dem eigenen Auto. Mit Schranke kostet das Parken Geld."},
	"bus": {"stars": 5, "names": ["Bushaltestelle", "Doppelhaltestelle", "Busbahnhof"], "cost": [4000, 15000, 48000], "draw": [9, 16, 25], "cap": [8, 14, 22], "h": [3.0, 4.2, 4.6], "icon": "bus",
		"text": "Der Bus bringt alle paar Sekunden eine ganze Gruppe."},
	"harbor": {"stars": 7, "names": ["Bootssteg", "Hafen", "Kreuzfahrthafen"], "cost": [5000, 19000, 62000], "draw": [9, 17, 28], "cap": [8, 15, 28], "h": [3.0, 7.4, 6.6], "icon": "ship",
		"text": "Segelboote, Fähren oder ein Traumschiff legen an."},
	"hangar": {"stars": 11, "names": ["Hangar", "Doppelhangar", "Flughafen"], "cost": [9000, 27000, 82000], "draw": [11, 18, 30], "cap": [7, 12, 20], "h": [3.6, 3.8, 8.0], "icon": "globe",
		"text": "Wasserflugzeuge landen auf dem Meer und rollen bis zur Tür."},
	"station": {"stars": 14, "names": ["Bahnhof", "Großer Bahnhof", "Hauptbahnhof"], "cost": [14000, 34000, 95000], "draw": [15, 23, 36], "cap": [12, 18, 28], "h": [4.4, 4.4, 6.6], "icon": "ride",
		"text": "Eine Raupe saust auf der Schiene übers Meer."},
	"bed": {"deco": true, "size": Vector2i(1, 1), "stars": 3, "names": ["Blumenbeet"], "cost": [120], "draw": [0.3], "h": [0.8], "pic": "flowers", "text": "Bunte Blumen für die Einfahrt. Passt auch in die Mitte vom Kreisel."},
	"trees": {"deco": true, "size": Vector2i(1, 1), "stars": 3, "names": ["Baumgruppe"], "cost": [160], "draw": [0.3], "h": [3.4], "pic": "tree", "text": "Drei Bäume spenden Schatten."},
	"lights": {"deco": true, "size": Vector2i(1, 1), "stars": 3, "names": ["Laternen"], "cost": [140], "draw": [0.3], "h": [2.6], "pic": "lamp", "text": "Damit abends alle den Weg finden."},
	"flags": {"deco": true, "size": Vector2i(1, 1), "stars": 4, "names": ["Fahnenreihe"], "cost": [180], "draw": [0.4], "h": [3.5], "pic": "flag", "text": "Bunte Fahnen winken den Gästen zu."},
	"statue": {"deco": true, "size": Vector2i(1, 1), "stars": 6, "names": ["Theo-Statue"], "cost": [1500], "draw": [1.5], "h": [3.6], "pic": "theo", "text": "Theo steht auf einem Sockel und grüßt alle."},
	"fountain": {"deco": true, "size": Vector2i(2, 2), "stars": 5, "names": ["Großer Brunnen"], "cost": [1200], "draw": [1.5], "h": [4.4], "pic": "fountain", "text": "Ein großer Brunnen für den Vorplatz."},
	"letters": {"deco": true, "size": Vector2i(3, 1), "stars": 7, "names": ["Riesen-Parkname"], "cost": [2600], "draw": [3.0], "h": [2.4], "pic": "letters", "text": "Dein Parkname in riesigen Buchstaben. Ein tolles Fotomotiv!"},
}
const WORKS := [14.0, 40.0, 75.0]  ## Bauzeit je Stufe
const GATE_COST := 1200
const WALK_COST := 60               ## ein Feld Gehweg
const SEAT := 10                   ## Autos je Etage

class Site:
	var plot := ""
	var kind := ""
	var level := 1
	var works := 0.0
	var works_all := 1.0
	var gate := false               ## Schranke
	var fee := 5
	var node: Node3D
	var box: Node3D                 ## Wärterhäuschen
	var bar: Node3D
	var bar_up := 0.0
	var car: Node3D                 ## Bus, Boot, Flugzeug oder Bahn
	var prop: Node3D
	var t := 0.0
	var down := false
	var full := 0                   ## Leute heute gebracht
	var slots: Array = []           ## Parkplätze: Auto oder null
	var board: Label3D
	var rail: Array = []
	var cell := Vector2i.ZERO       ## linkes oberes Feld
	var rot := 0                    ## Vierteldrehungen, 0 schaut nach Süden
	var lone := false               ## keine Straße vor der Einfahrt
	var cut := false                ## kein Gehweg bis zum Tor
	var warn: Label3D
	var ride := {}                  ## Bus auf der Straße: {node, path, stage, t, v}

	func deco() -> bool:
		return T[kind].has("deco")

	func size() -> Vector2i:
		return Outside.foot(kind, rot)

	func xf() -> Transform3D:
		return Outside.frame(kind, cell, rot)

	func pos() -> Vector3:
		return xf().origin

	func open() -> bool:
		return works <= 0.0

	func cap() -> int:
		return int(T[kind].get("cap", [0, 0, 0])[level - 1])


var park: Park
var world: World
var road := 0
var road_works := 0.0
var road_all := 1.0
var sites := {}                    ## Bauplatz -> Site
var cars: Array = []               ## {v, site, slot, stage, path, node, n, back, t}
var brought := 0                   ## heute vor dem Tor angekommen
var ground := PackedByteArray()    ## je Feld GRASS, PATH oder STREET
var linked := {}                   ## Straßenfelder, die von der Brücke aus erreichbar sind
var _steps := PackedFloat32Array() ## Fußweg bis zum Tor
var paved := {}                    ## Gehwege und Zebrastreifen, die mit dem Tor verbunden sind
var _tell_t := 0.0                 ## wann Theo das nächste Mal an den Gehweg erinnert
var rings: Array[Vector2i] = []    ## Mitten der Kreisel
var _taken := {}                   ## Feld -> Bauplatz
var _img: Image
var _tex: ImageTexture
var _swept: ShaderMaterial          ## geräumter Schnee
var _road_nodes: Array[Node3D] = []
var _car_t := 6.0
var _parked: Array[MultiMesh] = []
var _parked_dirty := true
var _board: Label3D
var _car_id := 1
var _site_id := 1
var _walkers: Array = []           ## Leute vor dem Tor, für bremsende Autos
var _look_t := 0.0
static var _dry := PackedFloat32Array()


func setup(p: Park) -> void:
	park = p
	world = p.world
	_swept = world.toy.duplicate()
	_swept.set_shader_parameter("swept", 0.85)
	for v in 3:
		_parked.push_back(world.multi(Catalog.mesh("out_car%d" % v), []).multimesh)
	ground.resize(W * H)
	for y in H:
		for x in W:
			if fixed(Vector2i(x, y)):
				ground[y * W + x] = PATH
	_img = Image.create(W, H, false, Image.FORMAT_RGBA8)
	_tex = ImageTexture.create_from_image(_img)
	world.ground_mat.set_shader_parameter("fore", _tex)
	var shore := world.prop("out_tunnel", Vector3(FAR, 0, ROAD))
	if COAST.has(Game.isle):
		shore.mesh = _recolor(shore.mesh, COAST[Game.isle])
	_net()


## Das Festland mit dem Tunnel trägt die Farben des Landes, nicht überall grüne Wiese
const COAST := {"desert": [Color("dfae68"), Color("a8a24a")], "snow": [Color("e4f0fa"), Color("7fa6bf")], "jungle": [Color("3f7a35"), Color("2c5c2c")], "cloud": [Color("f3dcf2"), Color("c9b4ee")], "deep": [Color("6f86c8"), Color("d47aa8")],
	"dino": [Color("b0683c"), Color("6f8a34")], "spuk": [Color("8a62b4"), Color("d9742c")], "xmas": [Color("f4ebe6"), Color("3c8a5c")]}

static func _recolor(m: Mesh, to: Array) -> Mesh:
	var a := m.surface_get_arrays(0)
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	for i in c.size():
		var q := c[i]
		if q.g > q.r * 1.04 and q.g > q.b * 1.2:                    # Wiese und Büsche, nicht Strand und Tunnel
			var t: Color = to[1] if q.v < 0.52 else to[0]
			var l := clampf(q.v / (0.42 if q.v < 0.52 else 0.68), 0.7, 1.15)
			c[i] = Color(minf(1.0, t.r * l), minf(1.0, t.g * l), minf(1.0, t.b * l), q.a)
	a[Mesh.ARRAY_COLOR] = c
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return o


# --- Raster -----------------------------------------------------------------------------------------------

static func on(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < W and c.y < H


static func center(c: Vector2i) -> Vector3:
	return Vector3(X0 + (c.x + 0.5) * C, 0, Z0 + (c.y + 0.5) * C)


static func field(p: Vector3) -> Vector2i:
	return Vector2i(floori((p.x - X0) / C), floori((p.z - Z0) / C))


## Der Platz vor der Kasse und die Allee zum Steg bleiben immer Gehweg.
static func fixed(c: Vector2i) -> bool:
	return c.x in [14, 15] or c.y < 2 and c.x in [13, 16]


static func plaza(c: Vector2i) -> bool:
	return c.y < 2 and c.x >= 13 and c.x <= 16


## Abstand zum Wasser. Gerechnet wird mit der jetzigen Insel und allen größeren, damit beim Wachsen nichts nass wird.
## every: auch mit den kleineren, für alles, was am Ufer steht.
static func dry(c: Vector2i, every := false) -> float:
	if _dry.is_empty():
		_dry.resize(W * H * (Park.LANDS + 1))
		for y in H:
			for x in W:
				var e := INF
				var q := center(Vector2i(x, y))
				for l: int in range(Park.LANDS, -1, -1):
					e = minf(e, Island.edge(q.x, q.z, Island.shape(l)))
					_dry[(l * H + y) * W + x] = e
	return _dry[((0 if every else Park.land) * H + c.y) * W + c.x] if on(c) else -9.0


static func shore(kind: String) -> bool:
	return kind in ["harbor", "hangar", "station"]


static func foot(kind: String, r: int) -> Vector2i:
	var z: Vector2i = T[kind].get("size", Vector2i(2, 2))
	return z if r % 2 == 0 else Vector2i(z.y, z.x)


static func frame(kind: String, c: Vector2i, r: int) -> Transform3D:
	var z := foot(kind, r)
	return Transform3D(Basis(Vector3.UP, r * PI * 0.5), Vector3(X0 + (c.x + z.x * 0.5) * C, 0, Z0 + (c.y + z.y * 0.5) * C))


func at(c: Vector2i) -> int:
	return ground[c.y * W + c.x] if on(c) else GRASS


func spot(plot: String) -> Vector3:
	return (sites[plot] as Site).pos() if sites.has(plot) else Vector3(20, 0, ROAD)


func site_at(c: Vector2i) -> Site:
	return sites.get(_taken.get(c, ""))


## Darf hier gebaut werden? skip: dieser Bau zählt nicht mit (er wird gerade versetzt).
func fits(kind: String, c: Vector2i, r: int, skip: Site = null) -> bool:
	var z := foot(kind, r)
	if shore(kind) and (c.y != SHORE or r != 0 or c.x + z.x > 13):
		return false
	for y in z.y:
		for x in z.x:
			var q := c + Vector2i(x, y)
			if not on(q) or fixed(q) or at(q) != GRASS or (dry(q, true) < 4.5 if shore(kind) else dry(q) < DRY):
				return false
			var o := site_at(q)
			if o and o != skip:
				return false
	return true


func can_paint(c: Vector2i, what: int) -> bool:
	if not on(c) or plaza(c) or site_at(c) != null or dry(c) < DRY or c == ENTRY:
		return false
	if what == GRASS and fixed(c):
		return at(c) == STREET       # Straße über der Allee darf wieder weg
	return at(c) != what


## Warum geht es hier nicht? Leer, wenn schon alles so ist, wie man es malt.
func why_paint(c: Vector2i, what: int) -> String:
	var s := site_at(c)
	if not on(c):
		return "So weit draußen kann man nichts mehr malen. Bleib auf den Feldern mit den weißen Linien!"
	if s:
		return Loc.f("Hier steht schon etwas: %s. Versetze es zuerst.", T[s.kind].names[s.level - 1])
	if plaza(c) or c == ENTRY:
		return "Hier kommen alle Gäste an. Das bleibt so."
	if dry(c) < DRY:
		return "Hier ist es zu nah am Wasser."
	return ""


## Straße, Gehweg oder Wiese auf ein Feld malen.
func paint(c: Vector2i, what: int) -> bool:
	if not can_paint(c, what):
		return false
	ground[c.y * W + c.x] = PATH if what == GRASS and fixed(c) else what
	return true


## Nach dem Malen und Bauen: Karte, Straßennetz und Fußwege neu.
func _net() -> void:
	_taken.clear()
	for s: Site in sites.values():
		for y in s.size().y:
			for x in s.size().x:
				_taken[s.cell + Vector2i(x, y)] = s.plot
	if road > 0:
		ground[ENTRY.y * W + ENTRY.x] = STREET
	for y in H:
		for x in W:
			var g := ground[y * W + x]
			_img.set_pixel(x, y, Color(1.0 if g == STREET else 0.0, 1.0 if g == PATH or g == STREET and DIRS.any(func(d: Vector2i) -> bool: return at(Vector2i(x, y) + d) == PATH) else 0.0, 0.0, 1.0 if dry(Vector2i(x, y)) >= DRY else 0.0))
	rings.clear()
	for y in range(1, H - 1):
		for x in range(1, W - 1):
			var m := Vector2i(x, y)
			if at(m) == STREET or rings.size() >= 8:
				continue
			var round_ := true
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if (dx != 0 or dy != 0) and at(m + Vector2i(dx, dy)) != STREET:
						round_ = false
			if round_ and not rings.any(func(o: Vector2i) -> bool: return absi(o.x - m.x) < 3 and absi(o.y - m.y) < 3):
				rings.push_back(m)
	# Ecken und Seiten der Kreisel, an denen außen keine Straße liegt, bleiben rund
	for m in rings:
		var round_ := {}
		for d: Vector2i in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
			round_[d] = at(m + d + Vector2i(d.x, 0)) != STREET and at(m + d + Vector2i(0, d.y)) != STREET
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var side := Vector2i(d.y, d.x)
			round_[d] = round_[d + side] and round_[d - side] and at(m + d * 2) != STREET and m + d * 2 != ENTRY + Vector2i(1, 0)
		for d: Vector2i in round_:
			if round_[d]:
				_img.set_pixel(m.x + d.x, m.y + d.y, Color(1, _img.get_pixel(m.x + d.x, m.y + d.y).g, 1, 1 if dry(m + d) >= DRY else 0))
	_tex.update(_img)
	var mids := PackedVector2Array()
	for i in 8:
		mids.push_back(Vector2(center(rings[i]).x, center(rings[i]).z) if i < rings.size() else Vector2(-900, -900))
	world.ground_mat.set_shader_parameter("rings", mids)
	linked.clear()
	if road > 0:
		linked[ENTRY] = true
		var todo: Array[Vector2i] = [ENTRY]
		while not todo.is_empty():
			var c: Vector2i = todo.pop_back()
			for d: Vector2i in DIRS:
				if at(c + d) == STREET and not linked.has(c + d):
					linked[c + d] = true
					todo.push_back(c + d)
	# Fußwege: Gehweg ist am schnellsten, Straße nur im Notfall, Zebrastreifen gern
	_steps.resize(W * H)
	_steps.fill(INF)
	var open: Array[Vector2i] = []
	for c: Vector2i in [Vector2i(14, 0), Vector2i(15, 0)]:
		_steps[c.y * W + c.x] = 0.0
		open.push_back(c)
	while not open.is_empty():
		var c: Vector2i = open.pop_front()
		for d: Vector2i in DIRS:
			var q := c + d
			if not on(q) or dry(q) < 3.0:
				continue
			var o := site_at(q)
			if o and not o.kind in ["bed", "flags", "lights"]:
				continue
			var n := _steps[c.y * W + c.x] + (1.0 if at(q) == PATH else 9.0 if at(q) == GRASS else 1.4 if zebra(q) else 20.0)
			if n < _steps[q.y * W + q.x] - 0.001:
				_steps[q.y * W + q.x] = n
				open.push_back(q)
	paved.clear()
	var walk: Array[Vector2i] = [Vector2i(14, 0), Vector2i(15, 0)]
	for c: Vector2i in walk:
		paved[c] = true
	while not walk.is_empty():
		var c: Vector2i = walk.pop_back()
		for d: Vector2i in DIRS:
			var q := c + d
			if not paved.has(q) and (at(q) == PATH or zebra(q)) and on(q):
				paved[q] = true
				walk.push_back(q)
	for s: Site in sites.values():
		s.lone = s.kind in ["park", "bus"] and _door(s).x < 0
		s.cut = not s.deco() and not _doors(s).any(func(c: Vector2i) -> bool: return paved.has(c))
		_warn(s)


func _warn(s: Site) -> void:
	if s.warn:
		s.warn.visible = (s.lone or s.cut) and s.works <= 0.0
		s.warn.text = "Straße fehlt!" if s.lone else "Gehweg fehlt!"


## Felder vor den Ausgängen eines Baus.
func _doors(s: Site) -> Array:
	return DOORS.get(s.kind, []).map(func(d: Vector3) -> Vector2i: return field(s.xf() * d)).filter(func(c: Vector2i) -> bool: return site_at(c) != s)


## Kürzester Gehweg vom Bau zum schon verbundenen Netz: die Felder, die noch fehlen. Straßen werden gerade überquert.
func pave_plan(s: Site) -> Array[Vector2i]:
	var cost := {}
	var from := {}
	var open: Array[Vector2i] = []
	for c: Vector2i in _doors(s):
		if on(c) and at(c) != STREET and (at(c) == PATH or can_paint(c, PATH)):
			cost[c] = 0.0 if at(c) == PATH else 1.0
			open.push_back(c)
	var goal := Vector2i(-1, -1)
	while not open.is_empty():
		var c := open[0]
		for k in open:
			if cost[k] < cost[c]:
				c = k
		open.erase(c)
		if paved.has(c):
			goal = c
			break
		for d: Vector2i in DIRS:
			var q := c + d
			if not on(q) or at(c) == STREET and d != c - (from[c] as Vector2i):
				continue
			var n: float = cost[c]
			if at(q) == PATH or paved.has(q):
				n += 0.1
			elif at(q) == STREET:
				n += 1.5
			elif can_paint(q, PATH):
				n += 1.0
			else:
				continue
			if n < float(cost.get(q, INF)) - 0.001:
				cost[q] = n
				from[q] = c
				if not q in open:
					open.push_back(q)
	var r: Array[Vector2i] = []
	if goal.x < 0:
		return r
	var c := goal
	while true:
		if at(c) == GRASS:
			r.push_front(c)
		if not from.has(c):
			break
		c = from[c]
	return r


## Legt den Gehweg. Gibt zurück, ob der Bau danach verbunden ist.
func pave(s: Site, free := false) -> bool:
	var l := pave_plan(s)
	if not free and not l.is_empty():
		Game.pay(l.size() * WALK_COST)
	for c in l:
		paint(c, PATH)
	_net()
	changed.emit()
	return not s.cut


## Findet man von hier zum Tor? Für Leute, die herumirren.
func finds(plot: String) -> bool:
	return not sites.has(plot) or not (sites[plot] as Site).cut


## Weg vom Bau zum Tor, sobald es einen gibt.
func way_from(p: Vector3) -> Array:
	return _to_gate(p)


const DIRS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]


func zebra(c: Vector2i) -> bool:
	return at(c) == STREET and (at(c + Vector2i.LEFT) == PATH and at(c + Vector2i.RIGHT) == PATH or at(c + Vector2i.UP) == PATH and at(c + Vector2i.DOWN) == PATH)


## Straßenfeld vor der Einfahrt, x < 0: keins.
func _door(s: Site) -> Vector2i:
	var best := Vector2i(-1, -1)
	for x: float in [-2.0, 2.0]:
		var c := field(s.xf() * Vector3(x, 0, 6.0))
		if linked.has(c) and (best.x < 0 or absi(c.x - ENTRY.x) + absi(c.y - ENTRY.y) < absi(best.x - ENTRY.x) + absi(best.y - ENTRY.y)):
			best = c
	return best


## Straßenfelder von a nach b. not_first: dorthin nicht als Erstes, damit niemand auf der Stelle wendet.
func _route(a: Vector2i, b: Vector2i, not_first := Vector2i(-9, -9)) -> Array[Vector2i]:
	var from := {a: a}
	var todo: Array[Vector2i] = [a]
	while not todo.is_empty() and not from.has(b):
		var c: Vector2i = todo.pop_front()
		for d: Vector2i in DIRS:
			var q := c + d
			if linked.has(q) and not from.has(q) and not (c == a and q == not_first) and not _wrong(c, q):
				from[q] = c
				todo.push_back(q)
	var r: Array[Vector2i] = []
	if not from.has(b):
		return r if not_first.x < -5 else _route(a, b)
	var c := b
	while c != a:
		r.push_front(c)
		c = from[c]
	r.push_front(a)
	return r


## Weg für den Bus, mit Fahrtrichtung am Anfang (din) und am Ende (dout). Gewendet wird im Kreisel oder um den Block,
## sonst am Ende einer Sackgasse. Mitten auf der Straße nur, wenn es gar nicht anders geht.
func _loop(a: Vector2i, din: Vector2i, b: Vector2i, dout: Vector2i) -> Array[Vector2i]:
	var first := Vector4i(a.x, a.y, din.x, din.y)
	var cost := {first: 0}
	var from := {}
	var todo := {0: [first]}
	var goal := first
	var least := 9999
	var n := 0
	while n < least and not todo.is_empty():
		for k: Vector4i in todo.get(n, []):
			if cost[k] < n:
				continue
			var c := Vector2i(k.x, k.y)
			var h := Vector2i(k.z, k.w)
			if c == b:
				var all := n + (_turn_cost(c) if h == -dout and h != Vector2i.ZERO else 0)
				if all < least:
					least = all
					goal = k
			for d: Vector2i in DIRS:
				var q := c + d
				if not linked.has(q) or _wrong(c, q):
					continue
				var m := n + 1 + (_turn_cost(c) if d == -h else 0)
				var t := Vector4i(q.x, q.y, d.x, d.y)
				if m < int(cost.get(t, 9999)):
					cost[t] = m
					from[t] = k
					if not todo.has(m):
						todo[m] = []
					todo[m].push_back(t)
		todo.erase(n)
		n += 1
	var r: Array[Vector2i] = []
	if least >= 9999:
		return r
	r.push_front(Vector2i(goal.x, goal.y))
	while from.has(goal) and goal != first:
		goal = from[goal]
		r.push_front(Vector2i(goal.x, goal.y))
	return r


func _turn_cost(c: Vector2i) -> int:
	return 6 if DIRS.filter(func(d: Vector2i) -> bool: return linked.has(c + d)).size() < 2 else 400


## Hier hält der Bus: [Feld davor, Feld danach, Fahrtrichtung, Haltepunkt]. Die Tür ist immer auf der Seite der Haltestelle.
func _halt(s: Site) -> Array:
	var f := s.xf()
	var a := field(f * Vector3(2, 0, 6))
	var b := field(f * Vector3(-2, 0, 6))
	if linked.has(a) and linked.has(b) and not _wrong(a, b):
		return [a, b, b - a, f * Vector3(0, 0.1, 6.0 - LANE)]
	var c := a if linked.has(a) else b
	var one := f * Vector3(2.0 if c == a else -2.0, 0.1, 6.0 - LANE)
	return [c, c, Vector2i(roundi(-f.basis.x.x), roundi(-f.basis.x.z)), one]


func _bus_in(s: Site) -> Array:
	var h := _halt(s)
	return [Vector3(68, 0.14, ROAD - half() * 0.5), Vector3(61.5, 0.08, ROAD - LANE)] + _rounded(_lane(_loop(ENTRY, Vector2i.LEFT, h[0], h[2]), Vector2i.LEFT, h[2])) + [h[3]]


func _bus_out(s: Site) -> Array:
	var h := _halt(s)
	return _rounded(_lane(_loop(h[1], h[2], ENTRY, Vector2i.RIGHT), h[2], Vector2i.RIGHT)) + [Vector3(61.5, 0.08, ROAD + LANE), Vector3(68, 0.14, ROAD + half() * 0.5), Vector3(FAR + 6.0, 0.14, ROAD + half() * 0.5)]


## Im Kreisel geht es nur linksherum.
func _wrong(c: Vector2i, q: Vector2i) -> bool:
	for m in rings:
		var a := c - m
		var b := q - m
		if maxi(absi(a.x), absi(a.y)) == 1 and maxi(absi(b.x), absi(b.y)) == 1:
			return a.x * (b.y - a.y) - a.y * (b.x - a.x) > 0
	return false


## Kurven im Kreisel rund statt eckig.
func _rounded(p: Array) -> Array:
	for i in p.size():
		for m in rings:
			var o := center(m)
			var d: Vector3 = p[i] - o
			d.y = 0.0
			if absf(d.x) < 5.8 and absf(d.z) < 5.8 and d.length() > 4.75:
				p[i] = o + d.normalized() * 4.75 + Vector3.UP * (p[i] as Vector3).y
	return p


static func _right(d: Vector2i) -> Vector3:
	return Vector3(-d.y, 0, d.x)


## Fahrspur entlang der Felder: rechts, mit abgerundeten Kurven.
static func _lane(cells: Array[Vector2i], din: Vector2i, dout: Vector2i) -> Array:
	var p := []
	for i in cells.size():
		var a := din if i == 0 else cells[i] - cells[i - 1]
		var b := dout if i == cells.size() - 1 else cells[i + 1] - cells[i]
		var m := center(cells[i]) + Vector3.UP * 0.05
		if a == b or b == Vector2i.ZERO or a == Vector2i.ZERO:
			p.push_back(m + _right(b if a == Vector2i.ZERO else a) * LANE)
		elif a == -b:                  # wenden
			p.append_array([m + _right(a) * LANE, m + Vector3(a.x, 0, a.y) * 1.3, m + _right(b) * LANE])
		else:
			var q := m + (_right(a) + _right(b)) * LANE
			var u := Vector3(a.x, 0, a.y)
			var v := Vector3(b.x, 0, b.y)
			p.append_array([q - u * 0.9, q - u * 0.22 + v * 0.22, q + v * 0.9])
	return p


func _in_lane(c: Vector2i) -> Array:
	var z := ROAD - half() * 0.5
	return [Vector3(68, 0.14, z), Vector3(61.5, 0.08, ROAD - LANE)] + _rounded(_lane(_route(ENTRY, c), Vector2i.LEFT, Vector2i.ZERO))


func _out_lane(c: Vector2i, before := Vector2i(-9, -9)) -> Array:
	var z := ROAD + half() * 0.5
	return _rounded(_lane(_route(c, ENTRY, before), Vector2i.ZERO, Vector2i.RIGHT)) + [Vector3(61.5, 0.08, ROAD + LANE), Vector3(68, 0.14, z), Vector3(FAR + 6.0, 0.14, z)]


## Fußweg von einem Feld bis vor die Kasse.
func _to_gate(from: Vector3) -> Array:
	var c := field(from).clamp(Vector2i.ZERO, Vector2i(W - 1, H - 1))
	var a := []
	if _steps[c.y * W + c.x] < INF:
		var last := Vector2i.ZERO
		while c.y > 0 or not c.x in [14, 15]:
			var best := c
			for d: Vector2i in DIRS:
				var q := c + d
				if on(q) and _steps[q.y * W + q.x] < _steps[best.y * W + best.x]:
					best = q
			if best == c:
				break
			if best - c != last:
				a.push_back(center(c))
				last = best - c
			c = best
	a.push_back(Vector3(signf(from.x) * 2.6, 0, WALK))
	return a


## Wo verlassen die Leute einen Bau? Der Ausgang mit dem kürzesten Fußweg.
func _exit(s: Site, doors: Array) -> Vector3:
	var best: Vector3 = doors[0]
	var bd := INF
	for d: Vector3 in doors:
		var c := field(s.xf() * d)
		var far := _steps[c.y * W + c.x] + (0.0 if paved.has(c) else 500.0) if on(c) else INF
		if far < bd and site_at(c) != s:
			bd = far
			best = d
	return best


const DOORS := {
	"park": [Vector3(0, 0, -4.6), Vector3(0, 0, 4.6)],
	"bus": [Vector3(3.6, 0, -4.6), Vector3(4.6, 0, 3.0), Vector3(-4.6, 0, 3.0), Vector3(0, 0, 4.6)],
	"harbor": [Vector3(3.9, 0, -4.6)], "hangar": [Vector3(-3.9, 0, -4.6)], "station": [Vector3(0.9, 0, -4.6)],
}


static func side_ok(kind: String) -> bool:
	return not (kind in ["road", "street", "park", "bus"] and Game.isle == "cloud" or kind in ["road", "street", "park", "bus", "hangar"] and Game.isle == "deep")


func half() -> float:
	return [1.7, 1.7, 2.6, 3.5][maxi(1, road)]


# --- Bauen -------------------------------------------------------------------------------------------

## Warum geht das nicht? Leer heißt: es geht.
func why_not(kind: String) -> String:
	if not side_ok(kind):
		return "Bis zur Wolkeninsel reicht keine Straße." if Game.isle == "cloud" else "Unter Wasser fährt kein Auto, und fliegen kann hier auch niemand."
	if not Game.free_mode() and Game.stars < int(T[kind].stars):
		return Loc.f("%s gibt es ab %d Sternen.", [T[kind].names[0], T[kind].stars])
	if kind in ["bus", "park", "street"] and road == 0:
		return "Dafür brauchst du zuerst eine Landstraße."
	if kind == "road":
		return "Die Straße gibt es schon. Tippe sie an, um sie auszubauen." if road > 0 or road_works > 0.0 else ""
	return ""


## Ein guter freier Platz: am Ufer oder an einer Straße, möglichst nah am Tor.
func suggest(kind: String) -> Dictionary:
	var best := {}
	var bd := INF
	for y in H:
		for x in W:
			for r: int in ([0] if shore(kind) or T[kind].has("deco") else [0, 2, 1, 3]):
				var c := Vector2i(x, y)
				if not fits(kind, c, r):
					continue
				var p := frame(kind, c, r)
				var d := Vector2(p.origin.x * 0.7, p.origin.z - Z0).length() + r * 0.1
				if kind in ["park", "bus"]:
					var n := 0
					for q: float in [-2.0, 2.0]:
						n += 1 if linked.has(field(p * Vector3(q, 0, 6.0))) else 0
					d += 60.0 - n * 30.0
				if d < bd:
					bd = d
					best = {"cell": c, "rot": r}
	return best


## Dreht einen Bau so, dass die Einfahrt an einer Straße liegt.
func facing(kind: String, c: Vector2i, r: int) -> int:
	if not kind in ["park", "bus"]:
		return r
	var best := r
	var most := 0
	for i in 4:
		var k := (r + i) % 4
		var f := frame(kind, c, k)
		var n := 0
		for x: float in [-2.0, 2.0]:
			n += 1 if at(field(f * Vector3(x, 0, 6.0))) == STREET else 0
		if n > most:
			most = n
			best = k
	return best


func build(kind: String, c: Vector2i, r := 0, level := 1, now := false) -> Site:
	var s := Site.new()
	s.plot = "s%d" % _site_id
	_site_id += 1
	s.kind = kind
	s.cell = c
	s.rot = r
	s.level = level
	s.t = randf_range(14.0, 22.0)
	sites[s.plot] = s
	if not now:
		Game.pay(T[kind].cost[0])
		if not s.deco():
			s.works_all = WORKS[0]
			s.works = s.works_all
	_dress(s)
	_net()
	changed.emit()
	park.changed.emit()
	return s


## Irgendwo passend hinstellen (alte Spielstände, Beispielpark, Tests).
func put(kind: String, level := 1, now := true) -> Site:
	var f := suggest(kind)
	return null if f.is_empty() else build(kind, f.cell, f.rot, level, now)


func move(s: Site, c: Vector2i, r: int) -> void:
	_clear(s)
	s.cell = c
	s.rot = r
	_dress(s)
	_net()
	changed.emit()


func upgrade_cost(s: Site) -> int:
	return int(T[s.kind].cost[mini(s.level, 2)])


func upgrade(s: Site) -> void:
	Game.pay(upgrade_cost(s))
	Game.count_stat("upgrades")
	s.works_all = WORKS[s.level]
	s.works = s.works_all
	_clear(s)
	_dress(s)


func build_road(now := false) -> void:
	if road >= 3 or road_works > 0.0:
		return
	if now:
		road += 1
		_starter()
		_dress_road()
		return
	Game.pay(T.road.cost[road])
	if road > 0:
		Game.count_stat("upgrades")
	road_all = WORKS[road]
	road_works = road_all
	_dress_road()


## Zur ersten Straße gibt es eine Zufahrt mit Kreisel und einen Gehweg zum Tor geschenkt.
func _starter() -> void:
	if not ground.has(STREET):
		for x in range(20, W):
			paint(Vector2i(x, 5), STREET)
		for y in range(4, 7):
			for x in range(17, 20):
				if Vector2i(x, y) != Vector2i(18, 5):
					paint(Vector2i(x, y), STREET)
		for x in range(16, 28):
			paint(Vector2i(x, 2), PATH)
		if fits("bed", Vector2i(18, 5), 0):
			build("bed", Vector2i(18, 5), 0, 1, true)
	_net()


func add_gate(s: Site) -> void:
	if s.gate or not Game.can_pay(GATE_COST):
		return
	Game.pay(GATE_COST)
	s.gate = true
	_dress(s)


func tear_down(s: Site) -> void:
	_clear(s)
	Game.earn(int(T[s.kind].cost[0]) / 2)
	Game.earned -= int(T[s.kind].cost[0]) / 2
	_undress(s)
	Fx.burst(park, s.pos() + Vector3.UP, "dust", 5.0)
	sites.erase(s.plot)
	_net()
	changed.emit()
	park.changed.emit()


func _undress(s: Site) -> void:
	for n: Variant in [s.node, s.car, s.ride.get("node")] + s.rail:
		if n and is_instance_valid(n):
			(n as Node3D).queue_free()
	s.rail.clear()
	s.ride = {}
	s.car = null
	s.prop = null
	s.board = null
	s.warn = null


## Autos fahren weg, bevor umgebaut wird.
func _clear(s: Site) -> void:
	for c: Dictionary in cars.duplicate():
		if c.site == s:
			if c.node:
				(c.node as Node3D).queue_free()
			cars.erase(c)
	for g in park.crowd.list:
		if g.came == s.plot:
			g.came = ""
	s.slots.clear()
	_parked_dirty = true


func _mesh(n: String, p: Vector3, parent: Node3D = self) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Catalog.mesh(n)
	m.material_override = world.toy
	m.position = p
	parent.add_child(m)
	return m


func _dress(s: Site) -> void:
	_undress(s)
	s.node = Node3D.new()
	s.node.transform = s.xf()
	add_child(s.node)
	if s.deco():
		_adorn(s.kind, s.node, s.cell.x * 7 + s.cell.y * 3)
		return
	s.node.scale.x = 0.95
	_mesh("out_%s%d" % [s.kind, s.level], Vector3.ZERO, s.node).material_override = _swept if s.kind == "park" else world.toy
	if s.works > 0.0:
		for x: float in [-3.4, 3.4]:
			_mesh("work_scaffold", Vector3(x, 0, -2.6), s.node)
		for x: float in [-3.0, -1.0, 1.0, 3.0]:
			_mesh("work_barrier", Vector3(x, 0, -3.6), s.node)
		s.board = _sign(s.node, Vector3(0, float(T[s.kind].h[s.level - 1]) + 1.2, -2.0), "BAUSTELLE", Color("ff9f45"))
		return
	match s.kind:
		"park":
			s.slots.resize(SEAT * s.level)
			if s.gate:
				s.box = _mesh("out_gate", Vector3(-0.2, 0, 3.0), s.node)
				s.bar = Node3D.new()
				s.bar.position = Vector3(0.85, 0.95, 3.0)
				s.node.add_child(s.bar)
				_mesh("out_gatebar", Vector3.ZERO, s.bar)
		"bus":
			if s.level == 3:
				_sign(s.node, Vector3(0, 4.05, 1.57), "BUSBAHNHOF", Color(0, 0, 0, 0), Color("7a3b10"), 2.9)
		"harbor":
			s.car = Node3D.new()
			add_child(s.car)
			var v := _mesh(["out_sail", "world_ferry", "world_ship"][s.level - 1], Vector3.ZERO, s.car)
			v.rotation.y = PI if s.level == 1 else PI * 0.5
		"hangar":
			s.car = Node3D.new()
			add_child(s.car)
			_mesh("out_plane", Vector3.ZERO, s.car)
			s.prop = Node3D.new()
			s.prop.position = Vector3(0, 1.45, 2.22)
			s.car.add_child(s.prop)
			_mesh("out_prop", Vector3.ZERO, s.prop)
		"station":
			var p := s.pos()
			var x := p.x - 1.25
			var rl := []
			var py := []
			for i in 34:
				rl.push_back(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 1.18, p.z - 1.4 + i * 4.0)))
				if i % 2 == 1:
					py.push_back(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 1.18, p.z - 1.4 + i * 4.0)))
			s.rail.push_back(world.multi(Catalog.mesh("travel_rail"), rl))
			s.rail.push_back(world.multi(Catalog.mesh("travel_pylon"), py))
			s.car = _mesh("travel_train_car", Vector3(x, 1.07, 300))
			s.car.rotation.y = PI * 0.5
	if s.kind in ["park", "bus"]:
		s.warn = _sign(s.node, Vector3(0, float(T[s.kind].h[s.level - 1]) + 0.9, 0), "Straße fehlt!", Color("ff6b6b"))
		_warn(s)
	if s.car:
		_drive(s)


## Schmuck zusammenstellen. Auch für den Bau-Geist.
func _adorn(kind: String, to: Node3D, seed_ := 0) -> void:
	match kind:
		"bed":
			for i in 5:
				var a := i * TAU / 5.0 + seed_
				_mesh("deco_flowers", Vector3(cos(a), 0, sin(a)) * (0.95 if i else 0.0), to).rotation.y = a
		"trees":
			for i in 3:
				var a := i * TAU / 3.0 + seed_
				var m := _mesh("world_tree", Vector3(cos(a), 0, sin(a)) * 0.95, to)
				m.material_override = world.leaf
				m.scale = Vector3.ONE * (0.95 + 0.17 * ((seed_ + i) % 3))
		"lights":
			for x: float in [-1.5, 1.5]:
				_mesh("deco_lamp", Vector3(x, 0, 0), to)
		"flags":
			for x: float in [-1.4, 0.0, 1.4]:
				_mesh("deco_flag", Vector3(x, 0, 0), to)
		"statue":
			_mesh("out_plinth", Vector3.ZERO, to)
			var a := Actor.new("theo")
			a.pose = 4
			a.mood = 2
			to.add_child(a)
			a.position.y = 1.1
			a.scale = Vector3.ONE * 1.5
		"fountain":
			_mesh("deco_fountain", Vector3.ZERO, to).scale = Vector3.ONE * 1.75
		"letters":
			var t := TextMesh.new()
			t.font = UiKit.bold
			t.font_size = 96
			t.depth = 0.5
			t.curve_step = 2.5
			t.text = Game.park_name.to_upper()
			t.pixel_size = minf(0.022, 11.0 / maxf(1.0, UiKit.bold.get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 96).x))
			var m := MeshInstance3D.new()
			m.mesh = t
			var c := StandardMaterial3D.new()
			c.albedo_color = Color("ff5d6c")
			c.roughness = 0.6
			m.material_override = c
			m.position = Vector3(0, 0.35 + t.pixel_size * 48.0, 0)
			to.add_child(m)
			_mesh("out_podium", Vector3.ZERO, to)


func _sign(to: Node3D, p: Vector3, text: String, back: Color, ink := Color.WHITE, wide := 5.0) -> Label3D:
	var l := Label3D.new()
	l.font = UiKit.bold
	l.font_size = 90
	l.outline_size = 0
	l.text = text
	l.modulate = ink
	l.position = p
	l.pixel_size = minf(0.0085, wide / UiKit.bold.get_string_size(Loc.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 90).x)
	to.add_child(l)
	if back.a > 0.0:
		l.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		l.outline_size = 34
		l.outline_modulate = back.darkened(0.45)
	return l


func _dress_road() -> void:
	for n in _road_nodes:
		n.queue_free()
	_road_nodes.clear()
	if _board:
		_board.queue_free()
		_board = null
	if road_works > 0.0:
		_board = _sign(self, Vector3(64, 3.4, ROAD), "STRASSENBAU", Color("ff9f45"))
		for i in 3:
			_road_nodes.push_back(_mesh("work_barrier", Vector3(61.0, 0, ROAD - 2.0 + i * 2.0)))
	world.ground_mat.set_shader_parameter("bridge", 0.0 if road == 0 else half())
	if road == 0:
		return
	var a := []
	var piles := []
	for i in int((FAR + 6.0 - 62.0) / 4.0):
		var x := 64.0 + i * 4.0
		a.push_back(Transform3D(Basis.IDENTITY, Vector3(x, 0.02, ROAD)))
		if i % 2 == 0:
			for k in road:
				piles.push_back(Transform3D(Basis.IDENTITY, Vector3(x, 0.0, ROAD + (k - (road - 1) * 0.5) * 2.0)))
	_road_nodes.push_back(world.multi(Catalog.mesh(["travel_road", "out_road2", "out_road3"][road - 1]), a))
	(_road_nodes[-1] as MultiMeshInstance3D).material_override = _swept
	_road_nodes.push_back(world.multi(Catalog.mesh("travel_pile"), piles))
	if road == 3:
		var lamps := []
		for i in 9:
			lamps.push_back(Transform3D(Basis.IDENTITY, Vector3(70.0 + i * 12.0, 0.1, ROAD)))
		_road_nodes.push_back(world.multi(Catalog.mesh("out_roadlamp"), lamps))
		_road_nodes.push_back(_mesh("out_roadsign", Vector3(66, 0.1, ROAD - half() - 1.8)))


## Welcher Bau liegt unter dem Finger?
func plot_hit(from: Vector3, dir: Vector3) -> String:
	var best := ""
	var bt := INF
	for s: Site in sites.values():
		var z := Vector2(s.size()) * C * 0.5 - Vector2(0.2, 0.2)
		var hit: Variant = AABB(s.pos() - Vector3(z.x, 0.2, z.y), Vector3(z.x * 2.0, float(T[s.kind].h[s.level - 1]) + 0.2, z.y * 2.0)).intersects_ray(from, dir)
		if hit != null and from.distance_to(hit) < bt:
			bt = from.distance_to(hit)
			best = s.plot
	return best


func road_hit(from: Vector3, dir: Vector3) -> bool:
	if dir.y > -0.01 or road == 0 and road_works <= 0.0:
		return false
	var g := from + dir * (-from.y / dir.y)
	return at(field(g)) == STREET or g.x > 58.0 and absf(g.z - ROAD) < half() + 0.4


# --- Betrieb ---------------------------------------------------------------------------------------------

func guards() -> float:
	var f := 0.0
	for h in park.staff.list:
		if h.type == "guard":
			f += 0.12 * h.skill
	return minf(1.0, f)


func guard_spot(n: int) -> Transform3D:
	var lots := sites.values().filter(func(s: Site) -> bool: return s.kind == "park" and s.gate and s.open())
	if n < lots.size():
		return (lots[n] as Site).xf() * Transform3D(Basis(Vector3.UP, PI), Vector3(-2.6, 0, 2.6))
	return Transform3D(Basis(Vector3.UP, 0.4 if n % 2 else -0.4), Vector3([4.8, -4.8][n % 2] * (1.0 + n / 2 * 0.3), 0, 46.4))


func draw_power() -> float:
	var w := 0.0
	if road > 0:
		w += float(T.road.draw[road - 1])
	var nice := 0.0
	for s: Site in sites.values():
		if s.deco():
			nice += float(T[s.kind].draw[0])
		elif s.open() and not s.lone:
			w += float(T[s.kind].draw[s.level - 1])
	return w + minf(nice, 12.0)      # Schmuck lockt auch, aber nicht endlos


func count() -> int:
	return sites.values().filter(func(s: Site) -> bool: return s.open() and not s.deco()).size()


func upkeep() -> float:
	var u := 0.0
	for s: Site in sites.values():
		for i in s.level:
			u += float(T[s.kind].cost[i]) * 0.003
	for i in road:
		u += float(T.road.cost[i]) * 0.003
	return u


func tick(dt: float) -> void:
	if road_works > 0.0:
		road_works -= dt
		if _board:
			_board.text = Loc.f("STRASSENBAU %d %%", int(100.0 * (1.0 - maxf(0.0, road_works) / road_all)))
		if randf() < dt * 2.0:
			var p := Vector3(randf_range(40, 70), 0.3, ROAD + randf_range(-2, 2))
			Fx.burst(park, p, "dust", 2.0)
			Sfx.at(["drill", "hammer"].pick_random(), p, 0.7)
		if road_works <= 0.0:
			road_works = 0.0
			road += 1
			_starter()
			_dress_road()
			_ready_fx(Loc.f("%s ist fertig!", T.road.names[road - 1]), Vector3(30, 3, ROAD))
			park.changed.emit()
	for s: Site in sites.values():
		if s.works > 0.0:
			_site_works(s, dt)
		elif s.kind == "park":
			_lot(s, dt)
		elif s.kind == "bus":
			_bus(s, dt)
		elif s.car:
			s.t += dt
			_drive(s)
	_traffic(dt)
	if _parked_dirty:
		_parked_dirty = false
		_draw_parked()


func _site_works(s: Site, dt: float) -> void:
	s.works -= dt
	if s.board:
		s.board.text = Loc.f("BAUSTELLE %d %%", int(100.0 * (1.0 - maxf(0.0, s.works) / s.works_all)))
	if randf() < dt * 1.6:
		var p := s.pos() + Vector3(randf_range(-4, 4), randf_range(0.3, 2.5), randf_range(-3, 3))
		Fx.burst(park, p, "dust", 1.6)
		Sfx.at(["hammer", "saw", "drill", "clank"].pick_random(), p, 0.7)
	if s.works <= 0.0:
		var first := s.works_all <= WORKS[0]
		if not first:
			s.level += 1
		s.works = 0.0
		s.t = 24.0
		_dress(s)
		_net()
		_ready_fx(Loc.f("%s ist fertig!", T[s.kind].names[s.level - 1]), s.pos() + Vector3.UP * 3.0)
		changed.emit()
		park.changed.emit()
		Game.save_game()


func _ready_fx(text: String, p: Vector3) -> void:
	Sfx.ui("fanfare")
	Fx.burst(park, p, "confetti", 1.2)
	Fx.fireworks(park, 3, p)
	Game.toast.emit(text, "party")
	Game.theo(text)


## Fahrplan: 0-7 s Ankunft, 7-13 s Halt, 13-20 s Abfahrt, dann Pause.
func _drive(s: Site) -> void:
	var period: float = {"harbor": 32.0, "hangar": 34.0, "station": 30.0}[s.kind]
	if s.t >= period:
		s.t = fmod(s.t, period)
		s.down = false
	var k := 1.0
	if s.t < 7.0:
		k = pow(1.0 - s.t / 7.0, 1.9)
	elif s.t < 13.0:
		k = 0.0
	elif s.t < 20.0:
		k = pow((s.t - 13.0) / 7.0, 1.9)
	var away := s.t > 10.0
	var c := s.pos()
	s.car.visible = k < 0.98
	match s.kind:
		"harbor":
			var off: float = [-0.9, -2.8, -3.2][s.level - 1]
			var z0: float = [102.5, 103.5, 109.0][s.level - 1]
			s.car.position = Vector3(c.x + off + sin(k * 3.0) * 6.0 * k, World.SEA + [0.0, 0.15, 0.15][s.level - 1] + sin(Game.gtime * 1.6 + c.x) * 0.07, lerpf(z0, 230.0, k))
			s.car.rotation = Vector3(sin(Game.gtime * 1.1) * 0.02, PI * smoothstep(12.0, 15.5, s.t) if s.t < 20.0 else 0.0, sin(Game.gtime * 1.3 + c.x) * 0.03)
		"hangar":
			# auf dem Wasser landen, dann die Rampe hinauf
			var z := lerpf(92.5, 250.0, k)
			var fly := smoothstep(0.22, 1.0, k) * 46.0
			var ground := maxf(World.SEA + 0.02, Island.height(0.0, z, 0, Island.shape(0))) + 0.02 if z < 107.0 else World.SEA + 0.05 + sin(Game.gtime * 1.7) * 0.05
			s.car.position = Vector3(c.x + (0.0 if s.level < 3 else 1.0), ground + fly, z)
			s.car.rotation = Vector3((-0.16 if away else 0.1) * smoothstep(0.2, 0.32, k) * (1.0 - smoothstep(0.85, 1.0, k)), PI * (1.0 - smoothstep(10.8, 13.0, s.t)) if s.t < 20.0 else PI, 0)
			s.prop.rotation.z += 0.9 if s.t < 7.6 or s.t > 12.0 else 0.06
			if s.t < 7.0 and k < 0.4 or s.t > 13.0 and k < 0.3:
				Sfx.at("plane", s.car.position, 0.6)
				if fly < 1.0 and z > 100.0 and randf() < 0.05:
					Fx.burst(park, s.car.position, "splash", 1.0)
		"station":
			s.car.position.z = lerpf(82.4, 210.0, k)
			if k > 0.0 and k < 0.4:
				Sfx.rumble(s.car.position, 6.0)
	if not s.down and s.t >= 7.0 and s.t < 13.0:
		s.down = true
		_arrive(s)


func _arrive(s: Site) -> void:
	var f := s.xf()
	var from: Vector3 = {"bus": Vector3(1.2, 0.1, 3.9), "harbor": Vector3(1.4, 0.32, 21.0), "hangar": Vector3(-0.5, 0.05, 9.5), "station": Vector3(0.6, 1.24, 0.0)}[s.kind]
	var way: Array = _inside(s).map(func(p: Vector3) -> Vector3: return f * p)
	var door := f * _exit(s, DOORS[s.kind])
	way.push_back(door)
	if s.cut:
		way.append_array(_astray(door))
	else:
		way.append_array(_to_gate(door))
	var c := s.pos()
	var n := park.crowd.arrived(s.cap(), f * from, way, Park.GATE_CELLS[1 if c.x > 0.0 else 0], 5.5, s.plot if s.cut else "", 0, s.cut)
	if s.cut and n > 0:
		_tell(s)
	brought += n
	s.full += n
	Sfx.at({"bus": "bus", "harbor": "horn", "hangar": "bell", "station": "horn"}[s.kind], c, 0.5)
	if s.kind == "bus":
		Sfx.at("honk", c, 0.5)


## Ohne Gehweg irren die Leute vor dem Ausgang umher.
func _astray(door: Vector3) -> Array:
	var a := []
	for i in 24:
		var p := door + Vector3(randf_range(-7, 7), 0, randf_range(-7, 7))
		var c := field(p)
		if on(c) and at(c) == GRASS and site_at(c) == null and dry(c) > 4.0 and not fixed(c):
			a.push_back(Vector3(p.x, 0, p.z))
			if a.size() >= 6:
				break
	return a if not a.is_empty() else [Vector3(door.x, 0, door.z)]


## Theo erinnert daran, dass Leute Gehwege brauchen, aber höchstens alle anderthalb Minuten.
func _tell(s: Site) -> void:
	if _tell_t > 0.0 or Game.mode == "visit":
		return
	_tell_t = 90.0
	Game.say.emit(Loc.f("Die Leute vom Bau „%s“ finden nicht zum Tor! Male einen Gehweg, oder tippe den Bau an und lass ihn legen.", T[s.kind].names[s.level - 1]))


## Weg durch den Bau, vom Fahrzeug bis kurz vor den Ausgang (vom Bau aus gesehen).
func _inside(s: Site) -> Array:
	match s.kind:
		"harbor": return [Vector3(1.4, 0.32, 4.0), Vector3(3.3 if s.level == 2 else 3.6, 0.1, 1.4 if s.level < 3 else 2.6), Vector3(3.8, 0.1, -3.0)]
		"hangar": return [Vector3(-0.6, 0.05, 4.4), Vector3(-3.8, 0.05, 3.5), Vector3(-3.95, 0.05, -3.0)]      # erst auf der Rampe bleiben
		"station": return [Vector3(0.9, 1.24, -2.6), Vector3(0.9, 0.05, -4.2)]
		"bus":
			var d := _exit(s, DOORS.bus)
			return [Vector3(3.6, 0.1, 2.9), Vector3(3.6, 0.1, -3.0)] if d.z < 0.0 else [Vector3(signf(d.x) * 3.6, 0.1, 3.0)]
	return []


# --- Fahren ------------------------------------------------------------------------------------------------

## Schiebt ein Fahrzeug weiter. c: {node, path, v, wait}. Wahr, wenn ein Wegpunkt erreicht ist.
func _roll(c: Dictionary, dt: float, long := 1.0) -> bool:
	var node: Node3D = c.node
	var to: Vector3 = c.path[0]
	var d := to - node.position
	var far := d.length()
	# vor Kurven und am Ziel langsamer, auf der Brücke flott
	var top := 12.0 if node.position.x > 66.0 else 6.5
	if c.path.size() < 3:
		top = minf(top, 2.4 + far)
	elif far < 7.0:
		var n: Vector3 = (c.path[1] as Vector3) - to
		if n.length() > 0.01 and d.normalized().dot(n.normalized()) < 0.96:
			top = minf(top, 3.0 + far * 0.8)
	if _blocked(c, d / maxf(far, 0.01), long):
		c.wait = float(c.get("wait", 0.0)) + dt
		if c.wait < 6.0:
			top = 0.0
	else:
		c.wait = maxf(0.0, float(c.get("wait", 0.0)) - dt * 3.0)
	c.v = move_toward(float(c.get("v", 5.0)), top, dt * (14.0 if top < float(c.get("v", 5.0)) else 6.0))
	if far < c.v * dt + 0.03:
		node.position = to
		return true
	node.position += d / maxf(far, 0.01) * c.v * dt
	if far > 0.05:
		node.rotation.y = lerp_angle(node.rotation.y, atan2(d.x, d.z) + float(c.get("turn", 0.0)), minf(1.0, dt * (3.6 if c.has("turn") else 7.0)))
	return false


## Steht vor dem Auto jemand oder ein anderes Auto?
func _blocked(c: Dictionary, dir: Vector3, long: float) -> bool:
	var p: Vector3 = (c.node as Node3D).position + dir * (1.6 + long)
	for o: Dictionary in cars:
		if o == c or o.node == null or o.stage == "parked":
			continue
		var q: Vector3 = (o.node as Node3D).position
		if absf(q.x - p.x) + absf(q.z - p.z) < 1.7 and (o.get("dir", Vector3.ZERO) as Vector3).dot(dir) > 0.2:
			return true
	c.dir = dir
	for s: Site in sites.values():
		if s.ride.has("node") and s.ride != c:
			var q: Vector3 = (s.ride.node as Node3D).position
			if absf(q.x - p.x) + absf(q.z - p.z) < 2.6 and (s.ride.get("dir", Vector3.ZERO) as Vector3).dot(dir) > 0.2:
				return true
	for q: Vector3 in _walkers:
		if absf(q.x - p.x) < 1.3 and absf(q.z - p.z) < 1.3:
			return true
	return false


## Der Bus fährt über die Straße, hält, lässt alle ein- und aussteigen und fährt wieder ab.
func _bus(s: Site, dt: float) -> void:
	if s.lone:
		if s.ride.has("node"):
			(s.ride.node as Node3D).queue_free()
			s.ride = {}
		return
	if s.ride.is_empty():
		s.t += dt * (1.0 + guards() * 0.35) * [1.0, 1.0, 1.15, 1.35][road]
		if s.t > 24.0:
			s.ride = {"node": _mesh("travel_bus_car", Vector3(FAR + 4.0, 0.14, ROAD - half() * 0.5)), "path": _bus_in(s), "stage": "in", "t": 0.0, "turn": PI * 0.5}
		return
	var r := s.ride
	var node: Node3D = r.node
	if r.stage == "stop":
		r.t += dt
		if r.t > 6.0:
			r.stage = "out"
			r.path = _bus_out(s)
		return
	if _roll(r, dt, 2.6):
		r.path.pop_front()
		if r.path.is_empty():
			if r.stage == "in":
				r.stage = "stop"
				r.t = 0.0
				_arrive(s)
			else:
				node.queue_free()
				s.ride = {}
				s.t = 8.0


# --- Autos -------------------------------------------------------------------------------------------------

func slot_pos(s: Site, i: int) -> Transform3D:
	var f := i / SEAT
	var j := i % SEAT
	var side := -1.0 if j % 2 == 0 else 1.0
	return s.xf() * Transform3D(Basis(Vector3.UP, -side * PI * 0.5 + PI), Vector3(side * 2.62, 0.11 + 2.3 * f, -2.7 + 1.35 * (j / 2)))


func _lot(s: Site, dt: float) -> void:
	if s.bar:
		var near := cars.any(func(c: Dictionary) -> bool: return c.site == s and c.node and (c.node as Node3D).position.distance_to(s.xf() * Vector3(0, 0, 3.0)) < 2.6 and c.t <= 0.0)
		s.bar_up = move_toward(s.bar_up, 1.0 if near else 0.0, dt * 2.0)
		s.bar.rotation.z = -s.bar_up * 1.35


func _traffic(dt: float) -> void:
	_tell_t -= dt
	_look_t -= dt
	if _look_t <= 0.0:
		_look_t = 0.15
		_walkers.clear()
		for g in park.crowd.list:
			if g.pos.z > Z0 + C and not g.hidden and at(field(g.pos)) == STREET:
				_walkers.push_back(g.pos)
	_car_t -= dt
	if _car_t <= 0.0:
		_car_t = [9.0, 9.0, 6.5, 4.5][road] / (1.0 + guards())
		_new_car()
	for c: Dictionary in cars.duplicate():
		if c.stage == "parked":
			c.t += dt
			if c.back >= c.n or c.t > 420.0:
				_leave(c)
			continue
		if c.t > 0.0:
			c.t -= dt              # wartet an der Schranke oder im Parkhaus
			continue
		var node: Node3D = c.node
		if c.path.is_empty():
			if c.stage == "in":
				_park(c)
			else:
				node.queue_free()
				cars.erase(c)
			continue
		if _roll(c, dt):
			c.path.pop_front()
			if c.stage == "in" and c.path.size() == c.halt:
				var s: Site = c.site
				if s.gate:
					# bezahlen; mit Winki geht es flott
					c.t = 2.6 - 1.8 * guards()
					Game.earn(s.fee, "travel")
					s.full += s.fee
					Sfx.at("coin", node.position, 0.5)
					if randf() < 0.2:
						Sfx.at("honk", node.position, 0.4)
		elif randf() < dt * 0.3:
			Sfx.at("car", node.position, 0.35)


func _new_car() -> void:
	if road == 0:
		return
	var lots := sites.values().filter(func(s: Site) -> bool: return s.kind == "park" and s.open() and not s.lone and s.slots.has(null))
	if lots.is_empty():
		return
	var s: Site = lots.pick_random()
	if s.gate and randf() > clampf(1.5 - s.fee / 11.0, 0.1, 1.0):
		return             # zu teuer, fährt weiter
	var free := []
	for i in s.slots.size():
		if s.slots[i] == null:
			free.push_back(i)
	# unten zuerst, damit man etwas sieht
	var slot: int = free[randi() % mini(free.size(), 4)]
	var v := randi() % 3
	var f := s.xf()
	var p := f.affine_inverse() * slot_pos(s, slot).origin
	var path := _in_lane(_door(s)) + [f * Vector3(0, 0.12, 3.7), f * Vector3(0, 0.12, 2.2)]
	var halt := 2
	if slot < SEAT:
		path.append_array([f * Vector3(0, 0.12, p.z), f * Vector3(p.x, 0.12, p.z)])
		halt = 3
	else:
		path.push_back(f * Vector3(0, 0.12, 0.4))
	var c := {"id": _car_id, "k": v, "v": 8.0, "site": s, "slot": slot, "stage": "in", "path": path, "halt": halt, "n": randi_range(2, 4), "back": 0, "t": 0.0, "node": _mesh("out_car%d" % v, Vector3(FAR + 4.0, 0.14, ROAD - half() * 0.5))}
	_car_id += 1
	(c.node as Node3D).rotation.y = -PI * 0.5
	s.slots[slot] = c.id
	cars.push_back(c)


func _park(c: Dictionary) -> void:
	c.stage = "parked"
	c.t = 0.0
	(c.node as Node3D).queue_free()
	c.node = null
	_parked_dirty = true
	var s: Site = c.site
	var f := s.xf()
	var p := f.affine_inverse() * slot_pos(s, c.slot).origin
	var from := Vector3(p.x, 0.12, p.z + 0.6) if c.slot < SEAT else Vector3(-0.4, 0.12, -1.0)
	var door := _exit(s, DOORS.park)
	var way := [f * Vector3(0, 0.12, from.z), f * Vector3(0, 0.12, signf(door.z) * 3.2), f * door] + (_astray(f * door) if s.cut else _to_gate(f * door))
	c.n = park.crowd.arrived(c.n, f * from, way, Park.GATE_CELLS[1 if s.pos().x > 0.0 else 0], 4.0, s.plot, c.id, s.cut)
	if s.cut and c.n > 0:
		_tell(s)
	brought += c.n
	if c.n == 0:
		# Park ist voll: sie schauen eine Weile aufs Meer
		c.n = 99
		c.t = randf_range(180.0, 330.0)


## Ein Gast ist wieder am Auto.
func got_home(plot: String, car: int) -> void:
	for c: Dictionary in cars:
		if c.id == car:
			c.back += 1
			return
	if plot == "":
		return


func _leave(c: Dictionary) -> void:
	var s: Site = c.site
	c.stage = "out"
	c.t = 0.0
	var p := slot_pos(s, c.slot)
	s.slots[c.slot] = null
	_parked_dirty = true
	var f := s.xf()
	var q := f.affine_inverse() * p.origin
	var low: bool = c.slot < SEAT
	c.node = _mesh("out_car%d" % c.k, Vector3(p.origin.x, 0.12, p.origin.z) if low else f * Vector3(0, 0.12, 0.4))
	(c.node as Node3D).rotation.y = p.basis.get_euler().y if low else f.basis.get_euler().y
	c.v = 0.0
	c.path = ([f * Vector3(0, 0.12, q.z)] if low else []) + [f * Vector3(0, 0.12, 3.7)]
	if s.lone:                       # die Straße ist weg: das Auto verschwindet am Ausgang
		return
	c.path.append_array(_out_lane(_door(s)))


func _draw_parked() -> void:
	var l := [[], [], []]
	for c: Dictionary in cars:
		if c.stage == "parked":
			l[c.k].push_back(slot_pos(c.site, c.slot))
	for v in 3:
		_parked[v].instance_count = l[v].size()
		for i in l[v].size():
			_parked[v].set_instance_transform(i, l[v][i])


# --- Heimweg ----------------------------------------------------------------------------------------------------

func lines() -> Array:
	return sites.keys().filter(func(p: String) -> bool: return not (sites[p] as Site).kind in ["park"] and not (sites[p] as Site).deco() and (sites[p] as Site).open() and not (sites[p] as Site).lone and not (sites[p] as Site).cut)


func boarding(plot: String) -> bool:
	if not sites.has(plot) or not (sites[plot] as Site).open():
		return true
	var s: Site = sites[plot]
	if s.kind == "bus":
		return s.ride.get("stage", "") == "stop" and s.ride.t < 4.4
	return s.kind == "park" or (s.t > 7.0 and s.t < 11.4)


func home_way(plot: String, off: Vector2) -> Array:
	var s: Site = sites.get(plot)
	var a := [Vector3(off.x * 0.7, 0, 43.5)]
	if s and off.y < -90.0:            # nur zurück zum Fahrzeug, ohne den Weg vom Tor
		a.clear()
		off = Vector2(off.x, 0)
	if s == null:
		return a + [Vector3(signf(off.x) * 2.6, 0, WALK), Vector3(off.x * 3.0, 0, Z0 + 8.0)]
	var f := s.xf()
	var door := _exit(s, DOORS[s.kind])
	var back := _to_gate(f * door)
	back.reverse()
	for p: Vector3 in (back if not a.is_empty() else []):
		a.push_back(p + Vector3(off.x * 0.5, 0, off.y * 0.5))
	a.push_back(f * door)
	var way := _inside(s)
	way.reverse()
	match s.kind:
		"park": way = [Vector3(off.x, 0.12, signf(door.z) * 3.0), Vector3(off.x * 3.0, 0.12, signf(door.z) * 2.0)]
		"bus": way = way.slice(0, -1) + [Vector3(off.x * 3.0, 0.1, 3.0 + off.y * 0.4), Vector3(off.x, 0.4, 4.6)] if way.size() > 1 else [Vector3(off.x * 3.0, 0.1, 3.0 + off.y * 0.4), Vector3(off.x, 0.4, 4.6)]
		"harbor": way.append_array([Vector3(1.4 + off.x * 0.7, 0.32, 20.0 + off.y * 2.0), Vector3(0.6, 0.32, 21.0)])
		"hangar": way.append_array([Vector3(-0.4 + off.x * 0.7, 0.05, 9.5 + off.y), Vector3(0.0, 0.6, 10.5)])
		"station": way.append_array([Vector3(0.9 + off.x * 0.6, 1.24, off.y * 3.5), Vector3(-0.6, 1.24, off.y * 3.0)])
	for p: Vector3 in way:
		a.push_back(f * p)
	return a


# --- Zu Fuß unterwegs --------------------------------------------------------------------------------------------

const SOLID := {
	"bus1": [Rect2(-1.9, 0.3, 3.8, 1.2)], "bus2": [Rect2(-3.9, 0.3, 7.8, 1.2)], "bus3": [Rect2(-3.9, -2.6, 7.8, 2.9)],
	"harbor": [Rect2(-4.0, -3.6, 8.0, 7.2)], "hangar": [Rect2(-4.0, -3.6, 8.0, 7.2)], "station": [Rect2(-4.0, -3.6, 8.0, 7.2)],
	"trees": [Rect2(-1.3, -1.3, 2.6, 2.6)], "statue": [Rect2(-0.9, -0.9, 1.8, 1.8)], "fountain": [Rect2(-2.3, -2.3, 4.6, 4.6)], "letters": [Rect2(-5.8, -0.7, 11.6, 1.4)],
}


## Ist man hier draußen? Zum Vorplatz gehört auch der Durchgang im Tor.
static func beyond(p: Vector3) -> bool:
	return p.z > 39.5


## Hier darf die eigene Figur vor dem Tor laufen: überall, wo es trocken ist, nur nicht durch Zaun, Kasse und Häuser.
func passable(p: Vector3) -> bool:
	if p.z < 42.6:
		return absf(p.x) < 1.75 or p.z > 41.4 and absf(p.x) > 5.4 and absf(p.x) < 60.0
	if p.z < 44.5 and absf(p.x) > 2.5 and absf(p.x) < 5.2 and (p.x > 0.0 or park.desk.lanes() > 1):
		return false                 # Kassenhäuschen
	if p.z > 89.0:
		return absf(p.x) < 1.35 and p.z < 104.0      # auf dem Steg
	if absf(p.x) > 60.0 or Island.edge(p.x, p.z, Island.shape(Park.land)) < 1.5:
		return false
	var s := site_at(field(p))
	if s == null:
		return true
	var q := s.xf().affine_inverse() * p
	for r: Rect2 in SOLID.get(s.kind, SOLID.get("%s%d" % [s.kind, s.level], [])):
		if r.grow(0.2).has_point(Vector2(q.x, q.z)):
			return false
	return s.works <= 0.0


## Schmuck, vor dem man gerade steht.
func nearby(p: Vector3) -> Site:
	for s: Site in sites.values():
		if s.deco() and s.pos().distance_to(p) < 2.0 + maxf(s.size().x, s.size().y) * 1.1:
			return s
	return null


## Höhe des Bodens vor dem Tor.
static func floor_at(p: Vector3) -> float:
	return 0.29 * smoothstep(88.0, 89.6, p.z) if absf(p.x) < 2.0 else 0.0


# --- Speichern ----------------------------------------------------------------------------------------------------

## Raster als kurzer Text: Anzahl und Buchstabe, z. B. 14g2p14g
func _pack() -> String:
	var o := ""
	var i := 0
	while i < ground.size():
		var n := 1
		while i + n < ground.size() and ground[i + n] == ground[i]:
			n += 1
		o += "%d%s" % [n, "gps"[ground[i]]]
		i += n
	return o


func _unpack(t: String) -> void:
	var i := 0
	var n := 0
	for k in t.length():
		var ch := t[k]
		if ch.is_valid_int():
			n = mini(n * 10 + int(ch), 999)
			continue
		var g := "gps".find(ch)
		for j in n:
			if i >= W * H:
				return
			var c := Vector2i(i % W, i / W)
			if g == STREET and road > 0 and (can_paint(c, g) or c == ENTRY) or g == PATH and can_paint(c, g):
				ground[i] = g
			i += 1
		n = 0


func to_dict() -> Dictionary:
	var l := []
	for s: Site in sites.values():
		l.push_back({"k": s.kind, "l": s.level, "g": s.gate, "f": s.fee, "w": snappedf(s.works, 0.1), "a": s.works_all, "x": s.cell.x, "y": s.cell.y, "r": s.rot})
	return {"road": road, "rw": snappedf(road_works, 0.1), "ra": road_all, "map": _pack(), "list": l}


func from_dict(d: Dictionary) -> void:
	road = clampi(int(d.get("road", 0)), 0, 3)
	road_works = float(d.get("rw", 0.0))
	road_all = maxf(1.0, float(d.get("ra", 1.0)))
	if d.has("map"):
		_unpack(str(d.map))
	elif road > 0:
		_starter()
	_net()
	_dress_road()
	for e: Dictionary in d.get("list", []):
		var k := str(e.get("k", ""))
		var c := Vector2i(int(e.get("x", -1)), int(e.get("y", -1)))
		var r := posmod(int(e.get("r", 0)), 4)
		if T.has(k) and T[k].has("h") and fits(k, c, r):
			_restore(build(k, c, r, clampi(int(e.get("l", 1)), 1, 1 if T[k].has("deco") else 3), true), e)
	# ältere Spielstände: vier feste Plätze an der Straße, vier am Meer
	var o: Dictionary = d.get("plots", {})
	for p: String in o:
		var e: Dictionary = o[p]
		var k := str(e.get("k", ""))
		if not T.has(k) or not T[k].has("h") or T[k].has("deco"):
			continue
		var i := clampi(int(p.right(1)), 1, 4)
		var c := Vector2i(13 - i * 2, SHORE) if shore(k) else Vector2i(18 + i * 2, 3)
		if fits(k, c, 0):
			_restore(build(k, c, 0, clampi(int(e.get("l", 1)), 1, 3), true), e)


func _restore(s: Site, e: Dictionary) -> void:
	s.gate = bool(e.get("g", false)) and s.kind == "park"
	s.fee = clampi(int(e.get("f", 5)), 0, 20)
	s.works = float(e.get("w", 0.0))
	s.works_all = maxf(1.0, float(e.get("a", 1.0)))
	if not s.deco():
		_dress(s)
		_warn(s)


## Aus alten Spielständen: Inselbus, Schwebebahn und Traumschiff ziehen auf die neuen Plätze um.
func migrate(id: String) -> void:
	var k: String = {"travel_bus": "bus", "travel_train": "station", "travel_ship": "harbor"}.get(id, "")
	if k == "" or sites.values().any(func(s: Site) -> bool: return s.kind == k):
		return
	if k == "bus" and road == 0:
		build_road(true)
	var s := put(k, 2)
	if s:
		pave(s, true)
