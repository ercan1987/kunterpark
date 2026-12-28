extends Node3D
## Bilder einzelner Modelle zum Anschauen: xvfb-run godot --rendering-driver opengl3 --path . res://tools/look.tscn -- <Datei.png> <Spalten> name name …

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var cols := int(a[1])
	var vp := SubViewport.new()
	vp.size = Vector2i(420, 360)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("bfe3f5")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("d5e2fa")
	env.environment.ambient_light_energy = 0.7
	vp.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 40, 0)
	sun.light_energy = 0.9
	sun.shadow_enabled = true
	vp.add_child(sun)
	var cam := Camera3D.new()
	cam.fov = 28
	vp.add_child(cam)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/toy.gdshader")
	var wild := ShaderMaterial.new()
	wild.shader = load("res://shaders/wild.gdshader")
	var names := a.slice(2)
	var out := Image.create(420 * cols, 360 * ceili(float(names.size()) / cols), false, Image.FORMAT_RGB8)
	for i in names.size():
		var back := names[i].ends_with("!")
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/%s.res" % names[i].trim_suffix("!"))
		m.material_override = wild if names[i].begins_with("wild_") else mat
		vp.add_child(m)
		var b := m.get_aabb()
		if b.end.z > 9.0 and not wild == m.material_override:
			b.size.z = 9.0 - b.position.z
		if b.position.y < 0.0:
			b.size.y += b.position.y; b.position.y = 0.0
		var r := b.size.length() * 0.5
		var dir := Vector3(0.75, 0.55, -1.0 if back else 1.0).normalized()
		cam.position = b.get_center() + dir * r / sin(deg_to_rad(14.0)) * 0.86
		cam.look_at(b.get_center())
		RenderingServer.global_shader_parameter_set("focus", cam.position + Vector3(0, 900, 0))
		for k in 4:
			await get_tree().process_frame
		var im := vp.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		out.blit_rect(im, Rect2i(0, 0, 420, 360), Vector2i(i % cols * 420, i / cols * 360))
		m.queue_free()
	out.save_jpg(a[0], 0.85)
	get_tree().quit()
