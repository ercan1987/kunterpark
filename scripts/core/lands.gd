class_name Lands
extends RefCounted
## Die Kleider und Bahnen der Länder liegen im Browser in eigenen Paketen, damit der erste Start klein bleibt.
## Geladen wird, wenn man hinreist (Main._restart). Gebaut mit tools/lands.gd und tools/pack.py.

const PACKS := ["desert", "snow", "jungle", "cloud", "deep", "dino", "spuk", "xmas"]


static func have(isle: String) -> bool:
	return not isle in PACKS or ResourceLoader.exists("res://assets/meshes/world_gate__%s.res" % isle)


static func fetch(isle: String, done: Callable) -> void:
	Web.land(isle, func(answer: String) -> void:
		var ok := answer == "ok" and ProjectSettings.load_resource_pack("/tmp/land_%s.pck" % isle) and have(isle)
		if ok:
			Catalog.forget()
		done.call(ok))


static func has_music(isle: String) -> bool:
	return ResourceLoader.exists(Songs.path(isle, 0))


## Die Lieder eines Landes im Hintergrund holen. Klappt es nicht, geht das Spiel einfach ohne sie weiter.
static func music(isle: String, done: Callable) -> void:
	if has_music(isle) or not Songs.TITLES.has(isle):
		done.call(true)
		return
	Web.land("musik_" + isle, func(answer: String) -> void:
		done.call(answer == "ok" and ProjectSettings.load_resource_pack("/tmp/land_musik_%s.pck" % isle, false)))
