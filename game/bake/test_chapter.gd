extends SceneTree
# chapter six and the new rats and bosses in the story: order, goals, lamps, sleepwalkers, high water, rewards, old saves; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func clean() -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.queue.clear()
func go(c: int, k: int, hard := false) -> void:
	Story.pretend(c, k); Save.d.pair = ["rook", "boulder"]; Story.leave(); m.mode = ""; Story.begin(m, c, k, hard)
	for x in m.cats: x.bot = false; x.max_hp = 1e6; x.hp = 1e6
func calm(s: float) -> void: for i in int(s / 0.05): clean(); m.step(0.05)
func rat(at: Vector2, kind := "runner") -> Actor: var r: Actor = m.spawn(kind, at); r.traits = []; r.max_hp = 1e5; r.hp = 1e5; return r
func away() -> void: for c in m.cats: c.position = Vector2(800, 900)
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"
	order(); missions(); lamps(); walkers(); water(); three(); bosses(); rewards(); old()
	print("chapter: %d fine, %d failed" % [ok, bad]); quit(); return true
func order() -> void:
	t("six chapters", Story.CH.size() == 6)
	for k in Recruits.KINDS: t("introduced " + k, Nights.first(k) >= 12 and Nights.first(k) < 36)
	for c in 6: for k in 6: Story.pretend(c, k); Story.hard = false; Story.now = {"id": Story.id(c, k), "level": 1}; var a := Nights.met(Story.id(c, k)); t("known only %s" % Story.now.id, a.all(func(x): return Nights.first(x) < c * 6 + k) and (c > 1 or a.is_empty()))
	Story.leave()
	for h in Jobs.LIST: for q in Jobs.LIST[h].missions: if q.has("often"): t("often known " + q.name, Nights.first(q.often) < Nights.place(h + "-1") + 1)
func missions() -> void:
	for q in [[2, 1], [2, 3], [2, 4], [3, 1], [4, 0], [5, 0], [5, 1], [5, 2], [5, 3], [5, 4], [5, 5]]:
		for hard in [false, true]:
			go(q[0], q[1], hard); var w: Dictionary = Story.now; var i: String = w.id; t("starts " + i, m.state == "play" and m.here == w.get("map", Story.CH[q[0]].map))
			for l in w.talk + w.get("last", []): t("%s speaker %s" % [i, l[0]], Save.HEROES.has(l[0]) or (Story.WHO.has(l[0]) and Art.uim.has(Story.WHO[l[0]][1]))); t("%s short, little shouting" % i, l[1].length() < 175 and l[1].count("!") < 2)
			for o in w.opens: t("%s icon %s" % [i, o], Art.uim.has(Story.opens_text(o)[0]))
			for s in Story.spots: if s.p.x > 0: t("%s spot reachable" % i, not m.solid(s.p, 20))
			if w.has("new"): var c: int = m.queue.count(w.new) + m.rats.filter(func(r): return r.kind == w.new).size(); t("%s brings %s" % [i, w.new], c >= 1)
func lamps() -> void:
	go(5, 0); clean(); var s: Dictionary = Story.spots[0]; for c in m.cats: c.position = s.p
	calm(3.0); t("lamp lit", s.ok and Story.done == 1); away()
	var g := rat(s.p, "glider"); g.speed = 0
	for i in int((Nights.SNUFF - 1.0) / 0.05): g.position = s.p; g.stun = 0; Nights.step(m, 0.05)
	t("not yet out", s.ok); t("hint", "glider" in Nights.note() and Nights.threat() == s.p); m.me.position = s.p
	for i in 60: g.position = s.p; Nights.step(m, 0.05)
	t("a cat keeps it burning", s.ok); away()
	for i in int(Nights.SNUFF / 0.05) + 4: g.position = s.p; g.stun = 0; Nights.step(m, 0.05)
	t("lamp out", not s.ok and Story.done == 0 and g.st.has("fed")); t("he has enough", Nights.steal(m, g) == Vector2.INF)
