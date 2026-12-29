class_name Conductor extends Boss
## The Conductor: beats of current that strike one after the other, and an express that runs through the whole street. After the third piece he bows, and then he is open.
var beats: Array[Dictionary] = []      # {a, b, t}: a strip from a to b, strikes at 0
var trains: Array[Dictionary] = []     # {y, dir, t, x, hit}: waits t, then runs
const LONG := 440.0
const WIDE := 25.0
const ROW := 34.0
func start(k: float) -> Boss:
	setup("conductor", 2700.0 * k, 42.0, 24.0); art_face = -1.0; state = "walk"; chain = false; ball_spr = null; tall = 50.0
	title = "The Conductor"; hint = "Step off the beat. Hit him when he bows."; phase_t = 2.0; summon = 9.0; return self
func angry() -> bool: return hp < max_hp * 0.5
func tick(g, dt: float) -> void:
	t += dt; phase_t -= dt; summon -= dt; stun = maxf(0, stun - dt); vel = Vector2.ZERO; run(g, dt)
	if g.state != "play" or dead: return
	var tg: Actor = g.near_cat(position); target = tg
	if tg == null or stun > 0: return
	var d := tg.position - position
	if summon <= 0: summon = 13.0; g.call_help(5)
	match state:
		"walk":
			if absf(d.x) > 8: face = signf(d.x)
			if d.length() > 210: vel = g.steer(self, tg.position) * speed * (1.4 if angry() else 1.0)
			elif d.length() < 110 and not g.solid(position - d.normalized() * 30, 14): vel = -d.normalized() * speed
			if phase_t <= 0:
				pattern += 1; state = "wind_train" if pattern % 3 == 2 else "wind_beat"; phase_t = 0.45; g.play("swing", -4)
		"wind_beat":
			if phase_t <= 0: beat(g); state = "play"; phase_t = 1.0 + 0.38 * beats.size()
		"wind_train":
			if phase_t <= 0: express(g, tg); state = "play"; phase_t = 2.2 + (1.0 if trains.size() > 1 else 0.0)
		"play":
			if phase_t <= 0:
				if pattern % 3 == 0: state = "bow"; phase_t = 2.8; g.say(position + Vector2(0, -122), "He bows", Color("7ff5e6"), 18)
				else: rest(1.0 if angry() else 1.5)
		"bow":
			if phase_t <= 0: rest(1.2)
## strips from him through the cats, one beat after the other
func beat(g) -> void:
	var up: Array = g.cats.filter(func(c): return not c.down); var n := 5 if angry() else 3
	for i in n:
		var c: Actor = up[i % up.size()]; var a: float = (c.position - position).angle() + [0.0, 0.34, -0.34, 0.68, -0.68][i] * (1.0 if pattern % 2 else -1.0)
		beats.append({"a": position, "b": position + Vector2.from_angle(a) * LONG, "t": 0.85 + 0.38 * i})
func express(g, tg: Actor) -> void:
	g.play("train", -2); trains.append(train(tg.position, 1.0 if randf() < 0.5 else -1.0, 1.25))
	if wise: trains.append(train(g.cats[-1].position if not g.cats[-1].down else tg.position, -trains[0].dir, 2.25))
func train(p: Vector2, dir: float, wait: float) -> Dictionary: return {"y": clampf(p.y, 280, 800), "dir": dir, "t": wait, "x": -260.0 if dir > 0 else 1860.0, "hit": []}
func run(g, dt: float) -> void:
	for q in beats.duplicate():
		var was: float = q.t; q.t -= dt
		if was > 0 and q.t <= 0:
			g.shake(4); g.play("strike", -7)
			for c in g.cats + g.decoys: if not c.down and near(g, c.position, q) < WIDE + 4: g.hurt_cat(c, 19, (c.position - position).normalized())
			for r in g.rats.duplicate(): if r != self and near(g, r.position, q) < WIDE: g.hurt_rat(r, 60, null)
			if g.state != "play": return
		if q.t < -0.22: beats.erase(q)
	for w in trains.duplicate():
		w.t -= dt
		if w.t > 0: continue
		w.x += 1150 * w.dir * dt; g.shake(3)
		for c in g.cats + g.decoys: if not c.down and c not in w.hit and under(c.position, w): w.hit.append(c); g.hurt_cat(c, 32, Vector2(w.dir, signf(c.position.y - w.y + 0.1)).normalized() * 2)
		for r in g.rats.duplicate(): if r != self and r not in w.hit and under(r.position, w): w.hit.append(r); g.hurt_rat(r, 400, null, Vector2(w.dir, 0), 400)
		if w.x < -400 or w.x > 2000: trains.erase(w)
		if g.state != "play": return
