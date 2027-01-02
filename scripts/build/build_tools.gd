class_name BuildTools
extends Node3D
## Alles, was Maus und Finger in der Welt tun: bauen, Wege ziehen, auswählen, Achterbahn formen.

signal unpacked
signal tool_changed
signal selected(b: Building)
signal guest_selected(g: Guest)
var hud_tap: Callable                 ## fragt die Oberfläche, ob hier das Haustier sitzt
signal desk_selected
signal staff_selected(h: Staff.Helper)
signal site_selected(plot: String)  ## Bauplatz vor dem Tor, oder "road"
signal broke(cost: int)
signal cam_selected(i: int)
signal area_changed
signal coaster_changed

enum { NONE, PLACE, PATH, TRASH, TRACK, SITE, AREA, LANE, MOVE }

const DRAG := 9.0

var park: Park
var rig: CamRig
var world: World
var tool := NONE
var item := ""
var rot := 0
var cell := Vector2i(20, 24)
var _more := false
var ghost: Building
var ghost_ok := false
var magnet := true               ## aus, sobald von Hand gedreht wird
var erase := false
var enabled := false

var coaster: Coaster
var cur_h := 4.0
var sel := -1
var _hist: Array = []             ## frühere Fassungen der Strecke zum Zurücknehmen
var _orig: Array = []
var gift := {}                     ## wird gerade aufgestellt, siehe Gifts
var stuck := false                ## auch die Zauber-Hilfe wusste nicht weiter
var homed := false                ## „Heim“ wurde schon benutzt
var _orig_ok := false
var _lever := false               ## der Höhenpfeil wird gezogen
var _lever_h := 0.0
var _pole: MeshInstance3D         ## Höhenpfeil über dem gewählten Punkt
var _seek: Tween

var who: Staff.Helper              ## für ihn wird gerade der Arbeitsbereich festgelegt
var posts := false                 ## Route antippen statt Feld aufziehen
var turf: TurfView
var pen: TrackPen                  ## Schienen mit dem Finger ziehen
var fore: ForeTool                  ## alles vor dem Tor
var _press := Vector2.ZERO
var _down := false
var _moved := false
var _right := false
var _right_moved := false
var _middle := false
var _touches := {}
var _pinch := 0.0
var _pinch_ang := 0.0
var _multi_touch := false
var _drag_ghost := false
var _grab := -1
var _path_from := Vector2i.ZERO
var _path_cells: Array[Vector2i] = []
var _tiles: MultiMesh
var _arrow: MeshInstance3D
var _handles: Array[MeshInstance3D] = []
var _stems: Array[MeshInstance3D] = []
var _hmat: StandardMaterial3D
var _hsel: StandardMaterial3D
var _hloop: StandardMaterial3D
var _smat: StandardMaterial3D
var _grid := 0.0
var _dirty := false


func _ready() -> void:
	turf = TurfView.new(park)
	add_child(turf)
	var bm := BoxMesh.new()
	bm.size = Vector3(1.86, 0.08, 1.86)
	_tiles = MultiMesh.new()
	_tiles.transform_format = MultiMesh.TRANSFORM_3D
	_tiles.use_colors = true
	_tiles.mesh = bm
	_tiles.instance_count = 128
	_tiles.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _tiles
	mi.material_override = _flat(Color(1, 1, 1, 0.7))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-60, -5, -60), Vector3(120, 20, 120))
	add_child(mi)
	_arrow = MeshInstance3D.new()
	var k := MeshKit.new()
	k.paint(Color("ff5c86"), 0.4, 0.45).push(Vector3(0, 0.25, 0), Vector3(-90, 0, 0)).prism(PackedVector2Array([Vector2(0, 0.8), Vector2(0.7, 0.05), Vector2(0.27, 0.05), Vector2(0.27, -0.7), Vector2(-0.27, -0.7), Vector2(-0.27, 0.05), Vector2(-0.7, 0.05)]), 0.14).pop()
	_arrow.mesh = k.commit()
	_arrow.material_override = world.toy
	_arrow.visible = false
	add_child(_arrow)
	pen = TrackPen.new(self)
	fore = ForeTool.new(park, rig)
	add_child(fore)
	fore.setup(_flat(Color(1, 1, 1, 0.7)), _arrow.mesh, world.toy)
	_hmat = _flat(Color("ffc832"))
	_hsel = _flat(Color("ff4f7b"))
	_hloop = _flat(Color("4fc3f7"))
	_smat = _flat(Color(1, 1, 1, 0.55))


func _flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.vertex_color_use_as_albedo = true
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


# --- Werkzeuge -----------------------------------------------------------------

func set_tool(t: int, id := "") -> void:
	if tool == TRACK and t != TRACK:
		_end_track()
	_clear_ghost()
	gift = {}
	if park.lifted:
		if is_instance_valid(park.lifted):
			park.lifted.visible = true
		park.lifted = null
	if t == SITE or t == LANE:
		fore.start(id)
	else:
		fore.stop()
		fore.moving = null
	if tool == AREA and t != AREA:
		turf.show_for(null)
	tool = t
	item = id
	magnet = true
	if t == SITE and fore.moving == null:
		_again = true
	_tiles.visible_instance_count = 0
	_path_cells.clear()
	if t == PLACE:
		if Game.touch:
			cell = Park.cell_of(rig.focus).clamp(Park.area.position + Vector2i(4, 4), Park.area.end - Vector2i(5, 5))
		_make_ghost()
	tool_changed.emit()


## Versetzen, egal ob Deko, Bude oder Achterbahn: Am alten Platz ändert sich nichts, bis der neue bestätigt ist.
## more: danach gleich das Nächste antippen
func lift(b: Building, more := false) -> void:
	set_tool(NONE)
	var why := park.why_stuck(b)
	if why != "":
		Game.toast.emit(why, "info")
		Sfx.ui("error")
		if more:
			set_tool(MOVE)
		return
	_more = more
	b.clear_out()
	rot = b.rot
	park.lifted = b
	b.visible = false
	tool = PLACE
	item = b.id
	magnet = b.on_way
	cell = b.origin + b.size / 2
	_make_ghost()
	ghost.set_hue(b.hue)
	if b is Ride and (b as Ride).tall > 1:
		(ghost as Ride).set_tall((b as Ride).tall)
	if b.level > 1:
		ghost.set_level(b.level)
	_move_ghost()
	tool_changed.emit()


