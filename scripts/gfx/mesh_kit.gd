class_name MeshKit
extends RefCounted
## Kleiner Modellbaukasten: runde Spielzeugformen in ein einziges Mesh mit
## Vertexfarben. UV.x = Glanz, UV.y = Leuchten bei Nacht, COLOR.a = Schattierung (AO).

var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray()
var uv := PackedVector2Array()
var uv2 := PackedVector2Array()
var idx := PackedInt32Array()

var xf := Transform3D.IDENTITY
var _stack: Array[Transform3D] = []
var col := Color.WHITE
var gloss := 0.25
var glow := 0.0
var part := Vector2.ZERO
var lo := PackedFloat32Array()     ## dunkelste erlaubte Schattierung je Punkt
var _lo := 0.25
var extra: MeshKit                 ## gehört dazu, wird aber einzeln gebacken (Verkäufer)


func push(pos := Vector3.ZERO, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshKit:
	_stack.push_back(xf)
	var b := Basis.from_euler(rot * (PI / 180.0)).scaled_local(scl)
	xf = xf * Transform3D(b, pos)
	return self


func pop() -> MeshKit:
	xf = _stack.pop_back()
	return self


# Farbwelt: Die Modelle sind in kräftigen Grundfarben beschrieben, hier werden sie aufeinander abgestimmt.
const PALETTE := {
	"ff6b5e": "ea7d6b", "f0474f": "cf5558", "ffc832": "f2c75c", "ff9838": "ee9f5a", "4fd8b8": "86cdb4", "18a5a7": "4c9497",
	"45b4ff": "7db8dc", "3a78f0": "5f82c6", "a77bff": "b39ad6", "ff86c0": "eb9dbb", "63c74f": "8bb35c", "3fa95a": "5f9a58",
	"6fd3f2": "8cc9da", "5cc8ee": "8cc9da", "b7ec8a": "abc07c",
	"c98a55": "b98658", "9a6240": "8d6446", "38304f": "443a4a", "cfd3e6": "d9cbb4", "ffbf2b": "e9b34a", "ffffff": "fffaf0", "fff3d9": "fbeed3"}
static var recolor := false
static var _tuned := {}


static func tune(c: Color) -> Color:
	var key := c.to_rgba32()
	if _tuned.has(key):
		return _tuned[key]
	var at := Vector3(c.r, c.g, c.b)
	var move := Vector3.ZERO
	var sum := 0.0
	for a: String in PALETTE:
		var p := Color(a)
		var q := Color(PALETTE[a])
		var w := exp(-at.distance_squared_to(Vector3(p.r, p.g, p.b)) / 0.022)
		move += Vector3(q.r - p.r, q.g - p.g, q.b - p.b) * w
		sum += w
	at += move / (sum + 0.05)
	# Obergrenze für Buntheit, Grün am ruhigsten, dazu kein hartes Schwarz
	var hi := maxf(at.x, maxf(at.y, at.z))
	var lo := minf(at.x, minf(at.y, at.z))
	var sat := (hi - lo) / maxf(hi, 0.01)
	var cap := 0.46 if at.y >= hi - 0.001 and at.y > at.z + 0.06 else 0.62
	if sat > cap and hi > 0.45:
		var grey := Vector3.ONE * hi
		at = grey.lerp(at, lerpf(1.0, cap / sat, 0.8))
	at += Vector3(0.055, 0.045, 0.06) * clampf(1.0 - hi / 0.35, 0.0, 1.0)
	var o := Color(clampf(at.x, 0, 1), clampf(at.y, 0, 1), clampf(at.z, 0, 1), c.a)
	_tuned[key] = o
	return o


func paint(color: Color, gloss_amount := 0.25, glow_amount := 0.0) -> MeshKit:
	col = tune(color) if recolor else color
	gloss = gloss_amount
	glow = glow_amount
	_lo = 0.25
	return self


## Große Flächen mit wenigen Punkten (Wasser, Böden) nicht zu dunkel werden lassen. Gilt bis zum nächsten paint().
func lit(least := 0.8) -> MeshKit:
	_lo = least
	return self


func _vert(p: Vector3, nn: Vector3) -> int:
	v.push_back(xf * p)
	n.push_back((xf.basis.inverse().transposed() * nn).normalized())
	c.push_back(col)
	uv.push_back(Vector2(gloss, glow))
	uv2.push_back(part)
	lo.push_back(_lo)
	return v.size() - 1


func _tri(a: int, b: int, d: int) -> void:
	var g := (v[d] - v[a]).cross(v[b] - v[a])
	if g.length_squared() < 1e-14:
		return
	if g.dot(n[a] + n[b] + n[d]) >= 0.0:
		idx.append_array([a, b, d])
	else:
		idx.append_array([a, d, b])


func _grid(first: int, w: int, h: int) -> void:
	for y in h - 1:
		for x in w - 1:
			var a := first + y * w + x
			_tri(a, a + 1, a + w)
			_tri(a + 1, a + w + 1, a + w)


## Quader mit runden Kanten, Mittelpunkt im Ursprung.
func rbox(size: Vector3, r := 0.08, seg := 2) -> MeshKit:
	var h := size * 0.5
	r = minf(r, minf(h.x, minf(h.y, h.z)) * 0.999)
	var inner := h - Vector3.ONE * r
	for axis in 3:
		for s: float in [-1.0, 1.0]:
			var u := (axis + 1) % 3
			var w := (axis + 2) % 3
			var cu := _coords(inner[u], r, seg)
			var cw := _coords(inner[w], r, seg)
			var first := v.size()
			for a: float in cw:
				for b: float in cu:
					var p := Vector3.ZERO
					p[axis] = s * h[axis]
					p[u] = b
					p[w] = a
					var q := p.clamp(-inner, inner)
					var nn := (p - q).normalized()
					_vert(q + nn * r, nn)
			_grid(first, cu.size(), cw.size())
	return self


func _coords(inner: float, r: float, seg: int) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	for i in seg + 1:
		o.push_back(-inner - r * tan((1.0 - float(i) / seg) * PI / 4.0))
	for i in seg + 1:
		o.push_back(inner + r * tan(float(i) / seg * PI / 4.0))
	return o


func sph(rad: Vector3, segs := 16, rings := 10) -> MeshKit:
	var first := v.size()
	for y in rings + 1:
		var a := PI * y / rings
		for x in segs + 1:
			var b := TAU * x / segs
			var d := Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b))
			_vert(d * rad, Vector3(d.x / rad.x, d.y / rad.y, d.z / rad.z))
	_grid(first, segs + 1, rings + 1)
	return self


