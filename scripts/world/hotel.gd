class_name Hotel
extends Building
## Hier übernachten müde Besucher und bleiben danach noch einen Tag.

const NIGHT := 24.0              ## so lange dauert eine Nacht im Hotel
const DOOR := {"hotel_tent": 1.3, "hotel_shroom": 1.35, "hotel_castle": 0.1}

var sleepers: Array[Guest] = []
var _model: MeshInstance3D
var _z: Label3D
var _t := 0.0


func _build() -> void:
	_model = part(id)
	_refit()
	_z = Label3D.new()
	_z.font = UiKit.bold
	_z.font_size = 96
	_z.pixel_size = 0.009
	_z.outline_size = 24
	_z.outline_modulate = Color("5b4a9c")
	_z.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_z.visible = false
	add_child(_z)


func beds() -> int:
	return int(float(def.beds) * [1.0, 1.4, 1.8][level - 1])


func has_room() -> bool:
	return is_open() and sleepers.size() < beds()


func door_pos(inside: bool) -> Vector3:
	return global_transform * Vector3(0, 0.1, float(DOOR[id]) - (0.5 if inside else -0.7))


func tick(dt: float) -> void:
	if level > 1 and _deco_top:
		_deco_top.rotation.y += dt * 2.2
	_t += dt
	_z.visible = not sleepers.is_empty()
	if _z.visible:
		if randf() < dt * 0.4:
			Sfx.at("snore", global_position, 0.6)
		_z.text = "Zzz"
		var k := fmod(_t * 0.35, 1.0)
		_z.position = Vector3(sin(_t * 1.1) * 0.5 + 0.6, float(def.h) + 0.4 + k * 1.6, 0.4)
		_z.modulate.a = 1.0 - k * k
		_z.outline_modulate.a = _z.modulate.a


## Wer noch schläft, wird sanft geweckt.
func clear_out() -> void:
	for g in sleepers.duplicate():
		g.hidden = false
		g._leave_shop()
		g.pos = door_pos(false)
	sleepers.clear()


func check_in(g: Guest) -> void:
	sleepers.push_back(g)
	visits += 1
	var paid := park.rank.pay(price, "hotel")
	income += paid
	Game.earn(paid, "hotel")
	Sfx.at("coin", global_position, 0.5)


func _refit() -> void:
	_model.scale = fit(_model.mesh, 1.0 + 0.06 * (level - 1), 0.4)
