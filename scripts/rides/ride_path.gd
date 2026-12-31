class_name RidePath
extends RefCounted
## Geschlossene Bahn aus Stützpunkten, gleichmäßig nach Länge abgetastet.
## Modelle (Gleise, Kanäle) und Fahrzeuge benutzen dieselbe Bahn. Koordinaten relativ zur Bauteilmitte.

var n := 220                       ## so viele Stützstellen, bei verlängerten Bahnen mehr
var p := PackedVector3Array()
var length := 0.0
static var _cache := {}


static func of(id: String) -> RidePath:
	if not _cache.has(id):
		_cache[id] = RidePath.new()._build(_points(id))
	return _cache[id]


static func _oval(rx: float, rz: float, n: int, y: Callable, sq := 0.75) -> Array:
	# startet vorne Mitte, fährt vorne nach +X
	var o := []
	for i in n:
		var a := TAU * i / n
		var s := sin(a)
		var c := cos(a)
		o.push_back(Vector3(signf(s) * pow(absf(s), sq) * rx, y.call(a), -1.0 + signf(c) * pow(absf(c), sq) * rz))
	return o


static func _points(id: String) -> Array:
	match id:
		"flume":
			return [Vector3(1, 0.55, 3), Vector3(3.5, 0.55, 3), Vector3(5.4, 0.55, 2.4), Vector3(6.1, 0.55, 0.5), Vector3(6.1, 0.55, -2.6), Vector3(5.2, 0.6, -4.6), Vector3(3.2, 1.1, -5.2), Vector3(0.5, 2.8, -5.2), Vector3(-2.4, 4.7, -5.2), Vector3(-4.6, 5.5, -4.9), Vector3(-6.0, 5.6, -3.2), Vector3(-6.2, 5.6, -0.6), Vector3(-6.0, 5.5, 1.6), Vector3(-5.0, 5.2, 2.8), Vector3(-3.6, 3.4, 3.0), Vector3(-2.2, 1.1, 3.0), Vector3(-1.0, 0.5, 3.0)]
		"raft":
			var o := _oval(5.4, 3.7, 18, func(a: float) -> float: return 0.42 + (0.22 * sin(a * 5.0) + 0.55 * (1.0 - cos(a)) * 0.5) * (1.0 - exp(-pow(minf(a, TAU - a) * 1.6, 2.0))))
			for i in range(3, 16):
				o[i] += Vector3(sin(i * 2.6) * 0.5, 0, cos(i * 3.1) * 0.35)
			return o
		"splash": return _oval(3.5, 2.6, 16, func(_a: float) -> float: return 0.3)
		"mouse":
			return [Vector3(0, 0.9, 3), Vector3(3.6, 0.9, 3), Vector3(5.6, 1.0, 2.4), Vector3(6.3, 1.5, 0.6), Vector3(6.3, 3.6, -1.8), Vector3(6.2, 5.7, -4.0), Vector3(5.0, 6.1, -5.2), Vector3(2.0, 6.0, -5.3), Vector3(-1.5, 5.9, -5.3), Vector3(-4.6, 5.7, -5.2), Vector3(-5.6, 5.6, -4.4), Vector3(-4.6, 5.4, -3.5), Vector3(-1.5, 5.0, -3.4), Vector3(1.8, 4.6, -3.4), Vector3(3.9, 4.4, -3.3), Vector3(4.6, 4.2, -2.5), Vector3(3.9, 4.0, -1.6), Vector3(1.0, 3.5, -1.5), Vector3(-1.6, 2.6, -1.5), Vector3(-4.0, 3.2, -1.3), Vector3(-5.9, 2.6, -0.2), Vector3(-6.0, 1.5, 1.8), Vector3(-4.6, 0.95, 2.9), Vector3(-2.4, 0.9, 3)]
		"train": return _oval(5.8, 3.9, 20, func(_a: float) -> float: return 0.22, 0.62)
		"caravan": return _oval(5.6, 2.9, 20, func(a: float) -> float: return 0.14 + 0.5 * (0.5 - 0.5 * cos(a * 3.0)) * smoothstep(0.5, 1.3, a) * smoothstep(0.5, 1.3, TAU - a), 0.72)
		"pyramid":
			return [Vector3(0, 0.6, 3.1), Vector3(3.4, 0.6, 3.1), Vector3(5.6, 0.8, 2.4), Vector3(6.2, 1.6, 0.4), Vector3(6.1, 3.2, -2.0), Vector3(5.2, 4.6, -4.4), Vector3(2.8, 5.0, -5.3), Vector3(0, 4.95, -5.3), Vector3(-2.8, 4.75, -5.2), Vector3(-4.9, 4.4, -4.1), Vector3(-5.0, 4.0, -2.2), Vector3(-3.4, 3.65, -1.1), Vector3(-1.3, 3.3, -0.85), Vector3(0.7, 2.95, -1.0), Vector3(1.4, 2.65, -2.1), Vector3(0.6, 2.35, -3.1), Vector3(-0.8, 2.05, -3.1), Vector3(-1.6, 1.8, -2.0), Vector3(-1.9, 1.5, -0.5), Vector3(-3.0, 1.15, 0.6), Vector3(-4.7, 0.85, 0.9), Vector3(-6.0, 0.7, 1.5), Vector3(-6.0, 0.62, 2.6), Vector3(-4.7, 0.6, 3.1), Vector3(-2.4, 0.6, 3.1)]
		"oasis":
			return [Vector3(0, 0.45, 3.1), Vector3(3.2, 0.45, 3.1), Vector3(5.3, 0.45, 2.5), Vector3(6.0, 0.45, 0.6), Vector3(6.0, 0.45, -2.0), Vector3(5.5, 0.6, -4.2), Vector3(3.8, 1.1, -5.2), Vector3(1.4, 1.75, -5.3), Vector3(-1.0, 2.25, -5.3), Vector3(-3.4, 2.4, -5.2), Vector3(-5.2, 2.35, -4.4), Vector3(-6.0, 2.2, -2.6), Vector3(-6.05, 1.5, -1.0), Vector3(-6.0, 0.6, 0.5), Vector3(-5.8, 0.42, 1.7), Vector3(-4.8, 0.45, 2.9), Vector3(-2.6, 0.45, 3.1)]
		"husky":
			return [Vector3(0, 0.22, 1.8), Vector3(3.0, 0.22, 1.8), Vector3(5.0, 0.28, 1.2), Vector3(5.7, 0.55, -0.6), Vector3(5.3, 0.95, -2.6), Vector3(3.8, 1.25, -3.75), Vector3(1.9, 1.15, -3.7), Vector3(0.5, 0.85, -2.6), Vector3(-0.6, 0.6, -1.5), Vector3(-2.0, 0.6, -1.15), Vector3(-3.1, 0.85, -2.1), Vector3(-4.1, 1.1, -3.4), Vector3(-5.4, 0.9, -3.2), Vector3(-5.9, 0.5, -1.4), Vector3(-5.6, 0.25, 0.6), Vector3(-4.4, 0.22, 1.65), Vector3(-2.2, 0.22, 1.8)]
		"skate":
			var o := []
			for i in 20:
				var a := TAU * i / 20.0 + PI * 0.25
				o.push_back(Vector3(4.55 * signf(sin(a)) * pow(absf(sin(a)), 0.9), 0.17, -1.0 + 2.55 * sin(a * 2.0)))
			return o
		"skilift":
			return [Vector3(0, 2.45, 3), Vector3(3.4, 2.45, 3), Vector3(5.5, 2.7, 2.2), Vector3(6.1, 3.5, 0.0), Vector3(6.0, 4.7, -2.6), Vector3(4.7, 5.9, -4.6), Vector3(2.0, 6.7, -5.3), Vector3(-1.0, 6.9, -5.3), Vector3(-3.6, 6.5, -5.2), Vector3(-5.5, 5.5, -4.2), Vector3(-6.1, 4.3, -1.8), Vector3(-5.9, 3.1, 0.8), Vector3(-4.9, 2.55, 2.5), Vector3(-2.6, 2.45, 3)]
		"ape":
			return [Vector3(0, 0.6, 3.1), Vector3(3.4, 0.6, 3.1), Vector3(5.6, 0.8, 2.4), Vector3(6.2, 1.7, 0.3), Vector3(6.1, 3.3, -2.2), Vector3(5.1, 4.7, -4.4), Vector3(2.6, 5.3, -5.3), Vector3(-0.4, 5.2, -5.3), Vector3(-3.2, 4.7, -5.2), Vector3(-5.4, 4.1, -4.3), Vector3(-5.8, 3.7, -2.2), Vector3(-4.4, 3.5, -0.3), Vector3(-2.0, 3.5, 0.3), Vector3(0.6, 3.7, 0.4), Vector3(2.8, 3.4, -0.4), Vector3(3.6, 2.9, -2.2), Vector3(2.2, 2.4, -3.6), Vector3(0, 2.1, -3.4), Vector3(-1.9, 1.8, -2.4), Vector3(-3.4, 1.45, -1.7), Vector3(-4.9, 1.1, -0.7), Vector3(-5.9, 0.8, 1.0), Vector3(-5.9, 0.63, 2.5), Vector3(-4.7, 0.6, 3.1), Vector3(-2.4, 0.6, 3.1)]
		"croc":
			return [Vector3(0, 0.42, 3.0), Vector3(3.3, 0.42, 3.0), Vector3(5.4, 0.42, 2.3), Vector3(6.0, 0.42, 0.2), Vector3(5.9, 0.42, -2.6), Vector3(5.2, 0.42, -4.6), Vector3(3.6, 0.42, -5.1), Vector3(2.2, 0.42, -3.9), Vector3(1.6, 0.42, -1.9), Vector3(0, 0.42, -0.6), Vector3(-1.6, 0.42, -1.6), Vector3(-2.1, 0.42, -3.7), Vector3(-3.5, 0.42, -5.1), Vector3(-5.2, 0.42, -4.5), Vector3(-6.0, 0.42, -2.2), Vector3(-5.9, 0.42, 0.7), Vector3(-5.0, 0.42, 2.5), Vector3(-2.8, 0.42, 3.0)]
		"falls":
			return [Vector3(0, 0.5, 3.1), Vector3(3.2, 0.5, 3.1), Vector3(5.5, 0.5, 2.5), Vector3(6.1, 0.9, 0.5), Vector3(6.1, 2.3, -1.8), Vector3(5.6, 3.7, -4.0), Vector3(3.8, 4.6, -5.2), Vector3(1.4, 4.9, -5.3), Vector3(-0.4, 4.85, -5.1), Vector3(-1.45, 4.8, -4.2), Vector3(-1.6, 4.45, -3.0), Vector3(-1.6, 3.0, -1.7), Vector3(-1.6, 1.2, -0.4), Vector3(-1.9, 0.52, 0.6), Vector3(-3.0, 0.45, 1.05), Vector3(-4.5, 0.45, 0.95), Vector3(-5.7, 0.45, 1.3), Vector3(-5.8, 0.47, 2.5), Vector3(-4.5, 0.5, 3.1), Vector3(-2.2, 0.5, 3.1)]
		"storm":
			return [Vector3(0, 0.6, 3.1), Vector3(3.4, 0.6, 3.1), Vector3(5.5, 0.8, 2.5), Vector3(6.2, 2.0, 0.2), Vector3(5.9, 3.8, -2.5), Vector3(4.3, 5.1, -4.7), Vector3(1.4, 5.7, -5.3), Vector3(-1.4, 5.4, -5.2), Vector3(-4.0, 4.7, -4.8), Vector3(-5.8, 4.2, -3.0), Vector3(-5.9, 4.3, -0.6), Vector3(-4.4, 4.5, 0.9), Vector3(-2.2, 4.3, 0.9), Vector3(-0.7, 3.8, -0.5), Vector3(-0.4, 3.3, -2.4), Vector3(1.1, 2.9, -3.6), Vector3(3.1, 2.7, -2.9), Vector3(3.5, 2.4, -0.9), Vector3(1.9, 2.1, 0.4), Vector3(-0.6, 1.8, 0.7), Vector3(-3.0, 1.4, 0.4), Vector3(-5.1, 1.0, 0.7), Vector3(-6.0, 0.72, 2.0), Vector3(-4.8, 0.6, 3.1), Vector3(-2.4, 0.6, 3.1)]
		"drake":
			return [Vector3(0, 0.95, 3.0), Vector3(3.3, 1.05, 3.0), Vector3(5.5, 1.6, 2.1), Vector3(6.0, 2.7, -0.4), Vector3(5.5, 3.8, -3.0), Vector3(3.6, 4.4, -4.9), Vector3(0.9, 4.1, -5.3), Vector3(-1.8, 3.4, -5.0), Vector3(-4.1, 3.1, -5.0), Vector3(-5.8, 3.5, -3.5), Vector3(-6.1, 3.5, -1.1), Vector3(-5.7, 2.6, 1.0), Vector3(-4.6, 1.5, 2.6), Vector3(-2.5, 1.0, 3.0)]
		"moby":           # hoch über den Wal, dann durch sein Maul und den Bauch
			return [Vector3(0, 0.6, 3.1), Vector3(3.4, 0.6, 3.1), Vector3(5.6, 0.8, 2.4), Vector3(6.2, 1.9, 0.2), Vector3(6.0, 3.8, -2.4), Vector3(4.6, 5.2, -4.6), Vector3(1.8, 5.8, -5.2), Vector3(-1.4, 5.5, -5.2), Vector3(-4.0, 4.7, -4.9), Vector3(-5.9, 3.6, -3.7), Vector3(-6.1, 2.7, -2.1), Vector3(-5.2, 2.05, -1.05), Vector3(-3.4, 1.62, -0.9),
				Vector3(-1.0, 1.5, -0.9), Vector3(1.4, 1.42, -0.9), Vector3(3.2, 1.30, -0.75), Vector3(4.35, 1.15, 0.15), Vector3(3.7, 1.0, 1.25), Vector3(1.6, 0.85, 1.62), Vector3(-1.4, 0.72, 1.55), Vector3(-3.9, 0.62, 1.45), Vector3(-5.1, 0.6, 2.05), Vector3(-4.5, 0.6, 2.95), Vector3(-2.6, 0.6, 3.1)]
		"trex":           # über den Rücken des T-Rex, hinten unter dem Schwanz hinein, vorn aus dem Maul heraus
			return [Vector3(0, 0.6, 3.1), Vector3(3.4, 0.6, 3.1), Vector3(5.6, 0.8, 2.4), Vector3(6.2, 1.9, 0.2), Vector3(6.1, 3.9, -2.4), Vector3(4.8, 5.4, -4.6), Vector3(2.0, 6.0, -5.2), Vector3(-1.4, 5.6, -5.2), Vector3(-4.0, 4.7, -4.9), Vector3(-5.9, 3.6, -3.7), Vector3(-6.1, 2.7, -2.1), Vector3(-5.3, 2.05, -1.05), Vector3(-3.5, 1.70, -0.9),
				Vector3(-1.0, 1.58, -0.9), Vector3(1.4, 1.46, -0.9), Vector3(3.2, 1.34, -0.86), Vector3(4.75, 1.18, -0.1), Vector3(4.3, 1.02, 1.15), Vector3(1.8, 0.85, 1.64), Vector3(-1.4, 0.72, 1.58), Vector3(-3.9, 0.62, 1.45), Vector3(-5.1, 0.6, 2.05), Vector3(-4.5, 0.6, 2.95), Vector3(-2.6, 0.6, 3.1)]
		"lavaboat":       # um den Vulkan hinauf, durch den Krater und vorn den Lavastrom hinunter
			return [Vector3(0, 0.5, 3.1), Vector3(3.2, 0.5, 3.1), Vector3(5.5, 0.5, 2.5), Vector3(6.1, 0.9, 0.5), Vector3(6.1, 2.3, -1.8), Vector3(5.6, 3.7, -4.0), Vector3(3.8, 4.6, -5.2), Vector3(1.4, 4.95, -5.3), Vector3(-0.4, 4.95, -5.0), Vector3(-1.45, 4.95, -4.1), Vector3(-1.6, 4.65, -3.0), Vector3(-1.6, 3.25, -1.7), Vector3(-1.6, 1.40, -0.4), Vector3(-1.9, 0.56, 0.6), Vector3(-3.0, 0.45, 1.05), Vector3(-4.5, 0.45, 0.95), Vector3(-5.7, 0.45, 1.3), Vector3(-5.8, 0.47, 2.5), Vector3(-4.5, 0.5, 3.1), Vector3(-2.2, 0.5, 3.1)]
		"raptors":        # Rennpiste mit Buckeln
			return [Vector3(0, 0.24, 1.9), Vector3(3.0, 0.24, 1.9), Vector3(5.1, 0.30, 1.2), Vector3(5.8, 0.75, -0.7), Vector3(5.3, 1.25, -2.7), Vector3(3.7, 1.10, -3.75), Vector3(1.9, 0.70, -3.5), Vector3(0.7, 0.95, -2.5), Vector3(-0.4, 1.20, -1.5), Vector3(-1.9, 0.85, -1.1), Vector3(-3.1, 0.75, -2.1), Vector3(-4.2, 1.20, -3.4), Vector3(-5.4, 1.10, -3.1), Vector3(-5.9, 0.60, -1.3), Vector3(-5.6, 0.28, 0.7), Vector3(-4.4, 0.24, 1.75), Vector3(-2.2, 0.24, 1.9)]
		"ghosttrain":     # hoch hinauf, dann mitten durch den Riesenkürbis
			return [Vector3(0, 0.6, 3.1), Vector3(3.4, 0.6, 3.1), Vector3(5.6, 0.8, 2.4), Vector3(6.2, 1.9, 0.2), Vector3(6.0, 3.6, -2.4), Vector3(4.6, 4.9, -4.6), Vector3(1.8, 5.6, -5.3), Vector3(-1.4, 6.0, -5.3), Vector3(-4.2, 5.5, -4.9), Vector3(-5.9, 4.5, -3.4), Vector3(-6.2, 3.4, -2.0), Vector3(-5.0, 2.55, -1.4), Vector3(-3.0, 2.0, -1.35),
				Vector3(-0.5, 1.75, -1.35), Vector3(2.0, 1.6, -1.35), Vector3(4.0, 1.4, -0.9), Vector3(4.8, 1.25, 0.25), Vector3(3.6, 1.1, 1.3), Vector3(1.2, 0.9, 1.62), Vector3(-1.6, 0.75, 1.55), Vector3(-4.0, 0.62, 1.4), Vector3(-5.2, 0.6, 2.0), Vector3(-4.5, 0.6, 2.95), Vector3(-2.6, 0.6, 3.1)]
		"slimetub":       # hinten um den Riesenkessel hinauf, links die Rutsche hinunter
			return [Vector3(0, 0.5, 3.1), Vector3(3.2, 0.5, 3.1), Vector3(5.5, 0.55, 2.5), Vector3(6.1, 1.0, 0.5), Vector3(6.0, 2.2, -2.0), Vector3(5.1, 3.4, -4.2), Vector3(3.0, 4.3, -5.3), Vector3(0, 4.75, -5.3), Vector3(-3.0, 4.8, -5.2), Vector3(-5.2, 4.7, -4.4), Vector3(-6.1, 4.1, -2.8), Vector3(-6.1, 2.6, -1.2), Vector3(-5.7, 1.35, 0.1), Vector3(-4.3, 1.0, 0.55), Vector3(-2.6, 0.85, -0.4), Vector3(-0.7, 0.7, -0.75), Vector3(0.9, 0.58, 0.0),
				Vector3(0.4, 0.5, 1.2), Vector3(-1.7, 0.46, 1.5), Vector3(-4.0, 0.45, 1.6), Vector3(-5.5, 0.46, 2.2), Vector3(-4.6, 0.5, 3.0), Vector3(-2.4, 0.5, 3.1)]
		"toytrain":       # hoch hinauf und hinten herum, dann mitten durch das Riesenpaket
			return [Vector3(0, 0.6, 3.1), Vector3(3.4, 0.6, 3.1), Vector3(5.6, 0.75, 2.5), Vector3(6.2, 1.5, 0.4), Vector3(6.1, 2.8, -2.2), Vector3(4.8, 3.9, -4.6), Vector3(2.0, 4.5, -5.3), Vector3(-1.2, 4.8, -5.3), Vector3(-4.0, 4.6, -5.0), Vector3(-5.8, 3.9, -3.7), Vector3(-6.1, 3.0, -2.2), Vector3(-5.1, 2.2, -1.3), Vector3(-3.0, 1.75, -1.2),
				Vector3(-0.5, 1.6, -1.2), Vector3(2.0, 1.5, -1.2), Vector3(4.0, 1.35, -0.85), Vector3(4.8, 1.2, 0.25), Vector3(3.6, 1.05, 1.3), Vector3(1.2, 0.88, 1.62), Vector3(-1.6, 0.75, 1.55), Vector3(-4.0, 0.62, 1.4), Vector3(-5.2, 0.6, 2.0), Vector3(-4.5, 0.6, 2.95), Vector3(-2.6, 0.6, 3.1)]
		"cocoaride":      # hinter dem Riesenbecher hinauf, in der Mitte die Rutsche hinunter
			return [Vector3(0, 0.5, 3.1), Vector3(3.2, 0.5, 3.1), Vector3(5.5, 0.55, 2.5), Vector3(6.1, 0.95, 0.6), Vector3(6.05, 2.0, -1.8), Vector3(5.3, 3.1, -4.1), Vector3(3.2, 3.9, -5.2), Vector3(0.6, 4.3, -5.3), Vector3(-1.5, 4.4, -4.7), Vector3(-2.35, 4.2, -3.4), Vector3(-2.35, 3.0, -2.0), Vector3(-2.3, 1.5, -0.7), Vector3(-2.7, 0.70, 0.5),
				Vector3(-3.9, 0.48, 1.0), Vector3(-5.3, 0.46, 0.9), Vector3(-6.0, 0.46, 1.8), Vector3(-5.0, 0.48, 2.95), Vector3(-2.6, 0.5, 3.1)]
		"turtles":        # eine Strömung in Wellen
			return _oval(5.6, 3.85, 22, func(a: float) -> float: return 0.55 + 2.2 * pow((1.0 - cos(a)) * 0.5, 1.2) + 0.42 * sin(a * 5.0) * smoothstep(0.5, 1.2, a) * smoothstep(0.5, 1.2, TAU - a), 0.70)
		"subs":           # über den Hang, hinab in die Höhle, am Schatz vorbei
			return [Vector3(0, 0.45, 3.0), Vector3(3.2, 0.45, 3.0), Vector3(5.3, 0.6, 2.4), Vector3(6.0, 1.3, 0.5), Vector3(6.0, 2.3, -1.8), Vector3(5.6, 2.4, -3.6), Vector3(4.3, 1.7, -4.5), Vector3(2.2, 0.9, -4.5), Vector3(0, 0.6, -4.45), Vector3(-2.2, 0.75, -4.45), Vector3(-4.3, 1.4, -4.4), Vector3(-5.7, 2.2, -3.3),
				Vector3(-5.9, 2.6, -1.4), Vector3(-5.0, 2.3, 0.2), Vector3(-3.9, 1.6, 1.2), Vector3(-4.3, 0.9, 2.4), Vector3(-2.9, 0.5, 3.0)]
		"zip":
			return [Vector3(0, 2.3, 3), Vector3(3.2, 2.35, 3), Vector3(5.5, 2.7, 2.2), Vector3(6.0, 3.4, 0.0), Vector3(5.8, 4.3, -2.6), Vector3(4.2, 4.9, -4.6), Vector3(1.4, 4.9, -5.0), Vector3(-1.4, 4.6, -4.6), Vector3(-3.6, 4.4, -4.9), Vector3(-5.5, 4.2, -3.8), Vector3(-6.0, 3.7, -1.4), Vector3(-5.8, 3.0, 1.0), Vector3(-4.8, 2.5, 2.7), Vector3(-2.6, 2.3, 3)]
		"bob":
			return [Vector3(0, 0.5, 3.1), Vector3(3.4, 0.5, 3.1), Vector3(5.5, 0.6, 2.5), Vector3(6.1, 1.2, 0.8), Vector3(6.1, 2.8, -1.6), Vector3(5.8, 4.3, -3.8), Vector3(4.4, 4.9, -5.1), Vector3(1.6, 4.9, -5.3), Vector3(-1.6, 4.7, -5.3), Vector3(-4.0, 4.4, -4.9), Vector3(-4.6, 4.1, -3.2), Vector3(-3.6, 3.8, -1.4), Vector3(-1.4, 3.5, 0.5), Vector3(1.4, 3.2, 0.9), Vector3(3.5, 2.9, -0.2), Vector3(4.0, 2.6, -2.2), Vector3(3.0, 2.3, -3.9), Vector3(0.2, 2.0, -4.2), Vector3(-2.8, 1.8, -4.0), Vector3(-5.4, 1.5, -3.2), Vector3(-6.1, 1.1, -1.0), Vector3(-5.9, 0.7, 1.4), Vector3(-4.6, 0.5, 2.9), Vector3(-2.4, 0.5, 3.1)]
		"comet":
			return [Vector3(0, 0.6, 3.1), Vector3(3.4, 0.6, 3.1), Vector3(5.6, 0.8, 2.3), Vector3(6.1, 1.8, 0.2), Vector3(5.9, 3.4, -2.4), Vector3(4.6, 4.8, -4.6), Vector3(1.8, 5.4, -5.2), Vector3(-1.4, 5.0, -5.0), Vector3(-3.4, 4.2, -3.6), Vector3(-3.4, 3.8, -1.6), Vector3(-1.8, 4.1, 0.2), Vector3(0.8, 4.4, 0.9), Vector3(3.0, 4.0, 0.0), Vector3(3.5, 3.3, -2.0), Vector3(2.2, 2.9, -3.9), Vector3(-0.6, 3.0, -4.3), Vector3(-3.6, 2.8, -4.9), Vector3(-5.6, 2.2, -4.0), Vector3(-6.1, 1.6, -1.6), Vector3(-5.9, 1.0, 1.0), Vector3(-4.8, 0.65, 2.7), Vector3(-2.5, 0.6, 3.1)]
		"cycle": return _oval(6.0, 2.9, 20, func(a: float) -> float: return 0.95 + 3.1 * pow((1.0 - cos(a)) * 0.5, 0.8) + 0.25 * sin(a * 4.0) * (1.0 - cos(a)) * 0.5, 0.7)
	return []


