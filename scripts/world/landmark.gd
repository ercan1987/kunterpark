class_name Landmark
extends Building
## Wahrzeichen in der Mitte einer Themenwelt, siehe Themes.

var theme := "pirate"
var stars := 0
var have := {}
var age := 0.0
var _anim: Node3D
var _ring: MeshInstance3D
var _shine := 0.0


func mid() -> Vector2:
	return Vector2(origin) + Vector2(size) * 0.5


func _build() -> void:
	theme = def.group
	var body := Node3D.new()
	body.scale = Vector3.ONE * 1.35
	add_child(body)
	part("mark_" + theme, body)
	_anim = part("mark_%s_a" % theme, body)
	_anim.position = {"pirate": Vector3(0.35, 6.25, 0), "space": Vector3(0, 4.2, 0), "jungle": Vector3(0, 5.6, 0), "fairy": Vector3(0, 6.0, 0),
		"room": Vector3(0, 5.1, 0), "garden": Vector3(0, 5.2, 0), "sea": Vector3(0, 3.6, 0)}[theme]


## Kreis am Boden, zeigt beim Bauen und Antippen, wie weit die Welt reicht.
func ring(on: bool) -> void:
	if on and _ring == null:
		var t := TorusMesh.new()
		t.inner_radius = Themes.R * 2.0 - 0.35
		t.outer_radius = Themes.R * 2.0
		t.rings = 72
		t.ring_segments = 4
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(Themes.T[theme].color, 0.75)
		_ring = MeshInstance3D.new()
		_ring.mesh = t
		_ring.material_override = m
		_ring.position.y = 0.12
		_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_ring)
	if _ring:
		_ring.visible = on


func title() -> String:
	return Themes.T[theme].name


func tick(dt: float) -> void:
	age += dt
	match theme:
		"pirate": _anim.rotation.y = sin(Game.gtime * 0.9) * 0.35
		"space":
			_anim.rotation.y += dt * 0.5
			_anim.position.y = 4.2 + sin(Game.gtime * 0.6) * 0.5
		"jungle":
			_anim.rotation.y -= dt * 0.45
			_anim.position.y = 5.6 + sin(Game.gtime * 0.8) * 0.35
		"fairy": _anim.rotation.y += dt * 0.3
		"room": _anim.rotation.y += dt * 0.35
		"garden":
			_anim.rotation.y += dt * 0.6
			_anim.position.y = 5.2 + sin(Game.gtime * 1.3) * 0.4
		"sea":
			_anim.rotation.y += dt * 0.32
			_anim.position.y = 3.6 + sin(Game.gtime * 0.7) * 0.3
	if stars >= 5:
		_shine -= dt
		if _shine <= 0.0:
			_shine = 5.0
			Fx.burst(park, position + Vector3(randf_range(-3, 3), randf_range(3, 7), randf_range(-3, 3)), "stars", 0.6)


func star_up(n: int) -> void:
	Fx.burst(park, position + Vector3.UP * 5.0, "stars", 1.2)
	if n >= 5:
		Fx.fireworks(park, 6, position)
		park.crowd.cheer_all()
		Sfx.ui("fanfare")
		Game.toast.emit(Loc.f("5 Sterne! %s ist perfekt!", title()), "trophy")
		Game.theo("Fünf Sterne! Deine Welt ist perfekt!")
	else:
		Sfx.ui("star")
		Game.toast.emit(Loc.f("%s hat jetzt %d %s", [title(), n, "Stern" if n == 1 else "Sterne"]), Themes.T[theme].icon)
