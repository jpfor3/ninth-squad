extends SceneTree
# the three acts of the Rat King, and the squads of chapter two; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0; var b: King
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func go(wise := false) -> void:
	Save.d.pair = ["rook", "boulder"]; Story.leave(); m.mode = ""; m.start_run("rook"); m.street = {"map": 0, "rule": "", "gift": "", "boss": 3}
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.queue.clear(); m.bullets.clear(); m.boss = null; m.core = ""; m.spawn_t = 1e9
	for c in m.cats: c.bot = false; c.max_hp = 1e6; c.hp = 1e6; c.shield = 0; c.thick = false
	b = King.new().start(1.0); m.met = {"king": 1} if wise else {}; m.put_boss(b); m.cats[0].position = Vector2(500, 520); m.cats[1].position = Vector2(300, 520); b.summon = 1.4; b.phase_t = 3.4; m.step(0.02)
func run(s: float) -> void: for i in int(s / 0.02): if m.state == "play": m.step(0.02)
func guards_down() -> void: for r in b.sworn.duplicate(): m.kill(r, null, false)
func to_act(k: int) -> void:
	b.summon = 999
	while b.act < k: b.hp = b.low(); run(0.04); b.phase_t = 0; run(0.04)
	b.rings.clear(); b.cracks.clear(); b.pillars.clear(); b.summon = 999
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"; Story.pretend(3, 5)
	throne(); floor_breaks(); alone(); whole(); chapter()
	print("king: %d fine, %d failed" % [ok, bad]); quit(); return true
func throne() -> void:
	go(); t("sits on a free place in the middle", b.position == b.seat and not m.solid(b.seat, 20) and b.seat.distance_to(Maps.LIST[0].centre) < 270); var p := b.position
	t("first a warning", b.sworn.is_empty()); run(1.5); t("calls", b.state == "wind_call"); run(1.0); t("two guards", b.sworn.size() == 2 and b.sworn.all(func(r): return r in m.rats)); in_sight(); t("told", "2" in b.note())
	t("guards take the hits", is_equal_approx(b.on_hurt(m, 100, false), 50)); guards_down(); run(0.04); t("open", b.bare > 5 and b.on_hurt(m, 100, false) > 130); run(4); t("he does not move", b.position == p); run(3.5); t("new guards", b.sworn.size() == 2)
	m.kill(b.sworn[0], null, false); run(0.04); t("one is still enough", b.guarded() and b.sworn.size() == 1); Story.begin(m, 3, 5); m.step(0.02); b = m.boss; for c in m.cats: c.bot = false; c.max_hp = 1e6; c.hp = 1e6
	m.rats.assign([b]); m.queue.clear(); run(3.7); t("three in the story", b.sworn.size() == 3 and b.seat.distance_to(m.start_at) > 150); in_sight()
func in_sight() -> void:      # nobody stands behind him or behind another guard
	b.sworn.clear(); b.call_guard(m); t("guards are in front of him", b.sworn.all(func(r): return r.position.y > b.seat.y))
	for r in b.sworn: for q in b.sworn: if r != q: t("guards stand apart: %d" % r.position.distance_to(q.position), r.position.distance_to(q.position) > 40)
	for r in b.sworn: m.rats.erase(r); r.queue_free()
	b.sworn.assign(m.rats.filter(func(r): return r != b))
func floor_breaks() -> void:
	go(); run(3); b.phase_t = 9; guards_down(); b.pillars.clear(); b.rings.clear(); b.sworn.clear(); m.cats[0].position = b.position + Vector2(100, 0); m.cats[1].position = b.position + Vector2(-400, 0)
	for i in 60: m.hurt_rat(b, 1e9, m.me)
	t("no act is skipped", not b.dead and b.hp > 0); b.hp = b.low(); run(0.04); t("warning", b.state == "shift" and b.act == 0 and b.shut); t("told to leave", b.danger(m, m.me.position).x > 0 and b.danger(m, m.cats[1].position) == Vector2.ZERO)
	var h: float = b.hp; m.hurt_rat(b, 500, m.me); t("nothing hurts him now", b.hp == h); var a: float = m.me.hp; var c: float = m.cats[1].hp; run(1.4); t("time to walk away", m.me.hp == a); run(0.5)
	t("the floor hits who stayed", m.me.hp < a and m.cats[1].hp == c); t("act two", b.act == 1 and not b.shut and b.cracks.size() == 5)
	go(); to_act(1); m.me.position = Vector2(b.position.x - 230, 520); m.cats[1].position = Vector2(250, 520); b.pattern = 0; b.phase_t = 0; run(0.1); t("lifts the staff", b.state == "wind_crack"); run(0.8); t("cracks through the cats: %d" % b.cracks.size(), b.cracks.size() >= 6)
	b.speed = 0; b.phase_t = 99; t("seen before", b.danger(m, m.me.position) != Vector2.ZERO); a = m.me.hp; run(0.6); t("not at once", m.me.hp == a); run(1.6); t("holes burn", m.me.hp < a); var r: Actor = m.spawn("runner", b.cracks[-1].p); r.stun = 99; r.hp = 50; run(0.8); t("rats fall in", not is_instance_valid(r) or r.dead); run(9); t("holes close", b.cracks.is_empty())
	for i in 9: b.crack(m)
	t("never the whole street", b.cracks.size() <= 14)
