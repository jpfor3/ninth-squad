extends SceneTree
# what reacts on the streets: barrels, train, puddles, gates, spikes, third rail; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func run(s: float) -> void: for i in int(round(s / 0.02)): if m.state == "play": m.step(0.02)
func go(map := 0, w := 1) -> void:
	Story.leave(); m.mode = ""; m.start_run("rook"); m.street.map = map; m.wave = w; m.load_map(map); clean(); m.step(0.02)
func clean() -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.boss = null; m.queue.clear(); m.queue.append("runner"); m.spawn_t = 1e9; m.core = ""; m.spell = ""; m.pools.clear()
	for c in m.cats: c.bot = false; c.max_hp = 1e6; c.hp = 1e6; c.safe = 0; c.position = Vector2(60, 300)
func rat(k: String, p: Vector2, hp := 1e6) -> Actor: var r: Actor = m.spawn(k, p); r.traits = []; r.speed = 0; r.t = 1e9; r.max_hp = hp; r.hp = hp; return r
func hurt(a: Actor) -> bool: return a.hp < a.max_hp
func pellet(p: Vector2, d := 30.0) -> void: m.bullets.append({"p": p, "v": Vector2(1, 0), "l": 50.0, "d": d, "by": m.me, "k": "pellet", "o": p})
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"
	places(); barrels(); train(); water(); citadel(); rails(); words(); missions()
	print("%d fine, %d FAILED" % [ok, bad]); quit(); return true
func places() -> void:      # nothing stands in a wall, every lever can be reached
	for i in 5:
		go(i); var f: PackedInt32Array = m.fill(PackedInt32Array(), [m.start_at]); var all: Array = Street.kegs.map(func(k): return k.p) + Street.levers.map(func(l): return l.p)
		for p in all: t("map %d %s free" % [i, p], not m.solid(p, 10) and f[int(p.x / m.CELL) + int(p.y / m.CELL) * m.GW] < 9000)
		for l in Street.levers: t("map %d lever away from spots" % i, [Story.W, Story.E, Story.N, Story.S].all(func(q): return m.dist(q, l.p) > 90))
		for k in Street.kegs: t("map %d barrel away from spots" % i, [Story.W, Story.E, Story.N, Story.S].all(func(q): return m.dist(q, k.p) > 62 + Street.BANG))
	t("counts", Street.KEGS[0].size() == 6 and Street.levers.size() == 1)
func barrels() -> void:
	go(); var k: Dictionary = Street.kegs[0]; var p: Vector2 = k.p; var r := rat("runner", p + Vector2(50, 0)); var far := rat("runner", p + Vector2(140, 0)); m.me.position = p + Vector2(0, 40)
	pellet(p + Vector2(0, -17)); run(0.04); t("one pellet does not light it", k.lit <= 0 and m.bullets.is_empty()); pellet(p + Vector2(0, -17)); run(0.04); t("two do", k.lit > 1)
	t("announced", Feel.danger(m, m.me.position) and not Feel.danger(m, p + Vector2(200, 0))); run(0.9); t("waits", not hurt(r)); run(0.3); t("explodes", hurt(r) and hurt(m.me) and not hurt(far) and k.gone > 40 and not k.node.visible)
	m.me.position = Vector2(60, 300); clean(); run(45.5); t("a new one", k.gone <= 0 and k.node.visible and k.hp == 45)
	Street.kegs[1].p = p + Vector2(80, 0); Street.light(m, k, 0.1, null); run(0.14); t("a chain", Street.kegs[1].lit > 0.6); go(); k = Street.kegs[0]
	m.pools.append({"p": k.p + Vector2(20, 0), "r": 30.0, "t": 3.0, "src": m.me}); run(0.04); t("fire lights it", k.lit > 0); go(); k = Street.kegs[0]
	Street.beam(m, m.me, k.p + Vector2(-90, 0), k.p + Vector2(90, 0), 60); t("a beam too", k.lit > 0); go(); k = Street.kegs[0]
	m.me.position = k.p + Vector2(130, 0); for i in 2: rat("runner", k.p + Vector2(-20 - i * 14, 10))
	t("two rats are not worth it", Street.mark(m, m.me) == Vector2.ZERO); rat("runner", k.p + Vector2(-20, -20)); t("three are", m.lock(m.me).distance_to(k.p) < 20)
	m.cats[-1].position = k.p + Vector2(-60, 0); t("not beside a cat", Street.mark(m, m.me) == Vector2.ZERO); r = rat("runner", k.p); run(0.02); t("nobody stands in it", m.dist(r.position, k.p) > 10)
