class_name Director
extends Node
## Regie: Parktage, Wetter, Tagesziele, Ereignisse und die Schwierigkeit, die ab Tag 3 jeden Tag steigt.

signal weather_changed(kind: String)
signal day_over(report: Dictionary)
signal goal_changed
signal wish_changed

const DAY := 330.0
const EASY_DAYS := 2            ## so viele Tage bleibt es gemütlich
const STEP := {"easy": 0.06, "normal": 0.11, "hard": 0.18}

const MOST := {"easy": 0.9, "normal": 1.6, "hard": 2.4}

var park: Park
var day_no := 1
var t := 0.0
var weather := "sun"            ## sun, rain, heat, snow
var trend := ""
var goal := {}
var goal_done := false
var offers: Array = []             ## drei Vorschläge, aus denen man wählen darf
var medal := 0                     ## 0 bis 3: Bronze, Silber, Gold
var wish := ""                     ## offene Entscheidung, siehe Wishes
var buffs: Array = []              ## [{id, who, icon, fx, until}]
var _old_wishes: Array = []
var _fx := {}                      ## Zwischenspeicher, jede Sekunde neu
var _fx_t := 0.0
var _clean := 100.0
var plan: Array = []            ## [{at, kind, len}]
var today := {}
var debt := 0
var gifts := 0
var _weather_t := 0.0
var _cost_t := 60.0
var _rush := 0
var _rain: CPUParticles3D
var running := false
var hold := false                  ## Uhr steht, solange eine Szene der Geschichte läuft
var history: Array = []         ## je Tag {day, in, out, came, peak, mood, visits}, höchstens 14
var _curve_t := 0.0
const CURVE := 10.0             ## alle zehn Sekunden ein Punkt für die Tageskurve


func _ready() -> void:
	_rain = CPUParticles3D.new()
	var m := BoxMesh.new()
	m.size = Vector3(0.03, 0.7, 0.03)
	_rain.mesh = m
	_rain.amount = 420
	_rain.lifetime = 0.9
	_rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain.emission_box_extents = Vector3(24, 1, 24)
	_rain.direction = Vector3(0.12, -1, 0)
	_rain.spread = 2.0
	_rain.gravity = Vector3.ZERO
	_rain.initial_velocity_min = 24.0
	_rain.initial_velocity_max = 28.0
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.8, 0.92, 1.0, 0.55)
	_rain.material_override = mat
	_rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rain.emitting = false
	_rain.local_coords = false
	add_child(_rain)


## Wie schwer es gerade ist: 1.0 = gemütlich, danach ohne Obergrenze.
func level() -> float:
	if Game.free_mode():
		return 1.0
	if Game.mode == "tour":
		return 1.15
	# steigt am Anfang spürbar und nähert sich dann einer Grenze: Ein Riesenpark braucht viele Tage und muss trotzdem machbar bleiben
	var most: float = MOST[Game.difficulty]
	return 1.0 + most * (1.0 - exp(-maxf(0.0, day_no - EASY_DAYS) * float(STEP[Game.difficulty]) / most))


func begin() -> void:
	Sfx.raining = false
	running = true
	if trend == "":
		_new_day()


# --- Tag ------------------------------------------------------------------------

