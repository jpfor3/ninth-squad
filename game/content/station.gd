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
static var line := 0          # dialogue
static var hard := false
static var note := ""
static var list := ""         # open choice: gun, trap, core or spell
static var sure := false      # second tap takes a piece apart
static var xp := {}           # experience of the last mission
static var maps := {}         # chapter pictures, kept so they stay loaded while drawn
static func enter(g) -> void:
	Story.leave(); list = ""; sure = false; g.state = "home"; g.music.stop(); note = ""; pick = {}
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
static func cell(h, r: Rect2, it: Dictionary, on := false) -> void:
	var c: Color = Save.RAR[it.rar][1] if it else Color("4b585d")
	box(h, r, Color(c, 0.2) if it else Color(INK, 0.6), RIFT if on else c, 2.6 if on else 1.6)
	if it:
		Art.part(h, "gear_%s_%s" % [it.set, it.slot], r.get_center(), r.size.x / 74.0, Color.WHITE, true)
		if it.lvl > 0: h.label(h, r.end - Vector2(5, 5), "+%d" % it.lvl, 12, BONE, 2, true)
static func prices(h, p: Vector2, c: Dictionary) -> void:
	for m in c: Art.part(h, "mat_" + m, p + Vector2(7, -4), 0.24, Color.WHITE, true); h.label(h, p + Vector2(17, 1), "%d/%d" % [Save.d.bank[m], c[m]], 13, BONE if Save.d.bank[m] >= c[m] else Color("ff9c86")); p.x += 78
# ---------------------------------------------------------------- frame
static func draw(h) -> void:
	var g = h.g; h.dim(0.74); var o := Vector2(h.size.x / 2 - 422, h.size.y / 2 - 195)
	if ch < 0: var n := Story.next_up(); ch = n[0]; mi = n[1]
	h.draw_rect(Rect2(h.full().position.x, o.y, h.full().size.x, 46), Color(INK, 0.85))
	h.label(h, o + Vector2(16, 31), "Station Nine", 23, BONE, 0, false, h.stencil)
	var x := 190.0
	for q in [["story", "Story"], ["squad", "Squad"], ["watch", "The Long Watch"]]:
		var w: float = 34 + h.bold.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x; var r := Rect2(o + Vector2(x, 5), Vector2(w, 37)); var on: bool = tab == q[0]
		box(h, r, Color("3a474b") if on else Color("1c2629"), AMB if on else Color("4b585d")); h.label(h, r.get_center() + Vector2(0, 6), q[1], 16, BONE if on else SOFT, 1); h.hits.append([r, "tab" + q[0], set_tab.bind(q[0])]); x += w + 7
	x = 552
	for m in ["scrap", "leather", "powder", "plate"]: Art.part(h, "mat_" + m, o + Vector2(x, 23), 0.34, Color.WHITE, true); h.label(h, o + Vector2(x + 13, 28), str(Save.d.bank[m]), 14, AMB if m == "scrap" else BONE); x += 66 if m == "scrap" else 50
	var b := Rect2(o + Vector2(766, 5), Vector2(66, 37)); box(h, b, Color("1c2629"), Color("4b585d")); h.label(h, b.get_center() + Vector2(0, 5), "Back", 14, SOFT, 1); h.hits.append([b, "back", func(): g.state = "title"])
	match tab:
		"story": story(h, o)
		"squad": squad(h, o)
		"watch": watch(h, o)
	if note: h.label(h, o + Vector2(422, 384), note, 14, AMB, 1, true)
