extends SceneTree
## Jedes Land hat ein eigenes Paket, das erst bei der Reise dorthin geladen wird (scripts/core/lands.gd).
## godot --headless -s tools/lands.gd -- filter          trägt in export_presets.cfg ein, was nicht ins Hauptpaket kommt
## godot --headless -s tools/lands.gd -- pack <Ordner>   schreibt land_<name>.pck
## Ins Landespaket gehören: alles mit „__<land>“, die Modelle der eigenen Bahnen und die Bilder ihrer Zimmer.

const BOTH := ["fen_zzz"]          ## braucht auch ein anderes Land, bleibt im Hauptpaket
static var OWN := {"desert": [[ModelsDesert, ModelsDesert2], "room_n_"], "snow": [[ModelsSnow, ModelsSnow2], "room_i_"], "jungle": [[ModelsJungle, ModelsJungle2], "room_j_"], "cloud": [[ModelsCloud, ModelsCloud2], "room_w_"], "deep": [[ModelsDeep, ModelsDeep2], "room_u_"], "dino": [[ModelsDino, ModelsDino2], "room_k_"], "spuk": [[ModelsSpuk, ModelsSpuk2], "room_h_"], "xmas": [[ModelsXmas, ModelsXmas2], "room_x_"]}


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var all := {}
	for land: String in OWN:
		all[land] = _files(land)
	for d in DirAccess.get_directories_at("res://assets/musik"):        # die Lieder je Land kommen im Hintergrund nach
		all["musik_" + d] = Array(DirAccess.get_files_at("res://assets/musik/" + d)).filter(func(f: String) -> bool: return f.ends_with(".ogg")).map(func(f: String) -> String: return "assets/musik/%s/%s" % [d, f])
	if a[0] == "filter":
		var out := PackedStringArray(["tests/*", "tools/*", "web/*", "docs/*", "build/*", "scripts/gfx/models.gd.uid", "assets/voice_*/????????????.ogg"])      # fremde Stimmen: im Browser nur die Ausrufe (ruf_…)
		for land: String in all:
			for f: String in all[land]:
				out.push_back(f)
		var s := FileAccess.get_file_as_string("res://export_presets.cfg").split("\n")
		for i in s.size():
			if s[i].begins_with("exclude_filter="):        # nur das erste, der Browser. Windows und Mac bringen alles mit
				s[i] = "exclude_filter=\"%s\"" % ",".join(out)
				break
		FileAccess.open("res://export_presets.cfg", FileAccess.WRITE).store_string("\n".join(s))
	else:
		for land: String in all:
			var p := PCKPacker.new()
			p.pck_start("%s/land_%s.pck" % [a[1], land])
			for f: String in all[land]:
				if not f.ends_with(".png") and not f.ends_with(".ogg"):
					p.add_file("res://" + f, "res://" + f)
				else:                      # Bilder und Lieder: Beschreibung und die umgewandelte Fassung
					p.add_file("res://" + f + ".import", "res://" + f + ".import")
					var c := ConfigFile.new()
					c.load("res://" + f + ".import")
					var real: String = c.get_value("remap", "path")
					p.add_file(real, real)
			p.flush()
			print(land, " ", all[land].size(), " Dateien")
	quit()


func _files(land: String) -> Array:
	var o := {}
	for c: Variant in OWN[land][0]:
		c.add(o)
	for id: String in CoasterTypes.T:            # Bahnhöfe und Wagen der Achterbahnen dieses Landes
		if CoasterTypes.T[id].land == land:
			for part: String in ["station", "head", "car0", "car1", "top", "wing"]:
				o[id + "_" + part] = true
			o["grow_%s_2" % id] = true
			o["grow_%s_3" % id] = true
	var l := []
	for f in DirAccess.get_files_at("res://assets/meshes"):
		if f.ends_with(".res") and (f.ends_with("__%s.res" % land) or f.begins_with("wild_%s_" % land) or o.has(f.get_basename()) and not f.get_basename() in BOTH):
			l.push_back("assets/meshes/" + f)
	for f in DirAccess.get_files_at("res://assets/thumbs"):
		if f.ends_with(".png") and (f.ends_with("__%s.png" % land) or f.begins_with(OWN[land][1])):
			l.push_back("assets/thumbs/" + f)
	return l
