class_name Quest
extends RefCounted
## Ein Auftrag im Besuchermodus. Jede Art ist eine kleine Klasse weiter unten; alles Gemeinsame steht hier.
## Neue Art: Eintrag in LIST, Klasse, Zeile in make() und, falls nötig, in fits().

const LIST := {
	"hide": {"title": "Versteckspiel", "icon": "search", "who": "theo", "name": "Theo", "ask": "Ich verstecke mich dreimal im Park. Hör genau hin, manchmal muss ich kichern!"},
	"teddy": {"title": "Wo ist mein Teddy?", "icon": "bear", "who": "gast", "name": "", "ask": "Mein Teddy ist weg! Er muss hier irgendwo liegen. Hilfst du mir suchen?"},
	"ice": {"title": "Eis-Express", "icon": "icecream", "who": "gast", "name": "", "ask": "Bring dieses Eis zu meiner Freundin. Aber schnell, bevor es schmilzt!"},
	"race": {"title": "Rollerrennen", "icon": "walk", "who": "fennek", "name": "Fips", "ask": "Wetten, du schaffst es nicht durch alle Ringe, bevor die Zeit um ist? Ich leihe dir einen Roller!"},
	"dance": {"title": "Tanzduell", "icon": "dance", "who": "schaf", "name": "Wolke", "ask": "Tanz mir nach! Merk dir die Schritte, und der ganze Platz tanzt mit."},
	"tracks": {"title": "Geheime Spuren", "icon": "detective", "who": "uhu", "name": "Professor Uhu", "ask": "Seltsame lila Fußspuren! Wohin sie wohl führen? Folge ihnen bis zum Ende."},
	"thief": {"title": "Haltet den Dachs!", "icon": "speed", "who": "gast", "name": "", "ask": "Ein Frechdachs hat meine Bonbons geklaut! Fang ihn, er lässt jedes Mal ein paar fallen."},
	"water": {"title": "Wasserschlacht", "icon": "droplet", "who": "pinguin", "name": "Pit", "ask": "Mir ist so heiß! Hier, nimm die Wasserspritze und mach acht Leute nass. Die finden das lustig!"},
	"balloon": {"title": "Ballonjagd", "icon": "balloon", "who": "gast", "name": "", "ask": "Oh nein, meine Ballons fliegen davon! Hüpf und fang sie wieder ein!"},
	"photo": {"title": "Fotosafari", "icon": "photo", "who": "trudel", "name": "Tante Trudel", "ask": "Ich brauche Bilder für mein Album. Machst du die Fotos für mich?"},
	"riddle": {"title": "Rätseltour", "icon": "question", "who": "uhu", "name": "Professor Uhu", "ask": "Kennst du deinen Park wirklich? Drei Rätsel, drei Orte. Finde sie!"},
	"ride": {"title": "Sternenfahrt", "icon": "star", "who": "gast", "name": "", "ask": "Fährst du für mich mit und fängst unterwegs Sterne? Sie hängen überall an der Strecke. Schau dich um und tipp sie an!"},
	"clean": {"title": "Futter fürs Monster", "icon": "trash", "who": "gerti", "name": "Gräfin Glitzer", "ask": "Wie das hier aussieht! Heb fünf Sachen auf, dann glänzt es wieder."},
}

var id := ""
var play: Play
var giver: Actor
var level := 0                     ## wie oft schon geschafft, macht es langsam schwerer
var time := -1.0                   ## läuft rückwärts, unter null: keine Uhr
var full := 1.0
var _own: Array[Node] = []         ## alles, was am Ende wieder weg muss


static func make(k: String, pl: Play, g: Actor) -> Quest:
	var q: Quest = {"hide": Hide, "teddy": Teddy, "ice": Ice, "race": Race, "dance": Dance, "tracks": Tracks, "thief": Thief, "water": Water, "balloon": Balloon, "photo": Photo, "riddle": Riddle, "ride": Sterne, "clean": Clean}[k].new()
	q.id = k
	q.play = pl
	q.giver = g
	q.level = mini(5, int(Hero.data().done.get(k, 0)))
	return q


static func fits(k: String, pl: Play) -> bool:
	var pk := pl.park
	match k:
		"photo": return _sights(pk).size() >= 2
		"riddle": return _riddles(pk).size() >= 3
		"ride": return pk.buildings.any(func(b: Building) -> bool: return b is Ride and not b is StageRide and b.is_open() and pk.connected(b))
		"water": return pk.crowd.list.size() > 12
		"race", "tracks", "thief", "ice": return pk.path.count(1) > 40
	return true


## Sehenswertes für Fotos
static func _sights(pk: Park) -> Array:
	return pk.buildings.filter(func(b: Building) -> bool: return b is Ride or b.id in ["fountain", "dino", "mushroom", "snowman", "mill", "hedge"] or b is Landmark)


