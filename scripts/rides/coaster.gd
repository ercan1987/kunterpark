class_name Coaster
extends Ride
## Rasende Raupe: Station plus frei gebaute Strecke.

const PARK_S := 8.8
const GAP := 1.6
const CARS := 5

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
var _v := 0.0


func _build() -> void:
	cam_off = Vector3(0.25, 1.62, -0.1)
	part("coaster_station")
	_rail = MeshInstance3D.new()
	_rail.top_level = true
	_rail.material_override = mat
	add_child(_rail)
	_pillar = _multi("coaster_pillar")
	_foot = _multi("coaster_foot")
	for i in CARS + 1:
		var c := Node3D.new()
		c.top_level = true
		add_child(c)
		part("coaster_head" if i == 0 else "coaster_car%d" % (i % 2), c)
		_train.push_back(c)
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
	track = CoasterTrack.new().build(global_transform, points)
	track.check(park, self)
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
	thrill = clampf(0.35 + track.max_h * 0.03 + track.loops * 0.15 + track.max_v * 0.012, 0.3, 1.0)
	s = PARK_S
	_place_train()


func valid() -> bool:
	return points.size() >= 3 and track != null and track.bad_count == 0


func is_open() -> bool:
	return finished_track and super()


func _place_train() -> void:
	for i in _train.size():
		_train[i].global_transform = track.at(s - i * GAP)


func _start() -> void:
	s = PARK_S
	Sfx.at("whee", global_position, 0.5)


func _run(dt: float) -> void:
	# das Tempo richtet sich nach der Zugmitte, das wirkt über Kuppen natürlicher
	var lap := track.length * (_by(1.0, 1.0, 2.0) - 1.0)
	var v := track.speed_at(s - GAP * 2.0) if s > PARK_S + 6.0 and not (level == 3 and absf(s - PARK_S - lap) < 12.0) else (3.0 if s < PARK_S + 6.0 else 9.0)
	v = minf(v, 1.0 + run_t * 2.5) if s < PARK_S + 5.0 else v
	# Super: ein Viertel schneller. Mega: Raketenzug, zwei Runden
	v *= _by(1.0, 1.25, 1.55)
	if level == 3:
		_v = lerpf(_v, v, 1.0 - exp(-dt * 5.0))
		v = _v
	s += v * dt
	var i := int(fposmod(s, track.length) / track.length * track.pos.size()) % track.pos.size()
	arms_up = track.tan_[i].y < -0.25 or track.in_loop[i] == 1
	if arms_up and randf() < dt * 0.9:
		Sfx.at("whee", _train[0].global_position, 0.9)
	if track.lift[i] == 1:
		_clack -= dt
		if _clack <= 0.0:
			_clack = 0.16
			Sfx.at("clack", _train[0].global_position, 0.35)
	else:
		Sfx.rumble(_train[0].global_position, v)
	_place_train()


func _finished() -> bool:
	if s >= track.length * _by(1.0, 1.0, 2.0) + PARK_S:
		s = PARK_S
		_place_train()
		return true
	return false


func evacuate() -> void:
	super()
	state = LOAD
	s = PARK_S
	if track:
		_place_train()


func to_dict() -> Dictionary:
	var d := super()
	d["pts"] = points.map(func(q: Dictionary) -> Array: return [q.p.x, q.p.y, q.p.z, q.loop])
	d["done"] = finished_track
	d["paid"] = paid
	return d


func from_dict(d: Dictionary) -> void:
	super(d)
	points = []
	for q: Array in d.get("pts", []):
		points.push_back({"p": Vector3(q[0], q[1], q[2]), "loop": bool(q[3])})
	paid = int(d.get("paid", 0))
	finished_track = bool(d.get("done", false))
