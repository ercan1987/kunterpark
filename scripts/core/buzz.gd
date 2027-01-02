class_name Buzz
extends RefCounted
## Der Ruf des Parks: Wer heimgeht, bewertet, was er wirklich erlebt hat (Guest.saw). Dazu Werbung mit Wirkung und Nebenwirkung.

const KEEP := 24                   ## so viele Beiträge bleiben stehen
const PAUSE := 9.0                 ## Sekunden zwischen zwei Beiträgen

## Was Leute loben und was sie nervt: Bild, kurzer Name, Sätze.
const GOOD := {
	"ride": ["ride", "", ["{x} ist der Hammer! Ich bin gleich noch mal gefahren.", "Wegen {x} kommen wir wieder.", "Habt ihr {x} gesehen? Unbedingt fahren!", "Mein Bauch kribbelt immer noch von {x}."]],
	"food": ["burger", "", ["{x}: so lecker, ich hab zweimal bestellt.", "Bei {x} schmeckt es am besten.", "Tipp von mir: erst {x}, dann fahren. Oder besser andersrum."]],
	"pretty": ["deco", "schöner Park", ["Überall Blumen und schöne Ecken. Ich hab hundert Fotos gemacht.", "So ein schöner Park! Da macht schon das Laufen Spaß."]],
	"clean": ["spark", "sauber", ["Alles blitzblank. Da könnte man vom Weg essen. Hab ich aber nicht.", "So sauber ist nicht mal mein Zimmer."]],
	"cheap": ["coin", "faire Preise", ["Für das bisschen Eintritt bekommt man richtig viel.", "Mein Taschengeld hat sogar noch für ein Eis gereicht."]],
	"game": ["target", "Spielbuden", ["Ich hab an der Spielbude gewonnen! Ich! Gewonnen!", "Noch ein Wurf, hat Papa gesagt. Das war vor einer Stunde."]],
	"rest": ["seat", "gute Plätze zum Ausruhen", ["Es gibt genug Bänke. Oma ist begeistert."]],
	"day": ["smile", "ein schöner Tag", ["Ein richtig schöner Tag war das.", "Gern wieder!"]]}
const BAD := {
	"line": ["clock", "lange Schlangen", ["Ich stand länger an, als ich gefahren bin.", "Die Schlange war so lang, ich hab darin fast Geburtstag gefeiert."], "Mehr Bahnen oder eine zweite Kasse verteilen die Leute."],
	"broken": ["wrench", "kaputte Bahnen", ["Endlich war ich dran, und dann ging die Bahn kaputt.", "Meine Lieblingsbahn hatte Pause. Schade!"], "Mehr Schraubis halten die Bahnen heil."],
	"dirty": ["trash", "Müll auf den Wegen", ["Iih, da lag überall Müll!", "Ich bin in was Klebriges getreten. Ich will nicht wissen, was es war."], "Mehr Putzis und Mülleimer helfen."],
	"toilet": ["toilet", "zu wenige Klos", ["Kein Klo weit und breit. Das war knapp!", "Wo sind hier bitte die Toiletten? Es war dringend!"], "Bau ein Klohäuschen, wo viele Leute sind."],
	"thirst": ["drink", "nichts zu trinken", ["Ich hatte so einen Durst und nirgends gab es Limo."], "Noch eine Limobude am Weg hilft."],
	"hunger": ["burger", "nichts zu essen", ["Mein Bauch hat lauter gebrüllt als die Achterbahn.", "Zu wenig Buden. Wir mussten hungrig heim."], "Noch eine Bude mit Essen hilft."],
	"tired": ["sleepy", "keine Bänke", ["Meine Füße! Gibt es hier keine Bank?"], "Stell Bänke an die Wege."],
	"bored": ["sleepy", "zu wenig Abwechslung", ["Nach zwei Stunden kannten wir alles.", "Ganz nett, aber es fehlt was Neues."], "Eine neue Art von Bahn bringt Abwechslung."],
	"price": ["money", "zu teuer", ["Puh, ganz schön teuer hier.", "Für den Preis hätte ich zu Hause drei Eis bekommen."], "Schau im Parkbuch bei Kasse und Hitliste auf die Preise."],
	"thief": ["detective", "Frechdachse", ["Ein Frechdachs hat mir was geklaut! Frechheit!"], "Wachis und Kameras passen auf."],
	"sick": ["sick", "Übelkeit", ["Nach der Fahrt war mir sooo schlecht."], "Ruhigere Bahnen und Bänke am Ausgang helfen."],
	"lost": ["question", "keine Gehwege", ["Wir haben den Eingang nicht gefunden. Wo sind die Gehwege?"], "Verbinde Haltestellen und Parkplätze mit Gehwegen."],
	"hype": ["tv", "zu viel versprochen", ["In der Werbung sah das aber schöner aus!", "Die Werbung war besser als der Park."], "Erst den Park in Ordnung bringen, dann werben."]}
const SHORT := ["Na ja.", "Muss nicht noch mal sein.", "Geht so."]

