class_name Showplace
extends RefCounted
## Die großen Schaustücke rund um den Park: wo sie stehen und welche ebenen Mulden das Gelände dafür bekommt.
## Alles hängt nur vom Land und der Inselgröße ab. Island.height() rechnet damit, die gebackenen Inseln (tools/bake.gd -- insel) also auch.

## Schaustücke: [Modell, x-Seite (-1 links, 0 hinten, 1 rechts), Lage entlang der Seite 0..1, Abstand zum Zaun, Drehung in Grad, Größe]
const SHOW := {
	"jungle": [["cliff", 0, 0.5, 25.0, 0.0, 1.0], ["head", -1, 0.30, 5.5, 90.0, 1.35], ["ruin", 1, 0.42, 5.0, -90.0, 1.25], ["head", 1, 0.86, 6.5, -70.0, 1.0], ["ruin", -1, 0.78, 6.0, 80.0, 1.1], ["ruin", 0, 0.13, 6.0, 10.0, 1.2]],
	"desert": [["cliff", 0, 0.5, 26.0, 0.0, 1.0], ["oasis", -1, 0.34, 9.5, 90.0, 1.15], ["sphinx", 1, 0.40, 9.0, -90.0, 0.95], ["ribs", 1, 0.78, 7.0, 20.0, 0.95], ["obelisk", -1, 0.62, 3.6, 0.0, 1.0], ["obelisk", -1, 0.70, 3.6, 0.0, 1.0], ["arch", -1, 0.90, 9.0, 70.0, 1.0], ["camels", -1, 0.48, 4.0, 100.0, 1.0], ["arch", 0, 0.12, 8.0, 15.0, 0.95], ["camels", 1, 0.58, 4.0, -80.0, 0.95]],
	"cloud": [["cliff", 0, 0.5, 26.0, 0.0, 1.0], ["moon", 1, 0.40, 9.0, -60.0, 1.15], ["arch", -1, 0.40, 8.0, 80.0, 1.0], ["arch", 1, 0.80, 8.0, 95.0, 0.8], ["moon", -1, 0.82, 9.0, 40.0, 0.7]],
	"deep": [["cliff", 0, 0.5, 26.0, 0.0, 1.0], ["ship", -1, 0.36, 8.0, 15.0, 1.25], ["arch", 1, 0.42, 8.0, -85.0, 1.25], ["statue", 1, 0.76, 7.0, 0.0, 1.0], ["statue", -1, 0.76, 7.0, 30.0, 0.9], ["clam", -1, 0.60, 3.6, 90.0, 1.4], ["arch", 0, 0.12, 8.0, 20.0, 1.0], ["clam", 1, 0.60, 3.6, -90.0, 1.2]],
	"dino": [["cliff", 0, 0.5, 27.0, 0.0, 1.0], ["bronto", -1, 0.34, 9.0, 100.0, 1.0], ["rex", 1, 0.40, 6.0, -90.0, 1.0], ["family", 1, 0.60, 4.5, -80.0, 1.1], ["ribs", -1, 0.72, 8.5, 12.0, 0.9], ["terrace", 1, 0.80, 8.0, -90.0, 0.95], ["terrace", 0, 0.13, 8.0, 10.0, 1.0], ["bronto", 0, 0.86, 11.0, -30.0, 0.85], ["family", -1, 0.54, 4.5, 90.0, 0.9]],
	"snow": [["cliff", 0, 0.5, 27.0, 0.0, 1.0], ["arch", -1, 0.36, 7.0, 80.0, 1.25], ["igloo", 1, 0.44, 6.5, -80.0, 1.05], ["igloo", 1, 0.58, 8.0, -110.0, 0.8], ["penguins", 1, 0.50, 3.0, -90.0, 0.9], ["bear", -1, 0.62, 4.0, 100.0, 1.0], ["man", -1, 0.80, 3.6, 80.0, 1.3], ["man", 1, 0.88, 4.0, -70.0, 1.1], ["penguins", 0, 0.28, 4.5, 10.0, 0.95], ["bear", 0, 0.74, 5.0, -20.0, 1.1]],
	"spuk": [["cliff", 0, 0.5, 26.0, 0.0, 1.0], ["house", -1, 0.36, 8.0, 85.0, 1.0], ["cat", 1, 0.40, 8.0, -80.0, 0.95], ["jack", 1, 0.70, 8.5, -85.0, 0.95], ["kettle", -1, 0.66, 7.0, 90.0, 0.95], ["ghosts", -1, 0.52, 4.0, 90.0, 1.0], ["ghosts", 1, 0.55, 4.5, -90.0, 1.1], ["house", 0, 0.12, 9.0, 15.0, 0.95], ["jack", 0, 0.88, 9.0, -20.0, 0.8]],
	"xmas": [["cliff", 0, 0.5, 26.0, 0.0, 1.0], ["house", -1, 0.36, 8.0, 85.0, 1.0], ["santa", 1, 0.40, 8.0, -80.0, 1.0], ["pile", 1, 0.70, 8.5, -85.0, 1.0], ["mug", -1, 0.68, 7.5, 80.0, 1.0], ["herd", -1, 0.52, 6.0, 0.0, 1.0], ["guard", 1, 0.55, 4.5, -90.0, 1.0], ["house", 0, 0.12, 9.0, 15.0, 0.9], ["guard", 0, 0.80, 6.0, -10.0, 1.0], ["pile", 0, 0.90, 9.0, -20.0, 0.85]],
}
const STRIP := 27.0                       ## so breit ist das Land zwischen Zaun und Strand mindestens

