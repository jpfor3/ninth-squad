extends SceneTree
## the page "Play together" in every state and at three phone sizes, and what Link makes of the bytes of page/link.js. The codes: bake/test_code.mjs, real lines: bake/test_lines.mjs
var ok := 0; var bad := 0; var m; var sees := 0
func want(s: String, b: bool) -> void:
	if b: ok += 1
	else: bad += 1; print("FAILED ", s)
func _init() -> void: run.call_deferred()
func names() -> Array: return m.hud.hits.map(func(q): return q[1])
func look(what: String, need: Array, none: Array = []) -> void:
	m.hud.queue_redraw(); await process_frame; await process_frame; sees += 1; var h = m.hud; var f: Rect2 = h.full().grow(1)
	for k in need: want("%s: button %s" % [what, k], k in names())
	for k in none: want("%s: no button %s" % [what, k], k not in names())
	for i in h.hits.size():
		var a: Rect2 = h.hits[i][0]; want("%s: %s on the screen" % [what, h.hits[i][1]], f.encloses(a)); want("%s: %s large enough" % [what, h.hits[i][1]], a.size.y >= 34 and a.size.x >= 34)
		for j in i: var b: Rect2 = h.hits[j][0]; want("%s: %s over %s" % [what, h.hits[i][1], h.hits[j][1]], not a.grow(-4).intersects(b.grow(-4)))
