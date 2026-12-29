# compares the marks in the logs of one run together: python3 bake/team.py FOLDER NAME
import glob, re, sys
logs = [open(f, errors="replace").read() for f in sorted(glob.glob(sys.argv[1] + "/*.log"))]; name = sys.argv[2]
marks = [dict((int(a), b) for a, b in re.findall(r"^MARK (\d+) (\d+)", t, re.M)) for t in logs]; n = d = 0; first = ""
for i, m in enumerate(marks[1:], 1):
    for t in m:
        if t in marks[0]:
            n += 1
            if m[t] != marks[0][t]: d += 1; first = first or f"first at tick {t} on device {i}"
err = sorted({l for t in logs for l in t.splitlines() if "SCRIPT ERROR" in l or l.startswith("ERROR") and "p_points.size" not in l and "resources still" not in l or "previously freed" in l or l.startswith("DIFFERENT")})
end = [re.findall(r"^END (.*)", t, re.M) for t in logs]; print(f"{name}: {len(logs)} devices, {n} marks compared, {d} different {first}", "| " + (end[0][-1][:150] if end[0] else "HOST DID NOT FINISH"))
for i, e in enumerate(end):
    if not e: print(f"   device {i} has no end")
for e in err[:4]: print("   ", e)
sys.exit(1 if d or err or not end[0] else 0)
