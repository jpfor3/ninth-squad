extends SceneTree
# the bosses and rats that came later: who waits where, old saved runs, every attack, what opens them; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func clean() -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.queue.clear(); m.bullets.clear(); if m.boss and m.boss.ball_spr: m.boss.ball_spr.queue_free()
	m.boss = null
func go() -> void:
	Save.d.pair = ["rook", "boulder"]; Story.leave(); m.mode = ""; m.start_run("rook"); m.street = {"map": 0, "rule": "", "gift": "", "boss": 0}; clean(); m.core = ""; m.spawn_t = 1e9
	for c in m.cats: c.bot = false; c.position = Vector2(800, 520); c.max_hp = 1e6; c.hp = 1e6; c.shield = 0; c.thick = false
	m.cats[1].position = Vector2(300, 520)
func run(s: float) -> void: for i in int(s / 0.02): if m.state == "play": m.step(0.02)
func boss(i: int, wise := false) -> Boss:
	go(); var b: Boss = Bosses.create(i).start(1.0); m.met = {b.kind: 1} if wise else {}; m.put_boss(b); b.position = Vector2(960, 520); b.summon = 999; return b
func rat(k: String, p: Vector2) -> Actor: var r: Actor = m.spawn(k, p); r.traits = []; r.max_hp = 1e5; r.hp = 1e5; r.t = 99; return r
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"; Story.pretend(3, 5)
	lists(); streets(); piper()
	print("bosses: %d fine, %d failed" % [ok, bad]); quit(); return true
func lists() -> void:
	t("names", Watch.NAMES.size() == Bosses.KINDS.size())
	for i in Bosses.KINDS.size():
		var k: String = Bosses.KINDS[i]; var b: Boss = Bosses.create(i).start(1.0); t("%s is %s" % [k, b.kind], b.kind == k and b.title == Watch.NAMES[i]); t("news of " + k, Boss.NEWS.has(k)); t("face of " + k, m.hud.FACES.has(k) and Art.man.has(m.hud.FACES[k][0]))
		t("page for " + k, Book.BOSSES.any(func(p): return p[0] == k and p[1] == b.title and p.size() == 7)); t("music for " + k, ResourceLoader.exists("res://sfx/music/boss_%s.wav" % k)); b.free()
func streets() -> void:
	go(); var seen := {}; var early := {}
	for i in 300:
		m.run_seed = i; m.wave = 5 * (1 + i % 9); m.street.boss = i % 3; m.edition = 0; var a := str(Watch.cards(m)); var o := Watch.cards(m)[1].boss as int; t("older runs keep their streets", o < 5)
		m.edition = 1; var c := Watch.cards(m); seen[c[1].boss] = 1; if m.wave < 10: early[c[1].boss] = 1
		c[1].boss = o; t("only the boss changes", str(c) == a)
	t("all of them wait somewhere %s" % str(seen.keys()), Bosses.LATER.all(func(q): return seen.has(q)) and seen.has(3)); t("not too early", Bosses.LATER.all(func(q): return not early.has(q)))
	m.edition = 1; m.wave = 10; m.run_seed = 7; m.street.boss = 1; Watch.keep(m); t("saved with the run", Save.d.run.edition == 1); Watch.resume(m); t("and back", m.edition == 1); Save.d.run.erase("edition"); Watch.resume(m); t("an old run stays old", m.edition == 0); Save.d.run = {}
	m.mode = "week"; for w in 40: if Watch.week_rule(w) == "bosses": Watch.shift = (w - Watch.week()) * 7; break
	m.start_run("rook"); var ks := []
	for w in range(1, Bosses.WEEK.size() + 1): m.wave = w; ks.append(Watch.boss(m).kind); t("name in the week", Watch.boss_name(m, w) == Watch.NAMES[Bosses.WEEK[w - 1]])
	t("bosses only: %s" % str(ks), Bosses.LATER.all(func(q): return Bosses.KINDS[q] in ks)); m.edition = 0; m.wave = 4; t("a week from before", Watch.boss_type(m) == 0); Watch.shift = 0; m.mode = ""
	var night := {}
	for d in 30: Watch.shift = d; m.mode = "day"; m.start_run("rook"); m.wave = 5; night[Watch.cards(m)[1].boss] = 1
	t("night order: %s" % str(night.keys()), Bosses.LATER.any(func(q): return night.has(q))); Watch.shift = 0; m.mode = ""
	Bosses.want = "piper"; m.sim_from = 20; m.start_run("rook"); t("test link", m.boss is Piper and m.wave == 20); Bosses.want = ""; m.sim_from = 0
func piper() -> void:
	for wise in [false, true]:
		var b: Piper = boss(5, wise); var seen := {}; var most := 0
		for i in 1500: m.step(0.02); b.hp = b.max_hp; seen[b.tune] = 1; most = maxi(most, m.rats.size())
		t("all tunes %s" % str(seen.keys()), seen.has("march") and seen.has("ring") and seen.has("scale")); t("not too many rats: %d" % most, most <= m.CAP)
	var b: Piper = boss(5); b.pattern = 0; b.phase_t = 0; run(0.3); t("a row of rats", b.tune == "march" and b.band.size() == 6); t("announced", b.danger(m, m.me.position) != Vector2.ZERO and b.danger(m, Vector2(800, 640)) == Vector2.ZERO); var h: float = m.me.hp; run(0.7); t("not yet", m.me.hp == h); run(1.6); t("they run over who stays", m.me.hp < h)
	b = boss(5); b.pattern = 0; b.phase_t = 0; run(0.3); m.me.position = Vector2(800, 640); h = m.me.hp; run(1.6); t("not over who leaves", m.me.hp == h)
	b = boss(5); b.pattern = 1; b.phase_t = 0; run(0.2); t("notes", b.notes.size() == 6); h = m.me.hp; run(2.2); t("notes hit who stays", m.me.hp < h and b.notes.is_empty())
	for wise in [false, true]:
		b = boss(5, wise); b.pattern = 2; b.phase_t = 0; run(0.2); m.me.position = b.mid + Vector2.from_angle(b.open_at) * Vector2(40, 28); h = m.me.hp; run(2.5); t("the gap is safe unless he has learned: %s" % wise, (m.me.hp == h) == (not wise))
	b = boss(5); b.pattern = 2; b.phase_t = 0; run(0.2); m.me.position = b.mid - Vector2.from_angle(b.open_at) * Vector2(40, 28); h = m.me.hp; run(2.5); t("the band is not", m.me.hp < h)
	b = boss(5); t("careful when he walks", b.on_hurt(m, 100, false) == 100); b.pattern = 0; b.phase_t = 0; run(0.5); var r: Actor = b.band[0]; m.hurt_rat(b, b.grip_max * 0.9, m.me); t("still plays", b.state == "play"); m.hurt_rat(b, b.grip_max * 0.2, m.me); t("the tune breaks", b.state == "lost" and b.band.is_empty() and r.stun > 1); h = m.me.hp; run(1.5); t("and the march with it", m.me.hp == h); t("open", b.on_hurt(m, 100, false) == 160); run(3); t("he goes on", b.state != "lost")
	b = boss(5); b.pattern = 0; b.phase_t = 0; run(0.5); r = b.band[2]; r.stun = 1.0; run(0.1); t("out of step", r not in b.band); m.hurt_rat(b, 1e9, m.me); t("falls", m.boss == null and m.rats.is_empty())
