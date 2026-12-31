class_name CoasterTrack
extends RefCounted
## Rechnet aus ein paar Punkten eine geschlossene, glatte Strecke mit Schräglage,
## Loopings und passendem Tempo. Ein zu langsamer Zug bekommt automatisch Lift
## oder Turbo, damit jede gebaute Bahn auch wirklich fährt.

const DS := 0.5
const STATION_Z := -1.6        ## Gleis im Bahnhof, relativ zur Bauteilmitte
const TRACK_Y := 0.9
const LOOP_R := 2.7
const CLEAR := 2.7            ## ab dieser Höhe passt ein Weg darunter

var pos := PackedVector3Array()
var up := PackedVector3Array()
var tan_ := PackedVector3Array()
var vel := PackedFloat32Array()
var in_loop := PackedByteArray()
var lift := PackedByteArray()
var bad := PackedByteArray()
var length := 0.0
var bad_count := 0
var soft := {}                 ## Bäume und andere kleine Deko, die dieser Strecke Platz machen
var loose := false             ## im Baukasten: der Rückweg ist noch nicht gelegt und bleibt grau
var max_h := 0.0
var max_v := 0.0
var loops := 0
var drops := 0
var fun := 50.0
var parts: Array = []          ## Urteil je Punkt: [Name, erreicht, möglich, Tipp], siehe TrackJudge
var faults: Array = []         ## Abzüge: [Name, Punkte, Tipp]
var spots: Array = []          ## Stellen zum Verbessern: [Index, "dull" | "rough" | "slow"]
var way := PackedVector3Array() ## nur Zusatzstrecke: ihre genaue Linie vom offenen Ende bis zum anderen
var way_in := Vector3.RIGHT
var way_out := Vector3.RIGHT
var _low := {}                 ## Feld -> tiefste Stelle, siehe lowest()
var duration := 20.0
var style := "coaster"         ## Schlüssel in Coaster.SKIN
var kind := "coaster"          ## wie sie sich fährt: coaster, mono oder river
var high := TRACK_Y            ## Schienenhöhe im Bahnhof
var drop := 0.0                ## so weit hängen die Wagen unter der Schiene
var low_y := 0.6
var launch := false            ## Katapultstart
var easy := false              ## gemütlich: fährt nie richtig schnell
var extra := false             ## Zusatzstrecke an einer festen Bahn
var own_top := 5.6             ## so hoch muss die Strecke über das eigene Gebäude hinweg
var spots_for_posts: Array = [] ## [Ort, Richtung] der Stützen, wenn TrackLook sie zeichnet
var _st := 10.0                ## Länge des Bahnhofs
var seg := PackedInt32Array()  ## zu welchem Abschnitt gehört die Stelle (0 = Bahnhof, 1 = bis Punkt 0 …)


func _init(s := "coaster") -> void:
	style = s
	kind = Coaster.skin_for(s).get("kind", s)
	if CoasterTypes.has(s):
		var t: Dictionary = CoasterTypes.T[s]
		high = float(t.get("y", TRACK_Y))
		drop = float(t.get("drop", 0.0))
		low_y = float(t.get("floor", 1.4)) - 0.8
		launch = t.get("launch", false)
		easy = t.get("easy", false)
	if s.begins_with("ext_"):
		extra = true
		own_top = float(Catalog.item(s.substr(4)).h) + 0.6


func station() -> int:
	return int(_st / DS)


static func entry(xf: Transform3D, y := TRACK_Y) -> Vector3:
	return xf * Vector3(-5.0, y, -1.6)


static func exit(xf: Transform3D, y := TRACK_Y) -> Vector3:
	return xf * Vector3(5.0, y, -1.6)


