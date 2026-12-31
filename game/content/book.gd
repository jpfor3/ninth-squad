class_name Book
## The field book: a page for every rat, elite, boss and armour set. Meeting one shows it, a full page tells a story and pays scrap once.
## kind: id, name, picture, how many for a full page, how to beat it, field note
const RATS := [
	["runner", "Runner", "runner_1", 300, "Weak alone. Keep moving, so they never bite together.", "They run ahead of everyone. Not to be first at the fight, but to see if the way is free."],
	["trooper", "Trooper", "trooper_1", 200, "A red line shows where he will shoot. Step aside.", "The helmets come from a school play. Somebody polished every single one."],
	["shield", "Shield rat", "shield_1", 150, "Shoot from behind, or use traps and rockets.", "Doors of lifts and lockers. Behind most of them walks somebody smaller."],
	["bomber", "Bomber", "bomber_1", 40, "He bursts when he is close or beaten. Let him go off among the others.", "He writes a name on each barrel. We asked Tick. They are places, not people."],
	["spitter", "Spitter", "spitter_1", 40, "Leave the green puddle. Fire dries it.", "What he spits is the water from the lower tunnels. They all drank it."],
	["thief", "Thief", "thief_1", 40, "He takes scrap and runs. Beat him before he reaches a gate.", "He never takes medicine from Sable's bag. He looks inside and closes it again."],
	["brute", "Brute", "brute_1", 40, "Lure him into a wall and he is dazed.", "He carried a wagon wheel for eleven days, because the wagon still had people in it."],
	["medic", "Medic", "medic_1", 40, "He heals the others. Beat him first.", "Sable knows the knots of his bandages. They learned from the same book."],
	["sparker", "Sparker", "sparker_1", 30, "Dash through his current to cut the link.", "The coil on his back once lit a platform. He still hums the station song."],
	["sniper", "Sniper", "sniper_1", 40, "When the red line stops moving, step aside.", "Vesper left a shell on his roof. The next night there was one on ours."],
	["digger", "Digger", "digger_1", 40, "Leave the cracked ground. When he is up, he needs a moment.", "He dug for nine days towards a knocking. Eleven came out. He still listens at walls."],
	["umbrella", "Umbrella", "umbrella_1", 40, "Go around his umbrella, or wait until it shuts.", "It never rains down there. It drips. He holds it over whoever walks beside him."],
	["drummer", "Drummer", "drummer_1", 30, "One hit and he loses the beat.", "In the tunnels nobody sees the one in front. So he drums, and nobody gets lost."],
	["netter", "Netter", "netter_1", 40, "Leave the circle. Caught anyway: dash.", "The same net hung under the bridge while the children crossed."],
	["glider", "Glider", "glider_1", 40, "Shoot him down over the others.", "Sewn from tents. He was the first to see that there is still a sky."]]
const ELITES := [
	["plate", "Plated elite", "trooper_1", 15, "A trap breaks his plate at once.", "The plate is a street sign. It says: evacuation route."],
	["split", "Splitter", "runner_1", 15, "Three runners follow. Keep some room.", "Three in one coat. It is warmer, and only one of them has to be brave."],
	["chief", "Commander", "shield_1", 15, "Rats in his ring are faster. Take him out first.", "He counts them in the morning and he counts them at night."],
	["rage", "Berserker", "trooper_1", 15, "He runs below half health. Finish him quickly.", "Ash found his word on the radio, again and again. It means: hurry."],
	["tip", "Tick's rat", "thief_1", 3, "Cut him off between two gates.", "Tick says he owes him money. Tick owes everyone money."],
	["hoard", "The Collector", "thief_1", 3, "He eats what lies around. You get it back twice.", "Buttons, spoons, a bell. He wants to build it all again somewhere else."]]
