class_name Lamps extends Boss
## The Lamplighters: brother and sister with one flame. Whoever carries it is too bright to hit, the other one is not. They share one health bar.
## They throw the flame across to each other. Stand in its way and it goes out: then both sit in the dark and are open.
## The sister is a rat of her own kind in g.rats, so that every weapon finds her; what she takes is taken from the shared health.
const DEPOT := 1000000.0   # her own health never runs out
const APART := 135.0       # how far from their target they stand
const WIRE := 13.0
const OIL := 42.0
const LANE := 23.0
const NEAR := 62.0         # the ring of light: safe inside NEAR and outside FAR
const FAR := 172.0
const REACH := 26.0        # to catch the flame
const RED := Color(1, 0.23, 0.12)
const PALE := Color("ffe3d6")
const RIFT := Color("7ff5e6")
const FIRE := Color("ffb347")
var sis: Actor
var lit := 0               # 0 he, 1 she, -1 dark
var fly := -1.0            # 0..1 on its way
var burnt := {}            # cat -> pause of the wire
var spin := 1.0
var mid := Vector2.ZERO
var wide := 0.0
var turn := 0.0
var jars: Array[Dictionary] = []      # from, p, t
var fires: Array[Dictionary] = []     # p, t, bite
var lanes: Array[Dictionary] = []     # who, a, d, l, t, x, hit
var again := false
func start(k: float) -> Boss:
	setup("lamps", 4000.0 * k, 80.0, 18.0); art_face = -1.0; state = "walk"; chain = false; tall = 40.0
	title = "The Lamplighters"; hint = "Only the one without the flame can be hurt. Catch the flame on its way."; phase_t = 1.8; return self
func angry() -> bool: return hp < max_hp * 0.5
func there() -> bool: return is_instance_valid(sis) and not sis.dead
func who(i: int) -> Actor: return self if i == 0 else sis
func lamp_of(a: Actor) -> Vector2: return a.position + (Vector2(-90 * -a.face, -62) if state == "cross" else Vector2(54 * a.face, -112))
func pose(a: Actor) -> void:
	if state == "dark": Art.put(a.body, a.kind + "_dark")
	elif state == "cross" and lanes.any(func(w): return w.who == a and w.t <= 0 and w.x < w.l): Art.put(a.body, a.kind + "_run")
func animate(dt: float) -> void: super.animate(dt); pose(self)
func tick(g, dt: float) -> void:
	t += dt; phase_t -= dt; summon -= dt; stun = maxf(0, stun - dt); vel = Vector2.ZERO
	if g.state != "play" or dead: return
	if sis == null: join(g)
	var lost := DEPOT - sis.hp
	if lost > 0:
		sis.hp = DEPOT; hp -= lost
		if hp <= 0: g.kill(self, null, false); return
	burning(g, dt)
	if g.state != "play": return
	shut = lit == 0; sis.thick = lit == 1; sis.vel = Vector2.ZERO
	if summon <= 0: summon = 14.0; g.call_help(4)
	var tg: Actor = g.near_cat((position + sis.position) / 2); target = tg
	if tg == null or stun > 0: return
	match state:
		"walk":
			var n := position - sis.position; n = Vector2(1.0 if n.x >= 0 else -1.0, clampf(n.y / 300.0, -0.35, 0.35)).normalized()      # left and right of you, so that you see both
			go(g, self, tg.position + n * APART, tg); go(g, sis, tg.position - n * APART, tg)
			if phase_t <= 0: choose(g, tg)
		"wind_toss":
			if phase_t <= 0: state = "toss"; fly = 0; g.play("launch", -5)
		"toss": toss(g, dt)
		"wind_wire":
			if phase_t <= 0: state = "wire"; phase_t = 2.6; burnt.clear(); g.play("strike", -6)
		"wire":
			turn += spin * (0.62 if angry() else 0.48) * dt; var arm := Vector2.from_angle(turn) * wide
			for i in 2:
				var a := who(i); var was := a.position; a.position = mid + arm * (1 if i == 0 else -1); g.collide(a, true); a.vel = (a.position - was) / dt; face_to(a, mid)
			vel = Vector2.ZERO
			for c in g.cats + g.decoys:
				burnt[c] = burnt.get(c, 0.0) - dt
				if not c.down and c.dash_t <= 0 and burnt[c] <= 0 and on_wire(g, c.position) < WIRE + 6: burnt[c] = 0.8; g.hurt_cat(c, 17, (c.position - mid).normalized())
			if g.state == "play" and phase_t <= 0: rest(1.2)
		"wind_flash":
			if phase_t <= 0:
				g.play("strike", -3); g.shake(5); var p := who(maxi(lit, 0)).position; g.puff(p, 8, "muzzle", 220, 1.2)
				for c in g.cats + g.decoys: var d: float = g.dist(c.position, p); if not c.down and d > NEAR and d < FAR: g.hurt_cat(c, 21, (c.position - p).normalized() * 2)
				rest(1.2)
		"wind_cross":
			if phase_t <= 0: state = "cross"; phase_t = 3.0; g.play("dash")
		"cross": cross(g, dt)
		"dark":
			if phase_t <= 0: lit = randi() % 2; rest(1.0); g.play("launch", -8); g.say(who(lit).position + Vector2(0, -124), "A new flame", FIRE)
