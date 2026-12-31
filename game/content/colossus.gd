class_name Colossus extends Boss
## Iron Colossus: four plates soak up the damage; without them the core is open. Shells, stomp, sweeping beam.
const SPOTS := [Vector2(-5, -53), Vector2(28, -64), Vector2(22, -93), Vector2(-33, -44)]   # in the drawing, which faces left
const OPEN := [1.0, 0.6, 0.4, 0.25, 0.12]   # share of damage that reaches the core with n plates left
const LEN := 330.0
const SWEEP := 1.5
var plate_hp: Array[float] = []
var plate_max := 460.0
var plates: Array[Sprite2D] = []
var shells: Array[Dictionary] = []
var beam_a := 0.0
var beam_dir := 1.0
var beam_len := LEN
var beam_hit := {}
var wreck: Array[Dictionary] = []
func start(k: float) -> Boss:
	setup("colossus", 1700.0 * k, 32.0, 27.0); art_face = -1.0; state = "walk"; chain = false; ball_spr = null; tall = 54.0
	title = "Iron Colossus"; hint = "Break four armour plates, then hit the core."; summon = 13.0; phase_t = 2.0; plate_max *= k
	for i in 4:
		plate_hp.append(plate_max); var s := Sprite2D.new(); s.texture = Art.get_tex("col_plate"); s.position = SPOTS[i] * Art.Z; s.rotation = [0.0, 0.12, -0.08, -0.2][i]; s.scale = Vector2.ONE * [0.85, 0.7, 0.75, 0.75][i]; body.add_child(s); plates.append(s)
	return self
func left() -> int: return plate_hp.reduce(func(n, h): return n + (1 if h > 0 else 0), 0)
func spot(i: int) -> Vector2: return position + Vector2(-SPOTS[i].x * face, SPOTS[i].y)
func core_at() -> Vector2: return spot(0)
func quick() -> float: return 1.0 if left() > 0 else 0.7
func tick(g, dt: float) -> void:
	t += dt; phase_t -= dt; stun = maxf(0, stun - dt); summon -= dt; tick_shells(g, dt)
	for w in wreck: w.t += dt
	if wreck and wreck[0].t > 6.0: wreck.pop_front()
	if g.state != "play" or dead: return
	var tg: Actor = g.near_cat(position); target = tg; vel = Vector2.ZERO
	if tg == null: return
	if summon <= 0: summon = 14.0; g.call_help(4)
	if stun > 0:
		if state != "walk": rest(0.8)
		return
	var d := tg.position - position
	match state:
		"walk":
			if absf(d.x) > 8: face = signf(d.x)
			if g.dist(tg.position, position) > 70: vel = g.steer(self, tg.position) * speed * (1.0 if left() > 0 else 1.5)
			if phase_t <= 0: choose(g, tg, g.dist(tg.position, position))
		"wind_slam":
			to = position
			if phase_t <= 0: g.slam(position, 112, 30, self); rest(1.3 * quick())
		"shell":
			if phase_t <= 0: rest(1.5 * quick())
		"wind_beam":
			if phase_t <= 0: state = "beam"; phase_t = SWEEP; beam_hit.clear(); g.play("swing"); g.shake(5)
		"beam": sweep(g, dt)
func choose(g, tg: Actor, far: float) -> void:
	pattern += 1
	if far < 125 and pattern % 3 != 0: state = "wind_slam"; phase_t = 0.95; to = position
	elif pattern % 2 == 0 and far < LEN:
		state = "wind_beam"; phase_t = 1.25; beam_dir = -1.0 if randf() < 0.5 else 1.0; beam_a = (tg.position - position).angle() - beam_dir * 0.7; beam_len = LEN; g.play("horn", -8)
	else:
		state = "shell"; phase_t = 1.5; g.play("launch"); g.puff(muzzle_at(), 4, "smoke", 60)
		var n := 3 if left() > 0 else 5
		for i in n:
			var a: Actor = g.cats[i % g.cats.size()]
			if a.down: a = tg
			var p := a.position + a.vel * 0.45 + (Vector2.ZERO if i < g.cats.size() else Vector2.from_angle(randf() * TAU) * randf_range(50, 100))
			shells.append({"p": p, "t": 1.15 + i * 0.22, "m": 1.15 + i * 0.22})
