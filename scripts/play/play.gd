class_name Play
extends Node3D
## Das Spiel im Spiel: alles, was man erlebt, wenn man selbst durch den Park läuft.
## Funkelspuren, goldene Bommel, Figuren mit Aufträgen, Spielzeug und Sterne beim Mitfahren.
## Läuft nur, solange die eigene Figur im Park ist, und rechnet in echter Zeit (nicht im Parktempo).

const TRAILS := 5                  ## so viele Funkelspuren liegen gleichzeitig
const GOLD := Color(1.0, 0.72, 0.02)
const GIVERS := 3                  ## so viele Figuren haben einen Auftrag
const XP := {"rides": 8, "snacks": 3, "wins": 10, "gifts": 5, "fixed": 6, "nights": 8, "stamp": 10, "trash": 1, "home": 5, "photos": 2, "lost_kids": 15, "rascals": 8, "starred": 10, "cashed": 6, "hunts": 10, "pet": 2}

var park: Park
var ui: PlayUi
var p: PlayerGuest
var on := false
var quest: Quest
var waiting: Array[Actor] = []     ## haben einen Auftrag für danach, höchstens drei
var givers: Array[Actor] = []
var speed := 1.0

var _trails: Array[Dictionary] = []    ## {pts: Array[Vector3], got: int, wait: float}
var _spark_mm: MultiMesh
var _gems: Array[MeshInstance3D] = []
var _scooter: MeshInstance3D
var _arrow: MeshInstance3D
var _bunch: MeshInstance3D
var _beam: MeshInstance3D
var _combo := 0
var _combo_t := 0.0
var _giver_t := 1.0
var _hello := 4.0
var _photo_n := 0
var _tip := -1.0                       ## Hinweis beim allerersten Besuch
var _toy_t := 0.0                      ## Pause bis zum nächsten Benutzen
var _wet := {}                         ## gerade nass gespritzte Gäste
var _keys := {}                        ## Klaviertasten, auf denen gerade jemand steht
var _jet := 0.0
var _bounce := 0
# beim Mitfahren
var _stars: Array[Dictionary] = []     ## {n: Node3D, t, at: Vector3 (fester Platz im Park), gold: bool}
var _star_t := 0.0
var _caught := 0
var _seen := 0
var _ride: Ride
var _snap: Image
var _snapped := false


func _init(pk: Park) -> void:
	park = pk


func _ready() -> void:
	_spark_mm = _many("play_spark", 160)
	for k: String in ["scooter", "arrow", "beam", "bunch"]:
		var m := MeshInstance3D.new()
		m.visible = false
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if k != "scooter" else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		m.material_override = park.world.toy
		add_child(m)
		set("_" + k, m)
	_arrow.mesh = Catalog.mesh("play_arrow")
	_bunch.mesh = Catalog.mesh("play_bunch")
	var c := CylinderMesh.new()
	c.top_radius = 0.75
	c.bottom_radius = 0.75
	c.height = 7.0
	c.cap_top = false
	c.cap_bottom = false
	_beam.mesh = c
	var bm := ShaderMaterial.new()
	bm.shader = preload("res://shaders/beam.gdshader")
	_beam.material_override = bm
	Game.did.connect(_did)
	Game.rare_met.connect(func(_g: Guest) -> void: gain(15))


func _many(mesh: String, n: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Catalog.mesh(mesh)
	mm.instance_count = n
	mm.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = park.world.toy
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-200, -10, -220), Vector3(400, 80, 400))
	add_child(mi)
	return mm


# --- An und aus ------------------------------------------------------------------------------------------

func _start() -> void:
	on = true
	_photo_n = 0
	_giver_t = 0.6
	_tip = 3.0 if Hero.data().done.is_empty() else -1.0
	_trails.clear()
	for i in TRAILS:
		_trails.push_back({"pts": [], "got": 0, "wait": 0.0})
	_place_gems()


func _stop() -> void:
	on = false
	if quest:
		quest.end()
		quest = null
	for a in givers:
		a.queue_free()
	givers.clear()
	waiting.clear()
	_drop_stars()
	_ride = null
	_spark_mm.visible_instance_count = 0
	for g in _gems:
		g.queue_free()
	_gems.clear()
	for m: MeshInstance3D in [_scooter, _arrow, _beam, _bunch]:
		m.visible = false


func _process(dt: float) -> void:
	p = park.crowd.player
	if p == null:
		if on:
			_stop()
		return
	dt = minf(dt, 0.1)
	if not on:
		_start()
	if Game.speed <= 0.0:
		return
	_toy_t = maxf(0.0, _toy_t - dt)
	if _tip > 0.0:
		_tip -= dt
		if _tip <= 0.0 and quest == null and ui:
			ui.pop("Wer ein gelbes ! trägt, hat ein Abenteuer für dich!", "talk")
	_ride_fun(dt)
	if p.state != Guest.RIDE:
		_sparks(dt)
		_find_gems()
		_grounds(dt)
	_givers(dt)
	_greet(dt)
	if quest and not (ui and ui.paused()):   # beim Reden steht die Uhr
		quest.tick(dt)
	_guide(dt)
	_bunch.visible = p.float_t > 0.0 and not park.crowd.first_person
	if _bunch.visible:
		_bunch.transform = Transform3D(Basis(Vector3.UP, p.yaw) * Basis(Vector3.BACK, sin(Game.gtime * 1.3) * 0.08), p.pos)
	var s := p.scoot and p.state in [Guest.FREE, Guest.EMOTE]
	_scooter.visible = s and not park.crowd.first_person
	if s:
		_scooter.mesh = Catalog.mesh("play_scooter%d" % int(Hero.has("super")))
		_scooter.transform = Transform3D(Basis(Vector3.UP, p.yaw), p.pos)
		if Hero.has("super") and p._roll.length() > 3.0 and randf() < dt * 14.0:
			Fx.puff(park, p.pos - Vector3(sin(p.yaw), -0.15, cos(p.yaw)) * 0.4, Fx.PARTY.pick_random())
	if Hero.has("crown") and p.hat < 0 and p.state == Guest.FREE and int(Game.gtime) % 7 == 0:
		p.hat = 2