func _build(c: Array) -> RidePath:
	var raw := PackedVector3Array()
	var m := c.size()
	for i in m:
		var a: Vector3 = c[(i - 1 + m) % m]
		var b: Vector3 = c[i]
		var d: Vector3 = c[(i + 1) % m]
		var e: Vector3 = c[(i + 2) % m]
		for j in 16:
			raw.push_back(b.cubic_interpolate(d, a, e, j / 16.0))
	return _even(raw)


## Gleichmäßig nach Länge abtasten.
func _even(raw: PackedVector3Array) -> RidePath:
	p.clear()
	var cum := PackedFloat32Array([0.0])
	for i in raw.size():
		cum.push_back(cum[i] + raw[i].distance_to(raw[(i + 1) % raw.size()]))
	length = cum[raw.size()]
	var k := 0
	for i in n:
		var s := length * i / n
		while cum[k + 1] < s:
			k += 1
		p.push_back(raw[k].lerp(raw[(k + 1) % raw.size()], (s - cum[k]) / maxf(0.0001, cum[k + 1] - cum[k])))
	return self


# --- Verlängern ----------------------------------------------------------------------
# Eine verlängerte Bahn ist hinten wirklich offen: Zwischen den Stellen cut.x und cut.y fehlt das alte Gleis (Modell <id>_tail),
# dafür führt die eigene Strecke dort geradeaus nach hinten hinaus und kommt an der anderen Ecke gerade wieder herein.

