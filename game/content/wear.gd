class_name Wear
## Worn equipment on the cats: helmet, vest, gloves, boots and collar. Only looks, nothing in here touches the fight.
## bake/pack_wear.py writes the cats as SVG text, piece by piece (art/wear.json.gz). A cat's own mix is put together and drawn once, all seven poses into one small texture,
## then it is an ordinary sprite: no extra nodes, no layers, and flash, dash, lying down and both directions work by themselves.
const MODES := ["shown", "no helmet", "hidden"]
const KEEP := 10             # pictures kept, of each kind
const HEAD := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d"><g fill="none" stroke-width="2.8" stroke-linejoin="round" stroke-linecap="round">'
static var book := {}        # art/wear.json.gz
static var made := {}        # name of a fight picture -> texture
static var arms := {}        # the same for guns
static var big := {}         # and for portraits
const SLEEVES := ["storm", "plague", "rift", "trapper", "handler"]      # vests that are coats
## as bake/detail.py does it with filters: a dark line around everything and a warm light from the upper right
const FRAME := '<g transform="translate(%s %s) scale(%s) translate(%s %s)"><g fill="#0a1012" stroke="#0a1012" stroke-width="%s">%s</g><g transform="translate(%s %s)" fill="#84745f" stroke="#84745f">%s</g>%s</g>'
static func read() -> Dictionary:
	if book.is_empty(): book = JSON.parse_string(FileAccess.get_file_as_bytes("res://art/wear.json.gz").decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP).get_string_from_utf8())
	return book
## what a cat wears as a small plain dictionary {"head": "bulwark", "collar": "bell"}: this is all another phone needs to know
static func of(h: String) -> Dictionary:
	var l := {}; if want: for s in Save.SLOTS: l[s] = want[Save.HEROES.keys().find(h) % want.size()]
	if want or Watch.lent: return l      # the Night Order lends everyone the same armour
	for s in Save.worn(h): l[s] = Save.worn(h)[s].set
	if Save.d.collar.get(h, ""): l["collar"] = Save.d.collar[h]
	return l
## what is left of it with the player's switch
static func seen(look: Dictionary) -> Dictionary:
	var l := look.duplicate(); if Save.d.show == 2: l.clear()
	elif Save.d.show == 1: l.erase("head")
	return l
## the same with a piece put on for a look, the squad page shows it before it is worn
static func trying(h: String, it: Dictionary) -> Dictionary:
	var l := of(h); if it: l[it.slot] = it.set
	return l
static var want: Array = []      # test links: #wave-9-rook-bulwark, #station-3-4-storm-night: the cats look like these sets, one after the other
static func turn(g) -> void: Save.d.show = (int(Save.d.show) + 1) % 3; g.save(); again(g)
static func again(g) -> void: for c in g.cats: dress(c)
## a cat in the fight; called again after a change it is seen at once
static func dress(c: Actor) -> void:
	c.skin = skin(c.kind, seen(c.look)); if c.arm: hold(c, Arsenal.GUNS[c.gun].get("art", "hand_smg"))
## the gun in its paws: gloves, and the sleeve of a coat
static func hold(c: Actor, n: String) -> void: Art.put(c.arm, gun_skin(n, seen(c.look)))
static func gun_skin(n: String, l: Dictionary) -> String:
	var q := {}; for s in ["paws", "body"]: if l.get(s, "") and (s == "paws" or l[s] in SLEEVES): q[s] = l[s]
	if q.is_empty() or DisplayServer.get_name() == "headless" and not force or not read().guns.has(n): return n
	var m := name_of(n, q)
	if not arms.has(m):
		var im := draw_gun(n, q); if im == null: return n
		if arms.size() >= 24: var old: String = arms.keys()[0]; arms.erase(old); Art.man.erase(old); Art.tex.erase(old)
		arms[m] = ImageTexture.create_from_image(im); var g: Array = read().guns[n]; Art.man[m] = [0, 0, g[0] * 3, 126, g[1], 21, arms[m]]
	return m
