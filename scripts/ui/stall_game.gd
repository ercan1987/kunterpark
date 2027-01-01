class_name StallGame
extends MiniGame
## Alle acht Spielbuden mit Stufen, Losen und Kapseln, dazu vier eigene Spiele:
## Tierrennen (gegen Parkgäste oder Freunde), Ringe werfen, Krakel-Klopfen und Sternengreifer.

signal race_call                 ## Freunde zum Rennen einladen
signal race_say(m: Dictionary)   ## Nachricht an die anderen im Rennen

const LANES := [Color("ff5d6c"), Color("ffc22e"), Color("5fc64a"), Color("3f9fe8"), Color("a673ea")]
const GOAL := 30
const TIP := {
	"game_race": ["Schnipp die Kugel die Rampe hinauf.", "Vorne 1 Schritt, Mitte 2, ganz hinten 3.", "Hinten fährt das Loch: Ziel dorthin, wo es gleich ist!", "Wer zuerst im Ziel ist, gewinnt!"],
	"game_rings": ["Zieh den Ring zurück wie eine Schleuder", "und lass ihn über eine Flasche fallen.", "Weiter hinten gibt es mehr Punkte.", "Du hast acht Ringe."],
	"game_whack": ["Tippe auf jeden Krakel, der herausschaut.", "Mit Helm braucht er zwei Schläge.", "Goldene bringen 5 Punkte.", "Aber triff nicht Theo: das kostet 4!"],
	"game_claw": ["Bewege den Greifer und tippe zum Zupacken.", "Er pendelt, also warte einen Moment.", "Triff die Mitte, sonst rutscht die Kapsel weg.", "Du hast drei Versuche."],
}

var up := false                  ## Stufe geschafft
var rec := false                 ## neuer Rekord
var lose := 0
var caps: Array = []             ## Kapseln, die noch zu öffnen sind
var got := {}                    ## zuletzt geöffnete Figur
var _all: Array = []             ## alles aus dieser Runde
var _open_t := -1.0
var _view: PalView
# Rennen
var peers: Array = []            ## [{id, name}] Freunde, die mitmachen
var host_name := ""
var host := ""                   ## leer: ich starte selbst
var lobby := -1.0
var run: Array = []              ## {name, n (Schritte), x (gezeigt), kind: me|npc|peer, id, t}
var _marbles: Array = []
var _flick := Vector2.ZERO
var _flicking := false
var _cool := 0.0
var _count := 0.0
var _place := 0
var _npc_t := 0.0
var _beast: Texture2D
# Ringe
var _rings := 8
var _ring := {}
var _bottles: Array = []
# Krakel
var _holes: Array = []
var _next := 0.0
var _ham := Vector2(450, 300)
var _ham_t := 9.0
# Greifer
var _pile: Array = []
var _cx := 450.0
var _cv := 0.0
var _swing := 0.0
var _sv := 0.0
var _cy := 150.0
var _cs := "move"                ## move, down, grip, up, carry
var _hold := {}
var _slip := -1.0


func setup(k: String, l: float) -> void:
	lv = Pals.level(k)
	super(k, 1.0 + (lv - 1) * 0.16)
	level = 1.0 + (lv - 1) * 0.16


func _rules() -> Array:
	return TIP[kind] if TIP.has(kind) else super()


func _intro() -> void:
	super()
	if kind == "game_race":
		_beast = load("res://assets/thumbs/%s.png" % ModelsFair.RACERS.get(Game.isle, "race_horse"))
		if friends():
			_btns = [_btn(Rect2(150, 462, 290, 76), "Los geht's!", UiKit.GREEN, _begin), _btn(Rect2(460, 462, 290, 76), "Mit Freunden", UiKit.BLUE, call_friends)]


## Kapsel von der Preiswand: gleich öffnen.
func unwrap(tier: int) -> void:
	kind = "game_prize"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_touch = Game.touch
	phase = DONE
	caps = [tier]
	_open()


func friends() -> bool:
	return Net.online() and Game.park and Game.park.meet and not Game.park.meet.buddies.is_empty()


# --- Belohnung ------------------------------------------------------------------------------------

func _finish(stars: int, text: String) -> void:
	if phase != PLAY:
		return
	rec = _score > Pals.best(kind) and Pals.best(kind) > 0
	up = Pals.played(kind, stars, _score)
	lose = [1, 5, 10, 18][stars] + (lv - 1) * stars / 2
	if kind != "game_claw":
		var c := Pals.capsule(stars, lv)
		if c >= 0:
			caps.push_back(c)
	super(stars, text)


func _landed(f: Array) -> void:
	_score = 0
	var st := 0
	_msg = "Leider nichts. Nächstes Mal!"
	if f[0] == "l":
		lose = int(f[1])
		st = 1 if lose < 20 else 2
		_msg = Loc.f("%d Lose!", lose)
	elif f[0] == "c":
		caps.push_back(int(f[1]))
		st = 3 if f[1] == 2 else 2
		_msg = Pals.CAPS[f[1]][0] + "!"
	phase = STARS
	_pt = 0.0
	_stars = st
	_btns = []
	if st > 0:
		_party(_wheel_c() - Vector2(0, 150), 24 * st)
	Sfx.ui("fanfare" if st > 1 else "star" if st == 1 else "page")


## Nach den Sternen: Lose gutschreiben, dann die Kapseln.
func _offer() -> void:
	Pals.data().t = int(Pals.data().t) + lose
	_prize = {"things": [], "money": 0, "win": _stars > 0}
	phase = DONE
	_pt = 0.0
	Sfx.ui("coin")
	_menu()


func _menu() -> void:
	if kind == "game_prize" and caps.is_empty():
		_btns = [_btn(Rect2(300, 498, 300, 72), "Fertig", UiKit.GREEN, queue_free)]
	elif not caps.is_empty():
		_btns = [_btn(Rect2(300, 492, 300, 78), "Kapsel öffnen!", UiKit.PINK, _open)]
	else:
		_btns = [_btn(Rect2(180, 498, 260, 72), "Nochmal spielen", UiKit.YELLOW, func() -> void:
				finished.emit(_prize)
				again.emit()),
			_btn(Rect2(460, 498, 260, 72), "Fertig", UiKit.GREEN, func() -> void:
				finished.emit(_prize)
				queue_free())]


