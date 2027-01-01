extends Node2D
## Ninth Squad, chapter 1: five waves outside the fire station, The Foreman last, then as long as you dare.
const MAP := Vector2(1600, 1000)
const CELL := 25.0
const GW := 64
const GH := 40
const TILT := 0.7          # the street is seen from above at an angle: circles on it are flattened
const SMALL := 30.0        # up to this radius air() knows who touches no wall
const CAP := 40            # living rats at the same time
const INSTINCTS := {
	"Pounce": ["Claw", "A dash into a rat deals heavy damage."], "Red Mist": ["Claw", "Each close kill adds 2% damage until the wave ends."],
	"Cornered": ["Claw", "With five rats close to you, fire 25% faster."], "Slam the Door": ["Claw", "Rats pushed into walls are stunned."],
	"Weak Knees": ["Eye", "The first hit on a rat slows it."], "Empty Chamber": ["Eye", "The last shot in a magazine deals triple damage."], "Long Night Eyes": ["Eye", "Shots deal more damage the further they fly."],
	"Thick Fur": ["Hide", "The first hit in each wave does nothing."], "Landing Feet": ["Hide", "You cannot be hit for half a second after a dash."], "Warm Blood": ["Hide", "You heal slowly while you fight."],
	"Spare Springs": ["Snare", "A trap that kills returns its charge."], "Minefield": ["Snare", "Traps grow 5% stronger for each trap on the ground."], "Bad Step": ["Snare", "Rats that survive a trap take 30% more damage."],
	"Exit Plan": ["Snare", "Your dash drops a small mousetrap behind you."], "Domino": ["Snare", "One in four traps sets off its neighbour."]}
var gates: Array = []
var here := 0             # which map
var start_at := Vector2(300, 300)
var ground: Sprite2D
var prop_nodes: Array = []
## Core, spell and kind of trap. In the Long Watch the squad shares them. In the story each cat has its own (Actor), and these are the ones of the cat you play
var core := "":      # element in the guns: fire frost storm venom gravity light
	set(v): core = v; for c in cats: if c == me or Story.now.is_empty(): c.core = v
var crate := {}           # what the crate after a wave holds, one thing: {"gun": id, "mark": how good it is}, see content/finds.gd
var trap_kind := "snap":
	set(v): trap_kind = v; for c in cats: if c == me or Story.now.is_empty(): c.trap_kind = v
var trap_mark := {}:       # its quality and level
	set(v): trap_mark = v; for c in cats: if c == me or Story.now.is_empty(): c.trap_mark = v
var state := "title"
var hero := "rook"
var cats: Array[Actor] = []
var rats: Array[Actor] = []
var decoys: Array[Actor] = []
var me: Actor
var boss: Boss
var bullets: Array[Dictionary] = []
var traps: Array[Dictionary] = []
var pools: Array[Dictionary] = []
var drops: Array[Dictionary] = []
var haven := {}            # endless: what was there after the last boss, safe from a fall
const LIES := 0.8      # seconds until a piece has come to rest
var parts: Array[Dictionary] = []
var words: Array[Dictionary] = []
var rects: Array[Rect2] = []
var field := PackedInt32Array()
var mate_field := PackedInt32Array()
var blocked := PackedByteArray()
var field_t := 0.0
var hunt_field := PackedInt32Array()
var spell := "":
	set(v): spell = v; for c in cats: if c == me or Story.now.is_empty(): c.spell = v
var spell_cd := 0.0
var wave := 0
var total := 0
var queue: Array[String] = []
var spawn_t := 0.0
var clear_t := 0.0
var intro_t := 0.0
var pouch := {}
var up := {}
var owned := {}
var perks := {}
var offer: Array = []
var picked := ""
var mist := 0.0
var hold_t := 0.0
var kills := 0
var trap_kills := 0
var run_time := 0.0
var best := 0
var cleared := 0           # waves cleared in this run
var mode := ""             # the Long Watch: "" endless, day, week
var run_key := 0
var run_seed := 0
var edition := 0           # what a run may hold: 0 = saved before the later bosses and rats came, 1 = before the long waves, 2 = before guns and traps had levels
var street := {}           # map, rule, gift and boss of these five waves, empty in the story
var shape := ""
var one_gate := -1
var xp_more := 0           # waves that count twice
var full := false          # all ten waves of the Night Order
var prize := ""
var asked := 0              # the wave after which the radio was asked for other streets
var rank := 1              # Watch rank of this run
var heat := 1              # difficulty of this run, see content/heat.gd
var seen := {}             # rats beaten in this run by kind, for the field book
var met := {}              # bosses met in this run
var sim_rank := 1
var sim_skill := -1        # --skills=0 or 1: everyone on level 9 with the left or the right upgrades, 2: level 9 without
var best_was := 0          # before this run
var won := false
var trauma := 0.0
var freeze := 0.0
var help := {}
var cam: Camera2D
var world: Node2D
var decal: Node2D
var top: Node2D
var hud: Control
var players: Array[AudioStreamPlayer] = []
var sounds := {}
var last_play := {}
var sound_on := true
var music_on := true
var sim := false
var sim_end := 5
var sim_from := 0
var sim_log := {}
var paused := false
var bag: Array = []       # armour found in this run
var banked := false
var did := {}             # what the player has tried in this run, for hints
var left := false         # the player ended the run
var naps: Array[Dictionary] = []      # rings of Take It Easy
var still_t := 0.0        # Dead Silence: rats are slow
var sim_mission := ""
var sim_with: PackedStringArray = []
var sim_t := 0.0
var sim_team: PackedStringArray = []      # --team=ash,flint
var sim_gun := ""      # --hold-gun=launcher: what the first cat starts with
var ache := 0.0             # for the bots: health bars lost in this run, and how often a cat went down
var falls := 0
func _ready() -> void:
	randomize(); Art.setup(); perks = INSTINCTS.duplicate(); perks.merge(Perks.LIST); perks.merge(Habits.DEALS)
	for a in OS.get_cmdline_user_args():
		if a == "--sim": sim = true
		if a.begins_with("--until="): sim_end = int(a.substr(8))
		if a.begins_with("--from="): sim_from = int(a.substr(7))
		if a.begins_with("--mission="): sim_mission = a.substr(10)
		if a.begins_with("--job="): sim_mission = a.substr(6)      # rook-1
		if a.begins_with("--with="): sim_with = a.substr(7).split(",")      # gear for the bot that leads: --with=harpoon,turret,twin
		if a.begins_with("--team="): sim_team = a.substr(7).split(",")
		if a.begins_with("--hold-gun="): sim_gun = a.substr(11)
		if a.begins_with("--mode="): mode = a.substr(7)
		if a.begins_with("--shift="): Watch.shift = int(a.substr(8))
		if a.begins_with("--rank="): sim_rank = int(a.substr(7))
		if a.begins_with("--heat="): Heat.sim = clampi(int(a.substr(7)), 0, Heat.LIST.size() - 1)
		if a.begins_with("--rooms="): Rooms.sim_level = int(a.substr(8))
		if a.begins_with("--meal="): Rooms.sim_meal = a.substr(7).split(",")
		if a.begins_with("--skills="): sim_skill = int(a.substr(9))
		if a.begins_with("--boss="): Bosses.want = a.substr(7)
		if a.begins_with("--event="): Twist.force = a.substr(8)
		if a.begins_with("--hero="): hero = a.substr(7)
		Orders.arg(a); Team.arg(a); Quirk.arg(a)
		if a.begins_with("--seed="): seed(int(a.substr(7)))
	Sets.pictures()
	ground = Sprite2D.new(); ground.centered = false; ground.scale = Vector2(0.5, 0.5); ground.texture_repeat = CanvasItem.TEXTURE_REPEAT_MIRROR; ground.region_enabled = true; ground.region_rect = Rect2(-500, -400, 4200, 2800); ground.position = Vector2(-250, -200); add_child(ground)
	decal = Node2D.new(); add_child(decal); decal.draw.connect(draw_decals)
	world = Node2D.new(); world.y_sort_enabled = true; add_child(world)
	top = Node2D.new(); add_child(top); top.draw.connect(draw_top)
	cam = Camera2D.new(); add_child(cam); cam.position = Vector2(560, 400)
	load_map(0)
	for i in 12:
		var p := AudioStreamPlayer.new(); add_child(p); players.append(p)
	for n in ["shotgun", "launch", "boom", "snap", "set", "dash", "squeak", "hurt", "clang", "pick", "click", "reload", "swing", "horn", "win", "shoot"] + Sound.LIST: sounds[n] = load("res://sfx/%s.wav" % n)
	Sound.reset()
	var layer := CanvasLayer.new(); add_child(layer)
	hud = preload("res://hud.gd").new(); hud.g = self; layer.add_child(hud)
	var cf := ConfigFile.new()
	Save.d = Save.fresh()
	if not sim and Backup.read(cf): Save.open(cf); best = cf.get_value("run", "best", 0); sound_on = cf.get_value("run", "sound", true); music_on = cf.get_value("run", "music", sound_on); Feel.shaking = cf.get_value("run", "shake", true); Power.saving = cf.get_value("run", "saver", false); Book.catch_up(best)
	Purse.claim(self)
	if OS.has_feature("web"):      # test links: #wave-7, #shop-4, add a cat (-sonjimon), -ready for a full ultimate, -wise for rank 4
		var h: Array = str(JavaScriptBridge.eval("location.hash.slice(1)", true)).split("-")
		if "notch" in h: hud.notch = 59.0
		Street.force = "live" in h      # #wave-9-live, #mission-2-2-live: the levers of the street pull themselves
		for k in Twist.EVENTS.keys() + ["elites"]: if k in h: Twist.force = k      # #wave-8-shells
		for k in Recruits.KINDS: if k in h: Recruits.want = k      # #wave-12-digger
		for k in Bosses.KINDS: if k in h: Bosses.want = k      # #wave-20-piper
		Wear.want = h.filter(func(k): return Save.SETS.has(k))      # #wave-9-rook-bulwark
		if h.size() > 2 and h[0] in ["mission", "station", "result"] and h[1].is_valid_int() and h[2].is_valid_int():      # #mission-2-3, #station-3-1 with everything before it finished, never saved
			Save.mute = true; Story.pretend(clampi(int(h[1]), 1, Story.CH.size()) - 1, clampi(int(h[2]), 1, 6) - 1); sim_with = PackedStringArray(h.slice(3)); give()
			if h[0] != "station": Station.ch = clampi(int(h[1]), 1, Story.CH.size()) - 1; Station.mi = clampi(int(h[2]), 1, 6) - 1; Story.begin(self, clampi(int(h[1]), 1, Story.CH.size()) - 1, clampi(int(h[2]), 1, 6) - 1)
			if h[0] == "mission" and "last" in h: Story.part = Story.now.get("parts", 1) - 1; next_wave()      # #mission-3-5-last: the last wave
			if h[0] == "station": state = "home"; for i in 4: if "rooms%d" % i in h: Rooms.pretend(i); Station.tab = "rooms"      # #station-4-1-rooms2
			if h[0] == "station" and "full" in h:      # a field book with many pages
				Save.d.rank = 6; Save.d.at = 6; var i := 0
				for q in Book.RATS + Book.ELITES + Book.BOSSES: Save.d.book[q[0]] = [400, 40, 2, 9][i % 4]; i += 1
				Rooms.pretend(-1)
				for k in Save.HEROES: Save.d.xp[k] = 60 * 30; Save.d.skill[k] = [0, 1, -1]
			if h[0] == "result": Rooms.pretend(2 if "rooms2" in h else 0); pouch = {"scrap": 240, "leather": 14, "powder": 9, "plate": 3}; find(Save.loot(8, 2), Vector2.ZERO); finish(true); state = "after" if Station.epilogue() else "won"
		elif h.size() > 2 and h[0] in ["job", "result"] and Jobs.LIST.has(h[1]) and h[2].is_valid_int():      # #job-rook-1, #result-rook-3, never saved
			sim_with = PackedStringArray(h.slice(3)); start_job(h[1], clampi(int(h[2]), 1, 3) - 1)
			if h[0] == "result": pouch = {"scrap": 240, "leather": 14, "powder": 9, "plate": 3}; find(Save.loot(8, 2), Vector2.ZERO); finish(true); state = "after" if Station.epilogue() else "won"
		elif h.size() > 1 and h[0] in ["wave", "shop"] and h[1].is_valid_int():
			Save.mute = true; sim_from = clampi(int(h[1]), 1, 60); var lead: Array = Save.HEROES.keys().filter(func(k): return k in h)
			if lead and lead[0] not in ["rook", "boulder"]: Story.pretend(3, 5); Save.d.pair = [lead[0], "rook"]
			if "wise" in h: Save.d.rank = 4; Save.d.at = 4      # bosses with their second-visit moves
			start_run(lead[0] if lead else "rook"); sim_from = 0; if "ready" in h: for c in cats: c.ult = 1.0
			if "full" in h:      # a long run: many Instincts and a full backpack
				Save.mute = true; Story.pretend(3, 5); for k in perks.keys().slice(0, 23): owned[k] = 1
				Save.d.bag = 14; cleared = wave - 1; pouch = {"scrap": 5990, "leather": 384, "powder": 231, "plate": 158}; kills = 1412; trap_kills = 96; run_time = 698; for i in 11: find(Save.loot(9, i % 4), Vector2.ZERO)
			if h[0] == "shop":
				pouch = {"scrap": 240, "leather": 14, "powder": 9, "plate": 3}; for a in rats: a.queue_free()
				rats.clear(); queue.clear(); boss = null; open_break()
				if "street" in h: Rooms.pretend(3); state = "street"      # #shop-10-full-street: the choice with a full radio room
	if sim_skill >= 0: for k in Save.HEROES: Save.d.xp[k] = 60 * 64; if sim_skill < 2: Save.d.skill[k] = [sim_skill, sim_skill, sim_skill]
	if sim and Jobs.LIST.has(sim_mission.get_slice("-", 0)): start_job(sim_mission.get_slice("-", 0), clampi(int(sim_mission.get_slice("-", 1)), 1, 3) - 1)
	elif sim and sim_mission: var q := sim_mission.split("-"); Story.pretend(int(q[0]) - 1, int(q[1]) - 1); give(); Story.begin(self, int(q[0]) - 1, int(q[1]) - 1)
	elif sim: start_run(hero)
	Team.booted(self)
