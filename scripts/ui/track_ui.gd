class_name TrackUi
extends RefCounted
## Leiste für den Bahn-Baukasten: Ziehen, Berge, Extras oder Einzelteile. Ist ein Ball gewählt, stehen dort seine Knöpfe.

const PIECES := [["", "Gerade"], ["left", "Links"], ["right", "Rechts"], ["up", "Hoch"], ["down", "Runter"], ["hump", "Buckel"], ["loop", "Looping"], ["home", "Heim"]]


## Kleine Zeichnung eines Schienenstücks.
class Art extends Control:
	var kind := ""
	var tint := Color("ff8a3c")

	func _curve() -> PackedVector2Array:
		var o := PackedVector2Array()
		for i in 25:
			var t := i / 24.0
			match kind:
				"left": o.push_back(Vector2(0.62 - 0.42 * sin(t * PI * 0.5) * t, 0.88 - 0.68 * t))
				"right": o.push_back(Vector2(0.38 + 0.42 * sin(t * PI * 0.5) * t, 0.88 - 0.68 * t))
				"up": o.push_back(Vector2(0.1 + 0.8 * t, 0.76 - 0.52 * smoothstep(0.0, 1.0, t)))
				"down": o.push_back(Vector2(0.1 + 0.8 * t, 0.24 + 0.52 * smoothstep(0.0, 1.0, t)))
				"dip": o.push_back(Vector2(0.08 + 0.84 * t, 0.30 + 0.46 * sin(t * PI) * sin(t * PI)))
				"hump": o.push_back(Vector2(0.08 + 0.84 * t, 0.74 - 0.46 * sin(t * PI) * sin(t * PI)))
				"loop":
					if t < 0.2: o.push_back(Vector2(0.06 + t * 2.2, 0.82))
					elif t > 0.8: o.push_back(Vector2(0.5 + (t - 0.8) * 2.2, 0.82))
					else:
						var a := (t - 0.2) / 0.6 * TAU
						o.push_back(Vector2(0.5 + sin(a) * 0.3, 0.52 + cos(a) * 0.3))
				"home": o.push_back(Vector2(0.86 - 0.56 * smoothstep(0.0, 1.0, t), 0.9 - 0.36 * t))
				_: o.push_back(Vector2(0.5, 0.9 - 0.8 * t))
		return o

	func _draw() -> void:
		var side := minf(size.x, size.y)
		var off := (size - Vector2(side, side)) * 0.5
		var p := _curve()
		for i in p.size():
			p[i] = off + p[i] * side
		for i in range(1, p.size() - 1, 3):
			var d := (p[i + 1] - p[i - 1]).normalized().orthogonal() * side * 0.13
			draw_line(p[i] - d, p[i] + d, Color("d9b48a"), side * 0.07, true)
		draw_polyline(p, tint.darkened(0.25), side * 0.15, true)
		draw_polyline(p, tint, side * 0.09, true)
		if kind == "home":
			draw_texture_rect(UiKit.glyph("home"), Rect2(off + Vector2(0.02, 0.02) * side, Vector2(0.56, 0.56) * side), false, UiKit.tint("home"))
		elif kind != "loop":
			var a := p[-1]
			var d := (p[-1] - p[-4]).normalized()
			var n := d.orthogonal()
			draw_colored_polygon(PackedVector2Array([a + d * side * 0.14, a + n * side * 0.17 - d * side * 0.06, a - n * side * 0.17 - d * side * 0.06]), tint.darkened(0.1))


## Die Strecke von der Seite: So hoch geht es wo hinauf.
class Side extends Control:
	var co: Coaster

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		draw_style_box(UiKit.box(Color("e0efec"), 14, 0, false), Rect2(Vector2.ZERO, size))
		if co == null or not is_instance_valid(co) or co.track == null or co.points.size() < 1:
			return
		var t := co.track
		var top := maxf(6.0, t.max_h * 1.35 + 1.0)
		var n := t.pos.size()
		var fill := PackedVector2Array([Vector2(6, size.y - 5)])
		var line := PackedVector2Array()
		var at := func(i: int) -> Vector2: return Vector2(6 + (size.x - 12) * i / n, size.y - 5 - (size.y - 12) * t.pos[i].y / top)
		for i in range(0, n, maxi(1, n / 90)):
			line.push_back(at.call(i))
		line.push_back(at.call(n - 1))
		fill.append_array(line)
		fill.push_back(Vector2(size.x - 6, size.y - 5))
		var c := UiKit.ORANGE if t.bad_count == 0 else Color("ff5a6a")
		if Geometry2D.triangulate_polygon(fill).size() > 0:
			draw_colored_polygon(fill, Color(c, 0.28))
		draw_polyline(line, c, 3.5, true)
		for e: Array in t.spots:
			draw_texture_rect(Catalog.icon(FACES[e[1]]), Rect2((at.call(mini(int(e[0]), n - 1)) as Vector2) - Vector2(9, 21), Vector2(18, 18)), false)
		draw_circle(at.call(int(fposmod(co.s, t.length) / t.length * n) % n), 6.0, UiKit.GREEN)