func _open() -> void:
	_drop_view()
	_btns = []
	_open_t = 0.0
	got = {}
	Sfx.ui("page")


func _drop_view() -> void:
	if _view:
		_view.queue_free()
		_view = null


func _show_pal() -> void:
	var tier: int = caps.pop_front()
	got = Pals.open(tier, kind)
	got["tier"] = tier
	_all.push_back(got)
	var r := Pals.rarity(got.i)
	Sfx.ui("fanfare" if r >= 2 else "star")
	_party(Vector2(450, 260), 24 + r * 26)
	var k := _scale()
	_view = PalView.new(got.i, Vector2(300, 300) * k)
	add_child(_view)
	_place_view()
	Game.speak(Pals.title(got.i))
	if r >= 3:
		Game.count_stat("rare_pals")
	_menu()


func _place_view() -> void:
	if _view:
		var k := _scale()
		_view.size = Vector2(300, 300) * k
		_view.position = size * 0.5 + (Vector2(300, 128) - F * 0.5) * k


func step(dt: float) -> void:
	super(dt)
	_place_view()
	if _open_t >= 0.0:
		var was := _open_t
		_open_t += dt
		_shake = maxf(_shake, clampf(_open_t - 0.2, 0.0, 1.0) * 0.35 if _open_t < 1.15 else 0.0)
		for q: float in [0.3, 0.6, 0.9]:
			if was < q and _open_t >= q:
				Sfx.ui("key", 0.8)
		if was < 1.15 and _open_t >= 1.15:
			Sfx.ui("pop")
			_show_pal()
		if _open_t > 1.6:
			_open_t = -1.0
	if kind == "game_race" and lobby >= 0.0 and phase == INTRO:
		lobby -= clampf(get_process_delta_time(), dt, 1.0)      # echte Zeit, auch auf langsamen Geräten
		if lobby <= 0.0 and host == "":
			_go_online()
		elif lobby <= 0.0:
			host = ""      # der andere ist weg: dann eben gegen Parkgäste
			_btns = [_btn(Rect2(300, 462, 300, 76), "Los geht's!", UiKit.GREEN, _begin)]


func _draw_intro() -> void:
	var s := Pals.set_of(kind)
	_box(Rect2(170, 404, 560, 42), Color("fff1c4"), 20)
	_text(Vector2(450, 425), Loc.f("Stufe %d von %d     Rekord %d     %s %d von 6", [lv, Pals.MOST, Pals.best(kind), Pals.SETS[s][1], Pals.in_set(s)]) if kind != "game_wheel" else Loc.f("%s %d von 6", [Pals.SETS[s][1], Pals.in_set(s)]), 21)
	if lobby >= 0.0:
		draw_rect(Rect2(6, 6, 888, 588), Color(1.0, 0.98, 0.93, 0.94))
		_text(Vector2(450, 130), "Wer rennt mit?", 44, UiKit.PINK)
		_text(Vector2(450, 190), Loc.f("Es geht los in %d", ceili(lobby)) if host == "" else "Gleich geht es los!", 30)
		var l := ["Du"] + ([host_name] if host != "" else []) + peers.map(func(p: Dictionary) -> String: return p.name)
		for i in 5:
			_box(Rect2(250, 230 + i * 46, 400, 40), LANES[i] if i < l.size() else Color("e6e2f0"), 14)
			_text(Vector2(450, 250 + i * 46), l[i] if i < l.size() else "Parkgast", 24, Color.WHITE if i < l.size() else UiKit.SOFT)


func _draw_reward() -> bool:
	_reward()
	return true


func _reward() -> void:
	draw_rect(Rect2(6, 6, 888, 588), Color(1.0, 0.98, 0.93, 0.94))
	if got.is_empty() and _open_t < 0.0:
		_text(Vector2(450, 100), _msg, 38)
		_pic("ticket", Vector2(300, 200), 92)
		_text(Vector2(440, 200), Loc.f("+%d Lose", lose), 44, UiKit.PINK)
		_text(Vector2(450, 262), Loc.f("Du hast jetzt %d Lose für die Preiswand.", int(Pals.data().t)), 24, UiKit.SOFT)
		if up:
			_box(Rect2(230, 296, 440, 54), Color("ffe08a"), 26)
			_text(Vector2(450, 322), Loc.f("Stufe %d erreicht! Es wird schwerer.", (lv + 1)), 26)
		elif rec:
			_box(Rect2(280, 296, 340, 54), Color("c8f0c0"), 26)
			_text(Vector2(450, 322), Loc.f("Neuer Rekord: %d!", _score), 26)
		for i in caps.size():
			_capsule(Vector2(450 + (i - (caps.size() - 1) * 0.5) * 120.0, 420 + sin(_t * 3.0 + i) * 6.0), 46.0, caps[i])
		if caps.is_empty():
			_text(Vector2(450, 420), "Für eine Kapsel brauchst du mehr Sterne.", 24, UiKit.SOFT)
		return
	if got.is_empty():
		_capsule(Vector2(450, 300) + Vector2(sin(_t * 50.0) * 9.0 * clampf(_open_t, 0.0, 1.0), 0), 120.0, caps[0] if not caps.is_empty() else 0, clampf((_open_t - 1.0) * 4.0, 0.0, 1.0))
		return
	var r := Pals.rarity(got.i)
	var c := Color(Pals.RARE[r][1])
	for i in 14:
		var a := i * TAU / 14.0 + _t * 0.25
		draw_colored_polygon(PackedVector2Array([Vector2(450, 280), Vector2(450, 280) + Vector2.from_angle(a) * 250.0, Vector2(450, 280) + Vector2.from_angle(a + 0.2) * 250.0]), Color(c, 0.10 + r * 0.05))
	_oval(Vector2(450, 408), Vector2(108, 18), Color(0.2, 0.1, 0.3, 0.12))
	var w := 200.0 + r * 24.0
	_box(Rect2(450 - w * 0.5, 62, w, 40), c, 20)
	_text(Vector2(450, 82), Pals.RARE[r][0] + "!", 25, Color.WHITE)
	_text(Vector2(450, 440), Pals.title(got.i), 38)
	if got.new:
		var s: int = got.i / 6
		_text(Vector2(450, 474), Loc.f("Neu! %s", ("Eine Geheimfigur!" if got.i >= 48 else Loc.f("%s: %d von 6", [Pals.SETS[s][1], Pals.in_set(s)]))), 23, UiKit.PINK)
	else:
		_text(Vector2(450, 474), Loc.f("Hast du schon. Dafür gibt es %d Lose.", got.back), 23, UiKit.SOFT)