static var _spots := {}


## Felswand hinten: {n, z, scale}. Sie wächst vor allem in die Breite und reicht nie in den Park.
static func wall(isle: String, land: int) -> Dictionary:
	var g := Island.GROW[land] * 2.0
	var n: String = "wild_%s_%s" % [isle, SHOW[isle][0][0]]
	var s := Vector3(1.0 + g / 75.0, 1.0 + g / 110.0, 1.0 + g / 200.0)
	return {"n": n, "scale": s, "z": -40.0 - g * 2.0 - maxf(SHOW[isle][0][3], float((WildSize.FACE[n] as Array).max()) * s.z + 2.5)}


## Vorderkante der Felswand am Boden bei x
static func face(w: Dictionary, x: float) -> float:
	var f: Array = WildSize.FACE[w.n]
	var i := floori(x / w.scale.x / 4.0) + 20
	return float(f[i]) * w.scale.z + w.z if i >= 0 and i < f.size() and f[i] > -900.0 else -INF


## Alle Schaustücke außer der Felswand: {n, at: Mitte des Kastens, half: halber Kasten, yaw, s, pos}
static func spots(isle: String, land: int) -> Array:
	var key := isle + str(land)
	if _spots.has(key):
		return _spots[key]
	var g := Island.GROW[land] * 2.0
	var half := 40.0 + g
	var back := -40.0 - g * 2.0
	var rock := wall(isle, land) if SHOW.has(isle) else {}
	var sides := {-1: [], 0: [], 1: []}
	for e: Array in SHOW.get(isle, []):
		if e[0] == "cliff":
			continue
		var s: float = e[5]
		var yaw := deg_to_rad(e[4])
		var low: Rect2 = WildSize.T["wild_%s_%s" % [isle, e[0]]][4]
		if not low.has_area():             # schwebt
			low = Rect2(-3, -3, 6, 6)
		var mid := low.get_center() * s
		var hb := low.size * 0.5 * s
		var c := absf(cos(yaw))
		var q := absf(sin(yaw))
		var ext := Vector2(hb.x * c + hb.y * q, hb.x * q + hb.y * c)       # Ausdehnung in x und z
		var out: float = ext.y if e[1] == 0 else ext.x
		var along: float = ext.x if e[1] == 0 else ext.y
		var away := clampf(e[3], out + 1.1, maxf(out + 1.1, STRIP - out))
		var span := Vector2(-half + 2.0, half - 2.0) if e[1] == 0 else Vector2(back + 2.0, 32.0)
		sides[e[1]].push_back({"n": e[0], "s": s, "yaw": yaw, "half": hb, "mid": mid, "away": away, "out": out, "along": along, "span": span, "t": lerpf(span.x + 2.0, span.y - 2.0, e[2])})
	var o := []
	for k: int in sides:
		var l: Array = sides[k]
		l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.t < b.t)
		for n in 30:                       # auf kleinen Inseln auseinanderrücken
			for i in l.size():
				l[i].t = clampf(l[i].t, l[i].span.x + l[i].along, l[i].span.y - l[i].along)
				if i > 0:
					var miss: float = l[i - 1].along + l[i].along + 2.5 - (l[i].t - l[i - 1].t)
					if miss > 0.0:
						l[i - 1].t -= miss * 0.5
						l[i].t += miss * 0.5
		for d: Dictionary in l:
			if k == 0:                     # vor der Felswand bleiben
				for i in 5:
					var room: float = back - face(rock, d.t + d.along * (i - 2) * 0.5) - 0.6
					d.away = maxf(d.out + 0.9, minf(d.away, room - d.out))
			d.at = Vector2(d.t, back - d.away) if k == 0 else Vector2(k * (half + d.away), d.t)
			var off := Vector3(d.mid.x, 0, d.mid.y).rotated(Vector3.UP, d.yaw)
			d.pos = Vector3(d.at.x - off.x, 0, d.at.y - off.z)
			o.push_back(d)
	_spots[key] = o
	return o


## Abstand eines Punktes vom Kasten eines Schaustücks
static func dist(d: Dictionary, x: float, z: float) -> float:
	var v := Vector2(x - d.at.x, z - d.at.y).rotated(d.yaw)
	return (v.abs() - d.half).max(Vector2.ZERO).length()


## Wie viel vom Hügel bleibt hier stehen? 0 in der Mulde, 1 weiter weg
static func hill(isle: String, land: int, x: float, z: float) -> float:
	var k := 1.0
	if SHOW.has(isle):                 # vor der Felswand ist es eben: Becken, Steine und Fuß bleiben zu sehen
		var g := Island.GROW[land] * 2.0
		var back := -40.0 - g * 2.0
		if z < back + 10.0:
			var w := wall(isle, land)
			var r: Rect2 = WildSize.WALL[w.n]
			k = maxf(smoothstep(0.0, 10.0, z - back), smoothstep(-6.0, 8.0, x - r.end.x * w.scale.x if x > 0.0 else r.position.x * w.scale.x - x))
	for d: Dictionary in spots(isle, land):
		if absf(x - d.at.x) < 30.0 and absf(z - d.at.y) < 30.0:
			k = minf(k, smoothstep(0.8, 9.0, dist(d, x, z)))
	return k
