extends Control
## Everything on glass: dials, plates, menus and all input (touch, mouse, keys).
const BONE := Color("efe6d2")
const SOFT := Color("b9c2bb")
const RIFT := Color("7ff5e6")
const AMB := Color("f0b13c")
const RED := Color("e8503a")
const INK := Color("0b1113")
const FAM := {"Claw": ["mat_claw", Color("e8875a")], "Eye": ["mat_lens", Color("ff6a5a")], "Hide": ["mat_leather", Color("c98b55")], "Snare": ["trap_snap", Color("a4d06a")], "Spark": ["el_storm", Color("ffd94a")], "Pack": ["collar_ninth", Color("7ff5e6")]}
const EL := {"fire": Color("ff7a2a"), "frost": Color("8fdcff"), "storm": Color("ffd94a"), "venom": Color("a4e04a"), "gravity": Color("b58cff"), "light": Color("fff0b8")}
var g
var bold: Font
var semi: Font
var stencil: Font
var touch := false
var auto := true
var fingers := {}          # index -> {role, start, at}
var hits: Array = []       # [Rect2, name, Callable]
var pressed := ""
var mouse_fire := false
var rmb := false
var feeds: Array[Dictionary] = []
var ban := {}
var lag := 1.0
var fades := {}            # dial -> how much it is see-through
var web_edge := 0.0; var edge_t := 0.0
var notch := 0.0           # test link "-notch": width of a camera cut-out
var ask := 0.0             # time left to confirm leaving
const VIO := Color("d9a0ff")
const PICS := {"Pounce": "gear_night_feet", "Red Mist": "k_collar_blood", "Cornered": "gun_smg", "Slam the Door": "gear_bulwark_paws", "Weak Knees": "k_trap_wire", "Empty Chamber": "gun_pistols", "Long Night Eyes": "gear_night_head", "Thick Fur": "gear_night_body", "Landing Feet": "gear_runner_feet", "Night Shift": "k_mat_vial",
	"Spare Springs": "k_trap_jump", "Minefield": "k_gadget_mine", "Bad Step": "trap_nails", "Exit Plan": "trap_snap", "Domino": "k_trap_plate", "Sharp Turn": "k_mat_rotor", "Finish It": "mat_claw", "Second Look": "mat_lens", "Lick Wounds": "gadget_medkit", "Scar Tissue": "k_mat_sinew", "Long Throw": "gear_runner_paws",
	"Short Recipe": "k_mat_coil", "Aftertaste": "k_mat_gland", "Loose Current": "k_mat_rift", "Shared Prey": "k_collar_twin", "Rear Guard": "gadget_barrier", "Many Paws": "k_collar_gold"}
func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	bold = load("res://fonts/SairaCondensed-Bold.ttf"); var sv := FontVariation.new(); sv.base_font = load("res://fonts/SairaCondensed-SemiBold.ttf"); sv.spacing_top = -2; sv.spacing_bottom = -3; semi = sv; stencil = load("res://fonts/SairaStencilOne-Regular.ttf")
	touch = DisplayServer.is_touchscreen_available()
# ---------------------------------------------------------------- input
func dials() -> Dictionary:
	var w := size.x; var h := size.y
	return {"gun": [Vector2(w - 76, h - 78), 42.0], "trap": [Vector2(w - 144, h - 116), 28.0], "dash": [Vector2(w - 60, h - 163), 22.0], "ult": [Vector2(46, h - 176), 22.0], "spell": [Vector2(w - 149, h - 47), 25.0 - 3.0]}
func world_mouse() -> Vector2: return get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_mouse_position()
func finger(role: String) -> Dictionary:
	for f in fingers.values(): if f.role == role: return f
	return {}
func move_vec() -> Vector2:
	var v := Vector2.ZERO; var k := func(a, b): return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0
	v = Vector2(k.call(KEY_D, KEY_RIGHT) - k.call(KEY_A, KEY_LEFT), k.call(KEY_S, KEY_DOWN) - k.call(KEY_W, KEY_UP))
	var f := finger("stick")
	if f: v = (f.at - f.start) / 38.0; if v.length() < 0.18: v = Vector2.ZERO
	return v.limit_length(1)
func aim_vec() -> Vector2:
	var f := finger("gun")
	if f and f.at.distance_to(f.start) > 16: return (f.at - f.start).normalized()
	return g.aim_at(g.me, world_mouse())
