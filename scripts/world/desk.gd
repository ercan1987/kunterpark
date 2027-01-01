class_name Desk
extends Node3D
## Die Kasse am Tor: Karten, Preise, Schlange und die Leute, die bezahlen.
##
## Jeder Besucher hat eine eigene Schmerzgrenze rund um fair(). Er nimmt die Karte, die sich für ihn
## am meisten lohnt. Ist alles zu teuer, dreht er um und geht wieder nach Hause.

signal changed

const COST: Array[int] = [0, 4000, 15000, 70000, 250000]
const NAMES := ["Kasse", "Zwei Kassen", "Schnellkassen", "Kartenautomaten", "Karten übers Telefon"]
const NEXT := ["Zweite Kasse", "Schnellkasse", "Kartenautomaten", "Karten übers Telefon"]
const HELPS := ["Eine zweite Kasse hilft!", "Die Schnellkasse hilft!", "Kartenautomaten helfen!", "Karten übers Telefon helfen!"]
const TOP := 5
const UPKEEP := [2.0, 6.0, 14.0, 40.0, 90.0]
const SPEED := [1.0, 1.0, 1.65, 2.6, 4.0]
## Die Schlange läuft im Zickzack über den Vorplatz: so viele Reihen, ab hier, mit diesem Abstand, von innen nach außen
const ROWS := 8
const ROW_Z := 45.7
const ROW_GAP := 1.05
const INNER := 1.5
const OUTER := 7.3
const STEP := 0.68                 ## Platz je Person
## Reihenfolge wie auf der Tafel: Name, Bild, größter Preis, Schritt, Erklärung
const TICKETS := {
	"day": {"name": "Eintritt", "icon": "ticket", "max": 150, "step": 1, "text": "Bahnen kosten extra."},
	"eve": {"name": "Abendkarte", "icon": "moon", "max": 100, "step": 1, "text": "Günstiger, wenn es Abend wird."},
	"fam": {"name": "Familienkarte", "icon": "people", "max": 500, "step": 5, "text": "Eine Karte für die ganze Familie."},
	"band": {"name": "Alles-drin-Band", "icon": "star", "max": 500, "step": 5, "text": "Alle Bahnen sind gratis."},
}

var park: Park
var level := 1
var price := {"day": 10, "eve": 6, "fam": 30, "band": 30}
var on := {"day": true, "eve": true, "fam": true, "band": true}
var lines: Array = [[], []]        ## je Kasse die wartenden Gäste
var today := {}                    ## Karte -> heute verkauft, "away" -> umgedreht
var sold := {}                     ## seit Parkeröffnung
var talk := 0.0                    ## 0 bis 1: „Der Park ist zu teuer!“ spricht sich herum
var fast := 0.0                    ## Schwung, wenn der Parkchef selbst kassiert
var _wait := [0.0, 0.0]            ## Zeit am Schalter
var _hold := [0.0, 0.0]
var _deal: Array = [{}, {}]        ## was gerade verkauft wird
var full := 0.0                    ## > 0: Boot und Bus halten Gäste zurück, weil die Schlange voll ist
var _bands: Array = [[], []]       ## je Kasse die Absperrbänder zwischen den Reihen
var _rows := [0, 0]                ## so viele Reihen sind gerade abgesperrt
static var _track := PackedVector3Array()    ## Weg der Schlange rechts, Schritt für Schritt
static var _fits := 0              ## so viele passen in die Reihen
var _booth: Array = []             ## {node, keeper, drawer, show, open, hop}
var _arms: Array[Node3D] = []
var _bots: Array[Node3D] = []
var _turn := [0.0, 0.0]
var _fair := 10.0
var _rides := 6.0
var _fair_t := 0.0


