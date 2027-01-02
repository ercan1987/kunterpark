extends Node
## Verbindung für das Treffen im Internet (Autoload „Net“). Spricht das Realtime-Protokoll von Supabase direkt.
## Es gibt kein Konto, keinen Chat und keinen freien Text: Verschickt werden nur Zahlen, Gesten und Park-Codes.
## Was ankommt, gilt immer als fremd. Geprüft wird es dort, wo es benutzt wird (Buddy, Meet, Share, Gifts).

signal changed                     ## Zustand oder Anwesende haben sich geändert
signal joined(id: String)
signal gone(id: String)
signal got(id: String, m: Dictionary)

enum { OFF, DIAL, JOIN, ON }

const HOST := "grloxlkdvvpqnyuwbrwp.supabase.co"
const KEY := "sb_publishable_moQJ0oxnzETXytKA-U4bag_YhyQHWgf"     ## öffentlicher Schlüssel, darf im Browser stehen
const CFG := "user://online.cfg"
const MOST := 6                    ## so viele Leute passen in einen Raum
## Alle Tiere sind „der“, damit jedes Eigenschaftswort passt.
const HOW := ["Flotter", "Mutiger", "Lustiger", "Schlauer", "Bunter", "Fröhlicher", "Frecher", "Leiser", "Kleiner", "Großer", "Goldener", "Blauer", "Roter", "Grüner", "Sanfter", "Wilder", "Müder", "Glitzernder", "Tapferer", "Quirliger", "Kuscheliger", "Flinker", "Netter", "Zauberhafter"]
const WHO := ["Fuchs", "Bär", "Hase", "Igel", "Dachs", "Otter", "Frosch", "Pinguin", "Löwe", "Tiger", "Elefant", "Wal", "Delfin", "Papagei", "Rabe", "Kater", "Hund", "Drache", "Panda", "Koala", "Biber", "Flamingo", "Krebs", "Käfer"]
## Raumschlüssel aus vier Bildern
const PICS := ["rocket", "cat", "dog", "penguin", "bear", "pizza", "icecream", "donut", "balloon", "star", "sun", "moon", "cloud", "rainbow", "boat", "bus", "magic", "gem", "crown", "guitar", "butterfly", "ladybug", "fish", "snail"]

var state := OFF
var room := ""
var me := ""                       ## Kennung nur für diese Sitzung
var people := {}                   ## Kennung -> geprüfte Angaben {n, l, h}
var trouble := ""                  ## warum es nicht klappt, für die Anzeige
var parents := false               ## Eltern haben es erlaubt
var how := 0
var who := 0
var hidden: Array = []             ## ausgeblendete Kennungen
var _ws: WebSocketPeer
var _ref := 0
var _beat := 0.0
var _wait := 0.0
var _tries := 0
var _meta := {}
var _server := ""
var _mail := "https://%s/rest/v1/rpc/" % HOST
var _key := ""                     ## Geheimnis des eigenen Briefkastens, verlässt das Gerät nur zum Abholen


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var c := ConfigFile.new()
	how = randi() % HOW.size()
	who = randi() % WHO.size()
	if c.load(CFG) == OK:
		parents = bool(c.get_value("online", "parents", false))
		how = clampi(int(c.get_value("online", "how", how)), 0, HOW.size() - 1)
		who = clampi(int(c.get_value("online", "who", who)), 0, WHO.size() - 1)
		_key = str(c.get_value("online", "key", ""))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--relay="):
			_server = a.trim_prefix("--relay=")
			_mail = _server.replace("ws://", "http://")
	set_process(false)


func save() -> void:
	var c := ConfigFile.new()
	c.load(CFG)
	c.set_value("online", "parents", parents)
	c.set_value("online", "how", how)
	c.set_value("online", "who", who)
	c.set_value("online", "key", _key)
	c.save(CFG)


## In der Artefakt-Fassung sind Verbindungen nach draußen gesperrt.
static func can() -> bool:
	return not (OS.has_feature("web") and bool(JavaScriptBridge.eval("!!(window.claude && window.claude.use)", true)))


func my_name() -> String:
	return name_of(how, who)


