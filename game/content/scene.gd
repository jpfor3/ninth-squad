class_name Street
## What reacts on the five streets: fuel barrels (Crossroads), a freight train (Rail yard), puddles that conduct and freeze (Harbour),
## gates and floor spikes (Rat citadel), the third rail (Line Nine). Levers work by standing close or by shooting at them.
## Pictures: bake/pack_street.py. Red always hurts cats, turquoise and yellow never do.
const RED := RatPack.RED
const EDGE := RatPack.EDGE
const VOLT := Color("ffe45a")
const KEGS := [[Vector2(585, 428), Vector2(1012, 440), Vector2(690, 690), Vector2(920, 338), Vector2(190, 600), Vector2(1425, 440)], [], [], [], []]
const LEVERS := [[], [["train", Vector2(932, 520)]], [["volt", Vector2(806, 560)], ["crane", Vector2(1000, 330)]], [["gate", Vector2(922, 268)], ["gate", Vector2(938, 806)]], [["rail", Vector2(908, 534)]]]
const POOLS := [[Vector2(548, 500), 95.0], [Vector2(1040, 500), 95.0], [Vector2(806, 372), 75.0], [Vector2(806, 676), 75.0]]
const GATES := [[2, 690.0, 910.0, 196.0], [3, 640.0, 960.0, 966.0]]      # which entrance, from x to x, y
const GRATES := [[Vector2(515, 394), 0.0], [Vector2(1095, 602), 0.0], [Vector2(515, 602), 2.8], [Vector2(1095, 394), 2.8]]
const RAILS := [470.0, 590.0]
const ROW := 590.0         # the track of the freight train
const HALF := 28.0
const NEAR := 40.0         # this close pulls a lever
const LONG := 812.0
const WARN := 2.4          # before the train
const BANG := 82.0
const FUSE := 1.1
const REST := {"train": 28.0, "volt": 16.0, "gate": 24.0, "rail": 26.0, "crane": 9.0}
const SHUT := 8.0          # seconds a gate stays shut
const LIVE := 4.0          # seconds the rails stay live
const BEAT := 5.6          # the rhythm of the spikes: quiet, 1 s warning, 0.8 s up
const TEACH := {
	"keg": ["Fuel barrels", "Shoot one when rats stand beside it, then leave the red circle."],
	"train": ["Freight train", "It runs over cats and rats. Leave the red track."],
	"lever_train": ["Signal lever", "Stand beside it or shoot it, and the freight train comes."],
	"lever_volt": ["Fuse box", "Stand beside it or shoot it. Every puddle shocks the rats in it."],
	"spark": ["Charged water", "A Sparker charges his puddle. Leave it, or stop him first."],
	"ice": ["Ice", "Frost freezes a puddle. Rats slip on it."],
	"lever_gate": ["Gate lever", "Stand beside it or shoot it to shut this entrance for a while."],
	"lever_crane": ["Crane lever", "Stand beside it or shoot it. The crane moves two containers."],
	"spikes": ["Floor spikes", "They rise in a steady rhythm. Red plates are next."],
	"lever_rail": ["Breaker", "Stand beside it or shoot it. Both tracks go live, so stay off them."]}
