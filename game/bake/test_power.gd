extends SceneTree
# how many pictures a second are wanted when, and the switch: content/power.gd
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func _process(_d: float) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"; Power.saving = false; var still := -Power.AWAKE * 9
	Power.touched = still; m.state = "title"; t("menu rests", Power.wanted(m) == 30)
	m.hud._input(InputEventScreenTouch.new()); t("awake under a finger", Power.wanted(m) == 0)
	m.start_run("rook"); Power.touched = still; t("fight", m.state == "play" and Power.wanted(m) == 0); m.paused = true; t("pause", Power.wanted(m) == 15); m.paused = false
	m.hud.toggle_saver(); t("saver", Power.saving and Power.wanted(m) == 30); Team.stage = "fight"; t("together", Power.wanted(m) == 60); Power.saving = false; t("together without the saver", Power.wanted(m) == 0); Power.saving = true; Team.stage = ""
	m.hud.toggle_saver(); t("saver off", not Power.saving and Power.wanted(m) == 0)
	m.sim = true; var was := Engine.max_fps; Power.step(m); t("bots are not held back", Engine.max_fps == was)
	Power.stale = false; Power.due("playfalse", 1000); t("panels rest", not Power.due("playfalse", 1016) and Power.due("playfalse", 1033)); Power.stale = true; t("a finger shows at once", Power.due("playfalse", 1040)); t("another page at once", Power.due("playtrue", 1041) and Power.due("playtrue", 1042) and Power.due("playfalse", 1043))
	print("power: %d fine, %d failed" % [ok, bad]); quit(); return true
