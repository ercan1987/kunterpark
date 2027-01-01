class_name CoasterTrack
extends RefCounted
## Rechnet aus ein paar Punkten eine geschlossene, glatte Strecke mit Schräglage,
## Loopings und passendem Tempo. Ein zu langsamer Zug bekommt automatisch Lift
## oder Turbo, damit jede gebaute Bahn auch wirklich fährt.

const DS := 0.5
const STATION_Z := -1.6        ## Gleis im Bahnhof, relativ zur Bauteilmitte
const TRACK_Y := 0.9
const LOOP_R := 2.7
const CLEAR := 2.7            ## ab dieser Höhe passt ein Weg darunter

var pos := PackedVector3Array()
var up := PackedVector3Array()
var tan_ := PackedVector3Array()
var vel := PackedFloat32Array()
var draft := false                ## nur zum Vergleichen gezeichnet, etwa vom Zauberstab: ohne das schnelle Tempo
var in_loop := PackedByteArray()
var lift := PackedByteArray()
var bad := PackedByteArray()
var length := 0.0
var bad_count := 0
var soft := {}                 ## Bäume und andere kleine Deko, die dieser Strecke Platz machen
var loop_r := PackedFloat32Array()    ## Halbmesser der Loopings, in der Reihenfolge der Strecke
var kink := 0.0                ## schärfster Knick in Grad je halbem Meter
var loose := false             ## im Baukasten: der Rückweg ist noch nicht gelegt und bleibt grau
var max_h := 0.0
var max_v := 0.0
var top_v := 0.0                ## so schnell fährt der Zug wirklich
var loops := 0
var drops := 0
var fun := 50.0
var parts: Array = []          ## Urteil je Punkt: [Name, erreicht, möglich, Tipp], siehe TrackJudge
var faults: Array = []         ## Abzüge: [Name, Punkte, Tipp]
var spots: Array = []          ## Stellen zum Verbessern: [Index, "dull" | "rough" | "slow"]
var way := PackedVector3Array() ## nur Zusatzstrecke: ihre genaue Linie vom offenen Ende bis zum anderen
var way_in := Vector3.RIGHT
var way_out := Vector3.RIGHT
var _floor := {}               ## siehe floor_map()
var _box := AABB()
var vox := {}                  ## Würfel -> Stelle der Strecke, aus der letzten Prüfung
var walls: Clearance
var duration := 20.0
var style := "coaster"         ## Schlüssel in Coaster.SKIN
var kind := "coaster"          ## wie sie sich fährt: coaster, mono oder river
var high := TRACK_Y            ## Schienenhöhe im Bahnhof
var drop := 0.0                ## so weit hängen die Wagen unter der Schiene
var low_y := 0.6
var launch := false            ## Katapultstart
var easy := false              ## gemütlich: fährt nie richtig schnell
var extra := false             ## Zusatzstrecke an einer festen Bahn
var own_top := 5.6             ## so hoch muss die Strecke über das eigene Gebäude hinweg
var spots_for_posts: Array = [] ## [Ort, Richtung] der Stützen, wenn TrackLook sie zeichnet
var _st := 10.0                ## Länge des Bahnhofs
var old_line := false         ## Linie wie bis Ende 2026: nur für alte Strecken, denen sonst etwas im Weg stünde
var seg := PackedInt32Array()  ## zu welchem Abschnitt gehört die Stelle (0 = Bahnhof, 1 = bis Punkt 0 …)


func _init(s := "coaster") -> void:
	style = s
	kind = Coaster.skin_for(s).get("kind", s)
	if CoasterTypes.has(s):
		var t: Dictionary = CoasterTypes.T[s]
		high = float(t.get("y", TRACK_Y))
		drop = float(t.get("drop", 0.0))
		low_y = float(t.get("floor", 1.4)) - 0.8
		launch = t.get("launch", false)
		easy = t.get("easy", false)
	if s.begins_with("ext_"):
		extra = true
		own_top = float(Catalog.item(s.substr(4)).h) + 0.6


func station() -> int:
	return int(_st / DS)


static func entry(xf: Transform3D, y := TRACK_Y) -> Vector3:
	return xf * Vector3(-5.0, y, -1.6)


static func exit(xf: Transform3D, y := TRACK_Y) -> Vector3:
	return xf * Vector3(5.0, y, -1.6)


func build(xf: Transform3D, pts: Array) -> CoasterTrack:
	var fwd := (xf.basis * Vector3.RIGHT).normalized()
	var k: Array[Vector3] = []
	var d: Array[Vector3] = []
	var is_loop: Array[bool] = [false, false]
	if extra:                              # die feste Bahn ist hinten offen: hier hinaus und dort wieder herein
		var l := RidePath.leads(style.substr(4))
		for e: Array in [l[3], l[0], l[1]]:
			k.push_back(xf * (e[0] as Vector3))
			d.push_back((xf.basis * (e[1] as Vector3)).normalized())
		is_loop.push_back(false)
	else:
		k = [entry(xf, high), exit(xf, high)]
		d = [fwd, fwd]
	_st = k[0].distance_to(k[1])
	var ground := minf(low_y, minf(k[0].y, k[1].y))
	var own := k.size()
	for q: Dictionary in pts:
		k.push_back(q.p)
		d.push_back(Vector3.ZERO)
		is_loop.push_back(q.loop)
	if extra:
		var e: Array = RidePath.leads(style.substr(4))[2]
		k.push_back(xf * (e[0] as Vector3))
		d.push_back((xf.basis * (e[1] as Vector3)).normalized())
		is_loop.push_back(false)
	var n := k.size()
	for i in range(own, own + pts.size()):
		var a := (k[i] - k[i - 1]).normalized()
		var b := (k[(i + 1) % n] - k[i]).normalized()
		var t := a + b
		if t.length() < 0.15:
			t = a.cross(Vector3.UP)
		if is_loop[i]:
			t.y = 0.0
			if t.length() < 0.1:
				t = fwd
		d[i] = t.normalized()
	# grobe Abtastung
	var raw := PackedVector3Array()
	var rup := PackedVector3Array()
	var rseg := PackedInt32Array()
	loops = is_loop.count(true)
	loop_r.clear()
	if old_line:
		_draw_old(k, d, is_loop, ground, raw, rup, rseg)
	else:
		_draw(k, d, is_loop, own, pts.size(), raw, rup, rseg)
	if extra:
		way = PackedVector3Array()
		for i in raw.size():
			if rseg[i] > 0:
				way.push_back(raw[i])
				rseg[i] = clampi(rseg[i] - 1, 1, pts.size() + 1)
		way.push_back(k[0])
		way_in = d[0]
		way_out = d[1]
	# gleichmäßig neu abtasten
	var cum := PackedFloat32Array([0.0])
	var rn := raw.size()
	for i in rn:
		cum.push_back(cum[i] + raw[i].distance_to(raw[(i + 1) % rn]))
	length = cum[rn]
	var cnt := maxi(8, int(length / DS))
	pos.resize(cnt)
	up.resize(cnt)
	tan_.resize(cnt)
	vel.resize(cnt)
	in_loop.resize(cnt)
	lift.resize(cnt)
	bad.resize(cnt)
	seg.resize(cnt)
	var ri := 0
	for i in cnt:
		var s := length * i / cnt
		while ri < rn - 1 and cum[ri + 1] < s:
			ri += 1
		var f := (s - cum[ri]) / maxf(0.0001, cum[ri + 1] - cum[ri])
		pos[i] = raw[ri].lerp(raw[(ri + 1) % rn], f)
		var u := rup[ri]
		in_loop[i] = 1 if u != Vector3.ZERO else 0
		up[i] = u.lerp(rup[(ri + 1) % rn], f) if u != Vector3.ZERO and rup[(ri + 1) % rn] != Vector3.ZERO else u
		lift[i] = 0
		bad[i] = 0
		seg[i] = rseg[ri]
	for i in cnt:
		tan_[i] = (pos[(i + 1) % cnt] - pos[(i - 1 + cnt) % cnt]).normalized()
	if extra:
		pos[station()] = k[1]
		tan_[station()] = d[1]
		tan_[0] = d[0]
	kink = 0.0
	for i in cnt:
		kink = maxf(kink, rad_to_deg(tan_[i].angle_to(tan_[(i + 1) % cnt])))
	_speeds(cnt)
	_bank(cnt)
	TrackJudge.rate(self)
	if not draft:                            # bewertet wird immer gleich, gefahren wird mit echter Physik, ruhig oder schnell
		_drive(cnt, Ride.wild)
	return self