static var kegs: Array[Dictionary] = []
static var levers: Array[Dictionary] = []
static var pools: Array[Dictionary] = []
static var gates: Array[Dictionary] = []
static var grates: Array[Dictionary] = []
static var lights: Array[Sprite2D] = []      # at the crossing
static var train := {}
static var rail := {}
static var nodes: Array[Node] = []
static var clock := 0.0
static var next := 0.0      # seconds until the train comes by itself
static var runs := 0
static var wave := -1
static var look := 0.0
static var force := false      # test links
static var hook := {"t": 0.0, "down": false}      # the crane in the harbour
static var glow := 0.0      # the cables of the fuse box
# ---------------------------------------------------------------- build
static func add(g, n: Node2D, p: Vector2) -> Node2D: n.position = p; g.world.add_child(n); nodes.append(n); return n
## called when a map is loaded
static func build(g) -> void:
	for n in nodes: if is_instance_valid(n): n.queue_free()
	nodes.clear(); kegs.clear(); levers.clear(); pools.clear(); gates.clear(); grates.clear(); lights.clear(); train = {}; rail = {}; clock = 0; next = 0; runs = 0; wave = -1; glow = 0; hook = {"t": 0.0, "down": false}
	if Story.now.get("kind", "") == "drill" or not Art.man.has("keg_0"): return
	for p in KEGS[g.here]: kegs.append({"p": p, "hp": 45.0, "lit": 0.0, "max": FUSE, "gone": 0.0, "by": null, "node": add(g, Art.sprite("keg_0"), p)})
	for q in LEVERS[g.here]: levers.append({"k": q[0], "p": q[1], "cd": 0.0, "hold": 0.0, "hurt": 0.0, "left": true, "i": levers.size(), "pic": "", "node": add(g, Art.sprite("lever_%s_0" % pic(q[0])), q[1])})
	if g.here == 1: for p in [Vector2(676, 552), Vector2(918, 648)]: lights.append(add(g, Art.sprite("cross_0"), p))
	if g.here == 2: for q in POOLS: pools.append({"p": q[0], "r": q[1] * Nights.deep(), "pic": "a" if q[1] > 80 else "b", "cd": 0.0, "zap": 0.0, "want": "", "by": null, "ice": 0.0, "cold": 0.0, "slid": {}, "warn": 0.0, "foe": null})
	if g.here == 3:
		for q in GATES:
			var n := Node2D.new(); var w: float = q[2] - q[1]; var many := roundi(w / 44.0)
			for i in many: var s := Art.sprite("bars"); s.position.x = i * w / many; s.scale.x *= w / many / 44.0; n.add_child(s)
			n.visible = false; gates.append({"at": q[0], "a": q[1], "b": q[2], "y": q[3], "warn": 0.0, "shut": 0.0, "up": 0.0, "by": null, "rect": Rect2(q[1], q[3] - 16, w, 20), "cells": [], "node": add(g, n, Vector2(q[1], q[3]))})
		for q in GRATES: grates.append({"p": q[0], "at": q[1], "hit": []})
	if g.here == 4: rail = {"warn": 0.0, "live": 0.0, "tick": 0.0, "by": null}
static func pic(k: String) -> String: return {"rail": "volt", "crane": "gate"}.get(k, k)
static func power(g) -> float: return 1.0 + 0.08 * (g.wave - 1)      # as much stronger as the rats
static func who(a) -> Actor: return a if is_instance_valid(a) else null
static func inside(g, p: Vector2, q: Dictionary) -> bool: return g.dist(p, q.p) < q.r
# ---------------------------------------------------------------- hooks
## a shot that is not a bullet runs from a to b
static func beam(g, c: Actor, a: Vector2, b: Vector2, dmg: float) -> void:
	for k in kegs: if g.dist(Geometry2D.get_closest_point_to_segment(k.p, a, b), k.p) < 20: shot(g, k, dmg, c)
	for l in levers: if g.dist(Geometry2D.get_closest_point_to_segment(l.p, a, b), l.p) < 20: knock(g, l, dmg, c)
static func shot(g, k: Dictionary, dmg: float, by) -> void:
	if k.gone > 0 or k.lit > 0: return
	k.hp -= dmg; k.node.modulate = Color(1.8, 1.8, 1.8)
	if k.hp <= 0: light(g, k, FUSE, by)
static func light(g, k: Dictionary, t: float, by) -> void:
	if k.gone > 0 or k.lit > 0: return
	k.lit = t; k.max = t; k.by = by; Art.put(k.node, "keg_1"); g.play("fuse", -6, 0.1)
static func on_boom(g, p: Vector2, r: float, by) -> void:
	for k in kegs: if g.dist(k.p, p) < r + 8: light(g, k, 0.75, by)
	for l in levers: if g.dist(l.p, p) < r and by != null: knock(g, l, 60, by)
## storm or frost touches somebody or something at p
static func wet(p: Vector2, r: float, el: String, by) -> void:
	if pools.is_empty() or el not in ["storm", "frost"]: return
	for q in pools:
		if Vector2(p.x - q.p.x, (p.y - q.p.y) / 0.7).length() > q.r + r or q.ice > 0 or q.warn > 0: continue
		if (q.cd if el == "storm" else q.cold) <= 0: q.want = el; q.by = by
## the entrances that are open
static func open(g) -> Array:
	if not gates.any(func(q): return q.shut > 0 or q.warn > 0): return g.gates
	var shut := gates.filter(func(q): return q.shut > 0 or q.warn > 0).map(func(q): return q.at)
	return range(g.gates.size()).filter(func(i): return i not in shut).map(func(i): return g.gates[i])
