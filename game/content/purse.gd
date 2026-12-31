class_name Purse
## Players together: what everybody brings along and what everybody takes home.
## A card says what one cat is: level, armour, gun, upgrades. It goes over the wire once, before the start, and is checked by everyone.
## While they fight, Save.d is a save made of all cards, the same on every device; the player's own save waits in Purse.own and is never touched.
## Each player gets their own finds and a full share of the material, as after a run alone. After every wave the share so far is noted in the
## player's own save (key "team"), so a closed page loses nothing; what was paid once is never paid again.
const MARKS := ["1-6", "2-6", "5-1", "5-6", "2-3", "3-3", "4-3", "5-3"]      # finished missions that change what may appear
static var own := {}
static var run := ""        # the run this share belongs to
static var last := {}       # the share for the result page
# ---------------------------------------------------------------- cards
static func card(h: String) -> Dictionary:
	var d := Save.d; var has: bool = h in d.heroes
	return {"has": has, "xp": d.xp.get(h, 0) if has else 0, "eq": d.eq.get(h, {}).duplicate(true) if has else {}, "gun": d.gun.get(h, "") if has else "", "own": has and h in d.own, "skill": d.skill.get(h, [-1, -1, -1]) if has else [-1, -1, -1], "collar": d.collar.get(h, "") if has else "",
		"habit": d.habit.get(h, [1, 0]), "slots": d.slots.duplicate(), "spells": d.spells, "bag": d.bag, "done": MARKS.filter(func(k): return d.done.has(k))}
static func yes(v) -> bool: return v is bool and v      # 1 == true is an error, and this comes over the wire
static func tidy(v) -> Dictionary:      # nothing but what the game knows, whatever came over the wire
	if not v is Dictionary: v = {}
	var s: Array = v.get("skill") if v.get("skill") is Array and v.skill.size() == 3 else [-1, -1, -1]; var h: Array = v.get("habit") if v.get("habit") is Array and v.habit.size() == 2 else [1, 0]; var eq = Backup.worn(v.get("eq"))
	return {"has": Purse.yes(v.get("has")), "xp": Backup.whole(v.get("xp"), 0, 999999), "eq": eq if eq is Dictionary else {}, "gun": Backup.pick(v.get("gun"), Arsenal.GUNS.keys(), ""), "own": Purse.yes(v.get("own")), "skill": s.map(func(x): return Backup.whole(x, -1, 1, -1)), "collar": Backup.pick(v.get("collar"), Gear.COLLARS.keys(), ""),
		"habit": [Backup.whole(h[0], 0, 2, 1), Backup.whole(h[1], 0, 1)], "slots": Backup.ids(v.get("slots"), Save.SLOTS.keys()), "spells": Purse.yes(v.get("spells")), "bag": Backup.whole(v.get("bag"), 0, 40), "done": Backup.ids(v.get("done"), MARKS)}
## what a cat wears, for its picture in the lobby: names of sets and of the collar
static func look(v) -> Dictionary:
	var l := {}; if not v is Dictionary: return l
	for s in Save.SLOTS: if v.get(s) is String and Save.SETS.has(v[s]): l[s] = v[s]
	if v.get("collar") is String and Gear.COLLARS.has(v.collar): l.collar = v.collar
	return l
static func worn(c: Dictionary) -> Dictionary:
	var l := {"collar": c.get("collar", "")}
	for s in c.get("eq", {}): l[s] = c.eq[s].set
	return look(l)
static func seats(a: Array) -> Array:
	var out := []
	for q in a.slice(0, 8):
		if out.size() < Team.MOST and q is Dictionary and q.get("hero") is String and Save.HEROES.has(q.hero) and not out.any(func(o): return o.hero == q.hero): out.append({"npc": Backup.whole(q.get("slot"), -1, Team.MOST - 1, -1) < 0, "slot": Backup.whole(q.get("slot"), -1, Team.MOST - 1, -1), "hero": q.hero, "card": tidy(q.get("card")), "bot": Purse.yes(q.get("bot")), "had": had(q.get("had"))})
	return out
