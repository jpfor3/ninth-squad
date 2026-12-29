class_name Signature
## Seven guns that only their own cat can use: the cat's normal gun with one trick. Unlocked in the side jobs, see content/jobs.gd.
## Who may hold one is decided in Arsenal.fit(). What a trick remembers lives in mem and is forgotten with every wave, run and change of gun.
const COL := {"last_word": Color("ffb35a"), "eleven_days": Color("ff8a5a"), "slow_sunday": Color("cdf3ff"), "night_shift": Color("ff7a3c"), "house_call": Color("a8ec84"), "number_nine": Color("ffe04a"), "cold_case": Color("7ff5e6")}
const THROW := 440.0       # Last Word: push of the last shell
const HARD := 2.0          # and how much harder its pellets hit
const SPLIT := 3           # Eleven Days: every third rocket
const SMALL := 0.4        # damage of a small rocket, as a share of the big one
const DOZE := 3.0          # Slow Sunday: seconds of sleep
const DREAM := 1.5         # and how much harder everything hits them until they wake
const BESIDE := 80.0      # and how close the next ones have to be
const HEAT := 0.5          # Night Shift: this much faster at the most
const WARM := 1.5          # seconds until then
const CARE := 3.0          # House Call: health per second at the most
const NINE := 9            # Number Nine
const BLAST := 13.0
static var mem := {}
static var small: Array[Dictionary] = []     # rockets of the split, on their way down
static var rings: Array[Dictionary] = []
static func reset() -> void: mem.clear(); small.clear(); rings.clear()
static func mine(c) -> bool: return is_instance_valid(c) and Arsenal.GUNS.has(c.gun) and Arsenal.GUNS[c.gun].get("own", "") == c.kind
static func has(c, k: String) -> bool: return mine(c) and c.gun == k
static func of(g, c: Actor) -> Dictionary:
	var i := c.get_instance_id(); var q: Dictionary = mem.get(i, {})
	if q.is_empty() or q.gun != c.gun or q.wave != g.wave: q = {"gun": c.gun, "wave": g.wave, "n": 0, "heat": 0.0, "back": 0, "done": false, "bank": CARE, "sum": 0.0, "to": null, "link": 0.0}; mem[i] = q
	return q
static func tell(g, c: Actor, s: String) -> void: if c == g.me: g.say(c.position + Vector2(0, -60), s, COL[c.gun], 15)
static func ring(p: Vector2, r: float, col: Color) -> void: if rings.size() < 24: rings.append({"p": p, "r": r, "c": col, "t": 0.0})
# ---------------------------------------------------------------- hooks
## Empty Chamber counts once per magazine, also when rounds come back
static func last(g, c: Actor) -> bool: return not (has(c, "cold_case") and of(g, c).done)
## after every shot of one of these guns, before an empty magazine starts to reload
static func fired(g, c: Actor, m: Vector2, final: bool, was: float) -> void:
	if not mine(c): return
	var q := of(g, c); q.n += 1
	match c.gun:
		"last_word":
			if final: shell(g, c, m)
		"eleven_days": if q.n % SPLIT == 0: g.bullets[-1]["sig"] = "split"
		"number_nine":
			if q.n % NINE == 0: g.bullets[-1]["sig"] = "nine"; g.parts.append({"p": m + c.aim * 15, "v": Vector2.ZERO, "t": 0.0, "l": 0.12, "n": "muzzle", "k": 2.0}); g.play("number_nine", -5)
		"night_shift":      # the pace of the normal gun in whole frames, then faster by the heat; the rest of a frame is not lost
			var dt: float = q.get("dt", 0.016); c.cool = (c.cool if Team.on else ceilf(c.cool / dt - 0.001) * dt) / (1 + HEAT * q.heat) + (clampf(was, -dt, 0) if q.heat > 0 else 0.0)
		"cold_case":      # after a kill the next round is up a little sooner
			if final: q.done = true
			if q.get("quick", false): c.cool *= 0.85; q.quick = false
