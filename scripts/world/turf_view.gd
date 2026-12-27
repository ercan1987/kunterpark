class_name TurfView
extends Node3D
## Zeigt Arbeitsbereiche: bunte Kacheln auf den Wegen, ein Rahmen ums Feld und nummerierte Fähnchen auf der Route.

var park: Park
var who: Staff.Helper              ## diesen Helfer hell zeigen
var others := false                ## alle mit demselben Beruf blass dazu
var draft := Rect2i()              ## Feld, das gerade aufgezogen wird
var _mm: MultiMesh
var _frame: MeshInstance3D
var _flags: Array[Node3D] = []
var _names: Array[Label3D] = []
var _key := ""


func _init(p: Park) -> void:
	park = p


func _ready() -> void:
	var bm := BoxMesh.new()
	bm.size = Vector3(1.8, 0.05, 1.8)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = bm
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _mm
	mi.material_override = _mat()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-200, -10, -220), Vector3(400, 80, 400))
	add_child(mi)
	_frame = MeshInstance3D.new()
	_frame.mesh = ImmediateMesh.new()
	_frame.material_override = _mat()
	_frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_frame)
	visible = false


static func _mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func show_for(h: Staff.Helper, all := false) -> void:
	who = h
	others = all
	draft = Rect2i()
	visible = h != null
	_key = ""


func _process(_dt: float) -> void:
	if not visible:
		return
	if who == null or not who in park.staff.list:
		visible = false
		return
	var crew := park.staff.list.filter(func(h: Staff.Helper) -> bool: return h.type == who.type and h != who) if others else []
	var key := str([who.id, who.zone, who.route, draft, who.turf.size(), others, crew.map(func(h: Staff.Helper) -> Array: return [h.id, h.zone, h.route, h.turf.size()])])
	if key != _key:
		_key = key
		_draw(crew)
	var cam := get_viewport().get_camera_3d()
	var big := clampf(cam.global_position.y / 24.0, 1.0, 3.2) if cam else 1.0
	for i in _flags.size():
		_flags[i].scale = Vector3.ONE * big
		_flags[i].position.y = 0.06 + absf(sin(Time.get_ticks_msec() * 0.003 - i * 0.7)) * 0.16


func _draw(crew: Array) -> void:
	var cells := {}
	for h: Staff.Helper in crew:
		for c: Vector2i in h.turf:
			cells[c] = Color(Staff.tint(h), 0.34)
	if draft.has_area():
		for y in range(draft.position.y, draft.end.y):
			for x in range(draft.position.x, draft.end.x):
				if park.is_path(Vector2i(x, y)):
					cells[Vector2i(x, y)] = Color(Staff.tint(who), 0.8)
	else:
		for c: Vector2i in who.turf:
			cells[c] = Color(Staff.tint(who), 0.72)
	_mm.instance_count = cells.size()
	var i := 0
	for c: Vector2i in cells:
		_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Park.pos_of(c) + Vector3.UP * 0.05))
		_mm.set_instance_color(i, cells[c])
		i += 1
	var im := _frame.mesh as ImmediateMesh
	im.clear_surfaces()
	var list := []
	for h: Staff.Helper in crew:
		if h.zone.has_area():
			list.push_back([h.zone, Color(Staff.tint(h), 0.5)])
	var mine := draft if draft.has_area() else who.zone
	if mine.has_area():
		list.push_back([mine, Color(Staff.tint(who), 0.95)])
	if not list.is_empty():
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for e: Array in list:
			_rim(im, e[0], e[1])
		im.surface_end()
	for f in _flags:
		f.queue_free()
	_flags.clear()
	for k in who.route.size():
		_flag(k, who.route[k])
	for n in _names:
		n.queue_free()
	_names.clear()
	if others:
		for h: Staff.Helper in crew + [who]:
			if h.turf.is_empty():
				continue
			var m := Vector3.ZERO
			for c: Vector2i in h.turf:
				m += Park.pos_of(c) / h.turf.size()
			_names.push_back(_text(h.name, 0.021, m + Vector3.UP * 3.0, Staff.tint(h).darkened(0.35)))


## Breiter Rahmen, der auch auf der Wiese gut zu sehen ist.
func _rim(im: ImmediateMesh, r: Rect2i, col: Color) -> void:
	var a := Park.pos_of(r.position) - Vector3(1, 0, 1)
	var b := Park.pos_of(r.end - Vector2i.ONE) + Vector3(1, 0, 1)
	var w := 0.7
	var y := 0.16
	for v: Vector3 in [a, Vector3(b.x, 0, a.z), b, a, b, Vector3(a.x, 0, b.z)]:      # zarte Füllung
		im.surface_set_color(Color(col, col.a * 0.32))
		im.surface_add_vertex(v + Vector3.UP * 0.12)
	for q: Array in [[Vector2(a.x - w, a.z - w), Vector2(b.x + w, a.z)], [Vector2(a.x - w, b.z), Vector2(b.x + w, b.z + w)], [Vector2(a.x - w, a.z), Vector2(a.x, b.z)], [Vector2(b.x, a.z), Vector2(b.x + w, b.z)]]:
		var p: Vector2 = q[0]
		var s: Vector2 = q[1]
		for v: Vector3 in [Vector3(p.x, y, p.y), Vector3(s.x, y, p.y), Vector3(s.x, y, s.y), Vector3(p.x, y, p.y), Vector3(s.x, y, s.y), Vector3(p.x, y, s.y)]:
			im.surface_set_color(col)
			im.surface_add_vertex(v)


func _flag(i: int, c: Vector2i) -> void:
	var n := Node3D.new()
	n.position = Park.pos_of(c)
	add_child(n)
	_flags.push_back(n)
	var col := Staff.tint(who)
	var k := MeshKit.new()
	k.paint(Color("fffaf0"), 0.4).push(Vector3.ZERO).cyl(0.07, 2.0, 0.02, 8).pop()
	k.paint(col, 0.4, 0.3).push(Vector3(0, 2.3, 0)).ball(0.52, 16).pop()
	var m := MeshInstance3D.new()
	m.mesh = k.commit()
	m.material_override = park.world.toy
	n.add_child(m)
	var l := _text(str(i + 1), 0.013, Vector3(0, 2.32, 0), Color.WHITE, n)
	l.outline_modulate = col.darkened(0.45)


func _text(t: String, px: float, p: Vector3, col: Color, to: Node3D = null) -> Label3D:
	var l := Label3D.new()
	l.text = t
	l.font = UiKit.bold
	l.font_size = 64
	l.pixel_size = px
	l.outline_size = 20
	l.modulate = col
	l.outline_modulate = Color("fffaf0")
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 6
	l.outline_render_priority = 5
	l.position = p
	(to if to else self).add_child(l)
	return l
