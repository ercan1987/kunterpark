class_name Guest
extends RefCounted
## Ein Besucher mit Wünschen, Laune und Taschengeld.

enum { ARRIVE, WALK, QUEUE, BOARD, RIDE, LAND, SHOP, LEAVE, CHEER, SICK, GONE, FREE, SIT, EMOTE,
	LINE, SERVE, INSIDE, PLAY, SPOT, OOPS, SLEEP, TICKET, LOST }  ## FREE, SIT, EMOTE nur für die eigene Figur; SHOP heißt: bekommt gerade etwas

const NAMES := ["Mia", "Ben", "Lina", "Emil", "Yusuf", "Ayla", "Oskar", "Frida", "Leo", "Nele", "Can", "Ida", "Paul", "Zoe", "Mats", "Elif", "Jonas", "Clara", "Finn", "Mila", "Anton", "Rosa", "Till", "Lotte", "Kofi", "Amira", "Henri", "Pia", "Bruno", "Greta", "Deniz", "Luise"]
const GIRLS := ["Mia", "Lina", "Ayla", "Frida", "Nele", "Ida", "Zoe", "Elif", "Clara", "Mila", "Rosa", "Lotte", "Amira", "Pia", "Greta", "Luise"]
const BOYS := ["Ben", "Emil", "Yusuf", "Oskar", "Leo", "Can", "Paul", "Mats", "Jonas", "Finn", "Anton", "Till", "Kofi", "Henri", "Bruno", "Deniz"]
const SHIRTS := [Color("ff6b6b"), Color("ffc93c"), Color("4fc3f7"), Color("7ed957"), Color("b388ff"), Color("ff8ac5"), Color("ff9f45"), Color("37d3c0"), Color("ffffff"), Color("5b8def")]
const HAIRS := [Color("4a3123"), Color("2b2430"), Color("e8b04a"), Color("b5562e"), Color("8a5a3a"), Color("f2d38b"), Color("6b4a86")]

const GREY := [Color("e4dfe0"), Color("c9c4c8"), Color("a39d9f")]

const SKINS := [0.0, 0.2, 0.45, 0.7, 1.0]


## Muster, Hosenlänge, Schuhe und Augen als eine Zahl für crowd.gdshader (steckt vor dem Komma der Hosenfarbe).
static func cut_of(l: Dictionary) -> float:
	return 2.0 + posmod(int(l.pattern), 4) + 4.0 * posmod(int(l.short), 2) + 8.0 * posmod(int(l.shoes), 3) + 24.0 * posmod(int(l.eyes), 3)


## Aussehen übers Netz: fünf Zahlen wie früher, das Neue steckt in den Zehnern und Sechsern.
static func pack(l: Dictionary) -> Array:
	return [int(l.shirt) % 10 + 10 * int(l.pattern), int(l.hair) % 7 + 7 * int(l.eyes), int(l.style), int(l.skin), int(l.pants) % 6 + 6 * (int(l.short) + 2 * int(l.shoes))]


static func unpack(a: Array) -> Dictionary:
	var c := int(a[4]) / 6
	return {"shirt": int(a[0]) % 10, "pattern": int(a[0]) / 10 % 4, "hair": int(a[1]) % 7, "eyes": int(a[1]) / 7 % 3, "style": int(a[2]) % 6, "skin": int(a[3]) % 5,
		"pants": int(a[4]) % 6, "short": c % 2, "shoes": c / 2 % 3}


## Zieht an, was in l steht (Game.look oder unpack()).
func put_on(l: Dictionary) -> void:
	shirt = SHIRTS[posmod(int(l.shirt), SHIRTS.size())]
	hair = HAIRS[posmod(int(l.hair), HAIRS.size())]
	hair_type = posmod(int(l.style), 6)
	skin = SKINS[posmod(int(l.skin), 5)]
	pants = posmod(int(l.pants), 6) / 6.0
	cut = cut_of(l)


var park: Park
var crowd: Crowd
var name := ""
var pos := Vector3.ZERO
var yaw := 0.0
var state := ARRIVE
var cell := Vector2i.ZERO
var prev := Vector2i.ZERO
var goal: Building
var target := Vector3.ZERO
var way: Array[Vector3] = []
var off := Vector2.ZERO
var pace := 1.6
var money := 60
var hunger := 0.0
var thirst := 0.0
var toilet := 0.0
var tired := 0.0                   ## wächst beim Laufen, sinkt auf Bänken und im Hotel
var happy := 75.0
var brave := 0.5
var age := 0.0
var stay := 260.0
var think_t := 0.0
var t := 0.0
var from := Vector3.ZERO
var ride: Ride
var seat := 0
var ridden := {}
var icon := ""
var icon_t := 0.0                  ## so lange gilt es für das Verhalten; gezeigt wird mood
var mood := Mood.new()
var scale := 1.0
var shirt := Color.WHITE
var hair := Color.WHITE
var hair_type := 0
var skin := 0.0
var pants := 0.0
var phase := 0.0
var cut := 0.0                     ## 0: Muster, Hosenlänge, Schuhe und Augen nach Zufall, sonst cut_of()
var balloon := false
var balloon_col := Color.WHITE
var lag := Vector3.ZERO            ## so weit hängt der Ballon hinterher
var lag_v := Vector3.ZERO
var lag_p := Vector3.ZERO
var lag_t := 0.0
var ate := 0.0                     ## voller Bauch: steigt mit jedem Bissen, sinkt um 1 je Sekunde
var dizzy := 0.0                   ## Drehwurm: wächst mit wilden Fahrten, lässt langsam nach
var pose := 1                      ## Haltung für den Shader
var held := ""                     ## was in der Hand ist (siehe Crowd.HELD)
var size := 2                      ## Portion in der Hand: 1 klein, 2 mittel, 3 groß
var bites := 0                     ## so oft wird noch abgebissen, klein einmal, groß dreimal
var bite_t := 0.0                  ## läuft, während gerade abgebissen oder getrunken wird
var next_bite := 0.0
var meal := {}                     ## was die ganze Portion bewirkt, jeder Bissen gibt seinen Teil
var act := 0.5                     ## wie weit der Biss ist, 0 bis 1 (für den Shader)
var _tasted := false
var hat := -1
var painted := false
var umbrella := false
var rare := ""                     ## seltener Besucher, siehe Rares
var met := false
var plush := false
var fav := ""
var sick := false
var astray := false                ## findet ohne Gehweg nicht zum Tor
var eaten := {}
var knows_map := false
var bought := {}
var dance := 4
var is_player := false
var inspector := false
var _in_slot := false
var hidden := false                ## gerade hinter einer Tür
var step := 0                      ## Schritt in einer Handlung
var place := -1                    ## Kabine, Stand oder Sitzplatz
var spot := {}                     ## {b, cell, kind} Bank, Müllmonster, Brunnen ...
var order := 1                     ## bestellte Größe: 0 klein, 1 mittel, 2 groß
var snack := ""                    ## woraus der Müll in der Hand mal war
var carry := 0                     ## so viele Kacheln trägt er den Müll noch
var _bench_look := -1
var stubborn := false              ## „Ich muss gar nicht!“
var exit_by := "ferry"
var came := ""                     ## Bauplatz vor dem Tor, falls er mit dem Auto kam
var car := 0
var nights := 0
var ticket := ""                   ## Karte von der Kasse: day, eve, fam, band
var purse := 1.0                   ## wie viel ihm der Eintritt im Vergleich zu Desk.fair() wert ist
var keen := 4.0                    ## wie oft er fahren will, wichtig fürs Alles-drin-Band
var ride_next := true
var saw := {}                      ## was er für die Bewertung behält: Schlagwort -> Gewicht, „-“ davor heißt schlecht
var hyped := false                 ## kam wegen der Werbung und erwartet etwas
var near := false                  ## wird fein gezeichnet und lebt jedes Bild, siehe Crowd
var slot := -1                     ## Platz in der Fernliste
var last := 0.0                    ## bis hierhin hat er gelebt (Crowd.clock)
var vel := Vector2.ZERO            ## Tempo in x und z, damit er in der Ferne zwischen zwei Schritten weiterläuft
var seen_at := Vector3.ZERO        ## wo er in der Ferne gezeigt wird, mit welchem Tempo und seit wann (Game.gtime)
var seen_vel := Vector2.ZERO
var seen_t := -1.0
var over := 0.0                    ## Weg, der beim letzten Schritt übrig blieb
var rides_far := false
var flies_far := false
var wears_mood := false
var _hair_far := 0.0
var fam: Family                    ## gehört zu einer Familie, sonst null


