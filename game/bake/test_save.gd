extends SceneTree
func _init() -> void:
	Story.pretend(2, 3); Save.d.pair = ["ash", "flint"]; Save.d.gun["ash"] = "nailer"; var a := Save.stats("rook"); var before := var_to_str(Save.d)
	var cf := ConfigFile.new(); Save.write(cf); cf.save("user://test_save.cfg")
	var c2 := ConfigFile.new(); assert(c2.load("user://test_save.cfg") == OK); Save.d = Save.fresh(); Save.open(c2)
	print("same after loading: ", var_to_str(Save.d) == before, "  stats same: ", str(Save.stats("rook")) == str(a), "  next: ", Story.next_up())
	var it: Dictionary = Save.d.stash[0]; var n: int = Save.d.stash.size(); Save.wear("rook", it); print("wear swaps: ", is_same(Save.worn("rook")[it.slot], it), " stash ", n, " -> ", Save.d.stash.size())
	var old := ConfigFile.new(); old.set_value("run", "best", 7); Save.open(old); print("old save opens as new story: ", Save.d.done.is_empty(), " heroes ", Save.d.heroes)
	var used := {}; for c in Story.CH: for m in c.missions: for o in m.opens: used[o[0] + ":" + str(o[1])] = 1; Story.opens_text(o)
	print("unlocks: ", used.size(), "  all guns: ", Arsenal.GUNS.keys().all(func(k): return k == "shotgun" or used.has("gun:" + k)), "  all traps: ", Arsenal.TRAPS.keys().all(func(k): return k == "snap" or used.has("trap:" + k)), "  all heroes: ", Save.HEROES.keys().all(func(k): return k == "rook" or used.has("hero:" + k)))
	print("all collars: ", Gear.COLLARS.keys().all(func(k): return used.has("collar:" + k)), "  pictures: ", Arsenal.GUNS.values().all(func(q): return q.icon != ""))
	DirAccess.remove_absolute("user://test_save.cfg"); quit()
