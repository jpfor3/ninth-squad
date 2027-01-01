class_name Rooms
## The station that can be built up: six rooms with three levels each, paid with what you bring home. The page is a cut through the house, bake/pack_rooms.py.
## What helps in a fight (infirmary, kitchen, engine bay) counts in missions, side jobs and the weekly watch. It never counts in Endless, where ranks are
## earned, and nothing here counts in the Night Order. The radio offers more streets only from wave 10 on: a new rank is decided by then.
const BONE := Kit.BONE
const SOFT := Kit.SOFT
const RIFT := Kit.RIFT
const AMB := Kit.AMB
## The first level is cheap, the others are for later: all of it takes about 36 missions if nothing goes into armour, and about a third of the material they bring.
## needs: the mission that opens it. at: where it sits in the picture. lv: price and text of each level. say: who speaks at the end, the first who has joined
const LIST := {
	"shop": {"name": "Workshop", "needs": "", "at": Rect2(260, 262, 132, 102), 
		"lv": [[{"scrap": 180, "leather": 8}, "Raising armour costs 10% less."], [{"scrap": 900, "plate": 30}, "Raising armour costs 20% less."], [{"scrap": 2800, "plate": 80}, "Raising armour costs 30% less."]],
		"say": [["flint", "Look at that, everything's got its own hook. Please don't move anything. Boulder, I mean you."], ["rook", "A real workshop. Now we just need someone who knows how to use it."]]},
	"infirm": {"name": "Infirmary", "needs": "", "at": Rect2(260, 160, 132, 94), "fight": true,
		"lv": [[{"scrap": 180, "leather": 8}, "Every cat has 6 more health."], [{"scrap": 900, "leather": 70}, "The first cat down gets up twice as fast."], [{"scrap": 2800, "powder": 120}, "Every cat has 14 more health, not 6."]],
		"say": [["sable", "Clean sheets, and a door that shuts! You have no idea how long I've wanted this."], ["rook", "It looks great. I hope we never need it."]]},
	"kitchen": {"name": "Kitchen", "needs": "1-5", "at": Rect2(398, 262, 134, 102), "fight": true,
		"lv": [[{"scrap": 240, "leather": 10}, "A meal before a fight, one of three dishes."], [{"scrap": 900, "powder": 60}, "Two more dishes to choose from."], [{"scrap": 2600, "leather": 150}, "Two dishes before every fight."]],
		"say": [["boulder", "I had cold beans for eleven days. Never again. Sit down, it's almost ready."]]},
	"dorm": {"name": "Dormitory", "needs": "2-3", "at": Rect2(24, 160, 230, 94),
		"lv": [[{"scrap": 300, "leather": 14}, "Cats who stay home get 20% of the leader's experience."], [{"scrap": 1000, "leather": 90}, "Cats who stay home get 40%, not 20%."], [{"scrap": 2600, "leather": 180}, "A cat who stayed home earns 25% more next time."]],
		"say": [["sonjimon", "There's one bed too many, have you noticed? Rook still makes it every morning."]]},
	"radio": {"name": "Radio room", "needs": "2-4", "at": Rect2(398, 140, 134, 114),
		"lv": [[{"scrap": 350, "powder": 14}, "A won mission brings 3 more of what you have least of."], [{"scrap": 1100, "powder": 80}, "From wave 10 on, three streets to choose from."], [{"scrap": 2800, "powder": 150}, "From wave 10 on, ask for other streets, once after each boss."]],
		"say": [["ash", "Put these on, you can hear the whole city! Well, mostly snoring. I'm recording it anyway."]]},
	"bay": {"name": "Engine bay", "needs": "3-3", "at": Rect2(24, 262, 230, 102), "fight": true,
		"lv": [[{"scrap": 400, "plate": 12}, "Traps come back 10% faster."], [{"scrap": 1300, "plate": 50}, "Traps come back 20% faster."], [{"scrap": 3400, "plate": 110}, "Every cat carries one more trap."]],
		"say": [["rook", "She started first try! I might have cheered a bit. Nobody saw that, right?"]]}}
