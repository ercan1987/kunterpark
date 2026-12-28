class_name HouseRooms
extends RefCounted
## Die Zimmer von Spukvilla und Lachhaus: Weg, Licht, Bewohner und Verstecke. Nur Daten, damit auch das Backen sie lesen kann.
##
## way: Punkte des Weges zwischen der Tür bei (0,0,0) und der Tür bei (0,end,14).
## stop: Hier wird es ganz langsam, damit man die Szene sehen kann (Tiefe z im Zimmer).
## act: [Modell, Ort, Drehung in Grad, Größe, Bewegung, Werte], siehe HouseTour._move().
## peek: Verstecke für die Kleinen zum Antippen.

const LEN := 14.0
const START := {"ghost": ["g_hall", "g_kitchen", "g_yard", "g_band"], "fun": ["f_floor", "f_mirror", "f_balls", "f_pie"], "fennek": ["n_dune", "n_tea", "n_lake", "n_gold"]}
const MOST := 10
const ADD := [2500, 4000, 6500, 10000, 15000, 22000]      ## das 5. bis 10. Zimmer
const SWAP := 900                                          ## ein Zimmer umgestalten

const LIST := {
	"g_hall": {"kind": "ghost", "name": "Eingangshalle", "text": "Butler Klapper verbeugt sich, und die Bilder schauen dir nach.",
		"way": [Vector3(0.4, 0, 4.0), Vector3(-0.5, 0, 8.0), Vector3(-0.2, 0, 11.0)], "stop": 4.6,
		"air": Color("4a3b63"), "lamps": [[Vector3(0, 3.3, 7.0), Color("ffc480"), 3.0, 8.5], [Vector3(0, 2.6, 1.6), Color("b48aff"), 1.4, 5.0]],
		"act": [["house_chandelier", Vector3(0, 4.9, 7.0), Vector3.ZERO, 1.0, "sway", {"a": 7.0, "s": 1.1}],
			["house_butler", Vector3(1.9, 0.25, 8.6), Vector3(0, 205, 0), 1.35, "bow", {"r": 6.6, "snd": "hello"}],
			["house_helmet", Vector3(-3.6, 1.62, 4.4), Vector3(0, 60, 0), 1.0, "jump", {"r": 3.0, "h": 0.55, "snd": "clank"}],
			["house_helmet", Vector3(3.6, 1.62, 4.4), Vector3(0, -60, 0), 1.0, "jump", {"r": 1.8, "h": 0.7, "snd": "clank"}],
			["house_eyes", Vector3(-4.78, 2.9, 3.0), Vector3(0, 90, 0), 1.0, "look", {}], ["house_eyes", Vector3(4.78, 2.9, 5.6), Vector3(0, -90, 0), 1.0, "look", {}],
			["house_eyes", Vector3(-4.78, 2.9, 8.2), Vector3(0, 90, 0), 1.0, "look", {}], ["house_eyes", Vector3(4.78, 2.9, 10.8), Vector3(0, -90, 0), 1.0, "look", {}],
			["house_ghost", Vector3(-3.6, 1.6, 12.4), Vector3(0, 160, 0), 1.0, "slide", {"r": 6.0, "d": Vector3(0, 1.5, 0.9)}],
			["house_bat", Vector3(-2.0, 3.7, 9.0), Vector3.ZERO, 1.0, "orbit", {"R": 1.8, "s": 0.9, "flap": 11.0}]],
		"peek": [Vector3(-4.3, 1.4, 6.4), Vector3(4.3, 1.5, 7.2), Vector3(-2.7, 0.7, 5.2), Vector3(3.9, 3.6, 13.0), Vector3(2.4, 3.6, 9.4)]},
	"g_kitchen": {"kind": "ghost", "name": "Hexenküche", "text": "Im Kessel blubbert grüne Suppe, und die Töpfe fliegen umher.",
		"way": [Vector3(0.9, 0, 4.0), Vector3(0.7, 0, 8.0), Vector3(0.1, 0, 11.5)], "stop": 3.6,
		"air": Color("3f4a38"), "lamps": [[Vector3(-2.7, 2.6, 8.0), Color("8dff6a"), 2.6, 6.5], [Vector3(2.8, 1.6, 5.2), Color("ff9a4a"), 2.6, 6.0]],
		"act": [["house_cook", Vector3(-3.9, 0.9, 8.8), Vector3(0, 120, 0), 1.35, "bob", {"a": 0.12, "s": 2.0}],
			["house_spoon", Vector3(-2.7, 1.4, 8.0), Vector3(0, 0, 0), 1.0, "stir", {"R": 0.5, "s": 1.8}],
			["house_bubble", Vector3(-2.9, 1.7, 7.8), Vector3.ZERO, 1.0, "rise", {"h": 2.4, "s": 0.35, "ph": 0.0}], ["house_bubble", Vector3(-2.4, 1.7, 8.3), Vector3.ZERO, 1.3, "rise", {"h": 2.0, "s": 0.28, "ph": 0.4}],
			["house_bubble", Vector3(-3.1, 1.7, 8.2), Vector3.ZERO, 0.8, "rise", {"h": 2.8, "s": 0.42, "ph": 0.7}],
			["house_pot", Vector3(0.6, 3.3, 7.4), Vector3.ZERO, 1.2, "orbit", {"R": 1.7, "s": 0.7}], ["house_plate", Vector3(0.6, 3.6, 7.4), Vector3.ZERO, 1.1, "orbit", {"R": 1.9, "s": 0.7, "ph": 1.6, "tilt": 0.5}],
			["house_pot", Vector3(0.6, 3.0, 7.4), Vector3.ZERO, 0.9, "orbit", {"R": 1.6, "s": 0.7, "ph": 3.1}], ["house_plate", Vector3(0.6, 3.4, 7.4), Vector3.ZERO, 1.1, "orbit", {"R": 1.8, "s": 0.7, "ph": 4.7, "tilt": -0.5}],
			["house_ghost", Vector3(3.6, -1.6, 9.9), Vector3(0, 215, 0), 1.1, "pop", {"d": Vector3(0, 2.1, 0), "r": 3.4, "snd": "boo"}]],
		"peek": [Vector3(4.2, 2.4, 6.6), Vector3(-4.2, 2.6, 5.6), Vector3(2.7, 1.5, 9.8), Vector3(-1.4, 0.6, 9.9), Vector3(-3.4, 3.9, 12.0)]},
	"g_library": {"kind": "ghost", "name": "Flüsterbücherei", "text": "Bücher flattern wie Vögel, und eins hat Zähne.",
		"way": [Vector3(-0.6, 0, 3.6), Vector3(0.9, 0, 6.6), Vector3(-0.9, 0, 10.0)], "stop": 5.2,
		"air": Color("3b3154"), "lamps": [[Vector3(-2.2, 2.2, 4.2), Color("ffb868"), 2.4, 6.0], [Vector3(2.4, 2.8, 9.8), Color("c78bff"), 2.6, 6.5]],
		"act": [["house_grim", Vector3(2.9, 0.95, 9.6), Vector3(0, 205, 0), 1.0, "still", {}], ["house_grimlid", Vector3(2.9, 1.28, 9.6), Vector3(0, 205, 0), 1.0, "jaw", {"r": 6.8, "a": -62.0, "snd": "ooh"}],
			["house_book", Vector3(0, 3.2, 6.0), Vector3.ZERO, 1.0, "orbit", {"R": 2.6, "s": 0.8, "flap": 8.0}], ["house_book", Vector3(0, 3.7, 6.5), Vector3.ZERO, 0.8, "orbit", {"R": 2.1, "s": 1.0, "ph": 2.0, "flap": 9.0}],
			["house_book", Vector3(0, 2.8, 7.5), Vector3.ZERO, 0.9, "orbit", {"R": 3.0, "s": 0.7, "ph": 4.0, "flap": 8.5}], ["house_book", Vector3(0, 3.4, 9.5), Vector3.ZERO, 0.8, "orbit", {"R": 2.0, "s": -0.9, "ph": 1.0, "flap": 9.5}],
			["house_ghost", Vector3(-4.0, 3.4, 8.1), Vector3(0, 120, 0), 1.0, "bob", {"a": 0.15, "s": 1.6}],
			["house_ghost", Vector3(4.9, 1.5, 4.6), Vector3(0, -90, 0), 0.95, "slide", {"r": 2.6, "d": Vector3(-1.6, 0, 0), "snd": "giggle"}]],
		"peek": [Vector3(4.1, 3.6, 3.2), Vector3(-4.1, 1.2, 6.4), Vector3(-3.4, 0.7, 11.8), Vector3(3.6, 0.6, 11.6), Vector3(-2.2, 1.7, 5.0)]},
	"g_ball": {"kind": "ghost", "name": "Geisterball", "text": "Geisterpaare tanzen Walzer, und ein Gerippe spielt Orgel.",
		"way": [Vector3(-1.2, 0, 3.6), Vector3(-1.9, 0, 7.0), Vector3(-1.0, 0, 11.0)], "stop": 2.4,
		"air": Color("4c3672"), "lamps": [[Vector3(0.6, 3.6, 7.0), Color("ffb0dd"), 3.0, 8.5], [Vector3(2.8, 2.6, 11.0), Color("ffd98a"), 2.0, 5.5]],
		"act": [["house_chandelier", Vector3(1.2, 4.9, 6.6), Vector3.ZERO, 1.25, "sway", {"a": 4.0, "s": 0.9}],
			["house_pair", Vector3(1.6, 0.35, 6.6), Vector3.ZERO, 1.15, "waltz", {"R": 1.35, "s": 0.8}], ["house_pair", Vector3(1.6, 0.35, 6.6), Vector3.ZERO, 1.15, "waltz", {"R": 1.35, "s": 0.8, "ph": 2.1}],
			["house_pair", Vector3(1.6, 0.35, 6.6), Vector3.ZERO, 1.15, "waltz", {"R": 1.35, "s": 0.8, "ph": 4.2}],
			["house_skel", Vector3(2.9, 0.1, 11.4), Vector3(0, 25, 0), 1.2, "hop", {"a": 0.14, "s": 3.2}], ["house_ghost", Vector3(-4.0, 1.4, 9.0), Vector3(0, 110, 0), 0.95, "bob", {"a": 0.2, "s": 2.0}]],
		"peek": [Vector3(3.8, 1.2, 4.6), Vector3(-3.7, 0.7, 5.0), Vector3(4.0, 3.6, 9.2), Vector3(-3.9, 3.4, 11.6), Vector3(0.6, 3.0, 8.8)], "music": true},
	"g_spider": {"kind": "ghost", "name": "Spinnenkeller", "text": "Spinne Seraphina seilt sich ab und lüpft den Hut.",
		"way": [Vector3(-0.8, 0, 3.6), Vector3(-1.0, 0, 7.4), Vector3(0.6, 0, 11.0)], "stop": 3.9,
		"air": Color("36404f"), "lamps": [[Vector3(1.4, 2.8, 5.6), Color("8fc0ff"), 2.6, 7.0], [Vector3(-2.6, 1.8, 10.4), Color("9dff9a"), 1.8, 5.0]],
		"act": [["house_spider", Vector3(1.9, 6.2, 8.2), Vector3(0, 200, 0), 1.15, "pop", {"d": Vector3(0, -4.1, 0), "r": 7.0, "bob": 0.12, "slow": 1.6, "snd": "ooh"}],
			["house_spiderling", Vector3(-3.3, 0, 6.4), Vector3(0, 110, 0), 1.2, "hop", {"a": 0.35, "s": 3.0}], ["house_spiderling", Vector3(-2.9, 0, 7.4), Vector3(0, 100, 0), 1.0, "hop", {"a": 0.3, "s": 3.6, "ph": 1.0}],
			["house_spiderling", Vector3(-3.6, 0, 8.1), Vector3(0, 90, 0), 1.1, "hop", {"a": 0.4, "s": 2.7, "ph": 2.0}], ["house_spiderling", Vector3(3.6, 1.05, 4.2), Vector3(0, 210, 0), 1.1, "hop", {"a": 0.3, "s": 3.2, "ph": 0.6}],
			["house_bat", Vector3(0, 3.6, 11.0), Vector3.ZERO, 1.1, "orbit", {"R": 1.9, "s": 1.1, "flap": 12.0}], ["house_bat", Vector3(0, 3.2, 11.0), Vector3.ZERO, 0.9, "orbit", {"R": 1.5, "s": 1.3, "ph": 3.0, "flap": 13.0}]],
		"peek": [Vector3(-3.7, 1.5, 9.7), Vector3(3.6, 1.5, 12.1), Vector3(-4.0, 3.3, 5.8), Vector3(4.0, 0.7, 6.4), Vector3(-3.6, 0.8, 12.4)]},
	"g_yard": {"kind": "ghost", "name": "Mondgarten", "text": "Hinter jedem Stein versteckt sich jemand.",
		"way": [Vector3(0.9, 0, 3.6), Vector3(-0.9, 0, 7.4), Vector3(0.7, 0, 11.0)], "stop": 4.0,
		"air": Color("3a4a86"), "lamps": [[Vector3(-3.0, 3.6, 8.8), Color("cfe0ff"), 3.2, 9.0], [Vector3(2.2, 1.2, 10.4), Color("ffb45a"), 1.6, 4.5]],
		"act": [["house_ghost", Vector3(-3.4, -1.3, 2.7), Vector3(0, 60, 0), 1.0, "pop", {"d": Vector3(0, 1.75, 0), "r": 2.2, "snd": "boo"}], ["house_ghost", Vector3(3.3, -1.3, 6.2), Vector3(0, -90, 0), 1.1, "pop", {"d": Vector3(0, 1.8, 0), "r": 3.2, "snd": "giggle"}],
			["house_ghost", Vector3(-3.4, -1.3, 7.5), Vector3(0, 100, 0), 1.0, "pop", {"d": Vector3(0, 1.8, 0), "r": 2.8, "snd": "ooh"}], ["house_skel", Vector3(3.6, -1.9, 10.3), Vector3(0, -130, 0), 1.0, "pop", {"d": Vector3(0, 1.9, 0), "r": 3.4, "snd": "giggle"}],
			["house_ghost", Vector3(-3.8, -1.3, 12.0), Vector3(0, 130, 0), 1.0, "pop", {"d": Vector3(0, 1.8, 0), "r": 2.8, "snd": "boo"}],
			["house_bat", Vector3(-1.0, 3.7, 8.0), Vector3.ZERO, 1.1, "orbit", {"R": 2.4, "s": 0.9, "flap": 11.0}], ["house_bat", Vector3(-1.0, 3.3, 8.0), Vector3.ZERO, 0.9, "orbit", {"R": 2.0, "s": 1.1, "ph": 2.5, "flap": 12.0}]],
		"peek": [Vector3(3.9, 2.4, 3.6), Vector3(-3.9, 1.5, 5.9), Vector3(4.0, 1.4, 8.2), Vector3(-3.6, 2.7, 9.9), Vector3(2.4, 1.1, 12.0)]},
	"g_lab": {"kind": "ghost", "name": "Blubberlabor", "text": "Blitze zischen, und Klotz wacht auf.",
		"way": [Vector3(-0.5, 0, 3.6), Vector3(0.4, 0, 6.6), Vector3(-0.3, 0, 10.4)], "stop": 2.8,
		"air": Color("36585c"), "lamps": [[Vector3(2.2, 3.4, 6.4), Color("bfe6ff"), 2.8, 7.5], [Vector3(-2.8, 1.8, 4.8), Color("8dff6a"), 2.2, 5.5]],
		"act": [["house_klotz", Vector3(3.6, 0.92, 7.2), Vector3(0, -110, 0), 1.0, "rise_up", {"r": 6.4, "a": -88.0, "slow": 1.3, "snd": "hello"}],
			["house_blob", Vector3(-3.7, 0.75, 3.6), Vector3(0, 80, 0), 1.0, "hop", {"a": 0.5, "s": 2.4}], ["house_blob", Vector3(-3.7, 0.75, 6.2), Vector3(0, 90, 0), 0.9, "hop", {"a": 0.7, "s": 2.9, "ph": 1.0}],
			["house_blob", Vector3(3.8, 0.75, 11.4), Vector3(0, 230, 0), 1.0, "hop", {"a": 0.5, "s": 2.6, "ph": 2.0}],
			["house_bolt", Vector3(-3.9, 2.6, 9.4), Vector3(0, 20, 8), 1.5, "flash", {"s": 1.7, "snd": "zip"}], ["house_bolt", Vector3(4.0, 2.7, 2.6), Vector3(0, 200, 8), 1.2, "flash", {"s": 1.3, "ph": 2.0, "snd": "zip"}]],
		"peek": [Vector3(-3.6, 3.8, 5.0), Vector3(4.0, 2.2, 9.4), Vector3(-3.9, 0.8, 11.4), Vector3(4.2, 3.6, 12.2), Vector3(3.6, 1.5, 5.0)]},
	"g_bed": {"kind": "ghost", "name": "Monsterzimmer", "text": "Unter dem Bett wohnt Zottel. Er mag Socken.",
		"way": [Vector3(-0.9, 0, 3.8), Vector3(-1.1, 0, 7.6), Vector3(0.1, 0, 11.2)], "stop": 4.0,
		"air": Color("3f5478"), "lamps": [[Vector3(-0.4, 3.6, 7.0), Color("a8c8ff"), 2.4, 8.0], [Vector3(1.0, 1.1, 8.0), Color("ff9ad8"), 2.0, 4.6]],
		"act": [["house_monster", Vector3(3.4, 0.0, 8.4), Vector3(0, -100, 0), 1.0, "slide", {"r": 6.6, "d": Vector3(-1.75, 0, 0), "slow": 0.7, "bob": 0.05, "snd": "boo"}],
			["house_sock", Vector3(1.4, 0, 5.0), Vector3(0, 210, 0), 1.0, "hop", {"a": 0.4, "s": 3.0}], ["house_sock", Vector3(2.2, 0, 5.3), Vector3(0, 220, 0), 1.0, "hop", {"a": 0.35, "s": 3.4, "ph": 1.4}],
			["house_sock", Vector3(1.6, 0, 11.6), Vector3(0, 190, 0), 1.0, "hop", {"a": 0.45, "s": 2.8, "ph": 0.7}],
			["house_ghost", Vector3(-4.6, 0.7, 5.4), Vector3(0, 90, 0), 1.2, "slide", {"r": 2.6, "d": Vector3(1.3, 0, 0), "snd": "giggle"}],
			["deco_teddy", Vector3(-3.5, 0, 9.2), Vector3(0, 120, 0), 0.62, "sway", {"a": 8.0, "s": 2.2}]],
		"peek": [Vector3(4.0, 3.2, 6.4), Vector3(-3.5, 1.9, 11.6), Vector3(3.4, 2.3, 10.2), Vector3(-3.9, 3.9, 7.2), Vector3(3.9, 0.8, 12.6)]},
	"g_band": {"kind": "ghost", "name": "Knochenband", "text": "Drei Gerippe spielen auf, dass die Knochen klappern.",
		"way": [Vector3(-0.7, 0, 3.6), Vector3(-1.1, 0, 7.4), Vector3(-0.4, 0, 11.2)], "stop": 3.2,
		"air": Color("4a2f48"), "lamps": [[Vector3(1.6, 3.6, 7.6), Color("ffd9a0"), 4.2, 8.5], [Vector3(-2.4, 3.0, 7.0), Color("ff7f9f"), 3.0, 8.5]],
		"act": [["house_skel_xylo", Vector3(2.9, 0.5, 7.6), Vector3(0, -100, 0), 1.15, "hop", {"a": 0.12, "s": 4.2}], ["house_skel_bass", Vector3(3.3, 0.5, 5.5), Vector3(0, -80, 0), 1.2, "sway", {"a": 9.0, "s": 2.1}],
			["house_skel_drum", Vector3(3.3, 0.5, 9.8), Vector3(0, -120, 0), 1.15, "hop", {"a": 0.1, "s": 4.2, "ph": 1.6}],
			["house_ghost", Vector3(-3.6, 0.9, 5.2), Vector3(0, 90, 0), 0.8, "hop", {"a": 0.3, "s": 2.1}], ["house_ghost", Vector3(-3.7, 0.9, 8.8), Vector3(0, 90, 0), 0.85, "hop", {"a": 0.3, "s": 2.1, "ph": 1.0}]],
		"peek": [Vector3(-3.7, 1.7, 3.4), Vector3(4.1, 3.7, 4.0), Vector3(-3.8, 3.6, 10.4), Vector3(4.0, 3.6, 11.8), Vector3(-3.3, 0.7, 12.4)], "music": true},
	"g_attic": {"kind": "ghost", "name": "Donnerboden", "text": "Hinauf unters Dach, und dann saust es hinunter.",
		"way": [Vector3(0.2, 0.0, 1.4), Vector3(-0.3, 1.0, 4.2), Vector3(-0.4, 1.7, 6.6), Vector3(-0.1, 1.6, 8.0), Vector3(0.1, 0.5, 10.6), Vector3(0, 0.0, 12.6)], "stop": 6.6, "rush": 9.6,
		"air": Color("3d3846"), "lamps": [[Vector3(3.2, 3.2, 7.0), Color("9db8ff"), 3.8, 9.0], [Vector3(-2.6, 2.6, 5.0), Color("ffb868"), 3.0, 8.0]],
		"act": [["house_lid", Vector3(3.9, 1.0, 6.44), Vector3(0, 0, 0), 1.0, "jaw", {"r": 3.6, "a": -110.0}], ["house_skel", Vector3(3.9, -1.2, 7.0), Vector3(0, -90, 0), 0.8, "pop", {"d": Vector3(0, 1.9, 0), "r": 3.6, "snd": "boo"}],
			["house_bolt", Vector3(4.86, 2.9, 3.9), Vector3(0, -90, -20), 0.6, "flash", {"s": 1.1, "snd": "boom"}], ["house_bolt", Vector3(4.86, 2.9, 8.7), Vector3(0, -90, -30), 0.6, "flash", {"s": 0.9, "ph": 1.4, "snd": "boom"}],
			["house_bat", Vector3(-2.4, 3.9, 6.0), Vector3.ZERO, 1.0, "orbit", {"R": 1.4, "s": 1.2, "flap": 12.0}], ["house_bat", Vector3(-2.4, 3.5, 6.0), Vector3.ZERO, 1.0, "orbit", {"R": 1.8, "s": 1.0, "ph": 2.0, "flap": 11.0}],
			["house_ghost", Vector3(-3.6, 1.2, 11.6), Vector3(0, 150, 0), 1.0, "bob", {"a": 0.2, "s": 1.8}]],
		"peek": [Vector3(-3.7, 1.9, 3.2), Vector3(-3.8, 1.6, 5.0), Vector3(3.4, 3.6, 5.4), Vector3(-3.3, 2.2, 8.6), Vector3(3.5, 1.7, 11.6)]},

	"f_floor": {"kind": "fun", "name": "Wackelflur", "text": "Hier bleibt kein Brett still liegen.",
		"way": [Vector3(0.3, 0, 4.0), Vector3(-0.3, 0, 8.0), Vector3(0.2, 0, 11.0)], "stop": 0.0, "wobble": 0.13,
		"air": Color("c9b48a"), "lamps": [[Vector3(0, 3.6, 7.0), Color("fff0c8"), 2.4, 9.0]],
		"act": [["house_plank0", Vector3(0, 0.1, 2.4), Vector3.ZERO, 1.0, "tip", {"a": 9.0, "s": 2.6}], ["house_plank1", Vector3(0, 0.1, 3.7), Vector3.ZERO, 1.0, "tip", {"a": 9.0, "s": 2.9, "ph": 1.0}],
			["house_plank0", Vector3(0, 0.1, 5.0), Vector3.ZERO, 1.0, "tip", {"a": 9.0, "s": 2.4, "ph": 2.0}], ["house_plank1", Vector3(0, 0.1, 6.3), Vector3.ZERO, 1.0, "tip", {"a": 9.0, "s": 3.0, "ph": 3.0}],
			["house_plank0", Vector3(0, 0.1, 7.6), Vector3.ZERO, 1.0, "tip", {"a": 9.0, "s": 2.6, "ph": 4.0}], ["house_plank1", Vector3(0, 0.1, 8.9), Vector3.ZERO, 1.0, "tip", {"a": 9.0, "s": 2.8, "ph": 5.0}],
			["house_plank0", Vector3(0, 0.1, 10.2), Vector3.ZERO, 1.0, "tip", {"a": 9.0, "s": 2.5, "ph": 0.5}], ["house_plank1", Vector3(0, 0.1, 11.5), Vector3.ZERO, 1.0, "tip", {"a": 9.0, "s": 2.7, "ph": 1.5}],
			["house_clown", Vector3(3.2, 0, 8.6), Vector3(0, 215, 0), 1.0, "wiggle", {"a": 14.0, "s": 2.6}], ["house_clown", Vector3(-3.3, 0, 5.0), Vector3(0, 140, 0), 1.0, "wiggle", {"a": 12.0, "s": 3.0}]],
		"peek": [Vector3(3.4, 2.1, 4.2), Vector3(-3.4, 2.1, 7.4), Vector3(3.9, 3.8, 10.4), Vector3(-3.8, 0.8, 10.2), Vector3(2.6, 0.7, 12.4)]},
	"f_barrel": {"kind": "fun", "name": "Drehtonne", "text": "Die ganze Welt dreht sich, nur du nicht.",
		"way": [Vector3(0, 0.08, 1.6), Vector3(0, 0.08, 7.0), Vector3(0, 0.08, 12.4)], "stop": 0.0,
		"air": Color("8a78b8"), "lamps": [[Vector3(0, 1.8, 3.4), Color("fff0d0"), 2.2, 6.5], [Vector3(0, 1.8, 10.0), Color("ffd0f0"), 2.2, 6.5]],
		"act": [["house_barrel", Vector3(0, 1.85, 7.0), Vector3.ZERO, 1.0, "roll", {"s": 0.45}]],
		"peek": [Vector3(1.4, 2.4, 5.0), Vector3(-1.4, 1.2, 7.0), Vector3(1.4, 1.3, 9.0), Vector3(-1.3, 2.6, 10.6), Vector3(0.9, 3.1, 7.8)]},
	"f_mirror": {"kind": "fun", "name": "Zerrspiegel", "text": "Bist das wirklich du? So lang? So breit?",
		"way": [Vector3(-0.9, 0, 3.4), Vector3(0.8, 0, 6.6), Vector3(-0.8, 0, 10.2)], "stop": 5.0,
		"air": Color("a8cdd6"), "lamps": [[Vector3(0, 3.7, 4.0), Color("fff4dc"), 2.0, 7.0], [Vector3(0, 3.7, 10.0), Color("ffe0ee"), 2.0, 7.0]],
		"act": [["me", Vector3(-4.12, 0.22, 2.6), Vector3(0, 90, 0), Vector3(1.0, 2.2, 1.0), "mirror", {}], ["me", Vector3(4.12, 0.22, 3.8), Vector3(0, -90, 0), Vector3(2.0, 1.25, 1.0), "mirror", {}],
			["me", Vector3(-4.12, 0.22, 6.8), Vector3(0, 90, 0), Vector3(1.4, 0.8, 1.0), "mirror", {"wave": 0.5}], ["me", Vector3(4.12, 0.22, 8.0), Vector3(0, -90, 0), Vector3(1.2, 1.7, 1.0), "mirror", {"wave": 0.9}],
			["me", Vector3(-4.12, 2.95, 11.0), Vector3(0, 90, 180), Vector3(1.3, 1.7, 1.0), "mirror", {}], ["me", Vector3(4.12, 0.22, 12.2), Vector3(0, -90, 0), Vector3(0.7, 0.8, 1.0), "mirror", {}]],
		"peek": [Vector3(-3.3, 3.9, 4.8), Vector3(3.4, 3.9, 6.0), Vector3(-3.4, 0.7, 9.0), Vector3(3.4, 0.7, 10.2), Vector3(-2.6, 0.7, 12.8)]},
	"f_balls": {"kind": "fun", "name": "Bällebad", "text": "Bis zum Bauch in bunten Bällen, und eine Ente schwimmt mit.",
		"way": [Vector3(0.5, -0.1, 3.0), Vector3(-1.0, -0.25, 6.4), Vector3(1.0, -0.25, 9.6), Vector3(0.2, -0.05, 12.6)], "stop": 3.6, "wobble": 0.05,
		"air": Color("9fd0d8"), "lamps": [[Vector3(0, 3.7, 7.0), Color("fff4d8"), 2.6, 9.5]],
		"act": [["house_duck", Vector3(2.8, 0.2, 7.6), Vector3(0, 220, 0), 1.2, "float", {"a": 0.12, "s": 1.5}], ["house_duck", Vector3(-3.4, 0.2, 10.4), Vector3(0, 130, 0), 0.9, "float", {"a": 0.14, "s": 1.8, "ph": 1.0}],
			["house_balls", Vector3(-1.6, -0.3, 4.4), Vector3.ZERO, 1.0, "burst", {"r": 2.4, "h": 2.4, "snd": "pop"}], ["house_balls", Vector3(2.0, -0.3, 5.4), Vector3(0, 60, 0), 1.0, "burst", {"r": 2.2, "h": 2.8, "snd": "pop"}],
			["house_balls", Vector3(-2.8, -0.3, 8.2), Vector3(0, 120, 0), 1.1, "burst", {"r": 2.4, "h": 2.6, "snd": "pop"}], ["house_balls", Vector3(2.6, -0.3, 10.8), Vector3(0, 200, 0), 1.0, "burst", {"r": 2.4, "h": 2.6, "snd": "pop"}],
			["house_mouse", Vector3(-3.4, -1.6, 5.6), Vector3(0, 110, 0), 0.62, "pop", {"d": Vector3(0, 1.75, 0), "r": 2.6, "snd": "giggle"}]],
		"peek": [Vector3(3.6, 1.0, 4.0), Vector3(-3.7, 1.0, 7.4), Vector3(3.9, 3.4, 9.0), Vector3(-2.2, 1.0, 11.8), Vector3(1.8, 1.0, 12.2)]},
	"f_upside": {"kind": "fun", "name": "Kopfüberzimmer", "text": "Tisch und Sofa kleben an der Decke. Oder du?",
		"way": [Vector3(-0.8, 0, 3.6), Vector3(-1.2, 0, 7.0), Vector3(0.5, 0, 10.8)], "stop": 3.0,
		"air": Color("d9b8a0"), "lamps": [[Vector3(2.4, 2.4, 9.0), Color("ffe6a8"), 2.4, 7.5], [Vector3(-1.0, 3.0, 3.6), Color("fff4e0"), 1.8, 7.0]],
		"act": [["pet_cat", Vector3(1.6, 4.92, 4.4), Vector3(0, 200, 180), 1.1, "stroll", {"R": 1.2, "s": 0.5}], ["house_plate", Vector3(1.0, 3.5, 7.0), Vector3(180, 0, 0), 1.0, "spin", {"s": 1.2}],
			["house_clown", Vector3(-3.4, 5.0, 8.4), Vector3(0, 100, 180), 1.0, "wiggle", {"a": 10.0, "s": 2.4}], ["house_mouse", Vector3(3.6, 4.98, 11.4), Vector3(0, 200, 180), 0.6, "wiggle", {"a": 8.0, "s": 2.0}]],
		"peek": [Vector3(3.6, 3.2, 3.4), Vector3(-3.7, 3.4, 10.6), Vector3(3.4, 0.7, 6.4), Vector3(-3.6, 0.7, 6.0), Vector3(-2.4, 0.7, 12.4)]},
	"f_giant": {"kind": "fun", "name": "Riesentisch", "text": "Bist du geschrumpft? Vorsicht, der Löffel!",
		"way": [Vector3(0.2, 0, 3.8), Vector3(-0.2, 0, 7.2), Vector3(-0.4, 0, 10.6)], "stop": 4.2,
		"air": Color("d8bca0"), "lamps": [[Vector3(-2.6, 3.6, 6.2), Color("ffd890"), 2.6, 7.5], [Vector3(2.4, 3.4, 9.6), Color("fff4e0"), 2.0, 7.0]],
		"act": [["house_hand", Vector3(1.6, 7.4, 8.6), Vector3(0, 180, 0), 0.95, "pop", {"d": Vector3(0, -3.2, 0), "r": 6.6, "slow": 1.3, "bob": 0.2, "snd": "ooh"}],
			["house_mouse", Vector3(-3.2, 0, 9.4), Vector3(0, 130, 0), 1.0, "wiggle", {"a": 7.0, "s": 3.0}], ["house_mouse", Vector3(3.9, -2.4, 12.0), Vector3(0, 215, 0), 0.8, "pop", {"d": Vector3(0, 2.4, 0), "r": 3.6, "snd": "giggle"}]],
		"peek": [Vector3(-3.4, 2.5, 5.0), Vector3(3.5, 2.8, 4.6), Vector3(-1.9, 0.6, 6.0), Vector3(3.8, 0.7, 9.0), Vector3(-3.6, 1.6, 12.4)]},
	"f_air": {"kind": "fun", "name": "Pustegang", "text": "Sechs Windmaschinen, tausend Federn. Kitzelt es?",
		"way": [Vector3(0.6, 0, 3.6), Vector3(-0.6, 0, 7.0), Vector3(0.6, 0, 10.6)], "stop": 4.6, "wobble": 0.04,
		"air": Color("b8d8e8"), "lamps": [[Vector3(0, 3.7, 7.0), Color("fffaf0"), 2.4, 9.5]],
		"act": [["house_fan", Vector3(-4.24, 1.95, 3.0), Vector3(0, 90, 0), 1.0, "prop", {"s": 9.0}], ["house_fan", Vector3(4.24, 1.95, 3.0), Vector3(0, -90, 0), 1.0, "prop", {"s": 9.0}], ["house_fan", Vector3(-4.24, 1.95, 7.0), Vector3(0, 90, 0), 1.0, "prop", {"s": 9.0}],
			["house_fan", Vector3(4.24, 1.95, 7.0), Vector3(0, -90, 0), 1.0, "prop", {"s": 9.0}], ["house_fan", Vector3(-4.24, 1.95, 11.0), Vector3(0, 90, 0), 1.0, "prop", {"s": 9.0}], ["house_fan", Vector3(4.24, 1.95, 11.0), Vector3(0, -90, 0), 1.0, "prop", {"s": 9.0}],
			["house_feather", Vector3(0, 1.8, 5.0), Vector3.ZERO, 1.0, "drift", {"R": 2.4, "s": 0.8}], ["house_feather", Vector3(0, 2.4, 6.6), Vector3.ZERO, 0.8, "drift", {"R": 2.0, "s": 1.0, "ph": 1.0}], ["house_feather", Vector3(0, 1.4, 8.0), Vector3.ZERO, 1.1, "drift", {"R": 2.6, "s": 0.7, "ph": 2.0}],
			["house_feather", Vector3(0, 2.8, 9.4), Vector3.ZERO, 0.9, "drift", {"R": 2.2, "s": 0.9, "ph": 3.0}], ["house_feather", Vector3(0, 2.0, 11.0), Vector3.ZERO, 1.0, "drift", {"R": 2.4, "s": 0.8, "ph": 4.0}], ["house_scarf", Vector3(0, 3.2, 7.4), Vector3.ZERO, 1.2, "drift", {"R": 2.8, "s": 0.6, "ph": 5.0}],
			["hat0", Vector3(0, 2.6, 4.2), Vector3.ZERO, 1.2, "drift", {"R": 2.6, "s": 0.7, "ph": 2.6}], ["house_scarf", Vector3(0, 2.2, 10.0), Vector3.ZERO, 1.0, "drift", {"R": 2.6, "s": 0.75, "ph": 1.7}]],
		"peek": [Vector3(3.4, 0.7, 5.0), Vector3(-3.4, 0.7, 5.0), Vector3(3.6, 3.7, 8.8), Vector3(-3.6, 3.6, 9.2), Vector3(3.2, 0.7, 12.6)]},
	"f_pups": {"kind": "fun", "name": "Pupskissengang", "text": "Wer war das? Ich nicht!",
		"way": [Vector3(0.2, 0, 3.0), Vector3(-0.2, 0, 7.0), Vector3(0.2, 0, 11.0)], "stop": 0.0, "wobble": 0.03,
		"air": Color("b8a4d0"), "lamps": [[Vector3(0, 3.6, 7.0), Color("fff0f4"), 2.4, 9.5]],
		"act": [["house_cushion0", Vector3(0, 0, 3.0), Vector3(0, 180, 0), 0.95, "squash", {"snd": "pups"}], ["house_cushion1", Vector3(0, 0, 5.2), Vector3(0, 200, 0), 1.0, "squash", {"snd": "pups"}], ["house_cushion2", Vector3(0, 0, 7.4), Vector3(0, 165, 0), 0.95, "squash", {"snd": "pups"}],
			["house_cushion0", Vector3(0, 0, 9.6), Vector3(0, 190, 0), 1.0, "squash", {"snd": "pups"}], ["house_cushion1", Vector3(0, 0, 11.7), Vector3(0, 175, 0), 0.95, "squash", {"snd": "pups"}],
			["house_cushion2", Vector3(-3.4, 0, 4.4), Vector3(0, 130, 0), 1.3, "wiggle", {"a": 5.0, "s": 2.4}], ["house_cushion1", Vector3(3.5, 0, 6.6), Vector3(0, 230, 0), 1.35, "wiggle", {"a": 5.0, "s": 2.8}], ["house_cushion0", Vector3(-3.4, 0, 9.0), Vector3(0, 120, 0), 1.3, "wiggle", {"a": 5.0, "s": 2.1}],
			["house_clown", Vector3(3.4, 0, 11.0), Vector3(0, 220, 0), 1.0, "wiggle", {"a": 12.0, "s": 2.8}]],
		"peek": [Vector3(3.5, 1.0, 3.6), Vector3(-3.5, 1.7, 6.6), Vector3(3.8, 3.6, 8.6), Vector3(-3.6, 0.8, 11.4), Vector3(2.2, 0.7, 9.0)]},
	"f_pie": {"kind": "fun", "name": "Tortenschlacht", "text": "Die Clowns werfen Torten, aber zum Glück daneben.",
		"way": [Vector3(0.4, 0, 3.6), Vector3(-0.4, 0, 7.0), Vector3(0.3, 0, 10.6)], "stop": 3.4,
		"air": Color("e0b0bc"), "lamps": [[Vector3(0, 3.7, 7.0), Color("fff4e4"), 2.6, 9.5]],
		"act": [["house_clown", Vector3(3.9, 0.4, 5.6), Vector3(0, -105, 0), 1.0, "spring", {"a": 0.45, "s": 2.6}], ["house_clown", Vector3(-3.9, 0.4, 7.4), Vector3(0, 100, 0), 1.0, "spring", {"a": 0.45, "s": 2.9, "ph": 1.4}],
			["house_clown", Vector3(3.9, 0.4, 9.4), Vector3(0, -110, 0), 1.0, "spring", {"a": 0.45, "s": 2.4, "ph": 2.6}],
			["house_pie", Vector3(3.3, 2.0, 5.6), Vector3.ZERO, 1.2, "throw", {"to": Vector3(-4.8, 2.6, 6.4), "h": 1.5, "s": 0.42}], ["house_pie", Vector3(-3.3, 2.0, 7.4), Vector3.ZERO, 1.2, "throw", {"to": Vector3(4.8, 2.4, 8.2), "h": 1.6, "s": 0.36, "ph": 0.45}],
			["house_pie", Vector3(3.3, 2.0, 9.4), Vector3.ZERO, 1.2, "throw", {"to": Vector3(-4.8, 2.8, 10.2), "h": 1.4, "s": 0.4, "ph": 0.7}]],
		"peek": [Vector3(3.7, 1.8, 3.2), Vector3(-3.7, 1.8, 5.2), Vector3(-3.7, 1.9, 9.8), Vector3(3.7, 1.8, 11.4), Vector3(-2.4, 0.6, 12.6)]},
	"f_slide": {"kind": "fun", "name": "Rutschenturm", "text": "Setz dich hin und halt dich fest: sechs Meter hinunter!",
		"way": [Vector3(0.0, 0.0, 1.5), Vector3(1.6, -0.7, 3.2), Vector3(2.4, -1.5, 5.0), Vector3(0.6, -2.5, 6.6), Vector3(-1.8, -3.5, 7.8), Vector3(-2.4, -4.5, 9.6), Vector3(-0.7, -5.5, 11.6), Vector3(0, -5.95, 12.9)], "end": -6.0, "stop": 0.0, "sit": true, "rush": 7.0,
		"air": Color("7f98c8"), "lamps": [[Vector3(0, 2.8, 3.6), Color("fff0d0"), 2.4, 8.5], [Vector3(0, -2.4, 9.8), Color("ffd8e8"), 2.6, 8.5]],
		"act": [["house_duck", Vector3(3.2, -6.0, 9.4), Vector3(0, 210, 0), 1.2, "float", {"a": 0.1, "s": 1.6}], ["house_clown", Vector3(-3.4, -6.0, 12.2), Vector3(0, 150, 0), 1.0, "wiggle", {"a": 12.0, "s": 2.8}], ["house_clown", Vector3(3.2, -6.0, 12.4), Vector3(0, 215, 0), 1.0, "wiggle", {"a": 12.0, "s": 2.4}]],
		"peek": [Vector3(3.9, 1.0, 5.8), Vector3(-3.0, 0.2, 6.0), Vector3(-4.0, -1.8, 9.8), Vector3(2.2, -3.0, 9.4), Vector3(2.4, -4.9, 12.6)]},

	"n_dune": {"kind": "fennek", "name": "Rieselgang", "text": "Sand rieselt von der Decke, und Fips buddelt schon wieder.",
		"way": [Vector3(0.6, 0, 3.8), Vector3(-0.5, 0, 7.6), Vector3(0.3, 0, 11.0)], "stop": 5.0,
		"air": Color("8a6244"), "lamps": [[Vector3(-0.6, 3.8, 4.0), Color("ffd08a"), 2.6, 8.0], [Vector3(0.8, 3.8, 10.0), Color("ffc070"), 2.6, 8.0]],
		"act": [["fen_digger", Vector3(2.5, 0, 7.6), Vector3(0, 215, 0), 1.35, "wiggle", {"a": 9.0, "s": 3.4, "r": 6.0, "snd": "hello"}],
			["fen_fox", Vector3(5.9, 1.25, 3.4), Vector3(0, -100, 0), 0.95, "slide", {"r": 3.6, "d": Vector3(-1.0, 0, 0), "snd": "giggle"}], ["fen_fox", Vector3(-5.9, 1.55, 7.2), Vector3(0, 100, 0), 0.95, "slide", {"r": 4.0, "d": Vector3(1.0, 0, 0), "snd": "hello"}],
			["fen_fox", Vector3(5.9, 1.35, 11.2), Vector3(0, -110, 0), 0.95, "slide", {"r": 4.0, "d": Vector3(-1.0, 0, 0), "snd": "giggle"}],
			["fen_fox", Vector3(-2.6, -1.4, 5.6), Vector3(0, 130, 0), 1.1, "pop", {"d": Vector3(0, 1.4, 0), "r": 3.2, "snd": "pop"}]],
		"peek": [Vector3(-3.4, 1.5, 4.0), Vector3(3.7, 1.6, 8.2), Vector3(-3.6, 1.6, 10.8), Vector3(3.2, 3.6, 5.4), Vector3(-2.8, 3.4, 12.2)]},
	"n_tea": {"kind": "fennek", "name": "Teestube", "text": "Onkel Samir schenkt Minztee ein, ohne einen Tropfen zu verschütten.",
		"way": [Vector3(-0.9, 0, 3.8), Vector3(-1.2, 0, 7.6), Vector3(-0.2, 0, 11.2)], "stop": 4.6,
		"air": Color("94504a"), "lamps": [[Vector3(2.4, 3.4, 7.6), Color("ffcf8a"), 3.2, 8.5], [Vector3(-2.8, 3.2, 10.0), Color("ff9f8a"), 1.8, 6.0]],
		"act": [["fen_host", Vector3(3.0, 0.1, 9.6), Vector3(0, 205, 0), 1.5, "bow", {"r": 6.4, "snd": "hello"}], ["fen_fox", Vector3(2.9, 0.28, 5.8), Vector3(0, 240, 0), 1.15, "bob", {"a": 0.05, "s": 2.4}],
			["fen_fox", Vector3(4.3, 0.28, 8.5), Vector3(0, 250, 0), 1.05, "hop", {"a": 0.14, "s": 2.8}], ["fen_fox", Vector3(-3.6, 0.28, 4.4), Vector3(0, 110, 0), 1.1, "sway", {"a": 5.0, "s": 1.7}],
			["house_plate", Vector3(2.9, 2.4, 7.6), Vector3.ZERO, 0.9, "orbit", {"R": 1.1, "s": 0.8}], ["house_plate", Vector3(2.9, 2.7, 7.6), Vector3.ZERO, 0.8, "orbit", {"R": 1.2, "s": 0.8, "ph": 2.1, "tilt": 0.4}], ["house_plate", Vector3(2.9, 2.5, 7.6), Vector3.ZERO, 0.85, "orbit", {"R": 1.1, "s": 0.8, "ph": 4.2, "tilt": -0.4}]],
		"peek": [Vector3(-4.1, 2.6, 6.4), Vector3(-4.0, 1.0, 9.8), Vector3(3.8, 3.4, 4.0), Vector3(4.2, 1.2, 11.8), Vector3(-3.0, 3.6, 12.2)]},
	"n_nap": {"kind": "fennek", "name": "Schlummerhöhle", "text": "Psst! Hier schlafen die Kleinen. Fast alle.",
		"way": [Vector3(0.7, 0, 3.8), Vector3(-0.2, 0, 7.4), Vector3(-0.7, 0, 11.0)], "stop": 4.4,
		"air": Color("45457c"), "lamps": [[Vector3(-2.6, 3.0, 8.4), Color("ffeeb0"), 2.8, 8.0], [Vector3(2.6, 3.0, 4.6), Color("a8b8ff"), 2.6, 7.5]],
		"act": [["fen_sleep", Vector3(2.9, 3.3, 6.4), Vector3(0, 205, 0), 1.35, "sway", {"a": 5.0, "s": 0.9}], ["fen_sleep", Vector3(-3.1, 3.4, 7.4), Vector3(0, 150, 0), 1.25, "sway", {"a": 6.0, "s": 0.8, "ph": 1.4}], ["fen_sleep", Vector3(-2.9, 3.4, 11.6), Vector3(0, 160, 0), 1.2, "sway", {"a": 5.0, "s": 1.0, "ph": 2.6}],
			["fen_zzz", Vector3(2.5, 2.3, 6.2), Vector3(0, 190, 0), 1.2, "rise", {"h": 1.7, "s": 0.30}], ["fen_zzz", Vector3(2.7, 2.3, 6.3), Vector3(0, 190, 0), 0.9, "rise", {"h": 1.9, "s": 0.30, "ph": 0.5}],
			["fen_zzz", Vector3(-2.7, 2.4, 7.2), Vector3(0, 170, 0), 1.2, "rise", {"h": 1.6, "s": 0.26, "ph": 0.2}], ["fen_zzz", Vector3(-2.8, 2.4, 7.2), Vector3(0, 170, 0), 0.9, "rise", {"h": 1.8, "s": 0.26, "ph": 0.7}],
			["fen_fox", Vector3(3.4, 0.62, 10.5), Vector3(0, 215, 0), 1.1, "spring", {"a": 0.55, "s": 2.2, "r": 5.0, "snd": "giggle"}]],
		"peek": [Vector3(-3.4, 1.1, 4.0), Vector3(4.0, 1.4, 12.2), Vector3(3.9, 3.8, 8.8), Vector3(-4.2, 1.0, 9.6), Vector3(3.8, 0.9, 4.0)]},
	"n_lake": {"kind": "fennek", "name": "Glitzersee", "text": "Tief unter der Wüste leuchtet das Wasser, und die Fische springen.",
		"way": [Vector3(-0.3, 0.1, 3.8), Vector3(0.4, 0.1, 7.4), Vector3(-0.2, 0.1, 11.0)], "stop": 5.4,
		"air": Color("2f6478"), "lamps": [[Vector3(-2.6, 1.6, 5.0), Color("8ff0ff"), 2.6, 7.5], [Vector3(2.8, 1.8, 9.4), Color("d8a8ff"), 2.6, 7.5]],
		"act": [["fen_boat", Vector3(3.1, 0.06, 8.6), Vector3(0, 205, 0), 1.15, "float", {"a": 0.06, "s": 1.4}], ["fen_boat", Vector3(-3.2, 0.06, 11.4), Vector3(0, 150, 0), 0.95, "float", {"a": 0.06, "s": 1.6, "ph": 1.3}],
			["fen_fish", Vector3(-2.4, -0.6, 4.2), Vector3(0, 70, 0), 1.2, "burst", {"r": 2.4, "h": 2.6, "snd": "splash"}], ["fen_fish", Vector3(2.4, -0.6, 5.6), Vector3(0, -70, 0), 1.1, "burst", {"r": 2.6, "h": 2.4, "snd": "splash"}],
			["fen_fish", Vector3(-2.6, -0.6, 7.6), Vector3(0, 80, 0), 1.3, "burst", {"r": 2.4, "h": 2.8, "snd": "splash"}], ["fen_fish", Vector3(2.3, -0.6, 11.4), Vector3(0, -80, 0), 1.1, "burst", {"r": 2.4, "h": 2.5, "snd": "splash"}]],
		"peek": [Vector3(3.8, 1.2, 3.6), Vector3(-3.9, 1.3, 6.2), Vector3(4.0, 3.2, 6.8), Vector3(-3.6, 3.3, 9.6), Vector3(3.6, 1.0, 12.4)]},
	"n_gold": {"kind": "fennek", "name": "Schatzkammer", "text": "König Flitz jongliert mit Goldmünzen. Zählen kann er sie nicht.",
		"way": [Vector3(-0.7, 0, 3.8), Vector3(-0.6, 0, 7.6), Vector3(0.6, 0, 11.0)], "stop": 4.2,
		"air": Color("8a6030"), "lamps": [[Vector3(2.6, 3.4, 6.4), Color("ffe08a"), 3.4, 8.5], [Vector3(-2.8, 2.8, 10.4), Color("ffb0c8"), 2.0, 6.5]],
		"act": [["fen_king", Vector3(3.5, 0.86, 6.7), Vector3(0, 220, 0), 1.35, "hop", {"a": 0.08, "s": 3.0, "r": 6.0, "snd": "hello"}],
			["fen_coin", Vector3(3.2, 2.9, 6.4), Vector3.ZERO, 1.5, "orbit", {"R": 0.62, "s": 2.4}], ["fen_coin", Vector3(3.2, 3.1, 6.4), Vector3.ZERO, 1.5, "orbit", {"R": 0.66, "s": 2.4, "ph": 1.57}], ["fen_coin", Vector3(3.2, 2.8, 6.4), Vector3.ZERO, 1.5, "orbit", {"R": 0.6, "s": 2.4, "ph": 3.14}], ["fen_coin", Vector3(3.2, 3.2, 6.4), Vector3.ZERO, 1.5, "orbit", {"R": 0.64, "s": 2.4, "ph": 4.71}],
			["fen_gem", Vector3(-3.7, 2.1, 10.6), Vector3.ZERO, 1.15, "spin", {"s": 0.8}],
			["fen_fox", Vector3(-3.8, -0.9, 4.2), Vector3(0, 130, 0), 1.1, "pop", {"d": Vector3(0, 1.5, 0), "r": 3.0, "snd": "giggle"}], ["fen_fox", Vector3(3.9, -1.0, 11.6), Vector3(0, 215, 0), 1.0, "pop", {"d": Vector3(0, 1.5, 0), "r": 3.4, "snd": "giggle"}]],
		"peek": [Vector3(-4.0, 3.4, 5.6), Vector3(4.1, 3.6, 9.2), Vector3(-2.9, 1.0, 8.6), Vector3(2.9, 0.8, 9.6), Vector3(-3.4, 3.4, 12.6)]},
	"n_sky": {"kind": "fennek", "name": "Sternenfenster", "text": "Oben ist die Düne offen. Wünsch dir was!",
		"way": [Vector3(0.5, 0, 3.8), Vector3(0.3, 0, 7.4), Vector3(-0.4, 0, 11.0)], "stop": 4.8,
		"air": Color("2c3668"), "lamps": [[Vector3(3.0, 3.6, 9.0), Color("fff0c8"), 2.6, 9.0], [Vector3(-2.8, 1.4, 6.4), Color("ffb070"), 2.0, 5.5]],
		"act": [["fen_fox", Vector3(-3.2, 0.3, 5.6), Vector3(0, 115, 0), 1.2, "sway", {"a": 4.0, "s": 1.2}], ["fen_fox", Vector3(-3.6, 0.3, 8.4), Vector3(0, 120, 0), 1.0, "bob", {"a": 0.05, "s": 2.0}], ["fen_fox", Vector3(3.4, 0.3, 10.8), Vector3(0, 220, 0), 1.15, "hop", {"a": 0.12, "s": 2.2}],
			["fen_star", Vector3(-4.6, 4.2, 5.0), Vector3.ZERO, 1.3, "throw", {"to": Vector3(4.6, 3.2, 10.0), "h": 0.5, "s": 0.26}], ["fen_star", Vector3(4.6, 4.4, 8.0), Vector3.ZERO, 1.1, "throw", {"to": Vector3(-4.6, 3.0, 12.6), "h": 0.5, "s": 0.22, "ph": 0.5}],
			["fen_lamp", Vector3(-2.2, 0.4, 9.8), Vector3.ZERO, 1.1, "rise", {"h": 4.4, "s": 0.10}], ["fen_lamp", Vector3(2.4, 0.4, 4.2), Vector3.ZERO, 1.0, "rise", {"h": 4.4, "s": 0.09, "ph": 0.4}], ["fen_lamp", Vector3(2.6, 0.4, 8.8), Vector3.ZERO, 1.1, "rise", {"h": 4.4, "s": 0.11, "ph": 0.7}]],
		"peek": [Vector3(4.0, 1.9, 4.4), Vector3(-4.0, 2.6, 7.0), Vector3(3.9, 2.0, 8.8), Vector3(-3.8, 2.5, 11.2), Vector3(2.4, 0.9, 12.8)]},
	"n_drum": {"kind": "fennek", "name": "Trommelhöhle", "text": "Bumm, tschak, tütü: Die Wüstenflitzer proben ihr neues Lied.",
		"way": [Vector3(-0.8, 0, 3.8), Vector3(-1.1, 0, 7.6), Vector3(-0.3, 0, 11.2)], "stop": 3.8,
		"air": Color("5c3a68"), "lamps": [[Vector3(2.4, 3.6, 7.6), Color("ffd49a"), 3.6, 8.5], [Vector3(-2.6, 3.0, 6.0), Color("ff8fb8"), 2.2, 7.0]],
		"act": [["fen_band0", Vector3(3.2, 0.32, 7.6), Vector3(0, -105, 0), 1.35, "hop", {"a": 0.12, "s": 4.2}], ["fen_band1", Vector3(3.4, 0.32, 5.4), Vector3(0, -80, 0), 1.25, "sway", {"a": 9.0, "s": 4.2}], ["fen_band2", Vector3(3.4, 0.32, 9.9), Vector3(0, -125, 0), 1.25, "sway", {"a": 7.0, "s": 2.1}],
			["fen_fox", Vector3(-3.6, 0.28, 4.4), Vector3(0, 90, 0), 0.95, "hop", {"a": 0.3, "s": 2.1}], ["fen_fox", Vector3(-3.8, 0.28, 7.4), Vector3(0, 90, 0), 1.0, "hop", {"a": 0.3, "s": 2.1, "ph": 1.0}], ["fen_fox", Vector3(-3.5, 0.28, 10.4), Vector3(0, 100, 0), 0.9, "hop", {"a": 0.3, "s": 2.1, "ph": 2.0}]],
		"peek": [Vector3(-3.9, 2.4, 5.8), Vector3(4.1, 3.4, 3.6), Vector3(-3.9, 2.6, 9.0), Vector3(4.0, 3.5, 11.6), Vector3(-3.2, 0.9, 12.4)], "music": true},
}