# --- Funken (Erlebnispunkte) ------------------------------------------------------------------------------

func gain(n: int, big := false) -> void:
	if n <= 0:
		return
	if Hero.has("gold"):
		n *= 2
	var was := Hero.level()
	Hero.data().xp += n
	if ui:
		ui.plus(n, big)
		if Hero.level() > was:
			ui.level_up(Hero.level())


func _did(id: String, n: int) -> void:
	if not on:
		return
	if quest:
		quest.did(id, n)
	if id == "photos":
		_photo_n += 1
		if _photo_n > 5:
			return
	if XP.has(id):
		gain(int(XP[id]) * clampi(n, 1, 5))


## Eine Spur aus Funken entlang der Wege.
func _new_trail(t: Dictionary) -> void:
	var here := Park.cell_of(p.pos)
	var cells: Array[Vector2i] = []
	for y in range(-14, 15):
		for x in range(-14, 15):
			var c := here + Vector2i(x, y)
			if park.is_path(c) and Vector2(x, y).length() > 3.0 and not _trails.any(func(o: Dictionary) -> bool: return o.pts.any(func(q: Vector3) -> bool: return Park.cell_of(q) == c)):
				cells.push_back(c)
	if cells.is_empty():
		t.wait = 3.0
		return
	var c: Vector2i = cells.pick_random()
	var from := Vector2i(-999, 0)
	var way: Array[Vector2i] = [c]
	for i in 6:
		var o: Array[Vector2i] = []
		for d in Park.DIRS:
			var q := c + d
			if park.is_path(q) and q != from and not q in way:
				o.push_back(q)
		if o.is_empty():
			break
		from = c
		# gern geradeaus, das sieht nach einer Spur aus
		var fwd := way[-1] - way[-2] if way.size() > 1 else Vector2i.ZERO
		c = c + fwd if c + fwd in o and randf() < 0.75 else o.pick_random()
		way.push_back(c)
	var pts := []
	for i in way.size():
		var a := Park.pos_of(way[i])
		pts.push_back(a)
		if i + 1 < way.size():
			pts.push_back(a.lerp(Park.pos_of(way[i + 1]), 0.5))
	# manche Spuren hüpfen in die Luft
	var arc := randf() < 0.35 and pts.size() > 6
	for i in pts.size():
		pts[i] += Vector3.UP * (0.55 + (sin(PI * (i - 2) / 4.0) * 0.95 if arc and i >= 2 and i <= 6 else 0.0))
	t.pts = pts
	t.got = 0
	t["all"] = pts.size()


func _sparks(dt: float) -> void:
	_combo_t -= dt
	if _combo_t <= 0.0:
		_combo = 0
	var n := 0
	var me := p.pos + Vector3.UP * 0.55
	var reach := 3.2 if Hero.has("magnet") else 0.95
	for t in _trails:
		if t.pts.is_empty():
			t.wait -= dt
			if t.wait <= 0.0:
				_new_trail(t)
			continue
		var i := 0
		while i < t.pts.size():
			var q: Vector3 = t.pts[i]
			var d := q.distance_to(me)
			if d < reach and reach > 1.0:
				q = q.move_toward(me, dt * 11.0)
				t.pts[i] = q
				d = q.distance_to(me)
			if d < 0.95 and absf(q.y - me.y) < 0.9:
				t.pts.remove_at(i)
				t.got += 1
				_combo += 1
				_combo_t = 1.6
				Sfx.tone(mini(_combo - 1, 15), 0.32)
				Fx.puff(park, q, Color("ffd23f"))
				gain(1)
				Fx.hint(park, p.pos + Vector3.UP * 1.55, "+%d" % _combo, "spark")
				if t.pts.is_empty():
					t.wait = randf_range(5.0, 12.0)
					if int(t.got) >= int(t.all):
						p.money += 3
						gain(4)
						ui.pop("Ganze Spur gesammelt! +3 Taschengeld", "spark")
				continue
			if n < 160 and d < 60.0:
				_spark_mm.set_instance_transform(n, Transform3D(Basis(Vector3.UP, Game.gtime * 2.4 + i * 0.5), q + Vector3.UP * sin(Game.gtime * 3.0 + i * 0.7) * 0.06))
				n += 1
			i += 1
		# weit weg: anderswo neu, damit immer etwas in der Nähe liegt
		if not t.pts.is_empty() and (t.pts[0] as Vector3).distance_to(me) > 48.0:
			t.pts = []
			t.wait = 0.5
	_spark_mm.visible_instance_count = n


