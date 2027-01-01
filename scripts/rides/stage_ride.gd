class_name StageRide
extends Ride
## Bühne und Kasperletheater. Verhält sich wie eine Bahn: anstellen, hinsetzen, zuschauen, klatschen.

const ACTS := ["Zauberhase", "Roboterballett", "Tierband"]

var act := -1
var _cast: Array = []              ## je Nummer die Darsteller
var _curtain: Array[Node3D] = []
var _open := 0.0
var _spark := 0.0
var _lit: ShaderMaterial


func pace() -> float:
	return CALM[level - 1]


func _build() -> void:
	var rows := 3 if id == "stage" else 2
	var per := 6 if id == "stage" else 4
	part(id + "_base")
	for r in rows:
		for i in per:
			seat(self, Vector3((i - (per - 1) * 0.5) * 1.05, 0.53, (0.5 if id == "stage" else 0.0) + r * (1.15 if id == "stage" else 1.1) - 0.04), PI)
	if id == "stage":
		for s: float in [1.0, -1.0]:
			var c := Node3D.new()
			c.position = Vector3(0, 1.0, -1.95)
			c.scale.x = s
			add_child(c)
			var m := part("stage_curtain", c)
			if s < 0.0:
				# gespiegelt: Vorderseite umdrehen, sonst sieht man hindurch
				c.scale.x = 1.0
				c.rotation.y = PI
				m.position.z = 0.0
			_curtain.push_back(c)
		_cast = [[_actor("act_magic", Vector3(0, 1.02, -3.0))],
			[_actor("act_robot0", Vector3(-2.2, 1.02, -2.9)), _actor("act_robot1", Vector3(0, 1.02, -3.3)), _actor("act_robot0", Vector3(2.2, 1.02, -2.9))],
			[_actor("act_drums", Vector3(0, 1.02, -3.5)), _actor("act_guitar", Vector3(-2.5, 1.02, -2.7)), _actor("act_horn", Vector3(2.5, 1.02, -2.7))]]
	else:
		_cast = [[_actor("puppet_a", Vector3(-0.7, 2.1, -1.8)), _actor("puppet_b", Vector3(0.7, 2.1, -1.8))]]
	_show(-1)


func _actor(m: String, p: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = p
	n.set_meta("home", p)
	n.scale = Vector3.ONE * (1.5 if id == "stage" else 1.25)
	add_child(n)
	# Scheinwerferlicht: Darsteller leuchten von selbst ein wenig
	if _lit == null:
		_lit = mat.duplicate()
		_lit.set_shader_parameter("flash", 0.16)
	part(m, n).material_override = _lit
	return n


func _show(n: int) -> void:
	for i in _cast.size():
		for a: Node3D in _cast[i]:
			a.visible = i == n


func _start() -> void:
	act = (act + 1) % _cast.size()
	_show(act)
	Sfx.tune_start(global_position, "music_show" if id == "stage" else "music_stroll")


func _run(dt: float) -> void:
	pw = smoothstep(0.0, 2.0, run_t) * smoothstep(0.0, 1.6, duration - run_t)
	_open = pw
	Sfx.tune(global_position, "music_show" if id == "stage" else "music_stroll")
	_dance(run_t)
	arms_up = run_t > duration - 3.0 or fmod(run_t, 9.0) > 7.6
	_spark -= dt
	if _spark <= 0.0 and run_t > 3.0:
		_spark = 7.0 / level
		Fx.burst(park, global_transform * Vector3(randf_range(-2.5, 2.5), 3.2, -2.6), "stars" if level < 3 else "confetti", 0.6)
	_place()


func _finished() -> bool:
	if run_t >= duration:
		Sfx.at("applause", global_position, 0.8)
		return true
	return false


func _idle(dt: float) -> void:
	_open = move_toward(_open, 0.0, dt)
	_place()


func _place() -> void:
	for i in _curtain.size():
		# auf: zur Seite gerafft
		_curtain[i].position.x = [1.0, -1.0][i] * _open * 3.5
		_curtain[i].scale.x = 1.0 - _open * 0.72


## Jede Nummer hat ihre eigene Bewegung, alle im Takt von 108 Schlägen.
func _dance(t: float) -> void:
	var b := t * 1.8 * PI
	for i in _cast[act].size():
		var a: Node3D = _cast[act][i]
		var h: Vector3 = a.get_meta("home")
		if id == "puppet":
			# Kasper und Krokodil jagen sich hinter der Leiste
			var s := sin(t * 0.9 + i * 0.55)
			a.position = h * Vector3(0, 1, 1) + Vector3(s * 1.0, absf(sin(b)) * 0.14 - 0.75 * (1.0 - pw), 0)
			a.rotation = Vector3(0, cos(t * 0.9 + i * 0.55) * 0.9, sin(b) * 0.12)
			continue
		match act:
			0:
				a.position = h + Vector3(0, absf(sin(b * 0.5)) * 0.08, 0)
				a.rotation = Vector3(0, sin(t * 0.8) * 0.35, sin(b * 0.5) * 0.04)
			1:
				a.position = h + Vector3(sin(b * 0.25) * 0.5, absf(sin(b)) * 0.16, 0)
				a.rotation = Vector3(0, roundf(sin(b * 0.25 + i) * 2.0) * 0.5, sin(b * 0.5) * 0.1)
			2:
				a.position = h + Vector3(0, absf(sin(b * 0.5 + i)) * 0.1, 0)
				a.rotation = Vector3(0, sin(b * 0.25 + i) * 0.3, sin(b * 0.5 + i) * 0.07)
