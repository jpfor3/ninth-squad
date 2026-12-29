class_name Drill
## The practice round: six lessons, one at a time, before the first mission. Only buttons that were already explained are on the screen.
## It runs as Story.now of kind "drill", keeps nothing that is found, and nobody can fall in it.
const STEPS := [["move", "Walk into the circle"], ["gun", "Shoot the three rats"], ["dash", "Surrounded. Dash out, then shoot them"], ["trap", "His shield stops bullets. A mousetrap does not care"], ["spell", "Here comes a whole pack. Throw fire at them"], ["ult", "Too many. Use your ultimate"]]
static var at := 0
static var wait := 0.0
static var spot := Vector2.INF
static var used := false      # the button of this step was pressed, its hint can go
static func on() -> bool: return Story.now.get("kind", "") == "drill"
## a new player gets it right after "Begin"
static func first() -> bool: return Save.d.done.is_empty() and "drill" not in Save.d.taught and "move" not in Save.d.taught
static func begin(g) -> void:
	Story.hard = false; Story.part = 0; Story.now = {"id": "drill", "kind": "drill", "name": "First Steps", "type": "Practice", "map": 0, "level": 1, "goal": "Six things every cat of the Ninth has to know.", "alone": true, "talk": [], "opens": []}
	at = -1; used = false; spot = Vector2.INF; g.start_run("rook"); g.trap_kind = "snap"; g.core = ""; g.spell = ""; g.arm(g.me, "shotgun"); g.me.traps = g.max_traps(g.me); wait = 2.4
static func key() -> String: return STEPS[at][0] if at >= 0 and at < STEPS.size() and wait <= 0 and not used else ""
static func text() -> String: return STEPS[at][1] if at >= 0 and at < STEPS.size() else "That is all. Now the real ones" if at > 0 else ""
## not explained yet: no button, and no key either
static func hides(k: String) -> bool: return on() and at < STEPS.map(func(q): return q[0]).find(k)
static func rats(g, n: int, from: Vector2, wide: float, kind := "runner", speed := 62.0) -> void:
	for i in n:
		var r: Actor = g.spawn(kind, Story.clear_spot(g, from + Vector2(0, (i - (n - 1) / 2.0) * wide / maxi(1, n - 1)) + Vector2(randf_range(-14, 14), 0))); r.speed = speed; r.traits = []
static func side(g) -> float: return -1.0 if g.me.position.x > 800 else 1.0      # where there is more room
static func open(g) -> void:
	var p: Vector2 = g.me.position; var s := side(g); g.did = {}; used = false; spot = Vector2.INF; g.me.hp = g.me.max_hp
	match STEPS[at][0]:
		"move": spot = Story.clear_spot(g, p + Vector2(200 * s, 20))
		"gun": rats(g, 3, p + Vector2(300 * s, 0), 90, "runner", 40)
		"dash": for i in 8: var r: Actor = g.spawn("runner", Story.clear_spot(g, p + Vector2.from_angle(TAU * i / 8) * Vector2(150, 110))); r.speed = 46
		"trap": g.me.traps = g.max_traps(g.me); shield(g)
		"spell": g.spell = "fire"; g.spell_cd = 0; rats(g, 9, p + Vector2(330 * s, 0), 110)
		"ult": g.me.ult = 1.0; rats(g, 8, p + Vector2(330, 0), 160, "runner", 80); rats(g, 8, p + Vector2(-330, 0), 160, "runner", 80)
static func shield(g) -> void: rats(g, 1, g.me.position + Vector2(300 * side(g), 0), 0, "shield", 44); g.rats[-1].hp = 40.0
static func done(g) -> bool:
	match STEPS[at][0]:
		"move": return g.dist(g.me.position, spot) < 46
		"trap":
			if g.did.has("trap"):
				if g.rats and g.me.traps < 1 and g.traps.all(func(t): return t.st != "armed"): g.me.traps = 1      # it missed: another one
				return g.rats.is_empty()
			if g.rats.is_empty(): shield(g)
			return false
		"spell", "ult", "dash":
			var k: String = STEPS[at][0]
			if g.did.has(k): return g.rats.is_empty()
			if g.rats.is_empty(): rats(g, 6, g.me.position + Vector2(300 * side(g), 0), 110); if k == "ult": g.me.ult = 1.0
			return false
	return g.rats.is_empty()
static func step(g, dt: float) -> void:
	if not on(): return
	g.me.hp = maxf(g.me.hp, g.me.max_hp * 0.4)
	if wait > 0:
		wait -= dt; if wait > 0: return
		at += 1; if at >= STEPS.size(): close(g); return
		open(g); return
	used = at < STEPS.size() and STEPS[at][0] in ["dash", "trap", "spell", "ult"] and g.did.has(STEPS[at][0])
	if at < STEPS.size() and done(g):
		if STEPS[at][0] in ["move", "gun", "dash", "trap"] and STEPS[at][0] not in Save.d.taught: Save.d.taught.append(STEPS[at][0])
		g.play("win", -8); g.say(g.me.position + Vector2(0, -62), "Good" if at < STEPS.size() - 1 else "Ready", Color("7ff5e6"), 20); spot = Vector2.INF; wait = 0.9 if at < STEPS.size() - 1 else 1.8
## finished or skipped: a new player goes on to the first mission, everybody else back to the title
static func close(g) -> void:
	var new: bool = Save.d.done.is_empty(); at = 0; if "drill" not in Save.d.taught: Save.d.taught.append("drill")
	g.paused = false; g.hud.fingers.clear(); Station.enter(g); g.hud.ask = 0; g.save()
	if new: Station.tab = "story"; Station.to_talk(g)
	else: g.state = "title"
static func draw_ground(g, c: CanvasItem) -> void:
	if spot == Vector2.INF: return
	var pu: float = 0.5 + 0.5 * sin(g.run_time * 4); g.oval(c, spot, 46, Color(Story.GOAL, 0.14 + 0.1 * pu)); g.oval(c, spot, 46, Story.GOAL, 2.5)
