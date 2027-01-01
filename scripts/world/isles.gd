class_name Isles
extends RefCounted
## Die neun Länder: Aussehen, Regeln, Preise für die Überfahrt und die Aufgaben auf jeder Insel.

const LIST := ["home", "desert", "snow", "jungle", "cloud", "deep", "dino", "spuk", "xmas"]
## stars, cost: ab wann und für wie viel man dorthin darf. mess: was der Wind auf die Wege weht.
## need: so viel schneller wachsen Bedürfnisse.
const T := {
	"home": {"name": "Heimatinsel", "icon": "island", "stars": 0, "cost": 0, "need": {}, "season": "", "nr": 0,
		"rule": "Hier hat alles angefangen."},
	"desert": {"name": "Sandkorn-Insel", "icon": "desert", "stars": 20, "cost": 30000, "need": {"thirst": 1.9}, "season": "summer", "nr": 1, "mess": "sand",
		"rule": "Es ist heiß! Alle haben doppelt so viel Durst. Sandstürme wehen die Wege zu."},
	"snow": {"name": "Frostnasen-Insel", "icon": "snowland", "stars": 28, "cost": 60000, "need": {"hunger": 1.5}, "season": "winter", "nr": 2, "mess": "snow",
		"rule": "Das Wasser ist gefroren: Hier gibt es keine Wasserbahnen. Kälte macht hungrig."},
	"jungle": {"name": "Lianen-Insel", "icon": "forest", "stars": 36, "cost": 120000, "need": {"toilet": 1.3}, "season": "summer", "nr": 3, "mess": "vine",
		"rule": "Überall wachsen Urwaldbäume. Wo du baust, wird gerodet. Aber Vorsicht: Viel Grün macht alle froh!"},
	"cloud": {"name": "Wolkeninsel", "icon": "cloud", "stars": 44, "cost": 250000, "need": {}, "season": "spring", "nr": 4, "mess": "puff",
		"rule": "Der Boden ist aus weichen Wolken. Hohe Bahnen machen hier viel mehr Spaß."},
	"deep": {"name": "Unterwasserwelt", "icon": "fish", "stars": 52, "cost": 400000, "need": {"hunger": 1.45, "tired": 0.35}, "season": "spring", "nr": 5, "mess": "kelp",
		"rule": "Alle tragen eine Luftblase um den Kopf und schweben: Das macht nicht müde, aber hungrig! Die Strömung spült Algen auf die Wege."},
	"dino": {"name": "Dinoland", "icon": "dino", "stars": 60, "cost": 650000, "need": {"thirst": 1.3, "toilet": 1.25}, "season": "summer", "nr": 6, "mess": "ash",
		"rule": "Hier leben echte Saurier! Der Vulkan pustet manchmal Asche auf die Wege, und wer sich so richtig gruselt, muss schneller aufs Klo."},
	"spuk": {"name": "Halloweenland", "icon": "ghost", "stars": 68, "cost": 1000000, "need": {"hunger": 1.25, "toilet": 1.2}, "season": "summer", "nr": 7, "mess": "candy",
		"rule": "Hier ist immer Halloween! Alle naschen den ganzen Tag, und die frechen Gespenster lassen überall Bonbonpapier fallen."},
	"xmas": {"name": "Weihnachtswunderland", "icon": "gift", "stars": 76, "cost": 1500000, "need": {"hunger": 1.3, "tired": 1.3}, "season": "winter", "nr": 8, "mess": "wrap",
		"rule": "Hier ist jeden Tag Weihnachten! Vom vielen Naschen und Staunen werden alle schneller hungrig und müde. Und die Wichtel lassen beim Auspacken das Geschenkpapier liegen."},
}
const STORM := {"sand": "Ein Sandsturm! Putzi muss die Wege freifegen.", "snow": "Es hat geschneit! Putzi muss die Wege freischaufeln.",
	"vine": "Über Nacht sind Ranken über die Wege gewachsen!", "puff": "Kleine Wölkchen sind auf den Wegen gelandet!", "kelp": "Die Strömung hat Algen auf die Wege gespült!", "ash": "Puff! Der Vulkan hat Asche auf die Wege gepustet!", "candy": "Hihi! Die Gespenster haben Bonbonpapier auf die Wege geworfen!", "wrap": "Ratsch! Die Wichtel haben ausgepackt. Überall auf den Wegen liegt Geschenkpapier!"}

