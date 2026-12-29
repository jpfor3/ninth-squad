class_name Nights
## The new rats and bosses in the story, and what chapter six adds to the kinds of missions.
## Which rat comes when: a mission with "new" introduces one (it is there all the time), "often" shows one more than usual, later missions mix in those already met.
## More keys of a mission: "map" (another street than its chapter), "dark" (a street without light), "flood" (high water in the harbour), "snuff" (gliders put lamps out again),
## "walk" (so many sleepwalkers, "need" must be woken), "targets" (a hunt for several, one after the other), "helper" (the Harbour Master stands by), "boss" in a hold mission (comes with the last wave).
const RIFT := Kit.RIFT
const WARM := Color("ffd56a")
const RED := RatPack.RED
const DEEP := 1.45         # how much wider the puddles are at high water
const SNUFF := 7.0         # seconds a glider needs to put a lamp out
const GUARD := 80.0        # nobody dares while a cat stands this close
const WAYS := [[0, 2], [1, 3], [2, 1], [3, 0]]      # sleepwalkers: from which entrance to which
const PACE := 36.0
const EVERY := 6.5         # seconds between two sleepwalkers
const TIDE := 10.0         # the Harbour Master pushes the rats back
const WIDE := 270.0
const MOST := 18           # lights in a dark street
const LOOK := "shader_type canvas_item;
uniform vec4 lights[18];
uniform int many = 0;
uniform float dark = 0.0;
uniform float flood = 0.0;
uniform float now = 0.0;
varying vec2 w;
void vertex() { w = VERTEX; }
void fragment() {
	float warm = 0.0; float cool = 0.0;
	for (int i = 0; i < many; i++) {
		float d = length((w - lights[i].xy) / vec2(1.0, 0.7)) / lights[i].z; float k = 1.0 - smoothstep(0.25, 1.0, d);
		warm = max(warm, k * lights[i].w); cool = max(cool, k * (1.0 - lights[i].w));
	}
	float l = max(warm, cool);
	float shore = smoothstep(228.0, 250.0, w.y) * (1.0 - smoothstep(790.0, 806.0, w.y));
	float wave = sin(w.x * 0.030 + sin(w.y * 0.050 + now * 0.9) * 2.0 + now * 0.7) * sin(w.y * 0.062 - now * 1.1 + sin(w.x * 0.021) * 2.0);
	float a1 = flood * shore * (0.40 + 0.10 * wave + 0.30 * smoothstep(0.93, 1.0, wave));
	vec3 c1 = mix(vec3(0.10, 0.33, 0.38), vec3(0.75, 0.95, 0.95), smoothstep(0.86, 1.0, wave));
	float a2 = dark * mix(1.0, 0.16, l);
	vec3 c2 = mix(vec3(0.015, 0.035, 0.075), vec3(1.0, 0.72, 0.32), warm * warm);
	float a = 1.0 - (1.0 - a1) * (1.0 - a2);
	COLOR = vec4((c2 * a2 + c1 * a1 * (1.0 - a2)) / max(a, 0.001), a);
}"
static var node: Polygon2D
static var lights := PackedVector4Array()
static var firsts := {}    # rat -> place of the mission that introduces it
static var gone := 0       # sleepwalkers that got away
static var at := 0         # which target of the hunt
static var rest := 0.0
static var tide := 0.0
static var wave := 0.0     # the ring of the last push
static var friend: Sprite2D
static var tune := 0.0
# ---------------------------------------------------------------- which rats come
## the place of a mission in the story, for a side job that of the mission it needs
static func place(id: String) -> int:
	var q := id.split("-")
	if Jobs.LIST.has(q[0]): return place(Jobs.LIST[q[0]].needs)
	return (int(q[0]) - 1) * 6 + int(q[1]) - 1 if q.size() == 2 else -1
static func first(k: String) -> int:
	if firsts.is_empty(): for c in Story.CH.size(): for m in 6: if Story.CH[c].missions[m].has("new"): firsts[Story.CH[c].missions[m].new] = c * 6 + m
	return firsts.get(k, 999)
## the new rats this mission may hold because they have been introduced before it
static func met(id: String) -> Array: return Recruits.KINDS.keys().filter(func(k): return first(k) < place(id) or Story.hard and Story.now.level >= Recruits.KINDS[k].wave and Save.d.done.has(Story.id(first(k) / 6, first(k) % 6)))
static func about(g, k: String) -> int: return g.queue.count(k) + g.rats.filter(func(r): return r.kind == k).size()
## some of the last n rats in the queue become new ones
static func join(g, n: int) -> void:
	var old := met(Story.now.id); var star: String = Story.now.get("new", Story.now.get("often", "")); var full: bool = n > 12; var boss := Story.boss_now()
	var most: int = 1 if Story.now.has("snuff") else Recruits.KINDS[star].most if star else 0
	if star and not boss: swap(g, n, star, clampi(n / 7, 1, most + 1) if full else 1 if about(g, star) < most else 0)
	old.erase(star); if old.is_empty() or (g.cats.size() < 2 and not full): return
	var there := 0; for k in old: there += about(g, k)
	if full: for i in clampi(n / 14, 1, 4): swap(g, n, old.pick_random(), 1)
	elif there < 2 and randf() < (0.3 if boss or Story.now.kind == "escort" else 0.55): swap(g, n, old.pick_random(), 1)
