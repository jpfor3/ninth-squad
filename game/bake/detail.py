#!/usr/bin/env python3
"""All small figures, guns, bosses, traps and objects in the detailed style of the portraits.
python3 bake/detail.py [folder] -> <folder>/pack_detail.json and bake/detail.html; bake/detail.sh also renders the picture."""
import sys, os, json, math, inspect, re, random
H = os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode = True; sys.path.insert(0, H + "/../../concept/art")
import chars as C, mobs as M
from chars import T, b, p, s, e, be, limb, bolt, dark, lite, FUR, K, GUNM, STEEL, WOOD
Z = 3; S = []; FR = 6
PH = [None]        # walk phase 0..1, None = standing
LEGN = [0]         # which leg is being drawn: 0 far, 1 near
WR = '<g fill="none" stroke-width="2.8" stroke-linejoin="round" stroke-linecap="round">'
def draw(fn, *a): C.OUT.clear(); C.MAT[:] = [(1, 0, 0, 1, 0, 0)]; LEGN[0] = 0; fn(*a); return WR + "".join(C.OUT) + "</g>"
def add(n, w, h, ax, ay, k, ox, oy, svg, flt="fig"):
    g = f'<g transform="scale({k}) translate({-ox} {-oy})">{svg}</g>'
    S.append((n, w, h, ax, ay, f'<g filter="url(#{flt})">{g}</g>' if flt else g))

# ---------------------------------------------------------------- walking: feet follow a loop, knees bend to fit
def step(P, way, reach, lift):
    """hip, knee, ankle -> the same leg in the current phase. way 1 = walks right. Returns points and how far the foot rose."""
    (hx, hy), (kx, ky), (ax, ay) = P; l1, l2 = math.dist(P[0], P[1]) * 1.03, math.dist(P[1], P[2]) * 1.03
    f = (PH[0] + (.5 if LEGN[0] % 2 == 0 else 0)) % 1; LEGN[0] += 1
    up = max(0, math.sin(2*math.pi*f)) * lift; fx = hx - 2*way - way * math.cos(2*math.pi*f) * reach; fy = 134 - up
    d = math.dist((hx, hy), (fx, fy)); m = l1 + l2 - .5
    if d > m: fx = hx + math.copysign(math.sqrt(max(0, m*m - (fy-hy)**2)), fx - hx); d = math.dist((hx, hy), (fx, fy))
    d = max(d, abs(l1-l2) + .5); q = (l1*l1 - l2*l2 + d*d) / (2*d); h = math.sqrt(max(0, l1*l1 - q*q)); ux, uy = (fx-hx)/d, (fy-hy)/d
    c = [(hx + ux*q - uy*h*g, hy + uy*q + ux*h*g) for g in (1, -1)]; k = max(c, key=lambda v: v[0]*way)
    return [(hx, hy), k, (fx, fy)], up
def cat_leg(P, c, x, bt="#3a3532", pad=None, bs=1):
    c = lite(c, .08); up = 0
    if PH[0] is not None: q, up = step([v[:2] for v in P], 1, 17, 10); x += q[2][0] - P[2][0]; P = [(*u, v[2]) for u, v in zip(q, P)]
    limb(P, c, 5); kx, ky, w = P[1]
    if pad:
        with T(kx + 2, ky): b("M-6 -6L5 -7L7 3L1 8L-6 5Z", lite(pad, .1), 3, 2.3); s("M-3 0L4 -1", dark(pad), 1.3)
    C.boot(x, bt, 146 - up, bs)
C.leg = cat_leg
_tail = C.tail
def cat_tail(P, *a, **k):
    f = PH[0] or 0; _tail([(x + math.sin(2*math.pi*f + j)*j*.6, y + math.cos(2*math.pi*f + j)*j*.7, w) for j, (x, y, w) in enumerate(P)], *a, **k)
C.tail = cat_tail
_limb, _boot, _foot, _mtail = M.limb, M.boot, M.foot, M.tail; MOVE = [None]
def mlimb(d, w, c):
    q = [float(v) for v in re.findall(r"-?\d+\.?\d*", d)]; P = list(zip(q[::2], q[1::2]))
    if PH[0] is None or not (P[0][1] >= 94 and P[-1][1] >= 117) or "C" in d: return _limb(d, w, c)
    if len(P) == 2: P = [P[0], ((P[0][0]+P[1][0])/2 - 3, (P[0][1]+P[1][1])/2), P[1]]
    q, up = step(P, -1, REACH[0], 9); MOVE[0] = (q[2][0] - P[2][0], up, P[2][0], q[2][0])
    return _limb("M%.1f %.1fL%.1f %.1fL%.1f %.1f" % (*q[0], *q[1], *q[2]), w, c)
REACH = [15]
def shoe(fn):
    def f(x, y=146, *a, **k):
        if MOVE[0] is None: return fn(x, y, *a, **k)
        dx, up, _, ax = MOVE[0]; MOVE[0] = None
        if x == 0 and y == 0: return fn((ax - 118) / .85, -up / .85, *a, **k)
        a = a[:2]; k.pop("rot", None); return fn(x + dx, 146 - up, *a, **k)
    return f
M.boot, M.foot, M.limb = shoe(_boot), shoe(_foot), mlimb
def mtail(P, w=9, n=8):
    f = PH[0] or 0; P = list(P); 
    for j in (2, 3): P[j] = (P[j][0] + math.sin(2*math.pi*f)*3*(j-1), P[j][1] + math.cos(2*math.pi*f)*2.5*(j-1))
    return _mtail(P, w + 1, n)
M.tail = mtail
def poses(n, make, *box):
    """<n>_1 stands, <n>_w0.. walk"""
    PH[0] = None; add(f"{n}_1", *box, make())
    for i in range(FR): PH[0] = i / FR; MOVE[0] = None; add(f"{n}_w{i}", *box, make())
    PH[0] = None

# ---------------------------------------------------------------- cats: no gun and no hands, those turn with the aim
G = {k: getattr(C, k) for k in ("shotgun", "smg", "launcher", "railgun", "sprayer", "pistol", "harpoon")}; real_paw, real_arm = C.paw, C.arm
for k in G: setattr(C, k, lambda *a, **q: None)
C.paw = lambda *a, **q: None
def upper(P, c, F, *a, **q):      # the near arm down to the elbow
    if P[0][0] < 80: x, y, w = P[1]; limb([P[0], (x + (P[0][0]-x)*.15 + 2, y - 2, w)], lite(c, .06), 4.5, cap=True)
C.arm = upper
_wrench = C.wrench
for k in ("rook", "boulder", "ash", "vesper", "sable", "flint", "sonjimon"): poses(k, lambda k=k: draw(getattr(C, k)), 70, 72, 36, 64, .4, 80, 148)