func ball(r: float, segs := 14) -> MeshKit:
	return sph(Vector3.ONE * r, segs, maxi(6, segs * 2 / 3))


## Drehkörper aus Profilpunkten (x = Radius, y = Höhe), scharfe Knicke ab 50 Grad.
## colors: abwechselnde Farben als Streifen rundherum.
func lathe(prof: Array, segs := 24, colors: Array = []) -> MeshKit:
	var cnt := prof.size()
	var sn: Array[Vector2] = []
	for i in cnt - 1:
		var d: Vector2 = prof[i + 1] - prof[i]
		sn.push_back(Vector2(d.y, -d.x).normalized())
	var base := col
	for i in cnt - 1:
		var n0 := sn[i]
		var n1 := sn[i]
		if i > 0 and sn[i - 1].dot(sn[i]) > 0.62:
			n0 = (sn[i - 1] + sn[i]).normalized()
		if i < cnt - 2 and sn[i + 1].dot(sn[i]) > 0.62:
			n1 = (sn[i + 1] + sn[i]).normalized()
		if colors.is_empty():
			var first := v.size()
			for k in 2:
				var p: Vector2 = prof[i + k]
				var m := n0 if k == 0 else n1
				for x in segs + 1:
					var b := TAU * x / segs
					_vert(Vector3(p.x * cos(b), p.y, p.x * sin(b)), Vector3(m.x * cos(b), m.y, m.x * sin(b)))
			_grid(first, segs + 1, 2)
		else:
			for x in segs:
				col = colors[x * colors.size() / segs] if colors.size() > 4 else colors[(x / 2) % colors.size()]
				if recolor:
					col = tune(col)
				var first := v.size()
				for k in 2:
					var p: Vector2 = prof[i + k]
					var m := n0 if k == 0 else n1
					for e in 2:
						var b := TAU * (x + e) / segs
						_vert(Vector3(p.x * cos(b), p.y, p.x * sin(b)), Vector3(m.x * cos(b), m.y, m.x * sin(b)))
				_grid(first, 2, 2)
	col = base
	return self


