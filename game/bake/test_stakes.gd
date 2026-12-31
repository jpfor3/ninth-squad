extends SceneTree
# going home or staying, Instinct places and levels, merged pieces, the ultimate from bosses; run like the others
var ok := 0; var bad := 0; var m
func t(n: String, v: bool) -> void:
	if v: ok += 1
	else: bad += 1; print("FAILED ", n)
func begin() -> void: Story.leave(); m.mode = ""; m.start_run("rook"); m.state = "play"
func _init() -> void: go.call_deferred()
func go() -> void:
	m = load("res://main.tscn").instantiate(); root.add_child(m); await process_frame; m.set_process(false); Save.mute = true; Save.d = Save.fresh(); Save.d.bag = 40; Twist.force = "none"
	# falling costs half of what came after the last boss
	begin(); m.wave = 7; m.haven = {"pouch": {"scrap": 100, "leather": 5, "powder": 0, "plate": 0}, "bag": [], "bags": []}; m.pouch = {"scrap": 300, "leather": 5, "powder": 9, "plate": 0}
	var a := {"set": "night", "slot": "body", "rar": 3, "lvl": 0}; var b := {"set": "runner", "slot": "feet", "rar": 0, "lvl": 0}; m.haven.bag = [b.duplicate()]; m.bag = [b.duplicate(), b.duplicate(), a.duplicate(), b.duplicate()]
	m.lose(); t("scrap %d" % m.pouch.scrap, m.pouch.scrap == 200); t("safe leather", m.pouch.leather == 5); t("powder %d" % m.pouch.powder, m.pouch.powder == 5); t("pieces %d" % m.bag.size(), m.bag.size() == 3 and m.bag.any(func(q): return q.rar == 3)); t("says so", Watch.cut)
	# spent below the safe amount: nothing more to lose
	begin(); m.wave = 7; m.haven = {"pouch": {"scrap": 100}, "bag": [], "bags": []}; m.pouch.scrap = 40; m.lose(); t("spent", m.pouch.scrap == 40 and not Watch.cut)
	# home keeps all, and the next run is not spared
	begin(); m.wave = 5; m.cleared = 5; m.pouch.scrap = 300; m.state = "street"; Watch.go_home(m); t("home", m.pouch.scrap == 300 and m.state == "over" and m.left and not Watch.cut)
	begin(); m.wave = 3; m.pouch.scrap = 300; m.lose(); t("before the first boss", m.pouch.scrap == 150)
	begin(); m.mode = "day"; m.wave = 3; m.pouch.scrap = 300; m.lose(); t("night order untouched", m.pouch.scrap == 300); m.mode = ""
	begin(); m.wave = 5; m.pouch.scrap = 77; m.end_wave(); t("a boss makes it safe", m.haven.pouch.scrap == m.pouch.scrap and m.haven.pouch.scrap >= 77)
	begin(); t("fresh run", m.haven.pouch.scrap == 0 and m.haven.bag.is_empty() and not Watch.stayed(m)); m.wave = 10; t("stayed", Watch.stayed(m))
	# places and levels
	begin(); for i in 60:
		m.open_break(); if m.offer.is_empty(): break
		for k in m.offer: t("fits " + k, Habits.fits(m, k)); t("text " + k, "%" not in Habits.text(m, k).replace("% ", "").replace("%.", ""))
		m.picked = m.offer[0]; Habits.gain(m, m.picked)
	t("eight places: %d" % m.owned.size(), m.owned.size() == Habits.PLACES); t("levels", m.owned.keys().all(func(k): return m.owned[k] >= 1 and m.owned[k] <= Habits.top(k)))
	m.owned = {}; for k in Habits.WORTH: m.owned[k] = 3; t("worth " + k, Habits.at(m, k) == Habits.WORTH[k][2] and m.perks.has(k) and Habits.TELL.has(k))
	for k in Habits.WORTH: t("line " + k, not Habits.TELL[k][0].is_empty() and Habits.TELL[k].size() == 3)
	m.owned = {}; for k in m.perks.keys().slice(0, 12): m.owned[k] = 1
	t("old run with twelve cards", m.perks.keys().all(func(k): return k in m.owned or not Habits.fits(m, k)))
	begin(); var hp: float = m.me.max_hp; Habits.gain(m, "Heavy Paws"); t("heavy", m.me.max_hp == hp + 60 and Habits.top("Heavy Paws") == 1); var pw: float = m.power(m.me); m.owned["Glass Jaw"] = 1; t("glass", is_equal_approx(m.power(m.me), pw * 1.4)); var tr: int = m.max_traps(m.me); m.owned["All In"] = 1; t("all in", m.max_traps(m.me) == maxi(1, tr - 1))
	# pieces lying together
	begin(); for i in 6: m.drop("scrap", Vector2(300, 500)); m.drops[-1].v = Vector2.ZERO
	for i in 60: m.tick_drops(0.02)
	t("one pile: %d" % m.drops.size(), m.drops.size() == 1 and m.drops[0].n == 6); m.pouch.scrap = 0; m.collect(m.drops[0]); m.drops.clear(); t("worth all: %d" % m.pouch.scrap, m.pouch.scrap == 24)
	# the ultimate
	begin(); m.wave = 5; m.me.ult = 0; var r = Bosses.create(0).start(1.0); r.position = Vector2(900, 500); m.world.add_child(r); m.rats.append(r); m.boss = r; m.hurt_rat(r, r.max_hp * 0.5, m.me); t("half a boss: %.2f" % m.me.ult, m.me.ult > 0.5 and m.me.ult < 0.75); var u: float = m.me.ult; r.hurt_chain(m, 99999); t("chain", m.me.ult > u + 0.1)
	begin(); if m.cats.size() > 1: m.cats[1].down = true; m.cats[1].revive = 0.99; m.cats[1].position = m.me.position + Vector2(10, 0); m.me.ult = 0; for i in 9: m.tick_cat(m.cats[1], 0.05)
	if m.cats.size() > 1: t("helped up", not m.cats[1].down and is_equal_approx(m.me.ult, 0.25))
	print("stakes: %d fine, %d failed" % [ok, bad]); quit()
