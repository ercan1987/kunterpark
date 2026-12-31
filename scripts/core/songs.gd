class_name Songs
extends RefCounted
## Die Musik der Länder: je zehn eigene Stücke. Noten in tools/musik/<land>.txt, gespielt von tools/musik/band.py.

const COUNT := 10
const TITLES := {
	"home": ["Tor auf!", "Zuckerwattewalzer", "Spaziergang am Morgen", "Karussellträume", "Der Frechdachs", "Kirmespolka", "Sommerregen", "Ballonfahrt", "Popcorn-Boogie", "Lichter an"],
	"desert": ["Die lange Karawane", "Basar der tausend Dinge", "Die kühle Oase", "Der fliegende Teppich", "Schlangenbeschwörer", "Frau Fennek tanzt", "Sternennacht über den Dünen", "Das große Kamelrennen", "Im Palast des Sultans", "Fata Morgana"],
	"snow": ["Die erste Schneeflocke", "Schlittenfahrt durchs Dorf", "Polarlicht", "Pinguinparade", "Walzer auf dem Spiegelsee", "Hüttenzauber", "Husky-Express", "Stille Gletscher", "Schneeballschlacht!", "Heißer Kakao am Ofen"],
	"jungle": ["Trommeln im Dickicht", "Die Affenbande", "Regen auf großen Blättern", "Papageientanz", "Das Geheimnis des Tempels", "Elefanten in Ballettschuhen", "Lianenschwung", "Nacht der Glühwürmchen", "Den Fluss hinab", "Alles rennt!"],
	"cloud": ["Schäfchenwolken", "Die Regenbogenrutsche", "Die Himmelsharfe", "Luftschiff Ahoi", "Mondlied für kleine Riesen", "Einhorn-Galopp", "Der Traumtänzer", "Gewitterkobold", "Wunsch an eine Sternschnuppe", "Über allen Dächern"],
	"deep": ["Die versunkene Stadt", "Blasenpolka", "Gesang der Wale", "Quallenballett", "Seepferdchenrennen", "In der Krakenkneipe", "Der Perlentaucher", "U-Boot Nummer 7", "Das Lied der Meerjungfrau", "Mit der großen Strömung"],
	"dino": ["Das große Erwachen", "Stampf, stampf, stampf", "Die kleinen Eierdiebe", "Im Farnwald der Urzeit", "T-Rex tanzt Tango", "Langhals träumt", "Raptorenrennen", "Vulkanglut", "Schlaf, kleiner Dreihorn", "Freunde seit der Urzeit"],
	"spuk": ["Nebel über dem Kürbisfeld", "Süßes oder Saures!", "Tanz um den Hexenkessel", "Die Katze auf dem Zaun", "Gespensterwalzer", "Kürbis-Boogie", "Fledermauspolka", "Mondlicht im Maisfeld", "Spinnis Strickliedchen", "Das große Laternenfest"],
	"xmas": ["Lichter im Dorf", "Die Wichtel haben es eilig", "Schlittenglöckchen", "Der erste Stern", "Plätzchen backen", "Parade der Nussknacker", "Spieluhr auf dem Kaminsims", "Rentierpolka", "Leise rieselt der Zucker", "Fest unterm großen Baum"],
}
## die ruhigen, für den Abend
const CALM := {"home": [3, 6, 9], "desert": [2, 6, 9], "snow": [0, 2, 7], "jungle": [2, 4, 7], "cloud": [0, 4, 8], "deep": [0, 2, 3, 8], "dino": [3, 5, 8], "spuk": [0, 7, 8], "xmas": [0, 3, 6, 8]}


static func path(isle: String, n: int) -> String:
	return "res://assets/musik/%s/%s_%d.ogg" % [isle, isle, n]
