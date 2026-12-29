class_name Art
## Atlas access: every sprite is baked at 3x, see bake/.
const Z := 3.0
static var sprites: Texture2D
static var ui: Texture2D
static var man := {}
static var uim := {}
static var tex := {}
static func setup() -> void:
	sprites = load("res://art/sprites.png"); ui = load("res://art/ui.png")
	man = JSON.parse_string(FileAccess.get_file_as_string("res://art/sprites.json"))
	uim = JSON.parse_string(FileAccess.get_file_as_string("res://art/ui.json"))
	load_pack("pack_jobs")      # the seven guns only one cat can use, bake/pack_jobs.py
## extra atlases: art/<name>.png + art/<name>.json, same format as sprites.json ([x,y,w,h,anchor x,anchor y], pixels at 3x)
static func load_pack(n: String) -> void:
	if not ResourceLoader.exists("res://art/%s.png" % n): return
	var tx: Texture2D = load("res://art/%s.png" % n); var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/%s.json" % n))
	for k in j: var m: Array = j[k]; m.append(tx); man[k] = m; if not uim.has(k): uim[k] = m
static func sheet(m: Array, def: Texture2D) -> Texture2D: return m[6] if m.size() > 6 else def
static func get_tex(n: String) -> AtlasTexture:
	if not tex.has(n):
		var m: Array = man[n]; var a := AtlasTexture.new()
		a.atlas = sheet(m, sprites); a.region = Rect2(m[0], m[1], m[2], m[3]); tex[n] = a
	return tex[n]
static func put(s: Sprite2D, n: String) -> void:
	s.texture = get_tex(n); s.centered = false; s.offset = -Vector2(man[n][4], man[n][5]) * Z
static func sprite(n: String) -> Sprite2D:
	var s := Sprite2D.new(); put(s, n); s.scale = Vector2.ONE / Z; return s
## draw a sprite on any canvas, anchored at p
static func blit(c: CanvasItem, n: String, p: Vector2, k := 1.0, col := Color.WHITE) -> void:
	var m: Array = man[n]
	c.draw_texture_rect_region(sheet(m, sprites), Rect2(p - Vector2(m[4], m[5]) * k, Vector2(m[2], m[3]) / Z * k), Rect2(m[0], m[1], m[2], m[3]), col)
## draw a UI part, top left at p, or centred
static func part(c: CanvasItem, n: String, p: Vector2, k := 1.0, col := Color.WHITE, centre := false) -> Vector2:
	var m: Array = uim[n]; var z := Vector2(m[2], m[3]) / Z * k
	if centre: p -= z / 2
	c.draw_texture_rect_region(sheet(m, ui), Rect2(p, z), Rect2(m[0], m[1], m[2], m[3]), col)
	return z
## a Sprite2D from a UI icon, k = share of its 64 px size, feet at the node position
static func icon(n: String, k: float) -> Sprite2D:
	var m: Array = uim[n]; var a := AtlasTexture.new(); a.atlas = sheet(m, ui); a.region = Rect2(m[0], m[1], m[2], m[3])
	var s := Sprite2D.new(); s.texture = a; s.scale = Vector2.ONE * k / 3.0; s.offset = Vector2(0, -52); return s