const MISSIONS := {
	"desert": [
		{"k": "build", "id": "caravan", "need": 1, "reward": 3000, "text": "Baue die Kamelkarawane", "tip": "Willkommen in der Wüste! Unter den Fahrgeschäften findest du etwas ganz Neues. Und siehst du den Kaktus? Der hüpft!"},
		{"k": "drinks", "need": 4, "reward": 2500, "text": "Hab 4 Buden mit etwas zu trinken", "tip": "Limo, Dattelmilch, Minztee und Obst löschen den Durst. Und hör mal, die Flöte: Der Schlangentanz ist jetzt da!"},
		{"k": "guests", "need": 120, "reward": 4000, "text": "Hab 120 Besucher auf einmal auf der Insel", "tip": "Neu für dich: der Skarabäus-Ritt! Viele verschiedene Bahnen locken Leute in die Wüste."},
		{"k": "ridekinds", "need": 6, "reward": 5000, "text": "Hab 6 verschiedene Fahrgeschäfte", "tip": "Reib mal an der Wunderlampe und dreh dich im Sandwirbel, beide sind neu! Danach wartet eine Überraschung, die fliegen kann."},
		{"k": "build", "id": "carpet", "need": 1, "reward": 6000, "text": "Baue den Fliegenden Teppich", "tip": "Du hast den Teppich freigeschaltet! Du findest ihn bei „Hoch hinaus“. Und die Oasenboote schaukeln auch schon."},
		{"k": "deco", "need": 40, "reward": 5000, "text": "Mach die Wüste bunt: 40 Stück Deko", "tip": "Die Pyramidenbahn ist da! Und pssst: In der Düne wohnen Fenneks. Mit Kakteen und Brunnen wird das hier eine richtige Oase."},
		{"k": "mood", "need": 88, "with": 90, "reward": 8000, "text": "90 Besucher und 88 % gute Laune", "tip": "Saubere Wege und kurze Schlangen helfen."},
		{"k": "guests", "need": 200, "reward": 15000, "text": "Hab 200 Besucher auf einmal auf der Insel", "tip": "Das letzte Ziel in der Wüste!"},
	],
	"snow": [
		{"k": "build", "id": "bob", "need": 1, "reward": 4000, "text": "Baue den Eisbob", "tip": "Brrr! Hier ist immer Winter. Der Eisbob wartet bei den Schienen, und die Huskys scharren schon mit den Pfoten!"},
		{"k": "food", "need": 5, "reward": 4000, "text": "Hab 5 Buden mit etwas zu essen", "tip": "Kälte macht hungrig! Eine Waffel und eine heiße Suppe tun jetzt gut. Und Walter Walross hat seine Angeln ausgepackt."},
		{"k": "hotels", "need": 1, "reward": 5000, "text": "Baue eine warme Unterkunft", "tip": "Ein Iglu, eine Hütte oder ein Eisschloss? Du kannst jetzt auch den Schlittschuhreigen bauen."},
		{"k": "ridekinds", "need": 7, "reward": 6000, "text": "Hab 7 verschiedene Fahrgeschäfte", "tip": "Neu für dich: Opa Eisbär mit seiner Schaukel und der Schneemannturm. Danach tanzen die Eisschollen!"},
		{"k": "build", "id": "floe", "need": 1, "reward": 7000, "text": "Baue die Tanzenden Schollen", "tip": "Der Eisbär ist da! Du findest ihn bei „Rundherum“. Und der Skilift schwebt jetzt über die Gipfel."},
		{"k": "clean", "need": 60, "reward": 7000, "text": "Lass 60 Schneehaufen wegfegen", "tip": "Mehr Putzis schaffen es schneller. Schau mal: Das Nordlicht ist aufgegangen, und im Iglu brennt Licht!"},
		{"k": "levels", "need": 2, "reward": 12000, "text": "Bring 2 Gebäude auf Mega", "tip": "Mega-Bahnen leuchten im Schnee besonders schön."},
		{"k": "guests", "need": 205, "reward": 20000, "text": "Hab 205 Besucher auf einmal auf der Insel", "tip": "Das letzte Ziel im Schnee!"},
	],
	"jungle": [
		{"k": "build", "id": "zip", "need": 1, "reward": 6000, "text": "Baue die Lianenbahn", "tip": "Uff, ganz schön zugewachsen! Bau einfach los, die Pflanzen machen Platz. Such eine Stelle für die Lianenbahn. Und im Kanal warten schon die Krokodile!"},
		{"k": "shopkinds", "need": 8, "reward": 7000, "text": "Hab 8 verschiedene Buden", "tip": "Kokosnüsse, Mangosaft und Bananenspieße! Hörst du das Trompeten? Die Elefantendusche ist jetzt da."},
		{"k": "mood", "need": 85, "with": 100, "reward": 8000, "text": "100 Besucher und 85 % gute Laune", "tip": "Viel Deko, saubere Wege und kurze Schlangen. Neu für dich: der Chamäleonkreisel. Schau genau hin, welche Farbe er hat!"},
		{"k": "ridekinds", "need": 8, "reward": 8000, "text": "Hab 8 verschiedene Fahrgeschäfte", "tip": "Die Affenbahn und der Wipfelturm sind neu! Danach hüpft etwas Grünes in deinen Park."},
		{"k": "build", "id": "lily", "need": 1, "reward": 9000, "text": "Baue den Seerosenhüpfer", "tip": "Quak! Du findest ihn bei „Rundherum“. Und wer sich traut, stürzt sich jetzt den Wasserfall hinunter."},
		{"k": "deco", "need": 200, "reward": 10000, "text": "Behalte 200 Bäume und Pflanzen", "tip": "Bau nicht alles zu. Die Tukane fliegen los, und im Tempel haben tausend Augen geblinzelt. Schau mal nach!"},
		{"k": "world", "need": 4, "reward": 15000, "text": "Bring eine Themenwelt auf 4 Sterne", "tip": "Der Dschungeltempel passt hier besonders gut hin."},
		{"k": "guests", "need": 205, "reward": 30000, "text": "Hab 205 Besucher auf einmal auf der Insel", "tip": "Das letzte Ziel im Dschungel!"},
	],
	"cloud": [
		{"k": "build", "id": "comet", "need": 1, "reward": 9000, "text": "Baue die Sternschnuppe", "tip": "Wir sind im Himmel! Je höher eine Bahn, desto lieber mögen die Leute sie hier. Und schau, die Schäfchen hüpfen schon los!"},
		{"k": "group", "id": "high", "need": 4, "reward": 12000, "text": "Baue 4 Bahnen, die hoch hinausgehen", "tip": "Mondlift, Windradflug und Luftschiffschaukel sind neu für dich, und hier oben machen sie noch viel mehr Spaß."},
		{"k": "travel", "need": 2, "reward": 12000, "text": "Schaffe 2 neue Anreisewege", "tip": "Zum Beispiel Hafen, Hangar oder Luftschiff. Hörst du das Wiehern? Zehn Einhörner warten auf ihr Karussell!"},
		{"k": "ridekinds", "need": 10, "reward": 15000, "text": "Hab 10 verschiedene Fahrgeschäfte", "tip": "Oh, da donnert es! Keine Angst, Blitz und Donner ist nur deine neue Bahn. Danach tanzen die Wolken."},
		{"k": "build", "id": "dream", "need": 1, "reward": 15000, "text": "Baue den Wolkenwalzer", "tip": "Du findest ihn bei „Rundherum“."},
		{"k": "levels", "need": 5, "reward": 30000, "text": "Bring 5 Gebäude auf Mega", "tip": "Der Himmel soll leuchten! Der Drache ist gelandet, und unter der Bettdecke beginnt das Traumland."},
		{"k": "mood", "need": 92, "with": 150, "reward": 30000, "text": "150 Besucher und 92 % gute Laune", "tip": "Der schönste Park der Welt braucht glückliche Leute."},
		{"k": "guests", "need": 210, "reward": 60000, "text": "Hab 210 Besucher auf einmal auf der Insel", "tip": "Das letzte Ziel hier oben. Danach gehört dir der Himmel! Und tief unten im Meer blubbert schon etwas …"},
	],
	"deep": [
		{"k": "build", "id": "moby", "need": 1, "reward": 15000, "text": "Baue die Walbahn", "tip": "Blubb! Wir sind unter Wasser! Keine Angst, jeder bekommt eine Luftblase um den Kopf. Der große Wal wartet schon auf dich, und die Seepferdchen sind gesattelt!"},
		{"k": "food", "need": 6, "reward": 15000, "text": "Hab 6 Buden mit etwas zu essen", "tip": "Schwimmen macht hungrig! Der Quallenlift und der Perlentanz sind neu für dich."},
		{"k": "guests", "need": 130, "reward": 18000, "text": "Hab 130 Besucher auf einmal unter Wasser", "tip": "Schau mal nach oben, da segelt etwas! Du kannst jetzt den Rochenflug bauen."},
		{"k": "ridekinds", "need": 10, "reward": 20000, "text": "Hab 10 verschiedene Fahrgeschäfte", "tip": "Piks! Der Kugelfisch pustet sich auf, und die Krake hat ein kleines Schiff gefunden. Danach heißt es: Luke zu!"},
		{"k": "build", "id": "subs", "need": 1, "reward": 22000, "text": "Baue die Tauchboot-Reise", "tip": "Du findest sie bei den Schienen. Und die Schildkröten kennen eine Strömung, die euch trägt."},
		{"k": "clean", "need": 90, "reward": 25000, "text": "Lass 90 Algenhaufen wegfegen", "tip": "Mehr Putzis schaffen es schneller. Und stell dir vor: Auf dem Grund liegt ein versunkenes Schiff! Was wohl darin ist?"},
		{"k": "world", "need": 5, "reward": 40000, "text": "Bring eine Themenwelt auf 5 Sterne", "tip": "Die Unterwasserstadt passt hier besonders gut hin."},
		{"k": "guests", "need": 215, "reward": 80000, "text": "Hab 215 Besucher auf einmal unter Wasser", "tip": "Das letzte Ziel hier unten. Danach gehört dir das ganze Meer! Spürst du das? Da stampft etwas ganz Großes …"},
	],
	"dino": [
		{"k": "build", "id": "trex", "need": 1, "reward": 20000, "text": "Baue den T-Rex-Express", "tip": "Roaaar! Keine Angst, der tut nichts, der will nur spielen. Bau die Bahn, die mitten durch sein Maul fährt! Und das Dino-Karussell ist auch schon da."},
		{"k": "shopkinds", "need": 9, "reward": 20000, "text": "Hab 9 verschiedene Buden", "tip": "Dinos gucken macht hungrig und durstig! Neu für dich: der Flugsaurierflug und der Eiertanz. Hörst du es knacken?"},
		{"k": "guests", "need": 140, "reward": 24000, "text": "Hab 140 Besucher auf einmal im Dinoland", "tip": "Sein Hals ist so lang wie ein Haus! Der Langhalslift hebt dich bis in die Baumkronen."},
		{"k": "ridekinds", "need": 11, "reward": 26000, "text": "Hab 11 verschiedene Fahrgeschäfte", "tip": "Es zischt und blubbert! Bei den Geysiren wird gehüpft, und das Dreihorn schaukelt schon. Danach wird es richtig heiß."},
		{"k": "build", "id": "lavaboat", "need": 1, "reward": 30000, "text": "Baue die Lavafahrt", "tip": "Du findest sie bei den Wasserbahnen. Die Boote sind aus Stein, da wird keiner nass! Und die Flitzer scharren schon mit den Krallen."},
		{"k": "clean", "need": 110, "reward": 32000, "text": "Lass 110 Aschehaufen wegfegen", "tip": "Mehr Putzis schaffen es schneller. Und in der Knochenhöhle hat jemand geniest! Ob da noch einer wohnt?"},
		{"k": "levels", "need": 7, "reward": 50000, "text": "Bring 7 Gebäude auf Mega", "tip": "Mega-Bahnen findet sogar der T-Rex riesig."},
		{"k": "guests", "need": 220, "reward": 100000, "text": "Hab 220 Besucher auf einmal im Dinoland", "tip": "Das letzte Ziel hier. Danach bist du der König der Saurier! Und hinter dem Vulkan kichert schon ein Kürbis …"},
	],
	"spuk": [
		{"k": "build", "id": "brooms", "need": 1, "reward": 26000, "text": "Baue den Hexenbesenflug", "tip": "Buh! Haha, hast du dich erschreckt? Hier sind alle Gespenster nett. Bau zuerst den Hexenbesenflug! Und im Hexenkessel blubbert es auch schon."},
		{"k": "food", "need": 7, "reward": 26000, "text": "Hab 7 Buden mit etwas zu essen", "tip": "Süßes oder Saures? Süßes natürlich! Neu für dich: die Buckelkatze und das Gespensterhüpfen."},
		{"k": "guests", "need": 150, "reward": 30000, "text": "Hab 150 Besucher auf einmal im Halloweenland", "tip": "Acht Beine und in jedem sitzt jemand! Die Spinne Spinni hat ihr Karussell geöffnet."},
		{"k": "ridekinds", "need": 12, "reward": 32000, "text": "Hab 12 verschiedene Fahrgeschäfte", "tip": "Der Hexenturm reckt sich in den Himmel, und die Fledermäuse schaukeln kopfüber. Danach fährt ein ganz besonderer Zug ein."},
		{"k": "build", "id": "ghosttrain", "need": 1, "reward": 36000, "text": "Baue den Gespensterexpress", "tip": "Du findest ihn bei den Schienen. Er fährt mitten durch einen Riesenkürbis! Und in den Badewannen geht es jetzt durch den grünen Schleim."},
		{"k": "clean", "need": 130, "reward": 38000, "text": "Lass 130 Haufen Bonbonpapier wegfegen", "tip": "Mehr Putzis schaffen es schneller. Und schau mal: Im Hexenhaus brennt Licht! Drinnen kocht jemand Suppe."},
		{"k": "levels", "need": 9, "reward": 60000, "text": "Bring 9 Gebäude auf Mega", "tip": "Mega-Bahnen leuchten hier heller als der Mond."},
		{"k": "guests", "need": 230, "reward": 130000, "text": "Hab 230 Besucher auf einmal im Halloweenland", "tip": "Das letzte Ziel hier. Danach gehört dir ganz Halloween! Hörst du die Glöckchen? Da klingelt noch etwas in der Ferne …"},
	],
	"xmas": [
		{"k": "build", "id": "baubles", "need": 1, "reward": 34000, "text": "Baue den Kugelflug", "tip": "Hörst du die Glöckchen? Hier ist jeden Tag Weihnachten! Bau zuerst den Kugelflug. Und in der Plätzchendose dreht sich auch schon alles."},
		{"k": "food", "need": 8, "reward": 34000, "text": "Hab 8 Buden mit etwas zu essen", "tip": "Mmh, hier duftet es nach Plätzchen! Neu für dich: das große Rentier Rosine und die Springgeschenke."},
		{"k": "guests", "need": 160, "reward": 38000, "text": "Hab 160 Besucher auf einmal im Weihnachtswunderland", "tip": "Drei Stockwerke, und alle drehen sich! Die Weihnachtspyramide ist fertig."},
		{"k": "ridekinds", "need": 13, "reward": 42000, "text": "Hab 13 verschiedene Fahrgeschäfte", "tip": "Der Nussknackerturm steht stramm, und die große Glocke läutet dich durch die Luft. Danach pfeift ein ganz besonderer Zug."},
		{"k": "build", "id": "toytrain", "need": 1, "reward": 46000, "text": "Baue den Spielzeugexpress", "tip": "Du findest ihn bei den Schienen. Er fährt mitten durch einen Berg aus Geschenken! Und nebenan treiben Marshmallows durch warmen Kakao."},
		{"k": "clean", "need": 150, "reward": 48000, "text": "Lass 150 Haufen Geschenkpapier wegfegen", "tip": "Mehr Putzis schaffen es schneller. Und schau mal: Beim Weihnachtsmann ist die Tür offen! Er zeigt dir sein ganzes Haus."},
		{"k": "levels", "need": 10, "reward": 75000, "text": "Bring 10 Gebäude auf Mega", "tip": "Mega-Bahnen glitzern hier wie der Stern auf dem Christbaum."},
		{"k": "guests", "need": 240, "reward": 160000, "text": "Hab 240 Besucher auf einmal im Weihnachtswunderland", "tip": "Das letzte Ziel hier. Danach steht dein Name auf der goldenen Liste vom Weihnachtsmann!"},
	],
}


