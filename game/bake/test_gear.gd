extends SceneTree
# collars, harpoon, turret, Riftwalker, drops; run like test_save.gd
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func fresh(collar := "", gun := "shotgun") -> void:      # one cat on an empty street
	Save.d.collar = {}; Save.d.gun = {"rook": gun}; if collar: Save.d.collar.rook = collar
	Story.leave(); m.start_run("rook"); while m.cats.size() > 1: m.cats.pop_back().queue_free()
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.queue.clear(); m.queue.append("runner"); m.spawn_t = 999.0; m.me.position = m.start_at; m.me.safe = 0; m.core = ""; m.spell = ""
func rat(kind: String, off: Vector2, hp := 5000.0) -> Actor: var r: Actor = m.spawn(kind, m.me.position + off); r.hp = hp; r.max_hp = hp; r.speed = 0; r.elite = false; return r
func gear(s: float, traps := false) -> void: for i in int(s / 0.02): Gear.step(m, 0.02); if traps: m.tick_traps(0.02)
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Story.pretend(3, 5); var set_all := func(k): for s in Save.d.slots: Save.d.eq.rook[s] = {"set": k, "slot": s, "rar": 0, "lvl": 0}
	# putting on, moving, taking off, saving
	Save.d.collar = {}; Gear.wear("rook", "twin"); Gear.wear("ash", "twin"); t("a collar exists once", Save.d.collar == {"ash": "twin"}); Gear.wear("ash", "bell"); t("one per cat", Save.d.collar == {"ash": "bell"}); Gear.wear("ash", "bell"); t("off", Save.d.collar.is_empty())
	Save.d.collars.erase("ninth"); Save.d.guns.erase("harpoon"); Save.d.traps.erase("turret"); var cf := ConfigFile.new(); Save.write(cf); Save.open(cf); t("older saves catch up", "ninth" in Save.d.collars and "harpoon" in Save.d.guns and "turret" in Save.d.traps); var a0 := str(Save.d); Save.write(cf); Save.open(cf); t("only once", str(Save.d) == a0)
	# collars
	fresh("ninth"); m.hurt_cat(m.me, 9999); t("ninth saves", m.me.hp == 1 and not m.me.down); m.hurt_cat(m.me, 9999); t("ninth safe", not m.me.down); m.me.safe = 0; m.hurt_cat(m.me, 9999); t("ninth once", m.me.down)
	fresh("twin"); var full: int = m.max_traps(); t("twin costs one", m.max_traps(m.me) == full - 1 and m.me.traps == full - 1); m.core = "frost"; m.set_trap(m.me, m.me.position, false); t("twin charges mousetraps", m.traps[0].el == "frost"); m.trap_kind = "glue"; m.set_trap(m.me, m.me.position, false); t("twin charges boards", Arsenal.own[0].el == "frost")
	m.trap_kind = "snap"; var f := rat("runner", Vector2(4, 0)); for i in 80: m.tick_traps(0.02)
	t("a frost mousetrap freezes", Elements.has(f, "frost") or f.slow > 0)
	fresh("blood"); var p0: float = m.power(m.me); m.me.hp = m.me.max_hp * 0.1; t("ribbon +40%", is_equal_approx(m.power(m.me) / p0, 1.4))
	fresh("bell"); m.wave = 11; m.next_wave(); t("bell doubles elites: %d" % m.queue.count("elite"), m.queue.count("elite") == (14 if m.shape == "quiet" else 6))
	fresh("gold"); var got := 0; for i in 100: m.pouch.scrap = 0; m.collect({"node": Node2D.new(), "k": "scrap"}); got += m.pouch.scrap
	t("gold scrap", got == 500); var ar: int = m.me.st.armour; fresh(); t("gold armour", absi(ar - int(m.me.st.armour * 0.75)) <= 1)
	for q in [["", false], ["magnet", true]]: fresh(q[0]); m.drop("scrap", m.me.position + Vector2(150, 0)); m.drops[0].v = Vector2.ZERO; for i in 100: m.tick_drops(0.02)
	t("magnet pulls from 150", m.drops.is_empty()); fresh(); m.drop("scrap", m.me.position + Vector2(150, 0)); m.drops[0].v = Vector2.ZERO; for i in 100: m.tick_drops(0.02)
	t("without it they stay", m.drops.size() == 1)
	# harpoon
	fresh("", "harpoon"); m.me.aim = Vector2.RIGHT; var r := rat("runner", Vector2(180, 0)); m.fire(m.me); gear(0.8); t("pulls small rats: %.0f" % m.dist(r.position, m.me.position), m.dist(r.position, m.me.position) < 45); t("and hurts them", r.hp < 4960 and r.hp > 4500); gear(1); t("rope comes back", Gear.hooks.is_empty())
	fresh("", "harpoon"); m.me.aim = Vector2.RIGHT; r = rat("runner", Vector2(200, 0)); m.set_trap(m.me, m.me.position + Vector2(100, 0), false); m.fire(m.me); gear(0.9, true); t("through a trap: it holds the rat, %.0f" % m.dist(r.position, m.me.position), m.dist(r.position, m.me.position) > 60 and m.dist(r.position, m.me.position) < 130)
	fresh("", "harpoon"); m.me.aim = Vector2.RIGHT; r = rat("brute", Vector2(180, 0)); var at: Vector2 = r.position; m.fire(m.me); gear(0.5); t("brutes stay", r.position == at and m.me.position.distance_to(m.start_at) < 1)
	m.me.cool = 0; m.fire(m.me); gear(0.1); Gear.hooks.append({"p": at, "v": Vector2.RIGHT, "l": 9.0, "by": m.me, "d": 1.0, "r": r, "n": 160.0, "do": "zip"}); gear(0.6); t("pulled over, not into it: %.0f" % m.dist(r.position, m.me.position), m.dist(r.position, m.me.position) > 40 and m.dist(r.position, m.me.position) < 75)
	fresh("", "harpoon"); m.me.aim = Vector2.RIGHT; r = rat("shield", Vector2(150, 0)); r.aim = Vector2.LEFT; m.fire(m.me); gear(0.7); t("shields take a third", r.hp > 4900 and m.dist(r.position, m.me.position) < 45)
	fresh("", "harpoon"); r = rat("runner", Vector2(150, 0)); m.me.aim = Vector2.RIGHT; m.fire(m.me); gear(0.25); r.dead = true; m.rats.erase(r); r.free(); gear(0.6); t("rat gone while on the rope", Gear.hooks.is_empty())
	# turret
	fresh(); Arsenal.step(m, 0.02); m.trap_kind = "turret"; m.me.traps = 2; r = rat("runner", Vector2(100, 0)); m.set_trap(m.me, m.me.position + Vector2(20, 0), false); for i in 100: Arsenal.step(m, 0.02)
	t("turret shoots: %.0f in 2 s" % (5000 - r.hp), r.hp < 4900 and r.hp > 4600); m.set_trap(m.me, m.me.position + Vector2(0, 30), false); t("one per cat", Arsenal.own.size() == 1); for i in 520: Arsenal.step(m, 0.02)
	t("ends after ten seconds", Arsenal.own.is_empty()); m.me.traps = 2; m.set_trap(m.me, m.me.position, false); rat("brute", Vector2(10, 0)); Arsenal.step(m, 0.02); t("brutes smash it", Arsenal.own.is_empty())
	# Riftwalker
	set_all.call("rift"); fresh(); m.core = "fire"; m.spell = "frost"; m.dash(m.me, Vector2.RIGHT); t("dash swaps", m.core == "frost" and m.spell == "fire" and m.me.charged); r = rat("runner", Vector2(60, 0)); Elements.apply(m, r, "frost", m.me, 0.1); t("next hit has full effect", Elements.has(r, "frost") and not m.me.charged)
	var r2 := rat("runner", Vector2(60, 20)); Elements.apply(m, r2, "frost", m.me, 0.1); t("only one hit", not Elements.has(r2, "frost")); m.me.dash_cd = 0; m.spell = ""; m.dash(m.me, Vector2.RIGHT); t("nothing to swap", m.core == "frost" and m.spell == "")
	# drops
	set_all.call("night"); var c := 0; for i in 4000: if Save.loot(5).set == "night": c += 1
	t("your set drops more: %d" % c, c > 2150 and c < 2550); Save.d.spells = false; var no := true; for i in 800: if Save.loot(5).set == "rift": no = false
	t("no Riftwalker before spells", no); Save.d.spells = true
	# critical hits of guns without bullets
	for k in ["railgun", "sprayer", "harpoon"]:
		fresh("", k); m.me.st.crit = 1.0; m.me.st.critd = 0.0; m.me.aim = Vector2.RIGHT; r = rat("runner", Vector2(80, 0)); m.fire(m.me); gear(0.15); var d1 := 5000 - r.hp; fresh("", k); m.me.st.crit = 0.0; m.me.aim = Vector2.RIGHT; r = rat("runner", Vector2(80, 0)); m.fire(m.me); gear(0.15); t("%s crits: %.0f and %.0f" % [k, d1, 5000 - r.hp], is_equal_approx(d1, 2 * (5000 - r.hp)))
	print("gear: ", ok, " fine, ", bad, " failed"); return true
