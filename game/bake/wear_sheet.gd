extends SceneTree
# contact sheets of the worn equipment into bake/new/: ./gd.sh --headless --script bake/wear_sheet.gd -- [cats=rook,ash] [sets=storm,rift] [kind=art|fight|walk] [z=1] [name=x]
func _init() -> void:
	Art.setup(); Art.load_pack("pack_detail"); Save.d = Save.fresh(); Wear.force = true; var o := {}
	for a in OS.get_cmdline_user_args(): o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var cats: Array = Array(o.cats.split(",")) if o.has("cats") else Save.HEROES.keys(); var sets: Array = Array(o.sets.split(",")) if o.has("sets") else [""] + Save.SETS.keys()
	var kind: String = o.get("kind", "art"); var z := float(o.get("z", "1")); var cs: Array = Gear.COLLARS.keys(); var c := Vector2i(282, 282) if kind == "art" else Vector2i(210, 216) if kind == "fight" else Vector2i(1470, 216)
	c = Vector2i(Vector2(c) * z); var out := Image.create(c.x * sets.size(), c.y * cats.size(), false, Image.FORMAT_RGBA8); out.fill(Color("565b57")); var tt := 0; var n := 0
	if kind == "guns":
		var gs: Array = Wear.read().guns.keys(); out = Image.create(9 * 240, gs.size() * 126, false, Image.FORMAT_RGBA8); out.fill(Color("565b57"))
		for y in gs.size(): for x in 9: var im := Wear.draw_gun(gs[y], {} if x == 0 else {"paws": Save.SETS.keys()[x - 1], "body": Save.SETS.keys()[x - 1]}); out.blend_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(x * 240, y * 126))
		out.save_png("res://bake/new/wear_guns.png"); quit(); return
	for y in cats.size(): for x in sets.size():
		var l := {} if sets[x] == "" else {"head": sets[x], "body": sets[x], "paws": sets[x], "feet": sets[x]}; if o.has("collar") and l: l["collar"] = cs[(x + y) % cs.size()]
		var t := Time.get_ticks_usec(); var im := Wear.draw_big(cats[y], l) if kind == "art" else Wear.draw_fight(cats[y], l); tt += Time.get_ticks_usec() - t; n += 1
		if kind == "fight": im = im.get_region(Rect2i(0, 0, 210, 216))
		im.resize(c.x, c.y, Image.INTERPOLATE_LANCZOS); out.blend_rect(im, Rect2i(Vector2i.ZERO, c), Vector2i(c.x * x, c.y * y))
	out.save_png("res://bake/new/wear_%s.png" % o.get("name", kind)); print(n, " drawn, each ", tt / 1000.0 / n, " ms"); quit()
