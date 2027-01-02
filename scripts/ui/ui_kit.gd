class_name UiKit
extends RefCounted
## Gemeinsame Bausteine für die Oberfläche: große, runde, freundliche Knöpfe.

const INK := Color("3b1c33")
const SOFT := Color("7b5560")
const PAPER := Color("fff6e0")
const CARD := Color("ffffff")
const GREEN := Color("34803f")
const PINK := Color("c4322a")
const BLUE := Color("2b7583")
const YELLOW := Color("ffd36a")
const GREY := Color("e6cfa2")
const ORANGE := Color("c5651a")
const PLUM := Color("6b3563")
const GOLD := Color("ffd36a")
const CREAM := Color("fff3d6")
const BAD := Color("c4322a")

static var bold: Font = preload("res://assets/fonts/lilita-one-latin-400-normal.woff2")
static var heavy: Font = preload("res://assets/fonts/nunito-latin-900-normal.woff2")
static var semi: Font = preload("res://assets/fonts/nunito-latin-800-normal.woff2")
static var medium: Font = semi

## Zeichen auf hellem Grund: was eine eigene Farbe hat, sonst Holzbraun
const TINT := {"coin": Color("c98412"), "money": Color("34803f"), "star": Color("e09a14"), "wish": Color("e09a14"), "heart": Color("c4322a"), "ok": Color("34803f"), "check": Color("34803f"), "cancel": Color("c4322a"), "plus": Color("34803f"), "minus": Color("c4322a"),
	"smile": Color("34803f"), "cool": Color("34803f"), "meh": Color("c5651a"), "sad": Color("c4322a"), "cry": Color("2b7583"), "sick": Color("6b8a1e"), "scream": Color("c4322a"), "sleepy": Color("6b3563"), "gold": Color("d99a10"), "silver": Color("8a8f9c"), "bronze": Color("b0693a"),
	"sun": Color("e09a14"), "summer": Color("e09a14"), "rain": Color("2b7583"), "winter": Color("2b7583"), "spring": Color("c4322a"), "autumn": Color("c5651a"), "droplet": Color("2b7583"), "warn": Color("c5651a"), "fire": Color("c5651a"), "trophy": Color("c98412"), "crown": Color("c98412"), "level": Color("c98412"), "spark": Color("e09a14"), "idea": Color("c98412")}
static var _glyphs := {}


## Eigenes Zeichen (weiß, wird eingefärbt) oder null, wenn es davon nur ein buntes Bild gibt.
static func glyph(name: String) -> Texture2D:
	if not _glyphs.has(name):
		var f := "res://assets/glyphs/%s.png" % name
		_glyphs[name] = load(f) if ResourceLoader.exists(f) else null
	return _glyphs[name]


static func tint(name: String) -> Color:
	return TINT.get(name, Color("8a4a2c"))


## Zeichen oder Bild in ein Bildfeld setzen, passend eingefärbt.
static func put(r: TextureRect, name: String, c := Color.TRANSPARENT) -> void:
	var g := glyph(name)
	r.texture = g if g else Catalog.icon(name)
	r.self_modulate = Color.WHITE if g == null else c if c.a > 0.0 else tint(name)


static func put_icon(b: Button, name: String) -> void:
	var g := glyph(name)
	b.icon = g if g else Catalog.icon(name)
	b.set_meta("glyph", name if g else "")
	_ink_icon(b, b.get_meta("face", PAPER))


static func _ink_icon(b: Button, c: Color) -> void:
	var g: String = b.get_meta("glyph", "")
	var i := Color.WHITE
	if g != "":
		i = GOLD if dark(c) else Color("8f1f1a") if c.is_equal_approx(YELLOW) else tint(g)
	for k: String in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color", "icon_hover_pressed_color"]:
		b.add_theme_color_override(k, i)
	b.add_theme_color_override("icon_disabled_color", Color(i, 0.4))


static func dark(c: Color) -> bool:
	return c.get_luminance() < 0.62


static func box(c: Color, radius := 24, pad := 12, shadow := true, edge := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(radius)
	s.corner_detail = 10
	s.set_content_margin_all(pad)
	if shadow:
		s.shadow_color = Color(0.2, 0.08, 0.1, 0.24)
		s.shadow_size = 8
		s.shadow_offset = Vector2(0, 4)
	if edge > 0:
		s.border_color = c.darkened(0.22)
		s.border_width_bottom = edge
	return s


## Tafel: Papierfarbe bekommt einen Holzrahmen, andere helle Farben sind Zettel, dunkle sind Schilder.
static func panel(c := PAPER, radius := 26, pad := 14) -> PanelContainer:
	var p := PanelContainer.new()
	var r := mini(radius, 18)
	if c.is_equal_approx(PAPER):
		p.add_theme_stylebox_override("panel", Enamel.make(Enamel.BOARD, c, r, pad + 2, 5.0))
	elif dark(c):
		var s := Enamel.make(Enamel.SIGN, c, r, pad, 4.0)
		s.content_margin_bottom = pad + 4
		p.add_theme_stylebox_override("panel", s)
	else:
		var s := Enamel.make(Enamel.SLIP, c, r, pad, 3.0)
		s.content_margin_bottom = pad + 3
		p.add_theme_stylebox_override("panel", s)
	return p


## Sprechblase oder weiße Fläche ohne Rahmen.
static func bubble(pad := 12, c := CARD) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(c, 16, pad))
	return p


