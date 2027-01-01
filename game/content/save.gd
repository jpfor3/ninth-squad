class_name Save
## What stays between runs: story progress, heroes, armour, materials. Everything is one dictionary in user://save.cfg.
const HEROES := {
	"rook": {"name": "Rook", "role": "Leader", "gun": "shotgun", "hp": 128.0, "speed": 126.0, "passive": "Two close kills in a row load a heavy shove.", "ult": "Hold the Line", "ult_text": "Nobody can be hurt for four seconds."},
	"boulder": {"name": "Boulder", "role": "Tank", "gun": "launcher", "hp": 130.0, "speed": 112.0, "passive": "Standing still builds a shield. It bursts.", "ult": "Bunker", "ult_text": "A wall that rats attack first."},
	"sonjimon": {"name": "Sonjimon", "role": "Drifter", "gun": "harpoon", "hp": 125.0, "speed": 142.0, "passive": "ADHD superpower: rats slower, she's faster.", "ult": "Take It Easy", "ult_text": "Rats around her nap for four seconds."},
	"ash": {"name": "Ash", "role": "Attacker", "gun": "smg", "hp": 120.0, "speed": 134.0, "passive": "Faster near rats. A dash past them reloads.", "ult": "Overclock", "ult_text": "Five seconds of fast fire without reloading."},
	"sable": {"name": "Sable", "role": "Medic", "gun": "sprayer", "hp": 100.0, "speed": 120.0, "passive": "Heals the squad. A dash leaves clean ground.", "ult": "Second Wind", "ult_text": "Brings back the fallen and heals everyone."},
	"flint": {"name": "Flint", "role": "Engineer", "gun": "pistols", "hp": 128.0, "speed": 122.0, "passive": "Fast traps that set each other off.", "ult": "Scrapstorm", "ult_text": "A ring of eight mousetraps."},
	"vesper": {"name": "Vesper", "role": "Sniper", "gun": "railgun", "hp": 85.0, "speed": 124.0, "passive": "Kills heal. A held shot hits much harder.", "ult": "Dead Silence", "ult_text": "Time slows down for the rats."}}
