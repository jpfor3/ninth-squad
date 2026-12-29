#!/bin/bash
# Players together, without phones: several copies of the game on this computer, connected by TCP, each driven as if a person pressed.
# ./bake/team.sh NAME "for all" "host" "guest 1" ["guest 2" "guest 3"]     one run, logs in bake/new/team/NAME/
# ./bake/team.sh                                                           all of the list below; ONLY="sleep kill" picks some
# A guest called "ghost" is a small script that only sends hands (so four can play with three copies of the game); "ghost bad" also sends broken messages.
# Each copy compares nothing itself: the host counts equal and different marks of the whole state (one a second), and this script compares the logs again.
cd "$(dirname "$0")/.."; PORT=${PORT:-8200}; BAD=0
run(){
	N=$1; ALL=$2; shift 2; O=bake/new/team/$N; rm -rf "$O"; mkdir -p "$O"; PORT=$((PORT + 1)); [ $PORT -gt 8260 ] && PORT=8201; P=""; i=0; K=$#
	for a in "$@"; do
		if [ $i = 0 ]; then W="--host=$PORT --players=${PLAYERS:-$K}"; else W="--join=$PORT"; for t in $(seq 100); do grep -q "HOST true\|ERROR" "$O/0.log" 2> /dev/null && break; sleep 0.3; done; sleep 0.3; fi
		case "$a" in ghost*) python3 bake/team_ghost.py $PORT ${a#ghost} > "$O/ghost$i.txt" 2>&1 & P="$P $!"; i=$((i + 1)); continue;; esac
		perl -e 'alarm shift; exec @ARGV' "${LIMIT:-280}" ./gd.sh --headless -- $W --trace --drive=bot --speed=${SPEED:-6} --seed=$((i + 1)) $ALL $a > "$O/$i.log" 2>&1 < /dev/null & P="$P $!"; i=$((i + 1))
	done
	wait $P 2> /dev/null; python3 bake/team.py "$O" "$N" || BAD=$((BAD + 1))
}
if [ $# -gt 2 ]; then run "$@"; exit $BAD; fi
./check.sh 2>&1 | grep -q "Parse Error\|SCRIPT ERROR" && { echo "a script is broken, see ./check.sh"; exit 1; }
H=(rook boulder sonjimon ash sable flint vesper); OWN=(last_word eleven_days slow_sunday night_shift house_call number_nine cold_case); G=(shotgun launcher pistols smg nailer sprayer railgun harpoon siren); T=(snap glue nails cheese shock saw cage turret); E=(fire frost storm venom gravity light)
W=(tip pay shells hoard supply); R=(digger umbrella drummer netter glider); B=(foreman colossus brood king conductor piper diver lamps); F=(60 37 90 25 120 50 31); V=(844x390 667x375 1024x768)
want(){ [ -z "$ONLY" ] && return 0; for w in $ONLY; do case "$1" in $w*) return 0;; esac; done; return 1; }
hero(){ echo "--hero=${H[$(($1 % 7))]} --save=$(($2 % 5)) --fps=${F[$(($2 % 7))]} --view=${V[$(($2 % 3))]}"; }
# every boss, two waves with it; guns, traps, cores and spells go round
for i in 0 1 2 3 4 5 6 7; do want boss && run boss_${B[$i]} "--wave=$((5 + 5 * (i % 4))) --until=$((6 + 5 * (i % 4))) --boss=${B[$i]} --god --trap=${T[$i]} --core=${E[$((i % 6))]} --spell=${E[$(((i + 1) % 6))]}" "$(hero $i $i) --gun=${G[$i]}" "$(hero $((i + 2)) $((i + 1))) --gun=${G[$(((i + 3) % 9))]} --warm=300" "$(hero $((i + 4)) $((i + 3))) --drive=random"; done
# every street, four waves, with four cats; one of them only sends hands
for i in 0 1 2 3 4; do want street && run street_$i "--wave=$((1 + 5 * i)) --until=$((4 + 5 * i)) --event=${W[$i]} --rat=${R[$i]} --trap=${T[$((7 - i))]} --core=${E[$((5 - i))]} --spell=${E[$i]} $([ $i -gt 1 ] && echo --god)" "$(hero $i $((i + 2)))" "$(hero $((i + 1)) $i)" "$(hero $((i + 3)) $((i + 4))) --drive=random" "ghost"; done
# every gun a cat owns
for i in 0 1 2; do want gun && run gun_$i "--wave=8 --until=12 --god --core=${E[$((i * 2))]} --spell=${E[$((i * 2 + 1))]}" "--hero=${H[$i]} --save=4 --gun=${OWN[$i]}" "--hero=${H[$((i + 3))]} --save=3 --gun=${OWN[$((i + 3))]}" "--hero=${H[$(((i + 6) % 7))]} --save=2 --gun=${OWN[$(((i + 6) % 7))]}"; done
# whole runs from the first wave until everybody falls
for i in 0 1 2 3 4 5; do want whole && LIMIT=580 run whole_$i "--until=25" "$(hero $((i * 2)) $((i + 1)))" "$(hero $((i * 2 + 1)) $((i + 2)))$([ $((i % 3)) = 2 ] && echo ' --drive=random')" $([ $((i % 2)) = 1 ] && echo ghost); done
# a bad network, a phone that sleeps, one that is gone, one that comes back, one that is out of step, a player who sends rubbish
want jitter && for i in 1 2 3; do SPEED=2 run jitter_$i "--until=$((i + 2)) --wave=$i" "$(hero $i $i) --jitter=$((20 * i))" "$(hero $((i + 1)) $((i + 1))) --jitter=$((60 * i))" "$(hero $((i + 2)) $((i + 2))) --jitter=$((10 * i))"; done
want sleep && SPEED=2 run sleep "--until=5 --wave=3" "$(hero 0 2)" "$(hero 3 1) --sleep=300:7" "$(hero 6 3)"
want kill && for i in 1 2 3 4; do run kill_$i "--until=$((i + 5)) --wave=$((i + 2))" "$(hero $((i - 1)) 2) --run=$i" "$(hero $((i + 2)) $i) --kill=$((i * 260))" "$(hero $((i + 5)) 3)"; done
want late && for i in 1 2 3 4; do PLAYERS=2 SPEED=3 run late_$i "--until=$((i + 5)) --wave=$i" "$(hero $((i - 1)) 2) --patient --run=$i" "$(hero $((i + 2)) $i)" "$(hero $((i + 5)) 3) --late=$((12 + 4 * i))"; done
want late && for i in 1 2; do PLAYERS=2 SPEED=3 run late_bots_$i "--until=$((i + 5)) --wave=$i" "$(hero $i 2) --bots=2 --run=$i" "$(hero $((i + 3)) 1)" "$(hero $((i + 6)) 3) --late=$((9 + 6 * i))"; done
want back && for i in 1 2 3 4; do SPEED=3 run back_$i "--until=$((i + 6)) --wave=$((i + 2))" "$(hero $((i - 1)) 2) --run=$i" "$(hero $((i + 2)) $i) --back=$((i * 230))" "$(hero $((i + 5)) 3)"; done
want spoil && run spoil "--until=6 --wave=3" "$(hero 0 2)" "$(hero 3 1) --spoil=500" "$(hero 6 3)"
want rubbish && for i in 1 2 3; do run rubbish_$i "--until=6 --wave=$i --god" "$(hero $i $i)" "$(hero $((i + 1)) $((i + 1))) --drive=random" "ghost bad" "ghost bad"; done
echo "$BAD runs with something to look at"; exit $BAD
