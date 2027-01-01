class_name Arsenal
const PELLET := 12.2      # one of the eight pellets of a shotgun
const GUNS := {"shotgun": {"name": "Shotgun", "dps": 125.0, "mag": 8, "reload": 1.25, "reach": 175.0, "keep": 78.0, "icon": "gun_shotgun", "text": "Close range, heavy push.", "art": "rook_gun"},
	"launcher": {"name": "Rocket launcher", "dps": 71.0, "mag": 4, "reload": 1.7, "reach": 340.0, "keep": 125.0, "icon": "gun_launcher", "text": "Area damage, ignores shields.", "art": "boulder_gun"},
	"pistols": {"name": "Twin pistols", "dps": 141.0, "mag": 16, "reload": 0.9, "reach": 230.0, "keep": 95.0, "icon": "gun_pistols", "text": "Fast, and one shot in four hits twice as hard.", "art": "hand_pistols"},
	"smg": {"name": "Submachine gun", "dps": 134.0, "mag": 36, "reload": 1.3, "reach": 205.0, "keep": 90.0, "icon": "gun_smg", "text": "A long stream of bullets.", "art": "hand_smg"},
	"nailer": {"name": "Nailer", "dps": 116.0, "mag": 14, "reload": 1.2, "reach": 235.0, "keep": 95.0, "icon": "gun_nailer", "text": "Nails pin rats to the street.", "art": "hand_nailer"},
	"sprayer": {"name": "Sprayer", "dps": 81.0, "mag": 45, "reload": 1.4, "reach": 115.0, "keep": 62.0, "icon": "gun_sprayer", "text": "Short acid cone that keeps burning.", "art": "hand_sprayer"},
	"railgun": {"name": "Railgun", "dps": 60.0, "mag": 5, "reload": 1.5, "reach": 380.0, "keep": 135.0, "icon": "gun_railgun", "text": "One beam through everything in its line.", "art": "hand_railgun"},
	"harpoon": {"name": "Harpoon", "dps": 108.0, "mag": 3, "reload": 1.4, "reach": 250.0, "keep": 100.0, "icon": "gun_harpoon", "text": "Pulls small rats to you, big ones pull you.", "art": "hand_harpoon"},
	"siren": {"name": "Siren", "dps": 63.0, "mag": 9, "reload": 1.3, "reach": 150.0, "keep": 80.0, "icon": "gun_siren", "text": "Hits all in front, stops bullets and shields.", "art": "hand_siren"},
	"flare": {"name": "Flare gun", "dps": 88.0, "mag": 5, "reload": 1.3, "reach": 270.0, "keep": 110.0, "icon": "gun_flare", "text": "Lit rats take 30% more from everybody.", "art": "hand_flare"},
	"saws": {"name": "Saw thrower", "dps": 97.0, "mag": 6, "reload": 1.4, "reach": 235.0, "keep": 98.0, "icon": "gun_saws", "text": "Blades jump from rat to rat.", "art": "hand_saws"},
	"last_word": {"name": "Last Word", "dps": 141.0, "mag": 8, "reload": 1.25, "reach": 175.0, "keep": 78.0, "icon": "gun_last_word", "text": "The last shell hits twice as wide.", "art": "hand_last_word", "own": "rook", "base": "shotgun"},
	"eleven_days": {"name": "Eleven Days", "dps": 78.0, "mag": 4, "reload": 1.7, "reach": 340.0, "keep": 125.0, "icon": "gun_eleven_days", "text": "Every third rocket splits into three.", "art": "hand_eleven_days", "own": "boulder", "base": "launcher"},
	"slow_sunday": {"name": "Slow Sunday", "dps": 108.0, "mag": 3, "reload": 1.4, "reach": 250.0, "keep": 100.0, "icon": "gun_slow_sunday", "text": "Rats fall asleep and take more damage.", "art": "hand_slow_sunday", "own": "sonjimon", "base": "harpoon"},
	"night_shift": {"name": "Night Shift", "dps": 150.0, "mag": 36, "reload": 1.3, "reach": 205.0, "keep": 90.0, "icon": "gun_night_shift", "text": "Fires faster the longer you hold.", "art": "hand_night_shift", "own": "ash", "base": "smg"},
	"house_call": {"name": "House Call", "dps": 81.0, "mag": 45, "reload": 1.4, "reach": 115.0, "keep": 62.0, "icon": "gun_house_call", "text": "Hits heal whoever is hurt more.", "art": "hand_house_call", "own": "sable", "base": "sprayer"},
	"number_nine": {"name": "Number Nine", "dps": 156.0, "mag": 16, "reload": 0.9, "reach": 230.0, "keep": 95.0, "icon": "gun_number_nine", "text": "Every ninth shot explodes.", "art": "hand_number_nine", "own": "flint", "base": "pistols"},
	"cold_case": {"name": "Cold Case", "dps": 66.0, "mag": 5, "reload": 1.5, "reach": 380.0, "keep": 135.0, "icon": "gun_cold_case", "text": "A kill gives the round back.", "art": "hand_cold_case", "own": "vesper", "base": "railgun"}}