const DISHES := {
	"soup": ["Fish soup", "10 more health."], "tea": ["Black tea", "5% faster on your paws."], "stew": ["Hot stew", "4% more damage."],
	"toast": ["Sardine toast", "Reloads 10% faster."], "cakes": ["Pancakes", "Ultimate starts a quarter full."]}
const HEAL := [0.0, 6.0, 6.0, 14.0]
const OFF := [0.0, 0.1, 0.2, 0.3]
const REST := [0.0, 0.2, 0.4, 0.4]
const WORDS := ["Clear it out", "Fix it up", "Finish it"]
## where a cat is to be found: the first of these rooms that is no ruin any more, and how far from its left wall. "" is the roof, with its height
const HOME := {"rook": [["bay", 184], ["shop", 100]], "boulder": [["kitchen", 62], ["infirm", 86]], "sonjimon": [["", 34, 138]], "ash": [["radio", 34], ["shop", 50]], "sable": [["infirm", 88]], "flint": [["shop", 98], ["bay", 150]], "vesper": [["", 450, 118]]}
static var sim_level := -1        # bots: --rooms=3 gives them every room at this level
static var sim_meal: PackedStringArray = []      # bots: --meal=soup,stew
static var here := false          # what helps in a fight counts in this run
static var helped := false        # the infirmary has done its work in this run
static var at := "shop"
static var menu := false          # the list of dishes is open
static var gained := 0            # experience for each cat at home after the last run
static var built := ""            # just built, for the eye
static var built_at := 0
# ---------------------------------------------------------------- what is there
static func is_open(k: String) -> bool: var n: String = LIST[k].needs; return n == "" or Save.d.done.has(n)      # asked from the finished missions, so an old save has its rooms at once
static func level(k: String) -> int:
	if sim_level >= 0: return sim_level
	return clampi(int(Save.d.rooms.get("lv", {}).get(k, 0)), 0, 3) if is_open(k) else 0
## what a save may hold here, whatever it says: known rooms at 0 to 3, one or two dishes, cats who rested, and the marks already seen
static func clean(v) -> Dictionary:
	if not v is Dictionary or v.is_empty(): return {}
	var out := {"lv": {}, "meal": [], "rested": [], "seen": []}; var marks := []
	for k in LIST:
		var n = v.lv.get(k, 0) if v.get("lv") is Dictionary else 0
		if (n is int or n is float) and n >= 1: out.lv[k] = int(minf(n, 3))      # a backup read as JSON has floats
		marks.append("new_" + k); for i in 3: marks.append("%s_%d" % [k, i])
	for q in [["meal", DISHES.keys(), 2], ["rested", Save.HEROES.keys(), 7], ["seen", marks, 99]]:
		if v.get(q[0]) is Array: for e in v[q[0]]: if e is String and e in q[1] and e not in out[q[0]] and out[q[0]].size() < q[2]: out[q[0]].append(e)
	if out.meal.is_empty(): out.erase("meal")
	return out
static func total() -> int: return LIST.keys().reduce(func(s, k): return s + level(k), 0)
static func price(k: String) -> Dictionary: return LIST[k].lv[level(k)][0] if level(k) < 3 else {}
static func can_build(k: String) -> bool: return is_open(k) and level(k) < 3 and Save.can_pay(price(k))
static func build(g, k: String) -> void:
	if not can_build(k): g.play("click"); return
	Save.pay(price(k)); var lv: Dictionary = Save.d.rooms.get("lv", {}); lv[k] = level(k) + 1; Save.d.rooms["lv"] = lv; built = k; built_at = Time.get_ticks_msec(); g.play("win", -4); g.play("set"); g.save()
