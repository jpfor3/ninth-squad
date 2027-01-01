extends SceneTree
# the Long Watch: saved run, streets, rules, Night Order, week; run like test_save.gd
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func begin(mode := "", shift := 0) -> void: Watch.shift = shift; Save.d.run = {}; m.mode = mode; Story.leave(); m.start_run(Save.pair(true)[0])
func wave(w: int, street := {}) -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.boss = null; m.street.merge(street, true); m.wave = w - 1; m.next_wave()
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Story.pretend(3, 5); m.best = 0
	# saved run: everything comes back, also through a file
	begin(); m.wave = 7; m.cleared = 7; m.street = {"map": 2, "rule": "fast", "gift": "xp", "boss": 1}; m.pouch = {"scrap": 321, "leather": 4, "powder": 5, "plate": 6}; m.up.gun = 2; m.owned = {"Pounce": 1}; m.core = "frost"; m.spell = "storm"; m.trap_kind = "glue"; m.arm(m.me, "nailer"); m.me.hp = 33; m.me.max_hp += 40; m.kills = 99; m.find(Save.loot(9, 2), Vector2.ZERO); m.open_break(); m.hud.pick(1)
	var was := {}; for k in Watch.KEEP: was[k] = var_to_str(m.get(k))
	var mx: float = m.me.max_hp; Watch.stop(m); t("at the station", m.state == "home" and not Save.d.run.is_empty()); var cf := ConfigFile.new(); Save.write(cf); cf.save("user://w.cfg"); var c2 := ConfigFile.new(); c2.load("user://w.cfg"); DirAccess.remove_absolute("user://w.cfg"); Save.open(c2)
	begin_other(); Watch.resume(m)
	for k in Watch.KEEP: t("back: %s %s / %s" % [k, was[k].left(60), var_to_str(m.get(k)).left(60)], sorted(m.get(k)) == sorted(str_to_var(was[k])))
	t("cat back", m.me.gun == "nailer" and m.me.hp == 33 and m.me.max_hp == mx and m.me.mag >= 14); t("in the break, on the street", m.state == "break" and m.here == 2 and m.boss == null and m.queue.is_empty()); m.hud.next(); t("goes on", m.state == "play" and m.wave == 8 and (m.owned.size() == 2 or m.owned.Pounce == 2))
	# ending it brings everything home, once
	var scrap: int = Save.d.bank.scrap; Save.d.run.wave = 5; Save.d.run.cleared = 5; Save.d.run.haven.pouch.scrap = 321; Watch.sure = false; Watch.give_up(m); t("asks first", m.state == "play"); var x0: int = Save.d.xp.get(m.hero, 0); Watch.give_up(m); t("all home", m.state == "over" and Save.d.bank.scrap == scrap + 321 and Save.d.run.is_empty()); t("experience %d" % (Save.d.xp.rook - x0), Save.d.xp.rook - x0 == 80)
	begin(); m.wave = 5; m.cleared = 5; m.open_break(); m.hud.pick(0); m.hud.next(); t("street after a boss", m.state == "street"); Watch.stop(m); Watch.resume(m); t("back at the choice", m.state == "street"); var a := Watch.cards(m); t("no new cards by leaving", str(a) == str(Watch.cards(m))); Watch.take(m, a[1]); t("walks into it", m.here == a[1].map and m.wave == 6 and m.state == "play")
	for i in 300:
		m.run_seed = i; m.wave = 5 * (1 + i % 9); a = Watch.cards(m); t("two different streets", a[0].map != a[1].map and a[0].rule != a[1].rule and a[0].gift != a[1].gift and a[0].boss != a[1].boss and m.street.map not in [a[0].map, a[1].map]); if m.wave == 20: t("the King comes", a[1].boss == 3)
	# rules
	begin(); wave(8); var base := {}; for k in m.queue: base[k] = base.get(k, 0) + 1
	for r in Watch.RULES: for w in [6, 8, 10, 14, 25]: wave(w, {"rule": r, "boss": 3 if w == 25 else 1}); t("wave %d with %s: %d" % [w, r, m.queue.size()], m.queue.size() > 6 and m.queue.size() < 330 and m.total == m.queue.size() + (1 if w % 5 == 0 else 0) and (m.boss != null) == (w % 5 == 0))
	# long waves: only a new run of the endless mode has them, and the crate holds one thing
	for w in [1, 4, 9, 14, 30]:
		begin(); m.run_seed = 7; wave(w); var many: int = m.total; var tough: float = m.spawn("runner", Vector2(800, 500)).max_hp; m.edition = 1; wave(w); t("wave %d is long: %d, before %d" % [w, many, m.total], many > 2 * m.total and many < 4 * m.total and Watch.share(m) == 1.0); t("and not softer", tough >= m.spawn("runner", Vector2(800, 500)).max_hp)
	for q in ["day", "week"]: begin(q); wave(4); t(q + " keeps its length", Watch.long(m) == 1.0 and Watch.share(m) == 1.0 and Watch.grit(m) == 0.0)
	begin(); var found := {}
	for i in 200: m.wave = 1 + i % 14; m.core = "" if i % 2 else "fire"; m.spell = "" if i % 3 else "frost"; m.state = "play"; m.open_break(); t("one thing in the crate: %s" % m.crate, m.crate.keys().filter(func(q): return q != "mark").size() == 1); found[m.crate.keys()[0]] = 1
	t("all four kinds come up", ["gun", "trap", "core", "spell"].all(func(q): return found.has(q)))
	wave(9, {"rule": "officers"}); t("officers", m.queue.count("elite") >= 5); wave(8, {"rule": "fuse"}); t("bombers", m.queue.count("bomber") >= 5 or m.shape == "quiet"); wave(6, {"rule": "nest"}); t("snipers", m.queue.count("sniper") >= 3 and m.queue.count("sniper") <= 12)
	wave(8, {"rule": "thick"}); var r1: Actor = m.spawn("brute", Vector2(300, 300)); m.street.rule = ""; var r2: Actor = m.spawn("brute", Vector2(300, 300)); t("thick", is_equal_approx(r1.hp / r2.hp, 1.3)); var p: float = m.power(m.me); m.street.rule = "glass"; t("glass", is_equal_approx(m.power(m.me) / p, 1.3)); m.me.dash_cd = 0; m.street.rule = "thin"; m.dash(m.me, Vector2.RIGHT); t("thin", m.me.dash_cd > 2.4 or "runner" in m.me.st.two)
	m.street.rule = "medicine"; m.wave = 7; m.me.hp = 50; m.end_wave(); t("no healing", m.me.hp == 50); m.street.gift = "cheap"; m.up.gun = 0; t("cheap", m.cost("gun").scrap == 24)
	# same dice, same wave
	begin("day"); var q1: String = str(m.queue) + str(m.cats.map(func(c): return [c.kind, c.gun, c.max_hp, c.st.armour])) + m.core + m.spell + m.trap_kind + str(m.here); Save.d.eq = {}; begin("day"); var q2: String = str(m.queue) + str(m.cats.map(func(c): return [c.kind, c.gun, c.max_hp, c.st.armour])) + m.core + m.spell + m.trap_kind + str(m.here); t("the same for everyone", q1 == q2); begin("day", 1); t("tomorrow is different", str(m.queue) + m.core + m.me.kind + m.me.gun != q1); Story.pretend(3, 5)
	begin("day"); m.wave = 10; m.cleared = 9; m.pouch.scrap = 0; m.best = 0; scrap = Save.d.bank.scrap; var st: int = Save.d.stash.size(); m.boss = null; m.end_wave(); t("order done: %s" % m.prize, m.full and m.state == "over" and Save.d.bank.scrap == scrap + 150 and Save.d.stash.size() == st + 1 and Save.d.stash.any(func(i): return i.rar == 2 and i.get("new", false))); t("levels count again", not Watch.lent and Save.stats("rook").armour != 110); t("not a best run", m.best == 0); t("best tonight", Watch.best("day") == 10)
	begin("day"); m.wave = 10; m.cleared = 9; scrap = Save.d.bank.scrap; m.end_wave(); t("prizes once", m.prize == "" and Save.d.bank.scrap == scrap); Watch.shift = 1; t("a new day", Watch.best("day") == 0 and Watch.got("day") == 0)
	var seen := {}
	for w in 4:
		begin("week", w * 7); var r: String = Watch.week_rule(m.run_key); seen[r] = 1
		match r:
			"bosses": t("boss in wave 1", m.boss != null); wave(3); t("another", m.boss is Brood)
			"one": t("alone", m.cats.size() == 1)
			"elites": t("only elites", m.queue.count("elite") == m.queue.size())
			"borrowed": var g0: String = m.me.gun; wave(2); t("another gun", m.me.gun != g0)
	t("all four weeks", seen.size() == 4); t("Monday", (Watch.week() * 7 - 3 + 3) % 7 == 0)
	Watch.shift = 0; Story.begin(m, 1, 1); t("the story has no street", m.street.is_empty() and m.mode == "" and not Watch.lent)
	print("watch: ", ok, " fine, ", bad, " failed"); return true
func begin_other() -> void: Story.begin(m, 0, 0)
func sorted(v) -> String: return JSON.stringify(v, "", true) if v is Dictionary or v is Array else str(v)