func build(xf: Transform3D, pts: Array) -> CoasterTrack:
	var fwd := (xf.basis * Vector3.RIGHT).normalized()
	var k: Array[Vector3] = []
	var d: Array[Vector3] = []
	var is_loop: Array[bool] = [false, false]
	if extra:                              # die feste Bahn ist hinten offen: hier hinaus und dort wieder herein
		var l := RidePath.leads(style.substr(4))
		for e: Array in [l[3], l[0], l[1]]:
			k.push_back(xf * (e[0] as Vector3))
			d.push_back((xf.basis * (e[1] as Vector3)).normalized())
		is_loop.push_back(false)
	else:
		k = [entry(xf, high), exit(xf, high)]
		d = [fwd, fwd]
	_st = k[0].distance_to(k[1])
	var ground := minf(low_y, minf(k[0].y, k[1].y))
	var own := k.size()
	for q: Dictionary in pts:
		k.push_back(q.p)
		d.push_back(Vector3.ZERO)
		is_loop.push_back(q.loop)
	if extra:
		var e: Array = RidePath.leads(style.substr(4))[2]
		k.push_back(xf * (e[0] as Vector3))
		d.push_back((xf.basis * (e[1] as Vector3)).normalized())
		is_loop.push_back(false)
	var n := k.size()
	for i in range(own, own + pts.size()):
		var a := (k[i] - k[i - 1]).normalized()
		var b := (k[(i + 1) % n] - k[i]).normalized()
		var t := a + b
		if t.length() < 0.15:
			t = a.cross(Vector3.UP)
		if is_loop[i]:
			t.y = 0.0
			if t.length() < 0.1:
				t = fwd
		d[i] = t.normalized()
	# grobe Abtastung
	var raw := PackedVector3Array()
	var rup := PackedVector3Array()
	var rseg := PackedInt32Array()
	loops = 0
	for i in n:
		var p0 := k[i]
		var d0 := d[i]
		if is_loop[i]:
			loops += 1
			var side := d0.cross(Vector3.UP).normalized()
			var nx := k[(i + 1) % n]
			if side.dot(nx - p0) < 0.0:
				side = -side
			for j in 40:
				var a := TAU * j / 40.0
				raw.push_back(p0 + d0 * sin(a) * LOOP_R + Vector3.UP * (1.0 - cos(a)) * LOOP_R + side * 1.5 * j / 40.0)
				rup.push_back((-d0 * sin(a) + Vector3.UP * cos(a)).normalized())
				rseg.push_back(i)
			p0 += side * 1.5
		var p1 := k[(i + 1) % n]
		var d1 := d[(i + 1) % n]
		var l := p0.distance_to(p1)
		var steps := maxi(6, int(l * 2.5))
		for j in steps:
			var t := float(j) / steps
			if extra and i == 0:           # das alte Rückstück, davon ist nichts zu sehen
				raw.push_back(p0.lerp(p1, t))
				rup.push_back(Vector3.ZERO)
				rseg.push_back(0)
				continue
			var t2 := t * t
			var t3 := t2 * t
			var p := p0 * (2 * t3 - 3 * t2 + 1) + d0 * l * (t3 - 2 * t2 + t) + p1 * (-2 * t3 + 3 * t2) + d1 * l * (t3 - t2)
			p.y = maxf(p.y, ground)
			raw.push_back(p)
			rup.push_back(Vector3.ZERO)
			rseg.push_back(i)
	if extra:
		way = PackedVector3Array()
		for i in raw.size():
			if rseg[i] > 0:
				way.push_back(raw[i])
				rseg[i] = clampi(rseg[i] - 1, 1, pts.size() + 1)
		way.push_back(k[0])
		way_in = d[0]
		way_out = d[1]
	# gleichmäßig neu abtasten
	var cum := PackedFloat32Array([0.0])
	var rn := raw.size()
	for i in rn:
		cum.push_back(cum[i] + raw[i].distance_to(raw[(i + 1) % rn]))
	length = cum[rn]
	var cnt := maxi(8, int(length / DS))
	pos.resize(cnt)
	up.resize(cnt)
	tan_.resize(cnt)
	vel.resize(cnt)
	in_loop.resize(cnt)
	lift.resize(cnt)
	bad.resize(cnt)
	seg.resize(cnt)
	var ri := 0
	for i in cnt:
		var s := length * i / cnt
		while ri < rn - 1 and cum[ri + 1] < s:
			ri += 1
		var f := (s - cum[ri]) / maxf(0.0001, cum[ri + 1] - cum[ri])
		pos[i] = raw[ri].lerp(raw[(ri + 1) % rn], f)
		var u := rup[ri]
		in_loop[i] = 1 if u != Vector3.ZERO else 0
		up[i] = u.lerp(rup[(ri + 1) % rn], f) if u != Vector3.ZERO and rup[(ri + 1) % rn] != Vector3.ZERO else u
		lift[i] = 0
		bad[i] = 0
		seg[i] = rseg[ri]
	for i in cnt:
		tan_[i] = (pos[(i + 1) % cnt] - pos[(i - 1 + cnt) % cnt]).normalized()
	if extra:
		pos[station()] = k[1]
		tan_[station()] = d[1]
		tan_[0] = d[0]
	_speeds(cnt)
	_bank(cnt)
	TrackJudge.rate(self)
	return self