GL, CU = "#6a5843", "#4a3a2a"
def hold(x, y, r=1.0, rot=0): real_paw(x, y, FUR["rook"], r, rot, GL)
def sleeve(x, y): limb([(x - 17, y - 2, 13), (x - 4, y, 12)], CU, 3.5, cap=True); limb([(x - 8, y - .6, 14), (x - 4, y, 13.5)], "#7d5a36", 2, lw=2.4)
def g_shotgun(): G["shotgun"](); s("M20 -5H60", "#eef4f0", 1.2); sleeve(1, 7); hold(1, 7, 1.05, 5); hold(37, 7, .9, -8)
def g_launcher(): G["launcher"](); s("M-56 -6H46", "#b9c6a4", 1.4); sleeve(-8, 15); hold(-6, 15, 1.35); hold(39, 14, 1.3)
def g_smg(): G["smg"](); s("M-8 -6.500H22", "#93a1a4", 1.2); sleeve(1, 8); hold(1, 8, .95); hold(18, 10, .85, 70)
def g_railgun(): G["railgun"](); sleeve(0, 9); hold(0, 9, 1.15); hold(52, 9, 1.1)
def g_sprayer(): G["sprayer"](); b("M4 5H20Q24 5 24 9V13Q24 17 20 17H4Q0 17 0 13V9Q0 5 4 5Z", "#7fae34", 3, 2.4, lt="#d2f07c"); s("M9 6V16", dark("#7fae34"), 1.6); sleeve(-4, 9); hold(-4, 9, .95); hold(30, 6, .85)
def g_pistols():
    with T(8, -13, .92): G["pistol"]("#7d898c"); hold(-1, 6, .95)
    G["pistol"]("#59666a"); sleeve(-1, 7); hold(-1, 7, 1)
def g_nailer():
    b("M-6 4L6 5L2 20L-9 18Z", GUNM, 2.5, 2.4); b("M-14 -10H20L27 -6V5L18 8H-14Z", "#d99a2c", 4, 2.8, lt="#ffd267"); p("M0 -9H5L1 7H-4ZM9 -9H14L10 7H5Z", "#22292c"); b("M26 -6H40V4H26Z", STEEL, 2, 2.4); b("M40 -3L52 -1L40 1Z", "#dfe6e4", 0, 1.8)
    b("M14 7L32 5V15L18 17Z", GUNM, 1.5, 2.2); s("M18 9V15M22 8.500V15M26 8V14", "#c5cfcd", 1.3); bolt((-9, -5), (-9, 3)); sleeve(0, 11); hold(0, 11, 1); hold(31, 9, .8)
for n, f, k, w, ax in (("rook_gun", g_shotgun, .46, 74, 24), ("boulder_gun", g_launcher, .36, 80, 36), ("hand_smg", g_smg, .5, 60, 22), ("hand_railgun", g_railgun, .38, 76, 24), ("hand_sprayer", g_sprayer, .5, 64, 22), ("hand_pistols", g_pistols, .52, 54, 20), ("hand_nailer", g_nailer, .5, 62, 22)):
    add(n, w, 42, ax, 21, k, 0, 2, draw(f), "gun")

# ---------------------------------------------------------------- rats
WARM = (("#6f5f55", "#83705f"), ("#4a3e39", "#58483f"), ("#93806f", "#ad957e"), ("#544a48", "#665a56"), ("#352e2f", "#40383a"), ("#776a63", "#8f8077"), ("#6c7072", "#7c8184"), ("#474c50", "#53595e"), ("#92989a", "#a6adaf"))
def rat(k):
    def f():
        MOVE[0] = None; LEGN[0] = 0; REACH[0] = {"runner": 24, "brute": 13, "spitter": 13, "sniper": 12}.get(k, 15); o = M.tidy(getattr(M, k)())
        for u, v in WARM: o = o.replace(u, v)
        return o.replace("#c2303a", "#d2343f")
    return f
for k, sc, w, h, ax, ay, ox in (("runner", .3, 60, 46, 28, 40, 84), ("trooper", .32, 58, 56, 29, 50, 78), ("shield", .33, 58, 58, 28, 52, 72), ("bomber", .32, 62, 60, 30, 53, 82), ("thief", .32, 60, 56, 28, 50, 78),
                               ("spitter", .34, 62, 60, 30, 53, 78), ("brute", .47, 88, 82, 44, 75, 82), ("medic", .33, 60, 58, 28, 51, 76), ("sparker", .35, 64, 66, 30, 58, 76), ("sniper", .35, 78, 60, 44, 53, 100)):
    poses(k, rat(k), w, h, ax, ay, sc, ox, 148)

# ---------------------------------------------------------------- bosses, cut from the big drawings
def cut(fn, *rules):
    src = inspect.getsource(fn)
    for a, r in rules: assert re.search(a, src, re.M), (fn.__name__, a); src = re.sub(a, r, src, count=1, flags=re.M)
    ns = C.__dict__; exec(src.replace("def " + fn.__name__, "def cut_" + fn.__name__, 1), ns); return ns["cut_" + fn.__name__]
C.sway = lambda far, reach=11, lift=8: (0, 0) if PH[0] is None else (math.cos(2*math.pi*(PH[0] + (.5 if far else 0))) * reach, -max(0, math.sin(2*math.pi*(PH[0] + (.5 if far else 0)))) * lift)
C.breath = lambda k=1.5: 0 if PH[0] is None else math.sin(4*math.pi*PH[0]) * k
fore = cut(C.foreman, (r"^    limb\(\[\(74,120,30\)", "    with T(*sway(1)): limb([(74,120,30)"), (r"^    limb\(\[\(122,122,34\)", "    with T(*sway(0)): limb([(122,122,34)"), (r"^    chain\(\[\(21,36\).*$", ""), (r"^    be\(27,120.*$", ""), (r"^    for x in\(13,25,37\).*$", ""))
poses("foreman", lambda: draw(fore), 112, 112, 56, 104, .68, 88, 150)
def ball():
    be(0, 0, 25, 25, "#4d575b", 10, lt="#8a979a", hi=5); p("M4 -20L11 -17L3 -4L-5 -11Z", "#3a4246"); s("M-15 6L-7 12L-9 20M11 8L19 4", K, 1.6); p("M-19 -8Q-1 2 21 -12L22 -6Q1 8 -20 -1Z", "#d99a2c")
    for x in (-14, -2, 10): p(f"M{x} -4L{x+4} -5L{x+1} 2L{x-3} 3Z", K)
    for a in range(0, 360, 45): 
        with T(math.cos(math.radians(a))*24, math.sin(math.radians(a))*24, 1, a): b("M-1 -4L8 0L-1 4Z", "#8a979a", 1.5, 2)
add("ball", 52, 52, 26, 26, .68, 0, 0, draw(ball))
colo = cut(C.colossus, (r"^    lg\(\(60,72\),\(30,64\),\(34,136\),Dk,13\); lg\(\(112,72\),\(142,62\),\(144,134\),Dk,13\)", "    q=sway(0,8,9); r=sway(1,8,9); lg((60,72),(30,64),(34+q[0],136+q[1]),Dk,13); lg((112,72),(142,62),(144+r[0],134+r[1]),Dk,13)"),
           (r"^    lg\(\(66,88\),\(46,94\),\(60,150\).*$", "    lg((66,88),(46,94),(56+r[0],150+r[1]),'#667272',17); lg((106,88),(124,92),(114+q[0],150+q[1]),'#667272',17)"), (r"^    hazard\(24.*$", ""))
