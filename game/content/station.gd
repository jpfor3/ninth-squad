class_name Station
## The screens between runs: story map, squad with armour and stash, dialogue, mission results. Draws through hud.gd (h).
const BONE := Color("efe6d2")
const SOFT := Color("b9c2bb")
const RIFT := Color("7ff5e6")
const AMB := Color("f0b13c")
const RED := Color("e8503a")
const INK := Color("0b1113")
static var tab := "story"
static var ch := -1
static var mi := 0
static var who := "rook"
static var pick := {}         # chosen piece
static var page := 0
static var only := ""         # stash filter: one slot
static var line := 0          # dialogue
static var hard := false
static var note := ""
static var list := ""         # open choice: gun, trap, core or spell
static var sure := false      # second tap takes a piece apart
static var xp := {}           # experience of the last mission
static var maps := {}         # chapter pictures, kept so they stay loaded while drawn
static func enter(g) -> void:
	JobPage.back(Story.now.get("id", "")); Story.leave(); list = ""; sure = false; g.state = "home"; note = ""; pick = {}
	var n := Story.next_up(); ch = n[0]; mi = n[1]
## stretchable plate cut from a big one
static func plate(h, r: Rect2, col := Color.WHITE, tex := "p_big", m := 22.0) -> void:
	var q: Array = Art.uim[tex]; var w: float = q[2]; var t: float = q[3]; var e := m * 3
	var xs := [q[0], q[0] + e, q[0] + w - e, q[0] + w]; var ys := [q[1], q[1] + e, q[1] + t - e, q[1] + t]
	var px := [r.position.x, r.position.x + m, r.end.x - m, r.end.x]; var py := [r.position.y, r.position.y + m, r.end.y - m, r.end.y]
	for i in 3: for j in 3: h.draw_texture_rect_region(Art.sheet(q, Art.ui), Rect2(px[i], py[j], px[i + 1] - px[i], py[j + 1] - py[j]), Rect2(xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j]), col)
static func cut(r: Rect2, c: float) -> PackedVector2Array:
	var a := r.position; var b := r.end
	return PackedVector2Array([Vector2(a.x + c, a.y), Vector2(b.x, a.y), Vector2(b.x, b.y - c), Vector2(b.x - c, b.y), Vector2(a.x, b.y), Vector2(a.x, a.y + c)])
static func box(h, r: Rect2, fill: Color, edge: Color, w := 1.6) -> void:
	var p := cut(r, 6); h.draw_colored_polygon(p, fill); p.append(p[0]); h.draw_polyline(p, edge, w, true)
static func cell(h, r: Rect2, it: Dictionary, on := false) -> void: Kit.cell(h, r, it, on)
## which mission opens something, for example ("slot", "head") -> "3-1"
static func where(kind: String, id: String) -> String:
	for c in Story.CH.size(): for m in 6: for o in Story.CH[c].missions[m].opens: if o[0] == kind and str(o[1]) == id: return Story.id(c, m)
	return ""
# ---------------------------------------------------------------- frame
static func draw(h) -> void:
	var g = h.g; Kit.backdrop(h, 0.66); var o := Kit.origin(h); var tall := 324 + Kit.room(h)
	if ch < 0: var n := Story.next_up(); ch = n[0]; mi = n[1]
	Kit.band(h, o.y); var b := Rect2(o + Vector2(12, 6), Vector2(44, 34)); Kit.act(h, b, "back", "", func(): g.state = "title", "steel", 14, true, 6)
	h.draw_polyline(PackedVector2Array([b.get_center() + Vector2(4, -9), b.get_center() + Vector2(-5, 0), b.get_center() + Vector2(4, 9)]), BONE, 3, true)
	h.label(h, o + Vector2(68, 31), "Station Nine", 21, BONE, 0, false, h.stencil); var x := 212.0
	var st := 58.5 if Stall.is_open() else 70.0
	for q in [["story", "Story"], ["squad", "Squad"], ["rooms", "Rooms"]] + ([["stall", "Stall"]] if Stall.is_open() else []) + [["watch", "Watch"], ["book", "Book"]]:
		var r := Rect2(o + Vector2(x, 6), Vector2(st - 4, 34)); var on: bool = tab == q[0]; Kit.act(h, r, "tab" + q[0], q[1], set_tab.bind(q[0]), "on" if on else "steel", 16)
		if on: h.draw_rect(Rect2(r.position + Vector2(10, 37.5), Vector2(st - 24, 3)), AMB)
		if q[0] == "squad" and not on and (Save.d.stash.any(func(it): return it.get("new", false)) or Save.d.heroes.any(fresh_cat) or Save.d.heroes.any(Skill.due)): Kit.dot(h, Vector2(r.end.x - 8, r.position.y + 8))
		if q[0] == "story" and not on and JobPage.any_fresh(): Kit.dot(h, Vector2(r.end.x - 8, r.position.y + 8))
		if q[0] == "stall" and not on and Save.d.stock.get("new", true): Kit.dot(h, Vector2(r.end.x - 8, r.position.y + 8))
		if q[0] == "rooms" and not on and Rooms.fresh(): Kit.dot(h, Vector2(r.end.x - 8, r.position.y + 8))
		if q[0] == "book" and not on and Book.any_due(): Kit.dot(h, Vector2(r.end.x - 8, r.position.y + 8))
		x += st
	Kit.purse(h, o + Vector2(566, 6), Save.d.bank); Kit.slide(h, "home" + tab)
	match tab:
		"story": story(h, o, tall)
		"squad": squad(h, o, tall)
		"watch": Watch.draw(h, o, tall)
		"stall": Stall.draw(h, o, tall)
		"book": Book.draw(h, o, tall)
		"rooms": Rooms.draw(h, o, tall)
	if note: h.label(h, o + Vector2(422, tall + 62), note, 14, AMB, 1, true)
	h.draw_set_transform(Vector2.ZERO)
# ---------------------------------------------------------------- story map
static func street(c: int) -> Texture2D: return street_of(Story.CH[c].map)
static func street_of(n: int) -> Texture2D:
	if not maps.has(n): maps[n] = load(Maps.LIST[n].image)
	return maps[n]
