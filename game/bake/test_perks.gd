extends SceneTree
# the eight later Instincts, the three later street events, two rules and two rewards; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func fresh(ev := "none", perk := "", w := 8) -> void:
	Twist.force = ev; Story.leave(); m.mode = ""; m.start_run("rook"); m.street = {"map": 0, "rule": "", "gift": "", "boss": 0}; m.run_seed = 5; m.wave = w - 1; m.next_wave()
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.boss = null; m.queue.clear(); m.queue.append("runner"); m.spawn_t = 9999.0; m.owned = {}; m.core = ""; m.spell = ""; m.drops.clear(); m.pools.clear()
	for c in m.cats: c.bot = false; c.hp = 5000; c.max_hp = 5000; c.safe = 0; c.dash_cd = 0; c.shield = 0; c.position = Vector2(780, 520); c.vel = Vector2.ZERO
	m.cats[1].position = Vector2(780, 640); if perk: m.owned[perk] = 1
func rat(off: Vector2, kind := "runner") -> Actor: var r: Actor = m.spawn(kind, m.me.position + off); r.traits = []; r.speed = 0; r.max_hp = 1e5; r.hp = 1e5; return r
func run(s: float) -> void: for i in int(round(s / 0.02)): m.step(0.02)
func rush(d := Vector2.RIGHT) -> void: m.me.dash_cd = 0; m.dash(m.me, d); run(0.24)
func shot() -> float: m.me.cool = 0; m.me.reload = 0; m.me.ammo = 3; m.me.aim = Vector2.UP; m.bullets.clear(); m.fire(m.me); return m.bullets[0].d
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Save.d.eq = {}; Save.d.collar = {}; Save.d.skill = {}; Story.pretend(3, 5); var r: Actor; var a: Actor; var x := 0.0; m.hud.auto = true
	for k in Perks.LIST: t("picture and words of " + k, m.hud.PICS.has(k) and Art.uim.has(m.hud.PICS[k]) and m.hud.FAM.has(Perks.LIST[k][0]) and Perks.LIST[k][1].length() < 70 and not Main_has(k))
	# Instincts, each with and without
	for on in [false, true]:
		var s := " with" if on else " without"
		fresh("none", "Hot Trail" if on else ""); r = rat(Vector2(60, 0)); rush(); t("Hot Trail%s: %d" % [s, m.pools.size()], (m.pools.size() >= 3 and r.burn > 0) == on)
		fresh("none", "Close Shave" if on else ""); m.me.dash_cd = 1.5; m.kill(rat(Vector2(60, 0)), m.me, false); m.kill(rat(Vector2(300, 0)), m.me, false); t("Close Shave" + s, is_equal_approx(m.me.dash_cd, 1.0 if on else 1.5))
		fresh("none", "Held Breath" if on else ""); m.hud.auto = false; x = shot(); run(1.1); t("Held Breath" + s, is_equal_approx(shot() / x, 1.4 if on else 1.0)); m.me.vel = Vector2(90, 0); Perks.step(m, 0.02); t("gone when you walk" + s, is_equal_approx(shot() / x, 1.0)); m.hud.auto = true
		fresh("none", "Raised Hackles" if on else ""); r = rat(Vector2(50, 0)); r.push = Vector2.ZERO; m.hurt_cat(m.me, 5); t("Raised Hackles" + s, (r.push.x > 200 and r.stun > 0) == on); r.push = Vector2.ZERO; m.me.safe = 0; m.hurt_cat(m.me, 5); t("not twice" + s, r.push == Vector2.ZERO)
		fresh("none", "Magpie" if on else ""); m.drop("scrap", m.me.position, 3); run(0.8); t("Magpie%s: %.0f" % [s, m.me.shield], is_equal_approx(m.me.shield, 6.0 if on else 0.0)); m.drop("scrap", m.me.position, 25); run(0.8); t("up to 30" + s, is_equal_approx(m.me.shield, 30.0 if on else 0.0))
		fresh("none", "Snap Reload" if on else ""); m.me.ammo = 1; r = rat(Vector2(60, 0)); r.hp = 1; m.hurt_rat(r, 50, m.me, Vector2.ZERO, 0, true); t("Snap Reload" + s, (m.me.ammo == m.me.mag) == on); m.me.ammo = 1; r = rat(Vector2(60, 0)); r.hp = 1; m.hurt_rat(r, 50, m.me); t("only traps" + s, m.me.ammo == 1)
		fresh("none", "Charged Fur" if on else ""); m.core = "frost"; r = rat(Vector2(50, 0)); a = rat(Vector2(50, 200)); rush(); t("Charged Fur" + s, (Elements.info(r).s.has("frost")) == on and not Elements.info(a).s.has("frost"))
		fresh("none", "Relay" if on else ""); m.cats[1].position = m.me.position + Vector2(50, 0); for c in m.cats: c.ammo = 1
		rush(); t("Relay" + s, (m.me.ammo == m.me.mag and m.cats[1].ammo == m.cats[1].mag) == on)
	fresh("none", "Charged Fur"); rush(); t("no element, no harm", true); t("offered only with an element", not m.useful("Charged Fur")); m.spell = "fire"; t("a spell is enough", m.useful("Charged Fur"))
	fresh("none", "Hot Trail"); Perks.of(m.me).hackles = 3.0; Perks.reset(m); t("reset", Perks.mem.is_empty() and not Perks.by_trap)
	# live wires
	for mp in 5: for s in 8: fresh("wire"); m.load_map(mp); m.run_seed = s; Twist.reset(); Twist.begin(m); t("map %d seed %d: %d cables" % [mp, s, Twist.wires.size()], Twist.wires.size() == 2 and Twist.wires.all(func(w): return not m.solid(w.p, 12) and not m.solid(w.a, 12) and not m.solid(w.b, 12))); var p0: Vector2 = Twist.wires[0].p; Twist.reset(); Twist.begin(m); t("the same dice", Twist.wires[0].p == p0)
	fresh("wire"); var w: Dictionary = Twist.wires[0]; m.me.position = w.p; r = rat(Vector2(20, 0)); r.position = w.p; w.t = -2.0; t("quiet at first", not Feel.danger(m, w.p) and Orders.peril(m, w.p) == Vector2.ZERO); run(1.0); t("then it warns", Feel.danger(m, w.p) and Orders.peril(m, w.p) != Vector2.ZERO)
	m.me.hp = 5000; r.position = w.p; m.me.position = w.p; x = r.hp; run(1.2); t("rat %.0f, cat %.0f" % [x - r.hp, 5000 - m.me.hp], x - r.hp > 60 and m.me.hp < 5000 and m.me.hp > 4960); t("stunned", r.stun > 0.5); x = m.me.hp; m.me.position = w.p + Vector2(0, 260); w.t = -0.1; run(0.4); t("beside it nothing", m.me.hp == x)
	fresh("wire"); m.queue.clear(); run(2.5); t("wires do not hold up the wave", m.state != "play")
	# wanted
	fresh("wanted"); for i in 3: rat(Vector2(200 + 40 * i, 0))
	run(0.1); var g := Twist.wanted(m); t("one is marked", g != null and Twist.aim(m) == g.position and Twist.note(m).begins_with("Marked")); t("aimed at first", m.lock(m.me).distance_to(g.position) < 60 or m.dist(g.position, m.me.position) > m.reach(m.me)); x = m.drops.size(); m.kill(g, m.me, false); t("paid: %d" % Twist.paid, Twist.paid == 1 and m.drops.size() >= x + 2)
	run(1.1); t("the next one", Twist.wanted(m) != null); Twist.mark_t = 0.01; run(0.1); t("too late", Twist.paid == 0 and Twist.mark == 0); m.bag = []; Twist.paid = 4; Twist.mark_t = 0; run(0.1); m.kill(Twist.wanted(m), m.me, false); t("the fifth has armour", m.bag.size() == 1)
	run(1.2); g = Twist.wanted(m); if g: m.rats.erase(g); g.queue_free()
	run(0.1); t("one who leaves is no trouble", Twist.mark == 0)
	# searchlight
	fresh("light"); r = rat(Vector2(0, 0)); r.position = Twist.lamp; x = r.hp; m.hurt_rat(r, 100, m.me); x -= r.hp; r.position = Twist.lamp + Vector2(300, 0); var h := r.hp; m.hurt_rat(r, 100, m.me); t("40%% more: %.0f and %.0f" % [x, h - r.hp], is_equal_approx(x / (h - r.hp), 1.4)); var from := Twist.lamp; run(5); t("it moves", Twist.lamp.distance_to(from) > 60); t("a bot goes there", Twist.pull(m, m.me) != Vector2.ZERO or m.dist(m.me.position, Twist.lamp) < Twist.BEAM)
	Twist.reset(); t("all reset", Twist.wires.is_empty() and Twist.mark == 0 and Twist.paid == 0 and Twist.lamp == Vector2.INF)
	# rules and rewards
	fresh(); m.street.rule = "stubborn"; m.kills = 6; m.kill(rat(Vector2(300, 0)), m.me, false); run(0.1); t("seventh stays down", m.rats.is_empty()); var tot: int = m.total; m.kill(rat(Vector2(300, 0)), m.me, false); run(0.1); t("eighth gets up", m.rats.size() == 1 and m.total == tot + 1)
	fresh(); m.street.rule = "gulls"; m.drop("scrap", Vector2(300, 300), 3); run(7); t("still there", m.drops.reduce(func(a, d): return a + d.n, 0) == 3); run(1.3); t("gulls had it", m.drops.is_empty())
	fresh(); var k: int = m.max_traps(m.me); m.street.gift = "springs"; t("two more traps", m.max_traps(m.me) == k + 2)
	fresh(); m.me.ult = 0.1; m.street.gift = "early"; m.next_wave(); t("half an ultimate", is_equal_approx(m.me.ult, 0.6))
	# an old saved run goes on
	fresh(); m.sim = false; m.wave = 8; m.owned = {"Red Mist": 1}; m.state = "break"; m.open_break(); var o: Dictionary = Save.d.run.duplicate(true); o.erase("edition"); Save.d.run = o; Watch.resume(m); t("old run", m.owned.has("Red Mist") and m.wave == 8 and m.state == "break")
	print("perks: ", ok, " fine, ", bad, " failed"); return true
func Main_has(k: String) -> bool: return m.INSTINCTS.has(k)
