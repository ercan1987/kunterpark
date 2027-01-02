class_name Trouble
extends RefCounted
## Aufregung im Park: Stromausfall, Sturm, Rohrbruch, freche Möwen, Streik und Streiche der Konkurrenz.
## Es gibt immer mehrere Auswege: bezahlen, selbst anpacken oder es darauf ankommen lassen.
## Selbst anpacken heißt: Blasen im Park antippen, oder als Besucher hinlaufen.

signal changed

## how: pay = kostet unit() * cost, self = Blasen antippen, luck = darauf ankommen lassen
const LIST := {
	"power": {"icon": "alarm", "title": "Stromausfall!", "text": "Alle Bahnen stehen still. Die Besucher warten schon ungeduldig.", "note": "Stromausfall!", "job": "Noch %d Sicherungen", "spot": "spark", "wait": 45.0, "opts": [
		["spark", "Notstrom kaufen", "Der Strom ist sofort wieder da.", 1.1], ["hammer", "Selbst reparieren", "Tippe die fünf Funken im Park an.", 0.0], ["clock", "Abwarten", "In einer Minute geht es von allein weiter.", 0.0]], "fallback": 2},
	"storm": {"icon": "rain", "title": "Ein Sturm zieht auf!", "text": "Gleich weht es kräftig. Was machen wir mit den Bahnen?", "note": "Sturm im Anmarsch!", "job": "", "spot": "", "wait": 28.0, "opts": [
		["lock", "Bahnen festmachen", "Solange fährt nichts, aber alles bleibt heil.", 0.0], ["muscle", "Sturmtrupp rufen", "Die Bahnen fahren weiter, und nichts geht kaputt.", 1.4], ["ride", "Einfach weiterfahren", "Vielleicht geht es gut. Vielleicht auch nicht.", 0.0]], "fallback": 2},
	"pipe": {"icon": "splash_", "title": "Rohrbruch!", "text": "Überall spritzt Wasser, und alle Klos sind zu.", "note": "Rohrbruch!", "job": "Noch %d Lecks", "spot": "droplet", "wait": 50.0, "opts": [
		["wrench", "Klempner rufen", "Er macht alles sofort dicht.", 0.8], ["hand", "Selbst abdichten", "Tippe die sechs Lecks auf den Wegen an.", 0.0], ["clock", "Helfer machen lassen", "Putzis schaffen das, aber es dauert.", 0.0]], "fallback": 2},
	"gulls": {"icon": "bird_", "title": "Freche Möwen!", "text": "Ein Schwarm Möwen klaut den Leuten Pommes und Eis. Die Buden verkaufen kaum noch etwas.", "note": "Möwen klauen Essen!", "job": "Noch %d Möwen", "spot": "", "wait": 45.0, "opts": [
		["hand", "Selbst verscheuchen", "Tippe alle Möwen an.", 0.0], ["dog", "Hund Bello mieten", "Er bellt einmal, und alle sind weg.", 0.7], ["fries", "Füttern", "Dann bleiben sie bis zum Abend.", 0.0]], "fallback": 2},
	"strike": {"icon": "megaphone", "title": "Die Helfer streiken!", "text": "Sie stehen am Tor und rufen: „Wir schuften den ganzen Tag! Das ist unfair!“", "note": "Streik am Tor!", "job": "", "spot": "", "wait": 40.0, "opts": [
		["coin", "Mehr Lohn geben", "Drei Tage lang ein Viertel mehr Lohn, dafür arbeiten alle schneller.", 0.0], ["present", "Ein Fest für das Team", "Alle sind wieder munter und zufrieden.", 1.2], ["cancel", "Nein sagen", "Heute und morgen arbeiten alle langsamer.", 0.0]], "fallback": 2},
	"rival": {"icon": "rival", "title": "So eine Frechheit!", "text": "Vor deinem Tor schwebt ein Werbeballon. Die Besucher laufen zu %s!", "note": "Werbung vor deinem Tor!", "job": "Noch %d-mal pusten", "spot": "", "wait": 45.0, "opts": [
		["icecream", "Gratis-Eis verteilen", "Dann kommen sogar mehr Leute als sonst.", 1.3], ["butterfly", "Ballon wegpusten", "Tippe ihn achtmal schnell an.", 0.0], ["meh", "Gar nicht beachten", "Bis morgen kommen weniger Leute.", 0.0]], "fallback": 2},
	# Diese beiden kommen nie zufällig, sondern nur, wenn man sich zu wenig kümmert
	"filth": {"icon": "trash", "title": "Müll-Alarm!", "text": "Überall liegt Abfall, und die Leute halten sich die Nase zu. So kommt bald niemand mehr.", "note": "Müll-Alarm!", "job": "Noch %d Müllberge", "spot": "trash", "wait": 45.0, "opts": [
		["broom", "Putztrupp rufen", "Alle Wege sind sofort blitzblank.", 1.3], ["hand", "Selbst aufräumen", "Tippe die acht Müllberge im Park an.", 0.0], ["clock", "Nichts tun", "Heute und morgen kommen viel weniger Leute.", 0.0]], "fallback": 2},
	"unsafe": {"icon": "repair", "title": "Pannen-Alarm!", "text": "So viele Bahnen sind kaputt! Die Besucher trauen sich kaum noch einzusteigen.", "note": "Pannen-Alarm!", "job": "Noch %d kaputte Bahnen", "spot": "wrench", "wait": 45.0, "opts": [
		["wrench", "Notdienst rufen", "Alle Bahnen sind sofort wieder heil.", 1.5], ["hammer", "Selbst reparieren", "Tippe die kaputten Bahnen im Park an.", 0.0], ["clock", "Nichts tun", "Heute und morgen kommen viel weniger Leute.", 0.0]], "fallback": 2},
}

