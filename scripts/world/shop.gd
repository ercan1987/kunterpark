class_name Shop
extends Building
## Buden: Eis, Pommes, Limo, Klo, Luftballons.

var _bounce := 0.0
var _model: MeshInstance3D


func _build() -> void:
	_model = part("shop_" + id)


func tick(dt: float) -> void:
	if _bounce > 0.0:
		_bounce = maxf(0.0, _bounce - dt * 2.5)
		var s := sin(_bounce * PI * 3.0) * _bounce * 0.07
		_model.scale = Vector3(1.0 - s, 1.0 + s, 1.0 - s)


func served() -> void:
	_bounce = 1.0
	visits += 1
	income += price
	Game.earn(price)
