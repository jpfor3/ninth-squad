extends SceneTree
# orders for the partner, habits, what survives a save; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func run(s: float) -> void: for i in int(s / 0.04): if m.state == "play": m.step(0.04)
func go(mate := "boulder", mission := false) -> Actor:
	if mission: Story.begin(m, 0, 0)
	else: Story.leave(); m.mode = ""; Save.d.pair = ["rook", mate]; m.start_run("rook")
	m.queue.clear(); m.queue.append("runner"); m.spawn_t = 1e9; for r in m.rats.duplicate(): m.rats.erase(r); r.queue_free()
	for c in m.cats: c.max_hp = 1e6; c.hp = 1e6
	m.me.bot = false; m.me.position = Vector2(800, 520); m.cats[1].position = Vector2(760, 520); Orders.quiet = 0; m.intro_t = 0; return m.cats[1]
func rat(k: String, p: Vector2) -> Actor: var r: Actor = m.spawn(k, p); r.traits = []; r.speed = 0; r.t = 1e9; r.max_hp = 1e6; r.hp = 1e6; return r
func press(name: String) -> bool:
	for q in m.hud.hits: if q[1] == name: q[2].call(); return true
	return false
func key(k: int) -> void: var e := InputEventKey.new(); e.physical_keycode = k; e.pressed = true; m.hud._input(e)
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	if n == 4: m.set_process(false); Save.mute = true; Twist.force = "none"; Story.pretend(4, 0); plan()
	if n % 3 == 0:
		if jobs.is_empty(): print("%d fine, %d FAILED" % [ok, bad]); return true
		jobs.pop_front().call(); m.hud.queue_redraw()
	return false
var jobs: Array = []; var seen := {}
func look() -> void: seen.clear(); for q in m.hud.hits: seen[q[1]] = q[0]
func plan() -> void:
	jobs = [taps, buttons, walks, fallen, danger, attack, habits, ults, lasting, words, page, pages]
func taps() -> void:
	go(); t("starts with follow", Orders.now == "follow"); key(KEY_C); t("then hold", Orders.now == "hold" and Orders.spot == m.me.position); key(KEY_C); t("then attack", Orders.now == "attack" and Orders.spot == Vector2.INF); key(KEY_C); t("round again", Orders.now == "follow")
	m.paused = true; key(KEY_C); t("not in the pause", Orders.now == "follow"); m.paused = false
	m.cats[1].ult = 1.0
func buttons() -> void:
	look()
	t("panel and call are buttons", seen.has("order") and seen.has("call")); if not seen.has("call"): return
	var a: Rect2 = seen.order; var b: Rect2 = seen.call; t("large enough", a.size.y >= 34 and b.size.y >= 34 and b.size.x >= 34); t("apart", not a.intersects(b))
	var d: Dictionary = m.hud.dials(); var top: float = d.ult[0].y - d.ult[1] - 8; t("clear of the ultimate (%d over %d)" % [a.end.y, top], a.end.y < top and b.end.y < top); t("clear of the middle", b.end.x < m.hud.size.x / 2 - 150)
	m.hud.touch = true; m.hud.down(3, a.get_center()); t("a thumb gives an order, no stick", Orders.now == "hold" and m.hud.finger("stick").is_empty()); m.hud.lift(3); m.hud.down(3, Vector2(84, m.hud.size.y - 78)); t("the stick still works", not m.hud.finger("stick").is_empty() and Orders.now == "hold"); m.hud.lift(3); m.hud.touch = false
func walks() -> void:
	var c := go(); Orders.set_order(m, "hold"); m.me.position = Vector2(1200, 520); run(4); t("holds the spot", c.position.distance_to(Vector2(800, 520)) < 20); var r := rat("runner", c.position + Vector2(50, 0)); run(3); t("steps back only inside its circle: %d" % c.position.distance_to(Orders.spot), c.position.distance_to(Orders.spot) < 60); m.rats.erase(r); r.queue_free()
	Orders.set_order(m, "follow"); run(5); t("comes along again: %d" % m.dist(c.position, m.me.position), m.dist(c.position, m.me.position) < 130)
func fallen() -> void:
	for o in Orders.LIST:
		var c := go(); m.me.position = Vector2(800, 520); Orders.set_order(m, o); if o == "attack": rat("elite", Vector2(560, 520))
		c.position = Vector2(760, 520); m.me.position = Vector2(1150, 520); m.me.down = true; m.me.revive = 0; run(9); t("helps first, order " + o, not m.me.down)
func danger() -> void:
	var c := go(); Orders.set_order(m, "hold"); c.position = Orders.spot; var b := Boss.new(); b.start(1.0); m.put_boss(b); b.position = Vector2(700, 520); b.summon = 999; b.state = "wind_slam"; b.phase_t = 0.6; b.to = c.position; b.t = 0; var was := c.position; for i in 13: m.step(0.04)
	t("leaves the warning of a boss: %d" % c.position.distance_to(was), c.position.distance_to(was) > 40); b.stun = 1e9; b.state = "walk"; run(3); t("and returns", c.position.distance_to(Orders.spot) < 70); Watch.drop_boss(m)
func attack() -> void:
	var c := go("flint"); c.position = Vector2(780, 520); rat("runner", Vector2(870, 520)); var s := rat("medic", Vector2(980, 520)); t("nearest first when following", Orders.prey(m, c) == Vector2.ZERO); Orders.set_order(m, "attack"); t("medic first", Orders.prey(m, c).distance_to(s.position) < 13); rat("runner", c.position + Vector2(30, 0)); t("but not with a rat at its throat", Orders.prey(m, c) == Vector2.ZERO)
	c = go("flint"); var e := rat("sniper", Vector2(1080, 520)); Orders.set_order(m, "attack"); run(3); t("goes forward: %d" % m.dist(c.position, e.position), m.dist(c.position, e.position) < m.reach(c)); e.position = Vector2(1560, 520); run(4); t("not without end", m.dist(c.position, m.me.position) < Orders.ROAM + 60)