func _draw_more() -> void:
	match kind:
		"game_race": _draw_race()
		"game_rings": _draw_rings()
		"game_whack": _draw_whack()
		"game_claw": _draw_claw()


func _begin_more() -> void:
	match kind:
		"game_race": _begin_race()
		"game_rings":
			_rings = 8
			_ring = {}
			_bottles.clear()
			for r in 3:
				for i in [6, 5, 4][r]:
					_bottles.push_back({"r": r, "i": i, "p": [1, 2, 4][r] if not (r == 2 and i == 2) else 7, "on": false, "wob": 0.0})
		"game_whack":
			_left = 30.0
			_holes.clear()
			for i in 9:
				_holes.push_back({"k": "", "t": 0.0, "stay": 1.0, "hp": 1, "bonk": 0.0})
			_next = 0.6
			_streak = 0
		"game_claw":
			_tries = 3
			_pile.clear()
			for i in 26:
				var row := 0 if i < 11 else 1 if i < 20 else 2
				var j := i if i < 11 else i - 11 if i < 20 else i - 20
				var r2 := randf()
				_pile.push_back({"p": Vector2(170 + row * 30 + j * 56 + randf_range(-6, 6), 446 - row * 44 + randf_range(-5, 5)), "c": 2 if r2 < 0.09 else 1 if r2 < 0.36 else 0, "row": row})
			_cx = 450.0
			_cs = "move"
			_cy = 150.0
			_hold = {}


func _press_more(p: Vector2) -> void:
	match kind:
		"game_race":
			if _count <= 0.0 and _cool <= 0.0:
				_flicking = true
				_flick = Vector2.ZERO
		"game_rings":
			if _ring.is_empty() and _rings > 0:
				_aiming = true
				_pull = Vector2.ZERO
		"game_whack": _whack(p)
		"game_claw":
			if not _touch and _cs == "move":
				_drop_claw()


func release(p: Vector2) -> void:
	super(p)
	if phase != PLAY:
		return
	match kind:
		"game_race":
			if _flicking:
				_flicking = false
				if _flick.y < -26.0:
					_roll_ball()
		"game_rings":
			if _aiming:
				_aiming = false
				if _pull.length() > 22.0:
					_rings -= 1
					_ring = {"to": _aim_ring(), "t": 0.0}
					Sfx.ui("swish")
		"game_claw":
			if _touch and _cs == "move":
				_drop_claw()


func _dragged() -> void:
	super()
	if phase != PLAY:
		return
	if kind == "game_race" and _flicking:
		_flick = (_mouse - _marble_home()).limit_length(230.0)
	elif kind == "game_rings" and _aiming:
		_pull = (_mouse - _ball_home()).limit_length(190.0)


func _step_more(dt: float) -> void:
	match kind:
		"game_race": _step_race(dt)
		"game_rings": _step_rings(dt)
		"game_whack": _step_whack(dt)
		"game_claw": _step_claw(dt)


# --- 5. Tierrennen ------------------------------------------------------------------------------------

func call_friends() -> void:
	lobby = 12.0
	peers.clear()
	_btns = [_btn(Rect2(300, 480, 300, 66), "Sofort starten", UiKit.GREEN, _go_online)]
	race_call.emit()


## Der Gastgeber legt fest, wer auf welcher Bahn läuft.
func _go_online() -> void:
	if phase != INTRO:
		return
	lobby = -1.0
	var l := [{"id": Net.me, "name": Net.my_name()}]
	for p: Dictionary in peers.slice(0, 4):
		l.push_back(p)
	race_say.emit({"k": "rg", "p": l.map(func(q: Dictionary) -> Array: return [q.id, q.name])})
	start_with(l)


func start_with(l: Array) -> void:
	run.clear()
	for q: Dictionary in l:
		run.push_back({"name": "Du" if q.id == Net.me else q.name, "n": 0, "x": 0.0, "kind": "me" if q.id == Net.me else "peer", "id": q.id, "end": 0.0, "hop": 0.0})
	lobby = -1.0
	_begin()


func _begin_race() -> void:
	if run.is_empty():
		run = [{"name": "Du", "n": 0, "x": 0.0, "kind": "me", "id": "", "end": 0.0, "hop": 0.0}]
	var names: Array = (Guest.GIRLS + Guest.BOYS)
	names.shuffle()
	while run.size() < 5:
		run.push_back({"name": names[run.size()], "n": 0, "x": 0.0, "kind": "npc", "id": "", "end": 0.0, "hop": 0.0, "t": randf_range(0.5, 1.4), "s": randf_range(0.7, 1.14)})
	if host == "" and peers.is_empty():
		run.shuffle()
	_count = 3.4
	_place = 0
	_marbles.clear()
	_cool = 0.0


func me() -> Dictionary:
	for r: Dictionary in run:
		if r.kind == "me":
			return r
	return run[0]


func _marble_home() -> Vector2:
	return Vector2(450, 556)


var _lid := 0.0                    ## so lange ist das Dreierloch noch zu

