class_name Lobby
## The page where everybody on the line picks a cat, and the result page after a run together. The host picks what to play and starts;
## a guest only sends a wish and sees the list the host sends back. No cat is there twice. If all cats of a player are taken, the Long Watch lends one.
const EXTRA := "boulder"         # everybody may take him, like in the Long Watch
static var folk: Array = []      # slot, key, hero, level, own. Only the host also has cards
static var keys := {}            # host: seat -> key, to know a phone that comes back
static var names := {}           # slot -> what the player is called, if the page before this one asked
static var bots := 0
static var heat := 1             # guest: what the host has chosen
static var me := ""              # the cat I would like
static var said := ""
static var busy := false         # the others are in a fight, wait here
static var asked := 9.0
static var mykey := ""
static var sorry := 0.0
static func key() -> String:      # the same after the page was loaded again
	if mykey: return mykey
	mykey = Team.args.get("key", "%08x%08x" % [randi(), randi()])
	if OS.has_feature("web") and Team.args.is_empty(): var s = JavaScriptBridge.eval("(()=>{try{let k=localStorage.nsPlayer;if(!k){k='%s';localStorage.nsPlayer=k}return k}catch(e){return ''}})()" % mykey, true); if s is String and s != "": mykey = s
	return mykey
static func build() -> String:
	if Team.args.has("build"): return Team.args.build
	var s = JavaScriptBridge.eval("typeof BUILD==='string'?BUILD:''", true) if OS.has_feature("web") else ""
	return (s if s is String and s != "" else "dev") + (" test" if Team.args and OS.has_feature("web") else "")
static func enter() -> void:
	folk = []; keys = {}; said = ""; busy = false; asked = 9; bots = 0
	if me == "": me = Save.pair(false)[0]
	if Link.role != "guest": folk = [{"slot": 0, "key": key(), "hero": "", "cards": cards()}]; give(folk[0], me); tell()
static func cards() -> Dictionary:
	var a := {}
	for h in Save.HEROES: if h in Save.d.heroes or h == EXTRA: a[h] = Purse.card(h)
	return a
static func hello() -> Dictionary: return {"build": build(), "key": key(), "hero": me, "cards": cards()}
static func who(slot: int) -> Dictionary:
	for f in folk: if f.slot == slot: return f
	return {}
static func taken(h: String, slot: int) -> bool: return folk.any(func(f): return f.hero == h and f.slot != slot)
## what this player may take: own cats that are free, or any free one if there are none
static func may(own: Array, slot: int) -> Array:
	var a := own.filter(func(h): return not taken(h, slot)); return a if a else Save.HEROES.keys().filter(func(h): return not taken(h, slot))
static func give(f: Dictionary, h: String) -> void:
	var a := may(f.cards.keys(), f.slot); f.hero = h if h in a else f.hero if f.hero in a else a[0]
	f.own = f.cards.has(f.hero) and f.cards[f.hero].has; f.level = mini(10, int(sqrt(f.cards[f.hero].xp / 60.0)) + 1) if f.own else 1
# ---------------------------------------------------------------- the host
static func greet(s: int, v) -> void:
	if not v is Dictionary: return
	if str(v.get("build")) != build(): said = "Another phone has a different version of the game. Reload the page on both."; Link.send(Team.pack(Team.REFUSE, "The other phone has a different version of the game. Reload the page on both."), s); left(s); return
	var k := str(v.get("key")).left(32); var c := {}; var got = v.get("cards")
	if got is Dictionary: for h in Save.HEROES: if got.has(h): c[h] = Purse.tidy(got[h])
	if c.is_empty(): c[EXTRA] = Purse.tidy({})
	var f := who(s); if f.is_empty(): f = {"slot": s, "hero": ""}; folk.append(f)
	f.key = k; f.cards = c; f.reads = false; give(f, str(v.get("hero"))); if Team.stage == "fight": returned(s, k)
	tell()
## the same phone with a new line, while the others fight
static func returned(s: int, k: String) -> void:
	for i in keys:
		if keys[i] != k or i >= Team.seats.size() or Team.back.has(i): continue
		var was: int = Team.seats[i].slot; if was == s: return
		if was > 0 and Team.acks.has(was) and not Team.off.has(i) and Team.tick - int(Team.acks[was]) < Team.LAG / 2: continue      # this one is still playing, so it is somebody else
		if was > 0: Team.left(was)
		Team.back[i] = s; return
	if s not in Team.fresh and not Team.seats.any(func(q): return q.slot == s): Team.fresh.append(s)      # somebody new