static func story(h, o: Vector2, tall: float) -> void:
	var top := 0.0; if JobPage.shown(): JobPage.switch(h, o); top = JobPage.BAR
	if JobPage.on: JobPage.draw(h, o, tall); return
	var st := (tall - top + 7) / Story.CH.size()
	for i in Story.CH.size():
		var r := Rect2(o + Vector2(12, 55 + top + i * st), Vector2(170, st - 7)); var on := i == ch; var open := Story.is_open(i, 0); var n := 0; var mid := r.get_center().y
		for m in 6: if Story.is_done(i, m): n += 1
		if open: Kit.act(h, r, "ch%d" % i, "", choose.bind(i), "on" if on else "steel", 16)
		else: Kit.well(h, r); h.hits.append([r, "ch%d" % i, choose.bind(i)]); if on: Kit.frame(h, r, AMB, 2.4)
		h.label(h, Vector2(r.position.x + 14, mid + 11), str(i + 1), 34, AMB if on else SOFT if open else Color("5d696c"), 0, false, h.stencil); h.label(h, Vector2(r.position.x + 44, mid - (6 if top else 5)), Story.CH[i].title, 16, BONE if open else Kit.DIM)
		if n == 6: Kit.tick(h, Vector2(r.end.x - 17, mid)); h.label(h, Vector2(r.position.x + 44, mid + 12), "Finished", 13, RIFT, 0, false, h.semi)
		elif open: h.label(h, Vector2(r.position.x + 44, mid + (11 if top else 12)), "%d of 6 done" % n, 13, SOFT, 0, false, h.semi); h.bar(Vector2(r.position.x + 44, mid + (16 if top else 18)), 108, 3, n / 6.0, RIFT)
		else: Kit.lock(h, Vector2(r.position.x + 50, mid + 6), 0.8); h.label(h, Vector2(r.position.x + 62, mid + 12), "Finish chapter %d" % i, 13, Kit.DIM, 0, false, h.semi)
	var c: Dictionary = Story.CH[ch]; var p := Rect2(o + Vector2(190, 55), Vector2(378, tall)); Kit.plate(h, p)
	var v := Rect2(p.position + Vector2(14, 14), Vector2(350, 206)); h.draw_texture_rect_region(street_of(Story.CH[ch].missions[mi].get("map", Story.CH[ch].map)), v, Rect2(0, 60, 3200, 1883), Color(0.55, 0.59, 0.61) if not Story.CH[ch].missions[mi].has("dark") else Color(0.3, 0.38, 0.52)); h.draw_rect(v, Color("070b0c"), false, 2)
	var pts := []
	for i in 6: pts.append(v.position + Vector2(36 + i * 56, [144, 96, 146, 88, 134, 82][i]))
	for i in 5:
		var a: Vector2 = pts[i]; var b: Vector2 = pts[i + 1]; var ok := Story.is_done(ch, i); h.draw_line(a, b, INK, 7, true); h.draw_line(a, b, RIFT if ok else Color("6d7775"), 3, true)
	for i in 6:
		var a: Vector2 = pts[i]; var ok := Story.is_done(ch, i); var open := Story.is_open(ch, i); var big := 21.0 if i == 5 else 17.0; var col := RIFT if ok else AMB if open else Color("6d7775")
		if i == mi: h.draw_circle(a, big + 7, Color(BONE, 0.2)); h.draw_arc(a, big + 6, 0, TAU, 32, BONE, 2.4, true)
		h.draw_circle(a, big + 2, INK); h.draw_circle(a, big, col if ok or open else Color("2b3539")); h.draw_circle(a, big - 4, Color("1c2629"))
		if ok or open: h.label(h, a + Vector2(0, 6), str(i + 1), 17, col, 1)
		else: Kit.lock(h, a - Vector2(0, 1))
		h.hits.append([Rect2(a - Vector2(25, 28), Vector2(50, 56)), "m%d" % i, set_mission.bind(i)])
	levels(h, v.position)
	h.para(p.position + Vector2(18, 241), c.after if Story.is_done(ch, 5) else c.plot, 14, 342, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 5)
	var q := Rect2(o + Vector2(576, 55), Vector2(256, tall)); var open := Story.is_open(ch, mi); Kit.plate(h, q); details(h, q, c.missions[mi], open, Story.is_done(ch, mi), "Start mission" if open else "Locked")
## normal or hard, on the picture of the street
static func levels(h, a: Vector2) -> void:
	Heat.knob(h, Rect2(a + Vector2(226, 6), Vector2(116, 38)))
	if Save.d.hard: for i in 2: Kit.act(h, Rect2(a + Vector2(8 + i * 78, 7), Vector2(74, 34)), "hard%d" % i, ["Normal", "Hard"][i], set_hard.bind(i == 1), "on" if hard == (i == 1) else "steel", 14, true, 4)
## one mission: goal, threat, what it opens and earns, and the start button. prize draws the middle part of a side job
static func details(h, q: Rect2, m: Dictionary, open: bool, done: bool, word: String, prize := Callable()) -> void:
	var t := q.position + Vector2(16, 0); var tall := q.size.y; var lv: int = m.level + (8 if hard and Save.d.hard else 0)
	h.label(h, t + Vector2(0, 35), m.name, 21 if Kit.wide(h, m.name, 21, h.stencil) < 226 else 17, BONE, 0, false, h.stencil); h.label(h, t + Vector2(0, 54), "%s, threat %d%s" % [m.type, lv, ", without a partner" if m.has("alone") else ""], 14, AMB)
	h.para(t + Vector2(0, 74), m.goal, 15, 224, BONE, HORIZONTAL_ALIGNMENT_LEFT, 2); var y := 112.0; var n: int = m.opens.size()
	if prize.is_valid(): prize.call(h, t + Vector2(0, y)); y += 90
	else:
		var rh := 36 if n < 3 else 24; Kit.well(h, Rect2(t + Vector2(-2, y), Vector2(228, 24 + n * rh))); h.label(h, t + Vector2(7, y + 17), "Opened" if done else "Opens", 13, SOFT, 0, false, h.semi); if done: Kit.tick(h, t + Vector2(212, y + 13), 6)
		for i in n:
			var u := Story.opens_text(m.opens[i]); var w: float = y + 40 + i * rh; if n > 2: w -= 7; Art.part(h, u[0], t + Vector2(24, w), 0.36, Color.WHITE if open else Color(0.45, 0.45, 0.45), true); h.label(h, t + Vector2(48, w + 5), u[1], 15); continue
			Art.part(h, u[0], t + Vector2(24, w - 1), 0.5 if not u[0].begins_with("face") else 0.56, Color.WHITE if open else Color(0.45, 0.45, 0.45), true); h.label(h, t + Vector2(48, w - 2), u[1], 15); h.label(h, t + Vector2(48, w + 13), u[2], 13 if Kit.wide(h, u[2], 13, h.semi) < 172 else 11, SOFT, 0, false, h.semi)
		y += 30 + n * rh
	Kit.well(h, Rect2(t + Vector2(-2, y), Vector2(228, 40))); h.label(h, t + Vector2(7, y + 17), "You earn", 13, SOFT, 0, false, h.semi); var e := t + Vector2(9, y + 34); e.x += Kit.mat(h, e, "scrap", "%d" % int((60 + 15 * lv) * Heat.PAY[Heat.now()]), AMB) + 14
	h.label(h, e, "%d experience" % int((50 + 8 * lv) * Heat.PAY[Heat.now()]), 14); if Save.d.slots: h.label(h, t + Vector2(219, y + 34), "Armour", 14, BONE, 2)
	Kit.big(h, q.position + Vector2(14, tall - 68), 228, "fight", word, to_talk.bind(h.g), open)
# ---------------------------------------------------------------- before a mission
static func chosen() -> Dictionary: return JobPage.mission() if JobPage.on else Story.CH[ch].missions[mi]
static func talk(h) -> void:
	var g = h.g; var m := chosen(); speech(h, m.talk, m.name, m.goal, advance.bind(h, m), "Fight" if line >= m.talk.size() - 1 else "Next"); var y: float = h.size.y / 2 + 100; var x: float = h.size.x / 2
	Kit.act(h, Rect2(x - 330, y, 110, 44), "leave", "Back", func(): g.state = "home", "steel", 16)
	if line >= m.talk.size() - 1: Rooms.table(h, Rect2(x - 210, y, 306, 44), Rect2(x - 330, y - 180, 660, 166))
	if line < m.talk.size() - 1: Kit.act(h, Rect2(x - 210, y, 110, 44), "skip", "Skip", func(): line = m.talk.size() - 1, "steel", 16)