# --- Goldene Bommel --------------------------------------------------------------------------------------

## Zehn Stück je Insel: fünf auf Dächern, der Rest versteckt hinter Bahnen und am Rand.
func _place_gems() -> void:
	for g in _gems:
		g.queue_free()
	_gems.clear()
	var shops := park.buildings.filter(func(b: Building) -> bool: return b is Shop)
	var rides := park.buildings.filter(func(b: Building) -> bool: return b is Ride and not b is Coaster)
	var key := func(a: Building, b: Building) -> bool: return hash(a.origin) < hash(b.origin)
	shops.sort_custom(key)
	rides.sort_custom(key)
	var edge := Rect2(Vector2(Park.pos_of(Park.area.position).x, Park.pos_of(Park.area.position).z), Vector2(Park.area.size) * 2.0)
	for i in Hero.GEMS:
		var at := Vector3.INF
		if i < 5 and shops.size() > i:
			var b: Building = shops[i]
			at = b.position + Vector3.UP * (float(b.def.h) + 0.25)
		elif i in [5, 6, 7] and rides.size() > i - 5:
			var b: Building = rides[i - 5]
			for s: float in [0.0, 0.6, -0.6, 1.2, -1.2]:
				var q: Vector3 = b.global_transform * Vector3(b.size.x * s, 0, -float(b.def.d) - 1.0)
				var c := Park.cell_of(q)
				if Park.inside(c) and park.building_at(c) == null and not park.is_path(c):
					at = Park.pos_of(c)
					break
		if at == Vector3.INF:
			# am Rand der Insel, immer an derselben Stelle
			var r := RandomNumberGenerator.new()
			r.seed = hash([Game.isle, i])
			for k in 40:
				var side := (i + k) % 4
				var f := r.randf_range(0.08, 0.92)
				var q := Vector3(edge.position.x + edge.size.x * (f if side < 2 else [0.04, 0.96][side - 2]), 0, edge.position.y + edge.size.y * (f if side >= 2 else [0.04, 0.9][side]))
				var c := Park.cell_of(q)
				if Park.inside(c) and park.building_at(c) == null and not park.is_path(c):
					at = Park.pos_of(c)
					break
		var m := MeshInstance3D.new()
		m.mesh = Catalog.mesh("play_gem")
		m.material_override = park.world.toy
		m.position = at if at != Vector3.INF else Vector3(0, -50, 0)
		m.visible = not i in Hero.gems()
		add_child(m)
		_gems.push_back(m)


func _find_gems() -> void:
	for i in _gems.size():
		var m := _gems[i]
		if not m.visible:
			continue
		m.rotation.y = Game.gtime * 1.3
		var d := p.pos + Vector3.UP * 0.4 - m.position
		if Vector2(d.x, d.z).length() < 1.35 and absf(d.y) < 1.5:
			m.visible = false
			Hero.gems().push_back(i)
			var n := Hero.gems().size()
			Fx.burst(park, m.position + Vector3.UP * 0.5, "confetti")
			Fx.burst(park, m.position + Vector3.UP * 0.5, "stars")
			Sfx.ui("fanfare")
			gain(25, true)
			ui.card("Goldener Bommel!", "%d von %d auf dieser Insel gefunden." % [n, Hero.GEMS] if n < Hero.GEMS else "Alle %d gefunden! Du bist ein Meisterdetektiv." % n, "search" if n < Hero.GEMS else "trophy", 3 if n >= Hero.GEMS else 0)
			if n >= Hero.GEMS:
				p.money += 100


## Der nächste noch versteckte Bommel, für den Hinweis im Pass.
func near_gem() -> float:
	var best := 9999.0
	for m in _gems:
		if m.visible:
			best = minf(best, m.position.distance_to(p.pos))
	return best


# --- Figuren mit Aufträgen --------------------------------------------------------------------------------

func _givers(dt: float) -> void:
	_giver_t -= dt
	if _giver_t <= 0.0:
		_giver_t = 1.5
		for a in givers.duplicate():
			# zu weit weg oder Weg abgerissen: woanders neu
			if a.position.distance_to(p.pos) > 62.0 and not a in waiting or not park.is_path(Park.cell_of(a.position)):
				_drop_giver(a)
		if givers.size() < GIVERS and quest == null:
			_new_giver()
	for a in givers:
		var near := a.position.distance_to(p.pos)
		var l: Label3D = a.get_node_or_null("Mark")
		if l:                              # aus der Ferne größer, damit man es über den Köpfen sieht
			l.pixel_size = 0.0042 * clampf(near / 3.6, 1.0, 9.0)
		if a.pose == 9 and Game.gtime > float(a.get_meta("till", 0.0)):
			a.pose = 0
		if a.goal == Vector3.INF and near < 7.0:
			a.look_to(p.pos)
			if a.pose == 0 and near > 2.4 and randf() < dt * 0.6:
				a.pose = 9
				a.set_meta("till", Game.gtime + 1.4)