func muzzle_at() -> Vector2: return position + Vector2(72 * face, -66)
func tick_shells(g, dt: float) -> void:
	for i in range(shells.size() - 1, -1, -1):
		var s := shells[i]; s.t -= dt
		if s.t <= 0: shells.remove_at(i); g.parts.append({"p": s.p + Vector2(0, -6), "v": Vector2.ZERO, "t": 0.0, "l": 0.22, "n": "burst", "k": 1.6}); g.slam(s.p, 44, 22, self)
func sweep(g, dt: float) -> void:
	beam_a += beam_dir * 1.4 / SWEEP * dt; var dir := Vector2.from_angle(beam_a); beam_len = LEN
	for i in range(3, 23):
		if g.in_wall(position + dir * i * 15.0): beam_len = i * 15.0; break
	for c in g.cats + g.decoys:
		if c.down or g.run_time < beam_hit.get(c, 0.0): continue
		var q := Geometry2D.get_closest_point_to_segment(c.position, position, position + dir * beam_len)
		if g.dist(q, c.position) < 17: beam_hit[c] = g.run_time + 0.5; g.hurt_cat(c, 20, dir)
	if int(t * 20) % 2 == 0: g.puff(position + dir * beam_len, 1, "flame", 50, 0.6)
	if phase_t > 0: return
	if wise and not twice: twice = true; state = "wind_beam"; phase_t = 0.8; beam_dir = -beam_dir; g.play("horn", -8)      # the way back
	else: twice = false; rest(1.5 * quick())
# ---- armour
func hit_plate(g, i: int, dmg: float) -> void:
	if i < 0 or plate_hp[i] <= 0 or dead: return
	g.tally("plate%d" % i, spot(i) + Vector2(0, -10), dmg, Color("c9d3d2")); plate_hp[i] -= dmg; plates[i].modulate = Color.WHITE.lerp(Color(1.0, 0.55, 0.42), 1 - maxf(0, plate_hp[i]) / plate_max)
	if plate_hp[i] > 0: return
	plates[i].visible = false; g.opened(0.06); var p := spot(i); g.puff(p, 8, "smoke", 110); g.shake(8); g.play("snap"); g.play("boom", -6)
	wreck.append({"p": position + Vector2(randf_range(-60, 60), randf_range(12, 34)), "t": 0.0, "from": p})
	if left() == 0: stun = 2.6; g.say(position + Vector2(0, -122), "Core open", Color("7ff5e6"), 18)
	else: g.say(position + Vector2(0, -122), "Plate off, %d left" % left(), Color("ffe07a"))
func nearest(p: Vector2) -> int:
	var b := -1; var bd := 1e9
	for i in 4: if plate_hp[i] > 0 and spot(i).distance_to(p) < bd: bd = spot(i).distance_to(p); b = i
	return b
func on_hurt(g, dmg: float, trap: bool) -> float:
	var n := left()
	if n == 0: return dmg
	var i := nearest(target.position + Vector2(0, -20) if is_instance_valid(target) else position)
	hit_plate(g, i, dmg); return dmg * OPEN[n]
func on_pellet(g, b: Dictionary) -> bool:
	for i in 4: if plate_hp[i] > 0 and spot(i).distance_to(b.p) < 14: hit_plate(g, i, b.d); return true
	return false
## the plate that took the blast is handled in on_hurt; the others are shaken loose too
func on_boom(g, p: Vector2, r: float, dmg: float) -> void:
	if dead or g.dist(p, position) > r + 30: return
	var first := nearest(p)
	for i in 4: if i != first: hit_plate(g, i, dmg * 0.2)
func aim_point(g) -> Vector2: return core_at() if left() == 0 else position + Vector2(0, -44)
func danger(g, p: Vector2) -> Vector2:
	for s in shells: if g.dist(p, s.p) < 66: return (p - s.p).normalized() if p.distance_to(s.p) > 1 else Vector2.UP
	if state == "wind_slam" and g.dist(p, position) < 140: return (p - position).normalized()
	if state in ["wind_beam", "beam"] and p.distance_to(position) < LEN + 20:
		var out := (p - position).normalized(); var side := out.orthogonal() * beam_dir      # the way the beam turns
		var rel := angle_difference(beam_a, out.angle()) * beam_dir; var span := 1.4 if state == "wind_beam" else 1.4 * maxf(0, phase_t) / SWEEP
		if rel > -0.2 and rel < span + 0.2: return (-side if rel < span * 0.35 and state == "wind_beam" else side) + out * 0.3
	return Vector2.ZERO