## Löcher der Rampe: [Ort, Schritte, Fangweite]. Vorne steht alles still, die Zweier pendeln, und der einzige
## Dreier fährt schnell hin und her. ahead: wo die Löcher in so vielen Sekunden sind.
func _pits(ahead := 0.0) -> Array:
	var o := []
	var t := _t + ahead
	for i in 5:
		var s := 0.0 if lv < 5 else sin(t * 0.9) * (lv * 2.0)
		o.push_back([Vector2(450.0 + (i - 2.0) * 66.0 + s, 478.0), 1, 23.0 - lv * 0.4])
	for i in 3:
		o.push_back([Vector2(450.0 + (i - 1.0) * 92.0 + sin(t * (0.9 + lv * 0.08) + 1.0) * (24.0 + lv * 2.0), 434.0), 2, 17.0 - lv * 0.3])
	o.push_back([Vector2(450.0 + sin(t * (1.35 + lv * 0.11)) * 108.0, 392.0), 3, 12.0 - lv * 0.25])
	return o


const ROLL := 0.33                 ## so lange rollt die Kugel, in der Zeit fahren die Löcher weiter


func _landing() -> Vector2:
	return Vector2(450.0 + _flick.x * 1.15, 556.0 + _flick.y * 0.98)


func _roll_ball() -> void:
	# je kräftiger der Wurf, desto mehr verspringt die Kugel
	var to := _landing() + Vector2(randfn(0.0, 1.0), randfn(0.0, 1.0)) * (1.5 + _flick.length() * 0.012 + lv * 0.25)
	_marbles.push_back({"to": to, "t": 0.0, "pit": -2, "n": 0})
	_cool = 0.6
	Sfx.ui("swish", 0.6)


func advance(r: Dictionary, n: int) -> void:
	if r.n >= GOAL:
		return
	r.n = mini(GOAL, r.n + n)
	r.hop = 1.0
	if r.n >= GOAL:
		_place += 1
		r.end = float(_place)
		if r.kind == "me":
			_score = int(maxf(1.0, 200.0 - _pt * 2.0)) + (4 - _place) * 100
	if r.kind == "me" and not (peers.is_empty() and host == ""):
		race_say.emit({"k": "rp", "n": r.n})


## Ein Freund ist weitergekommen.
func peer_at(id: String, n: int) -> void:
	for r: Dictionary in run:
		if r.id == id and r.kind == "peer" and n > r.n:
			advance(r, n - r.n)


## Damit es spannend bleibt: Wer hinter dem Spieler liegt, legt zu, wer weit davonläuft, wird gemütlicher.
func _chase(ahead: int, lead: int) -> float:
	if ahead < -4:
		return 1.35 + lv * 0.09
	if ahead > 5:
		return 0.32 if lv < 3 else 0.5 if lv < 5 else 0.75 if lv < 7 else 0.9
	return 1.1 if lead - me().n - ahead > 7 else 1.0


func _step_race(dt: float) -> void:
	if _count > 0.0:
		var was := ceili(_count - 0.4)
		_count -= dt
		if ceili(_count - 0.4) != was:
			Sfx.ui("bell" if _count < 0.5 else "key")
		return
	_cool -= dt
	_lid -= dt
	for m: Dictionary in _marbles.duplicate():
		m.t += dt * 1.9
		if m.pit == -2 and m.t >= ROLL * 1.9:         # erst wenn die Kugel oben ist, zählt, wo das Loch gerade steht
			m.pit = -1
			var l := _pits()
			for i in l.size():
				if (l[i][0] as Vector2).distance_to(m.to) < float(l[i][2]) and not (l[i][1] == 3 and _lid > 0.0):
					m.pit = i
					m.n = l[i][1]
					m.to = l[i][0]
			if m.pit < 0:
				_cool = maxf(_cool, 0.75)         # daneben: Die Kugel muss erst zurückrollen
			elif m.n == 3:
				_lid = 2.6
		if m.t >= 1.0:
			_marbles.erase(m)
			if m.pit >= 0:
				advance(me(), m.n)
				_streak += 1
				if _streak % 4 == 0:            # vier Treffer am Stück: Galopp
					advance(me(), 1)
					_pop(Vector2(450, 380), "Galopp! +1", Color("e8890c"))
				_pop(m.to, "+%d" % m.n, UiKit.PINK)
				Sfx.ui("star" if m.n > 2 else "pop")
			else:
				_streak = 0
	var lead := 0
	for r: Dictionary in run:
		lead = maxi(lead, r.n)
	for r: Dictionary in run:
		r.x = lerpf(r.x, float(r.n), 1.0 - exp(-dt * 5.0))
		r.hop = maxf(0.0, r.hop - dt * 1.6)
		if r.kind == "npc" and (host == "" or peers.is_empty() and host == ""):
			r.t -= dt
			if r.t <= 0.0:
				r.t = randf_range(0.85, 1.45) / (r.s * (0.62 + lv * 0.066) * _chase(r.n - int(me().n), lead))
				var q := randf()
				advance(r, 0 if q < 0.27 else 1 if q < 0.62 else 2 if q < 0.88 else 3)
	if not peers.is_empty() and host == "":
		_npc_t -= dt
		if _npc_t <= 0.0:
			_npc_t = 0.5
			race_say.emit({"k": "rn", "a": run.map(func(r: Dictionary) -> int: return r.n if r.kind == "npc" else -1), "o": run.map(func(r: Dictionary) -> String: return r.name if r.kind == "npc" else "")})
	var mine := me()
	if mine.end > 0.0 or _place >= 4 or _pt > 110.0:
		var pl := int(mine.end) if mine.end > 0.0 else _place + 1
		if mine.end == 0.0:
			_score = mine.n
		_finish([0, 3, 2, 1, 0, 0][clampi(pl, 1, 5)], ["", "Gewonnen! Du bist Erster!", "Zweiter Platz! Ganz knapp!", "Dritter Platz!", "Vierter Platz.", "Fünfter Platz."][clampi(pl, 1, 5)])


## Stand der Parkgäste, wie der Gastgeber ihn sieht.
func npcs_at(a: Array, names: Array) -> void:
	var k := 0
	for r: Dictionary in run:
		if r.kind == "npc" or r.kind == "far":
			while k < a.size() and int(a[k]) < 0:
				k += 1
			if k < a.size():
				r.kind = "far"
				r.name = str(names[k]).left(14)
				if int(a[k]) > r.n:
					advance(r, int(a[k]) - r.n)
				k += 1


