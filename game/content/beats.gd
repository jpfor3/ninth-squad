class_name Beats
## What makes one mission different from the next. A mission in content/story.gd or content/jobs.gd may have these keys:
## "then"    a list of further parts; each is a small mission of its own and starts where the last one ended ("say" = headline and line)
## kind "run": everybody to pts[0]. "front": [from x, direction, speed], everything behind it comes down
## "holes"   rats climb out of the places that are not closed yet; "doors": they come out of these doors, the next one glows
## "shut"    every place you take shuts the nearest entrance; "cut": it sends the nearest wagon off; "wire": a live line between finished masts
## "tide"    the sea covers one place at a time; "stops": the cart stands still for so many seconds halfway
## "asleep"  so many sleeping rats, "watch": so many who only look on until halfway or until somebody shoots
## "echo"    beaten rats get up once more; "train": seconds between two freight trains; "trick": what a hunted rat does, see TRICKS
const KEYS := ["pts", "time", "sign", "friend", "holes", "doors", "shut", "cut", "wire", "tide", "stops", "asleep", "watch", "back", "thing", "word", "front", "home", "to", "what", "hp", "load", "pace", "most"]
const TRICKS := {"drop": "He runs from lane to lane", "ring": "Stun him and the bell stays silent", "beat": "Step back when he swings", "mend": "Hit him hard while he mends", "smoke": "He moves on after every few hits", "key": "One of three has the key. The right one runs"}
const FLOOD := 13.0
const RED := RatPack.RED
static var front := {}
static var sleepers: Array = []
static var alarm := true
static var woke := false
static var halt := -1.0       # seconds the cart still stands, -1 = has not stopped yet
static var closed: Array = []
static var coming := -1
static var wires: Array = []
static var rolling: Array = []
static var births: Array = []
static var sea := 0.0
static var under := 0
static var tick := 0.0
static var flee := 0.0
static var to := Vector2.ZERO
static var stage := 0
static var beat := 0.0        # until the next bell, blow or repair
static var warn := 0.0
static var mend := 0.0
static var dealt := 0.0
static var others: Array = []
static var known := false
static func has(k: String) -> bool: return Story.now.has(k)
static func clear() -> void:
	front = {}; sleepers = []; alarm = true; woke = false; halt = -1.0; closed = []; coming = -1; wires = []; rolling = []; births = []; sea = 0.0; under = 0; tick = 0.0; flee = 0.0; stage = 0; beat = 4.0; warn = 0.0; mend = 0.0; others = []; known = false
# ---------------------------------------------------------------- parts of a mission
static func setup(g) -> void:
	var gone := rolling; clear(); rolling = gone
	if has("front"): front = {"x": float(Story.now.front[0]), "dir": float(Story.now.front[1]), "v": float(Story.now.front[2]), "t": 1.6}
	if Story.now.kind == "run": Story.home = Story.clear_spot(g, Story.now.pts[0])
	var n: int = Story.now.get("asleep", Story.now.get("watch", 0)); alarm = n == 0
	for i in n:
		var p := Vector2.ZERO
		for k in 30:
			p = Vector2(randf_range(120, 1480), randf_range(260, 800))
			if has("watch"): p = Vector2(200 + i * 1200.0 / n, Story.cart.position.y + (105 if i % 2 else -105))
			p = Story.clear_spot(g, p)
			if g.cats.all(func(c): return g.dist(c.position, p) > 170) and sleepers.all(func(r): return r.position.distance_to(p) > 46): break
		var r: Actor = g.spawn("trooper" if i % 4 == 3 else "runner", p); r.stun = 9999.0; r.traits = []; sleepers.append(r)
		if has("asleep"): r.nap = 9999.0
## the next part, if there is one
static func next(g) -> bool:
	if not has("then") or Story.now.then.is_empty(): return false
	var q: Dictionary = Story.now.then.pop_front()
	for s in Story.spots: if is_instance_valid(s.node): s.node.queue_free()
	if is_instance_valid(Story.cart): g.decoys.erase(Story.cart); g.puff(Story.cart.position, 8); Story.cart.queue_free()
	for k in KEYS: Story.now.erase(k)
	Story.now.merge(q, true); Story.now["on"] = true; g.play("win", -4); Story.setup(g); g.hud.banner(q.say[0], q.say[1])
	if g.sim: print("next: %s t=%.0f hp=%s" % [q.say[0], g.run_time, g.cats.map(func(c): return int(c.hp))])
	return true
