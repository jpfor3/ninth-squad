class_name Elements
## Statuses, reactions and spells. apply() and on_hurt() never deal damage: they put work into jobs, step() does it. So nothing recurses.
const COL := {"fire": Color("ff7a2a"), "frost": Color("8fdcff"), "storm": Color("ffd94a"), "venom": Color("a4e04a"), "gravity": Color("b58cff"), "light": Color("fff0b8")}
const LAST := {"fire": 3.0, "frost": 1.6, "storm": 3.5, "venom": 5.0, "gravity": 2.5, "light": 6.0}
const SPELL := {"fire": ["Jar", 78.0], "frost": ["Ring", 105.0], "storm": ["Jar", 78.0], "venom": ["Jar", 82.0], "gravity": ["Jar", 88.0], "light": ["Ring", 115.0]}
## pair (in the order of LAST): name, seconds before the squad can cause it again
const REACT := {
	"fire+frost": ["Steam Burst", 0.5], "fire+storm": ["Overload", 0.25], "fire+venom": ["Gas Fire", 0.15], "fire+gravity": ["Firestorm", 4.0], "fire+light": ["Flare", 3.0],
	"frost+storm": ["Superconduct", 0.1], "frost+venom": ["Black Frost", 0.1], "frost+gravity": ["Comet", 0.2], "frost+light": ["Prism", 0.3],
	"storm+venom": ["Nerve Shock", 0.1], "storm+gravity": ["Ball Lightning", 4.0], "storm+light": ["Beacon", 1.5],
	"venom+gravity": ["Plague Well", 3.0], "venom+light": ["Purge", 2.0], "gravity+light": ["Singularity", 12.0]}
const CD := 8.0
static var st := {}                       # rat id -> its state
static var jobs: Array[Dictionary] = []   # work for the next step
static var zones: Array[Dictionary] = []  # things on the street that last
static var arcs: Array[Dictionary] = []   # lightning, beams, rings: pictures only
static var gates := {}                    # reaction pair -> seconds
static var spell := {}                    # cat id -> seconds until the next spell
static var said := 0.0
static var in_wave := 0
static func reset(g) -> void:
	st.clear(); jobs.clear(); zones.clear(); arcs.clear(); gates.clear(); spell.clear(); said = 0
	for n in ["el_fire", "el_frost", "el_storm", "el_venom", "el_gravity", "el_light", "react", "throw"]:
		if not g.sounds.has(n) and ResourceLoader.exists("res://sfx/%s.wav" % n): g.sounds[n] = load("res://sfx/%s.wav" % n)
static func snd(g, n: String, db := -5.0) -> void: if g.sounds.has(n): g.play(n, db, 0.09)
static func who(a) -> Actor: return a if is_instance_valid(a) else null
static func pw(g) -> float: return 1.0 + 0.2 * g.up.get("gun", 0)
static func long(g) -> float: return Habits.at(g, "Aftertaste") if "Aftertaste" in g.owned else 1.0
static func todo(j: Dictionary) -> void: if jobs.size() < 60: jobs.append(j)
static func arc(a: Vector2, b: Vector2, c: Color, k := "zig") -> void: if arcs.size() < 40: arcs.append({"a": a, "b": b, "c": c, "t": 0.2, "k": k})
static func mid(r: Actor) -> Vector2: return r.position + Vector2(0, -34 if r is Boss else -13)
static func info(r: Actor) -> Dictionary:
	var i := r.get_instance_id()
	if not st.has(i): st[i] = {"r": r, "b": {}, "s": {}, "n": 0.0, "by": null, "cd": 0.0, "tick": randf() * 0.5, "thaw": 0.0, "blind": 0.0, "bare": 0.0, "black": 0.0, "prism": 0.0, "nerve": 0.0, "gap": 0.0, "hp": r.hp}
	return st[i]
static func has(r: Actor, el: String) -> bool: return st.has(r.get_instance_id()) and st[r.get_instance_id()].s.has(el)
static func near(g, p: Vector2, d: float, n: int, skip: Actor = null) -> Array:   # the n closest rats
	var o: Array = []
	for a in g.rats:
		if a == skip or a.dead: continue
		var q: float = g.dist(a.position, p) - (a.radius if a is Boss else 0.0)
		if q < d: o.append([q, a])
	o.sort_custom(func(x, y): return x[0] < y[0]); return o.slice(0, n).map(func(x): return x[1])