## Schiene auf Stützen in einer von vier Höhen.
class Step extends Control:
	var level := 0

	func _draw() -> void:
		var y := size.y * (0.80 - level * 0.21)
		draw_line(Vector2(2, size.y - 4), Vector2(size.x - 2, size.y - 4), Color("9ccf7c"), 5.0, true)
		for x: float in [0.2, 0.5, 0.8]:
			draw_line(Vector2(size.x * x, y), Vector2(size.x * x, size.y - 5), Color("d9b48a"), 4.0, true)
		draw_line(Vector2(4, y), Vector2(size.x - 4, y), Color("d8702c"), 9.0, true)
		draw_line(Vector2(4, y - 1), Vector2(size.x - 4, y - 1), Color("ff8a3c"), 5.0, true)


const FACES := {"dull": "sleepy", "rough": "sick", "slow": "snail"}   ## Zeichen für Stellen, die der Fahrt schaden
const MODES := [["draw", "Ziehen", "hand"], ["lift", "Berge", "height"], ["extra", "Extras", "star"], ["parts", "Teile", "ride"]]
const EXTRAS := [["loop", "Looping", "loop"], ["hill", "Buckel", "hump"], ["dip", "Tal", "dip"], ["wipe", "Löschen", ""]]

var hud: Hud
var tools: BuildTools
var _row: HBoxContainer
var _stats: VBoxContainer
var _mode := "-"
var _undo: Button
var _tabs := {}
var wand: Button
var heal_btn: Button                ## nur da, solange etwas im Weg ist
var finish: Button
var _faces: Node3D                  ## Gesichter über den schwachen Stellen


func _init(h: Hud) -> void:
	hud = h


func mode_btn(m: String) -> Button:
	return _tabs.get(m)


## Unten zwei Zeilen mit festen Plätzen, oben rechts die Werte der Strecke.
func build(to: Control) -> void:
	tools = hud.tools
	_mode = "-"
	_tabs.clear()
	var sp := UiKit.panel(UiKit.PAPER, 22, 10)
	sp.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	sp.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	sp.offset_right = -14
	sp.offset_left = -14
	sp.offset_top = 86
	to.add_child(sp)
	_stats = UiKit.col(6)
	_stats.custom_minimum_size = Vector2(262, 236)     # bleibt gleich groß, auch wenn Tipps wechseln
	_stats.alignment = BoxContainer.ALIGNMENT_CENTER
	sp.add_child(_stats)
	var v := UiKit.col(8)
	v.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH
	v.grow_vertical = Control.GROW_DIRECTION_BEGIN
	v.offset_bottom = -12
	v.offset_top = -12
	to.add_child(v)
	var q := UiKit.panel(UiKit.PAPER, 26, 8)
	q.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(q)
	_row = UiKit.row(6)
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.custom_minimum_size = Vector2(690, 82)     # bleibt immer gleich groß
	q.add_child(_row)
	var p := UiKit.panel(UiKit.PAPER, 26, 8)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(p)
	# auf schmalen Bildschirmen stehen die Knöpfe in zwei Zeilen
	var lines: BoxContainer = UiKit.row(14) if hud.root.size.x > 900.0 else UiKit.col(6)
	p.add_child(lines)
	var r := UiKit.row(6)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.add_child(r)
	var h := 66.0
	for e: Array in MODES:
		var b := UiKit.button(e[1], e[2], UiKit.PAPER, func() -> void:
			tools.pen.mode = e[0]
			tools.select_point(-1)
			refresh(), Vector2(126, h), 19)
		r.add_child(b)
		_tabs[e[0]] = b
	r = UiKit.row(6)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.add_child(r)
	wand = UiKit.button("", "wand", Color("6b3563"), tools.track_magic, Vector2(68, h), 20, "Zauberstab: baut dir eine fertige Strecke, jedes Mal eine andere")
	r.add_child(wand)
	_undo = UiKit.button("", "undo", UiKit.ORANGE, tools.track_undo, Vector2(68, h), 20, "Einen Schritt zurück")
	r.add_child(_undo)
	finish = UiKit.button("Fertig", "", UiKit.GREEN, tools.finish_track, Vector2(108, h), 22)
	r.add_child(finish)
	r.add_child(UiKit.button("", "cancel", UiKit.PAPER, tools.cancel_track, Vector2(58, h), 20, "Abbrechen: alles wie vorher"))
	refresh()


