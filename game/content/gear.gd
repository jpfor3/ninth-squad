class_name Gear
## Collars (one rule each), the harpoon, the scrap turret and the element swap of the Riftwalker set.
const COLLARS := {
	"ninth": {"name": "Ninth tag", "icon": "collar_ninth", "text": "Once a wave, a deadly hit leaves you at 1 health."},
	"magnet": {"name": "Magnet collar", "icon": "k_collar_magnet", "text": "Drops fly to you from much further away."},
	"twin": {"name": "Twin tag", "icon": "k_collar_twin", "text": "Traps start charged with your core. One trap fewer."},
	"blood": {"name": "Red ribbon", "icon": "k_collar_blood", "text": "The lower your health, the more damage, up to +40%."},
	"bell": {"name": "Cracked bell", "icon": "k_collar_bell", "text": "Twice the elites, and they drop armour more often."},
	"gold": {"name": "Gilded collar", "icon": "k_collar_gold", "text": "25% more materials, but 25% less armour."},
	"clock": {"name": "Stopped watch", "icon": "collar_clock", "text": "Dash and traps come back 25% faster."},
	"echo": {"name": "Echo tag", "icon": "collar_echo", "text": "One second later, your spell goes off again."},
	"oath": {"name": "Oath band", "icon": "collar_oath", "text": "15% more damage while the whole squad stands."},
	"lamp": {"name": "Little lamp", "icon": "collar_lamp", "text": "Every eighth rat you beat flares up and burns the others."}}
static var echoes: Array[Dictionary] = []
const RIFT := Color("7ff5e6")
const RANGE := 150.0       # the turret
static var hooks: Array[Dictionary] = []
static var tracers: Array[Dictionary] = []
static func reset() -> void: hooks.clear(); tracers.clear(); echoes.clear(); Sets.reset()
static func has(c, id: String) -> bool: return is_instance_valid(c) and c.st.get("collar", "") == id
static func any(g, id: String) -> bool: return g.cats.any(func(c): return has(c, id))
static func alive(a) -> bool: return is_instance_valid(a) and not a.dead
# ---------------------------------------------------------------- collars
## a collar exists once: putting it on takes it off the other cat, tapping it again takes it off
static func wear(h: String, id: String) -> void:
	var d: Dictionary = Save.d.collar; var on: bool = d.get(h, "") == id
	for k in d.keys(): if d[k] == id: d.erase(k)
	if on: d.erase(h)
	else: d[h] = id
static func ribbon(c: Actor) -> float: return 0.4 * clampf((1 - c.hp / c.max_hp) / 0.8, 0, 1) if has(c, "blood") else 0.0
static func saved(g, c: Actor) -> bool:      # the Ninth tag
	if not has(c, "ninth") or not c.tag: return false
	c.tag = false; c.hp = 1; c.safe = 1.5; g.play("win", -4); g.puff(c.position, 8); g.say(c.position + Vector2(0, -58), "Ninth life", Color("ffcf7a"), 18); return true
## the Little lamp: every eighth rat goes up in a flash
static func flare(g, c: Actor, r: Actor) -> void:
	if not has(c, "lamp"): return
	c.st["lit"] = c.st.get("lit", 0) + 1
	if c.st.lit % 8 == 0: g.say(r.position + Vector2(0, -46), "Flare", Color("ffd56a"), 15); g.boom(r.position, 78, 75 * g.power(c), c); for a in g.rats: if g.dist(a.position, r.position) < 78 and not Recruits.under(a): a.burn = maxf(a.burn, 2.0); a.burn_by = c
static func oath(g, c: Actor) -> float: return 1.15 if has(c, "oath") and g.cats.all(func(a): return not a.down) else 1.0
static func bell(g) -> void:      # as many elites again, at least one
	if not any(g, "bell") or g.queue.size() < 4: return
	for i in maxi(1, g.queue.count("elite")): g.queue.insert(randi() % g.queue.size(), "elite"); g.total += 1
static func pull(c: Actor) -> float: return (200.0 if has(c, "magnet") else 78.0) * Sets.pull(c)
# ---------------------------------------------------------------- Trapper and Handler
static func springs(t: Dictionary) -> float: return 1 + t.by.st.get("trap", 0.0) if is_instance_valid(t.by) else 1.0
## Trapper: dashing over your own trap sets it off, half as strong again
static func trip(g, c: Actor) -> void:
	for t in g.traps: if t.by == c and t.st == "armed" and t.fly <= 0 and not t.free and g.dist(t.p, c.position) < 22: t.k *= 1.5; g.spring(t, null); t.t = 0.1; g.say(t.p + Vector2(0, -30), "Tripped", Color("ffb35a"), 14)
	for t in Arsenal.own: if t.by == c and t.kind == "cheese" and t.fly <= 0 and t.t > 0 and g.dist(t.p, c.position) < 24: t.k *= 1.5; t.t = 0.0; g.say(t.p + Vector2(0, -30), "Tripped", Color("ffb35a"), 14)
