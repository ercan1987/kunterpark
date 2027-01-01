class_name Saves
extends RefCounted
## Drei Spielstände, je eine Datei mit Sicherheitskopie. Dazu Sicherung als Datei oder Text.

const SLOTS := 3
const OLD := "user://kunterpark.save"
const CFG := "user://parks.cfg"
const MARK := "KUNTERPARK1:"

static var slot := 1


static func path(n: int) -> String:
	return "user://park_%d.save" % n


## Beim Start: den Spielstand von früher in Platz 1 übernehmen und den letzten Platz merken.
static func setup() -> void:
	if FileAccess.file_exists(OLD) and not FileAccess.file_exists(path(1)):
		var f := FileAccess.open(path(1), FileAccess.WRITE)
		if f:
			f.store_string(FileAccess.get_file_as_string(OLD))
			f.close()
			DirAccess.remove_absolute(OLD)
	var c := ConfigFile.new()
	if c.load(CFG) == OK:
		slot = clampi(int(c.get_value("parks", "letzter", 1)), 1, SLOTS)


static func use(n: int) -> void:
	slot = n
	var c := ConfigFile.new()
	c.set_value("parks", "letzter", n)
	c.save(CFG)


static func _parse(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(p)) != OK:
		return {}
	return j.data if j.data is Dictionary and j.data.has("park") else {}


## Leer, wenn auf dem Platz nichts liegt. Ist die Datei beschädigt, hilft die Kopie.
static func read(n := 0) -> Dictionary:
	n = n if n > 0 else slot
	var d := _parse(path(n))
	return d if not d.is_empty() else _parse(path(n) + ".alt")


static func write(d: Dictionary, n := 0) -> bool:
	n = n if n > 0 else slot
	var text := JSON.stringify(d)
	if FileAccess.file_exists(path(n)) and not _parse(path(n)).is_empty():
		DirAccess.copy_absolute(path(n), path(n) + ".alt")
	var f := FileAccess.open(path(n), FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.close()
	return true


static func erase(n: int) -> void:
	for p: String in [path(n), path(n) + ".alt"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


static func free_slot() -> int:
	for n in range(1, SLOTS + 1):
		if read(n).is_empty():
			return n
	return 0


## Kurzfassung für die Liste im Hauptmenü.
static func info(n: int) -> Dictionary:
	var d := read(n)
	if d.is_empty():
		return {}
	return {"name": str(d.get("name", "Mein Park")), "mode": str(d.get("mode", "story")), "stars": int(d.get("stars", 0)),
		"days": int(d.get("director", {}).get("no", 1)), "guests": int(d.park.get("guests", 0)), "isle": str(d.get("isle", "home")), "when": int(d.get("when", 0))}


# --- Sicherung -----------------------------------------------------------------------------

static func pack(d: Dictionary) -> String:
	var raw := JSON.stringify(d).to_utf8_buffer()
	return MARK + str(raw.size()) + ":" + Marshalls.raw_to_base64(raw.compress(FileAccess.COMPRESSION_DEFLATE))


## Leeres Wörterbuch, wenn der Text keine gültige Sicherung ist.
static func unpack(text: String) -> Dictionary:
	text = text.strip_edges().replace("\n", "").replace("\r", "").replace(" ", "")
	if not text.begins_with(MARK):
		return {}
	var p := text.substr(MARK.length()).split(":")
	if p.size() != 2 or not p[0].is_valid_int() or int(p[0]) < 2 or int(p[0]) > 8000000:
		return {}
	var raw := Marshalls.base64_to_raw(p[1])
	if raw.is_empty():
		return {}
	raw = raw.decompress(int(p[0]), FileAccess.COMPRESSION_DEFLATE)
	if raw.is_empty():
		return {}
	var j := JSON.new()
	if j.parse(raw.get_string_from_utf8()) != OK:
		return {}
	return j.data if j.data is Dictionary and j.data.get("park") is Dictionary and j.data.park.has("b") else {}


# --- Namen ---------------------------------------------------------------------------------

const _A := ["Kunter", "Zauber", "Wackel", "Purzel", "Glitzer", "Kicher", "Hüpf", "Sausewind", "Regenbogen", "Knall", "Wunder", "Pusteblumen", "Schleuder", "Krümel", "Drachen", "Sternen", "Limo", "Gummi"]
const _B := ["park", "land", "insel", "hausen", "welt", "garten", "reich", "wiese"]

static func random_name() -> String:
	return Loc.t(str(_A.pick_random())) + Loc.t(str(_B.pick_random()))


## Nur was in einen Namen gehört, höchstens 18 Zeichen.
static func clean(s: String, most := 18) -> String:
	var o := ""
	for ch in s.strip_edges():
		if ch.to_upper() != ch.to_lower() or ch in " 0123456789-!'&." or ch == "ß":
			o += ch
	return o.substr(0, most).strip_edges()