func _new_giver() -> void:
	var here := Park.cell_of(p.pos)
	var first := givers.is_empty()
	var spots: Array[Vector2i] = []
	for y in range(-15, 16):
		for x in range(-15, 16):
			var c := here + Vector2i(x, y)
			var d := Vector2(x, y).length()
			if park.is_path(c) and d > (2.5 if first else 6.0) and d < (6.5 if first else 15.0) and Park.DIRS.any(func(v: Vector2i) -> bool: return not park.is_path(c + v)) and not givers.any(func(a: Actor) -> bool: return a.position.distance_to(Park.pos_of(c)) < 11.0):
				spots.push_back(c)
	if spots.is_empty():
		return
	var kinds := Quest.LIST.keys().filter(func(k: String) -> bool: return not givers.any(func(a: Actor) -> bool: return a.get_meta("quest") == k) and Quest.fits(k, self))
	if kinds.is_empty():
		return
	# erst einmal alles zeigen, was man noch nicht kennt
	var done: Dictionary = Hero.data().done
	kinds.shuffle()
	kinds.sort_custom(func(a: String, b: String) -> bool: return int(done.get(a, 0)) < int(done.get(b, 0)))
	var k: String = kinds[0] if randf() < 0.8 else kinds.pick_random()
	if int(done.get("teddy", 0)) + done.size() == 0 and "hide" in kinds:
		k = "hide" if first else k
	var who: String = Quest.LIST[k].who
	var a := Actor.new(who) if who != "gast" else Actor.somebody()
	var c: Vector2i = spots.pick_random()
	if first:                              # die erste Figur steht gleich im Blick
		var f := Vector2(-sin(p.cam_yaw), -cos(p.cam_yaw))
		spots.sort_custom(func(x: Vector2i, y: Vector2i) -> bool: return Vector2(x - here).normalized().dot(f) > Vector2(y - here).normalized().dot(f))
		c = spots[0]
	a.position = Park.pos_of(c)
	a.set_meta("quest", k)
	a.set_meta("name", Quest.LIST[k].name if who != "gast" else Guest.NAMES.pick_random())
	a.mood = 1
	add_child(a)
	_mark(a, true)
	a.look_to(p.pos)
	givers.push_back(a)


## Gelbes Ausrufezeichen über dem Kopf
func _mark(a: Actor, show_: bool) -> void:
	var l: Label3D = a.get_node_or_null("Mark")
	if l == null:
		l = Label3D.new()
		l.name = "Mark"
		l.text = "!"
		l.font = UiKit.bold
		l.font_size = 150
		l.outline_size = 44
		l.modulate = GOLD
		l.outline_modulate = Color.WHITE
		l.no_depth_test = true              # auch hinter Köpfen und Buden zu sehen
		l.layers = 1 << 9                   # die Fahrtkamera sieht diese Ebene nicht
		l.render_priority = 3
		l.outline_render_priority = 2
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.pixel_size = 0.0042
		l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		l.position.y = (a.height() + 0.2) / a.scale.y
		a.add_child(l)
		var tw := l.create_tween().set_loops()
		tw.tween_property(l, "position:y", l.position.y + 0.16, 0.45).set_trans(Tween.TRANS_SINE)
		tw.tween_property(l, "position:y", l.position.y, 0.45).set_trans(Tween.TRANS_SINE)
	l.visible = show_


func _drop_giver(a: Actor) -> void:
	waiting.erase(a)
	givers.erase(a)
	Fx.puff(park, a.position + Vector3.UP * 0.6, Color("fffdf8"))
	a.queue_free()


func acts(o: Array) -> void:
	if p == null:
		return
	if p.state in [Guest.FREE, Guest.SIT, Guest.EMOTE] and not (quest and quest.id == "dance"):
		for a in givers:
			if a.position.distance_to(p.pos) < 2.5:
				o.push_front({"text": "%s braucht dich!" % a.get_meta("name"), "icon": "talk", "do": func() -> void:
					if ui:
						ui.offer(a)})
				break
	if quest:                              # steht dann vor allem anderen
		quest.acts(o)


func begin(a: Actor) -> void:
	if not is_instance_valid(a):
		return
	if quest:
		_put_back()
	_mark(a, false)
	givers.erase(a)
	waiting.erase(a)
	quest = Quest.make(a.get_meta("quest"), self, a)
	quest.begin()
	Sfx.ui("star")


## Den laufenden Auftrag beiseitelegen: Wer ihn gab, wartet an seinem Platz und lässt neu anfangen.
func _put_back() -> void:
	var g := quest.giver
	var a := Actor.new(g.who)
	a.dress = g.dress
	a.position = g.position if park.is_path(Park.cell_of(g.position)) else Park.pos_of(Park.cell_of(p.pos))
	a.set_meta("quest", quest.id)
	a.set_meta("name", g.get_meta("name"))
	quest.end()
	quest = null
	if is_instance_valid(g):
		g.queue_free()
	a.mood = 1
	add_child(a)
	givers.push_back(a)
	remember(a)


## Diesen Auftrag gibt es als Nächstes. Geht nur dreimal, sonst verliert man den Überblick.
func remember(a: Actor) -> bool:
	if a in waiting:
		return true
	if waiting.size() >= 3:
		return false
	waiting.push_back(a)
	_mark(a, true)
	(a.get_node("Mark") as Label3D).modulate = Color(0.25, 0.72, 0.36)
	return true


func give_up() -> void:
	if quest == null and not waiting.is_empty():      # den nächsten gemerkten doch nicht
		var w: Actor = waiting.pop_front()
		(w.get_node("Mark") as Label3D).modulate = GOLD
		return
	if quest == null:
		return
	quest.end()
	quest = null
	_giver_t = 2.0
	ui.pop("Kein Problem. Vielleicht später!", "ok")