func setup(p: Park) -> void:
	park = p
	for lane in 2:
		var s := side(lane)
		var n := Node3D.new()
		n.position = Vector3(s * 3.75, 0, 43.4)
		n.rotation.y = -s * PI * 0.5
		add_child(n)
		_part("desk_booth", n)
		var reg := _part("desk_register", n, Vector3(0.46, 1.04, 0.42))
		reg.scale = Vector3.ONE * 0.92
		var drawer := _part("desk_drawer", reg, Vector3(0, 0.17, 0.06))
		var keeper := _part("desk_keeper", n, Vector3(-0.38, 0.78, -0.12))
		var show := _label("0", 88, 0.0021, Color("7dff9a"))
		show.position = Vector3(0, 0.735, 0.0)
		reg.add_child(show)
		var name_ := _label("KASSE", 150, 0.0034, Color("e2455a"))
		name_.position = Vector3(0, 2.79, 1.36)
		name_.rotation.x = deg_to_rad(-10)
		n.add_child(name_)
		_booth.push_back({"node": n, "keeper": keeper, "drawer": drawer, "show": show, "open": 0.0, "hop": 0.0})
		_part("desk_post", self, Vector3(s * 2.05, 0, 41.95))
		_arms.push_back(_part("desk_arms", self, Vector3(s * 2.05, 0.82, 41.95)))
		_part("desk_rope1", self, Vector3(s * 0.8, 0, 43.3))
		for r in ROWS - 1:         # nach jeder geraden Reihe ist außen offen, nach jeder ungeraden innen
			var band := _part("desk_rope", self, Vector3(s * (INNER - 0.55 if r % 2 == 0 else INNER + 0.72), 0, ROW_Z + (r + 0.5) * ROW_GAP))
			band.rotation.y = s * PI * 0.5
			band.scale = Vector3(1, 1, 0.93)
			band.visible = false
			_bands[lane].push_back(band)
	for i in 4:                    # Kartenautomaten außen neben den Kassen
		var bot := _part("desk_bot", self, Vector3(side(i % 2) * (6.0 + (i / 2) * 1.5), 0, 43.9))
		_bots.push_back(bot)
	_apply()


func _part(m: String, to: Node3D, pos := Vector3.ZERO) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = Catalog.mesh(m)
	i.material_override = park.world.toy
	i.position = pos
	to.add_child(i)
	return i


func _label(t: String, size_: int, px: float, c: Color) -> Label3D:
	var l := Label3D.new()
	l.text = t
	l.font = UiKit.bold
	l.font_size = size_
	l.pixel_size = px
	l.modulate = c
	l.outline_size = 0
	return l


## Kasse 0 steht rechts vom Weg, Kasse 1 links.
static func side(lane: int) -> float:
	return 1.0 if lane == 0 else -1.0


func lanes() -> int:
	return 1 if level == 1 else 2


func _apply() -> void:
	for lane in 2:
		(_booth[lane].node as Node3D).visible = lane < lanes()
	for i in _bots.size():
		_bots[i].visible = i < (level - 3) * 2


func upgrade() -> bool:
	if level >= TOP or not Game.can_pay(COST[level]):
		return false
	Game.pay(COST[level], "build")
	level += 1
	_apply()
	for lane in lanes():
		var p: Vector3 = (_booth[lane].node as Node3D).position + Vector3.UP * 2.0
		Fx.burst(park, p, "stars")
		Fx.burst(park, p, "dust", 1.4)
	Sfx.ui("fanfare")
	changed.emit()
	return true


# --- Preise ------------------------------------------------------------------------------

## Was der Eintritt gerade wert ist: viele verschiedene, ausgebaute Bahnen und ein schöner Park.
func fair() -> float:
	return _fair


func _count_worth() -> void:
	var kinds := {}
	var cost := 0.0
	var n := 0
	for b in park.buildings:
		if b is Ride and (b as Ride).state != Ride.BROKEN and b.is_open() and park.connected(b):
			kinds[b.id] = maxi(int(kinds.get(b.id, 0)), b.level)
			cost += b.price
			n += 1
		elif (b is Shop or b is Hotel) and not kinds.has(b.id):
			kinds[b.id] = 0
	var w := 8.0
	for k: String in kinds:
		var l: int = kinds[k]
		w += 0.2 if l == 0 else (0.75 + float(Catalog.item(k).fun) * 0.004) * [1.0, 1.4, 1.9][l - 1]
	w += park.themes.stars() * 0.5
	if park.research.has("gold"):
		w *= 1.12
	w *= park.director.fx("gate")
	w *= clampf(0.72 + Game.happiness / 260.0, 0.8, 1.08)
	_fair = w / (1.0 + 0.1 * (park.director.level() - 1.0))
	_rides = cost / n if n > 0 else 0.0


