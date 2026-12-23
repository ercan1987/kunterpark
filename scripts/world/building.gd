class_name Building
extends Node3D
## Alles, was auf dem Raster steht. Vorne ist lokal +Z.

var id := ""
var def := {}
var origin := Vector2i.ZERO
var rot := 0
var size := Vector2i.ONE
var price := 0
var visits := 0
var income := 0
var hue := 0.0
var closed := false
var level := 1                   ## 1 bis 3, kauft man mit „Verbessern“
var park: Park
var mat: ShaderMaterial
var _mark: Sprite3D
var _mark_name := ""
var _stars: Array[Sprite3D] = []


static func rotated_size(d: Dictionary, r: int) -> Vector2i:
	return Vector2i(d.d, d.w) if r % 2 == 1 else Vector2i(d.w, d.d)


static func center_of(o: Vector2i, s: Vector2i) -> Vector3:
	return Vector3((o.x + s.x * 0.5) * 2.0 - Park.N, 0, (o.y + s.y * 0.5) * 2.0 - Park.N)


static func gate_of(d: Dictionary, o: Vector2i, r: int) -> Vector2i:
	var c := center_of(o, rotated_size(d, r)) + Basis(Vector3.UP, r * PI * 0.5) * Vector3(0, 0, d.d + 1.0)
	return Park.cell_of(c)


func setup(p: Park, item: String, o: Vector2i, r: int) -> void:
	park = p
	id = item
	def = Catalog.item(item)
	origin = o
	rot = posmod(r, 4)
	size = rotated_size(def, rot)
	price = def.get("price", 0)
	position = center_of(origin, size)
	rotation.y = rot * PI * 0.5
	mat = ShaderMaterial.new()
	mat.shader = preload("res://shaders/toy.gdshader")
	_build()


## Schwebendes Hinweisbild, z. B. wenn der Weg fehlt. Leerer Name = weg damit.
func mark(icon: String) -> void:
	if icon == _mark_name:
		return
	_mark_name = icon
	if _mark == null:
		_mark = Sprite3D.new()
		_mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_mark.pixel_size = 0.016
		_mark.shaded = false
		_mark.no_depth_test = true
		_mark.render_priority = 5
		add_child(_mark)
	_mark.visible = icon != ""
	if icon != "":
		_mark.texture = Catalog.icon(icon)
		_mark.position = Vector3(0, float(def.h) + 1.6, 0)


## Unterklassen hängen hier ihre Modelle ein.
func _build() -> void:
	pass


func tick(_dt: float) -> void:
	pass


func part(mesh_name: String, parent: Node3D = null) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Catalog.mesh(mesh_name)
	m.material_override = mat
	if parent:
		# bewegte Kleinteile: ohne „Schöne Grafik“ kein eigener Schatten
		m.add_to_group("moving")
		if Game.quality < 2:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent else self).add_child(m)
	return m


func cells() -> Array[Vector2i]:
	var o: Array[Vector2i] = []
	for y in size.y:
		for x in size.x:
			o.push_back(origin + Vector2i(x, y))
	return o


func gate() -> Vector2i:
	return gate_of(def, origin, rot)


func set_hue(h: float) -> void:
	hue = h
	mat.set_shader_parameter("hue", h)


func is_open() -> bool:
	return not closed


func upgrade_cost() -> int:
	return int(snappedf(float(def.cost) * 0.6 * level, 10))


func set_level(l: int) -> void:
	level = clampi(l, 1, Catalog.MAX_LEVEL)
	for s in _stars:
		s.queue_free()
	_stars.clear()
	for i in level - 1:
		var s := Sprite3D.new()
		s.texture = Catalog.icon("level")
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.pixel_size = 0.006
		s.shaded = false
		s.position = Vector3((i - (level - 2) * 0.5) * 0.75, 3.0 if def.cat == "ride" else float(def.h) + 0.25, def.d - 0.15 if def.cat == "ride" else 0.3)
		add_child(s)
		_stars.push_back(s)


func to_dict() -> Dictionary:
	return {"l": level, "id": id, "x": origin.x, "y": origin.y, "r": rot, "p": price, "h": hue, "v": visits, "i": income}


func from_dict(d: Dictionary) -> void:
	price = int(d.get("p", price))
	visits = int(d.get("v", 0))
	income = int(d.get("i", 0))
	set_hue(float(d.get("h", 0.0)))
	set_level(int(d.get("l", 1)))