## the mark on the tab: something can be built now, or a room has opened. Each reason counts once, until the page was seen
static func reasons() -> Array:
	var a := []
	for k in LIST:
		if is_open(k) and LIST[k].needs: a.append("new_" + k)
		if can_build(k): a.append("%s_%d" % [k, level(k)])
	return a
static func fresh() -> bool: var seen: Array = Save.d.rooms.get("seen", []); return reasons().any(func(q): return q not in seen)
static func look(g) -> void:
	if not fresh(): return
	var seen: Array = Save.d.rooms.get("seen", [])
	for q in reasons(): if q not in seen: seen.append(q)
	Save.d.rooms["seen"] = seen; g.save()
# ---------------------------------------------------------------- the dishes
static func dishes() -> Array: return DISHES.keys().slice(0, [0, 3, 5, 5][level("kitchen")])
static func meal() -> Array:
	if sim_meal: return Array(sim_meal)
	var a: Array = Save.d.rooms.get("meal", ["soup"]).filter(func(k): return k in dishes()); var n := 2 if level("kitchen") > 2 else 1
	if a.is_empty() and dishes(): a = ["soup"]
	return a.slice(maxi(0, a.size() - n))
static func eat(g, k: String) -> void:      # with two dishes the older one makes room
	var a := meal()
	if k in a and a.size() < 2: return
	if k in a: a.erase(k)
	else: a.append(k)
	Save.d.rooms["meal"] = a.slice(maxi(0, a.size() - (2 if level("kitchen") > 2 else 1))); g.play("pick"); g.save()
static func meal_text() -> String: return " and ".join(meal().map(func(k): return DISHES[k][0] if k == meal()[0] else DISHES[k][0].to_lower()))
# ---------------------------------------------------------------- what it does
## called when a run starts, before the cats are built
static func begin(g) -> void: here = Story.now.get("kind", "drill") != "drill" or (Story.now.is_empty() and g.mode == "week"); helped = false; menu = false
static func fit(c: Actor) -> void:
	if not here: return
	var more: float = HEAL[level("infirm")]
	for k in meal():
		match k:
			"soup": more += 10
			"tea": c.speed *= 1.05
			"stew": c.st.dmg += 0.04
			"toast": c.st.reload += 0.1
			"cakes": c.ult = 0.25
	c.max_hp += more; c.hp += more
static func nurse() -> float: return 2.0 if here and not helped and level("infirm") > 1 else 1.0
static func pace() -> float: return 1.0 + 0.1 * mini(2, level("bay")) if here else 1.0
static func traps() -> int: return 1 if here and level("bay") > 2 else 0
static func cheaper(c: Dictionary) -> Dictionary:
	for k in c: c[k] = ceili(c[k] * (1 - OFF[level("shop")]) - 0.001)
	return c
## the radio: Ash hears of supplies nobody has picked up
static func supplies(g, win: bool) -> void:
	if not win or Story.now.is_empty() or level("radio") < 1: return
	var a := Stall.MATS.duplicate(); a.sort_custom(func(x, y): return Save.d.bank[x] + g.pouch[x] < Save.d.bank[y] + g.pouch[y]); g.pouch[a[0]] += 3
## the dormitory: after the experience of a run has been given out
static func rest(g) -> void:
	gained = 0; if g.mode == "day" or Station.xp.is_empty() or level("dorm") < 1: return
	var out: Array = g.cats.map(func(c): return c.kind); var home: Array = Save.d.heroes.filter(func(k): return k not in out); var all: int = Station.xp.get(out[0], 0); gained = int(all * REST[level("dorm")]) if home else 0
	if level("dorm") > 2: for k in Station.xp: if k in Save.d.rooms.get("rested", []): var n := int(Station.xp[k] * 0.25); Station.xp[k] += n; Save.d.xp[k] += n
	for k in home: Save.d.xp[k] = Save.d.xp.get(k, 0) + gained
	Save.d.rooms["rested"] = home
