class_name MiniGame
extends Control
## Die vier Spielbuden zum Selberspielen: Anleitung, Spiel, Sterne, Preis aussuchen.
## Alles wird in einem festen Feld von 900 x 600 gezeichnet und passend skaliert.

signal finished(prize: Dictionary)      ## {things: [...], money, win}
signal again                            ## noch eine Runde, kostet wieder Eintritt

enum { INTRO, PLAY, STARS, DONE }

const F := Vector2(900, 600)
const RULES := {
	"game_ducks": ["Bewege die Angel über eine Ente", "und tippe, um den Haken abzusenken.", "Goldene bringen 5 Punkte. Stachelenten kosten 4!"],
	"game_cans": ["Zieh den Ball nach unten wie eine Schleuder.", "Das Fadenkreuz zeigt, wohin er fliegt.", "Graue Dosen sind schwer, die brauchen zwei Treffer."],
	"game_wheel": ["Pack das Rad an und gib ihm Schwung.", "Je fester du drehst, desto länger läuft es.", "Eine goldene Kapsel ist auch dabei!"],
	"game_strong": ["Der Zeiger saust rauf und runter.", "Tippe, wenn er im grünen Feld ist!", "Du hast drei Schläge. Alle drei zählen zusammen."],
}
const RULES_TOUCH := {"game_ducks": ["Zieh die Angel mit dem Finger über eine Ente", "und lass los, um den Haken abzusenken.", "Goldene bringen 5 Punkte. Stachelenten kosten 4!"]}
const TIERS := [["lolly"], ["lolly", "duck", "balloon", "map"], ["duck", "pinwheel", "hat0", "camera", "hat1"], ["plush", "pokal", "hat2", "plush"]]
## Glücksrad: 16 Felder. l Lose, c Kapsel, a nochmal, n leider nichts
const WHEEL := [["l", 5], ["n", 0], ["c", 0], ["l", 10], ["n", 0], ["l", 5], ["a", 0], ["c", 1], ["n", 0], ["l", 10], ["c", 0], ["n", 0], ["l", 25], ["n", 0], ["l", 5], ["c", 2]]
const HUES := {"l": ["ffe08a", "ffb36b"], "n": ["e6e2f0", "d6d0e6"], "c": ["7ed957", "6ac8ff"], "a": ["ff8ac5", "ff8ac5"]}
const STRENGTH := ["Mäuschen", "Hase", "Fuchs", "Bär", "Löwe", "Superheld"]

var kind := "game_ducks"
var level := 1.0
var lv := 1                    ## Stufe an dieser Bude, 1 bis 10 (siehe StallGame)
var _streak := 0
var phase := INTRO
var _t := 0.0
var _pt := 0.0                 ## Zeit in der aktuellen Phase
var _score := 0
var _stars := 0
var _msg := ""
var _btns: Array = []          ## [{r, text, col, cb, pic}]
var _mouse := F * 0.5
var _down := false
var _touch := false
var _pops: Array = []          ## aufsteigende Texte: {p, s, t, c}
var _bits: Array = []          ## Konfetti: {p, v, c, r, t}
var _shake := 0.0
var _choice: Array = []
var _prize := {}
# Enten
var _left := 25.0
var _ducks: Array = []
var _hook := Vector2(450, 260)
var _dip := 0.0
var _dipping := false
var _catch := {}
var _caught: Array = []
# Dosen
var _cans: Array = []
var _balls := 5
var _round := 0
var _pull := Vector2.ZERO
var _aiming := false
var _ball := {}
var _next_t := 0.0
# Rad
var _angle := 0.3
var _spin := 0.0
var _grab := false
var _grab_a := 0.0
var _peg := 0
var _flap := 0.0
var _slow := 1.0
var _spun := false
# Lukas
var _bar := 0.0
var _bar_v := 1.0
var _tries := 3
var _puck := 0.0
var _puck_v := 0.0
var _best := 0.0
var _hit_t := 9.0
var _last := 0.0
var _zone := 0.8
var _total := 0.0                ## alle Schläge zusammen


func setup(k: String, l: float) -> void:
	kind = k
	level = minf(l, 2.6)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_touch = Game.touch
	_intro()


func _intro() -> void:
	phase = INTRO
	_pt = 0.0
	_btns = [_btn(Rect2(300, 455, 300, 78), "Los geht's!", UiKit.GREEN, _begin)]


func _begin() -> void:
	phase = PLAY
	_pt = 0.0
	_btns = []
	_score = 0
	_pops.clear()
	Sfx.ui("page")
	match kind:
		"game_ducks":
			_left = 25.0
			_ducks.clear()
			for i in 11:
				_ducks.push_back(_new_duck(i / 11.0))
			_streak = 0
			_caught.clear()
			_catch = {}
		"game_cans":
			_balls = 5 if lv < 3 else 4 if lv < 5 else 6
			_round = 0
			_stack()
		"game_wheel":
			_spun = false
			_slow = randf_range(0.9, 1.15)
		"game_strong":
			_tries = 3
			_best = 0.0
			_total = 0.0
			_puck = 0.0
			_puck_v = 0.0
			_zone = randf_range(0.62, 0.86)
		_: _begin_more()


# Für weitere Spiele auf demselben Feld, siehe TillGame.
func _begin_more() -> void:
	pass


func _press_more(_p: Vector2) -> void:
	pass


func _step_more(_dt: float) -> void:
	pass


