#!/bin/bash
# How well does the bot partner do? ./bake/duo.sh "missions" [runs] [name=value ...]
# missions: 2-3, rook-1 (side job), w-12-ash (endless up to wave 12, Ash leads); "story", "jobs", "bosses" and "guards" stand for lists
# order=follow|hold|spot|attack  habit=careful|balanced|bold  ult=call  weak=0.7 (cats with less health, so that more is lost)  seed=1  mate=ash (the partner in missions)
# hold: stays where the wave begins. spot: stays in the circle or beside the thing to guard, as a player would say it. ROOT=path runs another copy of the game.
D="$(cd "$(dirname "$0")" && pwd)"; W="$1"; R=${2:-10}; shift 2; O="$D/new/duo_$$"; mkdir -p "$O"; T="t_duo_$$"; cd "${ROOT:-$D/..}"; cp "$D/duo.gd" $T.gd; A=""; S=1; for x in "$@"; do case $x in seed=*) S=${x#seed=};; *) A="$A --$x";; esac; done; export A O T
L=""; for x in $W; do case $x in story) x=$(for c in 1 2 3 4 5; do for m in 1 2 3 4 5 6; do echo $c-$m; done; done);; jobs) x=$(for h in rook boulder sonjimon ash sable flint vesper; do for m in 1 2 3; do echo $h-$m; done; done);; bosses) x="1-6 2-6 3-6 4-6 5-6";; guards) x="flint-3 vesper-3 2-3 1-4 1-5";; esac; L="$L $x"; done
one(){ case $1 in w-*) IFS=- read _ u h <<< "$1"; a="--until=$u --hero=${h:-rook}";; [0-9]*) a=--mission=$1;; *) a=--job=$1;; esac; perl -e 'alarm 200; exec @ARGV' ./gd.sh --headless --fixed-fps 25 --script $T.gd -- --sim $a --seed=$2 $A > "$O/$1.$2.log" 2>&1 < /dev/null; }
export -f one; for s in $(seq $S $((S+R-1))); do for x in $L; do echo $x $s; done; done | xargs -P ${N:-3} -L1 bash -c 'one $0 $1' 2>/dev/null; rm -f $T.gd $T.gd.uid
grep -h -A1 "SCRIPT ERROR" "$O"/*.log | sort | uniq -c | head -4; cat "$O"/*.log | grep "^ROW" | python3 "$D/duo.py" $Q; rm -rf "$O"
