class_name King extends Boss
## The Rat King in three acts, each a third of his health. Between two acts nothing hurts him while the floor or the crown breaks.
## 0 the throne: he sits, and a sworn guard takes most of what hits him. Beat all of them and the throne is open for a while.
## 1 the floor: he walks and the ground breaks along his staff. Holes burn whoever stands in them, rats too.
## 2 alone: no more rats. Three lunges and a ring, then he is worn out. A lunge into a wall wears him out at once.
## The rings and the pillars of Rift light belong to all of them. Everything random uses the dice of the game, never Team.looks: players together count on it.
const ACTS := 3
const GUARDED := 0.5       # what gets through while a guard stands
const OPEN := 1.35         # throne without guards
const SPENT := 1.6
const BARE := 6.0          # how long the throne stays open
const TURN := 1.8          # seconds between two acts
const FALL := 150.0        # so far the floor gives way around the throne
const HOLE := 44.0
const LIFE := 8.0          # until a hole closes
const LANE := 285.0
const RUSH := 620.0
const RED := Color(1, 0.23, 0.12)
const PALE := Color("ffe3d6")
const RIFT := Color("7ff5e6")
const GOLD := Color("ffcf5a")
const TELL := [["The Rat King", "He sits. His sworn guards take the hits for him."], ["The floor breaks", "Stay off the holes. Rats fall in too."], ["He is alone", "Dodge three lunges, then hit him."]]
var rings: Array[Dictionary] = []
var pillars: Array[Dictionary] = []
var cracks: Array[Dictionary] = []     # p, t until it breaks, life, bite
var sworn: Array[Actor] = []
var again := 0.0
var act := 0
var bare := 0.0
var seat := Vector2.INF
var count := 0             # lunges in a row
func start(k: float) -> Boss:
	setup("king", 3900.0 * k, 20.0, 34.0); art_face = -1.0; state = "walk"; chain = false; ball_spr = null; tall = 56.0
	title = "The Rat King"; hint = "Beat his sworn guards. Then the throne is open."; phase_t = 5.5; summon = 2.5; return self
func animate(dt: float) -> void:
	super.animate(dt)
	if act == 2 and flash <= 0: body.modulate = body.modulate * Color(1.3, 0.78, 0.72)
	elif shut: body.modulate = body.modulate * Color(0.75, 1.15, 1.2)
func guarded() -> bool: return act == 0 and not sworn.is_empty()
func low() -> float: return max_hp * (ACTS - 1 - act) / ACTS      # health at which the next act begins
func tick(g, dt: float) -> void:
	t += dt; phase_t -= dt; stun = maxf(0, stun - dt); vel = Vector2.ZERO
	if seat == Vector2.INF: seat = Story.clear_spot(g, Maps.LIST[g.here].centre + (Vector2(60, -190) if g.here == 3 else Vector2(230, 0))); position = seat; g.puff(seat, 8)      # in sight of the cats, not on top of them
	hazards(g, dt)
	if g.state != "play" or dead: return
	if state == "shift":
		if phase_t <= 0: enter(g)
		return
	if act < ACTS - 1 and hp <= low() + 1: shift(g); return
	if act == 0: oath(g, dt)
	var tg: Actor = g.near_cat(position); target = tg
	if tg == null or stun > 0: return
	if state != "lunge": summon -= dt
	if act == 1 and summon <= 0: summon = 12.0; g.call_help(4)
	var d := tg.position - position
	match state:
		"walk":
			if absf(d.x) > 8: face = signf(d.x)
			if act > 0 and d.length() > (90 if act == 1 else 150): vel = g.steer(self, tg.position) * speed * (1.5 if act == 1 else 2.6)
			if act == 0 and summon <= 0 and sworn.is_empty() and bare <= 0: state = "wind_call"; phase_t = 0.9; g.play("horn", -4)
			elif phase_t <= 0: choose(g, d)
		"wind_call":
			if phase_t <= 0: call_guard(g); rest(1.6)
		"wind_ring":
			if phase_t <= 0:
				ring(g); if wise: again = 0.7
				if act == 2: tire(g, 2.8)
				else: rest(2.4 if act == 0 else 2.0)
		"wind_light":
			if phase_t <= 0: light(g); rest(2.3 if act == 0 else 1.9)
		"wind_crack":
			if phase_t <= 0: crack(g); rest(2.0)
		"wind_lunge":
			if phase_t <= 0: state = "lunge"; phase_t = LANE / RUSH; hit = {}; count += 1; g.play("dash")
		"lunge":
			var way := (to - from).normalized(); vel = way * RUSH; if g.dist(tg.position, position) > 400: vel /= 3.2      # main.gd hurries a boss who is far away
			g.ball_hits(self, position, 32, 23)
			if g.state != "play": return
			if g.solid(position + way * 40, 4): vel = Vector2.ZERO; g.shake(8); g.play("clang"); g.puff(position + way * 34, 8); tire(g, 3.4)
			elif phase_t <= 0: rest(0.35)
		"spent":
			if phase_t <= 0: count = 0; rest(0.5)