# ---------------------------------------------------------------- build-up
static func apply(g, r: Actor, el: String, src: Actor, k: float) -> void:
	if r == null or r.dead or not LAST.has(el): return
	Street.wet(r.position, 0, el, src)
	var e := info(r); var big := r is Boss; e.by = src
	if src and src.charged and el == src.core: src.charged = false; k = maxf(k, 1.0); e.cd = 0.0      # Riftwalker, four pieces
	if el == "fire": r.burn = maxf(r.burn, 1.8); r.burn_by = src
	elif el == "frost" and not big: r.slow = maxf(r.slow, 1.6)
	elif el == "venom": e.n = minf(10, e.n + maxf(1.0, k * 4)); e.s.venom = LAST.venom
	if el == "frost" and e.thaw > 0: return
	var need := Habits.at(g, "Short Recipe") if "Short Recipe" in g.owned else 1.0
	e.b[el] = e.b.get(el, 0.0) + k * (0.45 if big else 0.6 if r.elite else 1.0)
	if e.b[el] < need - 0.001: return
	e.b[el] = 0.0; var fresh: bool = not e.s.has(el); e.s[el] = LAST[el]
	if e.cd <= 0 and react(g, r, e, el, src): return
	match el:
		"fire": r.burn = LAST.fire
		"frost":
			if not big: r.stun = maxf(r.stun, 0.8 if r.elite else 1.6)
			if fresh: snd(g, "el_frost", -12)
		"storm":
			todo({"k": "chain", "p": mid(r), "r": r, "by": src, "n": 2, "d": 16.0 * pw(g)})
			if not big: r.stun = maxf(r.stun, 0.25)
		"gravity": well(r.position, 85, 0.9, src)
static func well(p: Vector2, r: float, t: float, src: Actor, then := 0.0) -> void:
	var n := 0
	for z in zones: if z.k == "well": n += 1
	if n < 4 or then > 0: zones.append({"k": "well", "p": p, "r": r, "t": t, "l": t, "by": src, "then": then, "tick": 0.0})
static func react(g, r: Actor, e: Dictionary, el: String, src: Actor) -> bool:
	for o in LAST:
		if o == el or not (e.s.has(o) or (o == "fire" and r.burn > 0)): continue
		var ks := LAST.keys(); var key: String = o + "+" + el if ks.find(o) < ks.find(el) else el + "+" + o
		if gates.get(key, 0.0) > 0: continue
		gates[key] = REACT[key][1]; e.cd = 1.0 if src and "rift" in src.st.get("four", []) else 2.5
		var n: float = e.n; e.s.erase(o); e.s.erase(el)
		if "fire" in key: r.burn = 0
		if "venom" in key: e.n = 0
		todo({"k": key, "p": r.position, "r": r, "by": src, "n": n})
		if said <= 0: said = 0.3; g.say(r.position + Vector2(0, -108 if r is Boss else -50), REACT[key][0], COL[el], 17)
		return true
	return false
static func on_hurt(g, r: Actor, dmg: float, src: Actor) -> float:
	var e = st.get(r.get_instance_id())
	if e == null: return dmg
	if e.s.has("light"): dmg *= 1.15
	if e.bare > 0: dmg *= 1.25
	if e.prism > 0 and e.gap <= 0: e.gap = 0.15; todo({"k": "beams", "p": mid(r), "r": r, "by": src, "d": minf(dmg * 0.5, 45)})
	if e.s.has("frost") and dmg >= 40:
		e.s.erase("frost"); e.thaw = 1.5; r.stun = minf(r.stun, 0.2); dmg += 50.0 * pw(g)
		todo({"k": "shards", "p": mid(r), "by": src})
		if e.black > 0: e.black = 0; todo({"k": "plague", "p": r.position, "by": src, "n": 5.0})
	return dmg
static func on_death(g, r: Actor, src: Actor) -> void:
	var e = st.get(r.get_instance_id())
	if e == null: return
	if e.black > 0: todo({"k": "plague", "p": r.position, "by": src, "n": 5.0})
	st.erase(r.get_instance_id())
