extends SceneTree
# walks through every menu state and presses every button that is safe to press
var n := 0; var m; var jobs: Array = []; var seen := {}; var drawn := 0; var bad := []
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n == 4: Save.mute = true; m.hud.draw.connect(func(): drawn += 1); plan()
	if n > 4:
		check()
		if jobs.is_empty(): print("states ", n - 5, " drawn ", drawn, " buttons seen ", seen.size(), " outside or overlapping: ", bad); return true
		jobs.pop_front().call(); m.hud.queue_redraw()
	return false
func check() -> void:
	var h = m.hud; if h.size.x < 500: return
	var f: Rect2 = h.full().grow(8)
	for q in h.hits: seen[q[1]] = true; if not f.encloses(q[0]) and q[1] not in ["line"]: bad.append([m.state, q[1], q[0]])
func plan() -> void:
	for q in [[0, 0], [1, 3], [3, 5]]:
		jobs.append(func(): Story.pretend(q[0], q[1]); Station.enter(m); Save.d.hard = q[0] == 3)
		for t in ["story", "squad", "watch"]: jobs.append(func(): Station.set_tab(t))
		for c in 4: jobs.append(func(): Station.set_tab("story"); Station.choose(c))
		jobs.append(func(): Station.set_tab("squad"))
		for k in Save.HEROES: jobs.append(func(): Station.set_who(k))
		for k in ["", "head", "body", "paws", "feet"]: jobs.append(func(): Station.set_who("rook"); Station.set_only(k))
		for i in 25: jobs.append(func(): Station.set_only(""); var a := Station.sorted(); if i < a.size(): Station.set_pick(a[i]))
		for i in 3: jobs.append(func(): if Station.pick: Station.act_wear(m, false))
		jobs.append(func(): if Station.pick and Save.can_pay(Save.price(Station.pick)): Station.act_raise(m))
		for i in 6: jobs.append(func(): Station.set_only(""); var a := Station.sorted(); if a: Station.set_pick(a[-1]); Station.act_scrap(m); Station.act_scrap(m))
		for l in ["gun", "trap", "core", "spell"]: jobs.append(func(): Station.set_who("rook"); if Save.d.els or l in ["gun", "trap"]: Station.toggle(l))
		for i in 6: jobs.append(watch_one.bind(i))
	for c in 4: for k in 6:
		jobs.append(func(): Story.pretend(c, k); Station.enter(m); Station.ch = c; Station.mi = k; Station.to_talk(m))
		jobs.append(func(): Story.begin(m, c, k))
		jobs.append(func(): m.finish(true); m.state = "won")
		if Story.CH[c].missions[k].has("last"): jobs.append(func(): Station.line = 0; m.state = "after")
		jobs.append(func(): m.banked = false; m.finish(false); m.state = "over")
	jobs.append(func(): Story.leave(); m.start_run("rook"))
	for w in [1, 4, 5, 9, 14, 23, 38]:
		jobs.append(func(): m.wave = w; m.open_break())
		jobs.append(func(): m.hud.pick(1))
		jobs.append(func(): m.state = "over")
		jobs.append(func(): m.state = "won"; for i in 9: m.find(Save.loot(9, i % 4), Vector2.ZERO))
	for c in [0, 1, 6, 7, 27]: jobs.append(func(): m.state = "play"; m.paused = true; m.owned = {}; for k in m.perks.keys().slice(0, c): m.owned[k] = 1)
	jobs.append(func(): m.offer = []; m.crate = {}; m.state = "break")

func watch_one(i: int) -> void:
	Station.set_tab("watch")
	if Save.allowed(true).size() > 2: Station.change(m, i % 2)
	else: Station.turn(m)