const SLOTS := {"head": "Helmet", "body": "Vest", "paws": "Gloves", "feet": "Boots"}
const RAR := [["Worn", Color("9aa5a6")], ["Solid", Color("7fc46a")], ["Rare", Color("4fa8e8")], ["Epic", Color("c07af0")], ["Relic", Color("ff9a3c")]]
## each piece: name, armour, one bonus [key, value, text]
const SETS := {
	"runner": {"name": "Alley Runner", "mat": "leather", "two": "Dash comes back 30% faster", "four": "Every dash leaves a decoy",
		"head": ["Runner hood", 12, "speed", 0.04, "Speed +4%"], "body": ["Courier vest", 26, "hp", 15.0, "Health +15"], "paws": ["Grip wraps", 9, "reload", 0.15, "Reload 15% faster"], "feet": ["Rooftop boots", 11, "dash", 0.2, "Dash distance +20%"]},
	"bulwark": {"name": "Bulwark", "mat": "plate", "two": "A shield of 60 in every wave", "four": "A broken shield sends out a shockwave",
		"head": ["Riot helmet", 28, "hp", 20.0, "Health +20"], "body": ["Plated carrier", 62, "hp", 40.0, "Health +40"], "paws": ["Breaker gauntlets", 20, "dmg", 0.05, "Damage +5%"], "feet": ["Anchor boots", 24, "nopush", 1.0, "Cannot be pushed"]},
	"storm": {"name": "Stormweaver", "mat": "powder", "two": "Spells come back 20% faster", "four": "A spell reloads your gun and your dash",
		"head": ["Coil headset", 14, "build", 0.2, "Elements build up 20% faster"], "body": ["Capacitor coat", 30, "ult", 0.2, "Ultimate charges 20% faster"], "paws": ["Conductor gloves", 10, "mag", 0.15, "Magazine +15%"], "feet": ["Grounded boots", 13, "speed", 0.04, "Speed +4%"]},
	"plague": {"name": "Plaguewalker", "mat": "leather", "two": "Each kill heals 1 health", "four": "Rats you kill poison the rats around them",
		"head": ["Filter mask", 16, "hp", 15.0, "Health +15"], "body": ["Rubber coat", 34, "hp", 25.0, "Health +25"], "paws": ["Tainted claws", 11, "dmg", 0.06, "Damage +6%"], "feet": ["Sludge waders", 15, "speed", 0.03, "Speed +3%"]},
	"night": {"name": "Nightstalker", "mat": "powder", "two": "Critical chance +12%", "four": "A critical kill makes you untouchable for a second",
		"head": ["Night goggles", 13, "crit", 0.04, "Critical chance +4%"], "body": ["Shadow cloak", 24, "dmg", 0.05, "Damage +5%"], "paws": ["Steady gloves", 9, "critd", 0.25, "Critical damage +25%"], "feet": ["Silent soles", 10, "speed", 0.03, "Speed +3%"]},
	"rift": {"name": "Riftwalker", "mat": "powder", "two": "Your dash swaps gun core and spell", "four": "After a swap, your next hit has full effect",
		"head": ["Split visor", 14, "build", 0.2, "Elements build up 20% faster"], "body": ["Edge mantle", 27, "ult", 0.15, "Ultimate charges 15% faster"], "paws": ["Fault gloves", 11, "dmg", 0.05, "Damage +5%"], "feet": ["Offset boots", 12, "dash", 0.15, "Dash distance +15%"]},
	"trapper": {"name": "Trapper", "mat": "leather", "two": "Traps come back 35% faster", "four": "Dash over your trap: it goes off, 50% stronger",
		"head": ["Wire hood", 15, "hp", 15.0, "Health +15"], "body": ["Tool coat", 30, "trap", 0.12, "Trap damage +12%"], "paws": ["Spring gloves", 10, "trap", 0.08, "Trap damage +8%"], "feet": ["Soft treads", 13, "speed", 0.03, "Speed +3%"]},
	"handler": {"name": "Handler", "mat": "leather", "two": "Partner: 15% more damage, back up faster", "four": "Your ultimate fills half of your partner's",
		"head": ["Tag-reader hood", 15, "hp", 15.0, "Health +15"], "body": ["Keeper's coat", 29, "hp", 25.0, "Health +25"], "paws": ["Handler's gloves", 10, "reload", 0.12, "Reload 12% faster"], "feet": ["Quiet clogs", 13, "speed", 0.04, "Speed +4%"]},
	"scavenger": {"name": "Scavenger", "mat": "leather", "two": "Finds fly to you from twice as far", "four": "Every 25th find sets off a scrap blast around you",
		"head": ["Cap-lined hat", 14, "hp", 15.0, "Health +15"], "body": ["Pouch coat", 29, "hp", 20.0, "Health +20"], "paws": ["Picker's gloves", 10, "reload", 0.12, "Reload 12% faster"], "feet": ["Patched boots", 13, "speed", 0.05, "Speed +5%"]},
	"siege": {"name": "Siege Gunner", "mat": "plate", "two": "Stand still for a second: damage +15%", "four": "The last shot of a magazine explodes",
		"head": ["Gunner's helmet", 25, "dmg", 0.04, "Damage +4%"], "body": ["Ammo harness", 54, "mag", 0.15, "Magazine +15%"], "paws": ["Recoil mitts", 18, "reload", 0.12, "Reload 12% faster"], "feet": ["Braced boots", 22, "nopush", 1.0, "Cannot be pushed"]},
	"medic": {"name": "Field Medic", "mat": "leather", "two": "Medkits heal 50% more", "four": "Help up in half the time, both get a shield of 40",
		"head": ["Medic's cap", 14, "hp", 20.0, "Health +20"], "body": ["Field coat", 31, "hp", 30.0, "Health +30"], "paws": ["Bandaged paws", 10, "ult", 0.12, "Ultimate charges 12% faster"], "feet": ["Runner's wraps", 12, "speed", 0.05, "Speed +5%"]},
	"ember": {"name": "Cinder Guard", "mat": "powder", "two": "Rats that hit you catch fire", "four": "Burning rats explode when they die",
		"head": ["Brigade helmet", 17, "hp", 15.0, "Health +15"], "body": ["Charred coat", 33, "hp", 20.0, "Health +20"], "paws": ["Coal gloves", 11, "build", 0.15, "Elements build up 15% faster"], "feet": ["Ash boots", 13, "dash", 0.12, "Dash distance +12%"]}}