## Theos Vorschlag für alle Karten.
func tip(id: String) -> int:
	match id:
		"eve": return maxi(1, int(round(_fair * 0.62)))
		"fam": return maxi(5, int(round(_fair * 3.3 / 5.0)) * 5)
		"band": return maxi(5, int(round((_fair + _rides * 3.6) / 5.0)) * 5)
	return maxi(1, int(round(_fair)))


## 0 = Schnäppchen, 1 = passt, 2 = ganz schön teuer, 3 = viel zu teuer
func mood(id: String) -> int:
	var r := float(price[id]) / float(tip(id))
	return 0 if r < 0.82 else 1 if r <= 1.18 else 2 if r <= 1.5 else 3


func set_price(id: String, v: int) -> void:
	price[id] = clampi(v, 0, int(TICKETS[id].max))
	changed.emit()


func use_tips() -> void:
	_count_worth()
	for id: String in TICKETS:
		price[id] = tip(id)
	changed.emit()


## Lockt oder schreckt ab: günstiger Eintritt spricht sich herum.
func pull() -> float:
	return clampf(1.24 - 0.24 * float(price.day) / maxf(1.0, _fair), 0.72, 1.12) * (1.0 - 0.6 * talk)


func evening() -> bool:
	return Game.day > 0.42 and Game.day < 0.95


# --- Schlange ------------------------------------------------------------------------------

func join(g: Guest) -> void:
	var best := 0
	for lane in lanes():
		if lines[lane].size() < lines[best].size():
			best = lane
	if g.fam:
		# Familien stehen zusammen an
		for m in g.fam.list:
			if m != g and m.state == Guest.TICKET and m in lines[m.place]:
				lines[m.place].insert(lines[m.place].find(m) + 1, g)
				g.place = m.place
				return
	lines[best].push_back(g)
	g.place = best


func leave(g: Guest) -> void:
	for l: Array in lines:
		l.erase(g)


func waiting() -> int:
	return lines[0].size() + lines[1].size()


## Der Weg der Schlange: vom Schalter im Zickzack über den Vorplatz, und nur im Notfall weiter die Allee hinunter, nie bis ans Wasser.
static func _lay() -> void:
	var p: Array[Vector3] = [Vector3(2.2, 0, 43.4), Vector3(INNER, 0, 44.3), Vector3(INNER, 0, ROW_Z)]
	for r in ROWS:
		var z := ROW_Z + r * ROW_GAP
		p.push_back(Vector3(INNER if r % 2 else OUTER, 0, z))
		if r < ROWS - 1:
			p.push_back(Vector3(INNER if r % 2 else OUTER, 0, z + ROW_GAP))
	p.push_back(Vector3(INNER, 0, 80.0))
	var over := 0.0
	for i in p.size() - 1:
		var long := p[i].distance_to(p[i + 1])
		while over < long:
			_track.push_back(p[i].lerp(p[i + 1], over / long))
			over += STEP
		over -= long
		if i == p.size() - 3:
			_fits = _track.size()


func slot(lane: int, i: int) -> Vector3:
	if _track.is_empty():
		_lay()
	var p := _track[mini(i, _track.size() - 1)]
	if i > 0:
		p.z += 0.10 * sin(i * 2.3)
	return Vector3(p.x * side(lane), 0, p.z)


## Auf dem Vorplatz stellt man sich gleich hinten an, statt erst bis zum Tor zu laufen.
static func square(p: Vector3) -> bool:
	return absf(p.x) < 8.6 and p.z < ROW_Z + ROWS * ROW_GAP + 1.0


## So viele Gäste dürfen noch aussteigen, ohne dass die Schlange überläuft. coming: schon unterwegs hierher.
## In der Zeit, die sie für den Weg brauchen, kommen vorne auch welche dran.
func room(coming: int) -> int:
	if _track.is_empty():
		_lay()
	return maxi(0, lanes() * (_fits + int(SPEED[level - 1] * 18.0)) - waiting() - coming)