static func draw_gun(n: String, l: Dictionary) -> Image:
	var g: Array = read().guns[n]; var o := parts(g[3], l, "o"); var z: float = 1 / g[2]
	return render(HEAD % [g[0], 42, g[0], 42] + FRAME % [g[1], 21, g[2], 0, -2, 2.8 + 1.1 * z, o, 0.35 * z, -0.35 * z, o, parts(g[3], l)], 3.0)
static func name_of(k: String, l: Dictionary) -> String:
	var a := [k]; for s in ["head", "body", "paws", "feet", "collar"]: a.append(l.get(s, ""))
	return "~" + "/".join(a)
static func bare(l: Dictionary, small: bool) -> bool: return l.keys().all(func(s): return l[s] == "" or small and s == "paws")
## the name under which Art knows the poses of this cat: <name>_1, <name>_w0 to _w5. "" = as it always was
static func skin(k: String, l: Dictionary) -> String:
	if DisplayServer.get_name() == "headless" and not force or not Save.HEROES.has(k) or bare(l, true): return ""
	l = l.duplicate(); l.erase("paws"); var n := name_of(k, l)
	if not made.has(n):
		var im := draw_fight(k, l); if im == null: return ""
		if made.size() >= KEEP: forget(made.keys()[0])
		made[n] = ImageTexture.create_from_image(im)
		for i in 7: Art.man[pose(n, i)] = [i * 210, 0, 210, 216, 36, 64, made[n]]
	return n
static var force := false    # tests draw without a screen
static func pose(n: String, i: int) -> String: return n + ("_1" if i == 0 else "_w%d" % (i - 1))
static func forget(n: String) -> void: made.erase(n); for i in 7: Art.man.erase(pose(n, i)); Art.tex.erase(pose(n, i))
## one drawing: texts and, for the small figures, their outlines
static func parts(a: Array, l: Dictionary, key := "t") -> String:
	var o := PackedStringArray(); var t: Array = read()[key]
	for q in a:
		if q is Array:
			var d: Dictionary = q[1]; var i := int(d.get(l.get(q[0], ""), d.get("", -1))); if i < 0: continue
			var s: String = t[i]; if key == "o": s = '<path d="%s"/>' % s if s else ""
			o.append('<g transform="translate(%s %s) scale(%s)">%s</g>' % [q[2], q[3], q[4], s] if q.size() > 2 else s)
		else: o.append(t[int(q)] if key == "t" else '<path d="%s"/>' % t[int(q)])
	return "".join(o)
static func draw_fight(k: String, l: Dictionary) -> Image:
	var s := HEAD % [490, 72, 490, 72]; var ps: Array = read().cats[k].fight
	for i in 7:
		var o := parts(ps[i], l, "o"); s += FRAME % [i * 70 + 36, 64, 0.4, -80, -148, 5.6, o, 1.1, -1.1, o, parts(ps[i], l)]
	return render(s, 3.0)
static func draw_big(k: String, l: Dictionary) -> Image: return render(HEAD % [160, 160, 160, 160] + parts(read().cats[k].art, l), 3.525)
static func render(s: String, z: float) -> Image:
	var im := Image.new(); if im.load_svg_from_string(s + "</g></svg>", z) != OK: push_error("a dressed cat could not be drawn"); return null
	return im
## the big picture of a cat with what it wears, in place of Art.part(h, "art_" + k, ...)
static func portrait(c: CanvasItem, k: String, p: Vector2, z := 1.0, col := Color.WHITE, look := of(k)) -> void:
	var l := seen(look); if bare(l, false): Art.part(c, "art_" + k, p, z, col, true); return
	var n := name_of(k, l)
	if not big.has(n):
		var im := draw_big(k, l); if im == null: Art.part(c, "art_" + k, p, z, col, true); return
		if big.size() >= KEEP: big.erase(big.keys()[0])
		big[n] = ImageTexture.create_from_image(im)
	c.draw_texture_rect(big[n], Rect2(p - Vector2(94, 94) * z, Vector2(188, 188) * z), false, col)
