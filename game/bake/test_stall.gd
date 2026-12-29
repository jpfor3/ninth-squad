extends SceneTree
# the stall: no money loop, full stash, saving, opening; full backpack; experience in the Long Watch
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func different(a: Array) -> bool:      # three pieces, as many body parts as are open, nothing twice
	var sl := {}; var both := {}
	for q in a: sl[q.slot] = 1; both[q.set + q.slot] = 1
	return a.size() == 3 and both.size() == 3 and sl.size() == mini(3, Save.d.slots.size())
func money() -> int: return Save.d.bank.scrap
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	Save.mute = true
	Story.pretend(1, 0); Save.d.done.erase("2-5"); t("closed early", not Stall.is_open())
	Story.pretend(2, 0); t("open in chapter 3", Stall.is_open()); t("stock there", Save.d.stock.armour.size() == 3)
	Save.d.stock = {}; Station.enter(m); Station.set_tab("stall"); t("older save gets a stock", not Save.d.stock.is_empty())
	for rar in 5: for s in Save.SETS: for l in 6:      # bought and raised, then sold or taken apart: always a loss
		var it := {"set": s, "slot": "head", "rar": rar, "lvl": l}; var mat: String = Save.SETS[s].mat; var c := Stall.price(it); var sp := Save.spent(it); var paid: int = c.scrap + sp.scrap; var pm: int = c[mat] + sp.mat; var b := Save.scraps(it)
		t("sell %s" % it, Stall.worth(it) < paid); t("take apart %s" % it, b.scrap + b[mat] * 3 < paid + pm * 3)      # 3 = what Tick pays
		t("take apart, swap %s" % it, b.scrap < paid)
	for i in 800:
		if i == 400: Story.pretend(3, 5)
		Stall.roll(); var a: Array = Save.d.stock.armour; t("three different", different(a)); t("good quality", a.all(func(q): return q.rar in [1, 2, 3] and q.slot in Save.d.slots))
	Save.d.bank = {"scrap": 5000, "leather": 50, "powder": 50, "plate": 50}; Save.d.stash.clear(); Stall.at = 0; var it0: Dictionary = Save.d.stock.armour[0]; var p := Stall.price(it0); Stall.buy(m)
	t("buying", money() == 5000 - p.scrap and Save.d.stash.size() == 1 and Save.d.stock.armour[0].is_empty()); Stall.at = 0; Stall.buy(m); t("not twice", Save.d.stash.size() == 1)
	Stall.choose_piece(Save.d.stash[0]); var was := money(); Stall.sell(m); t("first tap asks", money() == was); Stall.sell(m); t("second tap sells", money() == was + Stall.SELL[it0.rar] and Save.d.stash.is_empty())
	was = money(); Stall.buy_mat(m, 0); t("bundle", money() == was - 200 and Save.d.stock.mats[0] == ""); Stall.buy_mat(m, 0); t("bundle once", money() == was - 200)
	while Save.d.stash.size() < Save.STASH: Save.d.stash.append({"set": it0.set, "slot": it0.slot, "rar": 0, "lvl": 0})
	Stall.roll(); was = money(); Stall.at = 1; Stall.buy(m); t("full stash blocks", money() == was); Stall.sell_junk(m); Stall.sell_junk(m); t("sell all", Save.d.stash.is_empty() and money() == was + 45 * Save.STASH)
	Save.d.bank = {"scrap": 100, "leather": 15, "powder": 0, "plate": 0}; Stall.give = "leather"; Stall.want = "plate"; Stall.swap(m); Stall.swap(m); t("swap", Save.d.bank.leather == 0 and Save.d.bank.plate == 5); Stall.restock(m); t("no credit", money() == 100)
	var cf := ConfigFile.new(); Save.write(cf); cf.save("user://t.cfg"); var st := var_to_str(Save.d.stock); var c2 := ConfigFile.new(); c2.load("user://t.cfg"); Save.d = Save.fresh(); Save.open(c2); t("stock saved", var_to_str(Save.d.stock) == st); DirAccess.remove_absolute("user://t.cfg")
	# backpack
	Story.pretend(3, 5); Story.leave(); m.start_run("rook"); m.bag.clear(); var cap: int = maxi(2, Save.d.bag); var set0: String = Save.SETS.keys()[0]
	for i in cap: m.find({"set": set0, "slot": "head", "rar": 0, "lvl": 0}, Vector2.ZERO)
	m.find({"set": set0, "slot": "body", "rar": 4, "lvl": 0}, Vector2.ZERO); t("best find kept", m.bag.size() == cap and m.bag.any(func(q): return q.rar == 4))
	m.find({"set": set0, "slot": "body", "rar": 0, "lvl": 0}, Vector2.ZERO); t("weak find gone", m.bag.size() == cap and m.bag.any(func(q): return q.rar == 4))
	# experience: wave 10 cleared from wave 1, lost in 11
	for q in [[1, 11, "over", 10, 160], [6, 10, "break", 5, 80], [1, 1, "over", 0, 0], [1, 5, "won", 5, 80], [1, 5, "over", 4, 40]]:
		m.start_run("rook"); var x: int = Save.d.xp.get("rook", 0); m.wave = q[1]; m.cleared = q[3]; m.state = q[2]; m.finish(false); t("experience %s got %d" % [q, Save.d.xp.get("rook", 0) - x], Save.d.xp.get("rook", 0) - x == q[4]); m.finish(false); t("once", Save.d.xp.get("rook", 0) - x == q[4])
	print("stall: ", ok, " fine, ", bad, " failed"); return true