func firing() -> bool: return mouse_fire or not finger("gun").is_empty()
func throwing() -> bool: var f := finger("trap"); return rmb or (not f.is_empty() and f.at.distance_to(f.start) > 18)
func throw_point() -> Vector2:
	var f := finger("trap")
	if f: return g.me.position + (f.at - f.start) * Vector2(2.4, 2.4)
	return world_mouse()
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		touch = true
		if e.pressed: down(e.index, get_transform().affine_inverse() * e.position)
		else: lift(e.index)
	elif e is InputEventScreenDrag:
		if e.index in fingers:
			var f: Dictionary = fingers[e.index]; f.at = get_transform().affine_inverse() * e.position
			if f.role == "stick" and f.at.distance_to(f.start) > 46: f.start = f.at + (f.start - f.at).normalized() * 46
			if f.role == "gun": auto = f.at.distance_to(f.start) <= 16
	elif e is InputEventMouseMotion:
		if e.relative.length() > 0 and not touch: auto = false
	elif e is InputEventMouseButton:
		if touch: return
		auto = false
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				if not tap(get_transform().affine_inverse() * e.position): mouse_fire = playing()
			else: mouse_fire = false; pressed = ""
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			if e.pressed: rmb = playing()
			elif rmb:
				rmb = false
				if playing(): g.set_trap(g.me, world_mouse(), true)
	elif e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.physical_keycode
		if k in [KEY_ESCAPE, KEY_P] and g.state == "play": g.paused = not g.paused
		elif playing():
			if k == KEY_SPACE: g.dash(g.me, move_vec())
			elif k == KEY_E: g.set_trap(g.me, g.me.position, false)
			elif k == KEY_Q: g.ultimate(g.me)
			elif k == KEY_F: g.cast(g.me)
			elif k == KEY_R: g.start_reload(g.me)
		elif k in [KEY_1, KEY_2, KEY_3] and g.state == "break": pick(k - KEY_1)
		elif k == KEY_ENTER and g.state == "break": next()
func playing() -> bool: return g.state == "play" and not g.paused
func down(i: int, p: Vector2) -> void:
	if tap(p) or not playing(): return
	var d := dials()
	for k in ["spell", "trap", "dash", "ult", "gun"]:
		if p.distance_to(d[k][0]) < d[k][1] + (8 if k != "gun" else 14):
			if k == "dash": g.dash(g.me, move_vec())
			elif k == "ult": g.ultimate(g.me)
			elif k == "spell": g.cast(g.me)
			if k == "gun": auto = true
			fingers[i] = {"role": k, "start": p, "at": p}; return
	if p.x < size.x * 0.5 and finger("stick").is_empty(): fingers[i] = {"role": "stick", "start": p, "at": p}
func lift(i: int) -> void:
	pressed = ""
	if i not in fingers: return
	var f: Dictionary = fingers[i]
	if f.role == "trap" and playing():
		if f.at.distance_to(f.start) > 18: g.set_trap(g.me, throw_point(), true)
		else: g.set_trap(g.me, g.me.position, false)
	if f.role == "gun": auto = true
	fingers.erase(i)
func tap(p: Vector2) -> bool:
	for i in range(hits.size() - 1, -1, -1):
		if hits[i][0].has_point(p): pressed = hits[i][1]; g.play("click"); hits[i][2].call(); return true
	return false
func _notification(w: int) -> void:
	if (w == NOTIFICATION_APPLICATION_FOCUS_OUT or w == NOTIFICATION_APPLICATION_PAUSED) and g and g.state == "play" and not g.sim: g.paused = true; fingers.clear(); mouse_fire = false
# ---------------------------------------------------------------- actions
func pick(i: int) -> void: if i < g.offer.size(): g.picked = g.offer[i]
func next() -> void:
	if g.picked == "" and g.offer: return      # after 27 waves there are no new cards left
	if g.picked: g.owned[g.picked] = 1
	fingers.clear(); g.next_wave()
func start(h: String) -> void: fingers.clear(); feeds.clear(); lag = 1; g.start_run(h)
func toggle_sound() -> void: g.sound_on = not g.sound_on; AudioServer.set_bus_mute(0, not g.sound_on); g.save()
func feed(a: String, b: String, ic: String) -> void:
	feeds.append({"a": a, "b": b, "i": ic, "t": 3.0}); if feeds.size() > 4: feeds.pop_front()
func gain(k: String, n: int) -> void:
	for f in feeds: if f.get("k") == k: f.n += n; f.b = "+%d" % f.n; f.t = 2.2; return
	feed(k.capitalize(), "+%d" % n, "mat_" + k); feeds[-1].k = k; feeds[-1].n = n
func banner(a: String, b: String) -> void: ban = {"a": a, "b": b, "t": 4.2}
## keeps everything clear of the camera cut-out; menus shrink a little if they need the width
func fit() -> void:
	var v := get_viewport_rect().size; var inset := maxf(notch, web_edge * v.x)
	if OS.has_feature("ios"):
		var w := Vector2(DisplayServer.window_get_size()); var s := DisplayServer.get_display_safe_area()
		if w.x > w.y and s.size.x > 0: inset = maxf(0, maxf(s.position.x, w.x - s.end.x)) * v.x / w.x
	if v.x < v.y: inset = 0
	var wide := v.x - inset * 2; var k := 1.0 if g.state == "play" or inset == 0 else minf(1, wide / 844.0)
	position = Vector2(inset, 0); scale = Vector2(k, k); size = Vector2(wide, v.y) / k
func full() -> Rect2: return get_transform().affine_inverse() * get_viewport_rect()
func view() -> Transform2D: return get_transform().affine_inverse() * get_viewport().get_canvas_transform()
func _process(dt: float) -> void:
	edge_t -= dt
	if edge_t <= 0 and OS.has_feature("web"): edge_t = 0.5; var e = JavaScriptBridge.eval("window.nsInset ? nsInset() : 0", true); web_edge = float(e) if e != null else 0.0
	fit()
	ask = maxf(0, ask - dt)
	if g.paused: return
	if g.state == "play" and g.me: see_through(dt); learn()
	for f in feeds: f.t -= dt
	feeds = feeds.filter(func(f): return f.t > 0)
	if ban: ban.t -= dt; if ban.t <= 0: ban = {}
	if g.me: lag = move_toward(lag, g.me.hp / g.me.max_hp, dt * 0.4) if lag > g.me.hp / g.me.max_hp else g.me.hp / g.me.max_hp
