extends SceneTree
## Backt alle Modelle nach res://assets/meshes. Aufruf: godot --headless -s tools/bake.gd

func _init() -> void:
	var t := Time.get_ticks_msec()
	var all := Models.all()
	var total := 0
	var only := Array(OS.get_cmdline_user_args())     # nur Modelle, deren Name so anfängt
	for name: String in all:
		if not only.is_empty() and not only.any(func(p: String) -> bool: return name.begins_with(p)):
			continue
		var k: MeshKit = all[name]
		if not (name.begins_with("world_cloud") or name.begins_with("held_") or name.begins_with("toss_") or name.begins_with("litter_") or name.begins_with("hat")):
			k.bake_ao(1.2 if k.v.size() > 1500 else 0.7, not name.begins_with("carousel_s") or name == "carousel_base")
		total += k.idx.size() / 3
		var err := ResourceSaver.save(k.commit_lods() if not (name.begins_with("guest") or name.begins_with("held_") or name.begins_with("hat")) else k.commit(), "res://assets/meshes/%s.res" % name, ResourceSaver.FLAG_COMPRESS)
		if err != OK:
			push_error("%s: %s" % [name, err])
		print("%-20s %6d Dreiecke" % [name, k.idx.size() / 3])
	for l in 4:
		ResourceSaver.save(Island.build_island(l), "res://assets/meshes/island%d.res" % l, ResourceSaver.FLAG_COMPRESS)
	print("gesamt %d Dreiecke in %d ms" % [total, Time.get_ticks_msec() - t])
	quit()
