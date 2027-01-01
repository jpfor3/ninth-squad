extends SceneTree
# walks through every menu state and presses every button that is safe to press
var n := 0; var m; var jobs: Array = []; var seen := {}; var drawn := 0; var bad := []
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n == 4: Save.mute = true; m.hud.draw.connect(func(): drawn += 1); plan()
	if n > 4:
		check()
		if jobs.is_empty(): print("states ", n - 5, " drawn ", drawn, " buttons seen ", seen.size(), " outside or overlapping: ", bad); return true
		jobs.pop_front().call(); m.hud.queue_redraw()
	return false
func check() -> void:
	var h = m.hud; if h.size.x < 500: return
	var f: Rect2 = h.full().grow(8)
	for q in h.hits: seen[q[1]] = true; if not f.encloses(q[0]) and q[1] not in ["line"]: bad.append([m.state, q[1], q[0]])
	if m.state != "home" or Station.tab not in ["story", "squad"] or not (JobPage.on or Station.list in ["gun", "habit"]): return
	for i in h.hits.size(): for j in i:      # two buttons must never share the same place
		var a: Rect2 = h.hits[i][0].grow(-4); var b: Rect2 = h.hits[j][0].grow(-4); if a.intersects(b): bad.append([h.hits[i][1], "over", h.hits[j][1]])
func want(what: String, ok: bool) -> void: if not ok: bad.append(what)
## lines a text needs at this size and width
func lines(s: String, z: int, w: float) -> int: return roundi(m.hud.semi.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w, z).y / m.hud.semi.get_height(z))
## the side jobs in every state: hidden, closed, open, partly done, finished, hard, with talk, mission, results and the way back
func side_jobs() -> void:
	jobs.append(func(): Story.pretend(0, 4); Station.enter(m); Station.set_tab("story"); want("switch too early", not JobPage.shown()))
	for q in [[0, 5], [1, 1], [1, 5], [2, 4], [4, 5], [5, 5]]:
		jobs.append(func(): Story.pretend(q[0], q[1]); Station.enter(m); Station.set_tab("story"); want("switch missing", JobPage.shown()); want("chapters first", not JobPage.on); Save.d.hard = q[0] == 4)
		jobs.append(func(): JobPage.show(m, true))
		for k in Jobs.LIST: for n in 4:
			jobs.append(func(): Save.d.own.erase(k); for i in 3: Save.d.done.erase(Jobs.id(k, i)); if i < n and Jobs.met(k): Save.d.done[Jobs.id(k, i)] = 1)
			jobs.append(func(): if n == 3 and Jobs.met(k): Save.d.own.append(k))
			jobs.append(func(): JobPage.on = true; JobPage.choose(m, k); want("still new " + k, not JobPage.fresh(k)))
			for i in 3: jobs.append(func(): JobPage.set_mission(i); Station.set_hard(i == 1))
			jobs.append(func(): if not Jobs.met(k): JobPage.to_needed(k); want("way to " + k, not JobPage.on and Story.id(Station.ch, Station.mi) == Jobs.LIST[k].needs))
			jobs.append(func(): if k in Save.d.heroes: Station.set_tab("squad"); Station.set_who(k); Station.list = "gun"; Station.page = 0)
			for g in 2: jobs.append(func(): Station.page = g)
			jobs.append(func(): want("own gun of " + k, (Arsenal.own_gun(k) in guns_of(k)) == (k in Save.d.own)); Station.set_tab("story"))
	for k in Jobs.LIST: for i in 3:
		var hard: bool = i == 1
		jobs.append(texts.bind(k, i))
		jobs.append(func(): Story.pretend(4, 5); Save.d.hard = true; for z in i: Save.d.done[Jobs.id(k, z)] = 1)
		jobs.append(func(): Station.enter(m); Station.set_tab("story"); JobPage.show(m, true); JobPage.choose(m, k); want("next mission of " + k, JobPage.mi == i); Station.set_hard(hard); Station.to_talk(m))
		for z in 9: jobs.append(func(): if m.state == "talk": Station.advance(m.hud, JobPage.mission()))
		jobs.append(func(): want("starts %s %d, %s" % [k, i, str(Story.now.get("id", ""))], m.state == "play" and Story.now.id == Jobs.id(k, i) and m.cats[0].kind == k and Story.hard == hard); m.paused = true)
		jobs.append(func(): m.paused = false; m.finish(false); m.state = "over")
		jobs.append(func(): Station.go_on(m, false); want("again", m.state == "play" and Story.now.id == Jobs.id(k, i)))
		jobs.append(func(): m.finish(true); m.state = "after" if Station.epilogue() else "won")
		for z in 9: jobs.append(func(): if m.state == "after": Station.after_next(m, Story.now))
		jobs.append(func(): m.state = "won"; m.hud.queue_redraw())
		jobs.append(func(): Station.go_on(m, true))
		jobs.append(func(): want("back to " + k, m.state == "home" and Station.tab == "story" and JobPage.on and JobPage.who == k and JobPage.mi == mini(2, i + 1)); if i == 2: want("earned " + k, k in Save.d.own and Jobs.count(k) == 3))
	jobs.append(func(): Save.d.own = ["rook"]; Save.d.guns = ["shotgun"]; Station.set_tab("squad"); Station.set_who("rook"))
	jobs.append(func(): want("gun chip closed", "chipgun" in m.hud.hits.map(func(q): return q[1])); Station.enter(m); want("chapters after leaving", not JobPage.on))
