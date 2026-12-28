class_name Themes
extends RefCounted
## Themenwelten. Ein Wahrzeichen macht den Boden ringsum zur eigenen Welt. Was hineinpasst, bringt Sterne,
## und jeder Stern macht die Bahnen und Buden dort beliebter.

const R := 8.5                     ## Umkreis in Kacheln
const LIST := ["pirate", "jungle", "space", "fairy", "room", "garden", "sea"]   ## Reihenfolge = Farbkanäle der beiden Bodenkarten
const T := {
	"room": {"name": "Riesen-Kinderzimmer", "icon": "bear", "color": Color("ff8a7a"), "deco": ["blocks", "pencils", "teddy", "spintop", "dicetower", "toybot"],
		"fits": ["carousel", "train", "cups", "bumper", "slide", "ferris", "puppet", "mouse", "jelly", "game_cans", "game_ducks", "game_wheel", "plush", "balloon", "paint", "popcorn", "cocoa"]},
	"garden": {"name": "Ameisengarten", "icon": "ladybug", "color": Color("8bd45a"), "deco": ["daisy", "grass", "ladybug", "bigsnail", "berry", "dewleaf"],
		"fits": ["bees", "frog", "coaster", "giraffe", "panda", "lily", "balloons", "slide", "sled", "fruit", "drink", "ice", "floss", "pretzel", "game_ducks"]},
	"sea": {"name": "Unterwasserstadt", "icon": "fish", "color": Color("4fb8e8"), "deco": ["coral", "seaweed", "pearl", "krakel", "diver", "bubbler"],
		"fits": ["whale", "octo", "splash", "raft", "flume", "river", "bumper", "jelly", "washer", "disco", "game_ducks", "slush", "drink", "fries", "ice"]},
	"pirate": {"name": "Piratenbucht", "icon": "pirate", "color": Color("d9a05f"), "deco": ["barrels", "chest", "cannon", "parrot", "anchor", "skullflag"],
		"fits": ["whale", "splash", "octo", "raft", "bumper", "sled", "stage", "game_ducks", "drink", "fries", "slush"]},
	"jungle": {"name": "Dschungel", "icon": "jungle", "color": Color("5cb85c"), "deco": ["torch", "idol", "bloom", "fern", "monkey", "bamboo"],
		"fits": ["frog", "giraffe", "panda", "volcano", "bees", "flume", "slide", "coaster", "game_cans", "fruit", "cocoa", "pretzel"]},
	"space": {"name": "Weltraumstation", "icon": "space", "color": Color("8a7bf0"), "deco": ["rocket", "ufo", "alien", "planet", "dish", "crystal"],
		"fits": ["space", "jelly", "disco", "prop", "washer", "cycle", "rollpizza", "game_strong", "popcorn", "pizza", "burger"]},
	"fairy": {"name": "Märchenwald", "icon": "fairy", "color": Color("ff9ed2"), "deco": ["shroomhouse", "glowflower", "unicorn", "well", "heart", "dragon"],
		"fits": ["carousel", "cups", "ghost", "balloons", "ferris", "train", "mouse", "fun", "bus", "puppet", "game_wheel", "floss", "donut", "ice", "plush", "paint"]},
}
const GOALS := [["rides", 2, "2 Bahnen in dieser Welt"], ["fits", 1, "Eine Bahn, die gut dazu passt"], ["shops", 2, "2 Buden"], ["deco", 8, "8-mal passende Deko"], ["kinds", 6, "Alle 6 Deko-Sorten"]]

var park: Park
var marks: Array[Landmark] = []
var _t := 0.0
var _tex: Array[ImageTexture] = []
var _mm := {}


func _init(p: Park) -> void:
	park = p


func tick(dt: float) -> void:
	live(dt)
	_t -= dt
	if _t <= 0.0:
		_t = 2.0
		count()


static func of(id: String) -> String:
	for t: String in LIST:
		if id in T[t].fits:
			return t
	return ""


