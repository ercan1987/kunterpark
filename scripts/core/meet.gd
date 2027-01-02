class_name Meet
extends Node
## Das Treffen im Park: andere Kinder sehen, einlassen, gemeinsam Sterne suchen, Geschenke bekommen.
## Rollen: „platz“ (offener Treffpunkt), „wirt“ (eigener Park ist offen), „gast“ (im Park eines Freundes).

signal changed
signal knock(id: String)
signal race(id: String, m: Dictionary)      ## Tierrennen, siehe Hud.hear_race()

const SLOT := 180                  ## so lange (s) liegen dieselben Sterne
const STARS := 10

static var role := ""              ## überlebt den Szenenwechsel zusammen mit Net
static var code: Array = []

var co := Together.new(self)       ## zusammen bauen
var park: Park
var rig: CamRig
var tools: BuildTools
var buddies := {}                  ## Kennung -> Buddy
var asks: Array = []               ## wer beim Wirt anklopft
var inside := {}                   ## wen der Wirt hereingelassen hat: Kennung -> Stand des Parks, den er kennt
var stars: Array = []              ## [{p, node, by}] by: "" noch da, "me" selbst gefunden, sonst von anderen
var slot := -1
var mine := 0
var _send_t := 0.0
var _idle_t := 0.0
var _last := {}
var _was := Vector3.ZERO
var _vel := Vector3.ZERO
var _build_t := 3.0
var _gifts_t := 0.0


func _ready() -> void:
	Net.got.connect(_hear)
	Net.joined.connect(_joined)
	Net.gone.connect(_gone)
	Net.changed.connect(func() -> void: changed.emit())
	if Net.online() and role in ["platz", "gast"]:
		_joined.call_deferred("")
		Net.send({"k": "in"})


static func meta(host: bool) -> Dictionary:
	return {"n": [Net.how, Net.who], "l": Guest.pack(Game.look), "h": int(host)}


# --- Kommen und Gehen ----------------------------------------------------------------------------

func open_park() -> void:
	role = "wirt"
	code = Net.new_code()
	inside.clear()
	asks.clear()
	co.stop()
	Net.enter(Net.room_of(code), meta(true))


func close_all() -> void:
	for id: String in buddies.keys():
		_drop(id)
	_clear_stars()
	inside.clear()
	asks.clear()
	co.stop()
	role = ""
	Net.leave()
	changed.emit()


func let_in(id: String, yes: bool, build := false) -> void:
	asks.erase(id)
	if not Net.people.has(id):
		return
	if yes:
		inside[id] = _state()
		if build:
			co.allow(id, true)
		Net.send({"k": "yes", "to": id, "p": Share.from_save(Game.to_dict())})
	else:
		Net.send({"k": "no", "to": id})
	changed.emit()


func _joined(id: String) -> void:
	_idle_t = 0.0                  # Neue sollen gleich sehen, wo ich bin
	_send_t = minf(_send_t, 0.2)
	_last = {}
	if role == "wirt" and co.helpers.has(id):
		co.tell(id, true)          # war nur kurz weg
	if role == "platz" and Net.people.size() + 1 > Net.MOST and _youngest():
		_next_room()
	changed.emit()


## Ist es voll, zieht der mit der größten Kennung in den nächsten Raum um.
func _youngest() -> bool:
	return Net.people.keys().all(func(k: String) -> bool: return k < Net.me)


func _next_room() -> void:
	var n := int(Net.room.get_slice("-", Net.room.get_slice_count("-") - 1)) + 1
	Net.enter(plaza_room(n), meta(false))


static func plaza_room(n := 1) -> String:
	return "kp1-platz-%d-%d" % [Platz.VERSION, n]


func _gone(id: String) -> void:
	asks.erase(id)
	if buddies.has(id):
		Game.toast.emit(Loc.f("%s ist gegangen.", buddies[id].name), "hand")
	_drop(id)
	if role == "gast" and Net.host() == "" and Net.on():
		Game.say.emit("Der Park ist wieder zu. Du kannst dich hier noch in Ruhe umschauen!")
	changed.emit()


