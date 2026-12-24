class_name Outside
extends Node3D
## Alles vor dem Tor. Rechts liegt die Straßenseite mit vier Bauplätzen, links die Meerseite mit vier Bauplätzen.
## Hier gibt es kein Raster: Man wählt ein Ding und tippt auf einen freien Platz. Jeder Bau hat drei Stufen.

signal changed

const PLOTS := ["R1", "R2", "R3", "R4", "L1", "L2", "L3", "L4"]
const Z := 50.0                    ## Mitte der Bauplätze
const WALK := 44.6                 ## Weg vor dem Zaun
const ROAD := 54.0                 ## parkseitiger Rand der Straße
const T := {
	"road": {"side": "R", "stars": 3, "names": ["Landstraße", "Schnellstraße", "Autobahn"], "cost": [2500, 11000, 38000], "draw": [2, 5, 10], "icon": "path",
		"text": "Eine Brücke zum Festland. Ohne Straße kommen keine Autos und keine Busse."},
	"park": {"side": "R", "stars": 3, "names": ["Parkplatz", "Parkdeck", "Parkhaus"], "cost": [3000, 13000, 42000], "draw": [8, 15, 24], "h": [3.0, 4.6, 6.8], "icon": "ticket",
		"text": "Familien kommen mit dem eigenen Auto. Mit Schranke kostet das Parken Geld."},
	"bus": {"side": "R", "stars": 5, "names": ["Bushaltestelle", "Doppelhaltestelle", "Busbahnhof"], "cost": [4000, 15000, 48000], "draw": [9, 16, 25], "cap": [8, 14, 22], "h": [3.0, 4.2, 4.6], "icon": "bus",
		"text": "Der Bus bringt alle paar Sekunden eine ganze Gruppe."},
	"harbor": {"side": "L", "stars": 7, "names": ["Bootssteg", "Hafen", "Kreuzfahrthafen"], "cost": [5000, 19000, 62000], "draw": [9, 17, 28], "cap": [8, 15, 28], "h": [3.0, 7.4, 6.6], "icon": "ship",
		"text": "Segelboote, Fähren oder ein Traumschiff legen an."},
	"hangar": {"side": "L", "stars": 11, "names": ["Hangar", "Doppelhangar", "Flughafen"], "cost": [9000, 27000, 82000], "draw": [11, 18, 30], "cap": [7, 12, 20], "h": [3.6, 3.8, 8.0], "icon": "globe",
		"text": "Wasserflugzeuge landen auf dem Meer und rollen bis zur Tür."},
	"station": {"side": "L", "stars": 14, "names": ["Bahnhof", "Großer Bahnhof", "Hauptbahnhof"], "cost": [14000, 34000, 95000], "draw": [15, 23, 36], "cap": [12, 18, 28], "h": [4.4, 4.4, 6.6], "icon": "ride",
		"text": "Eine Raupe saust auf der Schiene übers Meer."},
}
const WORKS := [14.0, 40.0, 75.0]  ## Bauzeit je Stufe
const GATE_COST := 1200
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
var _road_nodes: Array[Node3D] = []
var _marks: Array[Node3D] = []
var _car_t := 6.0
var _parked: Array[MultiMesh] = []
var _parked_dirty := true
var _board: Label3D
var _car_id := 1


func setup(p: Park) -> void:
	park = p
	world = p.world
	for v in 3:
		_parked.push_back(world.multi(Catalog.mesh("out_car%d" % v), []).multimesh)


static func at(plot: String) -> Vector3:
	var i := int(plot.right(1)) - 1
	return Vector3((10.2 + 9.2 * i) * (1.0 if plot.begins_with("R") else -1.0), 0, Z)


static func side_ok(side: String) -> bool:
	return not (side == "R" and Game.isle == "cloud")


func half() -> float:
	return [1.7, 1.7, 2.6, 3.5][maxi(1, road)]


# --- Bauen -------------------------------------------------------------------------------------------

