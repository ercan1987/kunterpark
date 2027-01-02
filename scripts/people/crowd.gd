class_name Crowd
extends Node3D
## Verwaltet alle Besucher und zeichnet sie mit wenigen MultiMeshes.

const MOST := 2000                 ## mehr Besucher gibt es nie
const ROOM := [300, 500, 800, 1150, 1550, MOST]  ## so viele passen auf die Insel, je Ausbaustufe
const MAX := 420                   ## Platz für die fein gezeichneten Leute in der Nähe, die Listen wachsen bei Bedarf
const BEAT := 0.2                  ## in der Ferne denkt jeder nur so oft (Sekunden Spielzeit), dazwischen läuft er auf der Grafikkarte weiter
const NIGH := [26.0, 34.0, 46.0, 58.0]  ## bis hier (Abstand) die großen Figuren, je Grafikstufe; dahinter guest_tiny
const NIGH_MOST := [70, 120, 200, 300]     ## und höchstens so viele: Steht alles voll, rückt die Grenze näher heran
const SOFT := 200.0
const ICON_MAX := 460
const HATS := 25
const STYLES := 9                  ## Frisuren, siehe ModelsFolk
const NEAR := 210.0                ## bis hier (Abstand im Quadrat) sind die Leute fein gezeichnet
const HELD := ["ice", "fries", "cup", "pizza", "burger", "donut", "floss", "popcorn", "pretzel", "fruit", "plush", "umbrella", "duck", "pinwheel", "lolly", "pokal", "trash", "map", "camera", "bigbear", "horse", "sword"]
const FOOD := ["ice", "fries", "cup", "pizza", "burger", "donut", "floss", "popcorn", "pretzel", "fruit", "lolly"]
const ICONS := ["heart", "burger", "drink", "toilet", "sad", "smile", "money", "sick", "ticket", "trash", "clock", "sleepy", "hand", "question", "star", "party", "sun", "photo", "bubbles", "search", "cry", "butterfly", "gift", "spark", "seat", "bed", "droplet", "idea", "music", "wrench", "megaphone", "handshake"]

var park: Park
var list: Array[Guest] = []
var wishes := {}
var _coming: Array = []            ## [{n, t, from, way, cell, until}] Leute, die gerade aussteigen
var _air: Array = []               ## was gerade durch die Luft fliegt
var _pool: Array[MeshInstance3D] = []
var _tags: Array[Label3D] = []
var _tag_t: Array[float] = []
var _body: MultiMesh
var spot := Vector3.ZERO           ## hier steht gerade noch eine Kamera (Fahrtfoto)
var lens: Camera3D                 ## Kamera dafür: Wer ihr zu nah ist, würde durchgeschnitten und bleibt weg
var _plain := false                ## langsames Gerät: alle einfach
var _far: MultiMesh                ## neuer Look: weiter weg reichen einfache Körper
var _shadow: MultiMesh
var _tiny: MultiMesh               ## alle in der Ferne, jeder mit festem Platz (Guest.slot)
var _blob: MultiMesh
var _far_mat: Array[ShaderMaterial] = []
var _tb := PackedFloat32Array()
var _tiny_dirty := false
var _free: Array[int] = []
var _since := 0.0                  ## auf diesen Zeitpunkt sind die Orte in _tb zurückgerechnet
var clock := 0.0
var beat := BEAT                   ## so lange dauert es gerade bis zum nächsten Schritt
var _next := 0                     ## wer in der Ferne als Nächstes dran ist
var _close: Array[Guest] = []
var _riders: Array[Guest] = []     ## sitzen weit weg in einer Bahn, müssen also jedes Bild mit
var _moods: Array[Guest] = []      ## weit weg, aber mit Bild über dem Kopf
var _balls: Array[Guest] = []      ## weit weg mit Ballon
var _eye := Vector3.ZERO
var _reach := 40.0                 ## Grenze zwischen nah und fern, siehe NIGH
var _look := Basis.IDENTITY
var _tan := Vector2.ONE
var _seen := Basis.IDENTITY
var _seen_at := Vector3.INF
var _hair: Array[MultiMesh] = []
var _balloon: MultiMesh
var _helm: MultiMesh               ## Luftblasen um die Köpfe, nur unter Wasser
var _bubble: MultiMesh
var _held := {}
var _hats: Array[MultiMesh] = []
var player: PlayerGuest
var _fam: Family                   ## steigt gerade aus
var _fam_plan := Vector2i.ZERO
var _lose_t := 150.0
var _rare_t := 70.0
var _rare_next := ""
var lost: Family = null            ## Familie, der gerade ein Kind fehlt
var lost_marker: Node3D
var inspector_due := false
var _ins := {}
var _stat_t := 0.0
var _hint_t := 25.0
var _near := 0.0
var _near_t := -9999


signal child_lost(f: Family)
signal lost_helped(f: Family)
signal lost_found(f: Family, g: Guest, who: String)


func _ready() -> void:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/crowd.gdshader")
	_body = _mm("guest_body", m, false)
	_far = _mm("guest_simple", m, false)
	_shadow = _mm("guest_shadow", m, true)
	(get_child(-1) as MultiMeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	for n: String in ["guest_tiny", "guest_blob"]:
		var fm := ShaderMaterial.new()
		fm.shader = preload("res://shaders/crowd_far.gdshader") if n == "guest_tiny" else preload("res://shaders/crowd_blob.gdshader")
		_far_mat.push_back(fm)
	_tiny = _mm("guest_tiny", _far_mat[0], false)
	_blob = _mm("guest_blob", _far_mat[1], false)
	for h in STYLES * 2:       # erst alle Frisuren für die Nähe, dann dieselben für die Ferne
		_hair.push_back(_mm(("guest_hair%d" if h < STYLES else "guest_hairfar%d") % (h % STYLES), m, false))
	var lm := ShaderMaterial.new()
	lm.shader = preload("res://shaders/balloon.gdshader")
	_balloon = _mm("guest_balloon", lm, true)
	if Game.isle == "deep":
		var hm := ShaderMaterial.new()
		hm.shader = preload("res://shaders/helm.gdshader")
		var ball := SphereMesh.new()
		ball.radius = 0.40
		ball.height = 0.80
		ball.radial_segments = 20
		ball.rings = 10
		_helm = _mm("guest_shadow", hm, false)
		_helm.mesh = ball
		(get_child(-1) as MultiMeshInstance3D).sorting_offset = 1.0
	for h: String in HELD:
		if not h in FOOD:
			_held[h] = _mm("held_" + h, m, false)
			continue
		for n in 3:
			var cut: Array = ModelsFood.CUT[h]
			var fm := ShaderMaterial.new()
			fm.shader = m.shader
			fm.set_shader_parameter("eat_dir", (cut[0] as Vector3).normalized())
			fm.set_shader_parameter("eat_hi", cut[1][n])
			fm.set_shader_parameter("eat_lo", cut[2][n])
			fm.set_shader_parameter("eat_in", Color(cut[3]))
			_held[h + str(n + 1)] = _mm("held_%s%d" % [h, n + 1], fm, false)
	for h in HATS:
		_hats.push_back(_mm("hat%d" % h, m, false))
	# Gedankenblasen
	var img := Image.create(128 * 8, 128 * 4, true, Image.FORMAT_RGBA8)
	for i in ICONS.size():
		var s := Catalog.icon(ICONS[i]).get_image()
		if s.is_compressed():
			s.decompress()
		s.convert(Image.FORMAT_RGBA8)
		s.clear_mipmaps()
		s.fix_alpha_edges()
		img.blit_rect(s, Rect2i(0, 0, 128, 128), Vector2i(i % 8 * 128, i / 8 * 128))
	img.generate_mipmaps()
	var bm := ShaderMaterial.new()
	bm.shader = preload("res://shaders/bubble.gdshader")
	bm.set_shader_parameter("atlas", ImageTexture.create_from_image(img))
	_bubble = MultiMesh.new()
	_bubble.transform_format = MultiMesh.TRANSFORM_3D
	_bubble.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2(0.95, 0.95)
	_bubble.mesh = q
	_bubble.instance_count = ICON_MAX
	_bubble.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _bubble
	mi.material_override = bm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-260, -10, -330), Vector3(520, 90, 560))
	add_child(mi)


