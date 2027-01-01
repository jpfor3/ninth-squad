class_name Watch
## The Long Watch: what a wave holds, the choice of streets, the saved run, the Night Order (daily) and the weekly rule.
const BONE := Kit.BONE
const SOFT := Kit.SOFT
const RIFT := Kit.RIFT
const AMB := Kit.AMB
## what makes a street harder: name, text, icon
const RULES := {
	"fast": ["Quick paws", "All rats run 20% faster.", "k_mat_rotor"], "thick": ["Thick hides", "All rats have 30% more health.", "mat_plate"], "officers": ["Officers", "Three more elites in every wave.", "mat_claw"],
	"thin": ["Thin air", "Your dash takes 50% longer.", "dash"], "glass": ["Glass whiskers", "Everyone deals and takes 30% more.", "k_mat_vial"], "medicine": ["Bad medicine", "No healing between waves.", "gadget_medkit"],
	"fuse": ["Short fuse", "Five more bombers in every wave.", "k_gadget_mine"], "nest": ["Sniper nest", "Snipers in every wave, fewer runners.", "mat_lens"], "wall": ["Shield wall", "Many more shields, and a medic behind them.", "gadget_barrier"],
	"stubborn": ["Stubborn rats", "Every eighth rat you beat gets up again.", "k_mat_sinew"], "gulls": ["Gulls", "Loot on the ground is gone after 8 seconds.", "mat_leather"]}
const GIFTS := {
	"scrap": ["Rich street", "50% more scrap.", "mat_scrap"], "mats": ["Supply depot", "Twice the leather, powder and plate.", "mat_leather"], "armour": ["Armoury", "Better armour, and more of it.", "armor_bulwark_body"],
	"cheap": ["Old workshop", "Workshop costs 30% less.", "k_mat_part"], "xp": ["Hard lessons", "Twice the experience.", "collar_ninth"],
	"springs": ["Trap maker", "Two more traps for every cat.", "trap_snap"], "early": ["Good night's sleep", "Each wave starts with half an ultimate.", "collar_clock"]}
const WEEKS := {
	"bosses": ["Bosses only", "Every wave is a boss with a few guards."], "borrowed": ["Borrowed guns", "You get another gun in every wave."],
	"one": ["One of nine", "No partner and a third fewer rats. You deal 40% more, take 25% less."], "elites": ["Officers' week", "A third of the rats, but all of them elites."]}
const NAMES := ["The Foreman", "Iron Colossus", "Brood Mother", "The Rat King", "The Conductor", "The Piper", "The Harbour Master", "The Lamplighters"]
const PRIZE := {"day": [[5, "150 scrap"], [10, "Rare armour"]], "week": [[5, "250 scrap"], [10, "Epic armour"]]}
static var lent := false          # Night Order: cats without your levels and armour
static var force: Array = []      # the team of a saved run
static var side := ""             # chosen tab: "", day, week
static var sure := false
# ---------------------------------------------------------------- dates and dice
static var shift := 0             # tests look at other days
static func day() -> int: return shift + int(Time.get_unix_time_from_datetime_dict(Time.get_date_dict_from_system())) / 86400
static func week() -> int: return (day() + 3) / 7      # starts on Monday
static func week_rule(w: int) -> String: return WEEKS.keys()[w % WEEKS.size()]
static func dice(s: int, salt: int) -> RandomNumberGenerator: var r := RandomNumberGenerator.new(); r.seed = hash([s, salt]); return r
static func mix(r: RandomNumberGenerator, a: Array) -> Array:
	for i in range(a.size() - 1, 0, -1): var j := r.randi_range(0, i); var q = a[i]; a[i] = a[j]; a[j] = q
	return a
static func order(key: int) -> Dictionary:
	var r := dice(key, 9); var c := mix(r, Save.HEROES.keys()); var e := mix(r, Arsenal.TINT.keys())
	return {"cats": [c[0], c[1]], "gun": mix(r, Arsenal.common())[0], "trap": mix(r, Arsenal.TRAPS.keys())[0], "core": e[0], "spell": e[1], "map": r.randi_range(0, Maps.LIST.size() - 1)}