func free_plots(kind: String) -> Array:
	return PLOTS.filter(func(p: String) -> bool: return p.begins_with(T[kind].side) and not sites.has(p))


## Warum geht das nicht? Leer heißt: es geht.
func why_not(kind: String) -> String:
	if not side_ok(T[kind].side):
		return "Bis zur Wolkeninsel reicht keine Straße."
	if not Game.free_mode() and Game.stars < int(T[kind].stars):
		return "%s gibt es ab %d Sternen." % [T[kind].names[0], T[kind].stars]
	if kind in ["bus", "park"] and road == 0:
		return "Dafür brauchst du zuerst eine Landstraße."
	if kind == "road":
		return "Die Straße gibt es schon. Tippe sie an, um sie auszubauen." if road > 0 or road_works > 0.0 else ""
	if free_plots(kind).is_empty():
		return "Alle Plätze auf dieser Seite sind belegt."
	return ""


func build(kind: String, plot: String, level := 1, now := false) -> Site:
	var s := Site.new()
	s.plot = plot
	s.kind = kind
	s.level = level
	s.t = randf_range(14.0, 22.0)
	sites[plot] = s
	if not now:
		Game.pay(T[kind].cost[0])
		s.works_all = WORKS[0]
		s.works = s.works_all
	_dress(s)
	_lanes()
	changed.emit()
	park.changed.emit()
	return s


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
		_dress_road()
		return
	Game.pay(T.road.cost[road])
	if road > 0:
		Game.count_stat("upgrades")
	road_all = WORKS[road]
	road_works = road_all
	_dress_road()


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
	for n: Variant in [s.node, s.car] + s.rail:
		if n and is_instance_valid(n):
			(n as Node3D).queue_free()
	Fx.burst(park, at(s.plot) + Vector3.UP, "dust", 5.0)
	sites.erase(s.plot)
	_lanes()
	changed.emit()
	park.changed.emit()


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
	for n: Variant in [s.node, s.car] + s.rail:
		if n and is_instance_valid(n):
			(n as Node3D).queue_free()
	s.rail.clear()
	s.car = null
	s.prop = null
	s.board = null
	s.node = Node3D.new()
	s.node.position = at(s.plot)
	add_child(s.node)
	_mesh("out_%s%d" % [s.kind, s.level], Vector3.ZERO, s.node)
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
			s.car = _mesh("travel_bus_car", Vector3(300, 0.13, 0))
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
			var x := at(s.plot).x - 1.25
			var rl := []
			var py := []
			for i in 38:
				rl.push_back(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 1.18, 48.6 + i * 4.0)))
				if i % 2 == 1:
					py.push_back(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 1.18, 48.6 + i * 4.0)))
			s.rail.push_back(world.multi(Catalog.mesh("travel_rail"), rl))
			s.rail.push_back(world.multi(Catalog.mesh("travel_pylon"), py))
			s.car = _mesh("travel_train_car", Vector3(x, 1.07, 300))
			s.car.rotation.y = PI * 0.5
	if s.car:
		_drive(s)


