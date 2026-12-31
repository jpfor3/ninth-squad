class_name Quirk
## One habit per cat that changes how you move. Sonjimon has hers already (Skill.BUZZ and calm() in main.gd).
## What a habit remembers lives in Actor.quirk. Players together compute the same fight, so nothing here may use Time or the looks dice.
static var mode := 2          # for the bots' comparisons, --quirk=0: the old passives, 1: bots do not know their habit
static var strips: Array[Dictionary] = []      # Sable's clean ground
static var n := {}            # how often each habit did something, for the bots' report
static func arg(a: String) -> void: if a.begins_with("--quirk="): mode = int(a.substr(8))
static func live(_k: String) -> bool: return mode > 0
static func on(c, k: String) -> bool: return mode > 0 and is_instance_valid(c) and c.kind == k
static func clever(c: Actor, k: String) -> bool: return mode > 1 and c.bot and c.kind == k
static func note(k: String, v := 1.0) -> void: n[k] = n.get(k, 0.0) + v
static func reset() -> void: strips.clear()
# ---------------------------------------------------------------- Rook: two close kills in a row load a shove
const CLOSE := 95.0
const ROW := 4.0
const SHOVE := 65.0
static func on_kill(g, src, r: Actor, trap: bool) -> void:
	if trap or not on(src, "rook") or src.down or g.dist(src.position, r.position) >= CLOSE: return
	var q: Dictionary = src.quirk; q.row = q.get("row", 0) + 1 if q.get("row_t", 0.0) > 0 else 1; q.row_t = ROW
	if q.row >= 2 and not q.get("loaded", false): q.row = 0; q.loaded = true; g.play("reload", -6)
static func shove(g, c: Actor) -> void:
	c.quirk.loaded = false; note("rook"); g.shake(4); Signature.ring(c.position + c.aim * 60, 70, Color("ffb35a"))
	for r in g.rats.duplicate():
		var d: Vector2 = r.position - c.position; if r is Boss or g.dist(r.position, c.position) > 135 or absf(c.aim.angle_to(d)) > 0.75: continue
		g.hurt_rat(r, SHOVE * g.power(c), c, d.normalized(), 430)
# ---------------------------------------------------------------- Boulder: a shield that breaks bursts
const READY := 18.0
const BURST := 45.0
const BUILD := 7.0            # shield per second while he stands still
const PAUSE := 5.0            # and how long nothing builds after a burst
static func bunker() -> float: return 260.0 if mode else 420.0      # what the wall of his ultimate holds
static func tired(c: Actor) -> bool: return c.quirk.get("pause", 0.0) > 0
static func broke(g, c: Actor) -> void:
	if not on(c, "boulder") or not c.quirk.get("full", false): return
	c.quirk.full = false; c.quirk.pause = PAUSE; note("boulder"); g.shake(5); g.puff(c.position, 8, "smoke", 120); Signature.ring(c.position, 120, Color("ffcf7a"))
	for r in g.rats.duplicate():
		if r is Boss or g.dist(r.position, c.position) > 120: continue
		r.stun = maxf(r.stun, 0.5); g.hurt_rat(r, BURST * g.power(c), c, (r.position - c.position).normalized(), 430)
# ---------------------------------------------------------------- Ash: a dash past rats reloads and speeds her up
const PASS := 0.1             # faster by this much for every rat
const MOST := 5
const SURGE := 4.0
const REFILL := 0.2           # share of the magazine for every rat
static func brush(g, c: Actor) -> void:
	if not on(c, "ash"): return
	var q: Dictionary = c.quirk
	for r in g.rats:
		if q.get("passed", {}).has(r) or g.dist(r.position, c.position) > 34 + r.radius: continue
		q.passed[r] = 1; q.surge = mini(MOST, q.get("surge", 0) + 1); q.surge_t = SURGE; c.ammo = mini(c.mag, c.ammo + ceili(c.mag * REFILL)); note("ash")
		if c.ammo >= c.mag * 0.4: c.reload = 0.0
static func dashed(c: Actor) -> void: c.quirk.passed = {}
static func pace(c: Actor) -> float: return 1.0 + PASS * c.quirk.get("surge", 0) if on(c, "ash") else 1.0
# ---------------------------------------------------------------- Vesper: a second without a shot, and the next one hits harder
const HOLD := 1.0
const HARD := 1.5
const LONG := 0.3             # fast guns: every shot this soon after the first one
static func held(c: Actor) -> bool: return on(c, "vesper") and c.quirk.get("calm", 0.0) >= HOLD
static func shot(g, c: Actor) -> float:
	if on(c, "rook") and c.quirk.get("loaded", false): shove(g, c)
	if not on(c, "vesper"): return 1.0
	if held(c): c.quirk.hard_t = LONG; note("vesper")
	c.quirk.calm = 0.0; return HARD if c.quirk.get("hard_t", 0.0) > 0 else 1.0
