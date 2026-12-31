"""python3 bake/pack_arms.py -> art/pack_arms.*: flare gun and saw thrower as icon (gun_X) and in the paw (hand_X), the blade in flight, fan and music box as icon and on the ground.
Pencils of concept/art/items.py (icons) and detail.py (paw, ground). bake/pack_wear.py takes the paw drawings from here for gloves and sleeves. SHEET=1 also writes bake/new/arms.png on grey."""
import json, os, subprocess, sys
H = os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode = True; sys.path.insert(0, H + "/../../concept/art")
import items as I
from items import at, sh, ln, fl, dot, tube, guard, rivets, PG, STEEL, GUN, RUB, BRASS, RED, CREAM, WOOD
src = open(H + "/detail.py").read(); D = {"__file__": H + "/detail.py", "__name__": "detail"}
exec(src[:src.index("# ---------------------------------------------------------------- one picture")], D)
exec(next(l for l in src.splitlines() if l.startswith("def edge")), D)
b, p, s, e, be, dark, T, hold, sleeve, GUNM, DST, OAK, draw, math, bolt = (D[k] for k in ("b", "p", "s", "e", "be", "dark", "T", "hold", "sleeve", "GUNM", "STEEL", "WOOD", "draw", "math", "bolt"))
E, R, K = I.E, I.R, I.K
ORA = ("#8a2f14", "#e8602a", "#ffa66a")
def teeth(x, y, a, r, n, rot=0):      # a saw blade: every tooth leans forward
    q = []
    for i in range(n):
        u = math.radians(rot + 360 / n * i); v = u + math.radians(360 / n * .72); q += [x + r * math.cos(u), y + r * math.sin(u), x + a * math.cos(v), y + a * math.sin(v)]
    return PG(*q)

# ---------------------------------------------------------------- in the paw: function, base scale, width, anchor
def h_flare():
    b("M-7 3L6 4L2 21L-9 19Z", OAK, 2.5, 2.4); b("M-12 -9H16V5H-8Z", GUNM, 3, 2.6); b("M12 -12H40V5H12Z", "#e8602a", 4, 2.6, lt="#ffa66a"); b("M38 -14H46V7H38Z", DST, 2, 2.4); e(46, -3.5, 2, 7, "#3a1712")
    p("M20 -12H25V5H20Z", "#f3e8cd"); s("M-9 -6H9", "#93a1a4", 1.2); b("M-14 -12L-8 -14L-6 -8L-11 -6Z", DST, 1, 1.8); sleeve(-3, 10); hold(-3, 10, 1); hold(24, 8, .85)
def h_saws():
    b("M-26 -4L-8 -7V7L-24 11Z", OAK, 3, 2.4); b("M-12 -9H24V6H-12Z", "#d99a2c", 4, 2.6, lt="#ffd267"); p("M0 -8H5L1 5H-4ZM9 -8H14L10 5H5Z", "#22292c"); b("M22 -3H44V3H22Z", GUNM, 1.5, 2.2)
    b(teeth(41, -5, 14, 10.5, 12), "#aab5b6", 2, 2, lt="#eef4f0"); be(41, -5, 5, c="#c8432a", t=1.5, lw=1.8)
    for x in (0, 5, 10): b(f"M{x} -17H{x+3.4}V-9H{x}Z", DST, 0, 1.6)
    sleeve(-6, 9); hold(-6, 9, 1); hold(20, 8, .85)
HAND = [("hand_flare", h_flare, .5, 58, 20), ("hand_saws", h_saws, .5, 66, 24)]
# ---------------------------------------------------------------- the rest

@I.icon("gun_flare")
def _():
    with at(64, 80, -20, 0.98):
        sh("M-36 4L-12 6L-18 44Q-30 49 -42 43Z", WOOD, s=7, inside=lambda: ln("M-33 14L-18 17M-35 23L-20 26M-37 32L-22 35", WOOD[0], 2)); guard("M-14 8Q-4 28 8 8")
        sh("M-52 -18L-38 -24L-32 -10L-44 -6Z", GUN, o=3, s=3, h=1.4)
        sh("M-42 -16H14V10H-32L-42 2Z", GUN, s=6); rivets("#c3cdcb", -28, -3, 4, -3)
        sh("M8 -22H54V12H8Z", ORA, s=8); fl("M20 -20h8v30h-8Z", CREAM[1]); sh("M50 -27H66V17H50Z", STEEL, s=5); sh(E(66, -5, 6, 21), RUB, o=2.8, s=0, h=0); fl(E(67, -5, 3, 13), "#ffcf4a")
        for x in (14, 28, 42): sh(R(x, 18, 10, 22, 2), RED, o=2.6, s=3, h=1.4); sh(R(x, 34, 10, 7, 1), BRASS, o=2.4, s=2, h=0)
        sh("M10 14H56V22H10Z", RUB, o=2.6, s=2, h=1.2)
        for d in ("M78 -20L88 -30", "M82 -4H95", "M78 11L87 20"): ln(d, K, 8); ln(d, "#ffcf4a", 3.6)