func _drop(id: String) -> void:
	if buddies.has(id):
		buddies[id].quit()
		buddies.erase(id)


## Jemanden nicht mehr sehen, bis das Spiel neu startet.
func hide_one(id: String) -> void:
	Net.hidden.push_back(id)
	if co.helpers.has(id):
		co.allow(id, false)
	inside.erase(id)
	asks.erase(id)
	_drop(id)
	changed.emit()


func names() -> Array:
	return Net.people.keys().filter(func(id: String) -> bool: return not id in Net.hidden and (role != "wirt" or inside.has(id)))


# --- Nachrichten ----------------------------------------------------------------------------------------

func _hear(id: String, m: Dictionary) -> void:
	if m.has("to") and str(m.to) != Net.me:
		return
	var host := id == Net.host()
	match str(m.get("k", "")):
		"want":
			if role == "wirt" and not id in asks:
				if inside.has(id):
					let_in(id, true)
				elif asks.size() < 5:
					asks.push_back(id)
					knock.emit(id)
					changed.emit()
		"in":
			if role == "wirt" and inside.has(id):
				_catch_up(id)
				if co.helpers.has(id):
					co.tell(id, true)
				Game.toast.emit(Loc.f("%s ist da!", Net.people[id].name), "handshake")
			_joined("")
			if slot >= 0 and _first():
				Net.send({"k": "all", "to": id, "t": slot, "g": range(stars.size()).filter(func(i: int) -> bool: return stars[i].by != "")})
		"look":                             # hat sich gerade umgezogen
			if m.get("l") is Array and m.l.size() == 5 and Net.people.has(id):
				Net.people[id].look = m.l.map(func(v: Variant) -> int: return Share._n(v, 0, 99))
				if buddies.has(id):
					buddies[id].put_on(Guest.unpack(Net.people[id].look))
		"p":
			if role == "wirt" and not inside.has(id):
				return
			if not buddies.has(id):
				var b := Buddy.new()
				b.park = park
				b.crowd = park.crowd
				b.id = id
				b.phase = randf()
				b.dress_up(Net.people[id])
				park.crowd.join(b)
				buddies[id] = b
				changed.emit()
			buddies[id].hear(m)
		"rq", "rj", "rg", "rp", "rn":
			if role != "wirt" or inside.has(id):
				race.emit(id, m)
		"five":
			var pl := park.crowd.player
			if pl and buddies.has(id):
				_five(buddies[id])
				pl.yaw = atan2(buddies[id].pos.x - pl.pos.x, buddies[id].pos.z - pl.pos.z)
				pl.do_emote(9, 1.0)
		"s":
			if Share._n(m.get("t"), 0, 1 << 40) == slot:
				_take(Share._n(m.get("n"), 0, STARS - 1), id)
		"all":
			if Share._n(m.get("t"), 0, 1 << 40) == slot and m.get("g") is Array:
				for i: Variant in m.g:
					_take(Share._n(i, 0, STARS - 1), id, true)
		"gift":
			if role == "wirt" and inside.has(id) and _gifts_t <= 0.0:
				var g := Gifts.check(m.get("g"))
				if Gifts.keep(g):
					_gifts_t = 1.0
					Sfx.ui("fanfare")
					Game.toast.emit(Loc.f("Ein Geschenk von %s!", Net.people[id].name), "present")
					changed.emit()
		"b":
			if role == "gast" and host:
				_rebuild(m)
		"do":
			if role == "wirt" and inside.has(id):
				co.request(id, m)
		"co", "done", "yay", "full", "sum":
			if role == "gast" and host:
				co.hear(m)


## Wer antwortet Neuen? Der mit der kleinsten Kennung, sonst reden alle durcheinander.
func _first() -> bool:
	return Net.people.keys().all(func(k: String) -> bool: return k > Net.me)


