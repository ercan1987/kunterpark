class_name TempleCave
extends GhostHouse
## Tempel der tausend Augen: Steinloren rumpeln durch den Tempel. Wer mitfährt, trifft drinnen die Baumfrösche und ihre Schätze.


func kind() -> String:
	return "temple"


func _build() -> void:
	super()
	snap = Vector3(0.35, 1.0, 2.1)


func _skin() -> Dictionary:
	return {"base": "temple_base", "cart": "temple_cart", "pop": "jng_a", "cry": ["croak", "giggle"]}