# ---------------------------------------------------------------- where rats come from
static func gate(g) -> Array:
	if has("doors"):
		var n: int = Story.now.doors.size(); var i := coming if coming >= 0 else randi() % n; coming = (i + 1 + randi() % (n - 1)) % n; return [Story.now.doors[i], Vector2(24, 0)]
	if has("holes") and Story.done >= 0:
		var a: Array = Story.spots.filter(func(s): return not s.ok and g.cats.all(func(c): return g.dist(c.position, s.p) > 95))
		if a: var s: Dictionary = a.pick_random(); g.puff(s.p, 4, "smoke", 40); return [s.p, Vector2(16, 0)]
	if closed: return g.gates[range(g.gates.size()).filter(func(i): return i not in closed).pick_random()]
	return []
static func quiet() -> bool: return not alarm      # nobody new comes while the street sleeps
static func asleep(r: Actor) -> bool: return not alarm and r in sleepers
static func wake(g) -> void:
	if alarm: return
	alarm = true; woke = true; g.play("horn", -4)
	for r in sleepers: if is_instance_valid(r) and not r.dead: r.stun = randf_range(0.1, 0.7); r.nap = 0.0
	g.say(g.cats[0].position + Vector2(0, -70), "They are awake" if has("asleep") else "Somebody shot", Kit.DOWN, 19)
# ---------------------------------------------------------------- a place is finished
static func taken(g, s: Dictionary) -> void:
	if has("shut") and closed.size() < g.gates.size() - 1:
		var b := -1; var bd := 1e9
		for i in g.gates.size(): if i not in closed and g.gates[i][0].distance_to(s.p) < bd: bd = g.gates[i][0].distance_to(s.p); b = i
		closed.append(b); g.play("gate"); g.say(s.p + Vector2(0, -72), "This side is shut", Kit.RIFT, 16)
	if has("cut"): roll(g, s.p)
	if has("wire"):
		if stage: wires.append([to, s.p])
		stage = 1; to = s.p
## the nearest wagon rolls off the map and takes everything on its way along
static func roll(g, p: Vector2) -> void:
	var list: Array = Maps.props(g.here); var b := -1; var bd := 1e9
	for i in list.size():
		if not str(list[i][0]).begins_with("wagon") or not g.prop_nodes[i].visible or rolling.any(func(q): return q.i == i): continue
		var d := Vector2(list[i][1] + 95, list[i][2]).distance_to(p); if d < bd: bd = d; b = i
	if b < 0: return
	g.open_prop(b); rolling.append({"i": b, "node": g.prop_nodes[b], "v": 0.0, "dir": -1.0 if list[b][1] + 95 < 800 else 1.0, "hit": []}); g.play("freight", -6); g.say(p + Vector2(0, -72), "There it goes", Kit.RIFT, 16)
static func wet(s: Dictionary) -> bool: return has("tide") and not s.ok and Story.spots.find(s) == under
static func halted() -> bool: return halt > 0
# ---------------------------------------------------------------- a frame
static func step(g, dt: float) -> void:
	for q in rolling: wagon(g, q, dt)
	rolling = rolling.filter(func(q): return q.node.visible)
	for q in births:
		q.t -= dt; if q.t > 0: continue
		var r: Actor = g.spawn(q.k, q.p); r.st["echo"] = 1; r.traits = []; r.max_hp *= 0.5; r.hp = r.max_hp; r.modulate = Color(0.75, 0.62, 1.3, 0.78); g.puff(q.p, 5, "smoke", 50)
	births = births.filter(func(q): return q.t > 0)
	if Story.now.is_empty() or Story.done < 0 or g.state != "play": return
	if not alarm: listen(g)
	if front: fall(g, dt)
	if wires: shock(g, dt)
	if has("tide"): flood(g, dt)
	if has("stops") and is_instance_valid(Story.cart):
		if halt > 0:
			halt -= dt
			if halt <= 0: halt = 0.0; g.say(Story.cart.position + Vector2(0, -66), "It rolls again", Kit.RIFT, 17)
		elif halt < 0 and Story.cart.position.distance_to(Story.home) < Story.cart_from.distance_to(Story.home) * 0.5: halt = Story.now.stops; g.play("snap"); g.hud.banner("A wheel is broken", "Hold the place around the cart until it is mended.")
	if Story.now.kind == "run" and g.cats.all(func(c): return c.down or g.dist(c.position, Story.home) < 90) and not g.cats[0].down: Story.done = 1
	if has("trick"): hunt(g, dt)