func choose(g, d: Vector2) -> void:
	pattern += 1; phase_t = 0.8; g.play("swing", -4)
	match act:
		0: state = "wind_ring" if pattern % 2 else "wind_light"
		1: state = ["wind_light", "wind_crack", "wind_ring", "wind_crack"][pattern % 4]
		_:
			if count >= 3: state = "wind_ring"
			elif d.length() > 340: pattern -= 1; phase_t = 0.2
			else: state = "wind_lunge"; phase_t = 0.75 if count == 0 else 0.6; from = position; to = position + d.normalized() * LANE
func tire(g, s: float) -> void: state = "spent"; phase_t = s; g.say(position + Vector2(0, -126), "Worn out", RIFT, 18)
func ring(g) -> void: rings.append({"p": position, "r": 30.0, "hit": []}); g.shake(6); g.play("boom", -4)
# ---------------------------------------------------------------- the throne
## they stand in front of him: whoever is behind him cannot be seen
func call_guard(g) -> void:
	var n := 3 if Story.now or g.cats.size() > 2 else 2      # an endless wave brings enough of its own
	for i in n:
		if g.rats.size() >= g.CAP: break
		var p := seat + Vector2.from_angle(lerpf(0.88, 0.12, i / float(n - 1)) * PI) * Vector2(104, 64); var q := seat + Vector2((i - (n - 1) / 2.0) * 58, 48)
		if g.solid(p, 12): p = q if not g.solid(q, 12) else seat + Vector2(0, 30)
		var r: Actor = g.spawn("shield" if i else "trooper", p); r.traits = []; sworn.append(r); g.total += 1; g.puff(r.position, 5)
	g.say(position + Vector2(0, -126), "Guards, to me", GOLD, 17)
func oath(g, dt: float) -> void:
	bare = maxf(0, bare - dt); if sworn.is_empty(): return
	sworn = sworn.filter(func(r): return is_instance_valid(r) and not r.dead)
	if sworn.is_empty(): bare = BARE; summon = BARE; g.play("snap"); g.say(position + Vector2(0, -126), "The throne is open", RIFT, 18)
# ---------------------------------------------------------------- between two acts
func shift(g) -> void:
	state = "shift"; phase_t = TURN; shut = true; hp = maxf(hp, low()); stun = 0; again = 0; pillars.clear(); rings.clear(); sworn.clear(); bare = 0; from = position
	for c in cracks: c.life = minf(c.life, 1.0) if c.t <= 0 else 0.0
	for r in g.rats: if r != self: r.stun = maxf(r.stun, TURN)      # everybody looks at him, a breath for the squad
	g.opened(); g.shake(9); g.play("warn", -2); g.hud.banner(TELL[act + 1][0], TELL[act + 1][1])
func enter(g) -> void:
	act += 1; shut = false; pattern = 0; count = 0; hint = TELL[act][1]; g.play("snap")
	if act == 1:
		speed = 34.0; summon = 7.0; g.slam(position, FALL, 24, self); rest(1.2)
		if g.state != "play": return
		for i in 5: hole(position + Vector2.from_angle(i * TAU / 5) * Vector2(105, 74), 0.01)
	else:
		g.shake(12); g.queue.clear()
		for r in g.rats.duplicate(): if r != self and not r.dead: g.kill(r, null, false)
		rest(1.4)
func hole(p: Vector2, wait: float) -> void: cracks.append({"p": p, "t": wait, "life": LIFE, "bite": 0.0})
## one line of breaking ground from him through every cat
func crack(g) -> void:
	g.shake(4); g.play("strike", -6)
	for c in g.cats:
		if c.down: continue
		var d: Vector2 = c.position - position; var far := maxf(d.length(), 60.0); var way := d / maxf(d.length(), 1.0)
		for i in 4: var p: Vector2 = position + way * (far + (i - 2) * 78.0); if p.distance_to(position) > 40 and not g.in_wall(p): hole(p, 0.95 + 0.16 * i)
	while cracks.size() > 8 + 3 * g.cats.size(): cracks.pop_front()
func light(g) -> void:
	for c in g.cats + g.decoys:
		if c.down: continue
		pillars.append({"p": c.position, "t": 1.0}); for i in 2: pillars.append({"p": c.position + Vector2.from_angle(randf() * TAU) * randf_range(70, 130) * Vector2(1, 0.7), "t": 1.15 + 0.15 * i})
