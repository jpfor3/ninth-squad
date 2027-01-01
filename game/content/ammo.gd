class_name Ammo
## How shots look. Only pictures (bake/pack_ammo.py): size, speed and damage of a shot are set in main.gd and content/arsenal.gd.
## Nothing here rolls dice or remembers anything, so devices that play together stay the same.
const LOOK := {"shotgun": "am_shot", "last_word": "am_shot", "launcher": "am_rocket", "eleven_days": "am_rocket_eleven", "pistols": "am_round", "number_nine": "am_nine", "smg": "am_smg", "night_shift": "am_night", "nailer": "am_nail"}
const TAIL := {"am_shot": 9.0, "am_slug": 12.0, "am_round": 15.0, "am_nine": 15.0, "am_nine_big": 20.0, "am_smg": 14.0, "am_night": 16.0, "am_nail": 18.0, "am_scrap": 11.0, "am_needle": 26.0}      # length of the light behind it
const RED := Color("ff5a3c")
static func look(b: Dictionary) -> String:
	var by = b.by if is_instance_valid(b.by) else null
	if b.k == "rat": return "am_needle" if by and by.kind == "sniper" else "am_scrap"
	var sig: String = b.get("sig", "")
	if sig in ["throw", "nine"]: return "am_slug" if sig == "throw" else "am_nine_big"
	if b.has("pin"): return "am_nail"
	if b.k == "rocket": return "am_rocket_eleven" if sig == "split" or by and by.gun == "eleven_days" else "am_rocket"
	var n: String = LOOK.get(by.gun, "am_shot") if by else "am_shot"
	return n if TAIL.has(n) else "am_shot"      # the cat has changed its gun since
## one picture, turned to where it flies; to the left it is mirrored, so the light stays on top
static func put(c: CanvasItem, n: String, p: Vector2, dir: Vector2, k := 1.0, col := Color.WHITE) -> void:
	c.draw_set_transform(p, dir.angle(), Vector2(1, -1 if dir.x < 0 else 1)); Art.blit(c, n, Vector2.ZERO, k, col); c.draw_set_transform(Vector2.ZERO)
static func draw_top(g, c: CanvasItem) -> void:
	if g.bullets.is_empty(): return
	# first the light and the smoke behind all of them, then the shots: three draw steps, however many there are
	for b in g.bullets:
		if b.k == "rocket": continue
		var dir: Vector2 = b.v.normalized(); var n := look(b)
		var col: Color = RED if b.k == "rat" else Arsenal.TINT.get(Arsenal.core(b.by), Color("ffe7a0")); var t: float = minf(TAIL[n], b.p.distance_to(b.o))
		tail(c, b.p, dir, t, col)
	Ink.run(c)
	for b in g.bullets:
		if b.k == "rat": Ink.disc(b.p, 7, Color(RED, 0.28))      # danger stays easy to see
		elif b.k == "rocket": var dir: Vector2 = b.v.normalized(); smoke(b.p - dir * 20, dir, b.p.distance_to(b.o) - 38)
	Ink.stop()
	for b in g.bullets:
		var dir: Vector2 = b.v.normalized(); if b.k == "rocket": fire(g, c, b.p - dir * 26, dir, 1.0)
		put(c, look(b), b.p, dir)
## a streak of light that runs out to a point
static func tail(c: CanvasItem, p: Vector2, dir: Vector2, t: float, col: Color) -> void:
	if t < 2: return
	var o := dir.orthogonal() * 2.2; c.draw_primitive(PackedVector2Array([p + o, p - o, p - dir * (t + 5)]), PackedColorArray([Color(col, 0.8), Color(col, 0.8), Color(col, 0.0)]), [])
static func fire(g, c: CanvasItem, p: Vector2, dir: Vector2, k: float) -> void:
	put(c, "am_flame_%d" % (int(g.run_time * 22) % 2), p, dir, k)
## puffs that stay where the rocket was, found again from the way it has flown
static func smoke(p: Vector2, dir: Vector2, way: float) -> void:
	if way <= 0: return
	var at := fmod(way, 12.0)
	while at < minf(way, 84.0):
		var u := at / 84.0; var side := sin((way - at) * 0.9) * 3.0 * u; Ink.disc(p - dir * at + dir.orthogonal() * side + Vector2(0, -7 * u), 2.6 + 5.5 * u, Color(0.86, 0.84, 0.8, 0.42 * (1 - u))); at += 12.0
## the three little rockets of Eleven Days
static func small(g, c: CanvasItem, p: Vector2, dir: Vector2) -> void: fire(g, c, p - dir * 14, dir, 0.6); put(c, "am_rocket_small", p, dir)
