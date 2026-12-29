class_name LookPage
extends BoxContainer
## Anprobe: links steht die eigene Figur groß im Spiegel, rechts tippt man direkt an, was sie tragen soll.

signal changed

const EYES := [Color(0.42, 0.25, 0.16), Color(0.27, 0.47, 0.62), Color(0.36, 0.50, 0.30)]
const SHOES := [Color(0.86, 0.42, 0.38), Color(0.36, 0.50, 0.66), Color(0.93, 0.78, 0.46)]
const TROUSERS := [[0, Color(0.38, 0.48, 0.66)], [2, Color(0.76, 0.63, 0.46)], [3, Color(0.44, 0.56, 0.50)], [5, Color(0.60, 0.44, 0.52)]]

var _doll: Doll
var _heads: Array[Doll] = []
var _chips: Array[Chip] = []
var _s := 48.0                     ## Größe eines Farbknopfs
var _narrow := false


func _init(room: Vector2) -> void:
	_narrow = room.x < 900.0
	vertical = _narrow
	add_theme_constant_override("separation", 12 if _narrow else 22)
	alignment = BoxContainer.ALIGNMENT_CENTER
	# auf flachen Bildschirmen etwas kleiner, damit alles ohne Scrollen passt
	_s = 52.0 if _narrow else clampf((room.y - 250.0) / 7.6, 42.0, 56.0)


func _ready() -> void:
	var left := UiKit.col(8)
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(left)
	var frame := UiKit.panel(Color("f6e8cb"), 28, 0)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	left.add_child(frame)
	_doll = Doll.new(Vector2i(400, 340) if _narrow else Vector2i(300, int(_s * 7.6) - 20), false)
	frame.add_child(_doll)
	var turn := UiKit.row(10)
	turn.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_child(turn)
	turn.add_child(UiKit.button("Drehen", "rotate", UiKit.BLUE, func() -> void: _doll.turn += PI * 0.5, Vector2(138, 54), 20))
	turn.add_child(UiKit.button("Zufall", "dice", UiKit.YELLOW, _roll, Vector2(138, 54), 20))

	var v := UiKit.col(8 if _s > 46.0 else 5)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(v)
	_line(v, [["Haut", "skin", range(5).map(func(i: int) -> Array: return [i, Color(0.98, 0.80, 0.67).lerp(Color(0.60, 0.41, 0.31), Guest.SKINS[i])]), "dot"],
		["Augen", "eyes", range(3).map(func(i: int) -> Array: return [i, EYES[i]]), "eye"]])
	_line(v, [["Frisur", "style", range(6).map(func(i: int) -> Array: return [i, Color("fdf3da")]), "head"]])
	_line(v, [["Haare", "hair", range(Guest.HAIRS.size()).map(func(i: int) -> Array: return [i, Guest.HAIRS[i]]), "dot"]])
	_line(v, [["Pulli", "shirt", range(Guest.SHIRTS.size()).map(func(i: int) -> Array: return [i, Guest.SHIRTS[i]]), "dot"]])
	_line(v, [["Muster", "pattern", range(4).map(func(i: int) -> Array: return [i, Color("fdeecb")]), "pattern"]])
	_line(v, [["Hose", "pants", TROUSERS, "dot"], ["", "short", [[0, Color("fdeecb")], [1, Color("fdeecb")]], "legs"]])
	_line(v, [["Schuhe", "shoes", range(3).map(func(i: int) -> Array: return [i, SHOES[i]]), "dot"]])
	_show()


