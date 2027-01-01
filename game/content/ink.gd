class_name Ink
## Circles and rings in few draw steps. The engine needs one step for a disc and three for a smooth ring, here a ring is one,
## and between run() and stop() all of them together are one. Inside a run nothing else may be drawn on that canvas: it would end up below.
const SIDES := 48
const SOFT := 1.25          # width of the smooth edge, as the engine has it
static var unit := PackedVector2Array()
static var on: CanvasItem
static var pts := PackedVector2Array()
static var cols := PackedColorArray()
static var idx := PackedInt32Array()
static var parts := {}      # first corner -> the triangles of one band from there, they are always the same
static func run(c: CanvasItem) -> void: on = c
static func stop() -> void: flush(); on = null
static func flush() -> void:
	if pts.is_empty(): return
	RenderingServer.canvas_item_add_triangle_array(on.get_canvas_item(), idx, pts, cols); pts = PackedVector2Array(); cols = PackedColorArray(); idx = PackedInt32Array()
static func band(from: int) -> PackedInt32Array:
	if not parts.has(from):
		var l := PackedInt32Array(); var w := SIDES + 1
		for i in SIDES: l.append_array([from + i, from + i + 1, from + w + i, from + i + 1, from + w + i + 1, from + w + i])
		parts[from] = l
	return parts[from]
static func circle(p: Vector2, r: float, flat: float, col: Color) -> void:
	if unit.is_empty(): for i in SIDES + 1: unit.append(Vector2.from_angle(TAU * i / SIDES))
	pts.append_array(Transform2D(Vector2(r, 0), Vector2(0, r * flat), p) * unit)
	var l := PackedColorArray(); l.resize(SIDES + 1); l.fill(col); cols.append_array(l)
## flat = how much it is pressed together, 1 is round
static func disc(p: Vector2, r: float, col: Color, flat := 1.0) -> void:
	idx.append_array(band(pts.size())); circle(p, r, flat, col); circle(p, 0, flat, col)
static func ring(p: Vector2, r: float, w: float, col: Color, flat := 1.0) -> void:
	w = thin(w); var b := SOFT * minf(1, w); var n := pts.size(); var none := Color(col, 0)
	for i in 3: idx.append_array(band(n + i * (SIDES + 1)))
	circle(p, r + w / 2 + b, flat, none); circle(p, r + w / 2, flat, col); circle(p, maxf(0, r - w / 2), flat, col); circle(p, maxf(0, r - w / 2 - b), flat, none)
## a smooth line is drawn thinner, so that it does not look wider than it should: the same numbers as in the engine
static func thin(w: float) -> float:
	if w <= SOFT * 2: return w * 0.5
	return remap(w, SOFT * 2, SOFT * 4, w * 0.5, w - SOFT * 0.5) if w <= SOFT * 4 else w - SOFT * 0.5
# ---------------------------------------------------------------- the marks around a button
const STEPS := 24
static var kept := {}       # which button -> [what it shows, corners, colours, triangles]
## n marks on three quarters of a circle, the first k of them lit. They are only built anew when a number changes
static func marks(c: CanvasItem, key: String, p: Vector2, r: float, n: int, k: int, w: float, col: Color) -> void:
	if k <= 0: return
	var now := [p, r, n, k, w, col]; var q: Array = kept.get(key, [[]])
	if q[0] != now:
		q = [now, PackedVector2Array(), PackedColorArray(), PackedInt32Array()]; kept[key] = q
		for i in k: var s := span(n, i); arc(q, p, r, s.x, s.y, thin(w), col)
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(), q[3], q[1], q[2])
static func span(n: int, i: int) -> Vector2:
	var a0 := -PI * 1.25; var sp := PI * 1.5; var gap := minf(0.09, sp / n * 0.25) if n > 1 else 0.0
	return Vector2(a0 + sp * i / n + gap / 2, a0 + sp * (i + 1) / n - gap / 2)
static func arc(q: Array, p: Vector2, r: float, a: float, b: float, w: float, col: Color) -> void:
	var soft := SOFT * minf(1, w); var none := Color(col, 0); var at: int = q[1].size(); var far := [r + w / 2 + soft, r + w / 2, r - w / 2, r - w / 2 - soft]
	for i in STEPS + 2:      # the first and the last row are the soft ends
		var t := lerpf(a, b, clampf((i - 1) / float(STEPS - 1), 0, 1)); var d := Vector2.from_angle(t); var end := -1.0 if i == 0 else 1.0 if i == STEPS + 1 else 0.0
		for j in 4:
			q[1].append(p + d * far[j] + d.orthogonal() * -soft * end); q[2].append(col if end == 0 and j in [1, 2] else none)
			if i > 0 and j < 3: var e := at + i * 4 + j; q[3].append_array([e - 4, e - 3, e, e - 3, e + 1, e])
