class_name Sets
## Four armour sets that come with the story: Scavenger, Siege Gunner, Field Medic, Cinder Guard. Names and pieces are in Save.SETS, when they open is in NEEDS.
## Everything here runs inside the fight tick and works for the cat that acts. Counters live in c.st ("finds", "still").
const NEEDS := {"scavenger": "2-3", "siege": "3-3", "medic": "4-3", "ember": "5-3"}      # the mission after which a set can drop
const FINDS := 25          # Scavenger: every so many finds
const SCRAP := [105.0, 90.0]      # reach and damage of the scrap blast
const STILL := 1.0         # Siege Gunner: seconds until the stance holds
const BRACED := 1.15
const SHOT := [72.0, 90.0]        # the last shot of a magazine
const HELP := 40.0         # Field Medic: shield for both
const BURN := 3.0          # Cinder Guard: seconds
const FLASH := [70.0, 45.0]       # a burning rat that dies
static var news := ""      # the set this mission has opened, for the result page
static var by = null       # the rat that acts right now, whoever is hurt was hurt by it
static var blasts: Array[Dictionary] = []      # burning rats go up one after the other, never one inside the other
static var spot := Vector2.INF                 # where the last shot of a magazine lands
static var from := 0
static func reset() -> void: blasts.clear(); by = null; spot = Vector2.INF
static func two(c, k: String) -> bool: return is_instance_valid(c) and k in c.st.get("two", [])
static func four(c, k: String) -> bool: return is_instance_valid(c) and k in c.st.get("four", [])
static func is_open(k: String, done) -> bool: return not NEEDS.has(k) or NEEDS[k] in done      # done: missions as keys or as a list
static func opened(id: String) -> String: var k = NEEDS.find_key(id); return k if k else ""
## until every set has its own pictures, the empty places show another coat instead of an error
static func pictures() -> int:
	var n := 0
	for k in Save.SETS: for s in Save.SLOTS: if not Art.uim.has("gear_%s_%s" % [k, s]): Art.uim["gear_%s_%s" % [k, s]] = Art.uim["gear_storm_" + s]; n += 1
	return n
# ---------------------------------------------------------------- Scavenger
static func pull(c: Actor) -> float: return 2.0 if two(c, "scavenger") else 1.0
static func found(g, c: Actor) -> void:
	if not four(c, "scavenger"): return
	c.st["finds"] = c.st.get("finds", 0) + 1
	if c.st.finds % FINDS == 0: g.say(c.position + Vector2(0, -58), "Scrap blast", Color("ffcf7a"), 16); g.boom(c.position, SCRAP[0], SCRAP[1] * g.power(c), c)
# ---------------------------------------------------------------- Siege Gunner
static func tick(c: Actor, dt: float) -> void:
	if two(c, "siege"): c.st["still"] = minf(STILL, c.st.get("still", 0.0) + dt) if Skill.still(c) and c.dash_t <= 0 else 0.0
static func braced(c: Actor) -> bool: return two(c, "siege") and c.st.get("still", 0.0) >= STILL
static func power(c: Actor) -> float: return BRACED if braced(c) else 1.0
## before the shot: where it would land. A beam, a hook or a howl has no bullet, so the blast comes up at the first rat in its way
static func aimed(g, c: Actor, m: Vector2, last: bool) -> void:
	spot = Vector2.INF
	if not last or not four(c, "siege"): return
	from = g.bullets.size(); var a: Vector2 = m + Vector2(0, 14); var far: float = g.reach(c); var end := far
	for i in range(1, int(far / 12) + 1): if g.in_wall(a + c.aim * i * 12): end = i * 12.0; break
	for r in g.rats:
		if r.dead or Recruits.under(r): continue
		var to: Vector2 = r.position - a; var d := to.dot(c.aim); if d > 0 and d < end and absf(to.cross(c.aim)) < r.radius + 12: end = d
	spot = a + c.aim * end
static func shot(g, c: Actor) -> void:
	if spot == Vector2.INF: return
	var n: int = g.bullets.size() - from
	if n > 0: g.bullets[from + (4 if n >= 8 else n - 1)]["blast"] = true; spot = Vector2.INF; return
	var p := spot; spot = Vector2.INF; burst(g, c, p)
static func land(g, b: Dictionary) -> void: if b.k != "rat" and is_instance_valid(b.by): burst(g, b.by, b.p + Vector2(0, 14))
static func burst(g, c: Actor, p: Vector2) -> void: g.boom(p, SHOT[0], SHOT[1] * g.power(c), c)
# ---------------------------------------------------------------- Field Medic
static func kit(g) -> int: return 45 if g.cats.any(func(c): return not c.down and two(c, "medic")) else 30
static func helper(g, c: Actor, a: Actor) -> bool: return a != c and not a.down and four(a, "medic") and g.dist(a.position, c.position) < 36
static func hand(g, c: Actor) -> bool: return g.cats.any(func(a): return helper(g, c, a))
static func up(g, c: Actor) -> void:
	if not hand(g, c): return
	c.shield = maxf(c.shield, HELP)
	for a in g.cats: if helper(g, c, a): a.shield = maxf(a.shield, HELP); g.say(a.position + Vector2(0, -56), "Shield", Gear.RIFT, 15)
# ---------------------------------------------------------------- Cinder Guard
static func hurt(c: Actor) -> void:
	if not two(c, "ember") or not is_instance_valid(by) or by is Boss or by.dead or Recruits.under(by): return
	by.burn = maxf(by.burn, BURN); by.burn_by = c
static func on_kill(g, r: Actor, src) -> void:
	if r.burn <= 0 or r is Boss or not is_instance_valid(src): return      # when a boss falls, his rats fall quietly
	var c = src if four(src, "ember") else r.burn_by
	if four(c, "ember"): blasts.append({"p": r.position, "by": c, "t": 0.08})
static func step(g, dt: float) -> void:
	for q in blasts.duplicate():
		q.t -= dt; if q.t > 0: continue
		blasts.erase(q); if is_instance_valid(q.by): g.boom(q.p, FLASH[0], FLASH[1] * g.power(q.by), q.by)
		if g.state != "play": return
# ---------------------------------------------------------------- drawing
static func draw_ground(g, c: CanvasItem) -> void:      # the stance closes like a ring, then it holds
	for a in g.cats:
		if a.down or not two(a, "siege"): continue
		var k: float = a.st.get("still", 0.0) / STILL; if k > 0.15: g.oval(c, a.position, 20, Color(Gear.RIFT, 0.8 if k >= 1 else 0.35), 2.0, -PI / 2, -PI / 2 + TAU * k)
