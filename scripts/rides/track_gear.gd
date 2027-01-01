class_name TrackGear
extends Node3D
## Technik an der Strecke: Am Lifthügel läuft eine Kette mit Zugmotoren und Laufsteg, wo Schwung geholt wird, drehen sich Antriebsräder,
## vor dem Bahnhof stehen Bremsen. Die Kanufahrt hat statt der Kette ein Förderband. Was wo steht, rechnet CoasterTrack._drive() aus (lift).

const LINK := 0.34                 ## Abstand der Kettenglieder
const FRAMES := 6                  ## Zwischenbilder für Kette und Räder
const STEEL := Color("6d7690")
const DARK := Color("3f465c")
const YELLOW := Color("ffc032")
const ORANGE := Color("ff8a3c")
const RED := Color("f0505a")
const CREAM := Color("fff3d9")

var _fix := MeshInstance3D.new()
var _chain := MultiMeshInstance3D.new()
var _wheel := MultiMeshInstance3D.new()
var _big := MultiMeshInstance3D.new()
var _reel := [[], [], []]          ## je Teil die Zwischenbilder
var _t := 0.0
var _shown := [-1, -1, -1]

static var _mesh := {}


func _init(mat: Material) -> void:
	top_level = true
	for m: MeshInstance3D in [_fix]:
		m.material_override = mat
		add_child(m)
	for m: MultiMeshInstance3D in [_chain, _wheel, _big]:
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)


func _ready() -> void:
	global_transform = Transform3D.IDENTITY


static func _empty() -> Array:
	return [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array(), PackedInt32Array()]


static func _solid(a: Array) -> ArrayMesh:
	var m := ArrayMesh.new()
	if (a[0] as PackedVector3Array).is_empty():
		return m
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = a[0]
	arr[Mesh.ARRAY_NORMAL] = a[1]
	arr[Mesh.ARRAY_COLOR] = a[2]
	arr[Mesh.ARRAY_TEX_UV] = a[3]
	arr[Mesh.ARRAY_INDEX] = a[4]
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


## Quader um die Mitte t, halbe Maße h.
static func _box(a: Array, t: Transform3D, h: Vector3, c: Color, glow := 0.0) -> void:
	for k in 6:
		var n := Vector3.ZERO
		n[k / 2] = 1.0 if k % 2 == 0 else -1.0
		var u := Vector3.ZERO
		u[(k / 2 + 1) % 3] = 1.0
		var w := n.cross(u)
		var first: int = a[0].size()
		for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			a[0].push_back(t * ((n + u * e.x + w * e.y) * h))
			a[1].push_back((t.basis * n).normalized())
			a[2].push_back(c)
			a[3].push_back(Vector2(0.35, glow))
		a[4].append_array([first, first + 2, first + 1, first, first + 3, first + 2])


## Zylinder entlang der x-Achse von t.
static func _roll(a: Array, t: Transform3D, r: float, half: float, c: Color, side: Color, n := 12) -> void:
	var first: int = a[0].size()
	for i in n + 1:
		var w := TAU * i / n
		var d := Vector3(0, cos(w), sin(w))
		for g: float in [-1.0, 1.0]:
			a[0].push_back(t * (d * r + Vector3.RIGHT * g * half))
			a[1].push_back((t.basis * d).normalized())
			a[2].push_back(c)
			a[3].push_back(Vector2(0.35, 0.0))
	for i in n:
		var q := first + i * 2
		a[4].append_array([q, q + 2, q + 1, q + 1, q + 2, q + 3])
	for g: float in [-1.0, 1.0]:
		var mid: int = a[0].size()
		a[0].push_back(t * (Vector3.RIGHT * g * half))
		for i in n + 1:
			var w := TAU * i / n
			a[0].push_back(t * (Vector3(0, cos(w), sin(w)) * r + Vector3.RIGHT * g * half))
		for i in n + 2:
			a[1].push_back((t.basis * Vector3.RIGHT * g).normalized())
			a[2].push_back(side)
			a[3].push_back(Vector2(0.35, 0.0))
		for i in n:
			a[4].append_array([mid, mid + 1 + i, mid + 2 + i] if g < 0.0 else [mid, mid + 2 + i, mid + 1 + i])