func start_job(h: String, i: int) -> void: Save.mute = true; Jobs.pretend(h, i); give(h); Jobs.begin(self, h, i)      # test links and bots
func give(h: String = Save.pair(false)[0]) -> void:
	for k in sim_with:
		if Arsenal.GUNS.has(k):
			var o: String = Arsenal.GUNS[k].get("own", "")      # an own gun brings its cat along as the leader
			if o: Save.d.own.append(o); Save.d.pair = [o, h if h != o else Save.pair(false)[1]]; h = o
			Save.d.gun[h] = k
		elif Arsenal.TRAPS.has(k): Save.d.trap = k; Save.d.kit.clear()
		elif Gear.COLLARS.has(k): Save.d.collar.erase(h); Gear.wear(h, k)
		elif Save.SETS.has(k): for s in Save.d.slots: Save.d.eq[h][s].set = k
func load_map(i: int) -> void:
	here = i % Maps.LIST.size(); var q: Dictionary = Maps.LIST[here]; ground.texture = null; ground.texture = load(q.image); gates = q.gates; start_at = q.start
	for s in prop_nodes: s.queue_free()
	prop_nodes.clear(); rects.assign(q.rects); field = PackedInt32Array(); mate_field = PackedInt32Array(); field_t = 0
	for p in Maps.props(here):
		var s := Art.sprite(p[0]); s.position = Vector2(p[1], p[2]); world.add_child(s); prop_nodes.append(s)
		var f: Vector2 = Maps.FOOT[p[0]]; rects.append(Rect2(p[1], p[2] - f.y, f.x, f.y)); s.set_meta("tall", f.x >= 130); s.set_meta("wide", f.x)
	block(); Street.build(self); Nights.build(self); Art.expect(Bosses.coming(self))
## a prop that is gone leaves free ground
func open_prop(i: int, r := Rect2(-9000, -9000, 1, 1)) -> void: rects[Maps.LIST[here].rects.size() + i] = r; block(); field_t = 0; hunt_field = PackedInt32Array(); Story.lanes.clear()
func block() -> void:
	walls()
	blocked.resize(GW * GH); blocked.fill(0)
	for k in GW * GH:
		var c := Vector2(k % GW + 0.5, k / GW + 0.5) * CELL
		for r in rects:
			if r.grow(9).has_point(c): blocked[k] = 1
## what is known about each cell of the map, so that forty rats do not ask for every wall in every step. Found out when first needed;
## walls() forgets it, whoever changes rects or blocked calls it
var airy := PackedByteArray()      # 0 not known yet, 1 known, + 2: no wall on the way to a cell beside it, + 4: no wall within reach of somebody small
var beside: Array[PackedInt32Array] = []      # the cells one can walk to from here, in the order steer() looks at them
var seen_walls: Array[Rect2] = []
func walls() -> void:
	airy.resize(GW * GH); airy.fill(0); beside.clear(); beside.resize(GW * GH); seen_walls = rects.duplicate()
func air(k: int) -> int:
	if airy[k]: return airy[k]
	var x := k % GW; var y := k / GW; var q := Rect2(x * CELL, y * CELL, CELL, CELL); var near := q.grow(15); var far := q.grow(SMALL + 1); var a := 7; var l := PackedInt32Array()
	for r in rects:
		if r.intersects(near): a &= 5
		if r.intersects(far): a &= 3
	for dy: int in [-1, 0, 1]:
		for dx: int in [-1, 0, 1]:
			var i := x + dx; var j := y + dy
			if dx == 0 and dy == 0 or i < 0 or j < 0 or i >= GW or j >= GH or blocked[i + j * GW]: continue
			if dx and dy and (blocked[x + dx + y * GW] or blocked[x + (y + dy) * GW]): continue
			l.append(i + j * GW)
	beside[k] = l; airy[k] = a; return a
func save() -> void:
	if Team.on: Purse.store(self); return
	if sim or Save.mute: return
	var cf := ConfigFile.new(); Save.write(cf); cf.set_value("run", "best", best); cf.set_value("run", "sound", sound_on); cf.set_value("run", "music", music_on); cf.set_value("run", "shake", Feel.shaking); cf.set_value("run", "saver", Power.saving); Backup.store(cf)
func play(n: String, db := 0.0, gap := 0.04) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if sim or not sound_on or now - last_play.get(n, -1.0) < gap: return
	last_play[n] = now
	for p in players:
		if not p.playing: p.stream = sounds[n]; p.volume_db = db - 5.0; p.pitch_scale = 1.0 if n in Sound.TUNED else Team.looks.randf_range(0.94, 1.07) if Team.on else randf_range(0.94, 1.07); p.play(); return
# ---------------------------------------------------------------- run
func _exit_tree() -> void: if sim: print("QUIRK ", JSON.stringify(Quirk.n))
func start_run(h: String) -> void:
	hero = h
	for a in cats + rats + decoys: a.queue_free()
	for d in traps + drops: d.node.queue_free()
	if boss and boss.ball_spr: boss.ball_spr.queue_free()
	cats.clear(); rats.clear(); decoys.clear(); traps.clear(); drops.clear(); bullets.clear(); pools.clear(); parts.clear(); words.clear(); boss = null
	seen = {}; pouch = {"scrap": 0, "leather": 0, "powder": 0, "plate": 0}; up = {"gun": 0, "vest": 0, "trap": 0}; owned = {}; core = ""; wave = 0; kills = 0; trap_kills = 0; run_time = 0; won = false; help = {}; hold_t = 0
	best_was = best; cleared = 0; Watch.settle(self); Watch.cut = false; Station.xp.clear()
	var story := not Story.now.is_empty(); bag = []; haven.bag = []; banked = false; did = {}; left = false; still_t = 0; naps.clear(); sim_t = 0
	for s in Story.spots: if s.node: s.node.queue_free()
	core = ""; spell = ""; spell_cd = 0; crate = {}; trap_kind = "snap"; trap_mark = {}; RatPack.reset(self); Arsenal.reset(self); Quirk.reset(); Elements.reset(self); Feel.reset(); Orders.reset(); Watch.prepare(self); Rooms.begin(self); load_map(Story.now.map if story else street.map)
	var team: Array = Save.pair(not story); if h not in team: team = [h, team[0]]
	team.erase(h); team.push_front(h)
	if story and Story.now.get("friend", "") in team: team.erase(Story.now.friend)
	if story and Story.now.has("alone"): team = [h]
	if not story: team = Watch.team(self, team)
	if sim_team: team = Array(sim_team)
	for k in team:
		var c := Save.build(k); c.position = start_at + Vector2(44 * cats.size(), 0); c.bot = cats.size() > 0 or sim
		world.add_child(c); cats.append(c); fit(c)
	me = cats[0]; Watch.equip(self)
	if story: core = me.core; spell = me.spell; trap_kind = me.trap_kind
	if sim_gun: arm(me, sim_gun)
	cam.position = me.position; wave = maxi(0, sim_from - 1); if sim_from > 1: up = {"gun": sim_from / 2, "vest": sim_from / 2, "trap": sim_from / 3}; street.map = (wave / 5) % Maps.LIST.size(); street.boss = (wave / 5) % 3; load_map(street.map)
	Bosses.asked(self)
	if story: wave = Story.now.level - 1; Story.setup(self)
	next_wave()
## a new cat gets its own core, spell and trap in the story, else what the squad has
func fit(c: Actor) -> void:
	var own := not Story.now.is_empty(); c.core = Save.kit(c.kind, "core") if own else core; c.trap_kind = Save.kit(c.kind, "trap") if own else trap_kind; c.trap_mark = {} if own else trap_mark
	c.spell = spell if not own else Save.kit(c.kind, "spell") if Save.d.spells else ""
func max_traps(c: Actor = null) -> int: return maxi(1, Arsenal.TRAPS[c.trap_kind if c else trap_kind].charges + (Finds.charges(c.trap_mark if c else trap_mark)) + (1 if up.get("trap", 0) >= 3 else 0) - (1 if Gear.has(c, "twin") else 0) - (1 if "All In" in owned else 0) + Skill.traps(c) + Rooms.traps() + (2 if Watch.gift(self, "springs") else 0))
func next_wave() -> void:
	wave += 1
	if Story.now: Story.part += 1
	elif wave > 1 and wave % 5 == 1:
		load_map(street.map)
		for i in cats.size(): cats[i].position = start_at + Vector2(44 * i, 0)
		cam.position = start_at; Arsenal.reset(self)
		for d in decoys: d.queue_free()
		decoys.clear()
	Orders.wave(self); Twist.reset(); Sets.reset(); mist = 0; picked = ""; state = "play"; paused = false; clear_t = 0; intro_t = 2.6; spawn_t = 1.6; queue.clear()
	for c in cats:
		if Watch.gift(self, "early"): c.ult = minf(1.0, c.ult + 0.5)
		Skill.wave(c); c.thick = "Thick Fur" in owned; c.tag = true; c.charged = false; c.traps = max_traps(c); c.ammo = c.mag; c.reload = 0; c.shield = 60.0 if "bulwark" in c.st.get("two", []) else 0.0
	if Story.now:
		Story.fill(self); queue.shuffle(); Gear.bell(self)
		if Story.boss_now(): put_boss(Story.boss(self))
		if boss == null: play("horn")
		return
	Watch.fill(self); Gear.bell(self)
	if boss == null: play("horn")
func put_boss(b: Boss) -> void:
		met[b.kind] = met.get(b.kind, 0) + 1
		if (Story.hard if Story.now else met[b.kind] > 1 or Rank.on(self, 4)): b.learn()
		boss = b; boss.position = gates[1][0] + Vector2(-110, 0); boss.ball = boss.position; world.add_child(boss); if boss.ball_spr: world.add_child(boss.ball_spr)
		rats.append(boss); play("boss_in")
func gate() -> Array:
	if Story.now: var q := Beats.gate(self); if q: return q
	return gates[one_gate] if one_gate >= 0 and Story.now.is_empty() else Street.open(self).pick_random()
