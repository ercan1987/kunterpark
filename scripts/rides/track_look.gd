class_name TrackLook
extends RefCounted
## Aussehen frei gebauter Strecken: Schienen, Rinnen und Stützen als Daten. Damit sieht eine Zusatzstrecke aus wie ihre Bahn.
## kind: wie sie sich fährt (coaster, mono, river). rib: Querschnitte [Farbe, Glanz, Leuchten, Punkte (x quer, y hoch)…],
## rail: [halbe Spurweite, Schiene, Schwelle, Abstand], post: [Farbe, Farbe 2, Radius], tie: Rohr unter der Schiene.

const M := preload("res://scripts/gfx/models.gd")

static var EXTRA := _extra()


static func _extra() -> Dictionary:
	var water := Color("6fd6fa")
	var o := {
		"flume": {"kind": "river", "rib": [[M.WOOD, 0.2, 0.0, [[-0.8, -0.3], [-0.8, 0.42], [-0.66, 0.42], [-0.66, 0.05]]], [M.WOOD, 0.2, 0.0, [[0.66, 0.05], [0.66, 0.42], [0.8, 0.42], [0.8, -0.3]]], [M.WOOD2, 0.2, 0.0, [[0.8, -0.3], [-0.8, -0.3]]], [water, 0.95, 0.12, [[-0.66, 0.08], [0.66, 0.08]]]], "post": [M.WOOD, M.WOOD2, 0.12]},
		"raft": {"kind": "river", "rib": [[M.WOOD, 0.1, 0.0, [[-1.35, -0.6], [-1.3, 0.3], [-1.02, 0.3], [-0.95, -0.1]]], [M.WOOD, 0.1, 0.0, [[0.95, -0.1], [1.02, 0.3], [1.3, 0.3], [1.35, -0.6], [-1.35, -0.6]]], [water, 0.95, 0.12, [[-1.0, 0.0], [1.0, 0.0]]]], "post": [M.WOOD, M.WOOD2, 0.26]},
		"mouse": {"kind": "coaster", "rail": [0.36, M.CORAL, M.CREAM, 0.8], "post": [M.SUN, M.WHITE, 0.1]},
		"train": {"kind": "mono", "rib": [[M.STONE.lerp(M.CREAM, 0.4), 0.1, 0.0, [[-0.62, -0.12], [-0.45, -0.08], [0.45, -0.08], [0.62, -0.12], [-0.62, -0.12]]]], "rail": [0.3, Color("8d97b8"), M.WOOD2, 0.6], "post": [M.WOOD, M.WOOD2, 0.16]},
		"cycle": {"kind": "mono", "rail": [0.32, M.PINK, M.WHITE, 0.9], "post": [M.WHITE, M.SKY, 0.13]},
		"caravan": {"kind": "mono", "rib": [[Color("e3b36c"), 0.1, 0.0, [[-0.75, -0.2], [-0.7, 0.0], [-0.5, 0.03], [0.5, 0.03], [0.7, 0.0], [0.75, -0.2], [-0.75, -0.2]]]], "post": [Color("d3a061"), Color("c08c50"), 0.34]},
		"pyramid": {"kind": "coaster", "rib": [[Color("b98a54"), 0.1, 0.0, [[-0.34, -0.10], [0.34, -0.10]]]], "rail": [0.36, M.GOLD, M.WOOD2, 0.62], "post": [Color("e0b878"), Color("c99a5c"), 0.2]},
		"oasis": {"kind": "river", "rib": [[Color("e6c28a"), 0.1, 0.0, [[-0.98, -0.42], [-0.94, 0.34], [-0.72, 0.34], [-0.70, 0.0]]], [Color("e6c28a"), 0.1, 0.0, [[0.70, 0.0], [0.72, 0.34], [0.94, 0.34], [0.98, -0.42], [-0.98, -0.42]]], [Color("5fd0dc"), 0.95, 0.12, [[-0.71, 0.10], [0.71, 0.10]]]], "post": [Color("e0b878"), Color("c99a5c"), 0.2]},
		"bob": {"kind": "coaster", "rib": [[Color("bfe6f7"), 0.9, 0.0, [[-0.62, 0.34], [-0.52, 0.06], [-0.24, -0.06], [0.24, -0.06], [0.52, 0.06], [0.62, 0.34]]], [M.WHITE, 0.2, 0.0, [[0.62, 0.34], [0.74, 0.36], [0.7, -0.1], [-0.7, -0.1], [-0.74, 0.36], [-0.62, 0.34]]]], "post": [M.CORAL, M.WHITE, 0.14]},
		"husky": {"kind": "mono", "rib": [[Color("f4f9ff"), 0.12, 0.0, [[-1.1, -0.3], [-1.02, 0.20], [-0.84, 0.26], [-0.62, 0.0]]], [Color("f4f9ff"), 0.12, 0.0, [[0.62, 0.0], [0.84, 0.26], [1.02, 0.20], [1.1, -0.3], [-1.1, -0.3]]], [Color("cfeaf7"), 0.88, 0.0, [[-0.64, 0.01], [0.64, 0.01]]]], "post": [M.WOOD, M.WOOD2, 0.16]},
		"ape": {"kind": "coaster", "rail": [0.36, Color("e8b83c"), Color("8a5a34"), 0.62], "post": [Color("9cc24a"), Color("7da63a"), 0.13]},
		"croc": {"kind": "river", "rib": [[Color("dcb878"), 0.08, 0.0, [[-1.3, -0.4], [-1.06, 0.06], [-0.88, 0.09], [-0.80, -0.16]]], [Color("dcb878"), 0.08, 0.0, [[0.80, -0.16], [0.88, 0.09], [1.06, 0.06], [1.3, -0.4], [-1.3, -0.4]]], [Color("3fae9a"), 0.95, 0.10, [[-0.84, -0.12], [0.84, -0.12]]]], "post": [Color("8a7a62"), Color("76684f"), 0.3]},
		"falls": {"kind": "river", "rib": [[Color("8d8373"), 0.1, 0.0, [[-0.90, -0.40], [-0.90, 0.24], [-0.66, 0.24], [-0.62, -0.10]]], [Color("8d8373"), 0.1, 0.0, [[0.62, -0.10], [0.66, 0.24], [0.90, 0.24], [0.90, -0.40], [-0.90, -0.40]]], [Color("3fae9a"), 0.95, 0.12, [[-0.64, -0.05], [0.64, -0.05]]]], "post": [Color("8d8373"), Color("7a7061"), 0.26]},
		"storm": {"kind": "coaster", "rail": [0.36, M.GOLD, Color("6a6f9c"), 0.62], "post": [Color("e6e2f5"), Color("cfc8ea"), 0.15]},
		"drake": {"kind": "mono", "puff": Color("fbfaff"), "rail": [0.3, Color("ffd9ec"), Color("d8c8f5"), 1.2], "post": [Color("fbfaff"), Color("e8def8"), 0.2]},
		"comet": {"kind": "coaster", "rib": [[Color("ff7a7a"), 0.6, 0.12, [[-0.48, -0.02], [-0.32, -0.02]]], [Color("ffb45c"), 0.6, 0.12, [[-0.32, -0.02], [-0.16, -0.02]]], [Color("ffe873"), 0.6, 0.12, [[-0.16, -0.02], [0.0, -0.02]]], [Color("86d67a"), 0.6, 0.12, [[0.0, -0.02], [0.16, -0.02]]], [Color("6fb8f5"), 0.6, 0.12, [[0.16, -0.02], [0.32, -0.02]]], [Color("b48cf0"), 0.6, 0.12, [[0.32, -0.02], [0.48, -0.02]]], [M.WHITE, 0.5, 0.0, [[0.48, -0.02], [0.48, -0.14], [-0.48, -0.14], [-0.48, -0.02]]]], "post": [M.WHITE, Color("cdbdf5"), 0.13]},
		"moby": {"kind": "coaster", "rail": [0.30, Color("ff8f7a"), Color("fdeee0"), 0.85], "post": [Color("ff8f7a"), Color("ffb09c"), 0.14]},
		"turtles": {"kind": "river", "rib": [[Color("7fd8ea"), 0.9, 0.18, [[-0.95, 0.10], [-0.62, -0.06], [0.0, -0.12], [0.62, -0.06], [0.95, 0.10]]], [Color("2fa8a0"), 0.5, 0.0, [[0.95, 0.10], [0.80, -0.22], [0, -0.34], [-0.80, -0.22], [-0.95, 0.10]]]], "post": [Color("7d93a6"), Color("6b8194"), 0.24]},
		"subs": {"kind": "mono", "rail": [0.34, M.GOLD, Color("a98a63"), 0.9], "post": [Color("7d93a6"), Color("6b8194"), 0.2]},
		"trex": {"kind": "coaster", "rail": [0.30, Color("b5643c"), Color("7a5234"), 0.85], "post": [Color("8a6a4a"), Color("74583c"), 0.15]},
		"lavaboat": {"kind": "river", "rib": [[Color("5c4a46"), 0.1, 0.0, [[-0.98, -0.42], [-0.98, 0.20], [-0.74, 0.20], [-0.70, -0.16]]], [Color("5c4a46"), 0.1, 0.0, [[0.70, -0.16], [0.74, 0.20], [0.98, 0.20], [0.98, -0.42], [-0.98, -0.42]]], [Color("ff7a2b"), 0.7, 0.75, [[-0.72, -0.02], [0.72, -0.02]]]], "post": [Color("5c4a46"), Color("4a3a38"), 0.28]},
		"toytrain": {"kind": "coaster", "rail": [0.30, Color("e8434a"), Color("d9975a"), 0.85], "post": [Color("fffaf4"), Color("e8434a"), 0.15]},
		"cocoaride": {"kind": "river", "rib": [[Color("d9975a"), 0.1, 0.0, [[-0.98, -0.42], [-0.98, 0.20], [-0.76, 0.20], [-0.72, -0.16]]], [Color("d9975a"), 0.1, 0.0, [[0.72, -0.16], [0.76, 0.20], [0.98, 0.20], [0.98, -0.42], [-0.98, -0.42]]], [Color("a86f48"), 0.85, 0.10, [[-0.74, -0.02], [0.74, -0.02]]]], "post": [Color("fffaf4"), Color("e8434a"), 0.2]},
		"ghosttrain": {"kind": "coaster", "rail": [0.30, Color("7cb33a"), Color("8467ac"), 0.85], "post": [Color("9d7dc0"), Color("8467ac"), 0.15]},
		"slimetub": {"kind": "river", "rib": [[Color("9d7dc0"), 0.1, 0.0, [[-0.98, -0.42], [-0.98, 0.20], [-0.76, 0.20], [-0.72, -0.16]]], [Color("9d7dc0"), 0.1, 0.0, [[0.72, -0.16], [0.76, 0.20], [0.98, 0.20], [0.98, -0.42], [-0.98, -0.42]]], [Color("9be04a"), 0.85, 0.35, [[-0.74, -0.02], [0.74, -0.02]]]], "post": [Color("9d7dc0"), Color("8467ac"), 0.2]},
		"raptors": {"kind": "mono", "rib": [[Color("c79a62"), 0.08, 0.0, [[-0.98, -0.4], [-0.82, -0.015], [0.82, -0.015], [0.98, -0.4], [-0.98, -0.4]]]], "post": [Color("8a6a4a"), Color("74583c"), 0.2]},
	}
	return o