func near(g, p: Vector2, q: Dictionary) -> float: return g.dist(p, Geometry2D.get_closest_point_to_segment(p, q.a, q.b))
func under(p: Vector2, w: Dictionary) -> bool: return absf(p.y - w.y) < ROW - 4 and absf(p.x - w.x) < 125
func on_hurt(_g, dmg: float, _trap: bool) -> float: return dmg * (1.5 if state == "bow" else 0.7 if state in ["wind_beat", "wind_train", "play"] else 1.0)
func danger(g, p: Vector2) -> Vector2:
	for w in trains:
		var gone: bool = w.t <= 0 and (w.x - p.x) * w.dir > 140
		if not gone and absf(p.y - w.y) < ROW + 22: return Vector2(0, 1.0 if (p.y >= w.y and w.y < 760) or w.y < 320 else -1.0)
	for q in beats:
		if q.t > 0 and q.t < 0.8 and near(g, p, q) < WIDE + 18: var c := Geometry2D.get_closest_point_to_segment(p, q.a, q.b); return (p - c).normalized() if p.distance_to(c) > 1 else (q.b - q.a).normalized().orthogonal()
	return Vector2.ZERO
func draw_ground(g, c: CanvasItem) -> void:
	var red := Color(1, 0.23, 0.12); var pale := Color("ffe3d6"); var gold := Color("ffe45a"); var pu: float = 0.2 + 0.1 * sin(g.run_time * 18)
	if state == "bow": g.oval(c, position, 52, Color(0.5, 0.96, 0.9, 0.25)); g.oval(c, position, 52, Color("7ff5e6"), 2.5)
	for q in beats:
		if q.t <= 0: continue
		var d: Vector2 = (q.b - q.a).normalized(); var n := Vector2(d.orthogonal().x, d.orthogonal().y * 0.8) * WIDE; var k := clampf(1 - q.t / 0.85, 0, 1); var s := PackedVector2Array([q.a + n, q.b + n, q.b - n, q.a - n])
		c.draw_colored_polygon(s, Color(red, 0.1 + pu * k + 0.12 * k)); s.append(s[0]); c.draw_polyline(s, Color(pale, 0.35 + 0.65 * k), 1.2 + 1.4 * k, true)
	for w in trains:
		var a: float = 1.0 if w.t > 0 else 0.6; c.draw_rect(Rect2(-40, w.y - ROW, 1680, ROW * 2), Color(red, pu * a)); for y in [-ROW, ROW]: c.draw_line(Vector2(-40, w.y + y), Vector2(1640, w.y + y), Color(pale, a), 2.4)
		if w.t > 0: for i in 21: var x := fposmod(i * 80 + g.run_time * 170 * w.dir, 1680) - 40; c.draw_polyline(PackedVector2Array([Vector2(x - 9 * w.dir, w.y - 13), Vector2(x + 7 * w.dir, w.y), Vector2(x - 9 * w.dir, w.y + 13)]), Color(gold, 0.8), 4, true)
func draw_top(_g, c: CanvasItem) -> void:
	for q in beats: if q.t <= 0: for k in [[9.0, Color(1, 0.89, 0.35, 0.45)], [3.5, Color("fffbe6")]]:
		var s := PackedVector2Array(); var n: Vector2 = (q.b - q.a).normalized().orthogonal(); for i in 13: s.append(q.a.lerp(q.b, i / 12.0) + n * (randf_range(-13, 13) if i % 12 else 0.0) + Vector2(0, -8))
		c.draw_polyline(s, k[1], k[0], true)
	for w in trains: if w.t <= 0:
		for i in 2: Art.blit(c, "metro", Vector2(w.x - 105 - i * 214 * w.dir, w.y + 16))
		c.draw_circle(Vector2(w.x + 112 * w.dir, w.y - 18), 26, Color(1, 0.93, 0.6, 0.35)); c.draw_circle(Vector2(w.x + 108 * w.dir, w.y - 18), 9, Color("fffbe6"))
func aim_point(_g) -> Vector2: return position + Vector2(0, -46)
func on_boom(_g, _p: Vector2, _r: float, _dmg: float) -> void: pass
func on_pellet(_g, _b: Dictionary) -> bool: return false