static func name_of(a: int, b: int) -> String:
	return Loc.f("%s %s", [HOW[posmod(a, HOW.size())], WHO[posmod(b, WHO.size())]])


func roll() -> void:
	how = randi() % HOW.size()
	who = randi() % WHO.size()
	save()


func enter(r: String, meta: Dictionary) -> void:
	leave()
	room = r
	me = "%08x%04x" % [randi(), randi() % 65536]
	_meta = meta
	trouble = ""
	_tries = 0
	_dial()


func leave() -> void:
	if _ws:
		if state == ON:
			_push("phx_leave", {})
		_ws.close()
	_ws = null
	state = OFF
	room = ""
	people = {}
	set_process(false)
	changed.emit()


func on() -> bool:
	return state == ON


func online() -> bool:
	return room != ""


func _dial() -> void:
	state = DIAL
	set_process(true)
	_ws = WebSocketPeer.new()
	_ws.inbound_buffer_size = 1 << 20
	_ws.outbound_buffer_size = 1 << 20
	_ws.max_queued_packets = 4096
	_wait = 12.0
	var url := _server if _server != "" else "wss://%s/realtime/v1/websocket" % HOST
	if _ws.connect_to_url("%s?apikey=%s&vsn=1.0.0" % [url, KEY]) != OK:
		_lost()
		return
	changed.emit()


func _lost() -> void:
	if OS.is_debug_build():
		print(Loc.f("Treffen: Verbindung weg, Zustand %d, Grund %s", [state, _ws.get_close_code() if _ws else 0]))
	_ws = null
	_tries += 1
	for id: String in people.keys():
		people.erase(id)
		gone.emit(id)
	if _tries > 5:
		trouble = "Keine Verbindung zum Treffen. Ist das Internet an?"
		state = OFF
		set_process(false)
	else:
		state = DIAL
		_wait = -minf(12.0, 1.5 * pow(1.7, _tries))      # negativ: warten bis zum nächsten Versuch
	changed.emit()


func _process(dt: float) -> void:
	if _ws == null:
		_wait += dt
		if _wait >= 0.0:
			_dial()
		return
	_ws.poll()
	match _ws.get_ready_state():
		WebSocketPeer.STATE_CONNECTING:
			_wait -= dt
			if _wait <= 0.0:
				_ws.close()
				_lost()
		WebSocketPeer.STATE_OPEN:
			if state == DIAL:
				state = JOIN
				_wait = 12.0
				_push("phx_join", {"config": {"broadcast": {"ack": false, "self": false}, "presence": {"key": me, "enabled": true}, "postgres_changes": [], "private": false}})
			while _ws and _ws.get_available_packet_count() > 0:
				_read(_ws.get_packet().get_string_from_utf8())
			if _ws == null:
				return
			if state == JOIN:
				_wait -= dt
				if _wait <= 0.0:
					_ws.close()
					_lost()
					return
			_beat -= dt
			if _beat <= 0.0:
				_beat = 25.0
				_raw({"topic": "phoenix", "event": "heartbeat", "payload": {}, "ref": _next()})
		WebSocketPeer.STATE_CLOSED:
			_lost()


func _next() -> String:
	_ref += 1
	return str(_ref)


func _raw(d: Dictionary) -> void:
	if _ws and _ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
		_ws.send_text(JSON.stringify(d))


func _push(event: String, payload: Dictionary) -> void:
	_raw({"topic": "realtime:" + room, "event": event, "payload": payload, "ref": _next(), "join_ref": "1"})


## Nachricht an alle im Raum.
func send(m: Dictionary) -> void:
	if state == ON:
		m["i"] = me
		_push("broadcast", {"type": "broadcast", "event": "m", "payload": m})


