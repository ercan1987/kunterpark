class_name Park
extends Node3D
## Das Bauraster: Wege, Gebäude, Deko, Müll und Wegfindung.

signal changed

const N := 104                     ## so groß ist der Speicher, bebaubar ist nur „area“
const OFF := Vector2i(32, 64)      ## Kachel (0, 0) ist die Ecke der Startinsel, neue Insel hat auch Minus-Kacheln
const LANDS := 5                    ## so oft lässt sich die Insel vergrößern
const LAND_COST: Array[int] = [0, 60000, 200000, 600000, 1500000, 3500000]
const GATE_CELLS: Array[Vector2i] = [Vector2i(19, 39), Vector2i(20, 39)]
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

static var area := Rect2i(0, 0, 40, 40)
static var land := 0               ## Inselstufe 0 bis LANDS

var path := PackedByteArray()
var occ: Array[Building] = []
var low := {}                     ## Kachel -> Coaster mit niedriger Strecke
var street := {}                  ## Wegkachel -> Bank, Laterne … am Rand
var benches: Array[Building] = [] ## alles, worauf man sitzen kann
var beauty := PackedFloat32Array()
var buildings: Array[Building] = []
var litter := {}                  ## Kachel -> Array[{p, kind, r}]
var bins := {}                    ## Müllmonster -> wie voll
var wet := {}                     ## frisch gewischte Kacheln -> Restzeit
var crowd: Crowd
var staff: Staff
var rascals: Rascals
var cams: Cams
var world: World
var director: Director
var buzz: Buzz                     ## Ruf und Werbung
var trouble: Trouble
var meet: Meet
var desk: Desk
var outside: Outside
var themes: Themes
var parade: Parade
var research: Research
var league: League
var rank: Rank
var tour: Tour                      ## nur in einem Reisepark
static var zone := Rect2i()        ## nur dieses Stück gehört uns (Reisepark), leer = die ganze Insel
var pet: Pet
var play: Play                     ## Abenteuer im Besuchermodus
var tale: TaleStage                ## Laternenturm und wartende Figuren der Geschichte
var season: Season
var _zones_dirty := true

var _dist := {}
var _img: Image
var _tex: ImageTexture
var _deco_mm := {}
var _litter_mm := {}
var _glow := PackedFloat32Array()
var _deco_dirty := true
var _posts: Array = []            ## Bahnen, deren Stützen neu gestellt werden, eine je Bild
var _aside := {}                  ## Deko, die einer Strecke gerade Platz macht
var _litter_dirty := true
var _glow_dirty := true
var _mission_t := 0.0


func _init() -> void:
	set_land(0)
	path.resize(N * N)
	occ.resize(N * N)
	beauty.resize(N * N)
	_glow.resize(N * N)


func _ready() -> void:
	Game.park = self
	_img = Image.create(N, N, false, Image.FORMAT_RGB8)
	_tex = ImageTexture.create_from_image(_img)
	world.ground_mat.set_shader_parameter("paths", _tex)
	themes = Themes.new(self)
	research = Research.new(self)
	league = League.new(self)
	rank = Rank.new(self)
	Game.did.connect(rank.did)
	Game.mission_done.connect(func(_t: String, _r: int) -> void: rank.add(36.0))
	parade = Parade.new()
	add_child(parade)
	parade.setup(self)
	desk = Desk.new()
	add_child(desk)
	desk.setup(self)
	outside = Outside.new()
	add_child(outside)
	outside.setup(self)
	world.outside = outside
	crowd = Crowd.new()
	crowd.park = self
	add_child(crowd)
	add_child(LostGuide.new(self))
	pet = Pet.new(self)
	add_child(pet)
	season = Season.new(self)
	staff = Staff.new()
	staff.park = self
	add_child(staff)
	rascals = Rascals.new(self)
	add_child(rascals)
	cams = Cams.new(self)
	add_child(cams)
	trouble = Trouble.new(self)
	buzz = Buzz.new(self)
	director = Director.new()
	director.park = self
	add_child(director)
	add_child(season)
	play = Play.new(self)
	add_child(play)
	add_child(PalFriend.new(self))
	director.weather_changed.connect(func(k: String) -> void: world.weather = k)
	world.on_ferry = crowd.ferry_arrived
	world.crowd = crowd


# --- Raster --------------------------------------------------------------------

static func cell_of(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x * 0.5 + 20.0), floori(p.z * 0.5 + 20.0))


## Wie viel länger bleiben die Gäste, weil die Insel größer ist? 1 bis 1.9
func roomy() -> float:
	return 1.0 + 0.18 * land


static func pos_of(c: Vector2i) -> Vector3:
	return Vector3((c.x + 0.5) * 2.0 - 40.0, 0, (c.y + 0.5) * 2.0 - 40.0)


## Platz einer Kachel in den Listen.
static func ix(c: Vector2i) -> int:
	return (c.y + OFF.y) * N + c.x + OFF.x


