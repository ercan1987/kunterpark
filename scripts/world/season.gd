class_name Season
extends Node3D
## Jahreszeiten und Feste. Alle vier Parktage wechselt die Jahreszeit, an zwei Tagen davon ist Fest.

signal changed
signal found(n: int, all: int)

const LIST := ["spring", "summer", "autumn", "winter"]
const LEN := 4
## Name, Bild, Festname, Festbild, Suchsachen, Sorten für den Trend, Hut
const T := {
	"spring": ["Frühling", "spring", "Blütenfest", "egg", "bunte Eier", ["fruit", "floss", "balloon", "donut"], 3],
	"summer": ["Sommer", "summer", "Sommerfest", "ball", "Wasserbälle", ["ice", "slush", "drink", "fruit"], 4],
	"autumn": ["Herbst", "autumn", "Kürbisfest", "pumpkin", "Kürbisse", ["pretzel", "popcorn", "cocoa", "paint"], 5],
	"winter": ["Winter", "winter", "Winterzauber", "xmas", "Geschenke", ["cocoa", "donut", "pretzel", "plush"], 6],
}
const HUNT := 8

var park: Park
var start := 0                     ## Jahreszeit an Tag 1
var shift := 0                     ## so viele Tage ist sie dann schon alt
var fix := ""                      ## in den Einstellungen festgehalten
var now := "summer"
var fest := false
var hunt: Array[Node3D] = []
var got := 0
var _deco: Array[Node3D] = []
var _k := Vector3.ZERO             ## Frühling, Herbst, Schnee: weiche Übergänge
var _air: CPUParticles3D
var _shows := 0
var _seen := ""


func _init(p: Park) -> void:
	park = p
	start = real()


## Zu welcher Jahreszeit das Kind gerade spielt.
static func real() -> int:
	var m: int = Time.get_date_dict_from_system().month
	return ((m + 9) % 12) / 3


func _ready() -> void:
	_air = CPUParticles3D.new()
	_air.amount = 130
	_air.lifetime = 7.0
	_air.preprocess = 5.0
	_air.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_air.emission_box_extents = Vector3(24, 1, 24)
	_air.direction = Vector3(0.3, -1, 0.1)
	_air.spread = 18.0
	_air.gravity = Vector3.ZERO
	_air.local_coords = false
	_air.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_air.emitting = false
	add_child(_air)
	park.director.weather_changed.connect(func(k: String) -> void:
		if now == "winter":
			_air.amount = 420 if k == "snow" else 320 if Game.isle == "snow" else 190)
	update(true)


func icon() -> String:
	return T[now][3 if fest else 1]


func title() -> String:
	return T[now][2 if fest else 0]


## Tage bis zum nächsten Fest, 0 heißt: heute.
func days_to_fest() -> int:
	var d := (park.director.day_no - 1 + shift) % LEN
	return 0 if d in [1, 2] else (1 if d == 0 else 2)


func new_day() -> void:
	update()


## Jahreszeit und Fest neu bestimmen.
func update(quick := false) -> void:
	var n := park.director.day_no - 1 + shift if park.director else shift
	var s: String = Isles.now().season if Isles.now().season != "" else fix if fix != "" else LIST[(start + n / LEN) % 4]
	var f := n % LEN in [1, 2]
	var other := s != now or f != fest
	now = s
	fest = f
	if quick:
		_k = _goal()
		_push()
	if other or quick:
		_dress()
		_particles()
	if fest:
		_hide_things()
	else:
		_clear_hunt()
	_shows = 0
	changed.emit()


func choose(s: String) -> void:
	fix = s
	update()


func hat() -> int:
	return T[now][6]


## Tragen die Leute heute einen passenden Hut?
func wears(g: Guest) -> void:
	if g.rare == "" and g.hat < 0 and g.hair_type != 3 and randf() < (0.45 if fest else 0.3 if now == "winter" else 0.0):
		g.hat = hat()


func _goal() -> Vector3:
	return Vector3(float(now == "spring"), float(now == "autumn"), float(now == "winter" and Game.isle != "xmas"))      # im Weihnachtsland liegt schon Zuckerguss auf allem


func _push() -> void:
	RenderingServer.global_shader_parameter_set("spring", _k.x)
	RenderingServer.global_shader_parameter_set("autumn", _k.y)
	RenderingServer.global_shader_parameter_set("snow", _k.z)
	park.world.park_snow = _k.z


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("spring", 0.0)
	RenderingServer.global_shader_parameter_set("autumn", 0.0)
	RenderingServer.global_shader_parameter_set("snow", 0.0)


# --- Schmuck -----------------------------------------------------------------------------------

