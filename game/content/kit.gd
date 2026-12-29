class_name Kit
## Drawing kit for all menus. Four levels: backdrop, plate (metal), well (sunk section), raised (button). h is hud.gd.
const BONE := Color("efe6d2")
const SOFT := Color("b9c2bb")
const DIM := Color("98a5a4")
const RIFT := Color("7ff5e6")       # active, finished or new
const AMB := Color("f0b13c")        # chosen, and the mark before headings
const RED := Color("e8503a")
const INK := Color("0b1113")
const UP := Color("9be07a")         # better
const DOWN := Color("ff9c86")       # worse, missing or destructive
const EDGE := Color("93a3a6")
const LINE := Color("7d8d91")
const NONE := Color(0, 0, 0, 0)
static var shade: StyleBoxFlat
static var vig: GradientTexture2D
static var key := ""
static var born := 0
static func setup() -> void:
	shade = StyleBoxFlat.new(); shade.bg_color = INK; shade.set_corner_radius_all(14); shade.corner_detail = 1; shade.shadow_color = Color(0, 0, 0, 0.5); shade.shadow_size = 16; shade.shadow_offset = Vector2(0, 7)
	vig = GradientTexture2D.new(); vig.gradient = Gradient.new(); vig.gradient.colors = PackedColorArray([Color(0.02, 0.035, 0.04, 0), Color(0.02, 0.03, 0.035, 0.75)]); vig.gradient.offsets = PackedFloat32Array([0.3, 1.0]); vig.fill = GradientTexture2D.FILL_RADIAL; vig.fill_from = Vector2(0.5, 0.5); vig.fill_to = Vector2(1.0, 1.0); vig.width = 128; vig.height = 64
static func backdrop(h, a := 0.7) -> void:
	if shade == null: setup()
	h.draw_rect(h.full(), Color(INK, a)); h.draw_texture_rect(vig, h.full(), false)
## a new screen slides in a little; call it after the backdrop
static func slide(h, k: String) -> void:
	var now := Time.get_ticks_msec()
	if k != key: key = k; born = now
	h.draw_set_transform(Vector2(0, 8 * (1 - clampf((now - born) / 120.0, 0, 1))))
static func age() -> float: return (Time.get_ticks_msec() - born) / 1000.0
## where the 844 wide layout starts, and how much taller than 390 it may be
static func room(h) -> float: return clampf(h.size.y - 390, 0, 60)
static func origin(h) -> Vector2: return Vector2(h.size.x / 2 - 422, maxf(0, (h.size.y - 390 - room(h)) / 2))
static func band(h, y: float) -> void:
	var f: Rect2 = h.full(); var p := PackedVector2Array([f.position, Vector2(f.end.x, f.position.y), Vector2(f.end.x, y + 46), Vector2(f.position.x, y + 46)])
	h.draw_polygon(p, PackedColorArray([Color("0a0f11"), Color("0a0f11"), Color("172024"), Color("172024")])); h.draw_rect(Rect2(f.position.x, y + 46, f.size.x, 1.3), Color(EDGE, 0.55))
	h.draw_polygon(PackedVector2Array([Vector2(f.position.x, y + 47.3), Vector2(f.end.x, y + 47.3), Vector2(f.end.x, y + 57), Vector2(f.position.x, y + 57)]), PackedColorArray([Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.55), NONE, NONE]))
static func shape(r: Rect2, q := 6.0) -> PackedVector2Array:
	var a := r.position; var b := r.end
	return PackedVector2Array([Vector2(a.x + q, a.y), Vector2(b.x, a.y), Vector2(b.x, b.y - q), Vector2(b.x - q, b.y), Vector2(a.x, b.y), Vector2(a.x, a.y + q)])
static func box(h, r: Rect2, a: Color, b: Color, edge := NONE, w := 1.5, q := 6.0) -> void:
	var p := shape(r, q); var c := PackedColorArray()
	for v in p: c.append(a.lerp(b, (v.y - r.position.y) / r.size.y))
	h.draw_polygon(p, c)
	if edge.a > 0: frame(h, r, edge, w, q)
static func frame(h, r: Rect2, col: Color, w := 2.0, q := 6.0) -> void: var p := shape(r, q); p.append(p[0]); h.draw_polyline(p, col, w, true)
static func well(h, r: Rect2) -> void:
	box(h, r, Color(0.035, 0.055, 0.063, 0.86), Color(0.05, 0.08, 0.086, 0.68), Color("3f4e53"), 1.2); h.draw_line(r.position + Vector2(7, 2), Vector2(r.end.x - 1, r.position.y + 2), Color(0, 0, 0, 0.55), 2)