# ---------------------------------------------------------------- drawing kit
func label(c: CanvasItem, p: Vector2, s: String, z: int, col := BONE, al := 0, line := false, f: Font = null) -> void:
	if f == null: f = bold
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; p.x -= [0.0, w / 2, w][al]
	if line: c.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, 4, Color(INK, col.a))
	c.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col)
func para(p: Vector2, s: String, z: int, w: float, col := SOFT, al := HORIZONTAL_ALIGNMENT_LEFT, n := 4) -> void: draw_multiline_string(semi, p, s, al, w, z, n, col)
func ring(p: Vector2, r: float, n: int, k: float, col: Color) -> void:
	var a0 := -PI * 1.25; var sp := PI * 1.5
	for i in n:
		var gap := minf(0.09, sp / n * 0.25) if n > 1 else 0.0; var a := a0 + sp * i / n + gap / 2; var b := a0 + sp * (i + 1) / n - gap / 2; var q := clampf(k - i, 0, 1)
		if q > 0: draw_arc(p, r, a, lerpf(a, b, q), 24, Color(col, col.a * (1.0 if q >= 1 else 0.45)), 4.4, true)
func dial(key: String, icon: String, iz: float, n: int, k: float, col: Color, cnt := "") -> void:
	var d: Array = dials()[key]; var p: Vector2 = d[0]; var r: float = d[1]; var held := not finger(key).is_empty(); var s := 0.95 if held else 1.0; var see := 1.0 - 0.6 * float(fades.get(key, 0.0)); var tint := Color(1, 1, 1, see)
	if lesson() == key: draw_arc(p, r + 9 + 3 * sin(Time.get_ticks_msec() / 130.0), 0, TAU, 40, VIO, 3.5, true)
	Art.part(self, "dial_%d" % r, p + Vector2(0, 2), s, tint, true); ring(p + Vector2(0, -1), r - 3.4, n, k, Color(col, see))
	Art.part(self, icon, p, iz / 64.0 * s, tint if k >= 1 or n == 1 and k > 0.99 else Color(1, 1, 1, 0.45 * see), true)
	if cnt: Art.part(self, "count", p + Vector2(0, r), 1, Color.WHITE, true); label(self, p + Vector2(0, r + 4), cnt, 12, Color("182022"), 1)
	if not touch: label(self, p + Vector2(0, -r - 8), {"gun": "Mouse", "trap": "E", "dash": "Space", "ult": "Q", "spell": "F"}[key], 13, SOFT, 1, true)
func bar(p: Vector2, w: float, h: float, v: float, col: Color, n := 0, l := 0.0) -> void:
	var k := h * 0.6; var q := func(x: float, y: float, a: float, b: float): return PackedVector2Array([p + Vector2(x + k, y), p + Vector2(x + k + a, y), p + Vector2(x + a, y + b), p + Vector2(x, y + b)])
	draw_colored_polygon(q.call(-2.0, -1.6, w + 4, h + 3.2), INK)
	if l > 0.005: draw_colored_polygon(q.call(0.0, 0.0, w * l, h), Color("f2e8d2"))
	if v > 0.005: draw_colored_polygon(q.call(0.0, 0.0, w * v, h), col); draw_line(p + Vector2(k, h * 0.25), p + Vector2(k + w * v - 1, h * 0.25), Color(1, 1, 1, 0.35), h * 0.2)
	for i in range(1, n): draw_line(p + Vector2(k + w * i / n, 0), p + Vector2(w * i / n, h), INK, 1.5)
func button(tex: String, name: String, p: Vector2, s: String, f: Callable, ink := BONE, z := 18, on := true, sub := "") -> void:
	var m: Array = Art.uim[tex]; var sz := Vector2(m[2], m[3]) / 3.0; var dn := 3.0 if pressed == name else 0.0
	Art.part(self, tex, p + Vector2(0, dn), 1, Color.WHITE if on else Color(0.62, 0.62, 0.62, 0.8)); var c := p + Vector2(sz.x / 2, (sz.y - 6) / 2 + dn)
	label(self, c + Vector2(0, z * 0.35 - (z * 0.38 if sub else 0.0)), s, z, Color(ink, 1.0 if on else 0.55), 1)
	if sub: label(self, c + Vector2(0, z * 0.82), sub, 11, Color(ink, 0.8), 1, false, semi)
	if on: hits.append([Rect2(p, sz), name, f])
func _draw() -> void:
	hits.clear()
	if size.x < size.y: draw_rect(full(), INK); portrait(); return
	match g.state:
		"title": title()
		"home": Station.draw(self)
		"talk": Station.talk(self)
		"after": Station.after(self)
		"play": battle(); if g.paused: pause()
		"break": shop()
		"won" when Story.now: Station.result(self, true)
		"over" when Story.now: Station.result(self, false)
		"won": battle(); result("The Foreman is down", "The station is safe for tonight. More rats are already moving.")
		"over": battle(); result("The watch is over" if g.left else "The squad has fallen", "Everything you found is in the station.")
