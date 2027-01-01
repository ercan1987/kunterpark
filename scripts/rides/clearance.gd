class_name Clearance
extends RefCounted
## Wo ist schon etwas? Karte aller Bauten (Höhe je Quadratmeter, mit allem was schwingt, aus Bulk) und aller Züge samt Schienen
## (Raster aus kleinen Würfeln). Jede Strecke hält davon Abstand, damit man beim Mitfahren nie durch etwas hindurchfährt.

const W := 208                     ## so groß ist die Karte in Metern
const X0 := 104
const Z0 := 168
const V := 0.6                     ## Kantenlänge der Würfel, zugleich der kleinste Abstand

var hard := PackedFloat32Array()   ## Höhe der Bauten je Feld
var own := {}                      ## Feld -> Höhe des eigenen Gebäudes
var soft := {}                     ## Feld -> [[Deko, Höhe] …], die Platz macht
var rails := {}                    ## Würfel, durch die ein anderer Zug fährt oder die Schiene führt
var _key := 0
var _for: Variant = null

static var _kept: Clearance


static func field(x: float, z: float) -> int:
	return clampi(floori(x) + X0, 0, W - 1) + clampi(floori(z) + Z0, 0, W - 1) * W


static func cube(p: Vector3) -> int:
	return floori(p.x / V) + 1024 + (floori(p.z / V) + 1024) * 2048 + (floori(p.y / V) + 64) * 4194304


## Querschnitt des Zuges als Punkte (quer, hoch), eng genug für die Würfel.
static func shape(style: String, step := V) -> PackedVector2Array:
	var c := Bulk.car(style)
	var w: float = maxf(c[0], 0.95 if style == "river" else 0.55)
	var o := PackedVector2Array()
	var nx := ceili(w * 2.0 / step)
	var ny := ceili((float(c[2]) - float(c[1])) / step)
	for j in ny + 1:
		for i in nx + 1:
			o.push_back(Vector2(lerpf(-w, w, float(i) / nx), lerpf(c[1], c[2], float(j) / ny)))
	return o


## Karte für diese Strecke. Solange sich im Park nichts ändert, bleibt sie liegen.
static func of(park: Park, co: Building) -> Clearance:
	var ride: Building = (co as TrackExtra).ride if co is TrackExtra else co
	var k := hash(co.get_instance_id())
	if park.lifted:
		k += int(park.lifted.get_instance_id() % 1000003)
	for b in park.buildings:
		k = (k * 31 + int(b.get_instance_id() % 1000003) + b.origin.x * 7 + b.origin.y * 1009 + b.rot * 5 + ((b as Ride).tall if b is Ride else 0)) & 0xFFFFFFFFFFFF
	for t in park.tracks():
		if t != co and t.track:
			k = (k * 31 + int(t.track.get_instance_id() % 1000003) + int(t.finished_track)) & 0xFFFFFFFFFFFF
	if _kept and _kept._key == k and is_same(_kept._for, co):
		return _kept
	var m := Clearance.new()
	m._key = k
	m._for = co
	m.hard.resize(W * W)
	for b in park.buildings:
		if b == park.lifted:
			continue
		if b == ride:
			Bulk.each(b, func(x: int, z: int, h: float) -> void: m.own[field(x, z)] = h)
		elif Park.gives_way(b):
			Bulk.each(b, func(x: int, z: int, h: float) -> void:
				var f := field(x, z)
				if not m.soft.has(f):
					m.soft[f] = []
				m.soft[f].push_back([b, h]))
		else:
			Bulk.each(b, func(x: int, z: int, h: float) -> void:
				var f := field(x, z)
				m.hard[f] = maxf(m.hard[f], h))
	for t in park.tracks():
		if t != co and not _held(park, t) and t.track and t.finished_track and not t.points.is_empty():
			t.track.fill(m.rails)
	_kept = m
	return m


## Gehört diese Strecke zu dem Bau, der gerade versetzt wird?
static func _held(park: Park, t: Coaster) -> bool:
	return park.lifted != null and (t == park.lifted or t is TrackExtra and (t as TrackExtra).ride == park.lifted)


## Fährt über diesem Platz schon ein Zug so tief, dass ein Bau dort hineinragen würde?
static func under(park: Park, id: String, at: Vector3, turn: float, tall := 1, except: Building = null) -> bool:
	var e := Bulk.of(id, tall)
	if e.is_empty():
		return false
	var hit := [false]
	var r := float(maxi(e[0], e[1])) * 0.5 + 2.0
	for t in park.tracks():
		if t == except or t is TrackExtra and (t as TrackExtra).ride == except or _held(park, t) or t.track == null or not t.track.box().grow(1.0).intersects(AABB(at - Vector3(r, 1, r), Vector3(r * 2.0, 99, r * 2.0))):
			continue
		var low := t.track.floor_map()
		Bulk.lay(e, at, turn, func(x: int, z: int, h: float) -> void:
			if h + 0.2 > float(low.get(field(x, z), INF)):
				hit[0] = true)
		if hit[0]:
			return true
	return false