static func wishes(v) -> Dictionary:      # test links and tests
	if not v is Dictionary: return {}
	return {"from": Backup.whole(v.get("from"), 0, 60), "boss": Backup.pick(v.get("boss"), Bosses.KINDS, ""), "event": Backup.pick(v.get("event"), Twist.EVENTS.keys() + ["elites", "none"], ""), "rat": Backup.pick(v.get("rat"), Recruits.KINDS.keys(), ""), "god": Purse.yes(v.get("god")), "trap": Backup.pick(v.get("trap"), Arsenal.TRAPS.keys(), ""), "core": Backup.pick(v.get("core"), Elements.COL.keys(), ""), "spell": Backup.pick(v.get("spell"), Elements.COL.keys(), "")}
## what was there before a friend joined in the middle: not part of that friend's share
static func had(v) -> Dictionary: return {"mats": Backup.mats(v.get("mats")), "cleared": Backup.whole(v.get("cleared"), 0, 999), "seen": Backup.counts(v.get("seen"))} if v is Dictionary and v else {}
## one save made of all cards. Only "taught" and "show" stay the player's own: hints, and whether equipment is drawn
static func shared(list: Array) -> Dictionary:
	var d := Save.fresh(); d.heroes = []; d.taught = own.get("taught", []); d.show = own.get("show", 0); d.bag = 40; d.pair = list.slice(0, 2).map(func(q): return q.hero)
	for q in list:
		var h: String = q.hero; var c: Dictionary = q.card; d.heroes.append(h); d.xp[h] = c.xp; d.eq[h] = c.eq.duplicate(true); d.skill[h] = c.skill.duplicate(); d.habit[h] = c.habit.duplicate()
		if c.gun: d.gun[h] = c.gun
		if c.own: d.own.append(h)
		if c.collar: d.collar[h] = c.collar
		if c.spells: d.spells = true
		for s in Save.SLOTS: if s in c.slots and s not in d.slots: d.slots.append(s)
	for k in list[0].card.done: d.done[k] = 1
	return d
# ---------------------------------------------------------------- finds
static func kinds(c: Dictionary) -> Array: return Save.SETS.keys().filter(func(k): return {"rift": c.spells, "trapper": "1-6" in c.done, "handler": "2-6" in c.done}.get(k, Sets.is_open(k, c.done)))
## a piece of armour lies there: everybody finds one of this quality, made for what they have opened
static func find(g, it: Dictionary, p: Vector2) -> void:
	for i in Team.seats.size():
		var c: Dictionary = Team.seats[i].card; if c.slots.is_empty() or Team.seats[i].npc: continue
		var a := kinds(c); var worn: Array = c.eq.values().map(func(e): return e.set).filter(func(k): return k in a); var mine: bool = worn and randf() < 0.5; var q := {"set": (worn if mine else a).pick_random(), "slot": c.slots.pick_random(), "rar": it.rar, "lvl": 0}
		var bag: Array = Breaks.bags[i]; var here := i == Team.mine
		if bag.size() >= maxi(2, c.bag):
			var low: Dictionary = bag[0]; for o in bag: if Station.ahead(low, o): low = o
			if Station.ahead(q, low): bag.erase(low); bag.append(q)
			else: if here: g.say(p + Vector2(0, -50), "Backpack full", Color("b9c2bb"), 14)
			continue
		bag.append(q); if here: g.hud.feed(Save.name_of(q), Save.RAR[q.rar][0], "gear_%s_%s" % [q.set, q.slot]); g.play("pick")
	g.bag = Breaks.bags[Team.mine].duplicate(true)
# ---------------------------------------------------------------- the share
## whoever comes back into their own seat goes on with the same share; in a new seat a new one begins, with its own number, so that nothing is taken off twice
static func start(_g) -> void:
	var h: Dictionary = Team.seats[Team.mine].get("had", {}); run = "%x" % Team.seed0 + ("-%x" % hash(h) if h else ""); last = {}