func join(g) -> void:
	sis = Actor.new().setup("lamps_b", DEPOT, 0, 18.0); sis.art_face = -1.0; sis.position = position + Vector2(40, 60); g.world.add_child(sis); g.rats.append(sis); g.total += 1
func face_to(a: Actor, p: Vector2) -> void: if absf(p.x - a.position.x) > 6: a.face = signf(p.x - a.position.x)
func go(g, a: Actor, to: Vector2, tg: Actor) -> void:
	face_to(a, tg.position); var d := to - a.position
	if d.length() < 14: return
	var far: bool = a.position.distance_to(tg.position) > 260; var w: Vector2 = g.steer(a, tg.position) if far or not g.clear_shot(a.position, to) and d.length() > 60 else d.normalized()
	a.vel = w * speed * (1.25 if angry() else 1.0) * (1.8 if far else 1.0)
func choose(g, tg: Actor) -> void:
	var gap := position.distance_to(sis.position); pattern += 1
	if pattern % 2 == 1 and gap > 110: state = "wind_toss"; phase_t = 0.9; return
	if gap > 420 or gap < 70: phase_t = 0.3; pattern -= 1; return
	match (pattern / 2) % 4:
		1: state = "wind_wire"; phase_t = 1.05; mid = (position + sis.position) / 2; wide = gap / 2; turn = (position - mid).angle(); spin = 1.0 if randf() < 0.5 else -1.0; g.play("click")
		2: oil(g); rest(2.2)
		3: aim_cross(g, tg); again = wise
		0: state = "wind_flash"; phase_t = 1.15; g.play("click")
# ---- the flame
func path() -> Array: return [who(lit).position, who(1 - lit).position]
func flame() -> Vector2: var q := path(); return (q[0] as Vector2).lerp(q[1], fly)
func toss(g, dt: float) -> void:
	fly += dt / (0.95 if not angry() else 0.8)
	if fly > 0.12 and fly < 0.88:
		for c in g.cats:
			if c.down or g.dist(c.position, flame()) > REACH: continue
			g.say(c.position + Vector2(0, -62), "Flame caught", RIFT, 18); g.opened(0.1); g.play("flute_off", -6); g.puff(flame(), 8); fly = -1; lit = -1; state = "dark"; phase_t = 4.6; fires.clear(); jars.clear(); return
	if fly >= 1: fly = -1; lit = 1 - lit; rest(0.9 if angry() else 1.3)
# ---- oil and fire
func oil(g) -> void:
	g.play("launch", -4); var src := who(maxi(lit, 0)); var up: Array = g.cats.filter(func(c): return not c.down)
	for i in (6 if angry() else 4):
		var c: Actor = up[i % up.size()]; var p := c.position + (Vector2.ZERO if i < up.size() else Vector2.from_angle(i * 2.4 + t) * Vector2(1, 0.7) * 88)
		if not g.in_wall(p): jars.append({"from": src.position, "p": p, "t": 1.0 + 0.12 * i, "m": 1.0 + 0.12 * i})
func burning(g, dt: float) -> void:
	for j in jars.duplicate():
		j.t -= dt
		if j.t > 0: continue
		jars.erase(j); g.play("snap", -4); fires.append({"p": j.p, "t": 2.4, "bite": 0.0}); g.puff(j.p, 4, "flame", 60)
		for c in g.cats + g.decoys: if not c.down and g.dist(c.position, j.p) < OIL + 3: g.hurt_cat(c, 14, (c.position - j.p).normalized())
		if g.state != "play": return
	for f in fires.duplicate():
		f.t -= dt; f.bite -= dt
		if f.t <= 0: fires.erase(f); continue
		if f.bite > 0: continue
		for c in g.cats: if not c.down and g.dist(c.position, f.p) < OIL - 4: f.bite = 0.5; g.hurt_cat(c, 6)
		if g.state != "play": return
# ---- the run
func aim_cross(g, tg: Actor) -> void:
	state = "wind_cross"; phase_t = 0.95; lanes.clear(); g.play("horn", -9)
	for i in 2:
		var a := who(i); var d := tg.position - a.position; d = (d + d.normalized().orthogonal() * (42.0 if i else -42.0)); var n := d.normalized(); face_to(a, tg.position)
		lanes.append({"who": a, "a": a.position, "d": n, "l": (d.length() + 130) * clampf(RatPack.sight(g, a.position, a.position + n * (d.length() + 130)), 0.1, 1.0), "t": 0.28 * i, "x": 0.0, "hit": []})