func setup(p: Park, c: Crowd) -> void:
	park = p
	crowd = c
	name = NAMES.pick_random()
	var kid := randf() < 0.62
	scale = randf_range(0.74, 0.9) if kid else randf_range(1.02, 1.16)
	pace = randf_range(1.7, 2.35)
	shirt = SHIRTS.pick_random()
	hair = HAIRS.pick_random()
	hair_type = [0, 0, 1, 1, 2, 2, 3, 4].pick_random() if kid else [0, 0, 0, 1, 1, 3, 4, 5].pick_random()
	if not kid and randf() < 0.18:       # Oma oder Opa
		hair_type = 5 + randi() % 2
		hair = GREY.pick_random()
	if hair_type == 3:
		hair = SHIRTS.pick_random()
	phase = randf()
	name = (GIRLS if girl() else BOYS).pick_random()
	skin = pow(randf(), 1.5)
	pants = randf()
	brave = randf()
	money = randi_range(80, 170) + int(park.desk.fair() * 3.0)
	purse = randf_range(0.92, 1.75)
	knows_map = park.research.has("app")
	keen = randf_range(1.5, 5.5)
	hunger = randf_range(0, 40)
	thirst = randf_range(5, 45)
	toilet = randf_range(0, 35)
	tired = randf_range(0, 30)
	stay = randf_range(200, 380) * (1.15 if park.research.has("glow") else 1.0) * park.roomy()       # auf einer großen Insel gibt es mehr zu sehen
	fav = Catalog.ids("shop").filter(func(k: String) -> bool: return Catalog.item(k).group == "food").pick_random()
	off = Vector2(randf_range(-0.62, 0.62), randf_range(-0.62, 0.62))


## Haarfarbe für die Ferne, siehe Crowd.hair_code()
func hair_far() -> float:
	if _hair_far == 0.0:
		_hair_far = Crowd.hair_code(hair, hair_type in [1, 2, 5, 7])
	return _hair_far


func show(i: String, secs := 2.6) -> void:
	mood.show(i, secs)
	icon = i
	icon_t = secs


## Der Gemütszustand im Gesicht, so lange er anhält (Zahlen wie in crowd.gdshader). Emojis zeigen dagegen nur kurz, was gerade passiert ist.
enum { SAD, CALM, GLAD, THRILLED, ANGRY, SLEEPY, QUEASY, SCARED, URGENT, HUNGRY, BORED, AMAZED, CRYING }
const FELT := {"heart": THRILLED, "star": THRILLED, "party": THRILLED, "smile": GLAD, "music": THRILLED, "gift": THRILLED, "sad": SAD, "cry": CRYING, "trash": ANGRY, "money": ANGRY, "clock": ANGRY, "sick": QUEASY,
	"spark": SCARED, "droplet": SAD, "butterfly": AMAZED, "photo": AMAZED, "idea": AMAZED, "search": SCARED, "burger": HUNGRY, "drink": HUNGRY, "toilet": URGENT, "sleepy": SLEEPY}
const FACE_NAME := ["traurig", "zufrieden", "fröhlich", "begeistert", "wütend", "müde", "mir ist übel", "ängstlich", "ich muss dringend", "hungrig oder durstig", "gelangweilt", "staunend", "zum Weinen"]
var face := GLAD
var _face_t := 0.0


func _make_face(dt: float) -> void:
	_face_t -= dt
	if _face_t <= 0.0:
		_face_t = 0.4 if near else 1.0
		face = _look_on_face()


func _look_on_face() -> int:
	if state == SICK or sick:
		return QUEASY
	if state in [CHEER, EMOTE] and happy > 40.0:
		return THRILLED
	if state == RIDE and ride:
		if dizzy > 0.75:
			return QUEASY
		if ride.thrill > 0.55 and brave < 0.42:
			return SCARED
		return THRILLED if ride.thrill > 0.4 or happy > 78.0 else GLAD
	if state == SLEEP:
		return SLEEPY
	if mood.t > Mood.HOLD - 5.0 and FELT.has(mood.icon):        # eben ist etwas passiert
		return FELT[mood.icon]
	if happy < 9.0:
		return CRYING if scale < 0.95 else ANGRY
	if toilet > 84.0:
		return URGENT
	if dizzy > 0.75:
		return QUEASY
	if tired > 80.0:
		return SLEEPY
	if hunger > 78.0 or thirst > 78.0:
		return HUNGRY
	if happy < 26.0:
		return ANGRY if fposmod(phase * 7.0, 1.0) < 0.5 else SAD
	if happy < 40.0:
		return SAD
	if state in [QUEUE, LINE] and t > 22.0 and happy < 72.0:
		return BORED
	if happy < 50.0:
		return BORED
	if happy < 64.0:
		return CALM
	return THRILLED if happy > 90.0 and fposmod(age * 0.05 + phase, 1.0) < 0.4 else GLAD


func feel(d: float, i := "") -> void:
	happy = clampf(happy + d, 0.0, 100.0)
	if i != "":
		show(i)
		if d > 0.0 and i in ["heart", "smile", "star", "party", "cool"] and randf() < 0.55:
			Sfx.at("giggle", pos, 0.5)
		elif d < -8.0 and i == "sad" and scale < 0.95:
			Sfx.at("cry", pos, 0.35)


## Das fehlt oder nervt: für Theos Hinweise und die eigene Bewertung.
func miss(what: String, much := 1.0) -> void:
	crowd.wish(what, Vector3(pos.x, 0.0, pos.z))
	saw["-" + what] = float(saw.get("-" + what, 0.0)) + much


func keep(tag: String, much: float) -> void:
	saw[tag] = float(saw.get(tag, 0.0)) + much


func thought() -> String:
	if state == LOST:
		return "Ui, ein Schmetterling!" if fam.stage == "run" else "Schluchz! Wo sind denn alle hin?" if fam.stage == "cry" else "Hurra, wir gehen zu Mama und Papa!"
	if fam and fam.lost:
		return Loc.f("%s! Wo bist du?", fam.lost.name)
	if rare != "":
		return Rares.LIST[rare][6]
	if inspector:
		return "Hm. Ich schaue ganz genau hin."
	if state == RIDE:
		return "Juhuuu! Ist das toll!" if ride and ride.thrill > 0.5 else "Ist das schön hier oben!"
	if state in [QUEUE, LINE]:
		return "Gleich bin ich dran!"
	if state == TICKET:
		return "Was kostet heute der Eintritt?"
	if state == PLAY:
		return "Diesmal treffe ich bestimmt!"
	if state == SPOT and spot.get("kind", "") == "sit":
		return "Puh, meine Füße. Kurz ausruhen."
	if state == SLEEP:
		return "Zzz …"
	if state == OOPS:
		return "Ups! Das ist mir jetzt aber peinlich."
	if held == "trash":
		return "Wo ist denn hier ein Mülleimer?"
	if stubborn and toilet > 70.0:
		return "Ich muss gar nicht! Wirklich nicht!"
	if tired > 78.0:
		return "Puh, bin ich müde. Gibt es hier eine Bank?"
	if toilet > 70.0:
		return "Ich muss dringend mal aufs Klo!"
	if thirst > 70.0:
		return "Ich hab so einen Durst!"
	if hunger > 70.0:
		return "Mein Bauch knurrt. Wo gibt es was zu essen?"
	if state == LEAVE:
		return "Das war ein toller Tag!" if happy > 55.0 else "Ich will nach Hause."
	if money < 6:
		return "Mein Taschengeld ist alle."
	if goal != null and goal is Ride:
		return Loc.f("Ich will zu: %s!", goal.def.name)
	if park.director.weather == "rain" and not umbrella:
		return "Ich werde ganz nass!"
	if park.director.weather == "snow" and randf() < 0.4:
		return "Juhu, es schneit! Ich fange Flocken mit der Zunge."
	if park.season.fest and randf() < 0.3:
		return Loc.f("%s! Hier ist alles so schön geschmückt.", park.season.title())
	if park.director.weather == "heat" and thirst > 40.0:
		return "Puh, ist das heiß heute!"
	if painted and randf() < 0.3:
		return "Ich bin ein Tiger! Grrr!"
	if held != "" and held != "camera" and randf() < 0.5:
		return "Mmmh, lecker!"
	if randf() < 0.25:
		return Loc.f("Am liebsten esse ich hier: %s.", Catalog.item(fav).name)
	if happy > 80.0:
		return "Das ist der beste Park der Welt!"
	if happy < 35.0:
		return "Mir ist ein bisschen langweilig."
	return "Was mach ich als Nächstes?"


# --- Ablauf --------------------------------------------------------------------

static var _big := 1.0             ## siehe Park.roomy()
static var _quick := 1.0           ## auf großen Inseln gehen alle etwas flotter
static var _need := 1.0            ## Dinge, die für alle gleich sind, einmal je Bild ausgerechnet
static var _lev := 1.0
static var _wh := 0.0
static var _wt := 0.0
static var _wo := 0.0
static var _wl := 0.0
static var _fun := 0.0
static var _wind := ""
static var _soak := 0.16

static func world_now(p: Park) -> void:
	_lev = p.director.level()
	_big = p.roomy()
	_quick = sqrt(_big)
	var eat := pow(_big, 1.6)      # wer länger bleibt, hat nicht ständig Durst: Sonst bräuchte ein Riesenpark hundert Buden
	_need = sqrt(_lev)
	_wind = p.director.weather
	_wh = 0.26 / eat * _need * Isles.need("hunger")
	_wt = 0.33 / eat * _need * (2.0 if _wind == "heat" and not p.research.has("weather") else 1.0) * Isles.need("thirst")
	_wo = 0.125 / eat * Isles.need("toilet")
	_wl = _need * Isles.need("tired") * (1.25 if _wind == "heat" else 1.0)
	_fun = p.director.fx("happy") * 0.05 + (0.08 if _wind == "snow" else 0.0)
	_soak = 0.0 if _wind != "rain" else 0.05 if p.research.has("weather") else 0.16


