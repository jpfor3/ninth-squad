class_name Twist
## Variety in the fights: traits of the elite rats, and one event in every street of the Long Watch.
const TRAITS := {
	"plate": ["Plated elite", "His plate stops most of a hit. A trap breaks it at once.", Color("c3cdcb")],
	"split": ["Splitter", "He falls apart into three runners. Keep some room.", Color("ff9c5a")],
	"chief": ["Commander", "Rats in his ring are faster. Take him out first.", Color("ffd45a")],
	"rage": ["Berserker", "Below half health he starts to run.", Color("ff6a5a")]}
const EVENTS := {
	"tip": ["Tick's tip", "A rat with a full bag. Catch him before he leaves."],
	"pay": ["Pay day", "Double scrap, but the thieves know it too."],
	"shells": ["Stray shells", "Leave the red circles. They hurt rats even more."],
	"hoard": ["The Collector", "He eats what lies around. Beat him to get twice as much."],
	"supply": ["Supply drop", "Stand in the circle to open the crate."],
	"wire": ["Live wires", "Stay off the cables when they glow. Rats get stunned."],
	"wanted": ["Wanted", "Beat the marked rat in time. Each one pays more."],
	"light": ["Searchlight", "Rats in the light take 40% more damage."]}
const AREA := 130.0        # the ring of a Commander
const SHELL := 58.0
const FALL := 1.35         # warning before a shell lands
const OPEN := 8.0          # seconds to open the crate
const WIRE := 24.0         # half the width of the danger along a cable
const REST := 3.0          # a cable is quiet, warns, then is live
const WARN := 1.2
const LIVE := 0.5
const BEAM := 105.0
const HUNT := 14.0         # seconds for a marked rat
static var wires: Array[Dictionary] = []
static var mark := 0       # id of the marked rat
static var mark_t := 0.0
static var paid := 0       # marked rats beaten in a row
static var lamp := Vector2.INF
static var lamp_to := Vector2.INF
static var ev := ""        # the event of this wave
static var spot := Vector2.INF
static var part := 0.0     # of the crate, 0 to 1
static var inside := false
static var shells: Array[Dictionary] = []
static var next_shell := 0.0
static var births: Array[Vector2] = []
static var fast := {}      # rats near a Commander
static var look := 0.0
static var force := ""     # tests and test links: an event for every wave, "elites" or "none"
static var way := PackedInt32Array()
static var way_to := Vector2.INF
static func reset() -> void: ev = ""; spot = Vector2.INF; part = 0; inside = false; shells.clear(); births.clear(); fast.clear(); look = 0; way_to = Vector2.INF; next_shell = 4.0; wires.clear(); mark = 0; mark_t = 0; paid = 0; lamp = Vector2.INF; lamp_to = Vector2.INF
# ---------------------------------------------------------------- traits
static func grow(g, r: Actor) -> void:
	if force == "none" or g.wave < (8 if Story.now else 6): return
	var a := TRAITS.keys(); a.shuffle(); r.traits = a.slice(0, 2 if (g.wave >= 20 or Rank.on(g, 7)) and Story.now.is_empty() else 1)
	if "plate" in r.traits: r.plate = r.max_hp * 0.35
	if g.sim or g.hud.ban: return
	for k in r.traits: if "trait_" + k not in Save.d.taught: Save.d.taught.append("trait_" + k); g.hud.banner(TRAITS[k][0], TRAITS[k][1]); return      # explained once
static func on_hurt(g, r: Actor, dmg: float, trap: bool) -> float:
	if r.plate <= 0: return dmg
	var cut := minf(dmg * 0.7, r.plate); r.plate = 0.0 if trap else r.plate - cut
	if r.plate <= 0: g.play("clang", -3); g.puff(r.position + Vector2(0, -14), 4, "muzzle", 70, 0.5); g.say(r.position + Vector2(0, -56), "Plate broken", Kit.RIFT, 14)
	return dmg if trap else dmg - cut