## what a gun is underneath: "last_word" is a "shotgun"
static func base(k: String) -> String: return GUNS[k].get("base", k)
## these hit several rats at once
static func wide(k: String) -> bool: return base(k) in ["launcher", "sprayer", "railgun", "siren"]
## the gun a cat may really hold: an own gun only for its owner, once earned, and never in the Night Order
static func fit(h: String, k: String) -> String:
	if GUNS.has(k) and (not GUNS[k].has("own") or (GUNS[k].own == h and h in Save.d.own and not Watch.lent)): return k
	return Save.HEROES[h].gun if Save.HEROES.has(h) else "shotgun"
static func common() -> Array: return GUNS.keys().filter(func(k): return not GUNS[k].has("own"))
static func own_gun(h: String) -> String:
	for k in GUNS: if GUNS[k].get("own", "") == h: return k
	return ""
const TRAPS := {"snap": {"name": "Mousetrap mine", "charges": 6, "icon": "trap_snap", "text": "Holds a rat, then explodes."},
	"glue": {"name": "Glue board", "charges": 4, "icon": "trap_glue", "text": "Stops small rats and slows big ones."},
	"nails": {"name": "Nail strip", "charges": 4, "icon": "trap_nails", "text": "Rats that cross it bleed."},
	"cheese": {"name": "Cheese bomb", "charges": 3, "icon": "trap_cheese", "text": "Rats rush to it, then it explodes."},
	"shock": {"name": "Shock post", "charges": 4, "icon": "trap_shock", "text": "Current runs between posts close to each other."},
	"saw": {"name": "Lid saw", "charges": 3, "icon": "trap_saw", "text": "A sharp tin lid that bounces between walls."},
	"cage": {"name": "Cage trap", "charges": 2, "icon": "trap_cage", "text": "Locks up one big rat for six seconds."},
	"turret": {"name": "Scrap turret", "charges": 2, "icon": "k_gadget_turret", "text": "Shoots for ten seconds. Brutes smash it."}}
const LIFE := {"glue": 12.0, "nails": 14.0, "cheese": 5.0, "shock": 16.0, "saw": 6.0, "cage": 40.0, "turret": 10.0}
const TINT := {"fire": Color("ff9a3c"), "frost": Color("a8e8ff"), "storm": Color("ffe45a"), "venom": Color("8edc4a"), "gravity": Color("b48cff"), "light": Color("fff3c4")}
const RIFT := Color("7ff5e6")
const GUN_ORDER := ["pistols", "smg", "nailer", "sprayer", "railgun", "harpoon", "siren", "saws", "flare"]
const TRAP_ORDER := ["glue", "nails", "cheese", "saw", "shock", "cage", "turret"]
const LINK := 135.0        # how far apart two shock posts still connect
static var own: Array[Dictionary] = []     # traps on the ground
static var dots := {}                      # bleeding and acid, by instance id
static var beams: Array[Dictionary] = []
static var howls: Array[Dictionary] = []   # sound waves of the siren
static var spray: Array[Dictionary] = []
static var links: Array[Dictionary] = []   # live shock lines
static var wave := 0
static var pulse := 0.0
static func reset(g) -> void:
	for t in own.duplicate(): remove(g, t)
	own.clear(); dots.clear(); beams.clear(); howls.clear(); spray.clear(); links.clear(); wave = g.wave; Gear.reset(); Signature.reset(); Arms.reset()
