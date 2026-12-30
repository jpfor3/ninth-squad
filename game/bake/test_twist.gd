extends SceneTree
# elite traits, street events, Trapper and Handler; run like test_save.gd
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func fresh(w := 8, ev := "") -> void:      # a wave without its rats
	Twist.force = ev; Story.leave(); m.mode = ""; m.start_run("rook"); m.street.rule = ""; m.wave = w - 1; m.next_wave(); clean(); m.me.position = m.start_at; m.me.safe = 0; m.core = ""; m.spell = ""
func clean() -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.boss = null; m.queue.clear(); m.queue.append("runner"); m.spawn_t = 9999.0; for c in m.cats: c.bot = false; c.hp = 9999; c.max_hp = 9999
func elite(tr: Array, off := Vector2(100, 0)) -> Actor: var r: Actor = m.spawn("elite", m.me.position + off); r.traits = tr; r.plate = r.max_hp * 0.35 if "plate" in tr else 0.0; return r
func run(s: float) -> void: for i in int(s / 0.02): m.step(0.02)
func wear(k: String, c := 4) -> void: Save.d.eq = {"rook": {}}; for s in ["head", "body", "paws", "feet"].slice(0, c): Save.d.eq.rook[s] = {"set": k, "slot": s, "rar": 0, "lvl": 0}
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Story.pretend(3, 5); Save.d.eq = {}; Save.d.collar = {}
	# traits
	for q in [[4, 0], [6, 1], [19, 1], [20, 2], [31, 2]]: fresh(q[0]); t("wave %d: %d traits" % q, m.spawn("elite", Vector2(500, 500)).traits.size() == q[1])
	fresh(); t("only elites", m.spawn("brute", Vector2(500, 500)).traits.is_empty()); t("explained", Save.d.taught.any(func(k): return k.begins_with("trait_")))
	fresh(); var r := elite(["plate"]); var h: float = r.hp; m.hurt_rat(r, 50, m.me); t("plate stops most", is_equal_approx(h - r.hp, 15)); m.hurt_rat(r, 1, m.me, Vector2.ZERO, 0, true); t("a trap breaks it", r.plate == 0); h = r.hp; m.hurt_rat(r, 50, m.me); t("then all of it", is_equal_approx(h - r.hp, 50))
	fresh(); r = elite(["split"]); var tot: int = m.total; m.kill(r, m.me, false); t("not at once", m.rats.is_empty()); m.queue.clear(); run(0.1); t("three runners", m.rats.size() == 3 and m.total == tot + 3 and m.rats.all(func(a): return a.kind == "runner")); fresh(); r = elite(["split"]); m.kill(r, null, false); run(0.1); t("not after a boss", m.rats.is_empty())
	fresh(); r = elite(["chief"], Vector2(300, 0)); var a: Actor = m.spawn("runner", r.position + Vector2(40, 0)); var b: Actor = m.spawn("runner", r.position + Vector2(300, 0)); Twist.step(m, 0.02); t("near him faster", Twist.pace(a) > 1.2 and Twist.pace(b) == 1 and Twist.pace(r) == 1); m.kill(r, m.me, false); Twist.step(m, 0.3); t("over with him", Twist.pace(a) == 1)
	fresh(); r = elite(["rage"]); t("calm", Twist.pace(r) == 1); r.hp *= 0.4; t("angry", Twist.pace(r) == 1.5)
	# when events come
	Twist.force = ""; fresh(); var seen := {}
	for i in 60:
		m.run_seed = i * 77; var per := 0
		for w in range(1, 46):
			var e := Twist.due(m, w); if e: per += 1; seen[e] = seen.get(e, 0) + 1; t("not with a boss", w % 5 != 0)
			if w % 5 == 0: t("one a street, %d in wave %d" % [per, w], per == 1); per = 0
		t("first is the tip", Twist.due(m, 4) == "tip")
	t("all eight: %s" % seen, seen.size() == Twist.EVENTS.size())
	for e in Twist.EVENTS: for w in [4, 8, 13, 29]: Twist.force = e; m.start_run("rook"); m.wave = w - 1; m.next_wave(); t("%s in %d counts right" % [e, w], Twist.ev == e and m.total == m.queue.size() and Watch.line(m) != "")
	# Tick's tip: runs on every map, is caught, gets away
	for mp in 5:
		fresh(8, "tip"); m.load_map(mp); m.queue.clear(); r = m.spawn("tip", m.gates[1][0]); r.hp = 1e6; var from: Vector2 = r.position; var far := 0.0; var last: Vector2 = from
		for i in 1000: m.step(0.02); if is_instance_valid(r) and not r.dead: far += r.position.distance_to(last); last = r.position
		t("map %d: ran %d" % [mp, far], far > 1200); t("strip", Twist.note(m).begins_with("Tick")); tot = m.total; run(30); t("gone from map %d" % mp, m.rats.is_empty() and m.total == tot - 1)
	fresh(8, "tip"); m.bag = []; r = m.spawn("tip", m.me.position + Vector2(400, 0)); m.kill(r, m.me, false); t("a full bag: %d" % m.drops.size(), m.drops.filter(func(d): return d.k == "scrap").size() >= 14 and m.bag.size() == 1)
	# the Collector
	fresh(8, "hoard"); r = m.spawn("hoard", m.me.position + Vector2(420, 0)); r.speed = 200; for i in 6: m.drop("scrap", r.position + Vector2(20 * i - 60, 30)); 
	run(4); t("he eats: %d" % r.st.n, r.st.n >= 4); var ate: int = r.st.n; m.bag = []; for d in m.drops: d.node.queue_free()
	m.drops.clear(); m.kill(r, m.me, false); t("twice as much", m.drops.filter(func(d): return d.k == "scrap").size() >= ate * 2 and m.bag.size() == 1)
	fresh(8, "hoard"); r = m.spawn("hoard", m.me.position + Vector2(90, 0)); var hp: float = m.me.hp; run(4); t("without food he bites", m.cats.any(func(c): return c.hp < hp))
	# pay day, supply, shells
	fresh(8, "pay"); m.pouch.scrap = 0; m.collect({"node": Node2D.new(), "k": "scrap"}); t("double scrap", m.pouch.scrap == 8); m.pouch.leather = 0; m.collect({"node": Node2D.new(), "k": "leather"}); t("only scrap", m.pouch.leather == 1)
	for mp in 5: for s in 12: fresh(8, "supply"); m.load_map(mp); m.start_at = Maps.LIST[mp].start; m.run_seed = s; Twist.begin(m); t("crate can be reached", Twist.spot != Vector2.INF and not m.solid(Twist.spot, 12) and m.fill(PackedInt32Array(), [m.start_at])[int(Twist.spot.x / 25) + int(Twist.spot.y / 25) * 64] < 999)
	fresh(8, "supply"); m.queue.clear(); m.bag = []; m.me.position = Twist.spot; run(5); t("the wave waits", m.state == "play" and Twist.part > 0.5); run(3.3); t("open", Twist.spot == Vector2.INF and m.bag.size() == 1); run(3); t("then it ends", m.state != "play")
	fresh(8, "supply"); m.queue.clear(); m.me.position = Twist.spot + Vector2(200, 0); run(2); t("no waiting for nobody", m.state != "play")
	fresh(8, "shells"); a = m.spawn("brute", Vector2(500, 520)); a.speed = 0; a.max_hp = 1e5; a.hp = 1e5; hp = m.me.hp; run(14); t("shells hurt who stands still", m.me.hp < hp - 15); a.stun = 0; Twist.shells.append({"p": a.position, "t": 0.01}); h = a.hp; run(0.04); t("and rats more", h - a.hp > 60)
	# Trapper
	wear("trapper"); fresh(); t("bonuses", is_equal_approx(m.me.st.trap, 0.2) and "trapper" in m.me.st.four); m.me.traps = 0; m.me.trap_t = 0; for i in 300: m.tick_cat(m.me, 0.02)
	t("back after 5.9 s", m.me.traps == 1); m.me.traps = 6; m.set_trap(m.me, m.me.position + Vector2(40, 0), false); var p0: float = m.trap_power(m.traps[0]); r = m.spawn("brute", m.me.position + Vector2(80, 0)); r.hp = 5000; r.max_hp = 5000; r.speed = 0; m.dash(m.me, Vector2.RIGHT); for i in 12: m.tick_cat(m.me, 0.02); m.tick_traps(0.02)
	t("tripped: %.0f" % (5000 - r.hp), m.traps.is_empty() and 5000 - r.hp > 60); m.trap_kind = "cheese"; m.set_trap(m.me, m.me.position + Vector2(40, 0), false); m.me.dash_cd = 0; Arsenal.step(m, 0.02); m.dash(m.me, Vector2.RIGHT); for i in 12: m.tick_cat(m.me, 0.02); Arsenal.step(m, 0.02)
	t("cheese too", Arsenal.own.is_empty()); m.trap_kind = "snap"; m.owned["Exit Plan"] = 1; m.me.dash_cd = 0; m.dash(m.me, Vector2.RIGHT); for i in 5: m.tick_cat(m.me, 0.02)
	t("Exit Plan stays", m.traps.size() == 1 and m.traps[0].st == "armed"); wear("trapper", 3); fresh(); m.set_trap(m.me, m.me.position + Vector2(30, 0), false); m.dash(m.me, Vector2.RIGHT); for i in 10: m.tick_cat(m.me, 0.02)
	t("needs four", m.traps[0].st == "armed")
	# Handler
	Save.d.eq = {}; fresh(); b = m.cats[1]; var pw: float = m.power(b); var pm: float = m.power(m.me); wear("handler"); fresh(); b = m.cats[1]; t("partner +15%", is_equal_approx(m.power(b) / pw, 1.15)); t("not himself", is_equal_approx(m.power(m.me), pm))
	b.down = true; b.revive = 0; b.position = m.me.position + Vector2(20, 0); for i in 60: m.tick_cat(b, 0.02)
	t("up in 1.2 s", not b.down); b.ult = 0.2; m.me.ult = 1.0; m.ultimate(m.me); t("half his ultimate", is_equal_approx(b.ult, 0.7) and m.me.ult == 0)
	# what can drop
	Story.pretend(0, 5); t("chapter 1", not ("trapper" in Save.kinds() or "handler" in Save.kinds())); Story.pretend(1, 0); t("chapter 2", "trapper" in Save.kinds() and not "handler" in Save.kinds()); Story.pretend(2, 0); t("chapter 3", "handler" in Save.kinds())
	for k in Save.SETS: for s in Save.SLOTS: t("picture " + k + s, Art.uim.has("gear_%s_%s" % [k, s]))
	Story.pretend(2, 3); Twist.force = ""; Story.begin(m, 2, 4); t("no events in the story", Twist.ev == "")
	print("twist: ", ok, " fine, ", bad, " failed"); return true