func _new_day() -> void:
	park.parade.new_day()
	t = 0.0
	goal_done = false
	today = {"earn": Game.earned, "costs": 0, "visits": _visits(), "sold": {}, "mood": 0.0, "n": 0, "in": {}, "out": {}, "wish": {}, "came": 0, "peak": 0, "curve": []}
	_curve_t = 0.0
	for b in park.buildings:
		b.visits0 = b.visits
		b.income0 = b.income
	park.desk.today = {}
	park.rank.new_day()
	if Game.mode == "tour":             # auf der Weltreise zählt nur die eine Aufgabe
		trend = "ice"
		goal = {}
		offers = []
		plan.clear()
		goal_changed.emit()
		return
	var shops := Catalog.ids("shop").filter(func(k: String) -> bool: return Game.is_unlocked(k) and Catalog.item(k).group in ["food", "drink", "fun"])
	var built := shops.filter(func(k: String) -> bool: return park.count(k) > 0)
	park.season.new_day()
	var liked: Array = Season.T[park.season.now][5]
	if park.season.fest:
		var fit := built.filter(func(k: String) -> bool: return k in liked)
		if not fit.is_empty():
			built = fit
	_mail()
	if day_no > 1:
		park.pet.morning()
	if not Pet.have() and not Game.pet.has("egg") and Game.mode != "visit" and (Game.stars >= 6 or Game.free_mode()):
		Game.pet = {"egg": day_no}
		park.pet.refresh()
		Game.tell("egg", "Nanu? Beim Tor liegt ein buntes Ei! Tippe es an.", park.pet)
	trend = (built if not built.is_empty() and randf() < 0.6 else shops).pick_random()
	_make_goal()
	park.league.new_day()
	park.buzz.new_day()
	plan.clear()
	if day_no >= 2 and wish == "" and day_no % 2 == 0:
		plan.push_back({"at": randf_range(55, 95), "kind": "wish"})
	if day_no >= 2:
		plan.push_back({"at": randf_range(60, 130), "kind": _sky(), "len": randf_range(50, 80)})
	if day_no >= 5:
		plan.push_back({"at": randf_range(200, 250), "kind": _sky(), "len": randf_range(40, 60)})
	if Isles.now().has("mess"):
		plan.push_back({"at": randf_range(30, 70), "kind": "mess"})
		if day_no >= 4:
			plan.push_back({"at": randf_range(170, 230), "kind": "mess"})
	if day_no % 3 == 0:
		plan.push_back({"at": 40.0, "kind": "inspector"})
	if day_no >= 3:
		plan.push_back({"at": randf_range(140, 200), "kind": "rush" if day_no % 2 == 1 else "breakdown"})
	if day_no >= 7:
		plan.push_back({"at": randf_range(90, 260), "kind": "breakdown"})
	# Aufregung: erst selten, ab Tag 10 jeden Tag, auf „Schwer“ früher
	var first: int = {"easy": 6, "normal": 4, "hard": 3}[Game.difficulty]
	var gap: int = {"easy": 3, "normal": 2, "hard": 2}[Game.difficulty]
	if not Game.free_mode() and day_no >= first and ((day_no - first) % gap == 0 or day_no >= first + 6 and Game.difficulty != "easy"):
		plan.push_back({"at": randf_range(105, 215), "kind": "trouble"})
	goal_changed.emit()


## Wetter, das zur Jahreszeit passt.
func _sky() -> String:
	if Game.isle != "home":
		return {"desert": "heat", "snow": "snow", "jungle": ["rain", "heat"].pick_random(), "cloud": "heat", "deep": "mess", "dino": ["heat", "mess"].pick_random(), "spuk": "mess", "xmas": ["snow", "mess"].pick_random()}[Game.isle]
	return {"spring": ["rain", "rain", "heat"], "summer": ["heat", "heat", "rain"], "autumn": ["rain"], "winter": ["snow"]}[park.season.now].pick_random()


## Post von den Inseln, die gerade warten.
func _mail() -> void:
	if day_no < 2 or Game.free_mode():
		return
	var sum := 0
	for id: String in Game.away:
		sum += int(Game.away[id].get("income", 0))
	if sum > 0:
		Game.earn(sum, "post")
		Game.toast.emit(Loc.f("Post von deinen anderen Inseln: +%s Münzen", UiKit.num(sum)), "mail")


func _visits() -> int:
	var n := 0
	for b in park.buildings:
		n += b.visits
	return n


## Münzen ohne Belohnungen und Post, damit man sich ein Ziel nicht selbst erfüllt.
static func earned(d: Dictionary) -> int:
	var n := 0
	var i: Variant = d.get("in", {})
	if i is Dictionary:
		for k: String in i:
			n += int(i[k]) if not k in ["prize", "post"] else 0
	return n


## Was der Park zuletzt an einem Tag eingenommen hat, danach richten sich die Preise der Werbung.
func usual_day() -> float:
	return _usual("earn", 1500.0)