static func at_ix(i: int) -> Vector2i:
	return Vector2i(i % N - OFF.x, i / N - OFF.y)


static func set_land(l: int) -> void:
	land = clampi(l, 0, LANDS)
	var g := Island.GROW[land]
	area = Rect2i(-g, -2 * g, 40 + 2 * g, 40 + 2 * g)
	if zone.has_area():
		area = area.intersection(zone)


## Nächster Punkt, an dem jemand laufen darf: im Park oder vor dem Tor.
static func clamp_free(p: Vector3) -> Vector3:
	return Vector3(clampf(p.x, -60, 60), p.y, clampf(p.z, 37.0, 104.0)) if p.z > 37.0 else clamp_pos(p)


## Nächster Punkt im bebaubaren Gebiet.
static func clamp_pos(p: Vector3, edge := 3.0) -> Vector3:
	var g := Island.GROW[land] * 2.0
	return Vector3(clampf(p.x, -40.0 - g + edge, 40.0 + g - edge), p.y, clampf(p.z, -40.0 - g * 2.0 + edge, 40.0 - edge))


## Kachel aus fremder Hand (Code, Mitspieler), sicher innerhalb des Speichers.
static func safe(x: Variant, y: Variant) -> Vector2i:
	return Vector2i(Share._n(x, -OFF.x, N - OFF.x - 1), Share._n(y, -OFF.y, N - OFF.y - 1))


static func inside(c: Vector2i) -> bool:
	return area.has_point(c)


func is_path(c: Vector2i) -> bool:
	return inside(c) and path[ix(c)] == 1


var lifted: Building                ## wird gerade versetzt und steht so lange niemandem im Weg


func building_at(c: Vector2i) -> Building:
	var b: Building = occ[ix(c)] if inside(c) else null
	return b if b != lifted else null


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
	path[ix(c)] = 1 if on else 0


## Urwaldpflanzen dürfen überbaut werden, sie werden dabei gerodet.
static func wild(b: Building) -> bool:
	return b != null and Game.isle == "jungle" and b.id in ["palm", "tree", "fern", "bamboo", "bloom"]


## Kleine Deko auf einem Feld (Bäume, Büsche, Blumen, Laternen …) steht einer Achterbahn nie im Weg: Sie geht von selbst zur Seite.
static func gives_way(b: Building) -> bool:
	return b != null and b.def.cat == "deco" and b.size == Vector2i.ONE and not b.on_way and not b is Landmark and not b.def.has("fixed")


## Beim Ziehen einer Strecke: Was im Weg wäre, ist so lange unsichtbar.
func make_way(list: Dictionary) -> void:
	if list.is_empty() and _aside.is_empty():
		return
	for b: Variant in _aside:
		if is_instance_valid(b) and not list.has(b):
			(b as Building).visible = true
	for b: Building in list:
		b.visible = false
	_aside = list.duplicate()
	_deco_dirty = true


func clear_wild(c: Vector2i) -> void:
	var b := building_at(c)
	if wild(b):
		Fx.burst(self, b.position + Vector3.UP * 0.8, "dust", 0.8)
		remove(b, false)


func can_path(c: Vector2i) -> bool:
	return inside(c) and (building_at(c) == null or wild(building_at(c))) and not low.has(c) and not is_path(c)


func set_path(c: Vector2i, on: bool) -> void:
	if on:
		clear_wild(c)
	_path_raw(c, on)


## Was steht hier, egal ob auf der Wiese oder am Wegrand?
func thing_at(c: Vector2i) -> Building:
	return street[c] if street.has(c) else building_at(c)


func paths_changed() -> void:
	for k: Vector2i in street.keys():
		if not is_path(k):
			remove(street[k])
	_dist.clear()
	_paint_map()
	for k: Vector2i in litter.keys():
		if not is_path(k):
			litter.erase(k)
			_litter_dirty = true
	changed.emit()


## Wege (r), Lichtschein (g) und bebaute Felder (b) für den Boden-Shader.
func _paint_map() -> void:
	var b := PackedByteArray()
	b.resize(N * N * 3)
	for i in N * N:
		if path[i]:
			b[i * 3] = 255
		b[i * 3 + 1] = int(_glow[i] * 255.0)
	for x in buildings:
		if x.def.cat != "deco":
			for c in x.cells():
				b[ix(c) * 3 + 2] = 255
	_img.set_data(N, N, false, Image.FORMAT_RGB8, b)
	_tex.update(_img)


## Entfernungskarte zu einer Wegkachel (Breitensuche, wird gemerkt).
func dist(target: Vector2i) -> PackedInt32Array:
	if _dist.has(target):
		return _dist[target]
	var d := PackedInt32Array()
	d.resize(N * N)
	d.fill(-1)
	if is_path(target):
		var q := PackedInt32Array([ix(target)])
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
	if _dist.size() > 420:
		for k: Vector2i in _dist.keys().slice(0, 120):      # die ältesten raus, nicht alle auf einmal
			_dist.erase(k)
	_dist[target] = d
	fresh += 1
	return d


