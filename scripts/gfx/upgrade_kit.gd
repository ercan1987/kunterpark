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
		_cache[key] = k.commit()
	return _cache[key]


## Rahmen um die ganze Grundfläche.
static func frame(w: float, d: float, lvl: int, small: bool) -> Mesh:
	return _shared("f%d_%d_%d_%s" % [w, d, lvl, small], func(k: MeshKit) -> void:
		var hw := w - 0.1
		var hd := d - 0.1
		var n := 0
		var bar := 0.16 if lvl == 2 else 0.26
		for side in 4:
			var len_ := (hw if side < 2 else hd) * 2.0
			var cnt := int(len_ / 0.8)
			for i in cnt:
				var t := -len_ * 0.5 + (i + 0.5) * len_ / cnt
				if side == 0 and absf(t) < 1.25:
					continue
				var p: Vector3 = [Vector3(t, 0, hd), Vector3(t, 0, -hd), Vector3(hw, 0, t), Vector3(-hw, 0, t)][side]
				k.paint(Color.WHITE, 0.6, 2.0 + fposmod(n * 0.09, 1.0)).push(p + Vector3.UP * bar * 0.5)
				k.rbox(Vector3(len_ / cnt - 0.06, bar, bar) if side < 2 else Vector3(bar, bar, len_ / cnt - 0.06), 0.05, 1).pop()
				n += 1
		var h := (1.7 if small else 3.4) if lvl == 2 else (2.6 if small else 6.2)
		var r := 0.09 if small else 0.2
		for sx: float in [-1.0, 1.0]:
			for sz: float in ([-1.0] if small else [-1.0, 1.0]):
				k.push(Vector3(sx * (hw - r), 0, sz * (hd - r)))
				_tower(k, h * (1.0 if sz < 0.0 else 0.62), r * (1.0 if lvl == 2 else 1.4), lvl)
				k.pop())


# --- Neuer Look ------------------------------------------------------------------------

