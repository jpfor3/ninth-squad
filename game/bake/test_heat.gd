extends SceneTree
# difficulty: numbers, health, pay, where it counts, the saved run, together; run like test_save.gd
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func begin(mode := "") -> void: Save.d.run = {}; m.mode = mode; Story.leave(); m.start_run("rook")
func wave(w: int) -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.boss = null; m.run_seed = 77; m.wave = w - 1; m.next_wave()
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Story.pretend(3, 5); Twist.force = "none"; t("starts on Normal", Save.d.heat == 1)
	for w in [1, 3, 5, 8, 20]:
		var last := 0; var hp := 0.0; var boss := 0.0
		for i in 4:
			Save.d.heat = i; begin(); wave(w); var q: int = m.queue.size(); t("wave %d %s: %d rats" % [w, Heat.LIST[i], q], m.heat == i and q > last and m.total == q + (1 if m.boss else 0)); last = q
			if w == 3: t("one core", m.queue.count("core") == 1)
			if m.boss: t("boss", m.boss.max_hp > boss); boss = m.boss.max_hp
			var r: Actor = m.spawn("runner", Vector2(600, 500)); t("health", r.max_hp > hp and r.hp == r.max_hp); hp = r.max_hp
	Save.d.heat = 3
	for k in ["day", "week"]: begin(k); t("Normal in " + k, m.heat == 1)
	# what comes home
	var got := []
	for i in 4: Save.d.heat = i; begin(); m.wave = 4; m.cleared = 3; m.pouch.scrap = 1000; var b: int = Save.d.bank.scrap; m.finish(false); got.append(Save.d.bank.scrap - b)
	t("pay %s" % [got], got == [750, 1000, 1300, 1700])
	for i in 4:
		Save.d.heat = i; Story.begin(m, 0, 3); var q: int = m.queue.size(); t("mission %d: %d" % [i, q], m.heat == i and q == Heat.count(m, 13)); var b: int = Save.d.bank.scrap; m.pouch.scrap = 0; m.finish(true); t("mission pay", Save.d.bank.scrap - b == int(105 * Heat.PAY[i]))
	# a saved run keeps its level, an old one is Normal
	Save.d.heat = 2; begin(); m.open_break(); Watch.stop(m); Save.d.heat = 0; var run: Dictionary = Save.d.run.duplicate(true); Watch.resume(m); t("saved run", m.heat == 2)
	run.erase("heat"); Save.d.run = run; Watch.resume(m); t("old run", m.heat == 1)
	# Calm opens no rank
	for i in [0, 1]: Save.d.rank = 1; Save.d.at = 1; Save.d.heat = i; begin(); m.wave = 10; Rank.climb(m); t("rank %d" % i, Save.d.rank == 1 + i)
	for i in 4: Save.d.heat = i; Heat.turn(m); t("turn", Save.d.heat == (i + 1) % 4)
	print("heat: ", ok, " fine, ", bad, " failed"); return true