## Strecke zeichnen. from: ab hier, das Stück davor gehört schon zum Modell der Bahn.
static func mesh(t: CoasterTrack, look: Dictionary, from: int) -> ArrayMesh:
	var a := [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array(), PackedInt32Array()]
	var cnt := t.pos.size()
	var end := t.seg[cnt - 1] if t.loose else -1
	var red := Color("ff3344")
	var pale := Color("c9cfe0")
	var tint := func(i: int, c: Color) -> Color: return red if t.bad[i] else pale if t.seg[i] == end else c
	for e: Array in look.get("rib", []):
		var pts: Array = e[3]
		for k in pts.size() - 1:
			var p := Vector2(pts[k][0], pts[k][1])
			var q := Vector2(pts[k + 1][0], pts[k + 1][1])
			var d := (q - p).normalized()
			var nn := Vector2(-d.y, d.x)
			_strip(a, t, from, p, q, nn, e, tint)
	if look.has("rail"):
		var l: Array = look.rail
		for s: float in [-1.0, 1.0]:
			_pipe(a, t, from, Vector2(s * float(l[0]), 0.0), float(look.get("fat", 0.06)), l[1], tint)
		var next := 0.0
		var ds := t.length / cnt
		for i in range(from, cnt):
			next -= ds
			if next > 0.0:
				continue
			next = float(l[3])
			var side := t.tan_[i].cross(t.up[i])
			t._bar(a[0], a[1], a[2], a[3], a[4], t.pos[i] - t.up[i] * 0.07 - side * (float(l[0]) + 0.08), t.pos[i] - t.up[i] * 0.07 + side * (float(l[0]) + 0.08), t.tan_[i], t.up[i], 0.05, tint.call(i, l[2]), 0.0)
	if look.has("tube"):
		_pipe(a, t, from, Vector2(0, look.tube[2]), look.tube[1], look.tube[0], tint)
	if look.has("puff"):
		for i in range(from, cnt, 2):
			_ball(a, t.pos[i] + Vector3(sin(i * 1.7) * 0.25, -0.34 + sin(i * 2.3) * 0.06, cos(i * 1.3) * 0.25), 0.36 + 0.1 * sin(i * 3.1), tint.call(i, look.puff))
	if look.has("post"):
		for p: Array in t.spots_for_posts:
			if look.has("arm"):
				_gallows(a, p[0], p[1], p[2], look.post)
			elif look.has("timber"):
				_trestle(a, p[0], p[1], look.timber)
			else:
				_post(a, p[0], p[1], look.post)
	if look.has("vine"):                                 # Lianen hängen von der Schiene
		for i in range(from, cnt, 5):
			var l := 0.35 + 0.3 * absf(sin(i * 2.7))
			for g: float in [-1.0, 1.0]:
				_drum(a, t.pos[i] + t.tan_[i].cross(t.up[i]) * g * 0.16 - Vector3.UP * l, 0.012, 0.035, l, tint.call(i, look.vine), 0.0)
	if look.has("stars"):
		for i in range(from, cnt, 6):
			_ball(a, t.pos[i] - t.up[i] * 0.34 + t.tan_[i].cross(t.up[i]) * (0.42 if i % 12 == 0 else -0.42), 0.09, tint.call(i, look.stars), 0.9)
	if look.has("puff2"):
		for i in range(from, cnt, 7):
			for g: float in [-0.35, 0.1, 0.4]:
				_ball(a, t.pos[i] + t.tan_[i] * g + Vector3.UP * (0.24 + 0.05 * sin(i + g * 9.0)), 0.24 + 0.05 * sin(i * 1.7 + g * 5.0), tint.call(i, look.puff2))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = a[0]
	arr[Mesh.ARRAY_NORMAL] = a[1]
	arr[Mesh.ARRAY_COLOR] = a[2]
	arr[Mesh.ARRAY_TEX_UV] = a[3]
	arr[Mesh.ARRAY_INDEX] = a[4]
	var m := ArrayMesh.new()
	if (a[0] as PackedVector3Array).size() > 0:
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


