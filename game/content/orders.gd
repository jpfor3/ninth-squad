class_name Orders
## What the player tells the bot partner in a fight (follow, hold here, attack, use your ultimate), and the habits every cat has as a partner.
## Only cats beside the leader listen. "Follow" with the habit "Balanced" is the plain bot in main.gd think(), nothing here runs for it.
const LIST := ["follow", "hold", "attack"]
const NAME := {"follow": "Follow me", "hold": "Hold here", "attack": "Attack"}
const HOLD := 46.0          # the circle it stays in
const ROAM := 330.0         # how far an attacker may leave you
const BOX := Rect2(12, 58, 136, 54)       # the panel of the partner with the order below it, also for a thumb
const TAB := Rect2(46, 90, 98, 20)
const CALL := Rect2(152, 63, 40, 40)      # its ultimate
const CAREFUL := 0
const BALANCED := 1
const BOLD := 2
## name, text, distance to rats, how far from you, rats around it before it dashes
const HABITS := [["Careful", "Keeps its distance, steps out of warnings and stays behind you when badly hurt.", 1.3, 85.0, 3], ["Balanced", "Stays close to you and steps back from rats.", 1.0, 105.0, 4], ["Bold", "Fights at close range and goes after rats further from you.", 0.8, 160.0, 5]]
const ULTS := [["By itself", "Uses its ultimate as soon as ten rats are close."], ["Waits for you", "Keeps it until you call for it in the fight."]]
const LINES := {
	"rook": {"follow": ["With you.", "Right behind you.", "Lead on, then."], "hold": ["This spot. Fine.", "Nobody gets past.", "I have held worse."], "attack": ["Going in.", "The big ones first.", "Watch my back."]},
	"boulder": {"follow": ["Coming. Slowly.", "Behind you.", "I will walk with you."], "hold": ["Eleven days, if I have to.", "I know how this goes.", "This is a wall now."], "attack": ["I will ask them nicely.", "Once, then.", "They should move."]},
	"sonjimon": {"follow": ["Sure. Where to?", "Mm, coming.", "I was getting up anyway."], "hold": ["Nice spot.", "I can stay here.", "Good. I was going to sit."], "attack": ["If it has to be.", "They can leave first.", "Fine. Then a nap."]},
	"ash": {"follow": ["Following. Noted.", "On your left.", "Step for step."], "hold": ["Position noted.", "I will count who tries.", "Counting from here."], "attack": ["Strong ones first. Noted.", "I counted them already.", "This goes in the log."]},
	"sable": {"follow": ["Staying close.", "I have the bandages.", "Walk. I will watch you."], "hold": ["They can come to me.", "This is the ward now.", "I will wait here."], "attack": ["The worst cases first.", "This will be quick.", "First, do some harm."]},
	"flint": {"follow": ["Tools packed.", "Right, moving.", "After you."], "hold": ["It will hold.", "Bolted down.", "Good ground for traps."], "attack": ["I will take them apart.", "Loose parts first.", "I brought the wrench."]},
	"vesper": {"follow": ["Behind you.", "Lead on.", "I will see them first."], "hold": ["Good line of sight.", "I can wait.", "Nobody crosses this."], "attack": ["I have a list.", "The officers first.", "I know which ones."]}}
static var now := "follow"
static var spot := Vector2.INF
static var line := {}         # what the partner says: who, s, t
static var wait := 0.0        # until it answers, so that two quick taps get one answer
static var quiet := 0.0       # until it may speak again
static var last := {}         # the line it used before
static var goals := {}        # cat -> {r, t, f}: whom an attacker is after, and the way there
static var home := {}         # the way to the spot to hold: p, map, f
static var hint_t := 0.0
static var always := ""       # bots: --order=attack, --habit=bold, --ult=call
static var habit := -1
static var asks := -1
static var fix := "h"
static func arg(a: String) -> void:
	if a.begins_with("--order="): always = a.substr(8)
	if a.begins_with("--habit="): habit = ["careful", "balanced", "bold"].find(a.substr(8))
	if a == "--ult=call": asks = 1
	if a.begins_with("--fix="): fix = a.substr(6)
static func reset() -> void:
	now = always if always in LIST else "follow"; spot = Vector2.INF; line = {}; wait = 0; goals.clear(); home = {}