func guns_of(k: String) -> Array: return m.hud.hits.filter(func(q): return q[1].begins_with("take")).map(func(q): return q[1].trim_prefix("take")) + (Save.d.own.filter(func(o): return o == k and Station.page > 0).map(Arsenal.own_gun))
func texts(k: String, i: int) -> void:
	var j: Dictionary = Jobs.LIST[k]; var q: Dictionary = j.missions[i]; var u: Dictionary = Arsenal.GUNS[Arsenal.own_gun(k)]; var id := Jobs.id(k, i); var h = m.hud
	want("name too long " + id, Kit.wide(h, q.name, 17, h.stencil) < 226); want("goal too long " + id, lines(q.goal, 15, 224) <= 2 and lines(q.goal, 13, 306) <= 1)
	want("plot too long " + k, lines(j.plot, 14, 342) <= 5 and lines(j.after, 14, 342) <= 5 and lines(j.after, 15, 660) <= 2); want("gun text too long " + k, lines(u.text, 13, 166) <= 2 and Kit.wide(h, "%s's own. %s" % [Save.HEROES[k].name, u.text], 13, h.semi) < 294)
	for l in q.talk + q.get("last", []): want("line too long " + id + ": " + l[1], lines(l[1], 20, 424) <= 3)
func plan() -> void:
	jobs.append(func(): for c in Story.CH: want("plot too long " + c.title, lines(c.plot, 14, 342) <= 5 and lines(c.after, 14, 342) <= 5))
	jobs.append(func(): for c in Story.CH: for q in c.missions: for l in q.talk + q.get("last", []): want("line too long %s: %s" % [q.name, l[1]], lines(l[1], 20, 424) <= 3))
	for q in [[0, 0], [1, 3], [4, 5], [5, 5]]:
		jobs.append(func(): Story.pretend(q[0], q[1]); Station.enter(m); Save.d.hard = q[0] == 3)
		for t in ["story", "squad", "watch"] + (["stall"] if q[0] > 1 else []): jobs.append(func(): Station.set_tab(t))
		for c in 5: jobs.append(func(): Station.set_tab("story"); Station.choose(c))
		jobs.append(func(): Station.set_tab("squad"))
		for k in Save.HEROES: jobs.append(func(): Station.set_who(k))
		for lv in [1, 6, 9]: for k in Save.HEROES:
			jobs.append(skills.bind(k, lv))
			for i in 3: jobs.append(func(): if k in Save.d.heroes: Skill.take(m, k, i, i % 2))
		for k in Save.HEROES: jobs.append(func(): Station.set_who(k); if k in Save.d.heroes: Station.toggle("habit"); Orders.pick(m, k, 0, 2))
		for k in ["", "head", "body", "paws", "feet"]: jobs.append(func(): Station.set_who("rook"); Station.set_only(k))
		for i in 25: jobs.append(func(): Station.set_only(""); var a := Station.sorted(); if i < a.size(): Station.set_pick(a[i]))
		for i in 3: jobs.append(func(): if Station.pick: Station.act_wear(m, false))
		jobs.append(func(): if Station.pick and Save.can_pay(Save.price(Station.pick)): Station.act_raise(m))
		for i in 6: jobs.append(func(): Station.set_only(""); var a := Station.sorted(); if a: Station.set_pick(a[-1]); Station.act_scrap(m); Station.act_scrap(m))
		for l in ["gun", "trap", "core", "spell"] + (["collar"] if q[0] > 1 else []): jobs.append(func(): Station.set_who("rook"); if Save.d.els or l in ["gun", "trap"]: Station.toggle(l))
		if q[0] > 1:
			for l in ["gun", "trap", "collar"]:
				jobs.append(func(): Station.set_who("rook"); Station.list = ""; Station.toggle(l)); jobs.append(func(): Station.set_page(1)); jobs.append(func(): Station.set_page(0))
			for k in Gear.COLLARS: jobs.append(func(): if k in Save.d.collars: Station.set_who(Save.d.heroes.pick_random()); Station.list = "collar"; Station.equip(m, k))
		for i in 6: jobs.append(watch_one.bind(i))
		for full in [false, true]:
			jobs.append(func(): Station.set_tab("book"); if full: fill_book())
			for sd in Book.SIDES: for i in Book.pages(sd).size(): jobs.append(func(): Book.set_side(sd); Book.choose(i)); jobs.append(func(): Book.claim(m))
			for i in Rank.LIST.size(): jobs.append(func(): Station.set_tab("watch"); Watch.set_side(""); Rank.choose(m, i + 1))
	for q in [[2, 0], [4, 5]]:
		jobs.append(func(): Story.pretend(q[0], q[1]); Station.enter(m); Station.set_tab("stall"))
		for i in 3: jobs.append(func(): Stall.set_side("buy"); Stall.choose(i)); jobs.append(func(): Save.d.bank = {"scrap": 9999, "leather": 99, "powder": 99, "plate": 99}; Stall.at = i; Stall.buy(m))
		for i in 2: jobs.append(func(): Stall.buy_mat(m, i))
		jobs.append(func(): Save.d.bank = {"scrap": 0, "leather": 0, "powder": 0, "plate": 0}; Stall.roll()); jobs.append(func(): Stall.choose(1))
		jobs.append(func(): Save.d.bank.scrap = 9999; Stall.restock(m)); jobs.append(func(): Stall.choose(2)); jobs.append(func(): Stall.set_side("sell"))
		for i in 40: jobs.append(func(): Save.keep(Save.loot(6, i % 4))); jobs.append(func(): Stall.set_page(i % 4))
		for i in 6: jobs.append(func(): Stall.choose_piece(Save.d.stash[i * 5])); jobs.append(func(): Stall.sell(m)); jobs.append(func(): Stall.sell(m))
		for w in ["leather", "powder", "plate"]: jobs.append(func(): Stall.set_give(w)); jobs.append(func(): Stall.swap(m)); jobs.append(func(): Stall.sell_mat(m, w)); jobs.append(func(): Stall.set_want(w))
		jobs.append(func(): Stall.sell_junk(m)); jobs.append(func(): Stall.sell_junk(m)); jobs.append(func(): Save.d.stash.clear()); jobs.append(func(): Stall.set_side("buy"))
	for c in 5: for k in 6:
		jobs.append(func(): Story.pretend(c, k); Station.enter(m); Station.ch = c; Station.mi = k; Station.to_talk(m))
		jobs.append(func(): Story.begin(m, c, k))
		jobs.append(func(): m.finish(true); m.state = "won")
		if Story.CH[c].missions[k].has("last"): jobs.append(func(): Station.line = 0; m.state = "after")
		jobs.append(func(): m.banked = false; m.finish(false); m.state = "over")
	for mode in ["", "day", "week"]:
		for w in 4 if mode == "week" else 1:
			jobs.append(func(): Watch.shift = w * 7; Save.d.run = {}; Station.enter(m); Station.set_tab("watch"); Watch.set_side(mode)); jobs.append(func(): Watch.start(m.hud, mode)); jobs.append(func(): m.wave = 5; m.cleared = 5; m.open_break()); jobs.append(func(): m.hud.pick(0)); jobs.append(func(): m.hud.next())
			jobs.append(func(): Watch.stop(m)); jobs.append(func(): Watch.set_side("")); jobs.append(func(): Watch.set_side("day")); jobs.append(func(): Watch.set_side("week")); jobs.append(func(): Watch.set_side(mode); Watch.sure = true); jobs.append(func(): Watch.resume(m)); jobs.append(func(): Watch.take(m, Watch.cards(m)[1])); jobs.append(func(): m.paused = true)
			jobs.append(func(): m.paused = false; Station.enter(m); Station.set_tab("watch"); Watch.set_side(mode); Watch.sure = true; Watch.give_up(m)); jobs.append(func(): Station.enter(m); Station.set_tab("watch"))
			for i in 9: jobs.append(func(): m.mode = ""; m.wave = 5 * i + 5; m.run_seed = i * 77; m.street = {"map": 0, "rule": "", "gift": "", "boss": 0}; m.state = "street")
	jobs.append(func(): Story.leave(); m.mode = ""; m.start_run("rook"))
	for w in [1, 4, 5, 9, 14, 23, 38]:
		jobs.append(func(): m.wave = w; m.open_break())
		jobs.append(func(): m.hud.pick(1))
		jobs.append(func(): m.state = "over")
		jobs.append(func(): m.state = "won"; for i in 9: m.find(Save.loot(9, i % 4), Vector2.ZERO))
	for c in [0, 1, 6, 7, 27]: jobs.append(func(): m.state = "play"; m.paused = true; m.owned = {}; for k in m.perks.keys().slice(0, c): m.owned[k] = 1)
	jobs.append(func(): m.offer = []; m.crate = {}; m.state = "break")
	side_jobs(); rooms()