## Ein Streifen des Querschnitts, von beiden Seiten sichtbar, wo er nur eine dünne Wand ist.
static func _strip(a: Array, t: CoasterTrack, from: int, p: Vector2, q: Vector2, nn: Vector2, e: Array, tint: Callable) -> void:
	var cnt := t.pos.size()
	var wet: bool = float(e[2]) > 0.05 and float(e[1]) > 0.6
	for i in range(from, cnt):
		var j := (i + 1) % cnt
		var first: int = a[0].size()
		for k: int in [i, j]:
			var side := t.tan_[k].cross(t.up[k])
			a[0].push_back(t.pos[k] + side * p.x + t.up[k] * p.y)
			a[0].push_back(t.pos[k] + side * q.x + t.up[k] * q.y)
			var wn := (side * nn.x + t.up[k] * nn.y).normalized()
			a[1].push_back(wn)
			a[1].push_back(wn)
		var c: Color = e[0]
		if wet:
			c = c.lerp(Color.WHITE, clampf(-t.tan_[i].y * 2.4, 0.0, 0.85) * (1.0 if i % 2 == 0 else 0.6))
		elif (i / 2) % 2 == 1:
			c = c.darkened(0.05)
		c = tint.call(i, c)
		var glow: float = 1.0 if t.bad[i] else float(e[2])
		for k in 4:
			a[2].push_back(c)
			a[3].push_back(Vector2(e[1], glow))
		var v: PackedVector3Array = a[0]
		var o := (v[first + 2] - v[first]).cross(v[first + 1] - v[first]).dot(a[1][first]) > 0.0
		a[4].append_array([first, first + 1, first + 2, first + 1, first + 3, first + 2] if o else [first, first + 2, first + 1, first + 1, first + 2, first + 3])


