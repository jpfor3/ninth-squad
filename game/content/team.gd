class_name Team
## Up to four people play one fight together, each on their own device. Nobody sends positions: every device computes the same fight, and only
## what the players press is sent. The fight runs in ticks of 1/30 second. The host (slot 0) collects what everybody presses, puts it into one
## bundle per tick and sends that to all; a device computes a tick when its bundle is there. Link carries the bytes and knows nothing of this.
## What must hold for that: inside a tick nothing may depend on this one device (its own cat, the screen, the clock, sound, settings, the save).
## So the dice are set anew from the seed and the number of the tick before each one, and Save.d is a shared save made from everybody's cat.
## content/breaks.gd: the time between two waves. content/purse.gd: cats sent along, and what everybody takes home. Lobby and TeamHud: pictures.
const TICK := 1.0 / 30.0
const MOST := 4
const LAG := 20            # so many ticks a device may be behind, then all wait for it
const QUIET := 1.0         # seconds until a line says who is waited for
const PATIENCE := 8.0      # and until a bot takes over that cat
const FAR := 90            # a device this far behind may be a bot, but it catches up by itself
const MEND := 2            # so often a wave starts again when two devices disagree
const MORE := [1.0, 1.0, 1.0, 1.35, 1.7]       # rats for so many cats
const TOUGH := [1.0, 1.0, 1.0, 1.25, 1.5]      # and their health
const HARSH := [1.0, 1.0, 1.0, 1.25, 1.55]      # and what a hit costs: with four there is nearly always somebody left to help
const HEAVY := [1.0, 1.0, 1.0, 1.4, 1.8]       # health of a boss
const GROW := [0.0, 0.0, 0.0, 0.04, 0.08]      # what health and hits gain with each wave after the eighth: a big squad gets better faster than a pair
const BITE := [0.0, 0.0, 0.0, 0.03, 0.01]
const KEYS := ["dash", "trap", "throw", "ult", "spell", "reload", "buy", "pick", "take", "ready", "street"]
const LINKS := ["trace", "drive", "players", "until", "god", "hero", "save", "seed", "wave", "boss", "event", "rat", "gun", "trap", "core", "spell", "key", "patient", "spoil"]      # what a test link may say. Such a page never saves and only meets others like it
const HELLO := 1; const PICK := 2; const HAND := 3; const MARK := 4; const BYE := 5
const FOLK := 20; const REFUSE := 21; const START := 22; const BUNDLE := 23; const WAIT := 24; const DUMP := 25
static var stage := ""      # "" nobody, "lobby", "fight", "after": the result
static var on := false      # a fight together is under way
static var inside := false  # a tick is being computed: calls now come from the fight, not from a button
static var g
static var looks := RandomNumberGenerator.new()      # for the eye and the ear only
static var seats: Array = []      # one for each cat: slot, hero, card, bot
static var mine := 0        # my seat
static var tick := 0
static var seed0 := 0
static var hands: Array = []      # what everybody holds down in this tick
static var hold := false    # the host has paused the fight for all
static var closing := false
static var why := ""        # why it ended, if not by falling
static var line := {}       # one quiet line on the screen: s, t
static var want := {}       # tests: a later wave, a boss, an event
static var dice := 0        # one throw after each tick, shows at once if two devices rolled differently
# this device
static var clock := 0.0
static var since := 0.0
static var out: Array = []        # what was pressed and not sent yet
static var todo: Array = []       # bundles that wait
static var deep := 1              # how many of them are kept so that short delays do not show
static var filling := false
static var smooth_t := 0.0
static var silent := 0.0
static var grave: Array = []
static var before := {}
static var shown: Array = []
static var shots: Array = []
static var marks := {}            # tick -> number of the whole state
# the host
static var got := {}              # slot -> what it holds down
static var press := {}            # slot -> what it pressed
static var acks := {}             # slot -> last tick it has computed
static var off := {}              # seat -> true: nobody waits for it
static var back := {}             # seat -> slot of a device that has returned
static var fresh: Array = []      # slots of new friends who come in at the next break
static var orders: Array = []     # go into the next bundle
static var stuck := 0.0
static var told := -1
static var heat := 1              # difficulty, chosen by the host
static var mended := 0
static var mend_at := -1
# tests
static var drive := ""
static var args := {}
static var every := 30
static var texts := {}
static var stats := {"marks": 0, "bad": 0}
# ---------------------------------------------------------------- what the rest of the game asks
## a button was pressed: true if it goes to all devices first and must not work here and now
static func asks(k: String, v = null) -> bool:
	if not on or inside: return false
	push(k, v); return true