## Last Word: twice as many pellets over twice the width, and every rat it hits flies back
static func shell(g, c: Actor, m: Vector2) -> void:
	var seen := {}; var all: Array = g.bullets.slice(-8); var d: float = 14.0 * g.power(c)      # Empty Chamber only triples the normal pellets
	for i in 8: var b := {"p": m, "l": 165.0, "d": d, "by": c, "k": "pellet", "o": c.position}; g.bullets.append(b); all.append(b)
	for i in 16:
		var b: Dictionary = all[i]; var at: float = i * 2 if i < 8 else (i - 8) * 2 + 1      # normal and extra pellets take turns
		b.v = c.aim.rotated((at - 7.5) * 0.068 + randf_range(-0.03, 0.03)) * randf_range(560, 640); b["sig"] = "throw"; b["seen"] = seen; b.d *= HARD
	g.parts.append({"p": m + c.aim * 26, "v": Vector2.ZERO, "t": 0.0, "l": 0.14, "n": "muzzle", "k": 2.8}); g.play("last_word", -5); tell(g, c, "Last word"); c.push -= c.aim * 40
## a marked bullet touches a rat
static func touch(b: Dictionary, r: Actor) -> void:
	if b.sig != "throw" or r is Boss or b.seen.has(r): return
	b.seen[r] = 1; r.push += b.v.normalized() * THROW * (0.4 if Gear.heavy(r) or r.kind == "shield" else 1.0)
## a marked bullet is gone: it hit something or flew its whole way
static func land(g, b: Dictionary) -> void:
	var p: Vector2 = b.p + Vector2(0, 12)
	match b.sig:
		"nine": if is_instance_valid(b.by): ring(p, 50, COL.number_nine); burst(g, p, 50, BLAST * g.power(b.by), b.by, 0.34, 1.0)
		"split": split(g, p, b)
## what these guns blow up themselves never counts as a shot, so nothing sets itself off again
static func burst(g, p: Vector2, r: float, d: float, by: Actor, el: float, crit: float) -> void:
	var k: int = g.kills; g.boom(p, r, d, by)
	for a in g.rats: if not a is Boss and g.dist(a.position, p) < r + a.radius: a.push = (a.position - by.position).normalized() * a.push.length()      # away from the cat, never into its arms
	if g.core: for a in g.rats.duplicate(): if g.dist(a.position, p) < r: Elements.apply(g, a, g.core, by, el)
	if g.kills > k: Arsenal.night(by, crit)
## Eleven Days: three small rockets, first to rats the big one did not reach, the others close around it
static func split(g, p: Vector2, b: Dictionary) -> void:
	var to: Array = []; var from := p
	for i in 10: if g.in_wall(from): from -= b.v.normalized() * 4
	for r in g.rats:
		var d: float = g.dist(r.position, p)
		if to.size() < SPLIT and not r is Boss and d > 62 and d < 125 and not to.any(func(q): return g.dist(q, r.position) < 40) and g.clear_shot(from, r.position): to.append(r.position)
	for i in SPLIT - to.size(): var q: Vector2 = from + Vector2.from_angle(b.v.angle() + TAU * i / SPLIT) * Vector2(38, 27); to.append(from if g.in_wall(q) else q)
	g.play("eleven_days", -7)
	for q in to: small.append({"a": from, "b": q, "t": 0.0, "l": randf_range(0.36, 0.48), "d": b.d * SMALL, "by": b.by, "crit": b.get("crit", 1.0)})
## Slow Sunday: a small rat falls asleep. Elites, brutes and bosses never do
static func doze(c: Actor, r: Actor) -> void:
	r.nap = maxf(r.nap, DOZE * (1.5 if Skill.on(c, "sleep") else 1.0)); r.stun = maxf(r.stun, r.nap); r.t = maxf(r.t, r.nap + 0.5); r.vel = Vector2.ZERO; r.set_meta("sunday", 1); ring(r.position, 26, COL.slow_sunday)
