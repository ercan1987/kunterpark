class_name Fine
extends Node3D
## Alles, was nur die PC-Fassung kann (Renderer „Forward+“): echtes Umgebungslicht in den Ecken, Farben strahlen auf Nachbarn ab,
## Schatten werden mit dem Abstand weicher, Lichtstrahlen in der Luft, Spiegelungen im Wasser, Laternen und Buden leuchten nachts wirklich.
## Im Browser (Compatibility) ist on() falsch und nichts davon läuft.

const WARM := Color("ffb46a")
const REACH := 170.0               ## bis hier (Abstand) leuchten Lampen wirklich, dahinter reicht der gemalte Schein
const PARTY := [Color("ff7fb0"), Color("7fc8ff"), Color("ffd46a"), Color("b48cff"), Color("7cf0b4")]
## Dunst in der Luft je Land: Dichte, wie stark die Sonne darin steht
const AIR := {"home": 0.0022, "desert": 0.0034, "snow": 0.0026, "jungle": 0.0060, "cloud": 0.0030, "deep": 0.0075, "dino": 0.0050, "spuk": 0.0062, "xmas": 0.0030}

## Mischung am Tag: Sonne, Himmelslicht, Sättigung, Kontrast, Belichtung
static var mix: Array = [1.25, 0.45, 1.42, 1.25, 0.75]
static var _on := -1
var _pool: Array[OmniLight3D] = []
var _spots: Array = []             ## [Ort, Reichweite, Farbe, Stärke]


static func on() -> bool:
	if _on < 0:
		_on = 1 if RenderingServer.get_current_rendering_method() == "forward_plus" else 0
	return _on == 1


## Grafikstufe einstellen: 3 alles, 2 ohne das Teuerste, 1 und 0 schlicht.
static func level(w: World, view: Viewport, q: int) -> void:
	var env := w.env
	var sun := w.sun
	var nice := Look.cartoon()
	env.ssao_enabled = q > 0 and nice
	env.ssao_radius = 1.1
	env.ssao_intensity = 2.2
	env.ssao_power = 1.5
	env.ssao_light_affect = 0.12
	env.ssil_enabled = q > 2 and nice
	env.ssil_radius = 4.0
	env.ssil_intensity = 0.9
	env.ssr_enabled = q > 2 and nice
	env.ssr_max_steps = 48
	env.ssr_fade_in = 0.1
	env.ssr_fade_out = 1.6
	env.volumetric_fog_enabled = q > 1 and nice
	env.glow_enabled = q > 0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if q > 1 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = [70.0, 100.0, 160.0, 230.0][q]
	sun.directional_shadow_split_1 = 0.08
	sun.directional_shadow_split_2 = 0.22
	sun.directional_shadow_split_3 = 0.5
	sun.directional_shadow_blend_splits = q > 2
	sun.light_angular_distance = 0.7 if q > 2 else 0.0
	RenderingServer.directional_shadow_atlas_set_size([2048, 2048, 4096, 8192][q], false)
	RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW,
		RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH][q])
	view.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_4X][q]
	view.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA if q > 1 else Viewport.SCREEN_SPACE_AA_FXAA
	view.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if view.scaling_3d_scale < 0.99 else Viewport.SCALING_3D_MODE_BILINEAR
	view.mesh_lod_threshold = [1.5, 1.0, 0.8, 0.6][q]


