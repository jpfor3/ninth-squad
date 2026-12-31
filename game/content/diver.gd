class_name Diver extends Boss
## The Harbour Master: nothing gets through his suit while his air pump runs. The pump is a rat of its own kind in g.rats, so every weapon can hit it.
## Break it, or let his own anchor break it, and he has to open the helmet. Then he calls for a new one.
const HOSE := 215.0        # longest
const TAUT := 150.0        # from here on he pulls the cart along
const LONG := 330.0        # the anchor
const WIDE := 20.0
const SEA := 420.0         # the flood
const DRY := 46.0          # a dry place in it
const HOLE := 125.0        # the whirl
const DEEP := 50.0         # the blow at its end
const HOT := 92.0          # steam around him
const PALE := Color("ffe3d6")
const RED := Color(1, 0.23, 0.12)
const WATER := Color("6fb6c4")
var pump: Actor
var pump_hp := 0.0
var at := Vector2.ZERO     # where the pump stands
var tip := Vector2.ZERO    # of the anchor
var hooked: Actor
var mid := Vector2.ZERO    # of the flood and the whirl
var dry: Array[Vector2] = []
var tides := 0
var wet := 0.0             # water on the ground, for the eye
var rolls := 0.0           # the cart is moving
var air := 0.0             # beat of the pump
func start(k: float) -> Boss:
	setup("diver", 1900.0 * k, 44.0, 25.0); art_face = -1.0; state = "walk"; chain = false; tall = 46.0; pump_hp = 400.0 * k
	title = "The Harbour Master"; hint = "Break his air pump. His own anchor can do it, too."; phase_t = 2.0; return self
func angry() -> bool: return hp < max_hp * 0.5
func runs() -> bool: return is_instance_valid(pump) and not pump.dead
func animate(dt: float) -> void:
	super.animate(dt)
	if state == "open": Art.put(body, "diver_open")
	elif state in ["wind_anchor", "anchor", "drag"]: Art.put(body, "diver_throw")
func tick(g, dt: float) -> void:
	t += dt; phase_t -= dt; summon -= dt; stun = maxf(0, stun - dt); vel = Vector2.ZERO; wet = maxf(0, wet - dt); air += dt
	if g.state != "play" or dead: return
	if pump == null and state != "open": bring(g)
	elif pump != null and not runs() and state != "open": gasp(g)
	shut = runs()
	if summon <= 0: summon = 14.0; g.call_help(4)
	var tg: Actor = g.near_cat(position); target = tg
	if tg == null or stun > 0: return
	var d := tg.position - position
	match state:
		"walk":
			if absf(d.x) > 8: face = signf(d.x)
			if d.length() > 90:
				var go: Vector2 = g.steer(self, tg.position)
				if position.distance_to(at) < HOSE or (position + go * 10).distance_to(at) < position.distance_to(at): vel = go * speed * (1.3 if angry() else 1.0)
			if phase_t <= 0: choose(g, tg, d)
		"wind_anchor":
			if phase_t <= 0: state = "anchor"; tip = position; hit = {}; g.play("swing")
		"anchor": throw(g, dt)
		"drag": drag(g, dt)
		"wind_slam":
			if phase_t <= 0: blow(g, to, 66, 26); rest(1.0)
		"wind_steam":
			if phase_t <= 0: g.play("strike", -5); g.puff(position, 12, "smoke", 170, 1.4); g.shake(5); strike(g, position, HOT, 18, 3.0); rest(1.2)
		"wind_flood":
			if phase_t <= 0: flood(g)
		"whirl": whirl(g, dt)
		"open":
			if phase_t <= 0: rest(1.0); g.say(position + Vector2(0, -112), "He shuts the helmet", Color("ffcf7a")); bring(g)
func choose(g, tg: Actor, d: Vector2) -> void:
	if d.length() < 84: state = "wind_steam"; phase_t = 0.85; g.play("click"); return
	match pattern % 3:
		0: state = "wind_anchor"; phase_t = 0.9; from = position; to = d.normalized(); face = signf(d.x) if absf(d.x) > 1 else face; g.play("horn", -8)
		1: tides = 2 if wise else 1; tide(g, tg)
		2: state = "whirl"; mid = tg.position; phase_t = 1.9; g.play("swing", -4)
	pattern += 1
