extends SceneTree
## Landschaft und Bäume: welches gemalte Muster welche Farbe eines Modells trägt (UV.y = -(2 + Muster), siehe glanz.gdshaderinc).
## godot --headless -s tools/muster.gd        Nach dem Backen neuer Modelle noch einmal laufen lassen.
## Farben: w weiß g grau n braun (auch Sand) o orange y gelb r rot p rosa v lila b blau t türkis l grün. Fehlt eine, bleibt die Fläche glatt, mit * davor behält sie, was die Farbe von selbst ergibt.
const RULES := [
	["desk_keeper", "* n14 o14"], ["xm_deer", "* n14 o14"], ["xm_peek", "* n14 o14 g14 w14"], ["xm_santa", "* r16 w14"], ["xm_elf", "* r16 l16 w14"], ["xm_porter", "* n14 w14"], ["xm_ginger", "* n12 o12"],	["fen_band", "* o14 w14"], ["fen_fox", "* o14 w14"], ["fen_host", "* o14 w14"], ["fen_king", "* o14 w14"], ["fen_peek", "* o14 w14"], ["fen_sleep", "* o14 w14"], ["fen_digger", "* o14 w14"],
	["wild_desert_palm", "n23 l12"], ["wild_desert_camels", "n14 o14"], ["wild_desert_vulture", ""], ["wild_desert_skull", "w12 n12"], ["wild_desert_ribs", "w12 n12"],
	["wild_desert_sphinx", "n2 o2 y2 w2"], ["wild_desert_obelisk", "n2 o2 y2 w2"], ["wild_desert_jar", "n8 o8 r8"], ["wild_desert_dune", ""], ["wild_desert_ripple", ""],
	["wild_desert_berm", ""], ["wild_desert", "n23 o23 r23 y23 w23 g20 l12"],
	["wild_snow_bear", "w14 y14 n14"], ["wild_snow_peng", ""], ["wild_snow_man", "w12"], ["wild_snow_igloo", "w2 b2 t2"], ["wild_snow_fir", "n22 l12 w12 b12"],
	["wild_snow_berm", "w12 b12"], ["wild_snow_bump", "w12 b12"], ["wild_snow_drift", "w12 b12"], ["wild_snow", "b21 t21 w12 g20 n20 v20"],
	["wild_jungle_bamboo", "l12 y12"], ["wild_jungle_palm", "n23 l12"], ["wild_jungle_giant", "n22 l11"], ["wild_jungle_mid", "n22 l11"], ["wild_jungle_far", "n22 l11"],
	["wild_jungle_bush", "l11"], ["wild_jungle_head", "g20 n20 l20 w20 y20"], ["wild_jungle_ruin", "g2 n2 w2 y2 l11"], ["wild_jungle_cliff", "l11 n20 g20"], ["wild_jungle_karst", "l11 n20 g20 w20"],
	["wild_jungle_parrot", ""], ["wild_jungle_butter", ""], ["wild_jungle", "n22 g20 l12"],
	["wild_cloud_fl", "w14 v14 p14 b14 n22"], ["wild_cloud_heap", "w14 v14 p14 b14"], ["wild_cloud_cliff", "w14 v14 p14 b14"], ["wild_cloud_edge", "w14 v14 p14 b14"], ["wild_cloud_tower", "w14 v14 p14 b14"],
	["wild_cloud_crystal", "v21 p21 b21 t21"], ["wild_cloud_shroom", "p5 v5 r5"], ["wild_cloud", ""],
	["wild_deep_ship", "n0 o0 g0"], ["wild_deep_statue", "g20 w20 t20"], ["wild_deep_kelp", "l12 t12"], ["wild_deep_clam", "p12 v12 w12"], ["wild_deep_brain", "p6 v6 o6 r6 y6"],
	["wild_deep_tubes", "p5 v5 o5 r5 y5"], ["wild_deep_table", "p5 v5 o5 r5 y5 n20 g20"], ["wild_deep_anem", ""], ["wild_deep_fan", ""], ["wild_deep_garden", "p5 v5 o5 r5 n20 g20 b20 l12"], ["wild_deep_reef", "p5 o5 r5 n20 g20 b20 v20 l12"],
	["wild_deep", "b20 v20 t20 g20 n20"],
	["wild_dino_bronto", "l7 t7"], ["wild_dino_family", "l7 t7 o7 v7"], ["wild_dino_rex", "r7 o7"], ["wild_dino_wader", "l7 t7 b7"], ["wild_dino_tail", "l7 t7 o7"], ["wild_dino_ptero", ""],
	["wild_dino_arau", "n22 l11"], ["wild_dino_bones", "w12 n12"], ["wild_dino_ribs", "w12 n12"], ["wild_dino_skull", "w12 n12"], ["wild_dino_nest", "n19 y19 w12"], ["wild_dino_treefern", "n23 l12"],
	["wild_dino_cycad", "n13 l12"], ["wild_dino_mesa", "n23 o23 r23 l11"], ["wild_dino_terrace", "n23 o23 r23 y23 w23"], ["wild_dino_volc", "n23 g20 r23"], ["wild_dino_cliff", "n23 g20 l11 o23 r23"], ["wild_dino", "n20 g20 l12 r20"],
	["wild_spuk_big", "n22 v22 o11 y11 r11"], ["wild_spuk_crook", "n22 v22 g22"], ["wild_spuk_heap", "o11 y11 r11 n11"], ["wild_spuk_leaves", "o11 y11 r11 n11"], ["wild_spuk_hill", "v20 l11 n20 g20"], ["wild_spuk_cliff", "v20 g20 n20"],
	["wild_spuk_edge", "v20 g20 n20"], ["wild_spuk_fall", "v20 g20 n20"], ["wild_spuk_house", "v0 n0 g2"], ["wild_spuk_cat", "v14 g14"], ["wild_spuk_scare", "n17 b17 y19 o9 r9"], ["wild_spuk_corn", "y19 n19 l12"], ["wild_spuk_stump", "n22 v22"],
	["wild_spuk_shroom", "v5 r5 o5"], ["wild_spuk_pumpkin", "o12 n22"], ["wild_spuk_jack", "o12"], ["wild_spuk_patch", "o12 l11"], ["wild_spuk", ""],
	["wild_xmas_fir", "l11 n22 w12"], ["wild_xmas_big", "l11 n22 w12"], ["wild_xmas_hill", "n13 o13 w12 p12"], ["wild_xmas_cliff", "n13 o13 w12 p12"], ["wild_xmas_edge", "n13 o13 w12 p12"], ["wild_xmas_house", "n12 o12 w12"],
	["wild_xmas_guard", "r16 b16 l16"], ["wild_xmas_santa", "r16 w14"], ["wild_xmas_man", "n12 o12"], ["wild_xmas_herd", "n14 o14"], ["wild_xmas_gifts", "r5 l4 b4 y8 p5 v6"], ["wild_xmas_pile", "r5 l4 b4 y8 p5 v6"], ["wild_xmas_holly", "l12"],
	["wild_xmas_sleigh", "r4 n0 l4"], ["wild_xmas_blocks", "r5 l4 b4 y8 p5 v6 n0"], ["wild_xmas_mug", "r4 w12"], ["wild_xmas", ""],
	["deco_palm__snow", "w12 b21 n23"], ["deco_palm__cloud", "w14 p14 v14 b14 n12"], ["deco_palm__deep", "p5 v5 o5 l12 n23"], ["deco_palm__xmas", ""], ["deco_palm", "n23 o23 l12"],
	["deco_tree__cloud", "w14 p14 v14 b14"], ["world_tree__cloud", "w14 p14 v14 b14"], ["deco_pine__cloud", "w14 p14 v14 b14"],
	["deco_tree__deep", "p5 v5 o5 r5 l12 n20 b20"], ["world_tree__deep", "p5 v5 o5 r5 l12 n20 b20"], ["deco_pine__deep", "l12 t12 p5"],
	["deco_tree__snow", "w12 b12 n22 l11 g22"], ["world_tree__snow", "w12 b12 n22 l11 g22"], ["deco_pine__snow", "w12 b12 n22 l12 t12"],
	["deco_tree__desert", "l11 n23 o23 w23"], ["world_tree__desert", "l11 n23 o23 w23"], ["deco_pine__desert", "l12 n23 o23"],
	["deco_tree__spuk", "n22 v22 o11 y11 r11 l11"], ["world_tree__spuk", "n22 v22 o11 y11 r11 l11"], ["deco_pine__spuk", "n22 v11 o11 l11 g11"],
	["deco_tree__", "n22 l11 o11 r11"], ["world_tree__", "n22 l11 o11 r11"], ["deco_pine__", "n22 l11 w12"],
]