var fresh := 0                     ## in diesem Bild neu gerechnete Karten, setzt Crowd zurück

## Wie dist(), aber leer, wenn in diesem Bild schon genug gerechnet wurde. Sonst stockt es in großen Parks nach jedem neuen Weg.
func dist_soon(target: Vector2i) -> PackedInt32Array:
	return dist(target) if fresh < 5 or _dist.has(target) else PackedInt32Array()


func step_toward(c: Vector2i, target: Vector2i) -> Vector2i:
	var d := dist(target)
	var best := c
	var bd := d[ix(c)]
	if bd < 0:
		return c
	var off := randi() % 4
	for k in 4:
		var q := c + DIRS[(k + off) % 4]
		if inside(q):
			var v := d[ix(q)]
			if v >= 0 and v < bd:
				bd = v
				best = q
	return best


func connected(b: Building) -> bool:
	var g := b.gate()
	return is_path(g) and dist(GATE_CELLS[0])[ix(g)] >= 0


# --- Bauen ---------------------------------------------------------------------

## Leerer Text = passt.
func can_place(id: String, o: Vector2i, rot: int) -> String:
	var d := Catalog.item(id)
	var s := Building.rotated_size(d, rot)
	if Isles.forbids(id) != "" and (lifted == null or lifted.id != id):
		return Isles.forbids(id)
	if id in Catalog.STREET and is_path(o):
		if street.has(o) and street[o] != lifted:
			return "Hier steht schon etwas!"
		if o in GATE_CELLS:
			return "Das Tor muss frei bleiben!"
		for b in buildings:
			if b.def.cat != "deco" and b.gate() == o:
				return "Vor dem Eingang muss Platz bleiben!"
		return ""
	for y in s.y:
		for x in s.x:
			var c := o + Vector2i(x, y)
			if not inside(c):
				return "Das ragt über den Zaun!"
			if building_at(c) != null and (d.cat == "deco" and s == Vector2i.ONE or not wild(building_at(c))):
				return "Hier steht schon etwas!"
			if is_path(c) and not (lifted and c == lifted.gate() and _lone(c)):
				return "Hier ist ein Weg!"
			if _low_busy(c):
				return "Hier fährt schon eine Bahn!"
	if Clearance.under(self, id, Building.center_of(o, s), rot * PI * 0.5, (lifted as Ride).tall if lifted is Ride else 1):
		return "Hier fährt schon eine Bahn!"
	if d.cat != "deco":
		var g := Building.gate_of(d, o, rot)
		if not inside(g) or building_at(g) != null and not wild(building_at(g)) or _low_busy(g):
			return "Vor dem Eingang ist kein Platz!"
	if d.has("style"):
		# links und rechts kommt die Strecke ganz niedrig aus dem Bahnhof
		for side: float in [-1.0, 1.0]:
			var c := cell_of(Building.center_of(o, s) + Basis(Vector3.UP, rot * PI * 0.5) * Vector3(side * (d.w + 1.0), 0, CoasterTrack.STATION_Z))
			if not inside(c) or is_path(c) or building_at(c) != null and not gives_way(building_at(c)):
				return "Links und rechts braucht die Bahn freie Wiese!"
	return ""


## Fährt hier dicht über dem Boden ein Zug? Die Strecke, die gerade versetzt wird, zählt nicht.
func _low_busy(c: Vector2i) -> bool:
	var t: Variant = low.get(c)
	return low.has(c) and (lifted == null or not is_same(t, lifted) and not (t is TrackExtra and (t as TrackExtra).ride == lifted))


## Alle frei gebauten Strecken, auch die Zusatzstrecken an festen Bahnen.
func tracks() -> Array[Coaster]:
	var o: Array[Coaster] = []
	for b in buildings:
		if b is Coaster:
			o.push_back(b)
		elif b is PathRide and (b as PathRide).extra and is_instance_valid((b as PathRide).extra):
			o.push_back((b as PathRide).extra)
	return o