func spawn(kind: String, at: Vector2) -> Actor:
	var k := 1.0 + 0.08 * (wave - 1) + Watch.grit(self); var e := kind in ["core", "elite"]; var base := kind
	if kind in ["tip", "hoard"]: base = "thief"
	if e: base = "shield" if kind == "core" else ["runner", "trooper", "shield"].pick_random()
	var s: Array = {"runner": [38.0, 92.0, 8.0], "trooper": [52.0, 60.0, 8.0], "shield": [88.0, 48.0, 9.0]}.get(base, [])
	if s.is_empty(): var q: Dictionary = RatPack.KINDS.get(base, Recruits.KINDS.get(base, {})); s = [q.hp, q.speed, q.radius]
	var r := Actor.new().setup(base, s[0] * k * (4.0 if e else 1.0), s[1] * randf_range(0.9, 1.1), s[2]); r.art_face = -1.0; r.elite = e; r.size = Team.looks.randf_range(0.9, 1.12); r.shine = Team.looks.randf_range(0.84, 1.16)
	if kind == "core": r.state = "core"
	elif e: Twist.grow(self, r)
	elif kind != base: Twist.dress(self, r, kind)
	if Watch.on(self, "fast"): r.speed *= 1.2
	if Rank.on(self, 5): r.speed *= 1.08
	if Rank.on(self, 3): r.max_hp *= 1.1; r.hp = r.max_hp
	if Watch.on(self, "thick"): r.max_hp *= 1.3; r.hp = r.max_hp
	if Team.on: r.max_hp *= Team.tough(); r.hp = r.max_hp
	if heat != Heat.FREE: r.max_hp *= Heat.TOUGH[heat]; r.hp = r.max_hp
	r.position = at; r.t = randf_range(0.2, 1.0); r.aim = Vector2.LEFT; world.add_child(r); rats.append(r); return r
func call_help(n: int) -> void:
	if rats.size() > CAP - n: return
	var g := gate()
	for i in n: spawn("runner", g[0] + g[1] * randf_range(-1, 1)); total += 1
	say(boss.position + Vector2(0, -104), "They call for help" if boss is Lamps else "He calls for help", Color("ffcf7a"))
func end_wave() -> void:
	for c in cats:
		c.down = false; c.revive = 0; c.hp = minf(c.max_hp, maxf(c.hp, 0) + c.max_hp * (Finds.rest(self) if not Watch.on(self, "medicine") else 0.0 if c.hp > 0 else 0.25))
	for d in drops: collect(d)
	drops.clear(); bullets.clear(); pools.clear()
	for t in traps: t.node.queue_free()
	traps.clear()
	if Story.now:
		if sim: print("mission %s part %d ok  t=%.0fs kills=%d hp=%s" % [Story.now.id, Story.part, run_time, kills, cats.map(func(c): return int(c.hp))])
		if Story.part >= Story.now.get("parts", 1): play("won", -4); finish(true); state = "after" if Station.epilogue() else "won"
		else: open_break()
		return
	cleared += 1; if Watch.gift(self, "xp"): xp_more += 1
	if wave % 5 == 0: Watch.settle(self)
	if not Team.on: Rank.climb(self); if mode == "" and wave > best: best = wave; save()
	if sim: print("wave %d ok  t=%.0fs kills=%d trapkills=%d hp=%s pouch=%s" % [wave, run_time, kills, trap_kills, cats.map(func(c): return int(c.hp)), pouch])
	if mode == "day" and wave == 10 and not sim: full = true; state = "won"; finish(true); state = "over"; play("won", -4)
	elif wave == 5 and mode == "" and not Team.on: won = true; state = "won"; play("won", -4); Watch.keep(self)
	else: open_break()
func open_break() -> void:
	state = "break"; picked = ""; crate = Arsenal.roll(self); roll_cores(); if Story.now: story_crate()
	Finds.choose(self)
	play("win", -6); Art.expect(Bosses.coming(self))
	var most := 2 if Rank.on(self, 10) else 3
	var pool := perks.keys().filter(func(k): return Habits.fits(self, k) and useful(k)); offer = []
	if Story.now: pool.shuffle()
	else: Watch.mix(Watch.dice(run_seed, 500 + wave), pool)
	for k in pool:
		if offer.size() < most and offer.all(func(o): return perks[o][0] != perks[k][0]): offer.append(k)
	for k in pool:
		if offer.size() < most and k not in offer: offer.append(k)
	if Team.on: Breaks.open(self)
	Watch.keep(self)
func useful(k: String) -> bool:      # never offer a card that cannot do anything
	if perks[k][0] == "Pack" and cats.size() < 2: return false
	if perks[k][0] == "Spark" and core == "" and spell == "": return false
	if k == "Loose Current" and (core == "" or spell == ""): return false
	return not (k == "Scar Tissue" and Story.now)
func cost(k: String) -> Dictionary:
	var l: int = up[k] + 1
	var off := (0.7 if Watch.gift(self, "cheap") else 1.0) * Team.more()
	if l == 1: return {"scrap": int(35 * off)}
	return {{"gun": "powder", "vest": "plate", "trap": "leather"}[k]: int((5 * l + (l - 1) * 2) * off), "scrap": int(45 * l * off)}
func can_buy(k: String) -> bool: return cost(k).keys().all(func(m): return pouch[m] >= cost(k)[m])
func buy(k: String) -> void:
	if Team.asks("buy", k): return
	if not can_buy(k): play("click"); return
	var c := cost(k)
	for m in c: pouch[m] -= c[m]
	up[k] += 1; play("reload")
	if k == "vest": for a in cats: a.max_hp += 20; a.hp += 20
	Watch.keep(self)
func story_crate() -> void:      # in the story the crate only holds what you have unlocked
	crate = {}; var d := Save.d
	for q in [["gun", d.guns.filter(func(e): return e != Arsenal.base(me.gun)), me.gun], ["trap", d.traps, trap_kind], ["core", d.els, core], ["spell", d.els if d.spells else [], spell]]:
		var a: Array = q[1].filter(func(e): return e != q[2])
		if a: crate[q[0]] = a.pick_random()
func finish(win: bool) -> void:     # bring home what was found, once per run
	if banked: return
	if Team.on: banked = true; Team.finish(self); return
	banked = true; Book.close(self); pouch.scrap = int(pouch.scrap * Rank.pay(self))
	for m in pouch: pouch[m] = int(pouch[m] * Heat.pay(self))
	if Story.now and win: Story.finish(self); Rooms.supplies(self, win)
	var k := 1.0 if win or Story.now.is_empty() else 0.5; var g := {}
	for m in pouch: g[m] = pouch[m] * k
	Save.gain(g)
	if k < 1: bag = bag.slice(0, (bag.size() + 1) / 2)
	if Story.now.is_empty(): Watch.done(self)
	for it in bag: Save.keep(it)
	if Story.now.is_empty() and cleared > 0:      # the Long Watch teaches too: 10 a wave, 30 a boss
		var got := int(((cleared + xp_more) * 10 + (wave_done() / 5 - (wave_done() - cleared) / 5) * 30) * Rank.pay(self) * Heat.pay(self))
		for i in cats.size(): var h: String = cats[i].kind; if h in Save.d.heroes: Station.xp[h] = int(got * (1.0 if i == 0 else 0.6)); Save.d.xp[h] = Save.d.xp.get(h, 0) + Station.xp[h]
		if cleared >= 5: Stall.roll()
	Rooms.rest(self); save()
func wave_done() -> int: return wave if state in ["won", "break"] else wave - 1
func find(it: Dictionary, p: Vector2) -> void:
	if it.is_empty(): return
	if Team.on: Purse.find(self, it, p); return
	if bag.size() >= maxi(2, Save.d.bag):      # a full backpack lets go of its weakest piece
		var low: Dictionary = bag[0]
		for q in bag: if Station.ahead(low, q): low = q
		if Station.ahead(it, low): bag.erase(low); bag.append(it); hud.feed(Save.name_of(it), Save.RAR[it.rar][0], "gear_%s_%s" % [it.set, it.slot]); it = low
		pouch.scrap += Save.scraps(it).scrap; say(p + Vector2(0, -50), "Backpack full", Color("b9c2bb"), 14); return
	bag.append(it); hud.feed(Save.name_of(it), Save.RAR[it.rar][0], "gear_%s_%s" % [it.set, it.slot]); play("pick")
func roll_cores() -> void:
	var el := ["fire", "frost", "storm", "venom", "gravity", "light"]
	if wave >= 2 and wave != 3: crate.spell = el.filter(func(e): return e != spell and e != core).pick_random()
	if wave >= 4: crate.core = el.filter(func(e): return e != core and e != crate.get("spell")).pick_random()
func take(k: String) -> void:
	if Team.asks("take", k): return
	if k == "gun":
		arm(me, crate.gun, crate.get("mark", {}))
	elif k == "kit": Finds.heal(self, crate.kit)
	elif k == "core": core = crate.core
	elif k == "spell": spell = crate.spell; spell_cd = 0
	else: trap_kind = crate.trap; trap_mark = crate.get("mark", {}); for c in cats: c.traps = max_traps(c)
	crate.erase(k); crate.erase("mark"); play("win" if k == "kit" else "reload", -6); Watch.keep(self)
func arm(c: Actor, gun: String, mark := {}) -> void:
	var q := Arsenal.fit(c.kind, gun); c.gun_mark = mark if q == gun else {}; gun = q; c.gun = gun; c.mag = Save.mag(c); c.ammo = c.mag; c.reload = 0
	var n: String = Arsenal.GUNS[gun].get("art", ""); if n: Wear.hold(c, n)
func lose() -> void:
	Watch.fall(self); state = "over"; if Story.now.is_empty() and mode == "" and not Team.on: best = maxi(best, wave - 1)
	if sim and Story.now: print("LOST mission %s after %.0fs, kills %d, share %.2f, hurt=%.2f downs=%d" % [Story.now.id, run_time, kills, Story.share(self), ache, falls])
	finish(false); play("lost", -4)
	if sim: print("LOST in wave %d after %.0fs, kills %d, boss hp %s" % [wave, run_time, kills, int(boss.hp) if boss else "-"]); get_tree().quit()
# ---------------------------------------------------------------- helpers
func dist(a: Vector2, b: Vector2) -> float: return Vector2(a.x - b.x, (a.y - b.y) / TILT).length()
func solid(p: Vector2, r: float) -> bool:
	if p.x < r or p.x > MAP.x - r or p.y > MAP.y - r or p.y < r: return true
	for q in rects: if q.grow(r).has_point(p): return true
	return false
func in_wall(p: Vector2) -> bool:
	for q in rects: if q.has_point(p): return true
	return false
func collide(a: Actor, cat: bool) -> bool:
	var hit := false; var p := a.position; var r := a.radius
	if r <= SMALL and p.x >= 0 and p.y >= 0 and p.x <= MAP.x and p.y <= MAP.y and air(mini(int(p.x / CELL), GW - 1) + mini(int(p.y / CELL), GH - 1) * GW) & 4:
		if cat: a.position = p.clamp(Vector2(14, 20), MAP - Vector2(14, 12))
		return false
	for q in rects:
		if not q.grow(r).has_point(p): continue
		var n := Vector2(clampf(p.x, q.position.x, q.end.x), clampf(p.y, q.position.y, q.end.y)); var d := p - n
		if d == Vector2.ZERO:
			var l := p.x - q.position.x; var rr := q.end.x - p.x; var u := p.y - q.position.y; var b := q.end.y - p.y; var m := minf(minf(l, rr), minf(u, b))
			p = Vector2(q.position.x - r, p.y) if m == l else Vector2(q.end.x + r, p.y) if m == rr else Vector2(p.x, q.position.y - r) if m == u else Vector2(p.x, q.end.y + r); hit = true
		elif d.length() < r: p = n + d.normalized() * r; hit = true
	if cat: p = p.clamp(Vector2(14, 20), MAP - Vector2(14, 12))
	a.position = p; return hit
func fill(out: PackedInt32Array, from: Array) -> PackedInt32Array:
	out.resize(GW * GH); out.fill(9999); var q := PackedInt32Array()
	for a in from:
		var i := clampi(int(a.x / CELL), 0, GW - 1) + clampi(int(a.y / CELL), 0, GH - 1) * GW; out[i] = 0; q.append(i)
	var h := 0
	while h < q.size():
		var i := q[h]; h += 1; var d: int = out[i] + 1; var x := i % GW
		if x > 0 and out[i - 1] > d and not blocked[i - 1]: out[i - 1] = d; q.append(i - 1)
		if x < GW - 1 and out[i + 1] > d and not blocked[i + 1]: out[i + 1] = d; q.append(i + 1)
		if i >= GW and out[i - GW] > d and not blocked[i - GW]: out[i - GW] = d; q.append(i - GW)
		if i < GW * (GH - 1) and out[i + GW] > d and not blocked[i + GW]: out[i + GW] = d; q.append(i + GW)
	return out