## in the endless mode an order lasts for one wave
static func wave(_g) -> void: if Story.now.is_empty(): reset()
# ---------------------------------------------------------------- giving orders
static func mates(g) -> Array: return g.cats.filter(func(c): return c != g.me)
static func heard(g) -> bool: return g.state == "play" and not g.paused and g.me != null and g.cats.size() > 1 and not Drill.on()
static func set_order(g, o: String) -> void:
	now = o; goals.clear(); home = {}; spot = g.me.position if o == "hold" else Vector2.INF; wait = 0.5; line = {}
## one tap: follow, hold, attack, and round again
static func next(g) -> void:
	if not heard(g): return
	set_order(g, LIST[(LIST.find(now) + 1) % 3]); if "order" not in Save.d.taught: Save.d.taught.append("order"); g.save()
static func ready(g) -> Actor:      # who could use an ultimate now
	for c in mates(g): if c.ult >= 1 and not c.down: return c
	return null
static func call_ult(g) -> void:
	if not heard(g): return
	var c := ready(g); if c: g.ultimate(c)
static func speak(g) -> void:
	if quiet > 0 or g.sim: return
	for c in mates(g):
		if c.down: continue
		var a: Array = LINES[c.kind][now].filter(func(q): return q != last.get(c.kind, "")); var s: String = a[Feel.dice.randi_range(0, a.size() - 1)]
		last[c.kind] = s; line = {"who": c, "s": s, "t": 2.2}; quiet = 4.0; return
static func step(g, dt: float) -> void:
	quiet -= dt; for k in goals: goals[k].t -= dt
	if wait > 0: wait -= dt; if wait <= 0: speak(g)
	if line: line.t -= dt; if line.t <= 0 or not is_instance_valid(line.who) or line.who.down: line = {}
# ---------------------------------------------------------------- habits
static func of(h: String) -> Array: return Save.d.habit.get(h, [BALANCED, 0])
static func mode(c: Actor) -> int: return habit if habit >= 0 else int(of(c.kind)[0])
static func pick(g, h: String, i: int, v: int) -> void: var a: Array = of(h).duplicate(); a[i] = v; Save.d.habit[h] = a; g.play("reload"); g.save()
static func mate(g, c: Actor) -> bool: return c != g.cats[0]
static func special(g, c: Actor) -> bool: return mate(g, c) and (now != "follow" or mode(c) != BALANCED)
static func crowd(g, c: Actor) -> int: return HABITS[mode(c)][4] if mate(g, c) else 4
static func may(g, c: Actor) -> bool: return not mate(g, c) or (asks if asks >= 0 else int(of(c.kind)[1])) == 0
static func traps(g, c: Actor) -> float: return 3.0 if now == "hold" and mate(g, c) else 1.0      # who holds a spot digs in
# ---------------------------------------------------------------- how it walks
## instead of the last steps of think(): where a partner goes that has an order or a habit. l = what it aims at, r = the nearest rat
static func walk(g, c: Actor, lead: Actor, l: Vector2, r: Actor) -> Vector2:
	var out: Vector2 = g.danger(c.position); if out != Vector2.ZERO: return out * 3
	var m := mode(c); var h: Array = HABITS[m]; var go := Vector2.ZERO; var hurt := m == CAREFUL and c.hp < c.max_hp * 0.4
	out = sidestep(g, c); if out != Vector2.ZERO: return out * 3
	var keep: float = Arsenal.GUNS[c.gun].keep * h[2] * (1.3 if hurt else 1.0); var far: float = g.reach(c)
	if r and l != Vector2.ZERO and g.dist(r.position, c.position) < keep: var away := (c.position - r.position).normalized(); go += away * 1.4 + away.orthogonal() * 0.5
	if now == "hold": return stay(g, c, go)
	var to := goal(g, c, lead) if now == "attack" and not hurt else null
	if to:
		var d: float = g.dist(to.position, c.position)
		if d > far * 0.75 or not g.clear_shot(c.position, to.position): go += g.steer(c, to.position, goals[c].f)
	else:
		if l == Vector2.ZERO and r: go += g.hunt(c, r.position)
		elif m == BOLD and r and g.dist(r.position, c.position) > far * 0.7: go += (r.position - c.position).normalized() * 0.7
	var gap: float = g.dist(lead.position, c.position); var most: float = 60.0 if hurt else ROAM if to else h[3]
	if gap > most: go += g.steer(c, lead.position, g.mate_field) * (1.0 if r == null or gap > most * 2 else 0.6 if not to else 1.6)
	return go
