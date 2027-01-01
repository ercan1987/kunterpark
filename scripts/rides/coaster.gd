class_name Coaster
extends Ride
## Bahnen aus dem Baukasten: Station plus frei gebaute Strecke. Rasende Raupe, Panoramabahn und Kanufahrt.

const PARK_S := 8.8
## Was die drei Baukasten-Bahnen unterscheidet. meter = Preis je Meter Strecke.
const SKIN := {
	"coaster": {"cars": 6, "gap": 1.6, "meter": 6.0, "top": 15.0, "word": "Achterbahn"},
	"mono": {"cars": 4, "gap": 2.12, "meter": 5.0, "top": 9.0, "word": "Panoramabahn"},
	"river": {"cars": 3, "gap": 3.1, "meter": 8.0, "top": 10.0, "word": "Kanufahrt"},
}

var points: Array = []            ## {p: Vector3, loop: bool}
var track: CoasterTrack
var s := PARK_S
var paid := 0                     ## schon bezahlte Streckenlänge in Münzen
var finished_track := false       ## Strecke gebaut und abgenommen
var _train: Array[Node3D] = []
var _rail: MeshInstance3D
var _pillar: MultiMeshInstance3D
var _foot: MultiMeshInstance3D
var _clack := 0.0
var _bodies: Array[Node3D] = []    ## bei den Bahnen aus CoasterTypes: pendelt und dreht sich im Wagen
var _wings: Array[Node3D] = []
var _steam: CPUParticles3D
var _shot := false
var _sway := PackedFloat32Array()
var _turn := PackedFloat32Array()
var _beat := 0.0
var shut := true                 ## im Baukasten: die Runde ist zu
var editing := false              ## im Baukasten: der Zug fährt zur Probe
var gap := 1.6
var _splash := 0.0
var _falling := false              ## gerade geht es bergab
var _drop := 0.0                   ## so tief ging es schon hinunter
var _yelled := false               ## für diese Abfahrt wurde schon gejubelt
var old_line := false             ## fährt noch die Linie von vor 2027, weil die neue nicht passt
var _gear: TrackGear
var _old := false                  ## Spielstand von vor der strengeren Bewertung


func style() -> String:
	return def.get("style", "coaster")


func skin() -> Dictionary:
	return skin_for(style())


static func skin_for(st: String) -> Dictionary:
	return SKIN[st] if SKIN.has(st) else CoasterTypes.T[st] if CoasterTypes.has(st) else TrackExtra.skin_of(st)


## Gehört diese Bahn zu denen, die man selbst baut?
static func knows(st: String) -> bool:
	return SKIN.has(st) or CoasterTypes.has(st)


func kind() -> String:
	return skin().get("kind", style())


const TALL := 3.0                 ## seit 2027 darf jede Strecke dreimal so hoch hinaus

func top() -> float:
	return float(skin().top) * TALL


func can_loop() -> bool:
	return skin().get("loops", kind() == "coaster")


## So tief darf die Strecke höchstens gehen (hängende Wagen brauchen Platz nach unten).
func floor_y() -> float:
	return float(skin().get("floor", 1.4))


## Hier verlässt die Schiene den Bahnhof, und hier kommt sie wieder an.
func way_out() -> Vector3:
	return CoasterTrack.exit(global_transform, float(skin().get("y", CoasterTrack.TRACK_Y)))


func way_in() -> Vector3:
	return CoasterTrack.entry(global_transform, float(skin().get("y", CoasterTrack.TRACK_Y)))


## Fahrtrichtung an diesen beiden Stellen.
func dir_out() -> Vector3:
	return (global_transform.basis * Vector3.RIGHT).normalized()


func dir_in() -> Vector3:
	return dir_out()


## Nach dem Bauen, auch nach dem Abbrechen.
func settled() -> void:
	pass


