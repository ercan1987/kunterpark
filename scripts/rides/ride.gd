class_name Ride
extends Building
## Grundlage aller Fahrgeschäfte: Warteschlange, Einsteigen, Fahrt, Aussteigen, Pannen.

enum { LOAD, RUN, UNLOAD, BROKEN }

const CALM := [0.8, 0.86, 0.92]    ## Tempo je Stufe: ruhig, und jede Stufe nur ein wenig flotter
static var wild := false           ## Einstellung „Schnelle Bahnen“: echtes Tempo, nur nach einer Rechenaufgabe (FastUi)

var seats: Array[Node3D] = []
var riders: Array[Guest] = []      ## je Sitz ein Gast oder null
var queue: Array[Guest] = []
var state := LOAD
var timer := 0.0
var run_t := 0.0
var pw := 0.0                      ## 0..1 Schwung, blendet Bewegungen weich ein
var wear := 0.0
var grave := false                 ## zu lange kaputt: großer Schaden, die Reparatur dauert länger
var arms_up := false
var cam_off := Vector3(0, 1.26, -0.58)  ## Auge beim Mitfahren, vom Sitz aus: ein Stück hinter dem Kopf
var cam_tilt := -0.24              ## leicht nach unten, damit man den Wagen vor sich sieht
var snap := Vector3(0.8, 1.2, 2.7)  ## von hier knipst die Fahrtkamera, vom Sitz aus
var whirls := false                ## dreht sich um sich selbst: Der Blick folgt der Reise, nicht dem Sitz
var nods := false                  ## steigt und sinkt gerade: Der Blick geht mit hoch und runter
var drive := Vector2.ZERO          ## Eingabe des Spielers beim Mitfahren: x lenken, y vorwärts
var steer := ""                    ## Hinweis, falls man hier etwas steuern kann
var jumped := 0                    ## zählt hoch, wenn der Sitz an einen ganz anderen Ort springt
var player_seat := -1              ## Sitz, auf dem der Spieler mitfährt
var fun := 50.0
var thrill := 0.5
var duration := 15.0
var tall := 1                     ## 1 bis 3: so hoch ist sie gebaut, siehe Tall
var high := 0.0                   ## um so viele Meter höher als normal
var _cool := 0.0
var _hum_v := 0.0
var _ear_at := Vector3.ZERO
var _clocks: Array[float] = []    ## Uhren für die eigenen Geräusche, siehe RideSounds
var _first := 0.0
var _slots: Array[Vector3] = []
var _smoke: CPUParticles3D


func setup(p: Park, item: String, o: Vector2i, r: int) -> void:
	super(p, item, o, r)
	fun = def.fun
	thrill = def.thrill
	_clocks = RideSounds.clocks(id if id != "" else str(def.get("id", "")))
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
	return super() and state != BROKEN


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


## So schnell vergeht die Fahrt. Im schnellen Modus legen wilde Bahnen kräftig zu, sanfte nur ein wenig.
func pace() -> float:
	return CALM[level - 1] * (lerpf(1.15, 1.9, smoothstep(0.25, 0.7, thrill)) if wild else 1.0)


## Freier Fall für Türme im schnellen Modus: Höhe nach t Sekunden, das letzte Drittel bremst weich.
static func plunge(t: float, from: float, to: float) -> float:
	var d := from - to
	var t1 := sqrt(2.0 * 0.66 * d / 9.8)
	if t < t1:
		return from - 4.9 * t * t
	var v := 9.8 * t1
	var a := v * v / (2.0 * 0.34 * d)
	var q := minf(t - t1, v / a)
	return from - 0.66 * d - v * q + 0.5 * a * q * q


## Fahrt zu Ende? Standard: nach Zeit.
func _finished() -> bool:
	return run_t >= duration


func shut_reason() -> String:
	return "broken" if state == BROKEN else super()


func _next_free() -> int:
	for i in riders.size():
		if riders[i] == null and i != player_seat:
			return i
	return -1


func tick(dt: float) -> void:
	timer += dt
	_cool -= dt
	match state:
		LOAD:
			_idle(dt)
			if not park.trouble.dark:
				_loading()
		RUN:
			var slow: float = dt * pace()
			run_t += slow
			_run(slow)
			_voices(dt)
			_engine(dt)
			if _finished():
				state = UNLOAD
				Sfx.at("done", global_position, 0.35)
				timer = 0.0
				arms_up = false
		UNLOAD:
			_idle(dt)
			_unloading()
		BROKEN:
			_idle(dt)
			if timer > 2.0 and not queue.is_empty() and _cool <= 0.0:
				_cool = 0.3
				var g: Guest = queue.pop_back()
				g.leave_queue()
				g.feel(-6.0, "sad")
				g.miss("broken", 1.5)
			if timer > GRAVE and not grave:
				grave = true
				Fx.burst(park, global_position + Vector3.UP * 2.5, "dust", 3.0)
				Sfx.at("break", global_position)
				Game.news(Loc.f("%s: Der Schaden ist jetzt groß!", title()), "warn", self)
			elif grave and randf() < dt * 0.5:
				Fx.burst(park, global_position + Vector3(randf_range(-1.5, 1.5), 1.6, randf_range(-1.5, 1.5)), "sparks")


