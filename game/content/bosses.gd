class_name Bosses
## All bosses by number (g.street.boss) and kind, and which of the later ones wait in the streets of the Long Watch.
const KINDS := ["foreman", "colossus", "brood", "king", "conductor", "piper", "diver", "lamps"]
const LATER := [5, 6, 7]         # the streets of the endless mode get them later; in the story they belong to missions 6-4, 3-5 and 6-6
const WEEK := [0, 1, 2, 5, 6, 7]      # the order of "Bosses only"
static var want := ""      # test links and bots: this boss in every street, #wave-20-piper or --boss=piper
## whose picture is needed soon: the boss of this mission or at the end of this street, "" for none
static func coming(g) -> String:
	if Story.now: return KINDS[Story.now.boss if Story.now.boss >= 0 else 3] if Story.now.has("boss") else ""
	if g.street.is_empty(): return ""
	return KINDS[weekly(g, g.wave + 1) if Watch.weekly(g, "bosses") else int(g.street.boss)]
static func shut(a: Actor) -> bool: return (a as Boss).shut if a is Boss else a.kind == "lamps_b" and a.thick
static func create(i: int) -> Boss: return [Boss, Colossus, Brood, King, Conductor, Piper, Diver, Lamps][i].new()
static func asked(g) -> void: if want in KINDS and not g.street.is_empty(): g.street.boss = KINDS.find(want)
static func weekly(g, w: int) -> int: return WEEK[(w - 1) % WEEK.size()] if g.edition > 0 else (w - 1) % 3
## the boss behind the second street, i = bosses beaten; b = who would wait there. Runs from before (edition 0) keep theirs.
static func card(g, i: int, b: int) -> int:
	if g.edition < 1 or b > 2 or i < (1 if g.mode == "day" else 2): return b
	if i > 5 and Watch.dice(g.run_seed, 4100 + i).randf() > 0.6: return b
	var l := Watch.mix(Watch.dice(g.run_seed, 4000), LATER.duplicate()); var n: int = l[i % l.size()]
	return n if n != int(g.street.boss) or l.size() < 2 else l[(i + 1) % l.size()]
