class_name Recruits
## Five rats that join the endless mode later, and the story from chapter three on (content/nights.gd). Pictures: <kind>_* in art/pack_guests. RatPack calls step, clear and the drawing.
## digger: goes under and comes up behind you. umbrella: sends shots back. drummer: his beat makes the others sprint, one hit silences him.
## netter: a net holds you, a dash frees you. glider: flies over walls and traps, his load falls where he is shot down.
const KINDS := {
	"digger": {"hp": 85.0, "speed": 62.0, "radius": 9.0, "wave": 8, "weight": 0.3, "most": 3, "drop": "plate"},
	"umbrella": {"hp": 90.0, "speed": 54.0, "radius": 9.0, "wave": 11, "weight": 0.3, "most": 3, "drop": "leather"},
	"drummer": {"hp": 120.0, "speed": 52.0, "radius": 10.0, "wave": 14, "weight": 0.3, "most": 2, "drop": "leather"},
	"netter": {"hp": 80.0, "speed": 58.0, "radius": 9.0, "wave": 17, "weight": 0.3, "most": 3, "drop": "leather"},
	"glider": {"hp": 60.0, "speed": 96.0, "radius": 8.0, "wave": 20, "weight": 0.35, "most": 4, "drop": "powder"}}
const MEET := {
	"digger": ["Digger", "He comes up where the ground cracks. Step off it, then hit him."],
	"umbrella": ["Umbrella rat", "His umbrella sends shots back. Go around it or wait until it shuts."],
	"drummer": ["Drummer", "His beat makes the others sprint. One hit stops it."],
	"netter": ["Netter", "Step out of the circle. If the net holds you, dash."],
	"glider": ["Glider", "He flies over walls and traps. Shot down, his load falls on the others."]}
const RED := RatPack.RED
const EDGE := RatPack.EDGE
const GOLD := Color("ffe07a")
const EARTH := Color("4a3b2e")
const PIT := 44.0          # where the digger comes up
const RISE := 0.9
const BEAT := 150.0        # how far the drum is heard
const ROLL := 0.9
const NET := 40.0
const CAST := 1.0
const HOLD := 1.2
const LOAD := 42.0
const FALL := 0.9
const HIGH := 34.0         # how high the glider flies
static var want := ""      # test links: #wave-12-digger
static var now := 0.0
static var quick := {}     # id of a rat -> how long it still sprints
static var nets: Array[Dictionary] = []      # from, p, t
static var loads: Array[Dictionary] = []     # p, t, l, ours
static var told := 0.0
static var held := {}      # cat -> how long the net holds it
static func clear() -> void: quick.clear(); nets.clear(); loads.clear(); held.clear(); now = 0; told = 0
## into the queue of an endless wave, for runners
static func fill(g, q: Array[String]) -> void:
	if g.edition < 1: return
	for k in KINDS:
		var s: Dictionary = KINDS[k]
		if g.wave < s.wave: continue
		for i in clampi(int((g.wave - s.wave + 1) * s.weight), 1, s.most):
			q.append(k)
			for j in 2: if q.count("runner") > 6: q.erase("runner")
	if want in KINDS: q.clear(); for i in 16: q.append(want if i % 2 else "runner")
## explained once, when the first one is well inside the picture and nothing else is being said
static func present(g) -> void:
	if g.sim or g.hud.ban or g.intro_t > 0 or g.me == null or g.me.down: return
	var seen: Rect2 = Rect2(Vector2.ZERO, g.hud.size).grow(-30); var t: Transform2D = g.hud.view()
	for r in g.rats: if KINDS.has(r.kind) and "rat_" + r.kind not in Save.d.taught and not under(r) and seen.has_point(t * r.position): meet(g, r.kind); return
static func meet(g, k: String) -> void:
	if g.sim or g.hud.ban or "rat_" + k in Save.d.taught: return
	Save.d.taught.append("rat_" + k); g.hud.banner(MEET[k][0], MEET[k][1])
# ---------------------------------------------------------------- what the rest of the game asks
static func under(r: Actor) -> bool: return r.kind == "digger" and r.state in ["under", "mark"]
static func flies(r: Actor) -> bool: return r.kind == "glider"
static func high(r: Actor) -> float: return HIGH if r.kind == "glider" else 0.0
static func open(r: Actor) -> bool: return r.kind == "umbrella" and r.thick and r.stun <= 0
static func front(r: Actor, dir: Vector2) -> bool: return open(r) and dir != Vector2.ZERO and -dir.dot(r.aim) > 0.35
static func pace(r: Actor) -> float: return 1.9 if quick.has(r.get_instance_id()) else 1.0
static func grip(c: Actor) -> float: return 0.0 if held.has(c) else 1.0
## auto aim: nobody under the ground, and nobody who would only send the shot back
static func skip(c: Actor, r: Actor) -> bool: return under(r) or front(r, (r.position - c.position).normalized())
## nothing reaches a digger under the ground, only a trap pulls him out
static func safe(g, r: Actor, trap: bool) -> bool:
	if not under(r): return false
	if trap: up(r, 1.6); g.puff(r.position, 5, "smoke", 60); g.say(r.position + Vector2(0, -46), "Pulled out", Kit.RIFT, 14)
	return not trap