static func _pipe(a: Array, t: CoasterTrack, from: int, at: Vector2, r: float, col: Color, tint: Callable) -> void:
	var cnt := t.pos.size()
	var first: int = a[0].size()
	var sides := 6
	for i in range(from, cnt + 1):
		var k := i % cnt
		var u := t.up[k]
		var s := t.tan_[k].cross(u)
		var o := t.pos[k] + s * at.x + u * at.y
		var c: Color = tint.call(k, col.lerp(Color("ff9fd0"), 0.45) if t.lift[k] == 1 else col)
		for y in sides + 1:
			var nn := s * cos(TAU * y / sides) + u * sin(TAU * y / sides)
			a[0].push_back(o + nn * r)
			a[1].push_back(nn)
			a[2].push_back(c)
			a[3].push_back(Vector2(0.6, 1.0 if t.bad[k] else 0.0))
	var w := sides + 1
	for i in cnt - from:
		for y in sides:
			var q := first + i * w + y
			a[4].append_array([q, q + w, q + 1, q + 1, q + w, q + w + 1])


## Stütze vom Boden bis unter die Strecke, abwechselnd in zwei Farben.
static func _post(a: Array, p: Vector3, yaw: float, look: Array) -> void:
	var r: float = float(look[2]) * (1.0 + maxf(0.0, p.y - 10.0) * 0.03)
	var y := 0.0
	var k := 0
	var piece := 0.9 if p.y < 16.0 else 1.5
	while y < p.y:
		var h := minf(piece, p.y - y)
		_drum(a, Vector3(p.x, y, p.z), r * (1.5 if k == 0 else 1.0), r, h, look[k % 2], yaw)
		y += piece
		k += 1


