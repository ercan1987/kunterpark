class_name PathRide
extends Ride
## Alles, was auf einer festen Bahn fährt: Biberbahn, Strudel-Rafting, Piratenspritzer,
## Käsemaus, Bummelbahn und Himmelsräder. Neue Bahn = Stützpunkte in RidePath + Zeile hier.
## gap > 0: Wagen starten nacheinander und rollen frei, sonst fährt alles als Zug.

const KINDS := {
	"flume": {"n": 2, "mesh": ["flume_log"], "len": 2.95, "at": 3.2, "half": 0.9, "gap": 4.5, "laps": 1, "lift": 1.7, "cruise": 2.5, "pull": 9.0, "relax": 1.5,
		"seats": [[0, 0.44, 0.88], [0, 0.44, 0.34], [0, 0.44, -0.2], [0, 0.44, -0.74]]},
	"raft": {"n": 3, "mesh": ["raft_boat0", "raft_boat1"], "len": 2.3, "at": 2.6, "half": 0.5, "gap": 2.6, "laps": 1, "lift": 1.7, "cruise": 2.3, "pull": 5.0, "relax": 1.2, "ring": 6},
	"splash": {"n": 4, "mesh": ["splash_boat0", "splash_boat1"], "len": 0.0, "at": 0.0, "half": 0.6, "gap": 0.0, "laps": 2, "lift": 1.5, "cruise": 1.9, "pull": 0.0, "relax": 0.8,
		"seats": [[-0.22, 0.41, -0.12], [0.22, 0.41, -0.12]]},
	"mouse": {"n": 4, "mesh": ["mouse_car0", "mouse_car1"], "len": 1.6, "at": 2.6, "half": 0.3, "gap": 3.2, "laps": 1, "lift": 2.3, "cruise": 3.4, "pull": 7.0, "relax": 0.5,
		"seats": [[-0.22, 0.44, -0.1], [0.22, 0.44, -0.1]]},
	"train": {"n": 4, "mesh": ["train_loco", "train_wagon0", "train_wagon1", "train_wagon2"], "len": 1.82, "at": 3.4, "half": 0.6, "gap": 0.0, "laps": 2, "lift": 2.0, "cruise": 2.7, "pull": 0.0, "relax": 0.8,
		"seats": [[-0.22, 0.53, 0.5], [0.22, 0.53, 0.5], [-0.22, 0.53, -0.3], [0.22, 0.53, -0.3]]},
	"cycle": {"n": 5, "mesh": ["cycle_cart0", "cycle_cart1", "cycle_cart2"], "len": 1.75, "at": 3.6, "half": 0.4, "gap": 0.0, "laps": 1, "lift": 1.6, "cruise": 1.9, "pull": 0.6, "relax": 1.5,
		"seats": [[-0.27, 0.43, -0.18], [0.27, 0.43, -0.18]]},
}
const TARGETS := [Vector3(-4.3, 1.9, -4.3), Vector3(4.3, 1.9, -4.3), Vector3(-4.3, 1.9, 2.2), Vector3(4.3, 1.9, 2.2)]

var _c: Dictionary
var _path: RidePath
var _cars: Array[Node3D] = []
var _spin: Array[Node3D] = []      ## nur Rafting: der drehende Teil
var _s := PackedFloat32Array()     ## gefahrene Strecke je Wagen
var _v := PackedFloat32Array()
var _down: Array[bool] = []
var _jets: Array[CPUParticles3D] = []
var _goal := 0.0
var _hit := 0.0
var _wet := 0.0
var _was := PackedFloat32Array()
var hits := 0
var _go := 0.0                     ## 0..1, blendet Flüge und Wellen ein
var _drop := Vector2(-1, -1)       ## Anfang und Ende der großen Abfahrt