# ---------------------------------------------------------------- the spell
## seconds until this cat may cast again; cast() starts it, step() counts it down
static func cool(c: Actor) -> float: return spell.get(c.get_instance_id(), 0.0)
static func cast(g, c: Actor, el: String) -> void:
	if c.down or not SPELL.has(el): return
	spell[c.get_instance_id()] = CD
	var core: String = c.core if "Loose Current" in g.owned and c.core != el else ""
	var q: Array = SPELL[el]; var to: Vector2 = c.position; var fly := 0.12
	if q[0] == "Jar":
		var l: Vector2 = g.lock(c); var near_one: Actor = g.near_rat(c.position, 260)
		if near_one: to = near_one.position
		elif l != Vector2.ZERO: to = l + Vector2(0, 14)
		else: to = c.position + c.aim * 130
		to = c.position + (to - c.position).limit_length(260); fly = 0.38; snd(g, "throw", -6)
	if zones.size() < 24: zones.append({"k": "jar" if q[0] == "Jar" else "ring", "p": to, "from": c.position, "r": q[1], "t": fly, "l": fly, "el": el, "by": c, "core": core, "tick": 0.0})
static func land(g, z: Dictionary) -> void:
	var src := who(z.by); var d: float = 90.0 * (g.power(src) if src else 1.0)
	arcs.append({"a": z.p, "b": z.p, "c": COL[z.el], "t": 0.35, "k": "wave", "r": z.r}); snd(g, "el_" + z.el, 0); g.shake(4); Street.wet(z.p, z.r, z.el, src)
	g.puff(z.p, 6, "flame" if z.el == "fire" else "smoke", 90)
	if z.el == "fire" and g.pools.size() < 24: g.pools.append({"p": z.p, "r": z.r * 0.6, "t": 2.5, "src": src})
	for a in g.rats.duplicate():
		if a.dead or g.dist(a.position, z.p) > z.r + a.radius: continue
		if z.el != "frost": apply(g, a, z.el, src, 1.0)     # frost comes after the hit, or the spell would shatter its own ice
		g.hurt_rat(a, d, src, (a.position - z.p).normalized(), 0.0 if z.el == "gravity" else 90.0)
		if not is_instance_valid(a) or a.dead: continue
		if z.el == "frost": apply(g, a, z.el, src, 1.0)
		if z.core: apply(g, a, z.core, src, 1.0)
# ---------------------------------------------------------------- work
static func hit(g, a, d: float, src: Actor, dir := Vector2.ZERO, knock := 0.0) -> void:
	if is_instance_valid(a) and not a.dead: g.hurt_rat(a, d, src, dir, knock)
