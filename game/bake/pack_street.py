"""python3 bake/pack_street.py -> art/pack_street.*: what reacts on the streets (content/scene.gd): fuel barrels, levers, the freight train, puddles, gates, floor spikes.
Same pencils, outline and light as the objects in detail.py."""
import json, os, random, subprocess, sys
H = os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode = True; sys.path.insert(0, H + "/../../concept/art")
src = open(H + "/detail.py").read(); D = {"__file__": H + "/detail.py", "__name__": "detail"}
exec(src[:src.index("# ---------------------------------------------------------------- one picture")], D)      # its pencils and objects, nothing is written
b, p, s, e, be, dark, lite, T, K, GUNM, STEEL, draw, math, bolt, box, rust, wheel, bwheels = (D[k] for k in ("b", "p", "s", "e", "be", "dark", "lite", "T", "K", "GUNM", "STEEL", "draw", "math", "bolt", "box", "rust", "wheel", "bwheels"))
rn = random.Random(3)
def glow(x, y, r, c, k=.16): [e(x, y, r*q, f=c, op=k) for q in (1, .72, .46)]
def twice(d, c, w): s(d, K, w + 2.6); s(d, c, w)

# ---------------------------------------------------------------- fuel barrel: red with a flame, not like the brown barrels that only stand around
def keg(lit):
    c, dk = ("#e2492c", "#8e2217") if not lit else ("#ff6a34", "#b53016")
    if lit: glow(0, -20, 24, "#ff8a3c", .13)
    b("M-14 -34V-5Q0 6 14 -5V-34Z", dk, 6, 2.6, lt=c); p("M-10.500 -30V-4.500Q-7 -1.500 -3 -.8V-28Z", c, .95)
    b("M-14 -25Q0 -15 14 -25V-10Q0 0 -14 -10Z", "#ffcf4a", 0, 1.8, lt="#fff0b0")
    p("M.5 -20.500C6 -15 7 -12 5 -8.500C3 -5 -4 -5 -5.500 -8.500C-7 -12 -3 -12.500 -3 -16C-1 -15.500 .5 -17.500 .5 -20.500Z", "#c42a18"); p("M.5 -13C2.500 -11 3 -9.500 2 -8C1 -6.500 -2 -6.800 -2.300 -8.500C-2.500 -10 0 -10.500 .5 -13Z", "#ffe9a0")
    be(0, -35, 14, 7.500, c, 3, lw=2.6, lt=lite(c, .4)); e(0, -35, 10, 4.800, dark(c, .3)); be(4, -35.500, 3.200, 2.100, "#c5cfcd", 0, lw=1.5)
    if lit: glow(4, -39, 8, "#ffe07a", .3); p("M4 -52C9 -45 10 -42 8 -38.500C6 -35.500 1 -36 0 -39C-1 -42 2 -43 2 -46C3 -46 4 -48 4 -52Z", "#ff8a2a"); p("M4.500 -45C6.500 -42 6.500 -40 5.500 -38.500C4 -37 2 -38 2.500 -40C3 -41.500 4.500 -42 4.500 -45Z", "#fff0a8")

# ---------------------------------------------------------------- levers: the plate says what it does, the lamp says whether it is ready
def sign(k):
    if k == "train": b("M-8 -27H8V-15H-8Z", "#c8432a", 1.5, 1.7, lt="#f08a6a"); b("M-5.500 -24.500H5.500V-20H-5.500Z", "#fff0b4", 0, 1.2); e(-4.500, -17.300, 1.5, f="#fff0b4"); e(4.500, -17.300, 1.5, f="#fff0b4")
    elif k == "volt": b("M-8 -27H8V-14H-8Z", "#ffd23c", 1.5, 1.7, lt="#fff3b0"); p("M2.500 -26L-4.500 -19.500H-.5L-2.500 -14.800L4.800 -21.800H.8Z", K)
    else: b("M-8 -27H8V-14H-8Z", "#8d9aa0", 1.5, 1.7, lt="#dfe8e6"); s("M-5 -25V-16M0 -25V-16M5 -25V-16M-7 -21H7", K, 1.9)