const STASH := 40
static var d := {}
static var mute := false      # simulations never write
static func fresh() -> Dictionary:
	return {"done": {}, "heroes": ["rook"], "guns": ["shotgun"], "traps": ["snap"], "els": [], "slots": [], "spells": false, "bag": 0, "hard": false, "xp": {}, "eq": {}, "gun": {}, "trap": "snap", "core": "", "spell": "", "kit": {},
		"stash": [], "bank": {"scrap": 0, "leather": 0, "powder": 0, "plate": 0}, "pair": ["rook", "boulder"], "taught": [], "stock": {}, "collars": [], "collar": {}, "run": {}, "marks": {}, "rank": 1, "at": 1, "heat": 1, "book": {}, "found": {}, "paid": [], "skill": {}, "own": [], "rooms": {}, "habit": {}, "show": 0, "team": {}}
static func open(cf: ConfigFile) -> void:
	d = fresh(); var s: Dictionary = cf.get_value("story", "data", {})
	for k in s: if d.has(k) and typeof(s[k]) == typeof(d[k]): d[k] = s[k]
	d.rooms = Rooms.clean(d.rooms); Story.catch_up()
static func write(cf: ConfigFile) -> void: cf.set_value("story", "data", d)
static func level(h: String) -> int: return mini(10, int(sqrt(d.xp.get(h, 0) / 60.0)) + 1)
static func level_part(h: String) -> float:
	var l := level(h); return 1.0 if l >= 10 else (d.xp.get(h, 0) / 60.0 - (l - 1) * (l - 1)) / float(l * l - (l - 1) * (l - 1))
static func worn(h: String) -> Dictionary: return d.eq.get(h, {})
static func gun(h: String) -> String: return Arsenal.fit(h, d.gun.get(h, HEROES[h].gun))
## trap, core or spell of one hero. Who has not chosen yet has what the squad had when it was one choice for all
static func kit(h: String, k: String) -> String: var v: String = d.kit.get(h, {}).get(k, ""); return v if v in d["traps" if k == "trap" else "els"] else d[k]
static func choose(h: String, k: String, v: String) -> void:
	if not d.kit.has(h): d.kit[h] = {}
	d.kit[h][k] = v
static func armour(it: Dictionary) -> int: return int(SETS[it.set][it.slot][1] * (1 + 0.25 * it.rar) * (1 + 0.15 * it.lvl))
static func sets(h: String) -> Dictionary:
	var n := {}
	for s in worn(h): var k: String = worn(h)[s].set; n[k] = n.get(k, 0) + 1
	return n
## all bonuses of a hero as numbers; missing keys count as 0
static func stats(h: String) -> Dictionary:
	var s := {"armour": 0, "hp": 0.0, "dmg": 0.03 * (level(h) - 1), "crit": 0.08, "critd": 0.0, "speed": 0.0, "reload": 0.0, "dash": 0.0, "build": 0.0, "ult": 0.0, "mag": 0.0, "trap": 0.0, "nopush": 0.0, "two": [], "four": [], "skills": [], "collar": d.collar.get(h, "")}
	s["lv"] = 1 if Watch.lent else level(h)
	if Watch.lent: s.armour = 110; s.hp = 30.0; s.dmg = 0.12; s.collar = ""; return s      # the Night Order is the same for everyone
	s.hp += 4.0 * (level(h) - 1)
	for k in worn(h):
		var it: Dictionary = worn(h)[k]; var p: Array = SETS[it.set][it.slot]; s.armour += armour(it); s[p[2]] += p[3] * (1.0 if p[2] == "nopush" else 1 + 0.2 * it.rar)
	var n := sets(h)
	for k in n:
		if n[k] >= 2: s.two.append(k)
		if n[k] >= 4: s.four.append(k)
	if "night" in s.two: s.crit += 0.12
	if s.collar == "gold": s.armour = int(s.armour * 0.75)
	if h == "vesper" and not Quirk.live("vesper"): s.dmg += 0.12
	Skill.add(h, s)
	return s
