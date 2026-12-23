class_name World
extends Node3D
## Insel, Meer, Himmel, Licht, Fähre und alles, was nicht zum Bauraster gehört.

const SEA := -0.9

var sun := DirectionalLight3D.new()
var env := Environment.new()
var sky_mat := ShaderMaterial.new()
var ground_mat := ShaderMaterial.new()
var toy := ShaderMaterial.new()
var ferry := Node3D.new()
var ferry_t := 12.0       ## Uhr für den Fahrplan der Fähre
var on_ferry: Callable    ## wird beim Anlegen gerufen
var _docked := false
var _clouds: Array[Node3D] = []
var _air: Array[Node3D] = []
var _night := -1.0
var _wet := 0.0
var _hot := 0.0
var weather := "sun"


func _ready() -> void:
	toy.shader = preload("res://shaders/toy.gdshader")
	_light()
	_terrain()
	_scatter()
	_props()
	_update_day()


func _light() -> void:
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 130.0
	sun.directional_shadow_split_1 = 0.3
	sun.shadow_bias = 0.06
	sun.shadow_normal_bias = 1.6
	sun.shadow_blur = 1.4
	add_child(sun)
	var sky := Sky.new()
	sky_mat.shader = preload("res://shaders/sky.gdshader")
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 90.0
	env.fog_depth_end = 420.0
	env.fog_density = 0.85
	env.fog_sky_affect = 0.0
	env.glow_enabled = true
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 0.75
	env.set_glow_level(1, 1.0)
	env.set_glow_level(3, 0.8)
	env.glow_hdr_scale = 2.0
	env.glow_strength = 1.1
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)


func _terrain() -> void:
	ground_mat.shader = preload("res://shaders/ground.gdshader")
	var g := MeshInstance3D.new()
	g.mesh = load("res://assets/meshes/island.res")
	g.material_override = ground_mat
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(g)
	var w := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(1100, 1100)
	w.mesh = pm
	var wm := ShaderMaterial.new()
	wm.shader = preload("res://shaders/water.gdshader")
	w.material_override = wm
	w.position.y = SEA
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(w)


func multi(mesh: Mesh, list: Array, shadow := true) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, list[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = toy
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _scatter() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var trees := []
	var pines := []
	var rocks := []
	var tries := 0
	while trees.size() + pines.size() < 210 and tries < 6000:
		tries += 1
		var x := rng.randf_range(-92, 92)
		var z := rng.randf_range(-104, 46)
		var q := maxf(absf(x) - 40.0, -z - 40.0)
		if q < 4.5 or Island.edge(x, z) < 11.0:
			continue
		# in Gruppen wachsen lassen
		if sin(x * 0.13 + 2.0) * cos(z * 0.12) + rng.randf() * 0.9 < 0.25:
			continue
		var s := rng.randf_range(1.0, 1.9)
		var t := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.9, 1.25), s)), Vector3(x, Island.height(x, z) - 0.1, z))
		if sin(x * 0.07 - z * 0.05) > 0.1:
			pines.push_back(t)
		else:
			trees.push_back(t)
	for i in 26:
		var a := rng.randf() * TAU
		var r := rng.randf_range(76, 84)
		var x := cos(a) * r
		var z := sin(a) * r - 14.0
		if absf(x) < 14.0 and z > 0:
			continue
		var s := rng.randf_range(0.7, 2.2)
		rocks.push_back(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(x, Island.height(x, z) - 0.1, z)))
	multi(Catalog.mesh("world_tree"), trees)
	multi(Catalog.mesh("world_pine"), pines)
	multi(Catalog.mesh("world_rock"), rocks)
	# Zaun rund um den Park, Lücke am Tor
	var f := []
	for i in 40:
		var p := -39.0 + i * 2.0
		f.push_back(Transform3D(Basis(Vector3.UP, PI), Vector3(p, 0, -40.25)))
		f.push_back(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(40.25, 0, p)))
		f.push_back(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-40.25, 0, p)))
		if absf(p) > 4.0:
			f.push_back(Transform3D(Basis.IDENTITY, Vector3(p, 0, 40.25)))
	multi(Catalog.mesh("world_fence"), f)


