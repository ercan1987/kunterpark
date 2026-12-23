class_name MiniGame
extends Control
## Die vier Spielbuden zum Selberspielen. Zeichnet sich selbst und meldet am Ende den Preis.

signal finished(prize: Dictionary)

var kind := "game_ducks"
var level := 1.0
var _t := 0.0
var _left := 18.0
var _score := 0
var _need := 6
var _over := false
var _msg := ""
var _ducks: Array = []
var _cans: Array = []
var _ball := {}
var _balls := 3
var _angle := 0.0
var _spin := 0.0
var _bar := 0.0
var _tries := 3
var _weight := 0.0
var _weight_v := 0.0
var _best := 0.0
var _splash: Array = []

const PRIZES := [{"t": "Niete", "money": 0}, {"t": "8", "money": 8}, {"t": "Hut", "hat": true, "win": true}, {"t": "3", "money": 3}, {"t": "20", "money": 20, "win": true}, {"t": "Bär", "plush": true, "win": true}, {"t": "5", "money": 5}, {"t": "50", "money": 50, "win": true}]
const COLS := [Color("c9c3d8"), Color("4fc3f7"), Color("b388ff"), Color("ffe08a"), Color("7ed957"), Color("ff8ac5"), Color("ffb36b"), Color("ff6b6b")]


func setup(k: String, l: float) -> void:
	kind = k
	level = l
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	match kind:
		"game_ducks":
			_need = mini(12, 5 + int(level * 1.5))
			for i in 9:
				_spawn_duck(randf())
		"game_cans":
			for r in 3:
				for i in 3 - r:
					_cans.push_back({"p": Vector2((i - (2 - r) * 0.5) * 92.0, -r * 104.0), "hit": 0.0, "v": Vector2.ZERO, "c": COLS[[7, 4, 1][(r + i) % 3]]})


func _spawn_duck(x := -0.1) -> void:
	_ducks.push_back({"x": x, "row": randi() % 3, "v": randf_range(0.11, 0.2) * (0.9 + level * 0.14), "gold": randf() < 0.14, "got": -1.0})


func title() -> String:
	return Catalog.item(kind).name


func _c() -> Vector2:
	return size * 0.5 + Vector2(0, 10)


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_t += dt
	match kind:
		"game_ducks":
			if not _over:
				_left -= dt
				if _left <= 0.0:
					_end(_score >= _need, "%d Enten geangelt!" % _score, {"money": _score, "plush": _score >= _need})
			for d: Dictionary in _ducks.duplicate():
				if d.got >= 0.0:
					d.got += dt * 1.8
					if d.got > 1.0:
						_ducks.erase(d)
						_spawn_duck()
				else:
					d.x += d.v * dt
					if d.x > 1.12:
						d.x = -0.12
		"game_cans":
			if not _ball.is_empty():
				_ball.t += dt * 2.6
				if _ball.t >= 1.0:
					_impact(_ball.to)
					_ball = {}
			for c: Dictionary in _cans:
				if c.hit > 0.0:
					c.hit += dt
					c.v.y += 1500.0 * dt
					c.p += c.v * dt
		"game_wheel":
			if _spin > 0.0:
				_angle += _spin * dt
				_spin = maxf(0.0, _spin - dt * (1.1 + _spin * 0.32))
				if _spin <= 0.0:
					var i := posmod(int(floor(-_angle / (TAU / 8.0))), 8)
					var p: Dictionary = PRIZES[i]
					_end(p.get("win", false), "Leider eine Niete!" if p.t == "Niete" else "Gewonnen: %s!" % (p.t if p.has("hat") or p.has("plush") else p.t + " Münzen"), p)
		"game_strong":
			_bar = 0.5 - 0.5 * cos(_t * (3.0 + level * 0.7))
			if _weight_v != 0.0 or _weight > 0.0:
				_weight += _weight_v * dt
				_weight_v -= 2.6 * dt
				if _weight <= 0.0:
					_weight = 0.0
					_weight_v = 0.0
					if _tries <= 0 and not _over:
						_end(_best >= 0.92, "Kling! Ganz oben!" if _best >= 0.92 else "Bis %d von 100!" % int(_best * 100), {"money": int(_best * 10), "plush": _best >= 0.92})
	for s: Dictionary in _splash.duplicate():
		s.t += dt * 2.0
		if s.t > 1.0:
			_splash.erase(s)
	queue_redraw()


func _end(win: bool, text: String, prize: Dictionary) -> void:
	if _over:
		return
	_over = true
	_msg = text
	var p := prize.duplicate()
	p["win"] = win
	Sfx.ui("fanfare" if win else "coin")
	await get_tree().create_timer(2.2).timeout
	finished.emit(p)


func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or _over:
		return
	press(e.position)