static func toss(a: Actor, v: Vector2) -> void: if not a is Boss: a.push += v * (0.4 if a.elite else 1.0)
static func run(g, j: Dictionary) -> void:
	var src := who(j.by); var p: Vector2 = j.p; var r: Actor = who(j.get("r")); var k := pw(g); var up := Vector2(0, -13)
	if r and r.dead: r = null
	if "+" in j.k: snd(g, "react", -4)
	match j.k:
		"chain":
			var from: Vector2 = j.p; var last: Actor = r; var seen := [r]
			for i in j.n:
				var c := near(g, from, 115, 6).filter(func(a): return a not in seen)
				if c.is_empty(): break
				last = c[0]; seen.append(last); arc(from, mid(last), COL.storm); from = mid(last)
				if not last is Boss: last.stun = maxf(last.stun, 0.2)
				info(last).s["storm"] = LAST.storm; hit(g, last, j.d, src)
			if seen.size() > 1: snd(g, "el_storm", -14)
		"beams":
			for a in near(g, p, 170, 3, r): arc(p, mid(a), COL.light, "beam"); hit(g, a, j.d, src)
		"shards":
			for i in 5: arc(p, p + Vector2.from_angle(i * 1.26 + randf()) * 24, COL.frost, "beam")
			snd(g, "el_frost", -8)
		"plague":
			arcs.append({"a": p, "b": p, "c": COL.venom, "t": 0.35, "k": "wave", "r": 95.0})
			for a in near(g, p, 95, 8): var e := info(a); e.n = minf(10, e.n + j.n); e.s.venom = LAST.venom; e.by = src
		"fire+frost":
			zones.append({"k": "steam", "p": p, "r": 85.0, "t": 2.6 * long(g), "l": 2.6, "by": src, "tick": 0.0})
			for a in near(g, p, 85, 14): hit(g, a, 18 * k, src)
		"fire+storm":
			g.boom(p, 68, 48 * k, src)
			for a in near(g, p, 80, 14): toss(a, (a.position - p).normalized() * 260)
		"fire+venom":
			g.puff(p + up, 5, "flame", 70); hit(g, r, (20 + j.n * 14) * k, src)
			for a in near(g, p, 55, 5, r): a.burn = 2.0; a.burn_by = src
		"fire+gravity": zones.append({"k": "storm", "p": p, "r": 46.0, "t": 5.0 * long(g), "l": 5.0, "by": src, "tick": 0.0})
		"fire+light":
			for a in g.rats:
				var eye: Vector2 = p if Team.on else g.cam.position; if absf(a.position.x - eye.x) < 430 and absf(a.position.y - eye.y) < 210: var e := info(a); e.s.light = maxf(e.s.get("light", 0.0), 3.0)
			arcs.append({"a": p, "b": p, "c": COL.light, "t": 0.35, "k": "wave", "r": 240.0})
		"frost+storm": if r: info(r).bare = 6.0; r.stun = maxf(r.stun, 0.0 if r is Boss else 0.6)
		"frost+venom":
			if r: var e := info(r); e.black = 6.0; e.n = maxf(j.n, 3); e.s.venom = LAST.venom; e.s.frost = LAST.frost; if not r is Boss: r.stun = maxf(r.stun, 1.6)
		"frost+gravity":
			if r and r is Boss: hit(g, r, 70 * k, src)
			elif r:
				var dir := (r.position - src.position).normalized() if src else Vector2.RIGHT; var o := near(g, p, 190, 6, r).filter(func(a): return (a.position - p).normalized().dot(dir) > 0.4)
				if o: dir = (o[0].position - p).normalized()
				r.stun = maxf(r.stun, 0.8); r.push = dir * 1100; zones.append({"k": "comet", "p": p, "r": 26.0, "t": 0.45, "l": 0.45, "by": src, "rat": r, "seen": {r: 1}, "tick": 0.0})
		"frost+light":
			if r: info(r).prism = 4.0
			for a in near(g, p, 170, 3, r): arc(p + up, mid(a), COL.light, "beam"); hit(g, a, 35 * k, src)
		"storm+venom":
			if r and r is Boss: hit(g, r, 60 * k, src)
			for a in near(g, p, 80, 5): if not a is Boss: info(a).nerve = 4.0
		"storm+gravity":
			var c: Actor = g.near_rat(p, 400); zones.append({"k": "orb", "p": p, "r": 95.0, "t": 6.0 * long(g), "l": 6.0, "by": src, "tick": 0.0, "v": (c.position - p).normalized() * 34 if c and c.position != p else Vector2(34, 0)})
		"storm+light":
			for a in near(g, p, 600, 14):
				if a == r or has(a, "light"): arc(a.position + Vector2(randf_range(-30, 30), -230), a.position, COL.storm); hit(g, a, 60 * k, src)
			g.shake(6); snd(g, "el_storm", 0)
		"venom+gravity":
			var all := near(g, p, 120, 12); var n: float = j.n
			for a in all: n = maxf(n, info(a).n + 2)
			for a in all: var e := info(a); e.n = minf(10, n); e.s.venom = LAST.venom; e.by = src
			well(p, 120, 1.8 * long(g), src)
			zones[-1].plague = true
		"venom+light":
			var n: float = j.n
			for a in near(g, p, 130, 12): var e := info(a); if e.n > 0: n += e.n; hit(g, a, e.n * 6 * k, src); e.n = 0; e.s.erase("venom")
			hit(g, r, j.n * 6 * k, src)
			for c in g.cats: if not c.down: var v := minf(18, 3 + n * 0.8); c.hp = minf(c.max_hp, c.hp + v); g.say(c.position + Vector2(0, -56), "+%d" % v, COL.venom, 14)
		"gravity+light": well(p, 150, 1.3, src, 110.0 * k)
