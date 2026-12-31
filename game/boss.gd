class_name Boss extends Actor
## The Foreman: swings a wrecking ball, throws it, gets stuck. Break the chain and he fights with his fists.
var ball := Vector2.ZERO
var ball_spr: Sprite2D
var chain_hp := 420.0
var chain_max := 420.0
var chain := true
var phase_t := 1.6
var ang := 0.0
var from := Vector2.ZERO
var to := Vector2.ZERO
var pattern := 0
var hit := {}
var summon := 9.0
var trap_hits: Array[float] = []
var title := "The Foreman"
var hint := "When his ball gets stuck, shoot the chain."
var wise := false         # second visit: one more move, see learn()
var twice := false        # the extra move is under way
var waves: Array[Dictionary] = []      # rings that run over the ground
var shut := false         # nothing gets through now, auto aim looks for something else
var tall := 40.0          # height of the hit area centre
func start(k: float) -> Boss:
	setup("foreman", 2300.0 * k, 46.0, 25.0); art_face = -1.0; state = "walk"
	chain_hp *= k; chain_max = chain_hp
	ball_spr = Art.sprite("ball"); return self
const NEWS := {"foreman": "He has learned: his stuck ball sends out a ring. Dash through it.", "colossus": "It has learned: the beam comes back.", "brood": "She has learned: she leaps twice.", "king": "He has learned: the rings come in pairs.", "conductor": "He has learned: a second express comes the other way.",
	"piper": "He has learned: the ring has no gap. Dash through it.", "diver": "He has learned: the flood comes twice. Look for new dry ground.", "lamps": "They have learned: after the run they turn around and run again."}
func learn() -> void: wise = true; hint = NEWS[kind]
func pulse(g, p: Vector2) -> void: waves.append({"p": p, "r": 18.0, "hit": []})
func tick_waves(g, dt: float) -> void:
	for w in waves.duplicate():
		w.r += 150 * dt
		for c in g.cats: if not c.down and c not in w.hit and absf(g.dist(c.position, w.p) - w.r) < 12: w.hit.append(c); g.hurt_cat(c, 14, (c.position - w.p).normalized())
		if w.r > 230: waves.erase(w)
		if g.state != "play": return
func draw_waves(g, c: CanvasItem) -> void:
	for w in waves: var k := clampf((230 - w.r) / 60, 0, 1); g.oval(c, w.p, w.r, Color(1, 0.23, 0.12, 0.35 * k), 16); g.oval(c, w.p, w.r, Color(Color("ffe3d6"), k), 3)
func hand() -> Vector2: return position + Vector2(33 * face, -28)
func tick(g, dt: float) -> void:
	t += dt; phase_t -= dt; stun = maxf(0, stun - dt)
	var tg: Actor = g.near_cat(position)
	if tg == null: vel = Vector2.ZERO; return
	target = tg
	var d := tg.position - position
	if state in ["walk"]: face = signf(d.x) if absf(d.x) > 6 else face
	summon -= dt
	if summon <= 0: summon = 11.0; g.call_help(4)
	if stun > 0:
		vel = Vector2.ZERO
		if chain and state != "stuck": ball = ball.lerp(position + Vector2(40 * face, 4), 0.2)
		return
	match state:
		"walk":
			vel = g.steer(self, tg.position) * speed * (1.0 if chain else 1.9)
			if chain: ball = ball.lerp(position + Vector2(38 * face + sin(t * 3) * 5, 5), 0.18)
			if phase_t <= 0:
				vel = Vector2.ZERO; hit = {}
				if chain:
					if d.length() < 130 and pattern % 3 != 2: state = "wind_swing"; phase_t = 0.95
					else: state = "wind_throw"; phase_t = 0.85; from = position; to = position + d.normalized() * 290
					pattern += 1
				elif d.length() < 78: state = "wind_slam"; phase_t = 0.6; to = position + d.normalized() * 34
				elif d.length() < 330: state = "wind_charge"; phase_t = 0.7; from = position; to = position + d.normalized() * 260
				else: phase_t = 0.3
		"wind_swing":
			vel = Vector2.ZERO; ang = d.angle() - PI; ball = ball.lerp(position + Vector2.from_angle(ang) * Vector2(70, 46), 0.15)
			if phase_t <= 0: state = "swing"; phase_t = 1.15; g.play("swing")
		"swing":
			ang += dt * TAU * 1.5; ball = position + Vector2.from_angle(ang) * Vector2(104, 72); g.ball_hits(self, ball, 26, 30)
			if g.solid(ball, 6): stick(g)
			elif phase_t <= 0: rest(1.7)
		"wind_throw":
			vel = Vector2.ZERO; ball = ball.lerp(position - (to - from).normalized() * 34 + Vector2(0, -20), 0.2)
			if phase_t <= 0: state = "throw"; phase_t = 0.5; ball = position; g.play("swing")
		"throw":
			ball += (to - from).normalized() * 640 * dt; g.ball_hits(self, ball, 25, 34)
			if phase_t <= 0 or g.solid(ball, 8): stick(g)
		"stuck":
			vel = Vector2.ZERO
			if phase_t <= 0: state = "walk"; phase_t = 1.0
		"wind_slam":
			vel = Vector2.ZERO
			if phase_t <= 0: g.slam(to, 62, 28, self); rest(1.1)
		"wind_charge":
			vel = Vector2.ZERO
			if phase_t <= 0: state = "charge"; phase_t = 0.75; hit = {}
		"charge":
			vel = (to - from).normalized() * 390; g.ball_hits(self, position, 34, 26)
			if g.solid(position + vel.normalized() * 34, 6): stun = 2.2; g.shake(7); g.play("boom"); g.say(position + Vector2(0, -96), "Stunned", Color("cdf3ff")); rest(0.4)
			elif phase_t <= 0: rest(1.0)