## Von hier kommen die Geräusche der Bahn.
## Die Stelle der Bahn, die dem Hörer am nächsten ist: Große und hohe Bahnen hört man an ihrem Rand, nicht erst in der Mitte.
func ear() -> Vector3:
	if Sfx.aboard == self:
		return Sfx.listener
	var q := to_local(Sfx.listener)
	var w := float(def.w) * 0.8
	var d := float(def.d) * 0.8
	return to_global(Vector3(clampf(q.x, -w, w), clampf(q.y, 0.8, maxf(1.5, float(def.h) * 0.8)), clampf(q.z, -d, d)))


## Motor, Räder, Wasser und Fahrtwind: schwellen mit dem Tempo an und ab.
func _engine(dt: float) -> void:
	if dt <= 0.0:
		return
	var v := 1.0
	if not seats.is_empty():
		var at := seat_transform(0).origin
		v = at.distance_to(_ear_at) / dt
		_ear_at = at
		if v > 60.0:
			return
	_hum_v = lerpf(_hum_v, v, minf(1.0, dt * 6.0))
	_hum(ear(), _hum_v)


func _hum(p: Vector3, v: float) -> void:
	var l := RideSounds.hum(id, def.get("group", ""), kind_of_sound())
	var mine: bool = Sfx.aboard == self
	for i in l.size():
		var e: Array = l[i]
		var m := clampf(v / float(e[2]), 0.0, 1.0)
		var wind: bool = e[0] == "air"
		Sfx.drive(int(get_instance_id()) * 4 + i, e[0], p, float(e[1]) * (m * m if wind else 0.22 + 0.78 * m) * (1.25 if mine else 1.0), lerpf(e[3], e[4], m), mine)


func kind_of_sound() -> String:
	return ""


## Freude hört man nur hier an der Bahn, mal lauter, mal leiser, mal gar nicht.
func _voices(dt: float) -> void:
	if id == "carousel":
		Sfx.tune(global_position)
	RideSounds.run(id, _clocks, dt, ear())
	if rider_count() == 0:
		return
	var p := ear()
	if id in ["frog", "lily"] and randf() < dt * 0.25:
		Sfx.at("croak", p, 0.45)
	elif def.get("group", "") == "high" and randf() < dt * 0.3:
		Sfx.at("whoosh", p, 0.4)
	if arms_up and thrill > 0.25 and randf() < dt * 0.7:
		Sfx.at(("scream" if thrill > 0.6 and rider_count() > 4 and randf() < 0.45 else ["woo", "whee"].pick_random()) as String, p, 0.35 + thrill * 0.35)
	elif randf() < dt * 0.22:
		Sfx.at(["giggle", "kidslaugh", "woah"].pick_random() if thrill > 0.3 else ["giggle", "giggle", "kidslaugh"].pick_random(), p, 0.55)


# --- Umbauten ---------------------------------------------------------------------------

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
	# Was an der Bahn selbst dazukommt
	for l in range(2, level + 1):
		if l < level and (id in ModelsGrow.SWAP or CoasterTypes.has(id)):
			continue
		var n := "grow_%s_%d" % [id, l]
		if ResourceLoader.exists("res://assets/meshes/%s.res" % n):
			_deco(Catalog.mesh(n))
		if ResourceLoader.exists("res://assets/meshes/%s_on.res" % n):
			var at := _part_named(self, ModelsGrow.ON[id])
			if at:
				_deco(Catalog.mesh(n + "_on"), at)
	# Wagen bekommen Zierleisten und eine Fahne
	if id in ["carousel", "ferris", "eggs"]:
		return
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
			var pod := _deco(UpgradeKit.pods(hw + 0.3, level), p)
			pod.transform = Transform3D(b, c + Vector3.UP * 0.35 + b.z * minf(0.0, back * 0.6))
			pod.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _part_named(n: Node, mesh_name: String) -> MeshInstance3D:
	for c in n.get_children():
		if c is MeshInstance3D and c.mesh and c.mesh.resource_path.get_file() == mesh_name + ".res":
			return c
		var f := _part_named(c, mesh_name)
		if f:
			return f
	return null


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
	duration = def.run
	_upgrade_parts()
	if high > 0.0:
		_tower()


## Höher bauen. Die Werte stehen danach in def, damit alle, die nach der Höhe fragen, die richtige sehen.
func set_tall(n: int) -> void:
	n = clampi(n, 1, 3)
	if not Tall.fits(id) or n == tall:
		return
	clear_out()
	tall = n
	high = float(Tall.T[id].step) * (n - 1)
	var base: Dictionary = Catalog.item(id)
	def = base.duplicate()
	def.h = float(base.h) + high * (1.0 if id != "ferris" else 2.1)
	def.run = float(base.run) * (1.0 + 0.35 * (n - 1))
	def.fun = float(base.fun) * (1.0 + 0.24 * (n - 1))
	def.thrill = minf(1.0, float(base.thrill) + 0.13 * (n - 1))
	fun = def.fun
	thrill = def.thrill
	for c: Vector2i in park.low.keys():
		if is_same(park.low[c], self):
			park.low.erase(c)
	for c in Tall.wheel_cells(self, n):
		park.low[c] = self
	_grown()
	set_level(level)


