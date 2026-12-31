#!/usr/bin/env python3
"""python3 bake/pack_wear.py -> art/wear.json.gz: the seven cats with everything they can wear, as drawing instructions (SVG text), not as pictures.
content/wear.gd puts the pieces a cat wears together and has Godot draw them once, so every mix of sets costs one small picture and nothing to download.

How it works: the cats stay as they are in concept/art/chars.py. DRESS says between which strokes of a cat something is put on, and which strokes
it replaces (goggles under a helmet). Everything is drawn once with every set; pieces that are the same are stored once.
Format: t = texts, o = their outlines, cats[cat] = {"fight": seven poses, "art": one portrait}, guns[picture] = [width, anchor x, scale, pose]; a pose is a list of a text number
or [slot, {set: text number, "": nothing worn}, x, y, scale]. A set that is missing takes "", a missing "" draws nothing."""
import sys, os, re, json, inspect, math, gzip
H = os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode = True; sys.path.insert(0, H + "/../../concept/art")
import chars as C
from chars import T, b, p, s, e, be, limb, bolt, dark, lite, mix, K, GUNM, STEEL, MAT, OUT
from contextlib import contextmanager
SETS = ["runner", "bulwark", "storm", "plague", "night", "rift", "trapper", "handler", "scavenger", "siege", "medic", "ember"]
MAIN = {"runner": "#c8583a", "bulwark": "#6f8a5c", "storm": "#4a9ab8", "plague": "#8a9a3c", "night": "#5a5a80", "rift": "#34444d", "trapper": "#8f7f45", "handler": "#7a4245", "scavenger": "#b08a3e", "siege": "#7c6a58", "medic": "#d9d4c4", "ember": "#d9622b"}
CREAM, HIDE, RUB, COP, GOO, ARC, LILA, INK, RIFT, ORA, YEL, WIRE, AMB, BRASS = "#dccfae", "#7f5032", "#2b3539", "#c26a35", "#c4f04e", "#7fe3ff", "#b79bff", "#34344e", "#3fd0be", "#e07b2a", "#e8bd3c", "#e2505c", "#e3a531", "#d99a2c"
CLO, ROSE = "#27474b", "#b8505a"
COAL, GREEN, ROPE, GLOW, BANDY, GAUZE = "#4b322d", "#3f9a5a", "#c9a566", "#ff8a2a", "#e6d25a", "#efe8d4"
CLOTH = {"rift": CLO, "ember": COAL}      # the cloth of a coat, where it is not the main colour
CATS = ["rook", "boulder", "sonjimon", "ash", "sable", "flint", "vesper"]

# ---------------------------------------------------------------- recording
TXT, SIL, NUM, NOW = [], [], {}, []
def outline(t):      # the paths that have the dark line around them: content/wear.gd draws them thicker underneath
    o = "".join(re.findall(r'<path d="([^"]*)"[^>]*stroke="%s"' % K, t))
    for m in re.finditer(r'<(circle|ellipse) cx="([^"]*)" cy="([^"]*)" (?:r|rx)="([^"]*)"(?: ry="([^"]*)")?[^>]*stroke="%s"' % K, t):
        x, y, a = (float(m[i]) for i in (2, 3, 4)); q = float(m[5]) if m[5] else a; o += f"M{x-a:.1f} {y:.1f}a{a:g} {q:g} 0 1 0 {2*a:g} 0a{a:g} {q:g} 0 1 0 {-2*a:g} 0Z"
    return o
def num(t):
    if not t: return -1
    if t not in NUM: NUM[t] = len(TXT); TXT.append(t); SIL.append(outline(t))
    return NUM[t]
def flush():
    if OUT: NOW.append(num("".join(OUT))); OUT.clear()
def piece(slot, bare, worn, *at):
    """bare() draws it without, worn(set) with a piece of that set; None draws nothing"""
    flush(); d = {}; keys = COLLARS if slot == "collar" else SETS
    for k in ["", *keys]:
        (bare if k == "" else lambda: worn(k))(); d[k] = num("".join(OUT)); OUT.clear()
    d = {k: v for k, v in d.items() if k == "" and v >= 0 or k and v != d[""]}
    if d: NOW.append([slot, d, *at] if d.keys() != {""} else d[""])
def nil(*a): pass
def flat_piece(fn, *a):      # drawn upright at 0,0, placed later
    n = len(MAT); MAT.append((1, 0, 0, 1, 0, 0)); fn(*a); del MAT[n:]
@contextmanager
def fit(x0, x1, y0, y1):     # the body is drawn for Rook (54..107, 66..115) and stretched to the others
    a, c = (x1 - x0) / 53, (y1 - y0) / 49; e_, f = x0 - 54 * a, y0 - 66 * c; A, B, C_, D, E_, F_ = MAT[-1]
    MAT.append((A * a, B * a, C_ * c, D * c, A * e_ + C_ * f + E_, B * e_ + D * f + F_))
    try: yield
    finally: MAT.pop()

# ---------------------------------------------------------------- helmets: a head looks right, its middle is 0,0, eyes at -6 and 21, ears end at -37
def cloth_ears(c, inner):
    b("M7 -26Q15 -37 29 -40L29 -10Z", c, 3); p("M14 -25Q19 -31 25 -34L25 -16Z", inner); b("M-31 -8L-33 -40Q-14 -37 -1 -26Z", c, 3.5); p("M-26 -14L-27.500 -32Q-17 -29 -9 -23Z", inner)
def hood(c, lt=None): b("M28 -13Q23 -32 4 -33Q-22 -34 -33 -14Q-39 4 -34 20Q-27 31 -11 28Q-21 16 -22.500 2Q-22 -11 -9 -16.500Q9 -22 28 -13Z", c, 5, lt=lt)
def lens(x, y, r, rim, glass, shine="#fff"): be(x, y, r, r * .92, rim, 3, lw=2.4); e(x, y, r * .68, r * .62, glass); s(f"M{x+.5:.1f} {y-r*.32:.1f}L{x+r*.34:.1f} {y-r*.1:.1f}", shine, 1.7)
def h_runner(c):
    b("M-31 12L-45 9L-40 16L-47 24L-30 22Z", CREAM, 3, 2.4)
    cloth_ears(c, "#6b2c1f"); hood(c); s("M-31 2Q-32 -16 -14 -25", dark(c), 1.8)
    b("M-34 14Q-26 25 -12 22L-9 29Q-26 34 -36 22Z", CREAM, 3, 2.4); s("M-31 20Q-24 26 -14 25", dark(CREAM), 1.3)
    b("M-34 -12Q-4 -27 29 -16L29 -23Q-2 -34 -33 -20Z", HIDE, 0, 2.2)
    for x, y in ((2, -22), (19, -22)): lens(x, y, 8.6, "#3a4448", "#ff9a3c", "#fff0c8")
