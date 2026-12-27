class_name Family
extends RefCounted
## Eine Familie: Einer geht vor, die anderen folgen ihm Hand in Hand. Bahnen und Buden besuchen alle zusammen.
## Manchmal läuft ein Kind einem Schmetterling nach, dann suchen die Eltern.

const NAMES := ["Brummel", "Sonnenschein", "Pusteblume", "Kichererbse", "Wackelzahn", "Hoppel", "Knopf", "Zimtstern", "Kullerkeks", "Regenbogen", "Pfefferminz", "Apfelbaum", "Purzel", "Honigtopf", "Schnabel", "Marmelade"]
const GAP := 0.44

var park: Park
var name := ""
var list: Array[Guest] = []
var lead: Guest
var friend := 0                    ## Nummer der Stammgäste, 0 heißt fremd
var fav := ""
var rode := {}                     ## Bahn -> wie schön es war
var _who: Array = []
var trail: Array[Vector2i] = []
var side := 0.0                    ## Seite des Weges
var exit_by := ""
var wait_t := 0.0
# Verlaufen
var lost: Guest = null
var stage := ""                    ## run, cry, home
var lost_t := 0.0
var helper := ""                   ## wer das Kind bringt: player, bommel, boss
var _flight := Vector2i.ZERO


## Erwachsene und Kinder: {big, small}
static func plan() -> Vector2i:
	var r := randf()
	return Vector2i(1, 1) if r < 0.16 else Vector2i(1, 2) if r < 0.36 else Vector2i(2, 1) if r < 0.62 else Vector2i(2, 2) if r < 0.9 else Vector2i(2, 3)


func _init(p: Park) -> void:
	park = p
	name = NAMES.pick_random()
	side = randf_range(0.0, 0.26)


func add(g: Guest, big: bool) -> void:
	g.fam = self
	g.scale = randf_range(1.06, 1.18) if big else randf_range(0.7, 0.86)
	g.pace = 1.95
	g.nights = 9                    # einzeln ins Hotel geht hier niemand
	if lead == null:
		lead = g
		g.money = maxi(g.money, 100)
	else:
		g.skin = clampf(lead.skin + randf_range(-0.06, 0.06), 0.0, 1.0)
		if not big and g.hair_type != 3:
			g.hair = lead.hair
		g.stay = 99999.0
		g.brave = lerpf(g.brave, lead.brave, 0.6)
	list.push_back(g)
	# bekannte Gesichter sehen wieder genauso aus
	for i in _who.size():
		if bool(_who[i].big) == big:
			Regulars.dress(g, _who[i])
			_who.remove_at(i)
			break
	if friend > 0 and g == lead:
		g.show("heart", 5.0)


func kid(g: Guest) -> bool:
	return g.scale < 0.95


## Aufstellung: x nach rechts, y nach vorn. Kinder gehen zwischen den Erwachsenen.
func slot(g: Guest) -> Vector2:
	var big := list.filter(func(m: Guest) -> bool: return not kid(m))
	var small := list.filter(kid)
	if not kid(g):
		return Vector2(-GAP if big.find(g) == 0 else GAP, 0)
	var i := small.find(g)
	if big.size() < 2:
		return Vector2(0.0 if i == 0 else GAP, 0) if i < 2 else Vector2(0, -0.6)
	return [Vector2.ZERO, Vector2(-0.24, -0.62), Vector2(0.24, -0.62)][mini(i, 2)]


func turn(g: Guest, d: Vector2i) -> void:
	if d == Vector2i.ZERO:
		return
	var f := Vector2(d).normalized()
	var r := Vector2(f.y, -f.x)
	var s := slot(g)
	g.off = r * (s.x - side) + f * s.y
	if g == lead:
		trail.push_back(g.cell)
		if trail.size() > 40:
			trail.pop_front()


## Nächste Kachel hinter dem, der vorgeht. Gleiche Kachel heißt: warten.
func behind(g: Guest) -> Vector2i:
	if g.cell == lead.cell:
		return g.cell
	var i := trail.rfind(g.cell)
	if i >= 0 and i < trail.size() - 1:
		return trail[i + 1]
	return park.step_toward(g.cell, lead.cell)


func close(g: Guest, r := 1) -> bool:
	return maxi(absi(g.cell.x - lead.cell.x), absi(g.cell.y - lead.cell.y)) <= r


## Sind alle wieder da?
func together() -> bool:
	for g in list:
		if g == lead or g == lost:
			continue
		if g.state != Guest.WALK or g.goal != null or not g.spot.is_empty() or not close(g):
			return false
	return true


## Darf der, der vorgeht, weiter? Sonst wartet er, aber nicht ewig.
func ready(dt: float) -> bool:
	if together():
		wait_t = 0.0
		return true
	wait_t += dt
	return wait_t > 45.0


func need(what: String) -> float:
	var m := 0.0
	for g in list:
		if g != lost:
			if what == "toilet" and g.stubborn:
				continue                # verrät es keinem
			m = maxf(m, g.get(what) - g.coming(what) * float(what != "toilet"))
	return m


## Eine gemeinsame Reisekasse: vor jedem Ziel wird gerecht geteilt.
func share() -> void:
	var sum := 0
	for g in list:
		sum += g.money
	for g in list:
		g.money = sum / list.size()


func purse() -> int:
	var sum := 0
	for g in list:
		sum += g.money
	return sum