poses("colossus", lambda: draw(colo), 144, 142, 82, 134, .84, 88, 150)
def plate(): b("M-15 -12L10 -15L16 -8L14 11L-9 15L-16 7Z", "#8d9492", 5, 2.4, lt="#cdd4d0"); p("M-14 1L14.500 -4L14 3L-14 8Z", "#e0a030"); s("M-8 6L-4 .5M0 5L4 -1M8 3L11 -2", K, 2.6); bolt((-11, -8), (9, -11), (-8, 11), (10, 8)); s("M-3 -10L2 -7L-1 -4", "#4a5456", 1.2)
def scrap(): b("M-15 -4L-5 -11L2 -7L13 -10L16 1L5 9L-8 7Z", "#6d7672", 4, 2.2, lt="#aab3ae"); p("M-2 1L12 -4L14 0L1 6Z", "#d99a2c"); s("M-9 -3L-4 1", K, 1.2)
add("col_plate", 44, 42, 22, 21, 1, 0, 0, draw(plate)); add("col_scrap", 44, 32, 22, 16, 1, 0, 0, draw(scrap))
_pipe, _egg = C.pipe, C.egg
def few(P, *a, **k):   # only the pipes on her back, not the ones on the floor
    if all(q[1] < 125 for q in P): _pipe(P, *a, **k)
C.pipe = few; C.egg = lambda x, y, *a: _egg(x, y, *a) if y < 100 else None
bro = cut(C.brood, (r"^    with T\(104,140\).*$", ""), (r"^    pipe\(\[\(154,146\).*$", "    b('M58 138Q54 124 68 122L84 128L82 142H56Z',F[0],5,dk=F[1],lt=F[2]); rfoot(62+sway(0,5,4)[0],SKIN,1.1,148+sway(0,5,4)[1]); rfoot(112+sway(1,5,4)[0],SKIN,1.1,148+sway(1,5,4)[1])"),
          (r"^    with T\(57,48,s=1.05,rot=5\):", "    with T(57,48+breath(),s=1.05,rot=5):"))
poses("brood", lambda: draw(bro), 136, 134, 60, 126, .8, 78, 148)
C.pipe, C.egg = _pipe, _egg
def gegg(k): e(0, 0, 14, 4.500, "#5a6a22", op=.7); C.egg(0, -12, 1.05, 0, bool(k)); k and (e(-2, -12, 1.8, f="#ff5a2a"), e(3, -11, 1.8, f="#ff5a2a"))
add("brood_egg", 36, 38, 18, 32, 1, 0, 0, draw(gegg, 0)); add("brood_egg2", 36, 38, 18, 32, 1, 0, 0, draw(gegg, 1))
def cshell(): b("M-5 -10H5V4Q4 11 0 13Q-4 11 -5 4Z", "#7f887c", 2.5, 2); b("M-5 2H5V4Q4 11 0 13Q-4 11 -5 4Z", "#ff7a2a", 2, 1.6, lt="#ffd27a"); b("M-6.500 -13H6.500V-8H-6.500Z", GUNM, 1, 1.8)
add("col_shell", 18, 34, 9, 17, 1, 0, 0, draw(cshell))
king = cut(C.king, (r"^    with T\(86,56,s=1.05\):", "    with T(86,56+breath(2),s=1.05):"), (r"^    with T\(86,35,rot=-5\):", "    with T(86,35+breath(2),rot=-5+breath(2)):"))
for k in ("smg", "shotgun"): setattr(C, k, G[k])
poses("king", lambda: draw(king), 156, 150, 78, 140, .94, 80, 150)

cond = cut(C.conductor, (r"^    pylon\(144,52\).*$", ""), (r"^    zap\(\[\(22,13\).*$", ""), (r"^    limb\(\[\(92,104,13\).*$", "    q=sway(1,7,6); r=sway(0,7,6); limb([(92,104,13),(98+q[0]*.5,124+q[1]*.5,10),(94+q[0],138+q[1],8)],'#2e2a33',3); rfoot(96+q[0],'#2b2529',.95,150+q[1]); limb([(76,104,14),(66+r[0]*.5,124+r[1]*.5,11),(66+r[0],138+r[1],9)],'#38333e',3.5); rfoot(68+r[0],'#322b2f',1,150+r[1])"),
           (r"^    with T\(84,41,s=.8,rot=4\):", "    with T(84,41+breath(),s=.8,rot=4+breath(2)):"))
poses("conductor", lambda: draw(cond), 128, 142, 60, 134, .86, 84, 150)

# ---------------------------------------------------------------- traps on the ground
def cheese(i):
    b("M-16 -1L15 -8V4L-15 10Z", "#e8a42a", 4, 2.4); b("M-16 -1L-2 -15L15 -8Z", "#ffd45c", 2, 2.4, lt="#fff0a8"); [e(x, y, r, r*.75, "#a8661a") for x, y, r in ((-8, 4, 2.6), (2, 4.500, 1.8), (9, -1, 2.8))]; e(0, -9, 2.8, 1.7, "#d9901f")
    b("M-4 -19H4V-11H-4Z", GUNM, 2, 1.8); s("M-7 7L12 2", "#4a5456", 3); be(0, -21, 3.2, 3, ("#c8432a", "#ff7a2a", "#ffe07a")[i], 1, lw=1.6); e(0, -21, 6.500, f=("#c8432a", "#ff7a2a", "#ffe07a")[i], op=.22)
for i in range(3): add(f"cheese_{i}", 48, 46, 24, 32, 1, 0, 0, draw(cheese, i))
for i in range(FR): add(f"cheese_w{i}", 48, 46, 24, 32, 1, 0, 0, draw(cheese, i % 3))
def post():
    be(0, 1, 11, 5.500, GUNM, 2, lw=2.2); b("M-3.500 0V-32H3.500V0Z", "#6d7a7e", 2, 2.2); q = "".join(f"M-7 {-7-i*6}Q0 {-3-i*6} 7 {-7-i*6}" for i in range(4)); s(q, K, 5.4); s(q, "#d07f42", 3); s(q, "#ffc08a", .8)
    e(0, -37, 11, f="#ffe07a", op=.25); be(0, -37, 6.500, 6, "#ffd94a", 2.5, lw=2, lt="#fffbe6"); e(1.500, -39, 2, f="#fffdf0")
add("t_post", 32, 58, 16, 50, 1, 0, 0, draw(post))
def lid():
    n = 16; q = "M" + "L".join(f"{math.cos(math.pi*i/n)*(19 if i % 2 else 14.5):.1f} {math.sin(math.pi*i/n)*(19 if i % 2 else 14.5):.1f}" for i in range(2*n)) + "Z"
    b(q, "#aab5b6", 4, 2.2, lt="#eef4f0"); be(0, 0, 11.500, c="#b5392a", t=3, lw=1.8); be(0, 0, 7.500, c="#d9cba8", t=1.5, lw=1.4); b("M-5 0Q-1 -4 3 -1L6 -3V3L3 1Q-1 4 -5 0Z", "#3fa8a0", 0, 1.2); bolt((-9, 0), (9, 0))
add("t_lid", 46, 46, 23, 23, 1, 0, 0, draw(lid))
def glue():
    b("M-42 -14L-6 -28L38 -18L44 8L8 28L-38 16Z", "#6b4a2c", 5, 2.6, lt="#a87a4b"); s("M-26 -18L-22 -8M12 -22L14 -14M-30 12L-26 6M24 16L22 10", dark("#6b4a2c", .5), 1.6)
    b("M-34 -10Q-22 -25 0 -19Q28 -21 34 -3Q38 14 10 19Q-22 23 -33 8Z", "#e0a63c", 6, 2.2, dk="#a86f1c", lt="#ffe6a4"); p("M-24 -8Q-10 -17 6 -13Q-6 -9 -14 -3Z", "#fff0c0"); [e(x, y, r, r*.6, "#ffd67a", st="#a86f1c", w=1.1) for x, y, r in ((16, 5, 5), (-12, 8, 3.500), (20, -9, 3), (0, 13, 2.500))]; s("M34 -3Q40 0 38 6M-33 8Q-38 10 -38 14", "#e0a63c", 4)
