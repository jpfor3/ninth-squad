class_name Feel
## How a fight feels: sparks, rings, scorch marks, ghosts of a dash, short stops, slow motion, vibration, and the "!" when you stand in danger.
## Only for the eye and the hand. It never changes a rule, and does nothing at all when bots play alone (g.sim).
const HOT := Color("ff9a3c")
const ALERT := Color("ff3b22")
const MOST := 110
static var shaking := true      # the switch "Shake": screen shake and vibration
static var dice := RandomNumberGenerator.new()      # its own, so the dice of the game roll the same without it
static var sparks: Array[Dictionary] = []
static var rings: Array[Dictionary] = []
static var marks: Array[Dictionary] = []
static var hits: Array[Dictionary] = []      # where the player was hit from
static var hot := false        # the next hit is critical
static var slow := 0.0         # seconds of slow motion left
static var rest := 0.0         # until the next short stop is allowed
static var still := 0.0        # until the next small vibration
static var chain := 0
static var chain_t := 0.0
static var threat := false
static var alert := 0.0        # how clearly the "!" shows, 0 to 1
static var calm_t := 9.0       # since the last threat
static var ghost_t := 0.0
static func reset() -> void:
	sparks.clear(); rings.clear(); marks.clear(); hits.clear(); hot = false; slow = 0; rest = 0; chain = 0; threat = false; alert = 0; calm_t = 9
static func pace(dt: float) -> float:      # slow motion, fades back to normal
	if slow <= 0: return 1.0
	slow -= dt; return lerpf(1.0, 0.25, clampf(slow / 0.35, 0, 1))
static func buzz(g, ms: int) -> void:      # small ones keep their distance, or the phone hums all the time
	if not shaking or not g.hud.touch or g.sim or (still > 0 and ms < 50): return
	still = 0.7; Input.vibrate_handheld(ms)
static func stop(g, s: float) -> void:
	if rest > 0: return
	rest = 0.9; g.freeze = maxf(g.freeze, s)
static func spray(p: Vector2, dir: Vector2, n: int, v: float, wide: float, col: Color, w := 1.8) -> void:
	for i in n:
		if sparks.size() >= MOST: return
		sparks.append({"p": p, "v": dir.rotated(dice.randf_range(-wide, wide)) * v * dice.randf_range(0.45, 1.0) * Vector2(1, 0.8), "t": 0.0, "l": dice.randf_range(0.12, 0.26), "c": col, "w": w})
static func ring(p: Vector2, a: float, b: float, col: Color, l := 0.28, w := 5.0) -> void: if rings.size() < 26: rings.append({"p": p, "a": a, "b": b, "c": col, "t": 0.0, "l": l, "w": w})
# ---------------------------------------------------------------- hooks
static func hit(g, r: Actor, dmg: float, src, dir: Vector2) -> void:
	if g.sim: return
	r.squash = 1.0
	if dir == Vector2.ZERO or dmg < 4: return
	var p: Vector2 = r.position + Vector2(0, -34 if r is Boss else -12); spray(p, dir, 7 if hot else 4 if dmg > 40 else 2, 330 if hot else 230, 0.55, HOT if hot else Color("fff3c4"), 2.6 if hot else 1.8)
	if hot: ring(p + Vector2(0, 8), 4, 22, HOT, 0.16, 3.0)
	if src == g.me: g.play("crit" if hot else "hit", -11 if hot else -17, 0.07 if hot else 0.055)
static func kill(g, r: Actor, src) -> void:
	if g.sim: return
	var p := r.position + Vector2(0, -8); spray(p, (r.push.normalized() if r.push.length() > 20 else Vector2.UP), 4, 260, 1.1, Color("e8c9a0"), 2.2); ring(r.position, 5, 30 if r.elite else 19, Color("ffe3b0"), 0.2, 3.0)
	if r is Boss:
		slow = 1.1; ring(r.position, 20, 260, Color("fff0cc"), 0.7, 12); ring(r.position, 10, 170, HOT, 0.5, 8); spray(p + Vector2(0, -30), Vector2.UP, 40, 520, PI, HOT, 3.0); g.play("boss_down", 0); buzz(g, 260); return
	if r.elite: stop(g, 0.06); buzz(g, 25)
	if src not in g.cats: return
	chain = chain + 1 if chain_t > 0 else 1; chain_t = 0.16
	if chain == 5: stop(g, 0.05); g.shake(5); buzz(g, 25)
static func boom(g, p: Vector2, r: float) -> void:
	if g.sim: return
	ring(p, r * 0.3, r * 1.08, Color("ffdca0"), 0.26, 6)
	if r > 40:
		if marks.size() > 22: marks.pop_front()
		marks.append({"p": p, "r": r * 0.55, "t": 7.0})
	if g.me and g.dist(p, g.me.position) < r + 40: buzz(g, 18)
static func ouch(g, c: Actor, dmg: float, dir: Vector2) -> void:
	if g.sim or c != g.me: return
	buzz(g, 55 if dmg > 15 else 30); if dir != Vector2.ZERO and hits.size() < 6: hits.append({"a": (-dir).angle(), "t": 0.0, "k": clampf(dmg / 20.0, 0.5, 1.4)})
	if dmg > 15: stop(g, 0.045)
