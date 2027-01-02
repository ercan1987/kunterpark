class_name StarGame
extends MiniGame
## Selbst auf der Bühne: Im Takt auf die Sterne tippen. Das Lied kommt aus SongChart.

const LANES := [Color("ff6b8b"), Color("ffc93c"), Color("4ecb71"), Color("4aa8f0")]
const LINE := 468.0
const FALL := 2.1                  ## so viele Sekunden fällt ein Stern
const GOOD := 0.27
const LEAD := 2.4                  ## Vorlauf, bis die Musik anfängt
const KEYS := {KEY_LEFT: 0, KEY_DOWN: 1, KEY_UP: 2, KEY_RIGHT: 3, KEY_D: 0, KEY_F: 1, KEY_J: 2, KEY_K: 3}

var _notes: Array = []             ## {t, lane, hit}
var _beat := 0.0
var _playing := false
var _combo := 0
var _streak_ := 0
var _hits := 0
var _glow := [0.0, 0.0, 0.0, 0.0]
var _jump := 0.0


func _rules() -> Array:
	return ["Gleich stehst du auf der Bühne!", "Tippe auf die Spur, wenn ein Stern unten ankommt." if _touch else "Klick auf die Spur oder drück die Pfeiltasten,", "Mit der Musik geht es ganz leicht." if _touch else "wenn ein Stern unten ankommt."]


func _title() -> String:
	return "Bühnenstar"


func _begin_more() -> void:
	_notes.clear()
	for n: Array in SongChart.NOTES:
		_notes.push_back({"t": float(n[0]), "lane": int(n[1]), "hit": 0})
	_beat = -LEAD
	_playing = false
	_combo = 0
	_streak_ = 0
	_hits = 0


func _exit_tree() -> void:
	Sfx.song("")


func _step_more(dt: float) -> void:
	_beat += dt
	_jump = maxf(0.0, _jump - dt * 3.0)
	if not _playing and _beat >= 0.0:
		_playing = true
		Sfx.song("music_show")
	for i in 4:
		_glow[i] = maxf(0.0, _glow[i] - dt * 4.0)
	for n: Dictionary in _notes:
		if n.hit == 0 and _beat > n.t + GOOD:
			n.hit = -1
			_combo = 0
	if _beat > SongChart.LENGTH + 0.4:
		var q := float(_hits) / _notes.size()
		_finish(int(q > 0.35) + int(q > 0.6) + int(q > 0.82), ["Übung macht den Star!", "Schöner Auftritt!", "Das Publikum jubelt!", "Du bist ein Superstar!"][int(q > 0.35) + int(q > 0.6) + int(q > 0.82)])
		Sfx.ui("clap")


func _press_more(p: Vector2) -> void:
	if Rect2(190, 90, 520, 440).has_point(p):
		tap(int((p.x - 190.0) / 130.0))


func _unhandled_key_input(e: InputEvent) -> void:
	if phase == PLAY and e is InputEventKey and e.pressed and not e.echo and KEYS.has(e.physical_keycode):
		tap(KEYS[e.physical_keycode])
		get_viewport().set_input_as_handled()


func tap(lane: int) -> void:
	_glow[lane] = 1.0
	var best := {}
	for n: Dictionary in _notes:
		if n.hit == 0 and n.lane == lane and absf(n.t - _beat) < GOOD and (best.is_empty() or absf(n.t - _beat) < absf(best.t - _beat)):
			best = n
	if best.is_empty():
		_combo = 0
		return
	best.hit = 1
	_hits += 1
	_combo += 1
	_streak_ = maxi(_streak_, _combo)
	_jump = 1.0
	var close := absf(best.t - _beat) < 0.11
	_score += 3 if close else 1
	_pop(Vector2(255 + lane * 130, LINE - 40), "Super!" if close else "Gut!", LANES[lane])
	if _combo in [10, 20, 30, 40]:
		_party(Vector2(450, 200), 24)


## Gage statt Preis.
func _offer() -> void:
	var n := _hits * 3 + _stars * 40
	_prize = {"things": [], "money": n, "win": _stars > 0}
	_msg = Loc.f("%d Münzen Gage!", n)
	_done("")


func _draw_more() -> void:
	_box(Rect2(30, 84, 840, 476), Color("5a2a6e"), 28)
	for i in 12:
		_box(Rect2(30 + i * 70, 84, 36, 476), Color(0.8, 0.2, 0.32, 0.35), 0)
	_box(Rect2(180, 84, 540, 476), Color(0.13, 0.07, 0.25, 0.78), 22)
	for i in 4:
		var x := 190.0 + i * 130.0
		_box(Rect2(x + 4, 90, 122, 464), Color(LANES[i], 0.1 + _glow[i] * 0.35), 16)
		draw_circle(Vector2(x + 65, LINE), 46, Color(LANES[i], 0.35 + _glow[i] * 0.5), true, -1.0, true)
		draw_arc(Vector2(x + 65, LINE), 46, 0, TAU, 40, Color.WHITE, 5.0, true)
	for n: Dictionary in _notes:
		if n.hit == 1:
			continue
		var k: float = 1.0 - (float(n.t) - _beat) / FALL
		if k < 0.0 or k > 1.25:
			continue
		var p := Vector2(255 + n.lane * 130, lerpf(110.0, LINE, k))
		var s: float = 62.0 + 14.0 * k
		draw_circle(p, s * 0.52, Color(LANES[n.lane], 1.0 if n.hit == 0 else 0.35), true, -1.0, true)
		_pic("star", p, s * 0.9, Color(1, 1, 1, 1.0 if n.hit == 0 else 0.3))
	# Theo tanzt mit
	for s: float in [-1.0, 1.0]:
		var c := Vector2(450 + s * 345, 400 - absf(sin(_t * 5.6)) * 16.0 - _jump * 26.0)
		draw_set_transform_matrix(_base * Transform2D(sin(_t * 5.6) * 0.12 * s, c))
		draw_texture_rect(Catalog.pic("theo"), Rect2(-62, -62, 124, 124), false)
		draw_set_transform_matrix(_base)
	if phase == PLAY:
		_text(Vector2(105, 130), str(_score), 40, Color.WHITE)
		if _combo > 2:
			_text(Vector2(795, 130), Loc.f("%d in Folge", _combo), 22, Color("ffe08a"))
		if _beat < 0.0:
			_text(Vector2(450, 300), str(ceili(-_beat)), 110, Color(1, 1, 1, 0.9))
