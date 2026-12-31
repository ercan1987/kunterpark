extends SceneTree
## Misst alle Landschaftsmodelle aus und schreibt scripts/world/wild_size.gd: Fuß, Krone, Höhe und die Punkte, die den Boden berühren.
## Nach jeder Änderung an wild_*-Modellen: godot --headless -s tools/wildmass.gd

func _init() -> void:
	var out := PackedStringArray()
	var faces := PackedStringArray()
	var walls := PackedStringArray()
	var files := Array(DirAccess.get_files_at("res://assets/meshes")).filter(func(f: String) -> bool: return f.begins_with("wild_") or f in ["world_tree.res", "world_pine.res", "world_rock.res"])
	for f: String in files:
		var m: Mesh = load("res://assets/meshes/" + f)
		var arr := m.surface_get_arrays(0)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var box := m.get_aabb()
		var foot := 0.0
		var crown := 0.0
		var mid := 0.0
		var low := Rect2(0, 0, 0, 0)
		for p in v:
			var r := Vector2(p.x, p.z).length()
			crown = maxf(crown, r)
			if p.y < 0.8:
				foot = maxf(foot, r)
			if p.y < 2.5:
				mid = maxf(mid, r)
			if p.y < 1.6:
				low = low.expand(Vector2(p.x, p.z))
		var l := "\t\"%s\": [%s, %s, %s, %s, Rect2(%s, %s, %s, %s), %s]," % [f.get_basename(), snappedf(foot, 0.01), snappedf(crown, 0.01), snappedf(box.end.y, 0.01), _feet(v, arr[Mesh.ARRAY_INDEX]), snappedf(low.position.x, 0.1), snappedf(low.position.y, 0.1), snappedf(low.size.x, 0.1), snappedf(low.size.y, 0.1), snappedf(mid, 0.01)]
		out.push_back(l)
		if f.ends_with("_cliff.res"):
			var line := range(40).map(func(_i: int) -> float: return -999.0)
			for i in range(0, (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size(), 3):       # Dreiecke abtasten, nicht nur Ecken
				var a: Vector3 = v[arr[Mesh.ARRAY_INDEX][i]]
				var b: Vector3 = v[arr[Mesh.ARRAY_INDEX][i + 1]]
				var c: Vector3 = v[arr[Mesh.ARRAY_INDEX][i + 2]]
				for w: Vector3 in [Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(0.5, 0.5, 0), Vector3(0, 0.5, 0.5), Vector3(0.5, 0, 0.5), Vector3(0.33, 0.33, 0.34)]:
					var p := a * w.x + b * w.y + c * w.z
					var n := floori(p.x / 4.0) + 20
					if p.y < 7.0 and n >= 0 and n < 40:
						line[n] = maxf(line[n], p.z)
			walls.push_back("\t\"%s\": Rect2(%s, %s, %s, %s)," % [f.get_basename(), snappedf(box.position.x, 0.1), snappedf(box.position.z, 0.1), snappedf(box.size.x, 0.1), snappedf(box.size.z, 0.1)])
			faces.push_back("\t\"%s\": [%s]," % [f.get_basename(), ", ".join(line.map(func(q: float) -> String: return str(snappedf(q, 0.1))))])
	var t := "class_name WildSize\nextends RefCounted\n## Erzeugt von tools/wildmass.gd, nicht von Hand ändern.\n## Modell: [Halbmesser am Boden, Halbmesser gesamt, Höhe, Punkte, mit denen es auf dem Boden steht (x, y, z), Kasten bis 1,6 m Höhe, Halbmesser bis 2,5 m Höhe]\nconst T := {\n" + "\n".join(out) + "\n}\n## Felswände: Vorderkante am Boden, ein Wert je 4 m von x = -80 an\nconst FACE := {\n" + "\n".join(faces) + "\n}\n## Felswände: Grundfläche\nconst WALL := {\n" + "\n".join(walls) + "\n}\n"
	FileAccess.open("res://scripts/world/wild_size.gd", FileAccess.WRITE).store_string(t)
	print(files.size(), " Modelle")
	quit()


## Je zusammenhängendem Teil, das bis zum Boden reicht, sein tiefster Punkt. Höchstens acht, möglichst weit auseinander.
func _feet(v: PackedVector3Array, ix: PackedInt32Array) -> String:
	var par := range(v.size())
	var same := {}
	for i in v.size():
		var k := Vector3i((v[i] * 200.0).round())
		if same.has(k):
			par[_root(par, i)] = _root(par, same[k])
		else:
			same[k] = i
	for i in range(0, ix.size(), 3):
		var a := _root(par, ix[i])
		par[_root(par, ix[i + 1])] = a
		par[_root(par, ix[i + 2])] = a
	var part := {}
	for i in v.size():
		(part.get_or_add(_root(par, i), []) as Array).push_back(v[i])
	var low: Array[Vector3] = []
	for k: int in part:
		var l: Array = part[k]
		var y := INF
		for p: Vector3 in l:
			y = minf(y, p.y)
		if y > 0.3 or l.size() < 6:
			continue
		var mid := Vector3.ZERO
		var n := 0
		var wide: Array[Vector3] = []
		for p: Vector3 in l:
			if p.y < y + 0.12:
				mid += p
				n += 1
				wide.push_back(p)
		mid /= n
		# ein breiter Sockel zählt mit seinem Rand, ein Bein nur mit der Mitte
		var far := 0.0
		for p in wide:
			far = maxf(far, Vector2(p.x - mid.x, p.z - mid.z).length())
		if far < 0.7:
			low.push_back(Vector3(mid.x, y, mid.z))
		else:
			for a in 6:
				var d := Vector2.from_angle(TAU * a / 6.0)
				var best := wide[0]
				for p in wide:
					if Vector2(p.x, p.z).dot(d) > Vector2(best.x, best.z).dot(d):
						best = p
				low.push_back(best)
	if low.is_empty():
		return "[]"
	var pick: Array[Vector3] = [low[0]]
	for p in low:
		if Vector2(p.x, p.z).length() > Vector2(pick[0].x, pick[0].z).length():
			pick[0] = p
	while pick.size() < mini(8, low.size()):
		var best := low[0]
		var bd := -1.0
		for p in low:
			var d := INF
			for q in pick:
				d = minf(d, Vector2(p.x - q.x, p.z - q.z).length())
			if d > bd:
				bd = d
				best = p
		if bd < 0.25:
			break
		pick.push_back(best)
	return "[" + ", ".join(pick.map(func(p: Vector3) -> String: return "Vector3(%s, %s, %s)" % [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)])) + "]"


func _root(par: Array, i: int) -> int:
	while par[i] != i:
		par[i] = par[par[i]]
		i = par[i]
	return i