## auto aim takes a barrel when at least three rats stand beside it and no cat does
static func mark(g, c: Actor) -> Vector2:
	for k in kegs:
		if k.gone > 0 or k.lit > 0 or g.dist(k.p, c.position) > g.reach(c) * 0.95 or g.cats.any(func(a): return not a.down and g.dist(a.position, k.p) < BANG + 16): continue
		if g.rats_in(k.p, BANG - 14) >= 3 and g.clear_shot(c.position, k.p): return k.p + Vector2(0, -16)
	return Vector2.ZERO
## the way out of what is announced at p, zero where it is safe; bots keep a little more distance (m)
static func away(g, p: Vector2, m := 0.0) -> Vector2:
	for k in kegs: if k.lit > 0 and g.dist(p, k.p) < BANG + m: return (p - k.p).normalized() if p.distance_to(k.p) > 1 else Vector2.UP
	if train and absf(p.y - ROW) < HALF + m and (train.x - p.x) * train.dir < LONG: return Vector2(0, 1 if p.y > ROW else -1)
	for q in pools: if q.warn > 0 and g.dist(p, q.p) < q.r + m: return (p - q.p).normalized() if p.distance_to(q.p) > 1 else Vector2.UP
	for q in gates: if q.warn > 0 and q.rect.grow(10 + m).has_point(p): return Vector2(0, 1 if q.y < 500 else -1)
	for q in grates: if phase(q) >= BEAT - 1.8 and on_grate(p, q, m): return Vector2(signf(p.x - q.p.x + 0.1), 0)
	if rail and (rail.warn > 0 or rail.live > 0): for y in RAILS: if absf(p.y - y) < 34 + m: return Vector2(0, 1 if p.y > y else -1)
	return Vector2.ZERO
# ---------------------------------------------------------------- a frame
static func step(g, dt: float) -> void:
	clear_signs(g, dt)
	if g.wave != wave:
		wave = g.wave; next = Watch.dice(g.run_seed, 4100 + wave).randf_range(8.0, 18.0); if Story.now.has("train"): next = 7.0
		if train: stop()
		if rail: rail.warn = 0; rail.live = 0
	glow -= dt; look -= dt
	if look <= 0: look = 0.25; explain(g)
	if kegs or levers: bullets(g, dt)
	if kegs: tick_kegs(g, dt)
	for l in levers: tick_lever(g, l, dt)
	if hook.t > 0: carry(g, dt)
	if g.state == "play" and g.here == 1: tick_train(g, dt)
	if g.state == "play" and pools: tick_pools(g, dt)
	if g.state == "play" and gates: tick_gates(g, dt)
	if g.state == "play" and grates: tick_grates(g, dt)
	if g.state == "play" and rail: tick_rail(g, dt)
static func bullets(g, dt: float) -> void:
	for b in g.bullets:
		if b.k == "rat": continue
		var to: Vector2 = b.p + b.v * dt
		for k in kegs:
			if k.gone > 0 or k.lit > 0 or absf(b.p.x - k.p.x) > 60: continue
			var s := k.p + Vector2(0, -17) as Vector2
			if Geometry2D.get_closest_point_to_segment(s, b.p, to).distance_to(s) < 16: shot(g, k, b.d, b.by); b.l = 0.0      # a rocket goes off here
		for l in levers:
			var s := l.p + Vector2(0, -28) as Vector2
			if absf(b.p.x - s.x) < 60 and Geometry2D.get_closest_point_to_segment(s, b.p, to).distance_to(s) < 16: knock(g, l, b.d, b.by)
# ---------------------------------------------------------------- fuel barrels
static func tick_kegs(g, dt: float) -> void:
	for k in kegs:
		k.node.modulate = k.node.modulate.lerp(Color.WHITE, minf(1, dt * 12))
		if k.gone > 0:      # a new one, once nobody stands there
			k.gone -= dt
			if k.gone <= 0 and (g.rats_in(k.p, 60) > 0 or g.cats.any(func(c): return g.dist(c.position, k.p) < 60)): k.gone = 0.5
			if k.gone <= 0: k.hp = 45.0; k.node.visible = true; Art.put(k.node, "keg_0"); g.puff(k.p, 3, "smoke", 30, 0.7)
			continue
		if k.lit > 0:
			k.lit -= dt
			if k.lit <= 0: burst(g, k)
			if g.state != "play": return
			continue
		for a in g.rats + g.cats:
			if a is Boss: continue
			var d: Vector2 = a.position - k.p; var m: float = 10.0 + a.radius * 0.6; var l := Vector2(d.x, d.y / 0.7).length()
			if a.burn > 0 and l < m + 10: light(g, k, FUSE, a.burn_by if is_instance_valid(a.burn_by) else null); break
			if l < m: a.position += (d.normalized() if l > 0.5 else Vector2.RIGHT) * (m - l)
		for q in g.pools: if g.dist(q.p, k.p) < q.r * 0.8 + 6: light(g, k, FUSE, q.src if is_instance_valid(q.src) else null); break
