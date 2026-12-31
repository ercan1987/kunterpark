class_name TrackPen
extends RefCounted
## Strecken mit dem Finger bauen: am großen Pfeil ziehen legt Schienen, an der Schiene ziehen macht Berge,
## Extras tippt man einfach auf die Strecke. Die Einzelteile und Bälle in BuildTools gibt es weiter.

const LEVELS := [1.6, 5.0, 9.0, 14.0]     ## unten, mittel, hoch, riesig
const STEP := 5.5

var t: BuildTools
var mode := "draw"               ## draw, lift, extra oder parts
var level := 1
var extra := "loop"
var on := ""                     ## was gerade gezogen wird: draw oder lift
var near := false                ## Finger ist am Ziel
var _from := 0                   ## so viele Punkte gab es beim Ansetzen
var _at := Vector2.ZERO
var _k := -1
var _base := {}                  ## Punkt -> Höhe beim Anfassen
var _ring: MeshInstance3D
var _mark: Node3D
var _pole: MeshInstance3D
var _top: MeshInstance3D
var _num: Label3D
var _h := 5.0


func _init(tools: BuildTools) -> void:
	t = tools


func height() -> float:
	return clampf(LEVELS[level], t.coaster.floor_y() if t.coaster.floor_y() > 2.0 else 0.0, float(t.coaster.skin().top))


## Hier fährt die Bahn wieder in den Bahnhof.
func goal() -> Vector3:
	var xf := t.coaster.global_transform
	var g := t.coaster.way_in() - (xf.basis * Vector3.RIGHT).normalized() * 6.0
	return Vector3(g.x, 0, g.z)


## Ist die Runde schon zu? Dann endet die Strecke direkt vor dem Bahnhof.
func closed() -> bool:
	if t.coaster == null or t.coaster.points.size() < 3:
		return false
	if t.homed:
		return true
	var p := t._last()
	var g := goal()
	return Vector2(p.x - g.x, p.z - g.z).length() < 3.2 and t._heading().dot((t.coaster.global_transform.basis * Vector3.RIGHT).normalized()) > 0.6


func tip() -> Vector3:
	return t._last() + t._heading() * 1.7


## Runde wieder aufmachen: Das letzte Stück vor dem Bahnhof kommt weg, dann geht es am Pfeil weiter.
func reopen() -> void:
	t._keep()
	var pts := t.coaster.points
	t.homed = false
	t.coaster.shut = false
	for i in 12:
		if pts.size() <= 2 or i > 1 and not closed():
			break
		pts.pop_back()
	mode = "draw"
	t.sel = -1
	Sfx.ui("pop")
	t._track_dirty()


## Finger setzt auf. Wahr, wenn ab jetzt gezogen wird.
func press(p: Vector2) -> bool:
	_at = p
	if mode == "draw" and not closed() and not t.rig.cam.is_position_behind(tip()):
		var r := 78.0 if Game.touch else 56.0
		if t.rig.cam.unproject_position(tip()).distance_to(p) < r:
			t._keep()
			t.sel = -1
			_from = t.coaster.points.size()
			on = "draw"
			return true
	if mode == "lift":
		var i := _rail(p)
		if i >= 0:
			t._keep()
			_k = _point_near(i)
			if _k < 0:
				_k = t.coaster.track.seg[i] - 1
				t.coaster.points.insert(_k, {"p": t.coaster.track.pos[i], "loop": false})
			_base.clear()
			for d: int in [-1, 0, 1]:
				if _k + d >= 0 and _k + d < t.coaster.points.size():
					_base[_k + d] = float(t.coaster.points[_k + d].p.y)
			on = "lift"
			t._track_dirty()
			return true
	return false


func move(p: Vector2) -> void:
	_at = p
	if on == "draw":
		_draw()
	elif on == "lift":
		_lift()


func _lift() -> void:
	var q: Vector3 = t.coaster.points[_k].p
	var m := t.rig.cam.unproject_position(q).distance_to(t.rig.cam.unproject_position(q + Vector3.UP))
	var up := snappedf((t._press.y - _at.y) / maxf(m, 4.0), 0.25)
	for k: int in _base:
		if t.coaster.points[k].loop and k != _k:
			continue
		var y: float = float(_base[k]) + up * (1.0 if k == _k else 0.4)
		t.coaster.points[k].p.y = clampf(y, maxf(1.2, t.coaster.floor_y() if t.coaster.floor_y() > 2.0 else 1.2), float(t.coaster.skin().top))
	t._track_dirty()


