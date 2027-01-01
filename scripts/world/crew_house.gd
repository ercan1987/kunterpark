class_name CrewHouse
extends Building
## Pausenhaus: Hier trinken müde Helfer Kakao, dösen in der Hängematte und besuchen Kurse.

const SPOTS := [Vector3(-2.3, 0.35, 2.15), Vector3(-1.9, 0.35, 0.92), Vector3(-0.52, 0.35, 2.0), Vector3(1.6, 0.5, 1.95), Vector3(-0.9, 0.05, 2.7), Vector3(0.6, 0.05, 2.7), Vector3(2.5, 0.05, 1.1), Vector3(0.7, 0.05, 1.2)]

var used := {}                     ## Platz -> Helfer
var lesson := 0.0                  ## so weit ist der Kurs noch
var _text: Label3D


func _build() -> void:
	part("crew")
	_text = Label3D.new()
	_text.font = UiKit.bold
	_text.font_size = 72
	_text.pixel_size = 0.0045
	_text.outline_size = 0
	_text.modulate = Color("ffffff")
	_text.position = Vector3(0, 2.32, 0.66)
	_text.text = "TEAM"
	_text.modulate = Color("0f7f80")
	add_child(_text)


func places() -> int:
	return [4, 6, 8][level - 1]


func room() -> bool:
	return is_open() and used.size() < places()


func take(h: Variant) -> int:
	for i in places():
		if not used.has(i):
			used[i] = h
			visits += 1
			return i
	return -1


func leave(h: Variant) -> void:
	for i: int in used.keys():
		if used[i] == h:
			used.erase(i)


func spot(i: int) -> Transform3D:
	var p: Vector3 = SPOTS[clampi(i, 0, SPOTS.size() - 1)]
	var to := Vector3(-1.5, 0, 1.7) - p if i < 3 else Vector3(0, 0, 1)
	return Transform3D(basis * Basis(Vector3.UP, atan2(to.x, to.z)), global_transform * p)


func door_pos() -> Vector3:
	return global_transform * Vector3(0, 0.1, 0.7)


func clear_out() -> void:
	park.staff.send_out(self)
	used.clear()


func tick(dt: float) -> void:
	if level > 1 and _deco_top:
		_deco_top.rotation.y += dt * 2.2
	var t := Loc.f("KURS %d %%", int((1.0 - lesson) * 100.0)) if lesson > 0.0 else "TEAM"
	if t != _text.text:
		_text.text = t
