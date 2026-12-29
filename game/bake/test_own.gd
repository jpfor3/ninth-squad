extends SceneTree
# the seven own guns: tricks, who may hold them, resets; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func clean() -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.queue.clear(); m.bullets.clear(); m.pools.clear(); Gear.hooks.clear()
func go(h: String, k := "", skill := -1, pick := 0) -> Actor:
	Save.d.own = [h]; Save.d.gun = {h: k if k else Arsenal.own_gun(h)}; Save.d.xp[h] = 60 * 64; Save.d.skill = {}; Save.d.collar = {}; Save.d.eq = {}; if skill >= 0: Skill.take(m, h, skill, pick)
	Save.d.pair = [h, "boulder" if h != "boulder" else "rook"]; Story.leave(); m.mode = ""; m.start_run(h); m.street = {"map": 0, "rule": "", "gift": "", "boss": 0}; clean(); m.core = ""; m.owned = {}; m.boss = null
	for c in m.cats: c.bot = false; c.position = Vector2(800, 520); c.st.crit = 0.0
	m.cats[1].position = Vector2(700, 560); m.me.aim = Vector2.RIGHT; Arsenal.reset(m); return m.me
func rat(at: Vector2, kind := "runner", hp := 1e5) -> Actor: var r: Actor = m.spawn(kind, at); r.traits = []; r.speed = 0; r.max_hp = hp; r.hp = hp; return r
func shoot(c: Actor) -> void: c.cool = 0; c.reload = 0; m.fire(c)
func fly(s := 0.6) -> void: for i in int(s / 0.02): Arsenal.step(m, 0.02); Gear.step(m, 0.02); m.tick_bullets(0.02)
func marks(k: String) -> int: return m.bullets.filter(func(b): return b.get("sig", "") == k).size()
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"; Story.pretend(3, 5); var c: Actor; var r: Actor; var x := 0.0
	# who may hold one
	for h in Save.HEROES:
		var k := Arsenal.own_gun(h); t("gun of " + h, k != "" and Arsenal.base(k) == Save.HEROES[h].gun); Save.d.gun = {h: k}; Save.d.own = []; t("not earned " + h, Save.gun(h) == Save.HEROES[h].gun); Save.d.own = [h]; t("earned " + h, Save.gun(h) == k)
		for o in Save.HEROES: if o != h: Save.d.gun[o] = k; Save.d.own = [h, o]; t("%s never holds %s" % [o, k], Save.gun(o) == Save.HEROES[o].gun); c = Save.build(o); t("built without", c.gun == Save.HEROES[o].gun); c.free()
		Watch.lent = true; t("Night Order " + h, Save.gun(h) == Save.HEROES[h].gun); Watch.lent = false
	Save.d.gun = {"rook": "no_such_gun"}; t("unknown gun", Save.gun("rook") == "shotgun"); Save.d.gun = {"rook": "nailer"}; t("common gun stays", Save.gun("rook") == "nailer")
	c = go("rook"); m.arm(c, "cold_case"); t("arm refuses", c.gun == "shotgun"); m.arm(c, "last_word"); t("arm allows", c.gun == "last_word"); c.gun = "cold_case"; Signature.back(m, c, true); shoot(c); t("a wrong gun is only its base", c.ammo == c.mag - 1 and not Signature.mine(c))
	var handed := false; m.wave = 9; for i in 300: if Arsenal.GUNS[Arsenal.roll(m).gun].has("own") or Arsenal.GUNS[Watch.order(i).gun].has("own"): handed = true
	c = go("rook"); for i in 60: if Arsenal.roll(m).gun == "shotgun": handed = true
	t("never offered", not handed); m.mode = "day"; m.start_run(Watch.order(Watch.day()).cats[0]); t("Night Order starts without", m.cats.all(func(a): return not Signature.mine(a))); m.mode = ""; Watch.lent = false
	# saved run
	var sim: bool = m.sim; m.sim = false; c = go("rook"); c.ammo = 3; Watch.keep(m); Watch.resume(m); t("resumed", m.me.gun == "last_word" and m.me.ammo == m.me.mag); Watch.keep(m); Save.d.own = []; Watch.resume(m); t("resumed without the right", m.me.gun == "shotgun"); m.sim = sim; Save.d.run = {}
	# Last Word
	c = go("rook"); shoot(c); t("eight pellets", m.bullets.size() == 8 and marks("throw") == 0); m.bullets.clear(); c.ammo = 1; r = rat(Vector2(880, 520)); var sh := rat(Vector2(880, 545), "shield"); sh.aim = Vector2.LEFT; shoot(c); t("sixteen, wide", marks("throw") == 16 and m.bullets.map(func(b): return absf(b.v.angle())).max() > 0.45); t("then reloads", c.reload > 0); fly(0.4)
	t("throws: %.0f" % r.push.x, r.push.x > 400 and r.push.x < 800); t("shields less", sh.push.x > 100 and sh.push.x < 400); c.ammo = c.mag; m.bullets.clear(); shoot(c); t("back to normal", marks("throw") == 0)
	c = go("rook", "shotgun"); c.ammo = 1; shoot(c); t("a normal shotgun does not", m.bullets.size() == 8)
	c = go("rook"); m.owned = {"Empty Chamber": 1}; c.ammo = 1; shoot(c); var ds: Array = m.bullets.map(func(b): return b.d); t("only half of it tripled", ds.count(ds.max()) == 8 and near(ds.max() / ds.min(), 3))
	# Eleven Days
	c = go("boulder"); for i in 3: shoot(c); t("shot %d" % (i + 1), marks("split") == (1 if i == 2 else 0)); m.bullets.clear()
	c = go("boulder"); r = rat(Vector2(900, 520)); var far := rat(Vector2(985, 520)); for i in 2: shoot(c)
	fly(1.0); x = far.hp; shoot(c); var most := 0; var booms := 0; for i in 60: var s0: int = Signature.small.size(); fly(0.02); most = maxi(most, Signature.small.size()); booms += maxi(0, s0 - Signature.small.size())
	t("three small ones, once: %d" % booms, most == 3 and booms == 3 and Signature.small.is_empty()); t("reach the rat behind", far.hp < x)
	c = go("boulder"); for i in 3: shoot(c)
	fly(1.5); t("into nothing", Signature.small.is_empty() and m.bullets.is_empty())
	# Slow Sunday
	for q in [["slow_sunday", -1, Signature.DOZE], ["slow_sunday", 1, Signature.DOZE * 1.5], ["harpoon", -1, 0.0]]:
		c = go("sonjimon", q[0], q[1], 0); r = rat(Vector2(930, 520)); shoot(c); var top := 0.0; for i in 50: fly(0.02); top = maxf(top, r.nap)
		t("sleep %s: %.1f" % [str(q), top], near(top, q[2]) and m.dist(r.position, c.position) < 60)
	c = go("sonjimon"); r = rat(Vector2(930, 520), "runner", 5); var side: Array = [rat(Vector2(955, 535)), rat(Vector2(950, 500)), rat(Vector2(965, 545)), rat(Vector2(940, 545), "brute")]; shoot(c); fly(0.4); t("small ones beside a dead one doze", side.filter(func(a): return a.nap > 0).size() == 3 and side[3].nap <= 0); var d0: float = side[0].hp; m.hurt_rat(side[0], 10, null); t("sleepers take more", near(d0 - side[0].hp, 10 * Signature.DREAM))
	c = go("sonjimon"); r = rat(Vector2(880, 520)); r.nap = 5; r.stun = 5; var up := rat(Vector2(960, 520)); t("aims at the one awake", m.lock(c).x > 950); shoot(c); fly(0.3); t("hook flies over a sleeper", r.hp == 1e5 and up.hp < 1e5); up.nap = 5; up.stun = 5; Gear.hooks.clear(); x = r.hp + up.hp; shoot(c); fly(0.3); t("only sleepers left", r.hp + up.hp < x)
	Story.pretend(3, 5); m.sim_with = PackedStringArray(["cold_case"]); m.give(); t("test link brings its cat", Save.pair(false)[0] == "vesper" and Save.gun("vesper") == "cold_case"); m.sim_with = PackedStringArray([])
	c = go("sonjimon"); r = rat(Vector2(930, 520), "brute"); shoot(c); fly(1.0); t("brutes stay awake", r.nap <= 0); c = go("sonjimon"); r = rat(Vector2(930, 520)); shoot(c); fly(0.12); r.dead = true; m.rats.erase(r); r.free(); fly(0.6); t("rat gone on the rope", Gear.hooks.is_empty())
	# Night Shift
	for q in [["smg", 0.0], ["night_shift", 1.0]]:
		c = go("ash", q[0]); var shots := 0; for i in 240: c.cool -= 1 / 60.0; c.ammo = 20; var a := c.ammo; m.fire(c); shots += a - c.ammo; Signature.step(m, 1 / 60.0); if i == 119: shots = 0
		if q[1] == 0.0: x = shots
		else: t("50%% faster when hot: %.0f to %d" % [x, shots], shots > x * 1.4 and shots < x * 1.56); t("hot", Signature.of(m, c).heat == 1.0)
	for i in 20: c.cool -= 0.02; Signature.step(m, 0.02)
	t("cold after letting go", Signature.of(m, c).heat < 0.05); Signature.of(m, c).heat = 1.0; c.cool = 0.05; c.reload = 1.0; for i in 13: Signature.step(m, 0.02)
	t("cold after reloading", Signature.of(m, c).heat < 0.01)
	# House Call
	c = go("sable"); var p: Actor = m.cats[1]; p.position = Vector2(60, 60); p.hp = 20; p.shield = 0; r = rat(Vector2(860, 510)); rat(Vector2(865, 525)); for i in 200: c.ammo = 40; shoot(c); Signature.step(m, 0.02)
	x = p.hp - 20; t("heals from afar, capped: %.1f in 4 s" % x, x > Signature.CARE * 4 - 1 and x < Signature.CARE * 5 + 1); p.hp = p.max_hp; p.shield = 0; c.hp = c.max_hp; for i in 600: c.ammo = 40; shoot(c); Signature.step(m, 0.02)
	t("nobody hurt: a thin shield", near(p.shield, 15) and p.hp == p.max_hp); Signature.step(m, 1.0); shoot(c); t("nothing wasted", Signature.of(m, c).bank == Signature.CARE); c.hp = 30; shoot(c); t("then herself", c.hp > 30); p.down = true; p.hp = 0; c.hp = c.max_hp; shoot(c); t("a fallen partner is not healed", p.hp == 0)
	m.cats.erase(p); c.hp = 30; shoot(c); t("alone", c.hp > 30); c.hp = c.max_hp; shoot(c); t("alone and healthy", c.hp == c.max_hp); m.cats.append(p)
	c = go("sable"); p = m.cats[1]; p.hp = 20; m.rats.clear(); shoot(c); t("a miss heals nobody", p.hp == 20)
	# Number Nine
	c = go("flint"); for i in 18: m.bullets.clear(); c.ammo = 9; shoot(c); t("shot nine %d" % i, marks("nine") == (1 if i % 9 == 8 else 0))
	c = go("flint"); r = rat(Vector2(880, 520)); var by := rat(Vector2(905, 540)); for i in 8: shoot(c); fly(0.3)
	t("one rat at a time", by.hp == 1e5); shoot(c); x = Signature.of(m, c).n; fly(0.3); t("the ninth takes its neighbour", by.hp < 1e5); fly(1.0); t("and counts as one shot", Signature.of(m, c).n == x and m.bullets.is_empty())
	# Cold Case
	c = go("vesper"); rat(Vector2(900, 520), "runner", 5); shoot(c); t("round back", c.ammo == c.mag); for i in 6: rat(Vector2(860 + i * 20, 520), "runner", 5)
	c.ammo = 3; shoot(c); t("one round for a crowd", c.ammo == 3); m.rats.clear(); shoot(c); t("a miss costs one", c.ammo == 2)
	c = go("vesper"); m.owned = {"Empty Chamber": 1}; var fired := 0; var trip := 0; while c.reload <= 0 and fired < 50:
		r = rat(Vector2(900, 520), "runner", 5); var big := rat(Vector2(960, 520)); c.cool = 0; m.fire(c); fired += 1; if 1e5 - big.hp > 200: trip += 1
		m.rats.clear()
	t("ends: %d shots" % fired, fired == c.mag * 2 and trip == 1); m.owned = {}; Signature.step(m, 0.02); t("fresh after reloading", Signature.of(m, c).back == 0)
	c = go("vesper", "railgun"); rat(Vector2(900, 520), "runner", 5); shoot(c); t("a normal railgun does not", c.ammo == c.mag - 1); c = go("vesper", "", 2, 1); r = rat(Vector2(900, 520)); shoot(c); x = 1e5 - r.hp; shoot(c); t("First Shot still works", near(x / (1e5 - r.hp - x), 1.3))
	# resets and leaks
	c = go("flint"); for i in 8: shoot(c)
	t("loaded", Signature.share(m, c) == 1.0); m.next_wave(); t("new wave", Signature.share(m, c) == 0.0); for i in 8: shoot(c)
	m.arm(c, "pistols"); m.arm(c, "number_nine"); Signature.of(m, c); m.start_run("flint"); t("new run", Signature.mem.is_empty() and Signature.small.is_empty())
	c = go("boulder"); Save.d.own = ["boulder", "rook"]; m.arm(m.cats[1], "last_word"); shoot(c); shoot(c); t("cats count for themselves", Signature.of(m, m.cats[1]).n == 0 and Signature.of(m, c).n == 2)
	# everybody plays a while as a bot with a core
	for h in Save.HEROES: for el in ["fire", "gravity"]:
		c = go(h); m.core = el; for a in m.cats: a.bot = true; a.max_hp = 1e6; a.hp = 1e6
		for i in 30: m.queue.append(["runner", "shield", "trooper"][i % 3])
		m.spawn_t = 0; for i in 500: m.step(0.03); if m.state != "play": break
		t("bot %s %s fires: %d" % [h, el, Signature.of(m, m.me).n if m.state == "play" else 1], m.kills > 0)
	print("own: %d fine, %d failed" % [ok, bad]); quit(); return true
func near(a: float, b: float) -> bool: return absf(a - b) < 0.03 * maxf(absf(b), 0.01)
