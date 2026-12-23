class_name Joystick
extends Control
## Daumen-Steuerkreis für Tablets und Handys.

signal moved(v: Vector2)

var _id := -1
var _v := Vector2.ZERO


func _init() -> void:
	custom_minimum_size = Vector2(190, 190)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventScreenTouch:
		if e.pressed and _id < 0 and get_global_rect().grow(30).has_point(e.position):
			_id = e.index
			_push(e.position)
			get_viewport().set_input_as_handled()
		elif not e.pressed and e.index == _id:
			_id = -1
			_v = Vector2.ZERO
			moved.emit(_v)
			queue_redraw()
	elif e is InputEventScreenDrag and e.index == _id:
		_push(e.position)
		get_viewport().set_input_as_handled()


func _push(p: Vector2) -> void:
	_v = ((p - get_global_rect().get_center()) / 75.0).limit_length(1.0)
	moved.emit(Vector2(_v.x, -_v.y))
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	draw_circle(c, 92, Color(1, 1, 1, 0.35))
	draw_arc(c, 92, 0, TAU, 48, Color(1, 1, 1, 0.8), 5.0, true)
	draw_circle(c + _v * 62.0, 38, Color(1, 1, 1, 0.95))
