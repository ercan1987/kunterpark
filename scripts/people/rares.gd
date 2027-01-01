class_name Rares
extends RefCounted
## Seltene Besucher fürs Album. Jeder taucht nur auf, wenn der Park etwas Bestimmtes bietet.

## Name, Bild, Hut, Shirt, Größe, Hinweis, Spruch
const LIST := {
	"mia": ["Geburtstagskind Mia", "party", 0, "ff7fb0", 0.82, "Kommt manchmal einfach so vorbei.", "Heute werde ich sieben! Oder acht?"],
	"soufle": ["Sternekoch Soufflé", "burger", 7, "ffffff", 1.12, "Mag Parks mit 10 verschiedenen Buden.", "Mmh! Diese Pommes sind ein Gedicht."],
	"kruemel": ["Käpt'n Krümel", "pirate", 8, "d8443c", 1.1, "Sucht eine Piratenwelt mit 2 Sternen.", "Arrr! Wo ist hier der Schatz?"],
	"luna": ["Astronautin Luna", "space", 9, "f4f6ff", 1.06, "Landet in einer Weltallwelt mit 2 Sternen.", "Hier ist die Schwerkraft viel lustiger."],
	"tilda": ["Forscherin Tilda", "search", 10, "c9a46a", 1.08, "Erforscht Dschungelwelten mit 2 Sternen.", "Psst! Ich beobachte ein seltenes Müllmonster."],
	"flimmer": ["Fee Flimmer", "fairy", 11, "d9a8ff", 0.72, "Flattert in Märchenwelten mit 2 Sternen.", "Du hast drei Wünsche frei. Nein, zwei."],
	"schlapp": ["Spion Schlapphut", "detective", 12, "6b7080", 1.12, "Schleicht an Wettbewerbstagen herum.", "Ich? Ein Spion? Ich bin nur ein Busch."],
	"dennis": ["Dino-Dennis", "egg", 13, "6fcf6a", 0.84, "Liebt Parks mit 2 Dinos.", "Roaaar! Das heißt: Guten Tag!"],
	"blech": ["Roboter B-33", "robot", 14, "b9c6d8", 1.0, "Lädt sich nachts an Mega-Gebäuden auf.", "Piep. Zuckerwatte ist unlogisch. Noch eine, bitte."],
	"wolle": ["Wikinger Wolle", "ship", 15, "8a5a3c", 1.2, "Sein Boot ist ein Super-Schaukelwal.", "Skol! Darf der Wal mit nach Hause?"],
	"hagebutte": ["Hexe Hagebutte", "pumpkin", 5, "6b46b8", 1.04, "Reitet im Herbst herbei.", "Mein Besen steht im Halteverbot."],
	"willi": ["Wichtel Willi", "xmas", 6, "2f9e5f", 0.56, "Kommt, wenn Schnee liegt.", "Ich bin nicht klein, der Park ist groß!"],
	"rosalie": ["Riesin Rosalie", "heart", 3, "ff9fcf", 1.75, "Braucht Trubel: 150 Besucher auf einmal.", "Entschuldigung, ist da unten noch Platz?"],
	"knuddel": ["König Knuddel", "crown", 2, "c8384f", 1.1, "Wohnt nur im Schlosshotel.", "Wir sind entzückt! Wer hat Unsere Krone gesehen?"],
	"zwinker": ["Zauberer Zwinker", "wand", 1, "3a56c8", 1.14, "Will auf einer Showbühne auftreten.", "Simsalabim! Hoppla, wo ist mein Schuh?"],
	"rudi": ["Regenfrosch Rudi", "rain", 16, "58c06a", 0.9, "Hüpft nur bei Regen durch den Park.", "Quak! Endlich mal schönes Wetter."],
	"samira": ["Sandkatze Samira", "desert", 17, "e8b56a", 0.92, "Lebt auf der Sandkorn-Insel.", "Miau. Das größte Katzenklo der Welt!"],
	"flocke": ["Eisprinz Flocke", "snowland", 18, "a9dcff", 1.04, "Lebt auf der Frostnasen-Insel.", "Nicht umarmen, sonst schmelze ich."],
	"banjo": ["Affe Banane", "jungle", 19, "9a6240", 0.86, "Lebt auf der Lianen-Insel.", "Uh uh! Hast du die Bananen gesehen?"],
	"maeh": ["Wolkenschaf Mäh", "cloud", 20, "fffaf2", 0.9, "Lebt auf der Wolkeninsel.", "Mäh! Hier oben ist das Gras aus Zucker."],
	"urs": ["Knochenforscher Urs", "dino", 22, "c9a06a", 1.1, "Forscht im Dinoland.", "Ich sammle alte Knochen. Meine eigenen knacken auch schon."],
	"kicher": ["Graf Kicherzahn", "bat", 23, "5b3f9a", 1.08, "Wohnt im Halloweenland.", "Ich beiße nur in Tomaten. Und in Pizza. Und in Zuckeräpfel."],
	"zimt": ["Frau Zimtstern", "donut", 24, "d9975a", 1.06, "Backt im Weihnachtswunderland.", "Mein Hut ist frisch gebacken. Nur eine Ecke fehlt. Hups!"],
	"perla": ["Nixe Perla", "fish", 21, "3fb8b0", 1.02, "Lebt in der Unterwasserwelt.", "Beine! Wie praktisch. Wo kann man die kaufen?"],
}


