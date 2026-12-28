class_name Catalog
extends RefCounted
## Alle baubaren Dinge und ihre Werte. Hier wird die Balance eingestellt.
## w/d = Kacheln (Breite/Tiefe), h = Höhe in m, stars = ab so vielen Sternen frei.

const ITEMS := {
	# Fahrgeschäfte
	"carousel": {"group": "spin", "name": "Tierkarussell", "cat": "ride", "w": 5, "d": 5, "h": 7.0, "cost": 1500, "price": 6, "fun": 42, "thrill": 0.1, "run": 16.0, "draw": 14, "stars": 0,
		"text": "Runde um Runde auf Schnecke, Ente und Hase."},
	"whale": {"group": "high", "name": "Schaukelwal", "cat": "ride", "w": 5, "d": 4, "h": 7.5, "cost": 2200, "price": 8, "fun": 55, "thrill": 0.55, "run": 17.0, "draw": 16, "stars": 0,
		"text": "Ein großer Wal, der gemütlich hin und her schaukelt."},
	"ferris": {"group": "high", "name": "Törtchenrad", "cat": "ride", "w": 5, "d": 3, "h": 10.5, "cost": 3000, "price": 9, "fun": 58, "thrill": 0.2, "run": 22.0, "draw": 18, "stars": 2,
		"text": "Riesenrad mit Törtchen-Gondeln und toller Aussicht."},
	"frog": {"group": "high", "name": "Hüpffrosch", "cat": "ride", "w": 3, "d": 4, "h": 12.0, "cost": 3600, "price": 11, "fun": 66, "thrill": 0.75, "run": 21.0, "draw": 18, "stars": 3,
		"text": "Hüpft den Blumenstängel hoch und schwebt wieder runter."},
	"coaster": {"group": "track", "style": "coaster", "name": "Rasende Raupe", "cat": "ride", "w": 5, "d": 3, "h": 6.0, "cost": 5000, "price": 14, "fun": 70, "thrill": 0.9, "run": 60.0, "draw": 30, "stars": 4,
		"text": "Achterbahn aus dem Baukasten: Du baust die Strecke selbst!"},
	"mono": {"group": "track", "style": "mono", "name": "Panoramabahn", "cat": "ride", "w": 5, "d": 3, "h": 5.4, "cost": 3400, "price": 9, "fun": 50, "thrill": 0.15, "run": 60.0, "draw": 20, "stars": 6,
		"text": "Baukasten-Bahn: Schwebt gemütlich über den ganzen Park. Du baust die Strecke selbst!"},
	"river": {"group": "water", "style": "river", "name": "Kanufahrt", "cat": "ride", "w": 5, "d": 3, "h": 7.6, "cost": 6200, "price": 13, "fun": 66, "thrill": 0.45, "run": 60.0, "draw": 26, "stars": 10,
		"text": "Baukasten-Bahn: Bau deinen eigenen Fluss mit Kurven und Wasserfällen!"},
	"slide": {"group": "fun", "name": "Riesenrutsche", "cat": "ride", "w": 3, "d": 4, "h": 11.5, "cost": 1800, "price": 6, "fun": 48, "thrill": 0.35, "run": 20.0, "draw": 13, "stars": 1,
		"text": "Hochklettern und auf der Matte im Kreis nach unten sausen."},
	"cups": {"group": "spin", "name": "Drehtassen", "cat": "ride", "w": 5, "d": 5, "h": 2.6, "cost": 2600, "price": 8, "fun": 54, "thrill": 0.4, "run": 17.0, "draw": 15, "stars": 5,
		"text": "Tassen, die sich drehen, auf einem Teller, der sich dreht."},
	"bumper": {"group": "fun", "name": "Krabbenscooter", "cat": "ride", "w": 5, "d": 5, "h": 4.2, "cost": 4000, "price": 10, "fun": 64, "thrill": 0.6, "run": 24.0, "draw": 19, "stars": 7,
		"text": "Autoscooter! Wenn du mitfährst, lenkst du selbst."},
	"jelly": {"group": "spin", "name": "Quallenflieger", "cat": "ride", "w": 5, "d": 5, "h": 8.6, "cost": 4400, "price": 11, "fun": 67, "thrill": 0.65, "run": 19.0, "draw": 20, "stars": 9,
		"text": "Kettenkarussell unter einer Riesenqualle."},
	"ghost": {"group": "track", "name": "Spukvilla", "cat": "ride", "w": 5, "d": 4, "h": 7.5, "cost": 5200, "price": 12, "fun": 72, "thrill": 0.7, "run": 22.0, "draw": 22, "stars": 12,
		"text": "Fahr durch die Zimmer der Geister. Welche es sind, bestimmst du!"},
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
		"text": "Lauf durch lauter verrückte Zimmer. Welche es sind, bestimmst du!"},
	"octo": {"group": "spin", "name": "Krakenarme", "cat": "ride", "w": 5, "d": 5, "h": 5.0, "cost": 4200, "price": 11, "fun": 66, "thrill": 0.6, "run": 18.0, "draw": 19, "stars": 10,
		"text": "Der Krake hebt und senkt seine Arme. Hui!"},
	"mouse": {"group": "track", "name": "Käsemaus", "cat": "ride", "w": 7, "d": 6, "h": 6.8, "cost": 5600, "price": 13, "fun": 71, "thrill": 0.75, "run": 30.0, "draw": 22, "stars": 11,
		"text": "Kleine Achterbahn mit engen Kurven rund um den Käseberg."},
	"caravan": {"group": "track", "name": "Kamelkarawane", "cat": "ride", "isle": "desert", "isle_need": 0, "w": 7, "d": 5, "h": 3.4, "cost": 4800, "price": 12, "fun": 68, "thrill": 0.3, "run": 30.0, "draw": 22, "stars": 0,
		"text": "Auf Kamelen durch die Dünen, vorbei an der Oase."},
	"carpet": {"group": "high", "name": "Fliegender Teppich", "cat": "ride", "isle": "desert", "isle_need": 4, "w": 5, "d": 4, "h": 5.6, "cost": 6200, "price": 14, "fun": 75, "thrill": 0.55, "run": 21.0, "draw": 25, "stars": 0,
		"text": "Der Teppich schwebt im großen Kreis und bleibt immer gerade."},
	"scarab": {"group": "spin", "name": "Skarabäus-Ritt", "cat": "ride", "isle": "desert", "isle_need": 2, "w": 5, "d": 5, "h": 5.2, "cost": 5400, "price": 13, "fun": 70, "thrill": 0.4, "run": 26.0, "draw": 23, "stars": 0,
		"text": "Glänzende Käfer krabbeln los, klappen die Flügel auf und heben ab."},
	"genie": {"group": "high", "name": "Wunderlampe", "cat": "ride", "isle": "desert", "isle_need": 3, "w": 5, "d": 4, "h": 9.8, "cost": 5900, "price": 14, "fun": 74, "thrill": 0.45, "run": 28.0, "draw": 24, "stars": 0,
		"text": "Ein Dschinni steigt aus der Lampe und hebt dich auf seinem Tablett in die Höhe."},
	"pyramid": {"group": "track", "name": "Pyramidenbahn", "cat": "ride", "isle": "desert", "isle_need": 5, "w": 7, "d": 6, "h": 8.4, "cost": 8200, "price": 18, "fun": 84, "thrill": 0.75, "run": 36.0, "draw": 30, "stars": 0,
		"text": "Achterbahn um die Pyramide herum und mitten durch ihre dunkle Kammer."},
	"cactus": {"group": "high", "name": "Kaktushüpfer", "cat": "ride", "isle": "desert", "isle_need": 0, "w": 4, "d": 4, "h": 5.8, "cost": 3600, "price": 9, "fun": 60, "thrill": 0.35, "run": 22.0, "draw": 18, "stars": 0,
		"text": "Ein lachender Riesenkaktus lässt den Blütenring auf und ab hüpfen."},
	"snake": {"group": "spin", "name": "Schlangentanz", "cat": "ride", "isle": "desert", "isle_need": 1, "w": 5, "d": 5, "h": 4.2, "cost": 5200, "price": 12, "fun": 67, "thrill": 0.3, "run": 27.0, "draw": 22, "stars": 0,
		"text": "Eine lange Schlange wiegt sich in Wellen zur Flöte des Erdmännchens."},
	"funnel": {"group": "spin", "name": "Sandwirbel", "cat": "ride", "isle": "desert", "isle_need": 3, "w": 5, "d": 5, "h": 3.6, "cost": 5800, "price": 13, "fun": 71, "thrill": 0.5, "run": 28.0, "draw": 23, "stars": 0,
		"text": "Krüge kreisen tief in den Sandtrichter hinein. Unten wohnt Sandro, der Ameisenlöwe."},
	"oasis": {"group": "water", "name": "Oasenboote", "cat": "ride", "isle": "desert", "isle_need": 4, "w": 7, "d": 6, "h": 5.0, "cost": 6800, "price": 15, "fun": 74, "thrill": 0.4, "run": 38.0, "draw": 26, "stars": 0,
		"text": "Schilfboote gleiten um den Teich, und zum Schluss gibt es einen kleinen Platsch."},
	"fennek": {"group": "track", "name": "Fennek-Höhle", "cat": "ride", "isle": "desert", "isle_need": 5, "w": 5, "d": 4, "h": 6.6, "cost": 8800, "price": 18, "fun": 82, "thrill": 0.4, "run": 24.0, "draw": 30, "stars": 0,
		"text": "Unter der schlafenden Düne wohnt eine Fuchsfamilie. Jedes Zimmer kannst du selbst aussuchen."},
	"bob": {"group": "track", "name": "Eisbob", "cat": "ride", "isle": "snow", "isle_need": 0, "w": 7, "d": 6, "h": 6.2, "cost": 6600, "price": 15, "fun": 77, "thrill": 0.7, "run": 34.0, "draw": 26, "stars": 0,
		"text": "Im Bob den Eiskanal hinunter, einmal um den Schneeberg."},
	"floe": {"group": "spin", "name": "Tanzende Schollen", "cat": "ride", "isle": "snow", "isle_need": 4, "w": 5, "d": 5, "h": 4.4, "cost": 5600, "price": 13, "fun": 71, "thrill": 0.45, "run": 22.0, "draw": 23, "stars": 0,
		"text": "Die Eisschollen tanzen um den jonglierenden Eisbären."},
	"husky": {"group": "track", "name": "Husky-Rennen", "cat": "ride", "isle": "snow", "isle_need": 0, "w": 7, "d": 5, "h": 3.4, "cost": 4800, "price": 12, "fun": 68, "thrill": 0.35, "run": 36.0, "draw": 22, "stars": 0,
		"text": "Vier Schlitten, acht Huskys und ein Ziel: einmal quer durchs Hundedorf."},
	"angler": {"group": "spin", "name": "Eisangler", "cat": "ride", "isle": "snow", "isle_need": 1, "w": 5, "d": 5, "h": 5.4, "cost": 5300, "price": 12, "fun": 68, "thrill": 0.4, "run": 27.0, "draw": 22, "stars": 0,
		"text": "Walter Walross hat euch an der Angel! Die Fischgondeln tauchen fast ins Wasser."},
	"skate": {"group": "spin", "name": "Schlittschuhreigen", "cat": "ride", "isle": "snow", "isle_need": 2, "w": 6, "d": 5, "h": 3.4, "cost": 5000, "price": 12, "fun": 66, "thrill": 0.2, "run": 34.0, "draw": 22, "stars": 0,
		"text": "Pinguine schieben euch in Schwanenschlitten große Achten übers Eis."},
	"polar": {"group": "high", "name": "Eisbärschaukel", "cat": "ride", "isle": "snow", "isle_need": 3, "w": 5, "d": 4, "h": 6.6, "cost": 6200, "price": 14, "fun": 73, "thrill": 0.5, "run": 26.0, "draw": 24, "stars": 0,
		"text": "Opa Eisbär hält den Balken, und die Scholle schwingt sacht vor seinem Bauch."},
	"snowtower": {"group": "high", "name": "Schneemannturm", "cat": "ride", "isle": "snow", "isle_need": 3, "w": 4, "d": 4, "h": 7.6, "cost": 5700, "price": 13, "fun": 71, "thrill": 0.5, "run": 28.0, "draw": 23, "stars": 0,
		"text": "Der Schal rutscht bis zum Hals hinauf. Oben lüpft der Schneemann den Hut!"},
	"skilift": {"group": "track", "name": "Skilift", "cat": "ride", "isle": "snow", "isle_need": 4, "w": 7, "d": 6, "h": 7.6, "cost": 7200, "price": 15, "fun": 75, "thrill": 0.4, "run": 40.0, "draw": 26, "stars": 0,
		"text": "Im Sessel über die Gipfel schweben und den Pinguinen beim Slalom zusehen."},
	"aurora": {"group": "high", "name": "Nordlichtflieger", "cat": "ride", "isle": "snow", "isle_need": 5, "w": 5, "d": 5, "h": 8.0, "cost": 7600, "price": 16, "fun": 80, "thrill": 0.5, "run": 32.0, "draw": 28, "stars": 0,
		"text": "Schneeeulen tragen euch hinauf ins tanzende Nordlicht."},
	"iglu": {"group": "track", "name": "Iglu-Geheimnis", "cat": "ride", "isle": "snow", "isle_need": 5, "w": 5, "d": 4, "h": 5.6, "cost": 8900, "price": 18, "fun": 82, "thrill": 0.4, "run": 24.0, "draw": 30, "stars": 0,
		"text": "Von außen ein Iglu, innen eine ganze Pinguinwelt. Jedes Zimmer suchst du selbst aus."},
	"zip": {"group": "high", "name": "Lianenbahn", "cat": "ride", "isle": "jungle", "isle_need": 0, "w": 7, "d": 6, "h": 6.8, "cost": 7200, "price": 16, "fun": 79, "thrill": 0.55, "run": 32.0, "draw": 27, "stars": 0,
		"text": "An Affenarmen hoch durch die Baumkronen gleiten."},
	"lily": {"group": "spin", "name": "Seerosenhüpfer", "cat": "ride", "isle": "jungle", "isle_need": 4, "w": 5, "d": 5, "h": 3.6, "cost": 5900, "price": 14, "fun": 73, "thrill": 0.5, "run": 22.0, "draw": 24, "stars": 0,
		"text": "Die Frösche hüpfen nacheinander, wie eine Welle."},
	"croc": {"group": "water", "name": "Krokodilkanal", "cat": "ride", "isle": "jungle", "isle_need": 0, "w": 7, "d": 6, "h": 4.0, "cost": 5200, "price": 12, "fun": 68, "thrill": 0.2, "run": 36.0, "draw": 23, "stars": 0,
		"text": "Auf dem Rücken freundlicher Krokodile durch versunkene Tempelbögen gleiten."},
	"jumbo": {"group": "spin", "name": "Elefantendusche", "cat": "ride", "isle": "jungle", "isle_need": 1, "w": 5, "d": 5, "h": 4.4, "cost": 5600, "price": 13, "fun": 70, "thrill": 0.3, "run": 30.0, "draw": 24, "stars": 0,
		"text": "Sechs kleine Elefanten stapfen um den Teich, und Mama duscht alle nass."},
	"chameleon": {"group": "spin", "name": "Chamäleonkreisel", "cat": "ride", "isle": "jungle", "isle_need": 2, "w": 5, "d": 5, "h": 4.6, "cost": 5900, "price": 14, "fun": 73, "thrill": 0.45, "run": 28.0, "draw": 24, "stars": 0,
		"text": "Im Käfer übers Blätterdach. Schnappt das Chamäleon zu, wechselt es die Farbe!"},
	"ape": {"group": "track", "name": "Affenbahn", "cat": "ride", "isle": "jungle", "isle_need": 3, "w": 7, "d": 6, "h": 6.8, "cost": 7400, "price": 16, "fun": 78, "thrill": 0.65, "run": 34.0, "draw": 27, "stars": 0,
		"text": "In Bananen über die Bambusschienen sausen, vorn sitzt ein Affe am Steuer."},
	"treetop": {"group": "high", "name": "Wipfelturm", "cat": "ride", "isle": "jungle", "isle_need": 3, "w": 5, "d": 5, "h": 9.6, "cost": 6800, "price": 15, "fun": 75, "thrill": 0.5, "run": 32.0, "draw": 26, "stars": 0,
		"text": "Vogelnester schweben am Urwaldriesen hinauf bis unter die Krone."},
	"falls": {"group": "water", "name": "Wasserfallsturz", "cat": "ride", "isle": "jungle", "isle_need": 4, "w": 7, "d": 6, "h": 6.4, "cost": 8200, "price": 17, "fun": 82, "thrill": 0.7, "run": 38.0, "draw": 29, "stars": 0,
		"text": "Im Einbaum hinauf zum Tempel und zwischen zwei Wasserfällen hinunter. Platsch!"},
	"toucan": {"group": "high", "name": "Tukanflug", "cat": "ride", "isle": "jungle", "isle_need": 5, "w": 5, "d": 5, "h": 7.6, "cost": 7800, "price": 16, "fun": 80, "thrill": 0.5, "run": 32.0, "draw": 28, "stars": 0,
		"text": "Bunte Riesenschnäbel fliegen an Lianen rund um den alten Baum."},
	"temple": {"group": "track", "name": "Tempel der tausend Augen", "cat": "ride", "isle": "jungle", "isle_need": 5, "w": 5, "d": 4, "h": 6.0, "cost": 9200, "price": 18, "fun": 83, "thrill": 0.4, "run": 24.0, "draw": 30, "stars": 0,
		"text": "Drinnen wohnen Baumfrösche mit Trommeln und ganz viel Gold. Jedes Zimmer suchst du selbst aus."},
	"comet": {"group": "track", "name": "Sternschnuppe", "cat": "ride", "isle": "cloud", "isle_need": 0, "w": 7, "d": 6, "h": 7.4, "cost": 8800, "price": 19, "fun": 86, "thrill": 0.6, "run": 34.0, "draw": 30, "stars": 0,
		"text": "Auf dem Regenbogen rund um den schlafenden Mond."},
	"dream": {"group": "spin", "name": "Wolkenwalzer", "cat": "ride", "isle": "cloud", "isle_need": 4, "w": 5, "d": 5, "h": 6.2, "cost": 7600, "price": 17, "fun": 81, "thrill": 0.4, "run": 24.0, "draw": 28, "stars": 0,
		"text": "Weiche Wolken heben ab und tanzen um die Sonne."},
	"lambs": {"group": "spin", "name": "Schäfchenhüpfer", "cat": "ride", "isle": "cloud", "isle_need": 0, "w": 5, "d": 5, "h": 3.8, "cost": 6400, "price": 15, "fun": 76, "thrill": 0.35, "run": 30.0, "draw": 26, "stars": 0,
		"text": "Auf dem Schaf über die Gatter hüpfen. Nur nicht mitzählen, sonst schläfst du ein!"},
	"windmill": {"group": "high", "name": "Windradflug", "cat": "ride", "isle": "cloud", "isle_need": 1, "w": 5, "d": 5, "h": 5.4, "cost": 7000, "price": 16, "fun": 79, "thrill": 0.5, "run": 30.0, "draw": 27, "stars": 0,
		"text": "Papierflieger kreisen um ein riesiges Windrad und legen sich sanft in die Kurve."},
	"moonlift": {"group": "high", "name": "Mondlift", "cat": "ride", "isle": "cloud", "isle_need": 1, "w": 5, "d": 4, "h": 9.4, "cost": 7400, "price": 16, "fun": 80, "thrill": 0.45, "run": 32.0, "draw": 28, "stars": 0,
		"text": "Der Mond ist ein Schiffchen und schaukelt euch hinauf bis zum Regenbogen."},
	"airship": {"group": "high", "name": "Luftschiffschaukel", "cat": "ride", "isle": "cloud", "isle_need": 1, "w": 5, "d": 4, "h": 7.4, "cost": 7800, "price": 17, "fun": 82, "thrill": 0.55, "run": 28.0, "draw": 28, "stars": 0,
		"text": "Ein gestreiftes Luftschiff pendelt unter seiner Wolke, und die Propeller schnurren."},
	"unicorns": {"group": "spin", "name": "Einhornkarussell", "cat": "ride", "isle": "cloud", "isle_need": 2, "w": 5, "d": 5, "h": 6.2, "cost": 8000, "price": 17, "fun": 83, "thrill": 0.35, "run": 32.0, "draw": 30, "stars": 0,
		"text": "Zehn Einhörner galoppieren über einen gewellten Regenbogen."},
	"storm": {"group": "track", "name": "Blitz und Donner", "cat": "ride", "isle": "cloud", "isle_need": 3, "w": 7, "d": 6, "h": 7.4, "cost": 9200, "price": 19, "fun": 87, "thrill": 0.7, "run": 34.0, "draw": 31, "stars": 0,
		"text": "Zwischen freundlichen Gewitterwolken hindurch, dass es nur so blitzt."},
	"drake": {"group": "track", "name": "Drachenflug", "cat": "ride", "isle": "cloud", "isle_need": 5, "w": 7, "d": 6, "h": 6.6, "cost": 9800, "price": 20, "fun": 90, "thrill": 0.55, "run": 34.0, "draw": 33, "stars": 0,
		"text": "Auf dem Rücken eines langen Drachen um die Wolkenburg fliegen."},
	"dreamland": {"group": "track", "name": "Traumland", "cat": "ride", "isle": "cloud", "isle_need": 5, "w": 5, "d": 4, "h": 6.6, "cost": 9900, "price": 20, "fun": 89, "thrill": 0.3, "run": 24.0, "draw": 33, "stars": 0,
		"text": "Im Pantoffel unter die Bettdecke, und dahinter wartet ein ganzer Traum. Jedes Zimmer suchst du selbst aus."},
	"moby": {"group": "track", "name": "Walbahn", "cat": "ride", "isle": "deep", "isle_need": 0, "w": 7, "d": 6, "h": 7.6, "cost": 9600, "price": 20, "fun": 90, "thrill": 0.65, "run": 34.0, "draw": 32, "stars": 0,
		"text": "Hoch über den Rücken, hinein ins Maul und mitten durch den Bauch. Der Wal kichert dabei."},
	"seahorses": {"group": "spin", "name": "Seepferdchen-Karussell", "cat": "ride", "isle": "deep", "isle_need": 0, "w": 5, "d": 5, "h": 6.4, "cost": 7400, "price": 16, "fun": 81, "thrill": 0.3, "run": 32.0, "draw": 29, "stars": 0,
		"text": "Zwei Ringe schwimmen gegeneinander, und eine große Qualle hält alle fest."},
	"medusa": {"group": "high", "name": "Quallenlift", "cat": "ride", "isle": "deep", "isle_need": 1, "w": 5, "d": 5, "h": 8.4, "cost": 7800, "price": 17, "fun": 82, "thrill": 0.45, "run": 34.0, "draw": 29, "stars": 0,
		"text": "Blub, blub, blub: Mit jedem Glockenschlag geht es ein Stück höher am Riff hinauf."},
	"clams": {"group": "spin", "name": "Perlentanz", "cat": "ride", "isle": "deep", "isle_need": 1, "w": 5, "d": 5, "h": 4.2, "cost": 7600, "price": 17, "fun": 82, "thrill": 0.4, "run": 28.0, "draw": 28, "stars": 0,
		"text": "Riesenmuscheln drehen sich und klappen im Takt auf und zu. In der Mitte hüpft die Perle."},
	"manta": {"group": "high", "name": "Rochenflug", "cat": "ride", "isle": "deep", "isle_need": 2, "w": 6, "d": 6, "h": 6.2, "cost": 8800, "price": 18, "fun": 86, "thrill": 0.5, "run": 34.0, "draw": 30, "stars": 0,
		"text": "Auf dem Rücken eines Rochens rund um das Riff segeln."},
	"puffer": {"group": "fun", "name": "Kugelfisch", "cat": "ride", "isle": "deep", "isle_need": 3, "w": 5, "d": 5, "h": 5.4, "cost": 8400, "price": 18, "fun": 84, "thrill": 0.45, "run": 32.0, "draw": 30, "stars": 0,
		"text": "Tief Luft holen! Er wird kugelrund, und alle schweben mit nach oben. Dann macht es pffft."},
	"kraken": {"group": "high", "name": "Krakenschaukel", "cat": "ride", "isle": "deep", "isle_need": 3, "w": 5, "d": 4, "h": 6.6, "cost": 8600, "price": 18, "fun": 86, "thrill": 0.6, "run": 28.0, "draw": 30, "stars": 0,
		"text": "Käpt’n Krake wiegt sein Schiffchen an zwei Armen hin und her."},
	"subs": {"group": "track", "name": "Tauchboot-Reise", "cat": "ride", "isle": "deep", "isle_need": 4, "w": 7, "d": 6, "h": 5.0, "cost": 9800, "price": 20, "fun": 89, "thrill": 0.4, "run": 36.0, "draw": 32, "stars": 0,
		"text": "Luke zu und hinab in die Leuchthöhle! Dort wohnt ein Anglerfisch, und die Schatztruhe klappert."},
	"turtles": {"group": "water", "name": "Schildkrötenreise", "cat": "ride", "isle": "deep", "isle_need": 4, "w": 7, "d": 6, "h": 5.0, "cost": 9200, "price": 19, "fun": 87, "thrill": 0.35, "run": 36.0, "draw": 31, "stars": 0,
		"text": "Eine warme Strömung trägt euch auf großen Schildkröten in weiten Wellen dahin."},
	"wreck": {"group": "track", "name": "Versunkenes Schiff", "cat": "ride", "isle": "deep", "isle_need": 5, "w": 5, "d": 4, "h": 7.4, "cost": 10400, "price": 21, "fun": 91, "thrill": 0.35, "run": 24.0, "draw": 34, "stars": 0,
		"text": "Durch das Leck hinein ins alte Schiff. Drinnen wohnen lauter Krebse mit Seemannsmützen. Jedes Zimmer suchst du selbst aus."},
	"rollpizza": {"group": "fun", "name": "Rollpizza", "cat": "ride", "w": 7, "d": 4, "h": 5.6, "cost": 4300, "price": 11, "fun": 67, "thrill": 0.65, "run": 18.0, "draw": 19, "stars": 13,
		"text": "Eine Pizza rollt die Rampe rauf und runter und dreht sich dabei."},
	"cycle": {"group": "track", "name": "Himmelsräder", "cat": "ride", "w": 7, "d": 5, "h": 5.2, "cost": 3900, "price": 10, "fun": 60, "thrill": 0.3, "run": 25.0, "draw": 17, "stars": 14,
		"text": "Strampeln über den Wolken. Wer fester tritt, ist schneller."},
	"flume": {"group": "water", "name": "Biberbahn", "cat": "ride", "w": 7, "d": 6, "h": 6.6, "cost": 6400, "price": 14, "fun": 75, "thrill": 0.7, "run": 26.0, "draw": 24, "stars": 15,
		"text": "Im Baumstamm den Berg hoch und mit Platsch wieder runter."},
	"washer": {"group": "fun", "name": "Waschtrommel", "cat": "ride", "w": 3, "d": 4, "h": 3.8, "cost": 3600, "price": 11, "fun": 65, "thrill": 0.7, "run": 17.0, "draw": 18, "stars": 16,
		"text": "Die Trommel dreht sich, und der Boden senkt sich ein bisschen."},
	"disco": {"group": "spin", "name": "Pinguin-Disco", "cat": "ride", "w": 5, "d": 5, "h": 3.2, "cost": 4800, "price": 12, "fun": 69, "thrill": 0.65, "run": 19.0, "draw": 20, "stars": 18,
		"text": "Scheibe dreht, Kreuz dreht, Sitz dreht. Und der Pinguin legt auf."},
	"raft": {"group": "water", "name": "Strudel-Rafting", "cat": "ride", "w": 7, "d": 6, "h": 4.4, "cost": 7200, "price": 15, "fun": 78, "thrill": 0.6, "run": 28.0, "draw": 25, "stars": 20,
		"text": "Runde Boote drehen sich durch die wilde Strömung."},
	"space": {"group": "high", "name": "Weltraumrad", "cat": "ride", "w": 5, "d": 5, "h": 8.6, "cost": 5400, "price": 13, "fun": 74, "thrill": 0.8, "run": 21.0, "draw": 22, "stars": 22,
		"text": "Raketen kreisen um den Planeten, und das Rad neigt sich."},
	"panda": {"group": "high", "name": "Schaukelpanda", "cat": "ride", "w": 5, "d": 4, "h": 11.5, "cost": 6000, "price": 14, "fun": 77, "thrill": 0.85, "run": 17.0, "draw": 23, "stars": 24,
		"text": "Eine lange Bank schaukelt vor und zurück, der Panda passt auf."},
	"prop": {"group": "high", "name": "Riesenpropeller", "cat": "ride", "w": 5, "d": 3, "h": 10.2, "cost": 5800, "price": 14, "fun": 76, "thrill": 0.9, "run": 19.0, "draw": 22, "stars": 26,
		"text": "Am Ende eines riesigen Flügels einmal rundherum."},
	"volcano": {"group": "high", "name": "Vulkan-Wippe", "cat": "ride", "w": 5, "d": 4, "h": 9.8, "cost": 6800, "price": 16, "fun": 82, "thrill": 0.95, "run": 18.0, "draw": 25, "stars": 28,
		"text": "Eine Kugel wippt an Seilen sanft aus dem Krater."},
	# Essen
	"puppet": {"group": "show", "name": "Kasperletheater", "cat": "ride", "w": 4, "d": 3, "h": 5.4, "cost": 1900, "price": 7, "fun": 46, "thrill": 0.05, "run": 22.0, "draw": 13, "stars": 2,
		"text": "Tri-tra-trallala! Kasper und das Krokodil."},
	"stage": {"group": "show", "name": "Showbühne", "cat": "ride", "w": 6, "d": 5, "h": 7.0, "cost": 5200, "price": 13, "fun": 66, "thrill": 0.05, "run": 26.0, "draw": 23, "stars": 6,
		"text": "Zauberhase, Roboterballett und Tierband. Hier kannst du selbst auftreten!"},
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
		"text": "Hilft, wenn einem schlecht ist. Mit Dino-Pflaster wird dir selbst zwei Minuten von nichts schlecht."},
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
	"game_rings": {"name": "Ringe werfen", "cat": "game", "w": 3, "d": 2, "h": 5.0, "cost": 1000, "price": 4, "need": "game", "gain": 0, "fun": 15, "win": 0.5, "litter": 0.0, "draw": 5, "stars": 2, "held": "", "dry": 0,
		"text": "Ein Ring, eine Flasche, eine ruhige Hand."},
	"game_race": {"name": "Tierrennen", "cat": "game", "w": 5, "d": 3, "h": 6.4, "cost": 4800, "price": 6, "need": "game", "gain": 0, "fun": 24, "win": 0.3, "litter": 0.0, "draw": 13, "stars": 6, "held": "", "dry": 0,
		"text": "Fünf treten an: Rolle Kugeln in die Löcher, dann rennt dein Tier. In jedem Land läuft ein anderes!"},
	"game_whack": {"name": "Krakel-Klopfen", "cat": "game", "w": 3, "d": 2, "h": 5.4, "cost": 1600, "price": 5, "need": "game", "gain": 0, "fun": 18, "win": 0.45, "litter": 0.0, "draw": 7, "stars": 9, "held": "", "dry": 0,
		"text": "Krakel schaut heraus? Patsch! Aber triff nicht Bommel."},
	"game_claw": {"name": "Sternengreifer", "cat": "game", "w": 3, "d": 2, "h": 6.2, "cost": 2200, "price": 7, "need": "game", "gain": 0, "fun": 20, "win": 0.35, "litter": 0.0, "draw": 9, "stars": 12, "held": "", "dry": 0,
		"text": "Angle dir eine Kapsel. Die goldenen sind am schwersten zu fassen."},
	# Hotels und Anreise. "fixed" steht nicht auf dem Raster, sondern vor dem Tor.
	"hotel_tent": {"name": "Zeltplatz", "cat": "hotel", "w": 3, "d": 3, "h": 3.0, "cost": 3000, "price": 10, "beds": 6, "fun": 12, "draw": 4, "stars": 3,
		"text": "Übernachten am Lagerfeuer. 6 Betten."},
	"hotel_shroom": {"name": "Pilzpension", "cat": "hotel", "w": 3, "d": 4, "h": 6.6, "cost": 13000, "price": 18, "beds": 14, "fun": 18, "draw": 8, "stars": 8,
		"text": "Gemütliche Zimmer im Riesenpilz. 14 Betten."},
	"hotel_castle": {"name": "Schlosshotel", "cat": "hotel", "w": 5, "d": 4, "h": 9.4, "cost": 38000, "price": 30, "beds": 30, "fun": 28, "draw": 16, "stars": 16,
		"text": "Schlafen wie im Märchen. 30 Betten."},
	"travel_zeppelin": {"name": "Luftschiff", "cat": "hotel", "w": 3, "d": 3, "h": 9.0, "cost": 15000, "draw": 14, "cap": 10, "stars": 9,
		"text": "Landeplatz mitten im Park. Vom Himmel direkt zu den Bahnen."},
	"land": {"name": "Insel vergrößern", "cat": "hotel", "fixed": true, "w": 1, "d": 1, "h": 1.0, "cost": 60000, "draw": 0, "stars": 0,
		"text": "Mehr Platz zum Bauen! Sehr, sehr teuer."},
	# Deko
	"tree": {"name": "Apfelbaum", "cat": "deco", "w": 1, "d": 1, "h": 2.9, "cost": 40, "beauty": 5, "stars": 0},
	"pine": {"name": "Sternentanne", "cat": "deco", "w": 1, "d": 1, "h": 3.2, "cost": 45, "beauty": 5, "stars": 0},
	"flowers": {"name": "Blumenbeet", "cat": "deco", "w": 1, "d": 1, "h": 0.7, "cost": 35, "beauty": 6, "stars": 0},
	"bin": {"name": "Müllmonster", "cat": "deco", "group": "way", "w": 1, "d": 1, "h": 1.4, "cost": 40, "beauty": 1, "stars": 0},
	"bench": {"name": "Bunte Bank", "cat": "deco", "group": "way", "w": 1, "d": 1, "h": 1.0, "cost": 50, "beauty": 3, "stars": 0, "text": "Müde Gäste ruhen sich hier aus. Passt auf die Wiese und auf den Weg."},
	"planter": {"name": "Blumenkübel", "cat": "deco", "group": "way", "w": 1, "d": 1, "h": 1.0, "cost": 45, "beauty": 5, "stars": 0},
	"drinkwell": {"name": "Trinkfrosch", "cat": "deco", "group": "way", "w": 1, "d": 1, "h": 1.3, "cost": 180, "beauty": 6, "stars": 2, "text": "Ein Schluck Wasser für alle, ganz umsonst."},
	"signpost": {"name": "Wegweiser", "cat": "deco", "group": "way", "w": 1, "d": 1, "h": 2.2, "cost": 90, "beauty": 5, "stars": 2},
	"lounger": {"name": "Liegestuhl", "cat": "deco", "group": "way", "w": 1, "d": 1, "h": 1.0, "cost": 120, "beauty": 6, "stars": 4, "text": "Hier werden müde Beine am schnellsten wieder munter."},
	"swingseat": {"name": "Schaukelbank", "cat": "deco", "group": "way", "w": 1, "d": 1, "h": 1.9, "cost": 200, "beauty": 10, "stars": 6, "text": "Schaukeln und ausruhen für zwei."},
	"lantern": {"name": "Lachlaterne", "cat": "deco", "group": "way", "w": 1, "d": 1, "h": 2.6, "cost": 400, "beauty": 9, "stars": 0, "tale": "h12"},
	"cam": {"name": "Kamera", "cat": "deco", "group": "watch", "w": 1, "d": 1, "h": 3.2, "cost": 450, "beauty": 0, "stars": 4, "text": "Sieht Frechdachse und ruft den Wachi. In ihrer Nähe liegt weniger Müll."},
	"trampoline": {"name": "Trampolin", "cat": "deco", "group": "play", "w": 1, "d": 1, "h": 0.6, "cost": 260, "beauty": 9, "stars": 0, "text": "Boing! Hier hüpfst du als Besucher immer höher."},
	"piano": {"name": "Hüpfklavier", "cat": "deco", "group": "play", "w": 2, "d": 1, "h": 0.2, "cost": 420, "beauty": 12, "stars": 1, "text": "Jeder Schritt macht Musik. Auch die Gäste spielen mit."},
	"spray": {"name": "Wasserspielplatz", "cat": "deco", "group": "play", "w": 2, "d": 2, "h": 0.3, "cost": 600, "beauty": 18, "stars": 2, "text": "Lauf durch die Fontänen! Kühlt ab und macht gute Laune."},
	"lamp": {"name": "Laterne", "cat": "deco", "group": "way", "w": 1, "d": 1, "h": 2.6, "cost": 50, "beauty": 4, "stars": 0},
	"hedge": {"name": "Heckenhase", "cat": "deco", "w": 1, "d": 1, "h": 2.4, "cost": 90, "beauty": 9, "stars": 1},
	"flag": {"name": "Wimpel", "cat": "deco", "group": "way", "w": 1, "d": 1, "h": 3.5, "cost": 45, "beauty": 4, "stars": 1},
	"mushroom": {"name": "Riesenpilz", "cat": "deco", "w": 1, "d": 1, "h": 2.1, "cost": 110, "beauty": 10, "stars": 2},
	"fountain": {"name": "Fischbrunnen", "cat": "deco", "w": 2, "d": 2, "h": 2.6, "cost": 320, "beauty": 20, "stars": 1},
	"picnic": {"name": "Picknicktisch", "cat": "deco", "w": 1, "d": 1, "h": 1.0, "cost": 70, "beauty": 5, "stars": 2},
	"cane": {"name": "Zuckerstange", "cat": "deco", "group": "way", "w": 1, "d": 1, "h": 2.5, "cost": 60, "beauty": 6, "stars": 3},
	"gnome": {"name": "Gartenzwerg", "cat": "deco", "w": 1, "d": 1, "h": 2.0, "cost": 75, "beauty": 7, "stars": 4},
	"palm": {"name": "Palme", "cat": "deco", "w": 1, "d": 1, "h": 3.0, "cost": 70, "beauty": 7, "stars": 5},
	"pond": {"name": "Ententeich", "cat": "deco", "w": 2, "d": 2, "h": 0.8, "cost": 280, "beauty": 18, "stars": 6},
	"speaker": {"name": "Musikbox", "cat": "deco", "group": "way", "w": 1, "d": 1, "h": 2.4, "cost": 160, "beauty": 11, "stars": 7},
	"snowman": {"name": "Schneemann", "cat": "deco", "w": 1, "d": 1, "h": 2.2, "cost": 95, "beauty": 9, "stars": 8},
	"mill": {"name": "Windmühle", "cat": "deco", "w": 1, "d": 1, "h": 3.1, "cost": 180, "beauty": 13, "stars": 10},
	"rainbow": {"name": "Regenbogentor", "cat": "deco", "w": 2, "d": 1, "h": 2.6, "cost": 260, "beauty": 17, "stars": 12},
	"dino": {"name": "Dino", "cat": "deco", "w": 1, "d": 2, "h": 2.9, "cost": 350, "beauty": 22, "stars": 14},
	# Themenwelten: je ein Wahrzeichen und sechs Deko-Teile, siehe Themes. Zuerst die drei eigenen Welten, in denen alles riesig ist
	"mark_room": {"name": "Spielzeugkiste", "cat": "deco", "group": "room", "mark": true, "w": 4, "d": 4, "h": 8.4, "cost": 3500, "beauty": 40, "stars": 3, "text": "Rundherum wird alles zum Riesen-Kinderzimmer. Deine Gäste sind so klein wie Spielfiguren!"},
	"blocks": {"name": "Bauklötze", "cat": "deco", "group": "room", "w": 1, "d": 1, "h": 2.1, "cost": 80, "beauty": 9, "stars": 3},
	"pencils": {"name": "Riesenstifte", "cat": "deco", "group": "room", "w": 1, "d": 1, "h": 3.0, "cost": 90, "beauty": 9, "stars": 3},
	"teddy": {"name": "Riesenteddy", "cat": "deco", "group": "room", "w": 1, "d": 1, "h": 2.3, "cost": 170, "beauty": 13, "stars": 3},
	"spintop": {"name": "Brummkreisel", "cat": "deco", "group": "room", "w": 1, "d": 1, "h": 2.0, "cost": 120, "beauty": 10, "stars": 3},
	"dicetower": {"name": "Würfelturm", "cat": "deco", "group": "room", "w": 1, "d": 1, "h": 1.7, "cost": 100, "beauty": 10, "stars": 3},
	"toybot": {"name": "Aufziehroboter", "cat": "deco", "group": "room", "w": 1, "d": 1, "h": 2.3, "cost": 160, "beauty": 12, "stars": 3},
	"mark_garden": {"name": "Ameisenburg", "cat": "deco", "group": "garden", "mark": true, "w": 4, "d": 4, "h": 8.8, "cost": 5500, "beauty": 40, "stars": 7, "text": "Willkommen im Garten, so wie ihn eine Ameise sieht! Gänseblümchen werden zu Bäumen."},
	"daisy": {"name": "Gänseblümchen", "cat": "deco", "group": "garden", "w": 1, "d": 1, "h": 2.8, "cost": 90, "beauty": 10, "stars": 7},
	"grass": {"name": "Grashalme", "cat": "deco", "group": "garden", "w": 1, "d": 1, "h": 2.6, "cost": 70, "beauty": 8, "stars": 7},
	"ladybug": {"name": "Marienkäfer", "cat": "deco", "group": "garden", "w": 1, "d": 1, "h": 1.1, "cost": 150, "beauty": 12, "stars": 7},
	"bigsnail": {"name": "Schnecke", "cat": "deco", "group": "garden", "w": 1, "d": 1, "h": 1.5, "cost": 160, "beauty": 12, "stars": 7},
	"berry": {"name": "Erdbeere", "cat": "deco", "group": "garden", "w": 1, "d": 1, "h": 1.9, "cost": 110, "beauty": 10, "stars": 7},
	"dewleaf": {"name": "Tautropfen", "cat": "deco", "group": "garden", "w": 1, "d": 1, "h": 1.7, "cost": 130, "beauty": 11, "stars": 7},
	"mark_sea": {"name": "Muschelstadt", "cat": "deco", "group": "sea", "mark": true, "w": 4, "d": 4, "h": 8.0, "cost": 8000, "beauty": 40, "stars": 12, "text": "Rundherum liegt der Meeresboden. Fische schwimmen über die Köpfe deiner Gäste!"},
	"coral": {"name": "Koralle", "cat": "deco", "group": "sea", "w": 1, "d": 1, "h": 2.1, "cost": 110, "beauty": 10, "stars": 12},
	"seaweed": {"name": "Seegras", "cat": "deco", "group": "sea", "w": 1, "d": 1, "h": 2.7, "cost": 80, "beauty": 9, "stars": 12},
	"pearl": {"name": "Perlmuschel", "cat": "deco", "group": "sea", "w": 1, "d": 1, "h": 1.2, "cost": 170, "beauty": 13, "stars": 12},
	"krakel": {"name": "Krake mit Hut", "cat": "deco", "group": "sea", "w": 1, "d": 1, "h": 2.0, "cost": 190, "beauty": 13, "stars": 12},
	"diver": {"name": "Taucherhelm", "cat": "deco", "group": "sea", "w": 1, "d": 1, "h": 1.8, "cost": 140, "beauty": 11, "stars": 12},
	"bubbler": {"name": "Blubberquelle", "cat": "deco", "group": "sea", "w": 1, "d": 1, "h": 2.5, "cost": 120, "beauty": 10, "stars": 12},
	# Die vier bekannten Welten kommen später
	"mark_pirate": {"name": "Piratenschiff", "cat": "deco", "group": "pirate", "mark": true, "w": 4, "d": 4, "h": 10.0, "cost": 4000, "beauty": 40, "stars": 16, "text": "Rundherum wird alles zur Piratenbucht: Sand, Planken und Fässer."},
	"barrels": {"name": "Fässer", "cat": "deco", "group": "pirate", "w": 1, "d": 1, "h": 1.2, "cost": 80, "beauty": 9, "stars": 16},
	"chest": {"name": "Schatzkiste", "cat": "deco", "group": "pirate", "w": 1, "d": 1, "h": 1.0, "cost": 160, "beauty": 12, "stars": 16},
	"cannon": {"name": "Kanone", "cat": "deco", "group": "pirate", "w": 1, "d": 1, "h": 1.0, "cost": 140, "beauty": 11, "stars": 16},
	"parrot": {"name": "Papagei", "cat": "deco", "group": "pirate", "w": 1, "d": 1, "h": 2.4, "cost": 150, "beauty": 12, "stars": 16},
	"anchor": {"name": "Anker", "cat": "deco", "group": "pirate", "w": 1, "d": 1, "h": 2.0, "cost": 110, "beauty": 10, "stars": 16},
	"skullflag": {"name": "Piratenflagge", "cat": "deco", "group": "pirate", "w": 1, "d": 1, "h": 3.3, "cost": 90, "beauty": 9, "stars": 16},
	"mark_jungle": {"name": "Dschungeltempel", "cat": "deco", "group": "jungle", "mark": true, "w": 4, "d": 4, "h": 8.6, "cost": 6000, "beauty": 40, "stars": 20, "text": "Rundherum wächst ein Dschungel mit Moos, Fackeln und Lianen."},
	"torch": {"name": "Tikifackel", "cat": "deco", "group": "jungle", "w": 1, "d": 1, "h": 2.4, "cost": 90, "beauty": 9, "stars": 20},
	"idol": {"name": "Steingesicht", "cat": "deco", "group": "jungle", "w": 1, "d": 1, "h": 2.1, "cost": 170, "beauty": 12, "stars": 20},
	"bloom": {"name": "Riesenblüte", "cat": "deco", "group": "jungle", "w": 1, "d": 1, "h": 1.8, "cost": 110, "beauty": 10, "stars": 20},
	"fern": {"name": "Farnbusch", "cat": "deco", "group": "jungle", "w": 1, "d": 1, "h": 1.0, "cost": 70, "beauty": 8, "stars": 20},
	"monkey": {"name": "Affe am Baum", "cat": "deco", "group": "jungle", "w": 1, "d": 1, "h": 2.8, "cost": 160, "beauty": 12, "stars": 20},
	"bamboo": {"name": "Bambus", "cat": "deco", "group": "jungle", "w": 1, "d": 1, "h": 2.8, "cost": 80, "beauty": 9, "stars": 20},
	"mark_space": {"name": "Raketenrampe", "cat": "deco", "group": "space", "mark": true, "w": 4, "d": 4, "h": 9.5, "cost": 9000, "beauty": 40, "stars": 24, "text": "Rundherum liegt Mondstaub, und die Wege leuchten."},
	"rocket": {"name": "Kleine Rakete", "cat": "deco", "group": "space", "w": 1, "d": 1, "h": 2.3, "cost": 170, "beauty": 12, "stars": 24},
	"ufo": {"name": "Ufo", "cat": "deco", "group": "space", "w": 1, "d": 1, "h": 2.2, "cost": 190, "beauty": 13, "stars": 24},
	"alien": {"name": "Grüner Freund", "cat": "deco", "group": "space", "w": 1, "d": 1, "h": 1.8, "cost": 140, "beauty": 11, "stars": 24},
	"planet": {"name": "Ringplanet", "cat": "deco", "group": "space", "w": 1, "d": 1, "h": 2.5, "cost": 150, "beauty": 12, "stars": 24},
	"dish": {"name": "Funkschüssel", "cat": "deco", "group": "space", "w": 1, "d": 1, "h": 1.8, "cost": 120, "beauty": 10, "stars": 24},
	"crystal": {"name": "Leuchtkristall", "cat": "deco", "group": "space", "w": 1, "d": 1, "h": 1.6, "cost": 130, "beauty": 11, "stars": 24},
	"mark_fairy": {"name": "Wolkenschloss", "cat": "deco", "group": "fairy", "mark": true, "w": 4, "d": 4, "h": 12.7, "cost": 12000, "beauty": 40, "stars": 28, "text": "Rundherum blüht ein Märchenwald in Rosa und Lila."},
	"shroomhouse": {"name": "Pilzhäuschen", "cat": "deco", "group": "fairy", "w": 1, "d": 1, "h": 1.9, "cost": 170, "beauty": 12, "stars": 28},
	"glowflower": {"name": "Leuchtblume", "cat": "deco", "group": "fairy", "w": 1, "d": 1, "h": 1.8, "cost": 100, "beauty": 10, "stars": 28},
	"unicorn": {"name": "Einhorn", "cat": "deco", "group": "fairy", "w": 1, "d": 1, "h": 2.1, "cost": 200, "beauty": 14, "stars": 28},
	"well": {"name": "Zauberbrunnen", "cat": "deco", "group": "fairy", "w": 1, "d": 1, "h": 2.4, "cost": 180, "beauty": 13, "stars": 28},
	"heart": {"name": "Herzkristall", "cat": "deco", "group": "fairy", "w": 1, "d": 1, "h": 1.7, "cost": 140, "beauty": 11, "stars": 28},
	"dragon": {"name": "Kleiner Drache", "cat": "deco", "group": "fairy", "w": 1, "d": 1, "h": 1.8, "cost": 190, "beauty": 13, "stars": 28},
	"lab": {"name": "Erfinderwerkstatt", "cat": "lab", "w": 3, "d": 3, "h": 6.2, "cost": 2500, "draw": 3, "stars": 2,
		"text": "Professor Uhu erfindet Neues. Du suchst aus, was!"},
	"crew": {"name": "Pausenhaus", "cat": "crew", "w": 3, "d": 3, "h": 4.4, "cost": 1800, "draw": 0, "stars": 0,
		"text": "Kakao, Hängematte und Schule: Hier tanken Helfer Kraft und lernen Neues."},
	# Personal
	"cleaner": {"name": "Putzi", "cat": "staff", "cost": 200, "wage": 12, "stars": 0, "text": "Räumt Müll und Regenbogenflecken weg."},
	"mechanic": {"name": "Schraubi", "cat": "staff", "cost": 300, "wage": 16, "stars": 0, "text": "Hält die Fahrgeschäfte in Schuss."},
	"watch": {"name": "Wachi", "cat": "staff", "cost": 350, "wage": 15, "stars": 3, "text": "Läuft Streife und fängt Frechdachse, die klauen und Quatsch machen."},
	"mascot": {"name": "Flausch", "cat": "staff", "cost": 250, "wage": 14, "stars": 1, "text": "Tanzt und macht wartende Besucher froh."},
	"guard": {"name": "Winki", "cat": "staff", "cost": 250, "wage": 13, "stars": 4, "text": "Regelt den Verkehr vor dem Tor. Mit ihm kommen Autos und Busse schneller."},
}