static func fell(g, c: Actor) -> void: if c == g.me: buzz(g, 180); slow = 0.5 if not g.sim else 0.0
# ---------------------------------------------------------------- danger
static func on_line(p: Vector2, a: Vector2, b: Vector2, w: float) -> bool: return p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) < w
## does something announced land where p is
static func danger(g, p: Vector2) -> bool:
	if g.boss and not g.boss.dead and g.boss.stun <= 0:
		if g.boss.danger(g, p) != Vector2.ZERO: return true
		for w in g.boss.waves + (g.boss.rings if g.boss is King else []): var d: float = g.dist(p, w.p) - w.r; if d > -10 and d < 45: return true
	if Street.away(g, p) != Vector2.ZERO: return true
	for b in RatPack.globs: if g.dist(p, b.p) < 38: return true
	for s in Twist.shells: if g.dist(p, s.p) < Twist.SHELL: return true
	if Twist.on_wire(p): return true
	if Recruits.danger(g, p): return true
	for r in g.rats:
		match r.state:
			"fuse": if g.dist(p, r.position) < RatPack.BLAST: return true
			"wind": if r.kind == "brute" and on_line(p, r.position, r.position + r.aim * RatPack.LANE, r.radius + 10): return true
			"lock": if on_line(p + Vector2(0, -15), RatPack.eye(r), RatPack.eye(r) + r.aim * r.revive, 16): return true
	return false
static func step(g, dt: float) -> void:
	if g.sim: return
	rest -= dt; still -= dt; chain_t -= dt; calm_t += dt
	for s in sparks: s.t += dt; s.p += s.v * dt; s.v *= exp(-7 * dt)
	sparks = sparks.filter(func(s): return s.t < s.l)
	for r in rings: r.t += dt
	rings = rings.filter(func(r): return r.t < r.l)
	for m in marks: m.t -= dt
	marks = marks.filter(func(m): return m.t > 0)
	for h in hits: h.t += dt
	hits = hits.filter(func(h): return h.t < 0.5)
	threat = g.me != null and not g.me.down and g.hold_t <= 0 and danger(g, g.me.position)
	if threat:
		if calm_t > 0.8: g.play("warn", -9, 0.5); buzz(g, 20)
		calm_t = 0
	alert = move_toward(alert, 1.0 if threat else 0.0, dt * (12 if threat else 5))
	ghost_t -= dt
	for c in g.cats: if c.dash_t > 0 and ghost_t <= 0: ghost(g, c)
static func ghost(g, c: Actor) -> void:
	ghost_t = 0.035; var s := Sprite2D.new(); s.texture = c.body.texture; s.centered = false; s.offset = c.body.offset; s.scale = c.body.scale; s.rotation = c.body.rotation; s.position = c.position + c.body.position; s.modulate = Color(0.5, 1.0, 0.95, 0.5); g.world.add_child(s)
	var tw: Tween = g.create_tween(); tw.tween_property(s, "modulate:a", 0.0, 0.24); tw.tween_callback(s.queue_free)
# ---------------------------------------------------------------- drawing
static func draw_ground(g, c: CanvasItem) -> void:
	Ink.run(c)
	for m in marks: var a: float = minf(1, m.t / 3.0); g.oval(c, m.p, m.r, Color(0.05, 0.06, 0.07, 0.3 * a)); g.oval(c, m.p, m.r * 0.6, Color(0.03, 0.03, 0.04, 0.34 * a))
	Ink.stop()
	if alert > 0 and g.state == "play" and g.me and not g.me.down: g.oval(c, g.me.position, 19 + 2 * sin(g.run_time * 22), Color(ALERT, alert), 3.4)
static func draw_top(g, c: CanvasItem) -> void:
	Ink.run(c)
	for r in rings: var u: float = r.t / r.l; var e := 1 - pow(1 - u, 2.4); g.oval(c, r.p, lerpf(r.a, r.b, e), Color(r.c, 0.85 * (1 - u)), maxf(1, r.w * (1 - u)))
	Ink.stop()
	for s in sparks: var k: float = 1 - s.t / s.l; c.draw_line(s.p, s.p - s.v * 0.045, Color(s.c, k), s.w * (0.4 + 0.6 * k))
	if g.state != "play" or g.me == null or g.me.down: return
	for h in hits: var k: float = 1 - h.t / 0.5; c.draw_arc(g.me.position + Vector2(0, -14), 40 + 5 * (1 - k), h.a - 0.55 * h.k, h.a + 0.55 * h.k, 16, Color(ALERT, k), 5.0 * h.k, true)
	if alert > 0:      # badge over the head
		var p: Vector2 = g.me.position + Vector2(0, -74 + 1.5 * sin(g.run_time * 20)); var z := 0.7 + 0.3 * alert; c.draw_circle(p, 12.5 * z, Color(0.04, 0.07, 0.08, alert)); c.draw_circle(p, 10.5 * z, Color(ALERT, alert))
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(-2.4, -7) * z, p + Vector2(2.4, -7) * z, p + Vector2(1.3, 2.2) * z, p + Vector2(-1.3, 2.2) * z]), Color(1, 1, 1, alert)); c.draw_circle(p + Vector2(0, 5.4) * z, 1.8 * z, Color(1, 1, 1, alert))