func _build() -> void:
	var st := style()
	gap = skin().gap
	if CoasterTypes.has(st):
		_build_type(st)
		return
	cam_off = {"coaster": Vector3(0, 1.92, -0.9), "mono": Vector3(0, 1.2, -0.42), "river": Vector3(0, 1.42, -0.62)}[st]
	snap = Vector3(2.3, 1.75, 2.7)
	part(st + "_station")
	_rail = MeshInstance3D.new()
	_rail.top_level = true
	_rail.material_override = mat
	add_child(_rail)
	_pillar = _multi(st + "_pillar")
	_foot = _multi("river_foot" if st == "river" else "coaster_foot")
	for i in int(skin().cars):
		var c := Node3D.new()
		c.top_level = true
		add_child(c)
		_train.push_back(c)
		match st:
			"mono":
				part("mono_car%d" % (0 if i == 0 else 1), c)
				for z: float in [0.42, -0.48]:
					seat(c, Vector3(-0.26, 0.46, z))
					seat(c, Vector3(0.26, 0.46, z))
			"river":
				part("river_boat%d" % i, c)
				for z in 3:
					seat(c, Vector3(0, 0.2, 0.7 - z * 0.68))
			_:
				part("coaster_head" if i == 0 else "coaster_car%d" % (i % 2), c)
				if i > 0:
					seat(c, Vector3(-0.25, 0.42, 0.0))
					seat(c, Vector3(0.25, 0.42, 0.0))


## Bahnen aus CoasterTypes: Bahnhof, Kopfwagen, Wagen, bewegliche Teile.
func _build_type(st: String) -> void:
	var k := skin()
	cam_off = k.cam
	snap = Vector3(2.3, 1.75, 2.7) if not k.has("drop") else Vector3(2.6, -0.4, 2.9)
	part(st + "_station")
	_rail = MeshInstance3D.new()
	_rail.top_level = true
	_rail.material_override = mat
	add_child(_rail)
	for i in int(k.cars):
		var c := Node3D.new()
		c.top_level = true
		add_child(c)
		_train.push_back(c)
		var b := Node3D.new()
		c.add_child(b)
		_bodies.push_back(b)
		var head: bool = i == 0 and ResourceLoader.exists("res://assets/meshes/%s_head.res" % st)
		part(st + "_head" if head else "%s_car%d" % [st, i % 2], b)
		if ResourceLoader.exists("res://assets/meshes/%s_top.res" % st):       # bleibt an der Schiene, während der Wagen pendelt
			part(st + "_top", c)
		if k.has("flap"):
			for g: float in [1.0, -1.0]:
				var w := Node3D.new()
				w.position = k.flap[0] * Vector3(g, 1, 1)
				w.scale.x = g
				b.add_child(w)
				part(st + "_wing", w)
				_wings.push_back(w)
		if head and not k.get("head_seats", false):
			continue
		for p: Array in k.seats:
			seat(b, Vector3(p[0], p[1], p[2]), float(p[3]) if p.size() > 3 else 0.0)
	if k.get("smoke", false):          # Dampf aus dem Schornstein der Lok
		_steam = Fx.smoke()
		_steam.position = Vector3(0, 1.5, 0.3)
		_steam.amount = 12
		_steam.lifetime = 1.5
		_steam.scale_amount_min = 0.2
		_steam.scale_amount_max = 0.55
		_steam.color = Color("f4f0ea")
		_steam.emitting = false
		_bodies[0].add_child(_steam)
	_sway.resize(_bodies.size())
	_turn.resize(_bodies.size())


## 0 steht: auf Skiern und Surfbrettern fährt niemand im Sitzen.
func pose_of(i: int) -> int:
	return (9 if arms_up and i % 2 == 0 else 0) if skin().get("stand", false) else super(i)