func _speeds(cnt: int) -> void:
	var ds := length / cnt
	var v := 3.0
	max_v = 0.0
	max_h = 0.0
	drops = 0
	var top := high
	var time := 0.0
	var station := int(_st / ds)
	for i in cnt:
		var dy := pos[(i + 1) % cnt].y - pos[i].y
		if i <= station:
			v = 3.0
		else:
			if in_loop[i] and not in_loop[i - 1] and v < 11.6:
				v = 11.6
				lift[i] = 2
			if kind == "mono":
				v = lerpf(v, 5.6, 0.04)
			else:
				var river := kind == "river"
				var v2 := v * v - (9.0 if river else 18.0) * dy - (0.05 if river else 0.011) * v * v * ds
				v = sqrt(maxf(v2, 0.0))
				var slow := 3.0 if river else 3.4
				if v < slow:
					v = slow
					if dy > (0.04 if river else 0.01):
						lift[i] = 1
				if launch and i < station + int(14.0 / ds):
					v = maxf(v, lerpf(4.0, 14.0, (i - station) * ds / 14.0))
					lift[i] = 2
				v = minf(v, 9.5 if river or easy else 23.0)
			var left := (cnt - i) * ds
			v = minf(v, 3.0 + left * 0.55)
		vel[i] = v
		time += ds / v
		max_v = maxf(max_v, v)
		max_h = maxf(max_h, pos[i].y)
		if pos[i].y > top:
			top = pos[i].y
		elif pos[i].y < top - 2.5:
			drops += 1
			top = pos[i].y
		if dy > 0.0 and pos[i].y < top:
			top = maxf(pos[i].y, top - 0.6)
	duration = time


func _bank(cnt: int) -> void:
	for i in cnt:
		if in_loop[i]:
			continue
		var t := tan_[i]
		var right := t.cross(Vector3.UP)
		if right.length() < 0.05:
			right = up[(i - 1 + cnt) % cnt].cross(t)
		right = right.normalized()
		var dt := (tan_[(i + 3) % cnt] - tan_[(i - 3 + cnt) % cnt]) / (6.0 * DS)
		var bank := clampf(dt.dot(right) * vel[i] * vel[i] / 9.8 * {"mono": 0.5, "river": 0.12}.get(kind, 0.75), -1.1, 1.1)
		up[i] = (Vector3.UP + right * bank).normalized()
	var station := int(_st / DS)
	for pass_ in 6:
		var o := up.duplicate()
		for i in cnt:
			if in_loop[i] or i <= station:
				continue
			up[i] = (o[i] * 2.0 + o[(i + 1) % cnt] + o[(i - 1 + cnt) % cnt]).normalized()
	for i in cnt:
		if i <= station:
			up[i] = Vector3.UP
		up[i] = (up[i] - tan_[i] * up[i].dot(tan_[i])).normalized()