# ---------------------------------------------------------------- story map
static func story(h, o: Vector2) -> void:
	var g = h.g
	for i in 4:
		var r := Rect2(o + Vector2(12, 56 + i * 78), Vector2(172, 72)); var on := i == ch; var open := Story.is_open(i, 0); var n := 0
		for m in 6: if Story.is_done(i, m): n += 1
		plate(h, r, Color.WHITE if on else Color(0.72, 0.72, 0.72) if open else Color(0.45, 0.45, 0.45), "card_on" if on else "card", 20)
		h.label(h, r.position + Vector2(17, 46), str(i + 1), 34, AMB if on else SOFT, 0, false, h.stencil); h.label(h, r.position + Vector2(46, 32), Story.CH[i].title, 16, BONE if open else SOFT); h.label(h, r.position + Vector2(46, 51), "%d of 6 done" % n if open else "Finish chapter %d" % i, 13, SOFT, 0, false, h.semi)
		if on: h.draw_rect(Rect2(r.position + Vector2(4, 20), Vector2(3, 32)), AMB)
		h.hits.append([r, "ch%d" % i, choose.bind(i)])
	var c: Dictionary = Story.CH[ch]; var p := Rect2(o + Vector2(192, 56), Vector2(376, 306)); plate(h, p)
	var v := Rect2(p.position + Vector2(13, 13), Vector2(350, 206)); if not maps.has(c.map): maps[c.map] = load(Maps.LIST[c.map].image)
	h.draw_texture_rect_region(maps[c.map], v, Rect2(0, 60, 3200, 1883), Color(0.62, 0.66, 0.68))
	var pts := []
	for i in 6: pts.append(v.position + Vector2(36 + i * 56, [140, 84, 142, 78, 130, 72][i]))
	for i in 5:
		var a: Vector2 = pts[i]; var b: Vector2 = pts[i + 1]; var ok := Story.is_done(ch, i); h.draw_line(a, b, INK, 7, true); h.draw_line(a, b, RIFT if ok else Color("6d7775"), 3, true)
	for i in 6:
		var a: Vector2 = pts[i]; var ok := Story.is_done(ch, i); var open := Story.is_open(ch, i); var big := 21.0 if i == 5 else 17.0; var col := RIFT if ok else AMB if open else Color("6d7775")
		if i == mi: h.draw_circle(a, big + 7, Color(col, 0.3)); h.draw_arc(a, big + 6, 0, TAU, 32, BONE, 2, true)
		h.draw_circle(a, big + 2, INK); h.draw_circle(a, big, col if ok or open else Color("2b3539")); h.draw_circle(a, big - 4, Color("1c2629")); h.label(h, a + Vector2(0, 6), str(i + 1), 17, col, 1)
		h.hits.append([Rect2(a - Vector2(25, 28), Vector2(50, 56)), "m%d" % i, set_mission.bind(i)])
	h.para(p.position + Vector2(18, 240), c.after if Story.is_done(ch, 5) else c.plot, 14, 340, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 4)
	var m: Dictionary = c.missions[mi]; var q := Rect2(o + Vector2(576, 56), Vector2(256, 306)); plate(h, q); var t := q.position + Vector2(18, 0); var open := Story.is_open(ch, mi)
	h.label(h, t + Vector2(0, 36), m.name, 21, BONE, 0, false, h.stencil); h.label(h, t + Vector2(0, 55), "%s, level %d" % [m.type, m.level + (8 if hard and Save.d.hard else 0)], 14, AMB)
	h.para(t + Vector2(0, 76), m.goal, 15, 222, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 3)
	h.label(h, t + Vector2(0, 124), "Opened" if Story.is_done(ch, mi) else "Opens", 13, SOFT, 0, false, h.semi)
	for i in m.opens.size():
		var u := Story.opens_text(m.opens[i]); var y: float = 146 + i * 38; Art.part(h, u[0], t + Vector2(17, y), 0.5 if not u[0].begins_with("face") else 0.6, Color.WHITE if open else Color(0.4, 0.4, 0.4), true); h.label(h, t + Vector2(42, y - 1), u[1], 15); h.label(h, t + Vector2(42, y + 14), u[2], 13, SOFT, 0, false, h.semi)
	if Save.d.hard:
		var r := Rect2(t + Vector2(0, 208), Vector2(110, 26)); box(h, r, Color("5a2a22") if hard else Color("1c2629"), RED if hard else Color("4b585d")); h.label(h, r.get_center() + Vector2(0, 5), "Hard: on" if hard else "Hard: off", 13, BONE, 1); h.hits.append([r.grow(6), "hard", set_hard.bind(not hard)])
	h.button("b_red", "fight", q.position + Vector2(29, 243), "Start mission" if open else "Locked", to_talk.bind(g), BONE, 18, open)