func _line(v: VBoxContainer, groups: Array) -> void:
	var r := UiKit.row(6)
	v.add_child(r)
	for g: Array in groups:
		if g != groups[0]:
			var gap := Control.new()
			gap.custom_minimum_size.x = 10
			r.add_child(gap)
		if g[0] != "":
			var l := UiKit.label(g[0], 20, UiKit.INK, UiKit.bold)
			l.custom_minimum_size.x = 76
			l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			r.add_child(l)
		for e: Array in g[2]:
			var c := Chip.new(g[1], e[0], e[1], g[3], _s * (1.5 if g[3] == "head" else 1.0))
			if g[3] == "head":
				var d := Doll.new(Vector2i.ONE * int(_s * 1.5 - 8.0), true, e[0])
				d.position = Vector2(4, 4)
				c.add_child(d)
				_heads.push_back(d)
			c.pressed.connect(_pick.bind(c))
			r.add_child(c)
			_chips.push_back(c)


func _pick(c: Chip) -> void:
	Sfx.ui("click")
	Game.look[c.key] = c.val
	UiKit.bounce(c)
	_new(c.key in ["skin", "hair", "eyes"])


func _roll() -> void:
	for c in _chips:                   # aus jeder Reihe irgendeinen Knopf
		Game.look[c.key] = (_chips.filter(func(o: Chip) -> bool: return o.key == c.key).pick_random() as Chip).val
	_new(true)


func _new(heads: bool) -> void:
	_doll.dress(true)
	if heads:
		for h in _heads:
			h.dress(false)
	_show()
	changed.emit()


func _show() -> void:
	for c in _chips:
		var now := int(Game.look[c.key])
		c.on = [0, 0, 2, 3, 3, 5][posmod(now, 6)] == c.val if c.key == "pants" else now == c.val
		c.queue_redraw()


## Ein Knopf mit Farbe, Muster oder Kopf. Der gewählte hat einen dicken Rand und einen Haken.
class Chip extends Button:
	var key: String
	var val: int
	var col: Color
	var kind: String
	var on := false

	func _init(k: String, v: int, c: Color, what: String, s: float) -> void:
		key = k
		val = v
		col = c
		kind = what
		custom_minimum_size = Vector2(s, s)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		focus_mode = Control.FOCUS_NONE
		for st: String in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(st, StyleBoxEmpty.new())
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)

	func _draw() -> void:
		var m := size * 0.5
		var r := size.x * 0.5 - 3.0
		var round_ := 16 if kind in ["head", "pattern", "legs"] else 99
		var b := UiKit.box(col, round_, 0, true)
		b.shadow_size = 4
		b.set_border_width_all(5 if on else 2)
		b.border_color = UiKit.INK if on else Color("41305e", 0.18) if not is_hovered() else UiKit.BLUE
		draw_style_box(b, Rect2(Vector2(3, 3), size - Vector2(6, 6)))
		match kind:
			"eye":
				draw_circle(m, r * 0.42, Color("1f1a26"), true, -1.0, true)
				draw_circle(m + Vector2(r, -r) * 0.2, r * 0.16, Color.WHITE, true, -1.0, true)
			"pattern":
				var s: Color = Guest.SHIRTS[int(Game.look.shirt) % Guest.SHIRTS.size()]
				var w := Color("73a0cc") if s == Color.WHITE else s.lerp(Color(0.99, 0.95, 0.88), 0.8)
				var q := Rect2(m - Vector2.ONE * r * 0.68, Vector2.ONE * r * 1.36)
				draw_rect(q, s)
				if val == 1:
					for i in 3:
						draw_rect(Rect2(q.position + Vector2(0, q.size.y * (i * 2 + 1) / 7.0), Vector2(q.size.x, q.size.y / 7.0)), w)
				elif val == 2:
					draw_rect(Rect2(q.position, q.size * Vector2(1, 0.45)), w)
				elif val == 3:
					for i in 9:
						draw_circle(q.position + q.size * Vector2(i % 3 + 0.5, i / 3 + 0.5) / 3.0, q.size.x * 0.09, w, true, -1.0, true)
				draw_rect(q, Color("41305e", 0.35), false, 1.5, true)
			"legs":
				var t := Color("6a7ba8")
				for e in TROUSERS:
					if e[0] == [0, 0, 2, 3, 3, 5][posmod(int(Game.look.pants), 6)]:
						t = e[1]
				var h := r * (0.62 if val == 1 else 1.35)
				var o := m + Vector2(-r * 0.5, -r * 0.68)
				draw_rect(Rect2(o, Vector2(r, r * 0.42)), t)
				draw_rect(Rect2(o, Vector2(r * 0.43, h)), t)
				draw_rect(Rect2(o + Vector2(r * 0.57, 0), Vector2(r * 0.43, h)), t)
		if on and kind != "head":
			var k := Vector2(size.x - 9.0, 9.0)
			draw_circle(k, 9.0, UiKit.GREEN, true, -1.0, true)
			draw_polyline([k + Vector2(-4, 0), k + Vector2(-1, 3.5), k + Vector2(4.5, -3.5)], Color.WHITE, 2.5, true)


