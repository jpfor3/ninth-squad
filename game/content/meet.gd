class_name Meet
## The page "Play together": up to four players in one Wi-Fi find each other without any server. The host shows a code, a friend scans it and
## shows an answer, the host scans that, and the line stands (content/link.gd). The camera picture, the QR code and the text fields are HTML
## that lies over this page, see page/link.js; it also decides what happens next, this file draws it.
## When a line stands, hand_over() gives the game to Team.enter(g). From there more(g) comes back for the next friend.
const SIDE := 292.0               # the code on the screen
static var on := false
static var side := 0              # 0 not chosen, 1 host, 2 guest
static var lines := 0             # that stood when the page was opened
static var laid := ""
static var heard := ""; static var seen: Array = ["", "", "", 0, 0]      # view, message, camera, age of the code in seconds, is it old
static var want := 0              # what was tapped while the script was still loading
static var fake: Array = []       # tests: takes the place of what the script says
static var game                   # main.gd
static func enter(g) -> void: game = g; on = true; side = 0; lines = 0; want = 0; heard = ""; seen = ["", "", "", 0, 0]; Link.close(); if OS.has_feature("web"): Link.web()
## the host wants a further friend
static func more(g) -> void:
	game = g; on = true; side = 1; lines = Link.open.size(); want = 0; var j := Link.web(); if j: j.patience(60); j.more()
static func leave() -> void:
	if Link.open or Team.stage: hand_over(game); return
	if side: side = 0; place(null, Rect2()); Link.close(); return
	on = false; place(null, Rect2()); Link.close()
## the one place that knows what comes after
static func hand_over(g) -> void:
	place(null, Rect2()); var j := Link.web(); if j: j.patience(8); j.hide()
	on = false; Team.enter(g)
static func pick(n: int) -> void:
	side = n; var j := Link.web(); want = 0 if j else n
	if j == null: return
	j.patience(60)
	if n == 1: j.host()
	else: j.join()
static func ask(what: String) -> void:
	var j := Link.web(); if j == null: return
	match what:
		"scan": j.scan()
		"back": j.back()
		"fresh": j.fresh()
		"again": j.join()
		"text": j.text("ask" if side == 2 and seen[0] != "code" else "show")
static func see() -> Array:
	if fake: return fake
	var j := Link.web(); if j == null: return ["load", "A part of the game could not be loaded. Connect to the internet once, then try again." if Link.trouble() else "", "", 0, 0]
	if want: pick(want)
	var s := str(j.look()); if s == heard: return seen
	heard = s; var q = JSON.parse_string(s); if q is Array and q.size() == 5: seen = q
	return seen
## tells the script where the code belongs, as shares of the page
static func place(h, r: Rect2) -> void:
	var j: JavaScriptObject = Link._js; if j == null: return
	var q := [0.0, 0.0, 0.0, 0.0]
	if h and r.size.x > 0: var t: Rect2 = h.get_transform() * r; var v: Vector2 = h.get_viewport_rect().size; q = [t.position.x / v.x, t.position.y / v.y, t.size.x / v.x, t.size.y / v.y]
	var s := str(q); if s != laid: laid = s; j.place(q[0], q[1], q[2], q[3])