static func pace(r: Actor) -> float: return (1.3 if fast.has(r.get_instance_id()) else 1.0) * (1.5 if "rage" in r.traits and r.hp < r.max_hp * 0.5 else 1.0)
static func on_kill(g, r: Actor, src) -> void:
	if src != null and "split" in r.traits: for i in 3: births.append(r.position + Vector2.from_angle(TAU * i / 3.0) * 16)
	if src != null and g.kills % 8 == 0 and Watch.on(g, "stubborn"): births.append(r.position); g.say(r.position + Vector2(0, -50), "Up again", TRAITS.rage[2], 14)
	if ev == "wanted" and r.get_instance_id() == mark: bounty(g, r)
	if not special(r): return
	g.find(Save.loot(g.wave, 1), r.position); g.say(r.position + Vector2(0, -60), "Got him", Kit.RIFT, 18); g.play("win", -8)
	for k in r.st.get("food", {}): g.drop(k, r.position, r.st.food[k] * 2)
# ---------------------------------------------------------------- events
static func due(g, n: int) -> String:      # which event wave n has, "" for none
	if Story.now or Watch.is_boss(g, n): return ""
	if force in EVENTS: return force
	if force == "none": return ""
	var i := (n - 1) / 5
	if i == 0: return "tip" if n == 4 else ""
	return Watch.mix(Watch.dice(g.run_seed, 1999), EVENTS.keys())[i % EVENTS.size()] if (n - 1) % 5 == Watch.dice(g.run_seed, 2000 + i).randi_range(1, 3) else ""
## called when the queue of a wave is ready
static func begin(g) -> void:
	ev = due(g, g.wave); var q: Array[String] = g.queue
	if force == "elites": q.clear(); for i in 9: q.append("elite")
	match ev:
		"tip": q.insert(mini(6, q.size()), "tip")
		"hoard": q.insert(q.size() / 3, "hoard")
		"pay": for i in 4: q.erase("runner"); q.insert(q.size() * (i + 1) / 6, "thief")
		"supply":
			var a := [Story.W, Story.E, Story.N, Story.S].filter(func(p): return g.start_at.distance_to(p) > 120 and not g.solid(p, 12)); spot = Watch.mix(Watch.dice(g.run_seed, 3000 + g.wave), a)[0]
		"wire": lay(g)
		"light": lamp = Maps.LIST[g.here].centre; lamp_to = lamp
static func line(g) -> String: return "%s: %s" % EVENTS[ev] if ev else ""
static func note(g) -> String:      # the strip below the wave
	match ev:
		"tip", "hoard":
			for r in g.rats:
				if special(r): return "Tick's tip: gone in %d s" % ceili(maxf(0, r.revive)) if r.state == "tip" else "The Collector: %d eaten" % r.st.n if ev == "hoard" else "He is getting away"
		"pay": return "Double scrap"
		"supply": if spot != Vector2.INF: return "Opening: %d%%" % int(part * 100) if inside else "Supply crate"
		"shells": if g.queue or g.rats: return "Stray shells"
		"wire": if g.queue or g.rats: return "Live wires"
		"light": if g.queue or g.rats: return "Searchlight"
		"wanted": if g.queue or g.rats: return "Marked rat: %d s" % ceili(mark_t) if mark else "Beaten in a row: %d" % paid
	return ""
static func aim(g) -> Vector2:      # for the big arrow
	if ev == "supply": return spot if not inside else Vector2.INF
	if ev == "wanted": var w := wanted(g); return w.position if w else Vector2.INF
	for r in g.rats: if special(r): return r.position
	return Vector2.INF
static func scrap() -> int: return 2 if ev == "pay" else 1
static func special(r: Actor) -> bool: return r.st.has("ev")
static func waits() -> bool: return spot != Vector2.INF and inside      # the wave does not end while you open the crate
static func dress(g, r: Actor, kind: String) -> void:
	r.st = {"ev": kind, "go": -1, "n": 0, "food": {}}; r.elite = true; r.state = kind; r.radius = 10; var k: float = 1 + 0.08 * (g.wave - 1)
	if kind == "tip": r.max_hp = 220 * k; r.speed = 92; r.revive = 30; r.ammo = 12
	else: r.max_hp = 420 * k; r.speed = 86
	r.hp = r.max_hp