func clear_shot(a: Vector2, b: Vector2) -> bool:
	var n := int(a.distance_to(b) / 14.0) + 1
	if n < 2: return true
	var way := Rect2(a, Vector2.ZERO).expand(b).grow(1); var near: Array[Rect2] = []      # most ways have no wall beside them
	for q in rects: if q.intersects(way): near.append(q)
	if near.is_empty(): return true
	for i in range(1, n):
		var p := a.lerp(b, float(i) / n)
		for q in near: if q.has_point(p): return false
	return true
func steer(a: Actor, to: Vector2, f: PackedInt32Array = field) -> Vector2:
	var p := a.position; var direct := (to - p).normalized()
	if p.x < 0 or p.y < 0 or p.x > MAP.x or p.y > MAP.y: return (MAP / 2 - p).normalized() if absf(p.x - 800) > 500 or absf(p.y - 500) > 400 else direct
	if f.size() == 0 or p.distance_to(to) < 60 and clear_shot(p, to): return direct
	var cx := clampi(int(p.x / CELL), 0, GW - 1); var cy := clampi(int(p.y / CELL), 0, GH - 1); var k := cx + cy * GW; var here := f[k]; var free := air(k) & 2 != 0; var around := beside[k]
	for strict in [true, false]:      # the best next cell that can be walked to in a straight line, else the best one at all
		var low := 1e9; var go := Vector2.ZERO
		for i in around:
			var far := f[i]
			if far >= here or far - 0.4001 > low: continue      # the second: cannot get better than what is there
			var mid := Vector2(i % GW + 0.5, i / GW + 0.5) * CELL; var way := (mid - p).normalized(); var v: float = far - way.dot(direct) * 0.4
			if v < low and (free or not strict or clear_shot(p, mid)): low = v; go = way
		if go != Vector2.ZERO: return go
	return direct
func near_cat(p: Vector2) -> Actor:
	var b: Actor = null; var bd := 1e9
	for d in decoys: if dist(d.position, p) < 260: return d
	for c in cats:
		if c.down: continue
		var d := dist(c.position, p); if d < bd: bd = d; b = c
	return b
func near_rat(p: Vector2, r: float) -> Actor:
	var b: Actor = null; var bd := r
	for a in rats:
		var d := dist(a.position, p) - (25.0 if a is Boss else 0.0)
		if d < bd and not Bosses.shut(a) and not Beats.asleep(a) and a.position.x > 4 and a.position.x < MAP.x - 4: bd = d; b = a
	return b
func rats_in(p: Vector2, r: float) -> int:
	var n := 0
	for a in rats: var q := a.position; if Vector2(q.x - p.x, (q.y - p.y) / TILT).length() < r: n += 1      # dist(), written out
	return n
func shake(v: float) -> void: if Feel.shaking: trauma = maxf(trauma, v)
func say(p: Vector2, t: String, c := Color.WHITE, z := 15) -> void:
	if Team.on: p.x += Team.looks.randf_range(-5, 5); words.append({"p": p, "t": 0.0, "s": t, "c": c, "z": z}); return
	if words.size() < 40: words.append({"p": p + Vector2(randf_range(-5, 5), 0), "t": 0.0, "s": t, "c": c, "z": z})
## damage numbers: quick hits on one target add up, new numbers stack upwards, small ones stay hidden until they add up to 20
func tally(id: String, p: Vector2, dmg: float, c := Color.WHITE) -> void:
	for w in words: if w.get("id", "") == id and w.t < 0.15: w.n += dmg; size_up(w); if w.c == Color.WHITE: w.c = c; return
	var many := words.filter(func(w): return w.has("n") and w.n >= 20)
	if many.size() >= 12: words.erase(many[0])
	for i in 4: if many.any(func(w): return absf(w.p.y - p.y) < 14 and absf(w.p.x - p.x) < 26): p.y -= 14
	var w := {"id": id, "n": dmg, "p": p, "t": 0.0, "s": "", "c": c, "z": 13}; size_up(w); words.append(w)
func size_up(w: Dictionary) -> void: w.s = str(int(w.n)) if w.n >= 20 else ""; w.z = 20 if w.n >= 1000 else 17 if w.n >= 200 else 13
func puff(p: Vector2, n: int, tex := "smoke", v := 60.0, k := 1.0) -> void:
	if Team.on: Team.puff(self, p, n, tex, v, k); return
	for i in n:
		if parts.size() < 140: parts.append({"p": p, "v": Vector2.from_angle(randf() * TAU) * randf_range(0.2, 1) * v, "t": 0.0, "l": randf_range(0.25, 0.55), "n": tex, "k": randf_range(0.5, 1.1) * k})
func power(c: Actor) -> float: return (1.4 if "Glass Jaw" in owned else 1.0) * (1 + 0.2 * up.gun) * Finds.gun_k(self, c) * (1 + mist) * (1 + c.st.get("dmg", 0.0)) * (1 + Gear.ribbon(c)) * Watch.power(self) * (1.15 if Gear.pal(self, c) else 1.0) * Skill.power(self, c) * Gear.oath(self, c) * Sets.power(c)
# ---------------------------------------------------------------- damage
func hurt_rat(r: Actor, dmg: float, src: Actor, dir := Vector2.ZERO, knock := 0.0, trap := false) -> void:
	if r.dead or Recruits.safe(self, r, trap): return
	if r.bad_step: dmg *= Habits.at(self, "Bad Step") if "Bad Step" in owned else 1.3
	if r.traits: dmg = Twist.on_hurt(self, r, dmg, trap)
	dmg = r.on_hurt(self, dmg, trap) if r is Boss else RatPack.on_hurt(self, r, dmg, src, dir, trap)
	dmg = Elements.on_hurt(self, r, dmg, src)
	dmg = Perks.damage(self, r, dmg, src, trap)
	dmg = Skill.damage(self, r, dmg, src, trap) * Twist.lit(self, r) * Signature.dream(r) * Arms.glow(r)
	if dmg <= 0: return
	if not r.was_hit and "Weak Knees" in owned: r.slow = Habits.at(self, "Weak Knees")
	if r is Boss: for c in cats: charge(c, minf(dmg, maxf(0, r.hp)) / r.max_hp * (1.2 if c == src else 0.5))
	r.was_hit = true; r.hp -= dmg; r.flash = 0.07; Feel.hit(self, r, dmg, src, dir)
	if not (r is Boss): r.push += dir * knock * (0.4 if r.elite or r.kind in ["shield", "brute"] else 1.0)
	if not (r is Colossus and r.left() > 0): tally(str(r.get_instance_id()), r.position + Vector2(0, -38 if not r is Boss else -92), dmg, Color("ffe07a") if trap else Feel.HOT if Feel.hot else Color.WHITE)      # plates count their own hits
	if r.hp <= 0: kill(r, src, trap)
## the special ability fills by beaten rats, damage to bosses, broken weak points and helping a friend up
func charge(c: Actor, n: float) -> void: c.ult = minf(1.0, c.ult + n * (1 + c.st.get("ult", 0.0)))
func opened(n := 0.15) -> void: for c in cats: if not c.down: charge(c, n)      # a boss lost something
func kill(r: Actor, src: Actor, trap: bool) -> void:
	r.dead = true; rats.erase(r); kills += 1; Book.count(self, r); play("squeak", -4); Feel.kill(self, r, src)
	if trap: trap_kills += 1
	Skill.on_kill(self, src, trap); Quirk.on_kill(self, src, r, trap)
	if Story.now: Beats.fell(self, r)
	if "Red Mist" in owned and src and dist(src.position, r.position) < 95: mist += Habits.at(self, "Red Mist")
	var few := Watch.share(self)      # many more rats in the long waves, but not many more finds
	for c in cats: charge(c, (0.028 if c == src else 0.012) * few)
	if src and is_instance_valid(src) and src in cats:
		if src.kind == "rook" and not Quirk.live("rook") and dist(src.position, r.position) < 95 and randf() < 0.3: drop("scrap", r.position)
		if "plague" in src.st.get("two", []) and not src.down: src.hp = minf(src.max_hp, src.hp + 1)
		if "plague" in src.st.get("four", []): for a in rats: if dist(a.position, r.position) < 70: Elements.apply(self, a, "venom", src, 0.5)
	var fine := 1 if Watch.gift(self, "armour") else 0
	if r is Boss: for i in 2 if Watch.stayed(self) else 1: find(Save.loot(wave, 2 + fine), r.position)
	elif r.elite and not Twist.special(r) and randf() < (0.5 if Gear.any(self, "bell") else 0.35) + 0.15 * fine: find(Save.loot(wave, fine), r.position)
	puff(r.position + Vector2(0, -8), 4)
	var tw := create_tween(); tw.tween_property(r, "rotation", 1.5 * signf(r.push.x + 0.01), 0.18); tw.parallel().tween_property(r, "position", r.position + r.push * 0.2, 0.18); tw.tween_property(r, "modulate:a", 0.0, 0.5); tw.tween_callback(r.queue_free)
	if src and is_instance_valid(src) and src in cats: Gear.flare(self, src, r)
	Sets.on_kill(self, r, src)
	Perks.on_kill(self, r, src); RatPack.on_death(self, r, src); Twist.on_kill(self, r, src); Elements.on_death(self, r, src)
	if few == 1 or r.elite or randf() < few: drop("scrap", r.position, 3 if r.elite else 1)
	if randf() < (1.0 if r.elite else 0.42 * few): drop({"runner": "leather", "trooper": "powder", "shield": "plate"}.get(r.kind, RatPack.KINDS.get(r.kind, Recruits.KINDS.get(r.kind, {})).get("drop", "plate")), r.position, 3 if r.elite else 1)
	if randf() < 0.025 * few: drop("medkit", r.position)
	if r.state == "core" and core == "": drop("fire", r.position)
	if r is Boss:
		boss.on_die(self); if boss.ball_spr: boss.ball_spr.queue_free()
		boss = null; shake(14); play("boom"); freeze = 0.12
		for i in 14: drop(["scrap", "powder", "plate", "leather"][i % 4], r.position, 2)
		for q in rats.duplicate(): if not q is Boss: kill(q, null, false)
		queue.clear()
func hurt_cat(c: Actor, dmg: float, dir := Vector2.ZERO) -> void:
	if c.down or c.dead: return
	if c in decoys:
		c.hp -= dmg; c.flash = 0.08
		return
	if c.safe > 0 or hold_t > 0: return
	if c.thick: c.thick = false; say(c.position + Vector2(0, -58), "Thick Fur", Color("c98b55")); return
	dmg = Perks.taken(self, c, dmg) * (1.25 if "Glass Jaw" in owned else 1.0) * (1.3 if Watch.on(self, "glass") else 1.0) * (0.75 if Watch.weekly(self, "one") else 1.0) * (1.15 if Rank.on(self, 8) else 1.0)
	if Skill.on(c, "root") and Skill.still(c): dmg *= 0.75
	dmg *= Orders.risk(self, c) * float(Story.now.get("soft", 1.0)) * Team.harsh() * Heat.HITS[heat]
	dmg *= pow(0.94, up.vest) * (1.0 + 0.04 * wave) * (1 - Save.soak(c.st.get("armour", 0)))
	Sets.hurt(c)
	if c.shield > 0:
		var cut := minf(c.shield, dmg); c.shield -= cut; dmg -= cut
		if c.shield <= 0 and cut > 0: Quirk.broke(self, c)
		if c.shield <= 0 and "bulwark" in c.st.get("four", []): boom(c.position, 105, 90 * power(c), c)
	Feel.ouch(self, c, dmg, dir); c.hp -= dmg; ache += dmg / c.max_hp; c.flash = 0.1; if not c.st.get("nopush", 0.0): c.push += dir * 90
	c.safe = 0.12
	if c == me: shake(4)
	play("hurt")
	if c.hp <= 0 and not Gear.saved(self, c) and not Skill.saved(self, c):
		falls += 1; c.hp = 0; c.down = true; c.revive = 0; c.vel = Vector2.ZERO; say(c.position + Vector2(0, -50), "Down!", Color("ff9c86"), 18); Feel.fell(self, c)
		if cats.all(func(a): return a.down): lose()
func boom(p: Vector2, r: float, dmg: float, src: Actor, trap := false, burning := false) -> void:
	shake(5 if r > 50 else 3); play("boom", -2); Feel.boom(self, p, r)
	parts.append({"p": p + Vector2(0, -6), "v": Vector2.ZERO, "t": 0.0, "l": 0.2, "n": "burst", "k": r / 30.0}); parts.append({"p": p, "v": Vector2.ZERO, "t": 0.0, "l": 0.3, "n": "glow_fire", "k": r / 18.0}); puff(p, 6, "smoke", 90, 1.3); Street.on_boom(self, p, r, src)
	for a in rats.duplicate():
		var d: float = dist(a.position, p) - a.radius
		if d < r:
			hurt_rat(a, dmg * (1.0 if d < r * 0.5 else 0.65), src, (a.position - p).normalized(), 260, trap)
			if trap and "Bad Step" in owned: a.bad_step = true
			if burning: a.burn = 3.0; a.burn_by = src
	if boss: boss.on_boom(self, p, r, dmg)
	if burning: pools.append({"p": p, "r": r * 0.8, "t": 5.0 if not trap else 3.5, "src": src})