## Prüft, ob etwas im Weg steht. Liefert die Zahl der Problemstellen.
func check(park: Park, own: Building) -> int:
	bad_count = 0
	soft.clear()
	var own_cells := {}
	for c in own.cells():
		own_cells[c] = true
	var cnt := pos.size()
	var station := int(_st / DS) + 1
	for i in cnt:
		bad[i] = 0
		if i <= station:
			continue
		var p := pos[i]
		var c := Park.cell_of(p)
		var b := false
		if not Park.inside(c):
			b = true
		elif not own_cells.has(c):
			var o := park.building_at(c)
			if o != null and Park.gives_way(o):
				if p.y - drop < float(o.def.h) + 0.7:
					soft[o] = true
			elif o != null:
				b = p.y - drop < float(o.def.h) + 0.7
			elif p.y - drop < CLEAR and park.is_path(c):
				b = true
			elif park.low.has(c) and park.low[c] != own and p.y - drop < CLEAR:
				b = true
		elif extra:                            # Zusatzstrecke: über die eigene Bahn hinweg, nur am Anschluss nicht
			b = p.y - drop < own_top and (i - station) * DS > 7.0 and (cnt - i) * DS > 7.0
		elif p.y - drop < 5.6 and i < cnt - 3:
			b = c != Park.cell_of(pos[0]) and c != Park.cell_of(pos[station])
		if not b and i % 2 == 0:                       # auch neben dem Wagen darf kein Ast hängen
			var side := Vector3(tan_[i].z, 0, -tan_[i].x).normalized() * 0.85
			for g: float in [-1.0, 1.0]:
				var n := Park.cell_of(p + side * g)
				if n != c and Park.inside(n) and not own_cells.has(n):
					var o := park.building_at(n)
					if o != null and Park.gives_way(o) and p.y - drop < float(o.def.h) + 0.4:
						soft[o] = true
		if b:
			bad[i] = 1
			bad_count += 1
	return bad_count


func low_cells() -> Dictionary:
	var o := {}
	for p in pos:
		if p.y - drop < CLEAR:
			o[Park.cell_of(p)] = true
	return o


func at(s: float) -> Transform3D:
	var cnt := pos.size()
	var f := fposmod(s, length) / length * cnt
	var i := int(f) % cnt
	var j := (i + 1) % cnt
	f -= floorf(f)
	var t := tan_[i].lerp(tan_[j], f).normalized()
	var u := up[i].lerp(up[j], f)
	u = (u - t * u.dot(t)).normalized()
	return Transform3D(Basis(u.cross(t), u, t), pos[i].lerp(pos[j], f))


func speed_at(s: float) -> float:
	var cnt := pos.size()
	var f := fposmod(s, length) / length * cnt
	var i := int(f) % cnt
	return lerpf(vel[i], vel[(i + 1) % cnt], f - floorf(f))


# --- Modell --------------------------------------------------------------------

## So tief hängt die Strecke über diesem Feld. INF heißt: Hier ist keine.
func lowest(c: Vector2i) -> float:
	if _low.is_empty():
		for p in pos:
			var k := Park.cell_of(p)
			_low[k] = minf(p.y - drop, _low.get(k, INF))
	return _low.get(c, INF)