static func wish(s: int, v) -> void: var f := who(s); if f and v is String and Save.HEROES.has(v): give(f, v); tell()
static func left(s: int) -> void: folk = folk.filter(func(f): return f.slot != s); names.erase(s); tell()
static func tell() -> void:
	if Link.role == "guest": return
	folk.sort_custom(func(a, b): return a.slot < b.slot); bots = clampi(bots, 0, maxi(0, Team.MOST - folk.size()))
	var v := {"folk": folk.map(func(f): return {"slot": f.slot, "hero": f.hero, "level": f.level, "own": f.own, "reads": f.get("reads", false), "look": Purse.worn(f.cards.get(f.hero, {}))}), "bots": bots, "busy": Team.stage == "fight", "heat": Heat.now()}
	for f in folk: if f.slot > 0: Link.send(Team.pack(Team.FOLK, v), f.slot)
static func can_start() -> bool: return folk.size() >= 2
static func more_bots(n: int) -> void: bots = clampi(bots + n, 0, Team.MOST - folk.size()); tell()
static func go() -> void:
	if not can_start(): return
	folk[0].cards = cards(); keys = {}; var list := []
	for f in folk: keys[list.size()] = f.key; list.append({"slot": f.slot, "hero": f.hero, "card": f.cards.get(f.hero, Purse.tidy({})), "bot": false})
	for h in [EXTRA] + Save.HEROES.keys(): if list.size() < folk.size() + bots and not list.any(func(q): return q.hero == h): list.append({"slot": -1, "hero": h, "card": Purse.tidy(Purse.card(h)), "bot": true})
	Team.call_start(list, int(Team.args.get("run", randi()))); tell()
# ---------------------------------------------------------------- a guest
static func folk_in(v) -> void:
	if not v is Dictionary or not v.get("folk") is Array: return
	folk = v.folk.filter(func(f): return f is Dictionary and f.get("slot") is int and f.get("hero") is String and Save.HEROES.has(f.hero) and f.get("level") is int).slice(0, Team.MOST); bots = Backup.whole(v.get("bots"), 0, 2); busy = Purse.yes(v.get("busy")); heat = Backup.whole(v.get("heat"), 0, Heat.LIST.size() - 1, 1)
static func lost() -> void: said = "The line to the other phone is gone."; Link.close(); folk = []
static func refused(s: String) -> void: said = s.left(120); Link.close(); folk = []
static func pick(h: String) -> void:
	me = h
	if Link.role == "guest": Link.send(Team.pack(Team.PICK, h), 0)
	elif folk: give(folk[0], h); tell()
## every frame on this page: a guest says hello until it is heard, and again while the others fight, that is how it gets back in
static func frame(dt: float) -> void:
	asked += dt; sorry = maxf(0, sorry - dt)
	if Link.role == "guest" and asked > (3.0 if busy else 1.0) and Link.open.has(0) and (folk.is_empty() or busy): asked = 0; Link.send(Team.pack(Team.HELLO, hello()), 0)
static func done() -> void:
	for f in folk: f.reads = f.slot > 0 and Link.role != "guest"      # still on the result page
	folk = folk if Link.role != "guest" else []; busy = false; tell()
static func again() -> void:
	Team.stage = "lobby"; Team.g.state = "team"; asked = 9; said = ""
	if Link.role != "guest" and folk: folk[0].cards = cards(); give(folk[0], folk[0].hero); tell()
	elif Link.role == "guest": folk = []
