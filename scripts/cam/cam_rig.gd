class_name CamRig
extends Node3D
## Drei Kameras in einer: Übersicht, Mitfahren und Spazieren.

enum { ORBIT, RIDE, WALK, SCENE }

var cam := Camera3D.new()
var mode := ORBIT
var focus := Vector3(0, 0, 18)
var yaw := 0.35
var pitch := 0.72
var dist := 42.0
var ride: Ride
var seat := 0
var look := Vector2.ZERO
var player: PlayerGuest            ## eigene Figur im Besuchermodus
var walk_yaw := 0.0
var walk_pitch := -0.22
var stick := Vector2.ZERO          ## Daumen-Steuerung, x rechts, y vorwärts
var _cam_d := 3.4
var follow: Guest
var follow_helper: Staff.Helper
var park: Park
var auto_spin := 0.0
var first_person := false
var scene_eye := Vector3.ZERO      ## Kamera in Szenen der Geschichte: steht ruhig und gleitet nur sanft
var scene_at := Vector3.ZERO
var scene_fov := 34.0
var _rush := 0.0
var _rate := Vector3.ZERO
var _was_at := Vector3.ZERO
var _s_eye := Vector3.ZERO
var _s_at := Vector3.ZERO

var _f := Vector3(0, 0, 18)
var _y := 0.35
var _p := 0.72
var _d := 42.0
var _blend := 1.0
var _blend_from := Transform3D.IDENTITY


func _ready() -> void:
	cam.fov = 45
	cam.near = 0.15
	cam.far = 900
	add_child(cam)
	cam.make_current()


func jump(f: Vector3, y: float, p: float, d: float) -> void:
	focus = f
	yaw = y
	pitch = p
	dist = d
	_f = f
	_y = y
	_p = p
	_d = d


func ground(screen: Vector2, y := 0.0) -> Vector3:
	var o := cam.project_ray_origin(screen)
	var d := cam.project_ray_normal(screen)
	if d.y > -0.01:
		d.y = -0.01
	return o + d * ((y - o.y) / d.y)


func pan(rel: Vector2) -> void:
	follow = null
	follow_helper = null
	var k := _d * 0.00145
	var r := Vector3(cos(_y), 0, -sin(_y))
	var f := Vector3(sin(_y), 0, cos(_y))
	focus -= r * rel.x * k + f * rel.y * k * 1.35
	var g := Island.GROW[Park.land] * 2.0
	focus.z = clampf(focus.z, -44 - g * 2.0, 88)
	var wide := maxf(44.0 + g, 62.0) if focus.z > 42.0 else 44.0 + g
	focus.x = clampf(focus.x, -wide, wide)


func turn(rel: Vector2) -> void:
	yaw -= rel.x * 0.006
	pitch = clampf(pitch + rel.y * 0.005, 0.16, 1.45)


func zoom(f: float) -> void:
	dist = clampf(dist * f, 9.0, 110.0 + Island.GROW[Park.land] * 5.0)


func start_ride(r: Ride) -> void:
	stop_special()
	ride = r
	seat = r._next_free()
	if seat < 0 or r is Coaster or r is WhaleSwing:
		seat = 1 if r is WhaleSwing else 0
	r.player_seat = seat
	look = Vector2.ZERO
	_begin(RIDE)


func start_walk() -> void:
	stop_special()
	player = park.crowd.enter_player()
	if focus.z < 37.0:
		# dort einsteigen, wo man gerade hinschaut, sonst am Tor
		var best := 7.0
		for i in Park.N * Park.N:
			if park.path[i]:
				var c := Park.at_ix(i)
				if Park.pos_of(c).distance_to(focus) < best:
					best = Park.pos_of(c).distance_to(focus)
					player.pos = Park.pos_of(c)
	walk_yaw = 0.0
	walk_pitch = -0.22
	_begin(WALK)


## Szene zeigen. cut: sofort dort sein (dabei ist das Bild abgedunkelt), sonst langsam hingleiten.
func film(eye: Vector3, at: Vector3, fov: float, cut: bool) -> void:
	if mode != SCENE:
		stop_special()
		mode = SCENE
		_blend = 1.0
		cut = true
	scene_eye = eye
	scene_at = at
	scene_fov = fov
	if cut:
		_s_eye = eye
		_s_at = at
		cam.fov = fov


func end_film(f: Vector3, y: float, p: float, d: float) -> void:
	mode = ORBIT
	_blend = 1.0
	jump(f, y, p, d)
	cam.fov = 45.0


func _begin(m: int) -> void:
	_blend_from = cam.global_transform
	_blend = 0.0
	mode = m
	_seen = null