func _draw_more() -> void:
	pass


## Eigene Schlussseite. Wahr: schon gezeichnet.
func _draw_reward() -> bool:
	return false


## Kleine Zeile unter der Anleitung.
func _draw_intro() -> void:
	pass


func _title() -> String:
	return Catalog.item(kind).name


func _rules() -> Array:
	return RULES_TOUCH.get(kind, RULES[kind]) if _touch else RULES[kind]


func _btn(r: Rect2, text: String, col: Color, cb: Callable, pic: Texture2D = null) -> Dictionary:
	return {"r": r, "text": text, "col": col, "cb": cb, "pic": pic}


# --- Eingabe ---------------------------------------------------------------------------

func _scale() -> float:
	return minf(size.x / (F.x + 20.0), size.y / (F.y + 20.0))


func _to_field(p: Vector2) -> Vector2:
	return (p - size * 0.5) / _scale() + F * 0.5


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_mouse = _to_field(e.position)
		_dragged()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_mouse = _to_field(e.position)
		_touch = e.device == InputEvent.DEVICE_ID_EMULATION
		if e.pressed:
			press(_mouse)
		else:
			release(_mouse)


## Punkte sind Feldkoordinaten (900 x 600).
func press(p: Vector2) -> void:
	_mouse = p
	for b: Dictionary in _btns:
		if (b.r as Rect2).has_point(p):
			Sfx.ui("click")
			(b.cb as Callable).call()
			return
	_down = true
	if phase != PLAY:
		return
	match kind:
		"game_ducks":
			if not _touch:
				_dip_now()
		"game_cans":
			if _ball.is_empty() and _balls > 0:
				_aiming = true
				_pull = Vector2.ZERO
		"game_wheel":
			if not _spun and p.distance_to(_wheel_c()) < 230.0:
				_grab = true
				_spin = 0.0
				_grab_a = (p - _wheel_c()).angle()
		"game_strong":
			_strike()
		_: _press_more(p)


func release(p: Vector2) -> void:
	_mouse = p
	_down = false
	if phase != PLAY:
		return
	match kind:
		"game_ducks":
			if _touch:
				_dip_now()
		"game_cans":
			if _aiming:
				_aiming = false
				if _pull.length() > 22.0:
					_throw(_target())
		"game_wheel":
			if _grab:
				_grab = false
				if absf(_spin) < 4.0:
					# nur angetippt: das Rad bekommt trotzdem Schwung
					_spin = randf_range(8.0, 12.0)
				_spin = clampf(_spin, -17.0, 17.0)
				_spun = true
				Sfx.ui("swish")


func _dragged() -> void:
	if phase != PLAY:
		return
	if kind == "game_cans" and _aiming:
		_pull = (_mouse - _ball_home()).limit_length(190.0)
	elif kind == "game_wheel" and _grab:
		var a := (_mouse - _wheel_c()).angle()
		var d := angle_difference(_grab_a, a)
		_angle += d
		_spin = lerpf(_spin, d / maxf(0.008, get_process_delta_time()), 0.35)
		_grab_a = a


# --- Ablauf ----------------------------------------------------------------------------

func _process(dt: float) -> void:
	step(minf(dt, 0.05))
	queue_redraw()


func step(dt: float) -> void:
	_t += dt
	_pt += dt
	_shake = maxf(0.0, _shake - dt * 2.5)
	for p: Dictionary in _pops.duplicate():
		p.t += dt
		if p.t > 1.1:
			_pops.erase(p)
	for b: Dictionary in _bits.duplicate():
		b.t += dt
		b.v.y += 620.0 * dt
		b.p += b.v * dt
		if b.t > 2.4:
			_bits.erase(b)
	if phase == PLAY:
		match kind:
			"game_ducks": _step_ducks(dt)
			"game_cans": _step_cans(dt)
			"game_wheel": _step_wheel(dt)
			"game_strong": _step_strong(dt)
			_: _step_more(dt)
	elif phase == STARS and _pt > 0.6 + _stars * 0.45 and _btns.is_empty():
		_offer()


func _pop(p: Vector2, s: String, c := UiKit.INK) -> void:
	_pops.push_back({"p": p, "s": s, "t": 0.0, "c": c})


func _party(p: Vector2, n := 40) -> void:
	for i in n:
		_bits.push_back({"p": p, "v": Vector2(randf_range(-330, 330), randf_range(-520, -120)), "c": Fx.PARTY.pick_random(), "r": randf() * TAU, "t": 0.0})


## Runde vorbei: 0 bis 3 Sterne.
func _finish(stars: int, text: String) -> void:
	if phase != PLAY:
		return
	phase = STARS
	_pt = 0.0
	_stars = stars
	_msg = text
	_btns = []
	Sfx.ui("fanfare" if stars > 1 else "star" if stars == 1 else "page")
	if stars > 0:
		_party(Vector2(450, 240), 26 * stars)


func _offer() -> void:
	var pool: Array = TIERS[_stars].duplicate()
	pool.shuffle()
	_choice = []
	for id: String in pool:
		if not id in _choice and _choice.size() < 3:
			_choice.push_back(id)
	if _choice.size() == 1:
		_take(_choice[0])
		return
	for i in _choice.size():
		var id: String = _choice[i]
		var x := 450.0 + (i - (_choice.size() - 1) * 0.5) * 230.0 - 105.0
		_btns.push_back(_btn(Rect2(x, 330, 210, 210), Catalog.THINGS[id].name, Color("fff1c4"), _take.bind(id), Catalog.thing_pic(id)))


