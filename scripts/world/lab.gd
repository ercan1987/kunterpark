class_name Lab
extends Building
## Erfinderwerkstatt. Rechnet nichts selbst, das macht Research. Hier sieht man nur, dass gearbeitet wird.

var _gears: Array[Node3D] = []
var _puff := 0.0


func _build() -> void:
	part("lab_base")
	for e: Array in [[-2.25, 2.0, -0.6, 90.0, 1.0], [2.05, 1.9, -1.1, 78.0, 0.8], [1.1, 3.55, 0.75, 20.0, 0.65]]:
		var n := Node3D.new()
		n.position = Vector3(e[0], e[1], e[2])
		n.rotation_degrees.y = e[3]
		n.scale = Vector3.ONE * e[4]
		add_child(n)
		_gears.push_back(part("lab_gear", n))
	var l := Label3D.new()
	l.text = "ERFINDUNGEN"
	l.font = UiKit.bold
	l.font_size = 72
	l.pixel_size = 0.0042
	l.modulate = Color("5a3aa8")
	l.outline_size = 0
	l.position = Vector3(0, 2.37, 1.58)
	l.rotation_degrees.x = -8
	add_child(l)


func tick(dt: float) -> void:
	var on := park.research.busy() and is_open()
	for i in _gears.size():
		_gears[i].rotation.z += dt * [1.4, -1.8, 2.2][i] * (1.0 if on else 0.08)
	if on:
		_puff -= dt
		if _puff <= 0.0:
			_puff = 2.6 / level
			Fx.burst(park, global_transform * Vector3(-2.2, 1.9, 1.2), "foam", 0.5)