func _draw_race() -> void:
	# Bahnen
	_box(Rect2(30, 76, 840, 262), Color("7cc46a"), 22)
	for i in run.size():
		var r: Dictionary = run[i]
		var y := 86.0 + i * 49.0
		_box(Rect2(40, y, 820, 45), Color("e3bd84") if i % 2 else Color("dcb277"), 10)
		_box(Rect2(44, y + 4, 118, 37), LANES[i], 12)
		_text(Vector2(103, y + 23), str(r.name).left(10), 20, Color.WHITE)
		for q in 6:
			draw_rect(Rect2(806 + (q % 2) * 7, y + q * 7.5, 7, 7.5), Color("38304f"))
			draw_rect(Rect2(806 + ((q + 1) % 2) * 7, y + q * 7.5, 7, 7.5), Color.WHITE)
		var x: float = 196.0 + float(r.x) / GOAL * 604.0
		var hop: float = absf(sin(_t * 13.0 + i)) * 9.0 * clampf(r.hop * 2.0, 0.0, 1.0)
		_oval(Vector2(x, y + 38), Vector2(24, 5), Color(0.2, 0.1, 0.0, 0.2))
		if _beast:
			draw_set_transform_matrix(_base * Transform2D(sin(_t * 13.0 + i) * 0.1 * clampf(r.hop * 2.0, 0.0, 1.0), Vector2(x, y + 19 - hop)))
			draw_texture_rect(_beast, Rect2(-31, -31, 62, 62), false)
			draw_set_transform_matrix(_base)
		if r.kind == "me":
			draw_colored_polygon(PackedVector2Array([Vector2(x - 9, y - 9 - hop), Vector2(x + 9, y - 9 - hop), Vector2(x, y + 1 - hop)]), Color("e2455a"))
		if r.end > 0.0:
			_text(Vector2(842, y + 23), "%d." % int(r.end), 26, Color("e2455a") if r.kind == "me" else UiKit.INK)
	# Rampe
	draw_colored_polygon(PackedVector2Array([Vector2(286, 350), Vector2(614, 350), Vector2(664, 596), Vector2(236, 596)]), Color("a5673a"))
	draw_colored_polygon(PackedVector2Array([Vector2(300, 360), Vector2(600, 360), Vector2(646, 590), Vector2(254, 590)]), Color("3f8a5c"))
	draw_line(Vector2(322, 397), Vector2(578, 397), Color(0, 0, 0, 0.16), 7.0, true)
	for e: Array in _pits():
		var p: Vector2 = e[0]
		var big: float = [1.0, 0.86, 0.72][e[1] - 1]
		_oval(p, Vector2(22, 14) * big, [Color.WHITE, Color("ffd23f"), Color("ff8ac5")][e[1] - 1])
		_oval(p + Vector2(0, 1), Vector2(17, 10) * big, Color("20202e") if e[1] < 3 or _lid <= 0.0 else Color("ff8ac5"))
		_text(p + Vector2(0, -21), str(e[1]), 17, Color(1, 1, 1, 0.8))
	for m: Dictionary in _marbles:
		var k: float = m.t
		var p := _marble_home().lerp(m.to, 1.0 - pow(1.0 - minf(1.0, k * 1.6), 2.0))
		if m.pit == -1 and k > 0.62:
			p = (m.to as Vector2).lerp(_marble_home() + Vector2(0, 40), (k - 0.62) * 2.6)
		elif m.pit >= 0 and k > 0.62:
			p = m.to
		_oval(p + Vector2(0, 5), Vector2(13, 6), Color(0, 0, 0, 0.2))
		draw_circle(p, 13.0 * (1.0 if m.pit < 0 or k < 0.62 else 1.0 - (k - 0.62) * 2.2), Color("fff6e0"), true, -1.0, true)
	if _cool <= 0.0 and phase == PLAY:
		var at := _marble_home()
		if _flicking and _flick.y < -10.0:
			draw_line(at, at + _flick * 0.45, Color(1, 1, 1, 0.9), 7.0, true)
			if lv <= 2:            # später muss man es im Gefühl haben
				draw_arc(_landing(), 17, 0, TAU, 22, Color(1, 1, 1, 0.9), 3.5, true)
		draw_circle(at, 17, Color("fff6e0"), true, -1.0, true)
		draw_circle(at + Vector2(-5, -6), 5, Color.WHITE, true, -1.0, true)
		if _pt < 6.0 and not _flicking and _count <= 0.0:
			var q := fmod(_t * 0.8, 1.0)
			_pic("hand", at + Vector2(24, 26 - q * 90), 54, Color(1, 1, 1, sin(q * PI)))
	if _count > 0.0:
		_text(Vector2(450, 210), str(ceili(_count - 0.4)) if _count > 0.4 else "Los!", 120, Color("e2455a"))


# --- 6. Ringe werfen ------------------------------------------------------------------------------------

func _bottle_pos(b: Dictionary) -> Vector2:
	var n: int = [6, 5, 4][b.r]
	var s := 0.0 if lv < 3 else sin(_t * (0.7 + lv * 0.06) + b.r * 1.7) * (16.0 + lv * 6.0) * (1.0 if b.r % 2 else -1.0)
	return Vector2(450.0 + (b.i - (n - 1) * 0.5) * [112.0, 118.0, 124.0][b.r] + s, [398.0, 304.0, 216.0][b.r])


func _aim_ring() -> Vector2:
	var sway := Vector2(sin(_t * 2.3), cos(_t * 3.1)) * (6.0 + lv * 2.6)
	return (Vector2(450, 400) + Vector2(-_pull.x * 1.75, -_pull.y * 1.55) + sway).clamp(Vector2(60, 90), Vector2(840, 440))