## Modelle der beweglichen Teile: Kettenglied, Bandlatte, Antriebsrad, großes Zahnrad.
static func _part(n: String) -> Mesh:
	if _mesh.has(n):
		return _mesh[n]
	var a := _empty()
	match n:
		"link":
			_box(a, Transform3D(Basis.IDENTITY, Vector3(0.045, 0, 0)), Vector3(0.018, 0.05, 0.15), STEEL)
			_box(a, Transform3D(Basis.IDENTITY, Vector3(-0.045, 0, 0)), Vector3(0.018, 0.05, 0.15), STEEL)
			_box(a, Transform3D(Basis.IDENTITY, Vector3(0, 0.015, 0.13)), Vector3(0.10, 0.045, 0.035), YELLOW)
		"slat":
			_box(a, Transform3D.IDENTITY, Vector3(0.52, 0.035, 0.05), DARK)
		"wheel":
			_roll(a, Transform3D.IDENTITY, 0.26, 0.085, DARK, DARK, 14)
			_roll(a, Transform3D.IDENTITY, 0.15, 0.10, YELLOW, YELLOW, 10)
			for k in 3:
				var b := Basis(Vector3.RIGHT, TAU * k / 3.0)
				_box(a, Transform3D(b, b * Vector3(0, 0.09, 0)), Vector3(0.115, 0.05, 0.02), RED)
		"gear":
			_roll(a, Transform3D.IDENTITY, 0.44, 0.06, ORANGE, ORANGE, 18)
			_roll(a, Transform3D.IDENTITY, 0.14, 0.13, STEEL, STEEL, 10)
			for k in 12:
				var b := Basis(Vector3.RIGHT, TAU * k / 12.0)
				_box(a, Transform3D(b, b * Vector3(0, 0.49, 0)), Vector3(0.055, 0.07, 0.05), ORANGE)
			for k in 5:
				var b := Basis(Vector3.RIGHT, TAU * k / 5.0)
				_box(a, Transform3D(b, b * Vector3(0, 0.27, 0)), Vector3(0.075, 0.06, 0.045), CREAM)
	_mesh[n] = _solid(a)
	return _mesh[n]


## Elektromotor: gerippte Trommel mit Haube und Fuß, quer zur Strecke. t: x zeigt nach außen.
static func _motor(a: Array, t: Transform3D, k := 1.0) -> void:
	var b := t.basis * Basis.from_scale(Vector3.ONE * k)
	var at := func(x: float, y: float, z: float) -> Transform3D: return Transform3D(b, t * (Vector3(x, y, z) * k))
	_roll(a, at.call(0.34, 0, 0), 0.20, 0.24, YELLOW, ORANGE, 12)
	for i in 4:
		_roll(a, at.call(0.18 + i * 0.105, 0, 0), 0.225, 0.018, ORANGE, ORANGE, 12)
	_roll(a, at.call(0.61, 0, 0), 0.17, 0.04, STEEL, DARK, 12)
	_roll(a, at.call(0.02, 0, 0), 0.055, 0.12, STEEL, STEEL, 8)
	_box(a, at.call(0.34, 0.24, 0), Vector3(0.10, 0.06, 0.08), RED)
	_box(a, at.call(0.34, -0.23, 0), Vector3(0.26, 0.04, 0.17), DARK)


## Alles neu für diese Strecke.
func build(t: CoasterTrack, style: String, from := 0) -> void:
	var a := _empty()
	var hang := t.drop > 0.0
	var river := t.kind == "river"
	var car := Bulk.car(style)
	var wide := clampf(float(car[0]), 0.62, 1.1)
	var y := 0.16 if hang else 0.12 if river else 0.0          # hängende Wagen: Die Kette läuft auf der Schiene
	var cnt := t.pos.size()
	var ds := t.length / cnt
	var links: Array = []
	var wheels: Array = []
	var gears: Array = []
	var i := maxi(from, t.station() + 1)
	while i < cnt - 1:
		var kind := t.lift[i]
		var j := i
		while j < cnt - 1 and t.lift[j] == kind:
			j += 1
		var long := (j - i) * ds
		match kind:
			CoasterTrack.CHAIN:
				if long > 1.4:
					_hill(a, t, i, j, y, wide, hang, river, links, gears)
			CoasterTrack.BOOST, CoasterTrack.ROLL:
				var z := i * ds + 0.4
				while z < j * ds - 0.2:
					var q := t.at(z)
					var s := 1.0 if int(z) % 2 == 0 else -1.0
					var o := q * Transform3D(Basis.IDENTITY, Vector3(0, y - 0.27 if not hang else 0.36, 0))
					wheels.push_back(o)
					_motor(a, o * Transform3D(Basis.from_scale(Vector3(s, 1, 1)) if s > 0.0 else Basis(Vector3.UP, PI), Vector3(s * 0.12, 0, 0)), 0.85)
					z += 1.5
			CoasterTrack.BRAKE:
				var z := i * ds
				while z < j * ds and not river:
					var q := t.at(z)
					for g: float in [-1.0, 1.0]:
						_box(a, q * Transform3D(Basis.IDENTITY, Vector3(g * 0.13, y + (0.24 if hang else 0.01), 0)), Vector3(0.035, 0.11, 0.28), RED if int(z / 0.8) % 2 == 0 else CREAM)
					z += 0.8
		i = maxi(j, i + 1)
	_fix.mesh = _solid(a)
	_reel = [_film(links, 1), _film(wheels, 2), _film(gears, 2)]
	var names := ["slat" if river else "link", "wheel", "gear"]
	for k in 3:
		var n: MultiMeshInstance3D = [_chain, _wheel, _big][k]
		n.visible = not (_reel[k] as Array).is_empty()
		if n.visible:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = _part(names[k])
			mm.instance_count = [links, wheels, gears][k].size()
			mm.buffer = _reel[k][0]
			n.multimesh = mm
	_shown = [0, 0, 0]