static func remove(g, t: Dictionary) -> void:
	own.erase(t)
	if t.node != null and is_instance_valid(t.node):
		if t.node is Actor: g.decoys.erase(t.node); Team.bury(t.node); return
		t.node.queue_free()
static func roll(g) -> Dictionary:
	var a := GUN_ORDER.slice(0, clampi(g.wave + 1, 2, GUN_ORDER.size())); var b := TRAP_ORDER.slice(0, clampi(g.wave + 1, 2, TRAP_ORDER.size()))
	if g.wave >= 3: a.append_array(["shotgun", "launcher"]); b.append("snap")
	a.erase(base((g.cats[0] if Team.on else g.me).gun)); b.erase(g.trap_kind)
	return {"gun": a.pick_random(), "trap": b.pick_random()}
# ---------------------------------------------------------------- guns
static func pellet(g, c: Actor, m: Vector2, off: float, v: float, dmg: float) -> Dictionary:
	var b := {"p": m, "v": c.aim.rotated(randf_range(-off, off)) * v, "l": g.reach(c), "thru": Finds.ex(c, "thru"), "d": dmg, "by": c, "k": "pellet", "o": c.position}
	g.bullets.append(b); return b
## return true if this gun fired here (set c.cool, play a sound, add g.bullets); false = main.gd handles it
static func fire(g, c: Actor, m: Vector2, k: float, haste: float) -> bool:
	match base(c.gun):
		"pistols":
			c.cool = 0.14 / haste; g.play("pistols", -11); c.kick = 3; var side := c.aim.orthogonal() * (3.0 if c.ammo % 2 else -3.0)
			pellet(g, c, m + side, 0.03, 700, 22.0 * k * (2.0 if randf() < 0.25 else 1.0))
		"smg": c.cool = 0.075 / haste; g.play(Signature.voice(g, c, "smg"), -14, 0.07); c.kick = 2; pellet(g, c, m, 0.09, 660, 15.0 * k)
		"nailer": c.cool = 0.19 / haste; g.play("nailer", -12); c.kick = 3; pellet(g, c, m, 0.02, 600, 32.0 * k)["pin"] = true
		"railgun": Signature.back(g, c, rail(g, c, m, k)); c.cool = 0.8 / haste; g.play("railgun", -4); c.push -= c.aim * 45
		"sprayer": Signature.care(g, c, acid(g, c, m, k)); c.cool = 0.07 / haste; g.play("sprayer", -16, 0.13); c.kick = 1
		"harpoon": Gear.shoot(g, c, m, k); c.cool = 0.9 / haste; g.play("harpoon", -7, 0.05); c.push -= c.aim * 20
		"siren": howl(g, c, m, k); c.cool = 0.55 / haste; g.play("siren", -12, 0.2); c.push -= c.aim * 22
		"flare", "saws": Arms.shoot(g, c, m, k, haste)
		_: return false
	return true