func _step_rings(dt: float) -> void:
	if not _ring.is_empty():
		_ring.t += dt * 1.5
		if _ring.t >= 1.0:
			var best := {}
			var bd := 20.0 - lv * 0.45
			for b: Dictionary in _bottles:
				var d := (_bottle_pos(b) - Vector2(0, 46)).distance_to(_ring.to)
				if d < 44.0:
					b.wob = 1.0
				if d < bd and not b.on:
					bd = d
					best = b
			if best.is_empty():
				_streak = 0
				_pop(_ring.to, "Klirr!" if _bottles.any(func(b: Dictionary) -> bool: return b.wob >= 1.0) else "Daneben!", UiKit.SOFT)
				Sfx.ui("clank", 0.6)
			else:
				best.on = true
				_streak += 1
				var n: int = best.p + (1 if _streak >= 3 else 0)
				_score += n
				_pop(_ring.to, "+%d" % n, Color("e8890c") if best.p > 4 else UiKit.PINK)
				Sfx.ui("star" if best.p > 2 else "bell")
				if best.p > 4:
					_party(_ring.to, 24)
			_ring = {}
			_next_t = 0.0
	for b: Dictionary in _bottles:
		b.wob = maxf(0.0, b.wob - dt * 1.6)
	if _rings <= 0 and _ring.is_empty():
		_next_t += dt
		if _next_t > 0.9:
			_finish(int(_score >= 8) + int(_score >= 15) + int(_score >= 23), Loc.f("%d Punkte mit acht Ringen!", _score))


func _draw_rings() -> void:
	_box(Rect2(40, 84, 820, 380), Color("9ad7b0"), 26)
	for r in 3:
		var y: float = [430.0, 336.0, 248.0][r]
		_box(Rect2(90 + r * 26, y - 8, 720 - r * 52, 26), Color("a5673a"), 9)
	for r in [2, 1, 0]:
		for b: Dictionary in _bottles:
			if b.r != r:
				continue
			var p := _bottle_pos(b)
			var c: Color = Color("ffc832") if b.p > 4 else [Color("5fc3f0"), Color("6fd07a"), Color("ff8fc0")][r]
			draw_set_transform_matrix(_base * Transform2D(sin(_t * 26.0) * 0.12 * b.wob, p + Vector2(0, 26)))
			_box(Rect2(-19, -46, 38, 48), c, 11)
			_box(Rect2(-7, -84, 14, 44), c.lightened(0.15), 5)
			_box(Rect2(-9, -88, 18, 8), Color.WHITE, 4)
			draw_rect(Rect2(-13, -38, 6, 30), Color(1, 1, 1, 0.45))
			_text(Vector2(2, -20), str(b.p), 22, Color.WHITE)
			if b.on:
				_ring_art(Vector2(0, -42), 25.0)
			draw_set_transform_matrix(_base)
	var home := _ball_home()
	if _aiming and _pull.length() > 8.0:
		var to := _aim_ring()
		for i in 8:
			var k := (i + 1) / 9.0
			draw_circle(home.lerp(to, k) - Vector2(0, sin(k * PI) * 110.0), 6.0 - k * 3.0, Color(1, 1, 1, 0.95), true, -1.0, true)
		draw_arc(to, 25, 0, TAU, 28, Color("e2455a"), 4.0, true)
	if not _ring.is_empty():
		var f: float = _ring.t
		_ring_art(home.lerp(_ring.to, f) - Vector2(0, sin(f * PI) * 110.0), lerpf(44, 25, f))
	elif _rings > 0:
		_ring_art(home + _pull.limit_length(60.0) * float(_aiming), 44.0)
	for i in _rings:
		_ring_art(Vector2(70 + i * 30, 560), 14.0)
	_text(Vector2(790, 552), Loc.f("%d Punkte", _score), 30)


func _ring_art(p: Vector2, r: float) -> void:
	var pts := PackedVector2Array()
	for i in 29:
		pts.push_back(p + Vector2(cos(i * TAU / 28.0) * r, sin(i * TAU / 28.0) * r * 0.42))
	draw_polyline(pts, Color("c2323f"), r * 0.32, true)
	draw_polyline(pts, Color("ff5d6c"), r * 0.2, true)


# --- 7. Krakel-Klopfen --------------------------------------------------------------------------------------

func _hole(i: int) -> Vector2:
	return Vector2(196 + (i % 3) * 214, 236 + (i / 3) * 128)


func _step_whack(dt: float) -> void:
	_left -= dt
	_ham = _ham.lerp(_mouse, 1.0 - exp(-dt * 22.0))
	_ham_t += dt
	_next -= dt
	var hurry := 1.0 + (30.0 - _left) / 30.0 * 0.7
	if _next <= 0.0 and _left > 0.6:
		_next = randf_range(0.42, 0.8) / (hurry * (0.88 + lv * 0.07))
		var empty := range(9).filter(func(i: int) -> bool: return _holes[i].k == "" and _holes[i].t <= 0.0)
		if not empty.is_empty():
			var h: Dictionary = _holes[empty.pick_random()]
			var r := randf()
			h.k = "gold" if r < 0.07 else "theo" if r < 0.23 + lv * 0.012 else "helm" if r < 0.34 + lv * 0.015 else "krakel"
			h.hp = 2 if h.k == "helm" else 1
			h.t = 0.0
			h.stay = (0.72 if h.k == "gold" else 1.25) / (hurry * (0.8 + lv * 0.07)) + 0.25
	for h: Dictionary in _holes:
		if h.k != "":
			h.t += dt
			if h.t > h.stay + 0.3:
				if h.k in ["krakel", "helm", "gold"] and h.bonk <= 0.0:
					_streak = 0
				h.k = ""
				h.t = 0.0
				h.bonk = 0.0
	if _left <= 0.0:
		var need := [34, 66, 98].map(func(n: int) -> int: return int(n * (1.0 + (lv - 1) * 0.07)))
		_finish(int(_score >= need[0]) + int(_score >= need[1]) + int(_score >= need[2]), Loc.f("%d Punkte geklopft!", _score))


