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
func plan() -> void:
	for q in [[0, 0], [1, 3], [4, 5]]:
		jobs.append(func(): Story.pretend(q[0], q[1]); Station.enter(m); Save.d.hard = q[0] == 3)
		for t in ["story", "squad", "watch"] + (["stall"] if q[0] > 1 else []): jobs.append(func(): Station.set_tab(t))
		for c in 5: jobs.append(func(): Station.set_tab("story"); Station.choose(c))
		jobs.append(func(): Station.set_tab("squad"))
		for k in Save.HEROES: jobs.append(func(): Station.set_who(k))
		for lv in [1, 6, 9]: for k in Save.HEROES:
			jobs.append(skills.bind(k, lv))
			for i in 3: jobs.append(func(): if k in Save.d.heroes: Skill.take(m, k, i, i % 2))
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
