class_name TrackExtra
extends Coaster
## Eigene Zusatzstrecke an einer festen Bahn (PathRide). Hinten am geraden Stück führt sie hinaus und kommt an dessen Anfang wieder herein.
## Gebaut wird sie mit demselben Baukasten wie die Achterbahnen. Sie steht nicht selbst im Raster, sondern hängt an ihrer Bahn (ride.extra).

var ride: PathRide


static func fits(id: String) -> bool:
	return TrackLook.EXTRA.has(id) and RidePath.tail(id) != Vector2.ZERO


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


## So liegt der „Bahnhof“ der Zusatzstrecke: das gerade Stück auf der Rückseite der Bahn. Außen ist lokal -Z, wie beim echten Bahnhof.
func place_me() -> void:
	origin = ride.origin
	rot = ride.rot
	size = ride.size
	var o := RidePath.of(ride.id)
	var t := RidePath.tail(ride.id)
	var g := Transform3D(Basis(Vector3.UP, ride.rot * PI * 0.5), Building.center_of(ride.origin, ride.size))
	var a := g * o.pos(t.x)
	var b := g * o.pos(t.y)
	var x := (b - a) / 10.0
	var z := g.basis.z.normalized()
	global_transform = Transform3D(Basis(x, Vector3.UP, z), (a + b) * 0.5 + z * 1.6 - Vector3.UP * CoasterTrack.TRACK_Y)


func rebuild() -> void:
	place_me()
	track = CoasterTrack.new(style()).build(global_transform, points)
	track.check(park, self)
	if editing:
		park.make_way(track.soft)
		if park.world.wilds:
			park.world.wilds.follow()
	track.loose = editing and not shut
	_rail.global_transform = Transform3D.IDENTITY
	track.pillars(park, self)
	_rail.mesh = track.mesh() if points.size() > 0 else null
	fun = track.fun


func _place_train(_dt := 0.0, _v := 0.0) -> void:
	pass


func _idle(_dt: float) -> void:
	pass


func evacuate() -> void:
	ride.evacuate()


## Nach dem Laden: neu rechnen und wieder anmelden.
func revive() -> void:
	rebuild()
	finished_track = valid()
	park.update_low(self)
	ride.reroute()


## Fertig gebaut oder abgebrochen: Die Bahn fährt ab jetzt mit oder ohne Umweg.
func settled() -> void:
	if points.is_empty():
		finished_track = false
		if paid > 0:
			Game.earn(paid / 2)
			paid = 0
		_rail.mesh = null
	ride.reroute()


## Die Strecke in den Koordinaten der Bahn, vom Hinaus bis zum Hinein.
func line() -> PackedVector3Array:
	var o := PackedVector3Array()
	var g := Transform3D(Basis(Vector3.UP, ride.rot * PI * 0.5), Building.center_of(ride.origin, ride.size)).affine_inverse()
	for i in range(track.station() + 1, track.pos.size()):
		o.push_back(g * track.pos[i])
	return o


func meters() -> float:
	return track.length - global_transform.basis.x.length() * 10.0