func ball_hits(b: Boss, p: Vector2, r: float, dmg: float) -> void:
	for c in cats + decoys:
		if not c.down and c not in b.hit and dist(c.position, p) < r + c.radius: b.hit[c] = 1; hurt_cat(c, dmg, (c.position - p).normalized() * 3)
	for a in rats.duplicate():
		if a != b and a not in b.hit and dist(a.position, p) < r + a.radius: b.hit[a] = 1; hurt_rat(a, dmg * 2, null, (a.position - p).normalized(), 300)
func slam(p: Vector2, r: float, dmg: float, b: Boss) -> void:
	shake(9); play("boom"); puff(p, 10, "smoke", 130, 1.2); b.hit = {}; ball_hits(b, p, r, dmg)
# ---------------------------------------------------------------- traps
## where a thrown trap comes down: in front of a wall, never inside it
func landing(c: Actor, to: Vector2) -> Vector2:
	to = c.position + (to - c.position).limit_length(170)
	for i in 12: var p := to.lerp(c.position, i / 12.0); if not in_wall(p): return p
	return c.position
func set_trap(c: Actor, to: Vector2, thrown: bool, free := false) -> bool:
	if Team.asks("throw" if thrown else "trap", to): return false
	if c.down or (c.traps < 1 and not free): play("click"); return false
	if c.trap_kind == "turret" and not thrown and not free and not in_wall(to + c.aim * Vector2(34, 24)): to += c.aim * Vector2(34, 24)      # in front of you, not on top of you
	if thrown: to = landing(c, to)
	elif in_wall(to): to = c.position
	var mine := traps.filter(func(t): return t.by == c)
	if mine.size() >= 8: mine[0].node.queue_free(); traps.erase(mine[0]); if not free: c.traps = mini(max_traps(c), c.traps + 1)
	if not free: c.traps -= 1; if c == me: did.trap = true
	if c.trap_kind != "snap" and not free: Arsenal.place(self, c, to, thrown); play("set"); return true
	var s := Sprite2D.new(); var a := AtlasTexture.new(); var m: Array = Art.uim["trap_snap"]; a.atlas = Art.sheet(m); a.region = Rect2(m[0], m[1], m[2], m[3]); s.texture = a; s.scale = Vector2.ONE * (0.15 if not free else 0.11); s.offset = Vector2(0, -52); s.position = to; world.add_child(s)
	traps.append({"node": s, "p": to, "by": c, "arm": 1.0 if thrown else 0.0, "k": (1.0 if thrown else 1.5) * (0.6 if free else 1.0) * Finds.trap_k(self, c), "st": "armed", "t": 0.0, "v": null, "fire": c.core == "fire" and Gear.has(c, "twin"), "el": c.core if Gear.has(c, "twin") and c.core != "fire" else "", "from": c.position, "fly": 0.28 if thrown else 0.0, "free": free})
	play("set"); return true
func spring(t: Dictionary, r: Actor) -> void:
	t.st = "shut"; t.t = 0.85; t.v = r; t.node.modulate = Color(1.3, 1.0, 0.9); play("snap")
	if r:
		var k := trap_power(t)
		if r is Boss:
			boss.trap_hits.append(run_time); boss.trap_hits = boss.trap_hits.filter(func(q): return run_time - q < 6.0); hurt_rat(r, 45 * k, t.by, Vector2.ZERO, 0, true)
			if boss and boss.trap_hits.size() >= 3 and boss.state in ["walk", "wind_slam", "wind_charge"]: boss.trap_hits.clear(); boss.stun = 2.2; boss.rest(0.6); say(boss.position + Vector2(0, -104), "Pinned", Color("7ff5e6"))
		else: r.stun = 0.95 if not r.elite else 0.5; r.vel = Vector2.ZERO; hurt_rat(r, 30 * k, t.by, Vector2.ZERO, 0, true)
func trap_power(t: Dictionary) -> float: return t.k * Gear.springs(t) * (1 + 0.25 * up.trap) * (1 + (Habits.at(self, "Minefield") * traps.size() if "Minefield" in owned else 0.0)) * (1.8 if "All In" in owned else 1.0)
func tick_traps(dt: float) -> void:
	for t in traps.duplicate():
		if t.fly > 0:
			t.fly -= dt; var q: float = 1 - maxf(t.fly, 0) / 0.28; t.node.position = t.from.lerp(t.p, q); t.node.offset.y = -52 - sin(q * PI) * 220; t.node.rotation = (1 - q) * 5
			continue
		t.node.offset.y = -52; t.arm = maxf(0, t.arm - dt)
		if t.st == "armed":
			if t.arm > 0: continue
			for r in rats:
				if dist(r.position, t.p) < 15 + r.radius * 0.6 and not Recruits.flies(r): spring(t, r); break
		else:
			t.t -= dt; t.node.modulate = Color(2, 1.1, 0.8) if int(t.t * 14) % 2 else Color.WHITE
			if t.t <= 0:
				var k0 := trap_kills; traps.erase(t); t.node.queue_free()
				if t.el: for a in rats.duplicate(): if dist(a.position, t.p) < 62: Elements.apply(self, a, t.el, t.by, 1.0)
				boom(t.p, 56, 95 * trap_power(t), t.by, true, t.fire)
				if trap_kills > k0 and "Spare Springs" in owned and is_instance_valid(t.by): t.by.traps = mini(max_traps(t.by), t.by.traps + 1); t.by.trap_t += Habits.at(self, "Spare Springs")
				Quirk.chain(self, t)
				if "Domino" in owned and randf() < Habits.at(self, "Domino"):
					for o in traps: if o.st == "armed" and dist(o.p, t.p) < 120: spring(o, null); break
# ---------------------------------------------------------------- drops
func drop(k: String, p: Vector2, n := 1) -> void:
	for i in n:
		var s: Sprite2D
		if k == "scrap": s = Art.sprite("scrap")
		else:
			s = Sprite2D.new(); var a := AtlasTexture.new(); var m: Array = Art.uim[{"medkit": "gadget_medkit", "fire": "el_fire"}.get(k, "mat_" + k)]; a.atlas = Art.sheet(m); a.region = Rect2(m[0], m[1], m[2], m[3]); s.texture = a; s.scale = Vector2.ONE * (0.1 if k != "fire" else 0.17); s.offset.y = -40
		s.position = p; world.add_child(s); drops.append({"node": s, "k": k, "v": Vector2.from_angle(randf() * TAU) * randf_range(30, 95), "t": 0.0, "n": 1})
## what has come to rest beside a piece of the same kind becomes one bigger piece
func merge(d: Dictionary) -> void:
	for o in drops:
		if is_same(o, d) or o.k != d.k or o.t < LIES or dist(o.node.position, d.node.position) > 46: continue
		o.n += d.n; o.t = d.t; o.node.scale *= minf(1.45, 1 + 0.12 * (o.n - 1)) / minf(1.45, 1 + 0.12 * (o.n - d.n - 1)); drops.erase(d); d.node.queue_free(); return
func collect(d: Dictionary) -> void:
	d.node.queue_free(); var many: int = d.get("n", 1)
	if d.k == "medkit": for c in cats: if not c.down: c.hp = minf(c.max_hp, c.hp + Sets.kit(self) * many)
	if d.k == "medkit": hud.feed("Field kit", "+%d health" % (Sets.kit(self) * many), "gadget_medkit")
	elif d.k == "fire":
		for c in cats: if c.core == "": c.core = "fire"
		core = "fire"; play("win"); hud.banner("Fire core", "Your guns set rats on fire. Shoot your own traps to charge them.")
	else:
		var n := (6 if Watch.gift(self, "scrap") else 4) if d.k == "scrap" else 2 if Watch.gift(self, "mats") else 1; if d.k == "scrap": n *= Twist.scrap()
		n *= many
		if Gear.any(self, "gold"): for i in many: if d.k == "scrap" or randf() < 0.25: n += 1
		pouch[d.k] += n; hud.gain(d.k, n)
	play("pick", -8, 0.05)
func tick_drops(dt: float) -> void:
	for d in drops.duplicate():
		d.t += dt; d.v *= exp(-6 * dt); var s: Sprite2D = d.node; var c: Actor = null; var bd := 999.0
		for a in cats: if not a.down and dist(a.position, s.position) < minf(bd, Gear.pull(a)): bd = dist(a.position, s.position); c = a
		if c and d.t > 0.35: s.position += (c.position - s.position).normalized() * (170 + d.t * 60) * dt
		else: s.position += d.v * dt
		if d.k == "fire": s.scale = Vector2.ONE * (0.17 + sin(d.t * 5) * 0.012)
		if bd < 14 and d.t > 0.3: drops.erase(d); collect(d); for i in d.n: Sets.found(self, c); Perks.picked(self, c, d.k)
		elif c == null and d.k != "fire" and d.t >= LIES and d.t - dt < LIES: merge(d)
# ---------------------------------------------------------------- cats
func reach(c: Actor) -> float: return Arsenal.GUNS[c.gun].reach * (1 + Finds.ex(c, "reach"))
func muzzle(c: Actor) -> Vector2: return c.position + Vector2(5 * signf(c.aim.x + 0.001), -17) + c.aim * 18
func aim_at(c: Actor, p: Vector2) -> Vector2: return (p - (c.position + Vector2(0, -17))).normalized()
func lock(c: Actor) -> Vector2:          # where auto aim points, or zero
	if boss and dist(boss.position, c.position) < reach(c) and (boss.state == "stuck" or randf() < 0.0): return boss.aim_point(self)
	var first := Orders.prey(self, c) if c.bot else Vector2.ZERO; if first != Vector2.ZERO: return first
	first = Twist.prey(self, c); if first != Vector2.ZERO: return first
	var keg := Street.mark(self, c); if keg != Vector2.ZERO: return keg
	var r: Actor = null; var seen: Array = []; var far := reach(c) + 20
	for a in rats:
		var d := dist(a.position, c.position)
		if d < far and a.position.x > 4 and a.position.x < MAP.x - 4 and a.position.y > 4 and not Recruits.skip(c, a) and not Bosses.shut(a) and not Beats.asleep(a): seen.append([d + Signature.later(c, a), a])
	seen.sort_custom(func(a, b): return a[0] < b[0])
	for i in mini(5, seen.size()):
		if clear_shot(c.position, seen[i][1].position): r = seen[i][1]; break
	return r.position + Vector2(0, -12 - Recruits.high(r)) if r and not r is Boss else (r as Boss).aim_for(self, c) if r else Vector2.ZERO
func fire(c: Actor) -> void:
	if c.down or c.cool > 0 or c.reload > 0: return
	if c.ammo <= 0: start_reload(c); return
	var was := c.cool; var last := c.ammo == 1 and Signature.last(self, c); if c.over <= 0: c.ammo -= 1
	var k := power(c) * Perks.power(self, c) * (Habits.at(self, "Empty Chamber") if last and "Empty Chamber" in owned else 1.0); var haste := Skill.pace(self, c) * (1.5 if c.over > 0 else 1.0) * Habits.at(self, "Cornered") if "Cornered" in owned and rats_in(c.position, 90) >= 5 else Skill.pace(self, c) * (1.5 if c.over > 0 else 1.0); if "Hair Trigger" in owned: haste *= 1.3
	k *= Quirk.shot(self, c)
	var m := muzzle(c); Sets.aimed(self, c, m, last and c.over <= 0)
	parts.append({"p": m + c.aim * 15, "v": Vector2.ZERO, "t": 0.0, "l": 0.06, "n": "muzzle", "k": 1.0}); c.kick = 5
	if Arsenal.fire(self, c, m, k, haste): pass
	elif Arsenal.base(c.gun) == "shotgun":
		c.cool = 0.62 / haste; play("shotgun", -1); c.push -= c.aim * 26
		for i in 8: bullets.append({"p": m, "v": c.aim.rotated((i - 3.5) * 0.068 + randf_range(-0.03, 0.03)) * randf_range(560, 640), "l": 165.0 * (1 + Finds.ex(c, "reach")), "thru": Finds.ex(c, "thru"), "d": Arsenal.PELLET * k, "by": c, "k": "pellet", "o": c.position})
		if c.core == "fire": for i in 2: pools.append({"p": c.position + c.aim * (60 + i * 50), "r": 24.0, "t": 1.6, "src": c})
	else:
		var crit := Arsenal.crit(c); c.cool = 1.05 / haste; play("launch"); c.push -= c.aim * 40; var tg: Vector2 = Team.mark(self, c, m) if Team.on else lock(c) if c.bot or hud.auto else hud.world_mouse(); var far := clampf(tg.distance_to(m), 60, 340) if tg != Vector2.ZERO else 260.0
		bullets.append({"p": m, "v": c.aim * 400, "l": far, "d": 105.0 * k * crit, "by": c, "k": "rocket", "o": c.position, "crit": crit})
	if Team.on and was > -Team.TICK and c.gun != "night_shift": c.cool += was      # the rest of a tick is not lost
	Signature.fired(self, c, m, last, was); Sets.shot(self, c)
	if c == me: shake(2.0 if Arsenal.base(c.gun) == "shotgun" else 3.0)
	if c.ammo <= 0: start_reload(c)
