class_name Stall
## Tick's stall: buy armour and material, sell what you do not need, swap material. Opens after mission 2-5, new stock after a won mission or a long run.
const BONE := Kit.BONE
const SOFT := Kit.SOFT
const RIFT := Kit.RIFT
const AMB := Kit.AMB
const BUY := [[90, 3], [150, 4], [450, 8], [1200, 15], [2500, 30]]      # scrap and material by quality
const SELL := [45, 90, 130, 300, 600]
const BUNDLE := 200           # scrap for 10 of one material
const RESTOCK := 120
const MATS := ["leather", "powder", "plate"]
static var side := "buy"
static var at := -1           # chosen offer
static var pick := {}         # chosen piece of the stash
static var page := 0
static var give := "leather"
static var want := "plate"
static var sure := ""         # what a second tap would sell
static var said := ""
static func is_open() -> bool: return Save.d.done.has("2-5")
# ---------------------------------------------------------------- stock
static func quality() -> int:
	var r := randf()
	if Story.is_done(3, 5): return 3 if r < 0.35 else 2
	if Story.is_open(2, 0): return 3 if r < 0.1 else 2 if r < 0.55 else 1
	return 2 if r < 0.35 else 1
static func roll() -> void:
	if not is_open() or Save.d.slots.is_empty(): return
	var a := []; var lead: String = Save.pair(false)[0]; var worn := Save.worn(lead); var n := Save.sets(lead); var sets := Save.SETS.keys(); var best: String = sets.pick_random()
	for k in n: if n[k] > n.get(best, 0): best = k
	var gaps: Array = Save.d.slots.filter(func(s): return worn.get(s, {}).get("set", "") != best)      # one offer always continues the leader's set
	if gaps.is_empty(): gaps = Save.d.slots.duplicate(); gaps.sort_custom(func(x, y): return worn[x].rar < worn[y].rar); gaps = [gaps[0]]      # or replaces its weakest piece
	a.append({"set": best, "slot": gaps.pick_random(), "rar": quality(), "lvl": 0})
	while a.size() < 3:
		var it := {"set": sets.pick_random(), "slot": Save.d.slots.pick_random(), "rar": quality(), "lvl": 0}
		if not a.any(func(q): return q.slot == it.slot and (q.set == it.set or a.size() < Save.d.slots.size())): a.append(it)
	var m := MATS.duplicate(); m.sort_custom(func(x, y): return Save.d.bank[x] < Save.d.bank[y])
	Save.d.stock = {"armour": a, "mats": [m[0], m[1]], "new": true}; at = -1
static func price(it: Dictionary) -> Dictionary: return {"scrap": BUY[it.rar][0], Save.SETS[it.set].mat: BUY[it.rar][1]}
static func worth(it: Dictionary) -> int: return SELL[it.rar] + Save.spent(it).scrap / 2
static func junk() -> Array: return Save.d.stash.filter(func(it): return it.rar == 0 and it.lvl == 0)
# ---------------------------------------------------------------- actions
static func enter() -> void: at = -1; pick = {}; page = 0; sure = ""; said = ""; if is_open() and Save.d.stock.is_empty(): roll()
static func set_side(s: String) -> void: side = s; at = -1; pick = {}; page = 0; sure = ""; said = ""
static func choose(i: int) -> void: at = -1 if at == i else i; said = ""
static func choose_piece(it: Dictionary) -> void: pick = {} if pick and is_same(pick, it) else it; sure = ""; said = ""; it.erase("new")
static func set_page(i: int) -> void: page = i; sure = ""
static func set_give(m: String) -> void:
	if m == want: want = give
	give = m
static func set_want(m: String) -> void:
	if m == give: give = want
	want = m
static func buy(g) -> void:
	var a: Array = Save.d.stock.armour; if at < 0 or at >= a.size() or a[at].is_empty(): return
	var c := price(a[at]); if not Save.can_pay(c) or Save.d.stash.size() >= Save.STASH: return
	Save.pay(c); Save.keep(a[at]); a[at] = {}; at = -1; said = "Good eye. No returns."; done(g)