static func now() -> Dictionary:
	return T[Game.isle]


static func need(what: String) -> float:
	return float(now().need.get(what, 1.0))


## Warum darf das hier nicht stehen? "" heißt erlaubt.
## Welche Bahnen der Heimatinsel es in einem Land auch gibt. Fehlt ein Land hier, sind (noch) alle erlaubt.
const HERE := {"desert": ["coaster", "ferris", "carousel", "cups", "bumper", "train", "slide", "fun", "stage", "puppet"],
	"snow": ["coaster", "ferris", "carousel", "cups", "bumper", "train", "slide", "fun", "stage", "puppet"],
	"jungle": ["coaster", "ferris", "carousel", "cups", "bumper", "train", "slide", "fun", "stage", "puppet", "flume", "raft"],
	"cloud": ["coaster", "ferris", "cups", "bumper", "train", "slide", "fun", "stage", "puppet"],
	"deep": ["coaster", "ferris", "cups", "bumper", "train", "slide", "fun", "stage", "puppet"],
	"dino": ["coaster", "ferris", "cups", "bumper", "train", "slide", "fun", "stage", "puppet"],
	"spuk": ["coaster", "ferris", "cups", "bumper", "train", "slide", "ghost", "fun", "stage", "puppet"],
	"xmas": ["coaster", "ferris", "carousel", "cups", "bumper", "train", "slide", "fun", "stage", "puppet"]}