## Hier bleibt das Rückstück mit seinem Tunnel stehen, aufgetrennt wird nur die Ecke davor.
const CORNER := {"train": 3.9, "subs": 4.6}
## Bahnen, die man verlängern kann, und wie tief ihre Grundfläche ist (Felder zu 2 m).
const DEEP := {"flume": 6, "raft": 6, "mouse": 6, "train": 6, "cycle": 5, "caravan": 5, "pyramid": 6, "oasis": 6, "bob": 6, "husky": 5, "ape": 6, "croc": 6, "falls": 6, "storm": 6, "drake": 6, "comet": 6, "moby": 6, "turtles": 6, "subs": 6, "trex": 6, "lavaboat": 6, "toytrain": 6, "cocoaride": 6, "ghosttrain": 6, "slimetub": 6, "raptors": 5}
static var _cuts := {}
static var _leads := {}

## x und y: Stellen auf der Bahn, dazwischen wird aufgetrennt. (0, 0) = geht bei dieser Bahn nicht.
static func cut(id: String) -> Vector2:
	if _cuts.has(id):
		return _cuts[id]
	var o := Vector2.ZERO
	if DEEP.has(id):
		var r := of(id)
		var far := INF
		var back := 0.0                    # hinterste Stelle
		for i in r.n:
			if r.p[i].z < far:
				far = r.p[i].z
				back = r.length * i / r.n
		# rechts geht es nach hinten (-Z): die letzte Stelle vor der Kurve, an der das fast genau stimmt
		var best := -INF
		var s := back
		while s > 0.0:
			s -= 0.05
			var d := -r.flat(s).z
			if d > best:
				best = d
				o.x = s
			if best > 0.985 or best > 0.8 and d < best - 0.05:
				break
		# links kommt sie wieder nach vorn (+Z)
		best = -INF
		s = back
		while s < r.length:
			s += 0.05
			var d := r.flat(s).z
			if d > best:
				best = d
				o.y = s
			if best > 0.985 or best > 0.7 and d < best - 0.05:
				break
		if CORNER.has(id):
			s = o.x
			while r.flat(s).x > -0.97:
				s += 0.05
			o.y = s
	_cuts[id] = o
	return o


