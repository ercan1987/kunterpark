class_name TrackJudge
extends RefCounted
## Bewertet eine selbst gebaute Strecke. Nur eine wirklich gute Bahn macht viel Spaß: Sie braucht einen großen Berg,
## verschiedene Hügel, Kurven in beide Richtungen, Schwung bis zum Schluss und keine langweiligen oder ruppigen Stellen.
## 100 Punkte gibt es nur, wenn alles stimmt. Der Zauberstab baut brauchbare, aber keine tollen Bahnen.

const GRADES := [[101.0, "Legendär!"], [85.0, "Weltklasse!"], [70.0, "Super Bahn!"], [52.0, "Macht Spaß"], [34.0, "Geht so"], [0.0, "Langweilig"]]


static func grade(fun: float) -> String:
	for g: Array in GRADES:
		if fun >= float(g[0]):
			return g[1]
	return "Langweilig"


static func rate(t: CoasterTrack) -> void:
	t.parts.clear()
	t.faults.clear()
	t.spots.clear()
	var cnt := t.pos.size()
	var ds := t.length / cnt
	var from := int(t._st / ds) + 1
	var to := cnt - int(9.0 / ds)          # die Einfahrt in den Bahnhof zählt nicht mit
	var m := _measure(t, from, to, ds)
	match t.kind:
		"mono": _mono(t, m)
		"river": _river(t, m)
		_: _coaster(t, m)
	var sum := 0.0
	for p: Array in t.parts:
		sum += float(p[1])
	for f: Array in t.faults:
		sum -= float(f[1])
	# sehr kurze Bahnen sind vorbei, bevor es lustig wird
	var least: float = {"mono": 80.0, "river": 80.0}.get(t.kind, 100.0)
	t.fun = clampf(sum * clampf(t.length / least, 0.35, 1.0), 6.0, 100.0)
	# Himmelhoch zieht Besucher an: bis zu 20 Punkte über 100 hinaus, aber nur, wenn die Bahn auch sonst gut ist
	if t.max_h > 15.0 and t.kind != "mono":
		t.fun += minf(20.0, (t.max_h - 15.0) * 0.75) * _part(t.fun, 40.0, 85.0)


## Anteil zwischen a (nichts) und b (alles).
static func _part(v: float, a: float, b: float) -> float:
	return clampf((v - a) / (b - a), 0.0, 1.0)