## Handler: whoever fights beside this cat
static func pal(g, c: Actor) -> bool: return g.cats.any(func(a): return a != c and not a.down and "handler" in a.st.get("two", []))
static func hand(g, c: Actor) -> bool: return g.cats.any(func(a): return a != c and not a.down and "handler" in a.st.get("two", []) and g.dist(a.position, c.position) < 36)
static func share(g, c: Actor) -> void:
	if "handler" in c.st.get("four", []): for a in g.cats: if a != c: a.ult = minf(1.0, a.ult + 0.5); g.say(a.position + Vector2(0, -58), "Your turn", Color("ffcf7a"), 15)
# ---------------------------------------------------------------- Riftwalker
static func swap(g, c: Actor) -> void:
	if (c.bot if Team.on else c != g.me) or not "rift" in c.st.get("two", []) or g.core == "" or g.spell == "" or g.core == g.spell: return
	var o: String = g.core; g.core = g.spell; g.spell = o; c.charged = "rift" in c.st.get("four", [])
	g.play("pick", -2); g.say(c.position + Vector2(0, -58), g.core.capitalize() + " core", Arsenal.TINT[g.core], 15)
# ---------------------------------------------------------------- harpoon
static func shoot(g, c: Actor, m: Vector2, k: float) -> void:
	if hooks.size() < 8: hooks.append({"p": m, "v": c.aim * 860, "l": 262.0, "by": c, "d": 105.0 * k, "r": null, "n": 0.0, "do": "fly", "over": Signature.over(g, c)})
static func heavy(r: Actor) -> bool: return r is Boss or r.elite or r.kind == "brute"
static func step(g, dt: float) -> void:
	for q in echoes.duplicate():
		q.t -= dt; if q.t <= 0: echoes.erase(q); if is_instance_valid(q.by) and not q.by.down: g.play("horn", -10); Elements.cast(g, q.by, q.el)
	for q in tracers: q.t -= dt
	if tracers: tracers = tracers.filter(func(q): return q.t > 0)
	for h in hooks.duplicate():
		if not is_instance_valid(h.by) or h.by.down: hooks.erase(h); continue
		match h.do:
			"fly": fly(g, h, dt)
			"reel": reel(g, h, dt)
			"zip": zip(g, h, dt)
			_:
				var to: Vector2 = g.muzzle(h.by); h.p = h.p.move_toward(to, 1400 * dt)
				if h.p.distance_to(to) < 6: hooks.erase(h)
		if g.state != "play": return
static func fly(g, h: Dictionary, dt: float) -> void:
	var a: Vector2 = h.p; var b: Vector2 = a + h.v * dt; var c: Actor = h.by; var got: Actor = null; var bd := 1e9
	for r in g.rats:
		if h.get("over", false) and r.nap > 0.3: continue
		var big: bool = r is Boss; var at: Vector2 = r.position + Vector2(0, -40 if big else -12); var s: Vector2 = Geometry2D.get_closest_point_to_segment(at, a, b)
		if s.distance_to(at) < (34.0 if big else r.radius + 7.0) and s.distance_to(a) < bd: bd = s.distance_to(a); got = r
	if got == null:
		h.p = b; h.l -= a.distance_to(b); Street.beam(g, c, a + Vector2(0, 14), b + Vector2(0, 14), 60); Arsenal.charge(g, c, a + Vector2(0, 14), b + Vector2(0, 14))
		if h.l <= 0: h.do = "home"
		elif g.in_wall(b + Vector2(0, 14)): h.do = "home"; g.play("clang", -8); g.puff(b, 2, "muzzle", 30, 0.4)
		return
	var dir: Vector2 = h.v.normalized(); var front: bool = got.kind == "shield" and got.stun <= 0 and -dir.dot(got.aim) > 0.3; var crit := Arsenal.crit(c)
	h.p = a.lerp(b, clampf(bd / maxf(a.distance_to(b), 1), 0, 1)); g.play("snap", -2); g.puff(h.p, 3, "smoke", 50, 0.6)
	if c.core: Elements.apply(g, got, c.core, c, 1.0)
	if not got.dead: g.hurt_rat(got, h.d * crit * (0.3 if front else 1.0), c, dir, 0)
	Signature.lull(g, c, got)
	if got.dead: Arsenal.night(c, crit); h.do = "home"; return
	h.r = got
	if Skill.on(c, "two") and not h.has("pair"): pair(g, c, h, got)
	if not heavy(got): h.do = "reel"; h.n = 200.0; got.stun = maxf(got.stun, 0.6)
	elif Team.going(g, c).dot(dir) > 0.3 and g.dist(c.position, got.position) > 80: h.do = "zip"; h.n = 160.0; g.play("dash")      # walk towards it to be pulled over
	else: h.do = "home"