static func tick(g, r: Actor, dt: float, tg: Actor, d: float, dir: Vector2) -> Vector2:
	if r.state == "tip": return tip(g, r, dt, d, dir)
	var best: Dictionary = {}; var bd := 420.0
	if r.st.n < 20: for q in g.drops: if q.k in ["scrap", "leather", "powder", "plate"] and q.node.position.distance_to(r.position) < bd: bd = q.node.position.distance_to(r.position); best = q
	if best.is_empty() or d < 40: return RatPack.bite(g, r, tg, d, dir, 11.0) if r.state != "hoard" else hungry(r)
	if bd < 20: g.drops.erase(best); best.node.queue_free(); r.st.food[best.k] = r.st.food.get(best.k, 0) + best.n; r.st.n += best.n; r.scale = Vector2.ONE * (1 + 0.02 * mini(20, r.st.n)); g.play("pick", -12); return Vector2.ZERO
	r.state = ""; return g.steer(r, best.node.position) if g.clear_shot(r.position, best.node.position) else g.steer(r, tg.position)
static func hungry(r: Actor) -> Vector2: r.state = ""; return Vector2.ZERO
## runs from gate to gate, away from cats, then leaves like a thief
static func tip(g, r: Actor, dt: float, d: float, dir: Vector2) -> Vector2:
	r.revive -= dt
	if r.revive <= 0: r.state = "loot"; r.revive = 16; return Vector2.ZERO
	var to: Vector2 = door(g, r.st.go) if r.st.go >= 0 else r.position
	if r.position.distance_to(to) < 50:
		var a: Array = range(g.gates.size()).filter(func(i): return i != r.st.go and door(g, i).distance_to(r.position) > 200); r.st.go = a.pick_random(); to = door(g, r.st.go)
	if way_to != to: way_to = to; way = g.fill(PackedInt32Array(), [to])
	return (g.steer(r, to, way) - (dir * 0.5 if d < 110 else Vector2.ZERO)).normalized()
static func door(g, i: int) -> Vector2: return g.gates[i][0].clamp(Vector2(70, 70), g.MAP - Vector2(70, 70))
static func step(g, dt: float) -> void:
	for p in births: var r: Actor = g.spawn("runner", p); g.collide(r, false); g.total += 1
	births.clear(); look -= dt; if Watch.on(g, "gulls"): gulls(g)
	if look <= 0:
		look = 0.25; fast.clear()
		for c in g.rats: if "chief" in c.traits: for r in g.rats: if r != c and not r is Boss and g.dist(r.position, c.position) < AREA: fast[r.get_instance_id()] = 1
	for r in g.rats: if special(r) and absf(r.vel.x) > 4: r.face = signf(r.vel.x); r.body.scale.x = absf(r.body.scale.x) * r.face * r.art_face
	if ev == "shells": bombard(g, dt)
	if ev == "wire": current(g, dt)
	if ev == "wanted": poster(g, dt)
	if ev == "light" and lamp != Vector2.INF:
		if lamp.distance_to(lamp_to) < 8: lamp_to = (Maps.LIST[g.here].centre + Vector2.from_angle(randf() * TAU) * Vector2(300, 170) * randf_range(0.3, 1)).clamp(Vector2(140, 140), g.MAP - Vector2(140, 140))
		lamp = lamp.move_toward(lamp_to, 42 * dt)
	if ev == "supply" and spot != Vector2.INF:
		inside = g.cats.any(func(c): return not c.down and not c.bot and g.dist(c.position, spot) < 50)
		if inside: part += dt / OPEN
		if part >= 1: unpack(g)
