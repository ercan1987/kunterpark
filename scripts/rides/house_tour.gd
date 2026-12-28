class_name HouseTour
extends Node3D
## Die Innenwelt von Spukvilla und Lachhaus. Sie liegt tief unter der Insel und wird nur gebaut, solange
## man selbst mitfährt. Drinnen ist deshalb viel mehr Platz, als das Haus von außen hat.

const DEEP := -300.0
const HALL := 5.0                  ## Gang vor dem ersten Zimmer
const PACE := {"ghost": 1.75, "fun": 1.55, "fennek": 1.7, "iglu": 1.7, "temple": 1.7, "dreamland": 1.65, "wreck": 1.65}
const PEEK := {"ghost": "house_peek%d", "fun": "house_nose%d", "fennek": "fen_peek%d", "iglu": "pin_peek%d", "temple": "jng_peek%d", "dreamland": "drm_peek%d", "wreck": "wrk_peek%d"}      ## wer sich versteckt: gewöhnlich, golden

var kind := "ghost"
var ids: Array = []
var time := 0.0                    ## so lange dauert die Runde
var room := 0                      ## hier sind wir gerade
var mat: ShaderMaterial
var hides: Array = []              ## Verstecke, die gerade zu sehen sind: {n, at, z, gold}
var fresh: Array = []              ## neu dazugekommen, holt sich Play ab
var _curve: Curve3D
var _table := PackedFloat32Array()       ## Strecke je Zehntelsekunde
var _rooms := {}                   ## Nummer -> {n, acts, i}
var _doors: Array = []
var _cart := OmniLight3D.new()
var _dark := ColorRect.new()
var _sign: Label                   ## Name des Zimmers, blendet beim Hereinkommen kurz auf
var _t := 0.0
var _s := 0.0
var _z := 0.0
var _beat := 0.0
var _note := 0


func setup(k: String, list: Array) -> void:
	kind = k
	ids = list
	_curve = HouseRooms.curve(ids)
	time = _timetable()


## Wie weit ist man nach t Sekunden? Vor den Szenen wird es ganz langsam, auf Rutschen schneller.
func _timetable() -> float:
	_table.clear()
	var total := _curve.get_baked_length() + HALL - 1.0
	var s := 0.0
	var v := 0.6
	while s < total and _table.size() < 6000:
		_table.push_back(s)
		var z := _point(s).z
		var want: float = PACE[kind]
		var i := clampi(int(floorf(z / HouseRooms.LEN)), 0, ids.size() - 1)
		if z > 0.0 and z < ids.size() * HouseRooms.LEN:
			var d: Dictionary = HouseRooms.LIST[ids[i]]
			var lz := z - i * HouseRooms.LEN
			if float(d.stop) > 0.0:
				want *= 1.0 - 0.82 * exp(-pow((lz - float(d.stop)) / 0.75, 2.0))
			if d.has("rush"):
				want *= 1.0 + 1.1 * exp(-pow((lz - float(d.rush)) / 2.6, 2.0))
		v = lerpf(v, want, 0.14)
		s += v * 0.1
	return _table.size() * 0.1


## Strecke zählt ab dem Anfang des dunklen Gangs.
func _point(s: float) -> Vector3:
	var l := _curve.get_baked_length()
	var q := s - HALL
	if q < 0.0:
		return Vector3(0, 0, q)
	if q > l:
		return _curve.get_point_position(_curve.point_count - 1) + Vector3(0, 0, q - l)
	return _curve.sample_baked(q, true)


func _way_at(t: float) -> float:
	var f := clampf(t * 10.0, 0.0, _table.size() - 1.001)
	var i := int(f)
	return lerpf(_table[i], _table[mini(i + 1, _table.size() - 1)], f - i)