static func share(g) -> Dictionary:
	var h: Dictionary = Team.seats[Team.mine].get("had", {}); var before: Dictionary = h.get("mats", {}); var m := {}; for k in g.pouch: m[k] = maxi(0, int((g.pouch[k] - before.get(k, 0)) / Team.more() * Heat.pay(g)))      # more cats meet more rats, so everyone still gets what a run brings
	var n: int = g.cleared - h.get("cleared", 0); var w := Breaks.done; var xp := int(((n + g.xp_more) * 10 + (w / 5 - (w - n) / 5) * 30) * Heat.pay(g))
	var seen: Dictionary = g.seen.duplicate(); for k in h.get("seen", {}): seen[k] = maxi(0, seen.get(k, 0) - h.seen[k])
	return {"run": run, "hero": Team.seats[Team.mine].hero, "mats": m, "bag": Breaks.bags[Team.mine].duplicate(true), "xp": xp, "seen": seen, "cleared": n}
## after every wave, into the player's own save
static func keep(g) -> void:
	var t: Dictionary = own.get("team", {}); var paid: Dictionary = t.get("paid", {}) if t.get("paid", {}).get("run", "") == run else {}
	own["team"] = {"open": share(g), "paid": paid}; store(g)
static func finish(g) -> void:
	keep(g); last = own.team.open; var d := Save.d; Save.d = own; pay(g); Save.d = d
static func same(a: Dictionary, b: Dictionary) -> bool: return a.set == b.set and a.slot == b.slot and a.rar == b.rar
## pays the open share, less what this run has already paid. Save.d is the player's own save
static func pay(g) -> void:
	var t: Dictionary = Save.d.team; var o: Dictionary = clean(t.get("open")); Station.xp.clear(); if o.is_empty(): return
	var was: Dictionary = clean(t.get("paid")); if was.is_empty() or was.run != o.run: was = {"run": o.run, "hero": o.hero, "mats": {}, "bag": [], "xp": 0, "seen": {}, "cleared": 0}
	var m := {}; for k in o.mats: m[k] = maxi(0, o.mats[k] - was.mats.get(k, 0))
	Save.gain(m); var gone: Array = was.bag.duplicate()
	for it in o.bag:
		var at := -1; for i in gone.size(): if same(gone[i], it): at = i; break
		if at >= 0: gone.remove_at(at)
		else: Save.keep(it.duplicate())
	for k in o.seen: Save.d.book[k] = Save.d.book.get(k, 0) + maxi(0, o.seen[k] - was.seen.get(k, 0))
	if o.hero in Save.d.heroes and o.xp > was.xp:
		Station.xp[o.hero] = o.xp - was.xp; Save.d.xp[o.hero] = Save.d.xp.get(o.hero, 0) + o.xp - was.xp; Rooms.rest({"mode": "", "cats": [{"kind": o.hero}]})
	if o.cleared >= 5 and was.cleared < 5: Stall.roll()
	for k in o.mats: o.mats[k] = maxi(o.mats[k], was.mats.get(k, 0))
	for k in was.seen: o.seen[k] = maxi(o.seen.get(k, 0), was.seen[k])
	o.bag = o.bag + gone; o.xp = maxi(o.xp, was.xp); o.cleared = maxi(o.cleared, was.cleared); Save.d.team = {"open": {}, "paid": o}
static func clean(v) -> Dictionary:
	if not v is Dictionary or not v.get("run") is String or not v.get("hero") is String or not Save.HEROES.has(v.hero): return {}
	return {"run": v.run.left(40), "hero": v.hero, "mats": Backup.mats(v.get("mats")), "bag": Backup.pieces(v.get("bag"), 80), "xp": Backup.whole(v.get("xp"), 0, 99999), "seen": Backup.counts(v.get("seen")), "cleared": Backup.whole(v.get("cleared"), 0, 999)}
## at the start of the game: a run together that this page never saw the end of
static func claim(g) -> void:
	if Save.d.team.get("open", {}).is_empty(): return
	pay(g); Station.xp.clear(); g.save()
## g.save() while they play: settings and the open share go into the own save, never the shared one
static func store(g) -> void:
	if own.is_empty(): return
	var d := Save.d; var was := Team.on; Save.d = own; Team.on = false; g.save(); Save.d = d; Team.on = was