const CATS := {
	"ride": {"name": "Bahnen", "icon": "ride", "color": Color("ff6b8b")},
	"shop": {"name": "Buden", "icon": "burger", "color": Color("ff9a2e")},
	"game": {"name": "Spiele", "icon": "target", "color": Color("c07bf0")},
	"hotel": {"name": "Hotels", "icon": "bed", "color": Color("35b8ac")},
	"deco": {"name": "Deko", "icon": "deco", "color": Color("4fba5e")},
	"out": {"name": "Vor dem Tor", "icon": "bus", "color": Color("4aa8f0")},
}

## Was die Umbauten bringen: [Super, Mega]
const UPGRADES := {
	"carousel": ["Ein wenig flotter, und das Karussell hebt sich sanft an.", "Noch etwas höher, mit schönstem Goldglanz."],
	"whale": ["Schaukelt ein kleines Stück höher.", "Noch ein bisschen höher, immer schön gemütlich."],
	"ferris": ["Dreht sich ein wenig flotter.", "Goldenes Riesenrad mit funkelnden Lichtern."],
	"frog": ["Ein wenig flotter den Stängel hinauf.", "Der schönste Hüpfturm weit und breit."],
	"coaster": ["Der Zug fährt ein wenig flotter.", "Goldener Zug, noch ein bisschen flotter."],
	"mono": ["Fährt ein wenig flotter.", "Goldene Wagen, noch etwas flotter."],
	"river": ["Der Fluss strömt ein wenig flotter.", "Goldene Kanus und noch mehr Strömung."],
	"slide": ["Etwas glatter und flotter.", "Mit goldener Rutschbahn und Hopser am Ende."],
	"caravan": ["Die Kamele traben etwas munterer.", "Goldene Decken, noch etwas munterer."],
	"carpet": ["Der Teppich dreht eine Runde mehr.", "Goldene Fransen und noch mehr Schwung."],
	"cactus": ["Vier kleine Kakteen hüpfen mit.", "Mit riesigem Strohhut."],
	"snake": ["Die Wellen werden etwas höher.", "Noch höher, und Noten steigen aus dem Korb."],
	"funnel": ["Die Krüge kreisen etwas flotter.", "Mit goldenem Wirbelsturm über der Mitte."],
	"oasis": ["Ein Springbrunnen sprudelt im Teich.", "Ein Kamel nimmt ein Bad, dazu zwei Türme."],
	"fennek": ["Zwei Sandfüchse halten Wache.", "Mit Schlafmütze, Mond und Sternen."],
	"scarab": ["Die Käfer fliegen ein Stück höher.", "Noch höher, vor einer großen Tempelwand."],
	"genie": ["Der Dschinni reckt sich etwas höher.", "Noch höher, bis über die Türme des Palasts."],
	"pyramid": ["Die Wagen rollen etwas flotter.", "Mit goldener Sonne und noch etwas mehr Schwung."],
	"husky": ["Die Huskys laufen etwas schneller, Fahnen wehen am Weg.", "Ein riesiger Schneehusky schaut zu."],
	"angler": ["Die Fische zappeln etwas höher.", "Hinten taucht ein singender Wal auf."],
	"skate": ["Lichterketten über dem Eis.", "Mit Eiskristallen und schwebenden Schneesternen."],
	"polar": ["Zwei kleine Eisbären schauen zu.", "Mit leuchtendem Bogen aus Eis."],
	"snowtower": ["Zwei Schneekinder feuern dich an.", "Mit Lichterketten bis zum Hut."],
	"skilift": ["Pinguine wedeln die Piste hinunter.", "Mit goldenem Schneestern auf dem Gipfel."],
	"aurora": ["Leuchtende Eiskristalle rundherum.", "Sterne tanzen über dem Nordlicht."],
	"iglu": ["Zwei Pinguine halten Wache.", "Mit Bommelmütze und funkelnden Sternen."],
	"bob": ["Der Bob gleitet ein wenig flotter.", "Goldener Bob, noch etwas flotter."],
	"floe": ["Die Schollen wippen etwas mehr.", "Noch etwas mehr Wellengang."],
	"zip": ["Die Affen schwingen etwas flotter.", "Goldene Rollen, noch etwas flotter."],
	"croc": ["Fackeln und Blüten säumen den Kanal.", "Ein Riesenkrokodil mit Krone gähnt dazu."],
	"jumbo": ["Seifenblasen schweben über dem Teich.", "Zwei goldene Elefanten schauen zu."],
	"chameleon": ["Bunte Riesenpilze rundherum.", "Mit leuchtendem Ring in allen Farben."],
	"ape": ["Drei Affen feuern dich an.", "König Banane schaut von seinem Thron zu."],
	"treetop": ["Zwei Baumhäuser in der Krone.", "Sternfrüchte leuchten rund um die Krone."],
	"falls": ["Fackeln und Papageien auf dem Felsen.", "Mit Regenbogen über dem Wasserfall."],
	"toucan": ["Riesenblüten rundherum.", "Mit goldenem Nest auf der Krone."],
	"temple": ["Zwei Froschwächter mit Bambusstab.", "Das goldene Auge schwebt über dem Tempel."],
	"lily": ["Die Frösche hüpfen etwas höher.", "Noch ein bisschen höher."],
	"comet": ["Die Sterne ziehen etwas schneller.", "Goldene Sternschnuppen."],
	"lambs": ["Drei Schafe schauen zu.", "Mit schlafendem Mond und Sternen über dem Bett."],
	"windmill": ["Bunte Windräder rundherum.", "Mit einem Ring aus leuchtenden Sternen."],
	"moonlift": ["Zwei Schafe schlafen am Mast.", "Mit Sternenhimmel über dem Regenbogen."],
	"airship": ["Kleine Ballons begleiten das Schiff.", "Mit großem Regenbogen über der Wolke."],
	"unicorns": ["Zuckerstangen mit Sternen rundherum.", "Mit Riesenregenbogen über dem Turm."],
	"storm": ["Goldene Blitze am Rand der Strecke.", "Eine Riesenwolke mit Blitzkrone schaut zu."],
	"drake": ["Drei Drachenkinder winken.", "Mit Regenbogen und Sternen über der Burg."],
	"dreamland": ["Zwei Schafe halten mit Laternen Wache.", "Mit Regenbogen über dem Bett."],
	"moby": ["Zwei Walkinder schwimmen nebenher.", "Der große Wal trägt eine Krone aus Gold und Perlen."],
	"seahorses": ["Perlen und Seesterne rundherum.", "Mit leuchtenden Korallenbögen und Riesenperle."],
	"medusa": ["Leuchtquallen rund um das Riff.", "Ein Neptunthron ganz oben auf dem Riff."],
	"clams": ["Seesterne tanzen am Rand mit.", "Mit einem Muschelbogen über der Perle."],
	"manta": ["Kleine Rochen fliegen im Schwarm mit.", "Ein versunkener Tempel rund um das Riff."],
	"puffer": ["Kugelfischkinder pusten mit.", "Mit goldenem Dreizack und Blasenkranz."],
	"kraken": ["Fässer und Laternen am Meeresgrund.", "Zwei Leuchttürme aus Koralle und eine Goldkette."],
	"subs": ["Leuchtquallen über der Strecke.", "Eine versunkene Kuppelstadt hinter der Höhle."],
	"turtles": ["Schildkrötenkinder schauen aus dem Sand.", "Mit einem großen Korallentor über der Strömung."],
	"wreck": ["Zwei Krebse halten mit Laternen Wache.", "Volle Segel aus Seegras und Goldschatz am Heck."],
	"dream": ["Die Wolken steigen ein Stück höher.", "Noch höher, bis fast zur Sonne."],
	"cups": ["Die Tassen wippen sanft auf und ab.", "Noch etwas mehr Wippen und Goldrand."],
	"bumper": ["Die Krabben fahren ein wenig flotter.", "Goldene Krabben, noch etwas flotter."],
	"jelly": ["Schwebt ein Stück höher hinaus.", "Noch höher, mit Blick über den ganzen Park."],
	"ghost": ["Glitzernde Geister und etwas mehr Fahrt.", "Die goldene Spukvilla."],
	"balloons": ["Die Ballons steigen ein Stück höher.", "Hoch hinaus mit wunderbarer Aussicht."],
	"train": ["Die Lok dampft etwas flotter.", "Goldene Lok und Lichter am ganzen Gleis."],
	"bus": ["Der Bus kreist ein wenig flotter.", "Der goldene Bus."],
	"sled": ["Etwas höhere Schneehügel.", "Noch schönere Hügel zum Drübergleiten."],
	"giraffe": ["Der Hals wächst ein Stück.", "Der Hals wächst noch weiter. Beste Aussicht!"],
	"bees": ["Der Bienenstock hebt sich, alles etwas flotter.", "Noch höher, mit goldenen Bienen."],
	"splash": ["Sanfte Wellen und etwas mehr Fahrt.", "Schöne Wellen und goldene Boote."],
	"fun": ["Die Wackelplatten hüpfen ein bisschen.", "Noch mehr Quatsch in Gold."],
	"octo": ["Der Krake wippt sanft mit.", "Der goldene Krake hebt die Arme etwas höher."],
	"mouse": ["Die Mäuse fahren ein wenig flotter.", "Goldene Mäuse, noch etwas flotter."],
	"rollpizza": ["Rollt ein Stück höher.", "Noch ein bisschen höher und weiter."],
	"cycle": ["Die Räder rollen leichter.", "Goldene Räder über den Wolken."],
	"flume": ["Etwas mehr Strömung.", "Noch etwas mehr Strömung und goldene Stämme."],
	"washer": ["Die Trommel hebt sich ein wenig.", "Die goldene Trommel hebt sich noch etwas mehr."],
	"disco": ["Die Tanzfläche hebt sich leicht.", "Noch etwas höher, mit noch mehr Lichtern."],
	"raft": ["Kleine Wellen und etwas mehr Strömung.", "Schöne Wellen und goldene Boote."],
	"space": ["Das Rad neigt sich etwas mehr.", "Noch etwas mehr Neigung und Sternenglanz."],
	"panda": ["Schaukelt ein Stück höher.", "Noch ein bisschen höher, der Panda strahlt."],
	"prop": ["Dreht sich ein wenig flotter.", "Goldener Flügel mit ganz viel Aussicht."],
	"puppet": ["Mehr Konfetti und glänzende Lichter.", "Das goldene Puppentheater."],
	"stage": ["Mehr Funken und Scheinwerfer.", "Die goldene Bühne mit Konfettiregen."],
	"volcano": ["Wippt ein Stück höher aus dem Krater.", "Noch etwas höher, mit goldener Kugel."],
}

