class_name Crowd
extends Node3D
## Verwaltet alle Besucher und zeichnet sie mit wenigen MultiMeshes.

const MAX := 220
const ICONS := ["heart", "burger", "drink", "toilet", "sad", "smile", "money", "sick", "ticket", "trash", "clock", "sleepy", "hand", "question", "star", "party"]

var park: Park
var list: Array[Guest] = []
var wishes := {}
var _pending := 0
var _pend_t := 0.0
var _body: MultiMesh
var _shadow: MultiMesh
var _hair: Array[MultiMesh] = []
var _balloon: MultiMesh
var _bubble: MultiMesh
var _stat_t := 0.0
var _hint_t := 25.0


func _ready() -> void:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/crowd.gdshader")
	_body = _mm("guest_body", m, false)
	_shadow = _mm("guest_shadow", m, true)
	(get_child(-1) as MultiMeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	for h in 4:
		_hair.push_back(_mm("guest_hair%d" % h, m, false))
	_balloon = _mm("guest_balloon", m, true)
	# Gedankenblasen
	var img := Image.create(128 * 8, 128 * 2, true, Image.FORMAT_RGBA8)
	for i in ICONS.size():
		var s := Catalog.icon(ICONS[i]).get_image()
		if s.is_compressed():
			s.decompress()
		s.convert(Image.FORMAT_RGBA8)
		s.clear_mipmaps()
		img.blit_rect(s, Rect2i(0, 0, 128, 128), Vector2i(i % 8 * 128, i / 8 * 128))
	img.generate_mipmaps()
	var bm := ShaderMaterial.new()
	bm.shader = preload("res://shaders/bubble.gdshader")
	bm.set_shader_parameter("atlas", ImageTexture.create_from_image(img))
	_bubble = MultiMesh.new()
	_bubble.transform_format = MultiMesh.TRANSFORM_3D
	_bubble.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2(0.95, 0.95)
	_bubble.mesh = q
	_bubble.instance_count = MAX
	_bubble.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _bubble
	mi.material_override = bm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-120, -10, -120), Vector3(240, 60, 240))
	add_child(mi)


