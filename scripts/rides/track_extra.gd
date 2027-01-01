class_name TrackExtra
extends Coaster
## Eigene Zusatzstrecke an einer festen Bahn (PathRide). Die Bahn wird dafür hinten aufgetrennt (RidePath.cut), die Strecke
## schließt an beiden Enden genau an und besteht aus demselben Gleis (Modell <id>_piece, hier entlang der Linie gebogen).
## Gebaut wird sie mit demselben Baukasten wie die Achterbahnen. Sie steht nicht selbst im Raster, sondern hängt an ihrer Bahn (ride.extra).

var ride: PathRide


static func fits(id: String) -> bool:
	return TrackLook.EXTRA.has(id) and RidePath.cut(id) != Vector2.ZERO


static func skin_of(st: String) -> Dictionary:
	var k := st.trim_prefix("ext_")
	var l: Dictionary = TrackLook.EXTRA[k]
	return {"kind": l.kind, "look": l, "cars": 0, "gap": 2.0, "meter": maxf(10.0, float(Catalog.item(k).cost) * 0.005), "top": 14.0, "word": "Zusatzstrecke", "loops": false}


static func make(r: PathRide) -> TrackExtra:
	var e := TrackExtra.new()
	e.ride = r
	e.park = r.park
	e.id = r.id
	e.def = {"name": "Zusatzstrecke", "cat": "ride", "style": "ext_" + r.id, "cost": 0, "price": 0, "w": r.def.w, "d": r.def.d, "h": r.def.h, "group": r.def.group, "fun": 50, "thrill": 0.3, "run": 60.0}
	e.origin = r.origin
	e.rot = r.rot
	e.size = r.size
	e.mat = r.mat
	e.top_level = true
	e._build()
	r.add_child(e)
	return e


func _build() -> void:
	_rail = MeshInstance3D.new()
	_rail.top_level = true
	_rail.material_override = mat
	add_child(_rail)


func cells() -> Array:
	return ride.cells()


## Steht genau wie die Bahn. Wo es hinaus und herein geht, sagt RidePath.leads().
func place_me() -> void:
	origin = ride.origin
	rot = ride.rot
	size = ride.size
	global_transform = Transform3D(Basis(Vector3.UP, ride.rot * PI * 0.5), Building.center_of(ride.origin, ride.size))


func way_out() -> Vector3:
	return global_transform * (RidePath.leads(id)[1][0] as Vector3)


func way_in() -> Vector3:
	return global_transform * (RidePath.leads(id)[2][0] as Vector3)


func dir_out() -> Vector3:
	return -global_transform.basis.z


func dir_in() -> Vector3:
	return global_transform.basis.z


func rebuild() -> void:
	place_me()
	_calc()
	if editing:
		park.make_way(track.soft)
		if park.world.wilds:
			park.world.wilds.follow()
	track.loose = editing and not shut
	_rail.global_transform = Transform3D.IDENTITY
	track.pillars(park, self)
	fun = track.fun
	if points.is_empty():
		_rail.mesh = null
	elif editing:
		_rail.mesh = track.mesh()              # beim Bauen einfach und mit roten Stellen
	else:
		_rail.mesh = bent()
	_gear_up()
	ride.open_back(points.size() > 0)


func _gear_up() -> void:
	super()
	if _gear:
		_gear.visible = _gear.visible and not points.is_empty()


func _stand_posts() -> void:
	track.pillars(park, self)
	_rail.mesh = bent()


func show_rail(on: bool) -> void:
	_rail.visible = on
	if _gear:
		_gear.visible = on and not points.is_empty()


# --- Aussehen: das Gleis der Bahn, gebogen ------------------------------------------------------

static var _src := {}

static func _arrays(n: String) -> Array:
	var k := n + "__" + Catalog.land
	if not _src.has(k):
		var m: Mesh = Catalog.mesh(n) if ResourceLoader.exists("res://assets/meshes/%s.res" % n) else null
		_src[k] = m.surface_get_arrays(0) if m else []
	return _src[k]


