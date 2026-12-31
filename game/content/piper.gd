class_name Piper extends Boss
## The Piper: his tunes lead the rats. They march down a lane, close a ring around you, or the notes run up the street.
## While he plays, every hit on him loosens the flute. When it falls, the tune breaks: the pack wakes up and he stands open.
const WIDE := 26.0         # half of the lane
const PACE := 370.0
const ROOM := 34.0         # between two rats in the lane
const RING := 135.0
const BAND := 13.0
const GAP := 1.35          # the opening in the ring, in radians
const NOTE := 40.0
const GOLD := Color("ffe07a")
var tune := ""             # march, ring or scale while he plays
var age := 0.0             # of the tune
var lane := 0.0            # how long the lane is
var mid := Vector2.ZERO    # of the ring
var round_hit := []
var open_at := 0.0         # where the ring is open
var notes: Array[Dictionary] = []      # {p, t, m}: strikes at 0
var band: Array[Actor] = []            # the rats that follow the tune
var slot := {}             # rat -> its place in the row
var row := 0
var bitten := {}           # rat -> cats it has run over
var grip := 1.0            # how tightly he holds the flute
var grip_max := 1.0
func start(k: float) -> Boss:
	setup("piper", 2150.0 * k, 50.0, 23.0); art_face = -1.0; state = "walk"; chain = false; ball_spr = null; tall = 48.0
	title = "The Piper"; hint = "Hit him while he plays, and the tune breaks."; phase_t = 1.8; grip_max = 300.0 * k; grip = grip_max; return self
func angry() -> bool: return hp < max_hp * 0.5
func animate(dt: float) -> void:
	super.animate(dt)
	if state == "play": Art.put(body, "piper_play"); body.position.y = -absf(sin(t * 6)) * 1.5
	elif state == "lost": Art.put(body, "piper_lost")
func tick(g, dt: float) -> void:
	t += dt; phase_t -= dt; stun = maxf(0, stun - dt); vel = Vector2.ZERO; run_notes(g, dt)
	if g.state != "play" or dead: return
	var tg: Actor = g.near_cat(position); target = tg
	if tg == null: return
	if stun > 0:
		if state == "play": lose(g)
		return
	var d := tg.position - position
	match state:
		"walk":
			if absf(d.x) > 8: face = signf(d.x)
			if d.length() > 180 or not g.clear_shot(position, tg.position): vel = g.steer(self, tg.position) * speed * (1.3 if angry() else 1.0)
			elif d.length() < 90 and not g.solid(position - d.normalized() * 30, 14): vel = -d.normalized() * speed
			if phase_t <= 0 and d.length() < 400: strike_up(g, tg)
		"play":
			age += dt
			match tune:
				"march": march(g)
				"ring": close(g)
				"scale": if notes.is_empty() and age > 0.3: rest_now()
		"lost":
			if phase_t <= 0: rest(1.1); g.say(position + Vector2(0, -118), "He finds his flute", GOLD)
# ---- tunes
func strike_up(g, tg: Actor) -> void:
	tune = ["march", "scale", "ring"][pattern % 3]; pattern += 1; state = "play"; age = 0; grip = grip_max; bitten.clear(); g.play("flute", -3)
	var dir := (tg.position - position).normalized(); if dir == Vector2.ZERO: dir = Vector2(face, 0)
	match tune:
		"march":
			gather(g, 8 if angry() else 6); from = position; to = dir; lane = 60.0
			while lane < 440 and not g.in_wall(from + dir * (lane + 24)): lane += 20
			if angry(): scale(g, tg, 1.3, 5)
		"scale": gather(g, 0); scale(g, tg, 0.85, 8 if angry() else 6)
		"ring": gather(g, 9 if angry() else 7); mid = tg.position; round_hit.clear(); open_at = (position - mid).angle() + PI + randf_range(-1.2, 1.2)
