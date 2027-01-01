class_name Tall
extends RefCounted
## Attraktionen höher bauen: doppelt und dreifach. Der Schaft in der Mitte wird gestreckt, kleine Zierteile daran (Fenster, Ringe, Flecken)
## wiederholen sich, statt in die Länge gezogen zu werden. Jede Bahn rechnet selbst mit `high` (Meter, die dazukommen).
## mesh: dieses Modell wird gestreckt, zwischen from und to. r: nur was so nah an der Mitte liegt. step: Meter je Stufe. copy: Zierteile wiederholen statt verteilen.

const T := {
	"frog": {"mesh": "frog_base", "from": 1.4, "to": 9.6, "step": 10.8, "copy": true, "r": 1.5},
	"giraffe": {"mesh": "giraffe_neck", "from": 0.8, "to": 9.9, "step": 10.6, "copy": true, "r": 9.0},
	"hattower": {"mesh": "hattower_base", "from": 1.3, "to": 5.6, "step": 9.6, "copy": true, "r": 2.3},
	"nutcracker": {"mesh": "nutcracker_base", "from": 2.9, "to": 5.4, "step": 9.0, "copy": false, "r": 1.7},
	"moonlift": {"mesh": "moonlift_base", "from": 1.0, "to": 4.9, "step": 9.0, "copy": true, "r": 9.0},
	"treetop": {"mesh": "treetop_base", "from": 1.0, "to": 5.7, "step": 9.4, "copy": true, "r": 3.2},
	"snowtower": {"mesh": "snowtower_base", "from": 0.9, "to": 4.3, "step": 7.6, "copy": true, "r": 1.9},
	"balloons": {"mesh": "balloons_base", "from": 0.9, "to": 5.9, "step": 8.6, "copy": true, "r": 1.2},
	"medusa": {"mesh": "medusa_base", "from": 1.2, "to": 3.6, "step": 7.6, "copy": true, "r": 1.7},
	"ferris": {"mesh": "ferris_base", "from": 0.5, "to": 5.6, "step": 3.9, "copy": true, "r": 9.0},
}
const COST := [0.0, 1.5, 3.0]                ## mal Kaufpreis: auf doppelte und auf dreifache Höhe
const NAMES := ["Doppelt so hoch", "Dreimal so hoch"]


static func fits(id: String) -> bool:
	return T.has(id)


static func cost(r: Ride) -> int:
	return int(snappedf(float(r.def.cost) * float(COST[mini(r.tall, 2)]), 50))


static var _made := {}

## Gestrecktes Modell. Teile, die ganz im Schaft liegen und klein sind, kommen mehrfach vor.
static func mesh(src: Mesh, from: float, to: float, high: float, copy: bool, near: float) -> Mesh:
	var key := "%d %.1f" % [src.get_instance_id(), high]
	if _made.has(key):
		return _made[key]
	var a := src.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var grow := (to - from + high) / (to - from)
	# zusammenhängende Teile: Punkte am selben Ort gehören zusammen
	var root := PackedInt32Array()
	root.resize(v.size())
	var at := {}
	for i in v.size():
		var k := Vector3i((v[i] * 200.0).round())
		root[i] = at.get(k, i)
		if root[i] == i:
			at[k] = i
	var top := func(i: int) -> int:
		while root[i] != i:
			root[i] = root[root[i]]
			i = root[i]
		return i
	for t in range(0, ix.size(), 3):
		var r0: int = top.call(ix[t])
		for e in [1, 2]:
			var r1: int = top.call(ix[t + e])
			if r1 != r0:
				root[r1] = r0
	var lo := {}
	var hi := {}
	for i in v.size():
		var r: int = top.call(i)
		root[i] = r
		lo[r] = minf(lo.get(r, INF), v[i].y)
		hi[r] = maxf(hi.get(r, -INF), v[i].y)
	var far := {}                              # Zaun, Tannen und Laternen rundherum bleiben, wie sie sind
	var wide := {}
	for i in v.size():
		wide[root[i]] = minf(wide.get(root[i], INF), Vector2(v[i].x, v[i].z + (1.0 if near < 9.0 else 0.0)).length())
	for r: int in wide:
		if wide[r] > near and lo[r] < to - 0.4:
			far[r] = true
	var small := {}
	for r: int in lo:
		if not far.has(r) and lo[r] > from - 0.05 and hi[r] < to + 0.05 and hi[r] - lo[r] < (to - from) * 0.45:
			small[r] = true
	var times := 1 + ceili(high / (to - from)) if copy else 1
	var o: Array = []
	o.resize(Mesh.ARRAY_MAX)
	for s: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV]:
		if a[s] != null:
			o[s] = a[s].duplicate()
	var ni := ix.duplicate()
	for i in v.size():
		var p := v[i]
		var r := root[i]
		if far.has(r):
			continue
		if small.has(r):
			if not copy:
				var mid := (float(lo[r]) + float(hi[r])) * 0.5
				p.y += (mid - from) * (grow - 1.0)
		elif p.y >= to:
			p.y += high
		elif p.y > from:
			p.y = from + (p.y - from) * grow
			o[Mesh.ARRAY_NORMAL][i] = Vector3(n[i].x, n[i].y / grow, n[i].z).normalized()
		o[Mesh.ARRAY_VERTEX][i] = p
	if times > 1:
		var new_at := {}
		for k in range(1, times):
			var up := Vector3.UP * high * k / (times - 1)
			new_at.clear()
			for t in range(0, ix.size(), 3):
				if not small.has(root[ix[t]]):
					continue
				for e in 3:
					var i := ix[t + e]
					if not new_at.has(i):
						new_at[i] = o[Mesh.ARRAY_VERTEX].size()
						o[Mesh.ARRAY_VERTEX].push_back(v[i] + up)
						for s: int in [Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV]:
							if a[s] != null:
								o[s].push_back(a[s][i])
					ni.push_back(new_at[i])
	o[Mesh.ARRAY_INDEX] = ni
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o)
	_made[key] = m
	return m


## Passt das höhere Riesenrad? Es ist breiter als seine Felder, unten daneben darf nichts stehen. Leer heißt ja.
static func blocked(r: Ride, tall: int) -> String:
	if Clearance.under(r.park, r.id, r.position, r.rotation.y, tall, r):
		return "Darüber fährt schon eine Bahn. Bau sie zuerst höher oder woanders entlang."
	if r.id != "ferris":
		return ""
	for c: Vector2i in wheel_cells(r, tall):
		if not Park.inside(c):
			return "Das größere Rad ragt über den Zaun. Dafür ist hier zu wenig Platz."
		var b := r.park.building_at(c)
		if b != null and not Park.wild(b) or r.park.is_path(c) or r.park.low.has(c) and not is_same(r.park.low[c], r):
			return "Links und rechts neben dem Rad muss die Wiese frei sein."
	return ""


## Felder, über denen das große Rad tiefer als drei Meter hängt.
static func wheel_cells(r: Ride, tall: int) -> Array[Vector2i]:
	var o: Array[Vector2i] = []
	if tall < 2:
		return o
	var big := FerrisWheel.radius(tall)
	var own := r.cells()
	var x := float(r.def.w)
	while x < big:
		if big + 2.1 - sqrt(big * big - x * x) - 2.2 < 3.0:
			for s: float in [-1.0, 1.0]:
				var c := Park.cell_of(r.global_transform * Vector3(x * s, 0, -1.0))
				if not c in own and not c in o:
					o.push_back(c)
		x += 0.5
	return o
