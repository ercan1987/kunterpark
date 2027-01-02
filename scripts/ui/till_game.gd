class_name TillGame
extends MiniGame
## Selber kassieren: Karten eintippen, Geld nehmen, Wechselgeld zurückgeben. Gleiches Spielfeld wie die Spielbuden.

const CASH := [50, 20, 10, 5, 2, 1]
const TINT := {100: "d9b8ff", 50: "ffb36b", 20: "8fc7ff", 10: "ff9d9d", 5: "b8e3a0", 2: "ffd95e", 1: "ffc27a"}
const TIMES := ["", "einmal", "zweimal", "dreimal", "viermal"]
const GUESTS := 6
const KEYS := Rect2(372, 176, 480, 92)
const DRAWER := Rect2(360, 330, 504, 170)

var _prices := {}
var _n := 0                        ## wievielter Gast
var _want := {}                    ## Karte -> Anzahl
var _typed := {}
var _sum := 0
var _given := 0
var _back: Array = []              ## hingelegtes Wechselgeld
var _part := 0                     ## 0 Karten tippen, 1 Geld herausgeben, 2 fertig
var _part_t := 0.0
var _wait := 1.0                   ## Geduld des Gastes
var _face := {}
var _drawer := 0.0
var _ok := 0
var _wrong := {}
var _paper := 0.0


func _rules() -> Array:
	return ["Tippe die Karten ein, die der Gast haben möchte.", "Er legt Geld hin. Gib ihm das Wechselgeld zurück.", "Je flotter, desto mehr Trinkgeld!"]


func _title() -> String:
	return "An der Kasse"


func _begin_more() -> void:
	var d := Game.park.desk
	for id: String in Desk.TICKETS:
		if d.on[id] and int(d.price[id]) > 0:
			_prices[id] = int(d.price[id])
	if _prices.is_empty():
		_prices = {"day": 10}
	_n = 0
	_ok = 0
	_next()


func _next() -> void:
	_n += 1
	if _n > GUESTS:
		_finish(int(_score >= 4) + int(_score >= 8) + int(_score >= 11), ["Übung macht den Meister!", "Gut gemacht!", "Super kassiert!", "Kassen-Profi!"][int(_score >= 4) + int(_score >= 8) + int(_score >= 11)])
		return
	_want = {}
	_typed = {}
	_back = []
	_given = 0
	_wrong = {}
	var ids := _prices.keys()
	var cards := 1 if _n <= 2 else randi_range(1, 3)
	for i in cards:
		var id: String = ids.pick_random()
		if _want.size() >= 2 and not _want.has(id):
			id = _want.keys()[0]
		_want[id] = int(_want.get(id, 0)) + 1
	_sum = 0
	for id: String in _want:
		_sum += int(_want[id]) * int(_prices[id])
	_part = 0
	_part_t = 0.0
	_wait = 1.0
	_face = {"skin": Color("f7c9a0").lerp(Color("8a5a3a"), pow(randf(), 1.5)), "hair": Guest.HAIRS.pick_random(), "shirt": Guest.SHIRTS.pick_random(), "style": randi() % 3, "name": Guest.NAMES.pick_random()}
	Game.park.desk.fast = 12.0
	Game.speak(_words())


func _words() -> String:
	var l := []
	for id: String in _want:
		l.push_back(Loc.f("%s %s", [TIMES[_want[id]], Desk.TICKETS[id].name]))
	var s := Loc.list(l, " und ")
	return Loc.f("%s, bitte!", s.left(1).to_upper() + s.substr(1))


func _change() -> int:
	return _given - _sum


func _laid() -> int:
	var s := 0
	for v: int in _back:
		s += v
	return s


func _key(i: int) -> Rect2:
	var n := _prices.size()
	var w := (KEYS.size.x - (n - 1) * 10.0) / n
	return Rect2(KEYS.position.x + i * (w + 10.0), KEYS.position.y, w, KEYS.size.y)


func _money_rect(i: int) -> Rect2:
	if i < 4:
		return Rect2(DRAWER.position.x + 16 + i * 120.0, DRAWER.position.y + 18, 110, 62)
	return Rect2(DRAWER.position.x + 130 + (i - 4) * 130.0, DRAWER.position.y + 90, 70, 70)


