"""python3 bake/pack_rooms.py -> art/pack_rooms.*: Station Nine cut open. rooms_shell is the house without its rooms, room_<name>_<level> are the rooms
(0 broken, 1 patched, 2 good, 3 complete), rooms_roof_<n> is what stands on the roof. The places are in content/rooms.gd (AT)."""
import json, os, random, re, subprocess, sys, math
H = os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode = True
src = open(H + "/detail.py").read(); D = {"__file__": H + "/detail.py", "__name__": "detail"}
exec(src[:src.index("# ---------------------------------------------------------------- one picture")], D)      # its pencils and objects, nothing is written
b, p, s, e, be, dark, lite, T, draw, crate, wheel, FONT = (D[k] for k in ("b", "p", "s", "e", "be", "dark", "lite", "T", "draw", "crate", "wheel", "FONT"))
_parse = D["C"].parse
def absolute(d):      # the pencils only know M L Q C H V Z: small letters and T are turned into those
    o = ""; x = y = sx = sy = 0; cx = cy = None
    for c, a in re.findall(r"([A-Za-z])([^A-Za-z]*)", d):
        v = [float(q) for q in re.findall(r"-?\d*\.?\d+", a)]; C_ = c.upper(); rel = c != C_
        if C_ == "Z": o += "Z"; x, y = sx, sy; cx = None; continue
        n = {"M": 2, "L": 2, "H": 1, "V": 1, "Q": 4, "T": 2, "C": 6}[C_]
        for i in range(0, len(v), n):
            q = v[i:i+n]
            if C_ == "H": x = q[0] + (x if rel else 0); o += f"H{x:.2f}"; cx = None; continue
            if C_ == "V": y = q[0] + (y if rel else 0); o += f"V{y:.2f}"; cx = None; continue
            if rel: q = [w + (x, y)[j % 2] for j, w in enumerate(q)]
            if C_ == "T": q = [2*x - cx, 2*y - cy] + q if cx is not None else [x, y] + q
            o += {"M": "M" if i == 0 else "L", "L": "L", "Q": "Q", "T": "Q", "C": "C"}[C_] + " ".join(f"{w:.2f}" for w in q)
            if len(q) == 4: cx, cy = q[0], q[1]
            else: cx = None
            x, y = q[-2:]
            if C_ == "M" and i == 0: sx, sy = x, y
    return o
D["C"].parse = lambda d: _parse(absolute(d) if re.search("[a-zT]", d) else d)
K = "#10171a"; GUNM = "#3f4a4e"; STEEL = "#7d898c"; OAK = "#94693f"; OAKL = "#c39460"; BRASS = "#d99f34"; BONE = "#efe6d2"; RED = "#c0392b"; RIFT = "#7ff5e6"
R = random.Random(9)
def rect(x, y, w, h, c, t=2, lw=2, **q): b(f"M{x} {y}H{x+w}V{y+h}H{x}Z", c, t, lw, **q)
def fill(x, y, w, h, c, op=1): p(f"M{x} {y}H{x+w}V{y+h}H{x}Z", c, op)
def line(d, c, w=2, o=2.2): s(d, K, w + o); s(d, c, w)
def cross(x, y, k, c="#3f9a55"): p(f"M{x-k} {y-3*k}H{x+k}V{y-k}H{x+3*k}V{y+k}H{x+k}V{y+3*k}H{x-k}V{y+k}H{x-3*k}V{y-k}H{x-k}Z", c)

