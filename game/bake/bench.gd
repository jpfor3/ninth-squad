extends SceneTree
# How strong is every gun? See bench.sh. Prints one line per run: ROW gun situation value hurt
var n := 0; var m
const RATS := ["runner", "runner", "runner", "runner", "trooper", "trooper", "shield", "runner"]
func clean() -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.queue.clear(); m.bullets.clear(); m.pools.clear()
func at(lo: float, hi: float) -> Vector2:
	var p := Vector2.ZERO
	for q in 60:
		p = m.me.position + Vector2.from_angle(randf() * TAU) * randf_range(lo, hi) * Vector2(1, 0.8)
		if not m.solid(p, 14) and p.x > 30 and p.x < 1570 and p.y > 60 and p.y < 960: break
	return p
func rat(k: String, lo: float, hi: float) -> Actor: var r: Actor = m.spawn(k, at(lo, hi)); r.traits = []; return r
func quiet(mate: Actor, alone: bool) -> void:      # only the gun counts: no traps, spells, ultimates or loot
	for c in m.cats: c.traps = 0; c.trap_t = 0; c.ult = 0
	m.spell = ""; m.pouch.scrap = 0
	for d in m.drops: d.node.queue_free()
	m.drops.clear()
	if alone: mate.cool = 1e9; mate.ammo = mate.mag
func one(h: String, gun: String, kind: String, sd: int) -> Array:
	var pal: String = "flint" if h != "flint" else "rook"
	seed(sd); Save.d.own = [h]; Save.d.gun = {h: gun, pal: "pistols"}; Save.d.skill = {}; Save.d.collar = {}; Save.d.eq = {}; Save.d.xp = {}; Save.d.pair = [h, pal]
	Story.leave(); m.mode = ""; m.start_run(h); m.state = "play"; m.wave = 8; m.street = {"map": 0, "rule": "", "gift": "", "boss": 0}; clean(); m.core = ""; m.owned = {}; Arsenal.reset(m); m.clear_t = -1e9
	var mate: Actor = m.cats[1]; var last := kind == "last"; m.me.bot = true; var many: int = {"few": 7, "crowd": 24, "big": 1}.get(kind, 0)
	if not last: for c in m.cats: c.max_hp = 1e5; c.hp = 9e4
	else: for c in m.cats: c.max_hp *= 1.6; c.hp = c.max_hp
	var pool := {}; var dmg := 0.0; var hurt := 0.0; var debt := 0.0; var secs := 200.0 if last else 30.0; var t := 0.0; var dt := 1 / 60.0
	while t < secs:
		t += dt; quiet(mate, not last)
		if last:
			debt += dt * (1.0 + t * 0.05)
			while debt > 1: debt -= 1; if m.rats.size() < 60: rat(RATS.pick_random(), 230, 320)
		else:
			while m.rats.size() < many: var r := rat("brute" if kind == "big" else RATS.pick_random(), 150 if kind == "crowd" else 190, 280); pool[r] = r.hp
		var was: float = m.cats[0].hp + m.cats[1].hp; m.step(dt)
		if m.state != "play": break
		hurt += maxf(0, was - m.cats[0].hp - m.cats[1].hp)
		for r in pool.keys():
			if not is_instance_valid(r): pool.erase(r); continue
			dmg += pool[r] - maxf(0, r.hp); pool[r] = maxf(0, r.hp); if r.dead: pool.erase(r)
	return [float(m.kills), t] if last else [dmg / secs, hurt / secs]
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"; Story.pretend(3, 5); m.sim = false; AudioServer.set_bus_mute(0, true); var a := {}
	for s in OS.get_cmdline_user_args(): var q := s.trim_prefix("--").split("="); if q.size() == 2: a[q[0]] = q[1]
	for g in a.guns.split(","):
		var h: String = Arsenal.GUNS[g].get("own", a.get("cat", "rook")) if a.get("cat", "") == "" else a.cat
		for k in a.kinds.split(","): for i in int(a.runs): var v := one(h, g, k, int(a.get("seed", "100")) + i); print("ROW %s %s %s %.2f %.2f" % [g, h, k, v[0], v[1]])
	quit(); return true
