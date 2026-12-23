class_name Ride
extends Building
## Grundlage aller Fahrgeschäfte: Warteschlange, Einsteigen, Fahrt, Aussteigen, Pannen.

enum { LOAD, RUN, UNLOAD, BROKEN }

var seats: Array[Node3D] = []
var riders: Array[Guest] = []      ## je Sitz ein Gast oder null
var queue: Array[Guest] = []
var state := LOAD
var timer := 0.0
var run_t := 0.0
var pw := 0.0                      ## 0..1 Schwung, blendet Bewegungen weich ein
var wear := 0.0
var arms_up := false
var cam_off := Vector3(0, 1.12, 0.12)  ## Augenhöhe beim Mitfahren, vom Sitz aus
var drive := Vector2.ZERO          ## Eingabe des Spielers beim Mitfahren: x lenken, y vorwärts
var steer := ""                    ## Hinweis, falls man hier etwas steuern kann
var player_seat := -1              ## Sitz, auf dem der Spieler mitfährt
var fun := 50.0
var thrill := 0.5
var duration := 15.0
var _cool := 0.0
var _first := 0.0
var _slots: Array[Vector3] = []
var _smoke: CPUParticles3D
var speed := 0.0                   ## gemessenes Tempo eines Sitzes in m/s, für Kamera und Flammen
var turbo := 0.0                   ## 0..1, nur ab Stufe 2 und wenn der Spieler drückt
var _turbo_t := 0.0
var _turbo_cd := 0.0
var _last := Vector3.INF
var _flames: Array[Node3D] = []
var _sparks: Array[CPUParticles3D] = []


func setup(p: Park, item: String, o: Vector2i, r: int) -> void:
	super(p, item, o, r)
	fun = def.fun
	thrill = def.thrill
	duration = def.run
	riders.resize(seats.size())
	var hw: float = def.w - 0.45
	var n := int(hw * 2.0 / 0.6) + 1
	for row in 2:
		for i in n:
			var x := -hw + i * (hw * 2.0 / (n - 1))
			_slots.push_back(Vector3(x if row == 0 else -x, 0.1, def.d - (1.5 if row == 0 else 0.75)))


func seat(parent: Node3D, pos: Vector3, yaw := 0.0) -> Node3D:
	var s := Node3D.new()
	s.position = pos
	s.rotation.y = yaw
	parent.add_child(s)
	seats.push_back(s)
	return s


func slot_pos(i: int) -> Vector3:
	return global_transform * _slots[mini(i, _slots.size() - 1)]


func queue_full() -> bool:
	return queue.size() >= _slots.size()


func is_open() -> bool:
	return not closed and state != BROKEN


func rider_count() -> int:
	var n := 0
	for g in riders:
		if g != null:
			n += 1
	return n


## Kann an diesem Sitz gerade ein- und ausgestiegen werden?
func seat_ready(_i: int) -> bool:
	return true


## Haltung der Figur (siehe crowd.gdshader): 2 sitzt, 3 Arme hoch.
func pose_of(_i: int) -> int:
	return 3 if arms_up else 2


## Bewegung während der Fahrt / im Leerlauf (Unterklassen).
func _run(_dt: float) -> void:
	pass


func _idle(_dt: float) -> void:
	pass


func _start() -> void:
	pass


## Fahrt zu Ende? Standard: nach Zeit.
func _finished() -> bool:
	return run_t >= duration


func _next_free() -> int:
	for i in riders.size():
		if riders[i] == null and i != player_seat:
			return i
	return -1


func tick(dt: float) -> void:
	_boosting(dt)
	timer += dt
	_cool -= dt
	match state:
		LOAD:
			_idle(dt)
			_loading()
		RUN:
			var fast := dt * (1.0 + 0.65 * turbo)
			run_t += fast
			_run(fast)
			if _finished():
				state = UNLOAD
				timer = 0.0
				arms_up = false
		UNLOAD:
			_idle(dt)
			_unloading()
		BROKEN:
			_idle(dt)
			if timer > 14.0 and not queue.is_empty() and _cool <= 0.0:
				_cool = 0.4
				var g: Guest = queue.pop_back()
				g.leave_queue()
				g.feel(-6.0, "sad")