def h_bulwark(c):
    b("M-29 -20L-33 -41L-10 -31Z", STEEL, 3); b("M12 -32L29 -41L29 -18Z", STEEL, 3)
    b("M-33 -9L-21 -11L-22 8L-13 23L-21 28L-34 15Z", c, 4); bolt((-28, 0), (-26, 12), c="#dfe6e4")
    b("M-34 -7Q-36 -36 -3 -37Q30 -38 32 -11Q2 -21 -34 -7Z", c, 6); p("M-7 -35.500L4 -36L6 -17L-5 -16Z", AMB); p("M-7 -35.500L-4 -35.500L-2 -16.500L-5 -16Z", dark(AMB))
    b("M-20 -15Q6 -25 34 -15L35 -26Q8 -37 -19 -27Z", "#7ba3aa", 3, 2.6, lt="#d8f0ee"); p("M9 -28L16 -28L12 -19L5 -19.500Z", "#c4dedd"); s("M20 -26L17 -18", "#c4dedd", 1.8)
    b("M-36 -4Q0 -20 34 -8L34 -14Q0 -27 -36 -11Z", GUNM, 2, 2.4); bolt((-28, -10), (27, -13.5), c="#dfe6e4")
def h_storm(c):
    for w, q in ((12.5, K), (8, c)): s("M-26 0Q-29 -32 -2 -33Q15 -34 23 -21", q, w)
    s("M-19 -23Q-10 -33 4 -33.500", lite(c, .5), 2)
    b("M-22 -10Q4 -22 30 -13L30 -22Q4 -31 -21 -20Z", ARC, 3, 2.6, dk="#2b88a8", lt="#fff"); p("M8 -27L15 -26L12 -17L5 -18Z", "#e4faff")
    s("M-27 -8L-35 -33", K, 5); s("M-27 -8L-35 -33", COP, 2.2); be(-35.5, -35, 4.6, 4.6, ARC, 2, lw=2.2, dk="#2b88a8", lt="#fff")
    b("M-37 -9H-18V13H-37Z", GUNM, 3); b("M-39 -4H-16V9H-39Z", COP, 0, 2.4, dk="#75381a"); s("M-38 .5H-17M-38 4.700H-17", "#75381a", 1.5); s("M-21 -2V7", "#f3a669", 2)
def h_plague(c):
    cloth_ears(c, "#454e1c"); hood(c, "#c3d070"); s("M-31 0Q-32 -14 -18 -24", dark(c), 2)
    b("M-34 -11Q-4 -26 29 -15L29 -21Q-2 -32 -33 -18Z", RUB, 0, 2.2)
    for x, y in ((1, -21.5), (19, -21.5)): lens(x, y, 9, RUB, GOO, "#fbffd8")
    b("M-7 9Q5 3 14 5Q23 3 29 8L29 16Q23 26 9 27Q-5 25 -9 18Z", RUB, 4, 2.6); s("M10 11H18M9.500 14.500H18.500M10 18H18", "#73828a", 1.4)
    be(0, 20, 7.5, 7, STEEL, 3, lw=2.4); e(0, 20, 3.2, 3, GUNM); be(26, 18.5, 5, 6, STEEL, 2.5, lw=2.4)
    s("M-6 12Q-20 10 -30 16", K, 4.6); s("M-6 12Q-20 10 -30 16", "#55636a", 2)
def h_night(c):
    cloth_ears(c, "#24243a"); hood(c); s("M-31 2Q-32 -16 -14 -25", dark(c), 1.8)
    b("M-34 -9Q-4 -24 29 -13.500L29 -21.500Q-2 -32 -33 -18Z", INK, 2, 2.4)
    b("M4 -31H14V-17H4Z", GUNM, 2, 2.2); e(9, -28.5, 1.7, f="#ff5a2a")
    for x, y in ((-2, -20), (19, -20)): lens(x, y, 9, "#3e4b52", LILA)
def shard(x, y, r, l, w):
    with T(x, y, rot=r): b(f"M{-w*.7} 0L{-w} {-l*.55}L0 {-l}L{w} {-l*.6}L{w*.7} 0Z", RIFT, 2.4, 2.2, dk="#17686a", lt="#d6fff6")
def h_rift(c):
    shard(-9, -27, -24, 13, 5); shard(9, -27, 14, 12.5, 5); shard(0, -27, -2, 14.5, 5.5)
    b("M12 -28L29 -40L30 -12Z", c, 3); p("M17 -27L25.500 -33L26 -19Z", "#17686a"); b("M-32 -8L-34 -40L-6 -28Z", c, 3.5); p("M-27 -15L-28.500 -32L-13 -25Z", "#17686a")
    b("M31 -9L27 -27L5 -33L-20 -30L-34 -13L-37 4L-33 21L-13 29L-22 12L-23 -3L-12 -15L8 -19Z", c, 5, lt="#8ba3ac"); s("M-29 -14L-26 -4L-31 5L-26 18", K, 3.4); s("M-29 -14L-26 -4L-31 5L-26 18", RIFT, 1.7)
    b("M-19 -11L5 -18L5 -28L-21 -22Z", RIFT, 3, 2.6, dk="#17686a", lt="#d6fff6"); b("M9 -18L31 -9L30 -21L9 -28Z", "#a98cff", 3, 2.6, dk="#4a3a8c", lt="#efe6ff"); s("M-14 -20L-9 -16M15 -24L19 -18", "#fff", 1.6)
def jaws(x, y, k=1, rot=0):
    with T(x, y, k, rot):
        s("M-14 0Q-13 -14 0 -14Q13 -14 14 0", K, 6.4); s("M-14 0Q-13 -14 0 -14Q13 -14 14 0", "#aab5b6", 3)
        for t in (-8, 0, 8): b(f"M{t-3} {-11+abs(t)*.3}L{t+3} {-11+abs(t)*.3}L{t} -2Z", "#dfe6e4", 0, 1.4)
        b("M-17 -2H17V4H-17Z", GUNM, 1.5, 2)
def h_trapper(c):
    b("M-31 14L-44 14L-39 20L-45 28L-28 25Z", ORA, 3, 2.4); cloth_ears(c, "#3f3718"); hood(c); s("M-28 14Q-31 -12 -12 -25", "#d8c88a", 1.4)
    b("M-34 14Q-26 25 -12 22L-9 29Q-26 34 -36 22Z", ORA, 3, 2.4); jaws(8, -17, 1.05, 4)
def tag(x, y, r=0, k=1):
    with T(x, y, k, r): b("M-4 -6H4L6 -2V8H-6V-2Z", YEL, 1.6, 2); e(0, -2, 1.2); s("M-3 4H3", K, 1.3)
def h_handler(c):
    cloth_ears(c, "#3f2226"); hood(c); p("M-8 -32L3 -33L5 -20L-5 -17.500Z", ROSE)
    s("M8 -20Q-12 -26 -26 -10Q-32 0 -26 14", K, 5); s("M8 -20Q-12 -26 -26 -10Q-32 0 -26 14", WIRE, 2.2)
    b("M4 -28L29 -25L30 -13L5 -15Z", GUNM, 3, 2.6); be(20, -20, 7.5, 7, RUB, 2, lw=2.2); e(20, -20, 4.6, 4.2, "#ff4a4a"); e(21.5, -21.5, 1.3, f="#fff"); p("M7 -24H12V-20H7Z", "#ff4a4a")
    b("M-34 15Q-26 26 -12 23L-10 29Q-26 34 -36 23Z", STEEL, 3, 2.4, lt="#c5cfcd"); tag(-28, -21, -16, 1.1)

