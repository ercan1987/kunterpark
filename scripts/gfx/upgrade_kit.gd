class_name UpgradeKit
extends RefCounted
## Alles, was eine Stufe 2 (Super) oder 3 (Mega) sofort sichtbar macht: Lauflichter, Türme,
## Leuchtschild, Lichtstrahlen, Flügel und Raketen. Wird beim ersten Mal gebaut und dann geteilt.

const SILVER := Color("eef3fb")
const TITLES := ["", "", "SUPER", "MEGA"]
static var _cache := {}


static func _shared(key: String, make: Callable) -> Mesh:
	if not _cache.has(key):
		var k := MeshKit.new()
		make.call(k)
		_cache[key] = k.commit_lods()
	return _cache[key]


# --- Neuer Look ------------------------------------------------------------------------

## Blumenbeet rundherum und schlanke Laternen mit Lichterkette. Vorne bleibt der Eingang frei.
## open: an den Seiten fährt der Zug hinaus, dort bleibt alles frei.
## gates: x-Stellen hinten, an denen eine verlängerte Bahn flach hindurchfährt
static func garden(w: float, d: float, lvl: int, small: bool, open := false, gates := []) -> Mesh:
	return _shared("g%d_%d_%d_%s_%s%s%s" % [w, d, lvl, small, open, Catalog.land, gates], func(k: MeshKit) -> void:
		var F := ModelsFilm
		var dry := Catalog.land == "desert"
		if small:
			for s: float in [-1.0, 1.0]:
				_pot(k, Vector3(s * (w - 0.12), 0.02, d - 0.10), 0.8 if lvl == 2 else 1.0, lvl == 3)
				if lvl == 3:
					_post(k, Vector3(s * (w - 0.10), 0, -d + 0.12), 2.5)
			if lvl == 3:
				_garland(k, Vector3(-w + 0.10, 2.35, -d + 0.12), Vector3(w - 0.10, 2.35, -d + 0.12), 0.3)
			return
		var hw := w - 0.22
		var hd := d - 0.22
		var rng := RandomNumberGenerator.new()
		rng.seed = 4
		var gap := 1.75
		var cs := [F.ROSE, F.CREAM, F.HONEY, F.LAV, F.PEACH]
		for side in (2 if open else 4):
			var len_ := (hw if side < 2 else hd) * 2.0
			var cnt := int(len_ / 0.42)
			for i in cnt:
				var t := -len_ * 0.5 + (i + 0.5) * len_ / cnt
				if side == 0 and absf(t) < gap or side == 1 and gates.any(func(x: float) -> bool: return absf(t - x) < 1.25):
					continue
				var p: Vector3 = [Vector3(t, 0, hd), Vector3(t, 0, -hd), Vector3(hw, 0, t), Vector3(-hw, 0, t)][side]
				var r := rng.randf()
				var h := 0.20 + r * 0.10 + 0.08 * (lvl - 2)
				if Catalog.land == "snow":    # Schnee: Eisblöcke, dazwischen Tännchen, Beeren und Lämpchen
					if i % 3 == 0:
						k.paint(F.PINE.darkened(0.12), 0.05).push(p + Vector3(0, 0.02, 0)).lathe([Vector2(0.21, 0), Vector2(0.10, h * 1.3), Vector2(0, h * 2.6)], 7).pop()
						k.paint(Color("f5faff"), 0.1).push(p + Vector3(0, h * 1.35, 0)).lathe([Vector2(0.125, 0), Vector2(0, h * 1.32)], 7).pop()
					else:
						k.paint([Color("a4d8ef"), Color("d3effa")][i % 2], 0.92, 0.05).push(p + Vector3(0, 0.13, 0), Vector3(0, 12 * sin(i * 2.0), 0)).rbox(Vector3(0.36, 0.26, 0.30), 0.06, 1).pop()
						k.paint([Color("ffd86b"), Color("ff8a7a"), Color("8fd8ff")][i % 3], 0.6, 1.3).push(p + Vector3(0, 0.31, 0)).sph(Vector3(0.055, 0.07, 0.055), 6, 4).pop()
					continue
				if Catalog.land == "cloud":   # Wolken: Bauschrand, darauf Sternblumen und goldene Sterne
					k.paint(DressCloud.PUFF.lerp(DressCloud.PUFF2, 0.4 * (i % 2)), 0.06).push(p + Vector3(0, 0.10, 0)).sph(Vector3(0.30, h * 0.9, 0.30), 8, 5).pop()
					if i % 3 == 0:
						DressCloud.starflower(k, p + Vector3(0, 0.18, 0), 0.34 + 0.10 * (lvl - 2), DressCloud.BOW[(i / 3) % 6], i * 1.3)
					elif i % 3 == 1 and lvl > 2:
						DressCloud.star(k, p + Vector3(0, h * 0.9 + 0.22, 0), 0.12, DressCloud.GOLD, 0.0 if side < 2 else 90.0, 0.7)
					continue
				if Catalog.land == "deep":    # Unterwasser: Sandkante mit Muscheln, Korallen, Seesternen und Leuchtperlen
					var yaw: float = [0.0, 180.0, 90.0, -90.0][side]
					var hue: Color = DressDeep.REEF[(i / 2 + side) % 6]
					if i % 4 == 0:
						DressDeep.coral(k, p + Vector3(0, 0.03, 0), h * 2.2, hue, i + side * 3, 3)
					elif i % 4 == 2:
						if lvl > 2:
							DressDeep.pearl(k, p + Vector3(0, 0.22, 0), 0.17, DressDeep.PEARL, 0.9)
							k.paint(hue, 0.4).push(p + Vector3(0, 0.05, 0)).lathe([Vector2(0.17, 0), Vector2(0.20, 0.08), Vector2(0.10, 0.10), Vector2(0, 0.10)], 9).pop()
						else:
							DressDeep.starfish(k, p + Vector3(0, 0.22, 0), 0.19, hue, Vector3(-14, yaw, 10))
					else:
						DressDeep.shell(k, p + Vector3(0, 0.05, 0), 0.22 + 0.04 * (lvl - 2), hue, Vector3(-10, yaw, 0), 0.30, DressDeep.PEARL, 5)
					continue
				if Catalog.land == "dino":    # Dinoland: Findlinge, dazwischen Farne, Eier und Knochen
					if i % 4 == 2:
						DressDino.fern(k, p + Vector3(0, 0.04, 0), 0.36 + 0.12 * (lvl - 2), DressDino.FERN, 6)
					elif i % 4 == 0:
						if lvl > 2:
							DinoKit.egg(k, p + Vector3(0, 0.10, 0), 0.52, DressDino.CREAM, DinoKit.COATS[(i / 4 + side) % 7], Vector3(6, 0, 6 * (1 if i % 8 else -1)), 11)
						else:
							DinoKit.skull(k, p + Vector3(0, 0.06, 0), 0.42, Vector3(0, [0.0, 180.0, 90.0, -90.0][side], 0))
					else:
						DressDino.rock(k, p + Vector3(0, 0.05, 0), Vector3(0.24, h * 1.05, 0.22), i + side * 7.0, [DressDino.ROCK, DressDino.ROCK2, DressDino.ROCK3][i % 3], i % 3 == 0)
					continue
				if Catalog.land == "spuk":    # Halloweenland: krumme Latten, dazwischen Kürbisse, Kerzen und Leuchtpilze
					if i % 4 == 0:
						SpukKit.pumpkin(k, p + Vector3(0, 0.04, 0), 0.20 + 0.05 * (lvl - 2), SpukKit.ORANGE if i % 8 else SpukKit.GOLD, 1 + (i / 4 + side) % 4 if lvl > 2 else 0, [0.0, 180.0, 90.0, -90.0][side], true, 20)
					elif i % 4 == 2:
						if lvl > 2:
							SpukKit.candle(k, p + Vector3(0, 0.05, 0), 0.34 + 0.12 * (i / 4 % 2), 0.075, [SpukKit.CREAM, SpukKit.LILAC][i / 4 % 2])
						else:
							SpukKit.shroom(k, p + Vector3(0, 0.04, 0), 0.42, [SpukKit.TEAL, SpukKit.PINK, SpukKit.SLIME][i / 4 % 3], sin(i * 2.0) * 10.0)
					else:
						k.paint(DressSpuk.WOOD if i % 3 else DressSpuk.WOOD3, 0.1).push(p + Vector3(0, h * 0.75, 0), Vector3(sin(i * 1.7) * 5.0, 0, sin(i * 2.3) * 7.0)).rbox(Vector3(0.24, h * 1.6, 0.07) if side < 2 else Vector3(0.07, h * 1.6, 0.24), 0.025, 1).pop()
					continue
				if Catalog.land == "xmas":    # Weihnachtsland: kleine Zuckerstangen, dazwischen Geschenke, Tännchen und Gummitropfen
					if i % 4 == 0:
						if lvl > 2:
							XmasKit.gift(k, p + Vector3(0, 0.04, 0), Vector3(0.34, 0.30 + 0.08 * (i / 4 % 2), 0.34), XmasKit.COATS[(i / 4 + side) % 5], XmasKit.ICING if (i / 4 + side) % 5 == 2 else XmasKit.GOLD, i * 21.0)
						else:
							XmasKit.gumdrop(k, p + Vector3(0, 0.04, 0), 0.19, XmasKit.COATS[(i / 4 + side) % 5], 10)
					elif i % 4 == 2:
						SpukKit.fine = 0.5
						XmasKit.tree(k, p + Vector3(0, 0.03, 0), 0.62 + 0.20 * (lvl - 2), lvl - 1 if lvl < 3 else 2, float(i))
						SpukKit.fine = 1.0
					else:
						XmasKit.striped(k, [p + Vector3(0, 0.03, 0), p + Vector3(0, h * 0.8, 0), p + Vector3(0, h * 1.6, 0)], 0.055, XmasKit.RED if i % 8 < 4 else XmasKit.GREEN, XmasKit.ICING, 5, 7)
						k.paint(XmasKit.GOLD, 0.7).push(p + Vector3(0, h * 1.6 + 0.05, 0)).ball(0.075, 7).pop()
					continue
				if Catalog.land == "jungle":  # Dschungel: Bambushecke, dazwischen Blattbüschel und Blüten
					if i % 3 == 0:
						for q in 5:
							DressJungle.leaf(k, p + Vector3(0, 0.03, 0), Vector3(-48 - 9 * (q % 2), q * 72 + i * 31, 0), 0.42 + 0.10 * (lvl - 2), 0.11, DressJungle.LEAFY.lightened(0.07 * (q % 3)), 0.4, false)
						DressJungle.flower(k, p + Vector3(0, h * 1.25, 0), 0.13, cs[(i / 3) % 5] if i % 2 else DressJungle.BLOOM)
					else:
						for q in 2:
							var o := Vector3(q * 0.17 - 0.085, 0, 0) if side < 2 else Vector3(0, 0, q * 0.17 - 0.085)
							k.paint([DressJungle.BAMB, DressJungle.BAMB2][q], 0.35).push(p + o).cyl(0.062, h * 1.5 + 0.06 * ((i + q) % 3), 0.012, 6).pop()
					continue
				if dry:                       # Wüste: Lehmmäuerchen, darauf abwechselnd Kaktus, Blüte und Kachel
					if i % 2 == 0:
						k.paint(Color("6da564").lightened(0.10 * r), 0.1).push(p + Vector3(0, 0.30 + h * 0.6, 0)).sph(Vector3(0.17, h * 0.85, 0.17), 7, 5).pop()
						k.paint(cs[(i / 2) % 5], 0.2).push(p + Vector3(0, 0.34 + h * 1.45, 0)).sph(Vector3(0.09, 0.06, 0.09), 6, 4).pop()
					else:
						k.paint([Color("3f9f9c"), Color("b8485a"), Color("4d6fb3")][(i / 2) % 3], 0.3).push(p + Vector3(0, 0.37, 0), Vector3(0, 45, 0)).rbox(Vector3(0.16, 0.05, 0.16), 0.01, 1).pop()
					continue
				k.paint(F.PINE.lightened(0.10 * r).lerp(Color("9dbb58"), r * 0.4), 0.05).push(p + Vector3(0, h * 0.5, 0)).sph(Vector3(0.27, h, 0.27), 7, 4).pop()
				for j in (2 if lvl == 2 else 4):
					var a := rng.randf() * TAU
					var q := p + Vector3(cos(a) * 0.17, h * 1.18 + rng.randf() * 0.1, sin(a) * 0.17)
					k.paint(cs[(i / 3 + j) % 5], 0.15).push(q).sph(Vector3(0.08, 0.055, 0.08), 5, 3).pop()
			if dry:
				var run: Array = [[Vector3(-hw, 0, hd), Vector3(-gap, 0, hd)], [Vector3(gap, 0, hd), Vector3(hw, 0, hd)]] if side == 0 else [[Vector3(-hw, 0, -hd), Vector3(hw, 0, -hd)]] if side == 1 else [[Vector3(hw * (1.0 if side == 2 else -1.0), 0, -hd), Vector3(hw * (1.0 if side == 2 else -1.0), 0, hd)]]
				for e: Array in run:
					var mid: Vector3 = (e[0] + e[1]) * 0.5
					var ln: float = (e[0] as Vector3).distance_to(e[1])
					k.paint(Color("dba873"), 0.08).push(mid + Vector3(0, 0.16, 0)).rbox(Vector3(ln, 0.34, 0.34) if side < 2 else Vector3(0.34, 0.34, ln), 0.06, 1).pop()
				continue
			if Catalog.land in ["snow", "jungle", "cloud", "deep", "dino", "spuk", "xmas"]:
				continue
			# Randsteine
			var st := int(len_ / 0.55)
			for i in st:
				var t := -len_ * 0.5 + (i + 0.5) * len_ / st
				if side == 0 and absf(t) < gap:
					continue
				var o := 0.20
				var p: Vector3 = [Vector3(t, 0.06, hd - o), Vector3(t, 0.06, -hd + o), Vector3(hw - o, 0.06, t), Vector3(-hw + o, 0.06, t)][side]
				k.paint(Color("d9cbb4").darkened(0.05 * (i % 3)), 0.1).push(p).rbox(Vector3(len_ / st - 0.03, 0.17, 0.13) if side < 2 else Vector3(0.13, 0.17, len_ / st - 0.03), 0.045, 1).pop()
		var hh := 2.3 if lvl == 2 else 2.9
		var c := [Vector3(-hw, 0, hd), Vector3(-hw, 0, -hd), Vector3(hw, 0, -hd), Vector3(hw, 0, hd)]
		for i in 4:
			_post(k, c[i], hh)
			if i < 3 and (i == 1 or not open):
				_garland(k, c[i] + Vector3(0, hh - 0.12, 0), c[i + 1] + Vector3(0, hh - 0.12, 0), 0.55))