## Unterklassen rücken hier Kopf, Hut oder Rad an die neue Höhe.
func _grown() -> void:
	pass


func _tower() -> void:
	var t: Dictionary = Tall.T[id]
	for q: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if str(q.get_meta("part", "")).get_slice("__", 0) == t.mesh or q.get_parent() == self and q in _dress and "grow_" in q.mesh.resource_path and q.mesh.get_aabb().end.y > float(t.to) + 0.6:
			if not q.has_meta("low"):
				q.set_meta("low", q.mesh)
			q.mesh = Tall.mesh(q.get_meta("low"), t.from, t.to, high, t.copy, t.r)


## Unterklassen bauen hier ihre Zusatzmechanik ein.
func _upgrade_parts() -> void:
	pass


func _loading() -> void:
	var cnt := rider_count()
	var someone := cnt > 0 or player_seat >= 0
	if not is_open():
		# zu: niemand steht mehr an
		if not queue.is_empty() and _cool <= 0.0:
			_cool = 0.2
			var out: Guest = queue.pop_back()
			out.leave_queue()
		if not someone:
			_first = timer
			return
	elif not queue.is_empty() and _cool <= 0.0:
		var i := _next_free()
		if i >= 0 and seat_ready(i) and queue[0].at_slot():
			var g: Guest = queue.pop_front()
			riders[i] = g
			if cnt == 0:
				_first = timer
			g.board(self, i)
			if price > 0 and g.ticket != "band":
				var paid := park.rank.pay(price, "ride")
				Game.earn(paid, "ride")
				income += paid
			visits += 1
			_cool = 0.16 if park.research.has("board") else 0.28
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
	if settled and (full or (wait > 5.0 and queue.is_empty()) or wait > (9.0 if park.research.has("board") else 14.0)):
		state = RUN
		run_t = 0.0
		timer = 0.0
		pw = 0.0
		_start()
		if id == "carousel":
			Sfx.tune_start(global_position)
		else:
			Sfx.at(Sfx.jingle(id), global_position, 0.55)
			if park.crowd.player and Park.pos_of(gate()).distance_to(park.crowd.player.pos) < 16.0:
				Fx.hint(park, Park.pos_of(gate()) + Vector3.UP * 2.3, "Los geht’s!", "ride")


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
				if randf() < 0.3:
					Sfx.at(["giggle", "yay"].pick_random() if thrill < 0.6 else ["giggle", "kidslaugh", "hooray", "yay"].pick_random(), g.pos, 0.6)
			return
	# leer: neue Runde oder Panne
	timer = 0.0
	_first = 0.0
	wear = minf(1.0, wear + (0.035 + thrill * 0.03) * (1.4 if wild else 1.0) * park.director.level() / park.roomy() * _by(1.0, 0.6, 0.35) * (0.5 if park.research.has("whisper") else 1.0) * park.director.fx("wear"))
	if randf() < (wear - 0.3) * 0.32 and player_seat < 0:
		break_down()
	else:
		state = LOAD


const GRAVE := 70.0                ## nach so vielen Sekunden wird aus einer Panne ein großer Schaden


func break_down() -> void:
	state = BROKEN
	timer = 0.0
	Sfx.at("break", global_position)
	Game.news(Loc.f("%s ist kaputt!", def.name), "repair", self)
	if _smoke == null:
		_smoke = Fx.smoke()
		_smoke.position = Vector3(0, minf(def.h * 0.4, 3.0), -1)
		add_child(_smoke)
	_smoke.emitting = true


func repair() -> void:
	wear = 0.0
	grave = false
	fix = 0.0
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
	return fun * _by(1.0, 1.5, 2.2) * (1.0 + 0.14 * thrill if wild else 1.0) * (1.0 + Themes.bonus(self)) * (1.25 if Game.isle == "cloud" and def.group == "high" else 1.0) * (park.director.fx("joy") * park.rank.joy(self) if park and park.director else 1.0)


## Alle Gäste rauswerfen (Abriss).
func evacuate() -> void:
	for g in queue.duplicate():
		g.leave_queue()
	queue.clear()
	for i in riders.size():
		if riders[i] != null:
			riders[i].unboard(self)
			riders[i] = null


func clear_out() -> void:
	evacuate()
	state = LOAD


## Von diesem Platz aus schaut, wer selbst mitfährt.
func eye_seat(i: int) -> Transform3D:
	return seat_transform(i)


func seat_transform(i: int) -> Transform3D:
	return seats[i].global_transform


func to_dict() -> Dictionary:
	var d := super()
	d["w"] = wear
	if tall > 1:
		d["tall"] = tall
	d["c"] = closed
	return d


func from_dict(d: Dictionary) -> void:
	super(d)
	wear = float(d.get("w", 0.0))
	set_tall(int(d.get("tall", 1)))
	closed = bool(d.get("c", false))