func give(g: Dictionary) -> bool:
	if role != "gast" or Net.host() == "":
		return false
	Net.send({"k": "gift", "to": Net.host(), "g": g})
	return true


# --- Jedes Bild ------------------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if not Net.online():
		return
	_gifts_t -= dt
	var pl := park.crowd.player
	if pl:
		if dt > 0.0:
			_vel = _vel.lerp((pl.pos - _was) / dt, 0.3) if pl.pos.distance_to(_was) < 2.0 else Vector3.ZERO
		_was = pl.pos
	_say(dt, pl)
	_hunt(pl)
	co.tick(dt)
	if role == "wirt" and not inside.is_empty():
		_build_t -= dt
		if _build_t <= 0.0:
			_build_t = 3.0
			for id: String in inside:
				if Net.people.has(id):
					_catch_up(id)


## Eigene Bewegung melden. Je voller der Raum, desto seltener, damit der Server nicht überläuft.
func _say(dt: float, pl: PlayerGuest) -> void:
	_send_t -= dt
	_idle_t -= dt
	if _send_t > 0.0 or not Net.on() or names().is_empty():
		return
	var n := names().size() + 1
	var m := {}
	if pl:
		var v := Vector2(_vel.x, _vel.z) if pl.state == Guest.FREE else Vector2.ZERO
		if v.length() < 0.3:
			v = Vector2.ZERO
		m = {"x": snappedf(pl.pos.x, 0.01), "z": snappedf(pl.pos.z, 0.01), "y": snappedf(pl.pos.y, 0.01) if pl.state == Guest.SIT else 0.0, "w": snappedf(wrapf(pl.yaw, -PI, PI), 0.01),
			"o": pl.pose if pl.pose <= 17 else 1, "v": [snappedf(v.x, 0.1), snappedf(v.y, 0.1)], "e": Catalog.thing_id(pl.in_hand(), pl.size) if pl.in_hand() in Crowd.FOOD else pl.in_hand(), "f": [pl.bites, int(pl.bite_t > 0.0)], "h": pl.hat, "b": int(pl.balloon)}
		if pl.state == Guest.RIDE and pl.ride:
			m = {"x": m.x, "z": m.z, "w": m.w, "e": m.e, "f": m.f, "h": m.h, "b": m.b, "r": [pl.ride.origin.x, pl.ride.origin.y, pl.seat]}
			m.x = snappedf(pl.ride.position.x, 0.1)
			m.z = snappedf(pl.ride.position.z, 0.1)
			m.w = 0.0
	else:
		m = {"x": snappedf(rig.focus.x, 0.5), "z": snappedf(rig.focus.z, 0.5), "c": 1}
		var g := tools.ghost
		if tools.tool == BuildTools.PLACE and g:
			m["t"] = g.id          # der Bauplan in der Hand, damit die anderen ihn sehen
			m["g"] = [g.origin.x, g.origin.y, g.rot]
		elif tools.tool in [BuildTools.PATH, BuildTools.TRACK]:
			m["t"] = "path" if tools.tool == BuildTools.PATH else "track"
	if m == _last and _idle_t > 0.0:
		return
	_last = m.duplicate()
	_idle_t = 8.0
	_send_t = maxf(0.3, n * n / 40.0) if pl else maxf(0.4, n * n / 30.0) if m.has("g") else 1.0
	m["k"] = "p"
	Net.send(m)


func _five(b: Buddy) -> void:
	Fx.burst(park, b.pos + Vector3.UP * 1.5, "stars", 0.8)
	Sfx.at("clap", b.pos, 1.0)
	b.show("handshake" if "handshake" in Crowd.ICONS else "heart", 2.0)


func high_five(b: Buddy) -> void:
	var pl := park.crowd.player
	pl.yaw = atan2(b.pos.x - pl.pos.x, b.pos.z - pl.pos.z)
	pl.do_emote(9, 1.0)
	pl.feel(8.0, "heart")
	_five(b)
	Net.send({"k": "five", "to": b.id})


