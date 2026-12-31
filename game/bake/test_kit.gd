extends SceneTree
# trap, core and spell of each cat: choosing, saving, older saves, codes, and what the guns and traps of each cat do; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func fresh() -> void:
	Story.leave(); Story.pretend(3, 5); Save.d.pair = ["rook", "boulder"]; Save.d.kit = {}; Save.d.trap = "snap"; Save.d.core = "fire"; Save.d.spell = "storm"
	for k in ["glue", "shock"]: if k not in Save.d.traps: Save.d.traps.append(k)
	for k in ["fire", "frost", "storm", "venom"]: if k not in Save.d.els: Save.d.els.append(k)
	Save.d.spells = true; Station.who = "rook"
func pick(h: String, l: String, k: String) -> void: Station.who = h; Station.list = l; Station.equip(m, k)
func clean() -> void:
	for r in m.rats: r.queue_free()
	m.rats.clear(); m.queue.clear(); m.queue.append("runner"); m.bullets.clear(); m.boss = null; m.spawn_t = 1e9
	for c in m.cats: c.bot = false; c.safe = 1e9
func rat(p: Vector2) -> Actor: var r: Actor = m.spawn("trooper", p); r.traits = []; r.hp = 1e5; r.max_hp = 1e5; r.stun = 99; return r
func mission() -> void: Story.begin(m, 1, 0); m.state = "play"; clean()
func run(s: float) -> void: for i in int(s / 0.02): if m.state == "play": m.step(0.02)
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"
	choosing(); saving(); fighting(); crates(); watch()
	print("kit: %d fine, %d failed" % [ok, bad]); quit(); return true
func choosing() -> void:
	fresh(); t("everybody starts with the old choice", Save.HEROES.keys().all(func(h): return Save.kit(h, "trap") == "snap" and Save.kit(h, "core") == "fire" and Save.kit(h, "spell") == "storm"))
	pick("boulder", "trap", "glue"); pick("boulder", "core", "frost"); pick("boulder", "spell", "venom")
	t("Boulder has his", Save.kit("boulder", "trap") == "glue" and Save.kit("boulder", "core") == "frost" and Save.kit("boulder", "spell") == "venom")
	t("nobody else changes", Save.HEROES.keys().all(func(h): return h == "boulder" or Save.kit(h, "trap") == "snap" and Save.kit(h, "core") == "fire" and Save.kit(h, "spell") == "storm"))
	Save.d.kit.boulder.trap = "nonsense"; t("an unknown trap is ignored", Save.kit("boulder", "trap") == "snap")
func saving() -> void:
	fresh(); pick("boulder", "core", "frost"); pick("ash", "trap", "glue"); var had: Dictionary = Save.d.kit.duplicate(true)
	var cf := ConfigFile.new(); Save.write(cf); var c2 := ConfigFile.new(); c2.parse(cf.encode_to_text()); Save.open(c2); t("kept in the save %s" % str(Save.d.kit), Save.d.kit == had and had.size() == 2)
	var q := Backup.open(Backup.make(m), m); t("kept in a code %s" % str(q.get("d", {}).get("kit")), q.get("d", {}).get("kit") == had)
	var o: Dictionary = Backup.value("kit", {"rook": {"trap": "bomb!", "core": "frost"}, "nobody": {"core": "fire"}, "ash": 5, "flint": {}}, {}, m); t("a forged code: only what exists %s" % str(o), o == {"rook": {"core": "frost"}})
	var old: Dictionary = Save.d.duplicate(true); old.erase("kit"); var c3 := ConfigFile.new(); c3.set_value("story", "data", old); Save.open(c3); t("older saves open", Save.d.kit.is_empty() and Save.kit("ash", "core") == "fire" and Save.kit("ash", "trap") == "snap")