static func fits(id: String, p: Park) -> bool:
	match id:
		"mia": return true
		"soufle": return p.count_kinds("shop") >= 10
		"kruemel": return _world(p, "pirate")
		"luna": return _world(p, "space")
		"tilda": return _world(p, "jungle")
		"flimmer": return _world(p, "fairy")
		"schlapp": return p.league.on
		"dennis": return p.count("dino") >= 2
		"blech": return Game.day > 0.6 and Game.day < 0.92 and p.buildings.any(func(b: Building) -> bool: return b.level >= 3)
		"wolle": return p.buildings.any(func(b: Building) -> bool: return b.id == "whale" and b.level >= 2)
		"hagebutte": return p.season.now == "autumn"
		"willi": return p.season.now == "winter"
		"rosalie": return Game.guests >= 150
		"knuddel": return p.count("hotel_castle") > 0
		"zwinker": return p.count("stage") > 0
		"rudi": return p.director.weather == "rain"
		"samira": return Game.isle == "desert"
		"flocke": return Game.isle == "snow"
		"banjo": return Game.isle == "jungle"
		"maeh": return Game.isle == "cloud"
		"urs": return Game.isle == "dino"
		"kicher": return Game.isle == "spuk"
		"zimt": return Game.isle == "xmas"
		"perla": return Game.isle == "deep"
	return false


static func _world(p: Park, id: String) -> bool:
	return p.themes.marks.any(func(m: Landmark) -> bool: return m.theme == id and m.stars >= 2)


## Wer könnte jetzt kommen? Noch nicht Entdeckte zuerst.
static func choose(p: Park) -> String:
	var o := LIST.keys().filter(func(k: String) -> bool: return fits(k, p))
	var fresh := o.filter(func(k: String) -> bool: return not Game.album.has(k))
	if not fresh.is_empty() and randf() < 0.8:
		return fresh.pick_random()
	return o.pick_random() if not o.is_empty() else ""


static func dress(g: Guest, id: String) -> void:
	var r: Array = LIST[id]
	g.rare = id
	g.name = r[0]
	g.hat = r[2]
	g.hair_type = 0
	g.shirt = Color(r[3])
	g.scale = r[4]
	g.stay = 260.0
	g.happy = 90.0
	g.umbrella = id != "rudi" and g.umbrella


## Entdeckt! Gibt den Text für die Meldung zurück, leer wenn man ihn heute schon hatte.
static func spot(g: Guest) -> String:
	if g.rare == "" or g.met:
		return ""
	g.met = true
	var first := not Game.album.has(g.rare)
	Game.album[g.rare] = int(Game.album.get(g.rare, 0)) + 1
	Game.count_stat("rares")
	Game.earn(500 if first else 150, "prize")
	g.feel(20.0, "heart")
	if g.rare == "schlapp" and g.park.league.on:
		g.park.league.spy = 0.08
		return "Spion erwischt! Der Gegner verliert 8 % seiner Punkte."
	return Loc.f("%s ist jetzt in deinem Album! +500 Münzen", g.name) if first else Loc.f("%s freut sich, dich wiederzusehen! +150 Münzen", g.name)
