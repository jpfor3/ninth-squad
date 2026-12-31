class_name Quirk
## One habit per cat that changes how you move. PROTOTYPE: --quirk=0 the old passives, 1 the new ones, 2 the new ones and bots that know how to use them, 3 the same but Sable's ground does nothing (to measure what the extra dashes alone do).
static var mode := 0
static var strips: Array[Dictionary] = []      # Sable's clean ground
static var n := {}                             # how often each habit did something, for the bots' report
static func arg(a: String) -> void:
	if a.begins_with("--quirk="): mode = int(a.substr(8))
	if a.begins_with("--only="): only = a.substr(7)
static var only := ""                          # --only=ash: just this cat has the new habit
static func live(k: String) -> bool: return mode > 0 and only in ["", k]
static func on(c, k: String) -> bool: return is_instance_valid(c) and c.kind == k and live(k)
static func clever(c: Actor, k: String) -> bool: return mode > 1 and c.bot and on(c, k)
static func note(k: String, v := 1.0) -> void: n[k] = n.get(k, 0.0) + v
static func reset() -> void: strips.clear(); n.clear()
# ---------------------------------------------------------------- Rook: two close kills in a row load a shove
const CLOSE := 95.0
const ROW := 3.0
static func on_kill(g, src, r: Actor, trap: bool) -> void:
	if trap or not on(src, "rook") or g.dist(src.position, r.position) >= CLOSE: return
	src.quirk.row = src.quirk.get("row", 0) + 1 if src.quirk.get("row_t", 0.0) > 0 else 1; src.quirk.row_t = ROW
	if src.quirk.row >= 2: src.quirk.row = 0; src.quirk.loaded = true
static func shove(g, c: Actor) -> void:
	c.quirk.loaded = false; note("rook"); g.shake(4)
	for r in g.rats.duplicate():
		var d: Vector2 = r.position - c.position; if r is Boss or g.dist(r.position, c.position) > 135 or absf(c.aim.angle_to(d)) > 0.75: continue
		note("rook_rats"); g.hurt_rat(r, 40.0 * g.power(c), c, d.normalized(), 430)
# ---------------------------------------------------------------- Boulder: a full shield that breaks bursts
const READY := 30.0
static func broke(g, c: Actor) -> void:
	if not on(c, "boulder") or not c.quirk.get("full", false): return
	c.quirk.full = false; note("boulder"); g.shake(5); g.puff(c.position, 8, "smoke", 120)
	for r in g.rats.duplicate():
		if r is Boss or g.dist(r.position, c.position) > 120: continue
		note("boulder_rats"); r.stun = maxf(r.stun, 0.5); g.hurt_rat(r, 45.0 * g.power(c), c, (r.position - c.position).normalized(), 430)
# ---------------------------------------------------------------- Sonjimon: faster the longer she keeps moving. (Changing targets would do nothing for players with auto aim.)
const STACK := 5.0
static func roam(c: Actor, dt: float) -> void: c.quirk.stack = clampf(c.quirk.get("stack", 0.0) + dt * (1.2 if not Skill.still(c) else -4.0), 0, STACK)
# ---------------------------------------------------------------- pace of fire
static func pace(g, c: Actor, was: float) -> float:
	if on(c, "sonjimon"): return 1.3 + 0.13 * c.quirk.get("stack", 0)
	if on(c, "ash"): return 1.1 + minf(0.8, 0.08 * g.rats_in(c.position, Skill.TIGHT))
	return was
# ---------------------------------------------------------------- every shot: a factor for its damage
static func shot(g, c: Actor) -> float:
	c.quirk.fire_t = 0.25
	if on(c, "rook") and c.quirk.get("loaded", false): shove(g, c)
	c.quirk.steady = on(c, "vesper") and c.quirk.get("still", 0.0) >= 1.0
	if c.quirk.steady: c.quirk.still = 0.0; note("vesper"); return 1.5
	return 1.0
## Vesper's steady shot: wider, and harder with every rat it went through
static func through(c: Actor, i: int) -> float:
	if not on(c, "vesper") or not c.quirk.get("steady", false): return 1.0
	note("vesper_rats"); return 1.0 + 0.25 * mini(i, 6)
