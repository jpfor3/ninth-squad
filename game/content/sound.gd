class_name Sound
## Which music plays when. Every track is two loops of the same length: "base" always plays, "_drive" (the drums) gets louder with the rats.
## The music comes from bake/sound/music.mjs, the sounds from bake/sound/sfx.mjs.
const LIST := ["pistols", "smg", "nailer", "sprayer", "railgun", "harpoon", "siren", "last_word", "eleven_days", "slow_sunday", "night_shift", "house_call", "number_nine", "cold_case", "hit", "crit", "warn", "boss_down", "train", "strike", "boss_in", "won", "lost", "fuse", "lever", "crossing", "freight", "current", "gate", "spikes", "flute", "flute_off", "drum", "drum_roll"]
const TUNED := ["won", "lost", "boss_in", "train", "crossing", "freight", "flute"]      # always at their own pitch
const STREET := ["street", "yard", "harbour", "citadel", "line"]
const LOUD := -13.0
const LOUD_PHONE := -6.0      # a small speaker swallows most of it, see bake/sound/phone.mjs
const CROWD := 10.0        # this many rats bring the drums to full
const WAIT := 3.4          # the last jingle has the room to itself
static var decks: Array[Dictionary] = []      # the last one is playing, the others fade out
static var loud := LOUD
static var session := -1      # what the iPhone was told, see shell.html
static var now := ""
static var drums := 0.0
static var ended := 0.0
static func reset() -> void: decks.clear(); now = ""; drums = 0; ended = 0
## the track for this moment, "" for silence
static func want(g) -> String:
	if g.state in ["title", "home", "talk"]: return "station"
	if g.state in ["won", "over", "after"]: return "" if ended < WAIT else "station"
	if g.state == "play" and is_instance_valid(g.boss) and not g.boss.dead: return "boss_" + g.boss.kind
	return STREET[g.here]
static func crowd(g) -> float: return clampf(0.35 + 0.65 * g.rats.size() / CROWD, 0, 1) if g.state == "play" and g.rats else 0.0
static func file(n: String) -> AudioStreamWAV:
	var p := "res://sfx/music/%s.wav" % n
	if not ResourceLoader.exists(p): return null
	var s: AudioStreamWAV = load(p); s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = roundi(s.get_length() * s.mix_rate); return s
## The browser holds every track unpacked, about 13 MB each, and the engine never lets go of one. A track that comes back is a new one for it, so
## without this each way to a mission and back left 39 MB behind, until the phone closed the page. nsTunes: see page/finish.py
static func forget(s: AudioStream) -> void:
	if OS.has_feature("web"): JavaScriptBridge.eval("nsTunes.removeStream('%d')" % s.get_instance_id(), true)
static func put(g, n: String) -> void:
	now = n; if n == "": return
	for d in decks: if d.k == n: decks.erase(d); decks.append(d); return      # still fading: take it back
	var d := {"k": n, "v": 0.0, "all": []}
	for q in [n, n + "_drive"]:
		var s := file(q); if s == null: continue
		var p := AudioStreamPlayer.new(); p.stream = s; p.volume_db = -60; g.add_child(p); d.all.append(p)
	if OS.has_feature("web"):      # load both first, so that they start in the same moment
		for p in d.all: if not AudioServer.is_stream_registered_as_sample(p.stream): AudioServer.register_stream_as_sample(p.stream)
	for p in d.all: p.play()
	decks.append(d)
static func step(g, dt: float) -> void:
	if g.sim: return
	ended = ended + dt if g.state in ["won", "over", "after"] else 0.0
	if session != int(g.music_on):
		session = int(g.music_on); loud = LOUD_PHONE if DisplayServer.is_touchscreen_available() else LOUD
		if OS.has_feature("web"): JavaScriptBridge.eval("window.nsSession&&nsSession(%d)" % session, true)
	var n := want(g) if g.music_on else ""
	if n and not ResourceLoader.exists("res://sfx/music/%s.wav" % n): n = "street"      # still on its way
	if n != now: put(g, n)
	drums = move_toward(drums, crowd(g), dt * (0.8 if crowd(g) > drums else 0.4))
	for d in decks.duplicate():
		var on: bool = d.k == now; d.v = move_toward(d.v, (0.4 if g.paused and g.state == "play" else 1.0) if on else 0.0, dt / (0.5 if on else 0.9))
		if d.v <= 0 and not on:
			for p in d.all: p.stop(); forget(p.stream); p.queue_free()
			decks.erase(d); continue
		for i in d.all.size():
			var db := maxf(-60, loud + linear_to_db(maxf(0.0001, d.v * (1.0 if i == 0 else drums))))
			if absf(d.all[i].volume_db - db) > 0.1: d.all[i].volume_db = db