static func speech(h, lines: Array, head: String, sub: String, go: Callable, word: String) -> void:
	var f: Rect2 = h.full(); var k := maxf(f.size.x / 2600.0, f.size.y / 1400.0); var stage: int = Story.now.map if Story.now else chosen().get("map", Story.CH[ch].map); h.draw_texture_rect_region(street_of(stage), f, Rect2(300, 300, f.size.x / k, f.size.y / k), Color(0.8, 0.84, 0.86)); Kit.backdrop(h, 0.5); Kit.slide(h, "talk%d" % line); var x: float = h.size.x / 2; var y: float = h.size.y / 2
	h.label(h, Vector2(x, y - 138), head, 40, BONE, 1, true, h.stencil); h.draw_multiline_string(h.semi, Vector2(x - 330, y - 113), sub, HORIZONTAL_ALIGNMENT_CENTER, 660, 15, 2, SOFT)
	var q: Array = lines[line]; var hero: bool = Save.HEROES.has(q[0]); var nm: String = Save.HEROES[q[0]].name if hero else Story.WHO[q[0]][0]; var job := JobPage.of(Story.now.id) if Story.now else [JobPage.who] if JobPage.on else []; var left: bool = q[0] == (job[0] if job else "rook")
	var r := Rect2(Vector2(x - 330, y - 80), Vector2(660, 166)); Kit.plate(h, r); var w := Rect2(r.position + Vector2(14 if left else 476, 14), Vector2(170, 130)); Kit.well(h, w)
	if hero: Wear.portrait(h, q[0], w.get_center() + Vector2(0, -2), 0.68)
	else: Art.part(h, Story.WHO[q[0]][1], w.get_center() + Vector2(0, -2), 0.8 if q[0] == "king" else 1.26 if Story.WHO[q[0]].size() < 3 else Story.WHO[q[0]][2], Color.WHITE, true)
	var tx := r.position + Vector2(206 if left else 28, 0); h.label(h, tx + Vector2(0, 40), nm, 21, AMB, 0, false, h.stencil); Kit.rule(h, tx + Vector2(0, 49), 420); h.para(tx + Vector2(0, 76), q[1], 20, 424, BONE, HORIZONTAL_ALIGNMENT_LEFT, 3)
	if lines.size() > 1: for i in lines.size(): h.draw_circle(tx + Vector2(5 + i * 14, 146), 3.6, AMB if i == line else Color("5d696c"))
	if line < lines.size() - 1: h.hits.append([h.full(), "line", go])      # the last line needs the button, so nobody starts a fight by accident
	Kit.big(h, Vector2(x + 110, y + 96), 220, "go", word, go)
static func advance(h, m: Dictionary) -> void:
	if line < m.talk.size() - 1: line += 1
	else: h.fingers.clear(); h.feeds.clear(); h.lag = 1; if JobPage.on: JobPage.start(h.g, JobPage.who, JobPage.mi, hard and Save.d.hard)
	else: Story.begin(h.g, ch, mi, hard and Save.d.hard)
# ---------------------------------------------------------------- squad
static func squad(h, o: Vector2, tall: float) -> void:
	var g = h.g; var d := Save.d; var keys := Save.HEROES.keys(); var pair := Save.pair(false); var st := (tall + 6) / keys.size(); var more := tall - 324
	if who not in d.heroes: who = "rook"
	for i in keys.size():
		var k: String = keys[i]; var r := Rect2(o + Vector2(12, 55 + i * st), Vector2(140, st - 6)); var have: bool = k in d.heroes; var y := r.get_center().y
		if have: Kit.act(h, r, "hero" + k, "", set_who.bind(k), "on" if k == who else "steel", 15, true, 2)
		else: Kit.well(h, r)
		Art.part(h, "face_" + k, Vector2(r.position.x + 25, y - 1), 0.64, Color.WHITE if have else Color(0.2, 0.24, 0.26), true); h.label(h, Vector2(r.position.x + 52, y - 4), Save.HEROES[k].name, 16, BONE if have else Kit.DIM)
		if have:
			if fresh_cat(k) or Skill.due(k): Kit.dot(h, Vector2(r.end.x - 9, r.position.y + 9))
			h.label(h, Vector2(r.position.x + 52, y + 11), "Level %d" % Save.level(k), 13, SOFT, 0, false, h.semi); if k in pair: h.label(h, Vector2(r.end.x - 7, y + 11), "Leads" if pair[0] == k else "Partner", 13, AMB if pair[0] == k else RIFT, 2)
			h.bar(Vector2(r.position.x + 52, y + 16), 76, 3, Save.level_part(k), RIFT)
		else: Kit.lock(h, Vector2(r.position.x + 57, y + 5), 0.8); h.label(h, Vector2(r.position.x + 69, y + 11), "After " + where("hero", k), 13, Kit.DIM, 0, false, h.semi)
	var q: Dictionary = Save.HEROES[who]; var s := Save.stats(who); var p := Rect2(o + Vector2(160, 55), Vector2(290, tall)); Kit.plate(h, p); var a := p.position
	Kit.well(h, Rect2(a + Vector2(72, 12), Vector2(146, 110 + more))); Wear.portrait(h, who, a + Vector2(145, 67 + more / 2), 0.56 + more * 0.004, Color.WHITE, Wear.trying(who, pick)); var i := 0
	for k in Save.SLOTS:
		var r := Rect2(a + Vector2(14 + 210 * (i % 2), 12 + (i / 2) * (58 + more)), Vector2(52, 52)); var it: Dictionary = Save.worn(who).get(k, {}); Kit.cell(h, r, it, it and is_same(it, pick)); i += 1
		if it: h.hits.append([r.grow(3), "slot" + k, set_pick.bind(it)])
		elif k in d.slots: h.label(h, r.get_center() + Vector2(0, 5), Save.SLOTS[k], 13, SOFT, 1, false, h.semi); h.hits.append([r.grow(3), "slot" + k, set_only.bind(k)]); if only == k: Kit.frame(h, r, AMB, 2)
		else: Kit.lock(h, r.get_center() + Vector2(0, -8)); h.label(h, r.get_center() + Vector2(0, 17), "After " + where("slot", k), 13 if Kit.wide(h, "After " + where("slot", k), 13, h.semi) < 48 else 12, Kit.DIM, 1, false, h.semi)
	var cr := Rect2(a + Vector2(177, 17), Vector2(36, 36)); var col: String = d.collar.get(who, "")      # the collar sits in the corner of the portrait
	if d.collars:
		var dn := Kit.act(h, cr, "collar", "", toggle.bind("collar"), "on" if list == "collar" else "steel", 14, true, 4)
		if col: Art.part(h, Gear.COLLARS[col].icon, cr.get_center() + Vector2(0, dn), 0.46, Color.WHITE, true)
		else: Art.part(h, "collar_ninth", cr.get_center() + Vector2(0, dn), 0.42, Color(0.35, 0.42, 0.44, 0.8), true)
	Skill.button(h, Rect2(a + Vector2(77, 17), Vector2(36, 36)), who, list == "skill")
	if d.heroes.size() > 1: Orders.button(h, Rect2(a + Vector2(77, 87 + more), Vector2(58, 30)), who, list == "habit")
	if d.slots or d.collars: Wear.button(h, Rect2(a + Vector2(171, 87 + more), Vector2(42, 30)), a + Vector2(145, 74 + more))
	var b := a + Vector2(0, more); h.label(h, b + Vector2(16, 145), q.name, 20, BONE, 0, false, h.stencil); var nx := 25 + Kit.wide(h, q.name, 20, h.stencil); h.label(h, b + Vector2(nx, 145), "%s, level %d" % [q.role, Save.level(who)], 14, SOFT, 0, false, h.semi)
	if Save.level(who) < 10: h.bar(b + Vector2(188, 136), 50, 6, Save.level_part(who), RIFT); h.label(h, b + Vector2(274, 145), "to %d" % (Save.level(who) + 1), 13, SOFT, 2, false, h.semi)
	else: h.label(h, b + Vector2(274, 145), "Highest", 13, RIFT, 2)
	Kit.rule(h, b + Vector2(16, 152), 258)
	for e in [["Always", q.passive, 169], ["Ultimate", q.ult_text, 186]]: var w: String = e[1].trim_suffix("."); h.label(h, b + Vector2(16, e[2]), e[0], 13, AMB); h.label(h, b + Vector2(66, e[2]), w, 13 if Kit.wide(h, w, 13, h.semi) < 212 else 12, BONE, 0, false, h.semi)
	Kit.stats(h, Rect2(b + Vector2(14, 193), Vector2(262, 39)), [[str(int(q.hp + s.hp)), "Health"], [str(s.armour), "Armour"], ["+%d%%" % roundi(s.dmg * 100), "Damage"], ["%d%%" % roundi(s.crit * 100), "Critical"]])
	var chips := [["gun", Arsenal.GUNS[Save.gun(who)].icon, "Gun", d.guns.size() > 1 or who in d.own], ["trap", Arsenal.TRAPS[Save.kit(who, "trap")].icon, "Trap", d.traps.size() > 1], ["core", "el_" + Save.kit(who, "core"), "Core", d.els.size() > 1], ["spell", "el_" + Save.kit(who, "spell"), "Spell", d.spells]]
	for n in 4:
		var c: Array = chips[n]; var r := Rect2(b + Vector2(14 + n * 66.6, 238), Vector2(62, 36)); var dn := 0.0
		if c[3]: dn = Kit.act(h, r, "chip" + c[0], "", toggle.bind(c[0]), "on" if list == c[0] else "steel", 14, true, 3)
		else: Kit.well(h, r)
		var has: bool = Art.uim.has(c[1]); if has: Art.part(h, c[1], r.position + Vector2(18, 18 + dn), 0.42, Color.WHITE, true)
		else: Kit.lock(h, r.position + Vector2(17, 16))
		h.label(h, r.position + Vector2(57, 23 + dn), c[2], 13, BONE if c[3] else Kit.DIM, 2, false, h.semi)
	var lr := Rect2(b + Vector2(14, 280), Vector2(126, 33)); var rr := Rect2(b + Vector2(148, 280), Vector2(128, 33))
	if pair[0] == who:
		Kit.well(h, lr); h.label(h, lr.get_center() + Vector2(0, 5), "Leads the squad", 14, AMB, 1)
		if pair.size() > 1: Kit.act(h, rr, "swap", "Swap with " + Save.HEROES[pair[1]].name, put.bind(g, pair[1], 0), "steel", 14)
	elif who in pair: Kit.well(h, lr); h.label(h, lr.get_center() + Vector2(0, 5), "Partner", 14, RIFT, 1); Kit.act(h, rr, "swap", "Make leader", put.bind(g, who, 0), "steel", 14)
	else: Kit.act(h, lr, "lead", "Make leader", put.bind(g, who, 0), "steel", 14); Kit.act(h, rr, "mate", "Make partner", put.bind(g, who, 1), "steel", 14)
	if list == "skill": Skill.page(h, o + Vector2(458, 55), tall, who)
	elif list == "habit": Orders.page(h, o + Vector2(458, 55), tall, who)
	elif list: choices(h, o + Vector2(458, 55), tall)
	else: stash(h, o + Vector2(458, 55), tall)
