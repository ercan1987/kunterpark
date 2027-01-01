class_name RideSounds
extends RefCounted
## Jede Bahn klingt nach sich selbst. Während der Fahrt kommen diese Töne in ungleichen Abständen, nichts läuft im Kreis.
## [Ton, ungefähr alle … Sekunden, Lautstärke]

const RUN := {
	"carousel": [["chime", 14.0, 0.3], ["pig", 17.0, 0.35], ["hen", 19.0, 0.3], ["sheep", 21.0, 0.3]],
	"whale": [["creak", 2.4, 0.5], ["slosh", 4.0, 0.5], ["whalecall", 9.0, 0.5]],
	"ferris": [["creak", 6.0, 0.3], ["sparkle", 16.0, 0.3], ["wind", 20.0, 0.25]],
	"frog": [["boing", 2.6, 0.55], ["croak", 6.0, 0.5], ["whoosh", 4.0, 0.4]],
	"slide": [["slidedown", 5.0, 0.45], ["swish", 3.0, 0.4]],
	"cups": [["clink", 2.6, 0.5], ["whoosh", 5.0, 0.3], ["cutlery", 8.0, 0.35]],
	"bumper": [["troet", 6.0, 0.45], ["boing", 5.0, 0.4]],
	"jelly": [["bubble", 1.6, 0.5], ["whoosh", 5.0, 0.35], ["slosh", 9.0, 0.3]],
	"ghost": [["evil", 9.0, 0.55], ["crow", 13.0, 0.45], ["clocktick", 11.0, 0.4], ["creak", 6.0, 0.5]],
	"balloons": [["burner", 4.0, 0.5], ["wind", 15.0, 0.25]],
	"train": [["steam", 3.4, 0.5], ["toot", 9.0, 0.5], ["cow", 23.0, 0.3]],
	"bus": [["motor", 3.6, 0.5], ["troet", 7.0, 0.45], ["brakes", 10.0, 0.4], ["boing", 9.0, 0.35]],
	"sled": [["bikebell", 4.0, 0.35], ["ice", 2.0, 0.45], ["swish", 4.0, 0.35]],
	"giraffe": [["slideup", 9.0, 0.35], ["creak", 6.0, 0.35], ["slidedown", 11.0, 0.35]],
	"bees": [["buzz", 2.8, 0.6]],
	"splash": [["plunge", 3.4, 0.55], ["slosh", 4.0, 0.45], ["gulls", 19.0, 0.35], ["boom", 21.0, 0.2]],
	"fun": [["laughs", 9.0, 0.5], ["boing", 5.0, 0.45], ["slidedown", 9.0, 0.35], ["troet", 11.0, 0.35]],
	"octo": [["bubble", 3.0, 0.45], ["whoosh", 3.0, 0.4], ["slosh", 6.0, 0.4]],
	"mouse": [["clack", 1.4, 0.4], ["slideup", 10.0, 0.3], ["creak", 7.0, 0.35]],
	"caravan": [["cow", 9.0, 0.4], ["sandstep", 1.6, 0.4], ["bikebell", 11.0, 0.25]],
	"carpet": [["whoosh", 2.8, 0.45], ["wind", 14.0, 0.3], ["sparkle", 12.0, 0.3]],
	"cactus": [["boing", 2.8, 0.5], ["slideup", 7.0, 0.35], ["pop", 9.0, 0.35]],
	"snake": [["sandstep", 1.8, 0.35], ["whoosh", 5.0, 0.3], ["bikebell", 9.0, 0.25], ["sparkle", 14.0, 0.25]],
	"funnel": [["sandstep", 1.2, 0.4], ["whoosh", 3.4, 0.45], ["wind", 11.0, 0.3], ["laughs", 14.0, 0.3]],
	"oasis": [["slosh", 3.2, 0.5], ["bubble", 5.0, 0.35], ["cow", 19.0, 0.25], ["gulls", 21.0, 0.25]],
	"fennek": [["giggle", 8.0, 0.4], ["sandstep", 2.6, 0.35], ["creak", 9.0, 0.3], ["bikebell", 13.0, 0.25]],
	"scarab": [["buzz", 2.6, 0.5], ["clack", 1.8, 0.3], ["sparkle", 13.0, 0.3]],
	"genie": [["slideup", 8.0, 0.4], ["whoosh", 5.0, 0.4], ["laughs", 9.0, 0.45], ["sparkle", 7.0, 0.35]],
	"pyramid": [["clack", 1.5, 0.4], ["creak", 7.0, 0.35], ["evil", 14.0, 0.3], ["wind", 12.0, 0.3]],
	"bob": [["ice", 1.6, 0.5], ["whoosh", 3.0, 0.45]],
	"floe": [["ice", 2.6, 0.45], ["slosh", 4.0, 0.45], ["bubble", 6.0, 0.35]],
	"husky": [["bark", 4.0, 0.5], ["snowstep", 0.8, 0.35], ["bikebell", 9.0, 0.3], ["whoosh", 6.0, 0.3]],
	"angler": [["splash", 6.0, 0.35], ["creak", 5.0, 0.35], ["bubble", 6.0, 0.35], ["laughs", 14.0, 0.3]],
	"skate": [["skate", 2.2, 0.45], ["ice", 5.0, 0.3], ["sparkle", 11.0, 0.3]],
	"polar": [["creak", 3.0, 0.4], ["whoosh", 4.2, 0.35], ["snore", 13.0, 0.3]],
	"snowtower": [["snowstep", 2.0, 0.35], ["slidedown", 9.0, 0.3], ["giggle", 10.0, 0.3]],
	"skilift": [["clank", 4.0, 0.3], ["wind", 11.0, 0.3], ["ice", 9.0, 0.25]],
	"aurora": [["sparkle", 5.0, 0.35], ["whoosh", 4.5, 0.35], ["wind", 12.0, 0.25]],
	"iglu": [["giggle", 8.0, 0.4], ["ice", 3.0, 0.35], ["bikebell", 12.0, 0.25], ["bubble", 9.0, 0.25]],
	"zip": [["zip", 3.0, 0.5], ["whoosh", 4.0, 0.4], ["jungle", 20.0, 0.35]],
	"ape": [["clack", 1.5, 0.4], ["laughs", 9.0, 0.35], ["whoosh", 4.0, 0.35], ["jungle", 18.0, 0.3]],
	"croc": [["slosh", 3.2, 0.45], ["snap", 6.0, 0.35], ["bubble", 5.0, 0.35], ["jungle", 16.0, 0.3]],
	"falls": [["stream", 5.0, 0.5], ["plunge", 6.0, 0.55], ["slosh", 5.0, 0.35]],
	"toucan": [["whoosh", 3.6, 0.35], ["creak", 6.0, 0.3], ["jungle", 13.0, 0.35]],
	"jumbo": [["toot", 6.0, 0.4], ["splash", 5.0, 0.35], ["step", 1.6, 0.3], ["bubble", 9.0, 0.25]],
	"chameleon": [["buzz", 4.0, 0.35], ["creak", 6.0, 0.25], ["sparkle", 11.0, 0.25]],
	"treetop": [["creak", 4.0, 0.35], ["birds", 9.0, 0.3], ["wind", 13.0, 0.25]],
	"temple": [["croak", 6.0, 0.4], ["knock", 5.0, 0.3], ["giggle", 11.0, 0.35], ["creak", 8.0, 0.3]],
	"lily": [["croak", 5.0, 0.5], ["plunge", 6.0, 0.35], ["boing", 6.0, 0.35]],
	"comet": [["sparkle", 6.0, 0.4], ["whoosh", 2.6, 0.45]],
	"dream": [["chime", 7.0, 0.4], ["sparkle", 9.0, 0.35], ["wind", 14.0, 0.3]],
	"lambs": [["sheep", 5.0, 0.35], ["boing", 4.0, 0.25], ["snore", 12.0, 0.25]],
	"windmill": [["whoosh", 3.4, 0.35], ["wind", 9.0, 0.3], ["paper", 5.0, 0.3]],
	"moonlift": [["chime", 7.0, 0.35], ["creak", 6.0, 0.25], ["sparkle", 8.0, 0.3]],
	"airship": [["propeller", 3.4, 0.4], ["creak", 4.4, 0.3], ["whoosh", 4.4, 0.35]],
	"unicorns": [["bikebell", 5.0, 0.3], ["sparkle", 6.0, 0.35], ["chime", 11.0, 0.3]],
	"storm": [["clack", 1.6, 0.35], ["whoosh", 3.6, 0.4], ["rain", 9.0, 0.2]],
	"drake": [["whoosh", 2.6, 0.45], ["burner", 9.0, 0.3], ["wind", 11.0, 0.3], ["giggle", 13.0, 0.3]],
	"dreamland": [["sheep", 7.0, 0.35], ["chime", 6.0, 0.3], ["snore", 13.0, 0.3], ["giggle", 12.0, 0.3]],
	"moby": [["whalecall", 6.5, 0.45], ["clack", 2.2, 0.3], ["bubble", 3.4, 0.35]],
	"seahorses": [["bubble", 3.0, 0.3], ["chime", 7.0, 0.3], ["giggle", 12.0, 0.3]],
	"medusa": [["bubble", 2.6, 0.35], ["sparkle", 8.0, 0.25]],
	"clams": [["clap", 2.4, 0.3], ["pop", 4.0, 0.3], ["chime", 8.0, 0.25]],
	"manta": [["whoosh", 3.4, 0.4], ["bubble", 5.0, 0.3], ["whalecall", 14.0, 0.2]],
	"puffer": [["bubble", 2.8, 0.35], ["boing", 6.0, 0.25]],
	"kraken": [["creak", 2.6, 0.45], ["whoosh", 3.6, 0.35], ["bell", 9.0, 0.25]],
	"subs": [["propeller", 3.4, 0.3], ["beeps", 5.0, 0.25], ["bubble", 3.0, 0.35]],
	"turtles": [["stream", 5.0, 0.35], ["bubble", 3.2, 0.3], ["splash", 9.0, 0.15]],
	"trex": [["roar", 7.5, 0.5], ["clack", 2.0, 0.35], ["creak", 5.0, 0.25]],
	"dinos": [["stomp", 1.9, 0.3], ["rawr", 6.0, 0.35], ["chime", 11.0, 0.2]],
	"pteros": [["whoosh", 2.8, 0.4], ["rawr", 8.0, 0.3], ["wind", 11.0, 0.25]],
	"eggs": [["knock", 2.6, 0.3], ["pop", 4.4, 0.35], ["rawr", 7.0, 0.3], ["giggle", 12.0, 0.3]],
	"bronto": [["creak", 5.0, 0.3], ["whalecall", 9.0, 0.3], ["stomp", 7.0, 0.3]],
	"horns": [["creak", 2.4, 0.45], ["stomp", 4.8, 0.3], ["roar", 13.0, 0.25]],
	"geysers": [["bubble", 2.6, 0.4], ["steam", 5.0, 0.35], ["slosh", 6.0, 0.3]],
	"lavaboat": [["fire", 6.0, 0.35], ["bubble", 3.0, 0.4], ["steam", 7.0, 0.3], ["creak", 8.0, 0.25]],
	"raptors": [["stomp", 1.3, 0.3], ["rawr", 5.0, 0.35], ["bikebell", 9.0, 0.2], ["whoosh", 4.0, 0.3]],
	"fossil": [["knock", 3.4, 0.35], ["rattle", 5.0, 0.3], ["rawr", 9.0, 0.3], ["giggle", 12.0, 0.3]],
	"brooms": [["whoosh", 3.0, 0.4], ["meow", 9.0, 0.25], ["giggle", 10.0, 0.3]],
	"kettles": [["bubble", 2.4, 0.4], ["slosh", 5.0, 0.35], ["huhu", 11.0, 0.3]],
	"hisscat": [["purr", 5.0, 0.6], ["meow", 6.0, 0.35], ["boing", 7.0, 0.2]],
	"booers": [["huhu", 5.0, 0.35], ["pop", 4.0, 0.3], ["giggle", 9.0, 0.3]],
	"spinni": [["creak", 3.2, 0.35], ["giggle", 8.0, 0.3], ["squeaktoy", 10.0, 0.2]],
	"hattower": [["creak", 4.4, 0.35], ["whoosh", 6.0, 0.3], ["huhu", 12.0, 0.3]],
	"batswing": [["creak", 2.4, 0.45], ["whoosh", 3.6, 0.35], ["squeaktoy", 9.0, 0.2]],
	"ghosttrain": [["wheels", 3.4, 0.4], ["huhu", 8.0, 0.35], ["toot", 14.0, 0.3]],
	"slimetub": [["bubble", 2.6, 0.4], ["slosh", 4.0, 0.4], ["squeaktoy", 8.0, 0.3]],
	"witchhouse": [["creak", 4.0, 0.4], ["bubble", 6.0, 0.3], ["owl", 11.0, 0.3], ["giggle", 12.0, 0.3]],
	"kuerbis": [["huhu", 9.0, 0.35], ["whoosh", 4.6, 0.40]],
	"fleder": [["whoosh", 3.2, 0.40], ["squeaktoy", 8.0, 0.25]],
	"hexe": [["swish", 3.0, 0.40], ["giggle", 8.0, 0.30], ["meow", 11.0, 0.25]],
	"baubles": [["whoosh", 3.4, 0.35], ["jingles", 5.0, 0.35], ["giggle", 10.0, 0.3]],
	"cookietin": [["slosh", 5.0, 0.3], ["jingles", 7.0, 0.3], ["giggle", 11.0, 0.3]],
	"hopdeer": [["jingles", 2.6, 0.45], ["stomp", 2.0, 0.25], ["giggle", 9.0, 0.3]],
	"jackbox": [["squeaktoy", 6.0, 0.3], ["giggle", 9.0, 0.3]],
	"xmaspyr": [["musicbox", 9.0, 0.4], ["creak", 5.0, 0.25], ["jingles", 8.0, 0.3]],
	"nutcracker": [["clack", 3.4, 0.4], ["drumroll", 11.0, 0.3]],
	"bellswing": [["bigbell", 2.4, 0.45], ["whoosh", 3.6, 0.30], ["giggle", 10.0, 0.3]],
	"toytrain": [["wheels", 3.4, 0.4], ["toot", 9.0, 0.35], ["jingles", 7.0, 0.3], ["hoho", 13.0, 0.35]],
	"cocoaride": [["slosh", 3.2, 0.4], ["bubble", 5.0, 0.3], ["giggle", 10.0, 0.3]],
	"santahouse": [["jingles", 5.0, 0.35], ["musicbox", 11.0, 0.3], ["hoho", 13.0, 0.35]],
	"xsled": [["jingles", 3.0, 0.40], ["hoho", 11.0, 0.35], ["whoosh", 4.6, 0.35]],
	"xtop": [["whoosh", 3.6, 0.35], ["musicbox", 11.0, 0.3], ["giggle", 8.0, 0.3]],
	"xcane": [["swish", 3.0, 0.40], ["jingles", 7.0, 0.3], ["giggle", 9.0, 0.3]],
	"wreck": [["creak", 4.4, 0.35], ["bubble", 3.4, 0.3], ["bell", 11.0, 0.25], ["giggle", 12.0, 0.3]],
	"rollpizza": [["skate", 5.0, 0.4], ["rattle", 4.0, 0.35], ["boing", 8.0, 0.35]],
	"cycle": [["bikebell", 3.6, 0.45], ["clack", 2.4, 0.3]],
	"flume": [["stream", 7.0, 0.45], ["plunge", 7.0, 0.6], ["knock", 6.0, 0.3]],
	"washer": [["washer", 3.8, 0.55], ["bubble", 3.4, 0.4], ["slosh", 5.0, 0.4]],
	"disco": [["disco", 6.5, 0.45], ["snap", 5.0, 0.35], ["ice", 7.0, 0.3]],
	"raft": [["stream", 5.5, 0.55], ["plunge", 4.6, 0.5], ["paddle", 5.0, 0.45]],
	"space": [["beeps", 4.0, 0.4], ["robo", 11.0, 0.35], ["whoosh", 4.0, 0.4]],
	"panda": [["creak", 3.0, 0.5], ["whoosh", 4.0, 0.35]],
	"prop": [["propeller", 3.4, 0.5], ["whoosh", 4.0, 0.4]],
	"volcano": [["fire", 5.5, 0.5], ["burner", 6.0, 0.45], ["boom", 9.0, 0.25]],
	"puppet": [["laughs", 11.0, 0.35], ["boing", 10.0, 0.35], ["slideup", 13.0, 0.3], ["gasp", 14.0, 0.35]],
	"river": [["paddle", 3.0, 0.45], ["stream", 8.0, 0.4]],
	"mono": [["chime", 20.0, 0.25]],
	"holzwurm": [["rattle", 3.4, 0.40], ["creak", 4.6, 0.45]],
	"kirsch": [["giggle", 9.0, 0.30], ["swish", 4.4, 0.35]],
	"schwalbe": [["birds", 7.0, 0.35], ["whoosh", 4.0, 0.40]],
	"lore": [["steam", 3.0, 0.40], ["toot", 14.0, 0.35], ["rattle", 4.4, 0.35]],
	"renner": [["gallop", 2.2, 0.45]],
	"skorpion": [["rattle", 5.0, 0.35], ["whoosh", 4.0, 0.40]],
	"rodel": [["bikebell", 7.0, 0.30], ["swish", 3.2, 0.40]],
	"springer": [["swish", 3.0, 0.40], ["wind", 9.0, 0.30]],
	"eisdrache": [["ice", 4.0, 0.40], ["whoosh", 5.0, 0.40]],
	"affen": [["monkey", 14.0, 0.40], ["creak", 4.0, 0.35]],
	"leopard": [["gallop", 2.4, 0.40]],
	"anakonda": [["hiss", 5.0, 0.35], ["rattle", 5.0, 0.30]],
	"sternflug": [["sparkle", 4.0, 0.35], ["windchime", 14.0, 0.30]],
	"zeppelin": [["propeller", 3.6, 0.40], ["creak", 6.0, 0.25]],
	"pegasus": [["gallop", 2.4, 0.35], ["sparkle", 6.0, 0.30]],
	"welle": [["splash", 3.4, 0.40], ["slosh", 4.2, 0.40]],
	"hai": [["bubble", 3.2, 0.40], ["splash", 6.0, 0.35]],
	"qualle": [["bubble", 3.0, 0.40], ["windchime", 14.0, 0.25]],
	"libelle": [["buzz", 3.2, 0.35]],
	"steinzeit": [["creak", 3.8, 0.45], ["clank", 3.6, 0.35], ["knock", 4.4, 0.35]],
	"donnerechse": [["stomp", 4.0, 0.40], ["roar", 14.0, 0.40]],
	"coaster": [],
}
## Fahrgeräusch je Bahn: [Art, Lautstärke, Tempo in m/s, bei dem es voll klingt, tiefste und höchste Tonhöhe]. Siehe Sfx.drive().
const MOTOR := ["motor", 0.6, 2.0, 0.8, 1.15]
const SLOW := ["motor", 0.45, 1.2, 0.65, 0.9]
const TINY := ["motor", 0.5, 2.5, 1.25, 1.7]
const PUMP := ["hydro", 0.72, 3.0, 0.8, 1.15]
const AIR := ["air", 0.65, 7.0, 0.75, 1.3]
const RUSH := ["air", 0.75, 15.0, 0.7, 1.45]
const BREEZE := ["air", 0.65, 2.2, 0.7, 1.1]
const RAIL := ["rail", 0.6, 4.0, 0.75, 1.15]
const WOOD := ["wood", 0.6, 3.5, 0.75, 1.15]
const SWING := ["wood", 0.7, 4.0, 0.55, 0.8]
const WATER := ["water", 0.6, 3.5, 0.85, 1.1]
const BROTH := ["bubble", 0.6, 2.0, 0.8, 1.15]
const HUM_GROUP := {"spin": [MOTOR], "high": [PUMP, AIR], "track": [RAIL], "water": [WATER], "fun": [MOTOR], "show": []}
const HUM := {
	"whale": [SWING, BREEZE], "kraken": [SWING, AIR], "bellswing": [SWING, AIR], "batswing": [SWING, AIR], "panda": [SWING, AIR], "horns": [SWING, BREEZE], "polar": [SWING, BREEZE],
	"jelly": [BROTH, MOTOR], "kettles": [BROTH, MOTOR], "slimetub": [BROTH, WATER], "cocoaride": [BROTH, WATER], "lavaboat": [BROTH, RAIL], "geysers": [BROTH, PUMP], "medusa": [BROTH, SLOW], "seahorses": [BROTH, SLOW], "clams": [BROTH, MOTOR],
	"floe": [WATER, SLOW], "lily": [WATER, SLOW], "angler": [WATER, SLOW], "cookietin": [WATER, SLOW], "jumbo": [SLOW, WATER],
	"balloons": [BREEZE], "baubles": [BREEZE, SLOW], "carpet": [BREEZE, MOTOR], "manta": [BREEZE, MOTOR], "brooms": [BREEZE, MOTOR], "pteros": [BREEZE, MOTOR], "dream": [BREEZE], "windmill": [SLOW, BREEZE], "zip": [BREEZE, TINY], "slide": [BREEZE],
	"ferris": [SLOW], "xmaspyr": [SLOW], "treetop": [PUMP], "moonlift": [PUMP], "bronto": [PUMP], "toucan": [SLOW, BREEZE],
	"airship": [TINY, BREEZE], "prop": [TINY, AIR], "bees": [TINY], "scarab": [TINY], "bumper": [MOTOR, TINY], "bus": [PUMP], "washer": [MOTOR, WATER],
	"bob": [BREEZE, WOOD], "husky": [WOOD], "sled": [SLOW, BREEZE], "skate": [BREEZE], "skilift": [SLOW], "caravan": [WOOD], "raptors": [WOOD], "funnel": [WOOD], "subs": [BROTH, SLOW], "moby": [RAIL, BROTH], "cycle": [TINY], "drake": [BREEZE, RAIL],
	"ghost": [SLOW], "pyramid": [RAIL], "fennek": [SLOW], "iglu": [SLOW], "temple": [SLOW], "dreamland": [SLOW], "wreck": [SLOW], "witchhouse": [SLOW], "santahouse": [SLOW], "fossil": [SLOW], "fun": [SLOW],
	"mono": [MOTOR], "river": [WATER],
	"holzwurm": [WOOD, RUSH], "lore": [WOOD, RAIL], "steinzeit": [WOOD, RUSH], "rodel": [BREEZE, WOOD], "welle": [WATER, RUSH], "hai": [WATER, RUSH], "xsled": [BREEZE, WOOD],
}


