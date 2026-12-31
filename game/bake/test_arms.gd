extends SceneTree
# flare gun, saw thrower, fan, music box; run like test_save.gd
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func fresh(gun := "shotgun", trap := "snap") -> void:      # one cat on an empty street
	Save.d.collar = {}; Save.d.gun = {"rook": gun}; Story.leave(); m.start_run("rook"); while m.cats.size() > 1: m.cats.pop_back().queue_free()
	clean(); m.queue.append("runner"); m.spawn_t = 999.0; m.me.position = m.start_at; m.me.safe = 0; m.me.st.crit = 0.0; m.core = ""; m.spell = ""; m.trap_kind = trap; m.me.traps = 3; m.me.aim = Vector2.RIGHT; Arsenal.reset(m)
func clean() -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.queue.clear(); m.bullets.clear()
func rat(kind: String, off: Vector2, hp := 5000.0) -> Actor: var r: Actor = m.spawn(kind, m.me.position + off); r.hp = hp; r.max_hp = hp; r.speed = 0; r.elite = false; r.traits = []; return r
func run(s: float, move := false) -> void: for i in int(s / 0.02): Arsenal.step(m, 0.02); if move: for r in m.rats.duplicate(): m.tick_rat(r, 0.02)
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"; Story.pretend(4, 5)
	for k in ["flare", "saws"]:
		var u: Dictionary = Arsenal.GUNS[k]; t(k + " text", u.text.length() <= 38); t(k + " pictures", Art.uim.has(u.icon) and Art.man.has(u.art)); t(k + " unlocked by the story", k in Save.d.guns or Story.CH.any(func(c): return c.missions.any(func(q): return ["gun", k] in q.opens))); t(k + " in the crate", k in Arsenal.GUN_ORDER)
	guns(); traps(); print("arms: %d fine, %d FAILED" % [ok, bad]); quit(); return true
func guns() -> void:
	fresh("flare"); var a := rat("runner", Vector2(120, 0)); var b := rat("runner", Vector2(145, 0)); var c := rat("runner", Vector2(120, 110)); m.fire(m.me); run(0.5)
	t("flare hits: %.0f" % (5000 - a.hp), a.hp < 4960 and b.hp == 5000); t("lights the neighbours", Arms.glow(a) == 1.3 and Arms.glow(b) == 1.3 and Arms.glow(c) == 1.0)
	var x: float = a.hp; var y: float = c.hp; m.hurt_rat(a, 100, m.me); m.hurt_rat(c, 100, m.me); t("30%% more: %.0f %.0f" % [x - a.hp, y - c.hp], is_equal_approx((x - a.hp) / (y - c.hp), 1.3)); run(5.2); t("goes out", Arms.lit.is_empty())
	fresh("flare"); a = rat("runner", Vector2(60, 0)); m.fire(m.me); run(0.3); m.rats.erase(a); a.free(); run(0.1); t("rat gone while lit", Arms.lit.is_empty())
	fresh("flare"); m.fire(m.me); run(0.8); t("a miss ends", Arms.flares.is_empty()); m.core = "frost"; a = rat("runner", Vector2(80, 0)); m.me.cool = 0; m.fire(m.me); run(0.3); t("carries the core", a.slow > 0)
	fresh("saws"); var l := range(6).map(func(i): return rat("runner", Vector2(90 + 45 * i, 30 * (i % 2)))); m.fire(m.me); run(1.5)
	var hit := l.filter(func(r): return r.hp < 5000); t("blade hits four rats: %s" % [l.map(func(r): return int(5000 - r.hp))], hit.size() == 4); t("a blade ends", Arms.blades.is_empty())
	fresh("saws"); a = rat("runner", Vector2(90, 0)); m.fire(m.me); run(1.0); t("one rat, one hit: %.0f" % (5000 - a.hp), a.hp < 4955 and a.hp > 4900)
	fresh("saws"); a = rat("shield", Vector2(90, 0)); a.aim = Vector2.LEFT; m.fire(m.me); run(0.5); t("shields take a third: %.0f" % (5000 - a.hp), a.hp > 4970 and a.hp < 5000)
	fresh("saws"); m.me.position = Vector2(60, m.start_at.y); a = rat("runner", Vector2(40, 0)); Arms.blades.append({"p": m.me.position + Vector2(-10, -14), "v": Vector2(-520, 0), "l": 300.0, "by": m.me, "d": 50.0, "n": 3, "seen": [a.get_instance_id()], "a": 0.0}); run(0.6); t("comes back from a wall: %.0f" % (5000 - a.hp), a.hp < 5000)
	fresh("saws"); m.fire(m.me); m.me.gun = "flare"; run(0.1); m.wave += 1; run(0.02); t("a new wave starts empty", Arms.blades.is_empty())
func traps() -> void: pass