static func wagon(g, q: Dictionary, dt: float) -> void:
	q.v = minf(620, q.v + 420 * dt); q.node.position.x += q.v * q.dir * dt; var x: float = q.node.position.x; var y: float = q.node.position.y
	for r in g.rats.duplicate(): if r not in q.hit and r.position.x > x - 10 and r.position.x < x + 200 and absf(r.position.y - y + 13) < 30: q.hit.append(r); g.hurt_rat(r, 260.0 * Street.power(g), g.cats[0], Vector2(q.dir, 0.3), 300)
	if x < -260 or x > 1700: q.node.visible = false
static func listen(g) -> void:
	for r in sleepers:
		if not is_instance_valid(r) or r.dead or r.flash > 0 or g.cats.any(func(c): return not c.down and g.dist(c.position, r.position) < (58 if has("asleep") else 26)): wake(g); return
	for b in g.bullets: if b.k != "rat": wake(g); return
	if has("watch") and Story.cart.position.distance_to(Story.home) < Story.cart_from.distance_to(Story.home) * 0.5: wake(g)
static func fall(g, dt: float) -> void:
	front.t -= dt; tick -= dt
	if front.t > 0: return
	front.x += front.dir * front.v * dt; g.shake(1.2)
	if tick > 0: return
	tick = 0.45
	for c in g.cats: if not c.down and behind(c.position): g.hurt_cat(c, 9, Vector2(front.dir * 2.0, 0))
	if g.state != "play": return
	for r in g.rats.duplicate(): if behind(r.position) and not r.dead: g.hurt_rat(r, 60.0 * Street.power(g), null)
	for i in 3: g.puff(Vector2(front.x, randf_range(240, 830)), 2, "smoke", 90)
static func behind(p: Vector2) -> bool: return not front.is_empty() and front.t <= 0 and (p.x - front.x) * front.dir < 0
static func shock(g, dt: float) -> void:
	tick -= dt; if tick > 0: return
	tick = 0.3
	for r in g.rats.duplicate():
		if r.dead or not wires.any(func(w): return Geometry2D.get_closest_point_to_segment(r.position, w[0], w[1]).distance_to(r.position) < 15): continue
		if not r is Boss: r.stun = maxf(r.stun, 0.22)
		g.hurt_rat(r, 14.0 * Street.power(g), g.cats[0])
static func flood(g, dt: float) -> void:
	sea += dt; if sea < FLOOD: return
	sea = 0.0; var a := range(Story.spots.size()).filter(func(i): return not Story.spots[i].ok); if a.is_empty(): return
	if a.size() == 1: under = -1 if under == a[0] else a[0]
	else: a.erase(under); under = a.pick_random()
## a beaten rat comes back once
static func fell(g, r: Actor) -> void:
	if r in others: others.erase(r); g.say(r.position + Vector2(0, -60), "No key", Kit.SOFT, 17)
	if not has("echo") or r.st.has("echo") or r.elite or r is Boss or g.kills % 2 or r.position.x < 0: return
	births.append({"k": r.kind, "p": r.position, "t": 0.9}); g.total += 1
