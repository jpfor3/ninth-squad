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
var camera := 0            # side of the camera cut-out: -1 left, 1 right, 0 unknown
var notch := 0.0           # test link "-notch": width of a camera cut-out
var alarm := false         # low health
var pain := 0.0            # just hit, fades
var scrap_t := 0.0         # the scrap counter lights up
var least := 12            # smallest text in combat, larger on small phones
var hint_box := Rect2()
var ask := 0.0             # time left to confirm leaving
const FACES := {"foreman": ["foreman_1", 0.0, 0.0, 0.6], "colossus": ["colossus_1", 0.0, 0.0, 0.7], "brood": ["brood_1", 0.0, 0.0, 0.6], "king": ["king_1", 0.2, 0.0, 0.6], "conductor": ["conductor_1", 0.18, 0.02, 0.56],
	"piper": ["piper_1", 0.1, 0.0, 0.66], "diver": ["diver_1", 0.2, 0.0, 0.56], "lamps": ["lamps_1", 0.4, 0.1, 0.56]}      # sprite and the square around the face
const VIO := Color("d9a0ff")
const PICS := {"Pounce": "gear_night_feet", "Red Mist": "k_collar_blood", "Cornered": "gun_smg", "Slam the Door": "gear_bulwark_paws", "Weak Knees": "k_trap_wire", "Empty Chamber": "gun_pistols", "Long Night Eyes": "gear_night_head", "Thick Fur": "gear_night_body", "Landing Feet": "gear_runner_feet", "Warm Blood": "k_mat_vial",
	"Spare Springs": "k_trap_jump", "Minefield": "k_gadget_mine", "Bad Step": "trap_nails", "Exit Plan": "trap_snap", "Domino": "k_trap_plate", "Sharp Turn": "k_mat_rotor", "Finish It": "mat_claw", "Second Look": "mat_lens", "Lick Wounds": "gadget_medkit", "Scar Tissue": "k_mat_sinew", "Long Throw": "gear_runner_paws",
	"Short Recipe": "k_mat_coil", "Aftertaste": "k_mat_gland", "Loose Current": "k_mat_rift", "Shared Prey": "k_collar_twin", "Rear Guard": "gadget_barrier", "Many Paws": "k_collar_gold",
	"Hot Trail": "el_fire", "Close Shave": "collar_clock", "Held Breath": "gun_railgun", "Raised Hackles": "gear_plague_body", "Magpie": "mat_scrap", "Snap Reload": "trap_shock", "Charged Fur": "el_storm", "Relay": "gear_handler_paws"}
func _ready() -> void:
	touch = OS.has_feature("mobile") or OS.has_feature("web_ios") or OS.has_feature("web_android")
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
	Power.touched = Time.get_ticks_msec(); if not (e is InputEventScreenDrag or e is InputEventMouseMotion): Power.stale = true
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
				if not tap(get_transform().affine_inverse() * e.position): mouse_fire = playing() and not Drill.hides("gun")
			else: mouse_fire = false; pressed = ""
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			if e.pressed: rmb = playing() and not Drill.hides("trap")
			elif rmb:
				rmb = false
				if playing(): g.set_trap(g.me, world_mouse(), true)
	elif e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.physical_keycode
		if k in [KEY_ESCAPE, KEY_P] and g.state == "play":
			if g.paused: Team.resume(g)
			else: g.paused = true
		elif playing():
			if Drill.hides({KEY_SPACE: "dash", KEY_E: "trap", KEY_Q: "ult", KEY_F: "spell"}.get(k, "move")): pass
			elif k == KEY_SPACE: g.dash(g.me, move_vec())
			elif k == KEY_E: g.set_trap(g.me, g.me.position, false)
			elif k == KEY_Q: g.ultimate(g.me)
			elif k == KEY_F: g.cast(g.me)
			elif k == KEY_R: g.start_reload(g.me)
			elif k == KEY_C: Orders.next(g)
			elif k == KEY_V: Orders.call_ult(g)
		elif k in [KEY_1, KEY_2, KEY_3] and g.state == "break": pick(k - KEY_1)
		elif k == KEY_ENTER and g.state == "break": next()
func playing() -> bool: return g.state == "play" and not g.paused
func down(i: int, p: Vector2) -> void:
	if tap(p) or not playing(): return
	var d := dials()
	for k in ["spell", "trap", "dash", "ult", "gun"]:
		if Drill.hides(k): continue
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
func pick(i: int) -> void: if not Team.asks("pick", i) and i < g.offer.size(): g.picked = g.offer[i]; Watch.keep(g)
func next() -> void:
	if Team.asks("ready"): return
	if g.picked == "" and g.offer: return      # every place is taken and every card at its highest level
	if g.picked: Habits.gain(g, g.picked)
	fingers.clear(); Watch.go_on(g)