static func step(g, dt: float) -> void:
	said -= dt
	if g.wave != in_wave: in_wave = g.wave; zones.clear(); jobs.clear(); arcs.clear(); st.clear()
	for q in gates: gates[q] -= dt
	for q in spell: spell[q] = maxf(0, spell[q] - dt)
	var now := jobs; jobs = []
	var heavy := 0
	for j in now:
		if "+" in j.k: heavy += 1
		if heavy > 4 and "+" in j.k: todo(j)
		else: run(g, j)
		if g.state != "play": return
	tick_zones(g, dt)
	for a in arcs: a.t -= dt
	arcs = arcs.filter(func(a): return a.t > 0)
	if g.boss and g.boss.burn > 0:        # main.gd burns normal rats, the boss burns here
		var b: Boss = g.boss; var was := int(b.burn * 3); b.burn = maxf(0, b.burn - dt)
		if was != int(b.burn * 3): hit(g, b, 7 * pw(g), who(b.burn_by))
	for i in st.keys():
		if not st.has(i): continue
		var e: Dictionary = st[i]
		if not is_instance_valid(e.r) or e.r.dead: st.erase(i); continue
		tick(g, e.r, e, dt)
static func tick(g, r: Actor, e: Dictionary, dt: float) -> void:
	for q in ["cd", "thaw", "blind", "bare", "black", "prism", "nerve", "gap"]: if e[q] > 0: e[q] -= dt
	for q in e.b: e.b[q] = maxf(0, e.b[q] - dt * 0.12)
	for q in e.s.keys():
		e.s[q] -= dt
		if e.s[q] <= 0:
			e.s.erase(q)
			if q == "venom": e.n = 0.0
			if q == "frost": e.thaw = 1.5
	var big := r is Boss; var src := who(e.by)
	if big and e.s.has("frost") and r.state == "walk": r.position -= r.vel * 0.35 * dt
	if e.n > 0 and r.hp > e.hp: r.hp = e.hp      # poison stops healing
	e.hp = r.hp
	if not big and (e.blind > 0 or e.nerve > 0): r.t = maxf(r.t, 0.3); if r.state in ["aim", "burst", "bite"]: r.state = ""
	if e.bare > 0 and r.kind == "shield": r.aim = r.aim.normalized() * 0.15     # a shield that stops nothing
	e.tick -= dt
	if e.tick > 0: return
	e.tick = 0.5
	if e.s.has("fire"):
		for a in near(g, r.position, 38, 3, r): if a.burn <= 0: a.burn = 1.5; a.burn_by = src; break
	if e.nerve > 0:
		var o := near(g, r.position, 110, 1, r)
		if o: toss(r, (o[0].position - r.position).normalized() * 150); if g.dist(o[0].position, r.position) < 42: hit(g, o[0], 16 * pw(g), src); arc(mid(r), mid(o[0]), COL.venom)
	if e.n >= 1: hit(g, r, e.n * (1.5 if not big else 2.2) * pw(g), src)
static func tick_zones(g, dt: float) -> void:
	for z in zones.duplicate():
		if g.state != "play": return
		z.t -= dt; z.tick -= dt; var src := who(z.by); var beat: bool = z.tick <= 0
		match z.k:
			"jar", "ring": if z.t <= 0: land(g, z)
			"well":
				for a in g.rats:
					if a is Boss: continue
					var d: float = g.dist(a.position, z.p)
					if d < z.r and d > 10: a.push += (z.p - a.position).normalized() * (1500.0 if z.then > 0 else 900.0) * (0.5 if a.elite else 1.0) * dt
				if z.t <= 0 and z.then > 0: g.boom(z.p, 80, z.then, src); snd(g, "el_gravity", 0)
			"steam":
				if beat: z.tick = 0.3; for a in g.rats: if not a is Boss and g.dist(a.position, z.p) < z.r: info(a).blind = 1.5
			"storm":
				var a: Actor = g.near_rat(z.p, 260)
				if a: z.p += (a.position - z.p).limit_length(1) * 75 * dt
				if beat:
					z.tick = 0.3
					for q in near(g, z.p, z.r, 10): q.burn = maxf(q.burn, 1.2); q.burn_by = src; hit(g, q, 13 * pw(g), src)
			"orb":
				z.p += z.v * dt
				if beat:
					z.tick = 0.4; snd(g, "el_storm", -14)
					for q in near(g, z.p, z.r, 4): arc(z.p + Vector2(0, -16), mid(q), COL.storm); if not q is Boss: q.stun = maxf(q.stun, 0.15); hit(g, q, 13 * pw(g), src)
			"comet":
				if not is_instance_valid(z.rat) or z.rat.dead: z.t = 0; continue
				z.p = z.rat.position
				for q in near(g, z.p, z.r, 6): if not z.seen.has(q.get_instance_id()) and q != z.rat: z.seen[q.get_instance_id()] = 1; hit(g, q, 45 * pw(g), src, (q.position - z.p).normalized(), 220)
				if z.t <= 0: hit(g, z.rat, 60 * pw(g), src)
	zones = zones.filter(func(z): return z.t > 0)