func near() -> Buddy:
	var pl := park.crowd.player
	if pl:
		for id: String in buddies:
			var b: Buddy = buddies[id]
			if not b.chef and b.state != Guest.RIDE and b.pos.distance_to(pl.pos) < 2.1:
				return b
	return null


# --- Gemeinsame Sternensuche ------------------------------------------------------------------------------

func _hunt(pl: PlayerGuest) -> void:
	var now := int(Time.get_unix_time_from_system() / SLOT)
	var play := not names().is_empty() and Net.on()
	if now != slot or stars.is_empty() and play:
		_clear_stars()
		slot = now
		mine = 0
		if play:
			_lay()
	for s: Dictionary in stars:
		if s.by == "":
			s.node.position.y = 0.95 + sin(Game.gtime * 2.4 + s.p.x) * 0.16
			s.node.visible = pl != null
			if pl and pl.state in [Guest.FREE, Guest.EMOTE] and Vector2(s.p.x - pl.pos.x, s.p.z - pl.pos.z).length() < 1.25:
				var i := stars.find(s)
				Net.send({"k": "s", "t": slot, "n": i})
				_take(i, "me")


func _lay() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = hash("%s %d" % [Net.room, slot])
	var ways: Array[Vector2i] = []
	for i in Park.N * Park.N:
		if park.path[i] and Park.inside(Park.at_ix(i)):
			ways.push_back(Park.at_ix(i))
	if ways.size() < STARS * 2:
		return
	for i in STARS:
		var p := Park.pos_of(ways[r.randi() % ways.size()])
		var n := Sprite3D.new()
		n.texture = Catalog.icon("star")
		n.pixel_size = 0.0075
		n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		n.position = p + Vector3.UP
		park.add_child(n)
		stars.push_back({"p": p, "node": n, "by": ""})
	changed.emit()


func _take(i: int, by: String, quiet := false) -> void:
	if i >= stars.size() or stars[i].by != "":
		return
	stars[i].by = by
	(stars[i].node as Node3D).visible = false
	if not quiet:
		Fx.burst(park, stars[i].p + Vector3.UP, "stars", 0.7)
		Sfx.at("chime", stars[i].p, 0.9)
	if by == "me":
		mine += 1
		Game.toast.emit(Loc.f("Stern gefunden! %d von %d", [found(), stars.size()]), "star")
	if found() == stars.size() and not quiet:
		Fx.fireworks(park, 5, park.crowd.player.pos if park.crowd.player else Vector3.ZERO)
		Sfx.ui("fanfare")
		park.crowd.cheer_all()
		if mine > 0 and Gifts.keep({"t": "coins", "id": "", "s": 0}):
			Game.say.emit("Alle Sterne gefunden, zusammen geschafft! Ein Sternenbeutel wartet zu Hause auf dich.")
		else:
			Game.say.emit("Alle Sterne sind gefunden! Bald gibt es neue.")
	changed.emit()


func found() -> int:
	return stars.filter(func(s: Dictionary) -> bool: return s.by != "").size()


func _clear_stars() -> void:
	for s: Dictionary in stars:
		s.node.queue_free()
	stars.clear()


# --- Der Wirt baut weiter, die Gäste sehen es ----------------------------------------------------------------

## Gleich nachsehen, was sich geändert hat.
func soon() -> void:
	_build_t = minf(_build_t, 0.25)


func _state() -> Dictionary:
	var o := {}
	for b in park.buildings:
		if b.def.has("fixed") or b is Coaster and not (b as Coaster).finished_track:
			continue
		var e := Share.one(b.to_dict(), b.id)
		if b.works > 0.0:          # Baustelle: wie lange der Umbau insgesamt dauert
			for x: Variant in [1, 0, "", []].slice(e.size() - 4):
				e.push_back(x)
			e.push_back(int(b.works_all))
		o["%d,%d,%s" % [e[1], e[2], b.id]] = e
	return {"b": o, "w": park.path.duplicate()}