# ---------------------------------------------------------------- before a mission
static func talk(h) -> void:
	var g = h.g; var m: Dictionary = Story.CH[ch].missions[mi]; speech(h, m.talk, m.name, m.goal, advance.bind(h, m), "Fight" if line >= m.talk.size() - 1 else "Next")
	h.button("b_steel", "skip", Vector2(h.size.x / 2 - 330, h.size.y / 2 + 92), "Back", func(): g.state = "home")
static func speech(h, lines: Array, head: String, sub: String, go: Callable, word: String) -> void:
	h.dim(0.7); var x: float = h.size.x / 2; var y: float = h.size.y / 2
	h.label(h, Vector2(x, y - 140), head, 40, BONE, 1, true, h.stencil); h.draw_multiline_string(h.semi, Vector2(x - 330, y - 116), sub, HORIZONTAL_ALIGNMENT_CENTER, 660, 15, 2, SOFT)
	var q: Array = lines[line]; var hero: bool = Save.HEROES.has(q[0]); var nm: String = Save.HEROES[q[0]].name if hero else Story.WHO[q[0]][0]; var left: bool = q[0] == "rook"
	var r := Rect2(Vector2(x - 330, y - 80), Vector2(660, 160)); plate(h, r)
	Art.part(h, "art_" + q[0] if hero else Story.WHO[q[0]][1], r.position + Vector2(100 if left else 560, 74), (0.8 if hero else 1.4 if q[0] != "king" else 0.95), Color.WHITE, true)
	var tx := r.position + Vector2(212 if left else 36, 0); h.label(h, tx + Vector2(0, 42), nm, 21, AMB, 0, false, h.stencil); h.para(tx + Vector2(0, 74), q[1], 21, 410, BONE, HORIZONTAL_ALIGNMENT_LEFT, 3)
	h.hits.append([h.full(), "line", go]); h.button("b_red", "go", Vector2(x + 132, y + 92), word, go)
static func advance(h, m: Dictionary) -> void:
	if line < m.talk.size() - 1: line += 1
	else: h.fingers.clear(); h.feeds.clear(); h.lag = 1; Story.begin(h.g, ch, mi, hard and Save.d.hard)