## Night Shift sounds rougher once it is warm
static func voice(g, c: Actor, n: String) -> String: return "night_shift" if has(c, "night_shift") and of(g, c).heat > 0.6 else n
static func dream(r: Actor) -> float: return DREAM if r.nap > 0 and r.has_meta("sunday") else 1.0
## the hook lands: the four nearest small rats beside it nod off, also when the hooked one dies
static func lull(g, c: Actor, got: Actor) -> void:
	if not has(c, "slow_sunday"): return
	var by: Array = g.rats.filter(func(r): return r != got and not r.dead and not Gear.heavy(r) and r.nap <= 0 and g.dist(r.position, got.position) < BESIDE)
	by.sort_custom(func(a, b): return g.dist(a.position, got.position) < g.dist(b.position, got.position))
	for r in by.slice(0, 4): doze(c, r)
	if by: g.play("slow_sunday", -8, 0.3)
## auto aim leaves sleepers for last
static func later(c: Actor, r: Actor) -> float: return 400.0 if r.nap > 0.3 and has(c, "slow_sunday") else 0.0
## her hook flies over sleepers while somebody in reach is awake
static func over(g, c: Actor) -> bool: return has(c, "slow_sunday") and g.rats.any(func(r): return r.nap <= 0.3 and g.dist(r.position, c.position) < 250)
## the rope lets go of a small rat at her feet
static func let_go(h: Dictionary) -> void: if has(h.by, "slow_sunday") and Gear.alive(h.r) and not Gear.heavy(h.r): doze(h.by, h.r)
## House Call: whoever needs it most, no matter how far away. Nobody hurt: a thin shield for the partner
static func care(g, c: Actor, hits: int) -> void:
	if hits < 1 or not has(c, "house_call"): return
	var q := of(g, c); var a: Actor = null; var low := 1.0
	for o in g.cats: if not o.down and o.hp / o.max_hp < low: low = o.hp / o.max_hp; a = o
	var n: float = minf(q.bank, 0.35 * hits); var k := 2.0 if Skill.on(c, "doctor") else 1.0; var guard := a == null
	if guard:
		var most := 30.0 if Skill.on(c, "over") else 15.0
		for o in g.cats: if o != c and not o.down and o.shield < most: a = o; most = o.shield
		if a == null: return      # nothing to do: the healing is kept
		a.shield = minf(30.0 if Skill.on(c, "over") else 15.0, a.shield + n * k)
	else: a.hp = minf(a.max_hp, a.hp + n * k)
	q.bank -= n; q.to = a; q.link = 0.2; q.sum += n * k
	if q.sum >= 5: q.sum -= 5; g.play("house_call", -13, 0.35); g.say(a.position + Vector2(0, -50), "Shield" if guard else "+5", COL.house_call, 15); ring(a.position, 22, COL.house_call)
## Cold Case: one round per shot, and every round of a magazine only once
static func back(g, c: Actor, killed: bool) -> void:
	if not killed or not has(c, "cold_case") or c.over > 0: return
	var q := of(g, c); if q.back >= c.mag or c.ammo >= c.mag: return
	q.back += 1; c.ammo += 1; q.quick = true; q.link = 0.35; g.play("cold_case", -8); ring(c.position, 26, COL.cold_case); tell(g, c, "Round back")
static func step(g, dt: float) -> void:
	for c in g.cats:
		if not mine(c): continue
		var q := of(g, c); q.dt = dt; q.link -= dt
		if c.reload > 0: q.back = 0; q.done = false
		if c.gun == "house_call": q.bank = minf(CARE, q.bank + CARE * dt)
		elif c.gun == "night_shift": q.heat = clampf(q.heat + (dt / WARM if c.cool > -0.1 and c.reload <= 0 and c.ammo > 0 and not c.down and q.n > 0 else -dt / 0.25), 0, 1)
	for r in rings: r.t += dt / 0.4
	if rings: rings = rings.filter(func(r): return r.t < 1)
	for s in small.duplicate():
		s.t += dt; if s.t < s.l: continue
		small.erase(s); if is_instance_valid(s.by): burst(g, s.b, 42, s.d, s.by, 0.4, s.crit)
		if g.state != "play": return