def cap(x, y, c, k=1, r=0):      # a bottle cap with its teeth
    with T(x, y, k, r): b("M" + "L".join(f"{math.cos(i*math.pi/8)*(5.6 if i % 2 else 4.4):.1f} {math.sin(i*math.pi/8)*(5.6 if i % 2 else 4.4):.1f}" for i in range(16)) + "Z", c, 0, 1.8); e(0, 0, 2.2, f=lite(c, .45))
def rope(d, w=3): s(d, K, w + 3); s(d, ROPE, w)
def crack(d, w=2): s(d, K, w + 2.2); s(d, GLOW, w); s(d, "#ffe08a", w * .4)
def shell(x, y, r=0, k=1):
    with T(x, y, k, r): b("M-2.800 -3Q-2.800 -9 0 -11Q2.800 -9 2.800 -3Z", COP, 0, 1.8); b("M-3.200 -3H3.200V6H-3.200Z", BRASS, 1.5, 1.8, lt="#ffd876")
def cross(x, y, k=1, r=0):
    with T(x, y, k, r): b("M-2.500 -7H2.500V-2.500H7V2.500H2.500V7H-2.500V2.500H-7V-2.500H-2.500Z", GREEN, 1.4, 1.9)
def h_scavenger(c):
    b("M-34 -12L-37 14Q-32 24 -22 21L-21 -8Z", dark(c, .2), 4, 2.6); rope("M-29 14Q-22 30 -8 27", 2.6)
    b("M-25 -14L-21 -34Q-17 -41.500 -5 -38.500L2 -36L9 -39.500Q19 -41.500 20 -32L23 -17Z", c, 6); s("M1 -36Q-1 -31 1 -27", dark(c), 2); b("M-17 -37L-8 -37.500L-7 -29L-17 -28Z", "#6f7d58", 0, 1.6)
    b("M-52 -3Q-48 -13 -27 -18Q0 -27 24 -21Q43 -18 48 -9Q43 -5 32 -9Q0 -20 -32 -5Q-46 2 -52 -3Z", c, 3.5); s("M-44 -5Q-4 -23 41 -11", "#f0dba8", 1.2)
    b("M-26 -18Q0 -28 24 -22L23 -31Q0 -37 -25 -27Z", HIDE, 1.5, 2.2)
    for x, y, q in ((-17, -25.500, "#c8432a"), (-3, -29, "#4aa0a8"), (11, -28.500, CREAM)): cap(x, y, q, 1.1)
def h_siege(c):
    b("M-32 -6L-22 -12L-22 8L-13 22L-20 31L-41 21Z", c, 4); bolt((-30, 10), (-28, 21), c="#dfe6e4")
    b("M-35 -7Q-37 -36 -3 -37Q31 -38 33 -11Q2 -21 -35 -7Z", c, 6); b("M-10 -38.500L6 -39.500L9 -20L-6 -18.500Z", lite(c, .2), 2.5, 2.4); bolt((-1.5, -34), (.5, -26), c="#dfe6e4")
    b("M-38 -3Q0 -20 38 -8L37 -16Q0 -28 -38 -11Z", GUNM, 2.5, 2.6); bolt((-14, -12.500), (15, -15.500), (30, -13), c="#dfe6e4")
    shell(-31, -22.500, -10, 1.6); b("M-39 -15H-21V9Q-30 14 -39 9Z", GUNM, 3, 2.6); s("M-34 -9V5M-29 -9V6", "#71828a", 1.8)
def h_medic(c):
    b("M-34 -10L-37 12Q-34 25 -20 29L-11 24Q-21 12 -21 -9Z", c, 4); s("M-34 11Q-28 15 -20 13", GREEN, 2.4)
    b("M-33 -18L-34 -42L-15 -32Z", c, 3, 2.6); b("M11 -34L29 -42L28 -20Z", c, 3, 2.6); p("M-28 -26L-29 -35L-20 -30Z", GREEN); p("M18 -32L25 -36L24 -27Z", GREEN)
    b("M-38 -13Q-41 -31 -24 -35Q0 -42 22 -36Q38 -31 34 -15Q0 -29 -38 -13Z", c, 5); b("M-37 -6Q0 -22 33 -10L33 -17Q0 -30 -38 -14Z", GREEN, 2, 2.4)
    be(3, -29, 11.5, 11, "#fbf7e8", 2, lw=2.4, dk="#b9b29c"); cross(3, -29, 1.05); be(25, -16, 5.4, 5.4, GUNM, 1, lw=2.2); e(25, -16, 2.9, f="#ffe08a")
def h_ember(c):
    b("M-31 -8L-46 20L-33 31L-18 25L-22 4Z", COAL, 4); crack("M-32 2L-36 12L-30 22")
    b("M-33 -9Q-35 -33 -3 -34Q29 -34 30 -13Q0 -22 -33 -9Z", c, 6); p("M-31 -12Q-32 -24 -24 -28L-20 -22L-25 -19L-18 -14Z", "#3a2622")
    b("M-24 -24L-29 -35L-19 -34L-15 -41L-7 -37L0 -42L6 -37L16 -40L17 -26Q-2 -33 -24 -24Z", COAL, 3, 2.6); crack("M-17 -31L-18 -34M-5 -33L-5.500 -37M8 -32L8.500 -36", 1.6)
    b("M-50 7Q-46 -8 -28 -13Q0 -25 28 -19Q42 -15 47 -6Q38 -5 29 -9Q0 -18 -30 -3Q-40 9 -50 7Z", COAL, 3); crack("M-41 0Q-6 -20 37 -11", 1.7)
    b("M2 -35L19 -34L20 -22Q17 -13.500 10 -10.500Q3 -14.500 1 -22Z", BRASS, 2.5, 2.4, lt="#ffd876"); p("M10 -32.500Q12 -27 16 -24Q17 -16 10 -16Q4 -17 5 -23Q7 -24 7 -27Q10 -28 10 -32.500Z", "#e2461e"); p("M10 -25Q14 -20 10 -17.500Q6 -19 10 -25Z", "#fff0b0")

# ---------------------------------------------------------------- vests and coats: Rook's body, 54..107 wide, 66..115 high, its front is at 88
COAT = "M58 67Q80 61 102 67L107 88L104 104L112 125L97 127L91 114L82 129L62 130L46 126L56 104L53 88Z"
def belt(c, k): b("M54 103L105 101L106 108L54 111Z", c, 0, 2.2); b("M83 100H93V111H83Z", k, 2, 2)
def lapel(c, dk=None): b("M62 66L74 64L87 78L97 64L103 67L98 86L88 82L70 88Z", c, 3, 2.4)
def v_runner(c):
    b("M58 67Q80 61 102 67L107 88L103 114Q82 119 57 115L54 92Z", c, 6); s("M88 74L89 114", K, 3.6); s("M88 76L89 113", CREAM, 1.5); lapel(dark(c, .25))
    b("M93 88H102V99H94Z", dark(c, .2), 2, 2); s("M64 72L99 104", K, 8.4); s("M64 72L99 104", HIDE, 4.8); p("M58 107L103 106L103 111L58 113Z", "#7a3324")
    b("M57 98H76V116H57Z", HIDE, 3, 2.4); b("M57 98H76V106H57Z", "#9a6440", 1.5, 2); e(66.5, 106, 2, f=BRASS)
