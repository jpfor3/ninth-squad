# sums up the lines of duo.gd, see duo.sh
import sys
rows = [l.split()[1:] for l in sys.stdin]; by = {}
for r in rows: by.setdefault(r[0], []).append([float(x) for x in r[3:]])
def line(name, v):
    n = len(v); m = [sum(x[i] for x in v) / n for i in range(len(v[0]))]
    print(f"{name:<12} n={n:<4} won {100*m[0]:5.1f}%  {m[1]:5.0f} s  health {m[2]:.2f}  downs partner {m[3]:.2f} leader {m[4]:.2f}  waves {m[5]:5.2f}  acid {m[6]:.2f} fuse {m[7]:.2f} stuck {m[8]:.2f}  front {100*sum(x[9] for x in v)/max(1,sum(x[10] for x in v)):4.1f}%  cart {m[11]:.2f}  outside {m[12]:.1f}")
if len(sys.argv) < 2 or sys.argv[1] != "sum":
    for k in by: line(k, by[k])
line("ALL", [x for v in by.values() for x in v])
