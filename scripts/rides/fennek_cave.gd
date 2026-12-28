class_name FennekCave
extends GhostHouse
## Fennek-Höhle: Körbe rollen durch die schlafende Sanddüne. Wer mitfährt, besucht die Fuchsfamilie Zimmer für Zimmer.


func kind() -> String:
	return "fennek"


func _skin() -> Dictionary:
	return {"base": "fennek_base", "cart": "fennek_cart", "pop": "fen_fox", "cry": ["giggle", "hello"]}