static func hum(id: String, group: String, type := "") -> Array:
	return HUM[id] if HUM.has(id) else [RAIL, RUSH] if type == "coaster" else HUM_GROUP.get(group, [MOTOR])


## Was an der Bude beim Verkaufen zu hören ist.
const SHOP := {
	"fries": "sizzle", "burger": "sizzle", "pizza": "fire", "pretzel": "fire", "donut": "paper", "popcorn": "rattle", "fruit": "swish", "floss": "swish", "ice": "bikebell",
	"drink": "can", "slush": "sip", "cocoa": "pour", "balloon": "slideup", "hat": "swish", "shirt": "velcro", "paint": "sparkle", "plush": "boing", "info": "page", "umbrella": "swish",
	"firstaid": "velcro", "atm": "typing",
}


## Beim Anlegen der Bahn je Ton eine Uhr, damit nicht alle zugleich loslegen.
static func clocks(id: String) -> Array[float]:
	var a: Array[float] = []
	for e: Array in RUN.get(id, []):
		a.push_back(randf_range(0.2, float(e[1])))
	return a


static func run(id: String, t: Array[float], dt: float, p: Vector3) -> void:
	var l: Array = RUN.get(id, [])
	for i in mini(t.size(), l.size()):
		t[i] -= dt
		if t[i] <= 0.0:
			t[i] = float(l[i][1]) * randf_range(0.7, 1.45)
			Sfx.at(l[i][0], p, minf(1.0, float(l[i][2]) * 1.7))
