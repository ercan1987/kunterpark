class_name BumperCrabs
extends Ride
## Krabbenscooter: Autoscooter. Sitzt der Spieler drin, lenkt er selbst (drive).

class Car:
	var node: Node3D
	var pos := Vector2.ZERO
	var vel := Vector2.ZERO
	var yaw := 0.0
	var goal := Vector2.ZERO
	var t := 0.0
	var home := Vector2.ZERO
	var y := 0.0                  ## Flughöhe nach einem Super-Rempler
	var vy := 0.0
	var roll := 0.0
	var spin := 0.0

const HX := 4.05
const HZ := 3.05
var bumps := 0                     ## Rempler des Spielers
var _cars: Array[Car] = []


func _build() -> void:
	steer = "Lenken: W A S D, Pfeile oder ziehen"
	cam_off = Vector3(0, 1.75, -1.9)
	part("bumper_base")
	for i in 8:
		var c := Car.new()
		c.node = Node3D.new()
		add_child(c.node)
		part("bumper_car%d" % (i % 4), c.node)
		c.home = Vector2(-3.45 + (i % 4) * 2.3, 1.9 if i < 4 else -1.6)
		c.pos = c.home
		_cars.push_back(c)
		seat(c.node, Vector3(0, 0.24, -0.12))
	_place()


func _place() -> void:
	for c in _cars:
		c.node.basis = Basis(Vector3.UP, c.yaw) * Basis(Vector3.RIGHT, c.roll)
		c.node.position = Vector3(c.pos.x, 0.16 + c.y, c.pos.y - 1.0) + Vector3.UP * 0.5 - c.node.basis * (Vector3.UP * 0.5)


func _run(dt: float) -> void:
	pw = smoothstep(0.0, 1.0, run_t) * smoothstep(0.0, 1.5, duration - run_t)
	for i in _cars.size():
		var c := _cars[i]
		var gas := 0.0
		if riders[i] == null and player_seat != i:
			c.vel *= exp(-dt * 2.0)
		elif i == player_index():
			c.yaw -= drive.x * dt * 2.7 * (1.0 if drive.y >= 0.0 else -1.0)
			gas = drive.y * 7.5 * _by(1.0, 1.4, 1.7)
		else:
			c.t -= dt
			if c.t <= 0.0 or c.pos.distance_to(c.goal) < 0.8:
				c.t = randf_range(1.0, 2.8)
				c.goal = _cars.pick_random().pos if randf() < 0.55 else Vector2(randf_range(-HX, HX), randf_range(-HZ, HZ))
			var w := c.goal - c.pos
			var a := angle_difference(c.yaw, atan2(w.x, w.y))
			c.yaw += clampf(a, -1.0, 1.0) * dt * 2.6
			gas = 5.2 * maxf(0.25, cos(a)) * _by(1.0, 1.3, 1.5)
		_flight(c, dt)
		c.vel += Vector2(sin(c.yaw), cos(c.yaw)) * gas * dt * pw
		c.vel *= exp(-dt * 1.7)
		c.pos += c.vel * dt
		if absf(c.pos.x) > HX:
			c.pos.x = signf(c.pos.x) * HX
			c.vel.x *= -0.7
		if absf(c.pos.y) > HZ:
			c.pos.y = signf(c.pos.y) * HZ
			c.vel.y *= -0.7
	arms_up = false
	for i in _cars.size():
		for j in range(i + 1, _cars.size()):
			var a := _cars[i]
			var b := _cars[j]
			var d := b.pos - a.pos
			var l := d.length()
			if l < 1.5 and l > 0.001 and absf(a.y - b.y) < 0.9:
				d /= l
				a.pos -= d * (1.5 - l) * 0.5
				b.pos += d * (1.5 - l) * 0.5
				var hit := (a.vel - b.vel).dot(d)
				if hit > 0.0:
					a.vel -= d * hit * 1.1
					b.vel += d * hit * 1.1
					if hit > 1.0:
						a.yaw += randf_range(-0.4, 0.4)
						b.yaw += randf_range(-0.4, 0.4)
						_launch(a, hit)
						_launch(b, hit)
						Sfx.at("boing", global_transform * a.node.position, minf(0.8, hit * 0.2))
						if player_index() in [i, j]:
							bumps += 1
	_place()


## Super: Rempler lassen die Krabben hüpfen. Mega: Sie fliegen im hohen Bogen und schlagen Saltos.
func _launch(c: Car, hit: float) -> void:
	if level == 1 or c.y > 0.0 or c.vy > 0.0:
		return
	c.vy = minf(_by(0.0, 3.6, 7.2), 1.2 + hit * _by(0.0, 1.2, 2.2))
	c.spin = TAU / (2.0 * c.vy / 9.0) * (1.0 if randf() < 0.5 else -1.0) if level == 3 and c.vy > 3.5 else 0.0
	Fx.burst(park, global_transform * c.node.position + Vector3.UP * 0.4, "stars")


func _flight(c: Car, dt: float) -> void:
	if c.y <= 0.0 and c.vy <= 0.0:
		return
	c.vy -= 9.0 * dt
	c.y += c.vy * dt
	c.roll += c.spin * dt
	if c.y <= 0.0:
		c.y = 0.0
		c.vy = 0.0
		c.spin = 0.0
		c.roll = 0.0


func player_index() -> int:
	if player_seat >= 0:
		return player_seat
	for i in riders.size():
		if riders[i] != null and riders[i].is_player:
			return i
	return -1


func _idle(dt: float) -> void:
	if state == LOAD:
		var k := minf(1.0, dt * 2.0)
		for c in _cars:
			c.vel = Vector2.ZERO
			c.y = 0.0
			c.vy = 0.0
			c.roll = 0.0
			c.spin = 0.0
			c.pos = c.pos.lerp(c.home, k)
			c.yaw = lerp_angle(c.yaw, 0.0, k)
		_place()