func portrait() -> void:
	var c := size / 2; var k := size.x / 844.0 * 2.0; label(self, c + Vector2(0, -190 * k), "Ninth Squad", int(58 * k), BONE, 1, false, stencil); Art.part(self, "art_rook", c + Vector2(0, -70 * k), k, Color.WHITE, true)
	var a := -PI / 2 * (0.5 - 0.5 * cos(Time.get_ticks_msec() / 700.0)); draw_set_transform(c + Vector2(0, 90 * k), a, Vector2.ONE * k); draw_rect(Rect2(-20, -36, 40, 72), VIO, false, 4); draw_circle(Vector2(0, 28), 3, VIO); draw_set_transform(Vector2.ZERO)
	label(self, c + Vector2(0, 175 * k), "Turn your phone sideways", int(28 * k), BONE, 1)
func dim(a := 0.72) -> void: draw_rect(full(), Color(INK, a))
func title() -> void:
	dim(0.5); var x := size.x / 2; var h := size.y; var n := Story.next_up(); var all := Story.is_done(3, 5)
	label(self, Vector2(x, 66), "Ninth Squad", 58, BONE, 1, true, stencil); label(self, Vector2(x, 90), "Armed cats, a drowned city, and something below it.", 16, SOFT, 1, true, semi)
	for i in 2:
		var p := Vector2(x - 262 + i * 272, 98); var team := Save.pair(i == 1)
		Art.part(self, "p_big", p, 0.9); draw_rect(Rect2(p + Vector2(13, 13), Vector2(206, 122)), Color(INK, 0.55)); Art.part(self, "art_" + team[mini(i, team.size() - 1)], p + Vector2(116, 74), 0.66, Color.WHITE, true)
		label(self, p + Vector2(18, 158), ["Story", "The Long Watch"][i], 23, BONE, 0, false, stencil)
		var t: String = ["All chapters are finished. Hard missions are open." if all else "Chapter %d, %s. Next: %s." % [n[0] + 1, Story.CH[n[0]].title, Story.CH[n[0]].missions[n[1]].name], "Endless waves with a boss every five." + (" Best wave: %d." % g.best if g.best else "")][i]
		para(p + Vector2(18, 178), t, 14, 200); button("b_red" if i == 0 else "b_steel", ["story", "watch"][i], p + Vector2(17 if i == 0 else 37, 208), "Continue" if i == 0 and Save.d.done else "Begin" if i == 0 else "Stand watch", go.bind(["story", "watch"][i]))
	var tip := "Left thumb moves. Hold the gun to fire, drag it to aim. Tap the trap to set it, drag to throw." if touch else "WASD to move, mouse to shoot, Space to dash, E sets a trap, right mouse button throws it, F spell, Q ultimate."
	draw_rect(Rect2(full().position.x, h - 24, full().size.x, 24), Color(INK, 0.92)); label(self, Vector2(x, h - 7), tip, 13, SOFT, 1, true, semi)
	button("b_small", "sound", Vector2(12, 10), "Sound" if g.sound_on else "Muted", toggle_sound, BONE if g.sound_on else SOFT, 13)
func go(t: String) -> void: Station.enter(g); Station.tab = t
func sure() -> void:
	if ask <= 0: ask = 4.0; return
	ask = 0; g.paused = false
	if Story.now: leave()
	else: g.left = true; g.lose()
func leave() -> void:
	g.paused = false; g.finish(false); var t := "story" if Story.now else "watch"; Station.enter(g); Station.tab = t