static func put(g, k: String, i: int) -> void:
	var p := Save.pair(false); p.erase(k)
	Save.d.pair = [k, p[0]] if i == 0 else [p[0], k]
	g.save()
static func act_wear(g, on: bool) -> void:
	if not on: Save.wear(who, pick)
	elif not Save.strip(who, pick.slot): note = "The stash is full."
	page = 0; g.play("reload"); g.save()
static func act_raise(g) -> void: Save.pay(Save.price(pick)); pick.lvl += 1; g.play("reload"); g.save()
static func act_scrap(g) -> void:
	if not sure: sure = true; return
	sure = false; Save.gain(Save.scraps(pick)); Save.d.stash.erase(pick); pick = {}; page = 0; g.play("snap"); g.save()
static func go_on(g, win: bool) -> void:
	var job := JobPage.of(Story.now.id)
	if win: enter(g)
	elif job: JobPage.start(g, job[0], job[1], Story.hard)
	else: Story.begin(g, ch, mi, Story.hard)
static func set_tab(t: String) -> void: tab = t; note = ""; list = ""; sure = false; pick = {}; only = ""; page = 0; Rooms.menu = false; Stall.enter()
static func set_mission(i: int) -> void: mi = i; note = ""
## a cat who has joined, but whose page was never opened
static func fresh_cat(k: String) -> bool: return k != "rook" and k != who and not Save.d.xp.has(k) and "cat_" + k not in Save.d.taught
static func set_who(k: String) -> void:
	if "cat_" + k not in Save.d.taught: Save.d.taught.append("cat_" + k)
	who = k; pick = {}; note = ""; list = ""; sure = false
static func set_only(k: String) -> void: only = k; page = 0; pick = {}; list = ""; sure = false; note = ""
static func set_pick(it: Dictionary) -> void:
	var same: bool = pick and is_same(pick, it); pick = {} if same else it; note = ""; list = ""; sure = false; it.erase("new"); page = 0
	if not same and not Save.d.stash.any(func(q): return is_same(q, it)): only = it.slot      # a worn piece: show what could replace it
	elif not same: page = maxi(0, find(sorted(), it)) / 6
static func find(a: Array, it: Dictionary) -> int:
	for i in a.size(): if is_same(a[i], it): return i
	return -1
static func set_page(i: int) -> void: page = i
static func set_hard(on: bool) -> void: hard = on
static func to_talk(g) -> void: line = 0; Rooms.menu = false; Story.fresh.clear(); g.state = "talk"
static func to_squad(g) -> void: enter(g); set_tab("squad"); if JobPage.on: set_who(JobPage.who)
static func to_prize(g) -> void: enter(g); JobPage.to_gun(JobPage.who)
static func choose(i: int) -> void:
	ch = i; mi = 0
	for m in 6: if Story.is_open(i, m): mi = m
