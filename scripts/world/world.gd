class_name World
extends Node3D
## Insel, Meer, Himmel, Licht, Fähre und alles, was nicht zum Bauraster gehört.

const SEA := -0.9
const SKY := {"desert": [Color("5aa9ea"), Color("ffe3b0")], "jungle": [Color("49b6c9"), Color("dcf7d8")], "cloud": [Color("8f8df0"), Color("ffd9ec")]}
## Stimmung je Land am Tag: Himmel oben, Horizont und Ferne, Sonne; Dunst ab und bis; wie stark
const MOOD := {
	"desert": [Color("3f9ae0"), Color("ffdca0"), Color("ffe0a0"), 70.0, 380.0, 0.74],
	"cloud": [Color("8d8cf0"), Color("ffcfe6"), Color("fff0e6"), 80.0, 420.0, 0.66],
	"snow": [Color("3f8fe0"), Color("d6ecff"), Color("fff4e4"), 80.0, 430.0, 0.72],
	"dino": [Color("4fa6b8"), Color("ffd2a0"), Color("ffe2ac"), 62.0, 330.0, 0.76],
	"spuk": [Color("7257d0"), Color("ffab98"), Color("ffd2a2"), 62.0, 330.0, 0.80],
	"xmas": [Color("4f9cf0"), Color("ffe4ea"), Color("ffe8c4"), 82.0, 430.0, 0.70],
	"jungle": [Color("5cb8b4"), Color("dcebb4"), Color("ffeeb0"), 58.0, 290.0, 0.78],
}
const DEEP := [Color("7fdcec"), Color("3d9fcd"), Color("16407e"), Color("12305f")]      ## unter Wasser: oben und Ferne, am Tag und in der Nacht

var sun := DirectionalLight3D.new()
var env := Environment.new()
var sky_mat := ShaderMaterial.new()
var ground_mat := ShaderMaterial.new()
var toy := ShaderMaterial.new()
var pine := ShaderMaterial.new()
var leaf := ShaderMaterial.new()      ## Bäume, färben sich mit der Jahreszeit
var land := 0
var plain := false        ## ohne Schatten rechnet Godot das Licht dunkler, das wird hier ausgeglichen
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
var fine: Fine                    ## nur auf dem PC: echte Lampen und mehr
var _wet := 0.0
var _hot := 0.0
var weather := "sun"
var _signs: Array[Label3D] = []
var park_snow := 0.0
var crowd: Crowd
var meadow: Meadow
var outside: Outside
var wilds: Wilds                  ## Wildnis der fernen Länder
var life: DeepLife                ## nur in der Unterwasserwelt
var _ferry_mesh: MeshInstance3D


func _ready() -> void:
	toy.shader = preload("res://shaders/toy.gdshader")
	leaf.shader = preload("res://shaders/laub.gdshader")
	leaf.set_shader_parameter("laub", preload("res://assets/tex/laub.webp"))
	leaf.set_shader_parameter("leafy", 1.0)
	pine.shader = toy.shader
	pine.set_shader_parameter("leafy", 0.7)
	Island.isle = Game.isle
	_light()
	_terrain()
	var biome: int = Isles.now().nr
	RenderingServer.global_shader_parameter_set("deep", 1.0 if Game.isle == "deep" else 0.0)
	if Game.isle == "deep":
		life = DeepLife.new()
		add_child(life)
	ground_mat.set_shader_parameter("biome", biome)
	sky_mat.set_shader_parameter("biome", biome)
	_water_mat.set_shader_parameter("biome", biome)
	set_land(0)
	_props()
	if Fine.on():
		fine = Fine.new()
		add_child(fine)
	_update_day()
	_indoors()


var inside := {}                   ## {air, night}: Der Spieler ist in einem Haus mit Innenwelt

## Drinnen gibt es weder Sonne noch Himmel, die Lampen im Zimmer machen das Licht.
func _indoors() -> void:
	var on := not inside.is_empty()
	if on == sun.visible:
		sun.visible = not on
		env.background_mode = Environment.BG_COLOR if on else Environment.BG_SKY
		env.background_color = Color("120a1c")
	if on:
		RenderingServer.global_shader_parameter_set("night", inside.night)
		env.ambient_light_color = inside.air
		env.ambient_light_energy = lerpf(0.55, 1.5, inside.night)
		env.glow_intensity = 0.7 * float(inside.night)


