class_name Breaks
## Players together: the time between two waves. The scrap belongs to all and whoever taps first buys. The Instinct and the next street are voted on,
## between equals the dice decide. Everybody finds a gun of their own in the crate; trap, core and spell are the squad's, what was swapped out stays there.
## The wave starts when all are ready, or when the time is up. All of this runs inside the ticks of content/team.gd.
const UPS := ["gun", "vest", "trap"]
const THINGS := ["gun", "trap", "core", "spell", "kit"]
const LONG := 60.0         # seconds for a break
const SHORT := 25.0        # left once only one is not ready
const ROAD := 20.0         # seconds to choose a street
const TEXTS := ["core", "spell", "trap_kind", "picked", "mode", "prize"]
static var votes: Array = []      # by seat: which card, -1 for none
static var ready: Array = []
static var wait := 0.0
static var guns: Array = []       # by seat: the gun in the crate, "" when taken
static var tags: Array = []       # and how good it is, see content/finds.gd
static var bags: Array = []       # by seat: the armour found
static var done := 0              # the last wave that was cleared
static var kept := {}             # the run just before the wave began, to start it again
static func reset() -> void:
	var n := Team.seats.size(); votes = []; ready = []; guns = []; tags = []; bags = []; kept = {}; wait = 0; done = 0
	for i in n: votes.append(-1); ready.append(false); guns.append(""); tags.append({}); bags.append([])
static func humans() -> Array: return range(Team.seats.size()).filter(func(i): return not Team.seats[i].bot)
static func blank(t: float) -> void:
	wait = t; for i in votes.size(): votes[i] = -1; ready[i] = false
## called by open_break() in main.gd, inside a tick
static func open(g) -> void:
	done = g.wave; blank(LONG); var any: bool = g.crate.has("gun"); g.crate.erase("gun"); var a: Array = Arsenal.GUN_ORDER.slice(0, clampi(g.wave + 1, 2, Arsenal.GUN_ORDER.size())); if g.wave >= 3: a.append_array(["shotgun", "launcher"])
	for i in guns.size(): var c: Actor = g.cats[i]; var b: Array = a.filter(func(k): return k != Arsenal.base(c.gun)); guns[i] = "" if not any else c.gun if Finds.on(g) and randf() < 0.25 and Finds.better(g, c, "gun") else b.pick_random(); tags[i] = Finds.roll(g, c, "gun", guns[i]) if any and Finds.on(g) else {}
	Purse.keep(g)
## the card with the most votes, -1 without any. Only inside a tick: the dice are the same for all there
static func lead(n: int) -> int:
	var best := []; var most := 0
	for i in votes.size():
		var v: int = votes[i]; if v < 0 or v >= n or Team.seats[i].bot: continue
		var k: int = humans().filter(func(j): return votes[j] == v).size(); if k > most: most = k; best = [v]
		elif k == most and v not in best: best.append(v)
	return best.pick_random() if best else -1
## says what the squad does if not all wanted the same
static func tell(s: String) -> void:
	var a := {}; for i in humans(): if votes[i] >= 0: a[votes[i]] = 1
	if a.size() > 1: Team.say("The vote: " + s, 5)
static func act(g, i: int, k: String, a: int) -> void:
	if g.state == "street":
		if k == "street" and a >= 0 and a < Watch.cards(g).size() + (1 if Watch.stakes(g) else 0): votes[i] = a
		return
	if g.state != "break": return
	match k:
		"pick": if a >= 0 and a < g.offer.size(): votes[i] = a; if g.me == g.cats[i]: g.play("pick", -10)
		"buy": if a >= 0 and a < 3 and g.can_buy(UPS[a]): g.buy(UPS[a])
		"take": if a >= 0 and a < 5: swap(g, i, THINGS[a])
		"ready": ready[i] = a == 1 and (votes[i] >= 0 or g.offer.is_empty()); if humans().filter(func(k): return not ready[k]).size() <= 1: wait = minf(wait, SHORT)
static func swap(g, i: int, k: String) -> void:
	if k == "gun":
		if guns[i] == "": return
		var c: Actor = g.cats[i]; var old := c.gun; var m := Finds.gun(c); g.arm(c, guns[i], tags[i]); guns[i] = old; tags[i] = m; g.play("reload"); return
	if not g.crate.has(k): return
	if k == "kit": g.take(k); return
	var fine := Finds.trap(g.cats[i])
	var was: String = {"trap": g.trap_kind, "core": g.core, "spell": g.spell}[k]
	g.take(k); if was: g.crate[k] = was; if k == "trap": g.crate["mark"] = fine
	if k == "spell": for c in g.cats: c.spell_t = 0
	if k == "trap": for c in g.cats: c.traps = g.max_traps(c)
