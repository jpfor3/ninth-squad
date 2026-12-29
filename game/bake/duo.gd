extends SceneTree
# How well does the bot partner do? See duo.sh. The game plays by itself as with --sim, this only looks on, gives orders and prints one line at the end:
# ROW what order habit won seconds health-left downs-partner downs-leader waves | seconds the partner spent: acid fuse stuck, bullets on shields from the front, bullets, health the guarded thing lost, shots of rats from outside the map
var n := 0; var m; var a := {}; var O = null; var down := [false, false]; var won := 0; var waves := 0; var hp := 0.0; var t := 0.0; var name_ := ""
var s := {"acid": 0.0, "fuse": 0.0, "stuck": 0.0, "want": 0.0, "trail": [], "shots": 0, "front": 0, "dp": 0, "dl": 0, "cart": 0.0, "outside": 0}
func arg(k: String, d := "") -> String: return a.get(k, d)
func watch(c: Actor, dt: float) -> void:      # what the partner does wrong, seen from outside
	if c.down or m.state != "play": return
	if RatPack.acid.any(func(q): return m.dist(c.position, q.p) < q.r): s.acid += dt
	if m.rats.any(func(r): return r.state == "fuse" and m.dist(c.position, r.position) < RatPack.BLAST): s.fuse += dt
	# stuck: it wants to walk, but for a second it has not come from the spot
	s.want = s.want + dt if c.vel.length() > 50 else 0.0
	s.trail.append(c.position); if s.trail.size() > 25: s.trail.pop_front()
	if s.want > 1.0 and s.trail.size() == 25 and s.trail[0].distance_to(c.position) < 12: s.stuck += dt
	for b in m.bullets:
		if b.k != "pellet" or b.by != c or b.has("seen"): continue
		b["seen"] = 1; s.shots += 1
		var r: Actor = null; var bd := 1e9
		for q in m.rats: if absf(c.aim.angle_to(q.position - c.position)) < 0.12 and m.dist(q.position, c.position) < bd: bd = m.dist(q.position, c.position); r = q
		if r and r.kind == "shield" and r.stun <= 0 and c.aim.dot(-r.aim) > 0.3: s.front += 1
func snipes() -> void:      # shots from outside the map, where nobody can hit back
	for b in m.bullets: if b.k == "rat" and not b.has("seen"): b["seen"] = 1; s.outside += 0 if Rect2(4, 4, 1592, 1000).has_point(b.o) else 1
func give(o: String) -> void: if O and o: O.set_order(m, o)
## when the player would say it: "spot" = hold in the circle the leader stands in, "wall" = hold where the wave begins
func order_now() -> void:
	var o := arg("order"); if O == null or o == "": return
	if o != "spot":
		if O.now != o: give(o)
	else:
		var p := Vector2.INF
		if Story.goal_mode() and Story.now.kind == "points":
			for q in Story.spots: if not q.ok and m.dist(q.p, m.me.position) < 62: p = q.p
			if O.now == "hold" and Story.spots.any(func(q): return q.ok and m.dist(q.p, O.spot) < 62): give("follow")
		elif Story.goal_mode() and Story.now.kind == "guard" and is_instance_valid(Story.cart): p = Story.cart.position
		if p != Vector2.INF and O.now != "hold": give("hold")
func _process(dt: float) -> bool:
	n += 1
	if n == 1:
		if ResourceLoader.exists("res://content/orders.gd"): O = load("res://content/orders.gd")
		for x in OS.get_cmdline_user_args(): var q := x.trim_prefix("--").split("=", true, 1); if q.size() == 2: a[q[0]] = q[1]
		name_ = arg("mission", arg("job", "w-%s-%s" % [arg("until", "5"), arg("hero", "rook")])); m = load("res://main.tscn").instantiate(); root.add_child(m)
		var weak := float(arg("weak", "1")); for c in m.cats: c.max_hp *= weak; c.hp *= weak
		return false
	if m.state != "play": look(); return false
	var c: Actor = m.cats[1] if m.cats.size() > 1 else null
	if c: order_now(); watch(c, dt)
	snipes()
	look(); return false
func look() -> void:
	t = m.run_time; hp = 0.0; for c in m.cats: hp += maxf(0, c.hp) / c.max_hp / m.cats.size()
	for i in mini(2, m.cats.size()):
		if m.cats[i].down and not down[i]: s["dl" if i == 0 else "dp"] += 1
		down[i] = m.cats[i].down
	if is_instance_valid(Story.cart) and Story.now and Story.done >= 0: s.cart = 1.0 - maxf(0, Story.cart.hp) / Story.cart.max_hp
	waves = m.cleared; won = 1 if m.state in ["won", "after"] and Story.now or Story.now.is_empty() and m.cleared >= int(arg("until", "5")) else 0
func _finalize() -> void:
	print("ROW %s %s %s %d %.0f %.2f %d %d %d %.2f %.2f %.2f %d %d %.2f %d" % [name_, arg("order", "-"), arg("habit", "-"), won, t, hp if won else 0.0, s.dp, s.dl, waves if Story.now.is_empty() else won, s.acid, s.fuse, s.stuck, s.front, s.shots, s.cart, s.outside])