## Blumenbeet rundherum und schlanke Laternen mit Lichterkette. Vorne bleibt der Eingang frei.
static func garden(w: float, d: float, lvl: int, small: bool) -> Mesh:
	return _shared("g%d_%d_%d_%s" % [w, d, lvl, small], func(k: MeshKit) -> void:
		var F := ModelsFilm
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
		for side in 4:
			var len_ := (hw if side < 2 else hd) * 2.0
			var cnt := int(len_ / 0.42)
			for i in cnt:
				var t := -len_ * 0.5 + (i + 0.5) * len_ / cnt
				if side == 0 and absf(t) < gap:
					continue
				var p: Vector3 = [Vector3(t, 0, hd), Vector3(t, 0, -hd), Vector3(hw, 0, t), Vector3(-hw, 0, t)][side]
				var r := rng.randf()
				var h := 0.20 + r * 0.10 + 0.08 * (lvl - 2)
				k.paint(F.PINE.lightened(0.10 * r).lerp(Color("9dbb58"), r * 0.4), 0.05).push(p + Vector3(0, h * 0.5, 0)).sph(Vector3(0.27, h, 0.27), 7, 4).pop()
				for j in (2 if lvl == 2 else 4):
					var a := rng.randf() * TAU
					var q := p + Vector3(cos(a) * 0.17, h * 1.18 + rng.randf() * 0.1, sin(a) * 0.17)
					k.paint(cs[(i / 3 + j) % 5], 0.15).push(q).sph(Vector3(0.08, 0.055, 0.08), 5, 3).pop()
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
			if i < 3:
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
	k.paint(ModelsFilm.CREAM, 0.2).lathe([Vector2(0, 0), Vector2(0.13, 0), Vector2(0.19, 0.24), Vector2(0.21, 0.24), Vector2(0.21, 0.30), Vector2(0.17, 0.30), Vector2(0, 0.27)], 12)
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


static func _tower(k: MeshKit, h: float, r: float, lvl: int) -> void:
	k.paint(SILVER, 0.9).cyl(r * 1.7, 0.18, 0.04, 14)
	k.lathe([Vector2(r, 0.1), Vector2(r, h)], 10)
	var rings := 3 if lvl == 2 else 7
	for i in rings:
		k.paint(Color.WHITE, 0.6, 2.0 + float(i) / rings).push(Vector3(0, h * (i + 0.6) / rings, 0)).torus(r * 1.12, r * 0.36, 11, 5).pop()
	if lvl == 2:
		k.paint(Color.WHITE, 0.6, 2.2).push(Vector3(0, h + r * 1.6, 0)).ball(r * 1.9, 14).pop()
		return
	# Mega: Krone mit Stern
	k.push(Vector3(0, h, 0))
	crown(k, r * 2.4)
	k.pop()


static func crown(k: MeshKit, r: float) -> void:
	k.paint(SILVER, 1.0).lathe([Vector2(r * 0.75, 0), Vector2(r, r * 0.7), Vector2(r * 0.9, r * 0.7), Vector2(r * 0.65, 0.02)], 12)
	for i in 6:
		var a := TAU * i / 6.0
		k.paint(SILVER, 1.0).push(Vector3(sin(a) * r * 0.95, r * 0.6, cos(a) * r * 0.95)).lathe([Vector2(r * 0.28, 0), Vector2(0, r * 0.8)], 6).pop()
		k.paint(Color.WHITE, 0.6, 2.0 + i / 6.0).push(Vector3(sin(a) * r * 0.95, r * 1.45, cos(a) * r * 0.95)).ball(r * 0.17, 6).pop()


static func sign_board(lvl: int) -> Mesh:
	return _shared("sign%d" % lvl, func(k: MeshKit) -> void:
		var s := Vector2(2.7, 0.8) if lvl == 2 else Vector2(3.7, 1.15)
		k.paint(Color("7b3ff2") if lvl == 2 else Color("e0245e"), 0.8).rbox(Vector3(s.x, s.y, 0.2), 0.1)
		var n := 14 if lvl == 2 else 22
		for i in n:
			var u := float(i) / n * 2.0 * (s.x + s.y)
			var p: Vector2
			if u < s.x: p = Vector2(u - s.x * 0.5, s.y * 0.5)
			elif u < s.x + s.y: p = Vector2(s.x * 0.5, s.y * 0.5 - (u - s.x))
			elif u < 2.0 * s.x + s.y: p = Vector2(s.x * 0.5 - (u - s.x - s.y), -s.y * 0.5)
			else: p = Vector2(-s.x * 0.5, -s.y * 0.5 + (u - 2.0 * s.x - s.y))
			k.paint(Color.WHITE, 0.6, 2.0 + float(i) / n).push(Vector3(p.x, p.y, 0.08)).ball(0.13, 6).pop()
		if lvl == 3:
			k.push(Vector3(0, s.y * 0.5, 0))
			crown(k, 0.55)
			k.pop())


static func star() -> Mesh:
	return _shared("star", func(k: MeshKit) -> void:
		k.paint(SILVER, 1.0, 0.4).prism(MeshKit.star(5, 0.5, 0.24), 0.2))


static func column() -> Mesh:
	if Look.film:
		return _shared("fcol", func(k: MeshKit) -> void:
			for i in 6:
				k.paint(ModelsFilm.CREAM if i % 2 == 0 else ModelsFilm.GOLD, 0.5).push(Vector3(0, i / 6.0, 0)).cyl(0.42, 1.0 / 6.0 + 0.002, 0.001, 16).pop())
	return _shared("col", func(k: MeshKit) -> void:
		for i in 6:
			k.paint(SILVER if i % 2 == 0 else Color.WHITE, 0.9, 0.0 if i % 2 == 0 else 2.0 + i * 0.1).push(Vector3(0, i / 6.0, 0)).cyl(0.42, 1.0 / 6.0 + 0.002, 0.001, 16).pop())


static func beam() -> Mesh:
	return _shared("beam", func(k: MeshKit) -> void:
		var n := 14
		for j in 2:
			for i in n + 1:
				var a := TAU * i / n
				k.paint(Color.WHITE, 0.0, 1.0 - j)
				k._vert(Vector3(sin(a), 0, cos(a)) * (0.12 if j == 0 else 1.7) + Vector3.UP * j * 15.0, Vector3(sin(a), 0, cos(a)))
		k._grid(0, n + 1, 2))


## Flügel (Super) oder Raketen (Mega) links und rechts am Wagen. hw = halbe Breite.
static func pods(hw: float, lvl: int) -> Mesh:
	hw = snappedf(hw, 0.05)
	return _shared("pod%.2f_%d" % [hw, lvl], func(k: MeshKit) -> void:
		for s: float in [-1.0, 1.0]:
			if lvl == 2:
				for i in 3:
					k.paint(SILVER, 1.0).push(Vector3(s * (hw + 0.26 + i * 0.03), 0.12 + i * 0.16, -0.1 - i * 0.16), Vector3(0, s * -28, s * (12 + i * 16))).sph(Vector3(0.36 - i * 0.05, 0.035, 0.13), 10, 5).pop()
				k.paint(Color.WHITE, 0.6, 2.0 + (0.5 if s > 0 else 0.0)).push(Vector3(s * (hw + 0.06), 0.14, 0.0)).ball(0.09, 8).pop()
			else:
				k.push(Vector3(s * (hw + 0.17), 0.1, -0.1), Vector3(90, 0, 0))
				k.paint(SILVER, 1.0).push(Vector3(0, -0.42, 0)).lathe([Vector2(0.1, -0.06), Vector2(0.16, 0.05), Vector2(0.17, 0.5), Vector2(0.1, 0.75), Vector2(0, 0.88)], 14).pop()
				k.paint(Color("e0245e"), 0.8).push(Vector3(0, 0.12, 0)).torus(0.165, 0.035, 14, 6).pop()
				k.pop()
				k.paint(Color("e0245e"), 0.8).push(Vector3(s * (hw + 0.42), 0.1, -0.38), Vector3(0, s * -30, 0)).rbox(Vector3(0.34, 0.05, 0.22), 0.02, 1).pop()
				k.push(Vector3(s * (hw + 0.17), 0.36, -0.42), Vector3(-30, 0, 0)).rbox(Vector3(0.05, 0.3, 0.2), 0.02, 1).pop())
