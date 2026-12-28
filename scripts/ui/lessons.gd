class_name Lessons
extends RefCounted
## Kurze Einführungen für später: Sie kommen beim ersten Mal, wenn etwas gebraucht wird, und nur eine auf einmal.
## Gemerkt wird je Gerät (Look.learned). Gezeigt werden sie mit derselben Hand wie der Einstieg (Guide).

const NO := Vector2(-999, -999)

static var _t := 0.0
static var _pause := 0.0
static var _tries := {}


## Einmal je Bild; schaut jede halbe Sekunde, ob gerade etwas zu erklären ist.
static func tick(h: Hud, dt: float) -> void:
	_pause -= dt
	_t += dt
	if _t < 0.5:
		return
	_t = 0.0
	if h.park.trouble.id != "" or h._guide or _pause > 0.0 or Game.mode == "visit" or h.rig.mode != CamRig.ORBIT or h._confirm or h._settings or h._ledger or is_instance_valid(h.saves._page) or h._day_panel:
		return
	var k := due(h)
	if k != "":
		_tries[k] = int(_tries.get(k, 0)) + 1
		h.start_guide(k)


static func _new(k: String) -> bool:
	return not k in Look.learned and int(_tries.get(k, 0)) < 2


static func due(h: Hud) -> String:
	var p := h.park
	var t := h.tools
	if t.tool == BuildTools.TRACK:
		return "track" if _new("track") and t.coaster and t.coaster.points.is_empty() else ""
	if h._info_b and is_instance_valid(h._info_b) and h._info_b.works > 8.0 and _new("works"):
		return "works"
	if h._tray.visible and h._cat == "out" and _new("outside") and p.outside.road == 0 and p.outside.road_works <= 0.0 and p.outside.why_not("road") == "" and Game.can_pay(Outside.T.road.cost[0]):
		return "outside"
	if t.tool != BuildTools.NONE or h._tray.visible or h._info != null:
		return ""
	if p.count("crew") == 0:
		if _new("crew") and Game.can_pay(int(Catalog.item("crew").cost) + 300) and p.staff.list.any(func(s: Staff.Helper) -> bool: return s.type != "guard" and s.energy < 26.0):
			return "crew"
	elif _new("school") and int(Game.stats.get("trained", 0)) == 0 and Game.can_pay(900) and p.count_open("crew") > 0 and pupil(h) != null:
		return "school"
	if _new("watch") and p.staff.count("watch") == 0 and Game.is_unlocked("watch") and Game.can_pay(700) and not p.rascals.list.is_empty() and int(p.director.today.get("extra", {}).size()) > 0:
		return "watch"
	if _new("area") and p.director.day_no >= 3 and crew(h).size() >= 3 and crew(h).all(func(s: Staff.Helper) -> bool: return s.turf.is_empty()):
		return "area"
	if _new("bench") and Game.can_pay(400) and p.benches.size() * 14 < p.crowd.list.size():
		var n := 0
		for g in p.crowd.list:
			n += int(g.tired > 64.0)
		if n >= 5:
			return "bench"
	return ""


static func pupil(h: Hud) -> Staff.Helper:
	for s in h.park.staff.list:
		if s.type != "guard" and s.stage == "" and s.learn == "" and s.speed < Staff.MOST:
			return s
	return null


## Alle, die im Park unterwegs sind.
static func crew(h: Hud) -> Array:
	return h.park.staff.list.filter(func(s: Staff.Helper) -> bool: return s.type != "guard" and s.stage == "")