static func toggle(k: String) -> void: list = "" if list == k else k; note = ""; pick = {}; page = 0
## every choice with what it does, tap one to take it
static func choices(h, a: Vector2, tall: float) -> void:
	var g = h.g; var d := Save.d; Kit.plate(h, Rect2(a, Vector2(374, tall))); var ids: Array = (d.els if list in ["core", "spell"] else d[list + "s"]).duplicate(); var now: String = Save.gun(who) if list == "gun" else d.collar.get(who, "") if list == "collar" else Save.kit(who, list)
	if list == "gun":
		if Save.HEROES[who].gun not in ids: ids.push_front(Save.HEROES[who].gun)
		if who in d.own or JobPage.shown(): ids.push_front(Arsenal.own_gun(who))      # while it is locked this line says where it comes from
	Kit.head(h, a + Vector2(16, 30), {"gun": "Gun for " + Save.HEROES[who].name, "trap": "Trap for " + Save.HEROES[who].name, "core": "Core for " + Save.HEROES[who].name, "spell": "Spell for " + Save.HEROES[who].name, "collar": "Collar for " + Save.HEROES[who].name}[list]); Kit.act(h, Rect2(a + Vector2(290, 9), Vector2(70, 30)), "close", "Close", toggle.bind(list), "steel", 14, true, 6)
	var per := int((tall - 56) / 44); var pages := ceili(ids.size() / float(per)); page = clampi(page, 0, pages - 1); var st := minf(52, (tall - 60) / mini(per, ids.size()))
	for i in 2 if pages > 1 else 0:
		var on := page > 0 if i == 0 else page < pages - 1; var pr := Rect2(a + Vector2(206 + i * 41, 9), Vector2(37, 30)); var dn := Kit.act(h, pr, "cpage%d" % i, "", set_page.bind(page + (1 if i else -1)), "steel", 14, on, 3); var c := pr.get_center() + Vector2(0, dn); var s := -4.0 if i == 0 else 4.0
		h.draw_polyline(PackedVector2Array([c + Vector2(-s, -7), c + Vector2(s, 0), c + Vector2(-s, 7)]), BONE if on else Kit.DIM, 2.6, true)
	ids = ids.slice(page * per, (page + 1) * per)
	for i in ids.size():
		var k: String = ids[i]; var r := Rect2(a + Vector2(14, 48 + i * st), Vector2(346, st - 5)); var mid := r.get_center().y; if list == "gun" and JobPage.locked_gun(h, r, k): continue
		Kit.act(h, r, "take" + k, "", equip.bind(g, k), "on" if k == now else "steel", 15, true, 2)
		Art.part(h, Gear.COLLARS[k].icon if list == "collar" else Arsenal.GUNS[k].icon if list == "gun" else Arsenal.TRAPS[k].icon if list == "trap" else "el_" + k, Vector2(r.position.x + 24, mid), minf(0.56, st / 82.0), Color.WHITE, true); var tx := r.position.x + 48
		if list == "gun":
			var u: Dictionary = Arsenal.GUNS[k]; h.label(h, Vector2(tx, mid - 2), u.name, 15); var sx := 0.0
			if u.has("own"): var s: String = Save.HEROES[u.own].name + "'s own."; h.label(h, Vector2(tx, mid + 12), s, 13, AMB, 0, false, h.semi); sx = Kit.wide(h, s, 13, h.semi) + 5
			h.label(h, Vector2(tx + sx, mid + 12), u.text, 13, SOFT, 0, false, h.semi)
			h.label(h, Vector2(r.position.x + 164, mid - 3), "Each rat" if Arsenal.wide(k) else "Damage", 13, SOFT, 0, false, h.semi); h.label(h, Vector2(r.position.x + 236, mid - 3), str(int(u.dps)), 14, BONE, 2); h.label(h, Vector2(r.position.x + 250, mid - 3), "Reach", 13, SOFT, 0, false, h.semi); h.bar(Vector2(r.position.x + 288, mid - 11), 44, 5, u.reach / 380.0, RIFT)
		elif list == "collar":
			h.label(h, Vector2(tx, mid - 2), Gear.COLLARS[k].name, 15); h.label(h, Vector2(tx, mid + 12), Gear.COLLARS[k].text, 13 if Kit.wide(h, Gear.COLLARS[k].text, 13, h.semi) < 292 else 12, SOFT, 0, false, h.semi); var by = d.collar.find_key(k)
			if by: h.label(h, Vector2(r.end.x - 10, mid - 3), "Worn, tap to take off" if by == who else "On " + Save.HEROES[by].name, 13, AMB if by == who else SOFT, 2, false, h.semi)
		else:
			h.label(h, Vector2(tx, mid - 2), Arsenal.TRAPS[k].name if list == "trap" else k.capitalize(), 15); h.label(h, Vector2(tx, mid + 12), Arsenal.TRAPS[k].text if list == "trap" else TELL[list][k], 13, SOFT, 0, false, h.semi)
			if k == now: Kit.tick(h, Vector2(r.end.x - 18, mid), 8, AMB)
const TELL := {"core": {"fire": "Rats burn, and the fire spreads.", "frost": "Rats slow down, then freeze.", "storm": "Current jumps to the rats nearby.", "venom": "Poison that builds up with every hit.", "gravity": "Pulls rats together.", "light": "Marks rats, they take more damage."},
	"spell": {"fire": "A jar that sets the ground on fire.", "frost": "A ring of cold around you.", "storm": "A jar of lightning.", "venom": "A jar with a poison cloud.", "gravity": "A jar that drags rats in.", "light": "A ring of light around you."}}
static func equip(g, k: String) -> void:
	if list == "gun": Save.d.gun[who] = k
	elif list == "collar": Gear.wear(who, k)
	else: Save.choose(who, list, k)
	g.play("reload"); g.save()
# ---------------------------------------------------------------- after a boss
const ENDS := {"4-6": "The Rift is held", "5-6": "Everyone is home", "6-6": "A light at every door"}
static func epilogue() -> bool: line = 0; return Story.now.has("last")
static func after(h) -> void:
	var m: Dictionary = Story.now; var job := JobPage.of(m.id); speech(h, m.last, Jobs.LIST[job[0]].title if job and job[1] == 2 else ENDS.get(m.id, "After the fight"), JobPage.after(job[0]) if job and job[1] == 2 else Story.CH[ch].after if ENDS.has(m.id) else "", after_next.bind(h.g, m), "Continue" if line >= m.last.size() - 1 else "Next")
static func after_next(g, m: Dictionary) -> void:
	if line < m.last.size() - 1: line += 1
	else: g.state = "won"
# ---------------------------------------------------------------- stash
## best first, only the chosen slot
static func sorted() -> Array:
	var a: Array = Save.d.stash.filter(func(it): return only == "" or it.slot == only); a.sort_custom(ahead); return a
static func ahead(x: Dictionary, y: Dictionary) -> bool:
	if x.rar != y.rar: return x.rar > y.rar
	if x.lvl != y.lvl: return x.lvl > y.lvl
	if x.slot != y.slot: return x.slot < y.slot
	return Save.armour(x) > Save.armour(y)
static func better(it: Dictionary, hs: Array) -> bool:
	return hs.any(func(k): var w: Dictionary = Save.worn(k).get(it.slot, {}); return w.is_empty() or Save.armour(it) > Save.armour(w))
## one bonus of a piece as [name, number, text]
const WORD := {"speed": "Speed", "hp": "Health", "reload": "Reload speed", "dash": "Dash distance", "dmg": "Damage", "nopush": "Cannot be pushed", "build": "Element build-up", "ult": "Ultimate charge", "mag": "Magazine", "crit": "Critical chance", "critd": "Critical damage", "trap": "Trap damage"}
static func value(it: Dictionary, k: String) -> float:
	if it.is_empty(): return 0.0
	var p: Array = Save.SETS[it.set][it.slot]; return 0.0 if p[2] != k else 1.0 if k == "nopush" else p[3] * (1 + 0.2 * it.rar)
static func say(k: String, v: float, sign := true) -> String:
	if k == "nopush": return "Yes" if v > 0 else "No"
	var n := roundi(v if k in ["hp", "armour"] else v * 100); return ("%+d" % n if sign and n else str(n)) + ("%" if k not in ["hp", "armour"] and n else "")