# ---------------------------------------------------------------- drawing
## how far the counter of this gun is, 0 to 1; 1 means the next shot is the special one
static func share(g, c: Actor) -> float:
	var q := of(g, c)
	match c.gun:
		"last_word": return 1.0 if c.ammo == 1 and c.reload <= 0 else 0.0
		"eleven_days": return (q.n % SPLIT) / float(SPLIT - 1)
		"number_nine": return (q.n % NINE) / float(NINE - 1)
		"night_shift": return q.heat
	return 0.0
static func draw_ground(g, c: CanvasItem) -> void:
	for r in rings: g.oval(c, r.p, r.r * (0.5 + 0.5 * r.t), Color(r.c, 0.9 * (1 - r.t)), 2.6)
	for a in g.cats:
		if a.down or not mine(a): continue
		var f := share(g, a); if f <= 0: continue
		var col: Color = COL[a.gun]; g.oval(c, a.position, 19, Color(0.04, 0.07, 0.08, 0.55), 4.5); g.oval(c, a.position, 19, Color(col, 0.95 if f >= 1 else 0.7), 3.0 if f >= 1 else 2.2, -PI / 2, -PI / 2 + TAU * f)
static func draw_top(g, c: CanvasItem) -> void:
	for a in g.cats:
		if a.down or not mine(a): continue
		var q := of(g, a); var col: Color = COL[a.gun]; var m: Vector2 = g.muzzle(a); var f := share(g, a); var hot: float = f if a.gun == "night_shift" else 1.0 if f >= 1 else clampf(q.link * 3, 0, 1) if a.gun == "cold_case" else 0.0
		if hot > 0: var s := 1 + 0.15 * sin(g.run_time * 16); c.draw_circle(m, 9 * hot * s, Color(col, 0.3 * hot)); c.draw_circle(m, 4 * hot * s, Color(col.lerp(Color.WHITE, 0.4), 0.85 * hot))
		if a.gun == "house_call" and q.link > 0 and is_instance_valid(q.to) and q.to != a:
			var e: Vector2 = q.to.position + Vector2(0, -16); c.draw_line(m, e, Color(col, 0.18), 6, true); c.draw_line(m, e, Color(col, 0.7), 1.8, true)
			for i in 3: c.draw_circle(m.lerp(e, fmod(g.run_time * 1.6 + i / 3.0, 1.0)), 3.2, Color(col.lerp(Color.WHITE, 0.4), 0.9))
	for b in g.bullets:
		if not b.has("sig"): continue
		var big: bool = b.sig != "throw"; var col: Color = COL[{"throw": "last_word", "nine": "number_nine", "split": "eleven_days"}[b.sig]]
		c.draw_line(b.p - b.v.normalized() * (18 if big else 12), b.p, Color(col, 0.85), 4.5 if big else 3.2, true); if big: c.draw_circle(b.p, 7, Color(col, 0.35)); c.draw_circle(b.p, 3.6, Color.WHITE.lerp(col, 0.3))
	for s in small:
		var u: float = clampf(s.t / s.l, 0, 1); var p: Vector2 = s.a.lerp(s.b, u) + Vector2(0, -sin(u * PI) * 46 - 4); var v: Vector2 = (s.b - s.a) / s.l + Vector2(0, -cos(u * PI) * 46 * PI / s.l); var n := v.normalized()
		c.draw_line(p - n * 13, p, Color(1, 0.9, 0.75, 0.45), 4); c.draw_line(p - n * 6, p, Color("c8432a"), 4.5); c.draw_circle(p, 2.6, COL.eleven_days)