static func _measure(t: CoasterTrack, from: int, to: int, ds: float) -> Dictionary:
	var cnt := t.pos.size()
	# Abfahrten: vom Gipfel bis ins nächste Tal
	var falls: Array[float] = []
	var peak := t.pos[from].y
	var low := peak
	var down := false
	for i in range(from, to):
		var y := t.pos[i].y
		if t.in_loop[i]:
			continue
		if not down:
			peak = maxf(peak, y)
			if y < peak - 0.9:
				down = true
				low = y
		else:
			low = minf(low, y)
			if y > low + 0.9:
				falls.push_back(peak - low)
				down = false
				peak = y
	if down:
		falls.push_back(peak - low)
	falls = falls.filter(func(f: float) -> bool: return f >= 1.8)
	# Kurven: so lange es in eine Richtung geht, ist es eine Kurve
	var left := 0
	var right := 0
	var yaw := 0.0
	var steep := 0.0
	var air := 0.0
	var turned := PackedFloat32Array()
	turned.resize(cnt)
	var hard := PackedByteArray()
	hard.resize(cnt)
	for i in range(from, to):
		var a := t.tan_[(i - 2 + cnt) % cnt]
		var b := t.tan_[(i + 2) % cnt]
		var v := minf(t.vel[i], CoasterTrack.CALM)
		steep = maxf(steep, -asin(clampf(t.tan_[i].y, -1.0, 1.0))) if not t.in_loop[i] else steep
		if t.in_loop[i]:
			continue
		var h := Vector2(a.x, a.z).angle_to(Vector2(b.x, b.z))
		turned[i] = h / 4.0
		if signf(h) != signf(yaw) and absf(h) > 0.02:
			if absf(yaw) > 0.8:
				if yaw > 0.0:
					right += 1
				else:
					left += 1
			yaw = 0.0
		yaw += h / 4.0
		var side := absf(h) / (4.0 * ds) * v * v / 9.8
		var press := 1.0 + (asin(clampf(b.y, -1.0, 1.0)) - asin(clampf(a.y, -1.0, 1.0))) / (4.0 * ds) * v * v / 9.8
		if press < 0.45 and press > -1.2:
			air += ds / v
		if side > 2.6 or press > 5.0 or press < -1.8:
			hard[i] = 1
	if absf(yaw) > 0.8:
		if yaw > 0.0:
			right += 1
		else:
			left += 1
	# Langweilig: über zwölf Meter weder Kurve noch Hügel. Lifte zählen nur beim ersten Berg nicht.
	var win := int(6.0 / ds)
	var dull := 0
	var run := 0
	var chains := 0
	var chain := false
	var first_top := from
	for i in range(from, to):
		if t.pos[i].y >= t.max_h - 0.4:
			first_top = i
			break
	var rough := 0
	var last_rough := -99
	for i in range(from, to):
		var is_lift := t.lift[i] == 1
		if is_lift and not chain and i > first_top + win:
			chains += 1
			t.spots.push_back([i, "slow"])
		chain = is_lift or chain and i % 6 != 0
		if hard[i] and i - last_rough > win:
			rough += 1
			last_rough = i
			t.spots.push_back([i, "rough"])
		if t.in_loop[i] or i < first_top and is_lift or i - win < from or i + win >= to:
			run = 0
			continue
		var bend := 0.0
		var lo := INF
		var hi := -INF
		for k in range(i - win, i + win + 1, 2):
			bend += absf(turned[k]) * 2.0
			lo = minf(lo, t.pos[k].y)
			hi = maxf(hi, t.pos[k].y)
			if t.in_loop[k]:
				bend += 1.0
		if bend < 0.4 and hi - lo < 1.3:
			dull += 1
			run += 1
			if run == 4 or run > 4 and (run - 4) % (win * 3) == 0:
				t.spots.push_back([i, "dull"])
		else:
			run = 0
	# Überkreuzungen: Die Strecke fährt über sich selbst hinweg
	var cross := 0
	var last_x := -99
	var grid := {}
	for i in range(from, to):
		var c := Vector2i(floori(t.pos[i].x / 1.5), floori(t.pos[i].z / 1.5))
		if grid.has(c) and i - int(grid[c]) > int(14.0 / ds) and absf(t.pos[int(grid[c])].y - t.pos[i].y) > 1.8 and i - last_x > win and not t.in_loop[i]:
			cross += 1
			last_x = i
		if not grid.has(c):
			grid[c] = i
	return {"falls": falls, "left": left, "right": right, "steep": rad_to_deg(steep), "air": air, "dull": float(dull) / maxf(1.0, to - from), "chains": chains, "rough": rough, "cross": cross}


## Hügel nach dem größten: Jeder weitere zählt, aber gleich hohe hintereinander sind langweilig.
static func _hills(falls: Array[float], full: float, need: float) -> float:
	var rest: Array[float] = falls.duplicate()
	rest.erase(falls.max() if not falls.is_empty() else 0.0)
	var got := 0.0
	var before := -9.0
	for f in rest:
		got += minf(1.0, f / full) * (0.35 if absf(f - before) < 0.7 else 1.0)
		before = f
	return clampf(got / need, 0.0, 1.0)


static func _coaster(t: CoasterTrack, m: Dictionary) -> void:
	var falls: Array[float] = m.falls
	var big: float = falls.max() if not falls.is_empty() else 0.0
	var turns := minf(m.left, 3) + minf(m.right, 3)
	t.parts = [
		["Großer Berg", 22.0 * _part(big, 4.0, 12.0) * (0.6 + 0.4 * _part(m.steep, 22.0, 42.0)), 22.0, "Zieh den höchsten Berg noch höher und lass ihn steil bis unten fallen."],
		["Hügel", 20.0 * _hills(falls, 5.0, 3.4), 20.0, "Bau nach dem großen Berg mehr Hügel ein, jeden anders hoch."],
		["Kurven", 15.0 * _part(turns, 1.0, 6.0) * (1.0 if m.left > 0 and m.right > 0 else 0.5), 15.0, "Mehr Kurven, mal links und mal rechts herum."],
		["Loopings", 14.0 * [0.0, 0.6, 0.9, 1.0][mini(3, t.loops)], 14.0, "Ein Looping macht alle glücklich. Zwei sind noch besser."],
		["Kribbeln im Bauch", 12.0 * _part(m.air, 0.3, 3.0), 12.0, "Fahr schneller über die Kuppen, dann hebt es alle kurz aus dem Sitz."],
		["Länge", 10.0 * _part(t.length, 90.0, 230.0), 10.0, "Die Bahn darf ruhig länger sein."],
		["Überkreuzung", 7.0 * _part(m.cross, 0.0, 2.0), 7.0, "Führ die Strecke unter oder über sich selbst hindurch."],
	]
	_faults(t, m, 60.0, 7.0, 6.0)