## Vier Stellen am Übergang, in den Koordinaten der Bahn: [Ort, Richtung] für Hinaus am Gleis, Hinaus hinter dem Gebäude, Herein dahinter, Herein am Gleis.
static func leads(id: String) -> Array:
	if _leads.has(id):
		return _leads[id]
	var r := of(id)
	var c := cut(id)
	var edge := -float(DEEP[id]) - 0.6      # hinter der Grundfläche, ein Feld ist 2 m
	var o := []
	for k in 2:
		var s := c[k]
		var at := r.pos(s)
		var d := r.at(s).basis.z
		var g := -1.0 if k == 0 else 1.0                # hinaus nach -Z, herein nach +Z
		var way := at.z - edge
		var x := at.x - g * d.x / maxf(0.5, absf(d.z)) * way * 0.4
		if k == 1 and CORNER.has(id):
			x = CORNER[id]
		var dy := d.y / maxf(0.5, Vector2(d.x, d.z).length())
		var y := maxf(minf(at.y, 0.9), at.y + (dy if k == 0 else -dy) * way * 0.6)
		var e := [Vector3(x, y, edge), Vector3(0, clampf(dy, -0.5, 0.5) * 0.35, g).normalized()]
		o.append_array([[at, d], e] if k == 0 else [e, [at, d]])
	_leads[id] = o
	return o


