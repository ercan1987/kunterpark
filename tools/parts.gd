extends SceneTree
## Schreibt je Modell auf, wo Punkte, Farben und Dreiecke liegen. tools/pack.py packt sie damit viel kleiner.
## Aufruf: godot --headless -s tools/parts.gd -- <Zieldatei>

func _initialize() -> void:
	var o := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	for f in DirAccess.get_files_at("res://assets/meshes"):
		if not f.ends_with(".res"):
			continue
		var m: ArrayMesh = load("res://assets/meshes/" + f)
		for s in m.get_surface_count():
			var d := RenderingServer.mesh_get_surface(m.get_rid(), s)
			var n: int = d.vertex_count
			var v: PackedByteArray = d.vertex_data
			var step := v.size() / n
			var pos := step - 4 if step > 8 else step
			var small := int(d.format) & Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES != 0
			# Art, Schritt in Bytes, Bytes: w = 16-Bit-Zahlen, b = einzelne Bytes
			_put(o, f, "w" if small else "b", pos, v.slice(0, pos * n))
			if step > pos:
				_put(o, f, "w", 4, v.slice(pos * n))
			var a: PackedByteArray = d.get("attribute_data", PackedByteArray())
			if a.size() > 0:
				_put(o, f, "b", a.size() / n, a)
			for i: PackedByteArray in [d.index_data] + d.get("lods", []).map(func(l: Dictionary) -> PackedByteArray: return l.index_data):
				_put(o, f, "w", 2 if n < 65536 else 4, i)
	o.close()
	quit()


func _put(o: FileAccess, f: String, kind: String, step: int, b: PackedByteArray) -> void:
	o.store_line("%s %s %d %d" % [f, kind, step, b.size()])
	o.store_buffer(b)