add("t_glue", 100, 74, 50, 37, 1, 0, 0, draw(glue))
def tcage():
    be(0, 2, 23, 10, "#6b4a2c", 4, lw=2.6); e(0, 0, 18, 6.500, "#3a281a"); q = [(-20, 0), (-13, 7), (-4, 10), (5, 10), (14, 7), (21, 0)]
    for x, y in q: s(f"M{x} {y}V{-30+y*.4:.0f}", K, 5); s(f"M{x} {y}V{-30+y*.4:.0f}", "#c3cdcb", 2.600)
    b("M-24 -30Q0 -48 24 -30Q0 -19 -24 -30Z", "#6d7a7e", 5, 2.6, lt="#b9c4c4"); s("M-6 -40Q0 -54 7 -40", K, 6); s("M-6 -40Q0 -54 7 -40", "#e0a030", 3); be(0, -26, 3, c="#ff5a3a", t=0, lw=1.6); bolt((-14, -32), (14, -32))
add("t_cage", 58, 72, 29, 54, 1, 0, 0, draw(tcage))

# ---------------------------------------------------------------- objects: x 0 = left end of the base, y 0 = front edge on the ground
sh = lambda d: f'<path d="{d}" fill="#070b0c" opacity=".4"/>'
def obj(n, w, h, ax, ay, fn, shade, *a): add(n, w, h, ax, ay, 1, 0, 0, sh(shade) + draw(fn, *a), "")
rn = random.Random(5)
def rust(x, y, w, h, c="#8a4a26"):
    for _ in range(4):
        u, v, r = x + rn.random()*w, y + rn.random()*h, 2 + rn.random()*4; p(f"M{u-r:.1f} {v:.1f}L{u-r*.2:.1f} {v-r*.8:.1f}L{u+r:.1f} {v-r*.2:.1f}L{u+r*.4:.1f} {v+r*.7:.1f}Z", c, .75)
    for _ in range(2): u = x + rn.random()*w; s(f"M{u:.1f} {y+h*.3:.1f}V{y+h*(.6+rn.random()*.4):.1f}", c, 1.3, .6)
def box(w, h, d, front, top, lw=2.6): b(f"M0 {-h}V0H{w}V{-h}Z", front, 0, lw); b(f"M0 {-h}V{-h-d}H{w}V{-h}Z", top, 0, lw); s(f"M2 {-h-d+2}H{w-2}", lite(top, .35), 1.4); s(f"M2 {-h+.4}H{w-2}", lite(top, .2), 1.2); p(f"M1.500 -5H{w-1.5}V-1.500H1.500Z", dark(front, .45), .7)
def wheel(x, r=11): be(x, -4, r+1, r, "#1a2123", 4, lw=2.4); be(x, -4, r*.56, r*.52, "#7f8c8f", 2, lw=1.4); [s(f"M{x} -4L{x+dx*r/12:.1f} {-4+dy*r/12:.1f}", "#333d40", 1.3) for dx, dy in ((5, 0), (-5, 0), (0, 5), (0, -5))]; e(x, -4, 1.7, 1.6, "#d3dcda")
def car(c, d, l):
    b("M1 -6L0 -22Q1 -33 12 -35L34 -38H84L108 -35Q118 -33 119 -22L118 -6Z", d, 3, 2.6); b("M2 -20Q3 -34 13 -36L36 -39H82L107 -36Q116 -34 117 -21L60 -18Z", c, 3, 2.2, dk=dark(c, .2), lt=l)
    b("M27 -36L38 -58Q40 -61 45 -61H76Q81 -61 83 -58L95 -36Z", c, 3, 2.6, lt=l); p("M42 -60H79L82 -56H39Z", l); b("M32 -37L41 -54H57V-37Z", "#16252b", 0, 1.8); b("M62 -37V-54H79L89 -37Z", "#16252b", 0, 1.8)
    p("M36 -38L44 -53H49L41 -38ZM67 -38L73 -53H75L70 -38Z", "#3c5a63"); s("M80 -40L74 -47L78 -50M74 -47L68 -45M74 -47L73 -53", "#9fb8bd", .9); s("M59.500 -37V-10M30 -35L28 -12M92 -35L93 -12", dark(d, .5), 1.4); s("M50 -29H56M84 -29H90", "#cfd8d5", 1.9); s("M4 -17H115", l, 1.1, .5)
    for x in (24, 94): p(f"M{x-15} -2Q{x-15} -18 {x} -18Q{x+15} -18 {x+15} -2Z", "#0e1517")
    p("M8 -12L18 -14L13 -8ZM52 -9L70 -12L64 -7ZM100 -32L110 -30L104 -26Z", "#7c4a2a"); s("M62 -26L74 -23M66 -23L72 -21", dark(c, .45), 1.1)
    b("M-2 -13H9V-6H-2Z", "#8b989a", 1.5, 1.8); b("M110 -13H121V-6H110Z", "#8b989a", 1.5, 1.8); b("M2 -25L10 -26V-18H2Z", "#ffe2a0", 0, 1.8); p("M3 -24L6 -24.500V-19H3Z", "#fffbe6"); b("M111 -26L117 -25V-18H111Z", "#d8432f", 1.5, 1.8)
    b("M44 -61L46 -65H76L78 -61Z", "#3b4549", 1, 1.6); s("M50 -65V-61M60 -65V-61M70 -65V-61", "#1b2326", 1.4); wheel(24); wheel(94)
obj("car_red", 150, 78, 6, 70, car, "M4 3H122L132 -24L118 -30V-4H4Z", "#a4583f", "#643020", "#d58a68"); obj("car_teal", 150, 78, 6, 70, car, "M4 3H122L132 -24L118 -30V-4H4Z", "#5f8487", "#35505a", "#97b9b6")
def crate(w=36, h=27, d=20):
    A, B_, L_ = "#94693f", "#5f4229", "#c39460"
    b(f"M0 0V{-h}H{w}V0Z", A, 0, 2.2); [s(f"M1.500 {-h*k/4:.1f}H{w-1.5}", B_, 1) for k in (1, 2, 3)]; s(f"M5 -4L{w-5} {-h+4}", B_, 7); s(f"M5 -4L{w-5} {-h+4}", "#a87a4b", 4.6); s(f"M6 -6L{w-7} {-h+4}", L_, .9)
    for x in (0, w - 5): b(f"M{x} 0V{-h}H{x+5}V0Z", "#a87a4b", 1.6, 1.7)
    b(f"M0 {-h}V{-h+5}H{w}V{-h}Z", "#a87a4b", 1.4, 1.7); b(f"M0 -5V0H{w}V-5Z", "#a87a4b", 1.4, 1.7)
    b(f"M0 {-h}V{-h-d}H{w}V{-h}Z", "#b3875a", 0, 2.2); [s(f"M{w*k/4:.1f} {-h-1.5}V{-h-d+1.5}", B_, 1.1) for k in (1, 2, 3)]; s(f"M2 {-h-d+2}H{w-2}M{w-2} {-h-d+2}V{-h-2}", L_, 1.3); s(f"M5 {-h-8}L7 {-h-14}M{w*.62:.0f} {-h-6}L{w*.6:.0f} {-h-11}", B_, .8)
    bolt((2.5, -2.5), (w-2.5, -2.5), (2.5, -h+2.5), (w-2.5, -h+2.5)); b(f"M{w/2-6} {-h-14}H{w/2+6}V{-h-6}H{w/2-6}Z", "#d9cba8", 0, 1.1); s(f"M{w/2-4} {-h-11.5}H{w/2+4}M{w/2-4} {-h-8.7}H{w/2+1}", "#8c2f22", 1.2)
