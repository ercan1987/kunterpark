class_name Building
extends Node3D
## Alles, was auf dem Raster steht. Vorne ist lokal +Z.

var id := ""
var def := {}
var origin := Vector2i.ZERO
var rot := 0
var size := Vector2i.ONE
var price := 0
var visits := 0
var income := 0
var visits0 := 0                 ## Stand heute früh, für die Tageshitliste
var income0 := 0
var nick := ""                      ## eigener Name
var _sign: Label3D
var hue := 0.0
var closed := false
var level := 1                   ## 1 bis 3, kauft man mit „Verbessern“
var on_way := false                 ## steht als Wegmöbel am Rand einer Wegkachel
var park: Park
var mat: ShaderMaterial
var _mark: Sprite3D
var _mark_name := ""
var _dress: Array[Node3D] = []   ## Lichter, Türme und Schild der Stufe
var _deco_top: Node3D
var works := 0.0                 ## so lange wird noch umgebaut
var works_all := 0.0              ## so lange dauert der Umbau insgesamt
var fix := 0.0                   ## Fortschritt einer Reparatur, 0 bis 1
var _cordon: Node3D
var world: Landmark              ## Themenwelt, in der es steht
var _cordon_kind := ""
var _board_text: Label3D


static func rotated_size(d: Dictionary, r: int) -> Vector2i:
	return Vector2i(d.d, d.w) if r % 2 == 1 else Vector2i(d.w, d.d)


static func center_of(o: Vector2i, s: Vector2i) -> Vector3:
	return Vector3((o.x + s.x * 0.5) * 2.0 - 40.0, 0, (o.y + s.y * 0.5) * 2.0 - 40.0)


## Auf dem Weg: an den Rand gerückt und etwas kleiner, damit die Leute vorbeikommen.
static func way_spot(o: Vector2i, r: int) -> Transform3D:
	var b := Basis(Vector3.UP, r * PI * 0.5)
	return Transform3D(b.scaled(Vector3.ONE * 0.8), Park.pos_of(o) - b.z * 0.62)


static func gate_of(d: Dictionary, o: Vector2i, r: int) -> Vector2i:
	var c := center_of(o, rotated_size(d, r)) + Basis(Vector3.UP, r * PI * 0.5) * Vector3(0, 0, d.d + 1.0)
	return Park.cell_of(c)


func setup(p: Park, item: String, o: Vector2i, r: int) -> void:
	park = p
	id = item
	def = Catalog.item(item)
	origin = o
	rot = posmod(r, 4)
	size = rotated_size(def, rot)
	price = def.get("price", 0) if def.cat != "ride" else int(round(Guest.price_for(float(def.fun), 1)))
	position = center_of(origin, size)
	rotation.y = rot * PI * 0.5
	mat = ShaderMaterial.new()
	mat.shader = preload("res://shaders/toy.gdshader")
	_build()


## Schwebendes Hinweisbild, z. B. wenn der Weg fehlt. Leerer Name = weg damit.
func mark(icon: String) -> void:
	if icon == _mark_name:
		return
	_mark_name = icon
	if _mark == null:
		_mark = Sprite3D.new()
		_mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_mark.pixel_size = 0.016
		_mark.shaded = false
		_mark.no_depth_test = true
		_mark.render_priority = 5
		add_child(_mark)
	_mark.visible = icon != ""
	if icon != "":
		_mark.texture = Catalog.icon(icon)
		_mark.position = Vector3(0, float(def.h) + 1.6, 0)


## Unterklassen hängen hier ihre Modelle ein.
func _build() -> void:
	pass


func tick(_dt: float) -> void:
	pass


## Läuft vor tick(): Umbauten brauchen Zeit, man sieht Gerüst, Staub und Absperrung.
func tick_works(dt: float) -> void:
	if works <= 0.0:
		return
	var before := works
	works -= dt
	if int(before * 1.6) != int(works * 1.6):
		var s := maxf(size.x, size.y)
		Fx.burst(park, position + Vector3(randf_range(-1, 1) * s * 0.7, randf_range(0.3, 2.5), randf_range(-1, 1) * s * 0.7), "dust", 1.4)
		Sfx.at(["hammer", "hammer", "saw", "drill", "clank"].pick_random(), position, 0.7)
	if works <= 0.0:
		_works_over()


