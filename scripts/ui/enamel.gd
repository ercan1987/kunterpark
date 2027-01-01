class_name Enamel
extends StyleBox
## Schilder vom Jahrmarkt: Emaille mit Goldrand, Holzrahmen, Markise. Wird aus einfachen Flächen gezeichnet.

enum { SIGN, SLIP, BOARD, BOOTH }      ## Schild (Knopf), Zettel (heller Knopf), Holzbrett (Fenster), Bude (Fenster mit Markise)

const RED := Color("c4322a")
const CREAM := Color("fff3d6")
const GOLD := Color("ffd36a")
const PLUM := Color("3b1c33")
const WOOD := Color("7a4a2b")
const AWNING := 58.0                   ## Höhe der Markise samt Zacken

var kind := SIGN
var face := RED
var radius := 16
var lip := 5.0                         ## Dicke der Unterkante
var down := false                      ## gedrückt: rutscht auf die Kante
var arch := 0                          ## obere Ecken extra rund
var title := ""
var _b: Array[StyleBoxFlat] = []


static func make(k: int, c: Color, r: int, pad: float, edge := 5.0) -> Enamel:
	var s := Enamel.new()
	s.kind = k
	s.face = c
	s.radius = r
	s.lip = edge
	s.set_content_margin_all(pad)
	return s


static func _flat(c: Color, r: float) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(int(r))
	s.corner_detail = 8
	return s


static func _line(c: Color, r: float, w: int) -> StyleBoxFlat:
	var s := _flat(Color.TRANSPARENT, r)
	s.draw_center = false
	s.border_color = c
	s.set_border_width_all(w)
	return s


func _parts() -> void:
	match kind:
		SIGN:
			var low := _flat(face.darkened(0.46), radius)
			low.shadow_color = Color(0.16, 0.04, 0.08, 0.28)
			low.shadow_size = 0 if down else 7
			low.shadow_offset = Vector2(0, 5)
			_b = [low, _flat(face, radius), _line(GOLD if face.get_luminance() < 0.62 else face.darkened(0.42), maxf(2.0, radius - 3.0), 2)]
		SLIP:
			_b = [_flat(face.lerp(Color("b98a52"), 0.55), radius), _flat(face, radius), _line(face.lerp(Color("c99a5e"), 0.45), radius, 2)]
		BOARD:
			var low := _flat(WOOD.darkened(0.38), radius)
			low.shadow_color = Color(0.16, 0.04, 0.08, 0.32)
			low.shadow_size = 12
			low.shadow_offset = Vector2(0, 7)
			_b = [low, _flat(WOOD, radius), _flat(face, maxf(2.0, radius - 4.0))]
		BOOTH:
			var low := _flat(WOOD.darkened(0.38), radius)
			low.shadow_color = Color(0.16, 0.04, 0.08, 0.38)
			low.shadow_size = 16
			low.shadow_offset = Vector2(0, 9)
			var plate := _flat(PLUM, 11)
			_b = [low, _flat(WOOD, radius), _flat(face, maxf(2.0, radius - 6.0)), plate, _line(GOLD, 8, 2)]


func _draw(ci: RID, r: Rect2) -> void:
	if _b.is_empty():
		_parts()
	match kind:
		SIGN, SLIP:
			var y := lip - 1.0 if down else 0.0
			if arch > 0:
				for k in 3:
					_b[k].corner_radius_top_left = arch - (3 if k == 2 else 0)
					_b[k].corner_radius_top_right = arch - (3 if k == 2 else 0)
			_b[0].draw(ci, Rect2(r.position + Vector2(0, lip), r.size - Vector2(0, lip)))
			var f := Rect2(r.position + Vector2(0, y), r.size - Vector2(0, lip))
			_b[1].draw(ci, f)
			_b[2].draw(ci, f.grow(-3.0) if kind == SIGN else f)
		BOARD:
			_b[0].draw(ci, Rect2(r.position + Vector2(0, lip), r.size))
			_b[1].draw(ci, r)
			_b[2].draw(ci, r.grow(-4.0))
		BOOTH:
			_booth(ci, r)


## Fenster als Bude: Holzrahmen, Markise mit Zacken, dunkles Schild mit dem Namen.
func _booth(ci: RID, r: Rect2) -> void:
	var o := Rect2(r.position + Vector2(6, 18), r.size - Vector2(12, 18))
	_b[0].draw(ci, Rect2(o.position + Vector2(0, lip), o.size))
	_b[1].draw(ci, o)
	_b[2].draw(ci, o.grow_individual(-8, 0, -8, -9))
	var n := maxi(5, int(round(r.size.x / 40.0)) | 1)
	var w := r.size.x / n
	var flat_ := AWNING - 18.0
	for i in n:
		var c := RED if i % 2 == 0 else CREAM
		var x := r.position.x + i * w
		RenderingServer.canvas_item_add_rect(ci, Rect2(x, r.position.y + 12.0, w + 0.5, flat_ - 12.0), c)
		# Schatten unter der Zacke, dann die Zacke
		for k in 2:
			var pts := PackedVector2Array()
			var cy := r.position.y + flat_ - 1.0 + (4.0 if k == 0 else 0.0)
			for j in 13:
				var a := PI * j / 12.0
				pts.push_back(Vector2(x + w * 0.5 + cos(a) * w * 0.5, cy + sin(a) * 18.0))
			RenderingServer.canvas_item_add_polygon(ci, pts, PackedColorArray([Color(0.25, 0.08, 0.08, 0.22) if k == 0 else c]))
	# runde Ecken oben
	var tl := _flat(RED, 0)
	tl.corner_radius_top_left = 16
	tl.corner_radius_top_right = 16 if n % 2 == 1 else 0
	tl.draw(ci, Rect2(r.position, Vector2(w + 0.5, 13)))
	var tr := _flat(RED, 0)
	tr.corner_radius_top_right = 16
	for i in range(1, n - 1):
		RenderingServer.canvas_item_add_rect(ci, Rect2(r.position.x + i * w, r.position.y, w + 0.5, 12.5), RED if i % 2 == 0 else CREAM)
	tl.corner_radius_top_right = 0
	tr.draw(ci, Rect2(r.position + Vector2((n - 1) * w, 0), Vector2(w, 13)))
	RenderingServer.canvas_item_add_rect(ci, Rect2(r.position.x + 10, r.position.y, r.size.x - 20, 5), Color(1, 1, 1, 0.22))
	if title == "":
		return
	var fnt: Font = UiKit.bold
	var title := Loc.t(self.title)
	var fs := 27
	var room := r.size.x - 150.0
	while fs > 15 and fnt.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
		fs -= 1
	var tw := fnt.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var p := Rect2(r.position.x + (r.size.x - tw) * 0.5 - 26.0, r.position.y + 3.0, tw + 52.0, 46.0)
	RenderingServer.canvas_item_add_rect(ci, Rect2(p.position + Vector2(8, 8), p.size - Vector2(16, 4)), PLUM.darkened(0.45))
	_b[3].draw(ci, p)
	_b[4].draw(ci, p.grow(-3.0))
	fnt.draw_string(ci, Vector2(p.position.x + 26.0, p.position.y + 23.0 + fs * 0.35), title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, CREAM)


func _get_draw_rect(r: Rect2) -> Rect2:
	return r.grow_individual(14, 10, 14, 28)