func _tile(text: String, art: Control, on: bool, tip: String, cb: Callable, w := 80.0) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(w, 82)
	b.tooltip_text = tip
	UiKit.style_button(b, UiKit.YELLOW if on else Color("ffffff"), 20, 4)
	var v := UiKit.col(0)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_top = 5
	v.offset_bottom = -8
	b.add_child(v)
	art.custom_minimum_size = Vector2(48, 46)
	art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(art)
	var l := UiKit.label(text, 15, UiKit.INK, UiKit.bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	b.pressed.connect(cb)
	return b


func _art(kind: String) -> Art:
	var a := Art.new()
	a.kind = kind
	a.tint = {"river": UiKit.BLUE, "mono": Color("8f9fd8")}.get(tools.coaster.style(), Color("ff8a3c"))
	return a


func _say(text: String) -> void:
	var l := UiKit.label(text, 18, UiKit.INK)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 300
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_row.add_child(l)


func refresh() -> void:
	if tools == null or tools.tool != BuildTools.TRACK or tools.coaster == null or not is_instance_valid(_row):
		return
	var c := tools.coaster
	var pen := tools.pen
	var picked := tools.sel >= 0 and tools.sel < c.points.size()
	var state := "ball" if picked else "%s %d %s %s" % [pen.mode, pen.level, pen.extra, pen.closed()]
	_undo.modulate.a = 1.0 if not tools._hist.is_empty() else 0.4
	if state != _mode:
		_mode = state
		for m: String in _tabs:
			UiKit.style_button(_tabs[m], UiKit.YELLOW if m == pen.mode else UiKit.PAPER)
		for k in _row.get_children():
			k.queue_free()
			_row.remove_child(k)
		if picked:
			_row.add_child(UiKit.button("Höher", "up", UiKit.BLUE, tools.track_height.bind(1.0), Vector2(126, 82), 20))
			_row.add_child(UiKit.button("Tiefer", "down", UiKit.BLUE, tools.track_height.bind(-1.0), Vector2(126, 82), 20))
			if c.style() == "coaster":
				_row.add_child(UiKit.button("Looping", "loop", UiKit.YELLOW, tools.track_loop, Vector2(142, 82), 20))
			_row.add_child(UiKit.button("Weg", "trash", UiKit.PINK, tools.track_delete, Vector2(110, 82), 20))
			_row.add_child(UiKit.button("Weiter", "ok", UiKit.PAPER, tools.select_point.bind(-1), Vector2(126, 82), 20))
		else:
			match pen.mode:
				"draw":
					if pen.closed():
						_say("Die Runde ist zu. Mach sie jetzt spannend!")
						_row.add_child(UiKit.button("Berge ziehen", "height", UiKit.BLUE, func() -> void:
							pen.mode = "lift"
							refresh(), Vector2(168, 82), 18))
						_row.add_child(UiKit.button("Wieder öffnen", "undo", UiKit.PAPER, pen.reopen, Vector2(180, 82), 18, "Nimmt das letzte Stück weg. Dann kannst du weiterbauen."))
					else:
						_say("Zieh den rosa Pfeil über die Wiese! So hoch baut er weiter:")
						for i in 4:
							var s := Step.new()
							s.level = i
							_row.add_child(_tile(["Unten", "Mittel", "Hoch", "Riesig"][i], s, pen.level == i, "Beim Weiterziehen geht die Schiene auf diese Höhe", func() -> void:
								pen.level = i
								Sfx.ui("click")
								refresh(), 88.0))
				"lift":
					_say("Pack die Schiene an und zieh sie hoch oder runter. So entstehen Berge und Täler.")
				"extra":
					_say("Such dir etwas aus und tippe dann auf die Schiene.")
					for e: Array in EXTRAS:
						if e[0] != "loop" or c.style() == "coaster":
							var a: Control = _art(e[2]) if e[2] != "" else UiKit.icon("trash", 44)
							_row.add_child(_tile(e[1], a, pen.extra == e[0], e[1], func() -> void:
								pen.extra = e[0]
								Sfx.ui("click")
								refresh(), 88.0))
				_:
					for e: Array in PIECES:
						if e[0] != "loop" or c.style() == "coaster":
							var b := _tile(e[1], _art(e[0]), false, e[1], tools.track_piece.bind(e[0]))
							b.set_meta("piece", e[0])
							_row.add_child(b)
	for k in _stats.get_children():
		k.queue_free()
		_stats.remove_child(k)
	_show_faces(c, c.track != null and c.track.bad_count == 0 and (pen.closed() or c.finished_track))
	if c.points.size() < 1:
		var l := UiKit.label("Noch keine Schienen. Der Zauberstab baut dir auch eine fertige Strecke.", 17, UiKit.SOFT)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 210
		_stats.add_child(l)
		return
	var side := Side.new()
	side.co = c
	side.custom_minimum_size = Vector2(262, 62)
	_stats.add_child(side)
	if c.track.bad_count > 0:
		_stats.add_child(UiKit.label("Rot: Da ist etwas im Weg.", 16, Color("d8354f"), UiKit.bold))
		heal_btn = UiKit.button("Zauber-Hilfe", "magic", Color("6b3563"), tools.track_heal, Vector2(206, 46), 18)
		_stats.add_child(heal_btn)
		return
	var fun := c.track.fun if pen.closed() or c.finished_track else 0.0
	var r1 := UiKit.row(8)
	r1.add_child(UiKit.label("Spaß", 17))
	r1.add_child(UiKit.bar(fun / 100.0, UiKit.GREEN if fun >= 70.0 else UiKit.YELLOW if fun >= 34.0 else UiKit.PINK, 172))
	r1.add_child(UiKit.label(str(int(fun)), 17, UiKit.INK, UiKit.bold))
	_stats.add_child(r1)
	if fun > 0.0:
		_stats.add_child(UiKit.label(TrackJudge.grade(fun), 20, UiKit.INK, UiKit.bold))
	var tips: Array = TrackJudge.tips(c.track, 1) if fun > 0.0 else ["Mach die Runde zu, dann siehst du, wie viel Spaß sie macht."]
	var tr := UiKit.row(6)
	tr.custom_minimum_size.y = 62
	tr.add_child(UiKit.icon("idea" if not tips.is_empty() else "trophy", 28))
	var tl := UiKit.label(tips[0] if not tips.is_empty() else "Besser geht es kaum!", 16, UiKit.SOFT)
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tl.custom_minimum_size.x = 226
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tr.add_child(tl)
	_stats.add_child(tr)
	var r2 := UiKit.row(4)
	for e: Array in [["height", "%d m" % int(c.track.max_h), UiKit.INK], ["ruler", "%d m" % int(c.track.length), UiKit.INK]]:
		r2.add_child(UiKit.icon(e[0], 24))
		r2.add_child(UiKit.label(e[1], 16, e[2], UiKit.bold))
	_stats.add_child(r2)
	var r3 := r2
	r3.add_child(UiKit.icon("coin", 24))
	r3.add_child(UiKit.label(UiKit.num(c.rest_price()), 17, UiKit.INK if Game.can_pay(c.rest_price()) else Color("c4322a"), UiKit.bold))


## Müde, grüne und langsame Gesichter schweben über den Stellen, die man verbessern sollte.
func _show_faces(c: Coaster, on: bool) -> void:
	if _faces and is_instance_valid(_faces):
		_faces.queue_free()
	_faces = Node3D.new()
	c.add_child(_faces)
	_faces.top_level = true
	_row.tree_exiting.connect(_faces.queue_free)
	if not on:
		return
	for e: Array in c.track.spots.slice(0, 8):
		var s := Sprite3D.new()
		s.texture = Catalog.icon(FACES[e[1]])
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.no_depth_test = true
		s.pixel_size = 2.0 / s.texture.get_width()
		s.position = c.track.pos[mini(int(e[0]), c.track.pos.size() - 1)] + Vector3.UP * 2.6
		_faces.add_child(s)
