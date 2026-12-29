class_name Cams
extends Node3D
## Kameras im Park: Der Kopf schwenkt hin und her. Läuft ein Frechdachs durchs Bild, bleibt sie an ihm dran und die Wachis wissen Bescheid.
## Wo eine Kamera hängt, werfen weniger Leute ihren Müll einfach hin.

const FAR := 15.0                  ## so weit reicht das Bild, in Metern
const TOP := Vector3(0, 2.92, 0)

var park: Park
var list: Array[Building] = []
var _yaw := {}                     ## Kamera -> Blickrichtung
var _on := {}                      ## Kamera -> verfolgter Frechdachs
var _mm: MultiMesh
var _t := 0.0


func _init(p: Park) -> void:
	park = p


func _ready() -> void:
	var mi := park.world.multi(Catalog.mesh("cam_head"), [])
	_mm = mi.multimesh
	mi.custom_aabb = AABB(Vector3(-260, -10, -330), Vector3(520, 90, 560))
	park.changed.connect(_count)
	_count()


func _count() -> void:
	list.assign(park.buildings.filter(func(b: Building) -> bool: return b.id == "cam"))
	for b: Building in _yaw.keys():
		if not b in list:
			_yaw.erase(b)
			_on.erase(b)
	for b in list:
		if not _yaw.has(b):
			_yaw[b] = b.rotation.y
	_mm.instance_count = list.size()


static func eye(b: Building) -> Vector3:
	return b.global_transform * TOP


func yaw_of(b: Building) -> float:
	return _yaw.get(b, 0.0)


func tick(dt: float) -> void:
	_t += dt
	for b in list:
		var r: Rascals.Rascal = _on.get(b)
		if r and (not r in park.rascals.list or not r.loose() or r.pos.distance_to(b.position) > FAR):
			_on.erase(b)
			r = null
		if r == null:
			for x in park.rascals.list:
				if x.loose() and x.pos.distance_to(b.position) < FAR:
					_on[b] = x
					r = x
					Sfx.at("camera", eye(b), 0.6)
					break
		if r:
			r.seen = maxf(r.seen, 4.0)
			var d := r.pos - b.position
			_yaw[b] = lerp_angle(_yaw[b], atan2(d.x, d.z), minf(1.0, dt * 5.0))
		else:
			_yaw[b] = lerp_angle(_yaw[b], b.rotation.y + sin(_t * 0.35 + b.position.x) * 1.15, minf(1.0, dt * 1.2))


## Schaut hier eine Kamera hin?
func watched(p: Vector3) -> bool:
	return list.any(func(b: Building) -> bool: return b.position.distance_to(p) < FAR * 0.75)


func draw() -> void:
	for i in mini(list.size(), _mm.instance_count):
		_mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, _yaw.get(list[i], 0.0)), eye(list[i])))


## Wegkachel, von der aus man bei dieser Kamera ist.
func spot(b: Building) -> Vector2i:
	var best := Vector2i(-1000, -1)
	var bd := 999.0
	for y in range(-8, 9):
		for x in range(-8, 9):
			var c := b.origin + Vector2i(x, y)
			if park.is_path(c) and Vector2(x, y).length() < bd and park.dist(Park.GATE_CELLS[0])[Park.ix(c)] >= 0:
				bd = Vector2(x, y).length()
				best = c
	return best


## Welche Kamera wurde angetippt?
func pick(from: Vector3, dir: Vector3) -> int:
	for i in list.size():
		if AABB(list[i].position + Vector3(-0.6, 1.2, -0.6), Vector3(1.2, 2.3, 1.2)).intersects_ray(from, dir) != null:
			return i
	return -1