## a new pump rolls in next to him
func bring(g) -> void:
	var a := randf() * TAU
	for i in 24:
		at = position + Vector2.from_angle(a + i * 0.8) * Vector2(1, 0.7) * (150.0 - i * 3)
		if not g.solid(at, 22) and Rect2(60, 90, g.MAP.x - 120, g.MAP.y - 180).has_point(at) and g.clear_shot(position, at): break
		if i == 23: at = position + Vector2(-44 * face, 6)
	pump = Actor.new().setup("pump", pump_hp, 0, 15); pump.position = at; g.world.add_child(pump); g.rats.append(pump); g.total += 1; g.play("set"); g.puff(at, 6)
func gasp(g) -> void:
	state = "open"; phase_t = 6.0; pump = null; hooked = null; shut = false; dry.clear(); g.opened(); g.shake(8); g.play("snap"); g.puff(at, 10, "smoke", 120); g.say(position + Vector2(0, -112), "No air: he opens the helmet", Color("7ff5e6"), 18)
# ---- the anchor
func far(g) -> float: return LONG * clampf(RatPack.sight(g, from, from + to * LONG), 0.1, 1.0)
func throw(g, dt: float) -> void:
	tip += to * 720 * dt
	if runs() and pump not in hit and g.dist(tip, pump.position) < WIDE + pump.radius + 6: hit[pump] = 1; g.play("clang"); g.shake(6); g.say(pump.position + Vector2(0, -56), "His own anchor", Color("7ff5e6"), 16); g.hurt_rat(pump, pump_hp * 0.5, null)
	for c in g.cats + g.decoys:
		if hooked == null and not c.down and c not in hit and g.dist(c.position, tip) < WIDE + c.radius:
			hit[c] = 1; var safe: bool = c.safe > 0; g.hurt_cat(c, 14, Vector2.ZERO)
			if g.state != "play": return
			if not safe and c in g.cats and not c.down: hooked = c; state = "drag"; phase_t = 1.1; g.say(c.position + Vector2(0, -56), "Hooked: dash", Color("ff9c86"), 16); return
	if tip.distance_to(from) > far(g): g.play("clang", -6); g.puff(tip, 4); rest(1.3)
func drag(g, dt: float) -> void:
	if not is_instance_valid(hooked) or hooked.down or hooked.dash_t > 0:
		if is_instance_valid(hooked) and not hooked.down: g.say(hooked.position + Vector2(0, -56), "Free", Color("7ff5e6"))
		hooked = null; rest(1.6); return
	var d := position + (hooked.position - position).normalized() * 56 - hooked.position; hooked.position += d.limit_length(230 * dt); g.collide(hooked, true); tip = hooked.position
	if d.length() < 8 or phase_t <= 0: to = position + (hooked.position - position).normalized() * 50; hooked = null; state = "wind_slam"; phase_t = 0.75
# ---- water
func tide(g, tg: Actor) -> void:
	state = "wind_flood"; phase_t = 2.0 if tides < 2 else 2.2; mid = tg.position; dry.clear(); g.play("train", -14); var a := randf() * TAU
	for i in 14:
		var p := mid + Vector2.from_angle(a + i * 2.1) * Vector2(1, 0.7) * (105.0 + (i % 3) * 22)
		if dry.size() < 3 and not g.solid(p, 16) and g.clear_shot(mid, p) and Rect2(40, 60, g.MAP.x - 80, g.MAP.y - 110).has_point(p) and dry.all(func(q): return q.distance_to(p) > 90): dry.append(p)
	if dry.is_empty(): dry.append(mid)
func is_dry(g, p: Vector2) -> bool: return dry.any(func(q): return g.dist(p, q) < DRY + 5)
func flood(g) -> void:
	tides -= 1; wet = 0.9; g.shake(7); g.play("boom", -4)
	for c in g.cats: if not c.down and g.dist(c.position, mid) < SEA and not is_dry(g, c.position): g.hurt_cat(c, 24, (c.position - position).normalized() * 3)
	for r in g.rats: if not r is Boss and r != pump and not is_dry(g, r.position) and g.dist(r.position, mid) < SEA: r.slow = 2.5; r.push += (r.position - position).normalized() * 160
	if g.state != "play": return
	if tides > 0 and target: tide(g, target)
	else: dry.clear(); rest(1.2 if angry() else 1.6)