func start_reload(c: Actor) -> void:
	if Team.asks("reload"): return
	if c.reload <= 0 and c.ammo < c.mag: c.reload = Arsenal.GUNS[c.gun].reload * (1 - minf(0.5, c.st.get("reload", 0.0))) * (1 - Finds.ex(c, "reload")) * (1.4 if "Hair Trigger" in owned else 1.0) / Skill.buzz(c); if c == me: play("reload")
func dash(c: Actor, d: Vector2) -> void:
	if Team.asks("dash", d): return
	if c.down or c.dash_cd > 0: return
	if c == me: did.dash = true
	if Skill.on(c, "slide"): c.ammo = c.mag; c.reload = 0
	if d == Vector2.ZERO: d = -c.aim if c.bot else c.aim
	c.dash_dir = d.normalized(); c.dash_t = 0.17; Quirk.dashed(c); c.dash_cd = 1.7 * (1.5 if "Heavy Paws" in owned else 1.0) * (1.5 if Watch.on(self, "thin") else 1.0) * (0.7 if "runner" in c.st.get("two", []) else 1.0) * (0.8 if Gear.has(c, "clock") else 1.0); c.safe = maxf(c.safe, 0.2 + (Habits.at(self, "Landing Feet") if "Landing Feet" in owned else 0.0)); c.dash_hit = {}; play("dash"); puff(c.position, 4, "smoke", 40); Gear.swap(self, c)
	if "runner" in c.st.get("four", []):
		var b := Actor.new().setup(c.kind, 70, 0, 9); b.position = c.position; b.t = 2.5; b.modulate = Color(0.6, 1, 0.95, 0.55); b.look = c.look; b.skin = c.skin; world.add_child(b); decoys.append(b)
	if "Exit Plan" in owned: set_trap(c, c.position, false, true)
func ultimate(c: Actor) -> void:
	if Team.asks("ult"): return
	if c.down or c.ult < 1.0: return
	c.ult = 0; Gear.share(self, c); play("horn"); shake(5); if c == me: did.ult = true
	if c.kind == "rook":
		hold_t = 6.0 if Skill.on(c, "line") else 4.0; if Skill.on(c, "rally"): for a in cats: if not a.down: a.hp = minf(a.max_hp, a.hp + a.max_hp * 0.25)
		say(c.position + Vector2(0, -60), "Hold the Line", Color("ffcf7a"), 20)
	elif c.kind != "boulder":
		say(c.position + Vector2(0, -60), Save.HEROES[c.kind].ult, Color("ffcf7a"), 20)
		match c.kind:
			"ash": for a in cats: if a == c or (Skill.on(c, "both") and not a.down): a.over = 8.0 if Skill.on(c, "long") else 5.0; a.reload = 0; a.ammo = a.mag
			"vesper": still_t = 8.0 if Skill.on(c, "silence") else 5.0
			"sonjimon": nap(c)
			"sable":
				Skill.wind(self, c)
				for a in cats: a.down = false; a.revive = 0; a.hp = minf(a.max_hp, maxf(a.hp, 0) + a.max_hp * 0.6); a.safe = 1.0; puff(a.position, 6)
			"flint":
				for i in 8: var q := c.position + Vector2.from_angle(TAU * i / 8) * Vector2(74, 52); if not in_wall(q): set_trap(c, q, true, true); if Skill.on(c, "storm"): traps[-1].k *= 1.6
	else:
		var bm: Array = Art.man.barrier.duplicate(); bm[4] = 42; bm[5] = 38; Art.man["bunker_1"] = bm
		var b := Actor.new().setup("bunker", 2 * Quirk.bunker() if Skill.on(c, "deep") else Quirk.bunker(), 0, 20); if Skill.on(c, "blast"): b.loaded = c
		b.t = 7.0 if Quirk.mode else 9.0; b.position = c.position + c.aim * Vector2(60, 40); world.add_child(b); decoys.append(b); say(c.position + Vector2(0, -60), "Bunker", Color("ffcf7a"), 20)
## Take It Easy: everything around her falls asleep, bosses only nod off for a moment
func nap(c: Actor) -> void:
	naps.append({"p": c.position, "t": 0.0})
	for r in rats:
		if r.dead or dist(r.position, c.position) > 210: continue
		if r is Boss: r.stun = maxf(r.stun, 1.2); say(r.position + Vector2(0, -104), "Yawns", Color("cdf3ff"), 17)
		else: r.nap = (2.4 if r.elite else 4.0) * (1.5 if Skill.on(c, "sleep") else 1.0); r.stun = maxf(r.stun, r.nap); r.t = maxf(r.t, r.nap + 0.5); r.vel = Vector2.ZERO
func calm(r: Actor) -> float:      # rats near Sonjimon walk slower
	for c in cats: if c.kind == "sonjimon" and not c.down and dist(c.position, r.position) < (240 if Skill.on(c, "wide") else 150): return 0.6 if Skill.on(c, "lazy") else 0.75
	return 1.0
func cast(c: Actor) -> void:
	if Team.asks("spell"): return
	if c.spell == "" or (c.spell_t if Team.on else spell_cd) > 0 or c.down: return
	if c == me: did.spell = true
	spell_cd = 8.0 * (0.8 if "storm" in c.st.get("two", []) else 1.0); c.spell_t = spell_cd; if "storm" in c.st.get("four", []): c.ammo = c.mag; c.reload = 0; c.dash_cd = 0
	play("horn", -6); Elements.cast(self, c, c.spell); if Gear.has(c, "echo"): Gear.echoes.append({"by": c, "el": c.spell, "t": 1.0})
func tick_cat(c: Actor, dt: float) -> void:
	c.spell_t -= dt; c.cool -= dt; c.dash_cd -= dt; c.safe -= dt; c.t += dt; c.over -= dt
	Skill.tick(self, c, dt); Quirk.tick(self, c, dt); Sets.tick(c, dt)
	if c.kind == "boulder" and c.vel.length() < 14 and not c.down and not Quirk.tired(c): c.shield = maxf(c.shield, minf(65.0 if Skill.on(c, "thick") else 40.0, c.shield + dt * (Quirk.BUILD if Quirk.mode else 9.0)))
	if c.kind == "sable" and not c.down: Skill.heal(self, c, dt)
	if c.reload > 0:
		c.reload -= dt
		if c.reload <= 0: c.ammo = c.mag
	if c.traps < max_traps(c):
		c.trap_t += dt * (2.0 if c.kind == "flint" else 1.0) * (1.35 if "trapper" in c.st.get("two", []) else 1.0) * (1.25 if Gear.has(c, "clock") else 1.0) * Rooms.pace()
		if c.trap_t > 8: c.trap_t = 0; c.traps += 1
	if c.down:
		c.vel = Vector2.ZERO; var near := cats.any(func(a): return not a.down and dist(a.position, c.position) < 36)
		c.revive = clampf(c.revive + dt * (0.9 if Gear.hand(self, c) or Sets.hand(self, c) or (near and cats.any(func(a): return not a.down and Skill.on(a, "hands"))) else 0.45 if near else -0.2) * (Rooms.nurse() if near else 1.0), 0, 1)
		if c.revive >= 1: for a in cats: if not a.down and dist(a.position, c.position) < 36: charge(a, 0.25)
		if c.revive >= 1: Rooms.helped = true; c.down = false; c.hp = c.max_hp * 0.5; c.safe = 1.5; Sets.up(self, c); play("win", -6); say(c.position + Vector2(0, -56), "Back up", Color("a8ec84"), 17)
		c.animate(dt); return
	if "Warm Blood" in owned: c.hp = minf(c.max_hp, c.hp + dt * Habits.at(self, "Warm Blood"))
	var want := Vector2.ZERO
	if c.bot: want = think(c)
	elif Team.on: want = Team.hand(self, c)
	else:
		want = hud.move_vec(); var l := lock(c)
		if not hud.auto: c.aim = hud.aim_vec()
		elif l != Vector2.ZERO: c.aim = aim_at(c, l)
		elif want != Vector2.ZERO: c.aim = want.normalized()
		if hud.firing(): did.fire = did.get("fire", 0.0) + dt; fire(c)
		if want.length() > 0.3: did.move = did.get("move", 0.0) + dt
		if c.ammo < c.mag and c.cool < -1.6 and c.reload <= 0: start_reload(c)
	if c.dash_t > 0:
		c.dash_t -= dt; c.vel = c.dash_dir * 620 * (1 + c.st.get("dash", 0.0))
		if "trapper" in c.st.get("four", []): Gear.trip(self, c)
		if "Pounce" in owned: for r in rats.duplicate(): if r not in c.dash_hit and dist(r.position, c.position) < 24 + r.radius: c.dash_hit[r] = 1; hurt_rat(r, Habits.at(self, "Pounce") * power(c), c, c.dash_dir, 240)
	else: c.vel = c.vel.lerp(want.limit_length(1) * c.speed * (0.78 if c == Story.load_by else 1.0) * Recruits.grip(c), 1 - exp(-14 * dt))
	if c.bot and not c.down:      # a bot steps aside instead of standing on another cat
		for o in cats:
			var gap: float = dist(o.position, c.position)
			if o != c and not o.down and gap < 40: c.position += (Vector2(1 if (cats.find(c) if Team.on else c.get_index()) % 2 else -1, 0.4) if gap < 2 else (c.position - o.position).normalized()) * (40 - gap) * 5 * dt
	c.position += (c.vel * Vector2(1, 0.86) + c.push) * dt; c.push *= exp(-9 * dt); collide(c, true); c.animate(dt)
func think(c: Actor) -> Vector2:      # the bot: stay with the squad, keep distance, revive, step out of warnings
	var lead := cats[0] if c != cats[0] else null; var l := lock(c); var go := Vector2.ZERO; var fallen: Actor = null
	for a in cats: if a.down: fallen = a
	if l != Vector2.ZERO:
		c.aim = aim_at(c, l)
		if dist(l, c.position) < minf(reach(c) * 0.97, Quirk.eye(self, c)) and not Quirk.waits(self, c): fire(c)
	if c.ammo < c.mag / 2 and l == Vector2.ZERO: start_reload(c)
	var r := near_rat(c.position, 400); var keep: float = minf(Arsenal.GUNS[c.gun].keep, Quirk.room(self, c))
	if r:
		var d := dist(r.position, c.position); var away := (c.position - r.position).normalized()
		if d < keep and l != Vector2.ZERO: go += away * 1.4 + away.orthogonal() * 0.5
		elif d > reach(c) * 0.85 and lead == null: go += steer(c, r.position, field) * 0.0 + (r.position - c.position).normalized() * 0.7
	if l == Vector2.ZERO and r: go += hunt(c, r.position)
	elif r == null and boss and lead == null: go += hunt(c, boss.position)      # one that sits on his throne does not come
	if boss: 
		var d2 := danger(c.position)
		if d2 != Vector2.ZERO: go = d2 * 3
	var side := Orders.sidestep(self, c); if side != Vector2.ZERO: go = side * 3
	var hot := Street.away(self, c.position, 14); if hot != Vector2.ZERO: go = hot * 3      # off the tracks
	if fallen: go = go * 0.4 + steer(c, fallen.position, mate_field) * 1.4 if c.position.distance_to(fallen.position) > 26 else go * 0.2
	elif lead and Orders.special(self, c): go = Orders.walk(self, c, lead, l, r)
	elif lead and dist(lead.position, c.position) > 105: go += steer(c, lead.position, mate_field) * (1.0 if r == null or dist(lead.position, c.position) > 210 else 0.6)
	var aim := Story.aim_for(self) if lead == null and Story.now else Vector2.INF
	if aim != Vector2.INF:
		if c.position.distance_to(aim) > 24: go = go * 0.45 + steer(c, aim, Story.path(self, "bot", aim)) * 1.1
		else: go *= 0.3
	elif lead == null and c.position.distance_to(Maps.LIST[here].centre) > 280: go += (Maps.LIST[here].centre - c.position).normalized() * 0.5
	if lead == null: go += Twist.pull(self, c)
	Quirk.think(self, c, go)
	var crowd := rats_in(c.position, 70)
	if (crowd >= Orders.crowd(self, c) or Recruits.held.has(c)) and c.dash_cd <= 0: dash(c, go if go != Vector2.ZERO else -c.aim)
	if Quirk.eager(self, c): set_trap(c, Quirk.place(self, c), false)
	if c.traps > 1 and rats_in(c.position, 130) >= 3 and randf() < 0.012 * Orders.traps(self, c): set_trap(c, Quirk.place(self, c), false)
	if lead == null and c.spell and (c.spell_t if Team.on else spell_cd) <= 0 and rats_in(c.position, 140) > 3: cast(c)
	if c.ult >= 1 and rats_in(c.position, 200) > 9 and Orders.may(self, c): ultimate(c)
	return go.limit_length(1)