func start(h: String) -> void: fingers.clear(); feeds.clear(); lag = 1; g.start_run(h)
func toggle_sound() -> void: g.sound_on = not g.sound_on; g.save()
func toggle_shake() -> void: Feel.shaking = not Feel.shaking; Feel.buzz(g, 40); g.save()
func toggle_saver() -> void: Power.saving = not Power.saving; g.save()
func toggle_music() -> void: g.music_on = not g.music_on; g.save()
func feed(a: String, b: String, ic: String) -> void:
	feeds.append({"a": a, "b": b, "i": ic, "t": 3.0}); if feeds.size() > 4: feeds.pop_front()
func gain(k: String, n: int) -> void:
	if k == "scrap": scrap_t = 0.3; return      # the counter shows it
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
	var left := inset; var right := inset
	if g.state != "play" and inset > 0 and camera != 0: var thin := minf(inset, 20.0); left = inset if camera < 0 else thin; right = inset if camera > 0 else thin      # menus only avoid the side with the camera
	var wide := v.x - left - right; var k := 1.0 if g.state == "play" or inset == 0 else minf(1, wide / 844.0)
	var css: float = DisplayServer.window_get_size().x / maxf(0.5, DisplayServer.screen_get_scale()) / v.x; least = clampi(ceili(12.0 / maxf(0.1, css)), 12, 14) if css < 0.97 else 12
	position = Vector2(left, 0); scale = Vector2(k, k); size = Vector2(wide, v.y) / k
func full() -> Rect2: return get_transform().affine_inverse() * get_viewport_rect()
func view() -> Transform2D: return get_transform().affine_inverse() * get_viewport().get_canvas_transform()
func _process(dt: float) -> void:
	edge_t -= dt
	if edge_t <= 0 and OS.has_feature("web"): edge_t = 0.5; var e := str(JavaScriptBridge.eval("window.nsInset ? nsInset() : '0,0'", true)).split(","); web_edge = float(e[0]); camera = int(e[1]) if e.size() > 1 else 0
	fit()
	ask = maxf(0, ask - dt)
	if g.paused: return
	if g.state == "play" and g.me:
		seen_t += dt; if seen_t >= 0.05: see_through(seen_t); seen_t = 0.0
		learn()
	for f in feeds: f.t -= dt
	pain = 1.0 if g.me and g.me.flash > 0 and g.state == "play" else move_toward(pain, 0, dt * 4); scrap_t = move_toward(scrap_t, 0, dt)
	feeds = feeds.filter(func(f): return f.t > 0)
	if ban: ban.t -= dt; if ban.t <= 0: ban = {}
	if g.me: lag = move_toward(lag, g.me.hp / g.me.max_hp, dt * 0.4) if lag > g.me.hp / g.me.max_hp else g.me.hp / g.me.max_hp
# ---------------------------------------------------------------- drawing kit
## Every change between picture, shape and text, and between two sizes of text, costs a draw step. So while a fight is drawn, hold puts bars, rings,
## small pictures and text aside, and settle() draws them kind by kind: panels below, then bars, rings, pictures, text. Nothing of one kind lies on another out of this order.
var hold := false
var bars: Array = []; var rings: Array = []; var front: Array = []; var texts: Array = []
func settle() -> void:
	hold = false
	for q in bars:
		if q.size() == 4: draw_line(q[0], q[1], q[2], q[3], true)
		else: bar.callv(q)
	for q in rings: ring.callv(q)
	for q in front:
		if q[0] == "": draw_circle(q[1], q[2], q[3])
		else: Art.part(self, q[0], q[1], q[2], q[3], true)
	heap(self, texts); bars.clear(); rings.clear(); front.clear(); texts.clear()
func pic(n: String, p: Vector2, k := 1.0, col := Color.WHITE) -> void:
	if hold: front.append([n, p, k, col])
	else: Art.part(self, n, p, k, col, true)
## many labels, [place, text, size, colour, side, outline, font] each: all of one font and size together, the outlines first
func heap(c: CanvasItem, l: Array) -> void:
	var by := {}
	for q in l: by.get_or_add([q[6], q[2]], []).append(q)
	for k in by:
		var f: Font = k[0] if k[0] else bold; var z: int = k[1]
		for q in by[k]:
			if q[4]: var w := f.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; q[0].x -= w / 2 if q[4] == 1 else w
			if q[5]: c.draw_string_outline(f, q[0], q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, z, 4, Color(INK, q[3].a))
		for q in by[k]: c.draw_string(f, q[0], q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, z, q[3])
func label(c: CanvasItem, p: Vector2, s: String, z: int, col := BONE, al := 0, line := false, f: Font = null) -> void:
	if hold and c == self: texts.append([p, s, z, col, al, line, f]); return
	if f == null: f = bold
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; p.x -= [0.0, w / 2, w][al]
	if line: c.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, 4, Color(INK, col.a))
	c.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col)
