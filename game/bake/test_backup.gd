extends SceneTree
# the backup code (round trip, thousands of damaged and forged ones), the spare save, putting back and undoing, the page
var n := 0; var m; var fine := 0; var bad := 0; const DIR := "user://test_backup/"
func want(what: String, ok: bool) -> void:
	if ok: fine += 1
	else: bad += 1; print("FAILED: ", what)
func text(n_: String) -> String: return FileAccess.get_file_as_string(DIR + n_)
func wipe() -> void: for f in ["save.cfg", "spare.cfg", "before.cfg"]: DirAccess.remove_absolute(DIR + f)
func same(a, b) -> bool: return var_to_str(a) == var_to_str(b)
func why(s: String) -> String: return Backup.open(s, m).get("why", "")
func _process(_d) -> bool:
	n += 1
	if n == 1: DirAccess.make_dir_recursive_absolute(DIR); Backup.root = DIR; wipe(); m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n == 4: codes(); damaged(); forged(); old_saves(); spare(); swap(); play()
	if n > 4 and n < 12: page(n)
	if n == 12: wipe(); DirAccess.remove_absolute(DIR); print("%d fine, %d FAILED" % [fine, bad]); return true
	return false
## a long game with a saved endless run in the state after wave w
func rich(w := 5) -> void:
	Story.pretend(4, 5); Save.d.done["rook-1"] = 1; Save.d.done["1-2"] = 2; Save.d.own = ["rook"]; Save.d.rank = 4; Save.d.at = 3; Save.d.taught = ["move", "gun", "cat_ash", "trait_split"]; Save.d.marks = {"day": {"key": Watch.day(), "best": 4, "got": 0}}; m.best = 23
	for k in Save.HEROES: Save.d.skill[k] = [0, 1, -1]; Save.d.gun[k] = "nailer"
	for q in Book.RATS: Save.d.book[q[0]] = 120
	Save.d.book["king+"] = 1; Book.catch_up(23); while Save.d.stash.size() < Save.STASH: Save.keep(Save.loot(6, 2))
	Save.d.collar = {"rook": "ninth"}; m.mode = ""; Story.leave(); m.start_run("rook"); m.wave = w; m.cleared = w; m.owned = {"Pounce": 1, "Domino": 1}; m.pouch = {"scrap": 77, "leather": 3, "powder": 1, "plate": 0}; m.seen = {"runner": 40}; m.met = {"foreman": 1}
	for i in 5: m.find(Save.loot(5, i % 4), Vector2.ZERO)
	m.open_break()
func codes() -> void:
	rich(); var d: Dictionary = Backup.plain(Save.d); var s := Backup.make(m); var q := Backup.open(s, m); print("full game: %d letters, first save: %d" % [s.length(), Backup.code({"d": Save.fresh(), "best": 0, "at": 1}).length()])
	want("round trip", q.has("d") and same(q.d, d) and q.best == 23 and q.lost == 0)
	if q.has("d"): for k in d: want("same " + k, same(q.d.get(k), d[k]))
	want("a run is in it", d.run.wave == 5 and d.run.owned.size() == 2 and d.run.offer.size() == 3)
	for c in [0, 1, 3, 4]: for k in [0, 2, 5]: Story.pretend(c, k); want("round trip %d-%d" % [c, k], same(Backup.open(Backup.make(m), m).get("d"), Save.d))
	Save.d = Save.fresh(); want("empty game", same(Backup.open(Backup.make(m), m).get("d"), Save.fresh()))
	var rx := RegEx.create_from_string("^NS1\\[[0-9A-Za-z]+\\]$"); want("safe signs only", rx.search(s) != null)
	var lines := ""; for i in range(0, s.length(), 61): lines += s.substr(i, 61) + "\r\n> "
	for t in [lines, "  " + s + "\n\n", "Here is my progress, keep it: " + s + " bye", s.replace("a", "a" + char(0x200b)), s.insert(900, char(0xa0) + " \t"), "\"" + s + "\"", char(0xfeff) + s, s + "\n" + s]: want("survives " + t.left(20).c_escape(), same(Backup.open(t, m).get("d"), d))
	for i in 300: var b := PackedByteArray(); for k in i % 23: b.append([0, 255, randi() % 256][randi() % 3]); want("letters and back", Backup.bytes(Backup.letters(b)) == b)
