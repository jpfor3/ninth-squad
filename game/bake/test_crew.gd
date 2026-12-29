extends SceneTree
# Sonjimon: joining, older saves, slower rats, Take It Easy; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func clean() -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.queue.clear()
func ran(from: Vector2) -> float:      # how far a rat gets in one second
	clean(); var r: Actor = m.spawn("runner", from); r.traits = []; r.speed = 80; var x := r.position; for i in 12: m.tick_rat(r, 0.02)
	x = r.position; for i in 12: m.tick_rat(r, 0.02)
	return x.distance_to(r.position)
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"
	Story.pretend(0, 4); t("not there before 1-5", "sonjimon" not in Save.d.heroes); Story.pretend(0, 5); t("joins after 1-5", "sonjimon" in Save.d.heroes)
	Story.pretend(2, 3); Save.d.heroes.erase("sonjimon"); var cf := ConfigFile.new(); Save.write(cf); Story.fresh.clear(); Save.open(cf); t("older saves get her", Save.d.heroes.count("sonjimon") == 1 and Story.fresh.is_empty()); Save.open(cf); t("once", Save.d.heroes.count("sonjimon") == 1)
	Save.d.xp.erase("sonjimon"); Station.who = "rook"; t("marked as new", Station.fresh_cat("sonjimon")); Station.set_who("sonjimon"); Station.set_who("rook"); t("mark goes away", not Station.fresh_cat("sonjimon"))
	for k in ["face_", "art_"]: t(k, Art.uim.has(k + "sonjimon"))
	for i in 6: t("walks %d" % i, Art.man.has("sonjimon_w%d" % i))
	var far := {}
	for h in ["rook", "sonjimon"]:
		Save.d.pair = [h, "boulder"]; m.mode = ""; Story.leave(); m.start_run(h); m.street = {"map": 0, "rule": "", "gift": "", "boss": 0}; m.wave = 1; for c in m.cats: c.position = Vector2(800, 520); c.max_hp = 1e6; c.hp = 1e6
		far[h] = ran(Vector2(915, 520))
	t("gun", m.me.gun == "harpoon"); t("25%% slower: %s" % far, absf(far.sonjimon / far.rook - 0.75) < 0.06)
	m.me.down = true; t("not while she is down", m.calm(m.rats[0]) == 1.0); m.me.down = false
	clean(); var a: Actor = m.spawn("runner", Vector2(900, 520)); var e: Actor = m.spawn("elite", Vector2(720, 520)); var o: Actor = m.spawn("runner", Vector2(1150, 520)); e.speed = 0; o.speed = 0; for r in m.rats: r.max_hp = 1e6; r.hp = 1e6
	for c in m.cats: c.bot = false; c.position = Vector2(800, 520)
	m.me.ult = 1.0; m.ultimate(m.me); var p := a.position; for i in 100: m.step(0.02)
	t("sleeps", a.nap > 1.5 and a.position.distance_to(p) < 6); t("elite wakes sooner", e.nap < a.nap and e.nap > 0); t("far rats stay awake", o.nap <= 0 and o.stun <= 0)
	var h0: float = m.me.hp; for i in 80: m.step(0.02)
	t("no bite asleep", e.nap <= 0); for i in 60: m.step(0.02)
	t("awake again", a.nap <= 0 and a.stun <= 0); for i in 200: m.step(0.02)
	t("and it comes for her", m.cats.any(func(c): return c.hp < c.max_hp))
	for w in [5, 10, 15, 20]: clean(); m.boss = null; m.wave = w - 1; m.next_wave(); m.me.ult = 1.0; if m.boss: m.me.position = m.boss.position + Vector2(0, 90); m.ultimate(m.me); t("boss nods off", m.boss.stun > 1); for i in 30: m.step(0.02)
	print("crew: %d fine, %d failed" % [ok, bad]); quit(); return true
