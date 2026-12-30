class_name Heat
## Difficulty of a fight: how many rats, how strong, how much they earn. For missions and the endless mode; the Night Order and the week stay on Normal, so that runs can be compared.
## Together the host chooses, it travels with the start letter (content/team.gd). g.heat is the level of the running fight.
const LIST := ["Calm", "Normal", "Fierce", "Brutal"]
const RATS := [0.75, 1.0, 1.5, 2.1]       # how many
const TOUGH := [0.85, 1.0, 1.15, 1.35]    # health of rats and bosses
const HITS := [0.8, 1.0, 1.1, 1.25]       # what a hit costs
const PACE := [0.9, 1.0, 1.15, 1.35]      # how fast they arrive; slower than the number grows, so waves also last longer
const PAY := [0.75, 1.0, 1.3, 1.7]        # material and experience that comes home
const COL := ["7ff5e6", "b9c2bb", "ffcf7a", "ff7a5a"]
const FREE := 1
static var sim := -1             # bots: --heat=2
static func now() -> int: return sim if sim >= 0 else clampi(Save.d.heat, 0, LIST.size() - 1)
## for the fight that starts
static func pick(g) -> int:
	if Team.on: return Team.heat
	return FREE if g.mode or Story.now.get("kind", "") == "drill" else now()
static func pay(g) -> float: return PAY[g.heat]
static func count(g, n: int) -> int: return n if g.heat == FREE else maxi(1, roundi(n * RATS[g.heat]))
## more or fewer rats of an endless wave, mixed like the wave itself; elites and the core stay
static func swell(g, r: RandomNumberGenerator) -> void:
	var q: Array[String] = g.queue; if g.heat == FREE or q.is_empty(): return
	var d := count(g, q.size()) - q.size()
	for i in maxi(0, d): var k: String = q[r.randi_range(0, q.size() - 1)]; q.insert(r.randi_range(0, q.size()), k if k != "core" else "runner")
	for i in maxi(0, -d):
		var j := r.randi_range(0, q.size() - 1); if q[j] not in ["core", "elite"]: q.remove_at(j)
static func said(n: int) -> String: return "Normal finds" if n == FREE else "%d%% %s finds" % [absi(roundi(PAY[n] * 100 - 100)), "more" if PAY[n] > 1 else "fewer"]
static func turn(g) -> void: Save.d.heat = (now() + 1) % LIST.size(); g.save(); if Link.role == "host": Lobby.tell()
## the button: every tap takes the next level
static func knob(h, r: Rect2) -> void:
	var n := now(); Kit.act(h, r, "heat", "", turn.bind(h.g), "steel", 15, true, 4); face(h, r, n)
static func face(h, r: Rect2, n: int) -> void:
	var c := r.get_center(); h.label(h, c + Vector2(0, -1), LIST[n], 15, Color(COL[n]), 1); h.label(h, c + Vector2(0, 13), said(n), 12, Kit.SOFT, 1, false, h.semi)
