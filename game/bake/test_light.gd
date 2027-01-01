extends SceneTree
# the shortcuts that save work in a fight must not change it: each is held against the long way, on every map, with gates open and shut
var m: Node; var good := 0; var bad := 0
func t(n: String, ok: bool) -> void:
	if ok: good += 1
	else: bad += 1; print("FAILED: ", n)
func _init() -> void: call_deferred("go")
func long_steer(p: Vector2, to: Vector2, f: PackedInt32Array) -> Vector2:
	var direct := (to - p).normalized(); var W: int = m.GW; var H: int = m.GH; var C: float = m.CELL
	if p.distance_to(to) < 60 and m.clear_shot(p, to): return direct
	var cx := clampi(int(p.x / C), 0, W - 1); var cy := clampi(int(p.y / C), 0, H - 1); var here := f[cx + cy * W]
	for strict: bool in [true, false]:
		var low := 1e9; var go_to := Vector2.ZERO
		for dy: int in [-1, 0, 1]:
			for dx: int in [-1, 0, 1]:
				var x := cx + dx; var y := cy + dy
				if dx == 0 and dy == 0 or x < 0 or y < 0 or x >= W or y >= H or m.blocked[x + y * W] or f[x + y * W] >= here: continue
				if dx and dy and (m.blocked[cx + dx + cy * W] or m.blocked[cx + (cy + dy) * W]): continue
				var mid := Vector2(x + 0.5, y + 0.5) * C; var way := (mid - p).normalized(); var v: float = f[x + y * W] - way.dot(direct) * 0.4
				if v < low and (not strict or m.clear_shot(p, mid)): low = v; go_to = way
		if go_to != Vector2.ZERO: return go_to
	return direct
func long_collide(p: Vector2, r: float, cat: bool) -> Array:
	var hit := false
	for q: Rect2 in m.rects:
		if not q.grow(r).has_point(p): continue
		var n := Vector2(clampf(p.x, q.position.x, q.end.x), clampf(p.y, q.position.y, q.end.y)); var d := p - n
		if d == Vector2.ZERO:
			var l := p.x - q.position.x; var rr := q.end.x - p.x; var u := p.y - q.position.y; var b := q.end.y - p.y; var s := minf(minf(l, rr), minf(u, b))
			p = Vector2(q.position.x - r, p.y) if s == l else Vector2(q.end.x + r, p.y) if s == rr else Vector2(p.x, q.position.y - r) if s == u else Vector2(p.x, q.end.y + r); hit = true
		elif d.length() < r: p = n + d.normalized() * r; hit = true
	return [p.clamp(Vector2(14, 20), m.MAP - Vector2(14, 12)) if cat else p, hit]
func look(n: String) -> void:
	var a := Actor.new(); var off := 0; var hits := 0; var ways := 0; m.field = m.fill(m.field, [m.start_at])
	for i in 1500:
		var p := Vector2(randf_range(-20, 1620), randf_range(-20, 1020)); var cat := i % 2 == 0; a.radius = [8.0, 9.0, 14.0, 34.0][i % 4]; a.position = p
		var want := long_collide(p, a.radius, cat); var hit: bool = m.collide(a, cat); hits += int(hit); if a.position != want[0] or hit != want[1]: off += 1
		if p.x < 0 or p.y < 0 or p.x > 1600 or p.y > 1000: continue
		a.position = p; var w: Vector2 = m.steer(a, m.start_at); ways += 1; if w != long_steer(p, m.start_at, m.field): off += 1
	t("%s: %d of 3000 differ" % [n, off], off == 0); t("%s: walls were touched" % n, hits > 100 and ways > 1000); a.free()
func go() -> void:
	m = load("res://main.tscn").instantiate(); root.add_child(m); await process_frame; m.set_process(false); Save.mute = true; Story.leave(); m.mode = ""; m.start_run("rook"); seed(4)
	for i in Maps.LIST.size():
		m.load_map(i); look("map %d" % i)
		for q in Street.gates.slice(0, 2): Street.close(m, q); look("map %d, gate shut" % i); Street.lift(m, q); look("map %d, gate open again" % i)
		m.rects.append(Rect2(700, 450, 120, 60)); m.step(0.0); look("map %d, a wall more" % i)
	# the tint goes with the picture, and with what it carries
	var f := Art.figure("rook_1"); root.add_child(f); f.tint = Color.RED; t("tint is not on the node", f.modulate == Color.WHITE and f.tint == Color.RED)
	f.add_child(Node2D.new()); f.tint = Color.BLUE; t("a load gets it too", f.modulate == Color.BLUE); f.free()
	# circles: one of each and both together
	var n := Node2D.new(); root.add_child(n); Ink.run(n); Ink.disc(Vector2(5, 5), 10, Color.RED); t("disc", Ink.pts.size() == 98 and Ink.idx.size() == 288 and Ink.cols.size() == 98)
	Ink.ring(Vector2(5, 5), 10, 2, Color.RED); t("ring on top", Ink.pts.size() == 294 and Ink.idx[Ink.idx.size() - 1] < 294 and Ink.cols.size() == 294); t("round", absf(Ink.pts[0].distance_to(Vector2(5, 5)) - 10) < 0.001)
	Ink.pts.clear(); Ink.cols.clear(); Ink.idx.clear(); Ink.stop(); n.free()
	# nothing that was put aside stays behind, and the finger finds every button
	m.start_run("rook"); m.hud.touch = true; m.hud.queue_redraw(); await process_frame; await process_frame
	t("all is drawn", not m.hud.hold and m.hud.texts.is_empty() and m.hud.bars.is_empty() and m.hud.rings.is_empty() and m.hud.front.is_empty() and Ink.on == null)
	print("light: %d fine, %d FAILED" % [good, bad]); quit()