func _add(mesh_name: String, p: Vector3, yaw: float, s: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Catalog.mesh(mesh_name)
	m.material_override = park.world.toy
	m.position = p
	m.rotation.y = yaw
	m.scale = Vector3.ONE * s
	add_child(m)
	return m


func _dress() -> void:
	for g in park.crowd.list:
		if g.hat >= 3 and g.hat != hat() and not g.is_player and g.rare == "":
			g.hat = -1
	for d in _deco:
		d.queue_free()
	_deco.clear()
	if not fest:
		return
	for s: float in [-1.0, 1.0]:
		_deco.push_back(_add("fest_" + now, Vector3(s * 7.6, 0, 42.6), 0.0 if s < 0.0 else -0.25, 0.92))
	var list := []
	var a := Park.area
	for i in range(1, a.size.x, 3):
		var x := Park.pos_of(a.position + Vector2i(i, 0)).x
		if absf(x) > 11.0:
			list.push_back(Transform3D(Basis(Vector3.UP, i * 0.7), Vector3(x, 0, 41.0)))
	for i in range(1, a.size.y, 4):
		var p := Park.pos_of(a.position + Vector2i(0, i))
		for s: float in [-1.0, 1.0]:
			list.push_back(Transform3D(Basis(Vector3.UP, i * 1.1), Vector3(s * (absf(p.x) + 1.8), 0, p.z)))
	var mm := park.world.multi(Catalog.mesh("find_" + now), list)
	_deco.push_back(mm)
	for g in park.crowd.list:
		if not g.is_player and not g.inspector:
			wears(g)


func _particles() -> void:
	_air.emitting = now != "summer"
	if now == "summer":
		return
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER   # keine Riesenflocke direkt vor der Kamera
	m.distance_fade_min_distance = 5.0
	m.distance_fade_max_distance = 9.0
	var b := BoxMesh.new()
	match now:
		"winter":
			b.size = Vector3(0.09, 0.09, 0.09)
			m.albedo_color = Color.WHITE
			_air.initial_velocity_min = 1.6
			_air.initial_velocity_max = 2.6
		"autumn":
			b.size = Vector3(0.22, 0.02, 0.15)
			m.vertex_color_use_as_albedo = true
			_air.initial_velocity_min = 1.3
			_air.initial_velocity_max = 2.4
		"spring":
			b.size = Vector3(0.12, 0.015, 0.1)
			m.vertex_color_use_as_albedo = true
			_air.initial_velocity_min = 0.9
			_air.initial_velocity_max = 1.8
	_air.mesh = b
	_air.material_override = m
	_air.angle_min = 0.0
	_air.angle_max = 360.0
	_air.particle_flag_rotate_y = now != "winter"
	_air.angular_velocity_min = 0.0 if now == "winter" else -140.0
	_air.angular_velocity_max = 0.0 if now == "winter" else 140.0
	var gr := Gradient.new()
	gr.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	var cols: Array = {"autumn": [Color("ff8a1f"), Color("ffc23d"), Color("e2553a"), Color("c98a3a")], "spring": [Color("ffc2dd"), Color("ffffff"), Color("ff9fcb")], "winter": [Color.WHITE]}[now]
	gr.offsets = PackedFloat32Array(range(cols.size()).map(func(i: int) -> float: return float(i) / cols.size()))
	gr.colors = PackedColorArray(cols)
	_air.color_initial_ramp = gr
	_air.amount = {"winter": 320 if Game.isle == "snow" else 190, "autumn": 60, "spring": 60}[now]


# --- Suchspiel -----------------------------------------------------------------------------------

func _clear_hunt() -> void:
	for h in hunt:
		if is_instance_valid(h):
			h.queue_free()
	hunt.clear()


func _hide_things() -> void:
	_clear_hunt()
	got = 0
	var spots: Array[Vector2i] = []
	for i in Park.N * Park.N:
		if park.path[i] == 0:
			var c := Park.at_ix(i)
			if Park.inside(c) and park.building_at(c) == null and Park.DIRS.any(func(d: Vector2i) -> bool: return park.is_path(c + d)):
				spots.push_back(c)
	spots.shuffle()
	var used: Array[Vector2i] = []
	for c in spots:
		if used.any(func(u: Vector2i) -> bool: return absi(u.x - c.x) + absi(u.y - c.y) < 6):
			continue
		used.push_back(c)
		var p := Park.pos_of(c)
		hunt.push_back(_add("find_" + now, p, randf() * TAU, 1.5))
		if hunt.size() >= HUNT:
			break


## Mit Zahl der versteckten Sachen, z. B. für die Anzeige „3 von 8“.
func total() -> int:
	return hunt.size() + got


func _collect(p: PlayerGuest) -> void:
	for h in hunt:
		if Vector2(h.position.x - p.pos.x, h.position.z - p.pos.z).length() < 1.6:
			hunt.erase(h)
			got += 1
			Fx.burst(park, h.position + Vector3.UP * 0.6, "stars", 0.8)
			Sfx.ui("star")
			h.queue_free()
			p.feel(8.0, "gift")
			found.emit(got, total())
			if hunt.is_empty():
				Game.count_stat("hunts")
			return


func _process(dt: float) -> void:
	var w := _goal()
	if not _k.is_equal_approx(w):
		_k = _k.move_toward(w, dt * 0.35)
		_push()
	var tt := Time.get_ticks_msec() * 0.001
	for i in hunt.size():
		hunt[i].position.y = 0.12 + absf(sin(tt * 1.8 + i)) * 0.22
		hunt[i].rotation.y += dt * 0.9
	var p := park.crowd.player
	if p and fest and not hunt.is_empty():
		_collect(p)
	var cam := get_viewport().get_camera_3d()
	if cam and _air.emitting:
		var f := cam.global_position - cam.global_basis.z * 13.0
		_air.global_position = Vector3(f.x, maxf(11.0, cam.global_position.y + 3.0), f.z)
	# an Festabenden gibt es ein Feuerwerk geschenkt
	if fest and Game.speed > 0.0 and park.director.running and _shows < 2 and Game.day > [0.68, 0.74, 2.0][_shows]:
		_shows += 1
		if Game.day < 0.86:
			Fx.fireworks(park, 7, Park.pos_of(Vector2i(20, 24)))
			park.crowd.cheer_all()


func to_dict() -> Dictionary:
	return {"start": start, "shift": shift, "fix": fix}


func from_dict(d: Dictionary) -> void:
	if d.is_empty():
		# alter Spielstand: heute beginnt die echte Jahreszeit
		start = posmod(real() - (park.director.day_no - 1) / LEN, 4)
	else:
		start = int(d.start) % 4
		shift = int(d.get("shift", 0))
		fix = str(d.get("fix", ""))
		if fix != "" and not fix in LIST:
			fix = ""
	update(true)