static func _post(k: MeshKit, p: Vector3, h: float) -> void:
	k.push(p)
	k.paint(ModelsFilm.CREAM, 0.25).lathe([Vector2(0.17, 0), Vector2(0.17, 0.12), Vector2(0.09, 0.2), Vector2(0.065, 0.3), Vector2(0.055, h - 0.42), Vector2(0.11, h - 0.36), Vector2(0, h - 0.34)], 10)
	k.paint(ModelsFilm.GLOW, 0.6, 1.7).push(Vector3(0, h - 0.17, 0)).ball(0.17, 12).pop()
	k.paint(ModelsFilm.GOLD, 0.8).push(Vector3(0, h - 0.02, 0)).lathe([Vector2(0.13, 0), Vector2(0.06, 0.06), Vector2(0.03, 0.1), Vector2(0, 0.2)], 10).pop()
	k.pop()


static func _garland(k: MeshKit, a: Vector3, b: Vector3, sag: float) -> void:
	var n := maxi(5, int(a.distance_to(b) / 0.42))
	var pts := []
	for i in n + 1:
		var t := float(i) / n
		pts.push_back(a.lerp(b, t) - Vector3(0, sin(t * PI) * sag, 0))
	k.paint(Color("7a5b46"), 0.1).tube(pts, 0.012, 4, false)
	for i in range(1, n):
		k.paint(ModelsFilm.GLOW, 0.6, 1.6).push(pts[i] - Vector3(0, 0.06, 0)).sph(Vector3(0.05, 0.065, 0.05), 5, 3).pop()


