class_name TeamBot
## Tests only: several copies of the game on this computer play together, each driven as if a person pressed the buttons. See bake/team.sh.
## It reads the fight and never writes to it: what it wants goes the same way as fingers do, through Team.push() and the six bytes of a hand.
static var rng := RandomNumberGenerator.new()
static var step := 0
static var go := Vector2.ZERO
static var fire := false
static var way := PackedInt32Array()
static var way_t := 0
static var wait := 0.0
static var held: Array = []
static var due := 0.0
static var gone := -1.0
static var over := 0.0
static var told := 0.0
## takes what is clearly better from the crate
static func sense() -> bool:
	var g = Team.g; var c: Actor = g.me; var me := Team.mine; if c == null: return false
	if g.crate.has("kit"): Team.push("take", "kit"); return true
	if Breaks.guns[me] and Breaks.tags[me] and Finds.wants(g, c, "gun", Breaks.guns[me], Breaks.tags[me]): Team.push("take", "gun"); return true
	if g.crate.has("trap") and g.crate.get("mark") and Finds.wants(g, c, "trap", g.crate.trap, g.crate.mark): Team.push("take", "trap"); return true
	return false
static func arg(k: String, or_else := "") -> String: return Team.args.get(k, or_else)
static func setup(g) -> void:
	Engine.time_scale = float(arg("speed", "1")); Engine.max_fps = int(arg("fps", "0")); if Team.args.has("view"): g.get_window().size = Vector2i(int(arg("view").get_slice("x", 0)), int(arg("view").get_slice("x", 1)))
	Save.mute = true; rng.seed = hash([arg("seed", "1"), arg("host"), arg("join"), arg("hero"), "bot"]); Team.drive = arg("drive", "bot" if not OS.has_feature("web") else ""); Team.every = int(arg("every", "30"))
	var k := int(arg("save", "2")); Save.d = Save.fresh(); if k: Story.pretend(mini(k, 4), 5)
	Save.d.heroes = Save.HEROES.keys(); for h in Save.HEROES: Save.d.xp[h] = [0, 60 * 4, 60 * 25, 60 * 81, 60 * 81][k]; Save.d.skill[h] = [[-1, -1, -1], [0, 1, 0], [1, 0, 1], [0, 0, 0], [1, 1, 1]][k]; if k > 2: Save.d.own.append(h); Save.d.gun[h] = Arsenal.own_gun(h)
	if k: var c: Array = Gear.COLLARS.keys(); var i := 0; for h in Save.HEROES: Save.d.collar[h] = c[(i * 2 + k) % c.size()]; i += 1; if not Save.d.eq.has(h): Save.d.eq[h] = {}; for s in Save.SLOTS: Save.d.eq[h][s] = {"set": Save.SETS.keys()[(i + k) % Save.SETS.size()], "slot": s, "rar": mini(k, 4), "lvl": k}
	Save.d.bank = {"scrap": 100, "leather": 0, "powder": 0, "plate": 0}; Save.d.stash = []; Save.d.slots = Save.SLOTS.keys().slice(0, k + 1); Save.d.spells = k > 0; Save.d.taught = ["move", "gun", "dash", "trap", "ult", "spell"] if k % 2 else []; if k == 0: Save.d.collar = {}; Save.d.eq = {}
	if arg("gun"): Save.d.gun[arg("hero")] = arg("gun"); Save.d.own.append(arg("hero"))
	if Team.args.has("warm"):      # this device has already played alone, in another street, with other rules
		g.sim = true; g.sim_from = 13; Orders.habit = 2; Orders.always = "attack"; g.start_run("ash"); g.sim_from = 0; g.core = "storm"; for i in int(arg("warm")): if g.state == "play": g.step(0.021)
		g.sim = false; Team.looks.randf(); g.sound_on = false; Feel.shaking = false
	if not Team.args.has("join"):
		Team.want = {"from": int(arg("wave", "0")), "boss": arg("boss"), "event": arg("event"), "rat": arg("rat"), "god": Team.args.has("god"), "trap": arg("trap"), "core": arg("core"), "spell": arg("spell")}
		if Team.args.has("host"): print("HOST ", Link.local_host(int(arg("host"))))
	elif Team.args.has("late"): Link.role = "guest"; gone = float(arg("late")) * Engine.time_scale
	elif Team.args.has("join"): print("JOIN ", Link.local_join(int(arg("join"))))
	Lobby.me = arg("hero", "rook"); Lobby.mykey = arg("key", arg("hero")); if not OS.has_feature("web"): Team.enter(g)      # in a browser the players still have to meet
static func slowly(box: Array) -> Array:      # late and uneven, but in order
	var now := Time.get_ticks_msec() / 1000.0; var j := int(arg("jitter")) / 1000.0
	for m in box: due = maxf(due, now + rng.randf() * j + (j * 6 if rng.randf() < 0.003 else 0.0)); held.append([due, m])
	var o := []; while held and held[0][0] <= now: o.append(held.pop_front()[1])
	return o
