class_name Perks
## More Instincts. Short Recipe, Aftertaste and Loose Current are also read in elements.gd.
const LIST := {
	"Sharp Turn": ["Claw", "After a dash, your next shot pushes twice as hard."],
	"Finish It": ["Claw", "Rats below 10% health die when you dash past."],
	"Second Look": ["Eye", "A missed shot makes the next hit 50% stronger."],
	"Lick Wounds": ["Hide", "Standing still in cover heals you slowly."],
	"Scar Tissue": ["Hide", "Each boss beaten adds 10 health for this run."],
	"Long Throw": ["Snare", "Thrown traps arm as soon as they land."],
	"Short Recipe": ["Spark", "Elements need a third fewer hits to build up."],
	"Aftertaste": ["Spark", "Ground effects last 40% longer."],
	"Loose Current": ["Spark", "Spells also trigger your gun core once."],
	"Shared Prey": ["Pack", "Two cats shooting one rat deal 15% more."],
	"Rear Guard": ["Pack", "The cat furthest from the rats takes 25% less damage."],
	"Many Paws": ["Pack", "Each living cat adds 5% scrap."],
	"Hot Trail": ["Claw", "Your dash leaves fire on the ground."],
	"Close Shave": ["Claw", "Each close kill cuts half a second from your dash wait."],
	"Held Breath": ["Eye", "After a second without a step, shots deal 40% more until you move."],
	"Raised Hackles": ["Hide", "A hit on you throws near rats back. Once every 4 seconds."],
	"Magpie": ["Hide", "Scrap you pick up in a fight gives a shield of 2, up to 30."],
	"Snap Reload": ["Snare", "A trap that kills fills the gun of the cat who set it."],
	"Charged Fur": ["Spark", "Dash through rats to put your element on them."],
	"Relay": ["Pack", "Dash past another cat to fill both guns."]}
const CLOSE := 95.0
const STILL := 1.0         # Held Breath: seconds without a step
static var mem := {}      # cat id -> what its last shot did
static var prey := {}     # rat id -> {cat id: time of its last hit}
static var last := -1.0
static var by_trap := false   # what the last hit on a rat was
static func reset(_g) -> void: mem.clear(); prey.clear(); last = -1; by_trap = false
static func of(c: Actor) -> Dictionary:
	var i := c.get_instance_id()
	if not mem.has(i): mem[i] = {"ammo": c.ammo, "wait": 0.0, "hit": true, "sharp": 0.0, "look": 0.0, "miss": false, "still": 0.0, "trail": 0.0, "hackles": 0.0, "met": {}}
	return mem[i]
static func on_kill(g, r: Actor, src: Actor) -> void:
	prey.erase(r.get_instance_id())
	if r is Boss and "Scar Tissue" in g.owned: var more := Habits.at(g, "Scar Tissue"); for c in g.cats: c.max_hp += more; c.hp = c.hp if c.down else c.hp + more
	if src != null and is_instance_valid(src) and src in g.cats and not src.down:
		if "Close Shave" in g.owned and g.dist(src.position, r.position) < CLOSE: src.dash_cd -= 0.5
		if by_trap and "Snap Reload" in g.owned and src.ammo < src.mag: fill(g, src, "Reloaded")
	if "Many Paws" in g.owned and randf() < Habits.at(g, "Many Paws") * g.cats.filter(func(c): return not c.down).size(): g.drop("scrap", r.position)
static func damage(g, r: Actor, dmg: float, src: Actor, trap: bool) -> float:
	by_trap = trap
	if src == null or trap or src not in g.cats: return dmg
	var m := of(src); m.hit = true
	if m.miss: m.miss = false; m.look = 0.12
	if m.look > 0 and "Second Look" in g.owned: dmg *= Habits.at(g, "Second Look")
	if m.sharp > 0 and "Sharp Turn" in g.owned:
		if m.sharp > 1: m.sharp = 0.1       # all pellets of this one shot
		if not r is Boss: r.push += (r.position - src.position).normalized() * (45.0 if Arsenal.base(src.gun) == "shotgun" else 220.0)
	if "Shared Prey" in g.owned:
		var i := r.get_instance_id(); if not prey.has(i): prey[i] = {}
		prey[i][src.get_instance_id()] = g.run_time
		for q in prey[i]: if q != src.get_instance_id() and g.run_time - prey[i][q] < 2.0: return dmg * Habits.at(g, "Shared Prey")
	return dmg