## Pendeln, Drehen, Galoppieren, Flügelschlag.
func _move_bodies(dt: float, v: float) -> void:
	var k := skin()
	if _steam and _steam.emitting != (v > 0.5):
		_steam.emitting = v > 0.5
	for i in _bodies.size():
		var b := _bodies[i]
		var q := s - i * gap
		var a := track.at(q - 0.8).basis.z
		var c := track.at(q + 0.8).basis.z
		var yaw := Vector2(a.x, a.z).angle_to(Vector2(c.x, c.z)) / 1.6 if absf(a.y) < 0.9 and absf(c.y) < 0.9 else 0.0       # Bogen je Meter, rechts positiv
		var t := Basis.IDENTITY
		if k.has("swing"):
			var want := clampf(yaw * v * v * 0.05 * float(k.swing), -0.7, 0.7)
			_sway[i] = lerpf(_sway[i], want + sin(Game.gtime * 1.9 + i * 0.7) * 0.05 * float(k.swing), minf(1.0, dt * 2.6))
			t = Basis(Vector3.BACK, _sway[i])
		if k.has("spin"):
			_turn[i] = fposmod(_turn[i] + dt * float(k.spin) * (0.35 + yaw * v * 1.3) if v > 0.2 else _turn[i], TAU)
			if s < PARK_S + 1.0 or s > track.length + PARK_S - 7.0:      # zum Aussteigen wieder nach vorn
				_turn[i] = lerp_angle(_turn[i], 0.0, minf(1.0, dt * 2.0))
			t = t * Basis(Vector3.UP, _turn[i])
		b.position = Vector3.ZERO
		if k.has("hop"):
			var u := q * 1.9
			b.position.y = absf(sin(u)) * float(k.hop) * clampf(v / 4.0, 0.0, 1.0)
			t = t * Basis(Vector3.RIGHT, cos(u) * 0.09 * clampf(v / 4.0, 0.0, 1.0))
		if k.has("bob"):
			b.position.y = sin(Game.gtime * 2.3 + i) * float(k.bob) * 0.5 + float(k.bob) * 0.5
			t = t * Basis(Vector3.BACK, sin(Game.gtime * 1.7 + i * 1.3) * float(k.bob) * 0.8 - clampf(yaw * v * v * 0.02, -0.3, 0.3))
		b.basis = t
	for i in _wings.size():
		var g := 1.0 if i % 2 == 0 else -1.0
		var w := (34.0 if k.get("fast", false) else 7.0) * (0.35 + 0.65 * clampf(v / 6.0, 0.0, 1.0))
		_beat = fposmod(_beat + dt * w / _wings.size(), TAU * 50.0)
		_wings[i].rotation.z = g * sin(_beat + (i / 2) * 0.9) * float(k.flap[1])


func _ready() -> void:
	rebuild()


func _multi(mesh_name: String) -> MultiMeshInstance3D:
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = MultiMesh.new()
	mi.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	mi.multimesh.mesh = Catalog.mesh(mesh_name)
	mi.material_override = mat
	mi.top_level = true
	add_child(mi)
	return mi


func _calc() -> void:
	track = CoasterTrack.new(style())
	track.old_line = old_line and not editing
	track.build(global_transform, points)
	track.check(park, self)


## Nach dem Laden: Strecken aus der Zeit vor der genauen Prüfung fahren manchmal durch etwas hindurch. Sie heben sich von selbst darüber.
func tidy() -> void:
	if not finished_track or points.size() < 3 or track == null or track.bad_count == 0:
		return
	var was := points.duplicate(true)
	seed(hash(points.size()) + int(track.length))            # bei allen Mitspielern gleich
	var good := CoasterTrack.heal(self)
	randomize()
	if not good:
		points = was
		var t := CoasterTrack.new(style())                     # vielleicht passt noch die Linie von früher
		t.old_line = true
		old_line = t.build(global_transform, points).check(park, self) == 0
	rebuild()
	paid += rest_price()
	park.update_low(self)


## Kette, Motoren, Antriebsräder und Bremsen.
func _gear_up() -> void:
	if _gear == null:
		_gear = TrackGear.new(mat)
		add_child(_gear)
	_gear.visible = points.size() > 1 and kind() != "mono"
	if _gear.visible:
		_gear.build(track, style())


func _process(dt: float) -> void:
	# Kette und Räder laufen im Betrieb immer, zu sehen ist es nur in der Nähe
	if _gear and _gear.visible and state in [RUN, LOAD] and (finished_track or editing) and works <= 0.0 and global_position.distance_to(Sfx.listener) < 70.0:
		_gear.turn(dt * Game.speed, 3.0 if not wild else 5.5)


## Nur die Stützen neu stellen. Sagt, ob etwas zu tun war.
func stand_again() -> bool:
	if track == null or editing or not finished_track or points.is_empty():
		return false
	track.check(park, self)
	for i in track.bad.size():           # fertige Bahnen zeigen keine roten Stellen
		track.bad[i] = 0
	_stand_posts()
	return true


func _stand_posts() -> void:
	if _pillar:
		_stand()
	else:
		track.pillars(park, self)
		_rail.mesh = track.mesh()