static func stash(h, a: Vector2, tall: float) -> void:
	var g = h.g; var d := Save.d; Kit.plate(h, Rect2(a, Vector2(374, tall))); Kit.head(h, a + Vector2(16, 29), "Stash", "%d of %d" % [d.stash.size(), Save.STASH]); var n := 0
	for k in ["", "head", "body", "paws", "feet"]:
		var r := Rect2(a + Vector2(136 + n * 45, 9), Vector2(41, 29)); Kit.act(h, r, "only" + k, "All" if k == "" else "", set_only.bind(k), "on" if only == k else "steel", 14, true, 2); n += 1
		if k: Art.part(h, "gear_%s_%s" % [{"head": "runner", "body": "bulwark", "paws": "runner", "feet": "runner"}[k], k], r.get_center(), 0.36, Color.WHITE if k in d.slots else Color(0.4, 0.4, 0.4), true)
	var all := sorted(); var rows := 1 if pick else int((tall - 100) / 54); var pages := maxi(1, ceili(all.size() / float(rows * 6))); page = clampi(page, 0, pages - 1)
	for i in rows * 6:
		var r := Rect2(a + Vector2(33 + (i % 6) * 52.4, 47 + (i / 6) * 54), Vector2(47, 47)); var k := page * rows * 6 + i; var it: Dictionary = all[k] if k < all.size() else {}
		Kit.cell(h, r, it, it and is_same(it, pick), "up" if it and better(it, [who]) else "")
		if it: h.hits.append([r.grow(2), "it%d" % k, set_pick.bind(it)])
	if pages > 1:
		for i in 2:
			var on := page > 0 if i == 0 else page < pages - 1; var c := a + Vector2(19 if i == 0 else 357, 47 + rows * 27 - 3); var s := -5.0 if i == 0 else 5.0
			h.draw_polyline(PackedVector2Array([c + Vector2(-s, -10), c + Vector2(s, 0), c + Vector2(-s, 10)]), BONE if on else Color("4b585d"), 3.2, true); if on: h.hits.append([Rect2(c - Vector2(16, 26), Vector2(30, 52)), "page%d" % i, set_page.bind(page + (1 if i else -1))])
	var y := tall - 40
	if d.slots.is_empty(): h.label(h, a + Vector2(187, y + 6), "Finish mission 1-2 to open the first armour slot.", 14, SOFT, 1, false, h.semi); return
	if pick.is_empty():
		if all.is_empty(): h.label(h, a + Vector2(187, 130), "Nothing here yet.", 15, SOFT, 1, false, h.semi)
		Kit.arrow_up(h, a + Vector2(28, y + 4)); h.label(h, a + Vector2(42, y + 9), "More armour than %s wears" % Save.HEROES[who].name, 13, SOFT, 0, false, h.semi); Kit.dot(h, a + Vector2(242, y + 4)); h.label(h, a + Vector2(253, y + 9), "New", 13, SOFT, 0, false, h.semi); h.label(h, a + Vector2(16, y + 26), "Tap a piece to compare it. Two or four of one set work together.", 13, SOFT, 0, false, h.semi); return
	detail(h, a, tall)
## the chosen piece against the one worn now, value by value
static func detail(h, a: Vector2, tall: float) -> void:
	var g = h.g; var q: Dictionary = Save.SETS[pick.set]; var worn: Dictionary = Save.worn(who).get(pick.slot, {}); var on: bool = worn and is_same(worn, pick); var w := Rect2(a + Vector2(14, 102), Vector2(346, tall - 166)); var b := w.position; Kit.well(h, w)
	Kit.cell(h, Rect2(b + Vector2(8, 8), Vector2(40, 40)), pick); h.label(h, b + Vector2(58, 23), Save.name_of(pick), 17, Save.RAR[pick.rar][1]); h.label(h, b + Vector2(58, 40), "%s, level %d" % [Save.RAR[pick.rar][0], pick.lvl], 13, SOFT, 0, false, h.semi); h.label(h, b + Vector2(338, 22), q.name + " set", 13, SOFT, 2, false, h.semi)
	if on: h.label(h, b + Vector2(338, 40), "Worn now", 13, SOFT, 2, false, h.semi)
	else: h.label(h, b + Vector2(248, 40), "Worn now", 13, SOFT, 2, false, h.semi); h.label(h, b + Vector2(294, 40), "This", 13, SOFT, 2, false, h.semi)
	Kit.rule(h, b + Vector2(8, 53), 330); var ks: Array = [q[pick.slot][2]]; var y := 70.0
	if worn and not on: var o: String = Save.SETS[worn.set][worn.slot][2]; if o not in ks: ks.append(o)
	for k in ["armour"] + ks:
		var now := (float(Save.armour(worn)) if worn else 0.0) if k == "armour" else value(worn, k); var new := float(Save.armour(pick)) if k == "armour" else value(pick, k); var sg: bool = k != "armour"; h.label(h, b + Vector2(8, y), "Armour" if k == "armour" else WORD[k], 14, SOFT, 0, false, h.semi)
		if on: h.label(h, b + Vector2(338, y), say(k, new, sg), 14, BONE, 2)
		else:
			h.label(h, b + Vector2(248, y), say(k, now, sg), 14, SOFT, 2); h.label(h, b + Vector2(294, y), say(k, new, sg), 14, BONE, 2); var df := new - now
			h.label(h, b + Vector2(338, y), "Same" if absf(df) < 0.004 else ("Gained" if df > 0 else "Lost") if k == "nopush" else say(k, df), 14, SOFT if absf(df) < 0.004 else Kit.UP if df > 0 else Kit.DOWN, 2)
		y += 17
	# what happens to the set bonuses
	var has := Save.sets(who); var will := has.duplicate(); var msg := []
	if not on: will[pick.set] = will.get(pick.set, 0) + 1; if worn: will[worn.set] -= 1
	for k in will:
		for n in [[2, "two"], [4, "four"]]:
			var x: int = has.get(k, 0); var z: int = will[k]
			if x >= n[0] and z < n[0]: msg.push_front([false, "%s %d to %d. You lose:" % [Save.SETS[k].name, x, z], Save.SETS[k][n[1]]])
			elif z >= n[0] and x < n[0]: msg.append([true, "%s %d of 4. You gain:" % [Save.SETS[k].name, z], Save.SETS[k][n[1]]])
	var f := Rect2(b + Vector2(5, w.size.y - 37), Vector2(336, 33))
	if msg.size() > 1:
		for i in 2: var m: Array = msg[i]; var r := Rect2(f.position + Vector2(0, i * 17), Vector2(336, 16)); h.draw_rect(r, Color(0.13, 0.3, 0.15, 0.7) if m[0] else Color(0.47, 0.15, 0.11, 0.6)); h.label(h, r.position + Vector2(8, 12.5), ("You gain: " if m[0] else "You lose: ") + m[2], 13, Kit.UP if m[0] else Kit.DOWN, 0, false, h.semi)
	elif msg.size() == 1:
		var m: Array = msg[0]; Kit.box(h, f, Color(0.16, 0.34, 0.17, 0.55) if m[0] else Color(0.47, 0.15, 0.11, 0.55), Color(0.11, 0.24, 0.13, 0.45) if m[0] else Color(0.35, 0.11, 0.09, 0.45), Color("6fae62") if m[0] else Color("b9543f"), 1.2, 5); h.label(h, f.position + Vector2(9, 14), m[1], 13, Kit.UP if m[0] else Kit.DOWN); h.label(h, f.position + Vector2(9, 28), m[2], 13, BONE, 0, false, h.semi)
	else:
		var n: int = will.get(pick.set, 0); for i in 2: var ok := n >= 2 + i * 2; h.label(h, f.position + Vector2(4, 13 + i * 15), ["Two: ", "Four: "][i] + q[["two", "four"][i]], 13, RIFT if ok else Kit.DIM, 0, false, h.semi); if i == 0: h.label(h, f.position + Vector2(332, 13), "%d of 4" % n, 13, SOFT, 2, false, h.semi)
	# actions
	var c := Save.price(pick); var most: bool = pick.lvl >= 5; var pay := Save.can_pay(c); var z := a + Vector2(14, tall - 57)
	Kit.act(h, Rect2(z, Vector2(108, 43)), "act0", "Take off" if on else "Wear", act_wear.bind(g, on), "steel" if on else "red", 18)
	var r1 := Rect2(z + Vector2(116, 0), Vector2(120, 43)); var dn := Kit.act(h, r1, "act1", "Highest level" if most else "", act_raise.bind(g), "steel", 15, pay and not most)
	if not most: h.label(h, r1.position + Vector2(60, 17 + dn), "Raise to %d" % (pick.lvl + 1) if pay else "To raise, find", 15 if pay else 13, BONE if pay else SOFT, 1); price(h, r1.position + Vector2(60, 36 + dn), c, Save.d.bank)
	var r2 := Rect2(z + Vector2(244, 0), Vector2(102, 43)); dn = Kit.act(h, r2, "act2", "" if not on else "Take it off first", act_scrap.bind(g), "red" if sure else "line", 13, not on)
	if not on:
		h.label(h, r2.position + Vector2(51, 17 + dn), "Tap again" if sure else "Take apart", 14, BONE if sure else Kit.DOWN, 1); var u := Save.scraps(pick); var x := 0.0
		for m in u: Kit.mat(h, r2.position + Vector2(17 + x, 36 + dn), m, "+%d" % u[m], BONE if sure else SOFT, 13, 0.23); x += 48
