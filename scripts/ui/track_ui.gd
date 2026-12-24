class_name TrackUi
extends RefCounted
## Leiste für den Bahn-Baukasten: Teile mit Bild zum Ansetzen. Ist ein Ball gewählt, stehen dort seine Knöpfe.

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
			draw_texture_rect(Catalog.icon("home"), Rect2(off + Vector2(0.02, 0.02) * side, Vector2(0.56, 0.56) * side), false)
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
		draw_style_box(UiKit.box(Color("dff1ff"), 14, 0, false), Rect2(Vector2.ZERO, size))
		if co == null or not is_instance_valid(co) or co.track == null or co.points.size() < 1:
			return
		var t := co.track
		var top := maxf(6.0, t.max_h + 1.5)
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
		draw_circle(at.call(int(fposmod(co.s, t.length) / t.length * n) % n), 6.0, UiKit.GREEN)


var hud: Hud
var tools: BuildTools
var _row: HBoxContainer
var _stats: HBoxContainer
var _box: Control
var _mode := "-"
var _undo: Button
var wand: Button
var heal_btn: Button                ## nur da, solange etwas im Weg ist
var finish: Button


func _init(h: Hud) -> void:
	hud = h


func build(to: Control) -> void:
	tools = hud.tools
	_mode = "-"
	var v := UiKit.col(8)
	v.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH
	v.grow_vertical = Control.GROW_DIRECTION_BEGIN
	v.offset_bottom = -12
	v.offset_top = -12
	to.add_child(v)
	_box = v
	var sp := UiKit.panel(UiKit.PAPER, 22, 9)
	sp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(sp)
	_stats = UiKit.row(10)
	sp.add_child(_stats)
	var wide := hud.root.size.x > 1000.0
	var p := UiKit.panel(UiKit.PAPER, 28, 10)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(p)
	var lines: BoxContainer = UiKit.row(14) if wide else UiKit.col(8)
	p.add_child(lines)
	_row = UiKit.row(6)
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.add_child(_row)
	var r := UiKit.row(6)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.add_child(r)
	var h := 82.0
	wand = UiKit.button("", "wand", Color("b388ff"), tools.track_magic, Vector2(74, h), 20, "Zauberstab: baut dir eine fertige Strecke")
	r.add_child(wand)
	_undo = UiKit.button("", "undo", UiKit.ORANGE, tools.track_undo, Vector2(74, h), 20, "Einen Schritt zurück")
	r.add_child(_undo)
	finish = UiKit.button("Fertig", "", UiKit.GREEN, tools.finish_track, Vector2(112, h), 23)
	r.add_child(finish)
	r.add_child(UiKit.button("", "cancel", UiKit.PAPER, tools.cancel_track, Vector2(60, h), 20, "Abbrechen: alles wie vorher"))
	refresh()


func _piece(kind: String, text: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(76, 82)
	b.set_meta("piece", kind)
	b.tooltip_text = text
	UiKit.style_button(b, Color("eaf6ff"), 20, 4)
	var v := UiKit.col(0)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_top = 5
	v.offset_bottom = -8
	b.add_child(v)
	var a := Art.new()
	a.kind = kind
	a.tint = {"river": UiKit.BLUE, "mono": Color("8f9fd8")}.get(tools.coaster.style(), Color("ff8a3c"))
	a.custom_minimum_size = Vector2(48, 48)
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(a)
	var l := UiKit.label(text, 15, UiKit.INK, UiKit.bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	b.pressed.connect(func() -> void: tools.track_piece(kind))
	return b


func refresh() -> void:
	if tools == null or tools.tool != BuildTools.TRACK or tools.coaster == null or not is_instance_valid(_row):
		return
	var c := tools.coaster
	var picked := tools.sel >= 0 and tools.sel < c.points.size()
	var mode := "ball" if picked else "teile"
	_undo.modulate.a = 1.0 if not tools._hist.is_empty() else 0.4
	if mode != _mode:
		_mode = mode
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
			for e: Array in PIECES:
				if e[0] != "loop" or c.style() == "coaster":
					_row.add_child(_piece(e[0], e[1]))
		_box.reset_size.call_deferred()
	for k in _stats.get_children():
		k.queue_free()
		_stats.remove_child(k)
	var wide := hud.root.size.x > 1000.0
	if c.points.size() < 1:
		_stats.add_child(UiKit.icon("info", 34))
		_stats.add_child(UiKit.label("Tippe auf ein Teil! Der Pfeil zeigt, wo es weitergeht." if wide else "Tippe auf ein Teil!", 20))
	elif c.track.bad_count > 0:
		_stats.add_child(UiKit.icon("warn", 34))
		_stats.add_child(UiKit.label("Rot: Hier ist etwas im Weg.", 20, Color("d8354f"), UiKit.bold))
		heal_btn = UiKit.button("Zauber-Hilfe", "magic", Color("b388ff"), tools.track_heal, Vector2(196, 48), 19)
		_stats.add_child(heal_btn)
	else:
		var side := Side.new()
		side.co = c
		side.custom_minimum_size = Vector2(210 if wide else 150, 46)
		_stats.add_child(side)
		_stats.add_child(UiKit.label("Spaß", 18))
		_stats.add_child(UiKit.bar(c.track.fun / 100.0, UiKit.PINK, 92 if wide else 70))
		if wide:
			_stats.add_child(UiKit.icon("height", 28))
			_stats.add_child(UiKit.label("%d m" % int(c.track.max_h), 18, UiKit.INK, UiKit.bold))
		_stats.add_child(UiKit.icon("ruler", 28))
		_stats.add_child(UiKit.label("%d m" % int(c.track.length), 18, UiKit.INK, UiKit.bold))
		_stats.add_child(UiKit.icon("coin", 28))
		_stats.add_child(UiKit.label(UiKit.num(c.rest_price()), 18, UiKit.INK if Game.can_pay(c.rest_price()) else Color("e2455a"), UiKit.bold))