static func _river(t: CoasterTrack, m: Dictionary) -> void:
	var falls: Array[float] = m.falls
	var big: float = falls.max() if not falls.is_empty() else 0.0
	t.parts = [
		["Große Rutsche", 34.0 * _part(big, 2.5, 7.5), 34.0, "Der größte Platscher braucht einen höheren Berg."],
		["Platscher", 24.0 * _hills(falls, 3.0, 2.0), 24.0, "Bau noch eine zweite und dritte Rutsche ein, jede anders hoch."],
		["Kurven", 22.0 * _part(minf(m.left, 3) + minf(m.right, 3), 1.0, 5.0) * (1.0 if m.left > 0 and m.right > 0 else 0.5), 22.0, "Lass den Fluss sich schlängeln, mal links und mal rechts herum."],
		["Länge", 12.0 * _part(t.length, 80.0, 190.0), 12.0, "Die Fahrt darf ruhig länger sein."],
		["Überkreuzung", 8.0 * _part(m.cross, 0.0, 1.0), 8.0, "Führ den Kanal einmal unter sich selbst hindurch."],
	]
	_faults(t, m, 40.0, 5.0, 4.0)


static func _mono(t: CoasterTrack, m: Dictionary) -> void:
	var falls: Array[float] = m.falls
	t.parts = [
		["Aussicht", 28.0 * _part(t.max_h, 3.0, 8.5), 28.0, "Von weiter oben sieht man mehr vom Park."],
		["Auf und ab", 18.0 * _hills(falls + ([99.0] as Array[float]), 2.0, 3.0), 18.0, "Fahr mal hoch und mal tief, das ist spannender."],
		["Kurven", 24.0 * _part(minf(m.left, 4) + minf(m.right, 4), 1.0, 6.0) * (1.0 if m.left > 0 and m.right > 0 else 0.5), 24.0, "Mehr Kurven, mal links und mal rechts herum."],
		["Länge", 20.0 * _part(t.length, 80.0, 230.0), 20.0, "Eine längere Runde zeigt mehr vom Park."],
		["Überkreuzung", 10.0 * _part(m.cross, 0.0, 1.0), 10.0, "Führ die Bahn einmal über sich selbst hinweg."],
	]
	_faults(t, m, 45.0, 0.0, 6.0)


static func _faults(t: CoasterTrack, m: Dictionary, flat: float, chain: float, rough: float) -> void:
	var d := maxf(0.0, float(m.dull) - 0.06) * flat
	if d >= 1.0:
		t.faults.push_back(["Langweilige Stellen", minf(d, 25.0), "Bei den müden Gesichtern passiert nichts. Mach dort eine Kurve oder einen Hügel."])
	if chain > 0.0 and m.chains > 0:
		t.faults.push_back(["Zu wenig Schwung", minf(m.chains * chain, 21.0), "Bei der Schnecke bleibt der Zug fast stehen. Mach den Hügel dort niedriger."])
	if m.rough > 0:
		t.faults.push_back(["Zu ruppig", minf(m.rough * rough, 30.0), "Beim grünen Gesicht rüttelt es zu stark. Mach die Kurve weiter oder den Knick sanfter."])


## Was hilft am meisten? Erst die Abzüge, dann die Punkte mit der größten Lücke.
static func tips(t: CoasterTrack, n := 2) -> Array:
	var l := []
	for f: Array in t.faults:
		l.push_back([float(f[1]) * 1.2, f[2]])
	for p: Array in t.parts:
		l.push_back([float(p[2]) - float(p[1]), p[3]])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	return l.filter(func(e: Array) -> bool: return e[0] >= 2.0).slice(0, n).map(func(e: Array) -> String: return e[1])
