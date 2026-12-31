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
var shut := true                 ## im Baukasten: die Runde ist zu
var editing := false              ## im Baukasten: der Zug fährt zur Probe
var gap := 1.6
var _splash := 0.0
var _falling := false              ## gerade geht es bergab
var _drop := 0.0                   ## so tief ging es schon hinunter
var _yelled := false               ## für diese Abfahrt wurde schon gejubelt
var _old := false                  ## Spielstand von vor der strengeren Bewertung


func style() -> String:
	return def.get("style", "coaster")


func skin() -> Dictionary:
	return skin_for(style())


static func skin_for(st: String) -> Dictionary:
	return SKIN[st] if SKIN.has(st) else TrackExtra.skin_of(st)


func kind() -> String:
	return skin().get("kind", style())


func can_loop() -> bool:
	return skin().get("loops", kind() == "coaster")


## Nach dem Bauen, auch nach dem Abbrechen.
func settled() -> void:
	pass


func _build() -> void:
	var st := style()
	gap = skin().gap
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


## Strecke neu berechnen, z. B. nach jedem gesetzten Punkt.
func rebuild() -> void:
	track = CoasterTrack.new(style()).build(global_transform, points)
	track.check(park, self)
	if editing:
		park.make_way(track.soft)
		if park.world.wilds:
			park.world.wilds.follow()
	track.loose = editing and not shut
	_rail.global_transform = Transform3D.IDENTITY
	_rail.mesh = track.mesh()
	_pillar.global_transform = Transform3D.IDENTITY
	_foot.global_transform = Transform3D.IDENTITY
	var pl := track.pillars(park, self)
	for k in 2:
		var mm: MultiMesh = [_pillar, _foot][k].multimesh
		mm.instance_count = pl[k].size()
		for i in pl[k].size():
			mm.set_instance_transform(i, pl[k][i])
	fun = track.fun
	if _old and finished_track and track.bad_count == 0:
		_old = false
		price = mini(price, roundi(Guest.fair_price(self)))      # sonst wäre die Bahn plötzlich allen zu teuer
	thrill = clampf(0.35 + track.max_h * 0.03 + track.loops * 0.15 + track.max_v * 0.012, 0.3, 1.0) if style() == "coaster" else clampf(0.2 + track.drops * 0.08 + track.max_h * 0.02, 0.2, 0.6) if style() == "river" else 0.15
	s = fposmod(s, maxf(track.length, 1.0)) if editing and points.size() > 1 else PARK_S
	_place_train()


func valid() -> bool:
	return points.size() >= 3 and track != null and track.bad_count == 0


func is_open() -> bool:
	return finished_track and super()


func _place_train() -> void:
	for i in _train.size():
		_train[i].global_transform = track.at(s - i * gap)


func _start() -> void:
	s = PARK_S
	_falling = false
	Sfx.at("latch", global_position, 0.6)
	Sfx.at("hiss", _train[0].global_position, 0.45)


func _run(dt: float) -> void:
	# das Tempo richtet sich nach der Zugmitte, das wirkt über Kuppen natürlicher
	var v := track.speed_at(s - gap * _train.size() * 0.4) if s > PARK_S + 6.0 else 3.0
	v = minf(v, 1.0 + run_t * 2.5) if s < PARK_S + 5.0 else v
	# ruhiger als die echte Physik
	v = minf(v, 5.0 + (v - 5.0) * 0.55) if v > 5.0 else v
	s += v * dt
	var i := int(fposmod(s, track.length) / track.length * track.pos.size()) % track.pos.size()
	arms_up = style() != "mono" and (track.tan_[i].y < -0.25 or track.in_loop[i] == 1)
	_cheers(i, v * dt)
	if track.tan_[i].y < -0.35 and randf() < dt * 1.4:
		Sfx.at("whoosh", _train[0].global_position, 0.6)
	if track.lift[i] == 1:
		_clack -= dt
		if _clack <= 0.0:
			_clack = 0.16
			Sfx.at("clack", _train[0].global_position, 0.25)
			if randf() < 0.14:
				Sfx.on("lift", _train[0], 0.5)
	elif style() == "coaster":
		Sfx.rumble(_train[0].global_position, v)
		if v > 6.5 and randf() < dt * 0.6:
			Sfx.on("wheels", _train[0], 0.45)
	_place_train()
	if style() == "river":
		_wet(dt)


## Wer mitfährt, jubelt: Bei großen Abfahrten und im Looping kreischt der ganze Zug und saust damit vorbei,
## bei kleinen Hügeln gibt es ein Juhu, und unten wird gelacht. Je mehr mitfahren, desto lauter.
func _cheers(i: int, way: float) -> void:
	var down: float = track.tan_[i].y
	var n := rider_count() + (1 if player_seat >= 0 else 0)
	if n == 0 or style() == "mono":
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
	return maxi(0, int(track.length * float(skin().meter)) - paid)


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