func _take(id: String) -> void:
	_prize = {"things": [id], "win": _stars > 0 or kind == "game_wheel", "money": 0}
	_done(id)


func _done(id: String) -> void:
	phase = DONE
	_pt = 0.0
	_choice = [id] if id != "" else []
	Sfx.ui("star")
	_btns = [_btn(Rect2(180, 470, 260, 76), "Nochmal spielen", UiKit.YELLOW, func() -> void:
			finished.emit(_prize)
			again.emit()),
		_btn(Rect2(460, 470, 260, 76), "Fertig", UiKit.GREEN, func() -> void:
			finished.emit(_prize)
			queue_free())]


# --- 1. Entenangeln ----------------------------------------------------------------------

const POND := Vector2(400, 330)

func _new_duck(at := -1.0) -> Dictionary:
	var gold := randf() < 0.10
	if not gold and randf() < 0.14 + lv * 0.018:
		return {"u": at if at >= 0.0 else randf(), "lane": randi() % 3, "v": randf_range(0.03, 0.05) * (0.85 + level * 0.15), "gold": false, "bad": true, "pts": -4, "in": 0.0}
	return {"u": at if at >= 0.0 else randf(), "lane": randi() % 3, "v": (0.075 if gold else randf_range(0.03, 0.05)) * (0.85 + level * 0.15), "gold": gold, "pts": 5 if gold else [1, 1, 2, 2, 3].pick_random(), "in": 0.0}


func _duck_pos(d: Dictionary) -> Vector2:
	var r: Vector2 = [Vector2(285, 128), Vector2(205, 86), Vector2(120, 46)][d.lane]
	var a: float = d.u * TAU
	return POND + Vector2(cos(a) * r.x, sin(a) * r.y + sin(_t * 3.0 + a * 5.0) * 4.0)


func _dip_now() -> void:
	if not _dipping and _catch.is_empty():
		_dipping = true


func _step_ducks(dt: float) -> void:
	_left -= dt
	var want := (_mouse - Vector2(0, 46.0 if _touch else 0.0)).clamp(Vector2(90, 130), Vector2(720, 480))
	_hook = _hook.lerp(want, 1.0 - exp(-dt * (4.0 if _dipping else 9.0)))
	for d: Dictionary in _ducks:
		d.u = fposmod(d.u + d.v * dt * [1.0, -1.25, 1.7][d.lane], 1.0)
		d["in"] = minf(1.0, d["in"] + dt * 1.5)
	if _dipping:
		var before := _dip
		_dip = minf(1.0, _dip + dt * 5.5)
		if before < 0.75 and _dip >= 0.75:
			var best := {}
			var bd := 40.0 - lv * 1.5
			for d: Dictionary in _ducks:
				var q := (_duck_pos(d) - Vector2(0, 26)).distance_to(_hook)
				if q < bd and d["in"] > 0.5:
					bd = q
					best = d
			if best.is_empty():
				Sfx.ui("splash", 0.5)
				_streak = 0
				_pop(_hook, "Platsch", Color("2b86c5"))
			else:
				_catch = best
				_ducks.erase(best)
				Sfx.ui("star" if best.gold else "splash")
		if _dip >= 1.0:
			_dipping = false
	else:
		_dip = maxf(0.0, _dip - dt * 3.2)
		if not _catch.is_empty() and _dip <= 0.0:
			var bad: bool = _catch.has("bad")
			_streak = 0 if bad else _streak + 1
			var n: int = _catch.pts if bad else int(_catch.pts) + mini(2, _streak / 3)
			_score = maxi(0, _score + n)
			_pop(_hook + Vector2(0, -10), "Autsch! -4" if bad else Loc.f("+%d%s", [n, "  Serie!" if _streak >= 3 else ""]), Color("e2455a") if bad else Color("e8890c") if _catch.gold else UiKit.PINK)
			if _catch.gold:
				_party(_hook, 18)
			_caught.push_back({"t": 0.0, "from": _hook, "gold": _catch.gold})
			_catch = {}
			_ducks.push_back(_new_duck())
	for c: Dictionary in _caught:
		c.t = minf(1.0, c.t + dt * 1.8)
	if _left <= 0.0 and _catch.is_empty():
		var need := [22, 40, 60].map(func(n: int) -> int: return int(n * (1.0 + (lv - 1) * 0.05)))
		_finish(int(_score >= need[0]) + int(_score >= need[1]) + int(_score >= need[2]), Loc.f("%d Punkte geangelt!", _score))


