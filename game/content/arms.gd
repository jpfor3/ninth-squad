class_name Arms
## Newer guns and traps: flare gun, saw thrower, fan, music box. Their numbers stand in Arsenal.GUNS and Arsenal.TRAPS, the pictures come from bake/pack_arms.py.
## Everything here runs inside the tick of the fight, with the cat that fired or placed it, so all phones of a team see the same.
const LIT := 1.3           # what a lit rat takes, from everybody
const GLOW := 5.0          # seconds
const JUMP := 130.0        # how far a blade looks for its next rat
const WIND := 145.0
const TUNE := 84.0
static var flares: Array[Dictionary] = []
static var blades: Array[Dictionary] = []
static var lit := {}       # marked rats by instance id
static func reset() -> void: flares.clear(); blades.clear(); lit.clear()
static func glow(r: Actor) -> float: return LIT if lit.has(r.get_instance_id()) else 1.0
static func mid(r: Actor) -> Vector2: return r.position + Vector2(0, -40 if r is Boss else -12 - Recruits.high(r))
# ---------------------------------------------------------------- guns
static func shoot(g, c: Actor, m: Vector2, k: float, haste: float) -> void:
	if Arsenal.base(c.gun) == "flare":
		flares.append({"p": m, "v": c.aim * 520, "l": 290.0, "by": c, "d": 63.0 * k}); c.cool = 0.6 / haste; g.play("launch", -9, 0.06); c.push -= c.aim * 18
	else:
		blades.append({"p": m, "v": c.aim * 520, "l": 270.0, "by": c, "d": 54.0 * k, "n": 3, "seen": [], "a": 0.0}); c.cool = 0.45 / haste; g.play("nailer", -9, 0.06); c.push -= c.aim * 14
## the first rat between two points
static func first(g, a: Vector2, b: Vector2, skip: Array) -> Actor:
	var got: Actor = null; var bd := 1e9
	for r in g.rats:
		if r.get_instance_id() in skip: continue
		var at := mid(r); var s: Vector2 = Geometry2D.get_closest_point_to_segment(at, a, b)
		if s.distance_to(at) < (34.0 if r is Boss else r.radius + 7.0) and s.distance_to(a) < bd: bd = s.distance_to(a); got = r
	return got
static func strike(g, h: Dictionary, r: Actor, el: float) -> bool:      # false: it met a shield
	var c: Actor = h.by; var dir: Vector2 = h.v.normalized(); var front: bool = r.kind == "shield" and r.stun <= 0 and -dir.dot(r.aim) > 0.3; var crit := Arsenal.crit(c)
	if c.core: Elements.apply(g, r, c.core, c, el * (1 + c.st.get("build", 0.0)))
	if not r.dead: Feel.hot = crit > 1; g.hurt_rat(r, h.d * crit * (0.3 if front else 1.0), c, dir, 40); Feel.hot = false; if r.dead: Arsenal.night(c, crit)
	if front: g.play("clang", -8, 0.08)
	return not front
static func step(g, dt: float) -> void:
	for i in lit.keys():
		var q: Dictionary = lit[i]; q.t -= dt
		if q.t <= 0 or not is_instance_valid(q.r) or q.r.dead: lit.erase(i)
	for h in flares.duplicate(): fly(g, h, dt); if g.state != "play": return
	for h in blades.duplicate(): spin(g, h, dt); if g.state != "play": return
static func sweep(g, h: Dictionary, a: Vector2, b: Vector2) -> void:      # kegs, levers and traps on the way
	var low := Vector2(0, 14); Street.beam(g, h.by, a + low, b + low, h.d * 0.5); Arsenal.charge(g, h.by, a + low, b + low)
static func fly(g, h: Dictionary, dt: float) -> void:
	if not is_instance_valid(h.by): flares.erase(h); return
	var a: Vector2 = h.p; var b: Vector2 = a + h.v * dt; var r := first(g, a, b, [])
	if r == null:
		h.p = b; h.l -= a.distance_to(b); sweep(g, h, a, b)
		if h.l <= 0 or g.in_wall(b + Vector2(0, 14)): burst(g, h, b)
		return
	burst(g, h, mid(r)); strike(g, h, r, 1.0)
