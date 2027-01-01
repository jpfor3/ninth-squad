class_name RatPack
## More rat types. Sprites: <kind>_0.._2 in art/pack_rats.
const KINDS := {
	"bomber": {"hp": 45.0, "speed": 80.0, "radius": 8.0, "wave": 4, "weight": 0.7, "most": 5, "drop": "powder"},
	"spitter": {"hp": 60.0, "speed": 54.0, "radius": 9.0, "wave": 6, "weight": 0.6, "most": 4, "drop": "powder"},
	"thief": {"hp": 50.0, "speed": 108.0, "radius": 8.0, "wave": 6, "weight": 0.5, "most": 3, "drop": "leather"},
	"brute": {"hp": 260.0, "speed": 44.0, "radius": 17.0, "wave": 7, "weight": 0.4, "most": 3, "drop": "plate"},
	"medic": {"hp": 70.0, "speed": 64.0, "radius": 8.0, "wave": 8, "weight": 0.4, "most": 3, "drop": "leather"},
	"sparker": {"hp": 85.0, "speed": 58.0, "radius": 9.0, "wave": 9, "weight": 0.4, "most": 2, "drop": "plate"},
	"sniper": {"hp": 60.0, "speed": 56.0, "radius": 8.0, "wave": 11, "weight": 0.5, "most": 3, "drop": "powder"}}
const RED := Color(1, 0.29, 0.16)
const EDGE := Color("ffb09a")
const ACID := Color("b6d63a")
const HEAL := Color("9be36a")
const VOLT := Color("ffd84a")
const FUSE := 0.6
const BLAST := 58.0
const WIND := 0.85
const LANE := 270.0
const SHIELD := 70.0
static var blasts: Array[Dictionary] = []     # p, t, src
static var globs: Array[Dictionary] = []      # flying acid: from, p, t
static var acid: Array[Dictionary] = []       # p, r, t, bite
static var beams: Array[Dictionary] = []      # medic -> patient: a, b, t
static var guard := {}                        # rat -> the sparker that shields it
static var link_t := 0.0
static var flee := PackedInt32Array()         # way to the gates
static var flee_map := -1
static var seen_wave := -1
# Actor fields reused by these rats: ammo = stolen scrap, thick = trap torn, dash_hit = already hit,
# ult = sparker shield, revive = sparker cut time / thief flee time / sniper sight length
static func reset(g) -> void: flee_map = -1; seen_wave = -1; clear()
static func clear() -> void: blasts.clear(); globs.clear(); acid.clear(); beams.clear(); guard.clear(); link_t = 0; Recruits.clear()
static func inside(g, r: Actor) -> bool: return r.position.x > 14 and r.position.y > 14 and r.position.x < g.MAP.x - 14 and r.position.y < g.MAP.y - 14
static func step(g, dt: float) -> void:
	if g.wave != seen_wave: seen_wave = g.wave; clear()
	Recruits.step(g, dt)
	if g.state != "play": return
	for b in blasts.duplicate():
		b.t -= dt
		if b.t > 0: continue
		blasts.erase(b); g.boom(b.p, BLAST, 70.0, b.src if is_instance_valid(b.src) else null)
		for c in g.cats + g.decoys:
			if not c.down and g.dist(c.position, b.p) < BLAST: g.hurt_cat(c, 24.0, (c.position - b.p).normalized() * 2.5)
		if g.state != "play": return
	for b in globs.duplicate():
		b.t -= dt
		if b.t <= 0:
			globs.erase(b); g.puff(b.p, 3, "smoke", 40, 0.7)
			if acid.size() >= 10: acid.pop_front()
			acid.append({"p": b.p, "r": 36.0, "t": 5.0, "bite": 0.0})
	for a in acid.duplicate():
		a.t -= dt; a.bite -= dt
		for q in g.pools: if g.dist(q.p, a.p) < q.r + a.r * 0.5: a.t = minf(a.t, 0.3)
		if a.t <= 0: acid.erase(a); continue
		if a.bite <= 0:
			for c in g.cats:
				if not c.down and g.dist(c.position, a.p) < a.r: a.bite = 0.5; g.hurt_cat(c, 6.0)
			if g.state != "play": return
	for i in range(beams.size() - 1, -1, -1):
		beams[i].t -= dt
		if beams[i].t <= 0 or not alive(beams[i].a) or not alive(beams[i].b): beams.remove_at(i)
	for r in g.rats:
		if r.kind == "sparker": r.revive -= dt; r.ult = minf(SHIELD, r.ult + dt * 9) if r.revive <= 0 else 0.0
		elif r.kind == "thief" and r.state == "loot" and absf(r.vel.x) > 4: r.face = signf(r.vel.x); r.body.scale.x = absf(r.body.scale.x) * r.face * r.art_face
	link_t -= dt
	if link_t <= 0: link_t = 0.3; relink(g)
	for a in guard.keys():
		var s = guard.get(a)
		if not alive(a) or not alive(s): guard.erase(a); continue
		for c in g.cats:
			if c.down: continue
			var p: Vector2 = Geometry2D.get_closest_point_to_segment(c.position, s.position, a.position)
			if g.dist(p, c.position) < 11 and p.distance_to(s.position) > 14 and p.distance_to(a.position) > 14:
				g.say(s.position + Vector2(0, -44), "Link cut", Color("7ff5e6"), 14); g.play("snap"); unlink(s, 4.0); break
