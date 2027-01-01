extends SceneTree
# ./bake/pack.sh: cuts the pictures of art/ into the sheets the game loads, sheets/*.png and sheets/index.json.
# The drawings in art/ have 3 points for each point of the page, a phone shows at most 2 (content/power.gd), so the sheets have 2. All numbers in the
# index stay in thirds of a point, see Art.hold(). Which piece goes where is decided here by its name; who draws it does not need to know.
const FROM := ["sprites", "ui", "pack_jobs", "pack_arsenal", "pack_story", "pack_detail", "pack_gear", "pack_crew", "pack_rooms", "pack_street", "pack_guests", "pack_night", "pack_sets", "pack_ammo", "pack_arms"]      # later ones replace sprites of earlier ones
const GAP := 6
const WIDE := 4080
const ICONS := ["gun", "gadget", "trap", "collar", "el", "mat", "face", "boss", "mug", "armor"]
var src := {}; var at := {}      # piece -> where it ended up
func group(n: String, moves: bool) -> String:
	for k in Bosses.KINDS: if n.begins_with(k): return "boss_" + k
	if n.begins_with("col_"): return "boss_colossus"
	if n.begins_with("room") or n.begins_with("dish"): return "station"
	if n.begins_with("art_") or n.begins_with("talk_"): return "portraits"
	for k in ["puddle", "ice_", "lever", "loco", "cross", "keg", "tines", "grate", "bars", "slot", "metro", "wagon", "cont", "crane"]: if n.begins_with(k): return "street"
	if n.begins_with("gear_"): return "gear"
	return "fight" if moves and n.get_slice("_", 0) not in ICONS else "panels"
func _init() -> void:
	var man := {}; var uim := {}; var of := {}; var made := {}
	for p in FROM:
		var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/%s.json" % p)); src[p] = Image.load_from_file("res://art/%s.png" % p); src[p].convert(Image.FORMAT_RGBA8)
		made[p] = FileAccess.get_md5("res://art/%s.png" % p) + FileAccess.get_md5("res://art/%s.json" % p)
		for k in j:
			if p != "ui": man[k] = [p, j[k]]
			if p == "ui" or p != "sprites" and not uim.has(k): uim[k] = [p, j[k]]
	var faces: Dictionary = load("res://hud.gd").get_script_constant_map().FACES      # the heads at the life bar and in the Long Watch: all eight at once, without their bosses
	for k in faces:
		var f: Array = faces[k]; var e: Array = man[f[0]]; var q: Array = e[1]; var w := roundi(q[2] * f[3] / 3) * 3
		uim["mug_" + k] = [e[0], [q[0] + roundi(q[2] * f[1]), q[1] + roundi(q[3] * f[2]), w, w, 0, 0]]
	uim.erase("king_1")      # the king as he was drawn first
	var bins := {}
	for l in [uim, man]: for k in l:
		var e: Array = l[k]; var id := "%s %s" % [e[0], e[1].slice(0, 4)]
		if of.has(id): continue
		var g := group(k, man.has(k)); of[id] = g; bins.get_or_add(g, []).append([id, e])
	var out := {"size": {}, "man": {}, "uim": {}, "from": {}}; DirAccess.make_dir_recursive_absolute("res://sheets")
	for i in Maps.LIST.size():      # the streets once more, small, for the pages that show what they look like
		var f: String = Maps.LIST[i].image; var im := Image.load_from_file(f); made[f.get_file().get_basename()] = FileAccess.get_md5(f); out.size["view_%d" % i] = [im.get_width(), im.get_height()]
		im.resize(960, 600, Image.INTERPOLATE_LANCZOS); im.save_png("res://sheets/view_%d.png" % i)
	out.from = made
	for g in bins: lay(g, bins[g], out)
	for l in [[man, out.man], [uim, out.uim]]: for k in l[0]:
		var e: Array = l[0][k]; var p: Array = at["%s %s" % [e[0], e[1].slice(0, 4)]]; l[1][k] = [p[1], p[2], int(e[1][2]), int(e[1][3]), e[1][4], e[1][5], p[0]]
	FileAccess.open("res://sheets/index.json", FileAccess.WRITE).store_string(JSON.stringify(out)); quit()
## shelves, the tall pieces first; the width that wastes least
func lay(g: String, l: Array, out: Dictionary) -> void:
	l.sort_custom(func(a, b): return a[1][1][3] > b[1][1][3] if a[1][1][3] != b[1][1][3] else a[0] < b[0]); var best := []; var least := 0
	for w in range(900, WIDE + 1, 60):
		var x := 0; var y := 0; var tall := 0; var wide := 0; var spots := []; var fits := true
		for e in l:
			var z := Vector2i(e[1][1][2], e[1][1][3]); if z.x > w: fits = false; break
			if x + z.x > w: x = 0; y += tall + GAP; tall = 0
			spots.append(Vector2i(x, y)); x += z.x + GAP; wide = maxi(wide, x - GAP); tall = maxi(tall, z.y)
		if fits and y + tall <= WIDE and (best.is_empty() or wide * (y + tall) < least): best = [Vector2i(wide, y + tall), spots]; least = wide * (y + tall)
	var s: Vector2i = (best[0] + Vector2i(5, 5)) / 6 * 6; var im := Image.create_empty(s.x * 2 / 3, s.y * 2 / 3, false, Image.FORMAT_RGBA8)
	for i in l.size():
		var q: Array = l[i][1][1]; var c: Image = src[l[i][1][0]].get_region(Rect2i(q[0], q[1], q[2], q[3])); c.fix_alpha_edges()
		c.resize(c.get_width() * 2 / 3, c.get_height() * 2 / 3, Image.INTERPOLATE_BILINEAR); var p: Vector2i = best[1][i]; im.blit_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), p * 2 / 3); at[l[i][0]] = [g, p.x, p.y]
	im.save_png("res://sheets/%s.png" % g); out.size[g] = [s.x, s.y]; print("%-16s %4d pieces  %dx%d  %.1f MB" % [g, l.size(), im.get_width(), im.get_height(), im.get_data_size() / 1e6])