static func more() -> float: return MORE[clampi(seats.size(), 0, MOST)] if on else 1.0
static func grown(k: Array) -> float: return 1.0 + k[clampi(seats.size(), 0, MOST)] * maxi(0, g.wave - 8) if on else 1.0
static func tough() -> float: return TOUGH[clampi(seats.size(), 0, MOST)] * grown(GROW)
static func harsh() -> float: return HARSH[clampi(seats.size(), 0, MOST)] * grown(BITE) if on else 1.0
static func heavy() -> float: return HEAVY[clampi(seats.size(), 0, MOST)] if on else 1.0
## more() is also the price in the workshop: more rats bring more scrap, and everybody has the upgrade
## more rats for more than two cats, mixed into the wave
static func swell(gg, r: RandomNumberGenerator) -> void:
	if not on or more() <= 1.0: return
	var q: Array[String] = gg.queue
	for i in int(q.size() * (more() - 1.0)): var k: String = q[r.randi_range(0, q.size() - 1)]; q.insert(r.randi_range(0, q.size()), k if k != "core" else "runner")
static func puff(gg, p: Vector2, n: int, tex: String, v: float, k: float) -> void:
	for i in n:
		if gg.parts.size() < 140: gg.parts.append({"p": p, "v": Vector2.from_angle(looks.randf() * TAU) * looks.randf_range(0.2, 1) * v, "t": 0.0, "l": looks.randf_range(0.25, 0.55), "n": tex, "k": looks.randf_range(0.5, 1.1) * k})
## something others may still point to: gone for all devices in the same tick
static func bury(n: Node) -> void:
	if not on: n.queue_free(); return
	if n is CanvasItem: n.visible = false
	grave.append(n)
static func seat_of(c: Actor) -> int: return g.cats.find(c)
## where a cat is steered to, for the harpoon
static func going(gg, c: Actor) -> Vector2:
	if not on: return gg.hud.move_vec() if c == gg.me and not c.bot else Vector2.ZERO
	return Vector2.ZERO if c.bot else hands[gg.cats.find(c)].move
## the point a rocket flies to
static func mark(gg, c: Actor, m: Vector2) -> Vector2:
	if c.bot: return gg.lock(c)
	var q: Dictionary = hands[gg.cats.find(c)]
	return gg.lock(c) if q.auto else m + q.aim * q.far if q.far > 0 else Vector2.ZERO
## a cat of a player in one tick, instead of the fingers in main.gd tick_cat()
static func hand(gg, c: Actor) -> Vector2:
	var q: Dictionary = hands[gg.cats.find(c)]; var l: Vector2 = gg.lock(c); var go: Vector2 = q.move
	if not q.auto: c.aim = q.aim
	elif l != Vector2.ZERO: c.aim = gg.aim_at(c, l)
	elif go != Vector2.ZERO: c.aim = go.normalized()
	if q.fire: gg.fire(c)
	if c == gg.me:
		if q.fire: gg.did.fire = gg.did.get("fire", 0.0) + TICK
		if go.length() > 0.3: gg.did.move = gg.did.get("move", 0.0) + TICK
	if c.ammo < c.mag and c.cool < -1.6 and c.reload <= 0: gg.start_reload(c)
	return go
# ---------------------------------------------------------------- hands
const IDLE := {"move": Vector2.ZERO, "aim": Vector2.RIGHT, "far": 0.0, "auto": true, "fire": false}
static func idle() -> PackedByteArray: return PackedByteArray([0, 0, 0, 0, 0, 1])
## six bytes: where to, where the gun points and how far away, by itself or not, firing or not
static func write_hand(go: Vector2, aim: Vector2, far: float, auto: bool, fire: bool) -> PackedByteArray:
	var b := idle(); go = go.limit_length(1); var a := roundi(fposmod(aim.angle(), TAU) / TAU * 65536.0) & 65535
	b.encode_s8(0, roundi(go.x * 127)); b.encode_s8(1, roundi(go.y * 127)); b.encode_u16(2, a); b[4] = clampi(int(far / 2.0), 0, 255); b[5] = (1 if auto else 0) | (2 if fire else 0); return b
static func read_hand(b: PackedByteArray) -> Dictionary:
	var go := Vector2(b.decode_s8(0), b.decode_s8(1)) / 127.0
	return {"move": go.limit_length(1), "aim": Vector2.from_angle(b.decode_u16(2) * TAU / 65536.0), "far": b[4] * 2.0, "auto": b[5] & 1 == 1, "fire": b[5] & 2 == 2}
