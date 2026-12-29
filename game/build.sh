#!/bin/bash
cd "$(dirname "$0")"; OUT="${1:-web}"; mkdir -p "$OUT"; cp app.webmanifest "$OUT/"; cp fonts/SairaStencilOne-Regular.ttf "$OUT/load-title.ttf"; cp fonts/SairaCondensed-SemiBold.ttf "$OUT/load-text.ttf"
# the music is not in git (43 MB): a build composes the tracks that are not there yet
MISS=$(grep -o '^song\.[a-z_]*' bake/sound/music.mjs | cut -d. -f2 | while read -r n; do [ -f "sfx/music/$n.wav" ] || echo "$n"; done)
[ -z "$MISS" ] || { mkdir -p sfx/music; node bake/sound/music.mjs $MISS; ./gd.sh --headless --import > /dev/null 2>&1; }
BAD=$(./check.sh 2>&1 | grep "Parse Error\|SCRIPT ERROR" | head -5); [ -z "$BAD" ] || { echo "not built, a script is broken:"; echo "$BAD"; exit 1; }
./gd.sh --headless --export-pack More "$PWD/$OUT/index.more.pck" 2>&1 | grep -A3 "SCRIPT\|Parse Error\|ERROR" | head
./gd.sh --headless --export-release Web "$OUT/index.html" 2>&1 | grep -A3 "SCRIPT\|Parse Error\|export" | head -20; python3 - "$OUT" <<'PY'
import os, sys; o = sys.argv[1]; f = o + "/index.html"; s = open(f).read().replace("$MORE_SIZE", str(os.path.getsize(o + "/index.more.pck"))); open(f, "w").write(s)
PY
ls -la "$OUT/index.more.pck" "$OUT/index.pck" "$OUT/index.wasm" | awk '{print $5,$9}'

python3 - "$OUT" <<'PY'
import sys; f = sys.argv[1] + "/index.html"; s = open(f).read()
m = '<meta name="claude:search" content="Ninth Squad, a 2.5D top-down action game in landscape: armed cats against waves of rats. Play a story of 30 missions in five chapters or an endless mode, unlock seven cats, collect armour sets, guns, traps and element spells, and fight eight bosses. Wave shooter, horde survival, roguelite, cats vs rats.">'
if "claude:search" not in s: open(f, "w").write(s.replace("</title>", "</title>\n\t\t" + m, 1))
PY
python3 page/finish.py "$OUT"
