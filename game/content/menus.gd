class_name Menus
## Title, pause, the break between waves and the end of an endless run. Draws through hud.gd (h) and kit.gd.
const BONE := Kit.BONE
const SOFT := Kit.SOFT
const RIFT := Kit.RIFT
const AMB := Kit.AMB
const INK := Kit.INK
static func title(h) -> void:
	if Backup.on: Backup.draw(h); return
	if Meet.on: Meet.draw(h); return
	var g = h.g; Kit.backdrop(h, 0.5); var x: float = h.size.x / 2; var o := Kit.origin(h); var t := o.y + Kit.room(h) * 0.4; var n := Story.next_up(); var all := Story.is_done(Story.CH.size() - 1, 5)
	h.label(h, Vector2(x, t + 62), "Ninth Squad", 56, BONE, 1, true, h.stencil); h.label(h, Vector2(x, t + 85), "Armed cats, a drowned city, and something below it.", 16, SOFT, 1, true, h.semi); Kit.slide(h, "title")
	# story, the larger card
	var a := Vector2(x - 388, t + 98); Kit.plate(h, Rect2(a, Vector2(312, 258))); var v := Rect2(a + Vector2(14, 14), Vector2(284, 104)); h.draw_texture_rect_region(Station.street(n[0]), v, Rect2(300, 500, 2300, 842), Color(0.62, 0.67, 0.69)); Wear.portrait(h, Save.pair(false)[0], v.get_center() + Vector2(-70, 0), 0.6)
	var done := 0
	for m in 6: if Story.is_done(n[0], m): done += 1
	h.label(h, Vector2(v.end.x - 12, v.position.y + 34), "Chapter %d" % (n[0] + 1), 14, AMB, 2, true); h.label(h, Vector2(v.end.x - 12, v.position.y + 58), Story.CH[n[0]].title, 20, BONE, 2, true, h.stencil); h.label(h, Vector2(v.end.x - 12, v.position.y + 80), "%d of 6 done" % done, 14, SOFT, 2, true, h.semi); h.draw_rect(v, Color("070b0c"), false, 2)
	h.label(h, a + Vector2(18, 144), "Story", 23, BONE, 0, false, h.stencil); h.para(a + Vector2(18, 163), ("All chapters are finished. There are side jobs left to do." if Jobs.LIST.keys().any(func(k): return Jobs.count(k) < 3) else "Everything is finished. Hard missions are open.") if all else "Next: %s. %s" % [Story.CH[n[0]].missions[n[1]].name, Story.CH[n[0]].missions[n[1]].goal], 14, 280, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
	Kit.big(h, a + Vector2(18, 192), 276, "story", "Continue" if Save.d.done else "Begin", Drill.begin.bind(g) if Drill.first() else h.go.bind("story"))
	# the Long Watch
	var b := Vector2(x - 64, t + 98); Kit.plate(h, Rect2(b, Vector2(240, 258))); var w := Rect2(b + Vector2(14, 14), Vector2(212, 104)); Kit.well(h, w); var team := Save.pair(true); Wear.portrait(h, team[mini(1, team.size() - 1)], w.get_center(), 0.6)
	h.label(h, b + Vector2(18, 144), "The Long Watch", 21, BONE, 0, false, h.stencil); h.para(b + Vector2(18, 163), "Endless waves with a boss every five." + (" Your run is saved." if Save.d.run else " Best run: %d waves." % g.best if g.best else ""), 14, 206, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2); Kit.act(h, Rect2(b + Vector2(18, 197), Vector2(204, 44)), "watch", "Stand watch", h.go.bind("watch"), "steel", 18); Meet.card(h, Vector2(x + 188, t + 98))
	h.draw_set_transform(Vector2.ZERO); var tip := "Left thumb moves. Hold the gun to fire, drag it to aim. Tap the trap to set it, drag to throw." if h.touch else "WASD to move, mouse to shoot, Space to dash, E sets a trap, right mouse button throws it, F spell, Q ultimate."
	h.draw_rect(Rect2(h.full().position.x, h.size.y - 24, h.full().size.x, 24), Color(INK, 0.92)); h.label(h, Vector2(x, h.size.y - 7), tip, 13, SOFT, 1, true, h.semi)
	Switches.row(h, Vector2(12, 12), Vector2(38, 34), 6); Kit.act(h, Rect2(h.size.x - 98, 12, 86, 34), "drill", "Practice", Drill.begin.bind(g), "steel", 14, true, 6); Backup.button(h)
# ---------------------------------------------------------------- pause
static func pause(h) -> void:
	var g = h.g; h.hits.clear(); Kit.backdrop(h, 0.62); var x: float = h.size.x / 2; var y: float = h.size.y / 2; var a := Vector2(x - 300, y - 158); Kit.plate(h, Rect2(a, Vector2(600, 316))); h.label(h, a + Vector2(24, 44), "Paused", 30, BONE, 0, false, h.stencil)
	Kit.big(h, a + Vector2(20, 64), 220, "resume", "Keep fighting", Team.resume.bind(g)); Switches.row(h, a + Vector2(21, 130), Vector2(44, 36), 14, "p_")
	var ask: bool = h.ask > 0; Kit.act(h, Rect2(a + Vector2(20, 186), Vector2(220, 44)), "quit", ("Yes, leave" if ask else "Leave practice" if Drill.on() else "Leave the mission") if Story.now else "Yes, end it" if ask else "End the run", h.sure, "line" if ask else "steel", 17)
	h.para(a + Vector2(24, 254), ("You can do this again from the title." if Drill.on() else "You keep half of what you found." if Story.now else "This ends it for everybody. Half of what came after the last boss is lost." if Team.on and Link.role != "guest" else "A bot takes your cat. You keep what you found." if Team.on else "Everything you found comes home." if not Watch.stakes(g) else "Half of what you found since the last boss is lost.") if ask else "", 15, 214, Kit.DOWN if Story.now or Watch.stakes(g) and not Team.on else AMB, HORIZONTAL_ALIGNMENT_LEFT, 2)
	if not ask and g.me: var u: Dictionary = Arsenal.GUNS[g.me.gun]; Kit.well(h, Rect2(a + Vector2(20, 244), Vector2(220, 48))); Art.part(h, u.icon, a + Vector2(47, 268), 0.56, Color.WHITE, true); h.label(h, a + Vector2(76, 265), u.name, 15); h.label(h, a + Vector2(76, 281), Finds.title(g.me.gun_mark) if g.me.gun_mark else "%s's own gun" % Save.HEROES[u.own].name if u.has("own") else "%s's gun" % Save.HEROES[g.me.kind].name, 13, Save.RAR[g.me.gun_mark.rar][1] if g.me.gun_mark else AMB if u.has("own") else SOFT, 0, false, h.semi)
	var b := a + Vector2(258, 18); Kit.well(h, Rect2(b, Vector2(324, 56))); h.label(h, b + Vector2(12, 22), Story.now.name if Story.now else "Wave %d%s" % [g.wave, ", " + Watch.RULES[g.street.rule][0].to_lower() if g.street.rule else ""], 16, AMB); h.label(h, b + Vector2(12, 42), Story.now.goal if Story.now else "%d rats beaten in %d:%02d" % [g.kills, int(g.run_time) / 60, int(g.run_time) % 60], 13, SOFT, 0, false, h.semi)
	Kit.head(h, b + Vector2(2, 84), "Instincts", "%d of %d places" % [g.owned.size(), Habits.PLACES] if g.owned else "one after every wave"); var i := 0; Kit.well(h, Rect2(b + Vector2(0, 94), Vector2(324, 86))); var own: Array = g.owned.keys()
	if own.is_empty(): h.label(h, b + Vector2(162, 141), "None yet", 14, Kit.DIM, 1, false, h.semi)
	elif own.size() <= 6:
		for k in own: var p := b + Vector2(10 + (i % 2) * 158, 106 + (i / 2) * 26); Art.part(h, h.PICS.get(k, "collar_ninth"), p + Vector2(8, 6), 0.34, Color.WHITE, true); h.label(h, p + Vector2(24, 11), k + (" %d" % g.owned[k] if g.owned[k] > 1 else ""), 14); i += 1
	else: for k in own: Art.part(h, h.PICS.get(k, "collar_ninth"), b + Vector2(20 + (i % 10) * 31.5, 112 + (i / 10) * 25), 0.36, Color.WHITE, true); i += 1
	Kit.head(h, b + Vector2(2, 206), "Found so far", "%d of %d places in the backpack" % [g.bag.size(), maxi(2, Save.d.bag)]); Kit.purse(h, b + Vector2(0, 216), g.pouch)
	for n in mini(8, g.bag.size()): Kit.cell(h, Rect2(b + Vector2(n * 41, 254), Vector2(26, 26)), g.bag[n])
# ---------------------------------------------------------------- the break between waves
static func shop(h) -> void:
	var g = h.g; Kit.backdrop(h, 0.72); var o := Kit.origin(h); var more := Kit.room(h); Kit.band(h, o.y); var s := "Wave %d cleared" % (Story.part if Story.now else g.wave); h.label(h, o + Vector2(16, 31), s, 23, BONE, 0, false, h.stencil); var nx := 30 + Kit.wide(h, s, 23, h.stencil); var w: int = g.wave + 1
	h.label(h, o + Vector2(nx, 30), "Next: %s" % Watch.NAMES[Story.now.boss] if Story.now and Story.now.has("boss") and Story.part + 1 >= Story.now.get("parts", 1) else "Next: wave %d of %d" % [Story.part + 1, Story.now.get("parts", 1)] if Story.now else "Next: %s" % Watch.boss_name(g, w) if Watch.is_boss(g, w) and g.wave % 5 else (g.prize + ". Next: a street" if g.prize and g.wave == Rank.WAVE else "Next: choose a street") if g.wave % 5 == 0 else "Next: wave %d%s" % [w, ", one more before the boss" if w % 5 == 4 else ""], 14, SOFT, 0, false, h.semi); Kit.purse(h, o + Vector2(566, 6), g.pouch); Kit.slide(h, "shop%d" % g.wave)
	Kit.head(h, o + Vector2(16, 70), ("Raise one Instinct" if Habits.full(g) else "Pick one Instinct") if g.offer else "Every Instinct is at its highest", "%d of %d places taken" % [g.owned.size(), Habits.PLACES] if g.offer else ""); var ch := 202 + more
	for i in g.offer.size():
		var n: String = g.offer[i]; var d: Array = g.perks[n]; var on: bool = g.picked == n; var r := Rect2(o + Vector2(12 + i * 186, 80), Vector2(178, ch)); var c: Color = h.FAM[d[0]][1]; var own := 0; var mid := r.position.x + 89
		for q in g.owned: if g.perks[q][0] == d[0]: own += 1
		Kit.plate(h, r, "card_on" if on else "card", 20); Kit.box(h, Rect2(r.position + Vector2(12, 12), Vector2(154, 72 + more * 0.5)), Color(c, 0.3), Color(c, 0.07), Color("070b0c")); Art.part(h, h.PICS.get(n, h.FAM[d[0]][0]), r.position + Vector2(89, 48 + more * 0.25), 1.02, Color.WHITE, true)
		var y := r.position.y + more * 0.5; h.label(h, Vector2(mid, y + 106), n, 19, BONE, 1); h.para(Vector2(r.position.x + 12, y + 125), Habits.text(g, n), 14, 154, BONE if on else SOFT, HORIZONTAL_ALIGNMENT_CENTER, 3); y = r.end.y - 34
		Kit.rule(h, Vector2(r.position.x + 14, y), 150); Art.part(h, h.FAM[d[0]][0], Vector2(r.position.x + 24, y + 13), 0.27, Color.WHITE, true); h.label(h, Vector2(r.position.x + 36, y + 18), d[0], 14, c); h.label(h, Vector2(r.end.x - 16, y + 18), "Level %d" % (Habits.level(g, n) + 1) if Habits.on(g, n) else "Has a price" if Habits.DEALS.has(n) else "You have %d" % own if own else "Your first", 13, AMB if Habits.on(g, n) else Kit.DOWN if Habits.DEALS.has(n) else SOFT, 2, false, h.semi)
		if on: Kit.frame(h, Rect2(r.position + Vector2(1, 1), r.size - Vector2(2, 6)), AMB, 3, 14); Kit.tick(h, Vector2(r.end.x - 18, r.position.y + 19), 11, AMB)
		h.hits.append([r, "pick%d" % i, h.pick.bind(i)])
	# upgrades, optional
	var a := o + Vector2(576, 56); Kit.plate(h, Rect2(a, Vector2(256, 228 + more))); Kit.head(h, a + Vector2(16, 27), "Workshop", "optional"); var st := 62 + more / 3
	for i in 3:
		var k: String = ["gun", "vest", "trap"][i]; var r := Rect2(a + Vector2(12, 36 + i * st), Vector2(232, st - 5)); var c: Dictionary = g.cost(k); var ok: bool = g.can_buy(k); var p := Vector2(r.position.x, r.get_center().y - 28); Kit.well(h, r)
		Art.part(h, [Arsenal.GUNS[g.me.gun].icon, "armor_bulwark_body", Arsenal.TRAPS[g.trap_kind].icon][i], p + Vector2(26, 28), 0.62, Color.WHITE, true); var nm: String = ["Guns", "Vests", "Traps"][i]; h.label(h, p + Vector2(52, 18), nm, 15); h.label(h, p + Vector2(59 + Kit.wide(h, nm, 15), 18), "level %d to %d" % [g.up[k] + 1, g.up[k] + 2], 13, SOFT, 0, false, h.semi)
		h.label(h, p + Vector2(52, 33), ["+20% damage", "+20 health", "+25% damage"][i], 14, Kit.UP, 0, false, h.semi); var cx := 58.0
		for m in ["scrap", "leather", "powder", "plate"]: if c.has(m): cx += Kit.mat(h, p + Vector2(cx, 50), m, str(c[m]), BONE if g.pouch[m] >= c[m] else Kit.DOWN) + 14
		if ok: Kit.act(h, Rect2(p + Vector2(162, 8), Vector2(63, 40)), "buy" + k, "Raise", g.buy.bind(k), "green", 16)
		else: h.label(h, p + Vector2(193, 24), "Need", 13, SOFT, 1, false, h.semi); Station.price(h, p + Vector2(193, 42), c, g.pouch, 13)
	# what lay in the crate
	crate(h, Rect2(o + Vector2(12, 290 + more), Vector2(546, 90)))
	h.label(h, o + Vector2(822, 305 + more), g.picked + " picked" if g.picked else "Pick an Instinct first" if g.offer else "", 14, AMB, 2, true); if not Story.now: Kit.act(h, Rect2(o + Vector2(576, 318 + more), Vector2(84, 44)), "stop", "Pause run", Watch.stop.bind(g), "steel", 14)
	Kit.big(h, o + Vector2(576 if Story.now else 668, 315 + more), 256 if Story.now else 164, "next", "Next wave" if Story.now or g.wave % 5 else "Next street", h.next, g.picked != "" or g.offer.is_empty(), "b_red", 22); h.draw_set_transform(Vector2.ZERO)
## the one thing in the crate: what it is, how good it is, and what changes if you take it
static func crate(h, e: Rect2) -> void:
	var g = h.g; var l := ["gun", "trap", "core", "spell", "kit"].filter(func(q): return g.crate.has(q)); Kit.plate(h, e); var k: String = l[0] if l else ""
	Kit.head(h, e.position + Vector2(16, 24), "Found in the crate", "nothing new" if k == "" else "for the whole squad" if k == "kit" else "swap or leave"); if k == "": return
	var id: String = g.crate[k]; var m: Dictionary = g.crate.get("mark", {}); var r := Rect2(e.position + Vector2(12, 32), Vector2(522, 45)); var p := r.position + Vector2(0, Kit.act(h, r, k, "", g.take.bind(k), "steel", 15, true, 2)); var u := thing(k, id)
	var gear := k in ["gun", "trap"]; var was: String = {"gun": g.me.gun, "trap": g.trap_kind, "core": g.core, "spell": g.spell}.get(k, ""); var rar: int = m.get("rar", 0) if gear else Finds.KITS[id][2] if k == "kit" else 0; var col: Color = Save.RAR[rar][1] if rar else BONE
	if rar: h.draw_rect(Rect2(p + Vector2(5, 6), Vector2(3, 33)), col)
	Art.part(h, u[1], p + Vector2(32, 22), 0.5, Color.WHITE, true); h.label(h, p + Vector2(60, 19), u[0], 16, col); var more := Finds.title(m) if gear and m else ""
	if more: h.label(h, p + Vector2(68 + Kit.wide(h, u[0], 16), 19), more, 13, SOFT, 0, false, h.semi)
	var s: String = Finds.extras(m) if gear and m.get("ex") else u[2]; h.label(h, p + Vector2(60, 36), s, 13, BONE if gear and m.get("ex") else SOFT, 0, false, h.semi)
	h.label(h, p + Vector2(512, 19), "Use" if k == "kit" else "New" if was == "" else "A better one" if was == id else "Replaces " + thing(k, was)[0], 14, RIFT, 2); if not gear or m.is_empty(): return
	var x := 512.0; var a := Finds.change(g, g.me, k, id, m); a.reverse()
	for i in a.size(): var w: String = a[i][0]; h.label(h, p + Vector2(x, 36), w, 13, Kit.UP if a[i][1] else Kit.DOWN, 2, false, h.semi); x -= Kit.wide(h, w, 13, h.semi) + 12
static func thing(k: String, id: String) -> Array:
	if k == "gun": return [Arsenal.GUNS[id].name, Arsenal.GUNS[id].icon, Arsenal.GUNS[id].text]
	if k == "trap": return [Arsenal.TRAPS[id].name, Arsenal.TRAPS[id].icon, Arsenal.TRAPS[id].text]
	if k == "kit": return [Finds.KITS[id][0], "gadget_medkit", "Everybody gets %d%% of their health back." % roundi(Finds.KITS[id][1] * 100)]
	return [id.capitalize() + (" core" if k == "core" else " spell"), "el_" + id, Station.TELL[k][id]]
# ---------------------------------------------------------------- the end of an endless run
static func run_over(h) -> void:
	var g = h.g; var win: bool = g.state == "won"; Kit.backdrop(h, 0.74); var o := Kit.origin(h); var more := Kit.room(h); Kit.band(h, o.y); var tall := 252 + more; var cleared: int = g.wave if win or g.full else g.wave - 1
	h.label(h, o + Vector2(16, 31), "The Foreman is down" if win else "The order is done" if g.full else "The watch is over" if g.left else "The squad has fallen", 23, BONE, 0, false, h.stencil); h.label(h, o + Vector2(828, 30), "The station is safe for tonight" if win else Watch.title(g) + (", " + g.prize[0].to_lower() + g.prize.substr(1) if g.prize else ", half of the finds since the last boss is lost" if Watch.cut else ", everything you found comes home"), 14, AMB if g.prize else SOFT, 2, false, h.semi); Kit.slide(h, "over")
	var a := o + Vector2(12, 58); Kit.plate(h, Rect2(a, Vector2(404, tall))); Kit.head(h, a + Vector2(18, 28), "This run"); Kit.well(h, Rect2(a + Vector2(16, 38), Vector2(150, 108))); var top: bool = g.mode == "" and cleared > g.best_was
	h.label(h, a + Vector2(91, 55), "Cleared wave" if win or g.full else "Stopped in wave" if g.left else "Fallen in wave", 13, SOFT, 1, false, h.semi); h.label(h, a + Vector2(91, 102), str(g.wave), 50, BONE, 1, false, h.stencil); var r := Rect2(a + Vector2(24, 114), Vector2(134, 25))
	if top: Kit.box(h, r, Color("6b4a12"), Color("4a340f"), AMB, 1.3, 5)
	h.label(h, r.get_center() + Vector2(0, 5), "New best" if top and win else "%d cleared, new best" % cleared if top else "%d cleared, best %d" % [cleared, g.best if g.mode == "" else Watch.best(g.mode)], 13, Color("ffd98a") if top else SOFT, 1)
	for i in mini(2, g.cats.size()): 
		var k: String = g.cats[i].kind; var c := a + Vector2(222 + i * 114, 0); var up: bool = Station.xp.has(k) and Station.rose(k) and fmod(Kit.age(), 1.6) < 1.0; Wear.portrait(h, k, c + Vector2(0, 80), 0.5)
		if Station.xp.has(k): h.label(h, c + Vector2(0, 146), "Level %d" % Save.level(k) if up else "+%d experience" % Station.xp[k], 13, AMB if up else RIFT, 1, false, h.semi)
	Kit.stats(h, Rect2(a + Vector2(16, 154), Vector2(372, 41)), [[str(g.kills), "Rats beaten"], [str(g.trap_kills), "By traps"], ["%d:%02d" % [int(g.run_time) / 60, int(g.run_time) % 60], "Time"], [str(cleared / 5), "Bosses beaten"]])
	h.label(h, a + Vector2(18, tall - 38), "Harder waves come next, with a boss every five." if win else "All ten waves. A new order waits tomorrow." if g.full else "Stopped by %s" % Watch.boss_name(g, g.wave) if Watch.is_boss(g, g.wave) and not g.left else "Next boss: %s in wave %d" % [Watch.boss_name(g, g.wave), ceili(g.wave / 5.0) * 5], 13, SOFT, 0, false, h.semi); Kit.track(h, a + Vector2(18, tall - 20), 368, g.wave, not win)
	Station.loot(h, o + Vector2(424, 58), 408, tall, true)
	if win: Kit.act(h, Rect2(o + Vector2(12, 326 + more), Vector2(150, 46)), "home", "Go home", h.leave, "steel", 17); Kit.big(h, o + Vector2(576, 323 + more), 256, "stay", "Keep going", g.open_break)
	else: Station.ends(h, o, more, "To the station", "Try again", h.leave, h.start.bind(g.hero))
	h.draw_set_transform(Vector2.ZERO)
