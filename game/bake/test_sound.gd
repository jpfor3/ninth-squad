extends SceneTree
# music and sounds: every sound that is played exists, the right track plays, drums follow the rats, both switches; run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func run(s: float) -> void: for i in int(s / 0.05): Sound.step(m, 0.05)
func names() -> Dictionary:      # every "…" inside play(…) or snd(…)
	var out := {}; var re := RegEx.create_from_string("(?:play|snd)\\((?:g, )?\"(\\w+)\"[,)]")
	for dir in ["res://", "res://content/"]:
		for f in DirAccess.get_files_at(dir): if f.ends_with(".gd"): for q in re.search_all(FileAccess.get_file_as_string(dir + f)): out[q.get_string(1)] = f
	return out
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Twist.force = "none"; m.music_on = true; m.sound_on = true
	m.start_run("rook"); var all := names(); t("found the sounds", all.size() > 25); for k in all: t("sound %s in %s" % [k, all[k]], m.sounds.has(k) and m.sounds[k] != null)
	for k in Sound.LIST: t("%s is used" % k, all.has(k) or k in ["smg", "night_shift", "hit", "crit"]); t("%s is short" % k, m.sounds[k].get_length() < 4)
	for k in Arsenal.GUNS: if Arsenal.GUNS[k].has("own"): t("own sound " + k, k in Sound.LIST)
	for k in ["station"] + Sound.STREET + ["boss_foreman", "boss_colossus", "boss_brood", "boss_king", "boss_conductor"]:
		var a := Sound.file(k); var b := Sound.file(k + "_drive"); t("track " + k, a != null and a.stereo and a.get_length() > 25); t("loops whole " + k, a.loop_end > 25 * a.mix_rate and a.format == AudioStreamWAV.FORMAT_QOA)
		t("drums " + k, (b != null) == (k in Sound.STREET)); if b: t("same length " + k, b.loop_end == a.loop_end)
	m.state = "title"; run(2); t("station at the title", Sound.now == "station" and Sound.decks.size() == 1)
	for i in 5:
		m.start_run("rook"); m.load_map(i); for r in m.rats: r.queue_free()
		m.rats.clear(); m.boss = null; run(3); t("street %d" % i, Sound.now == Sound.STREET[i] and Sound.decks.size() == 1 and Sound.decks[0].all.size() == 2); t("no rats, no drums", Sound.drums == 0)
		for j in 12: m.spawn("runner", Vector2(500, 500))
		run(3); t("drums", Sound.drums == 1.0 and absf(Sound.decks[0].all[1].volume_db - Sound.LOUD) < 0.2)
		m.state = "break"; run(4); t("break is calm", Sound.drums == 0 and Sound.now == Sound.STREET[i])
	for b in [Boss.new(), Colossus.new(), Brood.new(), King.new(), Conductor.new()]:
		m.start_run("rook"); b.start(1.0); m.put_boss(b); run(2); t("boss " + b.kind, Sound.now == "boss_" + b.kind and Sound.decks.size() == 1 and Sound.decks[0].all.size() == 1); b.dead = true; run(2); t("and back", Sound.now in Sound.STREET); b.dead = false
	m.paused = true; run(2); t("quieter in the pause", absf(Sound.decks[0].v - 0.4) < 0.01); m.paused = false
	m.state = "over"; run(1.5); t("silence for the jingle", Sound.now == "" and Sound.decks.is_empty()); run(4); t("then the station", Sound.now == "station")
	m.music_on = false; run(2); t("music off", Sound.decks.is_empty()); m.sound_on = false; m.last_play.clear(); m.play("won"); t("sounds off", not m.last_play.has("won")); m.sound_on = true; m.play("won"); t("sounds on", m.last_play.has("won")); m.music_on = true; run(1); t("music on again", Sound.now == "station" and Sound.decks.size() == 1)
	print("%d fine, %d FAILED" % [ok, bad]); quit(); return true