var park: Park
var id := ""
var stage := ""                    ## ask = noch keine Antwort, run = läuft
var pick := -1
var t := 0.0
var limit := 60.0
var spots: Array = []              ## [{p, node, gull}]
var dark := false                  ## Bahnen fahren nicht an
var dry := false                   ## Klos sind zu
var strike := false
var foe := ""
var taps := 0
var mine := 0                      ## selbst angetippte Blasen
var hold := false                  ## Fenster offen: in Ruhe überlegen, die Uhr steht
var _old: Array = []
var _help := 0.0
var _fizz := 0.0
var _ad: Node3D
var _bad := {"filth": 0.0, "unsafe": 0.0}   ## so lange ist es schon schlimm
var _peace := 0.0                  ## Ruhe nach einem Alarm


func _init(p: Park) -> void:
	park = p


static func icon(k: String) -> String:
	return {"splash_": "droplet", "bird_": "fries"}.get(k, k)


func info() -> Dictionary:
	return LIST[id]


## Preise wachsen mit dem Park: Eine Einheit ist ungefähr ein Zwanzigstel vom Tagesverdienst.
func unit() -> float:
	return clampf(park.director._usual("earn", 3000.0) * 0.055 * sqrt(park.director.level()), 150.0, 30000.0)


func price(i: int) -> int:
	return int(snappedf(unit() * float(info().opts[i][3]), 50.0))


# --- Auswahl -----------------------------------------------------------------------------------

func _fits(k: String) -> bool:
	match k:
		"power": return park.count_cat("ride") >= 3
		"storm": return park.count_cat("ride") >= 4 and not Game.isle in ["cloud", "deep"]
		"pipe": return park.count("toilet") >= 1 and not Game.isle in ["cloud", "deep"]
		"gulls": return park.count_cat("shop") >= 4 and Game.isle != "deep"
		"strike": return park.staff.list.filter(func(h: Staff.Helper) -> bool: return h.type != "guard").size() >= 4
		"rival": return Game.stars >= 8 and not park.league.on
	return false


## Etwas Passendes aussuchen, das nicht gerade erst dran war.
func surprise() -> void:
	var ok := LIST.keys().filter(func(k: String) -> bool: return _fits(k) and not k in _old)
	if ok.is_empty():
		_old.clear()
		return
	start(ok.pick_random())