static func _pot(k: MeshKit, p: Vector3, s: float, tall: bool) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * s)
	k.paint(Color("cf9560") if Catalog.land == "desert" else ModelsFilm.CREAM, 0.2).lathe([Vector2(0, 0), Vector2(0.13, 0), Vector2(0.19, 0.24), Vector2(0.21, 0.24), Vector2(0.21, 0.30), Vector2(0.17, 0.30), Vector2(0, 0.27)], 12)
	if Catalog.land == "deep":                    # Koralle und Leuchtperle statt Buchsbaum
		DressDeep.coral(k, Vector3(0, 0.27, 0), 0.85 if tall else 0.55, DressDeep.PINK if tall else DressDeep.CORAL, 2.0, 4)
		DressDeep.pearl(k, Vector3(0.10, 0.34, 0.12), 0.07, DressDeep.PEARL, 0.8)
		k.pop()
		return
	if Catalog.land == "dino":                    # Farn und Ei
		DressDino.fern(k, Vector3(0, 0.27, 0), 0.62 if tall else 0.42, DressDino.FERN, 8)
		DinoKit.egg(k, Vector3(0, 0.24, 0), 0.52 if tall else 0.34, DressDino.CREAM, DinoKit.RUST, Vector3.ZERO, 11)
		k.pop()
		return
	if Catalog.land == "spuk":                    # Kürbis und Lutscher
		SpukKit.pumpkin(k, Vector3(0, 0.26, 0), 0.20, SpukKit.ORANGE, 1, 0.0, true, 20)
		if tall:
			SpukKit.lolly(k, Vector3(0.10, 0.27, -0.10), 0.62, 0.17, SpukKit.PLUM, SpukKit.CREAM, Vector3(0, 0, -8))
		k.pop()
		return
	if Catalog.land == "xmas":                    # Tännchen mit Kugeln
		SpukKit.fine = 0.5
		XmasKit.tree(k, Vector3(0, 0.22, 0), 1.05 if tall else 0.62, 2, 1.0)
		SpukKit.fine = 1.0
		k.pop()
		return
	k.paint(ModelsFilm.PINE, 0.05).push(Vector3(0, 0.44, 0)).sph(Vector3(0.21, 0.2, 0.21), 9, 6).pop()
	if tall:
		k.paint(ModelsFilm.TIMBER, 0.1).rod(Vector3(0, 0.5, 0), Vector3(0, 0.86, 0), 0.03, 5)
		k.paint(ModelsFilm.PINE.lightened(0.08), 0.05).push(Vector3(0, 0.98, 0)).ball(0.2, 9).pop()
	for i in 9:
		var a := i * 2.4
		var y := 0.98 if tall and i % 2 else 0.44
		k.paint([ModelsFilm.ROSE, ModelsFilm.CREAM, ModelsFilm.HONEY][i % 3], 0.15).push(Vector3(cos(a) * 0.19, y + (i % 3) * 0.05, sin(a) * 0.19)).ball(0.05, 6).pop()
	k.pop()


