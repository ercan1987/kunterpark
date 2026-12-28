class_name ForeTool
extends Node3D
## Bauen vor dem Tor: Gebäude und Schmuck frei hinstellen, drehen und versetzen, Straßen und Gehwege malen.

var park: Park
var rig: CamRig
var kind := ""
var rot := 0
var magnet := true               ## Einfahrt dreht sich von selbst zur Straße
var cell := Vector2i(20, 3)
var moving: Outside.Site         ## wird gerade versetzt
var ok := false
var line: Array[Vector2i] = []
var cost := 0
var _node: Node3D
var _zone := MultiMesh.new()      ## alle Felder: grün geht, grau geht nicht
var _zone_key := ""
var _tiles := MultiMesh.new()
var _arrow: MeshInstance3D


func _init(p: Park, r: CamRig) -> void:
	park = p
	rig = r


func setup(mat: Material, arrow: Mesh, arrow_mat: Material) -> void:
	var bm := BoxMesh.new()
	bm.size = Vector3(3.72, 0.06, 3.72)
	_tiles.transform_format = MultiMesh.TRANSFORM_3D
	_tiles.use_colors = true
	_tiles.mesh = bm
	_tiles.instance_count = 64
	_tiles.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _tiles
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-62, -5, 40), Vector3(124, 20, 60))
	add_child(mi)
	var zm := BoxMesh.new()
	zm.size = Vector3(3.8, 0.03, 3.8)
	_zone.transform_format = MultiMesh.TRANSFORM_3D
	_zone.use_colors = true
	_zone.mesh = zm
	_zone.instance_count = Outside.W * Outside.H
	_zone.visible_instance_count = 0
	mi = MultiMeshInstance3D.new()
	mi.multimesh = _zone
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-62, -5, 40), Vector3(124, 20, 60))
	add_child(mi)
	_arrow = MeshInstance3D.new()
	_arrow.mesh = arrow
	_arrow.material_override = arrow_mat
	_arrow.scale = Vector3.ONE * 1.6
	_arrow.visible = false
	add_child(_arrow)


func out() -> Outside:
	return park.outside


func grid(on: bool) -> void:
	park.world.ground_mat.set_shader_parameter("fore_grid", 1.0 if on else 0.0)


func start(k: String) -> void:
	stop()
	kind = k
	grid(true)
	if Outside.PAINT.has(k):
		_mark()
		return
	magnet = moving == null
	if moving:
		rot = moving.rot
		cell = moving.cell
		moving.node.visible = false
	else:
		var f := out().suggest(k)
		rot = f.get("rot", 0)
		cell = f.get("cell", Vector2i(20, 3))
		if Outside.shore(k):            # das Ufer liegt oft außerhalb des Bildes
			rig.focus = Outside.frame(k, cell, rot).origin + Vector3(0, 0, -4)
			rig.dist = minf(rig.dist, 58.0)
	_node = Node3D.new()
	add_child(_node)
	if Outside.T[k].has("deco"):
		out()._adorn(k, _node)
	else:
		out()._mesh("out_%s%d" % [k, moving.level if moving else 1], Vector3.ZERO, _node)
	_show()


func stop() -> void:
	if _node:
		_node.queue_free()
		_node = null
	if moving and is_instance_valid(moving.node):
		moving.node.visible = true
	kind = ""
	line.clear()
	_tiles.visible_instance_count = 0
	_zone.visible_instance_count = 0
	_zone_key = ""
	_arrow.visible = false
	grid(false)


## Färbt alle Felder ein, damit man sofort sieht, wo etwas hinpasst.
func _mark() -> void:
	var key := "%s %d %d %d" % [kind, rot, hash(out().ground), out().sites.size()]
	if key == _zone_key:
		return
	_zone_key = key
	var good := {}
	if Outside.PAINT.has(kind):
		for y in Outside.H:
			for x in Outside.W:
				var c := Vector2i(x, y)
				if out().can_paint(c, Outside.PAINT[kind]) or out().at(c) == int(Outside.PAINT[kind]):
					good[c] = true
	else:
		var z := Outside.foot(kind, rot)
		for y in Outside.H:
			for x in Outside.W:
				if out().fits(kind, Vector2i(x, y), rot, moving):
					for i in z.x * z.y:
						good[Vector2i(x + i % z.x, y + i / z.x)] = true
	var n := 0
	for y in Outside.H:
		for x in Outside.W:
			var c := Vector2i(x, y)
			if Outside.dry(c) < 1.0 or good.has(c) and Outside.PAINT.has(kind):
				continue                # Wasser bleibt Wasser; beim Malen reicht es, das Gesperrte zu zeigen
			_zone.set_instance_transform(n, Transform3D(Basis.IDENTITY, Outside.center(c) + Vector3.UP * 0.05))
			_zone.set_instance_color(n, Color(0.25, 0.95, 0.4, 0.62) if good.has(c) else Color(0.42, 0.42, 0.5, 0.62))
			n += 1
	_zone.visible_instance_count = n


