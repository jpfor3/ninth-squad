#!/bin/bash
# lets bots fight one boss of the endless mode and prints how often they win and how long it takes, 3 at a time:
# [N=3] [W=10] [CATS="rook ash"] [ARGS=--rank=4] ./bake/bosses.sh ["piper conductor"] ["seeds"]
cd "$(dirname "$0")/.."; W=${W:-10}; B=${1:-foreman colossus brood king conductor $(grep -o '^const KINDS.*' content/bosses.gd | sed 's/.*"conductor"//' | tr -d '",]')}; S=${2:-1 2 3 4 5 6}; H=${CATS:-rook boulder ash sable}; export W ARGS; mkdir -p bake/new/b; rm -f bake/new/b/*.log
one(){ ./gd.sh --headless --fixed-fps 25 -- --sim --from=$W --until=$W --boss=$1 --hero=$2 --seed=$3 $ARGS > bake/new/b/$1_$2_$3.log 2>&1 & p=$!; (sleep ${LIMIT:-40}; kill $p 2>/dev/null) & w=$!; wait $p; pkill -P $w 2>/dev/null; kill $w 2>/dev/null; }
export -f one; for b in $B; do for h in $H; do for s in $S; do echo "$b $h $s"; done; done; done | xargs -P ${N:-3} -L1 bash -c 'one $0 $1 $2' 2>/dev/null
for b in $B; do cat bake/new/b/${b}_*.log | awk -v b=$b '/^wave .* ok/{split($4,a,"[=s]"); w++; t+=a[2]} /^LOST/{l++; hp=$NF; split($6,q,"s"); u+=q[1]} /TIMEOUT/{o++} /SCRIPT ERROR/{e++} END{printf "%-10s won %d of %d, %.0f s when won, %.0f s when lost, timeouts %d, errors %d\n", b, w, w+l+o, w?t/w:0, l?u/l:0, o, e}'; done
