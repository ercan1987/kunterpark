extends SceneTree
## Tiere und Figuren tragen Fell, Schuppen oder Pinselstrich statt Brettern und Ziegeln. Gefunden werden sie an ihren Augen (UV.y = -0.01):
## Welche Farbe rund um ein Augenpaar vorherrscht, ist die Haut, und alles in dieser Farbe ringsum gehört dazu.
## godot --headless -s tools/tiere.gd -- [probe] [Namensanfang]        Nach dem Backen neuer Modelle, einmal genügt.
const FUR := ["bear", "sheep", "unicorn", "horse", "bunny", "swan", "husky", "cat", "dog", "owl", "camel", "panda", "affen", "monkey", "teddy", "gull", "pegasus", "foal", "calf", "mama", "leopard",
	"lion", "mouse", "fleder", "bat", "ant", "renner", "springer", "horns", "beast", "duck", "snail", "ghost", "booers", "snow"]
const SKIP := ["grow_", "room_", "game_", "shop_", "seller_", "desk_", "hotel_", "fun_", "world_gate", "wild_", "deco_tree", "world_tree", "deco_hedge", "travel_", "toss_", "held_", "mark_", "cups_", "slide_", "ferris_"]

func _init() -> void:
	var arg := Array(OS.get_cmdline_user_args())
	var dry := "probe" in arg
	arg.erase("probe")
	var n := 0
	var size := 0
	for f in DirAccess.get_files_at("res://assets/meshes"):
		if not f.ends_with(".res") or "__alt" in f or SKIP.any(func(s: String) -> bool: return f.begins_with(s)) or not arg.is_empty() and not f.begins_with(arg[0]):
			continue
		var m := load("res://assets/meshes/" + f) as Mesh
		if not m:
			continue
		var a: Array = m.surface_get_arrays(0)
		if a[Mesh.ARRAY_TEX_UV] == null or a[Mesh.ARRAY_COLOR] == null:
			continue
		var did := _fit(f, a)
		if did == "":
			continue
		n += 1
		size += FileAccess.get_file_as_bytes("res://assets/meshes/" + f).size()
		print(f.trim_suffix(".res"), " ", did)
		if not dry:
			ResourceSaver.save(MeshKit.pack(a, true), "res://assets/meshes/" + f)
	print("%d Modelle, %.1f MB" % [n, size / 1e6])
	quit()


func _fit(f: String, a: Array) -> String:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var eyes: Array[AABB] = []
	for i in u.size():
		if u[i].y > -0.004 or u[i].y < -0.5:
			continue
		var hit := false
		for k in eyes.size():
			if eyes[k].grow(maxf(0.03, eyes[k].get_longest_axis_size() * 0.25)).has_point(v[i]):
				eyes[k] = eyes[k].expand(v[i])
				hit = true
				break
		if not hit:
			eyes.push_back(AABB(v[i], Vector3.ZERO))
	if eyes.is_empty():
		return ""
	var out := {}
	var furry := FUR.any(func(s: String) -> bool: return s in f)
	for e in eyes:
		var r := e.get_longest_axis_size()
		if r < 0.02:
			continue
		var mid := e.get_center()
		var votes := {}
		for i in u.size():
			if absf(u[i].y) < 0.003 and v[i].distance_to(mid) < r * 2.6:
				var q := _bin(c[i])
				votes[q] = int(votes.get(q, 0)) + 1
		var skin := -1
		for q: int in votes:
			if skin < 0 or votes[q] > votes[skin]:
				skin = q
		if skin < 0:
			continue
		var to := _coat(f, Color(((skin >> 8) & 15) / 15.0, ((skin >> 4) & 15) / 15.0, (skin & 15) / 15.0))
		if to < 0:
			continue
		for i in u.size():
			if absf(u[i].y) < 0.003 and (_near(_bin(c[i]), skin) or furry and c[i].h > 0.01 and c[i].h < 0.13 and c[i].s > 0.25 and c[i].v < 0.8) and v[i].distance_to(mid) < r * 16.0:
				u[i].y = -2.0 - to
				out[to] = true
	a[Mesh.ARRAY_TEX_UV] = u
	return ",".join(out.keys().map(func(x: int) -> String: return str(x)))


func _bin(c: Color) -> int:
	return roundi(c.r * 15) << 8 | roundi(c.g * 15) << 4 | roundi(c.b * 15)


func _near(p: int, q: int) -> bool:
	return absi((p >> 8) - (q >> 8)) < 3 and absi((p >> 4 & 15) - (q >> 4 & 15)) < 3 and absi((p & 15) - (q & 15)) < 3


func _coat(f: String, c: Color) -> int:
	var fur := FUR.any(func(s: String) -> bool: return s in f)
	if c.s < 0.17:
		return 14 if fur else 12
	if c.h < 0.145 and c.h > 0.03 and (c.v < 0.82 or c.s < 0.4) or c.h > 0.085 and c.h < 0.18:
		return 14                                  # braun, sandfarben, entengelb: Fell und Federn
	if c.h > 0.18 and c.h < 0.43:
		return 7                                   # grün: Schuppen
	if c.h > 0.70 and c.h < 0.86 and c.v < 0.5:
		return 14
	return 14 if fur else -1