func cross(g, dt: float) -> void:
	var busy := false
	for w in lanes:
		w.t -= dt; var a: Actor = w.who
		if w.t > 0: busy = true; continue
		if w.x >= w.l: continue
		busy = true; w.x += 540 * dt; a.position = w.a + w.d * minf(w.x, w.l); g.collide(a, true); a.vel = w.d * 100
		for c in g.cats + g.decoys: if not c.down and c not in w.hit and g.dist(c.position, a.position) < LANE + 7: w.hit.append(c); g.hurt_cat(c, 23, w.d.orthogonal() * signf((c.position - a.position).dot(w.d.orthogonal()) + 0.01) * 2)
		if g.state != "play": return
	vel = Vector2.ZERO      # he moves here, not in tick_boss
	if busy and phase_t > 0: return
	lanes.clear()
	if again and target: again = false; aim_cross(g, target); phase_t = 0.8
	else: rest(1.2)
func on_wire(g, p: Vector2) -> float: return g.dist(p, Geometry2D.get_closest_point_to_segment(p, position, sis.position))
# ---- what the game asks
func lead(g, r: Actor, dt: float) -> bool:
	if r != sis: return false
	if state == "walk": r.position += r.vel * Vector2(1, 0.86) * dt; g.collide(r, true)
	r.push = Vector2.ZERO; r.stun = 0; r.nap = 0; return true
func moved(r: Actor) -> void: if r == sis: pose(r)
func guard(r: Actor) -> float: return 1.0 if r != sis else 0.12 if lit == 1 else 1.6 if lit < 0 else 1.0
func on_hurt(_g, dmg: float, _trap: bool) -> float: return dmg * (0.12 if lit == 0 else 1.6 if lit < 0 else 1.0)
func on_die(g) -> void: jars.clear(); fires.clear(); lanes.clear(); g.puff(position + Vector2(0, -40), 8)
func on_boom(_g, _p: Vector2, _r: float, _dmg: float) -> void: pass
func on_pellet(_g, _b: Dictionary) -> bool: return false
func mark() -> Vector2: return sis.position if lit == 0 and is_instance_valid(sis) else position      # the one without the flame
func aim_point(_g) -> Vector2: return position + Vector2(0, -34 if state != "dark" else -24)
func note() -> String: return "Stand in the way of the flame" if state in ["wind_toss", "toss"] else "Both are open" if state == "dark" else ""
func away(p: Vector2, q: Vector2) -> Vector2: return (p - q).normalized() if p.distance_to(q) > 1 else Vector2.UP
func danger(g, p: Vector2) -> Vector2:
	for j in jars: if g.dist(p, j.p) < OIL + 14: return away(p, j.p)
	for f in fires: if g.dist(p, f.p) < OIL + 10: return away(p, f.p)
	match state:
		"wind_wire", "wire":
			var c := Geometry2D.get_closest_point_to_segment(p, position, sis.position); if g.dist(p, c) < WIRE + (24 if state == "wind_wire" else 30): return away(p, c)
		"wind_flash":
			var q := who(maxi(lit, 0)).position; var d: float = g.dist(p, q); if d > NEAR - 6 and d < FAR + 8: return away(q, p) if d < 112 else away(p, q)
		"wind_cross", "cross":
			for w in lanes:
				var c := Geometry2D.get_closest_point_to_segment(p, w.a, w.a + w.d * w.l)
				if g.dist(p, c) < LANE + 14 and (p - w.a).dot(w.d) > w.x - 20: return away(p, c)
	return Vector2.ZERO
# ---- drawing
func strip(c: CanvasItem, a: Vector2, b: Vector2, w: float, k: float) -> void:
	var o := (b - a).normalized().orthogonal(); var n := Vector2(o.x, o.y * 0.8) * w; var m := a.lerp(b, clampf(k, 0.02, 1)); var s := PackedVector2Array([a + n, b + n, b - n, a - n])
	c.draw_colored_polygon(s, Color(RED, 0.24 + 0.08 * sin(t * 18))); c.draw_colored_polygon(PackedVector2Array([a + n, m + n, m - n, a - n]), Color(RED, 0.28)); s.append(s[0]); c.draw_polyline(s, PALE, 1.8 + 1.6 * k, true)
