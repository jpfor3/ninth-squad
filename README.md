# Ninth Squad

Armed cats, a drowned city, and something below it. A top-down action game for phones in landscape, made with Godot 4.8.

**[Play in the browser](https://jpfor3.github.io/ninth-squad/)** (the first load is about 33 MB)

- **Story:** 36 missions in six chapters. Each of the seven cats also has three side jobs that end with a gun only that cat can use. They unlock seven cats, guns, traps, spells and armour. A field book keeps count of every rat, boss and armour set.
- **The Long Watch:** long endless waves with a boss every five, ten ranks, a choice of streets after each boss, a daily Night Order and a new rule every week. The run is saved between waves.
- A computer-controlled cat fights beside you. The game saves in your browser or in the app.

## Controls

| | Touch | Keyboard and mouse |
|---|---|---|
| Move | left thumb | W, A, S, D |
| Fire | hold the gun, drag to aim | hold the mouse button |
| Dash | arrow button | Space |
| Trap | tap to set, drag to throw | E, or right button to throw |
| Ultimate, spell | their buttons | Q, F |

## On an iPhone

**Quickest:** open the link above in Safari, then Share > Add to Home Screen. It starts full screen like an app.

**As an app:** the app file is not updated with every change, the web version always is. To use it, download `NinthSquad-unsigned.ipa` from the [release](https://github.com/jpfor3/ninth-squad/releases/tag/ios-latest). iPhones only accept signed apps, so sign it with your own Apple ID, for example with [Sideloadly](https://sideloadly.io) or [AltStore](https://altstore.io). With a free Apple ID the app runs for 7 days, then you install it again.

**With Xcode:** run `mkdir -p dist/ios && ./game/gd.sh --headless --export-release iOS ../dist/ios/NinthSquad.ipa`, open `dist/ios/NinthSquad.xcodeproj`, pick your team under Signing & Capabilities, and press Run.

## Working on it

`game/gd.sh` expects Godot at `tools/Godot.app`, with an empty file `tools/_sc_` beside it and the export templates in `tools/editor_data/export_templates/4.8.stable`. [The workflow](.github/workflows/ios.yml) shows every step. More about the code is in [game/README.md](game/README.md).

The website is the `gh-pages` branch. The fonts are Saira Condensed and Saira Stencil One, under the SIL Open Font License (`game/fonts/OFL.txt`).