func tick(dt: float) -> void:
	age += dt
	vel = Vector2.ZERO
	var l := _lev
	hunger = minf(100.0, hunger + dt * _wh)
	thirst = minf(100.0, thirst + dt * _wt)
	toilet = minf(100.0, toilet + dt * _wo)
	if state == WALK:
		tired = minf(100.0, tired + dt * 0.34 * _wl / _big)
	elif state == RIDE:
		tired = maxf(0.0, tired - dt * 0.35)
	elif state in [LEAVE, TICKET, QUEUE, LINE]:
		tired = minf(100.0, tired + dt * 0.14 * _wl)
	if near:
		_noises(dt)
	if held != "":
		_munch(dt)
	ate = maxf(0.0, ate - dt)
	dizzy = maxf(0.0, dizzy - dt * 0.012)
	mood.tick(dt)
	_make_face(dt)
	if icon_t > 0.0:
		icon_t -= dt
	var bad := maxf(0.0, hunger - 75.0) + maxf(0.0, thirst - 75.0) + maxf(0.0, toilet - 75.0) + maxf(0.0, tired - 80.0) * 0.8
	if state != LEAVE:             # auf dem Heimweg zählt, wie der Tag war
		happy = clampf(happy - dt * (0.07 * l / _big + bad * 0.012 + (_soak if not umbrella and state != RIDE else 0.0)) + dt * _fun, 0.0, 100.0)
	match state:
		ARRIVE, LEAVE:
			pose = 1
			if way.is_empty() and fam and fam.lead != self and state == LEAVE and fam.lead.state == LEAVE and fam.lead.way.is_empty() and not cell in Park.GATE_CELLS:
				if _go(target, dt, 1.3):
					var n := fam.behind(self)
					if n == cell:
						pose = 0
					else:
						_to(n)
			elif way.is_empty():
				_grid_walk(dt)
			elif way.size() == 1 and state == LEAVE and not park.world.boarding(exit_by):
				# am Steg, an der Haltestelle oder am Bahnsteig warten
				pose = 0
				t += dt
				if t > (45.0 if near or crowd.list.size() < 400 else 12.0):
					state = GONE
			elif astray and state == ARRIVE and icon == "question" and icon_t > 1.4:
				pose = 0                # stehen bleiben und ratlos schauen
				yaw += sin(icon_t * 4.0) * dt * 1.6
			elif _go(way[0], dt, 0.7 if astray else 1.0) or state == ARRIVE and ticket == "" and not astray and cell in Park.GATE_CELLS and Desk.square(pos):
				if state == ARRIVE and ticket == "" and not astray and cell in Park.GATE_CELLS and Desk.square(pos):
					way.clear()                # gleich hinten anstellen
				else:
					way.pop_front()
				if astray and state == ARRIVE:
					_search_way()
				elif way.is_empty():
					if state == LEAVE:
						state = GONE
					elif ticket == "" and cell in Park.GATE_CELLS:
						state = TICKET
						t = 0.0
						_in_slot = false
						park.desk.join(self)
					else:
						_enter()
		WALK:
			pose = 12 if toilet > 84.0 else 1
			_grid_walk(dt)
			if toilet >= 100.0 and state == WALK and not inspector:
				_wet_pants()
		TICKET:
			_at_desk(dt)
		LOST:
			fam.tick_lost(self, dt)
		QUEUE:
			var i := ride.queue.find(self)
			if i < 0:
				_back_to_path()
				return
			_in_slot = _go(ride.slot_pos(i), dt, 1.25)
			pose = 0 if _in_slot else 1
			if _in_slot:
				yaw = lerp_angle(yaw, ride.rotation.y + PI, minf(1.0, dt * 4.0))
			t += dt
			happy = maxf(0.0, happy - dt * 0.12)
			if toilet >= 100.0 and not inspector:
				ride.queue.erase(self)
				ride = null
				_wet_pants()
				return
			if t > 75.0 / l and i > 4 and randf() < dt * 0.05 * l:
				ride.queue.erase(self)
				feel(-10.0, "clock")
				miss("line")
				_back_to_path()
		BOARD:
			t += dt / 0.55
			var g := ride.seat_transform(seat)
			var k := minf(t, 1.0)
			pos = from.lerp(g.origin, k) + Vector3.UP * sin(k * PI) * 0.9
			yaw = lerp_angle(yaw, g.basis.get_euler().y, k)
			pose = 0
			if t >= 1.0:
				state = RIDE
		RIDE:
			pass
		LAND:
			t += dt / 0.7
			var k := minf(t, 1.0)
			pos = from.lerp(target, k) + Vector3.UP * sin(k * PI) * 1.1
			pose = 0
			if t >= 1.0:
				cell = ride.gate() if ride else Park.cell_of(pos)
				prev = cell
				_after_ride()
		LINE:
			_line(dt)
			if state == LINE and toilet >= 100.0 and not inspector:
				_leave_shop()
				_wet_pants()
		SERVE:
			_serve(dt)
		INSIDE:
			_inside(dt)
		PLAY:
			_playing(dt)
		SPOT:
			_at_spot(dt)
		SLEEP:
			_sleeping(dt)
		OOPS:
			t += dt
			pose = 11
			if step == 0 and t > 1.1:
				step = 1
				park.add_litter(cell, Vector3(pos.x, 0.012, pos.z), "pee")
				park.director.note("extra", "pee")
				Sfx.at("splash", pos, 0.45)
				Fx.burst(park, pos + Vector3.UP * 0.3, "pee", 0.5)
				toilet = 12.0
				stubborn = false
				feel(-22.0, "sad")
				saw["-toilet"] = 3.0
			if t > 2.4:
				state = WALK
		CHEER:
			pose = dance
			if t > 0.6 and randf() < dt * 0.8:
				Sfx.at("yay" if dance == 4 else "giggle", pos, 0.5)
			t -= dt
			if t <= 0.0:
				state = WALK
				dance = 4
		SICK:
			pose = 13 if t < 1.5 else 11
			var was := t
			t -= dt
			var p := pos + Vector3(sin(yaw), 0, cos(yaw)) * 0.62
			if was > 1.1 and t <= 1.1:
				Fx.burst(park, pos + Vector3(sin(yaw) * 0.4, 0.62 * scale, cos(yaw) * 0.4), "sick", 1.0)
				Sfx.at("sick", pos, 0.8)
			if was > 0.8 and t <= 0.8:
				park.add_litter(cell, Vector3(p.x, 0.012, p.z), "sick")
				park.director.note("extra", "sick")
				feel(-8.0, "sick")
				saw["-sick"] = 2.0
				# Das steckt an: Wer gerade gegessen hat und zusieht, dem wird auch flau
				for o in crowd.list:
					if o != self and not o.is_player and o.state == WALK and o.ate > 35.0 and o.pos.distance_to(pos) < 3.2 and randf() < 0.16:
						o._throw_up()
						o.t = 2.4 + randf() * 0.8
			if t <= 0.0:
				state = WALK
				if sick:
					goal = _find_shop("sick")


## Zu lange gewartet: Es geht in die Hose.
func _wet_pants() -> void:
	_drop_goal()
	pos.y = 0.0
	state = OOPS
	t = 0.0
	step = 0
	show("toilet", 2.0)


## Der Bauch macht nicht mehr mit.
func _throw_up() -> void:
	_drop_goal()
	state = SICK
	sick = true
	t = 2.4
	dizzy *= 0.4
	show("sick", 1.6)


# --- Essen und Trinken ---------------------------------------------------------------

func bite_len() -> float:
	return 1.5 if held == "cup" else 1.25


## Wie viel schon weg ist, 0 bis 1. Der Biss selbst zählt ab der Mitte der Bewegung.
func gone() -> float:
	return clampf(1.0 - bites / float(maxi(1, size)), 0.0, 1.0) if bites > 0 or bite_t > 0.0 else 0.0


## Etwas Leckeres in die Hand nehmen.
func take_food(id: String, what: Dictionary) -> void:
	var p := Catalog.portion(id)
	held = p[0]
	size = p[1]
	bites = size
	meal = what
	bite_t = 0.0
	next_bite = randf_range(1.0, 3.0)


func eating() -> bool:
	return held in Crowd.FOOD and bites > 0


## Was noch in der Hand steckt und erst mit dem Essen wirkt.
func coming(what: String) -> float:
	return float(meal.get(what, 0.0)) * bites / float(maxi(1, size)) if eating() else 0.0


func _munch(dt: float) -> void:
	if not held in Crowd.FOOD or hidden or not (state in [WALK, LEAVE, QUEUE, LINE, SPOT, FREE, SIT, EMOTE, CHEER] or bite_t > 0.0 and state == PLAY):
		return
	if bite_t > 0.0:
		var half := bite_len() * 0.5
		bite_t -= dt
		if not _tasted and bite_t <= half:
			_tasted = true
			_taste()
		if bite_t <= 0.0:
			bite_t = 0.0
			next_bite = randf_range(3.0, 6.5)
			if bites <= 0 and held in Crowd.FOOD:
				_finish_snack()
		return
	if is_player:
		return
	next_bite -= dt
	if next_bite <= 0.0:
		start_bite()


