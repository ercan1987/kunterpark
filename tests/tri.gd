extends SceneTree
func _init() -> void:
	for a: String in OS.get_cmdline_user_args():
		for f in DirAccess.get_files_at("res://assets/meshes"):
			if f.begins_with(a) and f.ends_with(".res"):
				var m: ArrayMesh = load("res://assets/meshes/" + f)
				print(f, " ", m.surface_get_array_index_len(0) / 3)
	quit()