# ---------------------------------------------------------------- cables, the marked rat, the light
static func lay(g) -> void:      # two cables across open ground, the same ones for everybody in this run
	var r := Watch.dice(g.run_seed, 4000 + g.wave); var mid: Vector2 = Maps.LIST[g.here].centre
	for i in 60:
		if wires.size() >= 2: return
		var p := mid + Vector2.from_angle(r.randf() * TAU) * Vector2(260, 150) * r.randf_range(0.35, 1); var v := Vector2.from_angle(r.randf_range(-0.6, 0.6) + PI / 2 * (i % 2)) * 95; var free := wires.all(func(w): return w.p.distance_to(p) > 170)
		for k in 9: if g.solid(p + v * (k / 4.0 - 1), 14): free = false; break
		if free: wires.append({"p": p, "a": p - v, "b": p + v, "t": -REST - 1.5 * wires.size(), "hit": {}})
static func warns(w: Dictionary) -> bool: return w.t > -WARN
static func on_wire(p: Vector2, more := 0.0) -> bool: return wires.any(func(w): return warns(w) and Feel.on_line(p, w.a, w.b, WIRE + more))
static func current(g, dt: float) -> void:      # t runs from -REST to LIVE; above 0 the cable is live
	for w in wires:
		if not warns(w) and g.queue.is_empty() and g.rats.is_empty(): continue
		var was: float = w.t; w.t += dt
		if was < 0 and w.t >= 0: w.hit = {}; g.play("clang", -4); g.puff(w.p, 5, "muzzle", 110, 0.6)
		if w.t >= LIVE: w.t = -REST
		if w.t < 0: continue
		for r in g.rats.duplicate():
			if r.dead or w.hit.has(r.get_instance_id()) or Recruits.flies(r) or not Feel.on_line(r.position, w.a, w.b, WIRE): continue
			w.hit[r.get_instance_id()] = 1; r.stun = maxf(r.stun, 0.8 if r.elite else 1.8); g.hurt_rat(r, 45.0 * (1 + 0.08 * g.wave), null)
		for c in g.cats + g.decoys:
			if not c.down and not w.hit.has(c.get_instance_id()) and Feel.on_line(c.position, w.a, w.b, WIRE): w.hit[c.get_instance_id()] = 1; g.hurt_cat(c, 16.0, Vector2.ZERO)
		if g.state != "play": return
static func wanted(g) -> Actor:
	if mark: for r in g.rats: if r.get_instance_id() == mark: return r
	return null
static func poster(g, dt: float) -> void:
	mark_t -= dt
	if mark and wanted(g) == null: mark = 0; mark_t = 1.0      # he left by himself
	if mark and mark_t <= 0: g.say(wanted(g).position + Vector2(0, -60), "Too late", Kit.SOFT, 15); mark = 0; mark_t = 1.5; paid = 0
	if mark or mark_t > 0: return
	var a: Array = g.rats.filter(func(r): return not r is Boss and not r.dead and not special(r) and r.position.clamp(Vector2(30, 30), g.MAP - Vector2(30, 30)) == r.position)
	if a: mark = a.pick_random().get_instance_id(); mark_t = HUNT
static func gulls(g) -> void:      # what lies around blinks, then it is gone
	for d in g.drops.duplicate():
		if d.k == "fire": continue
		d.node.modulate.a = 0.35 if d.t > 5.5 and int(d.t * 6) % 2 else 1.0
		if d.t > 8: g.drops.erase(d); d.node.queue_free()
static func bounty(g, r: Actor) -> void:
	mark = 0; mark_t = 1.0; paid += 1; g.drop("scrap", r.position, mini(2 * paid, 10)); g.say(r.position + Vector2(0, -60), "%d in a row" % paid if paid > 1 else "Got him", Story.GOAL, 17); g.play("win", -12)
	if paid == 5: g.find(Save.loot(g.wave, 1), r.position)
## automatic aim takes the marked rat first, unless another one is at your throat
static func prey(g, c: Actor) -> Vector2:
	if ev != "wanted": return Vector2.ZERO
	var r := wanted(g); if r == null or g.dist(r.position, c.position) > g.reach(c) or not g.clear_shot(c.position, r.position) or Recruits.skip(c, r): return Vector2.ZERO
	for a in g.rats: if a != r and g.dist(a.position, c.position) < 50: return Vector2.ZERO
	return r.position + Vector2(0, -12 - Recruits.high(r))