func _press_more(p: Vector2) -> void:
	if _part == 0:
		var ids := _prices.keys()
		for i in ids.size():
			if _key(i).has_point(p):
				_type(ids[i])
	elif _part == 1 and _part_t > 0.7:
		for i in CASH.size():
			if _money_rect(i).grow(4).has_point(p):
				_give(CASH[i])
				return
		if Rect2(40, 420, 290, 140).has_point(p) and not _back.is_empty():
			_back.pop_back()
			Sfx.ui("swish")


func _type(id: String) -> void:
	if int(_typed.get(id, 0)) >= int(_want.get(id, 0)):
		_wrong = {"id": id, "t": 0.5}
		_wait = maxf(0.0, _wait - 0.08)
		Sfx.ui("error")
		return
	_typed[id] = int(_typed.get(id, 0)) + 1
	Sfx.ui("key")
	if _typed.values().reduce(func(a: int, b: int) -> int: return a + b, 0) == _want.values().reduce(func(a: int, b: int) -> int: return a + b, 0):
		_pay()


func _pay() -> void:
	var o := [_sum]
	for r: int in [5, 10, 20, 50]:
		var v := int(ceil(_sum / float(r))) * r
		# am Anfang leichte Beträge, später auch ein großer Schein
		if v - _sum <= (10 if _n < 3 else 20 if _n < 5 else 45) and not v in o:
			o.push_back(v)
	_given = o[0] if o.size() == 1 else o[randi_range(1, o.size() - 1)]
	_part = 1
	_part_t = 0.0
	Sfx.ui("coin")
	Sfx.ui("drawer", 0.8)
	if _change() == 0:
		_pop(Vector2(185, 400), "Passt genau!", UiKit.GREEN)
		_good()


func _give(v: int) -> void:
	if _laid() + v > _change():
		_pop(Vector2(185, 400), "Das wäre zu viel!", UiKit.PINK)
		_wait = maxf(0.0, _wait - 0.05)
		Sfx.ui("error")
		return
	_back.push_back(v)
	Sfx.ui("coin" if v < 5 else "paper")
	if _laid() == _change():
		_good()


func _good() -> void:
	_part = 2
	_part_t = 0.0
	_ok += 1
	var pts := 2 if _wait > 0.45 else 1
	_score += pts
	_paper = 0.0
	Sfx.ui("cash", 0.8)
	_party(Vector2(185, 210), 12)
	_pop(Vector2(185, 330), "Danke!" if pts == 1 else "Das ging flott!", UiKit.GREEN)
	Game.count_stat("cashed")


func _step_more(dt: float) -> void:
	_part_t += dt
	if not _wrong.is_empty():
		_wrong.t -= dt
		if _wrong.t <= 0.0:
			_wrong = {}
	_drawer = move_toward(_drawer, 1.0 if _part == 1 or (_part == 2 and _part_t < 0.5) else 0.0, dt * 4.0)
	if _part < 2:
		_wait = maxf(0.0, _wait - dt / ((34.0 if _part == 0 else 40.0) - level * 4.0))
	else:
		_paper = minf(1.0, _paper + dt * 1.8)
		if _part_t > 1.7:
			_next()


## Trinkgeld statt Preis.
func _offer() -> void:
	var n := _ok * 12 + _stars * 40
	_prize = {"things": [], "money": n, "win": _stars > 0, "till": true}
	_msg = Loc.f("%d Münzen Trinkgeld!", n)
	_done("")


func _note(v: int, r: Rect2) -> void:
	var c := Color(TINT[v])
	if v >= 5:
		_box(Rect2(r.position + Vector2(0, 4), r.size), c.darkened(0.3), 9)
		_box(r, c, 9)
		_box(r.grow(-6), c.lightened(0.35), 6)
		_text(r.get_center(), str(v), int(r.size.y * 0.55))
	else:
		var m := r.get_center()
		draw_circle(m + Vector2(0, 4), r.size.x * 0.5, c.darkened(0.35), true, -1.0, true)
		draw_circle(m, r.size.x * 0.5, c, true, -1.0, true)
		draw_circle(m, r.size.x * 0.39, c.lightened(0.35), true, -1.0, true)
		_text(m, str(v), int(r.size.y * 0.52))


