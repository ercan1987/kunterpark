class_name Parade
extends Node3D
## Umzug mit Wagen, Tänzern und Konfetti. Er zieht vom Tor durch den Park und wieder zurück.

const COST := 800
const SPEED := 1.5
const GAP := 4.6
const MOST := 6
## Name und ab welcher Bedingung es den Wagen gibt
const WAGONS := {"bommel": "Bommels Wagen", "band": "Musikwagen", "cake": "Tortenwagen", "swan": "Schwanenwagen", "room": "Teddywagen", "garden": "Käferwagen", "sea": "U-Boot-Wagen", "pirate": "Piratenschiff", "jungle": "Dschungelwagen", "space": "Raketenwagen", "fairy": "Märchenwagen"}

var park: Park
var daily := false                 ## jeden Abend von allein
var active := false
var done_today := false
var _pts := PackedVector3Array()
var _cum := PackedFloat32Array()
var _s := 0.0
var _floats: Array[Node3D] = []
var _bommel: Node3D
var _mm: MultiMesh
var _party := 0.0
var _music := 0.0


func setup(p: Park) -> void:
	park = p
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/crowd.gdshader")
	m.set_shader_parameter("shirt", Color("ff7fb0"))
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.use_custom_data = true
	_mm.mesh = Catalog.mesh("staff_mascot")
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _mm
	mi.material_override = m
	mi.custom_aabb = AABB(Vector3(-200, -10, -220), Vector3(400, 80, 400))
	add_child(mi)


## Weg für den Umzug: zum Ende des Parks, an eine zweite ferne Ecke und zurück.
func _route() -> bool:
	var gate := Park.GATE_CELLS[0]
	var d := park.dist(gate)
	var a := gate
	var bd := 0
	for i in d.size():
		if d[i] > bd and d[i] <= 42:
			bd = d[i]
			a = Park.at_ix(i)
	if bd < 6:
		return false
	var da := park.dist(a)
	var b := gate
	var bs := -99
	for i in d.size():
		if d[i] > 0 and d[i] <= 36 and da[i] > 0:
			var v := mini(da[i], 40) * 2 + mini(d[i], 20) - absi(da[i] - d[i])
			if v > bs:
				bs = v
				b = Park.at_ix(i)
	var cells: Array[Vector2i] = [gate]
	for goal: Vector2i in [a, b, gate]:
		for k in 90:
			var n := park.step_toward(cells[-1], goal)
			if n == cells[-1]:
				break
			cells.push_back(n)
	var raw := PackedVector3Array([Vector3(0, 0, 44.0)])
	for c in cells:
		# auf breiten Wegen in der Mitte fahren
		var q := Park.pos_of(c)
		for e: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
			var l := park.is_path(c - e)
			var r := park.is_path(c + e)
			if l != r and (not park.is_path(c + e * 2) if r else not park.is_path(c - e * 2)):
				q += Vector3(e.x, 0, e.y) * (1.0 if r else -1.0)
		raw.push_back(q)
	raw.push_back(Vector3(0, 0, 44.0))
	for k in 3:
		var s := PackedVector3Array([raw[0]])
		for i in raw.size() - 1:
			s.push_back(raw[i].lerp(raw[i + 1], 0.25))
			s.push_back(raw[i].lerp(raw[i + 1], 0.75))
		s.push_back(raw[-1])
		raw = s
	_pts = raw
	_cum = PackedFloat32Array([0.0])
	for i in range(1, _pts.size()):
		_cum.push_back(_cum[-1] + _pts[i].distance_to(_pts[i - 1]))
	return true


func at(s: float) -> Transform3D:
	s = clampf(s, 0.0, _cum[-1] - 0.01)
	var i := clampi(_cum.bsearch(s), 1, _cum.size() - 1)
	var t := (s - _cum[i - 1]) / maxf(0.001, _cum[i] - _cum[i - 1])
	var p := _pts[i - 1].lerp(_pts[i], t)
	var ahead := _pts[mini(i + 4, _pts.size() - 1)] - _pts[maxi(0, i - 4)]
	return Transform3D(Basis(Vector3.UP, atan2(ahead.x, ahead.z)), p)


## Mit dem Trommelwirbel aus der Werkstatt kostet sie nur die Hälfte.
func cost() -> int:
	return COST / (2 if park.research.has("drum") else 1)


## Welche Wagen besitzt der Park? Die vier besonderen kommen mit den Themenwelten.
func owned() -> Array:
	return WAGONS.keys().filter(func(k: String) -> bool: return k in ["bommel", "band", "cake", "swan"] or Game.free_mode() or park.themes.marks.any(func(m: Landmark) -> bool: return m.theme == k))


## Aufstellung: selbst gewählt oder von allein.
func lineup() -> Array:
	var have := owned()
	var o := Game.floats.filter(func(k: String) -> bool: return k in have)
	return o if o.size() > 0 else have.slice(0, MOST)


