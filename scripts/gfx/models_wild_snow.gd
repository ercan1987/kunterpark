class_name ModelsWildSnow
extends RefCounted
## Ewiges Eis: Tiefschnee, Wehen, verschneite Riesentannen, Eiskristalle, Gletscherwand mit Eishöhle, zackige Gipfel, Eisberge, Iglus und Pinguine.

const W := preload("res://scripts/gfx/models_wild.gd")
const M := preload("res://scripts/gfx/models.gd")
const S0 := Color("8fb4e4")          ## Schnee im Schatten
const S1 := Color("d3e6fb")
const S2 := Color("ffffff")
const I0 := Color("1f7fd0")          ## tiefes Eis
const I1 := Color("58c2f2")
const I2 := Color("c6f2ff")
const FIR := Color("1f5a56")


static func add(o: Dictionary) -> void:
	var was := MeshKit.recolor
	MeshKit.recolor = false
	for i in 2:
		o["wild_snow_drift%d" % i] = _drift(i)
	o["wild_snow_bump"] = _bump()
	o["wild_snow_berm"] = _berm()
	for i in 2:
		o["wild_snow_fir%d" % i] = _fir(i)
	o["wild_snow_firlow"] = _firlow()
	o["wild_snow_ice"] = _ice(7, 1.5, 3)
	o["wild_snow_icebig"] = _ice(11, 6.5, 8)
	o["wild_snow_rock"] = _rock()
	o["wild_snow_pond"] = _pond()
	o["wild_snow_igloo"] = _igloo()
	o["wild_snow_man"] = _man()
	o["wild_snow_penguins"] = _penguins()
	o["wild_snow_bear"] = _bear()
	o["wild_snow_arch"] = _arch()
	for i in 2:
		o["wild_snow_peak%d" % i] = _peak(i)
	for i in 2:
		o["wild_snow_berg%d" % i] = _berg(i)
	o["wild_snow_cliff"] = _cliff()
	o["wild_snow_fall"] = _fall()
	o["wild_snow_floe"] = _floe()
	MeshKit.recolor = was


static func _snowy(_u: float, _w: float, _p: Vector3, n: Vector3) -> Color:
	var l := clampf(n.dot(Vector3(-0.42, 0.78, -0.46)), 0.0, 1.0)
	return S0.lerp(S1, smoothstep(0.10, 0.62, l)).lerp(S2, smoothstep(0.55, 0.88, l))


## Schneewehe: auf einer Seite sanft, auf der anderen steil mit scharfem Kamm
static func _drift(kind: int) -> MeshKit:
	var k := MeshKit.new()
	var r := [Vector2(1.9, 1.3), Vector2(1.5, 1.5)][kind] as Vector2
	W.hill(k, r, 7, 18, func(x: float, z: float) -> float:
		var a := x / r.x
		var b := z / r.y
		var q := a * a + b * b
		var ridge := b - 0.25 * sin(a * 2.4 + kind)
		var lee := smoothstep(0.62, -0.05, ridge) if ridge > 0.0 else 1.0
		return ([0.92, 0.78][kind] * pow(maxf(0.0, 1.0 - q), 0.8) * (lerpf(0.35, 1.0, smoothstep(-0.95, 0.0, ridge)) * lee + 0.10) + 0.05 * sin(a * 7.0 + b * 4.0) * maxf(0.0, 1.0 - q)) - 0.04, _snowy, 0.12)
	return k


static func _bump() -> MeshKit:                    ## runde Schneekissen, viele davon
	var k := MeshKit.new()
	for e: Array in [[0.0, 0.0, 0.75, 0.42], [0.72, 0.22, 0.52, 0.30], [-0.62, 0.30, 0.50, 0.27], [0.10, -0.62, 0.46, 0.24]]:
		k.push(Vector3(e[0], 0, e[1]))
		W.hill(k, Vector2(e[2], e[2]), 4, 11, func(x: float, z: float) -> float: return float(e[3]) * sqrt(maxf(0.0, 1.0 - (x * x + z * z) / (float(e[2]) * float(e[2])))) - 0.03, _snowy, 0.12)
		k.pop()
	return k