## Steht hier etwas der eigenen Strecke im Weg? Bäume und Büsche an dieser Stelle gehören zum Rückstück und gehen mit ihm.
static func lane(id: String, x: float, z: float, wide := 1.7) -> bool:
	if cut(id) == Vector2.ZERO:
		return false
	var l := leads(id)
	for k in 2:
		var a: Vector3 = l[k * 3][0]
		var b: Vector3 = l[1 + k][0]
		if Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(a.x, a.z), Vector2(b.x, b.z)).distance_to(Vector2(x, z)) < wide:
			return true
	return false


## Dieselbe Bahn mit der eigenen Strecke an der Stelle des alten Rückstücks.
static func with(id: String, extra: PackedVector3Array) -> RidePath:
	var o := of(id)
	var c := cut(id)
	var raw := PackedVector3Array()
	var s := 0.0
	while s < c.x - 0.1:
		raw.push_back(o.pos(s))
		s += 0.2
	raw.append_array(extra)
	s = c.y + 0.2
	while s < o.length:
		raw.push_back(o.pos(s))
		s += 0.2
	var r := RidePath.new()
	r.n = maxi(220, int(raw.size() * 1.2))
	return r._even(raw)


var only: Array = []               ## [[von, bis], …]: nur diese Stücke zeichnen. Leer = alles
var open := false                  ## gerades Musterstück nach +Z
var pick := -1                     ## nur diese eine Nummer zeichnen (Musterstütze, steht dann im Ursprung)
var zero := 0.0