func _build() -> void:
	_c = KINDS[id]
	_path = RidePath.of(id)
	_goal = _path.length * int(_c.laps)
	_find_drop()
	cam_off = {"flume": Vector3(0, 1.38, 0.0), "train": Vector3(0, 1.6, -0.1), "raft": Vector3(0, 1.3, -0.15)}.get(id, Vector3(0, 1.08, 0.12))
	part(id + "_base")
	for i: int in _c.n:
		var n := Node3D.new()
		add_child(n)
		_cars.push_back(n)
		var body := Node3D.new()
		n.add_child(body)
		_spin.push_back(body)
		part(_c.mesh[i % _c.mesh.size()], body)
		_s.push_back(0.0)
		_v.push_back(0.0)
		_was.push_back(0.0)
		_down.push_back(false)
		if _c.has("ring"):
			body.scale = Vector3.ONE * 0.86
			for j: int in _c.ring:
				var a := TAU * j / float(_c.ring)
				seat(body, Vector3(sin(a) * 0.5, 0.05, cos(a) * 0.5), a + PI)
		elif not (id == "train" and i == 0):
			for p: Array in _c.seats:
				seat(body, Vector3(p[0], p[1], p[2]))
	match id:
		"cycle": steer = "Vorwärts drücken: schneller treten!"
		"splash":
			steer = "Vorwärts drücken: spritzen! Triff die Zielscheiben."
			for i: int in _c.n:
				var j := Fx.jet()
				j.position = Vector3(0, 1.0, 1.2)
				_spin[i].add_child(j)
				_jets.push_back(j)
	_place()


## Zusatzrunden je Stufe.
func _more(l: int) -> int:
	return {"train": [2, 4], "splash": [1, 2], "cycle": [1, 2], "flume": [0, 1], "raft": [0, 1], "mouse": [0, 1]}.get(id, [0, 0])[l - 2]


func _upgrade_parts() -> void:
	_place()


func _place() -> void:
	var step: float = _c.len if _c.len > 0.0 else _path.length / float(_c.n)
	var half: float = _c.half
	for i in _cars.size():
		var s: float = _c.at - i * step + (_s[i] if _c.gap > 0.0 else _s[0])
		var a := _path.pos(s - half) + Vector3.UP * _lift(s - half, i)
		var b := _path.pos(s + half) + Vector3.UP * _lift(s + half, i)
		var f := (b - a).normalized()
		var r := Vector3.UP.cross(f).normalized()
		var bs := Basis(r, f.cross(r), f)
		if level > 1:
			bs *= _trick(s, i)
		var up := Vector3.UP * 0.6 * float(level > 1)
		_cars[i].transform = Transform3D(bs, (a + b) * 0.5 + up - bs * up)
		if id == "splash":
			_cars[i].position.y += sin(Game.gtime * 2.0 + i * 1.6) * 0.04


func _find_drop() -> void:
	# längstes steiles Stück bergab
	var from := -1.0
	var best := 0.0
	for j in 400:
		var x := _path.length * j / 400.0
		if _path.slope(x) < -0.3:
			if from < 0.0:
				from = x
			if x - from > best:
				best = x - from
				_drop = Vector2(from, x)
		else:
			from = -1.0


## Wie hoch ein Wagen auf Stufe 2 und 3 über der normalen Bahn ist.
func _lift(s: float, i: int) -> float:
	if level == 1 or _go <= 0.0:
		return 0.0
	var l := _path.length
	var u := fposmod(s, l) / l
	match id:
		"flume":
			# Baumstamm springt von der Rampe ab
			var d := (fposmod(s, l) - _drop.x + 0.6) / (_drop.y - _drop.x + 1.4)
			return _go * sin(clampf(d, 0.0, 1.0) * PI) * _by(0.0, 1.0, 3.2)
		"mouse":
			var d := (fposmod(s, l) - _drop.x + 0.4) / (_drop.y - _drop.x + 1.0)
			return _go * (sin(clampf(d, 0.0, 1.0) * PI) * _by(0.0, 0.5, 2.0) + (absf(sin((u - 0.35) * PI * 18.0)) * 0.5 if level == 3 and u > 0.35 and u < 0.85 else 0.0))
		"raft":
			# Wellen, auf Mega heben Geysire die Boote hoch
			var w := (0.5 + 0.5 * sin(u * TAU * 6.0)) * _by(0.0, 0.55, 0.5)
			if level == 3:
				w += 3.0 * pow(maxf(0.0, sin(u * TAU * 1.5 - 0.4)), 6.0)
			return _go * w * smoothstep(0.06, 0.16, u) * smoothstep(0.98, 0.9, u)
		"splash":
			return _go * (absf(sin(s * _by(0.0, 0.75, 0.55) + i)) * _by(0.0, 0.7, 2.1))
		"train":
			# Super: Buckelpiste. Mega: Die Lok hebt ab und fliegt über das Dorf
			if level == 2:
				return _go * absf(sin(u * TAU * 4.0)) * 0.65
			return _go * (2.9 + 1.5 * sin(u * TAU * 3.0))
		"cycle":
			return _go * _by(0.0, 0.5, 2.2) * (0.6 + 0.6 * sin(u * TAU * 3.0) if level == 3 else absf(sin(u * TAU * 4.0)))
	return 0.0


