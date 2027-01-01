class_name League
extends RefCounted
## Die Parkliga: Alle drei Tage gibt es einen Wettbewerb gegen den Park, der eins weiter oben steht.
## Der Gegner richtet sich nach den eigenen letzten Tagen, weiter oben muss man sich deutlicher steigern.

signal changed
signal over(won: bool, text: String)

const EVERY := 3
## Name, Bild, Chef, wie viel besser als sonst man sein muss, freche Sprüche
const PARKS := {
	"glitz": ["Glitzerland", "rival", "Gräfin Glitzer", 1.2, ["Dein Park? Wie niedlich! Meiner funkelt.", "Ich habe goldene Klobürsten. Und du?", "Pah! Gegen mich verliert sogar die Sonne."]],
	"krake": ["Krakenbucht", "pirate", "Käpt'n Krabbenbein", 1.14, ["Arrr! Ich entere deine Besucher!", "Mein Holzbein tanzt besser als deine Bahnen!"]],
	"robo": ["Robotropolis", "robot", "Professor Blech", 1.1, ["Berechnung fertig: Du verlierst. Piep.", "Spaß ist messbar. Meiner ist größer."]],
	"bibber": ["Burg Bibber", "ghost", "Baron Buh", 1.05, ["Huuuu! Deine Besucher spuken bald bei mir!", "Hast du etwa Angst? Solltest du!"]],
	"donner": ["Donnerdorf", "fire", "Rocker Rudi", 1.0, ["Bei mir kracht es! Bei dir piept es höchstens.", "Lauter ist besser, Kleiner!"]],
	"matsch": ["Matschepark", "pig", "Bauer Borste", 0.95, ["Bei mir darf man sich dreckig machen!", "Grunz! Das wird ein Spaziergang."]],
	"gaehn": ["Schnarchhausen", "sleepy", "Herr Gähn", 0.88, ["Ich gewinne im Schlaf. Chrrr.", "Uaaah. Wettbewerb? Heute schon?"]],
}
const ORDER := ["glitz", "krake", "robo", "bibber", "donner", "matsch", "gaehn", "me"]
## Art, Überschrift, Bild
const KINDS := {
	"visits": ["Wer bedient mehr Gäste?", "people"], "peak": ["Bei wem ist mehr los?", "crown"], "mood": ["Wo ist die Laune besser?", "smile"],
	"earn": ["Wer nimmt mehr ein?", "coin"], "clean": ["Wessen Park ist sauberer?", "broom"],
}
## Name, Bild, Kosten, Text
const HELP := {
	"poster": ["Plakate", "megaphone", 1500, "15 % mehr Besucher"], "tv": ["Fernsehspot", "tv", 5000, "35 % mehr Besucher"],
	"sweep": ["Großputz", "broom", 1000, "Alle Helfer sind doppelt so schnell"], "cake": ["Kuchen für alle", "present", 2500, "Bessere Laune"],
}

var park: Park
var table: Array = ORDER.duplicate()
var on := false                    ## heute ist Wettbewerb
var kind := "visits"
var foe := "gaehn"
var target := 0.0                  ## so viel schafft der Gegner bis zum Abend
var used := {}
var cups := 0
var won_last := false
var spy := 0.0                     ## Abzug für den Gegner, wenn sein Spion erwischt wurde
var _line := 0


func _init(p: Park) -> void:
	park = p


func place() -> int:
	return table.find("me") + 1


func next_in() -> int:
	return posmod(-park.director.day_no, EVERY)


func rival() -> String:
	var i := table.find("me")
	return table[i - 1] if i > 0 else table[1]


func new_day() -> void:
	used = {}
	spy = 0.0
	on = park.director.day_no >= EVERY and next_in() == 0 and not Game.free_mode()
	if on:
		foe = rival()
		_line = randi() % (PARKS[foe][4] as Array).size()
		var k := KINDS.keys()
		if park.director.day_no < 6:
			k.erase("clean")
		k.erase(kind)
		kind = k.pick_random()
		target = _par() * float(PARKS[foe][3]) * randf_range(0.97, 1.03)
		if kind == "mood":
			target = clampf(target, 45.0, 93.0)
		elif kind == "peak":
			target = clampf(target, 20.0, 205.0)
		elif kind == "clean":
			target = clampf(72.0 + float(PARKS[foe][3]) * 17.0, 80.0, 95.0)
	changed.emit()