static func swap(g, n: int, k: String, many: int) -> void:
	for i in many:
		var a: Array = range(maxi(0, g.queue.size() - n), g.queue.size()).filter(func(j): return g.queue[j] == "runner")
		if a.is_empty(): return
		g.queue[a.pick_random()] = k
# ---------------------------------------------------------------- the street at night
## called when a map is loaded
static func build(g) -> void:
	clear(g); lights.resize(MOST)
	if g.sim or Story.now.is_empty() or not (Story.now.has("dark") or Story.now.has("flood")): return
	if not is_instance_valid(node):
		node = Polygon2D.new(); node.polygon = PackedVector2Array([Vector2(-600, -500), Vector2(2200, -500), Vector2(2200, 1500), Vector2(-600, 1500)])
		var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = LOOK; node.material = m; g.add_child(node)
	g.move_child(node, g.ground.get_index() + 1); node.visible = true      # above the ground, below every warning: red stays as bright as by day
	node.material.set_shader_parameter("dark", 0.72 if Story.now.has("dark") else 0.0); node.material.set_shader_parameter("flood", 1.0 if Story.now.has("flood") else 0.0)
	if Story.now.has("dark"): g.world.modulate = Color(0.78, 0.84, 1.0)
static func clear(g = null) -> void:
	if is_instance_valid(node): node.visible = false; node.get_parent().world.modulate = Color.WHITE
	if is_instance_valid(friend): friend.queue_free()
	friend = null; gone = 0; at = 0; rest = 6.0; tide = 5.0; wave = 9.0; tune = 1.0
static func deep() -> float: return DEEP if Story.now.has("flood") else 1.0
## where the light is, once a frame
static func shine(g) -> void:
	if not is_instance_valid(node) or not node.visible: return
	var l: Array[Vector4] = []
	for s in Story.spots:
		if Story.now.has("snuff") and s.ok: l.append(spot(s.p, 235 - 60 * s.get("out", 0.0) / SNUFF + 5 * sin(g.run_time * 9 + s.p.x), 1.0))
		elif not s.ok and s.p.x > 0: l.append(spot(s.p, 105, 0.3))
	for c in g.cats: if not c.down: l.append(spot(c.position, 185 + 16 * c.kick, 0.25))
	if is_instance_valid(Story.cart): l.append(spot(Story.cart.position, 170, 0.8))
	if is_instance_valid(Story.mark) and Story.now.has("targets"): l.append(spot(Story.mark.position, 150 + 6 * sin(g.run_time * 11), 1.0))
	if g.boss is Lamps:
		var b: Lamps = g.boss
		if b.fly >= 0: l.append(spot(b.flame(), 210, 1.0))
		elif b.lit >= 0 and b.there(): l.append(spot(b.who(b.lit).position, 240, 1.0))
		for f in b.fires: l.append(spot(f.p, 95, 1.0))
	elif g.boss: l.append(spot(g.boss.position, 170, 0.8))
	for p in g.pools: l.append(spot(p.p, p.r * 2.6, 1.0))
	var n := mini(MOST, l.size()); for i in n: lights[i] = l[i]
	node.material.set_shader_parameter("lights", lights); node.material.set_shader_parameter("many", n); node.material.set_shader_parameter("now", g.run_time)
static func spot(p: Vector2, r: float, warm: float) -> Vector4: return Vector4(p.x, p.y, r, warm)
# ---------------------------------------------------------------- goals
static func setup(g) -> void:
	if Story.now.has("walk"):
		for i in Story.now.walk:
			var a := Actor.new().setup("sleeper", 1, PACE, 8); a.art_face = -1.0; a.visible = false; g.world.add_child(a)
			Story.spots.append({"p": Vector2(-900, -900), "v": 0.0, "ok": false, "got": false, "node": a, "wait": 4.0 + i * EVERY, "way": WAYS[i % WAYS.size()], "home": false})
	if Story.now.has("helper") and is_instance_valid(Story.cart): friend = Art.sprite("diver_1"); friend.position = Story.clear_spot(g, Story.cart.position + Vector2(78, -22)); g.world.add_child(friend)