## Alles, was in den Rucksack passt. "held" ist das Modell in der Hand, "pic" das Bild.
const THINGS := {
	"ice": {"name": "Eis", "kind": "eat"}, "fries": {"name": "Pommes", "kind": "eat"}, "pretzel": {"name": "Brezel", "kind": "eat"},
	"popcorn": {"name": "Popcorn", "kind": "eat"}, "fruit": {"name": "Obst", "kind": "eat"}, "donut": {"name": "Donut", "kind": "eat"},
	"floss": {"name": "Zuckerwatte", "kind": "eat"}, "pizza": {"name": "Pizza", "kind": "eat"}, "burger": {"name": "Burger", "kind": "eat"},
	"cup": {"name": "Becher", "kind": "drink"}, "lolly": {"name": "Lolli", "kind": "eat"},
	# dasselbe klein (1) und groß (3)
	"ice1": {"name": "Kleines Eis", "kind": "eat"}, "ice3": {"name": "Eisberg", "kind": "eat"},
	"fries1": {"name": "Kleine Pommes", "kind": "eat"}, "fries3": {"name": "Pommeseimer", "kind": "eat"},
	"pretzel1": {"name": "Brezelchen", "kind": "eat"}, "pretzel3": {"name": "Riesenbrezel", "kind": "eat"},
	"popcorn1": {"name": "Kleines Popcorn", "kind": "eat"}, "popcorn3": {"name": "Kinoeimer", "kind": "eat"},
	"fruit1": {"name": "Apfel", "kind": "eat"}, "fruit3": {"name": "Obstkorb", "kind": "eat"},
	"donut1": {"name": "Mini-Donut", "kind": "eat"}, "donut3": {"name": "Donutturm", "kind": "eat"},
	"floss1": {"name": "Kleine Zuckerwatte", "kind": "eat"}, "floss3": {"name": "Riesenwolke", "kind": "eat"},
	"pizza1": {"name": "Kleine Pizza", "kind": "eat"}, "pizza3": {"name": "Riesenpizza", "kind": "eat"},
	"burger1": {"name": "Miniburger", "kind": "eat"}, "burger3": {"name": "Turmburger", "kind": "eat"},
	"cup1": {"name": "Kleiner Becher", "kind": "drink"}, "cup3": {"name": "XXL-Becher", "kind": "drink"},
	"plush": {"name": "Kuschelbär", "kind": "toy"}, "duck": {"name": "Badeente", "kind": "toy"}, "pinwheel": {"name": "Windrad", "kind": "toy"},
	"pokal": {"name": "Pokal", "kind": "toy"}, "map": {"name": "Parkplan", "kind": "toy"}, "umbrella": {"name": "Regenschirm", "kind": "toy"},
	"camera": {"name": "Spielzeugkamera", "kind": "toy"},
	"hat0": {"name": "Hasenohren", "kind": "hat"}, "hat1": {"name": "Zauberhut", "kind": "hat"}, "hat2": {"name": "Krone", "kind": "hat"},
	"hat3": {"name": "Blumenkranz", "kind": "hat"}, "hat4": {"name": "Strohhut", "kind": "hat"}, "hat5": {"name": "Hexenhut", "kind": "hat"}, "hat6": {"name": "Bommelmütze", "kind": "hat"},
	"hat7": {"name": "Kochmütze", "kind": "hat"}, "hat8": {"name": "Piratenhut", "kind": "hat"}, "hat9": {"name": "Astronautenhelm", "kind": "hat"}, "hat11": {"name": "Feenkranz", "kind": "hat"},
	"hat13": {"name": "Dino-Kapuze", "kind": "hat"}, "hat14": {"name": "Roboterkopf", "kind": "hat"}, "hat15": {"name": "Wikingerhelm", "kind": "hat"},
	"bigbear": {"name": "Riesen-Kuschelbär", "kind": "toy"}, "horse": {"name": "Steckenpferd", "kind": "toy"}, "sword": {"name": "Schaumschwert", "kind": "toy"},
	"balloon": {"name": "Luftballon", "kind": "balloon"},
}