## Werbung: Name, Bild, Anteil an einem Tagesverdienst, Mindestpreis, Tage, wie viel mehr Gäste, Erklärung
const ADS := {
	"poster": ["Plakate", "photo", 0.08, 1000, 1.0, 0.14, "Bunte Plakate in der Stadt. Klein, aber fein."],
	"film": ["Filmchen im Netz", "camera", 0.06, 800, 1.0, 0.0, "Gäste zeigen den Park, wie er ist. Ist dein Ruf gut, kommen viele. Ist er schlecht, bleiben Leute weg."],
	"radio": ["Radio", "music", 0.24, 4000, 1.0, 0.3, "Dein Lied im Radio, den ganzen Tag."],
	"tv": ["Fernsehen", "tv", 0.6, 15000, 1.5, 0.6, "Das ganze Land sieht deinen Park. Die Leute erwarten dann auch etwas!"]}

var park: Park
var rating := 0.0                  ## 1 bis 5 Sterne, 0 = noch keine Bewertung
var votes := 0
var posts: Array = []              ## neueste zuerst: {who, stars, text, day, tag, good, likes, skin, hair, new}
var good := {}                     ## Schlagwort -> Gewicht, verblasst langsam
var bad := {}
var ads := {}                      ## läuft gerade: Art -> bis wann (Director-Zeit)
var worn := {}                     ## Art -> wie abgenutzt (0 bis 0.7)
var _next := 0.0


func _init(p: Park) -> void:
	park = p


func now() -> float:
	return park.director.day_no * Director.DAY + park.director.t


# --- Bewertungen ---------------------------------------------------------------------------

## Ein Gast ist weg. Er bewertet, was er erlebt hat.
func left(g: Guest) -> void:
	if g.is_player or g.inspector or g.rare != "" or Game.mode == "visit" or g.age < 25.0 and g.saw.is_empty():
		return
	var saw := g.saw
	var plus := {}
	var minus := {}
	for k: String in saw:
		var v := float(saw[k])
		if k.begins_with("-"):
			minus[k.substr(1)] = v
		else:
			plus[k] = v
	var pain := 0.0
	for k: String in minus:
		pain += minf(1.0, float(minus[k]) * 0.3)
	var inside := g.age >= 25.0 or not plus.is_empty()      # an der Kasse umgedreht zählt weniger
	var s := 1.1 + 4.3 * smoothstep(12.0, 86.0, g.happy) - 0.45 * minf(pain, 3.0) + randf_range(-0.6, 0.6)
	if not inside:
		s = maxf(s, 1.0 + randf())
	if g.hyped:
		if s < 3.4:
			s -= 0.6
			minus["hype"] = 2.6
		else:
			s += 0.2
	var stars := clampi(int(round(s)), 1, 5)
	votes += 1
	rating = float(stars) if rating <= 0.0 else lerpf(rating, float(stars), maxf(0.03, 1.0 / (votes + 1.0)) * (1.0 if inside else 0.35))
	for d: Dictionary in [good, bad]:
		for k: String in d.keys():
			d[k] = float(d[k]) * 0.985
			if d[k] < 0.15:
				d.erase(k)
	if votes >= 6 and not "ruf" in Look.learned:
		Look.learn("ruf")
		Game.say.emit("Deine Gäste schreiben jetzt Bewertungen! Schau mal ins Parkbuch unter Ruf. Dort kannst du auch Werbung machen.")
	var p := _most(plus)
	var m := _most(minus)
	if p != "" and stars >= 3:
		good[p] = float(good.get(p, 0.0)) + 1.0
	for k: String in minus:
		bad[k] = float(bad.get(k, 0.0)) + minf(1.0, float(minus[k]) * 0.4)
	if now() < _next:
		return
	_next = now() + PAUSE
	_write(g, stars, p, m)


static func _most(d: Dictionary) -> String:
	var b := ""
	for k: String in d:
		if b == "" or float(d[k]) > float(d[b]):
			b = k
	return b


func _write(g: Guest, stars: int, p: String, m: String) -> void:
	var text := ""
	var tag := ""
	if stars >= 4 or stars == 3 and m == "":
		tag = p if p != "" else "day"
		text = _line(tag, true)
		if m != "" and stars == 4 and randf() < 0.6:
			text += Loc.f(" Nur: %s.", BAD[m][1])
	elif stars == 3:
		tag = m
		text = _line(m, false) + ("" if p in ["", "day"] else Loc.f(" Dafür war „%s“ super.", thing(p)) if ":" in p else Loc.f(" Dafür: %s!", name_of(p)))
	else:
		tag = m if m != "" else "bored"
		text = _line(tag, false) if m != "" else SHORT.pick_random()
	# nicht zweimal hintereinander derselbe Satz
	if not posts.is_empty() and posts[0].text == text:
		return
	posts.push_front({"who": g.name, "stars": stars, "text": text, "day": park.director.day_no, "tag": tag, "good": stars >= 4 or stars == 3 and m == "", "likes": randi_range(0, 9) + Game.guests / 12, "skin": g.skin, "hair": g.hair.to_html(false), "new": true})
	if posts.size() > KEEP:
		posts.pop_back()


