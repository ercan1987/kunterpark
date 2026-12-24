class_name World
extends Node3D
## Insel, Meer, Himmel, Licht, Fähre und alles, was nicht zum Bauraster gehört.

const SEA := -0.9
const SKY := {"desert": [Color("5aa9ea"), Color("ffe3b0")], "jungle": [Color("49b6c9"), Color("dcf7d8")], "cloud": [Color("8f8df0"), Color("ffd9ec")]}

var sun := DirectionalLight3D.new()
var env := Environment.new()
var sky_mat := ShaderMaterial.new()
var ground_mat := ShaderMaterial.new()
var toy := ShaderMaterial.new()
var pine := ShaderMaterial.new()
var leaf := ShaderMaterial.new()      ## Bäume, färben sich mit der Jahreszeit
var land := 0
var _ground := MeshInstance3D.new()
var _water_mat := ShaderMaterial.new()
var _nature: Array[Node3D] = []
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
var _signs: Array[Label3D] = []
var park_snow := 0.0
var crowd: Crowd
var _lines := {}                  ## Bus und Bahn: {node, t, period, stop, from, down}
var _ferry_mesh: MeshInstance3D
var _side := Vector2.ZERO


func _ready() -> void:
	toy.shader = preload("res://shaders/toy.gdshader")
	leaf.shader = toy.shader
	leaf.set_shader_parameter("leafy", 1.0)
	pine.shader = toy.shader
	pine.set_shader_parameter("leafy", 0.7)
	_light()
	_terrain()
	var biome: int = Isles.now().nr
	ground_mat.set_shader_parameter("biome", biome)
	_water_mat.set_shader_parameter("biome", biome)
	set_land(0)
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
	_ground.material_override = ground_mat
	_ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ground)
	var w := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(1300, 1300)
	w.mesh = pm
	_water_mat.shader = preload("res://shaders/water.gdshader")
	w.material_override = _water_mat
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


## Insel der gewünschten Größe hinstellen, mit Bäumen und Zaun.
func set_land(l: int) -> void:
	land = l
	_ground.mesh = load("res://assets/meshes/island%d.res" % l)
	_shape(Island.shape(l), 1.0)
	_scatter()


func _shape(s: Vector3, k: float) -> void:
	env.fog_depth_begin = 90.0 + land * 45.0
	env.fog_depth_end = 420.0 + land * 110.0
	var full := Island.shape(land)
	_ground.scale = Vector3((s.x + Island.R) / (full.x + Island.R), 1.0, (s.y + Island.R) / (full.y + Island.R))
	_ground.position.z = s.z
	ground_mat.set_shader_parameter("isle", s)
	_water_mat.set_shader_parameter("isle", s)
	if k >= 1.0:
		var a := Park.area
		ground_mat.set_shader_parameter("area", Vector4(a.position.x, a.position.y, a.end.x, a.end.y))


## Die Insel wächst: Sand schiebt sich ins Meer, dann sprießen die Bäume.
func grow_land(l: int) -> void:
	var from := Island.shape(land)
	for n in _nature:
		var t0 := n.create_tween()
		t0.tween_property(n, "position:y", -9.0, 0.9).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	land = l
	_ground.mesh = load("res://assets/meshes/island%d.res" % l)
	_shape(from, 0.0)
	var to := Island.shape(l)
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void: _shape(from.lerp(to, k), 0.0), 0.0, 1.0, 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func() -> void:
		_shape(to, 1.0)
		_scatter()
		for n in _nature:
			n.position.y = -9.0
			var t1 := n.create_tween()
			t1.tween_property(n, "position:y", 0.0, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK))


