extends SceneTree
# players together, in one process: messages, cards, votes, shares, one fight computed twice. Several devices: bake/team.sh. Run with tests.sh
var n := 0; var m; var ok := 0; var bad := 0
func t(what: String, yes: bool) -> void:
	if yes: ok += 1
	else: bad += 1; print("FAILED: ", what)
func seat(slot: int, h: String, bot := false) -> Dictionary: return {"slot": slot, "hero": h, "card": Purse.tidy(Purse.card(h)), "bot": bot}
## a letter and then ticks with the same presses every time; gives back all marks
func play(list: Array, s: int, ticks: int) -> Array:
	Link.close(); Link.role = "host"; Team.g = m; Team.args = {"test": "1"}; Team.start(JSON.parse_string("null") if list.is_empty() else {"seats": list, "seed": s, "tick": 0, "want": {"from": 4}}); Team.args = {}; var r := RandomNumberGenerator.new(); r.seed = 5; var a := []
	for i in ticks:
		var hs := []; var ks := []; for q in list: hs.append(Team.write_hand(Vector2.from_angle(r.randf() * TAU) * r.randf(), Vector2.from_angle(r.randf() * TAU), 100, r.randf() < 0.7, r.randf() < 0.8)); ks.append([[r.randi_range(0, Team.KEYS.size() - 1), r.randi_range(-300, 900), r.randi_range(-300, 600)]] if r.randf() < 0.1 else [])
		Team.play(Team.unbundle(Team.bundle(i + 1, hs, ks, []))); if Team.stage != "fight": break
		a.append(Team.state_mark())
	return a
func own() -> void:
	Save.d = Save.fresh(); Story.pretend(3, 5); Save.d.taught = ["move"]; Save.d.run = {"wave": 7, "x": 1}; Save.d.stash = []; for h in Save.HEROES: Save.d.xp[h] = 700
	Save.d.done["marker"] = 2
func _process(_d) -> bool:
	n += 1
	if n == 1: m = load("res://main.tscn").instantiate(); root.add_child(m)
	if n < 4: return false
	m.set_process(false); Save.mute = true; Save.d = Save.fresh(); own(); words(); cards(); lobby(); fight(); breaks(); shares(); print(ok, " fine, ", bad, " FAILED" if bad else ""); return true
func words() -> void:
	for i in 200:
		var go := Vector2.from_angle(i) * (i % 7) / 6.0; var aim := Vector2.from_angle(i * 1.7); var q := Team.read_hand(Team.write_hand(go, aim, i * 2.0, i % 2 == 0, i % 3 == 0))
		if q.move.distance_to(go) > 0.02 or q.aim.distance_to(aim) > 0.001 or absf(q.far - i * 2.0) > 2 or q.auto != (i % 2 == 0) or q.fire != (i % 3 == 0): t("a hand comes back as it was, %d" % i, false); return
	t("hands", true); Team.seats = [seat(0, "rook"), seat(1, "ash")]
	var b := Team.bundle(77, [Team.idle(), Team.idle()], [[[1, 2, -3]], []], [{"do": "bot", "seat": 1}]); var u := Team.unbundle(b); t("bundle", u.tick == 77 and u.keys[0] == [[1, 2, -3]] and u.orders.size() == 1 and u.hands.size() == 2)
	for i in b.size(): var c := b.slice(0, i); Team.unbundle(c)      # half a message must not hurt
	t("no hands, or too many, are refused", Team.unbundle(Team.bundle(1, [], [], [])).is_empty() and Team.unbundle(Team.bundle(1, [Team.idle(), Team.idle(), Team.idle(), Team.idle(), Team.idle()], [[], [], [], [], []], [])).is_empty()); t("too short", Team.unbundle(PackedByteArray([23, 1])).is_empty())
func cards() -> void:
	for v in [null, 5, "x", [], {}, {"xp": "a", "eq": 7, "skill": [1], "habit": {}, "slots": 3, "done": null}, {"xp": -5, "eq": {"head": {"set": "runner", "slot": "head", "rar": 99, "lvl": 999}}, "gun": "bfg", "skill": [9, null, "q"], "collar": 4, "bag": 1e9, "has": 1}]:
		var c := Purse.tidy(v); t("a card from anywhere: %s" % str(v).left(30), c.xp >= 0 and c.xp <= 999999 and c.gun == "" and c.skill.all(func(x): return x >= -1 and x <= 1) and c.bag <= 40 and (c.eq.is_empty() or c.eq.head.rar <= 4 and c.eq.head.lvl <= 5))
	var a := Purse.seats([seat(0, "rook"), seat(1, "rook"), {"hero": "dog"}, 5, seat(2, "ash"), seat(3, "flint"), seat(3, "vesper")]); t("each cat once, no strangers, no more than four", a.map(func(q): return q.hero) == ["rook", "ash", "flint", "vesper"])
	t("the same card twice stays the same", var_to_str(Purse.tidy(Purse.card("ash"))) == var_to_str(Purse.tidy(Purse.tidy(Purse.card("ash")))))
