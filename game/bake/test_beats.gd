extends SceneTree
# the shapes of the maps and everything content/beats.gd adds to missions; run with tests.sh
var ok := 0; var bad := 0; var m
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func clean() -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.queue.clear()
func strong() -> void: for x in m.cats: x.bot = false; x.max_hp = 1e6; x.hp = 1e6
func story(id: String) -> void: var c := int(id[0]) - 1; var k := int(id[2]) - 1; Story.pretend(c, k); Save.d.pair = ["rook", "boulder"]; Story.leave(); m.mode = ""; Story.begin(m, c, k); strong()
func job(h: String, i: int) -> void: Jobs.pretend(h, i); Jobs.begin(m, h, i); strong()
func calm(s: float) -> void: for i in int(s / 0.05): if m.state == "play": clean(); m.step(0.05)
func all_to(p: Vector2) -> void: for c in m.cats: c.position = p
func _init() -> void: go.call_deferred()
func go() -> void:
	m = load("res://main.tscn").instantiate(); root.add_child(m); await process_frame; m.set_process(false); Save.mute = true; Twist.force = "none"
	maps(); parts(); pieces(); tricks()
	print("beats: %d fine, %d failed" % [ok, bad]); quit()
func lift() -> void: for i in 40: Street.step(m, 0.05)
func maps() -> void:
	Story.leave()
	for i in Maps.LIST.size():
		m.load_map(i); var f: PackedInt32Array = m.fill(PackedInt32Array(), [m.start_at]); var n: String = Maps.LIST[i].name
		t(n + " start is free", not m.solid(m.start_at, 14))
		for g in m.gates: var p: Vector2 = g[0].clamp(Vector2(13, 13), Vector2(1587, 987)); t("%s entrance %s" % [n, p], f[int(p.x / 25) + int(p.y / 25) * 64] < 9000)
		for l in Street.levers: t("%s lever %s" % [n, l.k], range(0, 360, 30).any(func(a): var q: Vector2 = l.p + Vector2.from_angle(deg_to_rad(a)) * 32; return not m.solid(q, 10) and f[int(q.x / 25) + int(q.y / 25) * 64] < 9000))
		var lost := 0; for k in 64 * 40: if not m.blocked[k] and f[k] > 9000: lost += 1
		t("%s has no closed room: %d" % [n, lost], lost < 8)
	m.load_map(1); var a: PackedInt32Array = m.fill(PackedInt32Array(), [Vector2(800, 270)]); t("lanes are long: %d" % a[32 + 30 * 64], a[32 + 30 * 64] > 34)
	# the crane
	Story.leave(); m.mode = ""; m.start_run("rook"); m.street = {"map": 2, "rule": "", "gift": "", "boss": 0}; m.load_map(2); m.state = "play"; strong(); all_to(Vector2(300, 520)); var l: Dictionary = Street.levers.filter(func(q): return q.k == "crane")[0]
	t("wall up", m.solid(Vector2(760, 418), 4) and not m.solid(Vector2(760, 598), 4)); Street.pull(m, l, m.me); lift(); t("wall down", not m.solid(Vector2(760, 418), 4) and m.solid(Vector2(760, 598), 4)); l.cd = 0; Street.pull(m, l, m.me); lift(); t("and up again", m.solid(Vector2(760, 418), 4) and not m.solid(Vector2(760, 598), 4))
	Story.pretend(4, 5); Story.begin(m, 4, 5); t("the Conductor has free tracks", Maps.props(4) == Maps.LIST[4].open)
## every further part can be reached and leads to the end
func parts() -> void:
	for c in 6: for k in 6:
		var id := Story.id(c, k); if not Story.CH[c].missions[k].has("then"): continue
		story(id); var n: int = Story.now.then.size(); var cats: int = m.cats.size()
		for i in n:
			for s in Story.spots: s.ok = true
			if Story.now.has("friend"): Story.join(m, Story.now.friend, m.me.position); cats = 2; strong()
			var at: Vector2 = m.me.position; Story.done = 99; m.step(0.05); t("%s part %d" % [id, i + 2], Story.now.then.size() == n - 1 - i and m.state == "play" and Story.done >= 0 and Story.now.has("on")); t(id + " nobody is moved", m.me.position.distance_to(at) < 30); t(id + " words", Story.note(m) != "" and Story.advice(m) != "" and m.hud.ban.size() > 0)
			for s in Story.spots: t(id + " place free", not m.solid(s.p, 20))
			t(id + " way there", Story.path(m, "test", Story.home if Story.now.kind in ["run", "escort"] else Story.spots[0].p if Story.spots else Story.home)[int(m.me.position.x / 25) + int(m.me.position.y / 25) * 64] < 9000)
		if Story.now.kind == "run": all_to(Story.home)
		else: Story.done = 99
		calm(3.0); t(id + " ends: " + m.state, m.state in ["won", "after"])
