class_name Brood extends Boss
## Brood Mother: lays eggs that hatch Runners and feed her. Break the eggs, best with a blast right beside her.
const MOST := 6
const HATCH := 7.5
const CONE := 0.48         # half angle of the spray
const REACH := 200.0
var eggs: Array[Dictionary] = []
var acid: Array[Dictionary] = []
var egg_hp := 60.0
var lay_t := 3.0
var spray := Vector2.LEFT
var tick_t := 0.0
var lift := 0.0
func start(k: float) -> Boss:
	setup("brood", 2500.0 * k, 22.0, 30.0); art_face = -1.0; state = "walk"; chain = false; ball_spr = null; tall = 44.0
	title = "Brood Mother"; hint = "Hatched eggs heal her. Blow them up beside her."; phase_t = 2.2; egg_hp *= sqrt(k); return self
func animate(dt: float) -> void:
	super.animate(dt); body.position.y -= lift; shade.modulate.a = 1.0 - lift / 160.0
	if state == "wind_leap": body.scale.y *= 0.9
func mouth() -> Vector2: return position + Vector2(54 * face, -70)
func tick(g, dt: float) -> void:
	t += dt; phase_t -= dt; stun = maxf(0, stun - dt); vel = Vector2.ZERO
	tick_eggs(g, dt); tick_acid(g, dt)
	if g.state != "play" or dead: return
	var tg: Actor = g.near_cat(position); target = tg
	if tg == null: return
	if state == "leap":
		var q := 1 - maxf(0, phase_t) / 0.55; position = from.lerp(to, q); lift = sin(q * PI) * 85
		if phase_t <= 0:
			lift = 0
			g.slam(to, 84, 34, self); rest(1.9)
			if wise and not twice: twice = true; state = "wind_leap"; phase_t = 0.8; from = position; to = landing(g, tg.position - position)
			else: twice = false
		return
	if stun > 0:
		if state != "walk": rest(0.9)
		return
	var d := tg.position - position
	match state:
		"walk":
			if absf(d.x) > 8: face = signf(d.x)
			lay_t -= dt
			if g.dist(tg.position, position) > 60: vel = g.steer(self, tg.position) * speed * (1.0 if hp > max_hp * 0.4 else 1.5)
			if lay_t <= 0 and eggs.size() < MOST: state = "lay"; phase_t = 0.9; lay_t = 7.5 if hp > max_hp * 0.5 else 5.5
			elif phase_t <= 0:
				pattern += 1; var far: float = g.dist(tg.position, position)
				if far < 170 and pattern % 2: state = "wind_spray"; phase_t = 0.9; spray = d.normalized()
				elif far < 330: state = "wind_leap"; phase_t = 1.0; from = position; to = landing(g, d)
				else: phase_t = 0.5
		"lay":
			if phase_t <= 0:
				for i in (2 if hp > max_hp * 0.5 else 3): lay(g)
				g.play("squeak", -2); rest(0.9)
		"wind_spray":
			if phase_t <= 0: state = "spray"; phase_t = 1.0; tick_t = 0; g.play("swing")
		"spray":
			tick_t -= dt
			if tick_t <= 0:
				tick_t = 0.25
				for c in g.cats + g.decoys: if not c.down and in_cone(g, c.position, 0): g.hurt_cat(c, 9, spray)
			if phase_t <= 0:
				for i in 3: add_acid(g, position + spray.rotated((i - 1) * 0.32) * (95 + 35 * (i % 2)), 30)
				rest(1.6)
		"wind_leap":
			if phase_t <= 0: state = "leap"; phase_t = 0.55; g.play("swing")
func landing(g, d: Vector2) -> Vector2:
	var l := minf(d.length(), 230)
	while l > 0:
		var p := position + d.normalized() * l
		if not g.solid(p, 30): return p
		l -= 20
	return position
## is p inside the spray, w = extra room
func in_cone(g, p: Vector2, w: float) -> bool:
	var q := p - position
	return q.length() < REACH + w and (absf(angle_difference(spray.angle(), q.angle())) < CONE + w / 100.0 or q.length() < 30)
# ---- eggs
func lay(g) -> void:
	if eggs.size() >= MOST: return
	for i in 6:
		var p := position + Vector2.from_angle(randf() * TAU) * Vector2(1, 0.7) * randf_range(58, 105)
		if g.solid(p, 12): continue
		eggs.append({"p": p, "hp": egg_hp, "t": HATCH + randf(), "f": 0.0, "in": 0.0}); g.puff(p, 3, "acid", 40, 0.5); return
func tick_eggs(g, dt: float) -> void:
	for e in eggs.duplicate():
		e.t -= dt; e.f = maxf(0, e.f - dt); e.in = minf(1, e.in + dt * 4)
		for c in g.cats: if c.dash_t > 0 and g.dist(c.position, e.p) < 24: hit_egg(g, e, 999.0)
		if e.hp <= 0 or e.t > 0: continue
		eggs.erase(e); g.puff(e.p, 5, "acid", 70, 0.6); g.play("squeak")
		if g.rats.size() < g.CAP: g.spawn("runner", e.p); g.total += 1
		if hp < max_hp and not dead: var up := minf(max_hp - hp, max_hp * 0.025); hp += up; g.say(position + Vector2(0, -108), "+%d" % int(up), Color("a8ec84"))
func hit_egg(g, e: Dictionary, dmg: float) -> void:
	if e.hp <= 0: return
	e.hp -= dmg; e.f = 0.08
	if e.hp > 0: return
	eggs.erase(e); g.puff(e.p + Vector2(0, -10), 7, "acid", 90, 0.7); g.play("squeak", -5)