func train() -> void:
	go(1, 3); var l: Dictionary = Street.levers[0]; Street.next = 1e9; m.me.position = l.p + Vector2(10, 5); run(0.3); t("not at once", Street.train.is_empty()); run(0.3); t("the lever calls it", not Street.train.is_empty() and l.cd > 27)
	m.me.position = Vector2(700, 590); m.cats[-1].position = Vector2(700, 520); var r := rat("runner", Vector2(500, 590)); var b := rat("runner", Vector2(500, 650)); t("announced", Feel.danger(m, m.me.position) and not Feel.danger(m, m.cats[-1].position)); run(2.2); t("two seconds to leave", not hurt(m.me) and not hurt(r))
	run(3.4); t("runs over cats and rats", hurt(m.me) and hurt(r) and not hurt(b) and not hurt(m.cats[-1])); t("a cat once", m.me.max_hp - m.me.hp < 26.0 * 1.13); t("and is gone", Street.train.is_empty() and Street.lights.all(func(s): return is_instance_valid(s)))
	m.me.position = l.p + Vector2(10, 5); run(1); t("once in a while", Street.train.is_empty()); m.me.position = Vector2(60, 300); run(26); pellet(l.p + Vector2(0, -28), 14); run(0.04); t("a stray pellet does nothing", Street.train.is_empty()); pellet(l.p + Vector2(0, -28), 70); run(0.04); t("a real shot does", not Street.train.is_empty())
	go(1, 3); var a: Array = []; for i in 4: rat("runner", Vector2(300 + 40 * i, 700))
	for s in 2: m.run_seed = 77; Street.wave = -1; run(0.02); a.append(Street.next)
	t("the same for everybody", a[0] == a[1] and a[0] > 7.5 and a[0] < 18); run(a[0] + 0.1); t("comes by itself", not Street.train.is_empty())
	go(1, 3); var c := Conductor.new(); c.start(1.0); m.put_boss(c); t("the Conductor has his own", Street.busy(m) and not Street.ready(m, Street.levers[0]))
	go(1, 3); m.cats[-1].bot = true; m.cats[-1].position = Vector2(700, 585); Street.call_train(m, null); run(5.5); t("a bot leaves the track", not hurt(m.cats[-1]))
	Story.now = {"id": "x", "kind": "guard", "map": 1}; Story.spots.clear(); var q := Actor.new().setup("cart", 100, 0, 10); q.position = Vector2(800, 580); Story.cart = q; t("not over a cart", Street.busy(m)); q.position.y = 500; t("free again", not Street.busy(m)); Story.cart = null; q.free(); Story.leave()