# ---------------------------------------------------------------- squad
static func squad(h, o: Vector2) -> void:
	var g = h.g; var d := Save.d; var keys := Save.HEROES.keys(); var pair := Save.pair(false)
	for i in 6:
		var k: String = keys[i]; var r := Rect2(o + Vector2(12, 54 + i * 52), Vector2(140, 48)); var have: bool = k in d.heroes; var on := k == who
		box(h, r, Color("3a474b") if on else Color(INK, 0.75), AMB if on else Color("4b585d")); Art.part(h, "face_" + k, r.position + Vector2(25, 21), 0.72, Color.WHITE if have else Color(0.12, 0.14, 0.15), true)
		h.label(h, r.position + Vector2(50, 21), Save.HEROES[k].name, 15, BONE if have else SOFT); h.label(h, r.position + Vector2(50, 38), ("Level %d" % Save.level(k) + (", leads" if pair[0] == k else ", partner" if k in pair else "")) if have else "Not found yet", 13, RIFT if k in pair and have else SOFT, 0, false, h.semi)
		if have: h.hits.append([r, "hero" + k, set_who.bind(k)])
	if who not in d.heroes: who = "rook"
	var q: Dictionary = Save.HEROES[who]; var s := Save.stats(who); var p := Rect2(o + Vector2(158, 54), Vector2(290, 310)); plate(h, p); var a := p.position
	Art.part(h, "art_" + who, a + Vector2(145, 84), 0.72, Color.WHITE, true); h.label(h, a + Vector2(145, 160), "%s, %s" % [q.name, q.role.to_lower()], 16, BONE, 1)
	var i := 0
	for k in Save.SLOTS:
		var r := Rect2(a + Vector2(16 if i % 2 == 0 else 224, 18 + (i / 2) * 68), Vector2(50, 50)); var it: Dictionary = Save.worn(who).get(k, {}); var open: bool = k in d.slots; cell(h, r, it, it and is_same(it, pick)); h.label(h, r.position + Vector2(25, 62), Save.SLOTS[k] if open else "Locked", 13, SOFT, 1, false, h.semi)
		if it: h.hits.append([r.grow(4), "slot" + k, set_pick.bind(it)])
		i += 1
	h.para(a + Vector2(18, 178), q.passive + " " + q.ult + ": " + q.ult_text, 13, 262, SOFT, HORIZONTAL_ALIGNMENT_CENTER, 2)
	h.label(h, a + Vector2(145, 212), "Health %d    Armour %d    Damage +%d%%    Critical %d%%" % [q.hp + s.hp, s.armour, roundi(s.dmg * 100), roundi(s.crit * 100)], 13, BONE, 1)
	h.bar(a + Vector2(20, 219), 244, 5, Save.level_part(who), RIFT)
	var chips := [["gun", Arsenal.GUNS[Save.gun(who)].icon, "Gun", d.guns.size() > 1], ["trap", Arsenal.TRAPS[d.trap].icon, "Trap", d.traps.size() > 1], ["core", "el_" + d.core, "Core", d.els.size() > 1], ["spell", "el_" + d.spell, "Spell", d.spells]]
	for n in 4:
		var c: Array = chips[n]; var r := Rect2(a + Vector2(16 + n * 65, 232), Vector2(60, 40)); box(h, r, Color(INK, 0.6), Color("8e9b99") if c[3] else Color("3a474b"))
		if Art.uim.has(c[1]): Art.part(h, c[1], r.position + Vector2(15, 20), 0.42, Color.WHITE, true)
		h.label(h, r.position + Vector2(56, 25), c[2], 13, SOFT, 2, false, h.semi)
		if c[3]: h.hits.append([r, "chip" + c[0], toggle.bind(c[0])])
	var lead := Rect2(a + Vector2(16, 276), Vector2(125, 28)); var mate := Rect2(a + Vector2(149, 276), Vector2(125, 28))
	for e in [[lead, "Lead with " + q.name, pair[0] != who, 0], [mate, "Take as partner", pair[0] != who and who not in pair, 1]]:
		box(h, e[0], Color("8a3526") if e[2] else Color("1c2629"), AMB if e[2] else Color("3a474b")); h.label(h, e[0].get_center() + Vector2(0, 5), e[1], 13, BONE if e[2] else Color("6d7775"), 1)
		if e[2]: h.hits.append([e[0].grow(4), "pair%d" % e[3], func(): put(g, who, e[3])])
	if list: choices(h, o + Vector2(454, 54))
	else: stash(h, o + Vector2(454, 54))
static func put(g, k: String, i: int) -> void:
	var p := Save.pair(false); p.erase(k)
	Save.d.pair = [k, p[0]] if i == 0 else [p[0], k]
	g.save()
static func act_wear(g, on: bool) -> void:
	if not on: Save.wear(who, pick)
	elif not Save.strip(who, pick.slot): note = "The stash is full."
	g.play("reload"); g.save()
static func act_raise(g) -> void: Save.pay(Save.price(pick)); pick.lvl += 1; g.play("reload"); g.save()
static func act_scrap(g) -> void:
	if not sure: sure = true; return
	sure = false; Save.gain(Save.scraps(pick)); Save.d.stash.erase(pick); pick = {}; g.play("snap"); g.save()
static func go_on(g, win: bool) -> void:
	if win: enter(g)
	else: Story.begin(g, ch, mi, Story.hard)
static func set_tab(t: String) -> void: tab = t; note = ""; list = ""; sure = false
static func set_mission(i: int) -> void: mi = i; note = ""
static func set_who(k: String) -> void: who = k; pick = {}; note = ""; list = ""; sure = false
static func set_pick(it: Dictionary) -> void: pick = it; note = ""; list = ""; sure = false
static func set_page(i: int) -> void: page = i
static func set_hard(on: bool) -> void: hard = on
static func to_talk(g) -> void: line = 0; Story.fresh.clear(); g.state = "talk"
static func to_squad(g) -> void: enter(g); tab = "squad"
static func choose(i: int) -> void:
	ch = i; mi = 0
	for m in 6: if Story.is_open(i, m): mi = m