## Stehender Zylinder ab y = 0 mit gerundeten Kanten.
func cyl(r: float, h: float, bev := 0.05, segs := 18, r_top := -1.0) -> MeshKit:
	if r_top < 0.0:
		r_top = r
	bev = minf(bev, minf(h * 0.49, minf(r, maxf(r_top, 0.02)) * 0.9))
	return lathe([Vector2(0, 0), Vector2(r - bev, 0), Vector2(r - bev * 0.3, bev * 0.3), Vector2(r, bev),
		Vector2(r_top, h - bev), Vector2(r_top - bev * 0.3, h - bev * 0.3), Vector2(r_top - bev, h), Vector2(0, h)], segs)


func torus(big: float, small: float, segs := 28, sides := 8, colors: Array = []) -> MeshKit:
	var base := col
	for x in segs:
		if not colors.is_empty():
			col = colors[(x * colors.size() * 4 / segs) % colors.size()]
			if recolor:
				col = tune(col)
		var first := v.size()
		for e in 2:
			var a := TAU * (x + e) / segs
			var dir := Vector3(cos(a), 0, sin(a))
			for y in sides + 1:
				var b := TAU * y / sides
				var nn := dir * cos(b) + Vector3.UP * sin(b)
				_vert(dir * big + nn * small, nn)
		_grid(first, sides + 1, 2)
	col = base
	return self


## Schlauch entlang von Punkten, radii darf eine Zahl oder Liste sein.
func tube(pts: Array, radii: Variant, sides := 8, caps := true) -> MeshKit:
	var up := Vector3.UP
	var first := v.size()
	var cnt := pts.size()
	for i in cnt:
		var t: Vector3 = (pts[mini(i + 1, cnt - 1)] - pts[maxi(i - 1, 0)]).normalized()
		if absf(t.dot(up)) > 0.95:
			up = Vector3.RIGHT if absf(t.x) < 0.9 else Vector3.FORWARD
		var s := t.cross(up).normalized()
		up = s.cross(t).normalized()
		var r: float = radii[i] if radii is Array else radii
		for y in sides + 1:
			var b := TAU * y / sides
			var nn := s * cos(b) + up * sin(b)
			_vert(pts[i] + nn * r, nn)
	_grid(first, sides + 1, cnt)
	if caps:
		for e: int in [0, cnt - 1]:
			var r2: float = radii[e] if radii is Array else radii
			push(pts[e])
			sph(Vector3.ONE * r2, sides, 6)
			pop()
	return self


func rod(a: Vector3, b: Vector3, r: float, sides := 8) -> MeshKit:
	return tube([a, b], r, sides, false)


## Flache Form mit Dicke (Stern, Herz, Schild) in der XY-Ebene.
func prism(poly: PackedVector2Array, depth: float) -> MeshKit:
	var tris := Geometry2D.triangulate_polygon(poly)
	for s: float in [-1.0, 1.0]:
		var first := v.size()
		for p in poly:
			_vert(Vector3(p.x, p.y, s * depth * 0.5), Vector3(0, 0, s))
		for i in range(0, tris.size(), 3):
			_tri(first + tris[i], first + tris[i + 1], first + tris[i + 2])
	var cw := 1.0 if Geometry2D.is_polygon_clockwise(poly) else -1.0
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var d := (b - a).normalized()
		var nn := Vector3(-d.y, d.x, 0) * cw
		var first := v.size()
		_vert(Vector3(a.x, a.y, -depth * 0.5), nn)
		_vert(Vector3(b.x, b.y, -depth * 0.5), nn)
		_vert(Vector3(a.x, a.y, depth * 0.5), nn)
		_vert(Vector3(b.x, b.y, depth * 0.5), nn)
		_grid(first, 2, 2)
	return self