func hunt(c: Actor, to: Vector2) -> Vector2:     # walk around cover towards a rat
	if field_t > 0.33 or hunt_field.is_empty(): hunt_field = fill(hunt_field, [to])
	return steer(c, to, hunt_field)
func danger(p: Vector2) -> Vector2: return boss.danger(self, p) if boss else Vector2.ZERO
# ---------------------------------------------------------------- rats
func tick_rat(r: Actor, dt: float) -> void:
	r.t -= dt; r.slow -= dt; r.stun -= dt; r.nap = minf(r.nap - dt, r.stun)
	if r.burn > 0:
		r.burn -= dt; var b := int(r.burn * 3)
		if b != int((r.burn + dt) * 3): hurt_rat(r, 6 * (1 + 0.2 * up.gun), r.burn_by)
		if r.dead: return
	if boss and boss.lead(self, r, dt): r.animate(dt); boss.moved(r); return
	var tg := near_cat(r.position); var want := Vector2.ZERO
	if tg and r.stun <= 0:
		var d := dist(tg.position, r.position); var dir := (tg.position - r.position).normalized()
		match r.kind:
			"trooper":
				if r.state == "aim":
					if r.t <= 0: r.state = "burst"; r.t = 0.0; r.walk = 0; r.revive = 3
				elif r.state == "burst":
					if r.t <= 0:
						r.t = 0.13; r.revive -= 1; play("shoot", -7); var m := r.position + Vector2(16 * r.face, -16); bullets.append({"p": m, "v": r.aim.rotated(randf_range(-0.05, 0.05)) * 250, "l": 330.0, "d": 7.0, "by": r, "k": "rat", "o": r.position})
						if r.revive <= 0: r.state = ""; r.t = randf_range(1.8, 2.8)
				else:
					if d > 200 or not RatPack.inside(self, r): want = steer(r, tg.position)      # never shoots from outside the map, nobody could hit back
					elif d < 95: want = -dir
					elif r.t <= 0 and not clear_shot(r.position, tg.position): want = steer(r, tg.position); r.t = 0.0
					elif r.t <= 0 and r.position.x > 10 and r.position.x < MAP.x - 10: r.state = "aim"; r.t = 0.65; r.aim = (tg.position + Vector2(0, -14) - r.position - Vector2(16 * r.face, -16)).normalized()
			"shield", "runner":
				if r.kind == "shield": r.aim = Vector2.from_angle(rotate_toward(r.aim.angle(), dir.angle(), 1.7 * dt))
				var c := 17.0 + r.radius + tg.radius * 0.4
				if r.state == "bite":
					if r.t <= 0:
						r.state = "" if not r.state == "core" else "core"; r.t = 0.95
						if d < c + 8: hurt_cat(tg, (7.0 if r.kind == "runner" else 13.0) * (1.6 if r.elite else 1.0), dir)
				elif d < c:
					if r.t <= 0 and r.state != "core": r.state = "bite"; r.t = 0.24; r.push += dir * 60
					elif r.t <= 0: r.t = 1.1; hurt_cat(tg, 18, dir)
				else: want = steer(r, tg.position)
		if RatPack.KINDS.has(r.kind): want = RatPack.tick(self, r, dt, tg, d, dir)
		elif Recruits.KINDS.has(r.kind): want = Recruits.tick(self, r, dt, tg, d, dir)
		if r.dead: return
		r.face = signf(tg.position.x - r.position.x) if r.kind != "shield" else signf(r.aim.x + 0.001)
	if Story.now: want = Beats.drive(self, r, want)
	r.vel = r.vel.lerp(want * r.speed * Twist.pace(r) * Recruits.pace(r) * calm(r) * (0.55 if r.slow > 0 else 1.0), 1 - exp(-9 * dt)) if r.stun <= 0 else Vector2.ZERO
	var p := r.push.length(); r.position += (r.vel * Vector2(1, 0.86) + r.push) * dt; r.push *= exp(-8 * dt)
	if not Recruits.flies(r) and collide(r, false) and p > 130 and "Slam the Door" in owned: r.stun = Habits.at(self, "Slam the Door"); r.push = Vector2.ZERO; say(r.position + Vector2(0, -40), "Slam", Color("e8875a"), 13)
	r.animate(dt)
## nobody stands in somebody else. Every pair, every step: so the places and widths are read once and written once
func spread() -> void:
	var n := rats.size(); var at := PackedVector2Array(); var wide := PackedFloat64Array(); var big := PackedByteArray(); at.resize(n); wide.resize(n); big.resize(n)
	for i in n: var r := rats[i]; at[i] = r.position; wide[i] = r.radius; big[i] = 1 if r is Boss else 0
	for i in n:
		var p := at[i]; var w := wide[i] + 3.0; var boss_a := big[i] == 1
		for j in range(i + 1, n):
			var q := at[j]; var dx := q.x - p.x; var m := w + wide[j]      # 3 of room between them, so a crowd stays readable
			if absf(dx) >= m: continue
			var dy := (q.y - p.y) * 1.3
			if absf(dy) >= m: continue
			if boss_a or big[j]: m = wide[i] + wide[j] + 0.0
			else: m = wide[i] + wide[j] + 3.0
			if absf(dx) < m and absf(dy) < m:
				var d := sqrt(dx * dx + dy * dy)
				if d < m:
					var v := Vector2(dx, dy / 1.3) / maxf(d, 0.1) * (m - d) * 0.5 if d > 0.1 else Vector2(randf() - 0.5, randf() - 0.5)
					if boss_a: at[j] = q + v * 2
					elif big[j]: p -= v * 2
					else: p -= v; at[j] = q + v
		for c in cats:
			var q := p - c.position; var m2: float = wide[i] + c.radius
			if q.length() < m2 and c.dash_t <= 0 and not c.down and not boss_a: p = c.position + q.normalized() * m2 if q != Vector2.ZERO else c.position + Vector2(m2, 0)
		at[i] = p
	for i in n: if rats[i].position != at[i]: rats[i].position = at[i]
func tick_bullets(dt: float) -> void:
	for i in range(bullets.size() - 1, -1, -1):
		var b := bullets[i]; var st: Vector2 = b.v * dt; b.p += st; b.l -= st.length(); var gone: bool = b.l <= 0; var ground: Vector2 = b.p + Vector2(0, 14)
		if in_wall(ground): gone = true; if b.k != "rocket": puff(b.p, 1, "smoke", 20, 0.5)
		if b.k == "rat":
			for c in cats + decoys:
				if not c.down and Vector2(b.p.x - c.position.x, (b.p.y - c.position.y + 17) * 0.8).length() < 13:
					Sets.by = b.by; hurt_cat(c, b.d, b.v.normalized()); Sets.by = null; gone = true; break
		else:
			if b.by.core == "fire":
				for t in traps: if not t.fire and t.st == "armed" and t.fly <= 0 and dist(t.p, ground) < 17: t.fire = true; play("pick"); say(t.p + Vector2(0, -26), "Charged", Color("ff9a5a"), 13); puff(t.p, 3, "flame", 20, 0.5)
			for r in rats:
				var big := r is Boss; var h := boss.tall if big and boss else 12.0 if not big else 40.0; var w := 25.0 if big else r.radius + 3.5
				if absf(b.p.x - r.position.x) > w or absf(b.p.y - r.position.y + h + Recruits.high(r)) > (44.0 if big else 15.0) or Recruits.under(r): continue
				if b.has("past") and r in b.past: continue
				if Recruits.mirror(self, b, r): break
				gone = true
				if b.k == "rocket": break
				if b.has("sig"): Signature.touch(b, r)
				var dir: Vector2 = b.v.normalized()
				if r.kind == "shield" and r.stun <= 0 and -dir.dot(r.aim) > 0.3: play("clang", -6, 0.08); puff(b.p, 1, "muzzle", 30, 0.4); r.push += dir * 9; hurt_rat(r, b.d * 0.15, b.by); break
				var dmg: float = b.d * (1 + (dist(b.o, r.position) / 260.0 * Habits.at(self, "Long Night Eyes") if "Long Night Eyes" in owned else 0.0)) 
				var crit: bool = randf() < b.by.st.get("crit", 0.08) + Finds.ex(b.by, "crit"); if crit: dmg *= 2.0 + b.by.st.get("critd", 0.0)
				if b.by.core: Elements.apply(self, r, b.by.core, b.by, 0.34 * (1 + b.by.st.get("build", 0.0)))
				Feel.hot = crit; hurt_rat(r, dmg, b.by, dir, 34); Feel.hot = false
				if crit and r.dead and "night" in b.by.st.get("four", []): b.by.safe = maxf(b.by.safe, 1.0)
				if b.get("thru", 0) > 0 and not big: b.thru -= 1; gone = b.l <= 0; b["past"] = b.get("past", []) + [r]
				break
			if not gone and boss and b.k != "rocket" and boss.on_pellet(self, b): puff(b.p, 1, "muzzle", 30, 0.5); play("clang", -4, 0.06); gone = true
		if gone:
			bullets.remove_at(i)
			if b.has("sig"): Signature.land(self, b)
			if b.has("blast"): Sets.land(self, b)
			if b.k == "rocket": var k0 := kills; Feel.hot = b.crit > 1; boom(b.p + Vector2(0, 12), 60, b.d, b.by, false, b.by.core == "fire"); Feel.hot = false; if kills > k0: Arsenal.night(b.by, b.crit)
			if b.k == "rocket" and b.by.core: for a in rats: if dist(a.position, b.p) < 60: Elements.apply(self, a, b.by.core, b.by, 1.0)
# ---------------------------------------------------------------- frame
func _process(dt: float) -> void:
	Power.step(self); Sound.step(self, dt); More.step(dt); Art.tidy(dt, state in ["title", "home"])
	if Team.frame(self, dt): look(dt); return
	dt = minf(dt, 0.05) * Feel.pace(dt)
	if freeze > 0: freeze -= dt; return
	if state == "play" and not paused: step(dt)
	elif sim and Story.now and state in ["won", "over", "after"]: print("END %s %s t=%.0f hurt=%.2f downs=%d bag=%d got=%d/%d/%d/%d" % ([Story.now.id, state, run_time, ache, falls, bag.size()] + pouch.values())); get_tree().quit(); return
	elif sim and state in ["won", "break"]:
		if state == "won": print("FOREMAN BEATEN at %.0fs, trap kills %d of %d" % [run_time, trap_kills, kills]); open_break()
		if wave >= sim_end and Story.now.is_empty(): get_tree().quit(); return
		if offer: Habits.gain(self, offer[0])
		for k in crate.keys(): if k != "mark" and Finds.wants(self, me, k, crate[k], crate.get("mark", Finds.start(me))): take(k)
		for i in 6: for k in ["gun", "vest", "trap"]: if can_buy(k): buy(k)
		if Story.now.is_empty() and wave % 5 == 0: street = Watch.cards(self)[randi() % 2]
		next_wave()
	look(dt)
