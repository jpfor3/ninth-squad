extends SceneTree
# pictures of the maps with their props, levers and first mission marks, without a screen: ./gd.sh --headless --script bake/mapsheet.gd -> bake/new/maps.png
func _init() -> void:
	var man := {}; var img := {}
	for n in ["sprites", "pack_jobs", "pack_detail", "pack_street", "pack_arsenal", "pack_story", "pack_guests", "pack_crew", "pack_gear", "pack_night", "pack_rooms", "pack_elements"]:
		if not FileAccess.file_exists("res://art/%s.json" % n): continue
		var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/%s.json" % n)); img[n] = Image.load_from_file("res://art/%s.png" % n); img[n].convert(Image.FORMAT_RGBA8)
		for k in j: man[k] = [j[k], n]
	var all := Image.create(1620, 1530, false, Image.FORMAT_RGBA8); var at := 0
	for i in [1, 2, 3, 4]:
		var g := Image.load_from_file(Maps.LIST[i].image); g.convert(Image.FORMAT_RGBA8); g.resize(1600, 1000, Image.INTERPOLATE_BILINEAR); var l: Array = Maps.LIST[i].props.duplicate()
		for q in Street.LEVERS[i]: l.append(["lever_%s_0" % Street.pic(q[0]), q[1].x, q[1].y])
		l.append(["rook_1", Maps.LIST[i].start.x, Maps.LIST[i].start.y]); l.append(["runner_1", 700, 440]); l.sort_custom(func(a, b): return a[2] < b[2])
		for p in l:
			if not man.has(p[0]): print("no picture ", p[0]); continue
			var m: Array = man[p[0]][0]; var s: Image = img[man[p[0]][1]].get_region(Rect2i(m[0], m[1], m[2], m[3])); s.resize(maxi(1, int(m[2] / 3)), maxi(1, int(m[3] / 3)), Image.INTERPOLATE_BILINEAR); g.blend_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), Vector2i(int(p[1] - m[4]), int(p[2] - m[5])))
		var c := g.get_region(Rect2i(0, 120, 1600, 880)); c.resize(800, 440, Image.INTERPOLATE_LANCZOS); all.blit_rect(c, Rect2i(0, 0, 800, 440), Vector2i((at % 2) * 810, (at / 2) * 450)); at += 1
	all.crop(1610, 890); all.save_png("res://bake/new/maps.png"); quit()