static func stay(g, c: Actor, go: Vector2) -> Vector2:
	if spot == Vector2.INF: spot = g.cats[0].position
	var d: float = c.position.distance_to(spot)
	if d > 70:
		if home.is_empty() or home.map != g.here: home = {"map": g.here, "f": g.fill(PackedInt32Array(), [spot])}
		return g.steer(c, spot, home.f)
	var back := (spot - c.position).normalized()
	if go == Vector2.ZERO: return back if d > 14 else go
	return go + back * maxf(0, (d - 26) / 10.0)
static func prime(r: Actor) -> bool: return r.elite or r.kind in ["sniper", "medic"] or r is Boss
## the rat an attacker goes for: strong ones near you first, then the nearest
static func goal(g, c: Actor, lead: Actor) -> Actor:
	var q: Dictionary = goals.get(c, {})
	if q and q.t > 0 and is_instance_valid(q.r) and not q.r.dead: return q.r
	var best: Actor = null; var low := 1e9
	for r in g.rats:
		if r.position.x < 10 or r.position.x > g.MAP.x - 10 or g.dist(r.position, lead.position) > ROAM + g.reach(c) * 0.5: continue
		var v: float = g.dist(r.position, c.position) - (260.0 if prime(r) else 0.0)
		if v < low: low = v; best = r
	goals.erase(c); if best: goals[c] = {"r": best, "t": 0.4, "f": g.fill(PackedInt32Array(), [best.position])}
	return best
## what an attacker shoots at first, zero for the usual choice. A rat at its throat still comes first.
static func prey(g, c: Actor) -> Vector2:
	if now != "attack" or not mate(g, c): return Vector2.ZERO
	var far: float = g.reach(c); var best: Actor = null; var bd := far
	for r in g.rats:
		var d: float = g.dist(r.position, c.position); if d < 55 and not r is Boss: return Vector2.ZERO
		if d < bd and prime(r) and g.clear_shot(c.position, r.position): bd = d; best = r
	return Vector2.ZERO if best == null else g.boss.aim_point(g) if best is Boss else best.position + Vector2(0, -12)
## the way out of what rats have put on the ground: acid, fuses, charges and shells; zero if the place is safe
static func peril(g, p: Vector2) -> Vector2:
	for q in RatPack.globs: if g.dist(p, q.p) < 46: return off(p, q.p)
	for q in RatPack.acid: if g.dist(p, q.p) < q.r + 6: return off(p, q.p)
	for q in Twist.shells: if g.dist(p, q.p) < Twist.SHELL + 8: return off(p, q.p)
	for r in g.rats:
		match r.state:
			"fuse": if g.dist(p, r.position) < RatPack.BLAST + 8: return off(p, r.position)
			"wind", "charge": if r.kind == "brute" and Feel.on_line(p, r.position, r.position + r.aim * RatPack.LANE, r.radius + 16): return beside(g, p, r.position, r.aim)
	return Vector2.ZERO
## the way out of the line of an aimed gun
static func shots(g, p: Vector2) -> Vector2:
	var up := p + Vector2(0, -16)
	for r in g.rats:
		match r.state:
			"lock": if Feel.on_line(up, RatPack.eye(r), RatPack.eye(r) + r.aim * r.revive, 20): return beside(g, up, RatPack.eye(r), r.aim)
			"aim", "burst": if r.kind == "trooper" and (r.t < 0.4 or r.state == "burst"): var m: Vector2 = r.position + Vector2(16 * r.face, -16); if Feel.on_line(up, m, m + r.aim * 320, 18): return beside(g, up, m, r.aim)
	for b in g.bullets:
		if b.k == "rat" and b.p.distance_to(up) < 110: var d: Vector2 = b.v.normalized(); if d.dot(up - b.p) > 0 and Feel.on_line(up, b.p, b.p + d * 110, 17): return beside(g, up, b.p, d)
	return Vector2.ZERO
## partners step out of warnings; the leader of a bot run does not, a player has to do that alone
static func sidestep(g, c: Actor) -> Vector2:
	if not mate(g, c): return Vector2.ZERO
	var out := peril(g, c.position) if "h" in fix or mode(c) == CAREFUL else Vector2.ZERO
	return out if out != Vector2.ZERO or not ("a" in fix or mode(c) == CAREFUL) else shots(g, c.position)