func draw_ground(g, c: CanvasItem) -> void:
	var red := Color(1, 0.23, 0.12); var edge := Color("ffe3d6"); var pulse := 0.28 + 0.12 * sin(g.run_time * 18)
	for w in wreck: var q := minf(1, w.t * 2.5); Art.blit(c, "col_scrap", w.from.lerp(w.p, q) - Vector2(0, sin(q * PI) * 40), 0.8, Color(1, 1, 1, clampf(6.0 - w.t, 0, 1)))
	for s in shells: g.oval(c, s.p, 50, Color(red, pulse)); g.oval(c, s.p, 50 * (1 - s.t / s.m), Color(red, 0.35)); g.oval(c, s.p, 50, edge, 2.2)
	if state == "wind_slam": g.oval(c, position, 124, Color(red, pulse)); g.oval(c, position, 124 * (1 - maxf(0, phase_t) / 0.95), Color(red, 0.22)); g.oval(c, position, 124, edge, 2.5)
	if state in ["wind_beam", "beam"]:
		var span := beam_dir * (1.4 if state == "wind_beam" else 1.4 * maxf(0.02, phase_t / SWEEP)); var fan := PackedVector2Array([position])
		for i in 13: fan.append(position + Vector2.from_angle(beam_a + span * i / 12.0) * LEN)
		if absf(span) > 0.05: c.draw_colored_polygon(fan, Color(red, pulse * 0.6))
		if state == "wind_beam":
			var f := 1 - maxf(0, phase_t) / 1.25; c.draw_line(position, fan[1], Color(red, 0.8), 5 + f * 5); c.draw_line(position, fan[1], edge, 2); c.draw_line(position, fan[13], Color(edge, 0.5), 1.5)
			var m := position + Vector2.from_angle(beam_a + span * f) * LEN * 0.8; var n := Vector2.from_angle(beam_a + span * f + PI / 2 * beam_dir); c.draw_polyline(PackedVector2Array([m - n * 8 + n.orthogonal() * 9, m + n * 4, m - n * 8 - n.orthogonal() * 9]), edge, 3)
		else: var e := position + Vector2.from_angle(beam_a) * beam_len; c.draw_line(position, e, Color(1, 0.4, 0.1, 0.4), 24); g.oval(c, e, 22, Color(1, 0.6, 0.2, 0.5))
func draw_top(g, c: CanvasItem) -> void:
	for s in shells: if s.t < 0.4: Art.blit(c, "col_shell", s.p - Vector2(0, s.t * 700), 1.1)
	if state == "wind_beam": var f := 1 - maxf(0, phase_t) / 1.25; c.draw_circle(core_at(), 4 + f * 9, Color(1, 0.7, 0.3, 0.6)); c.draw_circle(core_at(), 2 + f * 5, Color("fff0cc"))
	if state == "beam":
		var a := core_at(); var b := position + Vector2.from_angle(beam_a) * beam_len + Vector2(0, -6); var w := 1 + 0.2 * sin(g.run_time * 60)
		c.draw_line(a, b, Color(1, 0.35, 0.1, 0.55), 15 * w, true); c.draw_line(a, b, Color("ffb052"), 8 * w, true); c.draw_line(a, b, Color("fff6e0"), 3.5, true); c.draw_circle(a, 9 * w, Color("ffb052")); c.draw_circle(a, 5, Color("fff6e0")); c.draw_circle(b, 8 * w, Color("ffb052"))
	if left() == 0 and state != "beam": c.draw_circle(core_at(), 12 + 2 * sin(g.run_time * 9), Color(1, 0.7, 0.3, 0.3))
func on_die(g) -> void:
	shells.clear()
	for i in 4: g.parts.append({"p": position + Vector2(randf_range(-40, 40), randf_range(-90, -10)), "v": Vector2.ZERO, "t": 0.0, "l": 0.3 + i * 0.08, "n": "burst", "k": 1.5}); g.puff(position + Vector2(0, -50), 5, "flame", 140)