static func star(points: int, r1: float, r2: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in points * 2:
		var a := PI * i / points + PI * 0.5
		o.push_back(Vector2(cos(a), sin(a)) * (r1 if i % 2 == 0 else r2))
	return o


static func heart(s: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in 28:
		var t := TAU * i / 28.0
		o.push_back(Vector2(16.0 * pow(sin(t), 3), 13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t)) * s / 16.0)
	return o


## Weiche Schattierung in Ecken und unter Dächern einrechnen (nur beim Backen).
func bake_ao(max_dist := 1.6, ground := true, strength := 0.75, rays := 28) -> MeshKit:
	var faces := PackedVector3Array()
	for i in idx:
		faces.push_back(v[i])
	var tm := TriangleMesh.new()
	tm.create_from_faces(faces)
	var dirs: Array[Vector3] = []
	for i in rays:
		var z := 1.0 - (i + 0.5) / rays
		var a := i * 2.399963
		var r := sqrt(1.0 - z * z)
		dirs.push_back(Vector3(cos(a) * r, z, sin(a) * r))
	var cache := {}
	for i in v.size():
		var key := [v[i].snappedf(0.01), n[i].snappedf(0.05)]
		if cache.has(key):
			c[i].a = clampf(cache[key], lo[i], 1.0)
			continue
		var nn := n[i]
		var t := nn.cross(Vector3.UP if absf(nn.y) < 0.9 else Vector3.RIGHT).normalized()
		var b := Basis(t, nn, t.cross(nn))
		var o := v[i] + nn * 0.02
		var occ := 0.0
		for d in dirs:
			var w := b * d
			var dist := INF
			var hit := tm.intersect_ray(o, w)
			if not hit.is_empty():
				dist = o.distance_to(hit.position)
			if ground and w.y < -0.01:
				dist = minf(dist, maxf(o.y, 0.0) / -w.y)
			if dist < max_dist:
				occ += 1.0 - dist / max_dist
		var ao := 1.0 - strength * occ / rays * 1.5
		cache[key] = ao
		c[i].a = clampf(ao, lo[i], 1.0)
	return self


## small: Punkte platzsparend ablegen (für gebackene Modelle).
func commit(small := false) -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_TEX_UV2] = uv2
	a[Mesh.ARRAY_INDEX] = idx
	if small:
		return pack(a, false)
	var m := ArrayMesh.new()
	if v.size() > 0:
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m


## Fertiges Modell: UV2 brauchen nur Leute (Körperteile), alles andere wird halb so groß gespeichert.
static func pack(a: Array, lods: bool) -> ArrayMesh:
	var parts: Variant = a[Mesh.ARRAY_TEX_UV2]
	var people := false
	if parts != null:
		for p: Vector2 in parts:
			if p != Vector2.ZERO:
				people = true
				break
	if not people:
		a[Mesh.ARRAY_TEX_UV2] = null
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, null, "", 0 if people else Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	if lods:
		im.generate_lods(45.0, 60.0, [])
	return im.get_mesh()


## Dasselbe Modell mit weniger Dreiecken.
static func simpler(a: Array, share: float) -> ArrayMesh:
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
	im.generate_lods(45.0, 60.0, [])
	var want := int(a[Mesh.ARRAY_INDEX].size() * share)
	for l in im.get_surface_lod_count(0):
		var ix := im.get_surface_lod_indices(0, l)
		if ix.size() <= want or l == im.get_surface_lod_count(0) - 1:
			a[Mesh.ARRAY_INDEX] = ix
			break
	return pack(a, false)


## Wie commit(true), aber mit einfacheren Stufen für die Ferne.
func commit_lods() -> ArrayMesh:
	return pack(commit().surface_get_arrays(0), true)


