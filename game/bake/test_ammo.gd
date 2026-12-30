extends SceneTree
# every shot has its picture; run like test_save.gd
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Story.pretend(5, 5); Save.d.heroes = Save.HEROES.keys(); Save.d.own = Save.HEROES.keys()
	for f in Ammo.LOOK.values() + Ammo.TAIL.keys() + ["am_rocket_small", "am_flame_0", "am_flame_1", "am_acid", "am_cure", "am_hook_sunday"]: t("picture " + f, Art.man.has(f))
	for k in Ammo.LOOK:
		var h: String = Arsenal.GUNS[k].get("own", "rook"); m.start_run(h); m.arm(m.me, k); t("holds " + k, m.me.gun == k); m.me.aim = Vector2.RIGHT; m.me.cool = 0; m.bullets.clear(); m.fire(m.me); t("fires " + k, not m.bullets.is_empty())
		for b in m.bullets: t("%s looks like %s" % [k, Ammo.look(b)], Ammo.look(b) == Ammo.LOOK[k])
	for q in [["throw", "pellet", "am_slug"], ["nine", "pellet", "am_nine_big"], ["split", "rocket", "am_rocket_eleven"]]: t(q[0], Ammo.look({"k": q[1], "by": m.me, "sig": q[0]}) == q[2])
	# a rat's shot, also when the rat is gone; a cat that has changed its gun
	for q in [["trooper", "am_scrap"], ["sniper", "am_needle"]]: var r: Actor = m.spawn(q[0], Vector2(500, 500)); var b := {"k": "rat", "by": r}; t(q[0], Ammo.look(b) == q[1]); m.rats.erase(r); r.free(); t(q[0] + " gone", Ammo.look(b) == "am_scrap")
	m.start_run("rook")
	for g in Arsenal.common(): m.arm(m.me, g); t("pellet with " + g, Ammo.TAIL.has(Ammo.look({"k": "pellet", "by": m.me})))
	print("ammo: ", ok, " fine, ", bad, " failed"); return true