func _mm(mesh_name: String, m: Material, shadow: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = Catalog.mesh(mesh_name)
	mm.instance_count = MAX
	mm.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.custom_aabb = AABB(Vector3(-120, -10, -120), Vector3(240, 60, 240))
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mm


## So viele Besucher möchte der Park gerade anlocken.
func wanted() -> int:
	var w := 6.0
	var kinds := {}
	for b in park.buildings:
		if b is Ride and b.is_open() and park.connected(b):
			var d: float = b.def.draw
			if b is Coaster:
				d = 12.0 + b.fun * 0.24
			w += d * (0.45 if kinds.has(b.id) else 1.0)
			kinds[b.id] = true
		elif b is Shop:
			w += b.def.draw
		elif b.def.cat == "deco":
			w += 0.22
	if kinds.is_empty():
		return 5
	return mini(MAX - 10, int(w * clampf(Game.happiness / 62.0, 0.45, 1.3)))


func ferry_arrived() -> void:
	var missing := wanted() - list.size()
	if missing > 0:
		_pending = clampi(int(ceil(missing * 0.45)), 2, 26)
		Sfx.at("horn", Vector3(0, 2, 74), 0.7)


func spawn() -> Guest:
	var g := Guest.new()
	g.setup(park, self)
	list.push_back(g)
	return g


## Nach dem Laden ist der Park gleich wieder belebt.
func prefill(n: int) -> void:
	var spots: Array[Vector2i] = []
	for y in Park.N:
		for x in Park.N:
			if park.is_path(Vector2i(x, y)):
				spots.push_back(Vector2i(x, y))
	for i in mini(n, MAX - 20):
		var g := spawn()
		g.state = Guest.WALK
		g.cell = spots.pick_random()
		g.prev = g.cell
		g.pos = Park.pos_of(g.cell)
		g.target = g.pos
		g.age = randf_range(0, 120)


func forget(b: Building) -> void:
	for g in list:
		if g.goal == b:
			g.goal = null
			if g.state == Guest.SHOP:
				g.state = Guest.WALK
				g.target = g.pos


func wish(what: String) -> void:
	wishes[what] = int(wishes.get(what, 0)) + 1


func cheer_all() -> void:
	for g in list:
		if g.state == Guest.WALK:
			g.state = Guest.CHEER
			g.t = randf_range(2, 5)
			g.feel(4.0, ["party", "star", "heart"].pick_random())


func tick(dt: float) -> void:
	if _pending > 0 and park.world.docked():
		_pend_t -= dt
		if _pend_t <= 0.0 and list.size() < MAX:
			_pend_t = 0.22
			_pending -= 1
			var g := spawn()
			g.pos = Vector3(randf_range(-1.4, 1.4), 0.29, 72.0)
			var gx := signf(g.off.x) + g.off.x
			g.way = [Vector3(g.pos.x, 0.29, 58.0), Vector3(g.pos.x, 0.0, 56.0), Vector3(gx, 0, 43.0), Vector3(gx, 0, 39.0)]
	elif _pending > 0 and park.world.ferry_t > 14.0:
		_pending = 0
	var i := list.size() - 1
	while i >= 0:
		var g := list[i]
		g.tick(dt)
		if g.state == Guest.GONE:
			list.remove_at(i)
		i -= 1
	_stat_t -= dt
	if _stat_t <= 0.0:
		_stat_t = 0.5
		var s := 0.0
		var n := 0
		for g in list:
			if g.state != Guest.ARRIVE:
				s += g.happy
				n += 1
		Game.guests = n
		Game.happiness = lerpf(Game.happiness, s / n, 0.25) if n > 0 else 75.0
		Game.stats_changed.emit()
	_hint_t -= dt
	if _hint_t <= 0.0:
		_hint_t = 32.0
		_hints()


func _hints() -> void:
	var best := ""
	var bn := 2
	for k: String in wishes:
		if wishes[k] > bn:
			bn = wishes[k]
			best = k
	wishes.clear()
	if park.litter_count() > 12 and park.staff.count("cleaner") < 1 + list.size() / 50:
		Game.say.emit("Iih, hier liegt viel Müll! Stell einen Putzi ein oder bau Müllmonster auf.")
		return
	match best:
		"toilet": Game.say.emit("Oje, die Besucher zappeln schon! Es fehlt ein Klohäuschen in der Nähe.")
		"thirst": Game.say.emit("Viele Besucher haben Durst. Bau %s Limobude!" % ("noch eine" if park.count("drink") else "doch eine"))
		"hunger": Game.say.emit("Die Bäuche knurren! Eine Eis- oder Pommesbude hilft.")
		"price": Game.say.emit("Manche Fahrten sind den Besuchern zu teuer. Tippe die Bahn an und mach sie billiger.")


func pick(cam: Camera3D, screen: Vector2) -> Guest:
	var best: Guest = null
	var bd := 26.0
	for g in list:
		var p := g.pos + Vector3.UP * 0.5
		if cam.is_position_behind(p):
			continue
		var d := cam.unproject_position(p).distance_to(screen)
		if d < bd:
			bd = d
			best = g
	return best


func draw() -> void:
	var n := list.size()
	var buf := PackedFloat32Array()
	buf.resize(MAX * 20)
	var hb: Array[PackedFloat32Array] = []
	var hn := [0, 0, 0, 0]
	for h in 4:
		var b := PackedFloat32Array()
		b.resize(MAX * 20)
		hb.push_back(b)
	var bb := PackedFloat32Array()
	bb.resize(MAX * 20)
	var bn := 0
	var un := 0
	for i in n:
		var g := list[i]
		var b: Basis
		if g.state == Guest.RIDE and g.ride:
			var x := g.ride.seat_transform(g.seat)
			g.pos = x.origin
			g.pose = 3 if g.ride.arms_up else 2
			g.yaw = atan2(x.basis.z.x, x.basis.z.z)
			b = x.basis.orthonormalized() * (0.001 if g.ride.player_seat == g.seat else g.scale * 0.92)
		else:
			var c := cos(g.yaw) * g.scale
			var s := sin(g.yaw) * g.scale
			b = Basis(Vector3(c, 0, -s), Vector3(0, g.scale, 0), Vector3(s, 0, c))
		var o := i * 20
		_put(buf, o, b, g.pos, g.shirt, g)
		var ho: int = hn[g.hair_type] * 20
		hn[g.hair_type] += 1
		_put(hb[g.hair_type], ho, b, g.pos, g.hair, g)
		if g.balloon:
			_put(bb, bn * 20, b, g.pos, g.balloon_col, g)
			bn += 1
		if g.icon_t > 0.0:
			var a := minf(1.0, g.icon_t * 4.0)
			_bubble.set_instance_transform(un, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * a), g.pos + Vector3.UP * (1.25 * g.scale + 0.55)))
			_bubble.set_instance_custom_data(un, Color(ICONS.find(g.icon), a, 0, 0))
			un += 1
	_body.buffer = buf
	_body.visible_instance_count = n
	_shadow.buffer = buf
	_shadow.visible_instance_count = n
	for h in 4:
		_hair[h].buffer = hb[h]
		_hair[h].visible_instance_count = hn[h]
	_balloon.buffer = bb
	_balloon.visible_instance_count = bn
	_bubble.visible_instance_count = un


static func _put(buf: PackedFloat32Array, o: int, b: Basis, p: Vector3, col: Color, g: Guest) -> void:
	buf[o] = b.x.x
	buf[o + 1] = b.y.x
	buf[o + 2] = b.z.x
	buf[o + 3] = p.x
	buf[o + 4] = b.x.y
	buf[o + 5] = b.y.y
	buf[o + 6] = b.z.y
	buf[o + 7] = p.y
	buf[o + 8] = b.x.z
	buf[o + 9] = b.y.z
	buf[o + 10] = b.z.z
	buf[o + 11] = p.z
	buf[o + 12] = col.r
	buf[o + 13] = col.g
	buf[o + 14] = col.b
	buf[o + 15] = 1.0
	buf[o + 16] = g.phase
	buf[o + 17] = g.pose
	buf[o + 18] = g.skin
	buf[o + 19] = g.pants