def v_bulwark(c):
    b("M56 68Q80 60 104 68L109 88L105 116H56L52 92Z", RUB, 4)
    b("M62 72L104 71L109 84L106 104L62 105L57 88Z", c, 6); p("M59 91L107 89L106.500 97.500L60.500 99Z", AMB)
    for x in (66, 78, 90, 101): p(f"M{x} 90.500L{x+5} 90L{x+1} 98L{x-4} 98.500Z", K)
    bolt((66, 77), (101, 76), c="#dfe6e4"); s("M82 77L89 81L87 85", dark(c, .6), 1.6); b("M66 63H74V75H66Z", GUNM, 1.5, 2); b("M94 63H101V74H94Z", GUNM, 1.5, 2)
    for x in (60, 75, 90): b(f"M{x} 105H{x+13}V118H{x}Z", "#a28c66", 2.5, 2.2); p(f"M{x+1.5} 106.500H{x+11.5}V110H{x+1.5}Z", "#c9b68c")
def coat(c, hem, skirt=COAT):
    b(skirt, c, 6); s("M88 80L91 114", K, 2.6); s("M64 108L57 124M76 110L73 127", dark(c), 1.7)
    if hem: p("M48.500 120L62 124L82 123L80.500 127.500L62 128.500L47.500 125ZM95 121L109.500 119L111 123.500L97.500 125.500Z", hem)
def v_storm(c):
    coat(c, COP); lapel("#2f6f88")
    for x in (70, 79, 92): b(f"M{x} 86H{x+7.5}V101H{x}Z", ARC, 2, 2.2, dk="#2b88a8", lt="#fff"); p(f"M{x} 86H{x+7.5}V89H{x}Z", "#26343a")
    belt(RUB, COP); p("M90 101L85.500 106H88L86.500 110L91 104.500H88.500Z", "#fff6da")
def v_plague(c):
    coat(c, None, "M58 67Q80 61 102 67L107 88L104 104L113 124L107 128L103 124L98 130L92 116L86 130L79 125L73 133L66 126L58 132L52 125L45 127L56 104L53 88Z"); s("M99 72L102 88L100 98", "#c3d070", 3)
    b("M60 66Q82 74 101 65L103 74Q82 84 58 75Z", RUB, 2.5, 2.4)
    for y in (81, 91): b(f"M82 {y}H95V{y+5}H82Z", RUB, 0, 1.8); e(88.5, y + 2.5, 1.4, f="#c3cdcb")
    belt(HIDE, STEEL); s("M59 131V136M98 130V133", GOO, 2.8)
def v_night(c):
    b("M58 67Q80 61 102 67L106 88L103 114Q82 119 57 115L54 92Z", INK, 5); s("M66 92L100 90M64 101L101 99", dark(INK, .7), 1.8)
    b("M54 80Q54 65 70 63Q90 60 104 67L111 90L101 86L98 94L90 82L80 94L73 86L62 98L51 94Z", c, 5); b("M60 64Q82 74 103 64L104 72Q82 83 58 74Z", INK, 2, 2.4); b("M88 72L95 80L88 89L81 80Z", LILA, 2.5, 2.2, dk="#6a4fc0", lt="#f6efff")
def v_rift(c):
    b("M58 67Q80 61 102 67L107 88L103 106L112 122L100 121L95 130L86 117L77 131L68 119L56 128L55 118L45 121L55 102L53 88Z", CLO, 6, lt="#4a8580"); s("M66 104L60 120M97 106L100 118", dark(CLO), 1.8)
    b("M58 67L74 70L88 80L98 68L104 68L108 88L98 102L88 107L70 101L56 88Z", c, 5, lt="#8ba3ac"); s("M59 86L74 91M107 84L97 90", K, 3); s("M59 86L74 91M107 84L97 90", RIFT, 1.5)
    b("M88 77L97 88L88 102L79 88Z", RIFT, 3.5, 2.4, dk="#17686a", lt="#d6fff6"); p("M88 79L95 88L86 90Z", "#d6fff6")
def v_trapper(c):
    coat(c, None); s("M51 122L64 126M69 126L81 124.500M97 122L108 121", "#d8c88a", 1.3); lapel(HIDE); s("M62 76L101 103", K, 7.6); s("M62 76L101 103", "#a06a42", 4)
    belt(HIDE, BRASS); jaws(73, 99, .72, -4); b("M95 111L106 110L108 119L97 120Z", lite(c, .1), 2, 2); b("M60 112H74V121H59Z", lite(c, .1), 2, 2)
def v_handler(c):
    coat(c, ROSE); lapel(ROSE); b("M62 63Q82 72 101 62L102 70Q82 80 61 71Z", STEEL, 2.5, 2.4, lt="#c5cfcd"); e(86, 71.5, 2.2, f="#ff4a4a")
    belt(HIDE, STEEL); s("M58 82Q80 101 105 82", K, 5); s("M58 82Q80 101 105 82", WIRE, 2.2); tag(70, 92, 8, 1.05); tag(84, 95, 0, 1.05); tag(98, 90, -10, 1.05)
def pocket(x, y, w, h, c=HIDE): b(f"M{x} {y}H{x+w}V{y+h}H{x}Z", c, 2.5, 2.2); b(f"M{x-1} {y-1}H{x+w+1}V{y+h*.45:.1f}H{x-1}Z", lite(c, .16), 1, 1.9); e(x + w / 2, y + h * .4, 1.5, f=BRASS)
def v_scavenger(c):
    coat(c, None, "M58 67Q80 61 102 67L107 88L104 104L113 121L104 119L99 129L91 114L83 130L73 124L64 132L56 124L45 127L56 104L53 88Z"); b("M95 72L104 71L105 82L96 83Z", "#6f7d58", 0, 1.7)
    b("M60 63Q82 73 102 62L104 73Q82 85 58 74Z", "#a4553a", 2.5, 2.4); s("M100 78L62 101", K, 8); s("M100 78L62 101", HIDE, 4.6)
    for x, y, q in ((92, 83, "#c8432a"), (81, 89.500, "#4aa0a8"), (70, 96, CREAM)): cap(x, y, q, 1.05)
    rope("M54 103Q80 109 106 101", 3.4); rope("M84 106Q81 114 84 121M85 106Q91 112 89 118", 2.2); pocket(56, 105, 17, 17); pocket(92, 101, 15, 16)
def v_siege(c):
    b("M56 68Q80 60 104 68L109 88L105 118H56L52 92Z", RUB, 4); b("M57 70L74 68L84 74L98 68L105 71L109 86L104 103H60L55 88Z", c, 6)
    for d, P in (("M62 70L103 101", [(66 + i * 7.6, 74 + i * 5.8, 52) for i in range(5)]), ("M104 70L61 101", [(100 - i * 7.6, 73.5 + i * 5.6, -52) for i in range(5)])):
        s(d, K, 11.5); s(d, HIDE, 7.6)
        for x, y, r in P: shell(x, y, r, .8)
    belt(HIDE, STEEL); b("M57 110H75L73 126H55Z", c, 3, 2.4); b("M89 110H106L109 125H91Z", c, 3, 2.4); bolt((65, 118), (99, 118), c="#dfe6e4")
