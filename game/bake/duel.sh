#!/bin/bash
# duel.sh <out> <seeds> [parallel] [args]: every cat with every other, both ways round
cd "$(dirname "$0")/.."; export O=bake/new/$1 A="$4"; mkdir -p $O
one(){ [ -f $O/$1_$2_$3.log ] && return; timeout 400 nice -n 10 ./gd.sh --headless --fixed-fps 25 -- --sim --hero=$1 --team=$1,$2 --seed=$3 --from=${FROM:-7} --until=${UNTIL:-25} $A > $O/$1_$2_$3.log 2>&1; }
export -f one; H="rook boulder sonjimon ash sable flint vesper"; for s in $2; do for a in $H; do for b in $H; do [ $a = $b ] || echo $a $b $s; done; done; done | xargs -P ${3:-14} -L1 bash -c 'one $0 $1 $2'
