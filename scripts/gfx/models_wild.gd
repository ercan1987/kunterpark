class_name ModelsWild
extends RefCounted
## Landschaft der Länder: was von selbst auf dem Gelände wächst, liegt und ringsum aufragt (scripts/world/wilds.gd).
## Namen: wild_<land>_<sache>. Gebacken wie alles andere, im Paket des Landes.

const F := preload("res://scripts/gfx/models_film.gd")


static func add(o: Dictionary) -> void:
	ModelsWildJungle.add(o)
	ModelsWildSnow.add(o)
	ModelsWildDesert.add(o)
	ModelsWildCloud.add(o)
	ModelsWildDeep.add(o)
	ModelsWildDino.add(o)
	ModelsWildSpuk.add(o)
	ModelsWildXmas.add(o)
	ModelsWildDeco.add(o)
	for n: String in o:                        # Felswände reichen tief in den Boden, auch wo die Insel zum Wasser abfällt
		if n.begins_with("wild_") and n.ends_with("_cliff"):
			var k: MeshKit = o[n]
			for i in k.v.size():
				if k.v[i].y < 0.03:
					k.v[i].y = minf(k.v[i].y, -3.0)


# --- Werkzeug ------------------------------------------------------------------------------------------------------

static func ns(x: float, y: float) -> float:         ## weiches Rauschen 0..1
	var h := func(a: float, b: float) -> float: return fposmod(sin(a * 127.1 + b * 311.7) * 43758.5453, 1.0)
	var i := Vector2(floorf(x), floorf(y))
	var f := Vector2(x - i.x, y - i.y)
	f = f * f * (Vector2(3, 3) - 2.0 * f)
	return lerpf(lerpf(h.call(i.x, i.y), h.call(i.x + 1, i.y), f.x), lerpf(h.call(i.x, i.y + 1), h.call(i.x + 1, i.y + 1), f.x), f.y)


static func fbm(x: float, y: float) -> float:
	return ns(x, y) * 0.55 + ns(x * 2.1 + 5.0, y * 2.1) * 0.30 + ns(x * 4.3, y * 4.3 + 9.0) * 0.15


## Beliebige Fläche: at(u, v) gibt den Punkt, dye(u, v, p, n) die Farbe. u, v von 0 bis 1. fall: UV für den Wasserfall
static func sheet(k: MeshKit, nu: int, nv: int, at: Callable, dye: Callable, flip := false, fall := false, gloss := 0.08) -> void:
	var first := k.v.size()
	for j in nv + 1:
		for i in nu + 1:
			var u := float(i) / nu
			var w := float(j) / nv
			var p: Vector3 = at.call(u, w)
			var du: Vector3 = (at.call(u + 0.5 / nu, w) as Vector3) - (at.call(u - 0.5 / nu, w) as Vector3)
			var dw: Vector3 = (at.call(u, w + 0.5 / nv) as Vector3) - (at.call(u, w - 0.5 / nv) as Vector3)
			var n := dw.cross(du)
			n = n.normalized() if n.length() > 0.00001 else Vector3.ZERO
			if flip:
				n = -n
			if n == Vector3.ZERO:
				n = Vector3.UP
			k.paint(dye.call(u, w, p, n), gloss)
			if fall:
				k.gloss = u
				k.glow = w
			k._vert(p, n)
	k._grid(first, nu + 1, nv + 1)


## Hügel, Düne, Wehe oder Berg über einem runden Grundriss: high(x, z) gibt die Höhe
static func hill(k: MeshKit, r: Vector2, rings: int, segs: int, high: Callable, dye: Callable, gloss := 0.05) -> void:
	sheet(k, segs, rings, func(u: float, w: float) -> Vector3:
		var a := u * TAU
		var q := pow(clampf(w, 0.0, 1.05), 0.85)
		var x := cos(a) * r.x * q
		var z := sin(a) * r.y * q
		return Vector3(x, high.call(x, z), z), dye, true, false, gloss)


## Ein Blatt: Mittelrippe von p aus in Richtung yaw, steigt um rise und hängt dann. saw: gefiedert wie eine Palme
static func leaf(k: MeshKit, p: Vector3, yaw: float, length: float, width: float, rise: float, droop: float, low: Color, high: Color, segs := 5, saw := 0.0, fold := 0.28) -> void:
	var d := Vector3(cos(yaw), 0, sin(yaw))
	var s := Vector3(-d.z, 0, d.x)
	var first := k.v.size()
	for i in segs + 1:
		var t := float(i) / segs
		var c := p + d * length * (t - 0.12 * t * t * signf(droop)) + Vector3.UP * (rise * sin(t * PI * 0.62) - droop * t * t * t)
		var w := width * pow(sin(clampf(t * 0.94 + 0.06, 0.0, 1.0) * PI), 0.62) * (1.0 - saw * float(i % 2))
		if i == segs:
			w = 0.01
		var col := low.lerp(high, 0.15 + 0.85 * t)
		for e: float in [-1.0, 0.0, 1.0]:
			k.paint(col.lightened(0.10) if e == 0.0 else col.darkened(0.06 * float(i % 2) * signf(saw)), 0.22)
			k.col.a = lerpf(0.55, 1.0, clampf(t * 1.6, 0.0, 1.0))
			k._vert(c + s * w * e + Vector3.UP * (-fold * w if e != 0.0 else 0.0), (Vector3.UP * 1.0 + s * e * 0.45 + d * (t - 0.4) * 0.5).normalized())
	k._grid(first, 3, segs + 1)


static func rockball(k: MeshKit, p: Vector3, r: Vector3, c: Color, seed_: float, segs := 9, moss := Color(0, 0, 0, 0)) -> void:
	k.push(p, Vector3(0, seed_ * 57.0, 0))
	var first := k.v.size()
	var rings := maxi(5, segs * 2 / 3)
	for y in rings + 1:
		var a := PI * y / rings
		for x in segs + 1:
			var b := TAU * (x % segs) / segs
			var d := Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b))
			var q := d * r * (0.80 + 0.36 * ns(d.x * 2.1 + seed_ * 3.0 + d.y, d.z * 2.1 + seed_ - d.y))
			k.paint(c.lerp(moss, clampf(d.y * 1.4 - 0.1, 0.0, 0.9)) if moss.a > 0.0 else c.lightened(0.10 * d.y), 0.08)
			k._vert(q, (d / r).normalized())
	k._grid(first, segs + 1, rings + 1)
	k.pop()
