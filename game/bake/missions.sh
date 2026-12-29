#!/bin/bash
# plays missions with bots, 8 at a time (N=3 for fewer), 40 s limit each (LIMIT=200 on a busy machine): [N=3] [WITH=harpoon,turret,twin] [ROOMS=3 MEAL=soup,stew] ./bake/missions.sh [seed] [mission ...]
# a mission is 2-3 or a side job like rook-1; "jobs" stands for all 21 side jobs
cd "$(dirname "$0")/.."; SEED=${1:-1}; shift; L=${*:-$(for c in 1 2 3 4 5 6; do for m in 1 2 3 4 5 6; do echo $c-$m; done; done)}
J=$(for h in rook boulder sonjimon ash sable flint vesper; do for m in 1 2 3; do echo $h-$m; done; done); L=$(for x in $L; do [ $x = jobs ] && echo "$J" || echo $x; done)
one(){ case $1 in [0-9]*) a=--mission=$1;; *) a=--job=$1;; esac; ./gd.sh --headless --fixed-fps 25 -- --sim $a --seed=$2 ${WITH:+--with=$WITH} ${ROOMS:+--rooms=$ROOMS} ${MEAL:+--meal=$MEAL} > bake/m_$1.log 2>&1 & p=$!; (sleep ${LIMIT:-40}; kill $p 2>/dev/null) & w=$!; wait $p; kill $w 2>/dev/null; }
export -f one; echo $L | tr ' ' '\n' | xargs -P ${N:-8} -I{} bash -c "one {} $SEED" 2>/dev/null
for m in $L; do echo "$m: $(grep -h 'END\|TIMEOUT\|LOST' bake/m_$m.log | cut -c1-110 | tr '\n' ' ') $(grep -h -A1 'SCRIPT ERROR' bake/m_$m.log | cut -c1-150 | sort | uniq -c | sort -rn | head -3)"; done