func _sign(to: Node3D, p: Vector3, text: String, back: Color, ink := Color.WHITE, wide := 5.0) -> Label3D:
	var l := Label3D.new()
	l.font = UiKit.bold
	l.font_size = 90
	l.outline_size = 0
	l.text = text
	l.modulate = ink
	l.position = p
	l.pixel_size = minf(0.0085, wide / UiKit.bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 90).x)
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
		_board = _sign(self, Vector3(24, 2.4, 57), "STRASSENBAU", Color("ff9f45"))
	var l := road
	if l == 0:
		# erst ein Stück Schotter mit Absperrung
		for i in 6:
			_road_nodes.push_back(_mesh("work_barrier", Vector3(10.0 + i * 5.0, 0, 55.6)))
		if road_works <= 0.0:
			for n in _road_nodes:
				n.queue_free()
			_road_nodes.clear()
		return
	var z := ROAD + half()
	var a := []
	var piles := []
	for i in 42:
		a.push_back(Transform3D(Basis.IDENTITY, Vector3(7.0 + i * 4.0, 0.02, z)))
		if i > 9 and i % 2 == 0:
			for k in l:
				piles.push_back(Transform3D(Basis.IDENTITY, Vector3(7.0 + i * 4.0, 0.0, z + (k - (l - 1) * 0.5) * 2.0)))
	_road_nodes.push_back(world.multi(Catalog.mesh(["travel_road", "out_road2", "out_road3"][l - 1]), a))
	_road_nodes.push_back(world.multi(Catalog.mesh("travel_pile"), piles))
	if l == 3:
		var lamps := []
		for i in 14:
			lamps.push_back(Transform3D(Basis.IDENTITY, Vector3(13.0 + i * 12.0, 0.1, z)))
		_road_nodes.push_back(world.multi(Catalog.mesh("out_roadlamp"), lamps))
		_road_nodes.push_back(_mesh("out_roadsign", Vector3(56, 0.1, ROAD - 1.4)))


## Weg vor dem Zaun, so lang wie nötig.
func _lanes() -> void:
	var r := Vector2.ZERO
	for p: String in sites:
		var x := absf(at(p).x) + 3.0
		if p.begins_with("L"):
			r.x = maxf(r.x, x)
		else:
			r.y = maxf(r.y, x)
	world.ground_mat.set_shader_parameter("side", r)


# --- Bauplätze zeigen und antippen ----------------------------------------------------------------------

func show_marks(kind: String) -> void:
	hide_marks()
	if kind == "":
		return
	for p: String in free_plots(kind):
		var m := _mesh("out_plot", at(p))
		var l := _sign(m, Vector3(0, 1.8, 0), "+", Color("4ecb71"))
		l.font_size = 260
		l.outline_size = 90
		l.pixel_size = 0.012
		l.set_meta("hop", true)
		m.set_meta("label", l)
		_marks.push_back(m)


func hide_marks() -> void:
	for m in _marks:
		m.queue_free()
	_marks.clear()


## Welcher Bauplatz liegt unter dem Finger?
func plot_hit(from: Vector3, dir: Vector3) -> String:
	var best := ""
	var bt := INF
	for p: String in PLOTS:
		var h: float = float(T[(sites[p] as Site).kind].h[(sites[p] as Site).level - 1]) if sites.has(p) else 0.4
		var c := at(p)
		var hit: Variant = AABB(c - Vector3(4.1, 0.2, 3.5), Vector3(8.2, h + 0.2, 7.0)).intersects_ray(from, dir)
		if hit != null and from.distance_to(hit) < bt:
			bt = from.distance_to(hit)
			best = p
	return best


func road_hit(from: Vector3, dir: Vector3) -> bool:
	if dir.y > -0.01 or road == 0 and road_works <= 0.0:
		return false
	var g := from + dir * (-from.y / dir.y)
	return g.x > 5.0 and g.z > ROAD - 0.2 and g.z < ROAD + half() * 2.0 + 0.4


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
		return Transform3D(Basis(Vector3.UP, PI), at((lots[n] as Site).plot) + Vector3(-2.6, 0, 2.6))
	return Transform3D(Basis(Vector3.UP, 0.4 if n % 2 else -0.4), Vector3([4.8, -4.8][n % 2] * (1.0 + n / 2 * 0.3), 0, 46.4))


func draw_power() -> float:
	var w := 0.0
	if road > 0:
		w += float(T.road.draw[road - 1])
	for s: Site in sites.values():
		if s.open():
			w += float(T[s.kind].draw[s.level - 1])
	return w


