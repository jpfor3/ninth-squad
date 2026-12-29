import sys, statistics as st
d = {}
for l in sys.stdin: _, g, h, k, v, x = l.split(); d.setdefault((g, h), {}).setdefault(k, []).append((float(v), float(x)))
K = ["few", "crowd", "big", "last"]; f = lambda q, k, i=0: st.mean(v[i] for v in q[k]) if k in q else 0
def err(q, k): v = [a[0] for a in q[k]]; return st.stdev(v) / len(v) ** .5 / st.mean(v) * 100 if len(v) > 1 else 0
if sys.argv[1] == "common":
    m = {k: st.mean(f(q, k) for q in d.values()) or 1 for k in K}; print("%-10s" % "gun" + "".join("%16s" % k for k in K) + "   average   hurt in crowd")
    for (g, h), q in sorted(d.items(), key=lambda e: -sum(f(e[1], k) / m[k] for k in K)): print("%-10s" % g + "".join("%8.0f %+5.0f%% " % (f(q, k), 100 * (f(q, k) / m[k] - 1)) for k in K) + "   %+5.0f%%   %5.1f   (last: +-%.0f%%)" % (100 * (sum(f(q, k) / m[k] for k in K) / 4 - 1), f(q, "crowd", 1), err(q, "last")))
else:
    B = dict(last_word="shotgun", eleven_days="launcher", slow_sunday="harpoon", night_shift="smg", house_call="sprayer", number_nine="pistols", cold_case="railgun"); print("%-12s" % "own gun" + "".join("%8s" % k for k in K) + "   average   (last: +-)")
    for (g, h), q in d.items():
        if g in B: b = d[(B[g], h)]; r = [100 * (f(q, k) / f(b, k) - 1) if k in q and k in b else 0 for k in K]; print("%-12s" % g + "".join("%+7.0f%%" % x for x in r) + "   %+5.0f%%     %.0f%%   hurt in crowd %.1f > %.1f, rats beaten %.0f > %.0f" % (sum(r) / 4, (err(q, "last") ** 2 + err(b, "last") ** 2) ** .5 if "last" in q else 0, f(b, "crowd", 1), f(q, "crowd", 1), f(b, "last"), f(q, "last")))
