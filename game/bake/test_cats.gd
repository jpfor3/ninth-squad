extends SceneTree
## Ash fires faster in a crowd, Vesper heals with every kill, everyone else is as before
var ok := 0; var bad := 0
func want(s: String, b: bool) -> void:
	if b: ok += 1
	else: bad += 1; print("FAILED ", s)
func _init() -> void: run.call_deferred()
func run() -> void:
	Save.mute = true; var g = load("res://main.tscn").instantiate(); root.add_child(g); await process_frame
	g.sim = true; g.start_run("ash"); await process_frame
	for r in g.rats.duplicate(): g.rats.erase(r); r.queue_free()
	var ash: Actor = g.cats[0]; var mate: Actor = g.cats[1]
	want("ash alone", is_equal_approx(Skill.pace(g, ash), 1.1)); want("mate", Skill.pace(g, mate) == 1.0)
	var put := func(p: Vector2) -> Actor: var r := Actor.new().setup("trooper", 500, 40, 8); r.position = p; g.world.add_child(r); g.rats.append(r); return r
	var a: Actor = put.call(ash.position + Vector2(100, 0)); var b: Actor = put.call(a.position + Vector2(40, 0)); var far: Actor = put.call(a.position + Vector2(400, 0))
	want("two near", is_equal_approx(Skill.pace(g, ash), 1.1 + 2 * Skill.EACH))
	for i in 30: put.call(ash.position + Vector2(20, 0))
	want("at most", is_equal_approx(Skill.pace(g, ash), 1.1 + Skill.MOST))
	var shoot := func(r: Actor, trap: bool) -> float: ash.hp = 40; g.hurt_rat(r, 9999, ash, Vector2.ZERO, 0, trap); return ash.hp
	want("no healing for ash", shoot.call(a, false) == 40)
	ash.kind = "vesper"; want("a kill heals vesper", shoot.call(b, false) == 40 + Skill.HEAL); want("a trap does not", shoot.call(far, true) == 40)
	ash.hp = ash.max_hp - 1; g.hurt_rat(g.rats[-1], 9999, ash); want("never above full", ash.hp == ash.max_hp)
	ash.kind = "sonjimon"; want("sonjimon always fires faster", Skill.pace(g, ash) == Skill.BUZZ and Skill.BUZZ > 1.2)
	ash.ammo = 0; ash.reload = 0; g.start_reload(ash); var quick := ash.reload; ash.kind = "rook"; ash.reload = 0; g.start_reload(ash); want("and reloads faster", is_equal_approx(quick * Skill.BUZZ, ash.reload))
	want("and is the fastest cat", Save.HEROES.keys().all(func(h): return h == "sonjimon" or Save.HEROES[h].speed < Save.HEROES.sonjimon.speed))
	print("%d fine, %d FAILED" % [ok, bad]); quit()