## Geschafft. stars 1 bis 3
func finish(stars: int, text := "") -> void:
	var q := quest
	if q == null:
		return
	var d := Hero.data()
	var first: bool = not d.done.has(q.id)
	d.done[q.id] = int(d.done.get(q.id, 0)) + 1
	d.best[q.id] = maxi(int(d.best.get(q.id, 0)), stars)
	var pay := 6 + stars * 4
	p.money += pay
	Game.count_stat("quests")
	q.end()
	quest = null
	_giver_t = 3.0
	_party()
	Sfx.ui("fanfare")
	p.do_emote(4, 1.6)
	p.happy = minf(100.0, p.happy + 15.0)
	ui.card(text if text != "" else "Geschafft!", ("Neu im Heldenpass: %s\n" % Quest.LIST[q.id].title if first else "") + "+%d Taschengeld" % pay, Quest.LIST[q.id].icon, stars)
	gain(18 + stars * 9 + (12 if first else 0), true)


## Konfetti hinter der Figur, damit es einem nicht ins Gesicht fliegt
func _party() -> void:
	var cam := get_viewport().get_camera_3d()
	var away := (p.pos - cam.global_position) * Vector3(1, 0, 1) if cam else Vector3.ZERO
	Fx.burst(park, p.pos + away.normalized() * 1.8 + Vector3.UP * 1.9, "confetti")


# --- Wegweiser -------------------------------------------------------------------------------------------

func _guide(dt: float) -> void:
	var to := quest.aim() if quest else Vector3.INF
	if quest == null:
		if not waiting.is_empty():
			to = waiting[0].position
		elif p.sick and p.doctor():        # wem flau ist, der findet so zum Pflasterhaus
			to = Park.pos_of(p.doctor().gate())
	var show_ := to != Vector3.INF and p.state in [Guest.FREE, Guest.EMOTE, Guest.SIT]
	var flat := Vector2(to.x - p.pos.x, to.z - p.pos.z).length() if show_ else 0.0
	_beam.visible = show_ and flat > 1.5
	_arrow.visible = show_ and flat > 3.0
	if _beam.visible:
		_beam.position = Vector3(to.x, 3.5, to.z)
	if _arrow.visible:
		var a := atan2(to.x - p.pos.x, to.z - p.pos.z)
		_arrow.position = p.pos + Vector3.UP * (1.75 + sin(Game.gtime * 3.0) * 0.05) + Vector3(sin(a), 0, cos(a)) * 0.35
		_arrow.rotation.y = lerp_angle(_arrow.rotation.y, a, minf(1.0, dt * 9.0))
		_arrow.scale = Vector3.ONE * 0.9


# --- Leute grüßen zurück ---------------------------------------------------------------------------------

func _greet(dt: float) -> void:
	_hello -= dt
	if _hello > 0.0 or p.state != Guest.FREE:
		return
	_hello = randf_range(4.0, 9.0)
	for g in park.crowd.list:
		if g != p and g.state == Guest.WALK and g.fam == null and g.pos.distance_to(p.pos) < 3.4:
			g.state = Guest.CHEER
			g.dance = 9
			g.t = 1.3
			g.yaw = atan2(p.pos.x - g.pos.x, p.pos.z - g.pos.z)
			g.show("heart" if Hero.level() > 4 else "smile", 1.4)
			Sfx.at("hello" if randf() < 0.3 else "giggle", g.pos, 0.5)
			return


# --- Spielgeräte ------------------------------------------------------------------------------------------

func boing(v: float) -> void:
	_bounce += 1
	Sfx.tone(clampi(int(v * 1.6) - 4, 0, 14), 0.35)
	if _bounce <= 12:
		gain(1)


func _grounds(dt: float) -> void:
	var b := park.building_at(p.cell)
	if b == null or b.id != "trampoline":
		_bounce = maxi(0, _bounce - int(p.vy == 0.0))
	# Hüpfklavier: Jeder, der darüberläuft, spielt mit
	var now := {}
	for pi in park.buildings:
		if pi.id == "piano" and pi.position.distance_to(p.pos) < 16.0:
			for g: Guest in [p] + park.crowd.list.filter(func(x: Guest) -> bool: return x != p and x.pos.distance_squared_to(pi.position) < 9.0):
				var l := pi.global_transform.affine_inverse() * g.pos
				if absf(l.x) < 1.92 and absf(l.z) < 0.95 and l.y < 0.25:
					var i := clampi(int((l.x + 1.92) / 0.48), 0, 7)
					var k := "%d_%d" % [pi.get_instance_id(), i]
					now[k] = true
					if not _keys.has(k):
						Sfx.tone(i + (7 if g == p and p.scoot else 0), 0.75 if g == p else 0.4)
						Fx.puff(park, pi.global_transform * Vector3(-1.68 + i * 0.48, 0.3, 0.05), Fx.PARTY[i % Fx.PARTY.size()])
						if quest and g == p:
							quest.did("key", i)
		elif pi.id == "spray" and pi.position.distance_to(p.pos) < 26.0:
			_splash(pi, dt)
	_keys = now