func stop_special() -> void:
	if ride and is_instance_valid(ride):
		ride.player_seat = -1
		ride.drive = Vector2.ZERO
	ride = null
	if player:
		focus = player.pos
		park.crowd.leave_player()
		player = null
	if mode != ORBIT:
		_begin(ORBIT)


func _process(dt: float) -> void:
	dt = minf(dt, 0.1)
	_dt = dt
	var t: Transform3D
	var fov := 45.0
	match mode:
		ORBIT:
			var key := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
			key += Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
			if get_viewport().gui_get_focus_owner() is LineEdit:      # beim Tippen fährt die Kamera nicht mit
				key = Vector2.ZERO
			if key != Vector2.ZERO:
				pan(-key.limit_length(1.0) * dt * 900.0)
			var q := float(Input.is_physical_key_pressed(KEY_E)) - float(Input.is_physical_key_pressed(KEY_Q))
			if get_viewport().gui_get_focus_owner() is LineEdit:
				q = 0.0
			yaw += q * dt * 1.6 + auto_spin * dt
			if follow and follow.state != Guest.GONE:
				focus = follow.pos
			elif follow_helper:
				focus = follow_helper.pos
			var k := 1.0 - exp(-dt * 11.0)
			_f = _f.lerp(focus, k)
			_y = lerpf(_y, yaw, k)
			_p = lerpf(_p, pitch, k)
			_d = lerpf(_d, dist, k)
			var dir := Vector3(sin(_y) * cos(_p), sin(_p), cos(_y) * cos(_p))
			var eye := _f + dir * _d + Vector3.UP * 0.8
			t = Transform3D(Basis.IDENTITY, eye).looking_at(_f + Vector3.UP * 0.8, Vector3.UP)
			Sfx.listener = _f
			Sfx.reach = clampf(_d, 14.0, 70.0)
		RIDE:
			if ride == null or not is_instance_valid(ride):
				stop_special()
				return
			t = _seat_view(ride, seat)
			fov = 72.0
			ride.drive = _keys() * Vector2(1, -1)
			if ride.state == Ride.RUN:
				Game.stats["rides"] = maxi(1, int(Game.stats.get("rides", 0)))
			Sfx.listener = t.origin
			Sfx.reach = 14.0
		WALK:
			if player == null:
				stop_special()
				return
			var key := (_keys() * Vector2(1, -1) + stick).limit_length(1.0)
			player.cam_yaw = walk_yaw
			player.move = key
			var riding := player.state == Guest.RIDE and player.ride != null
			if not riding:
				_seen = null
				look = Vector2.ZERO
			park.crowd.first_person = riding and not player.ride is BumperCrabs or first_person and player.state != Guest.SIT
			if riding:
				t = _seat_view(player.ride, player.seat)
				fov = 72.0
				player.ride.drive = key
			else:
				var b := Basis(Vector3.UP, walk_yaw) * Basis(Vector3.RIGHT, walk_pitch)
				var head := player.pos + Vector3.UP * 1.05
				if first_person and player.state in [Guest.FREE, Guest.EMOTE]:
					if player.bite_t > 0.0:     # beim Essen kurz auf die Hände schauen
						b = b * Basis(Vector3.RIGHT, -0.62 * sin(clampf(player.bite_t / player.bite_len(), 0.0, 1.0) * PI))
					t = Transform3D(b, head - Basis(Vector3.UP, walk_yaw) * Vector3(0, 0, -0.06))
					fov = 65.0
				else:
					var want := 3.7
					# Kamera nicht in Gebäude stecken
					for i in range(1, 9):
						var q := head + Vector3.UP * 0.35 + b.z * 3.7 * i / 8.0
						var o := park.building_at(Park.cell_of(q))
						if q.y < 0.25 or (o != null and o.def.cat != "deco" and q.y < minf(float(o.def.h), 4.0)):
							want = maxf(1.9, 3.7 * (i - 1) / 8.0)
							break
					_cam_d = lerpf(_cam_d, want, minf(1.0, dt * (12.0 if want < _cam_d else 3.0)))
					t = Transform3D(b, head + Vector3.UP * 0.35 + b.z * _cam_d)
					fov = 60.0
			Sfx.listener = player.pos
			Sfx.reach = 14.0
		SCENE:
			var k := 1.0 - exp(-dt * 1.7)
			_s_eye = _s_eye.lerp(scene_eye, k)
			_s_at = _s_at.lerp(scene_at, k)
			t = Transform3D(Basis.IDENTITY, _s_eye).looking_at(_s_at, Vector3.UP)
			fov = scene_fov
			Sfx.listener = _s_at
			Sfx.reach = 14.0
	Sfx.aboard = ride if mode == RIDE else player.ride if mode == WALK and player and player.state == Guest.RIDE else null
	# Schnelle Bahnen: Bei hohem Tempo weitet sich das Bild, und der Wagen zittert ein wenig
	if Ride.wild and fov == 72.0 and dt > 0.0:
		var go := t.origin.distance_to(_was_at) / dt
		_rush = lerpf(_rush, clampf((go - 7.0) * 1.15, 0.0, 24.0) if go < 60.0 else _rush, minf(1.0, dt * 3.0))
		fov += _rush
		if not Look.calm:
			var z := Game.gtime * 31.0
			t.origin += t.basis * Vector3(sin(z * 1.3), sin(z * 1.9 + 1.0), 0) * _rush * 0.0007
	else:
		_rush = 0.0
	_was_at = t.origin
	if _blend < 1.0:
		_blend = minf(1.0, _blend + dt * 1.6)
		var e := smoothstep(0.0, 1.0, _blend)
		t = Transform3D(Basis(_blend_from.basis.get_rotation_quaternion().slerp(t.basis.get_rotation_quaternion(), e)), _blend_from.origin.lerp(t.origin, e))
	cam.global_transform = t
	cam.fov = lerpf(cam.fov, fov, minf(1.0, dt * 5.0))
	RenderingServer.global_shader_parameter_set("focus", _f if mode == ORBIT else player.pos + Vector3.UP if player and mode == WALK else t.origin - t.basis.z * 0.5)
	RenderingServer.global_shader_parameter_set("walker", player.pos if player else Vector3(0, -999, 0))