func _usual(key: String, least: float) -> float:
	var h := history.slice(-3)
	var sum := 0.0
	for d: Dictionary in h:
		sum += float(earned(d)) if key == "earn" else float(d.get(key, 0))
	return maxf(least, sum / h.size()) if not h.is_empty() else least


## Drei Vorschläge für den Tag. Bronze schafft man fast immer, für Gold muss man sich etwas einfallen lassen.
func _make_goal() -> void:
	var l := level()
	var opts := []
	var steps := func(x: float, step: float) -> Array: return [snappedf(x * 0.85, step), snappedf(x * 1.08, step), snappedf(x * 1.32, step)].map(func(v: float) -> int: return maxi(1, int(v)))
	opts.push_back({"kind": "earn", "icon": "coin", "steps": steps.call(_usual("earn", 1500.0 * sqrt(l)), 50.0), "text": "Verdiene %s Münzen"})
	opts.push_back({"kind": "visits", "icon": "people", "steps": steps.call(_usual("visits", 90.0), 5.0), "text": "Bediene %s Gäste an Bahnen und Buden"})
	opts.push_back({"kind": "trend", "id": trend, "icon": "fire", "steps": steps.call((9 + day_no * 1.6) * l, 1.0), "text": "Verkaufe %s-mal: %s", "what": str(Catalog.item(trend).name)})
	if day_no > 1:
		opts.push_back({"kind": "mood", "icon": "smile", "steps": [70, 80, 88], "text": "Hab am Abend %s %% gute Laune"})
		var pk := _usual("peak", 40.0)
		if pk < 165.0:
			opts.push_back({"kind": "guests", "icon": "crown", "steps": steps.call(pk, 5.0), "text": "Hab %s Besucher gleichzeitig im Park"})
		opts.push_back({"kind": "clean", "icon": "broom", "steps": [82, 90, 96], "text": "Halte den Park zu %s %% sauber"})
	var rides := park.buildings.filter(func(b: Building) -> bool: return b is Ride and b.is_open())
	if not rides.is_empty():
		var r: Ride = rides.pick_random()
		opts.push_back({"kind": "ride", "id": r.id, "icon": "ride", "steps": steps.call(maxf(12.0, DAY / (r.duration + 16.0) * r.seats.size() * 0.55), 1.0), "text": "Lass %s Leute mitfahren: " + str(r.def.name)})
	opts.shuffle()
	offers = opts.slice(0, 3)
	take(offers[0])


func take(o: Dictionary) -> void:
	goal = o.duplicate(true)
	goal["reward"] = int(snappedf(250 + day_no * 70, 50))
	goal["from"] = _ride_visits(str(goal.get("id", ""))) if goal.kind == "ride" else 0
	medal = 0
	goal_done = false
	goal_changed.emit()


func _ride_visits(id: String) -> int:
	var n := 0
	for b in park.buildings:
		if b.id == id:
			n += b.visits
	return n


## Text zum Ziel mit der nächsten Medaille, die noch fehlt.
func goal_text(o := goal) -> String:
	if o.is_empty():
		return ""
	var n := UiKit.num(o.steps[mini(medal, 2) if o == goal else 0])
	return Loc.f(str(o.get("text", "")), [n, str(o.what)] if o.has("what") else n)


func goal_need() -> int:
	return int(goal.steps[mini(medal, 2)]) if goal.has("steps") else 1


func medal_pay(i: int) -> int:
	return int(goal.get("reward", 300)) * [1, 2, 4][i]


func goal_progress() -> int:
	match goal.get("kind", ""):
		"earn": return earned(today)
		"visits": return _visits() - int(today.visits)
		"trend": return int(today.sold.get(goal.id, 0))
		"mood": return int(Game.happiness)
		"guests": return Game.guests
		"clean": return int(float(today.get("clean", 0.0)) / maxf(1.0, float(today.get("n", 0.0))))
		"ride": return _ride_visits(goal.id) - int(goal.get("from", 0))
	return 0


# --- Wünsche ----------------------------------------------------------------------