static func my_hand() -> PackedByteArray:
	if g.me == null or not is_instance_valid(g.me): return idle()
	if drive: return TeamBot.hand(g, drive)
	var h = g.hud; if not h.playing(): return idle()
	return write_hand(h.move_vec(), h.aim_vec(), 0.0 if h.touch else clampf(h.world_mouse().distance_to(g.muzzle(g.me)), 2, 510), h.auto, h.firing())
static func push(k: String, v = null) -> void:
	var a := 0; var b := 0
	match k:
		"dash": a = roundi(v.x * 1000); b = roundi(v.y * 1000)
		"throw": a = clampi(roundi(v.x), -2000, 4000); b = clampi(roundi(v.y), -2000, 4000)
		"buy": a = Breaks.UPS.find(v)
		"take": a = Breaks.THINGS.find(v)
		"pick": a = v
		"street": a = v if v is int else Watch.cards(g).size() if v.has("home") else Watch.cards(g).find(v)
		"ready": a = 0 if Breaks.ready[mine] else 1
	if out.size() < 24 and a >= -32000: out.append([KEYS.find(k), a, b])
# ---------------------------------------------------------------- bytes
static func pack(kind: int, v) -> PackedByteArray: var b := PackedByteArray([kind]); b.append_array(var_to_bytes(v)); return b
static func open(b: PackedByteArray):      # numbers, texts, lists; objects are refused
	return bytes_to_var(b.slice(1)) if b.size() > 4 else null
static func write_keys(s: StreamPeerBuffer, a: Array) -> void:
	s.put_u8(mini(a.size(), 24)); for e in a.slice(0, 24): s.put_u8(e[0]); s.put_16(e[1]); s.put_16(e[2])
static func read_keys(s: StreamPeerBuffer) -> Array:
	var a := []; if s.get_available_bytes() < 1: return a
	for i in mini(s.get_u8(), 24):
		if s.get_available_bytes() < 5: return a
		var k := s.get_u8(); var x := s.get_16(); var y := s.get_16(); if k < KEYS.size(): a.append([k, x, y])
	return a
static func bundle(n: int, hs: Array, ks: Array, os: Array) -> PackedByteArray:
	var s := StreamPeerBuffer.new(); s.put_u8(BUNDLE); s.put_u32(n); s.put_u8(hs.size())
	for i in hs.size(): s.put_data(hs[i]); write_keys(s, ks[i])
	if os: s.put_data(var_to_bytes(os))
	return s.data_array
static func unbundle(b: PackedByteArray) -> Dictionary:
	var s := StreamPeerBuffer.new(); s.data_array = b; if b.size() < 6: return {}
	s.get_u8(); var q := {"tick": s.get_u32(), "hands": [], "keys": [], "orders": []}; var n := s.get_u8()
	if n < 1 or n > MOST: return {}
	for i in n:
		if s.get_available_bytes() < 7: return {}
		q.hands.append(read_hand(s.get_data(6)[1])); q.keys.append(read_keys(s))
	if s.get_available_bytes() > 0: var o = bytes_to_var(s.get_data(s.get_available_bytes())[1]); if o is Array: q.orders = o.filter(func(x): return x is Dictionary)
	return q
# ---------------------------------------------------------------- meeting
## the first line stands (or, for the host, may come any moment): from now on this page belongs to the players
## again after every further friend, and while they fight: then only the page for meeting closes
static func enter(gg) -> void:
	g = gg; if stage in ["lobby", "fight"] and Link.role: door(false); return
	stage = "lobby"; on = false; why = ""; line = {}; g.state = "team"; g.paused = false; g.hud.fingers.clear(); Lobby.enter()
## the host lets somebody in, a new friend or one who was away. A break waits meanwhile
static func open_door() -> void:
	if stage == "fight": pause_all(true)
	Meet.more(g)
static func door(_o: bool) -> void: if stage == "fight" and Link.role == "host" and hold: pause_all(false)
## for the page where players meet: who is called what, by slot
static func gather(gg, names := {}) -> void: enter(gg); Lobby.names = names
static func lobby(h) -> void: Lobby.draw(h)
static func leave(gg) -> void:      # back to the title, nobody is on the line any more
	if Link.role == "guest": Link.send(PackedByteArray([BYE]), 0); Link.poll()
	Link.close(); stage = ""; on = false; gg.state = "title"
static func left(slot: int) -> void:
	acks.erase(slot); got.erase(slot); press.erase(slot); fresh.erase(slot); for i in back.keys(): if back[i] == slot: back.erase(i)
	Lobby.left(slot)
	if stage != "fight": return
	for i in seats.size(): if seats[i].slot == slot: seats[i].slot = -1; bot(i)