func alone() -> void:
	go(); to_act(1); for i in 5: m.spawn("runner", Vector2(100, 520))
	m.queue.append("runner"); b.hp = b.low(); run(0.04); t("crown breaks", b.state == "shift"); run(2.0); t("he is alone", b.act == 2 and m.rats.size() == 1 and m.queue.is_empty())
	b.summon = 0; run(3); t("nobody comes any more", m.rats.size() == 1)
	go(); to_act(2); b.count = 0; b.phase_t = 0; b.position = Vector2(800, 520); m.me.position = Vector2(650, 520); m.cats[1].position = Vector2(300, 700); run(0.1); t("aims", b.state == "wind_lunge" and b.danger(m, m.me.position) != Vector2.ZERO and b.danger(m, Vector2(800, 700)) == Vector2.ZERO)
	var a: float = m.me.hp; m.me.position = Vector2(650, 640); run(1.3); t("a step aside is enough", m.me.hp == a and b.count == 1); t("he really lunges: %d" % b.position.x, b.position.x < 560)
	var seen := []
	for i in 700:
		m.me.position = b.position + Vector2(150 if b.position.x < 800 else -150, 0); m.step(0.02); if seen.is_empty() or seen[-1] != b.state: seen.append(b.state)
		if b.state == "spent": break
	t("worn out in the end %s" % str(seen), b.state == "spent" and b.on_hurt(m, 100, false) > 150 and "lunge" in seen); run(4); t("and up again", b.state != "spent" or b.phase_t > 0)
	b.position = Vector2(700, 520); b.from = b.position; b.to = b.position + Vector2(285, 0); m.rects.append(Rect2(800, 400, 60, 240)); b.state = "lunge"; b.phase_t = 0.46; run(0.4); t("a wall stops him", b.state == "spent" and b.position.x < 800); m.rects.pop_back()
	m.hurt_rat(b, 1e9, m.me); t("he can fall", m.boss == null)
func whole() -> void:      # that players together see the same fight is for bake/team.sh to check, with real copies of the game
	seed(77); go(true); var acts := {}
	for c in m.cats: c.position = b.seat + Vector2(-260 + 60 * m.cats.find(c), 60); c.bot = true
	for k in 9000:
		m.step(0.02); if m.boss == null: break
		acts[b.act] = m.run_time
	t("falls to two bots, act by act %s" % str(acts), m.boss == null and acts.size() == 3)
func chapter() -> void:
	for k in 6:
		var q: Dictionary = Story.CH[1].missions[k]; t("%s has its own rats" % q.name, q.has("mix") or q.has("squads"))
		for x in q.get("mix", []): t("known rat " + x, RatPack.KINDS.has(x) or x in ["trooper", "shield", "runner"])
		for s in q.get("squads", []): for x in s: t("known rat " + x, RatPack.KINDS.has(x) or x in ["trooper", "shield", "runner"])
	Story.pretend(1, 1); Save.d.pair = ["rook", "boulder"]; Story.leave(); m.mode = ""; Story.begin(m, 1, 1); var met := {}
	for i in 60: m.queue.clear(); Story.mix(m, 6); t("as many as asked", m.queue.size() == 6); for x in m.queue: met[x] = 1
	t("squads come %s" % str(met.keys()), Story.now.squads[0].all(func(x): return met.has(x)))
	Story.leave()