## Was man selbst zuletzt im Schnitt geschafft hat.
func _par() -> float:
	var h: Array = park.director.history.slice(-3)
	var sum := 0.0
	for d: Dictionary in h:
		sum += {"visits": float(d.get("visits", 0)), "peak": float(d.get("peak", 0)), "mood": float(d.get("mood", 70)), "earn": float(Director.earned(d)), "clean": 80.0}[kind]
	return maxf({"visits": 60.0, "peak": 25.0, "mood": 55.0, "earn": 2000.0, "clean": 80.0}[kind], sum / maxf(1.0, h.size()))


func mine() -> float:
	var d := park.director
	match kind:
		"visits": return d._visits() - int(d.today.get("visits", 0))
		"peak": return maxf(float(d.today.get("peak", 0)), Game.guests)
		"mood": return float(d.today.get("mood", 0.0)) / maxf(1.0, float(d.today.get("n", 0.0))) if float(d.today.get("n", 0.0)) > 1.0 else Game.happiness
		"earn": return Director.earned(d.today)
		"clean": return float(d.today.get("clean", 0.0)) / maxf(1.0, float(d.today.get("n", 0.0))) if float(d.today.get("n", 0.0)) > 1.0 else 100.0
	return 0.0


## Der Gegner sammelt über den Tag, mal schneller, mal langsamer.
func theirs() -> float:
	var full := target * (1.0 - spy)
	if kind in ["mood", "clean"]:
		return full + sin(park.director.t * 0.05) * 1.5 * (1.0 - park.director.t / Director.DAY)
	var u := clampf(park.director.t / Director.DAY, 0.0, 1.0)
	return full * clampf(u * 1.06 + sin(u * 9.0) * 0.03, 0.0, 1.0) if kind != "peak" else full * clampf(u * 2.0, 0.0, 1.0)


func say() -> String:
	if foe == "glitz" and Tale.seen("h11"):
		return ["Auf einen fairen Wettkampf! Der Verlierer backt Kuchen.", "Trudel drückt dir die Daumen. Ich ein bisschen auch.", "Möge der lustigere Park gewinnen!"][_line % 3]
	return PARKS[foe][4][_line]


func help_cost(id: String) -> int:
	return int(snappedf(float(HELP[id][2]) * (1.0 + park.director.day_no * 0.06), 100))


func help(id: String) -> bool:
	if used.has(id) or not Game.can_pay(help_cost(id)):
		return false
	Game.pay(help_cost(id), "other")
	used[id] = true
	changed.emit()
	return true


func factor(what: String) -> float:
	match what:
		"guests": return (1.15 if used.has("poster") else 1.0) * (1.35 if used.has("tv") else 1.0)
		"team": return 2.0 if used.has("sweep") else 1.0
	return 1.0


## Abends wird abgerechnet.
func finish() -> void:
	if not on:
		return
	on = false
	var p := PARKS[foe] as Array
	won_last = mine() >= target * (1.0 - spy)
	var i := table.find("me")
	if won_last:
		cups += 1
		Game.count_stat("cups")
		if i > 0:
			table[i] = table[i - 1]
			table[i - 1] = "me"
		var pr := 2000 + (8 - place()) * 1500
		Game.earn(pr, "prize")
		over.emit(true, Loc.f("Du hast %s geschlagen! Platz %d in der Parkliga und %s Münzen.", [p[0], place(), UiKit.num(pr)]) if i > 0 else Loc.f("Du bleibst die Nummer 1! %s guckt ganz neidisch. %s Münzen für dich.", [p[2], UiKit.num(pr)]))
	else:
		if i == 0:
			table[0] = table[1]
			table[1] = "me"
		over.emit(false, Loc.f("%s hat diesmal gewonnen. In drei Tagen gibt es die nächste Chance!", p[0]))
	changed.emit()


func to_dict() -> Dictionary:
	return {"table": table, "on": on, "kind": kind, "foe": foe, "target": target, "used": used, "cups": cups, "spy": spy}


func from_dict(d: Dictionary) -> void:
	var t: Array = d.get("table", [])
	if t.size() == ORDER.size() and ORDER.all(func(k: String) -> bool: return k in t):
		table = t
	on = bool(d.get("on", false))
	kind = str(d.get("kind", "visits"))
	foe = str(d.get("foe", "gaehn"))
	if not KINDS.has(kind) or not PARKS.has(foe):
		on = false
		kind = "visits"
		foe = "gaehn"
	target = float(d.get("target", 0.0))
	used = d.get("used", {})
	cups = int(d.get("cups", 0))
	spy = float(d.get("spy", 0.0))
