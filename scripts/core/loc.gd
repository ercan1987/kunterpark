class_name Loc
extends RefCounted
## Sprachen. Im Code stehen die Texte auf Deutsch, das Deutsche ist zugleich der Schlüssel. Die Übersetzungen liegen in lang/<sprache>.po.
## Ganze Sätze in Label, Button, Label3D übersetzt Godot von selbst. Zusammengesetzte Sätze laufen über Loc.f("Noch %d Tage", n),
## selbst gezeichnete Schrift und alles, was gemessen oder verkettet wird, über Loc.t("…"). Prüfen: python3 tools/sprache.py

## Kürzel, Name in der eigenen Sprache, Stimme für Theo vorhanden
const ALL := {"de": "Deutsch", "en": "English", "es": "Español", "fr": "Français", "zh": "简体中文", "ja": "日本語"}
const VOICES := {"de": "res://assets/voice/", "en": "res://assets/voice_en/"}
const CFG := "user://sprache.cfg"

static var lang := "de"
static var _spec: RegEx


## Welche Sprachen gibt es schon? Deutsch immer, sonst zählt die Textdatei.
static func have() -> Array:
	return ALL.keys().filter(func(l: String) -> bool: return l == "de" or ResourceLoader.exists("res://lang/%s.po" % l))


static func start() -> void:
	var c := ConfigFile.new()
	var want := ""
	if c.load(CFG) == OK:
		want = str(c.get_value("sprache", "wahl", ""))
	if OS.has_environment("SPRACHE"):           # nur für Proben
		want = OS.get_environment("SPRACHE")
	if not want in have():
		want = OS.get_locale_language()
		if not want in have():
			want = "en"                         # wer weder das eine noch das andere spricht, bekommt Englisch
	use(want, false)


static func use(l: String, keep := true) -> void:
	lang = l
	TranslationServer.clear()
	if l != "de":
		for k: String in ["en", l]:             # fehlt ein Satz, springt Englisch ein
			if ResourceLoader.exists("res://lang/%s.po" % k):
				var tr_: Translation = load("res://lang/%s.po" % k)
				if not TranslationServer.get_loaded_locales().has(tr_.locale):
					TranslationServer.add_translation(tr_)
	TranslationServer.set_locale(l)
	if keep:
		var c := ConfigFile.new()
		c.set_value("sprache", "wahl", l)
		c.save(CFG)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.KP?.speech?.('%s')" % l)      # für den Ladebildschirm beim nächsten Mal


static func next() -> String:
	var a := have()
	return a[(a.find(lang) + 1) % a.size()]


static func t(s: String) -> String:
	return s if lang == "de" or s == "" else String(TranslationServer.translate(s))


## Wie „satz % werte“, aber der Satz und alle Wörter darin werden übersetzt. Steht in der Übersetzung {0}, {1}, … statt %s und %d,
## darf die Reihenfolge eine andere sein als im Deutschen.
static func f(s: String, values: Variant) -> String:
	var a: Array = (values as Array).duplicate() if values is Array else [values]
	if lang == "de":
		return s % a
	for i in a.size():
		if a[i] is String:
			a[i] = t(a[i])
	var r := t(s)
	if not r.contains("{0}"):
		return r % a
	if _spec == null:
		_spec = RegEx.create_from_string("%[-+0-9.]*[sdfcx]")
	var k := 0
	for m in _spec.search_all(s.replace("%%", "  ")):
		r = r.replace("{%d}" % k, m.get_string() % [a[k]])
		k += 1
	return r.replace("%%", "%")


## Aufzählung: „a, b und c“
static func list(a: Array, last := ", ") -> String:
	var w := a.map(func(x: Variant) -> String: return t(str(x)))
	if w.size() < 2:
		return "".join(w)
	var comma := "、" if lang in ["zh", "ja"] else ", "
	return comma.join(w.slice(0, -1)) + (comma if last == ", " else t(last)) + w[-1]


## 15000 wird 15.000, 15,000 oder 15 000
static func sep() -> String:
	return {"de": ".", "es": ".", "fr": "\u00a0"}.get(lang, ",")


static func point() -> String:
	return "," if lang in ["de", "es", "fr"] else "."


static func voice(s: String) -> String:
	var d: String = VOICES.get(lang, VOICES["en"])
	var k := s.md5_text().left(12) + ".ogg"
	return d + k if lang == "de" or ResourceLoader.exists(d + k) else d + "ruf_" + k      # die Ausrufe heißen ruf_…, nur sie kommen in den Browser