## Stimmung nach Tageszeit und Land. Läuft am Ende von World._update_day().
static func mood(w: World, night: float) -> void:
	var indoors := not w.inside.is_empty()
	if indoors:
		night = 1.0                    # in den Häusern zählen nur die Lampen
	var env := w.env
	var sun := w.sun
	if not Look.cartoon():
		env.glow_intensity = 0.0 if night < 0.1 else 0.6 * night
		return
	env.glow_normalized = false
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = lerpf(1.05, 0.72, night)
	env.glow_hdr_scale = 2.0
	env.glow_strength = 1.0
	env.glow_intensity = lerpf(0.28, 0.85, night)
	sun.shadow_blur = 1.0 if Look.level > 2 else 1.8
	sun.shadow_normal_bias = 1.4
	sun.shadow_bias = 0.05
	var day := 1.0 - night
	sun.light_energy *= lerpf(0.75, mix[0], day)
	RenderingServer.global_shader_parameter_set("himmel", 0.85 if indoors else lerpf(0.42, mix[1], day))
	env.adjustment_saturation *= 1.0 if indoors else lerpf(1.1, mix[2], day)
	env.adjustment_contrast = lerpf(1.04, mix[3], day)
	env.tonemap_exposure *= lerpf(1.0, mix[4], day) * lerpf(1.0, 1.16, w.park_snow * day)      # Schnee soll leuchten
	var d: float = AIR.get(Game.isle, 0.003)
	env.volumetric_fog_density = d * lerpf(1.0, 1.9, night)
	env.volumetric_fog_albedo = env.fog_light_color.lerp(Color.WHITE, 0.35)
	env.volumetric_fog_anisotropy = 0.55
	env.volumetric_fog_length = 150.0
	env.volumetric_fog_detail_spread = 1.6
	env.volumetric_fog_ambient_inject = 0.0
	env.volumetric_fog_sky_affect = 0.0
	env.volumetric_fog_emission = env.fog_light_color
	env.volumetric_fog_emission_energy = lerpf(0.05, 0.03, night)
	sun.light_volumetric_fog_energy = lerpf(1.6, 0.7, night)


## Neu sammeln, was leuchtet. Gerufen von Park._light_map(), also nach jedem Bauen.
func gather(pk: Park) -> void:
	_spots.clear()
	for b in pk.buildings:
		if b.def.cat == "deco" and not b.id in ["lamp", "lantern"]:
			continue
		var mid := b.global_position + Vector3(0, 0, 0)
		var h: float = float(b.def.get("h", 2.5))
		if b.id in ["lamp", "lantern"]:
			_spots.push_back([mid + Vector3.UP * 2.3, 7.5, WARM, 5.5])
		elif b.def.cat in ["shop", "game"]:
			_spots.push_back([mid + Vector3(0, minf(h, 2.2), 0) + b.global_basis.z * 1.1, 6.0, Color("ffc98a"), 4.0])
		elif b.def.cat == "ride":
			var r := maxf(b.size.x, b.size.y) * 1.0
			_spots.push_back([mid + Vector3.UP * clampf(h * 0.6, 2.5, 9.0), r + 7.0, PARTY[posmod(b.origin.x * 7 + b.origin.y * 3, PARTY.size())], 9.0])


func _process(_dt: float) -> void:
	var w := get_parent() as World
	var cam := get_viewport().get_camera_3d()
	var much: float = w._night if w and w.inside.is_empty() and Look.cartoon() and Look.level > 0 else 0.0
	var n := 0
	if much > 0.02 and cam:
		var eye := cam.global_position
		var most: int = [0, 48, 110, 220][Look.level]
		for s: Array in _spots:
			if n >= most:
				break
			var away: float = eye.distance_to(s[0])
			if away > REACH + s[1]:
				continue
			if n >= _pool.size():
				var o := OmniLight3D.new()
				o.shadow_enabled = false
				o.omni_attenuation = 1.3
				o.light_specular = 0.6
				o.light_volumetric_fog_energy = 1.4
				add_child(o)
				_pool.push_back(o)
			var l := _pool[n]
			l.visible = true
			l.global_position = s[0]
			l.omni_range = s[1]
			l.light_color = s[2]
			l.light_energy = float(s[3]) * much * smoothstep(REACH + float(s[1]), REACH * 0.75, away)
			n += 1
	for i in range(n, _pool.size()):
		_pool[i].visible = false