func look(dt: float) -> void:
	if state in ["title", "home", "talk", "after", "street", "team"]: cam.position = Vector2(500 + sin(Time.get_ticks_msec() / 6000.0) * 60, 370)
	elif me:
		var v := get_viewport_rect().size / 2; var to: Vector2 = me.position + me.aim * 34 + Vector2(0, -8)
		if boss: var far := boss.position - me.position; to += Vector2(clampf(far.x * 0.6, -190, 190), clampf(far.y * 0.6, -60, 60)); to = to.clamp(me.position - v + Vector2(235, 125), me.position + v - Vector2(215, 125))      # you stay clear of the panels
		cam.position = cam.position.lerp(to.clamp(v - Vector2(110, 95), MAP - v + Vector2(150, 70)), 1 - exp(-6 * dt))      # past the edge, so nobody stands behind panels or thumbs
	trauma = move_toward(trauma, 0, dt * 26); cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * trauma * 0.8
	decal.queue_redraw(); top.queue_redraw(); if Power.panels(self): hud.queue_redraw()
func step(dt: float) -> void:
	if rects != seen_walls: walls()
	run_time += dt; intro_t -= dt; hold_t -= dt; spell_cd -= dt; still_t -= dt; for n in naps: n.t += dt
	naps = naps.filter(func(n): return n.t < 0.9); Perks.step(self, dt); field_t -= dt
	if field_t <= 0:
		field_t = 0.35; var pts := []
		for c in cats: if not c.down: pts.append(c.position)
		if decoys: pts = [decoys[0].position]
		field = fill(field, pts); var goal := cats[0].position
		for c in cats: if c.down: goal = c.position
		mate_field = fill(mate_field, [goal])
	if not hud.wait_for_lesson(): spawn_t -= dt
	if spawn_t <= 0 and queue and rats.size() < CAP:
		var g := gate(); spawn_t = maxf(0.8, 1.9 - wave * 0.1) / (Team.more() * Heat.PACE[heat])
		for i in mini(5 + wave / 2, queue.size()): if rats.size() < CAP: spawn(queue.pop_front(), g[0] + g[1] * randf_range(-1, 1))
	for c in cats: tick_cat(c, dt)
	for r in rats.duplicate():
		if r.dead: continue
		if r is Boss: tick_boss(r, dt * (0.6 if still_t > 0 else 1.0))
		else: Sets.by = r; tick_rat(r, dt * ((0.5 if Quirk.mode else 0.35) if still_t > 0 else 1.0)); Sets.by = null
		if state != "play": return
	for d in decoys.duplicate():
		d.t -= dt; d.animate(dt); if d.t <= 0 or d.hp <= 0: puff(d.position, 8); decoys.erase(d); Team.bury(d); if is_instance_valid(d.loaded): boom(d.position, 120, 160 * power(d.loaded), d.loaded)
	Story.step(self, dt); Drill.step(self, dt); Orders.step(self, dt)
	if state != "play": return
	Quirk.step(self, dt); RatPack.step(self, dt); Arsenal.step(self, dt); Gear.step(self, dt); Sets.step(self, dt); Twist.step(self, dt); Street.step(self, dt); Elements.step(self, dt); Feel.step(self, dt); spread(); tick_bullets(dt); tick_traps(dt); tick_drops(dt)
	if state != "play": return
	for p in pools:
		p.t -= dt
		for r in rats: if not r is Boss and dist(r.position, p.p) < p.r: r.burn = maxf(r.burn, 0.8); r.burn_by = p.src if is_instance_valid(p.src) else null
	pools = pools.filter(func(p): return p.t > 0)
	for p in parts: p.t += dt; p.p += p.v * dt
	parts = parts.filter(func(p): return p.t < p.l)
	for w in words: w.t += dt; w.p.y -= 26 * dt
	words = words.filter(func(w): return w.t < 0.8)
	if rats.is_empty() and queue.is_empty() and not Drill.on() and not (Story.goal_mode() and Story.done >= 0) and Twist.births.is_empty() and Beats.births.is_empty() and not Twist.waits():
		clear_t += dt
		if clear_t > 1.3: end_wave()
	if sim and run_time > (600 if Story.now else 1500): print("TIMEOUT wave ", wave, " rats ", rats.map(func(r): return [r.kind, r.position])); get_tree().quit()
func tick_boss(b: Boss, dt: float) -> void:
	b.tick(self, dt); b.tick_waves(self, dt)
	if b.dead or state != "play": return
	var tgt := near_cat(b.position)
	if tgt and dist(tgt.position, b.position) > 400: b.vel *= 3.2     # do not make players wait for the boss
	b.position += b.vel * Vector2(1, 0.86) * dt; collide(b, true); b.animate(dt)
	if b.ball_spr: b.ball_spr.position = b.ball + Vector2(0, 8); b.ball_spr.offset.y = -Art.man.ball[5] * 3 - 24
# ---------------------------------------------------------------- drawing on the street
func oval(c: CanvasItem, p: Vector2, r: float, col: Color, w := 0.0, a0 := 0.0, a1 := TAU) -> void:
	if w > 0 and a0 == 0 and a1 == TAU:
		if Ink.on == c: Ink.ring(p, r, w, col, TILT)
		else: Ink.run(c); Ink.ring(p, r, w, col, TILT); Ink.stop()
		return
	if Ink.on == c:
		if w <= 0: Ink.disc(p, r, col, TILT); return
		Ink.flush()
	c.draw_set_transform(p, 0, Vector2(1, TILT))
	if w > 0: c.draw_arc(Vector2.ZERO, r, a0, a1, 36, col, w, true)
	else: c.draw_circle(Vector2.ZERO, r, col)
	c.draw_set_transform(Vector2.ZERO)
func draw_decals() -> void:
	var c := decal; var rift := Color("7ff5e6"); Street.draw_ground(self, c); Sets.draw_ground(self, c); Quirk.draw(self, c); Nights.draw_ground(self, c)
	Ink.run(c)
	for n in naps: var k: float = 1 - pow(1 - n.t / 0.9, 3); oval(c, n.p, 210 * k, Color(1, 0.85, 0.5, 0.16 * (1 - n.t / 0.9))); oval(c, n.p, 210 * k, Color(1, 0.88, 0.6, 0.9 * (1 - n.t / 0.9)), 3)
	for p in pools:
		var a: float = minf(1, p.t); oval(c, p.p, p.r, Color(0.95, 0.75, 0.4, 0.11 * a)); oval(c, p.p, p.r, Color(0.95, 0.75, 0.4, 0.22 * a), 1.2)      # our own fire stays quiet, red is for danger
	for t in traps:
		var col: Color = Color("ff9a3c") if t.fire else Arsenal.TINT.get(t.el, rift)
		if t.fly > 0: oval(c, t.p, 16, Color(rift, 0.5), 1.5); continue
		oval(c, t.p, 15, Color(col, 0.18)); oval(c, t.p, 15, Color(col, 0.95 if t.arm <= 0 else 0.35), 1.8)
		if t.st == "shut": oval(c, t.p, 56, Color(col, 0.35), 1.2)
	for a in cats:
		if a.down:
			oval(c, a.position, 34, Color(1, 1, 1, 0.12)); oval(c, a.position, 34, Color("a8ec84"), 3.5, -PI / 2, -PI / 2 + TAU * a.revive)
		elif Team.on: TeamHud.ring(self, c, a)
		elif a == me: oval(c, a.position, 14, Color(0.04, 0.07, 0.08, 0.7), 5.0); oval(c, a.position, 14, rift, 2.8)
		else: oval(c, a.position, 13, Color(1, 1, 1, 0.35), 1.8)
		if hold_t > 0 and not a.down: oval(c, a.position, 26, Color(1, 0.8, 0.4, 0.22)); oval(c, a.position, 26, Color("ffcf7a"), 2)
	if me and state == "play" and not me.down and hud.throwing():
		var to: Vector2 = landing(me, hud.throw_point()); oval(c, to, 16, Color(rift, 0.3)); oval(c, to, 16, rift, 2); oval(c, me.position, 170 , Color(rift, 0.25), 1)
	Ink.stop()
	for r in rats: if r.state == "aim": var m := r.position + Vector2(16 * r.face, -16); var k := clampf(1 - r.t / 0.65, 0, 1); c.draw_line(m, m + r.aim * 230, Color(1, 0.25, 0.12, 0.45 + 0.5 * k), 1.4 + 2.4 * k * k); c.draw_line(m, m + r.aim * 230 * k, Color(1, 0.9, 0.82, 0.8 * k), 1.2)
	if Story.now and state == "play": Story.draw_ground(self, c)
	if Story.now: Beats.draw_ground(self, c)
	if boss: boss.draw_ground(self, c); boss.draw_waves(self, c)
	Orders.draw_ground(self, c); Perks.draw_ground(self, c); Twist.draw_ground(self, c); RatPack.draw_ground(self, c); Arsenal.draw_ground(self, c); Elements.draw_ground(self, c); Feel.draw_ground(self, c)
func draw_top() -> void:
	for s in prop_nodes: if s.get_meta("tall", false): s.modulate.a = move_toward(s.modulate.a, 0.45 if cats.any(func(a): return a.position.y < s.position.y - 8 and a.position.y > s.position.y - 74 and a.position.x > s.position.x - 14 and a.position.x < s.position.x + s.get_meta("wide", 0.0) + 14) else 1.0, 0.06)
	var c := top; if Story.now: Beats.draw_top(self, c)
	if boss and not boss.dead: boss.draw_top(self, c)
	for r in rats: if r.nap > 0: for i in 2:
		var u := fmod(r.nap * 0.7 + i * 0.5 + r.position.x * 0.01, 1.0); var z := 2.5 + 2.5 * (1 - u); var q: Vector2 = r.position + Vector2(6 + 12 * (1 - u), -30 - r.radius - 20 * (1 - u))
		for w in [[4.0, Color(0.06, 0.09, 0.1, minf(1, u * 3))], [1.8, Color(1, 0.93, 0.7, minf(1, u * 3))]]: c.draw_polyline(PackedVector2Array([q + Vector2(-z, -z), q + Vector2(z, -z), q + Vector2(-z, z), q + Vector2(z, z)]), w[1], w[0], true)
	RatPack.draw_top(self, c); Twist.draw_top(self, c); Street.draw_top(self, c); Nights.draw_top(self, c); Arsenal.draw_top(self, c); Gear.draw_top(self, c); Elements.draw_top(self, c); Feel.draw_top(self, c)
	Ammo.draw_top(self, c)
	for p in pools: for i in 3: Art.blit(c, "flame", p.p + Vector2(sin(i * 2.4 + 1) * p.r * 0.55, cos(i * 3.1) * p.r * 0.35), (0.4 + 0.1 * sin(run_time * 13 + i * 2)) * minf(1, p.t), Color(1, 1, 1, 0.5))
	for r in rats:
		if r.burn > 0: Art.blit(c, "flame", r.position + Vector2(3 * sin(run_time * 9 + r.position.x), -8), 0.45, Color(1, 1, 1, 0.75))
		if r.elite and r.hp < r.max_hp: c.draw_rect(Rect2(r.position + Vector2(-16, -52), Vector2(32, 4)), Color("0b1113")); c.draw_rect(Rect2(r.position + Vector2(-15, -51), Vector2(30 * r.hp / r.max_hp, 2)), Color("ffcf7a"))
	for p in parts:
		var q: float = p.t / p.l; Art.blit(c, p.n, p.p, p.k * (0.55 + 0.6 * q), Color(1, 1, 1, 1 - q * q))
	hud.heap(c, words.filter(func(w): return w.s != "").map(func(w): return [w.p, w.s, w.z, Color(w.c, minf(1, (0.8 - w.t) * 4)), 1, true, null]))
	if me and state == "play" and not me.down and (Team.on or rats_in(me.position, 60) >= 4):      # find yourself in the crowd
		var q := me.position + Vector2(0, -60 + 2 * sin(run_time * 7)); c.draw_colored_polygon(PackedVector2Array([q + Vector2(-12, -15), q + Vector2(12, -15), q + Vector2(0, 4)]), Color("0b1113")); c.draw_colored_polygon(PackedVector2Array([q + Vector2(-8, -12.5), q + Vector2(8, -12.5), q + Vector2(0, 0)]), TeamHud.col(self, me) if Team.on else Color("7ff5e6"))
	for a in cats: if a != me and not a.down: hud.label(c, a.position + Vector2(0, -58), a.kind.capitalize(), 10, TeamHud.tint(self, a) if Team.on else Color(1, 1, 1, 0.6), 1, true)