## calls the runners that are near; if there are few, more come out of the drains
func gather(g, n: int) -> void:
	band.clear(); if n < 1: return
	var l: Array = g.rats.filter(func(r): return r.kind == "runner" and not r.elite and r.stun <= 0 and r.position.distance_to(position) < 420)
	l.sort_custom(func(a, b): return a.position.distance_squared_to(position) < b.position.distance_squared_to(position))
	for r in l.slice(0, n): band.append(r)
	while band.size() < mini(n, 6) and g.rats.size() < g.CAP:
		var p := position + Vector2.from_angle(randf() * TAU) * Vector2(46, 32)
		if g.in_wall(p): p = position
		band.append(g.spawn("runner", p)); g.total += 1; g.puff(p, 2, "smoke", 30, 0.6)
	slot.clear(); row = band.size(); for i in row: slot[band[i]] = i
func scale(g, tg: Actor, wait: float, n: int) -> void:
	var dir := (tg.position - position).normalized(); var side := dir.orthogonal() * (1.0 if randf() < 0.5 else -1.0)
	var step := clampf((tg.position - position).length() / (n - 2.0), 44, 74)
	for i in n: var p := position + dir * step * (i + 1) + side * sin(i * 1.3) * 22; if not g.in_wall(p): notes.append({"p": p, "t": wait + 0.2 * i, "m": wait + 0.2 * i})
func run_notes(g, dt: float) -> void:
	for q in notes.duplicate():
		q.t -= dt
		if q.t > 0: continue
		notes.erase(q); g.shake(3); g.play("strike", -11); g.puff(q.p, 3, "smoke", 60, 0.7)
		for c in g.cats + g.decoys: if not c.down and g.dist(c.position, q.p) < NOTE + 3: g.hurt_cat(c, 18, (c.position - q.p).normalized())
		if g.state != "play": return
func march(g) -> void:
	if age > 1.1 + (lane + ROOM * row) / PACE or (age > 1.1 and band.is_empty()): rest_now()
func radius_at() -> float: return RING * (1 - clampf((age - 1.0) / 1.5, 0, 1))
func turn(p: Vector2) -> float: return Vector2(p.x - mid.x, (p.y - mid.y) / 0.7).angle()
func gapped(p: Vector2) -> bool: return not wise and absf(angle_difference(turn(p), open_at)) < GAP / 2
func close(g) -> void:
	var r := radius_at()
	if age > 1.0:
		for c in g.cats + g.decoys: if not c.down and c not in round_hit and absf(g.dist(c.position, mid) - r) < BAND + 3 and not gapped(c.position): round_hit.append(c); g.hurt_cat(c, 22, (mid - c.position).normalized())
	if g.state == "play" and age > 2.5: rest_now()
func rest_now() -> void: tune = ""; band.clear(); rest(1.1 if angry() else 1.6)
## a rat of the pack goes where the tune wants it; knocked out of step it is an ordinary rat again
func lead(g, r: Actor, dt: float) -> bool:
	if state != "play" or r not in band: return false
	if r.stun > 0: band.erase(r); return false
	var i: int = slot[r] if tune == "march" else band.find(r); var way := r.position; var v := 330.0
	if tune == "march":
		if age < 1.1: way = from - to * (16 + ROOM * i) * 0.5 + to.orthogonal() * (9 if i % 2 else -9)
		else:
			way = from + to * maxf(-(16 + ROOM * i) * 0.5, (age - 1.1) * PACE - 8 - ROOM * i) + to.orthogonal() * (7 if i % 2 else -7); v = 900      # in step, even past the Piper himself
			if (r.position - from).dot(to) > lane: band.erase(r); g.puff(r.position, 1); return false
			if not bitten.has(r): bitten[r] = []
			for c in g.cats + g.decoys: if not c.down and c not in bitten[r] and g.dist(c.position, r.position) < r.radius + c.radius + 9: bitten[r].append(c); g.hurt_cat(c, 11, to.orthogonal() * signf((c.position - r.position).dot(to.orthogonal()) + 0.01))
			if g.state != "play": return true
	elif tune == "ring":
		var a := open_at + (GAP / 2 if not wise else 0.0) + 0.12 + (TAU - (GAP + 0.24 if not wise else 0.0)) * i / maxf(1, band.size() - (0 if wise else 1)); way = mid + Vector2.from_angle(a) * Vector2(1, 0.7) * maxf(16, radius_at()); v = 420
	var d := way - r.position; r.vel = d.limit_length(1) * minf(v, d.length() / dt); r.position += r.vel * dt; r.push = Vector2.ZERO; r.t = maxf(r.t, 0.5); if absf(d.x) > 3: r.face = signf(d.x)
	r.vel = r.vel.limit_length(130); return true