# ---------------------------------------------------------------- the page
static func draw(h) -> void:
	var g = h.g; Kit.backdrop(h, 0.72); var o := Kit.origin(h); var more := Kit.room(h); Kit.band(h, o.y); h.label(h, o + Vector2(16, 31), "Fight together", 23, Kit.BONE, 0, false, h.stencil)
	h.label(h, o + Vector2(828, 30), "%d of %d players are here" % [folk.size(), Team.MOST] if folk else "", 14, Kit.SOFT, 2, false, h.semi); Kit.slide(h, "lobby"); var tall := 170 + more; var slot := Link.slot if Link.role == "guest" else 0; var y := 246 + more
	if folk.is_empty():
		Kit.plate(h, Rect2(o + Vector2(172, 110), Vector2(500, 150))); h.para(o + Vector2(196, 160), said if said else "Waiting for the other phone", 18, 452, Kit.BONE, HORIZONTAL_ALIGNMENT_CENTER, 3)
		Kit.act(h, Rect2(o + Vector2(12, 326 + more), Vector2(150, 46)), "home", "Leave", Team.leave.bind(g), "steel", 17); h.draw_set_transform(Vector2.ZERO); return
	var kr := Rect2(o + Vector2(364, 4), Vector2(116, 38)); if Link.role == "guest": Kit.well(h, kr); Heat.face(h, kr, heat)
	else: Heat.knob(h, kr)
	for i in Team.MOST:
		var r := Rect2(o + Vector2(12 + i * 207, 56), Vector2(199, tall)); var f: Dictionary = folk[i] if i < folk.size() else {}; var bot := f.is_empty() and i < folk.size() + bots; var c := TeamHud.COL[i] as Color; var mid := r.position.x + 99
		if f.is_empty() and not bot:
			Kit.well(h, r); h.label(h, r.get_center() + Vector2(0, -24 if can_add() and i == folk.size() + bots else 5), "Free place", 15, Kit.DIM, 1, false, h.semi); if can_add() and i == folk.size() + bots: Kit.act(h, Rect2(r.position + Vector2(24, tall / 2), Vector2(151, 44)), "friend", "Add a friend", Team.open_door, "steel", 17)
			continue
		Kit.plate(h, r, "card", 20); Kit.box(h, Rect2(r.position + Vector2(12, 12), Vector2(175, tall - 66)), Color(c, 0.3), Color(c, 0.06), Color("070b0c"))
		if bot: h.label(h, Vector2(mid, r.position.y + tall * 0.4), "Bot", 22, Kit.SOFT, 1, false, h.stencil); h.label(h, Vector2(mid, r.end.y - 34), "Joins at the start", 14, Kit.SOFT, 1, false, h.semi); continue
		Wear.portrait(h, f.hero, Vector2(mid, r.position.y + (tall - 42) / 2), 0.62 + more / 300, Color.WHITE, Purse.worn(f.cards.get(f.hero, {})) if f.has("cards") else Purse.look(f.get("look"))); h.label(h, Vector2(mid, r.end.y - 34), Save.HEROES[f.hero].name, 18, c, 1)
		h.label(h, Vector2(mid, r.end.y - 16), "Still looks at the finds" if Purse.yes(f.get("reads")) and f.slot != slot else ("Level %d" % f.level if f.own else "Lent, level 1") + (", you" if f.slot == slot else ", host" if f.slot == 0 else ", " + str(names.get(f.slot, Link.who.get(f.slot, ""))).left(12) if names.has(f.slot) or Link.who.has(f.slot) else ""), 13, Kit.BONE if f.slot == slot else Kit.SOFT, 1, false, h.semi)
		if f.slot == slot: Kit.frame(h, Rect2(r.position + Vector2(1, 1), r.size - Vector2(2, 6)), Kit.AMB, 2.6, 14)
	Kit.head(h, o + Vector2(16, y), "Your cat", busy_text() if busy else said if said else "each cat can be there once"); var mine := who(slot); var own: Array = cards().keys(); var free := may(own, slot); var n := 0
	for k in Save.HEROES:
		var r := Rect2(o + Vector2(12 + n * 79, y + 9), Vector2(73, 60)); var on: bool = mine.get("hero") == k; var ok: bool = k in free; n += 1
		Kit.act(h, r, "cat_" + k, "", pick.bind(k), "on" if on else "steel", 13, ok, 1); Art.part(h, "face_" + k, r.get_center() - Vector2(0, 8), 0.84, Color.WHITE if ok else Color(1, 1, 1, 0.3), true); h.label(h, Vector2(r.get_center().x, r.end.y - 5), Save.HEROES[k].name if ok or taken(k, slot) else "Not yet", 13, Kit.BONE if ok else Kit.DIM, 1, false, h.semi)
	var q := o + Vector2(576, y + 9); Kit.well(h, Rect2(q, Vector2(256, 60))); h.label(h, q + Vector2(12, 24), "The Long Watch", 15, Kit.AMB)
	if Link.role != "guest":
		h.label(h, q + Vector2(12, 45), "Bots: %d" % bots, 14, Kit.BONE, 0, false, h.semi); Kit.act(h, Rect2(q + Vector2(152, 12), Vector2(44, 36)), "less", "-", more_bots.bind(-1), "steel", 20, bots > 0, 1); Kit.act(h, Rect2(q + Vector2(203, 12), Vector2(44, 36)), "more", "+", more_bots.bind(1), "steel", 20, folk.size() + bots < Team.MOST, 1)
		Kit.big(h, o + Vector2(576, 323 + more), 256, "start", "Start", go, can_start())
	else: h.label(h, q + Vector2(12, 45), "Endless waves, a boss every five", 13, Kit.SOFT, 0, false, h.semi); h.label(h, o + Vector2(704, 352 + more), "%s starts the fight" % Save.HEROES[folk[0].hero].name, 16, Kit.BONE, 1, false, h.semi)
	Kit.act(h, Rect2(o + Vector2(12, 326 + more), Vector2(150, 46)), "home", "Leave", Team.leave.bind(g), "steel", 17); h.label(h, o + Vector2(176, 354 + more), "Everybody plays with their own cat and takes their own finds home." if can_start() or Link.role == "guest" else "Nobody else is here yet. Add a friend to start.", 14, Kit.SOFT, 0, false, h.semi); h.draw_set_transform(Vector2.ZERO)