func _draw_ducks() -> void:
	# Teich
	_oval(POND, Vector2(362, 188), Color("b98a5a"))
	_oval(POND, Vector2(346, 174), Color("4fbfe8"))
	_oval(POND + Vector2(0, 6), Vector2(326, 158), Color("7adcf6"))
	for i in 9:
		var a := i * 0.7 + _t * 0.12
		var q := POND + Vector2(cos(a) * (90 + i * 24), sin(a) * (34 + i * 13))
		draw_arc(q, 15, PI * 0.1, PI * 0.9, 9, Color(1, 1, 1, 0.6), 4.0, true)
	_oval(POND, Vector2(58, 20), Color("6cc35a"))
	_pic("deco", POND - Vector2(0, 26), 58)
	var list := _ducks.duplicate()
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _duck_pos(a).y < _duck_pos(b).y)
	for d: Dictionary in list:
		_one_duck(_duck_pos(d), d, sin(d.u * TAU) * [1.0, -1.0, 1.0][d.lane] > 0.0, d["in"])
	# Angel
	var y := _hook.y - (1.0 - _dip) * 92.0
	var tip := Vector2(_hook.x + 24.0, minf(y - 90.0, 120.0))
	if not _catch.is_empty():
		_one_duck(Vector2(_hook.x, y + 26.0), _catch, false, 1.0)
	_oval(_hook, Vector2(26, 9) * (1.0 - _dip * 0.4), Color(0.1, 0.25, 0.4, 0.25))
	draw_line(tip, Vector2(_hook.x, y - 8), Color("ffffff"), 3.0, true)
	draw_arc(Vector2(_hook.x, y), 10, -PI * 0.1, PI * 1.1, 12, Color("8d97b8"), 5.0, true)
	draw_line(Vector2(tip.x + 330, 640), tip, Color("a5673a"), 11.0, true)
	draw_line(Vector2(tip.x + 330, 640), tip, Color("c98a55"), 5.0, true)
	# Korb
	_box(Rect2(752, 250, 124, 90), Color("c98a55"), 16)
	for i in _caught.size():
		var c: Dictionary = _caught[i]
		var home := Vector2(778 + (i % 4) * 24, 246 - (i / 4) * 20)
		var q := (c.from as Vector2).lerp(home, smoothstep(0.0, 1.0, c.t)) - Vector2(0, sin(c.t * PI) * 80)
		_pic("duck", q, 46, Color(1.0, 0.8, 0.15) if c.gold else Color.WHITE)
	_box(Rect2(752, 262, 124, 78), Color("dba46c"), 16)
	_text(Vector2(814, 302), str(_score), 40)
	_clock(_left, 25.0)


func _one_duck(p: Vector2, d: Dictionary, flip: bool, a: float) -> void:
	_oval(p + Vector2(0, 22), Vector2(36, 10), Color(1, 1, 1, 0.45 * a))
	var t := Catalog.icon("duck")
	var s := 74.0
	draw_set_transform_matrix(_base * Transform2D(0.0, Vector2(-1.0 if flip else 1.0, 1.0), 0.0, p))
	draw_texture_rect(t, Rect2(-s * 0.5, -s * 0.5, s, s), false, Color(1.0, 0.8, 0.15, a) if d.gold else Color(0.62, 0.35, 0.75, a) if d.has("bad") else Color(1, 1, 1, a))
	draw_set_transform_matrix(_base)
	if d.has("bad"):
		for i in 5:
			var q := p + Vector2(-22 + i * 11, -6 - 9 * sin(i * PI / 4.0))
			draw_colored_polygon(PackedVector2Array([q + Vector2(-5, 3), q + Vector2(5, 3), q + Vector2(0, -13)]), Color(0.35, 0.16, 0.45, a))
	draw_arc(p + Vector2(0, -32), 9, 0, TAU, 14, Color("ff5d6c"), 4.0, true)
	if d.gold:
		_pic("spark", p + Vector2(28, -24), 26)


# --- 2. Dosenwerfen ------------------------------------------------------------------------

const TABLE_Y := 372.0
const CW := 62.0
const CH := 78.0

func _ball_home() -> Vector2:
	return Vector2(450, 505)


func _stack() -> void:
	_cans.clear()
	var rows: Array = [[3, 2, 1], [2, 3, 2]][_round % 2]
	if _round % 2 == 1:
		rows = [4, 2, 1]
	for r in rows.size():
		for i in int(rows[r]):
			_cans.push_back({"p": Vector2(450.0 + (i - (rows[r] - 1) * 0.5) * (CW + 6.0), TABLE_Y - CH * 0.5 - r * CH), "v": Vector2.ZERO, "a": 0.0, "w": 0.0, "down": false, "gone": false, "hard": 1 if lv >= 2 and r == 0 and (i % 3 == (_round + 1) % 3 or lv >= 7 and i % 3 == _round % 3) and lv + _round * 2 >= 3 else 0, "gold": _round == 1 and r == rows.size() - 1, "c": [Color("ff6b6b"), Color("ffc93c"), Color("4fc3f7"), Color("7ed957")][(r + i) % 4]})


## Ab Stufe 3 fährt der Tisch hin und her.
func _slide() -> float:
	return 0.0 if lv < 3 else sin(_t * (0.9 + lv * 0.08)) * (30.0 + lv * 9.0)


func _target() -> Vector2:
	var sway := Vector2(sin(_t * 2.1), cos(_t * 2.9)) * (9.0 + lv * 3.0)
	return (Vector2(450, 372) + Vector2(-_pull.x * 1.75, -_pull.y * 1.45) + sway).clamp(Vector2(60, 90), Vector2(840, 430))


func _throw(to: Vector2) -> void:
	_balls -= 1
	_ball = {"to": to, "t": 0.0}
	Sfx.ui("swish")