func start(k: String) -> void:
	if id != "" or not LIST.has(k):
		return
	id = k
	stage = "ask"
	pick = -1
	t = 0.0
	limit = float(LIST[k].wait)
	mine = 0
	_old.push_back(k)
	if _old.size() > 3:
		_old.pop_front()
	match k:
		"power":
			dark = true
			Sfx.ui("ooh")
		"storm":
			Sfx.ui("bell")
		"pipe":
			dry = true
			_signs()
			for c in _ways(6):
				_spot(Park.pos_of(c) + Vector3.UP * 0.9, "droplet")
		"gulls":
			var shops := park.buildings.filter(func(b: Building) -> bool: return b is Shop and b.id != "toilet")
			for i in 7:
				var b: Building = shops[i % shops.size()]
				_gull(b.position + Vector3(randf_range(-0.7, 0.7), float(b.def.h) * 0.72 if i % 2 == 0 else 0.05, randf_range(1.0, 1.6) if i % 2 else 0.0))
		"strike":
			strike = true
			park.staff.down_tools()
		"filth":
			var worst: Array = park.litter.keys()
			worst.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return park.litter[a].size() > park.litter[b].size())
			var got: Array[Vector2i] = []
			for c: Vector2i in worst:
				if got.size() < 8 and got.all(func(o: Vector2i) -> bool: return absi(o.x - c.x) + absi(o.y - c.y) > 4):
					got.push_back(c)
					_spot(Park.pos_of(c) + Vector3.UP * 0.9, "trash")
		"unsafe":
			for b in park.buildings:
				if b is Ride and (b as Ride).state == Ride.BROKEN:
					_spot(b.position + Vector3.UP * minf(float(b.def.h) * 0.5 + 0.8, 3.4), "wrench")
					spots.back()["ride"] = b
		"rival":
			foe = park.league.rival()
			_balloon()
	Game.say.emit(Loc.f("%s Entscheide schnell!", info().title))
	park.director._fx.clear()
	changed.emit()


func text() -> String:
	return Loc.f(str(info().text), League.PARKS[foe][0]) if id == "rival" else str(info().text)


func choose(i: int) -> bool:
	if id == "" or stage != "ask":
		return false
	var c := price(i)
	if c > 0:
		if not Game.can_pay(c):
			return false
		Game.pay(c, "other")
	pick = i
	stage = "run"
	t = 0.0
	limit = 60.0
	match [id, i]:
		["power", 0], ["pipe", 0]:
			end(true)
		["filth", 0]:
			for w: Vector2i in park.litter.keys():
				park.clean(w)
			for b: Building in park.bins:
				park.empty_bin(b)
			end(true)
		["unsafe", 0]:
			for s: Dictionary in spots:
				if is_instance_valid(s.ride):
					(s.ride as Ride).repair()
			end(true)
		["filth", 1], ["unsafe", 1]:
			limit = 150.0
			if spots.is_empty():         # die Helfer waren schneller
				end(true)
		["filth", 2], ["unsafe", 2]:
			_buff("Der schlechte Ruf", "sad", {"guests": 0.65}, 1)
			end(false)
		["power", 1]:
			var rides := park.buildings.filter(func(b: Building) -> bool: return b.def.cat in ["ride", "shop"])
			rides.shuffle()
			for b: Building in rides.slice(0, 5):
				_spot(b.position + Vector3.UP * minf(float(b.def.h) * 0.5 + 0.8, 3.4), "spark")
			limit = 120.0
		["pipe", 1]:
			limit = 200.0
		["pipe", 2]:
			limit = 200.0
		["storm", _]:
			limit = 26.0
			dark = i == 0
			park.director._weather_t = 30.0
			park.director._set_weather("rain" if Game.isle != "snow" else "snow")
			park.storm("vine")
		["gulls", 0]:
			limit = 150.0
		["gulls", 1]:
			Sfx.ui("bark")
			end(true)
		["gulls", 2]:
			_buff("Möwenschwarm", "fries", {"shop": 0.8, "happy": 0.4}, 1)
			end(false)
		["strike", 0]:
			_buff("Das Helferteam", "muscle", {"wages": 1.25, "team": 1.25}, 3)
			end(true)
		["strike", 1]:
			for h in park.staff.list:
				h.energy = 100.0
				h.show("party", 4.0)
			Fx.fireworks(park, 3, Vector3(0, 0, 28))
			end(true)
		["strike", 2]:
			_buff("Das Helferteam", "sad", {"team": 0.65}, 2)
			end(false)
		["rival", 0]:
			_buff("Eis-Fans", "icecream", {"guests": 1.14}, 1)
			end(true)
		["rival", 1]:
			taps = 8
			limit = 22.0
		["rival", 2]:
			_buff(League.PARKS[foe][0], "rival", {"guests": 0.8}, 2)
			end(false)
	changed.emit()
	return true


func _buff(who: String, icon_: String, fx: Dictionary, days: int) -> void:
	park.director.buffs.push_back({"id": "t_" + id, "who": who, "icon": icon_, "fx": fx, "until": park.director.day_no + days, "bad": fx.values().any(func(v: float) -> bool: return v < 0.9)})
	park.director._fx.clear()


