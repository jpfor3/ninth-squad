# Ninth Squad, playable prototype

- `web/` is the finished browser game. Start it with `python3 -m http.server 8123` inside `web/`, then open http://localhost:8123.
- `./build.sh` exports the project to `web/`. `./check.sh` prints script errors.
- The loading screen is drawn by `bake/loader.py`, which writes `shell.html` (web; its scripts are taken over from the old file) and `bake/still.html`; a screenshot of that is `splash.png`, the launch picture of the iPhone app.
- `bake/pack.sh` cuts everything in `art/` into the sheets the game loads (`sheets/`): run it after every change to a picture. One sheet for each boss, the station, the portraits and so on, loaded when needed (`art.gd`).
- `bake/detail.sh` draws all cats, guns, rats, bosses, traps and street objects from `bake/detail.py` into `art/pack_detail.png`. The earlier, simpler pictures are in `bake/old/`.
- `./gd.sh` runs Godot 4.8 from `../tools` and keeps all its data inside this project. `./gd.sh -e` opens the editor.
- Two bots can play by themselves: `./gd.sh --headless --fixed-fps 60 -- --sim --hero=rook --seed=1 --until=5`.
- Test links: `#wave-7` starts at wave 7, `#shop-4` opens the workshop, add `-boulder` for the other cat. `#mission-2-3` starts a mission, `#mission-3-5-last` its last wave, `#station-3-1` opens the station with everything before it finished, `#result-2-3` shows a result. `#wave-20-full` starts a long run with a full backpack. These links never save.
- `#job-rook-1` starts a side job, `#result-rook-3` shows its result, bots take `--job=rook-1`. `N=3 ./bake/missions.sh 1 jobs` plays all 21 side jobs, `bake/test_jobs.gd` checks them (`./bake/tests.sh jobs`).
- `./bake/missions.sh` lets bots play all 36 missions, `./bake/missions.sh 5 2-4 3-1` plays two of them with seed 5.
- `bake/test_menus.gd` walks through every menu and presses the buttons, run it like `test_save.gd`.
- `bake/test_gear.gd` checks every collar, the harpoon, the turret, Riftwalker and what drops, run it like `test_save.gd`.
- `bake/pack_gear.py` makes the icons of the harpoon and the Riftwalker, Handler and Trapper sets; the page it writes is rendered with `concept/shoot.mjs`.
- `python3 concept/art/items5.py`, then `python3 bake/pack_sets.py` make the icons of the Scavenger, Siege Gunner, Field Medic and Cinder Guard sets (`art/pack_sets.*`), rendered with `concept/shoot.mjs` like the others; `SHEET=1` writes a page that shows them beside old ones.
- `WITH=harpoon,turret,twin ./bake/missions.sh` lets the bots play with chosen gear; test links take it too: `#mission-3-4-harpoon-turret`.
- `bake/test_stall.gd` checks the stall's prices and stock, the full backpack and experience in the endless mode, run it like `test_save.gd`.
- `bake/test_watch.gd` checks the endless mode: streets, rules, saved runs, Night Order and weekly rules, run it like `test_save.gd`.
- `bake/test_twist.gd` checks elite traits, street events and the Trapper and Handler sets, run it like `test_save.gd`. Test links: `#wave-8-shells` (or `tip`, `pay`, `hoard`, `supply`, `elites`); bots take `--event=shells`, and `--event=none` switches both off to compare.
- `bake/test_streets.gd` checks what the five streets do: barrels, train, puddles, gates, spikes, live rails (`./bake/tests.sh streets`). `bake/pack_street.py` makes their pictures. With `-live` a test link pulls the levers by itself: `#mission-2-2-live`, `#wave-9-live`.
- `./bake/watch.sh 8 "1 2 3"` lets bots play the endless mode up to wave 8 with three seeds; `ARGS="--mode=week --shift=7"` plays next week's rule, `--mode=day` the Night Order. `N=3` limits how many run at once.
- `./bake/bench.sh common` compares the nine normal guns, `./bake/bench.sh own` each special gun with its normal one: few rats, a crowd, one brute, and a last stand until the squad falls. `ONLY=`, `KINDS=`, `SEED=` and `ADD=1` run or add parts; last stands are noisy, use 60 runs or more.
- `./bake/tests.sh` runs all test scripts side by side, `./bake/tests.sh book crew` only two. `bake/test_book.gd` checks ranks, the field book and the second-visit moves of the bosses, `bake/test_line.gd` checks chapter five and the Conductor, `bake/test_crew.gd` checks Sonjimon, `bake/test_skill.gd` all 42 personal upgrades. Bots take `--skills=0` or `1` (everyone on level 9 with the left or right upgrades, `2` without).
- `bake/test_rooms.gd` checks the station's rooms: prices, when they open, what every level does, and that nothing counts in Endless fights or the Night Order. `#station-4-1-rooms2` shows every room at level 2 (0 to 3), `#shop-10-full-street` the choice between three streets. Bots take `--rooms=3` and `--meal=soup,stew`: `ROOMS=3 MEAL=soup,stew ./bake/missions.sh`, `ARGS="--mode=week --rooms=3" ./bake/watch.sh`.
- `bake/pack_rooms.py` draws the cut through the station, its rooms at every level, the roof and the dishes (`art/pack_rooms.*`).
- Endless test links also take a cat (`#wave-7-sonjimon`), `-ready` for full ultimates and `-wise` for bosses with their second-visit moves; `#station-3-4-full` shows a filled field book. Bots take `--rank=4`.
- `./bake/duo.sh "3-5 w-12-ash" 10 order=attack weak=0.8` measures the bot partner over many runs: wins, falls, time in acid; the options stand at its top. `bake/test_orders.gd` checks the orders and habits. Bots take `--order=hold`, `--habit=bold`, `--ult=call` and `--plain` (partners do not step out of acid and fuses).
- `bake/pack_crew.py` makes the face and portrait of cats added later (`art/pack_crew.png`); the drawings are in `concept/art/chars.py`.
- `./bake/tests.sh backup` checks the backup code with thousands of damaged and forged ones, the spare save and old saves. `node bake/test_offline.mjs` checks offline play in Chrome after `./build.sh`: server gone, half a download, an update, a slow page. Put all of `web/` on the server, with `sw.js` and `build.txt`; the big files may be cached for long, their address carries a hash; `index.html`, `sw.js` and `build.txt` may not.
- Three bosses and five rats came with the endless mode: `content/piper.gd`, `diver.gd`, `lamps.gd` and `recruits.gd`. The story meets them from mission 3-2 on, see `content/nights.gd`. `content/bosses.gd` says who waits where; runs saved before them keep their old bosses and waves (`edition` 0). Links: `#wave-20-piper`, `-diver`, `-lamps` (any boss works, wave 5, 10, 15 and so on), `#wave-12-digger`, `-umbrella`, `-drummer`, `-netter`, `-glider` (a small wave of only these). Bots take `--boss=diver`.
- `./bake/bosses.sh "piper lamps" "1 2 3"` lets bots fight bosses and prints how often they win and how long it takes; `W=20` for a later wave. `./bake/tests.sh bosses` checks every attack of the new bosses and rats.
- `python3 bake/pack_guests.py` draws them into `art/pack_guests.png` (`SHEET=1` for a page to look at); the drawings are in `concept/art/guests.py`.
- "Play together" (up to four in one Wi-Fi, no server): `bake/test_meet.gd` checks the page in every state, `node bake/test_code.mjs` the codes with thousands of damaged and forged ones and the QR writer. After `./build.sh`, with `web/` on a server, `node bake/test_lines.mjs URL [pair eyes late text build blocked two four long late_wave looks spoil often offline]` lets real Chrome processes meet by camera and tests delay, loss and sudden ends; `node bake/test_lines_webkit.mjs URL <folder with playwright>` does it between Chrome and WebKit.
- The fight together (`content/team.gd`: every device computes the same fight): `./bake/team.sh` lets several copies of the game play over TCP and compares a number of the whole fight every second, `ONLY="boss kill back late"` picks groups; `bake/test_team.gd` checks the rules (`./bake/tests.sh team`). `./bake/balance.sh "2 3 4" 24` measures how hard it is for 2, 3 and 4 cats. After any change to a rule run `./bake/team.sh`: inside a tick use `randf()` and friends, never `Time` or something only one device knows, and `Team.looks` for dice that only change looks. Test links such as `#team-drive=bot&hero=ash` play by themselves, never save and only meet each other.
- `./bake/odds.sh "3-5 6-1 flint-3"` plays each mission with 20 seeds and prints how often bots win, how long it takes and how much health is left; `N=3`, `LIMIT=60`, a second argument names the seeds. `./bake/tests.sh chapter` checks chapter six and the new rats and bosses in the story.
- `python3 bake/pack_night.py` draws the sleepwalkers and the Little lamp into `art/pack_night.png`. Darkness and high water are one shader in `content/nights.gd`, so the streets need no second picture.
- `bake/test_save.gd` checks saving, wearing armour and that every gun, trap and cat can be unlocked. Copy it next to `project.godot` and run it with `./gd.sh --headless --script`.

