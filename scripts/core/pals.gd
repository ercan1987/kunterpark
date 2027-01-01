class_name Pals
extends RefCounted
## Sammelfiguren aus den Spielbuden: 8 Reihen mit je 6 Bommelingen und zwei Geheimfiguren.
## Man bekommt sie aus Kapseln. Doppelte werden zu Losen, Lose tauscht man an der Preiswand ein.
## Steht alles in Game.fair: t Lose, p Figur -> Anzahl, lv Bude -> [Stufe, Rekord], dry Pech in Folge, fav Begleiter, got Preise.

const RARE := [["Häufig", "8fb7d8"], ["Selten", "4aa8f0"], ["Super selten", "b06cf0"], ["Ultra selten", "ffb020"], ["Geheim", "ff4f8b"]]
## Chancen je Kapsel in Prozent, von häufig bis geheim
const ODDS := [[77.0, 20.0, 2.7, 0.3, 0.0], [54.0, 36.0, 8.8, 1.1, 0.1], [22.0, 46.0, 26.0, 5.5, 0.5]]
const CAPS := PalList.CAPS
const BACK := [4, 12, 45, 160, 400]          ## Lose für eine doppelte Figur
const LUCK := 14                             ## so oft hintereinander nichts Besonderes, dann hilft das Glück nach
const MOST := 10                             ## höchste Stufe an einer Bude
const SETS := [
	["game_ducks", "Teichbande"], ["game_cans", "Blechbande"], ["game_wheel", "Glückskinder"], ["game_strong", "Kraftprotze"],
	["game_race", "Rennstall"], ["game_rings", "Ringelreihe"], ["game_whack", "Krakelbande"], ["game_claw", "Sternengreifer"],
]
const L := PalList.L


static func count() -> int:
	return L.size()


static func rarity(i: int) -> int:
	return PalList.rarity(i)


static func set_of(kind: String) -> int:
	for i in SETS.size():
		if SETS[i][0] == kind:
			return i
	return -1


static func data() -> Dictionary:
	if Game.fair.is_empty():
		Game.fair = {"t": 0, "p": {}, "lv": {}, "dry": 0, "fav": -1, "got": {}, "n": 0}
	return Game.fair


static func clean(v: Variant) -> Dictionary:
	if not v is Dictionary or v.is_empty():
		return {}
	var o := {"t": Share._n(v.get("t"), 0, 999999), "p": {}, "lv": {}, "dry": Share._n(v.get("dry"), 0, 99), "fav": Share._n(v.get("fav", -1), -1, L.size() - 1), "got": {}, "n": Share._n(v.get("n"), 0, 999999)}
	if v.get("p") is Dictionary:
		for k: Variant in v.p:
			if str(k).is_valid_int() and int(str(k)) >= 0 and int(str(k)) < L.size():
				o.p[str(int(str(k)))] = Share._n(v.p[k], 1, 9999)
	if v.get("lv") is Dictionary:
		for e: Array in SETS:
			var l: Variant = v.lv.get(e[0])
			if l is Array and l.size() == 2:
				o.lv[e[0]] = [Share._n(l[0], 1, MOST), Share._n(l[1], 0, 999999)]
	if v.get("got") is Dictionary:
		for k: Variant in v.got:
			o.got[str(k).left(24)] = Share._n(v.got[k], 0, 999)
	return o


static func have(i: int) -> int:
	return int(data().p.get(str(i), 0))


static func found() -> int:
	return data().p.size()


static func in_set(s: int) -> int:
	var n := 0
	for i in 6:
		n += 1 if have(s * 6 + i) > 0 else 0
	return n


static func level(kind: String) -> int:
	return int((data().lv.get(kind, [1, 0]) as Array)[0])


static func best(kind: String) -> int:
	return int((data().lv.get(kind, [1, 0]) as Array)[1])


## Nach einer Runde: Rekord merken, bei drei Sternen geht es eine Stufe höher. Wahr bei neuer Stufe.
static var _flops := {}