static func wide(c: Actor) -> float: return 9.0 if on(c, "vesper") and c.quirk.get("steady", false) else 0.0
# ---------------------------------------------------------------- Sable: a dash leaves clean ground
static func inside(g, p: Vector2) -> bool: return strips.any(func(s): return g.dist(s.p, p) < 46)
static func step(g, dt: float) -> void:
	for s in strips: s.t -= dt
	if strips: strips = strips.filter(func(s): return s.t > 0)
	if strips.is_empty(): return
	for a in g.cats: if not a.down and inside(g, a.position): var h: float = minf(a.max_hp - a.hp, dt * 3.0) if mode != 3 else 0.0; a.hp += h; note("sable_hp", h)
	if mode != 3:
		for r in g.rats: if inside(g, r.position): r.slow = maxf(r.slow, 0.25)
# ---------------------------------------------------------------- Flint: traps close together set each other off
static func chain(g, t: Dictionary) -> void:
	if not on(t.by, "flint"): return
	for o in g.traps:
		if o.st == "armed" and o.fly <= 0 and o.by == t.by and g.dist(o.p, t.p) < 95:
			o.chain = t.get("chain", 0) + 1; o.k *= 1.0 + 0.25 * mini(o.chain, 3); g.spring(o, null); o.t = 0.22; note("flint")
# ---------------------------------------------------------------- every tick
static func tick(g, c: Actor, dt: float) -> void:
	if not live(c.kind): return
	var q: Dictionary = c.quirk
	for k in ["row_t", "fire_t"]: q[k] = q.get(k, 0.0) - dt
	if c.kind == "sonjimon": roam(c, dt)
	q.still = q.get("still", 0.0) + dt if Skill.still(c) else 0.0
	if c.shield >= READY: q.full = true
	if c.kind == "sonjimon": note("sonjimon_t", dt); note("sonjimon", dt * q.stack)
	if c.kind == "ash":
		var near: int = g.rats_in(c.position, Skill.TIGHT)
		if q.fire_t > 0 and near >= 3 and c.over <= 0: q.heat = q.get("heat", 0.0) + dt * (0.08 + 0.02 * near)
		else: q.heat = maxf(0, q.get("heat", 0.0) - dt * 0.4)
		if q.heat >= 1: q.heat = 0.0; c.cool = 1.0; note("ash"); g.say(c.position + Vector2(0, -56), "Too hot", Color("ff9c86"), 15)
	if c.kind == "sable" and c.dash_t > 0 and (q.get("spot", Vector2.INF) as Vector2).distance_to(c.position) > 26:
		q.spot = c.position; strips.append({"p": c.position, "t": 4.0}); note("sable")
# ---------------------------------------------------------------- bots that know their cat
static func think(g, c: Actor, go: Vector2) -> Vector2:
	if mode < 2 or not live(c.kind) or go.length() > 2.5: return go      # stepping out of a warning comes first
	var r: Actor = g.near_rat(c.position, 400); var d: float = g.dist(r.position, c.position) if r else 999.0
	match c.kind:
		"rook": if r and d < 150 and d > 60 and c.hp > c.max_hp * 0.45: go += (r.position - c.position).normalized() * 0.8
		"boulder": if r and d < 200 and c.shield > 8 and c.hp > c.max_hp * 0.35: go *= 0.0
		"vesper": if r and d > 190 and d < 380: go *= 0.0
		"ash": if c.quirk.get("heat", 0.0) > 0.7 and r: go += (c.position - r.position).normalized() * 1.5
		"sable":
			if c.dash_cd <= 0:
				for a in g.cats: if not a.down and a.hp < a.max_hp * 0.65 and g.dist(a.position, c.position) < 150 and not inside(g, a.position): g.dash(c, a.position - c.position if a != c else go if go != Vector2.ZERO else -c.aim); break
	return go
static func place(g, c: Actor) -> Vector2:
	if clever(c, "flint"):
		for t in g.traps: if t.by == c and t.st == "armed" and g.dist(t.p, c.position) < 130: return t.p + (c.position - t.p).limit_length(58)
	return c.position
static func eager(g, c: Actor) -> bool: return clever(c, "flint") and c.traps > 1 and g.rats_in(c.position, 170) >= 2 and randf() < 0.03