static func alive(a) -> bool: return is_instance_valid(a) and not a.dead
static func unlink(s, t: float) -> void:
	s.revive = t; s.ult = 0
	for a in guard.keys(): if guard[a] == s: guard.erase(a)
static func relink(g) -> void:
	guard.clear()
	for s in g.rats:
		if s.kind != "sparker" or s.revive > 0 or s.stun > 0 or s.ult <= 0: continue
		var n := 0
		for a in g.rats:
			if n >= 4: break
			if a.kind != "sparker" and not a is Boss and not guard.has(a) and g.dist(a.position, s.position) < 120: guard[a] = s; n += 1
static func sight(g, a: Vector2, b: Vector2) -> float:      # share of the way from a to b that is free
	var n := int(a.distance_to(b) / 18.0) + 1
	for i in range(1, n): if g.in_wall(a.lerp(b, float(i) / n)): return float(i) / n
	return 1.0
static func bite(g, r: Actor, tg: Actor, d: float, dir: Vector2, dmg: float) -> Vector2:
	var c := 17.0 + r.radius + tg.radius * 0.4
	if r.state == "bite":
		if r.t <= 0:
			r.state = ""; r.t = 1.0
			if d < c + 8: g.hurt_cat(tg, dmg, dir)
	elif d < c:
		if r.t <= 0: r.state = "bite"; r.t = 0.26; r.push += dir * 60
	else: return g.steer(r, tg.position)
	return Vector2.ZERO
## stay between lo and hi away from the target
static func hold(g, r: Actor, tg: Actor, d: float, dir: Vector2, lo: float, hi: float) -> Vector2:
	if d > hi or not inside(g, r): return g.steer(r, tg.position)
	if d < lo and not g.solid(r.position - dir * 20, r.radius): return -dir
	return Vector2.ZERO