func _splash(b: Building, dt: float) -> void:
	_jet -= dt
	if _jet > 0.0:
		return
	_jet = 0.34
	var i := int(Game.gtime * 2.9) % 6
	var a := TAU * i / 6.0
	var q := b.global_transform * Vector3(cos(a) * 1.15, 0.1, sin(a) * 1.15)
	Fx.spout(park, q)
	if randf() < 0.3:
		Sfx.at("splash", q, 0.3)
	if q.distance_to(p.pos) < 0.95:
		p.thirst = maxf(0.0, p.thirst - 1.0)
		p.happy = minf(100.0, p.happy + 2.0)
		p.show("droplet", 0.8)
		Sfx.own("giggle", p.pos, 0.6)
		gain(1)


# --- Spielzeug --------------------------------------------------------------------------------------------

func use_toy(id := "") -> void:
	if id != "":
		Hero.data().toy = id
		if ui:
			ui._show_toy()
	id = str(Hero.data().toy)
	if p == null or not Hero.has(id) or not p.state in [Guest.FREE, Guest.EMOTE, Guest.SIT]:
		return
	if p.state != Guest.FREE:
		p.pos.y = 0.0
		p.state = Guest.FREE
	var f := Vector3(sin(p.yaw), 0, cos(p.yaw))
	match id:
		"scooter":
			if p.float_t > 0.0:
				return
			p.scoot = not p.scoot
			Sfx.own("zip" if p.scoot else "place", p.pos, 0.6)
		"bubbles":
			if _toy_t > 0.0:
				return
			_toy_t = 0.8
			_face_cam()
			p.do_emote(10, 0.7)
			Fx.bubbles(park, p.pos + Vector3.UP * 0.85 + f * 0.35, f)
			Sfx.own("pop", p.pos, 0.35)
			_cheer(5.0, 4, "bubbles")
		"water":
			if _toy_t > 0.0:
				return
			_toy_t = 0.28
			shoot()
		"confetti":
			if _toy_t > 0.0:
				return
			_toy_t = 2.2
			p.do_emote(4, 0.9)
			for i in 3:
				_party()
			Sfx.own("boom", p.pos, 0.35)
			_cheer(7.0, 8, "party")
		"balloons":
			if p.float_t > 0.0:
				p.float_t = 0.05
				return
			if _toy_t > 0.0:
				ui.pop("Die Ballons müssen sich kurz ausruhen.", "balloon")
				return
			_toy_t = 18.0
			p.scoot = false
			p.float_t = 12.0
			Sfx.own("whoosh", p.pos, 0.5)


func _face_cam() -> void:
	if p.move.length() < 0.1:
		p.yaw = p.cam_yaw + PI


## Wasserspritze: trifft Gäste, Pfützen, Frechdachse und Ziele eines Auftrags.
func shoot() -> void:
	if p.move.length() < 0.1:
		p.yaw = p.cam_yaw + PI
	var f := Vector3(sin(p.yaw), 0, cos(p.yaw))
	p.pose = 10
	var from := p.pos + Vector3.UP * 0.7 + f * 0.4
	Fx.squirt(park, from, f)
	Sfx.own("pour", p.pos, 0.35)
	var hit := func(q: Vector3, wide := 0.9) -> bool:
		var d := q - p.pos
		d.y = 0.0
		var ahead := d.dot(f)
		return ahead > 0.2 and ahead < 6.5 and (d - f * ahead).length() < wide
	for g in park.crowd.list:
		if g != p and not g.hidden and g.state in [Guest.WALK, Guest.CHEER, Guest.QUEUE, Guest.SPOT] and hit.call(g.pos) and Game.gtime - float(_wet.get(g, -99.0)) > 6.0:
			_wet[g] = Game.gtime
			g.show("droplet", 1.4)
			g.feel(2.0)
			Fx.burst(park, g.pos + Vector3.UP * 0.6, "splash", 0.5)
			Sfx.at("giggle", g.pos, 0.7)
			if g.state == Guest.WALK:
				g.state = Guest.CHEER
				g.dance = 4
				g.t = 1.2
			if quest:
				quest.did("wet", 1)
			break
	for r in park.rascals.list:
		if r.loose() and hit.call(r.pos):
			Fx.burst(park, r.pos + Vector3.UP * 0.6, "splash", 0.6)
			park.rascals.caught(r, null)
			break
	for k in range(1, 7):
		var c := Park.cell_of(p.pos + f * k)
		if park.litter.has(c) and park.litter[c].any(func(l: Dictionary) -> bool: return l.kind in ["sick", "pee"]):
			park.litter[c] = park.litter[c].filter(func(l: Dictionary) -> bool: return not l.kind in ["sick", "pee"])
			if park.litter[c].is_empty():
				park.litter.erase(c)
			park._litter_dirty = true
			Fx.burst(park, Park.pos_of(c) + Vector3.UP * 0.2, "foam")
			gain(3)
			ui.pop("Pfütze weggespritzt!", "bubbles")
			break
	if quest:
		quest.shot(f)


func _cheer(r: float, d: int, icon: String) -> void:
	var n := 0
	for g in park.crowd.list:
		if g != p and g.state == Guest.WALK and g.pos.distance_to(p.pos) < r and n < 9:
			g.state = Guest.CHEER
			g.dance = d
			g.t = randf_range(1.4, 2.8)
			g.yaw = atan2(p.pos.x - g.pos.x, p.pos.z - g.pos.z)
			g.feel(3.0)
			if n < 3:
				g.show(icon, 1.3)
			n += 1
	if n > 0:
		Sfx.at("yay" if n > 3 else "giggle", p.pos, 0.6)
	if quest:
		quest.did("cheer", n)