func _light() -> void:
	sun.shadow_enabled = true
	sun.shadow_opacity = {"cloud": 0.55, "snow": 0.8, "deep": 0.75, "xmas": 0.8}.get(Game.isle, 1.0)      # auf hellem Boden sonst fast schwarz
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
	var pm := CylinderMesh.new()   # rund, damit der Horizont überall gleich hoch liegt
	pm.top_radius = 800.0
	pm.bottom_radius = 800.0
	pm.height = 0.2
	pm.cap_bottom = false
	pm.radial_segments = 96
	pm.rings = 0
	w.mesh = pm
	_water_mat.shader = preload("res://shaders/water.gdshader")
	w.material_override = _water_mat
	w.position.y = SEA - 0.1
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
	if OS.is_debug_build():
		mi.set_meta("list", list)              # für die Prüfung ohne Bild (free landpruef)
	mi.multimesh = mm
	mi.material_override = toy
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


## Insel der gewünschten Größe hinstellen, mit Bäumen und Zaun.
func set_land(l: int) -> void:
	land = l
	_ground.mesh = _island(l)
	_shape(Island.shape(l), 1.0)
	_scatter()
	if wilds:
		wilds.settle(l)
	if life:
		life.settle(l)


func _island(l: int) -> Mesh:
	return load("res://assets/meshes/island%d%s.res" % [l, "" if Game.isle == "home" else "__" + Game.isle])


func _shape(s: Vector3, k: float) -> void:
	env.fog_depth_begin = 90.0 + land * 45.0
	env.fog_depth_end = 420.0 + land * 110.0
	if Game.isle == "deep":
		env.fog_depth_begin = 34.0 + land * 16.0
		env.fog_depth_end = 240.0 + land * 80.0
	if MOOD.has(Game.isle):
		env.fog_depth_begin = float(MOOD[Game.isle][3]) + land * 26.0
		env.fog_depth_end = float(MOOD[Game.isle][4]) + land * 80.0
		env.fog_density = MOOD[Game.isle][5]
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
	for n: Node3D in _nature + (wilds.nodes() if wilds else []):
		var t0 := n.create_tween()
		t0.tween_property(n, "position:y", -9.0, 0.9).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	land = l
	_ground.mesh = _island(l)
	_shape(from, 0.0)
	var to := Island.shape(l)
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void: _shape(from.lerp(to, k), 0.0), 0.0, 1.0, 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func() -> void:
		_shape(to, 1.0)
		_scatter()
		if wilds:
			wilds.settle(l)
		for n: Node3D in _nature + (wilds.nodes() if wilds else []):
			var y := n.position.y
			n.position.y = y - 9.0
			var t1 := n.create_tween()
			t1.tween_property(n, "position:y", y, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		if life:
			life.settle(l))


## Wolken und Ballons rücken mit der wachsenden Insel nach außen, sonst hängen sie mitten im Park.
func _far_air() -> void:
	var g := Island.GROW[land] * 2.0
	for i in _clouds.size():
		var flat := Vector2(_clouds[i].position.x, _clouds[i].position.z).normalized() * (130.0 + i % 3 * 30.0 + g * 1.7)
		_clouds[i].position = Vector3(flat.x, _clouds[i].position.y, flat.y)
	for i in _air.size():
		_air[i].position.x = [-62.0, 74.0, 20.0][i] + [-g, g, 0.0][i]
		_air[i].position.z = [-58.0, -30.0, -104.0][i] - [g, g * 0.6, g * 2.0][i]