@I.icon("gun_saws")
def _():
    with at(74, 82, -20, 1.0):
        sh("M-34 -8L-64 0Q-72 6 -70 16L-66 28L-52 22L-30 10Z", WOOD, s=6); sh("M-30 8H-12L-17 38Q-28 42 -38 37Z", RUB, s=5); guard("M-14 10Q-4 26 6 10")
        for x in (-20, -8, 4): sh(R(x, -38, 8, 24, 2), STEEL, o=2.8, s=3, h=1.4)
        sh("M-26 -22H18V-14H-26Z", GUN, o=2.8, s=3, h=1.4)
        sh("M-38 -16H26L32 -10V6L26 12H-30L-38 4Z", BRASS, s=7)
        for x in (-18, -2, 14): fl(PG(x, -13, x + 7, -13, x + 1, 9, x - 6, 9), K)
        sh("M26 -6H74V6H26Z", GUN, s=4)
        sh(teeth(54, -8, 34, 26, 14), STEEL, s=7, h=2.4); sh(E(54, -8, 14), RED, o=3, s=4, h=1.8); dot(54, -8, 4.5, "#c3cdcb", 2.4); ln("M36 -20Q43 -28 53 -29", "#f1f6f4", 2.4)
        ln("M22 26Q36 36 54 34M34 40Q44 45 56 43", "#c9ccc4", 3.4)
@I.icon("trap_fan")
def _():
    sh("M46 134H98L106 148H38Z", GUN, s=5); sh("M66 110H78V136H66Z", STEEL, s=4)
    sh(E(72, 66, 50), RUB, s=6); fl(E(72, 66, 41), "#1c2629")
    for a in (20, 140, 260):
        with at(72, 66, a): sh("M0 -4C6 -20 20 -34 32 -26C38 -14 22 4 4 5Z", ("#2f7a74", "#5fc4b8", "#c4fff2"), o=3, s=4, h=2)
    for r in (16, 29, 41): ln(E(72, 66, r), K, 4.6); ln(E(72, 66, r), "#aab5b6", 2)
    sh(E(72, 66, 9), RED, o=3, s=3, h=1.6)
    for d in ("M128 40Q138 34 150 40", "M130 64H154", "M128 88Q138 94 150 88"): ln(d, K, 9); ln(d, "#d9fff8", 4.2)
@I.icon("trap_music")
def _():
    sh("M26 88L46 76H134L118 88Z", WOOD, s=3); sh("M26 88H118V138H26Z", ("#5a1f2c", "#a63a4c", "#e58a8e"), s=8); sh("M118 88L134 76V124L118 138Z", ("#3c1420", "#6e2534", "#a63a4c"), s=3)
    sh("M26 88L18 42L104 34L118 88Z", ("#5a1f2c", "#a63a4c", "#e58a8e"), s=7); fl("M36 80L30 51L96 45L106 80Z", "#f0dfb4")
    sh(R(40, 104, 64, 20, 3), BRASS, o=3, s=4, h=1.6)
    for x in range(48, 100, 8): ln(f"M{x} 107V121", "#8a5719", 2.4)
    tube("M134 104H146V88", 4, "#c3cdcb"); dot(146, 85, 6.5, "#d99a2c", 3)
    sh("M52 88Q52 66 68 64Q84 66 84 88Z", ("#7d766c", "#c3b8a6", "#efe6d2"), o=3, s=4, h=1.6); dot(55, 62, 7, "#c3b8a6", 3); dot(80, 62, 7, "#c3b8a6", 3); dot(63, 74, 2.4, K); dot(74, 74, 2.4, K); dot(68.5, 80, 2.6, "#e58a8e")
    for x, y in ((122, 56), (142, 34)): ln(f"M{x} {y}V{y-22}L{x+10} {y-18}", K, 8); dot(x - 4, y, 6, "#7ff5e6", 3); ln(f"M{x} {y}V{y-22}L{x+10} {y-18}", "#7ff5e6", 3.4)
