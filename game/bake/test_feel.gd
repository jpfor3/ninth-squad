extends SceneTree
# hit effects, warnings and the switch; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func run(s: float) -> void: for i in int(s / 0.02): if m.state == "play": m.step(0.02)
func go() -> void:
	Story.leave(); m.mode = ""; m.start_run("rook"); m.queue.clear(); m.queue.append("runner"); m.spawn_t = 1e9
	for c in m.cats: c.bot = false; c.position = Vector2(800, 520); c.max_hp = 1e6; c.hp = 1e6
	m.cats[-1].position = Vector2(300, 520); m.me.position = Vector2(800, 520)
func rat(k: String, p: Vector2) -> Actor: var r: Actor = m.spawn(k, p); r.traits = []; r.speed = 0; r.t = 99; return r
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"; Feel.shaking = true
	go(); var r := rat("runner", Vector2(860, 520)); r.hp = 500; m.hurt_rat(r, 20, m.me, Vector2.RIGHT, 30); t("sparks and squash", Feel.sparks.size() == 2 and r.squash == 1.0)
	Feel.hot = true; m.hurt_rat(r, 60, m.me, Vector2.RIGHT, 30); Feel.hot = false; t("critical", Feel.sparks.size() > 7 and m.words.any(func(w): return w.c == Feel.HOT)); run(1); t("gone again", Feel.sparks.is_empty() and Feel.rings.is_empty() and r.squash == 0)
	m.freeze = 0; for i in 5: m.kill(rat("runner", Vector2(860 + i, 520)), m.me, false)
	t("five at once stop the picture", m.freeze > 0 and m.freeze < 0.1); m.freeze = 0; for i in 5: m.kill(rat("runner", Vector2(860 + i, 520)), m.me, false)
	t("not twice in a row", m.freeze == 0); m.boom(Vector2(900, 520), 60, 1, m.me); t("scorch mark", Feel.marks.size() == 1); run(8); t("fades", Feel.marks.is_empty())
	m.hurt_cat(m.me, 20, Vector2.RIGHT); t("hit from the left", Feel.hits.size() == 1 and absf(absf(Feel.hits[0].a) - PI) < 0.01); m.freeze = 0
	for i in 400: Feel.spray(Vector2.ZERO, Vector2.UP, 3, 100, 1, Color.WHITE)
	t("never too many", Feel.sparks.size() == Feel.MOST)
	# danger: inside yes, outside no
	go(); run(0.1); t("quiet street", not Feel.threat)
	r = rat("bomber", Vector2(840, 520)); r.state = "fuse"; r.t = 0.5; t("fuse", Feel.danger(m, m.me.position) and not Feel.danger(m, Vector2(1000, 520))); r.state = ""; m.rats.erase(r); r.queue_free()
	r = rat("brute", Vector2(700, 520)); r.state = "wind"; r.aim = Vector2.RIGHT; t("charge", Feel.danger(m, m.me.position) and not Feel.danger(m, Vector2(800, 600))); run(0.1); t("the sign shows", Feel.threat and Feel.alert > 0.5 and m.last_play.has("warn")); m.rats.erase(r); r.queue_free(); run(0.4); t("and goes", Feel.alert == 0)
	for q in [[Boss.new(), "wind_slam"], [Brood.new(), "wind_leap"], [Colossus.new(), "wind_slam"], [King.new(), ""], [Conductor.new(), ""]]:
		go(); var b: Boss = q[0]; b.start(1.0); m.put_boss(b); b.position = Vector2(860, 520); b.summon = 999; t(b.kind + " at rest", not Feel.danger(m, Vector2(800, 520)))
		if q[1]: b.state = q[1]; b.phase_t = 0.5; b.to = Vector2(800, 520)
		elif b is King: b.pillars.append({"p": Vector2(800, 520), "t": 1.0})
		else: b.beats.append({"a": Vector2(860, 520), "b": Vector2(400, 520), "t": 0.5})
		t(b.kind + " strikes", Feel.danger(m, Vector2(800, 520)) and not Feel.danger(m, Vector2(800, 900)))
		if b is King: b.act = King.ACTS - 1      # before that he cannot fall
		b.dead = false; m.hurt_rat(b, 1e9, m.me); t(b.kind + " falls slowly", Feel.slow > 1); var s := 0.0
		for i in 200: s += Feel.pace(0.016)
		t("back to normal speed", Feel.slow <= 0 and s > 100 and Feel.pace(0.016) == 1.0); b.queue_free()
	Feel.shaking = false; m.trauma = 0; m.shake(9); t("switch off", m.trauma == 0); m.hud.toggle_shake(); m.shake(9); t("switch on", m.trauma == 9)
	m.sim = true; go(); Feel.kill(m, r if is_instance_valid(r) else m.me, null); m.boom(Vector2(900, 520), 60, 1, m.me); t("nothing when bots play", Feel.rings.is_empty() and Feel.marks.is_empty()); m.sim = false
	print("%d fine, %d FAILED" % [ok, bad]); quit(); return true
