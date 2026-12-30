extends SceneTree
# Scavenger, Siege Gunner, Field Medic, Cinder Guard; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func near(a: float, b: float) -> bool: return absf(a - b) < 0.01
func wear(k: String, c := 4, who := "rook") -> void:
	Save.d.eq = {who: {}}
	for s in ["head", "body", "paws", "feet"].slice(0, c): Save.d.eq[who][s] = {"set": k, "slot": s, "rar": 0, "lvl": 0}
func fresh(gun := "") -> void:      # a wave without its rats
	Twist.force = "none"; Story.leave(); m.mode = ""; m.start_run("rook"); m.street.rule = ""; m.wave = 7; m.next_wave()
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.boss = null; m.queue.clear(); m.queue.append("runner"); m.spawn_t = 9999.0; m.core = ""; m.spell = ""
	for c in m.cats: c.bot = false; c.st["crit"] = 0.0
	m.me.position = m.start_at; m.cats[1].position = m.start_at + Vector2(-400, 0); m.me.safe = 0
	if gun: m.arm(m.me, gun)
func rat(k: String, off: Vector2, hp := 5000.0) -> Actor: var r: Actor = m.spawn(k, m.me.position + off); r.hp = hp; r.max_hp = hp; r.speed = 0; return r
func scrap(off: Vector2) -> Dictionary: m.drop("scrap", m.me.position + off); m.drops[-1].v = Vector2.ZERO; m.drops[-1].t = 0.5; return m.drops[-1]
func ticks(c: Actor, s: float) -> void: for i in int(s / 0.02): m.tick_cat(c, 0.02)
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	if n > 4: print("FAILED: a script error stopped it"); return true
	m.set_process(false); Save.mute = true; Story.pretend(5, 5); Save.d.eq = {}; Save.d.collar = {}
	# Scavenger
	fresh(); t("arm's length", Gear.pull(m.me) == 78); var d := scrap(Vector2(120, 0)); m.tick_drops(0.02); t("too far without it", d.node.position.x == m.me.position.x + 120)
	wear("scavenger", 2); fresh(); t("twice as far", Gear.pull(m.me) == 156); d = scrap(Vector2(120, 0)); m.tick_drops(0.02); t("comes flying", d.node.position.x < m.me.position.x + 120)
	m.me.st["collar"] = "magnet"; t("with the magnet too", Gear.pull(m.me) == 400)
	for c in [2, 4]:
		wear("scavenger", c); fresh(); var a := rat("brute", Vector2(60, 0)); var o := rat("brute", Vector2(200, 0))
		for i in 24: scrap(Vector2(2, 0)); m.tick_drops(0.02)
		t("24 finds: nothing", a.hp == 5000); scrap(Vector2(2, 0)); m.tick_drops(0.02); t("25th with %d pieces: %.0f" % [c, 5000 - a.hp], (a.hp < 4950) == (c == 4) and o.hp == 5000)
	# Siege Gunner
	wear("siege", 2); fresh(); var p0: float = m.power(m.me); m.me.vel = Vector2.ZERO; ticks(m.me, 0.9); t("not yet", near(m.power(m.me), p0)); ticks(m.me, 0.2); t("+15%", near(m.power(m.me) / p0, 1.15)); m.me.vel = Vector2(130, 0); Sets.tick(m.me, 0.02); t("over when walking", near(m.power(m.me), p0))
	for gun in Arsenal.GUNS:
		if Arsenal.GUNS[gun].get("own", "rook") != "rook": continue
		var hurt := []
		for c in [2, 4]:
			wear("siege", c); fresh(gun); m.arm(m.me, gun); seed(5); var a := rat("runner", Vector2(80, 0)); var b := rat("runner", Vector2(112, 34)); m.me.aim = Vector2.RIGHT; m.me.cool = 0; m.me.reload = 0; m.me.ammo = 1; m.fire(m.me)
			for i in 40: m.tick_bullets(0.02)
			hurt.append(10000 - a.hp - b.hp)
		t("%s, last shot %.0f to %.0f" % [gun, hurt[0], hurt[1]], hurt[1] > hurt[0] + 55)
	wear("siege"); fresh("smg"); m.me.cool = 0; m.me.reload = 0; m.me.ammo = 5; m.me.aim = Vector2.RIGHT; m.fire(m.me); t("only the last shot", m.bullets.size() == 1 and not m.bullets[0].has("blast")); m.me.over = 5; m.me.cool = 0; m.me.ammo = 1; m.fire(m.me); t("not in Overclock", not m.bullets[-1].has("blast"))
	# Field Medic
	for q in [["", 0, 30], ["medic", 1, 30], ["medic", 2, 45]]:
		Save.d.eq.clear(); if q[0]: wear(q[0], q[1])
		fresh(); m.me.hp = 10; m.cats[1].hp = 10; m.collect({"node": Node2D.new(), "k": "medkit"}); t("medkit %s" % str(q), m.me.hp == 10 + q[2] and m.cats[1].hp == 10 + q[2])
	for q in [[2, 1.3, false], [4, 1.3, true]]:
		wear("medic", q[0]); fresh(); var b: Actor = m.cats[1]; b.down = true; b.revive = 0; b.position = m.me.position + Vector2(20, 0); ticks(b, q[1]); t("up in 1.3 s with %d" % q[0], b.down != q[2])
		if q[0] == 4: t("both have a shield", b.shield >= 40 and m.me.shield >= 40)
		else: ticks(b, 1.2); t("then as always, no shield", not b.down and m.me.shield == 0)
	# Cinder Guard
	for c in [0, 2]:
		wear("ember", c); fresh(); var r := rat("runner", Vector2(20, 0)); m.me.hp = 500; m.me.max_hp = 500
		for i in 100: m.step(0.02); m.me.position = m.start_at; if m.me.hp < 500: break
		t("bitten with %d" % c, m.me.hp < 500 and (r.burn > 2.5) == (c == 2) and Sets.by == null)
	fresh(); var s := rat("trooper", Vector2(150, 0)); m.bullets.append({"p": m.me.position + Vector2(8, -17), "v": Vector2(-250, 0), "l": 300.0, "d": 7.0, "by": s, "k": "rat", "o": s.position}); m.tick_bullets(0.02); t("a shot counts", s.burn > 2.5)
	fresh(); s = rat("runner", Vector2(30, 0)); Sets.by = s; m.me.safe = 1; m.hurt_cat(m.me, 5); t("a miss does not", s.burn <= 0); Sets.by = null
	for c in [2, 4]:
		wear("ember", c); fresh(); var a := rat("runner", Vector2(200, 0), 30); var b := rat("runner", Vector2(240, 0), 30); var e := rat("runner", Vector2(290, 0)); a.burn = 3; b.burn = 3; m.kill(a, m.me, false); t("not at once", m.rats.size() == 2)
		for i in 12: Sets.step(m, 0.02)
		t("chain with %d pieces: %.0f" % [c, 5000 - e.hp], (b.dead and e.hp < 5000) == (c == 4))
	fresh(); var x := rat("runner", Vector2(200, 0), 30); var y := rat("runner", Vector2(230, 0)); m.kill(x, m.me, false); for i in 12: Sets.step(m, 0.02)
	t("only burning ones", y.hp == 5000)
	# what opens them
	for q in [["scavenger", 1, 3], ["siege", 2, 3], ["medic", 3, 3], ["ember", 4, 3]]:
		Story.pretend(q[1], q[2] - 1); var card := Purse.tidy(Purse.card("rook")); t(q[0] + " waits", q[0] not in Save.kinds() and q[0] not in Purse.kinds(card))
		Story.pretend(q[1], q[2]); card = Purse.tidy(Purse.card("rook")); t(q[0] + " drops", q[0] in Save.kinds() and q[0] in Purse.kinds(card))
		Story.pretend(q[1], q[2] - 1); Story.begin(m, q[1], q[2] - 1); m.bag.clear(); Story.finish(m); t(q[0] + " is announced", Sets.news == q[0] and m.bag[0].set == q[0])
	Story.pretend(5, 5); t("twelve", Save.kinds().size() == 12)
	for k in Save.SETS: for w in ["two", "four"]: var z: float = Kit.wide(m.hud, {"two": "Two: ", "four": "Four: "}[w] + Save.SETS[k][w], 13, m.hud.semi); t("%s %s fits: %.0f" % [k, w, z], z < (282 if w == "two" else 336))
	for k in Sets.NEEDS: for sl in Save.SLOTS: var it := {"set": k, "slot": sl, "rar": 2, "lvl": 1}; t(k + sl, Save.armour(it) > 0 and Save.bonus(it) != "" and Save.price(it).size() == 2 and Backup.worn({sl: it}) != null)
	print("sets: ", ok, " fine, ", bad, " failed"); return true