# ---------------------------------------------------------------- a run
static func on(g, r: String) -> bool: return g.street.get("rule", "") == r
static func gift(g, r: String) -> bool: return g.street.get("gift", "") == r
static func weekly(g, r: String) -> bool: return g.mode == "week" and week_rule(g.run_key) == r
static func start(h, mode: String) -> void: h.g.mode = mode; Story.leave(); sure = false; h.start(order(day()).cats[0] if mode == "day" else Save.pair(true)[0])
## called by start_run before the cats are built
static func prepare(g) -> void:
	if Story.now: g.mode = ""
	g.run_key = day() if g.mode == "day" else week() if g.mode == "week" else 0; g.run_seed = hash([g.mode, g.run_key]) if g.mode else randi()
	g.street = {} if Story.now else {"map": 0, "rule": "", "gift": "", "boss": 0}; g.shape = ""; g.one_gate = -1; g.xp_more = 0; g.full = false; g.rank = maxi(1, g.sim_rank) if g.sim else Rank.now() if g.mode == "" and Story.now.is_empty() else 1; g.heat = Heat.pick(g); g.met = {}; g.asked = 0; g.edition = 3; g.prize = ""; lent = g.mode == "day"
	if lent: var o := order(g.run_key); g.street.map = o.map; g.core = o.core; g.spell = o.spell; g.trap_kind = o.trap
static func team(g, t: Array) -> Array:
	if force: return force.duplicate()
	if g.mode == "day": return order(g.run_key).cats.duplicate()
	return [t[0]] if weekly(g, "one") else t
static func equip(g) -> void: if g.mode == "day" and force.is_empty(): g.arm(g.me, order(g.run_key).gun)
static func power(g) -> float: return (1.3 if on(g, "glass") else 1.0) * (1.4 if weekly(g, "one") else 1.0)
# ---------------------------------------------------------------- waves
static func boss_type(g) -> int: return Bosses.weekly(g, g.wave) if weekly(g, "bosses") else int(g.street.boss)
static func is_boss(g, n: int) -> bool: return n % 5 == 0 or weekly(g, "bosses")
static func boss(g) -> Boss:
	var i: int = g.wave / 5 - 1; var k := 1.0 + 1.1 * mini(i, 2) + 0.7 * maxi(0, i - 2)      # later ones grow more slowly
	if weekly(g, "bosses"): k = 0.55 + 0.22 * (g.wave - 1)
	var b := boss_type(g); return Bosses.create(b).start(k * (1.0 if long(g) == 1 else 1.5 if Team.on else 2.0) * Heat.TOUGH[g.heat] * Team.heavy() * (0.7 if b == 3 else 1.0) * (1.25 if Rank.on(g, 9) else 1.0))
## the endless mode has long waves: this many times the rats, and they toughen faster and faster, so that every run ends. They do not bring more home in the
## same measure: per wave a quarter more than the short waves did. The Night Order, the week and runs from before (edition 0 and 1) keep their length
static func long(g) -> float:
	if g.edition < 2 or g.mode != "" or Story.now: return 1.0
	var f := minf(3.5, 2.2 + 0.06 * g.wave); return 1 + (f - 1) * 0.5 if Team.on else f      # players together have more rats already