## Einzige Stelle, die weiß, welche Klasse zu welchem Bauteil gehört.
static func make(id: String) -> Building:
	if Catalog.item(id).has("mark"):
		return Landmark.new()
	match id:
		"carousel": return Carousel.new()
		"ferris": return FerrisWheel.new()
		"whale": return WhaleSwing.new()
		"frog": return FrogTower.new()
		"coaster", "mono", "river": return Coaster.new()
	if CoasterTypes.has(id):
		return Coaster.new()
	match id:
		"jelly": return JellySwing.new()
		"cups": return TeaCups.new()
		"bumper": return BumperCrabs.new()
		"slide": return TowerSlide.new()
		"ghost": return GhostHouse.new()
		"flume", "raft", "splash", "mouse", "train", "cycle", "caravan", "bob", "zip", "comet", "pyramid", "oasis", "husky", "skate", "skilift", "ape", "croc", "falls", "storm", "drake", "moby", "turtles", "subs", "trex", "lavaboat", "raptors", "ghosttrain", "slimetub", "toytrain", "cocoaride": return PathRide.new()
		"brooms", "kettles", "hisscat", "booers", "spinni", "hattower", "batswing", "baubles", "cookietin", "hopdeer", "jackbox", "xmaspyr", "nutcracker", "bellswing": return KitRide.new()
		"witchhouse": return WitchHouse.new()
		"santahouse": return SantaHouse.new()
		"seahorses": return SeahorseRide.new()
		"medusa": return MedusaRide.new()
		"clams": return ClamRide.new()
		"manta": return MantaRide.new()
		"puffer": return PufferRide.new()
		"kraken": return KrakenRide.new()
		"wreck": return WreckCave.new()
		"dinos": return DinoRide.new()
		"pteros": return PteroRide.new()
		"eggs": return EggRide.new()
		"bronto": return BrontoRide.new()
		"horns": return HornRide.new()
		"geysers": return GeyserRide.new()
		"fossil": return FossilCave.new()
		"scarab": return ScarabRide.new()
		"genie": return LampRide.new()
		"snake": return SnakeRide.new()
		"funnel": return FunnelRide.new()
		"cactus": return CactusHop.new()
		"fennek": return FennekCave.new()
		"iglu": return IgluCave.new()
		"angler": return AnglerRide.new()
		"polar": return PolarRide.new()
		"snowtower": return SnowTower.new()
		"aurora": return AuroraRide.new()
		"toucan": return ToucanRide.new()
		"jumbo": return JumboRide.new()
		"chameleon": return ChameleonRide.new()
		"treetop": return TreetopRide.new()
		"temple": return TempleCave.new()
		"unicorns": return UnicornRide.new()
		"moonlift": return MoonLift.new()
		"lambs": return LambRide.new()
		"airship": return AirshipRide.new()
		"windmill": return PinwheelRide.new()
		"dreamland": return DreamCave.new()
		"floe", "lily", "dream": return OrbitRide.new()
		"carpet": return CarpetRide.new()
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
		"stage", "puppet": return StageRide.new()
	if id == "lab":
		return Lab.new()
	if id == "crew":
		return CrewHouse.new()
	match Catalog.item(id).cat:
		"hotel": return AirPad.new() if id == "travel_zeppelin" else Hotel.new()
	return Shop.new() if Catalog.item(id).cat in ["shop", "game"] else Building.new()


func place(id: String, o: Vector2i, rot: int, free := false) -> Building:
	var d := Catalog.item(id)
	if not free:
		Game.pay(d.cost)
		rank.built(id)
	var b := make(id)
	b.setup(self, id, o, rot)
	if id in Catalog.STREET and is_path(o):
		b.on_way = true
		b.transform = Building.way_spot(o, rot)
		street[o] = b
	for c in b.cells():
		clear_wild(c)
	if d.cat != "deco":
		clear_wild(b.gate())
	add_child(b)
	buildings.push_back(b)
	_glow_dirty = true
	if not b.on_way:
		for c in b.cells():
			occ[ix(c)] = b
	if Guest.SEATS.has(id):
		benches.push_back(b)
	if id == "bin":
		bins[b] = 0
		_litter_dirty = true
	if d.cat == "deco":
		_deco_dirty = true
		_add_beauty(b, 1.0)
		if b is Landmark:
			themes.marks.push_back(b)
			_zones_dirty = true
	else:
		_deco_dirty = true
		var g := b.gate()
		if inside(g) and not is_path(g) and building_at(g) == null:
			set_path(g, true)
			paths_changed()
	changed.emit()
	return b


func remove(b: Building, refund := true) -> void:
	if b is Ride:
		(b as Ride).evacuate()
	if b is Coaster or b is PathRide and (b as PathRide).extra:
		var t: Coaster = b as Coaster if b is Coaster else (b as PathRide).extra
		for c: Vector2i in low.keys():
			if low[c] == t:
				low.erase(c)
	for c: Vector2i in low.keys():
		if is_same(low[c], b):
			low.erase(c)
	crowd.forget(b)
	if b is CrewHouse:
		b.clear_out()
	if b.on_way:
		street.erase(b.origin)
	else:
		for c in b.cells():
			occ[ix(c)] = null
	benches.erase(b)
	buildings.erase(b)
	if bins.erase(b):
		_litter_dirty = true
	_glow_dirty = true
	if b.def.cat == "deco":
		_deco_dirty = true
		_add_beauty(b, -1.0)
		if b is Landmark:
			themes.marks.erase(b)
			_zones_dirty = true
	else:
		_deco_dirty = true
	if refund:
		Game.earn(int(b.def.cost) / 2)
		Game.earned -= int(b.def.cost) / 2
	b.queue_free()
	changed.emit()


## Ein einzelnes Wegstück ohne Anschluss?
func _lone(c: Vector2i) -> bool:
	if not is_path(c) or c in GATE_CELLS or street.has(c):
		return false
	for q: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if is_path(c + q):
			return false
	return true