# ---------------------------------------------------------------- pictures
static func draw_ground(g, c: CanvasItem) -> void:
	var t: float = g.run_time
	for z in zones:
		var a := minf(1, z.t * 3)
		match z.k:
			"jar": g.oval(c, z.p, z.r, Color(COL[z.el], 0.1)); g.oval(c, z.p, z.r, Color(COL[z.el], 0.7), 1.6)
			"ring": g.oval(c, z.p, z.r * (1 - z.t / z.l), Color(COL[z.el], 0.8), 3)
			"well":
				var col: Color = COL.venom if z.has("plague") else COL.gravity
				g.oval(c, z.p, z.r, Color(col, 0.08 * a))
				for i in 3: g.oval(c, z.p, z.r * (1 - fmod(t * 1.3 + i / 3.0, 1.0)), Color(col, 0.4 * a), 1.6, t * 3 + i, t * 3 + i + 3)
				g.oval(c, z.p, 9, Color(0.05, 0.02, 0.1, 0.85 * a))
			"storm": g.oval(c, z.p, z.r, Color(1, 0.4, 0.1, 0.28 * a)); g.oval(c, z.p, z.r, Color(1, 0.7, 0.3, 0.6 * a), 2, t * 9, t * 9 + 4.5)
			"orb": g.oval(c, z.p, z.r, Color(COL.storm, 0.07 * a)); g.oval(c, z.p, 14, Color(COL.storm, 0.35 * a))
	for a in arcs: if a.k == "wave": var q: float = 1 - a.t / 0.35; g.oval(c, a.a, a.r * sqrt(q), Color(a.c, 0.3 * (1 - q))); g.oval(c, a.a, a.r * sqrt(q), Color(a.c, 1 - q), 4 * (1 - q) + 1)
	for e in st.values():
		if not is_instance_valid(e.r): continue
		var r: Actor = e.r; var w := r.radius + 5
		if e.s.has("frost"): g.oval(c, r.position, w + 3, Color(0.75, 0.93, 1, 0.55)); g.oval(c, r.position, w + 3, Color("eaf9ff"), 1.4)
		elif e.n > 0: g.oval(c, r.position, w, Color(0.4, 0.62, 0.15, 0.25 + 0.03 * e.n))
		if e.s.has("light"): g.oval(c, r.position, w + 5, Color(COL.light, 0.9), 1.5, t * 2, t * 2 + 4.6)
		if e.s.has("gravity"): g.oval(c, r.position, w + 2, Color(COL.gravity, 0.8), 1.6, -t * 5, -t * 5 + 3.6)
static func zig(c: CanvasItem, a: Vector2, b: Vector2, col: Color, w: float) -> void:
	var q := PackedVector2Array([a]); var n := (b - a).normalized().orthogonal()
	for i in range(1, 6): q.append(a.lerp(b, i / 6.0) + n * randf_range(-8, 8))
	q.append(b); c.draw_polyline(q, Color(col, col.a * 0.4), w * 2.6); c.draw_polyline(q, Color(1, 1, 0.92, col.a), w)
static func shape(c: CanvasItem, q: PackedVector2Array, col: Color) -> void:
	c.draw_colored_polygon(q, col); q.append(q[0]); c.draw_polyline(q, Color("0b1113"), 1.2, true)