static func up(r: Actor, t: float) -> void: r.state = "open"; r.t = t; r.body.visible = true; r.shade.visible = true
## a shot meets the open umbrella and flies back
static func mirror(g, b: Dictionary, r: Actor) -> bool:
	var dir: Vector2 = b.v.normalized()
	if not front(r, dir): return false
	b.d = 14.0 if b.k == "rocket" else clampf(b.d * 0.2, 4.0, 9.0); b.v = -dir.rotated(randf_range(-0.1, 0.1)) * 330; b.l = 260.0; b.k = "rat"; b.by = r; b.o = r.position; b.erase("sig")
	g.play("clang", -9, 0.08); g.puff(b.p, 1, "muzzle", 30, 0.4); return true
static func danger(g, p: Vector2) -> bool:
	for n in nets: if g.dist(p, n.p) < NET: return true
	for l in loads: if not l.ours and g.dist(p, l.p) < LOAD: return true
	for r in g.rats: if r.state == "mark" and r.kind == "digger" and g.dist(p, r.position) < PIT: return true
	return false
static func on_hurt(g, r: Actor, dmg: float, dir: Vector2, trap: bool) -> float:
	match r.kind:
		"digger": if r.state == "open": return dmg * 1.5
		"umbrella": if not trap and front(r, dir): g.play("clang", -9, 0.1); return dmg * 0.2
		"drummer":
			if (r.revive <= 0 or r.state == "roll") and now > told: told = now + 0.8; g.say(r.position + Vector2(0, -58), "Off the beat", Kit.RIFT, 14)
			r.revive = 2.0; r.state = ""; r.t = maxf(r.t, 2.0)
	return dmg
static func on_death(g, r: Actor) -> void:
	quick.erase(r.get_instance_id())
	if r.kind == "glider" and r.ammo == 0: loads.append({"p": r.position, "t": 0.4, "l": 0.4, "ours": true})
# ---------------------------------------------------------------- every frame
static func step(g, dt: float) -> void:
	now += dt; present(g)
	for i in quick.keys():
		quick[i] -= dt
		if quick[i] <= 0: quick.erase(i)
	for c in held.keys():
		held[c] -= dt
		if held[c] <= 0 or c.dash_t > 0 or c.down:
			if c.dash_t > 0: g.say(c.position + Vector2(0, -56), "Free", Kit.RIFT, 15)
			held.erase(c)
	for n in nets.duplicate():
		n.t -= dt
		if n.t > 0: continue
		nets.erase(n); g.play("set", -4); g.puff(n.p, 3, "smoke", 50, 0.6)
		for c in g.cats:
			if not c.down and c.safe <= 0 and c.dash_t <= 0 and g.dist(c.position, n.p) < NET: held[c] = HOLD; c.vel = Vector2.ZERO; g.say(c.position + Vector2(0, -56), "Caught", Color("ff9c86"), 15); g.hurt_cat(c, 4.0)
		if g.state != "play": return
	for l in loads.duplicate():
		l.t -= dt
		if l.t > 0: continue
		loads.erase(l); g.boom(l.p, LOAD, 90.0 if l.ours else 40.0, null)
		if not l.ours: for c in g.cats + g.decoys: if not c.down and g.dist(c.position, l.p) < LOAD: g.hurt_cat(c, 18.0, (c.position - l.p).normalized() * 2)
		if g.state != "play": return
	if g.sim: return
	for r in g.rats:
		match r.kind:
			"glider": r.body.position.y = -HIGH + sin(now * 5 + r.position.x * 0.02) * 2.5; look(r, r.aim.x)
			"umbrella":
				if not open(r): Art.put(r.body, "umbrella_shut_w%d" % (int(r.walk * 1.5) % 6) if r.walk > 0 else "umbrella_shut_1")
				look(r, r.aim.x)
			"drummer": if r.state == "roll": r.body.position.y = -absf(sin(now * 22)) * 3
			"digger": var gone := under(r); r.body.visible = not gone; r.shade.visible = not gone
