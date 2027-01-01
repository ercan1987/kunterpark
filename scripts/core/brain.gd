class_name Brain
extends RefCounted
## Rechenaufgaben, die man erst ab etwa zehn Jahren schafft: Prozente, Brüche, Klammern, Durchschnitt, Rauminhalt.
## Sie schalten die schnellen Bahnen frei. Die Antwort ist immer eine ganze, positive Zahl und wird getippt, raten geht also nicht.

static var _last := -1


## Liefert [Aufgabe, Antwort].
static func ask(kind := -1) -> Array:
	var k := kind
	while k < 0 or k == _last and kind < 0:
		k = randi_range(0, 7)
	_last = k
	match k:
		0:                                 # Klammer und Division
			var d := randi_range(4, 9)
			var r := randi_range(12, 29)
			var a := randi_range(13, 19)
			var b := randi_range(6, 9)
			var c := a * b - d * r
			if c > 0:
				return ["(%d · %d − %d) : %d" % [a, b, c, d], r]
			return ["(%d · %d + %d) : %d" % [a, b, -c, d], r]
		1:                                 # Prozent
			var p: int = [15, 35, 45, 65, 85].pick_random()
			var n := randi_range(6, 24) * 20
			return ["Wie viel sind %d %% von %d?" % [p, n], p * n / 100]
		2:                                 # Brüche
			var f: Array = [[3, 4], [2, 3], [5, 6], [3, 8], [4, 5]].pick_random()
			var g: Array = [[2, 5], [3, 7], [5, 9], [4, 11]].pick_random()
			var x := randi_range(7, 15) * int(f[1])
			var y := randi_range(6, 12) * int(g[1])
			return ["%d/%d von %d plus %d/%d von %d" % [f[0], f[1], x, g[0], g[1], y], int(f[0]) * x / int(f[1]) + int(g[0]) * y / int(g[1])]
		3:                                 # Durchschnittstempo
			var v1 := randi_range(5, 8) * 10
			var v2 := v1 + randi_range(2, 5) * 10
			return ["Ein Zug fährt 2 Stunden mit %d km/h und danach 3 Stunden mit %d km/h. Wie schnell ist er im Durchschnitt?" % [v1, v2], (2 * v1 + 3 * v2) / 5]
		4:                                 # Punkt vor Strich, Klammer zuerst
			var c := randi_range(21, 39)
			var d := c - randi_range(6, 9)
			var b := randi_range(7, 12)
			var a := b * (c - d) + randi_range(27, 96)
			return ["%d − %d · (%d − %d)" % [a, b, c, d], a - b * (c - d)]
		5:                                 # Quadratzahlen
			var a := randi_range(13, 19)
			var b := randi_range(6, 9)
			var c := randi_range(11, 17)
			return ["%d² − %d · %d" % [a, b, c], a * a - b * c]
		6:                                 # Rauminhalt
			var a := randi_range(6, 9)
			var b := randi_range(11, 15)
			var c := randi_range(4, 8)
			return ["Eine Kiste ist %d dm lang, %d dm breit und %d dm hoch. Wie viele Liter passen hinein?" % [b, a, c], a * b * c]
	var w := randi_range(3, 7)                 # Zahlenrätsel
	var z := randi_range(14, 36)
	var m := randi_range(18, 47)
	return ["Ich denke mir eine Zahl, nehme sie mal %d und zähle %d dazu. Heraus kommt %d. Welche Zahl war es?" % [w, m, w * z + m], z]