## Eingangsbogen mit geschnitztem Schild.
static func arch(lvl: int) -> Mesh:
	return _shared("arch%d" % lvl, func(k: MeshKit) -> void:
		var F := ModelsFilm
		var hw := 1.55
		var y := 2.35 if lvl == 2 else 2.6
		for s: float in [-1.0, 1.0]:
			k.paint(F.CREAM, 0.25).push(Vector3(s * hw, 0, 0)).lathe([Vector2(0.22, 0), Vector2(0.22, 0.16), Vector2(0.13, 0.26), Vector2(0.11, y - 0.12), Vector2(0.17, y), Vector2(0, y)], 12).pop()
			k.paint(F.GOLD, 0.8).push(Vector3(s * hw, y + 0.12, 0)).ball(0.13 if lvl == 2 else 0.17, 12).pop()
			if Catalog.land == "deep":            # Muscheln und Perlen statt Efeu
				for i in 7:
					var a := i * 2.4
					var p := Vector3(s * hw + cos(a) * 0.13, 0.42 + i * 0.26, sin(a) * 0.13)
					if i % 2:
						DressDeep.pearl(k, p, 0.085, DressDeep.PEARL, 0.7)
					else:
						DressDeep.starfish(k, p, 0.17, DressDeep.REEF[i % 6], Vector3(0, rad_to_deg(PI * 0.5 - a), 12))
				continue
			if Catalog.land == "dino":            # Farnbüschel und Knochen
				for i in 4:
					var yaw := i * 95.0
					DinoKit.bone(k, Vector3(s * hw, 0.52 + i * 0.44, 0) - Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(0.20, 0.03, 0), Vector3(s * hw, 0.52 + i * 0.44, 0) + Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3(0.20, 0.03, 0), 0.045)
				DressDino.fern(k, Vector3(s * hw, y + 0.05, 0), 0.40, DressDino.FERN, 7)
				DressDino.fern(k, Vector3(s * hw, 0.10, 0), 0.40, DressDino.FERN2, 7)
				continue
			if Catalog.land == "spuk":            # Kürbisse und Süßes am Pfosten
				for i in 6:
					var a := i * 2.4
					var p := Vector3(s * hw + cos(a) * 0.15, 0.40 + i * 0.30, sin(a) * 0.15)
					if i % 2:
						SpukKit.candy(k, p, 0.075, SpukKit.COATS[i % 7], Vector3(0, -rad_to_deg(a), 20))
					else:
						SpukKit.pumpkin(k, p - Vector3(0, 0.08, 0), 0.115, SpukKit.ORANGE, 1, 90.0 - rad_to_deg(a), true, 20)
				continue
			if Catalog.land == "xmas":            # Tannengrün mit Kugeln am Pfosten
				for i in 9:
					var a := i * 2.4
					XmasKit.ell(k, Vector3(s * hw + cos(a) * 0.12, 0.35 + i * 0.21, sin(a) * 0.12), Vector3(0.13, 0.10, 0.13), [XmasKit.PINE, XmasKit.PINE2][i % 2], Vector3.ZERO, 7, 0.1)
					XmasKit.bauble(k, Vector3(s * hw + cos(a + 1.0) * 0.20, 0.42 + i * 0.21, sin(a + 1.0) * 0.20), 0.055, XmasKit.COATS[i % 5], 7)
				continue
			for i in 9:
				var a := i * 2.4
				k.paint(F.PINE.lightened(0.05 * (i % 3)), 0.05).push(Vector3(s * hw + cos(a) * 0.12, 0.35 + i * 0.2, sin(a) * 0.12)).ball(0.10, 6).pop()
				if i % 2:
					k.paint([F.ROSE, F.CREAM][(i / 2) % 2], 0.15).push(Vector3(s * hw + cos(a) * 0.2, 0.38 + i * 0.2, sin(a) * 0.2)).ball(0.05, 6).pop()
		var pts := []
		for i in 13:
			var t := i / 12.0
			pts.push_back(Vector3(lerpf(-hw, hw, t), y + sin(t * PI) * 0.62, 0))
		k.paint(F.CREAM, 0.25).tube(pts, 0.085, 8)
		for i in 13:
			k.paint(F.GLOW, 0.6, 1.6).push(pts[i] + Vector3(0, 0.13, 0)).ball(0.065, 7).pop()
		var cy := 3.08 if lvl == 2 else 3.34
		var sx := 0.98 if lvl == 2 else 1.28
		var sy := 0.40 if lvl == 2 else 0.50
		k.push(Vector3(0, cy, 0), Vector3(90, 0, 0))
		k.push(Vector3(0, -0.09, 0), Vector3.ZERO, Vector3(sx, 1, sy)).paint(F.GOLD, 0.8).cyl(1.0, 0.18, 0.05, 36).pop()
		k.push(Vector3(0, -0.105, 0), Vector3.ZERO, Vector3(sx - 0.09, 1, sy - 0.09)).paint(F.DUSK if lvl == 2 else F.BERRY, 0.3).cyl(1.0, 0.21, 0.03, 36).pop()
		k.pop()
		if lvl == 3:
			for i in 5:
				var u := i - 2.0
				k.paint(F.GOLD, 0.85).push(Vector3(u * 0.26, cy + sy + 0.10 - absf(u) * 0.05, 0), Vector3(0, 0, -u * 16)).lathe([Vector2(0.10, 0), Vector2(0.06, 0.16), Vector2(0, 0.34 - absf(u) * 0.05)], 8).pop()
				k.paint(F.GLOW, 0.6, 1.5).push(Vector3(u * 0.32, cy + sy + 0.44 - absf(u) * 0.11, 0)).ball(0.055, 7).pop())