## what a partner leaves for later (more) or takes first (less), added to the distance: shields that face it, and rats at the thing to guard
static func later(g, c: Actor, r: Actor) -> float:
	if not mate(g, c): return 0.0
	var v := 0.0; var d: float = g.dist(r.position, c.position)
	if "s" in fix and r.kind == "shield" and r.stun <= 0 and d > 60 and Arsenal.base(c.gun) in ["shotgun", "pistols", "smg", "nailer"] and (c.position - r.position).normalized().dot(r.aim) > 0.3: v += 130
	if "g" in fix and Story.now and Story.now.kind in ["escort", "guard"] and is_instance_valid(Story.cart) and d > 60 and g.dist(r.position, Story.cart.position) < 70: v -= 90
	return v
static func off(p: Vector2, from: Vector2) -> Vector2: return (p - from).normalized() if p.distance_to(from) > 1 else Vector2.UP
static func beside(g, p: Vector2, a: Vector2, dir: Vector2) -> Vector2:      # to the nearer side of a line, unless a wall stands there
	var n := dir.orthogonal(); if n.dot(p - a) < 0: n = -n
	return n if not g.solid(p + Vector2(0, 16) + n * 26, 9) else -n
# ---------------------------------------------------------------- drawing
static func icon(h: CanvasItem, p: Vector2, o: String, col: Color, k := 1.0) -> void:
	match o:
		"follow": for i in 2: h.draw_polyline(PackedVector2Array([p + Vector2(-4 + i * 5, -4) * k, p + Vector2(i * 5, 0) * k, p + Vector2(-4 + i * 5, 4) * k]), col, 2.0 * k, true)
		"hold": h.draw_line(p + Vector2(-3, -5) * k, p + Vector2(-3, 5.5) * k, col, 2.0 * k, true); h.draw_colored_polygon(PackedVector2Array([p + Vector2(-2, -5) * k, p + Vector2(6, -2) * k, p + Vector2(-2, 1.4) * k]), col)
		"attack":
			h.draw_arc(p, 3.6 * k, 0, TAU, 20, col, 1.8 * k, true)
			for i in 4: var d := Vector2.from_angle(TAU * i / 4); h.draw_line(p + d * 3.0 * k, p + d * 6.4 * k, col, 1.8 * k, true)
static func draw_ground(g, c: CanvasItem) -> void:
	if g.state != "play" or now != "hold" or spot == Vector2.INF or g.cats.size() < 2: return
	g.oval(c, spot, HOLD, Color(Kit.RIFT, 0.08)); for i in 8: g.oval(c, spot, HOLD, Color(Kit.RIFT, 0.75), 2.2, TAU * i / 8, TAU * (i + 0.6) / 8)
	icon(c, spot + Vector2(1, 0), "hold", Color(Kit.INK, 0.6), 2.3); icon(c, spot, "hold", Kit.RIFT, 1.9)
## the order on the partner's panel, the call for its ultimate and what it says
static func draw(h) -> void:
	var g = h.g; if not heard(g): return
	var o: Actor = g.cats[1]; var col: Color = Kit.BONE if now == "follow" else Kit.RIFT
	var dn := 1.5 if h.pressed == "order" else 0.0; Kit.box(h, Rect2(TAB.position + Vector2(0, dn), TAB.size), Color("2b383c"), Color("1c2528"), Kit.LINE if now == "follow" else Color(Kit.RIFT, 0.8), 1.3, 5); icon(h, Vector2(58, 100 + dn), now, col); h.label(h, Vector2(70, 105 + dn), NAME[now], 13, col); if not h.touch: h.label(h, Vector2(138, 105 + dn), "C", 13, Kit.AMB, 2)
	if h.touch or h.fades.get("p_squad", 0.0) < 0.5: h.hits.append([BOX, "order", next.bind(g)])      # a mouse that shoots at a rat behind the panel gives no orders
	var u := ready(g)
	if u:
		Kit.act(h, CALL, "call", "", call_ult.bind(g), "steel", 13, true, 4); Art.part(h, "collar_ninth", CALL.get_center(), 0.44, Color.WHITE, true); Kit.frame(h, CALL, Kit.AMB, 2.0)
		if not h.touch: h.label(h, CALL.position + Vector2(46, 25), "V", 13, Kit.SOFT)
	if line: say(h, g)
	elif "order" not in Save.d.taught and h.lesson() == "" and not o.down and g.intro_t <= 0 and h.hint_box == Rect2() and g.rats_in(g.me.position, 70) < 2: teach(h, g)