func near(c: Vector2) -> Landmark:
	var best: Landmark = null
	var bd := R
	for m in marks:
		var d := c.distance_to(m.mid())
		if d < bd:
			bd = d
			best = m
	return best


func mark_of(b: Building) -> Landmark:
	return near(Vector2(b.origin) + Vector2(b.size) * 0.5)


## Sterne zählen und Zuschläge verteilen.
func count() -> void:
	var have := {}
	for m in marks:
		have[m] = {"rides": 0, "fits": 0, "shops": 0, "deco": 0, "kinds": {}}
	for b in park.buildings:
		b.world = null
		if b is Landmark or marks.is_empty():
			continue
		var m := mark_of(b)
		if m == null:
			continue
		var h: Dictionary = have[m]
		if b.def.cat == "deco":
			if b.def.get("group", "") == m.theme:
				h.deco += 1
				h.kinds[b.id] = true
			continue
		b.world = m
		if b is Ride:
			h.rides += 1
			if b.id in T[m.theme].fits:
				h.fits += 1
		elif b is Shop:
			h.shops += 1
	for m in marks:
		var h: Dictionary = have[m]
		h.kinds = h.kinds.size()
		m.have = h
		var s := 0
		for g: Array in GOALS:
			s += int(int(h[g[0]]) >= int(g[1]))
		if s > m.stars and m.age > 3.0:
			m.star_up(s)
		m.stars = s


## Zuschlag für Spaß und fairen Preis.
static func bonus(b: Building) -> float:
	if b.world == null or not is_instance_valid(b.world):
		return 0.0
	return b.world.stars * (0.06 if b.id in T[b.world.theme].fits else 0.035)


func stars() -> int:
	var s := 0
	for m in marks:
		s += m.stars
	return s


func best() -> int:
	var s := 0
	for m in marks:
		s = maxi(s, m.stars)
	return s


## Zwei Bodenkarten: ein Farbkanal je Welt.
func paint() -> void:
	var n := Park.N
	for i in 2:
		var b := PackedByteArray()
		b.resize(n * n * 4)
		for m in marks:
			var ch := LIST.find(m.theme) - i * 4
			if ch < 0 or ch > 3:
				continue
			var q := m.mid()
			for y in range(int(q.y - R) - 1, int(q.y + R) + 2):
				for x in range(int(q.x - R) - 1, int(q.x + R) + 2):
					var c := Vector2i(x, y)
					if not Park.inside(c) or near(Vector2(x + 0.5, y + 0.5)) != m:
						continue
					b[Park.ix(c) * 4 + ch] = int(clampf((R - Vector2(x + 0.5, y + 0.5).distance_to(q)) / 1.4, 0.0, 1.0) * 255.0)
		var img := Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, b)
		if _tex.size() <= i:
			_tex.push_back(ImageTexture.create_from_image(img))
			park.world.ground_mat.set_shader_parameter(["zones", "zones2"][i], _tex[i])
		else:
			_tex[i].update(img)
	if park.world and park.world.meadow:
		park.world.meadow.refresh()
	if park.world and park.world.wilds:
		park.world.wilds.refresh()


## Gebäude verkleiden: Fässer, Fackeln, Antennen oder Pilze an den Ecken.
func dress() -> void:
	var by := {}
	for t: String in LIST:
		by[t] = []
	for b in park.buildings:
		if b.def.cat == "deco" or b.def.has("fixed"):
			continue
		var m := mark_of(b)
		if m == null:
			continue
		var w: float = b.def.w
		var d: float = b.def.d
		var spots := [[0.8, -0.78, 0.62]] if w < 2.0 else [[w - 0.45, -d + 0.45, 1.0], [-w + 0.45, -d + 0.45, 1.0], [w - 0.32, d - 0.34, 0.72], [-w + 0.32, d - 0.34, 0.72]]
		for i in spots.size():
			var s: Array = spots[i]
			by[m.theme].push_back(b.transform * Transform3D(Basis(Vector3.UP, i * 1.9).scaled(Vector3.ONE * float(s[2])), Vector3(s[0], 0.05, s[1])))
	for t: String in LIST:
		if not _mm.has(t):
			if by[t].is_empty():
				continue
			_mm[t] = park.world.multi(Catalog.mesh("kit_" + t), [])
		var mm: MultiMesh = _mm[t].multimesh
		mm.instance_count = by[t].size()
		for i in by[t].size():
			mm.set_instance_transform(i, by[t][i])


