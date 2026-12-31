extends SceneTree
# one habit per cat: every rule does what it says, and the old rules stay when it is off; run with tests.sh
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
	m.set_process(false); Save.mute = true; Twist.force = "none"; Story.pretend(3, 5); var c: Actor; var r: Actor; var x := 0.0
	Quirk.mode = 0; c = go("rook"); t("off: no shot factor", Quirk.shot(m, c) == 1.0); x = Save.stats("vesper").dmg; Quirk.mode = 1; t("Vesper trades 12% damage", near(x - Save.stats("vesper").dmg, 0.12))
	for h in Save.HEROES: t("short text " + h, Save.HEROES[h].passive.length() <= 45)
	# Rook
	c = go("rook"); for i in 2: r = rat(Vector2(850, 520)); r.hp = 1; m.kill(r, c, false)
	t("two close kills load", c.quirk.get("loaded", false)); r = rat(Vector2(870, 520)); var back := rat(Vector2(740, 520)); c.aim = Vector2.RIGHT; Quirk.shot(m, c); t("shoves what is in front", r.push.x > 300 and back.push.x == 0); t("used up", not c.quirk.loaded)
	c = go("rook"); for i in 2: r = rat(Vector2(1000, 520)); m.kill(r, c, false)
	t("not from afar", not c.quirk.get("loaded", false)); for i in 2: r = rat(Vector2(850, 520)); m.kill(r, c, true)
	t("not by traps", not c.quirk.get("loaded", false)); r = rat(Vector2(850, 520)); m.kill(r, c, false); run(Quirk.ROW + 0.2); r = rat(Vector2(850, 520)); m.kill(r, c, false); t("too slow", not c.quirk.get("loaded", false))
	# Boulder
	c = go("boulder"); run(5); r = rat(Vector2(850, 520)); x = r.hp; c.safe = 0; c.thick = false; m.hurt_cat(c, 200); t("a full shield bursts", r.hp < x and r.push.x > 200 and r.stun > 0); x = r.hp; c.shield = 5; c.safe = 0; m.hurt_cat(c, 20); t("a thin one does not", r.hp == x)
	# Ash
	c = go("ash"); x = Skill.pace(m, c); for i in 4: rat(Vector2(830 + i * 18, 520)); c.ammo = 0; c.reload = 1.0
	m.dash(c, Vector2.RIGHT); run(0.3); t("passes %d rats" % c.quirk.surge, c.quirk.surge >= 3); t("reloaded", c.reload <= 0 and c.ammo >= c.mag * 0.6); t("faster", Quirk.pace(c) >= 1.29); run(4.2); t("for a while", Quirk.pace(c) == 1.0)
	c = go("ash"); rat(Vector2(1100, 520)); c.ammo = 0; c.reload = 1.0; m.dash(c, Vector2.RIGHT); run(0.3); t("an empty dash does nothing", c.quirk.get("surge", 0) == 0 and c.reload > 0)
	c = go("rook"); rat(Vector2(840, 520)); m.dash(c, Vector2.RIGHT); run(0.3); t("only Ash", Quirk.pace(c) == 1.0)
	# Sable
	c = go("sable"); r = rat(Vector2(860, 520)); c.hp = 30; m.dash(c, Vector2.RIGHT); run(0.4); t("the dash leaves a strip of %d" % Quirk.strips.size(), Quirk.strips.size() >= 3); c.position = Quirk.strips[0].p; x = c.hp; run(1); t("heals %.1f in 1 s" % (c.hp - x), absf(c.hp - x - Quirk.CURE - 0.35) < 0.4); t("slows", r.slow > 0); run(4); t("gone", Quirk.strips.is_empty())
	# Flint
	c = go("flint"); rat(Vector2(300, 300)); for i in 3: m.set_trap(c, Vector2(800 + i * 70, 600), false, true)
	m.set_trap(c, Vector2(1000, 420), false, true); var spots: Array = m.traps.map(func(q): return q.p); m.spring(m.traps[0], null); run(1.7); t("a chain of three, the far one stays: %d %s %s" % [m.traps.size(), spots, Quirk.n], m.traps.size() == 1 and Quirk.n.get("flint", 0) >= 2)
	c = go("flint"); rat(Vector2(300, 300)); r = rat(Vector2(830, 600)); run(0.04); m.trap_kind = "glue"; Arsenal.place(m, c, Vector2(800, 600), false); Arsenal.own[0].t = 0.1; x = r.hp; run(0.3); t("other traps end with a bang %s %s %s" % [x - r.hp, Arsenal.own.size(), Quirk.n], x - r.hp > 30 and Arsenal.own.is_empty()); m.trap_kind = "snap"
	c = go("rook"); r = rat(Vector2(830, 600)); run(0.04); m.trap_kind = "glue"; Arsenal.place(m, c, Vector2(800, 600), false); Arsenal.own[0].t = 0.1; x = r.hp; run(0.3); t("only his %s" % (x - r.hp), x - r.hp < 20); m.trap_kind = "snap"
	# Vesper
	c = go("vesper"); m.arm(c, "railgun"); c.aim = Vector2.RIGHT; c.st.crit = 0.0; var row := []; for i in 3: row.append(rat(Vector2(880 + i * 50, 512)))
	c.cool = 0; m.fire(c); var plain: Array = row.map(func(q): return 1e5 - q.hp); for q in row: q.hp = 1e5; q.position.y = 512
	for i in 60: Quirk.tick(m, c, 0.02)
	t("ready", Quirk.held(c)); c.cool = 0; m.fire(c); var lost: Array = row.map(func(q): return 1e5 - q.hp); t("harder with every rat %s %s" % [plain, lost], near(lost[0], plain[0] * Quirk.HARD) and near(lost[2], lost[0] * 1.5)); t("used up", not Quirk.held(c))
	for i in 20: Quirk.tick(m, c, 0.02)
	c.cool = 0; t("not at once again", Quirk.shot(m, c) == 1.0)
	Quirk.mode = 2; print("%d fine, %d FAILED" % [ok, bad]); quit(1 if bad else 0); return true