static func step(g, dt: float) -> void:
	var h := humans(); wait -= dt
	if g.state == "street":
		if wait > 0 and not h.all(func(i): return votes[i] >= 0): return
		var a := Watch.cards(g); var n := maxi(0, lead(a.size() + (1 if Watch.stakes(g) else 0)))
		if n == a.size(): tell("Home"); Watch.home(g); return
		g.street = a[n]; tell(Maps.LIST[g.street.map].name); go(g)
		return
	if g.state != "break" or not (wait <= 0 or h.all(func(i): return ready[i])): return
	var n := lead(g.offer.size()); if g.offer: Habits.gain(g, g.offer[maxi(0, n)]); tell(g.offer[maxi(0, n)])
	if g.wave % 5 == 0: g.state = "street"; blank(ROAD); return
	go(g)
static func go(g) -> void: kept = snapshot(g); g.next_wave()
# ---------------------------------------------------------------- the run in one letter
static func snapshot(g) -> Dictionary:
	var r := {"at": g.state, "guns": guns.duplicate(), "tags": tags.duplicate(true), "bags": bags.duplicate(true), "cats": g.cats.map(func(c): return {"gun": c.gun, "mark": c.gun_mark.duplicate(true), "hp": c.hp, "max": c.max_hp, "ult": c.ult, "down": c.down, "lit": c.st.get("lit", 0), "finds": c.st.get("finds", 0)})}
	for k in Watch.KEEP: r[k] = g.get(k).duplicate(true) if g.get(k) is Array or g.get(k) is Dictionary else g.get(k)
	return r
## called right after Team.begin(). next: the wave starts at once
static func restore(g, v, next: bool) -> void:
	if not v is Dictionary: return
	var r := v as Dictionary; g.queue.clear(); if g.boss: Watch.drop_boss(g)
	for k in Watch.KEEP:
		if not r.has(k): continue
		var x = str(r[k]) if k in TEXTS else r[k]
		if typeof(x) == typeof(g.get(k)): g.set(k, x)
	g.crate = Finds.crate(g.crate); g.trap_mark = Finds.clean(g.trap_mark); g.heat = Team.heat; Habits.tidy(g)
	if not r.has("haven"): Watch.settle(g)
	for q in g.pouch: g.pouch[q] = int(g.pouch[q])
	if not Maps.LIST.size() > int(g.street.get("map", 99)): g.street = {"map": 0, "rule": "", "gift": "", "boss": 0}
	g.load_map(g.street.map); blank(ROAD if r.get("at") == "street" else LONG)
	for i in g.cats.size():
		var c: Actor = g.cats[i]; c.position = g.start_at + Vector2(44 * i, 0); c.vel = Vector2.ZERO
		if r.get("cats") is Array:
			var q: Dictionary = r.cats[i] if i < r.cats.size() and r.cats[i] is Dictionary else {}; g.arm(c, str(q.get("gun", c.gun)), Finds.clean(q.get("mark"))); c.max_hp = Backup.real(q.get("max"), 1, 9999, c.max_hp); c.hp = Backup.real(q.get("hp"), 0, c.max_hp, c.max_hp); c.ult = Backup.real(q.get("ult"), 0, 1)
			c.st["lit"] = Backup.whole(q.get("lit"), 0, 9999999); c.st["finds"] = Backup.whole(q.get("finds"), 0, 9999999)
			if q.is_empty(): c.max_hp += 20.0 * g.up.vest; c.hp = c.max_hp      # somebody new
			c.down = Purse.yes(q.get("down"))
		if r.get("guns") is Array and i < r.guns.size(): guns[i] = str(r.guns[i]) if Arsenal.GUNS.has(str(r.guns[i])) else ""
		if r.get("tags") is Array and i < r.tags.size(): tags[i] = Finds.clean(r.tags[i])
		if r.get("bags") is Array and i < r.bags.size(): bags[i] = Backup.pieces(r.bags[i], 60)
	g.bag = bags[Team.mine].duplicate(true); g.cam.position = g.start_at; g.state = "street" if r.get("at") == "street" else "break"
	kept = r.duplicate(true); done = g.wave
	if next: g.next_wave()