static func played(kind: String, stars: int, score: int) -> bool:
	var l := level(kind)
	var up := stars >= 3 and l < MOST
	# zweimal hintereinander leer ausgegangen: wieder eine Stufe leichter
	_flops[kind] = int(_flops.get(kind, 0)) + 1 if stars == 0 and kind != "game_wheel" else 0
	var down: bool = _flops[kind] >= 2 and l > 1
	if down:
		_flops[kind] = 0
	data().lv[kind] = [l + int(up) - int(down), maxi(best(kind), score)]
	return up


## Welche Kapsel gibt es für so viele Sterne auf dieser Stufe? -1: keine.
static func capsule(stars: int, lv: int) -> int:
	match stars:
		3: return 2 if lv >= 7 or lv >= 4 and randf() < 0.45 else 1
		2: return 1 if lv >= 6 or randf() < 0.05 * lv else 0
		1: return 0 if randf() < 0.35 else -1
	return -1


## Kapsel öffnen. Meist kommt eine Figur aus der Reihe dieser Bude. {i, new, back}
static func open(tier: int, kind := "") -> Dictionary:
	var d := data()
	var r := randf() * 100.0
	var rare := 0
	for k in 5:
		r -= ODDS[tier][k]
		if r < 0.0:
			rare = k
			break
	if rare < 2 and int(d.dry) >= LUCK:
		rare = 2
	d.dry = 0 if rare >= 2 else int(d.dry) + 1
	d.n = int(d.n) + 1
	var pool := []
	var own := set_of(kind)
	for i in L.size():
		if rarity(i) == rare and (rare == 4 or own < 0 or i / 6 == own):
			pool.push_back(i)
	if own >= 0 and rare < 4 and randf() < 0.25:      # ab und zu aus einer anderen Reihe
		pool.clear()
		for i in 48:
			if rarity(i) == rare:
				pool.push_back(i)
	var i: int = pool.pick_random()
	var fresh := have(i) == 0
	d.p[str(i)] = have(i) + 1
	var back := 0
	if not fresh:
		back = BACK[rare]
		d.t = int(d.t) + back
	if fresh and i < 48 and in_set(i / 6) == 6:
		d.t = int(d.t) + 250
		Game.toast.emit(Loc.f("%s komplett! Das gibt 250 Lose.", SETS[i / 6][1]), "trophy")
	return {"i": i, "new": fresh, "back": back}


static func pic(i: int) -> Texture2D:
	return load("res://assets/thumbs/pal_%02d.png" % i)


static func title(i: int) -> String:
	return L[i][0]


# --- Preiswand -----------------------------------------------------------------------------------

## Preis -> [Name, Lose, Bild]. Hüte und Spielzeug gibt es nur hier.
const WALL := {
	"cap0": ["Graue Kapsel", 30, ""], "cap1": ["Blaue Kapsel", 90, ""], "cap2": ["Goldene Kapsel", 260, ""],
	"bigbear": ["Riesen-Kuschelbär", 180, "thing_bigbear"], "horse": ["Steckenpferd", 140, "thing_horse"], "sword": ["Schaumschwert", 100, "thing_sword"],
	"hat7": ["Kochmütze", 120, "thing_hat7"], "hat8": ["Piratenhut", 160, "thing_hat8"], "hat9": ["Astronautenhelm", 320, "thing_hat9"],
	"hat11": ["Feenkranz", 200, "thing_hat11"], "hat13": ["Dino-Kapuze", 260, "thing_hat13"], "hat14": ["Roboterkopf", 380, "thing_hat14"], "hat15": ["Wikingerhelm", 300, "thing_hat15"],
	"party": ["Großes Feuerwerk", 60, "party"],
}


static func buy(id: String) -> bool:
	var c: int = WALL[id][1]
	var d := data()
	if int(d.t) < c:
		return false
	if not id.begins_with("cap") and id != "party" and not Game.bag_add(id):
		return false
	d.t = int(d.t) - c
	d.got[id] = int(d.got.get(id, 0)) + 1
	return true
