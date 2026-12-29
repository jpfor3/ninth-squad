#!/bin/bash
# plays missions with bots, 8 at a time, 40 s limit each: [WITH=harpoon,turret,twin] ./bake/missions.sh [seed] [mission ...]
cd "$(dirname "$0")/.."; SEED=${1:-1}; shift; L=${*:-$(for c in 1 2 3 4 5; do for m in 1 2 3 4 5 6; do echo $c-$m; done; done)}
one(){ ./gd.sh --headless --fixed-fps 25 -- --sim --mission=$1 --seed=$2 ${WITH:+--with=$WITH} > bake/m_$1.log 2>&1 & p=$!; (sleep 40; kill $p 2>/dev/null) & w=$!; wait $p; kill $w 2>/dev/null; }
export -f one; echo $L | tr ' ' '\n' | xargs -P 8 -I{} bash -c "one {} $SEED" 2>/dev/null
for m in $L; do echo "$m: $(grep -h 'END\|TIMEOUT\|LOST' bake/m_$m.log | cut -c1-110 | tr '\n' ' ') $(grep -h -A1 'SCRIPT ERROR' bake/m_$m.log | cut -c1-150 | sort | uniq -c | sort -rn | head -3)"; done
