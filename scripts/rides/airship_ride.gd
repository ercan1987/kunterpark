class_name AirshipRide
extends Ride
## Luftschiffschaukel: Ein gestreiftes Luftschiff pendelt unter einer Wolke, seine Propeller schnurren.

var _hull: Node3D
var _props: Array[Node3D] = []
var _t := 0.0


func _build() -> void:
	nods = true
	cam_off = Vector3(0, 1.26, -0.46)
	cam_tilt = -0.20
	snap = Vector3(0.7, 1.0, 2.7)
	part("airship_base")
	_hull = Node3D.new()
	_hull.position = ModelsCloud.PIVOT
	add_child(_hull)
	part("airship_hull", _hull)
	for g: float in [-1.0, 1.0]:
		var p := Node3D.new()
		p.position = Vector3(g * 2.62, -1.85, 0)
		_hull.add_child(p)
		part("airship_prop", p)
		_props.push_back(p)
	for i in 4:
		var f := -1.0 if i < 2 else 1.0
		for z: float in [-0.27, 0.27]:
			seat(_hull, Vector3([-1.48, -0.52, 0.52, 1.48][i], -4.06, z), PI * 0.5 * f)


func _spin(dt: float) -> void:
	for i in 2:
		_props[i].rotation.x += dt * lerpf(0.8, 9.0, pw) * (1.0 if i else -1.0)


func _run(dt: float) -> void:
	pw = _ease(5.0)
	_t += dt
	var a := sin(_t * 1.42) * _by(0.30, 0.35, 0.40) * pw
	arms_up = absf(a) > 0.24
	_hull.rotation.z = a
	_hull.rotation.x = sin(_t * 0.7) * 0.02 * pw
	_spin(dt)


func _idle(dt: float) -> void:
	pw = move_toward(pw, 0.0, dt * 0.5)
	_t += dt
	_hull.rotation.z = lerpf(_hull.rotation.z, 0.0, minf(1.0, dt * 2.0))
	_hull.rotation.x = lerpf(_hull.rotation.x, 0.0, minf(1.0, dt * 2.0))
	_spin(dt)
