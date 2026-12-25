class_name Meadow
extends Node3D
## Echte Grashalme und Wiesenblumen auf allen freien Kacheln. In Feldern von 8 x 8 Kacheln,
## damit nur gezeichnet wird, was die Kamera sieht, und nur neu gesetzt wird, was sich ändert.

const FIELD := 8
var park: Park
var _mat := ShaderMaterial.new()
var _fields := {}            ## Vector2i -> {grass, bloom, sig}
var _grass: Mesh
var _bloom: Mesh
var _todo: Array[Vector2i] = []


func setup(p: Park) -> void:
	park = p
	_mat.shader = preload("res://shaders/blade.gdshader")
	_grass = _make_grass()
	_bloom = _make_bloom()
	park.changed.connect(refresh)
	refresh()


## Büschel aus sieben Halmen, je zwei Dreiecke breit unten und spitz oben.
static func _make_grass() -> Mesh:
	var k := MeshKit.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	for i in 6:
		var a := TAU * i / 6.0 + rng.randf() * 0.5
		var r := rng.randf_range(0.02, 0.17)
		var c := Vector3(cos(a) * r, 0, sin(a) * r)
		var h := rng.randf_range(0.17, 0.32)
		var lean := Vector3(cos(a), 0, sin(a)) * h * rng.randf_range(0.25, 0.6)
		var side := Vector3(-sin(a + 0.7), 0, cos(a + 0.7)) * 0.036
		var first := k.v.size()
		k.col = Color(1, 1, 1, 0)
		for e: Array in [[c - side, 0.0], [c + side, 0.0], [c + lean * 0.4 - side * 0.8 + Vector3(0, h * 0.6, 0), 0.6], [c + lean * 0.4 + side * 0.8 + Vector3(0, h * 0.6, 0), 0.6], [c + lean + Vector3(0, h, 0), 1.0]]:
			k.glow = e[1]
			k._vert(e[0], Vector3.UP)
		k.idx.append_array([first, first + 1, first + 2, first + 1, first + 3, first + 2, first + 2, first + 3, first + 4])
	return k.commit()


static func _make_bloom() -> Mesh:
	var k := MeshKit.new()
	for i in 3:
		var a := i * 2.4
		var p := Vector3(cos(a) * 0.13, 0, sin(a) * 0.13)
		var h := 0.20 + i * 0.05
		var first := k.v.size()
		k.col = Color(1, 1, 1, 0)
		for e: Array in [[p + Vector3(-0.012, 0, 0), 0.0], [p + Vector3(0.012, 0, 0), 0.0], [p + Vector3(0, h, 0), 0.8]]:
			k.glow = e[1]
			k._vert(e[0], Vector3.UP)
		k.idx.append_array([first, first + 1, first + 2])
		k.glow = 1.0
		for j in 5:
			var b := TAU * j / 5.0
			var q := p + Vector3(0, h, 0)
			first = k.v.size()
			k.col = Color(0.99, 0.97, 0.90, 1)
			k._vert(q, Vector3.UP)
			k._vert(q + Vector3(cos(b - 0.5) * 0.062, 0.012, sin(b - 0.5) * 0.062), Vector3.UP)
			k._vert(q + Vector3(cos(b) * 0.085, 0.004, sin(b) * 0.085), Vector3.UP)
			k._vert(q + Vector3(cos(b + 0.5) * 0.062, 0.012, sin(b + 0.5) * 0.062), Vector3.UP)
			k.idx.append_array([first, first + 1, first + 2, first, first + 2, first + 3])
		k.col = Color(0.95, 0.74, 0.28, 1)
		first = k.v.size()
		k._vert(p + Vector3(0, h + 0.03, 0), Vector3.UP)
		for j in 6:
			k._vert(p + Vector3(cos(TAU * j / 6.0) * 0.032, h + 0.014, sin(TAU * j / 6.0) * 0.032), Vector3.UP)
		for j in 6:
			k.idx.append_array([first, first + 1 + j, first + 1 + (j + 1) % 6])
	return k.commit()


## Je nach Grafikstufe: alle Büschel, jedes zweite in der Nähe oder gar keine.
func detail(q: int) -> void:
	visible = q > 0
	for e: Dictionary in _fields.values():
		var m: MultiMesh = (e.grass as MultiMeshInstance3D).multimesh
		m.visible_instance_count = -1 if q > 1 else m.instance_count / 2
		(e.grass as MultiMeshInstance3D).visibility_range_end = 58.0 if q > 1 else 34.0
		(e.bloom as MultiMeshInstance3D).visibility_range_end = 58.0 if q > 1 else 34.0


