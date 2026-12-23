class_name CamRig
extends Node3D
## Drei Kameras in einer: Übersicht, Mitfahren und Spazieren.

enum { ORBIT, RIDE, WALK }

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
var park: Park
var auto_spin := 0.0
var first_person := false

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
	var k := _d * 0.00145
	var r := Vector3(cos(_y), 0, -sin(_y))
	var f := Vector3(sin(_y), 0, cos(_y))
	focus -= r * rel.x * k + f * rel.y * k * 1.35
	focus.x = clampf(focus.x, -44, 44)
	focus.z = clampf(focus.z, -44, 60)


func turn(rel: Vector2) -> void:
	yaw -= rel.x * 0.006
	pitch = clampf(pitch + rel.y * 0.005, 0.16, 1.45)


func zoom(f: float) -> void:
	dist = clampf(dist * f, 9.0, 110.0)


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
		for y in Park.N:
			for x in Park.N:
				var c := Vector2i(x, y)
				if park.is_path(c) and Park.pos_of(c).distance_to(focus) < best:
					best = Park.pos_of(c).distance_to(focus)
					player.pos = Park.pos_of(c)
	walk_yaw = 0.0
	walk_pitch = -0.22
	_begin(WALK)


func _begin(m: int) -> void:
	_blend_from = cam.global_transform
	_blend = 0.0
	mode = m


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
	var t: Transform3D
	var fov := 45.0
	match mode:
		ORBIT:
			var key := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
			key += Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
			if key != Vector2.ZERO:
				pan(-key.limit_length(1.0) * dt * 900.0)
			var q := float(Input.is_physical_key_pressed(KEY_E)) - float(Input.is_physical_key_pressed(KEY_Q))
			yaw += q * dt * 1.6 + auto_spin * dt
			if follow and follow.state != Guest.GONE:
				focus = follow.pos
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
			fov = _seat_fov(ride)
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
			park.crowd.first_person = riding and not player.ride is BumperCrabs or first_person and player.state != Guest.SIT
			if riding:
				t = _seat_view(player.ride, player.seat)
				fov = _seat_fov(player.ride)
				player.ride.drive = key
			else:
				var b := Basis(Vector3.UP, walk_yaw) * Basis(Vector3.RIGHT, walk_pitch)
				var head := player.pos + Vector3.UP * 1.05
				if first_person and player.state in [Guest.FREE, Guest.EMOTE]:
					t = Transform3D(b, head)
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
	if _blend < 1.0:
		_blend = minf(1.0, _blend + dt * 1.6)
		var e := smoothstep(0.0, 1.0, _blend)
		t = Transform3D(Basis(_blend_from.basis.get_rotation_quaternion().slerp(t.basis.get_rotation_quaternion(), e)), _blend_from.origin.lerp(t.origin, e))
	cam.global_transform = t
	cam.fov = lerpf(cam.fov, fov, minf(1.0, dt * 5.0))


func _keys() -> Vector2:
	var k := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	k += Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	return (k + stick * Vector2(1, -1)).limit_length(1.0) if mode == RIDE else k.limit_length(1.0)


func _seat_view(r: Ride, i: int) -> Transform3D:
	var s := r.seat_transform(i).orthonormalized()
	var b := s.basis * Basis(Vector3.UP, PI + look.x) * Basis(Vector3.RIGHT, look.y - (0.22 if r is BumperCrabs else 0.0))
	var o := s.origin + s.basis * r.cam_off
	if r.level > 1 and r.state == Ride.RUN:
		# Fahrtwind rüttelt an der Kamera
		var q := (clampf(r.speed / 12.0, 0.0, 1.0) * 0.022 * (r.level - 1) + r.turbo * 0.025)
		var t := Game.gtime * 31.0
		o += s.basis * Vector3(sin(t) * q, sin(t * 1.37 + 1.0) * q, 0)
	return Transform3D(b, o)


func _seat_fov(r: Ride) -> float:
	if r is Coaster and r.state == Ride.RUN:
		return 70.0 + (r as Coaster).track.speed_at((r as Coaster).s) * 0.9
	if r.level > 1 and r.state == Ride.RUN:
		return 72.0 + clampf(r.speed * 0.9, 0.0, 13.0) * (0.6 + 0.4 * (r.level - 1)) + r.turbo * 12.0
	return 72.0


## Welche Bahn fährt der Spieler gerade?
func riding() -> Ride:
	if mode == RIDE and ride and is_instance_valid(ride):
		return ride
	return player.ride if player and player.state == Guest.RIDE else null


func drag_look(rel: Vector2) -> void:
	if mode == RIDE or (player and player.state == Guest.RIDE):
		look.x = clampf(look.x + rel.x * 0.005, -2.6, 2.6)
		look.y = clampf(look.y + rel.y * 0.005, -1.0, 1.0)
	elif mode == WALK:
		walk_yaw -= rel.x * 0.006
		walk_pitch = clampf(walk_pitch - rel.y * 0.004, -1.1, 0.5)