static func draw_top(g, c: CanvasItem) -> void:
	var t: float = g.run_time
	for e in st.values():
		if not is_instance_valid(e.r) or e.r.dead: continue
		var r: Actor = e.r; var p := r.position; var big := r is Boss; var h := 88.0 if big else 40.0; var m := mid(r); var s := 2.0 if big else 1.0
		if e.s.has("frost"):
			for i in 3:
				var x := (i - 1) * 8.0 * s; var y := (15.0 if i == 1 else 10.0) * s
				shape(c, PackedVector2Array([p + Vector2(x - 4 * s, 3), p + Vector2(x - 2 * s, -y), p + Vector2(x + 1.5 * s, -y - 5 * s), p + Vector2(x + 4 * s, 3)]), Color(0.72, 0.91, 1, 0.78))
		if e.s.has("storm") and int(t * 14 + p.x) % 3 == 0: zig(c, m + Vector2(-9, -8) * s, m + Vector2(9, 8) * s, COL.storm, 1.2)
		if e.n > 0:
			for i in 1 + int(e.n / 4): var q := fmod(t * 0.9 + i * 0.37 + p.x * 0.01, 1.0); c.draw_circle(p + Vector2(sin(i * 2.6 + 1) * 8 * s, -6 - q * 24 * s), (2.6 - q * 1.6) * s, Color(COL.venom, 1 - q))
			g.hud.label(c, p + Vector2(13 * s, -h + 14), str(int(e.n)), 10, COL.venom, 1, true)
		if e.s.has("light"): var y := -h - 5 + sin(t * 5) * 1.5; shape(c, PackedVector2Array([p + Vector2(-5, y - 6), p + Vector2(5, y - 6), p + Vector2(0, y + 2)]), COL.light)
		if e.blind > 0 or e.nerve > 0:
			var col: Color = Color("d5dde0") if e.blind > 0 else COL.venom
			for i in 3: c.draw_circle(p + Vector2(cos(t * 6 + i * 2.1) * 9 * s, -h + 6 + sin(t * 6 + i * 2.1) * 3), 1.7, col)
		if e.bare > 0: zig(c, m + Vector2(-8, 9) * s, m + Vector2(-8, -9) * s, COL.frost, 1.0)
		if e.prism > 0: c.draw_arc(m, 15 * s, t * 4, t * 4 + 4, 14, COL.light, 1.6, true)
		if big and r.burn > 0: for i in 3: Art.blit(c, "flame", p + Vector2(-16 + i * 16, -14 - (i % 2) * 22), 0.75 + 0.12 * sin(t * 12 + i))
	for z in zones:
		var a := minf(1, z.t * 3)
		match z.k:
			"jar":
				var q: float = 1 - z.t / z.l; var p: Vector2 = z.from.lerp(z.p, q) + Vector2(0, -20 - sin(q * PI) * 60)
				c.draw_circle(p, 8, Color("0b1113")); c.draw_circle(p, 6.5, COL[z.el]); c.draw_circle(p + Vector2(-2, -2), 2, Color(1, 1, 1, 0.7)); c.draw_rect(Rect2(p + Vector2(-4, -12), Vector2(8, 5)), Color("5b4a3a"))
			"steam": for i in 7: c.draw_circle(z.p + Vector2(cos(i * 2.4) * z.r * 0.6, sin(i * 2.4) * z.r * 0.4 - 14 - sin(t * 1.6 + i) * 5), 32 + 4 * sin(t * 2 + i), Color(0.86, 0.9, 0.92, 0.2 * a))
			"storm": for i in 9: Art.blit(c, "flame", z.p + Vector2(cos(t * 11 + i * 2.1) * (8 + i * 3.2), -i * 9.0), (0.6 + i * 0.06) * a)
			"orb":
				var p: Vector2 = z.p + Vector2(0, -16 + sin(t * 4) * 3); c.draw_circle(p, 15, Color(COL.storm, 0.28 * a)); c.draw_circle(p, 9, Color(COL.storm, a)); c.draw_circle(p, 5.5, Color(1, 1, 0.94, a))
				for i in 2: zig(c, p, p + Vector2.from_angle(t * 7 + i * PI) * 19, Color(COL.storm, a), 1.0)
			"comet": c.draw_circle(z.p + Vector2(0, -13), 15, Color(COL.frost, 0.45))
	for a in arcs:
		if a.k == "zig": zig(c, a.a, a.b, Color(a.c, minf(1, a.t * 8)), 1.7)
		elif a.k == "beam": c.draw_line(a.a, a.b, Color(a.c, a.t * 2), 5); c.draw_line(a.a, a.b, Color(1, 1, 1, minf(1, a.t * 7)), 1.5, true)