## Kann man das gerade versetzen? Leerer Text = ja.
func why_stuck(b: Building) -> String:
	if b.works > 0.0:
		return "Hier wird gerade umgebaut. Danach kannst du es versetzen."
	if b is Ride and (b as Ride).state == Ride.BROKEN or b is Shop and (b as Shop).broken:
		return "Das ist kaputt. Repariere es zuerst, dann kannst du es versetzen."
	return ""


## Stellt einen Bau woanders hin, mit allem, was dazugehört: Stufe, Höhe, Preis, Name, Farbe, Zahlen und der selbst gebauten Strecke.
## Passt die Strecke am neuen Platz nicht, bleibt alles, wie es war (Ergebnis null).
func move(b: Building, o: Vector2i, rot: int) -> Building:
	var d := b.to_dict()
	var was := [b.origin, b.rot]
	var from := Transform3D(Basis(Vector3.UP, b.rot * PI * 0.5), Building.center_of(b.origin, b.size))
	var id := b.id
	var door := b.gate()
	lifted = null
	b.clear_out()
	remove(b, false)
	if d.has("cl") and Catalog.item(id).cat != "deco" and _lone(door):      # das Stück Weg vor der alten Tür führt nirgends hin
		set_path(door, false)
		paths_changed()
	var n := _set_down(id, o, rot, d, from)
	if n == null:
		_set_down(id, was[0], was[1], d, from, true)
	return n


func _set_down(id: String, o: Vector2i, rot: int, d: Dictionary, from: Transform3D, must := false) -> Building:
	var e := d.duplicate(true)
	var gate := Building.gate_of(Catalog.item(id), o, rot)
	var had := is_path(gate)
	var n := place(id, o, rot, true)
	if e.has("pts"):
		var go := Transform3D(Basis(Vector3.UP, n.rot * PI * 0.5), n.position) * from.affine_inverse()
		for q: Array in e.pts:
			var p := go * Vector3(q[0], q[1], q[2])
			q[0] = p.x
			q[1] = p.y
			q[2] = p.z
	n.from_dict(e)
	var t: Coaster = n as Coaster if n is Coaster else (n as PathRide).extra if n is PathRide else null
	if t and not t.points.is_empty():
		var done: bool = not n is Coaster or (n as Coaster).finished_track
		if t is TrackExtra:
			(t as TrackExtra).revive()
		else:
			t.rebuild()
		if done and not t.valid() and CoasterTrack.heal(t):
			t.rebuild()
		if done and not t.valid() and not must:
			remove(n, false)
			if not had and is_path(gate) and building_at(gate) == null:
				set_path(gate, false)
				paths_changed()
			return null
		if done:
			t.finished_track = true
			t.paid += t.rest_price()
		if t is TrackExtra:
			(t as TrackExtra).ride.reroute()
		update_low(t)
	return n


func _add_beauty(b: Building, f: float) -> void:
	var v: float = b.def.get("beauty", 0) * f
	for y in range(-3, 4 + b.size.y - 1):
		for x in range(-3, 4 + b.size.x - 1):
			var c := b.origin + Vector2i(x, y)
			if inside(c):
				beauty[ix(c)] += v / (1.0 + maxf(absf(x), absf(y)))


## Fertige Strecke anmelden. Kleine Deko, durch die sie fährt, verschwindet endgültig, selbst Gekauftes wird voll erstattet.
func update_low(co: Coaster, pay := false) -> void:
	for c: Vector2i in low.keys():
		if low[c] == co:
			low.erase(c)
	make_way({})
	if world.wilds:
		world.wilds.follow()
	if co.finished_track:
		var n := 0
		var back := 0
		for b: Variant in co.track.soft:
			if is_instance_valid(b) and b in buildings:
				if pay and not wild(b):
					n += 1
					back += int((b as Building).def.cost)
				remove(b, false)
		co.track.soft.clear()
		if n > 0:
			Game.earn(back)
			Game.earned -= back
			Game.toast.emit(Loc.f("%s Platz gemacht. Du bekommst %d Münzen zurück.", ["Eine Deko hat" if n == 1 else Loc.f("%d Dekos haben", n), back]), "forest")
		var own := co.cells()
		for c: Vector2i in co.track.low_cells():
			if not own.has(c):
				low[c] = co
	# Stützen anderer Bahnen rücken beiseite, wo jetzt ein Zug fährt
	for t in tracks():
		if t != co and not t in _posts:
			_posts.push_back(t)


## Die Insel wächst um eine Stufe.
func buy_land() -> bool:
	if land >= LANDS or not Game.can_pay(LAND_COST[land + 1]):
		return false
	Game.pay(LAND_COST[land + 1])
	set_land(land + 1)
	world.grow_land(land)
	outside._net()
	paths_changed()
	return true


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


func count_hotels() -> int:
	return buildings.filter(func(b: Building) -> bool: return b is Hotel and connected(b)).size()