func refresh() -> void:
	var a := Park.area
	for y in range(floori(float(a.position.y) / FIELD), ceili(float(a.end.y) / FIELD)):
		for x in range(floori(float(a.position.x) / FIELD), ceili(float(a.end.x) / FIELD)):
			var f := Vector2i(x, y)
			if not f in _todo:
				_todo.push_back(f)


## Je Bild höchstens ein Feld, das merkt man nicht.
func _process(_dt: float) -> void:
	if not _todo.is_empty():
		_field(_todo.pop_front())


func all_now() -> void:
	while not _todo.is_empty():
		_field(_todo.pop_front())


func _kind(c: Vector2i) -> int:      # 0 Wiese, 1 Weg, 2 bebaut, 3 kleine Deko
	if not Park.inside(c):
		return 0
	if park.is_path(c):
		return 1
	if park.themes.near(Vector2(c) + Vector2(0.5, 0.5)) != null:
		return 2                     # Themenwelten haben ihren eigenen Boden
	var b := park.building_at(c)
	if b == null:
		return 2 if park.low.has(c) else 0
	return 3 if b.id in ["tree", "pine", "lamp", "lantern", "bench", "bin", "flowers", "palm", "hedge", "flag", "mushroom", "gnome"] else 2


func _field(f: Vector2i) -> void:
	var sig := PackedByteArray()
	for y in FIELD:
		for x in FIELD:
			var c := f * FIELD + Vector2i(x, y)
			sig.push_back(_kind(c) if Park.inside(c) else 9)
	if _fields.has(f) and _fields[f].sig == sig:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(f)
	var gl := []
	var bl := []
	var put := func(p: Vector3, s: float) -> void:
		gl.push_back(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 1.15, s * rng.randf_range(0.8, 1.2), s * 1.15)), p))
	for y in FIELD:
		for x in FIELD:
			var c := f * FIELD + Vector2i(x, y)
			var kind: int = sig[y * FIELD + x]
			if kind in [1, 2, 9]:
				continue
			var m := Park.pos_of(c)
			for i in 11:
				var q := Vector3(rng.randf_range(-0.98, 0.98), 0, rng.randf_range(-0.98, 0.98))
				if kind == 3 and maxf(absf(q.x), absf(q.z)) < 0.78:
					q *= 0.98 / maxf(0.1, maxf(absf(q.x), absf(q.z)))
				var w := m + q
				# in Flecken: mal kurz, mal hoch
				var n := sin(w.x * 0.55 + sin(w.z * 0.4) * 1.5) * cos(w.z * 0.5 + 1.0) * 0.5 + 0.5
				if rng.randf() < 0.30 + n * 0.75:
					put.call(w, 0.62 + n * 0.55)
				if kind == 0 and n > 0.62 and rng.randf() < 0.085:
					bl.push_back(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.25)), w))
			# am Wegrand und an Sockeln steht es dichter
			for d: Vector2i in Park.DIRS:
				var o := _kind(c + d)
				if o == 1 or o == 2 and Park.inside(c + d):
					for i in 7:
						var t := rng.randf_range(-0.98, 0.98)
						var off := Vector3(d.x, 0, d.y) * rng.randf_range(0.84, 0.99) + Vector3(d.y, 0, d.x) * t
						put.call(m + off, rng.randf_range(0.7, 1.1))
	var e: Dictionary = _fields.get(f, {})
	if e.is_empty():
		e = {"grass": _mmi(_grass), "bloom": _mmi(_bloom)}
		_fields[f] = e
	e.sig = sig
	gl.shuffle()              # damit die halbe Menge gleichmäßig verteilt ist
	_fill(e.grass, gl)
	_fill(e.bloom, bl)
	detail(Look.level)


func _mmi(m: Mesh) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = _mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end = 58.0
	add_child(n)
	return n


func _fill(n: MultiMeshInstance3D, list: Array) -> void:
	n.multimesh.instance_count = 0
	n.multimesh.instance_count = list.size()
	for i in list.size():
		n.multimesh.set_instance_transform(i, list[i])