func mesh() -> ArrayMesh:
	var look: Dictionary = Coaster.skin_for(style).get("look", {})
	if not look.is_empty():
		return TrackLook.mesh(self, look, station() if extra else 0)
	if style != "coaster":
		return _channel()
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	var cnt := pos.size()
	var sides := 6
	var cs: Array[Vector2] = []
	for y in sides + 1:
		cs.push_back(Vector2(cos(TAU * y / sides), sin(TAU * y / sides)))
	var red := Color("ff3344")
	var pale := Color("c9cfe0")
	var end := seg[cnt - 1] if loose else -1
	# zwei Schienen und ein Rückenrohr
	for r in 3:
		var ox: float = [-0.38, 0.38, 0.0][r]
		var oy: float = [0.0, 0.0, -0.34][r]
		var rad: float = [0.075, 0.075, 0.15][r]
		var base: Color = [Color("ffc832"), Color("ffc832"), Color("ff6b5e")][r]
		var first := v.size()
		for i in cnt + 1:
			var a := i % cnt
			var u := up[a]
			var s := tan_[a].cross(u)
			var o := pos[a] + s * ox + u * oy
			var col := red if bad[a] else pale if seg[a] == end else (Color("ff9fd0") if lift[a] == 1 and r < 2 else base)
			for q in cs:
				var nn := s * q.x + u * q.y
				v.push_back(o + nn * rad)
				n.push_back(nn)
				c.push_back(col)
				uv.push_back(Vector2(0.6, 1.0 if bad[a] else 0.0))
		var w := sides + 1
		for i in cnt:
			for y in sides:
				var a := first + i * w + y
				ix.append_array([a, a + w, a + 1, a + 1, a + w, a + w + 1])
	# Schwellen
	for i in range(0, cnt, 2):
		var u := up[i]
		var t := tan_[i]
		var s := t.cross(u)
		var turbo := lift[i] == 2 or lift[maxi(0, i - 1)] == 2
		var col := red if bad[i] else pale if seg[i] == end else (Color("5ad1ff") if turbo else Color("fff3d9"))
		var glow := 0.55 if i % 6 == 0 else 0.0
		_bar(v, n, c, uv, ix, pos[i] - u * 0.06 - s * 0.42, pos[i] - u * 0.06 + s * 0.42, t, u, 0.09, col, glow)
		for g: float in [-0.36, 0.36]:
			_bar(v, n, c, uv, ix, pos[i] + s * g - u * 0.05, pos[i] - u * 0.34, t, u, 0.06, col, 0.0)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