## 1, or the factor of a critical hit; guns without bullets roll it here
static func crit(c: Actor) -> float: return 2.0 + c.st.get("critd", 0.0) if randf() < c.st.get("crit", 0.08) + Finds.ex(c, "crit") else 1.0
static func night(c, k: float) -> void: if k > 1 and is_instance_valid(c) and "night" in c.st.get("four", []): c.safe = maxf(c.safe, 1.0)
static func rail(g, c: Actor, m: Vector2, k: float) -> bool:      # did it kill
	var got := false; var n := 0.0; var q := m; var past := 0
	while n < 390 and not g.in_wall(q + Vector2(0, 14)): n += 8; q = m + c.aim * n
	beams.append({"a": m, "b": q, "t": 0.22}); g.puff(q, 3, "smoke", 40, 0.6); Street.beam(g, c, m + Vector2(0, 14), q + Vector2(0, 14), 60)
	var line: Array = g.rats.duplicate(); if Quirk.mode: line.sort_custom(func(x, y): return (x.position - m).dot(c.aim) < (y.position - m).dot(c.aim))
	for r in line:
		var big: bool = r is Boss; var at: Vector2 = r.position + Vector2(0, -40 if big else -12); var s: Vector2 = Geometry2D.get_closest_point_to_segment(at, m, q)
		if s.distance_to(at) > (32.0 if big else r.radius + 7.0 + Quirk.wide(c)): continue
		if c.core: Elements.apply(g, r, c.core, c, 1.0)
		var cr := crit(c); Feel.hot = cr > 1; g.hurt_rat(r, 66.0 * k * cr * Quirk.through(c, past), c, c.aim, 130); past += 1; Feel.hot = false; if r.dead: got = true; night(c, cr)
	charge(g, c, m + Vector2(0, 14), q + Vector2(0, 14)); return got
## a wave of sound: everything in the cone, no matter what it hides behind
static func howl(g, c: Actor, m: Vector2, k: float) -> void:
	howls.append({"p": m, "a": c.aim.angle(), "t": 0.0}); Street.beam(g, c, m + Vector2(0, 14), m + c.aim * 130 + Vector2(0, 14), 34)
	for r in g.rats.duplicate():
		var d: Vector2 = r.position + Vector2(0, -12) - m; var w: float = 26.0 if r is Boss else r.radius
		if d.length() - w > 150 or (d.length() > w + 10 and absf(c.aim.angle_to(d)) > 0.55 + w / d.length()): continue
		if g.in_wall(m + d * 0.5 + Vector2(0, 14)): continue
		if c.core: Elements.apply(g, r, c.core, c, 0.4 * (1 + c.st.get("build", 0.0)))
		var cr := crit(c); g.hurt_rat(r, 34.0 * k * cr * (1.0 if d.length() < 90 else 0.75), c, d.normalized(), 230); if r.dead: night(c, cr)
	g.bullets = g.bullets.filter(func(b): return b.k != "rat" or b.p.distance_to(m) > 150 or absf(c.aim.angle_to(b.p - m)) > 0.6)
	charge(g, c, m + Vector2(0, 14), m + c.aim * 130 + Vector2(0, 14))
static func acid(g, c: Actor, m: Vector2, k: float) -> int:      # how many it hit
	var hits := 0; Street.beam(g, c, m + Vector2(0, 14), m + c.aim * 100 + Vector2(0, 14), 9)
	for i in 2: if spray.size() < 70: spray.append({"p": m, "v": c.aim.rotated(randf_range(-0.36, 0.36)) * randf_range(250, 340), "t": randf_range(0.26, 0.38), "cure": c.gun == "house_call"})
	for r in g.rats.duplicate():
		var d: Vector2 = r.position + Vector2(0, -12) - m; var w: float = 26.0 if r is Boss else r.radius
		if d.length() - w > 108 or (d.length() > w + 8 and absf(c.aim.angle_to(d)) > 0.4 + w / d.length()): continue
		if g.in_wall(m + d * 0.5 + Vector2(0, 14)): continue
		var front: bool = r.kind == "shield" and r.stun <= 0 and -c.aim.dot(r.aim) > 0.3
		if c.core and randf() < 0.3: Elements.apply(g, r, c.core, c, 0.34 * (1 + c.st.get("build", 0.0)))
		hits += 1; wound(r, 2.5, (8.0 if front else 19.0) * k, c, false); var cr := crit(c); g.hurt_rat(r, (3.0 if front else 7.0) * k * cr, c, c.aim, 5); if r.dead: night(c, cr)
	charge(g, c, m + Vector2(0, 14), m + c.aim * 100 + Vector2(0, 14)); return hits
