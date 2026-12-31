class_name Skill
## Personal upgrades: every cat picks one of two at levels 3, 6 and 9. They can be changed in the station at any time.
## [id, name, text, bonus key, value]; entries without a bonus are looked up with on() where they work.
const AT := [3, 6, 9]
const LIST := {
	"rook": [[["brawl", "Close Quarters", "20% more damage to rats right in front of him."], ["old", "Old Hand", "Reloads 20% faster.", "reload", 0.2]],
		[["line", "Second Line", "Hold the Line lasts six seconds."], ["rally", "Rally", "Hold the Line heals the squad by a quarter."]],
		[["last", "Last of the Eighth", "Survives one deadly hit in every wave."], ["point", "Point Man", "His partner deals 15% more damage."]]],
	"boulder": [[["thick", "Thick Plates", "His shield grows to 65, not 40."], ["walk", "Walking Wall", "The shield also builds while he walks, half as fast."]],
		[["deep", "Deep Bunker", "The bunker holds twice as much."], ["blast", "Loaded Bunker", "The bunker explodes at the end."]],
		[["root", "Rooted", "Takes 25% less damage while he stands still."], ["heavy", "Heavy Hand", "Deals 15% more damage.", "dmg", 0.15]]],
	"sonjimon": [[["lazy", "Slow Morning", "Rats near her are 40% slower, not 25%."], ["wide", "Good Vibes", "Slows rats from much further away."]],
		[["sleep", "Deep Sleep", "Rats nap for six seconds, not four."], ["dream", "Bad Dreams", "Napping rats take 40% more damage."]],
		[["two", "Two on the Line", "Her harpoon pulls in two rats at once."], ["sun", "Spot in the Sun", "Heals while she stands still."]]],
	"ash": [[["quick", "Quick Fingers", "Reloads 25% faster.", "reload", 0.25], ["big", "Big Magazine", "30% more shots before reloading.", "mag", 0.3]],
		[["long", "Long Shift", "Overclock lasts eight seconds, not five."], ["both", "Shared Clock", "Overclock works for the partner too."]],
		[["streak", "Hot Streak", "Every kill puts two shots back."], ["slide", "Slide Reload", "A dash fills the magazine."]]],
	"sable": [[["doctor", "Field Doctor", "The squad heals twice as fast."], ["hands", "Steady Hands", "Gets a fallen partner up twice as fast."]],
		[["rush", "Adrenaline", "After Second Wind: 30% more damage for six seconds."], ["air", "Clean Air", "Second Wind throws all rats around her back."]],
		[["over", "Spare Bandage", "At full health, her healing builds a shield of 30."], ["strong", "Strong Mix", "Deals 15% more damage.", "dmg", 0.15]]],
	"flint": [[["deep_p", "Deep Pockets", "Carries two more traps."], ["steel", "Good Steel", "Traps deal 20% more damage.", "trap", 0.2]],
		[["storm", "Heavy Storm", "The traps of Scrapstorm are 60% stronger."], ["fast", "Quick Storm", "Ultimate charges 25% faster.", "ult", 0.25]],
		[["again", "Recycler", "One trap kill in three gives a trap back."], ["lucky", "Lucky Nut", "Critical chance +10%.", "crit", 0.1]]],
	"vesper": [[["cold", "Cold Eye", "Critical chance +8%.", "crit", 0.08], ["far", "Long View", "20% more damage to distant rats."]],
		[["silence", "Long Silence", "Dead Silence lasts eight seconds, not five."], ["loud", "Loud Silence", "Deals 30% more damage during Dead Silence."]],
		[["finish", "Finisher", "40% more damage to badly hurt rats."], ["first", "First Shot", "The first hit on a rat deals 30% more."]]]}
static func on(c, id: String) -> bool: return is_instance_valid(c) and id in c.st.get("skills", [])
static func picks(h: String) -> Array: return Save.d.skill.get(h, [-1, -1, -1])
static func open(h: String, i: int) -> bool: return Save.level(h) >= AT[i]
static func due(h: String) -> bool: return range(3).any(func(i): return open(h, i) and picks(h)[i] < 0)
static func take(g, h: String, i: int, k: int) -> void:
	if not open(h, i): return
	var p := picks(h).duplicate(); p[i] = k; Save.d.skill[h] = p; g.play("reload"); g.save()
## adds the picked upgrades to the numbers of a cat
static func add(h: String, s: Dictionary) -> void:
	for i in 3:
		var k: int = picks(h)[i]; if k < 0 or not open(h, i): continue
		var q: Array = LIST[h][i][k]; s.skills.append(q[0]); if q.size() > 3: s[q[3]] += q[4]
static func still(c: Actor) -> bool: return c.vel.length() < 14 and not c.down
static func traps(c) -> int: return 2 if on(c, "deep_p") else 0
static func wave(c: Actor) -> void: c.eighth = on(c, "last")
static func power(g, c: Actor) -> float:
	var k := 1.15 if g.cats.any(func(a): return a != c and not a.down and on(a, "point")) else 1.0
	if c.rush > 0: k *= 1.3
	return k * (1.3 if g.still_t > 0 and on(c, "loud") else 1.0)
## Ash fires faster in a tight spot: 10% always, more for every rat close by
const TIGHT := 220.0
const EACH := 0.05
const MOST := 0.5
const BUZZ := 1.75      # Sonjimon's ADHD superpower: always fires and reloads this much faster (her walking speed is in Save.HEROES, the slow rats in calm())
static func buzz(c: Actor) -> float: return BUZZ if c.kind == "sonjimon" else 1.0
static func pace(g, c: Actor) -> float:
	if c.kind in ["sonjimon", "ash"] and Quirk.live(c.kind): return Quirk.pace(g, c, 1.0)
	if c.kind == "sonjimon": return BUZZ
	return 1.0 if c.kind != "ash" else 1.1 + minf(MOST, EACH * g.rats_in(c.position, TIGHT))