## Produkt aller Wirkungen, die gerade gelten. „happy“ wird addiert.
func fx(what: String) -> float:
	if not _fx.has(what):
		_fx[what] = _fx_now(what)
	return _fx[what]


func _fx_now(what: String) -> float:
	var f := 0.0 if what == "happy" else 1.0
	for e: Dictionary in buffs:
		if e.fx.has(what):
			f = f + float(e.fx[what]) if what == "happy" else f * float(e.fx[what])
	if what == "happy":
		return f + (1.4 if park.league.used.has("cake") else 0.0) + park.rank.factor(what)
	return f * park.rank.factor(what) * park.league.factor(what) * park.trouble.factor(what)


func decide(first: bool) -> void:
	if wish == "":
		return
	var w: Dictionary = Wishes.LIST[wish]
	var who: Array = w.a if first else w.b
	buffs.push_back({"id": wish, "who": who[1], "icon": who[0], "fx": w.fa if first else w.fb, "until": day_no + Wishes.DAYS})
	wish = ""
	_fx.clear()
	Game.count_stat("wishes")
	wish_changed.emit()


func sold(id: String) -> void:
	var list: Dictionary = today.get_or_add("sold", {})
	list[id] = int(list.get(id, 0)) + 1


func spend(amount: int, what: String) -> void:
	Game.pay(amount, what)
	today["costs"] = int(today.get("costs", 0)) + amount


func _process(dt: float) -> void:
	dt = minf(dt, 0.1) * Game.speed
	if Game.day_auto:
		Game.day = fposmod(0.08 + t / DAY, 1.0)
	_rain.emitting = weather == "rain"
	if dt <= 0.0:
		return
	var cam := get_viewport().get_camera_3d()
	if cam and weather == "rain":
		var f := cam.global_position - cam.global_basis.z * 14.0
		_rain.global_position = Vector3(f.x, maxf(16.0, cam.global_position.y + 4.0), f.z)
	advance(dt)


func advance(dt: float) -> void:
	if hold:
		return
	t += dt
	if not running:
		if t > DAY:
			t = 0.0
		return
	if weather != "sun":
		_weather_t -= dt
		if _weather_t <= 0.0:
			_set_weather("sun")
	for p: Dictionary in plan.duplicate():
		if t >= p.at:
			plan.erase(p)
			_event(p)
	park.trouble.tick(dt)
	park.rank.tick(dt)
	_cost_t -= dt
	if _cost_t <= 0.0:
		_cost_t = 60.0
		var c := bills()
		spend(c.upkeep, "upkeep")
		spend(c.wages, "wages")
	today["mood"] = float(today.get("mood", 0.0)) + Game.happiness * dt
	today["n"] = float(today.get("n", 0.0)) + dt
	_curve_t -= dt
	if _curve_t <= 0.0:
		_curve_t = CURVE
		if not today.has("curve"):
			today["curve"] = []
		today.curve.push_back(Game.guests)
		today["peak"] = maxi(int(today.get("peak", 0)), Game.guests)
	_fx_t -= dt
	if _fx_t <= 0.0:
		_fx_t = 1.0
		_fx.clear()
		_clean = park.cleanness()
	today["clean"] = float(today.get("clean", 0.0)) + _clean * dt
	while medal < 3 and not goal.get("kind", "") in ["mood", "clean"] and goal_progress() >= goal_need():
		_goal_won()
	if t >= DAY:
		_end_day()


## Buch führen: list ist in, out oder wish.
func note(list: String, key: String, n := 1) -> void:
	if not today.has(list) or not today[list] is Dictionary:
		today[list] = {}
	today[list][key] = int(today[list].get(key, 0)) + n


func came() -> void:
	today["came"] = int(today.get("came", 0)) + 1


static func total(d: Variant) -> int:
	var s := 0
	if d is Dictionary:
		for k: String in d:
			s += int(d[k])
	return s


## Unterhalt und Löhne pro Minute.
func costs() -> int:
	var c := bills()
	return c.upkeep + c.wages