## Der Vorderste hat ein Ziel erreicht: Wer kommt mit?
func all_to(b: Building) -> void:
	var n := 0
	for g in list:
		if g == lead or g == lost or g.state != Guest.WALK or g.goal != null or not close(g, 2):
			continue
		if b is Ride:
			if b.price <= g.money or g.ticket == "band":
				g.goal = b
		elif b is Hotel:
			g.goal = b
		elif b is Shop:
			var s := b as Shop
			var wants := true
			match str(s.def.need):
				"toilet": wants = g.toilet > 30.0
				"hunger": wants = g.hunger > 18.0
				"thirst": wants = g.thirst > 18.0
				_: wants = kid(g) and n == 0
			if wants and s.price <= g.money and (s.line.size() + n < Shop.LINE.size() - 2 or s.def.cat == "game"):
				g.goal = b
				n += 1


## Aus einer fremden Familie wird eine, die wir schon kennen.
func become(e: Dictionary) -> void:
	friend = int(e.id)
	name = str(e.name)
	fav = str(e.fav)
	_who = e.who.duplicate(true)


func go_home() -> void:
	Regulars.goodbye(self)
	exit_by = park.world.way_out(0.0)
	for g in list:
		if g != lost and g.state == Guest.WALK:
			g.state = Guest.LEAVE
			g.goal = null
			g.spot = {}
			g.t = 0.0


func gone(g: Guest) -> void:
	list.erase(g)
	g.fam = null
	if lost == g:
		lost = null
	if lead == g and not list.is_empty():
		lead = list[0]
		lead.stay = lead.age + 5.0


## Hand in Hand: 1 links, 2 rechts, 3 beide (aus Sicht der Figur +x und -x)
func hands(g: Guest) -> int:
	var h := 0
	var s := slot(g)
	for m in list:
		if m == g or m.held != "" or m.pose != 1 and m.pose < 18:
			continue
		var d := slot(m) - s
		if absf(d.y) < 0.1 and absf(d.x) < GAP * 1.2 and m.pos.distance_squared_to(g.pos) < 0.42:
			h |= 1 if d.x > 0.0 else 2
	return h


# --- Verlaufen ---------------------------------------------------------------------------------

func can_lose() -> Guest:
	if lost != null or lead.state != Guest.WALK or lead.goal != null or not together() or lead.age > lead.stay * 0.6:
		return null
	for g in list:
		if kid(g) and g.toilet < 70.0:
			return g
	return null


func lose(g: Guest) -> bool:
	var far: Array[Vector2i] = []
	var d := park.dist(g.cell)
	for i in d.size():
		if d[i] >= 9 and d[i] <= 17:
			far.push_back(Park.at_ix(i))
	if far.is_empty():
		return false
	_flight = far.pick_random()
	lost = g
	stage = "run"
	lost_t = 0.0
	helper = ""
	g._drop_goal()
	g.held = ""
	g.bites = 0
	g.bite_t = 0.0
	g.state = Guest.LOST
	g.show("butterfly", 6.0)
	return true


func parent() -> Guest:
	return lead if not kid(lead) else list[0]


## Bewegt das verlorene Kind.
func tick_lost(g: Guest, dt: float) -> void:
	if park.is_path(g.cell) and stage != "cry" and helper != "player":
		if g._go(g.target, dt, 1.3 if stage == "run" else 1.15):
			var to := _flight if stage == "run" else lead.cell
			var n := park.step_toward(g.cell, to)
			if stage == "run" and (g.cell == to or n == g.cell):
				stage = "cry"
				lost_t = 0.0
			elif n != g.cell:
				g._to(n)
		g.pose = 1
	if stage == "run":
		lost_t += dt
		if lost_t > 25.0:
			stage = "cry"
			lost_t = 0.0
		return
	lost_t += dt
	if stage == "cry":
		g.pose = 15
		g.happy = maxf(15.0, g.happy - dt * 0.4)
		if g.icon_t < 0.4:
			g.show("cry", 3.0)
		for h in park.staff.list:
			if lost_t > 35.0 and h.type == "mascot" and h.pos.distance_to(g.pos) < 3.2:
				bring("bommel")
				return
	elif helper == "player":
		var p := park.crowd.player
		if p == null:
			helper = ""
			stage = "cry"
			return
		var s := p.pos + Vector3(cos(p.yaw), 0, -sin(p.yaw)) * 0.5
		s.y = 0.0
		var far := g.pos.distance_to(s)
		g.pose = 1 if far > 0.12 else 0
		if far > 0.05:
			g._go(s, dt, clampf(far * 3.0, 0.4, 2.8))
		if far < 0.3:
			g.yaw = lerp_angle(g.yaw, p.yaw, minf(1.0, dt * 9.0))
		g.cell = Park.cell_of(g.pos)
	var m := parent()
	if g.pos.distance_to(m.pos) < (3.0 if helper == "player" else 1.8) and m.state in [Guest.WALK, Guest.CHEER, Guest.QUEUE]:
		_found(g)


## Jemand hilft: Das Kind geht mit.
func bring(who: String) -> void:
	helper = who
	stage = "home"
	lost.show("smile", 2.0)
	if park.is_path(lost.cell):
		lost.target = lost._spot(lost.cell)
	park.crowd.lost_helped.emit(self)


func _found(g: Guest) -> void:
	var who := helper
	lost = null
	stage = ""
	g.state = Guest.WALK
	g.goal = null
	g.spot = {}
	if not park.is_path(g.cell):
		g.cell = lead.cell
	g.prev = g.cell
	g.target = g._spot(g.cell)
	for m in list:
		m.feel(30.0 if who != "" else 6.0, "heart")
		if m.state == Guest.WALK:
			m.state = Guest.CHEER
			m.dance = 4
			m.t = 2.4
	Fx.burst(park, g.pos + Vector3.UP * 1.2, "hearts", 1.2)
	park.crowd.lost_found.emit(self, g, who)