## "auf der Wolkeninsel", aber "in der Unterwasserwelt"
static func where(id: String) -> String:
	return Loc.f({"deep": "in der %s", "dino": "im %s", "spuk": "im %s", "xmas": "im %s"}.get(id, "auf der %s") as String, str(T[id].name))


static var old := false             ## ein geteilter Park von früher wird aufgebaut: seine Bahnen dürfen bleiben

static func forbids(id: String) -> String:
	if Tour.forbids(id) != "":
		return Tour.forbids(id)
	var d := Catalog.item(id)
	if d.has("isle") and d.isle != Game.isle:
		return Loc.f("%s gibt es nur %s!", [d.name, where(d.isle)])
	if d.cat == "ride" and not d.has("isle") and not old and HERE.has(Game.isle) and not id in HERE[Game.isle]:
		return Loc.f("%s gibt es hier nicht. Dafür hat jedes Land eigene Bahnen!", d.name)
	if Game.isle == "snow" and Catalog.item(id).get("group", "") == "water":
		return "Hier friert das Wasser ein!"
	if Game.isle == "cloud" and id in ["travel_bus_"]:
		return "Bis zu den Wolken reicht keine Brücke!"
	return ""


## Urwald: Bäume stehen schon überall, nur vor dem Tor nicht.
static func plant(park: Park) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var a := Park.area
	for i in 820:
		var c := a.position + Vector2i(rng.randi_range(0, a.size.x - 1), rng.randi_range(0, a.size.y - 1))
		if c.y > 27 and absi(c.x * 2 - 39) < 16 or sin(c.x * 0.4 + 1.0) * cos(c.y * 0.33) + rng.randf() < 0.32:
			continue
		var id: String = ["palm", "tree", "fern", "bamboo", "palm", "bloom", "fern"][i % 7]
		if park.building_at(c) == null and not park.is_path(c):
			park.place(id, c, rng.randi_range(0, 3), true)


## Was eine wartende Insel jeden Tag schickt.
static func income(d: Dictionary) -> int:
	return int(d.get("income", 0))


## Gewinn der letzten Tage, davon kommt später ein Viertel als Post.
static func worth(history: Array) -> int:
	var sum := 0.0
	var n := 0
	for h: Dictionary in history.slice(-3):
		for k: String in h.get("in", {}):
			sum += float(h["in"][k]) if k != "post" else 0.0
		for k: String in h.get("out", {}):
			sum -= float(h["out"][k]) if k in ["wages", "upkeep"] else 0.0
		n += 1
	return clampi(int(snappedf(sum / maxi(1, n) * 0.25, 50.0)), 500, 15000)