func part(ranges: Array) -> RidePath:
	var r := RidePath.new()
	r.n = n
	r.p = p
	r.length = length
	r.only = ranges
	return r


static func straight(l: float, y := 0.0) -> RidePath:
	var r := RidePath.new()
	r.open = true
	r.length = l
	r.n = ceili(l / 0.4)
	for i in r.n:
		r.p.push_back(Vector3(0, y, l * i / r.n))
	r.only = [[0.0, l]]
	return r


func has(s: float) -> bool:
	if only.is_empty():
		return true
	for e: Array in only:
		for k in 2:
			if s + k * length >= float(e[0]) - 0.001 and s + k * length < float(e[1]) - 0.001:
				return true
		if open:
			break
	return false


## 0 an den offenen Enden, 1 ab einem Meter davon. Damit laufen bunte Flüssigkeiten dort in ihrer Grundfarbe zusammen.
func calm(q: Vector3) -> float:
	var d := INF
	for e: Array in only:
		for s: float in e:
			d = minf(d, Vector2(q.x, q.z).distance_to(Vector2(pos(s).x, pos(s).z)) if not open else absf(q.z - s))
	return smoothstep(0.9, 2.0, d) if not open else smoothstep(0.0, 1.1, d)


## Nummern j aller Stellen j * step + off, die gezeichnet werden.
func marks(step: float, off := 0.0) -> Array[int]:
	var o: Array[int] = []
	if pick >= 0:
		zero = pick * step + off
		return [pick]
	for j in ceili(length / step - 0.02) if open else int(length / step + 0.001):
		if has(fposmod(j * step + off, length)):
			o.push_back(j)
	return o