## a price, centred at p; when the bank is short it shows only what is missing
static func price(h, p: Vector2, c: Dictionary, bank: Dictionary, z := 14) -> void:
	var short := c.keys().filter(func(m): return bank[m] < c[m]); var ks: Array = short if short else c.keys(); var w := -8.0
	for m in ks: w += 19 + Kit.wide(h, ("%d more" % (c[m] - bank[m])) if short else str(c[m]), z if not short else 13)
	if short.size() > 1: w = -8.0; for m in ks: w += 19 + Kit.wide(h, "+%d" % (c[m] - bank[m]), 13)
	p.x -= (w - 10) / 2 + 2
	for m in ks: p.x += Kit.mat(h, p, m, str(c[m]) if not short else ("+%d" % (c[m] - bank[m]) if short.size() > 1 else "%d more" % (c[m] - bank[m])), BONE if not short else Kit.DOWN, z if not short else 13, 0.25) + 10
# ---------------------------------------------------------------- the Long Watch
static func change(g, i: int) -> void:      # the next cat for this place
	var a := Save.allowed(true); var p := Save.pair(true); var rest: Array = a.filter(func(k): return k != p[1 - i])
	p[i] = rest[(rest.find(p[i]) + 1) % rest.size()]; Save.d.pair = p; g.save()
static func turn(g) -> void: var p := Save.pair(true); Save.d.pair = [p[1], p[0]]; g.save()
static func team(h, a: Vector2, tall: float, alone := false) -> void:
	var g = h.g; var p := Save.pair(true); var more := tall - 324; Kit.plate(h, Rect2(a, Vector2(404, tall))); Kit.head(h, a + Vector2(18, 30), "Your squad", "you play the leader"); var many := Save.allowed(true).size() > 2
	for i in 2:
		var r := Rect2(a + Vector2(16 + i * 190, 44), Vector2(182, 150 + more)); Kit.well(h, r); Wear.portrait(h, p[i], r.get_center() + Vector2(0, -2), 0.74); var q: Dictionary = Save.HEROES[p[i]]; var y := 214 + more
		h.label(h, a + Vector2(20 + i * 190, y), q.name, 18, BONE, 0, false, h.stencil); h.label(h, a + Vector2(196 + i * 190, y), "Leader" if i == 0 else "Stays home" if alone else "Bot partner", 13, AMB if i == 0 else SOFT if alone else RIFT, 2)
		h.label(h, a + Vector2(20 + i * 190, y + 17), "Level %d, %s" % [Save.level(p[i]), gun_name(p[i])], 13, SOFT, 0, false, h.semi)
		if many: Kit.act(h, Rect2(a + Vector2(16 + i * 190, tall - 62), Vector2(140 if i == 0 else 182, 40)), "cat%d" % i, "Change cat", change.bind(g, i), "steel", 15)
	if many: Kit.act(h, Rect2(a + Vector2(162, tall - 62), Vector2(38, 40)), "turn", "", turn.bind(g), "steel", 15); swap_mark(h, a + Vector2(181, tall - 42))
	else: Kit.act(h, Rect2(a + Vector2(16, tall - 62), Vector2(372, 40)), "turn", "Swap the leader", turn.bind(g), "steel", 15)
static func gun_name(k: String) -> String: var u: Dictionary = Arsenal.GUNS[Save.gun(k)]; return u.name if u.has("own") else u.name.to_lower()
static func swap_mark(h, c: Vector2) -> void:
	for s in [-1, 1]: var y: float = 5.0 * s; h.draw_line(c + Vector2(-9, y), c + Vector2(9, y), BONE, 2.2, true); h.draw_polyline(PackedVector2Array([c + Vector2(4 * s, y - 4), c + Vector2(9 * s, y), c + Vector2(4 * s, y + 4)]), BONE, 2.2, true)
# ---------------------------------------------------------------- after a mission
static func loot(h, b: Vector2, w: float, tall: float, win: bool) -> void:
	var g = h.g; Kit.plate(h, Rect2(b, Vector2(w, tall))); Kit.head(h, b + Vector2(18, 28), "Brought home", ("and %d scrap for the mission" % int((60 + 15 * Story.now.level) * Heat.pay(g)) if Story.now else "") if win else "half of it was lost"); var n := 0; var cw := (w - 32 - 15) / 4
	for m in ["scrap", "leather", "powder", "plate"]:
		var r := Rect2(b + Vector2(16 + n * (cw + 5), 38), Vector2(cw, 36)); Kit.well(h, r); var all := int(Purse.last.get("mats", {}).get(m, 0)) if Team.stage == "after" else int(g.pouch[m]); var kept := all if win else int(all * 0.5); Art.part(h, "mat_" + m, r.position + Vector2(18, 18), 0.4, Color.WHITE, true)
		h.label(h, r.position + Vector2(33, 24), str(int(kept * clampf(Kit.age() * 1.6, 0, 1))), 17, AMB if n == 0 else BONE); if not win and all: h.label(h, r.position + Vector2(cw - 6, 24), "-%d" % (all - kept), 13, Kit.DOWN, 2)
		n += 1
	var bag: Array = g.bag.duplicate(); bag.sort_custom(ahead); var hs := crew(g); var good := bag.filter(better.bind(hs)).size(); h.label(h, b + Vector2(18, 95), "Armour", 14); h.label(h, b + Vector2(64, 95), "%d %s, best first" % [bag.size(), "piece" if bag.size() == 1 else "pieces"] if bag else "none this time", 13, SOFT, 0, false, h.semi)
	if win and Story.now and Sets.news: h.label(h, b + Vector2(w - 18, 95), "New armour set: " + Save.SETS[Sets.news].name, 13, RIFT, 2, false, h.semi)
	for i in mini(14, bag.size()): Kit.cell(h, Rect2(b + Vector2(16 + (i % 7) * 53.6, 103 + (i / 7) * 53), Vector2(48, 48)), bag[i], false, "up" if better(bag[i], hs) else "")
	if good and bag.size() < 12:
		var r := Rect2(b + Vector2(w - 172, 157), Vector2(156, 46)); Kit.box(h, r, Color(0.16, 0.34, 0.17, 0.6), Color(0.11, 0.24, 0.13, 0.5), Color("6fae62"), 1.2); h.label(h, r.position + Vector2(10, 19), "%d %s more armour" % [good, "has" if good == 1 else "have"], 13, BONE, 0, false, h.semi); h.label(h, r.position + Vector2(10, 35), "than your squad wears", 13, BONE, 0, false, h.semi)
	Kit.rule(h, b + Vector2(18, tall - 38), w - 36); var full: int = Save.d.stash.size(); h.label(h, b + Vector2(18, tall - 17), "Stash %d of %d" % [full, Save.STASH], 13, SOFT, 0, false, h.semi); h.bar(b + Vector2(112, tall - 25), 110, 6, full / float(Save.STASH), AMB if full >= 30 else RIFT); h.label(h, b + Vector2(w - 18, tall - 17), "%d places left" % (Save.STASH - full), 13, AMB if full >= 30 else SOFT, 2)