static func raised(h, r: Rect2, edge := LINE) -> void:
	box(h, Rect2(r.position + Vector2(0, 2.5), r.size), Color("070b0c"), Color("070b0c")); box(h, r, Color("43545a"), Color("2b383c"), edge); h.draw_line(r.position + Vector2(8, 2), Vector2(r.end.x - 2, r.position.y + 2), Color(1, 1, 1, 0.16), 1)
static func chosen(h, r: Rect2) -> void: box(h, r, Color("4a5a5c"), Color("334146"), AMB, 2.4)
static func plate(h, r: Rect2, tex := "p_big", m := 22.0) -> void:
	h.draw_style_box(shade, Rect2(r.position + Vector2(3, 3), r.size - Vector2(6, 9))); Station.plate(h, r, Color.WHITE, tex, m); frame(h, Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 8)), Color(EDGE, 0.75), 1.3, 14)
static func head(h, p: Vector2, s: String, sub := "", al := 0) -> void:
	h.draw_rect(Rect2(p - Vector2(0, 11), Vector2(3, 13)), AMB); h.label(h, p + Vector2(9, 0), s, 16)
	if sub: h.label(h, p + Vector2(17 + wide(h, s, 16), 0), sub, 13, SOFT, 0, false, h.semi)
static func wide(h, s: String, z: int, f: Font = null) -> float: return (f if f else h.bold).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
static func rule(h, p: Vector2, w: float) -> void: h.draw_polygon(PackedVector2Array([p, p + Vector2(w, 0), p + Vector2(w, 1), p + Vector2(0, 1)]), PackedColorArray([Color(EDGE, 0.55), Color(EDGE, 0.08), Color(EDGE, 0.08), Color(EDGE, 0.55)]))
static func split(h, x: float, y: float, t: float) -> void: h.draw_rect(Rect2(x, y, 1, t), Color(EDGE, 0.32))
static func lock(h, p: Vector2, k := 1.0, col := DIM) -> void:
	h.draw_arc(p - Vector2(0, 2) * k, 3.4 * k, PI, TAU, 12, col, 1.8 * k, true); h.draw_rect(Rect2(p + Vector2(-5.5, -2) * k, Vector2(11, 8.5) * k), col)
static func tick(h, p: Vector2, r := 9.0, col := RIFT) -> void:
	h.draw_circle(p, r + 1.6, INK); h.draw_circle(p, r, col); h.draw_polyline(PackedVector2Array([p + Vector2(-0.45, 0) * r, p + Vector2(-0.1, 0.38) * r, p + Vector2(0.5, -0.4) * r]), INK, r * 0.28, true)
static func dot(h, p: Vector2, col := RIFT) -> void: h.draw_circle(p, 6, INK); h.draw_circle(p, 4.5, col)
static func arrow_up(h, p: Vector2) -> void:
	h.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -7.5), p + Vector2(10.5, 6), p + Vector2(-10.5, 6)]), INK); h.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -4.5), p + Vector2(7, 4.2), p + Vector2(-7, 4.2)]), UP)
## a button with a drawn face. kind: steel, red, green, line (outlined, for things you may regret), on (chosen). Returns how far it is pressed in
static func act(h, r: Rect2, name: String, s: String, f: Callable, kind := "steel", z := 15, on := true, grow := 3.0) -> float:
	var dn := 2.0 if h.pressed == name and on else 0.0; var q := Rect2(r.position + Vector2(0, dn), r.size); var ink := BONE
	if not on: well(h, r); ink = DIM
	else:
		match kind:
			"red": box(h, Rect2(r.position + Vector2(0, 3), r.size), Color("3a0d06"), Color("3a0d06")); box(h, q, Color("d0502f"), Color("8f2f1f"), Color("f08a68"))
			"green": box(h, Rect2(r.position + Vector2(0, 3), r.size), Color("06201e"), Color("06201e")); box(h, q, Color("358a82"), Color("1f5a56"), Color("8fd8cf"), 1.4)
			"line": box(h, q, Color("20292c"), Color("1a2225"), Color("8c5a4e"), 1.3); ink = DOWN
			"on": chosen(h, q)
			_: raised(h, q)
		h.hits.append([r.grow(grow), name, f])
	if s: h.label(h, q.get_center() + Vector2(0, z * 0.35), s, z, ink, 1)
	return dn