def crates():
    crate(33, 26, 19)
    with T(31, 2): crate(39, 30, 22)
    with T(13, -32): crate(29, 20, 16)
obj("crate", 60, 58, 5, 52, crate, "M36 0H48L56 -10V-28H36Z"); obj("crates", 92, 92, 6, 84, crates, "M70 2H82L90 -9V-28H70Z")
def barrier():
    box(74, 21, 12, "#8b928c", "#b4bab2")
    for x in (4, 28, 52): p(f"M{x} -4L{x+9} -17H{x+20}L{x+11} -4Z", "#e0a030"); s(f"M{x+1} -4.500L{x+10} -17", "#ffd27a", .9)
    s("M20 -20L23 -14L20 -9M58 -32L55 -27L58 -23M9 -30L14 -27", dark("#8b928c", .5), 1.3); p("M66 0L74 -7V0Z", "#5d6560"); s("M12 -33V-37M62 -33V-37", K, 3); s("M12 -33V-37M62 -33V-37", "#8d9a9c", 1.4)
obj("barrier", 102, 46, 5, 39, barrier, "M74 0H86L94 -10V-20H74Z")
def bwheels(w): [wheel(x, 9) for x in (24, 46, w-46, w-24)]
def boxcar(c, dk, lt, w=190):
    bwheels(w); b(f"M4 -13H{w-4}V-6H4Z", "#2b3336", 1.5, 2.2); b(f"M-3 -11H4V-7H-3ZM{w-4} -11H{w+3}V-7H{w-4}Z", GUNM, 0, 1.8)
    with T(0, -9):
        box(w, 41, 26, dk, c)
        for x in range(22, w-8, 24): s(f"M{x} -65V-43", dark(c, .4), 1.8); s(f"M{x+1.8} -65V-43", lt, .7, .6)
        for x in range(11, w-5, 11):
            if not 64 < x < w-64: s(f"M{x} -38V-3", dark(dk, .5), 1.5); s(f"M{x+1.5} -38V-3", c, .7, .7)
        b(f"M66 -39H{w-66}V-1H66Z", c, 2.5, 2.2, lt=lt); s(f"M{w/2} -38V-2", K, 2); s(f"M69 -36L{w/2-3} -4M{w/2+3} -4L{w-69} -36", dark(c, .35), 2.6); b(f"M{w/2-9} -24H{w/2-4}V-15H{w/2-9}Z", "#c5cfcd", 1, 1.4); s(f"M62 -41H{w-62}", K, 3.4); s(f"M62 -41H{w-62}", "#8d9a9c", 1.4)
        b("M16 -32H46V-18H16Z", lt, 0, 1.3); s("M20 -28H42M20 -23H36", dk, 1.8); rust(8, -34, 50, 30); rust(w-56, -34, 48, 30); rust(20, -64, w-40, 16); bolt(*[(x, -38) for x in (5, 58, w-58, w-5)], *[(x, -4) for x in (5, 58, w-58, w-5)])
        s(f"M{w-14} -36V-6M{w-6} -36V-6M{w-14} -30H{w-6}M{w-14} -22H{w-6}M{w-14} -14H{w-6}", K, 3); s(f"M{w-14} -36V-6M{w-6} -36V-6M{w-14} -30H{w-6}M{w-14} -22H{w-6}M{w-14} -14H{w-6}", "#b9a08a", 1.2)
obj("wagon_rust", 218, 90, 6, 83, boxcar, "M190 0H204L212 -14V-46H190Z", "#a05a3a", "#6c3a27", "#dba078"); obj("wagon_green", 218, 90, 6, 83, boxcar, "M190 0H204L212 -14V-46H190Z", "#6b7c5c", "#465440", "#a9b88c")
def flat(w=160):
    bwheels(w); b(f"M0 -45H{w}V-16H0Z", "#94714e", 0, 2.6); [s(f"M{x} -44V-17", "#5b412a", 1.5) for x in range(12, w, 12)]; s(f"M2 -43H{w-2}", "#c8a072", 1.4); b(f"M0 -17H{w}V-7H0Z", "#4d3a30", 2, 2.4); bolt(*[(x, -12) for x in range(8, w, 18)])
    for i in range(3):
        x, y, l = 16 + i*8, -58 + i*9, w - 32 - i*10; b(f"M{x} {y}H{x+l}V{y+9}H{x}Q{x-4} {y+4.5} {x} {y}Z", "#9aa09a", 3.5, 2, lt="#dde2da"); be(x+l, y+4.5, 3.8, 4.5, "#5b6462", 0, lw=1.6); e(x+l+.4, y+4.5, 2, 2.8, "#12181a"); s(f"M{x+20} {y+6}H{x+50}", "#6b4a34", 1.2, .7)
    for x in (46, w-52): s(f"M{x} -60V-18", K, 5); s(f"M{x} -60V-18", "#e0a030", 2.8)
obj("wagon_flat", 186, 70, 6, 62, flat, "M160 0H172L178 -12V-26H160Z")
FONT = lambda x, y, t, c, z=14: C.OUT.append(f'<text x="{x}" y="{y}" font-size="{z}" font-weight="700" text-anchor="middle" fill="{c}" stroke="none" font-family="Saira Condensed, Arial Narrow, Arial">{t}</text>')
def cont(c, dk, lt, label=""):
    w, d, h = 130, 30, 42; box(w, h, d, dk, c)
    for x in range(9, w-5, 7): s(f"M{x} {-h+5}V-4", dark(dk, .5), 1.8); s(f"M{x+1.9} {-h+5}V-4", c, .8, .8)
    for x in range(8, w-4, 14): s(f"M{x} {-h-d+4}V{-h-3}", dark(c, .35), 1.6); s(f"M{x+1.7} {-h-d+4}V{-h-3}", lt, .7, .6)
    b(f"M0 {-h}H{w}V{-h+4}H0Z", c, 0, 1.5); b(f"M0 -4H{w}V0H0Z", c, 0, 1.5)
    for x in (0, w-7):
        for y in (-7, -h): b(f"M{x} {y}H{x+7}V{y+7}H{x}Z", "#c5cfcd", 1.4, 1.5); e(x+3.500, y+3.500, 1.5, f=K)
    if label: b("M18 -32H70V-13H18Z", lite(lt, .3), 0, 1.6); FONT(44, -17.5, label, dk); s("M22 -29H26M62 -16H66", dk, 1.2)
    s("M94 -36V-6M108 -36V-6", K, 3.4); s("M94 -36V-6M108 -36V-6", "#aab5b6", 1.5); b("M91 -22H97V-17H91ZM105 -22H111V-17H105Z", STEEL, 0, 1.3); rust(76, -36, 48, 32); rust(8, -14, 40, 12); rust(10, -68, 110, 20)