func count_travel() -> int:
	return outside.count() + count("travel_zeppelin")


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

func add_litter(c: Vector2i, p: Vector3, kind: String, own := false) -> void:
	if not is_path(c):
		return
	if not litter.has(c):
		litter[c] = []
	if litter[c].size() < 5:
		litter[c].push_back({"p": p, "kind": kind if kind in LITTER else "paper", "r": randf() * TAU})
		if own:
			litter[c][-1]["own"] = true
		_litter_dirty = true


## Der Wind weht Haufen auf die Wege.
func storm(kind: String) -> void:
	var ways: Array[Vector2i] = []
	for i in N * N:
		if path[i]:
			ways.push_back(at_ix(i))
	ways.shuffle()
	# was noch vom letzten Mal liegt, trägt der Wind wieder fort
	for c: Vector2i in litter.keys():
		litter[c] = litter[c].filter(func(l: Dictionary) -> bool: return l.kind != kind)
		if litter[c].is_empty():
			litter.erase(c)
	_litter_dirty = true
	for c in ways.slice(0, clampi(ways.size() / 9, 6, 24)):
		add_litter(c, pos_of(c) + Vector3(randf_range(-0.45, 0.45), 0.012, randf_range(-0.45, 0.45)), kind)


func clean(c: Vector2i) -> void:
	for l: Dictionary in litter.get(c, []):
		swept += int(l.kind in WIND)
	if litter.erase(c):
		_litter_dirty = true
		wet[c] = 11.0


const WIND := ["sand", "snow", "vine", "puff", "kelp", "ash", "candy", "wrap"]
var swept := 0                     ## weggefegte Haufen von Sand, Schnee, Ranken oder Wölkchen
const BIN_MAX := 10

## Mit dem Müllmagneten passt doppelt so viel hinein.
func bin_max() -> int:
	return BIN_MAX * (2 if research.has("magnet") else 1)

## Nächstes Müllmonster mit Platz und die Wegkachel davor. Leer, wenn keins in der Nähe ist.
func find_bin(c: Vector2i, reach := 7) -> Dictionary:
	var best := {}
	var bd := reach + 1
	for b: Building in bins:
		if bins[b] >= bin_max():
			continue
		var d := maxi(absi(b.origin.x - c.x), absi(b.origin.y - c.y))
		if d < bd:
			var s := path_beside(b, c)
			if s.x > -900:
				bd = d
				best = {"b": b, "cell": s, "kind": "trash"}
	return best


## Wegkachel neben einem Gebäude, die am nächsten zu c liegt.
func path_beside(b: Building, c: Vector2i) -> Vector2i:
	if b.on_way:
		return b.origin if dist(b.origin)[ix(c)] >= 0 else Vector2i(-999, 0)
	var best := Vector2i(-999, 0)
	var bd := 9999
	for y in range(-1, b.size.y + 1):
		for x in range(-1, b.size.x + 1):
			if (x < 0 or x >= b.size.x) != (y < 0 or y >= b.size.y):
				var q := b.origin + Vector2i(x, y)
				if is_path(q):
					var d := dist(q)[ix(c)]
					if d >= 0 and d < bd:
						bd = d
						best = q
	return best if bd < 24 else Vector2i(-999, 0)