func stick(g) -> void:
	if wise: pulse(g, ball)
	state = "stuck"; phase_t = 3.4; g.shake(8); g.play("boom"); g.puff(ball, 8); g.say(ball + Vector2(0, -26), "Stuck: hit the chain", Color("ffe07a"))
func rest(s: float) -> void: state = "walk"; phase_t = s
func hurt_chain(g, dmg: float) -> void:
	if not chain: return
	chain_hp -= dmg
	if chain_hp <= 0:
		chain = false; ball_spr.modulate = Color(0.7, 0.7, 0.7); stun = 2.5; rest(0.5); speed = 62; g.opened(); g.shake(10); g.play("snap"); g.say(position + Vector2(0, -104), "Chain broken", Color("7ff5e6"))
## where a bot should walk to leave a warning, or zero
func danger(g, p: Vector2) -> Vector2:
	var b := self
	if b.state in ["wind_swing", "swing"] and g.dist(p, b.position) < 150: return (p - b.position).normalized()
	if b.state in ["wind_slam"] and g.dist(p, b.to) < 90: return (p - b.to).normalized() if p != b.to else Vector2.UP
	if b.state in ["wind_throw", "throw", "wind_charge", "charge"]:
		var q := Geometry2D.get_closest_point_to_segment(p, b.from, b.from + (b.to - b.from) * 1.2)
		if g.dist(p, q) < 56: return (p - q).normalized() if p != q else Vector2.UP
	return Vector2.ZERO
const WINDS := {"wind_swing": 0.95, "wind_throw": 0.85, "wind_charge": 0.7, "wind_slam": 0.6}
func draw_ground(g, c: CanvasItem) -> void:
	var b := self; var k := 1 - clampf(phase_t / WINDS.get(state, 1.0), 0, 1) if state in WINDS else 0.0; var red := Color(1, 0.23, 0.12); var pulse := 0.28 + 0.12 * sin(g.run_time * 18)
	match b.state:
		"wind_swing", "swing": g.oval(c, b.position, 130, Color(red, pulse)); g.oval(c, b.position, 130 * k, Color(red, 0.26)); g.oval(c, b.position, 130, Color("ffe3d6"), 2.5 + 2 * k)
		"wind_throw", "wind_charge":
			var d := (b.to - b.from).normalized(); var n := d.orthogonal() * 27; var e: Vector2 = b.from + d * (345 if b.state == "wind_throw" else 325); var q := PackedVector2Array([b.from + n, e + n, e - n, b.from - n]);      # as far as it really gets
			c.draw_colored_polygon(q, Color(red, pulse)); var m: Vector2 = b.from.lerp(e, maxf(k, 0.02)); c.draw_colored_polygon(PackedVector2Array([b.from + n, m + n, m - n, b.from - n]), Color(red, 0.28)); q.append(q[0]); c.draw_polyline(q, Color("ffe3d6"), 2.2 + 2 * k, true)
		"wind_slam": g.oval(c, b.to, 74, Color(red, pulse)); g.oval(c, b.to, 74 * k, Color(red, 0.26)); g.oval(c, b.to, 74, Color("ffe3d6"), 2.5 + 2 * k)
func draw_top(g, c: CanvasItem) -> void:
	if chain:
		var a := position + Vector2(45 * face, -78); var b := ball; var hot := state == "stuck"
		for i in 12:
			var q := a.lerp(b, i / 11.0) + Vector2(0, sin(i / 11.0 * PI) * (10 if not hot else 0)); c.draw_circle(q, 3.6, Color("0b1113")); c.draw_circle(q, 2.4, Color("ffe07a") if hot and int(g.run_time * 8) % 2 else Color("9aa8aa"))
		if hot: c.draw_rect(Rect2(b + Vector2(-26, -44), Vector2(52, 6)), Color("0b1113")); c.draw_rect(Rect2(b + Vector2(-25, -43), Vector2(50 * maxf(0, chain_hp / chain_max), 4)), Color("ffe07a"))
## point auto aim uses; override for weak points
func mark() -> Vector2: return position      # where the arrow at the edge of the screen points
func aim_point(g) -> Vector2: return (hand() + ball) / 2 if chain and state == "stuck" else position + Vector2(0, -34)
## called for each explosion; override for weak points
func on_boom(g, p: Vector2, r: float, dmg: float) -> void:
	if state == "stuck" and chain and g.dist((hand() + ball) / 2, p) < r + 30: hurt_chain(g, dmg)
## a pellet passes by; return true to stop it
func on_pellet(g, b: Dictionary) -> bool:
	if state != "stuck" or not chain or b.p.distance_to(Geometry2D.get_closest_point_to_segment(b.p, hand(), ball)) >= 9: return false
	hurt_chain(g, b.d); return true
## change damage before it lands (armour); trap = came from a trap
func on_hurt(g, dmg: float, trap: bool) -> float: return dmg
func on_die(g) -> void: pass
## moves a rat that follows this boss; true = done for this frame
func lead(_g, _r: Actor, _dt: float) -> bool: return false
## where the gun of cat c should point, if not at aim_point
func aim_for(g, _c: Actor) -> Vector2: return aim_point(g)
## how much of a hit goes through on a rat that belongs to him, and a look at it after it moved
func guard(_r: Actor) -> float: return 1.0
func moved(_r: Actor) -> void: pass
## one line below his health bar
func note() -> String: return ""