## Panoramabahn: ein dicker Balken. Kanufahrt: eine Holzrinne mit Wasser.
func _channel() -> ArrayMesh:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	var cnt := pos.size()
	var river := kind == "river"
	var red := Color("ff3344")
	var end := seg[cnt - 1] if loose else -1
	# Querschnitte: Punkt, Punkt, Farbe hell, Farbe dunkel, Glanz
	var parts: Array = []
	if river:
		var w1 := Color("d9a066")
		var w2 := Color("c08a52")
		var ring := [Vector2(-0.92, 0.42), Vector2(-0.74, 0.42), Vector2(-0.62, -0.12), Vector2(0.62, -0.12), Vector2(0.74, 0.42), Vector2(0.92, 0.42), Vector2(0.78, -0.34), Vector2(-0.78, -0.34)]
		for i in ring.size():
			if i != 2:
				parts.push_back([ring[i], ring[(i + 1) % ring.size()], w1, w2, 0.15])
		parts.push_back([Vector2(-0.71, 0.14), Vector2(0.71, 0.14), Color("6fd6fa"), Color("8fe2ff"), 0.95])
	else:
		var box := [Vector2(-0.3, 0.0), Vector2(0.3, 0.0), Vector2(0.3, -0.5), Vector2(-0.3, -0.5)]
		for i in 4:
			parts.push_back([box[i], box[(i + 1) % 4], Color("fbfdff"), Color("d8ecfb"), 0.45] if i != 2 else [box[i], box[(i + 1) % 4], Color("4aa8f0"), Color("4aa8f0"), 0.4])
		for s: float in [-1.0, 1.0]:
			parts.push_back([Vector2(s * 0.315, -0.16), Vector2(s * 0.315, -0.3), Color("ffc93c"), Color("ffc93c"), 0.4] if s > 0.0 else [Vector2(s * 0.315, -0.3), Vector2(s * 0.315, -0.16), Color("ffc93c"), Color("ffc93c"), 0.4])
	for e: Array in parts:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		var d := (b - a).normalized()
		var nn := Vector2(-d.y, d.x)
		var water: bool = river and e[4] > 0.9
		if water:
			nn = Vector2(0, 1)
		for i in cnt:
			var j := (i + 1) % cnt
			var first := v.size()
			for q in [i, j]:
				var side := tan_[q].cross(up[q])
				v.push_back(pos[q] + side * a.x + up[q] * a.y)
				v.push_back(pos[q] + side * b.x + up[q] * b.y)
				var wn := (side * nn.x + up[q] * nn.y).normalized()
				n.push_back(wn)
				n.push_back(wn)
			var col: Color = red if bad[i] else Color("c9cfe0") if seg[i] == end else e[2] if (i / 2) % 2 == 0 else e[3]
			var glow := 1.0 if bad[i] else 0.0
			if water and not bad[i]:
				# Gischt, wo es bergab geht
				var foam := clampf(-tan_[i].y * 2.6, 0.0, 0.9)
				col = col.lerp(Color.WHITE, foam if i % 2 == 0 else foam * 0.6)
				glow = 0.12
			elif lift[i] == 1 and not bad[i] and not water:
				col = col.lerp(Color("ff9fd0"), 0.5)
			for q in 4:
				c.push_back(col)
				uv.push_back(Vector2(e[4], glow))
			var o := (v[first + 2] - v[first]).cross(v[first + 1] - v[first]).dot(n[first]) > 0.0
			ix.append_array([first, first + 1, first + 2, first + 1, first + 3, first + 2] if o else [first, first + 2, first + 1, first + 1, first + 2, first + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


func _bar(v: PackedVector3Array, n: PackedVector3Array, c: PackedColorArray, uv: PackedVector2Array, ix: PackedInt32Array, a: Vector3, b: Vector3, t: Vector3, _u: Vector3, w: float, col: Color, glow: float) -> void:
	var d := (b - a).normalized()
	var e := d.cross(t).normalized()
	var f := e.cross(d).normalized()
	for k in 4:
		var nn: Vector3 = [e, f, -e, -f][k]
		var o: Vector3 = [f, -e, -f, e][k]
		var first := v.size()
		for q: Vector3 in [a + (nn + o) * w, a + (nn - o) * w, b + (nn + o) * w, b + (nn - o) * w]:
			v.push_back(q)
			n.push_back(nn)
			c.push_back(col)
			uv.push_back(Vector2(0.4, glow))
		# Vorderseite ist im Uhrzeigersinn
		if (v[first + 2] - v[first]).cross(v[first + 1] - v[first]).dot(nn) > 0.0:
			ix.append_array([first, first + 1, first + 2, first + 1, first + 3, first + 2])
		else:
			ix.append_array([first, first + 2, first + 1, first + 1, first + 2, first + 3])


## Stützen als gestapelte 1-m-Stücke.
func pillars(park: Park, own: Building) -> Array:
	spots_for_posts.clear()
	var segs := []
	var feet := []
	var cnt := pos.size()
	var station := int(_st / DS) + 2
	var skin: Dictionary = Coaster.skin_for(style)
	var step: int = 4 if skin.get("look", {}).has("timber") else 5 if extra else 9
	var arm: bool = skin.get("look", {}).has("arm")
	var i := station + 4
	while i < cnt - 3:
		var p := pos[i]
		var ok := in_loop[i] == 0 and up[i].y > 0.45 and p.y > 0.9
		if ok:
			var c := Park.cell_of(p)
			if not Park.inside(c) or park.is_path(c) or park.building_at(c) != null and not Park.gives_way(park.building_at(c)):
				ok = false
			else:
				for j in cnt:
					var q := pos[j]
					if q.y < p.y - 0.8 and Vector2(q.x - p.x, q.z - p.z).length_squared() < 1.7:
						ok = false
						break
		if not ok:
			i += 1
			continue
		var h := p.y - (0.34 if kind == "river" else 0.48 if kind == "mono" else 0.4)
		var turn := Basis(Vector3.UP, atan2(tan_[i].x, tan_[i].z))
		var g := 0.0
		if arm:                                # Galgen: Der Mast steht neben der Strecke, dort muss auch Platz sein
			var side := Vector3(tan_[i].z, 0, -tan_[i].x).normalized() * 1.7
			for f: float in [1.0, -1.0]:
				var c2 := Park.cell_of(p + side * f)
				if g == 0.0 and Park.inside(c2) and not park.is_path(c2) and (park.building_at(c2) == null or Park.gives_way(park.building_at(c2))):
					g = f
			if g == 0.0:
				i += 1
				continue
		spots_for_posts.push_back([Vector3(p.x, h, p.z), atan2(tan_[i].x, tan_[i].z), g, p.y])
		var y := h
		while y > 0.0:
			var l := minf(1.0, y)
			segs.push_back(Transform3D(turn * Basis.from_scale(Vector3(1, l, 1)), Vector3(p.x, y - l, p.z)))
			y -= 1.0
		feet.push_back(Transform3D(turn, Vector3(p.x, 0, p.z)))
		i += step
	return [segs, feet]


## Zauberstab: denkt sich eine passende Strecke aus. Erst freie Entwürfe in vielen
## Größen, dann wird der beste so lange zurechtgerückt, bis nichts mehr im Weg ist.
static func magic(coaster: Coaster) -> Array:
	var xf := coaster.global_transform
	var home: Array = []
	if coaster is TrackExtra:              # hinter der Bahn, und zum Schluss gerade auf das offene Ende zu
		xf = xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.0 - float(coaster.def.d)))
		home = [{"p": coaster.way_in() - coaster.dir_in() * 6.5 + Vector3.UP * 0.4, "loop": false}]
	var best := []
	var best_score := -INF
	var good := 0
	for tries in 40:
		var tight := clampf((tries - 10) / 25.0, 0.0, 1.0)
		var sl := randf_range(0.75, 1.5) * lerpf(1.0, 0.35, tight * randf())
		var sr := randf_range(0.75, 1.5) * lerpf(1.0, 0.35, tight * randf())
		var sz := randf_range(0.7, 1.7) * lerpf(1.0, 0.8, tight)
		var hs := [randf_range(6, 11), randf_range(3.5, 6), randf_range(6, 9), 1.4, randf_range(4, 7), randf_range(3, 5)]
		var ps := [Vector3(5 + 5.5 * sr, 0, -5 * sz), Vector3(3 + 5 * sr, 0, -11.5 * sz), Vector3(1.5, 0, -14.5 * sz), Vector3(-1 - 4 * sl, 0, -11 * sz), Vector3(-5 - 5.5 * sl, 0, -11 * sz), Vector3(-6 - 5.5 * sl, 0, -4.5 * sz)]
		if tries % 3 == 1:
			ps.insert(3, Vector3(-1.5 * sl, 0, -7.5 * sz))
			hs.insert(3, randf_range(3.2, 5.5))
		match Coaster.skin_for(coaster.style()).get("kind", coaster.style()):
			"mono": hs = hs.map(func(h: float) -> float: return 3.2 + minf(h, 9.0) * 0.32)
			"river": hs = [randf_range(5.5, 8.0), randf_range(5.0, 6.5), randf_range(2.2, 3.2), randf_range(3.4, 4.6), randf_range(3.0, 3.8), randf_range(1.4, 2.2), 1.4].slice(0, hs.size())
		var pts := []
		for i in ps.size():
			var p: Vector3 = xf * ps[i]
			p.y = maxf(hs[i], coaster.floor_y())
			pts.push_back({"p": _clamp(p), "loop": hs[i] < 2.0 and coaster.can_loop() and coaster.floor_y() < 9.0})
		pts.append_array(home.duplicate(true))
		var score := _score(coaster, coaster.global_transform, pts)
		if score > best_score:
			best_score = score
			best = pts
		if score > 0.0:
			good += 1
			if good >= 4:
				break
	# Eng? Dann verbessern. Klappt auch das nicht, mit hohen, einfachen Bögen über alles hinweg neu anfangen.
	for start in 7:
		if best_score > 0.0:
			break
		if start > 0:
			best_score = -INF
			for tries in 14:
				var side := -1.0 if tries % 2 == 0 else 1.0
				var w := randf_range(0.8, 1.7)
				var pts := []
				for e: Array in [[8.5, -1.0], [9.0, -8.0], [0.0, -10.5], [-9.0, -8.0], [-8.5, -1.0]]:
					var p: Vector3 = xf * (Vector3(e[0] * side, 0, e[1]) * Vector3(w, 0, randf_range(0.7, 1.5)))
					p.y = maxf(coaster.floor_y(), randf_range(4.5, 9.0))
					pts.push_back({"p": _clamp(p), "loop": false})
				if side < 0.0:
					pts.reverse()
				pts.append_array(home.duplicate(true))
				var score := _score(coaster, coaster.global_transform, pts)
				if score > best_score:
					best_score = score
					best = pts
		for tries in (90 if start == 0 else 50):
			if best_score > 0.0:
				break
			var pts := best.duplicate(true)
			for k in randi_range(1, 2):
				var q: Dictionary = pts.pick_random()
				q.p = _clamp(q.p + Vector3(randf_range(-4, 4), randf_range(-1.5, 3.5), randf_range(-4, 4)))
			for q2: Dictionary in pts:
				q2.p.y = maxf(q2.p.y, coaster.floor_y())
			var score := _score(coaster, coaster.global_transform, pts)
			if score >= best_score:
				best_score = score
				best = pts
	if best_score <= 0.0:
		return best
	# noch ein bisschen Feinschliff, aber absichtlich nur bis „Geht so“: Eine tolle Bahn baut man selbst
	var want := randf_range(36.0, 47.0)
	for tries in 110:
		if best_score >= want:
			break
		var pts := best.duplicate(true)
		if randf() < 0.18 and pts.size() < 11:
			var j := randi_range(1, pts.size() - 1)
			pts.insert(j, {"p": _clamp((pts[j - 1].p + pts[j].p) * 0.5 + Vector3(randf_range(-5, 5), randf_range(-3, 4), randf_range(-5, 5))), "loop": false})
		else:
			var q: Dictionary = pts.pick_random()
			q.p = _clamp(q.p + Vector3(randf_range(-4, 4), 0.0 if q.loop else randf_range(-2.5, 3.0), randf_range(-4, 4)))
			if not coaster.can_loop():
				q.p.y = minf(q.p.y, 8.5)
		for q2: Dictionary in pts:
			q2.p.y = maxf(q2.p.y, coaster.floor_y())
		var score := _score(coaster, coaster.global_transform, pts)
		if score > best_score:
			best_score = score
			best = pts
	return best


