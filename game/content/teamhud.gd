class_name TeamHud
## Players together: what the screen shows of the others. Only looks at the fight, never changes it.
const COL := [Color("7ff5e6"), Color("ffd45a"), Color("9be07a"), Color("ff9ad5")]      # one for each place, also on the ring under the cat
static func col(g, a: Actor) -> Color: return COL[clampi(g.cats.find(a), 0, 3)]
static func tint(_h, a: Actor) -> Color: return Color(col(Team.g, a), 0.95)
static func ring(g, c: CanvasItem, a: Actor) -> void:
	g.oval(c, a.position, 14, Color(0.04, 0.07, 0.08, 0.7), 5.0); g.oval(c, a.position, 14, col(g, a), 2.8 if a == g.me else 2.0)
	if a == g.me: g.oval(c, a.position, 19, Color(col(g, a), 0.55), 1.4)
static func others() -> Array: return range(Team.seats.size()).filter(func(i): return i != Team.mine)
static func names(a: Array) -> String:
	var s := PackedStringArray(a.map(func(i): return Team.name_of(i))); return s[0] if s.size() == 1 else ", ".join(s.slice(0, -1)) + " and " + s[-1] if s else ""
static func arrows(g) -> Array: return others().filter(func(i): return i < g.cats.size()).map(func(i): return [g.cats[i].position, COL[i] if not g.cats[i].down or fmod(Time.get_ticks_msec() / 1000.0, 0.8) < 0.5 else Color.WHITE, "face_" + g.cats[i].kind])
static func note(h, s: String, y: float, c := Kit.BONE) -> void: h.strip(Vector2(h.size.x / 2, y), s, 15, c)
static func battle(h) -> void:
	var g = h.g; var m: Actor = g.me; var x: float = h.size.x / 2; var n := 0; var see: float = 1 - 0.55 * float(h.fades.get("p_squad", 0.0)); var fallen := []
	for i in others():
		var o: Actor = g.cats[i]; var p := Vector2(16, 62 + n * 25); n += 1; if o.down: fallen.append(i)
		Kit.box(h, Rect2(p, Vector2(132, 22)), Color(0.05, 0.08, 0.09, 0.82 * see), Color(0.05, 0.08, 0.09, 0.66 * see), Color(COL[i], 0.7 * see), 1.2, 4); Art.part(h, "face_" + o.kind, p + Vector2(12, 10), 0.46, Color(1, 1, 1, see), true); h.label(h, p + Vector2(27, 12), o.kind.capitalize(), 13, Color(COL[i], see))
		if o.down or o.bot: h.label(h, p + Vector2(127, 12), "Down" if o.down else "Bot", 13, Color(Kit.DOWN if o.down else Kit.SOFT, see), 2, false, h.semi)
		h.bar(p + Vector2(26, 15), 98, 3.6, o.revive if o.down else o.hp / o.max_hp, Color(Color("a8ec84") if o.down else Kit.AMB if o.hp < o.max_hp * 0.4 else Kit.RED, see))
	if m.down:
		var up := others().filter(func(i): return not g.cats[i].down); h.draw_rect(Rect2(x - 150, 64, 300, 72), Color(Kit.INK, 0.78)); h.label(h, Vector2(x, 94), "You are down", 30, Kit.BONE, 1, false, h.stencil)
		h.label(h, Vector2(x, 113), "Somebody is helping you" if m.revive > 0 else names(up) + " can help you" if up else "Nobody can help", 14, Kit.SOFT, 1, false, h.semi); h.bar(Vector2(x - 80, 121), 156, 7, m.revive, Color("a8ec84"))
	elif fallen and g.intro_t <= 0 and not h.ban: note(h, "%s %s down. Stand close to help." % [names(fallen), "is" if fallen.size() == 1 else "are"], 105, Kit.AMB)
	quiet(h)
static func held() -> String: return "%s paused the fight" % ("You have" if Team.mine == 0 else Team.name_of(0) + " has")
## the same line between two waves: there everybody only waits when a friend is let in
static func calm(h) -> void:
	if Team.hold: note(h, "%s is letting a friend in. The clock waits." % Team.name_of(0), 60, Kit.AMB)
	elif Team.line: note(h, Team.line.s, 60)
static func leave(h, p: Vector2) -> void: Kit.act(h, Rect2(p, Vector2(76, 32)), "leave", ("For all?" if Team.mine == 0 else "Really?") if h.ask > 0 else "End run" if Team.mine == 0 else "Leave", h.sure, "line" if h.ask > 0 else "steel", 14, true, 6)
static func quiet(h) -> void:
	if Team.hold and not h.g.paused: note(h, held(), 150, Kit.AMB)
	elif Team.line: note(h, Team.line.s, 150)