func _mm(mesh_name: String, m: Material, shadow: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = Catalog.mesh(mesh_name)
	mm.instance_count = MAX
	mm.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.custom_aabb = AABB(Vector3(-260, -10, -330), Vector3(520, 90, 560))
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mm


## Auf langsamen Geräten bekommen die Leute einfachere Körper.
func simple(on: bool) -> void:
	_plain = on


## So viele Besucher möchte der Park gerade anlocken.
func wanted() -> int:
	return int(pulls().sum)


## Alle, die nicht schon auf dem Heimweg sind.
func staying() -> int:
	var n := 0
	for g in list:
		if g.state != Guest.LEAVE:
			n += 1
	return n


## Wie viele dürfen noch kommen? Wer vor dem Tor steht, zählt schon mit, wer draußen auf dem Heimweg ist, nicht mehr.
func free_room() -> int:
	var n := 0
	for g in list:
		if g.state == Guest.ARRIVE or g.state == Guest.TICKET:
			n += 1
	return maxi(0, cap() - Game.guests - n)


## So viele Leute passen in den Park, das hängt nur von der Größe der Insel ab.
func cap() -> int:
	return ROOM[clampi(park.land, 0, Park.LANDS)]


## Woraus sich die Besucherzahl ergibt, auch zum Nachlesen im Parkbuch.
## Jede neue Art zieht voll, dieselbe noch mal weniger. Ab SOFT bringt jede weitere Bahn noch gut die Hälfte.
func pulls() -> Dictionary:
	var kinds := {}
	var o := {"rides": 0.0, "shops": 0.0, "deco": 0.0, "stay": 0.0, "same": 0}
	for b in park.buildings:
		if b is Ride and b.is_open() and park.connected(b):
			var d: float = b.def.draw * (1.0 + 0.6 * (b.level - 1))
			if b is Coaster:
				d = 12.0 + (b as Ride).joy() * 0.24
			if kinds.has(b.id):
				o.same += 1
			o.rides += d * (0.45 if kinds.has(b.id) else 1.0)
			kinds[b.id] = true
		elif b is Shop:
			o.shops += b.def.draw * (0.35 if kinds.has(b.id) else 1.0)
			kinds[b.id] = true
		elif b.def.cat == "deco":
			o.deco += 0.22
		elif b is Hotel:
			o.stay += b.def.draw + (b as Hotel).sleepers.size() * 0.8
		elif b is AirPad and park.connected(b):
			o.stay += b.def.draw * (0.4 if kinds.has(b.id) else 1.0)
			kinds[b.id] = true
	o.deco += park.themes.stars() * 2.5
	o.stay += park.outside.draw_power()
	var w: float = 6.0 + o.rides + o.shops + o.deco + o.stay
	o.base = w
	o.mood = clampf(Game.happiness / 62.0, 0.45, 1.3)
	o.gate = park.desk.pull()
	o.fame = park.buzz.fame()
	o.ads = park.buzz.ad_pull()
	o.more = (1.08 if park.parade.done_today else 1.0) * (1.1 if park.research.has("post") else 1.0) * (1.1 if park.season.fest else 1.0) * (Tale.PULL if Tale.lit() else 1.0) * park.director.fx("guests") * float(Tour.now.get("crowd", 1.0))
	w *= o.mood * o.gate * o.fame * o.ads * o.more
	if w > SOFT:
		w = SOFT + (w - SOFT) * 0.55
	o.want = 5 if kinds.is_empty() else int(w)
	o.cap = cap()
	o.sum = mini(int(o.want), int(o.cap))
	return o


## Wie viele Leute sind im Umkreis? Für das Stimmengewirr.
func near(p: Vector3, r: float) -> float:
	var ms := Time.get_ticks_msec()
	if ms - _near_t > 600:
		_near_t = ms
		_near = 0.0
		for g in list:
			var d := g.pos.distance_to(p)
			if d < r:
				_near += 1.0 - d / r * 0.6
	return _near


## Zu einem großen Park fahren größere Schiffe, Busse und Züge.
func bigger() -> float:
	return 1.0 + 0.8 * park.land


## Passen die Leute noch an die Kasse? Wenn nicht, bleiben sie in Boot und Bus, bis vorne Platz ist.
func _let_out(n: int) -> int:
	var soon := 0
	for a: Dictionary in _coming:
		soon += int(a.n) if a.cell in Park.GATE_CELLS and not a.get("astray", false) else 0
	for g in list:
		if g.state == Guest.ARRIVE and g.ticket == "" and not g.astray:
			soon += 1
	var most := park.desk.room(soon)
	if most < n:
		park.desk.full = 25.0
	return mini(n, most)


func ferry_arrived() -> void:
	var missing := wanted() - staying()
	var rush := park.director.take_rush()
	if missing > 0 or rush > 0:
		var n := (clampi(int(ceil(missing * 0.45)), 2, int(26 * bigger())) if missing > 0 else 0) + rush
		n = _let_out(clampi(n, 0, free_room()))
		Sfx.at("horn", Vector3(0, 2, 106), 0.7)
		_coming.push_back({"n": n, "t": 0.0, "from": Vector3(0, 0.29, 104.0), "way": [Vector3(0, 0.29, 90.0), Vector3(0, 0.0, 88.0)], "cell": Park.GATE_CELLS[0], "until": 8.0})


## Bus, Bahn, Boot, Auto oder Luftschiff ist da: höchstens so viele, wie Platz ist und der Park anlockt.
func arrived(cap_: int, from: Vector3, way: Array, cell: Vector2i, secs: float, plot := "", car := 0, astray := false) -> int:
	var soon := 0
	for a: Dictionary in _coming:
		soon += int(a.n)
	var n := clampi(mini(wanted() - staying(), free_room()) - soon, 0, int(cap_ * bigger()))
	if n > 0 and cell in Park.GATE_CELLS and not astray:
		n = _let_out(n)
	if n > 0:
		_coming.push_back({"n": n, "t": 0.0, "from": from, "way": way, "cell": cell, "until": secs, "plot": plot, "car": car, "astray": astray})
	return n


# --- Fliegende Dinge ------------------------------------------------------------------

## Wirft ein Ding im Bogen von a nach b.
func toss(kind: String, a: Vector3, b: Vector3, secs: float, up: float, into := false) -> void:
	if _air.size() >= 40 or a.distance_to(Sfx.listener) > Sfx.reach * 2.2 + 12.0:
		return
	var m: MeshInstance3D
	if _pool.is_empty():
		m = MeshInstance3D.new()
		m.material_override = park.world.toy
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
	else:
		m = _pool.pop_back()
	m.mesh = Catalog.mesh("toss_" + kind)
	m.visible = true
	m.position = a
	m.scale = Vector3.ONE
	_air.push_back({"m": m, "a": a, "b": b, "t": 0.0, "d": secs, "u": up, "in": into})


## Kleine Zahl, die über der Kasse aufsteigt.
func price_tag(p: Vector3, amount: int) -> void:
	if Sfx.reach > 48.0 or p.distance_to(Sfx.listener) > 30.0:
		return
	var i := _tag_t.find(0.0)
	if i < 0:
		if _tags.size() >= 12:
			return
		var l := Label3D.new()
		l.font = UiKit.bold
		l.font_size = 64
		l.pixel_size = 0.0075
		l.outline_size = 18
		l.outline_modulate = Color("7a4a00")
		l.modulate = Color("ffe04a")
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(l)
		_tags.push_back(l)
		_tag_t.push_back(0.0)
		i = _tags.size() - 1
	_tags[i].text = "+%d" % amount
	_tags[i].position = p
	_tags[i].visible = true
	_tag_t[i] = 1.2


func _fly(dt: float) -> void:
	var i := _air.size() - 1
	while i >= 0:
		var f: Dictionary = _air[i]
		f.t += dt / f.d
		var k := minf(1.0, f.t)
		f.m.position = (f.a as Vector3).lerp(f.b, k) + Vector3.UP * sin(k * PI) * f.u
		if f["in"]:                    # verschwindet im Maul
			f.m.scale = Vector3.ONE * clampf((1.0 - k) * 4.0, 0.2, 1.0)
		f.m.rotation = Vector3(k * 7.0, k * 5.0, 0)
		if k >= 1.0:
			f.m.visible = false
			_pool.push_back(f.m)
			_air.remove_at(i)
		i -= 1
	for j in _tags.size():
		if _tag_t[j] > 0.0:
			_tag_t[j] = maxf(0.0, _tag_t[j] - dt)
			_tags[j].position.y += dt * 0.7
			_tags[j].modulate.a = minf(1.0, _tag_t[j] * 2.5)
			_tags[j].outline_modulate.a = _tags[j].modulate.a
			_tags[j].visible = _tag_t[j] > 0.0


var first_person := false


func enter_player() -> PlayerGuest:
	if player == null:
		player = PlayerGuest.new()
		player.setup(park, self)
		join(player)
	return player


## Mitspieler und die eigene Figur sind immer „nah“.
func join(g: Guest) -> void:
	list.push_back(g)
	g.last = clock
	_come_near(g)


func leave_player() -> void:
	if player:
		player.quit()
		drop(player)
		player = null
	first_person = false


# --- Frau Penibel -----------------------------------------------------------------

func _make_inspector(g: Guest) -> void:
	inspector_due = false
	g.inspector = true
	g.name = "Frau Penibel"
	g.scale = 1.2
	g.shirt = Color("4b4668")
	g.hair = Color("b9b4c9")
	g.hair_type = 1
	g.hat = 1
	g.money = 200
	g.stay = 120.0
	_ins = {"litter": 0, "pretty": 0.0, "n": 0}


func inspect(g: Guest) -> void:
	_ins.n += 1
	if park.litter.has(g.cell):
		_ins.litter += park.litter[g.cell].size()
	_ins.pretty += minf(1.0, park.beauty[Park.ix(g.cell)] / 9.0)
	g.show("search", 3.0)


func inspector_done(_g: Guest) -> void:
	var n := maxi(1, _ins.n)
	var broken := park.buildings.filter(func(b: Building) -> bool: return b is Ride and (b as Ride).state == Ride.BROKEN).size()
	var clean := clampf(1.0 - float(_ins.litter) / n * 5.0, 0.0, 1.0)
	var pretty := clampf(float(_ins.pretty) / n * 1.5, 0.0, 1.0)
	var kinds := clampf((park.count_kinds("ride") * 2 + park.count_kinds("shop") + park.count_kinds("game")) / 14.0, 0.0, 1.0)
	var score := int(clean * 25 + pretty * 25 + kinds * 20 + Game.happiness * 0.3 - broken * 8)
	var need := int(minf(85.0, 42.0 + park.director.level() * 8.0))
	var best := {"sauberer sein": clean, "mehr Deko haben": pretty, "mehr verschiedene Bahnen und Buden haben": kinds, "besser gelaunte Besucher haben": Game.happiness / 100.0}
	var worst := "sauberer sein"
	for k: String in best:
		if best[k] < best[worst]:
			worst = k
	if score >= need:
		var prize := int(snappedf(700 * park.director.level(), 50))
		Game.earn(prize)
		Game.count_stat("inspector")
		Sfx.ui("fanfare")
		Game.say.emit(Loc.f("Frau Penibel gibt %d von 100 Punkten. Bestanden! Du bekommst %s Münzen.", [score, UiKit.num(prize)]))
	else:
		Game.say.emit(Loc.f("Frau Penibel gibt %d Punkte, nötig waren %d. Dein Park könnte %s.", [score, need, worst]))


## Neuer Gast, der zu einer Familie gehören kann. room: so viele kommen noch.
func spawn_any(room: int) -> Guest:
	var g := spawn()
	if _fam == null and randf() < 0.36:
		var p := Family.plan()
		var old := Regulars.returning(self)
		if not old.is_empty():
			var big: int = old.who.filter(func(w: Dictionary) -> bool: return w.big).size()
			p = Vector2i(big, old.who.size() - big)
		if p.x + p.y <= room:
			_fam = Family.new(park)
			_fam_plan = p
			if not old.is_empty():
				_fam.become(old)
	if _fam:
		var big := _fam_plan.x > 0
		if big:
			_fam_plan.x -= 1
		else:
			_fam_plan.y -= 1
		_fam.add(g, big)
	return g


func fam_done() -> void:
	if _fam and _fam_plan == Vector2i.ZERO:
		_fam = null


func families() -> Array:
	var o := {}
	for g in list:
		if g.fam:
			o[g.fam] = true
	return o.keys()


## Seltene Besucher: höchstens einer auf einmal. Über ihm funkelt es, damit man ihn entdecken kann.
func _rare(dt: float) -> void:
	_rare_t -= dt
	if _rare_t > 0.0:
		return
	_rare_t = 5.0
	var here: Guest = null
	for g in list:
		if g.rare != "":
			here = g
	if here:
		if not here.met and here.state != Guest.RIDE:
			Fx.burst(park, here.pos + Vector3.UP * (1.5 * here.scale), "stars", 0.5)
			here.show("spark", 1.6)
		return
	if Game.mode == "visit" or list.size() < 12:
		return
	_rare_t = randf_range(80.0, 150.0)
	_rare_next = Rares.choose(park)
	if _rare_next != "" and Game.album.is_empty() and not Game.free_mode() and Game.mission > 6:
		Game.say.emit("Ich glaube, da kommt ein besonderer Gast! Wenn über jemandem Sterne funkeln, tippe ihn an.")


## Ab und zu läuft ein Kind einem Schmetterling nach. Immer nur eins auf einmal.
func _lose(dt: float) -> void:
	if lost:
		if lost.lost == null or lost.list.is_empty():
			lost = null
			_lose_t = randf_range(150.0, 260.0)
		return
	if Game.stars < 2 or list.size() < 25:
		return
	_lose_t -= dt
	if _lose_t > 0.0:
		return
	_lose_t = 6.0
	var f := families()
	f.shuffle()
	for x: Family in f:
		var k := x.can_lose()
		if k and x.lose(k):
			lost = x
			child_lost.emit(x)
			return


func spawn() -> Guest:
	var g := Guest.new()
	g.setup(park, self)
	g.hyped = park.buzz.lured()
	list.push_back(g)
	g.last = clock
	if park.season:
		park.season.wears(g)
	return g


## Nach dem Laden ist der Park gleich wieder belebt.
func prefill(n: int) -> void:
	var spots: Array[Vector2i] = []
	for i in Park.N * Park.N:
		if park.path[i]:
			spots.push_back(Park.at_ix(i))
	for i in clampi(cap() - 20 - list.size(), 0, n):
		var g := spawn_any(n - i)
		g.state = Guest.WALK
		g.cell = spots.pick_random() if g.fam == null or g.fam.lead == g else g.fam.lead.cell
		if g.fam:
			g.off = g.fam.slot(g)
			fam_done()
		g.prev = g.cell
		g.pos = Park.pos_of(g.cell)
		g.target = g.pos
		g.age = randf_range(0, 120)
		g.ticket = "band" if randf() < 0.2 else "day"


func forget(b: Building) -> void:
	for g in list:
		if g.goal == b or g.spot.get("b") == b:
			var busy := g.state in [Guest.LINE, Guest.SERVE, Guest.INSIDE, Guest.PLAY, Guest.SPOT, Guest.SLEEP]
			g._drop_goal()
			g.hidden = false
			if busy:
				g.state = Guest.FREE if g.is_player else Guest.WALK
				g.pos.y = 0.0
				g.target = g._spot(g.cell)


func wish(what: String, at: Variant = null) -> void:
	wishes[what] = int(wishes.get(what, 0)) + 1
	if at is Vector3:
		var l: Array = _where.get_or_add(what, [])
		if l.size() < 80:
			l.push_back(at)
	park.director.note("wish", what)


func cheer_all() -> void:
	for g in list:
		if g.state == Guest.WALK:
			g.state = Guest.CHEER
			g.t = randf_range(2, 5)
			g.feel(4.0, ["party", "star", "heart"].pick_random())


## Wer nah ist, lebt jedes Bild. Alle anderen kommen reihum dran und holen dann die Zeit nach, die inzwischen vergangen ist.
func _live(dt: float) -> void:
	clock += dt
	beat = clampf(BEAT * sqrt(maxf(Game.speed, 1.0)) * (1.6 if Look.level < 2 else 1.0), BEAT, 0.45)
	Guest.world_now(park)
	park.fresh = 0
	for g: Guest in _close.duplicate():
		if g.near:
			_step(g)
	var n := list.size()
	var todo := ceili(n * dt / beat) if n > 0 else 0
	var seen := 0
	while todo > 0 and seen < n and not list.is_empty():
		seen += 1
		_next = (_next + 1) % list.size()
		var g := list[_next]
		if g.near:
			continue
		todo -= 1
		if clock - g.last < 0.02:
			continue
		_step(g)
		if g.state == Guest.GONE:
			_next -= 1
			continue
		if _wants_near(g):
			_come_near(g)
		else:
			_enter_slot(g)


func _step(g: Guest) -> void:
	var owed := minf(clock - g.last, 1.2)
	g.last = clock
	while owed > 0.0001:
		var h := minf(owed, 0.1 if g.near else 0.45)
		owed -= h
		g.tick(h)
		if not g.near and g.vel == Vector2.ZERO and g.state in [Guest.WALK, Guest.ARRIVE, Guest.LEAVE]:
			g.tick(0.0)            # gerade angekommen: gleich die neue Richtung holen
		if g.state == Guest.GONE:
			_gone(g)
			return


func _gone(g: Guest) -> void:
	if g.fam:
		g.fam.gone(g)
	park.buzz.left(g)
	if g.car > 0:
		park.outside.got_home(g.came, g.car)
	drop(g)


## Jemanden aus allen Listen nehmen.
func drop(g: Guest) -> void:
	list.erase(g)
	_close.erase(g)
	g.near = false
	_leave_slot(g)


func drop_all() -> void:
	for g in list.duplicate():
		drop(g)
	lost = null


## Nur diese Leute bleiben (für Prüfungen).
func only(l: Array[Guest]) -> void:
	drop_all()
	for g in l:
		join(g)


func tick(dt: float) -> void:
	park.desk.tick(dt)
	for a: Dictionary in _coming.duplicate():
		a.t -= dt
		a.until -= dt
		if not a.has("gap"):           # viele auf einmal steigen auch schneller aus
			a["gap"] = minf(0.22, float(a.until) * 0.85 / maxi(1, a.n))
		while a.t <= 0.0 and a.n > 0 and list.size() < MOST + 300:
			a.t += a.gap
			a.n -= 1
			var g := spawn_any(a.n + 1)
			if inspector_due and g.fam == null:
				_make_inspector(g)
			if _rare_next != "" and g.fam == null and not g.inspector:
				Rares.dress(g, _rare_next)
				_rare_next = ""
			g.came = str(a.get("plot", ""))
			g.car = int(a.get("car", 0))
			g.astray = bool(a.get("astray", false))
			var side := Vector3(randf_range(-1.2, 1.2), 0, 0)
			if g.fam:
				side.x = clampf(g.fam.slot(g).x + g.fam.side * 2.0 - 0.3, -1.2, 1.2)
				g.off = Vector2(side.x * 0.5, 0)
				fam_done()
			g.pos = a.from + side * (1.0 if a.way.size() < 4 else 0.4)
			g.cell = a.cell
			for w: Vector3 in a.way:
				g.way.push_back(w + side * (0.4 if a.cell not in Park.GATE_CELLS or a.way.size() > 3 else 1.0))
			if a.cell in Park.GATE_CELLS:
				var gx := signf(g.off.x if g.fam == null else g.fam.lead.off.x) + g.off.x
				g.cell = Park.GATE_CELLS[0] if gx < 0.0 else Park.GATE_CELLS[1]
		if a.n <= 0 or a.until <= 0.0:
			_coming.erase(a)
	_fly(dt)
	_live(dt)
	_lose(dt)
	_rare(dt)
	_stat_t -= dt
	if _stat_t <= 0.0:
		_stat_t = 0.5
		var s := 0.0
		var n := 0
		for g in list:
			if (g.inside() or g.astray) and not g.is_player:
				s += g.happy
				n += 1
		Game.guests = n
		Game.happiness = lerpf(Game.happiness, s / n, 0.25) if n > 0 else 75.0
		_milestone()
		Game.stats_changed.emit()
	_hint_t -= dt
	if _hint_t <= 0.0:
		_hint_t = 32.0
		_hints()


const MARKS := [250, 500, 1000, 1500, 1980]

## So voll war es noch nie: Theo freut sich, und es gibt einen Bonus.
func _milestone() -> void:
	var m := int(Game.stats.get("crowd_mark", 0))
	if m >= MARKS.size() or Game.guests < int(MARKS[m]) or Game.mode == "visit" or not park.director.running:
		return
	Game.stats["crowd_mark"] = m + 1
	Sfx.ui("fanfare")
	cheer_all()
	if not Game.free_mode():
		var bonus: int = [3000, 10000, 40000, 100000, 300000][m]
		Game.earn(bonus)
		Game.toast.emit(Loc.f("%s Besucher! +%s Münzen", [UiKit.num(int(MARKS[m])) if m < 4 else "2.000", UiKit.num(bonus)]), "people")
	match m:
		0: Game.say.emit("Zweihundertfünfzig Besucher auf einmal! So voll war es noch nie. Du bist der beste Parkchef der Welt!")
		1: Game.say.emit("Fünfhundert Besucher! Mir wird ganz schwindelig vom Zählen. Jetzt brauchst du viele Buden und viele Helfer!")
		2: Game.say.emit("Tausend! Tausend Besucher! Ich hab dreimal nachgezählt. Das ist ein echter Riesenpark!")
		3: Game.say.emit("Fünfzehnhundert Besucher! So viele Leute wohnen sonst in einem ganzen Dorf!")
		_: Game.say.emit("Zweitausend Besucher! Mehr passen wirklich nicht auf die Insel. Du hast es geschafft, das ist der größte Park der Welt!")


func _hints() -> void:
	var best := ""
	var bn := 2 + list.size() / 80        # in einem Riesenpark fällt eine Handvoll nicht auf
	for k: String in wishes:
		if wishes[k] > bn:
			bn = wishes[k]
			best = k
	wishes.clear()
	var at: Variant = null
	if _where.has(best):
		at = _thick(_where[best])
	_where.clear()
	if park.litter_count() > 24 + list.size() / 12 and park.staff.count("cleaner") < 1 + int(list.size() / (28.0 * park.roomy() * park.roomy())):
		if Game.tell("trash", "Iih, hier liegt viel Müll! Stell noch einen Putzi ein oder bau Müllmonster auf.", _dirtiest()):
			return
	match best:
		"thief": Game.tell(best, Loc.f("Die Besucher ärgern sich über Frechdachse. %s", ("Mehr Wachis oder Kameras helfen!" if park.staff.count("watch") else "Ein Wachi passt auf!" if Game.is_unlocked("watch") else "Tippe sie an, dann laufen sie weg!")), park.rascals.busiest(at))
		"broken": Game.tell(best, "Viele wollten mit einer Bahn fahren, die kaputt ist. Hämmere selbst mit, oder stell einen Schraubi mehr ein!", _broken())
		"tired": Game.tell(best, "Viele Beine sind müde! Stell Bänke an die Wege. Sie passen jetzt auch direkt auf den Weg.", at)
		"toilet": Game.tell(best, "Oje, die Besucher zappeln schon! Es fehlt ein offenes Klohäuschen in der Nähe, sonst gibt es Pfützen.", at)
		"thirst": Game.tell(best, "Viele Besucher haben Durst. Bau noch eine Limobude!" if park.count("drink") else "Viele Besucher haben Durst. Bau doch eine Limobude!", at)
		"hunger": Game.tell(best, "Die Bäuche knurren! Eine Eis- oder Pommesbude hilft.", at)
		"bored": Game.tell(best, "Einigen Besuchern ist langweilig. Eine neue Bahn oder eine Spielbude wäre toll!", at)
		"price": Game.tell(best, "Manchen Besuchern ist etwas zu teuer. Im Parkbuch siehst du die Preise von Kasse, Bahnen und Buden.", at)
		"line": Game.tell(best, Loc.f("Die Schlangen sind lang! %s", ("Mehr Tempo an der Kasse hilft, sieh im Parkbuch nach." if park.desk.waiting() > 12 + 10 * park.land and park.desk.level < Desk.TOP else "Noch eine Bahn verteilt die Leute besser.")), at)


var _where := {}                    ## Wunsch -> Orte, an denen er zuletzt entstanden ist

## Der Ort, um den herum die meisten anderen liegen.
static func _thick(l: Array, r := 9.0) -> Variant:
	var best: Variant = null
	var bn := 0
	for i in range(0, l.size(), maxi(1, l.size() / 24)):
		var n := 0
		for q: Vector3 in l:
			n += int(q.distance_squared_to(l[i]) < r * r)
		if n > bn:
			bn = n
			best = l[i]
	return best


## Wo liegt gerade am meisten Müll?
func _dirtiest() -> Variant:
	var l := []
	for c: Vector2i in park.litter:
		for k in mini(4, (park.litter[c] as Array).size()):
			l.push_back(Park.pos_of(c))
	return _thick(l, 7.0)


func _broken() -> Variant:
	var l := park.buildings.filter(func(b: Building) -> bool: return b is Ride and (b as Ride).state == Ride.BROKEN)
	l.sort_custom(func(a: Ride, b: Ride) -> bool: return a.timer > b.timer)
	return l[0] if not l.is_empty() else null


func pick(cam: Camera3D, screen: Vector2) -> Guest:
	var best: Guest = null
	var bd := 26.0
	for g in list:
		if g.is_player:
			continue
		var p := g.pos + Vector3.UP * 0.5
		if cam.is_position_behind(p):
			continue
		var d := cam.unproject_position(p).distance_to(screen)
		if d < bd:
			bd = d
			best = g
	return best


# --- Zeichnen -------------------------------------------------------------------------------
# Nah: große Figuren, jedes Bild neu eingetragen. Fern: guest_tiny, jeder hat einen festen Platz und wird nur nach seinem Schritt neu eingetragen.

## Steht er so nah und so im Blick, dass man ihn genau sehen kann?
func _wants_near(g: Guest) -> bool:
	if g.is_player:
		return true
	var v := g.pos - _eye
	var d := v.length_squared()
	if d < 90.0 or spot != Vector3.ZERO and g.pos.distance_squared_to(spot) < NEAR:
		return true
	if g.state == Guest.BOARD and d < 6400.0 and _close.size() < 420:      # der Hüpfer in den Sitz
		return true
	var far := _reach + (3.0 if g.near else 0.0)
	if d > far * far:
		return false
	var z := -v.dot(_look.z)
	return z > -2.0 and absf(v.dot(_look.x)) < z * _tan.x + 4.0 and absf(v.dot(_look.y)) < z * _tan.y + 4.0


func _come_near(g: Guest) -> void:
	if g.near:
		return
	g.near = true
	_close.push_back(g)
	_leave_slot(g)


func _go_far(g: Guest) -> void:
	g.near = false
	_close.erase(g)
	_enter_slot(g)


func _leave_slot(g: Guest) -> void:
	if g.slot < 0:
		return
	for k in 12:
		_tb[g.slot * 20 + k] = 0.0
	_free.push_back(g.slot)
	g.slot = -1
	g.seen_t = -1.0
	_tiny_dirty = true


static func hair_code(c: Color, long: bool) -> float:
	var h := roundi(clampf(c.r, 0, 1) * 15.0) * 128 + roundi(clampf(c.g, 0, 1) * 15.0) * 8 + roundi(clampf(c.b, 0, 1) * 7.0) + 1
	return -float(h) if long else float(h)


## Den Platz in der Fernliste neu beschreiben: Ort, Tempo, Farben, Haltung.
func _enter_slot(g: Guest) -> void:
	if g.slot < 0:
		if _free.is_empty():
			var had := _tb.size() / 20
			_tb.resize((had + 256) * 20)
			for i in range(had + 255, had - 1, -1):
				_free.push_back(i)
		g.slot = _free.pop_back()
	var o := g.slot * 20
	_tiny_dirty = true
	if g.mood.t > 0.0 and not g.wears_mood and _moods.size() < 110 and fposmod(g.phase * 13.0, 1.0) * list.size() < 260.0:
		g.wears_mood = true
		_moods.push_back(g)
	if g.balloon and not g.flies_far and _balls.size() < 160:
		g.flies_far = true
		_balls.push_back(g)
	if g.state == Guest.RIDE and g.ride:
		if not g.rides_far:
			g.rides_far = true
			_riders.push_back(g)
		g.seen_t = -1.0
		return
	var c := cos(g.yaw) * g.scale
	var s := sin(g.yaw) * g.scale
	var away := g.hidden or Look.level < 2 and (g.slot % 2 == 1 if Look.level == 1 else g.slot % 3 > 0)     # schwache Geräte zeigen in der Ferne nur jeden zweiten oder dritten
	var f := 0.0 if away else 1.0
	# Gezeigt wird er von dort, wo er gerade zu sehen ist, dorthin, wo er beim nächsten Schritt sein wird. So springt niemand.
	var p := far_pos(g)
	var v := Vector2(g.pos.x - p.x, g.pos.z - p.z) / beat + g.vel
	if g.seen_t < 0.0 or absf(g.pos.x - p.x) + absf(g.pos.z - p.z) > 2.2 or Game.gtime - g.seen_t > beat * 3.0:
		p = g.pos
		v = g.vel
	elif v.length_squared() < 0.002:
		v = Vector2.ZERO
	p.y = g.pos.y
	g.seen_at = p
	g.seen_vel = v
	g.seen_t = Game.gtime
	v *= f
	var w := Game.gtime - _since
	_tb[o] = c * f
	_tb[o + 1] = v.x * 0.05
	_tb[o + 2] = s * f
	_tb[o + 3] = p.x - v.x * w
	_tb[o + 4] = 0.0
	_tb[o + 5] = g.scale * f
	_tb[o + 6] = 0.0
	_tb[o + 7] = p.y
	_tb[o + 8] = -s * f
	_tb[o + 9] = v.y * 0.05
	_tb[o + 10] = c * f
	_tb[o + 11] = p.z - v.y * w
	_paint_slot(o, g)


## Wo er in der Ferne gerade zu sehen ist.
func far_pos(g: Guest) -> Vector3:
	if g.seen_t < 0.0 or g.state == Guest.RIDE:
		return g.pos
	return g.seen_at + Vector3(g.seen_vel.x, 0, g.seen_vel.y) * (Game.gtime - g.seen_t)


func _paint_slot(o: int, g: Guest) -> void:
	_tb[o + 12] = g.shirt.r
	_tb[o + 13] = g.shirt.g
	_tb[o + 14] = g.shirt.b
	_tb[o + 15] = g.hair_far()
	_tb[o + 16] = fposmod(g.phase, 0.999) + g.face
	var h := g.in_hand()
	_tb[o + 17] = float(g.pose if h == "" or g.pose > 1 else 6 if g.pose == 1 else 7)
	_tb[o + 18] = g.skin
	_tb[o + 19] = fposmod(g.pants, 0.999)


## Wer weit weg mitfährt, sitzt trotzdem in seinem Wagen.
func _seat_riders() -> void:
	var i := _riders.size() - 1
	while i >= 0:
		var g := _riders[i]
		if g.state != Guest.RIDE or g.ride == null or g.near or g.slot < 0:
			g.rides_far = false
			_riders.remove_at(i)
			i -= 1
			continue
		i -= 1
		if (g.slot + Engine.get_process_frames()) % 2 and _riders.size() > 90:      # viele: abwechselnd
			continue
		var x := g.ride.seat_transform(g.seat)
		g.pos = x.origin
		var v := g.pos - _eye
		var z := -v.dot(_look.z)
		if z < -2.0 or absf(v.dot(_look.x)) > z * _tan.x + 3.0:
			continue
		g.pose = g.ride.pose_of(g.seat)
		g.yaw = atan2(x.basis.z.x, x.basis.z.z)
		var b := x.basis.orthonormalized() * (g.scale * 0.92 * (0.0 if g.hidden else 1.0))
		var o := g.slot * 20
		_tb[o] = b.x.x
		_tb[o + 1] = 0.0
		_tb[o + 2] = b.z.x
		_tb[o + 3] = x.origin.x + b.y.x * 0.5
		_tb[o + 4] = b.x.y
		_tb[o + 5] = b.y.y
		_tb[o + 6] = b.z.y
		_tb[o + 7] = x.origin.y
		_tb[o + 8] = b.x.z
		_tb[o + 9] = 0.0
		_tb[o + 10] = b.z.z
		_tb[o + 11] = x.origin.z + b.y.z * 0.5
		_paint_slot(o, g)
		_tiny_dirty = true


func _camera() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	_eye = cam.global_position
	_look = cam.global_basis.orthonormalized()
	var lv := clampi(Look.level, 0, 3)
	var many: int = NIGH_MOST[lv]
	if _close.size() > many:
		_reach = maxf(13.0, _reach * (0.90 if _close.size() > many * 1.5 else 0.97))
	elif _close.size() < many * 0.75:
		_reach = minf(NIGH[lv], _reach + 0.4)
	_reach = minf(_reach, NIGH[lv])
	var px := get_viewport().get_visible_rect().size
	var k := tan(deg_to_rad(cam.fov) * 0.5)
	_tan = Vector2(k * px.x / maxf(1.0, px.y), k) if cam.keep_aspect == Camera3D.KEEP_HEIGHT else Vector2(k, k * px.y / maxf(1.0, px.x))
	# große Sprünge der Kamera: alle sofort neu einteilen, sonst merkt es jeder bei seinem nächsten Schritt
	if _seen_at.distance_squared_to(_eye) > 36.0 or _seen.z.dot(_look.z) < 0.93 or lens:
		_seen_at = _eye
		_seen = _look
		for g in list:
			if not g.near and _wants_near(g):
				_come_near(g)


func draw() -> void:
	_camera()
	for g in _close.duplicate():
		if not _wants_near(g):
			_go_far(g)
	_draw_close()
	if absf(Game.gtime - _since) > 300.0:          # die Rechnung mit der Zeit bleibt so genau
		_since = Game.gtime
		for m in _far_mat:
			m.set_shader_parameter("since", _since)
		for g in list:
			if g.slot >= 0:
				_enter_slot(g)
	_seat_riders()
	if _tiny_dirty:
		_tiny_dirty = false
		for mm: MultiMesh in [_tiny, _blob]:
			if mm.instance_count * 20 != _tb.size():
				mm.instance_count = _tb.size() / 20
			if not _tb.is_empty():
				mm.buffer = _tb
			mm.visible_instance_count = -1


func _draw_close() -> void:
	var n := _close.size()
	var room := maxi(MAX, n)
	if _shadow.instance_count < room:
		room = n + 120
		for mm: MultiMesh in [_shadow, _body, _far, _balloon] + ([_helm] if _helm else []):
			mm.instance_count = room
		for mm: MultiMesh in _held.values() + _hats:
			mm.instance_count = room
	room = _shadow.instance_count
	var buf := PackedFloat32Array()
	buf.resize(room * 20)
	var hb: Array[PackedFloat32Array] = []
	var hn := []
	hn.resize(STYLES * 2)
	hn.fill(0)
	hb.resize(STYLES * 2)
	var bb := PackedFloat32Array()
	bb.resize(room * 20)
	var bn := 0
	var un := 0
	var hc := {}
	var tc := []
	tc.resize(HATS)
	tc.fill(0)
	for h: String in _held:
		hc[h] = 0
	var fb := PackedFloat32Array()
	var nb := PackedFloat32Array()
	var fn := 0
	var nn := 0
	fb.resize(room * 20)
	nb.resize(room * 20)
	var eye := _eye
	for i in n:
		var g := _close[i]
		var b: Basis
		var own := false
		if g.state == Guest.RIDE and g.ride:
			var x := g.ride.seat_transform(g.seat)
			g.pos = x.origin
			g.pose = g.ride.pose_of(g.seat)
			g.yaw = atan2(x.basis.z.x, x.basis.z.z)
			own = not g.ride is BumperCrabs and (g.ride.player_seat == g.seat or (g.is_player and first_person))
			b = x.basis.orthonormalized() * g.scale * 0.92
		else:
			var c := cos(g.yaw) * g.scale
			var s := sin(g.yaw) * g.scale
			own = g.is_player and first_person       # Ich-Sicht: nur das Essen in der Hand
			b = Basis(Vector3(c, 0, -s), Vector3(0, g.scale, 0), Vector3(s, 0, c))
		if g.hidden:
			b = Basis.from_scale(Vector3.ONE * 0.001)
		if lens and g != player and (lens.global_transform.affine_inverse() * (g.pos + Vector3.UP * 0.6)).z > -lens.near - 0.55:
			b = Basis.from_scale(Vector3.ONE * 0.001)
		if player and g != player and player.state != Guest.RIDE and g.pos.distance_squared_to(eye - Vector3.UP * 0.8) < 2.2:
			b = Basis.from_scale(Vector3.ONE * 0.001)      # steht genau vor der Kamera, samt Hut und Eis
		var hand := g.in_hand()
		if g.fam and g.pose == 1 and hand == "" and g.state != Guest.LOST:
			var h := g.fam.hands(g)
			if h > 0:
				g.pose = 17 + h + (3 if g.fam.kid(g) else 0)
		if hand != "":
			if g.pose >= 27 and g.pose <= 32:          # beim Anhalten bleibt die Haltung stehen
				g.pose = [7, 6, 2][(g.pose - 27) % 3]
			if g.pose == 0 or g.pose == 1:
				g.pose = 7 if g.pose == 0 else 6
			g.act = 0.5
			if g.bite_t > 0.0 and hand in FOOD and g.pose in [2, 6, 7]:
				g.act = 1.0 - g.bite_t / g.bite_len()
				g.pose = (30 if hand == "cup" else 27) + {7: 0, 6: 1, 2: 2}[g.pose]
			var key := hand + str(clampi(g.size, 1, 3)) if hand in FOOD else hand
			var hi: int = hc[key]
			hc[key] += 1
			_one(_held[key], hi, b, g, hand in FOOD)
		if g.hat >= 0 and not own:
			_one(_hats[g.hat], tc[g.hat], b, g)
			tc[g.hat] += 1
		if own:                              # Die Kamera ist der Kopf: sich selbst sieht man nicht
			b = Basis.from_scale(Vector3.ONE * 0.001)
		var o := i * 20
		_put(buf, o, b, g.pos, g.shirt, g)
		var away := _plain or g.pos.distance_squared_to(eye) > NEAR and g.pos.distance_squared_to(spot) > NEAR
		if away:
			_put(fb, fn * 20, b, g.pos, g.shirt, g)
			fn += 1
		else:
			_put(nb, nn * 20, b, g.pos, g.shirt, g)
			nn += 1
		var ht: int = (ModelsFolk.UNDER[g.hair_type] if g.hat >= 0 else g.hair_type) + (STYLES if away else 0)
		if hn[ht] * 20 >= hb[ht].size():
			hb[ht].resize(hb[ht].size() + 32 * 20)
		_put(hb[ht], hn[ht] * 20, b, g.pos, g.hair, g)
		hn[ht] += 1
		if g.balloon:
			_put(bb, bn * 20, b, g.pos, g.balloon_col, g)
			var q := b.inverse() * _drift(g)
			bb[bn * 20 + 16] = q.x
			bb[bn * 20 + 17] = floorf(g.pose + 0.1) + fposmod(g.phase, 1.0) * 0.9
			bb[bn * 20 + 18] = q.z
			bb[bn * 20 + 19] = 0.9 if park.director.weather == "rain" else 0.4
			bn += 1
		if g.mood.t > 0.0 and un < ICON_MAX and not g.hidden:
			var a := g.mood.size()
			_bubble.set_instance_transform(un, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * a), g.pos + Vector3.UP * (1.25 * g.scale + 0.55)))
			_bubble.set_instance_custom_data(un, Color(maxi(0, ICONS.find(g.mood.icon)), minf(1.0, a), 0, 0))
			un += 1
	i_far(bb, bn)
	bn = _bn
	un = _far_moods(un)
	for h in park.staff.list:
		if h.mood.t > 0.0 and un < ICON_MAX and not h.hidden:
			var a := h.mood.size()
			_bubble.set_instance_transform(un, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * a), h.pos + Vector3.UP * 2.0))
			_bubble.set_instance_custom_data(un, Color(maxi(0, ICONS.find(h.mood.icon)), minf(1.0, a), 0, 0))
			un += 1
	for r in park.rascals.list:
		if r.mood.t > 0.0 and un < MAX:
			_bubble.set_instance_transform(un, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * r.mood.size()), r.pos + Vector3.UP * 1.75))
			_bubble.set_instance_custom_data(un, Color(maxi(0, ICONS.find(r.mood.icon)), minf(1.0, r.mood.size()), 0, 0))
			un += 1
	for h: String in _held:
		_held[h].visible_instance_count = hc[h]
	for h in HATS:
		_hats[h].visible_instance_count = tc[h]
	_body.buffer = nb
	_body.visible_instance_count = nn
	_far.buffer = fb
	_far.visible_instance_count = fn
	_shadow.buffer = buf
	_shadow.visible_instance_count = n
	if _helm:                      # die Kugel sitzt auf Kopfhöhe
		for i in n:
			var o := i * 20
			buf[o + 3] += buf[o + 1] * 0.86
			buf[o + 7] += buf[o + 5] * 0.86
			buf[o + 11] += buf[o + 9] * 0.86
		_helm.buffer = buf
		_helm.visible_instance_count = n
	for h in STYLES * 2:
		var mm := _hair[h]
		if hn[h] > 0:              # Listen wachsen nur, wenn nötig
			if mm.instance_count * 20 < hb[h].size():
				mm.instance_count = hb[h].size() / 20
			hb[h].resize(mm.instance_count * 20)
			mm.buffer = hb[h]
		mm.visible_instance_count = hn[h]
	_balloon.buffer = bb
	_balloon.visible_instance_count = bn
	_bubble.visible_instance_count = un