# --- Mitfahren: Sterne fangen und Fahrtfoto -----------------------------------------------------------------

func _ride_fun(dt: float) -> void:
	var r := p.ride if p.state == Guest.RIDE else null
	if r != _ride:
		if _ride and _seen > 0 and (r == null):
			_ride_over(_ride)
		_drop_stars()
		_ride = r
		_star_t = 1.6
		_caught = 0
		_seen = 0
		_snap = null
		_snapped = false
	if r == null or r is StageRide or r.state != Ride.RUN:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	_follow(r, dt)
	if not _snapped and r.run_t > minf(r.duration * 0.42, 7.5):
		_snapped = true
		_take_snap(r)
	if r is HouseRide:
		_peekers(r as HouseRide)
		return
	_star_t -= dt
	if _star_t <= 0.0 and r.duration - r.run_t > 3.0:
		_star_t = randf_range(1.5, 2.2)
		var gold := randf() < 0.2
		var n := MeshInstance3D.new()
		n.mesh = Catalog.mesh("play_star%d" % int(gold))
		n.material_override = _star_mat()
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
		_stars.push_back({"n": n, "t": 0.0, "at": _star_spot(gold), "gold": gold})
		_seen += 3 if gold else 1
		if _seen <= 3 and int(Game.stats.get("rides", 0)) < 3 and ui and _stars.size() == 1:
			ui.pop("Schau dich um und tipp die Sterne an!", "star")
	for s in _stars.duplicate():
		s.t += dt
		var n: Node3D = s.n
		n.global_position = (s.at as Vector3) + Vector3.UP * sin(s.t * 1.9) * 0.18
		n.look_at(n.global_position * 2.0 - cam.global_position, Vector3.UP)
		n.rotate_object_local(Vector3.BACK, sin(s.t * 2.0) * 0.22)
		var far := n.global_position.distance_to(cam.global_position)
		n.scale = Vector3.ONE * (1.9 if s.gold else 2.1) * minf(1.0, s.t * 3.0) * clampf((STAR_LIFE - s.t) * 2.0, 0.05, 1.0) * clampf(far / 3.5, 0.3, 1.0)
		if s.t > STAR_LIFE:
			n.queue_free()
			_stars.erase(s)
	if ui:
		ui.edge(_stars, cam)


## In Spukvilla und Lachhaus fängt man keine Sterne, sondern die Kleinen, die sich in den Zimmern verstecken.
func _peekers(r: HouseRide) -> void:
	if r.tour:
		for e: Dictionary in r.tour.fresh:
			_seen += 3 if e.gold else 1
			_stars.push_back(e)
			if _stars.size() == 1 and _seen <= 3 and int(Game.stats.get("house", 0)) < 3 and ui:
				ui.pop("Tipp die kleinen Geister an!" if r.kind() == "ghost" else "Tipp die kleinen Füchse an!" if r.kind() == "fennek" else "Tipp die kleinen Pinguine an!" if r.kind() == "iglu" else "Tipp die kleinen Frösche an!" if r.kind() == "temple" else "Tipp die kleinen Schäfchen an!" if r.kind() == "dreamland" else "Tipp die kleinen Krebse an!" if r.kind() == "wreck" else "Tipp die frechen Nasen an!", "star")
				Game.count_stat("house")
		r.tour.fresh.clear()
	for s in _stars.duplicate():
		if s.get("gone", false) or not is_instance_valid(s.n):
			_stars.erase(s)
	if ui:
		ui.edge([], null)


const STAR_LIFE := 6.5
var _seat_was := Vector3.INF
var _way := Vector3.ZERO           ## Fahrtrichtung
var _bend := 0.0                   ## Kurve in Bogenmaß je Sekunde


## Merkt sich, wohin die Fahrt geht, damit die Sterne an der Strecke hängen und nicht irgendwo.
func _follow(r: Ride, dt: float) -> void:
	var x := r.seat_transform(p.seat)
	if _seat_was != Vector3.INF and dt > 0.0:
		var v := (x.origin - _seat_was) / dt
		if v.length() < 20.0:
			var a := Vector2(_way.x, _way.z)
			_way = _way.lerp(v, minf(1.0, dt * 4.0))
			var b := Vector2(_way.x, _way.z)
			if a.length() > 0.4 and b.length() > 0.4:
				_bend = lerpf(_bend, clampf(a.angle_to(b) / dt, -1.5, 1.5), minf(1.0, dt * 2.0))
	_seat_was = x.origin


## Ein fester Platz in der Welt: vor einem, aber mal links, mal rechts, mal hoch. Goldene hängen weiter abseits.
func _star_spot(gold: bool) -> Vector3:
	var x := _ride.seat_transform(p.seat)
	var f := Vector2(_way.x, _way.z)
	if f.length() < 0.5:
		f = Vector2(x.basis.z.x, x.basis.z.z)
	f = f.normalized().rotated(_bend * 1.4)
	var best := x.origin + Vector3.UP * 2.0
	for i in 14:
		var side := randf_range(0.75, 1.7) if gold else randf_range(0.12, 0.8)
		var d := f.rotated(side * (1.0 if randf() < 0.5 else -1.0)) * randf_range(6.5, 11.0)
		var q := x.origin + Vector3(d.x, randf_range(-1.0, 3.2) + _way.y * 0.6, d.y)
		q.y = maxf(q.y, 1.3)
		best = q
		var b := park.building_at(Park.cell_of(q))
		if b == null or b == _ride or q.y > float(b.def.h) + 0.6:
			# nicht dort, wo schon einer hängt
			if not _stars.any(func(s: Dictionary) -> bool: return (s.at as Vector3).distance_to(q) < 2.5):
				break
	return best


