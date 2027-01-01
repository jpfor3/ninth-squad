class_name Art
## Every sprite, by name. They are drawn in art/ and cut into the sheets of sheets/ by bake/pack.sh.
## A sheet is loaded when something is first drawn from it and leaves the memory a few seconds after nothing was. Two always stay. Places and sizes
## are in thirds of a point, the pictures themselves have only two points for each: hold() tells the renderer, nobody else has to know.
const Z := 3.0
const STAY := ["fight", "panels"]
const LINGER := 6       # seconds
static var man := {}    # sprites: [x, y, w, h, anchor x, anchor y, sheet or texture]
static var uim := {}    # parts of the panels, the same way
static var size := {}   # of the sheets
static var tex := {}
static var kept := {}   # the sheets in memory
static var used := {}   # when they were last drawn from
static var coming := "" # the sheet of the boss that waits, it stays too
static var clock := 0
static var part_t := 0.0
static func setup() -> void:
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://sheets/index.json")); man = j.man; uim = j.uim; size = j.size
	tex.clear(); kept.clear(); walks.clear(); used.clear(); coming = ""; for n in STAY: hold(n)
static func sheet(m: Array) -> Texture2D: return hold(m[6]) if m[6] is String else m[6]
## sheets/<n>.png; view_0 is the first street, small, and map_0 the same as it is in the fight
static func hold(n: String) -> Texture2D:
	used[n] = clock
	if kept.has(n): return kept[n]
	if n.begins_with("map_"): kept[n] = load(Maps.LIST[n.to_int()].image); return kept[n]
	kept[n] = load("res://sheets/%s.png" % n); RenderingServer.texture_set_size_override(kept[n].get_rid(), int(size[n][0]), int(size[n][1]))
	return kept[n]
## load the sheet of a boss before he comes, "" for none
static func expect(kind: String) -> void: coming = "boss_" + kind if kind else ""; if coming: hold(coming)
## once a second of shown pictures: what nobody has drawn from for a while, and no sprite holds, goes
static func tidy(dt: float, home: bool) -> void:
	if home: coming = ""
	part_t += minf(dt, 0.1); if part_t < 1: return
	part_t = 0; clock += 1
	for n in kept.keys():
		if n in STAY or n == coming or clock - used[n] <= LINGER: continue
		var held := false
		for k in tex.keys():
			if tex[k].atlas != kept[n]: continue
			var w: WeakRef = weakref(tex[k]); tex.erase(k); var x: AtlasTexture = w.get_ref()      # still there without us: a sprite shows it
			if x: tex[k] = x; held = true
		if held: used[n] = clock
		else: kept.erase(n)
static func get_tex(n: String) -> AtlasTexture:
	if not tex.has(n):
		var m: Array = man[n]; var a := AtlasTexture.new()
		a.atlas = sheet(m); a.region = Rect2(m[0], m[1], m[2], m[3]); tex[n] = a
	return tex[n]
static func put(s: Node2D, n: String) -> void:
	if s is Figure: s.wear(get_tex(n), -Vector2(man[n][4], man[n][5]) * Z); return
	s.texture = get_tex(n); s.centered = false; s.offset = -Vector2(man[n][4], man[n][5]) * Z
static func sprite(n: String) -> Sprite2D:
	var s := Sprite2D.new(); put(s, n); s.scale = Vector2.ONE / Z; return s
static func figure(n: String) -> Figure:
	var s := Figure.new(); put(s, n); s.scale = Vector2.ONE / Z; return s
## the names of the pictures of somebody: standing, then the six of walking if there are any
static var walks := {}
static func poses(n: String) -> Array:
	if not walks.has(n): walks[n] = [n + "_1"] + (range(6).map(func(i): return "%s_w%d" % [n, i]) if man.has(n + "_w0") else [])
	return walks[n]
## draw a sprite on any canvas, anchored at p
static func blit(c: CanvasItem, n: String, p: Vector2, k := 1.0, col := Color.WHITE) -> void:
	var m: Array = man[n]
	c.draw_texture_rect_region(sheet(m), Rect2(p - Vector2(m[4], m[5]) * k, Vector2(m[2], m[3]) / Z * k), Rect2(m[0], m[1], m[2], m[3]), col)
## draw a UI part, top left at p, or centred
static func part(c: CanvasItem, n: String, p: Vector2, k := 1.0, col := Color.WHITE, centre := false) -> Vector2:
	var m: Array = uim[n]; var z := Vector2(m[2], m[3]) / Z * k
	if centre: p -= z / 2
	c.draw_texture_rect_region(sheet(m), Rect2(p, z), Rect2(m[0], m[1], m[2], m[3]), col)
	return z
## a Sprite2D from a UI icon, k = share of its 64 px size, feet at the node position
static func icon(n: String, k: float) -> Sprite2D:
	var m: Array = uim[n]; var a := AtlasTexture.new(); a.atlas = sheet(m); a.region = Rect2(m[0], m[1], m[2], m[3])
	var s := Sprite2D.new(); s.texture = a; s.scale = Vector2.ONE * k / 3.0; s.offset = Vector2(0, -52); return s