static func _berm() -> MeshKit:                    ## Schneewall am Wegrand, 2 breit entlang x, zum Weg (+z) steil
	var k := MeshKit.new()
	W.sheet(k, 8, 6, func(u: float, w: float) -> Vector3:
		var x := lerpf(-1.12, 1.12, u)
		var h := 0.52 + 0.10 * sin(x * 3.1) + 0.06 * sin(x * 7.0)
		var prof: Vector2 = [Vector2(0.02, -0.02), Vector2(-0.03, 0.55), Vector2(-0.18, 0.95), Vector2(-0.42, 1.0), Vector2(-0.72, 0.75), Vector2(-1.05, 0.35), Vector2(-1.45, -0.02)][clampi(roundi(w * 6.0), 0, 6)]
		if absf(w * 6.0 - roundf(w * 6.0)) > 0.1:
			var a: Vector2 = [Vector2(0.02, -0.02), Vector2(-0.03, 0.55), Vector2(-0.18, 0.95), Vector2(-0.42, 1.0), Vector2(-0.72, 0.75), Vector2(-1.05, 0.35), Vector2(-1.45, -0.02)][clampi(floori(w * 6.0), 0, 6)]
			var b: Vector2 = [Vector2(0.02, -0.02), Vector2(-0.03, 0.55), Vector2(-0.18, 0.95), Vector2(-0.42, 1.0), Vector2(-0.72, 0.75), Vector2(-1.05, 0.35), Vector2(-1.45, -0.02)][clampi(ceili(w * 6.0), 0, 6)]
			prof = (a + b) * 0.5
		return Vector3(x, prof.y * h, prof.x), _snowy, true, false, 0.12)
	return k


static func _fir(kind: int) -> MeshKit:            ## Tanne unter Schneelast, 9 bis 13 hoch
	var k := MeshKit.new()
	var tiers := [6, 5, 3][kind] as int
	var h := [12.5, 9.0, 2.5][kind] as float
	k.paint(Color("5a4038"), 0.05).tube([Vector3(0, -0.3, 0), Vector3(0, h * 0.5, 0)], [0.36 if kind < 2 else 0.14, 0.2 if kind < 2 else 0.09], 7, false)
	var drop := 0.62 if kind < 2 else 0.22
	for i in tiers:
		var t := float(i) / tiers
		var y := h * (0.10 + t * 0.78)
		var r := lerpf([2.9, 2.6, 1.05][kind], [0.75, 0.75, 0.42][kind], pow(t, 0.85))
		var hh := h / tiers * 1.55
		var first := k.v.size()
		var arms := 9 - i
		for ring in 4:                             # Schürze: dunkle Zweigspitzen unten, dicke Schneedecke darüber
			for x in arms * 2 + 1:
				var a := TAU * x / (arms * 2) + i * 0.7
				var tip := 1.0 if x % 2 == 0 else 0.74
				var rr: float = [r * tip, r * tip * 0.80, r * 0.46, 0.03][ring]
				var yy: float = [y - drop * tip, y + drop * 0.16, y + hh * 0.45, y + hh][ring]
				var l := clampf(0.55 - 0.45 * cos(a - 0.8), 0.0, 1.0)
				k.paint(FIR.lightened(0.10 * tip) if ring == 0 else S1.lerp(S2, l) if ring < 3 else S2, 0.10)
				k._vert(Vector3(cos(a) * rr, yy, sin(a) * rr), Vector3(cos(a), 0.35 if ring == 0 else 1.1, sin(a)))
		k._grid(first, arms * 2 + 1, 4)
		first = k.v.size()                         # dunkle Unterseite
		for x in arms * 2 + 1:
			var a := TAU * x / (arms * 2) + i * 0.7
			var tip := 1.0 if x % 2 == 0 else 0.74
			k.paint(FIR.darkened(0.25), 0.05)
			k._vert(Vector3(cos(a) * r * tip, y - drop * tip, sin(a) * r * tip), Vector3(cos(a) * 0.4, -1, sin(a) * 0.4))
			k._vert(Vector3(0, y + 0.25, 0), Vector3.DOWN)
		for x in arms * 2:
			k._tri(first + x * 2, first + x * 2 + 2, first + x * 2 + 1)
		for x in (3 if kind < 2 else 0):           # Schneeklumpen auf den Zweigen
			var a := x * 2.1 + i * 1.3
			k.paint(S2, 0.10).push(Vector3(cos(a) * r * 0.66, y + 0.20, sin(a) * r * 0.66)).sph(Vector3(0.55, 0.30, 0.55) * (0.6 + r * 0.16), 7, 5).pop()
	k.paint(S2, 0.1).push(Vector3(0, h * 0.10 + h * 0.78 * (tiers - 1) / tiers + h / tiers * 1.5, 0)).sph(Vector3(0.22, 0.4, 0.22) * (1.0 if kind < 2 else 0.4), 7, 5).pop()
	return k