func hazards(g, dt: float) -> void:
	if again > 0: again -= dt; if again <= 0: ring(g)
	for r in rings.duplicate():
		r.r += 175 * dt
		for c in g.cats: if not c.down and c not in r.hit and absf(g.dist(c.position, r.p) - r.r) < 13: r.hit.append(c); g.hurt_cat(c, 17, (c.position - r.p).normalized())
		if r.r > 420: rings.erase(r)
		if g.state != "play": return
	for p in pillars.duplicate():
		p.t -= dt
		if p.t <= 0: pillars.erase(p); g.slam(p.p, 46, 20, self)
		if g.state != "play": return
	for q in cracks.duplicate():
		if q.t > 0:
			q.t -= dt; if q.t > 0: continue
			g.play("boom", -9); g.puff(q.p, 5, "smoke", 80)
		q.life -= dt; q.bite -= dt
		if q.life <= 0: cracks.erase(q); continue
		if q.bite > 0: continue
		for c in g.cats: if not c.down and g.dist(c.position, q.p) < HOLE: q.bite = 0.6; g.hurt_cat(c, 10)
		if g.state != "play": return
		for r in g.rats.duplicate(): if r != self and not r.dead and not Recruits.flies(r) and g.dist(r.position, q.p) < HOLE - 8: q.bite = 0.6; g.hurt_rat(r, 90, null)
func on_hurt(_g, dmg: float, _trap: bool) -> float:
	if shut: return 0.0
	dmg *= GUARDED if guarded() else OPEN if bare > 0 else SPENT if state == "spent" else 1.0
	return dmg if act == ACTS - 1 else minf(dmg, maxf(0, hp - low()) * 0.5 + 1)      # no act is skipped, however hard the hit
func danger(g, p: Vector2) -> Vector2:
	if state == "shift" and act == 0 and g.dist(p, from) < FALL + 20: return away(p, from)
	if state in ["wind_lunge", "lunge"]:
		var q := Geometry2D.get_closest_point_to_segment(p, from, from + (to - from) * 1.1); if g.dist(p, q) < 58: return (p - q).normalized() if p.distance_to(q) > 1 else (to - from).normalized().orthogonal()
	for q in pillars: if g.dist(p, q.p) < 62: return away(p, q.p)
	for q in cracks: if g.dist(p, q.p) < HOLE + 14: return away(p, q.p)
	return Vector2.ZERO
static func away(p: Vector2, q: Vector2) -> Vector2: return (p - q).normalized() if p.distance_to(q) > 1 else Vector2.RIGHT
func note() -> String:
	if state == "shift": return "Get away from him" if act == 0 else "The crown breaks"
	if act == 0: return "The throne is open" if bare > 0 else "Beat his guards: %d left" % sworn.size() if sworn else ""
	return "Stay off the holes" if act == 1 else "Now, he is worn out" if state == "spent" else "Dodge the lunges"
