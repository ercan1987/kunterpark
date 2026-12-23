class_name Shop
extends Building
## Buden und Spielbuden. Was sie bewirken, steht im Katalog.

var _bounce := 0.0
var _model: MeshInstance3D
var _grow := 1.0


func _build() -> void:
	_model = part(id if def.cat == "game" else "shop_" + id)


func _refit() -> void:
	_grow = 1.0 + 0.13 * (level - 1)
	_model.scale = Vector3.ONE * _grow


func tick(dt: float) -> void:
	if level > 1 and _deco_top:
		_deco_top.rotation.y += dt * 2.2
	if _bounce > 0.0:
		_bounce = maxf(0.0, _bounce - dt * 2.5)
		var s := sin(_bounce * PI * 3.0) * _bounce * 0.07
		_model.scale = Vector3(1.0 - s, 1.0 + s, 1.0 - s) * _grow


func served() -> void:
	_bounce = 1.0
	visits += 1
	income += price
	Game.earn(price)


## Ist diese Bude heute besonders gefragt?
func hot() -> float:
	var f := 1.0
	if park.director:
		if park.director.trend == id:
			f *= 2.2
		if park.director.weather == "heat" and def.get("hot", false):
			f *= 2.0
		if park.director.weather == "rain" and def.get("rain", false):
			f *= 2.0
	return f