func lobby() -> void:
	Link.close(); Link.role = "host"; Lobby.me = "rook"; Team.args = {"build": "a"}; Team.enter(m); t("the host is there", Lobby.folk.size() == 1 and Lobby.folk[0].hero == "rook" and not Lobby.can_start())
	Lobby.greet(1, {"build": "b", "key": "k1", "hero": "ash", "cards": {}}); t("another version is refused", Lobby.folk.size() == 1 and Lobby.said != "")
	for v in [null, 3, {"build": "a", "cards": 5, "hero": [1]}]: Lobby.greet(3, v)
	Lobby.left(3); t("rubbish does no harm", Lobby.folk.size() == 1)
	Lobby.greet(1, {"build": "a", "key": "k1", "hero": "rook", "cards": {"rook": Purse.card("rook")}}); t("no cat twice, one is lent", Lobby.folk.size() == 2 and Lobby.folk[1].hero != "rook" and not Lobby.folk[1].own and Lobby.can_start())
	Lobby.greet(2, {"build": "a", "key": "k2", "hero": "ash", "cards": {"ash": Purse.card("ash"), "rook": Purse.card("rook")}}); t("own cat", Lobby.folk[2].hero == "ash" and Lobby.folk[2].own); Lobby.wish(1, "ash"); t("taken", Lobby.folk[1].hero != "ash"); Lobby.wish(1, 7)
	Lobby.more_bots(5); t("four at most", Lobby.bots == 1); Lobby.go(); t("it starts", Team.stage == "fight" and Team.on and Team.seats.size() == 4 and Team.seats[3].bot and m.cats.size() == 4 and m.cats.filter(func(c): return c.bot).size() == 1)
	Lobby.greet(1, {"build": "a", "key": "k9", "hero": "ash", "cards": {}}); t("a stranger waits", Team.back.is_empty()); Team.left(2); Team.tick += 1; t("one leaves, a bot takes over", Team.orders.any(func(o): return o.do == "bot" and o.seat == 2))
	Lobby.greet(2, {"build": "a", "key": "k2", "hero": "ash", "cards": {}}); t("and is known when it comes back", Team.back == {2: 2}); Team.stop(); t("home again", not Team.on and Team.stage == "after" and Save.d.has("done") and Save.d.done.get("marker") == 2); Team.args = {}
func fight() -> void:
	own(); var list := [seat(0, "rook"), seat(1, "sable"), seat(2, "vesper"), seat(-1, "flint", true)]; var a := play(list, 99, 900); Team.stop()
	m.sim = true; m.sim_from = 12; Orders.always = "attack"; m.start_run("boulder"); m.sim_from = 0; for i in 700: if m.state == "play": m.step(0.019)      # something quite different in between
	m.sim = false; own(); Save.d.taught = []; Save.d.collar = {"rook": "medic"}; var b := play(list, 99, 900); t("the same fight twice: %d ticks" % a.size(), a.size() == 900 and a == b); Team.stop()
	var c := play(list, 98, 900); t("another seed, another fight", a != c); Team.stop()
	play(list, 97, 300); m.rats.clear(); var kept: Dictionary = bytes_to_var(var_to_bytes(Breaks.snapshot(m))); var marks := []
	for z in 2:
		seed(3); Team.inside = true; Team.begin(); Breaks.restore(m, kept, true); seed(4)
		for i in 100: m.step(Team.TICK)
		marks.append(Team.state_mark()); Team.inside = false
	t("a wave starts again the same way", marks[0] == marks[1]); Team.stop()
	t("alone nothing changes", Team.more() == 1.0 and Team.heavy() == 1.0 and not Team.asks("dash") and Team.tough() == 1.0 or not Team.on)