## Das gerade Muster wird so oft wiederholt, wie es passt, und Punkt für Punkt auf die Linie gelegt.
func bent() -> ArrayMesh:
	var w := track.way
	var m := w.size()
	var cum := PackedFloat32Array([0.0])
	for i in m - 1:
		cum.push_back(cum[i] + w[i].distance_to(w[i + 1]))
	var total := cum[m - 1]
	# feines Raster mit Ort, quer und hoch
	var cnt := maxi(2, ceili(total / 0.2))
	var P := PackedVector3Array()
	var R := PackedVector3Array()
	var U := PackedVector3Array()
	var F := PackedVector3Array()
	var k := 0
	for i in cnt + 1:
		var s := total * i / cnt
		while k < m - 2 and cum[k + 1] < s:
			k += 1
		P.push_back(w[k].lerp(w[k + 1], clampf((s - cum[k]) / maxf(0.0001, cum[k + 1] - cum[k]), 0.0, 1.0)))
	var st := track.length - total
	for i in cnt + 1:
		var f := track.way_out if i == 0 else track.way_in if i == cnt else (P[i + 1] - P[i - 1]).normalized()
		var s := total * i / cnt
		var free := smoothstep(0.6, 3.5, minf(s, total - s))       # an den Enden steht das Gleis so gerade wie an der Bahn
		var u := Vector3.UP.lerp(track.at(st + s).basis.y, free).normalized()
		F.push_back(f)
		R.push_back(u.cross(f).normalized())
		U.push_back(u)
	var a := _arrays(id + "_piece")
	if a.is_empty():
		return track.mesh()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var long := 0.0
	for q in v:
		long = maxf(long, q.z)
	long = float(roundi(long * 10.0)) / 10.0
	var times := maxi(1, roundi(total / long))
	var o := _new_arrays(a)
	P[0] -= F[0] * 0.03                    # ein Hauch Überlappung, sonst blitzt der Boden durch die Fuge
	P[cnt] += F[cnt] * 0.03
	var high := _arrays(id + "_piecehi")
	var hc: PackedColorArray = high[Mesh.ARRAY_COLOR] if not high.is_empty() and high[Mesh.ARRAY_COLOR].size() == v.size() else PackedColorArray()
	for t in times:
		_add(o, a, func(q: Vector3) -> float: return (t + clampf(q.z / long, 0.0, 1.0)) / times * cnt, P, R, U, F, hc)
	var look: Dictionary = TrackLook.EXTRA[id]
	var simple := [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array(), PackedInt32Array()]
	for e: Array in track.spots_for_posts:
		var h: float = e[3]
		var i := 0 if h < 5.0 else 1
		var pa := _arrays("%s_post%d" % [id, i])
		if pa.is_empty():
			if h > 1.0 and look.has("post"):
				TrackLook._post(simple, e[0], e[1], look.post)
			continue
		var b := Basis(Vector3.UP, float(e[1]))
		var at := Vector3(e[0].x, 0, e[0].z)
		var first: int = (o[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var hi: float = RidePath.POST_H[i]
		for q: Vector3 in pa[Mesh.ARRAY_VERTEX]:
			q.y = q.y if q.y < 0.5 else 0.5 + (q.y - 0.5) * (h - 0.5) / (hi - 0.5)
			o[Mesh.ARRAY_VERTEX].push_back(at + b * q)
		for q: Vector3 in pa[Mesh.ARRAY_NORMAL]:
			o[Mesh.ARRAY_NORMAL].push_back(b * q)
		_rest(o, pa, first)
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o)
	if simple[0].size() > 0:               # diese Bahn liegt sonst am Boden und hat keine eigenen Stützen
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		for i in 5:
			arr[[Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_INDEX][i]] = simple[i]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


static func _new_arrays(a: Array) -> Array:
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	for i in Mesh.ARRAY_MAX:
		if a[i] != null and i in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_INDEX]:
			o[i] = a[i].duplicate()
			o[i].clear()
	return o


static func _add(o: Array, a: Array, where: Callable, P: PackedVector3Array, R: PackedVector3Array, U: PackedVector3Array, F: PackedVector3Array, hc: PackedColorArray) -> void:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var ov: PackedVector3Array = o[Mesh.ARRAY_VERTEX]
	var on: PackedVector3Array = o[Mesh.ARRAY_NORMAL]
	var first := ov.size()
	var last := P.size() - 1
	for i in v.size():
		var q := v[i]
		var g: float = where.call(q)
		var j := mini(int(g), last - 1)
		var f := g - j
		var r := R[j].lerp(R[j + 1], f)
		var u := U[j].lerp(U[j + 1], f)
		var z := F[j].lerp(F[j + 1], f)
		ov.push_back(P[j].lerp(P[j + 1], f) + r * q.x + u * q.y)
		var e := n[i]
		on.push_back((r * e.x + u * e.y + z * e.z).normalized())
	o[Mesh.ARRAY_VERTEX] = ov
	o[Mesh.ARRAY_NORMAL] = on
	if not hc.is_empty():
		var c: PackedColorArray = a[Mesh.ARRAY_COLOR].duplicate()
		for i in v.size():
			var h := smoothstep(0.8, 3.0, ov[first + i].y - v[i].y)
			if h > 0.0:
				c[i] = c[i].lerp(hc[i], h)
		a = a.duplicate()
		a[Mesh.ARRAY_COLOR] = c
	_rest(o, a, first)


static func _rest(o: Array, a: Array, first: int) -> void:
	for i: int in [Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:
		if o[i] != null:
			o[i].append_array(a[i])
	var ix: PackedInt32Array = o[Mesh.ARRAY_INDEX]
	for q: int in a[Mesh.ARRAY_INDEX]:
		ix.push_back(first + q)
	o[Mesh.ARRAY_INDEX] = ix


func _place_train(_dt := 0.0, _v := 0.0) -> void:
	pass


func _idle(_dt: float) -> void:
	pass


func evacuate() -> void:
	ride.evacuate()


## Nach dem Laden: neu rechnen und wieder anmelden. Passt eine alte Strecke nicht mehr ganz, rückt sie sich zurecht.
func revive() -> void:
	rebuild()
	if points.size() > 2 and not valid() and CoasterTrack.heal(self):
		rebuild()
	finished_track = valid()
	park.update_low(self)
	ride.reroute()


## Strecken von vor dem 31.12.2026 liefen anders herum. raw: die gespeicherten Punkte, seither steht hinten eine 2.
static func turned(pts: Array, raw: Array) -> void:
	if not raw.is_empty() and raw[0] is Array and (raw[0] as Array).size() > 3 and not (raw[0][3] is float or raw[0][3] is int) or not raw.is_empty() and raw[0] is Array and int(raw[0][3]) != 2:
		pts.reverse()


## Fertig gebaut oder abgebrochen: Die Bahn fährt ab jetzt mit oder ohne Umweg.
func settled() -> void:
	if points.is_empty():
		finished_track = false
		if paid > 0:
			Game.earn(paid / 2)
			paid = 0
	rebuild()
	ride.reroute()


## Die Strecke in den Koordinaten der Bahn, vom Hinaus bis zum Hinein.
func line() -> PackedVector3Array:
	return global_transform.affine_inverse() * track.way


func meters() -> float:
	return track.length - track._st
