"""python3 bake/pack_guests.py -> art/pack_guests.*: the bosses and rats of the endless mode that came later, drawn in concept/art/guests.py.
Uses the pencils and the walk of detail.py. SHEET=1 also writes bake/new/guests.png on a grey ground to look at."""
import json, os, subprocess, sys
H = os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode = True; sys.path.insert(0, H + "/../../concept/art")
src = open(H + "/detail.py").read(); D = {"__file__": H + "/detail.py", "__name__": "detail"}
exec(src[:src.index("# ---------------------------------------------------------------- one picture")], D)
exec(next(l for l in src.splitlines() if l.startswith("def edge")), D)
import guests as G
S, add, poses, draw, C, M = (D[k] for k in ("S", "add", "poses", "draw", "C", "M")); S.clear()
G.sway, G.br = lambda far, reach=9, lift=7: C.sway(far, reach, lift), lambda k=1.5: C.breath(k)      # the walk comes from detail.py
rat = D["rat"]; PH = D["PH"]
def pose(n, f, *box): PH[0] = None; add(n, *box, draw(f))
# ---------------------------------------------------------------- bosses: <kind>_1 stands, _w0.. walk, others are poses
box = (134, 146, 64, 138, .86, 84, 150)
poses("piper", lambda: draw(G.piper), *box); pose("piper_play", lambda: G.piper("play"), 166, 146, 96, 138, .86, 84, 150); pose("piper_lost", lambda: G.piper("lost"), 156, 116, 88, 108, .86, 84, 150)
box = (126, 136, 66, 124, .74, 86, 150)
poses("diver", lambda: draw(G.diver), *box); pose("diver_throw", lambda: G.diver("throw"), *box); pose("diver_open", lambda: G.diver("open"), 126, 112, 66, 100, .74, 86, 150)
pose("diver_anchor", G.anchor, 56, 64, 28, 9, .74, 0, 0); pose("pump_1", G.pump, 78, 76, 39, 70, .62, 65, 150); pose("pump_0", lambda: G.pump(True), 78, 60, 39, 54, .62, 65, 150)
for i, n in enumerate(("lamps", "lamps_b")):
    poses(n, lambda: draw(G.lampfig, i), 108, 142, 62, 132, .74, 84, 150); pose(n + "_run", lambda: G.lampfig(i, "run"), 160, 124, 106, 114, .74, 84, 150); pose(n + "_dark", lambda: G.lampfig(i, "dark"), 156, 112, 98, 100, .74, 84, 150)
# ---------------------------------------------------------------- rats
import mobs2 as M2
for k in ("drummer", "umbrella", "umbrella_shut", "glider"): setattr(M, k, getattr(G, k))
M.netter = M2.netter
for k, n, sc, w, h, ax, ay, ox in (("tunneler", "digger", .33, 66, 62, 32, 54, 78), ("drummer", "drummer", .35, 66, 66, 32, 59, 78), ("netter", "netter", .33, 68, 58, 28, 51, 74), ("glider", "glider", .36, 84, 66, 42, 58, 80), ("umbrella", "umbrella", .35, 72, 64, 40, 57, 82), ("umbrella_shut", "umbrella_shut", .35, 66, 64, 32, 57, 82)):
    poses(n, rat(k), w, h, ax, ay, sc, ox, 148)
# ---------------------------------------------------------------- one picture
Z = 3; W = 1360; x = y = row = 0; man = {}; body = ""
for n, w, h, ax, ay, c in sorted(S, key=lambda q: -q[2]):
    if x + w + 2 > W: x = 0; y += row + 2; row = 0
    man[n] = [x*Z, y*Z, w*Z, h*Z, ax, ay]; body += f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="{-ax} {-ay} {w} {h}">{c}</svg>'; x += w + 2; row = max(row, h)
HT = y + row + 2; W = W if y else x
def page(bg): open(H + "/pack_guests.html", "w").write(f'<!DOCTYPE html><body style="margin:0;background:{bg};overflow:hidden"><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{HT}" viewBox="0 0 {W} {HT}" style="display:block"><defs>{D["edge"]("fig", .5, .7)}{D["edge"]("gun", .5, .4)}</defs>{body}</svg>')
def shoot(out, name, k, *more): r = subprocess.run(["node", "../../concept/shoot.mjs", "file://" + H + "/pack_guests.html", out, str(W), str(HT), str(k), *more, "wait:1200", "shot:" + name], cwd=H, capture_output=True, text=True); print(r.stderr[:300])
if os.environ.get("SHEET"): page("#4b5557"); shoot("new/", "guests", 1)
page("transparent"); shoot("../art/", "pack_guests", 3, "clear:"); json.dump(man, open(H + "/../art/pack_guests.json", "w")); print(W, HT, len(man)); os.remove(H + "/pack_guests.html")