var _sm: StandardMaterial3D

func _star_mat() -> StandardMaterial3D:
	if _sm == null:
		_sm = StandardMaterial3D.new()
		_sm.vertex_color_use_as_albedo = true
		_sm.vertex_color_is_srgb = true
		_sm.no_depth_test = true
		_sm.render_priority = 5
		_sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return _sm


func _catch(s: Dictionary) -> void:
	_stars.erase(s)
	if s.has("tour") and _ride is HouseRide and (_ride as HouseRide).tour:
		(_ride as HouseRide).tour.caught(s)
		Fx.burst(park, (s.n as Node3D).global_position, "stars")
		Sfx.at("giggle", (s.n as Node3D).global_position, 0.7)
	(s.n as Node3D).queue_free()
	_caught += 3 if s.gold else 1
	Sfx.tone(mini(_caught, 15), 0.6)
	gain(3 if s.gold else 1)
	if ui:
		ui.stars(_caught, _seen)


func _unhandled_input(e: InputEvent) -> void:
	if not on or _stars.is_empty():
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT or e is InputEventScreenTouch and e.pressed:
		_tap(e.position)


func _tap(at: Vector2) -> void:
	var cam := get_viewport().get_camera_3d()
	var best := {}
	var h := get_viewport().get_visible_rect().size.y
	var bd := INF
	for s in _stars:
		if not is_instance_valid(s.n) or float(s.t) < 0.25 and s.has("tour"):
			continue
		var q := (s.n as Node3D).global_position
		if cam.is_position_behind(q):
			continue
		var d := cam.unproject_position(q).distance_to(at)
		# man muss den Stern treffen, auf dem Tablet zählt auch knapp daneben
		var big := 0.42 * (s.n as Node3D).scale.x / maxf(0.5, q.distance_to(cam.global_position)) * h / (2.0 * tan(deg_to_rad(cam.fov * 0.5)))
		if d < maxf(big * 1.15, h * (0.07 if Game.touch else 0.042)) and d < bd:
			bd = d
			best = s
	if not best.is_empty():
		_catch(best)


func _drop_stars() -> void:
	for s in _stars:
		if is_instance_valid(s.n):
			(s.n as Node3D).queue_free()
	_stars.clear()
	_seat_was = Vector3.INF
	_way = Vector3.ZERO
	_bend = 0.0
	if ui:
		ui.edge(_stars, null)


func _ride_over(r: Ride) -> void:
	var part := float(_caught) / maxf(1.0, _seen)
	var st := 3 if part > 0.6 else 2 if part > 0.3 else 1 if _caught > 0 else 0
	if quest:
		quest.rode(r, _caught, st)
	gain(st * 3)
	if ui:
		ui.ride_card(r, _caught, _seen, st, _snap)
	_snap = null


## Wie im echten Park: Mitten in der Fahrt blitzt es, und das Foto gibt es am Ausgang.
func _take_snap(r: Ride) -> void:
	if p == null or r.snap == Vector3.ZERO or DisplayServer.get_name() == "headless":
		return
	var i := p.seat
	var x := r.seat_transform(i).orthonormalized()
	var a := Actor.new("du")
	a.only = 2
	a.pose = 3
	a.mood = 2
	var vp := SubViewport.new()
	vp.size = Vector2i(560, 420)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.msaa_3d = Viewport.MSAA_2X
	add_child(vp)
	var cam := Camera3D.new()
	cam.cull_mask = 3
	cam.fov = 46
	cam.near = (r.snap - Vector3(0, 0.62, 0)).length() * 0.6     # was davor im Weg ist, bleibt unsichtbar
	vp.add_child(cam)
	add_child(a)
	var place := func() -> void:
		x = r.seat_transform(i).orthonormalized()
		a.global_transform = Transform3D(x.basis.scaled(Vector3.ONE * 0.92), x.origin)
		a.face = 0.0
		cam.global_transform = Transform3D(Basis.IDENTITY, x * r.snap).looking_at(x * Vector3(0, 0.62, 0), x.basis.y)
	a.set_process(false)
	for mm in a._mm:
		mm.set_instance_custom_data(0, Color(a._phase + 2.0, 3 if r.pose_of(i) in [2, 3] else 4, float(a.get_meta("skin")), float(a.get_meta("pants"))))
	p.crowd.spot = x.origin
	p.crowd.lens = cam
	for k in 3:
		place.call()
		p.crowd.draw()
		await RenderingServer.frame_post_draw
		if not is_instance_valid(r):
			break
	_snap = vp.get_texture().get_image()
	if is_instance_valid(p.crowd):
		p.crowd.spot = Vector3.ZERO
		p.crowd.lens = null
	vp.queue_free()
	a.queue_free()
	Sfx.ui("camera", 0.7)
	if ui:
		ui.flash()


## Foto gemacht: zählt für Fotoaufträge
func photo_taken() -> void:
	if quest:
		quest.photo(get_viewport().get_camera_3d())
