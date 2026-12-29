extends SceneTree
# the practice round: every step can be finished, nobody falls, nothing is kept, where it leads; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func run(s: float) -> void: for i in int(s / 0.02): if m.state == "play": m.step(0.02)
func clear() -> void: for r in m.rats.duplicate(): m.kill(r, m.me, false)
func ready(k: String) -> void:
	run(2.6); t("step " + k, Drill.key() == k and m.hud.lesson() == k); for i in 6: t("button %s at %s" % [Drill.STEPS[i][0], k], Drill.hides(Drill.STEPS[i][0]) == (i > Drill.at))
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"
	for map_try in 3:
		Save.d = Save.fresh(); t("new player", Drill.first()); var had := str(Save.d.bank) + str(Save.d.stash); m.state = "title"; m.hud.touch = map_try == 1; Drill.begin(m); t("alone, on", Drill.on() and m.cats.size() == 1 and m.state == "play")
		t("all hidden", Drill.hides("gun") and Drill.hides("move")); ready("move"); t("circle in reach", m.dist(Drill.spot, m.me.position) > 100 and m.dist(Drill.spot, m.me.position) < 320 and not m.solid(Drill.spot, 10) and Story.aim_for(m) == Drill.spot)
		m.me.position = Drill.spot; ready("gun"); t("three", m.rats.size() == 3); clear()
		ready("dash"); t("around", m.rats.size() == 8); clear(); run(1); t("not without a dash", Drill.key() == "dash" and m.rats.size() > 0); m.dash(m.me, Vector2.RIGHT); clear()
		ready("trap"); t("one shield", m.rats.size() == 1 and m.rats[0].kind == "shield"); clear(); run(0.5); t("another one", m.rats.size() == 1); m.set_trap(m.me, m.me.position, false); m.me.position += Vector2(-60, 0); for i in 20: if Drill.at == 3 and m.rats: m.rats[0].position = m.traps[0].p if m.traps else m.rats[0].position; run(0.3)
		t("the trap kills him", Drill.at == 4 or m.rats.is_empty()); clear(); ready("spell"); t("fire", m.spell == "fire" and m.rats.size() == 9); m.cast(m.me); t("cast", m.did.has("spell")); clear()
		ready("ult"); t("ready", m.me.ult >= 1 and m.rats.size() == 16); m.ultimate(m.me); clear(); run(4)
		t("on to the first mission", m.state == "talk" and not Drill.on() and Station.ch == 0 and Station.mi == 0); t("nothing kept", str(Save.d.bank) + str(Save.d.stash) == had and Save.d.done.is_empty()); t("learned", "trap" in Save.d.taught and "drill" in Save.d.taught and not Drill.first())
		Story.begin(m, 0, 0); run(1); t("no spell left over", m.spell == "" and not Drill.hides("ult") and m.hud.lesson() == "" and m.rats.size() + m.queue.size() > 0); m.hud.leave()
	# standing still for a minute: safe, and still at a step
	Save.d = Save.fresh(); Drill.begin(m); run(2.6); m.me.position = Drill.spot; run(60); t("cannot fall", m.state == "play" and not m.me.down and m.me.hp > 0 and Drill.on())
	m.hud.leave(); t("leave goes on", m.state == "talk")
	Save.d = Save.fresh(); Drill.begin(m); run(1); Drill.close(m); t("skip", m.state == "talk" and "move" not in Save.d.taught and not Drill.first())
	Story.pretend(2, 0); Drill.begin(m); run(2.6); t("again later", Drill.key() == "move" and m.cats[0].kind == "rook"); Drill.close(m); t("then the title", m.state == "title" and Save.d.done.size() == 12)
	print("%d fine, %d FAILED" % [ok, bad]); quit(); return true