## the one main action of a screen: the red metal button, stretched to any width
static func big(h, p: Vector2, w: float, name: String, s: String, f: Callable, on := true, tex := "b_red", z := 21) -> void:
	var m: Array = Art.uim[tex]; var dn := 3.0 if h.pressed == name and on else 0.0; var t: float = m[3] / 3.0; var e := 60.0; var col := Color.WHITE if on else Color(0.5, 0.5, 0.5, 0.85)
	for q in [[0.0, e, 0.0, e / 3], [e, m[2] - 2 * e, e / 3, w - 2 * e / 3], [m[2] - e, e, w - e / 3, e / 3]]: h.draw_texture_rect_region(Art.sheet(m, Art.ui), Rect2(p + Vector2(q[2], dn), Vector2(q[3] + 0.3, t)), Rect2(m[0] + q[0], m[1], q[1], m[3]), col)
	h.label(h, p + Vector2(w / 2, (t - 6) / 2 + dn + z * 0.35), s, z, BONE if on else Color(BONE, 0.6), 1)
	if on: h.hits.append([Rect2(p, Vector2(w, t)), name, f])
static func mat(h, p: Vector2, k: String, s: String, col := BONE, z := 14, i := 0.27) -> float:
	Art.part(h, "mat_" + k, p + Vector2(0, -5), i, Color.WHITE, true); h.label(h, p + Vector2(i * 36, 0), s, z, col); return i * 36 + wide(h, s, z)
static func purse(h, p: Vector2, bank: Dictionary) -> void:
	well(h, Rect2(p, Vector2(266, 34))); var x := 16.0; var n := 0
	for m in ["scrap", "leather", "powder", "plate"]:
		Art.part(h, "mat_" + m, p + Vector2(x, 17), 0.34, Color.WHITE, true); h.label(h, p + Vector2(x + 13, 22), str(bank[m]), 15, AMB if n == 0 else BONE); x += 74 if n == 0 else 60; n += 1
		if n < 4: split(h, p.x + x - 15, p.y + 7, 20)
static func cell(h, r: Rect2, it: Dictionary, on := false, mark := "") -> void:
	if it.is_empty(): box(h, r, Color(0.035, 0.055, 0.063, 0.75), Color(0.035, 0.055, 0.063, 0.5), Color("3f4e53"), 1.2); return
	var c: Color = Save.RAR[it.rar][1]; box(h, r, Color(c, 0.36), Color(c, 0.13), c, 1.6); Art.part(h, "gear_%s_%s" % [it.set, it.slot], r.get_center(), r.size.x / 72.0, Color.WHITE, true)
	if it.lvl > 0: h.label(h, r.end - Vector2(4, 5), "+%d" % it.lvl, 13, BONE, 2, true)
	if on: frame(h, r.grow(3), BONE, 2.6, 7)
	if mark == "up": arrow_up(h, Vector2(r.end.x - 10, r.position.y + 9))
	if it.get("new", false): dot(h, r.position + Vector2(8, 8))
## a row of numbers with names below, in one sunk field
static func stats(h, r: Rect2, list: Array, z := 17) -> void:
	well(h, r); var w := r.size.x / list.size(); var y := r.position.y + r.size.y / 2
	for i in list.size():
		var x := r.position.x + w * (i + 0.5); h.label(h, Vector2(x, y), list[i][0], z, BONE, 1); h.label(h, Vector2(x, y + 14), list[i][1], 13, SOFT, 1, false, h.semi)
		if i: split(h, x - w / 2, r.position.y + 7, r.size.y - 14)
## one mark per wave, a larger one per boss
static func track(h, p: Vector2, w: float, wave: int, fell: bool) -> void:
	var from := maxi(1, wave - 19); var to := maxi(from + 9, wave); var st := w / maxf(1, to - from + 1)
	for i in range(from, to + 1):
		var c := p + Vector2((i - from + 0.5) * st, 0); var b := i % 5 == 0; var k := 9.0 if b else 6.0; var col := (RED if fell else (AMB if b else Color("6fb9b0"))) if i == wave else (AMB if b else Color("6fb9b0")) if i < wave else Color("3a474b")
		var q := PackedVector2Array([c + Vector2(0, -k), c + Vector2(k, 0), c + Vector2(0, k), c + Vector2(-k, 0)]); h.draw_colored_polygon(q, col); q.append(q[0]); h.draw_polyline(q, INK, 1.5, true)