static func star() -> Mesh:
	return _shared("star", func(k: MeshKit) -> void:
		k.paint(SILVER, 1.0, 0.4).prism(MeshKit.star(5, 0.5, 0.24), 0.2))


## Hubsäule unter gehobenen Teilen.
static func column() -> Mesh:
	return _shared("col", func(k: MeshKit) -> void:
		for i in 6:
			k.paint(ModelsFilm.CREAM if i % 2 == 0 else ModelsFilm.GOLD, 0.5).push(Vector3(0, i / 6.0, 0)).cyl(0.42, 1.0 / 6.0 + 0.002, 0.001, 16).pop())


## Zierleisten mit Lämpchen (Super), dazu Wimpel (Mega). hw = halbe Breite des Wagens.
static func pods(hw: float, lvl: int) -> Mesh:
	hw = snappedf(hw, 0.05)
	return _shared("pod%.2f_%d" % [hw, lvl], func(k: MeshKit) -> void:
		var F := ModelsFilm
		for s: float in [-1.0, 1.0]:
			k.paint(F.GOLD, 0.8).tube([Vector3(s * (hw + 0.03), -0.02, 0.42), Vector3(s * (hw + 0.10), 0.03, 0.0), Vector3(s * (hw + 0.03), 0.10, -0.42)], 0.03, 5)
			for i in 3:
				k.paint(F.GLOW, 0.6, 1.6).push(Vector3(s * (hw + 0.11), 0.04 + (1 - i) * -0.03, 0.26 - i * 0.26)).sph(Vector3.ONE * 0.055, 6, 4).pop()
			if lvl == 3:
				k.paint(F.CREAM, 0.3).rod(Vector3(s * hw, 0.1, -0.42), Vector3(s * (hw + 0.04), 1.05, -0.5), 0.02, 5)
				k.paint([F.ROSE, F.HONEY][int(s > 0)], 0.15).push(Vector3(s * (hw + 0.04), 0.92, -0.5), Vector3(0, 90, 0)).prism(PackedVector2Array([Vector2(0, 0.12), Vector2(0.42, 0.0), Vector2(0, -0.12)]), 0.02).pop()
				k.paint(F.GOLD, 0.8).push(Vector3(s * (hw + 0.04), 1.08, -0.5)).ball(0.05, 6).pop())