const WORKS := [0.0, 40.0, 75.0]      ## Umbauzeit in Sekunden für Super und Mega


## Umbau beginnen: Alle müssen raus, dann kommen Gerüst und Absperrung.
func start_works() -> void:
	works_all = WORKS[mini(level, 2)] * (0.5 if def.cat != "ride" else 1.0)
	works = works_all
	clear_out()
	cordon("works")


## Unterklassen schicken hier alle Leute weg.
func clear_out() -> void:
	pass


## Schraubi oder der Spieler packt mit an.
func hurry(secs: float) -> void:
	if works > 0.0:
		works = maxf(0.0, works - secs)
		if works <= 0.0:
			_works_over()


## Fertig: Gerüst weg, die neue Bahn springt heraus und es kracht.
func _works_over() -> void:
	works = 0.0
	var mega := level == 2
	var old := Guest.fair_price(self as Ride) if self is Ride else 1.4 + 0.7 * (level - 1)
	set_level(level + 1)
	# Preis zieht mit, sonst verschenkt man die Verbesserung
	var now := Guest.fair_price(self as Ride) if self is Ride else 1.4 + 0.7 * (level - 1)
	if price > 0:
		price = clampi(int(round(price * now / old)), 1, 90)
	if self is Ride:
		(self as Ride).wear *= 0.3
	cordon("")
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector3(0.9, 1.2, 0.9), 0.16).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "scale", Vector3.ONE, 0.75).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	Sfx.ui("fanfare")
	var up := position + Vector3.UP * minf(6.0, float(def.h) * 0.6)
	Fx.burst(park, up, "stars", 1.0)
	Fx.burst(park, up, "confetti", 1.0)
	Fx.fireworks(park, 9 if mega else 3, position)
	park.crowd.cheer_all()
	Game.toast.emit("%s ist fertig!" % title(), "level")
	Game.speak("%s ist fertig!" % title())
	Game.save_game()


## Warum ist hier gerade zu? "" heißt offen.
func shut_reason() -> String:
	if works > 0.0:
		return "works"
	return "closed" if closed else ""


const BOARD := {"works": "UMBAU", "broken": "KAPUTT", "dirty": "PUTZPAUSE", "closed": "ZU"}

## Flatterband, Schranke und Schild rund ums Grundstück.
func cordon(kind: String) -> void:
	if kind != _cordon_kind:
		_cordon_kind = kind
		if _cordon:
			_cordon.queue_free()
			_cordon = null
			_board_text = null
		if kind != "":
			_build_cordon(kind)
	if _board_text:
		var txt: String = BOARD[kind]
		if fix > 0.01:
			txt = ("PUTZEN" if kind == "dirty" else "REPARATUR") + " %d %%" % int(fix * 100.0)
		elif kind == "works":
			txt = "UMBAU %d %%" % int(100.0 * (1.0 - works / maxf(1.0, works_all)))
		if txt != _board_text.text:
			_board_text.text = txt
			_board_text.pixel_size = minf(0.0038, 1.55 / UiKit.bold.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 72).x)