## Mast neben der Strecke mit einem Arm darüber, darunter hängen die Wagen frei.
static func _gallows(a: Array, p: Vector3, yaw: float, g: float, look: Array) -> void:
	var side := Vector3(cos(yaw), 0, -sin(yaw)) * g
	var foot := p + side * 1.7
	var top := p.y + 0.75
	_post(a, Vector3(foot.x, top, foot.z), yaw, look)
	_beam(a, Vector3(foot.x, top - 0.12, foot.z), Vector3(p.x, p.y + 0.52, p.z), float(look[2]) * 0.8, look[1])
	_beam(a, Vector3(p.x, p.y + 0.56, p.z), Vector3(p.x, p.y + 0.36, p.z), float(look[2]) * 0.6, look[1])
	_beam(a, Vector3(foot.x, top - 1.0, foot.z), Vector3(foot.x, top - 0.1, foot.z) - side * 0.95, float(look[2]) * 0.5, look[0])


## Holzgerüst: zwei schräge Beine, Querhölzer und Kreuze.
static func _trestle(a: Array, p: Vector3, yaw: float, c: Color) -> void:
	var side := Vector3(cos(yaw), 0, -sin(yaw))
	var h := p.y
	var at := func(g: float, y: float) -> Vector3: return Vector3(p.x, y, p.z) + side * g * lerpf(0.5 + h * 0.06, 0.5, y / maxf(h, 0.1))
	for g: float in [-1.0, 1.0]:
		_beam(a, at.call(g, 0.0), at.call(g, h), 0.075 + maxf(0.0, h - 10.0) * 0.002, c)
	var y := 0.0
	var k := 0
	var bay := 1.5 if h < 15.0 else 2.6
	while y < h - 0.5:
		var y2 := minf(h, y + bay)
		_beam(a, at.call(-1.0, y2), at.call(1.0, y2), 0.055, c.lightened(0.08))
		_beam(a, at.call(-1.0 if k % 2 == 0 else 1.0, y), at.call(1.0 if k % 2 == 0 else -1.0, y2), 0.045, c.darkened(0.1))
		y += bay
		k += 1


