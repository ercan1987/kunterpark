extends MeshInstance3D
## Schwenkt einen Lichtstrahl der Mega-Türme.

var phase := 1.0


func _process(_dt: float) -> void:
	var t := Game.gtime * 0.55 + phase
	rotation = Vector3(sin(t) * 0.5, 0, cos(t * 1.3) * 0.5)
