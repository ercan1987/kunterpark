extends Node3D
## Macht die Bilder fürs Baumenü. Aufruf: xvfb-run godot --rendering-driver opengl3 --path . res://tools/thumbs.tscn

func _ready() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(384, 384)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_8X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0, 0, 0, 0)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("d5e2fa")
	env.environment.ambient_light_energy = 0.08
	vp.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-34, 34, 0)
	sun.light_color = Color("fff0dc")
	sun.light_energy = 0.54
	sun.shadow_enabled = true
	vp.add_child(sun)
	var cam := Camera3D.new()
	cam.fov = 28
	vp.add_child(cam)
	Catalog.land = OS.get_environment("LAND")   # LAND=desert: dieselben Dinge im Kleid des Landes, Bild heißt <id>__desert
	var tail := "" if Catalog.land == "" else "__" + Catalog.land
	var pk := Park.new()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/toy.gdshader")
	var ids := Catalog.ITEMS.keys() + Catalog.THINGS.keys().map(func(k: String) -> String: return "thing_" + k) + ["out_road1", "out_road2", "out_road3", "out_park1", "out_park2", "out_park3", "out_bus1", "out_bus2", "out_bus3", "out_harbor1", "out_harbor2", "out_harbor3", "out_hangar1", "out_hangar2", "out_hangar3", "out_station1", "out_station2", "out_station3"] + ["pet_egg", "pet_dog", "pet_cat", "pet_dragon", "pet_penguin"] + ModelsFair.RACERS.values() + range(50).map(func(n: int) -> String: return "pal_%02d" % n) + Rares.LIST.keys().map(func(k: String) -> String: return "rare_" + k)
	var only := Array(OS.get_cmdline_user_args())
	for id: String in ids:
		if id in ["land", "thing_balloon"] or not only.is_empty() and not only.any(func(p: String) -> bool: return id.begins_with(p)):
			continue
		if OS.has_environment("NURDA") and not FileAccess.file_exists("res://assets/thumbs/%s.png" % (id + tail)):      # nur Bilder auffrischen, die es schon gibt
			continue
		var small := id.begins_with("thing_")          # Kleinkram: Muster sind dort viel zu grob, Weiß darf nicht ausbrennen
		RenderingServer.global_shader_parameter_set("muster", 0.30 if small else 1.0)
		sun.light_energy = 0.27 if id in ["thing_hat7", "thing_hat9", "thing_hat0", "thing_horse"] else 0.40 if small else 0.54
		env.environment.ambient_light_energy = 0.03 if small else 0.08
		env.environment.tonemap_exposure = 0.70 if sun.light_energy < 0.3 else 1.0
		var n := Node3D.new()
		vp.add_child(n)
		var box := AABB()
		var d: Dictionary = Catalog.ITEMS.get(id, {"cat": "out" if id.begins_with("out_") else "thing" if id.begins_with("thing_") else "rare" if id.begins_with("rare_") else "pal"})
		match d.cat:
			"ride":
				var r := Park.make(id) as Ride
				r.setup(pk, id, Vector2i(18, 18), 0)
				n.add_child(r)
				r.position = Vector3.ZERO
				if id == "frog":
					(r as FrogTower)._car.position.y = 5.0
				if id == "whale":
					(r as WhaleSwing)._swing.rotation.z = 0.35
				if d.has("style"):
					(r as Coaster).points = [{"p": Vector3(8, 7 if id != "mono" else 4, -6), "loop": false}, {"p": Vector3(1, 1.4 if id == "coaster" else 3.4, -9), "loop": id == "coaster"}, {"p": Vector3(-8, 5, -8), "loop": false}]
					(r as Coaster).rebuild()
					(r as Coaster).s = 13.0
					(r as Coaster)._place_train()
				if r.get_script().resource_path.get_file().get_basename() in ["path_ride", "kit_ride", "sled_ride", "octo_ride", "disco_ride", "balloon_ride", "bee_ride", "space_ride", "panda_ride", "prop_ride", "volcano_ride", "giraffe_ride", "pizza_ride", "bus_ride"]:
					var stop: float = {"flume": 13.0, "mouse": 9.0, "space": 10.0, "panda": 3.75, "volcano": 3.4, "pizza": 5.4, "rollpizza": 5.4, "bus": 5.2, "giraffe": 5.0, "prop": 5.2}.get(id, 6.0)
					r._start()
					r.set("_boomed", true)
					while r.run_t < stop:
						r.run_t += 0.05
						r._run(0.05)
				if r is StageRide:
					r._start()
					r.run_t = 6.0
					r._run(0.05)
				box = AABB(Vector3(-d.w, 0, -d.d), Vector3(d.w * 2, d.h * 0.92, d.d * 2))
				if d.has("style"):
					box = AABB(Vector3(-8, 0, -10), Vector3(16, 8, 13))
			"rare":
				var ra: Array = Rares.LIST[id.trim_prefix("rare_")]
				var cm := ShaderMaterial.new()
				cm.shader = load("res://shaders/crowd.gdshader")
				for part: Array in [["guest_body", Color(ra[3])], ["guest_hair7", Color("6b4630")], ["hat%d" % ra[2], Color.WHITE]]:
					if part[0] == "guest_hair7" and ra[2] in [13, 14, 16, 17, 19, 20]:
						continue
					var mm := MultiMesh.new()
					mm.transform_format = MultiMesh.TRANSFORM_3D
					mm.use_colors = true
					mm.use_custom_data = true
					mm.mesh = Catalog.mesh(part[0])
					mm.instance_count = 1
					mm.set_instance_transform(0, Transform3D.IDENTITY)
					mm.set_instance_color(0, part[1])
					mm.set_instance_custom_data(0, Color(2.0 + float(absi(id.hash()) % 97) / 97.0, 9, 0.15, 0.4))
					var mi := MultiMeshInstance3D.new()
					mi.multimesh = mm
					mi.material_override = cm
					n.add_child(mi)
				box = AABB(Vector3(-0.45, 0.30, -0.3), Vector3(0.90, 1.24 if id != "rare_zimt" else 1.42, 0.6))
			"crew":
				var ch := Park.make(id)
				ch.setup(pk, id, Vector2i(18, 18), 0)
				n.add_child(ch)
				ch.position = Vector3.ZERO
				box = AABB(Vector3(-3, 0, -3), Vector3(6, d.h, 6))
			"out":
				var add := func(m: String, at: Vector3, yaw := 0.0) -> void:
					var q := MeshInstance3D.new()
					q.mesh = Catalog.mesh(m)
					q.material_override = mat
					q.position = at
					q.rotation.y = yaw
					n.add_child(q)
				if id.begins_with("out_road"):
					for k in 3:
						add.call("travel_road" if id == "out_road1" else id, Vector3(k * 4.0 - 4.0, 0, 0))
					add.call("out_car0", Vector3(-2, 0.1, 0.9), PI * 0.5)
					add.call("out_car1", Vector3(2, 0.1, -0.9), -PI * 0.5)
					box = AABB(Vector3(-5.2, 0, -2.4), Vector3(10.4, 2.0, 4.8))
				else:
					add.call(id, Vector3.ZERO)
					match id.left(-1):
						"out_park":
							for k in 5:
								add.call("out_car%d" % (k % 3), Vector3([-2.75, 2.75][k % 2], 0.11, 2.7 - 1.35 * k), PI * 0.5 * [1, -1][k % 2])
						"out_bus": add.call("travel_bus_car", Vector3(0, 0.1, 5.0))
						"out_harbor": add.call(["out_sail", "world_ferry", "world_ship"][int(id.right(1)) - 1], Vector3([-0.9, -2.8, -3.6][int(id.right(1)) - 1], 0, [8.0, 10.0, 12.0][int(id.right(1)) - 1]), PI if id.ends_with("1") else PI * 0.5)
						"out_hangar": add.call("out_plane", Vector3(0, 0.1, 6.2))
						"out_station": add.call("travel_train_car", Vector3(-1.25, 1.07, 0.4), PI * 0.5)
					box = AABB(Vector3(-4.2, 0, -3), Vector3(8.4, {"1": 3.0, "2": 4.6, "3": 6.4}[id.right(1)], 9.5))
			"lab":
				var lb := Park.make(id) as Lab
				lb.setup(pk, id, Vector2i(18, 18), 0)
				n.add_child(lb)
				lb.position = Vector3.ZERO
				box = AABB(Vector3(-3, 0, -3), Vector3(6, d.h, 6))
			"deco" when d.has("mark"):
				var lm := Park.make(id) as Landmark
				lm.setup(pk, id, Vector2i(18, 18), 0)
				n.add_child(lm)
				lm.position = Vector3.ZERO
				box = AABB(Vector3(-3, 0, -3), Vector3(6, d.h, 6))
			_:
				var m := MeshInstance3D.new()
				var file: String = {"travel_bus": "travel_bus_car", "travel_train": "travel_train_car", "travel_ship": "world_ship", "travel_zeppelin": "zeppelin"}.get(id, id)
				var th := id.trim_prefix("thing_")
				m.mesh = Catalog.mesh((th if th.begins_with("hat") else "toss_" + th) if d.cat == "thing" else file if d.cat == "hotel" else {"shop": "shop_", "game": "", "deco": "deco_", "staff": "staff_", "pal": ""}[d.cat] + id)
				if id.trim_prefix("thing_") in ["donut", "donut1"]:      # Guss zur Kamera
					m.rotation.y = PI
				if id == "travel_bus":
					m.rotation.y = PI * 0.5
				if id == "toilet":
					for i in 2:
						var door := MeshInstance3D.new()
						door.mesh = Catalog.mesh("toilet_door%d" % i)
						door.material_override = mat
						door.position = Vector3([-0.72, 0.72][i], 0.1, 0.72)
						m.add_child(door)
				m.material_override = mat
				if d.cat == "staff":
					var sm := ShaderMaterial.new()
					sm.shader = load("res://shaders/crowd.gdshader")
					sm.set_shader_parameter("shirt", Staff.SHIRT[id])
					var sm2 := MultiMesh.new()      # nur so kennt die Figur ihre Laune
					sm2.transform_format = MultiMesh.TRANSFORM_3D
					sm2.use_colors = true
					sm2.use_custom_data = true
					sm2.mesh = m.mesh
					sm2.instance_count = 1
					sm2.set_instance_transform(0, Transform3D.IDENTITY)
					sm2.set_instance_color(0, Color.WHITE)
					sm2.set_instance_custom_data(0, Color(2.31, 0, 0.12, 0.1))
					var mi2 := MultiMeshInstance3D.new()
					mi2.multimesh = sm2
					mi2.material_override = sm
					n.add_child(mi2)
				else:
					n.add_child(m)
				box = m.mesh.get_aabb()
		var dir := Vector3(0.55, 0.5, 1.0).normalized() if d.cat not in ["staff", "pal", "thing", "rare"] else Vector3(0.25, 0.12, 1.0).normalized()
		if id.begins_with("race_"):
			dir = Vector3(0.12, 0.16, 1.0).normalized()
		var c := box.get_center()
		var rad := box.size.length() * 0.5 * (0.86 if d.cat != "pal" else 0.8)
		cam.look_at_from_position(c + dir * rad / sin(deg_to_rad(14.0)), c)
		for i in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := vp.get_texture().get_image()
		img.resize(256, 256, Image.INTERPOLATE_LANCZOS)
		img.save_png("res://assets/thumbs/%s.png" % (id + tail))
		n.queue_free()
		await get_tree().process_frame
	pk.free()
	get_tree().quit()