## Arbeitsbereich für einen Helfer festlegen: Feld aufziehen oder Stationen antippen.
func start_area(h: Staff.Helper) -> void:
	who = h
	posts = not h.route.is_empty()
	set_tool(AREA)
	turf.show_for(h, true)


func area_mode(p: bool) -> void:
	posts = p
	area_changed.emit()


func _area_box(c: Vector2i) -> Rect2i:
	var a := _path_from.min(c)
	return Rect2i(a, _path_from.max(c) - a + Vector2i.ONE).intersection(Park.area)


## Finger losgelassen: Feld übernehmen oder Station setzen.
func _area_done(c: Vector2i) -> void:
	if posts:
		var best := Vector2i(-1000, -1)
		var bd := 3.6
		for y in range(-3, 4):
			for x in range(-3, 4):
				var q := c + Vector2i(x, y)
				if park.is_path(q) and Vector2(x, y).length() < bd and park.dist(Park.GATE_CELLS[0])[Park.ix(q)] >= 0:
					bd = Vector2(x, y).length()
					best = q
		if best.x < -900:
			Game.toast.emit("Tippe auf einen Weg.", "info")
			Sfx.ui("error")
			return
		var r := who.route.duplicate()
		var old := -1
		for i in r.size():
			if (r[i] as Vector2i - best).length() < 1.6:
				old = i
		if old >= 0:
			r.remove_at(old)
		elif r.size() >= Staff.POSTS:
			Game.toast.emit(Loc.f("Mehr als %d Stationen schafft niemand.", Staff.POSTS), "info")
			return
		else:
			r.push_back(best)
		park.staff.set_route(who, r)
		Sfx.ui("place" if old < 0 else "pop")
	else:
		var box := _area_box(c)
		if box.size.x < 3 and box.size.y < 3:       # nur getippt: ein handliches Feld rund um den Finger
			box = Rect2i(c - Vector2i(6, 6), Vector2i(13, 13)).intersection(Park.area)
		park.staff.set_zone(who, box)
		if who.turf.is_empty():
			park.staff.set_zone(who, Rect2i())
			Game.toast.emit("In dem Feld ist gar kein Weg.", "info")
			Sfx.ui("error")
		else:
			Sfx.ui("place")
	turf.draft = Rect2i()
	area_changed.emit()


## Geschenk aufstellen: kostet nichts und kommt danach aus der Kiste.
func unpack(g: Dictionary) -> void:
	set_tool(PLACE, g.id)
	gift = g
	if ghost is Coaster:
		(ghost as Coaster).points = _gift_track()
		_move_ghost()


func _gift_track() -> Array:
	return gift.pts.map(func(q: Array) -> Dictionary: return {"p": Vector3(q[0], q[1], q[2]), "loop": q[3] == 1})


func _clear_ghost() -> void:
	if ghost:
		ghost.queue_free()
		ghost = null
	_arrow.visible = false
	_arrow.scale = Vector3.ONE


func _make_ghost() -> void:
	ghost = Park.make(item)
	ghost.setup(park, item, Vector2i.ZERO, rot)
	if ghost is Landmark:
		(ghost as Landmark).ring(true)
	elif ghost.def.cat == "deco":
		ghost.part("deco_" + item)
	ghost.mat.set_shader_parameter("ghost", 1.0)
	add_child(ghost)
	_move_ghost()


func _move_ghost() -> void:
	if ghost == null:
		return
	var s := Building.rotated_size(ghost.def, rot)
	var o := (cell - s / 2).clamp(Park.area.position, Park.area.end - s)
	if magnet and ghost.def.cat != "deco":
		var snap := _snap()
		if not snap.is_empty():
			rot = snap[1]
			s = Building.rotated_size(ghost.def, rot)
			o = snap[0]
	ghost.origin = o
	ghost.rot = rot
	ghost.size = s
	var way := item in Catalog.STREET and park.is_path(o)
	if way:
		if magnet:
			rot = _edge_rot(o)
			ghost.rot = rot
		ghost.transform = Building.way_spot(o, rot).translated(Vector3.UP * 0.03)
	else:
		ghost.scale = Vector3.ONE
		ghost.position = Building.center_of(o, s) + Vector3.UP * 0.03
		ghost.rotation = Vector3(0, rot * PI * 0.5, 0)
	var tight := false
	if ghost is Coaster:
		if park.lifted is Coaster:         # die ganze Strecke kommt mit
			var l := park.lifted as Coaster
			var go := Transform3D(Basis(Vector3.UP, rot * PI * 0.5), Building.center_of(o, s)) * l.global_transform.affine_inverse()
			(ghost as Coaster).points = l.points.map(func(q: Dictionary) -> Dictionary: return {"p": go * (q.p as Vector3), "loop": q.loop})
		(ghost as Coaster).rebuild()
		tight = (ghost as Coaster).points.size() > 2 and (ghost as Coaster).track.bad_count > 0
	var err := park.can_place(item, o, rot)
	ghost_ok = err == ""
	# gelb: Der Bahnhof passt, die Strecke muss sich aber noch zurechtrücken
	ghost.mat.set_shader_parameter("ghost_col", Color("ff5a5a") if not ghost_ok else Color("ffd84a") if tight else Color("7dff8a"))
	_arrow.visible = ghost.def.cat != "deco"
	if _arrow.visible:
		_arrow.position = Park.pos_of(ghost.gate())
		_arrow.rotation.y = rot * PI * 0.5


## Wegmöbel stellen sich mit dem Rücken an den Wegrand.
func _edge_rot(c: Vector2i) -> int:
	for k in 4:
		var r := (rot + k) % 4
		var back := -Basis(Vector3.UP, r * PI * 0.5).z
		if not park.is_path(c + Vector2i(roundi(back.x), roundi(back.z))):
			return r
	return rot