## Wirkung, solange die Aufregung läuft.
func factor(what: String) -> float:
	if id == "gulls" and what == "shop":
		return 0.55
	if id == "rival" and what == "guests":
		return 0.8
	return 1.0


func left() -> int:
	return taps if id == "rival" else spots.size()


func note_text() -> String:
	if id == "":
		return ""
	if stage == "ask":
		return Loc.f("%s Was tun? (%d)", [info().note, ceili(maxf(0.0, limit - t))])
	if id == "storm":
		return Loc.f("Sturm! Noch %d Sekunden", ceili(maxf(0.0, limit - t)))
	if id == "power" and pick == 2:
		return Loc.f("Strom in %d Sekunden", ceili(maxf(0.0, limit - t)))
	return Loc.f(str(info().job), left()) if "%d" in str(info().job) else str(info().note)


## Wohin soll die Kamera, wenn man auf die Meldung tippt?
func look() -> Vector3:
	match id:
		"strike": return Vector3(0, 0, 29)
		"rival": return Vector3(0, 0, 40)
	return spots[0].p if not spots.is_empty() else Vector3(0, 0, 20)


# --- Ablauf --------------------------------------------------------------------------------------------

func tick(dt: float) -> void:
	if id == "":
		_watch(dt)
		return
	if not (hold and stage == "ask"):
		t += dt
	_fizz -= dt
	if _fizz <= 0.0:
		_fizz = 0.9
		_show()
	var pl := park.world.crowd.player if park.world.crowd else null
	if pl:
		for s: Dictionary in spots.duplicate():
			if Vector2(pl.pos.x - s.p.x, pl.pos.z - s.p.z).length() < 1.7:
				mine += 1
				hit(s)
	if stage == "ask":
		if t >= limit:
			choose(int(info().fallback))
		return
	# Helfer nehmen einem einen Teil ab
	var who := {"power": "mechanic", "pipe": "cleaner", "filth": "cleaner"}.get(id, "") as String
	if who != "" and not spots.is_empty():
		_help += dt * park.staff.count(who) / 24.0
		if _help >= 1.0:
			_help = 0.0
			hit(spots.back())
	if id == "":
		return
	if t >= limit:
		match id:
			"storm": _after_storm()
			"power": end(pick != 2)
			"rival":
				_buff(League.PARKS[foe][0], "rival", {"guests": 0.8}, 2)
				end(false)
			_: end(false)


## Zu viel Müll oder zu viele Pannen, und das eine ganze Weile lang: Alarm!
func _watch(dt: float) -> void:
	_peace -= dt
	if _peace > 0.0 or Game.free_mode() or Game.mode in ["visit", "tour"] or park.director.day_no < {"easy": 4, "normal": 3, "hard": 2}[Game.difficulty] or Game.guests < 20:
		return
	var rides := 0
	var out := 0
	for b in park.buildings:
		if b is Ride:
			rides += 1
			out += int((b as Ride).state == Ride.BROKEN)
	var bad := {"filth": park.director._clean < 48.0 and park.litter_count() > 24, "unsafe": out >= 3 and out * 10 >= rides * 3}
	for k: String in bad:
		_bad[k] = _bad[k] + dt if bad[k] else maxf(0.0, _bad[k] - dt * 2.0)
		if _bad[k] > 28.0:
			_bad[k] = 0.0
			_peace = 260.0
			start(k)
			return


func _show() -> void:
	match id:
		"pipe":
			for s: Dictionary in spots:
				Fx.burst(park, s.p - Vector3.UP * 0.7, "splash", 0.8)
			if not spots.is_empty():
				Sfx.at("splash", spots.pick_random().p, 0.5)
		"power":
			for s: Dictionary in spots:
				Fx.burst(park, s.p, "sparks")
		"storm":
			if stage == "run":
				var c := _ways(1)
				if not c.is_empty():
					Fx.burst(park, Park.pos_of(c[0]) + Vector3.UP, "dust", 2.0)
					Sfx.at("whoosh", Park.pos_of(c[0]), 0.9)
		"gulls":
			for s: Dictionary in spots:
				if randf() < 0.3 and s.node:
					var n: Node3D = s.node
					var tw := n.create_tween()
					tw.tween_property(n, "position:y", s.p.y + 0.5, 0.16)
					tw.tween_property(n, "position:y", s.p.y, 0.16)
					n.rotation.y += randf_range(-0.8, 0.8)