## who the armour is for: the squad of this run, a side job has its own leader
static func crew(g) -> Array: return g.cats.map(func(c): return c.kind).filter(func(k): return k in Save.d.heroes) if Story.now and JobPage.of(Story.now.id) else Save.pair(Story.now.is_empty())
static func fresh_count(g) -> int: var hs := crew(g); return g.bag.filter(better.bind(hs)).size()
static func rose(k: String) -> bool: return Save.level(k) > mini(10, int(sqrt((Save.d.xp.get(k, 0) - xp[k]) / 60.0)) + 1)
static func result(h, win: bool) -> void:
	var g = h.g; Kit.backdrop(h, 0.72); var o := Kit.origin(h); var more := Kit.room(h); Kit.band(h, o.y); var tall := 252 + more; var a := o + Vector2(12, 58); var job := JobPage.of(Story.now.id); var on_way := JobPage.step(job) if win and Story.fresh.is_empty() else []
	h.label(h, o + Vector2(16, 31), Story.now.name if win else Story.lost_text(g), 23, BONE, 0, false, h.stencil)
	h.label(h, o + Vector2(828, 30), "Side job finished" if win and job and job[1] == 2 else ENDS.get(Story.now.id, "Chapter complete" if Story.now.kind == "boss" and Story.now.id.ends_with("-6") else "Mission complete") if win else Story.now.name, 15, RIFT if win else SOFT, 2); Kit.slide(h, "result")
	Kit.plate(h, Rect2(a, Vector2(404, tall))); Kit.head(h, a + Vector2(18, 28), ("On the way" if on_way else "Opened") if win else "Keep trying", Rooms.rest_text())
	if Story.fresh.is_empty() and not on_way: h.para(a + Vector2(18, 56), "Nothing new this time, but the armour and experience count." if win else Story.advice(g), 16, 366); for i in mini(2, g.cats.size()): if not win: Wear.portrait(h, g.cats[i].kind, a + Vector2(140 + i * 124, 144 + more / 2), 0.56, Color(0.75, 0.75, 0.75))
	var got := Story.fresh.map(Story.opens_text) if not on_way else [on_way]; var fn := got.size()
	var news: Array = Jobs.LIST.keys().filter(JobPage.fresh) if win and job.is_empty() else []
	if news: var w: String = "%d new side jobs" % news.size() if news.size() > 1 else "New side job for " + Save.HEROES[news[0]].name; h.label(h, a + Vector2(386, 28), w, 14, AMB, 2, false, h.semi); Kit.dot(h, a + Vector2(376 - Kit.wide(h, w, 14, h.semi), 23))
	for i in fn:
		var u: Array = got[i]; var fw := (372.0 - (fn - 1) * 6) / fn; var r := Rect2(a + Vector2(16 + i * (fw + 6), 40), Vector2(fw, 62)); Kit.well(h, r)
		if fn > 2: Art.part(h, u[0], r.position + Vector2(22, 31), 0.5, Color.WHITE, true); h.para(r.position + Vector2(42, 28 if Kit.wide(h, u[1], 14) > 74 else 36), u[1], 14, 76, BONE, HORIZONTAL_ALIGNMENT_LEFT, 2); continue
		Art.part(h, u[0], r.position + Vector2(32, 31), 0.74, Color.WHITE, true); h.label(h, r.position + Vector2(64, 28), u[1], 17); h.label(h, r.position + Vector2(64, 46), u[2], 13 if Kit.wide(h, u[2], 13, h.semi) < 114 or fn == 1 else 11, RIFT, 0, false, h.semi)
	var n := 0
	if win:
		for k in xp:
			var r := Rect2(a + Vector2(16, 112 + n * 44), Vector2(372, 40)); Kit.well(h, r); var up := rose(k); Art.part(h, "face_" + k, r.position + Vector2(22, 19), 0.6, Color.WHITE, true)
			h.label(h, r.position + Vector2(44, 25), Save.HEROES[k].name, 15); h.label(h, r.position + Vector2(104, 25), "Level %d" % Save.level(k), 13, SOFT, 0, false, h.semi); h.bar(r.position + Vector2(154, 17), 100, 7, Save.level_part(k) * clampf(Kit.age() * 1.6, 0, 1), RIFT)
			h.label(h, r.position + Vector2(364, 25), "Level up" if up and fmod(Kit.age(), 1.6) < 1.0 else "+%d experience" % xp[k], 13, AMB if up and fmod(Kit.age(), 1.6) < 1.0 else BONE, 2); n += 1
	Kit.stats(h, Rect2(a + Vector2(16, tall - 52), Vector2(372, 40)), [[str(g.kills), "Rats beaten"], [str(g.trap_kills), "By traps"], ["%d:%02d" % [int(g.run_time) / 60, int(g.run_time) % 60], "Time"]])
	loot(h, o + Vector2(424, 58), 408, tall, win); ends(h, o, more, "To the station" if not win else "", "Continue" if win else "Try again", enter.bind(g), go_on.bind(g, win)); h.draw_set_transform(Vector2.ZERO)
## the row of buttons under every result: station, armour, and the main action on the right
static func ends(h, o: Vector2, more: float, back: String, word: String, home: Callable, go: Callable) -> void:
	var y := 326 + more; var n := fresh_count(h.g); var x := 12.0; var prize: bool = not Story.now.is_empty() and h.g.state == "won" and Story.fresh.any(func(q): return q[0] == "own")
	if back: Kit.act(h, Rect2(o + Vector2(x, y), Vector2(150, 46)), "home", back, home, "steel", 17); x += 160
	Kit.act(h, Rect2(o + Vector2(x, y), Vector2(150, 46)), "gear", "See the gun" if prize else "Equip armour" if n else "Squad", to_prize.bind(h.g) if prize else to_squad.bind(h.g), "steel", 17)
	if n and not prize: var c := o + Vector2(x + 147, y + 2); h.draw_circle(c, 10.5, INK); h.draw_circle(c, 9, RIFT); h.label(h, c + Vector2(0, 5), str(n), 13, INK, 1)
	Kit.big(h, o + Vector2(576, y - 3), 256, "goon", word, go)
