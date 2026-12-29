class_name MeetWave
## Stand-in until content/team.gd exists: who is there, how fast the line is, and a wave to all. Meet.hand_over() opens it. Delete it then.
static var on := false
static var note := ""
static var waves := 0
static var n := 0; static var got := {}; static var late: Array = []; static var wrong := 0      # the endurance test, see bake/test_lines.mjs
static func enter(_g) -> void: on = true; if note == "": note = "The line stands."
static func wave() -> void: Link.send(PackedByteArray([1, Link.slot]))
static func hear() -> void:
	for m in Link.inbox:
		var who := "Player %d" % (m.from + 1)
		if m.has("new"): note = who + " is here."
		elif m.has("gone"): note = who + " has left."; got.erase(m.from)
		else:
			var d: PackedByteArray = m.data
			if d.size() == 2 and d[0] == 1:
				waves += 1; if Link._js: Link._js.waves = waves
				note = "Player %d waves." % (d[1] % 4 + 1)
				if Link.role == "host": for s in Link.open: if s != m.from: Link.send(d, s)
			elif d.size() >= 14 and d[0] == 2:      # a numbered message: straight back
				var k := d.decode_u32(2); if got.get(m.from, k - 1) != k - 1: wrong += 1
				got[m.from] = k; d[0] = 3; Link.send(d, m.from)
			elif d.size() >= 14 and d[0] == 3: late.append((Time.get_ticks_usec() - d.decode_u64(6)) / 1000.0)
	Link.inbox.clear()
	if Link._js and Link._js.flood:
		var d := PackedByteArray(); d.resize(int(Link._js.flood)); d[0] = 2; n += 1; d.encode_u32(2, n); d.encode_u64(6, Time.get_ticks_usec()); Link.send(d)
		if n % 60 == 0: Link._js.report = JSON.stringify([n, late.size(), wrong, got.values(), late.slice(-240)]); if late.size() > 100000: late.clear()
static func draw(h) -> void:
	hear(); Kit.backdrop(h, 0.72); var o := Kit.origin(h); Kit.band(h, o.y); Kit.act(h, Rect2(o + Vector2(12, 6), Vector2(74, 34)), "leave", "Leave", leave, "steel", 14, true, 6); h.label(h, o + Vector2(100, 31), "The squad", 23, Kit.BONE, 0, false, h.stencil)
	var l := o + Vector2(12, 58); Kit.plate(h, Rect2(l, Vector2(820, 200))); Kit.head(h, l + Vector2(18, 30), "Who is here", Link.debug()); Meet.places(h, l + Vector2(180, 52)); h.label(h, l + Vector2(410, 150), note, 17, Kit.RIFT, 1)
	Kit.big(h, l + Vector2(290, 216), 240, "wave", "Send a wave", wave); if Link.role == "host" and Link.open.size() < Link.MOST - 1: Kit.act(h, Rect2(l + Vector2(560, 217), Vector2(240, 46)), "more", "Add a friend", more.bind(h.g), "steel", 17)
static func more(g) -> void: on = false; Meet.more(g)
static func leave() -> void: on = false; note = ""; Link.close(); Meet.side = 0; Meet.leave()
