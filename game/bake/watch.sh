#!/bin/bash
# plays the first waves of the Long Watch with each cat leading, 8 at a time (N=3 for fewer): [N=3] [CATS="rook ash"] ./bake/watch.sh [until] ["seeds"]
cd "$(dirname "$0")/.."; U=${1:-5}; S=${2:-1 2 3 4}; export U ARGS; # ARGS="--mode=week --shift=7"
 mkdir -p bake/new/w
one(){ ./gd.sh --headless --fixed-fps 25 -- --sim --until=$U --hero=$1 --seed=$2 $ARGS > bake/new/w/$1_$2.log 2>&1 & p=$!; (sleep ${LIMIT:-60}; kill $p 2>/dev/null) & w=$!; wait $p; kill $w 2>/dev/null; }
export -f one; for h in ${CATS:-rook boulder sonjimon ash sable flint vesper}; do for s in $S; do echo "$h $s"; done; done | xargs -P ${N:-8} -L1 bash -c 'one $0 $1' 2>/dev/null
for h in ${CATS:-rook boulder sonjimon ash sable flint vesper}; do echo "$h: $(for s in $S; do grep -ho 'wave [0-9]* ok\|LOST in wave [0-9]*' bake/new/w/${h}_$s.log | tail -1 | sed 's/LOST in wave/lost/;s/wave //'; done | tr '\n' ',')"; done; grep -h -A1 "SCRIPT ERROR" bake/new/w/*.log | sort | uniq -c | head -4