## Richtung in der Ebene.
func flat(s: float) -> Vector3:
	var d := pos(s + 0.12) - pos(s - 0.12)
	d.y = 0.0
	return d.normalized()


const POST_H := [3.0, 8.0]        ## so hoch sind die beiden Musterstützen

## Gleis einer Bahn zeichnen: draw(kit, bahn) für alles, was mitläuft, posts(kit, bahn) für die Stützen.
## Es entstehen <id>_base ohne und <id>_tail mit dem Rückstück, dazu ein gerades Muster und zwei Stützen für eigene Strecken.
## Zurück kommt das Rückstück (für Bäume, die dort im Weg stehen).
static func lay(o: Dictionary, id: String, k: MeshKit, draw: Callable, posts := Callable(), chunk := 6.0) -> MeshKit:
	var r := of(id)
	var c := cut(id)
	if c == Vector2.ZERO:
		draw.call(k, r)
		if posts.is_valid():
			posts.call(k, r)
		return k
	var t := MeshKit.new()
	for q: Array in [[k, r.part([[c.y, r.length + c.x]])], [t, r.part([[c.x, c.y]])]]:
		draw.call(q[0], q[1])
		if posts.is_valid():
			posts.call(q[0], q[1])
	o[id + "_tail"] = t
	var m := MeshKit.new()
	draw.call(m, straight(chunk))
	o[id + "_piece"] = m
	m = MeshKit.new()                      # dasselbe hoch über dem Boden, dort fällt weniger Schatten darauf
	draw.call(m, straight(chunk))
	o[id + "_piecehi"] = m
	if posts.is_valid():
		for i in 2:
			m = MeshKit.new()
			var one := straight(chunk, POST_H[i])
			one.pick = 2 + i
			posts.call(m, one)
			if m.v.size() > 0:
				o["%s_post%d" % [id, i]] = m
	return t