## Das Müllmonster dreht sich hin und sperrt das Maul auf. Gibt zurück, wohin man wirft.
func bin_mouth(b: Building, from: Vector3) -> Vector3:
	var a := atan2(from.x - b.position.x, from.z - b.position.z)
	if not b.has_meta("size"):
		b.set_meta("size", b.scale)
	var z: Vector3 = b.get_meta("size")
	if b.has_meta("gulp") and (b.get_meta("gulp") as Tween).is_valid():
		(b.get_meta("gulp") as Tween).kill()
	var tw := b.create_tween()
	b.set_meta("gulp", tw)
	tw.tween_property(b, "rotation:y", b.rotation.y + angle_difference(b.rotation.y, a), 0.22).set_trans(Tween.TRANS_SINE)
	tw.tween_property(b, "scale", z * Vector3(0.94, 1.12, 0.94), 0.14)
	tw.tween_property(b, "scale", z * Vector3(1.12, 0.88, 1.12), 0.12).set_delay(0.12)
	tw.tween_property(b, "scale", z, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return b.position + Vector3(sin(a) * 0.30, 0.60, cos(a) * 0.30) * z.x


func feed_bin(b: Building) -> void:
	if bins.has(b):
		bins[b] = mini(bin_max(), bins[b] + 1)
		_litter_dirty = true


func empty_bin(b: Building) -> void:
	if bins.has(b):
		bins[b] = 0
		_litter_dirty = true


## Sauberkeit in Prozent. Was der Wind bringt, zählt weniger.
func cleanness() -> float:
	var ways := 0
	for p in path:
		ways += p
	var n := 0.0
	for c: Vector2i in litter:
		for l: Dictionary in litter[c]:
			n += 0.4 if l.kind in WIND else 1.0
	return clampf(100.0 - n * 170.0 / maxf(60.0, ways), 0.0, 100.0)


func litter_count() -> int:
	var n := 0
	for k: Vector2i in litter:
		n += litter[k].size()
	return n


# --- Ablauf --------------------------------------------------------------------

var meter: Array = []              ## [Mikrosekunden Rechnen, Zeichnen, Bilder, seit], nur beim Messen

func _process(dt: float) -> void:
	dt = minf(dt, 0.1) * Game.speed
	var left := dt
	while left > 0.0001:
		var h := minf(left, 0.05)
		left -= h
		for b in buildings:
			if b == lifted:                # hängt gerade am Finger
				continue
			b.tick_works(h)
			b.tick(h)
		staff.tick(h)
		rascals.tick(h)
		cams.tick(h)
		outside.tick(h)
		themes.tick(h)
		parade.tick(h)
		research.tick(h)
	var t0 := Time.get_ticks_usec()
	crowd.tick(dt)
	var t1 := Time.get_ticks_usec()
	crowd.draw()
	if not meter.is_empty():
		meter[0] += t1 - t0
		meter[1] += Time.get_ticks_usec() - t1
		meter[2] += 1
		var ms: int = Time.get_ticks_msec() - meter[3]
		if ms > 4000:
			print(Loc.f("MESSEN Gäste %d: Leute %.1f ms, Zeichnen %.1f ms, %.1f Bilder je Sekunde, Grafikstufe %d", [crowd.list.size(), meter[0] / 1000.0 / meter[2], meter[1] / 1000.0 / meter[2], meter[2] * 1000.0 / ms, Look.level]))
			meter = [0, 0, 0, Time.get_ticks_msec()]
	staff.draw()
	rascals.draw()
	cams.draw()
	while not _posts.is_empty():
		var t: Variant = _posts.pop_back()
		if is_instance_valid(t) and (t as Coaster).stand_again():
			break
	if _deco_dirty:
		_deco_dirty = false
		_draw_deco()
		themes.dress()
	if _zones_dirty:
		_zones_dirty = false
		themes.paint()
	if _glow_dirty:
		_glow_dirty = false
		_light_map()
	for c: Vector2i in wet.keys():
		wet[c] -= dt
		if wet[c] <= 0.0:
			wet.erase(c)
			_litter_dirty = true
	if _litter_dirty:
		_litter_dirty = false
		_draw_litter()
	_wiggle(dt)
	_mission_t -= dt
	if _mission_t <= 0.0:
		_mission_t = 0.5
		Game.check_mission()
		for b in buildings:
			if b.def.cat == "deco":
				if b.id == "bin":
					b.mark("trash" if bins.get(b, 0) >= bin_max() else "")
				continue
			var why := b.shut_reason()
			b.cordon(why)
			if why != "":
				b.mark({"broken": "repair", "dirty": "bubbles", "works": "hammer", "closed": ""}[why])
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
		if b.id in ["lamp", "lantern"]:
			r = 3.6
		elif b.def.cat in ["shop", "game"]:
			r = 2.6
		elif b.def.cat == "ride":
			r = maxf(b.size.x, b.size.y) * 0.5 + 2.0
		if r <= 0.0:
			continue
		var m := Vector2(b.origin) + Vector2(b.size) * 0.5 - Vector2(0.5, 0.5)
		for y in range(floori(m.y - r), floori(m.y + r) + 2):
			for x in range(floori(m.x - r), floori(m.x + r) + 2):
				var c := Vector2i(x, y)
				if inside(c):
					var f := maxf(0.0, 1.0 - m.distance_to(Vector2(x, y)) / r)
					_glow[ix(c)] = minf(1.0, _glow[ix(c)] + f * f * 1.2)
	_paint_map()
	if world.fine:
		world.fine.gather(self)


## Nach dem Wechsel zwischen Cartoon und klassischem Look: Bäume gibt es in zwei Fassungen.
func restyle() -> void:
	for id: String in _deco_mm:
		(_deco_mm[id] as Node).queue_free()
	_deco_mm.clear()
	_draw_deco()
	world.restyle()


func _draw_deco() -> void:
	var by := {}
	for b in buildings:
		if b.def.cat == "deco" and not b is Landmark and not _aside.has(b):
			if not by.has(b.id):
				by[b.id] = []
			by[b.id].push_back(b.transform)
	for id: String in Catalog.ids("deco"):
		var list: Array = by.get(id, [])
		if not _deco_mm.has(id):
			if list.is_empty():
				continue
			_deco_mm[id] = world.multi(Catalog.mesh("deco_" + id), [])
			if ResourceLoader.exists("res://assets/meshes/deco_%s__%s.res" % [id, Catalog.land]) and id != "flowers":
				if Catalog.land in ["jungle", "deep", "dino"] and id in ["tree", "pine", "palm"]:
					_deco_mm[id].material_override = world.pine
			elif id in ["tree", "hedge", "bloom", "flowers"]:
				_deco_mm[id].material_override = world.leaf
			elif id in ["pine", "palm", "fern", "bamboo"]:
				_deco_mm[id].material_override = world.pine
		var mm: MultiMesh = _deco_mm[id].multimesh
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])