def v_medic(c):
    coat(c, GREEN); lapel(GREEN); s("M101 72L62 100", K, 7); s("M101 72L62 100", HIDE, 3.8); belt("#a28c66", STEEL); cross(97, 90, .98)
    b("M52 97H77V119H52Z", "#b9b29c", 3.5, 2.4); b("M51 96H78V105H51Z", "#cbc5b2", 1.5, 2.1); cross(64.5, 110, .85); be(101, 108, 6, 6, GAUZE, 2, lw=2.2); s("M101 105Q104.500 108 101 110.500", "#a89f88", 1.3)
def v_ember(c):
    coat(COAL, None, "M58 67Q80 61 102 67L107 88L104 104L114 122L106 121L103 129L97 123L91 114L85 130L78 123L71 132L64 123L56 131L53 122L44 126L56 104L53 88Z")
    b("M54 104L105 102L108 110L51 112Z", BANDY, 0, 2); s("M54 108L105 106", "#fff8c0", 1.6); crack("M66 114L62 122M98 113L102 119M76 113L77 120M62 86L68 92L63 99M101 84L97 91L101 98")
    b("M57 68L74 64L87 76L98 64L104 68L108 82L97 85L88 80L70 88L54 84Z", c, 4, 2.6); p("M56 82L62 76L68 80L72 86L69 87L55 83ZM106 80L101 75L97 83Z", "#3a2622")
    b("M61 61Q82 71 102 60L103 69Q82 80 60 71Z", COAL, 2.5, 2.4); crack("M66 68Q82 74 98 67", 1.4); b("M82 88H96V94H82Z", STEEL, 1.5, 2)
SLEEVE = {"storm": COP, "plague": RUB, "trapper": ORA, "handler": ROSE, "rift": MAIN["rift"], "scavenger": HIDE, "medic": GREEN, "ember": MAIN["ember"]}      # coats have sleeves: the colour of the cuff
def pad_bulwark(c): b("M-14 0Q-10 -17 9 -14L15 4L4 14L-15 12Z", c, 5); p("M-10 -1L9 -8L11 -3L-11 5Z", AMB); bolt((-9, 8), (8, 4), c="#dfe6e4")
def pad_night(c): b("M-14 22Q-16 -10 6 -14L13 2L10 14L2 10L-2 26L-8 19Z", c, 5)
def pad_rift(c): shard(-10, -4, -38, 19, 5); shard(-3, -8, -18, 21, 5.5); b("M-14 1L-6 -13L9 -13L14 3L2 14L-13 11Z", c, 4, 2.6, lt="#8ba3ac"); s("M-8 3L6 -4", K, 3.2); s("M-8 3L6 -4", RIFT, 1.6)
def pad_siege(c): b("M-19 5Q-20 -17 6 -17Q17 -15 18 1L11 15L-14 17Z", c, 6); b("M-19 4L18 0L17 7L-18 11Z", GUNM, 1.5, 2); bolt((-9, -7), (8, -8), c="#dfe6e4")
PAD = {"bulwark": pad_bulwark, "night": pad_night, "rift": pad_rift, "siege": pad_siege}
def cape(k):
    if k == "night": b("M72 66L50 72L34 98L16 130L29 126L34 138L46 128L56 141L66 128L80 134L88 100Z", dark(MAIN[k], .3), 5)
    elif k == "scavenger": b("M60 64L38 66Q32 68 32 76L34 104Q36 110 44 109L62 106Z", HIDE, 5); b("M33 82L54 80V97L34 99Z", lite(HIDE, .16), 2.5, 2.2); e(44, 91, 1.8, f=BRASS); b("M60 53H36Q27 53 27 60.500Q27 68 36 68H60Z", "#6f7d58", 4, 2.6); be(35, 60.500, 7.500, 7.500, "#8f9c74", 2, lw=2.2); s("M35 57Q39 60.500 35 63Q32 62 33.500 60", K, 1.3); rope("M48 53V68", 2.4)
    elif k == "siege": s("M50 60L28 112", K, 10); s("M50 60L28 112", "#c3cdcb", 5); s("M47 62L36 88", K, 14); s("M47 62L36 88", GUNM, 9.4); s("M42 64L33 86", "#71828a", 2); b("M14 110L36 114L34 125L12 121Z", STEEL, 3, 2.6); b("M38 52H62V64H38Z", STEEL, 3, 2.6); s("M56 98L36 94", K, 8); s("M56 98L36 94", STEEL, 3.6)

# ---------------------------------------------------------------- boots, 0,0 on the ground, toes right
SHAFT = "M-8 -17L7 -18L8 -10Q18 -9 18 -1.500H-9Z"
def sole(c, d="M-9.500 -3H18.500V0H-9.500Z", **k): b(d, c, 0, 2, **k)
def b_runner(c): b("M-7 -15L-17 -21L-14 -14L-20 -12L-13 -8L-15 -4L-7 -5Z", CREAM, 1.5, 1.8); b(SHAFT, c, 3.5); p("M9 -8.500Q17 -7 16.600 -3H10Z", CREAM); s("M-1 -13L7 -13.500M0 -9.500L8 -10", "#fff6da", 1.8); sole(CREAM)
def b_bulwark(c): b("M-9 -20L8 -21L9 -11Q20 -10 20 -1H-10Z", c, 3.5); b("M-7 -17L6 -18L6 -8L-6 -7Z", STEEL, 2, 2); p("M-6 -13.500L5.500 -14.500V-11L-6 -10Z", AMB); b("M10 -9.500Q20 -9 20 -2H9Z", STEEL, 2, 2, lt="#dfe6e4"); sole(RUB, "M-11 -3.500H21V.5H-11Z")
def b_storm(c): b(SHAFT, c, 3.5); b("M-10 -21H9V-15H-10Z", COP, 1.5, 2); s("M3 -13L-2 -8H3L-1 -4", "#fff", 1.7); sole(RUB, "M-10 -4H19V0H-10Z"); s("M-8 -2H17", ARC, 1.2)
def b_plague(c): b("M-8 -21L7 -22L8 -10Q18 -9 18 -1.500H-9Z", c, 3.5, lt="#c3d070"); b("M-11 -25H10V-19L6 -16L2 -19L-3 -15L-7 -19L-11 -17Z", lite(c, .3), 1.5, 2); e(11, -6, 1.5, f=GOO); sole(RUB, "M-10 -3.500H19V0H-10Z")
def b_night(c): b("M-7 -15L6 -16L8 -9Q18 -8 18 -1.500H-9Z", c, 3); s("M-7 -12L7 -13M-8 -7L8 -8", INK, 2.6); sole("#8a70d8")
def b_rift(c): shard(-7, -11, -52, 13, 3.6); b(SHAFT, CLO, 3.5, lt="#4a8580"); b("M-9 -19L8 -20L8 -13L-1 -10L-9 -13Z", c, 2, 2, lt="#8ba3ac"); b("M7 -9.500L15 -8L18 -2H8Z", c, 1.5, 2, lt="#8ba3ac"); sole(RIFT, lt="#d6fff6")
def b_trapper(c): b(SHAFT, c, 3.5); b("M-10 -21L9 -22V-15L-10 -14Z", HIDE, 2, 2); s("M-7 -11L8 -8.500M-8 -6L8 -11.500", ORA, 1.9); sole("#cfc8ae", "M-10 -4H19V0H-10Z")
def b_handler(c): b("M-8 -13L6 -16L8 -10Q18 -9 18 -1.500H-9Z", c, 3.5); b("M0 -20L7 -20L9 -9H3Z", ROSE, 1.5, 1.8); s("M-8 -9Q-16 -14 -17 -8", K, 3.6); s("M-8 -9Q-16 -14 -17 -8", WIRE, 1.7); b("M-20 -8H-14V-1H-20Z", YEL, 1, 1.6); sole("#925a34", "M-10 -4H19V0H-10Z")

