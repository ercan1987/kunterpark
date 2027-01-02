extends SceneTree
## Backt alle Modelle nach res://assets/meshes. Unkomprimiert, denn klein macht sie erst tools/pack.py. Aufruf: godot --headless -s tools/bake.gd
## Danach tools/laub.gd (Bäume), tools/muster.gd (Landschaft) und tools/tiere.gd (Fell und Schuppen).

var TRACKS: Array = RidePath.DEEP.keys()

## Gleismuster: vorn und hinten geht es in Wirklichkeit weiter, darum mit Nachbarstücken schattieren. up: so hoch über dem Boden
static func _shade_piece(k: MeshKit, up: float) -> void:
	var n := k.v.size()
	var m := k.idx.size()
	var long := 0.0
	for q in k.v:
		long = maxf(long, q.z)
	for side: float in [-1.0, 1.0]:
		var first := k.v.size()
		for i in n:
			k.v.push_back(k.v[i] + Vector3(0, 0, long * side))
			k.n.push_back(k.n[i])
			k.c.push_back(k.c[i])
			k.lo.push_back(k.lo[i])
		for i in m:
			k.idx.push_back(first + k.idx[i])
	for i in k.v.size():
		k.v[i].y += up
	k.bake_ao(1.2)
	k.v.resize(n)
	k.n.resize(n)
	k.c.resize(n)
	k.lo.resize(n)
	k.idx.resize(m)
	for i in n:
		k.v[i].y -= up


## Teile, die über die eigenen Felder hinausragten und auf Nachbarwegen lagen (gefunden mit free baupruef).
## Modell: [ab |x|, bis |x|, bis z, so weit nach vorn]
const TUCK := {"grow_puppet_3": [2.7, 9.0, -2.8, 1.0], "grow_whale_3": [0.0, 9.0, -4.1, 0.95], "croc_base": [5.5, 9.0, -5.4, 0.7], "croc_tail": [5.5, 9.0, -5.4, 0.7], "mark_jungle": [0.0, 0.4, -2.2, 0.55], "treetop_base": [3.1, 9.0, -3.95, 0.8], "skate_base": [0.0, 1.15, -3.7, 0.75], "grow_jumbo_3": [3.0, 9.0, -4.3, 0.7],
	"grow_ape_2": [0.0, 1.1, -5.8, 0.6], "grow_bellswing_3": [3.3, 9.0, -3.9, 0.65], "grow_funnel_3": [3.6, 9.0, -4.1, 0.6], "grow_balloons_2": [0.0, 0.6, -4.8, 0.6], "grow_lambs_2": [3.9, 9.0, -4.7, 0.55],
	"grow_snake_3": [2.6, 9.0, -4.2, 0.55], "grow_batswing_3": [1.7, 9.0, -3.9, 0.55], "grow_fennek_2": [3.8, 9.0, -4.2, 0.5]}
## Zu lang geraten: [Achse, ab hier, Rest auf diesen Anteil gestaucht]
const PRESS := {"bronto_base": [Vector3.AXIS_X, -5.6, 0.32], "lavaboat_base": [Vector3.AXIS_Z, -5.4, 0.35]}

static func _tuck(all: Dictionary) -> void:
	for n: String in TUCK:
		if all.has(n):
			var k: MeshKit = all[n]
			var t: Array = TUCK[n]
			for i in k.v.size():
				if absf(k.v[i].x) >= t[0] and absf(k.v[i].x) <= t[1] and k.v[i].z <= t[2]:
					k.v[i].z += t[3]
	for n: String in PRESS:
		if all.has(n):
			var k: MeshKit = all[n]
			var t: Array = PRESS[n]
			for i in k.v.size():
				if k.v[i][t[0]] < t[1]:
					k.v[i][t[0]] = t[1] + (k.v[i][t[0]] - float(t[1])) * float(t[2])