static func toggle(k: String) -> void: list = "" if list == k else k; note = ""; pick = {}
## every choice with what it does, tap one to take it
static func choices(h, a: Vector2) -> void:
	var g = h.g; var d := Save.d; plate(h, Rect2(a, Vector2(378, 310))); var ids: Array = (d.els if list in ["core", "spell"] else d[list + "s"]).duplicate(); var now: String = Save.gun(who) if list == "gun" else d[list]
	if list == "gun" and Save.HEROES[who].gun not in ids: ids.push_front(Save.HEROES[who].gun)
	h.label(h, a + Vector2(18, 27), {"gun": "Gun for " + Save.HEROES[who].name, "trap": "Trap for the squad", "core": "Element in every gun", "spell": "Spell for the squad"}[list], 17); var c := Rect2(a + Vector2(296, 7), Vector2(68, 27)); box(h, c, Color("1c2629"), Color("8e9b99")); h.label(h, c.get_center() + Vector2(0, 5), "Close", 13, BONE, 1); h.hits.append([c.grow(5), "close", toggle.bind(list)])
	var step := minf(46, 262.0 / ids.size())
	for i in ids.size():
		var k: String = ids[i]; var r := Rect2(a + Vector2(14, 40 + i * step), Vector2(350, step - 4)); var on := k == now; var mid := r.get_center().y
		box(h, r, Color("3a474b") if on else Color(INK, 0.6), AMB if on else Color("4b585d"))
		Art.part(h, Arsenal.GUNS[k].icon if list == "gun" else Arsenal.TRAPS[k].icon if list == "trap" else "el_" + k, Vector2(r.position.x + 22, mid), step / 86.0, Color.WHITE, true)
		if list == "gun":
			var u: Dictionary = Arsenal.GUNS[k]; h.label(h, Vector2(r.position.x + 44, mid - 2), u.name, 15); h.label(h, Vector2(r.position.x + 44, mid + 13), u.text, 13, SOFT, 0, false, h.semi)
			for q in [["Damage", u.dps / 120.0, 160], ["Reach", u.reach / 380.0, 256]]: var nx: float = r.position.x + q[2]; h.label(h, Vector2(nx, mid - 3), q[0], 13, SOFT, 0, false, h.semi); h.bar(Vector2(nx + (46 if q[0] == "Damage" else 37), mid - 10), 44, 4, q[1], RIFT)
		else:
			h.label(h, Vector2(r.position.x + 44, mid - 2), Arsenal.TRAPS[k].name if list == "trap" else k.capitalize(), 15); h.label(h, Vector2(r.position.x + 44, mid + 13), Arsenal.TRAPS[k].text if list == "trap" else TELL[list][k], 13, SOFT, 0, false, h.semi)
		h.hits.append([r, "take" + k, equip.bind(g, k)])
const TELL := {"core": {"fire": "Rats burn, and the fire spreads.", "frost": "Rats slow down, then freeze.", "storm": "Current jumps to the rats nearby.", "venom": "Poison that builds up with every hit.", "gravity": "Pulls rats together.", "light": "Marks rats, they take more damage."},
	"spell": {"fire": "A jar that sets the ground on fire.", "frost": "A ring of cold around you.", "storm": "A jar of lightning.", "venom": "A jar with a poison cloud.", "gravity": "A jar that drags rats in.", "light": "A ring of light around you."}}
static func equip(g, k: String) -> void:
	if list == "gun": Save.d.gun[who] = k
	else: Save.d[list] = k
	g.play("reload"); g.save()
# ---------------------------------------------------------------- after a boss
static func epilogue() -> bool: line = 0; return Story.now.has("last")
static func after(h) -> void:
	var m: Dictionary = Story.now; speech(h, m.last, "The Rift is held" if m.id == "4-6" else "After the fight", Story.CH[ch].after if m.id == "4-6" else "", after_next.bind(h.g, m), "Continue" if line >= m.last.size() - 1 else "Next")
static func after_next(g, m: Dictionary) -> void:
	if line < m.last.size() - 1: line += 1
	else: g.state = "won"
