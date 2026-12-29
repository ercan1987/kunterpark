extends Node3D
## Zeigt die Spielarten der neuen Figuren: godot res://tools/figuren.tscn, Bilder nach /tmp/s/fig_*.png
const LOOKS := [[0.86, "ff8ac5", "e8b04a", 0.05, 2, 9, 2, 0.10], [0.90, "4fc3f7", "4a3123", 0.45, 0, 4, 2, 0.35], [1.10, "ffc93c", "b5562e", 0.0, 1, 0, 2, 0.60], [1.16, "7ed957", "2b2430", 0.9, 4, 1, 2, 0.12],
	[0.84, "ff6b6b", "5b8def", 0.2, 3, 25, 2, 0.80], [1.08, "b39ddb", "d9d4d0", 0.1, 5, 0, 2, 0.70], [1.18, "ff9f5a", "8a8078", 0.25, 6, 9, 1, 0.30]]


func _ready() -> void:
	RenderingServer.global_shader_parameter_set("gtime", 3.1)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	var e := env.environment
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("bfe0ee")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("dfe9ff")
	e.ambient_light_energy = 0.20 if OS.get_environment("HELL") == "" else float(OS.get_environment("HELL"))
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 28, 0)
	sun.light_energy = 0.29
	sun.light_color = Color("fff0d8")
	sun.shadow_enabled = true
	sun.shadow_blur = 1.6
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 14.0
	add_child(sun)
	var floor_ := MeshInstance3D.new()
	floor_.mesh = PlaneMesh.new()
	floor_.mesh.size = Vector2(1400, 200)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color("b9d79a")
	fm.roughness = 1.0
	floor_.material_override = fm
	add_child(floor_)
	var cam := Camera3D.new()
	cam.fov = 21
	add_child(cam)
	if not OS.get_cmdline_user_args().is_empty():
		_game(cam)
		return
	for con in ModelsFolk.STYLES.size():
		ModelsFolk.use(con)
		var row := Node3D.new()
		add_child(row)
		row.position.x = con * 60.0
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/crowd.gdshader")
		var j := ModelsFolk.joints()
		for n: String in j:
			m.set_shader_parameter(n, j[n])
		m.set_shader_parameter("mow", ModelsFolk.S.mw)
		var b := MeshKit.new()
		ModelsFolk.body(b)
		print("Entwurf ", con, " Dreiecke ", b.idx.size() / 3, " Höhe ", ModelsFolk.on(Vector3.UP, 1.1).y)
		var bm := b.commit()
		var tall := 1.02 / ModelsFolk.on(Vector3.UP, 1.05).y
		for i in LOOKS.size():
			var f: Array = LOOKS[i]
			var h := MeshKit.new()
			ModelsFolk.hair(h, f[4])
			for q: Array in [[bm, Color(f[1])], [h.commit(), Color(f[2])]]:
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.use_colors = true
				mm.use_custom_data = true
				mm.mesh = q[0]
				mm.instance_count = 1
				mm.set_instance_transform(0, Transform3D(Basis(Vector3.UP, [0.3, 0.1, 0.0, -0.3, -0.2, 0.1, -0.25][i]).scaled(Vector3.ONE * f[0] * tall), Vector3((i - 2) * 0.80, 0, 0)))
				mm.set_instance_color(0, q[1])
				mm.set_instance_custom_data(0, Color(f[6] + 0.13 + i * 0.17, f[5], f[3], f[7]))
				var mi := MultiMeshInstance3D.new()
				mi.multimesh = mm
				mi.material_override = m
				mi.custom_aabb = AABB(Vector3(-200, -1, -5), Vector3(600, 5, 10))
				row.add_child(mi)
		for v: Array in [["g", Vector3(0.8, 0.95, 7.3), Vector3(0.8, 0.58, 0)], ["n", Vector3(0.40, 0.98, 2.9), Vector3(0.40, 0.72, 0)]]:
			cam.position = row.position + v[1]
			cam.look_at(row.position + v[2])
			cam.make_current()
			for q in 5:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("/tmp/s/fig_%d%s.png" % [con, v[0]])
	get_tree().quit()


## Die gebackenen Figuren aus dem Spiel nebeneinander: figuren.tscn -- <mesh+mesh[:pose]> ..., Bild nach /tmp/s/fig_spiel.png
func _game(cam: Camera3D) -> void:
	var a := OS.get_cmdline_user_args()
	var per := int(OS.get_environment("PER")) if OS.get_environment("PER") != "" else 8
	for i in a.size():
		var pose := float(a[i].get_slice(":", 1)) if ":" in a[i] else 0.0
		for n: String in a[i].get_slice(":", 0).split("+"):
			var m := ShaderMaterial.new()
			m.shader = load("res://shaders/crowd.gdshader")
			m.set_shader_parameter("shirt", {"tale_gerti": Color("d86f9c"), "tale_uhu": Color("b08a5e"), "tale_fennek": Color("e9b878"), "tale_pinguin": Color("54607c"), "tale_faultier": Color("b59a7a"), "tale_schaf": Color("fbf5ea"), "rascal": Color("8f8a99"), "staff_mascot": Color("ff7fb0"), "tale_theo": Color("e8823a"), "tale_flora": Color("ff8ea6"), "tale_oskar": Color("dfa040")}.get(n, Color("9fc4e8") if n.begins_with("staff") or n.begins_with("tale") else Color.WHITE))
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.use_custom_data = true
			mm.mesh = Catalog.mesh(n)
			mm.instance_count = 1
			mm.set_instance_transform(0, Transform3D(Basis(Vector3.UP, 0.0 if OS.get_environment("GERADE") != "" else 0.35), Vector3(i % per * 0.95, -(i / per) * 1.75, 0)))
			mm.set_instance_color(0, Color(LOOKS[i % 7][1]) if n.begins_with("guest_body") or n == "guest_simple" else Color(LOOKS[i % 7][2]) if n.begins_with("guest_hair") else Color.WHITE)
			mm.set_instance_custom_data(0, Color(2.13 + i % 7 * 0.17, pose, 4.0 if n.begins_with("held_") and n[-1].is_valid_int() else LOOKS[i % 7][3], 0.0 if n.begins_with("held_") else LOOKS[i % 7][7]))
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.material_override = m
			mi.custom_aabb = AABB(Vector3(-9, -20, -5), Vector3(60, 40, 10))
			add_child(mi)
	var rows := ceili(a.size() / float(per))
	for c in get_children():
		if c is MeshInstance3D:
			c.visible = false
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = rows * 1.75
	cam.position = Vector3((per - 1) * 0.475, 0.70 - (rows - 1) * 0.875 + 1.2, 12)
	cam.look_at(cam.position + Vector3(0, -1.2, -12))
	cam.make_current()
	var px := int(OS.get_environment("PX")) if OS.get_environment("PX") != "" else 230
	get_window().size = Vector2i(per * px, int(rows * 1.75 / 0.95 * px))
	for q in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/s/fig_spiel.png")
	get_tree().quit()
