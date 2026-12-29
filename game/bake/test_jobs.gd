extends SceneTree
# side jobs: data, texts, start, team, guard goal, unlock, saves; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func clean() -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.queue.clear(); m.boss = null
func longest(f: Callable) -> int:
	var a: Array = Story.CH.map(f); return a.max()
func who_knows(h: String) -> bool:      # has this one been met with the pretended progress
	return h in Save.d.heroes if Save.HEROES.has(h) else {"ivory": true, "tick": Save.d.done.has("2-5"), "king": Save.d.done.has("4-6"), "conductor": Save.d.done.has("5-6")}.get(h, false)
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n > 4: print("FAILED: a script error stopped the test"); quit(); return true
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"; var kinds := {}; var names := {}
	# the longest texts of the story are the limit
	var most := {"plot": longest(func(c): return c.plot.length()), "after": longest(func(c): return c.after.length())}
	for k in ["goal", "name", "type"]: most[k] = longest(func(c): return c.missions.map(func(q): return q[k].length()).max())
	most.line = longest(func(c): return c.missions.map(func(q): return (q.talk + q.get("last", [])).map(func(l): return l[1].length()).max()).max())
	most.last = longest(func(c): return c.missions.map(func(q): return q.get("last", []).size()).max())
	for c in Story.CH: for q in c.missions: names[q.name] = 1
	t("seven cats", Jobs.LIST.keys() == Arsenal.GUNS.keys().filter(func(k): return Arsenal.GUNS[k].has("own")).map(func(k): return Arsenal.GUNS[k].own) or Jobs.LIST.size() == Save.HEROES.size())
	for h in Jobs.LIST:
		var j: Dictionary = Jobs.LIST[h]; t(h + " three missions", j.missions.size() == 3); t(h + " needs", not Story.by_id(j.needs).is_empty() and not Jobs.LIST.has(j.needs.get_slice("-", 0)))
		for k in ["plot", "after"]: t("%s %s length %d" % [h, k, j[k].length()], j[k].length() > 40 and j[k].length() <= most[k])
		var forms := {}; var maps := {}
		for i in 3:
			var nm := Jobs.id(h, i); Jobs.pretend(h, i); t(nm + " open", Jobs.is_open(h, i) and not Jobs.is_done(h, i) and (i == 2 or not Jobs.is_open(h, i + 1))); t(nm + " gun not yet", h not in Save.d.own)
			var known: Array = Save.d.done.keys().filter(func(k): return not Jobs.LIST.has(str(k).get_slice("-", 0))).map(func(k): return Story.CH[int(str(k).get_slice("-", 0)) - 1].map)
			var pair: Array = ["rook", "boulder"] if i != 1 else [Save.d.heroes.back(), "rook"]; Save.d.pair = pair.duplicate(); var q: Dictionary = j.missions[i]
			Jobs.begin(m, h, i); var now: Dictionary = Story.now
			t(nm + " starts", now.id == nm and m.here == q.map and m.state == "play" and Jobs.running() and now.job == h and now.nr == i and Jobs.next_nr() == (i + 1 if i < 2 else -1)); t(nm + " street known", q.map in known or q.map == Story.CH[Story.next_up()[0]].map)
			t(nm + " leader", m.me.kind == h and m.cats[0] == m.me); t(nm + " pair untouched", Save.d.pair == pair)
			t(nm + " partner", m.cats.size() == 1 if q.has("alone") else m.cats.size() == 2 and m.cats[1].kind != h and m.cats[1].kind in pair)
			for k in ["goal", "name", "type"]: t("%s %s length %d" % [nm, k, q[k].length()], q[k].length() > 0 and q[k].length() <= most[k])
			t(nm + " name is new", not names.has(q.name)); names[q.name] = 1; t(nm + " talk", q.talk.size() in range(1, 5) and q.get("last", []).size() <= most.last and q.has("last") == (i == 2))
			for l in q.talk + q.get("last", []):
				t("%s speaker %s" % [nm, l[0]], Save.HEROES.has(l[0]) or (Story.WHO.has(l[0]) and Art.uim.has(Story.WHO[l[0]][1]))); t("%s %s is known by now" % [nm, l[0]], who_knows(l[0])); t("%s line length %d" % [nm, l[1].length()], l[1].length() <= most.line); t(nm + " no dash", not l[1].contains("—") and not l[1].contains(" - "))
			for k in q.get("pts", []).size():
				var p: Vector2 = Story.clear_spot(m, q.pts[k]); t("%s place %d reachable %s" % [nm, k, p], m.dist(p, q.pts[k]) < 60)
			if q.has("home"): t(nm + " home reachable", m.dist(Story.home, q.home) < 60)
			if q.kind == "guard": t(nm + " picture", Art.man.has(q.thing) and is_instance_valid(Story.cart) and Story.cart in m.decoys)
			if q.kind == "hunt": t(nm + " target", RatPack.KINDS.has(q.target))
			forms[q.kind + str(q.has("alone"))] = 1; kinds[q.kind] = 1; maps[q.map] = 1
			t(nm + " opens", q.opens == ([["own", h]] if i == 2 else [])); t(nm + " texts", Story.note(m) != "" or q.kind == "hold"); m.did = {"dash": 1, "trap": 1}; t(nm + " advice", Story.advice(m) != "" and Story.lost_text(m) != "")
			clean(); m.finish(true); t(nm + " done", Jobs.is_done(h, i) and Jobs.count(h) == i + 1); t(nm + " experience", Station.xp.has(h) and Station.xp.size() == m.cats.size()); t(nm + " result", Story.fresh == q.opens)
			if i == 2: t(h + " own gun", Save.d.own == [h] and Story.opens_text(["own", h])[1] == Arsenal.GUNS[Arsenal.own_gun(h)].name); m.finish(true); Jobs.begin(m, h, i, true); t(h + " hard", Story.hard and Story.now.level == q.level + 8 and Jobs.LIST[h].missions[i].level == q.level); clean(); m.finish(true); t(h + " once", Save.d.own == [h] and Save.d.done[nm] == 2 and Story.fresh.is_empty())
		t(h + " three kinds of mission", forms.size() == 3); t(h + " more than one street", maps.size() > 1)
	t("all kinds used", kinds.size() == 6)
	# the guard goal
	Jobs.pretend("sonjimon", 2); Jobs.begin(m, "sonjimon", 2); clean(); for c in m.cats: c.bot = false; c.max_hp = 1e6; c.hp = 1e6
	t("starts at zero", Story.share(m) == 0.0 and Story.aim_for(m) == Vector2.INF); m.me.position += Vector2(300, 0); t("arrow from afar", Story.aim_for(m) == Story.cart.position); for i in 100: m.step(0.02)
	t("time runs", Story.left < Story.now.time - 1.5 and Story.share(m) > 0.0); Story.cart.hp = 1e6; Story.left = 0.01; m.step(0.02); t("time is up", Story.done == -1 and Story.goal_mode()); for i in 400: if m.state == "play": m.step(0.02)
	t("won: " + m.state, m.state == "after")
	Jobs.begin(m, "sonjimon", 2); Story.cart.hp = 0; m.step(0.02); t("lost with the bench: " + Story.lost_text(m), m.state == "over" and Story.lost_text(m) == "The bench is lost")
	Story.begin(m, 0, 4); t("story after a job", not Jobs.running() and Story.now.id == "1-5" and Story.next_up() == [2, 0] or Story.next_up()[0] > 0); Story.leave()
	# saves: an old one without "own", one with finished jobs, one with ids nobody knows
	Jobs.pretend("vesper", 2); Save.d.done["vesper-3"] = 1; Save.d.done["rook-3"] = 1; Save.d.done["boulder-1"] = 2; var data: Dictionary = Save.d.duplicate(true); data.erase("own"); var cf := ConfigFile.new(); cf.set_value("story", "data", data); Save.open(cf)
	t("guns come back", "rook" in Save.d.own and "vesper" in Save.d.own and Save.d.own.size() == 2); t("jobs stay", Save.d.done["boulder-1"] == 2); t("nothing shown as new", Story.fresh.is_empty())
	for k in ["", "rook", "rook-", "rook-0", "rook-9", "rook-x", "nobody-1", "9-9", "0-1", "1-0", "2-3-4", "-1", "x-1"]: data.done[k] = 1; t("no mission: " + k, Story.by_id(k).is_empty())
	cf.set_value("story", "data", data); Save.open(cf); t("strange ids are safe", Save.d.own.size() == 2 and Story.next_up() == [3, 3]); t("ids", Story.by_id("rook-3").name == "Roll Call" and Story.by_id("5-6").name == "Final Stop")
	Story.pretend(4, 0); data = Save.d.duplicate(true); data.erase("own"); cf.set_value("story", "data", data); Save.open(cf); t("old save", Save.d.own.is_empty() and Jobs.any() and Jobs.LIST.keys().all(Jobs.met)); Save.d = Save.fresh(); t("nothing open at first", not Jobs.any())
	print("jobs: %d fine, %d failed" % [ok, bad]); quit(); return true