def b_scavenger(c): b(SHAFT, c, 3.5); b("M-11 -23L-6 -20L-1 -23L4 -20L9 -23V-15H-10Z", "#a4553a", 1.5, 2); rope("M-8 -11L8 -12.500", 2.2); b("M8 -9L15 -7.500L16 -3H9Z", "#6f7d58", 0, 1.5); sole(RUB, "M-10 -3.500H19V0H-10Z")
def b_siege(c): s("M-8 -20L-14 -3", K, 5.4); s("M-8 -20L-14 -3", "#c3cdcb", 2.4); b("M-9 -20L8 -21L9 -12Q21 -11 21 -1H-10Z", c, 3.5); b("M-11 -24H10V-18H-11Z", GUNM, 1.5, 2); b("M-6 -16H6V-7L0 -4L-6 -7Z", STEEL, 2, 1.9); bolt((14, -6), c="#dfe6e4"); sole(GUNM, "M-19 -4H22V.5H-19Z")
def b_medic(c):
    b("M-8 -17L-18 -22L-16 -15L-21 -11L-8 -11Z", GAUZE, 1.5, 1.8); b(SHAFT, GAUZE, 3); s("M-7 -13L7 -15M-8 -8.500L9 -11M-8 -4.500L14 -8.500", "#978e76", 1.5); cross(0, -12, .62); sole(GREEN, "M-10 -3.500H19V0H-10Z")
def b_ember(c): b(SHAFT, COAL, 3.5); b("M-11 -22L-5 -20L0 -22L5 -20L9 -22V-15H-10Z", c, 1.5, 2); p("M-7 -13H6.500V-10.500H-7Z", BANDY); crack("M2 -8L6 -5L12 -6", 1.4); sole(GLOW, "M-11 -4H20V0H-11Z", lt="#ffe08a")

# ---------------------------------------------------------------- gloves in the portrait: over the paw at 0,0
def glove(k, arm=True):
    c = {"runner": HIDE, "bulwark": GUNM, "rift": CLO, "scavenger": HIDE, "medic": GAUZE, "ember": COAL}.get(k, MAIN[k]); cuff = {"runner": CREAM, "bulwark": MAIN[k], "storm": COP, "plague": RUB, "night": INK, "rift": MAIN["rift"], "trapper": ORA, "handler": ROSE, "scavenger": MAIN["scavenger"], "siege": GUNM, "medic": GREEN, "ember": MAIN["ember"]}[k]
    if arm: b("M-13 -7L-5 -7.500V7.500L-13 7Z", cuff, 2, 2.2)
    b("M-6.500 -5Q-5 -8 1 -8Q8 -7.500 8.500 0Q8 7 1 7.500Q-6.500 8 -7 1Z", c, 3, 2.5); s("M3.500 -3L8 -3M3.500 1.200L8 1.500", dark(c, .6), 1.3)
    if k == "runner": s("M-2 -7L-3 7M1.500 -7.500L.5 7", CREAM, 1.9)
    elif k == "bulwark": arm and p("M-11.500 -2H-6.500V2H-11.500Z", AMB); b("M2 -6L6 -4.500V4.500L2 6Z", STEEL, 1, 1.6)
    elif k == "storm": e(-1, 0, 2.8, f=ARC); arm and s("M-12 -1.500H-6M-12 2H-6", "#75381a", 1.2)
    elif k == "plague":
        for y in (-5, 0, 5): b(f"M6 {y-1.8}L13 {y}L6 {y+1.8}Z", GOO, 0, 1.4)
    elif k == "night": p("M-1.500 -3L1.500 0L-1.500 3L-4.500 0Z", LILA)
    elif k == "rift": b("M-1 -5L4 0L-1 5L-5 0Z", RIFT, 1, 1.5, lt="#d6fff6")
    elif k == "trapper": arm and s("M-11.500 -3L-7 -1M-11.500 1L-7 3", "#dfe6e4", 1.5)
    elif k == "scavenger": arm and s("M-9 -7V7", ROPE, 2.2); b("M-4 -4.500L2 -5L2.500 1L-3.500 1.500Z", "#6f7d58", 0, 1.3)
    elif k == "siege": b("M-5 -7L5 -7.500V-1L-5 0Z", STEEL, 1.2, 1.6); bolt((-1, 4), c="#dfe6e4")
    elif k == "medic": s("M-4 -7L-1 7M0 -7.500L3 7", "#978e76", 1.4); arm and p("M-10 -3H-8V-1H-6V1H-8V3H-10V1H-12V-1H-10Z", "#fff")
    elif k == "ember": arm and s("M-9 -7V7", BANDY, 2.2); s("M-4 -3L0 0L-2 4M0 0L4 -4", GLOW, 1.7); s("M6 -5Q8 -3 8 0", GLOW, 2)
    else: arm and s("M-9 -7V7", WIRE, 1.8); e(-1, 0, 1.7, f="#ff4a4a")