static func burst(g, k: Dictionary) -> void:
	k.lit = 0.0; k.gone = 45.0; k.node.visible = false
	for c in g.cats: if not c.down and g.dist(c.position, k.p) < BANG: g.hurt_cat(c, 20, (c.position - k.p).normalized() * 2.5)
	if g.state == "play": g.boom(k.p, BANG, 80.0 * power(g), who(k.by), false, true)
# ---------------------------------------------------------------- the crane
static func crane_box(i: int, down: bool) -> Rect2: var p: Array = Maps.LIST[2].props[Maps.CRANE[0][i]]; var f: Vector2 = Maps.FOOT[p[0]]; return Rect2(p[1], p[2] - f.y, f.x, f.y + 1).grow(12) if not down else Rect2(Vector2(p[1], p[2] - f.y) + Maps.CRANE[1], f).grow(12)
## up in the air for a moment, then they stand in the other place; whoever is below is pushed out
static func carry(g, dt: float) -> void:
	hook.t -= dt; var u := clampf(1 - hook.t / 1.6, 0, 1); var i := 0
	for n in Maps.CRANE[0]:
		var p: Array = Maps.LIST[2].props[n]; var a := Vector2(p[1], p[2]); var b: Vector2 = a + Maps.CRANE[1]; var s: Node2D = g.prop_nodes[n]; var from := a if hook.down else b; var to := b if hook.down else a
		s.position = from.lerp(to, smoothstep(0.2, 0.9, u)); s.position.y -= sin(u * PI) * 46
		if u >= 0.2 and not s.get_meta("up", false): s.set_meta("up", true); g.open_prop(n)
		if hook.t <= 0:
			s.position = to; s.set_meta("up", false); var f: Vector2 = Maps.FOOT[p[0]]; g.open_prop(n, Rect2(to.x, to.y - f.y, f.x, f.y)); g.play("boom", -8); g.shake(5); g.puff(to + Vector2(f.x / 2, 0), 6)
			for r in g.rats.duplicate(): if not r is Boss and crane_box(i, hook.down).has_point(r.position): g.hurt_rat(r, 200.0 * power(g), null)
			if g.state != "play": return
		i += 1
# ---------------------------------------------------------------- levers
static func ready(g, l: Dictionary) -> bool:
	if l.cd > 0: return false
	match l.k:
		"train": return train.is_empty() and not busy(g)
		"gate": return gates[l.i].up <= 0 and gates[l.i].warn <= 0
		"rail": return not g.boss is Conductor
		"crane": return hook.t <= 0
	return true
static func counts(g, c) -> bool: return is_instance_valid(c) and c in g.cats and not c.down and (g.sim or not c.bot)      # the partner leaves them alone
static func knock(g, l: Dictionary, dmg: float, by) -> void:      # one stray pellet is not enough
	if not counts(g, by) or not ready(g, l): return
	l.hurt += dmg; if l.hurt >= 60: pull(g, l, by)
## a crossing sign lets a cat behind it show through
static func clear_signs(g, dt: float) -> void:
	for s in lights: s.modulate.a = move_toward(s.modulate.a, 0.35 if g.cats.any(func(c): return absf(c.position.x - s.position.x) < 26 and c.position.y < s.position.y + 2 and c.position.y > s.position.y - 58) else 1.0, dt * 5)
static func tick_lever(g, l: Dictionary, dt: float) -> void:
	l.cd -= dt; l.hurt = maxf(0, l.hurt - dt * 60); var ok := ready(g, l); var by: Actor = null
	for c in g.cats: if counts(g, c) and g.dist(c.position, l.p) < NEAR: by = c
	if by == null: l.left = true
	if force and ok and g.intro_t < 0: pull(g, l, g.me); return
	l.hold = l.hold + dt if by and ok and l.left else 0.0
	if l.hold >= 0.45: pull(g, l, by)
	var n := "lever_%s_%d" % [pic(l.k), 0 if ok else 1]
	if n != l.pic: l.pic = n; Art.put(l.node, n)
