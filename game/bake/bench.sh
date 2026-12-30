#!/bin/bash
# How strong are the guns? ./bake/bench.sh common [runs]: the nine normal guns, all held by Rook. ./bake/bench.sh own [runs]: each special gun against its cat's normal gun.
# ADD=1 SEED=200 adds more runs to the last ones, KINDS=last ONLY="..." run a part.
# few, crowd, big: damage per second against 7 rats, 24 rats, one brute. last: rats beaten before the squad falls, so sleep, healing and pushing count too.
cd "$(dirname "$0")/.."; W=${1:-common}; R=${2:-12}; O=bake/new/bench; mkdir -p $O; [ -n "$ADD" ] || rm -f $O/*.log; cp bake/bench.gd t_bench.gd
one(){ ./gd.sh --headless --script t_bench.gd -- --guns=$1 --cat=$2 --kinds=$3 --runs=$R --seed=${SEED:-100} > $O/$1_$2_$3_$SEED.log 2>&1 < /dev/null & p=$!; (sleep 100; kill $p 2>/dev/null) & w=$!; wait $p; pkill -P $w 2>/dev/null; kill $w 2>/dev/null; }
export -f one; SEED=${SEED:-100}; export R O SEED
if [ "$W" = own ]; then L="${ONLY:-last_word,rook,shotgun eleven_days,boulder,launcher slow_sunday,sonjimon,harpoon night_shift,ash,smg house_call,sable,sprayer number_nine,flint,pistols cold_case,vesper,railgun}"
for x in $L; do IFS=, read a h b <<< "$x"; for g in $a $b; do for k in ${KINDS:-few,crowd,big last}; do echo $g $h $k; done; done; done
else for g in ${ONLY:-shotgun launcher pistols smg nailer sprayer railgun harpoon siren flare saws}; do for k in few,crowd,big last; do echo $g rook $k; done; done; fi | xargs -P ${P:-8} -L1 bash -c 'one $0 $1 $2' 2>/dev/null
rm -f t_bench.gd t_bench.gd.uid; grep -h -A1 "SCRIPT ERROR" $O/*.log | sort | uniq -c | head -4; cat $O/*.log | grep "^ROW" | python3 bake/bench.py $W
