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
	lists(); streets(); piper(); recruits(); diver(); lamps()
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

func count(ed: int, w: int, sd: int) -> Dictionary:
	m.queue.clear(); m.edition = ed; m.wave = w; m.run_seed = sd; m.street.rule = ""; Watch.fill(m); var c := {}; for k in m.queue: c[k] = c.get(k, 0) + 1
	c["all"] = m.total; m.queue.clear(); return c
func bullet(from: Vector2, to: Vector2, k := "pellet") -> void: m.bullets.append({"p": from + Vector2(0, -14), "v": (to - from).normalized() * 560, "l": 300.0, "d": 20.0, "by": m.me, "k": k, "o": from, "crit": 1.0})
func lose() -> float: var d: float = m.me.max_hp - m.me.hp; m.me.hp = m.me.max_hp; return d
func recruits() -> void:
	go()
	for k in Recruits.KINDS:
		t("page for rat " + k, Book.RATS.any(func(p): return p[0] == k and Art.man.has(p[2]))); t("meeting " + k, Recruits.MEET.has(k)); t("walk of " + k, Art.man.has(k + "_w5")); t("only here " + k, not RatPack.KINDS.has(k))
		for w in [6, 7, 8, 11, 14, 17, 21, 26, 31]: t("%s in wave %d" % [k, w], (count(1, w, 5).get(k, 0) > 0) == (w >= Recruits.KINDS[k].wave)); t("not in older runs", count(0, w, 5).get(k, 0) == 0)
	for w in [9, 16, 26]: t("as many rats in wave %d" % w, count(1, w, 3).all <= count(0, w, 3).all)
	# digger
	go(); var me: Actor = m.me; me.aim = Vector2.RIGHT; var r := rat("digger", Vector2(960, 520)); r.t = 0; run(0.8); t("digs in", r.state == "under"); var h := r.hp; m.hurt_rat(r, 500, me); t("nothing reaches him", r.hp == h); t("no target", m.lock(me) == Vector2.ZERO)
	for i in 300: if r.state != "mark": run(0.02)
	t("cracks behind you", r.state == "mark" and r.position.x < me.position.x); t("known danger", Feel.danger(m, r.position)); lose(); run(1.0); t("comes up", r.state == "open" and lose() > 5); h = r.hp; m.hurt_rat(r, 100, me); t("open when he is up", h - r.hp >= 149); r.t = 0; run(0.1); me.position += Vector2(-120, 0); r.t = 0; run(0.8)
	t("under again", Recruits.under(r)); m.trap_kind = "snap"; h = r.hp; m.hurt_rat(r, 30, me, Vector2.ZERO, 0, true); t("a trap pulls him out", not Recruits.under(r) and r.hp < h)
	go(); r = rat("digger", Vector2(960, 520)); r.t = 0; run(0.8); for i in 300: if r.state != "mark": run(0.02)
	m.me.position += Vector2(120, 0); lose(); run(1.0); t("a step aside is enough", lose() == 0)
	# umbrella
	go(); me = m.me; me.position = Vector2(800, 520); r = rat("umbrella", Vector2(900, 520)); r.speed = 0; r.thick = true; r.revive = 5; r.aim = Vector2.LEFT; h = r.hp; bullet(me.position, r.position); lose(); run(0.6); t("shots come back", r.hp == h and lose() > 0); t("auto aim waits", m.lock(me) == Vector2.ZERO)
	bullet(me.position, r.position, "rocket"); run(0.6); t("rockets too", r.hp == h and lose() > 0); r.aim = Vector2.RIGHT; bullet(me.position, r.position); run(0.25); t("not from behind", r.hp < h); r.aim = Vector2.LEFT; h = r.hp; m.hurt_rat(r, 100, me, Vector2.RIGHT); t("other weapons hardly", h - r.hp < 25); h = r.hp; r.thick = false; bullet(me.position, r.position); run(0.25); t("shut", r.hp < h and m.lock(me) != Vector2.ZERO)
	# drummer
	go(); r = rat("drummer", Vector2(1000, 520)); r.speed = 0; var a := rat("runner", Vector2(1040, 560)); var far := rat("runner", Vector2(1300, 560)); r.t = 0; run(0.3); t("rolls", r.state == "roll"); run(0.8); t("they sprint", Recruits.pace(a) > 1.5 and Recruits.pace(far) == 1.0); run(1.6); t("and stop", Recruits.pace(a) == 1.0)
	r.t = 0; run(0.3); m.hurt_rat(r, 1, m.me); run(1.0); t("one hit stops the beat", Recruits.pace(a) == 1.0 and r.state == ""); run(0.5); t("silent for a while", r.state == "")
	# netter
	go(); run(0.1); me = m.me; r = rat("netter", Vector2(960, 520)); r.speed = 0; r.t = 0; run(0.1); t("a net flies", Recruits.nets.size() == 1 and Feel.danger(m, me.position)); r.t = 99; run(1.0); t("holds", Recruits.grip(me) == 0.0); me.dash_cd = 0; m.dash(me, Vector2.LEFT); run(0.1); t("a dash frees", Recruits.grip(me) == 1.0)
	run(0.5); me.position = Vector2(800, 520); r.t = 0; run(0.1); r.t = 99; run(1.0); t("holds again", Recruits.held.has(me)); run(1.3); t("lets go", not Recruits.held.has(me)); r.t = 0; run(0.1); r.t = 99; me.position += Vector2(-90, 0); run(1.1); t("a step out of the circle", not Recruits.held.has(me))
	# glider
	go(); me = m.me; r = rat("glider", Vector2(960, 520)); r.t = 0; r.ammo = 0
	for i in 200: if Recruits.loads.is_empty(): run(0.02)
	t("drops a load", Recruits.loads.size() == 1 and Feel.danger(m, me.position)); lose(); run(1.0); t("it hurts", lose() > 5); r.ammo = 0; r.t = 5; r.position = Vector2(1000, 520); r.speed = 0; r.vel = Vector2.ZERO; a = rat("runner", Vector2(1010, 540)); a.speed = 0; a.stun = 5; h = a.hp
	bullet(me.position, r.position + Vector2(0, -Recruits.HIGH)); r.hp = 1; r.stun = 1; for i in 20: if not r.dead: run(0.02)
	t("shot down", r.dead); lose(); run(0.6); t("his load falls on the others", a.hp < h and lose() == 0)
	go(); r = rat("glider", m.rects[0].get_center() + Vector2(-m.rects[0].size.x / 2 - 40, 0)); r.aim = Vector2.RIGHT; r.ammo = 1; var inn := false; for i in 80: run(0.02); inn = inn or m.in_wall(r.position)
	t("flies over walls", inn)