# ---------------------------------------------------------------- collars: a band low on the scarf, its tag hangs at the front
BAND = {"ninth": "#4f6470", "magnet": "#3e4b52", "twin": "#5d6b4a", "blood": "#b5202a", "bell": HIDE, "gold": BRASS, "clock": HIDE, "echo": "#4d5f78", "oath": "#66757b", "lamp": HIDE}; COLLARS = list(BAND)
def collar(k):
    c = BAND[k]; w = 5.6 if k == "oath" else 4
    s("M57 70Q82 85 105 68", K, w + 4.4); s("M57 70Q82 85 105 68", c, w); s("M62 71.500Q82 82 101 70", lite(c, .35), 1.1)
    with T(88, 82, 1.15):
        if k == "ninth": b("M-6 -2L6 -2V7L0 12L-6 7Z", STEEL, 2.5, 2.2, lt="#dfe6e4"); s("M2.500 3.500Q2.500 .5 0 .5Q-2.500 .5 -2.500 3Q-2.500 5 0 5Q2.500 5 2.500 3Q2.500 7 -1.500 8", "#ff9a3c", 1.7)
        elif k == "magnet": s("M-4.500 9V3Q-4.500 -1.500 0 -1.500Q4.500 -1.500 4.500 3V9", K, 7.6); s("M-4.500 9V3Q-4.500 -1.500 0 -1.500Q4.500 -1.500 4.500 3V9", "#c8432a", 3.6); s("M-4.500 7.500V9.500M4.500 7.500V9.500", "#dfe6e4", 3.6)
        elif k == "twin":
            for x, r, q in ((-4, 14, "#4bd3cc"), (4, -14, "#ff9a3c")):
                with T(x, 0, 1, r): b("M-3.500 -2H3.500V10H-3.500Z", q, 2, 2); s("M-1.500 4H1.500M-1.500 7H1.500", dark(q, .6), 1.1)
        elif k == "blood": b("M0 1L-11 -5L-12 7Z", c, 2.5, 2.2); b("M0 1L11 -5L12 7Z", c, 2.5, 2.2); b("M-2 2L-7 14L-1 11ZM2 2L7 14L1 11Z", c, 1.5, 1.8); be(0, 1, 3.4, 3.8, "#cf2f38", 1.5, lw=2)
        elif k == "bell": b("M-3 -2Q6 -4 7 5L9 9H-9L-7 5Q-6 -2 -3 -2Z", BRASS, 3, 2.2, lt="#ffd876"); s("M2 -1L0 3L3 5L1 8", K, 1.6); e(0, 11, 2)
        elif k == "gold": b("M-7 -2H7V5L0 12L-7 5Z", BRASS, 2.5, 2.2, lt="#ffd876"); b("M0 -3L3.500 1L0 5L-3.500 1Z", "#c8432a", 1, 1.6)
        elif k == "clock": be(0, 5, 7.6, 7.6, BRASS, 2.5, lw=2.2, lt="#ffd876"); e(0, 5, 5, f="#efe6cc"); s("M0 5L-1.500 1.500M0 5L3 3.500", K, 1.4)
        elif k == "echo":
            for x, q in ((5, "#3b5562"), (0, "#5fa5b8"), (-5, "#8fdcee")): b(f"M{x-3.5} -1H{x+3.5}V10H{x-3.5}Z", q, 1.5, 1.8)
        elif k == "lamp": b("M-5.500 0H5.500L7 11H-7Z", "#ffc24a", 2.5, 2.2, lt="#fff2b8"); s("M0 3Q3.500 6.500 0 9.500Q-3.500 6.500 0 3", "#e8641e", 2); b("M-7 0Q0 -8 7 0Z", "#3f4a4f", 1.5, 2); b("M-8 10H8V13.500H-8Z", "#3f4a4f", 1.5, 2)
        else: b("M0 -5L6 2L0 9L-6 2Z", "#2d383d", 2, 2.2, lt="#849195")

# ---------------------------------------------------------------- where the seven cats are dressed
def torso(box): return lambda: in_box(box, lambda k: globals()["v_" + k](MAIN[k]), "body")
def neck(box): return lambda: in_box(box, collar, "collar")
def in_box(box, fn, slot):
    flush(); MAT.append(MAT[-1])
    with fit(*box): piece(slot, nil, fn)
    MAT.pop()
def shoulder(x, y, r=1): 
    def f():
        with T(x, y, r): piece("body", nil, lambda k: k in PAD and PAD[k](MAIN[k]))
    return f
def back(box): return lambda: in_box(box if box[0] > 50 else (56, 108, *box[2:]), cape, "body")
def helmet(): piece("head", nil, lambda k: globals()["h_" + k](MAIN[k]))
def bare_ears(): piece("head", nil, lambda k: C.ears(C.FUR["boulder"]))
BOX = {"rook": (54, 107, 66, 115), "ash": (50, 103, 66, 112), "boulder": (42, 118, 73, 119), "vesper": (53, 104, 66, 112), "sable": (55, 105, 66, 113), "flint": (55, 104, 66, 113), "sonjimon": (54, 105, 66, 114)}
## cat: [start of a stroke, what to do]. "head"/"body" = this stroke only shows without that piece; a function = do that before the stroke; ("after", f) = after it
DRESS = {
    "rook": [("b('M62 66Q42 58", back), ("with T(82,103,rot=-13)", torso), ("b('M50 72Q56 62 70", "pad"), ("s('M54 76Q61", "pad"), ("bolt((55,82)", "pad"), ("b('M56 62Q80 74", shoulder(60, 77)), ("s('M64 72Q82", ("after", neck)), ("b('M-30 -10Q-2", "head"), ("for x,y in((1,-20)", "head"), ("for x,y in((1,-20)", ("after", helmet))],
    "ash": [("with T(-4,0)", back), ("with T(88,88", torso), ("b('M56 62Q78 72", shoulder(58, 76)), ("b('M56 62Q78 72", ("after", neck)), ("s('M-25 2Q", "head"), ("s('M-20 -20Q", "head"), ("b('M-29 -9Q", "head"), ("e(-25,1", "head"), ("s('M-22 12Q", "head"), ("be(4,20", "head"), ("be(4,20", ("after", helmet))],
    "boulder": [("leg([(100,106,27)", back), ("arm([(52,84,23)", torso), ("b('M34 78Q40", "pad"), ("b('M34 88L57", "pad"), ("p('M40 78L58", "pad"), ("bolt((39,88)", "pad"), ("b('M48 70Q80 82", shoulder(49, 81, 1.35)), ("b('M48 70Q80 82", ("after", neck)), ("face(F,lambda:(p(", bare_ears),
                ("b('M-33 -6Q-35", "head"), ("b('M-35 -4Q0", "head"), ("s('M-24 -11L-25", "head"), ("p('M-6 -33L2", "head"), ("s('M10 -30L17", "head"), ("bolt((-23,-14)", "head"), ("for q,i,sl", "head"), ("for q,i,sl", ("after", helmet))],
    "vesper": [("b('M62 100L48", back), ("with T(76,102", torso), ("b('M50 72Q56 62 69", "pad"), ("s('M56 74L66", "pad"), ("b('M52 54L62", shoulder(59, 77)), ("b('M52 54L62", ("after", neck)), ("s('M-6 14H1", ("after", helmet))],
    "sable": [("b('M24 60Q24", back), ("s('M38 45Q56", torso), ("b('M52 72Q58 63", "pad"), ("s('M57 78L67", "pad"), ("b('M56 63Q78 73", shoulder(61, 77)), ("b('M56 63Q78 73", ("after", neck)), ("face(F3,m", ("after", helmet))],
    "flint": [("with T(46,82", back), ("with T(97,102", torso), ("b('M56 62Q78 73", shoulder(61, 77)), ("b('M60 71L74", ("after", neck)), ("b('M-30 -9Q-2", "head"), ("for x,y in((-3,-20.5", "head"), ("for x,y in((-3,-20.5", ("after", helmet))],
    "sonjimon": [("lock('M54 30Q36", back), ("with T(92,97", torso), ("b('M58 62Q80 72", shoulder(59, 77)), ("b('M58 62Q80 72", ("after", neck)), ("p('M-27 -17", ("after", helmet))]}
def only(slot, fn):      # this stroke is hidden by a piece worn there
    flush(); ks = PAD if slot == "pad" else SETS; piece("body" if slot == "pad" else slot, fn, lambda k: None if k in ks else fn())
