class_name Director
extends Node
## Regie: Parktage, Wetter, Tagesziele, Ereignisse und die Schwierigkeit, die ab Tag 3 jeden Tag steigt.

signal weather_changed(kind: String)
signal day_over(report: Dictionary)
signal goal_changed

const DAY := 330.0
const EASY_DAYS := 2            ## so viele Tage bleibt es gemütlich
const STEP := {"easy": 0.06, "normal": 0.11, "hard": 0.18}

var park: Park
var day_no := 1
var t := 0.0
var weather := "sun"            ## sun, rain, heat, snow
var trend := ""
var goal := {}
var goal_done := false
var plan: Array = []            ## [{at, kind, len}]
var today := {}
var debt := 0
var gifts := 0
var _weather_t := 0.0
var _cost_t := 60.0
var _rush := 0
var _rain: CPUParticles3D
var running := false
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
	return 1.0 + maxf(0.0, day_no - EASY_DAYS) * float(STEP[Game.difficulty])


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
	var shops := Catalog.ids("shop").filter(func(k: String) -> bool: return Game.is_unlocked(k) and Catalog.item(k).group in ["food", "drink", "fun"])
	var built := shops.filter(func(k: String) -> bool: return park.count(k) > 0)
	park.season.new_day()
	var liked: Array = Season.T[park.season.now][5]
	if park.season.fest:
		var fit := built.filter(func(k: String) -> bool: return k in liked)
		if not fit.is_empty():
			built = fit
	_mail()
	trend = (built if not built.is_empty() and randf() < 0.6 else shops).pick_random()
	_make_goal()
	plan.clear()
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
	goal_changed.emit()


## Wetter, das zur Jahreszeit passt.
func _sky() -> String:
	if Game.isle != "home":
		return {"desert": "heat", "snow": "snow", "jungle": ["rain", "heat"].pick_random(), "cloud": "heat"}[Game.isle]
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
		Game.toast.emit("Post von deinen anderen Inseln: +%s Münzen" % UiKit.num(sum), "mail")


func _visits() -> int:
	var n := 0
	for b in park.buildings:
		n += b.visits
	return n


func _make_goal() -> void:
	var l := level()
	var opts := []
	opts.push_back({"kind": "earn", "need": int(snappedf((600 + day_no * 600) * sqrt(l), 50)), "text": "Verdiene heute %s Münzen"})
	opts.push_back({"kind": "visits", "need": int(snappedf((60 + day_no * 26) * l, 5)), "text": "Bediene heute %s Gäste an Bahnen und Buden"})
	if park.count(trend) > 0 or day_no > 1:
		opts.push_back({"kind": "trend", "id": trend, "need": int((8 + day_no * 2.2) * l), "text": "Verkaufe %s-mal beim Trend des Tages: " + str(Catalog.item(trend).name)})
	if day_no > 2:
		opts.push_back({"kind": "mood", "need": mini(90, int(68 + day_no * 1.2)), "text": "Hab am Abend %s %% gute Laune"})
		opts.push_back({"kind": "guests", "need": mini(190, int(35 + day_no * 9)), "text": "Hab %s Besucher gleichzeitig im Park"})
	goal = opts.pick_random()
	goal["reward"] = int(snappedf(300 + day_no * 90, 50))


func goal_text() -> String:
	return str(goal.get("text", "")) % UiKit.num(goal.get("need", 0)) if not goal.is_empty() else ""


func goal_progress() -> int:
	match goal.get("kind", ""):
		"earn": return Game.earned - int(today.earn)
		"visits": return _visits() - int(today.visits)
		"trend": return int(today.sold.get(goal.id, 0))
		"mood": return int(Game.happiness)
		"guests": return Game.guests
	return 0


func sold(id: String) -> void:
	today.sold[id] = int(today.sold.get(id, 0)) + 1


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
	if not goal_done and goal.get("kind", "") != "mood" and goal_progress() >= int(goal.get("need", 1 << 30)):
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
	s += [2.0, 6.0, 14.0][park.desk.level - 1]
	var k := pow(level(), 0.9)
	return {"upkeep": int(s * k), "wages": int(park.staff.wages() * k)}


func _goal_won() -> void:
	goal_done = true
	Game.count_stat("goals")
	Game.earn(goal.reward)
	Game.toast.emit("Tagesziel geschafft! +%s Münzen" % UiKit.num(goal.reward), "medal")
	Sfx.ui("star")
	goal_changed.emit()


func _end_day() -> void:
	if not goal_done and goal.get("kind", "") == "mood" and Game.happiness >= goal.need:
		_goal_won()
	var mood := float(today.mood) / maxf(1.0, float(today.n))
	var earned: int = Game.earned - int(today.earn)
	var grade := 1 + int(goal_done) + int(mood >= 65.0 and earned > int(today.costs))
	var rep := {"day": day_no, "earn": earned, "costs": int(today.costs), "visits": _visits() - int(today.visits), "mood": int(mood), "goal": goal_done, "grade": grade, "news": ""}
	history.push_back({"day": day_no, "in": today.get("in", {}), "out": today.get("out", {}), "came": int(today.get("came", 0)), "peak": int(today.get("peak", 0)), "mood": int(mood), "visits": rep.visits, "curve": today.get("curve", [])})
	if history.size() > 1:
		history[-2].erase("curve")
	if history.size() > 14:
		history.pop_front()
	day_no += 1
	Game.stats["days"] = day_no
	var d := day_no - EASY_DAYS
	if not Game.free_mode() and d > 0:
		rep.news = ["Ab jetzt wird es jeden Tag ein bisschen schwerer!", "Die Besucher langweilen sich schneller. Abwechslung hilft!", "Die Bahnen gehen öfter kaputt. Ein Schraubi mehr wäre gut.", "Alles kostet mehr Unterhalt. Achte auf die Einnahmen!", "Die Besucher haben weniger Geduld in der Schlange.", "Die Besucher achten genauer auf die Preise."][(d - 1) % 6]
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
		"mess":
			park.storm(Isles.now().mess)
			Game.say.emit(Isles.STORM[Isles.now().mess])
		"inspector":
			park.crowd.inspector_due = true
			Game.say.emit("Achtung, Frau Penibel kommt! Sie prüft, ob dein Park sauber, schön und spannend ist.")
		"breakdown":
			var r := park.buildings.filter(func(b: Building) -> bool: return b is Ride and (b as Ride).state != Ride.BROKEN and b.is_open())
			if not r.is_empty():
				(r.pick_random() as Ride).wear = 1.0
				Game.say.emit("Oh, irgendwo quietscht es! Eine Bahn geht bald kaputt.")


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
	return {"no": day_no, "t": t, "trend": trend, "goal": goal, "done": goal_done, "debt": debt, "gifts": gifts, "today": today, "history": history}


func from_dict(d: Dictionary) -> void:
	if d.is_empty():
		return
	day_no = int(d.no)
	t = float(d.t)
	trend = str(d.trend) if Catalog.ITEMS.has(str(d.trend)) else ""
	goal = d.goal
	goal_done = bool(d.done)
	debt = int(d.debt)
	gifts = int(d.gifts)
	today = d.today
	history = d.get("history", [])
	Game.stats["days"] = day_no