func press(p: Vector2) -> void:
	match kind:
		"game_ducks":
			var best := {}
			var bd := 70.0
			for d: Dictionary in _ducks:
				var q := _duck_pos(d)
				if d.got < 0.0 and q.distance_to(p) < bd:
					bd = q.distance_to(p)
					best = d
			_splash.push_back({"p": p, "t": 0.0})
			if not best.is_empty():
				best.got = 0.0
				_score += 3 if best.gold else 1
				Sfx.ui("star" if best.gold else "pop")
			else:
				Sfx.ui("bubble", 0.4)
		"game_cans":
			if _ball.is_empty() and _balls > 0:
				_balls -= 1
				_ball = {"to": _aim(), "t": 0.0}
				Sfx.ui("boing", 0.4)
		"game_wheel":
			if _spin <= 0.0:
				_spin = randf_range(9.0, 14.0)
				Sfx.ui("clack")
		"game_strong":
			if _weight_v == 0.0 and _tries > 0:
				_tries -= 1
				_best = maxf(_best, _bar)
				_weight_v = sqrt(2.0 * 2.6 * maxf(0.03, _bar))
				Sfx.ui("place")
				if _bar >= 0.92:
					Sfx.ui("bell")


# --- Zeichnen ---------------------------------------------------------------------

func _box(r: Rect2, c: Color, rad := 26) -> void:
	draw_style_box(UiKit.box(c, rad, 0, false), r)


func _text(p: Vector2, s: String, fs: int, c := UiKit.INK) -> void:
	var w := UiKit.bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(UiKit.bold, p - Vector2(w * 0.5, -fs * 0.35), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)


func _pic(n: String, p: Vector2, s: float, mod := Color.WHITE) -> void:
	draw_texture_rect(Catalog.icon(n), Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s)), false, mod)


func _duck_pos(d: Dictionary) -> Vector2:
	return _c() + Vector2((d.x - 0.5) * 660.0, -70.0 + d.row * 92.0 + sin(_t * 3.0 + d.row * 2.0 + d.x * 9.0) * 7.0)


func _aim() -> Vector2:
	var s := 0.9 + level * 0.25
	return Vector2(sin(_t * 1.9 * s) * 190.0, -95.0 + sin(_t * 2.7 * s + 1.0) * 130.0)


