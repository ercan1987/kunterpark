extends SceneTree
## Backt nur die Bäume der neuen Grafik (scripts/gfx/models_laub.gd). godot --headless -s tools/laub.gd
func _init() -> void:
	var o := {}
	ModelsLaub.add(o)
	for n: String in o:
		var k: MeshKit = o[n]
		ResourceSaver.save(k.commit(true), "res://assets/meshes/%s.res" % n)
		print(n, " ", k.idx.size() / 3, " Dreiecke, hoch ", k.commit().get_aabb())
	quit()