func battle() -> void:
	var w := size.x; var m: Actor = g.me; if m == null: return
	var hurt := 1.0 - m.hp / m.max_hp
	if hurt > 0.65: draw_rect(full(), Color(0.8, 0.1, 0.05, (hurt - 0.65) * 0.35 * (0.7 + 0.3 * sin(g.run_time * 6))))
	if m.flash > 0: for q in [Rect2(0, 0, size.x, 10), Rect2(0, size.y - 10, size.x, 10), Rect2(0, 10, 10, size.y - 20), Rect2(size.x - 10, 10, 10, size.y - 20)]: draw_rect(q, Color(RED, 0.5))
	# hero and partner
	Art.part(self, "p_hero", Vector2(40, 7)); label(self, Vector2(66, 25), m.kind.capitalize(), 14); label(self, Vector2(188, 25), "%d / %d" % [ceil(m.hp), m.max_hp], 12, SOFT, 2)
	bar(Vector2(62, 30), 122, 8, m.hp / m.max_hp, RED, 8, lag); if m.shield > 0: bar(Vector2(62, 26.5), 122 * minf(1, m.shield / 60.0), 2.4, 1.0, RIFT)
	bar(Vector2(62, 43), 86, 4.6, clampf(1 - m.reload / Arsenal.GUNS[m.gun].reload, 0, 1) if m.reload > 0 else float(m.ammo) / m.mag, AMB, m.mag); Art.part(self, "face_" + m.kind, Vector2(36, 31), 1, Color.WHITE, true)
	var o: Actor = g.cats[1] if g.cats.size() > 1 else null
	if o: Art.part(self, "p_squad", Vector2(28, 62)); label(self, Vector2(50, 75), o.kind.capitalize(), 13); label(self, Vector2(136, 75), "Down" if o.down else "Bot", 13, RED if o.down else SOFT, 2, false, semi); bar(Vector2(49, 79), 84, 4.4, o.hp / o.max_hp, AMB if o.hp < o.max_hp * 0.4 else RED); Art.part(self, "face_" + o.kind, Vector2(26, 75), 0.62, Color.WHITE, true)
	# wave
	var x := w / 2; var boss_name: bool = g.boss == null and Story.now and Story.now.kind == "boss"; draw_line(Vector2(x - 70, 0), Vector2(x - 70, 9), Color("8e9b99"), 3); draw_line(Vector2(x + 70, 0), Vector2(x + 70, 9), Color("8e9b99"), 3)
	Art.part(self, "p_wave", Vector2(x - 106, 4)); var b = g.boss
	if b: label(self, Vector2(x, 27), b.title, 19, BONE, 1, false, stencil); bar(Vector2(x - 90, 34), 172, 9, b.hp / b.max_hp, RED, 4)
	elif boss_name: label(self, Vector2(x, 34), Story.now.name, 20, BONE, 1, false, stencil)
	elif Story.goal_mode():
		var tag: String = {"escort": "Cart", "hunt": "Target"}.get(Story.now.kind, ""); var tw := 46 if tag else 0
		label(self, Vector2(x, 27), Story.now.name, 17, BONE, 1, false, stencil); bar(Vector2(x - 90 + tw, 36), 172 - tw, 6, Story.share(g), RED if tag else RIFT); label(self, Vector2(x, 68), Story.note(g), 16, VIO, 1, true)
		if tag: label(self, Vector2(x - 90, 43), tag, 13, SOFT, 0, false, semi)
	else:
		label(self, Vector2(x, 28), "Wave %d" % (Story.part if Story.now else g.wave), 20, BONE, 1, false, stencil); var left: int = g.queue.size() + g.rats.size(); bar(Vector2(x - 88, 36), 132, 5.5, float(left) / maxi(1, g.total), AMB); label(self, Vector2(x + 90, 42), str(left), 13, BONE, 2); Art.part(self, "runner", Vector2(x + 60, 37), 0.34, Color.WHITE, true)
		if Story.now: label(self, Vector2(x - 90, 25), "of %d" % Story.now.get("parts", 1), 12, SOFT, 0, false, semi)
		else: for i in 4: draw_circle(Vector2(x - 86 + i * 10, 21), 3.4, AMB if i < (g.wave - 1) % 5 + 1 else INK)
		label(self, Vector2(x + 90, 25), "Boss next" if g.wave % 5 == 4 and not Story.now else "", 13, SOFT, 2, false, semi)
	# pouch
	Art.part(self, "p_scrap", Vector2(w - 152, 6)); Art.part(self, "mat_scrap", Vector2(w - 133, 23), 0.4, Color.WHITE, true); label(self, Vector2(w - 62, 29), str(g.pouch.scrap), 17, Color("ffd45a"), 2)
	if g.state == "play": button("b_pause", "pause", Vector2(w - 55, 6), "II", func(): g.paused = true, BONE, 16)
	for i in feeds.size():
		var f := feeds[i]; var y := 48 + i * 24; var a := minf(1, f.t * 2); draw_colored_polygon(PackedVector2Array([Vector2(w - 132, y), Vector2(w, y), Vector2(w, y + 21), Vector2(w - 140, y + 21)]), Color(INK, 0.72 * a))
		Art.part(self, f.i, Vector2(w - 121, y + 10), 0.32, Color(1, 1, 1, a), true); label(self, Vector2(w - 108, y + 15), f.a, 13, Color(BONE, a)); label(self, Vector2(w - 8, y + 15), f.b, 13, Color(Color("ffd45a"), a), 2)
	if g.state != "play": return
	# dials
	if touch:
		var f := finger("stick"); var c: Vector2 = f.start if f else Vector2(84, size.y - 78); var a := 1.0 if f else 0.55; Art.part(self, "stick", c, 1, Color(1, 1, 1, a), true); Art.part(self, "knob", c + ((f.at - f.start).limit_length(40) if f else Vector2.ZERO), 1, Color(1, 1, 1, a), true)
	dial("gun", Arsenal.GUNS[m.gun].icon, 58, m.mag, m.ammo, AMB, "%d / %d" % [m.ammo, m.mag] if m.reload <= 0 else "Reload")
	if g.core: var q: Vector2 = dials().gun[0] + Vector2(33, -31); draw_circle(q, 12, Color("5b6869")); draw_circle(q, 10, INK); Art.part(self, "el_" + g.core, q, 0.26, Color.WHITE, true)
	dial("trap", Arsenal.TRAPS[g.trap_kind].icon, 40, g.max_traps(), m.traps + (m.trap_t / 8 if m.traps < g.max_traps() else 0.0), RIFT, "%d / %d" % [m.traps, g.max_traps()])
	dial("dash", "dash", 54, 1, clampf(1 - m.dash_cd / 1.7, 0, 1), BONE); dial("ult", "collar_ninth", 28, 9, m.ult * 9, AMB)
	if g.spell: dial("spell", "el_" + g.spell, 32, 1, clampf(1 - g.spell_cd / 8.0, 0, 1), EL[g.spell], "%d s" % ceil(g.spell_cd) if g.spell_cd > 0 else "")
	if m.ult >= 1: label(self, dials().ult[0] + Vector2(32, 4), "Ready", 13, AMB, 0, true)
	if g.paused: return
	if g.intro_t > 0:
		var a := clampf(g.intro_t * 2, 0, 1); var s: String = (Story.now.name if Story.now and Story.part < 2 else "Wave %d" % (Story.part if Story.now else g.wave)) if g.boss == null else g.boss.title; label(self, Vector2(x, 96 if Story.goal_mode() else 88), s, 32, Color(BONE, a), 1, true, stencil)
		label(self, Vector2(x, 116 if Story.goal_mode() else 108), Story.now.goal if Story.now and not g.boss else {1: "Hold the street outside the fire station.", 2: "Troopers shoot. Watch for the red line.", 3: "Shields stop most bullets, but not mousetraps or rockets.", 4: "One more before the boss.", }.get(g.wave, g.boss.hint if g.boss else "They keep coming."), 16, Color(BONE, a), 1, true, semi)
	elif ban: var a := clampf(ban.t, 0, 1); label(self, Vector2(x, 88), ban.a, 30, Color(Color("ff9a5a"), a), 1, true, stencil); label(self, Vector2(x, 108), ban.b, 15, Color(BONE, a), 1, true, semi)
	if m.down: label(self, Vector2(x, 110), "You are down", 32, RED, 1, true, stencil); label(self, Vector2(x, 132), "%s is coming to get you." % (o.kind.capitalize() if o else "Nobody"), 15, SOFT, 1, true, semi)
	elif o and o.down: label(self, Vector2(x, 110), "%s is down. Stand close to help." % o.kind.capitalize(), 17, AMB, 1, true)
	teach()
	arrows()