static func look(r: Actor, x: float) -> void: r.face = -1.0 if x < 0 else 1.0; r.body.scale.x = absf(r.body.scale.x) * r.face * r.art_face
static func tick(g, r: Actor, dt: float, tg: Actor, d: float, dir: Vector2) -> Vector2:
	match r.kind:
		"digger": return digger(g, r, dt, tg, d, dir)
		"umbrella": return umbrella(g, r, dt, tg, d, dir)
		"drummer": return drummer(g, r, dt, tg, d, dir)
		"netter":
			if r.state == "bite" or d < 34: return RatPack.bite(g, r, tg, d, dir, 9.0)
			if r.t <= 0 and d < 250 and RatPack.inside(g, r) and RatPack.sight(g, r.position, tg.position) >= 1.0:
				var to: Vector2 = tg.position + tg.vel * 0.35; r.t = randf_range(3.6, 4.6); g.play("launch", -8); nets.append({"from": r.position, "p": to if not g.in_wall(to) else tg.position, "t": CAST}); return Vector2.ZERO
			return RatPack.hold(g, r, tg, d, dir, 110, 200) if r.t > 0.8 else g.steer(r, tg.position)
		"glider": var to := Nights.steal(g, r); return glider(g, r, dt, tg, d, dir) if to == Vector2.INF else to
	return Vector2.ZERO
static func digger(g, r: Actor, dt: float, tg: Actor, d: float, dir: Vector2) -> Vector2:
	match r.state:
		"dig":
			if r.t <= 0: r.state = "under"; r.revive = 3.4; g.puff(r.position, 5, "smoke", 50)
			return Vector2.ZERO
		"under":
			r.revive -= dt; var to: Vector2 = tg.position - tg.aim * Vector2(28, 20)
			if g.in_wall(to): to = tg.position
			if g.dist(r.position, to) < 14 or r.revive <= 0: r.state = "mark"; r.t = RISE; g.play("click", -4); return Vector2.ZERO
			return g.steer(r, to) * 2.3 if d > 60 else (to - r.position).normalized() * 2.3
		"mark":
			if r.t > 0: return Vector2.ZERO
			up(r, 1.7); g.shake(3); g.play("boom", -8); g.puff(r.position, 7, "smoke", 90)
			for c in g.cats + g.decoys: if not c.down and g.dist(c.position, r.position) < PIT: g.hurt_cat(c, 20.0, (c.position - r.position).normalized() * 2.5)
			return Vector2.ZERO
		"open":
			if r.t <= 0: r.state = ""; r.t = randf_range(2.2, 3.2)
			return Vector2.ZERO
	if r.state == "bite" or d < 36: return RatPack.bite(g, r, tg, d, dir, 10.0)
	if r.t <= 0 and d < 330 and RatPack.inside(g, r): r.state = "dig"; r.t = 0.6; g.play("set", -4); return Vector2.ZERO
	return g.steer(r, tg.position)
static func umbrella(g, r: Actor, dt: float, tg: Actor, d: float, dir: Vector2) -> Vector2:
	r.revive -= dt
	if r.revive <= 0: r.thick = not r.thick and RatPack.inside(g, r); r.revive = 3.2 if r.thick else 1.8; r.aim = dir if r.thick else r.aim
	r.aim = Vector2.from_angle(rotate_toward(r.aim.angle(), dir.angle(), (1.5 if r.thick else 6.0) * dt))
	return RatPack.bite(g, r, tg, d, dir, 10.0) * (0.85 if r.thick else 0.5)
static func drummer(g, r: Actor, dt: float, tg: Actor, d: float, dir: Vector2) -> Vector2:
	r.revive -= dt
	if r.state == "roll":
		if r.t <= 0:
			r.state = ""; r.t = 3.4; g.play("drum", -2)
			for a in g.rats: if a != r and not a is Boss and not a.elite and g.dist(a.position, r.position) < BEAT: quick[a.get_instance_id()] = 1.3
		return Vector2.ZERO
	if r.t <= 0 and r.revive <= 0 and RatPack.inside(g, r) and g.rats_in(r.position, BEAT) > 1: r.state = "roll"; r.t = ROLL; g.play("drum_roll", -8, 0.2); return Vector2.ZERO
	return RatPack.hold(g, r, tg, d, dir, 150, 230)
static func glider(g, r: Actor, dt: float, tg: Actor, d: float, dir: Vector2) -> Vector2:
	if r.ammo == 1 and r.t <= 0: r.ammo = 0; r.t = 0.2
	var to: Vector2 = tg.position + tg.vel * 0.5
	if r.ammo == 0 and r.t <= 0 and g.dist(r.position, to) < 46 and RatPack.inside(g, r) and not g.in_wall(to):
		r.ammo = 1; r.t = 3.0; g.play("launch", -10); loads.append({"p": to, "t": FALL, "l": FALL, "ours": false})
	if r.ammo == 0 or d > 190: r.aim = Vector2.from_angle(rotate_toward(r.aim.angle(), dir.angle(), 2.6 * dt))      # else he flies on and turns further out
	return r.aim