func start_bite() -> void:
	if bites <= 0:
		bites = 1
	bite_t = bite_len()
	_tasted = false


## Ein Bissen oder Schluck: Jetzt wirkt sein Teil der Portion.
func _taste() -> void:
	bites -= 1
	var part := 1.0 / maxi(1, size)
	hunger = clampf(hunger - float(meal.get("hunger", 0.0)) * part, 0.0, 100.0)
	thirst = clampf(thirst - float(meal.get("thirst", 0.0)) * part + float(meal.get("dry", 0.0)) * part, 0.0, 100.0)
	toilet = minf(100.0, toilet + float(meal.get("toilet", 0.0)) * part)
	ate += float(meal.get("full", 0.0)) * part
	feel(float(meal.get("fun", 0.0)) * part, "heart" if is_player or randf() < 0.2 else "")
	if pos.distance_squared_to(Sfx.listener) < 200.0:
		Sfx.at("pour" if held == "cup" else ["eat", "crunch"].pick_random(), pos, 0.55)
		if held == "cup" and bites >= size - 1 and randf() < 0.16:
			Sfx.at("burp", pos, 0.5)
		if held != "cup":
			Fx.crumbs(park, pos + Vector3(sin(yaw) * 0.24, 0.74 * scale + pos.y * 0.0, cos(yaw) * 0.24), Color(ModelsFood.CUT[held][3]))
	# viel zu viel auf einmal
	if ate > 170.0 and randf() < 0.5 and state in [WALK, FREE]:
		held = ""
		bites = 0
		bite_t = 0.0
		_throw_up()


## Kleine Geräusche nebenbei: kauen, niesen, seufzen. Zu hören nur ganz in der Nähe.
func _noises(dt: float) -> void:
	if hidden or pos.distance_squared_to(Sfx.listener) > 200.0:
		return
	var r := randf() / dt
	if r < 0.0025 * (3.0 if park.director.weather in ["rain", "snow"] else 1.0):
		Sfx.at("sneeze", pos, 0.6)
	elif tired > 75.0 and r < 0.05:
		Sfx.at(["sigh", "yawn"].pick_random(), pos, 0.5)
	elif fam and r < 0.004:
		Sfx.at("baby", pos, 0.4)
	elif happy > 70.0 and state == WALK and r < 0.012:
		Sfx.at(["giggle", "giggle", "kidslaugh"].pick_random(), pos, 0.45)


func _go(p: Vector3, dt: float, f := 1.0) -> bool:
	var d := Vector2(p.x - pos.x, p.z - pos.z)
	var l := d.length()
	var s := pace * f * dt * (0.72 if tired > 85.0 and not is_player and state == WALK else 1.0)
	if not is_player:              # was beim letzten Halt übrig war, geht jetzt nicht verloren
		s += over
		over = 0.0
	pos.y = lerpf(pos.y, p.y, minf(1.0, s / maxf(l, 0.05)))
	if l <= s or l < 0.02:
		pos.x = p.x
		pos.z = p.z
		if l > 0.02 and not is_player:
			over = minf(s - l, 0.7)
		return true
	d /= l
	if not near:
		vel = d * minf(pace * f, (l - s) / crowd.beat)
	pos.x += d.x * s
	pos.z += d.y * s
	yaw = lerp_angle(yaw, atan2(d.x, d.y), minf(1.0, dt * 9.0))
	return false


func _spot(c: Vector2i) -> Vector3:
	var p := Park.pos_of(c)
	if park.street.has(c):
		# um Bank oder Laterne einen Bogen machen
		var z: Vector3 = (park.street[c] as Building).basis.z.normalized()
		var o := Vector3(off.x, 0, off.y)
		o += z * (maxf(0.0, 0.12 - o.dot(z)) + 0.06)
		return p + o
	return Vector3(p.x + off.x, 0, p.z + off.y)


func _grid_walk(dt: float) -> void:
	if not _go(target, dt, _quick * 1.3 if state == LEAVE else 1.45 * _quick if fam and fam.lead != self and not fam.close(self) else _quick):
		return
	if fam and state == WALK and goal == null and spot.is_empty() and held != "trash" and toilet < 88.0:
		if fam.lead == self:
			if not fam.ready(dt):
				pose = 9 if fam.wait_t > 6.0 and int(fam.wait_t) % 9 < 3 else 0
				return
		elif fam.lead.state != LEAVE:
			var n := fam.behind(self)
			if n == cell:
				pose = 9 if fam.lead.state == RIDE and int(age + phase * 9.0) % 8 < 3 else 0
			else:
				_to(n)
			return
	# Kachel erreicht
	if not park.is_path(cell):
		_rescue()
		return
	var b := park.beauty[Park.ix(cell)]
	if b > 0.0:
		feel(minf(b, 14.0) * 0.022)
		if b > 5.0:
			keep("pretty", 0.012)
	if fam and fam.lead == self:
		feel(0.05)
	if park.litter.has(cell):
		for l: Dictionary in park.litter[cell].slice(0, 2):
			feel(-0.35 if l.kind in Park.WIND else -1.2)
		if randf() < 0.12:
			show("trash")
			miss("dirty")
	elif park.director._clean > 93.0 and randf() < 0.03:
		keep("clean", 0.3)
	if inspector:
		crowd.inspect(self)
	if held == "trash" and spot.is_empty() and state != LEAVE:
		carry -= 1
		if carry % 2 == 0:
			spot = park.find_bin(cell)
		if spot.is_empty() and carry <= 0:
			_throw_down()
	if state == LEAVE:
		if cell in Park.GATE_CELLS:
			_walk_home()
			return
		_to(park.step_toward(cell, Park.GATE_CELLS[0 if off.x < 0 else 1]))
		return
	if not spot.is_empty():
		if not is_instance_valid(spot.b):
			spot = {}
		elif cell == spot.cell:
			state = SPOT
			step = 0
			t = 0.0
			return
		else:
			var n1 := park.step_toward(cell, spot.cell)
			if n1 != cell:
				_to(n1)
				return
			spot = {}
	if fam and fam.lost and fam.lead == self and state == WALK:
		_search()
		return
	if (age > stay * 0.85 or tired > 88.0 and age > 60.0) and happy > 40.0 and nights < 2 and state == WALK and not goal is Hotel and not inspector:
		var h := _find_hotel()
		if h:
			goal = h
			age = maxf(age, stay * 0.5)
	if (age > stay or happy < 12.0 or money < 3) and state == WALK and (fam == null or fam.lead == self):
		state = LEAVE
		goal = null
		spot = {}
		t = 0.0
		if inspector:
			crowd.inspector_done(self)
		show("heart" if happy > 60.0 else "sad" if happy < 30.0 else "hand", 4.0)
		if fam:
			fam.go_home()
		_to(park.step_toward(cell, Park.GATE_CELLS[0]))
		return
	if goal != null:
		if not goal.is_open() or (goal is Ride and (goal as Ride).queue_full()):
			goal = null
		elif cell == goal.gate():
			_arrive_at_goal()
			return
		else:
			var n := park.step_toward(cell, goal.gate())
			if n == cell:
				goal = null
			else:
				_to(n)
				return
	# müde Beine suchen zuerst eine Bank
	if tired > 62.0 and toilet < 70.0 and not inspector and spot.is_empty() and int(age) != _bench_look:
		_bench_look = int(age)
		var bench := _find_bench()
		if not bench.is_empty():
			spot = bench
			goal = null
			target = pos
			return
		if randf() < 0.12:
			show("sleepy")
			miss("tired")
	think_t -= 1.0
	if think_t <= 0.0:
		think_t = randf_range(1.0, 4.0)
		if randf() < 0.3 and toilet < 62.0 and not inspector and not ride_next:
			spot = _find_spot()
			if not spot.is_empty():
				goal = null
				target = pos
				return
		_choose()
		if goal != null:
			target = pos
			return
	_wander()


## Die Eltern suchen. Nach einer Weile finden sie das Kind auch allein.
func _search() -> void:
	if icon_t <= 0.0:
		show("search", 3.0)
	var k := fam.lost
	if fam.stage == "home" and pos.distance_to(k.pos) < 7.0 or fam.stage == "cry" and fam.lost_t > 100.0:
		var n := park.step_toward(cell, k.cell)
		if n != cell:
			_to(n)
			return
	_wander()


func _to(n: Vector2i) -> void:
	if fam and state != LOST:
		var d := n - cell
		cell = n
		fam.turn(self, d)
		cell -= d
	prev = cell
	cell = n
	target = _spot(n)


func _wander() -> void:
	var opts: Array[Vector2i] = []
	for d in Park.DIRS:
		var q := cell + d
		if q != prev and park.is_path(q):
			opts.push_back(q)
	if opts.is_empty():
		if park.is_path(prev):
			_to(prev)
		return
	# gern geradeaus
	var ahead := cell + (cell - prev)
	if ahead in opts and randf() < 0.6:
		_to(ahead)
	else:
		_to(opts.pick_random())