## Die Linie von früher: eine Kurve im Raum von Punkt zu Punkt. Sie konnte an engen Stellen Kringel schlagen.
func _draw_old(k: Array[Vector3], d: Array[Vector3], is_loop: Array[bool], ground: float, raw: PackedVector3Array, rup: PackedVector3Array, rseg: PackedInt32Array) -> void:
	var n := k.size()
	for i in n:
		var p0 := k[i]
		var d0 := d[i]
		if is_loop[i]:
			var side := d0.cross(Vector3.UP).normalized()
			var nx := k[(i + 1) % n]
			if side.dot(nx - p0) < 0.0:
				side = -side
			for j in 40:
				var a := TAU * j / 40.0
				raw.push_back(p0 + d0 * sin(a) * LOOP_R + Vector3.UP * (1.0 - cos(a)) * LOOP_R + side * 1.5 * j / 40.0)
				rup.push_back((-d0 * sin(a) + Vector3.UP * cos(a)).normalized())
				rseg.push_back(i)
			p0 += side * 1.5
		var p1 := k[(i + 1) % n]
		var d1 := d[(i + 1) % n]
		var l := p0.distance_to(p1)
		var steps := maxi(6, int(l * 2.5))
		for j in steps:
			var t := float(j) / steps
			if extra and i == 0:           # das alte Rückstück, davon ist nichts zu sehen
				raw.push_back(p0.lerp(p1, t))
				rup.push_back(Vector3.ZERO)
				rseg.push_back(0)
				continue
			var t2 := t * t
			var t3 := t2 * t
			var p := p0 * (2 * t3 - 3 * t2 + 1) + d0 * l * (t3 - 2 * t2 + t) + p1 * (-2 * t3 + 3 * t2) + d1 * l * (t3 - t2)
			p.y = maxf(p.y, ground)
			raw.push_back(p)
			rup.push_back(Vector3.ZERO)
			rseg.push_back(i)


## Die saubere Linie: Der Grundriss ist eine runde Kurve durch alle Punkte, die Höhe läuft darüber ohne Überschwingen mit.
## Weil es am Boden immer vorwärts geht, kann sich die Strecke nicht in sich verdrehen, auch nicht an steilen Abfahrten.
func _draw(k: Array[Vector3], d: Array[Vector3], is_loop: Array[bool], own: int, much: int, raw: PackedVector3Array, rup: PackedVector3Array, rseg: PackedInt32Array) -> void:
	var n := k.size()
	var fix := PackedInt32Array()
	# Richtung im Grundriss: wie der Kreis durch drei Nachbarpunkte
	for i in range(own, own + much):
		var a := _flat(k[i] - k[i - 1])
		var b := _flat(k[(i + 1) % n] - k[i])
		var t := a / maxf(a.length_squared(), 0.01) + b / maxf(b.length_squared(), 0.01)
		if t.length() * minf(a.length(), b.length()) < 0.12:          # geradewegs zurück: in einem Bogen wenden
			t = a.orthogonal() if a.length() > 0.1 else Vector2(d[i - 1].x, d[i - 1].z)
			if t.dot(_flat(k[(i + 2) % n] - k[i])) < 0.0:
				t = -t
		t = t.normalized()
		d[i] = Vector3(t.x, 0, t.y)
	# erst der Grundriss Stück für Stück, dann weiß man, wie lang jedes ist
	var plans: Array[PackedVector2Array] = []
	var long := PackedFloat32Array()
	var from: Array[Vector3] = []
	var to: Array[Vector3] = []
	for i in n:
		var p0 := k[i]
		var d0 := _flat(d[i]).normalized()
		if is_loop[i]:
			var side := Vector3(-d0.y, 0, d0.x)
			if side.dot(k[(i + 1) % n] - p0) < 0.0:
				side = -side
			p0 += side * maxf(1.5, Clearance.shape(style)[0].abs().x * 2.0 + 0.9)          # Ein- und Ausfahrt des Loopings nebeneinander
		var z := (i + 1) % n
		var q := k[z]
		if _firm(i, own, n, is_loop):                     # Bahnhof, Loopings und Anschlüsse: immer erst ein Stück geradeaus
			p0 += d[i] * LEAD
		if _firm(z, own, n, is_loop) and not (extra and i == 0):
			q -= d[z] * LEAD
		if extra and i == 0:
			p0 = k[0]
		from.push_back(p0)
		to.push_back(q)
		var c := _flat(q - p0)
		var l := c.length()
		var d1 := _flat(d[(i + 1) % n]).normalized()
		var w0 := c.angle_to(d0) if l > 0.05 else 0.0
		var w1 := d1.angle_to(c) if l > 0.05 else 0.0
		var w := minf((absf(w0) + absf(w1)) * 0.5, 2.0)
		var m := l / pow(cos(w * 0.5), 2.0)                               # so wird aus gleichen Winkeln ein Kreisbogen
		if w0 * w1 > 0.0:                                                 # S-Kurve: nicht so weit ausholen
			m = lerpf(m, l * 1.1, 0.7)
		m = maxf(m, minf(absf(q.y - p0.y) * 0.4, 6.0))                    # fast senkrecht übereinander braucht es etwas Weg
		var steps := maxi(8, int(maxf(l, m) * 3.0))
		var line := PackedVector2Array()
		var sum := 0.0
		for j in steps + 1:
			var t := float(j) / steps
			var p := _flat(p0).lerp(_flat(q), t) if extra and i == 0 else _flat(p0).bezier_interpolate(_flat(p0) + d0 * m / 3.0, _flat(q) - d1 * m / 3.0, _flat(q), t)
			if j > 0:
				sum += p.distance_to(line[-1])
			line.push_back(p)
		plans.push_back(line)
		long.push_back(maxf(sum, 0.01))
	# Steigung in jedem Punkt (Fritsch-Carlson): auf Kuppen und in Tälern waagerecht, sonst sanft dazwischen
	var rise := PackedFloat32Array()
	for i in n:
		var flat := i < own or i >= own + much or is_loop[i]
		if flat:
			rise.push_back(d[i].y / maxf(0.3, _flat(d[i]).length()) if extra and not is_loop[i] else 0.0)
			continue
		var a := (k[i].y - from[i - 1].y) / long[i - 1]
		var b := (to[i].y - k[i].y) / long[i]
		rise.push_back(0.0 if a * b <= 0.0 else 3.0 * (long[i - 1] + long[i]) / ((2.0 * long[i] + long[i - 1]) / a + (long[i] + 2.0 * long[i - 1]) / b))
	for i in n:
		var p0 := k[i]
		if is_loop[i]:
			var f0 := Vector3(d[i].x, 0, d[i].z).normalized()
			var side := from[i] - d[i] * LEAD - p0
			# nach einem hohen Berg ist der Zug schneller, dann wird auch der Looping größer
			var peak := 0.0
			for q in raw:
				peak = maxf(peak, q.y)
			var big := clampf(LOOP_R + (peak - p0.y - 14.0) * 0.15, LOOP_R, 7.0)
			loop_r.push_back(big)
			var cuts := roundi(40.0 * big / LOOP_R)
			for j in cuts:
				var t := float(j) / cuts
				var a := TAU * t
				raw.push_back(p0 + f0 * sin(a) * big + Vector3.UP * (1.0 - cos(a)) * big + side * (t - sin(a) / TAU))
				rup.push_back((-f0 * sin(a) + Vector3.UP * cos(a)).normalized())
				rseg.push_back(i)
		if _firm(i, own, n, is_loop) and (i > own - 2 or not extra):
			for j in 3:
				raw.push_back(from[i] - d[i] * LEAD * (1.0 - j / 3.0))
				rup.push_back(Vector3.ZERO)
				rseg.push_back(i)
				fix.push_back(raw.size() - 1)
			fix.push_back(raw.size())
		var y0 := from[i].y
		var y1 := to[i].y
		var l := long[i]
		var line := plans[i]
		var u := 0.0
		var fine := PackedVector3Array()
		var sum := PackedFloat32Array([0.0])
		for j in line.size():
			if j > 0:
				u += line[j].distance_to(line[j - 1])
			var t := u / l
			var y := y0 * (1.0 + 2.0 * t) * (1.0 - t) * (1.0 - t) + y1 * t * t * (3.0 - 2.0 * t) + rise[i] * l * t * (1.0 - t) * (1.0 - t) - rise[(i + 1) % n] * l * t * t * (1.0 - t)
			fine.push_back(Vector3(line[j].x, y if i > 0 or not extra else lerpf(y0, y1, t), line[j].y))
			if j > 0:
				sum.push_back(sum[-1] + fine[j].distance_to(fine[j - 1]))
		var cuts := maxi(2, roundi(sum[-1] / DS))
		var at_ := 0
		for j in cuts:
			var w := sum[-1] * j / cuts
			while at_ < sum.size() - 2 and sum[at_ + 1] < w:
				at_ += 1
			raw.push_back(fine[at_].lerp(fine[at_ + 1], (w - sum[at_]) / maxf(0.0001, sum[at_ + 1] - sum[at_])))
			rup.push_back(Vector3.ZERO)
			rseg.push_back(i)
		var z := (i + 1) % n
		if _firm(z, own, n, is_loop) and (i > own - 2 or not extra):
			for j in 3:
				raw.push_back(to[i] + d[z] * LEAD * j / 3.0)
				rup.push_back(Vector3.ZERO)
				rseg.push_back(i)
				fix.push_back(raw.size() - 1)
	_iron(raw, rup, rseg, own, fix)