func count() -> int:
	return sites.values().filter(func(s: Site) -> bool: return s.open()).size()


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
			_board.text = "STRASSENBAU %d %%" % int(100.0 * (1.0 - maxf(0.0, road_works) / road_all))
		if randf() < dt * 2.0:
			var p := Vector3(randf_range(8, 40), 0.3, ROAD + randf_range(0, 5))
			Fx.burst(park, p, "dust", 2.0)
			Sfx.at(["drill", "hammer"].pick_random(), p, 0.7)
		if road_works <= 0.0:
			road_works = 0.0
			road += 1
			_dress_road()
			_ready_fx("%s ist fertig!" % T.road.names[road - 1], Vector3(20, 3, 56))
	for s: Site in sites.values():
		if s.works > 0.0:
			_site_works(s, dt)
		elif s.kind == "park":
			_lot(s, dt)
		elif s.car:
			s.t += dt * (1.0 + guards() * 0.35 if s.kind == "bus" else 1.0) * ([1.0, 1.0, 1.15, 1.35][road] if s.kind == "bus" else 1.0)
			_drive(s)
	_traffic(dt)
	if _parked_dirty:
		_parked_dirty = false
		_draw_parked()
	for m in _marks:
		(m.get_meta("label") as Label3D).position.y = 1.8 + absf(sin(Time.get_ticks_msec() * 0.004)) * 0.4


func _site_works(s: Site, dt: float) -> void:
	s.works -= dt
	if s.board:
		s.board.text = "BAUSTELLE %d %%" % int(100.0 * (1.0 - maxf(0.0, s.works) / s.works_all))
	if randf() < dt * 1.6:
		var p := at(s.plot) + Vector3(randf_range(-4, 4), randf_range(0.3, 2.5), randf_range(-3, 3))
		Fx.burst(park, p, "dust", 1.6)
		Sfx.at(["hammer", "saw", "drill", "clank"].pick_random(), p, 0.7)
	if s.works <= 0.0:
		var first := s.works_all <= WORKS[0]
		if not first:
			s.level += 1
		s.works = 0.0
		s.t = 24.0
		_dress(s)
		_ready_fx("%s ist fertig!" % T[s.kind].names[s.level - 1], at(s.plot) + Vector3.UP * 3.0)
		changed.emit()
		park.changed.emit()
		Game.save_game()


func _ready_fx(text: String, p: Vector3) -> void:
	Sfx.ui("fanfare")
	Fx.burst(park, p, "confetti", 1.2)
	Fx.fireworks(park, 3, p)
	Game.toast.emit(text, "party")
	Game.speak(text)


## Fahrplan: 0-7 s Ankunft, 7-13 s Halt, 13-20 s Abfahrt, dann Pause.
func _drive(s: Site) -> void:
	var period: float = {"bus": 27.0, "harbor": 32.0, "hangar": 34.0, "station": 30.0}[s.kind]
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
	var c := at(s.plot)
	s.car.visible = k < 0.98
	match s.kind:
		"bus":
			s.car.position = Vector3(lerpf(c.x, 178.0, k), 0.13 + absf(sin(Game.gtime * 9.0)) * 0.03 * minf(1.0, k * 20.0), ROAD + half() * (0.5 if not away else 0.55))
			s.car.rotation.y = PI * smoothstep(11.6, 13.0, s.t) if s.t < 20.0 else 0.0
		"harbor":
			var off: float = [-0.9, -2.8, -3.2][s.level - 1]
			var z0: float = [70.5, 71.5, 77.0][s.level - 1]
			s.car.position = Vector3(c.x + off + sin(k * 3.0) * 6.0 * k, World.SEA + [0.0, 0.15, 0.15][s.level - 1] + sin(Game.gtime * 1.6 + c.x) * 0.07, lerpf(z0, 205.0, k))
			s.car.rotation = Vector3(sin(Game.gtime * 1.1) * 0.02, PI * smoothstep(12.0, 15.5, s.t) if s.t < 20.0 else 0.0, sin(Game.gtime * 1.3 + c.x) * 0.03)
		"hangar":
			# auf dem Wasser landen, dann die Rampe hinauf
			var z := lerpf(60.5, 230.0, k)
			var fly := smoothstep(0.22, 1.0, k) * 46.0
			var ground := maxf(World.SEA + 0.02, Island.height(0.0, z, 0, Island.shape(0))) + 0.02 if z < 75.0 else World.SEA + 0.05 + sin(Game.gtime * 1.7) * 0.05
			s.car.position = Vector3(c.x + (0.0 if s.level < 3 else 1.0), ground + fly, z)
			s.car.rotation = Vector3((-0.16 if away else 0.1) * smoothstep(0.2, 0.32, k) * (1.0 - smoothstep(0.85, 1.0, k)), PI * (1.0 - smoothstep(10.8, 13.0, s.t)) if s.t < 20.0 else PI, 0)
			s.prop.rotation.z += 0.9 if s.t < 7.6 or s.t > 12.0 else 0.06
			if s.t < 7.0 and k < 0.4 or s.t > 13.0 and k < 0.3:
				Sfx.at("plane", s.car.position, 0.6)
				if fly < 1.0 and z > 68.0 and randf() < 0.05:
					Fx.burst(park, s.car.position, "splash", 1.0)
		"station":
			s.car.position.z = lerpf(50.4, 200.0, k)
			if k > 0.0 and k < 0.4:
				Sfx.rumble(s.car.position, 6.0)
	if not s.down and s.t >= 7.0 and s.t < 13.0:
		s.down = true
		_arrive(s)


