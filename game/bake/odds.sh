#!/bin/bash
# how often bots win a mission and how long it takes, over many seeds: [N=3] [LIMIT=60] ./bake/odds.sh "3-5 6-1 flint-3" ["1 2 3"]; other variables as in missions.sh
# wins are given with the health the squad has left; timeouts are runs of more than ten minutes
cd "$(dirname "$0")/.."; S=${2:-$(seq 1 20)}; O=bake/new/odds; mkdir -p $O; export O
one(){ case $1 in [0-9]*) a=--mission=$1;; *) a=--job=$1;; esac; ./gd.sh --headless --fixed-fps 25 -- --sim $a --seed=$2 ${WITH:+--with=$WITH} ${ARGS} > $O/$1_$2.log 2>&1 & p=$!; (sleep ${LIMIT:-60}; kill $p 2>/dev/null) > /dev/null 2>&1 & w=$!; wait $p; pkill -P $w 2>/dev/null; kill $w 2>/dev/null; }
export -f one; for m in $1; do rm -f $O/${m}_*.log; for s in $S; do echo "$m $s"; done; done | xargs -P ${N:-3} -L1 bash -c 'one $0 $1' 2>/dev/null
for m in $1; do for f in $O/${m}_*.log; do
	awk '/^mission .* ok/{split($0,q,"hp=\\["); hp=q[2]} /^END/{print ($3=="over" ? "L" : "W"), substr($4,3), hp; d=1; exit} /^LOST mission/{split($5,q,"s"); print "L", q[1]; d=1; exit} /TIMEOUT/{print "T"; d=1; exit} /SCRIPT ERROR/{print "E"} END{if(!d) print "X"}' $f; done | awk -v m=$m '
	$1=="W"{w++; t+=$2; h=0; for(i=3;i<=NF;i++){gsub(/[^0-9]/,"",$i); h+=$i}; hs+=h; n++} $1=="L"{l++; u+=$2; n++} $1=="T"||$1=="X"{o++; n++} $1=="E"{e++}
	END{printf "%-10s won %d of %d (%d%%), %.0f s when won with %.0f health left, %.0f s when lost, timeouts %d, errors %d\n", m, w, n, 100*w/n, w?t/w:0, w?hs/w:0, l?u/l:0, o, e}'; done