func _scatter() -> void:
	for n in _nature:
		n.queue_free()
	_nature.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var sh := Island.shape(land)
	var g := Island.GROW[land] * 2.0
	var trees := []
	var pines := []
	var rocks := []
	var tries := 0
	var most: int = 210 + land * 60
	while trees.size() + pines.size() < most and tries < 9000:
		tries += 1
		var x := rng.randf_range(-82.0 - g, 82.0 + g)
		var z := rng.randf_range(-84.0 - g * 2.0, 46)
		var q := maxf(absf(x) - 40.0 - g, -z - 40.0 - g * 2.0)
		if q < 4.5 or z > 42.0 and absf(x) < 60.0 or Island.edge(x, z, sh) < 11.0:
			continue
		# in Gruppen wachsen lassen
		if sin(x * 0.13 + 2.0) * cos(z * 0.12) + rng.randf() * 0.9 < 0.25:
			continue
		var s := rng.randf_range(1.0, 1.9)
		var t := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.9, 1.25), s)), Vector3(x, Island.height(x, z, land, sh) - 0.1, z))
		if sin(x * 0.07 - z * 0.05) > 0.1:
			pines.push_back(t)
		else:
			trees.push_back(t)
	for i in 26 + land * 8:
		var dir := Vector2.from_angle(rng.randf() * TAU)
		var r := 30.0
		while Island.edge(dir.x * r, dir.y * r + sh.z, sh) > 2.0 + (i % 5):
			r += 1.0
		var x := dir.x * r
		var z := dir.y * r + sh.z
		if absf(x) < 46.0 and z > 0:
			continue
		var s := rng.randf_range(0.7, 2.2)
		rocks.push_back(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(x, Island.height(x, z, land, sh) - 0.1, z)))
	# Zaun rund um den Park, Lücke am Tor
	var f := []
	var a := Park.area
	for i in a.size.x:
		var p := Park.pos_of(a.position + Vector2i(i, 0))
		f.push_back(Transform3D(Basis(Vector3.UP, PI), Vector3(p.x, 0, p.z - 1.25)))
		if absf(p.x) > 4.0:
			f.push_back(Transform3D(Basis.IDENTITY, Vector3(p.x, 0, 40.25)))
	for i in a.size.y:
		var p := Park.pos_of(a.position + Vector2i(0, i))
		f.push_back(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(p.x - 1.25, 0, p.z)))
		f.push_back(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-p.x + 1.25, 0, p.z)))
	var look: Array = {"home": ["world_tree", "world_pine", "world_rock"], "desert": ["isle_cactus", "isle_palm", "isle_mesa"], "snow": ["world_pine", "isle_crystal", "world_rock"],
		"jungle": ["isle_jtree", "isle_palm", "world_rock"], "cloud": ["isle_candy", "isle_puff", "isle_puff"]}[Game.isle]
	if Game.isle == "desert":
		trees = trees.slice(0, trees.size() / 3)
		pines = pines.slice(0, pines.size() / 4)
	elif Game.isle == "snow":
		pines = pines.slice(0, pines.size() / 3)
	elif Game.isle == "cloud":
		trees = trees.slice(0, trees.size() / 2)
		# weiche Ränder um die Lücken
		var puffs := []
		for y in a.size.y:
			for x in a.size.x:
				var c := a.position + Vector2i(x, y)
				if Isles.hole(c) and Park.DIRS.any(func(d: Vector2i) -> bool: return a.has_point(c + d) and not Isles.hole(c + d)):
					var s := rng.randf_range(0.8, 1.15)
					puffs.push_back(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * 0.8, s)), Park.pos_of(c) + Vector3(0, -0.85, 0)))
		_nature.push_back(multi(Catalog.mesh("isle_puff"), puffs, false))
	if Game.isle != "home":
		_nature.push_back(prop("isle_back_" + Game.isle, {"desert": Vector3(-34, 1, -72 - g * 2.0), "snow": Vector3(20, 0, -74 - g * 2.0), "jungle": Vector3(-30, 0, -70 - g * 2.0), "cloud": Vector3(0, -3, -96 - g * 2.0)}[Game.isle], {"desert": 0.5, "jungle": 0.35}.get(Game.isle, 0.0), 1.25))
	for e: Array in [[look[0], trees], [look[1], pines], [look[2], rocks], ["world_fence", f]]:
		var n := multi(Catalog.mesh(e[0]), e[1])
		if e[0] in ["world_tree", "world_pine", "isle_palm", "isle_jtree"]:
			n.material_override = leaf if e[0] == "world_tree" else pine
		_nature.push_back(n)


