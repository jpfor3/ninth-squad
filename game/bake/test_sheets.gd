extends SceneTree
# the memory of pictures and music stays small (content of sheets/, art.gd, bake/pack.sh): phones close a page that takes too much
var n := 0; var m; var ok := 0; var bad := 0; var most := 0.0
const FIGHT := 85.0      # MB, pictures in a fight, its street and boss included. Before the sheets it was 300
const HOME := 100.0      # the last street stays behind it
const TUNE := 15.0       # one layer of a track, unpacked by the browser
const TUNES := 30.0      # all layers of a track
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func mb(x: Texture2D) -> float: return x.get_width() * x.get_height() * 4 / 1e6 if x else 0.0
func now() -> float: return Art.kept.values().reduce(func(a, x): return a + mb(x), 0.0) + mb(m.ground.texture)
func wait(s: int, home := false) -> void: for i in s * 10 + 2: Art.tidy(0.1, home)
func _process(_d: float) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	var k := n - 4; var last := 1 + 2 * Bosses.KINDS.size()
	if k == 0: return begin()
	if k < last: if k % 2: boss_in(k / 2)
	else: boss_there(k / 2 - 1)
	if k < last: return false
	if k == last: rest(); m.start_run("rook"); return false
	if k < last + 3: return false
	home(); print("sheets: %d fine, %d failed" % [ok, bad]); quit(); return true
func begin() -> bool:
	m.set_process(false); Save.mute = true; Twist.force = "none"; var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://sheets/index.json"))
	for p in j.from: t("art/%s changed: run ./bake/pack.sh" % p, j.from[p] == FileAccess.get_md5("res://art/%s.png" % p) + FileAccess.get_md5("res://art/%s.json" % p))
	for f in DirAccess.get_files_at("res://art"): if f.ends_with(".png") and (f.begins_with("pack_") or f in ["sprites.png", "ui.png"]): t("%s is in no sheet, see FROM in bake/pack.gd" % f, j.from.has(f.get_basename()))
	for s in j.size:
		if s.begins_with("view_"): t(s, load("res://sheets/%s.png" % s).get_width() == 960); continue
		var x: Texture2D = load("res://sheets/%s.png" % s); t("size of " + s, x.get_width() * 3 == int(j.size[s][0]) * 2 and x.get_height() * 3 == int(j.size[s][1]) * 2); t("%s too large for a phone" % s, maxi(x.get_width(), x.get_height()) <= 4096)
	for l in [j.man, j.uim]: for k in l: t("%s lies in its sheet" % k, l[k][0] + l[k][2] <= j.size[l[k][6]][0] and l[k][1] + l[k][3] <= j.size[l[k][6]][1])
	for f in DirAccess.get_files_at("res://sfx/music"):
		if not f.ends_with(".wav") or f.ends_with("_drive.wav"): continue
		var k := f.get_basename(); var all := 0.0
		for q in [k, k + "_drive"]: if ResourceLoader.exists("res://sfx/music/%s.wav" % q): var z: float = load("res://sfx/music/%s.wav" % q).get_length() * 48000 * 8 / 1e6; t("%s takes %.0f MB" % [q, z], z <= TUNE); all += z
		t("%s takes %.0f MB with its drums" % [k, all], all <= TUNES)
	return false
func boss_in(i: int) -> void:
	m.mode = ""; Bosses.want = Bosses.KINDS[i]; m.start_run("rook"); m.street.boss = i; m.load_map(i % Maps.LIST.size()); t("waits for " + Bosses.KINDS[i], Art.coming == "boss_" + Bosses.KINDS[i] and Art.kept.has(Art.coming))
	m.put_boss(Bosses.create(i).start(1.0)); Art.hold("street"); for k in 40: m.step(0.05)
func boss_there(i: int) -> void:
	wait(9); Art.hold("street"); most = maxf(most, now()); t("no other boss than %s in memory: %s" % [Bosses.KINDS[i], Art.kept.keys()], Art.kept.keys().filter(func(k): return k.begins_with("boss_")).size() == 1)
	t("%s is still seen" % Bosses.KINDS[i], not is_instance_valid(m.boss) or m.boss.body.texture.atlas == Art.kept["boss_" + Bosses.KINDS[i]])
func rest() -> void:
	Bosses.want = ""; t("a fight takes %.0f MB, allowed are %.0f" % [most, FIGHT], most <= FIGHT and most > 40); print("fight %.0f MB" % most)
	var was: Dictionary = Story.now; for q in [[{"boss": -1}, "king"], [{"boss": 6}, "diver"], [{"kind": "hold"}, ""]]: Story.now = q[0]; t("mission waits for " + q[1], Bosses.coming(m) == q[1])
	Story.now = was
func home() -> void:
	m.state = "home"; wait(9, true); for k in ["station", "portraits", "gear", "view_0", "view_1"]: Art.hold(k)
	t("the station takes %.0f MB, allowed are %.0f" % [now(), HOME], now() <= HOME); print("station %.0f MB, %s" % [now(), Art.kept.keys()]); wait(9, true); t("what nobody draws goes", Art.kept.keys().all(func(q): return q in Art.STAY + ["street"]) and Art.coming == "")
	var a := Sprite2D.new(); Art.put(a, "king_1"); wait(9, true); t("a sprite holds its sheet", Art.kept.has("boss_king") and a.texture == Art.get_tex("king_1")); a.free(); wait(9, true); t("a street as in the fight", Art.hold("map_1").get_width() == 3200); wait(9, true); t("until it is gone", not Art.kept.has("boss_king"))
