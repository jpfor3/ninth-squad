#!/bin/bash
# Players together, without phones: several copies of the game on this computer, connected by TCP, each driven as if a person pressed.
# ./bake/team.sh NAME "for all" "host" "guest 1" ["guest 2" "guest 3"]     one run, logs in bake/new/team/NAME/
# ./bake/team.sh                                                           all of the list below; ONLY="sleep kill" picks some
# Each copy compares nothing itself: the host counts equal and different marks of the whole state (one a second), and this script compares the logs again.
cd "$(dirname "$0")/.."; PORT=${PORT:-8200}; BAD=0
run(){
	N=$1; ALL=$2; shift 2; O=bake/new/team/$N; rm -rf "$O"; mkdir -p "$O"; PORT=$((PORT + 1)); [ $PORT -gt 8260 ] && PORT=8201; P=""; i=0; K=$#
	for a in "$@"; do
		if [ $i = 0 ]; then W="--host=$PORT --players=$K"; else W="--join=$PORT"; sleep 0.7; fi
		perl -e 'alarm shift; exec @ARGV' "${LIMIT:-280}" ./gd.sh --headless -- $W --trace --drive=bot --speed=${SPEED:-6} --seed=$((i + 1)) $ALL $a > "$O/$i.log" 2>&1 < /dev/null & P="$P $!"; i=$((i + 1))
	done
	wait $P 2> /dev/null; python3 bake/team.py "$O" "$N" || BAD=$((BAD + 1))
}
if [ $# -gt 2 ]; then run "$@"; exit $BAD; fi