func para(p: Vector2, s: String, z: int, w: float, col := SOFT, al := HORIZONTAL_ALIGNMENT_LEFT, n := 4) -> void: draw_multiline_string(semi, p, s, al, w, z, n, col)
func ring(key: String, p: Vector2, r: float, n: int, k: float, col: Color) -> void:
	if hold: rings.append([key, p, r, n, k, col]); return
	var all := clampi(floori(k), 0, n); Ink.marks(self, key, p, r, n, all, 4.4, col)
	if all < n and k > all: var s := Ink.span(n, all); draw_arc(p, r, s.x, lerpf(s.x, s.y, k - all), 24, Color(col, col.a * 0.45), 4.4, true)      # the one that fills up
func dial(key: String, icon: String, iz: float, n: int, k: float, col: Color, cnt := "") -> void:
	if Drill.hides(key): return
	var d: Array = dials()[key]; var p: Vector2 = d[0]; var r: float = d[1]; var held := not finger(key).is_empty(); var s := 0.95 if held else 1.0; var see := 1.0 - 0.6 * float(fades.get(key, 0.0)); var tint := Color(1, 1, 1, see)
	if lesson() == key: draw_arc(p, r + 9 + 3 * sin(Time.get_ticks_msec() / 130.0), 0, TAU, 40, VIO, 3.5, true)
	Art.part(self, "dial_%d" % r, p + Vector2(0, 2), s, tint, true); ring(key, p + Vector2(0, -1), r - 3.4, n, k, Color(col, see))
	pic(icon, p, iz / 64.0 * s, tint if k >= 1 or n == 1 and k > 0.99 else Color(1, 1, 1, 0.45 * see))
	if cnt: pic("count", p + Vector2(0, r)); label(self, p + Vector2(0, r + 4), cnt, tz(12), Color("182022"), 1)
	if not touch: label(self, p + (Vector2(-r - 11, 5) if key == "spell" else Vector2(0, -r - 8)), {"gun": "Mouse", "trap": "E", "dash": "Space", "ult": "Q", "spell": "F"}[key], 13, SOFT, 1, true)
## four corners at once go together with the others and with plain lines, a polygon never does
func slant(p: Vector2, a: float, b: float, k: float, col: Color) -> void: draw_primitive(PackedVector2Array([p + Vector2(k, 0), p + Vector2(k + a, 0), p + Vector2(a, b), p + Vector2(0, b)]), [col], [])
func bar(p: Vector2, w: float, h: float, v: float, col: Color, n := 0, l := 0.0) -> void:
	if hold: bars.append([p, w, h, v, col, n, l]); return
	var k := h * 0.6; slant(p + Vector2(-2, -1.6), w + 4, h + 3.2, k, INK)
	if l > 0.005: slant(p, w * l, h, k, Color("f2e8d2"))
	if v > 0.005: slant(p, w * v, h, k, col); draw_line(p + Vector2(k, h * 0.25), p + Vector2(k + w * v - 1, h * 0.25), Color(1, 1, 1, 0.35), h * 0.2)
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
	if Meet.on and Team.stage: Meet.draw(self); return
	match g.state:
		"title": Menus.title(self)
		"home": Station.draw(self)
		"talk": Station.talk(self)
		"after": Station.after(self)
		"team": Lobby.draw(self)
		"over" when Team.stage != "": Lobby.over(self)
		"play": hold = true; battle(); settle(); if g.paused: Menus.pause(self); TeamHud.pause(self)
		"break" when Team.on: TeamHud.shop(self)
		"street" when Team.on: TeamHud.street(self)
		"break": Menus.shop(self)
		"street": Watch.choose(self)
		"won" when Story.now: Station.result(self, true)
		"over" when Story.now: Station.result(self, false)
		"won", "over": Menus.run_over(self)
func portrait() -> void:
	var c := size / 2; var k := size.x / 844.0 * 2.0; label(self, c + Vector2(0, -190 * k), "Ninth Squad", int(58 * k), BONE, 1, false, stencil); Art.part(self, "art_rook", c + Vector2(0, -70 * k), k, Color.WHITE, true)
	var a := -PI / 2 * (0.5 - 0.5 * cos(Time.get_ticks_msec() / 700.0)); draw_set_transform(c + Vector2(0, 90 * k), a, Vector2.ONE * k); draw_rect(Rect2(-20, -36, 40, 72), VIO, false, 4); draw_circle(Vector2(0, 28), 3, VIO); draw_set_transform(Vector2.ZERO)
	label(self, c + Vector2(0, 175 * k), "Turn your phone sideways", int(28 * k), BONE, 1)
## one line on a dark strip, readable over any crowd
func strip(c: Vector2, s: String, z: int, col: Color) -> void:
	var w := bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x + 24; draw_rect(Rect2(c.x - w / 2, c.y - z * 0.72, w, z * 1.44), Color(INK, 0.78)); label(self, c + Vector2(0, z * 0.36), s, z, col, 1)
