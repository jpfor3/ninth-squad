class_name JobPage
## The side jobs on the Story page: seven cats, the three missions of one cat and the gun that waits at the end. Draws through hud.gd (h), called by station.gd.
const BONE := Kit.BONE
const SOFT := Kit.SOFT
const RIFT := Kit.RIFT
const AMB := Kit.AMB
const INK := Kit.INK
const BAR := 46.0             # room the switch takes above both lists
static var on := false        # the Story page shows side jobs, not chapters
static var who := "rook"
static var mi := 0
## no switch in the first minutes: it comes with mission 1-6, one step before the first job
static func shown() -> bool: return Jobs.any() or Story.is_open(0, 5)
static func fresh(k: String) -> bool: return Jobs.met(k) and Jobs.count(k) < 3 and "job_" + k not in Save.d.taught
static func any_fresh() -> bool: return Jobs.LIST.keys().any(fresh)
## which job a mission id belongs to, for example "rook-2" -> ["rook", 1], or [] for a chapter
static func of(id: String) -> Array:
	var q := id.rsplit("-", true, 1); return [q[0], int(q[1]) - 1] if q.size() == 2 and Jobs.LIST.has(q[0]) else []
static func mission() -> Dictionary: return Jobs.LIST[who].missions[mi]
## after a mission: back to the page of the cat who led it, otherwise to the chapters
static func back(id: String) -> void:
	var q := of(id); on = not q.is_empty()
	if on: look(q[0])
static func start(g, k: String, i: int, hard: bool) -> void: Jobs.begin(g, k, i, hard)
static func look(k: String) -> void:
	who = k; mi = 0; if Jobs.met(k) and "job_" + k not in Save.d.taught: Save.d.taught.append("job_" + k)
	for i in 3: if Jobs.is_open(k, i): mi = i
static func choose(g, k: String) -> void: look(k); Station.note = ""; g.save()
static func set_mission(i: int) -> void: mi = i; Station.note = ""
## opens the side jobs on the cat with news, else on the first one with something left to do
static func show(g, yes: bool) -> void:
	on = yes; Station.note = ""; if not yes: return
	var all: Array = Jobs.LIST.keys(); var a: Array = all.filter(fresh)
	if a.is_empty() and not (Jobs.met(who) and Jobs.count(who) < 3): a = all.filter(func(k): return Jobs.met(k) and Jobs.count(k) < 3)
	choose(g, a[0] if a else who)
## the gun choice of this cat on the squad page
static func to_gun(k: String) -> void: Station.set_tab("squad"); Station.set_who(k); Station.list = "gun"
## a job on its way: [icon, name, text] for the result screen, or [] when nothing is left to earn
static func step(job: Array) -> Array:
	if job.is_empty() or Jobs.count(job[0]) > 2: return []
	var u: Dictionary = Arsenal.GUNS[Arsenal.own_gun(job[0])]; return [u.icon, u.name, "%d of 3 missions done" % Jobs.count(job[0])]
## from the squad page straight to the job of a cat
static func visit(g, k: String) -> void: Station.set_tab("story"); on = true; choose(g, k)
static func to_needed(k: String) -> void: var q: PackedStringArray = Jobs.LIST[k].needs.split("-"); on = false; Station.choose(int(q[0]) - 1); Station.set_mission(int(q[1]) - 1)
static func needed(k: String) -> Dictionary: var q: PackedStringArray = Jobs.LIST[k].needs.split("-"); return Story.CH[int(q[0]) - 1].missions[int(q[1]) - 1]
## how a job ends, told under the last line of the scene, not before
static func after(k: String) -> String: return Jobs.LIST[k].after if Station.line >= Story.now.last.size() - 1 else ""
# ---------------------------------------------------------------- drawing
## the first line of the gun choice while a cat has not earned the own gun yet; true if it was drawn. A tap leads to the job
static func locked_gun(h, r: Rect2, k: String) -> bool:
	var u: Dictionary = Arsenal.GUNS[k]; if not u.has("own") or u.own in Save.d.own: return false
	var c: String = u.own; var mid := r.get_center().y; var x := r.position.x + 48; Kit.well(h, r); h.hits.append([r.grow(2), "job" + c, visit.bind(h.g, c)])
	Art.part(h, u.icon, Vector2(r.position.x + 24, mid), 0.52, Color(0.5, 0.54, 0.56), true); h.label(h, Vector2(x, mid - 2), u.name, 15, SOFT); h.label(h, Vector2(x + 8 + Kit.wide(h, u.name, 15), mid - 2), "%s's own gun" % Save.HEROES[c].name, 13, Kit.DIM, 0, false, h.semi)
	h.label(h, Vector2(x, mid + 12), "Earn it in the side job, %d of 3 done." % Jobs.count(c) if Jobs.met(c) else "The side job for it opens after mission %s." % Jobs.LIST[c].needs, 13, SOFT, 0, false, h.semi); var a := Vector2(r.end.x - 16, mid)
	h.draw_polyline(PackedVector2Array([a + Vector2(-4, -7), a + Vector2(4, 0), a + Vector2(-4, 7)]), SOFT, 2.6, true); return true