def lever(k, on):
    e(2, 0, 21, 7, "#070b0c", op=.4)
    a = -34 if on else 36; x, y = 26*math.sin(math.radians(a)), -31 - 26*math.cos(math.radians(a))
    b("M-15 -7H15V1H-15Z", "#39464a", 1.5, 2.4, lt="#7d8f94"); b("M-12 -31H12V-6H-12Z", "#5b6b70", 4, 2.6, lt="#a9b8ba"); b("M-14 -34H14V-29H-14Z", "#7d8d91", 1.5, 2.2, lt="#c5d0d0")
    twice(f"M0 -31L{x:.1f} {y:.1f}", "#c5cfcd", 3.4); be(x, y, 5.600, c="#e23b26" if on else "#8c5146", t=2, lw=2.2, lt="#ffb09a" if on else "#b98a80"); be(0, -32, 5, 3.600, "#39464a", 1, lw=2)
    sign(k); c = "#7ff5e6" if on else "#2a3a40"
    if on: glow(9.500, -10.500, 7, c, .2)
    e(9.500, -10.500, 2.700, f=c, st=K, w=1.5); bolt((-10, -9))

# ---------------------------------------------------------------- the freight train and the lights at its crossing
def loco():      # looks to the right
    for x in (26, 48, 70, 142, 164, 186): wheel(x, 9)
    b("M4 -14H206V-6H4Z", "#2b3336", 1.5, 2.2)
    with T(0, -9):
        box(150, 38, 25, "#2f5560", "#4b7f88"); b("M0 -27H150V-16H0Z", "#e0a030", 0, 1.4, lt="#ffd27a"); [p(f"M{x} -16.500L{x+9} -26.500H{x+17}L{x+8} -16.500Z", "#22292c") for x in range(4, 136, 26)]
        for x in (12, 42, 72, 102): b(f"M{x} -58H{x+22}V-43H{x}Z", "#35606a", 1.5, 1.8, lt="#8fc0c4"); s(f"M{x+4} -54H{x+18}M{x+4} -50.500H{x+18}M{x+4} -47H{x+18}", "#1c3a42", 1.6)
        for x in (18, 46, 74, 102): b(f"M{x} -36H{x+18}V-29H{x}Z", "#264650", 0, 1.3)
        b("M146 -76H200L212 -54V-1H146Z", "#3d6d78", 5, 2.7, lt="#93c4c6"); b("M144 -80H203V-73H144Z", "#c8432a", 2, 2.4, lt="#f08a6a"); b("M156 -66H178V-44H156Z", "#ffe08a", 0, 2, lt="#fffbe0"); b("M184 -66H197L205 -51V-44H184Z", "#ffe08a", 0, 2, lt="#fffbe0"); p("M159 -64H164L160 -52H158Z", "#ffffff", .8)
        b("M146 -27H212V-16H146Z", "#e0a030", 0, 1.4, lt="#ffd27a"); b("M160 -38H176V-2H160Z", "#35606a", 1.5, 1.8, lt="#8fc0c4"); s("M172 -21V-15", "#dfe6e4", 2)
        b("M206 -10H218L214 4H202Z", "#c8432a", 2, 2.4, lt="#f08a6a"); b("M30 -72H46V-60H30Z", "#39464a", 2, 2, lt="#7d8f94"); e(38, -72, 8, 2.600, "#12181a")
        glow(212, -34, 12, "#fff0b0", .22); be(211, -34, 5.500, c="#fff3c0", t=0, lw=2.2); rust(8, -12, 60, 9); bolt((5, -34), (145, -34), (5, -5), (142, -5))
