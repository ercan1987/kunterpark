class_name Park
extends Node3D
## Das Bauraster: Wege, Gebäude, Deko, Müll und Wegfindung.

signal changed

const N := 40
const GATE_CELLS: Array[Vector2i] = [Vector2i(19, 39), Vector2i(20, 39)]
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var path := PackedByteArray()
var occ: Array[Building] = []
var low := {}                     ## Kachel -> Coaster mit niedriger Strecke
var beauty := PackedFloat32Array()
var buildings: Array[Building] = []
var litter := {}                  ## Kachel -> Array[{p, kind, r}]
var crowd: Crowd
var staff: Staff
var world: World
var director: Director

var _dist := {}
var _img: Image
var _tex: ImageTexture
var _deco_mm := {}
var _litter_mm := {}
var _glow := PackedFloat32Array()
var _deco_dirty := true
var _litter_dirty := true
var _glow_dirty := true
var _mission_t := 0.0


func _init() -> void:
	path.resize(N * N)
	occ.resize(N * N)
	beauty.resize(N * N)
	_glow.resize(N * N)


func _ready() -> void:
	Game.park = self
	_img = Image.create(N, N, false, Image.FORMAT_RG8)
	_tex = ImageTexture.create_from_image(_img)
	world.ground_mat.set_shader_parameter("paths", _tex)
	crowd = Crowd.new()
	crowd.park = self
	add_child(crowd)
	staff = Staff.new()
	staff.park = self
	add_child(staff)
	director = Director.new()
	director.park = self
	add_child(director)
	director.weather_changed.connect(func(k: String) -> void: world.weather = k)
	world.on_ferry = crowd.ferry_arrived


# --- Raster --------------------------------------------------------------------

static func cell_of(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x * 0.5 + N * 0.5), floori(p.z * 0.5 + N * 0.5))


static func pos_of(c: Vector2i) -> Vector3:
	return Vector3((c.x + 0.5) * 2.0 - N, 0, (c.y + 0.5) * 2.0 - N)