static func tick(g, r: Actor, dt: float, tg: Actor, d: float, dir: Vector2) -> Vector2:
	match r.kind:
		"bomber":
			if r.state == "fuse":
				if r.t <= 0: g.kill(r, null, false); return Vector2.ZERO
				return dir * 0.35
			if d < 46 and inside(g, r): r.state = "fuse"; r.t = FUSE; g.play("click"); return Vector2.ZERO
			return g.steer(r, tg.position)
		"spitter":
			if r.state == "spit":
				if r.t <= 0:
					r.state = ""; r.t = randf_range(2.6, 3.6); g.play("launch", -9)
					var to: Vector2 = tg.position + tg.vel * 0.4
					globs.append({"from": r.position + Vector2(14 * r.face, -20), "p": to if not g.in_wall(to) else tg.position, "t": 0.8})
				return Vector2.ZERO
			if r.t <= 0 and d < 230 and inside(g, r): r.state = "spit"; r.t = 0.4; return Vector2.ZERO
			return hold(g, r, tg, d, dir, 120, 190)
		"brute": return brute(g, r, tg, d, dir)
		"medic": return medic(g, r, tg, d, dir)
		"sparker":
			var near: Actor = null; var bd := 400.0
			for a in g.rats:
				if a.kind == "sparker" or a.kind == "thief": continue
				var q: float = g.dist(a.position, r.position)
				if q < bd: bd = q; near = a
			if near == null: return bite(g, r, tg, d, dir, 9.0)
			if d < 120: return hold(g, r, tg, d, dir, 120, 200)
			return g.steer(r, tg.position) if bd < 90 or not inside(g, r) else (near.position - r.position).normalized()
		"thief": return thief(g, r, dt, tg, d, dir)
		"sniper": return sniper(g, r, tg, d, dir)
	return g.steer(r, tg.position)
static func brute(g, r: Actor, tg: Actor, d: float, dir: Vector2) -> Vector2:
	match r.state:
		"wind":
			if r.t <= 0: r.state = "charge"; r.t = 0.75; r.dash_hit = {}; g.play("dash")
			return Vector2.ZERO
		"charge":
			if r.t <= 0: r.state = ""; r.t = randf_range(2.4, 3.4); return Vector2.ZERO
			if g.solid(r.position + r.aim * (r.radius + 7), 3):
				r.state = "dazed"; r.stun = 2.0; r.push = Vector2.ZERO; r.vel = Vector2.ZERO; g.shake(6); g.play("clang"); g.puff(r.position + r.aim * 18, 6)
				g.say(r.position + Vector2(0, -62), "Dazed", Color("7ff5e6"), 15); return Vector2.ZERO
			r.push = r.aim * 340
			for c in g.cats + g.decoys:
				if not c.down and c not in r.dash_hit and g.dist(c.position, r.position) < r.radius + c.radius + 8: r.dash_hit[c] = 1; g.hurt_cat(c, 26.0, r.aim * 3)
			return r.aim
		"dazed": r.state = ""; r.t = 1.2
	if r.t <= 0 and d > 55 and d < 230 and r.state == "" and inside(g, r) and sight(g, r.position, tg.position) >= 1.0:
		r.state = "wind"; r.t = WIND; r.aim = dir; g.play("horn", -10); return Vector2.ZERO
	return bite(g, r, tg, d, dir, 16.0)
static func medic(g, r: Actor, tg: Actor, d: float, dir: Vector2) -> Vector2:
	var hurt: Actor = null; var low := 0.92; var pals := 0
	for a in g.rats:
		if a == r or a is Boss: continue
		pals += 1
		if a.hp / a.max_hp < low and g.dist(a.position, r.position) < 300: low = a.hp / a.max_hp; hurt = a
	if pals == 0: return bite(g, r, tg, d, dir, 7.0)
	if hurt:
		var q: float = g.dist(hurt.position, r.position)
		if q < 130 and r.t <= 0:
			hurt.hp = minf(hurt.max_hp, hurt.hp + 16 + hurt.max_hp * 0.12); r.t = 1.5; beams.append({"a": r, "b": hurt, "t": 0.5})
			g.say(hurt.position + Vector2(0, -36), "+", HEAL, 16)
		if q > 100 and d > 110: return (hurt.position - r.position).normalized()
	return hold(g, r, tg, d, dir, 130, 180)
