class_name Actor
extends Node3D
## Eine Figur der Geschichte: steht, geht, winkt und spricht. Bommel ist ein eigenes Wesen und hüpft beim Reden.

const SIZE := {"trudel": 1.22, "gerti": 1.26, "uhu": 1.08, "bommel": 0.62, "fennek": 1.0, "pinguin": 0.88, "faultier": 1.08, "schaf": 1.0, "krake": 1.02, "rexi": 0.92, "du": 0.98, "dachs": 0.98, "theo": 1.0, "flora": 1.0, "oskar": 1.0}
## Kleid oder Fell, Haut, Hose
const DRESS := {"trudel": [Color("7fb0a8"), 0.1, 0.8], "gerti": [Color("d86f9c"), 0.02, 0.8], "uhu": [Color("a5764e"), 0.0, 0.3], "fennek": [Color("eeb877"), 0.0, 0.3],
	"pinguin": [Color("46557c"), 0.0, 0.3], "faultier": [Color("b39878"), 0.0, 0.3], "schaf": [Color("f3e6dc"), 0.0, 0.3], "krake": [Color("a98be0"), 0.0, 0.3], "rexi": [Color("8cc05e"), 0.0, 0.3], "du": [Color.WHITE, 0.3, 0.3], "dachs": [Color("8f8a99"), 0.6, 0.62],
	"theo": [Color("e8823a"), 0.0, 0.3], "flora": [Color("ff8ea6"), 0.0, 0.3], "oskar": [Color("dfa040"), 0.0, 0.3],
	"kid_trudel": [Color("7fb0a8"), 0.1, 0.8], "kid_gerti": [Color("e58fb4"), 0.02, 0.8]}

var who := ""
var dress := []                    ## beliebiger Gast: [Pulli, Haut, Hose, Haarfarbe, Frisur, Größe, Hut oder -1]
var pace := 1.9
var hairdo := -1                   ## Frisur zum Anprobieren, nur bei „du“
var only := 1                      ## Sichtbarkeitsebene, 2 sieht nur die Fotokamera
var mood := 1
var pose := 0                      ## feste Haltung, 0 heißt: stehen oder reden
var talking := false
var goal := Vector3.INF            ## dorthin gehen
var face := 0.0                    ## Blickrichtung, wenn sie steht
var gone := false                  ## nach dem Gehen verschwinden
var _mm: Array[MultiMesh] = []
var _tint: Array[Color] = []
var _bommel: MeshInstance3D
var _phase := 0.5
var _t := randf() * 5.0
var _icon: Sprite3D


func _init(w: String) -> void:
	who = w


func _ready() -> void:
	scale = Vector3.ONE * (float(dress[5]) if not dress.is_empty() else float(SIZE.get(who, 0.98)))
	if who == "bommel":
		_bommel = MeshInstance3D.new()
		_bommel.mesh = Catalog.mesh("bommel")
		_bommel.material_override = Game.park.world.toy
		add_child(_bommel)
		return
	var d: Array = (dress if not dress.is_empty() else DRESS[who]).duplicate()
	var hair := Color.TRANSPARENT
	var style := 0
	if not dress.is_empty():
		hair = dress[3]
		style = dress[4]
	match who:
		"du":
			d = [Guest.SHIRTS[int(Game.look.shirt) % Guest.SHIRTS.size()], Guest.SKINS[int(Game.look.skin) % 5], int(Game.look.pants) % 6 / 6.0]
			hair = Guest.HAIRS[int(Game.look.hair) % Guest.HAIRS.size()]
			style = int(Game.look.style) % 6 if hairdo < 0 else hairdo
		"kid_trudel":
			hair = Color("8a5a3a")
			style = 2
		"kid_gerti":
			hair = Color("f0a58c")
			style = 1
	# eine Phase suchen, bei der der Stoff ohne Muster bleibt
	for i in 97:
		_phase = (i + 0.5) / 97.0
		var x := sin((i + floorf(float(d[2]) * 13.0) * 1.7) * 91.7) * 4375.85
		if x - floorf(x) > 0.7:
			break
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/crowd.gdshader")
	if hair.a > 0.0:
		_part("guest_body", m, d[0])
	else:                              # Farbe nur auf Kleid und Fell, sonst färbt sie Schürze und Mütze mit
		m.set_shader_parameter("shirt", d[0])
		_part("rascal" if who == "dachs" else "tale_" + who, m, Color.WHITE)
	if hair.a > 0.0:
		_part("guest_hair%d" % (ModelsFolk.UNDER[style] if not dress.is_empty() and int(dress[6]) >= 0 else style), m, hair)
	if not dress.is_empty() and int(dress[6]) >= 0:
		_part("hat%d" % int(dress[6]), m, Color.WHITE)
	set_meta("skin", d[1])
	set_meta("pants", float(d[2]) + (Guest.cut_of(Game.look) if who == "du" else 0.0))