# ---------------------------------------------------------------- drawing
func draw_ground(g, c: CanvasItem) -> void:
	var pulse: float = 0.28 + 0.12 * sin(g.run_time * 18)
	if act == 0 and seat != Vector2.INF: throne(g, c)
	for q in cracks:
		if q.t > 0:
			var k := clampf(1 - q.t, 0, 1); g.oval(c, q.p, HOLE, Color(RED, pulse * 0.7)); g.oval(c, q.p, HOLE * k, Color(RED, 0.25)); g.oval(c, q.p, HOLE, PALE, 2)
			for i in 5: var a: float = i * 1.26 + q.p.x; var e := Vector2(cos(a), sin(a) * 0.7); c.draw_polyline(PackedVector2Array([q.p, q.p + e.rotated(0.25) * HOLE * 0.5 * k, q.p + e * HOLE * k]), Color("140d0b"), 3)
		else:
			var k := minf(1, q.life); g.oval(c, q.p, HOLE * k, Color("0a0b10")); g.oval(c, q.p, HOLE * 0.66 * k, Color(RIFT, 0.16 + 0.1 * sin(g.run_time * 5 + q.p.x))); g.oval(c, q.p, HOLE * k, Color("6b4a34"), 5); g.oval(c, q.p, HOLE * k, Color(RED, 0.8), 1.8)
	if state == "shift":
		var k := clampf(1 - phase_t / TURN, 0, 1)
		if act == 0: g.oval(c, from, FALL, Color(RED, pulse)); g.oval(c, from, FALL * k, Color(RED, 0.28)); g.oval(c, from, FALL, PALE, 3)
		else: for i in 2: var w := fmod(k * 1.5 + i * 0.5, 1.0); g.oval(c, position, 40 + 60 * w, Color(GOLD, 0.8 * (1 - w)), 5)      # nothing hits here, so nothing is red
	if state == "wind_ring": g.oval(c, position, 60, Color(RED, pulse)); g.oval(c, position, 60 * (1 - clampf(phase_t / 0.8, 0, 1)), Color(RED, 0.28)); g.oval(c, position, 60, PALE, 2.5)
	if state == "wind_light": g.oval(c, position, 60, Color(RED, pulse)); g.oval(c, position, 60, PALE, 2.5)      # turquoise only ever means: hit him now
	if state == "wind_crack": g.oval(c, position, 52, Color("140d0b"), 6); g.oval(c, position, 52, RED, 2.5)
	if state == "spent" or bare > 0: g.oval(c, position, 54, Color(RIFT, 0.25)); g.oval(c, position, 54, RIFT, 3)
	if state in ["wind_lunge", "lunge"]:
		var d := (to - from).normalized(); var n := d.orthogonal() * 30; var e := from + d * (LANE + 30); var k := 1.0 if state == "lunge" else clampf(1 - phase_t / 0.7, 0.02, 1); var m := from.lerp(e, k)
		c.draw_colored_polygon(PackedVector2Array([from + n, e + n, e - n, from - n]), Color(RED, pulse)); c.draw_colored_polygon(PackedVector2Array([from + n, m + n, m - n, from - n]), Color(RED, 0.28)); c.draw_polyline(PackedVector2Array([from + n, e + n, e - n, from - n, from + n]), PALE, 2.5, true)
	for r in sworn: if is_instance_valid(r) and not r.dead: g.oval(c, r.position, 22, Color(GOLD, 0.3)); g.oval(c, r.position, 22, GOLD, 2.5)
	for r in rings: g.oval(c, r.p, r.r, Color(RED, 0.35), 18); g.oval(c, r.p, r.r, PALE, 3)
	for p in pillars: g.oval(c, p.p, 50, Color(RED, pulse)); g.oval(c, p.p, 50, PALE, 2); g.oval(c, p.p, 50 * clampf(1 - p.t, 0, 1), Color(RED, 0.4))
## two steps and a high back made of rails, wide enough to be seen on both sides of him; it is gone when the floor breaks
func throne(g, c: CanvasItem) -> void:
	for q in [[74.0, "1b1716", 10.0], [72.0, "4a3b33", 6.0], [56.0, "2a2220", 2.0], [54.0, "65503f", -2.0]]: g.oval(c, seat + Vector2(0, q[2]), q[0], Color(q[1]))
	var o := seat + Vector2(0, -6)
	for x in [-62, -42, 0, 42, 62]: var h := 132.0 - absf(x) * 0.45; var e := o + Vector2(x * 1.45, -h); c.draw_line(o + Vector2(x, 0), e, Color("14100f"), 15); c.draw_line(o + Vector2(x, 0), e, Color("7d6047"), 8); c.draw_circle(e, 8, Color("14100f")); c.draw_circle(e, 5.5, GOLD if bare <= 0 else RIFT)
	c.draw_line(o + Vector2(-80, -62), o + Vector2(80, -62), Color("14100f"), 15); c.draw_line(o + Vector2(-80, -62), o + Vector2(80, -62), Color("8f7052"), 8)
func draw_top(g, c: CanvasItem) -> void:
	for p in pillars: if p.t < 0.18: c.draw_line(p.p, p.p + Vector2(0, -260), Color(0.7, 1, 0.95, 0.8), 14)
	for r in sworn: if is_instance_valid(r) and not r.dead: c.draw_line(position + Vector2(0, -78), r.position + Vector2(0, -16), Color(GOLD, 0.35), 5, true); c.draw_line(position + Vector2(0, -78), r.position + Vector2(0, -16), Color(1, 0.95, 0.75, 0.9), 1.6, true)
	if act == 2 or state == "shift" and act == 1:      # what is left of the crown circles around him
		for i in 5: var a: float = g.run_time * 2.2 + i * TAU / 5; var p := position + Vector2(cos(a) * 58, -116 + sin(a) * 12); for w in [[1.7, Color("14100f")], [1.0, GOLD]]: c.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, 4) * w[0], p + Vector2(0, -8) * w[0], p + Vector2(5, 4) * w[0]]), w[1])
func aim_point(_g) -> Vector2: return position + Vector2(0, -50)
func on_boom(_g, _p: Vector2, _r: float, _dmg: float) -> void: pass
func on_pellet(_g, _b: Dictionary) -> bool: return false
