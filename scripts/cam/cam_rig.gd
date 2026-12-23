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
var walk_pos := Vector3(0, 0, 37)
var walk_yaw := PI
var walk_pitch := -0.05
var walk_btn := false
var follow: Guest
var park: Park
var auto_spin := 0.0

var _f := Vector3(0, 0, 18)
var _y := 0.35
var _p := 0.72
var _d := 42.0
var _blend := 1.0
var _blend_from := Transform3D.IDENTITY
var _bob := 0.0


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
	walk_pos = Vector3(0, 0, 37)
	walk_yaw = PI
	_begin(WALK)


func _begin(m: int) -> void:
	_blend_from = cam.global_transform
	_blend = 0.0
	mode = m


func stop_special() -> void:
	if ride and is_instance_valid(ride):
		ride.player_seat = -1
	ride = null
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
			var s := ride.seat_transform(seat).orthonormalized()
			var b := s.basis * Basis(Vector3.UP, PI + look.x) * Basis(Vector3.RIGHT, look.y)
			t = Transform3D(b, s.origin + s.basis * ride.cam_off)
			fov = 72.0
			if ride is Coaster and ride.state == Ride.RUN:
				fov = 70.0 + (ride as Coaster).track.speed_at((ride as Coaster).s) * 0.9
			if ride.state == Ride.RUN:
				Game.ride_seen = true
			Sfx.listener = t.origin
			Sfx.reach = 14.0
		WALK:
			var key := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
			key += Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
			if walk_btn:
				key.y -= 1.0
			key = key.limit_length(1.0)
			var v := Basis(Vector3.UP, walk_yaw + PI) * Vector3(key.x, 0, key.y) * 4.6 * dt
			for a: Vector3 in [Vector3(v.x, 0, 0), Vector3(0, 0, v.z)]:
				var n := walk_pos + a
				var b := park.building_at(Park.cell_of(n + a.normalized() * 0.4))
				if absf(n.x) < 39.6 and n.z > -39.6 and n.z < 39.6 and (b == null or b.def.cat == "deco" and b.def.h < 1.2):
					walk_pos = n
			_bob += v.length() * 2.6
			t = Transform3D(Basis(Vector3.UP, walk_yaw + PI) * Basis(Vector3.RIGHT, walk_pitch), walk_pos + Vector3.UP * (1.35 + sin(_bob) * 0.035))
			fov = 65.0
			Sfx.listener = walk_pos
			Sfx.reach = 14.0
	if _blend < 1.0:
		_blend = minf(1.0, _blend + dt * 1.6)
		var e := smoothstep(0.0, 1.0, _blend)
		t = Transform3D(Basis(_blend_from.basis.get_rotation_quaternion().slerp(t.basis.get_rotation_quaternion(), e)), _blend_from.origin.lerp(t.origin, e))
	cam.global_transform = t
	cam.fov = lerpf(cam.fov, fov, minf(1.0, dt * 5.0))


func drag_look(rel: Vector2) -> void:
	if mode == RIDE:
		look.x = clampf(look.x + rel.x * 0.005, -2.6, 2.6)
		look.y = clampf(look.y + rel.y * 0.005, -1.0, 1.0)
	elif mode == WALK:
		walk_yaw += rel.x * 0.005
		walk_pitch = clampf(walk_pitch + rel.y * 0.005, -1.0, 1.2)