func _scatter() -> void:
	_far_air()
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
	var stand: Array[Vector3] = []
	var most: int = 210 + land * 60
	while trees.size() + pines.size() < most and tries < 9000:
		tries += 1
		var x := rng.randf_range(-82.0 - g, 82.0 + g)
		var z := rng.randf_range(-84.0 - g * 2.0, 46)
		var q := maxf(absf(x) - 40.0 - g, -z - 40.0 - g * 2.0)
		if q < 4.5 or z > 42.0 and absf(x) < 62.0 or Island.edge(x, z, sh) < 11.0:
			continue
		# in Gruppen wachsen lassen
		if sin(x * 0.13 + 2.0) * cos(z * 0.12) + rng.randf() * 0.9 < 0.25:
			continue
		var s := rng.randf_range(1.0, 1.9)
		var t := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.9, 1.25), s)), Vector3(x, Island.floor_at(x, z, land) - 0.1, z))
		if stand.any(func(o: Vector3) -> bool: return Vector2(o.x - x, o.y - z).length() < (o.z + s) * 0.92):
			continue                   # keine zwei Bäume ineinander
		stand.push_back(Vector3(x, z, s))
		if sin(x * 0.07 - z * 0.05) > 0.1:
			pines.push_back(t)
		else:
			trees.push_back(t)
	for i in 26 + land * 8:
		var dir := Vector2.from_angle(rng.randf() * TAU)
		var r := 30.0
		while Island.edge(dir.x * r, dir.y * r + sh.z, sh) > 3.5 + (i % 5):
			r += 1.0
		var x := dir.x * r
		var z := dir.y * r + sh.z
		if absf(x) < 46.0 and z > 0 or x > 50.0 and absf(z - Outside.ROAD) < 8.0:      # Ufer am Steg und Brücke bleiben frei
			continue
		var s := rng.randf_range(0.7, 2.2)
		if rocks.any(func(o: Transform3D) -> bool: return Vector2(o.origin.x - x, o.origin.z - z).length() < (o.basis.y.length() + s) * 1.25):
			continue
		rocks.push_back(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(x, Island.floor_at(x, z, land) - 0.12 * s, z)))
	if Game.isle == "home":        # Platz für den Laternenhügel
		var hill := TaleStage.hill(land)
		var off := func(t: Transform3D) -> bool: return Vector2(t.origin.x - hill.x, t.origin.z - hill.z).length() > 10.5
		trees = trees.filter(off)
		pines = pines.filter(off)
		rocks = rocks.filter(off)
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
	var hw := 40.0 + g
	for c: Vector2 in [Vector2(-hw, 40.0), Vector2(hw, 40.0), Vector2(-hw, -40.0 - g * 2.0), Vector2(hw, -40.0 - g * 2.0)]:      # an den Ecken blieb sonst ein Spalt
		var out := Vector2(signf(c.x), 1.0 if c.y > 0.0 else -1.0)
		f.push_back(Transform3D(Basis(Vector3.UP, atan2(out.x, out.y)).scaled_local(Vector3(0.18, 1.0, 1.0)), Vector3(c.x + out.x * 0.13, 0, c.y + out.y * 0.13)))
	var look: Array = {"home": ["world_tree", "world_pine", "world_rock"], "desert": ["isle_cactus", "isle_palm", "isle_mesa"], "snow": ["world_pine", "isle_crystal", "world_rock"],
		"jungle": ["isle_jtree", "isle_palm", "world_rock"], "cloud": ["isle_candy", "isle_puff", "isle_puff"], "deep": ["isle_reef", "isle_kelp", "isle_stone"]}.get(Game.isle, ["", "", "world_rock"])
	if Game.isle == "desert":
		trees = trees.slice(0, trees.size() / 3)
		pines = pines.slice(0, pines.size() / 4)
	elif Game.isle == "snow":
		pines = pines.slice(0, pines.size() / 3)
	elif Game.isle == "cloud":
		trees = trees.slice(0, trees.size() / 2)
	elif Game.isle == "deep":
		trees = trees.slice(0, trees.size() * 2 / 5)
	if Wilds.has(Game.isle):       # Bäume, Felsen und Kulissen kommen dort aus der Wildnis
		look = ["", "", "", "world_fence"]
	elif Game.isle != "home":
		_nature.push_back(prop("isle_back_" + Game.isle, {"desert": Vector3(-34, 1, -72 - g * 2.0), "snow": Vector3(20, 0, -74 - g * 2.0), "jungle": Vector3(-30, 0, -70 - g * 2.0), "cloud": Vector3(0, -3, -96 - g * 2.0), "deep": Vector3(6, -1, -80 - g * 2.0)}[Game.isle], {"desert": 0.5, "jungle": 0.35}.get(Game.isle, 0.0), 1.25))
	for e: Array in [[look[0], trees], [look[1], pines], [look[2], rocks], ["world_fence", f]]:
		if e[0] == "":
			continue
		var n := multi(Catalog.mesh(e[0]), e[1])
		if e[0] in ["world_tree", "world_pine", "isle_palm", "isle_jtree", "isle_kelp"]:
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
		l.pixel_size = 0.0063 * minf(1.0, float({"dino": 4.2, "xmas": 4.6}.get(Game.isle, 5.4)) / maxf(w, 0.1))      # im Dinoland schauen rechts und links Köpfe ins Schild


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
	prop("world_pier", Vector3(0, -0.1, 96.6))
	add_child(ferry)
	var fm := MeshInstance3D.new()
	_ferry_mesh = fm
	fm.mesh = Catalog.mesh("world_ferry")
	fm.material_override = toy
	ferry.add_child(fm)
	if Game.isle == "deep":         # Hier ziehen Fische statt Wolken
		return
	if Wilds.has(Game.isle):       # Jedes Land hat seine eigene Luft
		return
	for i in 9:
		var a := TAU * i / 9.0 + 0.3
		var c := prop("world_cloud", Vector3(cos(a) * (130 + i % 3 * 30), 46 + (i * 7 % 4) * 7, sin(a) * (130 + i % 3 * 30)), a, 2.4 + (i % 3) * 0.9)
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_clouds.push_back(c)
		c.visible = not Look.cartoon()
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
	_indoors()


