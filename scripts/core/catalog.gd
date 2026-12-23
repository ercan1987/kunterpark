class_name Catalog
extends RefCounted
## Alle baubaren Dinge und ihre Werte. Hier wird die Balance eingestellt.
## w/d = Kacheln (Breite/Tiefe), h = Höhe in m, stars = ab so vielen Sternen frei.

const ITEMS := {
	# Fahrgeschäfte
	"carousel": {"group": "spin", "name": "Tierkarussell", "cat": "ride", "w": 5, "d": 5, "h": 7.0, "cost": 1500, "price": 6, "fun": 42, "thrill": 0.1, "run": 16.0, "draw": 14, "stars": 0,
		"text": "Runde um Runde auf Schnecke, Ente und Hase."},
	"whale": {"group": "high", "name": "Schaukelwal", "cat": "ride", "w": 5, "d": 4, "h": 7.5, "cost": 2200, "price": 8, "fun": 55, "thrill": 0.55, "run": 17.0, "draw": 16, "stars": 0,
		"text": "Ein Wal, der so hoch schaukelt, dass der Bauch kribbelt."},
	"ferris": {"group": "high", "name": "Törtchenrad", "cat": "ride", "w": 5, "d": 3, "h": 10.5, "cost": 3000, "price": 9, "fun": 58, "thrill": 0.2, "run": 22.0, "draw": 18, "stars": 2,
		"text": "Riesenrad mit Törtchen-Gondeln und toller Aussicht."},
	"frog": {"group": "high", "name": "Hüpffrosch", "cat": "ride", "w": 3, "d": 4, "h": 12.0, "cost": 3600, "price": 11, "fun": 66, "thrill": 0.75, "run": 21.0, "draw": 18, "stars": 3,
		"text": "Hüpft den Blumenstängel hoch und plumpst wieder runter."},
	"coaster": {"group": "track", "name": "Rasende Raupe", "cat": "ride", "w": 5, "d": 3, "h": 6.0, "cost": 5000, "price": 14, "fun": 70, "thrill": 0.9, "run": 60.0, "draw": 30, "stars": 4,
		"text": "Achterbahn mit eigener Strecke, Hügeln und Loopings."},
	"slide": {"group": "fun", "name": "Riesenrutsche", "cat": "ride", "w": 3, "d": 4, "h": 11.5, "cost": 1800, "price": 6, "fun": 48, "thrill": 0.35, "run": 20.0, "draw": 13, "stars": 1,
		"text": "Hochklettern und auf der Matte im Kreis nach unten sausen."},
	"cups": {"group": "spin", "name": "Drehtassen", "cat": "ride", "w": 5, "d": 5, "h": 2.6, "cost": 2600, "price": 8, "fun": 54, "thrill": 0.4, "run": 17.0, "draw": 15, "stars": 5,
		"text": "Tassen, die sich drehen, auf einem Teller, der sich dreht."},
	"bumper": {"group": "fun", "name": "Krabbenscooter", "cat": "ride", "w": 5, "d": 5, "h": 4.2, "cost": 4000, "price": 10, "fun": 64, "thrill": 0.6, "run": 24.0, "draw": 19, "stars": 7,
		"text": "Autoscooter! Wenn du mitfährst, lenkst du selbst."},
	"jelly": {"group": "spin", "name": "Quallenflieger", "cat": "ride", "w": 5, "d": 5, "h": 8.6, "cost": 4400, "price": 11, "fun": 67, "thrill": 0.65, "run": 19.0, "draw": 20, "stars": 9,
		"text": "Kettenkarussell unter einer Riesenqualle."},
	"ghost": {"group": "track", "name": "Spukvilla", "cat": "ride", "w": 5, "d": 4, "h": 7.5, "cost": 5200, "price": 12, "fun": 72, "thrill": 0.7, "run": 22.0, "draw": 22, "stars": 12,
		"text": "Gespenster, die gar nicht so böse sind. Buh!"},
	"balloons": {"group": "spin", "name": "Ballonreise", "cat": "ride", "w": 5, "d": 5, "h": 9.0, "cost": 1900, "price": 7, "fun": 50, "thrill": 0.15, "run": 20.0, "draw": 14, "stars": 1,
		"text": "Kleine Heißluftballons steigen auf und kreisen über dem Park."},
	"train": {"group": "track", "name": "Bummelbahn", "cat": "ride", "w": 7, "d": 6, "h": 3.6, "cost": 2400, "price": 7, "fun": 48, "thrill": 0.1, "run": 22.0, "draw": 15, "stars": 2,
		"text": "Tschu-tschu! Durch den Tunnel und um das kleine Dorf."},
	"bus": {"group": "fun", "name": "Verrückter Bus", "cat": "ride", "w": 5, "d": 3, "h": 6.8, "cost": 2300, "price": 8, "fun": 53, "thrill": 0.4, "run": 17.0, "draw": 14, "stars": 3,
		"text": "Der Bus fährt nirgendwohin, aber dafür im Kreis nach oben."},
	"sled": {"group": "spin", "name": "Schlittenfahrt", "cat": "ride", "w": 5, "d": 5, "h": 3.9, "cost": 2700, "price": 9, "fun": 57, "thrill": 0.45, "run": 18.0, "draw": 16, "stars": 4,
		"text": "Mit dem Schlitten über Schneehügel, vorwärts und rückwärts."},
	"giraffe": {"group": "high", "name": "Giraffenturm", "cat": "ride", "w": 3, "d": 4, "h": 12.0, "cost": 3200, "price": 9, "fun": 56, "thrill": 0.2, "run": 24.0, "draw": 16, "stars": 5,
		"text": "Fährt langsam den langen Hals hoch. Von oben sieht man alles!"},
	"bees": {"group": "spin", "name": "Bienenflug", "cat": "ride", "w": 5, "d": 5, "h": 4.6, "cost": 2900, "price": 9, "fun": 58, "thrill": 0.3, "run": 19.0, "draw": 17, "stars": 6,
		"text": "Jede Biene fliegt, wie hoch sie will. Du steuerst deine selbst!"},
	"splash": {"group": "water", "name": "Piratenspritzer", "cat": "ride", "w": 5, "d": 5, "h": 3.2, "cost": 3800, "price": 10, "fun": 62, "thrill": 0.35, "run": 26.0, "draw": 18, "stars": 8,
		"text": "Wasserschlacht im Piratenboot. Triff die Zielscheiben!"},
	"fun": {"group": "fun", "name": "Lachhaus", "cat": "ride", "w": 7, "d": 4, "h": 8.8, "cost": 3400, "price": 9, "fun": 59, "thrill": 0.25, "run": 30.0, "draw": 17, "stars": 9,
		"text": "Wackelplatten, Drehtonne, Zerrspiegel, Bällebad und Rutsche."},
	"octo": {"group": "spin", "name": "Krakenarme", "cat": "ride", "w": 5, "d": 5, "h": 5.0, "cost": 4200, "price": 11, "fun": 66, "thrill": 0.6, "run": 18.0, "draw": 19, "stars": 10,
		"text": "Der Krake hebt und senkt seine Arme. Hui!"},
	"mouse": {"group": "track", "name": "Käsemaus", "cat": "ride", "w": 7, "d": 6, "h": 6.8, "cost": 5600, "price": 13, "fun": 71, "thrill": 0.75, "run": 30.0, "draw": 22, "stars": 11,
		"text": "Kleine Achterbahn mit engen Kurven rund um den Käseberg."},
	"rollpizza": {"group": "fun", "name": "Rollpizza", "cat": "ride", "w": 7, "d": 4, "h": 5.6, "cost": 4300, "price": 11, "fun": 67, "thrill": 0.65, "run": 18.0, "draw": 19, "stars": 13,
		"text": "Eine Pizza rollt die Rampe rauf und runter und dreht sich dabei."},
	"cycle": {"group": "track", "name": "Himmelsräder", "cat": "ride", "w": 7, "d": 5, "h": 5.2, "cost": 3900, "price": 10, "fun": 60, "thrill": 0.3, "run": 25.0, "draw": 17, "stars": 14,
		"text": "Strampeln über den Wolken. Wer fester tritt, ist schneller."},
	"flume": {"group": "water", "name": "Biberbahn", "cat": "ride", "w": 7, "d": 6, "h": 6.6, "cost": 6400, "price": 14, "fun": 75, "thrill": 0.7, "run": 26.0, "draw": 24, "stars": 15,
		"text": "Im Baumstamm den Berg hoch und mit Platsch wieder runter."},
	"washer": {"group": "fun", "name": "Waschtrommel", "cat": "ride", "w": 3, "d": 4, "h": 3.8, "cost": 3600, "price": 11, "fun": 65, "thrill": 0.7, "run": 17.0, "draw": 18, "stars": 16,
		"text": "Alle kleben an der Wand, und dann sinkt der Boden weg!"},
	"disco": {"group": "spin", "name": "Pinguin-Disco", "cat": "ride", "w": 5, "d": 5, "h": 3.2, "cost": 4800, "price": 12, "fun": 69, "thrill": 0.65, "run": 19.0, "draw": 20, "stars": 18,
		"text": "Scheibe dreht, Kreuz dreht, Sitz dreht. Und der Pinguin legt auf."},
	"raft": {"group": "water", "name": "Strudel-Rafting", "cat": "ride", "w": 7, "d": 6, "h": 4.4, "cost": 7200, "price": 15, "fun": 78, "thrill": 0.6, "run": 28.0, "draw": 25, "stars": 20,
		"text": "Runde Boote drehen sich durch die wilde Strömung."},
	"space": {"group": "high", "name": "Weltraumrad", "cat": "ride", "w": 5, "d": 5, "h": 8.6, "cost": 5400, "price": 13, "fun": 74, "thrill": 0.8, "run": 21.0, "draw": 22, "stars": 22,
		"text": "Das Raketenrad stellt sich auf, und keiner fällt raus."},
	"panda": {"group": "high", "name": "Purzelpanda", "cat": "ride", "w": 5, "d": 4, "h": 11.5, "cost": 6000, "price": 14, "fun": 77, "thrill": 0.85, "run": 17.0, "draw": 23, "stars": 24,
		"text": "Der Panda macht oben einen Purzelbaum. Du auch!"},
	"prop": {"group": "high", "name": "Riesenpropeller", "cat": "ride", "w": 5, "d": 3, "h": 10.2, "cost": 5800, "price": 14, "fun": 76, "thrill": 0.9, "run": 19.0, "draw": 22, "stars": 26,
		"text": "Am Ende eines riesigen Flügels einmal rundherum."},
	"volcano": {"group": "high", "name": "Vulkan-Katapult", "cat": "ride", "w": 5, "d": 4, "h": 9.8, "cost": 6800, "price": 16, "fun": 82, "thrill": 0.95, "run": 18.0, "draw": 25, "stars": 28,
		"text": "Drei, zwei, eins … Bumm! Raus aus dem Krater."},
	# Essen
	"ice": {"name": "Eisbude", "cat": "shop", "group": "food", "w": 1, "d": 1, "h": 4.3, "cost": 450, "price": 4, "need": "hunger", "gain": 40, "fun": 9, "litter": 0.35, "draw": 2, "stars": 0, "held": "ice", "dry": 2,
		"text": "Drei Kugeln machen satt und froh."},
	"fries": {"name": "Pommesbude", "cat": "shop", "group": "food", "w": 1, "d": 1, "h": 4.0, "cost": 550, "price": 5, "need": "hunger", "gain": 70, "fun": 6, "litter": 0.45, "draw": 2, "stars": 1, "held": "fries", "dry": 18,
		"text": "Macht richtig satt, aber auch durstig."},
	"pretzel": {"name": "Brezelbude", "cat": "shop", "group": "food", "w": 1, "d": 1, "h": 3.6, "cost": 480, "price": 4, "need": "hunger", "gain": 60, "fun": 5, "litter": 0.3, "draw": 2, "stars": 2, "held": "pretzel", "dry": 14,
		"text": "Knusprig, salzig und groß wie ein Lenkrad."},
	"popcorn": {"name": "Popcornwagen", "cat": "shop", "group": "food", "w": 1, "d": 1, "h": 3.7, "cost": 520, "price": 4, "need": "hunger", "gain": 38, "fun": 9, "litter": 0.6, "draw": 2, "stars": 3, "held": "popcorn", "dry": 14,
		"text": "Alle lieben Popcorn. Leider krümelt es sehr."},
	"fruit": {"name": "Obststand", "cat": "shop", "group": "food", "w": 1, "d": 1, "h": 3.5, "cost": 500, "price": 4, "need": "hunger", "gain": 50, "fun": 6, "litter": 0.15, "draw": 2, "stars": 4, "held": "fruit", "dry": -15, "healthy": true,
		"text": "Gesund! Davon wird keinem schlecht."},
	"donut": {"name": "Donutbude", "cat": "shop", "group": "food", "w": 1, "d": 1, "h": 4.0, "cost": 620, "price": 5, "need": "hunger", "gain": 50, "fun": 11, "litter": 0.35, "draw": 2, "stars": 5, "held": "donut", "dry": 8,
		"text": "Rosa Zuckerguss mit bunten Streuseln."},
	"floss": {"name": "Zuckerwatte", "cat": "shop", "group": "food", "w": 1, "d": 1, "h": 4.4, "cost": 640, "price": 5, "need": "hunger", "gain": 30, "fun": 15, "litter": 0.4, "draw": 2, "stars": 6, "held": "floss", "dry": 10,
		"text": "Eine rosa Wolke zum Essen."},
	"pizza": {"name": "Pizzeria", "cat": "shop", "group": "food", "w": 1, "d": 1, "h": 4.0, "cost": 850, "price": 8, "need": "hunger", "gain": 90, "fun": 10, "litter": 0.4, "draw": 3, "stars": 7, "held": "pizza", "dry": 12,
		"text": "Eine große Ecke für den großen Hunger."},
	"burger": {"name": "Burgerbude", "cat": "shop", "group": "food", "w": 1, "d": 1, "h": 3.9, "cost": 950, "price": 9, "need": "hunger", "gain": 100, "fun": 10, "litter": 0.5, "draw": 3, "stars": 9, "held": "burger", "dry": 14,
		"text": "Macht pappsatt. Danach lieber nicht gleich Achterbahn fahren."},
	# Trinken
	"drink": {"name": "Limobude", "cat": "shop", "group": "drink", "w": 1, "d": 1, "h": 4.2, "cost": 400, "price": 3, "need": "thirst", "gain": 80, "fun": 5, "litter": 0.45, "draw": 2, "stars": 0, "held": "cup", "dry": 0,
		"text": "Gegen Durst. Danach muss man aber mal …"},
	"slush": {"name": "Slush-Bude", "cat": "shop", "group": "drink", "w": 1, "d": 1, "h": 4.4, "cost": 580, "price": 4, "need": "thirst", "gain": 70, "fun": 11, "litter": 0.4, "draw": 2, "stars": 4, "held": "cup", "dry": 0, "hot": true,
		"text": "Eiskalt und blau. An heißen Tagen der Renner."},
	"cocoa": {"name": "Kakaostube", "cat": "shop", "group": "drink", "w": 1, "d": 1, "h": 3.7, "cost": 600, "price": 4, "need": "thirst", "gain": 65, "fun": 10, "litter": 0.3, "draw": 2, "stars": 6, "held": "cup", "dry": 0, "rain": true,
		"text": "Warmer Kakao mit Marshmallows. Toll bei Regen."},
	# Andenken und Spaß
	"balloon": {"name": "Ballonstand", "cat": "shop", "group": "fun", "w": 1, "d": 1, "h": 4.2, "cost": 600, "price": 6, "need": "treat", "gain": 0, "fun": 18, "litter": 0, "draw": 3, "stars": 2, "held": "", "dry": 0,
		"text": "Ein Luftballon macht richtig glücklich."},
	"hat": {"name": "Hutladen", "cat": "shop", "group": "fun", "w": 1, "d": 1, "h": 4.2, "cost": 700, "price": 8, "need": "treat", "gain": 0, "fun": 16, "litter": 0, "draw": 3, "stars": 3, "held": "", "dry": 0,
		"text": "Hasenohren, Zylinder oder Krone?"},
	"shirt": {"name": "T-Shirt-Laden", "cat": "shop", "group": "fun", "w": 1, "d": 1, "h": 3.8, "cost": 900, "price": 12, "need": "treat", "gain": 0, "fun": 18, "litter": 0, "draw": 4, "stars": 5, "held": "", "dry": 0,
		"text": "Neue Farbe, neues Glück. Das teuerste Andenken im Park."},
	"paint": {"name": "Schminkstand", "cat": "shop", "group": "fun", "w": 1, "d": 1, "h": 3.7, "cost": 750, "price": 7, "need": "treat", "gain": 0, "fun": 20, "litter": 0, "draw": 3, "stars": 8, "held": "", "dry": 0,
		"text": "Einmal Tiger, bitte!"},
	"plush": {"name": "Kuscheltierladen", "cat": "shop", "group": "fun", "w": 1, "d": 1, "h": 3.8, "cost": 1000, "price": 11, "need": "treat", "gain": 0, "fun": 24, "litter": 0, "draw": 4, "stars": 10, "held": "plush", "dry": 0,
		"text": "Zum Drücken und Mitnehmen."},
	# Service
	"toilet": {"name": "Klohäuschen", "cat": "shop", "group": "service", "w": 1, "d": 1, "h": 3.2, "cost": 350, "price": 0, "need": "toilet", "gain": 100, "fun": 4, "litter": 0, "draw": 1, "stars": 0, "held": "", "dry": 0,
		"text": "Ganz wichtig! Sonst werden alle zappelig."},
	"info": {"name": "Parkplan", "cat": "shop", "group": "service", "w": 1, "d": 1, "h": 3.6, "cost": 250, "price": 0, "need": "info", "gain": 0, "fun": 8, "litter": 0, "draw": 2, "stars": 2, "held": "", "dry": 0,
		"text": "Wer sich auskennt, läuft weniger und bleibt länger."},
	"umbrella": {"name": "Schirmstand", "cat": "shop", "group": "service", "w": 1, "d": 1, "h": 3.7, "cost": 450, "price": 5, "need": "rain", "gain": 0, "fun": 6, "litter": 0, "draw": 1, "stars": 3, "held": "umbrella", "dry": 0,
		"text": "Bei Regen Gold wert."},
	"firstaid": {"name": "Pflasterhaus", "cat": "shop", "group": "service", "w": 1, "d": 1, "h": 3.6, "cost": 600, "price": 0, "need": "sick", "gain": 0, "fun": 14, "litter": 0, "draw": 1, "stars": 6, "held": "", "dry": 0,
		"text": "Hilft, wenn einem schlecht ist."},
	"atm": {"name": "Sparschwein-Automat", "cat": "shop", "group": "service", "w": 1, "d": 1, "h": 2.9, "cost": 800, "price": 0, "need": "cash", "gain": 0, "fun": 4, "litter": 0, "draw": 2, "stars": 8, "held": "", "dry": 0,
		"text": "Füllt das Taschengeld der Besucher auf."},
	# Spielbuden
	"game_ducks": {"name": "Entenangeln", "cat": "game", "w": 3, "d": 2, "h": 4.6, "cost": 900, "price": 4, "need": "game", "gain": 0, "fun": 14, "win": 0.6, "litter": 0.0, "draw": 5, "stars": 1, "held": "", "dry": 0,
		"text": "Angle dir eine Ente. Im Besuchermodus selbst spielen!"},
	"game_cans": {"name": "Dosenwerfen", "cat": "game", "w": 3, "d": 2, "h": 4.8, "cost": 1100, "price": 5, "need": "game", "gain": 0, "fun": 17, "win": 0.45, "litter": 0.0, "draw": 6, "stars": 4, "held": "", "dry": 0,
		"text": "Alle Dosen runter? Dann gibt es einen Preis."},
	"game_wheel": {"name": "Glücksrad", "cat": "game", "w": 3, "d": 2, "h": 5.3, "cost": 1200, "price": 5, "need": "game", "gain": 0, "fun": 16, "win": 0.5, "litter": 0.0, "draw": 6, "stars": 8, "held": "", "dry": 0,
		"text": "Dreh am Rad und hoffe auf den Hauptgewinn."},
	"game_strong": {"name": "Hau den Lukas", "cat": "game", "w": 3, "d": 2, "h": 7.0, "cost": 1400, "price": 5, "need": "game", "gain": 0, "fun": 19, "win": 0.35, "litter": 0.0, "draw": 7, "stars": 11, "held": "", "dry": 0,
		"text": "Wer haut am stärksten? Kling!"},
	# Deko
	"tree": {"name": "Apfelbaum", "cat": "deco", "w": 1, "d": 1, "h": 2.9, "cost": 40, "beauty": 5, "stars": 0},
	"pine": {"name": "Sternentanne", "cat": "deco", "w": 1, "d": 1, "h": 3.2, "cost": 45, "beauty": 5, "stars": 0},
	"flowers": {"name": "Blumenbeet", "cat": "deco", "w": 1, "d": 1, "h": 0.7, "cost": 35, "beauty": 6, "stars": 0},
	"bin": {"name": "Müllmonster", "cat": "deco", "w": 1, "d": 1, "h": 1.4, "cost": 40, "beauty": 1, "stars": 0},
	"bench": {"name": "Bunte Bank", "cat": "deco", "w": 1, "d": 1, "h": 1.0, "cost": 50, "beauty": 3, "stars": 0},
	"lamp": {"name": "Laterne", "cat": "deco", "w": 1, "d": 1, "h": 2.6, "cost": 50, "beauty": 4, "stars": 0},
	"hedge": {"name": "Heckenhase", "cat": "deco", "w": 1, "d": 1, "h": 2.4, "cost": 90, "beauty": 9, "stars": 1},
	"flag": {"name": "Wimpel", "cat": "deco", "w": 1, "d": 1, "h": 3.5, "cost": 45, "beauty": 4, "stars": 1},
	"mushroom": {"name": "Riesenpilz", "cat": "deco", "w": 1, "d": 1, "h": 2.1, "cost": 110, "beauty": 10, "stars": 2},
	"fountain": {"name": "Fischbrunnen", "cat": "deco", "w": 2, "d": 2, "h": 2.6, "cost": 320, "beauty": 20, "stars": 1},
	"picnic": {"name": "Picknicktisch", "cat": "deco", "w": 1, "d": 1, "h": 1.0, "cost": 70, "beauty": 5, "stars": 2},
	"cane": {"name": "Zuckerstange", "cat": "deco", "w": 1, "d": 1, "h": 2.5, "cost": 60, "beauty": 6, "stars": 3},
	"gnome": {"name": "Gartenzwerg", "cat": "deco", "w": 1, "d": 1, "h": 2.0, "cost": 75, "beauty": 7, "stars": 4},
	"palm": {"name": "Palme", "cat": "deco", "w": 1, "d": 1, "h": 3.0, "cost": 70, "beauty": 7, "stars": 5},
	"pond": {"name": "Ententeich", "cat": "deco", "w": 2, "d": 2, "h": 0.8, "cost": 280, "beauty": 18, "stars": 6},
	"speaker": {"name": "Musikbox", "cat": "deco", "w": 1, "d": 1, "h": 2.4, "cost": 160, "beauty": 11, "stars": 7},
	"snowman": {"name": "Schneemann", "cat": "deco", "w": 1, "d": 1, "h": 2.2, "cost": 95, "beauty": 9, "stars": 8},
	"mill": {"name": "Windmühle", "cat": "deco", "w": 1, "d": 1, "h": 3.1, "cost": 180, "beauty": 13, "stars": 10},
	"rainbow": {"name": "Regenbogentor", "cat": "deco", "w": 2, "d": 1, "h": 2.6, "cost": 260, "beauty": 17, "stars": 12},
	"dino": {"name": "Dino", "cat": "deco", "w": 1, "d": 2, "h": 2.9, "cost": 350, "beauty": 22, "stars": 14},
	# Personal
	"cleaner": {"name": "Putzi", "cat": "staff", "cost": 200, "wage": 12, "stars": 0, "text": "Räumt Müll und Regenbogenflecken weg."},
	"mechanic": {"name": "Schraubi", "cat": "staff", "cost": 300, "wage": 16, "stars": 0, "text": "Hält die Fahrgeschäfte in Schuss."},
	"mascot": {"name": "Flausch", "cat": "staff", "cost": 250, "wage": 14, "stars": 1, "text": "Tanzt und macht wartende Besucher froh."},
}