## Ein Lifthügel: Kettenkanal mit Sperrzähnen, oben Motorhaus und Zahnrad, unten Umlenkrad, dazwischen Zugmotoren, daneben ein Laufsteg.
func _hill(a: Array, t: CoasterTrack, i: int, j: int, y: float, wide: float, hang: bool, river: bool, links: Array, gears: Array) -> void:
	var ds := t.length / t.pos.size()
	var s0 := i * ds
	var s1 := j * ds
	var z := s0
	while z < s1:
		links.push_back([t, z, y])
		z += LINK
	var side := 1.0
	# Kanal und Sperrzähne
	z = s0
	while z < s1 - 0.4 and not river:
		var q := t.at(z + 0.25)
		_box(a, q * Transform3D(Basis.IDENTITY, Vector3(0, y - 0.07, 0)), Vector3(0.12, 0.02, 0.27), DARK)
		if not hang:
			_box(a, q * Transform3D(Basis(Vector3.RIGHT, -0.5), Vector3(-side * 0.2, y - 0.02, 0)), Vector3(0.025, 0.05, 0.13), CREAM)
		z += 0.5
	# Laufsteg mit Geländer
	if not hang and not river:
		z = s0
		var x := side * (wide + 0.34)
		var was := Vector3.INF
		while z < s1:
			var q := t.at(z)
			var flat := Vector3(q.basis.x.x, 0, q.basis.x.z).normalized()
			var p := q.origin + flat * x + Vector3.UP * -0.28
			_box(a, Transform3D(Basis(flat, Vector3.UP, flat.cross(Vector3.UP)), p), Vector3(0.21, 0.025, 0.17), CREAM)
			if int(round((z - s0) / 0.5)) % 3 == 0:
				var h := p + flat * side * 0.2
				TrackLook._beam(a, h, h + Vector3.UP * 0.85, 0.022, YELLOW)
				TrackLook._beam(a, q.origin + flat * side * 0.3 - Vector3.UP * 0.2, p - Vector3.UP * 0.04, 0.025, STEEL)
				if was != Vector3.INF:
					TrackLook._beam(a, was, h + Vector3.UP * 0.85, 0.022, YELLOW)
					TrackLook._beam(a, was - Vector3.UP * 0.4, h + Vector3.UP * 0.45, 0.016, YELLOW)
				was = h + Vector3.UP * 0.85
			z += 0.5
	# Umlenkrad unten, Zugmotoren unterwegs, großes Motorhaus oben
	var low := 0.34 if not hang else -0.30
	var ends: Array = [s0 + 0.3, s1 - 0.3]
	z = s0 + 7.0
	while z < s1 - 5.0:
		ends.push_back(z)
		z += 8.0
	for k in ends.size():
		var top := k == 1
		var q := t.at(ends[k])
		var o := q * Transform3D(Basis.IDENTITY, Vector3(0, y - low - (0.14 if not hang else -0.18), 0))
		gears.push_back(o)
		if k == 0:
			continue
		var big := 1.5 if top else 1.0
		_motor(a, o * Transform3D(Basis(Vector3.UP, PI), Vector3(-0.16, 0, 0)), big)
		if top:
			_motor(a, o * Transform3D(Basis.IDENTITY, Vector3(0.16, 0, 0)), big)
			for g: float in [-1.0, 1.0]:                          # Warnlichter am Motorhaus
				_roll(a, o * Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(g * 0.75, 0.42, 0)), 0.07, 0.07, RED, RED, 8)


## Zwischenbilder. 1: um einen Bruchteil des Gliedabstands weiter, 2: ein Stück gedreht.
func _film(l: Array, how: int) -> Array:
	var o: Array = []
	if l.is_empty():
		return o
	for f in FRAMES:
		var b := PackedFloat32Array()
		b.resize(l.size() * 12)
		for i in l.size():
			var t: Transform3D
			if how == 1:
				var e: Array = l[i]
				t = (e[0] as CoasterTrack).at(float(e[1]) + LINK * f / FRAMES)
				t.origin += t.basis.y * float(e[2])
			else:
				t = (l[i] as Transform3D) * Transform3D(Basis(Vector3.RIGHT, TAU / 3.0 * f / FRAMES), Vector3.ZERO)
			for r in 3:
				b[i * 12 + r * 4] = t.basis.x[r]
				b[i * 12 + r * 4 + 1] = t.basis.y[r]
				b[i * 12 + r * 4 + 2] = t.basis.z[r]
				b[i * 12 + r * 4 + 3] = t.origin[r]
		o.push_back(b)
	return o


## Läuft, solange die Bahn in Betrieb ist.
func turn(dt: float, speed: float) -> void:
	_t += dt * speed
	for k in 3:
		if (_reel[k] as Array).is_empty():
			continue
		var f := int(_t / LINK * FRAMES) % FRAMES if k == 0 else int(_t * 5.0) % FRAMES
		if f != _shown[k]:
			_shown[k] = f
			([_chain, _wheel, _big][k] as MultiMeshInstance3D).multimesh.buffer = _reel[k][f]