static func pull(g, l: Dictionary, by) -> void:
	l.cd = REST[l.k]; l.hold = 0.0; l.hurt = 0.0; l.left = false; g.play("lever")
	match l.k:
		"train": call_train(g, by)
		"volt": glow = 0.6; for q in pools: if q.warn <= 0: q.want = "storm"; q.by = by
		"gate": gates[l.i].warn = 0.9; gates[l.i].by = by
		"crane": hook.t = 1.6; hook.down = not hook.down; g.play("freight", -10)
		"rail": rail.warn = 1.4; rail.by = by; g.play("fuse", -9)
# ---------------------------------------------------------------- the freight train
## the train stays away while something of the mission is on its track, and leaves the rails to the Conductor
static func busy(g) -> bool:
	if g.boss is Conductor: return true
	if Story.now.is_empty(): return false
	if is_instance_valid(Story.cart) and absf(Story.cart.position.y - ROW) < 62: return true
	if Story.now.kind in ["carry", "escort"] and absf(Story.home.y - ROW) < 62: return true
	return Story.spots.any(func(s): return not s.ok and absf(s.p.y - ROW) < 62)
static func call_train(g, by) -> void:
	runs += 1; var dir := 1.0 if (runs + hash(g.run_seed)) % 2 else -1.0; g.play("crossing", -5); next = Story.now.get("train", 36.0)
	train = {"dir": dir, "t": WARN, "x": -70.0 if dir > 0 else 1670.0, "hit": [], "by": by, "node": null, "said": false}
static func stop() -> void:
	if train.node: nodes.erase(train.node); train.node.queue_free()
	train = {}; for s in lights: Art.put(s, "cross_0")
static func tick_train(g, dt: float) -> void:
	if train.is_empty():
		if g.boss == null and g.rats.size() > 2 and not busy(g): next -= dt; if next <= 0: call_train(g, null)
		return
	var w := train; w.t -= dt
	for i in lights.size(): Art.put(lights[i], "cross_%d" % (1 + (int(g.run_time * 3.2) + i) % 2))
	if w.t < 0.7 and not w.said: w.said = true; g.play("freight", -1)
	if w.t > 0: return
	if w.node == null:
		var n := Node2D.new(); w.node = add(g, n, Vector2(w.x, ROW + 18)); n.scale.x = w.dir
		for i in 4: var s := Art.sprite("loco" if i == 0 else ["wagon_rust", "wagon_green", "wagon_rust"][i - 1]); s.position.x = -212.0 if i == 0 else -212.0 - i * 200.0; n.add_child(s)
	w.x += 900 * w.dir * dt; w.node.position.x = w.x; if absf(g.cam.position.y - ROW) < 260: g.shake(2.5)
	for c in g.cats: if not c.down and c not in w.hit and under(c.position, w): w.hit.append(c); g.hurt_cat(c, 26, Vector2(w.dir * 0.4, signf(c.position.y - ROW + 0.1)).normalized() * 3.5)
	if g.state != "play": return
	for r in g.rats.duplicate():
		if r in w.hit or not under(r.position, w): continue
		w.hit.append(r); g.hurt_rat(r, (130.0 if r is Boss else 300.0) * power(g), who(w.by), Vector2(w.dir, signf(r.position.y - ROW + 0.1) * 0.4), 420)
		if g.state != "play": return
	if (w.x - (1640.0 if w.dir > 0 else -40.0)) * w.dir > LONG: stop()
static func under(p: Vector2, w: Dictionary) -> bool: var d: float = (w.x - p.x) * w.dir; return absf(p.y - ROW) < HALF and d > -8 and d < LONG
# ---------------------------------------------------------------- puddles
static func tick_pools(g, dt: float) -> void:
	for q in pools:
		q.cd -= dt; q.zap -= dt; q.cold -= dt
		if q.ice > 0:
			q.ice -= dt; if q.ice <= 0: q.cold = 9.0
			for r in g.rats:
				if r is Boss or not inside(g, r.position, q): continue
				r.slow = maxf(r.slow, 0.25); var i: int = r.get_instance_id()
				if not q.slid.has(i): q.slid[i] = 1; r.stun = maxf(r.stun, 0.4 if r.elite else 0.9); r.push += r.vel.normalized() * (120.0 if r.elite else 240.0)
			continue
		if q.want == "frost": q.want = ""; q.ice = 7.0; q.slid = {}; Elements.snd(g, "el_frost", -4); g.puff(q.p, 4, "smoke", 50); tell(g, "ice"); continue
		for l in Arsenal.links: if q.cd <= 0 and (inside(g, l.a, q) or inside(g, l.b, q)): q.want = "storm"; q.by = l.t.by      # shock posts
		if q.want == "storm": strike(g, q, who(q.by), null)
		if g.state != "play": return
		if q.warn > 0:
			q.warn -= dt; if not RatPack.alive(q.foe) or q.foe.stun > 0.3: q.warn = 0.0; q.foe = null; q.cd = 4.0
			elif q.warn <= 0: strike(g, q, null, q.foe)
			if g.state != "play": return
		elif q.cd <= 0: for r in g.rats: if r.kind == "sparker" and r.stun <= 0 and inside(g, r.position, q): q.warn = 1.2; q.foe = r; tell(g, "spark"); break