CS = "M130 0H144L152 -14V-34H130Z"
obj("cont_red", 160, 84, 5, 78, cont, CS, "#b0573f", "#7a3a28", "#e0a184", "KAT-9"); obj("cont_teal", 160, 84, 5, 78, cont, CS, "#4c8f8d", "#2f605f", "#9fd0c6", "BAY 2"); obj("cont_ochre", 160, 84, 5, 78, cont, CS, "#c0943f", "#86672a", "#f0d08a")
def bollard(): b("M0 -18V-3Q8 3 16 -3V-18Z", "#39464a", 4, 2.4); p("M1.500 -12Q8 -8 14.500 -12V-7Q8 -3 1.500 -7Z", "#e0a030"); be(8, -20, 13, 7.500, "#566469", 4, lw=2.4, lt="#a9b6b8"); e(5, -23, 5, 2, "#c5d0d0"); s("M-3 -12Q8 -5 19 -12", K, 5); s("M-3 -12Q8 -5 19 -12", "#c8a878", 2.8); s("M1 -10L3 -8M7 -9L9 -7M13 -10L15 -9", "#7d6242", 1)
def barrel(c, dk, mark=0):
    b("M0 -31V-5Q12 5 25 -5V-31Z", dk, 6, 2.4, lt=c); p("M3 -27V-5Q6 -2 9 -1V-25Z", c, .9); [s(f"M1 {y}Q12.500 {y+9} 24 {y}", K, 3.2) or s(f"M1 {y-.6}Q12.500 {y+8.4} 24 {y-.6}", lite(c, .2), 1.3) for y in (-22, -12)]
    be(12.5, -32, 12.5, 7, c, 3, lw=2.4); e(12.5, -32, 9, 4.6, dark(c, .25)); be(16, -32.5, 2.8, 1.8, "#8d9a9c", 0, lw=1.3); rust(3, -26, 18, 20)
    if mark: b("M8 -9L13 -19L18 -9Z", "#ffcf5a", 0, 1.4); s("M13 -15.500V-12.500M13 -11V-10.800", K, 1.4)
def barrels():
    with T(13, -11): barrel("#a08a48", "#6c5a30")
    with T(-1, 0): barrel("#b0603c", "#743d28", 1)
    with T(28, 0): barrel("#6b8f8d", "#456462")
obj("bollard", 42, 44, 10, 36, bollard, "M2 2Q18 10 34 -2L30 -10L16 -6Z"); obj("barrel", 42, 50, 5, 43, barrel, "M4 2Q20 10 36 -3L34 -14L24 -6Z", "#b0603c", "#743d28", 1); obj("barrels", 70, 64, 5, 56, barrels, "M4 2Q40 12 64 -3L60 -14L52 -6Z")
def crane():
    box(64, 17, 34, "#59625f", "#7f8884"); [p(f"M{x} -2L{x+7} -13H{x+14}L{x+7} -2Z", "#e0a030") for x in (4, 24, 44)]
    q = "M26 -142L40 -120M40 -120L26 -98L40 -76L26 -54L40 -32"; b("M9 -38V-152H26V-38Z", "#b9842a", 3, 2.4, lt="#f0c860"); s(q, K, 6); s(q, "#a8701c", 3.2); b("M40 -14V-140H56V-14Z", "#d99f34", 3.5, 2.4, lt="#ffdc84")
    [s(f"M{x} {y}H{x+w}", dark("#b9842a", .4), 1.5) for x, w, top in ((10, 15, -38), (41, 14, -16)) for y in range(top-10, -136, -18)]
    b("M3 -162H65V-145H3Z", "#e8b040", 3, 2.6, lt="#fff0a8"); [p(f"M{x} -146.500L{x+8} -160.500H{x+14}L{x+6} -146.500Z", "#22292c") for x in (6, 20, 34, 48)]
    b("M42 -36H54V-20H42Z", "#16252b", 0, 1.6); p("M44 -34H48L45 -23H44Z", "#4c717c"); e(48, -128, 9, f="#ffe6a0", op=.3); be(48, -128, 3.6, c="#fff0c0", t=0, lw=1.6); s("M62 -146V-112", K, 3); s("M62 -146V-112", "#aab5b6", 1.2); s("M62 -112Q68 -108 64 -103Q59 -101 58 -106", K, 5); s("M62 -112Q68 -108 64 -103Q59 -101 58 -106", "#d8432f", 2.6); bolt((6, -45), (58, -45), (6, -22), (58, -22))
obj("crane", 96, 176, 6, 168, crane, "M64 0H78L84 -14V-34H64Z")
def sand():
    for row, (y, n, o) in enumerate(((-24, 3, 16), (-13, 4, 2), (-1, 4, 4))):
        for i in range(n):
            x = o + i*21; c = ("#a89873", "#94855f", "#b5a57e")[(i+row) % 3]; b(f"M{x} {y}Q{x-5} {y-14} {x+8} {y-14}H{x+15}Q{x+28} {y-13} {x+23} {y}Q{x+12} {y+3} {x} {y}Z", c, 4, 2.2, lt="#ddd0a8"); s(f"M{x+6} {y-9}H{x+15}", dark(c, .4), 1.1); s(f"M{x+20} {y-8}L{x+23} {y-9}", dark(c, .5), 1.6)
    s("M30 -26L33 -20L31 -16", "#6b5a3c", 1.3); p("M28 -17Q34 -14 38 -11L30 -10Z", "#d8c48a")
obj("sandbags", 114, 50, 7, 43, sand, "M88 1H100L104 -11L94 -19Z")
def cage():
    b("M0 0V-66H52V0Z", "#161d20", 0, 2.6); p("M2 -64H50V-46H2Z", "#39444a"); 
    with T(29, -14, .36, 0): C.rhead(big=False)
    p("M20 -8Q34 -14 48 -4V-2H18Z", "#3f3531")
    for y in (-45, -3, -24): s(f"M1 {y}H51", K, 5.4); s(f"M1 {y}H51", "#a7a39c", 2.8); s(f"M2 {y-.9}H50", "#dedad0", .8)
    for x in range(4, 52, 7): s(f"M{x} -64V-2", K, 4.2); s(f"M{x} -64V-2", "#8f8b84", 2.2); s(f"M{x+.6} -64V-2", "#d8d4ca", .7)
    b("M19 -32H33V-17H19Z", "#d99f34", 2.5, 2, lt="#ffe08a"); e(26, -26, 2.2, f=K); s("M26 -25V-21", K, 1.8)