func water() -> void:
	go(2, 4); var q: Dictionary = Street.pools[0]; var l: Dictionary = Street.levers[0]; var r := rat("runner", q.p + Vector2(30, 0)); var o := rat("runner", q.p + Vector2(0, 90)); m.cats[-1].position = q.p; Street.pull(m, l, m.me); run(0.04)
	t("the fuse box shocks", hurt(r) and r.stun > 0.5 and not hurt(o)); t("never the cats", not hurt(m.cats[-1])); go(2, 4); q = Street.pools[0]
	r = rat("runner", q.p); o = rat("runner", q.p + Vector2(60, 0)); m.cats[-1].position = Vector2(60, 300); Elements.apply(m, r, "storm", m.me, 0.3); run(0.04); t("storm shocks the puddle", hurt(o)); var h: float = o.hp; Elements.apply(m, r, "storm", m.me, 0.1); run(0.04); t("not all the time", o.hp == h)
	go(2, 4); q = Street.pools[1]; r = rat("runner", q.p + Vector2(60, 0)); Arsenal.links.append({"a": q.p, "b": q.p, "t": {"by": m.me}, "r": 1.0}); Street.tick_pools(m, 0.02); t("a shock post too", hurt(r))
	go(2, 4); q = Street.pools[0]; r = rat("runner", q.p + Vector2(30, 0)); Elements.apply(m, r, "frost", m.me, 0.2); r.stun = 0; run(0.04); t("frost makes ice", q.ice > 6 and r.stun > 0.5 and r.slow > 0); r.stun = 0; run(0.2); t("slips once", r.stun <= 0)
	Elements.apply(m, r, "storm", m.me, 0.2); run(0.04); t("ice does not conduct", not hurt(r)); run(7); t("it melts", q.ice <= 0 and q.cold > 0)
	go(2, 4); q = Street.pools[0]; var s := rat("sparker", q.p); s.ult = 50; r = rat("runner", q.p + Vector2(40, 0)); m.me.position = q.p + Vector2(-40, 0); run(0.1); t("a Sparker warns", q.warn > 1 and Feel.danger(m, m.me.position) and not hurt(m.me)); run(1.3); t("then strikes", hurt(m.me) and hurt(r) and not hurt(s))
	go(2, 4); q = Street.pools[0]; s = rat("sparker", q.p); m.me.position = q.p + Vector2(-40, 0); run(0.2); s.stun = 2; run(1.5); t("stop him first", not hurt(m.me))
	Street.wet(q.p + Vector2(q.r + 30, 0), 40, "frost", m.me); t("a spell reaches the edge", q.want == "frost")
func citadel() -> void:
	go(3, 5); var q: Dictionary = Street.gates[0]; var walls: int = m.rects.size(); var free: int = m.blocked.count(1); var r := rat("runner", Vector2(800, 196)); m.me.position = Vector2(760, 200); var out := rat("runner", Vector2(800, 60)); out.speed = 90
	Street.pull(m, Street.levers[0], m.me); t("announced", Feel.danger(m, m.me.position) and not hurt(r)); run(1.0); t("shut", q.shut > 0 and m.rects.size() == walls + 1 and m.blocked.count(1) > free); t("hurts who stands in it", hurt(r) and hurt(m.me) and m.me.position.y > 206)
	t("no way through", not m.clear_shot(Vector2(800, 100), Vector2(800, 300))); t("rats take other ways", range(40).all(func(_i): return m.gate()[0] != m.gates[2][0])); run(6); t("rats wait behind it", out.position.y < 200 and out.position.y > 100)
	run(3); t("open again", m.rects.size() == walls and m.blocked.count(1) == free and q.up < 1); run(2); t("rats go on", out.position.y > 220); t("all four entrances", Street.open(m).size() == 4)
	m.wave = 5; m.load_map(3); Street.close(m, Street.gates[1]); m.load_map(3); t("a new map is clean", m.rects.size() == walls and m.blocked.count(1) == free)
	go(3, 5); var g: Dictionary = Street.grates[0]; r = rat("runner", g.p); m.me.position = g.p + Vector2(20, 0); run(3.7); t("quiet", not Feel.danger(m, m.me.position) and not hurt(r)); run(0.6); t("red first", Feel.danger(m, m.me.position) and not hurt(m.me)); run(0.8); t("then spikes", hurt(r) and hurt(m.me)); var h: float = r.hp; run(0.4); t("once", r.hp == h); run(5); t("in a rhythm", r.hp < h)
	var b := Boss.new().start(1.0); m.put_boss(b); b.position = Vector2(1400, 600); h = m.me.hp; run(0.1); t("they rest while a boss is here", Street.grates.all(func(e): return Street.phase(e) == 0)); b.queue_free()
	go(3, 5); m.cats[-1].bot = true; m.me.position = Vector2(800, 500); m.cats[-1].position = Vector2(515, 392); rat("runner", Vector2(100, 700)); m.cats[-1].speed = 100; Street.clock = 3.7; run(1.8); t("a bot leaves the plate", not hurt(m.cats[-1]))