const BOSSES := [
	["foreman", "The Foreman", "foreman_1", 3, "When his ball is stuck, shoot the chain.", "The Foreman built half of this district. He knows which walls may fall.", "The stuck ball sends out a ring. Dash through it."],
	["colossus", "Iron Colossus", "colossus_1", 3, "Break the four plates, then hit the core.", "Flint's welds, every ninth one bad. It walked for years and never lost a passenger.", "The beam comes back."],
	["brood", "Brood Mother", "brood_1", 3, "Burst her eggs right beside her.", "She sings to the eggs in the pauses. That is why there are pauses.", "She leaps twice in a row."],
	["king", "The Rat King", "king_1", 3, "Beat his guards, stay off the holes, and hit him when he is worn out.", "Twelve years with one hand on the door. He asked us what the weather is like.", "The rings come in pairs."],
	["conductor", "The Conductor", "conductor_1", 3, "Step off the beat. Hit him when he bows.", "He kept one train moving for twelve years, because nobody told him he could stop.", "A second express comes the other way."],
	["piper", "The Piper", "piper_1", 3, "Hit him while he plays. The tune breaks and he is open.", "He taught music at the lower school. The night the Rift came he played, and everyone found the way out in the dark.", "The ring has no gap. Dash through it."],
	["diver", "The Harbour Master", "diver_1", 3, "Break his air pump, then hit him while the helmet is open.", "Two families live behind the lower gate. He has kept it dry every night since the Rift, alone, by hand.", "The flood comes twice."],
	["lamps", "The Lamplighters", "lamps_1", 3, "Hurt the one without the flame. Stand in its way to put it out.", "Brother and sister. Every evening they lit 212 lamps down there, so that everyone found their own door.", "They turn around and run again."]]
const SIDES := {"rats": "Rats", "elites": "Elites", "bosses": "Bosses", "sets": "Armour", "ranks": "Ranks"}
const PAY := {"rats": 150, "elites": 200, "bosses": 300, "sets": 250}
static var side := "rats"
static var at := 0
# ---------------------------------------------------------------- counting
static func count(g, r: Actor) -> void:
	var ks: Array = [r.kind] + r.traits
	if Twist.special(r): ks = [r.st.ev]
	if r is Boss and r.wise: ks.append(r.kind + "+")
	for k in ks: g.seen[k] = g.seen.get(k, 0) + 1
static func close(g) -> void:      # the run is over: write it down
	for k in g.seen: Save.d.book[k] = Save.d.book.get(k, 0) + g.seen[k]
	g.seen.clear()
static func found(it: Dictionary) -> void:
	if it.is_empty(): return
	if not Save.d.found.has(it.set): Save.d.found[it.set] = []
	if it.slot not in Save.d.found[it.set]: Save.d.found[it.set].append(it.slot)
## older saves: what you own and which bosses you have beaten is known
static func catch_up(best: int) -> void:
	for it in Save.d.stash: found(it)
	for h in Save.d.eq: for s in Save.d.eq[h]: found(Save.d.eq[h][s])
	for c in 5: if Story.is_done(c, 5): var k: String = ["foreman", "brood", "colossus", "king", "conductor"][c]; Save.d.book[k] = maxi(1, Save.d.book.get(k, 0))
	for q in [["6-4", "piper"], ["6-6", "lamps"]]: if Save.d.done.has(q[0]): Save.d.book[q[1]] = maxi(1, Save.d.book.get(q[1], 0))
	if best >= Rank.WAVE: Save.d.rank = maxi(2, Save.d.rank)
# ---------------------------------------------------------------- pages
static func pages(s: String) -> Array: return {"rats": RATS, "elites": ELITES, "bosses": BOSSES}.get(s, Save.SETS.keys().map(func(k): return [k, Save.SETS[k].name, "", 4]) if s == "sets" else Rank.LIST.map(func(q): return ["", q[0], "", 1]))
static func have(s: String, i: int) -> int:
	if s == "ranks": return 1 if i < Rank.top() else 0
	var k: String = pages(s)[i][0]; return Save.d.found.get(k, []).size() if s == "sets" else Save.d.book.get(k, 0)
static func whole(s: String, i: int) -> bool: return have(s, i) >= pages(s)[i][3]
static func paid(s: String, i: int) -> bool: return s == "ranks" or pages(s)[i][0] in Save.d.paid
static func due(s: String) -> bool: return range(pages(s).size()).any(func(i): return whole(s, i) and not paid(s, i))
static func any_due() -> bool: return PAY.keys().any(due)
static func tally() -> Vector2i:
	var n := Vector2i.ZERO
	for s in PAY: for i in pages(s).size(): n.y += 1; n.x += 1 if whole(s, i) else 0
	return n
static func claim(g) -> void:
	if side == "ranks" or not whole(side, at) or paid(side, at): return
	Save.d.paid.append(pages(side)[at][0]); Save.gain({"scrap": PAY[side]}); g.play("win", -6); g.save()