var _bn := 0

## Ballons der Leute in der Ferne
func i_far(bb: PackedFloat32Array, bn: int) -> void:
	_bn = bn
	var i := _balls.size() - 1
	while i >= 0:
		var g := _balls[i]
		if g.near or not g.balloon or g.slot < 0:
			g.flies_far = false
			_balls.remove_at(i)
		elif not g.hidden and (_bn + 1) * 20 <= bb.size():
			var c := cos(g.yaw) * g.scale
			var s := sin(g.yaw) * g.scale
			var p := far_pos(g)
			_put(bb, _bn * 20, Basis(Vector3(c, 0, -s), Vector3(0, g.scale, 0), Vector3(s, 0, c)), p, g.balloon_col, g)
			bb[_bn * 20 + 16] = 0.0
			bb[_bn * 20 + 17] = floorf(g.pose + 0.1) + fposmod(g.phase, 1.0) * 0.9
			bb[_bn * 20 + 18] = 0.0
			bb[_bn * 20 + 19] = 0.4
			_bn += 1
		i -= 1


func _far_moods(un: int) -> int:
	var i := _moods.size() - 1
	while i >= 0:
		var g := _moods[i]
		if g.near or g.mood.t <= 0.0 or g.slot < 0:
			g.wears_mood = false
			_moods.remove_at(i)
		elif not g.hidden and un < ICON_MAX:
			var a := g.mood.size()
			var p := far_pos(g)
			_bubble.set_instance_transform(un, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * a), p + Vector3.UP * (1.25 * g.scale + 0.55)))
			_bubble.set_instance_custom_data(un, Color(maxi(0, ICONS.find(g.mood.icon)), minf(1.0, a), 0, 0))
			un += 1
		i -= 1
	return un


