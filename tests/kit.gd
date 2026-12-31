extends SceneTree
## Zeigt Bausteine ohne Backen: xvfb-run godot --rendering-driver opengl3 -s tests/kit.gd -- <Klasse> <Datei.png>; die Klasse liefert _shelf() -> {name: MeshKit}
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var s: GDScript = load("res://scripts/gfx/%s.gd" % a[0])
	var o: Dictionary = {}
	if a.size() > 2:
		s.call("add", o)
		var l := {}
		for n: String in a.slice(2):
			for k: String in o:
				if k.match(n): l[k] = o[k]
		o = l
	else:
		o = s.call("_shelf")
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/toy.gdshader")
	RenderingServer.global_shader_parameter_set("night", 0.0)
	var vp := SubViewport.new(); vp.size = Vector2i(400, 360); vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color("b9a4d8")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color("d5e2fa"); env.environment.ambient_light_energy = 0.5; vp.add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-42, 34, 0); sun.light_energy = 0.8; sun.light_color = Color("fff0dc"); sun.shadow_enabled = true; vp.add_child(sun)
	var cam := Camera3D.new(); cam.fov = 28; cam.far = 400.0; vp.add_child(cam)
	var cols := mini(5, o.size()); var rows := ceili(o.size() / float(cols)); var sheet := Image.create(400 * cols, 360 * rows, false, Image.FORMAT_RGBA8); var i := 0
	for n: String in o:
		var k: MeshKit = o[n]; var m := MeshInstance3D.new(); m.mesh = k.commit(); m.material_override = mat; vp.add_child(m)
		print(n, " ", k.i.size() / 3 if "i" in k else 0)
		var b := m.mesh.get_aabb(); var c := b.get_center(); var r := b.size.length() * 0.5
		cam.look_at_from_position(c + Vector3(0.40, 0.28, 1.0).normalized() * r / sin(deg_to_rad(15.0)), c)
		for q in 2: await process_frame
		await RenderingServer.frame_post_draw
		sheet.blit_rect(vp.get_texture().get_image(), Rect2i(0, 0, 400, 360), Vector2i(i % cols * 400, i / cols * 360)); i += 1; m.queue_free(); await process_frame
	sheet.save_png(a[1]); quit()