## Magnet: dreht und schiebt das Gebäude so, dass der Eingang an einem Weg liegt.
func _snap() -> Array:
	var raw_s := Building.rotated_size(ghost.def, rot)
	var raw := (cell - raw_s / 2).clamp(Park.area.position, Park.area.end - raw_s)
	var reach := 2 if park.can_place(item, raw, rot) == "" else 5
	var best := []
	var bd := 99
	for k in 4:
		var r := (rot + k) % 4
		var s := Building.rotated_size(ghost.def, r)
		for y in range(-reach, reach + 1):
			for x in range(-reach, reach + 1):
				var d := (absi(x) + absi(y)) * 2 + (1 if k > 0 else 0)
				if d >= bd:
					continue
				var o := cell - s / 2 + Vector2i(x, y)
				if not Park.area.encloses(Rect2i(o, s)):
					continue
				if park.is_path(Building.gate_of(ghost.def, o, r)) and park.can_place(item, o, r) == "":
					bd = d
					best = [o, r]
	return best


func rotate_item() -> void:
	if tool == SITE:
		fore.turn()
		return
	magnet = false
	rot = (rot + 1) % 4
	Sfx.ui("click")
	_move_ghost()


func confirm() -> void:
	if tool == SITE:
		_site_done()
		return
	if tool != PLACE or ghost == null:
		return
	var err := park.can_place(item, ghost.origin, rot)
	if err == "" and co().on and co().taken(item, ghost.origin, rot):
		err = "Hier steht schon etwas!"
	if err != "":
		Game.toast.emit(err, "warn")
		Sfx.ui("error")
		return
	if park.lifted:
		var old := park.lifted
		var o := ghost.origin
		var more := _more
		var n := park.move(old, o, rot)
		if n == null:
			Game.toast.emit("Hier passt die Strecke nicht hin. Probier einen anderen Platz!", "warn")
			Sfx.ui("error")
			set_tool(MOVE if more else NONE)
			return
		co().moved(old, n)
		Sfx.ui("place")
		Fx.burst(park, n.position, "dust", maxf(1.5, maxf(n.size.x, n.size.y) * 0.9))
		if n.def.cat != "deco" and not park.connected(n):
			Game.toast.emit("Jetzt fehlt noch ein Weg bis zum Eingang.", "path")
		set_tool(MOVE if more else NONE)
		if not more:
			selected.emit(n)
		return
	var free := not gift.is_empty()
	var cost: int = 0 if free else int(ghost.def.cost)
	if not Game.can_pay(cost):
		broke.emit(cost)
		return
	if co().on:
		if ghost is Coaster:
			# Baukasten: erst hier in Ruhe bauen, der Parkchef bekommt die fertige Bahn
			var c := park.place(item, ghost.origin, rot, true) as Coaster
			co().start_track(c)
			edit_track(c)
		else:
			co().place(item, ghost.origin, rot)
			Sfx.ui("pop")
			_move_ghost()
		return
	var b := park.place(item, ghost.origin, rot, free)
	co().built()
	Sfx.ui("place")
	if b is Ride:
		Sfx.ui(Sfx.jingle(b.id), 0.6)
	Fx.burst(park, b.position, "dust", maxf(b.size.x, b.size.y) * 0.9)
	var tw := b.create_tween()
	b.scale = Vector3(0.7, 0.2, 0.7)
	tw.tween_property(b, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if free:
		_given(b, tw)
		return
	if b is Coaster:
		tw.kill()
		b.scale = Vector3.ONE
		edit_track(b as Coaster)
		return
	if TrackExtra.fits(b.id):
		Game.tell("longer", "Diese Bahn kannst du selbst verlängern! Tippe sie an und dann auf die Schienen.", b)
	if b.def.cat != "deco":
		if not park.connected(b):
			Game.say.emit("Super! Jetzt noch einen Weg bis zum Eingang legen.")
			set_tool(PATH)
			return
		if b.def.cat == "ride":
			set_tool(NONE)
			return
	_move_ghost()


## Gebäude vor dem Tor ist hingestellt: Schmuck geht gleich weiter, sonst kommt die Karte.
func _site_done() -> void:
	var c: int = Outside.T[item].cost[0]
	if fore.moving == null and fore.ok and not Game.can_pay(c):
		broke.emit(c)
		return
	var s := fore.confirm()
	if s == null or s.deco() and Game.can_pay(c) and _again:
		return
	set_tool(NONE)
	if not s.deco():
		site_selected.emit(s.plot)


var _again := true


## Einen Bau vor dem Tor an eine andere Stelle setzen.
func move_site(s: Outside.Site) -> void:
	set_tool(NONE)
	fore.moving = s
	_again = false
	set_tool(SITE, s.kind)


func _given(b: Building, tw: Tween) -> void:
	var g := gift
	Gifts.drop(g)
	if b is Coaster:
		tw.kill()
		b.scale = Vector3.ONE
		Game.stats["gift_day"] = park.director.day_no
		var c := b as Coaster
		c.points = _gift_track()
		c.set_hue(int(g.h) / 100.0)
		c.rebuild()
		if not c.valid():
			CoasterTrack.heal(c)
			c.rebuild()
		c.paid += c.rest_price()
		if c.valid():
			c.finished_track = true
			c.price = int(round(Guest.fair_price(c)))
			park.update_low(c)
			Fx.fireworks(park, 3, c.position)
		else:
			edit_track(c)
			Game.toast.emit("Hier passt die Strecke noch nicht ganz. Tippe auf „Zauber-Hilfe“!", "magic")
			return
	set_tool(NONE)
	unpacked.emit()


# --- Bahn-Baukasten: Stück für Stück ansetzen, Punkte ziehen, Zauberstab ------------------------

const MOST := 60

func co() -> Together:
	return park.meet.co


func edit_track(c: Coaster) -> void:
	set_tool(NONE)
	c.evacuate()
	_orig = c.points.duplicate(true)
	_orig_ok = c.finished_track
	_hist.clear()
	homed = _orig_ok and c.points.size() > 2
	c.shut = homed
	c.finished_track = false
	c.editing = true
	park.update_low(c)
	coaster = c
	sel = -1
	cur_h = 4.0
	pen.mode = "draw"
	pen.level = 1
	tool = TRACK
	if c is TrackExtra:
		c.rebuild()
	_refresh_handles()
	rig.follow = null
	rig.focus = c.position - Vector3(0, 0, 8).rotated(Vector3.UP, c.rotation.y)
	rig.dist = maxf(rig.dist, 46.0)
	tool_changed.emit()
	coaster_changed.emit()


func _end_track() -> void:
	if coaster and is_instance_valid(coaster):
		coaster.editing = false
		if not coaster.valid():             # nichts geändert: Eine alte Bahn darf ihre alte Linie behalten
			coaster.rebuild()
		var cost := coaster.rest_price()
		if co().on:
			cost += int(coaster.def.cost) if co().is_new(coaster) else 0
		coaster.finished_track = coaster.valid() and (cost == 0 or Game.can_pay(cost))
		if co().on:
			co().end_track(coaster, _orig)
		elif coaster.finished_track and cost > 0:
			Game.pay(cost)
			coaster.paid += cost
		if coaster.track.loose:             # der Rückweg war im Baukasten noch grau
			coaster.rebuild()
		coaster.evacuate()
		park.update_low(coaster, not co().on)
		coaster.settled()
	coaster = null
	pen.hide()
	_lever = false
	for h in _handles + _stems:
		h.queue_free()
	_handles.clear()
	_stems.clear()
	if _pole:
		_pole.visible = false


## Zurück zu der Strecke, die vorher da war.
func cancel_track() -> void:
	if coaster == null:
		return
	coaster.points = _orig.duplicate(true)
	coaster.rebuild()
	set_tool(NONE)


func finish_track() -> void:
	if coaster == null:
		return
	if coaster is TrackExtra and coaster.points.is_empty():      # die Zusatzstrecke wieder abbauen
		set_tool(NONE)
		return
	if coaster.points.size() < 3:
		Game.toast.emit("Setze mindestens 3 Teile an, oder nimm den Zauberstab!", "magic")
		Sfx.ui("error")
		return
	if not coaster.valid():
		track_heal()                 # was im Weg ist, räumt der Zauber gleich selbst weg
		coaster.rebuild()
	if not coaster.valid():
		Game.toast.emit("Hier ist es sehr eng. Verschiebe die roten Stellen ein bisschen.", "warn")
		Sfx.ui("error")
		return
	var due := coaster.rest_price() + (int(coaster.def.cost) if co().is_new(coaster) else 0)
	if not Game.can_pay(due):
		broke.emit(due)
		return
	var c := coaster
	set_tool(NONE)
	if co().on:
		Sfx.ui("star")
		return
	var shown: Ride = (c as TrackExtra).ride if c is TrackExtra else c
	shown.price = int(round(Guest.fair_price(shown)))
	Sfx.ui("fanfare")
	Fx.burst(park, c.position + Vector3.UP * 5.0, "confetti")
	var tips := TrackJudge.tips(c.track, 1)
	Game.say.emit(Loc.f("Wow, %d Meter %s! Tippe sie an und fahr gleich mal mit!", [int(c.track.length), c.skin().word]) if c.track.fun >= 70.0 else Loc.f("%s: %s %s", [c.skin().word, TrackJudge.grade(c.track.fun) + ("" if TrackJudge.grade(c.track.fun).ends_with("!") else "."), tips[0] if not tips.is_empty() else ""]))
	park.changed.emit()
	selected.emit(shown)


## Fassung merken, bevor sich etwas ändert.
func _keep() -> void:
	_hist.push_back(coaster.points.duplicate(true))
	if _hist.size() > 60:
		_hist.pop_front()


## In welche Richtung geht es am letzten Punkt weiter?
func _heading() -> Vector3:
	var pts := coaster.points
	var out := coaster.dir_out()
	if pts.is_empty():
		return out
	if pts[-1].has("d"):
		return pts[-1].d
	var q: Vector3 = pts[-2].p if pts.size() > 1 else coaster.way_out()
	var d: Vector3 = pts[-1].p - q
	d.y = 0.0
	return d.normalized() if d.length() > 0.5 else out


func _last() -> Vector3:
	return coaster.points[-1].p if not coaster.points.is_empty() else coaster.way_out()


## Ein Teil ansetzen: gerade, left, right, up, down, hump, loop oder home.
func track_piece(kind: String) -> void:
	if coaster == null:
		return
	if coaster.points.size() >= MOST:
		Game.toast.emit("Mehr Teile gehen nicht. Die Bahn ist riesig!", "trophy")
		return
	_keep()
	sel = -1
	homed = false
	var top: float = coaster.top()
	var d := _heading()
	var p := _last()
	match kind:
		"left", "right":
			var a := PI * 0.25 * (1.0 if kind == "left" else -1.0)
			var mid := d.rotated(Vector3.UP, a * 0.5)
			_push(p + mid * 6.0, d.rotated(Vector3.UP, a))
		"up":
			_push(Vector3(p.x, minf(top, p.y + maxf(3.0, p.y * 0.30)), p.z) + d * 6.0, d)
		"down":
			_push(Vector3(p.x, maxf(coaster.floor_y(), p.y - maxf(3.0, p.y * 0.30)), p.z) + d * 6.0, d)
		"hump":
			_push(Vector3(p.x, minf(top, p.y + 2.4), p.z) + d * 5.0, d)
			_push(p + d * 10.0, d)
		"loop":
			_push(Vector3(p.x, clampf(p.y, coaster.floor_y(), 27.0), p.z) + d * 7.0, d, true)
		"home":
			_home()
			homed = true
			CoasterTrack.heal(coaster)
		_:
			_push(p + d * 6.0, d)
	var free := _lift_free()
	Sfx.ui("pop")
	cur_h = _last().y
	_track_dirty()
	_look_at(_last())
	if not free:
		Game.toast.emit("Hier ist etwas im Weg. Nimm eine Kurve oder „Zauber-Hilfe“!", "warn")


func _push(p: Vector3, d: Vector3, loop := false) -> void:
	var q := Park.clamp_pos(Vector3(snappedf(p.x, 0.25), p.y, snappedf(p.z, 0.25)))
	coaster.points.push_back({"p": q, "loop": loop, "d": d})


## Steht etwas im Weg, hebt sich das neue Stück von selbst darüber.
func _lift_free() -> bool:
	var top: float = coaster.top()
	for i in 12:
		var t := CoasterTrack.new(coaster.style()).build(coaster.global_transform, coaster.points)
		if t.check(park, coaster) == 0:
			return true
		var hit := false
		var k := coaster.points.size() - 1
		for j in t.bad.size():
			if t.bad[j] and t.seg[j] == k + 1:
				hit = true
				break
		if not hit:
			# nur der automatische Rückweg ist noch rot, das gibt sich beim Weiterbauen
			return true
		var q: Vector3 = coaster.points[k].p
		if q.y >= top:
			return false
		q.y = minf(top, q.y + 1.0)
		coaster.points[k].p = q
	return false


## Schöner Bogen zurück in den Bahnhof.
func _home() -> void:
	var f := coaster.dir_in()
	var goal := coaster.way_in() - f * 7.0
	goal.y = maxf(maxf(1.6, coaster.floor_y()), coaster.way_in().y + 0.4)
	var p := _last()
	var way := goal - p
	way.y = 0.0
	# kommt man von vorn, erst einmal außen herum
	if way.dot(f) < 4.0 and way.length() > 6.0:
		var back := Vector3.UP.cross(f)
		var side := back if (p - goal).dot(back) > -2.0 else -back
		var off := maxf(8.0, absf((p - goal).dot(back)) * 0.6)
		_push(Vector3(goal.x, lerpf(p.y, 2.4, 0.6), goal.z) + side * off + f * minf(6.0, -way.dot(f) * 0.5), -f)
		_push(goal - f * 5.0 + side * off * 0.5 + Vector3.UP * 0.6, (side * -1.0).normalized())
	elif way.length() > 14.0:
		_push(p + way * 0.5 + Vector3(0, (goal.y - p.y) * 0.5, 0), way.normalized())
	_push(goal, f)
	Sfx.ui("star")


## Fehler wegzaubern.
func track_heal() -> void:
	if coaster == null:
		return
	_keep()
	var ok := CoasterTrack.heal(coaster)
	stuck = not ok
	sel = -1
	Sfx.ui("star" if ok else "error")
	if not ok:
		Game.toast.emit("Hier ist es sehr eng. Verschiebe die roten Stellen ein bisschen.", "warn")
	_track_dirty()


func track_height(d: float) -> void:
	if coaster == null or coaster.points.is_empty():
		return
	_keep()
	var i := sel if sel >= 0 and sel < coaster.points.size() else coaster.points.size() - 1
	_set_height(i, float(coaster.points[i].p.y) + d * (1.0 if coaster.points[i].p.y < 12.0 else 2.0))
	Sfx.ui("click")


func _set_height(i: int, y: float) -> void:
	var p: Vector3 = coaster.points[i].p
	p.y = clampf(y, minf(1.0, coaster.floor_y() - 0.4) if coaster.floor_y() < 2.0 else coaster.floor_y(), coaster.top())
	coaster.points[i].p = p
	cur_h = p.y
	_track_dirty()


## Einen Schritt zurück.
func track_undo() -> void:
	if coaster == null or _hist.is_empty():
		return
	coaster.points = _hist.pop_back()
	homed = false
	sel = -1
	Sfx.ui("pop")
	_track_dirty()


func track_delete() -> void:
	if coaster and sel >= 0 and sel < coaster.points.size():
		_keep()
		coaster.points.remove_at(sel)
		sel = -1
		Sfx.ui("pop")
		_track_dirty()


func track_magic() -> void:
	if coaster:
		_keep()
		coaster.points = CoasterTrack.magic(coaster)
		homed = true
		coaster.shut = true
		coaster.rebuild()
		sel = -1
		Sfx.ui("star")
		_track_dirty()
		if not coaster.valid():
			Game.toast.emit("Hier ist es eng! Verschiebe die roten Stellen ein bisschen.", "warn")


## Aus dem gewählten Punkt einen Looping machen, oder wieder zurück.
func track_loop() -> void:
	if coaster and sel >= 0 and sel < coaster.points.size():
		_keep()
		coaster.points[sel].loop = not coaster.points[sel].loop
		if coaster.points[sel].loop:
			_set_height(sel, minf(float(coaster.points[sel].p.y), 9.0))
		Sfx.ui("click")
		_track_dirty()


func select_point(i: int) -> void:
	sel = i
	_refresh_handles()
	coaster_changed.emit()


## Auf die Wiese getippt: Dort geht die Strecke weiter.
func _add_point(g: Vector3) -> void:
	var last := _last()
	var p := Park.clamp_pos(Vector3(roundf(g.x), clampf(move_toward(last.y, pen.height(), 5.0 if pen.level < 4 else 8.5), coaster.floor_y(), coaster.top()), roundf(g.z)))
	if Vector2(p.x - last.x, p.z - last.z).length() < 3.0:
		Game.toast.emit("Etwas weiter weg vom letzten Ball!", "ruler")
		return
	if coaster.points.size() >= MOST:
		Game.toast.emit("Mehr Teile gehen nicht. Die Bahn ist riesig!", "trophy")
		return
	_keep()
	coaster.points.push_back({"p": p, "loop": false})
	_lift_free()
	sel = -1
	Sfx.ui("pop")
	_track_dirty()


## Auf die Schiene getippt: Dort kommt ein neuer Ball zum Ziehen hin.
func _split(sp: Vector2) -> bool:
	var t := coaster.track
	var best := -1
	var bd := 34.0 if Game.touch else 20.0
	for i in t.pos.size():
		if t.seg[i] < 1 or t.in_loop[i] or rig.cam.is_position_behind(t.pos[i]):
			continue
		var d := rig.cam.unproject_position(t.pos[i]).distance_to(sp)
		if d < bd:
			bd = d
			best = i
	if best < 0 or coaster.points.size() >= MOST:
		return false
	_keep()
	var k := t.seg[best] - 1
	coaster.points.insert(k, {"p": t.pos[best], "loop": false})
	Sfx.ui("pop")
	sel = k
	_track_dirty()
	return true


func _track_dirty() -> void:
	_dirty = true


## Kamera gleitet zum neuen Stück.
func _look_at(p: Vector3) -> void:
	if _seek:
		_seek.kill()
	_seek = create_tween()
	_seek.tween_property(rig, "focus", Vector3(p.x, 0, p.z).lerp(Vector3(coaster.position.x, 0, coaster.position.z), 0.35), 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _refresh_handles() -> void:
	if coaster == null:
		return
	if _pole == null:
		var k := MeshKit.new()
		k.paint(Color("ffffff"), 0.5, 0.6)
		k.push(Vector3(0, 0.35, 0)).cyl(0.11, 1.1, 0.02, 10).pop()
		k.paint(Color("4ecb71"), 0.5, 0.8).push(Vector3(0, 1.45, 0)).cyl(0.5, 0.75, 0.02, 14, 0.02).pop()
		k.paint(Color("4aa8f0"), 0.5, 0.8).push(Vector3(0, 0.35, 0), Vector3(180, 0, 0)).cyl(0.42, 0.55, 0.02, 14, 0.02).pop()
		_pole = MeshInstance3D.new()
		_pole.mesh = k.commit()
		_pole.material_override = world.toy
		_pole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_pole)
	while _handles.size() < coaster.points.size():
		var h := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.62
		sm.height = 1.24
		h.mesh = sm
		h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(h)
		_handles.push_back(h)
		var s := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.07
		cm.bottom_radius = 0.07
		cm.height = 1.0
		s.mesh = cm
		s.material_override = _smat
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(s)
		_stems.push_back(s)
	while _handles.size() > coaster.points.size():
		_handles.pop_back().queue_free()
		_stems.pop_back().queue_free()
	for i in _handles.size():
		var p: Vector3 = coaster.points[i].p
		_handles[i].position = p
		_handles[i].material_override = _hsel if i == sel else (_hloop if coaster.points[i].loop else _hmat)
		_stems[i].position = Vector3(p.x, p.y * 0.5, p.z)
		_stems[i].scale = Vector3(1, p.y, 1)
	_pole.visible = sel >= 0 and sel < coaster.points.size()
	if _pole.visible:
		_pole.position = coaster.points[sel].p + Vector3.UP * 0.7
	# Pfeil am Ende: hier geht es weiter
	_arrow.visible = sel < 0 and not pen.closed()
	var h := _heading()
	_arrow.position = _last() + h * 1.7
	_arrow.rotation = Vector3(0, atan2(-h.x, -h.z), 0)
	_arrow.scale = Vector3.ONE * (2.6 if pen.mode == "draw" else 1.6)


func _pick_handle(sp: Vector2) -> int:
	var best := -1
	var bd := 46.0 if Game.touch else 30.0
	for i in _handles.size():
		if rig.cam.is_position_behind(_handles[i].position):
			continue
		var d := rig.cam.unproject_position(_handles[i].position).distance_to(sp)
		if d < bd:
			bd = d
			best = i
	return best


## Liegt der Finger auf dem Höhenpfeil?
func _on_pole(sp: Vector2) -> bool:
	if _pole == null or not _pole.visible or sel < 0:
		return false
	var a := rig.cam.unproject_position(_pole.position + Vector3.UP * 0.5 * _pole.scale.y)
	var b := rig.cam.unproject_position(_pole.position + Vector3.UP * 2.1 * _pole.scale.y)
	var q := Geometry2D.get_closest_point_to_segment(sp, a, b)
	return q.distance_to(sp) < (34.0 if Game.touch else 20.0)


# --- Eingabe -------------------------------------------------------------------

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventScreenDrag and rig.mode != CamRig.ORBIT:
		if enabled:
			rig.drag_look(e.relative)
		return
	if e is InputEventScreenTouch:
		Game.touch = true
		if e.pressed:
			_touches[e.index] = e.position
		else:
			_touches.erase(e.index)
		if _touches.size() >= 2:
			_multi_touch = true
			_cancel_press()
			_pinch = 0.0
		elif _touches.is_empty():
			_multi_touch = false
		return
	if e is InputEventScreenDrag:
		_touches[e.index] = e.position
		if _touches.size() == 2 and rig.mode == CamRig.ORBIT and enabled:
			var k := _touches.values()
			var v: Vector2 = k[1] - k[0]
			if _pinch > 0.0:
				rig.zoom(_pinch / maxf(v.length(), 10.0))
				rig.yaw += angle_difference(_pinch_ang, v.angle())
				rig.pan(e.relative * 0.5)
			_pinch = maxf(v.length(), 10.0)
			_pinch_ang = v.angle()
		return
	if not enabled or _multi_touch:
		return
	if rig.mode != CamRig.ORBIT:
		if e is InputEventMouseMotion and not Game.touch and (e.button_mask & (MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_RIGHT)):
			rig.drag_look(e.relative)
		return
	if e is InputEventMouseButton:
		_button(e)
	elif e is InputEventMouseMotion:
		_motion(e)
	elif e is InputEventMagnifyGesture:
		rig.zoom(1.0 / e.factor)
	elif e is InputEventPanGesture:
		rig.zoom(1.0 + e.delta.y * 0.04)
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_R:
				if tool == PLACE or tool == SITE:
					rotate_item()
			KEY_ESCAPE:
				if tool == TRACK:
					finish_track()
				else:
					set_tool(NONE)
					selected.emit(null)
			KEY_PAGEUP, KEY_PLUS, KEY_KP_ADD:
				track_height(1.0)
			KEY_PAGEDOWN, KEY_MINUS, KEY_KP_SUBTRACT:
				track_height(-1.0)
			KEY_DELETE:
				track_delete()
			KEY_BACKSPACE, KEY_Z:
				track_undo()


func _cancel_press() -> void:
	_down = false
	_drag_ghost = false
	_grab = -1
	_lever = false
	if tool == TRACK and pen.on != "":
		pen.release(true)
	turf.draft = Rect2i()
	if tool == LANE:
		fore.hide_line()
	if tool == PATH or tool == TRASH:
		_path_cells.clear()
		_tiles.visible_instance_count = 0


func _button(e: InputEventMouseButton) -> void:
	match e.button_index:
		MOUSE_BUTTON_WHEEL_UP:
			if e.pressed:
				rig.zoom(0.9)
		MOUSE_BUTTON_WHEEL_DOWN:
			if e.pressed:
				rig.zoom(1.11)
		MOUSE_BUTTON_MIDDLE:
			_middle = e.pressed
		MOUSE_BUTTON_RIGHT:
			_right = e.pressed
			if e.pressed:
				_right_moved = false
				_press = e.position
			elif not _right_moved:
				if tool == PLACE or tool == SITE:
					rotate_item()
				elif tool != TRACK:
					set_tool(NONE)
		MOUSE_BUTTON_LEFT:
			if e.pressed:
				_press_left(e.position)
			elif _down:
				_down = false
				_release_left(e.position)


func _press_left(p: Vector2) -> void:
	_down = true
	_moved = false
	_press = p
	_drag_ghost = false
	_grab = -1
	var c := Park.cell_of(rig.ground(p))
	match tool:
		PATH, TRASH:
			_path_from = c
			_line_to(c)
		AREA:
			_path_from = c
		SITE:
			_drag_ghost = Game.touch and fore.has(rig.ground(p))
		LANE:
			_path_from = Outside.field(rig.ground(p))
			fore.draw(_path_from, _path_from)
		PLACE:
			if Game.touch and ghost and Rect2i(ghost.origin - Vector2i.ONE, ghost.size + Vector2i(2, 2)).has_point(c):
				_drag_ghost = true
		TRACK:
			_lever = _on_pole(p)
			if _lever:
				_keep()
				_lever_h = coaster.points[sel].p.y
				return
			if pen.press(p):
				return
			_grab = _pick_handle(p) if pen.mode != "extra" else -1
			if _grab >= 0:
				_keep()
				cur_h = coaster.points[_grab].p.y
				select_point(_grab)


func _motion(e: InputEventMouseMotion) -> void:
	if _right:
		if e.position.distance_to(_press) > DRAG:
			_right_moved = true
		if _right_moved:
			rig.turn(e.relative)
		return
	if _middle:
		rig.pan(e.relative)
		return
	if not _down:
		if tool == PLACE and not Game.touch:
			var c := Park.cell_of(rig.ground(e.position))
			if c != cell:
				cell = c
				_move_ghost()
		elif tool == SITE and not Game.touch:
			fore.hover(rig.ground(e.position))
		elif tool == LANE and not Game.touch:
			_path_from = Outside.field(rig.ground(e.position))
			fore.draw(_path_from, _path_from)
		elif tool == PATH and not Game.touch:
			_path_from = Park.cell_of(rig.ground(e.position))
			_line_to(_path_from)
		return
	if e.position.distance_to(_press) > DRAG:
		_moved = true
	match tool:
		PATH, TRASH:
			_line_to(Park.cell_of(rig.ground(e.position)))
			return
		LANE:
			fore.draw(_path_from, Outside.field(rig.ground(e.position)))
			return
		SITE:
			if _drag_ghost:
				fore.hover(rig.ground(e.position))
				return
		AREA:
			if not posts:
				if _moved:
					turf.draft = _area_box(Park.cell_of(rig.ground(e.position)))
				return
		TRACK:
			if pen.on != "":
				pen.move(e.position)
				return
			if _lever:
				# wie viele Bildpunkte sind an dieser Stelle ein Meter?
				var at := _pole.position
				var m := rig.cam.unproject_position(at).distance_to(rig.cam.unproject_position(at + Vector3.UP))
				var y := snappedf(_lever_h - (e.position.y - _press.y) / maxf(m, 4.0), 0.25)
				if not is_equal_approx(y, coaster.points[sel].p.y):
					_set_height(sel, y)
				return
			if _grab >= 0:
				if _moved:
					var h: float = coaster.points[_grab].p.y
					var g := rig.ground(e.position, h)
					coaster.points[_grab].p = Park.clamp_pos(Vector3(snappedf(g.x, 0.5), h, snappedf(g.z, 0.5)))
					coaster.points[_grab].erase("d")
					_track_dirty()
				return
		PLACE:
			if _drag_ghost:
				cell = Park.cell_of(rig.ground(e.position))
				_move_ghost()
				return
	if _moved:
		rig.pan(e.relative)


func _release_left(p: Vector2) -> void:
	match tool:
		PATH, TRASH:
			_apply_line()
			return
		AREA:
			if not posts or not _moved:
				_area_done(Park.cell_of(rig.ground(p)))
			return
		TRACK:
			if pen.on != "":
				pen.release(_moved)
				return
			if _lever:
				_lever = false
				return
			if _grab < 0 and not _moved and pen.tap(p):
				return
			if _grab >= 0 and not _moved:
				_hist.pop_back()         # nur angetippt, nichts geändert
			elif _grab < 0 and not _moved and not _split(p):
				if sel >= 0:
					select_point(-1)
				else:
					_add_point(rig.ground(p))
			_grab = -1
			return
		SITE:
			if not _moved:
				fore.hover(rig.ground(p))
				if not Game.touch:
					confirm()
			return
		LANE:
			if not fore.line.is_empty():
				if Game.can_pay(fore.cost):
					fore.apply()
				else:
					broke.emit(fore.cost)
					fore.hide_line()
			return
		PLACE:
			if not _moved:
				cell = Park.cell_of(rig.ground(p))
				_move_ghost()
				if not Game.touch:
					confirm()
			return
	if _moved:
		return
	if tool == MOVE:
		var what := pick(p)
		if what and not what.def.has("fixed"):
			Sfx.ui("pop")
			lift(what, true)
		else:
			Game.toast.emit("Tippe auf das, was umziehen soll.", "hand")
		return
	if park.trouble.tap(rig.cam, p):
		return
	if park.rascals.tap(rig.cam, p):
		return
	if park.desk.hit(rig.cam.project_ray_origin(p), rig.cam.project_ray_normal(p)):
		Sfx.ui("click", 0.6)
		desk_selected.emit()
		return
	var h := park.staff.pick(rig.cam, p) if rig.dist < 60.0 else null
	if h:
		Sfx.ui("pop")
		staff_selected.emit(h)
		return
	var g := park.crowd.pick(rig.cam, p)
	var b := pick(p)
	var ro := rig.cam.project_ray_origin(p)
	var rd := rig.cam.project_ray_normal(p)
	if rd.y < -0.01 and hud_tap.is_valid() and hud_tap.call(ro + rd * ((0.4 - ro.y) / rd.y)):
		Sfx.ui("pop")
		return
	if g and (b == null or rig.dist < 30.0 or not b is Ride):
		guest_selected.emit(g)
		return
	var cam := park.cams.pick(ro, rd) if rig.dist < 70.0 else -1
	if cam >= 0 and (b == null or b.id == "cam" or b.position.distance_to(rig.cam.global_position) > park.cams.list[cam].position.distance_to(rig.cam.global_position)):
		Sfx.ui("camera", 0.7)
		cam_selected.emit(cam)
		return
	if b == null:
		var plot := park.outside.plot_hit(ro, rd)
		if park.outside.sites.has(plot) or park.outside.road_hit(ro, rd):
			Sfx.ui("click", 0.6)
			site_selected.emit(plot if park.outside.sites.has(plot) else "road")
			return
	Sfx.ui("click", 0.6)
	selected.emit(b)


func pick(sp: Vector2) -> Building:
	var o := rig.cam.project_ray_origin(sp)
	var d := rig.cam.project_ray_normal(sp)
	var best: Building = null
	var bt := INF
	for b in park.buildings:
		var small: bool = b.def.cat == "deco"
		var s := Vector3(b.size.x * 2.0 - 0.6, maxf(0.7, float(b.def.h) * 0.9), b.size.y * 2.0 - 0.6)
		var hit: Variant = AABB(b.position - Vector3(s.x * 0.5, 0, s.z * 0.5), s).intersects_ray(o, d)
		if hit != null:
			# Deko verdeckt keine Bahn: Bei fast gleicher Tiefe gewinnt das große Ding
			var t := o.distance_to(hit) + (1.5 if small else 0.0)
			if t < bt:
				bt = t
				best = b
	if best == null:
		for t in park.tracks():
			if t.finished_track:
				for i in range(0, t.track.pos.size(), 2):
					var q := t.track.pos[i]
					if not rig.cam.is_position_behind(q) and rig.cam.unproject_position(q).distance_to(sp) < 16.0:
						return (t as TrackExtra).ride if t is TrackExtra else t
	return best


# --- Wege und Abriss -----------------------------------------------------------

func _line_to(c: Vector2i) -> void:
	_path_cells.clear()
	var a := _path_from
	if tool == TRASH and not _down:
		return
	var d := c - a
	var x_first := absi(d.x) >= absi(d.y)
	var p := a
	_path_cells.push_back(p)
	while p != c and _path_cells.size() < 90:
		if x_first:
			if p.x != c.x:
				p.x += signi(c.x - p.x)
			else:
				p.y += signi(c.y - p.y)
		else:
			if p.y != c.y:
				p.y += signi(c.y - p.y)
			else:
				p.x += signi(c.x - p.x)
		_path_cells.push_back(p)
	var n := 0
	for q in _path_cells:
		if not Park.inside(q) or n >= 128:
			continue
		var col := Color("7dff8a")
		if tool == TRASH or erase:
			col = Color("ff6a6a") if park.is_path(q) or park.thing_at(q) else Color(1, 1, 1, 0.4)
		elif not park.can_path(q):
			col = Color("ffffff") if park.is_path(q) else Color("ff6a6a")
		_tiles.set_instance_transform(n, Transform3D(Basis.IDENTITY, Park.pos_of(q) + Vector3.UP * 0.06))
		_tiles.set_instance_color(n, col)
		n += 1
	_tiles.visible_instance_count = n


func _apply_line() -> void:
	var did := 0
	if tool == TRASH or erase:
		var removed := false
		for c in _path_cells:
			var b := park.thing_at(c)
			if co().on and (b and tool == TRASH and not co().may_edit(b) or b == null and park.is_path(c) and not co().my_ways.has(c)):
				if _path_cells.size() == 1:
					Game.toast.emit("Das hast du nicht gebaut. Abreißen kann es nur der Parkchef.", "info")
				continue
			if b and tool == TRASH and (_path_cells.size() == 1 or b.def.cat == "deco"):
				if b is Ride:
					Game.toast.emit(Loc.f("%s abreißen? Tippe es an und drücke „Abreißen“.", b.def.name), "info")
					_path_cells.clear()
					_tiles.visible_instance_count = 0
					set_tool(NONE)
					selected.emit(b)
					return
				if co().on:
					co().remove(b)
					continue
				Fx.burst(park, b.position, "dust", 1.2)
				park.remove(b)
				removed = true
			elif co().on:
				if park.is_path(c) and not c in Park.GATE_CELLS:
					co().lay([c], false)
					did += 1
			elif park.is_path(c) and not c in Park.GATE_CELLS:
				park.set_path(c, false)
				did += 1
		if did > 0:
			park.paths_changed()
		if did > 0 or removed:
			Sfx.ui("pop")
	elif co().on:
		var new := _path_cells.filter(func(c: Vector2i) -> bool: return park.can_path(c))
		if new.size() > 0 and Game.can_pay(Catalog.PATH_COST * new.size()):
			co().lay(new, true)
			park.paths_changed()
			Sfx.ui("place", 0.7)
		elif new.size() > 0:
			Game.toast.emit("Dafür reicht das Geld in der Kasse noch nicht!", "money")
	else:
		for c in _path_cells:
			if park.can_path(c):
				if not Game.can_pay(Catalog.PATH_COST):
					Game.toast.emit("Dafür reicht das Geld noch nicht!", "money")
					break
				Game.pay(Catalog.PATH_COST)
				park.set_path(c, true)
				did += 1
		if did > 0:
			park.paths_changed()
			Sfx.ui("place", 0.7)
	_path_cells.clear()
	_tiles.visible_instance_count = 0


func _process(dt: float) -> void:
	var want := 1.0 if tool != NONE else 0.0
	_grid = move_toward(_grid, want, dt * 5.0)
	world.ground_mat.set_shader_parameter("grid", _grid)
	if world.wilds:
		world.wilds.duck(tool != NONE)
	if _dirty and coaster:
		_dirty = false
		coaster.shut = pen.closed()
		coaster.rebuild()
		_refresh_handles()
		coaster_changed.emit()
	if tool == TRACK and coaster:
		pen.tick(dt)
	if _pole and _pole.visible:
		_pole.scale = Vector3.ONE * clampf(rig.dist / 24.0, 1.0, 2.6)
	if _arrow.visible and tool == TRACK and coaster:
		_arrow.position = _last() + _heading() * (1.7 + absf(sin(Time.get_ticks_msec() * 0.004)) * 0.6)
	elif _arrow.visible:
		_arrow.position.y = 0.15 + absf(sin(Time.get_ticks_msec() * 0.005)) * 0.25
