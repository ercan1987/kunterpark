extends Node
## Theos Gesichter für Sprechblase und Tafeln: je Stimmung drei Bilder: 0 hört zu, 1 und 2 redet mit offenem und geschlossenem Mund, assets/thumbs/theo_<name><0|1|2>.png,
## dazu theo.png. Aufruf (mit Bild): xvfb-run godot --rendering-driver opengl3 --path . res://tools/portraits.tscn

const FACES := {"froh": [2, 24, 0.22], "jubel": [3, 4, 0.12], "sorge": [0, 24, 0.10], "schreck": [7, 24, 0.0], "staunt": [11, 24, -0.12]}


func _ready() -> void:
	Game.set_process(false)          # sonst läuft die Uhr der Figuren weiter
	var vp := SubViewport.new()
	vp.size = Vector2i(768, 768)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0, 0, 0, 0)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("fff1e2")
	e.ambient_light_energy = 0.30
	env.environment = e
	vp.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 30, 0)
	sun.light_energy = 0.42
	sun.light_color = Color("fff0d8")
	vp.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 1.02
	vp.add_child(cam)
	cam.position = Vector3(0.02, 1.10, 6)
	cam.look_at(Vector3(0.02, 0.86, 0))
	cam.current = true
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/crowd.gdshader")
	m.set_shader_parameter("shirt", ModelsTheo.FUR)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = Catalog.mesh("tale_theo")
	mm.instance_count = 1
	mm.set_instance_color(0, Color.WHITE)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.custom_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 6, 6))
	vp.add_child(mi)
	for f: String in FACES:
		var a: Array = FACES[f]
		for open in 3:
			mm.set_instance_transform(0, Transform3D(Basis(Vector3.UP, a[2]), Vector3(0, -0.12 if f == "jubel" and open == 0 else 0.0, 0)))
			mm.set_instance_custom_data(0, Color(0.13 + int(a[0]), 25.0 if open > 0 else float(a[1]), 0.0, 0.3))
			RenderingServer.global_shader_parameter_set("gtime", [0.35, 1.845, 1.745][open])
			for i in 4:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var img := vp.get_texture().get_image()
			img.resize(256, 256, Image.INTERPOLATE_LANCZOS)
			img.save_png("res://assets/thumbs/theo_%s%d.png" % [f, open])
			if f == "froh" and open == 0:
				img.save_png("res://assets/thumbs/theo.png")
	get_tree().quit()