## Blase getroffen. Alle weg: geschafft!
func hit(s: Dictionary) -> void:
	if not s in spots:
		return
	spots.erase(s)
	if id == "filth":
		var m := Park.cell_of(s.p)
		for y in range(-3, 4):
			for x in range(-3, 4):
				park.clean(m + Vector2i(x, y))
	elif id == "unsafe" and is_instance_valid(s.ride):
		(s.ride as Ride).repair()
	Sfx.at("pop" if id != "gulls" else "whoosh", s.p, 1.0)
	Fx.burst(park, s.p, "stars" if id != "pipe" else "splash", 0.7)
	var n: Node3D = s.node
	var tw := n.create_tween()
	if id == "gulls":
		var away := Vector3(randf_range(-30, 30), 26, randf_range(-20, 40))
		n.rotation.y = atan2(away.x, away.z)
		tw.tween_property(n, "position", n.position + away, 2.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	else:
		tw.tween_property(n, "scale", Vector3.ONE * 0.01, 0.2)
	tw.tween_callback(n.queue_free)
	if spots.is_empty():
		if stage == "ask":
			pick = 1
		if id == "filth":              # der Rest ist dann schnell weggefegt
			for c: Vector2i in park.litter.keys():
				park.clean(c)
		end(true, mine >= 3)
	else:
		changed.emit()


func _after_storm() -> void:
	var broken := 0
	if pick == 2:
		for b in park.buildings:
			if b is Ride and b.is_open() and broken < 4 and randf() < 0.34:
				(b as Ride).wear = 1.0
				broken += 1
		for c in _ways(10):
			park.add_litter(c, Park.pos_of(c) + Vector3(randf_range(-0.4, 0.4), 0.012, randf_range(-0.4, 0.4)), "cup")
	park.director._weather_t = 0.0
	if broken > 0:
		Game.tell("after", Loc.f("Puh, der Sturm ist vorbei. %d Bahnen quietschen und brauchen einen Schraubi!", broken) if broken > 1 else "Puh, der Sturm ist vorbei. Eine Bahn quietscht und braucht einen Schraubi!", park.buildings.filter(func(b: Building) -> bool: return b is Ride and (b as Ride).wear >= 1.0).front())
	end(broken == 0)


## Schluss. own heißt: selbst geschafft, dafür gibt es eine Belohnung.
func end(good: bool, own := false) -> void:
	var k := id
	id = ""
	stage = ""
	dark = false
	taps = 0
	for s: Dictionary in spots:
		if is_instance_valid(s.node):
			(s.node as Node3D).queue_free()
	spots.clear()
	if dry:
		dry = false
		_signs()
	if strike:
		strike = false
		park.staff.back_to_work()
	if _ad and is_instance_valid(_ad):
		var tw := _ad.create_tween()
		tw.tween_property(_ad, "position", _ad.position + Vector3(40, 45, 30), 5.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tw.tween_callback(_ad.queue_free)
		_ad = null
	if good:
		Game.count_stat("troubles")
		Sfx.ui("fanfare")
		park.crowd.cheer_all()
		if own:
			var pay := int(snappedf(unit() * 0.5, 50.0))
			Game.earn(pay, "prize")
			Game.toast.emit(Loc.f("Selbst geschafft! +%s Münzen", UiKit.num(pay)), "medal")
		else:
			Game.toast.emit({"power": "Der Strom ist wieder da!", "storm": "Der Sturm ist vorbei, alles heil!", "pipe": "Alles wieder dicht!", "gulls": "Alle Möwen sind weg!", "strike": "Das Team arbeitet wieder!", "rival": "Der Werbeballon fliegt davon!", "filth": "Der Park ist wieder sauber!", "unsafe": "Alle Bahnen fahren wieder!"}[k], "ok")
	elif k == "power":
		Game.toast.emit("Der Strom ist wieder da!", "spark")
	park.director._fx.clear()
	changed.emit()


# --- Bausteine -----------------------------------------------------------------------------------------

func _ways(n: int) -> Array[Vector2i]:
	var o: Array[Vector2i] = []
	for i in Park.N * Park.N:
		if park.path[i]:
			o.push_back(Park.at_ix(i))
	o.shuffle()
	return o.slice(0, n)


## Klos auf- und zusperren.
func _signs() -> void:
	for b in park.buildings:
		if b.id == "toilet":
			b.cordon(b.shut_reason())


func _spot(p: Vector3, ic: String) -> void:
	var n := Node3D.new()
	n.position = p
	for e: Array in [["bubble", 0.0], [ic, 0.01]]:
		var s := Sprite3D.new()
		s.texture = Catalog.icon(ic) if e[0] != "bubble" else _disc()
		s.pixel_size = 0.0125 if e[0] != "bubble" else 0.019
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.no_depth_test = true
		s.render_priority = 5 if e[0] == "bubble" else 6
		s.shaded = false
		n.add_child(s)
	park.add_child(n)
	var tw := n.create_tween().set_loops()
	tw.tween_property(n, "scale", Vector3.ONE * 1.22, 0.45).set_trans(Tween.TRANS_SINE)
	tw.tween_property(n, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_SINE)
	spots.push_back({"p": p, "node": n})


static var _round := {}

static func _disc(hollow := false) -> Texture2D:
	if not _round.has(hollow):
		var g := GradientTexture2D.new()
		g.width = 128
		g.height = 128
		g.fill = GradientTexture2D.FILL_RADIAL
		g.fill_from = Vector2(0.5, 0.5)
		g.fill_to = Vector2(1.0, 0.5)
		var r := Gradient.new()
		r.offsets = PackedFloat32Array([0.0, 0.74, 0.78, 0.93, 0.98])
		var mid := Color(1.0, 0.99, 0.96, 0.12 if hollow else 1.0)
		r.colors = PackedColorArray([mid, mid, Color("ff5c86"), Color("ff5c86"), Color(1.0, 0.36, 0.52, 0.0)])
		g.gradient = r
		_round[hollow] = g
	return _round[hollow]


func _gull(p: Vector3) -> void:
	var n := park.world.prop("gull", p, randf() * TAU, 1.9)
	var s := Sprite3D.new()
	s.texture = _disc(true)
	s.pixel_size = 0.0085
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.no_depth_test = true
	s.render_priority = 5
	s.position.y = 0.4
	n.add_child(s)
	spots.push_back({"p": p, "node": n, "gull": true})


func _balloon() -> void:
	_ad = Node3D.new()
	_ad.position = Vector3(7.0, 6.0, 45.5)
	park.add_child(_ad)
	var m := MeshInstance3D.new()
	m.mesh = Catalog.mesh("world_airballoon")
	var mat := park.world.toy.duplicate() as ShaderMaterial
	mat.set_shader_parameter("hue", 0.78)
	m.material_override = mat
	_ad.add_child(m)
	var l := Label3D.new()
	l.font = UiKit.bold
	l.font_size = 80
	l.outline_size = 30
	l.outline_modulate = Color("7a2b8f")
	l.text = Loc.f("Kommt zu\n%s!", League.PARKS[foe][0])
	l.pixel_size = 0.0115
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 4
	l.position = Vector3(0, 5.2, 0)
	_ad.add_child(l)


## Tippt der Finger auf eine Blase, eine Möwe oder den Ballon?
func tap(cam: Camera3D, screen: Vector2) -> bool:
	if id == "":
		return false
	if id == "rival" and _ad and taps > 0:
		var c := _ad.position + Vector3.UP * 5.0
		if not cam.is_position_behind(c) and cam.unproject_position(c).distance_to(screen) < maxf(46.0, cam.unproject_position(c).distance_to(cam.unproject_position(c + Vector3.UP * 2.8))):
			taps -= 1
			Sfx.ui("pop")
			Fx.burst(park, c, "stars", 0.8)
			var tw := _ad.create_tween()
			tw.tween_property(_ad, "position", _ad.position + Vector3(0.9, 0.5, 0.5), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if taps == 0:
				end(true, true)
			else:
				changed.emit()
			return true
		return false
	if stage == "ask" and not id in ["pipe", "gulls", "filth", "unsafe"]:
		return false
	var best := {}
	var bd := 46.0 if Game.touch else 36.0
	for s: Dictionary in spots:
		if cam.is_position_behind(s.p):
			continue
		var d := cam.unproject_position(s.p + Vector3.UP * (0.4 if s.has("gull") else 0.0)).distance_to(screen)
		if d < bd:
			bd = d
			best = s
	if best.is_empty():
		return false
	mine += 1
	hit(best)
	return true