static func set_side(s: String) -> void: side = s; at = Rank.now() - 1 if s == "ranks" else 0
static func choose(i: int) -> void: at = i
static func climb(g) -> void: Rank.choose(g, at + 1); Watch.set_side(""); Station.set_tab("watch")
# ---------------------------------------------------------------- the screen
static func pic(h, n: String, r: Rect2, col := Color.WHITE) -> void:      # a sprite, fitted into r
	var m: Array = Art.man[n]; var z := Vector2(m[2], m[3]) / Art.Z; var k := minf(minf(r.size.x / z.x, r.size.y / z.y), 1.5); h.draw_texture_rect_region(Art.sheet(m, Art.sprites), Rect2(r.get_center() - z * k / 2, z * k), Rect2(m[0], m[1], m[2], m[3]), col)
static func face(h, s: String, i: int, r: Rect2, big := false) -> void:
	var p: Array = pages(s)[i]; var known := have(s, i) > 0; var col := Color.WHITE if known else Color(0.02, 0.03, 0.035, 0.9)
	match s:
		"ranks": Rank.badge(h, r.get_center(), i + 1, 2.2 if big else 1.25, Kit.AMB if known else Color("5d696c"))
		"sets":
			if not big: Art.part(h, "gear_%s_body" % p[0], r.get_center(), minf(r.size.x, r.size.y) / 66.0, Color.WHITE if known else Color(0.3, 0.33, 0.35), true); return
			var n := 0
			for k in Save.SLOTS: Art.part(h, "gear_%s_%s" % [p[0], k], r.position + r.size * Vector2(0.27 + 0.46 * (n % 2), 0.27 + 0.46 * (n / 2)), minf(r.size.x, r.size.y) / 142.0, Color.WHITE if k in Save.d.found.get(p[0], []) else Color(0.22, 0.25, 0.27), true); n += 1
		_:
			pic(h, p[2], r.grow(-6), col)
			if s == "elites" and known and i < 4: Twist.badge(h, r.position + Vector2(14, 14) * (1.4 if big else 1.0), p[0], 1.4 if big else 1.0)
			if not known: h.label(h, r.get_center() + Vector2(0, 9), "?", 30 if big else 24, Kit.DIM, 1, false, h.stencil)
static func draw(h, o: Vector2, tall: float) -> void:
	var a := o + Vector2(12, 55); var n := 0; var ps := pages(side); at = clampi(at, 0, ps.size() - 1); Kit.plate(h, Rect2(a, Vector2(404, tall)))
	for s in SIDES:
		var r := Rect2(a + Vector2(14 + n * 75.5, 12), Vector2(72, 34)); Kit.act(h, r, "side" + s, SIDES[s], set_side.bind(s), "on" if side == s else "steel", 14, true, 1); n += 1
		if PAY.has(s) and due(s): Kit.dot(h, Vector2(r.end.x - 6, r.position.y + 6))
	var rows := 3 if ps.size() > 12 else 2; var cols := ceili(ps.size() / float(rows)); var w := (372.0 - (cols - 1) * 6) / cols; var t := (tall - 58 - 38 - (rows - 1) * 6) / rows
	for i in ps.size():
		var r := Rect2(a + Vector2(16 + (i % cols) * (w + 6), 56 + (i / cols) * (t + 6)), Vector2(w, t)); var known := have(side, i) > 0
		if i == at: Kit.chosen(h, r)
		else: Kit.well(h, r)
		face(h, side, i, Rect2(r.position + Vector2(4, 5), Vector2(w - 8, t - 36))); h.hits.append([r, "page%d" % i, choose.bind(i)])
		var s: String = ps[i][1] if known or side in ["sets", "ranks"] else "Not met"; h.label(h, Vector2(r.get_center().x, r.end.y - 16), s, 13 if Kit.wide(h, s, 13, h.semi) < w - 4 else 11, Kit.BONE if known else Kit.DIM, 1, false, h.semi)
		if side != "ranks": h.bar(Vector2(r.position.x + 9, r.end.y - 9), w - 18, 3, minf(1, have(side, i) / float(ps[i][3])), Kit.RIFT)
		if whole(side, i) and side != "ranks":
			if paid(side, i): Kit.tick(h, Vector2(r.end.x - 11, r.position.y + 11), 6)
			else: Kit.dot(h, Vector2(r.end.x - 11, r.position.y + 11))
		elif side == "ranks" and i == Rank.now() - 1: Kit.tick(h, Vector2(r.end.x - 11, r.position.y + 11), 6, Kit.AMB)
	var all := tally(); h.label(h, a + Vector2(18, tall - 18), "Field book: %d of %d pages full" % [all.x, all.y], 13, Kit.SOFT, 0, false, h.semi); h.bar(a + Vector2(226, tall - 26), 158, 5, all.x / float(all.y), Kit.AMB)
	detail(h, o + Vector2(424, 55), tall)