## Räumt rote Stellen weg: hebt die Punkte daneben an, zur Not rückt sie auch zur Seite.
static func heal(coaster: Coaster) -> bool:
	var xf := coaster.global_transform
	var pts: Array = coaster.points.duplicate(true)
	if pts.is_empty():
		return false
	var best := pts
	var best_n := 99999
	for tries in 60:
		var t := CoasterTrack.new(coaster.style()).build(xf, pts)
		var n := t.check(coaster.park, coaster)
		if n < best_n:
			best_n = n
			best = pts.duplicate(true)
		if n == 0:
			break
		if tries > 16:
			pts = best.duplicate(true)
		var hit := {}
		for i in t.bad.size():
			if t.bad[i]:
				hit[t.seg[i] - 2] = true
				hit[t.seg[i] - 1] = true
		for k: int in hit:
			if k < 0 or k >= pts.size():
				continue
			var q: Vector3 = pts[k].p
			q.y += 0.75
			if tries > 10:
				q += Vector3(randf_range(-3, 3), randf_range(-1, 1.5), randf_range(-3, 3))
			pts[k].p = _clamp(q)
	coaster.points = best
	return best_n == 0


static func _clamp(p: Vector3) -> Vector3:
	return Park.clamp_pos(Vector3(p.x, clampf(p.y, 1.4, 14.0), p.z))


## Über 0 heißt: nichts im Weg. Zu enge Knicke zählen als schlecht.
static func _score(coaster: Coaster, xf: Transform3D, pts: Array) -> float:
	for i in range(1, pts.size()):
		if (pts[i].p as Vector3).distance_to(pts[i - 1].p) < 4.0:
			return -900.0
	var t := CoasterTrack.new(coaster.style()).build(xf, pts)
	var nbad := t.check(coaster.park, coaster)
	return t.fun if nbad == 0 else -float(nbad)