## Two on the Line: the nearest other small rat is hooked as well
static func pair(g, c: Actor, h: Dictionary, got: Actor) -> void:
	var b: Actor = null; var bd := 90.0
	for r in g.rats: if r != got and not r.dead and not heavy(r) and g.dist(r.position, got.position) < bd: bd = g.dist(r.position, got.position); b = r
	if b == null: return
	g.hurt_rat(b, h.d * 0.6, c); if b.dead: return
	b.stun = maxf(b.stun, 0.6); hooks.append({"p": b.position, "v": h.v, "l": 0.0, "by": c, "d": h.d, "r": b, "n": 200.0, "do": "reel", "pair": true})
## a small rat comes to you, through every trap on the way
static func reel(g, h: Dictionary, dt: float) -> void:
	if not alive(h.r): h.do = "home"; return
	var c: Actor = h.by; var r: Actor = h.r; var way: Vector2 = c.position - r.position; var d := way.length()
	h.p = r.position + Vector2(0, -12); r.stun = maxf(r.stun, 0.6)
	if d < 32 or h.n <= 0 or g.traps.any(func(t): return is_same(t.v, r)) or Arsenal.own.any(func(t): return is_same(t.held, r)): h.do = "home"; Signature.let_go(h); return
	var s := minf(640 * dt, d - 30); r.push = Vector2.ZERO; r.position += way / d * s; h.n -= s
	if g.collide(r, false): h.do = "home"; Signature.let_go(h)
## a big one stays where it is, so you go
static func zip(g, h: Dictionary, dt: float) -> void:
	if not alive(h.r): h.do = "home"; return
	var c: Actor = h.by; var r: Actor = h.r; var way: Vector2 = r.position - c.position; var d := way.length(); var gap := 40.0 + r.radius
	h.p = r.position + Vector2(0, -40 if r is Boss else -14); c.safe = maxf(c.safe, 0.2)
	if d < gap + 1 or h.n <= 0: h.do = "home"; return
	var s := minf(600 * dt, d - gap); c.position += way / d * s; h.n -= s
	if g.collide(c, true): h.do = "home"
# ---------------------------------------------------------------- scrap turret
static func build(g, t: Dictionary) -> void:
	for o in Arsenal.own.duplicate(): if o.kind == "turret" and o.by == t.by: Arsenal.remove(g, o)      # one per cat
	t.node = Art.sprite("t_turret"); var gun := Art.sprite("t_turret_gun"); gun.scale = Vector2.ONE; gun.position = Vector2(0, -24 * Art.Z); t.node.add_child(gun); t["gun"] = gun
static func turret(g, t: Dictionary, dt: float) -> void:
	for r in g.rats:
		if (r is Boss or r.kind == "brute") and g.dist(r.position, t.p) < 20 + r.radius: g.play("clang"); g.puff(t.p, 8, "smoke", 90); g.say(t.p + Vector2(0, -40), "Smashed", Color("ff9c86"), 14); t.t = 0; return
	t.n -= dt
	if t.n > 0: return
	t.n = 0.2; var b: Actor = null; var bd := RANGE
	for r in g.rats:
		var d: float = g.dist(r.position, t.p) - (25.0 if r is Boss else 0.0)
		if d < bd and g.clear_shot(t.p, r.position): bd = d; b = r
	if b == null: return
	var m: Vector2 = t.p + Vector2(0, -24); var to: Vector2 = b.position + Vector2(0, -40 if b is Boss else -12); var dir := (to - m).normalized(); t.gun.rotation = dir.angle(); t.gun.scale.y = -1.0 if dir.x < 0 else 1.0
	tracers.append({"a": m + dir * 24, "b": to, "t": 0.07}); g.play("shoot", -13, 0.1); var el: String = t.el if t.el else Arsenal.core(t.by); var front: bool = b.kind == "shield" and b.stun <= 0 and -dir.dot(b.aim) > 0.3
	if el: Elements.apply(g, b, el, t.by, 0.12)
	if not b.dead: g.hurt_rat(b, 10.0 * Arsenal.power(g, t) * (0.15 if front else 1.0), t.by, dir, 12, true)
	if b.dead: Arsenal.refund(g, t)
# ---------------------------------------------------------------- drawing
static func draw_top(g, c: CanvasItem) -> void:
	for q in tracers: c.draw_line(q.a, q.b, Color(1, 0.95, 0.75, 0.75), 1.8, true); c.draw_circle(q.a, 3.5, Color(1, 0.9, 0.6, 0.9)); Ammo.put(c, "am_smg", q.a.lerp(q.b, clampf(1 - q.t / 0.07, 0.15, 0.9)), (q.b - q.a).normalized())
	for h in hooks:
		if not is_instance_valid(h.by): continue
		var m: Vector2 = g.muzzle(h.by) + h.by.aim * 6; c.draw_line(m, h.p, Color("0a1012"), 3.4, true); c.draw_line(m, h.p, Color("d8c48a"), 1.6, true)
		c.draw_set_transform(h.p, h.v.angle() if h.do == "fly" else (h.p - m).angle(), Vector2.ONE); Art.blit(c, "am_hook_sunday" if h.by.gun == "slow_sunday" else "t_hook", Vector2.ZERO, 0.8); c.draw_set_transform(Vector2.ZERO)