# ---------------------------------------------------------------- each frame
static func mark() -> void:
	print("MARK %d %d" % [Team.tick, Team.marks[Team.tick]]); if OS.has_feature("web"): JavaScriptBridge.eval("(window.nsMarks=window.nsMarks||{})[%d]=%d" % [Team.tick, Team.marks[Team.tick]], true)
static func tell(g, dt: float) -> void:      # for scripts that look at a page in a browser
	told += dt; if told > 0.25: told = 0; JavaScriptBridge.eval("window.nsTeam=%s" % JSON.stringify({"stage": Team.stage, "folk": Lobby.folk.size(), "said": Lobby.said, "tick": Team.tick, "state": g.state, "wave": g.wave, "cleared": g.cleared, "bad": Team.stats.bad, "same": Team.stats.marks, "seats": Team.seats.map(func(q): return q.hero + ("-bot" if q.bot else "")), "deep": Team.deep, "why": Team.why, "hold": Team.hold, "line": Team.line.get("s", "")}), true)
static func frame(g, dt: float) -> void:
	if OS.has_feature("web"): tell(g, dt)
	if Team.drive == "": return
	if Team.args.has("balance") and Team.on: count(g)
	if gone > 0:
		gone -= dt; if gone <= 0: print("BACK ", Link.local_join(int(arg("join")))); Team.enter(g)
		return
	match Team.stage:
		"lobby" when Team.args.has("balance"):      # nobody on the line, one driven cat and the game's own bots: how far do so many cats come
			var h: Array = Save.HEROES.keys(); var a := int(arg("seed", "1")); var n := int(arg("balance")); var list := []; for i in n: var k: String = h[(a + i * (2 if a % 2 else 3)) % 7]; list.append({"slot": 0 if i == 0 else -1, "hero": k, "card": Purse.tidy(Purse.card(k)), "bot": i > 0})
			Team.call_start(list, a)
		"lobby": if Link.role == "host" and Lobby.folk.size() >= int(arg("players", "2")) and Lobby.can_start(): Lobby.bots = int(arg("bots", "0")); Lobby.go()
		"fight":
			if g.state != "play": pause(g, dt)
			if Team.args.has("kill") and Team.tick >= int(arg("kill")): print("KILLED at ", Team.tick); OS.kill(OS.get_process_id())
			if Team.args.has("sleep") and Team.tick >= int(arg("sleep").get_slice(":", 0)): var s := int(arg("sleep").get_slice(":", 1)); Team.args.erase("sleep"); print("SLEEPS at %d for %d s" % [Team.tick, s]); OS.delay_msec(s * 1000); print("AWAKE")
			if Team.args.has("back") and Team.tick >= int(arg("back")): Team.args.erase("back"); print("LINE CUT at ", Team.tick); Link.close(); Link.role = "guest"; Link.inbox.append({"from": 0, "gone": true}); gone = 3.0; paid(g)
			if Team.args.has("spoil") and Team.tick >= int(arg("spoil").get_slice(":", 0)):      # "500:900:1300" makes this device wrong three times
				var rest := ":".join(arg("spoil").split(":").slice(1))
				if rest: Team.args["spoil"] = rest
				else: Team.args.erase("spoil")
				Team.settle(); g.pouch.scrap += 1; print("SPOILED at ", Team.tick)
			if Link.role != "guest" and g.state in ["break", "street"] and g.wave >= int(arg("until", "5")) and not Team.closing and not Team.orders.any(func(o): return o.do == "end"): Team.orders.append({"do": "end"})
		"after" when not OS.has_feature("web"):
			over += dt; if over > 0.6: paid(g); g.get_tree().quit()
## how hard is it: one line for each wave. bash bake/balance.sh
static var sum := {}
static func count(g) -> void:
	if sum.is_empty() or sum.wave != g.wave and g.state == "play": sum = {"wave": g.wave, "t": g.run_time, "hurt": 0.0, "downs": 0, "most": 0, "hp": g.cats.map(func(c): return c.hp), "down": g.cats.map(func(c): return c.down), "said": false, "ms": 0.0, "n": 0, "boss": -1.0, "foe": false}
	for i in g.cats.size():
		var c: Actor = g.cats[i]; if c.hp < sum.hp[i]: sum.hurt += (sum.hp[i] - c.hp) / c.max_hp
		if c.down and not sum.down[i]: sum.downs += 1
		sum.hp[i] = c.hp; sum.down[i] = c.down
	sum.most = maxi(sum.most, g.rats.size()); if g.boss: sum.foe = true
	if sum.foe and g.boss == null and sum.boss < 0: sum.boss = g.run_time - sum.t
	if g.state != "play" and not sum.said: sum.said = true; print("W %d t=%.1f hurt=%.2f downs=%d most=%d boss=%.1f up=%d scrap=%d" % [g.wave, g.run_time - sum.t, sum.hurt / g.cats.size(), sum.downs, sum.most, sum.boss, g.up.gun + g.up.vest + g.up.trap, g.pouch.scrap])