## Speisekarten: [Name, Preis mal, Sättigung mal, Spaß mal, Ding]
## Essen und Trinken gibt es immer klein, mittel und groß: ein, zwei oder drei Bissen.
const MENU := {
	"ice": [["Eine Kugel", 0.7, 0.65, 0.7, "ice1"], ["Zwei Kugeln", 1.0, 1.0, 1.0, "ice"], ["Eisberg", 1.7, 1.7, 1.6, "ice3"]],
	"fries": [["Kleine Tüte", 0.7, 0.65, 0.7, "fries1"], ["Pommes", 1.0, 1.0, 1.0, "fries"], ["Pommeseimer", 1.7, 1.7, 1.5, "fries3"]],
	"pretzel": [["Brezelchen", 0.7, 0.65, 0.7, "pretzel1"], ["Brezel", 1.0, 1.0, 1.0, "pretzel"], ["Riesen-Käsebrezel", 1.7, 1.7, 1.5, "pretzel3"]],
	"popcorn": [["Kleine Tüte", 0.7, 0.65, 0.7, "popcorn1"], ["Große Tüte", 1.0, 1.0, 1.0, "popcorn"], ["Kinoeimer", 1.7, 1.7, 1.6, "popcorn3"]],
	"fruit": [["Apfel", 0.7, 0.65, 0.8, "fruit1"], ["Obstspieß", 1.0, 1.0, 1.1, "fruit"], ["Obstkorb", 1.7, 1.7, 1.4, "fruit3"]],
	"donut": [["Mini-Donut", 0.7, 0.65, 0.7, "donut1"], ["Streuseldonut", 1.0, 1.0, 1.0, "donut"], ["Donutturm", 1.7, 1.7, 1.6, "donut3"]],
	"floss": [["Kleine Wolke", 0.7, 0.65, 0.7, "floss1"], ["Rosa Wolke", 1.0, 1.0, 1.0, "floss"], ["Riesenwolke", 1.7, 1.7, 1.6, "floss3"]],
	"pizza": [["Kinderstück", 0.7, 0.65, 0.7, "pizza1"], ["Pizzastück", 1.0, 1.0, 1.0, "pizza"], ["Riesenstück", 1.7, 1.7, 1.5, "pizza3"]],
	"burger": [["Miniburger", 0.7, 0.65, 0.7, "burger1"], ["Cheeseburger", 1.0, 1.0, 1.0, "burger"], ["Turmburger", 1.7, 1.7, 1.5, "burger3"]],
	"drink": [["Kleine Limo", 0.7, 0.65, 0.7, "cup1"], ["Große Limo", 1.0, 1.0, 1.0, "cup"], ["XXL-Limo", 1.7, 1.7, 1.4, "cup3"]],
	"slush": [["Kleiner Slush", 0.7, 0.65, 0.7, "cup1"], ["Großer Slush", 1.0, 1.0, 1.0, "cup"], ["Regenbogen XXL", 1.7, 1.7, 1.6, "cup3"]],
	"cocoa": [["Kleiner Kakao", 0.7, 0.65, 0.7, "cup1"], ["Großer Kakao", 1.0, 1.0, 1.0, "cup"], ["Kakaoeimer", 1.7, 1.7, 1.5, "cup3"]],
	"hat": [["Hasenohren", 0.8, 1, 1, "hat0"], ["Zauberhut", 1.0, 1, 1, "hat1"], ["Krone", 1.8, 1, 1.4, "hat2"]],
	"plush": [["Kuschelbär", 1.0, 1, 1.2, "plush"], ["Badeente", 0.6, 1, 0.9, "duck"], ["Windrad", 0.7, 1, 1, "pinwheel"]],
	"balloon": [["Luftballon", 1.0, 1, 1, "balloon"]],
	"umbrella": [["Regenschirm", 1.0, 1, 1, "umbrella"]],
	"info": [["Parkplan", 1.0, 1, 1, "map"], ["Spielzeugkamera", 1.0, 1, 1, "camera"]],
	"paint": [["Tiger", 1.0, 1, 1, "tiger"], ["Abwaschen", 0.0, 1, 0.2, "wash"]],
	"shirt": [["Rot", 1.0, 1, 1, "shirt0"], ["Gelb", 1.0, 1, 1, "shirt1"], ["Blau", 1.0, 1, 1, "shirt2"], ["Grün", 1.0, 1, 1, "shirt3"], ["Lila", 1.0, 1, 1, "shirt4"], ["Rosa", 1.0, 1, 1, "shirt5"]],
}