## Mitte des Baus soll unter dem Finger liegen.
func hover(p: Vector3) -> void:
	var z := Outside.foot(kind, rot)
	var c := Outside.field(p - Vector3((z.x - 1) * 2.0, 0, (z.y - 1) * 2.0))
	if Outside.shore(kind):
		c.y = Outside.SHORE
	c = c.clamp(Vector2i.ZERO, Vector2i(Outside.W, Outside.H) - z)
	if c != cell:
		cell = c
		if magnet:
			rot = out().facing(kind, cell, rot)
		_show()


func turn() -> void:
	magnet = false
	if Outside.shore(kind):
		Game.toast.emit("Am Ufer schaut alles aufs Meer.", "info")
		return
	rot = (rot + 1) % 4
	Sfx.ui("click")
	_show()


func has(p: Vector3) -> bool:
	return _node != null and Rect2i(cell - Vector2i.ONE, Outside.foot(kind, rot) + Vector2i(2, 2)).has_point(Outside.field(p))


func _show() -> void:
	_mark()
	ok = out().fits(kind, cell, rot, moving)
	_node.transform = Outside.frame(kind, cell, rot)
	_node.position.y = 0.06
	var z := Outside.foot(kind, rot)
	var i := 0
	for y in z.y:
		for x in z.x:
			_tile(i, cell + Vector2i(x, y), Color(0.45, 1.0, 0.55, 0.75) if ok else Color(1.0, 0.12, 0.16, 1.0))
			i += 1
	_tiles.visible_instance_count = i
	_arrow.visible = kind in ["park", "bus"]
	_arrow.position = Outside.frame(kind, cell, rot) * Vector3(0, 0.25, 5.4)
	_arrow.rotation.y = rot * PI * 0.5


func _tile(i: int, c: Vector2i, col: Color) -> void:
	_tiles.set_instance_transform(i, Transform3D(Basis.IDENTITY, Outside.center(c) + Vector3.UP * 0.08))
	_tiles.set_instance_color(i, col)


func why() -> String:
	if Outside.shore(kind):
		return "Das muss am Ufer stehen. Such dir ein grünes Feld aus!"
	return "Hier ist kein Platz. Such dir ein grünes Feld aus!"


## Bauen oder versetzen. Gibt den Bau zurück, sonst null.
func confirm() -> Outside.Site:
	if _node == null:
		return null
	if not ok:
		Game.toast.emit(why(), "warn")
		Sfx.ui("error")
		return null
	var s := moving
	if s:
		s.node.visible = true
		moving = null
		out().move(s, cell, rot)
	else:
		s = out().build(kind, cell, rot)
	Sfx.ui("place")
	Fx.burst(park, s.pos(), "dust", 5.0 if not s.deco() else 2.0)
	if s.lone:
		Game.toast.emit("Die Einfahrt braucht noch eine Straße davor.", "info")
	if s.deco():
		_show()
	return s


# --- Malen --------------------------------------------------------------------------------------

## Vorschau von a nach b, erst waagrecht oder erst senkrecht, je nachdem was länger ist.
func draw(a: Vector2i, b: Vector2i) -> void:
	line.clear()
	var c := a
	var d := b - a
	line.push_back(c)
	for k: int in ([0, 1] if absi(d.x) >= absi(d.y) else [1, 0]):
		while c[k] != b[k] and line.size() < 60:
			c[k] += signi(b[k] - c[k])
			line.push_back(c)
	var what: int = Outside.PAINT[kind]
	var one: int = Outside.T[kind].cost[0]
	cost = 0
	var i := 0
	for q in line:
		if not Outside.on(q):
			continue
		var can := out().can_paint(q, what)
		cost += one if can else 0
		_tile(i, q, Color(0.45, 1.0, 0.55, 0.75) if can else Color(1, 1, 1, 0.4) if out().at(q) == what else Color(1.0, 0.12, 0.16, 1.0))
		i += 1
	_tiles.visible_instance_count = i


func hide_line() -> void:
	line.clear()
	_tiles.visible_instance_count = 0


## Wahr, wenn etwas gemalt wurde. Reicht das Geld nicht, bleibt alles, wie es ist.
func apply() -> bool:
	var what: int = Outside.PAINT[kind]
	var n := 0
	var why_ := ""
	for q in line:
		if out().paint(q, what):
			n += 1
		elif why_ == "" and out().at(q) != what:
			why_ = out().why_paint(q, what)
	hide_line()
	if n == 0:
		Sfx.ui("error", 0.5)
		if why_ != "":
			Game.toast.emit(why_, "warn")
		return false
	if cost > 0:
		Game.pay(cost)
	out()._net()
	_mark()
	out().changed.emit()
	Sfx.ui("place" if what != Outside.GRASS else "pop")
	Fx.burst(park, rig.focus, "dust", 1.0)
	return true