## Platz auf dem Weg, ahead Meter vor dem Spieler.
func place_at(ahead: float) -> Transform3D:
	var s := maxf(_s + ahead, 0.0)
	var a := _point(s)
	var d := _point(s + 0.35) - _point(maxf(0.0, s - 0.35))
	var id: String = ids[clampi(int(floorf(a.z / HouseRooms.LEN)), 0, ids.size() - 1)]
	var r: Dictionary = HouseRooms.LIST[id]
	var w: float = r.get("wobble", 0.0) if a.z > 0.8 and a.z < ids.size() * HouseRooms.LEN - 0.8 else 0.0
	var up := Vector3.UP
	if w > 0.0:
		up = Vector3(sin(_t * 2.7 + a.z) * w * 0.35, 1.0, 0.0).normalized()
		a.y += (0.5 + 0.5 * sin(_t * 4.4 + a.z * 1.4)) * w
	var z := d.normalized()
	if kind == "fun" and not r.get("sit", false):
		z = Vector3(z.x, 0, z.z).normalized()
	var x := up.cross(z).normalized()
	return Transform3D(Basis(x, z.cross(x).normalized(), z), global_position + a + Vector3.UP * (0.04 if kind == "fun" else 0.1))


## Sitzt man an dieser Stelle (Rutsche)?
func sits(ahead: float) -> bool:
	var a := _point(maxf(0.0, _s + ahead))
	var i := int(floorf(a.z / HouseRooms.LEN))
	return i >= 0 and i < ids.size() and HouseRooms.LIST[ids[i]].get("sit", false) and fposmod(a.z, HouseRooms.LEN) > 1.0 and fposmod(a.z, HouseRooms.LEN) < 13.0


func name_at() -> String:
	return HouseRooms.LIST[ids[room]].name


func _ready() -> void:
	top_level = true
	global_transform = Transform3D(Basis.IDENTITY, Vector3(0, DEEP, 0))
	mat = Game.park.world.toy.duplicate()
	mat.set_shader_parameter("swept", 1.0)
	var fun: int = {"ghost": 0, "fun": 1, "fennek": 2, "iglu": 3, "temple": 4, "dreamland": 5, "wreck": 6}[kind]
	_mesh("house_hall%d" % fun, self)
	var end := _mesh("house_end%d" % fun, self)
	var fall := 0.0
	for i in ids.size() + 1:
		for s: float in [-1.0, 1.0]:
			var n := Node3D.new()
			n.position = Vector3(s * 1.32, fall, i * HouseRooms.LEN)
			add_child(n)
			var m := _mesh("house_door%d" % fun, n)
			m.scale.x = -s
			_doors.push_back({"n": n, "z": i * HouseRooms.LEN, "s": s, "a": 0.0})
		if i < ids.size():
			fall += HouseRooms.drop(ids[i])
	end.position = Vector3(0, fall, ids.size() * HouseRooms.LEN)
	var back := _mesh("house_hall%d" % fun, self)
	back.position = end.position
	back.rotation.y = PI
	_cart.light_color = Color("ffd9a8") if fun != 1 else Color("fff4e4")
	_cart.light_energy = [2.0, 0.45, 1.3, 1.2, 1.3, 1.0, 1.1][fun]
	_cart.omni_range = 7.0
	_cart.omni_attenuation = 0.9
	add_child(_cart)
	var c := CanvasLayer.new()
	c.layer = 4
	add_child(c)
	_dark.color = Color(0.04, 0.02, 0.07, 1.0)
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sign = UiKit.label("", 34, Color.WHITE, UiKit.bold)
	_sign.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_sign.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_sign.offset_top = 96
	_sign.add_theme_color_override("font_outline_color", Color(0.14, 0.08, 0.25, 0.8))
	_sign.add_theme_constant_override("outline_size", 12)
	_sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(_sign)
	c.add_child(_dark)
	_go(0.0)


func _exit_tree() -> void:
	if Game.park and is_instance_valid(Game.park.world):
		Game.park.world.inside = {}