func _impact(p: Vector2) -> void:
	var any := false
	for c: Dictionary in _cans:
		if c.hit <= 0.0 and Vector2(c.p.x, c.p.y).distance_to(p) < 96.0:
			c.hit = 0.01
			c.v = Vector2((c.p.x - p.x) * 5.0 + randf_range(-120, 120), randf_range(-620, -380))
			any = true
	# Dosen ohne Halt fallen mit
	for k in 3:
		for c: Dictionary in _cans:
			if c.hit <= 0.0 and c.p.y < -1.0:
				var held := 0
				for o: Dictionary in _cans:
					if o.hit <= 0.0 and absf(o.p.y - c.p.y - 104.0) < 2.0 and absf(o.p.x - c.p.x) < 60.0:
						held += 1
				if held < 2:
					c.hit = 0.01
					c.v = Vector2(randf_range(-160, 160), -260)
	Sfx.ui("clack" if any else "pop")
	if any:
		Sfx.ui("break", 0.4)
	_score = _cans.filter(func(c: Dictionary) -> bool: return c.hit > 0.0).size()
	if _score >= 6:
		_end(true, "Alle Dosen runter!", {"money": 15, "plush": true})
	elif _balls <= 0:
		_end(false, "%d von 6 Dosen!" % _score, {"money": _score})


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.17, 0.1, 0.32, 0.5))
	var c := _c()
	_box(Rect2(c - Vector2(390, 290), Vector2(780, 580)), UiKit.PAPER, 34)
	_text(c + Vector2(0, -248), title(), 40)
	match kind:
		"game_ducks":
			_box(Rect2(c - Vector2(360, 140), Vector2(720, 310)), Color("7fdcf7"), 26)
			for i in 14:
				draw_arc(c + Vector2(-320 + (i * 97) % 640, -110 + (i * 61) % 250), 16, PI * 0.1, PI * 0.9, 8, Color(1, 1, 1, 0.55), 4.0)
			for d: Dictionary in _ducks:
				var p := _duck_pos(d)
				if absf(p.x - c.x) > 338.0:
					continue
				if d.got >= 0.0:
					p.y -= d.got * 210.0
					draw_line(p - Vector2(0, 400), p - Vector2(0, 36), UiKit.INK, 3.0)
				else:
					draw_circle(p + Vector2(0, 26), 34, Color(1, 1, 1, 0.35))
				_pic("duck", p, 82, Color(1.0, 0.85, 0.2) if d.gold else Color.WHITE)
				if d.gold:
					_pic("spark", p + Vector2(30, -30), 32)
			for s: Dictionary in _splash:
				draw_arc(s.p, 12 + s.t * 40, 0, TAU, 20, Color(1, 1, 1, 1.0 - s.t), 5.0)
			_text(c + Vector2(-170, 222), "Enten: %d / %d" % [_score, _need], 30)
			_text(c + Vector2(170, 222), "Zeit: %d" % maxi(0, ceili(_left)), 30, UiKit.PINK if _left < 5.0 else UiKit.INK)
			_text(c + Vector2(0, -196), "Tippe die Enten an! Goldene zählen dreifach.", 21, UiKit.SOFT)
		"game_cans":
			_box(Rect2(c - Vector2(360, 170), Vector2(720, 350)), Color("ffd9c2"), 26)
			_box(Rect2(c + Vector2(-190, 128), Vector2(380, 40)), Color("b97a4b"), 12)
			for k: Dictionary in _cans:
				if k.hit > 1.3:
					continue
				var p: Vector2 = c + Vector2(0, 76) + k.p
				_box(Rect2(p - Vector2(40, 50), Vector2(80, 100)), k.c, 14)
				_box(Rect2(p - Vector2(40, 50), Vector2(80, 16)), Color(1, 1, 1, 0.5), 8)
				_pic("star", p + Vector2(0, 6), 46)
			if _ball.is_empty() and _balls > 0 and not _over:
				var a: Vector2 = c + Vector2(0, 76) + _aim()
				_pic("target", a, 74, Color(1, 1, 1, 0.85))
			elif not _ball.is_empty():
				var f: float = _ball.t
				var q := (c + Vector2(0, 300)).lerp(c + Vector2(0, 76) + _ball.to, f) - Vector2(0, sin(f * PI) * 90.0)
				_pic("ball", q, lerpf(110, 54, f))
			for i in _balls:
				_pic("ball", c + Vector2(-60 + i * 60, 222), 50)
			_text(c + Vector2(0, -206), "Tippe, wenn das Ziel auf den Dosen ist!", 21, UiKit.SOFT)
		"game_wheel":
			var m := c + Vector2(0, 30)
			for i in 8:
				var pts := PackedVector2Array([m])
				for j in 9:
					pts.push_back(m + Vector2.from_angle(_angle - PI * 0.5 + (i + j / 8.0) * TAU / 8.0) * 190.0)
				draw_colored_polygon(pts, COLS[i])
				var a := _angle - PI * 0.5 + (i + 0.5) * TAU / 8.0
				draw_set_transform(m + Vector2.from_angle(a) * 125.0, a + PI * 0.5)
				_text(Vector2.ZERO, PRIZES[i].t, 27, UiKit.INK)
				draw_set_transform(Vector2.ZERO)
			draw_arc(m, 192, 0, TAU, 60, UiKit.YELLOW, 14.0, true)
			draw_circle(m, 30, Color.WHITE)
			draw_colored_polygon(PackedVector2Array([m + Vector2(-24, -226), m + Vector2(24, -226), m + Vector2(0, -172)]), UiKit.PINK)
			if _spin <= 0.0 and not _over:
				_text(c + Vector2(0, 250), "Tippe zum Drehen!", 26, UiKit.SOFT)
		"game_strong":
			var b := c + Vector2(-150, 190)
			for i in 10:
				_box(Rect2(b + Vector2(-46, -36 - i * 34), Vector2(92, 30)), [UiKit.GREEN, UiKit.GREEN, UiKit.GREEN, UiKit.YELLOW, UiKit.YELLOW, UiKit.YELLOW, UiKit.ORANGE, UiKit.ORANGE, UiKit.PINK, UiKit.PINK][i], 9)
			_pic("alarm", b + Vector2(0, -384), 56)
			_box(Rect2(b + Vector2(-60, -22 - _weight * 326.0), Vector2(120, 22)), UiKit.INK, 9)
			var r := c + Vector2(150, 170)
			_box(Rect2(r + Vector2(-34, -320), Vector2(68, 330)), Color("ece6f5"), 20)
			_box(Rect2(r + Vector2(-34, -320), Vector2(68, 30)), UiKit.GREEN, 14)
			_box(Rect2(r + Vector2(-46, -8 - _bar * 312.0), Vector2(92, 18)), UiKit.PINK, 9)
			for i in _tries:
				_pic("hammer", c + Vector2(110 + i * 46, 226), 46)
			_text(c + Vector2(0, -214), "Tippe, wenn der Balken ganz oben ist!", 21, UiKit.SOFT)
	if _over:
		_box(Rect2(c - Vector2(300, 62), Vector2(600, 124)), UiKit.YELLOW, 34)
		_text(c, _msg, 38)