# ---------------------------------------------------------------- lessons, one at a time, each until it has been done once
func lesson() -> String:
	if g.state != "play" or g.me == null or g.sim or g.me.down: return ""
	for k in ["move", "gun", "dash", "trap"]: if k not in Save.d.taught: return k
	if g.me.ult >= 1 and "ult" not in Save.d.taught: return "ult"
	if g.spell and g.spell_cd <= 0 and "spell" not in Save.d.taught: return "spell"
	return ""
func wait_for_lesson() -> bool: return Story.now and Story.now.id == "1-1" and Story.part == 1 and g.run_time < 14 and lesson() in ["move", "gun"]
func learn() -> void:
	var k := lesson()
	if k == "": return
	var ok: bool = {"move": g.did.get("move", 0.0) > 0.7, "gun": g.did.get("fire", 0.0) > 0.7, "dash": g.did.has("dash"), "trap": g.did.has("trap"), "ult": g.did.has("ult"), "spell": g.did.has("spell")}[k]
	if ok: Save.d.taught.append(k); g.play("pick"); g.save()
func teach() -> void:
	var k := lesson()
	if k == "" or (k not in ["move", "gun"] and g.rats_in(g.me.position, 70) >= 2): return      # no reading while rats bite
	var t: Array = {"move": ["Move with your left thumb", "Move with W, A, S and D"], "gun": ["Hold to fire. It aims by itself, drag to aim yourself.", "Hold the mouse button to fire"], "dash": ["Dash: nothing can hurt you while you dash", "Space: dash, nothing can hurt you meanwhile"], "trap": ["Tap to set a mousetrap, drag to throw it", "E sets a mousetrap, right button throws it"], "ult": ["Your ultimate is ready. Tap it.", "Your ultimate is ready. Press Q."], "spell": ["Tap to cast your spell", "F casts your spell"]}[k]
	var s: String = t[0 if touch else 1]; var w := bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 28; var at := Vector2(24, size.y - 172)
	if k != "move": var d: Array = dials()[k]; at = Vector2(d[0].x + d[1] + 14, d[0].y - 17) if k == "ult" else Vector2(d[0].x - d[1] - 16 - w, d[0].y - 17)
	if k == "gun" or k == "dash": at.y = dials().gun[0].y - 17; at.x = minf(at.x, dials().trap[0].x - 44 - w)
	elif k == "move" and touch: draw_arc(Vector2(84, size.y - 78), 60 + 3 * sin(Time.get_ticks_msec() / 130.0), 0, TAU, 40, VIO, 3.5, true)
	Station.box(self, Rect2(at, Vector2(w, 34)), Color(INK, 0.9), VIO, 2.0); label(self, at + Vector2(14, 23), s, 17)
## a dial turns see-through while something important stands behind it
func see_through(dt: float) -> void:
	var t := view(); var list: Array = []
	for r in g.rats: list.append([t * (r.position + Vector2(0, -34 if r is Boss else -12)), 48.0 if r is Boss else 10.0])
	for c in g.cats: list.append([t * (c.position + Vector2(0, -20)), 14.0])
	var aim := Story.aim_for(g) if Story.now else Vector2.INF
	if aim != Vector2.INF: list.append([t * aim, 20.0])
	var d := dials()
	for k in d: var on := list.any(func(q): return q[0].distance_to(d[k][0]) < d[k][1] + q[1]); fades[k] = move_toward(fades.get(k, 0.0), 1.0 if on else 0.0, dt * 5)