static func thief(g, r: Actor, dt: float, tg: Actor, d: float, dir: Vector2) -> Vector2:
	if r.state in ["tip", "hoard"] or r.st.get("ev", "") == "hoard": return Twist.tick(g, r, dt, tg, d, dir)
	if r.state != "loot":
		if d < 25 + r.radius and r.t <= 0:
			var n := mini(int(g.pouch.scrap) / 4, 6); r.t = 1.0
			if n < 1: g.hurt_cat(tg, 6.0, dir); return Vector2.ZERO
			g.pouch.scrap -= n * 4; r.ammo = n; r.state = "loot"; r.revive = 16.0; g.play("pick"); g.say(tg.position + Vector2(0, -56), "-%d scrap" % (n * 4), Color("ff9c86"), 16)
		return g.steer(r, tg.position) if d > 20 else Vector2.ZERO
	r.revive -= dt
	if flee_map != g.here:
		flee_map = g.here; var pts := []
		for q in g.gates: pts.append(q[0])
		flee = g.fill(PackedInt32Array(), pts)
	var out: Vector2 = g.gates[0][0]
	for q in g.gates: if r.position.distance_to(q[0]) < r.position.distance_to(out): out = q[0]
	if r.position.distance_to(out) < 45 or r.revive <= 0 or not inside(g, r):
		g.say(r.position.clamp(Vector2(40, 60), g.MAP - Vector2(40, 40)), "Got away", Color("ff9c86"), 16); g.puff(r.position, 4)
		r.dead = true; g.rats.erase(r); g.total -= 1; r.queue_free(); return Vector2.ZERO
	return g.steer(r, out, flee)
static func eye(r: Actor) -> Vector2: return r.position + Vector2(31 * r.face, -16)
static func sniper(g, r: Actor, tg: Actor, d: float, dir: Vector2) -> Vector2:
	if r.state == "laser" or r.state == "lock":
		var free := sight(g, r.position, r.position + r.aim * 420)
		r.revive = 420 * free
		if r.state == "laser":
			r.aim = (tg.position + Vector2(0, -15) - eye(r)).normalized()
			if sight(g, r.position, tg.position) < 1.0: r.state = ""; r.t = 0.8
			elif r.t <= 0: r.state = "lock"; r.t = 0.35
		elif r.t <= 0:
			r.state = ""; r.t = randf_range(2.6, 3.6); r.push -= r.aim * 60; g.play("shotgun", -3); g.puff(eye(r), 2, "muzzle", 20, 0.8)
			g.bullets.append({"p": eye(r), "v": r.aim * 640, "l": 430.0, "d": 32.0, "by": r, "k": "rat", "o": r.position})
		return Vector2.ZERO
	if d < 310 and r.t <= 0 and inside(g, r) and sight(g, r.position, tg.position) >= 1.0:
		r.state = "laser"; r.t = 1.1; r.revive = 0; r.aim = (tg.position + Vector2(0, -15) - eye(r)).normalized(); return Vector2.ZERO
	return hold(g, r, tg, d, dir, 170, 280) if sight(g, r.position, tg.position) >= 1.0 else g.steer(r, tg.position)
static func on_hurt(g, r: Actor, dmg: float, src: Actor, dir: Vector2, trap: bool) -> float:
	dmg = Recruits.on_hurt(g, r, dmg, dir, trap) * (g.boss.guard(r) if g.boss else 1.0)
	if r.kind == "brute" and trap and not r.thick and r.stun > 0.3 and r.state != "dazed":
		r.thick = true; r.stun = 0.12; g.say(r.position + Vector2(0, -62), "Tears free", Color("ff9c86"), 15); g.play("clang", -4)
	var s = guard.get(r)
	if s != null and alive(s) and s.ult > 0:
		var cut := minf(dmg * 0.75, s.ult); s.ult -= cut; dmg -= cut; g.puff(r.position + Vector2(0, -12), 1, "muzzle", 20, 0.35)
		if s.ult <= 0: unlink(s, 3.0); g.play("clang", -6)
	return dmg