## a soft frame at the real edge of the screen, also beside a camera cut-out
func glow(col: Color, k: float) -> void:
	var f := full(); var a := f.position; var b := f.end; var i := Rect2(a + Vector2(58, 40), f.size - Vector2(116, 80)); var p := i.position; var q := i.end; var on := Color(col, k); var off := Color(col, 0)
	for e in [[a, Vector2(b.x, a.y), Vector2(q.x, p.y), p], [Vector2(b.x, a.y), b, q, Vector2(q.x, p.y)], [b, Vector2(a.x, b.y), Vector2(p.x, q.y), q], [Vector2(a.x, b.y), a, p, Vector2(p.x, q.y)]]: draw_polygon(PackedVector2Array(e), PackedColorArray([on, on, off, off]))
## a panel behind which something stands lets it show through; text and bars stay solid
func panel(n: String, p: Vector2) -> void: Art.part(self, n, p, 1, Color(1, 1, 1, 1 - 0.55 * float(fades.get(n, 0.0))))
func tops() -> Dictionary: return {"p_hero": Rect2(16, 7, 184, 52), "p_squad": Rect2(14, 62, 134, 36), "p_wave": Rect2(size.x / 2 - 106, 4, 212, 56), "p_scrap": Rect2(size.x - 152, 6, 150, 40)}
func tz(z: int) -> int: return maxi(z, least)
func dim(a := 0.72) -> void: draw_rect(full(), Color(INK, a))
func go(t: String) -> void: Station.enter(g); Station.tab = t
func sure() -> void:
	if ask <= 0: ask = 4.0; return
	ask = 0; g.paused = false
	if Team.on: Team.quit(g); return
	if Story.now: leave()
	else: g.left = true; g.lose()
func leave() -> void:
	if Drill.on(): Drill.close(g); return
	g.paused = false; g.finish(false); var t := "story" if Story.now else "watch"; Station.enter(g); Station.tab = t
