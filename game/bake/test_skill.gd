extends SceneTree
# personal upgrades: every one of the 42 does what it says; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func clean() -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.queue.clear(); Gear.hooks.clear()
func go(h: String, i := -1, k := 0) -> Actor:      # a run with one upgrade
	Save.d.xp[h] = 60 * 64; Save.d.skill = {}; Save.d.collar = {}; if i >= 0: Skill.take(m, h, i, k)
	Save.d.pair = [h, "boulder" if h != "boulder" else "rook"]; Story.leave(); m.mode = ""; m.start_run(h); m.street = {"map": 0, "rule": "", "gift": "", "boss": 0}; clean()
	for c in m.cats: c.bot = false; c.position = Vector2(800, 520)
	m.cats[1].position = Vector2(840, 560); m.boss = null; m.owned = {}; m.core = ""; return m.me
func rat(at: Vector2, kind := "runner") -> Actor:
	var r: Actor = m.spawn(kind, at); r.traits = []; r.speed = 0; r.max_hp = 1e5; r.hp = 1e5; return r
func hit(src: Actor, r: Actor, trap := false) -> float: var a := r.hp; m.hurt_rat(r, 100, src, Vector2.ZERO, 0, trap); return a - r.hp
func near(a: float, b: float) -> bool: return absf(a - b) < 0.02 * maxf(absf(b), 0.01)
func run(s: float) -> void: for i in int(s / 0.02): m.step(0.02)
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"; Story.pretend(3, 5); var c: Actor; var r: Actor; var x := 0.0; var ids := {}
	for h in Save.HEROES:
		t("three pairs " + h, Skill.LIST[h].size() == 3)
		for p in Skill.LIST[h]: for q in p: t("one id " + q[0], not ids.has(q[0])); ids[q[0]] = 1
	t("42", ids.size() == 42)
	# picking
	Save.d.skill = {}; Save.d.xp.rook = 0; Skill.take(m, "rook", 0, 1); t("closed at level 1", Save.d.skill.is_empty() and not Skill.due("rook")); Save.d.xp.rook = 60 * 4; t("open at 3", Skill.due("rook") and not Skill.open("rook", 1)); Skill.take(m, "rook", 0, 1); t("picked", not Skill.due("rook") and Save.stats("rook").reload >= 0.2); Skill.take(m, "rook", 0, 0); t("changed", Save.stats("rook").skills == ["brawl"])
	var cf := ConfigFile.new(); Save.write(cf); Save.open(cf); t("saved", Skill.picks("rook") == [0, -1, -1])
	for q in [["rook", 0, 1, "reload", 0.2], ["boulder", 2, 1, "dmg", 0.15], ["ash", 0, 0, "reload", 0.25], ["ash", 0, 1, "mag", 0.3], ["sable", 2, 1, "dmg", 0.15], ["flint", 0, 1, "trap", 0.2], ["flint", 1, 1, "ult", 0.25], ["flint", 2, 1, "crit", 0.1], ["vesper", 0, 0, "crit", 0.08]]:
		go(q[0]); x = Save.stats(q[0])[q[3]]; Skill.take(m, q[0], q[1], q[2]); t("number " + str(q), is_equal_approx(Save.stats(q[0])[q[3]] - x, q[4]))
	Watch.lent = true; t("Night Order without", Save.stats("rook").skills == []); Watch.lent = false
	# rook
	c = go("rook", 0, 0); t("brawl", near(hit(c, rat(Vector2(840, 520))), 120) and near(hit(c, rat(Vector2(960, 520))), 100))
	c = go("rook", 1, 0); c.ult = 1; m.ultimate(c); t("line", m.hold_t == 6.0); c = go("rook", 1, 1); c.hp = 10; c.ult = 1; m.ultimate(c); t("rally", near(c.hp, 10 + c.max_hp * 0.25) and m.hold_t == 4.0)
	c = go("rook", 2, 0); c.safe = 0; c.thick = false; m.hurt_cat(c, 9999); t("last", c.hp == 1 and not c.down); c.safe = 0; m.hurt_cat(c, 9999); t("once", c.down)
	c = go("rook"); x = m.power(m.cats[1]); go("rook", 2, 1); t("point", near(m.power(m.cats[1]) / x, 1.15))
	# boulder
	c = go("boulder"); c.shield = 0; for i in 600: m.tick_cat(c, 0.02)
	t("shield 40", near(c.shield, 40)); c = go("boulder", 0, 0); for i in 600: m.tick_cat(c, 0.02)
	t("thick", near(c.shield, 65)); c = go("boulder", 0, 1); c.shield = 0; c.vel = Vector2(90, 0); for i in 50: Skill.tick(m, c, 0.02)
	t("walk", near(c.shield, Quirk.BUILD / 2))
	for k in 2: c = go("boulder", 1, k); r = rat(Vector2(860, 560)); c.aim = Vector2.RIGHT; c.ult = 1; m.ultimate(c); var b: Actor = m.decoys[-1]; t("bunker %d" % k, b.hp == Quirk.bunker() * (2 if k == 0 else 1)); x = r.hp; b.t = 0.01; m.step(0.02); m.step(0.02); t("blast %d" % k, (x - r.hp > 90) == (k == 1))
	c = go("boulder"); c.safe = 0; c.shield = 0; c.vel = Vector2.ZERO; m.hurt_cat(c, 40); x = c.max_hp - c.hp; c = go("boulder", 2, 0); c.safe = 0; c.shield = 0; c.vel = Vector2.ZERO; m.hurt_cat(c, 40); t("root", near((c.max_hp - c.hp) / x, 0.75))
	# sonjimon
	c = go("sonjimon", 0, 0); t("lazy", m.calm(rat(Vector2(900, 520))) == 0.6 and m.calm(rat(Vector2(1000, 520))) == 1.0); c = go("sonjimon", 0, 1); t("wide", m.calm(rat(Vector2(1000, 520))) == 0.75)
	c = go("sonjimon", 1, 0); r = rat(Vector2(900, 520)); c.ult = 1; m.ultimate(c); t("sleep", r.nap == 6.0); c = go("sonjimon", 1, 1); r = rat(Vector2(900, 520)); c.ult = 1; m.ultimate(c); t("dream", near(hit(c, r), 140)); r.nap = 0; t("awake", near(hit(c, r), 100))
	for k in [-1, 0]: c = go("sonjimon", 2 if k == 0 else -1, 0); r = rat(Vector2(940, 520)); var r2 := rat(Vector2(975, 545)); c.aim = Vector2.RIGHT; c.ammo = 3; c.cool = 0; c.reload = 0; m.cats[1].position = Vector2(300, 300); Gear.shoot(m, c, m.muzzle(c), 1.0); for i in 40: Gear.step(m, 0.02)
	t("two", r.position.x < 860 and m.rats.all(func(a): return a.position.x < 860))
	c = go("sonjimon", 2, 1); c.hp = 20; for i in 50: Skill.tick(m, c, 0.02)
	t("sun", near(c.hp, 22.5))
	# ash
	for k in 2: c = go("ash", 1, k); c.ult = 1; m.ultimate(c); t("overclock %d" % k, c.over == [8.0, 5.0][k] and (m.cats[1].over > 0) == (k == 1))
	c = go("ash", 2, 0); c.ammo = 5; m.kill(rat(Vector2(900, 520)), c, false); t("streak", c.ammo == 7); c = go("ash", 2, 1); c.ammo = 1; c.reload = 1; m.dash(c, Vector2.LEFT); t("slide", c.ammo == c.mag and c.reload == 0)
	# sable
	for k in [-1, 0]: c = go("sable", k, 0); c.hp = 20; for i in 50: Skill.heal(m, c, 0.02)
	t("doctor", near(c.hp, 20.7))
	for k in [-1, 0]: c = go("sable", k, 1); var a: Actor = m.cats[1]; a.position = c.position; a.down = true; a.revive = 0; m.tick_cat(a, 0.1); if k < 0: x = a.revive
	t("hands", near(m.cats[1].revive / x, 2)); c = go("sable", 1, 0); x = m.power(c); c.ult = 1; m.ultimate(c); t("rush", near(m.power(c) / x, 1.3)); for i in 310: Skill.tick(m, c, 0.02)
	t("rush ends", near(m.power(c), x)); c = go("sable", 1, 1); r = rat(Vector2(880, 520)); c.ult = 1; m.ultimate(c); t("air", r.push.x > 300 and r.stun >= 1)
	c = go("sable", 2, 0); c.shield = 0; for i in 1600: Skill.heal(m, c, 0.02)
	t("over", near(c.shield, 30))
	# flint
	c = go("flint"); x = m.max_traps(c); c = go("flint", 0, 0); t("pockets", m.max_traps(c) == x + 2 and c.traps == x + 2); c = go("flint"); c.ult = 1; m.ultimate(c); x = m.traps[-1].k; var many: int = m.traps.size(); c = go("flint", 1, 0); c.ult = 1; m.ultimate(c); t("storm", near(m.traps[-1].k / x, 1.6) and m.traps.size() == many)
	c = go("flint", 2, 0); c.traps = 0; for i in 200: Skill.on_kill(m, c, true); c.traps = mini(c.traps, 3) if i < 2 else c.traps
	t("again", c.traps == m.max_traps(c)); c.traps = 0; Skill.on_kill(m, c, false); t("only traps", c.traps == 0)
	# vesper
	c = go("vesper", 0, 1); t("far", near(hit(c, rat(Vector2(1060, 520))), 120) and near(hit(c, rat(Vector2(900, 520))), 100)); for k in 2: c = go("vesper", 1, k); x = m.power(c); c.ult = 1; m.ultimate(c); t("silence %d" % k, m.still_t == [8.0, 5.0][k] and near(m.power(c) / x, [1.0, 1.3][k]))
	c = go("vesper", 2, 0); r = rat(Vector2(900, 520)); t("healthy", near(hit(c, r), 100)); r.hp = 2e4; t("finish", near(hit(c, r), 140)); c = go("vesper", 2, 1); r = rat(Vector2(900, 520)); t("first", near(hit(c, r), 130) and near(hit(c, r), 100))
	for h in Save.HEROES: for k in 2: go(h); for i in 3: Skill.take(m, h, i, k)
	print("skill: %d fine, %d failed" % [ok, bad]); quit(); return true