# ---------------------------------------------------------------- drawing
## the card on the title screen
static func card(h, p: Vector2) -> void:
	Kit.plate(h, Rect2(p, Vector2(200, 258))); var w := Rect2(p + Vector2(14, 14), Vector2(172, 104)); Kit.well(h, w); var c := w.get_center(); var i := 0
	for k in ["ash", "boulder", "rook"]: Art.part(h, "art_" + k, c + Vector2([-50, 50, 0][i], [4, 4, 0][i]), [0.46, 0.46, 0.6][i], Color(0.7, 0.75, 0.77) if i < 2 else Color.WHITE, true); i += 1
	h.label(h, p + Vector2(18, 144), "Together", 21, Kit.BONE, 0, false, h.stencil); h.para(p + Vector2(18, 163), "Up to four in one Wi-Fi, each on their own phone.", 14, 168, Kit.SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
	Kit.act(h, Rect2(p + Vector2(18, 197), Vector2(164, 44)), "together", "Play together", enter.bind(h.g), "steel", 17)
static func draw(h) -> void:
	if OS.has_feature("web"): Link.poll()
	if Link.open.size() > lines: hand_over(h.g); return
	lines = Link.open.size()
	Kit.backdrop(h, 0.72); var o := Kit.origin(h); var tall := 318 + Kit.room(h); Kit.band(h, o.y); var b := Rect2(o + Vector2(12, 6), Vector2(44, 34)); Kit.act(h, b, "back", "", leave, "steel", 14, true, 6)
	var c := b.get_center(); h.draw_polyline(PackedVector2Array([c + Vector2(4, -8), c + Vector2(-5, 0), c + Vector2(4, 8)]), Kit.BONE, 3, true); h.label(h, o + Vector2(70, 31), "Play together", 23, Kit.BONE, 0, false, h.stencil)
	h.label(h, o + Vector2(828, 30), "Everybody in the same Wi-Fi, not a guest network.", 14, Kit.SOFT, 2, false, h.semi)
	if side == 0: choose(h, o + Vector2(12, 58), tall)
	else: meeting(h, o + Vector2(12, 58), tall, see())
	h.draw_set_transform(Vector2.ZERO)
static func choose(h, l: Vector2, tall: float) -> void:
	Kit.slide(h, "meet"); place(h, Rect2()); var ok := OS.has_feature("web") or not fake.is_empty(); var t := tall - 62
	for i in 2:
		var p := l + Vector2(i * 412, 0); Kit.plate(h, Rect2(p, Vector2(404 + i * 4, t))); Kit.head(h, p + Vector2(18, 30), ["You start", "A friend has started"][i])
		var w := Rect2(p + Vector2(18, 44), Vector2(368 + i * 4, t - 172)); Kit.well(h, w); var m := w.get_center(); var z := 0
		if i == 0: for k in ["ash", "rook", "boulder", "sonjimon"]: Art.part(h, "art_" + k, m + Vector2(-129 + z * 86, 0), 0.5, Color.WHITE if z == 1 else Color(0.55, 0.6, 0.62), true); z += 1
		else: finder(h, m, 60)
		h.para(p + Vector2(20, t - 106), ["You show a code. Friends join one after the other, up to three.", "Scan the code on their screen, then show them yours."][i], 14, 368, Kit.SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
		if i == 0: Kit.big(h, p + Vector2(20, t - 74), 364, "host", "Host", pick.bind(1), ok)
		else: Kit.act(h, Rect2(p + Vector2(20, t - 73), Vector2(368, 46)), "join", "Join", pick.bind(2), "green", 20, ok)
	h.label(h, l + Vector2(410, t + 26), "The camera reads the codes, nothing else. No picture is kept or sent." if ok else "This works in the browser version of the game.", 15, Kit.BONE if ok else Kit.DOWN, 1, true)
	h.label(h, l + Vector2(410, t + 47), "Without a camera you can send the codes as text.", 14, Kit.SOFT, 1, true, h.semi)
## the corners of a camera frame around a small code
static func finder(h, m: Vector2, s: float) -> void:
	for a in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: var q: Vector2 = m + a * s * 0.72; h.draw_polyline(PackedVector2Array([q - Vector2(a.x * s * 0.3, 0), q, q - Vector2(0, a.y * s * 0.3)]), Kit.RIFT, 3, true)
	var k := s / 7.0
	for y in 7: for x in 7: if [93, 81, 85, 2, 91, 40, 77][y] >> x & 1: h.draw_rect(Rect2(m + Vector2(x - 3.5, y - 3.5) * k, Vector2(k, k)), Kit.BONE)
static func meeting(h, l: Vector2, tall: float, q: Array) -> void:
	Kit.slide(h, "meet%d" % side); var view: String = q[0]; var bad: String = q[1]; var host := side == 1; var no_cam: bool = q[2] in ["denied", "none", "busy"]
	Kit.plate(h, Rect2(l, Vector2(320, tall))); var s := SIDE; var a := Rect2(l + Vector2(14, (tall - s) / 2 - 1), Vector2(s, s)); Kit.well(h, a); place(h, a if view in ["code", "scan"] else Rect2())
	if view not in ["code", "scan"] or fake: finder(h, a.get_center(), 90)
	var r := l + Vector2(328, 0); Kit.plate(h, Rect2(r, Vector2(492, tall))); var y := 30.0
	if host and view != "blocked": Kit.head(h, r + Vector2(18, y), "Your squad", "%d of 4" % (1 + Link.open.size())); places(h, r + Vector2(16, y + 11)); y += 98
	var head := ""; var says: Array = []
	match view:
		"load": head = "One moment"; says = ["The page for meeting up is loading."]
		"camera": head = "Allow the camera"; says = ["It reads the code on the other screen. No picture is kept or sent."]
		"make": head = "One moment"; says = ["Your code is being made."]
		"connect": head = "Connecting"; says = ["This takes a few seconds."]
		"blocked": head = "Your phones can't reach each other"; says = ["Both codes were fine. Most likely the Wi-Fi keeps your phones apart.", "1  Make sure you're both in the same Wi-Fi, and not in a guest network.", "2  Turn off any VPN on both phones.", "3  If it still fails, the router may be blocking it. Look for AP isolation in its settings and turn it off, or try another Wi-Fi.", "Then tap Try again. Your friend has to tap Start again."]
		"full": head = "The squad is full"; says = ["Four can play together."]
		"scan": head = "Scan the code of your friend" if host else "Scan the code of the host"; says = ["Point the camera at their screen. Hold still for a moment."] if host else ["The host taps Host, then a code shows on their screen.", "Point your camera at it and hold still for a moment."]
		"nocam": head = "No camera"; says = [{"denied": "The camera was not allowed.", "busy": "The camera is used by something else."}.get(q[2], "There is none here.") + " Use text instead: the host sends you a code, you send one back."]
		"code":
			head = "Next friend" if host and Link.open else "Your code" if host else "Now show this code to the host"
			if host: says = ["1  Your friend opens Play together, taps Join and scans this code.", "2  Your friend then sends you a code as text. Paste it here." if no_cam else "2  Then your friend's screen shows a code. You scan that one."]
			else: says = ["The host taps Then scan theirs. Stay on this page, it goes on by itself."] + (["Nothing happening? The Wi-Fi may be keeping your phones apart. Use the same Wi-Fi, no guest network and no VPN."] if q[3] > 45 else [])
			if q[4]: bad = bad if bad else "This code is getting old. Take a new one." if host else "This code is getting old. Start again with a new one of the host."
		_: head = "It did not work" if bad else "One moment"
	Kit.head(h, r + Vector2(18, y), head); y += 24; var foot := tall - 74
	for t in says: h.para(r + Vector2(20, y), t, 15, 452, Kit.BONE, HORIZONTAL_ALIGNMENT_LEFT, 2); y += 19 * lines_of(h, t, 15, 452) + 3
	if bad: h.para(r + Vector2(20, y + 3), bad, 15, 452, Kit.DOWN, HORIZONTAL_ALIGNMENT_LEFT, 3)
	var x := r.x + 18; var row := r.y + foot; var both := 456.0      # one main thing to do, and at most two others
	match view:
		"code" when host and not no_cam: Kit.big(h, Vector2(x, row), 230, "scan", "Then scan theirs", ask.bind("scan")); small(h, x + 240, row, 104, "text", "As text"); small(h, x + 352, row, 104, "fresh", "New code")
		"code" when host: Kit.big(h, Vector2(x, row), 230, "text", "Use text", ask.bind("text")); small(h, x + 240, row, 104, "scan", "Try camera"); small(h, x + 352, row, 104, "fresh", "New code")
		"code": small(h, x, row, both / 2 - 4, "text", "Send it as text"); small(h, x + both / 2 + 4, row, both / 2 - 4, "again", "Start again")
		"scan" when host: small(h, x, row, both / 2 - 4, "back", "Show my code"); small(h, x + both / 2 + 4, row, both / 2 - 4, "text", "Use text")
		"scan": small(h, x, row, both, "text", "Use text instead")
		"nocam": Kit.big(h, Vector2(x, row), 270, "text", "Paste their code", ask.bind("text")); small(h, x + 280, row, 176, "again", "Try the camera")
		"blocked": Kit.big(h, Vector2(x, row), 230, "fresh", "Try again", ask.bind("fresh"))
		"load" when bad: small(h, x, row, both, "reload", "Try again", Link.again)
		"", "up", "full": if bad: small(h, x, row, both, "restart", "Start again", pick.bind(side))
static func small(h, x: float, y: float, w: float, name: String, s: String, f := Callable()) -> void: Kit.act(h, Rect2(x, y + 1, w, 46), "m_" + name, s, f if f.is_valid() else ask.bind(name), "steel", 16)
static func lines_of(h, s: String, z: int, w: float) -> int: return maxi(1, roundi(h.semi.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w, z).y / h.semi.get_height(z)))
## who is there, one cell each
static func places(h, p: Vector2) -> void:
	for i in Link.MOST:
		var r := Rect2(p + Vector2(i * 116, 0), Vector2(112, 58)); var me := i == Link.slot; var there: bool = me or Link.who.has(i) or Link.open.has(i); Kit.well(h, r); var m := r.position.x + 56
		if there: Kit.frame(h, r, Kit.RIFT, 1.6)
		h.label(h, Vector2(m, r.position.y + 25), "You" if me else "Player %d" % (i + 1) if there else "Free", 17 if there else 15, Kit.BONE if there else Kit.DIM, 1)
		var ms := Link.ping(i); if there: h.label(h, Vector2(m, r.position.y + 45), str(Link.who.get(i, "")) if ms < 0 else "%s, %d ms" % [Link.who.get(i, ""), roundi(ms)], 13, Kit.SOFT, 1, false, h.semi)