func bills() -> Dictionary:
	var s := 0.0
	var rides: Array[float] = []
	for b in park.buildings:
		var u := Catalog.upkeep(b.id) * (1.0 + 0.4 * (b.level - 1))
		if b is Ride:
			rides.push_back(u)
		else:
			s += u
	# Mengenrabatt: nur die 8 teuersten Bahnen kosten voll, damit sich große Parks lohnen
	rides.sort()
	rides.reverse()
	for i in rides.size():
		s += rides[i] * (1.0 if i < 8 else 0.25)
	s += float(Desk.UPKEEP[park.desk.level - 1]) + park.outside.upkeep()
	var w := float(park.staff.wages())
	var k := hardness(s + w)
	return {"upkeep": int(s * k * fx("upkeep")), "wages": int(w * k * fx("wages"))}


## Wie viel teurer als am Anfang alles ist. Steigt mit den Tagen, frisst aber nie mehr als einen
## festen Teil dessen, was der Park zuletzt verdient hat. So bleibt es spannend und wird nie aussichtslos.
const EAT := {"easy": 0.42, "normal": 0.6, "hard": 0.72}

func hardness(base: float) -> float:
	var k := pow(level(), 1.3)
	if history.size() < 3 or base <= 0.0:
		return pow(level(), 0.9)
	var most := _usual("earn", 1500.0) * float(EAT[Game.difficulty]) / (DAY / 60.0) / base
	return clampf(k, 1.0, maxf(1.0, most))


func _goal_won() -> void:
	var m := medal
	medal += 1
	goal_done = true
	if m == 0:
		Game.count_stat("goals")
	Game.count_stat(["bronze", "silver", "gold"][m])
	Game.earn(medal_pay(m))
	park.rank.add(12.0 + 5.0 * m)
	Game.toast.emit(Loc.f("%s geschafft! +%s Münzen", [["Bronze", "Silber", "Gold"][m], UiKit.num(medal_pay(m))]), ["bronze", "silver", "gold"][m])
	Sfx.ui("star")
	goal_changed.emit()


func _end_day() -> void:
	while medal < 3 and goal.get("kind", "") in ["mood", "clean"] and goal_progress() >= goal_need():
		_goal_won()
	park.league.finish()
	buffs = buffs.filter(func(e: Dictionary) -> bool: return int(e.until) > day_no + 1)
	var mood := float(today.mood) / maxf(1.0, float(today.n))
	var earned: int = Game.earned - int(today.earn)
	var grade := 3 if medal == 3 and mood >= 65.0 else 2 if medal >= 2 or medal == 1 and mood >= 78.0 else 1 if medal == 1 or earned > int(today.costs) else 0
	var rep := {"day": day_no, "earn": earned, "costs": int(today.costs), "visits": _visits() - int(today.visits), "mood": int(mood), "goal": goal_done, "stars": park.buzz.rating, "medal": medal, "grade": grade, "news": "", "extra": today.get("extra", {})}
	history.push_back({"day": day_no, "in": today.get("in", {}), "out": today.get("out", {}), "came": int(today.get("came", 0)), "peak": int(today.get("peak", 0)), "mood": int(mood), "visits": rep.visits, "curve": today.get("curve", [])})
	if history.size() > 1:
		history[-2].erase("curve")
	if history.size() > 14:
		history.pop_front()
	var bank := Bank.day()
	if bank != "":
		Game.toast.emit(bank, "pig")
	park.staff.picks.clear()
	park.outside.brought = 0
	day_no += 1
	Game.stats["days"] = day_no
	var d := day_no - EASY_DAYS
	if not Game.free_mode() and d > 0:
		rep.news = ["Ab jetzt wird es jeden Tag ein bisschen schwerer!", "Die Besucher langweilen sich schneller. Abwechslung hilft!", "Die Bahnen gehen öfter kaputt. Ein Schraubi mehr wäre gut.", "Unterhalt und Löhne steigen. Achte auf die Einnahmen!", "Die Besucher haben weniger Geduld in der Schlange.", "Die Besucher achten genauer auf die Preise."][(d - 1) % 6]
	_new_day()
	day_over.emit(rep)


# --- Ereignisse -------------------------------------------------------------------

