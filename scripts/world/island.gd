class_name Island
extends RefCounted
## Form der Insel: ein weiches Rechteck, das mit jeder Stufe wächst. Der Strand im Süden bleibt,
## wo er ist (Platz für den Vorplatz, siehe Outside). edge() steht genauso in ground.gdshader und water.gdshader.

const R := 55.0
## So viel höher ragt das Gelände hinter dem Zaun in den fernen Ländern auf (Heimat 1)
const STEEP := {"home": 1.0, "desert": 1.9, "snow": 2.0, "jungle": 1.7, "cloud": 1.35, "deep": 1.7, "dino": 1.8, "spuk": 1.8, "xmas": 1.8}
static var isle := "home"
const GROW: Array[int] = [0, 4, 10, 16, 23, 31]          ## so viele Kacheln kommen je Stufe links und rechts dazu, nach Norden doppelt


## (halbe Breite, halbe Tiefe, Mitte in z), jeweils ohne die runde Ecke R
static func shape(land: int) -> Vector3:
	var g := GROW[land] * 2.0
	var south := 98.0
	var north := -40.0 - g * 2.0 - 38.0
	return Vector3(40.0 + g + 36.0 - R, (south - north) * 0.5 - R, (south + north) * 0.5)


static func edge(x: float, z: float, s: Vector3) -> float:
	var v := Vector2(x, z - s.z)
	var a := atan2(v.y, v.x)
	var q := v.abs() - Vector2(s.x, s.y)
	var d := q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.0)
	return R - d + 3.0 * sin(3.0 * a + 0.5) + 2.0 * sin(5.0 * a + 2.0)


static func height(x: float, z: float, land: int, s: Vector3) -> float:
	var e := edge(x, z, s)
	var g := GROW[land] * 2.0
	var y := lerpf(-5.0, 0.0, smoothstep(-16.0, 7.0, e))
	var q := maxf(absf(x) - 44.0 - g, -z - 44.0 - g * 2.0)
	if q > 0.0 and z < 40.0:
		var bump := 3.4 + 2.2 * sin(x * 0.11 + 1.0) * cos(z * 0.09) + 1.6 * sin(x * 0.05 - z * 0.07)
		y += smoothstep(1.0, 17.0, q) * smoothstep(5.0, 22.0, e) * smoothstep(40.0, 20.0, z) * maxf(bump, 0.5) * float(STEEP[isle]) * Showplace.hill(isle, land, x, z)
	if isle == "home":                 # ebener Platz unter dem Laternenturm, sonst hängt sein Hügel am Hang in der Luft
		var h := lantern(land)
		var d := Vector2(x - h.x, z - h.z).length()
		if d < 17.0:
			y = lerpf(0.9, y, smoothstep(9.0, 17.0, d))
	return y


## Mitte des Laternenhügels im Norden der Heimatinsel, wandert mit der Inselgröße
static func lantern(land: int) -> Vector3:
	var g := GROW[land] * 2.0
	return Vector3(27.0 + g * 0.6, 0, -61.0 - g * 2.0)


static func step(land: int) -> float:
	return 2.0 + land * 0.25


## Höhe des wirklich gezeichneten Netzes. height() rechnet glatt, zwischen den Netzpunkten liegt der Boden aber gerade:
## Wer etwas hinstellt, nimmt floor_at(), sonst schwebt es.
static var _field := PackedFloat32Array()
static var _of := ""
static var _nx := 0
static var _nz := 0

static func floor_at(x: float, z: float, land: int) -> float:
	var sh := shape(land)
	var s := step(land)
	if _of != isle + str(land):
		_of = isle + str(land)
		_nx = int((sh.x + R + 22.0) * 2.0 / s)
		_nz = int((sh.y + R + 22.0) * 2.0 / s)
		_field.resize((_nx + 1) * (_nz + 1))
		for j in _nz + 1:
			for i in _nx + 1:
				_field[j * (_nx + 1) + i] = height((i - _nx * 0.5) * s, (j - _nz * 0.5) * s + sh.z, land, sh)
	var u := x / s + _nx * 0.5
	var v := (z - sh.z) / s + _nz * 0.5
	var i := clampi(floori(u), 0, _nx - 1)
	var j := clampi(floori(v), 0, _nz - 1)
	u = clampf(u - i, 0.0, 1.0)
	v = clampf(v - j, 0.0, 1.0)
	var a := j * (_nx + 1) + i
	if u + v < 1.0:
		return _field[a] + u * (_field[a + 1] - _field[a]) + v * (_field[a + _nx + 1] - _field[a])
	var d := _field[a + _nx + 2]
	return d + (1.0 - u) * (_field[a + _nx + 1] - d) + (1.0 - v) * (_field[a + 1] - d)


## Netz um die Inselmitte herum.
static func build_island(land: int) -> ArrayMesh:
	var sh := shape(land)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var s := step(land)
	var nx := int((sh.x + R + 22.0) * 2.0 / s)
	var nz := int((sh.y + R + 22.0) * 2.0 / s)
	for j in nz + 1:
		for i in nx + 1:
			var x := (i - nx * 0.5) * s
			var z := (j - nz * 0.5) * s + sh.z
			var h := height(x, z, land, sh)
			var nn := Vector3(height(x - 0.5, z, land, sh) - height(x + 0.5, z, land, sh), 1.0, height(x, z - 0.5, land, sh) - height(x, z + 0.5, land, sh)).normalized()
			st.set_normal(nn)
			st.add_vertex(Vector3(x, h, z - sh.z))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			for k: int in [a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1]:
				st.add_index(k)
	return st.commit()