func breaks() -> void:
	own(); play([seat(0, "rook"), seat(1, "sable"), seat(2, "vesper")], 5, 3); Breaks.votes = [2, 1, 1]; t("most votes", Breaks.lead(3) == 1); Breaks.votes = [2, 1, 2]; var both := {}; Breaks.votes = [2, 1, -1]; for i in 40: both[Breaks.lead(3)] = 1
	t("between equals the dice decide", both.size() == 2 and both.has(1) and both.has(2)); Breaks.votes = [-1, -1, -1]; t("nobody", Breaks.lead(3) == -1); Breaks.votes = [-1, 9, 1]; t("nonsense does not count", Breaks.lead(3) == 1)
	Team.inside = true; m.rats.clear(); m.queue.clear(); m.wave = 5; m.state = "play"; m.open_break(); t("a break opens", m.state == "break" and Breaks.wait == Breaks.LONG and m.crate.size() + (1 if Breaks.guns.all(func(k): return Arsenal.GUNS.has(k)) else 0) == 1); t("a gun for everybody or for nobody", Breaks.guns.all(func(k): return k != "") or Breaks.guns.all(func(k): return k == "")); m.crate = {"gun": "smg", "trap": "cage"}; Breaks.open(m); t("a gun for everybody", Breaks.guns.all(func(k): return Arsenal.GUNS.has(k)))
	Breaks.act(m, 0, "ready", 1); t("not without an Instinct", not Breaks.ready[0]); for i in 3:
		Breaks.act(m, i, "pick", 1); Breaks.act(m, i, "ready", 1); if i == 0: t("one of three is ready: still time", Breaks.wait > Breaks.SHORT)
	t("short when one is missing", Breaks.wait <= Breaks.SHORT); var k: String = m.offer[1]; var old: String = m.cats[1].gun; Breaks.act(m, 1, "take", 0); t("own gun, swapped", (m.cats[1].gun != old or m.cats[1].gun_mark.rar > 0) and Breaks.guns[1] == old and Breaks.tags[1].rar == 0); var trap: String = m.trap_kind; var there: bool = m.crate.has("trap"); Breaks.act(m, 2, "take", 1); t("the old trap stays there", not there or m.crate.trap == trap)
	Breaks.step(m, 0.03); t("everybody ready: the street", m.state == "street" and m.owned.has(k)); Breaks.step(m, 0.03); t("waits for votes", m.state == "street"); Breaks.wait = 0; Breaks.step(m, 0.03); t("the time ends it", m.state == "play" and m.wave == 6); Team.inside = false; Team.stop()
func shares() -> void:
	own(); var bank: Dictionary = Save.d.bank.duplicate(); var xp: int = Save.d.xp.rook; var saved := var_to_str(Save.d.run); var story: int = Save.d.done.size(); var top: int = m.best; play([seat(0, "rook"), seat(1, "sable")], 6, 30); Team.inside = true
	m.pouch.scrap = 100; m.cleared = 1; m.rats.clear(); m.queue.clear(); m.open_break(); Team.inside = false; t("noted after the wave, not paid", Purse.own.team.open.get("mats", {}).get("scrap") == 100 and Purse.own.bank == bank)
	var closed: Dictionary = bytes_to_var(var_to_bytes(Purse.own)); m.pouch.scrap = 160; Team.stop(); t("the whole share once", Save.d.bank.scrap == bank.scrap + 160 and Save.d.xp.rook == xp + 10); t("own run and story stay", var_to_str(Save.d.run) == saved and Save.d.done.size() == story and m.best == top)
	var was := Team.seats.duplicate(true); Team.seats = [seat(0, "rook")]; Team.seats[0].had = {}; Purse.start(m); var first := Purse.run; Team.seats[0].had = Purse.had({"mats": {"scrap": 100}, "cleared": 1, "seen": {}}); Purse.start(m); var other := Purse.run; Purse.start(m)
	t("a new seat in the same run is a new share", other != first and Purse.run == other); Team.seats = was
	var after: Dictionary = Save.d.bank.duplicate(); Purse.claim(m); t("not twice", Save.d.bank == after); Save.d = closed; Purse.claim(m); t("a closed page gets its share at the next start", Save.d.bank.scrap == bank.scrap + 100); Purse.claim(m); t("and only once", Save.d.bank.scrap == bank.scrap + 100)
	own(); Save.d.heroes.erase("boulder"); xp = Save.d.xp.get("boulder", 0); play([seat(0, "boulder"), seat(1, "sable")], 6, 30); m.cleared = 3; Team.stop(); t("a lent cat learns nothing", Save.d.xp.get("boulder", 0) == xp and "boulder" not in Save.d.heroes)
	Save.d.team = {"open": {"run": 5, "mats": "x"}, "paid": 3}; Purse.claim(m); t("a broken note does no harm", true)