## Bänder kommen Reihe für Reihe dazu, wenn es voller wird, und verschwinden erst, wenn es deutlich leerer ist.
func _rope_off(lane: int) -> void:
	var per := _fits / float(ROWS)
	var n: int = lines[lane].size()
	var want := clampi(ceili((n - 3) / per), 0, ROWS) if lane < lanes() else 0
	var now: int = _rows[lane]
	if want > now or want < now and (lane >= lanes() or clampi(ceili((n + 4) / per), 0, ROWS) < now):
		_rows[lane] = want
		for r in ROWS - 1:
			var band: Node3D = _bands[lane][r]
			var on_ := r < want - 1
			if on_ and not band.visible:
				band.visible = true
				band.scale.y = 0.05
				band.create_tween().tween_property(band, "scale:y", 1.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			elif not on_:
				band.visible = false


func tick(dt: float) -> void:
	_fair_t -= dt
	if _fair_t <= 0.0:
		_fair_t = 3.0
		_count_worth()
	fast = maxf(0.0, fast - dt)
	full = maxf(0.0, full - dt)
	talk = maxf(0.0, talk - dt * 0.0015)
	for lane in 2:
		_rope_off(lane)
		_serve(lane, dt * (SPEED[level - 1] + (1.2 if fast > 0.0 else 0.0)))
		var b: Dictionary = _booth[lane]
		b.open = move_toward(b.open, 1.0 if not _deal[lane].is_empty() and _wait[lane] > 0.35 and _wait[lane] < 1.2 else 0.0, dt * 5.0)
		(b.drawer as Node3D).position.z = 0.06 + smoothstep(0.0, 1.0, b.open) * 0.36
		b.hop = maxf(0.0, b.hop - dt * 2.2)
		(b.keeper as Node3D).position.y = 0.78 + absf(sin(b.hop * PI * 2.0)) * 0.13 + sin(Game.gtime * 2.0 + lane) * 0.012
		_turn[lane] = maxf(0.0, _turn[lane] - dt * 2.4)
		_arms[lane].rotation.y -= side(lane) * dt * 2.4 * TAU / 3.0 * float(_turn[lane] > 0.0)


func _serve(lane: int, dt: float) -> void:
	var line: Array = lines[lane]
	if line.is_empty() or not (line[0] as Guest).at_slot():
		_wait[lane] = 0.0
		_deal[lane] = {}
		return
	var g: Guest = line[0]
	var b: Dictionary = _booth[lane]
	var was: float = _wait[lane]
	_wait[lane] += dt
	if g.fam and _deal[lane].is_empty() and _hold[lane] < 9.0 and not _all_here(g, line):
		_wait[lane] = 0.0
		_hold[lane] += dt
		return
	if _deal[lane].is_empty():
		_hold[lane] = 0.0
		_deal[lane] = choose(g, line)
		(b.show as Label3D).text = str(_deal[lane].cost) if _deal[lane].id != "" else "?"
	var d: Dictionary = _deal[lane]
	var at: Vector3 = (b.node as Node3D).global_transform * Vector3(0.4, 1.2, 0.55)
	if d.id == "":
		if _wait[lane] > 0.8:
			_done(lane)
			var lot: Array = line.slice(0, party(line))
			today["away"] = int(today.get("away", 0)) + lot.size()
			park.crowd.wish("price", position)
			talk = minf(1.0, talk + 0.05)
			for m: Guest in lot:
				m.turn_away()
		return
	if was < 0.3 and _wait[lane] >= 0.3:
		park.crowd.toss("coin", g.hand_pos(), at, 0.35, 0.3)
		Sfx.at("coin", at, 0.45)
	if was < 0.75 and _wait[lane] >= 0.75:
		b.hop = 1.0
		Sfx.at("register", at, 0.4)
		park.crowd.toss("ticket", at, g.hand_pos(), 0.35, 0.3)
	if _wait[lane] >= 1.25:
		var n: int = d.n
		var group: Array = line.slice(0, n)
		_done(lane)
		sell(d.id, d.cost, 1 if d.id == "fam" else n)
		park.crowd.price_tag(at + Vector3.UP * 1.6, d.cost)
		for i in group.size():
			(group[i] as Guest).admitted(d.id, float(d.cost) / n, lane, i)


func _all_here(g: Guest, line: Array) -> bool:
	return g.fam.list.all(func(m: Guest) -> bool: return m.ticket != "" or m.state == Guest.LEAVE or (m in line and m.in_place()))


## So viele aus derselben Familie stehen vorne an.
static func party(line: Array) -> int:
	var n := 1
	while n < line.size() and (line[0] as Guest).fam != null and (line[n] as Guest).fam == (line[0] as Guest).fam:
		n += 1
	return n


func _done(lane: int) -> void:
	_wait[lane] = 0.0
	_deal[lane] = {}


func sell(id: String, cost: int, n := 1) -> void:
	today[id] = int(today.get(id, 0)) + n
	talk = maxf(0.0, talk - (0.03 * n if id != "fam" else 0.06))
	sold[id] = int(sold.get(id, 0)) + n
	Game.count_stat("tickets")
	if int(Game.stats.tickets) == 8:
		Game.say.emit("Die ersten Gäste haben bezahlt! Tippe das Kassenhäuschen am Tor an, dann kannst du die Preise ändern.")
	Game.earn(cost, "gate")


## Wer durchs Drehkreuz geht, dreht es ein Stück weiter.
func spin(lane: int) -> void:
	_turn[lane] = 1.0


## Welche Karte nimmt dieser Gast? {id, cost, n}, id "" heißt: alles zu teuer.
func choose(g: Guest, line: Array) -> Dictionary:
	var limit := _fair * g.purse
	var day: int = price.day
	var n := party(line) if not line.is_empty() else 1
	var cash := g.money if g.fam == null or n == 1 else g.fam.purse() / n
	var single := "day" if on.day else ""
	if on.eve and evening() and (single == "" or price.eve < day):
		single = "eve"
	var best := {"id": "", "cost": 0, "n": 1}
	var gain := 0.0
	if single != "" and price[single] <= cash:
		gain = limit - price[single] + 0.01
		if gain > 0.0:
			best = {"id": single, "cost": int(price[single]) * n, "n": n}
	if on.fam and n > 1:
		var per := float(price.fam) / n
		if limit - per > maxf(0.0, gain) and per <= cash:
			gain = limit - per
			best = {"id": "fam", "cost": int(price.fam), "n": n}
	if on.band and price.band <= cash * 0.9:
		var worth := limit + _rides * g.keen * (0.55 if evening() else 1.0)
		if worth - price.band > maxf(0.0, gain):
			best = {"id": "band", "cost": int(price.band) * n, "n": n}
	return best


## Liegt der Klick auf einem Kassenhäuschen?
func hit(o: Vector3, d: Vector3) -> bool:
	for lane in lanes():
		var c: Vector3 = (_booth[lane].node as Node3D).position
		if AABB(c + Vector3(-1.4, 0, -1.4), Vector3(2.8, 3.8, 2.8)).intersects_ray(o, d) != null:
			return true
	return false


func to_dict() -> Dictionary:
	return {"level": level, "price": price, "on": on, "today": today, "sold": sold, "talk": talk}


func from_dict(d: Dictionary) -> void:
	if d.is_empty():
		# alter Spielstand ohne Kasse: faire Preise, zwei Kassen geschenkt, wenn der Park schon groß ist
		level = 2 if park.count_kinds("ride") > 6 else 1
		use_tips.call_deferred()
	else:
		level = clampi(int(d.level), 1, TOP)
		for id: String in TICKETS:
			price[id] = int(d.price.get(id, price[id]))
			on[id] = bool(d.on.get(id, true))
		talk = float(d.get("talk", 0.0))
		for k: String in d.get("today", {}):
			today[k] = int(d.today[k])
		for k: String in d.get("sold", {}):
			sold[k] = int(d.sold[k])
	_apply()
