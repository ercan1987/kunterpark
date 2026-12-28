class_name DreamCave
extends GhostHouse
## Traumland: Riesenpantoffeln gleiten unter die Bettdecke. Wer mitfährt, besucht die Traumschafe Zimmer für Zimmer.


func kind() -> String:
	return "dreamland"


func _build() -> void:
	super()
	snap = Vector3(0.35, 1.0, 2.1)


func _skin() -> Dictionary:
	return {"base": "dreamland_base", "cart": "dreamland_cart", "pop": "drm_a", "cry": ["sheep", "giggle"]}