## nothing here may open, say a wrong thing, or change the game
func damaged() -> void:
	seed(9); rich(); var s := Backup.make(m); var before := var_to_str(Save.d); var abc := Backup.ABC; var ok := 0; var kinds := {}
	want("empty", why("") == "empty" and why(" \n ") == "empty"); want("foreign", why("hello") == "foreign" and why("https://example.com/?a=[1]") == "foreign" and why("NS1") == "foreign" and why("{\"d\":1}") == "foreign" and why("NS0[abc]") == "foreign")
	want("newer", why("NS2" + s.substr(3)) == "newer" and why("NS9999[x]") == "newer"); want("short", why(s.left(-1)) == "short" and why(s.left(400)) == "short" and why("NS1[") == "short"); want("broken", why("NS1[]") == "broken" and why("NS1[0]") == "broken" and why("NS1[zzzzzzz]") == "broken")
	for i in 4000:
		var t := s; var p := 4 + randi() % (s.length() - 5); var l := randi() % 40 + 1
		match i % 8:
			0: t[p] = abc[randi() % 62]
			1: t = s.erase(p, l)
			2: t = s.insert(p, abc[randi() % 62])
			3: t = s.left(p)
			4: t = s.left(p) + s.substr(p, l).reverse() + s.substr(p + l)
			5: t = s.left(p) + "]"
			6: t = "NS1["; for k in randi() % 300: t += abc[randi() % 62]
			7: t = s.to_lower() if i % 16 == 7 else s.left(p) + char(randi() % 50000 + 200) + s.substr(p + 1)
		if t.replace("]", "") == s.replace("]", "") : continue
		var q := Backup.open(t, m); if i % 8 == 6 and not t.ends_with("]"): t += "]"; q = Backup.open(t, m)
		if q.has("d"): ok += 1; print(i % 8, " opened: ", t.left(60))
		kinds[q.get("why", "?")] = kinds.get(q.get("why", "?"), 0) + 1
	want("4000 damaged codes stay shut", ok == 0); want("each has its sentence", kinds.keys().all(func(k): return Backup.WHY.has(k))); want("nothing changed", var_to_str(Save.d) == before); print("damaged: ", kinds)
## codes with a right checksum and wild content: whatever comes out must be playable
func wild(deep := 0):
	match randi() % (13 if deep < 3 else 10):
		0: return null
		1: return randi() % 2 == 0
		2: return [0, -1, 5, 999999999999, -9223372036854775807, 41][randi() % 6]
		3: return [NAN, INF, -INF, 0.5, 1e300][randi() % 5]
		4: return ["", "rook", "shotgun", "nobody", "1-1", "../x", "head", "runner", "break", "Pounce", "fire"][randi() % 11]
		5: return "x".repeat(randi() % 500)
		6: return Vector2(1, 2)
		7: return PackedByteArray([1, 2, 3])
		8: return {"set": "runner", "slot": "head", "rar": 99, "lvl": -4}
		9: return &"rook"
	var a := []; for i in randi() % 5: a.append(wild(deep + 1))
	if randi() % 2: return a
	var o := {}; for x in a: o[["rook", "set", "slot", "scrap", "wave", "cats", "map", 7, null, "day"][randi() % 10]] = x
	return o
func spoil(v, deep := 0):      # changes one thing somewhere inside
	if (v is Dictionary or v is Array) and v.size() and (deep == 0 or randf() < 0.8):
		var k = v.keys().pick_random() if v is Dictionary else randi() % v.size()
		if randf() < 0.12 and v is Dictionary: v.erase(k)
		else: v[k] = spoil(v[k], deep + 1)
		return v
	return wild()