func _build_cordon(kind: String) -> void:
	_cordon = Node3D.new()
	add_child(_cordon)
	var toy: ShaderMaterial = park.world.toy if park.world else mat
	var put := func(m: String, p: Vector3, yaw := 0.0) -> MeshInstance3D:
		var n := MeshInstance3D.new()
		n.mesh = Catalog.mesh(m)
		n.material_override = toy
		n.position = p
		n.rotation.y = yaw
		_cordon.add_child(n)
		return n
	var w: float = def.w
	var d: float = def.d
	if kind != "closed":
		var tapes := []
		for i in int(w):
			var x := -w + 1.0 + i * 2.0
			if absf(x) > 0.9:
				tapes.push_back(Transform3D(Basis.IDENTITY, Vector3(x, 0, d - 0.06)))
			if w > 1.0:
				tapes.push_back(Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0, -d + 0.06)))
		if w > 1.0:
			for i in int(d):
				var z := -d + 1.0 + i * 2.0
				tapes.push_back(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(w - 0.06, 0, z)))
				tapes.push_back(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-w + 0.06, 0, z)))
		if not tapes.is_empty() and park.world:
			var mi: MultiMeshInstance3D = park.world.multi(Catalog.mesh("work_tape"), tapes)
			mi.reparent(_cordon, false)
	put.call("work_barrier", Vector3(0, 0, d + 0.12))
	put.call("work_cone", Vector3(-1.0, 0, d + 0.45))
	put.call("work_cone", Vector3(1.0, 0, d + 0.45))
	var up := 0.35 if w > 1.0 else -0.3
	put.call("work_board", Vector3(0, up, d + 0.02))
	if def.cat == "shop" and id != "toilet":
		put.call("work_shutter", Vector3(0, 0, 0.78))
	if kind == "works":
		for s: float in [-1.0, 1.0]:
			put.call("work_scaffold", Vector3(s * maxf(0.4, w - 1.1), 0, d - 0.9 if w > 1.0 else 0.0))
	_board_text = Label3D.new()
	_board_text.font = UiKit.bold
	_board_text.font_size = 72
	_board_text.pixel_size = 0.0036
	_board_text.modulate = Color("d8354f")
	_board_text.outline_size = 0
	_board_text.position = Vector3(0, 1.72 + up, d + 0.02 + 0.09)
	_cordon.add_child(_board_text)


func part(mesh_name: String, parent: Node3D = null) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Catalog.mesh(mesh_name)
	m.material_override = mat
	if parent:
		# bewegte Kleinteile: ohne „Schöne Grafik“ kein eigener Schatten
		m.add_to_group("moving")
		if Look.level < 2:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent else self).add_child(m)
	return m


func cells() -> Array[Vector2i]:
	var o: Array[Vector2i] = []
	for y in size.y:
		for x in size.x:
			o.push_back(origin + Vector2i(x, y))
	return o


func gate() -> Vector2i:
	return gate_of(def, origin, rot)


func set_hue(h: float) -> void:
	hue = h
	mat.set_shader_parameter("hue", h)


func is_open() -> bool:
	return not closed and works <= 0.0


const UPGRADE := [0.0, 2.5, 6.0]      ## Preis der nächsten Stufe als Vielfaches des Kaufpreises


func upgrade_cost() -> int:
	return int(snappedf(float(def.cost) * UPGRADE[mini(level, 2)], 50))


## Schild mit eigenem Namen über dem Eingang.
func set_nick(t: String) -> void:
	nick = t
	if t == "":
		if _sign:
			_sign.queue_free()
			_sign = null
		return
	if _sign == null:
		_sign = Label3D.new()
		_sign.font = UiKit.bold
		_sign.font_size = 90
		_sign.outline_size = 0
		_sign.render_priority = 3
		_sign.modulate = Color("ffffff")
		_sign.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		_sign.position = Vector3(0, float(def.h) + (0.7 if def.cat != "shop" else 1.9), 0) if float(def.h) <= 7.0 else Vector3(0, 4.4, float(def.d))
		add_child(_sign)
		# farbiges Brett dahinter
		var board := MeshInstance3D.new()
		board.mesh = QuadMesh.new()
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color("7a45c4f2")
		m.render_priority = 2
		board.material_override = m
		board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_sign.add_child(board)
	_sign.text = t
	_sign.pixel_size = minf(0.0085, 5.4 / maxf(1.0, UiKit.bold.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 90).x))
	((_sign.get_child(0) as MeshInstance3D).mesh as QuadMesh).size = Vector2(UiKit.bold.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 90).x + 60.0, 118.0) * _sign.pixel_size


func title() -> String:
	if nick != "":
		return nick
	return def.name if level < 2 else "%s-%s" % [["Super", "Mega"][level - 2], def.name]


func set_level(l: int) -> void:
	level = clampi(l, 1, Catalog.MAX_LEVEL)
	mat.set_shader_parameter("tier", level - 1.0)
	for n in _dress:
		n.queue_free()
	_dress.clear()
	if level > 1 and def.cat != "deco":
		_decorate()
	_refit()


## Unterklassen bauen hier um, was sich mit der Stufe an der Mechanik ändert.
func _refit() -> void:
	pass


func _deco(m: Mesh, parent: Node3D = null) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	(parent if parent else self).add_child(n)
	_dress.push_back(n)
	return n