static func _firlow() -> MeshKit:                  ## halb eingeschneites Tännchen
	var k := _fir(2)
	W.hill(k, Vector2(1.35, 1.25), 4, 12, func(x: float, z: float) -> float: return 0.42 * maxf(0.0, 1.0 - (x * x + z * z) / 1.7) - 0.03, _snowy, 0.12)
	return k


static func _spike(k: MeshKit, p: Vector3, h: float, r: float, tilt: Vector3, seed_: int) -> void:      ## facettierter Kristall
	k.push(p, tilt)
	var n := 6
	for x in n:
		var pts := []
		for e: Array in [[0.0, 0.0, 1.0], [1.0, 0.0, 1.0], [0.0, 0.72, 1.05], [1.0, 0.72, 1.05]]:
			var a: float = TAU * (x + float(e[0])) / n + seed_
			pts.push_back(Vector3(cos(a) * r * float(e[2]), h * float(e[1]) * (1.0 + 0.10 * sin(a * 2.0 + seed_)), sin(a) * r * float(e[2])))
		var mid := TAU * (x + 0.5) / n + seed_
		var nn := Vector3(cos(mid), 0.12, sin(mid))
		var tint: Color = [I1, I2, I1.lerp(I2, 0.6), I0.lerp(I1, 0.7), I2, I1.lerp(I0, 0.25)][(x + seed_) % 6]
		var first := k.v.size()
		for i in 4:
			k.paint(I0.lerp(tint, 0.35) if i < 2 else tint, 0.95, 0.12)
			k._vert(pts[i], nn)
		k._grid(first, 2, 2)
		first = k.v.size()
		k.paint(tint.lightened(0.25), 0.95, 0.12)
		k._vert(pts[2], (nn + Vector3.UP * 0.8).normalized())
		k._vert(pts[3], (nn + Vector3.UP * 0.8).normalized())
		k._vert(Vector3(r * 0.1, h, 0), (nn + Vector3.UP * 0.8).normalized())
		k._tri(first, first + 1, first + 2)
	k.pop()


static func _ice(n: int, h: float, seed_: int) -> MeshKit:
	var k := MeshKit.new()
	for i in n:
		var a := i * 2.4 + seed_
		var t := float(i) / n
		var s := 1.0 - 0.62 * t
		_spike(k, Vector3(cos(a), 0, sin(a)) * h * 0.26 * sqrt(t) - Vector3(0, 0.1, 0), h * s, h * 0.105 * (0.6 + 0.4 * s), Vector3(sin(a) * 34.0 * t, 0, -cos(a) * 34.0 * t), i + seed_)
	W.hill(k, Vector2(h * 0.52, h * 0.48), 3, 12, func(x: float, z: float) -> float: return h * 0.10 * maxf(0.0, 1.0 - (x * x + z * z) / (h * h * 0.26)) - 0.03, _snowy, 0.12)
	return k


static func _rock() -> MeshKit:
	var k := MeshKit.new()
	W.rockball(k, Vector3(0, 0.55, 0), Vector3(1.3, 0.95, 1.05), Color("6f86ad"), 2.0, 9)
	W.rockball(k, Vector3(1.0, 0.30, 0.55), Vector3(0.65, 0.5, 0.6), Color("7b93ba"), 5.0, 8)
	k.paint(S2, 0.12).push(Vector3(-0.05, 1.12, 0)).sph(Vector3(1.15, 0.42, 0.92), 12, 7).pop()
	k.push(Vector3(1.0, 0.62, 0.55)).sph(Vector3(0.55, 0.20, 0.48), 9, 5).pop()
	W.hill(k, Vector2(2.0, 1.7), 4, 14, func(x: float, z: float) -> float: return 0.40 * maxf(0.0, 1.0 - x * x / 4.0 - z * z / 2.9) - 0.03, _snowy, 0.12)
	return k