func battle() -> void:
	var w := size.x; var m: Actor = g.me; if m == null: return
	var part := m.hp / m.max_hp; alarm = not m.down and part < (0.35 if alarm else 0.3)
	if alarm: glow(Color("d62212"), 0.48 + 0.12 * sin(g.run_time * TAU))
	if pain > 0: glow(RED, 0.45 * pain)
	# hero and partner
	panel("p_hero", Vector2(40, 7)); if alarm: Kit.frame(self, Rect2(41, 8, 157, 47), RED, 2, 8)
	label(self, Vector2(66, 25), m.kind.capitalize(), 14); label(self, Vector2(188, 25), "%d / %d" % [ceil(m.hp), m.max_hp], tz(12) + (1 if alarm else 0), Kit.DOWN if alarm else SOFT, 2)
	bar(Vector2(62, 30), 122, 8, m.hp / m.max_hp, RED, 8, lag); if m.shield > 0: bar(Vector2(62, 26.5), 122 * minf(1, m.shield / 60.0), 2.4, 1.0, RIFT)
	bar(Vector2(62, 43), 86, 4.6, clampf(1 - m.reload / Arsenal.GUNS[m.gun].reload, 0, 1) if m.reload > 0 else float(m.ammo) / m.mag, AMB, m.mag); pic("face_" + m.kind, Vector2(36, 31))
	var o: Actor = g.cats[1] if g.cats.size() > 1 and not Team.on else null
	if o: panel("p_squad", Vector2(28, 62)); label(self, Vector2(50, 75), o.kind.capitalize(), 13); label(self, Vector2(136, 75), "Down" if o.down else "Bot", 13, RED if o.down else SOFT, 2, false, semi); bar(Vector2(49, 79), 84, 4.4, o.hp / o.max_hp, AMB if o.hp < o.max_hp * 0.4 else RED); pic("face_" + o.kind, Vector2(26, 75), 0.62)
	# wave
	var x := w / 2; var boss_name: bool = g.boss == null and Story.now and Story.now.kind == "boss"; draw_line(Vector2(x - 70, 0), Vector2(x - 70, 9), Color("8e9b99"), 3); draw_line(Vector2(x + 70, 0), Vector2(x + 70, 9), Color("8e9b99"), 3)
	panel("p_wave", Vector2(x - 106, 4)); var b = g.boss
	if b is Colossus and b.left() > 0:
		label(self, Vector2(x, 25), b.title, 17, BONE, 1, false, stencil)
		for i in 4:
			var q := Vector2(x - 88 + i * 44, 32); bar(q, 37, 7, maxf(0, b.plate_hp[i]) / b.plate_max, Color("c9d3d2")); if b.plate_hp[i] <= 0: for s in [-1, 1]: bars.append([q + Vector2(16, 3.5 - 3 * s), q + Vector2(25, 3.5 + 3 * s), RED, 2])
		bar(Vector2(x - 89, 44.5), 172, 3, b.hp / b.max_hp, Color("8a3a30")); strip(Vector2(x, 68), "Break the plates: %d left" % b.left(), tz(14), VIO)
	elif b: label(self, Vector2(x, 27), b.title, 19, BONE, 1, false, stencil); bar(Vector2(x - 90, 34), 172, 9, b.hp / b.max_hp, RED, King.ACTS if b is King else 4)
	elif boss_name: label(self, Vector2(x, 34), Story.now.name, 20, BONE, 1, false, stencil)
	elif Drill.on():
		label(self, Vector2(x, 27), Story.now.name, 17, BONE, 1, false, stencil); for i in 6: bar(Vector2(x - 90 + i * 30.2, 36), 25, 7, 1.0 if i < Drill.at else 0.0, RIFT)
		if Drill.text(): strip(Vector2(x, 68), Drill.text(), tz(15), VIO)
		Kit.act(self, Rect2(16, 66, 118, 34), "skip", "Skip practice", Drill.close.bind(g), "steel", 14, true, 6)
	elif Story.goal_mode():
		var tag: String = {"escort": "Cart", "hunt": "Target", "guard": Story.now.get("what", "").capitalize()}.get(Story.now.kind, ""); var tw := maxi(46, int(Kit.wide(self, tag, 13, semi)) + 8) if tag else 0
		label(self, Vector2(x, 27), Story.now.name, 17, BONE, 1, false, stencil); var kind: String = Story.now.kind
		if kind in ["points", "carry"] and Story.spots:
			var c: int = Story.spots.size(); var pw := (176.0 - c * 5) / c
			for i in c: var s: Dictionary = Story.spots[i]; bar(Vector2(x - 90 + i * (pw + 5), 36), pw, 7, 1.0 if s.ok else float(s.v) if kind == "points" else 0.5 if s.got else 0.0, RIFT if s.ok else VIO)
		else: var hot: bool = kind in ["escort", "guard"] and g.run_time < Story.cart_hit and fmod(g.run_time, 0.3) < 0.15; bar(Vector2(x - 90 + tw, 36), 172 - tw, 6, Story.health() if kind == "guard" else Story.share(g), Color("ffd9cf") if hot else RED if tag else RIFT)
		strip(Vector2(x, 68), Story.note(g), tz(14), Kit.DOWN if kind in ["escort", "guard"] and g.run_time < Story.cart_hit else VIO)
		if kind == "escort" and is_instance_valid(Story.cart):      # how far along the route
			var k: float = 1 - clampf(Story.cart.position.distance_to(Story.home) / maxf(1, Story.cart_from.distance_to(Story.home)), 0, 1); var l := Vector2(x - 80, 95); draw_line(l, l + Vector2(160, 0), INK, 7, true); draw_line(l, l + Vector2(160, 0), Color("5d696c"), 3, true); draw_line(l, l + Vector2(160 * k, 0), VIO, 3, true)
			draw_circle(l + Vector2(160, 0), 5, INK); draw_circle(l + Vector2(160, 0), 3.4, VIO); Art.blit(self, "cart_1", l + Vector2(160 * k, 7), 0.36)
		if tag: label(self, Vector2(x - 90, 43), tag, 13, SOFT, 0, false, semi)
	else:
		label(self, Vector2(x, 28), "Wave %d" % (Story.part if Story.now else g.wave), 20, BONE, 1, false, stencil); var left: int = g.queue.size() + g.rats.size(); bar(Vector2(x - 88, 36), 132, 5.5, float(left) / maxi(1, g.total), AMB); label(self, Vector2(x + 90, 42), str(left), 13, BONE, 2); pic("runner", Vector2(x + 60, 37), 0.34)
		if Story.now: label(self, Vector2(x - 90, 25), "of %d" % Story.now.get("parts", 1), 12, SOFT, 0, false, semi)
		else:
			Ink.run(self); for i in 4: Ink.disc(Vector2(x - 86 + i * 10, 21), 3.4, AMB if i < (g.wave - 1) % 5 + 1 else INK)
			Ink.stop()
		label(self, Vector2(x + 90, 25), "Boss next" if not Story.now and g.wave % 5 == 4 and not Watch.weekly(g, "bosses") else "", 13, SOFT, 2, false, semi)
	if b is Colossus and b.left() == 0: strip(Vector2(x, 68), "Core open", tz(14), RIFT)
	elif b and b.note(): strip(Vector2(x, 68), b.note(), tz(14), RIFT)
	# pouch
	panel("p_scrap", Vector2(w - 152, 6)); Art.part(self, "mat_scrap", Vector2(w - 133, 23), 0.4, Color.WHITE, true); label(self, Vector2(w - 62, 29), str(g.pouch.scrap), 17 + int(scrap_t * 10), Color("ffd45a").lerp(Color.WHITE, scrap_t / 0.3), 2)
	if g.state == "play": button("b_pause", "pause", Vector2(w - 55, 6), "II", func(): g.paused = true, BONE, 16)
	for i in feeds.size():
		var f := feeds[i]; var y := 48 + i * 24; var a := minf(1, f.t * 2); draw_primitive(PackedVector2Array([Vector2(w - 132, y), Vector2(w, y), Vector2(w, y + 21), Vector2(w - 140, y + 21)]), [Color(INK, 0.72 * a)], [])
		pic(f.i, Vector2(w - 121, y + 10), 0.32, Color(1, 1, 1, a)); label(self, Vector2(w - 108, y + 15), f.a, tz(13), Color(BONE, a)); label(self, Vector2(w - 8, y + 15), f.b, tz(13), Color(Color("ffd45a"), a), 2)
	if g.state != "play": return
	# dials
	if touch:
		var f := finger("stick"); var c: Vector2 = f.start if f else Vector2(84, size.y - 78); var a := 1.0 if f else 0.55; Art.part(self, "stick", c, 1, Color(1, 1, 1, a), true); Art.part(self, "knob", c + ((f.at - f.start).limit_length(40) if f else Vector2.ZERO), 1, Color(1, 1, 1, a), true)
	dial("gun", Arsenal.GUNS[m.gun].icon, 58, m.mag, m.ammo, AMB, "%d / %d" % [m.ammo, m.mag] if m.reload <= 0 else "Reload")
	if g.core: var q: Vector2 = dials().gun[0] + Vector2(33, -31); front.append(["", q, 12.0, Color("5b6869")]); front.append(["", q, 10.0, INK]); pic("el_" + g.core, q, 0.26)
	dial("trap", Arsenal.TRAPS[g.trap_kind].icon, 40, g.max_traps(m), m.traps + (m.trap_t / 8 if m.traps < g.max_traps(m) else 0.0), RIFT, "%d / %d" % [m.traps, g.max_traps(m)])
	dial("dash", "dash", 54, 1, clampf(1 - m.dash_cd / 1.7, 0, 1), BONE); dial("ult", "collar_ninth", 28, 9, m.ult * 9, AMB)
	if g.spell: dial("spell", "el_" + g.spell, 32, 1, clampf(1 - g.spell_cd / 8.0, 0, 1), EL[g.spell], "%d s" % ceil(g.spell_cd) if g.spell_cd > 0 else "")
	if m.ult >= 1 and not Drill.hides("ult"): label(self, dials().ult[0] + Vector2(32, 4), "Ready", 13, AMB, 0, true)
	settle()      # the rest may lie on top
	if g.paused: return
	if g.intro_t > 0:
		var a := clampf(g.intro_t * 2, 0, 1); var s: String = (Story.now.name if Story.now and Story.part < 2 else "Wave %d" % (Story.part if Story.now else g.wave)) if g.boss == null else g.boss.title; label(self, Vector2(x, 96 if Story.goal_mode() else 88), s, 32, Color(BONE, a), 1, true, stencil)
		label(self, Vector2(x, 116 if Story.goal_mode() else 108), Story.now.goal if Story.now and not g.boss else Watch.line(g) if Watch.line(g) else {1: "Hold the street outside the fire station.", 2: "Troopers shoot. Watch for the red line.", 3: "Shields stop most bullets, but not mousetraps or rockets.", 4: "One more before the boss.", }.get(g.wave, g.boss.hint if g.boss else "They keep coming."), 16, Color(BONE, a), 1, true, semi)
	elif ban:
		var a := clampf(ban.t, 0, 1); var y := 88 + (43 if Story.goal_mode() and Story.now.kind == "escort" else 24 if Story.goal_mode() or b and b.note() or b is Colossus else 0); var bw := maxf(Kit.wide(self, ban.a, 28, stencil), Kit.wide(self, ban.b, 15, semi)) + 32
		draw_rect(Rect2(x - bw / 2, y - 25, bw, 54), Color(INK, 0.74 * a)); label(self, Vector2(x, y), ban.a, 28, Color(Color("ff9a5a"), a), 1, false, stencil); label(self, Vector2(x, y + 20), ban.b, 15, Color(BONE, a), 1, false, semi)
	elif Twist.ev and Twist.note(g): strip(Vector2(x, 72), Twist.note(g), tz(14), VIO)
	if Team.on: TeamHud.battle(self)
	elif m.down:
		draw_rect(Rect2(x - 150, 92, 300, 72), Color(INK, 0.78)); label(self, Vector2(x, 122), "You are down", 30, BONE, 1, false, stencil); label(self, Vector2(x, 141), ("%s is helping you" if m.revive > 0 else "%s is coming to get you") % o.kind.capitalize() if o and not o.down else "Nobody can help", 14, SOFT, 1, false, semi); bar(Vector2(x - 80, 149), 156, 7, m.revive, Color("a8ec84"))
	elif o and o.down: strip(Vector2(x, 105), "%s is down. Stand close to help." % o.kind.capitalize(), 17, AMB)
	arrows()
	teach()
	Orders.draw(self)