## Die Schiene folgt dem Finger wie eine Schlange: nie zu eng und nie zu steil.
func _draw() -> void:
	var y := t._last().y
	var g := t.rig.ground(_at, y)
	var o := goal()
	near = t.coaster.points.size() >= 3 and Vector2(g.x - o.x, g.z - o.z).length() < 5.0
	if near:
		return
	for n in 2:
		var pts := t.coaster.points
		var last := t._last()
		if pts.size() > _from:            # zurückziehen nimmt Schienen wieder weg
			var before: Vector3 = pts[-2].p if pts.size() > 1 else t.coaster.way_out()
			if Vector2(g.x - before.x, g.z - before.z).length() < 3.0:
				pts.pop_back()
				t._track_dirty()
				continue
		var v := Vector3(g.x - last.x, 0, g.z - last.z)
		if v.length() < STEP + 0.4 or pts.size() >= BuildTools.MOST:
			return
		var d := t._heading()
		var a := clampf(d.signed_angle_to(v.normalized(), Vector3.UP), -0.95, 0.95)
		var p := last + d.rotated(Vector3.UP, a * 0.5) * STEP
		p.y = move_toward(last.y, height(), 3.2)
		t._push(p, d.rotated(Vector3.UP, a))
		if (pts[-1].p as Vector3).distance_to(last) < 2.5:      # am Rand der Insel geht es nicht weiter
			pts.pop_back()
			return
		t._lift_free()
		Sfx.ui("click", 0.3)
		t._track_dirty()


## Beim Ziehen an den Bildrand wandert die Kamera mit.
func tick(dt: float) -> void:
	if t.coaster == null:
		return
	if on == "draw":
		var s := t.rig.get_viewport().get_visible_rect().size
		var e := Vector2.ZERO
		for k in 2:
			var m := s[k] * 0.16
			if _at[k] < m:
				e[k] = 1.0 - _at[k] / m
			elif _at[k] > s[k] - m:
				e[k] = -(1.0 - (s[k] - _at[k]) / m)
		if e != Vector2.ZERO:
			t.rig.pan(e * dt * 520.0)
			_draw()
	_show()


func release(moved: bool) -> void:
	var was := on
	on = ""
	if was == "draw":
		if near:
			near = false
			t._home()
			t.homed = true
			CoasterTrack.heal(t.coaster)
			Sfx.ui("star")
			mode = "lift"                # weiter geht es mit Bergen, neue Schienen gibt es ja keine mehr
			Game.toast.emit("Die Runde ist zu! Zieh jetzt Berge und bau Extras ein, damit die Fahrt Spaß macht.", "ok")
		elif t.coaster.points.size() == _from and not moved:
			t._hist.pop_back()
			t.track_piece("")
			return
		elif t.coaster.points.size() >= BuildTools.MOST:
			Game.toast.emit("Mehr Schienen gehen nicht. Die Bahn ist riesig!", "trophy")
	elif was == "lift" and not moved:
		t.coaster.points = t._hist.pop_back()
	t._track_dirty()


## Auf die Schiene getippt: das gewählte Extra einbauen. Wahr, wenn es geklappt hat.
func tap(p: Vector2) -> bool:
	if mode != "extra":
		return false
	var i := _rail(p)
	if i < 0:
		Game.toast.emit("Tippe direkt auf die Schiene.", "info")
		return true
	var c := t.coaster
	var k := _point_near(i)
	t._keep()
	if extra == "wipe":
		if k < 0:
			k = clampi(c.track.seg[i] - 1, 0, c.points.size() - 1)
		c.points.remove_at(k)
		Sfx.ui("pop")
		t._track_dirty()
		return true
	if k < 0:
		if c.points.size() >= BuildTools.MOST:
			return true
		k = c.track.seg[i] - 1
		c.points.insert(k, {"p": c.track.pos[i], "loop": false})
	var q: Dictionary = c.points[k]
	match extra:
		"loop":
			q.loop = not q.loop
			q.p.y = clampf(float(q.p.y), t.coaster.floor_y(), 9.0) if q.loop else float(q.p.y)
		"hill":
			q.p.y = minf(float(c.skin().top), float(q.p.y) + 3.0)
		"dip":
			q.p.y = maxf(1.3, float(q.p.y) - 3.0)
	c.points[k] = q
	Sfx.ui("star")
	Fx.burst(t.park, q.p, "stars", 0.8)
	t._track_dirty()
	return true