static func share(g) -> float: var f := long(g); return 1.25 / f if f > 1 else 1.0
static func grit(g) -> float: return STEEP * (0.5 if Team.on else 1.0) * pow(maxi(0, g.wave - 1), 2) if long(g) > 1 else 0.0
static var STEEP := 0.007
static func fill(g) -> void:
	var n: int = g.wave; var r := dice(g.run_seed, n); var q: Array[String] = g.queue; var small := is_boss(g, n)
	var runners := mini(14 + n * 6, 60) if n > 4 else 32 + n * 3; var troopers: int = {1: 3, 2: 8, 3: 10, 4: 12}.get(n, mini(3 + n * 2, 18)); var shields: int = {1: 0, 2: 0, 3: 4, 4: 5}.get(n, mini(n + 1, 16)); g.shape = ""; g.one_gate = -1
	if small: runners = 6 + mini(n, 30); troopers = mini(n / 2, 14); shields = n / 5
	if on(g, "wall") and not small: var more := mini(10, 4 + n / 3); shields += more; runners -= more
	for i in runners: q.append("runner")
	for i in troopers: q.append("trooper")
	for i in shields: q.append("shield")
	if not small:
		for k in RatPack.KINDS:
			var s: Dictionary = RatPack.KINDS[k]
			if n >= s.wave: for i in clampi(int((n - s.wave + 1) * s.weight), 1, s.get("most", 6)): q.append(k); if runners > 6: q.erase("runner"); runners -= 1
		Recruits.fill(g, q)
		for e in [["fuse", "bomber", 5, 5], ["nest", "sniper", 3, 9], ["wall", "medic", 1, 1]]:
			if on(g, e[0]): for i in e[2]: q.append(e[1])
			if on(g, e[0]): for i in e[3]: q.erase("runner")
		if n >= 7:      # some waves have a shape
			var d := r.randf(); g.shape = "column" if d < 0.25 else "quiet" if d < 0.45 else ""
			if g.shape == "column": g.one_gate = r.randi_range(0, g.gates.size() - 1); for i in 8: q.append("runner")
	var once := q.duplicate(); for i in int(once.size() * (long(g) - 1)): q.append(once[r.randi_range(0, once.size() - 1)])
	mix(r, q)
	if weekly(g, "one"): q.resize(q.size() * 2 / 3)
	if g.shape == "quiet": q.resize(q.size() / 2); for i in 3 + n / 10: q.insert(r.randi_range(0, q.size()), "elite")
	if n == 3 and g.core == "": q.insert(q.size() / 2, "core")
	elif n > 5 and not small: for i in n / 4: q.insert(r.randi_range(0, q.size()), "elite")
	if on(g, "officers"): for i in 3: q.insert(r.randi_range(0, q.size()), "elite")
	if weekly(g, "elites"): var c := maxi(4, q.size() / 3); q.clear(); for i in c: q.append("elite")
	if weekly(g, "borrowed") and n > 1: g.arm(g.me, mix(r, Arsenal.common().filter(func(k): return k != Arsenal.base(g.me.gun)))[0])
	if Rank.on(g, 2) and n >= 3 and not small: q.insert(r.randi_range(0, q.size()), "elite")
	Team.swell(g, r); Heat.swell(g, r); Twist.begin(g); g.total = q.size() + (1 if small else 0)
	if small: g.put_boss(boss(g))
## one line when a wave starts
static func line(g) -> String:
	if Story.now or g.boss: return ""
	if Twist.ev: return Twist.line(g)
	if g.shape == "column": return "They all come from one side."
	if g.shape == "quiet": return "Few rats, but the strong ones."
	if g.mode == "week": return "%s: %s" % WEEKS[week_rule(g.run_key)]
	return "%s: %s" % [RULES[g.street.rule][0], RULES[g.street.rule][1]] if g.street.rule else ""
static func boss_name(g, w: int) -> String:      # of a wave in this street
	return NAMES[Bosses.weekly(g, w)] if weekly(g, "bosses") else NAMES[g.street.boss]
# ---------------------------------------------------------------- choosing a street
static func cards(g) -> Array:
	var i: int = g.wave / 5; var r := dice(g.run_seed, 1000 + i + Rooms.salt(g)); var m := mix(r, range(Maps.LIST.size()).filter(func(k): return k != int(g.street.map) and (k != 4 or Story.is_done(4, 0)))); var ru := mix(r, RULES.keys().filter(func(k): return k != g.street.rule)); var gi := mix(r, GIFTS.keys())
	var a := i % 3; var b := (a + r.randi_range(1, 2)) % 3
	if i == 4 or i > 4 and r.randf() < 0.35: b = 3
	if Story.is_done(4, 5) and (i == 5 or i > 5 and r.randf() < 0.35): b = 4
	b = Bosses.card(g, i, b)
	return Rooms.third(g, [{"map": m[0], "rule": ru[0], "gift": gi[0], "boss": a}, {"map": m[1], "rule": ru[1], "gift": gi[1], "boss": b}], m, ru, gi)
static func take(g, c: Dictionary) -> void:
	if Team.asks("street", c): return
	g.street = c; g.next_wave()
static func go_on(g) -> void:
	if Story.now or g.wave % 5: g.next_wave(); return
	g.state = "street"; keep(g)
# ---------------------------------------------------------------- the saved run
static func keep(g) -> void:
	if Team.on or Story.now or g.sim: return      # players together keep their run in content/breaks.gd
	var c := []
	for a in g.cats: c.append({"kind": a.kind, "gun": a.gun, "mark": a.gun_mark.duplicate(true), "hp": a.hp, "max": a.max_hp, "ult": a.ult})
	var r := {"cats": c, "at": g.state, "day": lent}
	for k in KEEP: r[k] = g.get(k).duplicate(true) if g.get(k) is Array or g.get(k) is Dictionary else g.get(k)
	Save.d.run = r; g.save()