## the station page: every room at every level, poor and rich, and the kitchen before a mission
func rooms() -> void:
	for q in [[0, 0], [1, 3], [2, 4], [4, 5], [5, 5]]: for lv in 4:
		jobs.append(func(): Story.pretend(q[0], q[1]); Rooms.pretend(lv); Station.enter(m); Station.set_tab("rooms"); Rooms.at = "shop"; if lv % 2: Save.d.bank = {"scrap": 0, "leather": 0, "powder": 0, "plate": 0})
		for k in Rooms.LIST: jobs.append(func(): Rooms.choose(k); want("rooms tab", Station.tab == "rooms")); jobs.append(func(): want("picture missing " + k, Art.uim.has("room_%s_%d" % [k, lv])); overlap()); jobs.append(func(): Rooms.build(m, k))
		jobs.append(func(): Rooms.choose("kitchen"); Rooms.toggle())
		for d in Rooms.DISHES: jobs.append(func(): overlap(); if d in Rooms.dishes(): Rooms.eat(m, d))
		jobs.append(func(): Rooms.menu = false; Station.ch = q[0]; Station.mi = q[1]; JobPage.on = false; Station.to_talk(m); Station.line = Station.chosen().talk.size() - 1); jobs.append(func(): overlap(); want("dinner %s" % [q], ("menu" in m.hud.hits.map(func(z): return z[1])) == (Rooms.level("kitchen") > 0)); Rooms.menu = Rooms.level("kitchen") > 0); jobs.append(func(): want("dishes above the talk", not Rooms.menu or "menu_done" in m.hud.hits.map(func(z): return z[1])); Rooms.menu = false)
	for lv in [2, 3]: for w in [5, 10, 15, 25]: jobs.append(func(): Story.pretend(4, 5); Rooms.pretend(lv); Story.leave(); m.mode = ""; m.wave = w; m.asked = 0; m.run_seed = w * 31; m.street = {"map": 0, "rule": "", "gift": "", "boss": 0}; m.state = "street"); jobs.append(func(): overlap(); want("streets %d %d" % [lv, w], m.hud.hits.size() == (3 if w < 10 else lv + 2))); jobs.append(func(): Rooms.ask(m)); jobs.append(overlap)
	for k in Rooms.LIST:
		for s in Rooms.LIST[k].say: jobs.append(func(): want("too long: " + s[1], lines(s[1], 13, 170) <= 3))
		for i in 3: jobs.append(func(): want("too long: " + Rooms.LIST[k].lv[i][1], lines(Rooms.LIST[k].lv[i][1], 13, 192) <= 2))
	jobs.append(func(): Save.d.rooms = {})
func overlap() -> void:
	for i in m.hud.hits.size(): for j in i: if not m.hud.hits[i][1].begins_with("menu") and not m.hud.hits[i][1].begins_with("dish") and m.hud.hits[i][0].grow(-4).intersects(m.hud.hits[j][0].grow(-4)): bad.append([m.hud.hits[i][1], "over", m.hud.hits[j][1]])

func watch_one(i: int) -> void:
	Station.set_tab("watch")
	if Save.allowed(true).size() > 2: Station.change(m, i % 2)
	else: Station.turn(m)

func fill_book() -> void:
	Save.d.rank = 10; for sd in ["rats", "elites", "bosses"]: for p in Book.pages(sd): Save.d.book[p[0]] = 999; Save.d.book[p[0] + "+"] = 1
	for k in Save.SETS: Save.d.found[k] = Save.SLOTS.keys()

func skills(k: String, lv: int) -> void:
	for z in Save.HEROES: Save.d.xp[z] = 60 * (lv - 1) * (lv - 1)
	Station.set_who(k)
	if k in Save.d.heroes: Station.toggle("skill")
