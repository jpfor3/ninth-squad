"""python3 bake/pack_night.py -> art/pack_night.*: what chapter six needs: the sleepwalker (with his walk) and the collar with the little lamp.
Pencils of concept/art/mobs.py and items.py, the walk of detail.py. SHEET=1 also writes bake/new/night.png on a grey ground to look at."""
import json, os, subprocess, sys
H = os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode = True; sys.path.insert(0, H + "/../../concept/art")
import items as I
from items import at, sh, ln, fl, dot, tube, cut, PG, STEEL, GUN, BRASS, HIDE
src = open(H + "/detail.py").read(); D = {"__file__": H + "/detail.py", "__name__": "detail"}
exec(src[:src.index("# ---------------------------------------------------------------- one picture")], D)
exec(next(l for l in src.splitlines() if l.startswith("def edge")), D)
S, poses, M = D["S"], D["poses"], D["M"]; S.clear(); rat = D["rat"]
def sleeper():
    """a long nightshirt with stripes, a nightcap, eyes shut, both paws out in front"""
    c, W, N = M.TAN, ("#a9bcc4", "#74868f", "#dfeaec"), ("#5a6fa0", "#3a4870", "#8ea4d2")
    o = M.tail([(96, 120), (128, 136), (124, 96), (152, 104)], 9)
    o += M.limb("M72 118L60 130L58 136", 11, (c[1],) * 3) + M.foot(58, 146, M.PINK, .9)
    o += M.limb("M72 82L50 88L30 82", 10, (W[1],) * 3) + M.hand(25, 81, M.PINK, .85, 6)
    o += M.shp("M58 74L94 70L104 98L114 132L98 128L88 135L76 128L62 134L50 129L56 100Z", W, "M50 129L56 100L58 74L67 73L68 104L84 118L112 118L114 132L98 128L88 135L76 128L62 134Z", "M84 71L94 70L104 98L107 112L94 98Z")
    o += "".join(M.ln(d, N[0], 2.6) for d in ("M58 88L100 84", "M56 100L105 97", "M54 112L109 110", "M52 123L112 122")) + M.ln("M76 73L78 96", W[1], 1.6) + M.ci(76, 81, 1.8, N[1]) + M.ci(77, 90, 1.8, N[1])
    o += M.limb("M92 118L100 129L97 136", 11, c) + M.foot(96, 146, M.PINK, .95)
    shut = M.f("M-21 -3L-15 -10L5 -13L5 0L-9 5Z", c[1]) + M.ln("M-19 -2C-12 4 -4 3 4 -3", M.K, 2.8) + M.ln("M-31 -4C-28 -1 -25 -1 -22 -2", M.K, 2.4) + M.ln("M-14 3L-16 7M-7 4L-7 8M-1 2L1 6", M.K, 1.5)
    cap = M.shp("M-23 -9C-22 -28 -8 -38 8 -38C30 -42 50 -30 56 -8L48 -4C42 -16 34 -20 27 -20L30 -3L10 -13Z", N, "M-23 -9C-22 -28 -8 -38 0 -38C-10 -30 -12 -20 -11 -10ZM27 -20C34 -20 42 -16 48 -4L56 -8C50 -20 40 -26 28 -28Z", "M8 -38C30 -42 50 -30 56 -8C46 -28 30 -34 6 -33Z") + M.shp("M-25 -10L8 -16L31 -5L30 3L9 -8L-25 -2Z", W, "M-25 -5L9 -11L30 0L30 3L9 -8L-25 -2Z", w=2.6) + M.ci(53, -1, 7, W[0], 2.6) + M.ci(55, -3, 2.6, W[2])
    o += M.g(74, 52, M.head(c, hat=cap, near=0, eye=shut), .82, 3)
    return o + M.limb("M90 80L70 90L44 86", 11, W) + M.hand(38, 85, M.PINK, .95, 4)
M.sleeper = sleeper; poses("sleeper", rat("sleeper"), 70, 62, 32, 53, .34, 78, 146)
@I.icon("collar_lamp")
def _():
    I.collar(HIDE, "#d99a2c")
    for r, a in ((46, .10), (36, .16)): I.OUT.append(f'<circle cx="80" cy="117" r="{r}" fill="#ffd56a" opacity="{a}" stroke="none"/>')
    tube("M80 74V84", 3, "#c3cdcb", 2.4)
    sh("M62 92Q80 74 98 92Z", GUN, o=3.4, s=4, h=2)
    g = "M62 94H98L102 132H58Z"; sh(g, ("#c9782a", "#ffc24a", "#fff2b8"), o=3.6, s=8, h=2.8)
    fl("M80 100C92 112 91 126 80 128C69 126 68 113 80 100Z", "#ff8a2a"); fl("M80 108C87 116 86 125 80 126C74 125 74 117 80 108Z", "#fffbe0")
    ln("M71 94L69 132M89 94L91 132", K := "#10171a", 3); sh("M54 131H106V142H54Z", GUN, o=3.4, s=3, h=2); I.ringlet(72, "#ffd876")
g = I.ICONS["collar_lamp"]; q = I.bounds(g); print("box", *map(round, q))
Z = 3; W = 740; x = y = row = 0; man = {}; body = ""
for n, w, h, ax, ay, c in S:
    if x + w + 2 > W: x = 0; y += row + 2; row = 0
    man[n] = [x*Z, y*Z, w*Z, h*Z, ax, ay]; body += f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="{-ax} {-ay} {w} {h}">{c}</svg>'; x += w + 2; row = max(row, h)
man["collar_lamp"] = [x*Z, 0, 192, 192, 0, 0]; body += f'<svg x="{x+1}" y="1" width="62" height="62" viewBox="0 0 160 160">{g}</svg>'; W = x + 66; HT = 66
def page(bg): open(H + "/pack_night.html", "w").write(f'<!DOCTYPE html><body style="margin:0;background:{bg};overflow:hidden"><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{HT}" viewBox="0 0 {W} {HT}" style="display:block"><defs>{D["edge"]("fig", .5, .7)}{D["edge"]("gun", .5, .4)}</defs>{body}</svg>')
def shoot(out, name, k, *more): r = subprocess.run(["node", "../../concept/shoot.mjs", "file://" + H + "/pack_night.html", out, str(W), str(HT), str(k), *more, "wait:1000", "shot:" + name], cwd=H, capture_output=True, text=True); print(r.stderr[:300])
if os.environ.get("SHEET"): page("#4b5557"); shoot("new/", "night", 2)
page("transparent"); shoot("../art/", "pack_night", 3, "clear:"); json.dump(man, open(H + "/../art/pack_night.json", "w")); print(W, HT, len(man)); os.remove(H + "/pack_night.html")
