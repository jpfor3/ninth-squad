#!/bin/bash
cd "$(dirname "$0")"; ./gd.sh --headless --export-release Web web/index.html 2>&1 | grep -A3 "SCRIPT\|Parse Error\|export" | head -20; ls -la web/index.pck web/index.wasm | awk '{print $5,$9}'

python3 - <<'PY'
f = "web/index.html"; s = open(f).read()
m = '<meta name="claude:search" content="Ninth Squad, a 2.5D top-down action game in landscape: armed cats against waves of rats. Play a story of 24 missions in four chapters or an endless mode, unlock six cats, collect armour sets, guns, traps and element spells, and fight four bosses. Wave shooter, horde survival, roguelite, cats vs rats.">'
if "claude:search" not in s: open(f, "w").write(s.replace("</title>", "</title>\n\t\t" + m, 1))
PY
