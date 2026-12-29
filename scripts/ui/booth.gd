class_name Booth
extends PanelContainer
## Fenster als Jahrmarktbude mit Markise, Namensschild und Schließknopf.

var box: Enamel
var x: Button


func _init(title := "", pad := 20, close := Callable()) -> void:
	box = Enamel.make(Enamel.BOOTH, UiKit.PAPER, 20, pad, 7.0)
	box.title = title
	box.content_margin_left = pad + 8
	box.content_margin_right = pad + 8
	box.content_margin_top = Enamel.AWNING + 12.0
	box.content_margin_bottom = pad + 6
	add_theme_stylebox_override("panel", box)
	if close.is_valid():
		x = UiKit.button("", "cancel", Enamel.PLUM, close, Vector2(48, 48), 20, "Zu")
		x.custom_minimum_size = Vector2.ZERO
		add_child(x)


func rename(t: String) -> void:
	box.title = t
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN and x:
		x.position = Vector2(size.x - 56.0, 2.0)
		x.size = Vector2(48, 48)