const RIDDLES := {
	"carousel": "Hier reitest du im Kreis, aber kein Tier läuft weg.", "whale": "Ein großes blaues Tier, das im Trockenen schaukelt.", "ferris": "Ich bin rund, drehe mich langsam und zeige dir den ganzen Park.",
	"frog": "Quak! Ich springe hoch hinauf und wieder herunter.", "holzwurm": "Ich fresse Holz, und trotzdem hält meine Bahn.",
	"kirsch": "Rot, rund, mit Stiel, und in der Kurve wird mir schwindelig.",
	"schwalbe": "Wir sitzen nicht auf der Schiene, wir hängen darunter und haben Federn.",
	"lore": "Früher trug ich Gold aus dem Berg, heute trage ich dich.",
	"renner": "Ich galoppiere, aber nur auf einer einzigen Schiene.",
	"skorpion": "Ich habe Scheren und einen Stachel, und du sitzt neben mir in der Luft.",
	"rodel": "Mich zieht man sonst den Hügel hinauf, hier fahre ich auf Schienen.",
	"springer": "Bei mir darfst du nicht sitzen, nur auf Brettern stehen.",
	"eisdrache": "Ich habe Hörner, aber ich spucke kein Feuer, sondern Schnee.",
	"affen": "Wir halten uns oben fest und halten dich unten.",
	"leopard": "Ich habe viele Flecken und renne los wie der Blitz.",
	"anakonda": "Ich bin lang, grün und habe keine Beine, aber viele Sitze.",
	"sternflug": "Nachts siehst du mich ganz oben, hier sitzt du neben mir.",
	"zeppelin": "Ich sehe aus wie ein Ballon, der sich zu lang gemacht hat, und hänge an einer Schiene.",
	"pegasus": "Ich bin ein Pferd, aber du findest mich im Himmel.",
	"welle": "Steh gut, sonst machst du platsch: Auf meinem Brett sitzt keiner.",
	"hai": "Ich habe viele Zähne und eine Flosse auf dem Rücken.",
	"qualle": "Ich tanze unter der Schiene und bin fast durchsichtig.",
	"libelle": "Vier Flügel, riesige Augen, und ich summe über dem Sumpf.",
	"steinzeit": "Meine Räder sind aus Stein, und einen Motor kennt hier noch keiner.",
	"kuerbis": "Ich bin rund und orange, grinse von Ohr zu Ohr und habe gar keine Ohren.",
	"fleder": "Ich schlafe kopfüber, aber mit dir fliege ich richtig herum.",
	"hexe": "Mit mir fegt man die Küche, oder man fliegt eine Runde.",
	"brooms": "Zum Fegen viel zu schade: Ich fliege mit dir um einen Hut.", "kettles": "In mir blubbert sonst Suppe, heute wirbelst du darin.", "hisscat": "Ich mache einen Buckel, und du hüpfst darauf.",
	"booers": "Weiß wie ein Bettlaken, aus einem Kürbis, und ich trage dich nach oben. Huhu!", "spinni": "Acht Beine, acht Körbe und ein Netz auf dem Boden.", "hattower": "Ich bin ein Turm und trage trotzdem einen Hut.",
	"batswing": "Tagsüber hänge ich herum, für dich schaukle ich.", "ghosttrain": "Ich fahre in einen Kürbis hinein und zum Mund wieder hinaus.", "slimetub": "In mir badest du in Grün und wirst nicht einmal nass.",
	"witchhouse": "Hier wohnt eine, die mehr Hüte hat als Haare.",
	"baubles": "Ich hänge sonst am Baum, heute sitzt du in mir.", "cookietin": "In mir liegt sonst Süßes mit Streuseln, heute drehst du dich darin.", "hopdeer": "Meine Nase leuchtet rot, und auf meinem Rücken ist Platz für sechs.",
	"jackbox": "Deckel auf, und schon springst du hoch.", "xmaspyr": "Drei Teller übereinander, und oben dreht sich ein Flügelrad.", "nutcracker": "Ich habe starke Zähne, einen hohen Hut und stehe immer stramm.",
	"bellswing": "Ich bin aus Gold und mache Bim und Bam.", "toytrain": "Mein Lokführer trägt einen weißen Bart und eine rote Mütze.", "cocoaride": "In mir schwimmst du durch etwas Warmes, Braunes, Süßes.",
	"santahouse": "Hier brennt das ganze Jahr Licht, damit am Ende alles fertig wird.",
	"xsled": "Ich habe Kufen, aber Schnee brauche ich keinen.", "xtop": "Ich drehe mich um mich selbst und fahre trotzdem geradeaus.", "xcane": "Ich bin rot und weiß, oben krumm, und du hängst an mir.",
	"donnerechse": "Erst rummst es, dann sause ich los, mit Hörnern voraus.",
	"coaster": "Klack, klack, klack den Berg hinauf, und dann: Hui!", "slide": "Rauf geht es zu Fuß, runter auf dem Po.",
	"cups": "In mir sitzt sonst Tee, heute sitzt du drin.", "bumper": "Hier darfst du rempeln, und keiner schimpft.", "ghost": "Huhu! In diesem Haus wohnt niemand Lebendiges.", "bees": "Summ, summ, summ: Wir fliegen immer im Kreis herum.",
	"octo": "Ich habe acht Arme und in jedem sitzt jemand.", "space": "Zehn, neun, acht … fast bis zu den Sternen!", "volcano": "Vorsicht, gleich blubbert es ganz oben heraus!", "carpet": "Auf mir liegt man sonst, hier fliegt man.",
	"cactus": "Ich bin grün, habe Stacheln und hüpfe trotzdem vor Freude.", "snake": "Zisch! Spielt einer Flöte, tanze ich im Kreis.", "funnel": "In einem Krug drehst du dich hinunter in den Sand.",
	"oasis": "Hier fährst du Boot, und ringsum ist nur Wüste.", "fennek": "In meiner Höhle wohnen kleine Füchse mit riesigen Ohren.", "caravan": "Ich habe Höcker und schaukle dich durch den Sand.",
	"scarab": "Sechs Beine, glänzende Flügel, und auf mir darfst du reiten.", "genie": "Reib an mir, dann wohnst du kurz in Rauch und Gold.", "pyramid": "Unten breit und oben spitz, und du saust an mir hinunter.",
	"husky": "Wir haben vier Pfoten, blaue Augen und ziehen dich über den Schnee.", "angler": "Ein dicker Kerl mit langen Zähnen hat dich am Haken.", "skate": "Auf dünnen Kufen drehen wir große Achten.",
	"polar": "Weiß, riesig und brummig, und trotzdem darfst du vor seinem Bauch schaukeln.", "snowtower": "Ich trage Hut und Karottennase, und mein Schal nimmt dich mit nach oben.", "skilift": "Setz dich, lass die Füße baumeln und schau den Berg von oben an.",
	"aurora": "Mit leisen Flügeln trage ich dich in bunte Lichter am Himmel.", "iglu": "Mein Haus ist aus Schnee, und drinnen wird getanzt.", "bob": "Bauch rein, Kopf runter: Ab durch den Eiskanal!",
	"ape": "Gelb und krumm rolle ich auf Schienen, und vorn sitzt einer mit Schwanz.", "croc": "Ich habe viele Zähne und trage dich trotzdem brav übers Wasser.", "falls": "Erst ganz langsam hinauf, dann platsch!",
	"toucan": "Mein Schnabel ist fast so lang wie ich, und ich fliege mit dir um den Baum.", "jumbo": "Große Ohren, lange Nase, und gleich wirst du nass.", "chameleon": "Eben war ich noch grün, jetzt bin ich orange.",
	"treetop": "In mir schlüpfen sonst Küken, heute fahre ich dich nach oben.", "temple": "Aus Stein gebaut und voller Augen, und drinnen trommeln Frösche.", "zip": "An mir schwingt sich, wer hoch durch die Bäume will.", "lily": "Quak, quak, hopp! Auf meinem Blatt sitzt du trocken.",
	"lambs": "Zähl uns, wenn du nicht einschlafen kannst. Wir hüpfen!", "windmill": "Ich brauche nur Wind und Papier, schon fliegst du im Kreis.", "moonlift": "Nachts leuchte ich, heute bin ich ein Schiffchen.",
	"airship": "Ich bin dick, gestreift und leichter als Luft.", "unicorns": "Wir haben ein Horn, eine bunte Mähne und laufen auf dem Regenbogen.", "storm": "Erst hell, dann laut: Rummms!",
	"drake": "Ich habe Flügel, Hörner und ein Herz am Schwanz.", "dreamland": "Du findest mich unter der Bettdecke, sobald du die Augen zumachst.", "moby": "Durch meinen Bauch fährst du, und trotzdem hab ich keinen Hunger.",
	"seahorses": "Ich heiße wie ein Reittier, habe aber keine Beine.", "medusa": "Ich habe einen Schirm, obwohl es hier unten nie regnet.", "clams": "Wir klappen auf und zu und passen auf etwas Rundes auf.",
	"manta": "Ich habe Flügel und bin doch kein Vogel.", "puffer": "Erst klein, dann kugelrund, und dann: Pffft!", "kraken": "Mit zwei Armen halte ich dein Schiff, die anderen sechs habe ich frei.",
	"subs": "Ein Boot, das absichtlich untergeht.", "turtles": "Ich trage mein Haus auf dem Rücken, und dich noch dazu.", "wreck": "Früher fuhr ich oben, heute wohnen Krebse in mir.", "trex": "Ich habe riesige Zähne und winzige Ärmchen, und du fährst durch meinen Bauch.", "dinos": "Wir sind seit Millionen Jahren weg und laufen hier trotzdem im Kreis.",
	"pteros": "Ich wohne im Nest, habe einen langen Schnabel und bin doch kein Vogel.", "eggs": "Innen weich, außen hart, und gleich schlüpfst du.", "bronto": "Mein Hals ist länger als dein Haus, und ich trage dich im Körbchen.",
	"horns": "Ich habe drei Hörner und schaukle wie ein Pferdchen.", "geysers": "Erst blubber ich, dann zisch ich, und du hüpfst.", "lavaboat": "Ein Boot, ein Berg, und alles leuchtet orange.",
	"raptors": "Auf zwei Beinen flitzen wir und ziehen dich hinterher.", "fossil": "In mir ist es dunkel, und alle Bewohner klappern ein bisschen.", "comet": "Wünsch dir was, wenn du mich siehst!", "dream": "Weich, weiß und im Dreivierteltakt.",
	"washer": "Schleudergang mit dir mittendrin.", "panda": "Schwarz, weiß und schaukelt.", "ice": "Kalt, süß und nach drei Bissen weg.", "burger": "Zwischen zwei Brötchen passt ganz schön viel.", "drink": "Gegen Durst, mit Strohhalm.",
	"pizza": "Rund wie ein Rad, aber mit Käse.", "popcorn": "Aus klein und hart wird groß und weich: plopp!", "donut": "Das Beste daran hat ein Loch.", "toilet": "Hier will jeder mal hin, wenn es drückt.", "floss": "Eine rosa Wolke am Stiel.",
	"game_strong": "Zeig deine Muskeln: Hau drauf, dann klingelt es!", "game_ducks": "Gelbe Vögel, die sich angeln lassen.", "game_cans": "Ein Ball, ein Turm aus Blech, und es scheppert.",
}