func habits() -> void:
	var c := go("ash"); t("balanced is the plain bot", not Orders.special(m, c) and Orders.crowd(m, c) == 4 and Orders.may(m, c) and Orders.traps(m, c) == 1.0); var gap := {}
	for i in 3: c = go("ash"); Orders.pick(m, "ash", 0, i); c.position = Vector2(760, 520); rat("shield", Vector2(690, 520)); run(3); gap[i] = m.dist(c.position, Vector2(690, 520))
	t("careful keeps away, bold does not: %s" % gap, gap[0] > gap[1] and gap[1] >= gap[2]); Orders.pick(m, "ash", 0, 0); c = go("ash"); run(0.1); RatPack.acid.append({"p": c.position, "r": 36.0, "t": 5.0, "bite": 0.0}); run(1); t("careful leaves acid", m.dist(c.position, RatPack.acid[0].p) > 36); RatPack.clear(); Orders.pick(m, "ash", 0, 1); c = go("ash"); run(0.1); RatPack.acid.append({"p": c.position, "r": 36.0, "t": 5.0, "bite": 0.0}); run(1); t("balanced too", m.dist(c.position, RatPack.acid[0].p) > 36); RatPack.acid[0].p = m.me.position; run(1); t("a player has to do that alone", Orders.sidestep(m, m.me) == Vector2.ZERO); RatPack.clear()
	var s := rat("sniper", Vector2(1000, 520)); s.state = "lock"; s.t = 9; s.revive = 400; s.aim = (c.position + Vector2(0, -15) - RatPack.eye(s)).normalized(); t("an aimed rifle", Orders.shots(m, c.position) != Vector2.ZERO and Orders.shots(m, c.position + Vector2(0, 60)) == Vector2.ZERO)
	t("the leader has no habits", not Orders.special(m, m.me))
func ults() -> void:
	var c := go("ash"); for i in 12: rat("shield", Vector2(800 + i * 8, 470)); Orders.pick(m, "ash", 1, 1); c.ult = 1; run(1); t("waits for the call", c.ult >= 1); key(KEY_V); t("called", c.ult < 1 and c.over > 0); c.ult = 0.5; key(KEY_V); t("not before it is full", c.ult == 0.5)
	Orders.pick(m, "ash", 1, 0); c.ult = 1; run(1); t("by itself", c.ult < 1)
func lasting() -> void:
	go(); Orders.set_order(m, "attack"); m.next_wave(); t("one wave in the endless mode", Orders.now == "follow"); go("boulder", true); Orders.set_order(m, "hold"); m.next_wave(); t("the whole mission in the story", Orders.now == "hold"); m.start_run("rook"); t("not into the next one", Orders.now == "follow")
	go(); Orders.pick(m, "boulder", 0, 2); Orders.set_order(m, "hold"); m.wave = 7; m.open_break(); Orders.set_order(m, "hold"); Watch.stop(m); var cf := ConfigFile.new(); Save.write(cf); Save.open(cf); t("habits are saved", Orders.of("boulder") == [2, 0]); Watch.resume(m); t("a saved run starts with follow", Orders.now == "follow" and m.state == "break" and m.wave == 7); m.hud.pick(0); m.hud.next(); run(1); t("and goes on", m.state == "play" and m.wave == 8)
	Save.d.erase("habit"); cf = ConfigFile.new(); Save.write(cf); Save.open(cf); t("an old save knows no habits", Orders.of("boulder") == [1, 0]); Watch.weekly(m, "one"); m.cats[1].queue_free(); m.cats.resize(1); key(KEY_C); t("nobody to order", Orders.now == "follow" and Orders.ready(m) == null)
func words() -> void:
	for k in Save.HEROES: for o in Orders.LIST: t("three lines %s %s" % [k, o], Orders.LINES[k][o].size() == 3); for s in Orders.LINES[k][o]: t("short: " + s, s.length() < 28 and "!" not in s and s[-1] in ".?")
	var c := go(); key(KEY_C); key(KEY_C); run(0.6); t("answers the last tap", Orders.line.get("s", "") in Orders.LINES.boulder.attack); var s: String = Orders.line.s; key(KEY_C); run(0.7); t("not at once again", Orders.line.is_empty()); run(8); for i in 3: key(KEY_C)
	Orders.set_order(m, "attack"); run(0.7); t("another line next time", Orders.line.s != s); c.down = true; run(0.1); t("the fallen are silent", Orders.line.is_empty())
	m.sim = true; go(); Orders.set_order(m, "hold"); run(1); t("bots do not talk", Orders.line.is_empty()); m.sim = false
func page() -> void: m.state = "home"; Station.set_tab("squad"); Station.set_who("boulder"); Station.toggle("habit")
func pages() -> void:
	look()
	t("the page: %s" % [seen.keys().filter(func(k): return k.begins_with("habit"))], ["habit", "habit0", "habit1", "habit2", "habitult0", "habitult1"].all(func(k): return seen.has(k))); press("habit2"); t("tap chooses", Orders.of("boulder") == [2, 0]); press("habitult1"); t("and the ultimate", Orders.of("boulder") == [2, 1])
	for q in Orders.HABITS: t("fits " + q[0], m.hud.semi.get_multiline_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, 236, 13).y <= m.hud.semi.get_height(13) * 2 + 2)
	for q in Orders.ULTS: t("fits " + q[0], m.hud.semi.get_multiline_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, 152, 13).y <= m.hud.semi.get_height(13) * 3 + 3)