## damage over time; a new wound renews the old one
static func wound(r: Actor, t: float, dps: float, by: Actor, trap: bool) -> void:
	var i := r.get_instance_id(); var o: Dictionary = dots.get(i, {})
	dots[i] = {"r": r, "t": t, "d": maxf(dps, o.get("d", 0.0)), "by": by, "trap": trap, "n": o.get("n", 0.4)}
# ---------------------------------------------------------------- traps
static func power(g, t: Dictionary) -> float: return t.k * Gear.springs(t) * (1 + 0.25 * g.up.trap) * (1 + (Habits.at(g, "Minefield") * (own.size() + g.traps.size()) if "Minefield" in g.owned else 0.0)) * (1.8 if "All In" in g.owned else 1.0)
static func hit(g, t: Dictionary, r: Actor, dmg: float) -> void:
	if t.el: Elements.apply(g, r, t.el, t.by, 1.0)
	if r.dead: return
	g.hurt_rat(r, dmg * power(g, t), t.by, Vector2.ZERO, 0, true)
	if r.dead: refund(g, t)
	elif "Bad Step" in g.owned: r.bad_step = true
static func refund(g, t: Dictionary) -> void:
	if t.paid or not "Spare Springs" in g.owned: return
	t.paid = true; t.by.traps = mini(g.max_traps(t.by), t.by.traps + 1)
static func core(c) -> String: return c.core if is_instance_valid(c) else ""
## a shot of this cat passes over traps and gives them its element
static func charge(g, by, a: Vector2, b: Vector2) -> void:
	var el := core(by); if el == "": return
	for t in own:
		if t.el == el or t.fly > 0: continue
		var s: Vector2 = Geometry2D.get_closest_point_to_segment(t.p, a, b)
		if g.dist(s, t.p) < 17: t.el = el; g.play("pick"); g.say(t.p + Vector2(0, -26), "Charged", TINT.get(el, RIFT), 13); if is_instance_valid(t.node): t.node.modulate = TINT.get(el, RIFT).lerp(Color.WHITE, 0.35)
static func place(g, c: Actor, to: Vector2, thrown: bool) -> void:
	var kind: String = c.trap_kind; var mine := own.filter(func(o): return o.by == c)
	if mine.size() >= 8: remove(g, mine[0]); c.traps = mini(g.max_traps(c), c.traps + 1)
	var dir: Vector2 = (to - c.position).normalized() if to.distance_to(c.position) > 8 else c.aim
	var fine := Finds.trap_k(g, c); var t := {"k": (1.0 if thrown else 1.5) * fine, "kind": kind, "p": to, "from": c.position, "by": c, "el": c.core if Gear.has(c, "twin") else "", "t": LIFE.get(kind, 12.0) * (fine if kind == "glue" else 1.0), "fine": fine, "fly": 0.28 if thrown and kind != "saw" else 0.0, "arm": 1.0 if thrown else 0.0, "dir": dir, "seen": {}, "paid": false, "node": null, "held": null, "n": 0.0}
	if kind == "cheese":
		var a := Actor.new().setup("cheese", 9999, 0, 12); a.safe = 9999; a.t = 9999; t.node = a; t.arm = minf(t.arm, 0.3)
	elif kind == "saw": t.node = Art.sprite("t_lid"); t.p = c.position + dir * 12; t.arm = 0.0
	elif kind == "turret": Gear.build(g, t)
	elif kind in ["shock", "cage"]: t.node = Art.sprite("t_post" if kind == "shock" else "t_cage")
	if kind == "saw" and g.in_wall(t.p): t.p = c.position
	if t.node:
		t.node.position = t.from if t.fly > 0 else t.p; g.world.add_child(t.node)
		if kind == "saw": t.node.scale.y *= 0.75
	own.append(t)