static func rest_text() -> String: return "%d experience for cats at home" % gained if gained else ""
static func wide(g) -> bool: return g.mode != "day" and g.wave >= 10
static func salt(g) -> int: return 4000 if g.asked and g.asked == g.wave else 0
## a third street next to the two that everyone gets
static func third(g, a: Array, m: Array, ru: Array, gi: Array) -> Array:
	if not wide(g) or level("radio") < 2 or m.size() < 3: return a
	a.append({"map": m[2], "rule": ru[2], "gift": gi[2], "boss": range(3).filter(func(b): return b != a[0].boss and b != a[1].boss)[0]}); return a
static func can_ask(g) -> bool: return wide(g) and level("radio") > 2 and g.asked != g.wave
static func ask(g) -> void: if can_ask(g): g.asked = g.wave; g.play("reload"); Watch.keep(g)
## test links and tests: every room at one level, or as far as somebody would be who keeps building (n < 0)
static func pretend(n: int) -> void:
	var lv := {}; var i := 0; var done: int = Save.d.done.size()
	for k in LIST: lv[k] = n if n >= 0 else clampi((done + 2 - i * 3) / 5, 1, 3); i += 1
	Save.d.rooms = {"lv": lv, "meal": ["soup", "stew"], "rested": [], "seen": []}
# ---------------------------------------------------------------- the page
static func choose(k: String) -> void: at = k; menu = false
static func toggle() -> void: menu = not menu
static func draw(h, o: Vector2, tall: float) -> void:
	look(h.g); house(h, Rect2(o + Vector2(12, 55), Vector2(556, tall))); panel(h, Rect2(o + Vector2(576, 55), Vector2(256, tall)))
static func house(h, p: Rect2) -> void:
	h.draw_rect(p.grow(2), Kit.INK); var q: Array = Art.uim.rooms_shell; var cut := 384 - p.size.y; var a := p.position - Vector2(0, cut); var now := Time.get_ticks_msec() / 1000.0; var n := total(); var stage := 0 if n < 3 else 1 if n < 9 else 2 if n < 15 else 3
	h.draw_texture_rect_region(Art.sheet(q), p, Rect2(q[0], q[1] + cut * 3, q[2], p.size.y * 3)); Art.part(h, "rooms_roof_%d" % stage, a + Vector2(20, 74))
	if stage and fmod(now, 2.0) < 0.3: h.draw_circle(a + Vector2(348, 91), 7, Color(1, 0.4, 0.28, 0.3))
	for k in LIST:
		var r := Rect2(a + LIST[k].at.position, LIST[k].at.size); var lv := level(k); var open := is_open(k); Art.part(h, "room_%s_%d" % [k, lv], r.position)
		if not open: h.draw_rect(r, Color(0.03, 0.05, 0.06, 0.55))
		else: live(h, k, r, lv, now)
	cats(h, a, now)
	for k in LIST:
		var r := Rect2(a + LIST[k].at.position, LIST[k].at.size); var lv := level(k); var open := is_open(k); var t := r.position + Vector2(7, 16); h.hits.append([r, "room_" + k, choose.bind(k)])
		if open: h.draw_rect(Rect2(r.position + Vector2(2, 2), Vector2(Kit.wide(h, LIST[k].name, 14) + 46, 19)), Color(0.04, 0.07, 0.08, 0.72))
		h.label(h, t, LIST[k].name, 14, BONE if open else Kit.DIM)
		if open: for i in 3: var c := t + Vector2(Kit.wide(h, LIST[k].name, 14) + 11 + i * 11, -5); h.draw_circle(c, 4.6, Kit.INK); h.draw_circle(c, 3.2, RIFT if i < lv else Color("4d5a5e"))
		else: Kit.lock(h, t + Vector2(6, 16), 0.9, SOFT); h.label(h, t + Vector2(17, 21), "After " + LIST[k].needs, 13, SOFT, 0, true)
		if can_build(k): Kit.arrow_up(h, Vector2(r.end.x - 15, r.position.y + 14))
		if k == built: var u := (Time.get_ticks_msec() - built_at) / 700.0; if u < 1: h.draw_rect(r, Color(1, 0.93, 0.75, 0.75 * (1 - u) * (1 - u)))
		if k == at: Kit.frame(h, r, AMB, 2.6, 0)
	h.draw_rect(p, Color("070b0c"), false, 2)