## Stelle der Strecke unter dem Finger, -1: keine.
func _rail(sp: Vector2) -> int:
	var tr := t.coaster.track
	var best := -1
	var bd := 44.0 if Game.touch else 28.0
	for i in tr.pos.size():
		if tr.seg[i] < 1 or t.rig.cam.is_position_behind(tr.pos[i]):
			continue
		var d := t.rig.cam.unproject_position(tr.pos[i]).distance_to(sp)
		if d < bd:
			bd = d
			best = i
	return best


## Punkt, der nah genug an der Stelle liegt, sonst -1.
func _point_near(i: int) -> int:
	var best := -1
	var bd := 2.6
	var q := t.coaster.track.pos[i]
	for k in t.coaster.points.size():
		var p: Vector3 = t.coaster.points[k].p
		var d := Vector2(p.x - q.x, p.z - q.z).length()
		if d < bd or t.coaster.points[k].loop and d < 4.0 and t.coaster.track.in_loop[i]:
			bd = minf(d, bd)
			best = k
	return best


## Stange am Pfeil: So hoch wird die Schiene, wenn man weiterzieht.
func _show_mark() -> void:
	if _mark == null:
		_mark = Node3D.new()
		var k := MeshKit.new()
		k.paint(Color("ff4f9a"), 0.4, 0.8).push(Vector3.ZERO).cyl(0.09, 1.0, 0.0, 8).pop()
		_pole = MeshInstance3D.new()
		_pole.mesh = k.commit()
		k = MeshKit.new()
		k.paint(Color("ff4f9a"), 0.4, 0.9).push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.35, 1)).torus(1.1, 0.2, 28, 8).pop()
		_top = MeshInstance3D.new()
		_top.mesh = k.commit()
		for m: MeshInstance3D in [_pole, _top]:
			m.material_override = t.world.toy
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_mark.add_child(m)
		_num = Label3D.new()
		_num.font = UiKit.bold
		_num.font_size = 64
		_num.outline_size = 18
		_num.modulate = Color.WHITE
		_num.outline_modulate = Color("c02a6c")
		_num.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_num.no_depth_test = true
		_num.fixed_size = true
		_num.pixel_size = 0.0007
		_mark.add_child(_num)
		t.add_child(_mark)
	_mark.visible = t.tool == BuildTools.TRACK and mode == "draw" and not closed()
	if not _mark.visible:
		return
	var p := tip()
	_h = lerpf(_h, height(), 0.2)
	_mark.position = Vector3(p.x, 0, p.z)
	var a := minf(p.y, _h)
	_pole.position.y = a
	_pole.scale.y = maxf(0.05, absf(p.y - _h))
	_top.position.y = _h
	_num.position.y = _h + 1.3
	_num.text = "%d m" % roundi(_h)


## Grüner Zielring vor dem Bahnhof.
func _show() -> void:
	_show_mark()
	if _ring == null:
		var k := MeshKit.new()
		k.paint(Color("4ecb71"), 0.4, 0.9).push(Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.4, 1)).torus(3.0, 0.32, 40, 8).pop()
		for i in 3:
			k.paint(Color("ffffff"), 0.4, 0.8).push(Vector3(-1.5 + i * 1.3, 0.05, 0), Vector3(-90, 0, 0)).prism(PackedVector2Array([Vector2(-0.4, -0.7), Vector2(0.1, -0.7), Vector2(0.7, 0), Vector2(0.1, 0.7), Vector2(-0.4, 0.7), Vector2(0.2, 0)]), 0.08).pop()
		_ring = MeshInstance3D.new()
		_ring.mesh = k.commit()
		_ring.material_override = t.world.toy
		_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		t.add_child(_ring)
	_ring.visible = t.tool == BuildTools.TRACK and mode == "draw" and t.coaster.points.size() >= 3 and not closed()
	if _ring.visible:
		_ring.position = goal() + Vector3.UP * 0.25
		_ring.rotation.y = t.coaster.global_rotation.y
		_ring.scale = Vector3.ONE * ((1.18 if near else 1.0) + 0.06 * sin(Time.get_ticks_msec() * 0.006))


func hide() -> void:
	on = ""
	near = false
	if _mark:
		_mark.visible = false
	if _ring:
		_ring.visible = false