const PATH_COST := 10
const RIDE_GROUPS := {"spin": "Rundherum", "high": "Hoch hinaus", "track": "Schienen", "water": "Wasser", "fun": "Quatsch", "show": "Shows"}
const DECO_GROUPS := {"way": "Am Weg", "play": "Zum Spielen", "park": "Park", "room": "Kinderzimmer", "garden": "Ameisengarten", "sea": "Unterwasser", "pirate": "Piraten", "jungle": "Dschungel", "space": "Weltall", "fairy": "Märchen"}
const GROUPS := {"food": "Essen", "drink": "Trinken", "fun": "Andenken", "service": "Service"}
const MAX_LEVEL := 3


static func item(id: String) -> Dictionary:
	if land != "" and LOCAL.has(land) and LOCAL[land].has(id):
		var k := id + "@" + land
		if not _local.has(k):
			_local[k] = ITEMS[id].merged(LOCAL[land][id], true)
		return _local[k]
	return ITEMS[id]


## Dieselbe Bude heißt in jedem Land anders.
const LOCAL := {
	"desert": {
		"cocoa": {"name": "Minztee-Stube", "text": "Süßer Tee mit frischer Minze. Toll bei Regen und nach Sonnenuntergang."},
		"slush": {"name": "Dattelmilch-Bude", "text": "Kalte Milch mit süßen Datteln. Das Beste gegen die Hitze!"},
		"carousel": {"name": "Kamelkarussell"},
		"cups": {"name": "Teekannenwirbel"},
		"bumper": {"name": "Käferscooter"},
		"slide": {"name": "Dünenrutsche"},
		"tree": {"name": "Schirmakazie"},
		"pine": {"name": "Riesenkaktus"},
		"hedge": {"name": "Kaktushase"},
		"palm": {"name": "Dattelpalme"},
		"mushroom": {"name": "Sandsteinpilz"},
		"flowers": {"name": "Kaktusbeet"},
		"bin": {"name": "Müllkäfer"},
		"hotel_tent": {"name": "Nomadenlager", "text": "Bunte Zelte rund ums Lagerfeuer. 6 Betten."},
		"hotel_shroom": {"name": "Lehmhaus-Pension", "text": "Kühle Zimmer unter runden Kuppeln. 14 Betten."},
		"hotel_castle": {"name": "Wüstenpalast", "text": "Schlafen wie in Tausendundeiner Nacht. 30 Betten."},
	},
	"snow": {
		"cocoa": {"text": "Warmer Kakao mit Marshmallows. Hier will ihn jeder!"},
		"slush": {"name": "Beerenpunsch", "text": "Heiß, süß und voller Beeren. Wärmt bis in die Zehen.", "hot": false, "rain": true},
		"donut": {"name": "Waffelbude", "text": "Warme Waffeln mit Sahne und Beeren."},
		"fruit": {"name": "Suppenküche", "text": "Heiße Gemüsesuppe. Gesund, davon wird keinem schlecht."},
		"carousel": {"name": "Rentierkarussell"},
		"cups": {"name": "Kakaobecher"},
		"bumper": {"name": "Pinguinscooter"},
		"slide": {"name": "Eisrutsche"},
		"tree": {"name": "Winterapfelbaum"},
		"pine": {"name": "Lichtertanne"},
		"hedge": {"name": "Schneehase"},
		"palm": {"name": "Eispalme"},
		"mushroom": {"name": "Schneepilz"},
		"flowers": {"name": "Winterbeet"},
		"bin": {"name": "Müll-Yeti"},
		"hotel_tent": {"name": "Igludorf", "text": "Vier Iglus rund ums Lagerfeuer. 6 Betten."},
		"hotel_shroom": {"name": "Berghütte", "text": "Kuschelige Zimmer mit Kamin. 14 Betten."},
		"hotel_castle": {"name": "Eisschloss", "text": "Schlafen wie die Schneekönigin. 30 Betten."},
	},
	"jungle": {
		"cocoa": {"name": "Kokosnuss-Bar", "text": "Frisch aufgeschlagen, mit Strohhalm und Schirmchen. Schmeckt auch im Regen."},
		"slush": {"name": "Mangosaft", "text": "Süß, orange und eiskalt. An heißen Tagen der Renner."},
		"fruit": {"name": "Bananenspieße", "text": "Obst vom Baum auf den Spieß. Davon wird keinem schlecht."},
		"carousel": {"name": "Dschungelkarussell"},
		"cups": {"name": "Kokosnusswirbel"},
		"bumper": {"name": "Schildkrötenscooter"},
		"slide": {"name": "Schlangenrutsche"},
		"tree": {"name": "Orchideenbaum"},
		"pine": {"name": "Farnpalme"},
		"hedge": {"name": "Blätterhase"},
		"palm": {"name": "Kokospalme"},
		"mushroom": {"name": "Feuerpilz"},
		"flowers": {"name": "Tropenbeet"},
		"bin": {"name": "Fresspflanze"},
		"hotel_tent": {"name": "Safarilager", "text": "Vier Zelte rund ums Lagerfeuer. 6 Betten."},
		"hotel_shroom": {"name": "Baumhaus-Lodge", "text": "Schlafen hoch oben zwischen den Blättern. 14 Betten."},
		"hotel_castle": {"name": "Tempelpalast", "text": "Schlafen wie ein Dschungelkönig. 30 Betten."},
	},
	"cloud": {
		"drink": {"name": "Regenbogenlimo", "text": "Sechs Farben in einem Glas, und obendrauf ein Wölkchen."},
		"ice": {"name": "Wolkeneis", "text": "Federleicht und himmlisch kalt. Schmilzt langsamer, als man denkt."},
		"donut": {"name": "Sternenbäckerei", "text": "Kekse vom Himmel, mit Zuckerguss und bunten Streuseln."},
		"firstaid": {"name": "Schutzengelstation"},
		"cups": {"name": "Wolkentassen"},
		"bumper": {"name": "Sternenscooter"},
		"slide": {"name": "Regenbogenrutsche"},
		"tree": {"name": "Zuckerwattebaum"},
		"pine": {"name": "Baisertanne"},
		"hedge": {"name": "Wolkenhase"},
		"palm": {"name": "Regenbogenpalme"},
		"mushroom": {"name": "Bonbonpilz"},
		"flowers": {"name": "Sternblumenbeet"},
		"bin": {"name": "Gewitterwölkchen"},
		"hotel_tent": {"name": "Himmelbettchen", "text": "Drei Himmelbetten unter Sternen. 6 Betten."},
		"hotel_shroom": {"name": "Mondhotel", "text": "Schlafen, wo der Mond schläft. 14 Betten."},
		"hotel_castle": {"name": "Himmelsschloss", "text": "Schlafen über allen Wolken. 30 Betten."},
	},
	"deep": {
		"drink": {"name": "Blubberlimo", "text": "Blau wie das Meer und voller Blasen. Kitzelt in der Nase!"},
		"ice": {"name": "Muscheleis", "text": "Kugeln wie Perlen in einer knusprigen Waffel."},
		"donut": {"name": "Muschelkekse", "text": "Warm aus dem Ofen, mit Zuckerrand und einer süßen Perle."},
		"firstaid": {"name": "Rettungsring-Station"},
		"cups": {"name": "Schneckenwirbel"},
		"bumper": {"name": "Fischscooter"},
		"slide": {"name": "Krakenrutsche"},
		"tree": {"name": "Korallenbaum"},
		"pine": {"name": "Tangtanne"},
		"hedge": {"name": "Korallenhase"},
		"palm": {"name": "Federsternpalme"},
		"mushroom": {"name": "Quallenpilz"},
		"flowers": {"name": "Anemonenbeet"},
		"bin": {"name": "Müll-Kugelfisch"},
		"hotel_tent": {"name": "Muschelbettchen", "text": "Drei Riesenmuscheln mit weichen Kissen. 6 Betten."},
		"hotel_shroom": {"name": "Schneckenhaus-Pension", "text": "Gemütliche Zimmer in vielen Windungen. 14 Betten."},
		"hotel_castle": {"name": "Neptunpalast", "text": "Schlafen wie der König der Meere. 30 Betten."},
	},
}
static var _local := {}