static func say(h, g) -> void:
	var s: String = line.s; var w := Kit.wide(h, s, 14) + 18; var a := clampf(line.t * 4, 0, 1); var p: Vector2 = h.view() * (line.who.position + Vector2(0, -88)); var seen: bool = h.full().grow(-10).has_point(p + Vector2(0, 20))
	var r := Rect2(Vector2(clampf(p.x - w / 2, 8, h.size.x - w - 8), p.y - 12) if seen else Vector2(16, 118), Vector2(w, 24))      # too far away to be seen: under its panel
	if r.position.y < 116 and r.position.x < 200 or r.position.y < 82: r.position = Vector2(16, 118) if r.position.x < 200 else Vector2(r.position.x, 82)
	h.draw_rect(r, Color(Kit.INK, 0.82 * a)); if seen and absf(p.y - 12 - r.position.y) < 1: h.draw_colored_polygon(PackedVector2Array([Vector2(p.x - 5, r.end.y), Vector2(p.x + 5, r.end.y), Vector2(p.x, r.end.y + 6)]), Color(Kit.INK, 0.82 * a))
	h.label(h, Vector2(r.get_center().x, r.position.y + 17), s, 14, Color(Kit.BONE, a), 1)
static func teach(h, g) -> void:      # until it was used once, or seen for ten seconds
	hint_t += h.get_process_delta_time(); if hint_t > 10: Save.d.taught.append("order"); hint_t = 0; g.save(); return
	var s: String = "Tap: %s follows you, holds a spot or attacks" % g.cats[1].kind.capitalize() if h.touch else "C: %s follows you, holds a spot or attacks" % g.cats[1].kind.capitalize()
	h.hint_box = Rect2(Vector2(16, 118), Vector2(Kit.wide(h, s, 15) + 26, 32)); Kit.box(h, h.hint_box, Color(Kit.INK, 0.94), Color(Kit.INK, 0.88), h.VIO, 2.0); h.label(h, Vector2(29, 139), s, 15)
# ---------------------------------------------------------------- the page in the squad tab
static func page(h, a: Vector2, tall: float, who: String) -> void:
	var g = h.g; Kit.plate(h, Rect2(a, Vector2(374, tall))); Kit.head(h, a + Vector2(16, 30), "Habits", "as your partner"); Kit.act(h, Rect2(a + Vector2(290, 9), Vector2(70, 30)), "close", "Close", Station.toggle.bind("habit"), "steel", 14, true, 6)
	var st := minf(56, (tall - 100) / 4.0); var y := a.y + 47; var q := of(who)
	for i in 3: row(h, Rect2(a.x + 14, y, 346, st - 6), HABITS[i], q[0] == i, "habit%d" % i, pick.bind(g, who, 0, i)); y += st
	h.label(h, Vector2(a.x + 16, y + 15), "Ultimate", 14, Kit.AMB); y += 22
	for i in 2: var r := Rect2(a.x + 14 + i * 176, y, 170, a.y + tall - 14 - y); tile(h, r, ULTS[i], q[1] == i, "habitult%d" % i, pick.bind(g, who, 1, i))
static func row(h, r: Rect2, t: Array, on: bool, n: String, f: Callable) -> void:
	var dn := Kit.act(h, r, n, "", f, "on" if on else "steel", 15, true, 2); h.label(h, r.position + Vector2(12, r.size.y / 2 + 5 + dn), t[0], 15)
	h.para(r.position + Vector2(84, r.size.y / 2 + (5 if Kit.wide(h, t[1], 13, h.semi) < 234 else -3) + dn), t[1], 13, 236, Kit.SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2); if on: Kit.tick(h, Vector2(r.end.x - 13, r.position.y + 13 + dn), 6, Kit.AMB)
static func tile(h, r: Rect2, t: Array, on: bool, n: String, f: Callable) -> void:
	var dn := Kit.act(h, r, n, "", f, "on" if on else "steel", 15, true, 2); h.label(h, r.position + Vector2(10, 18 + dn), t[0], 15); h.para(r.position + Vector2(10, 33 + dn), t[1], 13, 152, Kit.SOFT, HORIZONTAL_ALIGNMENT_LEFT, 3)
	if on: Kit.tick(h, Vector2(r.end.x - 13, r.position.y + 13 + dn), 6, Kit.AMB)
## the button on the portrait: the mark of a follower, amber once a habit was changed
static func button(h, r: Rect2, who: String, on_now: bool) -> void:
	var dn := Kit.act(h, r, "habit", "", Station.toggle.bind("habit"), "on" if on_now else "steel", 14, true, 4); icon(h, r.get_center() + Vector2(-1, dn), "follow", Kit.AMB if of(who) != [BALANCED, 0] else Kit.BONE, 1.6)