- Worn equipment: `python3 bake/pack_wear.py` writes it, `bake/wear_sheet.gd` draws contact sheets into `bake/new/` (`./gd.sh --headless --script bake/wear_sheet.gd -- kind=fight`, or `art`, `walk`, `guns`; also `cats=rook,ash sets=storm z=0.33 collar=1 name=x`), `./bake/tests.sh wear` checks it. Test links dress the cats: `#wave-9-rook-bulwark-storm`, first set for the leader, second for the partner.

| File | What it holds |
|---|---|
| `main.gd` | waves, cats, bots, basic rats, damage, traps, drops, maps |
| `hud.gd` | combat display, dials, touch, mouse and keys |
| `boss.gd` | The Foreman and the base for all bosses |
| `content/story.gd` | chapters, missions, dialogue, goals, unlocks |
| `content/nights.gd` | which new rat comes when, and chapter six: dark streets, high water, lamps that go out, sleepwalkers, a hunt for three |
| `content/conductor.gd` | the Conductor, boss of chapter five |
| `content/jobs.gd`, `content/jobpage.gd` | side jobs of the cats, and their page |
| `content/signature.gd` | the seven guns only one cat can use |
| `content/save.gd` | heroes, armour sets, levels, stash, the save file |
| `content/wear.gd` | worn equipment on the cats, in the fight and in the big pictures, and the switch for it. The pieces come from `bake/pack_wear.py` (`art/wear.json.gz`): run it again after a change to a cat in `concept/art/chars.py` or to a gun in `bake/detail.py` or `bake/pack_jobs.py` |
| `content/rooms.gd` | the station that can be built up: rooms, prices, bonuses, dishes, and the page |
| `content/kit.gd` | drawing kit for all menus: background, plates, sunk sections, buttons, armour cells |
| `content/menus.gd` | title, pause, workshop break and the end of an endless run |
| `content/gear.gd` | collars, harpoon, scrap turret, the element swap of the Riftwalker set |
| `content/scene.gd` | what each street does in a fight: fuel barrels, freight train, puddles, gates and spikes, live rails, and their levers |
| `content/twist.gd` | traits of elite rats and the event of each street |
| `content/watch.gd` | the endless mode: waves, streets, saved run, Night Order, weekly rules and prizes |
| `content/skill.gd` | personal upgrades: two to choose from at levels 3, 6 and 9 for every cat |
| `content/drill.gd` | the practice round before the first mission |
| `content/more.gd` | web only: picks up the second file with most of the music, see `shell.html` and the preset "More" |
| `content/backup.gd` | the spare of the save file, the backup code and its page. New keys of `Save.fresh()` need a line in `value()` if ids or indexes are in them |
| `page/` | web only: `offline.js` (stores the game for offline play), `sw.js` (service worker), `backup.js` (clipboard and text field), `finish.py` (last step of `build.sh`: puts them and the content hashes into `index.html`, writes `build.txt`) |
| `content/link.gd` | the line between players: messages in order, who is there, away and gone. WebRTC in the browser, TCP for tests |
| `content/meet.gd` | the page "Play together"; `hand_over()` gives a standing line to `content/team.gd`. |
| `content/team.gd` | the fight together: ticks, hands, dice, comparing, leaving and coming back, strength for 3 and 4 cats |
| `content/breaks.gd`, `content/purse.gd` | together: the time between waves; what everybody brings and takes home |
| `content/lobby.gd`, `content/teamhud.gd`, `content/teambot.gd` | together: page to pick cats and result; partners on the screen; the driver for tests |
| `page/link.js`, `page/jsqr.js` | web only, loaded when "Play together" is opened: WebRTC, codes, QR writer, camera; and jsQR 1.4.0 (Apache 2.0), the reader for browsers without their own, such as Safari |
| `content/orders.gd` | orders for the partner in a fight, and the habits of each cat in the station |
| `content/feel.gd` | hit effects, slow motion, vibration and the danger sign; never changes a rule |
| `content/rank.gd` | the ten ranks of the endless mode |
| `content/ammo.gd` | the pictures of everything that is shot: rockets with flame and smoke, shot, rounds, nails, acid, the bullets of the rats. Only looks, no rule. `python3 bake/pack_ammo.py` draws them (`SHEET=1` for a large sheet), `./bake/tests.sh ammo` checks them |
| `content/heat.gd` | difficulty (Calm, Normal, Fierce, Brutal) for missions and the endless mode: number and health of rats, what hits cost, pace, pay. The host chooses for everybody. Bots take `--heat=0` to `3`, `./bake/tests.sh heat` checks it |
| `content/book.gd` | the field book: pages, counts and rewards |
| `content/stall.gd` | Tick's stall: stock, prices, buying, selling and swapping |
| `content/station.gd` | story map, squad, stash, dialogue and mission results |
| `content/` | also rats, bosses, guns, traps, elements, Instincts and maps |
| `bake/` | Python and web pages that draw all pictures from the concept |
| `sfx.py` | makes the first sounds |
| `sound/sfx.mjs` | makes the sounds of the guns, the bosses and the endings (`node bake/sound/sfx.mjs`) |
| `sound/music.mjs` | composes the music: the station, five districts, eight bosses. Not in git, `build.sh` makes what is missing |

Fonts: Saira Condensed and Saira Stencil One, SIL Open Font License (`fonts/OFL.txt`).