static func label(text: String, size := 22, color := INK, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_font_override("font", semi if font == null else heavy if font == bold and size < 19 else font)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func icon(name: String, size := 36, c := Color.TRANSPARENT) -> TextureRect:
	var r := pic(null, size)
	put(r, name, c)
	return r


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
	var r := mini(radius, 14)
	var k := Enamel.SIGN if dark(c) or c.is_equal_approx(YELLOW) else Enamel.SLIP
	var e := 5.0 if k == Enamel.SIGN else 4.0
	var face := CARD if c.is_equal_approx(PAPER) else c
	for st: Array in [["normal", face, false], ["hover", face.lightened(0.10) if dark(c) else face.lerp(Color("ffe9b4"), 0.55), false], ["pressed", face.darkened(0.06), true]]:
		var s := Enamel.make(k, st[1], r, pad, e)
		s.down = st[2]
		s.content_margin_bottom = pad + (e if not st[2] else 1.0)
		s.content_margin_top = pad + (0.0 if not st[2] else e - 1.0)
		b.add_theme_stylebox_override(st[0], s)
	var d := Enamel.make(Enamel.SLIP, Color("efe0c0"), r, pad, 3.0)
	d.content_margin_bottom = pad + 3
	b.add_theme_stylebox_override("disabled", d)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var ink := CREAM if dark(c) else Color("8f1f1a") if c.is_equal_approx(YELLOW) else INK
	for n: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(n, ink)
	b.add_theme_color_override("font_disabled_color", Color("a88f78"))
	b.add_theme_font_override("font", heavy if b.has_theme_font_size_override("font_size") and b.get_theme_font_size("font_size") < 18 else bold)
	b.set_meta("face", c)
	_ink_icon(b, c)
	b.focus_mode = Control.FOCUS_NONE


## Knopf mit Bild und/oder Text.
static func button(text: String, icon_name: String, c: Color, cb: Callable, min_size := Vector2(64, 64), font_size := 24, tip := "") -> Button:
	var b := Button.new()
	b.text = text
	if icon_name != "":
		put_icon(b, icon_name)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER if text == "" else HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_constant_override("icon_max_width", int(min_size.y * (0.56 if b.get_meta("glyph") != "" else 0.62)))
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


## Knopf ohne eigenes Schild, weil er schon auf einem liegt.
static func bare(b: Button) -> void:
	for e: Array in [["normal", 0.0], ["hover", 0.14], ["pressed", 0.24]]:
		var s := box(Color(1, 0.9, 0.7, e[1]), 10, 6, false)
		b.add_theme_stylebox_override(e[0], s)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


## Große Kachel: Zeichen, Name und, wenn es sich lohnt, ein Satz dazu.
## Zu lange Wörter werden kleiner statt abgeschnitten, in jeder Sprache. low: kleinste Schriftgröße
static func fit(c: Control, low := 11) -> void:
	var base := c.get_theme_font_size("font_size")
	c.draw.connect(func() -> void:
		var t := Loc.t(str(c.get("text")))
		var f := c.get_theme_font("font")
		var n := base
		if c is Label and (c as Label).autowrap_mode != TextServer.AUTOWRAP_OFF:
			var l := c as Label
			while n > low and f.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, l.size.x, n).y > (f.get_height(n) + 1.0) * l.max_lines_visible:
				n -= 1
		else:
			var w := c.size.x - 1.0
			if c is Button:
				w -= c.get_theme_stylebox("normal").get_minimum_size().x + (c.get_theme_constant("icon_max_width") + c.get_theme_constant("h_separation") if (c as Button).icon else 0)
			if w > 20.0:
				n = clampi(int(base * w / maxf(1.0, f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, base).x)), low, base)
		if n != c.get_theme_font_size("font_size"):
			c.add_theme_font_size_override.call_deferred("font_size", n))


static func tile(text: String, more: String, icon_name: String, c: Color, cb: Callable, size: Vector2) -> Button:
	var b := Button.new()
	b.custom_minimum_size = size
	style_button(b, c)
	var k := col(0)
	k.set_anchors_preset(Control.PRESET_FULL_RECT)
	k.offset_left = 8
	k.offset_right = -8
	k.offset_bottom = -6
	k.alignment = BoxContainer.ALIGNMENT_CENTER
	var ic := icon(icon_name, 52, GOLD if dark(c) else Color.TRANSPARENT)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	k.add_child(ic)
	for e: Array in [[text, 22 if text.length() < 15 or size.x > 250.0 else 18, bold], [more, 15, semi]]:
		if e[0] == "":
			continue
		var l := label(e[0], e[1], CREAM if dark(c) else INK, e[2])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		fit(l)
		k.add_child(l)
	b.add_child(k)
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
	p.add_theme_stylebox_override("background", box(Color("ead6ae"), h / 2, 0, false))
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
		o = Loc.sep() + s.right(3) + o
		s = s.left(-3)
	return ("-" if n < 0 else "") + s + o


static func bounce(c: Control) -> void:
	c.pivot_offset = c.size * 0.5
	var tw := c.create_tween()
	c.scale = Vector2(0.85, 0.85)
	tw.tween_property(c, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
