class_name IgluCave
extends GhostHouse
## Iglu-Geheimnis: Kistenschlitten gleiten durchs Iglu. Wer mitfährt, besucht die Pinguinfamilie Zimmer für Zimmer.


func kind() -> String:
	return "iglu"


func _build() -> void:
	super()
	snap = Vector3(0.35, 1.0, 2.1)


func _skin() -> Dictionary:
	return {"base": "iglu_base", "cart": "iglu_cart", "pop": "pin_a", "cry": ["giggle", "hello"]}