func _arrive(s: Site) -> void:
	var c := at(s.plot)
	var from: Vector3 = {"bus": Vector3(c.x + 1.2, 0.1, 53.4), "harbor": Vector3(c.x + 1.4, 0.32, 71.0), "hangar": Vector3(c.x - 2.2, 0.05, 59.5), "station": Vector3(c.x + 0.6, 1.24, 50.0)}[s.kind]
	var way := []
	match s.kind:
		"harbor": way = [Vector3(c.x + 1.4, 0.32, 54.0), Vector3(c.x + 3.3 if s.level == 2 else c.x + 3.6, 0.1, 51.4 if s.level < 3 else 52.6), Vector3(c.x + 3.9, 0.1, 47.0)]
		"hangar": way = [Vector3(c.x - 3.9, 0.05, 55.0), Vector3(c.x - 4.35, 0.05, 47.0)]
		"station": way = [Vector3(c.x + 0.9, 1.24, 47.4), Vector3(c.x + 0.9, 0.05, 45.6)]
		"bus": way = [Vector3(c.x + 3.7, 0.1, 50.0), Vector3(c.x + 3.7, 0.1, 47.0)]
	way.append_array(_to_gate(c.x))
	var n := park.crowd.arrived(s.cap(), from, way, Park.GATE_CELLS[1 if c.x > 0.0 else 0], 5.5)
	brought += n
	s.full += n
	Sfx.at({"bus": "bus", "harbor": "horn", "hangar": "bell", "station": "horn"}[s.kind], c, 0.5)
	if s.kind == "bus":
		Sfx.at("honk", c, 0.5)


static func _to_gate(x: float) -> Array:
	return [Vector3(x, 0, WALK), Vector3(signf(x) * 2.6, 0, WALK)]


# --- Autos -------------------------------------------------------------------------------------------------

func slot_pos(s: Site, i: int) -> Transform3D:
	var f := i / SEAT
	var j := i % SEAT
	var side := -1.0 if j % 2 == 0 else 1.0
	return Transform3D(Basis(Vector3.UP, -side * PI * 0.5 + PI), at(s.plot) + Vector3(side * 2.75, 0.11 + 2.3 * f, -2.7 + 1.35 * (j / 2)))


func _lot(s: Site, dt: float) -> void:
	if s.bar:
		var near := cars.any(func(c: Dictionary) -> bool: return c.site == s and c.node and (c.node as Node3D).position.distance_to(at(s.plot) + Vector3(0, 0, 3.0)) < 2.6 and c.t <= 0.0)
		s.bar_up = move_toward(s.bar_up, 1.0 if near else 0.0, dt * 2.0)
		s.bar.rotation.z = -s.bar_up * 1.35