def fan(f):
    e(0, 0, 15, 5.5, "#070b0c", op=.35); b("M-11 -4H11L14 3H-14Z", GUNM, 2.5, 2.4); b("M-3 -14H3V-3H-3Z", DST, 1.5, 2)
    be(0, -27, 16.5, c="#2b3539", t=3, lw=2.4); e(0, -27, 13, f="#1c2629")
    for a in (0, 120, 240):
        with T(0, -27, 1, a + f * 40): b("M0 -1C2 -7 7 -11 11 -8C13 -4 7 2 1 2Z", "#5fc4b8", 1.5, 1.6, lt="#c4fff2")
    for r in (6, 12.5): e(0, -27, r, f="none", st="#aab5b6", w=1.1)
    s("M-13 -27H13M0 -40V-14", "#aab5b6", 1); be(0, -27, 3.6, c="#c8432a", t=1, lw=1.6)
def music(f):
    e(1, 0, 21, 6.5, "#070b0c", op=.35); b("M-17 -14H17V1H-17Z", "#a63a4c", 3.5, 2.4, lt="#e58a8e"); b("M-17 -14L-20 -31L15 -34L17 -14Z", "#a63a4c", 3, 2.4, lt="#e58a8e"); p("M-14 -16.500L-16 -28L12 -30.500L14 -16.500Z", "#f0dfb4")
    b("M-11 -10H11V-3H-11Z", "#d99a2c", 1.5, 1.8, lt="#ffd876"); s("M-7 -9V-4M-3 -9V-4M1 -9V-4M5 -9V-4", "#8a5719", 1.2); s(f"M17 -7H22V{-12 if f else -2}", K, 4); s(f"M17 -7H22V{-12 if f else -2}", "#c3cdcb", 1.8)
    with T(0 if f else -3, -14, 1 if f else .8): b("M-6 0Q-6 -9 0 -10Q6 -9 6 0Z", "#c3b8a6", 2, 1.8, lt="#efe6d2"); be(-4, -11, 2.8, c="#c3b8a6", t=1, lw=1.5); be(4, -11, 2.8, c="#c3b8a6", t=1, lw=1.5); e(-1, -6, 1, f=K); e(3, -6, 1, f=K); e(2, -3.4, 1.2, f="#e58a8e")
def blade(): b(teeth(0, 0, 11, 8, 12), "#aab5b6", 2, 2, lt="#eef4f0"); be(0, 0, 4, c="#c8432a", t=1.2, lw=1.6); s("M-6 -4Q-3 -7 1 -7.500", "#ffffff", 1.2)
O = [(f"t_fan_{i}", lambda i=i: fan(i), 40, 52, 20, 46) for i in range(3)] + [(f"t_music_{i}", lambda i=i: music(i), 52, 46, 25, 38) for i in (0, 1)] + [("t_blade", blade, 28, 28, 14, 14)]
def main():
    man = {}; body = ""; x = 0
    for i, n in enumerate(("gun_flare", "gun_saws", "trap_fan", "trap_music")):
        g = I.ICONS[n]; q = I.bounds(g); print(n, *map(round, q), "" if min(q) >= 1 and max(q) <= 159 else "OUT OF BOX")
        man[n] = [i*66*3, 0, 192, 192, 0, 0]; body += f'<svg x="{i*66+1}" y="1" width="62" height="62" viewBox="0 0 160 160">{g}</svg>'
    for n, f, k, w, ax in HAND:
        man[n] = [x*3, 66*3, w*3, 126, ax, 21]; body += f'<svg x="{x}" y="66" width="{w}" height="42" viewBox="{-ax} -21 {w} 42"><g filter="url(#gun)"><g transform="scale({k}) translate(0 -2)">{draw(f)}</g></g></svg>'; x += w + 2
    x = 0
    for n, f, w, h, ax, ay in O: man[n] = [x*3, 110*3, w*3, h*3, ax, ay]; body += f'<svg x="{x}" y="110" width="{w}" height="{h}" viewBox="{-ax} {-ay} {w} {h}">{draw(f)}</svg>'; x += w + 2
    W, HT = 264, 164
    def page(bg): open(H + "/pack_arms.html", "w").write(f'<!DOCTYPE html><body style="margin:0;background:{bg};overflow:hidden"><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{HT}" style="display:block"><defs>{D["edge"]("gun", .5, .4)}</defs>{body}</svg>')
    def shoot(out, name, *more): r = subprocess.run(["node", "../../concept/shoot.mjs", "file://" + H + "/pack_arms.html", out, str(W), str(HT), "3", *more, "wait:900", "shot:" + name], cwd=H, capture_output=True, text=True); print(r.stderr[:300])
    if os.environ.get("SHEET"): page("#4b5557"); shoot("new/", "arms")
    page("transparent"); shoot("../art/", "pack_arms", "clear:"); json.dump(man, open(H + "/../art/pack_arms.json", "w")); os.remove(H + "/pack_arms.html"); print(W*3, HT*3, "right edge", x)
if __name__ == "__main__": main()