## current for one moment: ours never hurts cats, a Sparker's hits everyone but him
static func strike(g, q: Dictionary, by: Actor, foe) -> void:
	q.want = ""; q.warn = 0.0; q.foe = null; q.cd = 4.5 if foe == null else 9.0; q.zap = 0.7; g.play("current", -5, 0.15)
	for r in g.rats.duplicate():
		if r == foe or r.dead or not inside(g, r.position, q): continue
		if not r is Boss: r.stun = maxf(r.stun, 0.4 if r.elite else 0.9)
		g.hurt_rat(r, 38.0 * power(g), by)
		if g.state != "play": return
	if foe: for c in g.cats: if not c.down and inside(g, c.position, q): g.hurt_cat(c, 18, (c.position - q.p).normalized())
# ---------------------------------------------------------------- gates and spikes
static func tick_gates(g, dt: float) -> void:
	for q in gates:
		if q.warn > 0:
			q.warn -= dt
			if q.warn <= 0: close(g, q)
			if g.state != "play": return
		if q.shut > 0: q.shut -= dt; if q.shut <= 0: lift(g, q)
		q.up = move_toward(q.up, 1.0 if q.shut > 0 else 0.0, dt * (6 if q.shut > 0 else 3)); q.node.visible = q.up > 0; q.node.scale.y = maxf(0.02, q.up)
static func close(g, q: Dictionary) -> void:
	q.warn = 0.0; q.shut = SHUT; g.play("gate"); g.shake(4); g.rects.append(q.rect); g.field_t = 0.0
	for k in g.GW * g.GH: if not g.blocked[k] and q.rect.grow(9).has_point(Vector2(k % g.GW + 0.5, k / g.GW + 0.5) * g.CELL): q.cells.append(k); g.blocked[k] = 1
	g.walls()
	for i in range(int(q.a) + 22, int(q.b), 55): g.puff(Vector2(i, q.y), 1, "smoke", 40)
	for r in g.rats.duplicate(): if not r is Boss and q.rect.grow(r.radius).has_point(r.position): g.hurt_rat(r, 110.0 * power(g), who(q.by), Vector2.ZERO)
	var into := 1.0 if q.y < 500 else -1.0
	for c in g.cats: if q.rect.grow(c.radius).has_point(c.position): c.position.y = q.rect.get_center().y + into * 26; if not c.down: g.hurt_cat(c, 14, Vector2(0, into * 2))
static func lift(g, q: Dictionary) -> void:
	q.shut = 0.0; g.play("gate", -8); g.rects.erase(q.rect); g.field_t = 0.0
	for k in q.cells: g.blocked[k] = 0
	g.walls()
	q.cells.clear()
static func phase(q: Dictionary) -> float: return fmod(clock + q.at, BEAT) if clock > 0 else 0.0
static func on_grate(p: Vector2, q: Dictionary, m := 0.0) -> bool: return absf(p.x - q.p.x) < 45 + m and absf(p.y - q.p.y) < 28 + m
static func tick_grates(g, dt: float) -> void:      # they rest while a boss is here
	if g.boss: clock = 0.0; return
	if g.rats.is_empty(): return
	var was := clock; clock += dt
	for q in grates:
		if phase(q) < BEAT - 0.8: q.hit.clear(); continue
		if fmod(was + q.at, BEAT) < BEAT - 0.8 and g.me and g.dist(g.me.position, q.p) < 330: g.play("spikes", -9, 0.1)
		for c in g.cats: if not c.down and c not in q.hit and on_grate(c.position, q): q.hit.append(c); g.hurt_cat(c, 14, Vector2(signf(c.position.x - q.p.x + 0.1), 0))
		if g.state != "play": return
		for r in g.rats.duplicate(): if r not in q.hit and on_grate(r.position, q): q.hit.append(r); r.stun = maxf(r.stun, 0.4); g.hurt_rat(r, 34.0 * power(g), null)