func _catch_up(id: String) -> void:
	var now := _state()
	var old: Dictionary = inside[id]
	var del := []
	var add := []
	for k: String in old.b:
		if not now.b.has(k) or now.b[k] != old.b[k]:
			del.push_back([old.b[k][1], old.b[k][2], old.b[k][0]])
	for k: String in now.b:
		if not old.b.has(k) or now.b[k] != old.b[k]:
			add.push_back(now.b[k])
	var way := []
	if now.w != old.w:
		for i in Park.N * Park.N:
			if now.w[i] != old.w[i]:
				way.append_array([i, now.w[i]])
	inside[id] = now
	if not (del.is_empty() and add.is_empty() and way.is_empty()):
		Net.send({"k": "b", "to": id, "del": del.slice(0, 400), "add": add.slice(0, 400), "way": way.slice(0, 4000)})


func _rebuild(m: Dictionary) -> void:
	var stay := {}                 # nur verändert: umbauen statt abreißen, sonst fliegen alle aus der Bahn
	if m.get("add") is Array:
		for e: Variant in m.add:
			if e is Array and e.size() >= 4:
				stay["%s,%s,%s" % [e[1], e[2], e[0]]] = true
	if m.get("del") is Array:
		for e: Variant in (m.del as Array).slice(0, 400):
			if e is Array and e.size() == 3:
				var b := co._find(e)
				if b and not stay.has("%s,%s,%s" % e) and not b.def.has("fixed") and not co.is_new(b):
					park.remove(b, false)
	if m.get("way") is Array:
		var w: Array = m.way
		for i in mini(w.size() / 2, 2000):
			var c := Park.at_ix(Share._n(w[i * 2], 0, Park.N * Park.N - 1))
			if Park.inside(c) and park.building_at(c) == null:
				park.set_path(c, Share._n(w[i * 2 + 1], 0, 1) == 1)
		park.paths_changed()
	if m.get("add") is Array:
		for e: Variant in (m.add as Array).slice(0, 400):
			if e is Array and e.size() >= 4:
				var b := co._find([e[1], e[2], e[0]])
				if b:
					_alter(b, e)
					continue
				b = Share.put(park, str(e[0]), e)
				if b and e.size() > 8:
					_alter(b, e)
				if b:
					Fx.burst(park, b.position, "dust", maxf(b.size.x, b.size.y) * 0.9)
					if b is Coaster:
						(b as Coaster).finished_track = (b as Coaster).valid()
						park.update_low(b as Coaster)


## Gebäude steht schon: Stufe, Farbe, Name, Strecke oder Baustelle anpassen.
func _alter(b: Building, e: Array) -> void:
	var l := Share._n(e[4], 1, Catalog.MAX_LEVEL) if e.size() > 4 else 1
	var works := Share._n(e[8], 0, 200) if e.size() > 8 else 0
	if works > 0 and b.works <= 0.0 and b.level == l and b.level < Catalog.MAX_LEVEL:
		b.start_works()
	elif works == 0 and l == b.level + 1 and b.works > 0.0:
		b.hurry(999.0)
	elif works == 0 and l != b.level:
		b.works = 0.0
		b.cordon("")
		b.set_level(l)
	var h := (Share._n(e[5], 0, 100) if e.size() > 5 else 0) / 100.0
	if absf(h - b.hue) > 0.006:
		b.set_hue(h)
	var n := Saves.clean(e[6]) if e.size() > 6 and e[6] is String else ""
	if n != b.nick:
		b.set_nick(n)
	if b is Ride and Tall.fits(b.id):
		Share.grow(b as Ride, e[7] if e.size() > 7 and e[7] is Array else [])
	if b is Coaster and e.size() > 7 and e[7] is Array:
		var c := b as Coaster
		if c.editing or co.is_new(c) or JSON.stringify(JSON.parse_string(JSON.stringify(Share.one(c.to_dict(), "").slice(7, 8)))) == JSON.stringify([e[7]]):
			return
		c.evacuate()
		Share._track(c, e[7])
		c.rebuild()
		c.finished_track = c.valid()
		park.update_low(c)