static func _riddles(pk: Park) -> Array:
	var seen := {}
	var o := []
	for b in pk.buildings:
		if RIDDLES.has(b.id) and not seen.has(b.id) and pk.connected(b):
			seen[b.id] = true
			o.push_back(b)
	return o


# --- Was jede Art überschreibt ----------------------------------------------------------------------------

func begin() -> void:
	pass

func step(_dt: float) -> void:
	pass

func line() -> String:
	return ""

## Wohin der Pfeil zeigt, INF: nirgendwohin
func aim() -> Vector3:
	return Vector3.INF

func acts(_o: Array) -> void:
	pass

func did(_what: String, _n: int) -> void:
	pass

func shot(_f: Vector3) -> void:
	pass

func photo(_cam: Camera3D) -> void:
	pass

func rode(_r: Ride, _caught: int, _st: int) -> void:
	pass

func late() -> void:
	play.finish(1, "Fast! Danke für deine Hilfe.")


# --- Gemeinsames ------------------------------------------------------------------------------------------

func tick(dt: float) -> void:
	if giver and is_instance_valid(giver) and giver.goal == Vector3.INF and giver.position.distance_to(play.p.pos) < 7.0:
		giver.look_to(play.p.pos)
	if time >= 0.0:
		time -= dt
		if time < 0.0:
			late()
			return
	step(dt)


