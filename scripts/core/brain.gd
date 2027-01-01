class_name Brain
extends RefCounted
## Rechenaufgaben, die die schnellen Bahnen freischalten: Plus, Minus und Mal mit zweistelligen Zahlen.
## Die Antwort wird getippt, raten geht also nicht.

static var _last := -1


## Liefert [Aufgabe, Antwort]. kind: 0 plus, 1 minus, 2 mal, -1 irgendeine, aber nie zweimal dieselbe Art hintereinander.
static func ask(kind := -1) -> Array:
	var k := kind
	while k < 0 or k == _last and kind < 0:
		k = randi_range(0, 2)
	_last = k
	match k:
		0:                                 # mit Übertrag bei den Einern
			var e := randi_range(3, 9)
			var a := randi_range(2, 8) * 10 + e
			var b := randi_range(1, 7) * 10 + randi_range(10 - e, 9)
			return ["%d + %d" % [a, b], a + b]
		1:                                 # über den Zehner
			var e := randi_range(1, 6)
			var z := randi_range(4, 9)
			var a := z * 10 + e
			var b := randi_range(1, z - 2) * 10 + randi_range(e + 1, 9)
			return ["%d − %d" % [a, b], a - b]
	var n := randi_range(12, 29)
	if n % 10 == 0:
		n += 3
	var m := randi_range(3, 9)
	return ["%d · %d" % [n, m], n * m]