# --- Bewohner ------------------------------------------------------------------------------------------

## Was in den Welten von allein unterwegs ist: Holzeisenbahn, Ameisen mit Krümeln, Fische und Quallen.
## [Modell, wie viele, Abstand vom Wahrzeichen, Höhe, Tempo, Abstand hintereinander, Schaukeln, Größe]
const LIFE := {
	"room": [["life_loco", 1, 3.55, 0.12, 0.9, 0.0, 0.0, 1.0], ["life_wagon", 3, 3.55, 0.12, 0.9, 1.0, 0.0, 1.0], ["life_plane", 2, 9.0, 9.0, 1.7, 26.0, 0.9, 1.1]],
	"garden": [["life_ant0", 4, 3.6, 0.1, 0.7, 5.6, 0.05, 0.62], ["life_ant1", 4, 3.6, 0.1, 0.7, 5.6, 0.05, 0.62], ["life_ant2", 4, 3.6, 0.1, 0.7, 5.6, 0.05, 0.62]],
	"sea": [["life_fish0", 6, 7.5, 5.6, 1.1, 1.5, 0.8, 0.9], ["life_fish1", 5, 10.5, 7.2, 0.9, 1.7, 1.0, 1.0], ["life_fish2", 4, 5.2, 7.8, 0.8, 1.6, 0.6, 0.8], ["life_jelly", 3, 8.8, 8.4, 0.28, 18.0, 1.3, 1.0]],
}
var _life := {}


func live(_dt: float) -> void:
	for t: String in LIFE:
		var homes := marks.filter(func(m: Landmark) -> bool: return m.theme == t)
		if homes.is_empty() and not _life.has(t):
			continue
		if not _life.has(t):
			_life[t] = LIFE[t].map(func(e: Array) -> MultiMeshInstance3D: return park.world.multi(Catalog.mesh(e[0]), []))
		for k in LIFE[t].size():
			var e: Array = LIFE[t][k]
			var mm: MultiMesh = (_life[t][k] as MultiMeshInstance3D).multimesh
			var n := homes.size() * int(e[1])
			if mm.instance_count != n:
				mm.instance_count = n
			var i := 0
			for m: Landmark in homes:
				var way := signf(0.5 - (k % 2)) if t == "sea" else 1.0
				for j in int(e[1]):
					var lag: float = float(e[5]) * (j + (1 if e[0] == "life_wagon" else 0)) + (1.87 * k if t == "garden" else 0.0) + (sin(j * 5.1 + k) * 0.7 if t == "sea" else 0.0)
					var r: float = float(e[2]) + (sin(j * 3.3 + k) * 1.1 if t == "sea" else 0.0)
					var a: float = (Game.gtime * float(e[4]) * 1.3 - lag) / r * way
					var up: float = float(e[3]) + sin(Game.gtime * 1.1 + j * 1.7 + k) * float(e[6]) * (0.6 if t != "garden" else 1.0)
					if t == "garden":
						up = float(e[3]) + absf(sin(Game.gtime * 7.0 + j * 2.0 + k)) * 0.05
					var p := m.position + Vector3(cos(a) * r, up, sin(a) * r)
					var lean := 0.35 if e[0] == "life_plane" else 0.0
					var b := Basis(Vector3.UP, -a + (0.0 if way > 0.0 else PI)) * Basis(Vector3.FORWARD, lean) if e[0] != "life_jelly" else Basis(Vector3.UP, a)
					var sq := 1.0 + sin(Game.gtime * 2.2 + j) * 0.08 if e[0] == "life_jelly" else 1.0
					mm.set_instance_transform(i, Transform3D(b.scaled(Vector3(1.0 / sq, sq, 1.0 / sq) * float(e[7])), p))
					i += 1