func _line(tag: String, nice: bool) -> String:
	var l: Array = GOOD[tag.get_slice(":", 0)] if nice else BAD[tag]
	return Loc.t(str((l[2] as Array).pick_random())).replace("{x}", Loc.f("„%s“", thing(tag)))


## Der Name hinter „ride:carousel“, so wie der Spieler die Bahn getauft hat.
func thing(tag: String) -> String:
	return Regulars.name_of(park, tag.get_slice(":", 1)) if ":" in tag else ""


func name_of(tag: String) -> String:
	return thing(tag) if ":" in tag else str(GOOD[tag][1]) if GOOD.has(tag) else str(BAD[tag][1])


func icon_of(tag: String, nice: bool) -> String:
	return str((GOOD[tag.get_slice(":", 0)] if nice else BAD[tag])[0])


## Die häufigsten Schlagworte, stärkstes zuerst.
func top(nice: bool, n := 3) -> Array:
	var d := good if nice else bad
	var k := d.keys().filter(func(x: String) -> bool: return float(d[x]) > 0.8 and (not nice or not ":" in x or park.count(x.get_slice(":", 1)) > 0))
	k.sort_custom(func(a: String, b: String) -> bool: return d[a] > d[b])
	return k.slice(0, n)


func fresh() -> int:
	return posts.filter(func(p: Dictionary) -> bool: return p.get("new", false)).size()


func read() -> void:
	for p: Dictionary in posts:
		p.new = false


# --- Werbung ---------------------------------------------------------------------------------

func price(kind: String) -> int:
	var a: Array = ADS[kind]
	return maxi(int(a[3]), int(round(park.director.usual_day() * float(a[2]) * park.rank.factor("ads") / 100.0)) * 100)


func running(kind: String) -> bool:
	return float(ads.get(kind, 0.0)) > now()


## Wie viel mehr Leute diese Werbung gerade bringt (0.14 = 14 % mehr). Gleich noch mal dieselbe wirkt schwächer.
func gain(kind: String) -> float:
	var base := float(ADS[kind][5])
	if kind == "film":
		var r := rating if rating > 0.0 else 3.0
		base = remap(r, 2.0, 5.0, -0.1, 0.32)
	return base * (1.0 - float(worn.get(kind, 0.0))) if base > 0.0 else base


func book(kind: String) -> bool:
	var c := price(kind)
	if running(kind) or not Game.can_pay(c):
		return false
	Game.pay(c, "ads")
	ads[kind] = now() + float(ADS[kind][4]) * Director.DAY
	ads[kind + "_g"] = gain(kind)
	worn[kind] = minf(0.7, float(worn.get(kind, 0.0)) + 0.3)
	return true


func new_day() -> void:
	for k: String in worn.keys():
		if not running(k):
			worn[k] = maxf(0.0, float(worn[k]) - 0.12)


func ad_pull() -> float:
	var f := 1.0
	for k: String in ADS:
		if running(k):
			f += float(ads.get(k + "_g", 0.0))
	return maxf(0.7, f)


## Gute Bewertungen locken, schlechte schrecken ab. Erst ab ein paar Stimmen.
func fame() -> float:
	if votes < 5:
		return 1.0
	return lerpf(1.0, remap(rating, 1.0, 5.0, 0.78, 1.16), minf(1.0, votes / 25.0))


## Kommt der Gast wegen der Werbung?
func lured() -> bool:
	var f := ad_pull()
	return f > 1.0 and randf() < (f - 1.0) / f


## Was Theo vor dem Buchen zu bedenken gibt. Leer heißt: gute Idee.
func warning() -> String:
	var c := park.crowd
	if Game.guests >= c.cap() * 0.92:
		return "Dein Park ist schon voll. Mehr Leute passen gerade gar nicht hinein!"
	if park.desk.waiting() > 14 + 12 * Park.land:
		return Loc.f("An der Kasse stehen schon %d Leute. Mit Werbung wird die Schlange noch länger.", park.desk.waiting())
	if Game.happiness < 50.0:
		return "Die Laune ist gerade nicht gut. Wer wegen der Werbung kommt und enttäuscht ist, schreibt böse Bewertungen."
	if rating > 0.0 and votes > 8 and rating < 2.8:
		return "Der Ruf ist gerade nicht gut. Bring erst in Ordnung, was die Leute nervt."
	return ""


func to_dict() -> Dictionary:
	return {"r": rating, "n": votes, "p": posts, "g": good, "b": bad, "ads": ads, "w": worn}


func from_dict(d: Dictionary) -> void:
	rating = clampf(float(d.get("r", 0.0)), 0.0, 5.0)
	votes = int(d.get("n", 0))
	posts = d.get("p", [])
	good = d.get("g", {})
	bad = d.get("b", {})
	for k: String in bad.keys():
		if not BAD.has(k):
			bad.erase(k)
	for k: String in good.keys():
		if not GOOD.has(k.get_slice(":", 0)) or ":" in k and not Catalog.ITEMS.has(k.get_slice(":", 1)):
			good.erase(k)
	ads = d.get("ads", {})
	worn = d.get("w", {})
	_next = 0.0