func _step_cans(dt: float) -> void:
	if not _ball.is_empty():
		_ball.t += dt * 2.3
		if _ball.t >= 1.0:
			_impact(_ball.to)
			_ball = {}
			_next_t = 0.0
	for c: Dictionary in _cans:
		if c.down and not c.gone:
			c.v.y += 1500.0 * dt
			c.p += c.v * dt
			c.a += c.w * dt
			# umgefallene Dosen reißen Nachbarn mit
			for o: Dictionary in _cans:
				if not o.down and (o.p - c.p).length() < 50.0 and c.v.length() > 330.0:
					_topple(o, (o.p - c.p).normalized() * 180.0 + c.v * 0.3)
			if c.p.y > 700.0:
				c.gone = true
	for c: Dictionary in _cans:
		if not c.down and c.p.y < TABLE_Y - CH:
			# steht sicher auf einer Dose genau darunter oder auf zweien links und rechts
			var held := 0
			for o: Dictionary in _cans:
				if not o.down and absf(o.p.y - c.p.y - CH) < 3.0 and absf(o.p.x - c.p.x) < CW * 0.8:
					held += 2 if absf(o.p.x - c.p.x) < 10.0 else 1
			if held < 2:
				_topple(c, Vector2(randf_range(-60, 60), -60))
	var up := _cans.filter(func(c: Dictionary) -> bool: return not c.down).size()
	if _ball.is_empty() and not _aiming:
		_next_t += dt
		if up == 0 and _next_t > 0.9:
			if _round < (1 if lv < 5 else 2):
				_round += 1
				_stack()
				_next_t = 0.0
				Sfx.ui("star")
				_pop(Vector2(450, 200), "Super! Nächster Turm!", UiKit.PINK)
			else:
				_finish(3, "Alle Dosen abgeräumt!")
		elif _balls <= 0 and _next_t > 1.0:
			_finish(int(_score >= 7) + int(_score >= 11), Loc.f("%d Dosen umgeworfen!", _score))


func _topple(c: Dictionary, v: Vector2) -> void:
	if c.down:
		return
	c.down = true
	c.v = v + Vector2(0, -160)
	c.w = clampf(v.x * 0.03, -9.0, 9.0) + randf_range(-2, 2)
	_score += 1
	_pop(c.p, "+1", Color("e8890c"))


func _impact(p: Vector2) -> void:
	var any := false
	for c: Dictionary in _cans:
		if not c.down:
			var d: Vector2 = c.p + Vector2(_slide(), 0) - p
			if absf(d.x) < CW * 0.5 + 11.0 and absf(d.y) < CH * 0.5 + 8.0:
				any = true
				if c.hard > 0:           # schwere Dose: erst der zweite Treffer wirft sie um
					c.hard -= 1
					_pop(c.p, "Dong!", UiKit.SOFT)
					continue
				_topple(c, Vector2(d.x * 7.0, -130.0 - randf() * 120.0))
	_shake = 1.0 if any else 0.25
	Sfx.ui("bin" if any else "pop")
	if any:
		Sfx.ui("clank", 0.6)
	else:
		_pop(p, "Daneben!", UiKit.SOFT)


func _draw_cans() -> void:
	_box(Rect2(40, 96, 820, 350), Color("ff9fb5"), 26)
	for i in 14:
		draw_rect(Rect2(40 + i * 60 + 4, 96, 28, 350), Color(1, 1, 1, 0.16))
	for i in 5:
		_pic(["plush", "balloon", "duck", "crown", "gift"][i], Vector2(120 + i * 165, 142), 54, Color(1, 1, 1, 0.8))
	_box(Rect2(210 + _slide(), TABLE_Y, 480, 30), Color("a5673a"), 10)
	_box(Rect2(240 + _slide(), TABLE_Y + 28, 420, 50), Color("c98a55"), 8)
	for c: Dictionary in _cans:
		if c.gone:
			continue
		draw_set_transform_matrix(_base * Transform2D(c.a, c.p + Vector2(0.0 if c.down else _slide(), 0)))
		var r := Rect2(-CW * 0.5, -CH * 0.5, CW, CH)
		_box(r, Color("ffd23f") if c.gold else Color("8d97b8") if c.hard > 0 else c.c, 10)
		_box(Rect2(r.position, Vector2(CW, 11)), Color("dfe5f2"), 5)
		_box(Rect2(r.position + Vector2(0, CH - 11), Vector2(CW, 11)), Color("c3cbdd"), 5)
		draw_rect(Rect2(r.position + Vector2(8, 13), Vector2(8, CH - 26)), Color(1, 1, 1, 0.4))
		_pic("star" if not c.gold else "crown", Vector2(4, 0), 36)
		draw_set_transform_matrix(_base)
	var home := _ball_home()
	if _aiming and _pull.length() > 8.0:
		var to := _target()
		for i in 9:
			var k := (i + 1) / 10.0
			var q := home.lerp(to, k) - Vector2(0, sin(k * PI) * 70.0)
			draw_circle(q, 7.0 - k * 3.5, Color(1, 1, 1, 0.95), true, -1.0, true)
		draw_arc(to, 30, 0, TAU, 30, Color("e2455a"), 5.0, true)
		draw_line(to - Vector2(42, 0), to + Vector2(42, 0), Color("e2455a"), 4.0, true)
		draw_line(to - Vector2(0, 42), to + Vector2(0, 42), Color("e2455a"), 4.0, true)
	for s: float in [-1.0, 1.0]:
		draw_line(home + Vector2(s * 58, 62), home + Vector2(s * 58, -4), Color("a5673a"), 14.0, true)
	if _ball.is_empty() and _balls > 0:
		var at := home + _pull.limit_length(70.0) * float(_aiming)
		for s: float in [-1.0, 1.0]:
			draw_line(home + Vector2(s * 58, 0), at + Vector2(s * 18, 8), Color("5b4a3a"), 7.0, true)
		_pic("ball", at, 66)
	elif not _ball.is_empty():
		var f: float = _ball.t
		_pic("ball", home.lerp(_ball.to, f) - Vector2(0, sin(f * PI) * 70.0), lerpf(66, 36, f))
	for i in _balls:
		_pic("ball", Vector2(74 + i * 40, 552), 34)
	_text(Vector2(790, 552), Loc.f("%d Dosen", _score), 30)