# ---------------------------------------------------------------- the third rail
static func on_rail(p: Vector2) -> bool: return RAILS.any(func(y): return absf(p.y - y) < 34)
static func tick_rail(g, dt: float) -> void:
	if rail.warn > 0:
		rail.warn -= dt; if rail.warn <= 0: rail.live = LIVE; rail.tick = 0.0
		return
	if rail.live <= 0: return
	rail.live -= dt; rail.tick -= dt
	if rail.tick > 0: return
	rail.tick = 0.45; if rail.live > 1.0: g.play("current", -9, 0.8)
	for c in g.cats: if not c.down and on_rail(c.position): g.hurt_cat(c, 9, Vector2(0, 0.6 if c.position.y > 530 else -0.6))
	if g.state != "play": return
	for r in g.rats.duplicate():
		if r.dead or not on_rail(r.position): continue
		if not r is Boss: r.stun = maxf(r.stun, 0.3)
		g.hurt_rat(r, 20.0 * power(g), who(rail.by))
		if g.state != "play": return
# ---------------------------------------------------------------- one line the first time
static func tell(g, k: String) -> void:
	if g.sim or "street_" + k in Save.d.taught or g.hud.ban or g.intro_t > 0 or g.hud.lesson(): return
	Save.d.taught.append("street_" + k); g.hud.banner(TEACH[k][0], TEACH[k][1])
static func explain(g) -> void:
	if g.sim or g.me == null or g.me.down: return
	var p: Vector2 = g.me.position
	if train and train.t > 0: tell(g, "train")
	for q in pools: if q.warn > 0: tell(g, "spark")
	if kegs.any(func(k): return k.gone <= 0 and g.dist(k.p, p) < 190): tell(g, "keg")
	for q in grates: if g.boss == null and phase(q) > BEAT - 1.8 and g.dist(q.p, p) < 230: tell(g, "spikes")
	for l in levers: if g.dist(l.p, p) < 150: tell(g, "lever_" + l.k)
# ---------------------------------------------------------------- drawing
static func strip(c: CanvasItem, r: Rect2, k: float, a := 0.2) -> void:      # a red area that fills up
	c.draw_rect(r, Color(RED, a)); c.draw_rect(Rect2(r.position, Vector2(r.size.x * k, r.size.y)), Color(RED, 0.26)); c.draw_rect(r, EDGE, false, 1.8)