static func tone(c: Color) -> String:
	if c.s < 0.17 or c.v < 0.10:
		return "w" if c.v > 0.84 else "g"
	var h := c.h
	if h < 0.02 or h > 0.965:
		return "r" if c.s > 0.5 else "p"
	if h < 0.145 and (c.v < 0.80 or c.s < 0.45):
		return "n"
	if h < 0.10:
		return "o"
	if h < 0.18:
		return "y"
	if h < 0.43:
		return "l"
	if h < 0.53:
		return "t"
	if h < 0.69:
		return "b"
	return "v" if h < 0.84 else "p"


func _init() -> void:
	var only := OS.get_cmdline_user_args()
	for f in DirAccess.get_files_at("res://assets/meshes"):
		if not f.ends_with(".res") or "__alt" in f or not only.is_empty() and not f.begins_with(only[0]):
			continue
		for r: Array in RULES:
			if not f.begins_with(r[0]):
				continue
			_dress(f, r[1])
			break
	quit()


func _dress(f: String, rule: String) -> void:
	var map := {}
	for w in rule.split(" ", false):
		map[w[0]] = int(w.substr(1))
	var a: Array = (load("res://assets/meshes/" + f) as Mesh).surface_get_arrays(0)
	var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var size := (load("res://assets/meshes/" + f) as Mesh).get_aabb().size
	var big := 32 if f.begins_with("wild_") and maxf(size.y, minf(size.x, size.z)) > 14.0 else 0          # Berge und Wände: Muster fünfmal so groß
	var seen := {}
	var left := {}
	var hit := false
	for i in u.size():
		if u[i].y > 0.02 or u[i].y < -0.002 and u[i].y > -0.5:          # leuchtet, Auge
			continue
		var t := tone(c[i])
		if map.has("*") and (not map.has(t) or u[i].y < -0.5):
			continue
		var want: float = -2.0 - map[t] - big if map.has(t) else -1.0
		(seen if map.has(t) else left)[t] = true
		if absf(u[i].y - want) > 0.05:
			u[i].y = want
			hit = true
	print("%s%s  %s  glatt: %s" % [f.trim_suffix(".res"), " GROSS" if big else "", "".join(seen.keys()), "".join(left.keys())])
	if hit:
		a[Mesh.ARRAY_TEX_UV] = u
		ResourceSaver.save(MeshKit.pack(a, true), "res://assets/meshes/" + f)
