class_name TownUi
extends RefCounted
## Karten für alles, was vor dem Tor steht: Straße, Parkplatz, Bus, Hafen, Hangar und Bahnhof.

var hud: Hud
var o: Outside
var shown := ""


func _init(h: Hud) -> void:
	hud = h


func thumb(kind: String, level: int) -> Texture2D:
	if Outside.T[kind].has("pic") or Outside.PAINT.has(kind):
		return load("res://assets/thumbs/%s.png" % Outside.T[kind].get("pic", "fore_" + kind))
	return load("res://assets/thumbs/out_%s%d.png" % [kind, clampi(level, 1, 3)])


## Kleine Karte im Baumenü.
func card(kind: String) -> Button:
	o = hud.park.outside
	var t: Dictionary = Outside.T[kind]
	var why := o.why_not(kind)
	var lock: bool = not Game.free_mode() and Game.stars < int(t.stars) or not Outside.side_ok(kind)
	var b := Button.new()
	b.custom_minimum_size = Vector2(150, 172)
	b.set_meta("id", kind)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.tooltip_text = t.text
	UiKit.style_button(b, Color("efe0c0") if lock else Color("ffffff"), 22, 6)
	var v := UiKit.col(0)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_top = 4
	v.offset_bottom = -9
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	b.add_child(v)
	var p := UiKit.pic(thumb(kind, 1), 104)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(p)
	var n := UiKit.label(t.names[0], 17, UiKit.INK, UiKit.bold)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(n)
	var r := UiKit.row(4)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(r)
	if lock:
		p.modulate = Color(0.25, 0.2, 0.4, 0.45)
		r.add_child(UiKit.icon("lock", 22))
		r.add_child(UiKit.label(Loc.f("ab %d", t.stars), 18, UiKit.SOFT, UiKit.bold))
		r.add_child(UiKit.icon("star", 22))
	elif kind == "road" and (o.road > 0 or o.road_works > 0.0):
		r.add_child(UiKit.icon("ok", 22))
		r.add_child(UiKit.label("Fertig" if o.road_works <= 0.0 else "Baustelle", 18, UiKit.INK, UiKit.bold))
	elif why != "" and kind in ["bus", "park", "street"] and o.road == 0:
		r.add_child(UiKit.label("braucht Straße", 16, UiKit.SOFT, UiKit.bold))
	else:
		r.add_child(UiKit.icon("coin", 22))
		var pr := UiKit.label(UiKit.num(t.cost[0]), 18, UiKit.INK if Game.can_pay(t.cost[0]) else Color("c4322a"), UiKit.bold)
		r.add_child(pr)
		b.set_meta("price", pr)
		b.set_meta("cost", int(t.cost[0]))
		if Outside.PAINT.has(kind):
			pr.text = Loc.f("%s je Feld", pr.text) if t.cost[0] > 0 else "gratis"
			pr.add_theme_font_size_override("font_size", 15)
	hud.tick(b, kind)
	b.pressed.connect(func() -> void:
		Sfx.ui("click")
		pick(kind))
	return b


func pick(kind: String) -> void:
	o = hud.park.outside
	if kind == "road" and (o.road > 0 or o.road_works > 0.0):
		hud.close_tray()
		show_site("road")
		return
	var why := o.why_not(kind)
	if why != "":
		hud.toast(why, "info")
		Sfx.ui("error")
		return
	var cost: int = Outside.T[kind].cost[0]
	if not Game.can_pay(cost):
		hud.team.broke(cost)
		return
	hud.close_tray()
	if kind == "road":
		o.build_road()
		Sfx.ui("place")
		show_site("road")
		return
	if Outside.PAINT.has(kind):
		_go(Vector3(22, 0, 62), 58.0)
		hud.tools.set_tool(BuildTools.LANE, kind)
		return
	var f := o.suggest(kind)
	if f.is_empty():
		hud.toast("Dafür ist kein Platz mehr frei.", "info")
		return
	hud.tools.fore.moving = null
	hud.tools.set_tool(BuildTools.SITE, kind)
	_go(Outside.frame(kind, f.cell, f.rot).origin, 50.0)


func _look(plot: String, dist: float) -> void:
	_go(Vector3(54, 0, Outside.ROAD) if plot == "road" else o.spot(plot), dist)