func _whack(p: Vector2) -> void:
	_ham = p
	_ham_t = 0.0
	Sfx.ui("hammer", 0.5)
	for i in 9:
		var h: Dictionary = _holes[i]
		var q := _hole(i) - Vector2(0, 34.0 * _rise(h))
		if h.k == "" or h.bonk > 0.0 or _rise(h) < 0.35 or absf(p.x - q.x) > 62.0 or absf(p.y - q.y) > 66.0:
			continue
		h.hp -= 1
		_shake = 0.3
		if h.hp > 0:
			_pop(q, "Dong!", UiKit.SOFT)
			Sfx.ui("clank")
			h.stay += 0.25
			return
		h.bonk = 1.0
		h.stay = h.t
		if h.k == "theo":
			_streak = 0
			_score = maxi(0, _score - 4)
			_pop(q, "Aua! -4", Color("e2455a"))
			Sfx.ui("error")
			return
		_streak += 1
		var n: int = {"krakel": 1, "helm": 3, "gold": 5}[h.k] + mini(2, _streak / 6)
		_score += n
		_pop(q, Loc.f("+%d%s", [n, "  Serie!" if _streak >= 5 else ""]), Color("e8890c") if h.k == "gold" else UiKit.PINK)
		Sfx.ui("star" if h.k == "gold" else "pop")
		return
	_streak = 0


func _rise(h: Dictionary) -> float:
	if h.k == "":
		return 0.0
	return clampf(h.t * 7.0, 0.0, 1.0) * clampf((h.stay + 0.3 - h.t) * 5.0, 0.0, 1.0)


func _draw_whack() -> void:
	_box(Rect2(60, 90, 700, 490), Color("8a63d8"), 30)
	_box(Rect2(76, 106, 668, 458), Color("a583ea"), 24)
	for i in 9:
		var p := _hole(i)
		var h: Dictionary = _holes[i] if i < _holes.size() else {"k": "", "t": 0.0, "stay": 1.0, "bonk": 0.0}
		_oval(p + Vector2(0, 26), Vector2(86, 32), Color("ffd23f"))
		_oval(p + Vector2(0, 28), Vector2(74, 25), Color("2a2438"))
		var up_ := _rise(h)
		if up_ > 0.02:
			var y := p.y + 34.0 - up_ * 62.0
			var sq: float = 0.72 if h.bonk > 0.0 else 1.0
			if h.k == "theo":
				draw_texture_rect(load("res://assets/thumbs/theo.png"), Rect2(Vector2(p.x - 60, y - 66 * sq), Vector2(120, 120 * sq)), false)
			else:
				var c := Color("ffc22e") if h.k == "gold" else Color("6d3fc0")
				for q in 5:
					var a := -PI * (0.15 + q * 0.175)
					draw_line(Vector2(p.x, y - 8), Vector2(p.x, y - 8) + Vector2.from_angle(a + sin(_t * 8.0 + q) * 0.08) * 66.0 * sq, c.darkened(0.2), 9.0, true)
				_oval(Vector2(p.x, y), Vector2(46, 48 * sq), c)
				if h.k == "helm" and h.hp > 1:
					_oval(Vector2(p.x, y - 26), Vector2(44, 25), Color("8d97b8"))
					_box(Rect2(p.x - 50, y - 26, 100, 11), Color("5d6788"), 5)
				for s: float in [-1.0, 1.0]:
					draw_circle(Vector2(p.x + s * 17, y - 2), 13, Color.WHITE, true, -1.0, true)
					if h.bonk > 0.0:
						draw_line(Vector2(p.x + s * 17 - 6, y - 8), Vector2(p.x + s * 17 + 6, y + 4), UiKit.INK, 4.0, true)
						draw_line(Vector2(p.x + s * 17 + 6, y - 8), Vector2(p.x + s * 17 - 6, y + 4), UiKit.INK, 4.0, true)
					else:
						draw_circle(Vector2(p.x + s * 15, y), 6.5, UiKit.INK, true, -1.0, true)
				draw_arc(Vector2(p.x, y + 14), 12, 0.2, PI - 0.2, 10, UiKit.INK, 4.0, true)
			# vorderer Rand deckt den Körper zu
			var rim := PackedVector2Array()
			for q in 17:
				rim.push_back(p + Vector2(0, 28) + Vector2(cos(PI * q / 16.0) * 74.0, sin(PI * q / 16.0) * 25.0))
			for q in 17:
				rim.push_back(p + Vector2(0, 28) + Vector2(-cos(PI * q / 16.0) * 92.0, 46.0 - (1.0 - sin(PI * q / 16.0)) * 20.0))
			draw_colored_polygon(rim, Color("a583ea"))
			var band := PackedVector2Array()
			for q in 17:
				band.push_back(p + Vector2(0, 27) + Vector2(cos(PI * q / 16.0) * 80.0, sin(PI * q / 16.0) * 29.0))
			draw_polyline(band, Color("ffd23f"), 11.0, true)
	_clock(_left, 30.0)
	_text(Vector2(814, 270), str(_score), 54, UiKit.PINK)
	_text(Vector2(814, 312), "Punkte", 22, UiKit.SOFT)
	if _streak >= 5:
		_text(Vector2(814, 370), Loc.f("Serie %d", _streak), 26, Color("e8890c"))
	var sw := clampf(1.0 - _ham_t * 6.0, 0.0, 1.0)
	draw_set_transform_matrix(_base * Transform2D(lerpf(0.55, -0.35, sw), _ham + Vector2(58, 42)))
	draw_line(Vector2.ZERO, Vector2(0, -92), Color("a5673a"), 12.0, true)
	_box(Rect2(-44, -126, 88, 46), Color("ff5d6c"), 14)
	_box(Rect2(-44, -126, 14, 46), Color("ffd23f"), 7)
	draw_set_transform_matrix(_base)


# --- 8. Sternengreifer ----------------------------------------------------------------------------------------

func _drop_claw() -> void:
	if _pt < 0.4:
		return
	_cs = "down"
	Sfx.ui("key")


func _claw_tip() -> Vector2:
	return Vector2(_cx + sin(_swing) * (_cy - 100.0), 100.0 + cos(_swing) * (_cy - 100.0) + 34.0)