static func step(g, dt: float) -> void:
	if Story.now.is_empty(): return
	if Story.now.has("walk"): walk(g, dt)
	if Story.done < 0: return
	if Story.now.has("snuff"): snuff(g, dt)
	if is_instance_valid(friend): help(g, dt)
static func over() -> bool: return Story.now.has("walk") and gone > Story.spots.size() - int(Story.now.need)
static func note() -> String:
	if Story.now.has("snuff"): return "A glider is at a lamp. Shoot him down" if threat() != Vector2.INF else ""
	if Story.now.has("walk"): return "%d of %d awake%s. Stand beside them" % [maxi(0, Story.done), Story.now.need, ", %d gone" % gone if gone else ""]
	if Story.now.has("targets"): return "The %s has flame %d of %d" % [Recruits.MEET[Story.now.targets[at]][0].to_lower(), at + 1, Story.now.targets.size()] if Story.mark else "The next one is close"
	return ""
static func advice() -> String:
	if Story.now.has("snuff"): return "Gliders go for the burning lamps. Stay close and shoot them down, then light the next one."
	if Story.now.has("walk"): return "Two sleepwalkers are on their way at the same time. Go to the one who is nearer to his exit."
	return ""
# ---- lamps that go out again
## a glider heads for a burning lamp; INF when he has nothing to do there
static func steal(g, r: Actor) -> Vector2:
	if Story.done < 0 or not Story.now.has("snuff") or r.st.has("fed"): return Vector2.INF      # with a flame in his bag he has what he came for
	var b := Vector2.INF; for s in Story.spots: if s.ok and r.position.distance_to(s.p) < r.position.distance_to(b): b = s.p
	if b == Vector2.INF: return b
	r.aim = (b - r.position).normalized() if r.position.distance_to(b) > 8 else r.aim
	return r.aim if r.position.distance_to(b) > 16 else Vector2.ZERO
static func snuff(g, dt: float) -> void:
	for s in Story.spots:
		var on: bool = s.ok and not g.cats.any(func(c): return not c.down and g.dist(c.position, s.p) < GUARD) and g.rats.any(func(r): return r.kind == "glider" and r.stun <= 0 and g.dist(r.position, s.p) < 30)
		if on and s.get("out", 0.0) <= 0: g.play("fuse", -8)
		s["out"] = maxf(0, s.get("out", 0.0) + (dt if on else -dt))
		if s.out < SNUFF: continue
		for r in g.rats: if r.kind == "glider" and g.dist(r.position, s.p) < 30: r.st["fed"] = true
		s.out = 0.0; s.ok = false; s.v = 0.0; Story.done -= 1; if g.sim: print("lamp out at %d, %d burn" % [g.run_time, Story.done])
		Art.put(s.node, "mark_lamp_0"); g.play("flute_off", -8); g.puff(s.p + Vector2(0, -40), 5); g.say(s.p + Vector2(0, -74), "The lamp is out", Kit.DOWN, 17)
static func threat() -> Vector2:
	for s in Story.spots: if s.ok and s.get("out", 0.0) > 0.25: return s.p
	return Vector2.INF
# ---- sleepwalkers
static func walk(g, dt: float) -> void:
	tune -= dt; if tune <= 0: tune = 11.0; g.play("flute", -14)
	for s in Story.spots:
		if s.node == null: continue
		var a: Actor = s.node; s.wait -= dt
		if s.wait > 0: continue
		if not a.visible: a.visible = true; a.position = door(g, s.way[0]); s.p = a.position
		var to := door(g, s.way[0] if s.ok else s.way[1]); var near: bool = g.cats.any(func(c): return not c.down and g.dist(c.position, a.position) < 62)
		var stop: bool = not s.ok and (near or Story.done < 0 or not Street.train.is_empty() and absf(a.position.y - Street.ROW) < 90)
		a.vel = Vector2.ZERO if stop else g.steer(a, to, Story.path(g, "walk%d" % s.way[0 if s.ok else 1], to)) * (150.0 if s.ok else PACE)
		a.position += a.vel * Vector2(1, 0.86) * dt; g.collide(a, true); if absf(a.vel.x) > 2: a.face = signf(a.vel.x)
		a.animate(dt); s.p = a.position if not s.ok else s.p
		if a.position.distance_to(to) > 24: continue
		g.puff(a.position, 3); a.queue_free(); s.node = null
		if s.ok: continue
		gone += 1; s.wait = 1e9; s.p = Vector2(-900, -900); g.play("warn"); g.say(to.clamp(Vector2(60, 90), g.MAP - Vector2(60, 60)), "Gone", Kit.DOWN, 18)