const LEAD := 1.5

## Ist dieser Punkt fest: Bahnhof, Looping oder Anschluss an eine feste Bahn?
func _firm(i: int, own: int, n: int, is_loop: Array[bool]) -> bool:
	return is_loop[i] or i == 0 or i == own - 1 and not extra or extra and (i == own - 1 or i == n - 1)


const TIGHT := 2.4            ## engster Bogen über Kuppen und durch Täler, in Metern
const WIDE := 3.0             ## engste Kurve im Grundriss

## Biegt die Linie wie einen Stahlstab: Knicke an den Punkten verschwinden, und wo es enger als TIGHT würde, rückt das Gleis
## lieber ein Stück vom Punkt weg. Bahnhof, Loopings und die Enden fester Bahnen bleiben, wo sie sind.
func _iron(raw: PackedVector3Array, rup: PackedVector3Array, rseg: PackedInt32Array, own: int, fix: PackedInt32Array) -> void:
	var n := raw.size()
	var hold := PackedFloat64Array()
	hold.resize(n)
	hold.fill(1.0)
	for i in fix:
		hold[i % n] = FIRM
	for i in n:
		if rseg[i] < own - 1 or rup[i] != Vector3.ZERO:
			hold[i] = FIRM
	# Grundriss und Höhe getrennt: In einer zu engen Kehre weicht das Gleis zur Seite aus, die Höhe der Hügel bleibt.
	var level := hold.duplicate()
	var plan := PackedVector2Array()
	var tall := PackedVector2Array()
	for p in raw:
		plan.push_back(Vector2(p.x, p.z))
		tall.push_back(Vector2(p.y, 0))
	var side := true
	var hill := true
	var fa := PackedVector2Array()
	var fh := PackedVector2Array()
	# Je tiefer es von oben herunterkommt, desto schneller ist der Zug und desto weiter müssen Tal und Kurve sein
	var fall := PackedFloat32Array()
	var peak := 0.0
	for p in raw:
		peak = maxf(peak, p.y)
		fall.push_back(peak - p.y)
	for pass_ in 9:
		if side:
			fa = _bend(plan, hold, 1.0)
		if hill:
			fh = _bend(tall, level, 1.0)
		side = false
		hill = false
		var s0 := -99
		var h0 := -99
		var a := fa[1] - fa[0]
		var ay := fh[1].x - fh[0].x
		var la := a.length()
		for i in range(1, n - 1):
			var b := fa[i + 1] - fa[i]
			var by := fh[i + 1].x - fh[i].x
			var lb := b.length()
			if hold[i] < FIRM or hold[i - 1] < FIRM or hold[i + 1] < FIRM:
				var w := (la + lb) * 0.5
				if w > 0.04 and absf(a.angle_to(b)) > maxf(w / clampf(fall[i] * 0.24, WIDE, 8.0), 0.03 if fall[i] > 14.0 else 0.06):
					for e in range(maxi(s0 + 1, i - 5), mini(n, i + 6)):
						if hold[e] < FIRM:
							hold[e] = maxf(hold[e] * 0.3, 0.0006)
					s0 = i + 5
					side = true
				var s1 := atan2(by, lb) - atan2(ay, la)
				if absf(s1) > (sqrt(la * la + ay * ay) + sqrt(lb * lb + by * by)) * 0.5 / clampf(fall[i] * 0.30, TIGHT, 11.0):
					for e in range(maxi(h0 + 1, i - 3), mini(n, i + 4)):
						if level[e] < FIRM:
							level[e] = maxf(level[e] * 0.5, 0.004 if fall[i] < 16.0 else 0.0006)
					h0 = i + 3
					hill = true
			a = b
			ay = by
			la = lb
		if not side and not hill:
			break
	for i in n:
		if hold[i] < FIRM:
			raw[i] = Vector3(fa[i].x, fh[i].x, fa[i].y)
	# Wo zwei Punkte fast übereinander oder geradewegs zurück liegen, bleibt eine Spitze. Die wird abgeschliffen.
	for pass_ in 60:
		var hit := false
		var o := raw.duplicate()
		for i in range(2, n - 2):
			if hold[i] == FIRM:
				continue
			if (o[i] - o[i - 1]).angle_to(o[i + 1] - o[i]) > 0.26 or (o[i + 1] - o[i]).angle_to(o[i + 2] - o[i + 1]) > 0.26 or (o[i - 1] - o[i - 2]).angle_to(o[i] - o[i - 1]) > 0.26:
				raw[i] = (o[i - 1] + o[i + 1]) * 0.5
				hit = true
		if not hit:
			break


const FIRM := 1e6