static func _pond() -> MeshKit:                    ## spiegelglatter Eisteich mit Schneerand
	var k := MeshKit.new()
	k.paint(I1.lerp(I2, 0.35), 0.98).push(Vector3(0, 0.035, 0), Vector3.ZERO, Vector3(1.0, 1, 0.78)).cyl(2.1, 0.02, 0.005, 26).pop()
	for i in 9:
		var a := i * 0.7
		k.paint(S2, 0.6).push(Vector3(cos(a * 2.1) * 1.0, 0.062, sin(a * 1.7) * 0.7), Vector3(0, i * 47, 0)).rbox(Vector3(0.9 + 0.4 * sin(i), 0.004, 0.03), 0.002, 1).pop()
	for i in 17:
		var a := TAU * i / 17.0
		k.paint(S1.lerp(S2, 0.5 + 0.5 * sin(a - 2.0)), 0.12).push(Vector3(cos(a) * 2.15, 0.0, sin(a) * 1.70), Vector3(0, -rad_to_deg(a), 0)).sph(Vector3(0.42, 0.26 + 0.10 * sin(i * 2.1), 0.52), 8, 5).pop()
	return k


static func _igloo() -> MeshKit:
	var k := MeshKit.new()
	k.paint(S1.lerp(S2, 0.5), 0.3).sph(Vector3(2.5, 2.35, 2.5), 26, 14)
	for y: float in [0.45, 0.95, 1.42, 1.85]:          # Fugen
		k.paint(I1.lerp(S0, 0.4), 0.2).push(Vector3(0, y, 0)).torus(2.5 * sqrt(1.0 - pow(y / 2.35, 2.0)) + 0.01, 0.028, 30, 4).pop()
	for row in 4:
		for i in 10 - row:
			var a := TAU * (i + 0.5 * (row % 2)) / (10 - row)
			var q := []
			for j in 3:
				var yy := 0.02 + row * 0.48 + j * 0.22
				var rr := 2.52 * sqrt(maxf(0.0, 1.0 - pow(yy / 2.35, 2.0)))
				q.push_back(Vector3(cos(a) * rr, yy, sin(a) * rr))
			k.paint(I1.lerp(S0, 0.4), 0.2).tube(q, 0.024, 4, false)
	k.paint(S1.lerp(S2, 0.6), 0.3).push(Vector3(0, 0, 2.6)).prism(DressDeep._arch(1.15, 1.75), 1.7).pop()
	k.paint(Color("ffb45a"), 0.2, 1.4).push(Vector3(0, 0, 3.47)).prism(DressDeep._arch(0.74, 1.32), 0.03).pop()
	k.paint(Color("26406e"), 0.2).push(Vector3(0, 0, 3.46)).prism(DressDeep._arch(0.82, 1.42), 0.03).pop()
	W.hill(k, Vector2(3.9, 3.7), 4, 18, func(x: float, z: float) -> float: return 0.55 * maxf(0.0, 1.0 - (x * x + z * z) / 14.5) * (0.15 if absf(x) < 1.0 and z > 0.0 else 1.0) - 0.03, _snowy, 0.12)
	return k