static func on_death(g, r: Actor, src: Actor) -> void:
	guard.erase(r); Recruits.on_death(g, r)
	match r.kind:
		"bomber": blasts.append({"p": r.position, "t": 0.09, "src": src})
		"thief": if r.ammo > 0: g.drop("scrap", r.position, r.ammo); r.ammo = 0
		"sparker": unlink(r, 9.0)
static func draw_ground(g, c: CanvasItem) -> void:
	if g.state != "play": return
	Recruits.draw_ground(g, c)
	Ink.run(c)
	for a in acid:
		var k: float = minf(1, a.t); g.oval(c, a.p, a.r, Color(0.35, 0.45, 0.05, 0.55 * k)); g.oval(c, a.p, a.r * 0.72, Color(ACID, 0.4 * k)); g.oval(c, a.p, a.r, Color(ACID, 0.9 * k), 1.6)
	for b in globs: g.oval(c, b.p, 36, Color(RED, 0.2)); g.oval(c, b.p, 36 * (1 - b.t / 0.8), Color(RED, 0.25)); g.oval(c, b.p, 36, EDGE, 1.5)
	Ink.stop()
	for r in g.rats:
		if r.state == "fuse": var k := 1 - clampf(r.t / FUSE, 0, 1); g.oval(c, r.position, BLAST, Color(RED, 0.2)); g.oval(c, r.position, BLAST * k, Color(RED, 0.28)); g.oval(c, r.position, BLAST, EDGE, 1.6)
		elif r.state == "wind":
			var k := 1 - clampf(r.t / WIND, 0, 1); var n: Vector2 = r.aim.orthogonal() * r.radius; var e: Vector2 = r.position + r.aim * LANE; var m: Vector2 = r.position + r.aim * LANE * k
			c.draw_primitive(PackedVector2Array([r.position + n, e + n, e - n, r.position - n]), [Color(RED, 0.2)], [])
			if k > 0.02: c.draw_primitive(PackedVector2Array([r.position + n, m + n, m - n, r.position - n]), [Color(RED, 0.25)], [])
			c.draw_line(r.position + n, e + n, EDGE, 1.5); c.draw_line(r.position - n, e - n, EDGE, 1.5); c.draw_line(e + n, e - n, EDGE, 1.5)
	for a in guard: if alive(a): g.oval(c, a.position, a.radius + 6, Color(VOLT, 0.75), 1.4)
static func draw_top(g, c: CanvasItem) -> void:
	if g.state != "play": return
	Recruits.draw_top(g, c)
	var up := Vector2(0, -13)
	for a in guard:
		var s = guard[a]
		if not alive(a) or not alive(s): continue
		var p: Vector2 = s.position + Vector2(0, -24); var q: Vector2 = a.position + up; var n := (q - p).normalized().orthogonal() * sin(g.run_time * 37 + a.position.x) * 6; var m := (p + q) / 2 + n
		c.draw_line(p, m, Color(VOLT, 0.85), 1.6); c.draw_line(m, q, Color(VOLT, 0.85), 1.6)
	for b in beams:
		if alive(b.a) and alive(b.b): var k: float = b.t / 0.5; c.draw_line(b.a.position + up, b.b.position + up, Color(HEAL, 0.35 * k), 6); c.draw_line(b.a.position + up, b.b.position + up, Color(1, 1, 0.9, 0.9 * k), 1.6)
	for b in globs: var k: float = 1 - b.t / 0.8; var p: Vector2 = b.from.lerp(b.p, k) + Vector2(0, -sin(k * PI) * 60); c.draw_circle(p, 6, Color("4f5f14")); c.draw_circle(p, 4.4, ACID)
	for r in g.rats:
		if r.kind != "sniper" or r.revive <= 0: continue
		if r.state == "laser": c.draw_line(eye(r), eye(r) + r.aim * r.revive, Color(RED, 0.75), 1.4)
		elif r.state == "lock": c.draw_line(eye(r), eye(r) + r.aim * r.revive, Color(RED, 0.5), 5); c.draw_line(eye(r), eye(r) + r.aim * r.revive, EDGE, 1.6)