# ---------------------------------------------------------------- what a hunted rat does
static func hunt(g, dt: float) -> void:
	var m: Actor = Story.mark; if not is_instance_valid(m) or m.dead: return
	flee -= dt; beat -= dt; var k: float = m.hp / m.max_hp; var i: int = g.gates.size()
	match str(Story.now.trick):
		"drop", "smoke":
			var steps := 4 if Story.now.trick == "drop" else 5
			if k > 1.0 - (stage + 1.0) / steps: return
			stage += 1; var a := [Vector2(330, 520), Vector2(1270, 520), Vector2(800, 300), Vector2(800, 790), Vector2(250, 330), Vector2(1350, 790)].map(func(p): return Story.clear_spot(g, p)); a.sort_custom(func(p, q): return p.distance_to(m.position) > q.distance_to(m.position)); to = a[randi() % 2]
			if Story.now.trick == "drop": flee = 4.5; m.stun = 0; g.drop("scrap", m.position, 4); g.drop(["leather", "powder", "plate"].pick_random(), m.position, 1); g.say(m.position + Vector2(0, -66), "He runs", Color("ffcf7a"), 18)
			else: g.puff(m.position, 12, "smoke", 90); m.position = to; g.puff(to, 8, "smoke", 60); g.say(to + Vector2(0, -66), "Over there", Color("ffcf7a"), 18)
		"ring":
			if beat > 0 or m.stun > 0: return
			beat = 6.5; g.play("horn", -6); g.say(m.position + Vector2(0, -70), "The bell rings", Color("ffcf7a"), 17)
			if g.rats.size() < g.CAP - 3: var q: Array = g.gates[randi() % i]; for j in 3: g.spawn("runner", q[0] + q[1] * randf_range(-1, 1))
		"beat":
			if warn > 0:
				warn -= dt; if m.stun > 0: warn = 0.0; return
				if warn > 0: return
				g.play("drum", 0); g.shake(6); g.puff(m.position, 10, "smoke", 160)
				for c in g.cats: if not c.down and g.dist(c.position, m.position) < 118: g.hurt_cat(c, 15, (c.position - m.position).normalized() * 3.0)
			elif beat <= 0 and m.stun <= 0 and g.cats.any(func(c): return not c.down and g.dist(c.position, m.position) < 170): beat = 4.6; warn = 1.0; g.play("warn", -6)
		"mend":
			if mend > 0:
				mend -= dt
				if dealt - m.hp > m.max_hp * 0.045: mend = 0.0; m.stun = maxf(m.stun, 1.4); g.play("snap"); g.say(m.position + Vector2(0, -66), "The wrench slips", Kit.RIFT, 17)
				elif mend <= 0: m.hp = minf(m.max_hp, m.hp + m.max_hp * 0.09); g.say(m.position + Vector2(0, -66), "Mended", Color("a8ec84"), 17)
			elif beat <= 0 and k < 0.75 and m.stun <= 0: beat = 9.0; mend = 2.4; dealt = m.hp; g.say(m.position + Vector2(0, -66), "He mends his armour", Color("ffcf7a"), 17)
		"key":
			if stage == 0:
				stage = 1
				for j in 2: var r: Actor = g.spawn(m.kind, g.gates[(j * 2) % i][0]); r.elite = true; r.traits = []; r.max_hp = m.max_hp * 0.25; r.hp = r.max_hp; r.speed *= 0.8; others.append(r)
			others = others.filter(func(r): return is_instance_valid(r) and not r.dead)
			if beat <= 0 and g.cats.any(func(c): return not c.down and g.dist(c.position, m.position) < 210):
				beat = 5.0; flee = 1.8; var c: Actor = g.near_cat(m.position); to = Story.clear_spot(g, (m.position + (m.position - c.position).normalized() * 330).clamp(Vector2(120, 250), Vector2(1480, 820)))
				if not known: known = true; g.say(m.position + Vector2(0, -70), "He runs. He has the key", Color("ffcf7a"), 18)
## where a hunted rat wants to go instead of to the cats
static func drive(g, r: Actor, want: Vector2) -> Vector2:
	if r != Story.mark or not has("trick"): return want
	if mend > 0 or warn > 0: return Vector2.ZERO
	return g.steer(r, to, Story.path(g, "flee", to)) * 2.1 if flee > 0 and r.position.distance_to(to) > 30 else want
static func prey(g) -> Vector2:      # the arrow must not tell which one has the key
	var a: Array = others.filter(func(r): return is_instance_valid(r) and not r.dead); if known or a.is_empty(): return Story.mark.position
	a.append(Story.mark); a.sort_custom(func(p, q): return g.dist(p.position, g.cats[0].position) < g.dist(q.position, g.cats[0].position)); return a[0].position
# ---------------------------------------------------------------- words
static func note() -> String:
	if not alarm: return "Keep away from them and hold your fire" if has("asleep") else "They only watch. Do not shoot"
	if halt > 0: return "Hold on, %d s" % ceili(halt)
	if Story.now.kind == "run": return "Get out, it all comes down" if front else str(Story.now.get("tell", "Everybody to the circle"))
	if has("tide"): return "Take a place while it is dry, %d of %d" % [Story.done, Story.spots.size()]
	if has("holes"): return "Close the rifts, %d of %d" % [Story.done, Story.spots.size()]
	if has("trick") and Story.mark: return TRICKS[Story.now.trick] if not (Story.now.trick == "key" and known) else "He has the key"
	return ""