# ---------------------------------------------------------------- walls, floor and light, the same in every room
def bricks(x, y, w, h, c="#7a4334"):
    fill(x, y, w, h, c)
    for i in range(int(h // 6) + 1):
        if y + i*6 < y + h: s(f"M{x} {y+i*6}H{x+w}", dark(c, .5), 1)
        for j in range(int(w // 13) + 1):
            u = x + j*13 + (i % 2)*6.5
            if u < x + w and y + i*6 + 6 <= y + h: s(f"M{u} {y+i*6}V{y+i*6+6}", dark(c, .5), 1)
def hole(x, y, k, seed):      # plaster has come off
    r = random.Random(seed); q = [(x + math.cos(a*math.pi/5)*k*(.75 + r.random()*.5), y + math.sin(a*math.pi/5)*k*.62*(.75 + r.random()*.5)) for a in range(10)]
    d = "M" + "L".join(f"{u:.1f} {v:.1f}" for u, v in q) + "Z"; p(d, "#6b3c30"); s(d, "#2b2622", 1.6)
    for i in (-1, 0, 1): s(f"M{x-k*.55:.1f} {y+i*k*.24:.1f}H{x+k*.55:.1f}M{x+(i*k*.4):.1f} {y+i*k*.24:.1f}V{y+(i+1)*k*.24:.1f}", "#40261f", 1)
def crack(x, y, seed, n=5):
    r = random.Random(seed); d = f"M{x} {y}"
    for _ in range(n): x += r.randint(-6, 7); y += r.randint(4, 9); d += f"L{x} {y}"
    s(d, "#22292a", 1.3)
def room(w, h, lv, tint, floor, seed):
    base = ["#4c524f", "#6a6d64", dark(tint, .16), tint][lv]; fill(0, 0, w, h, base); y = h - 40
    if lv >= 2: fill(0, y, w, 30, dark(base, .3)); s(f"M0 {y}H{w}", lite(base, .3) if lv == 2 else BONE, 1.6 if lv == 2 else 2.4)
    for i in range(1, int(w // 46) + 1): s(f"M{i*46} 0V{h-10}", dark(base, .2), 1) if lv < 2 else None
    fl = ["#3a3835", "#54493d", floor, lite(floor, .14)][lv]; fill(0, h - 11, w, 11, fl); s(f"M0 {h-11}H{w}", K, 1.6)
    for x in range(8, w, 21): s(f"M{x} {h-10}L{x-5} {h}", dark(fl, .35), 1)
    if lv == 0:
        hole(w*.24, h*.3, 17, seed); hole(w*.8, h*.55, 13, seed + 1); crack(w*.5, 2, seed + 2, 6); crack(w*.92, 4, seed + 3)
        s(f"M0 16Q9 13 15 0M0 9Q5 7 8 0M0 0L13 12", "#8d9691", .8, .7)
    if lv == 1:
        hole(w*.86, h*.3, 9, seed + 1)
        with T(w*.24, h*.24, 1, -4): rect(-17, -10, 34, 8, "#8a6440", 1, 1.6); rect(-15, -1, 31, 8, "#7a5636", 1, 1.6); e(-13, -6, 1); e(13, -6, 1); e(-11, 3, 1); e(12, 3, 1)
def rubble(x, y, n, seed):
    r = random.Random(seed)
    for _ in range(n):
        u, k = x + r.randint(0, 44), 2.5 + r.random()*4; b(f"M{u-k} {y}L{u-k*.5} {y-k}L{u+k*.4} {y-k*1.2}L{u+k} {y}Z", r.choice(("#7a4334", "#7d7a70", "#5d605b")), 1.4, 1.5)
def bulb(x, lv, l=16):      # hanging lamp: bare bulb, then a shade
    s(f"M{x} 0V{l}", K, 1.6)
    if lv == 0: s(f"M{x} {l}L{x+3} {l+5}", K, 1.4); return
    p(f"M{x-6} {l+5}L{x-34-lv*5} 92H{x+34+lv*5}L{x+6} {l+5}Z", "#ffe2a0", .05 + .035*lv)
    if lv > 1: b(f"M{x-9} {l+7}L{x-4} {l}H{x+4}L{x+9} {l+7}Z", "#3e5a52" if lv == 2 else RED, 1.5, 1.8)
    e(x, l + (9 if lv > 1 else 4), 3.2, 3, "#ffe9b0", st=K, w=1.2)
def shade_of(w, h, lv):      # how dark it still is
    if lv < 2: fill(0, 0, w, h, "#0b1216", [.42, .17][lv])
    p(f"M0 0H{w}V5H0Z", "#0b1216", .35); p(f"M0 0H4V{h}H0Z", "#0b1216", .3)
def window(x, y, w, h, lv, boards=True):
    rect(x - 3, y - 3, w + 6, h + 6, "#5d5148" if lv < 2 else "#d8ccb0", 1, 1.8); fill(x, y, w, h, ["#131c21", "#22363f", "#3d6474", "#ffd98c"][lv]); s(f"M{x+w/2} {y}V{y+h}M{x} {y+h/2}H{x+w}", K if lv < 2 else "#8d8168", 1.6)
    if lv == 3: p(f"M{x} {y}H{x+w}V{y+h*.45}Q{x+w/2} {y+h*.7} {x} {y+h*.45}Z", "#fff0c0", .7)
    if lv == 0 and boards:
        with T(x + w/2, y + h/2, 1, 14): rect(-w*.72, -4, w*1.44, 6, "#6b4d33", 1, 1.6)
        with T(x + w/2, y + h/2, 1, -17): rect(-w*.72, 1, w*1.44, 6, "#7a5636", 1, 1.6)
    if lv == 1: s(f"M{x+2} {y+2}L{x+w-3} {y+h-3}M{x+w-2} {y+3}L{x+3} {y+h-2}", "#c9bfa0", 1.8)
def plant(x, y, k=1):
    with T(x, y, k):
        for d in ("M0 -9Q-9 -12 -10 -21Q-2 -19 0 -9", "M0 -9Q9 -13 9 -23Q1 -20 0 -9", "M0 -9Q-3 -19 1 -27Q6 -19 0 -9"): b(d + "Z", "#5a9a55", 1.5, 1.6, lt="#a8d880")
        b("M-6 -10H6L4 0H-4Z", "#b0623c", 2, 1.8)
def picture(x, y, w, h, c): rect(x, y, w, h, "#a87a4b", 1, 1.6); fill(x + 2.5, y + 2.5, w - 5, h - 5, c)
def cans(x, y, n, seed=1):
    r = random.Random(seed)
    for i in range(n): c = r.choice(("#c8432a", "#4f8a8b", "#d99f34", "#7f9a5a")); rect(x + i*8, y - 9, 6.5, 9, c, 1, 1.4); fill(x + i*8 + 1, y - 6, 4.5, 3, BONE)
def pole(h, top, lv):
    x = 206; c = ["#6b5a40", "#8a7340", "#c99a3c", "#f0bb4a"][lv]
    s(f"M{x} {0 if not top else 6}V{h-8}", K, 6.4); s(f"M{x} {0 if not top else 7}V{h-8}", c, 3.8); s(f"M{x+.8} 8V{h-12}", lite(c, .5), 1)
    if top: e(x, h - 6, 15, 4, "#0c1215", st=K, w=1.6); [line(f"M{x+u} {h-6}V{h-25}", "#8a979a", 1.4, 1.8) for u in (-16, 16)] if lv else None; line(f"M{x-16} {h-25}H{x-6}M{x+6} {h-25}H{x+16}", "#8a979a", 1.4, 1.8) if lv else None; s(f"M{x} {h-26}V{h-6}", c, 3.8)
    else: e(x, h - 7, 11, 3.2, "#2b3539", st=K, w=1.5)

# ---------------------------------------------------------------- the engine bay
def engine(lv):      # looks right, 0 at the back wheels, y 0 = floor
    c = ["#6d4a40", "#8e4a3c", "#b8372a", "#d23a2a"][lv]; l = ["#8f6f60", "#b87a66", "#e8705a", "#ff9a7e"][lv]; d = dark(c, .3)
    if lv == 0:
        for x in (22, 104): rect(x - 10, -8, 20, 8, "#7a4334", 1, 1.6); s(f"M{x-10} -4H{x+10}M{x} -8V-4", "#40261f", 1)
    if lv >= 2:      # ladder on the roof
        line("M4 -58H112M4 -51H112", "#b9c4c4", 2); [s(f"M{x} -57V-52", "#b9c4c4", 1.6) for x in range(10, 110, 9)]
    b("M0 -46H86V-10H0Z", c, 4, 2.4, lt=l); b("M86 -52H112L126 -32H138V-10H86Z", c, 4, 2.4, lt=l)
    b("M92 -47H109L118 -32H92Z", ["#1a2226", "#22343b", "#5f8d99", "#a8dbe0"][lv], 0, 1.8)
    if lv == 0: s("M96 -45L103 -38L99 -33M103 -38L111 -37", "#8fa3a6", 1.1)
    else: p("M95 -34L103 -46H107L99 -34Z", "#ffffff", .3)
    for x in (5, 32, 59):      # lockers
        if lv == 0 and x == 32: fill(x, -40, 23, 18, "#151b1d"); s(f"M{x} -40H{x+23}V-22H{x}Z", K, 1.6); continue
        rect(x, -40, 23, 18, ["#574a44", "#7c6a60", "#aab4b4", "#d5dcda"][lv], 1.5, 1.6); [s(f"M{x+2} {y}H{x+21}", dark("#8d9696", .3), .9) for y in (-36, -32, -28)]
    if lv >= 2: fill(1.5, -19, 134, 4, BONE)
    if lv == 1: p("M8 -20L24 -21L20 -13L6 -14ZM70 -46H84V-34L74 -38ZM100 -30H116V-20L104 -18Z", "#9aa09a"); s("M126 -32L116 -52", K, 3.4); s("M126 -32L116 -52", c, 1.6)
    if lv == 0: D["rust"](4, -44, 76, 26); D["rust"](90, -30, 40, 14); s("M112 -52L126 -60", K, 3); fill(120, -30, 16, 9, "#151b1d")
    if lv >= 1: e(134, -24, 4, 4.4, "#ffe9a8" if lv == 3 else "#8d9a98", st=K, w=1.6)
    if lv == 3: p("M136 -28L168 -40V-4L136 -20Z", "#ffe9a8", .2)
    if lv >= 2: e(102, -18, 8, 8, "#20323a", st=BONE, w=1.6); FONT(102, -14, "9", BONE, 12)
    if lv >= 1:      # siren
        rect(94, -57, 10, 5, GUNM, 1, 1.5); b("M95 -57Q95 -64 99 -64Q103 -64 103 -57Z", ["", "#4a5a60", "#3f6f8a", "#5fc8ff"][lv], 1, 1.5)
        if lv == 3: e(99, -61, 13, f="#5fc8ff", op=.2)
    rect(-4, -13, 144, 5, GUNM, 1, 1.8)
    for x in (22, 104):
        p(f"M{x-15} -8Q{x-14} -23 {x} -23Q{x+14} -23 {x+15} -8Z", "#0c1215")
        if lv: 
            with T(0, -7): wheel(x, 10.5)
    if lv == 3:      # hose and brass
        be(44, -31, 8.5, c="#c9a96a", t=2, lw=1.8); s("M44 -31m0 0", K, 1); e(44, -31, 5, f="none", st="#8a6a35", w=1.3); e(44, -31, 1.8); s("M1 -44H84", "#ffc3ac", 1.2)
def bay(lv):
    w, h = 230, 102; room(w, h, lv, "#8a8f84", "#6f716b", 11)
    fill(6, h-11, 150, 11, ["#33312e", "#4a4640", "#5c5e5a", "#6f716d"][lv]); 
    if lv > 1: [p(f"M{x} {h-11}h7l-5 11h-7Z", "#e0a030") for x in range(12, 156, 14) if x < 24 or x > 146]
    # rack for the traps
    if lv == 0: s("M168 30H196", K, 4); s("M168 30H190", "#6b4d33", 2.4); rubble(150, h-6, 6, 3); rubble(8, h-4, 3, 8)
    else:
        rect(166, 22, 28, 44, ["", "#5f4a35", "#6b5a45", "#7f6a4c"][lv], 1.5, 1.8); s("M167 36H193M167 50H193", K, 2)
        for i in range([0, 1, 3, 6][lv]):
            x, y = 173 + (i % 2)*14, 34 + (i // 2)*14; b(f"M{x-5} {y-2}H{x+5}V{y+1}H{x-5}Z", OAKL, 0, 1.2); s(f"M{x-4} {y-2}Q{x} {y-10} {x+4} {y-2}", K, 2.8); s(f"M{x-4} {y-2}Q{x} {y-10} {x+4} {y-2}", "#c5cfcd", 1.4)
    if lv >= 2: picture(170, 6, 20, 12, "#c8432a")
    bulb(60, lv, 10); 
    if lv > 1: bulb(140, lv, 10)
    with T(14, h - 6): engine(lv)
    if lv == 1:
        line(f"M150 {h-8}L160 {h-34}", "#b9c4c4", 2.4)
        with T(150, h - 5, .6): crate(26, 18, 10)
    if lv == 0:      # a sheet over the back
        b("M10 48L64 46L70 66L60 72L48 66L34 74L20 66L8 74Z", "#7d7a6a", 4, 1.8, lt="#a8a48e")
    if lv == 3: [be(177 + i*5, h - 10, 5.5, c="#c9a96a", t=1.5, lw=1.5) for i in (0, 1)]
    pole(h, False, lv); shade_of(w, h, lv)

# ---------------------------------------------------------------- the workshop
def hammer(x, y, r=0, c="#8d999c"):
    with T(x, y, 1, r): line("M0 0V13", OAKL, 2, 1.8); rect(-5, -4, 10, 5, c, 1, 1.4)
def wrench(x, y, r=0):
    with T(x, y, 1, r): line("M0 0V13", "#aab5b6", 2.2, 1.8); e(0, -1, 3.6, f="#aab5b6", st=K, w=1.5); p("M-1.5 -5H1.5V-1H-1.5Z", "#22292c")
def saw(x, y):
    with T(x, y): b("M0 0H7V6H0ZM7 1L25 3V7L7 6Z", "#c5cfcd", 1, 1.4); b("M-2 -1H7V7H-2Z", OAK, 1, 1.4)
def shop(lv):
    w, h = 132, 102; room(w, h, lv, "#6f8a86", "#8a6a48", 21); f = h - 7
    if lv == 0:
        s("M20 26H86", "#33312e", 3); [e(x, 26, 1.4, f="#8d9691") for x in (26, 40, 54, 68, 82)]; e(41, 34, .1); hammer(68, 30, 8, "#6d706c")
        with T(8, f, 1, 9): rect(0, -26, 62, 6, "#6b4d33", 1.5, 1.8); rect(4, -20, 6, 20, "#5b402a", 1, 1.6)
        with T(60, f, 1, 60): rect(-3, -22, 6, 22, "#5b402a", 1, 1.6)
        rubble(70, f, 6, 5); rubble(4, f + 3, 3, 6)
    else:
        rect(14, 16, 72, 30, ["", "#6b5a45", "#8a6f4c", "#a8875a"][lv], 1.5, 1.8); [e(x, y, .8, f="#4a3a2a") for x in range(20, 84, 8) for y in (21, 41)]
        hammer(24, 26); wrench(38, 25)
        if lv >= 2: saw(48, 24); wrench(80, 25, 8); hammer(56, 35, -80); wrench(68, 36, -86)
        if lv == 1: [(rect(x, f - 20, 20, 20, OAK, 2, 1.8), s(f"M{x+2} {f-18}L{x+18} {f-2}", "#5f4229", 2.4)) for x in (12, 62)]
        else: [rect(x, f - 24, 7, 24, "#6b4d33", 1.5, 1.8) for x in (12, 80)]; rect(24, f - 20, 26, 14, "#8a6440", 1.5, 1.7); s(f"M34 {f-13}H40", BRASS, 2.4); s(f"M20 {f-4}H80", K, 2)
        rect(6, f - 29, 86, 7, "#a87a4b" if lv > 1 else "#7d5c3c", 2, 2, lt="#dcb07c")
        rect(66, f - 41, 16, 7, GUNM, 1.5, 1.7); rect(70, f - 35, 8, 6, GUNM, 1, 1.6); line(f"M80 {f-38}H88", "#b9c4c4", 1.8)
        if lv == 1: b(f"M24 {f-29}L28 {f-38}H42L46 {f-29}Z", "#8c5a3a", 2, 1.7)
        if lv >= 2:      # a vest on the bench, plates being fitted
            b(f"M22 {f-30}V{f-47}L28 {f-50}L33 {f-45}L38 {f-50}L44 {f-47}V{f-30}Z", "#6f7c5a", 2.5, 1.8); rect(27, f - 42, 12, 9, "#aab5b6", 1.5, 1.5)
            be(112, f - 9, 9, c="#5f6c70", t=2, lw=1.8); rect(104, f - 6, 16, 7, GUNM, 1, 1.7); e(112, f - 9, 3, f=BRASS, st=K, w=1.3)
    if lv == 3:      # the stand with a finished suit, and sparks
        with T(112, f - 18): 
            line("M0 0V-40", OAKL, 2.4); b("M-13 -30L-7 -36H7L13 -30L10 -9H-10Z", "#59707a", 3, 2, lt="#a9c8ce"); b("M-6 -25H6V-13H-6Z", "#8fa3a6", 1.5, 1.5); s("M-10 -11H10", BRASS, 2.4); b("M-9 -37Q-10 -51 0 -51Q10 -51 9 -37L5 -40H-5Z", "#59707a", 2.5, 2, lt="#a9c8ce"); s("M-6 -43H6", K, 2.4)
        [s(f"M{x} {y}l{dx} {dy}", "#ffd56a", 1.2) for x, y, dx, dy in ((101, f-10, -6, -3), (102, f-13, -4, -6), (100, f-7, -7, 1))]; picture(96, 8, 30, 18, "#e4dccb"); s("M100 13H121M100 17H115M100 21H119", "#59707a", 1.3)
    bulb(50, lv, 6); shade_of(w, h, lv)

# ---------------------------------------------------------------- the kitchen
def pot(x, y, k=1, c=STEEL):
    with T(x, y, k): b("M-9 -11H9L8 0H-8Z", c, 2.5, 1.8, lt="#dfe6e4"); s("M-12 -9H-9M9 -9H12", K, 2.4); rect(-10, -13.5, 20, 3, lite(c, .2), 0, 1.6); e(0, -15, 1.7, f=BRASS, st=K, w=1.1)
def kitchen(lv):
    w, h = 134, 102; room(w, h, lv, "#8f9a72", "#a08a68", 31); f = h - 7
    if lv == 0:
        line("M96 0V34H112", "#6b5a48", 4); [p(f"M112 {y-3}Q114.500 {y+1} 112 {y+2}Q109.500 {y+1} 112 {y-3}Z", "#8fc3d6") for y in (44, 58, 72)]; e(112, f + 2, 15, 3, "#4a6a74", op=.8)
        rect(16, f - 32, 34, 32, "#5b5f5d", 3, 2); fill(21, f - 21, 24, 15, "#121819")
        with T(21, f - 5, 1, 24): rect(0, 0, 25, 4, "#6d706c", 1, 1.6)
        D["rust"](18, f - 30, 28, 24); s("M62 34H88", K, 4); s("M62 34H88", "#6b4d33", 2.4); s("M88 34L90 48", K, 2); rubble(56, f, 4, 7)
    elif lv == 1:
        with T(14, f, .95): crate(36, 22, 9)
        e(31, f - 31, 12, 3, "#2b3539", st=K, w=1.5); p(f"M22 {f-32}Q27 {f-42} 31 {f-33}Q35 {f-42} 40 {f-32}Z", "#ff9a3c"); pot(31, f - 36); rect(60, 30, 36, 5, "#8a6440", 1, 1.7); cans(64, 30, 3, 4)
        b(f"M100 {f}V{f-22}Q100 {f-26} 104 {f-26}H118Q122 {f-26} 122 {f-22}V{f}Z", "#4f7f94", 3, 2, lt="#9cc6d4"); s(f"M101 {f-8}H121M101 {f-18}H121", K, 1.4); line(f"M100 {f-6}H95V{f-3}", BRASS, 2, 1.8)
    else:
        line("M26 0V40", "#6d797c", 7); rect(10, f - 40, 40, 40, ["", "", "#4c5f60", "#3f7a72"][lv], 3, 2, lt="#9cc8bc"); rect(8, f - 43, 44, 5, GUNM, 1, 1.8); fill(16, f - 24, 28, 15, "#1a1512"); p(f"M19 {f-10}Q22 {f-21} 27 {f-13}Q31 {f-24} 35 {f-13}Q39 {f-19} 41 {f-10}Z", "#ff9a3c"); s(f"M16 {f-24}H44V{f-9}H16Z", K, 1.8); [e(x, f - 33, 2, f=BONE, st=K, w=1.1) for x in (17, 25, 33, 41)]
        pot(20, f - 43, .85, "#c8432a" if lv == 3 else STEEL); pot(40, f - 43, .8)
        rect(62, 24, 62, 5, OAK, 1, 1.7); cans(66, 24, 7, 4); rect(62, 42, 62, 5, OAK, 1, 1.7)
        [be(68 + i*11, 38, 4.4, c=("#efe6d2", "#8fb3a0")[i % 2], t=1.2, lw=1.5) for i in range(3)]; cans(100, 42, 3, 9)
        rect(66, f - 24, 60, 5, "#b3875a" if lv == 3 else OAK, 1.5, 1.9, lt="#e2bb88"); [rect(x, f - 19, 5, 19, "#7a5636", 1, 1.7) for x in (72, 115)]
        b(f"M76 {f-30}H88L86 {f-24}H78Z", BONE, 1.2, 1.5); b(f"M102 {f-30}H114L112 {f-24}H104Z", BONE, 1.2, 1.5)
        if lv == 3:
            for x in (76, 102): e(x + 6, f - 30, 5.5, 1.6, "#d9803c")
            for i, c in enumerate(("#8fb8c8", "#c7a878", "#8fb8c8")):      # fish on a line
                with T(98 + i*9, 48, .72): s("M0 -2V1", K, 1.3); b("M0 0Q5 5 2.500 12L5 17H-5L-2.500 12Q-5 5 0 0Z", c, 1.2, 1.4)
            for x in range(66, 126, 10): p(f"M{x} {f-19}h5v5h-5ZM{x+5} {f-14}h5v5h-5Z", "#c8432a", .0)
            b(f"M66 {f-24}H126V{f-15}L121 {f-18}L116 {f-15}L111 {f-18}L106 {f-15}L101 {f-18}L96 {f-15}L91 {f-18}L86 {f-15}L81 {f-18}L76 {f-15}L71 {f-18}L66 {f-15}Z", "#c8432a", 1.5, 1.6, lt="#f08a6a"); plant(95, f - 24, .5)
    bulb(92 if lv != 1 else 48, lv, 3 if lv == 3 else 6); shade_of(w, h, lv)

# ---------------------------------------------------------------- the dormitory
def bunk(x, f, c, c2, lv):
    [rect(x + u, f - 60, 4, 60, "#7d898c" if lv == 2 else "#a87a4b", 1, 1.7) for u in (0, 60)]
    for y, col in ((f - 14, c), (f - 44, c2)):
        rect(x + 2, y, 60, 5, "#5f6c70" if lv == 2 else "#8a6440", 1, 1.7); rect(x + 5, y - 8, 54, 8, "#d8ccb0", 1.5, 1.6); b(f"M{x+20} {y-10}H{x+60}V{y+2}L{x+50} {y-1}L{x+40} {y+2}L{x+30} {y-1}L{x+20} {y+1}Z", col, 2, 1.7); b(f"M{x+6} {y-8}Q{x+6} {y-14} {x+12} {y-14}H{x+17}Q{x+20} {y-12} {x+18} {y-8}Z", "#f3efe2", 1.2, 1.5)
    if lv == 3: line(f"M{x+64} {f}V{f-52}M{x+72} {f}V{f-52}", "#c39460", 1.6, 1.8); [s(f"M{x+64} {y}H{x+72}", "#c39460", 1.6) for y in range(f - 46, f, 11)]
def dorm(lv):
    w, h = 230, 94; room(w, h, lv, "#7f86a0", "#8f7050", 41); f = h - 7; window(92, 14, 34, 28, lv)
    if lv == 0:
        with T(16, f, 1, -5): line("M0 0V-26M64 0V-20M0 -12H64", "#6b6058", 2.6); [s(f"M{x} -12V-7", K, 1.4) for x in range(8, 62, 8)]; b("M8 -13Q30 -8 58 -14L60 -20Q30 -15 6 -19Z", "#8a8474", 2, 1.7)
        [p(f"M150 {y-3}Q152.500 {y+1} 150 {y+2}Q147.500 {y+1} 150 {y-3}Z", "#8fc3d6") for y in (12, 34, 54)]; b(f"M142 {f-16}H158L155 {f}H145Z", "#7d898c", 2, 1.8); e(150, f - 16, 8, 2, "#4a6a74", st=K, w=1.4); rubble(88, f, 6, 15); rubble(166, f, 3, 17)
    elif lv == 1:
        for x, c in ((10, "#7a6a4a"), (128, "#59707a")): rect(x, f - 8, 62, 8, "#c9bd9f", 2, 1.8); b(f"M{x+18} {f-11}H{x+64}V{f-1}L{x+50} {f-4}L{x+34} {f}L{x+18} {f-3}Z", c, 2.5, 1.8); b(f"M{x+2} {f-8}Q{x+2} {f-15} {x+9} {f-15}H{x+15}Q{x+18} {f-12} {x+16} {f-8}Z", "#e4dccb", 1.2, 1.6)
        with T(82, f, .8): crate(30, 18, 9)
        rect(90, f - 27, 6, 5, BRASS, 1, 1.4); s(f"M93 {f-29}V{f-33}", "#ffe9b0", 2.4)
    else:
        bunk(10, f, "#a8482f", "#4f7a78", lv); bunk(122, f, "#c08a35", "#5f6a94", lv)
        [rect(x, f - 38, 13, 38, ["", "", "#5f7a78", "#4f8a86"][lv], 2, 1.8, lt="#a8ccc4") for x in (90, 103)]; [s(f"M{x+4} {f-32}H{x+9}M{x+4} {f-29}H{x+9}", K, 1.1) for x in (90, 103)]
        if lv == 3:
            e(107, f + 3, 34, 3.4, "#a8482f", st=K, w=1.3); e(107, f + 3, 22, 2, "#e0b060"); plant(99, f - 38, .62); picture(136 - 6, 4, 18, 12, "#4f7a78"); picture(152, 5, 15, 11, "#d99f34"); picture(172, 4, 20, 13, "#e4dccb"); 
            for i, x in enumerate(range(8, 86, 11)): y = 7 + 3.5*math.sin(i*math.pi/3.5); e(x, y, 2, f="#ffd56a", st=K, w=.9)
            p(f"M94 44L70 {f}H124L126 44Z", "#ffe2a0", .13)
    bulb(76 if lv < 2 else 109, lv, 0 if lv > 1 else 8) if lv < 2 else None; pole(h, True, lv); shade_of(w, h, lv)

# ---------------------------------------------------------------- the infirmary
def infirm(lv):
    w, h = 132, 94; room(w, h, lv, "#9dbcae", "#8f9a92", 51); f = h - 7
    if lv == 0:
        s("M8 12H70", K, 3); b("M12 12H34L32 40L27 33L22 52L16 38L13 46Z", "#6f7f78", 2.5, 1.7); b("M52 12H66L64 26L60 22L56 32Z", "#6f7f78", 2, 1.6)
        with T(40, f, 1, -12): line("M0 -6H56", "#8a979a", 2.4); b("M6 -7H50V-11H6Z", "#8a8474", 1, 1.6); be(6, 0, 4, c=GUNM, t=1, lw=1.5)
        rubble(6, f, 5, 25); rect(100, f - 40, 24, 22, "#6d7672", 2, 1.8); s(f"M112 {f-39}V{f-19}", K, 1.5); p(f"M101.500 {f-38}L111 {f-34}V{f-20}H101.500Z", "#1a2225")
    else:
        y = f - (14 if lv == 1 else 20); [line(f"M{x} {f}V{y}", "#aab5b6", 2.2, 1.8) for x in (14, 72)]; rect(8, y, 70, 5, "#8a979a", 1, 1.8); rect(11, y - 8, 64, 8, "#e8e2d0", 1.5, 1.7); b(f"M32 {y-11}H77V{y+3}L66 {y}L54 {y+4}L43 {y}L32 {y+2}Z", ["", "#6f8a7a", "#5fa08a", "#56b096"][lv], 2.5, 1.8); b(f"M12 {y-8}Q12 {y-16} 19 {y-16}H27Q31 {y-13} 29 {y-8}Z", "#fbf8ee", 1.2, 1.6)
        if lv == 1:
            with T(107, f, .62): D["supply"]()
            cross(84, 26, 3.4)
        else:
            rect(92, 14, 34, 32, "#e4e8e0", 2, 1.9); s("M109 15V45", K, 1.5); cross(100.5, 30, 2.4); cross(117.5, 30, 2.4)
            line(f"M84 {f}V22H78", "#b9c4c4", 1.8, 1.8); rect(74, 24, 8, 12, "#c8432a" if lv == 3 else "#8fc3d6", 1.2, 1.5); s(f"M78 36Q80 50 66 {y-8}", "#e8b0a8", 1.3)
            rect(94, f - 24, 30, 24, "#8fb3a8", 2, 1.8); s(f"M95 {f-12}H123M106 {f-18}H112M106 {f-6}H112", K, 1.4)
            for i, c in enumerate(("#7fae34", "#c8432a", "#8fdcff")): rect(97 + i*8, f - 32, 5, 8, c, 1, 1.3)
        if lv == 3:
            s("M4 7H64", "#c5cfcd", 2); b("M4 7H20Q17 26 22 46L16 52L11 48L4 53Z", "#d5efe4", 2.5, 1.7); plant(120, f - 24, .6); rect(36, 14, 26, 18, "#1c2c30", 1, 1.8); s("M39 24H45L47 19L50 29L52 24H59", "#7dff9a", 1.5)
    bulb(66, lv, 0 if lv > 1 else 5) if lv != 3 else bulb(80, 3, 0); shade_of(w, h, lv)

# ---------------------------------------------------------------- the radio room
def radio(x, y, w, h, c, on):
    rect(x, y - h, w, h, c, 2, 1.8); e(x + h*.42, y - h/2, h*.27, f="#1d2527", st=K, w=1.4); fill(x + h*.95, y - h + 3, w - h*.95 - 4, h*.36, "#ffcf5a" if on else "#2b3539"); s(f"M{x+h*.95} {y-h+3}h{w-h*.95-4}v{h*.36}h{-(w-h*.95-4)}Z", K, 1.2); [e(x + h*1.15 + i*5, y - h*.27, 1.6, f=BONE, st=K, w=.9) for i in range(max(1, int((w - h*1.2)//5)))]
def aerial(lv):
    w, h = 134, 114; room(w, h, lv, "#6a7f94", "#77654f", 61); f = h - 7; window(12, 18, 30, 30, lv)
    if lv == 0:
        s("M70 0Q74 22 66 30M84 0Q82 14 90 26M98 0V18", K, 2.6); s("M70 0Q74 22 66 30", "#c8432a", 1.2); s("M84 0Q82 14 90 26", "#d99f34", 1.2)
        with T(52, f, 1, 7): rect(0, -26, 60, 5, "#6b4d33", 1.5, 1.8); rect(50, -21, 5, 20, "#5b402a", 1, 1.6)
        with T(58, f): b("M-6 0L-4 -12L8 -9L6 0Z", "#5d6c70", 2, 1.7)
        rubble(8, f, 5, 35)
    else:
        if lv == 1:
            with T(56, f, 1): crate(44, 24, 6)
            radio(60, f - 27, 36, 20, "#59706d", True); s(f"M92 {f-47}L104 24V0", K, 2.6); s(f"M92 {f-47}L104 24V0", "#c5cfcd", 1.2); rect(112, f - 14, 14, 14, OAK, 1.5, 1.7)
        else:
            [rect(x, f - 26, 6, 26, "#6b4d33", 1.5, 1.7) for x in (48, 120)]; rect(44, f - 31, 86, 6, "#a87a4b", 1.5, 1.9, lt="#dcb07c")
            rect(58, 16, 66, 34, "#d8cba4", 1.5, 1.8); s("M60 32Q76 24 88 34T122 28M80 18V48M104 18V48", "#a08a5c", 1.2); [e(x, y, 1.9, f="#c8432a") for x, y in ((70, 26), (92, 40), (112, 24))]
            radio(50, f - 31, 38, 22, "#4f7a78", True); radio(91, f - 31, 32, 16, "#7a5a48", True)
            line(f"M20 {f}V{f-14}", GUNM, 3, 2); rect(10, f - 19, 20, 5, "#8c3f30", 1.5, 1.7); rect(8, f - 38, 5, 20, "#8c3f30", 1.5, 1.7); line(f"M13 {f}H28", GUNM, 2, 2)
        if lv == 3:
            s("M70 26L92 40L112 24", RIFT, 1.6); [e(x, y, 2.4, f=RIFT, st=K, w=1) for x, y in ((70, 26), (92, 40), (112, 24))]
            radio(92, f - 47, 30, 14, "#5f6c70", True); be(92, 7, 6.5, c=BONE, t=1.2, lw=1.7); s("M92 7V3M92 7L95 8", K, 1.3)
            b(f"M112 {f-37}h7v6h-7Z", BONE, 1, 1.4); s(f"M114 {f-39}q-2 -3 0 -5M117 {f-39}q-2 -3 0 -5", "#eef4f0", 1, .8); plant(27, 48, .5); s(f"M54 {f-53}Q62 {f-64} 70 {f-53}", K, 3.4); s(f"M54 {f-53}Q62 {f-64} 70 {f-53}", "#d99f34", 1.6)
    bulb(50, lv, 6) if lv < 3 else bulb(48, 3, 3); shade_of(w, h, lv)
ROOMS = {"bay": (bay, 230, 102), "shop": (shop, 132, 102), "kitchen": (kitchen, 134, 102), "dorm": (dorm, 230, 94), "infirm": (infirm, 132, 94), "radio": (aerial, 134, 114)}

# ---------------------------------------------------------------- the house: 556 x 384, the street at the bottom, night sky above
GROUND = 364
def far(x, w, h, c):
    fill(x, GROUND - h, w, h, c); r = random.Random(x + 77)
    for i in range(int(w // 13)):
        for j in range(int(h // 17)): fill(x + 5 + i*13, GROUND - h + 7 + j*17, 6, 8, "#d9a95a" if r.random() < .09 else dark(c, .25), .8)
def shell():
    for i in range(12): fill(0, i*31, 556, 32, "#" + "".join(f"{int(a + (z - a)*i/11):02x}" for a, z in ((21, 62), (33, 78), (43, 84))))
    e(452, 84, 32, f="#d8dcc8", op=.08); e(452, 84, 18, f="#d8dcc8", op=.8); e(446, 80, 3, f="#a9b0a4", op=.6); e(457, 90, 4.5, f="#a9b0a4", op=.5); e(459, 78, 2, f="#a9b0a4", op=.5)
    for x, w, h, c in ((-10, 70, 214, "#26353d"), (70, 60, 258, "#223039"), (150, 84, 238, "#26353d"), (250, 60, 272, "#223039"), (330, 78, 246, "#26353d"), (424, 60, 226, "#223039"), (496, 70, 262, "#26353d")): far(x, w, h, c)
    s("M99 106V84M280 92V72M285 92V80", "#223039", 2.4)
    fill(0, GROUND, 556, 20, "#4a5254"); s(f"M0 {GROUND+1}H556", "#8a9490", 2.4); [s(f"M{x} {GROUND+3}L{x-8} 384", "#363e40", 1.2) for x in range(20, 560, 46)]
    B = "#8f3f2d"
    # walls, cut through: brick between dark edges
    b(f"M14 144H396V{GROUND}H14Z", B, 0, 2.6); b(f"M390 128H542V{GROUND}H390Z", B, 0, 2.6)
    for x, y, w, h in ((15, 152, 9, 212), (532, 134, 9, 230), (254, 152, 6, 212), (392, 134, 6, 230)): bricks(x, y, w, h, "#8f4a38")
    for x, w in ((14, 382), (390, 152)): rect(x, 254, w, 8, "#6d7672", 1.4, 1.8, lt="#a8b2ac")      # the slab
    rect(8, 150, 386, 10, "#7d8682", 2, 2.2, lt="#b8c2bb"); b("M10 150V138H390V150Z", B, 2.5, 2.4, lt="#c8684e"); s("M12 143H388", BONE, 3)
    rect(386, 130, 160, 10, "#7d8682", 2, 2.2, lt="#b8c2bb"); b("M390 130L400 112H532L542 130Z", "#5b4038", 4, 2.4, lt="#8f6a5a"); [s(f"M{x} 113L{x-3} 129", "#3a2822", 1.3) for x in range(414, 532, 13)]
    line("M508 112V78", "#6d797c", 6); rect(501, 72, 15, 7, "#6d7672", 1, 1.8)
    e(203, 142, 15.5, f="#20323a", st=K, w=2.4); e(203, 142, 13, f="none", st=BONE, w=2); FONT(203, 149, "9", BONE, 19)
    line(f"M546 134V{GROUND-2}", "#56626a", 3); line(f"M11 154V{GROUND-2}", "#56626a", 2.4)
def roof(n):      # 368 x 66 over the left half, y 0 = the parapet, and it grows with the station
    c = ["#5b5148", "#8f8574", "#c9bb98", "#ffe6a6"][n]
    if n == 0:
        D["C"].OUT.append('<g transform="translate(180 -7) rotate(6)">'); FONT(0, 1, "STAT  ON", K, 27); FONT(0, 0, "STAT  ON", c, 26); D["C"].OUT.append("</g>")
        line("M126 0V-16M226 0V-8", "#5a6266", 2); line("M300 0L322 -34M322 -34L330 -22", "#5a6266", 2)
        b("M36 0V-16L44 -20L52 -14L58 -18V0Z", "#6b5a4c", 2, 1.9)
    else:
        line("M114 -9H252M126 0V-10M242 0V-10", "#7d898c", 2)
        if n == 3: e(183, -21, 78, 22, "#ffcf6a", op=.13)
        FONT(183, -12, "STATION", K, 27); FONT(183, -13, "STATION", c, 26)
        rect(30, -30, 34, 24, ["", "#7a6a55", "#6f8a86", "#5fa09a"][n], 3, 2); line("M34 0V-6M60 0V-6", "#5a6266", 2); b("M27 -30L47 -40L67 -30Z", "#5b4038", 2, 1.9); s("M31 -20H63M31 -13H63", dark("#6f8a86", .4), 1.3)
        line("M328 0V-44M318 -36H338M321 -28H335", "#aab5b6", 1.8); e(328, -47, 2.6, f=RED if n < 3 else "#ff6a4a", st=K, w=1.4)
    if n >= 2:
        rect(262, -10, 44, 10, "#8a6440", 2, 1.8); [plant(x, -5, .62) for x in (271, 284, 297)]
    if n == 3:
        line("M352 0V-58", "#c5cfcd", 2); b("M353 -57Q344 -60 336 -56T320 -56V-38Q328 -36 336 -38T353 -39Z", "#1f6f6a", 3, 1.9, lt="#5fc8bc"); FONT(337, -41, "9", BONE, 15)
        s("M66 -28Q92 -14 116 -30", K, 1.2); s("M250 -30Q290 -10 328 -36", K, 1.2); [e(250 + 78*t, -30 - 6*t + 26*4*t*(1-t)*.62, 2.2, f="#ffd56a", st=K, w=.9) for t in (.1, .25, .4, .55, .7, .85)]
        rect(6, -7, 20, 3, "#c08a35", 1, 1.5); line("M8 0V-5M24 0V-5", "#7a5636", 1.4, 1.6)      # a bench in the sun

# ---------------------------------------------------------------- what Boulder cooks, 64 x 64
def bowl(c, l): s("M10 34H54", K, 3); b("M9 33H55Q53 52 40 54H24Q11 52 9 33Z", c, 4, 2.6, lt=l); s("M14 40Q20 47 28 48", l, 1.6)
def steam(*xs): [s(f"M{x} 18Q{x-4} 13 {x} 9Q{x+4} 5 {x} 1", "#eef4f0", 2, .75) for x in xs]
def soup(): e(32, 33, 22, 6, "#e0b060", st=K, w=2.4); b("M26 33Q34 20 42 28L49 23L47 33Z", "#8fb8c8", 2, 2, lt="#d8f0f6"); e(38, 28, 1.3); bowl("#4f7a78", "#93bdb4"); steam(20, 30)
def tea(): line("M46 28Q57 28 55 37Q53 44 45 42", BONE, 3.4, 2.8); b("M13 22H47V44Q46 54 36 54H24Q14 54 13 44Z", BONE, 4, 2.6, lt="#ffffff"); e(30, 22, 17, 4.6, "#7a3f22", st=K, w=2.2); s("M22 24V34", "#8d9691", 1.4); rect(18, 33, 8, 8, "#5a9a55", 1, 1.6); steam(24, 35)
def stew(): e(32, 33, 22, 7, "#b8371f", st=K, w=2.4); [be(x, y, 4.4, 3.4, c, 1, lw=1.7) for x, y, c in ((22, 31, "#d99f34"), (33, 29, "#6f3a24"), (43, 32, "#d99f34"))]; b("M34 24Q42 12 52 13Q50 24 40 28Z", "#d8321f", 2, 2, lt="#ff8a6a"); line("M51 14L55 9", "#5a9a55", 2); bowl("#3f4a4e", "#8fa0a6"); steam(20)
def toast(): e(32, 47, 27, 8, "#d5dcda", st=K, w=2.4); b("M12 42L16 24Q32 16 48 24L52 42Q32 50 12 42Z", "#c98a48", 4, 2.6, lt="#efc07e"); [b(f"M{16+i*3} {29+i*6}Q28 {23+i*6} 40 {28+i*6}L47 {24+i*6}L45 {33+i*6}L40 {31+i*6}Q28 {36+i*6} {16+i*3} {29+i*6}Z", "#8fb8c8", 1.6, 1.8, lt="#e2f4f8") for i in (0, 1)]
def cakes():
    e(32, 51, 27, 7, "#d5dcda", st=K, w=2.4)
    for i in range(3): b(f"M11 {45-i*8}Q11 {38-i*8} 32 {38-i*8}Q53 {38-i*8} 53 {45-i*8}Q53 {51-i*8} 32 {51-i*8}Q11 {51-i*8} 11 {45-i*8}Z", "#d9a04e", 3, 2.4, lt="#f6d08c")
    p("M18 28Q32 20 46 28Q49 34 45 40Q42 42 41 34Q36 31 33 36Q31 46 27 42Q27 34 22 33Q17 33 18 28Z", "#8c4a1c"); rect(26, 20, 12, 8, "#ffe38a", 2, 2, lt="#fff6cf")
DISHES = [soup, tea, stew, toast, cakes]

# ---------------------------------------------------------------- one picture
Z = 3; man = {}; body = ""
def put(n, x, y, w, h, c, ox=0, oy=0):
    global body; man[n] = [x*Z, y*Z, w*Z, h*Z, 0, 0]; body += f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="{ox} {oy} {w} {h}">{c}</svg>'
put("rooms_shell", 0, 0, 556, 384, draw(shell))
for i in range(4): put(f"rooms_roof_{i}", 0, 386 + i*68, 368, 66, draw(roof, i), 0, -64)
for i in range(4):
    x = 558; y = i*220
    for k, (f, w, h) in list(ROOMS.items()):
        if k == "dorm": x = 558; y += 104
        put(f"room_{k}_{i}", x, y, w, h, draw(f, i)); x += w + 2
for i, f in enumerate(DISHES): put("dish_" + f.__name__, i*66, 660, 64, 64, draw(f))
W, HT = 1060, 880
open(H + "/pack_rooms.html", "w").write(f'<!DOCTYPE html><body style="margin:0;background:transparent;overflow:hidden"><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{HT}" style="display:block">{body}</svg>')
r = subprocess.run(["node", "../../concept/shoot.mjs", "file://" + H + "/pack_rooms.html", "../art/", str(W), str(HT), "3", "clear:", "wait:900", "shot:pack_rooms"], cwd=H, capture_output=True, text=True); print(r.stderr[:300])
json.dump(man, open(H + "/../art/pack_rooms.json", "w")); print(W*3, HT*3); os.remove(H + "/pack_rooms.html")