func _keys() -> Vector2:
	var k := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	k += Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	return (k + stick * Vector2(1, -1)).limit_length(1.0) if mode == RIDE else k.limit_length(1.0)


var _dt := 0.016
var _eye := Vector3.ZERO
var _head := 0.0                   ## Blickrichtung (ruhiger Blick und Bahnen, die sich um sich selbst drehen)
var _last_yaw := 0.0
var _whirl := 0.0                  ## wie schnell sich der Sitz dreht
var _nod := 0.0
var _seen: Ride
var _jumps := 0
var _q := Quaternion.IDENTITY      ## so sitzt man gerade im Wagen
var _was := Vector3.ZERO           ## wo der Sitz im letzten Bild war
var _vel := Vector3.ZERO           ## wohin die Fahrt gerade geht
var _idle_look := 0.0
var _slip := Vector3.ZERO          ## gleicht kleine Sprünge des Sitzes aus (Leiter, Rutschenkante)
const TURN := 3.9                  ## schneller dreht sich der Blick nie, in Bogenmaß je Sekunde


## Blick beim Mitfahren: Die Kamera sitzt fest im Wagen, ein Stück hinter dem eigenen Kopf, und
## zeigt immer genau dorthin, wohin es gerade geht, auch kopfüber im Looping.
func _seat_view(r: Ride, i: int) -> Transform3D:
	if r.jumped != _jumps:             # durch die Tür in die Innenwelt oder zurück
		_jumps = r.jumped
		_seen = null
		_blend = 1.0
	if Look.calm or r is BumperCrabs:
		return _calm_view(r, i)
	var s := r.eye_seat(i).orthonormalized()
	var dt := _dt
	var fresh := _seen != r
	if fresh:
		_seen = r
		_was = s.origin
		_vel = Vector3.ZERO
		_rate = Vector3.ZERO
		_slip = Vector3.ZERO
		_nod = 0.0
		_head = atan2(s.basis.z.x, s.basis.z.z)
	var live := dt > 0.0 and Game.speed > 0.0
	if live:
		var v := (s.origin - _was) / (dt * Game.speed)
		_was = s.origin
		# Ein Sprung ist, was plötzlich kommt. Gleichmäßig schnell ist nur schnell, da darf die Kamera nicht hinterherhängen
		var steady := v.distance_to(_rate) < 10.0
		_rate = v
		if v.length() < 14.0 or steady:
			_vel = _vel.lerp(v, 1.0 - exp(-dt * 9.0))
		elif v.length() * dt * Game.speed < 3.0:
			_slip -= v * dt * Game.speed
		_slip = _slip.lerp(Vector3.ZERO, 1.0 - exp(-dt * 5.0))
	var up := s.basis.y
	var f := s.basis.z
	if r.whirls:
		# Tassen und Co. drehen sich um sich selbst: Hier zählt, wohin die Reise geht
		var h := Vector2(_vel.x, _vel.z).length()
		if live and h > 0.12:
			var err := angle_difference(_head, atan2(_vel.x, _vel.z))
			_head = wrapf(_head + clampf(err * 5.0, -2.4, 2.4) * smoothstep(0.12, 0.6, h) * dt, -PI, PI)
		f = Vector3(sin(_head), 0, cos(_head))
	f = (f - up * f.dot(up)).normalized()
	var q := Basis(up.cross(f).normalized(), up, f).get_rotation_quaternion()
	# nur ganz kleine Stöße schlucken, sonst hinkt der Blick der Fahrt hinterher
	var gap := _q.angle_to(q)
	_q = q if fresh or gap < 0.0005 else _q.slerp(q, minf(1.0 - exp(-dt * 24.0), TURN * maxf(1.0, Game.speed) * dt / gap))
	var b := Basis(_q)
	# Wer steigt oder sinkt, ohne dass sich der Sitz neigt, schaut trotzdem ein Stück mit
	var want := 0.0
	if r.nods and _vel.length() > 0.05:
		want = (_vel.y / _vel.length()) * smoothstep(0.15, 1.0, _vel.length()) * (0.2 if _vel.y > 0.0 else 0.4)
	_nod = lerpf(_nod, want, 1.0 - exp(-dt * 3.0))
	# Nach dem Umschauen geht der Blick von allein wieder nach vorn
	_idle_look += dt
	if _idle_look > 1.6:
		look = look.lerp(Vector2.ZERO, 1.0 - exp(-dt * 2.2))
	return Transform3D(b * Basis(Vector3.UP, PI + look.x) * Basis(Vector3.RIGHT, look.y + _nod + r.cam_tilt), s.origin + _slip + b * r.cam_off)