# --- 3. Glücksrad ---------------------------------------------------------------------------

func _wheel_c() -> Vector2:
	return Vector2(450, 345)


func _step_wheel(dt: float) -> void:
	_flap = move_toward(_flap, 0.0, dt * 6.0)
	if not _grab:
		_angle += _spin * dt
		_spin = move_toward(_spin, 0.0, dt * (0.9 + absf(_spin) * 0.42) * _slow)
	var peg := int(floor(_angle / (TAU / 16.0)))
	if peg != _peg:
		_peg = peg
		_flap = signf(_spin) if _spin != 0.0 else 1.0
		if absf(_spin) > 0.05:
			Sfx.ui("key", 0.5)
			# die Stifte bremsen ein bisschen
			_spin *= 0.985
	if _spun and _spin == 0.0:
		var i := posmod(int(floor(-_angle / (TAU / 16.0))), 16)
		if WHEEL[i][0] == "a":
			_party(_wheel_c() - Vector2(0, 150), 30)
			_pop(_wheel_c(), "Nochmal drehen!", UiKit.PINK)
			Sfx.ui("star")
			_spun = false
			return
		_landed(WHEEL[i])


## Das Rad steht. Was es dafür gibt, regelt StallGame.
func _landed(_f: Array) -> void:
	pass


func _draw_wheel() -> void:
	var m := _wheel_c()
	draw_line(m + Vector2(-70, 250), m, Color("a5673a"), 24.0, true)
	draw_line(m + Vector2(70, 250), m, Color("a5673a"), 24.0, true)
	draw_circle(m, 214, Color("e2455a"), true, -1.0, true)
	for i in 16:
		var pts := PackedVector2Array([m])
		for j in 9:
			pts.push_back(m + Vector2.from_angle(_angle - PI * 0.5 + (i + j / 8.0) * TAU / 16.0) * 194.0)
		var f: Array = WHEEL[i]
		draw_colored_polygon(pts, Color(Pals.CAPS[f[1]][1]).lightened(0.35) if f[0] == "c" else Color(HUES[f[0]][i % 2]))
		var a := _angle - PI * 0.5 + (i + 0.5) * TAU / 16.0
		draw_set_transform_matrix(_base * Transform2D(a + PI * 0.5, m + Vector2.from_angle(a) * 148.0))
		match f[0]:
			"a": _pic("rotate", Vector2.ZERO, 40)
			"c": _capsule(Vector2.ZERO, 19.0, f[1])
			"l":
				_pic("ticket", Vector2(0, -9), 34)
				_text(Vector2(0, 18), str(f[1]), 22)
			_: _text(Vector2.ZERO, "-", 30, UiKit.SOFT)
		draw_set_transform_matrix(_base)
	for i in 16:
		var a := _angle - PI * 0.5 + i * TAU / 16.0
		draw_circle(m + Vector2.from_angle(a) * 204.0, 7.0, Color("fff1b0") if (i + int(_t * (3.0 + absf(_spin)))) % 2 == 0 else Color("ffc832"), true, -1.0, true)
	draw_circle(m, 34, Color.WHITE, true, -1.0, true)
	_pic("star", m, 46)
	draw_set_transform_matrix(_base * Transform2D(_flap * 0.4, m + Vector2(0, -244)))
	draw_colored_polygon(PackedVector2Array([Vector2(-20, -10), Vector2(20, -10), Vector2(0, 52)]), UiKit.INK)
	draw_circle(Vector2(0, -8), 17, Color("ffc832"), true, -1.0, true)
	draw_set_transform_matrix(_base)
	if not _spun and not _grab:
		var k := fmod(_t * 0.7, 1.0)
		_pic("hand", m + Vector2.from_angle(-1.2 + k * 1.7) * 150.0, 64, Color(1, 1, 1, sin(k * PI)))


# --- 4. Hau den Lukas -------------------------------------------------------------------------

func _strike() -> void:
	if _tries <= 0 or _puck > 0.0 or _puck_v > 0.0 or _pt < 0.4:
		return
	_tries -= 1
	_hit_t = 0.0
	_last = clampf(1.0 - absf(_bar - _zone) * 1.75, 0.08, 1.0)
	if absf(_bar - _zone) < _zone_w():
		_last = 1.0
	_puck_v = sqrt(2.0 * 1.9 * _last)
	_best = maxf(_best, _last)
	_total += _last
	_shake = _last
	Sfx.ui("hammer")


func _zone_w() -> float:
	return clampf(0.066 - lv * 0.004, 0.024, 0.07)