static func _man() -> MeshKit:
	var k := MeshKit.new()
	k.paint(S2, 0.12).push(Vector3(0, 0.72, 0)).ball(0.86, 16).pop().push(Vector3(0, 1.85, 0)).ball(0.62, 15).pop().push(Vector3(0, 2.75, 0)).ball(0.46, 14).pop()
	for g: float in [-1.0, 1.0]:
		M.eye(k, Vector3(g * 0.16, 2.88, 0.40), 0.085)
		k.paint(Color("6b4a3a"), 0.1).tube([Vector3(g * 0.5, 2.0, 0), Vector3(g * 1.1, 2.35, 0.1), Vector3(g * 1.4, 2.75, 0.1)], [0.05, 0.04, 0.025], 5)
		k.tube([Vector3(g * 1.1, 2.35, 0.1), Vector3(g * 1.4, 2.35, 0.15)], [0.03, 0.02], 4)
	k.paint(Color("ff8a2e"), 0.3).push(Vector3(0, 2.76, 0.42), Vector3(96, 0, 0)).lathe([Vector2(0.085, 0), Vector2(0, 0.52)], 8).pop()
	M.smile(k, Vector3(0, 2.60, 0.44), 0.14, 0.025, 0.05)
	k.paint(Color("e8433f"), 0.2).push(Vector3(0, 2.36, 0)).torus(0.44, 0.12, 18, 7).pop()
	k.push(Vector3(0.28, 2.02, 0.52), Vector3(-10, 0, 8)).rbox(Vector3(0.24, 0.72, 0.10), 0.04, 1).pop()
	for i in 3:
		k.paint(Color("33384e"), 0.3).push(Vector3(0, 2.05 - i * 0.30, 0.60 + 0.05 * i)).ball(0.06, 7).pop()
	k.paint(Color("33384e"), 0.3).push(Vector3(0.05, 3.10, -0.02), Vector3(0, 0, -7)).cyl(0.56, 0.07, 0.02, 18).cyl(0.36, 0.62, 0.04, 18).pop()
	k.paint(Color("e8433f"), 0.3).push(Vector3(0.05, 3.22, -0.02), Vector3(0, 0, -7)).cyl(0.37, 0.12, 0.01, 18).pop()
	W.hill(k, Vector2(1.7, 1.7), 4, 14, func(x: float, z: float) -> float: return 0.36 * maxf(0.0, 1.0 - (x * x + z * z) / 2.9) - 0.03, _snowy, 0.12)
	return k


static func _penguins() -> MeshKit:                ## eine kleine Pinguinfamilie
	var k := MeshKit.new()
	for i in 5:
		var a := i * 2.4
		var s: float = [1.0, 0.9, 0.55, 1.05, 0.5, 0.95, 0.6][i]
		k.push(Vector3(cos(a) * 0.52 * sqrt(i), 0, sin(a) * 0.48 * sqrt(i)), Vector3(0, 30 * sin(i * 1.7), 0), Vector3.ONE * s)
		var dark := Color("2d3b5e") if s > 0.7 else Color("8c97ab")
		k.paint(dark, 0.4).push(Vector3(0, 0.62, 0)).sph(Vector3(0.36, 0.60, 0.33), 13, 9).pop()
		k.push(Vector3(0, 1.22, 0.02)).ball(0.28, 12).pop()
		k.paint(S2, 0.35).push(Vector3(0, 0.55, 0.08)).sph(Vector3(0.28, 0.50, 0.28), 12, 8).pop()
		for g: float in [-1.0, 1.0]:
			k.push(Vector3(g * 0.10, 1.24, 0.10)).sph(Vector3(0.14, 0.17, 0.19), 9, 6).pop()
			M.eye(k, Vector3(g * 0.11, 1.28, 0.25), 0.052)
			k.paint(dark, 0.4).push(Vector3(g * 0.37, 0.70, 0), Vector3(0, 0, g * 24)).sph(Vector3(0.07, 0.34, 0.16), 8, 6).pop()
			k.paint(Color("ff9a2e"), 0.3).push(Vector3(g * 0.15, 0.05, 0.16)).sph(Vector3(0.13, 0.05, 0.19), 8, 4).pop()
			k.paint(S2, 0.35)
		k.paint(Color("ff9a2e"), 0.3).push(Vector3(0, 1.17, 0.29), Vector3(95, 0, 0)).lathe([Vector2(0.075, 0), Vector2(0, 0.19)], 7).pop()
		k.pop()
	return k