func walkers() -> void:
	go(5, 1); away(); t("eight of them", Story.spots.size() == 8)
	calm(4.5); var s: Dictionary = Story.spots[0]; t("first one walks", s.node.visible); m.me.position = s.p; var p: Vector2 = s.p
	calm(0.4); t("stops beside a cat", s.p.distance_to(p) < 6)
	for i in 60: clean(); m.me.position = s.p; m.step(0.05); if s.ok: break
	t("wakes", s.ok and Story.done == 1); away(); m.me.position = Vector2(60, 900); m.cats[1].position = Vector2(60, 900)
	calm(20.0); t("wide awake he runs home", s.node == null)
	for i in 6000:
		if m.state != "play": break
		clean(); for c in m.cats: c.position = Vector2(60, 930)
		m.step(0.05)
	t("three gone is lost %s %d" % [m.state, Nights.gone], m.state != "play" and Nights.gone == 3 and Story.lost_text(m) == "Three walked on")
func water() -> void:
	t("puddles as before", Nights.deep() == 1.0 or Story.now.has("flood")); go(5, 2); t("high water", Nights.deep() == Nights.DEEP); t("the Harbour Master is there", is_instance_valid(Nights.friend)); clean(); away()
	var a: Array[Actor] = []; for i in 5: a.append(rat(Nights.friend.position + Vector2(60 + 8 * i, 0)))
	Nights.tide = 0.0; Nights.step(m, 0.05); t("he pushes them back", a.all(func(r): return r.push.x > 100 and r.slow > 2)); t("and rests", Nights.tide > 9)
func three() -> void:
	go(5, 4); away(); var seen := []
	for i in 400:
		m.queue.clear(); m.step(0.05)
		for r in m.rats.duplicate(): if r != Story.mark: r.queue_free(); m.rats.erase(r)
		if is_instance_valid(Story.mark) and not Story.mark.dead: seen.append(Story.mark.kind); Story.mark.st.erase("down"); m.kill(Story.mark, m.me, false)
		if Story.done < 0 or m.state != "play": break
	t("three targets %s" % [seen], seen == ["drummer", "digger", "umbrella"])
func bosses() -> void:
	for q in [[5, 3, Piper], [5, 5, Lamps]]: go(q[0], q[1]); t("boss %d" % q[1], is_instance_of(m.boss, q[2]))
	go(2, 4); t("no boss in the first wave", m.boss == null and not Story.boss_now())
	for i in 900:
		if m.boss: break
		if m.state == "break": m.next_wave()
		if Story.part < 3 or not m.queue.is_empty(): clean()
		m.step(0.05)
	t("the Harbour Master comes last %d" % Story.part, m.boss is Diver)
func rewards() -> void:
	go(5, 1); m.bag.clear(); m.finish(true); t("a purple piece", m.bag.any(func(x): return x.rar == 3)); go(5, 1); Save.d.done["6-2"] = 1; m.bag.clear(); Story.finish(m); t("only once", Story.fresh.is_empty())
	go(5, 3); t("collar not yet", "lamp" not in Save.d.collars); m.finish(true); t("collar", "lamp" in Save.d.collars and "6-4" in Save.d.done)
	go(5, 5); m.finish(true); t("all done", Story.next_up() == [5, 5] and Story.is_done(5, 5))
	Save.d.collar = {"rook": "lamp"}; Story.leave(); m.start_run("rook"); m.street = {"map": 0, "rule": "", "gift": "", "boss": 0}; clean(); m.me.bot = false; m.me.position = Vector2(800, 520); var near := rat(Vector2(850, 520)); near.speed = 0
	var h := near.hp; for i in 8: var r := rat(Vector2(870, 520)); m.kill(r, m.me, false)
	t("every eighth rat makes the little lamp flare", near.hp < h)
func old() -> void:
	Story.pretend(4, 5); Save.d.done["5-6"] = 1; Save.d.done["3-5"] = 2; Story.catch_up(); t("an old save finds the new chapter open", Story.is_open(5, 0) and Story.next_up() == [5, 0] and not Story.is_open(5, 1)); t("Storm Watch stays done", Save.d.done["3-5"] == 2)
	Story.pretend(5, 5); Save.d.done["6-6"] = 1; Save.d.collar = {"rook": "lamp"}; var q := Backup.open(Backup.make(m), m); t("backup keeps it", q.has("d") and q.d.done.has("6-6") and q.d.collar.get("rook", "") == "lamp" and q.lost == 0)