func rails() -> void:
	go(4, 5); var r := rat("runner", Vector2(500, 470)); var o := rat("runner", Vector2(500, 530)); m.me.position = Vector2(700, 590); m.cats[-1].position = Vector2(700, 530); Street.pull(m, Street.levers[0], m.me); run(1.3); t("announced", Feel.danger(m, m.me.position) and not hurt(m.me) and not hurt(r)); t("safe between the tracks", not Feel.danger(m, m.cats[-1].position))
	run(0.3); t("live", hurt(m.me) and hurt(r) and r.stun > 0 and not hurt(o) and not hurt(m.cats[-1])); run(5); var h: float = r.hp; run(1); t("over", r.hp == h and not Feel.danger(m, m.me.position))
	go(4, 5); var c := Conductor.new(); c.start(1.0); m.put_boss(c); t("not with the Conductor", not Street.ready(m, Street.levers[0]))
func words() -> void:      # explained once, in few words
	go(); Save.d.taught = ["move", "gun", "dash", "trap", "ult"]; m.hud.ban = {}; m.intro_t = -1; m.me.position = Street.kegs[0].p + Vector2(60, 0); Street.explain(m); t("explained", m.hud.ban.get("a", "") == "Fuel barrels"); m.hud.ban = {}; Street.explain(m); t("once", m.hud.ban.is_empty())
	for k in Street.TEACH: t("short: " + k, Street.TEACH[k][1].length() < 76 and "!" not in Street.TEACH[k][1])
	for k in ["fuse", "lever", "crossing", "freight", "current", "gate", "spikes"]: t("sound " + k, m.sounds.get(k) != null)
	m.sim = true; go(1, 3); m.cats[-1].bot = true; m.me.bot = true; m.sim = false; m.me.position = Street.levers[0].p; run(1); t("the partner leaves levers alone", Street.levers[0].cd <= 0)
func missions() -> void:      # goals can always be reached, with a gate shut as well
	go(1); m.me.position = Vector2(822, 60); var late: Actor = rat("trooper", Vector2(822, -69)); late.speed = 60
	for i in 100:
		m.me.position = Vector2(822, 60); m.me.hp = m.me.max_hp; m.tick_rat(late, 0.02)
	t("a trooper outside the entrance walks in", late.position.y > 4)
	var all: Array = []; for c in 5: for i in 6: all.append([c, i])
	for q in all:
		Story.pretend(q[0], q[1]); Story.begin(m, q[0], q[1]); if m.state == "talk": m.start_run(m.hero)
		var id: String = Story.now.id; var goals: Array = Story.spots.map(func(s): return s.p); if Story.now.kind in ["carry", "escort"]: goals.append(Story.home)
		for e in Street.gates: Street.close(m, e)
		var f: PackedInt32Array = m.fill(PackedInt32Array(), [m.cats[0].position])
		for p in goals:
			t("%s goal %s reached" % [id, p], f[int(p.x / m.CELL) + int(p.y / m.CELL) * m.GW] < 9000)
			for l in Street.levers: t("%s goal away from the lever" % id, m.dist(l.p, p) > 50)
			for k in Street.kegs: if m.dist(k.p, p) < Street.BANG: t("%s goal %s beside a barrel" % [id, p], false)
			if m.here == 1 and Story.now.kind != "boss": t("%s goal off the track" % id, absf(p.y - Street.ROW) > Street.HALF + 10)
		Story.leave()