## it lights up everything close to where it lands
static func burst(g, h: Dictionary, p: Vector2) -> void:
	flares.erase(h); g.puff(p, 5, "muzzle", 70, 0.5); g.play("snap", -10, 0.08)
	for r in g.rats: if g.dist(r.position, p + Vector2(0, 12)) < 48 + (25 if r is Boss else 0): lit[r.get_instance_id()] = {"r": r, "t": GLOW}
static func spin(g, h: Dictionary, dt: float) -> void:
	if not is_instance_valid(h.by): blades.erase(h); return
	var a: Vector2 = h.p; var s: Vector2 = h.v * dt; var low := Vector2(0, 14); var r := first(g, a, a + s, h.seen); h.a += dt * 26
	if r:
		h.p = mid(r); h.seen.append(r.get_instance_id()); g.play("snap", -12, 0.06); g.puff(h.p, 1, "muzzle", 30, 0.4); strike(g, h, r, 0.6); h.d *= 0.65; h.n -= 1
		if h.n < 0: blades.erase(h); return
		var to: Actor = null; var bd := JUMP
		for o in g.rats: if not o.dead and not o.get_instance_id() in h.seen and g.dist(o.position, r.position) < bd and g.clear_shot(r.position, o.position): bd = g.dist(o.position, r.position); to = o
		if to: h.v = (mid(to) - h.p).normalized() * 520; h.l = maxf(h.l, JUMP + 20)
		return
	var x: bool = out(g, a + Vector2(s.x, 0) + low); var y: bool = out(g, a + Vector2(0, s.y) + low)
	if x or y:      # a wall gives it back, and it may hit the same rat again
		if x: h.v.x = -h.v.x
		if y: h.v.y = -h.v.y
		h.seen.clear(); h.l -= 20; g.play("clang", -14, 0.1); g.puff(a, 1, "muzzle", 20, 0.4)
	else: h.p = a + s; h.l -= s.length(); sweep(g, h, a, h.p)
	if h.l <= 0: blades.erase(h)
static func out(g, p: Vector2) -> bool: return p.x < 4 or p.y < 4 or p.x > g.MAP.x - 4 or p.y > g.MAP.y - 4 or g.in_wall(p)
# ---------------------------------------------------------------- drawing
static func draw_ground(g, c: CanvasItem) -> void:
	for i in lit:
		var q: Dictionary = lit[i]
		if is_instance_valid(q.r): var w: float = 34.0 if q.r is Boss else q.r.radius + 9.0; g.oval(c, q.r.position, w, Color(1, 0.5, 0.2, 0.22)); g.oval(c, q.r.position, w, Color(1, 0.72, 0.3, 0.9 if q.t > 1 or int(q.t * 8) % 2 else 0.3), 1.8)
static func draw_top(g, c: CanvasItem) -> void:
	for i in lit:
		var q: Dictionary = lit[i]
		if is_instance_valid(q.r):
			var p: Vector2 = mid(q.r) + Vector2(0, -78 if q.r is Boss else -26); c.draw_circle(p, 7, Color(1, 0.45, 0.15, 0.3)); c.draw_circle(p, 3.2, Color("ff9a3c")); c.draw_circle(p, 1.6, Color("fff3c4"))
	for h in flares:
		var d: Vector2 = h.v.normalized()
		for i in 5: c.draw_circle(h.p - d * i * 7, 5.0 - i * 0.8, Color(1, 0.5 - i * 0.05, 0.18, 0.75 - i * 0.14))
		c.draw_circle(h.p, 2.6, Color("fff3c4"))
	for h in blades:
		var d: Vector2 = h.v.normalized(); c.draw_line(h.p - d * 24, h.p, Color(0.9, 0.96, 0.95, 0.28), 7); c.draw_set_transform(h.p, h.a, Vector2.ONE); Art.blit(c, "t_blade", Vector2.ZERO); c.draw_set_transform(Vector2.ZERO)