## 1, wenn die Stelle weit genug von Abfahrt und Ankunft weg ist, sonst 0.
func _free(from: float, to: float, i: int) -> float:
	var off: float = _c.at - i * (_c.len if _c.len > 0.0 else _path.length / float(_c.n))
	return float(from - off > 5.5 and to - off < _goal - 6.5)


## Schrauben, Saltos und Pirouetten.
func _trick(s: float, i: int) -> Basis:
	if _go <= 0.0:
		return Basis.IDENTITY
	var l := _path.length
	var u := fposmod(s, l) / l
	match id:
		"flume":
			if level == 3:
				var d := clampf((fposmod(s, l) - _drop.x + 0.6) / (_drop.y - _drop.x + 1.4), 0.0, 1.0)
				return Basis(Vector3.BACK, TAU * smoothstep(0.08, 0.9, d) * _go)
		"mouse":
			if level == 3 and u > 0.3 and u < 0.9:
				return Basis(Vector3.UP, TAU * 6.0 * smoothstep(0.3, 0.9, u))
			if level == 2 and u > 0.35 and u < 0.85:
				return Basis(Vector3.UP, TAU * 2.0 * smoothstep(0.35, 0.85, u))
		"raft":
			return Basis(Vector3.BACK, sin(s * 1.7 + i) * _by(0.0, 0.14, 0.2) * _go)
		"splash":
			var hop := fposmod(s * _by(0.0, 0.75, 0.55) + i, PI) / PI
			if level == 3:
				var k := floorf((s * 0.55 + i) / PI)
				return Basis(Vector3.BACK, TAU * smoothstep(0.2, 0.8, hop) * _free((k * PI - i) / 0.55, ((k + 1.0) * PI - i) / 0.55, i))
			return Basis(Vector3.BACK, sin(hop * TAU) * 0.2 * _go)
		"train":
			if level == 3:
				return Basis(Vector3.BACK, TAU * smoothstep(0.42, 0.6, u) * _free(s - u * l + 0.42 * l, s - u * l + 0.6 * l, i))
		"cycle":
			if level == 3:
				return Basis(Vector3.BACK, TAU * smoothstep(0.44, 0.58, u) * _free(s - u * l + 0.44 * l, s - u * l + 0.58 * l, i))
	return Basis.IDENTITY


func _start() -> void:
	_goal = _path.length * (int(_c.laps) + int(_by(0.0, _more(2), _more(3))))
	for i in _s.size():
		_s[i] = 0.0
		_v[i] = 0.0
	hits = 0