func _go(p: Vector3, dist: float) -> void:
	hud.rig.follow = null
	hud.rig.follow_helper = null
	hud.rig.focus = p
	hud.rig.dist = dist
	hud.rig.pitch = 0.62
	hud.rig.yaw = 0.0


# --- Karte ----------------------------------------------------------------------------------------

func show_site(plot: String) -> void:
	o = hud.park.outside
	hud.show_building(null)
	shown = plot
	var road := plot == "road"
	if not road and not o.sites.has(plot):
		return
	var s: Outside.Site = null if road else o.sites[plot]
	var kind := "road" if road else s.kind
	var t: Dictionary = Outside.T[kind]
	var level := maxi(1, o.road) if road else s.level
	if hud.rig.dist > 70.0 or Vector2(hud.rig.focus.x - (54.0 if road else o.spot(plot).x), hud.rig.focus.z - (Outside.ROAD if road else o.spot(plot).z)).length() > 16.0 and not (road and o.road_works <= 0.0):
		_look(plot, 42.0)
	var v := hud._new_info()
	var head := UiKit.row(10)
	v.add_child(head)
	head.add_child(UiKit.pic(thumb(kind, level), 74))
	var c := UiKit.col(0)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(c)
	var name_: String = t.names[level - 1]
	c.add_child(UiKit.label(name_, 23 if name_.length() < 14 else 18, UiKit.INK, UiKit.bold))
	if level > 1:
		var lr := UiKit.row(2)
		for i in level:
			lr.add_child(UiKit.icon("level", 24))
		c.add_child(lr)
	var sub := UiKit.label("", 16, UiKit.SOFT)
	c.add_child(sub)
	var x := UiKit.button("", "cancel", UiKit.PAPER, func() -> void: hud.show_building(null), Vector2(46, 46))
	x.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	head.add_child(x)
	var works := func() -> float: return o.road_works if road else s.works
	if works.call() > 0.0:
		var bar := UiKit.bar(0.0, UiKit.ORANGE, 286, 24)
		v.add_child(bar)
		hud.hammer_btn = UiKit.button("Mithämmern!", "hammer", UiKit.ORANGE, func() -> void:
			if road:
				o.road_works = maxf(0.05, o.road_works - 1.5)
			else:
				s.works = maxf(0.05, s.works - 1.5)
			var at: Vector3 = Vector3(62, 0, Outside.ROAD) if road else o.spot(plot)
			Sfx.own(["hammer", "saw", "drill"].pick_random(), hud.rig.focus, 0.8)
			Fx.burst(hud.park, at + Vector3(randf_range(-3, 3), 1.2, 2), "sparks"), Vector2(286, 66), 24)
		v.add_child(hud.hammer_btn)
		hud._info_live.push_back(func() -> void:
			var w: float = works.call()
			if w <= 0.0:
				show_site.call_deferred(plot)
				return
			sub.text = Loc.f("Noch %d Sekunden", ceili(w))
			bar.value = 1.0 - w / maxf(1.0, o.road_all if road else s.works_all))
		hud._update_info()
		return
	var info := UiKit.label(t.text, 17, UiKit.SOFT)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size.x = 286
	v.add_child(info)
	if s and s.cut:
		var l := o.pave_plan(s)
		if not l.is_empty():
			var price := l.size() * Outside.WALK_COST
			v.add_child(UiKit.button(Loc.f("Gehweg legen  %s", UiKit.num(price)), "path", UiKit.GREEN, func() -> void:
				if not Game.can_pay(price):
					hud.team.broke(price)
					return
				o.pave(s)
				Sfx.ui("place")
				Fx.burst(hud.park, s.pos(), "dust", 3.0)
				show_site(plot), Vector2(286, 58), 21, "Der kürzeste Weg bis zum Tor"))
		else:
			v.add_child(UiKit.label("Hier passt kein Gehweg zum Tor.", 17, UiKit.SOFT))
	if level < 3 and not t.has("deco"):
		var cost: int = t.cost[level]
		v.add_child(UiKit.button(Loc.f("Ausbauen  %s", UiKit.num(cost)), "level", UiKit.YELLOW if level == 1 else UiKit.PINK, func() -> void:
			if not Game.can_pay(cost):
				hud.team.broke(cost)
				return
			hud._dialog(Loc.f("%s\n%s\n\nKostet %s Münzen", [t.names[level], more(kind, level + 1), UiKit.num(cost)]), "level", "Ausbauen!", func() -> void:
				if not Game.can_pay(cost):
					return
				if road:
					o.build_road()
				elif o.sites.get(plot) == s:
					o.upgrade(s)
				show_site(plot), true), Vector2(286, 56), 21))
	if kind == "park":
		if s.gate:
			v.add_child(_fee_row(s))
		else:
			v.add_child(UiKit.button(Loc.f("Schranke bauen  %s", UiKit.num(Outside.GATE_COST)), "ticket", UiKit.BLUE, func() -> void:
				if not Game.can_pay(Outside.GATE_COST):
					hud.team.broke(Outside.GATE_COST)
					return
				o.add_gate(s)
				Sfx.ui("place")
				hud.toast("Jetzt bezahlen die Autos an der Schranke.", "coin")
				show_site(plot), Vector2(286, 52), 19))
	if kind in ["park", "bus"] and hud.park.staff.count("guard") == 0 and Game.is_unlocked("guard"):
		v.add_child(UiKit.button("Winki einstellen", "staff", UiKit.PAPER, hud.team.open_hire.bind("guard"), Vector2(286, 48), 18, "Mit Winki geht alles schneller"))
	if road:
		v.add_child(UiKit.button("Straßen malen", "path", UiKit.BLUE, func() -> void: hud.tools.set_tool(BuildTools.LANE, "street"), Vector2(286, 52), 19))
	else:
		v.add_child(UiKit.button("Versetzen", "rotate", UiKit.BLUE, func() -> void: hud.tools.move_site(s), Vector2(286, 48), 18, "Kostet nichts"))
		v.add_child(UiKit.button(Loc.f("Abreißen +%s", UiKit.num(int(t.cost[0]) / 2)), "", UiKit.PAPER, func() -> void:
			hud._dialog(Loc.f("%s abreißen?", name_), "trash", "Ja, weg damit", func() -> void:
				if o.sites.get(plot) == s:
					hud.show_building(null)
					o.tear_down(s)), Vector2(286, 44), 17))
	hud._info_live.push_back(func() -> void:
		if not road and o.sites.get(plot) != s:
			hud.show_building.call_deferred(null)
			return
		if works.call() > 0.0:
			show_site.call_deferred(plot)
			return
		sub.text = status(s) if s else Loc.f("%d Autos unterwegs", o.cars.filter(func(k: Dictionary) -> bool: return k.stage != "parked").size()))
	hud._update_info()


