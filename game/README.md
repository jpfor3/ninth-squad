# Ninth Squad, playable prototype

- `web/` is the finished browser game. Start it with `python3 -m http.server 8123` inside `web/`, then open http://localhost:8123.
- `./build.sh` exports the project to `web/`. `./check.sh` prints script errors.
- The loading screen is drawn by `bake/loader.py`, which writes `shell.html` (web) and `bake/still.html`; a screenshot of that is `splash.png`, the launch picture of the iPhone app.
- `bake/detail.sh` draws all cats, guns, rats, bosses, traps and street objects from `bake/detail.py` into `art/pack_detail.png`. The earlier, simpler pictures are in `bake/old/`.
- `./gd.sh` runs Godot 4.8 from `../tools` and keeps all its data inside this project. `./gd.sh -e` opens the editor.
- Two bots can play by themselves: `./gd.sh --headless --fixed-fps 60 -- --sim --hero=rook --seed=1 --until=5`.
- Test links: `#wave-7` starts at wave 7, `#shop-4` opens the workshop, add `-boulder` for the other cat. `#mission-2-3` starts a mission, `#station-3-1` opens the station with everything before it finished, `#result-2-3` shows a result. These links never save.
- `./bake/missions.sh` lets bots play all 24 missions, `./bake/missions.sh 5 2-4 3-1` plays two of them with seed 5.
- `bake/test_save.gd` checks saving, wearing armour and that every gun, trap and cat can be unlocked. Copy it next to `project.godot` and run it with `./gd.sh --headless --script`.

| File | What it holds |
|---|---|
| `main.gd` | waves, cats, bots, basic rats, damage, traps, drops, maps |
| `hud.gd` | screens, dials, touch, mouse and keys |
| `boss.gd` | The Foreman and the base for all bosses |
| `content/story.gd` | chapters, missions, dialogue, goals, unlocks |
| `content/save.gd` | heroes, armour sets, levels, stash, the save file |
| `content/station.gd` | story map, squad, dialogue and result screens |
| `content/` | also rats, bosses, guns, traps, elements, Instincts and maps |
| `bake/` | Python and web pages that draw all pictures from the concept |
| `sfx.py` | makes the sounds and the music loop |

Fonts: Saira Condensed and Saira Stencil One, SIL Open Font License (`fonts/OFL.txt`).
