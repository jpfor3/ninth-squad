extends SceneTree
# chapter five: missions, the Conductor, the siren and the three collars; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func clean() -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.queue.clear(); m.boss = null
func go(collar := "", gun := "") -> Actor:
	Save.d.collar = {"rook": collar} if collar else {}; Save.d.gun = {"rook": gun} if gun else {}; Save.d.pair = ["rook", "boulder"]; Story.leave(); m.mode = ""; m.start_run("rook"); m.street = {"map": 0, "rule": "", "gift": "", "boss": 0}; clean(); m.core = ""
	for c in m.cats: c.bot = false; c.position = Vector2(800, 520); c.max_hp = 1e6; c.hp = 1e6
	return m.me
func rat(at: Vector2, kind := "runner") -> Actor: var r: Actor = m.spawn(kind, at); r.traits = []; r.speed = 0; r.max_hp = 1e5; r.hp = 1e5; return r
func run(s: float) -> void: for i in int(s / 0.02): m.step(0.02)
func boss(wise := false) -> Conductor:
	go(); var b: Conductor = Conductor.new().start(1.0); m.met = {"conductor": 1} if wise else {}; m.put_boss(b); b.position = Vector2(960, 520); b.summon = 999; return b
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"
	# story
	t("five chapters", Story.CH.size() == 5); Story.pretend(4, 0); t("next is 5-1", Story.next_up() == [4, 0] and Story.is_open(4, 0) and not Story.is_open(4, 1)); Story.pretend(3, 5); t("closed before 4-6", not Story.is_open(4, 0))
	for k in 6:
		Story.pretend(4, k); Story.begin(m, 4, k); t("starts 5-%d on the new map" % (k + 1), m.here == 4 and m.state == "play" and not Story.now.is_empty())
		for q in Story.now.talk + Story.now.get("last", []): t("speaker " + q[0], Save.HEROES.has(q[0]) or (Story.WHO.has(q[0]) and Art.uim.has(Story.WHO[q[0]][1])))
		for o in Story.now.opens: t("icon %s" % str(o), Art.uim.has(Story.opens_text(o)[0]))
		for s in Story.spots: t("spot reachable", m.dist(s.p, Story.now.pts[Story.spots.find(s)]) < 60)
	t("boss is there", m.boss is Conductor); m.finish(true); t("done, all in", Story.is_done(4, 5) and Save.d.bag == 14 and "siren" in Save.d.guns and "oath" in Save.d.collars)
	# endless: street and boss only once they are open
	for q in [[3, 5, false, false], [4, 1, true, false]]:
		Story.pretend(q[0], q[1]); go(); var maps := {}; var bs := {}
		for i in 300: m.run_seed = i; m.wave = 5 * (1 + i % 9); for c in Watch.cards(m): maps[c.map] = 1; bs[c.boss] = 1
		t("street %s" % str(q), maps.has(4) == q[2] and bs.has(4) == q[3])
	Save.d.done["5-6"] = 1; m.wave = 25; t("he waits in wave 30", Watch.cards(m)[1].boss == 4); m.street.boss = 4; m.wave = 29; m.next_wave(); t("and comes", m.boss is Conductor and Watch.boss_name(m, 30) == "The Conductor")
	# the boss
	for wise in [false, true]:
		var b := boss(wise); var seen := []; var most := 0; var tr := 0
		for i in 900: m.step(0.02); b.hp = b.max_hp; most = maxi(most, b.beats.size()); tr = maxi(tr, b.trains.size()); if seen.is_empty() or seen[-1] != b.state: seen.append(b.state)
		t("round %s %s" % [wise, seen], "bow" in seen and seen.count("play") >= 3 and most == 3 and tr == (2 if wise else 1))
	var b := boss(); b.phase_t = 0; b.pattern = 0; m.cats[1].position = Vector2(300, 300); run(0.6); var h: float = m.me.hp; run(1.1); t("beat hits who stays", m.me.hp < h)
	b = boss(); b.phase_t = 0; for i in 100: m.step(0.02); if b.beats: break
	for c in m.cats: c.position = Vector2(960, 800)
	h = m.me.hp; run(1.9); t("not who leaves %s" % [[h - m.me.hp, m.me.position, b.trains.size(), b.beats.size(), b.position, b.state, m.rats.size()]], m.me.hp == h)
	b = boss(); b.pattern = 1; b.phase_t = 0; run(0.6); t("express waits", b.trains.size() == 1 and b.trains[0].t > 0); var r := rat(Vector2(600, b.trains[0].y)); h = m.me.hp; var c2: Actor = m.cats[1]; c2.position = Vector2(800, 700); var h2 := c2.hp; run(3.4); t("train hits the row", m.me.hp < h and r.hp < r.max_hp - 300); t("only the row %s" % [[h2 - c2.hp, c2.position, b.trains.size()]], c2.hp == h2 and b.trains.is_empty())
	b = boss(); b.state = "bow"; t("open", b.on_hurt(m, 100, false) == 150); b.state = "play"; t("covered", b.on_hurt(m, 100, false) == 70); b.hp = b.max_hp * 0.4; b.beat(m); t("five beats when hurt", b.beats.size() == 5)
	b.trains = [b.train(Vector2(800, 520), 1, 1.0)]; t("bots leave the row", b.danger(m, Vector2(500, 530)).y > 0); m.hurt_rat(b, 1e9, m.me); t("falls", m.boss == null)
	# siren
	var c := go("", "siren"); t("siren", c.gun == "siren" and c.mag >= 9); c.aim = Vector2.RIGHT; r = rat(Vector2(880, 510)); var s := rat(Vector2(890, 530), "shield"); s.aim = Vector2.LEFT; var back := rat(Vector2(720, 520)); m.bullets.append({"p": Vector2(870, 503), "v": Vector2.LEFT, "l": 300.0, "d": 7.0, "by": r, "k": "rat", "o": r.position}); m.fire(c)
	t("hits all in front %s" % [[1e5 - r.hp, 1e5 - s.hp]], r.hp < 1e5 - 30 and s.hp < 1e5 - 25); t("not behind", back.hp == 1e5); t("stops bullets", not m.bullets.any(func(q): return q.k == "rat")); t("throws back", r.push.x > 100)
	# collars
	c = go(); var p0: float = m.power(c); m.dash(c, Vector2.LEFT); var d0 := c.dash_cd; c = go("clock"); m.dash(c, Vector2.LEFT); t("clock", is_equal_approx(c.dash_cd / d0, 0.8))
	c = go("oath"); t("oath", is_equal_approx(m.power(c) / p0, 1.15)); m.cats[1].down = true; t("oath broken", is_equal_approx(m.power(c) / p0, 1.0))
	for k in ["", "echo"]:
		c = go(k); m.spell = "frost"; r = rat(Vector2(850, 520)); run(0.04); m.spell_cd = 0; m.cast(c); run(0.8); var one := r.hp; t("echo waits %s %s" % [k, [Gear.echoes, c.down, m.state, m.spell, m.spell_cd, Gear.has(c, k)]], Gear.echoes.size() == (1 if k else 0)); run(1.4); t("echo comes " + k, Gear.echoes.is_empty() and (not k or r.hp < one or r.slow > 0 or r.stun > 0))
	print("line: %d fine, %d failed" % [ok, bad]); quit(); return true