func shape(a, b) -> bool: return a.keys() == b.keys() and a.keys().all(func(k): return typeof(a[k]) == typeof(b[k]))
func forged() -> void:
	seed(5); rich(); var d: Dictionary = Save.d.duplicate(true); var runs := 0; var states := {}; Save.mute = true
	for i in 2500:
		var e: Dictionary = d.duplicate(true); for k in 1 + i % 6: spoil(e)
		if i % 25 == 0: for k in e: e[k] = wild()
		if i % 5 == 0: e.run = spoil(e.run) if e.get("run") is Dictionary and e.run else wild()
		var q := Backup.open(Backup.code({"d": e, "best": wild(), "at": wild()}), m)
		if not q.has("d"): want("forged %d opens" % i, false); continue
		if not shape(q.d, Save.fresh()): want("shape %d" % i, false)
		if i % 6: continue
		Backup.take(m, q.d, q.best); numbers()      # use everything the way the menus do
		if Save.d.run: runs += 1; Watch.resume(m); states[m.state] = states.get(m.state, 0) + 1; if m.state == "break": m.hud.next()
		Station.enter(m)
	want("wild runs were played", runs > 100); print("forged: runs resumed ", runs, " ", states)
	for t in [{"x": 1}, [], 5, {"d": 5}, {"d": []}]: var raw: Dictionary = t if t is Dictionary else {"d": t}; want("not a save", why(Backup.code(raw)) == "broken")
	var node := Node.new(); var enc := var_to_bytes_with_objects({"d": {"done": node}, "best": 1}); var z := PackedByteArray([0, enc.size() >> 8 & 255, enc.size() & 255]); z.append_array(enc.compress(FileAccess.COMPRESSION_DEFLATE)); var all := Backup.digest(z); all.append_array(z); node.free()
	var q := Backup.open("NS1[" + Backup.letters(all) + "]", m); want("no objects", q.has("why") or q.d.done.is_empty())
	var bomb := PackedByteArray(); bomb.resize(3000000); z = PackedByteArray([255, 255, 255]); z.append_array(bomb.compress(FileAccess.COMPRESSION_DEFLATE)); all = Backup.digest(z); all.append_array(z); want("no bomb", why("NS1[" + Backup.letters(all) + "]") == "broken"); Save.mute = false
func numbers() -> void:
	for h in Save.HEROES: Save.stats(h); Save.gun(h); Skill.picks(h); Save.level(h); Station.fresh_cat(h)
	for w in [true, false]: for h in Save.pair(w): Save.build(h).free()
	for it in Save.d.stash: Save.price(it); Save.bonus(it); Save.scraps(it)
	for s in Book.SIDES: for i in Book.pages(s).size(): Book.have(s, i)
	Rank.now(); Story.next_up(); Watch.best("day"); Watch.got("week"); Stall.enter()
func old_saves() -> void:
	wipe(); var cf := ConfigFile.new(); cf.set_value("run", "best", 7); cf.set_value("run", "sound", false); cf.save(DIR + "save.cfg"); var to := ConfigFile.new()
	want("save from before the story", Backup.read(to) and to.get_value("run", "best") == 7 and not to.get_value("run", "sound") and not Backup.rescued); Save.open(to); want("opens as a new story", Save.d.done.is_empty() and Save.d.heroes == ["rook"])
	wipe(); cf = ConfigFile.new(); cf.set_value("story", "data", {"done": {"1-1": 1, "1-2": 1}, "heroes": ["rook", "boulder"], "old_thing": 5}); cf.set_value("run", "best", 3); cf.save(DIR + "save.cfg"); to = ConfigFile.new(); want("save with fewer keys", Backup.read(to)); Save.open(to); want("knows its missions", Save.d.done.size() == 2 and not Save.d.has("old_thing") and Save.d.stash == [])
	var q := Backup.open(Backup.code({"d": {"done": {"1-1": 1, "9-9": 1, "nobody-1": 1}, "heroes": ["boulder", "ghost"], "hat": 3}, "best": 3}), m); want("old code", q.has("d") and q.d.done.size() == 1 and q.d.heroes == ["rook", "boulder"] and q.lost == 4 and q.at == 0)
	wipe(); want("first start", not Backup.read(ConfigFile.new()) and not Backup.rescued)
func start() -> bool:
	var cf := ConfigFile.new(); Save.d = Save.fresh(); m.best = 0; var ok := Backup.read(cf)
	if ok: Save.open(cf); m.best = cf.get_value("run", "best", 0)
	return ok