def cross(on):      # crossed boards, two lamps that blink in turn
    e(1, 0, 11, 4, "#070b0c", op=.4); b("M-7 -6H7V1H-7Z", "#5b6b70", 1.5, 2.2, lt="#a9b8ba"); b("M-2.500 -58H2.500V-5H-2.500Z", "#c5cfcd", 1.6, 2.2, lt="#ffffff"); [p(f"M-2.500 {y}H2.500V{y+6}H-2.500Z", "#c8432a") for y in (-24, -12)]
    for a in (32, -32):
        with T(0, -56, 1, a): b("M-19 -3.200H19V3.200H-19Z", "#f3efe2", 1.4, 2, lt="#ffffff"); p("M-18 -2H-12V2H-18ZM12 -2H18V2H12Z", "#c8432a")
    b("M-15 -41H15V-34H-15Z", "#22292c", 1, 2)
    for x, i in ((-11, 1), (11, 2)):
        if on == i: glow(x, -37.500, 15, "#ff4a2a", .22)
        be(x, -37.500, 6.500, c="#ff5a36" if on == i else "#4a1f1c", t=0 if on == i else 1.5, lw=2.4, lt="#8a3a30"); on == i and e(x + 1, -39, 2.600, f="#ffe0d0")

# ---------------------------------------------------------------- lying on the ground: puddles, the grate of the spikes, the slot of a gate
def blob(rx, ry, k, seed):
    r = random.Random(seed); n = 13; P = []
    for i in range(n): q = k*(1 + r.uniform(-.17, .06)); P.append((rx*q*math.cos(math.tau*i/n), ry*q*math.sin(math.tau*i/n)))
    m = [((P[i-1][0]+P[i][0])/2, (P[i-1][1]+P[i][1])/2) for i in range(n)]
    return f"M{m[0][0]:.1f} {m[0][1]:.1f}" + "".join(f"Q{P[i][0]:.1f} {P[i][1]:.1f} {m[(i+1) % n][0]:.1f} {m[(i+1) % n][1]:.1f}" for i in range(n)) + "Z"
def water(rx, ry, seed):      # flat on the ground: a wet edge instead of an outline
    p(blob(rx, ry, 1.1, seed), "#0c2126", .5); p(blob(rx, ry, 1.04, seed), "#17383f", .95); p(blob(rx, ry, .97, seed), "#2f7480"); p(blob(rx, ry, .84, seed), "#3d8f98"); p(blob(rx, ry, .52, seed), "#5bb0b3", .6); r = random.Random(seed + 2)
    for i in range(5): x, y, l = r.uniform(-.6, .25)*rx, (-.6 + i*.28)*ry, r.uniform(.2, .42)*rx; s(f"M{x:.1f} {y:.1f}Q{x+l/2:.1f} {y-2.5:.1f} {x+l:.1f} {y:.1f}", "#d2f3ea", 1.7, .75)
def ice(rx, ry, seed):
    p(blob(rx, ry, 1.1, seed), "#0c2126", .5); p(blob(rx, ry, 1.05, seed), "#6fb4cc"); p(blob(rx, ry, .97, seed), "#b4e0ee"); p(blob(rx, ry, .82, seed), "#cdeffa"); p(blob(rx, ry, .46, seed), "#eefbff", .8); r = random.Random(seed + 5)
    for i in range(6):
        a = math.tau*i/6 + r.uniform(-.3, .3); x, y = math.cos(a)*rx*.74, math.sin(a)*ry*.74; q, w = x*.5 + r.uniform(-8, 8), y*.5 + r.uniform(-5, 5); s(f"M0 0L{q:.1f} {w:.1f}L{x:.1f} {y:.1f}M{q:.1f} {w:.1f}L{q+r.uniform(-14, 14):.1f} {w+r.uniform(-10, 10):.1f}", "#6fb4cc", 1.5)
    s(f"M{-rx*.55:.0f} {-ry*.42:.0f}L{-rx*.28:.0f} {-ry*.58:.0f}M{rx*.2:.0f} {ry*.5:.0f}L{rx*.45:.0f} {ry*.32:.0f}", "#ffffff", 2.6)
