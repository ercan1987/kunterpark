class_name FossilCave
extends GhostHouse
## Knochenhöhle: Rollstämme fahren durch den Fels. Wer mitfährt, besucht die Höhlenbewohner Zimmer für Zimmer.


func kind() -> String:
	return "fossil"


func _build() -> void:
	super()
	snap = Vector3(0.35, 1.0, 2.1)


func _skin() -> Dictionary:
	return {"base": "fossil_base", "cart": "fossil_cart", "pop": "bon_a", "size": 0.70, "cry": ["giggle", "hello"]}