# --- Super- und Mega-Fahrten -----------------------------------------------------------

## Der Spieler drückt den Turbo.
func press_turbo() -> void:
	if not turbo_ready():
		return
	_turbo_t = 2.5 + 1.5 * (level - 2)
	_turbo_cd = _turbo_t + 4.0
	Game.count_stat("turbo")
	Sfx.at("boom", global_position, 0.35)
	Sfx.at("whee", global_position, 0.8)


func turbo_ready() -> bool:
	return level > 1 and state == RUN and _turbo_cd <= 0.0


func _boosting(dt: float) -> void:
	_turbo_t -= dt
	_turbo_cd -= dt
	turbo = move_toward(turbo, 1.0 if _turbo_t > 0.0 and state == RUN else 0.0, dt * 2.5)
	if seats.is_empty():
		return
	var i := maxi(0, player_seat)
	for j in riders.size():
		if riders[j] != null and riders[j].is_player:
			i = j
	var p := seat_transform(i).origin
	if _last != Vector3.INF and dt > 0.0:
		speed = lerpf(speed, minf(25.0, p.distance_to(_last) / dt), minf(1.0, dt * 6.0))
	_last = p
	if level == 3:
		var f := clampf(speed / 6.0, 0.0, 1.0) * float(state == RUN) + turbo * 0.8
		for n in _flames:
			n.visible = f > 0.05
			n.scale = Vector3(1, 1, maxf(0.05, f * (0.85 + 0.25 * sin(Game.gtime * 40.0 + n.get_index()))))
	for e in _sparks:
		# nicht dem mitfahrenden Spieler vor die Nase
		e.emitting = state == RUN and speed > 1.0 and not (seats[i].get_parent() == e.get_parent() and (player_seat >= 0 or riders[i] != null and riders[i].is_player))


## Gruppen von Sitzen, die gemeinsam in einem Wagen sitzen und in dieselbe Richtung schauen.
func _wagons() -> Dictionary:
	var o := {}
	for s in seats:
		var p := s.get_parent()
		if p == self:
			continue
		if not o.has(p):
			o[p] = []
		o[p].push_back(s)
	return o


func _decorate() -> void:
	super()
	_flames.clear()
	_sparks.clear()
	var w := _wagons()
	for p: Node3D in w:
		var l: Array = w[p]
		var yaw: float = l[0].rotation.y
		var same := l.all(func(s: Node3D) -> bool: return absf(angle_difference(s.rotation.y, yaw)) < 0.05)
		var c := Vector3.ZERO
		for s: Node3D in l:
			c += s.position / l.size()
		if same:
			var b := Basis(Vector3.UP, yaw)
			var hw := 0.0
			var back := 0.0
			for s: Node3D in l:
				var q: Vector3 = b.inverse() * (s.position - c)
				hw = maxf(hw, absf(q.x))
				back = minf(back, q.z)
			hw += 0.3
			var t := Transform3D(b, c + Vector3.UP * 0.35 + b.z * minf(0.0, back * 0.6))
			var pod := _deco(UpgradeKit.pods(hw, level), p)
			pod.transform = t
			pod.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if level == 3:
				var f := _deco(UpgradeKit.flames(hw), p)
				f.transform = t * Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.52))
				f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				_flames.push_back(f)
		if _sparks.size() < (3 if level == 2 else 6) and Game.quality > 1:
			var e := Fx.trail(level == 3)
			e.position = c + Vector3(0, 0.3, 0)
			p.add_child(e)
			_sparks.push_back(e)
			_dress.push_back(e)


## Hubsäule, die unter gehobenen Teilen mitwächst.
func _column(pos: Vector3, width := 1.0) -> Node3D:
	var n := _deco(UpgradeKit.column())
	n.position = pos
	n.set_meta("w", width)
	_stretch(n, 0.0)
	return n


