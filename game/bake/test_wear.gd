extends SceneTree
# worn equipment: every cat, set, slot, pose and gun has its picture, the switch, old saves, nothing in a fight changes; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func full(k: String) -> Dictionary: return {"head": k, "body": k, "paws": k, "feet": k}
## does this drawing change when the slot is worn, and is every number in it a text
func has(a: Array, slot: String, k: String) -> bool:
	var size: int = Wear.read().t.size(); var found := false
	for q in a:
		if not q is Array: if int(q) < 0 or int(q) >= size: return false
		if q is Array and q[0] == slot:
			for s in q[1]: if int(q[1][s]) >= size: return false
			if q[1].has(k) and int(q[1][k]) >= 0: found = true
	return found
func clear(im: Image, r: Rect2i) -> bool: return not im.get_region(r).get_used_rect().has_area()
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"; var cats: Array = Save.HEROES.keys(); var sets: Array = Save.SETS.keys(); var b := Wear.read()
	# every piece of the drawing is there
	for h in cats:
		t(h + " seven poses", b.cats[h].fight.size() == 7)
		for k in sets:
			for i in 7: for s in ["head", "body", "feet"]: t("%s %s %s pose %d" % [h, k, s, i], has(b.cats[h].fight[i], s, k))
			for s in Save.SLOTS: t("%s %s %s portrait" % [h, k, s], has(b.cats[h].art, s, k))
		for k in Gear.COLLARS: t("%s collar %s" % [h, k], has(b.cats[h].art, "collar", k) and has(b.cats[h].fight[0], "collar", k))
	for g in Arsenal.GUNS:
		var a: String = Arsenal.GUNS[g].art; var f: Array = Art.man[a]; t("gun " + a, b.guns.has(a) and f[2] == b.guns[a][0] * 3 and f[3] == 126 and f[4] == b.guns[a][1] and f[5] == 21)
		for k in sets: t("glove %s %s" % [a, k], has(b.guns[a][3], "paws", k)); if k in Wear.SLEEVES: t("sleeve %s %s" % [a, k], has(b.guns[a][3], "body", k))
	# drawn: seven cats with room around them, feet on the same line as without
	for h in cats:
		var low: int = Wear.draw_fight(h, {}).get_region(Rect2i(0, 0, 210, 216)).get_used_rect().end.y
		for k in sets:
			var im := Wear.draw_fight(h, full(k)); t("%s %s size" % [h, k], im != null and im.get_size() == Vector2i(1470, 216)); if im == null: continue
			for i in 7:
				var r := im.get_region(Rect2i(i * 210, 0, 210, 216)).get_used_rect(); t("%s %s pose %d is a cat: %s" % [h, k, i, r], r.size.y > 150 and r.size.x > 110 and r.position.y > 0)
				t("%s %s pose %d stands on the ground: %d, %d" % [h, k, i, r.end.y, low], absi(r.end.y - low) <= 4); t("%s %s pose %d stays in its frame" % [h, k, i], clear(im, Rect2i(i * 210, 0, 1, 216)) and clear(im, Rect2i(i * 210 + 209, 0, 1, 216)))
	t("portrait", Wear.draw_big("ash", full("rift")).get_size() == Vector2i(564, 564))
	# without a screen (bots) nothing is drawn and no dice are thrown
	Story.pretend(3, 5); Story.leave(); for s in Save.SLOTS: Save.d.eq.rook[s] = {"set": "storm", "slot": s, "rar": 1, "lvl": 0}
	Save.d.collar = {"rook": "bell"}; seed(7); var c := Save.build("rook"); var dice := randi(); seed(7); t("no dice", dice == randi()); t("bots see nothing", c.skin == "" and Wear.made.is_empty())
	t("the look is small and plain", c.look == {"head": "storm", "body": "storm", "paws": "storm", "feet": "storm", "collar": "bell"} and JSON.parse_string(JSON.stringify(c.look)) == c.look); c.free()
	# in the fight
	Wear.force = true; m.mode = ""; m.start_run("rook"); c = m.me; t("dressed", c.skin != "" and Art.man.has(c.skin + "_1") and Art.man.has(c.skin + "_w5")); t("gloves on the gun", c.arm.texture == Art.get_tex(Wear.gun_skin("rook_gun", c.look)) and Wear.gun_skin("rook_gun", c.look) != "rook_gun")
	c.vel = Vector2(100, 0); var seen := {}; for i in 40: c.animate(0.05); seen[c.body.texture] = true
	t("walks in all poses", seen.size() == 6); c.vel = Vector2.ZERO; c.animate(0.05); t("stands", c.body.texture == Art.get_tex(c.skin + "_1")); c.down = true; for i in 40: c.animate(0.05)
	t("lies down", absf(c.body.rotation) > 1.3 and c.body.texture == Art.get_tex(c.skin + "_1")); c.down = false; c.flash = 1; c.animate(0.01); t("flashes", c.body.modulate.r > 2); c.flash = 0
	c.st.four = ["runner"]; c.dash_cd = 0; m.dash(c, Vector2.RIGHT); t("the decoy looks the same", m.decoys.size() == 1 and m.decoys[0].skin == c.skin); m.decoys[0].animate(0.02)
	var was := c.arm.texture; m.arm(c, "smg"); t("another gun, same gloves", c.arm.texture != was and c.arm.texture == Art.get_tex(Wear.gun_skin("hand_smg", c.look)))
	# the switch
	var all := c.skin; Wear.turn(m); t("no helmet", Wear.mode() == 1 and c.skin != all and "storm" in c.skin and not Wear.seen(c.look).has("head")); Wear.turn(m); t("hidden", c.skin == "" and Wear.seen(c.look).is_empty() and c.arm.texture == Art.get_tex("hand_smg")); c.animate(0.02); t("the old picture", c.body.texture == Art.get_tex("rook_1")); Wear.turn(m); t("shown again", c.skin == all)
	t("the look itself never changes", c.look.size() == 5)
	for i in 14: Wear.skin("ash", {"head": sets[i % 8], "body": sets[i / 8]}); Wear.dress(c)
	t("not too many pictures", Wear.made.size() <= Wear.KEEP); c.animate(0.02); t("what is worn stays", Art.man.has(c.skin + "_1"))
	t("trying on", Wear.trying("rook", {"set": "night", "slot": "head"}).head == "night" and Wear.of("rook").head == "storm")
	Watch.lent = true; t("the Night Order shows no own armour", Wear.of("rook").is_empty()); Watch.lent = false
	# saves
	Save.d.show = 1; var cf := ConfigFile.new(); Save.write(cf); Save.open(cf); t("saved", Save.d.show == 1); var old: Dictionary = Save.d.duplicate(true); old.erase("show"); cf.set_value("story", "data", old); Save.open(cf); t("an old save shows it", Save.d.show == 0 and Save.d.eq.rook.size() == 4)
	old["show"] = 99; cf.set_value("story", "data", old); Save.open(cf); t("nonsense in the save", Wear.mode() == 2); Wear.turn(m); t("and back", Save.d.show == 0)
	print("fine: %d, wrong: %d" % [ok, bad]); quit(); return true