## Gebogener Stab durch lauter Federn: hold sagt je Stelle, wie fest sie gehalten wird, stiff wie steif der Stab ist.
## Löst das Gleichungssystem direkt, für zwei Werte je Stelle auf einmal.
static func _bend(want: PackedVector2Array, hold: PackedFloat64Array, stiff: float) -> PackedVector2Array:
	var n := want.size()
	var u := PackedFloat64Array()
	var v := PackedFloat64Array()
	var o := PackedVector2Array()
	u.resize(n)
	v.resize(n)
	o.resize(n)
	var d1 := 1.0                 # Pivot, und die Werte der zwei Stellen davor
	var d2 := 1.0
	var u1 := 0.0
	var v1 := 0.0
	var v2 := 0.0
	var b1 := Vector2.ZERO
	var b2 := Vector2.ZERO
	for i in n:
		var near := 1.0 if i == 0 or i == n - 1 else 5.0 if i == 1 or i == n - 2 else 6.0
		var w := hold[i]
		var d := w + near * stiff - d1 * u1 * u1 - d2 * v2 * v2
		var b := want[i] * w - b1 * u1 - b2 * v2
		var e := -d1 * u1 * v1
		if i < n - 1:
			e -= (2.0 if i == 0 or i == n - 2 else 4.0) * stiff
		var q := 1.0 / d
		v2 = v1
		v1 = stiff * q if i < n - 2 else 0.0
		u1 = e * q
		u[i] = u1
		v[i] = v1
		o[i] = b * q
		b2 = b1
		b1 = b
		d2 = d1
		d1 = d
	var o1 := Vector2.ZERO
	var o2 := Vector2.ZERO
	for i in range(n - 1, -1, -1):
		var x := o[i] - o1 * u[i] - o2 * v[i]
		o[i] = x
		o2 = o1
		o1 = x
	return o