obj("cage", 80, 78, 6, 71, cage, "M52 0H64L69 -12V-24H52Z")
def pillar():
    box(58, 58, 34, "#4a3a44", "#6f5b63")
    for y, xs in ((-44, (20, 46)), (-30, (10, 34)), (-16, (22, 48))): s(f"M1.500 {y}H56.500", "#2a1e26", 2); s(f"M1.500 {y+1.6}H56.500", "#6f5b63", .8); [s(f"M{x} {y}V{y+13}", "#2a1e26", 1.8) for x in xs]
    b("M-4 -66H62V-56H-4Z", "#836d76", 2.5, 2.4, lt="#b59ea6"); b("M7 -88H51V-66H7Z", "#5a4852", 0, 1.8); s("M12 -83H46M12 -77H46M12 -71H46", "#46363f", 1.4); p("M48 -10L57 -16V-2H46Z", "#33262d"); q = "M14 -5L24 -23L19 -33L30 -50L27 -57"; s(q, "#7ff5e6", 7, .22); s(q, "#7ff5e6", 2.6); s(q, "#eafffb", 1); s("M24 -23L32 -20M19 -33L12 -38", "#7ff5e6", 1.4)
obj("pillar", 92, 108, 10, 101, pillar, "M58 0H70L78 -14V-34H58Z")
def spikes():
    b("M0 -13H70V0H0Z", "#7a5638", 3, 2.4, lt="#b5875a"); s("M3 -5H40M30 -9H66", "#4a3020", 1.1)
    for x, d in ((4, -1), (16, 8), (28, 2), (40, 10), (53, 6)): y = -36-(x % 3)*3; b(f"M{x-1} -9L{x+d} {y}L{x+11} -9Z", "#aab0ac", 3, 2, lt="#f0f4ee"); (p(f"M{x+d-1.6} {y+9}L{x+d} {y+1}L{x+d+2.4} {y+9}L{x+d} {y+13}Z", "#8c2f26") if x % 8 == 4 or x == 40 else None)
    for x in (12, 36, 60): s(f"M{x} -13V0", K, 5); s(f"M{x} -13V0", "#8d9a9c", 2.6)
obj("spikes", 96, 54, 6, 47, spikes, "M70 0H82L85 -10H70Z")
def buffer():
    for x in (0, 24): b(f"M{x} -50H{x+12}V0H{x}Z", "#6b4f3c", 3, 2.4, lt="#a07c5c"); s(f"M{x+4} -30V-4M{x+8} -34V-12", "#46301f", 1.2)
    s("M12 -30L24 -10", K, 6); s("M12 -30L24 -10", "#8d9a9c", 3); b("M-5 -53H41V-33H-5Z", "#c0442f", 3, 2.6, lt="#f08a6a"); [p(f"M{x} -34.500L{x+8} -51.500H{x+15}L{x+7} -34.500Z", "#efe6d2") for x in (-2, 13, 26)]; s("M-5 -53H41V-33H-5Z", K, 2.6)
    for x in (4, 32): be(x, -43, 5.500, c="#59666a", t=2.5, lw=2, lt="#c5cfcd"); e(x, -43, 1.8, f="#d3dcda")
    e(18, -59, 9, f="#ff5a3a", op=.25); be(18, -58, 4, 4.500, "#ff5a3a", 2, lw=1.8, lt="#ffd0b0")
obj("buffer", 66, 74, 9, 67, buffer, "M36 0H48L52 -16V-32H36Z")
def cart(i):
    b("M-36 -13L-41 -35H41L36 -13Z", "#8a6440", 4, 2.6, lt="#c8976a"); s("M-39 -24H39", "#523722", 2.2); s("M-38 -29H38M-37 -18H36", "#6b4a2e", 1)
    with T(-29, -34, .72): crate()
    b("M0 -51H28V-34H0Z", "#5f8487", 3, 2.2, lt="#a9cbc8"); s("M1 -46H27", "#35505a", 1.6); b("M8 -49H20V-37H8Z", "#efe6d2", 0, 1.3); p("M12.500 -48H15.500V-44.500H19V-41.500H15.500V-38H12.500V-41.500H9V-44.500H12.500Z", "#c8432a")
    s("M38 -31L47 -43H52", K, 6); s("M38 -31L47 -43H52", "#aab5b6", 3); s("M-24 -36Q0 -60 30 -36", K, 3.6); s("M-24 -36Q0 -60 30 -36", "#d8c48a", 1.8)
    for x in (-21, 21):
        be(x, -8, 11.500, c="#2a2320", t=3, lw=2.4); be(x, -8, 8, c="#94714e", t=2, lw=1.4)
        for j in range(3): a = i*math.pi/9 + j*math.pi/3; s(f"M{x-7*math.cos(a):.1f} {-8-7*math.sin(a):.1f}L{x+7*math.cos(a):.1f} {-8+7*math.sin(a):.1f}", "#4a3020", 1.7)
        be(x, -8, 2.8, c="#c5cfcd", t=0, lw=1.3)
for i in range(3): add(f"cart_{i}", 106, 88, 48, 80, 1, 0, 0, draw(cart, i))
for i in range(FR): add(f"cart_w{i}", 106, 88, 48, 80, 1, 0, 0, draw(cart, i))
def supply():
    b("M-23 -24H23V0H-23Z", "#4f7364", 3, 2.6, lt="#8fb3a0"); b("M-23 -43H23V-24H-23Z", "#7fa592", 2.5, 2.6, lt="#c3dccb"); p("M-6.500 -41.500H6.500V-1.500H-6.500Z", "#efe6d2"); s("M-6.500 -42V-1M6.500 -42V-1", dark("#4f7364"), 1.2); s("M-23 -24H23", K, 3); b("M-4 -28H4V-20H-4Z", "#d99f34", 1.5, 1.8)
    p("M-2 -17H2V-13H6V-9H2V-5H-2V-9H-6V-13H-2Z", "#d2341f"); [b(f"M{x} -20H{x+9}V-15H{x}Z", "#22292c", 0, 1.4) for x in (-20, 11)]; bolt((-20, -4), (20, -4), (-20, -39), (20, -39)); s("M-23 -8H-7M7 -8H23", dark("#4f7364"), 1.2)
add("supply", 64, 66, 32, 57, 1, 0, 0, sh("M22 0H34L40 -10V-20H22Z") + draw(supply), "")
def acid(): be(0, 0, 7.500, c="#a8d83a", t=3, lw=1.8, dk="#5f8a1e", lt="#e6ff9c"); e(-2, -3, 2.2, 1.8, "#f6ffd0"); e(3, 2, 1.2, f="#e6ff9c")
add("acid", 20, 20, 10, 10, 1, 0, 0, draw(acid))
def nut(): b("M-7 1L-4 -7H4L7 1L0 6Z", "#ffc93a", 2.5, 1.8, dk="#b57e14", lt="#fff0a8"); e(0, -1, 2, f="#7a5410"); s("M-3 -5L2 -5.500", "#fffbe0", 1)
add("scrap", 22, 20, 11, 11, 1, 0, 0, draw(nut))

# ---------------------------------------------------------------- gear update: harpoon in the hands, its hook, the scrap turret
def g_harpoon():
    b("M-24 -3L-6 -5V6L-22 9Z", WOOD, 3, 2.4); b("M-8 -8H22V6H-8Z", GUNM, 3.5, 2.6); be(4, 8, 7.5, 7, "#d9a441", 3, lw=2.2, lt="#ffe08a"); [e(4, 8, r, st="#7a5410", w=1.1) for r in (5, 2.6)]
    b("M22 -5H46V1H22Z", STEEL, 2, 2.2); b("M18 -14L24 -14L27 9L21 9Z", "#c8432a", 2, 2.2, lt="#f08a6a"); s("M-4 -5H18", "#93a1a4", 1.2); sleeve(-5, 7); hold(-5, 7, 1); hold(29, 5, .9)
