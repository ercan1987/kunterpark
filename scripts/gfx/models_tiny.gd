class_name ModelsTiny
extends RefCounted
## Der Gast von weitem: gut 200 Dreiecke statt 4000, Körper, Haare und Gesicht in einem Stück, dazu der weiche Schatten am Boden.
## Gezeichnet von crowd_far.gdshader. part wie bei den großen Figuren; Farben: 0 Hemd, 1 Haut, 2 Hose, 3 Schuhe und Augen, 7 Haare, 8 lange Haare.
## Maße wie ModelsFolk.IN_GAME: Hüfte 0.283, Schulter 0.531, Hals 0.590, Kopfmitte 0.835, Kopf 0.290 x 0.252 x 0.255.


static func add(o: Dictionary) -> void:
	var k := MeshKit.new()
	k.paint(Color.WHITE, 0.1)
	k.part = Vector2(0, 0)
	k.lathe([Vector2(0.150, 0.262), Vector2(0.176, 0.34), Vector2(0.140, 0.53), Vector2(0.075, 0.60)], 7)
	for s: float in [-1.0, 1.0]:
		k.part = Vector2(1 if s < 0.0 else 2, 2)
		k.tube([Vector3(s * 0.082, 0.30, 0), Vector3(s * 0.088, 0.075, 0.004)], [0.078, 0.066], 5, false)
		k.part = Vector2(1 if s < 0.0 else 2, 3)
		k.push(Vector3(s * 0.090, 0.045, 0.034)).sph(Vector3(0.076, 0.050, 0.112), 5, 2).pop()
		k.part = Vector2(3 if s < 0.0 else 4, 0)
		k.tube([Vector3(s * 0.120, 0.545, 0), Vector3(s * 0.190, 0.445, 0.008)], [0.056, 0.060], 5, false)
		k.part = Vector2(3 if s < 0.0 else 4, 1)
		k.tube([Vector3(s * 0.186, 0.450, 0.008), Vector3(s * 0.230, 0.325, 0.020)], [0.044, 0.046], 5, false)
	k.part = Vector2(5, 1)
	_pillow(k, Vector3(0, 0.835, 0), Vector3(0.290, 0.252, 0.255), 9, 5)
	k.part = Vector2(5, 3)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.132, 0.845, 0.252)).sph(Vector3(0.034, 0.056, 0.016), 5, 2).pop()
	# Haare: Kappe über Oberkopf und Hinterkopf, vorn kürzer
	k.part = Vector2(5, 7)
	_cap(k, Vector3(0, 0.842, -0.012), Vector3(0.312, 0.282, 0.278), 9, 3)
	k.part = Vector2(5, 8)
	k.push(Vector3(0, 0.66, -0.165)).sph(Vector3(0.262, 0.215, 0.125), 6, 4).pop()
	o["guest_tiny"] = k
	k = MeshKit.new()
	k.paint(Color.WHITE)
	k.part = Vector2.ZERO
	var a := k.v.size()
	for i in 10:
		var w := i * TAU / 10.0
		k._vert(Vector3(cos(w) * 0.42, 0.028, sin(w) * 0.42), Vector3.UP)
	k._vert(Vector3(0, 0.028, 0), Vector3.UP)
	for i in 10:
		k.idx.append_array([a + 10, a + i, a + (i + 1) % 10])
	o["guest_blob"] = k


## Weiches Kissen wie der große Kopf.
static func _pillow(k: MeshKit, c: Vector3, r: Vector3, segs: int, rings: int) -> void:
	var a := k.v.size()
	k.push(c).sph(Vector3.ONE, segs, rings).pop()
	for i in range(a, k.v.size()):
		var d := k.v[i] - c
		var q := pow(pow(absf(d.x), 3.0) + pow(absf(d.y), 3.0) + pow(absf(d.z), 3.0), -1.0 / 3.0)
		k.v[i] = c + d * q * r
		k.n[i] = (Vector3(d.x * absf(d.x), d.y * absf(d.y), d.z * absf(d.z)) / r).normalized()


static func _cap(k: MeshKit, c: Vector3, r: Vector3, segs: int, rings: int) -> void:
	var a := k.v.size()
	var first := k.idx.size()
	k.push(c).sph(Vector3.ONE, segs, rings * 2).pop()
	var inside := {}
	for i in range(a, k.v.size()):
		var d := k.v[i] - c
		var q := pow(pow(absf(d.x), 3.0) + pow(absf(d.y), 3.0) + pow(absf(d.z), 3.0), -1.0 / 3.0)
		var p := d * q
		var low := lerpf(-0.62, 0.42, smoothstep(-0.5, 0.75, p.z))        # Haaransatz: hinten tief, über der Stirn hoch
		if p.y < low:
			var f := clampf((low - p.y) * 0.9, 0.0, 1.0)
			if p.y < low - 0.35:
				inside[i] = true
			p = Vector3(p.x, low, p.z) * lerpf(1.0, 0.80, f)
		k.v[i] = c + p * r
		k.n[i] = (Vector3(d.x * absf(d.x), d.y * absf(d.y), d.z * absf(d.z)) / r).normalized()
	for t in range(k.idx.size() - 3, first - 1, -3):          # was im Kopf steckt, sieht niemand
		if inside.has(k.idx[t]) and inside.has(k.idx[t + 1]) and inside.has(k.idx[t + 2]):
			for n in 3:
				k.idx.remove_at(t)