func _rescue() -> void:
	# Weg unter den Füßen verschwunden: zum nächsten laufen
	for r in range(1, 40):
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				if maxi(absi(x), absi(y)) == r and park.is_path(cell + Vector2i(x, y)):
					_to(cell + Vector2i(x, y))
					return


func _back_to_path() -> void:
	state = LEAVE if age > stay and fam == null else WALK
	if ride:
		cell = ride.gate()
	prev = cell
	target = _spot(cell)
	goal = null
	ride = null


func leave_queue() -> void:
	if ride:
		ride.queue.erase(self)
	_back_to_path()


func _choose() -> void:
	var toilet_ := toilet
	var thirst_ := thirst
	var hunger_ := hunger
	var rain := park.director.weather == "rain"
	var want := ""
	thirst_ -= coming("thirst")
	hunger_ -= coming("hunger")
	if fam:
		fam.share()
		toilet_ = fam.need("toilet")
		thirst_ = fam.need("thirst")
		hunger_ = fam.need("hunger")
	elif toilet > 62.0 and not stubborn:
		stubborn = randf() < 0.05 * park.director.level()
	if toilet_ > 62.0 and not stubborn:
		want = "toilet"
	elif rain and not umbrella and randf() < 0.6:
		want = "rain"
	elif thirst_ > 58.0:
		want = "thirst"
	elif hunger_ > 58.0:
		want = "hunger"
	if want != "":
		var s := _find_shop(want)
		if s:
			goal = s
			return
		if want != "rain" and not _unsure and randf() < 0.35:
			show({"toilet": "toilet", "thirst": "drink", "hunger": "burger"}[want])
			miss(want)
	# Extras: Karte, Taschengeld, Andenken, Spielbuden, Naschen
	# nach Naschen, Spielen oder Ausruhen zieht es alle zuerst auf eine Bahn
	var extra := ""
	if ride_next:
		pass
	elif not knows_map and age < 90.0 and randf() < 0.4:
		extra = "info"
	elif money < 16 and randf() < 0.5:
		extra = "cash"
	elif money > 22 and randf() < 0.16:
		extra = "treat"
	elif money > 14 and randf() < 0.17:
		extra = "game"
	elif money > 12 and hunger > 28.0 and randf() < 0.14:
		extra = "hunger"
	if extra != "":
		var s2 := _find_shop(extra)
		if s2:
			goal = s2
			ride_next = true
			return
	var l := park.director.level()
	var best: Building = null
	var bs := -14.0
	var later := false
	for b in park.buildings:
		if not b is Ride or not b.is_open():
			continue
		var r := b as Ride
		# mit dem Band kostet keine Fahrt etwas
		var cost := 0 if ticket == "band" else r.price
		if r.queue_full() or cost > money:
			continue
		var g := r.gate()
		var m := park.dist_soon(g)
		if m.is_empty():
			later = true
			continue
		var d := m[Park.ix(cell)]
		if d < 0:
			continue
		var fair := fair_price(r) / (1.0 + 0.3 * (l - 1.0))
		if cost > fair * 1.7:
			if randf() < 0.12:
				show("money")
				miss("price")
			continue
		# Wurzel: Mega-Bahnen ziehen mehr, aber die anderen bleiben nicht leer
		# Die erste Bahn darf überall stehen, so verteilen sich alle. Danach bleibt man lieber in der Gegend.
		var far := d * (0.5 if knows_map else 0.7) + maxf(0.0, d - 18.0) * 0.5
		var sc := sqrt(r.joy()) * 7.0 * (1.0 - 0.5 * absf(brave - r.thrill)) - (d * 0.05 if ridden.is_empty() else far) - r.queue.size() * 2.4
		sc -= (cost - fair) * (2.0 if cost > 0 else 1.0) + int(ridden.get(r.get_instance_id(), 0)) * 18.0 * l
		if fam and fam.fav == r.id and not fam.rode.has(r.id):
			sc += 40.0
		if r is StageRide:
			sc += 14.0     # hinsetzen und zuschauen tut gut
		if r.rider_count() > 0 and r.state == Ride.LOAD:
			sc += 6.0
		elif r.queue.is_empty() and r.rider_count() == 0:
			sc += 5.0
		# jeder hat andere Vorlieben, so kommen alle Bahnen mal dran
		sc += randf_range(-28, 28)
		if sc > bs:
			bs = sc
			best = r
	goal = best
	ride_next = false
	if later:
		think_t = 0.0
	if best == null and not later and randf() < 0.05 * l:
		show("sleepy")
		miss("bored")
		feel(-1.5 * l)


static func fair_price(r: Ride) -> float:
	# Für Super- und Mega-Fahrten zahlen alle gern deutlich mehr
	return price_for(r.joy(), r.level)


static func price_for(joy: float, l: int) -> float:
	return 3.0 + joy * 0.2 * [1.0, 1.2, 1.45][l - 1]


## Sucht die beste Bude für einen Wunsch: nah, beliebt, nicht schon dreimal dasselbe.
var _unsure := false               ## noch nicht alle Wege gerechnet, also nicht meckern

func _find_shop(need: String) -> Building:
	_unsure = false
	var best: Building = null
	var bs := -60.0
	var l := park.director.level()
	for b in park.buildings:
		if not b is Shop or b.def.need != need or b.price > money or not b.is_open():
			continue
		if need == "treat" and bought.has(b.id):
			continue
		if b.def.cat != "game" and (b as Shop).line.size() >= Shop.LINE.size():      # dort steht schon alles voll
			continue
		if need == "rain" and umbrella:
			continue
		if b.price > float(b.def.price) * (1.7 + 0.8 * (b.level - 1) + Themes.bonus(b) * 2.0 + (0.4 if park.research.has("recipe") else 0.0)) * park.director.fx("shop") / (1.0 + 0.25 * (l - 1.0)) + 1.0:
			miss("price")
			continue
		var m := park.dist_soon(b.gate())
		if m.is_empty():
			_unsure = true
			continue
		var d := m[Park.ix(cell)]
		if d < 0:
			continue
		var sc := -d * (0.6 if knows_map else 1.0) + randf_range(0, 12) + (b as Shop).hot() * 6.0 - int(eaten.get(b.id, 0)) * 9.0 - (b as Shop).line.size() * 3.0
		if b.id == fav:
			sc += 9.0
		if sc > bs:
			bs = sc
			best = b
	return best


func _arrive_at_goal() -> void:
	if fam and fam.lead == self:
		fam.all_to(goal)
	if goal is Ride:
		ride = goal as Ride
		ride.queue.push_back(self)
		state = QUEUE
		t = 0.0
		_in_slot = false
	elif goal is Hotel:
		if not (goal as Hotel).has_room() or goal.price > money:
			goal = null
			stay = age + 5.0
			return
		state = SLEEP
		step = 0
		t = 0.0
	else:
		var s := goal as Shop
		t = 0.0
		step = 0
		if s.def.cat == "game":
			place = s.stands.find(null)
			if place < 0:
				goal = null
				return
			s.stands[place] = self
			state = PLAY
		elif s.line.size() >= Shop.LINE.size():
			goal = null
			feel(-1.0, "clock")
		else:
			s.line.push_back(self)
			state = LINE


# --- Kasse --------------------------------------------------------------------------------

func _at_desk(dt: float) -> void:
	var line: Array = park.desk.lines[place]
	var i := line.find(self)
	if i < 0:
		_go_away()
		return
	_in_slot = _go(park.desk.slot(place, i), dt, 1.2)
	pose = 0 if _in_slot else 1
	if _in_slot:
		var look := Desk.side(place) * PI * 0.5 if i == 0 else PI
		yaw = lerp_angle(yaw, look, minf(1.0, dt * 5.0))
	t += dt
	if t > 14.0:
		happy = maxf(20.0, happy - dt * 0.15 * park.director.level())
	if t > 75.0 and i > 3 and randf() < dt * 0.02 * park.director.level():
		park.desk.leave(self)
		miss("line")
		show("clock", 3.0)
		_go_away()


## Steht ordentlich in der Schlange, nicht mehr weit vom Schalter.
func in_place() -> bool:
	return state == TICKET and t > 0.6


## Karte bezahlt: durchs Drehkreuz in den Park.
func admitted(id: String, paid: float, lane: int, i: int) -> void:
	park.desk.leave(self)
	ticket = id
	money = maxi(0, money - int(round(paid)))
	var s := Desk.side(lane)
	off.x = absf(off.x) * s
	cell = Park.GATE_CELLS[1 if s > 0.0 else 0]
	way = [Vector3(s * 1.4, 0, 42.9 + i * 0.1), Vector3(s * 1.35, 0, 41.2), Vector3(s + off.x, 0, 39.0)]
	state = ARRIVE
	place = lane
	show("star" if id == "band" else "ticket", 1.8)
	park.desk.spin(lane)
	if paid < park.desk.fair() * 0.7:
		happy = minf(100.0, happy + 6.0)
		keep("cheap", 0.9)