## Fahrplan: 0-6 s Ankunft, 6-13 s am Steg, 13-19 s Abfahrt, bis 24 s weg.
func _ferry(dt: float) -> void:
	ferry_t += dt
	if ferry_t >= 24.0:
		ferry_t -= 24.0
		_docked = false
	var x := 0.0
	# kommt von rechts und wendet beim Abfahren, links ist Platz für Hafen und Bahn
	var turn := 1.0 - smoothstep(12.6, 16.0, ferry_t) if ferry_t < 19.5 else 1.0
	if ferry_t < 6.0:
		x = 95.0 * pow(1.0 - ferry_t / 6.0, 2.0)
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
	ferry.position = Vector3(x, SEA + 0.15 + sin(Game.gtime * 1.6) * 0.08, 106.6 + absf(x) * 0.12 + sin(turn * PI) * 2.5)
	ferry.rotation = Vector3(sin(Game.gtime * 1.3) * 0.03, turn * PI, sin(Game.gtime * 1.1) * 0.025)


func docked() -> bool:
	return _docked and ferry_t < 13.0


# --- Heimweg -----------------------------------------------------------------------------

## Kann man gerade einsteigen?
func boarding(how: String) -> bool:
	return docked() if how == "ferry" else outside.boarding(how)


## Womit fährt jemand nach Hause? Alle Wege werden etwa gleich genutzt.
func way_out(_side: float) -> String:
	return (outside.lines() + ["ferry"]).pick_random()