func _traffic(dt: float) -> void:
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
		var to: Vector3 = c.path[0]
		var d := to - node.position
		var far := d.length()
		var v := clampf(3.0 + far * 0.5, 3.0, 11.0) if c.path.size() < 4 else 11.0
		if far < v * dt + 0.02:
			node.position = to
			c.path.pop_front()
			if c.stage == "in" and c.path.size() == c.halt:
				c.t = 0.0
				var s: Site = c.site
				if s.gate:
					# bezahlen; mit Winki geht es flott
					c.t = 2.6 - 1.8 * guards()
					Game.earn(s.fee, "travel")
					s.full += s.fee
					Sfx.at("coin", node.position, 0.5)
					if randf() < 0.2:
						Sfx.at("honk", node.position, 0.4)
		else:
			node.position += d / far * v * dt
			node.rotation.y = lerp_angle(node.rotation.y, atan2(d.x, d.z), minf(1.0, dt * 7.0))
			if randf() < dt * 0.3:
				Sfx.at("car", node.position, 0.35)


func _new_car() -> void:
	if road == 0:
		return
	var lots := sites.values().filter(func(s: Site) -> bool: return s.kind == "park" and s.open() and s.slots.has(null))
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
	var lane := ROAD + half() * 0.5
	var at_ := at(s.plot)
	var p := slot_pos(s, slot).origin
	var path := [Vector3(at_.x + 2.0, 0.14, lane), Vector3(at_.x, 0.12, 53.6), Vector3(at_.x, 0.12, 52.2)]
	var halt := 2
	if slot < SEAT:
		path.append_array([Vector3(at_.x, 0.12, p.z), Vector3(p.x, 0.12, p.z)])
		halt = 3
	else:
		path.push_back(Vector3(at_.x, 0.12, 50.4))
	var c := {"id": _car_id, "v": v, "site": s, "slot": slot, "stage": "in", "path": path, "halt": halt, "n": randi_range(2, 4), "back": 0, "t": 0.0, "node": _mesh("out_car%d" % v, Vector3(176.0, 0.14, lane))}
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
	var p := slot_pos(s, c.slot).origin
	var x := at(s.plot).x
	var from := Vector3(p.x, 0.12, p.z + 0.6) if c.slot < SEAT else Vector3(x - 0.4, 0.12, 49.0)
	var way := [Vector3(x, 0.12, from.z), Vector3(x, 0.12, 46.8)] + _to_gate(x)
	c.n = park.crowd.arrived(c.n, from, way, Park.GATE_CELLS[1], 4.0, s.plot, c.id)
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
	var x := at(s.plot).x
	var ground: bool = c.slot < SEAT
	c.node = _mesh("out_car%d" % c.v, Vector3(p.origin.x, 0.12, p.origin.z) if ground else Vector3(x, 0.12, 50.4))
	(c.node as Node3D).rotation.y = p.basis.get_euler().y if ground else 0.0
	c.path = ([Vector3(x, 0.12, p.origin.z)] if ground else []) + [Vector3(x, 0.12, 53.6), Vector3(x + 1.5, 0.14, ROAD + half() * 1.5), Vector3(178.0, 0.14, ROAD + half() * 1.5)]


func _draw_parked() -> void:
	var l := [[], [], []]
	for c: Dictionary in cars:
		if c.stage == "parked":
			l[c.v].push_back(slot_pos(c.site, c.slot))
	for v in 3:
		_parked[v].instance_count = l[v].size()
		for i in l[v].size():
			_parked[v].set_instance_transform(i, l[v][i])


# --- Heimweg ----------------------------------------------------------------------------------------------------

func lines() -> Array:
	return sites.keys().filter(func(p: String) -> bool: return (sites[p] as Site).kind != "park" and (sites[p] as Site).open())