func goal_arrow(aim: Vector2) -> void:
	var t := view(); var p: Vector2 = t * aim; var bob := 4 * sin(Time.get_ticks_msec() / 160.0); var safe := Rect2(24, 74, size.x - 48, size.y - 98)
	if safe.has_point(p) and not (p.x < 215 and p.y < 175):
		var q := p + Vector2(0, -62 + bob); q.y = maxf(q.y, (98 if absf(p.x - size.x / 2) < 130 else 66) + bob); draw_colored_polygon(PackedVector2Array([q + Vector2(-17, -15), q + Vector2(17, -15), q + Vector2(0, 11)]), INK); draw_colored_polygon(PackedVector2Array([q + Vector2(-12, -12), q + Vector2(12, -12), q + Vector2(0, 6)]), VIO); return
	var c := size / 2; var d := (p - c).normalized(); var k := minf((size.x / 2 - 200) / maxf(absf(d.x), 0.001), (size.y / 2 - 96) / maxf(absf(d.y), 0.001)); var a := c + d * (k + bob); var n := d.orthogonal()
	draw_colored_polygon(PackedVector2Array([a + d * 25, a + n * 21 - d * 13, a - d * 5, a - n * 21 - d * 13]), INK); draw_colored_polygon(PackedVector2Array([a + d * 19, a + n * 15 - d * 9, a - d * 2, a - n * 15 - d * 9]), VIO)
	label(self, a - d * 32 + Vector2(0, 6), "%d m" % maxi(1, int(g.me.position.distance_to(aim) / 20)), 16, VIO, 1, true)
func arrows() -> void:
	if size.x < 50: return
	# show where the next rats or a fallen friend are when off screen
	var t := view(); var n := 0; var list: Array = []; var drawn: Array = []
	if g.boss: list.append([g.boss.position, RED])
	var aim := Story.aim_for(g) if Story.now else Vector2.INF
	if aim != Vector2.INF and not g.me.down: goal_arrow(aim)
	if g.cats.size() > 1 and g.cats[1].down: list.append([g.cats[1].position, AMB])
	if g.rats.size() < 7: for r in g.rats: list.append([r.position, RED])
	for q in list:
		var p: Vector2 = t * (q[0] + Vector2(0, -12)); if full().grow(-4).has_point(p) or n > 6: continue
		n += 1; var c := size / 2; var d := (p - c).normalized(); var k := minf((size.x / 2 - 22) / maxf(absf(d.x), 0.001), (size.y / 2 - 60) / maxf(absf(d.y), 0.001)); var a := c + d * k; var s := d.orthogonal() * 5
		if drawn.any(func(v): return v.distance_to(a) < 18): continue
		drawn.append(a)
		draw_colored_polygon(PackedVector2Array([a + d * 17, a + s, a - s]), INK); draw_colored_polygon(PackedVector2Array([a + d * 13, a + s * 0.7 + d, a - s * 0.7 + d]), q[1])
func pause() -> void:
	dim(); var x := size.x / 2; label(self, Vector2(x, 120), "Paused", 40, BONE, 1, true, stencil)
	button("b_red", "resume", Vector2(x - 99, 146), "Keep fighting", func(): g.paused = false); button("b_steel", "snd", Vector2(x - 79, 204), "Sound: on" if g.sound_on else "Sound: off", toggle_sound); button("b_steel", "quit", Vector2(x - 79, 262), ("Yes, leave" if ask > 0 else "Leave") if Story.now else "Yes, end it" if ask > 0 else "End the run", sure)
	if ask > 0: label(self, Vector2(x, 336), "You keep half of what you found." if Story.now else "Everything you found comes home.", 15, AMB, 1, true)
