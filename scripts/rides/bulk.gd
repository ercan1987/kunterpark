class_name Bulk
extends Resource
## Wie hoch ragt ein Bau wirklich, auf jedem Quadratmeter, mitsamt Umbauten, Schildern und allem, was schwingt?
## Gemessen mit „free umrisse“ (tests/shot.gd), gespeichert in assets/umrisse.res. Danach richten sich Strecken, Stützen und neue Gebäude.

const STEP := 1.0                 ## Kantenlänge eines Feldes in Metern

@export var w := {}               ## "id" oder "id/Höhenstufe" -> [Breite, Tiefe, Höhen in Zehntelmetern als Bytes, Zeile für Zeile]
@export var cars := {}            ## Bahnart -> [halbe Breite, unten, oben] des Zuges, von der Schiene aus

static var _all: Bulk


static func all() -> Bulk:
	if _all == null:
		_all = load("res://assets/umrisse.res")
	return _all


static func car(style: String) -> Array:
	return all().cars.get(style, [0.9, -0.5, 2.2])


static func of(id: String, tall := 1) -> Array:
	var d := all().w
	return d.get("%s/%d" % [id, tall], d.get(id, []))


## Höhe des Baus an dieser Stelle, von seiner Mitte aus gerechnet (nicht gedreht).
static func top(e: Array, x: float, z: float) -> float:
	var i := floori(x / STEP) + int(e[0]) / 2
	var j := floori(z / STEP) + int(e[1]) / 2
	if i < 0 or j < 0 or i >= int(e[0]) or j >= int(e[1]):
		return 0.0
	return float((e[2] as PackedByteArray)[j * int(e[0]) + i]) * 0.2


## Alle Felder eines Baus in der Welt: ruft f(Feld x, Feld z, Höhe) auf.
static func each(b: Building, f: Callable) -> void:
	var e := of(b.id, (b as Ride).tall if b is Ride else 1)
	if not e.is_empty():
		lay(e, b.position, b.rotation.y, f)


static func lay(e: Array, at: Vector3, turn: float, f: Callable) -> void:
	var c := roundf(cos(turn))
	var s := roundf(sin(turn))
	var h: PackedByteArray = e[2]
	var nx := int(e[0])
	for k in h.size():
		if h[k] == 0:
			continue
		var x := (k % nx - nx / 2 + 0.5) * STEP
		var z := (k / nx - int(e[1]) / 2 + 0.5) * STEP
		f.call(floori(at.x + x * c + z * s), floori(at.z - x * s + z * c), h[k] * 0.2)