## Strecke neu berechnen, z. B. nach jedem gesetzten Punkt.
func rebuild() -> void:
	_calc()
	if editing:
		park.make_way(track.soft)
		if park.world.wilds:
			park.world.wilds.follow()
	track.loose = editing and not shut
	_rail.global_transform = Transform3D.IDENTITY
	if _pillar == null:                    # Stützen zeichnet TrackLook gleich mit
		track.pillars(park, self)
	if finished_track and not editing:
		track.bad.fill(0)                  # fertige Bahnen zeigen keine roten Stellen
	_rail.mesh = track.mesh()
	_gear_up()
	if _pillar:
		_stand()
	fun = track.fun
	if _old and finished_track and track.bad_count == 0:
		_old = false
		price = mini(price, roundi(Guest.fair_price(self)))      # sonst wäre die Bahn plötzlich allen zu teuer
	thrill = clampf(0.35 + track.max_h * 0.03 + track.loops * 0.15 + track.max_v * 0.012, 0.3, 1.0) if kind() == "coaster" else clampf(0.2 + track.drops * 0.08 + track.max_h * 0.02, 0.2, 0.6) if style() == "river" else 0.15
	s = fposmod(s, maxf(track.length, 1.0)) if editing and points.size() > 1 else PARK_S
	_place_train()


## Stützen der drei alten Bahnen.
func _stand() -> void:
	_pillar.global_transform = Transform3D.IDENTITY
	_foot.global_transform = Transform3D.IDENTITY
	var pl := track.pillars(park, self)
	for k in 2:
		var mm: MultiMesh = [_pillar, _foot][k].multimesh
		mm.instance_count = pl[k].size()
		for i in pl[k].size():
			mm.set_instance_transform(i, pl[k][i])


func valid() -> bool:
	return points.size() >= 3 and track != null and track.bad_count == 0


func is_open() -> bool:
	return finished_track and super()


func _place_train(dt := 0.0, v := 0.0) -> void:
	for i in _train.size():
		_train[i].global_transform = track.at(s - i * gap)
	if not _bodies.is_empty():
		_move_bodies(dt, v)


## In drehenden Wagen dreht sich der Blick nicht mit, er zeigt in Fahrtrichtung.
func eye_seat(i: int) -> Transform3D:
	if not skin().has("spin"):
		return super(i)
	var per: int = (skin().seats as Array).size()
	var c := _train[clampi(i / per, 0, _train.size() - 1)].global_transform
	return c.translated_local(Vector3(0, skin().seats[0][1], 0))


func ear() -> Vector3:
	if Sfx.aboard == self:
		return Sfx.listener
	var best := _train[0].global_position
	for c in _train:
		if c.global_position.distance_squared_to(Sfx.listener) < best.distance_squared_to(Sfx.listener):
			best = c.global_position
	return best


func kind_of_sound() -> String:
	return kind()


func _start() -> void:
	s = PARK_S
	_shot = false
	_falling = false
	Sfx.at("latch", global_position, 0.6)
	Sfx.at("hiss", _train[0].global_position, 0.45)


func pace() -> float:
	return 1.0 if kind() != "mono" else super()


func _run(dt: float) -> void:
	# das Tempo richtet sich nach der Zugmitte, das wirkt über Kuppen natürlicher
	var v := track.speed_at(s - gap * _train.size() * 0.4) if s > PARK_S + 6.0 else 3.0
	v = minf(v, 1.0 + run_t * (5.0 if wild else 2.5)) if s < PARK_S + 5.0 else v
	s += v * dt
	if track.launch and not _shot and s > PARK_S + 5.0:        # Katapultstart
		_shot = true
		Sfx.on("roar" if skin().get("roar", false) else "whoosh", _train[0], 0.8)
		if rider_count() > 0:
			Sfx.on("woo", _train[1], 0.7)
	var i := int(fposmod(s, track.length) / track.length * track.pos.size()) % track.pos.size()
	arms_up = kind() != "mono" and (track.tan_[i].y < -0.25 or track.in_loop[i] == 1)
	_cheers(i, v * dt)
	if track.tan_[i].y < -0.35 and randf() < dt * 1.4:
		Sfx.at("whoosh", _train[0].global_position, 0.6)
	if track.lift[i] == 1:
		_clack -= dt
		if _clack <= 0.0:
			_clack = 0.16
			Sfx.at("clack", _train[0].global_position, 0.25)
		Sfx.drive(int(get_instance_id()) * 4 + 3, "chain", ear(), 0.55, clampf(0.7 + v * 0.07, 0.7, 1.3), Sfx.aboard == self)
	elif kind() == "coaster":
		if v > 6.5 and randf() < dt * 0.6:
			Sfx.on("wheels", _train[0], 0.45)
	_place_train(dt, v)
	if style() == "river":
		_wet(dt)