# ---------------------------------------------------------------- pictures
static func ring(g, c: CanvasItem, p: Vector2, r: float, k: float, col := RED, edge := EDGE) -> void:
	g.oval(c, p, r, Color(col, 0.2)); g.oval(c, p, r * clampf(k, 0, 1), Color(col, 0.28)); g.oval(c, p, r, edge, 1.6)
static func draw_ground(g, c: CanvasItem) -> void:
	for n in nets: ring(g, c, n.p, NET, 1 - n.t / CAST)
	for l in loads:
		if l.ours: ring(g, c, l.p, LOAD, 1 - l.t / l.l, Kit.RIFT, Kit.RIFT)
		else: ring(g, c, l.p, LOAD, 1 - l.t / l.l)
	for r in g.rats:
		match r.kind:
			"digger":
				if r.state == "mark": ring(g, c, r.position, PIT, 1 - r.t / RISE)
				if under(r) or r.state == "dig":
					var s := 1.0 if r.state != "dig" else 1 - clampf(r.t / 0.6, 0, 1); var w := sin(now * 26) * 1.2
					if r.state == "under": for i in 3: g.oval(c, r.position - r.vel.normalized() * (12 + i * 10), 8 - i * 2, Color(EARTH, 0.6 - i * 0.16))
					g.oval(c, r.position, 17 * s, Color(0.05, 0.05, 0.05, 0.7)); c.draw_circle(r.position + Vector2(0, -4 * s + w * 0.4), 11 * s, EARTH); c.draw_circle(r.position + Vector2(-3, -7 * s + w * 0.4), 6.5 * s, Color("6b5642"))
					for i in 5: c.draw_circle(r.position + Vector2(cos(i * 1.26 + 0.4) * 15 * s, sin(i * 1.26 + 0.4) * 9 * s + w * (i % 2)), 3.2, Color("7f6850") if i % 2 else EARTH)
			"umbrella":
				if open(r): var a: float = r.aim.angle(); g.oval(c, r.position, 23, Color(EDGE, 0.8), 3, a - 1.15, a + 1.15)
			"drummer":
				if r.state == "roll": g.oval(c, r.position, BEAT, Color(GOLD, 0.06)); g.oval(c, r.position, BEAT * (1 - clampf(r.t / ROLL, 0, 1)), Color(GOLD, 0.7), 2); g.oval(c, r.position, BEAT, Color(GOLD, 0.5), 1.4)
		if quick.has(r.get_instance_id()): g.oval(c, r.position, r.radius + 5, Color(GOLD, 0.9), 1.6); for i in 2: c.draw_line(r.position - r.vel.normalized() * (12 + i * 5) + Vector2(0, -6 - i * 7), r.position - r.vel.normalized() * (22 + i * 5) + Vector2(0, -6 - i * 7), Color(GOLD, 0.6), 1.6)
static func mesh(c: CanvasItem, p: Vector2, r: float, a: float) -> void:
	for k in [[Color(0.06, 0.08, 0.09, a), 3.4], [Color("dfbd86", a), 1.6]]:
		for i in range(-2, 3):
			var x := r * i / 2.6; var h := sqrt(maxf(0, r * r - x * x))
			c.draw_line(p + Vector2(x - h * 0.3, -h) * Vector2(1, 0.8), p + Vector2(x + h * 0.3, h) * Vector2(1, 0.8), k[0], k[1]); c.draw_line(p + Vector2(-h, x) * Vector2(1, 0.8), p + Vector2(h, x) * Vector2(1, 0.8), k[0], k[1])
static func draw_top(g, c: CanvasItem) -> void:
	for n in nets: var k: float = 1 - n.t / CAST; mesh(c, n.from.lerp(n.p, k) + Vector2(0, -14 - sin(k * PI) * 70), 8 + 16 * k, 1.0)
	for l in loads:
		var p: Vector2 = l.p + Vector2(0, -8 - HIGH * pow(l.t / l.l, 0.7)); c.draw_circle(p, 7, Color("10171a")); c.draw_circle(p, 5.4, Color("6f7d3a")); c.draw_rect(Rect2(p + Vector2(-2, -10), Vector2(4, 4)), Color("c9d2d0"))
	for q in held: if is_instance_valid(q): mesh(c, q.position + Vector2(0, -16), 25, minf(1, held[q] * 4))
	for r in g.rats:
		if r.kind == "drummer" and r.revive > 0: c.draw_line(r.position + Vector2(-7, -62), r.position + Vector2(7, -50), Color(Kit.RIFT, 0.9), 2.4); c.draw_circle(r.position + Vector2(-2, -52), 3, Color(Kit.RIFT, 0.9)); c.draw_line(r.position + Vector2(1, -52), r.position + Vector2(1, -62), Color(Kit.RIFT, 0.9), 1.8)
