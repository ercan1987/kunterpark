class_name Chart
extends Control
## Zwei einfache Bilder für Kinder: eine Tageskurve und Säulen für die letzten Tage.
## Immer nur eine Skala. Wer mit Maus oder Finger darüberfährt, sieht die genaue Zahl.

const LINE_ := Color("2b7583")
const PLUS := Color("2b7583")
const MINUS := Color("c4322a")
const GRID := Color("ead6ae")

var kind := "day"                  ## day = Kurve, cols = Säulen
var data: Array = []               ## Zahlen, bei cols: {day, v}
var before: Array = []             ## Kurve von gestern, blass
var steps := 33                    ## so viele Punkte hat ein ganzer Tag
var unit := "Besucher"


func _init(k: String, min_size: Vector2) -> void:
	kind = k
	custom_minimum_size = min_size
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_PASS


func _gui_input(_e: InputEvent) -> void:
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		queue_redraw()


func _say(p: Vector2, s: String, fs: int, c := UiKit.INK, align := 0) -> void:
	s = Loc.t(s)
	var w := UiKit.bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(UiKit.bold, p - Vector2(w * [0.0, 0.5, 1.0][align], -fs * 0.35), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)


static func nice(v: float) -> float:
	var e := pow(10.0, floorf(log(maxf(v, 1.0)) / log(10.0)))
	for k: float in [1.0, 1.6, 2.0, 2.4, 3.0, 4.0, 5.0, 6.0, 8.0, 10.0]:
		if v <= e * k:
			return e * k
	return e * 10.0


static func short(v: int) -> String:
	if absi(v) >= 10000:
		return Loc.f("%s Tsd.", str(snappedf(v / 1000.0, 1.0)).trim_suffix(".0"))
	return UiKit.num(v)


func _mouse_in() -> bool:
	return Rect2(Vector2.ZERO, size).has_point(get_local_mouse_position())


func _draw() -> void:
	if kind == "day":
		_curve()
	else:
		_columns()


func _curve() -> void:
	var r := Rect2(46, 14, size.x - 62, size.y - 50)
	var top := 10.0
	for v: float in data + before:
		top = maxf(top, v)
	top = nice(top)
	for i in 3:
		var y := r.end.y - r.size.y * i / 2.0
		draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), GRID, 2.0)
		_say(Vector2(r.position.x - 8, y), str(int(top * i / 2.0)), 15, UiKit.SOFT, 2)
	# Tageszeiten mit Bildern statt Uhrzeiten
	for e: Array in [[0.04, "sun", "Morgen"], [0.34, "sun", "Mittag"], [0.62, "moon", "Abend"], [0.9, "sleepy", "Nacht"]]:
		var x := r.position.x + r.size.x * float(e[0])
		draw_texture_rect(UiKit.glyph(e[1]) if UiKit.glyph(e[1]) else Catalog.icon(e[1]), Rect2(x - 11, r.end.y + 9, 22, 22), false, UiKit.tint(e[1]) if UiKit.glyph(e[1]) else Color.WHITE)
		_say(Vector2(x + 15, r.end.y + 20), e[2], 15, UiKit.SOFT)
	var at := func(i: int, v: float) -> Vector2: return Vector2(r.position.x + r.size.x * i / float(steps - 1), r.end.y - r.size.y * v / top)
	if before.size() > 1:
		var old := PackedVector2Array()
		for i in before.size():
			old.push_back(at.call(i, before[i]))
		draw_polyline(old, Color("dfc79c"), 3.0, true)
		if data.size() < before.size() - 4:
			_say(old[-1] + Vector2(-2, -14), "gestern", 15, UiKit.SOFT, 2)
	if data.is_empty():
		_say(r.get_center(), "Gleich geht es los!", 20, UiKit.SOFT, 1)
		return
	var line := PackedVector2Array()
	for i in data.size():
		line.push_back(at.call(i, data[i]))
	if line.size() > 1:
		var fill := line.duplicate()
		fill.push_back(Vector2(line[-1].x, r.end.y))
		fill.push_back(Vector2(line[0].x, r.end.y))
		if Geometry2D.triangulate_polygon(fill).size() > 0:
			draw_colored_polygon(fill, Color(LINE_, 0.13))
		draw_polyline(line, LINE_, 4.0, true)
	var i := data.size() - 1
	var hover := _mouse_in()
	if hover:
		i = clampi(int(round((get_local_mouse_position().x - r.position.x) / r.size.x * (steps - 1))), 0, data.size() - 1)
		draw_line(Vector2(line[i].x, r.position.y), Vector2(line[i].x, r.end.y), Color("c9ab84"), 2.0)
	draw_circle(line[i], 9, UiKit.PAPER, true, -1.0, true)
	draw_circle(line[i], 6.5, LINE_, true, -1.0, true)
	var s := Loc.f("%d %s", [int(data[i]), unit])
	var right := line[i].x > r.end.x - 130
	_say(line[i] + Vector2(-12 if right else 12, -16), s, 18, UiKit.INK, 2 if right else 0)


func _columns() -> void:
	var r := Rect2(12, 26, size.x - 24, size.y - 58)
	if data.is_empty():
		_say(size * 0.5, "Nach dem ersten Tag siehst du hier, wie viel übrig blieb.", 18, UiKit.SOFT, 1)
		return
	var hi := 0.0
	var lo := 0.0
	var best := 0
	for i in data.size():
		hi = maxf(hi, data[i].v)
		lo = minf(lo, data[i].v)
		if data[i].v > data[best].v:
			best = i
	var span := maxf(1.0, hi - lo)
	var zero := r.position.y + r.size.y * hi / span
	var w := minf(74.0, r.size.x / maxf(5.0, data.size()))
	var x0 := r.get_center().x - w * data.size() * 0.5
	var over := int(floorf((get_local_mouse_position().x - x0) / w)) if _mouse_in() else -1
	for i in data.size():
		var v: float = data[i].v
		var h := maxf(3.0, absf(v) / span * r.size.y)
		var b := Rect2(x0 + i * w + w * 0.18, zero - h if v >= 0.0 else zero, w * 0.64, h)
		var c := PLUS if v >= 0.0 else MINUS
		var st := UiKit.box(c.lightened(0.15) if i == over else c, 0, 0, false)
		var rad := int(minf(8.0, h * 0.5))
		if v >= 0.0:
			st.corner_radius_top_left = rad
			st.corner_radius_top_right = rad
		else:
			st.corner_radius_bottom_left = rad
			st.corner_radius_bottom_right = rad
		draw_style_box(st, b)
		if i == over or i == data.size() - 1 or i == best:
			_say(Vector2(b.get_center().x, b.position.y - 12 if v >= 0.0 else b.end.y + 11), ("+" if v > 0.0 else "") + short(int(v)), 16, UiKit.INK, 1)
		_say(Vector2(b.get_center().x, size.y - 12), Loc.f("Tag %d", data[i].day) if w > 52 else str(data[i].day), 14, UiKit.SOFT, 1)
	draw_line(Vector2(x0 - 6, zero), Vector2(x0 + w * data.size() + 6, zero), Color("c9ab84"), 2.0)