func prop(mesh_name: String, pos: Vector3, rot_y := 0.0, scl := 1.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Catalog.mesh(mesh_name)
	m.material_override = toy
	m.position = pos
	m.rotation.y = rot_y
	m.scale = Vector3.ONE * scl
	add_child(m)
	return m


## Der Name des Parks steht über dem Tor.
func set_sign(text: String) -> void:
	for l in _signs:
		l.text = text.to_upper()
		var w := l.font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 150).x * 0.0063
		l.pixel_size = 0.0063 * minf(1.0, 5.4 / maxf(w, 0.1))


func _props() -> void:
	prop("world_gate", Vector3(0, 0, 40.6))
	var sign_label := Label3D.new()
	_signs.push_back(sign_label)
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
	_signs.push_back(back)
	prop("world_pier", Vector3(0, -0.1, 64.6))
	add_child(ferry)
	var fm := MeshInstance3D.new()
	_ferry_mesh = fm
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
	_ride_lines(dt)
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


# --- Bus, Schwebebahn und Traumschiff ----------------------------------------------------

func build_travel(id: String, show := true) -> void:
	var made: Array[Node3D] = []
	match id:
		"travel_ship":
			_ferry_mesh.mesh = Catalog.mesh("world_ship")
			made.push_back(ferry)
		"travel_bus":
			var road := []
			var piles := []
			for i in 42:
				road.push_back(Transform3D(Basis.IDENTITY, Vector3(12.0 + i * 4.0, 0.02, 50.0)))
				if i > 7 and i % 2 == 0:
					piles.push_back(Transform3D(Basis.IDENTITY, Vector3(12.0 + i * 4.0, 0.0, 50.0)))
			made.push_back(multi(Catalog.mesh("travel_road"), road))
			made.push_back(multi(Catalog.mesh("travel_pile"), piles))
			_side.y = 1.0
			made.push_back(prop("travel_stop", Vector3(15.5, 0, 47.1)))
			_lines[id] = {"node": prop("travel_bus_car", Vector3(200, 0.13, 50)), "t": 14.0, "period": 27.0, "stop": 13.4, "from": 175.0, "down": false}
		"travel_train":
			var rail := []
			var py := []
			for i in 42:
				rail.push_back(Transform3D(Basis.IDENTITY, Vector3(-13.0 - i * 4.0, 1.18, 50.0)))
				if i % 2 == 0:
					py.push_back(Transform3D(Basis.IDENTITY, Vector3(-13.0 - i * 4.0, 1.18, 50.0)))
			made.push_back(multi(Catalog.mesh("travel_rail"), rail))
			made.push_back(multi(Catalog.mesh("travel_pylon"), py))
			_side.x = 1.0
			made.push_back(prop("travel_station", Vector3(-17.0, 0, 47.95)))
			_lines[id] = {"node": prop("travel_train_car", Vector3(-200, 1.07, 50)), "t": 16.0, "period": 31.0, "stop": -17.0, "from": -185.0, "down": false}
	ground_mat.set_shader_parameter("side", _side)
	if not show:
		return
	for n in made:
		if n == ferry:
			ferry_t = 0.0
			continue
		var y := n.position.y
		n.position.y = y - 8.0
		var tw := n.create_tween()
		tw.tween_property(n, "position:y", y, 1.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## 0-7 s Ankunft, 7-13 s Halt, 13-20 s Abfahrt. Der Bus dreht am Ende um.
func _ride_lines(dt: float) -> void:
	for id: String in _lines:
		var l: Dictionary = _lines[id]
		l.t += dt
		if l.t >= l.period:
			l.t -= l.period
			l.down = false
		var t: float = l.t
		var k := 1.0
		if t < 7.0:
			k = pow(1.0 - t / 7.0, 1.9)
		elif t < 13.0:
			k = 0.0
		elif t < 20.0:
			k = pow((t - 13.0) / 7.0, 1.9)
		var n: Node3D = l.node
		n.visible = k < 0.98
		n.position.x = lerpf(l.stop, l.from, k)
		if id == "travel_bus":
			n.rotation.y = PI * smoothstep(11.6, 13.0, t) if t < 20.0 else 0.0
			n.position.y = 0.13 + absf(sin(Game.gtime * 9.0)) * 0.03 * minf(1.0, k * 20.0)
		if not l.down and t >= 7.0 and t < 13.0:
			l.down = true
			if crowd:
				if id == "travel_bus":
					crowd.arrived(12, Vector3(12.0, 0.1, 47.6), [Vector3(8.5, 0, 46.2)], Park.GATE_CELLS[1], 4.5)
				else:
					crowd.arrived(18, Vector3(-17.0, 1.24, 48.0), [Vector3(-12.9, 1.24, 47.95), Vector3(-8.8, 0.02, 47.95)], Park.GATE_CELLS[0], 5.5)
			Sfx.at("bus" if id == "travel_bus" else "horn", n.position, 0.5)
			if id == "travel_bus":
				Sfx.at("honk", n.position, 0.5)


## Kann man gerade einsteigen?
func boarding(how: String) -> bool:
	if how == "ferry":
		return docked()
	var l: Dictionary = _lines.get(how, {})
	return l.is_empty() or (l.t > 7.0 and l.t < 11.4)


## Womit fährt jemand nach Hause? Alle Wege werden etwa gleich genutzt.
func way_out(_side: float) -> String:
	var o: Array = _lines.keys()
	o.push_back("ferry")
	return o.pick_random()


func home_way(how: String, off: Vector2) -> Array[Vector3]:
	var a: Array[Vector3] = [Vector3(off.x * 0.7, 0, 43.5)]
	match how:
		"travel_bus": a.append_array([Vector3(off.x * 0.7, 0, 45.9), Vector3(8.5 + off.x, 0, 46.2 + off.y * 0.6), Vector3(12.2 + off.x * 2.4, 0.05, 47.4 + off.y * 0.4), Vector3(12.6 + off.x, 0.4, 49.6)])
		"travel_train": a.append_array([Vector3(off.x * 0.7, 0, 47.4), Vector3(-8.8, 0.02, 47.95 + off.y * 0.5), Vector3(-12.9, 1.22, 47.95 + off.y * 0.5), Vector3(-17.0 + off.x * 5.0, 1.22, 47.9 + off.y * 0.7), Vector3(-17.0 + off.x * 5.0, 1.22, 49.7)])
		_: a.append_array([Vector3(off.x * 0.7, 0.0, 56.0), Vector3(off.x * 0.7, 0.29, 58.0), Vector3(off.x * 2.6, 0.29, 69.0 + off.y * 2.6), Vector3(off.x * 2.0, 0.29, 72.4)])
	return a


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
	var win: float = park_snow
	var top := _mix([[0.0, Color("62b4f2")], [0.12, Color("3d9df5")], [0.45, Color("3d9df5")], [0.56, Color("7a78d8")], [0.68, Color("16205a")], [0.86, Color("16205a")], [0.95, Color("7d86dc")], [1.0, Color("62b4f2")]], d)
	var hor := _mix([[0.0, Color("ffe3c4")], [0.12, Color("cdeefc")], [0.45, Color("d5effa")], [0.56, Color("ffb187")], [0.68, Color("46479a")], [0.86, Color("46479a")], [0.95, Color("ffbfa8")], [1.0, Color("ffe3c4")]], d)
	var sc := _mix([[0.0, Color("ffd9a8")], [0.12, Color("fff3dc")], [0.45, Color("fff0d2")], [0.56, Color("ffab70")], [0.66, Color("8d9dff")], [0.88, Color("8d9dff")], [0.96, Color("ffbd90")], [1.0, Color("ffd9a8")]], d)
	var amb := _mix([[0.0, Color("c5ccec")], [0.12, Color("c9dcf5")], [0.45, Color("c9dcf5")], [0.56, Color("c3a9cf")], [0.68, Color("5a62b8")], [0.88, Color("5a62b8")], [1.0, Color("c5ccec")]], d)
	var grey := Color("7f93ab").lerp(Color("1d2540"), night)
	top = top.lerp(Color("9cc4e8"), win * 0.45 * (1.0 - night))
	hor = hor.lerp(Color("eaf2fb"), win * 0.5 * (1.0 - night))
	if SKY.has(Game.isle):
		top = top.lerp(SKY[Game.isle][0], 0.5 * (1.0 - night))
		hor = hor.lerp(SKY[Game.isle][1], 0.55 * (1.0 - night))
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