func boarding(plot: String) -> bool:
	if not sites.has(plot) or not (sites[plot] as Site).open():
		return true
	var s: Site = sites[plot]
	return s.kind == "park" or (s.t > 7.0 and s.t < 11.4)


func home_way(plot: String, off: Vector2) -> Array:
	var c := at(plot)
	var s: Site = sites.get(plot)
	var a := [Vector3(off.x * 0.7, 0, 43.5), Vector3(signf(c.x) * 2.6, 0, WALK + off.y * 0.5), Vector3(c.x, 0, WALK + off.y * 0.5)]
	if s == null:
		return a
	match s.kind:
		"park": a.append_array([Vector3(c.x + off.x, 0.12, 47.0), Vector3(c.x + off.x * 3.0, 0.12, 48.0)])
		"bus": a.append_array([Vector3(c.x - 3.7, 0.1, 47.0), Vector3(c.x - 3.7, 0.1, 51.0), Vector3(c.x + off.x * 3.0, 0.1, 53.0 + off.y * 0.4), Vector3(c.x + off.x, 0.4, ROAD + half() * 0.5)])
		"harbor": a.append_array([Vector3(c.x + 3.9, 0.1, 47.0), Vector3(c.x + 3.6, 0.1, 52.6), Vector3(c.x + 1.4, 0.32, 54.0), Vector3(c.x + 1.4 + off.x, 0.32, 70.0 + off.y * 2.0), Vector3(c.x - 0.6, 0.32, 71.5)])
		"hangar": a.append_array([Vector3(c.x - 4.35, 0.05, 47.0), Vector3(c.x - 3.9, 0.05, 55.0), Vector3(c.x - 2.6 + off.x * 0.6, 0.05, 59.5 + off.y), Vector3(c.x - 0.6, 0.6, 60.5)])
		"station": a.append_array([Vector3(c.x + 0.9, 0.05, 45.6), Vector3(c.x + 0.9, 1.24, 47.4), Vector3(c.x + 0.9 + off.x * 0.6, 1.24, 50.0 + off.y * 3.5), Vector3(c.x - 0.6, 1.24, 50.0 + off.y * 3.0)])
	return a


# --- Speichern ----------------------------------------------------------------------------------------------------

func to_dict() -> Dictionary:
	var o := {}
	for p: String in sites:
		var s: Site = sites[p]
		o[p] = {"k": s.kind, "l": s.level, "g": s.gate, "f": s.fee, "w": snappedf(s.works, 0.1), "a": s.works_all}
	return {"road": road, "rw": snappedf(road_works, 0.1), "ra": road_all, "plots": o}


func from_dict(d: Dictionary) -> void:
	for i in clampi(int(d.get("road", 0)), 0, 3):
		road += 1
	road_works = float(d.get("rw", 0.0))
	road_all = maxf(1.0, float(d.get("ra", 1.0)))
	_dress_road()
	var o: Dictionary = d.get("plots", {})
	for p: String in o:
		var e: Dictionary = o[p]
		if not p in PLOTS or not T.has(str(e.get("k", ""))) or e.k == "road" or sites.has(p) or T[e.k].side != p.left(1):
			continue
		var s := build(e.k, p, clampi(int(e.get("l", 1)), 1, 3), true)
		s.gate = bool(e.get("g", false)) and s.kind == "park"
		s.fee = clampi(int(e.get("f", 5)), 0, 20)
		s.works = float(e.get("w", 0.0))
		s.works_all = maxf(1.0, float(e.get("a", 1.0)))
		_dress(s)


## Aus alten Spielständen: Inselbus, Schwebebahn und Traumschiff ziehen auf die neuen Plätze um.
func migrate(id: String) -> void:
	match id:
		"travel_bus":
			if road == 0:
				build_road(true)
			if not sites.has("R1"):
				build("bus", "R1", 2, true)
		"travel_train":
			if not sites.has("L1"):
				build("station", "L1", 2, true)
		"travel_ship":
			if not sites.has("L2"):
				build("harbor", "L2", 2, true)
