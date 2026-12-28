class_name WreckCave
extends GhostHouse
## Versunkenes Schiff: Schatzkisten rollen durch den Rumpf. Wer mitfährt, besucht die Bewohner Zimmer für Zimmer.


func kind() -> String:
	return "wreck"


func _build() -> void:
	super()
	snap = Vector3(0.35, 1.0, 2.1)


func _skin() -> Dictionary:
	return {"base": "wreck_base", "cart": "wreck_cart", "pop": "wrk_a", "size": 0.72, "cry": ["giggle", "hello"]}