func pieces() -> void:
	story("2-3"); Story.done = 99; m.step(0.05); all_to(Vector2(1300, 300)); m.me.safe = 0; var hp: float = m.me.hp; calm(6.0); t("what stays behind is hurt", m.me.hp < hp and Beats.behind(m.me.position) and not Beats.behind(Vector2(100, 520)))
	story("2-2"); var p: Vector2 = Story.spots[0].p; var walls: int = Array(m.blocked).count(1); all_to(p); calm(9.0); t("coupling cut", Story.spots[0].ok); t("wagon gone, new gap", Array(m.blocked).count(1) < walls)
	story("2-4"); for i in 2: all_to(Story.spots[i].p); calm(12.0)
	t("two masts, one wire: %d" % Beats.wires.size(), Beats.wires.size() == 1); clean(); var r: Actor = m.spawn("runner", (Beats.wires[0][0] + Beats.wires[0][1]) / 2); r.traits = []; var h: float = r.hp; Beats.tick = 0; Beats.shock(m, 0.1); t("the wire bites", r.hp < h)
	story("3-1"); Beats.under = 0; all_to(Story.spots[0].p); calm(1.0); t("no taking under water", Story.spots[0].v == 0.0); t("arrow to a dry one", Story.aim_for(m) != Story.spots[0].p); calm(Beats.FLOOD); t("the sea moves on", Beats.under != 0)
	story("1-5"); var stood := 0.0; var most := 0.0
	for i in 1600:
		if m.state != "play": break
		clean(); all_to(Story.cart.position + Vector2(0, 40)); m.step(0.05); if Beats.halted(): stood += 0.05
	t("stood %.1f s" % stood, absf(stood - 14.0) < 0.3); t("and arrived: " + m.state, m.state in ["won", "after"])
	story("4-1"); t("they only watch", Beats.sleepers.size() == 12 and Beats.quiet() and m.queue.is_empty() and m.lock(m.me) == Vector2.ZERO); m.bullets.append({"p": Vector2(800, 100), "v": Vector2.ZERO, "l": 9.0, "d": 1.0, "by": m.me, "k": "pellet", "o": Vector2.ZERO}); Beats.step(m, 0.05); t("a shot wakes them", Beats.alarm and Beats.sleepers.all(func(q): return q.stun < 1))
	story("4-2"); all_to(Story.spots[0].p); calm(13.0); t("gate shut", Beats.closed.size() == 1); var seen := {}; for i in 80: seen[m.gate()[0]] = 1
	t("nobody through it", not seen.has(m.gates[Beats.closed[0]][0]) and seen.size() == 3)
	story("4-3"); all_to(Vector2(60, 780)); seen = {}; for i in 60: seen[m.gate()[0]] = 1
	t("out of the rifts", seen.size() == 3 and Story.spots.all(func(s): return seen.has(s.p)))
	story("4-5"); clean(); for i in 6: r = m.spawn("runner", Vector2(400, 520)); m.kill(r, m.me, false)
	t("echoes: %d" % Beats.births.size(), Beats.births.size() == 3); for i in 30: Beats.step(m, 0.05)
	t("they rise once", m.rats.size() == 3 and m.rats.all(func(q): return q.st.has("echo"))); for q in m.rats.duplicate(): m.kill(q, m.me, false)
	t("and not again", Beats.births.is_empty())
	story("5-1"); for d in Story.now.doors: t("door %s" % d, not m.solid(d, 8))
	seen = {}; for i in 80: seen[m.gate()[0]] = 1
	t("all doors", seen.size() == 8); story("2-1"); t("timetable", Street.next <= 13.0 or Story.now.train == 13.0)
	job("sonjimon", 0); t("asleep", Beats.sleepers.size() == 13 and Beats.quiet()); all_to(Beats.sleepers[0].position); m.step(0.05); t("too close", Beats.alarm)
func tricks() -> void:
	for q in [["rook", 0], ["sonjimon", 1], ["flint", 1], ["vesper", 0]]:
		job(q[0], q[1]); var k: String = Story.now.trick; t(k + " known", Beats.TRICKS.has(k)); chase(k)
	for id in ["2-5", "5-4"]: story(id); chase(Story.now.trick)
func chase(k: String) -> void:
	for i in 160: if Story.mark == null: m.step(0.05)
	var r: Actor = Story.mark; if r == null: t(k + " comes", false); return
	t(k + " tells", Story.note(m) == Beats.TRICKS[k]); all_to(r.position + Vector2(60, 0)); var n := {"fled": false, "warn": false, "mend": false}; var at := r.position; var far := 0.0
	for i in 700:
		if not is_instance_valid(r) or r.dead: break
		if i % 100 == 60 and r.hp > r.max_hp * 0.3: r.hp *= 0.74
		all_to(r.position + Vector2(60, 0)); m.me.hp = 1e6; m.step(0.05); n.fled = n.fled or Beats.flee > 0; n.warn = n.warn or Beats.warn > 0; n.mend = n.mend or Beats.mend > 0; far = maxf(far, r.position.distance_to(at)); at = r.position
	t(k + " does it %s %d" % [n, far], {"drop": n.fled, "key": n.fled and Beats.known, "beat": n.warn, "mend": n.mend, "smoke": far > 200, "ring": Beats.beat <= 6.5 and m.kills + m.rats.size() > 3}[k])
	for q in Beats.others: if is_instance_valid(q) and not q.dead: m.kill(q, m.me, false)
	if is_instance_valid(r) and not r.dead: m.kill(r, m.me, false)
	calm(3.0); t(k + " ends: " + m.state, m.state in ["won", "after"])