static func step(g, dt: float) -> void:
	if wave != g.wave: reset(g)
	Signature.step(g, dt); Arms.step(g, dt); if g.state != "play": return
	for b in beams: b.t -= dt
	for w in howls: w.t += dt
	howls = howls.filter(func(w): return w.t < 0.4)
	for s in spray: s.t -= dt; s.p += s.v * dt
	if beams: beams = beams.filter(func(b): return b.t > 0)
	if spray: spray = spray.filter(func(s): return s.t > 0)
	for i in dots.keys():
		var q: Dictionary = dots[i]
		if not is_instance_valid(q.r) or q.r.dead or q.t <= 0: dots.erase(i); continue
		q.t -= dt; q.n -= dt
		if q.n <= 0: q.n += 0.4; g.hurt_rat(q.r, q.d * 0.4, q.by, Vector2.ZERO, 0, q.trap)
		if g.state != "play": return
	for b in g.bullets:
		if b.k != "pellet": continue
		if b.has("pin"): pin(b, dt, g)
		if own and core(b.by): charge(g, b.by, b.p + Vector2(0, 14), b.p + b.v * dt + Vector2(0, 14))
	pulse -= dt; var beat := pulse <= 0
	if beat: pulse = 0.4; link(g)
	for t in own.duplicate():
		if t.fly > 0:
			t.fly -= dt; var f: float = 1 - maxf(t.fly, 0) / 0.28
			if t.node: t.node.position = t.from.lerp(t.p, f) + Vector2(0, -sin(f * PI) * 34 if t.fly > 0 else 0.0)
			continue
		if t.arm > 0: t.arm -= dt; continue
		t.t -= dt
		match t.kind:
			"glue": glue(g, t, beat)
			"nails": nails(g, t)
			"cheese": cheese(g, t)
			"saw": saw(g, t, dt)
			"cage": cage(g, t)
			"turret": Gear.turret(g, t, dt)
		if g.state != "play": return
		if t.t <= 0: Quirk.ran_out(g, t); remove(g, t)
	if beat: shock(g)
static func pin(b: Dictionary, dt: float, g) -> void:
	var p: Vector2 = b.p + b.v * dt
	for r in g.rats:
		if r is Boss or absf(p.x - r.position.x) > r.radius + 3.5 or absf(p.y - r.position.y + 12) > 15: continue
		if r.kind == "shield" and -b.v.normalized().dot(r.aim) > 0.3: return
		if r.stun < -0.8: r.stun = 0.3 if r.elite else 0.8
		return
static func glue(g, t: Dictionary, beat: bool) -> void:
	for r in g.rats.duplicate():
		if r is Boss or g.dist(r.position, t.p) > 46: continue
		r.vel *= 0.75 if r.elite or r.radius >= 9 else 0.0; r.slow = maxf(r.slow, 0.25)
		if beat: hit(g, t, r, 4.0)
static func ends(t: Dictionary) -> Array[Vector2]:
	var n: Vector2 = t.dir.orthogonal() * Vector2(1, 0.8) * 52; return [t.p - n, t.p + n]
static func nails(g, t: Dictionary) -> void:
	var e := ends(t)
	for r in g.rats.duplicate():
		var i: int = r.get_instance_id()
		if t.seen.get(i, -9.0) > g.run_time - 1.2: continue
		if g.dist(Geometry2D.get_closest_point_to_segment(r.position, e[0], e[1]), r.position) > 7 + r.radius * 0.6: continue
		t.seen[i] = g.run_time; wound(r, 3.0, 15.0 * power(g, t), t.by, true); g.play("clang", -12, 0.1); hit(g, t, r, 16.0)