func on_pellet(g, b: Dictionary) -> bool:
	for e in eggs: if absf(b.p.x - e.p.x) < 13 and absf(b.p.y - e.p.y + 13) < 16: hit_egg(g, e, b.d); return true
	return false
func on_boom(g, p: Vector2, r: float, dmg: float) -> void:
	var burst := 0
	for e in eggs.duplicate():
		if g.dist(e.p, p) >= r + 12: continue
		hit_egg(g, e, dmg)
		if e.hp <= 0 and g.dist(e.p, position) < 125: burst += 1
	if burst and not dead: g.opened(0.05); g.say(position + Vector2(0, -122), "Egg burst", Color("7ff5e6")); stun = maxf(stun, 0.7); g.hurt_rat(self, max_hp * 0.03 * burst, null)
func aim_point(g) -> Vector2:
	var best := position + Vector2(0, -38); var bd := 130.0
	for c in g.cats:
		if c.down: continue
		for e in eggs: var d: float = g.dist(c.position, e.p); if d < bd and d < g.dist(c.position, position) - 20: bd = d; best = e.p + Vector2(0, -13)
	return best
# ---- acid
func add_acid(g, p: Vector2, r: float) -> void:
	if not g.in_wall(p): acid.append({"p": p, "r": r, "t": 4.5, "k": 0.4})
func tick_acid(g, dt: float) -> void:
	for a in acid:
		a.t -= dt; a.k -= dt
		if a.k > 0: continue
		a.k = 0.5
		for c in g.cats: if not c.down and g.dist(c.position, a.p) < a.r: g.hurt_cat(c, 5)
	if acid and acid[0].t <= 0: acid.pop_front()
func danger(g, p: Vector2) -> Vector2:
	if state in ["wind_leap", "leap"] and g.dist(p, to) < 112: return (p - to).normalized() if p.distance_to(to) > 1 else Vector2.UP
	if state in ["wind_spray", "spray"] and in_cone(g, p, 25):
		var out := (p - position).normalized(); var s := signf(angle_difference(spray.angle(), out.angle())); return out.orthogonal() * (s if s != 0 else 1.0) + out * 0.4
	for a in acid: if g.dist(p, a.p) < a.r + 10: return (p - a.p).normalized() if p.distance_to(a.p) > 1 else Vector2.UP
	return Vector2.ZERO
func draw_ground(g, c: CanvasItem) -> void:
	var red := Color(1, 0.23, 0.12); var edge := Color("ffe3d6"); var pulse := 0.28 + 0.12 * sin(g.run_time * 18)
	for a in acid: var k := minf(1, a.t); g.oval(c, a.p, a.r, Color(0.3, 0.42, 0.08, 0.75 * k)); g.oval(c, a.p, a.r * 0.8, Color(0.66, 0.86, 0.25, 0.55 * k)); g.oval(c, a.p, a.r, Color(1, 0.35, 0.2, 0.8 * k), 1.6)
	if state in ["wind_leap", "leap"]:
		g.oval(c, to, 94, Color(red, pulse)); g.oval(c, to, 94, edge, 2.5)
		if state == "wind_leap": g.oval(c, to, 94 * (1 - maxf(0, phase_t)), Color(red, 0.22))
	if state in ["wind_spray", "spray"]:
		var fan := PackedVector2Array([position])
		for i in 11: fan.append(position + spray.rotated(CONE * (i / 5.0 - 1)) * REACH)
		c.draw_colored_polygon(fan, Color(red, pulse))
		if state == "wind_spray": var k := maxf(0.03, 1 - clampf(phase_t / 0.9, 0, 1)); var part := PackedVector2Array(); for q in fan: part.append(position.lerp(q, k)); c.draw_colored_polygon(part, Color(red, 0.28))
		fan.append(position); c.draw_polyline(fan, edge, 2.2, true)
	for e in eggs:
		if not dead and e.t < 3.0: c.draw_line(e.p, position, Color(0.72, 0.88, 0.29, 0.25 + 0.2 * sin(g.run_time * 8)), 2)
		var hot: bool = e.t < 2.5; var k: float = e.in * (1 + (0.07 * sin(g.run_time * 24) if hot else 0.0)); g.oval(c, e.p, 17, Color(1, 0.35, 0.2, 0.7), 1.6, -PI / 2, -PI / 2 + TAU * clampf(1 - e.t / HATCH, 0.02, 1))
		Art.blit(c, "brood_egg2" if hot else "brood_egg", e.p, k, Color(2.4, 2.4, 2.4) if e.f > 0 else Color.WHITE)
func draw_top(g, c: CanvasItem) -> void:
	if state == "wind_spray": c.draw_circle(mouth(), 3 + 6 * (1 - maxf(0, phase_t)), Color("b6e04a"))
	if state == "spray":
		for i in 26: var q := fmod(g.run_time * 2.2 + i * 0.137, 1.0); var a := position + spray.rotated(sin(i * 2.7) * CONE * 0.92) * REACH * q; Art.blit(c, "acid", mouth().lerp(a, minf(1, q * 1.6)) - Vector2(0, sin(q * PI) * 14), 0.5 + 0.5 * absf(sin(i * 1.9)), Color(1, 1, 1, 1 - q * q * 0.6))
func on_die(g) -> void:
	for e in eggs: g.puff(e.p, 5, "acid", 80, 0.7)
	eggs.clear(); acid.clear(); g.puff(position + Vector2(0, -40), 20, "acid", 170, 1.0)
