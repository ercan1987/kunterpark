class_name UiKit
extends RefCounted
## Gemeinsame Bausteine für die Oberfläche: große, runde, freundliche Knöpfe.

const INK := Color("41305e")
const SOFT := Color("8b7ba6")
const PAPER := Color("fffdf8")
const GREEN := Color("4ecb71")
const PINK := Color("ff6b8b")
const BLUE := Color("4aa8f0")
const YELLOW := Color("ffc93c")
const GREY := Color("c9c3d8")
const ORANGE := Color("ff9f45")

static var bold: Font = preload("res://assets/fonts/fredoka-latin-700-normal.woff2")
static var semi: Font = preload("res://assets/fonts/fredoka-latin-600-normal.woff2")
static var medium: Font = preload("res://assets/fonts/fredoka-latin-500-normal.woff2")


static func box(c: Color, radius := 24, pad := 12, shadow := true, edge := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(radius)
	s.corner_detail = 10
	s.set_content_margin_all(pad)
	if shadow:
		s.shadow_color = Color(0.2, 0.12, 0.35, 0.22)
		s.shadow_size = 8
		s.shadow_offset = Vector2(0, 4)
	if edge > 0:
		s.border_color = c.darkened(0.22)
		s.border_width_bottom = edge
	return s


static func panel(c := PAPER, radius := 26, pad := 14) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(c, radius, pad))
	return p


static func label(text: String, size := 22, color := INK, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_font_override("font", font if font else semi)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func icon(name: String, size := 36) -> TextureRect:
	return pic(Catalog.icon(name), size)


static func pic(t: Texture2D, size := 36) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(size, size)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func style_button(b: Button, c: Color, radius := 22, pad := 10) -> void:
	b.add_theme_stylebox_override("normal", box(c, radius, pad, true, 6))
	b.add_theme_stylebox_override("hover", box(c.lightened(0.12), radius, pad, true, 6))
	var p := box(c.darkened(0.06), radius, pad, false, 2)
	p.expand_margin_top = -4
	b.add_theme_stylebox_override("pressed", p)
	var d := box(Color("e4e0ec"), radius, pad, false, 4)
	b.add_theme_stylebox_override("disabled", d)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var ink := Color.WHITE if c.get_luminance() < 0.72 else INK
	for k: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, ink)
	b.add_theme_color_override("font_disabled_color", SOFT)
	b.add_theme_font_override("font", bold)
	b.focus_mode = Control.FOCUS_NONE


## Knopf mit Bild und/oder Text.
static func button(text: String, icon_name: String, c: Color, cb: Callable, min_size := Vector2(64, 64), font_size := 24, tip := "") -> Button:
	var b := Button.new()
	b.text = text
	if icon_name != "":
		b.icon = Catalog.icon(icon_name)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER if text == "" else HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_constant_override("icon_max_width", int(min_size.y * 0.62))
		b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_constant_override("h_separation", 10)
	b.tooltip_text = tip
	style_button(b, c)
	b.pressed.connect(func() -> void:
		Sfx.ui("click")
		cb.call())
	return b


## Schalter, der seinen Stand selbst anzeigt. face liefert [Text, Farbe] und wird nach jedem Tippen neu gefragt.
## (Ein Knopf darf sich in seiner eigenen Aktion nicht selbst benutzen: Dort gibt es ihn noch nicht.)
static func switch(face: Callable, act: Callable, min_size := Vector2(96, 52), font_size := 21, tip := "") -> Button:
	var f: Array = face.call()
	var b := button(f[0], "", f[1], act, min_size, font_size, tip)
	b.pressed.connect(func() -> void:
		if is_instance_valid(b):
			var g: Array = face.call()
			b.text = g[0]
			style_button(b, g[1]))
	return b


static func bar(value: float, c: Color, w := 150, h := 18) -> ProgressBar:
	var p := ProgressBar.new()
	p.show_percentage = false
	p.max_value = 1.0
	p.step = 0.001
	p.value = value
	p.custom_minimum_size = Vector2(w, h)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.add_theme_stylebox_override("background", box(Color("ece6f5"), h / 2, 0, false))
	p.add_theme_stylebox_override("fill", box(c, h / 2, 0, false))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


## Wächter für Fenster: Was höher oder breiter als der Bildschirm wäre, wird im Ganzen kleiner gezeigt, nie abgeschnitten.
static func guard(p: Control) -> void:
	var fit := func() -> void:
		var o := p.get_parent() as Control
		if o == null or p.size.x < 1.0 or p.size.y < 1.0:
			return
		p.pivot_offset = p.size * 0.5
		p.scale = Vector2.ONE * minf(1.0, minf((o.size.x - 12.0) / p.size.x, (o.size.y - 12.0) / p.size.y))
	p.resized.connect(fit)
	(p.get_parent() as Control).resized.connect(fit)
	fit.call_deferred()


## Inhalt, der länger werden darf: bekommt höchstens die Höhe most und lässt sich dann schieben.
static func scroll(inside: Control, most: float) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	inside.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(inside)
	var fit := func() -> void: sc.custom_minimum_size.y = minf(inside.get_combined_minimum_size().y, most)
	inside.minimum_size_changed.connect(fit)
	fit.call()
	return sc


static func row(gap := 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return h


static func col(gap := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


static func num(n: int) -> String:
	var s := str(absi(n))
	var o := ""
	while s.length() > 3:
		o = "." + s.right(3) + o
		s = s.left(-3)
	return ("-" if n < 0 else "") + s + o


static func bounce(c: Control) -> void:
	c.pivot_offset = c.size * 0.5
	var tw := c.create_tween()
	c.scale = Vector2(0.85, 0.85)
	tw.tween_property(c, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