func start() -> String:
	if active:
		return "Die Parade läuft schon!"
	if not _route():
		return "Für eine Parade brauchst du längere Wege."
	active = true
	done_today = true
	_s = 0.0
	_music = 0.0
	for f in _floats:
		f.queue_free()
	_floats.clear()
	var kinds := lineup()
	for k: String in kinds:
		var f := MeshInstance3D.new()
		f.mesh = Catalog.mesh("float_" + k)
		f.material_override = park.world.toy
		f.set_meta("yaw", 0.0)
		add_child(f)
		_floats.push_back(f)
		if k == "bommel":
			_bommel = MeshInstance3D.new()
			(_bommel as MeshInstance3D).mesh = Catalog.mesh("bommel")
			(_bommel as MeshInstance3D).material_override = park.world.toy
			_bommel.position = Vector3(0, 1.2, -0.35)
			_bommel.scale = Vector3.ONE * 1.25
			f.add_child(_bommel)
	_mm.instance_count = kinds.size() * 4
	Game.count_stat("parades")
	Game.say.emit("Die Parade kommt! Alle Besucher laufen an den Wegrand und jubeln.")
	return ""


func length() -> float:
	return _cum[-1] + _floats.size() * GAP if active else 0.0


func tick(dt: float) -> void:
	if not active:
		if daily and not done_today and Game.day > 0.46 and Game.day < 0.6 and Game.guests > 12 and Game.can_pay(cost()):
			if start() == "":
				Game.pay(cost(), "other")
			else:
				done_today = true
		return
	_s += dt * SPEED
	var n := 0
	for i in _floats.size():
		var s := _s - i * GAP
		var f := _floats[i]
		f.visible = s > 0.0 and s < _cum[-1]
		if f.visible:
			var t := at(s)
			f.position = t.origin + Vector3.UP * (0.02 + absf(sin(Game.gtime * 3.0 + i)) * 0.03)
			f.rotation = Vector3(0, lerp_angle(f.rotation.y, t.basis.get_euler().y, minf(1.0, dt * 4.0)), sin(Game.gtime * 2.2 + i) * 0.015)
		for k in 4:
			var ds := s - 2.05 - (k / 2) * 0.75
			var on := ds > 0.0 and ds < _cum[-1]
			var q := at(ds)
			var p := q * Vector3((k % 2) * 1.5 - 0.75, 0.0, 0.0)
			_mm.set_instance_transform(n, Transform3D(q.basis.scaled(Vector3.ONE * (1.05 if on else 0.0001)), p))
			_mm.set_instance_color(n, Color.WHITE)
			_mm.set_instance_custom_data(n, Color(fmod(n * 0.37, 1.0) + 3.0, 8.0 if k < 2 else 4.0, 0.15, 0.05))
			n += 1
	if _bommel and is_instance_valid(_bommel):
		_bommel.position.y = 1.2 + absf(sin(Game.gtime * 3.4)) * 0.16
		_bommel.rotation.y = sin(Game.gtime * 1.3) * 0.5
	var head := head_pos()
	Sfx.tune(head, "music_parade", 1.7)
	_music -= dt
	if _music <= 0.0:
		# spielt den Marsch, danach eine Weile nur Klatschen und Jubel
		_music = 75.0 if Sfx.tune_start(head, "music_parade", 1.7) else 2.0
	_party -= dt
	if _party <= 0.0:
		_party = 1.6
		var f: Node3D = _floats.pick_random()
		if f.visible:
			Fx.burst(park, f.position + Vector3.UP * 2.4, "confetti", 0.38)
			if randf() < 0.4:
				Sfx.at("cheer" if randf() < 0.6 else "clap", f.position, 0.55)
	_crowd(dt)
	if _s > length():
		stop()


## Wagen in der Mitte des Zuges, dort spielt die Musik.
func head_pos() -> Vector3:
	return at(_s - mini(1, _floats.size() - 1) * GAP).origin


func _crowd(dt: float) -> void:
	for g in park.crowd.list:
		if g.is_player or not g.state in [Guest.WALK, Guest.CHEER] or g.inspector:
			continue
		for f in _floats:
			if not f.visible:
				continue
			var d := g.pos - f.position
			var l := Vector2(d.x, d.z).length()
			if l > 5.0:
				continue
			# Platz machen, umdrehen, jubeln
			var side := f.basis.x * signf(f.basis.x.dot(d) + 0.001)
			if absf(f.basis.x.dot(d)) < 1.45 and absf(f.basis.z.dot(d)) < 4.0:
				g.pos += side * dt * 1.8
			g.yaw = lerp_angle(g.yaw, atan2(-d.x, -d.z), minf(1.0, dt * 6.0))
			if g.state != Guest.CHEER:
				g.state = Guest.CHEER
				g.target = g.pos
				if randf() < 0.3:
					g.show(["party", "heart", "star"].pick_random())
			g.t = maxf(g.t, 0.6)
			g.happy = minf(100.0, g.happy + dt * 1.1)
			break


func stop() -> void:
	active = false
	for f in _floats:
		f.queue_free()
	_floats.clear()
	_bommel = null
	_mm.instance_count = 0
	Game.toast.emit("Das war eine tolle Parade!", "parade")


func new_day() -> void:
	done_today = false
