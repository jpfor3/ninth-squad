extends SceneTree
# the station that can be built up: prices, order, old saves, what every level does, and that the Night Order knows nothing of it; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func rooms(lv: Dictionary, meal := ["soup"]) -> void: Save.d.rooms = {"lv": lv, "meal": meal}
func mission(c := 2, k := 4) -> void: Story.begin(m, c, k)
func watch(mode := "", shift := 0) -> void: Watch.shift = shift; Save.d.run = {}; m.mode = mode; Story.leave(); m.start_run(Save.pair(true)[0])
func state() -> String: return str(m.cats.map(func(c): return [c.kind, c.gun, c.max_hp, c.hp, c.speed, c.ult, c.st, m.max_traps(c)])) + str(m.queue) + str([Rooms.pace(), Rooms.nurse(), Rooms.traps()])
func rich() -> void: Save.d.bank = {"scrap": 99999, "leather": 999, "powder": 999, "plate": 999}
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Rooms.sim_level = -1
	# order and old saves
	Story.pretend(0, 0); t("two rooms at the start", Rooms.LIST.keys().filter(Rooms.is_open) == ["shop", "infirm"]); var last := 0
	for q in [["kitchen", 0, 5], ["dorm", 1, 3], ["radio", 1, 4], ["bay", 2, 3]]: Story.pretend(q[1], q[2] - 1); t(q[0] + " closed", not Rooms.is_open(q[0])); rich(); Rooms.build(m, q[0]); t(q[0] + " not for sale", Rooms.level(q[0]) == 0 and Save.d.bank.scrap == 99999); Story.pretend(q[1], q[2]); t(q[0] + " open", Rooms.is_open(q[0])); t("in order", q[1] * 6 + q[2] > last); last = q[1] * 6 + q[2]
	Story.pretend(3, 0); var old: Dictionary = Save.d.duplicate(true); old.erase("rooms"); var cf := ConfigFile.new(); cf.set_value("story", "data", old); Save.open(cf); t("old save: all rooms open, none built", Rooms.LIST.keys().all(Rooms.is_open) and Rooms.total() == 0 and Save.d.rooms == {})
	Station.enter(m); t("one mark for an old save", Rooms.fresh()); Rooms.look(m); t("seen", not Rooms.fresh())
	# prices
	var all := {"scrap": 0, "leather": 0, "powder": 0, "plate": 0}
	for k in Rooms.LIST: var was := 0; for i in 3: var c: Dictionary = Rooms.LIST[k].lv[i][0]; t("dearer %s %d" % [k, i], c.scrap > was); was = c.scrap; for x in c: all[x] += c[x]
	t("whole station %s" % all, all == {"scrap": 24750, "leather": 530, "powder": 424, "plate": 282})      # the story brings home about 23150, 1011, 790 and 569, the side jobs half as much again
	t("first room after 1-2", Rooms.LIST.shop.lv[0][0].scrap <= 60 * 2 + 15 * 3 + 100)
	Save.d.bank = {"scrap": 179, "leather": 8, "powder": 0, "plate": 0}; Rooms.build(m, "shop"); t("not enough", Rooms.level("shop") == 0); Save.d.bank.scrap = 180; Save.d.rooms["seen"] = Rooms.reasons().filter(func(q): return q.begins_with("new")); t("mark: can build", Rooms.fresh()); Rooms.look(m); t("only once", not Rooms.fresh()); Rooms.build(m, "shop"); t("built and paid", Rooms.level("shop") == 1 and Save.d.bank.scrap == 0 and Save.d.bank.leather == 0)
	rich(); for i in 5: Rooms.build(m, "shop")
	t("three levels", Rooms.level("shop") == 3 and Save.d.bank.scrap == 99999 - 900 - 2800); var c2 := ConfigFile.new(); Save.write(c2); c2.save("user://r.cfg"); var c3 := ConfigFile.new(); c3.load("user://r.cfg"); DirAccess.remove_absolute("user://r.cfg"); Save.open(c3); t("saved", Rooms.level("shop") == 3)
	Save.d.rooms = {"lv": {"shop": 9, "gone": 2}, "meal": ["mud"], "seen": []}; t("odd save", Rooms.level("shop") == 3 and Rooms.total() == 3 and Rooms.meal() == [])
	for q in [[], 3, {"lv": 4, "meal": "x"}, {"lv": {"shop": "3", "bay": -2, "dorm": 99, 5: 5}, "meal": ["tea", 7, "tea", "stew", "soup"], "rested": ["ivory", "ash", []], "seen": ["shop_0", "shop_9", null], "more": 1}]: var z := Rooms.clean(q); t("clean %s" % [q], str(z) == str(Rooms.clean(z)) and z.get("lv", {}).values().all(func(e): return e is int and e > 0 and e < 4)); if q is Dictionary and q.has("more"): t("only known things %s" % z, z == {"lv": {"dorm": 3}, "meal": ["tea", "stew"], "rested": ["ash"], "seen": ["shop_0"]})
	var fl: Dictionary = Rooms.clean(JSON.parse_string('{"lv": {"shop": 2, "bay": 3, "dorm": 0, "radio": 1e30}, "meal": ["tea"]}')); t("clean after JSON", fl.lv.size() == 3 and fl.lv.shop is int and fl.lv.shop == 2 and fl.lv.bay == 3 and fl.lv.radio == 3)
	# workshop: cheaper, and never a way to make money
	for lv in 4: for r in 5: for l in 5:
		rooms({"shop": lv}); var it := {"set": "bulwark", "slot": "head", "rar": r, "lvl": l}; var full := 60 * (l + 1) * (r + 1); t("price %d %d %d" % [lv, r, l], absi(Save.price(it).scrap - roundi(full * (1 - 0.1 * lv))) <= 1)
		var before: Dictionary = Save.scraps(it); var worth := Stall.worth(it); var c := Save.price(it); it.lvl += 1; var after: Dictionary = Save.scraps(it); t("no money loop", after.scrap - before.scrap < c.scrap and after.plate - before.plate < c.plate and Stall.worth(it) - worth < c.scrap)
	# infirmary
	Story.pretend(2, 4); rooms({}); mission(); var h0: float = m.me.max_hp
	for q in [[1, 6], [2, 6], [3, 14]]: rooms({"infirm": q[0]}); mission(); t("health %d" % q[0], m.cats.all(func(c): return c.hp == c.max_hp) and m.me.max_hp == h0 + q[1])
	var times := []
	for lv in [1, 2]:
		rooms({"infirm": lv}); mission()
		for z in 2: times.append(rise())
	t("first one up twice as fast %s" % [times], absf(times[0] / times[2] - 2) < 0.05 and absf(times[0] - times[1]) < 0.05 and absf(times[3] - times[0]) < 0.05)
	# kitchen
	rooms({}); t("no kitchen, no meal", Rooms.dishes() == [] and Rooms.meal() == []); mission(); var d0: Actor = m.me; var sp := d0.speed; var st := d0.st.duplicate(true)
	rooms({"kitchen": 1}); t("three dishes", Rooms.dishes().size() == 3 and Rooms.meal() == ["soup"]); rooms({"kitchen": 2}); t("five", Rooms.dishes().size() == 5); Rooms.eat(m, "tea"); t("one at a time", Rooms.meal() == ["tea"]); Rooms.eat(m, "tea"); t("never hungry", Rooms.meal() == ["tea"])
	rooms({"kitchen": 3}, ["tea"]); Rooms.eat(m, "stew"); Rooms.eat(m, "cakes"); t("two at once", Rooms.meal() == ["stew", "cakes"]); rooms({"kitchen": 1}, ["cakes"]); t("not cooked yet", Rooms.meal() == ["soup"])
	for q in [["soup", func(c): return c.max_hp == h0 + 10 and c.hp == c.max_hp], ["tea", func(c): return is_equal_approx(c.speed, sp * 1.05)], ["stew", func(c): return is_equal_approx(c.st.dmg, st.dmg + 0.04)], ["toast", func(c): return is_equal_approx(c.st.reload, st.reload + 0.1)], ["cakes", func(c): return c.ult == 0.25]]: rooms({"kitchen": 3}, [q[0]]); mission(); t(q[0], q[1].call(m.me)); if q[0] != "soup": t("nothing else", m.me.max_hp == h0)
	# engine bay
	for q in [[0, 8.0], [1, 8 / 1.1], [2, 8 / 1.2], [3, 8 / 1.2]]:
		rooms({"bay": q[0]}); mission(); var c: Actor = m.cats[0]; var most: int = m.max_traps(c); c.traps = 0; c.trap_t = 0; var s := 0.0
		while c.traps < 1 and s < 20: c.trap_t += 0.01 * Rooms.pace(); s += 0.01; if c.trap_t > 8: c.traps = 1
		t("trap back after %.1f" % s, absf(s - q[1]) < 0.05); if q[0] == 0: last = most
		t("charges at %d" % q[0], most == last + (1 if q[0] == 3 else 0))
	# dormitory
	for q in [[1, 0.2, 1.0], [2, 0.4, 1.0], [3, 0.4, 1.25]]:
		Story.pretend(3, 0); rooms({"dorm": q[0]}); mission(); var out: Array = m.cats.map(func(c): return c.kind); Save.d.rooms["rested"] = [out[0]]; var x0: Dictionary = Save.d.xp.duplicate(); m.finish(true); var base := 50 + 8 * int(Story.now.level); var home: Array = Save.d.heroes.filter(func(k): return k not in out)
		t("at home %d" % q[0], home.size() >= 3 and home.all(func(k): return Save.d.xp[k] - x0.get(k, 0) == int(base * q[1])) and Save.d.xp[out[0]] - x0[out[0]] == base + int(base * (q[2] - 1))); t("result shows it", Station.xp[out[0]] == Save.d.xp[out[0]] - x0[out[0]] and Rooms.gained == int(base * q[1])); t("who rested", Save.d.rooms.rested == home)
		mission(); x0 = Save.d.xp.duplicate(); m.finish(false); t("nothing for a lost mission", str(Save.d.xp) == str(x0) and Save.d.rooms.rested == home)
	# radio
	Story.pretend(3, 0); rooms({"radio": 1}); Save.d.bank = {"scrap": 0, "leather": 20, "powder": 5, "plate": 20}; mission(); m.finish(true); t("supplies", Save.d.bank == {"scrap": Save.d.bank.scrap, "leather": 20, "powder": 8, "plate": 20}); mission(); m.finish(false); t("only when won", Save.d.bank.powder == 8)
	Story.pretend(4, 5)
	for mode in ["", "week", "day"]: for lv in 4: for w in [5, 10, 15, 20, 25, 30]:
		rooms({}); watch(mode); m.wave = w; var two := Watch.cards(m); rooms({"radio": lv}); var a := Watch.cards(m); var more: bool = lv > 1 and w >= 10 and mode != "day"
		t("streets %s %d %d" % [mode, lv, w], a.size() == (3 if more else 2) and str(a.slice(0, 2)) == str(two) and range(a.size()).all(func(i): return range(i).all(func(j): return a[i].map != a[j].map and a[i].rule != a[j].rule and a[i].gift != a[j].gift and a[i].boss != a[j].boss)))
		t("ask %s %d %d" % [mode, lv, w], Rooms.can_ask(m) == (more and lv == 3)); Rooms.ask(m); t("other streets", (str(Watch.cards(m)) != str(a)) == (more and lv == 3)); t("once", not Rooms.can_ask(m) or not more)
	rooms({"radio": 3}); watch(); m.wave = 10; m.cleared = 10; m.state = "street"; Rooms.ask(m); var asked := str(Watch.cards(m)); Watch.stop(m); Watch.resume(m); t("no second try by leaving", str(Watch.cards(m)) == asked and not Rooms.can_ask(m)); m.wave = 15; t("again after the next boss", Rooms.can_ask(m))
	watch(); m.open_break(); Save.d.run.erase("asked"); Watch.resume(m); t("a run saved before the update", m.state == "break" and m.asked == 0)
	# where nothing counts: Endless and the Night Order. The weekly watch is played with your own squad
	for q in [["", true], ["day", true], ["week", false]]: Story.pretend(4, 5); rooms({}); seed(5); watch(q[0]); var plain := state(); Rooms.pretend(3); seed(5); watch(q[0]); t("fight in '%s'" % q[0], (state() == plain) == q[1])
	Story.pretend(4, 5); Rooms.pretend(3); Save.d.pair = ["rook", "boulder"]; watch("day"); m.wave = 7; m.cleared = 6; var xs: Dictionary = Save.d.xp.duplicate(); var out2: Array = m.cats.map(func(c): return c.kind); m.finish(false); t("Night Order: nobody learns at home", Save.d.heroes.all(func(k): return k in out2 or Save.d.xp[k] == xs[k]))
	watch(); m.wave = 7; m.cleared = 6; xs = Save.d.xp.duplicate(); m.finish(false); t("Endless: they do", Save.d.xp.flint > xs.flint)
	mission(); t("the story after it", Rooms.here); watch(); t("and Endless after that", not Rooms.here)
	print("rooms: ", ok, " fine, ", bad, " FAILED"); quit(); return true
## seconds until a fallen cat is up again with the other one beside it
func rise() -> float:
	var a: Actor = m.cats[0]; var b: Actor = m.cats[1]; for r in m.rats: r.queue_free()
	m.rats.clear(); m.queue.clear(); a.bot = false; b.bot = false; b.position = a.position + Vector2(12, 0); a.down = true; a.revive = 0; var s := 0.0
	while a.down and s < 9: m.tick_cat(a, 0.01); s += 0.01
	return s