static func lit(g, r: Actor) -> float: return 1.4 if ev == "light" and lamp != Vector2.INF and g.dist(r.position, lamp) < BEAM else 1.0
static func pull(g, c: Actor) -> Vector2: return (lamp - c.position).normalized() * 0.4 if ev == "light" and lamp != Vector2.INF and g.dist(c.position, lamp) > BEAM else Vector2.ZERO      # a bot that leads fights near the light
static func unpack(g) -> void:
	var p := spot; spot = Vector2.INF; inside = false; g.play("win", -4); g.say(p + Vector2(0, -50), "Crate open", Kit.RIFT, 18); g.puff(p, 8)
	g.drop("scrap", p, 10); g.drop("medkit", p); for k in ["leather", "powder", "plate"]: g.drop(k, p, 4)
	for c in g.cats: c.traps = g.max_traps(c)
	g.find(Save.loot(g.wave, 1), p)
static func bombard(g, dt: float) -> void:
	next_shell -= dt
	if next_shell <= 0 and (g.queue or g.rats.size() > 2):
		next_shell = randf_range(2.4, 3.4); var c: Actor = g.cats.pick_random()
		for i in 2 + mini(2, g.wave / 12):
			var from: Vector2 = c.position + c.vel * 0.6 if i == 0 or g.rats.is_empty() else g.rats.pick_random().position
			var p := from + Vector2.from_angle(randf() * TAU) * randf_range(0, 34); if not g.in_wall(p) and p.clamp(Vector2(20, 20), g.MAP - Vector2(20, 20)) == p: shells.append({"p": p, "t": FALL + i * 0.25})
	for s in shells.duplicate():
		s.t -= dt
		if s.t > 0: continue
		shells.erase(s); g.boom(s.p, SHELL, 60.0 * (1 + 0.08 * g.wave), null)
		for c in g.cats + g.decoys: if not c.down and g.dist(c.position, s.p) < SHELL: g.hurt_cat(c, 18.0, (c.position - s.p).normalized() * 2.5)
		if g.state != "play": return
# ---------------------------------------------------------------- drawing
static func draw_ground(g, c: CanvasItem) -> void:
	if g.state != "play": return
	for r in g.rats: if "chief" in r.traits: g.oval(c, r.position, AREA, Color(TRAITS.chief[2], 0.06)); g.oval(c, r.position, AREA, Color(TRAITS.chief[2], 0.5), 1.4)
	for s in shells: var k := 1 - clampf(s.t / FALL, 0, 1); g.oval(c, s.p, SHELL, Color(RatPack.RED, 0.2)); g.oval(c, s.p, SHELL * k, Color(RatPack.RED, 0.28)); g.oval(c, s.p, SHELL, RatPack.EDGE, 1.6)
	for w in wires: cable(g, c, w)
	if ev == "light" and lamp != Vector2.INF: for i in 4: g.oval(c, lamp, BEAM * (1 - i * 0.17), Color(1, 0.96, 0.8, 0.075))
	if ev == "light" and lamp != Vector2.INF: g.oval(c, lamp, BEAM, Color(1, 0.96, 0.8, 0.75), 2)
	var hunted := wanted(g)
	if hunted: g.oval(c, hunted.position, 24, Color(Story.GOAL, 0.2)); g.oval(c, hunted.position, 24, Color(Story.GOAL, 0.35), 3); g.oval(c, hunted.position, 24, Story.GOAL, 3, -PI / 2, -PI / 2 + TAU * clampf(mark_t / HUNT, 0, 1))
	if ev == "supply" and spot != Vector2.INF:
		var v: Color = Story.GOAL; g.oval(c, spot, 50, Color(v, 0.16)); g.oval(c, spot, 50, Color(v, 0.9), 2.4); if part > 0: g.oval(c, spot, 50, Kit.RIFT, 5, -PI / 2, -PI / 2 + TAU * part)
		Art.blit(c, "crate", spot + Vector2(-17, 8))