func _event(p: Dictionary) -> void:
	match p.kind:
		"rain", "heat", "snow":
			_weather_t = p.len
			_set_weather(p.kind)
		"rush":
			_rush = int(14 + day_no * 1.5)
			Game.say.emit("Eine Schulklasse kommt mit der Fähre! Gleich wird es voll.")
		"wish":
			var free := Wishes.LIST.keys().filter(func(k: String) -> bool: return not k in _old_wishes)
			wish = free.pick_random()
			_old_wishes.push_back(wish)
			if _old_wishes.size() > 6:
				_old_wishes.pop_front()
			wish_changed.emit()
		"trouble":
			park.trouble.surprise()
		"mess":
			park.storm(Isles.now().mess)
			Game.tell("storm", Isles.STORM[Isles.now().mess], park.crowd._dirtiest())
		"inspector":
			park.crowd.inspector_due = true
			Game.say.emit("Achtung, Frau Penibel kommt! Sie prüft, ob dein Park sauber, schön und spannend ist.")
		"breakdown":
			var r := park.buildings.filter(func(b: Building) -> bool: return b is Ride and (b as Ride).state != Ride.BROKEN and b.is_open())
			if not r.is_empty():
				var sick: Ride = r.pick_random()
				sick.wear = 1.0
				Game.tell("creak", "Oh, irgendwo quietscht es! Eine Bahn geht bald kaputt.", sick)


func take_rush() -> int:
	var n := _rush
	_rush = 0
	return n


func _set_weather(k: String) -> void:
	weather = k
	Sfx.raining = k == "rain"
	weather_changed.emit(k)
	match k:
		"rain": Game.say.emit("Es regnet! Schirme und warmer Kakao sind jetzt sehr beliebt." if park.count("umbrella") else "Es regnet! Ein Schirmstand würde die Besucher jetzt froh machen.")
		"snow": Game.say.emit("Es schneit! Alle freuen sich und wollen etwas Warmes trinken." if park.count("cocoa") else "Es schneit! Eine Kakaostube wäre jetzt genau richtig.")
		"heat": Game.say.emit("Puh, ist das heiß! Alle wollen etwas Kaltes trinken.")


## Kasse leer: Tante Trudel hilft. Dreimal geschenkt, danach nur noch geliehen.
func bail_out() -> String:
	if Game.difficulty == "easy" or gifts < 3:
		gifts += 1
		Game.money = 1500
		return "Upsi, das Geld war alle! Tante Trudel schenkt dir 1.500 Münzen."
	debt += 2000
	Game.money = 2000
	return "Das Geld war alle. Tante Trudel leiht dir 2.000 Münzen. Ein Teil deiner Einnahmen geht jetzt an sie zurück."


func to_dict() -> Dictionary:
	return {"no": day_no, "t": t, "trend": trend, "goal": goal, "done": goal_done, "medal": medal, "offers": offers, "wish": wish, "buffs": buffs, "old": _old_wishes, "league": park.league.to_dict(), "buzz": park.buzz.to_dict(), "debt": debt, "gifts": gifts, "today": today, "history": history}


func from_dict(d: Dictionary) -> void:
	if d.is_empty():
		return
	day_no = int(d.no)
	t = float(d.t)
	trend = str(d.trend) if Catalog.ITEMS.has(str(d.trend)) else ""
	goal = d.goal
	goal_done = bool(d.done)
	medal = int(d.get("medal", 0))
	offers = d.get("offers", [])
	wish = str(d.get("wish", ""))
	if not Wishes.LIST.has(wish):
		wish = ""
	buffs = d.get("buffs", []).filter(func(e: Dictionary) -> bool: return Wishes.LIST.has(e.get("id", "")) or str(e.get("id", "")).begins_with("t_"))
	_old_wishes = d.get("old", [])
	park.league.from_dict(d.get("league", {}))
	park.buzz.from_dict(d.get("buzz", {}))
	if not goal.has("steps"):
		_make_goal.call_deferred()     # Spielstand von früher
	debt = int(d.debt)
	gifts = int(d.gifts)
	today = d.today
	history = d.get("history", [])
	Game.stats["days"] = day_no
