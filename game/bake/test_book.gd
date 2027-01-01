extends SceneTree
# ranks, field book, second visits of the bosses; run like test_save.gd
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func fresh(rank := 1, w := 8) -> void: Twist.force = "none"; Save.d.rank = maxi(rank, Save.d.rank); Save.d.at = rank; Save.d.run = {}; Story.leave(); m.mode = ""; m.start_run("rook"); m.street = {"map": 0, "rule": "", "gift": "", "boss": 0}; m.run_seed = 5; clean(); m.wave = w - 1; m.next_wave()
func clean() -> void:
	for r in m.rats: r.queue_free()
	if m.boss and m.boss.ball_spr: m.boss.ball_spr.queue_free()
	m.rats.clear(); m.boss = null
func stage(b: Boss, wise: bool) -> Boss:      # one boss, cats that cannot fall
	fresh(); clean(); m.met = {b.kind: 1} if wise else {}; m.put_boss(b); b.position = Vector2(900, 520); m.queue.clear(); for c in m.cats: c.hp = 1e6; c.max_hp = 1e6; c.bot = false; c.position = Vector2(760, 520)
	return b
func watch_states(b: Boss, s: float) -> Array:
	var a := []; var last := ""; b.summon = 999
	for i in int(s / 0.02): m.step(0.02); b.hp = b.max_hp; m.me.hp = 1e6; if b.state != last: last = b.state; a.append(last)
	return a
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Story.pretend(3, 5)
	# ranks: rules
	fresh(1); var q1: int = m.queue.count("elite"); fresh(2); t("one more elite", m.queue.count("elite") == q1 + 1 and m.total == m.queue.size()); fresh(2, 2); t("not in wave 2", m.queue.count("elite") == 0)
	fresh(1); var h1: float = m.spawn("brute", Vector2(500, 500)).hp; fresh(3); t("health +10%", is_equal_approx(m.spawn("brute", Vector2(500, 500)).hp / h1, 1.1))
	fresh(3, 5); t("rank 3: known boss", m.boss != null and not m.boss.wise); var b1: float = m.boss.hp; fresh(4, 5); t("rank 4: new moves", m.boss.wise); fresh(9, 5); t("rank 9: boss +25%", is_equal_approx(m.boss.hp / b1, 1.25))
	for q in [[5, 0.15], [6, 0.05]]: fresh(q[0]); m.me.hp = 10; m.end_wave(); t("heals %s" % q[1], is_equal_approx(m.me.hp, 10 + m.me.max_hp * q[1]))
	var l := []
	for r in [7, 8]: fresh(r); m.me.max_hp = 1000; m.me.hp = 1000; m.me.safe = 0; m.me.shield = 0; m.me.thick = false; m.hurt_cat(m.me, 50); l.append(1000 - m.me.hp)
	t("hit harder", is_equal_approx(l[1] / l[0], 1.15)); Twist.force = ""
	for q in [[6, 1], [7, 2]]: fresh(q[0]); Twist.force = ""; t("abilities on rank %d" % q[0], m.spawn("elite", Vector2(500, 500)).traits.size() == q[1])
	for q in [[9, 3], [10, 2]]: fresh(q[0]); m.open_break(); t("%d cards" % q[1], m.offer.size() == q[1])
	fresh(5); t("other modes have none", m.rank == 5); m.mode = "day"; m.start_run("rook"); t("day", m.rank == 1); m.mode = "week"; m.start_run("rook"); t("week", m.rank == 1); Story.begin(m, 1, 1); t("story", m.rank == 1 and m.mode == "")
	# climbing
	Story.pretend(3, 5); t("starts at 1", Rank.top() == 1); Rank.choose(m, 3); t("locked", Rank.now() == 1); fresh(1, 9); m.end_wave(); t("not at 9", Rank.top() == 1); fresh(1, 10); clean(); var s0: int = Save.d.bank.scrap; m.end_wave(); t("opened: %s" % m.prize, Rank.top() == 2 and Save.d.bank.scrap == s0 + 100 and Rank.now() == 1)
	fresh(1, 10); clean(); m.end_wave(); t("only from the top", Rank.top() == 2); Save.d.rank = 10; fresh(10, 10); clean(); m.end_wave(); t("ten is the end", Rank.top() == 10)
	fresh(6); m.pouch.scrap = 100; m.cleared = 5; s0 = Save.d.bank.scrap; var x0: int = Save.d.xp.rook; m.left = true; Watch.spare = true; m.lose(); t("half more scrap", Save.d.bank.scrap - s0 == 150); t("experience: %d" % (Save.d.xp.rook - x0), Save.d.xp.rook - x0 == 120)
	# saved run keeps rank and counts, older ones still open
	fresh(4); m.seen = {"runner": 7}; m.met = {"foreman": 1}; m.cleared = 8; m.open_break(); Save.d.at = 1; Watch.stop(m); var old: Dictionary = Save.d.run.duplicate(true); Watch.resume(m); t("rank back", m.rank == 4 and m.seen == {"runner": 7} and m.met == {"foreman": 1})
	for k in ["rank", "seen", "met", "prize"]: old.erase(k)
	Save.d.run = old; Watch.resume(m); t("older run opens", m.state == "break" and m.rank >= 1)
	# book
	Story.pretend(2, 3); Book.catch_up(12); t("knows beaten bosses", Save.d.book == {"foreman": 1, "brood": 1} and Save.d.rank == 2); t("knows armour", not Save.d.found.is_empty()); fresh(1); m.seen.clear(); var r: Actor = m.spawn("trooper", Vector2(500, 500)); r.traits = ["plate", "rage"]; m.kill(r, m.me, false); r = m.spawn("tip", Vector2(500, 500)); m.kill(r, m.me, false)
	t("counts: %s" % m.seen, m.seen == {"trooper": 1, "plate": 1, "rage": 1, "tip": 1}); m.finish(false); m.finish(false); t("written once", Save.d.book.trooper == 1 and Save.d.book.get("thief", 0) == 0)
	Book.set_side("rats"); Book.choose(0); s0 = Save.d.bank.scrap; Book.claim(m); t("not full", Save.d.bank.scrap == s0); Save.d.book.runner = 300; t("due", Book.any_due()); Book.claim(m); Book.claim(m); t("paid once", Save.d.bank.scrap == s0 + 150 and not Book.due("rats"))
	Save.d.found = {}; for s in Save.SLOTS: Save.keep({"set": "storm", "slot": s, "rar": 0, "lvl": 0})
	Book.set_side("sets"); t("set full", Book.whole("sets", Save.SETS.keys().find("storm"))); var cf := ConfigFile.new(); Save.write(cf); Save.open(cf); t("saved", Save.d.book.runner == 300 and "runner" in Save.d.paid)
	for s in Book.PAY: for i in Book.pages(s).size(): var p: Array = Book.pages(s)[i]; t("picture " + p[1], p[2] == "" or Art.man.has(p[2]))
	for k in RatPack.KINDS: t("page for " + k, Book.RATS.any(func(p): return p[0] == k))
	for k in Twist.TRAITS: t("page for " + k, Book.ELITES.any(func(p): return p[0] == k))
	# second visits
	for wise in [false, true]:
		var b: Boss = stage(Boss.new().start(1.0), wise); t("learned: %s" % wise, b.wise == wise and (b.hint == Boss.NEWS.foreman) == wise); b.ball = b.position; b.stick(m); t("ring from the ball", b.waves.size() == (1 if wise else 0)); m.me.position = b.ball + Vector2(70, 0); m.me.safe = 0; var hp: float = m.me.hp; for i in 40: b.tick_waves(m, 0.02)
		t("ring hurts once", (m.me.hp < hp) == wise); for i in 60: b.tick_waves(m, 0.02)
		t("ring ends", b.waves.is_empty())
		b = stage(Colossus.new().start(1.0), wise); b.pattern = 1; b.phase_t = 0; b.position = Vector2(950, 520); var a := watch_states(b, 7.0); t("beam %s %s" % [wise, a], a.count("beam") >= (2 if wise else 1) and (("beam" in a.slice(a.find("beam") + 1, a.find("beam") + 3)) == wise))
		b = stage(Brood.new().start(1.0), wise); b.pattern = 1; b.phase_t = 0; b.position = Vector2(960, 520); a = watch_states(b, 3.6); t("leap %s %s" % [wise, a], a.count("leap") == (2 if wise else 1))
		b = stage(King.new().start(1.0), wise); b.phase_t = 0; watch_states(b, 1.8); t("rings %s %d" % [wise, b.rings.size()], b.rings.size() == (2 if wise else 1))
	Story.pretend(3, 5); Story.begin(m, 0, 5); t("story boss is new", not m.boss.wise); clean(); Story.begin(m, 0, 5, true); t("hard story knows more", m.boss.wise)
	print("book: ", ok, " fine, ", bad, " failed"); return true