## Ruhiger Blick (Einstellungen) und Autoscooter: Der Horizont bleibt immer waagerecht. Die Kamera
## folgt der Fahrtrichtung nur langsam und schaut beim Kreiseln einfach in die Ferne.
func _calm_view(r: Ride, i: int) -> Transform3D:
	var s := r.eye_seat(i).orthonormalized()
	var f := s.basis.z
	var yaw_ := atan2(f.x, f.z)
	var dt := _dt
	if _seen != r:
		_seen = r
		_head = yaw_
		_last_yaw = yaw_
		_whirl = 0.0
		_nod = 0.0
		_eye = s * r.cam_off
	var flat := Vector2(f.x, f.z).length()
	if dt > 0.0 and Game.speed > 0.0:
		_whirl = lerpf(_whirl, absf(angle_difference(_last_yaw, yaw_)) / dt, minf(1.0, dt * 2.5))
		_last_yaw = yaw_
		var trust := smoothstep(0.95, 0.5, _whirl) * smoothstep(0.35, 0.7, flat) * smoothstep(0.0, 0.4, s.basis.y.y)
		if r is BumperCrabs:
			trust = 1.0
		var err := angle_difference(_head, yaw_)
		_head = wrapf(_head + clampf(err * 1.8, -0.6, 0.6) * trust * dt, -PI, PI)
		_nod = lerpf(_nod, clampf(asin(clampf(f.y, -1.0, 1.0)), -0.5, 0.5) * 0.3, minf(1.0, dt * 1.6))
	var b := Basis(Vector3.UP, _head + PI + look.x) * Basis(Vector3.RIGHT, look.y + _nod - (0.22 if r is BumperCrabs else 0.0))
	# Stöße und kleine Hüpfer schluckt die Kamera
	var eye := s.origin + s.basis.y * r.cam_off.y + Basis(Vector3.UP, _head) * Vector3(r.cam_off.x, 0, r.cam_off.z)
	if eye.distance_to(_eye) > 4.0:
		_eye = eye
	_eye.y = lerpf(_eye.y, eye.y, 1.0 - exp(-dt * 7.0))
	_eye.x = lerpf(_eye.x, eye.x, 1.0 - exp(-dt * 16.0))
	_eye.z = lerpf(_eye.z, eye.z, 1.0 - exp(-dt * 16.0))
	if Ride.wild:                        # bei hohem Tempo nicht hinterherhängen
		_eye = eye + (_eye - eye).limit_length(0.7)
	return Transform3D(b, _eye)


## Welche Bahn fährt der Spieler gerade?
func riding() -> Ride:
	if mode == RIDE and ride and is_instance_valid(ride):
		return ride
	return player.ride if player and player.state == Guest.RIDE else null


func drag_look(rel: Vector2) -> void:
	if mode == RIDE or (player and player.state == Guest.RIDE):
		_idle_look = 0.0
		look.x = clampf(look.x - rel.x * 0.005, -2.6, 2.6)
		look.y = clampf(look.y - rel.y * 0.005, -1.0, 1.0)
	elif mode == WALK:
		walk_yaw -= rel.x * 0.006
		walk_pitch = clampf(walk_pitch - rel.y * 0.004, -1.1, 0.5)
