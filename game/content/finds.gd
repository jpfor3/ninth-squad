class_name Finds
## What lies in the crate after a wave: a gun or a trap with a quality and a level, a core, a spell or a field kit. A mark says how good a gun or trap is:
## {"rar": 0 to 4 as in Save.RAR, "lvl": 1 to TOP, "ex": extras}. An empty mark is the one a cat brings along: no quality, the level of the hero.
## Cats hold theirs in c.gun_mark and c.trap_mark, the crate in crate.mark, players together in Breaks.tags. All dice fall inside open_break().
const TOP := 20
const STEP := 0.04                                   # damage for a level
const GUN := [0.0, 0.1, 0.2, 0.35, 0.5]              # and for a quality
const TRAP := [0.0, 0.15, 0.3, 0.5, 0.75]
const MORE := [0, 0, 1, 1, 2]                        # charges
const KITS := {"small": ["Small field kit", 0.3, 1], "large": ["Large field kit", 0.6, 2], "full": ["Full field kit", 1.0, 3]}
## extras of a gun: from Rare on, twice as good from Epic on, a Relic has two
const EXTRA := {"reload": [0.25, 0.4, "Reloads %d%% faster"], "mag": [0.3, 0.5, "Magazine +%d%%"], "crit": [0.08, 0.14, "Critical chance +%d%%"], "reach": [0.12, 0.2, "Reach +%d%%"], "thru": [1, 2, "Goes through %d more rat"]}
const SINGLE := ["shotgun", "pistols", "smg", "nailer"]      # only their shots can fly further and through a rat
static func on(g) -> bool: return g.edition > 2      # runs saved before keep what they had
static func long(g) -> bool: return g.mode == "" and Story.now.is_empty()
static func start(c: Actor) -> Dictionary: return {"rar": 0, "lvl": int(c.st.get("lv", 1)), "ex": []}
static func gun(c: Actor) -> Dictionary: return c.gun_mark if c.gun_mark else start(c)
static func trap(c: Actor) -> Dictionary: return c.trap_mark if c.trap_mark else start(c)
static func held(c: Actor, k: String) -> Dictionary: return gun(c) if k == "gun" else trap(c)
## in the endless mode every level counts, elsewhere only those above the hero's: missions are not made for stronger guns to begin with
static func factor(g, c: Actor, m: Dictionary, by: Array) -> float: return (1 + STEP * maxi(0, m.lvl - (1 if long(g) else int(c.st.get("lv", 1))))) * (1 + by[m.rar]) if on(g) else 1.0
static func gun_k(g, c: Actor) -> float: return factor(g, c, gun(c), GUN)
static func trap_k(g, c) -> float: return factor(g, c, trap(c), TRAP) if is_instance_valid(c) and c.st else 1.0
static func charges(m: Dictionary) -> int: return MORE[m.get("rar", 0)]
static func ex(c: Actor, k: String) -> float: return EXTRA[k][1 if c.gun_mark.rar > 2 else 0] if c.gun_mark and k in c.gun_mark.ex else 0.0
## what a level of a find is here: the wave, in the story the level of the mission, on the other watches the hero's own.
## Never below the hero's level, or nothing in the first waves would be worth a look
static func level(g, c: Actor) -> int: return clampi(maxi(g.wave if long(g) or Story.now else 1, int(c.st.get("lv", 1))), 1, TOP)
# ---------------------------------------------------------------- the dice
static func rarity(g) -> int:
	var w: int = mini(g.wave, TOP)
	if g.wave % 5 == 0 and Story.now.is_empty(): return 4 if randf() < 0.3 + 0.01 * w else 3      # a boss leaves something good
	if randf() > 0.25 + 0.03 * w: return 1
	return 3 if randf() < 0.1 + 0.025 * w else 2
static func roll(g, c: Actor, k: String, id: String) -> Dictionary:
	var now := held(c, k); var by: Array = GUN if k == "gun" else TRAP; var m := {"rar": rarity(g), "lvl": level(g, c), "ex": []}
	if factor(g, c, m, by) < factor(g, c, now, by): m.rar = maxi(m.rar, rarity(g))
	if id == (c.gun if k == "gun" else c.trap_kind): m.lvl = maxi(m.lvl, now.lvl)      # the same once more is always a better one
	if id == (c.gun if k == "gun" else c.trap_kind) and factor(g, c, m, by) <= factor(g, c, now, by): m.rar = mini(4, now.rar + 1)
	if k == "gun" and m.rar > 1:
		var l: Array = EXTRA.keys().filter(func(e): return Arsenal.base(id) in SINGLE or e not in ["reach", "thru"])
		for i in 2 if m.rar > 3 else 1: var e: String = l.pick_random(); l.erase(e); m.ex.append(e)
	return m
static func better(g, c: Actor, k: String) -> bool: var m := held(c, k); return m.rar < 4 or m.lvl < level(g, c)
## how much health the squad lacks, 0 to 1
static func hurt(g) -> float:
	var s := 0.0
	for c in g.cats: s += 1 - clampf(c.hp / c.max_hp, 0, 1)
	return s / maxi(1, g.cats.size())