func _decorate() -> void:
	var small: bool = def.cat != "ride"
	if Look.film:
		_film_dress(small)
		return
	_deco(UpgradeKit.frame(def.w, def.d, level, small)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if small:
		_deco_top = _deco(UpgradeKit.star())
		_deco_top.position = Vector3(0, float(def.h) * (1.0 + 0.13 * (level - 1)) + 0.55, 0)
		_deco_top.scale = Vector3.ONE * (1.0 if level == 2 else 1.6)
	else:
		var sg := _deco(UpgradeKit.sign_board(level))
		sg.position = Vector3(0, 2.95 if level == 2 else 3.3, def.d - 0.14)
		var l := Label3D.new()
		l.text = UpgradeKit.TITLES[level]
		l.font = UiKit.bold
		l.font_size = 120
		l.outline_size = 26
		l.outline_modulate = Color("2b1a4d")
		l.modulate = Color("ffffff") if level == 2 else Color("ffd84a")
		l.pixel_size = 0.0052 if level == 2 else 0.0074
		l.position = Vector3(0, 0, 0.12)
		sg.add_child(l)
	if level == 3 and Look.level > 0 and not small:
		for s: float in [-1.0, 1.0]:
			var b := _deco(UpgradeKit.beam())
			b.material_override = _beam_mat(s > 0.0)
			b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			b.position = Vector3(s * (def.w - 0.4), 6.7, -def.d + 0.4)
			b.set_script(preload("res://scripts/gfx/beam.gd"))
			b.set("phase", s)


## Neuer Look: Beet und Laternen statt Türmen, die Bahn selbst wächst (siehe _refit der Bahnen).
func _film_dress(small: bool) -> void:
	_deco(UpgradeKit.garden(def.w, def.d, level, small))
	if small:
		_deco_top = _deco(UpgradeKit.star())
		_deco_top.position = Vector3(0, float(def.h) * (1.0 + 0.13 * (level - 1)) + 0.35, 0)
		_deco_top.scale = Vector3.ONE * (0.6 if level == 2 else 0.9)
		return
	var sg := _deco(UpgradeKit.arch(level))
	sg.position = Vector3(0, 0, def.d - 0.16)
	for f: float in [1.0, -1.0]:
		var l := Label3D.new()
		l.text = UpgradeKit.TITLES[level]
		l.font = UiKit.bold
		l.font_size = 120
		l.outline_size = 0
		l.modulate = Color("fff1d2")
		l.pixel_size = 0.0040 if level == 2 else 0.0052
		l.position = Vector3(0, 3.08 if level == 2 else 3.34, f * 0.12)
		l.rotation.y = 0.0 if f > 0.0 else PI
		sg.add_child(l)


static var _beams: Array[ShaderMaterial] = []

static func _beam_mat(second: bool) -> ShaderMaterial:
	if _beams.is_empty():
		for c: Color in [Color("ffd35c"), Color("ff7ad0")]:
			var m := ShaderMaterial.new()
			m.shader = preload("res://shaders/beam.gdshader")
			m.set_shader_parameter("tint", c)
			_beams.push_back(m)
	return _beams[int(second)]


func to_dict() -> Dictionary:
	return {"cl": closed, "l": level, "wk": [snappedf(works, 0.1), works_all], "id": id, "x": origin.x, "y": origin.y, "r": rot, "p": price, "h": hue, "n": nick, "v": visits, "i": income, "v0": visits0, "i0": income0}


func from_dict(d: Dictionary) -> void:
	price = int(d.get("p", price))
	visits = int(d.get("v", 0))
	income = int(d.get("i", 0))
	visits0 = int(d.get("v0", visits))
	income0 = int(d.get("i0", income))
	set_hue(float(d.get("h", 0.0)))
	if str(d.get("n", "")) != "":
		set_nick(Saves.clean(str(d.n)))
	closed = bool(d.get("cl", d.get("c", false)))
	set_level(int(d.get("l", 1)))
	var wk: Array = d.get("wk", [0.0, 0.0])
	if float(wk[0]) > 0.0 and level < Catalog.MAX_LEVEL:
		works_all = float(wk[1])
		works = float(wk[0])
