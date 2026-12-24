class_name Themes
extends RefCounted
## Themenwelten. Ein Wahrzeichen macht den Boden ringsum zur eigenen Welt. Was hineinpasst, bringt Sterne,
## und jeder Stern macht die Bahnen und Buden dort beliebter.

const R := 8.5                     ## Umkreis in Kacheln
const LIST := ["pirate", "jungle", "space", "fairy"]   ## Reihenfolge = Farbkanäle der Bodenkarte
const T := {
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
var _tex: ImageTexture
var _mm := {}


func _init(p: Park) -> void:
	park = p


func tick(dt: float) -> void:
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
			if of(b.id) == m.theme:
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
	return b.world.stars * (0.06 if of(b.id) == b.world.theme else 0.035)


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


## Bodenkarte: ein Farbkanal je Welt.
func paint() -> void:
	var n := Park.N
	var b := PackedByteArray()
	b.resize(n * n * 4)
	for m in marks:
		var q := m.mid()
		var ch := LIST.find(m.theme)
		for y in range(int(q.y - R) - 1, int(q.y + R) + 2):
			for x in range(int(q.x - R) - 1, int(q.x + R) + 2):
				var c := Vector2i(x, y)
				if not Park.inside(c) or near(Vector2(x + 0.5, y + 0.5)) != m:
					continue
				b[Park.ix(c) * 4 + ch] = int(clampf((R - Vector2(x + 0.5, y + 0.5).distance_to(q)) / 1.4, 0.0, 1.0) * 255.0)
	var img := Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, b)
	if _tex == null:
		_tex = ImageTexture.create_from_image(img)
		park.world.ground_mat.set_shader_parameter("zones", _tex)
	else:
		_tex.update(img)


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
