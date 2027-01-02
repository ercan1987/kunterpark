class_name TheoFace
extends TextureRect
## Theos Gesicht neben der Sprechblase: schaut so, wie der Satz gemeint ist, und bewegt den Mund, solange er spricht.
## Bilder: tools/portraits.tscn

const PICS := "res://assets/thumbs/theo_%s%d.png"
static var _sad: RegEx
static var _shock: RegEx
static var _joy: RegEx

var mood := "froh"
var _open := false
var _t := 0.0
var _hold := 0.0


func _init(size_: float) -> void:
	custom_minimum_size = Vector2.ONE * size_
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	size_flags_vertical = Control.SIZE_SHRINK_END
	_show()


static func feel(text: String) -> String:       # auf Deutsch oder Englisch, andere Sprachen schauen freundlich
	if _sad == null:
		_sad = RegEx.create_from_string("traurig|weint|schuld|vermisst|ach, nichts|zersprungen|müde|verlaufen|leihen|leiht|Geld war alle|\\bsad|crying|misses|shattered|tired|lost their|lend|ran out of money")
		_shock = RegEx.create_from_string("Oh nein|Oje|Achtung|HALT|kaputt|steht still|klaut|Frechdachs|Sturm|sturm|Schnell|Hilf|Uiui|finden nicht|ärgern|quietsch|Müll|Oh no|Oh dear|Watch out|Careful|STOP|[Bb]roken|stopped|steal|[Rr]ascal|[Ss]torm|Quick|Help!|can't find|annoyed|squeak|[Ll]itter|trash")
		_joy = RegEx.create_from_string("Juhu|Hurra|Jippie|Super|Wow|geschafft|Klasse|fertig!|ist da!|gewachsen|Erfunden|Sterne! |freigeschaltet|Bravo|Prima|Yay|Hooray|Yippee|Awesome|Great|did it|is ready|is here!|has grown|Invented|unlocked|Well done")
	if _sad.search(text):
		return "sorge"
	if _shock.search(text):
		return "schreck"
	if _joy.search(text):
		return "jubel"
	return "staunt" if text.contains("?") or text.begins_with("Oh") or text.contains("Schau") else "froh"


## So schaut er zu diesem Satz, danach wieder freundlich.
func react(text: String, seconds: float) -> void:
	mood = feel(text)
	_hold = seconds
	_show()


func _process(dt: float) -> void:
	_t -= dt
	if _hold > 0.0:
		_hold -= dt
		if _hold <= 0.0:
			mood = "froh"
			_show()
	if _t > 0.0:
		return
	_open = Sfx.talking() and (not _open or randf() < 0.25)
	_t = randf_range(0.08, 0.15)
	_show()


func _show() -> void:
	texture = load(PICS % [mood, 0 if not Sfx.talking() else 1 if _open else 2])