# ---------------------------------------------------------------- lessons, one at a time, each until it has been done once
func lesson() -> String:
	if g.state != "play" or g.me == null or g.sim or g.me.down or Team.drive: return ""
	if Drill.on(): return Drill.key()
	for k in ["move", "gun", "dash", "trap"]: if k not in Save.d.taught: return k
	if g.me.ult >= 1 and "ult" not in Save.d.taught: return "ult"
	if g.spell and g.spell_cd <= 0 and "spell" not in Save.d.taught: return "spell"
	return ""
func wait_for_lesson() -> bool: return Story.now and Story.now.id == "1-1" and Story.part == 1 and g.run_time < 14 and lesson() in ["move", "gun"]
func learn() -> void:
	if Drill.on(): return
	var k := lesson()
	if k == "": return
	var ok: bool = {"move": g.did.get("move", 0.0) > 0.7, "gun": g.did.get("fire", 0.0) > 0.7, "dash": g.did.has("dash"), "trap": g.did.has("trap"), "ult": g.did.has("ult"), "spell": g.did.has("spell")}[k]
	if ok: Save.d.taught.append(k); g.play("pick"); g.save()
func teach() -> void:
	hint_box = Rect2()
	var k := lesson()
	if k == "" or (k not in ["move", "gun"] and g.rats_in(g.me.position, 70) >= 2 and not Drill.on()): return      # no reading while rats bite
	var t: Array = {"move": ["Move with your left thumb", "Move with W, A, S and D"], "gun": ["Hold to fire. It aims by itself, drag to aim yourself.", "Hold the mouse button to fire"], "dash": ["Dash: nothing can hurt you while you dash", "Space: dash, nothing can hurt you meanwhile"], "trap": ["Tap to set a mousetrap, drag to throw it", "E sets a mousetrap, right button throws it"], "ult": ["Your ultimate is ready. Tap it.", "Your ultimate is ready. Press Q."], "spell": ["Tap to cast your spell", "F casts your spell"]}[k]
	var s: String = t[0 if touch else 1]; var w := bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 28; var at := Vector2(24, size.y - 172)
	if k != "move": var d: Array = dials()[k]; at = Vector2(d[0].x + d[1] + 14, d[0].y - 17) if k == "ult" else Vector2(d[0].x - d[1] - 16 - w, d[0].y - 17)
	if k == "gun" or k == "dash": at.y = dials().gun[0].y - 17; at.x = minf(at.x, dials().trap[0].x - 44 - w)
	elif k == "move" and touch: draw_arc(Vector2(84, size.y - 78), 60 + 3 * sin(Time.get_ticks_msec() / 130.0), 0, TAU, 40, VIO, 3.5, true)
	hint_box = Rect2(at, Vector2(w, 34)); Kit.box(self, hint_box, Color(INK, 0.94), Color(INK, 0.88), VIO, 2.0); label(self, at + Vector2(14, 23), s, 17)