func pos(s: float) -> Vector3:
	if open:
		return Vector3(0, p[0].y, s - zero)
	var f := fposmod(s, length) / length * n
	var i := int(f) % n
	return p[i].lerp(p[(i + 1) % n], f - floorf(f))


## Lage eines Fahrzeugs, +Z zeigt nach vorne.
func at(s: float, bank := 0.0) -> Transform3D:
	var o := pos(s)
	var f := (pos(s + 0.25) - pos(s - 0.25)).normalized()
	var r := Vector3.UP.cross(f).normalized()
	var u := f.cross(r)
	var b := Basis(r, u, f)
	return Transform3D(b * Basis(Vector3.BACK, bank), o)


func slope(s: float) -> float:
	return (pos(s + 0.3).y - pos(s - 0.3).y) / 0.6


func turn(s: float) -> float:
	var a := pos(s) - pos(s - 0.6)
	var b := pos(s + 0.6) - pos(s)
	return angle_difference(atan2(a.x, a.z), atan2(b.x, b.z))


# --- Modellhilfen ------------------------------------------------------------------

## Querschnitt (x quer, y hoch) entlang der Bahn ziehen.
func ribbon(k: MeshKit, section: Array, step := 1) -> void:
	for i in section.size() - 1:
		var a: Vector2 = section[i]
		var b: Vector2 = section[i + 1]
		var d := (b - a).normalized()
		for e: Array in (only if not only.is_empty() else [[0.0, length]]):
			var first := k.v.size()
			var cnt := maxi(1, ceili((float(e[1]) - float(e[0])) / (length / n * step) - 0.01))
			for j in cnt + 1:
				var t := at(lerpf(e[0], e[1], float(j) / cnt))
				var r := Vector3(t.basis.x.x, 0, t.basis.x.z).normalized()
				var nn := r * -d.y + Vector3.UP * d.x
				k._vert(t.origin + r * a.x + Vector3.UP * a.y, nn)
				k._vert(t.origin + r * b.x + Vector3.UP * b.y, nn)
			k._grid(first, 2, cnt + 1)


## Linie neben der Bahn: off(s) = Versatz quer (x) und hoch (y).
func line(k: MeshKit, off: Callable, radius: float, sides := 6, step := 0.0) -> void:
	for e: Array in (only if not only.is_empty() else [[0.0, length]]):
		var ds := step if step > 0.0 else 0.4 if open else length / 110.0
		var cnt := maxi(1, ceili((float(e[1]) - float(e[0])) / ds - 0.01))
		var pts := []
		for j in cnt + 1:
			var s := lerpf(e[0], e[1], float(j) / cnt)
			var t := at(s)
			var q: Vector2 = off.call(s)
			pts.push_back(t.origin + t.basis.x * q.x + Vector3.UP * q.y)
		k.tube(pts, radius, sides, false)


func rails(k: MeshKit, gauge: float, c1: Color, c2: Color, ties := 1.0) -> void:
	for s: float in [-1.0, 1.0]:
		line(k.paint(c1, 0.6), func(_s: float) -> Vector2: return Vector2(s * gauge, 0), 0.06)
	if ties > 0.0:
		for j in marks(ties):
			var t := at(j * ties)
			k.paint(c2, 0.3).rod(t * Vector3(-gauge - 0.08, -0.07, 0), t * Vector3(gauge + 0.08, -0.07, 0), 0.05, 5)


func posts(k: MeshKit, c1: Color, c2: Color, every := 2.6, min_y := 0.9, r := 0.13) -> void:
	for j in marks(every):
		var o := pos(j * every)
		if o.y < min_y:
			continue
		var h := 0.0
		var i := 0
		while h < o.y - 0.12:
			var l := minf(0.7, o.y - 0.12 - h)
			k.paint(c1 if i % 2 == 0 else c2, 0.4).push(Vector3(o.x, h, o.z)).cyl(r, l + 0.005, 0.002, 9).pop()
			h += 0.7
			i += 1