func _read(text: String) -> void:
	var j := JSON.new()
	if text.length() > 700000 or j.parse(text) != OK or not j.data is Dictionary:
		return
	var d: Dictionary = j.data
	var p: Dictionary = d.payload if d.get("payload") is Dictionary else {}
	if str(d.get("topic", "")) != "realtime:" + room:
		return
	match str(d.get("event", "")):
		"phx_reply":
			if state != JOIN:
				return
			if p.get("status") == "ok":
				state = ON
				_tries = 0
				_push("presence", {"type": "presence", "event": "track", "payload": _meta})
				changed.emit()
			else:
				trouble = "Der Treffpunkt ist gerade zu."
				_ws.close()
				_lost()
		"phx_error", "phx_close":
			_ws.close()
			_lost()
		"presence_state":
			for id: Variant in p:
				_come(str(id), p[id])
			changed.emit()
		"presence_diff":
			var j_: Dictionary = p.joins if p.get("joins") is Dictionary else {}
			var l: Dictionary = p.leaves if p.get("leaves") is Dictionary else {}
			for id: Variant in l:
				if not j_.has(id) and people.has(str(id)):
					people.erase(str(id))
					gone.emit(str(id))
			for id: Variant in j_:
				_come(str(id), j_[id])
			changed.emit()
		"broadcast":
			var m: Dictionary = p.payload if p.get("payload") is Dictionary else {}
			var id := str(m.get("i", ""))
			if id != "" and id != me and not id in hidden and people.has(id):
				got.emit(id, m)


func _come(id: String, e: Variant) -> void:
	if id == me or id.length() != 12 or not id.is_valid_hex_number() or people.size() >= 24:
		return
	var m: Variant = e.metas[0] if e is Dictionary and e.get("metas") is Array and not e.metas.is_empty() else {}
	if not m is Dictionary:
		return
	var n: Array = m.n if m.get("n") is Array and m.n.size() == 2 else [0, 0]
	var l: Array = m.l if m.get("l") is Array and m.l.size() == 5 else [0, 0, 0, 0, 0]
	var new := not people.has(id)
	people[id] = {"name": name_of(Share._n(n[0], 0, 99), Share._n(n[1], 0, 99)), "look": l.map(func(v: Variant) -> int: return Share._n(v, 0, 99)), "host": m.get("h") is float and m.h == 1.0 or m.get("h") is int and m.h == 1}
	if new:
		joined.emit(id)


## Wer hat hier den Park geöffnet?
func host() -> String:
	for id: String in people:
		if people[id].host:
			return id
	return ""


# --- Briefkasten: Geschenke für Freunde, die gerade nicht spielen ------------------------------------
# Tabellen und Funktionen stehen in backend/kunterpark_online.sql.

func mailing() -> bool:
	return parents and can()


## Adresse des eigenen Kastens. Sie steht im Park-Link, hineinlegen darf jeder, der ihn hat.
func box() -> String:
	if _key.length() != 32:
		_key = Crypto.new().generate_random_bytes(16).hex_encode()
		save()
	return _key.sha256_text()


static func is_box(v: Variant) -> bool:
	return v is String and v.length() == 64 and v.is_valid_hex_number()


## Kasten anmelden und leeren. done bekommt die Liste, bei Störung bleibt sie leer.
func fetch(done: Callable) -> void:
	if mailing():
		box()
		_rpc("kunterpark_open", {"secret": _key}, func(v: Variant) -> void: done.call(v if v is Array else []))


## done bekommt ok, voll, weg, spaeter oder "" bei Störung.
func post(to: String, g: Dictionary, done: Callable) -> void:
	_rpc("kunterpark_give", {"target": to, "present": g}, func(v: Variant) -> void: done.call(v if v is String else ""))


func _rpc(what: String, args: Dictionary, done: Callable) -> void:
	var h := HTTPRequest.new()
	h.timeout = 12.0
	h.body_size_limit = 400000
	add_child(h)
	h.request_completed.connect(func(res: int, status: int, _head: PackedStringArray, body: PackedByteArray) -> void:
		h.queue_free()
		var j := JSON.new()
		done.call(j.data if res == HTTPRequest.RESULT_SUCCESS and status == 200 and j.parse(body.get_string_from_utf8()) == OK else null))
	if h.request(_mail + what, ["apikey: " + KEY, "Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(args)) != OK:
		h.queue_free()
		done.call(null)


# --- Raumschlüssel ------------------------------------------------------------------------------------

static func new_code() -> Array:
	var a := []
	while a.size() < 4:
		a.push_back(randi() % PICS.size())
	return a


static func room_of(code: Array) -> String:
	return "kp1-" + "-".join(code.map(func(i: int) -> String: return PICS[i]))