func whirl(g, dt: float) -> void:
	for c in g.cats: if not c.down and c.dash_t <= 0 and g.dist(c.position, mid) < HOLE and c.position.distance_to(mid) > 3: c.position += (mid - c.position).limit_length(62 * dt * (1.25 if angry() else 1.0)); g.collide(c, true)
	if phase_t <= 0: wet = 0.4; blow(g, mid, DEEP, 28); rest(1.2)
func blow(g, p: Vector2, r: float, dmg: float) -> void: g.shake(7); g.play("boom", -3); g.puff(p, 9, "smoke", 120, 1.1); strike(g, p, r, dmg, 2.0)
func strike(g, p: Vector2, r: float, dmg: float, back: float) -> void:
	for c in g.cats + g.decoys: if not c.down and g.dist(c.position, p) < r + 3: g.hurt_cat(c, dmg, (c.position - p).normalized() * back)
# ---- what the game asks
func lead(g, r: Actor, dt: float) -> bool:
	if r != pump: return false
	var was := at
	if state == "walk" and at.distance_to(position) > TAUT: r.position = at + g.steer(r, position) * minf(110.0, (at.distance_to(position) - TAUT) * 3) * dt; g.collide(r, true); at = r.position
	rolls = lerpf(rolls, 1.0 if at.distance_to(was) > 10 * dt else 0.0, 0.2)
	r.position = at; r.push = Vector2.ZERO; r.vel = Vector2.ZERO; r.stun = 0; r.nap = 0; r.squash = 0.25 + 0.25 * sin(air * 7); return true
func on_hurt(_g, dmg: float, _trap: bool) -> float: return dmg * (1.6 if state == "open" else 0.1 if shut else 1.0)
func on_die(_g) -> void: hooked = null; dry.clear()
func on_boom(_g, _p: Vector2, _r: float, _dmg: float) -> void: pass
func on_pellet(_g, _b: Dictionary) -> bool: return false
func aim_point(_g) -> Vector2: return position + Vector2(0, -44 if state != "open" else -30)
func note() -> String: return "He is open for %d s" % ceili(phase_t) if state == "open" else "Flood! Stand in a turquoise ring" if state == "wind_flood" else "Break the air pump to open his suit" if shut else ""
func danger(g, p: Vector2) -> Vector2:
	match state:
		"wind_anchor", "anchor":
			var c := Geometry2D.get_closest_point_to_segment(p, from, from + to * far(g)); if g.dist(p, c) < WIDE + 16: return (p - c).normalized() if p.distance_to(c) > 1 else to.orthogonal()
		"wind_slam": if g.dist(p, to) < 84: return (p - to).normalized() if p != to else Vector2.UP
		"wind_steam": if g.dist(p, position) < HOT + 14: return (p - position).normalized()
		"whirl": if g.dist(p, mid) < HOLE: return (p - mid).normalized() if p.distance_to(mid) > 1 else Vector2.UP
		"wind_flood":
			if g.dist(p, mid) < SEA and not dry.any(func(q): return g.dist(p, q) < DRY - 6):
				var b: Vector2 = dry[0]; for q in dry: if q.distance_to(p) < b.distance_to(p): b = q
				return (b - p).normalized()
	return Vector2.ZERO