const LITTER := ["cup", "paper", "peel", "sick", "pee", "sand", "snow", "vine", "puff", "kelp", "ash", "candy", "wrap"]

func _draw_litter() -> void:
	var by := {"litter_stink": [], "work_wet": [], "bin_pile": []}
	for kind: String in LITTER:
		by["litter_" + kind] = []
	for c: Vector2i in litter:
		var smelly: bool = litter[c].size() >= 3
		for l: Dictionary in litter[c]:
			by["litter_" + l.kind].push_back(Transform3D(Basis(Vector3.UP, l.r).scaled(Vector3.ONE * 1.25), l.p))
			if l.kind == "sick" or smelly:
				smelly = false
				by.litter_stink.push_back(Transform3D(Basis.IDENTITY, l.p))
	for c: Vector2i in wet:
		if is_path(c):
			by.work_wet.push_back(Transform3D(Basis(Vector3.UP, 0.5), pos_of(c) + Vector3(0.45, 0, 0.3)))
	for b: Building in bins:
		if bins[b] >= bin_max():           # erst wenn nichts mehr hineinpasst, quillt es oben heraus
			var f := 1.0
			by.bin_pile.push_back(Transform3D(Basis(Vector3.UP, 0.4).scaled(Vector3(0.6 + f * 0.7, 0.75 + f * 0.4, 0.6 + f * 0.7) * (0.8 if b.on_way else 1.0)), b.position))
	for m: String in by:
		if not _litter_mm.has(m):
			if by[m].is_empty():
				continue
			_litter_mm[m] = world.multi(Catalog.mesh(m), [], m in ["work_wet", "bin_pile"])
		var mm: MultiMesh = _litter_mm[m].multimesh
		mm.instance_count = by[m].size()
		for i in by[m].size():
			mm.set_instance_transform(i, by[m][i])


## Der Mief schwankt hin und her.
func _wiggle(_dt: float) -> void:
	if not _litter_mm.has("litter_stink"):
		return
	var mm: MultiMesh = _litter_mm["litter_stink"].multimesh
	for i in mm.instance_count:
		var o := mm.get_instance_transform(i).origin
		var a := Game.gtime * 1.6 + i
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, a * 0.5).scaled(Vector3(1.0, 1.0 + sin(a * 1.7) * 0.16, 1.0)), Vector3(o.x, 0.02 + sin(a) * 0.05, o.z)))


# --- Speichern -----------------------------------------------------------------

func to_dict() -> Dictionary:
	var p := []
	for i in N * N:
		if path[i]:
			var c := at_ix(i)
			p.push_back(c.x)
			p.push_back(c.y)
	return {"land": land, "swept": swept, "out": outside.to_dict(), "way": p, "b": buildings.map(func(b: Building) -> Dictionary: return b.to_dict()), "staff": staff.to_dict(), "desk": desk.to_dict(), "parade": parade.daily, "research": research.to_dict(), "season": season.to_dict(), "guests": crowd.list.size() - (1 if crowd.player else 0)}


func from_dict(d: Dictionary) -> void:
	set_land(int(d.get("land", 0)))
	swept = int(d.get("swept", 0))
	world.set_land(land)
	outside.from_dict(d.get("out", {}))
	for e: String in d.get("extras", []):
		outside.migrate(e)
	for i: float in d.get("path", []):
		# alte Spielstände: 40 x 40 Kacheln
		path[ix(Vector2i(int(i) % 40, int(i) / 40))] = 1
	var w: Array = d.get("way", [])
	for i in w.size() / 2:
		path[ix(Vector2i(int(w[i * 2]), int(w[i * 2 + 1])))] = 1
	paths_changed()
	for e: Dictionary in d.b:
		if not Catalog.ITEMS.has(e.id) or Catalog.item(e.id).has("fixed"):
			continue
		var b := place(e.id, Vector2i(int(e.x), int(e.y)), int(e.r), true)
		b.from_dict(e)
	for b in buildings:
		if b is Coaster:
			(b as Coaster).rebuild()
			if (b as Coaster).finished_track:      # die rundere Linie ist ein paar Meter länger oder kürzer, das kostet nichts nach
				(b as Coaster).paid += (b as Coaster).rest_price()
			update_low(b as Coaster)
		elif b is PathRide and (b as PathRide).extra:
			(b as PathRide).extra.revive()
	for t in tracks():
		t.tidy()
	staff.from_dict(d.get("staff", {}))
	desk.from_dict(d.get("desk", {}))
	parade.daily = bool(d.get("parade", false))
	research.from_dict(d.get("research", {}))
	crowd.prefill(int(d.get("guests", 0)))