static func bot(i: int) -> void:
	if off.has(i): return
	off[i] = true; orders.append({"do": "bot", "seat": i})
static func name_of(i: int) -> String: return Save.HEROES[seats[i].hero].name if i >= 0 and i < seats.size() else "somebody"
static func say(s: String, t := 3.0) -> void: line = {"s": s, "t": t}
## every frame. false: nobody plays together, the game goes its usual way
static func frame(gg, dt: float) -> bool:
	if stage == "": return false
	g = gg; Link.poll(); var box := Link.inbox.duplicate(); Link.inbox.clear(); if args.has("jitter"): box = TeamBot.slowly(box)
	for m in box: take(m)
	if line: line.t -= dt; if line.t <= 0: line = {}
	if stage == "lobby": Lobby.frame(dt)
	if stage == "fight":
		if Link.role == "guest": follow(dt)
		else: lead(dt)
		if stage == "fight": blend()
	if args and stage != "": TeamBot.frame(g, dt)
	return stage != ""
static func take(m: Dictionary) -> void:
	if Link.role == "guest": from_host(m)
	else: from_guest(m)
static func from_guest(m: Dictionary) -> void:
	var s: int = m.from
	if m.has("gone"): left(s); return
	if m.has("new"): return
	var b: PackedByteArray = m.data; if b.is_empty(): return
	match b[0]:
		HELLO: Lobby.greet(s, open(b))
		PICK: Lobby.wish(s, open(b))
		HAND:
			if not acks.has(s) or b.size() < 12: return
			acks[s] = mini(b.decode_u32(1), tick); got[s] = b.slice(5, 11); var t := StreamPeerBuffer.new(); t.data_array = b.slice(11); var a: Array = press.get(s, []); a.append_array(read_keys(t)); press[s] = a.slice(0, 48)
		MARK: if b.size() >= 9: compare(s, b.decode_u32(1), b.decode_u32(5))
		BYE: left(s)
static func from_host(m: Dictionary) -> void:
	if m.has("gone"):
		if stage == "fight": why = "The line to %s's phone is gone." % name_of(0); stop()
		elif stage == "lobby": Lobby.lost()
		elif stage == "after": Link.close()      # the result page then offers to meet again
		return
	if m.has("new"): return
	var b: PackedByteArray = m.data; if b.is_empty(): return
	match b[0]:
		FOLK: Lobby.folk_in(open(b))
		REFUSE:
			var v = open(b); if not v is String: return
			if stage == "fight": why = v; stop()
			else: Lobby.refused(v)
		START: start(open(b))
		BUNDLE: if stage == "fight": var q := unbundle(b); if q: todo.append(q)
		WAIT: if b.size() > 1: silent = 0; say("Waiting for %s's phone" % name_of(b[1]), 1.6)
		DUMP: if b.size() >= 5: dump(b.decode_u32(1))
# ---------------------------------------------------------------- the start
## host only: everybody begins with the same letter
static func call_start(list: Array, s := randi()) -> void:
	acks.clear(); got.clear(); press.clear(); off.clear(); back.clear(); fresh.clear(); orders.clear(); marks.clear(); stuck = 0; told = -1; mended = 0; mend_at = -1
	for q in list: if q.slot > 0: acks[q.slot] = 0
	heat = Heat.now(); var v := letter(list, s, 0); Link.send(pack(START, v)); start(v)
static func letter(list: Array, s: int, t: int) -> Dictionary: return {"seats": list.map(func(q): return {"slot": q.slot, "hero": q.hero, "card": q.card, "bot": q.bot, "had": q.get("had", {})}), "seed": s, "tick": t, "want": want, "heat": heat}
static func start(v) -> void:
	if not v is Dictionary or not v.get("seats") is Array or not v.get("seed") is int or not v.get("tick") is int: return
	var list := Purse.seats(v.seats); if list.size() < 2: return
	if not on: Purse.own = Save.d
	seats = list; heat = Backup.whole(v.get("heat"), 0, Heat.LIST.size() - 1, 1); seed0 = v.seed; tick = v.tick; mine = 0; want = Purse.wishes(v.get("want")) if args else {}
	for i in seats.size(): if seats[i].slot == (0 if Link.role != "guest" else Link.slot): mine = i
	on = true; stage = "fight"; closing = false; why = ""; hold = false; todo.clear(); out.clear(); clock = 0; silent = 0; deep = 1; filling = true; marks.clear(); texts.clear(); line = {}
	seed(hash([seed0, "start"])); inside = true; begin(); inside = false; Purse.start(g); remember()