const CATS := {
	"ride": {"name": "Fahrgeschäfte", "icon": "ride", "color": Color("ff6b8b")},
	"shop": {"name": "Buden", "icon": "burger", "color": Color("ffa53a")},
	"game": {"name": "Spielbuden", "icon": "target", "color": Color("c07bf0")},
	"path": {"name": "Wege", "icon": "path", "color": Color("d9a05f")},
	"deco": {"name": "Deko", "icon": "deco", "color": Color("5cc46a")},
	"staff": {"name": "Helfer", "icon": "staff", "color": Color("4aa8f0")},
	"trash": {"name": "Abreißen", "icon": "trash", "color": Color("8f8aa8")},
}

## Was die Umbauten bringen: [Super, Mega]
const UPGRADES := {
	"carousel": ["Das Karussell hebt ab, und die Tiere galoppieren.", "Hoch in die Luft! Das ganze Karussell kippt und kreiselt."],
	"whale": ["Der Wal schwingt bis über die Waagerechte.", "Ganze Überschläge, erst vorwärts, dann zurück!"],
	"ferris": ["Doppelt so schnell mit schaukelnden Gondeln.", "Rasendes Rad, und jede Gondel kreiselt."],
	"frog": ["Raketenstart und freier Fall, dreimal hintereinander.", "Fünf Raketenstarts mit Dauerdrehung."],
	"coaster": ["Ein Viertel schneller, mit Flügeln am Zug.", "Raketenzug! Rasend schnell und gleich zwei Runden."],
	"slide": ["Turbo-Rutsche mit Sprung und Salto am Ende.", "Pirouetten, dann ein riesiger Sprung mit drei Saltos."],
	"cups": ["Der Teller kippelt, die Tassen hüpfen.", "Die Tassen schießen auf Kolben hoch und wirbeln."],
	"bumper": ["Schnellere Krabben, die beim Rempeln hüpfen.", "Rempler schleudern dich durch die Luft, mit Salto!"],
	"jelly": ["Höher, schneller und weiter hinaus.", "Die Qualle steigt über den ganzen Park und schlingert."],
	"ghost": ["Die Wagen drehen Pirouetten und hüpfen.", "Der Spuk trägt dich durchs Dach hinaus um die Villa."],
	"balloons": ["Höher hinaus, und die Körbe drehen sich.", "Die Ballons sausen hoch, tauchen ab und wirbeln."],
	"train": ["Vier Runden Buckelpiste im Doppeltempo.", "Die Lok hebt ab und fliegt übers Dorf, sogar mit Schraube!"],
	"bus": ["Schneller, und manchmal macht der Bus eine Rolle.", "In jeder Runde eine ganze Rolle!"],
	"sled": ["Echte Sprünge über die Hügel.", "Die Schlitten fliegen und drehen Schrauben."],
	"giraffe": ["Oben kreiseln und dann fallen lassen!", "Der Hals wächst noch höher, dann dreimal freier Fall."],
	"bees": ["Höher und viel wilder.", "Der Bienenstock startet. Links oder rechts macht eine Rolle!"],
	"splash": ["Wellengang! Die Boote springen.", "Riesensprünge mit Schrauben und Mega-Platsch."],
	"fun": ["Trampolinplatten und ein Sprung am Schluss.", "Kopfüber durch die Tonne und drei Saltos zum Schluss."],
	"octo": ["Weitere Arme, und der Krake wippt.", "Der Krake springt, und die Schalen schlagen Saltos."],
	"mouse": ["Schneller, mit Pirouetten in den Kurven.", "Die Mäuse springen von der Schiene und kreiseln."],
	"rollpizza": ["Fast bis zum Rand und doppelt so wirbelig.", "Die Rampe wird zum Riesenlooping. Viermal herum!"],
	"cycle": ["Turbo-Pedale und Hüpfer.", "Die Räder bekommen Raketen und fliegen über den Regenbogen."],
	"flume": ["Der Baumstamm springt von der Rampe.", "Riesensprung mit Schraube und Mega-Platsch."],
	"washer": ["Die Trommel hebt sich und eiert.", "Schleudergang! Die Trommel fliegt hoch und kippt auf die Seite."],
	"disco": ["Die Tanzfläche hebt und neigt sich.", "Hoch in die Luft, steil gekippt, und die Kreuze fliegen."],
	"raft": ["Wilde Wellen und mehr Tempo.", "Geysire schleudern die Boote in die Höhe."],
	"space": ["Das Rad stellt sich ganz auf und rast.", "Wie ein Kreisel in alle Richtungen gleichzeitig."],
	"panda": ["Drei Purzelbäume statt einem.", "Sechs Purzelbäume, mitten im Doppelschwung."],
	"prop": ["Schneller, mit drei Überschlägen der Gondel.", "Vollgas, und die Gondel überschlägt sich neunmal."],
	"volcano": ["Zwei Ausbrüche mit Saltos.", "Drei Ausbrüche, bis hoch über die Türme!"],
}

const PATH_COST := 5
const RIDE_GROUPS := {"spin": "Rundherum", "high": "Hoch hinaus", "track": "Schienen", "water": "Wasser", "fun": "Quatsch"}
const GROUPS := {"food": "Essen", "drink": "Trinken", "fun": "Andenken", "service": "Service"}
const MAX_LEVEL := 3


static func item(id: String) -> Dictionary:
	return ITEMS[id]


static func ids(cat: String) -> Array:
	return ITEMS.keys().filter(func(k: String) -> bool: return ITEMS[k].cat == cat)


static func mesh(name: String) -> Mesh:
	return load("res://assets/meshes/%s.res" % name)


static var _icons := {}

static func icon(name: String) -> Texture2D:
	if not _icons.has(name):
		_icons[name] = load("res://assets/icons/%s.png" % name)
	return _icons[name]


## Unterhalt pro Spielminute, bevor die Schwierigkeit draufkommt.
static func upkeep(id: String) -> float:
	var d: Dictionary = ITEMS[id]
	match d.cat:
		"ride": return d.cost * 0.007
		"shop", "game": return 2.0 + d.cost * 0.003
	return 0.0