## Wer mitfährt, jubelt: Bei großen Abfahrten und im Looping kreischt der ganze Zug und saust damit vorbei,
## bei kleinen Hügeln gibt es ein Juhu, und unten wird gelacht. Je mehr mitfahren, desto lauter.
func _cheers(i: int, way: float) -> void:
	var down: float = track.tan_[i].y
	var n := rider_count() + (1 if player_seat >= 0 else 0)
	if n == 0 or kind() == "mono":
		return
	var loud := 0.45 + 0.55 * minf(1.0, n / 8.0)
	if down < -0.18 or track.in_loop[i] == 1:
		if not _falling:
			_falling = true
			_yelled = false
			_drop = 0.0
		_drop -= down * way
		if not _yelled and (track.in_loop[i] == 1 or _drop > 0.8):
			_yelled = true
			# wie tief geht es noch?
			var deep := _drop
			var j := i
			for k in track.pos.size():
				j = (j + 1) % track.pos.size()
				if track.tan_[j].y > -0.05:
					break
				deep += maxf(0.0, track.pos[(j - 1 + track.pos.size()) % track.pos.size()].y - track.pos[j].y)
			if deep > 3.2 or track.in_loop[i] == 1:
				Sfx.on("scream", _train[mini(1, _train.size() - 1)], loud)
			elif deep > 1.3:
				Sfx.on("woo", _train[0], loud * 0.8)
	elif _falling and down > -0.05:
		_falling = false
		if _drop > 2.0 and randf() < 0.55:
			Sfx.on("kidslaugh", _train[0], loud * 0.7)


## Unten am Wasserfall spritzt es.
func _wet(dt: float) -> void:
	_splash -= dt
	for c in _train:
		var q := s - _train.find(c) * gap
		var i := int(fposmod(q + 1.2, track.length) / track.length * track.pos.size()) % track.pos.size()
		var b := (i - 4 + track.pos.size()) % track.pos.size()
		if _splash <= 0.0 and track.tan_[b].y < -0.22 and track.tan_[i].y > -0.12:
			_splash = 0.7
			Fx.burst(park, track.pos[i] + Vector3.UP * 0.3, "splash", 1.2)
			Sfx.at("splash", track.pos[i], 0.8)


## Im Baukasten dreht der leere Zug Proberunden.
func _idle(dt: float) -> void:
	if editing and points.size() > 1:
		_run(dt)
		s = fposmod(s, track.length)


## So viel kostet die Strecke noch.
func rest_price() -> int:
	return maxi(0, track.cost() - paid)


func _finished() -> bool:
	if s >= track.length + PARK_S:
		s = PARK_S
		_place_train()
		Sfx.at("hiss", _train[0].global_position, 0.5)
		if rider_count() > 2 and track.length > 60.0:
			Sfx.at(["hooray", "kidslaugh", "clap"].pick_random(), _train[0].global_position, 0.6)
		return true
	return false


func evacuate() -> void:
	super()
	state = LOAD
	if not editing:
		s = PARK_S
	if track:
		_place_train()


func to_dict() -> Dictionary:
	var d := super()
	d["pts"] = points.map(func(q: Dictionary) -> Array: return [q.p.x, q.p.y, q.p.z, q.loop])
	d["done"] = finished_track
	d["paid"] = paid
	d["judge"] = 2
	return d


func from_dict(d: Dictionary) -> void:
	super(d)
	points = []
	for q: Array in d.get("pts", []):
		points.push_back({"p": Vector3(q[0], q[1], q[2]), "loop": bool(q[3])})
	paid = int(d.get("paid", 0))
	finished_track = bool(d.get("done", false))
	_old = int(d.get("judge", 1)) < 2
