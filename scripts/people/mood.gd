class_name Mood
extends RefCounted
## Das Bild über dem Kopf. Es bleibt mindestens zehn Sekunden stehen, damit man es in Ruhe sehen kann.
## Kommt inzwischen etwas Neues dazu, wechselt es, aber nie schneller als man hinschauen kann.

const HOLD := 10.0
const GLANCE := 1.6

var icon := ""
var t := 0.0
var age := 9.0
var next := ""


func show(i: String, secs := 0.0) -> void:
	if i == "":
		return
	if i == icon and t > 0.0:
		t = maxf(t, maxf(HOLD, secs))
		next = ""
	elif t > 0.0 and age < GLANCE:
		next = i
	else:
		icon = i
		t = maxf(HOLD, secs)
		age = 0.0
		next = ""


func tick(dt: float) -> void:
	age += dt
	if t > 0.0:
		t -= dt
	if next != "" and age >= GLANCE:
		show(next)


func clear() -> void:
	t = 0.0
	next = ""


## Größe: springt beim Wechsel kurz auf und wird am Ende weich kleiner.
func size() -> float:
	return minf(1.0, t * 3.0) * (1.0 + 0.32 * sin(clampf(age / 0.35, 0.0, 1.0) * PI)) * minf(1.0, 0.35 + age * 5.0)