## small things that move
static func live(h, k: String, r: Rect2, lv: int, now: float) -> void:
	if k == "radio" and lv > 0 and fmod(now, 1.4) < 0.7: h.draw_circle(r.position + Vector2(84, 59) if lv > 1 else r.position + Vector2(91, 64), 2.2, Kit.RED)
	elif k == "kitchen" and lv > 0:
		for i in 3: var u := fmod(now * 0.35 + i / 3.0, 1.0); h.draw_circle(r.position + Vector2(30 + 3 * sin(u * 7 + i), (45 if lv > 1 else 38) - 22 * u), 2.5 + 3 * u, Color(1, 1, 1, 0.22 * (1 - u)))
	elif k == "bay" and lv == 3: h.draw_circle(r.position + Vector2(113, 34), 9 + 2 * sin(now * 5), Color(0.4, 0.8, 1, 0.13 + 0.1 * sin(now * 5)))
static func place(k: String) -> Array:      # [room, x], level 0 rooms only when nothing better is there
	for q in HOME[k]: if q[0] == "" or level(q[0]) > 0: return q
	for q in HOME[k]: if is_open(q[0]): return q
	return []
static func cats(h, a: Vector2, now: float) -> void:
	for k in Save.d.heroes:
		var q := place(k); if q.is_empty(): continue
		var p := Vector2(q[1], q[2]) if q[0] == "" else Vector2(LIST[q[0]].at.position.x + q[1], LIST[q[0]].at.end.y - 4); p += a; var m: Array = Art.man[k + "_1"]; var br := 1 + 0.012 * sin(now * 2 + k.length() * 1.7)      # they breathe
		h.draw_colored_polygon(PackedVector2Array([p + Vector2(-13, 0), p + Vector2(-8, -3), p + Vector2(8, -3), p + Vector2(13, 0), p + Vector2(8, 3), p + Vector2(-8, 3)]), Color(0, 0, 0, 0.3)); var z := Vector2(m[2] / 3.0, m[3] / 3.0 * br) * 0.92
		h.draw_texture_rect_region(Art.sheet(m), Rect2(p - Vector2(m[4], m[5] * br) * 0.92, z), Rect2(m[0], m[1], m[2], m[3]))