func home_way(how: String, off: Vector2) -> Array[Vector3]:
	var a: Array[Vector3] = [Vector3(off.x * 0.7, 0, 43.5)]
	if how != "ferry":
		a.assign(outside.home_way(how, off))
		return a
	a.append_array([Vector3(off.x * 1.4, 0.0, 60.0), Vector3(off.x * 0.7, 0.0, 88.0), Vector3(off.x * 0.7, 0.29, 90.0), Vector3(off.x * 2.6, 0.29, 101.0 + off.y * 2.6), Vector3(off.x * 2.0, 0.29, 104.4)])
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
	env.ambient_light_energy = lerpf(0.56, 0.72, night) * (1.3 if plain else 1.0)
	env.glow_intensity = lerpf(0.45 if Look.cartoon() else 0.0, 2.0, night)
	sun.light_color = sc
	sun.light_energy = (2.1 if plain else 1.0) * lerpf(0.74, 0.4, night) * (1.0 - _wet * 0.45) * (1.0 + _hot * 0.12)
	var az := deg_to_rad(lerpf(-60.0, 62.0, clampf(d / 0.6, 0.0, 1.0)))
	var el := deg_to_rad(lerpf(30.0, 56.0, sin(clampf(d / 0.6, 0.0, 1.0) * PI)))
	if night > 0.5:
		az = deg_to_rad(-35.0)
		el = deg_to_rad(52.0)
	var dir := Vector3(sin(az) * cos(el), sin(el), cos(az) * cos(el))
	sun.basis = Basis.looking_at(-dir, Vector3.UP)
	_film_light(night, sc)
	if Game.isle == "deep":
		var up: Color = DEEP[0].lerp(DEEP[2], night)
		var out: Color = DEEP[1].lerp(DEEP[3], night)
		sky_mat.set_shader_parameter("top", up)
		sky_mat.set_shader_parameter("horizon", out)
		env.fog_light_color = out
		sun.light_color = sun.light_color.lerp(Color("d9f6ff"), 0.55)
		sun.light_energy *= 0.88
		sun.shadow_blur = 4.0
	if MOOD.has(Game.isle):
		var m: Array = MOOD[Game.isle]
		var day := (1.0 - night) * (1.0 - _wet * 0.6)
		sky_mat.set_shader_parameter("top", (sky_mat.get_shader_parameter("top") as Color).lerp(m[0], day * 0.85))
		sky_mat.set_shader_parameter("horizon", (sky_mat.get_shader_parameter("horizon") as Color).lerp(m[1], day * 0.9))
		env.fog_light_color = env.fog_light_color.lerp(m[1], day * 0.9)
		sun.light_color = sun.light_color.lerp(m[2], 0.5 * day)
	sky_mat.set_shader_parameter("sun_dir", dir)
	# Himmel für Spiegelungen und Schattenlicht aller Oberflächen
	RenderingServer.global_shader_parameter_set("sky_top", sky_mat.get_shader_parameter("top"))
	RenderingServer.global_shader_parameter_set("sky_low", sky_mat.get_shader_parameter("horizon"))
	sky_mat.set_shader_parameter("sun_col", sc * lerpf(1.0, 0.35, night))


## Filmlicht: kräftige warme Sonne, das Himmelslicht rechnen die Shader selbst (oben kühl, unten warm).
var tm := (OS.get_environment("TM") if OS.get_environment("TM") else "2,2.6,0.87,1.02").split(",")

## Belichtung je Land im Cartoon-Look: Schnee und Wolken nicht grell, der Urwald nicht finster
const LIT := {"snow": 0.76, "cloud": 0.76, "xmas": 0.80, "desert": 0.84, "jungle": 1.02, "dino": 0.98, "deep": 0.84}
const TM_OLD := ["2", "3", "0.85", "0.9"]

func restyle() -> void:
	_scatter()
	for c in _clouds:                  # im Cartoon-Look sind die Wolken an den Himmel gemalt
		c.visible = not Look.cartoon()
	_update_day()


func _film_light(night: float, sc: Color) -> void:
	env.ambient_light_energy *= lerpf(0.16, 0.8, night)
	sun.light_color = sc.lerp(Color("ffe3bd"), 0.6 * (1.0 - night))
	sun.light_energy *= lerpf(1.55, 1.0, night)
	sun.shadow_blur = 2.6
	sun.shadow_normal_bias = 2.6
	var day := 1.0 - night
	sky_mat.set_shader_parameter("top", (sky_mat.get_shader_parameter("top") as Color).lerp(Color("4fa6e6"), 0.6 * day))
	sky_mat.set_shader_parameter("horizon", (sky_mat.get_shader_parameter("horizon") as Color).lerp(Color("e3f2f4"), 0.7 * day))
	env.fog_light_color = env.fog_light_color.lerp(Color("dcebee"), 0.6 * day)
	# Ohne diesen Schritt rechnet die einfache Grafik jedes Licht einzeln um und alles wird zu grell
	env.fog_light_energy = lerpf(1.0, 1.26, 1.0 - night) if Game.isle == "home" and Look.cartoon() else 1.0      # so hell wie der Himmel am Horizont
	env.adjustment_enabled = true
	var curve: Array = Array(tm) if Look.cartoon() else TM_OLD
	env.adjustment_saturation = float(curve[3])
	env.tonemap_mode = int(curve[0])
	env.tonemap_white = float(curve[1])
	env.tonemap_exposure = LIT.get(Game.isle, float(curve[2])) if Look.cartoon() else float(curve[2])
	if Fine.on():
		Fine.mood(self, night)
