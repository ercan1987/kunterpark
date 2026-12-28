extends Node3D
## Zeigt die Entwürfe für neue Figuren nebeneinander: godot res://tools/figuren.tscn
func _ready() -> void:
	RenderingServer.global_shader_parameter_set("gtime", 3.1)
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color("cfe6f2"); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color("dfe9ff"); env.environment.ambient_light_energy = 0.10; env.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-42, 32, 0); sun.light_energy = 0.55; sun.light_color = Color("fff0d8"); sun.shadow_enabled = true; add_child(sun)
	var floor_ := MeshInstance3D.new(); floor_.mesh = PlaneMesh.new(); floor_.mesh.size = Vector2(40, 40); var fm := StandardMaterial3D.new(); fm.albedo_color = Color("6f9a55"); fm.roughness = 1.0; floor_.material_override = fm; floor_.position.x = 100; floor_.mesh.size = Vector2(900, 200); add_child(floor_)
	var cam := Camera3D.new(); cam.fov = 24; add_child(cam)
	#      Größe  Shirt     Haar       Haut  Frisur Haltung Laune  Hose
	var folk := [[0.80, "ff8ac5", "e8b04a", 0.0, 2, 9, 2, 0.10], [0.88, "4fc3f7", "4a3123", 0.45, 0, 4, 2, 0.35], [1.12, "ffc93c", "b5562e", 0.0, 1, 0, 1, 0.60], [1.20, "7ed957", "2b2430", 0.9, 0, 1, 2, 0.12], [0.84, "ff6b6b", "5b8def", 0.2, 3, 3, 2, 0.80]]
	for con in range(-1, 3):
		var row := Node3D.new(); add_child(row); row.position.x = con * 100.0
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/crowd.gdshader")
		if con >= 0:
			for j: String in ModelsFolk.JOINTS[con]: m.set_shader_parameter(j, ModelsFolk.JOINTS[con][j])
		var b := MeshKit.new()
		if con < 0: ModelsFilm.body(b) 
		else: ModelsFolk.body(b, con)
		var bm := b.commit(); print("Entwurf ", con, " Dreiecke ", b.idx.size() / 3)
		var tall: float = {-1: 1.0, 0: 1.02, 1: 0.86, 2: 0.88}[con]
		for i in folk.size():
			var f: Array = folk[i]; var h := MeshKit.new()
			if con < 0: ModelsFilm.hair(h, f[4])
			else: ModelsFolk.hair(h, con, f[4])
			for e in [[bm, Color(f[1])], [h.commit(), Color(f[2])]]:
				var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = e[0]; mm.instance_count = 1
				mm.set_instance_transform(0, Transform3D(Basis(Vector3.UP, [0.25, 0.05, -0.1, -0.35, -0.2][i]).scaled(Vector3.ONE * f[0] * tall), Vector3((i - 2) * 0.86, 0, 0)))
				mm.set_instance_color(0, e[1]); mm.set_instance_custom_data(0, Color(f[6] + 0.13 + i * 0.17, f[5], f[3], f[7]))
				var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.custom_aabb = AABB(Vector3(-200, -1, -5), Vector3(600, 5, 10)); row.add_child(mi)
		for v in [["g", Vector3(0, 0.95, 5.0), Vector3(0, 0.60, 0)], ["n", Vector3(0.45, 1.05, 2.6), Vector3(0.45, 0.80, 0)]]:
			cam.position = row.position + v[1]; cam.look_at(row.position + v[2]); cam.make_current()
			for q in 6: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("/tmp/s/fig_%d%s.png" % [con + 1, v[0]])
	get_tree().quit()