## Speisekarte mit den Namen des Landes
static func menu(id: String) -> Array:
	var names: Array = {"desert": {"cocoa": ["Kleines Teeglas", "Großer Minztee", "Teekanne"], "slush": ["Kleine Dattelmilch", "Große Dattelmilch", "Dattelmilch XXL"]},
		"snow": {"slush": ["Kleiner Beerenpunsch", "Großer Beerenpunsch", "Punschkrug"], "donut": ["Waffelherz", "Beerenwaffel", "Waffelturm"], "fruit": ["Tasse Suppe", "Teller Suppe", "Suppentopf"]},
		"jungle": {"cocoa": ["Kleine Kokosnuss", "Große Kokosnuss", "Riesenkokosnuss"], "slush": ["Kleiner Mangosaft", "Großer Mangosaft", "Mango XXL"], "fruit": ["Banane", "Bananenspieß", "Dschungelspieß"]},
		"cloud": {"drink": ["Kleine Regenbogenlimo", "Große Regenbogenlimo", "Regenbogenlimo XXL"], "ice": ["Ein Wölkchen", "Zwei Wölkchen", "Wolkenberg"], "donut": ["Kleiner Sternkeks", "Großer Sternkeks", "Sternenturm"]},
		"deep": {"drink": ["Kleine Blubberlimo", "Große Blubberlimo", "Blubberlimo XXL"], "ice": ["Eine Perlenkugel", "Zwei Perlenkugeln", "Perlenberg"], "donut": ["Kleiner Muschelkeks", "Großer Muschelkeks", "Muschelturm"]}}.get(land, {}).get(id, [])
	if names.is_empty():
		return MENU[id]
	return range(MENU[id].size()).map(func(i: int) -> Array: return [names[i]] + (MENU[id][i] as Array).slice(1))