static func _bear() -> MeshKit:                    ## Eisbär mit Kind
	var k := MeshKit.new()
	var fur := Color("fffaf0")
	for e: Array in [[0.0, 0.0, 1.35, 20.0], [2.1, 0.7, 0.62, -30.0]]:
		k.push(Vector3(e[0], 0, e[1]), Vector3(0, e[3], 0), Vector3.ONE * float(e[2]))
		k.paint(fur, 0.12).push(Vector3(0, 0.92, -0.1)).sph(Vector3(0.62, 0.58, 0.98), 17, 11).pop()
		k.push(Vector3(0, 1.32, 1.02)).sph(Vector3(0.42, 0.40, 0.42), 14, 10).pop()
		k.push(Vector3(0, 1.20, 1.40)).sph(Vector3(0.21, 0.17, 0.24), 10, 7).pop()
		for g: float in [-1.0, 1.0]:
			for z: float in [-0.65, 0.55]:
				k.paint(fur, 0.12).push(Vector3(g * 0.36, 0.36, z)).sph(Vector3(0.22, 0.42, 0.25), 9, 7).pop()
			k.push(Vector3(g * 0.30, 1.66, 0.94)).ball(0.13, 8).pop()
			M.eye(k, Vector3(g * 0.16, 1.44, 1.38), 0.065)
		k.paint(Color("2c2a38"), 0.6).push(Vector3(0, 1.27, 1.62)).sph(Vector3(0.09, 0.07, 0.06), 8, 6).pop()
		k.pop()
	return k


static func _arch() -> MeshKit:                    ## Eisbogen mit Zapfen, durch den man hindurchschaut
	var k := MeshKit.new()
	var pts := []
	var rad := []
	for i in 15:
		var t := PI * i / 14.0
		pts.push_back(Vector3(-cos(t) * 4.6, sin(t) * 6.2 - 0.5, 0.5 * sin(t * 2.0)))
		rad.push_back(1.35 - 0.55 * sin(t) + 0.16 * sin(i * 2.3))
	var first := k.v.size()
	k.paint(I1, 0.9, 0.10).tube(pts, rad, 9, false)
	for i in range(first, k.v.size()):
		k.c[i] = I0.lerp(I2, clampf(k.v[i].y / 6.0 + 0.2 * k.n[i].y, 0.0, 1.0)).lerp(S2, smoothstep(0.35, 0.65, k.n[i].y))
	for i in 11:
		var t := PI * (0.22 + 0.56 * i / 10.0)
		k.paint(I2, 0.95, 0.15).push(Vector3(-cos(t) * 4.5, sin(t) * 6.2 - 1.2, 0.2 * sin(i * 2.0)), Vector3(180, 0, 0)).lathe([Vector2(0.17, 0), Vector2(0, 1.1 + 0.9 * absf(sin(i * 1.9)))], 6).pop()
	for g: float in [-1.0, 1.0]:
		k.push(Vector3(g * 4.6, 0, 0))
		W.hill(k, Vector2(2.6, 2.4), 4, 14, func(x: float, z: float) -> float: return 1.0 * maxf(0.0, 1.0 - (x * x + z * z) / 6.2) - 0.05, _snowy, 0.12)
		k.pop()
	return k


static func _peak(kind: int) -> MeshKit:           ## zackiger Gipfel, 60 bis 80 hoch
	var k := MeshKit.new()
	var h := [78.0, 58.0][kind] as float
	var r := [46.0, 52.0][kind] as float
	var at := func(x: float, z: float) -> float:
		var q := Vector2(x, z).length() / r
		var a := atan2(z, x)
		var rib := 0.5 + 0.5 * absf(sin(a * 2.5 + kind * 1.7 + 0.8 * sin(q * 5.0)))
		var jag := absf(W.ns(x * 0.075 + kind * 9.0, z * 0.075) - 0.5) * 2.0
		var side := 0.62 * maxf(0.0, 1.0 - Vector2(x - r * 0.42, z + r * 0.10).length() / (r * 0.50)) if kind == 0 else 0.80 * maxf(0.0, 1.0 - Vector2(x + r * 0.40, z).length() / (r * 0.55))
		return h * maxf(pow(maxf(0.0, 1.0 - q), 1.35) * (0.70 + 0.42 * rib), side * (0.75 + 0.35 * rib)) + 9.0 * jag * smoothstep(1.0, 0.75, q) - 4.0
	W.hill(k, Vector2(r, r), 17, 46, at, func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color:
		var rock := Color("6483b8").lerp(Color("3f62a0"), W.ns(p.x * 0.2, p.y * 0.16))
		var cover := smoothstep(0.38, 0.66, n.y + 0.16 * (W.ns(p.x * 0.18, p.z * 0.18) - 0.5) + 0.10 * p.y / h)
		return rock.lerp(_snowy(0, 0, p, n), cover).lerp(I1, 0.18 * (1.0 - cover)), 0.10)
	return k


