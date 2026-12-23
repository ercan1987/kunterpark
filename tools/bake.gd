extends SceneTree
## Backt alle Modelle nach res://assets/meshes. Aufruf: godot --headless -s tools/bake.gd

func _init() -> void:
	var t := Time.get_ticks_msec()
	var all := Models.all()
	var total := 0
	for name: String in all:
		var k: MeshKit = all[name]
		if not (name.begins_with("world_cloud") or name.begins_with("held_") or name.begins_with("hat")):
			k.bake_ao(1.2 if k.v.size() > 1500 else 0.7, not name.begins_with("carousel_s") or name == "carousel_base")
		total += k.idx.size() / 3
		var err := ResourceSaver.save(k.commit_lods() if not (name.begins_with("guest") or name.begins_with("held_") or name.begins_with("hat")) else k.commit(), "res://assets/meshes/%s.res" % name, ResourceSaver.FLAG_COMPRESS)
		if err != OK:
			push_error("%s: %s" % [name, err])
		print("%-20s %6d Dreiecke" % [name, k.idx.size() / 3])
	ResourceSaver.save(Island.build_island(), "res://assets/meshes/island.res", ResourceSaver.FLAG_COMPRESS)
	print("gesamt %d Dreiecke in %d ms" % [total, Time.get_ticks_msec() - t])
	quit()