func status(s: Outside.Site) -> String:
	if s.deco():
		return "lockt Besucher an"
	if s.lone:
		return "Vor der Einfahrt fehlt eine Straße!"
	if s.cut:
		return "Der Gehweg zum Tor fehlt!"
	if s.kind == "bus":
		return "gerade da" if s.ride.get("stage", "") == "stop" else "unterwegs"
	if s.kind == "park":
		return Loc.f("%d von %d Plätzen belegt", [s.slots.size() - s.slots.count(null), s.slots.size()])
	return "gerade da" if s.t > 6.0 and s.t < 13.5 else "unterwegs"


static func more(kind: String, level: int) -> String:
	match kind:
		"road": return "Mehr Spuren: Autos und Busse kommen schneller."
		"park": return Loc.f("Platz für %d Autos auf %d Etagen.", [Outside.SEAT * level, level])
	return Loc.f("Bringt bis zu %d Leute auf einmal.", Outside.T[kind].cap[level - 1])


func _fee_row(s: Outside.Site) -> Control:
	var r := UiKit.row(8)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	var l := UiKit.label("", 26, UiKit.INK, UiKit.bold)
	l.custom_minimum_size.x = 52
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var f := UiKit.icon("smile", 36)
	var ch := func(d: int) -> void:
		s.fee = clampi(s.fee + d, 0, 20)
		hud._update_info()
	r.add_child(UiKit.label("Parken", 18))
	r.add_child(UiKit.button("", "minus", UiKit.PAPER, func() -> void: ch.call(-1), Vector2(50, 46)))
	r.add_child(l)
	r.add_child(UiKit.button("", "plus", UiKit.PAPER, func() -> void: ch.call(1), Vector2(50, 46)))
	r.add_child(f)
	hud._info_live.push_back(func() -> void:
		l.text = str(s.fee)
		UiKit.put(f, "smile" if s.fee <= 5 else "meh" if s.fee <= 9 else "sad"))
	return r