const KEEP := ["mode", "run_key", "run_seed", "street", "wave", "pouch", "up", "owned", "core", "spell", "trap_kind", "trap_mark", "bag", "kills", "trap_kills", "run_time", "cleared", "best_was", "crate", "offer", "picked", "won", "xp_more", "rank", "heat", "seen", "met", "prize", "asked", "edition", "haven"]
static func resume(g) -> void:
	var r: Dictionary = Save.d.run.duplicate(true); Story.leave(); g.mode = r.mode; force = r.cats.map(func(c): return c.kind); var key: int = r.run_key
	g.start_run(force[0]); force = []; g.queue.clear(); if g.boss: drop_boss(g)
	g.edition = 0; g.heat = Heat.FREE
	for k in KEEP: if r.has(k): g.set(k, r[k])      # older runs know less
	Habits.tidy(g); if not r.has("haven"): settle(g)      # older runs: all of it is safe
	if g.owned.erase("Night Shift"): g.owned["Warm Blood"] = 1      # its old name
	if "Night Shift" in g.offer: g.offer[g.offer.find("Night Shift")] = "Warm Blood"
	g.run_key = key; g.load_map(g.street.map)
	for i in g.cats.size(): var c: Actor = g.cats[i]; var q: Dictionary = r.cats[i]; g.arm(c, q.gun, q.get("mark", {})); c.max_hp = maxf(c.max_hp, q.max); c.hp = clampf(q.hp, 1, c.max_hp); c.ult = q.ult; c.position = g.start_at + Vector2(44 * i, 0)
	g.cam.position = g.start_at; g.state = r.at
	if r.at == "won": g.open_break()
static func drop_boss(g) -> void:
	g.rats.erase(g.boss); if g.boss.ball_spr: g.boss.ball_spr.queue_free()
	g.boss.queue_free(); g.boss = null
static func stop(g) -> void: keep(g); lent = false; var m: String = g.mode; Station.enter(g); Station.tab = "watch"; side = m
static func give_up(g) -> void:
	if not sure: sure = true; return
	sure = false; resume(g); g.wave += 1; g.left = true; spare = g.state == "street"; g.lose()
# ---------------------------------------------------------------- go home or stay
## After every boss the squad chooses: home with everything, or five more waves. Who falls or gives up on the way loses half of what came
## after the last boss. Before the first boss nothing is safe yet. The Night Order has its fixed ten waves and is left alone.
static var cut := false        # this run has lost something
static var spare := false      # this end costs nothing: going home, or a lost connection
static func stakes(g) -> bool: return Story.now.is_empty() and g.mode != "day"
static func stayed(g) -> bool: return stakes(g) and g.wave > 5
static func settle(g) -> void: g.haven = {"pouch": g.pouch.duplicate(), "bag": g.bag.duplicate(true), "bags": Breaks.bags.duplicate(true) if Team.on else []}
static func fall(g) -> void:
	var free := spare; spare = false; cut = false
	if free or not stakes(g): return
	var was: Dictionary = g.haven.get("pouch", {})
	for m in g.pouch: var n := maxi(0, int(g.pouch[m]) - int(was.get(m, 0))) / 2; g.pouch[m] = int(g.pouch[m]) - n; cut = cut or n > 0
	if not Team.on: g.bag = halve(g.bag, g.haven.get("bag", [])); return
	var old: Array = g.haven.get("bags", [])
	for i in Breaks.bags.size(): Breaks.bags[i] = halve(Breaks.bags[i], old[i] if i < old.size() else [])
	g.bag = Breaks.bags[Team.mine].duplicate(true)
## the safe pieces and the better half of the rest
static func halve(bag: Array, safe: Array) -> Array:
	var left := safe.duplicate(); var keep := []; var rest := []
	for it in bag:
		var at := -1; for i in left.size(): if Purse.same(left[i], it): at = i; break
		if at < 0: rest.append(it)
		else: left.remove_at(at); keep.append(it)
	rest.sort_custom(func(a, b): return a.rar > b.rar); if rest.size() > 1: cut = true
	return keep + rest.slice(0, (rest.size() + 1) / 2)
