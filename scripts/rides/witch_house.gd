class_name WitchHouse
extends GhostHouse
## Hexenhaus: Kessel auf Rädern fahren durch das krumme Haus. Wer mitfährt, besucht Hexe Wirbelina Zimmer für Zimmer.


func kind() -> String:
	return "witchhouse"


func _build() -> void:
	super()
	snap = Vector3(0.35, 1.0, 2.1)


func _skin() -> Dictionary:
	return {"base": "witchhouse_base", "cart": "witchhouse_cart", "pop": "wit_ghost", "size": 0.8, "cry": ["giggle", "boo"]}
