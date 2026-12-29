class_name Mood
extends RefCounted
## Das Bild über dem Kopf. Es bleibt zehn Sekunden stehen, damit man es in Ruhe sehen kann, und geht dann weg.
## Wie es jemandem auf Dauer geht, steht im Gesicht (Guest.face). Dasselbe Bild kommt deshalb erst nach einer Pause wieder.
## Kommt inzwischen etwas Neues dazu, wechselt es, aber nie schneller als man hinschauen kann.

const HOLD := 10.0
const GLANCE := 1.6
const REST := 8.0

var icon := ""
var t := -REST
var age := 9.0
var next := ""


func show(i: String, _secs := 0.0) -> void:
	if i == "":
		return
	if i == icon and t > -REST:
		next = ""
	elif t > 0.0 and age < GLANCE:
		next = i
	else:
		icon = i
		t = HOLD
		age = 0.0
		next = ""


func tick(dt: float) -> void:
	age += dt
	t -= dt
	if next != "" and age >= GLANCE:
		show(next)


func clear() -> void:
	t = minf(t, 0.0)
	next = ""


## Größe: springt beim Wechsel kurz auf und wird am Ende weich kleiner.
func size() -> float:
	return clampf(t * 3.0, 0.0, 1.0) * (1.0 + 0.32 * sin(clampf(age / 0.35, 0.0, 1.0) * PI)) * minf(1.0, 0.35 + age * 5.0)
