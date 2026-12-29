#!/bin/bash
# how hard is it for 2, 3 and 4 cats: ./bake/balance.sh ["2 3 4"] [seeds] [save 0-4] [until]. One cat is driven like a player, the others are the game's bots. N=3 at a time
cd "$(dirname "$0")/.."; O=bake/new/balance; mkdir -p $O; export O SAVE=${3:-0} UNTIL=${4:-30} FROM=${FROM:-0}
one(){ perl -e 'alarm shift; exec @ARGV' "${LIMIT:-240}" ./gd.sh --headless --fixed-fps 5 -- --balance=$1 --seed=$2 --save=$SAVE --until=$UNTIL --wave=$FROM > $O/$1_$2.log 2>&1 < /dev/null; }
export -f one; rm -f $O/*.log; for s in $(seq ${2:-20}); do for n in ${1:-2 3 4}; do echo $n $s; done; done | xargs -P ${N:-3} -L1 bash -c 'one $0 $1'
python3 - <<'PY'
import glob, re, statistics as st
for n in "234":
    end = []; w = {}; bad = 0
    for f in sorted(glob.glob(f"bake/new/balance/{n}_*.log")):
        t = open(f, errors="replace").read(); e = re.findall(r"^END wave (\d+) cleared (\d+)", t, re.M); bad += not e or "SCRIPT ERROR" in t
        if e: end.append(int(e[-1][1]))
        for q in re.findall(r"^W (\d+) t=([\d.]+) hurt=([\d.]+) downs=(\d+) most=(\d+) boss=([-\d.]+) up=(\d+) scrap=(\d+)", t, re.M): w.setdefault(int(q[0]), []).append([float(x) for x in q[1:]])
    if not end: continue
    r = [x for k in w for x in w[k]]; b = [x[4] for k in w for x in w[k] if x[4] > 0]
    print(f"{n} cats, {len(end)} runs: waves cleared median {st.median(end)}, mean {st.mean(end):.1f}, from {min(end)} to {max(end)}; boss {st.mean(b):.1f} s; " + (f"{bad} BROKEN" if bad else ""))
    for a, z in [(1, 4), (5, 9), (10, 14), (15, 19), (20, 24), (25, 30)]:
        x = [v for k in w if a <= k <= z for v in w[k]]
        if x: m = lambda i: st.mean(v[i] for v in x); y = [v[4] for v in x if v[4] > 0]; print(f"    waves {a}-{z}: {m(0):5.1f} s, health lost per cat {m(1):4.2f}, falls per wave {m(2):4.2f}, most rats {m(3):4.1f}, upgrades {m(5):4.1f}, boss {st.mean(y) if y else 0:5.1f} s ({len(x)} waves)")
PY