static func can_add() -> bool: return Link.role == "host" and Link._srv == null and Link.open.size() < Link.MOST - 1
static func busy_text() -> String: return "the others are fighting, you join when they pause or finish"
# ---------------------------------------------------------------- after a run together
static func over(h) -> void:
	var g = h.g; Kit.backdrop(h, 0.74); var o := Kit.origin(h); var more := Kit.room(h); Kit.band(h, o.y); var tall := 252 + more; h.label(h, o + Vector2(16, 31), "The watch is over" if g.left or Team.why else "The squad has fallen", 23, Kit.BONE, 0, false, h.stencil)
	h.label(h, o + Vector2(828, 30), Team.why if Team.why else "Everything you found comes home", 14, Kit.AMB if Team.why else Kit.SOFT, 2, false, h.semi); Kit.slide(h, "over"); var a := o + Vector2(12, 58); Kit.plate(h, Rect2(a, Vector2(404, tall))); Kit.head(h, a + Vector2(18, 28), "This run together", "%d cleared" % g.cleared)
	var n: int = Team.seats.size(); var w := 372.0 / maxi(1, n)
	for i in n:
		var s: Dictionary = Team.seats[i]; var c := a + Vector2(16 + w * (i + 0.5), 0); Wear.portrait(h, s.hero, c + Vector2(0, 92), 0.5, Color.WHITE, Purse.worn(s.card)); h.label(h, c + Vector2(0, 156), Save.HEROES[s.hero].name, 15, TeamHud.COL[i], 1)
		if i == Team.mine: h.label(h, c + Vector2(0, 173), "+%d experience" % Station.xp[s.hero] if Station.xp.has(s.hero) else "No wave cleared" if s.card.has else "You, lent", 13, Kit.RIFT, 1, false, h.semi)
		elif s.bot: h.label(h, c + Vector2(0, 173), "Bot", 13, Kit.SOFT, 1, false, h.semi)
	Kit.stats(h, Rect2(a + Vector2(16, tall - 60), Vector2(372, 44)), [[str(g.wave), "Wave"], [str(g.kills), "Rats beaten"], ["%d:%02d" % [int(g.run_time) / 60, int(g.run_time) % 60], "Time"], [str(g.cleared / 5), "Bosses beaten"]])
	Station.loot(h, o + Vector2(424, 58), 408, tall, true); Kit.act(h, Rect2(o + Vector2(12, 326 + more), Vector2(150, 46)), "home", "To the station", go_home.bind(g), "steel", 17)
	if Link.role: Kit.big(h, o + Vector2(576, 323 + more), 256, "again", "To the others", again)
	elif OS.has_feature("web"): Kit.big(h, o + Vector2(576, 323 + more), 256, "again", "Meet again", meet_again.bind(g))
	h.draw_set_transform(Vector2.ZERO)
static func go_home(g) -> void: Team.leave(g); Station.enter(g); Station.tab = "watch"
static func meet_again(g) -> void: Team.leave(g); Meet.enter(g)