func _step_strong(dt: float) -> void:
	_hit_t += dt
	if _puck_v == 0.0 and _puck == 0.0 and _tries > 0:
		var w := 0.85 + (3 - _tries) * 0.22 + lv * 0.07
		_bar = pingpong(_pt * w, 1.0)
		_bar = smoothstep(0.0, 1.0, _bar)
		if lv >= 3:                # das grüne Feld wandert
			_zone = clampf(_zone + sin(_t * (1.2 + lv * 0.12)) * dt * (0.10 + lv * 0.02), 0.2, 0.9)
	if _puck_v != 0.0 or _puck > 0.0:
		_puck += _puck_v * dt
		_puck_v -= 1.9 * dt
		if _puck >= 0.985 and _last >= 1.0 and _puck_v > -0.2 and _puck_v < 0.4:
			_puck = 1.0
			_puck_v = -0.21
			Sfx.ui("bell")
			Sfx.ui("star")
			_party(Vector2(300, 110), 40)
			_pop(Vector2(300, 170), "KLING!", Color("e2455a"))
		if _puck <= 0.0:
			_puck = 0.0
			_puck_v = 0.0
			_zone = randf_range(0.3, 0.88)
			_pop(Vector2(300, 440), STRENGTH[mini(5, int(_last * 5.0))] + "!", UiKit.PINK)
			if _tries <= 0:
				_score = int(_total * 100.0)
				_finish(int(_total >= 2.1) + int(_total >= 2.6) + int(_total >= 2.94), Loc.f("Zusammen %d von 300 Punkten!", _score))


func _draw_strong() -> void:
	var b := Vector2(300, 500)
	_box(Rect2(b.x - 70, 92, 140, 420), Color("6f4bd8"), 26)
	_box(Rect2(b.x - 22, 120, 44, 380), Color("efe9ff"), 14)
	for i in 6:
		var y := 480.0 - i * 66.0
		var lit := _puck * 5.0 >= i - 0.05 and (_puck > 0.0)
		_text(Vector2(b.x - 160, y - 4), STRENGTH[i], 24, Color("e2455a") if lit else UiKit.SOFT)
		draw_line(Vector2(b.x - 70, y), Vector2(b.x + 70, y), Color(1, 1, 1, 0.35), 3.0)
		for s: float in [-1.0, 1.0]:
			draw_circle(Vector2(b.x + s * 50, y - 32), 8, Color("ffe04a") if lit or int(_t * 3.0 + i) % 3 == 0 else Color("9b80ea"), true, -1.0, true)
	_pic("alarm", Vector2(b.x, 84), 82 + (12.0 * sin(_t * 40.0) if _puck >= 0.97 else 0.0))
	_box(Rect2(b.x - 34, 470.0 - _puck * 345.0, 68, 30), Color("ff5d6c"), 12)
	# Amboss und Hammer
	_box(Rect2(b.x - 90, 500, 180, 26), Color("38304f"), 10)
	_oval(Vector2(470, 500), Vector2(56, 16), Color("e2455a"))
	var sw := clampf(_hit_t * 5.0, 0.0, 1.0) * clampf(2.4 - _hit_t * 2.4, 0.0, 1.0)
	draw_set_transform_matrix(_base * Transform2D(lerpf(0.75, -0.55, sw), Vector2(560, 505)))
	draw_line(Vector2.ZERO, Vector2(0, -170), Color("a5673a"), 16.0, true)
	_box(Rect2(-62, -214, 124, 62), Color("8d97b8"), 14)
	_box(Rect2(-62, -214, 18, 62), Color("5d6788"), 8)
	draw_set_transform_matrix(_base)
	# Kraftanzeige
	var r := Rect2(700, 120, 70, 370)
	_box(r.grow(8), UiKit.INK, 24)
	_box(r, Color("ffd9df"), 18)
	var zy := r.end.y - _zone * r.size.y
	var zh := _zone_w() * r.size.y
	_box(Rect2(r.position.x, zy - zh * 2.4, r.size.x, zh * 4.8), Color("ffe08a"), 10)
	_box(Rect2(r.position.x, zy - zh, r.size.x, zh * 2.0), Color("5fd35a"), 8)
	var my := r.end.y - _bar * r.size.y
	draw_colored_polygon(PackedVector2Array([Vector2(r.position.x - 34, my - 18), Vector2(r.position.x + 4, my), Vector2(r.position.x - 34, my + 18)]), Color("e2455a"))
	draw_line(Vector2(r.position.x, my), Vector2(r.end.x, my), Color("e2455a"), 6.0)
	for i in _tries:
		_pic("hammer", Vector2(690 + i * 46, 546), 42)


# --- Zeichnen -----------------------------------------------------------------------------------

var _base := Transform2D.IDENTITY

## Kapsel, open 0 bis 1: der Deckel hebt sich.
func _capsule(p: Vector2, r: float, tier: int, open := 0.0) -> void:
	var c := Color(Pals.CAPS[tier][1])
	var up := PackedVector2Array()
	var low := PackedVector2Array()
	for i in 17:
		var a := PI * i / 16.0
		up.push_back(p + Vector2(cos(a), -sin(a)) * r - Vector2(0, open * r * 1.8))
		low.push_back(p + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(low, c)
	draw_colored_polygon(up, c.lightened(0.62))
	draw_line(p + Vector2(-r, 0), p + Vector2(r, 0), c.darkened(0.3), maxf(2.0, r * 0.12), true)
	draw_circle(p + Vector2(-r * 0.35, -r * 0.42 - open * r * 1.8), r * 0.16, Color(1, 1, 1, 0.9), true, -1.0, true)


func _box(r: Rect2, c: Color, rad := 26) -> void:
	draw_style_box(UiKit.box(c, rad, 0, false), r)


func _oval(p: Vector2, r: Vector2, c: Color) -> void:
	var pts := PackedVector2Array()
	for i in 40:
		pts.push_back(p + Vector2.from_angle(TAU * i / 40.0) * r)
	draw_colored_polygon(pts, c)


func _text(p: Vector2, s: String, fs: int, c := UiKit.INK) -> void:
	s = Loc.t(s)
	var w := UiKit.bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(UiKit.bold, p - Vector2(w * 0.5, -fs * 0.35), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)


func _pic(n: String, p: Vector2, s: float, mod := Color.WHITE) -> void:
	var g := UiKit.glyph(n)
	draw_texture_rect(g if g else Catalog.icon(n), Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s)), false, mod * UiKit.tint(n) if g else mod)


