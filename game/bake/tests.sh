#!/bin/bash
# runs the test scripts side by side: ./bake/tests.sh [names], default all. Logs land in bake/new/.
cd "$(dirname "$0")/.."; mkdir -p bake/new; L="${*:-menus save stall gear watch twist book crew skill line jobs own sound drill feel backup cats rooms streets bosses orders link meet wear chapter team heat ammo stakes sets arms perks beats king quirk kit power sheets light finds}"
one(){ ./gd.sh --headless $([ $1 = menus ] && echo "--fixed-fps 25") --resolution 844x390 --script "t_$1.gd" > "bake/new/t_$1.log" 2>&1 < /dev/null & p=$!; (sleep ${LIMIT:-100}; kill $p 2>/dev/null && echo "FAILED: stopped, too slow" >> "bake/new/t_$1.log") > /dev/null 2>&1 & w=$!; wait $p; pkill -P $w 2>/dev/null; kill $w 2>/dev/null; }
for x in $L; do cp "bake/test_$x.gd" "t_$x.gd"; one $x 2>/dev/null & done; wait
for x in $L; do rm -f "t_$x.gd" "t_$x.gd.uid"; echo "== $x"; grep -h "fine\|FAILED\|states\|all guns\|all heroes" "bake/new/t_$x.log" | cut -c1-260 | head -20; grep -h -A2 "SCRIPT ERROR" "bake/new/t_$x.log" | sort | uniq -c | head -6; done