static func circle(g, c: CanvasItem, p: Vector2, r: float, k: float) -> void: g.oval(c, p, r, Color(RED, 0.2)); g.oval(c, p, r * k, Color(RED, 0.28)); g.oval(c, p, r, EDGE, 1.8)
static func draw_ground(g, c: CanvasItem) -> void:
	var t: float = g.run_time
	for l in levers: if l.k == "volt":      # its cables
		for q in pools:
			var to: Vector2 = l.p.move_toward(q.p, l.p.distance_to(q.p) - q.r * 0.7); var line := PackedVector2Array(); for i in 9: line.append(l.p.lerp(to, i / 8.0) + Vector2(sin(i * 1.9 + q.p.x) * 4, sin(i * PI / 8) * 12))
			c.draw_polyline(line, Color("0d1719"), 5, true); c.draw_polyline(line, VOLT if glow > 0 else Color("4a3f36"), 2.4, true)
	for q in pools:
		Art.blit(c, ("ice_" if q.ice > 0 else "puddle_") + q.pic, q.p, Nights.deep(), Color(1, 1, 1, 0.92 if q.ice > 1.2 or int(q.ice * 8) % 2 == 0 else 0.6))
		if q.ice <= 0: for i in 2: var u := fmod(t * 0.22 + i * 0.5 + q.p.x * 0.01, 1.0); g.oval(c, q.p, q.r * (0.2 + 0.6 * u), Color(0.82, 0.96, 0.93, 0.3 * sin(u * PI)), 1.2)
	for q in gates: var n := roundi((q.b - q.a) / 44.0); for i in n: Art.blit(c, "slot", Vector2(q.a + i * (q.b - q.a) / n, q.y - 4), 1.045)
	for q in grates: Art.blit(c, "grate", q.p)
	if g.state != "play": return
	for q in pools:
		if q.zap > 0: g.oval(c, q.p, q.r, Color(VOLT, 0.3 * q.zap / 0.7)); g.oval(c, q.p, q.r, Color(VOLT, q.zap / 0.7), 2.4)
		if q.warn > 0: circle(g, c, q.p, q.r, 1 - q.warn / 1.2)
	for k in kegs: if k.lit > 0: circle(g, c, k.p, BANG, 1 - k.lit / k.max)
	if hook.t > 0: for i in 2: strip(c, crane_box(i, hook.down), 1 - hook.t / 1.6)
	for q in gates: if q.warn > 0: strip(c, q.rect.grow(6), 1 - q.warn / 0.9)
	for q in grates:
		var u := phase(q)
		if u >= BEAT - 1.8 and u < BEAT - 0.8: strip(c, Rect2(q.p - Vector2(46, 29), Vector2(92, 58)), u - BEAT + 1.8)
		elif u >= BEAT - 0.8: Art.blit(c, "tines", q.p + Vector2(0, 4 if u < BEAT - 0.74 or u > BEAT - 0.08 else 0)); c.draw_rect(Rect2(q.p - Vector2(46, 29), Vector2(92, 58)), EDGE, false, 1.8)
	if train:
		var k := clampf(1 - train.t / WARN, 0, 1); var d: float = train.dir; var r := Rect2(-60, ROW - HALF, 1720, HALF * 2); c.draw_rect(r, Color(RED, 0.2)); c.draw_rect(Rect2(-60 if d > 0 else 1660 - 1720 * k, r.position.y, 1720 * k, r.size.y), Color(RED, 0.24))
		for y in [-HALF, HALF]: c.draw_line(Vector2(-60, ROW + y), Vector2(1660, ROW + y), EDGE, 2.2)
		if train.t > 0: for i in 21: var x := fposmod(i * 80 + t * 170 * d, 1680) - 40; c.draw_polyline(PackedVector2Array([Vector2(x - 8 * d, ROW - 11), Vector2(x + 6 * d, ROW), Vector2(x - 8 * d, ROW + 11)]), Color("ffe45a", 0.8), 4, true)
	if rail and (rail.warn > 0 or rail.live > 0): for y in RAILS: strip(c, Rect2(-60, y - 34, 1720, 68), 1 - rail.warn / 1.4 if rail.warn > 0 else 0.0, 0.2 if rail.warn > 0 else 0.3)
	for l in levers:      # stand here
		if g.me == null or g.dist(g.me.position, l.p) > 150: continue
		var ok := ready(g, l); g.oval(c, l.p, NEAR, Color(Kit.RIFT if ok else Color("8e9b99"), 0.14)); g.oval(c, l.p, NEAR, Color(Kit.RIFT if ok else Color("8e9b99"), 0.75 if ok else 0.4), 1.8)
		if l.hold > 0: g.oval(c, l.p, NEAR, Kit.RIFT, 5, -PI / 2, -PI / 2 + TAU * l.hold / 0.45)
		elif l.cd > 0: g.oval(c, l.p, NEAR, Color("c5cfcd", 0.8), 3, -PI / 2, -PI / 2 + TAU * (1 - l.cd / REST[l.k]))
static func draw_top(g, c: CanvasItem) -> void:
	if g.state != "play": return
	for k in kegs: if k.lit > 0: for i in 3: var a := -PI / 2 + randf_range(-1.1, 1.1); var p: Vector2 = k.p + Vector2(4, -42); c.draw_line(p, p + Vector2.from_angle(a) * randf_range(6, 17), Color("fff0a8"), 1.8, true)
	for q in pools:
		if q.zap > 0: for i in 5: Elements.zig(c, q.p + spot(q.r), q.p + spot(q.r), Color(VOLT, minf(1, q.zap * 3)), 1.6)
		if q.warn > 0 and RatPack.alive(q.foe): Elements.zig(c, q.foe.position + Vector2(0, -26), q.p + spot(q.r * 0.6), VOLT, 1.4)
	if train and train.t <= 0:
		var x: float = train.x; var d: float = train.dir; c.draw_colored_polygon(PackedVector2Array([Vector2(x, ROW - 22), Vector2(x + 150 * d, ROW - 40), Vector2(x + 150 * d, ROW + 26), Vector2(x, ROW - 12)]), Color(1, 0.94, 0.7, 0.16))
	if rail and rail.live > 0:
		var mid: float = g.cam.position.x
		for y in RAILS: for i in 6: var x := mid - 480 + i * 160 + randf_range(-20, 20); Elements.zig(c, Vector2(x, y + randf_range(-16, 16)), Vector2(x + 165, y + randf_range(-16, 16)), VOLT, 1.7)
static func spot(r: float) -> Vector2: return Vector2.from_angle(randf() * TAU) * sqrt(randf()) * r * 0.9 * Vector2(1, 0.7)
