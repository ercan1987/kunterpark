class_name SantaHouse
extends GhostHouse
## Haus vom Weihnachtsmann: Kleine Schlitten fahren durchs Lebkuchenhaus. Wer mitfährt, besucht Zimmer für Zimmer.


func kind() -> String:
	return "santahouse"


func _build() -> void:
	super()
	snap = Vector3(0.35, 1.0, 2.1)


func _skin() -> Dictionary:
	return {"base": "santahouse_base", "cart": "santahouse_cart", "pop": "xm_elf2", "size": 0.8, "cry": ["giggle", "yay"]}
