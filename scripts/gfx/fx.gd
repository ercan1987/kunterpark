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
			s.radial_segments = 10
			s.rings = 5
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
			p.material_override = _mat(false)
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
			p.material_override = _mat(true)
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
			p.material_override = _mat(kind == "lava")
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
			p.material_override = _mat(kind != "confetti")
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	p.restart()
	p.emitting = true


static func _drop(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 6
	s.rings = 3
	return s


## Funkenschweif hinter Super- und Mega-Wagen.
static func trail(mega: bool) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.16, 0.16) if mega else Vector2(0.11, 0.11)
	p.mesh = q
	p.amount = 34 if mega else 16
	p.lifetime = 0.9 if mega else 0.6
	p.local_coords = false
	p.direction = Vector3.UP
	p.spread = 180.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.35
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.7
	p.gravity = Vector3(0, -1.2, 0)
	p.scale_amount_curve = _shrink()
	p.angle_min = -180.0
	p.angle_max = 180.0
	if mega:
		p.color_initial_ramp = _grad()
	else:
		p.color = Color("bfe6ff")
	var m := _mat(true)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	p.material_override = m
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emitting = false
	return p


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
	p.material_override = _mat(false)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emitting = false
	return p


static func smoke() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var s := SphereMesh.new()
	s.radius = 0.4
	s.height = 0.8
	s.radial_segments = 10
	s.rings = 5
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
	p.material_override = _mat(false)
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
		tw.tween_callback(func() -> void:
			var p := center + Vector3(randf_range(-16, 16), randf_range(9, 17), randf_range(-16, 10))
			burst(parent, p, "firework")
			Sfx.at("boom", p, 1.0))
