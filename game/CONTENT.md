# Adding content (Ninth Squad, Godot 4.8, GDScript)
Hard rules: work only inside cats-vs-rats/. Never write elsewhere (not /tmp). Run Godot only through ./gd.sh. Edit ONLY the files named in your task; main.gd, hud.gd, actor.gd, boss.gd, art.gd belong to the lead. If you need a change there, say exactly what in your report.
- Check: `./check.sh` prints script errors (others work in parallel, so ignore errors in files that are not yours).
- Simulated run: `./gd.sh --headless --fixed-fps 60 -- --sim --hero=rook --seed=1` (two bots, prints each wave). Always bound it to 40 s and stop only your own process.
- Read main.gd (all rules), actor.gd, art.gd, boss.gd and your stub in content/ first. Keep the stub's function signatures: main.gd calls them. Everything is static; reset your static vars in reset(g).
- Useful in main.gd: g.cats, g.rats, g.bullets, g.pools, g.parts, g.traps, g.dist(a,b) (tilted), g.near_cat, g.near_rat, g.hurt_rat(r,dmg,src,dir,knock,trap), g.hurt_cat(c,dmg,dir), g.boom(p,r,dmg,src,trap,burning), g.oval(canvas,p,r,color,width) (width 0 = filled), g.puff, g.say, g.play(sound), g.shake, g.steer(actor,to), g.solid, g.in_wall, g.run_time. Iterate over g.rats.duplicate() when you may kill.
- Never keep a freed node: test is_instance_valid.
- World 1600x1000 units, a cat is about 50 units tall, feet at the node position, screen shows 844x390 units. Enemy warnings are red with a bright edge, squad things cyan 7ff5e6.
- Art: SVG in Python rendered by Chrome with transparent background at 3x, like bake/bake.py (import its helpers style; topdown.py helpers P,S,E,R,G,T,star). Write bake/<pack>.py that writes bake/<pack>.html plus art/<pack>.json ({name:[x*3,y*3,w*3,h*3,anchor x,anchor y]}), then render: `node ../../concept/shoot.mjs "file://$PWD/<pack>.html" ../art/ 680 <height> 3 clear: wait:700 shot:<pack>` from bake/. Atlas max 680 units wide, 1300 high, body margin 0 and overflow hidden. Then ./check.sh imports it. Then ./bake/pack.sh: the game does not load art/ itself but the sheets it cuts from it (new pack: add it to FROM in bake/pack.gd; who goes into which sheet is decided by name in group()). LOOK at the PNG (Read tool) before you finish. Look: serious, gritty, flat colour, dark outline, same proportions as concept/ref/swarm.png. bake.py runs its bake when imported, so copy its small helpers instead of importing it.
- concept/data/design.json, expansion.json, traps.json hold the approved design: use its names and behaviour.
- Performance: phones. No per-frame allocation storms, no O(n^2) beyond what is there.
- Deadline 22:59 local time (`date`). A smaller finished set beats a large broken one. Leave your files compiling at every moment you save them.
- Missions: every key a mission may have beyond its kind is listed at the top of content/beats.gd (further parts, falling ground, rifts, doors, tide, sleeping rats, hunting tricks) and content/nights.gd (dark, flood, sleepwalkers). Give a new mission at least one of them, or a second part with "then".
- Maps: each has a shape of its own in content/maps.gd. After a change: `./bake/tests.sh beats jobs streets`, and `./gd.sh --headless --script bake/mapsheet.gd` draws them to bake/new/maps.png without a screen.
- Instincts: eight places. A card with levels needs a line in WORTH and TELL of content/habits.gd, one with a price goes to DEALS.
- On Linux put Godot_v4.8-stable_linux.x86_64 into ../tools/linux/, gd.sh finds it there.
- Who comes in a mission: `mix` (kinds more likely than usual) and `squads` (lists that walk in together, three times out of four when three or more are due), both read in Story.mix. `most` is how many live at once. The bots print `hurt` (health bars lost) and `downs` at the end of a mission: compare these, not only the wins.
- The Rat King has three acts of a third of his health each (content/king.gd): throne with sworn guards, breaking floor, alone. No act can be skipped. Whatever he does must use the dice of the game, so check `./bake/team.sh` with `--boss=king` after a change.
- Colours on the ground: red means danger and only danger, turquoise means safe or "hit him now". Your own ring is turquoise too, so a habit that is ready needs another colour (Quirk.halo).
- Trap, core and spell belong to a cat: read them from the Actor (c.core, c.spell, c.trap_kind), never from main.gd when a cat does something. The ones in main.gd are those of the cat you play. In the Long Watch and in co-op the squad shares them, setting them there gives them to everybody. What a player chose per cat is in Save.d.kit.
- Habits: every cat has one rule that changes how you move, all in content/quirk.gd (Sonjimon's is Skill.BUZZ and calm() in main.gd). Bots know them through think(), place(), waits(). `--quirk=0` plays without them. In the endless mode partners open fire later and stand closer (near(), EYE, ROOM), or a partner with a long gun wins alone; missions are made for a partner who shoots far.
- Balance of the cats: `./bake/duel.sh NAME "1 2 3 4"` lets every cat play with every other one, both ways round, and `python3 bake/duel.py NAME` prints how far each came. Compare all pairs: a cat that always has the same partner tells you about the partner. `--team=ash,flint` and `--hold-gun=launcher` set the bots up by hand.

## How the characters talk

People talk to each other, they do not recite. Use contractions, let them answer what was just said, and do not end every talk on a clever line. Read it aloud before keeping it. At most three lines on the screen (checked in `bake/test_menus.gd`).

- Rook: tired and dry, takes care of everyone. Boulder: warm, slow, thinks of food. Sonjimon: relaxed, drifts off, naps.
- Ash: chatty, precise, a little nervous. Sable: direct and caring. Flint: cheeky, proud of the work. Vesper: brief and matter of fact.
- Ivory: gives orders. Tick: talks fast. The King says "we". The Conductor makes announcements. The Harbour Master is gruff. The Lamplighters are polite and old.

## Battery

`content/power.gd` decides how many pictures a second are drawn (no limit in a fight, 30 in menus, 15 in the pause) and how sharp (at most 2 points for each point of the page). The battery saver goes to 30 in a fight and 1.5. Check with `bake/test_power.gd`. The panels of a fight are drawn anew about 30 times a second.
- Memory: a phone closes a page that takes too much. Draw through Art (Art.sheet, Art.get_tex, Art.hold), never keep a texture in a static variable; a sheet leaves by itself when nothing is drawn from it. `bake/test_sheets.gd` holds the budget for pictures and music.