## a dial turns see-through while something important stands behind it
var seen_t := 0.0
func see_through(dt: float) -> void:
	var t := view(); var list: Array = []
	for r in g.rats: list.append([t * (r.position + Vector2(0, -34 if r is Boss else -12)), 48.0 if r is Boss else 10.0])
	for c in g.cats: list.append([t * (c.position + Vector2(0, -20)), 14.0])
	var aim := Story.aim_for(g) if Story.now else Vector2.INF
	if aim != Vector2.INF: list.append([t * aim, 20.0])
	var d := dials()
	for k in d:
		var on := false; var at: Vector2 = d[k][0]; var wide: float = d[k][1]
		for q in list: if at.distance_to(q[0]) < wide + q[1]: on = true; break
		fades[k] = move_toward(fades.get(k, 0.0), 1.0 if on else 0.0, dt * 5)
	var up := tops()
	for k in up:
		var on := false; var r: Rect2 = up[k]
		for q in list: if r.grow(q[1]).has_point(q[0]): on = true; break
		fades[k] = move_toward(fades.get(k, 0.0), 1.0 if on else 0.0, dt * 5)
## arrows keep out of the button corner and off the lesson
func aside(a: Vector2, r: float) -> Vector2:
	if a.x > size.x - 190 - r and a.y > size.y - 190 - r: a = Vector2(a.x, size.y - 190 - r) if a.x > size.x - 60 else Vector2(size.x - 190 - r, a.y)
	if hint_box.has_area() and hint_box.grow(r * 0.8).has_point(a): a.y = hint_box.position.y - r
	return a
func boss_arrow(p: Vector2) -> void:
	var c := size / 2; var d := (p - c).normalized(); var k := minf((size.x / 2 - 34) / maxf(absf(d.x), 0.001), (size.y / 2 - 74) / maxf(absf(d.y), 0.001)); var a := aside(c + d * k, 30); var s := d.orthogonal()
	if a.y < 108: a.y = 108
	for q in [[29.0, 12.0, INK], [26.0, 9.0, RED]]: draw_colored_polygon(PackedVector2Array([a + d * q[0], a + d * 8 + s * q[1], a + d * 8 - s * q[1]]), q[2])
	draw_circle(a, 17, INK); draw_circle(a, 15, RED); draw_circle(a, 13, Color("1c2629")); var m: Array = Art.uim["mug_" + (g.boss.kind if FACES.has(g.boss.kind) else "foreman")]
	draw_texture_rect_region(Art.sheet(m), Rect2(a - Vector2(11, 11), Vector2(22, 22)), Rect2(m[0], m[1], m[2], m[3])); label(self, a + Vector2(0, 31), "%d m" % maxi(1, int(g.me.position.distance_to(g.boss.mark()) / 20)), 13, BONE, 1, true)