static func stash(h, a: Vector2) -> void:
	var g = h.g; var d := Save.d; plate(h, Rect2(a, Vector2(378, 310))); h.label(h, a + Vector2(18, 28), "Stash", 17, BONE); h.label(h, a + Vector2(66, 28), "%d of %d" % [d.stash.size(), Save.STASH], 13, SOFT, 0, false, h.semi)
	var per := 12; var pages := maxi(1, ceili(d.stash.size() / float(per))); page = clampi(page, 0, pages - 1)
	if pages > 1:
		var r := Rect2(a + Vector2(268, 8), Vector2(94, 28)); box(h, r, Color("1c2629"), Color("8e9b99")); h.label(h, r.get_center() + Vector2(0, 5), "Page %d of %d" % [page + 1, pages], 13, BONE, 1); h.hits.append([r.grow(5), "page", set_page.bind((page + 1) % pages)])
	for i in per:
		var r := Rect2(a + Vector2(16 + (i % 6) * 58, 40 + (i / 6) * 58), Vector2(54, 54)); var n := page * per + i; var it: Dictionary = d.stash[n] if n < d.stash.size() else {}; cell(h, r, it, it and is_same(it, pick))
		if it: h.hits.append([r, "it%d" % n, set_pick.bind(it)])
	if d.slots.is_empty(): h.label(h, a + Vector2(189, 200), "Finish mission 2 to open the first armour slot.", 14, SOFT, 1, false, h.semi); return
	if pick.is_empty(): h.para(a + Vector2(20, 184), "Elite rats, bosses and missions drop armour. Tap a piece to wear it, raise it or turn it into materials. Two or four pieces of one set work together.", 14, 336); return
	var q: Dictionary = Save.SETS[pick.set]; var p: Array = q[pick.slot]; var worn: Dictionary = Save.worn(who).get(pick.slot, {}); var on: bool = worn and is_same(worn, pick); var n: int = Save.sets(who).get(pick.set, 0)
	h.label(h, a + Vector2(18, 176), p[0], 17, Save.RAR[pick.rar][1]); h.label(h, a + Vector2(360, 176), "%s, level %d" % [Save.RAR[pick.rar][0], pick.lvl], 13, SOFT, 2, false, h.semi)
	var diff := Save.armour(pick) - (Save.armour(worn) if worn and not on else 0)
	h.label(h, a + Vector2(18, 194), "Armour %d%s.  %s%s" % [Save.armour(pick), "" if on or not worn else " (%+d)" % diff, Save.bonus(pick), ""], 13, BONE, 0, false, h.semi)
	h.label(h, a + Vector2(18, 212), "%s, you wear %d" % [q.name, n], 13, SOFT, 0, false, h.semi); h.label(h, a + Vector2(18, 228), "Two: " + q.two, 13, RIFT if n >= 2 else Color("8e9b99"), 0, false, h.semi); h.label(h, a + Vector2(18, 244), "Four: " + q.four, 13, RIFT if n >= 4 else Color("8e9b99"), 0, false, h.semi)
	var c := Save.price(pick); var most: bool = pick.lvl >= 5
	var act := [["Take off" if on else "Wear", true, act_wear.bind(g, on)], ["Raise" if not most else "Highest level", not most and Save.can_pay(c), act_raise.bind(g)], ["Tap again" if sure else "Take apart", not on, act_scrap.bind(g)]]
	for i in 3:
		var r := Rect2(a + Vector2(16 + i * 117, 266), Vector2(111, 32)); var e: Array = act[i]; box(h, r, [Color("8a3526") if not sure else Color("3a474b"), Color("22605c"), Color("3a474b") if not sure else Color("c23a26")][i] if e[1] else Color("1c2629"), Color("8e9b99") if e[1] else Color("3a474b")); h.label(h, r.get_center() + Vector2(0, 5), e[0], 14, BONE if e[1] else Color("6d7775"), 1)
		if e[1]: h.hits.append([r.grow(3), "act%d" % i, e[2]])
	if not most: prices(h, a + Vector2(138, 260), c)