static func door(g, i: int) -> Vector2: return g.gates[i][0].clamp(Vector2(24, 30), g.MAP - Vector2(24, 24))
# ---- a hunt for several
static func due() -> float: return rest
static func target() -> String: return Story.now.targets[at] if Story.now.has("targets") else Story.now.target
static func tough() -> float: return Story.now.get("tough", 1.0)
static func more(g) -> bool:
	if not Story.now.has("targets"): return false
	g.say(g.cats[0].position + Vector2(0, -70), "Flame %d of %d" % [at + 1, Story.now.targets.size()], WARM, 20); g.play("win", -8); at += 1
	if at >= Story.now.targets.size(): at -= 1; return false
	rest = g.run_time + 2.5; return true
# ---- the Harbour Master lends a hand
static func help(g, dt: float) -> void:
	tide -= dt; wave += dt; friend.offset.y = -Art.man.diver_1[5] * Art.Z + sin(g.run_time * 2.2) * 3
	if tide > 0 or g.rats_in(friend.position, WIDE) < 4: return
	tide = TIDE; wave = 0.0; g.shake(5); g.play("boom", -9); g.say(friend.position + Vector2(0, -112), "High tide", RIFT, 17); g.puff(friend.position, 8, "smoke", 150)
	for r in g.rats: if g.dist(r.position, friend.position) < WIDE and not Recruits.under(r): r.slow = maxf(r.slow, 2.5); r.push += (r.position - friend.position).normalized() * 330
# ---------------------------------------------------------------- rewards
## a piece for the set the leader wears most, for his weakest place
static func piece(rar: int) -> Dictionary:
	if Save.d.slots.is_empty(): return {}
	var h: String = Save.pair(false)[0]; var n := Save.sets(h); var best: String = Save.pick_set(); for k in n: if n[k] > n.get(best, 0): best = k
	var slots: Array = Save.d.slots.duplicate(); slots.sort_custom(func(x, y): return weight(h, x) < weight(h, y))
	return {"set": best, "slot": slots[0], "rar": rar, "lvl": 0}
static func weight(h: String, s: String) -> int: var w: Dictionary = Save.worn(h).get(s, {}); return w.rar * 10 + w.lvl if w else -1
# ---------------------------------------------------------------- drawing
static func draw_ground(g, c: CanvasItem) -> void:
	shine(g)
	if g.state != "play" or Story.now.is_empty(): return
	if Story.now.has("snuff"): for s in Story.spots: if s.ok and s.get("out", 0.0) > 0: g.oval(c, s.p, 34, Color(RED, 0.9), 5, -PI / 2, -PI / 2 + TAU * (1 - s.out / SNUFF)); g.oval(c, s.p, 40 + 3 * sin(g.run_time * 12), RatPack.EDGE, 1.8)
	if is_instance_valid(friend) and is_instance_valid(Story.cart):
		if wave < 0.8: var k := 1 - pow(1 - wave / 0.8, 2); g.oval(c, friend.position, WIDE * k, Color(RIFT, 0.18 * (1 - k))); g.oval(c, friend.position, WIDE * k, Color(RIFT, 0.9 * (1 - k)), 6)
		var a: Vector2 = friend.position + Vector2(-6, -4); var b := Story.cart.position; var s := PackedVector2Array(); for i in 11: s.append(a.lerp(b, i / 10.0) + Vector2(0, sin(i / 10.0 * PI) * 16))
		c.draw_polyline(s, Color("10171a"), 8, true); c.draw_polyline(s, Color("a2492c"), 5, true)
static func draw_top(g, c: CanvasItem) -> void:
	if g.state != "play" or Story.now.is_empty(): return
	if Story.now.has("walk"):
		for s in Story.spots:
			if s.node == null or s.ok or s.wait > 0: continue
			for i in 2:
				var u := fmod(g.run_time * 0.6 + i * 0.5 + s.wait * 0.0, 1.0); var z := 2.5 + 2.5 * u; var q: Vector2 = s.p + Vector2(8 + 12 * u, -50 - 20 * u)
				for w in [[4.0, Color(0.06, 0.09, 0.1, minf(1, (1 - u) * 3))], [1.8, Color(1, 0.93, 0.7, minf(1, (1 - u) * 3))]]: c.draw_polyline(PackedVector2Array([q + Vector2(-z, -z), q + Vector2(z, -z), q + Vector2(-z, z), q + Vector2(z, z)]), w[1], w[0], true)
	if Story.now.has("targets") and is_instance_valid(Story.mark) and not Story.mark.dead and not Recruits.under(Story.mark):
		var p: Vector2 = Story.mark.position + Vector2(0, -62 - Recruits.high(Story.mark)); c.draw_circle(p + Vector2(0, -4), 15, Color(WARM, 0.25)); Art.blit(c, "flame", p + Vector2(0, 6), 1.0 + 0.1 * sin(g.run_time * 15))