func fighting() -> void:
	fresh(); pick("boulder", "trap", "glue"); pick("boulder", "core", "frost"); pick("boulder", "spell", "venom"); mission(); var a: Actor = m.cats[0]; var b: Actor = m.cats[1]
	t("each cat its own", [a.kind, a.core, a.spell, a.trap_kind, b.kind, b.core, b.spell, b.trap_kind] == ["rook", "fire", "storm", "snap", "boulder", "frost", "venom", "glue"]); t("the screen shows mine", m.core == "fire" and m.spell == "storm" and m.trap_kind == "snap")
	t("charges by kind", m.max_traps(b) - m.max_traps(a) == Arsenal.TRAPS.glue.charges - Arsenal.TRAPS.snap.charges + Skill.traps(b) - Skill.traps(a))
	a.position = m.start_at; b.position = m.start_at + Vector2(0, 60); a.traps = 3; b.traps = 3; m.traps.clear(); Arsenal.own.clear(); m.set_trap(a, a.position, false); m.set_trap(b, b.position, false); t("a mousetrap and glue", m.traps.size() == 1 and m.traps[0].by == a and Arsenal.own.size() == 1 and Arsenal.own[0].kind == "glue" and Arsenal.own[0].by == b)
	for q in [[a, "fire"], [b, "frost"]]:
		for g in ["shotgun", "nailer", "railgun", "launcher"]:
			clean(); Elements.reset(m); m.pools.clear(); m.arm(q[0], g); var c: Actor = q[0]; var r := rat(c.position + Vector2(70, 0)); c.aim = Vector2.RIGHT; c.cool = 0; c.over = 9.0
			m.fire(c); for i in 40: m.tick_bullets(0.02) if m.has_method("tick_bullets") else m.step(0.02)
			var i := Elements.info(r); var other: String = "frost" if q[1] == "fire" else "fire"
			t("%s with %s: %s" % [c.kind, g, [i.b, i.s]], (i.b.has(q[1]) or i.s.has(q[1])) and not i.b.has(other) and not i.s.has(other))
	clean(); m.spell_cd = 0; b.spell_t = 0; Elements.zones.clear(); m.cast(a); t("Rook casts storm", Elements.zones[-1].el == "storm"); m.spell_cd = 0; m.cast(b); t("Boulder would cast venom", Elements.zones[-1].el == "venom")
	fresh(); pick("boulder", "core", "frost"); pick("boulder", "trap", "glue"); Save.d.pair = ["boulder", "rook"]; mission(); t("a swap of leaders takes the kit along", m.me.kind == "boulder" and m.core == "frost" and m.trap_kind == "glue" and m.cats[1].core == "fire" and m.cats[1].trap_kind == "snap")
	Save.d.spells = false; mission(); t("no spells before they are unlocked", m.spell == "" and m.cats.all(func(c): return c.spell == ""))
	fresh(); Save.d.core = ""; mission(); m.drop("fire", m.me.position); m.collect(m.drops[-1]); t("a found fire core is for all who have none", m.cats.all(func(c): return c.core == "fire") and m.core == "fire")
	fresh(); pick("boulder", "core", "frost"); mission(); m.me.st.two = ["rift"]; Gear.swap(m, m.me); t("Riftwalker swaps his own", m.me.core == "storm" and m.me.spell == "fire" and m.cats[1].core == "frost" and m.cats[1].spell == "storm")
func crates() -> void:
	fresh(); mission(); m.crate = {"core": "venom", "trap": "glue", "spell": "frost"}; for k in ["core", "trap", "spell"]: m.take(k)
	t("a crate in the story is for you", m.me.core == "venom" and m.me.trap_kind == "glue" and m.me.spell == "frost"); t("your partner keeps his", m.cats[1].core == "fire" and m.cats[1].trap_kind == "snap" and m.cats[1].spell == "storm"); t("the choice at home stays", Save.kit("rook", "core") == "fire")
func watch() -> void:
	fresh(); pick("boulder", "core", "frost"); Story.leave(); m.mode = ""; m.start_run("rook"); t("the Long Watch starts empty", m.cats.all(func(c): return c.core == "" and c.spell == "" and c.trap_kind == "snap"))
	m.crate = {"core": "venom", "trap": "glue", "spell": "frost"}; for k in ["core", "trap", "spell"]: m.take(k)
	t("there the squad shares", m.cats.all(func(c): return c.core == "venom" and c.trap_kind == "glue" and c.spell == "frost"))