func _enter() -> void:
	state = WALK
	park.director.came()
	place = -1
	prev = cell
	target = pos
	age = 0.0
	if ticket == "":
		# mit dem Luftschiff gelandet: die Karte gibt es gleich am Mast
		var d := park.desk.choose(self, [])
		ticket = d.id if d.id != "" else "day"
		money = maxi(0, money - int(d.cost))
		if d.cost > 0:
			park.desk.sell(ticket, d.cost)
		show("ticket", 1.6)


## Kein Gehweg: ratlos umherlaufen, sauer werden und schließlich wieder heimfahren.
func _search_way() -> void:
	if park.outside.finds(came):
		astray = false
		show("idea", 2.4)
		way.assign(park.outside.way_from(pos))
		return
	if at_door():
		return
	feel(-9.0, "question")
	icon_t = randf_range(2.6, 4.2)
	if way.is_empty():
		show("sad", 5.0)
		park.director.note("extra", "astray")
		saw["-lost"] = 3.0
		state = LEAVE
		t = 0.0
		exit_by = came
		way.assign(park.outside.home_way(came, Vector2(off.x, -99.0)))


## Noch im Bau unterwegs? Dann gibt es nichts zu suchen.
func at_door() -> bool:
	return park.outside.site_at(Outside.field(pos)) != null


func turn_away() -> void:
	park.desk.leave(self)
	show("money", 4.0)
	happy = 20.0
	saw["-price"] = 3.0
	_go_away()


func _go_away() -> void:
	state = LEAVE
	place = -1
	t = 0.0
	exit_by = _way_out()
	if fam:
		fam.exit_by = exit_by
	way = park.world.home_way(exit_by, off)


## Schon drin? Leute vor der Kasse zählen nicht als Besucher.
func inside() -> bool:
	return ticket != "" or is_player


func at_slot() -> bool:
	if state == TICKET:
		return _in_slot
	return state == QUEUE and (_in_slot or t > 2.0)


func board(r: Ride, i: int) -> void:
	if ticket != "band":
		money -= r.price
	ride = r
	seat = i
	from = pos
	t = 0.0
	state = BOARD
	goal = null


func unboard(r: Ride) -> void:
	from = pos
	t = 0.0
	ride = r
	state = LAND
	target = _spot(r.gate())


func _after_ride() -> void:
	state = WALK
	target = pos
	if ride == null:
		return
	var k := ride.get_instance_id()
	ridden[k] = int(ridden.get(k, 0)) + 1
	if fam:
		fam.rode[ride.id] = float(fam.rode.get(ride.id, 0.0)) * 0.5 + ride.joy()
	var match_ := 1.0 - 0.6 * absf(brave - ride.thrill)
	var fun := ride.joy() * 0.24 * match_ / (0.6 + 0.4 * int(ridden[k]) * park.director.level())
	feel(fun)
	keep("ride:" + ride.id, fun * 0.09)
	think_t = randf_range(0.0, 2.0)
	dizzy += ride.thrill * (0.8 if Ride.wild else 0.55) + (0.25 if ride.whirls or ride.def.get("group", "") == "spin" else 0.0)
	var shaky := 1.0
	var weak := false
	if ride is Coaster and (ride as Coaster).track:
		var tr := (ride as Coaster).track
		shaky += 0.35 * tr.spots.filter(func(e: Array) -> bool: return e[1] == "rough").size()
		weak = tr.fun < 34.0
	if randf() < queasy(ride.thrill) * minf(shaky, 2.5) * (1.5 if Ride.wild else 1.0):
		_throw_up()
	elif weak and randf() < 0.6:
		show("sleepy")                  # langweilige Strecke
		park.director.note("extra", "bored")
	elif toilet > 66.0 and ride.thrill > 0.4 and randf() < 0.14 and not inspector:
		_wet_pants()                    # vor Lachen und Kribbeln
	elif randf() < 0.55:
		state = CHEER
		t = randf_range(0.8, 1.8)
		show("heart" if match_ > 0.75 else "smile")
	ride = null


## Wie leicht wird einem nach dieser Fahrt schlecht? Voller Bauch und Drehwurm zählen, dazu die Fahrt.
func queasy(thrill: float) -> float:
	var wild := smoothstep(0.2, 0.9, thrill)
	return clampf((wild * (0.09 + ate / 46.0) + maxf(0.0, dizzy - 0.6) * (0.3 + 0.5 * wild)) * float({"easy": 0.6, "hard": 1.3}.get(Game.difficulty, 1.0)), 0.0, 0.8)


## Welche Größe? Kinder und kleiner Hunger nehmen klein, ein Bärenhunger nimmt groß.
func _portion(s: Shop) -> int:
	if not s.def.need in ["hunger", "thirst"]:
		return 1
	var want: float = get(s.def.need)
	if money >= int(s.price * 2.6) and want > 66.0 and randf() < 0.5:
		return 2
	if money < s.price * 1.4 or want < 42.0 or scale < 0.95 and randf() < 0.45:
		return 0
	return 1


## Was kostet ihn die Portion?
func bill(s: Shop) -> int:
	return int(round(s.price * float(Catalog.MENU[s.id][order][1]))) if s.def.need in ["hunger", "thirst"] else s.price


## Zahlen und Wirkung. Danach geht es weiter.
func _buy() -> void:
	var s := goal as Shop
	_leave_shop()
	if s == null or not is_instance_valid(s):
		return
	var cost := bill(s)
	if cost > money:
		feel(-3.0, "money")
		return
	money -= cost
	s.served(cost)
	park.director.sold(s.id)
	apply_shop(s)


## Schlange, Kabine, Stand oder Bett freigeben und zurück auf den Weg.
func _leave_shop() -> void:
	release()
	hidden = false
	state = LEAVE if age > stay and not is_player and fam == null else WALK
	if not is_player:
		target = _spot(cell)


## Mädchen und Frauen tragen lange Haare oder Zöpfe, Jungen und Männer kurze Haare oder Kappe.
func girl() -> bool:
	return hair_type in [1, 2, 5] or hair_type == 4 and phase < 0.5


## Tür links ist für Mädchen, rechts für Jungen.
func cabin() -> int:
	return 0 if girl() else 1


func release() -> void:
	if goal != null and is_instance_valid(goal):
		if goal is Shop:
			var s := goal as Shop
			s.line.erase(self)
			for i in s.stands.size():
				if s.stands[i] == self:
					s.stands[i] = null
			for i in 2:
				if s.cabins[i] == self:
					s.cabins[i] = null
					s.door(i, false)
		elif goal is Hotel:
			(goal as Hotel).sleepers.erase(self)
	goal = null
	place = -1


func _drop_goal() -> void:
	release()
	if not spot.is_empty() and is_instance_valid(spot.b) and spot.b.has_meta("sit"):
		var m: Dictionary = spot.b.get_meta("sit")
		for k: int in m.keys():
			if m[k] == self:
				m.erase(k)
	spot = {}


## Die Bude macht zu, während man noch ansteht.
func sent_away() -> void:
	if state in [LINE, SERVE, PLAY]:
		_leave_shop()
		feel(-3.0, "sad")


func _face(b: Building, dt: float) -> void:
	yaw = lerp_angle(yaw, b.rotation.y + PI, minf(1.0, dt * 8.0))


func hand_pos() -> Vector3:
	return pos + Vector3(sin(yaw) * 0.42 + cos(yaw) * 0.26, 0.62, cos(yaw) * 0.42 - sin(yaw) * 0.26) * scale


func _line(dt: float) -> void:
	var s := goal as Shop
	if s == null or not s.is_open():
		sent_away()
		return
	var i := s.line.find(self)
	if i < 0:
		_leave_shop()
		return
	var there := _go(s.line_pos(i), dt, 1.2)
	var must := s.id == "toilet" and toilet > 78.0
	pose = (11 if must else 0) if there else (12 if must else 1)
	if must and there and i == 0 and randf() < dt * 0.5:
		Sfx.at("knock", s.global_position, 0.6)
	if there:
		_face(s, dt)
	t += dt
	if t > 50.0:
		sent_away()
		return
	if s.id == "toilet" and there:
		# wer auf die andere Tür wartet, lässt einen vor
		var c := cabin()
		if s.cabins[c] == null and s.door_state(c) == 0.0 and not s.line.slice(0, i).any(func(g: Guest) -> bool: return g.cabin() == c):
			s.line.erase(self)
			s.cabins[c] = self
			place = c
			state = INSIDE
			step = 0
			t = 0.0
	elif i == 0 and there and s.id != "toilet":
		state = SERVE
		step = 0
		t = 0.0