static func buy_mat(g, i: int) -> void:
	var m: String = Save.d.stock.mats[i]; if m == "" or Save.d.bank.scrap < BUNDLE: return
	Save.d.bank.scrap -= BUNDLE; Save.d.bank[m] += 10; Save.d.stock.mats[i] = ""; said = "Ten, counted twice."; done(g)
static func restock(g) -> void:
	if Save.d.bank.scrap < RESTOCK: return
	Save.d.bank.scrap -= RESTOCK; roll(); Save.d.stock.new = false; said = "Give me a minute. There."; done(g)
static func sell(g) -> void:
	if pick.is_empty(): return
	if sure != "one": sure = "one"; return
	Save.d.bank.scrap += worth(pick); drop(pick); pick = {}; sure = ""; said = "I know someone who wants this."; done(g)
static func drop(it: Dictionary) -> void:      # by identity, two pieces can be equal
	var s: Array = Save.d.stash; for i in s.size(): if is_same(s[i], it): s.remove_at(i); return
static func sell_junk(g) -> void:
	if sure != "all": sure = "all"; return
	for it in junk(): Save.d.bank.scrap += worth(it); drop(it)
	sure = ""; page = 0; said = "All of it? Fine."; done(g)
static func sell_mat(g, m: String) -> void: if Save.d.bank[m] >= 10: Save.d.bank[m] -= 10; Save.d.bank.scrap += 30; done(g)
static func swap(g) -> void: if Save.d.bank[give] >= 15: Save.d.bank[give] -= 15; Save.d.bank[want] += 5; said = "Fair is fair."; done(g)
static func done(g) -> void: g.play("reload"); g.save()
# ---------------------------------------------------------------- screen
static func draw(h, o: Vector2, tall: float) -> void:
	var g = h.g; var d := Save.d; if d.stock.is_empty(): roll()
	if d.stock.is_empty(): return
	if d.stock.new: d.stock.new = false; g.save()
	var full: bool = d.stash.size() >= Save.STASH; var more := tall - 324
	# Tick
	var a := o + Vector2(12, 55); Kit.plate(h, Rect2(a, Vector2(170, tall))); Kit.well(h, Rect2(a + Vector2(14, 14), Vector2(142, 128 + more * 0.5))); Art.part(h, Story.WHO.tick[1], a + Vector2(85, 80 + more * 0.25), 1.22, Color.WHITE, true); var y := 166 + more * 0.5
	h.label(h, a + Vector2(16, y), "Tick", 20, BONE, 0, false, h.stencil); h.label(h, a + Vector2(154, y), "trader", 13, SOFT, 2, false, h.semi); Kit.rule(h, a + Vector2(16, y + 8), 138)
	h.para(a + Vector2(16, y + 28), "Your stash is full. Sell me something first." if full else said if said else "I know where things fall off carts. Do not ask which." if side == "buy" else "Show me what you have.", 15, 140, Kit.DOWN if full else BONE, HORIZONTAL_ALIGNMENT_LEFT, 4)
	h.label(h, a + Vector2(16, tall - 32), "Stash", 13, SOFT, 0, false, h.semi); h.label(h, a + Vector2(154, tall - 32), "%d of %d" % [d.stash.size(), Save.STASH], 13, BONE, 2); h.bar(a + Vector2(16, tall - 25), 134, 5, d.stash.size() / float(Save.STASH), AMB if d.stash.size() >= 30 else RIFT)
	# buy or sell
	var b := o + Vector2(190, 55); Kit.plate(h, Rect2(b, Vector2(378, tall)))
	for i in 2: Kit.act(h, Rect2(b + Vector2(14 + i * 177, 12), Vector2(173, 34)), "side%d" % i, ["Buy", "Sell"][i], set_side.bind(["buy", "sell"][i]), "on" if side == ["buy", "sell"][i] else "steel", 16)
	if side == "buy": buying(h, b, tall)
	else: selling(h, b, tall)
	# swap and new stock
	var c := o + Vector2(576, 55); Kit.plate(h, Rect2(c, Vector2(256, tall))); Kit.head(h, c + Vector2(16, 29), "Swap", "15 of one for 5 of another")
	for r in 2:
		h.label(h, c + Vector2(16, 60 + r * 48), ["Give", "Get"][r], 14, SOFT, 0, false, h.semi)
		for i in 3: var m: String = MATS[i]; var q := Rect2(c + Vector2(56 + i * 62, 38 + r * 48), Vector2(57, 40)); var dn := Kit.act(h, q, "sw%d%s" % [r, m], "", (set_give if r == 0 else set_want).bind(m), "on" if m == [give, want][r] else "steel"); Art.part(h, "mat_" + m, q.get_center() + Vector2(-10, dn), 0.4, Color.WHITE, true); h.label(h, q.get_center() + Vector2(6, 5 + dn), ["15", "5"][r], 15)
	var ok: bool = d.bank[give] >= 15; Kit.act(h, Rect2(c + Vector2(16, 136), Vector2(224, 40)), "swap", "Swap" if ok else "You have %d %s" % [d.bank[give], give], swap.bind(g), "green", 16 if ok else 14, ok)
	y = 206 + more * 0.5; Kit.rule(h, c + Vector2(16, y - 18), 224); Kit.head(h, c + Vector2(16, y + 6), "New stock"); h.para(c + Vector2(16, y + 26), "Free after every won mission, and after a Long Watch of five waves or more.", 13, 226, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
	var rich: bool = d.bank.scrap >= RESTOCK; var s := Rect2(c + Vector2(16, tall - 62), Vector2(224, 42)); var dn := Kit.act(h, s, "restock", "", restock.bind(g), "steel", 15, rich); h.label(h, s.position + Vector2(68, 27 + dn), "Now, for", 15, BONE if rich else Kit.DIM); Kit.mat(h, s.position + Vector2(134, 27 + dn), "scrap", str(RESTOCK), AMB if rich else Kit.DOWN, 15)
static func cost(h, p: Vector2, c: Dictionary) -> void:      # centred, what is missing in light red
	var w := -10.0
	for m in c: w += 20 + Kit.wide(h, str(c[m]), 14)
	p.x -= w / 2 - 3
	for m in c: p.x += Kit.mat(h, p, m, str(c[m]), BONE if Save.d.bank[m] >= c[m] else Kit.DOWN, 14, 0.25) + 11
static func buying(h, b: Vector2, tall: float) -> void:
	var g = h.g; var d := Save.d; var lead: String = Save.pair(false)[0]; var more := tall - 324; var ch := 112 + more * 0.4
	for i in 3:
		var it: Dictionary = d.stock.armour[i]; var r := Rect2(b + Vector2(14 + i * 118, 54), Vector2(114, ch)); var mid := r.position.x + 57; var y := r.position.y + more * 0.2
		if it.is_empty(): Kit.well(h, r); h.label(h, r.get_center() + Vector2(0, 5), "Sold", 15, Kit.DIM, 1); continue
		var dn := Kit.act(h, r, "offer%d" % i, "", choose.bind(i), "on" if at == i else "steel", 15, true, 2); y += dn; Kit.cell(h, Rect2(mid - 24, y + 8, 48, 48), it, false, "up" if Station.better(it, [lead]) else "")
		var nm := Save.name_of(it); h.label(h, Vector2(mid, y + 73), nm, 14 if Kit.wide(h, nm, 14) < 106 else 12, Save.RAR[it.rar][1], 1); h.label(h, Vector2(mid, y + 87), Save.RAR[it.rar][0] + " " + Save.SLOTS[it.slot].to_lower(), 13, SOFT, 1, false, h.semi); cost(h, Vector2(mid, y + 104), price(it))
	var y := 172 + more * 0.4
	for i in 2:
		var m: String = d.stock.mats[i]; var r := Rect2(b + Vector2(14 + i * 177, y), Vector2(173, 38))
		if m == "": Kit.well(h, r); h.label(h, r.get_center() + Vector2(0, 5), "Sold", 14, Kit.DIM, 1); continue
		var ok: bool = d.bank.scrap >= BUNDLE; var dn := Kit.act(h, r, "mat%d" % i, "", buy_mat.bind(g, i), "steel", 15, ok, 2); Art.part(h, "mat_" + m, r.position + Vector2(20, 19 + dn), 0.42, Color.WHITE, true); h.label(h, r.position + Vector2(38, 24 + dn), "10 " + m, 15, BONE if ok else Kit.DIM); Kit.mat(h, r.position + Vector2(126, 24 + dn), "scrap", str(BUNDLE), AMB if ok else Kit.DOWN)
	y += 46; var w := Rect2(b + Vector2(14, y), Vector2(350, tall - y - 14)); Kit.well(h, w); var it: Dictionary = d.stock.armour[at] if at >= 0 else {}; var p := w.position + Vector2(12, (w.size.y - 92) / 2)
	if it.is_empty(): h.label(h, w.get_center() + Vector2(0, -4), "Tap a piece to see what it does.", 14, SOFT, 1, false, h.semi); Kit.arrow_up(h, w.get_center() + Vector2(-78, 15)); h.label(h, w.get_center() + Vector2(-64, 20), "More armour than %s wears" % Save.HEROES[lead].name, 13, SOFT, 0, false, h.semi); return
	about(h, p, it, lead); var c := price(it); var room: bool = d.stash.size() < Save.STASH; var can := Save.can_pay(c) and room; var z := Rect2(w.end - Vector2(104, w.size.y / 2 + 24), Vector2(94, 46)); Kit.act(h, z, "buyit", "Buy" if can else "" if room else "Stash full", buy.bind(g), "red", 19 if can else 13, can)
	if room and not can: h.label(h, z.position + Vector2(47, 19), "Need", 13, SOFT, 1, false, h.semi); Station.price(h, z.position + Vector2(47, 37), c, d.bank, 13)
## name, numbers against what the leader wears, and the set
static func about(h, p: Vector2, it: Dictionary, lead: String) -> void:
	var worn: Dictionary = Save.worn(lead).get(it.slot, {}); var df := Save.armour(it) - (Save.armour(worn) if worn else 0); var q: Dictionary = Save.SETS[it.set]; var n: int = Save.sets(lead).get(it.set, 0)
	h.label(h, p + Vector2(0, 18), Save.name_of(it), 16, Save.RAR[it.rar][1]); var s := "Armour %d" % Save.armour(it); h.label(h, p + Vector2(0, 37), s, 14); var x := Kit.wide(h, s, 14) + 7; h.label(h, p + Vector2(x, 37), "%+d for %s" % [df, Save.HEROES[lead].name], 14, Kit.UP if df > 0 else Kit.DOWN if df < 0 else SOFT)
	h.label(h, p + Vector2(0, 54), Save.bonus(it), 13, BONE, 0, false, h.semi); h.label(h, p + Vector2(0, 71), "%s set, %s wears %d" % [q.name, Save.HEROES[lead].name, n], 13, SOFT, 0, false, h.semi); var t: String = "Two: " + q.two if n < 2 else "Four: " + q.four; h.label(h, p + Vector2(0, 87), t, 13 if Kit.wide(h, t, 13, h.semi) < 228 else 11, RIFT, 0, false, h.semi)
static func selling(h, b: Vector2, tall: float) -> void:
	var g = h.g; var d := Save.d; var lead: String = Save.pair(false)[0]; var all: Array = d.stash.duplicate(); all.sort_custom(func(x, y): return Station.ahead(y, x)); var rows := 2 if tall < 372 else 3; var pages := maxi(1, ceili(all.size() / (rows * 6.0))); page = clampi(page, 0, pages - 1)
	for i in rows * 6:
		var r := Rect2(b + Vector2(35 + (i % 6) * 52.4, 55 + (i / 6) * 53), Vector2(47, 47)); var k := page * rows * 6 + i; var it: Dictionary = all[k] if k < all.size() else {}; Kit.cell(h, r, it, it and is_same(it, pick), "up" if it and Station.better(it, [lead]) else "")
		if it: h.hits.append([r.grow(2), "sell%d" % k, choose_piece.bind(it)])
	if pages > 1:
		for i in 2:
			var on := page > 0 if i == 0 else page < pages - 1; var c := b + Vector2(20 if i == 0 else 360, 52 + rows * 26.5); var s := -5.0 if i == 0 else 5.0
			h.draw_polyline(PackedVector2Array([c + Vector2(-s, -10), c + Vector2(s, 0), c + Vector2(-s, 10)]), BONE if on else Color("4b585d"), 3.2, true); if on: h.hits.append([Rect2(c - Vector2(16, 26), Vector2(30, 52)), "spage%d" % i, set_page.bind(page + (1 if i else -1))])
	var y := 60 + rows * 53
	for i in 3:
		var m: String = MATS[i]; var r := Rect2(b + Vector2(14 + i * 118, y), Vector2(114, 38)); var ok: bool = d.bank[m] >= 10; var dn := Kit.act(h, r, "sm" + m, "", sell_mat.bind(g, m), "steel", 15, ok, 2); var ink := BONE if ok else Kit.DIM
		Kit.mat(h, r.position + Vector2(14, 24 + dn), m, "10", ink, 15, 0.34); h.draw_colored_polygon(PackedVector2Array([r.position + Vector2(51, 14 + dn), r.position + Vector2(58, 19 + dn), r.position + Vector2(51, 24 + dn)]), RIFT if ok else Kit.DIM); Kit.mat(h, r.position + Vector2(73, 24 + dn), "scrap", "30", AMB if ok else Kit.DIM, 15, 0.3)
	y += 46; var w := Rect2(b + Vector2(14, y), Vector2(350, tall - y - 14)); Kit.well(h, w); var p := w.position + Vector2(12, (w.size.y - 92) / 2); var z := Rect2(w.end - Vector2(114, w.size.y / 2 + 25), Vector2(104, 48))
	if pick:
		about(h, p, pick, lead); var dn := Kit.act(h, z, "sellit", "", sell.bind(g), "red" if sure == "one" else "line"); h.label(h, z.position + Vector2(52, 20 + dn), "Tap again" if sure == "one" else "Sell", 16, BONE if sure == "one" else Kit.DOWN, 1); Kit.mat(h, z.position + Vector2(34, 39 + dn), "scrap", "+%d" % worth(pick), AMB, 14); return
	var js := junk(); h.label(h, p + Vector2(0, 36), "Tap a piece to sell it.", 14, SOFT, 0, false, h.semi)
	if js.is_empty(): h.label(h, p + Vector2(0, 56), "What your cats wear is never for sale.", 13, SOFT, 0, false, h.semi); return
	h.label(h, p + Vector2(0, 56), "Or clear out all %d Worn, unraised pieces:" % js.size(), 13, SOFT, 0, false, h.semi); var dn := Kit.act(h, z, "selljunk", "", sell_junk.bind(g), "red" if sure == "all" else "line"); h.label(h, z.position + Vector2(52, 20 + dn), "Tap again" if sure == "all" else "Sell all", 16, BONE if sure == "all" else Kit.DOWN, 1); Kit.mat(h, z.position + Vector2(34, 39 + dn), "scrap", "+%d" % js.reduce(func(s, it): return s + worth(it), 0), AMB, 14)