## picks the one thing from all that could be in the crate
static func choose(g) -> void:
	var all: Dictionary = g.crate; var l := []; var ache := hurt(g)
	for k in ["gun", "gun", "gun", "trap", "trap", "core", "spell"]: if all.has(k): l.append(k)
	for k in ["core", "spell"]: if all.has(k) and g.get(k) == "": l.append_array([k, k])
	if on(g) and ache > 0.1 and not Watch.on(g, "medicine"): for i in ceili(ache * 5): l.append("kit")
	if l.is_empty(): g.crate = {}; return
	var k: String = l.pick_random()
	if k == "kit": var r := randf(); g.crate = {"kit": "full" if r < 0.15 else "large" if r < 0.5 else "small"}; return
	g.crate = {k: all[k]}
	if on(g) and k == "trap" and randf() < 0.25 and better(g, g.me, k): g.crate.trap = g.trap_kind
	if on(g) and k == "gun" and not Team.on and randf() < 0.25 and better(g, g.me, k): g.crate.gun = g.me.gun
	if on(g) and (k == "trap" or k == "gun" and not Team.on): g.crate.mark = roll(g, g.cats[0] if Team.on else g.me, k, g.crate[k])
static func heal(g, k: String) -> void:
	for c in g.cats: c.down = false; c.revive = 0; c.hp = minf(c.max_hp, maxf(c.hp, 0) + c.max_hp * KITS[k][1])
## between two waves. In the endless mode wounds last longer, that is what the kits are for
static func rest(g) -> float:
	if on(g) and long(g): return (0.05 if Rank.on(g, 6) else 0.15) + (0.1 if Team.on else 0.0)      # players together have no bots to cover them
	return 0.25 if Rank.on(g, 6) else 0.4
# ---------------------------------------------------------------- saving
static func clean(x) -> Dictionary:
	if not x is Dictionary or x.is_empty(): return {}
	var e := []; if x.get("ex") is Array: for k in x.ex: if k is String and EXTRA.has(k) and k not in e and e.size() < 2: e.append(k)
	return {"rar": Backup.whole(x.get("rar"), 0, 4), "lvl": Backup.whole(x.get("lvl"), 1, TOP, 1), "ex": e}
static func crate(x: Dictionary) -> Dictionary:
	var o := {}; var els: Array = Arsenal.TINT.keys()
	for q in [["gun", Arsenal.GUNS.keys()], ["trap", Arsenal.TRAPS.keys()], ["core", els], ["spell", els], ["kit", KITS.keys()]]: if x.get(q[0]) is String and x[q[0]] in q[1]: o[q[0]] = x[q[0]]
	var m := clean(x.get("mark")); if m and (o.has("gun") or o.has("trap")): o.mark = m
	return o
# ---------------------------------------------------------------- words
static func title(m: Dictionary) -> String: return ("%s, level %d" % [Save.RAR[m.rar][0], m.lvl]) if m.get("rar", 0) else "Level %d" % m.get("lvl", 1)
static func extras(m: Dictionary) -> String:
	return ", ".join(m.ex.map(func(k): var v: float = EXTRA[k][1 if m.rar > 2 else 0]; return (EXTRA[k][2] % roundi(v if k == "thru" else v * 100)) + ("s" if k == "thru" and v > 1 else "")))
## what changes if this cat takes it: [words, good or bad]
static func change(g, c: Actor, k: String, id: String, m: Dictionary) -> Array:
	var now := held(c, k); var o := []
	if k == "gun":
		var a: Dictionary = Arsenal.GUNS[c.gun]; var b: Dictionary = Arsenal.GUNS[id]; var d := roundi((b.dps * factor(g, c, m, GUN) / (a.dps * factor(g, c, now, GUN)) - 1) * 100)
		if d: o.append(["%+d%% damage%s" % [d, " to each" if Arsenal.wide(id) else ""], d > 0])
		var r: float = b.reach / a.reach; if absf(r - 1) > 0.08: o.append(["longer reach" if r > 1 else "shorter reach", r > 1])
	else:
		var x: int = Arsenal.TRAPS[id].charges + charges(m) - Arsenal.TRAPS[c.trap_kind].charges - charges(now); var d := roundi((factor(g, c, m, TRAP) / (factor(g, c, now, TRAP) if id == c.trap_kind else 1.0) - 1) * 100)
		if d and id not in ["glue", "cage"]: o.append(["%+d%% damage" % d, d > 0])
		elif d: o.append(["lasts %d%% %s" % [absi(d), "longer" if d > 0 else "shorter"], d > 0])
		if x: o.append(["%+d charge%s" % [x, "" if absi(x) == 1 else "s"], x > 0])
	return o
static func worth(g, c: Actor, id: String, m: Dictionary) -> float: return Arsenal.GUNS[id].dps * (1.5 if Arsenal.wide(id) else 1.0) * factor(g, c, m, GUN) * (1 + 0.06 * m.ex.size())
## would a bot take it
static func wants(g, c: Actor, k: String, id: String, m: Dictionary) -> bool:
	if k == "gun": return worth(g, c, id, m) > worth(g, c, c.gun, gun(c))
	if k == "trap": return factor(g, c, m, TRAP) > factor(g, c, trap(c), TRAP)
	return k == "kit" or g.get(k) == "" or randf() < 0.3