static func home(g) -> void: g.wave += 1; g.left = true; spare = true; g.lose()
static func go_home(g) -> void: if not Team.asks("street", {"home": 1}): home(g)
## on the street screen, in the band at the top
static func door(h, o: Vector2) -> void:
	if not stakes(h.g): return
	h.label(h, o + Vector2(284, 18), "Stay: the next boss carries two pieces.", 13, Kit.UP, 0, false, h.semi); h.label(h, o + Vector2(284, 35), "Fall: half of what you find from here is lost.", 13, Kit.DOWN, 0, false, h.semi); Kit.act(h, Rect2(o + Vector2(738, 6), Vector2(90, 34)), "gohome", "Go home", go_home.bind(h.g), "green", 15)
# ---------------------------------------------------------------- the end of a run
## results and first-time prizes of the Night Order and the week
static func done(g) -> void:
	Save.d.run = {}; lent = false
	if g.mode == "": return
	var m: Dictionary = Save.d.marks.get(g.mode, {}); if m.get("key", -1) > g.run_key: return
	if m.get("key", -1) != g.run_key: m = {"key": g.run_key, "best": 0, "got": 0}
	m.best = maxi(m.best, g.cleared); var a := []
	for i in 2:
		if g.cleared < PRIZE[g.mode][i][0] or m.got > i: continue
		m.got = i + 1; var it := Save.loot(1, 2 if g.mode == "day" else 3) if i else {}
		if it: it.rar = 2 if g.mode == "day" else 3; g.bag.push_front(it); a.append(PRIZE[g.mode][i][1])
		else: var n := 400 if i else 150 if g.mode == "day" else 250; Save.gain({"scrap": n}); a.append("%d scrap" % n)
	Save.d.marks[g.mode] = m; if a: g.prize = "Prize: " + " and ".join(a)
static func best(mode: String) -> int: var m: Dictionary = Save.d.marks.get(mode, {}); return m.best if m.get("key", -1) == (day() if mode == "day" else week()) else 0
static func got(mode: String) -> int: var m: Dictionary = Save.d.marks.get(mode, {}); return m.got if m.get("key", -1) == (day() if mode == "day" else week()) else 0
static func title(g) -> String: return "Night Order" if g.mode == "day" else WEEKS[week_rule(g.run_key)][0] if g.mode == "week" else "The Long Watch"
# ---------------------------------------------------------------- screen: choose a street
static func choose(h) -> void:
	var g = h.g; Kit.backdrop(h, 0.72); var o := Kit.origin(h); var more := Kit.room(h); Kit.band(h, o.y); h.label(h, o + Vector2(16, 31), "Choose your next street", 23, BONE, 0, false, h.stencil); if stakes(g): door(h, o)
	else: h.label(h, o + Vector2(828, 30), "Waves %d to %d" % [g.wave + 1, g.wave + 5], 15, SOFT, 2, false, h.semi)
	Kit.slide(h, "street%d" % g.wave); var a := cards(g)
	if a.size() > 2: Rooms.streets(h, o, a); h.draw_set_transform(Vector2.ZERO); return
	for i in 2:
		var c: Dictionary = a[i]; var p := o + Vector2(12 + i * 414, 58); var ph := 82 + more; Kit.plate(h, Rect2(p, Vector2(406, 320 + more))); var v := Rect2(p + Vector2(14, 14), Vector2(378, ph)); var t := Station.street_of(c.map); var ts := Vector2(3200, 2000); h.draw_texture_rect_region(t, v, Rect2(ts.x * 0.1, ts.y * 0.38, ts.x * 0.8, ts.x * 0.8 * ph / 378), Color(0.72, 0.76, 0.78)); h.draw_rect(v, Color("070b0c"), false, 2)
		h.label(h, v.position + Vector2(12, ph - 14), Maps.LIST[c.map].name, 24, BONE, 0, true, h.stencil); var y := 106 + more
		for k in 3:
			var q: Array = [[RULES[c.rule][0], RULES[c.rule][1], RULES[c.rule][2], "Harder", Kit.DOWN], [GIFTS[c.gift][0], GIFTS[c.gift][1], GIFTS[c.gift][2], "Reward", Kit.UP], [NAMES[c.boss], "waits in wave %d" % (g.wave + 5), "", "Boss", AMB]][k]; var r := Rect2(p + Vector2(14, y + k * 47), Vector2(378, 43)); Kit.well(h, r)
			if q[2]: Art.part(h, q[2], r.position + Vector2(24, 21), minf(0.5, 32.0 / (Art.uim[q[2]][2] / 3.0)), Color.WHITE, true)
			else: face(h, r.position + Vector2(24, 21), c.boss)
			h.label(h, r.position + Vector2(50, 18), q[0], 16); h.label(h, r.position + Vector2(50, 34), q[1], 13, SOFT, 0, false, h.semi); h.label(h, r.position + Vector2(368, 18), q[3], 13, q[4], 2)
		Kit.big(h, p + Vector2(75, 251 + more), 256, "street%d" % i, "Take this street", take.bind(g, c), true, "b_red", 19)
	h.draw_set_transform(Vector2.ZERO)