static func soak(a: float) -> float: return a / (a + 260.0)      # share of damage that armour stops
static func build(h: String) -> Actor:
	var q: Dictionary = HEROES[h]; var s := stats(h); var c := Actor.new().setup(h, q.hp + s.hp, q.speed * (1 + s.speed), 9.0)
	c.st = s; c.gun = gun(h); c.mag = mag(c); c.ammo = c.mag; c.add_gun()
	var n: String = Arsenal.GUNS[c.gun].get("art", "")
	if n: Art.put(c.arm, n)
	Rooms.fit(c); c.look = Wear.of(h); Wear.dress(c); return c
static func mag(c: Actor) -> int: return int(ceil(Arsenal.GUNS[c.gun].mag * (1 + c.st.get("mag", 0.0) + Finds.ex(c, "mag"))))
## the bonus of a piece in words, with its quality counted in
static func bonus(it: Dictionary) -> String:
	var p: Array = SETS[it.set][it.slot]
	if p[2] == "nopush": return p[4]
	var rx := RegEx.create_from_string("\\d+"); var m := rx.search(p[4])
	return rx.sub(p[4], str(roundi(int(m.get_string()) * (1 + 0.2 * it.rar)))) if m else p[4]
static func name_of(it: Dictionary) -> String: return SETS[it.set][it.slot][0]
## sets that can drop: Riftwalker needs a core and a spell, Trapper comes with chapter 2, Handler with chapter 3, the later ones as in Sets.NEEDS. Half of all drops belong to a set your leader already wears.
static func kinds() -> Array: return SETS.keys().filter(func(k): return {"rift": d.spells, "trapper": Story.is_open(1, 0), "handler": Story.is_open(2, 0)}.get(k, Sets.is_open(k, d.done)))
static func pick_set() -> String:
	var mine: Array = sets(pair(false)[0]).keys().filter(func(k): return k in kinds())
	return mine.pick_random() if mine and randf() < 0.5 else kinds().pick_random()
## a random piece for an opened slot, or {} while no slot is open
static func loot(lv: int, luck := 0) -> Dictionary:
	if d.slots.is_empty(): return {}
	var r := luck
	while r < 4 and randf() < 0.16 + lv * 0.016: r += 1
	return {"set": pick_set(), "slot": d.slots.pick_random(), "rar": mini(r, 4), "lvl": 0}
static func keep(it: Dictionary) -> bool:
	Book.found(it)
	if d.stash.size() >= STASH: gain(scraps(it)); return false
	it["new"] = true; d.stash.append(it); return true
static func scraps(it: Dictionary) -> Dictionary: return {"scrap": 30 * (it.rar + 1) + spent(it).scrap / 2, SETS[it.set].mat: 4 + 2 * it.rar + spent(it).mat / 2}
## what the levels of a piece have cost, half of it comes back
static func spent(it: Dictionary) -> Dictionary: return {"scrap": 30 * it.lvl * (it.lvl + 1) * (it.rar + 1), "mat": 3 * it.lvl * (it.lvl + 1)}
static func price(it: Dictionary) -> Dictionary: return Rooms.cheaper({"scrap": 60 * (it.lvl + 1) * (it.rar + 1), SETS[it.set].mat: 6 * (it.lvl + 1)})
static func can_pay(c: Dictionary) -> bool: return c.keys().all(func(k): return d.bank[k] >= c[k])
static func pay(c: Dictionary) -> void: for k in c: d.bank[k] -= c[k]
static func gain(c: Dictionary) -> void: for k in c: if d.bank.has(k): d.bank[k] += int(c[k])
static func wear(h: String, it: Dictionary) -> void:
	if not d.eq.has(h): d.eq[h] = {}
	d.stash.erase(it); var old: Dictionary = d.eq[h].get(it.slot, {})
	if old: d.stash.append(old)
	d.eq[h][it.slot] = it
static func strip(h: String, slot: String) -> bool:
	if d.stash.size() >= STASH: return false
	d.stash.append(d.eq[h][slot]); d.eq[h].erase(slot); return true
## the squad for a mode: the Long Watch lends you Boulder before you have met him
static func allowed(watch: bool) -> Array:
	var a: Array = d.heroes.duplicate()
	if watch and "boulder" not in a: a.append("boulder")
	return a
static func pair(watch: bool) -> Array:
	var a := allowed(watch); var p: Array = d.pair.filter(func(h): return h in a)
	for h in a: if p.size() < 2 and h not in p: p.append(h)
	return p
