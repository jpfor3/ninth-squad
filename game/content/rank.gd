class_name Rank
## Watch ranks of the endless mode: every rank keeps the rules of the ranks below and adds one. Clearing wave 10 on the highest open rank opens the next.
const LIST := [
	["Recruit", "The street as you know it."],
	["Guard", "One more elite in every wave from wave 3."],
	["Scout", "All rats have 10% more health."],
	["Sergeant", "Bosses use their second-visit moves at once."],
	["Lieutenant", "All rats run 8% faster."],
	["Captain", "You heal less between waves: 25%, not 40%."],
	["Major", "Every elite has two abilities."],
	["Colonel", "Rats hit 15% harder."],
	["Marshal", "Bosses have 25% more health."],
	["Ninth Life", "Two Instincts to choose from, not three."]]
const WAVE := 10           # to clear for the next rank
const MORE := 0.1          # scrap and experience for each rank
static func on(g, n: int) -> bool: return g.rank >= n
static func pay(g) -> float: return 1 + MORE * (g.rank - 1)
static func top() -> int: return clampi(Save.d.rank, 1, LIST.size())
static func now() -> int: return clampi(Save.d.at, 1, top())
static func choose(g, n: int) -> void: if n >= 1 and n <= top(): Save.d.at = n; g.save()
## called when an endless wave is cleared
static func climb(g) -> void:
	if g.mode != "" or g.heat < Heat.FREE or g.wave != WAVE or g.rank < top() or top() >= LIST.size(): return
	Save.d.rank = g.rank + 1; var n: int = 100 * g.rank; Save.gain({"scrap": n}); g.prize = "Rank %d is open, %d scrap" % [Save.d.rank, n]
static func reward(n: int) -> String: return "%d%% more scrap and experience" % roundi(MORE * 100 * (n - 1)) if n > 1 else "No extra reward"
## the badge: a plate with the number
static func badge(h, p: Vector2, n: int, k := 1.0, col := Kit.AMB) -> void:
	for q in [[17.0, Kit.INK], [15.0, col], [12.5, Color("1c2629")]]:
		var a := PackedVector2Array(); for i in 6: a.append(p + Vector2.from_angle(TAU * i / 6.0 + PI / 6) * q[0] * k)
		h.draw_colored_polygon(a, q[1])
	h.label(h, p + Vector2(0, 6 * k), str(n), int(17 * k), col, 1, false, h.stencil)
## rank row in the endless tab
static func row(h, x: Vector2) -> void:
	var n := now(); var g = h.g; badge(h, x + Vector2(16, 24), n, 0.95); h.label(h, x + Vector2(38, 17), "Watch rank", 13, Kit.AMB); h.label(h, x + Vector2(38, 38), LIST[n - 1][0], 18)
	for i in 2:
		var to := n + (1 if i else -1); var on: bool = to >= 1 and to <= top(); var r := Rect2(x + Vector2(150 + i * 43, 5), Vector2(38, 34)); Kit.act(h, r, "rank%d" % i, "", choose.bind(g, to), "steel", 15, on, 2); var c := r.get_center(); var s := 5.0 if i else -5.0
		if on or i == 0 or top() == LIST.size(): h.draw_polyline(PackedVector2Array([c + Vector2(-s, -8), c + Vector2(s, 0), c + Vector2(-s, 8)]), Kit.BONE if on else Color("4b585d"), 2.8, true)
		else: Kit.lock(h, c)
		if on and i: Kit.dot(h, Vector2(r.end.x - 5, r.position.y + 5))
	h.para(x + Vector2(0, 60), LIST[n - 1][1], 14, 232, Kit.SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
static func text() -> String:
	var n := now(); var s := "Rules of lower ranks stay. %s. " % reward(n) if n > 1 else "Levels and armour count, and after every boss you may go home with your finds. "
	return s + ("Calm opens no new rank." if Heat.now() < Heat.FREE and n == top() and n < LIST.size() else "Clear wave %d to open rank %d." % [WAVE, n + 1] if n == top() and n < LIST.size() else "Rank %d is open too." % top() if n < top() else "This is the highest rank.")