static func face(h, p: Vector2, b: int) -> void:
	var m: Array = Art.uim["mug_" + Bosses.KINDS[b]]; h.draw_circle(p, 18, Color("8a3a30")); h.draw_circle(p, 16.5, Color("1c2629"))
	h.draw_texture_rect_region(Art.sheet(m), Rect2(p - Vector2(13, 13), Vector2(26, 26)), Rect2(m[0], m[1], m[2], m[3]))
# ---------------------------------------------------------------- screen: the tab in the station
static func set_side(s: String) -> void: side = s; sure = false
static func draw(h, o: Vector2, tall: float) -> void:
	var g = h.g; var run: Dictionary = Save.d.run; var here: bool = not run.is_empty() and run.mode == side; var more := tall - 324; var b := o + Vector2(424, 55)
	if here: saved(h, o + Vector2(12, 55), tall, run)
	elif side == "day": lend(h, o + Vector2(12, 55), tall)
	else: Station.team(h, o + Vector2(12, 55), tall, side == "week" and week_rule(week()) == "one")
	Kit.plate(h, Rect2(b, Vector2(408, tall)))
	for i in 3:
		var k: String = ["", "day", "week"][i]; var r := Rect2(b + Vector2(14 + i * 128, 12), Vector2(124, 34)); Kit.act(h, r, "mode%d" % i, ["Endless", "Night Order", "This week"][i], set_side.bind(k), "on" if side == k else "steel", 15)
		if run and run.mode == k: Kit.dot(h, Vector2(r.end.x - 8, r.position.y + 8))
	var c := b + Vector2(16, 54); Kit.well(h, Rect2(c, Vector2(134, 88))); var n: int = g.best if side == "" else best(side); var x := c + Vector2(150, 0)
	h.label(h, c + Vector2(67, 17), ["Best run", "Best tonight", "Best this week"][["", "day", "week"].find(side)] if n else "No run yet", 13, SOFT, 1, false, h.semi); h.label(h, c + Vector2(67, 60), str(n), 42, RIFT, 1, false, h.stencil); h.label(h, c + Vector2(67, 79), "wave cleared" if n == 1 else "waves cleared", 13, SOFT, 1, false, h.semi)
	if side == "":
		if here: h.label(h, x + Vector2(0, 17), "Watch rank", 13, AMB); h.label(h, x + Vector2(0, 38), "%d, %s, %s" % [run.get("rank", 1), Rank.LIST[run.get("rank", 1) - 1][0], Heat.LIST[run.get("heat", 1)]], 17); h.para(x + Vector2(0, 58), Rank.LIST[run.get("rank", 1) - 1][1], 14, 224, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
		else: Rank.row(h, x)
		Kit.track(h, b + Vector2(18, 164 + more * 0.3), 372, g.best, false)
	else:
		h.label(h, x + Vector2(0, 17), Time.get_date_string_from_system() if side == "day" else "A new rule every Monday", 13, AMB); h.label(h, x + Vector2(0, 38), "Ten waves" if side == "day" else WEEKS[week_rule(week())][0], 19); h.para(x + Vector2(0, 58), "The same cats, guns and rats for everyone today." if side == "day" else WEEKS[week_rule(week())][1], 14, 224, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
		for i in 2:
			var r := Rect2(b + Vector2(16 + i * 190, 150 + more * 0.3), Vector2(184, 26)); var ok: bool = got(side) > i; Kit.well(h, r); h.label(h, r.position + Vector2(9, 18), "Wave %d" % PRIZE[side][i][0], 13, SOFT, 0, false, h.semi); h.label(h, r.position + Vector2(56, 18), PRIZE[side][i][1], 14, Kit.DIM if ok else BONE)
			if ok: Kit.tick(h, Vector2(r.end.x - 14, r.position.y + 13), 7)
	Kit.rule(h, b + Vector2(18, 184 + more * 0.6), 372); var y := 204 + more * 0.6
	if here:
		h.para(b + Vector2(18, y), "Your run is saved. Ending it brings home everything you found." if side == "day" or run.get("at") == "street" else "Your run is saved. End it now and half of what you found since the last boss is lost. After a boss you go home with everything.", 14, 372, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2); Kit.act(h, Rect2(b + Vector2(16, tall - 66), Vector2(110, 46)), "giveup", "Yes, end it" if sure else "End the run", give_up.bind(g), "red" if sure else "line", 15); Kit.big(h, b + Vector2(136, tall - 70), 256, "watchgo", "Continue", resume.bind(g))
	elif run:
		h.para(b + Vector2(18, y), "You have a saved run in %s. Finish or end that one first." % {"": "Endless", "day": "the Night Order", "week": "the weekly watch"}[run.mode], 14, 372, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2); Kit.big(h, b + Vector2(76, tall - 70), 256, "watchgo", "To the saved run", set_side.bind(run.mode))
	else:
		h.para(b + Vector2(18, y), {"": Rank.text(), "day": "The cats are lent: your levels and armour do not count tonight. What you find is still yours.", "week": "Your own squad, your levels and armour. Play it as often as you like, each prize comes once."}[side], 14, 372, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 3); Kit.big(h, b + Vector2(76 if side else 136, tall - 70), 256, "watchgo", "Stand watch", start.bind(h, side))
		if side == "": Heat.knob(h, Rect2(b + Vector2(14, tall - 66), Vector2(116, 46)))
## two cats side by side with what they carry
static func pair(h, a: Vector2, more: float, cs: Array, tags: Array) -> void:
	for i in cs.size():
		var r := Rect2(a + Vector2(16 + i * 190, 44), Vector2(182, 132 + more)); Kit.well(h, r); Wear.portrait(h, cs[i], r.get_center() + Vector2(0, -2), 0.66); h.label(h, a + Vector2(20 + i * 190, 196 + more), Save.HEROES[cs[i]].name, 18, BONE, 0, false, h.stencil); h.label(h, a + Vector2(196 + i * 190, 196 + more), tags[i], 13, AMB if i == 0 else RIFT, 2)
static func chips(h, a: Vector2, y: float, l: Array) -> void:
	for i in l.size():
		var r := Rect2(a + Vector2(16 + (i % 2) * 190, y + (i / 2) * 46), Vector2(182, 42)); Kit.well(h, r); Art.part(h, l[i][0], r.position + Vector2(23, 21), 0.5, Color.WHITE, true); h.label(h, r.position + Vector2(46, 18), l[i][1], 14); h.label(h, r.position + Vector2(46, 33), l[i][2], 13, SOFT, 0, false, h.semi)
static func lend(h, a: Vector2, tall: float) -> void:
	var q := order(day()); Kit.plate(h, Rect2(a, Vector2(404, tall))); Kit.head(h, a + Vector2(18, 30), "Tonight's squad", "lent, all at the same strength"); pair(h, a, tall - 324, q.cats, ["Leader", "Bot partner"])
	chips(h, a, 210 + tall - 324, [[Arsenal.GUNS[q.gun].icon, Arsenal.GUNS[q.gun].name, "Your gun"], [Arsenal.TRAPS[q.trap].icon, Arsenal.TRAPS[q.trap].name, "Trap"], ["el_" + q.core, q.core.capitalize(), "Core"], ["el_" + q.spell, q.spell.capitalize(), "Spell"]])
static func saved(h, a: Vector2, tall: float, r: Dictionary) -> void:
	Kit.plate(h, Rect2(a, Vector2(404, tall))); Kit.head(h, a + Vector2(18, 30), "Your saved run", "%d waves cleared" % r.cleared if r.cleared != 1 else "1 wave cleared"); pair(h, a, tall - 324, r.cats.map(func(c): return c.kind), ["Leader", "Bot partner"]); var y := 210 + tall - 324
	Kit.stats(h, Rect2(a + Vector2(16, y), Vector2(372, 41)), [["Wave %d" % (r.wave + 1), "Next"], [str(r.kills), "Rats beaten"], [str(r.owned.size()), "Instincts"], [str(r.bag.size()), "Armour found"]]); Kit.purse(h, a + Vector2(69, y + 52), r.pouch)