static func _beam(a: Array, p: Vector3, q: Vector3, r: float, c: Color) -> void:
	var f := (q - p).normalized()
	var s := f.cross(Vector3.UP if absf(f.y) < 0.9 else Vector3.RIGHT).normalized()
	var u := s.cross(f)
	var first: int = a[0].size()
	for i in 5:
		var w := TAU * i / 4.0 + PI * 0.25
		var n := s * cos(w) + u * sin(w)
		for e: Vector3 in [p, q]:
			a[0].push_back(e + n * r * 1.3)
			a[1].push_back(n)
			a[2].push_back(c)
			a[3].push_back(Vector2(0.2, 0.0))
	for i in 4:
		var k := first + i * 2
		a[4].append_array([k, k + 1, k + 2, k + 1, k + 3, k + 2])


static func _drum(a: Array, p: Vector3, r0: float, r1: float, h: float, c: Color, yaw: float) -> void:
	var first: int = a[0].size()
	for i in 9:
		var w := TAU * i / 8.0 + yaw
		var d := Vector3(cos(w), 0, sin(w))
		for e: Array in [[r0, 0.0], [r1, h]]:
			a[0].push_back(p + d * float(e[0]) + Vector3.UP * float(e[1]))
			a[1].push_back(d)
			a[2].push_back(c)
			a[3].push_back(Vector2(0.35, 0.0))
	for i in 8:
		var q := first + i * 2
		a[4].append_array([q, q + 2, q + 1, q + 1, q + 2, q + 3])


static func _ball(a: Array, p: Vector3, r: float, c: Color, glow := 0.0) -> void:
	var first: int = a[0].size()
	for y in 5:
		var v := PI * y / 4.0
		for x in 8:
			var u := TAU * x / 7.0
			var n := Vector3(cos(u) * sin(v), cos(v), sin(u) * sin(v))
			a[0].push_back(p + n * r * Vector3(1.0, 0.75, 1.0))
			a[1].push_back(n)
			a[2].push_back(c)
			a[3].push_back(Vector2(0.1, glow))
	for y in 4:
		for x in 7:
			var q := first + y * 8 + x
			a[4].append_array([q, q + 1, q + 8, q + 1, q + 9, q + 8])