static func hard(c: Actor) -> bool: return on(c, "vesper") and c.quirk.get("hard_t", 0.0) > 0
## the rail of a held shot is wider, and harder with every rat it went through
static func through(c: Actor, i: int) -> float: return 1.0 + 0.25 * mini(i, 6) if hard(c) else 1.0
static func wide(c: Actor) -> float: return 9.0 if hard(c) else 0.0
# ---------------------------------------------------------------- Sable: a dash leaves clean ground
const CURE := 2.0
const STAY := 3.0
const WIDE := 40.0
static func inside(g, p: Vector2) -> bool: return strips.any(func(s): return g.dist(s.p, p) < WIDE)
static func step(g, dt: float) -> void:
	for s in strips: s.t -= dt
	if strips: strips = strips.filter(func(s): return s.t > 0)
	if strips.is_empty(): return
	for a in g.cats: if not a.down and inside(g, a.position): a.hp = minf(a.max_hp, a.hp + dt * CURE); note("sable", dt)
	for r in g.rats: if not r is Boss and inside(g, r.position): r.slow = maxf(r.slow, 0.25)
# ---------------------------------------------------------------- Flint: his traps set each other off, and the ones that last end with a bang
const NEAR := 95.0
const BANG := 70.0
static func chain(g, t: Dictionary) -> void:
	if not on(t.by, "flint"): return
	for o in g.traps:
		if o.st == "armed" and o.fly <= 0 and o.by == t.by and g.dist(o.p, t.p) < (140.0 if "Domino" in g.owned else NEAR):
			o.chain = t.get("chain", 0) + 1; o.k *= 1.0 + 0.25 * mini(o.chain, 3); g.spring(o, null); o.t = 0.22; note("flint")
static func ran_out(g, t: Dictionary) -> void:
	if t.kind != "cheese" and on(t.by, "flint"): note("flint"); g.boom(t.p, 62, BANG * Arsenal.power(g, t), t.by, true)
# ---------------------------------------------------------------- every tick
static func tick(g, c: Actor, dt: float) -> void:
	if mode == 0: return
	var q: Dictionary = c.quirk
	match c.kind:
		"rook":
			q.row_t = q.get("row_t", 0.0) - dt
			if c.down: q.loaded = false
		"boulder":
			q.pause = q.get("pause", 0.0) - dt
			if c.shield >= READY: q.full = true
		"ash":
			q.surge_t = q.get("surge_t", 0.0) - dt
			if q.surge_t <= 0: q.surge = 0
			if c.dash_t > 0: brush(g, c)
		"vesper": q.calm = q.get("calm", 0.0) + dt; q.hard_t = q.get("hard_t", 0.0) - dt
		"sable": if c.dash_t > 0 and (q.get("spot", Vector2.INF) as Vector2).distance_to(c.position) > 26: q.spot = c.position; strips.append({"p": c.position, "t": STAY})
# ---------------------------------------------------------------- bots know their cat
static func think(g, c: Actor, go: Vector2) -> void:
	if mode < 2 or c.dash_cd > 0 or go.length() > 2.5: return      # stepping out of a warning comes first
	if c.kind == "sable" and g.run_time > c.quirk.get("next", 0.0):
		for a in g.cats: if not a.down and a.hp < a.max_hp * 0.5 and g.dist(a.position, c.position) < 150 and not inside(g, a.position): c.quirk.next = g.run_time + 6; g.dash(c, a.position - c.position if a != c else go if go != Vector2.ZERO else -c.aim); return
	if c.kind == "ash" and c.hp > c.max_hp * 0.55 and g.rats_in(c.position, 110) >= 3:
		var r: Actor = g.near_rat(c.position, 110); if r and not r is Boss: g.dash(c, r.position - c.position)
## a partner opens fire later than a player could, or long guns would win every fight alone
const EYE := 230.0
const ROOM := 100.0           # and keeps no more distance than this
## only in the endless mode: the missions are made for a partner with a long gun
static func near(g, c: Actor) -> bool: return mode > 0 and Story.now.is_empty() and Orders.mate(g, c)
static func eye(g, c: Actor) -> float: return EYE if near(g, c) else 9999.0
static func room(g, c: Actor) -> float: return ROOM if near(g, c) else 9999.0
## Vesper's bot waits for the held shot while nobody is close
static func waits(g, c: Actor) -> bool: return clever(c, "vesper") and Arsenal.base(c.gun) == "railgun" and not held(c) and g.rats_in(c.position, 110) == 0
static func place(g, c: Actor) -> Vector2:
	if clever(c, "flint"):
		for t in g.traps: if t.by == c and t.st == "armed" and g.dist(t.p, c.position) < 130: return t.p + (c.position - t.p).limit_length(58)
	return c.position
static func eager(g, c: Actor) -> bool: return clever(c, "flint") and c.traps > 1 and g.rats_in(c.position, 170) >= 2 and randf() < 0.03
# ---------------------------------------------------------------- signs on the ground
static func draw(g, c: CanvasItem) -> void:
	for s in strips: g.oval(c, s.p, WIDE, Color(0.66, 0.93, 0.52, 0.10 * minf(1, s.t))); g.oval(c, s.p, WIDE * 0.72, Color(0.66, 0.93, 0.52, 0.10 * minf(1, s.t)))
	for a in g.cats:
		if a.down: continue
		if on(a, "rook") and a.quirk.get("loaded", false): g.oval(c, a.position, 19, Color("ffb35a"), 2.5)
		if on(a, "boulder") and a.quirk.get("full", false) and a.shield > 0: g.oval(c, a.position, 19, Color(1, 0.81, 0.48, 0.7), 2)
		if held(a): g.oval(c, a.position, 19, Color("7ff5e6"), 2.5)
		if on(a, "ash") and a.quirk.get("surge", 0) > 0: g.oval(c, a.position, 19, Color("ff7a3c"), 2.5, -PI / 2, -PI / 2 + TAU * a.quirk.surge / MOST)