func _init() -> void:
	var t := Time.get_ticks_msec()
	var only := Array(OS.get_cmdline_user_args())     # nur Modelle, deren Name so anfängt
	var all := {}
	var wild := not only.is_empty() and only.all(func(p: String) -> bool: return p.begins_with("wild_") or p in ["deco_tree__", "deco_pine__", "deco_palm__", "deco_hedge__", "deco_mushroom__", "world_tree__"])
	var file := OS.get_environment("DATEI")           # DATEI=models_dino: nur diese eine Modelldatei bauen, für schnelle Proben
	if file != "":
		wild = true
		(load("res://scripts/gfx/%s.gd" % file) as GDScript).call("add", all)
		Models.adapt(all)
	elif wild:                                          # nur Landschaft: geht viel schneller
		ModelsWild.add(all)
	elif not only.is_empty() and only.all(func(p: String) -> bool: return p.begins_with("tale_")):
		ModelsTale.add(all)
		ModelsTheo.add(all)
		for name: String in all:
			if (all[name] as MeshKit).has_meta("from"):
				ModelsFolk.fit(all[name], all[name].get_meta("from"))
	elif OS.get_environment("NURLAND") != "":
		all = Models.all(OS.get_environment("NURLAND"))
	else:
		all = Models.all()
		for land: String in ["desert", "snow", "jungle", "cloud", "deep", "dino", "spuk", "xmas"]:
			all.merge(Models.all(land))
	_tuck(all)
	var total := 0
	var land_only := OS.get_environment("NURLAND")   # NURLAND=cloud: nur die Fassungen dieses Landes
	for name: String in all:
		if land_only != "" and not name.ends_with("__" + land_only):
			continue
		if not only.is_empty() and not only.any(func(p: String) -> bool: return name.begins_with(p)):
			continue
		if name in ["deco_tree", "world_tree", "deco_pine", "world_pine"]:      # die backt tools/laub.gd
			continue
		var k: MeshKit = all[name]
		if not (name in ["deco_tree", "world_tree", "deco_pine", "world_pine", "isle_jtree"] or name.begins_with("world_cloud") or name.begins_with("wild_") or name.begins_with("pal_") or name.begins_with("cap_") or name.begins_with("held_") or name.begins_with("toss_") or name.begins_with("litter_") or (name.begins_with("hat") and not name.begins_with("hattower"))):
			if name.contains("_piece") and TRACKS.has(name.get_slice("_", 0)):
				_shade_piece(k, 6.0 if name.ends_with("hi") else 0.0)
			else:
				k.bake_ao(1.2 if k.v.size() > 1500 or name.ends_with("_tail") else 0.7, not name.begins_with("carousel_s") or name == "carousel_base")
		total += k.idx.size() / 3
		if name.begins_with("seller_"):        # Hemd und Mütze gestrickt, Schürze gemalt; Gesichter und Haare legt ModelsFolk.bust fest
			var skins := {}
			for i in k.uv.size():
				if k.uv[i].y == -1.0: skins[k.c[i].to_html(false)] = true
			for i in k.uv.size():                # 64 dazu: feiner gestrickt
				if k.uv[i].y == 0.0: k.uv[i].y = -1.0 if skins.has(k.c[i].to_html(false)) else -78.0 if k.c[i].s < 0.12 else -82.0
		if name == "guest_tiny":           # Farbe und Deckung tragen dort je Gast etwas anderes, die Schattierung zieht nach UV um
			for i in k.v.size():
				k.uv[i] = Vector2(k.c[i].a, 0.0)
				k.c[i] = Color.WHITE
		if name == "guest_simple" or name.begins_with("guest_hairfar"):
			ResourceSaver.save(MeshKit.simpler(k.commit().surface_get_arrays(0), 0.52), "res://assets/meshes/%s.res" % name)
			continue
		var err := ResourceSaver.save(k.commit_lods() if not (name.begins_with("guest") or name.begins_with("held_") or (name.begins_with("hat") and not name.begins_with("hattower")) or name in (ModelsTale.FIGURES + ["theo"]).map(func(f: String) -> String: return "tale_" + f)) else k.commit(true), "res://assets/meshes/%s.res" % name)
		if err != OK:
			push_error("%s: %s" % [name, err])
		print("%-20s %6d Dreiecke" % [name, k.idx.size() / 3])
	for l in (0 if wild and not "insel" in only else Island.GROW.size()):
		for isle: String in Island.STEEP:
			if OS.has_environment("INSEL") and isle != OS.get_environment("INSEL"):      # nur der Boden eines Landes: INSEL=dino … -- insel
				continue
			Island.isle = isle
			ResourceSaver.save(Island.build_island(l), "res://assets/meshes/island%d%s.res" % [l, "" if isle == "home" else "__" + isle])
	print("gesamt %d Dreiecke in %d ms" % [total, Time.get_ticks_msec() - t])
	quit()