def hook(): b("M-12 -1.6H6V1.6H-12Z", "#8a979a", 1, 1.6); b("M4 -6L15 0L4 6L6.500 0Z", "#e6ecea", 1.5, 1.8, lt="#ffffff"); s("M5 -5L-1 -8M5 5L-1 8", K, 3.6); s("M5 -5L-1 -8M5 5L-1 8", "#c5cfcd", 1.6)
add("hand_harpoon", 72, 42, 24, 21, .5, 0, 2, draw(g_harpoon), "gun"); add("t_hook", 34, 24, 15, 12, 1, 0, 0, draw(hook))
def turret():
    for x0, x1, y in ((-3, -15, 4), (3, 15, 4), (0, 1, 8)): s(f"M{x0} -13L{x1} {y}", K, 6.4); s(f"M{x0} -13L{x1} {y}", "#6d7a7e", 3.2); be(x1, y, 3, 2, "#22292c", 0, lw=1.4)
    b("M-8 -20H8L10 -11H-10Z", "#a05a3a", 3, 2.4, lt="#dba078"); bolt((-6, -14), (6, -14)); s("M-3 -19V-12", "#6c3a27", 1.2)
def turret_gun():
    b("M-13 -7H7V6H-13Z", "#8d9492", 4, 2.4, lt="#dfe6e2"); p("M-12 -1L6 -3V1L-12 3Z", "#e0a030"); b("M7 -5H22V-1.500H7ZM7 1H22V4.500H7Z", GUNM, 1.2, 2); b("M20 -6H25V5.500H20Z", STEEL, 1, 1.8); be(-4, -9, 4.5, 3.6, "#7ff5e6", 1.5, lw=1.8, lt="#ffffff"); bolt((-11, 4), (4, 4))
add("t_turret", 46, 40, 23, 27, 1, 0, 0, draw(turret)); add("t_turret_gun", 52, 30, 20, 15, 1, 0, 0, draw(turret_gun))

# ---------------------------------------------------------------- the deep line: metro car, column, bench; the siren in the hands
def metro(w=210):
    bwheels(w); b(f"M4 -13H{w-4}V-6H4Z", "#2b3336", 1.5, 2.2)
    with T(0, -9):
        box(w, 46, 24, "#4b3b5e", "#c9bfa6"); b(f"M0 -46H{w}V-28H0Z", "#d9cfb6", 0, 2); s(f"M2 -25H{w-2}", "#d9b45a", 3)
        for x in range(12, w-24, 33):
            door = x in (45, 144)
            if door: b(f"M{x} -44H{x+24}V-2H{x}Z", "#6a5583", 2, 2, lt="#9a83b5"); s(f"M{x+12} -43V-3", K, 1.8)
            b(f"M{x+2} -42H{x+22}V-27H{x+2}Z", "#ffdf8a" if x != 111 else "#2a3340", 1.5, 1.8, dk="#d9973c", lt="#fff6cf")
        FONT(w-20, -11, "9", "#e4dccb", 15); s(f"M8 -58H{w-8}M8 -63H{w-8}", "#8d8468", 1.3); rust(20, -20, 60, 16); bolt((5, -5), (w-5, -5), (5, -40), (w-5, -40))
obj("metro", 238, 92, 6, 84, metro, "M210 0H224L232 -14V-48H210Z")
def column():
    b("M-3 -10H33V0H-3Z", "#6b6480", 2.5, 2.2); b("M2 -92H28V-10H2Z", "#b9ad93", 7, 2.4, lt="#e9dfc4"); s("M2 -30H28M2 -50H28M2 -70H28M15 -30V-11M9 -50V-31M21 -50V-31M15 -70V-51", "#8b806a", 1.2)
    b("M2 -40H28V-30H2Z", "#4b3b5e", 2, 1.8); b("M-4 -100H34V-90H-4Z", "#6b6480", 2, 2.4, lt="#a59cc0"); b("M0 -114H30V-100H0Z", "#565070", 0, 1.8); s("M4 -108H26", "#38334c", 1.4)
obj("column", 60, 130, 8, 122, column, "M32 0H44L52 -10V-26H32Z")
def bench():
    for x in (6, 52): b(f"M{x-2} -14H{x+3}V0H{x-2}Z", GUNM, 1, 1.8)
    b("M0 -20H60V-12H0Z", "#94693f", 1.5, 2.2, lt="#c39460"); b("M0 -34H60V-24H0Z", "#a87a4b", 1.5, 2.2, lt="#d2a673"); s("M8 -25V-19M52 -25V-19", K, 3)
obj("bench", 80, 46, 5, 40, bench, "M60 0H68L72 -8V-18H60Z")
def g_siren():
    b("M-14 -7H18V7H-14Z", GUNM, 3.5, 2.6); b("M-22 -4L-12 -6V5L-22 6Z", WOOD, 2, 2.2); b("M18 -5L44 -17V17L18 5Z", "#c8432a", 5, 2.6, lt="#f08a6a"); b("M42 -19H48V19H42Z", "#e4dccb", 1.5, 2.2); e(47, 0, 2.4, 13, "#3a1712"); s("M24 -6V6M31 -9V9", dark("#c8432a", .4), 1.6)
    be(0, -10, 6, 5, "#ffcf4a", 2, lw=2, lt="#fff3b8"); s("M-9 -3H12", "#93a1a4", 1.2); sleeve(-5, 9); hold(-5, 9, 1); hold(14, 9, .85)
add("hand_siren", 66, 42, 24, 21, .5, 0, 2, draw(g_siren), "gun")

# ---------------------------------------------------------------- one picture
W = 1360; x = y = row = 0; man = {}; body = ""
for n, w, h, ax, ay, c in sorted(S, key=lambda q: -q[2]):
    if x + w + 2 > W: x = 0; y += row + 2; row = 0
    man[n] = [x*Z, y*Z, w*Z, h*Z, ax, ay]; body += f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="{-ax} {-ay} {w} {h}">{c}</svg>'; x += w + 2; row = max(row, h)
HT = y + row + 2
def edge(i, r, d): return f'<filter id="{i}" x="-15%" y="-15%" width="130%" height="130%"><feComponentTransfer in="SourceAlpha" result="A"><feFuncA type="linear" slope="5" intercept="-3.4"/></feComponentTransfer><feMorphology in="A" operator="dilate" radius=".55" result="a"/><feFlood flood-color="#0a1012"/><feComposite in2="a" operator="in" result="o"/><feOffset in="A" dx="-{d}" dy="{d}" result="b"/><feComposite in="A" in2="b" operator="out" result="e"/><feFlood flood-color="#ffd9ac" flood-opacity="{r}"/><feComposite in2="e" operator="in" result="l"/><feMerge><feMergeNode in="o"/><feMergeNode in="SourceGraphic"/><feMergeNode in="l"/></feMerge></filter>'
open(H + "/detail.html", "w").write(f'<!DOCTYPE html><body style="margin:0;background:transparent;overflow:hidden"><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{HT}" viewBox="0 0 {W} {HT}" style="display:block"><defs>{edge("fig", .5, .7)}{edge("gun", .5, .4)}</defs>{body}</svg>')
out = sys.argv[1] if len(sys.argv) > 1 else H + "/../art"; json.dump(man, open(out + "/pack_detail.json", "w")); print(W, HT)