## drawn over the pause page of main game: here only this player stops
static func pause(h) -> void:
	if not Team.on: return
	var x: float = h.size.x / 2; var y: float = h.size.y / 2 + 171; var host: bool = Link.role != "guest"; if host: Kit.act(h, Rect2(x + 78, y - 12, 222, 34), "hold", "Go on for everybody" if Team.hold else "Pause for everybody", Team.pause_all.bind(not Team.hold), "on" if Team.hold else "steel", 15)
	h.strip(Vector2(x - 112 if host else x, y + 5), "Everybody waits" if Team.hold else "The others keep fighting", 15, Kit.AMB if Team.hold else Kit.BONE)
# ---------------------------------------------------------------- between two waves
static func clock(h, p: Vector2) -> void: var s := maxi(0, ceili(Breaks.wait)); h.label(h, p, "%d s" % s, 15, Kit.AMB if s <= 10 else Kit.SOFT, 2)
static func marks(h, p: Vector2, v: int) -> void:      # who wants this
	var x := 0.0; for i in Breaks.votes.size(): if Breaks.votes[i] == v and not Team.seats[i].bot: var q := p + Vector2(x, 0); h.draw_circle(q, 13, Kit.INK); h.draw_circle(q, 11.5, COL[i]); Art.part(h, "face_" + Team.seats[i].hero, q, 0.4, Color.WHITE, true); x += 27
static func shop(h) -> void:
	var g = h.g; var me := Team.mine; var v: int = Breaks.votes[me]; var was: String = g.picked; var crate: Dictionary = g.crate; g.picked = g.offer[v] if v >= 0 and v < g.offer.size() else ""; g.crate = crate.duplicate(); if Breaks.guns[me]: g.crate.gun = Breaks.guns[me]; g.crate.mark = Breaks.tags[me]
	Menus.shop(h); g.picked = was; g.crate = crate; h.hits = h.hits.filter(func(q): return q[1] not in ["stop", "next"]); var o := Kit.origin(h); var more := Kit.room(h); leave(h, o + Vector2(482, 8))
	for i in g.offer.size(): marks(h, o + Vector2(12 + i * 186 + 24, 80 + 26), i)
	var a := o + Vector2(570, 288 + more); Kit.plate(h, Rect2(a, Vector2(264, 96))); var x := a.x + 14; var ok: bool = v >= 0 or g.offer.is_empty(); var mine: bool = Breaks.ready[me]
	for i in Team.seats.size():
		if Team.seats[i].bot: continue
		var p := Vector2(x + 13, a.y + 22); Art.part(h, "face_" + Team.seats[i].hero, p, 0.56, Color.WHITE if Breaks.ready[i] else Color(1, 1, 1, 0.45), true); h.draw_arc(p, 14, 0, TAU, 24, Color(COL[i], 1.0 if Breaks.ready[i] else 0.4), 2, true); if Breaks.ready[i]: Kit.tick(h, p + Vector2(11, 8), 6, COL[i])
		x += 40
	var lost := range(Team.seats.size()).any(func(i): return Lobby.keys.has(i) and Team.seats[i].bot); var gone: bool = Lobby.can_add() and (lost or Team.room() >= 0); var w := 236.0; if gone: w = 128; Kit.act(h, Rect2(a + Vector2(150, 42), Vector2(100, 42)), "friend", "Let back in" if lost else "Add a friend", Team.open_door, "steel", 15)
	clock(h, a + Vector2(250, 28)); Kit.act(h, Rect2(a + Vector2(14, 42), Vector2(w, 42)), "ready", ("Pick an Instinct first" if w > 200 else "Pick first") if not ok else ("Waiting for the others" if w > 200 else "Waiting") if mine else "Ready", h.next, "on" if mine else "red", 17, ok)
	calm(h)
static func street(h) -> void:
	Watch.choose(h); leave(h, Kit.origin(h) + Vector2(658, 8)); var g = h.g; var o := Kit.origin(h); var more := Kit.room(h); var a := Watch.cards(g); if Watch.stakes(g): marks(h, o + Vector2(755, 52), a.size())
	Kit.box(h, Rect2(o + Vector2(530, 8), Vector2(124, 30)), Kit.INK, Kit.INK); h.label(h, o + Vector2(616, 30), "Most votes win", 14, Kit.SOFT, 2, false, h.semi); clock(h, o + Vector2(652, 30))
	var w := 828.0 / maxi(1, a.size()); for i in a.size(): marks(h, o + Vector2(12 + i * w + 34, 92), i)
	calm(h)