## builds the fight from nothing but the seats, so that it is the same on a device that has played before and on one that has not
static func begin() -> void:
	clean(); Save.d = Purse.shared(seats); hands = seats.map(func(_q): return IDLE)
	g.hud.fingers.clear(); g.hud.feeds.clear(); g.hud.ban = {}; g.hud.lag = 1; g.mode = ""
	Bosses.want = want.get("boss", ""); Twist.force = want.get("event", ""); Recruits.want = want.get("rat", ""); g.sim_from = want.get("from", 0)
	Watch.force = seats.map(func(q): return q.hero); Breaks.reset(); g.start_run(seats[0].hero); Watch.force = []; g.sim_from = 0
	for i in g.cats.size(): g.cats[i].bot = seats[i].bot; if want.get("god"): g.cats[i].max_hp = 9999.0; g.cats[i].hp = 9999.0
	if want.get("trap"): g.trap_kind = want.trap; for c in g.cats: c.traps = g.max_traps(c)
	if want.get("core"): g.core = want.core
	if want.get("spell"): g.spell = want.spell
	g.me = g.cats[mine]; g.cam.position = g.me.position; Breaks.kept = Breaks.snapshot(g); Breaks.kept.wave = g.wave - 1
## everything a former run may have left behind and start_run() does not touch, because it does not matter for one player alone
static func clean() -> void:
	settle(); shown.clear(); shots.clear(); before.clear()
	for n in grave: if is_instance_valid(n): n.free()
	grave.clear()
	Story.leave(); Story.hard = false; Story.part = 0; Story.done = 0; Watch.lent = false; Watch.shift = 0; Watch.sure = false; Rooms.sim_level = -1; Rooms.sim_meal = PackedStringArray(); Rooms.helped = false
	Arsenal.pulse = 0; Arsenal.wave = 0; Elements.in_wave = -1; Perks.reset(g); RatPack.flee = PackedInt32Array(); Twist.reset(); Twist.way = PackedInt32Array(); Street.look = 0; Street.force = false
	Orders.always = ""; Orders.habit = -1; Orders.asks = -1; Orders.plain = false; Orders.reset(); Orders.quiet = 0; Feel.reset(); Feel.hot = false; Drill.at = 0
	g.queue.clear(); g.offer = []; g.picked = ""; g.crate = {}; g.field = PackedInt32Array(); g.mate_field = PackedInt32Array(); g.hunt_field = PackedInt32Array(); g.field_t = 0; g.total = 0; g.mist = 0; g.hold_t = 0; g.still_t = 0; g.spell_cd = 0; g.freeze = 0; g.trauma = 0
	g.spawn_t = 0; g.clear_t = 0; g.intro_t = 0; g.sim_t = 0; g.one_gate = -1; g.shape = ""; g.prize = ""; g.asked = 0; g.left = false; g.banked = false
# ---------------------------------------------------------------- the host
static func late() -> int:      # the seat everybody waits for, or -1
	for i in range(1, seats.size()): if not off.has(i) and not seats[i].bot and tick - int(acks.get(seats[i].slot, 0)) >= LAG: return i
	return -1
static func lead(dt: float) -> void:
	clock = minf(clock + dt, TICK * 6); since += dt; returns()
	while clock >= TICK and stage == "fight":
		var i := late()
		if i >= 0:
			clock = TICK; stuck += dt
			if stuck > QUIET and told != i: told = i
			if stuck > QUIET: say("Waiting for %s's phone" % name_of(i), 0.5); if since > 0.5: since = 0; Link.send(PackedByteArray([WAIT, i]))
			if stuck > PATIENCE: bot(i); stuck = 0
			return
		stuck = 0; told = -1; clock -= TICK; var hs := []; var ks := []
		for k in seats.size():
			var s: int = seats[k].slot
			if k == mine: hs.append(my_hand()); ks.append(out.duplicate()); out.clear()
			elif s > 0 and not off.has(k): hs.append(got.get(s, idle())); ks.append(press.get(s, []).slice(0, 24)); press[s] = press.get(s, []).slice(24)
			else: hs.append(idle()); ks.append([]); press.erase(s)
		var b := bundle(tick + 1, hs, ks, orders); orders.clear()
		for s in acks: Link.send(b, s)
		play(unbundle(b))      # read back, so that the host has not one bit more than the others