func _draw_person(m: Vector2) -> void:
	var glad := _part == 2
	var sad := _wait < 0.3 and not glad
	var y := -absf(sin(_t * 7.0)) * 10.0 if glad else sin(_t * 2.0) * 2.0
	m.y += y
	_oval(m + Vector2(0, 118), Vector2(78, 60), _face.shirt)
	var hair: Color = _face.hair
	if _face.style == 1:
		_box(Rect2(m + Vector2(-86, -66), Vector2(172, 150)), hair, 44)
	elif _face.style == 2:
		draw_circle(m + Vector2(0, -80), 24, hair, true, -1.0, true)
	_box(Rect2(m + Vector2(-76, -62), Vector2(152, 128)), _face.skin, 46)
	_box(Rect2(m + Vector2(-80, -70), Vector2(160, 40)), hair, 20)
	for s: float in [-1.0, 1.0]:
		if _face.style != 1:
			_box(Rect2(m + Vector2(s * 73 - 9, -58), Vector2(18, 52)), hair, 9)
		_oval(m + Vector2(s * 34, 4), Vector2(9, 14 if fmod(_t, 3.4) > 0.12 else 1.5), UiKit.INK)
		if fmod(_t, 3.4) > 0.12:
			draw_circle(m + Vector2(s * 34 + 3, -2), 3.2, Color.WHITE, true, -1.0, true)
		_oval(m + Vector2(s * 53, 28), Vector2(12, 8), Color(1.0, 0.45, 0.45, 0.40))
	if glad:
		draw_arc(m + Vector2(0, 20), 22, 0.1, PI - 0.1, 20, UiKit.INK, 7.0, true)
	elif sad:
		draw_arc(m + Vector2(0, 46), 16, PI + 0.3, TAU - 0.3, 16, UiKit.INK, 5.0, true)
	else:
		draw_arc(m + Vector2(0, 18), 18, 0.4, PI - 0.4, 16, UiKit.INK, 5.0, true)