func draw_ground(g, c: CanvasItem) -> void:
	if not there(): return
	for j in jars: var k: float = 1 - clampf(j.t / j.m, 0, 1); g.oval(c, j.p, OIL, Color(RED, 0.2)); g.oval(c, j.p, OIL * k, Color(RED, 0.28)); g.oval(c, j.p, OIL, PALE, 1.8 + k)
	for f in fires: var a := minf(1, f.t * 2); g.oval(c, f.p, OIL, Color(0.1, 0.05, 0.02, 0.5 * a)); g.oval(c, f.p, OIL, Color(RED, 0.34 * a)); g.oval(c, f.p, OIL, Color(PALE, 0.8 * a), 1.6)
	if state == "dark": for i in 2: g.oval(c, who(i).position, 46, Color(0.5, 0.96, 0.9, 0.25)); g.oval(c, who(i).position, 46, RIFT, 2.5)
	elif lit >= 0 and state not in ["toss"]: g.oval(c, who(lit).position, 44, Color(FIRE, 0.22)); g.oval(c, who(lit).position, 44 + 2 * sin(t * 7), Color(FIRE, 0.7), 1.8)
	match state:
		"wind_toss", "toss":
			var q := path(); var a: Vector2 = q[0]; var b: Vector2 = q[1]; var l := a.distance_to(b); var n := (b - a).normalized(); var i := 34.0
			while i < l - 30: var p := a + n * (i + fmod(t * 60, 22)); c.draw_polyline(PackedVector2Array([p - n * 6 + n.orthogonal() * 7, p, p - n * 6 - n.orthogonal() * 7]), Color(RIFT, 0.85), 3, true); i += 22
			if state == "toss": g.oval(c, flame(), REACH, Color(RIFT, 0.3)); g.oval(c, flame(), REACH, RIFT, 2.4)
		"wind_wire": strip(c, position, sis.position, WIRE, 1 - phase_t / 1.05); arrows(c)
		"wire": strip(c, position, sis.position, WIRE, 1); arrows(c)
		"wind_flash":
			var p := who(maxi(lit, 0)).position; var k := 1 - clampf(phase_t / 1.15, 0, 0.99); g.oval(c, p, (NEAR + FAR) / 2, Color(RED, 0.24), FAR - NEAR); var e := lerpf(NEAR, FAR, k); g.oval(c, p, (NEAR + e) / 2, Color(RED, 0.28), maxf(1, e - NEAR)); g.oval(c, p, FAR, PALE, 2.4); g.oval(c, p, NEAR, RIFT, 3)
		"wind_cross": for w in lanes: strip(c, w.a, w.a + w.d * w.l, LANE, 1 - phase_t / 0.95)
		"cross": for w in lanes: if w.x < w.l: strip(c, w.a + w.d * w.x, w.a + w.d * w.l, LANE, 1)
## which way the wire will turn
func arrows(c: CanvasItem) -> void:
	for i in 2:
		var a := who(i).position; var n := (a - mid).normalized().orthogonal() * spin; var p := mid + (a - mid) * 0.72 + n * 34; var s := n.orthogonal() * 9
		for j in 2: c.draw_polyline(PackedVector2Array([p + n * (j * 10 - 8) + s, p + n * (j * 10), p + n * (j * 10 - 8) - s]), Color("ffe07a", 0.95 - 0.35 * j), 4, true)
func burn_at(c: CanvasItem, p: Vector2, k: float) -> void: c.draw_circle(p, 22 * k, Color(FIRE, 0.2)); c.draw_circle(p, 13 * k, Color(FIRE, 0.35)); Art.blit(c, "flame", p + Vector2(0, 9 * k), k * (0.9 + 0.1 * sin(t * 16)))
func draw_top(_g, c: CanvasItem) -> void:
	if not there(): return
	for f in fires: for i in 3: Art.blit(c, "flame", f.p + Vector2((i - 1) * 20, 6 - (i % 2) * 14), (0.9 + 0.15 * sin(t * 13 + i * 2)) * minf(1, f.t * 2))
	for j in jars: var k: float = 1 - j.t / j.m; var p: Vector2 = (j.from as Vector2).lerp(j.p, k) + Vector2(0, -20 - sin(k * PI) * 80); c.draw_circle(p, 7, Color("10171a")); c.draw_circle(p, 5.4, Color("c58a2e")); c.draw_circle(p + Vector2(0, -7), 3, FIRE)
	if state == "wire":
		var a := position + Vector2(0, -34); var b := sis.position + Vector2(0, -34)
		for q in [[9.0, Color(FIRE, 0.35)], [4.0, FIRE], [1.6, Color("fffbe6")]]: var s := PackedVector2Array(); for i in 13: s.append(a.lerp(b, i / 12.0) + Vector2(0, sin(i / 12.0 * PI) * 16 + sin(t * 30 + i * 2) * 2)); c.draw_polyline(s, q[1], q[0], true)
	if state == "toss" and fly >= 0: burn_at(c, flame() + Vector2(0, -26 - sin(fly * PI) * 34), 1.5)
	elif lit >= 0: burn_at(c, lamp_of(who(lit)), 1.1 if state != "wind_flash" else 1.4 + sin(t * 20) * 0.3)