## somebody who was away: close behind again, or back with a new line at a break
static func returns() -> void:
	for i in off.keys():
		var s: int = seats[i].slot
		if seats[i].bot and s > 0 and acks.has(s) and tick - acks[s] < LAG / 2: off.erase(i); orders.append({"do": "human", "seat": i})
	if back.is_empty() and fresh.is_empty() or g.state not in ["break", "street"] or orders: return
	var snap := Breaks.snapshot(g)
	for s in fresh:
		var f := Lobby.who(s); var i := room(); if f.is_empty() or i < 0: continue
		if i < seats.size(): snap.guns[i] = ""; snap.bags[i] = []; snap.cats[i] = {}      # a bot makes room, its place starts anew
		var others := range(seats.size()).filter(func(k): return k != i).map(func(k): return seats[k].hero); var h: Array = [f.hero] + f.cards.keys() + Save.HEROES.keys(); h = h.filter(func(k): return k not in others)
		f.hero = h[0]; Lobby.give(f, h[0]); f.hero = h[0]; var q := {"slot": s, "hero": h[0], "card": f.cards.get(h[0], Purse.tidy({})), "bot": false, "had": {"mats": g.pouch.duplicate(), "cleared": g.cleared, "seen": g.seen.duplicate()}}
		if i < seats.size(): seats[i] = q
		else: seats.append(q)
		off.erase(i); Lobby.keys[i] = f.key; back[i] = s
	fresh.clear(); if back.is_empty(): return
	for i in back:
		var s: int = back[i]; seats[i].slot = s; seats[i].bot = false; off.erase(i); acks[s] = tick; got[s] = idle(); press[s] = []
	for i in back: Link.send(pack(START, letter(seats, seed0, tick)), back[i])
	back.clear(); orders.append({"do": "restore", "snap": snap, "seats": letter(seats, 0, 0).seats}); Lobby.tell()
## a place for a new friend: a free one, that of a bot, or that of somebody who has left and is not on the line
static func room() -> int:
	if seats.size() < MOST: return seats.size()
	var a := range(seats.size()).filter(func(i): return seats[i].bot and seats[i].slot <= 0 and not back.has(i)); var b := a.filter(func(i): return not Lobby.keys.has(i))
	return b[0] if b else a[0] if a else -1
static func compare(s: int, t: int, n: int) -> void:
	if t <= mend_at or not marks.has(t): return
	stats.marks += 1; if marks[t] == n: return
	stats.bad += 1; print("DIFFERENT at tick %d, slot %d: %d and %d, wave %d" % [t, s, marks[t], n, g.wave]); mend_at = tick + 1
	if every == 1 or args.has("dump"): var d := PackedByteArray([DUMP, 0, 0, 0, 0]); d.encode_u32(1, t); Link.send(d, s); dump(t)
	if mended < MEND: mended += 1; orders.append({"do": "again", "snap": Breaks.kept.duplicate(true)}); return
	for i in seats.size(): if seats[i].slot == s: Link.send(pack(REFUSE, "Your phone could not keep step with the others."), s); left(s)
# ---------------------------------------------------------------- a guest
static func follow(dt: float) -> void:
	clock += dt; since += dt; silent += dt
	if since >= TICK:
		since = minf(since - TICK, TICK); var s := StreamPeerBuffer.new(); s.put_u8(HAND); s.put_u32(tick); s.put_data(my_hand()); write_keys(s, out); out.clear(); Link.send(s.data_array, 0)
	if todo.size() >= deep: filling = false
	if filling: clock = minf(clock, TICK * deep); if clock >= TICK * deep and todo: filling = false
	if filling: hush(); return
	smooth_t += dt; if smooth_t > 10: smooth_t = 0; deep = maxi(1, deep - 1)
	var n := int(clock / TICK); if todo.size() > deep + 1: n = maxi(n, 1) + (todo.size() - deep) / 3
	var from := Time.get_ticks_msec(); if todo.size() > FAR: say("Catching up", 0.5)
	while n > 0 and todo and stage == "fight":
		play(todo.pop_front()); clock = maxf(0, clock - TICK); n -= 1; silent = 0
		if Time.get_ticks_msec() - from > 14: break
	if n > 0 and todo.is_empty() and clock >= TICK: filling = true; deep = mini(deep + 1, 4); smooth_t = 0
	clock = minf(clock, TICK * 4)