def rewrite(name):
    """the source of a cat, one stroke a line, with the calls of DRESS in between"""
    src = inspect.getsource(ORIG[name]); used = set(); out = []; box = BOX[name]
    if name == "rook": src = src.replace("        rook_head(); ", "        rook_head()\n        ")
    src = re.sub(r"limb\((\[\(9[57],7[25],1[34]\),[^\]]*\]),([HC]),(\d)(,cap=True)?\)", r"arm(\1,\2,F,hand=False)", src)      # two cats draw their far sleeve as a limb
    for line in src.split("\n"):
        ind = line[:len(line) - len(line.lstrip())]; body = line.strip(); parts = [body] if re.match(r"for |with |def |if |\"\"\"", body) else [q for q in re.split(r";\s*", body) if q]
        for q in parts:
            pre, post, wrap = [], [], None
            for i, (start, do) in enumerate(DRESS[name]):
                if not q.startswith(start): continue
                used.add(i); after = isinstance(do, tuple); f = do[1] if after else do
                if isinstance(f, str): wrap = f; continue
                n = f"_{name}_{i}"; C.__dict__[n] = f(box) if f in (torso, neck, back) else f; (post if after else pre).append(f"{ind}{n}()")
            out += pre
            if wrap: out += [f"{ind}def _q():", f"{ind}    {q}", f"{ind}_only('{wrap}',_q)"]
            else: out.append(ind + q)
            out += post
    miss = [DRESS[name][i][0] for i in range(len(DRESS[name])) if i not in used]; assert not miss, (name, miss)
    C.__dict__["_only"] = only; exec("\n".join(out).replace("def " + name, "def worn_" + name, 1), C.__dict__); return C.__dict__["worn_" + name]
def hooks():
    """boots, sleeves and gloves are drawn by helpers of chars.py: these stand in front of them"""
    boot, arm, paw = C.boot, C.arm, C.paw
    def boot2(x, c="#3a3532", y=146, sc_=1, sole="#1b2326"): piece("feet", lambda: flat_piece(boot, 0, c, 0, 1, sole), lambda k: flat_piece(globals()["b_" + k], MAIN[k]), round(x, 1), round(y, 1), sc_)
    def arm2(P, c, F, cuff=None, r=1, rot=0, glove=None, hand=True):
        piece("body", lambda: arm(P, c, F, cuff, r, rot, glove, False), lambda k: arm(P, CLOTH.get(k, MAIN[k]), F, SLEEVE[k], r, rot, glove, False) if k in SLEEVE else arm(P, c, F, cuff, r, rot, glove, False))
        if hand: (ax, ay, _), (x, y, w) = P[-2], P[-1]; L = math.dist((ax, ay), (x, y)); C.paw(x + (x-ax)/L*5, y + (y-ay)/L*5, F, r, rot, glove)
    def paw2(x, y, F, r=1, rot=0, c=None):
        def worn(k):
            with T(x, y, r * 1.05, rot): glove(k)
        piece("paws", lambda: paw(x, y, F, r, rot, c), worn)
    C.boot, C.arm = boot2, arm2
    if PORTRAIT: C.paw = paw2
def plain_grass():      # the respirator hides the stalk of grass
    src = inspect.getsource(C.calm); a = src.index("    s('M20 14Q30 14"); q = src[a:].strip(); exec(src[:a] + f"    def _g(): {q}\n    _nogas(_g)\n", C.__dict__)
C.__dict__["_nogas"] = lambda fn: (flush(), piece("head", fn, lambda k: None if k == "plague" else fn()))

def take(fn, *a):
    C.OUT.clear(); NOW.clear(); MAT[:] = [(1, 0, 0, 1, 0, 0)]; fn(*a); flush(); return list(NOW)
ORIG = {k: getattr(C, k) for k in CATS}; RES = {k: {} for k in CATS}; plain_grass(); KEEP = dict(C.__dict__)
PORTRAIT = True; hooks()
for k in CATS: RES[k]["art"] = take(rewrite(k))
C.__dict__.update(KEEP); PORTRAIT = False      # now the small figures: legs that walk, no gun and no hands, all from detail.py
src = open(H + "/detail.py").read(); D = {"__file__": H + "/detail.py", "__name__": "detail"}; exec(src[:src.index("for k in (\"rook\", \"boulder\"")], D); hooks()
for k in CATS:
    fn = rewrite(k); RES[k]["fight"] = []
    for i in range(7): D["PH"][0] = None if i == 0 else (i - 1) / 6; D["LEGN"][0] = 0; RES[k]["fight"].append(take(fn))

# ---------------------------------------------------------------- the guns: gloves on the paws, the sleeve of the coat
C.__dict__.update(KEEP); src = open(H + "/pack_jobs.py").read(); J = {"__file__": H + "/pack_jobs.py", "__name__": "jobs"}; exec(src[:src.index("# ---------------------------------------------------------------- side job objects")], J)
G, BASE = J["D"], {"last_word": "rook_gun", "eleven_days": "boulder_gun", "slow_sunday": "hand_harpoon", "night_shift": "hand_smg", "house_call": "hand_sprayer", "number_nine": "hand_pistols", "cold_case": "hand_railgun"}
hold0, sleeve0, limb0, near = G["hold"], G["sleeve"], C.limb, [False]
def hold(x, y, r=1.0, rot=0):
    first = near[0]; near[0] = False
    def worn(k):
        with T(x, y, r * 1.08, rot): glove(k, first)
    piece("paws", lambda: hold0(x, y, r, rot), worn)
def sleeve(x, y):
    near[0] = True
    piece("body", lambda: sleeve0(x, y), lambda k: (limb0([(x - 17, y - 2, 13), (x - 4, y, 12)], CLOTH.get(k, MAIN[k]), 3.5, cap=True), limb0([(x - 8, y - .6, 14), (x - 4, y, 13.5)], SLEEVE[k], 2, lw=2.4)) if k in SLEEVE else sleeve0(x, y))
for q in (G, J): q["hold"], q["sleeve"] = hold, sleeve
GUNS = {}
for n, w, h, ax, ay, svg in list(G["S"]):
    if not (n.startswith("hand_") or n in ("rook_gun", "boulder_gun")): continue
    k = float(re.search(r"scale\(([\d.]+)\)", svg)[1])
    for m in [n] + ["hand_" + a for a, o in BASE.items() if o == n]:
        near[0] = False; fn = J["h_" + m[5:]] if m[5:] in BASE else G["g_" + {"rook_gun": "shotgun", "boulder_gun": "launcher"}.get(m, m[5:])]; GUNS[m] = [w, ax, k, take(fn)]
N = {"__file__": H + "/pack_arms.py", "__name__": "arms"}; exec(open(H + "/pack_arms.py").read(), N); N["hold"], N["sleeve"] = hold, sleeve      # flare gun, saw thrower
for m, fn, k, w, ax in N["HAND"]: near[0] = False; GUNS[m] = [w, ax, k, take(fn)]
if __name__ == "__main__":
    small = {int(i) for v in [*(p_ for c in RES.values() for p_ in c["fight"]), *(g[3] for g in GUNS.values())] for q in v for i in (q[1].values() if isinstance(q, list) else [q])}
    f = H + "/../art/wear.json.gz"; d = json.dumps({"t": TXT, "o": [o if i in small else "" for i, o in enumerate(SIL)], "cats": RES, "guns": GUNS}, separators=(",", ":")).encode()
    open(f, "wb").write(gzip.compress(d, 9, mtime=0)); print(len(TXT), "pieces,", len(GUNS), "guns,", len(d) // 1024, "KB, packed", os.path.getsize(f) // 1024, "KB")