func _step_claw(dt: float) -> void:
	var a := 0.0
	if _cs == "move":
		var want := clampf(_mouse.x, 150.0, 750.0)
		var v := clampf((want - _cx) * 4.0, -330.0, 330.0)
		a = (v - _cv) * minf(1.0, dt * 6.0)
		_cv += a
		_cx += _cv * dt
	else:
		a = -_cv * minf(1.0, dt * 8.0)
		_cv += a
		_cx += _cv * dt
	# der Greifer pendelt am Seil
	_sv += (-_swing * 13.0 - _sv * (1.5 - lv * 0.08)) * dt - a * 0.0042
	_swing = clampf(_swing + _sv * dt, -0.6, 0.6)
	match _cs:
		"down":
			_cy += dt * 270.0
			var t := _claw_tip()
			var hit := _cy > 432.0
			for c: Dictionary in _pile:
				if absf((c.p as Vector2).x - t.x) < 34.0 and (c.p as Vector2).y - t.y < 14.0:
					hit = true
			if hit:
				_cs = "grip"
				_next = 0.35
				Sfx.ui("clank", 0.7)
		"grip":
			_next -= dt
			if _next <= 0.0:
				_cs = "up"
				var t := _claw_tip()
				var best := {}
				var bd := 32.0
				for c: Dictionary in _pile:
					var d := (c.p as Vector2).distance_to(t + Vector2(0, 8))
					if d < bd + (6.0 if c.row == 2 else 0.0):
						bd = d
						best = c
				_slip = -1.0
				if not best.is_empty():
					_hold = best
					_pile.erase(best)
					# mittig gefasst hält gut, goldene Kapseln sind glatt
					var off := absf((best.p as Vector2).x - t.x)
					var grip: float = 1.08 - pow(off / 17.0, 1.5) - [0.0, 0.1, 0.24][best.c] - lv * 0.025
					if randf() > grip:
						_slip = randf_range(0.25, 1.1)
		"up":
			_cy = maxf(150.0, _cy - dt * 210.0)
			if _slip > 0.0 and not _hold.is_empty():
				_slip -= dt
				if _slip <= 0.0:
					_hold.p = Vector2(clampf(_claw_tip().x + randf_range(-30, 30), 160, 740), 400)
					_pile.push_back(_hold)
					_hold = {}
					_pop(_claw_tip(), "Abgerutscht!", UiKit.SOFT)
					Sfx.ui("bin", 0.6)
			if _cy <= 150.0:
				_cs = "move"
				_tries -= 1
				if not _hold.is_empty():
					caps.push_back(int(_hold.c))
					_score += [1, 3, 10][_hold.c]
					_party(_claw_tip(), 26)
					_pop(_claw_tip() + Vector2(0, 40), Pals.CAPS[_hold.c][0] + "!", UiKit.PINK)
					Sfx.ui("star")
					_hold = {}
				_next_t = 0.0
	for c: Dictionary in _pile:            # nachrutschen
		var floor_: float = [446.0, 402.0, 358.0][c.row]
		var under: bool = c.row == 0 or _pile.any(func(o: Dictionary) -> bool: return o != c and o.row == c.row - 1 and absf((o.p as Vector2).x - (c.p as Vector2).x) < 44.0)
		if not under:
			c.row -= 1
		c.p.y = move_toward(float(c.p.y), floor_, dt * 260.0)
	if _tries <= 0 and _cs == "move":
		_next_t += dt
		if _next_t > 0.8:
			_finish(mini(3, caps.size() + int(caps.has(2))), ("Drei Versuche, eine Kapsel!" if caps.size() == 1 else Loc.f("Drei Versuche, %d Kapseln!", caps.size())) if not caps.is_empty() else "Alles abgerutscht. So ein Pech!")


func _draw_claw() -> void:
	_box(Rect2(90, 76, 720, 440), Color("ff8fc0"), 34)
	_box(Rect2(118, 100, 664, 384), Color("dff3ff"), 20)
	for i in 6:
		_pic("star", Vector2(170 + i * 112, 142 + (i % 2) * 26), 26, Color(1, 1, 1, 0.55))
	_box(Rect2(118, 466, 664, 30), Color("c98ae0"), 12)
	for c: Dictionary in _pile:
		_capsule(c.p, 27.0, c.c)
	var top := Vector2(_cx, 100.0)
	var t := _claw_tip()
	_box(Rect2(130, 92, 640, 14), Color("8d97b8"), 6)
	_box(Rect2(_cx - 30, 84, 60, 30), Color("5d6788"), 10)
	draw_line(top, t - Vector2(0, 34), Color("5d6788"), 5.0, true)
	var shut := 1.0 if _cs in ["grip", "up"] else 0.0
	if not _hold.is_empty():
		_capsule(t + Vector2(0, 16), 27.0, _hold.c)
	draw_set_transform_matrix(_base * Transform2D(-_swing, t))
	_box(Rect2(-24, -42, 48, 24), Color("ffc22e"), 10)
	for s: float in [-1.0, 1.0]:
		draw_polyline(PackedVector2Array([Vector2(s * 12, -20), Vector2(s * lerpf(42, 33, shut), 4), Vector2(s * lerpf(30, 12, shut), 38)]), Color("5d6788"), 9.0, true)
	draw_line(Vector2(0, -20), Vector2(0, lerpf(10, 4, shut)), Color("5d6788"), 8.0, true)
	draw_set_transform_matrix(_base)
	draw_rect(Rect2(118, 100, 664, 384), Color(1, 1, 1, 0.08))
	draw_colored_polygon(PackedVector2Array([Vector2(150, 110), Vector2(210, 110), Vector2(140, 300), Vector2(128, 300)]), Color(1, 1, 1, 0.3))
	for i in _tries:
		_pic("coin", Vector2(150 + i * 46, 552), 40)
	for i in caps.size():
		_capsule(Vector2(760 - i * 56, 552), 22.0, caps[i])


func _title() -> String:
	return "Preiswand" if kind == "game_prize" else super()