func spare() -> void:
	wipe(); Backup.last = ""; Backup.spare_n = -1; Story.pretend(1, 2); m.best = 9; m.save(); Save.d.done["2-3"] = 1; m.save(); want("spare is the save before", Backup.done_in(Backup.at_disk("spare.cfg")) == 8 and Backup.done_in(Backup.at_disk("save.cfg")) == 9)
	want("good start", start() and not Backup.rescued and Save.d.done.size() == 9 and Backup.done_in(Backup.at_disk("spare.cfg")) == 9); var whole := text("save.cfg")
	for t in ["", "garbage", whole.left(200), whole.left(whole.length() / 2), whole.left(whole.find("[run]") + 6), "[story]\n\ndata=5\n[run]\nbest=1\n", "[story]\n\ndata={}\n[run]\nbest=0\n"]:
		Backup.put_file("save.cfg", t); want("spare steps in for " + t.left(12).c_escape(), start() and Backup.rescued and Save.d.done.size() == 9 and m.best == 9 and text("save.cfg") == Backup.last)
	DirAccess.remove_absolute(DIR + "save.cfg"); want("spare steps in for a lost save", start() and Backup.rescued and Save.d.done.size() == 9)
	Backup.put_file("spare.cfg", "garbage"); want("broken spare does not matter", start() and not Backup.rescued and Save.d.done.size() == 9 and Backup.done_in(Backup.at_disk("spare.cfg")) == 9)
	Save.d = Save.fresh(); m.save(); m.save(); m.save(); want("an empty game never eats the spare", Backup.done_in(Backup.at_disk("spare.cfg")) == 9 and start() and Backup.rescued and Save.d.done.size() == 9)
	Backup.put_file("save.cfg", "x"); Backup.put_file("spare.cfg", "y"); want("both broken: a new game", not start())
func swap() -> void:
	wipe(); Backup.last = ""; Backup.spare_n = -1; Backup.back = null; Story.pretend(0, 3); m.best = 2; var s := Backup.make(m); Story.pretend(3, 1); m.best = 14; Book.catch_up(14); m.save(); var mine := var_to_str(Save.d)
	Backup.enter(m); Backup.got(m, "junk"); want("junk says why", Backup.warn and Backup.note == Backup.WHY.foreign and Backup.found.is_empty()); Backup.got(m, s); want("waits for an answer", not Backup.found.is_empty() and var_to_str(Save.d) == mine); Backup.leave(); want("no is no", Backup.on and Backup.found.is_empty() and var_to_str(Save.d) == mine and m.best == 14)
	Backup.got(m, s); Backup.use(m); want("replaced", Save.d.done.size() == 3 and m.best == 2 and start() and not Backup.rescued and Save.d.done.size() == 3 and m.best == 2)
	Backup.back = null; Backup.enter(m); want("way back outlives a restart", Backup.back != null); Backup.revert(m); want("undone", var_to_str(Save.d) == mine and m.best == 14 and start() and Save.d.done.size() == 19)
	Backup.revert(m); want("and back again", Save.d.done.size() == 3 and m.best == 2); Backup.leave(); want("closed", not Backup.on)
	Save.mute = true; var disk := text("save.cfg"); rich(); Backup.put(m, Backup.open(s, m)); want("test links never save", text("save.cfg") == disk and Save.d.done.size() == 3); Save.mute = false
func play() -> void: rich(); var s := Backup.make(m); Save.d = Save.fresh(); Backup.put(m, Backup.open(s, m)); Watch.resume(m); want("a run goes on from a code", m.state == "break" and m.wave == 5 and m.owned.size() == 2 and m.pouch.scrap == 77 and m.cats.size() == 2); Station.enter(m); m.state = "title"
func page(i: int) -> void:
	var h = m.hud; if i == 5: Backup.on = false; Backup.back = null; wipe(); return
	if i == 6: want("button on the title", "backup" in h.hits.map(func(q): return q[1])); Backup.enter(m); return
	if i == 8: Backup.back = Backup.snap(m)
	if i == 10: Backup.found = Backup.open(Backup.make(m), m)
	var names: Array = h.hits.map(func(q): return q[1])
	if i == 8: want("page", "copy" in names and "restore" in names and "undo" not in names)
	if i == 10: want("page with a way back", "undo" in names)
	if i == 11: want("question", "keep" in names and "use" in names and "copy" not in names)
	for a in h.hits.size(): want("inside " + h.hits[a][1], h.full().grow(8).encloses(h.hits[a][0])); for b in a: want("%s over %s" % [h.hits[a][1], h.hits[b][1]], not h.hits[a][0].grow(-4).intersects(h.hits[b][0].grow(-4)))