static func steps(g: Guide, k: String) -> Array:
	var h := g.hud
	var p := h.park
	var t := h.tools
	match k:
		"track":
			var on := func() -> bool: return t.tool == BuildTools.TRACK and t.coaster != null
			var piece := func(kind: String) -> Vector2:
				for b in h.track._row.get_children():
					if b.get_meta("piece", "-") == kind:
						return g._mid(b)
				return NO
			var n := func() -> int: return t.coaster.points.size() if t.coaster else 0
			return [
				{"text": "Hier baust du deine eigene Bahn! Tippe auf „Hoch“, dann klettert sie los.", "while": on, "aim": func() -> Vector2: return piece.call("up"), "done": func() -> bool: return n.call() >= 1},
				{"text": "Super! Der rosa Pfeil zeigt, wo es weitergeht. Jetzt ein paar Kurven nach links.", "while": on, "aim": func() -> Vector2: return piece.call("left"), "done": func() -> bool: return n.call() >= 4},
				{"text": "Mit „Heim“ findet die Bahn von selbst in den Bahnhof zurück.", "while": on, "aim": func() -> Vector2: return piece.call("home"), "done": func() -> bool: return t.homed},
				{"text": "Tippe einen gelben Ball an. Zieh am Pfeil darüber, dann wird die Bahn höher oder tiefer.", "while": on, "aim": func() -> Vector2: return g._screen(t.coaster.points[mini(1, n.call() - 1)].p) if n.call() > 0 else NO, "done": func() -> bool: return t.sel >= 0},
				{"text": "Zufrieden? Dann tippe auf „Fertig“. Der Zauberstab daneben baut auch mal alles allein.", "while": on, "aim": func() -> Vector2: return g._mid(h.track.finish if t.coaster.valid() else (h.track.wand if t.stuck or not is_instance_valid(h.track.heal_btn) else h.track.heal_btn)), "done": func() -> bool: return t.tool != BuildTools.TRACK},
			]
		"works":
			var b := h._info_b
			var from := b.works
			return [
				{"text": "Umbau! Solange kommt hier niemand hinein. Tippe schnell auf „Mithämmern“, dann geht es flotter!", "while": func() -> bool: return is_instance_valid(b) and h._info_b == b or not is_instance_valid(b),
					"aim": func() -> Vector2: return g._mid(h.hammer_btn), "done": func() -> bool: return not is_instance_valid(b) or b.works <= 0.0 or from - b.works > 9.0},
			]
		"outside":
			var o := p.outside
			var tab := func(kind: String) -> Vector2:
				if t.tool == BuildTools.SITE:
					var f := o.suggest(t.item)
					return g._screen(Outside.frame(t.item, f.cell, f.rot).origin + Vector3.UP * 1.2) if not f.is_empty() else NO
				if not h._tray.visible or h._cat != "out":
					return g._mid(h.aim_for("out"))
				for c in h._tray_box.get_children():
					if c.get_meta("id", "") == kind:
						return g._mid(c)
				return NO
			return [
				{"text": "Hier baust du vor dem Tor! Zuerst braucht deine Insel eine Straße zum Festland.", "aim": func() -> Vector2: return tab.call("road"), "done": func() -> bool: return o.road > 0 or o.road_works > 0.0},
				{"text": "Die Bauarbeiter legen los. Hilf ihnen mit „Mithämmern“!", "aim": func() -> Vector2: return g._mid(h.hammer_btn), "done": func() -> bool: return o.road > 0},
				{"text": "Die Straße ist fertig! Bau jetzt einen Parkplatz, dann kommen Familien mit dem Auto." if Game.can_pay(int(Outside.T.park.cost[0]) + 2500) or Game.free_mode() else "Die Straße ist fertig! Spare nun auf einen Parkplatz, dann kommen Familien mit dem Auto.",
					"skip": func() -> bool: return not Game.can_pay(int(Outside.T.park.cost[0])), "aim": func() -> Vector2: return tab.call("park"), "done": func() -> bool: return o.count() > 0 or o.sites.values().any(func(s: Outside.Site) -> bool: return s.kind == "park")},
				{"text": "Prima! Tippe den Bau später an, dann kannst du ihn vergrößern, versetzen und eine Schranke dazustellen. Mit „Straße malen“ baust du eigene Zufahrten.", "next": "Alles klar!"},
			]
		"crew":
			return [
				{"text": "Oje, dein Helfer ist müde und wird immer langsamer. Bau ein Pausenhaus!", "build": "crew", "done": func() -> bool: return p.count("crew") > 0},
				{"text": "Hier gibt es Kakao und eine Hängematte. Müde Helfer gehen jetzt von allein hin.", "next": "Schön!"},
			]
		"school":
			var s := pupil(h)
			return [
				{"text": "Im Pausenhaus gibt es auch eine Schule. Tippe %s an!" % s.name, "follow": s, "aim": func() -> Vector2: return g._screen(s.pos + Vector3.UP * 0.8), "done": func() -> bool: return h.team.shown != null},
				{"text": "Mit „+1“ lernt dein Helfer etwas dazu. Mehr Sterne heißt: Er ist schneller fertig.", "while": func() -> bool: return h.team.shown != null or h._confirm != null, "aim": func() -> Vector2: return g._mid(h.team.learn_btn), "done": func() -> bool: return p.staff.list.any(func(x: Staff.Helper) -> bool: return x.learn != "")},
				{"text": "Ab in die Schule! Nach einer Weile kommt er schlauer wieder heraus.", "next": "Toll!"},
			]
		"watch":
			return [
				{"text": "Siehst du den kleinen Dachs mit dem Beutel? Das ist ein Frechdachs! Er klaut und macht Quatsch. Stell einen Wachi ein!", "build": "watch", "done": func() -> bool: return p.staff.count("watch") > 0},
				{"text": "Der Wachi läuft jetzt Streife. Du kannst Frechdachse auch selbst antippen!", "next": "Los geht's!"},
			]
		"area":
			var s: Staff.Helper = crew(h)[0]
			return [
				{"text": "Dein Team wächst! Jetzt kannst du bestimmen, wer wo arbeitet. Tippe %s an." % s.name, "follow": s, "aim": func() -> Vector2: return g._screen(s.pos + Vector3.UP * 0.8), "done": func() -> bool: return h.team.shown != null or t.tool == BuildTools.AREA},
				{"text": "Tippe hier auf „Bereich“.", "while": func() -> bool: return h.team.shown != null or t.tool == BuildTools.AREA, "aim": func() -> Vector2: return g._mid(h.team.area_btn), "done": func() -> bool: return t.tool == BuildTools.AREA},
				{"text": "Zieh mit dem Finger ein Feld über die Wege. Mit „Route“ tippst du Stationen an. Dann auf „Fertig“!" if Game.touch else "Halte die Maus gedrückt und zieh ein Feld über die Wege. Mit „Route“ tippst du Stationen an. Dann auf „Fertig“!", "while": func() -> bool: return t.tool == BuildTools.AREA, "done": func() -> bool: return t.tool != BuildTools.AREA},
				{"text": "Prima! Im eigenen Bereich sieht dein Helfer jeden Krümel. Unter „Mein Team“ gibt es „Park aufteilen“, dann geht es für alle auf einmal.", "next": "Verstanden!"},
			]
		"bench":
			var had := p.benches.size()
			return [
				{"text": "Viele Besucher haben müde Beine. Stell eine Bank auf den Weg!", "build": "bench", "done": func() -> bool: return p.benches.size() > had},
				{"text": "Genau so! Bänke, Mülleimer und Laternen dürfen direkt auf den Weg.", "next": "Mach ich!"},
			]
	return []