HOLES = [(x, y) for j, y in enumerate((-16, 0, 16)) for x in ((-22, 0, 22) if j % 2 else (-33, -11, 11, 33))]
def grate():
    b("M-46 -29H46V29H-46Z", "#3b3136", 0, 2.6); b("M-42 -25H42V25H-42Z", "#675960", 4, 2, lt="#93818a"); s("M-41 -8H41M-41 8H41", "#40353b", 1.6)
    for x, y in HOLES: e(x, y + 1, 5.600, 3.800, "#9b8a92"); e(x, y, 5.200, 3.400, "#0d0a0c")
    bolt((-43, -26), (43, -26), (-43, 26), (43, 26))
def tines():
    for x, y in HOLES: b(f"M{x-5} {y+1}L{x} {y-27}L{x+5} {y+1}Q{x} {y+4} {x-5} {y+1}Z", "#aeb9bb", 3, 2.1, lt="#f4f8f4")
def slot():      # 44 wide, laid side by side across the way
    p("M0 -8H44V8H0Z", "#0d0a0c"); b("M-1 -9H45V-4H-1Z", "#5b4a50", 0, 1.6); b("M-1 4H45V9H-1Z", "#7a666b", 1, 1.6, lt="#a5919a"); [e(x, 0, 3.200, 2, "#7d8a8e") for x in (7, 22, 37)]
def bars():      # 44 wide, 54 high
    for x in (7, 22, 37): b(f"M{x-3.500} 0V-44L{x} -54L{x+3.500} -44V0Z", "#6d7a7e", 2.2, 2.2, lt="#c5cfcd")
    for y in (-13, -34): b(f"M-1 {y-3}H45V{y+3}H-1Z", "#59666a", 1.4, 2, lt="#9aa8aa"); bolt((7, y), (22, y), (37, y))

SHB = "M2 2Q16 10 34 -3L32 -13L14 -8Z"
O = [("keg_0", lambda: keg(0), 58, 66, 24, 56, SHB), ("keg_1", lambda: keg(1), 58, 66, 24, 56, SHB)]
O += [(f"lever_{k}_{i}", lambda k=k, i=i: lever(k, not i), 60, 76, 30, 66, "") for k in ("train", "volt", "gate") for i in (0, 1)]
O += [(f"cross_{i}", lambda i=i: cross(i), 60, 80, 30, 72, "") for i in range(3)] + [("loco", loco, 236, 98, 6, 90, "M206 0H222L230 -14V-48H206Z")]
O += [("puddle_a", lambda: water(95, 65, 4), 216, 150, 108, 75, ""), ("puddle_b", lambda: water(75, 51, 9), 172, 120, 86, 60, ""), ("ice_a", lambda: ice(95, 65, 4), 216, 150, 108, 75, ""), ("ice_b", lambda: ice(75, 51, 9), 172, 120, 86, 60, "")]
O += [("grate", grate, 98, 64, 49, 32, ""), ("tines", tines, 98, 78, 49, 48, ""), ("slot", slot, 48, 22, 2, 11, ""), ("bars", bars, 48, 62, 2, 57, "")]

W = 520; x = y = row = 0; man = {}; body = ""
for n, f, w, h, ax, ay, sd in sorted(O, key=lambda q: -q[3]):
    if x + w > W: x = 0; y += row + 2; row = 0
    man[n] = [x*3, y*3, w*3, h*3, ax, ay]; body += f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="{-ax} {-ay} {w} {h}">{D["sh"](sd) if sd else ""}{draw(f)}</svg>'; x += w + 2; row = max(row, h)
HT = y + row
open(H + "/pack_street.html", "w").write(f'<!DOCTYPE html><body style="margin:0;background:transparent;overflow:hidden"><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{HT}" style="display:block">{body}</svg>')
r = subprocess.run(["node", "../../concept/shoot.mjs", "file://" + H + "/pack_street.html", "../art/", str(W), str(HT), "3", "clear:", "wait:900", "shot:pack_street"], cwd=H, capture_output=True, text=True); print(r.stderr[:300])
json.dump(man, open(H + "/../art/pack_street.json", "w")); print(W*3, HT*3)
os.remove(H + "/pack_street.html")