static func switch(h, o: Vector2) -> void:
	for i in 2:
		var r := Rect2(o + Vector2(12 + i * 87, 55), Vector2(83, 38)); Kit.act(h, r, "side%d" % i, ["Chapters", "Side jobs"][i], show.bind(h.g, i == 1), "on" if on == (i == 1) else "steel", 15, true, 3)
		if i == 1 and not on and any_fresh(): Kit.dot(h, Vector2(r.end.x - 7, r.position.y + 7))
static func draw(h, o: Vector2, tall: float) -> void:
	cats(h, o, tall); board(h, Rect2(o + Vector2(190, 55), Vector2(378, tall)))
	var q := Rect2(o + Vector2(576, 55), Vector2(256, tall)); Kit.plate(h, q)
	if Jobs.met(who): Station.details(h, q, mission(), Jobs.is_open(who, mi), Jobs.is_done(who, mi), "Start mission" if Jobs.is_open(who, mi) else "After mission %d" % mi, own_gun)
	else: closed(h, q)
static func cats(h, o: Vector2, tall: float) -> void:
	var keys: Array = Jobs.LIST.keys(); var st := (tall - BAR + 6) / 4; var guns := 0
	for i in 8:
		var r := Rect2(o + Vector2(12 + (i % 2) * 87, 55 + BAR + (i / 2) * st), Vector2(83, st - 6)); var a := r.position; var y := (r.size.y - 65) / 2
		if i == 7: Kit.well(h, r); h.label(h, a + Vector2(41, y + 30), "%d of 7" % guns, 17, RIFT if guns == 7 else BONE, 1); h.label(h, a + Vector2(41, y + 47), "own guns", 13, SOFT, 1, false, h.semi); return
		var k: String = keys[i]; var met := Jobs.met(k); var n := Jobs.count(k); if n == 3: guns += 1
		if met: Kit.act(h, r, "job" + k, "", choose.bind(h.g, k), "on" if k == who else "steel", 15, true, 2)
		else: Kit.well(h, r); h.hits.append([r.grow(2), "job" + k, choose.bind(h.g, k)]); if k == who: Kit.frame(h, r, AMB, 2.4)
		Art.part(h, "face_" + k, a + Vector2(24, y + 18), 0.5, Color.WHITE if met else Color(0.42, 0.46, 0.48), true); h.label(h, a + Vector2(9, y + 47), Save.HEROES[k].name, 15, BONE if met else Kit.DIM)
		h.label(h, a + Vector2(9, y + 60), "Finished" if n == 3 else "%d of 3 done" % n if met else "After " + Jobs.LIST[k].needs, 13, RIFT if n == 3 else SOFT if met else Kit.DIM, 0, false, h.semi)
		if n == 3: Kit.tick(h, a + Vector2(63, y + 19), 8)
		elif not met: Kit.lock(h, a + Vector2(63, y + 19), 0.9)
		if fresh(k): Kit.dot(h, Vector2(r.end.x - 9, a.y + 9))