static func paid(g) -> void:
	print("END wave %d cleared %d t=%.0f kills=%d seats=%s marks=%d bad=%d why='%s' bank=%s stash=%d xp=%s" % [g.wave, g.cleared, g.run_time, g.kills, Team.seats.map(func(q): return q.hero + ("(bot)" if q.bot else "")), Team.stats.marks, Team.stats.bad, Team.why, Save.d.bank, Save.d.stash.size(), Station.xp])
## shop and street, like somebody in a hurry
static func pause(g, dt: float) -> void:
	wait -= dt; if wait > 0: return
	wait = rng.randf_range(0.05, 0.3)
	if g.state == "street":
		if Breaks.votes[Team.mine] < 0: Team.push("street", rng.randi_range(0, 1))
	elif Breaks.votes[Team.mine] < 0 and g.offer: Team.push("pick", rng.randi_range(0, g.offer.size() - 1))
	elif rng.randf() < 0.6:
		if rng.randf() < 0.7: Team.push("buy", Breaks.UPS[rng.randi_range(0, 2)])
		elif Team.drive != "random" and sense(): pass
		elif Team.drive == "random" or rng.randf() < 0.3: Team.push("take", Breaks.THINGS[rng.randi_range(0, 4)])
	elif not Breaks.ready[Team.mine] and not (Team.args.has("patient") and Lobby.keys.keys().any(func(i): return Team.seats[i].bot)): Team.push("ready")      # patient: waits for one who is away
# ---------------------------------------------------------------- the fingers
static func hand(g, mode: String) -> PackedByteArray:
	step += 1; var c: Actor = g.me; if g.state != "play" or c.down: return Team.idle()
	if mode == "random": return wild(g, c)
	var l: Vector2 = g.lock(c); var r: Actor = g.near_rat(c.position, 400); go = Vector2.ZERO; fire = l != Vector2.ZERO and g.dist(l, c.position) < g.reach(c) * 0.97; var keep: float = Arsenal.GUNS[c.gun].keep
	if r:
		var d: float = g.dist(r.position, c.position); var away := (c.position - r.position).normalized()
		if d < keep and l != Vector2.ZERO: go += away * 1.4 + away.orthogonal() * 0.5
		elif d > g.reach(c) * 0.85: go -= away * 0.7
		if l == Vector2.ZERO: go += walk(g, r.position)
	var out: Vector2 = g.danger(c.position); if out == Vector2.ZERO: out = Orders.peril(g, c.position)
	if out == Vector2.ZERO: out = Street.away(g, c.position, 14)
	if out != Vector2.ZERO: go = out * 3
	var fallen: Actor = null; for a in g.cats: if a.down and (fallen == null or g.dist(a.position, c.position) < g.dist(fallen.position, c.position)): fallen = a
	if fallen: go = go * 0.4 + walk(g, fallen.position) * 1.4 if c.position.distance_to(fallen.position) > 26 else go * 0.2
	elif c.position.distance_to(Maps.LIST[g.here].centre) > 280: go += (Maps.LIST[g.here].centre - c.position).normalized() * 0.5
	for a in g.cats: if a != c and g.dist(a.position, c.position) < 40: go += (c.position - a.position).normalized() * 0.4
	var crowd: int = g.rats_in(c.position, 70)
	if (crowd >= 4 or Recruits.held.has(c)) and c.dash_cd <= 0: Team.push("dash", go.limit_length(1) if go != Vector2.ZERO else -c.aim)
	if c.traps > 1 and g.rats_in(c.position, 130) >= 3 and rng.randf() < 0.014: Team.push("trap")
	if g.spell and c.spell_t <= 0 and g.rats_in(c.position, 140) > 3 and step % 6 == 0: Team.push("spell")
	if c.ult >= 1 and g.rats_in(c.position, 200) > 9 and step % 6 == 0: Team.push("ult")
	return Team.write_hand(go, c.aim, 0, true, fire)
static func walk(g, to: Vector2) -> Vector2:
	if step > way_t or way.is_empty(): way_t = step + 12; way = g.fill(PackedInt32Array(), [to])
	return g.steer(g.me, to, way)
## presses everything, looks at nothing
static func wild(g, c: Actor) -> PackedByteArray:
	if step % 17 == 0: go = Vector2.from_angle(rng.randf() * TAU) * rng.randf(); fire = rng.randf() < 0.8
	if rng.randf() < 0.12:
		var k: String = Team.KEYS[rng.randi_range(0, Team.KEYS.size() - 1)]
		if k in ["dash"]: Team.push(k, go)
		elif k == "throw": Team.push(k, c.position + Vector2(rng.randf_range(-200, 200), rng.randf_range(-200, 200)))
		elif k in ["trap", "ult", "spell", "reload"]: Team.push(k)
		elif k in ["pick", "street"]: Team.push(k, rng.randi_range(0, 2))
	return Team.write_hand(go, Vector2.from_angle(rng.randf() * TAU), rng.randf_range(0, 400), rng.randf() < 0.5, fire)