static func hush() -> void: if silent > QUIET and line.is_empty(): say("Waiting for %s's phone" % name_of(0), 0.5)
# ---------------------------------------------------------------- one tick
static func play(b: Dictionary) -> void:
	if b.is_empty(): return
	settle(); inside = true; tick = b.tick
	for n in grave: if is_instance_valid(n): n.free()
	grave.clear(); before.clear(); for n in movers(): before[n] = n.position
	seed(hash([seed0, tick])); for o in b.orders: order(o)
	hands = b.hands; while hands.size() < seats.size(): hands.append(IDLE); b.keys.append([])      # a friend may just have come in
	for i in seats.size(): for e in b.keys[i]: act(i, KEYS[e[0]], e[1], e[2])
	if not hold and not closing:
		if g.state == "play": g.step(TICK)
		elif g.state in ["break", "street"]: Breaks.step(g, TICK)
	dice = randi(); g.freeze = 0; g.spell_cd = g.me.spell_t; inside = false
	if closing: end_it(); return
	if tick % every == 0:
		marks[tick] = state_mark(); marks.erase(tick - 600)
		if every == 1 or args.has("dump"): texts[tick] = text(); texts.erase(tick - 60)
		if args.has("trace") and tick % 30 == 0: TeamBot.mark()
		if Link.role == "guest": var m := PackedByteArray(); m.resize(9); m[0] = MARK; m.encode_u32(1, tick); m.encode_u32(5, marks[tick]); Link.send(m, 0)
	remember()
static func act(i: int, k: String, a: int, b: int) -> void:
	if i >= g.cats.size() or seats[i].bot or closing: return
	if args.has("say"): print("ACT ", tick, " ", i, " ", k, " ", a, " ", b, " ", g.state)
	if g.state != "play": Breaks.act(g, i, k, a); return
	if hold: return
	var c: Actor = g.cats[i]
	match k:
		"dash": g.dash(c, Vector2(a, b) / 1000.0)
		"trap": g.set_trap(c, c.position, false)
		"throw": g.set_trap(c, Vector2(a, b), true)
		"ult": g.ultimate(c)
		"spell": g.cast(c)
		"reload": g.start_reload(c)
## what only the host decides
static func order(o: Dictionary) -> void:
	var i: int = o.seat if o.get("seat") is int and o.seat >= 0 and o.seat < seats.size() else -1
	match o.get("do"):
		"bot", "human":
			if i < 0: return
			seats[i].bot = o.do == "bot"; g.cats[i].bot = seats[i].bot
			if stage == "fight" and i != mine: say("A bot takes over %s" % name_of(i) if seats[i].bot else "%s is back" % name_of(i))
		"hold":
			hold = Purse.yes(o.get("on"))
			if hold == (Link.role == "guest"): g.paused = false      # the host stays on the pause page while all wait and leaves it when it goes on
		"end": why = "%s has ended the run." % name_of(0) if Link.role == "guest" else ""; g.left = true; g.lose()
		"restore":
			var list := Purse.seats(o.seats) if o.get("seats") is Array else []; if list.size() > mine and list[mine].hero == seats[mine].hero: seats = list
			begin(); Breaks.restore(g, o.get("snap"), false); say("Everybody is here again")
		"again": begin(); Breaks.restore(g, o.get("snap"), true); say("Out of step. The wave starts again.", 4)
# ---------------------------------------------------------------- comparing
const PARTS := ["position", "hp", "max_hp", "speed", "vel", "push", "face", "aim", "stun", "slow", "nap", "burn", "dead", "t", "state", "elite", "bad_step", "was_hit", "traits", "plate", "gun", "gun_mark", "trap_mark", "ammo", "mag", "cool", "reload", "dash_t", "dash_cd", "dash_dir", "safe", "down", "revive", "traps", "trap_t", "ult", "thick", "bot", "shield", "over", "rush", "eighth", "tag", "charged", "spell_t"]
static func state_list() -> Array:
	var a := [g.wave, g.state, g.queue, g.total, g.kills, g.run_time, g.pouch, g.up, g.owned.keys(), g.owned.values(), g.core, g.spell, g.trap_kind, g.street, g.field_t, g.spawn_t, g.hold_t, g.still_t, g.mist, dice, hold, Breaks.votes, Breaks.ready, Breaks.wait, Breaks.guns, Breaks.tags, g.crate, g.trap_mark, Breaks.bags]
	for b in g.bullets: a.append(b.p); a.append(b.d)
	for t in g.traps: a.append(t.p); a.append(t.t)
	for t in Arsenal.own: a.append(t.p); a.append(t.t)
	for d in g.drops: a.append(d.k); a.append(d.n); a.append(d.node.position)
	for z in Elements.zones: a.append(z.p); a.append(z.t)
	for c in g.cats + g.rats + g.decoys: a.append(c.kind); a.append(c.st.get("lit", 0)); a.append(c.st.get("finds", 0)); a.append(c.st.get("still", 0.0)); for k in PARTS: a.append(c.get(k))
	if g.boss: a.append_array([g.boss.phase_t, g.boss.ball, g.boss.summon, g.boss.pattern])
	return a