func msg(s: int, k: int, d := PackedByteArray()) -> PackedByteArray: var b := PackedByteArray([s, k, 0, 0, 0, 0]); b.encode_u32(2, d.size()); b.append_array(d); return b
func run() -> void:
	# the bytes of the script
	Link.close(); Link.read(msg(1, 1) + msg(1, 0, PackedByteArray([7, 8, 9])) + msg(1, 0) + msg(1, 3, PackedByteArray([1])), "host", 0, "0:iPhone,1:Mac")
	want("a line", Link.role == "host" and Link.open == {1: true} and Link.who == {0: "iPhone", 1: "Mac"} and Link.away.has(1)); want("in order", Link.inbox.size() == 3 and Link.inbox[0].has("new") and Link.inbox[1].data == PackedByteArray([7, 8, 9]) and Link.inbox[2].data.is_empty())
	Link.read(msg(1, 3, PackedByteArray([0])) + msg(1, 2), "host", 0, "0:iPhone"); want("back and gone", Link.away.is_empty() and Link.open.is_empty() and Link.inbox[3].has("gone") and not Link.who.has(1)); Link.close(); want("closed", not Link.active() and Link.inbox.is_empty() and Link.who.is_empty())
	seed(3); for i in 3000: var b := PackedByteArray(); for k in randi() % 40: b.append(randi() % 256 if randi() % 3 else 0); Link.read(b, "guest", 1, "")
	want("damaged bytes do no harm", true); Link.close(); want("no ping without a line", Link.ping() < 0 and Link.debug().begins_with("alone"))
	# the page
	m = load("res://main.tscn").instantiate(); root.add_child(m); for i in 4: await process_frame
	Save.mute = true
	for z in [Vector2i(844, 390), Vector2i(932, 430), Vector2i(667, 375)]:
		root.size = z; var at := "%dx%d " % [z.x, z.y]; m.state = "title"; Meet.on = false; await look(at + "title", ["story", "watch", "together", "drill", "backup"])
		m.hud.hits.filter(func(q): return q[1] == "together")[0][2].call(); await look(at + "choose, no browser", ["back"], ["host", "join", "story"]); Meet.fake = ["load", "", "", 0, 0]; await look(at + "choose", ["back", "host", "join"])
		var long := "The camera of this phone is used by something else, and this sentence is here to be as long as the longest that the page for meeting up could ever say to you."
		for side in [1, 2]:
			Meet.side = side
			for v in ["load", "camera", "make", "code", "scan", "nocam", "connect", "blocked", "full", "up", ""]: for cam in ["ok", "denied", "none", "busy"]: for w in ["", long]: for old in [0, 1]:
				Meet.fake = [v, w, cam, old * 400, old]; await look(at + "%s side %d %s" % [v, side, cam], ["back"], ["story"])
		Meet.side = 1; Meet.fake = ["code", "", "ok", 3, 0]; await look(at + "host", ["scan", "m_text", "m_fresh"]); Meet.fake = ["code", "", "denied", 3, 0]; await look(at + "host without camera", ["text", "m_scan"]); Meet.fake = ["blocked", "", "ok", 0, 0]; await look(at + "blocked", ["back", "fresh"]); Meet.side = 2; Meet.fake = ["nocam", "", "denied", 3, 0]; await look(at + "guest without camera", ["text", "m_again"])
		Meet.leave(); want("first step back", Meet.on and Meet.side == 0); Meet.leave(); want("second step back", not Meet.on); Meet.fake = []
	# a line stands: over to the team, and back for the next friend
	Meet.enter(m); Meet.fake = ["up", "", "ok", 0, 0]; Meet.side = 1; await look("before", ["back"]); Link.role = "host"; Link.open[1] = true; Link.who[1] = "iPhone"; await look("handed over", [], ["host"]); want("the page is through", not Meet.on and Team.stage == "lobby")
	Team.open_door(); await look("for the next friend", ["back"], ["start"]); want("page is back", Meet.on and Link.open.size() == 1); Meet.leave(); want("lines stay when the page closes", Link.open.size() == 1 and not Meet.on and Team.stage == "lobby")
	Team.open_door(); Link.open[2] = true; await look("the second friend", []); want("the lobby goes on", not Meet.on and Team.stage == "lobby" and Lobby.folk.size() == 1); Team.leave(m); want("all closed", Link.open.is_empty() and not Meet.on and m.state == "title")
	# the lobby, the breaks and the end, with two to four players, as host and as guest. The fight itself stands still
	m.set_process(false)
	for z in [Vector2i(844, 390), Vector2i(932, 430), Vector2i(667, 375)]:
		root.size = z
		for role in ["host", "guest"]: for n in [2, 3, 4]:
			var at := "%dx%d %s %d " % [z.x, z.y, role, n]; Link.close(); Link.role = "host"; Lobby.me = "rook"; Story.pretend(3, 5); Team.enter(m)
			for i in range(1, n): Link.open[i] = true; Link.who[i] = "iPhone"; Lobby.greet(i, {"build": Lobby.build(), "key": str(i), "hero": Save.HEROES.keys()[i * 2], "cards": Lobby.cards()})
			var list := Lobby.folk.map(func(f): return {"slot": f.slot, "hero": f.hero, "card": Purse.tidy(f.cards[f.hero]), "bot": false}); Link.role = role
			if role == "guest": Link.slot = 1; await look(at + "lobby", ["home", "cat_ash"], ["start", "more", "friend"])
			else: await look(at + "lobby", ["home", "start", "cat_ash"] + (["friend"] if n < 4 else []), [])
			Team.start({"seats": list, "seed": 5, "tick": 0, "want": {}}); want(at + "starts", m.cats.size() == n); m.intro_t = 0; await look(at + "fight", ["pause"]); m.cats[1].down = true; m.cats[0].down = true; await look(at + "two down", ["pause"]); m.paused = true; await look(at + "pause page", ["resume", "quit"] + (["hold"] if role == "host" else []), ["hold"] if role == "guest" else []); m.paused = false
			for c in m.cats: c.down = false
			Team.inside = true; m.rats.clear(); m.queue.clear(); m.wave = 5; m.pouch = {"scrap": 900, "leather": 90, "powder": 90, "plate": 90}; m.open_break(); await look(at + "break", ["pick0", "pick2", "buygun"], ["stop", "next"]); for i in n: Breaks.act(m, i, "pick", i % 2); Breaks.act(m, i, "ready", 1)
			await look(at + "break, ready", ["ready"]); if role == "host": Link.open.erase(1); Team.left(1); Team.seats[1].bot = true; await look(at + "one has left", ["ready", "friend"])
			m.state = "street"; Breaks.blank(20); for i in n: Breaks.act(m, i, "street", 1)
			await look(at + "street", ["street0", "street1"]); Team.inside = false; Team.why = "The line to Rook's phone is gone." if role == "guest" else ""; Team.stop(); await look(at + "the end", ["home"] + (["again"] if role == "host" else []))
			Team.leave(m); m.state = "title"
	print("%d states, %d fine, %d FAILED" % [sees, ok, bad]); quit()