func _run(dt: float) -> void:
	pw = 1.0
	arms_up = false
	var cruise: float = _c.cruise * _by(1.0, 1.35, 1.75)
	var lift: float = _c.lift * _by(1.0, 1.5, 2.3)
	var pull: float = _c.pull * _by(1.0, 1.3, 1.7)
	var left := _goal - _s[_s.size() - 1 if _c.gap > 0.0 else 0]
	_go = 0.0 if level == 1 else (1.0 if _c.gap > 0.0 and id != "raft" else minf(smoothstep(0.5, 5.0, _s[0]), smoothstep(0.4, 6.0, left)))
	if id == "cycle" and drive.y > 0.2:
		cruise *= 1.0 + 0.8 * drive.y
	var step: float = _c.len if _c.len > 0.0 else _path.length / float(_c.n)
	for i in (_s.size() if _c.gap > 0.0 else 1):
		if run_t < i * float(_c.gap) / _by(1.0, 1.25, 1.6) or _s[i] >= _goal:
			continue
		var s: float = _c.at - i * step + _s[i]
		var slope := _path.slope(s)
		var v := _v[i]
		if slope > 0.06 and v <= lift + 0.05:
			v = move_toward(v, lift, dt * 2.5 * _by(1.0, 1.5, 2.5))
		else:
			v += (cruise - v) * minf(1.0, dt * _c.relax) - slope * pull * dt
		v = clampf(v, 0.05, _by(9.0, 11.0, 14.0))
		v = minf(v, sqrt(2.0 * _by(1.6, 2.2, 3.0) * maxf(0.0, _goal - _s[i])) + 0.12)
		_v[i] = v
		_s[i] = minf(_goal, _s[i] + v * dt)
		if slope < -0.35:
			arms_up = true
			if not _down[i]:
				_down[i] = true
				if id in ["flume", "mouse"]:
					Sfx.at("whee", global_position, 0.5)
		elif _down[i] and slope > -0.12:
			_down[i] = false
			if id in ["flume", "raft"]:
				Fx.burst(park, _cars[i].global_position + Vector3.UP * 0.4, "splash", (1.6 if id == "flume" else 0.8) * _by(1.0, 1.8, 3.2))
				Sfx.at("splash", _cars[i].global_position, 0.8 if id == "flume" else 0.4)
	if id == "raft":
		for i in _spin.size():
			_spin[i].rotation.y += dt * _v[i] * 0.45 * (1.0 if i % 2 == 0 else -1.0) * float(_s[i] < _goal)
			_spin[i].rotation.z = sin(Game.gtime * 3.1 + i) * 0.05
	elif id == "mouse":
		for i in _spin.size():
			var t := _path.turn(_c.at - i * step + _s[i] + 0.3)
			_spin[i].rotation.y = lerp_angle(_spin[i].rotation.y, -clampf(t * 0.9, -0.6, 0.6), minf(1.0, dt * 5.0))
	elif id == "splash":
		_spray(dt)
	if level > 1 and id in ["splash", "raft"]:
		_wet -= dt
		for i in _cars.size():
			if _wet <= 0.0 and _cars[i].position.y < 0.75 and _was[i] > 0.8:
				_wet = 0.25
				Fx.burst(park, _cars[i].global_position, "splash", _by(0.0, 1.0, 2.2))
				Sfx.at("splash", _cars[i].global_position, 0.5)
			_was[i] = _cars[i].position.y
	_place()


## Wasserkanonen. Der Spieler spritzt selbst und kann Zielscheiben treffen.
func _spray(dt: float) -> void:
	_hit -= dt
	for i in _jets.size():
		var mine := player_seat >= 0 and player_seat / 2 == i
		for g in 2:
			if riders[i * 2 + g] != null and riders[i * 2 + g].is_player:
				mine = true
		var on := fmod(Game.gtime + i * 1.3, 4.0) < 1.6 and (riders[i * 2] != null or riders[i * 2 + 1] != null)
		if mine:
			on = drive.length() > 0.2
			if on and _hit <= 0.0:
				for t: Vector3 in TARGETS:
					var d := t - _cars[i].position
					if Vector2(d.x, d.z).length() < 4.0 and _cars[i].basis.z.dot(Vector3(d.x, 0, d.z).normalized()) > 0.55:
						_hit = 1.2
						hits += 1
						Game.count_stat("targets")
						Fx.burst(park, global_transform * t, "stars")
						Fx.burst(park, global_transform * t, "splash", 0.8)
						Sfx.at("splash", global_position, 0.6)
						Game.toast.emit("Treffer! Das sind %d." % hits, "target")
						break
		_jets[i].emitting = on


func _finished() -> bool:
	if run_t > 150.0:
		return true
	for i in (_s.size() if _c.gap > 0.0 else 1):
		if _s[i] < _goal - 0.001:
			return false
	return true


func _idle(dt: float) -> void:
	if not _jets.is_empty():
		for j in _jets:
			j.emitting = false
		_place()
	_go = move_toward(_go, 0.0, dt * 2.0)
	if state == LOAD:
		for i in _s.size():
			_s[i] = 0.0
	for b in _spin:
		b.rotation.z = lerpf(b.rotation.z, 0.0, minf(1.0, dt * 4.0))
		if id == "mouse":
			b.rotation.y = lerpf(b.rotation.y, 0.0, minf(1.0, dt * 4.0))