static func panel(h, q: Rect2) -> void:
	var g = h.g; Kit.plate(h, q); var t := q.position + Vector2(16, 0); var tall := q.size.y; var k := at; var d: Dictionary = LIST[k]; var lv := level(k); var open := is_open(k)
	if menu and k == "kitchen" and lv: dish_list(h, q); return
	h.label(h, t + Vector2(0, 35), d.name, 21, BONE, 0, false, h.stencil); h.label(h, t + Vector2(0, 54), ["Nobody has been in here for years", "Patched up", "In good shape", "As good as it gets"][lv] if open else "Closed", 14, AMB if lv else SOFT)
	for i in 3:
		var r := Rect2(t + Vector2(-2, 64 + i * 42), Vector2(228, 38)); Kit.well(h, r); if i == lv and open: Kit.frame(h, r, AMB, 1.6)
		if i < lv: Kit.tick(h, r.position + Vector2(17, 19), 7)
		else: h.label(h, r.position + Vector2(17, 25), str(i + 1), 17, AMB if i == lv and open else Kit.DIM, 1, false, h.stencil)
		var s: String = d.lv[i][1]; var two: bool = Kit.wide(h, s, 13, h.semi) > 192; h.para(r.position + Vector2(33, 16 if two else 24), s, 13, 192, BONE if i <= lv and open else Kit.DIM, HORIZONTAL_ALIGNMENT_LEFT, 2)
	var y := 206.0
	if not open: h.para(t + Vector2(0, y), "Opens after mission %s, %s." % [d.needs, Story.by_id(d.needs).name], 14, 224, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
	elif k == "kitchen" and lv: var r := Rect2(t + Vector2(-2, 194), Vector2(228, 34)); var dn := Kit.act(h, r, "menu", "", toggle, "steel", 14, true, 0); plate_of(h, r.position + Vector2(0, dn), 170, true)
	else: h.para(t + Vector2(0, y), "For missions, side jobs and the weekly watch. Not in Endless or the Night Order." if d.has("fight") else {"shop": "You save scrap and material each time you raise armour.", "dorm": "After every run except the Night Order.", "radio": "Streets: in Endless and the weekly watch. Never in the Night Order."}[k], 13, 224, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
	if lv > 2: speech(h, Rect2(t + Vector2(-2, 234), Vector2(228, tall - 248)), d.say); return
	if open:
		var c := price(k); var w := -10.0; for m in c: w += 19 + Kit.wide(h, str(c[m]), 15)
		var p: Vector2 = q.position + Vector2(128 - w / 2, 249); for m in c: p.x += Kit.mat(h, p, m, str(c[m]), BONE if Save.d.bank[m] >= c[m] else Kit.DOWN, 15, 0.25) + 10
	Kit.big(h, q.position + Vector2(14, tall - 68), 228, "build", WORDS[lv] if open else "Closed", build.bind(g, k), can_build(k))
## a finished room: somebody says something about it
static func speech(h, r: Rect2, say: Array) -> void:
	var q: Array = say.filter(func(s): return s[0] in Save.d.heroes or s == say[-1])[0]; Kit.well(h, r); Art.part(h, "face_" + q[0], r.position + Vector2(25, r.size.y / 2 - 4), 0.72, Color.WHITE, true); h.label(h, r.position + Vector2(52, 17), Save.HEROES[q[0]].name, 13, AMB); h.para(r.position + Vector2(52, 33), q[1], 13, 170, BONE, HORIZONTAL_ALIGNMENT_LEFT, 4)
## one line with what is on the table
static func plate_of(h, p: Vector2, w: float, short := false) -> void:
	var a := meal(); var x := 0.0
	for k in a: Art.part(h, "dish_" + k, p + Vector2(20 + x, 17), 0.42, Color.WHITE, true); x += 27
	var s := meal_text(); h.label(h, p + Vector2(x + 12, 22), s, 14 if Kit.wide(h, s, 14) < w else 13 if Kit.wide(h, s, 13) < w or not short else 12)
	if not short: h.label(h, p + Vector2(w + 74, 22), "Change", 13, AMB, 2)
static func dish_row(h, r: Rect2, k: String, on: bool) -> void:
	var can: bool = k in dishes()
	if can: Kit.act(h, r, "dish_" + k, "", eat.bind(h.g, k), "on" if on else "steel", 14, true, 1)
	else: Kit.well(h, r)
	Art.part(h, "dish_" + k, r.position + Vector2(21, r.size.y / 2), 0.46, Color.WHITE if can else Color(0.35, 0.4, 0.42), true); var m := r.get_center().y; h.label(h, Vector2(r.position.x + 42, m - 2), DISHES[k][0], 14, BONE if can else Kit.DIM); h.label(h, Vector2(r.position.x + 42, m + 13), DISHES[k][1] if can else "Kitchen, second level", 13, SOFT if can else Kit.DIM, 0, false, h.semi)
	if on: Kit.tick(h, Vector2(r.end.x - 15, r.position.y + 14), 6, AMB)
	elif not can: Kit.lock(h, Vector2(r.end.x - 15, m), 0.8)
static func dish_list(h, q: Rect2) -> void:
	var t := q.position + Vector2(14, 0); var a := meal(); Kit.head(h, t + Vector2(2, 28), "Two dishes" if level("kitchen") > 2 else "One dish", "before a fight"); var i := 0; var st := (q.size.y - 42 - 50) / 5.0
	for k in DISHES: dish_row(h, Rect2(t + Vector2(0, 40 + i * st), Vector2(228, st - 5)), k, k in a); i += 1
	Kit.act(h, Rect2(t + Vector2(0, q.size.y - 51), Vector2(228, 37)), "menu", "Done", toggle, "steel", 15)
## before a mission: what is for dinner, on the page with the last words. The list opens above it
static func table(h, r: Rect2, over: Rect2) -> void:
	if level("kitchen") < 1: return
	var dn := Kit.act(h, r, "menu", "", toggle, "on" if menu else "steel", 14, true, 1); plate_of(h, r.position + Vector2(0, 5 + dn), r.size.x - 82)
	if not menu: return
	Kit.plate(h, over); h.hits.append([over, "menu_back", func(): pass]); Kit.head(h, over.position + Vector2(18, 28), "Two dishes" if level("kitchen") > 2 else "One dish", "for this mission and the next, until you change it"); var i := 0
	for k in DISHES: dish_row(h, Rect2(over.position + Vector2(16 + (i % 3) * 211, 42 + (i / 3) * 56), Vector2(206, 50)), k, k in meal()); i += 1
	Kit.act(h, Rect2(over.position + Vector2(16 + 2 * 211, 98), Vector2(206, 50)), "menu_done", "Done", toggle, "steel", 15)
# ---------------------------------------------------------------- the choice between three streets
static func streets(h, o: Vector2, a: Array) -> void:
	var g = h.g; var more := Kit.room(h); var sm := 0.72
	if level("radio") > 2: Kit.act(h, Rect2(o + Vector2(540, 6), Vector2(176, 34)), "ask", "Ask for other streets" if can_ask(g) else "Asked already", ask.bind(g), "steel", 15, can_ask(g))
	for i in a.size():
		var c: Dictionary = a[i]; var p := o + Vector2(12 + i * 276, 58); var ph := 58 + more * 0.6; Kit.plate(h, Rect2(p, Vector2(268, 320 + more))); var v := Rect2(p + Vector2(14, 14), Vector2(240, ph)); var tx := Station.street_of(c.map); var ts := Vector2(3200, 2000)
		h.draw_texture_rect_region(tx, v, Rect2(ts.x * 0.1, ts.y * 0.4, ts.x * 0.8, ts.x * 0.8 * ph / 240), Color(sm, sm, sm)); h.draw_rect(v, Color("070b0c"), false, 2); h.label(h, v.position + Vector2(10, ph - 11), Maps.LIST[c.map].name, 20, BONE, 0, true, h.stencil); var y := 78 + more * 0.7
		for k in 3:
			var q: Array = [[Watch.RULES[c.rule][0], Watch.RULES[c.rule][1], Watch.RULES[c.rule][2], "Harder", Kit.DOWN], [Watch.GIFTS[c.gift][0], Watch.GIFTS[c.gift][1], Watch.GIFTS[c.gift][2], "Reward", Kit.UP], [Watch.NAMES[c.boss], "waits in wave %d" % (g.wave + 5), "", "Boss", AMB]][k]; var r := Rect2(p + Vector2(14, y + k * 58), Vector2(240, 54)); Kit.well(h, r)
			if q[2]: Art.part(h, q[2], r.position + Vector2(22, 27), minf(0.5, 32.0 / (Art.uim[q[2]][2] / 3.0)), Color.WHITE, true)
			else: Watch.face(h, r.position + Vector2(22, 27), c.boss)
			h.label(h, r.position + Vector2(46, 19), q[0], 15); h.label(h, r.position + Vector2(232, 18), q[3], 13, q[4], 2); h.para(r.position + Vector2(46, 34), q[1], 13, 190, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
		Kit.big(h, p + Vector2(14, 255 + more), 240, "street%d" % i, "Take this street", Watch.take.bind(g, c), true, "b_red", 18)