static func inside(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < N and c.y < N


func is_path(c: Vector2i) -> bool:
	return inside(c) and path[c.y * N + c.x] == 1


func building_at(c: Vector2i) -> Building:
	return occ[c.y * N + c.x] if inside(c) else null


func start_layout() -> void:
	for y in range(31, 40):
		for x: int in [19, 20]:
			_path_raw(Vector2i(x, y), true)
	for y in range(29, 32):
		for x in range(15, 25):
			_path_raw(Vector2i(x, y), true)
	for c: Array in [["flowers", 18, 38], ["flowers", 21, 38], ["tree", 17, 36], ["tree", 22, 36], ["lamp", 18, 34], ["lamp", 21, 34], ["bin", 18, 33]]:
		place(c[0], Vector2i(c[1], c[2]), 0, true)
	paths_changed()


func _path_raw(c: Vector2i, on: bool) -> void:
	path[c.y * N + c.x] = 1 if on else 0


func can_path(c: Vector2i) -> bool:
	return inside(c) and building_at(c) == null and not low.has(c) and not is_path(c)


func set_path(c: Vector2i, on: bool) -> void:
	_path_raw(c, on)


func paths_changed() -> void:
	_dist.clear()
	for y in N:
		for x in N:
			_img.set_pixel(x, y, Color(1.0 if path[y * N + x] else 0.0, _glow[y * N + x], 0))
	_tex.update(_img)
	for k: Vector2i in litter.keys():
		if not is_path(k):
			litter.erase(k)
			_litter_dirty = true
	changed.emit()


## Entfernungskarte zu einer Wegkachel (Breitensuche, wird gemerkt).
func dist(target: Vector2i) -> PackedInt32Array:
	if _dist.has(target):
		return _dist[target]
	var d := PackedInt32Array()
	d.resize(N * N)
	d.fill(-1)
	if is_path(target):
		var q := PackedInt32Array([target.y * N + target.x])
		d[q[0]] = 0
		var i := 0
		while i < q.size():
			var a := q[i]
			i += 1
			var x := a % N
			var v := d[a] + 1
			if x < N - 1 and path[a + 1] == 1 and d[a + 1] < 0:
				d[a + 1] = v
				q.push_back(a + 1)
			if x > 0 and path[a - 1] == 1 and d[a - 1] < 0:
				d[a - 1] = v
				q.push_back(a - 1)
			if a + N < N * N and path[a + N] == 1 and d[a + N] < 0:
				d[a + N] = v
				q.push_back(a + N)
			if a >= N and path[a - N] == 1 and d[a - N] < 0:
				d[a - N] = v
				q.push_back(a - N)
	if _dist.size() > 170:
		_dist.clear()
	_dist[target] = d
	return d


func step_toward(c: Vector2i, target: Vector2i) -> Vector2i:
	var d := dist(target)
	var best := c
	var bd := d[c.y * N + c.x]
	if bd < 0:
		return c
	var off := randi() % 4
	for k in 4:
		var q := c + DIRS[(k + off) % 4]
		if inside(q):
			var v := d[q.y * N + q.x]
			if v >= 0 and v < bd:
				bd = v
				best = q
	return best


func connected(b: Building) -> bool:
	var g := b.gate()
	return is_path(g) and dist(GATE_CELLS[0])[g.y * N + g.x] >= 0


# --- Bauen ---------------------------------------------------------------------

## Leerer Text = passt.
func can_place(id: String, o: Vector2i, rot: int) -> String:
	var d := Catalog.item(id)
	var s := Building.rotated_size(d, rot)
	for y in s.y:
		for x in s.x:
			var c := o + Vector2i(x, y)
			if not inside(c):
				return "Das ragt über den Zaun!"
			if building_at(c) != null:
				return "Hier steht schon etwas!"
			if is_path(c):
				return "Hier ist ein Weg!"
			if low.has(c):
				return "Hier fährt die Achterbahn!"
			for b in buildings:
				if b is Coaster and (b as Coaster).track and _track_hits(b as Coaster, c, float(d.h)):
					return "Hier fährt die Achterbahn!"
	if d.cat != "deco":
		var g := Building.gate_of(d, o, rot)
		if not inside(g) or building_at(g) != null or low.has(g):
			return "Vor dem Eingang ist kein Platz!"
	if id == "coaster":
		# links und rechts kommt die Strecke ganz niedrig aus dem Bahnhof
		for side: float in [-1.0, 1.0]:
			var c := cell_of(Building.center_of(o, s) + Basis(Vector3.UP, rot * PI * 0.5) * Vector3(side * (d.w + 1.0), 0, CoasterTrack.STATION_Z))
			if not inside(c) or is_path(c) or building_at(c) != null:
				return "Links und rechts braucht die Raupe freie Wiese!"
	return ""


func _track_hits(co: Coaster, c: Vector2i, h: float) -> bool:
	for p in co.track.pos:
		if p.y < h + 0.7 and Park.cell_of(p) == c:
			return true
	return false


## Einzige Stelle, die weiß, welche Klasse zu welchem Bauteil gehört.
static func make(id: String) -> Building:
	match id:
		"carousel": return Carousel.new()
		"ferris": return FerrisWheel.new()
		"whale": return WhaleSwing.new()
		"frog": return FrogTower.new()
		"coaster": return Coaster.new()
		"jelly": return JellySwing.new()
		"cups": return TeaCups.new()
		"bumper": return BumperCrabs.new()
		"slide": return TowerSlide.new()
		"ghost": return GhostHouse.new()
		"flume", "raft", "splash", "mouse", "train", "cycle": return PathRide.new()
		"sled": return SledRide.new()
		"octo": return OctoRide.new()
		"disco": return DiscoRide.new()
		"balloons": return BalloonRide.new()
		"bees": return BeeRide.new()
		"space": return SpaceRide.new()
		"panda": return PandaRide.new()
		"prop": return PropRide.new()
		"volcano": return VolcanoRide.new()
		"giraffe": return GiraffeRide.new()
		"washer": return WasherRide.new()
		"rollpizza": return PizzaRide.new()
		"bus": return BusRide.new()
		"fun": return FunHouse.new()
	return Shop.new() if Catalog.item(id).cat in ["shop", "game"] else Building.new()


func place(id: String, o: Vector2i, rot: int, free := false) -> Building:
	var d := Catalog.item(id)
	if not free:
		Game.pay(d.cost)
	var b := make(id)
	b.setup(self, id, o, rot)
	add_child(b)
	buildings.push_back(b)
	_glow_dirty = true
	for c in b.cells():
		occ[c.y * N + c.x] = b
	if d.cat == "deco":
		_deco_dirty = true
		_add_beauty(b, 1.0)
	else:
		var g := b.gate()
		if inside(g) and not is_path(g) and building_at(g) == null:
			set_path(g, true)
			paths_changed()
	changed.emit()
	return b


func remove(b: Building, refund := true) -> void:
	if b is Ride:
		(b as Ride).evacuate()
	if b is Coaster:
		for c: Vector2i in low.keys():
			if low[c] == b:
				low.erase(c)
	crowd.forget(b)
	for c in b.cells():
		occ[c.y * N + c.x] = null
	buildings.erase(b)
	_glow_dirty = true
	if b.def.cat == "deco":
		_deco_dirty = true
		_add_beauty(b, -1.0)
	if refund:
		Game.earn(int(b.def.cost) / 2)
		Game.earned -= int(b.def.cost) / 2
	b.queue_free()
	changed.emit()


func _add_beauty(b: Building, f: float) -> void:
	var v: float = b.def.get("beauty", 0) * f
	for y in range(-3, 4 + b.size.y - 1):
		for x in range(-3, 4 + b.size.x - 1):
			var c := b.origin + Vector2i(x, y)
			if inside(c):
				beauty[c.y * N + c.x] += v / (1.0 + maxf(absf(x), absf(y)))


func update_low(co: Coaster) -> void:
	for c: Vector2i in low.keys():
		if low[c] == co:
			low.erase(c)
	if co.finished_track:
		var own := co.cells()
		for c: Vector2i in co.track.low_cells():
			if not own.has(c):
				low[c] = co


# --- Zählen für Aufgaben --------------------------------------------------------

func count(id: String) -> int:
	var n := 0
	for b in buildings:
		if b.id == id:
			n += 1
	return n


func count_open(id: String) -> int:
	var n := 0
	for b in buildings:
		if b.id == id and (not b is Coaster or (b as Coaster).finished_track):
			n += 1
	return n


## Startdeko zählt nicht mit.
func count_cat(cat: String, open_only := false) -> int:
	var n := 0
	for b in buildings:
		if b.def.cat == cat and (not open_only or connected(b) and (not b is Coaster or (b as Coaster).finished_track)):
			n += 1
	return maxi(0, n - 7) if cat == "deco" else n


## Wie viele verschiedene Bauteile einer Sorte angeschlossen sind.
## Wie viele verschiedene Fahrgeschäfte einer Gruppe sind offen?
func count_group(g: String) -> int:
	var k := {}
	for b in buildings:
		if b is Ride and b.is_open() and b.def.get("group", "") == g:
			k[b.id] = true
	return k.size()


func count_kinds(cat: String) -> int:
	var k := {}
	for b in buildings:
		if b.def.cat == cat and connected(b) and (not b is Coaster or (b as Coaster).finished_track):
			k[b.id] = true
	return k.size()


func count_loops() -> int:
	var n := 0
	for b in buildings:
		if b is Coaster and (b as Coaster).finished_track:
			n += (b as Coaster).track.loops
	return n


# --- Müll ----------------------------------------------------------------------

func add_litter(c: Vector2i, p: Vector3, kind: String) -> void:
	if not is_path(c):
		return
	# Müllmonster in der Nähe schluckt alles
	if kind == "cup":
		for y in range(-4, 5):
			for x in range(-4, 5):
				var b := building_at(c + Vector2i(x, y))
				if b != null and b.id == "bin":
					return
	if not litter.has(c):
		litter[c] = []
	if litter[c].size() < 4:
		litter[c].push_back({"p": p, "kind": kind, "r": randf() * TAU})
		_litter_dirty = true


func clean(c: Vector2i) -> void:
	if litter.erase(c):
		_litter_dirty = true


func litter_count() -> int:
	var n := 0
	for k: Vector2i in litter:
		n += litter[k].size()
	return n


# --- Ablauf --------------------------------------------------------------------

func _process(dt: float) -> void:
	dt = minf(dt, 0.1) * Game.speed
	var left := dt
	while left > 0.0001:
		var h := minf(left, 0.05)
		left -= h
		for b in buildings:
			b.tick(h)
		crowd.tick(h)
		staff.tick(h)
	crowd.draw()
	staff.draw()
	if _deco_dirty:
		_deco_dirty = false
		_draw_deco()
	if _glow_dirty:
		_glow_dirty = false
		_light_map()
	if _litter_dirty:
		_litter_dirty = false
		_draw_litter()
	_mission_t -= dt
	if _mission_t <= 0.0:
		_mission_t = 0.5
		Game.check_mission()
		for b in buildings:
			if b.def.cat == "deco":
				continue
			if b is Ride and (b as Ride).state == Ride.BROKEN:
				b.mark("repair")
			elif not connected(b):
				b.mark("path")
			elif b is Coaster and not (b as Coaster).finished_track:
				b.mark("magic")
			else:
				b.mark("")


## Lichtschein auf dem Boden (nur nachts sichtbar).
func _light_map() -> void:
	_glow.fill(0.0)
	for b in buildings:
		var r := 0.0
		if b.id == "lamp":
			r = 3.6
		elif b.def.cat in ["shop", "game"]:
			r = 2.6
		elif b.def.cat == "ride":
			r = maxf(b.size.x, b.size.y) * 0.5 + 2.0
		if r <= 0.0:
			continue
		var m := Vector2(b.origin) + Vector2(b.size) * 0.5 - Vector2(0.5, 0.5)
		for y in range(maxi(0, int(m.y - r)), mini(N, int(m.y + r) + 2)):
			for x in range(maxi(0, int(m.x - r)), mini(N, int(m.x + r) + 2)):
				var f := maxf(0.0, 1.0 - m.distance_to(Vector2(x, y)) / r)
				_glow[y * N + x] = minf(1.0, _glow[y * N + x] + f * f * 1.2)
	for y in N:
		for x in N:
			_img.set_pixel(x, y, Color(1.0 if path[y * N + x] else 0.0, _glow[y * N + x], 0))
	_tex.update(_img)


func _draw_deco() -> void:
	var by := {}
	for b in buildings:
		if b.def.cat == "deco":
			if not by.has(b.id):
				by[b.id] = []
			by[b.id].push_back(b.transform)
	for id: String in Catalog.ids("deco"):
		var list: Array = by.get(id, [])
		if not _deco_mm.has(id):
			if list.is_empty():
				continue
			_deco_mm[id] = world.multi(Catalog.mesh("deco_" + id), [])
		var mm: MultiMesh = _deco_mm[id].multimesh
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])