func diver() -> void:
	var b: Diver = boss(6); var me: Actor = m.me; run(0.1); t("the pump stands", b.runs() and b.shut and m.rats.has(b.pump)); b.position = Vector2(960, 520); b.phase_t = 99
	var h := b.hp; m.hurt_rat(b, 100, me); t("the suit holds", h - b.hp <= 10.5); t("auto aim leaves him", m.lock(me) == Vector2.ZERO or m.lock(me).distance_to(b.position) > 60); t("nor do bots", m.near_rat(me.position, 400) != b)
	m.hurt_rat(b.pump, 1e6, me); run(0.1); t("no air", b.state == "open" and not b.shut); h = b.hp; m.hurt_rat(b, 100, me); t("open", h - b.hp >= 155); t("aim at him", m.lock(me) != Vector2.ZERO); b.phase_t = 0; run(0.1); t("a new pump", b.runs() and b.state == "walk"); run(0.1); t("shut again", b.shut)
	# anchor
	b = boss(6); me = m.me; me.position = Vector2(800, 520); b.position = Vector2(960, 520); run(0.1); b.at = Vector2(960, 640); b.pattern = 0; b.phase_t = 0; run(0.1); t("aims the anchor", b.state == "wind_anchor" and Feel.danger(m, me.position)); lose(); run(1.4); t("hooks", b.hooked == me and lose() > 5); me.dash_cd = 0; m.dash(me, Vector2.LEFT); run(0.1); t("a dash frees", b.hooked == null and b.state == "walk")
	b.position = Vector2(960, 520); me.position = Vector2(800, 520); me.vel = Vector2.ZERO; b.at = Vector2(960, 640); b.pattern = 0; b.phase_t = 0; run(1.4); t("hooks again", b.hooked == me); for i in 80: if b.state == "drag": run(0.02)
	t("then he slams", b.state == "wind_slam" and b.position.distance_to(me.position) < 90); lose(); run(1.0); t("it lands", lose() > 5)
	b.position = Vector2(960, 520); me.position = Vector2(760, 520); b.at = Vector2(860, 520); b.phase_t = 0; b.pattern = 0; h = b.pump.hp; run(1.3); t("his own anchor hits the pump", b.pump.hp < h * 0.6)
	# flood
	b = boss(6); me = m.me; b.position = Vector2(960, 520); run(0.1); b.pattern = 1; b.phase_t = 0; run(0.1); t("the flood is announced", b.state == "wind_flood" and b.dry.size() >= 2 and Feel.danger(m, me.position)); lose(); run(2.1); t("wet feet", lose() > 5 and b.state == "walk")
	b.pattern = 1; b.phase_t = 0; b.position = Vector2(960, 520); run(0.1); me.position = b.dry[0]; t("dry ground is no danger", not Feel.danger(m, me.position)); lose(); run(2.1); t("dry feet", lose() == 0)
	b = boss(6, true); run(0.1); b.pattern = 1; b.phase_t = 0; run(0.1); var one := b.dry.duplicate(); run(2.2); t("twice when wise", b.state == "wind_flood" and b.dry != one)
	# whirl and steam
	b = boss(6); me = m.me; me.position = Vector2(700, 520); run(0.1); b.pattern = 2; b.phase_t = 0; run(0.1); t("whirl", b.state == "whirl"); me.position = b.mid + Vector2(90, 0); var x: float = me.position.distance_to(b.mid); run(0.6); t("pulls", me.position.distance_to(b.mid) < x - 20); me.position = b.mid; lose(); run(1.5); t("and strikes", lose() > 5)
	b.position = Vector2(960, 520); me.position = Vector2(900, 520); b.phase_t = 0; run(0.1); t("steam when close", b.state == "wind_steam" and Feel.danger(m, me.position)); lose(); run(1.0); t("hot", lose() > 5)
	# the cart follows, and everything ends with him
	b.at = b.position + Vector2(200, 0); b.phase_t = 99; me.position = b.position + Vector2(-300, 0); run(2.0); t("pulls the cart along", b.at.distance_to(b.position) < 190); b.shut = false; b.state = "open"; m.hurt_rat(b, 1e9, me); t("over", m.boss == null and m.rats.is_empty())

