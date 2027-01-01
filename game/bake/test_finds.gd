extends SceneTree
# the crate: quality, level, extras, kits, saving; run like test_save.gd
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func begin(mode := "") -> void: Save.d.run = {}; m.mode = mode; Story.leave(); m.start_run(Save.pair(true)[0])
func near(a: float, b: float) -> bool: return absf(a - b) < 0.001
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Story.pretend(3, 5); m.best = 0
	# what a mark does
	begin(); var c: Actor = m.me; var lv: int = c.st.lv; t("starts on the hero's level", Finds.gun(c) == {"rar": 0, "lvl": lv, "ex": []} and near(Finds.gun_k(m, c), 1 + 0.04 * (lv - 1)))
	m.arm(c, "smg"); var mag: int = c.mag; var far: float = m.reach(c); var p: float = m.power(c) / Finds.gun_k(m, c)
	m.arm(c, "smg", {"rar": 4, "lvl": 20, "ex": ["mag", "reach"]}); t("magazine", c.mag == ceili(Arsenal.GUNS.smg.mag * (1.5 + c.st.mag)) and c.mag > mag); t("reach", near(m.reach(c), far * 1.2)); t("damage", near(m.power(c) / p, 1.76 * 1.5))
	m.arm(c, "smg", {"rar": 2, "lvl": 5, "ex": ["reload"]}); c.ammo = 0; c.reload = 0; m.start_reload(c); var slow: float = c.reload; m.arm(c, "smg"); c.ammo = 0; m.start_reload(c); t("reload", near(slow, c.reload * 0.75))
	# through a rat
	for thru in [0, 1]:
		m.rats.clear(); m.bullets.clear(); m.queue.clear(); var a: Array = []; var at: Vector2 = c.position + Vector2(40, 0)
		for i in 2: var r: Actor = m.spawn("trooper", at + Vector2(i * 30, 0)); r.position = at + Vector2(i * 30, 0); r.hp = 9999; r.max_hp = 9999; a.append(r)
		m.bullets.append({"p": at + Vector2(-30, -12), "v": Vector2(600, 0), "l": 170.0, "d": 10.0, "by": c, "k": "pellet", "o": c.position, "thru": thru})
		for i in 20: m.tick_bullets(0.01)
		t("rats hit by one shot: %d" % (thru + 1), a[0].hp < 9999 and (a[1].hp < 9999) == (thru == 1))
	# traps
	m.trap_kind = "snap"; m.trap_mark = {}; var many: int = m.max_traps(c); m.trap_mark = {"rar": 4, "lvl": 20, "ex": []}; t("more charges", m.max_traps(c) == many + 2 and c.trap_mark.rar == 4); t("stronger traps", near(Finds.trap_k(m, c), 1.76 * 1.75))
	# the dice
	var seen := {}; var rar := {}
	for i in 1500:
		m.wave = 1 + i % 25; m.trap_mark = {}; m.trap_kind = "glue"; m.arm(c, "smg", {"rar": 1, "lvl": 3, "ex": []} if i % 2 else {}); for a in m.cats: a.hp = a.max_hp * (1.0 if i % 3 else 0.3)
		m.state = "play"; m.open_break(); var k: String = m.crate.keys()[0]; seen[k] = seen.get(k, 0) + 1; var q: Dictionary = m.crate.get("mark", {})
		t("one thing: %s" % m.crate, m.crate.size() == (2 if k in ["gun", "trap"] else 1)); if k == "kit": t("a kit only for the hurt", i % 3 == 0)
		if q:
			rar[q.rar] = rar.get(q.rar, 0) + 1; t("level of the wave", q.lvl == clampi(m.wave, lv, 20)); t("quality %s in wave %d" % [q, m.wave], q.rar >= 1 and q.rar <= 4 and (m.wave % 5 or q.rar >= 3)); t("extras", q.ex.size() == ([0, 0, 1, 1, 2][q.rar] if k == "gun" else 0))
			if k == "gun" and not Arsenal.base(m.crate.gun) in Finds.SINGLE: t("extras that work", "thru" not in q.ex and "reach" not in q.ex)
			if k == "gun" and m.crate.gun == "smg": t("the same gun is a better one", Finds.factor(m, c, q, Finds.GUN) > Finds.gun_k(m, c))
			for w in Finds.change(m, c, k, m.crate[k], q): t("words", w[0].length() < 28)
		t("saved and read again", Finds.crate(JSON.parse_string(JSON.stringify(m.crate))) == m.crate)
	t("all five kinds: %s" % seen, seen.size() == 5); t("all qualities: %s" % rar, rar.size() == 4); print(seen, rar)
	# taking
	begin(); c = m.me; m.state = "break"; m.crate = {"gun": "railgun", "mark": {"rar": 3, "lvl": 7, "ex": ["crit"]}}; m.take("gun"); t("taken", c.gun == "railgun" and c.gun_mark.rar == 3 and m.crate.is_empty())
	m.crate = {"trap": "cage", "mark": {"rar": 2, "lvl": 7, "ex": []}}; m.take("trap"); t("trap taken", m.trap_kind == "cage" and m.trap_mark.rar == 2 and m.crate.is_empty())
	for k in Finds.KITS: for a in m.cats: a.hp = 1.0; a.down = a != c
	m.crate = {"kit": "large"}; m.take("kit"); t("a kit heals and lifts", m.cats.all(func(a): return not a.down and near(a.hp, 1 + a.max_hp * 0.6)))
	# saved run
	m.wave = 7; m.crate = {"gun": "smg", "mark": {"rar": 1, "lvl": 7, "ex": []}}; Watch.keep(m); m.sim = false; var r0: Dictionary = Save.d.run.duplicate(true); t("the run is kept", not r0.is_empty())
	if r0:
		var q0 := Backup.run(r0, m); t("a code keeps the marks", q0.cats[0].mark == c.gun_mark and q0.trap_mark == m.trap_mark and q0.crate == m.crate and q0.edition == 3)
		Watch.resume(m); t("resumed", m.me.gun == "railgun" and m.me.gun_mark.rar == 3 and m.me.trap_mark.rar == 2 and m.crate.mark.rar == 1)
		for k in ["trap_mark"]: r0.erase(k)
		for a in r0.cats: a.erase("mark")
		r0.edition = 2; r0.crate = {"gun": "smg"}; Save.d.run = r0; Watch.resume(m); t("an older run plays on", m.me.gun_mark.is_empty() and Finds.gun_k(m, m.me) == 1.0 and Finds.trap_k(m, m.me) == 1.0 and Finds.rest(m) == 0.4); m.take("gun"); t("and its crate opens", m.me.gun == "smg")
	t("broken marks", Finds.clean({"rar": 99, "lvl": -4, "ex": ["x", 3, "mag", "mag"]}) == {"rar": 4, "lvl": 1, "ex": ["mag"]} and Finds.clean("x") == {} and Finds.crate({"gun": "x", "mark": 3}) == {})
	# healing between waves, missions and the Night Order
	begin(); t("less rest in the endless mode", Finds.rest(m) == 0.15); m.rank = 6; t("rank 6", Finds.rest(m) == 0.05); begin("day"); t("the Night Order is the same for all", Finds.rest(m) == 0.4 and Finds.gun_k(m, m.me) == 1.0 and m.me.st.lv == 1)
	Watch.lent = false; m.mode = ""; Story.begin(m, 1, 0); c = m.me; lv = c.st.lv; t("a mission starts as before", near(Finds.gun_k(m, c), 1.0) and near(Finds.trap_k(m, c), 1.0) and Finds.rest(m) == 0.4)
	m.arm(c, "smg", {"rar": 1, "lvl": lv + 5, "ex": []}); t("levels above the hero's count", near(Finds.gun_k(m, c), 1.2 * 1.1)); t("missions have the level of the mission", Finds.level(m, c) == clampi(m.wave, lv, 20)); Story.leave()
	print("finds: %d fine, %d failed" % [ok, bad]); quit(); return true