# ---- drawing
func disc(g, c: CanvasItem, p: Vector2, r: float, k: float) -> void: g.oval(c, p, r, Color(RED, 0.2 + 0.08 * sin(g.run_time * 18))); g.oval(c, p, r * clampf(k, 0, 1), Color(RED, 0.26)); g.oval(c, p, r, PALE, 2 + 2 * k)
func draw_ground(g, c: CanvasItem) -> void:
	if wet > 0: var a := minf(1, wet * 1.6); var r := SEA if state != "walk" or pattern % 3 == 2 else HOLE; g.oval(c, mid, r * (1.0 - 0.25 * wet), Color(WATER, 0.42 * a)); for i in 4: g.oval(c, mid, r * fmod(0.25 * i + wet, 1.0), Color(0.9, 0.98, 1, 0.5 * a), 3)
	match state:
		"wind_anchor":
			var k := 1 - clampf(phase_t / 0.9, 0, 0.98); var n := Vector2(to.orthogonal().x, to.orthogonal().y * 0.8) * WIDE; var e := from + to * far(g); var m := from.lerp(e, k); var s := PackedVector2Array([from + n, e + n, e - n, from - n])
			c.draw_colored_polygon(s, Color(RED, 0.26)); c.draw_colored_polygon(PackedVector2Array([from + n, m + n, m - n, from - n]), Color(RED, 0.28)); s.append(s[0]); c.draw_polyline(s, PALE, 2 + 2 * k, true)
			if runs() and pump.position.distance_to(Geometry2D.get_closest_point_to_segment(pump.position, from, e)) < WIDE + 18: g.oval(c, at, 30 + 3 * sin(t * 12), Color("7ff5e6"), 3)
		"wind_slam": disc(g, c, to, 66, 1 - phase_t / 0.75)
		"wind_steam": disc(g, c, position, HOT, 1 - phase_t / 0.85)
		"wind_flood":
			var k := 1 - clampf(phase_t / 2.0, 0, 1); g.oval(c, mid, SEA, Color(RED, 0.16 + 0.05 * sin(g.run_time * 14))); g.oval(c, mid, SEA * k, Color(RED, 0.16)); g.oval(c, mid, SEA, PALE, 2.5)
			for q in dry: g.oval(c, q, DRY, Color("20383b")); g.oval(c, q, DRY, Color(0.5, 0.96, 0.9, 0.4)); g.oval(c, q, DRY + 3 * sin(t * 9), Color("7ff5e6"), 3)
		"whirl":
			var k := 1 - clampf(phase_t / 1.9, 0, 1); g.oval(c, mid, HOLE, Color(WATER, 0.3)); disc(g, c, mid, DEEP, k)
			for i in 6: var u := 1 - fmod(t * 0.8 + i / 6.0, 1.0); g.oval(c, mid, HOLE * u, Color(0.9, 0.98, 1, 0.75 * (1 - u * 0.5)), 2.4, t * 4 + i, t * 4 + i + 2.0)
		"open": g.oval(c, position, 52, Color(0.5, 0.96, 0.9, 0.25)); g.oval(c, position, 52, Color("7ff5e6"), 2.5)
	if runs():
		g.oval(c, at, 24, Color(1, 0.88, 0.48, 0.9), 2)
		var a := position + Vector2(12 * -face, -6); var s := PackedVector2Array(); var sag := (HOSE - minf(HOSE, a.distance_to(at))) * 0.22
		for i in 17: var u := i / 16.0; s.append(a.lerp(at, u) + Vector2(sin(u * TAU) * 10, sin(u * PI) * sag))
		c.draw_polyline(s, Color("10171a"), 8, true); c.draw_polyline(s, Color("a2492c"), 5, true); var u := fmod(air * 1.1, 1.0); var j := int((1 - u) * 15.9); c.draw_circle(s[j].lerp(s[j + 1], (1 - u) * 16 - j), 4.6, Color("e08a5a"))
func draw_top(_g, c: CanvasItem) -> void:
	if state in ["anchor", "drag"]:
		var h := position + Vector2(48 * face, -62); var q := tip + Vector2(0, -14)
		for i in 15: var p := h.lerp(q, i / 14.0); c.draw_circle(p, 3.8, Color("0b1113")); c.draw_circle(p, 2.5, Color("9aa8aa"))
		c.draw_set_transform(q, to.angle() - PI / 2, Vector2.ONE); Art.blit(c, "diver_anchor", Vector2.ZERO); c.draw_set_transform(Vector2.ZERO)
	if runs():
		var p := at + Vector2(-26, -66); c.draw_rect(Rect2(p, Vector2(52, 7)), Color("0b1113")); c.draw_rect(Rect2(p + Vector2(1, 1), Vector2(50 * clampf(pump.hp / pump.max_hp, 0, 1), 5)), Color("ffe07a"))