static func state_mark() -> int: return hash(state_list()) & 0xffffffff
static func text() -> String: return "\n".join(state_list().map(func(x): return var_to_str(x)))
static func dump(t: int) -> void:
	if not texts.has(t): return
	var f := FileAccess.open("res://bake/new/dump_%s_%d.txt" % [Link.role + str(Link.slot), t], FileAccess.WRITE); if f: f.store_string(texts[t])
# ---------------------------------------------------------------- between two ticks everything glides
static func movers() -> Array:
	var a: Array = []; a.append_array(g.cats); a.append_array(g.rats); a.append_array(g.decoys); for d in g.drops: a.append(d.node)
	if g.boss and g.boss.ball_spr: a.append(g.boss.ball_spr)
	return a
static func remember() -> void:
	shown.clear(); shots.clear()
	for n in movers(): var p: Vector2 = n.position; var q: Vector2 = before.get(n, p); shown.append([n, q if q.distance_squared_to(p) < 6400 else p, p])
	for b in g.bullets: shots.append([b, b.p])
static func blend() -> void:
	if g.me and is_instance_valid(g.me) and g.me.arm and not g.me.bot and not g.hud.auto and g.hud.playing() and not drive:      # your own gun turns at once
		var a: Vector2 = g.hud.aim_vec(); g.me.arm.rotation = a.angle(); g.me.arm.scale = Vector2(1, -1.0 if a.x < 0 else 1.0) / Art.Z
	if hold: return
	var k := clampf(clock / TICK, 0, 1)
	for s in shown: if is_instance_valid(s[0]): s[0].position = s[1].lerp(s[2], k)
	for s in shots: s[0].p = s[1] - s[0].v * TICK * (1 - k)
static func settle() -> void:      # back to where the fight has them
	for s in shown: if is_instance_valid(s[0]): s[0].position = s[2]
	for s in shots: s[0].p = s[1]
	shown.clear(); shots.clear()
# ---------------------------------------------------------------- the end
## called by finish() in main.gd, in the middle of a tick
static func finish(_g) -> void: closing = true
static func end_it() -> void:
	settle(); closing = false; Purse.finish(g); on = false; stage = "after"; Save.d = Purse.own; g.save(); g.state = "over"; g.paused = false; g.hud.fingers.clear(); Lobby.done()
## this device stops alone: the line is gone, or its player has had enough
static func stop() -> void:
	settle(); inside = true; g.left = true; Watch.spare = true; if g.state != "over": g.lose()
	inside = false; end_it(); if Link.role == "guest": Link.close()
static func quit(gg) -> void:      # the button "End the run"
	g = gg
	if Link.role == "guest": Link.send(PackedByteArray([BYE]), 0); Link.poll(); stop()
	else: orders.append({"do": "end"})
## the button "Keep fighting": the host who holds everybody up lets everybody go on
static func resume(gg) -> void:
	if on and hold and Link.role != "guest": pause_all(false)
	else: gg.paused = false
static func pause_all(v: bool) -> void: if Link.role != "guest": orders.append({"do": "hold", "on": v})
# ---------------------------------------------------------------- tests on this computer, see bake/team.sh
static func arg(a: String) -> void:
	if a.begins_with("--") and a.get_slice("=", 0) in ["--host", "--join", "--players", "--drive", "--trace", "--dump", "--every", "--hero", "--team", "--wave", "--boss", "--event", "--rat", "--until", "--kill", "--jitter", "--save", "--warm", "--seed", "--bots", "--sleep", "--back", "--spoil", "--god", "--say", "--build", "--key", "--gun", "--speed", "--fps", "--view", "--trap", "--core", "--spell", "--balance", "--patient", "--late", "--run"]: args[a.get_slice("=", 0).substr(2)] = a.get_slice("=", 1) if "=" in a else "1"
static func booted(gg) -> void:
	g = gg
	if OS.has_feature("web"):      # #team-drive=bot&seed=3&until=4&trace: pages in real browsers, see bake/test_lines.mjs
		var s := str(JavaScriptBridge.eval("location.hash", true)); if s.begins_with("#team-"): for a in s.substr(6).left(300).split("&"): if a.get_slice("=", 0) in LINKS: arg("--" + a)
		if args: TeamBot.setup(gg)
	if args.has("host") or args.has("join") or args.has("balance"): TeamBot.setup(gg)