static func _flat(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


## Tempo für das Urteil (TrackJudge) und die Schräglage, unabhängig von der Einstellung „Schnelle Bahnen“. Gefahren wird nach _drive().
func _speeds(cnt: int) -> void:
	var ds := length / cnt
	var v := 3.0
	max_v = 0.0
	max_h = 0.0
	drops = 0
	var top := high
	var time := 0.0
	var ring := 0
	var station := int(_st / ds)
	for i in cnt:
		var dy := pos[(i + 1) % cnt].y - pos[i].y
		if i <= station:
			v = 3.0
		else:
			if in_loop[i] and not in_loop[i - 1]:
				var need := 11.6 * sqrt((loop_r[ring] if ring < loop_r.size() else LOOP_R) / LOOP_R)
				ring += 1
				if v < need:
					v = need
					lift[i] = 2
			if kind == "mono":
				v = lerpf(v, 5.6, 0.04)
			else:
				var river := kind == "river"
				var v2 := v * v - (9.0 if river else 18.0) * dy - (0.05 if river else 0.011) * v * v * ds
				v = sqrt(maxf(v2, 0.0))
				var slow := 3.0 if river else 3.4 + maxf(0.0, pos[i].y - 12.0) * 0.06
				if v < slow:
					v = slow
					if dy > (0.04 if river else 0.01):
						lift[i] = 1
				if launch and i < station + int(14.0 / ds):
					v = maxf(v, lerpf(4.0, 14.0, (i - station) * ds / 14.0))
					lift[i] = 2
				v = minf(v, 9.5 if river or easy else 32.0)
			var left := (cnt - i) * ds
			v = minf(v, 3.0 + left * 0.55)
		vel[i] = v
		time += ds / v
		max_v = maxf(max_v, v)
		max_h = maxf(max_h, pos[i].y)
		if pos[i].y > top:
			top = pos[i].y
		elif pos[i].y < top - 2.5:
			drops += 1
			top = pos[i].y
		if dy > 0.0 and pos[i].y < top:
			top = maxf(pos[i].y, top - 0.6)
	duration = time


const CHAIN := 1                ## Kettenlift
const BOOST := 2                ## Antriebsräder, die den Zug beschleunigen
const ROLL := 3                 ## Förderräder, wo er sonst stehen bliebe
const BRAKE := 4                ## Bremsen vor dem Bahnhof

## So fährt der Zug wirklich: Bergab wird Höhe zu Tempo, je steiler, desto schneller geht das. Bergauf zehrt es ihn wieder auf,
## dazu bremsen Reibung und Luft. Erst wenn der Schwung nicht mehr reicht, greift die Kette (lift).
## Ruhig heißt: dieselbe Physik mit schwächerer Schwerkraft, alles bleibt im richtigen Verhältnis, nur gemächlicher.
func _drive(cnt: int, wild: bool) -> void:
	if kind == "mono":
		top_v = max_v
		return                             # die Schwebebahn hat überall Motoren
	lift.fill(0)
	var ds := length / cnt
	var river := kind == "river"
	var half := maxi(1, int(float(Coaster.skin_for(style).gap) * int(Coaster.skin_for(style).cars) * 0.4 / ds))
	# ein langer Zug spürt das Mittel der Höhe über seine ganze Länge
	var sum := PackedFloat32Array([0.0])
	for i in cnt + half * 2 + 1:
		sum.push_back(sum[i] + pos[(i - half + cnt) % cnt].y)
	var mean := PackedFloat32Array()
	for i in cnt + 1:
		mean.push_back((sum[i + half * 2 + 1] - sum[i]) / (half * 2 + 1))
	var much := (1.0 if wild else 0.62) * (0.8 if river else 1.0)          # Tempo im Verhältnis zur Wirklichkeit
	var g2 := 19.6 * much * much
	var air := 0.03 if river or easy else 0.0085
	var rub := 0.25 * much * much
	var station := int(_st / ds)
	var v := 3.0
	var ring := 0
	for i in cnt:
		if i > station:
			var dh := mean[i + 1] - mean[i]
			var v_was := v
			v = sqrt(maxf(0.0, v * v - g2 * dh - (rub + air * v * v) * ds))
			if in_loop[i] and not in_loop[i - 1]:
				var need := 11.6 * much * sqrt((loop_r[ring] if ring < loop_r.size() else LOOP_R) / LOOP_R)
				ring += 1
				if v < need:
					v = need
					lift[i] = BOOST
			var crawl := 2.6 if river else (3.0 if not wild else 5.5) + maxf(0.0, pos[i].y - 10.0) * (0.05 if not wild else 0.12)
			if v < crawl:
				lift[i] = CHAIN if dh > 0.06 else ROLL
				v = minf(crawl, sqrt(v_was * v_was + 2.0 * (5.0 if wild else 2.5) * ds))
			if launch and i < station + int(14.0 / ds):
				v = maxf(v, lerpf(4.0, 22.0 if wild else 12.0, (i - station) * ds / 14.0))
				lift[i] = BOOST
		vel[i] = minf(v, 38.0 if wild else 19.0)
		v = vel[i]
	# rückwärts: rechtzeitig Schwung holen für den Looping und rechtzeitig bremsen für den Bahnhof
	var pull := 7.0 if wild else 3.5
	var slow := 9.0 if wild else 4.0
	var end := maxi(station + 1, cnt - int((5.0 if wild else 1.0) / ds))
	for i in range(cnt - 1, station, -1):
		if i >= end:
			if vel[i] > 3.05:
				lift[i] = BRAKE
			vel[i] = minf(vel[i], 3.0)
			continue
		var n := vel[i + 1]
		if lift[i + 1] == BOOST and vel[i] < n and not launch:
			var least := sqrt(maxf(9.0, n * n - 2.0 * pull * ds))
			if vel[i] < least:
				vel[i] = least
				lift[i] = BOOST
		elif (i + 1 >= end or lift[i + 1] == BRAKE) and vel[i] > n:
			var most := sqrt(n * n + 2.0 * slow * ds)
			if vel[i] > most:
				vel[i] = most
				lift[i] = BRAKE
	# kurze Lücken im Lift schließen, damit die Kette nicht abreißt
	var last := -99
	for i in range(station, cnt):
		if lift[i] == CHAIN:
			if i - last > 1 and i - last < 8:
				for j in range(last + 1, i):
					if lift[j] in [0, ROLL]:
						lift[j] = CHAIN
			last = i
	var time := 0.0
	top_v = 0.0
	for i in cnt:
		time += ds / vel[i]
		top_v = maxf(top_v, vel[i])
	duration = time


## Schräglage: so weit, wie Tempo und Kurve es brauchen, aber immer weich hinein und wieder heraus.
## Gerechnet wird mit dem Winkel, nicht mit dem Pfeil nach oben, dadurch kann nichts umschlagen.
func _bank(cnt: int) -> void:
	var stop := int(_st / DS)
	var roll := PackedFloat32Array()
	roll.resize(cnt)
	var hold := PackedByteArray()
	hold.resize(cnt)
	var much: float = {"mono": 0.5, "river": 0.12}.get(kind, 0.75)
	for i in cnt:
		hold[i] = 1 if i <= stop + 2 or i >= cnt - 2 or in_loop[i] else 0
		if hold[i]:
			continue
		# Kurve im Grundriss, über drei Meter gemittelt
		var a := Vector2(tan_[maxi(0, i - 3)].x, tan_[maxi(0, i - 3)].z)
		var b := Vector2(tan_[(i + 3) % cnt].x, tan_[(i + 3) % cnt].z)
		var turn := a.angle_to(b) if a.length() > 0.02 and b.length() > 0.02 else 0.0
		var flat := Vector2(tan_[i].x, tan_[i].z).length()
		var v := minf(vel[i], CALM)
		roll[i] = clampf(atan(turn / (6.0 * DS) * flat * v * v / 9.8 * much), -0.95, 0.95)
	for pass_ in 16:                                # etwa drei Meter weich gezogen
		var o := roll.duplicate()
		for i in range(1, cnt - 1):
			if not hold[i]:
				roll[i] = (o[i - 1] + o[i] * 2.0 + o[i + 1]) * 0.25
	var right := tan_[0].cross(Vector3.UP).normalized()
	for i in cnt:
		var t := tan_[i]
		if in_loop[i]:
			up[i] = (up[i] - t * up[i].dot(t)).normalized()
			continue
		var r := t.cross(Vector3.UP)
		if r.length() > 0.02:
			right = r.normalized()
		up[i] = Vector3.UP if i <= stop else right.cross(t) * cos(roll[i]) + right * sin(roll[i])
		up[i] = (up[i] - t * up[i].dot(t)).normalized()
	# Wie weit dreht sich das Gleis wirklich um sich selbst? Gemessen gegen einen Rahmen, der nur der Strecke folgt.
	# Nie schneller als TWIST, sonst verteilt es sich auf ein längeres Stück.
	var base := PackedVector3Array([up[0]])
	var ang := PackedFloat32Array([0.0])
	for i in range(1, cnt):
		var t := tan_[i]
		var q := base[i - 1]
		q = (q - t * q.dot(t)).normalized()
		base.push_back(q)
		ang.push_back(ang[i - 1] + wrapf(q.signed_angle_to(up[i], t) - ang[i - 1], -PI, PI))
	var want := PackedVector2Array()
	var firm := PackedFloat64Array()
	for i in cnt:
		want.push_back(Vector2(ang[i], 0))
		firm.push_back(FIRM if hold[i] else 1.0)
	for pass_ in 9:
		var got := _bend(want, firm, 30.0)
		var hit := PackedInt32Array()
		for i in cnt:
			if not hold[i]:
				ang[i] = got[i].x
			if i > 0 and not (hold[i] and hold[i - 1]) and absf(ang[i] - ang[i - 1]) > TWIST * DS:
				hit.push_back(i)
		if hit.is_empty():
			break
		for i in hit:
			for e in range(maxi(0, i - 6), mini(cnt, i + 7)):
				if not hold[e]:
					firm[e] = maxf(firm[e] * 0.8, 0.0001)
	for i in cnt:
		if not hold[i]:
			up[i] = base[i].rotated(tan_[i], ang[i])


const CALM := 16.5            ## so schnell wird höchstens gerechnet, wo es um Bequemlichkeit geht: Gefahren wird im ruhigen Modus nie schneller
const TWIST := 0.24           ## so weit darf sich das Gleis je Meter um sich selbst drehen (gut 13 Grad)

## Prüft, ob der Zug überall Platz hat: an Bauten, Wegen, anderen Bahnen und an sich selbst vorbei. Liefert die Zahl der Problemstellen.
func check(park: Park, own: Building) -> int:
	bad_count = 0
	soft.clear()
	vox = {}
	var map := Clearance.of(park, own)
	walls = map
	var cnt := pos.size()
	var station := int(_st / DS) + 1
	var near := int((7.0 if extra else 5.5) / DS)          # so weit gehört die Strecke noch zum eigenen Gebäude
	var far := int(6.5 / DS)                               # näher beieinander ist es dieselbe Kurve
	var cut := Clearance.shape(style, 1.0 if draft else Clearance.V)
	var step := 2 if draft else 1
	var roof := pos[0].y + cut[cut.size() - 1].y + 0.35
	for i in cnt:
		bad[i] = 0
	for i in range(0, cnt, step):
		var p := pos[i]
		var u := up[i]
		var side := tan_[i].cross(u)
		var b := false
		var mine := i - station > near and cnt - i > near
		for q in cut:
			var w := p + side * q.x + u * q.y
			var k := Clearance.cube(w)
			var j: int = vox.get(k, -1)
			if j >= 0 and i - j > far and cnt - i + j > far and not (in_loop[i] and in_loop[j]) and not (extra and (j - station < near or cnt - i < near)):
				b = true
				if not bad[j] and j > station:
					bad[j] = 1
					bad_count += 1
			else:
				vox[k] = i
			if not mine and not extra and not b and i > station and w.y > roof and w.y < float(map.own.get(Clearance.field(w.x, w.z), 0.0)):
				b = true                           # gleich nach dem Bahnhof so steil hinauf, dass der Zug ans Dach stößt
			if i <= station or b or not mine and absf(q.x) > 0.5:      # dicht am Bahnhof liegt die Spur fest
				continue
			if map.rails.has(k):
				b = true
				continue
			var f := Clearance.field(w.x, w.z)
			if map.hard[f] > maxf(w.y, 0.1) or mine and w.y < float(map.own.get(f, 0.0)):
				b = true
			elif map.soft.has(f):
				for e: Array in map.soft[f]:
					if float(e[1]) > w.y:
						soft[e[0]] = true
		if i <= station:
			continue
		if not b:
			var low := p - u * drop - Vector3.UP * 0.1
			var edge := absf(cut[0].x) - 0.25 if mine else 0.0
			for g: float in [-edge, 0.0, edge]:
				var c := Park.cell_of(p + side * g)
				if not Park.inside(c) or low.y < CLEAR and park.is_path(c):
					b = true
		if b and not bad[i]:
			bad[i] = 1
			bad_count += 1
	return bad_count


## Trägt alle Würfel ein, durch die dieser Zug fährt.
func fill(o: Dictionary) -> void:
	var cut := Clearance.shape(style)
	for i in pos.size():
		var side := tan_[i].cross(up[i])
		for q in cut:
			o[Clearance.cube(pos[i] + side * q.x + up[i] * q.y)] = true
		if lift[i] == CHAIN and drop == 0.0 and kind != "river":      # Laufsteg neben der Kette
			for y: float in [-0.3, 0.3]:
				o[Clearance.cube(pos[i] - side * (absf(cut[0].x) + 0.4) + Vector3.UP * y)] = true
				o[Clearance.cube(pos[i] + side * (absf(cut[0].x) + 0.4) + Vector3.UP * y)] = true


func box() -> AABB:
	if _box.size == Vector3.ZERO and not pos.is_empty():
		_box = AABB(pos[0], Vector3.ZERO)
		for p in pos:
			_box = _box.expand(p)
		_box = _box.grow(2.0)
	return _box


## Feld -> so tief reicht der Zug dort hinunter.
func floor_map() -> Dictionary:
	if _floor.is_empty():
		var cut := Clearance.shape(style)
		for i in pos.size():
			var side := tan_[i].cross(up[i])
			for q in cut:
				var w := pos[i] + side * q.x + up[i] * q.y
				var f := Clearance.field(w.x, w.z)
				_floor[f] = minf(w.y, _floor.get(f, INF))
	return _floor


## Ist auf dieser Senkrechten vom Boden bis y Platz für eine Stütze? i: dort steht sie.
func _free_post(x: float, z: float, y: float, i: int) -> bool:
	if walls and (walls.hard[Clearance.field(x, z)] > 0.3 or walls.own.has(Clearance.field(x, z))):
		return false
	var h := 0.2
	while h < y:
		var k := Clearance.cube(Vector3(x, h, z))
		if walls and walls.rails.has(k):
			return false
		var j: int = vox.get(k, -1)
		if j >= 0 and absi(i - j) > 3:
			return false
		h += Clearance.V * 0.9
	return true


## In Kurven schwenkt die Strecke auf den Mast zu: Auch kurz davor und danach müssen die hängenden Wagen vorbeipassen.
func _clear_mast(foot: Vector3, i: int, reach: float) -> bool:
	for k in range(-9, 10):
		var q := pos[(i + k + pos.size()) % pos.size()]
		if Vector2(q.x - foot.x, q.z - foot.z).length() < reach - 0.12:
			return false
	return true


func low_cells() -> Dictionary:
	var o := {}
	var w: float = Clearance.shape(style)[0].x
	for i in pos.size():
		if pos[i].y - drop < CLEAR:
			var side := tan_[i].cross(up[i])
			for g: float in [w, 0.0, -w]:
				o[Park.cell_of(pos[i] + side * g)] = true
	return o


func at(s: float) -> Transform3D:
	var cnt := pos.size()
	var f := fposmod(s, length) / length * cnt
	var i := int(f) % cnt
	var j := (i + 1) % cnt
	f -= floorf(f)
	var t := tan_[i].lerp(tan_[j], f).normalized()
	var u := up[i].lerp(up[j], f)
	u = (u - t * u.dot(t)).normalized()
	return Transform3D(Basis(u.cross(t), u, t), pos[i].lerp(pos[j], f))


## Preis der Schienen: je Meter, dazu hohe Stützen für alles über 14 Meter.
func cost() -> int:
	var extra_ := 0.0
	for p in pos:
		extra_ += maxf(0.0, p.y - 14.0)
	return int((length + extra_ * length / maxf(1.0, pos.size()) * 0.22) * float(Coaster.skin_for(style).meter))


func speed_at(s: float) -> float:
	var cnt := pos.size()
	var f := fposmod(s, length) / length * cnt
	var i := int(f) % cnt
	return lerpf(vel[i], vel[(i + 1) % cnt], f - floorf(f))


# --- Modell --------------------------------------------------------------------

func mesh() -> ArrayMesh:
	var look: Dictionary = Coaster.skin_for(style).get("look", {})
	if not look.is_empty():
		return TrackLook.mesh(self, look, station() if extra else 0)
	if style != "coaster":
		return _channel()
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	var cnt := pos.size()
	var sides := 6
	var cs: Array[Vector2] = []
	for y in sides + 1:
		cs.push_back(Vector2(cos(TAU * y / sides), sin(TAU * y / sides)))
	var red := Color("ff3344")
	var pale := Color("c9cfe0")
	var end := seg[cnt - 1] if loose else -1
	# zwei Schienen und ein Rückenrohr
	for r in 3:
		var ox: float = [-0.38, 0.38, 0.0][r]
		var oy: float = [0.0, 0.0, -0.34][r]
		var rad: float = [0.075, 0.075, 0.15][r]
		var base: Color = [Color("ffc832"), Color("ffc832"), Color("ff6b5e")][r]
		var first := v.size()
		for i in cnt + 1:
			var a := i % cnt
			var u := up[a]
			var s := tan_[a].cross(u)
			var o := pos[a] + s * ox + u * oy
			var col := red if bad[a] else pale if seg[a] == end else base
			for q in cs:
				var nn := s * q.x + u * q.y
				v.push_back(o + nn * rad)
				n.push_back(nn)
				c.push_back(col)
				uv.push_back(Vector2(0.6, 1.0 if bad[a] else 0.0))
		var w := sides + 1
		for i in cnt:
			for y in sides:
				var a := first + i * w + y
				ix.append_array([a, a + w, a + 1, a + 1, a + w, a + w + 1])
	# Schwellen
	for i in range(0, cnt, 2):
		var u := up[i]
		var t := tan_[i]
		var s := t.cross(u)
		var turbo := lift[i] == 2 or lift[maxi(0, i - 1)] == 2
		var col := red if bad[i] else pale if seg[i] == end else (Color("5ad1ff") if turbo else Color("fff3d9"))
		var glow := 0.55 if i % 6 == 0 else 0.0
		_bar(v, n, c, uv, ix, pos[i] - u * 0.06 - s * 0.42, pos[i] - u * 0.06 + s * 0.42, t, u, 0.09, col, glow)
		for g: float in [-0.36, 0.36]:
			_bar(v, n, c, uv, ix, pos[i] + s * g - u * 0.05, pos[i] - u * 0.34, t, u, 0.06, col, 0.0)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


## Panoramabahn: ein dicker Balken. Kanufahrt: eine Holzrinne mit Wasser.
func _channel() -> ArrayMesh:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	var cnt := pos.size()
	var river := kind == "river"
	var red := Color("ff3344")
	var end := seg[cnt - 1] if loose else -1
	# Querschnitte: Punkt, Punkt, Farbe hell, Farbe dunkel, Glanz
	var parts: Array = []
	if river:
		var w1 := Color("d9a066")
		var w2 := Color("c08a52")
		var ring := [Vector2(-0.92, 0.42), Vector2(-0.74, 0.42), Vector2(-0.62, -0.12), Vector2(0.62, -0.12), Vector2(0.74, 0.42), Vector2(0.92, 0.42), Vector2(0.78, -0.34), Vector2(-0.78, -0.34)]
		for i in ring.size():
			if i != 2:
				parts.push_back([ring[i], ring[(i + 1) % ring.size()], w1, w2, 0.15])
		parts.push_back([Vector2(-0.71, 0.14), Vector2(0.71, 0.14), Color("6fd6fa"), Color("8fe2ff"), 0.95])
	else:
		var box := [Vector2(-0.3, 0.0), Vector2(0.3, 0.0), Vector2(0.3, -0.5), Vector2(-0.3, -0.5)]
		for i in 4:
			parts.push_back([box[i], box[(i + 1) % 4], Color("fbfdff"), Color("d8ecfb"), 0.45] if i != 2 else [box[i], box[(i + 1) % 4], Color("4aa8f0"), Color("4aa8f0"), 0.4])
		for s: float in [-1.0, 1.0]:
			parts.push_back([Vector2(s * 0.315, -0.16), Vector2(s * 0.315, -0.3), Color("ffc93c"), Color("ffc93c"), 0.4] if s > 0.0 else [Vector2(s * 0.315, -0.3), Vector2(s * 0.315, -0.16), Color("ffc93c"), Color("ffc93c"), 0.4])
	for e: Array in parts:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		var d := (b - a).normalized()
		var nn := Vector2(-d.y, d.x)
		var water: bool = river and e[4] > 0.9
		if water:
			nn = Vector2(0, 1)
		for i in cnt:
			var j := (i + 1) % cnt
			var first := v.size()
			for q in [i, j]:
				var side := tan_[q].cross(up[q])
				v.push_back(pos[q] + side * a.x + up[q] * a.y)
				v.push_back(pos[q] + side * b.x + up[q] * b.y)
				var wn := (side * nn.x + up[q] * nn.y).normalized()
				n.push_back(wn)
				n.push_back(wn)
			var col: Color = red if bad[i] else Color("c9cfe0") if seg[i] == end else e[2] if (i / 2) % 2 == 0 else e[3]
			var glow := 1.0 if bad[i] else 0.0
			if water and not bad[i]:
				# Gischt, wo es bergab geht
				var foam := clampf(-tan_[i].y * 2.6, 0.0, 0.9)
				col = col.lerp(Color.WHITE, foam if i % 2 == 0 else foam * 0.6)
				glow = 0.12
			for q in 4:
				c.push_back(col)
				uv.push_back(Vector2(e[4], glow))
			var o := (v[first + 2] - v[first]).cross(v[first + 1] - v[first]).dot(n[first]) > 0.0
			ix.append_array([first, first + 1, first + 2, first + 1, first + 3, first + 2] if o else [first, first + 2, first + 1, first + 1, first + 2, first + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


func _bar(v: PackedVector3Array, n: PackedVector3Array, c: PackedColorArray, uv: PackedVector2Array, ix: PackedInt32Array, a: Vector3, b: Vector3, t: Vector3, _u: Vector3, w: float, col: Color, glow: float) -> void:
	var d := (b - a).normalized()
	var e := d.cross(t).normalized()
	var f := e.cross(d).normalized()
	for k in 4:
		var nn: Vector3 = [e, f, -e, -f][k]
		var o: Vector3 = [f, -e, -f, e][k]
		var first := v.size()
		for q: Vector3 in [a + (nn + o) * w, a + (nn - o) * w, b + (nn + o) * w, b + (nn - o) * w]:
			v.push_back(q)
			n.push_back(nn)
			c.push_back(col)
			uv.push_back(Vector2(0.4, glow))
		# Vorderseite ist im Uhrzeigersinn
		if (v[first + 2] - v[first]).cross(v[first + 1] - v[first]).dot(nn) > 0.0:
			ix.append_array([first, first + 1, first + 2, first + 1, first + 3, first + 2])
		else:
			ix.append_array([first, first + 2, first + 1, first + 1, first + 2, first + 3])


## Stützen als gestapelte 1-m-Stücke.
func pillars(park: Park, own: Building) -> Array:
	spots_for_posts.clear()
	var segs := []
	var feet := []
	var cnt := pos.size()
	var station := int(_st / DS) + 2
	var skin: Dictionary = Coaster.skin_for(style)
	var step: int = 4 if skin.get("look", {}).has("timber") else 5 if extra else 9
	var arm: bool = skin.get("look", {}).has("arm")
	var i := station + 4
	while i < cnt - 3:
		var p := pos[i]
		var ok := in_loop[i] == 0 and up[i].y > 0.24 and p.y > 0.9
		if ok:
			var c := Park.cell_of(p)
			if not Park.inside(c) or park.is_path(c) or park.building_at(c) != null and not Park.gives_way(park.building_at(c)):
				ok = false
			elif not arm:
				# auf dem Weg nach unten darf keine Bahn im Weg sein, auch nicht für die gespreizten Beine des Holzgerüsts
				var wide := 0.5 + p.y * 0.06 if step == 4 else 0.3
				var flat := Vector3(tan_[i].z, 0, -tan_[i].x).normalized()
				ok = _free_post(p.x, p.z, p.y - 1.0, i) and _free_post(p.x + flat.x * wide, p.z + flat.z * wide, p.y * 0.4 if step == 4 else p.y - 1.0, i) and _free_post(p.x - flat.x * wide, p.z - flat.z * wide, p.y * 0.4 if step == 4 else p.y - 1.0, i)
				if ok and step == 4 and p.y > 4.0:
					ok = _free_post(p.x + flat.x * 0.6, p.z + flat.z * 0.6, p.y - 1.2, i) and _free_post(p.x - flat.x * 0.6, p.z - flat.z * 0.6, p.y - 1.2, i)
		if not ok:
			i += 1
			continue
		var h := p.y - (0.34 if kind == "river" else 0.48 if kind == "mono" else 0.4)
		var turn := Basis(Vector3.UP, atan2(tan_[i].x, tan_[i].z))
		var g := 0.0
		if arm and absf(tan_[i].y) > 0.45:
			i += 1
			continue
		if arm:                                # Galgen: Der Mast steht neben der Strecke, dort muss auch Platz sein
			var reach := maxf(1.7, float(Bulk.car(style)[0]) + 0.5)          # weit genug, dass auch Flügel vorbeipassen
			var side := Vector3(tan_[i].z, 0, -tan_[i].x).normalized() * reach
			for f: float in [1.0, -1.0]:
				var c2 := Park.cell_of(p + side * f)
				if (side * f).dot(up[i]) < -0.2 * reach:      # dorthin schwingen die Wagen aus
					continue
				if g == 0.0 and Park.inside(c2) and not park.is_path(c2) and (park.building_at(c2) == null or Park.gives_way(park.building_at(c2))) and _free_post((p + side * f).x, (p + side * f).z, p.y + 0.6, i) and _clear_mast(p + side * f, i, reach):
					g = f * reach / 1.7
			if g == 0.0:
				i += 1
				continue
		spots_for_posts.push_back([Vector3(p.x, h, p.z), atan2(tan_[i].x, tan_[i].z), g, p.y])
		var y := h
		var fat := 1.0 + maxf(0.0, h - 10.0) * 0.035          # hohe Masten sind dicker
		while y > 0.0:
			var l := minf(fat, y)
			segs.push_back(Transform3D(turn * Basis.from_scale(Vector3(fat, l, fat)), Vector3(p.x, y - l, p.z)))
			y -= fat
		feet.push_back(Transform3D(turn.scaled(Vector3(fat, 1.0, fat)), Vector3(p.x, 0, p.z)))
		i += step
	return [segs, feet]


## Zauberstab: denkt sich eine passende Strecke aus. Erst freie Entwürfe in vielen
## Größen, dann wird der beste so lange zurechtgerückt, bis nichts mehr im Weg ist.
static func magic(coaster: Coaster) -> Array:
	var xf := coaster.global_transform
	var home: Array = []
	if coaster is TrackExtra:              # hinter der Bahn, und zum Schluss gerade auf das offene Ende zu
		xf = xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.0 - float(coaster.def.d)))
		home = [{"p": coaster.way_in() - coaster.dir_in() * 6.5 + Vector3.UP * 0.4, "loop": false}]
	var best := []
	var best_score := -INF
	var good := 0
	for tries in 40:
		var tight := clampf((tries - 10) / 25.0, 0.0, 1.0)
		var sl := randf_range(0.75, 1.5) * lerpf(1.0, 0.35, tight * randf())
		var sr := randf_range(0.75, 1.5) * lerpf(1.0, 0.35, tight * randf())
		var sz := randf_range(0.7, 1.7) * lerpf(1.0, 0.8, tight)
		var hs := [randf_range(6, 11), randf_range(3.5, 6), randf_range(6, 9), 1.4, randf_range(4, 7), randf_range(3, 5)]
		var ps := [Vector3(5 + 5.5 * sr, 0, -5 * sz), Vector3(3 + 5 * sr, 0, -11.5 * sz), Vector3(1.5, 0, -14.5 * sz), Vector3(-4 - 4 * sl, 0, -13 * sz), Vector3(-7 - 5.5 * sl, 0, -9.5 * sz), Vector3(-6 - 5.5 * sl, 0, -4.5 * sz)]
		if tries % 3 == 1:
			ps.insert(3, Vector3(-1.5 * sl, 0, -7.5 * sz))
			hs.insert(3, randf_range(3.2, 5.5))
		match Coaster.skin_for(coaster.style()).get("kind", coaster.style()):
			"mono": hs = hs.map(func(h: float) -> float: return 3.2 + minf(h, 9.0) * 0.32)
			"river": hs = [randf_range(5.5, 8.0), randf_range(5.0, 6.5), randf_range(2.2, 3.2), randf_range(3.4, 4.6), randf_range(3.0, 3.8), randf_range(1.4, 2.2), 1.4].slice(0, hs.size())
		var pts := []
		for i in ps.size():
			var p: Vector3 = xf * ps[i]
			p.y = maxf(hs[i], coaster.floor_y())
			pts.push_back({"p": _clamp(p), "loop": hs[i] < 2.0 and coaster.can_loop() and coaster.floor_y() < 9.0})
		pts.append_array(home.duplicate(true))
		var score := _score(coaster, coaster.global_transform, pts)
		if score > best_score and score > 0.0 and not _clean(coaster, pts):
			score = -1.0
		if score > best_score:
			best_score = score
			best = pts
		if score > 0.0:
			good += 1
			if good >= 4:
				break
	# Eng? Dann verbessern. Klappt auch das nicht, mit hohen, einfachen Bögen über alles hinweg neu anfangen.
	for start in 7:
		if best_score > 0.0:
			break
		if start > 0:
			best_score = -INF
			for tries in 14:
				var side := -1.0 if tries % 2 == 0 else 1.0
				var w := randf_range(0.8, 1.7)
				var pts := []
				for e: Array in [[8.5, -1.0], [9.0, -8.0], [0.0, -10.5], [-9.0, -8.0], [-8.5, -1.0]]:
					var p: Vector3 = xf * (Vector3(e[0] * side, 0, e[1]) * Vector3(w, 0, randf_range(0.7, 1.5)))
					p.y = maxf(coaster.floor_y(), randf_range(4.5, 9.0) + start * 1.5)
					pts.push_back({"p": _clamp(p), "loop": false})
				if side < 0.0:
					pts.reverse()
				pts.append_array(home.duplicate(true))
				var score := _score(coaster, coaster.global_transform, pts)
				if score > best_score:
					best_score = score
					best = pts
		for tries in (90 if start == 0 else 50):
			if best_score > 0.0:
				break
			var pts := best.duplicate(true)
			for k in randi_range(1, 2):
				var q: Dictionary = pts.pick_random()
				q.p = _clamp(q.p + Vector3(randf_range(-4, 4), randf_range(-1.5, 3.5), randf_range(-4, 4)))
			for q2: Dictionary in pts:
				q2.p.y = maxf(q2.p.y, coaster.floor_y())
			var score := _score(coaster, coaster.global_transform, pts)
			if score >= best_score:
				best_score = score
				best = pts
	if best_score <= 0.0:                  # fast: nur noch die Punkte neben den roten Stellen anheben
		var was := coaster.points
		coaster.points = best
		heal(coaster)
		best = coaster.points
		coaster.points = was
		return best
	var keep := coaster.points                 # jetzt ganz genau nachsehen
	coaster.points = best
	if not _clean(coaster, best) and not heal(coaster) and best.any(func(q: Dictionary) -> bool: return q.loop):
		for q: Dictionary in coaster.points:       # zu eng für einen Looping
			if q.loop:
				q.loop = false
				q.p.y += 2.0
		heal(coaster)
	best = coaster.points
	coaster.points = keep
	best_score = _score(coaster, coaster.global_transform, best)
	# noch ein bisschen Feinschliff, aber absichtlich nur bis „Geht so“: Eine tolle Bahn baut man selbst
	var want := randf_range(36.0, 47.0)
	for tries in 110:
		if best_score >= want:
			break
		var pts := best.duplicate(true)
		if randf() < 0.18 and pts.size() < 11:
			var j := randi_range(1, pts.size() - 1)
			pts.insert(j, {"p": _clamp((pts[j - 1].p + pts[j].p) * 0.5 + Vector3(randf_range(-5, 5), randf_range(-3, 4), randf_range(-5, 5))), "loop": false})
		else:
			var q: Dictionary = pts.pick_random()
			q.p = _clamp(q.p + Vector3(randf_range(-4, 4), 0.0 if q.loop else randf_range(-2.5, 3.0), randf_range(-4, 4)))
			if not coaster.can_loop():
				q.p.y = minf(q.p.y, 8.5)
		for q2: Dictionary in pts:
			q2.p.y = maxf(q2.p.y, coaster.floor_y())
		var score := _score(coaster, coaster.global_transform, pts)
		if score > best_score and _clean(coaster, pts):
			best_score = score
			best = pts
	return best


## Genau geprüft nirgends im Weg?
static func _clean(coaster: Coaster, pts: Array) -> bool:
	return CoasterTrack.new(coaster.style()).build(coaster.global_transform, pts).check(coaster.park, coaster) == 0


## Räumt rote Stellen weg: hebt die Punkte daneben an, zur Not rückt sie auch zur Seite.
static func heal(coaster: Coaster) -> bool:
	var xf := coaster.global_transform
	var pts: Array = coaster.points.duplicate(true)
	if pts.is_empty():
		return false
	var best := pts
	var best_n := 99999
	for tries in 60:
		var t := CoasterTrack.new(coaster.style())
		t.draft = true
		t.build(xf, pts)
		var n := t.check(coaster.park, coaster)
		if n == 0:                         # grob geprüft ist frei, jetzt ganz genau
			t.draft = false
			n = t.check(coaster.park, coaster)
		if n < best_n:
			best_n = n
			best = pts.duplicate(true)
		if n == 0:
			break
		if tries > 16:
			pts = best.duplicate(true)
		var hit := {}
		for i in t.bad.size():
			if t.bad[i]:
				hit[t.seg[i] - 2] = true
				hit[t.seg[i] - 1] = true
		for k: int in hit:
			if k < 0 or k >= pts.size():
				continue
			var q: Vector3 = pts[k].p
			q.y += 0.75
			for e: int in [k - 1, k + 1]:      # neben einem Looping hilft nur Abstand
				if not pts[k].loop and e >= 0 and e < pts.size() and pts[e].loop:
					var off: Vector3 = (q - pts[e].p) * Vector3(1, 0, 1)
					q += off.normalized() * 1.2 - Vector3.UP * 0.75
			if tries > 10:
				q += Vector3(randf_range(-3, 3), randf_range(-1, 1.5), randf_range(-3, 3))
			pts[k].p = _clamp(q)
	coaster.points = best
	return best_n == 0


static func _clamp(p: Vector3) -> Vector3:
	return Park.clamp_pos(Vector3(p.x, clampf(p.y, 1.4, 42.0), p.z))


## Über 0 heißt: nichts im Weg. Zu enge Knicke zählen als schlecht.
static func _score(coaster: Coaster, xf: Transform3D, pts: Array) -> float:
	for i in range(1, pts.size()):
		if (pts[i].p as Vector3).distance_to(pts[i - 1].p) < 4.0:
			return -900.0
	var t := CoasterTrack.new(coaster.style())
	t.draft = true
	t.build(xf, pts)
	var nbad := t.check(coaster.park, coaster)
	return t.fun - maxf(0.0, t.kink - 13.0) * 0.8 if nbad == 0 else -float(nbad)