static func cheese(g, t: Dictionary) -> void:
	if t.node not in g.decoys: g.decoys.push_front(t.node)
	if t.t > 0 and g.rats_in(t.p, 48) < 6: return
	t.t = 0; g.decoys.erase(t.node)
	if t.el and t.el != "fire":
		for r in g.rats.duplicate(): if g.dist(r.position, t.p) < 78: Elements.apply(g, r, t.el, t.by, 1.0)
	var k: int = g.trap_kills; g.boom(t.p, 76, 125.0 * power(g, t), t.by, true, t.el == "fire")
	if g.trap_kills > k: refund(g, t)
static func saw(g, t: Dictionary, dt: float) -> void:
	var v := 270.0
	for o in own: if o.kind == "glue" and o.fly <= 0 and g.dist(o.p, t.p) < 46: v = 60.0
	var s: Vector2 = t.dir * v * dt; var x: Vector2 = t.p + Vector2(s.x, 0); var y: Vector2 = t.p + Vector2(0, s.y); var turn := false
	if g.solid(x, 8): t.dir.x = -t.dir.x; turn = true
	if g.solid(y, 8): t.dir.y = -t.dir.y; turn = true
	if turn: g.play("clang", -10, 0.1); g.puff(t.p, 1, "muzzle", 20, 0.4)
	else: t.p += s
	t.node.position = t.p; t.node.rotation += dt * 16
	for r in g.rats.duplicate():
		var i: int = r.get_instance_id()
		if t.seen.get(i, -9.0) > g.run_time - 0.45 or g.dist(r.position, t.p) > 13 + r.radius: continue
		t.seen[i] = g.run_time; hit(g, t, r, 32.0)
static func cage(g, t: Dictionary) -> void:
	if t.held != null:
		if not is_instance_valid(t.held) or t.held.dead: g.drop("plate", t.p); refund(g, t); t.t = 0; return
		t.held.position = t.p + Vector2(0, -1); t.held.push = Vector2.ZERO; t.held.stun = 0.2; return
	for r in g.rats:
		if g.dist(r.position, t.p) > 15 + r.radius * 0.6: continue
		if r is Boss: g.play("snap"); t.t = 0; hit(g, t, r, 90.0); return
		if r.elite or r.max_hp >= 50: t.held = r; t.t = 6.0 * t.fine; r.bad_step = true; g.play("snap"); g.say(t.p + Vector2(0, -56), "Caged", RIFT, 14); hit(g, t, r, 15.0); return
static func link(g) -> void:
	links.clear(); var posts := own.filter(func(o): return o.kind == "shock" and o.fly <= 0 and o.arm <= 0)
	for i in posts.size():
		var one := true
		for j in posts.size():
			if i == j or g.dist(posts[i].p, posts[j].p) > LINK: continue
			one = false
			if j > i: links.append({"a": posts[i].p, "b": posts[j].p, "t": posts[i], "r": 9.0})
		if one: links.append({"a": posts[i].p, "b": posts[i].p, "t": posts[i], "r": 34.0})
static func shock(g) -> void:
	var done := {}
	for l in links:
		for r in g.rats.duplicate():
			if done.has(r) or g.dist(Geometry2D.get_closest_point_to_segment(r.position, l.a, l.b), r.position) > l.r + r.radius * 0.6: continue
			done[r] = 1; if not r is Boss and not r.elite: r.stun = maxf(r.stun, 0.28)
			g.play("set", -10, 0.1); hit(g, l.t, r, 24.0)
			if g.state != "play": return