static func _berg(kind: int) -> MeshKit:           ## Eisberg im Meer
	var k := MeshKit.new()
	for e: Array in [[[0.0, 0.0, 7.0, 15.0, 6], [6.5, 2.0, 4.0, 8.0, 5], [-5.0, 3.0, 3.6, 6.0, 5]], [[0.0, 0.0, 10.0, 7.5, 7], [-6.0, -2.0, 4.5, 11.0, 5]]][kind]:
		var n: int = e[4]
		var r: float = e[2]
		var h: float = e[3]
		k.push(Vector3(e[0], 0, e[1]))
		for x in n:
			var row := []
			for lv in 4:
				var y: float = [-1.5, 0.9, h * 0.62, h][lv]
				var f: float = [1.12, 1.0, 0.78, 0.40 if kind == 0 else 0.62][lv]
				for d in 2:
					var a := TAU * (x + d) / n + r
					var j := 0.84 + 0.32 * W.ns(((x + d) % n) * 3.7 + r, lv * 2.1)
					row.push_back(Vector3(cos(a) * r * f * j, y * (0.88 + 0.24 * W.ns(((x + d) % n) * 1.9, lv + r)) if lv > 1 else y, sin(a) * r * f * j))
			var mid := TAU * (x + 0.5) / n + r
			for lv in 3:
				var nn := (row[lv * 2 + 1] - row[lv * 2] as Vector3).cross(row[lv * 2 + 2] - row[lv * 2]).normalized()
				if nn.dot(Vector3(cos(mid), 0.2, sin(mid))) < 0.0:
					nn = -nn
				var first := k.v.size()
				for q in 4:
					k.paint(I0.lerp(I1, 0.5) if lv == 0 else I1.lerp(S1, 0.45 + 0.25 * ((x + lv) % 3)) if q < 2 else S1.lerp(S2, 0.5), 0.7, 0.05)
					k._vert(row[lv * 2 + q], nn)
				k._grid(first, 2, 2)
			var first := k.v.size()
			k.paint(S2, 0.1)
			k._vert(row[6], Vector3.UP)
			k._vert(row[7], Vector3.UP)
			k._vert(Vector3(0, h * 1.06, 0), Vector3.UP)
			k._tri(first, first + 1, first + 2)
		k.pop()
	return k


const FALLS := [[-15.0, 5.0, 26.0], [16.0, 7.0, 24.0]]


static func rim(x: float) -> float:
	return 24.0 + 3.0 * sin(x * 0.13 + 0.4) + 1.6 * sin(x * 0.37) - absf(x) * 0.08