static func advice() -> String:
	if front or Story.now.kind == "run": return "Do not stop to fight on the way out. Dash through them."
	if has("asleep"): return "Walk round the sleeping rats. A shot or a paw beside them wakes the whole street."
	if has("trick"): return TRICKS[Story.now.trick] + "."
	if has("tide"): return "The blue ring shows which place the sea takes next. Go to the other one."
	if has("holes"): return "Rats climb out of the open rifts, but not while you stand beside one."
	if has("train"): return "Let the rats follow you over the track, and be off it when the bells ring."
	return ""
# ---------------------------------------------------------------- pictures in the circles
static func sign_name(k: String, on: bool) -> String:
	for s in ["mark_%s_%d" % [k, int(on)], "%s_%d" % [k, int(on)]]: if Art.man.has(s): return s
	return k
# ---------------------------------------------------------------- drawing
static func draw_ground(g, c: CanvasItem) -> void:
	if g.state != "play" or Story.now.is_empty(): return
	var t: float = g.run_time; var pu := 0.5 + 0.5 * sin(t * 5)
	if has("holes"): for s in Story.spots: if not s.ok: g.oval(c, s.p, 30, Color("0b0809")); g.oval(c, s.p, 30, Color("6b4a34"), 4); g.oval(c, s.p, 20 + 6 * pu, Color(RED, 0.35))
	if has("doors"): for i in Story.now.doors.size(): var p: Vector2 = Story.now.doors[i]; var on: bool = i == coming; g.oval(c, p, 26, Color(Color("ffd56a") if on else Color("8e9b99"), 0.12 + (0.25 * pu if on else 0.0))); if on: g.oval(c, p, 26, Color(Color("ffd56a"), 0.9), 2.4)
	for i in closed: var p: Vector2 = g.gates[i][0].clamp(Vector2(30, 60), Vector2(1570, 960)); var w: Vector2 = Vector2(0, 60) if i < 2 else Vector2(70, 0); c.draw_line(p - w, p + w, Color("11100f"), 14); c.draw_line(p - w, p + w, Kit.RIFT, 6)
	if has("tide"): for s in Story.spots: if wet(s): g.oval(c, s.p, 92, Color("2f8fc4", 0.55)); for j in 3: g.oval(c, s.p, 92 * fmod(t * 0.3 + j / 3.0, 1.0), Color(0.8, 0.95, 1, 0.45), 2); g.oval(c, s.p, 92, Color("bfe8ff"), 4, -PI / 2, -PI / 2 + TAU * (1 - sea / FLOOD))
	if front:
		var x: float = front.x; var far := 1660.0 if front.dir < 0 else -60.0; var r := Rect2(minf(x, far), 0, absf(far - x), 1000); c.draw_rect(r, Color(RED, 0.2 if front.t <= 0 or pu > 0.5 else 0.08)); c.draw_line(Vector2(x, 0), Vector2(x, 1000), RatPack.EDGE, 4)
	if Story.now.kind == "run" and Story.done >= 0: g.oval(c, Story.home, 90, Color(Kit.RIFT, 0.12 + 0.1 * pu)); g.oval(c, Story.home, 90, Kit.RIFT, 3)
	if is_instance_valid(Story.mark) and not Story.mark.dead:
		if warn > 0: g.oval(c, Story.mark.position, 118, Color(RED, 0.2)); g.oval(c, Story.mark.position, 118 * (1 - warn), Color(RED, 0.3)); g.oval(c, Story.mark.position, 118, RatPack.EDGE, 2)
		if mend > 0: g.oval(c, Story.mark.position, 34, Color("a8ec84"), 5, -PI / 2, -PI / 2 + TAU * (1 - mend / 2.4))
	for r in others: if is_instance_valid(r) and not r.dead and not known: g.oval(c, r.position, 30 + 4 * pu, Color("ff6a4a"), 3)
	if not alarm: for r in sleepers: if is_instance_valid(r): g.oval(c, r.position, 58 if has("asleep") else 26, Color(1, 0.8, 0.4, 0.25), 1.6)
static func draw_top(g, c: CanvasItem) -> void:
	for w in wires:
		var a: Vector2 = w[0] + Vector2(0, -40); var b: Vector2 = w[1] + Vector2(0, -40); var l := PackedVector2Array(); for i in 25: l.append(a.lerp(b, i / 24.0) + (Vector2(randf_range(-5, 5), randf_range(-7, 7)) if i % 24 else Vector2.ZERO))
		c.draw_polyline(l, Color(Street.VOLT, 0.35), 8, true); c.draw_polyline(l, Color("fff8c8"), 2.2, true)