# ---------------------------------------------------------------- the Long Watch
static func watch(h, o: Vector2) -> void:
	var g = h.g; var p := Save.pair(true); var a := o + Vector2(152, 62); plate(h, Rect2(a, Vector2(540, 296)))
	for i in 2: Art.part(h, "art_" + p[i], a + Vector2(110 + i * 320, 104), 0.84, Color.WHITE, true)
	h.label(h, a + Vector2(270, 74), "Best wave", 15, SOFT, 1, false, h.semi); h.label(h, a + Vector2(270, 116), str(g.best), 44, RIFT, 1, false, h.stencil)
	h.para(a + Vector2(60, 206), "Endless waves with a boss every five. Your levels and armour count, and everything you find comes home.", 15, 420, SOFT, HORIZONTAL_ALIGNMENT_CENTER, 2)
	h.button("b_red", "watchgo", a + Vector2(171, 240), "Stand watch", func(): Story.leave(); h.start(p[0]))
# ---------------------------------------------------------------- after a mission
static func result(h, win: bool) -> void:
	var g = h.g; h.dim(0.8); var x: float = h.size.x / 2; var y: float = h.size.y / 2 - 195
	h.label(h, Vector2(x, y + 46), Story.now.name if win else "The cart is lost" if Story.now.kind == "escort" and Story.share(g) <= 0 else "The squad has fallen", 36, BONE, 1, true, h.stencil); h.label(h, Vector2(x, y + 68), ("The Rift is held" if Story.now.id == "4-6" else "Chapter complete" if Story.now.kind == "boss" else "Mission complete") if win else "Half of what you found was lost.", 16, RIFT if win else SOFT, 1, true, h.semi)
	plate(h, Rect2(x - 330, y + 82, 322, 218)); plate(h, Rect2(x + 8, y + 82, 322, 218)); var a := Vector2(x - 312, y + 82); var b := Vector2(x + 26, y + 82)
	h.label(h, a + Vector2(0, 30), "Opened" if win else "Keep trying", 16, AMB)
	if Story.fresh.is_empty(): h.para(a + Vector2(0, 56), "Nothing new this time, but the armour and experience count." if win else Story.advice(g), 17, 284)
	for i in Story.fresh.size():
		var u := Story.opens_text(Story.fresh[i]); var q := a + Vector2(26, 66 + i * 58); Art.part(h, u[0], q, 0.8 if not u[0].begins_with("face") else 0.85, Color.WHITE, true); h.label(h, q + Vector2(38, 1), u[1], 18); h.label(h, q + Vector2(38, 18), u[2], 13, SOFT, 0, false, h.semi)
	var fx := 0.0
	if win:
		for k in xp: Art.part(h, "face_" + k, a + Vector2(fx + 18, 186), 0.66, Color.WHITE, true); h.label(h, a + Vector2(fx + 40, 184), "Level %d" % Save.level(k), 15); h.label(h, a + Vector2(fx + 40, 201), "+%d experience" % xp[k], 13, RIFT, 0, false, h.semi); fx += 146
	h.label(h, b + Vector2(0, 30), "Brought home", 16, AMB); var cx := 0.0
	for m in g.pouch: Art.part(h, "mat_" + m, b + Vector2(cx + 9, 50), 0.32, Color.WHITE, true); h.label(h, b + Vector2(cx + 22, 55), str(int(g.pouch[m] * (1.0 if win else 0.5))), 14); cx += 72
	for i in mini(10, g.bag.size()): cell(h, Rect2(b + Vector2((i % 5) * 58, 70 + (i / 5) * 58), Vector2(52, 52)), g.bag[i])
	if g.bag.is_empty(): h.label(h, b + Vector2(0, 96), "No armour this time.", 14, SOFT, 0, false, h.semi)
	h.label(h, b + Vector2(0, 206), "%d rats beaten in %d:%02d" % [g.kills, int(g.run_time) / 60, int(g.run_time) % 60], 13, SOFT, 0, false, h.semi)
	h.button("b_red", "goon", Vector2(x + 4, y + 312), "To the station" if win else "Try again", go_on.bind(g, win)); h.button("b_steel", "gear", Vector2(x - 170, y + 312), "Squad", to_squad.bind(g))