# ---------------------------------------------------------------- drawing
static func draw_ground(g, c: CanvasItem) -> void:
	Signature.draw_ground(g, c); Arms.draw_ground(g, c)
	for t in own:
		var col: Color = TINT.get(t.el, RIFT); var a := 0.95 if t.arm <= 0 else 0.35
		if t.fly > 0: g.oval(c, t.p, 16, Color(RIFT, 0.5), 1.5); continue
		if t.t < 2 and t.kind != "cheese" and int(t.t * 6) % 2: a *= 0.4
		match t.kind:
			"glue": Art.blit(c, "t_glue", t.p, 0.95, Color.WHITE.lerp(col, 0.45) if t.el else Color.WHITE); g.oval(c, t.p, 46, Color(col, a), 1.8)
			"nails":
				var e := ends(t); c.draw_line(e[0], e[1], Color(col, a), 15); c.draw_line(e[0], e[1], Color("10171a"), 12); c.draw_line(e[0], e[1], Color("4b585d"), 8)
				for i in 13: var q: Vector2 = e[0].lerp(e[1], (i + 0.5) / 13.0) + Vector2(0, 2.0 if i % 2 else -2.0); c.draw_line(q, q + Vector2(1.5, -6), Color("aab5b6"), 1.5)
			"cheese": g.oval(c, t.p, 24, Color(col, 0.18)); g.oval(c, t.p, 24, Color(col, a), 1.8); g.oval(c, t.p, 76, Color(col, 0.3), 1.2)
			"shock": g.oval(c, t.p, 13, Color(col, 0.2)); g.oval(c, t.p, 13, Color(col, a), 1.8)
			"saw": g.oval(c, t.p + Vector2(0, 6), 17, Color(0, 0, 0, 0.3)); g.oval(c, t.p, 20, Color(col, a), 1.5)
			"turret": g.oval(c, t.p, 19, Color(col, 0.18)); g.oval(c, t.p, 19, Color(col, 0.3), 2.0); g.oval(c, t.p, 19, Color(col, a), 2.4, -PI / 2, -PI / 2 + TAU * t.t / 10.0); g.oval(c, t.p, Gear.RANGE, Color(col, 0.16), 1.2)
			"cage": g.oval(c, t.p, 23, Color(col, 0.18)); g.oval(c, t.p, 23, Color(col, a), 1.8)
static func draw_top(g, c: CanvasItem) -> void:
	Signature.draw_top(g, c); Arms.draw_top(g, c)
	for l in links:
		if l.a == l.b: g.oval(c, l.a, 34, Color(RIFT, 0.25 + 0.2 * randf()), 1.5); continue
		var col: Color = TINT.get(l.t.el, RIFT); var up := Vector2(0, -34); var last: Vector2 = l.a + up; var n: Vector2 = (l.b - l.a).orthogonal().normalized()
		for i in range(1, 7):
			var q: Vector2 = (l.a + up).lerp(l.b + up, i / 6.0) + (n * randf_range(-6, 6) if i < 6 else Vector2.ZERO)
			c.draw_line(last, q, Color(col, 0.35), 5); c.draw_line(last, q, Color.WHITE.lerp(col, 0.4), 1.6); last = q
	for w in howls:
		for i in 3:
			var u: float = w.t / 0.28 - i * 0.2
			if u > 0 and u < 1: c.draw_arc(w.p, 24 + 126 * u, w.a - 0.55, w.a + 0.55, 14, Color(1, 0.9, 0.62, 0.85 * (1 - u)), 5.0 - 3.0 * u, true)
	for b in beams:
		var a: float = b.t / 0.22; c.draw_line(b.a, b.b, Color(RIFT, 0.35 * a), 12 * a + 2); c.draw_line(b.a, b.b, Color(1, 1, 1, a), 3)
	for s in spray: var a: float = clampf(s.t / 0.3, 0, 1); c.draw_circle(s.p, 3.0 + 7.0 * (1 - a), Color(0.4, 0.86, 0.6, 0.45 * a + 0.05) if s.get("cure", false) else Color(0.62, 0.86, 0.26, 0.45 * a + 0.05)); Ammo.put(c, "am_cure" if s.get("cure", false) else "am_acid", s.p, s.v.normalized(), 0.45 + 0.4 * (1 - a), Color(1, 1, 1, minf(1, a * 1.6)))
	for i in dots:
		var q: Dictionary = dots[i]
		if is_instance_valid(q.r): c.draw_circle(q.r.position + Vector2(5 * sin(g.run_time * 7 + i % 7), -6 - fmod(g.run_time * 14, 9)), 1.8, Color("d8352a") if q.trap else Color("a6e04a"))
