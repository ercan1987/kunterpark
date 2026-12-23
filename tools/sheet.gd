extends SceneTree
## Kontaktbogen: xvfb-run godot -s tools/sheet.gd -- out.png name:x,y,z ... (nur zum Anschauen)
var frame := 0
func _init() -> void:
	RenderingServer.global_shader_parameter_set("night", 0.0)
	var args := OS.get_cmdline_user_args()
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/toy.gdshader")
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color("a8e0ff")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("c8dcff"); env.environment.ambient_light_energy = 0.56
	env.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	root.add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-48, 35, 0); sun.shadow_enabled = true; sun.light_energy = 0.74; sun.light_color = Color("fff0d8"); sun.directional_shadow_max_distance = 90
	root.add_child(sun)
	var pl := MeshInstance3D.new(); pl.mesh = PlaneMesh.new(); pl.mesh.size = Vector2(300, 300)
	var pm := StandardMaterial3D.new(); pm.albedo_color = Color("9ada6a"); pl.material_override = pm; root.add_child(pl)
	var cam := Camera3D.new(); root.add_child(cam)
	var c := args[1].split(",")
	cam.position = Vector3(float(c[0]), float(c[1]), float(c[2])); cam.fov = 35
	cam.look_at_from_position(cam.position, Vector3(float(c[3]), float(c[4]), float(c[5])))
	for i in range(2, args.size()):
		var p := args[i].split(":"); var q := p[1].split(",")
		var m := MeshInstance3D.new(); m.mesh = load("res://assets/meshes/%s.res" % p[0]); m.material_override = mat
		m.position = Vector3(float(q[0]), float(q[1]), float(q[2]))
		if q.size() > 3: m.rotation_degrees.y = float(q[3])
		root.add_child(m)
func _process(_d: float) -> bool:
	frame += 1
	if frame == 4:
		root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
		return true
	return false