static func _cliff() -> MeshKit:                   ## Gletscherzunge: hohe Eiswand mit Spalten und einer leuchtenden Höhle
	var k := MeshKit.new()
	var z_at := func(x: float, y: float) -> float:
		return 2.4 * sin(x * 0.19 + 1.0) + 1.7 * absf(sin(x * 0.55)) - 1.3 * pow(absf(sin(x * 0.93 + 0.7)), 9.0) * 3.0 + 1.1 * W.ns(x * 0.6, y * 0.5) - 13.0 * pow(absf(x / 46.0), 4.0)
	W.sheet(k, 96, 14, func(u: float, w: float) -> Vector3:
		var x := lerpf(-46.0, 46.0, u)
		var y := rim(x) * (1.0 - w) - 1.5 * w
		var cave := smoothstep(8.5, 6.5, Vector2(x, maxf(0.0, y - 3.0) * 0.85).length())
		return Vector3(x, y, float(z_at.call(x, y)) + w * 5.0 - cave * 9.0),
		func(_u: float, w: float, p: Vector3, n: Vector3) -> Color:
			var c := I0.lerp(I1, W.ns(p.x * 0.5, p.y * 0.12)).lerp(I2, smoothstep(0.5, 0.95, W.ns(p.x * 1.3, p.y * 0.35)))
			return c.lerp(S2, maxf(smoothstep(0.30, 0.62, n.y), smoothstep(0.10, 0.0, w))), false, false, 0.75)
	W.sheet(k, 46, 7, func(u: float, w: float) -> Vector3:
		var x := lerpf(-46.0, 46.0, u)
		return Vector3(x, rim(x) + 7.0 * sin(w * 2.6) * (1.0 - absf(x) / 60.0) - w * w * 14.0, float(z_at.call(x, rim(x))) - w * 30.0),
		func(_u: float, _w: float, p: Vector3, n: Vector3) -> Color: return _snowy(0, 0, p, n), true)
	for i in 30:                                   # Zapfen an der Kante
		var x := -40.0 + i * 2.75
		k.paint(I2, 0.95, 0.1).push(Vector3(x, rim(x) + 0.3, float(z_at.call(x, rim(x))) + 0.5), Vector3(180, 0, 0)).lathe([Vector2(0.55, 0), Vector2(0.30, 1.8), Vector2(0, 3.2 + 2.6 * absf(sin(i * 1.7)))], 6).pop()
	k.paint(Color("8ff4ff"), 0.3, 1.8).push(Vector3(0, 3.4, -4.6)).sph(Vector3(5.4, 5.0, 0.8), 18, 10).pop()       # Licht in der Höhle
	for i in 9:
		_spike(k, Vector3(-6.0 + i * 1.5, -0.4, 1.0 + 2.0 * sin(i * 2.0)), 2.0 + 2.6 * absf(cos(i * 1.4)), 0.45, Vector3(8.0 * sin(i * 3.0), 0, 10.0 * cos(i * 2.0)), i)
	for i in 14:
		k.push(Vector3(-44.0 + i * 6.8, -0.2, 9.0 - 14.0 * pow(absf((-44.0 + i * 6.8) / 46.0), 4.0) + 1.5 * sin(i * 2.0)))
		if absf(-44.0 + i * 6.8) > 7.0:
			W.hill(k, Vector2(5.5, 3.6), 4, 13, func(x: float, z: float) -> float: return (2.2 + 0.8 * sin(i * 1.9)) * maxf(0.0, 1.0 - x * x / 30.0 - z * z / 13.0) - 0.1, _snowy, 0.1)
		k.pop()
	return k


static func _fall() -> MeshKit:                    ## gefrorene Wasserfälle
	var k := MeshKit.new()
	for e: Array in FALLS:
		for i in 9:
			var x: float = float(e[0]) + (i / 8.0 - 0.5) * float(e[1])
			var h := rim(x) * (0.72 + 0.28 * absf(sin(i * 2.1)))
			k.paint([I2, I1.lerp(I2, 0.35), I1.lerp(I0, 0.25)][i % 3], 0.95, 0.06).push(Vector3(x, rim(x) + 0.2, 5.0 + 0.5 * sin(i * 2.0) - 13.0 * pow(absf(x / 46.0), 4.0)), Vector3(177, 0, 0)).lathe([Vector2(0.75, 0), Vector2(0.34 + 0.25 * absf(sin(i * 3.1)), h * 0.30), Vector2(0.62, h * 0.55), Vector2(0.30, h * 0.80), Vector2(0.7, h)], 7).pop()
	return k


static func _floe() -> MeshKit:                    ## Eisscholle mit Schnee
	var k := MeshKit.new()
	k.paint(I1, 0.7).lathe([Vector2(4.2, -0.3), Vector2(4.5, 0.25), Vector2(4.2, 0.5)], 8)
	k.paint(S2, 0.12).push(Vector3(0, 0.48, 0)).lathe([Vector2(4.25, 0), Vector2(3.9, 0.16), Vector2(0, 0.30)], 8).pop()
	k.push(Vector3(1.4, 0.7, -0.8)).sph(Vector3(1.5, 0.55, 1.1), 10, 6).pop()
	return k