static func cable(g, c: CanvasItem, w: Dictionary) -> void:
	var n: Vector2 = (w.b - w.a).normalized().orthogonal(); var a := PackedVector2Array(); var live: bool = w.t >= 0; var k := clampf(1 + w.t / WARN, 0, 1)
	for i in 17: a.append(w.a.lerp(w.b, i / 16.0) + n * sin(i * 1.15 + w.p.x) * 6)
	if warns(w):
		c.draw_line(w.a, w.b, Color(RatPack.RED, 0.2 + 0.2 * k), WIRE * 2); for s in [-1, 1]: c.draw_line(w.a + n * WIRE * s, w.b + n * WIRE * s, RatPack.EDGE, 1.6, true)
	c.draw_polyline(a, Color("0b1113"), 6, true); c.draw_polyline(a, Color("39464a").lerp(Color("ff8a4a"), k), 3, true)
	for q in [w.a, w.b]: c.draw_circle(q, 7, Color("0b1113")); c.draw_circle(q, 5, Color("7d8a8c")); c.draw_circle(q, 2.4, Color("ffb35a") if warns(w) else Color("2a3437"))
	if live:
		var z := PackedVector2Array(); for i in 13: z.append(w.a.lerp(w.b, i / 12.0) + n * (0 if i in [0, 12] else (Feel.dice.randf_range(-13, 13))))
		c.draw_polyline(z, Color(1, 0.75, 0.4, 0.6), 6, true); c.draw_polyline(z, Color(1, 0.98, 0.9), 2.2, true)
static func draw_top(g, c: CanvasItem) -> void:
	if g.state != "play": return
	if ev == "light" and lamp != Vector2.INF: var far := lamp + Vector2(260, -640); c.draw_polygon(PackedVector2Array([far, lamp + Vector2(BEAM, 0), lamp + Vector2(-BEAM, 0)]), PackedColorArray([Color(1, 0.96, 0.8, 0.0), Color(1, 0.96, 0.8, 0.1), Color(1, 0.96, 0.8, 0.1)]))
	for s in shells: if s.t < 0.3: var p: Vector2 = s.p + Vector2(0, -s.t * 1100); c.draw_line(p + Vector2(0, -34), p, Color(1, 0.8, 0.5, 0.5), 4, true); c.draw_circle(p, 6, Color("0b1113")); c.draw_circle(p, 4, Color("ff8a4a"))
	for r in g.rats:
		if r.plate > 0: c.draw_rect(Rect2(r.position + Vector2(-16, -57), Vector2(32, 4)), Color("0b1113")); c.draw_rect(Rect2(r.position + Vector2(-15, -56), Vector2(30 * r.plate / (r.max_hp * 0.35), 2)), TRAITS.plate[2])
		for i in r.traits.size(): badge(c, r.position + Vector2((i - (r.traits.size() - 1) / 2.0) * 21, -70), r.traits[i])
## a sign with its own shape for every trait, so it does not depend on colour
static func badge(c: CanvasItem, p: Vector2, k: String, z := 1.0) -> void:
	var col: Color = TRAITS[k][2]; c.draw_circle(p, 10.5 * z, Color("0b1113")); c.draw_arc(p, 9.2 * z, 0, TAU, 24, col, 1.5 * z, true)
	match k:
		"plate": c.draw_colored_polygon(PackedVector2Array([p + Vector2(-5, -5) * z, p + Vector2(5, -5) * z, p + Vector2(5, 1) * z, p + Vector2(0, 6) * z, p + Vector2(-5, 1) * z]), col)
		"split": for a in 3: c.draw_circle(p + Vector2.from_angle(TAU * a / 3.0 - PI / 2) * 3.8 * z, 2.5 * z, col)
		"chief": for y in [-4.0, 0.5]: c.draw_polyline(PackedVector2Array([p + Vector2(-5, y + 3.5) * z, p + Vector2(0, y - 0.5) * z, p + Vector2(5, y + 3.5) * z]), col, 2.4 * z, true)
		"rage": c.draw_colored_polygon(PackedVector2Array([p + Vector2(2, -7) * z, p + Vector2(-5, 1) * z, p + Vector2(-0.5, 1) * z, p + Vector2(-2, 7) * z, p + Vector2(5, -1.5) * z, p + Vector2(0.5, -1.5) * z]), col)