## An der Theke: Geld hinlegen, warten, Ware nehmen.
func _serve(dt: float) -> void:
	var s := goal as Shop
	if s == null or not s.is_open():
		sent_away()
		return
	_go(s.line_pos(0), dt)
	_face(s, dt)
	t += dt * (1.0 + 0.5 * (s.level - 1))
	match step:
		0:
			pose = 10
			if t > 0.45:
				step = 1
				order = _portion(s)
				if s.def.need == "cash":
					crowd.toss("coin", s.counter(), hand_pos(), 0.5, 0.5)
				elif s.price > 0:
					crowd.toss("coin", hand_pos(), s.counter(), 0.45, 0.4)
					Sfx.at("coin", pos, 0.35)
					crowd.price_tag(s.counter() + Vector3.UP * 0.9, bill(s))
		1:
			pose = 0
			if t > 0.95:
				step = 2
				s._bounce = 1.0
				if s.def.get("group", "") == "drink":
					Sfx.at("pour", s.global_position, 0.6)
				elif s.def.need == "treat":
					Sfx.at("paper", s.global_position, 0.6)
				if RideSounds.SHOP.has(s.id):
					Sfx.at(RideSounds.SHOP[s.id], s.global_position, 0.5)
				var th := thing_of(s)
				if th != "":
					crowd.toss(th, s.counter(), hand_pos(), 0.45, 0.45)
		2:
			pose = 10
			if t > 1.45:
				_buy()


## Was reicht einem diese Bude über die Theke?
func thing_of(s: Shop) -> String:
	if s.def.need in ["hunger", "thirst"]:
		return Catalog.MENU[s.id][order][4]
	if s.def.held != "":
		return s.def.held
	return {"info": "map"}.get(s.id, "")


## Klo: Tür auf, hinein, Tür zu, Spülung, wieder heraus.
func _inside(dt: float) -> void:
	var s := goal as Shop
	if s == null:
		hidden = false
		_leave_shop()
		return
	t += dt
	match step:
		0:
			pose = 12
			s.door(place, true)
			if _go(s.cabin_pos(place, 1.25), dt, 1.3) and s.door_state(place) > 0.8:
				step = 1
		1:
			pose = 1
			if _go(s.cabin_pos(place, 0.34), dt):
				step = 2
				t = 0.0
				s.door(place, false)
		2:
			pose = 0
			yaw = lerp_angle(yaw, s.rotation.y, minf(1.0, dt * 7.0))
			hidden = s.door_state(place) < 0.05
			if t > 2.4:
				step = 3
				Sfx.at("flush", s.global_position, 0.8)
				s._bounce = 1.0
				t = 0.0
		3:
			if t > 0.35 and t < 0.6:
				Sfx.at("tap", s.global_position, 0.45)
			if t > 1.5:
				s.door(place, true)
				hidden = false
			if s.door_state(place) > 0.8 and _go(s.cabin_pos(place, 1.45), dt):
				stubborn = false
				var b := s
				_buy()
				if b.dirt > 10.0:
					feel(-3.0, "sick")
			pose = 1 if s.door_state(place) > 0.8 else 0


## Spielbude: dreimal werfen, dann jubeln oder schmollen.
func _playing(dt: float) -> void:
	var s := goal as Shop
	if s == null or place < 0:
		_leave_shop()
		return
	if step == 0:
		pose = 1
		if _go(s.stand_pos(place), dt, 1.2):
			step = 1
			t = 0.0
			if s.price > 0:
				crowd.toss("coin", hand_pos(), s.counter() + Vector3.UP * 0.2, 0.45, 0.4)
				crowd.price_tag(s.global_position + Vector3.UP * 2.4, s.price)
		return
	_face(s, dt)
	t += dt
	var k := fmod(t, 1.25)
	var strong := s.id == "game_strong"
	pose = 5 if strong and k > 0.4 else (10 if k > 0.55 and k < 1.0 else 0)
	var long := 9.0 if s.id == "game_race" else 4.1
	if step < (8 if long > 5.0 else 4) and t > step * 1.25 - 0.45:
		step += 1
		var goalp := s.global_transform * Vector3(s.spots()[place].x * 0.7 + randf_range(-0.35, 0.35), randf_range(0.7, 1.5), -0.6)
		match s.id:
			"game_cans": crowd.toss("ball", hand_pos(), goalp, 0.4, 0.35)
			"game_ducks": crowd.toss("ball", hand_pos(), goalp + Vector3.DOWN * 0.4, 0.5, 0.5)
			"game_race", "game_rings": crowd.toss("ball", hand_pos(), goalp, 0.4, 0.2)
		Sfx.at({"game_cans": "cancrash", "game_ducks": "splash", "game_race": "gallop", "game_rings": "clank", "game_claw": "key"}.get(s.id, "hammer"), pos, 0.35)
		s._bounce = 0.5
	if t > long:
		var stood := s.global_transform * Vector3(0, 1.3, 0.2)
		var before := plush
		_buy()
		if icon == "party" and icon_t > 0.0:
			if not before and plush:
				crowd.toss("plush", stood, hand_pos(), 0.5, 0.7)
			state = CHEER
			dance = 4
			t = 1.8
			Fx.burst(park, pos + Vector3.UP * 1.5, "stars", 0.6)
		else:
			show("sad", 1.6)


const SEATS := {"bench": 2, "picnic": 2, "lounger": 1, "swingseat": 2}

## Nächster freier Sitzplatz, höchstens 14 Kacheln weit.
func _find_bench() -> Dictionary:
	var best := {}
	var bd := 15
	for b in park.benches:
		var m: Dictionary = b.get_meta("sit", {})
		if m.size() >= int(SEATS[b.id]):
			continue
		var d := absi(b.origin.x - cell.x) + absi(b.origin.y - cell.y)
		if d < bd:
			var q := park.path_beside(b, cell)
			if q.x > -900:
				bd = d
				best = {"b": b, "cell": q, "kind": "sit"}
	return best


const LOOK := ["dino", "snowman", "gnome", "hedge", "rainbow", "mushroom", "mill"]

## Bank, Brunnen, Musikbox oder etwas Schönes zum Fotografieren in der Nähe.
func _find_spot() -> Dictionary:
	var c := cell + Vector2i(randi_range(-2, 2), randi_range(-2, 2))
	for y in range(-3, 4):
		for x in range(-3, 4):
			var b := park.thing_at(c + Vector2i(x, y))
			if b == null or b.def.cat != "deco":
				continue
			var kind := ""
			match b.id:
				"bench", "picnic", "lounger", "swingseat":
					var m: Dictionary = b.get_meta("sit", {})
					if m.size() < int(SEATS[b.id]) and (tired > 30.0 or held != ""):
						kind = "sit"
				"fountain", "pond":
					if money > 8:
						kind = "wish"
				"drinkwell":
					if thirst > 30.0:
						kind = "sip"
				"speaker", "piano", "spray", "trampoline": kind = "dance"
				_:
					if b.id in LOOK:
						kind = "photo"
			if kind == "" or randf() < 0.5:
				continue
			var q := park.path_beside(b, cell)
			if q.x > -900:
				return {"b": b, "cell": q, "kind": kind}
	return {}


func _at_spot(dt: float) -> void:
	if spot.is_empty() or not is_instance_valid(spot.b):
		_drop_goal()
		state = WALK
		target = _spot(cell)
		return
	var b: Building = spot.b
	var here := Park.pos_of(cell)
	var there := Vector3(clampf(here.x, b.position.x - b.size.x, b.position.x + b.size.x), 0, clampf(here.z, b.position.z - b.size.y, b.position.z + b.size.y))
	var face := atan2(b.position.x - pos.x, b.position.z - pos.z)
	t += dt
	match spot.kind:
		"trash":
			if step == 0:
				pose = 1
				if _go(there.lerp(here, 0.25), dt):
					step = 1
					t = 0.0
			else:
				yaw = lerp_angle(yaw, face, minf(1.0, dt * 9.0))
				pose = 10
				if step == 1 and t > 0.5:
					step = 2
					held = ""
					crowd.toss("trash", hand_pos(), park.bin_mouth(b, pos), 0.42, 0.12, true)
				if step == 2 and t > 0.95:
					step = 3
					park.feed_bin(b)
					Sfx.at("bin", b.position, 0.4)
					feel(1.0)
				if t > 1.3:
					_end_spot()
		"sit":
			if step == 0:
				pose = 1
				if _go(there.lerp(here, 0.3), dt):
					if not b.has_meta("sit"):
						b.set_meta("sit", {})
					var m: Dictionary = b.get_meta("sit")
					place = 0 if not m.has(0) else 1
					if m.has(place) or place >= int(SEATS[b.id]):
						_end_spot()
						return
					m[place] = self
					step = 1
					t = 0.0
					from = pos
			elif step == 1:
				var seat_at := Guest.seat_on(b, place)
				var k := minf(1.0, t / 0.4)
				pos = from.lerp(seat_at, k) + Vector3.UP * sin(k * PI) * 0.25
				yaw = lerp_angle(yaw, b.rotation.y + (PI if b.id == "picnic" else 0.0), k)
				pose = 2
				feel(dt * 0.9)
				age -= dt * 0.5
				keep("rest", dt * 0.012)
				tired = maxf(0.0, tired - dt * (7.0 if b.id == "lounger" else 5.0))
				if tired > 45.0 and icon_t <= 0.0 and randf() < dt * 0.3:
					show("sleepy", 1.8)
				if t > 6.0 + phase * 6.0 and tired < 18.0 or t > 24.0:
					(b.get_meta("sit") as Dictionary).erase(place)
					pos.y = 0.0
					_end_spot()
		"wish":
			if step == 0:
				pose = 1
				if _go(there.lerp(here, 0.3), dt):
					step = 1
					t = 0.0
			else:
				yaw = lerp_angle(yaw, face, minf(1.0, dt * 9.0))
				pose = 10 if t < 0.9 else 0
				if step == 1 and t > 0.5:
					step = 2
					money -= 1
					crowd.toss("coin", hand_pos(), b.position + Vector3.UP * 0.5, 0.6, 0.9)
				if step == 2 and t > 1.15:
					step = 3
					Fx.burst(park, b.position + Vector3.UP * 0.5, "splash", 0.35)
					feel(5.0, "star")
				if t > 2.0:
					_end_spot()
		"sip":
			if step == 0:
				pose = 1
				if _go(there.lerp(here, 0.35), dt):
					step = 1
					t = 0.0
			else:
				yaw = lerp_angle(yaw, face, minf(1.0, dt * 9.0))
				pose = 5
				if step == 1 and t > 0.7:
					step = 2
					Sfx.at("tap", b.position, 0.5)
					thirst = maxf(0.0, thirst - 45.0)
					toilet = minf(100.0, toilet + 6.0)
					feel(2.0, "drink")
				if t > 1.8:
					_end_spot()
		"dance":
			yaw = lerp_angle(yaw, face, minf(1.0, dt * 6.0))
			pose = 8
			feel(dt * 1.2)
			if t > 4.0 + phase * 3.0:
				_end_spot()
		"photo":
			yaw = lerp_angle(yaw, face, minf(1.0, dt * 9.0))
			pose = 14
			if step == 0:
				step = 1
				snack = held if held != "" and held != "camera" else snack
				if held == "":
					held = "camera"
			if step == 1 and t > 1.2:
				step = 2
				Fx.burst(park, hand_pos() + Vector3.UP * 0.3, "flash", 1.0)
				Sfx.at("camera", pos, 0.5)
				feel(4.0, "heart")
			if t > 2.2:
				if held == "camera":
					held = ""
				_end_spot()