# ---- the flute
func lose(g) -> void:
	for r in band: if is_instance_valid(r) and not r.dead: r.stun = maxf(r.stun, 2.4); r.vel = Vector2.ZERO
	band.clear(); notes.clear(); tune = ""; state = "lost"; phase_t = 3.8; g.opened(0.1); g.shake(7); g.play("flute_off", -1); g.puff(position + Vector2(24 * face, -50), 5); g.say(position + Vector2(0, -118), "The tune breaks", Color("7ff5e6"), 18)
func on_hurt(g, dmg: float, _trap: bool) -> float:
	if state == "lost": return dmg * 1.6
	if state != "play": return dmg
	grip -= dmg; if grip <= 0: lose(g)
	return dmg * 0.7
func on_die(g) -> void: band.clear(); notes.clear(); g.puff(position + Vector2(0, -40), 8)
func on_boom(_g, _p: Vector2, _r: float, _dmg: float) -> void: pass
func on_pellet(_g, _b: Dictionary) -> bool: return false
func mouth() -> Vector2: return position + Vector2(44 * face, -72)
func aim_point(_g) -> Vector2: return position + Vector2(0, -50 if state != "lost" else -30)
func note() -> String: return "Hit him now, before the tune ends" if state == "play" else "He is open" if state == "lost" else ""
func danger(g, p: Vector2) -> Vector2:
	for q in notes: if q.t < 0.75 and g.dist(p, q.p) < NOTE + 14: return (p - q.p).normalized() if p.distance_to(q.p) > 1 else Vector2.UP
	if state != "play": return Vector2.ZERO
	if tune == "march":
		var c := Geometry2D.get_closest_point_to_segment(p, from, from + to * lane); var gone := (p - from).dot(to) < (age - 1.1) * PACE - ROOM * row - 40
		if not gone and g.dist(p, c) < WIDE + 16: return (p - c).normalized() if p.distance_to(c) > 1 else to.orthogonal()
	if tune == "ring" and g.dist(p, mid) < radius_at() + 24 and age < 2.4:
		var out := mid + Vector2.from_angle(open_at) * Vector2(1, 0.7) * (radius_at() + 50) if not wise else p + (p - mid)
		return (out - p).normalized() if p.distance_to(out) > 1 else Vector2.UP
	return Vector2.ZERO