func _part(mesh: String, m: Material, c: Color) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = Catalog.mesh(mesh)
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D.IDENTITY)
	mm.set_instance_color(0, c)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.custom_aabb = AABB(Vector3(-1, -0.2, -1), Vector3(2, 2.4, 2))
	mi.layers = only
	add_child(mi)
	_mm.push_back(mm)


## Zeichen über dem Kopf, "" nimmt es weg.
func sign_(icon: String) -> void:
	if icon == "":
		if _icon:
			_icon.visible = false
		return
	if _icon == null:
		_icon = Sprite3D.new()
		_icon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_icon.pixel_size = 0.0092
		_icon.modulate = Color("ff9cc8")
		add_child(_icon)
	_icon.texture = Catalog.icon(icon)
	_icon.visible = true


## Irgendein Kind oder Erwachsener.
static func somebody() -> Actor:
	var a := Actor.new("gast")
	a.dress = [Guest.SHIRTS.pick_random(), [0.0, 0.2, 0.45, 0.7, 1.0].pick_random(), randf(), Guest.HAIRS.pick_random(), [0, 1, 2, 4].pick_random(), randf_range(0.82, 0.92) if randf() < 0.6 else randf_range(1.04, 1.14), -1 if randf() < 0.7 else randi() % 5]
	return a


func look_to(p: Vector3) -> void:
	face = atan2(p.x - position.x, p.z - position.z)


func walk(to: Vector3, then_gone := false) -> void:
	goal = to
	gone = then_gone


func height() -> float:
	return {"bommel": 1.0, "gerti": 1.75, "uhu": 1.25, "fennek": 1.3, "trudel": 1.45}.get(who, 1.15)


func _process(dt: float) -> void:
	_t += dt
	var moving := goal != Vector3.INF
	if moving:
		var d := goal - position
		d.y = 0.0
		if d.length() < 0.05:
			goal = Vector3.INF
			moving = false
			if gone:
				queue_free()
		else:
			position += d.normalized() * minf(d.length(), dt * pace)
			rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), minf(1.0, dt * 9.0))
	if not moving:
		rotation.y = lerp_angle(rotation.y, face, minf(1.0, dt * 5.0))
	if _icon and _icon.visible:
		var cam := get_viewport().get_camera_3d()      # aus der Nähe klein, von oben groß genug
		_icon.pixel_size = clampf((cam.global_position.distance_to(global_position) if cam else 20.0) * 0.00036, 0.0026, 0.0125)
		_icon.position.y = (height() + 0.45) / scale.y + absf(sin(_t * 2.6)) * 0.14
	if _bommel:
		var hop := absf(sin(_t * (8.0 if moving else 6.5 if pose in [3, 4, 8] else 5.0)))
		var up := 0.3 if pose in [3, 4, 8] else 0.16 if moving else 0.1 if talking else 0.02
		_bommel.position.y = hop * up if mood > 0 or moving else 0.0
		_bommel.scale = Vector3(1.0 + (0.5 - hop) * up * 0.35, 1.0 - (0.5 - hop) * up * 0.5, 1.0 + (0.5 - hop) * up * 0.35)
		_bommel.rotation.z = sin(_t * 1.7) * 0.05 + (sin(_t * 5.0) * 0.14 if pose == 8 else 0.0)
		_bommel.rotation.x = 0.16 if mood == 0 else 0.0
		var mesh := Catalog.mesh("tale_bommel0" if mood == 0 else "bommel")
		if _bommel.mesh != mesh:
			_bommel.mesh = mesh
		return
	var st := 1 if moving else pose if pose > 0 else 25 if talking else 24
	for mm in _mm:
		mm.set_instance_custom_data(0, Color(_phase + mood, st, float(get_meta("skin")), float(get_meta("pants"))))
