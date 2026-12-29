class_name King extends Boss
## The Rat King: rings that grow from the crown, pillars of Rift light under every cat, and calls for help. Below half health he does two things at once.
var rings: Array[Dictionary] = []
var pillars: Array[Dictionary] = []
var again := 0.0
func start(k: float) -> Boss:
	setup("king", 3100.0 * k, 20.0, 34.0); art_face = -1.0; state = "walk"; chain = false; ball_spr = null; tall = 56.0
	title = "The Rat King"; hint = "Dash through the rings. Leave the light before it strikes."; phase_t = 2.4; summon = 8.0; return self
func tick(g, dt: float) -> void:
	t += dt; phase_t -= dt; summon -= dt; stun = maxf(0, stun - dt); vel = Vector2.ZERO
	if again > 0: again -= dt; if again <= 0: rings.append({"p": position, "r": 30.0, "hit": []}); g.shake(4); g.play("boom", -8)
	for r in rings.duplicate():
		r.r += 175 * dt
		for c in g.cats: if not c.down and c not in r.hit and absf(g.dist(c.position, r.p) - r.r) < 13: r.hit.append(c); g.hurt_cat(c, 17, (c.position - r.p).normalized())
		if r.r > 420: rings.erase(r)
	for p in pillars.duplicate():
		p.t -= dt
		if p.t <= 0: pillars.erase(p); g.slam(p.p, 46, 20, self)
	if g.state != "play" or dead: return
	var tg: Actor = g.near_cat(position); target = tg
	if tg == null or stun > 0: return
	var d := tg.position - position; var angry := hp < max_hp * 0.5
	if summon <= 0: summon = 12.0; g.call_help(5)
	match state:
		"walk":
			if absf(d.x) > 8: face = signf(d.x)
			if d.length() > 90: vel = g.steer(self, tg.position) * speed * (1.6 if angry else 1.0)
			if phase_t <= 0: pattern += 1; state = "wind_ring" if pattern % 2 else "wind_light"; phase_t = 0.8; g.play("swing", -4)
		"wind_ring":
			if phase_t <= 0:
				rings.append({"p": position, "r": 30.0, "hit": []}); g.shake(6); g.play("boom", -4); if wise: again = 0.7
				if angry: light(g)
				rest(1.9 if angry else 2.4)
		"wind_light":
			if phase_t <= 0: light(g); rest(1.7 if angry else 2.2)
func light(g) -> void:
	for c in g.cats + g.decoys:
		if c.down: continue
		pillars.append({"p": c.position, "t": 1.0}); for i in (3 if hp < max_hp * 0.5 else 2): pillars.append({"p": c.position + Vector2.from_angle(randf() * TAU) * randf_range(70, 130) * Vector2(1, 0.7), "t": 1.15 + 0.15 * i})
func danger(g, p: Vector2) -> Vector2:
	for q in pillars: if g.dist(p, q.p) < 62: return (p - q.p).normalized() if p.distance_to(q.p) > 1 else Vector2.RIGHT
	return Vector2.ZERO
func draw_ground(g, c: CanvasItem) -> void:
	var rift := Color("7ff5e6"); var red := Color(1, 0.23, 0.12); var pulse: float = 0.28 + 0.12 * sin(g.run_time * 18)
	if state == "wind_ring": g.oval(c, position, 60, Color(red, pulse)); g.oval(c, position, 60 * (1 - clampf(phase_t / 0.8, 0, 1)), Color(red, 0.28)); g.oval(c, position, 60, Color("ffe3d6"), 2.5)
	if state == "wind_light": g.oval(c, position, 48, Color(rift, 0.3)); g.oval(c, position, 48, rift, 2.5)
	for r in rings: g.oval(c, r.p, r.r, Color(red, 0.35), 18); g.oval(c, r.p, r.r, Color("ffe3d6"), 3)
	for p in pillars: g.oval(c, p.p, 50, Color(red, pulse)); g.oval(c, p.p, 50, Color("ffe3d6"), 2); g.oval(c, p.p, 50 * clampf(1 - p.t, 0, 1), Color(rift, 0.5))
func draw_top(_g, c: CanvasItem) -> void:
	for p in pillars: if p.t < 0.18: c.draw_line(p.p, p.p + Vector2(0, -260), Color(0.7, 1, 0.95, 0.8), 14)
func aim_point(_g) -> Vector2: return position + Vector2(0, -50)
func on_boom(_g, _p: Vector2, _r: float, _dmg: float) -> void: pass
func on_pellet(_g, _b: Dictionary) -> bool: return false