func _one(mm: MultiMesh, i: int, b: Basis, g: Guest, food := false) -> void:
	mm.set_instance_transform(i, Transform3D(b, g.pos))
	mm.set_instance_color(i, Color.WHITE)
	if food:
		mm.set_instance_custom_data(i, Color(fposmod(g.phase, 0.999) + g.face, g.pose + (g.act - 0.5) * 0.9, 4.0, g.gone()))
	else:      # dieselbe Stimmung und Haltung wie der Körper, sonst nickt der Kopf und der Hut nicht
		mm.set_instance_custom_data(i, Color(fposmod(g.phase, 0.999) + g.face, g.pose + ((g.act - 0.5) * 0.9 if g.pose >= 27 and g.pose <= 32 else 0.0), g.skin, g.pants))


## Der Ballon hängt an der Schnur und kommt nur träge hinterher: Beim Losgehen bleibt er zurück, beim Stehenbleiben schwingt er vor.
func _drift(g: Guest) -> Vector3:
	var t := Game.gtime
	var dt := t - g.lag_t
	g.lag_t = t
	if dt <= 0.0:
		return g.lag
	if dt > 0.5 or g.pos.distance_squared_to(g.lag_p) > 6.0:
		g.lag = Vector3.ZERO
		g.lag_v = Vector3.ZERO
		g.lag_p = g.pos
		return g.lag
	var go := (g.pos - g.lag_p) * Vector3(1, 0, 1)
	g.lag_p = g.pos
	g.lag -= go
	var n := maxi(1, ceili(dt / 0.03))
	for i in n:
		g.lag_v += (-g.lag * 7.5 - g.lag_v * 1.5) * dt / n
		g.lag += g.lag_v * dt / n
	g.lag = g.lag.limit_length(0.85)
	return g.lag


static func _put(buf: PackedFloat32Array, o: int, b: Basis, p: Vector3, col: Color, g: Guest) -> void:
	buf[o] = b.x.x
	buf[o + 1] = b.y.x
	buf[o + 2] = b.z.x
	buf[o + 3] = p.x
	buf[o + 4] = b.x.y
	buf[o + 5] = b.y.y
	buf[o + 6] = b.z.y
	buf[o + 7] = p.y
	buf[o + 8] = b.x.z
	buf[o + 9] = b.y.z
	buf[o + 10] = b.z.z
	buf[o + 11] = p.z
	buf[o + 12] = col.r
	buf[o + 13] = col.g
	buf[o + 14] = col.b
	buf[o + 15] = 1.0
	buf[o + 16] = fposmod(g.phase, 0.999) + g.face
	buf[o + 17] = g.pose + ((g.act - 0.5) * 0.9 if g.pose >= 27 and g.pose <= 32 else 0.0)
	buf[o + 18] = g.skin + (2.0 if g.painted else 0.0)
	buf[o + 19] = g.pants + g.cut
