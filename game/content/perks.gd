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
	"Many Paws": ["Pack", "Each living cat adds 5% scrap."]}
static var mem := {}      # cat id -> what its last shot did
static var prey := {}     # rat id -> {cat id: time of its last hit}
static var last := -1.0
static func reset(_g) -> void: mem.clear(); prey.clear(); last = -1
static func of(c: Actor) -> Dictionary:
	var i := c.get_instance_id()
	if not mem.has(i): mem[i] = {"ammo": c.ammo, "wait": 0.0, "hit": true, "sharp": 0.0, "look": 0.0, "miss": false}
	return mem[i]
static func on_kill(g, r: Actor, src: Actor) -> void:
	prey.erase(r.get_instance_id())
	if r is Boss and "Scar Tissue" in g.owned: var more := Habits.at(g, "Scar Tissue"); for c in g.cats: c.max_hp += more; c.hp = c.hp if c.down else c.hp + more
	if "Many Paws" in g.owned and randf() < Habits.at(g, "Many Paws") * g.cats.filter(func(c): return not c.down).size(): g.drop("scrap", r.position)
static func damage(g, r: Actor, dmg: float, src: Actor, trap: bool) -> float:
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
		m.ammo = c.ammo
		if c.down: continue
		if c.dash_t > 0:
			m.sharp = 2.0
			if "Finish It" in g.owned:
				for r in g.rats.duplicate(): if not r is Boss and not r.dead and r.hp < r.max_hp * Habits.at(g, "Finish It") and g.dist(r.position, c.position) < 48: g.say(r.position + Vector2(0, -42), "Finished", Color("e8875a"), 13); g.hurt_rat(r, r.max_hp, c, c.dash_dir, 200)
		if "Lick Wounds" in g.owned and c.vel.length() < 12 and c.hp < c.max_hp:
			for q in g.rects: if q.grow(30).has_point(c.position): c.hp = minf(c.max_hp, c.hp + dt * Habits.at(g, "Lick Wounds")); break
	if "Long Throw" in g.owned: for t in g.traps + Arsenal.own: if t.get("fly", 0.0) > 0 and t.has("arm"): t.arm = 0.0
	if "Aftertaste" in g.owned: for p in g.pools: if not p.has("aft"): p.aft = true; p.t *= Habits.at(g, "Aftertaste")
static func taken(g, c: Actor, dmg: float) -> float:
	if "Rear Guard" not in g.owned: return dmg
	var most := -1.0; var back: Actor = null; var n := 0
	for a in g.cats:
		if a.down: continue
		n += 1; var r: Actor = g.near_rat(a.position, 900); var d: float = g.dist(a.position, r.position) if r else 900.0
		if d > most: most = d; back = a
	return dmg * Habits.at(g, "Rear Guard") if n > 1 and back == c else dmg