func _clock(left: float, all: float) -> void:
	var c := Vector2(814, 170)
	var f := clampf(left / all, 0.0, 1.0)
	draw_circle(c, 44, Color("e8e2f4"), true, -1.0, true)
	draw_arc(c, 38, -PI * 0.5, -PI * 0.5 + TAU * f, 40, UiKit.PINK if left < 6.0 else UiKit.GREEN, 12.0, true)
	_text(c, str(maxi(0, ceili(left))), 34 + (6 if left < 6.0 and fmod(left, 1.0) > 0.7 else 0))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.17, 0.1, 0.32, 0.55))
	var k := _scale()
	var jolt := Vector2(sin(_t * 70.0), cos(_t * 57.0)) * _shake * 7.0
	_base = Transform2D(0.0, Vector2(k, k), 0.0, size * 0.5 - F * 0.5 * k + jolt * k)
	draw_set_transform_matrix(_base)
	_box(Rect2(-6, -6, 912, 612), UiKit.YELLOW, 44)
	_box(Rect2(6, 6, 888, 588), UiKit.PAPER, 36)
	_text(Vector2(450, 48), _title(), 40)
	match kind:
		"game_ducks": _draw_ducks()
		"game_cans": _draw_cans()
		"game_wheel": _draw_wheel()
		"game_strong": _draw_strong()
		_: _draw_more()
	if phase == INTRO:
		_box(Rect2(120, 150, 660, 400), Color(1.0, 0.99, 0.94, 0.97), 34)
		_text(Vector2(450, 205), "So geht's", 38, UiKit.PINK)
		var rules := _rules()
		for i in rules.size():
			_text(Vector2(450, 256 + i * (52 if rules.size() < 4 else 40)), rules[i], 26 if rules.size() < 4 else 24)
		_draw_intro()
	elif phase == STARS:
		draw_rect(Rect2(6, 6, 888, 588), Color(1.0, 0.98, 0.93, 0.82))
		_text(Vector2(450, 120), _msg, 40)
		for i in 3:
			var on := i < _stars and _pt > 0.25 + i * 0.4
			var s := 104.0 + 60.0 * maxf(0.0, 1.0 - (_pt - 0.25 - i * 0.4) * 4.0) if on else 96.0
			_pic("star", Vector2(320 + i * 130, 220), s, Color.WHITE if on else Color(0.4, 0.35, 0.5, 0.2))
		if not _btns.is_empty() and lv > 0 and not _choice.is_empty():
			_text(Vector2(450, 304), "Such dir etwas aus!", 28, UiKit.SOFT)
	elif phase == DONE and _draw_reward():
		pass
	elif phase == DONE:
		draw_rect(Rect2(6, 6, 888, 588), Color(1.0, 0.98, 0.93, 0.88))
		_text(Vector2(450, 120), _msg, 38)
		if not _choice.is_empty():
			var s := 230.0 + sin(_t * 3.0) * 8.0
			_oval(Vector2(450, 270), Vector2(150, 122), Color("ffe9a8"))
			draw_texture_rect(Catalog.thing_pic(_choice[0]), Rect2(Vector2(450, 268) - Vector2(s, s) * 0.5, Vector2(s, s)), false)
			_text(Vector2(450, 420), Loc.f("%s kommt in deinen Rucksack", Catalog.THINGS[_choice[0]].name), 28)
		else:
			_pic("coin", Vector2(450, 270), 190)
	for p: Dictionary in _pops:
		_text(p.p - Vector2(0, p.t * 60.0) + Vector2(2, 2), p.s, 38, Color(1, 1, 1, 1.0 - p.t))
		_text(p.p - Vector2(0, p.t * 60.0), p.s, 38, Color(p.c, minf(1.0, 2.2 - p.t * 2.0)))
	for b: Dictionary in _bits:
		draw_set_transform_matrix(_base * Transform2D(b.r + b.t * 6.0, b.p))
		draw_rect(Rect2(-7, -4, 14, 8 * absf(cos(b.t * 7.0 + b.r)) + 1.0), Color(b.c, minf(1.0, 2.4 - b.t)))
	draw_set_transform_matrix(_base)
	for b: Dictionary in _btns:
		var r: Rect2 = b.r
		var over := r.has_point(_mouse)
		_box(Rect2(r.position + Vector2(0, 7), r.size), (b.col as Color).darkened(0.25), 24)
		_box(Rect2(r.position + Vector2(0, 3 if over else 0), r.size), (b.col as Color).lightened(0.12) if over else b.col, 24)
		if b.pic:
			draw_texture_rect(b.pic, Rect2(r.position + Vector2(30, 8), Vector2(150, 150)), false)
			_text(r.position + Vector2(r.size.x * 0.5, 180), b.text, 24)
		else:
			_text(r.get_center(), b.text, 30)