static func step(g, dt: float) -> void:
	if g.run_time < last: reset(g)
	last = g.run_time
	if prey.size() > 90: prey.clear()
	for c in g.cats:
		var m := of(c); m.look = maxf(0, m.look - dt)
		if m.sharp <= 1: m.sharp = maxf(0, m.sharp - dt)
		if m.wait > 0: m.wait -= dt; if m.wait <= 0 and not m.hit: m.miss = true
		if c.ammo < m.ammo and m.wait <= 0: m.wait = 0.6; m.hit = false
		m.ammo = c.ammo; m.hackles = maxf(0, m.hackles - dt); m.still = m.still + dt if c.vel.length() < 12 and c.dash_t <= 0 and not c.down else 0.0
		if c.down: continue
		if c.dash_t > 0:
			m.sharp = 2.0; rush(g, c, m, dt)
			if "Finish It" in g.owned:
				for r in g.rats.duplicate(): if not r is Boss and not r.dead and r.hp < r.max_hp * Habits.at(g, "Finish It") and g.dist(r.position, c.position) < 48: g.say(r.position + Vector2(0, -42), "Finished", Color("e8875a"), 13); g.hurt_rat(r, r.max_hp, c, c.dash_dir, 200)
		elif m.met: m.met = {}; m.trail = 0.0
		if "Lick Wounds" in g.owned and c.vel.length() < 12 and c.hp < c.max_hp:
			for q in g.rects: if q.grow(30).has_point(c.position): c.hp = minf(c.max_hp, c.hp + dt * Habits.at(g, "Lick Wounds")); break
	if "Long Throw" in g.owned: for t in g.traps + Arsenal.own: if t.get("fly", 0.0) > 0 and t.has("arm"): t.arm = 0.0
	if "Aftertaste" in g.owned: for p in g.pools: if not p.has("aft"): p.aft = true; p.t *= Habits.at(g, "Aftertaste")
## what a dash does on its way
static func rush(g, c: Actor, m: Dictionary, dt: float) -> void:
	if "Hot Trail" in g.owned:
		m.trail -= dt
		if m.trail <= 0: m.trail = 0.04; g.pools.append({"p": c.position, "r": 24.0, "t": 2.0, "src": c})
	var el: String = c.core if c.core else c.spell
	if "Charged Fur" in g.owned and el: for r in g.rats.duplicate():
		if not r.dead and not m.met.has(r.get_instance_id()) and g.dist(r.position, c.position) < 40 + r.radius: m.met[r.get_instance_id()] = 1; Elements.apply(g, r, el, c, 1.0)
	if "Relay" in g.owned: for a in g.cats:
		if a != c and not a.down and not m.met.has(a.get_instance_id()) and g.dist(a.position, c.position) < 44: m.met[a.get_instance_id()] = 1; fill(g, a, "Relay"); fill(g, c, "Relay")
static func fill(g, c: Actor, s: String) -> void:
	if c.ammo >= c.mag and c.reload <= 0: return
	c.ammo = c.mag; c.reload = 0; of(c).ammo = c.ammo; g.say(c.position + Vector2(0, -56), s, Kit.RIFT, 14)
static func calm(g, c: Actor) -> bool: return "Held Breath" in g.owned and of(c).still >= STILL
static func power(g, c: Actor) -> float: return 1.4 if calm(g, c) else 1.0      # asked when a gun fires
static func picked(g, c: Actor, k: String) -> void:
	if k == "scrap" and "Magpie" in g.owned and c.shield < 30: c.shield = minf(30, c.shield + 2)
static func hackles(g, c: Actor) -> void:
	var m := of(c); if m.hackles > 0: return
	var n := 0
	for r in g.rats: if not r is Boss and not r.dead and g.dist(r.position, c.position) < CLOSE: r.push += (r.position - c.position).normalized() * 300; r.stun = maxf(r.stun, 0.4); n += 1
	if n: m.hackles = 4.0; g.puff(c.position, 6, "smoke", 90); g.say(c.position + Vector2(0, -58), "Back off", Color("c98b55"), 14)
static func draw_ground(g, c: CanvasItem) -> void:
	if g.state != "play" or "Held Breath" not in g.owned: return
	for a in g.cats:
		var k := clampf(mem.get(a.get_instance_id(), {}).get("still", 0.0) / STILL, 0, 1); if k < 0.25 or a.down: continue
		g.oval(c, a.position, 20, Color(Kit.RIFT, 0.95 if k >= 1 else 0.4), 2.6 if k >= 1 else 1.6, -PI / 2, -PI / 2 + TAU * k)
static func taken(g, c: Actor, dmg: float) -> float:
	if "Raised Hackles" in g.owned: hackles(g, c)
	if "Rear Guard" not in g.owned: return dmg
	var most := -1.0; var back: Actor = null; var n := 0
	for a in g.cats:
		if a.down: continue
		n += 1; var r: Actor = g.near_rat(a.position, 900); var d: float = g.dist(a.position, r.position) if r else 900.0
		if d > most: most = d; back = a
	return dmg * Habits.at(g, "Rear Guard") if n > 1 and back == c else dmg