func _stretch(n: Node3D, h: float) -> void:
	if n == null or not is_instance_valid(n):
		return
	n.visible = h > 0.04
	var w: float = n.get_meta("w", 1.0)
	n.scale = Vector3(w, maxf(0.01, h), w)


## 0 auf Stufe 1, sonst der Wert für Super oder Mega.
func _by(normal: float, super_: float, mega: float) -> float:
	return [normal, super_, mega][level - 1]


func _refit() -> void:
	duration = def.run * _by(1.0, 1.1, {"whale": 1.35, "panda": 1.3, "volcano": 1.5, "space": 1.25, "rollpizza": 1.45, "frog": 1.3, "prop": 1.2, "giraffe": 1.0}.get(id, 1.15))
	_upgrade_parts()


## Unterklassen bauen hier ihre Zusatzmechanik ein.
func _upgrade_parts() -> void:
	pass


func _loading() -> void:
	var cnt := rider_count()
	var someone := cnt > 0 or player_seat >= 0
	if not closed and not queue.is_empty() and _cool <= 0.0:
		var i := _next_free()
		if i >= 0 and seat_ready(i) and queue[0].at_slot():
			var g: Guest = queue.pop_front()
			riders[i] = g
			if cnt == 0:
				_first = timer
			g.board(self, i)
			if price > 0:
				Game.earn(price)
				income += price
			visits += 1
			_cool = 0.28
			return
	if not someone:
		_first = timer
		return
	var wait := timer - _first
	var full := _next_free() < 0
	var settled := true
	for g in riders:
		if g != null and g.state != Guest.RIDE:
			settled = false
	if settled and (full or (wait > 5.0 and queue.is_empty()) or wait > 14.0):
		state = RUN
		run_t = 0.0
		timer = 0.0
		pw = 0.0
		_start()
		Sfx.at("bell", global_position)


func _unloading() -> void:
	if _cool > 0.0:
		return
	for i in riders.size():
		if riders[i] != null:
			if seat_ready(i):
				var g := riders[i]
				riders[i] = null
				g.unboard(self)
				_cool = 0.1
			return
	# leer: neue Runde oder Panne
	timer = 0.0
	_first = 0.0
	wear = minf(1.0, wear + (0.035 + thrill * 0.03) * park.director.level() * _by(1.0, 0.6, 0.35))
	if randf() < (wear - 0.25) * 0.22 and player_seat < 0:
		break_down()
	else:
		state = LOAD


func break_down() -> void:
	state = BROKEN
	timer = 0.0
	Sfx.at("break", global_position)
	Game.toast.emit("%s ist kaputt!" % def.name, "repair")
	if _smoke == null:
		_smoke = Fx.smoke()
		_smoke.position = Vector3(0, minf(def.h * 0.4, 3.0), -1)
		add_child(_smoke)
	_smoke.emitting = true


func repair() -> void:
	wear = 0.0
	if state == BROKEN:
		state = LOAD
		timer = 0.0
		_first = 0.0
		Sfx.at("fixed", global_position)
		Fx.burst(park, global_position + Vector3.UP * 3.0, "stars")
	if _smoke:
		_smoke.emitting = false


## Weicher Verlauf für Anfahren und Ausrollen.
func _ease(ramp := 3.0) -> float:
	return smoothstep(0.0, ramp, run_t) * smoothstep(0.0, ramp, duration - run_t)


## Spaß mit Ausbaustufe, davon hängen Laune und fairer Preis ab.
func joy() -> float:
	return fun * _by(1.0, 1.5, 2.2)


## Alle Gäste rauswerfen (Abriss).
func evacuate() -> void:
	for g in queue.duplicate():
		g.leave_queue()
	queue.clear()
	for i in riders.size():
		if riders[i] != null:
			riders[i].unboard(self)
			riders[i] = null


func seat_transform(i: int) -> Transform3D:
	return seats[i].global_transform


func to_dict() -> Dictionary:
	var d := super()
	d["w"] = wear
	d["c"] = closed
	return d


func from_dict(d: Dictionary) -> void:
	super(d)
	wear = float(d.get("w", 0.0))
	closed = bool(d.get("c", false))