func _draw_more() -> void:
	if _face.is_empty():
		_face = {"skin": Color("f7c9a0"), "hair": Color("8a5a3a"), "shirt": Color("4fc3f7"), "style": 1, "name": ""}
	# Fenster mit Gast
	_box(Rect2(30, 84, 310, 320), Color("bfe6fb"), 28)
	_draw_person(Vector2(185, 240))
	_box(Rect2(24, 372, 322, 200), Color("e9b87c"), 22)
	_box(Rect2(34, 382, 302, 180), Color("f4cf9b"), 16)
	if phase == PLAY:
		var words := _words() if _part < 2 else "Tschüss!"
		var parts := words.split(Loc.t(" und "))
		var lines_ := [words] if parts.size() == 1 else [parts[0] + Loc.t(" und "), parts[1]]
		_box(Rect2(38, 92, 294, 40 + 24.0 * (lines_.size() - 1)), Color.WHITE, 16)
		for i in lines_.size():
			_text(Vector2(185, 112 + i * 25), lines_[i], 20)
		# Geduld
		_box(Rect2(52, 350, 266, 14), Color(1, 1, 1, 0.7), 7)
		if _wait > 0.03:
			_box(Rect2(52, 350, 266 * _wait, 14), UiKit.GREEN if _wait > 0.45 else UiKit.ORANGE, 7)
		_text(Vector2(610, 548), Loc.f("Gast %d von %d", [mini(_n, GUESTS), GUESTS]), 22, UiKit.SOFT)
		_pic("star", Vector2(790, 546), 34)
		_text(Vector2(830, 548), str(_score), 26)
	# Geld auf dem Tresen
	if _part > 0:
		_text(Vector2(100, 402), "Vom Gast", 17, Color("8a5a2a"))
		var l := []
		var rest := _given
		for v: int in [100] + CASH:
			while rest >= v:
				rest -= v
				l.push_back(v)
		var gap := minf(74.0, 196.0 / maxf(1.0, l.size() - 1))
		for i in l.size():
			var v: int = l[i]
			_note(v, Rect2(48 + i * gap, 414, 72, 42) if v >= 5 else Rect2(52 + i * gap, 413, 44, 44))
		_text(Vector2(268, 402), Loc.f("macht %d", _given), 17, Color("8a5a2a"))
		if _change() > 0:
			_text(Vector2(92, 478), "Zurück", 17, Color("8a5a2a"))
			for i in _back.size():
				var v: int = _back[i]
				_note(v, Rect2(48 + (i % 5) * 50, 492 + (i / 5) * 24, 72, 42) if v >= 5 else Rect2(52 + (i % 5) * 50, 491 + (i / 5) * 24, 44, 44))
	# Kasse
	_box(Rect2(350, 84, 524, 230), Color("2467b8"), 30)
	_box(Rect2(350, 78, 524, 228), Color("2f7fd6"), 30)
	_box(Rect2(370, 92, 484, 74), Color("d9a520"), 14)
	_box(Rect2(376, 98, 472, 62), Color("17342a"), 10)
	var green := Color("7dff9a")
	if _part == 0:
		var now := 0
		for id: String in _typed:
			now += int(_typed[id]) * int(_prices[id])
		_text(Vector2(500, 130), "Summe", 26, Color(green, 0.7))
		_text(Vector2(730, 130), str(now), 46, green)
	elif _change() > 0 and _part == 1:
		if Game.difficulty == "hard":
			_text(Vector2(500, 130), "%d - %d = ?" % [_given, _sum], 30, Color(green, 0.8))
		else:
			_text(Vector2(500, 130), Loc.f("Zurück: %d", _change()), 32, green)
		_text(Vector2(740, 130), Loc.f("liegt: %d", _laid()), 26, Color(green, 0.75))
	else:
		_text(Vector2(612, 130), "Vielen Dank!", 38, green)
	var ids := _prices.keys()
	for i in ids.size():
		var id: String = ids[i]
		var r := _key(i)
		var need: bool = phase == PLAY and _part == 0
		var bad: bool = _wrong.get("id", "") == id
		var jig := Vector2(sin(_t * 60.0) * 4.0, 0) if bad else Vector2.ZERO
		var over := r.has_point(_mouse) and need
		_box(Rect2(r.position + Vector2(0, 7) + jig, r.size), Color("b9ae94"), 16)
		_box(Rect2(r.position + jig + Vector2(0, 3 if over and _down else 0), r.size), Color("ffd0d0") if bad else Color.WHITE if over else Color("fff4da"), 16)
		_pic(Desk.TICKETS[id].icon, r.position + jig + Vector2(r.size.x * 0.5 - 22, 32), 40)
		_text(r.position + jig + Vector2(r.size.x * 0.5 + 24, 32), str(_prices[id]), 26)
		_text(r.position + jig + Vector2(r.size.x * 0.5, 72), Desk.TICKETS[id].name, 15 if ids.size() > 3 else 18)
		if int(_typed.get(id, 0)) > 0:
			draw_circle(r.position + Vector2(r.size.x - 10, 8), 17, UiKit.PINK, true, -1.0, true)
			_text(r.position + Vector2(r.size.x - 10, 8), str(_typed[id]), 22, Color.WHITE)
	# Bon
	if _part == 2:
		_box(Rect2(700, 60 - _paper * 46.0, 96, 40 + _paper * 22.0), Color.WHITE, 6)
		_pic("ticket", Vector2(748, 74 - _paper * 40.0), 34)
	# Schublade
	var dy := _drawer * 1.0
	if dy > 0.02:
		var h := DRAWER.size.y * dy
		_box(Rect2(DRAWER.position - Vector2(10, 14), Vector2(DRAWER.size.x + 20, h + 26)), Color("1d5499"), 22)
		_box(Rect2(DRAWER.position, Vector2(DRAWER.size.x, h)), Color("f3e6c8"), 16)
		if dy > 0.9:
			for i in CASH.size():
				var r := _money_rect(i)
				var fits: bool = _part == 1 and _laid() + CASH[i] <= _change()
				if fits and r.has_point(_mouse):
					r.position.y -= 4
				_note(CASH[i], r)
				if not fits and _part == 1:
					_box(r, Color(0.95, 0.9, 0.78, 0.55), 10)
	else:
		_box(Rect2(DRAWER.position - Vector2(10, 14), DRAWER.size + Vector2(20, 26)), Color("1d5499"), 22)
		_box(DRAWER, Color("2a66b4"), 16)
		_box(Rect2(552, 398, 120, 26), Color("d9a520"), 13)
		_pic("coin", Vector2(612, 370), 40)
	if phase == PLAY and _part == 0 and _part_t > 4.0 and _n == 1:
		for i in ids.size():
			if int(_typed.get(ids[i], 0)) < int(_want.get(ids[i], 0)):
				_pic("hand", _key(i).get_center() + Vector2(20, 34 + sin(_t * 5.0) * 7.0), 54)
	elif phase == PLAY and _part == 1 and _change() > 0 and _part_t > 4.0 and _back.is_empty() and _n <= 2:
		for i in CASH.size():
			if CASH[i] <= _change():
				_pic("hand", _money_rect(i).get_center() + Vector2(20, 26 + sin(_t * 5.0) * 7.0), 54)
				break