func _draw_litter() -> void:
	for kind: String in ["cup", "rainbow"]:
		if not _litter_mm.has(kind):
			_litter_mm[kind] = world.multi(Catalog.mesh("litter_" + kind), [], false)
		var list := []
		for c: Vector2i in litter:
			for l: Dictionary in litter[c]:
				if l.kind == kind:
					list.push_back(Transform3D(Basis(Vector3.UP, l.r), l.p))
		var mm: MultiMesh = _litter_mm[kind].multimesh
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])


# --- Speichern -----------------------------------------------------------------

func to_dict() -> Dictionary:
	var p := []
	for i in N * N:
		if path[i]:
			p.push_back(i)
	return {"path": p, "b": buildings.map(func(b: Building) -> Dictionary: return b.to_dict()), "staff": staff.to_dict(), "guests": crowd.list.size() - (1 if crowd.player else 0)}


func from_dict(d: Dictionary) -> void:
	for i: float in d.path:
		path[int(i)] = 1
	paths_changed()
	for e: Dictionary in d.b:
		if not Catalog.ITEMS.has(e.id):
			continue
		var b := place(e.id, Vector2i(int(e.x), int(e.y)), int(e.r), true)
		b.from_dict(e)
	for b in buildings:
		if b is Coaster:
			(b as Coaster).rebuild()
			update_low(b as Coaster)
	staff.from_dict(d.get("staff", {}))
	crowd.prefill(int(d.get("guests", 0)))
