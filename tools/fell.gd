extends SceneTree
## Tiere bekommen Fell (Löckchen) statt der geratenen Muster. Trägt das Muster fest in die gebackenen Modelle ein:
## UV.y = -(2 + Muster). godot --headless -s tools/fell.gd -- carousel_s giraffe …
func _init() -> void:
	for f in DirAccess.get_files_at("res://assets/meshes"):
		if not f.ends_with(".res") or not Array(OS.get_cmdline_user_args()).any(func(p: String) -> bool: return f.begins_with(p)):
			continue
		var a: Array = (load("res://assets/meshes/" + f) as Mesh).surface_get_arrays(0)
		var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
		var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
		for i in u.size():
			var k := c[i]
			if absf(u[i].y) < 0.01 and k.h < 0.20 and k.s > 0.25:
				u[i].y = -16.0
		a[Mesh.ARRAY_TEX_UV] = u
		ResourceSaver.save(MeshKit.pack(a, true), "res://assets/meshes/" + f)
		print(f)
	quit()