static func of(kind: String) -> Array:
	return LIST.keys().filter(func(k: String) -> bool: return LIST[k].kind == kind)


## Prüft eine Zimmerliste aus einem Spielstand oder von Freunden.
static func clean(kind: String, v: Variant) -> Array:
	var o := []
	if v is Array:
		for e: Variant in (v as Array).slice(0, MOST):
			var k := str(e)
			if (e is int or e is float) and int(e) >= 0 and int(e) < of(kind).size():
				k = of(kind)[int(e)]
			if LIST.has(k) and LIST[k].kind == kind:
				o.push_back(k)
	return o if o.size() >= 4 else START[kind].duplicate()


static func drop(id: String) -> float:
	return float(LIST[id].get("end", 0.0))


## Weg durch mehrere Zimmer hintereinander, beginnt an der ersten Tür.
static func curve(ids: Array) -> Curve3D:
	var pts := [Vector3(0, 0, -5.5), Vector3.ZERO]
	var at := Vector3.ZERO
	for id: String in ids:
		for p: Vector3 in LIST[id].way:
			pts.push_back(at + p)
		at += Vector3(0, drop(id), LEN)
		pts.push_back(at)
	pts.push_back(at + Vector3(0, 0, 5.5))
	var c := Curve3D.new()
	c.bake_interval = 0.12
	for i in range(1, pts.size() - 1):
		var t: Vector3 = (pts[i + 1] - pts[i - 1]) / 6.0
		if i == 1 or i == pts.size() - 2 or fposmod(float((pts[i] as Vector3).z), LEN) < 0.01:      # durch Türen geht es geradeaus
			t = Vector3(0, 0, clampf(t.length(), 0.4, 0.9))
		c.add_point(pts[i], -t, t)
	return c
