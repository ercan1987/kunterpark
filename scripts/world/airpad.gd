class_name AirPad
extends Building
## Landeplatz: ein Luftschiff bringt alle paar Sekunden Besucher mitten in den Park.

const PERIOD := 34.0
var _ship: Node3D
var _t := 6.0
var _down := false


func _build() -> void:
	part("travel_zeppelin")
	_ship = Node3D.new()
	add_child(_ship)
	part("zeppelin", _ship)
	_fly()


## 0-9 s Anflug, 9-15 s am Boden, 15-24 s Abflug
func _fly() -> void:
	var k := 1.0
	if _t < 9.0:
		k = pow(1.0 - _t / 9.0, 1.8)
	elif _t < 15.0:
		k = 0.0
	elif _t < 24.0:
		k = pow((_t - 15.0) / 9.0, 1.8)
	_ship.visible = _t < 24.0
	var side := -1.0 if _t < 12.0 else 1.0
	# in Weltrichtung an- und abfliegen, immer von Westen nach Osten
	var world_off := Vector3(side * k * 120.0, 0, -k * 24.0)
	var up := smoothstep(0.0, 0.16, k) * 13.0 + k * 34.0 + sin(Game.gtime * 1.1) * 0.12 * minf(1.0, k * 30.0 + 0.3)
	_ship.position = basis.inverse() * world_off + Vector3(0, 0.3 + up, -0.4)
	_ship.rotation.y = lerp_angle(0.0, PI * 0.5 - rotation.y, smoothstep(0.0, 0.12, k))


func tick(dt: float) -> void:
	if level > 1 and _deco_top:
		_deco_top.rotation.y += dt * 2.2
	_t += dt
	if _t >= PERIOD:
		_t = 0.0
		_down = false
	if not _down and _t >= 9.0 and _t < 15.0:
		_down = true
		if is_open() and park.connected(self):
			park.crowd.arrived(int(float(def.cap) * [1.0, 1.4, 1.8][level - 1]), global_transform * Vector3(0, 0.3, 0.9), [Park.pos_of(gate())], gate(), 5.0)
			Sfx.at("horn", global_position, 0.4)
	_fly()