# ---- drawing
func draw_ground(g, c: CanvasItem) -> void:
	var red := Color(1, 0.23, 0.12); var pale := Color("ffe3d6"); var pu: float = 0.24 + 0.1 * sin(g.run_time * 18)
	for q in notes: var k: float = 1 - clampf(q.t / q.m, 0, 1); g.oval(c, q.p, NOTE, Color(red, 0.1 + pu * k)); g.oval(c, q.p, NOTE * k, Color(red, 0.3)); g.oval(c, q.p, NOTE, Color(pale, 0.4 + 0.6 * k), 1.4 + 1.4 * k)
	if state == "lost": g.oval(c, position, 50, Color(0.5, 0.96, 0.9, 0.25)); g.oval(c, position, 50, Color("7ff5e6"), 2.5)
	if state != "play": return
	g.oval(c, position, 34, Color(GOLD, 0.2)); g.oval(c, position, 34 + 8 * fmod(t * 1.6, 1.0), Color(GOLD, 0.8 * (1 - fmod(t * 1.6, 1.0))), 2)
	for r in band: if is_instance_valid(r): g.oval(c, r.position, 13, Color(GOLD, 0.75), 1.6)
	if tune == "march":
		var n := Vector2(to.orthogonal().x, to.orthogonal().y * 0.8) * WIDE; var a := from + to * maxf(0, (age - 1.1) * PACE - ROOM * row - 20) if age > 1.1 else from; var e := from + to * lane; var k := clampf(age / 1.1, 0.02, 1)
		if (e - a).dot(to) > 1:
			var s := PackedVector2Array([a + n, e + n, e - n, a - n]); c.draw_colored_polygon(s, Color(red, pu)); s.append(s[0])
			if age < 1.1: var m := from.lerp(e, k); c.draw_colored_polygon(PackedVector2Array([from + n, m + n, m - n, from - n]), Color(red, 0.26))
			c.draw_polyline(s, pale, 1.6 + 1.4 * k, true)
	elif tune == "ring":
		var r := maxf(4, radius_at()); var a0 := open_at + (GAP / 2 if not wise else 0.0); var a1 := open_at + TAU - (GAP / 2 if not wise else 0.0)
		if age < 1.0:
			g.oval(c, mid, r, Color(red, 0.1)); g.oval(c, mid, r, Color(red, 0.25 + 0.4 * age), BAND * 2, a0, a0 + (a1 - a0) * clampf(age, 0.02, 1))
		else: g.oval(c, mid, r, Color(red, 0.16)); g.oval(c, mid, r, Color(red, 0.6), BAND * 2, a0, a1)
		for q in [r - BAND, r + BAND]: if q > 2: g.oval(c, mid, q, pale, 2, a0, a1)
		if not wise: var w := Vector2.from_angle(open_at) * Vector2(1, 0.7); var o := mid + w * (r + 18); var sd := w.normalized().orthogonal() * 12; for j in 2: c.draw_polyline(PackedVector2Array([o + w * (j * 11 - 12) + sd, o + w * (j * 11 + 2), o + w * (j * 11 - 12) - sd]), Color("7ff5e6", 0.95 - 0.35 * j), 4, true)      # the way out
func draw_top(g, c: CanvasItem) -> void:
	for q in notes: if q.t < 0.45: head_note(c, q.p + Vector2(0, -q.t * 420), 1.3, 1.0)
	if state != "play": return
	for i in 4: var u := fmod(t * 0.7 + i * 0.25, 1.0); head_note(c, mouth() + Vector2((14 + 46 * u) * face, -30 * u + 8 * sin(u * 9 + i)), 0.9, 1 - u)
	for r in band: if is_instance_valid(r): head_note(c, r.position + Vector2(4, -34 - 3 * sin(t * 8 + r.position.x)), 0.6, 0.9)
	var p := position + Vector2(-30, -124); c.draw_rect(Rect2(p, Vector2(60, 7)), Color("0b1113")); c.draw_rect(Rect2(p + Vector2(1, 1), Vector2(58 * clampf(grip / grip_max, 0, 1), 5)), GOLD)
static func head_note(c: CanvasItem, p: Vector2, z: float, a: float) -> void:
	for w in [[2.2, Color(0.04, 0.07, 0.08, a)], [0.0, Color(GOLD, a)]]:
		c.draw_line(p + Vector2(4, 0) * z, p + Vector2(4, -15) * z, w[1], (2.0 + w[0]) * z, true); c.draw_line(p + Vector2(4, -15) * z, p + Vector2(10, -10) * z, w[1], (2.6 + w[0]) * z, true); c.draw_circle(p, (4.2 + w[0] / 2) * z, w[1])
