class_name Fx
extends RefCounted
## Kleine Partikeleffekte.

const PARTY := [Color("ff6b6b"), Color("ffc93c"), Color("4fc3f7"), Color("7ed957"), Color("b388ff"), Color("ff8ac5")]


static func _mat(glow: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if glow:
		m.albedo_color = Color(1.15, 1.15, 1.15)
	return m


static var _balls: Array[ShaderMaterial] = []

## Für Kugeln: rund schattiert. glow: leuchtet gleichmäßig (Feuerwerk, Funken, Lava)
static func _round(glow: bool) -> ShaderMaterial:
	if _balls.is_empty():
		for i in 2:
			var m := ShaderMaterial.new()
			m.shader = preload("res://shaders/puff.gdshader")
			m.set_shader_parameter("glow", float(i))
			_balls.push_back(m)
	return _balls[int(glow)]


static func _grad() -> Gradient:
	var g := Gradient.new()
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	var o := PackedFloat32Array()
	for i in PARTY.size():
		o.push_back(float(i) / PARTY.size())
	g.offsets = o
	g.colors = PackedColorArray(PARTY)
	return g


static func _shrink() -> Curve:
	var c := Curve.new()
	c.add_point(Vector2(0, 1))
	c.add_point(Vector2(0.6, 1))
	c.add_point(Vector2(1, 0))
	return c


static func _small(parent: Node, pos: Vector3, c: Color, n: int, r: float, life: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.mesh = _drop(r)
	p.amount = n
	p.lifetime = life
	p.color = c
	p.scale_amount_curve = _shrink()
	p.material_override = _round(false)
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	return p


## Kleiner bunter Puff: Funken, Regenbogenschweif, Klaviertasten.
static func puff(parent: Node, pos: Vector3, c: Color) -> void:
	var p := _small(parent, pos, c, 6, 0.05, 0.5)
	p.explosiveness = 0.95
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = 0.6
	p.initial_velocity_max = 1.5
	p.gravity = Vector3(0, -2.0, 0)
	p.emitting = true


## Wasserfontäne auf dem Wasserspielplatz.
static func spout(parent: Node, pos: Vector3) -> void:
	var p := _small(parent, pos, Color("bfeaff"), 18, 0.06, 0.95)
	p.explosiveness = 0.35
	p.direction = Vector3.UP
	p.spread = 7.0
	p.initial_velocity_min = 3.4
	p.initial_velocity_max = 4.6
	p.gravity = Vector3(0, -9.0, 0)
	p.emitting = true


## Strahl aus der Wasserspritze.
static func squirt(parent: Node, pos: Vector3, dir: Vector3) -> void:
	var p := _small(parent, pos, Color("a8e0ff"), 16, 0.055, 0.62)
	p.explosiveness = 0.45
	p.direction = (dir + Vector3.UP * 0.22).normalized()
	p.spread = 4.0
	p.initial_velocity_min = 9.0
	p.initial_velocity_max = 10.5
	p.gravity = Vector3(0, -6.5, 0)
	p.emitting = true


## Seifenblasen treiben langsam davon.
static func bubbles(parent: Node, pos: Vector3, dir: Vector3) -> void:
	for c: Color in [Color("cfeeff"), Color("ffd9f0"), Color("e4dcff")]:
		var p := _small(parent, pos, Color(c, 0.6), 7, 0.09, 3.2)
		p.explosiveness = 0.3
		p.direction = (dir + Vector3.UP * 0.5).normalized()
		p.spread = 26.0
		p.initial_velocity_min = 0.7
		p.initial_velocity_max = 1.9
		p.damping_min = 0.4
		p.damping_max = 0.7
		p.gravity = Vector3(0, 0.35, 0)
		p.scale_amount_min = 0.5
		p.scale_amount_max = 1.7
		p.material_override = _soap()
		p.emitting = true


static var _soap_mat: StandardMaterial3D
static var _fizz: ShaderMaterial

static func _soap() -> StandardMaterial3D:
	if _soap_mat == null:
		_soap_mat = StandardMaterial3D.new()
		_soap_mat.vertex_color_use_as_albedo = true
		_soap_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_soap_mat.roughness = 0.05
		_soap_mat.metallic_specular = 1.0
		_soap_mat.rim_enabled = true
		_soap_mat.rim = 1.0
	return _soap_mat


## Krümel beim Abbeißen.
static func crumbs(parent: Node, pos: Vector3, c: Color) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.8
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.mesh = _drop(0.018)
	p.amount = 9
	p.lifetime = 0.55
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 1.0
	p.gravity = Vector3(0, -5.0, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.5
	p.color = c
	p.material_override = _round(false)
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	p.restart()
	p.emitting = true


## kind: dust (Bauen), confetti, stars, coins, firework
static func burst(parent: Node, pos: Vector3, kind: String, size := 1.0) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.scale_amount_curve = _shrink()
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.direction = Vector3.UP
	match kind:
		"dust":
			var s := SphereMesh.new()
			s.radius = 0.35
			s.height = 0.7
			s.radial_segments = 16
			s.rings = 8
			p.mesh = s
			p.amount = int(14 * size)
			p.lifetime = 0.7
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
			p.emission_ring_axis = Vector3.UP
			p.emission_ring_radius = size * 1.0
			p.emission_ring_inner_radius = size * 0.8
			p.emission_ring_height = 0.1
			p.spread = 60.0
			p.initial_velocity_min = 1.0
			p.initial_velocity_max = 2.5
			p.gravity = Vector3(0, -1.5, 0)
			p.color = Color("fff6e2")
			p.scale_amount_min = 0.5
			p.scale_amount_max = 1.2
			p.material_override = _round(false)
		"firework":
			var s := SphereMesh.new()
			s.radius = 0.24
			s.height = 0.48
			s.radial_segments = 6
			s.rings = 3
			p.mesh = s
			p.amount = 90
			p.lifetime = 1.7
			p.spread = 180.0
			p.initial_velocity_min = 8.0
			p.initial_velocity_max = 10.5
			p.damping_min = 4.0
			p.damping_max = 5.0
			p.gravity = Vector3(0, -3.0, 0)
			var c: Color = PARTY.pick_random()
			p.color = c
			p.material_override = _round(true)
		"sick", "pee", "foam", "sparks":
			p.mesh = _drop({"sick": 0.075, "pee": 0.05, "foam": 0.09, "sparks": 0.045}[kind])
			p.amount = {"sick": 26, "pee": 14, "foam": 16, "sparks": 18}[kind]
			p.lifetime = 0.55 if kind != "foam" else 1.0
			p.explosiveness = 0.5 if kind != "sparks" else 0.95
			p.direction = Vector3(0, 0.6, 0) if kind != "pee" else Vector3.DOWN
			p.spread = {"sick": 50.0, "pee": 25.0, "foam": 80.0, "sparks": 85.0}[kind]
			p.initial_velocity_min = 0.8 if kind != "sparks" else 2.0
			p.initial_velocity_max = 1.8 if kind != "sparks" else 4.5
			p.gravity = Vector3(0, -7.0 if kind != "foam" else 0.6, 0)
			p.scale_amount_min = 0.6
			p.scale_amount_max = 1.5
			p.color = {"sick": Color("b6e04a"), "pee": Color("ffe04a"), "foam": Color("eafaff"), "sparks": Color("ffd23f")}[kind]
			p.material_override = _round(kind == "sparks")
		"flash":
			p.mesh = _drop(0.35)
			p.amount = 1
			p.lifetime = 0.16
			p.initial_velocity_min = 0.0
			p.initial_velocity_max = 0.0
			p.gravity = Vector3.ZERO
			p.color = Color("ffffff")
			p.material_override = _round(true)
		"splash", "lava":
			p.mesh = _drop(0.11 if kind == "splash" else 0.16)
			p.amount = int(44 * size)
			p.lifetime = 1.0
			p.spread = 48.0
			p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
			p.emission_sphere_radius = 0.7
			p.initial_velocity_min = 2.5
			p.initial_velocity_max = 5.5 * sqrt(size)
			p.gravity = Vector3(0, -11, 0)
			p.scale_amount_min = 0.6
			p.scale_amount_max = 1.6
			p.color = Color("e2f8ff") if kind == "splash" else Color("ff9a3d")
			p.material_override = _round(kind == "lava")
			if kind == "splash" and Catalog.land == "deep":      # Unter Wasser spritzt nichts: Luftblasen steigen auf
				var q := QuadMesh.new()
				q.size = Vector2(0.24, 0.24)
				p.mesh = q
				p.lifetime = 2.2
				p.gravity = Vector3(0, 1.6, 0)
				p.initial_velocity_min = 0.8
				p.initial_velocity_max = 2.8 * sqrt(size)
				p.damping_min = 1.0
				p.damping_max = 2.0
				p.color = Color.WHITE
				if _fizz == null:
					_fizz = ShaderMaterial.new()
					_fizz.shader = preload("res://shaders/fizz.gdshader")
				p.material_override = _fizz
		_:
			var q := QuadMesh.new()
			q.size = Vector2(0.2, 0.14) if kind == "confetti" else Vector2(0.22, 0.22)
			p.mesh = q
			p.amount = 70 if kind == "confetti" else 26
			p.lifetime = 2.2 if kind == "confetti" else 1.0
			p.spread = 55.0
			p.initial_velocity_min = 4.0
			p.initial_velocity_max = 8.0
			p.gravity = Vector3(0, -7, 0)
			p.damping_min = 1.0
			p.damping_max = 2.0
			p.angle_min = -180
			p.angle_max = 180
			p.angular_velocity_min = -300
			p.angular_velocity_max = 300
			p.particle_flag_rotate_y = true
			if kind == "confetti":
				p.color_initial_ramp = _grad()
			else:
				p.color = Color("ffd23f")
			p.scale_amount_min = 0.7
			p.scale_amount_max = 1.5
			var sm := _mat(false)
			if kind != "confetti":
				# echte Sternchen statt Quadrate
				q.size = Vector2(0.34, 0.34)
				p.color = Color.WHITE
				sm.albedo_texture = Catalog.icon("star")
				sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
				sm.billboard_keep_scale = true
			p.material_override = sm
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	p.restart()
	p.emitting = true


static func _drop(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 8 if r < 0.1 else 14
	s.rings = 4 if r < 0.1 else 7
	return s


## Wasserstrahl nach vorne (+Z).
static func jet() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.mesh = _drop(0.09)
	p.amount = 48
	p.lifetime = 0.75
	p.local_coords = false
	p.direction = Vector3(0, 0.45, 1)
	p.spread = 5.0
	p.initial_velocity_min = 5.0
	p.initial_velocity_max = 5.8
	p.gravity = Vector3(0, -9, 0)
	p.color = Color("d6f4ff")
	p.material_override = _round(false)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emitting = false
	return p


static func smoke() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var s := SphereMesh.new()
	s.radius = 0.4
	s.height = 0.8
	s.radial_segments = 16
	s.rings = 8
	p.mesh = s
	p.amount = 16
	p.lifetime = 2.0
	p.direction = Vector3.UP
	p.spread = 15.0
	p.initial_velocity_min = 1.2
	p.initial_velocity_max = 2.0
	p.gravity = Vector3(0.3, 0.5, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.3
	p.scale_amount_curve = _shrink()
	p.color = Color("8b86a6")
	p.material_override = _round(false)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


## Losgelassener Luftballon steigt in den Himmel.
static func balloon(parent: Node3D, pos: Vector3, col: Color) -> void:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.2
	s.height = 0.48
	m.mesh = s
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 0.2
	m.material_override = mat
	parent.add_child(m)
	m.position = pos
	var tw := m.create_tween()
	tw.tween_property(m, "position", pos + Vector3(randf_range(-9, 9), 45, randf_range(-9, 9)), 13.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(m.queue_free)


static func fireworks(parent: Node3D, count: int, center := Vector3.ZERO) -> void:
	for i in count:
		var tw := parent.create_tween()
		tw.tween_interval(i * 0.42 + randf() * 0.2)
		if i % 2 == 0:
			tw.tween_callback(func() -> void: Sfx.at("rocket", center + Vector3(randf_range(-14, 14), 4, randf_range(-14, 8)), 0.7))
			tw.tween_interval(0.8)
		tw.tween_callback(func() -> void:
			var p := center + Vector3(randf_range(-16, 16), randf_range(9, 17), randf_range(-16, 10))
			burst(parent, p, "firework")
			Sfx.at("boom", p, 1.0)
			if randf() < 0.4:
				Sfx.at("crackle", p, 0.8))


static var _hints := {}            ## Bild -> letzter Hinweis, damit sich nichts stapelt

## Kleiner Hinweis, der leise aufsteigt und verblasst: zeigt, wofür ein Ton gerade da war.
static func hint(to: Node3D, at: Vector3, text: String, icon: String) -> void:
	var old: Variant = _hints.get(icon)
	if is_instance_valid(old):
		(old as Node3D).queue_free()
	var n := Node3D.new()
	n.position = at
	to.add_child(n)
	_hints[icon] = n
	var l := Label3D.new()
	l.text = text
	l.font = UiKit.bold
	l.font_size = 52
	l.outline_size = 14
	l.modulate = Color("fffdf8")
	l.outline_modulate = Color("41305e")
	var s := Sprite3D.new()
	s.texture = Catalog.icon(icon)
	s.pixel_size = 0.052 / s.texture.get_width()
	var w := UiKit.bold.get_string_size(Loc.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 52).x
	s.offset = Vector2(-(w * 0.5 * 0.00075 + 0.034) / s.pixel_size, 0)
	l.pixel_size = 0.00075
	for e: GeometryInstance3D in [l, s]:
		e.set("fixed_size", true)
		e.set("billboard", BaseMaterial3D.BILLBOARD_ENABLED)
		e.set("no_depth_test", true)
		e.layers = 1 << 9              # nicht auf Fahrtfotos
		n.add_child(e)
	var tw := n.create_tween()
	tw.tween_property(n, "position:y", at.y + 0.35, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	for e: Node in [l, s]:
		tw.parallel().tween_property(e, "modulate:a", 0.0, 0.5).set_delay(0.5)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.5).set_delay(0.5)
	tw.tween_callback(n.queue_free)