## Die eigene Figur in einem kleinen Bild mit eigenem Licht: ganz und lebendig, oder nur der Kopf als Standbild.
class Doll extends SubViewportContainer:
	var turn := 0.0                    ## dorthin dreht sie sich
	var _vp := SubViewport.new()
	var _head: bool
	var _style: int
	var _a: Actor
	var _joy := 0.0

	func _init(s: Vector2i, head: bool, style := -1) -> void:
		_head = head
		_style = style
		custom_minimum_size = s
		size = s
		mouse_filter = Control.MOUSE_FILTER_IGNORE if head else Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_ARROW if head else Control.CURSOR_DRAG
		_vp.size = s
		_vp.own_world_3d = true
		_vp.transparent_bg = true
		_vp.msaa_3d = Viewport.MSAA_4X
		_vp.gui_disable_input = true
		stretch = true
		add_child(_vp)
		var cam := Camera3D.new()
		cam.fov = 26.0
		_vp.add_child(cam)
		if head:
			cam.transform = Transform3D(Basis.IDENTITY, Vector3(0.75, 1.02, 1.9)).looking_at(Vector3(0, 0.84, 0))
		else:
			cam.transform = Transform3D(Basis.IDENTITY, Vector3(0, 0.95, 3.35)).looking_at(Vector3(0, 0.56, 0))
		var we := WorldEnvironment.new()
		var env := Environment.new()
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0, 0, 0, 0)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color("f1e4c8")
		env.ambient_light_energy = 0.12
		env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
		we.environment = env
		_vp.add_child(we)
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-38, 28, 0)
		sun.light_color = Color("fff0d8")
		sun.light_energy = 1.1
		_vp.add_child(sun)
		if not head:                       # kleines rundes Podest
			for e: Array in [[0.62, -0.06, "f7c65a"], [0.54, -0.045, "fff1c9"]]:
				var cm := CylinderMesh.new()
				cm.top_radius = e[0]
				cm.bottom_radius = e[0] + 0.03
				cm.height = 0.09
				var mi := MeshInstance3D.new()
				mi.mesh = cm
				mi.position.y = e[1]
				var mat := StandardMaterial3D.new()
				mat.albedo_color = Color(e[2])
				mat.roughness = 1.0
				mi.material_override = mat
				_vp.add_child(mi)

	func _ready() -> void:
		dress(false)

	func dress(joy: bool) -> void:
		var y := _a.rotation.y if _a else 0.0
		if _a:
			_a.queue_free()
			_a.visible = false
		_a = Actor.new("du")
		_a.hairdo = _style
		_a.mood = 2
		_a.rotation.y = y
		_a.face = turn
		if joy:
			_joy = 0.9
		_vp.add_child(_a)
		if _head:                          # ein Bild genügt
			_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			await get_tree().process_frame
			await get_tree().process_frame
			_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED

	func _process(dt: float) -> void:
		if _head:
			return
		_joy -= dt
		_a.face = turn
		_a.pose = 4 if _joy > 0.0 else 0

	func _gui_input(e: InputEvent) -> void:
		if not _head and e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
			turn += e.relative.x * 0.012
			_a.rotation.y = turn