func prop(mesh_name: String, pos: Vector3, rot_y := 0.0, scl := 1.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Catalog.mesh(mesh_name)
	m.material_override = toy
	m.position = pos
	m.rotation.y = rot_y
	m.scale = Vector3.ONE * scl
	add_child(m)
	return m


func _props() -> void:
	prop("world_gate", Vector3(0, 0, 40.6))
	var sign_label := Label3D.new()
	sign_label.text = "KUNTERPARK"
	sign_label.font = preload("res://assets/fonts/fredoka-latin-700-normal.woff2")
	sign_label.font_size = 150
	sign_label.pixel_size = 0.0063
	sign_label.modulate = Color("ff5d6c")
	sign_label.outline_size = 0
	sign_label.position = Vector3(0, 6.05, 40.6 + 0.24)
	add_child(sign_label)
	var back: Label3D = sign_label.duplicate()
	back.position.z = 40.6 - 0.2
	back.rotation.y = PI
	add_child(back)
	prop("world_pier", Vector3(0, -0.1, 64.6))
	add_child(ferry)
	var fm := MeshInstance3D.new()
	fm.mesh = Catalog.mesh("world_ferry")
	fm.material_override = toy
	ferry.add_child(fm)
	for i in 9:
		var a := TAU * i / 9.0 + 0.3
		var c := prop("world_cloud", Vector3(cos(a) * (130 + i % 3 * 30), 46 + (i * 7 % 4) * 7, sin(a) * (130 + i % 3 * 30)), a, 2.4 + (i % 3) * 0.9)
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_clouds.push_back(c)
	for i in 3:
		var b := prop("world_airballoon", Vector3([-62, 74, 20][i], [30, 38, 44][i], [-58, -30, -104][i]), i, 1.7)
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if i > 0:
			var m := toy.duplicate() as ShaderMaterial
			m.set_shader_parameter("hue", [0.0, 0.55, 0.25][i])
			b.material_override = m
		_air.push_back(b)


func _process(dt: float) -> void:
	dt *= Game.speed
	for i in _clouds.size():
		_clouds[i].position = _clouds[i].position.rotated(Vector3.UP, dt * 0.006)
	for i in _air.size():
		_air[i].position.y += sin(Game.gtime * 0.4 + i * 2.0) * dt * 0.5
		_air[i].rotation.y += dt * 0.05
	_ferry(dt)
	_wet = move_toward(_wet, 1.0 if weather == "rain" else 0.0, dt * 0.5)
	_hot = move_toward(_hot, 1.0 if weather == "heat" else 0.0, dt * 0.4)
	_update_day()


## Fahrplan: 0-6 s Ankunft, 6-13 s am Steg, 13-19 s Abfahrt, bis 24 s weg.
func _ferry(dt: float) -> void:
	ferry_t += dt
	if ferry_t >= 24.0:
		ferry_t -= 24.0
		_docked = false
	var x := 0.0
	if ferry_t < 6.0:
		x = -95.0 * pow(1.0 - ferry_t / 6.0, 2.0)
	elif ferry_t < 13.0:
		if not _docked:
			_docked = true
			if on_ferry.is_valid():
				on_ferry.call()
	elif ferry_t < 19.5:
		x = 110.0 * pow((ferry_t - 13.0) / 6.5, 2.0)
	else:
		x = 200.0
	ferry.visible = x < 150.0
	ferry.position = Vector3(x, SEA + 0.15 + sin(Game.gtime * 1.6) * 0.08, 74.6 + absf(x) * 0.12)
	ferry.rotation = Vector3(sin(Game.gtime * 1.3) * 0.03, 0, sin(Game.gtime * 1.1) * 0.025)


func docked() -> bool:
	return _docked and ferry_t < 13.0


func _mix(keys: Array, d: float) -> Color:
	for i in keys.size() - 1:
		if d <= keys[i + 1][0]:
			return (keys[i][1] as Color).lerp(keys[i + 1][1], (d - keys[i][0]) / (keys[i + 1][0] - keys[i][0]))
	return keys[-1][1]


func _update_day() -> void:
	var d := Game.day
	# Tag 0..0.5, Abend 0.5..0.62, Nacht 0.62..0.9, Morgenrot 0.9..1
	var night := smoothstep(0.52, 0.66, d) * (1.0 - smoothstep(0.88, 0.98, d))
	RenderingServer.global_shader_parameter_set("night", night)
	_night = night
	var top := _mix([[0.0, Color("62b4f2")], [0.12, Color("3d9df5")], [0.45, Color("3d9df5")], [0.56, Color("7a78d8")], [0.68, Color("16205a")], [0.86, Color("16205a")], [0.95, Color("7d86dc")], [1.0, Color("62b4f2")]], d)
	var hor := _mix([[0.0, Color("ffe3c4")], [0.12, Color("cdeefc")], [0.45, Color("d5effa")], [0.56, Color("ffb187")], [0.68, Color("46479a")], [0.86, Color("46479a")], [0.95, Color("ffbfa8")], [1.0, Color("ffe3c4")]], d)
	var sc := _mix([[0.0, Color("ffd9a8")], [0.12, Color("fff3dc")], [0.45, Color("fff0d2")], [0.56, Color("ffab70")], [0.66, Color("8d9dff")], [0.88, Color("8d9dff")], [0.96, Color("ffbd90")], [1.0, Color("ffd9a8")]], d)
	var amb := _mix([[0.0, Color("c5ccec")], [0.12, Color("c9dcf5")], [0.45, Color("c9dcf5")], [0.56, Color("c3a9cf")], [0.68, Color("5a62b8")], [0.88, Color("5a62b8")], [1.0, Color("c5ccec")]], d)
	var grey := Color("7f93ab").lerp(Color("1d2540"), night)
	top = top.lerp(grey, _wet * 0.8).lerp(Color("ffb35c"), _hot * 0.18 * (1.0 - night))
	hor = hor.lerp(grey.lightened(0.25), _wet * 0.8).lerp(Color("ffe2a0"), _hot * 0.5 * (1.0 - night))
	amb = amb.lerp(Color("b9c6da"), _wet * 0.5 * (1.0 - night))
	sc = sc.lerp(Color("ffdf9a"), _hot * 0.6 * (1.0 - night))
	sky_mat.set_shader_parameter("top", top)
	sky_mat.set_shader_parameter("horizon", hor)
	env.fog_light_color = hor
	env.ambient_light_color = amb
	env.ambient_light_energy = lerpf(0.56, 0.72, night)
	env.glow_intensity = lerpf(0.0, 2.0, night)
	sun.light_color = sc
	sun.light_energy = lerpf(0.74, 0.4, night) * (1.0 - _wet * 0.45) * (1.0 + _hot * 0.12)
	var az := deg_to_rad(lerpf(-60.0, 62.0, clampf(d / 0.6, 0.0, 1.0)))
	var el := deg_to_rad(lerpf(30.0, 56.0, sin(clampf(d / 0.6, 0.0, 1.0) * PI)))
	if night > 0.5:
		az = deg_to_rad(-35.0)
		el = deg_to_rad(52.0)
	var dir := Vector3(sin(az) * cos(el), sin(el), cos(az) * cos(el))
	sun.basis = Basis.looking_at(-dir, Vector3.UP)
	sky_mat.set_shader_parameter("sun_dir", dir)
	sky_mat.set_shader_parameter("sun_col", sc * lerpf(1.0, 0.35, night))