## Diese Dinge dürfen auch direkt auf einem Weg stehen, dann rücken sie an den Rand.
const STREET := ["bench", "planter", "drinkwell", "signpost", "lounger", "swingseat", "bin", "cam", "lamp", "lantern", "flag", "speaker", "cane", "gnome", "barrels", "chest", "cannon", "parrot", "anchor", "skullflag",
	"torch", "idol", "rocket", "ufo", "alien", "dish", "crystal", "shroomhouse", "glowflower", "heart", "dragon", "blocks", "spintop", "dicetower", "toybot", "daisy", "berry", "dewleaf", "coral", "pearl", "krakel", "diver"]


static func ids(cat: String) -> Array:
	return ITEMS.keys().filter(func(k: String) -> bool: return ITEMS[k].cat == cat)


static var land := ""              ## Land, dessen Kleid die Modelle tragen, siehe dress_desert.gd
static var _worn := {}

static func mesh(name: String) -> Mesh:
	if land != "":
		var n := name + "__" + land
		if not _worn.has(n):
			_worn[n] = ResourceLoader.exists("res://assets/meshes/%s.res" % n)
		if _worn[n]:
			return load("res://assets/meshes/%s.res" % n)
	return load("res://assets/meshes/%s.res" % name)


static var _pics := {}

## Nach dem Laden eines Landespakets: vergessen, was es vorher nicht gab.
static func forget() -> void:
	_worn.clear()
	_pics.clear()


static func pic(id: String) -> Texture2D:
	var k := id if land == "" else id + "__" + land
	if not _pics.has(k):
		_pics[k] = load("res://assets/thumbs/%s.png" % (k if ResourceLoader.exists("res://assets/thumbs/%s.png" % k) else id))
	return _pics[k]


## Aus "ice3" wird ["ice", 3]. Ohne Zahl ist es die mittlere Größe.
static func portion(id: String) -> Array:
	if ModelsFood.CUT.has(id.left(-1)) and id.right(1) in ["1", "3"]:
		return [id.left(-1), int(id.right(1))]
	return [id, 2]


static func thing_id(base: String, size: int) -> String:
	return base if size == 2 else base + str(size)


static func thing_pic(id: String) -> Texture2D:
	if not _pics.has(id):
		_pics[id] = load("res://assets/thumbs/thing_%s.png" % id)
	return _pics[id]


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
		"lab": return 14.0
		"crew": return 9.0
		"hotel": return 0.0 if id == "land" else d.cost * 0.004
	return 0.0
