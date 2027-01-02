extends SceneTree
## Landschaft, die auf links gedreht ist (Flächen und Licht zeigen nach innen), richtig herum drehen, Stück für Stück.
## godot --headless -s tools/innen.gd -- [PROBE] [Namensanfang…]      PROBE: nur melden. Nach tools/bake.gd für wild_… noch einmal laufen lassen.

func _init() -> void:
	var a := Array(OS.get_cmdline_user_args())
	var probe := "PROBE" in a
	a.erase("PROBE")
	if a.is_empty(): a = ["wild_"]
	for f in DirAccess.get_files_at("res://assets/meshes"):
		if f.ends_with(".res") and not "grass" in f and a.any(func(p: String) -> bool: return f.begins_with(p)):
			_turn(f, probe)
	quit()


func _turn(f: String, probe: bool) -> void:
	var m := load("res://assets/meshes/" + f) as Mesh
	var s: Array = m.surface_get_arrays(0)
	var v: PackedVector3Array = s[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = s[Mesh.ARRAY_NORMAL]
	var ix: PackedInt32Array = s[Mesh.ARRAY_INDEX]
	var up := PackedInt32Array()
	var at := {}
	for i in v.size():
		var k := Vector3i((v[i] * 500.0).round())
		if not at.has(k): at[k] = i
		up.push_back(at[k])
	var root := func(i: int) -> int:
		while up[i] != i:
			up[i] = up[up[i]]
			i = up[i]
		return i
	for t in range(0, ix.size(), 3):
		var r: int = root.call(ix[t])
		for j in [1, 2]:
			var q: int = root.call(ix[t + j])
			if q != r: up[q] = r
	var parts := {}
	for t in range(0, ix.size(), 3):
		var r: int = root.call(ix[t])
		if not parts.has(r): parts[r] = []
		parts[r].push_back(t)
	var turned := 0
	var share := 0.0
	var whole := 0.0
	var flip := {}
	for r: int in parts:
		var mid := Vector3.ZERO
		for t: int in parts[r]: mid += v[ix[t]] + v[ix[t + 1]] + v[ix[t + 2]]
		mid /= parts[r].size() * 3.0
		var vol := 0.0
		var area := 0.0
		for t: int in parts[r]:
			var p := v[ix[t]] - mid
			var q := v[ix[t + 1]] - mid
			var w := v[ix[t + 2]] - mid
			var c := (q - p).cross(w - p) * 0.5
			var o := n[ix[t]] + n[ix[t + 1]] + n[ix[t + 2]]
			area += c.length()
			vol += c.length() * (o.normalized().dot((p + q + w) / 3.0)) / 3.0       # wohin das Licht zeigt, zählt
		whole += area
		if vol / maxf(1e-6, pow(area, 1.5)) < -0.012:
			turned += 1
			share += area
			for t: int in parts[r]:
				for j in 3: flip[ix[t + j]] = true
				var h := ix[t + 1]
				ix[t + 1] = ix[t + 2]
				ix[t + 2] = h
	if turned == 0: return
	print("%-32s %3d von %3d Stücken, %3d %% der Fläche" % [f, turned, parts.size(), int(100.0 * share / whole)])
	if probe: return
	for i: int in flip: n[i] = -n[i]
	s[Mesh.ARRAY_NORMAL] = n
	s[Mesh.ARRAY_INDEX] = ix
	ResourceSaver.save(MeshKit.pack(s, true), "res://assets/meshes/" + f)