func clock(secs: float) -> void:
	time = secs
	full = secs


## Sterne nach übriger Zeit
func rate(gold := 0.35, silver := 0.12) -> int:
	return 3 if time > full * gold else 2 if time > full * silver else 1


func end() -> void:
	for n in _own:
		if is_instance_valid(n):
			n.queue_free()
	_own.clear()
	if giver and is_instance_valid(giver):
		var g := giver
		g.pose = 4
		var tw := g.create_tween()
		tw.tween_interval(2.2)
		tw.tween_callback(func() -> void:
			Fx.puff(play.park, g.position + Vector3.UP * 0.6, Color("fffdf8"))
			g.queue_free())
	if play.p and play.p.held == "ice" and id == "ice":
		play.p.held = ""
		play.p.bites = 0


func put(mesh: String, at: Vector3, s := 1.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = Catalog.mesh(mesh)
	m.material_override = play.park.world.toy
	m.position = at
	m.scale = Vector3.ONE * s
	play.add_child(m)
	_own.push_back(m)
	return m


func figure(who := "gast") -> Actor:
	var a := Actor.new(who) if who != "gast" else Actor.somebody()
	play.add_child(a)
	_own.push_back(a)
	return a


## Wegkacheln in dieser Entfernung, zu Fuß gemessen
func cells(near: int, far: int, from := Vector3.INF) -> Array[Vector2i]:
	var c := Park.cell_of(play.p.pos if from == Vector3.INF else from)
	var o: Array[Vector2i] = []
	if not play.park.is_path(c):
		var bd := 99.0
		var best := c
		for i in Park.N * Park.N:
			if play.park.path[i] and Vector2(Park.at_ix(i) - c).length() < bd:
				bd = Vector2(Park.at_ix(i) - c).length()
				best = Park.at_ix(i)
		c = best
	var d := play.park.dist(c)
	for i in d.size():
		if d[i] >= near and d[i] <= far and play.park.path[i]:
			o.push_back(Park.at_ix(i))
	o.shuffle()
	return o


## Freie Wiese gleich neben einem Weg
func grass(near: int, far: int, from := Vector3.INF) -> Array[Vector3]:
	var o: Array[Vector3] = []
	for c in cells(near, far, from):
		for d in Park.DIRS:
			var q := c + d
			if Park.inside(q) and not play.park.is_path(q) and play.park.building_at(q) == null:
				o.push_back(Park.pos_of(q))
				break
	return o


## Weg von einer Kachel zur anderen
func route(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var o: Array[Vector2i] = [from]
	var c := from
	for i in 120:
		if c == to:
			break
		var n := play.park.step_toward(c, to)
		if n == c:
			break
		c = n
		o.push_back(c)
	return o


func me() -> Vector3:
	return play.p.pos


func near(q: Vector3, r: float) -> bool:
	return Vector2(q.x - me().x, q.z - me().z).length() < r


func say(who: String, text: String) -> void:
	play.p.said.emit(who, text)


# --- Die Arten --------------------------------------------------------------------------------------------

class Hide extends Quest:
	var theo: Actor
	var found := 0
	var _t := 2.5
	var _all := 0.0

	func begin() -> void:
		giver.visible = false
		Fx.puff(play.park, giver.position + Vector3.UP * 0.6, Color("fffdf8"))
		theo = figure("theo")
		_next()

	func _next() -> void:
		var o := grass(5 + level, 12 + level * 2)
		# am liebsten hinter einem Haus oder Baum
		var good := o.filter(func(q: Vector3) -> bool: return Park.DIRS.any(func(d: Vector2i) -> bool: return play.park.building_at(Park.cell_of(q) + d) != null))
		if good.is_empty():
			good = o if not o.is_empty() else [me() + Vector3(4, 0, 0)]
		theo.position = good[0]
		theo.look_to(me())

	func step(dt: float) -> void:
		_t -= dt
		_all += dt
		var d := theo.position.distance_to(me())
		if _t <= 0.0:
			_t = randf_range(3.2, 5.0)
			Sfx.at("giggle", theo.position, 1.0, 1.4)
			theo.pose = 4 if theo.pose == 0 else 0
			if _all > 50.0:                  # dauert es zu lange, verrät er sich
				Fx.puff(play.park, theo.position + Vector3.UP * 1.6, Color("ff9f45"))
				Fx.puff(play.park, theo.position + Vector3.UP * 2.3, Color("ff9f45"))
		if d < 1.6:
			found += 1
			Fx.burst(play.park, theo.position + Vector3.UP, "stars")
			Sfx.own("yay", me(), 0.7)
			play.gain(5)
			if found >= 3:
				play.finish(3 if _all < 75.0 else 2 if _all < 140.0 else 1, "Gefunden! Dreimal!")
			else:
				say("Theo", ["Na so was, du bist gut! Jetzt aber richtig!", "Schon wieder! Einmal noch, bitte!"][found - 1])
				_all += 0.0
				_next()

	func line() -> String:
		var d := theo.position.distance_to(me())
		return Loc.f("Finde Theo: %d von 3. %s", [found, "Er kichert ganz nah!" if d < 7.0 else "Hier irgendwo …" if d < 15.0 else "Weiter weg."])

	func aim() -> Vector3:
		return theo.position if _all > 80.0 + found * 30.0 else Vector3.INF


class Teddy extends Quest:
	var bear: MeshInstance3D
	var got := false
	var _all := 0.0

	func begin() -> void:
		var o := grass(6 + level, 13 + level * 2)
		bear = put("toss_plush", (o[0] if not o.is_empty() else me() + Vector3(5, 0, 5)) + Vector3.UP * 0.25, 1.6)
		giver.pose = 15

	func step(dt: float) -> void:
		_all += dt
		if not got:
			bear.rotation.y += dt
			if near(bear.position, 1.5):
				got = true
				bear.visible = false
				play.p.held = "plush"
				Fx.burst(play.park, bear.position, "hearts", 0.7)
				Sfx.ui("star")
				say("Teddy", "Brumm! Bring mich bitte zurück.")
		elif near(giver.position, 2.0):
			play.p.held = ""
			giver.pose = 0
			play.finish(3 if _all < 60.0 else 2 if _all < 110.0 else 1, "Teddy ist wieder da!")

	func line() -> String:
		if got:
			return Loc.f("Bring den Teddy zurück zu %s.", giver.get_meta("name"))
		var d := bear.position.distance_to(me())
		return Loc.f("Such den Teddy: %s", "Brennend heiß!" if d < 4.0 else "Heiß!" if d < 8.0 else "Warm." if d < 14.0 else "Kühl." if d < 22.0 else "Eiskalt!")

	func aim() -> Vector3:
		return giver.position if got else bear.position if _all > 75.0 else Vector3.INF

	func end() -> void:
		if play.p and play.p.held == "plush" and not got:
			play.p.held = ""
		if giver and is_instance_valid(giver):
			giver.pose = 0
		super()


class Ice extends Quest:
	var friend: Actor

	func begin() -> void:
		var o := cells(12 + level * 2, 24 + level * 3)
		if o.is_empty():
			o = cells(4, 60)
		friend = figure()
		friend.position = Park.pos_of(o[0]) if not o.is_empty() else me() + Vector3(8, 0, 0)
		friend.set_meta("name", Guest.NAMES.pick_random())
		friend.pose = 9
		var way := route(Park.cell_of(giver.position), Park.cell_of(friend.position)).size() * 2.0
		clock(way / (3.0 + level * 0.12) + 7.0)
		_hand()

	func _hand() -> void:
		play.p.held = "ice"
		play.p.size = 3
		play.p.bites = 3
		play.p.meal = {}

	func step(_dt: float) -> void:
		play.p.held = "ice"
		play.p.size = 3
		play.p.bites = 3 if time > full * 0.6 else 2 if time > full * 0.25 else 1
		friend.look_to(me())
		if randf() < 0.02 and time < full * 0.6:
			Fx.crumbs(play.park, me() + Vector3.UP * 0.6, Color("ffb1d5"))
		if near(friend.position, 1.8):
			friend.pose = 4
			play.finish(rate(0.4, 0.15), "Lecker! Noch ganz kalt!" if time > full * 0.4 else "Puh, gerade noch rechtzeitig!")

	func late() -> void:
		play.p.held = ""
		Fx.burst(play.park, me() + Vector3.UP * 0.5, "splash", 0.6)
		say(giver.get_meta("name"), "Platsch, geschmolzen! Komm, hier ist ein neues.")
		clock(full * 1.25)
		_hand()

	func line() -> String:
		return Loc.f("Bring das Eis zu %s!", friend.get_meta("name"))

	func aim() -> Vector3:
		return friend.position


class Race extends Quest:
	var rings: Array[MeshInstance3D] = []
	var i := 0
	var _go := 3.0
	var _was := false

	func begin() -> void:
		var o := cells(22 + level * 2, 44 + level * 4)
		if o.is_empty():
			o = cells(8, 90)
		var way := route(Park.cell_of(me()), o[0]) if not o.is_empty() else ([] as Array[Vector2i])
		var n := mini(8 + level, maxi(2, way.size() / 3))
		for k in n:
			var w := clampi(int((k + 1.0) * (way.size() - 1) / n), 0, way.size() - 1)
			var a := Park.pos_of(way[maxi(0, w - 1)])
			var b := Park.pos_of(way[w])
			var r := put("play_ring", b)
			r.rotation.y = atan2(b.x - a.x, b.z - a.z)
			r.visible = k < 3
			rings.push_back(r)
		_was = play.p.scoot
		play.p.scoot = true
		full = way.size() * 2.0 / 5.2 + 5.0
		say("Fips", "Auf die Plätze, fertig …")

	func step(dt: float) -> void:
		if _go > 0.0:
			_go -= dt
			play.p.move = Vector2.ZERO
			if _go <= 0.0:
				clock(full)
				Sfx.own("whistle", me(), 0.6)
			return
		if play.p.state == Guest.FREE:
			play.p.scoot = true
		if i < rings.size() and near(rings[i].position, 1.75):
			Fx.burst(play.park, rings[i].position + Vector3.UP * 1.4, "stars", 0.8)
			Sfx.tone(mini(i * 2, 15), 0.7)
			rings[i].visible = false
			i += 1
			play.gain(1)
			for k in range(i, mini(i + 3, rings.size())):
				rings[k].visible = true
			if i >= rings.size():
				play.finish(rate(0.28, 0.12), Loc.f("Im Ziel! %.1f Sekunden", (full - time)))

	func late() -> void:
		play.finish(1, "Zeit um, aber toll gefahren!")

	func line() -> String:
		return Loc.f("Gleich geht es los: %d", ceili(_go)) if _go > 0.0 else Loc.f("Ring %d von %d", [mini(i + 1, rings.size()), rings.size()])

	func aim() -> Vector3:
		return rings[i].position if i < rings.size() else Vector3.INF

	func end() -> void:
		if play.p:
			play.p.scoot = _was
		super()


class Dance extends Quest:
	const MOVES := [[4, "jump", "Hüpfen"], [9, "hand", "Winken"], [8, "dance", "Drehen"], [10, "clap", "Klatschen"]]
	var seq: Array[int] = []
	var at := 0                       ## so viele Schritte sind schon nachgetanzt
	var showing := true
	var hint := -1
	var _t := 1.4
	var _k := 0
	var _round := 0
	var _miss := 0

	func begin() -> void:
		play.ui.dance(self)
		_more()

	func _more() -> void:
		_round += 1
		while seq.size() < 2 + _round + mini(1, level / 2):
			seq.push_back(randi() % 4)
		showing = true
		_k = 0
		at = 0
		_t = 1.2

	func step(dt: float) -> void:
		_t -= dt
		if giver.position.distance_to(me()) > 9.0 and showing:
			return
		if showing and _t <= 0.0:
			if hint >= 0:
				hint = -1
				giver.pose = 0
				_t = 0.18
			elif _k < seq.size():
				hint = seq[_k]
				giver.pose = MOVES[hint][0]
				Sfx.tone([0, 2, 4, 7][hint] + 4, 0.7)
				_k += 1
				_t = maxf(0.42, 0.7 - level * 0.05)
			else:
				showing = false
				giver.pose = 0

	## Der Spieler drückt einen Schritt
	func press(m: int) -> void:
		if showing:
			return
		play.p.state = Guest.FREE
		play.p.do_emote(MOVES[m][0], 0.7)
		Sfx.tone([0, 2, 4, 7][m] + 4, 0.8)
		if seq[at] != m:
			_miss += 1
			Sfx.ui("error", 0.5)
			say("Wolke", "Hoppla! Schau noch mal genau hin.")
			showing = true
			_k = 0
			at = 0
			_t = 1.6
			return
		at += 1
		Fx.puff(play.park, me() + Vector3.UP * 1.3, Fx.PARTY[m])
		if at >= seq.size():
			play._cheer(8.0, 8, "music")
			play.gain(3)
			if _round >= 3:
				play.finish(3 if _miss == 0 else 2 if _miss < 3 else 1, "Der ganze Platz tanzt!")
			else:
				_more()

	func line() -> String:
		return "Schau genau zu …" if showing else Loc.f("Jetzt du! Schritt %d von %d", [at + 1, seq.size()])

	func aim() -> Vector3:
		return giver.position if not near(giver.position, 9.0) else Vector3.INF

	func end() -> void:
		play.ui.dance(null)
		giver.pose = 0
		super()


class Tracks extends Quest:
	var prints: Array[MeshInstance3D] = []
	var i := 0
	var chest: MeshInstance3D
	var lid: MeshInstance3D
	var _open := false
	var _all := 0.0

	func begin() -> void:
		var o := cells(16 + level * 2, 34 + level * 3)
		if o.is_empty():
			o = cells(6, 90)
		var way := route(Park.cell_of(giver.position), o[0]) if not o.is_empty() else ([Park.cell_of(me())] as Array[Vector2i])
		for k in range(1, way.size()):
			var a := Park.pos_of(way[k - 1])
			var b := Park.pos_of(way[k])
			for h in 2:
				var m := put("play_print", a.lerp(b, h * 0.5 + 0.25) + Vector3(sin(k * 2.1), 0, cos(k * 1.7)) * 0.25)
				m.rotation.y = atan2(b.x - a.x, b.z - a.z)
				m.visible = false
				prints.push_back(m)
		var end_ := Park.pos_of(way[-1])
		var side := grass(0, 2, end_)
		var q := side[0] if not side.is_empty() else end_
		chest = put("play_chest", q)
		chest.rotation.y = atan2(end_.x - q.x, end_.z - q.z) if q != end_ else 0.0
		lid = put("play_lid", Vector3.ZERO)
		_own.erase(lid)
		lid.reparent(chest, false)
		lid.position = Vector3(0, 0.47, -0.29)
		chest.visible = false

	func step(dt: float) -> void:
		_all += dt
		while i < prints.size() and near(prints[i].position, 2.0):
			i += 1
			Sfx.at("step", me(), 0.5)
		for k in prints.size():
			prints[k].visible = k < i + 6 and k > i - 8
		chest.visible = i > prints.size() - 8
		if _open:
			lid.rotation.x = lerp_angle(lid.rotation.x, -1.9, minf(1.0, dt * 5.0))

	func acts(o: Array) -> void:
		if chest.visible and near(chest.position, 2.4) and not _open:
			o.push_front({"text": "Truhe öffnen", "icon": "gift", "do": open_})

	func open_() -> void:
		if _open:
			return
		_open = true
		Sfx.own("door", me(), 0.7)
		Fx.burst(play.park, chest.position + Vector3.UP * 0.8, "stars")
		var id_: String = ["duck", "pinwheel", "hat1", "hat3", "hat4", "plush", "lolly", "pokal"].pick_random()
		play.p.receive(id_)
		await play.get_tree().create_timer(1.1).timeout
		if play.quest == self:
			play.finish(3 if _all < 45.0 else 2 if _all < 90.0 else 1, Loc.f("In der Truhe: %s!", Catalog.THINGS[id_].name))

	func line() -> String:
		return "Folge den lila Spuren!" if not chest.visible else "Da ist etwas! Öffne die Truhe."

	func aim() -> Vector3:
		return chest.position if chest.visible else prints[i].position if i < prints.size() and _all > 60.0 else Vector3.INF


class Thief extends Quest:
	var thief: Actor
	var hits := 0
	var _rest := 0.0
	var _last := Vector2i(-99, 0)

	func begin() -> void:
		thief = figure("dachs")
		thief.pace = 3.3 + level * 0.12
		var o := cells(4, 8)
		thief.position = Park.pos_of(o[0]) if not o.is_empty() else me() + Vector3(5, 0, 0)
		clock(80.0)

	func step(dt: float) -> void:
		_rest -= dt
		var d := thief.position.distance_to(me())
		if _rest <= 0.0 and d < 1.35:
			hits += 1
			_rest = 1.6
			Fx.burst(play.park, thief.position + Vector3.UP * 0.8, "confetti", 0.6)
			Sfx.own("yay", me(), 0.6)
			play.gain(4)
			if hits >= 3:
				thief.pose = 11
				play.finish(rate(0.45, 0.2), "Erwischt! Alle Bonbons gerettet.")
				return
			thief.goal = Vector3.INF
			thief.position.y = 0.0
		if thief.goal == Vector3.INF:
			var c := Park.cell_of(thief.position)
			var best := c
			var bs := -99.0
			for v in Park.DIRS:
				var q := c + v
				if play.park.is_path(q) and q.y < 40:
					var s := Park.pos_of(q).distance_to(me()) + randf() * 2.4 - (3.0 if q == _last else 0.0)
					if s > bs:
						bs = s
						best = q
			_last = c
			# in Ruhe gelassen, bleibt er frech stehen und wartet
			if d < 9.0 + level or randf() < dt * 0.5:
				thief.walk(Park.pos_of(best))
			else:
				thief.look_to(me())
				thief.pose = 8

		if thief.goal != Vector3.INF:
			thief.pose = 0

	func line() -> String:
		return Loc.f("Fang den Frechdachs: %d von 3", hits)

	func aim() -> Vector3:
		return thief.position if thief.position.distance_to(me()) > 6.0 else Vector3.INF


class Water extends Quest:
	var n := 0
	const NEED := 8

	func begin() -> void:
		clock(60.0 - level * 2.0)

	func did(what: String, k: int) -> void:
		if what == "wet":
			n += k
			play.gain(2)
			if n >= NEED:
				play.finish(rate(), "Alle pitschnass!")

	func acts(o: Array) -> void:
		o.push_front({"text": "Spritzen!", "icon": "droplet", "do": func() -> void:
			if play._toy_t <= 0.0:
				play._toy_t = 0.28
				play.shoot()})

	func line() -> String:
		return Loc.f("Mach Leute nass: %d von %d", [n, NEED])

	func aim() -> Vector3:
		var bd := 60.0
		var best := Vector3.INF
		for g in play.park.crowd.list:
			if g != play.p and not g.hidden and g.state in [Guest.WALK, Guest.QUEUE] and Game.gtime - float(play._wet.get(g, -99.0)) > 6.0 and g.pos.distance_to(me()) < bd:
				bd = g.pos.distance_to(me())
				best = g.pos
		return best if bd > 5.0 else Vector3.INF


class Balloon extends Quest:
	var list: Array[Node3D] = []
	var n := 0
	var _t := 0.0

	func begin() -> void:
		clock(75.0)
		var o := cells(2, 9 + level)
		var hue := [Color("ff6b6b"), Color("ffc93c"), Color("4fc3f7"), Color("7ed957"), Color("b388ff"), Color("ff8ac5")]
		for i in 6:
			var h := Node3D.new()
			h.position = (Park.pos_of(o[i * maxi(1, o.size() / 6) % o.size()]) if not o.is_empty() else me() + Vector3(i, 0, 3)) + Vector3.UP * (1.0 + 0.32 * (i % 4))
			play.add_child(h)
			_own.push_back(h)
			var m := MeshInstance3D.new()
			var s := SphereMesh.new()
			s.radius = 0.27
			s.height = 0.66
			s.radial_segments = 18
			s.rings = 9
			m.mesh = s
			var mt := StandardMaterial3D.new()
			mt.albedo_color = hue[i]
			mt.roughness = 0.25
			m.material_override = mt
			h.add_child(m)
			var c := MeshInstance3D.new()
			var cy := CylinderMesh.new()
			cy.top_radius = 0.008
			cy.bottom_radius = 0.008
			cy.height = 0.8
			c.mesh = cy
			c.position.y = -0.7
			h.add_child(c)
			h.set_meta("y", h.position.y)
			list.push_back(h)

	func step(dt: float) -> void:
		_t += dt
		for i in list.size():
			var h := list[i]
			if not h.visible:
				continue
			h.position += Vector3(sin(_t * 0.5 + i * 2.0), 0, cos(_t * 0.4 + i * 1.3)) * dt * (0.35 + level * 0.05)
			h.position.y = float(h.get_meta("y")) + sin(_t * 1.4 + i) * 0.16
			var top := me().y + 1.25
			if near(h.position, 0.85) and h.position.y - 1.0 < top and h.position.y > me().y:
				h.visible = false
				n += 1
				Fx.burst(play.park, h.position, "stars", 0.6)
				Sfx.tone(n * 2, 0.7)
				play.gain(3)
				if n >= list.size():
					play.finish(rate(0.45, 0.2), "Alle Ballons sind wieder da!")
					return

	func line() -> String:
		return Loc.f("Fang die Ballons: %d von 6. Hüpfen hilft!", n)

	func aim() -> Vector3:
		var bd := 999.0
		var best := Vector3.INF
		for h in list:
			if h.visible and h.position.distance_to(me()) < bd:
				bd = h.position.distance_to(me())
				best = h.position
		return best


class Photo extends Quest:
	var want: Array = []
	var i := 0
	var _all := 0.0

	func begin() -> void:
		var o := Quest._sights(play.park)
		o.shuffle()
		o.sort_custom(func(a: Building, b: Building) -> bool: return a.position.distance_to(me()) < b.position.distance_to(me()))
		o = o.slice(0, 9)
		o.shuffle()
		var seen := {}
		for b: Building in o:
			if not seen.has(b.id) and want.size() < 3:
				seen[b.id] = true
				want.push_back(b)

	func step(dt: float) -> void:
		_all += dt
		while i < want.size() and not is_instance_valid(want[i]):
			i += 1
		if i >= want.size():
			play.finish(3)

	func photo(cam: Camera3D) -> void:
		var b: Building = want[i]
		var c := b.position + Vector3.UP * float(b.def.h) * 0.45
		var size_ := maxf(b.size.x, b.size.y) + float(b.def.h) * 0.5
		if cam.is_position_behind(c) or not cam.is_position_in_frustum(c):
			say("Tante Trudel", Loc.f("Hm, da ist nichts drauf. Dreh dich zu: %s!", b.def.name))
		elif cam.global_position.distance_to(c) > 12.0 + size_ * 2.2:
			say("Tante Trudel", "Das ist ja winzig! Geh näher ran.")
		else:
			i += 1
			Sfx.ui("star")
			play.gain(6)
			if i >= want.size():
				play.finish(3 if _all < 80.0 else 2, "Wunderschöne Bilder!")
			else:
				say("Tante Trudel", "Hach, wie schön!")

	func acts(o: Array) -> void:
		if i < want.size() and is_instance_valid(want[i]) and near(want[i].position, 12.0 + float(want[i].def.h)):
			o.push_front({"text": "Foto machen", "icon": "photo", "do": func() -> void: play.ui.hud._photo()})

	func line() -> String:
		return Loc.f("Fotografiere: %s (%d von %d)", [want[i].def.name, i + 1, want.size()]) if i < want.size() and is_instance_valid(want[i]) else ""

	func aim() -> Vector3:
		return want[i].position if i < want.size() and is_instance_valid(want[i]) and not near(want[i].position, 8.0) else Vector3.INF


class Riddle extends Quest:
	var want: Array = []
	var i := 0
	var _wrong := 0
	var _t := 0.0

	func begin() -> void:
		want = Quest._riddles(play.park)
		want.shuffle()
		want = want.slice(0, 3)
		say("Professor Uhu", Quest.RIDDLES[want[0].id])

	func step(dt: float) -> void:
		_t += dt
		while i < want.size() and not is_instance_valid(want[i]):
			i += 1
			_t = 0.0
		if i >= want.size():
			play.finish(2)

	func acts(o: Array) -> void:
		var best: Building = null
		var bd := 4.6
		for b in play.park.buildings:
			if b.def.cat in ["ride", "shop", "game"]:
				var g := Park.pos_of(b.gate())
				var d := Vector2(g.x - me().x, g.z - me().z).length()
				if d < bd:
					bd = d
					best = b
		if best:
			o.push_front({"text": "Hier ist es!", "icon": "check", "do": guess.bind(best)})

	func guess(b: Building) -> void:
		if b.id == want[i].id:
			i += 1
			_t = 0.0
			Sfx.ui("star")
			Fx.burst(play.park, me() + Vector3.UP * 1.8, "stars")
			play.gain(8)
			if i >= want.size():
				play.finish(3 if _wrong == 0 else 2 if _wrong < 3 else 1, "Du kennst deinen Park!")
			else:
				say("Professor Uhu", Loc.f("Richtig! Nächstes Rätsel: %s", Quest.RIDDLES[want[i].id]))
		else:
			_wrong += 1
			Sfx.ui("error", 0.5)
			say("Professor Uhu", Loc.f("Nein, nicht: %s. Denk noch mal nach!", b.def.name))

	func line() -> String:
		return Loc.f("%d von 3: %s", [i + 1, Quest.RIDDLES[want[i].id]]) if i < want.size() and is_instance_valid(want[i]) else ""

	func aim() -> Vector3:            # nach einer Weile hilft der Pfeil
		return Park.pos_of(want[i].gate()) if i < want.size() and is_instance_valid(want[i]) and _t > 55.0 else Vector3.INF


class Sterne extends Quest:
	var b: Ride
	var _gave := false

	func begin() -> void:
		var o := play.park.buildings.filter(func(x: Building) -> bool: return x is Ride and not x is StageRide and x.is_open() and play.park.connected(x))
		o.sort_custom(func(x: Building, y: Building) -> bool: return x.position.distance_to(me()) < y.position.distance_to(me()))
		b = o.slice(0, 6).pick_random()
		if play.p.money < b.price:
			play.p.money += b.price
			say(giver.get_meta("name"), "Hier ist das Geld für die Fahrt.")

	func step(_dt: float) -> void:
		if play.p.state == Guest.FREE and (not is_instance_valid(b) or not b.is_open()):
			if Quest.fits("ride", play):
				begin()                 # gerade kaputtgegangen: dann eben eine andere
			else:
				play.finish(2)

	func rode(r: Ride, caught: int, st: int) -> void:
		if r != b:
			return
		if caught >= 4:
			play.finish(maxi(1, st), Loc.f("%d Sterne gefangen!", caught))
		else:
			say(giver.get_meta("name"), Loc.f("Nur %d Sterne? Fahr noch mal, du brauchst vier!", caught))
			play.p.money += b.price

	func line() -> String:
		return (Loc.f("Fahr mit: %s und fang vier Sterne", b.def.name)) if is_instance_valid(b) else ""

	func aim() -> Vector3:
		return Park.pos_of(b.gate()) if is_instance_valid(b) else Vector3.INF


class Clean extends Quest:
	var n := 0

	func begin() -> void:
		var o := cells(2, 9)
		for i in mini(6, o.size()):
			play.park.add_litter(o[i], Park.pos_of(o[i]) + Vector3(randf_range(-0.5, 0.5), 0.0, randf_range(-0.5, 0.5)), ["cup", "paper", "peel"][i % 3])

	func did(what: String, k: int) -> void:
		if what == "trash":
			n += k
			if n >= 5:
				play.finish(3, "Blitzblank!")

	func line() -> String:
		return Loc.f("Heb Müll auf: %d von 5", n)

	func aim() -> Vector3:
		var bd := 30.0
		var best := Vector3.INF
		for c: Vector2i in play.park.litter:
			var d := Park.pos_of(c).distance_to(me())
			if d < bd:
				bd = d
				best = Park.pos_of(c)
		return best if bd > 2.5 else Vector3.INF