## the three missions on a picture of the street, with the gun at the end of the way
static func board(h, p: Rect2) -> void:
	var j: Dictionary = Jobs.LIST[who]; var met := Jobs.met(who); var m := mission(); var all := Jobs.count(who) == 3; Kit.plate(h, p)
	var v := Rect2(p.position + Vector2(14, 14), Vector2(350, 206)); h.draw_texture_rect_region(Station.street_of(m.map), v, Rect2(0, 60, 3200, 1883), Color(0.55, 0.59, 0.61) if met else Color(0.32, 0.36, 0.38)); h.draw_rect(v, Color("070b0c"), false, 2)
	var gun: Dictionary = Arsenal.GUNS[Arsenal.own_gun(who)]; var c := Rect2(v.position + Vector2(226, 52), Vector2(114, 108)); var pts := [Vector2(40, 146), Vector2(104, 100), Vector2(168, 146), Vector2(230, 106)]
	for i in 3:
		var a: Vector2 = v.position + pts[i]; var b: Vector2 = v.position + pts[i + 1]; h.draw_line(a, b, INK, 7, true); h.draw_line(a, b, RIFT if Jobs.is_done(who, i) else Color("6d7775"), 3, true)
	Kit.box(h, c, Color(0.05, 0.08, 0.09, 0.96), Color(0.09, 0.13, 0.14, 0.96), RIFT if all else AMB, 2); Art.part(h, gun.icon, c.position + Vector2(57, 38), 0.98, Color.WHITE, true)
	h.label(h, c.position + Vector2(57, 83), gun.name, 17, BONE, 1); var has: bool = who in Save.d.own; var worn: bool = has and Save.gun(who) == Arsenal.own_gun(who)
	h.label(h, c.position + Vector2(57, 99), "%s carries it" % Save.HEROES[who].name if worn else "Tap to choose it" if has else "Only for " + Save.HEROES[who].name, 13, RIFT if all else AMB, 1, false, h.semi); if has: h.hits.append([c, "prize", to_gun.bind(who)])
	if all: Kit.tick(h, Vector2(c.end.x - 5, c.position.y + 5), 9)
	for i in 3:
		var a: Vector2 = v.position + pts[i]; var ok := Jobs.is_done(who, i); var open := Jobs.is_open(who, i); var big := 21.0 if i == 2 else 18.0; var col := RIFT if ok else AMB if open else Color("6d7775")
		if i == mi and met: h.draw_circle(a, big + 7, Color(BONE, 0.2)); h.draw_arc(a, big + 6, 0, TAU, 32, BONE, 2.4, true)
		h.draw_circle(a, big + 2, INK); h.draw_circle(a, big, col if ok or open else Color("2b3539")); h.draw_circle(a, big - 4, Color("1c2629"))
		if ok or open: h.label(h, a + Vector2(0, 6), str(i + 1), 17, col, 1)
		else: Kit.lock(h, a - Vector2(0, 1))
		if met: h.hits.append([Rect2(a - Vector2(29, 29), Vector2(58, 58)), "j%d" % i, set_mission.bind(i)])
	if met: Station.levels(h, v.position)
	h.para(p.position + Vector2(18, 241), ("Before Line Nine: " if j.has("early") and Story.is_done(4, 5) else "") + (j.after if all else j.plot), 14, 342, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 5)
## the gun in the panel of every mission, so it is clear what the job is for
static func own_gun(h, t: Vector2) -> void:
	var gun: Dictionary = Arsenal.GUNS[Arsenal.own_gun(who)]; var n := Jobs.count(who); Kit.well(h, Rect2(t + Vector2(-2, 0), Vector2(228, 84)))
	h.label(h, t + Vector2(7, 17), "%s's own gun" % Save.HEROES[who].name if n == 3 else "Opens" if mi == 2 else "Waits after mission 3", 13, SOFT, 0, false, h.semi)
	if n == 3: Kit.tick(h, t + Vector2(212, 13), 6)
	Art.part(h, gun.icon, t + Vector2(27, 50), 0.66, Color.WHITE, true); h.label(h, t + Vector2(56, 39), gun.name, 16); h.para(t + Vector2(56, 55), gun.text, 13, 166, SOFT, HORIZONTAL_ALIGNMENT_LEFT, 2)
## a job that is not open yet: who it is, and what to finish first
static func closed(h, q: Rect2) -> void:
	var t := q.position + Vector2(16, 0); var tall := q.size.y; var nm: String = Save.HEROES[who].name; var w := Rect2(t + Vector2(-2, 66), Vector2(228, tall - 218)); var m := needed(who)
	h.label(h, t + Vector2(0, 35), Jobs.LIST[who].title, 21, BONE, 0, false, h.stencil); h.label(h, t + Vector2(0, 54), "Three missions with " + nm, 14, SOFT)
	Kit.well(h, w); Art.part(h, "art_" + who, w.get_center(), 0.52, Color(0.5, 0.54, 0.56), true)
	Kit.lock(h, t + Vector2(6, tall - 129)); h.label(h, t + Vector2(19, tall - 124), "Not open yet", 15, AMB); h.para(t + Vector2(0, tall - 105), "Finish mission %s, %s, in the chapters first." % [Jobs.LIST[who].needs, m.name], 14, 224, BONE, HORIZONTAL_ALIGNMENT_LEFT, 2)
	Kit.act(h, Rect2(q.position + Vector2(14, tall - 66), Vector2(228, 46)), "needed", "Show mission " + Jobs.LIST[who].needs, to_needed.bind(who), "steel", 18)