func lamps() -> void:
	var b: Lamps = boss(7); var me: Actor = m.me; run(0.1); t("two of them", b.there() and m.rats.has(b.sis) and b.lit == 0 and b.shut); b.phase_t = 99; b.position = Vector2(930, 520); b.sis.position = Vector2(670, 520); var s: Actor = b.sis
	var h := b.hp; m.hurt_rat(b, 100, me); t("too bright", h - b.hp <= 12.5); h = b.hp; m.hurt_rat(s, 100, me); run(0.04); t("she takes it for both", h - b.hp >= 99 and s.hp == Lamps.DEPOT); t("aim at her", m.lock(me).x < me.position.x)
	b.lit = 1; run(0.04); h = b.hp; m.hurt_rat(s, 100, me); run(0.04); t("now she is bright", h - b.hp <= 12.5 and m.lock(me).x > me.position.x)
	# the flame
	b.pattern = 0; b.phase_t = 0; me.position = Vector2(800, 700); m.cats[1].position = Vector2(200, 800); b.position = Vector2(930, 520); s.position = Vector2(670, 520); b.pattern = 0; run(0.04); t("throws the flame", b.state == "wind_toss" and not Feel.danger(m, Vector2(800, 520))); run(2.0); t("he has it", b.lit == 0 and b.state == "walk")
	b.position = Vector2(930, 520); s.position = Vector2(670, 520); b.pattern = 0; b.phase_t = 0; run(0.04); me.position = Vector2(800, 520); lose(); run(1.6); t("caught", b.state == "dark" and b.lit == -1 and lose() == 0); h = b.hp; m.hurt_rat(b, 100, me); m.hurt_rat(s, 100, me); run(0.04); t("both open", h - b.hp >= 315); b.phase_t = 0; run(0.1); t("a new flame", b.lit >= 0 and b.state == "walk")
	# wire
	b.position = Vector2(930, 520); s.position = Vector2(670, 520); me.position = Vector2(800, 520); b.pattern = 1; b.phase_t = 0; run(0.04); t("wire", b.state == "wind_wire" and Feel.danger(m, me.position)); lose(); run(1.2); t("burns", b.state == "wire" and lose() > 5); var a := b.position; run(0.5); t("turns", b.position.distance_to(a) > 15); run(3.0)
	# oil
	b.position = Vector2(930, 520); s.position = Vector2(670, 520); me.position = Vector2(800, 520); b.pattern = 3; b.phase_t = 0; run(0.04); t("oil", b.jars.size() >= 3 and Feel.danger(m, me.position)); lose(); run(1.1); t("lands", lose() > 5 and not b.fires.is_empty()); run(1.0); t("burns on", lose() > 3); run(4.0); t("burns out", b.fires.is_empty())
	# the run
	b = boss(7, true); me = m.me; run(0.1); s = b.sis; b.position = Vector2(930, 520); s.position = Vector2(670, 520); b.pattern = 5; b.phase_t = 0; run(0.04); t("two lanes", b.state == "wind_cross" and b.lanes.size() == 2); me.position = b.lanes[0].a + b.lanes[0].d * 100; t("known", Feel.danger(m, me.position)); lose(); run(1.5); t("run over", lose() > 5); for i in 80: if b.state == "cross": run(0.02)
	t("and back when wise", b.state == "wind_cross"); run(3.0); t("then rest", b.state != "cross" and b.lanes.is_empty())
	# the light
	b.fires.clear(); b.jars.clear(); b.lit = 0; b.state = "walk"; b.position = Vector2(930, 520); s.position = Vector2(670, 520); b.pattern = 7; b.phase_t = 0; run(0.04); t("light", b.state == "wind_flash"); me.position = b.position + Vector2(-110, 0); t("known too", Feel.danger(m, me.position)); lose(); run(1.2); t("blinds", lose() > 5)
	b.state = "walk"; b.pattern = 7; b.phase_t = 0; run(0.04); me.position = b.position + Vector2(-40, 0); t("safe close to him", b.state == "wind_flash" and not Feel.danger(m, me.position)); lose(); run(1.2); t("sees nothing", lose() == 0)
	b.lit = 0; run(0.04); m.hurt_rat(s, 1e8, me); run(0.04); t("over together", m.boss == null and m.rats.is_empty())