func goal_arrow(aim: Vector2) -> void:
	var t := view(); var p: Vector2 = t * aim; var bob := 4 * sin(Time.get_ticks_msec() / 160.0); var safe := Rect2(24, 74, size.x - 48, size.y - 98)
	if safe.has_point(p) and not (p.x < 215 and p.y < 175):
		var q := p + Vector2(0, -62 + bob); q.y = maxf(q.y, (108 if absf(p.x - size.x / 2) < 130 else 66) + bob); draw_colored_polygon(PackedVector2Array([q + Vector2(-17, -15), q + Vector2(17, -15), q + Vector2(0, 11)]), INK); draw_colored_polygon(PackedVector2Array([q + Vector2(-12, -12), q + Vector2(12, -12), q + Vector2(0, 6)]), VIO); return
	var c := size / 2; var d := (p - c).normalized(); var k := minf((size.x / 2 - 200) / maxf(absf(d.x), 0.001), (size.y / 2 - 96) / maxf(absf(d.y), 0.001)); var a := aside(c + d * (k + bob), 34); if absf(a.x - c.x) < 130: a.y = maxf(a.y, 112 + bob)
	var n := d.orthogonal()
	draw_colored_polygon(PackedVector2Array([a + d * 25, a + n * 21 - d * 13, a - d * 5, a - n * 21 - d * 13]), INK); draw_colored_polygon(PackedVector2Array([a + d * 19, a + n * 15 - d * 9, a - d * 2, a - n * 15 - d * 9]), VIO)
	label(self, a - d * 32 + Vector2(0, 6), "%d m" % maxi(1, int(g.me.position.distance_to(aim) / 20)), 16, VIO, 1, true)
func arrows() -> void:
	if size.x < 50: return
	# show where the next rats or a fallen friend are when off screen
	var t := view(); var n := 0; var list: Array = []; var drawn: Array = []
	if g.boss and not full().grow(-4).has_point(t * (g.boss.mark() + Vector2(0, -34))): boss_arrow(t * (g.boss.mark() + Vector2(0, -34)))
	var aim := Story.aim_for(g) if Story.now else Twist.aim(g)
	var to: Vector2 = t * aim if aim != Vector2.INF else Vector2.ZERO; var hid := not ban.is_empty() and to.y < 175 and absf(to.x - size.x / 2) < maxf(230, absf(to.y - size.y / 2) * 1.1)      # never across an explanation
	if aim != Vector2.INF and not g.me.down and not hid: goal_arrow(aim)
	if Team.on: list.append_array(TeamHud.arrows(g))
	elif g.cats.size() > 1 and g.cats[1].down: list.append([g.cats[1].position, AMB])
	elif g.cats.size() > 1 and Orders.now != "follow": list.append([g.cats[1].position, RIFT])
	if g.rats.size() < 7: for r in g.rats: if not r is Boss: list.append([r.position, RED])
	for q in list:
		var p: Vector2 = t * (q[0] + Vector2(0, -12)); if full().grow(-4).has_point(p) or n > 6: continue
		n += 1; var c := size / 2; var d := (p - c).normalized(); var k := minf((size.x / 2 - 22) / maxf(absf(d.x), 0.001), (size.y / 2 - 60) / maxf(absf(d.y), 0.001)); var a := aside(c + d * k, 12); var s := d.orthogonal() * 5; var face: bool = q.size() > 2
		if face and absf(a.x - c.x) < 165 and a.y < 100: a.y = 100      # under the banner
		if feeds and a.x > size.x - 158 and a.y < 56 + feeds.size() * 24: a.x = size.x - 158      # beside the finds, not on them
		if Team.on and a.x < 166 and a.y < 70 + (g.cats.size() - 1) * 25: a.x = 166      # and beside the friends' panels
		if drawn.any(func(v): return v.distance_to(a) < (28 if face else 18)): continue
		drawn.append(a)
		if face:
			s *= 1.7; draw_colored_polygon(PackedVector2Array([a + d * 24, a + d * 6 + s, a + d * 6 - s]), INK); draw_colored_polygon(PackedVector2Array([a + d * 20, a + d * 6 + s * 0.7, a + d * 6 - s * 0.7]), q[1]); draw_circle(a, 13, INK); draw_circle(a, 11.5, q[1]); draw_circle(a, 10, Color("1c2629")); Art.part(self, q[2], a, 0.36, Color.WHITE, true); continue
		draw_colored_polygon(PackedVector2Array([a + d * 17, a + s, a - s]), INK); draw_colored_polygon(PackedVector2Array([a + d * 13, a + s * 0.7 + d, a - s * 0.7 + d]), q[1])
