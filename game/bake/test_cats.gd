extends SceneTree
## Ash fires faster in a crowd, Vesper's hits spoil the aim around them, everyone else is as before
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
	for r in [a, b, far]: r.state = "aim"; r.t = 0.5; r.slow = 0
	g.hurt_rat(a, 1, ash); want("ash does not spoil aim", a.state == "aim")
	ash.kind = "vesper"; g.hurt_rat(a, 1, ash, Vector2.ZERO, 0, true); want("traps do not", a.state == "aim")
	g.hurt_rat(a, 1, ash); want("hit and neighbour", a.state == "" and b.state == "" and a.slow > 1 and b.slow > 1); want("far one still aims", far.state == "aim" and far.slow <= 0)
	a.state = "aim"; g.hurt_rat(a, 1, ash); want("not again at once", a.state == "aim")
	print("%d fine, %d FAILED" % [ok, bad]); quit()