const HEAL := 3.0       # Vesper: health for every kill, traps do not count
static func damage(g, r: Actor, dmg: float, src, trap: bool) -> float:
	if r.nap > 0 and g.cats.any(func(a): return on(a, "dream")): dmg *= 1.4
	if trap or not is_instance_valid(src) or src not in g.cats: return dmg
	var d: float = g.dist(src.position, r.position)
	if d < 95 and on(src, "brawl"): dmg *= 1.2
	if d > 200 and on(src, "far"): dmg *= 1.2
	if r.hp < r.max_hp * 0.3 and on(src, "finish"): dmg *= 1.4
	if not r.was_hit and on(src, "first"): dmg *= 1.3
	return dmg
static func on_kill(g, src, trap: bool) -> void:
	if not is_instance_valid(src) or src not in g.cats: return
	if src.kind == "vesper" and not trap and not src.down: src.hp = minf(src.max_hp, src.hp + HEAL)
	if on(src, "streak") and src.reload <= 0: src.ammo = mini(src.mag, src.ammo + 2)
	if trap and on(src, "again") and randf() < 0.34: src.traps = mini(g.max_traps(src), src.traps + 1)
static func saved(g, c: Actor) -> bool:
	if not c.eighth: return false
	c.eighth = false; c.hp = 1; c.safe = 1.5; g.play("win", -4); g.puff(c.position, 8); g.say(c.position + Vector2(0, -58), "Not yet", Color("ffcf7a"), 18); return true
static func tick(g, c: Actor, dt: float) -> void:
	c.rush -= dt
	if on(c, "sun") and still(c): c.hp = minf(c.max_hp, c.hp + dt * 2.5)
	if on(c, "walk") and not still(c) and not c.down: c.shield = maxf(c.shield, minf(65.0 if on(c, "thick") else 40.0, c.shield + dt * 4.5))
## Sable's healing
static func heal(g, c: Actor, dt: float) -> void:
	for a in g.cats:
		if a.down: continue
		var n := dt * (1.4 if on(c, "doctor") else 0.7) * (0.5 if Quirk.live("sable") else 1.0)
		if a.hp >= a.max_hp and on(c, "over"): a.shield = maxf(a.shield, minf(30.0, a.shield + n * 3))
		else: a.hp = minf(a.max_hp, a.hp + n)
static func wind(g, c: Actor) -> void:
	if on(c, "rush"): for a in g.cats: a.rush = 6.0
	if on(c, "air"): for r in g.rats: if not r is Boss and g.dist(r.position, c.position) < 170: r.push = (r.position - c.position).normalized() * 520; r.stun = maxf(r.stun, 1.0)
# ---------------------------------------------------------------- the page in the squad tab
static func page(h, a: Vector2, tall: float, who: String) -> void:
	var g = h.g; Kit.plate(h, Rect2(a, Vector2(374, tall))); Kit.head(h, a + Vector2(16, 30), "Upgrades", "change them any time")
	Kit.act(h, Rect2(a + Vector2(290, 9), Vector2(70, 30)), "close", "Close", Station.toggle.bind("skill"), "steel", 14, true, 6); var st := (tall - 52) / 3
	for i in 3:
		var y := a.y + 48 + i * st; var can := open(who, i); var now: int = picks(who)[i]
		h.label(h, Vector2(a.x + 16, y + 12), "Level %d" % AT[i], 13, Kit.AMB if can else Kit.DIM); if can and now < 0: h.label(h, Vector2(a.x + 358, y + 12), "Pick one", 13, Kit.RIFT, 2)
		for k in 2:
			var q: Array = LIST[who][i][k]; var r := Rect2(Vector2(a.x + 14 + k * 176, y + 18), Vector2(170, st - 25)); var dn := 0.0
			if can: dn = Kit.act(h, r, "skill%d%d" % [i, k], "", take.bind(g, who, i, k), "on" if now == k else "steel", 15, true, 2)
			else: Kit.well(h, r)
			h.label(h, r.position + Vector2(10, 19 + dn), q[1], 15, Kit.BONE if can else Kit.DIM); h.para(r.position + Vector2(10, 35 + dn), q[2], 13, 152, Kit.SOFT if can else Kit.DIM, HORIZONTAL_ALIGNMENT_LEFT, 2)
			if now == k and can: Kit.tick(h, Vector2(r.end.x - 13, r.position.y + 14 + dn), 6, Kit.AMB)
			elif not can: Kit.lock(h, Vector2(r.end.x - 13, r.position.y + 14), 0.7)
## the button on the portrait: a star, with a dot while a choice is open
static func button(h, r: Rect2, who: String, on_now: bool) -> void:
	var dn := Kit.act(h, r, "skill", "", Station.toggle.bind("skill"), "on" if on_now else "steel", 14, true, 4); var c := r.get_center() + Vector2(0, dn + 1); var p := PackedVector2Array()
	for i in 10: p.append(c + Vector2.from_angle(-PI / 2 + TAU * i / 10) * (11.0 if i % 2 == 0 else 5.0))
	h.draw_colored_polygon(p, Kit.AMB if picks(who).any(func(v): return v >= 0) or due(who) else Color("5d696c")); if due(who): Kit.dot(h, Vector2(r.end.x - 3, r.position.y + 3))