func _mesh(id: String, parent: Node3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Catalog.mesh(id)
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.lod_bias = 5.0                   # drinnen ist alles nah, da sollen Gesichter auch auf schwachen Geräten stimmen
	parent.add_child(m)
	return m


func _base(i: int) -> Vector3:
	var y := 0.0
	for q in i:
		y += HouseRooms.drop(ids[q])
	return Vector3(0, y, i * HouseRooms.LEN)


func _open_room(i: int) -> void:
	var d: Dictionary = HouseRooms.LIST[ids[i]]
	var n := Node3D.new()
	n.position = _base(i)
	add_child(n)
	_mesh("room_" + ids[i], n)
	for l: Array in d.lamps:
		var o := OmniLight3D.new()
		o.position = l[0]
		o.light_color = l[1]
		o.light_energy = l[2] * float({"ghost": 1.35, "fun": 0.6, "fennek": 1.0, "iglu": 1.0, "temple": 1.0, "dreamland": 0.8, "wreck": 0.9}[kind])
		o.omni_range = l[3]
		o.omni_attenuation = 0.8
		n.add_child(o)
	var acts := []
	for a: Array in d.act:
		var h := Node3D.new()
		h.position = a[1]
		h.rotation_degrees = a[2]
		n.add_child(h)
		if a[0] == "me":
			var me := Actor.new("du")
			me.pose = 1
			h.add_child(me)
			me.set_process(false)
			h.scale = a[3]
		else:
			h.scale = Vector3.ONE * float(a[3])
			_mesh(a[0], h)
		acts.push_back({"n": h, "p": a[1], "r": a[2], "k": a[4], "o": a[5], "u": 0.0, "hit": false, "scl": h.scale, "wait": randf() * 2.0})
	_rooms[i] = {"n": n, "acts": acts}
	# drei von fünf Verstecken sind besetzt, bei jeder Fahrt andere
	var spots: Array = d.peek.duplicate()
	spots.shuffle()
	for q in 3:
		var gold := q == 0 and randf() < 0.35
		var h := Node3D.new()
		h.position = spots[q]
		n.add_child(h)
		_mesh(PEEK[kind] % int(gold), h)
		h.scale = Vector3.ONE * 0.01
		var e := {"n": h, "at": spots[q], "z": n.position.z + float(spots[q].z), "gold": gold, "t": 0.0, "tour": true, "ph": randf() * TAU}
		hides.push_back(e)
		fresh.push_back(e)


func _close_room(i: int) -> void:
	(_rooms[i].n as Node3D).queue_free()
	_rooms.erase(i)


## Gefangen: weg damit
func caught(e: Dictionary) -> void:
	hides.erase(e)


## Einen Augenblick weiter. t läuft von 0 bis time.
func go(t: float, dt: float) -> void:
	_t = t
	_go(dt)


func _go(dt: float) -> void:
	_s = _way_at(_t)
	var p := _point(_s)
	_z = p.z
	room = clampi(int(floorf(_z / HouseRooms.LEN)), 0, ids.size() - 1)
	# das übernächste Zimmer muss stehen, bevor die nächste Tür aufgeht, sonst sieht man ins Leere
	var far := room + (3 if _z - room * HouseRooms.LEN > HouseRooms.LEN - 6.5 else 2)
	for i in range(maxi(0, room - 1), mini(ids.size(), far)):
		if not _rooms.has(i) and (i != room - 1 or _z - i * HouseRooms.LEN < HouseRooms.LEN + 4.0):
			_open_room(i)
	for i: int in _rooms.keys():
		if i < room - 1 or i == room - 1 and _z - room * HouseRooms.LEN > 5.0:
			_close_room(i)
	_dark.color.a = maxf(1.0 - smoothstep(0.0, 0.9, _t), smoothstep(time - 0.9, time - 0.1, _t))
	var deep := _z - room * HouseRooms.LEN
	_sign.text = name_at()
	_sign.modulate.a = smoothstep(0.2, 1.0, deep) * (1.0 - smoothstep(3.6, 4.8, deep))
	_cart.position = p + Vector3(0, 2.0, 0.6)
	for d in _doors:
		var near: bool = d.z - _z < 5.6
		d.a = move_toward(d.a, 1.0 if near else 0.0, dt * 0.9)
		(d.n as Node3D).rotation.y = d.s * smoothstep(0.0, 1.0, d.a) * 1.75
		(d.n as Node3D).visible = absf(d.z - _z) < 20.0
		if near and d.s > 0.0 and not d.has("snd") and d.z - _z > 0.0:
			d["snd"] = true
			Sfx.at("door", global_position + Vector3(0, 1.5, d.z), 0.8)
	var r: Dictionary = HouseRooms.LIST[ids[room]]
	Game.park.world.inside = {"air": r.air, "night": {"ghost": 1.0, "fun": 0.3, "fennek": 0.8, "iglu": 0.7, "temple": 0.7, "dreamland": 0.5, "wreck": 0.6}[kind]}
	if r.get("music", false):
		_play_tune(dt)
	var cam := get_viewport().get_camera_3d()
	for i: int in _rooms:
		var base: Vector3 = (_rooms[i].n as Node3D).position
		for a: Dictionary in _rooms[i].acts:
			_move(a, _z - base.z, dt, cam)
	for e: Dictionary in hides.duplicate():
		if not is_instance_valid(e.n):
			hides.erase(e)
			continue
		var n: Node3D = e.n
		var ahead: float = e.z - _z
		e.t = move_toward(e.t, 1.0 if ahead < 8.0 and ahead > 0.6 else 0.0, dt * 2.6)
		n.position = (e.at as Vector3) + Vector3(0, sin(_t * 2.3 + e.ph) * 0.09, 0)
		n.scale = Vector3.ONE * maxf(0.01, 1.25 * e.t * (1.0 + sin(minf(e.t, 1.0) * PI) * 0.2))
		if cam and n.global_position.distance_to(cam.global_position) > 0.5:
			n.look_at(n.global_position * 2.0 - cam.global_position, Vector3.UP)
			n.rotate_object_local(Vector3.BACK, sin(_t * 3.1 + e.ph) * 0.14)
		if ahead < 0.0 and e.t <= 0.0:
			e["gone"] = true
			hides.erase(e)


const TUNE := [0, 4, 7, 4, 2, 5, 9, 5, 4, 7, 11, 7, 5, 4, 2, 0]

func _play_tune(dt: float) -> void:
	_beat -= dt
	if _beat <= 0.0:
		_beat = 0.38 if ids[room] in ["g_band", "n_drum"] else 0.52
		Sfx.tone(TUNE[_note % TUNE.size()], 0.32)
		_note += 1


## Bewegung eines Bewohners. z ist, wie tief der Spieler im Zimmer steckt.
func _move(a: Dictionary, z: float, dt: float, cam: Camera3D) -> void:
	var n: Node3D = a.n
	var o: Dictionary = a.o
	var p: Vector3 = a.p
	var r: Vector3 = a.r
	var ph: float = o.get("ph", 0.0)
	var w := _t * float(o.get("s", 1.0)) + ph
	# u: 0 ruht, 1 ganz da, solange man in der Nähe ist
	var gap := p.z - z
	var near: bool = gap < float(o.get("r", 3.0)) and gap > -1.6
	a.u = move_toward(a.u, 1.0 if near else 0.0, dt * float(o.get("slow", 1.0)) * 1.5)
	var u: float = a.u
	var e := smoothstep(0.0, 1.0, u)
	if near and not a.hit:
		a.hit = true
		if o.has("snd") and not a.k in ["flash", "squash"]:
			Sfx.at(o.snd, n.global_position, 0.8)
	match a.k:
		"pop", "slide":
			var spring := e + sin(e * PI) * 0.12
			n.position = p + (o.d as Vector3) * spring + Vector3(0, sin(_t * 2.6 + p.x) * float(o.get("bob", 0.07)) * e, 0)
			n.rotation.z = deg_to_rad(r.z) + sin(_t * 3.0 + p.z) * 0.08 * e
		"sway":
			n.rotation.z = deg_to_rad(r.z + sin(w) * float(o.a))
			n.rotation.x = deg_to_rad(r.x + cos(w * 0.8) * float(o.a) * 0.4)
		"wiggle":
			n.rotation.z = deg_to_rad(r.z + sin(w) * float(o.a))
		"spring":
			var q := sin(w * 2.0)
			n.position = p + Vector3(0, absf(q) * float(o.a), 0)
			n.scale = (a.scl as Vector3) * Vector3(1.0 - absf(q) * 0.06, 0.9 + absf(q) * 0.2, 1.0 - absf(q) * 0.06)
		"bow":
			n.position = p + Vector3(0, sin(_t * 1.8) * 0.08, 0)
			n.rotation.x = sin(clampf(u, 0.0, 1.0) * PI) * 0.7 if near else 0.0
			n.rotation.y = deg_to_rad(r.y) + sin(_t * 1.1) * 0.12
		"jump":
			n.position = p + Vector3(0, absf(sin(_t * 5.0)) * float(o.h) * e, 0)
			n.rotation.y = deg_to_rad(r.y) + sin(_t * 4.0) * 0.5 * e
		"bob":
			n.position = p + Vector3(0, sin(w) * float(o.a), 0)
			n.rotation.y = deg_to_rad(r.y) + sin(w * 0.6) * 0.25
		"hop":
			var q := absf(sin(w))
			n.position = p + Vector3(0, q * float(o.a), 0)
			n.scale = (a.scl as Vector3) * Vector3(1.05 - q * 0.08, 0.94 + q * 0.1, 1.05 - q * 0.08)
			n.rotation.y = deg_to_rad(r.y) + sin(w * 0.5) * 0.2
		"stir":
			n.position = p + Vector3(cos(w), 0, sin(w)) * float(o.R)
			n.rotation = Vector3(sin(w) * 0.2, 0, -cos(w) * 0.2)
		"rise":
			var q := fposmod(w, 1.0)
			n.position = p + Vector3(sin(w * 9.0) * 0.12, q * float(o.h), 0)
			n.scale = (a.scl as Vector3) * (0.4 + q) * smoothstep(1.0, 0.93, q)
		"orbit", "waltz", "stroll":
			var c := Vector3(cos(w), 0, sin(w)) * float(o.R)
			n.position = p + c + Vector3(0, sin(w * 2.0 + ph) * 0.12 if a.k == "orbit" else absf(sin(w * 3.0)) * 0.08 if a.k == "waltz" else 0.0, 0)
			n.rotation.y = -w + (0.0 if a.k != "waltz" else _t * 1.6) + (PI if float(o.get("s", 1.0)) < 0.0 else 0.0)
			n.rotation.z = deg_to_rad(r.z) + float(o.get("tilt", 0.0))
			if o.has("flap"):
				n.scale.x = (a.scl as Vector3).x * (0.62 + 0.38 * cos(_t * float(o.flap) + ph))
		"look":
			if cam and gap < 9.0:
				var to := (n.get_parent() as Node3D).to_local(cam.global_position) - p
				var side := deg_to_rad(r.y)
				var yaw := clampf(angle_difference(side, atan2(to.x, to.z)), -0.75, 0.75)
				n.rotation.y = lerp_angle(n.rotation.y, side + yaw, minf(1.0, dt * 6.0))
				n.scale.y = 0.1 if fposmod(_t + p.z, 3.7) < 0.12 else 1.0       # blinzeln
		"jaw":
			n.rotation.x = deg_to_rad(float(o.a)) * e * (0.75 + 0.25 * sin(_t * 5.0))
		"rise_up":
			n.rotation = Vector3(deg_to_rad(float(o.a)) * (1.0 - e), deg_to_rad(r.y), 0)
			n.position = p + Vector3(0, 0.06 * sin(_t * 2.0) * e, 0)
		"flash":
			a.wait -= dt * float(o.s)
			if a.wait < 0.0:
				a.wait = randf_range(1.0, 2.4)
				if absf(gap) < 9.0:
					Sfx.at(o.snd, n.global_position, 0.5)
			n.visible = a.wait < 0.32 and fposmod(a.wait, 0.12) > 0.045
			n.rotation.z = deg_to_rad(r.z) + (0.25 if fposmod(a.wait, 0.24) > 0.12 else 0.0)
		"tip":
			n.rotation = Vector3(sin(w * 1.3) * 0.05, 0, deg_to_rad(sin(w) * float(o.a)))
			n.position = p + Vector3(0, sin(w * 1.7) * 0.05, 0)
		"roll", "prop":
			n.rotation.z = w
		"spin":
			n.rotation.y = w
		"float":
			n.position = p + Vector3(sin(w * 0.4) * 0.4, sin(w) * float(o.a), 0)
			n.rotation = Vector3(sin(w) * 0.06, deg_to_rad(r.y) + sin(w * 0.5) * 0.3, cos(w * 0.8) * 0.07)
		"burst":
			# Bälle spritzen hoch, wenn man vorbeiwatet
			var q := e if near else 0.0
			n.position = p + Vector3(0, sin(q * PI) * float(o.h), 0)
			n.rotation.y = deg_to_rad(r.y) + q * 2.0
			n.scale = (a.scl as Vector3) * (1.0 + sin(q * PI) * 0.9)
		"drift":
			n.position = p + Vector3(sin(w) * float(o.R), sin(w * 1.7) * 0.7, cos(w * 0.7) * 1.4)
			n.rotation = Vector3(sin(w * 1.3) * 0.8, w, cos(w * 1.1) * 0.7)
		"squash":
			var q := exp(-pow(gap / 0.75, 2.0))
			n.scale = (a.scl as Vector3) * Vector3(1.0 + q * 0.18, 1.0 - q * 0.62, 1.0 + q * 0.18)
			if absf(gap) < 0.5 and not a.has("snd"):
				a["snd"] = true
				Sfx.at(o.snd, n.global_position, 0.9)
				if randf() < 0.6:
					Sfx.at("giggle", n.global_position, 0.6)
		"throw":
			var q := fposmod(w, 1.0)
			n.visible = q < 0.72
			var f := q / 0.72
			n.position = p.lerp(o.to, f) + Vector3(0, sin(f * PI) * float(o.h), 0)
			# Kuchen und Teller wirbeln, wer springt oder rutscht, bleibt aufrecht
			n.rotation = Vector3(deg_to_rad(r.x) - cos(f * PI) * 0.35 * signf(maxf(0.0, float(o.h))), deg_to_rad(r.y), 0) if o.get("calm", false) or float(o.h) <= 0.0 else Vector3(f * 9.0, 0, f * 4.0)
			if q < float(a.get("last", 0.0)) and absf(gap) < 7.0:
				Sfx.at("swish", n.global_position, 0.5)
			a["last"] = q
		"mirror":
			var me := n.get_child(0) as Actor
			if absf(gap) < 9.0:
				var wave: float = o.get("wave", 0.0)
				var s: Vector3 = a.scl
				n.scale = Vector3(s.x * (1.0 + sin(_t * 2.2) * wave * 0.45), s.y * (1.0 - sin(_t * 2.2) * wave * 0.25), s.z)
				# das Spiegelbild läuft mit
				n.position.z = p.z + clampf(-gap, -0.45, 0.45)
			if me:
				me.visible = absf(gap) < 9.0