static func detail(h, b: Vector2, tall: float) -> void:
	var g = h.g; var p: Array = pages(side)[at]; var n := have(side, at); var known := n > 0 or side in ["sets", "ranks"]; Kit.plate(h, Rect2(b, Vector2(408, tall))); var v := Rect2(b + Vector2(16, 16), Vector2(132, 112)); Kit.well(h, v); face(h, side, at, v, true); var x := b + Vector2(162, 0)
	h.label(h, x + Vector2(0, 40), p[1] if known else "Not met yet", 21, Kit.BONE, 0, false, h.stencil); var l := 18.0
	if side == "ranks":
		var open: bool = at < Rank.top(); h.label(h, x + Vector2(0, 60), "Rank %d of %d" % [at + 1, Rank.LIST.size()], 14, Kit.AMB); h.para(x + Vector2(0, 80), Rank.reward(at + 1), 14, 230, Kit.SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
		Kit.head(h, b + Vector2(l, 156), "Its rule"); h.para(b + Vector2(l, 176), Rank.LIST[at][1], 15, 372, Kit.BONE, HORIZONTAL_ALIGNMENT_LEFT, 2); h.para(b + Vector2(l, 204), "The rules of all lower ranks count as well." if at else "Every rank above adds one more rule.", 14, 372, Kit.SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
		Kit.big(h, b + Vector2(76, tall - 70), 256, "climb", "Stand watch here" if open else "Locked", climb.bind(g), open); if not open: h.label(h, b + Vector2(204, tall - 82), "Clear wave %d on rank %d to open it" % [Rank.WAVE, at], 14, Kit.AMB, 1)
		return
	h.label(h, x + Vector2(0, 60), "%d of 4 pieces found" % n if side == "sets" else "%d beaten" % n, 14, Kit.AMB if known else Kit.DIM); h.bar(x + Vector2(0, 70), 226, 6, minf(1, n / float(p[3])), Kit.RIFT)
	h.label(h, x + Vector2(0, 94), "The page is full" if whole(side, at) else "Full page: all four pieces" if side == "sets" else "Full page: %d beaten" % p[3], 13, Kit.SOFT, 0, false, h.semi)
	if side == "sets":
		var q: Dictionary = Save.SETS[p[0]]; Kit.head(h, b + Vector2(l, 156), "Two pieces"); h.para(b + Vector2(l, 175), q.two, 14, 372, Kit.BONE, HORIZONTAL_ALIGNMENT_LEFT, 1); Kit.head(h, b + Vector2(l, 204), "Four pieces"); h.para(b + Vector2(l, 223), q.four, 14, 372, Kit.BONE, HORIZONTAL_ALIGNMENT_LEFT, 1)
	else:
		Kit.head(h, b + Vector2(l, 152), "How to beat it"); h.para(b + Vector2(l, 170), p[4] if known else "Meet it first.", 14, 372, Kit.BONE if known else Kit.DIM, HORIZONTAL_ALIGNMENT_LEFT, 1); var y := 188.0
		if side == "bosses": h.label(h, b + Vector2(l, y), "Second visit: " + (p[6] if Save.d.book.get(p[0] + "+", 0) else "it will know something new."), 14, Kit.RIFT if Save.d.book.get(p[0] + "+", 0) else Kit.DIM, 0, false, h.semi); y += 6
		Kit.head(h, b + Vector2(l, y + 18), "Field note"); h.para(b + Vector2(l, y + 36), p[5] if whole(side, at) else "Fill the page to read it.", 14, 372, Kit.BONE if whole(side, at) else Kit.DIM, HORIZONTAL_ALIGNMENT_LEFT, 2)
	if whole(side, at) and not paid(side, at): Kit.big(h, b + Vector2(76, tall - 70), 256, "claim", "Take %d scrap" % PAY[side], claim.bind(g))
	else:
		var r := Rect2(b + Vector2(16, tall - 60), Vector2(376, 38)); Kit.well(h, r); if paid(side, at): Kit.tick(h, r.position + Vector2(20, 19), 7)
		h.label(h, r.position + Vector2(38 if paid(side, at) else 14, 24), "Reward taken" if paid(side, at) else "Reward for a full page", 14, Kit.SOFT, 0, false, h.semi); if not paid(side, at): Kit.mat(h, r.position + Vector2(310, 24), "scrap", str(PAY[side]), Kit.AMB)