func shop() -> void:
	dim(0.8); var x := size.x / 2; var h := size.y; var top := h / 2 - 195
	label(self, Vector2(x, top + 34), "Wave %d cleared" % (Story.part if Story.now else g.wave), 27, BONE, 1, true, stencil); label(self, Vector2(x, top + 53), "Pick one Instinct for the squad." if g.offer else "You already have every Instinct.", 14, SOFT, 1, true, semi)
	for i in g.offer.size():
		var n: String = g.offer[i]; var d: Array = g.perks[n]; var on: bool = g.picked == n; var p := Vector2(x - 312 + i * 210, top + 60); var c: Color = FAM[d[0]][1]; var own := 0
		for q in g.owned: if g.perks[q][0] == d[0]: own += 1
		Art.part(self, "card_on" if on else "card", p); Art.part(self, "well", p + Vector2(13, 16)); draw_rect(Rect2(p + Vector2(20, 20), Vector2(162, 72)), Color(c, 0.14)); Art.part(self, PICS.get(n, FAM[d[0]][0]), p + Vector2(101, 57), 1.05, Color.WHITE, true)
		label(self, p + Vector2(101, 120), n, 19, BONE, 1); para(p + Vector2(16, 138), d[1], 13, 172, SOFT, HORIZONTAL_ALIGNMENT_CENTER, 3); label(self, p + Vector2(16, 193), d[0], 13, c)
		if own: label(self, p + Vector2(186, 193), "You have %d" % own, 13, SOFT, 2, false, semi)
		if on: draw_polyline(PackedVector2Array([p + Vector2(20, 1), p + Vector2(196, 1), p + Vector2(202, 7), p + Vector2(202, 187), p + Vector2(184, 205), p + Vector2(7, 205), p + Vector2(1, 199), p + Vector2(1, 20), p + Vector2(20, 1)]), RIFT, 2.6, true)
		hits.append([Rect2(p, Vector2(204, 208)), "pick%d" % i, pick.bind(i)])
	var y := top + 276
	for i in 3:
		var k: String = ["gun", "vest", "trap"][i]; var p := Vector2(x - 372 + i * 250, y); Art.part(self, "p_row", p); Art.part(self, [Arsenal.GUNS[g.me.gun].icon, "armor_bulwark_body", Arsenal.TRAPS[g.trap_kind].icon][i], p + Vector2(32, 32), 0.72, Color.WHITE, true)
		label(self, p + Vector2(62, 23), ["Guns", "Vests", "Traps"][i] + "  level %d" % (g.up[k] + 1), 14); label(self, p + Vector2(62, 38), ["+20% damage", "+20 health", "+25% damage"][i], 13, SOFT, 0, false, semi); var c: Dictionary = g.cost(k); var cx := p.x + 62
		for m in c: Art.part(self, "mat_" + m, Vector2(cx + 7, p.y + 49), 0.24, Color.WHITE, true); label(self, Vector2(cx + 17, p.y + 54), "%d/%d" % [g.pouch[m], c[m]], 13, BONE if g.pouch[m] >= c[m] else Color("ff9c86")); cx += 54
		button("b_small", "buy" + k, p + Vector2(172, 13), "Raise", g.buy.bind(k), BONE, 15, g.can_buy(k))
	for i in 4:
		var k: String = ["gun", "trap", "core", "spell"][i]; if not g.crate.has(k): continue
		var id: String = g.crate[k]; var p := Vector2(x + [-372, -238, 112, 246][i], y + 68); var d: Dictionary = Arsenal.GUNS[id] if k == "gun" else Arsenal.TRAPS[id] if k == "trap" else {"name": id.capitalize() + (" core" if k == "core" else " spell"), "icon": "el_" + id}
		var was: String = {"gun": "Swap your gun", "trap": "Swap your trap", "core": "Swap your core" if g.core else "New gun core", "spell": "Swap your spell" if g.spell else "New spell"}[k]
		var dn := 2.0 if pressed == k else 0.0; Art.part(self, "b_steel", p + Vector2(0, dn), 0.82); Art.part(self, d.icon, p + Vector2(20, 19 + dn), 0.46, Color.WHITE, true); label(self, p + Vector2(38, 17 + dn), d.name, 13 if d.name.length() < 15 else 12); label(self, p + Vector2(38, 31 + dn), was, 13, RIFT, 0, false, semi)
		hits.append([Rect2(p, Vector2(130, 44)), k, g.take.bind(k)])
	button("b_red", "next", Vector2(x - 99, y + 64), "Next wave" if g.picked or g.offer.is_empty() else "Pick an Instinct", next, BONE, 18, g.picked != "" or g.offer.is_empty())
func result(a: String, b: String) -> void:
	dim(0.78); var x := size.x / 2; var t := size.y / 2 - 195; Art.part(self, "art_foreman" if g.state == "won" else "art_" + g.hero, Vector2(x, t + 92), 0.75, Color.WHITE if g.state == "won" else Color(0.5, 0.5, 0.5), true)
	label(self, Vector2(x, t + 190), a, 34, BONE, 1, true, stencil); label(self, Vector2(x, t + 212), b, 15, SOFT, 1, true, semi)
	if g.state == "over":
		var n := 0
		for it in g.bag: if n < 5: Station.cell(self, Rect2(x + 120 + (n % 3) * 54, t + 34 + (n / 3) * 54, 50, 50), it); n += 1
		var cy := t + 48
		for m in g.pouch: Art.part(self, "mat_" + m, Vector2(x - 190, cy), 0.4, Color.WHITE, true); label(self, Vector2(x - 170, cy + 6), "+%d" % g.pouch[m], 17, BONE, 0, true); cy += 30
	var s := [["Wave", str(g.wave)], ["Rats beaten", str(g.kills)], ["By traps", str(g.trap_kills)], ["Time", "%d:%02d" % [int(g.run_time) / 60, int(g.run_time) % 60]], ["Best wave", str(g.best)]]
	for i in 5: var c := x + (i - 2) * 100; label(self, Vector2(c, t + 254), s[i][1], 26, RIFT, 1, true); label(self, Vector2(c, t + 272), s[i][0], 13, SOFT, 1, true, semi)
	if g.state == "won": button("b_red", "stay", Vector2(x - 206, t + 300), "Keep going", g.open_break, BONE, 18, true, "harder waves, a boss every five"); button("b_bone", "home", Vector2(x + 8, t + 300), "Go home", leave, Color("182022"), 18, true, "end the run here")
	else: button("b_red", "again", Vector2(x - 206, t + 300), "Try again", start.bind(g.hero)); button("b_steel", "home", Vector2(x + 28, t + 300), "To the station", leave)