## Wo sitzt man? Auf Wegen steht die Bank am Rand der Kachel.
static func seat_on(b: Building, i: int) -> Vector3:
	var side := -0.38 if i == 0 else 0.38
	var p := Vector3(side, 0.12, 0.12)
	match b.id:
		"picnic": p = Vector3(side, 0.08, 0.72)
		"lounger": p = Vector3(0.0, 0.1, 0.1)
		"swingseat": p = Vector3(side * 0.9, 0.2, 0.05)
	return b.transform * p


func _end_spot() -> void:
	spot = {}
	place = -1
	state = WALK
	target = _spot(cell)
	think_t = randf_range(1.0, 4.0)


func _find_hotel() -> Hotel:
	for b in park.buildings:
		if b is Hotel and (b as Hotel).has_room() and b.price <= money and park.dist(b.gate())[Park.ix(cell)] >= 0:
			if b.price <= float(b.def.price) * 1.8 and randf() < 0.5:
				return b as Hotel
	return null


func _sleeping(dt: float) -> void:
	var h := goal as Hotel
	if h == null:
		_leave_shop()
		return
	t += dt
	match step:
		0:
			pose = 1
			if _go(h.door_pos(false), dt):
				step = 1
				money -= h.price
				h.check_in(self)
				show("sleepy", 1.0)
		1:
			pose = 1
			if _go(h.door_pos(true), dt):
				hidden = true
				step = 2
				t = 0.0
		2:
			pose = 0
			if t > (3.0 if is_player else Hotel.NIGHT * (0.8 + phase * 0.5)):
				hidden = false
				step = 3
				yaw = h.rotation.y
				hunger = 45.0
				thirst = 35.0
				toilet = 20.0
				tired = 0.0
				stubborn = false
				sick = false
				feel(float(h.def.fun) * (1.0 + 0.3 * (h.level - 1)), "sun")
				if not is_player:
					age = 20.0
					nights += 1
					money += 60 + h.price
					ridden.clear()
					eaten.clear()
		3:
			pose = 4
			if t > 0.0 and _go(h.door_pos(false), dt, 0.7):
				_leave_shop()


## Wirkung einer Bude, gilt für Gäste und die eigene Figur.
func apply_shop(s: Shop) -> void:
	var d := s.def
	var boost := 1.0 + 0.45 * (s.level - 1)
	if park.research.has("recipe") and d.need in ["hunger", "thirst"]:
		boost += 0.3
		feel(3.0)
	match d.need:
		"hunger":
			eaten[s.id] = int(eaten.get(s.id, 0)) + 1
		"thirst":
			eaten[s.id] = int(eaten.get(s.id, 0)) + 1
		"toilet":
			toilet = 0.0
		"treat":
			bought[s.id] = true
			match s.id:
				"balloon":
					balloon = true
					balloon_col = SHIRTS.pick_random()
				"hat": hat = randi() % 3
				"shirt": shirt = Color.from_hsv(randf(), 0.55, 1.0)
				"paint": painted = true
				"plush": plush = true
		"rain": umbrella = true
		"sick":
			sick = false
			ate = 0.0
		"cash":
			money += 50
		"info":
			knows_map = true
			stay += 50.0
		"game":
			if randf() < float(d.win) + 0.12 * (s.level - 1):
				feel(10.0, "party")
				keep("game", 1.2)
				plush = plush or randf() < 0.4
	if d.need in ["hunger", "thirst"]:
		take_food(Catalog.MENU[s.id][order][4], portion_of(d, order, boost))
	var again := int(eaten.get(s.id, 1))
	if d.need in ["hunger", "treat"] and d.group == "food":
		keep("food:" + s.id, 0.35 * boost + (0.8 if s.id == fav else 0.0))
	feel(float(d.fun) * boost * minf(1.6, s.hot()) / (0.5 + 0.5 * again) + (6.0 if s.id == fav else 0.0), "heart" if randf() < 0.35 else "")


func _finish_snack() -> void:
	var th: String = {"cup": "cup", "fruit": "peel"}.get(held, "paper")
	var often: float = {"cup": 0.9, "fries": 0.95, "popcorn": 0.95, "burger": 0.85, "pizza": 0.75, "floss": 0.6, "ice": 0.6, "fruit": 0.5, "donut": 0.5, "pretzel": 0.4}.get(held, 0.5)
	held = ""
	if randf() < often * minf(1.3, park.director.level()) / _big:
		held = "trash"
		snack = th
		carry = randi_range(5, 12)
		if randf() < 0.22 * park.director.level() / _big:
			carry = 1


## Alles, was in einer Portion steckt. n: 0 klein, 1 mittel, 2 groß.
static func portion_of(d: Dictionary, n: int, boost := 1.0) -> Dictionary:
	var much: float = [0.65, 1.0, 1.7][n]
	if d.need == "thirst":
		return {"thirst": float(d.gain) * much * boost, "toilet": [8.0, 18.0, 36.0][n], "full": [8.0, 18.0, 45.0][n], "fun": [1.0, 2.0, 4.0][n]}
	return {"hunger": float(d.gain) * much * boost, "dry": float(d.dry) * much, "toilet": [4.0, 8.0, 14.0][n], "full": [28.0, 60.0, 115.0][n] * (0.35 if d.get("healthy", false) else 1.0), "fun": [1.0, 2.0, 4.0][n]}


## Kein Müllmonster weit und breit: Dann landet der Müll auf dem Weg.
func _throw_down() -> void:
	# Unter einer Kamera oder neben einem Wachi traut sich kaum jemand
	if randf() < 0.6 and park.cams.watched(pos):
		carry = 5
		return
	held = ""
	var p := pos + Vector3(randf_range(-0.35, 0.35), 0, randf_range(-0.35, 0.35))
	crowd.toss("trash", hand_pos(), p, 0.35, 0.15)
	var fx := park.director.fx("litter")
	if fx < 1.0 and randf() > fx:
		return
	park.add_litter(cell, Vector3(p.x, 0.0, p.z), snack if snack != "" else "paper")
	# Wo schon Müll liegt, fällt noch mehr hin
	if (park.litter.get(cell, []) as Array).size() >= 3 and randf() < 0.4:
		park.add_litter(cell, Vector3(p.x - 0.2, 0.0, p.z + 0.2), "cup")
	if fx > 1.0 and randf() < fx - 1.0:
		park.add_litter(cell, Vector3(p.x + 0.2, 0.0, p.z - 0.2), "paper")


## Was gerade in der Hand zu sehen ist.
func in_hand() -> String:
	if state in [RIDE, BOARD, LAND]:
		return ""
	if umbrella and park.director.weather == "rain":
		return "umbrella"
	if held != "":
		return held
	if knows_map and age < 100.0 and not is_player and int(age * 0.25 + phase * 9.0) % 4 == 0:
		return "map"
	return "plush" if plush else ""


## Wer mit dem Auto kam, fährt auch damit nach Hause.
func _way_out() -> String:
	if car > 0 and park.outside.sites.has(came):
		return came
	if fam and fam.exit_by != "" and (fam.exit_by == "ferry" or park.outside.sites.has(fam.exit_by)):
		return fam.exit_by
	return park.world.way_out(off.x)


func _walk_home() -> void:
	t = 0.0
	exit_by = _way_out()
	way = park.world.home_way(exit_by, off)
