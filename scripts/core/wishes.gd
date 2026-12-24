class_name Wishes
extends RefCounted
## Zwei Gruppen wollen Gegensätzliches. Das Kind entscheidet, und beides hat Folgen für zwei Tage.
## Wirkungen: guests, joy, shop, litter, wear, upkeep, gate, team, happy. Werte sind Faktoren, happy ist ein Zuschlag je Minute.

const DAYS := 2
const LIST := {
	"noise": {"a": ["crown", "Oma Hedwig", "Mehr Ruhe bitte! Dann bleibe ich den ganzen Tag."], "b": ["guitar", "Die Krachkids", "Lauter! Wir wollen Musik an jeder Ecke!"],
		"fa": {"happy": 1.6, "shop": 1.1, "guests": 0.92}, "fb": {"guests": 1.14, "joy": 1.06, "happy": -0.9}},
	"sweet": {"a": ["heart", "Zahnärztin Pia", "Verteilt lieber Äpfel statt Bonbons."], "b": ["lolly", "Leckermäulchen", "Süßes für alle! Bitte, bitte!"],
		"fa": {"litter": 0.6, "happy": 0.6, "shop": 0.94}, "fb": {"shop": 1.22, "litter": 1.5}},
	"fast": {"a": ["snail", "Familie Schnecke", "Fahrt bitte ganz vorsichtig."], "b": ["rocket", "Tempo-Tim", "Ich will öfter fahren! Macht schneller!"],
		"fa": {"wear": 0.5, "happy": 0.8, "joy": 0.95}, "fb": {"joy": 1.14, "wear": 1.7}},
	"cheap": {"a": ["pig", "Schatzmeister Pfennig", "Rabatt für Kinder! Dann kommen viel mehr."], "b": ["coin", "Tante Trudel", "Eine Sonderschau kostet eben mehr Eintritt."],
		"fa": {"guests": 1.2, "gate": 0.8}, "fb": {"gate": 1.25, "guests": 0.9}},
	"night": {"a": ["moon", "Eulenclub", "Lasst die Lichter länger an!"], "b": ["bulldoze", "Schraubi", "Nachts muss ich die Bahnen ölen."],
		"fa": {"guests": 1.12, "upkeep": 1.35}, "fb": {"wear": 0.35, "upkeep": 0.85, "guests": 0.95}},
	"animals": {"a": ["dog", "Hundefreunde", "Dürfen unsere Hunde mit in den Park?"], "b": ["broom", "Putzi", "Bloß nicht! Wer macht das alles weg?"],
		"fa": {"guests": 1.16, "happy": 0.7, "litter": 1.6}, "fb": {"litter": 0.55, "team": 1.25}},
	"photo": {"a": ["camera", "Reporterin Klick", "Ich schreibe über euch, wenn ich überall fotografieren darf."], "b": ["people", "Stammgäste", "Wir wollen in Ruhe Bahn fahren."],
		"fa": {"guests": 1.2, "happy": -1.0}, "fb": {"happy": 1.5, "joy": 1.05}},
	"team": {"a": ["muscle", "Das Helferteam", "Wir brauchen eine lange Pause!"], "b": ["clock", "Frau Penibel", "Gearbeitet wird, bis alles glänzt!"],
		"fa": {"team": 0.75, "happy": 1.0, "upkeep": 0.8}, "fb": {"team": 1.45, "upkeep": 1.2, "happy": -0.5}},
	"food": {"a": ["pizza", "Koch Kulle", "Heute gibt es Riesenportionen!"], "b": ["ticket", "Sparfuchs Fips", "Kleine Portionen, kleine Preise."],
		"fa": {"shop": 1.25, "litter": 1.35}, "fb": {"happy": 1.1, "shop": 0.92, "litter": 0.75}},
	"show": {"a": ["stage", "Zirkus Kunterbunt", "Wir treten umsonst auf, aber es wird voll!"], "b": ["heart", "Geburtstagskind Lina", "Macht den Park nur für meine Freunde schön."],
		"fa": {"guests": 1.22, "litter": 1.3}, "fb": {"happy": 1.8, "gate": 1.1, "guests": 0.9}},
}
const NAMES := {"guests": ["mehr Besucher", "weniger Besucher", "people"], "joy": ["Bahnen machen mehr Spaß", "Bahnen machen weniger Spaß", "ride"], "shop": ["Buden verkaufen besser", "Buden verkaufen schlechter", "burger"],
	"litter": ["mehr Müll", "weniger Müll", "trash"], "wear": ["mehr Pannen", "weniger Pannen", "wrench"], "upkeep": ["höhere Kosten", "niedrigere Kosten", "coin"], "gate": ["Eintritt ist mehr wert", "Eintritt ist weniger wert", "ticket"],
	"team": ["Helfer sind schneller", "Helfer sind langsamer", "muscle"], "wages": ["höhere Löhne", "niedrigere Löhne", "coin"], "happy": ["bessere Laune", "schlechtere Laune", "smile"]}
const BAD_UP := ["litter", "wear", "upkeep", "wages"]


## [Text, Bild, gut?] für jede Wirkung
static func lines(fx: Dictionary) -> Array:
	var o := []
	for k: String in fx:
		var up: bool = fx[k] > (0.0 if k == "happy" else 1.0)
		o.push_back([NAMES[k][0 if up else 1], NAMES[k][2], up != (k in BAD_UP)])
	return o
