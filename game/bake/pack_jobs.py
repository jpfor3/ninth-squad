"""python3 bake/pack_jobs.py -> art/pack_jobs.*: the objects of the side jobs, and the seven guns only one cat can use, as icon (gun_X) and in the paw (hand_X).
Each keeps the size, grip and muzzle of the gun it is built on, see detail.py (paw) and concept/art/items.py (icon)."""
import json, os, subprocess, sys
H = os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode = True; sys.path.insert(0, H + "/../../concept/art")
import items as I
from items import at, sh, ln, fl, dot, tube, cut, guard, rivets, PG, STEEL, GUN, RUB, BRASS, RED, CREAM
src = open(H + "/detail.py").read(); D = {"__file__": H + "/detail.py", "__name__": "detail"}
exec(src[:src.index("# ---------------------------------------------------------------- one picture")], D)      # its pencils, paws, sleeves and crates, nothing is written
exec(next(l for l in src.splitlines() if l.startswith("def edge")), D)
b, p, s, e, be, dark, T, hold, sleeve, GUNM, DST, draw, math, lite, bolt = (D[k] for k in ("b", "p", "s", "e", "be", "dark", "T", "hold", "sleeve", "GUNM", "STEEL", "draw", "math", "lite", "bolt"))
E, R, tones, K = I.E, I.R, I.tones, I.K
OAK = ("#431d18", "#833826", "#c67748"); GREY = ("#6b5f4e", "#a89a80", "#dfd3b6"); BONE = "#f3e8cd"
def nine(f, x, y, k, c, w): f(f"M{x+4*k:.2f} {y-3*k:.2f}C{x+4*k:.2f} {y-9*k:.2f} {x-4*k:.2f} {y-9*k:.2f} {x-4*k:.2f} {y-3*k:.2f}C{x-4*k:.2f} {y+2*k:.2f} {x+4*k:.2f} {y+2*k:.2f} {x+4*k:.2f} {y-3*k:.2f}C{x+4*k:.2f} {y+3*k:.2f} {x+2*k:.2f} {y+7*k:.2f} {x-2.5*k:.2f} {y+7*k:.2f}", c, w)
def tally(f, x, y, h, gap, c, w):      # eleven days: two fives and one more
    for i in range(11):
        q = x + (i // 5) * gap * 5.4
        if i % 5 == 4: f(f"M{q-gap*.7:.1f} {y+h*.72:.1f}L{q+gap*3.7:.1f} {y+h*.22:.1f}", c, w)
        else: f(f"M{q+(i%5)*gap:.1f} {y}V{y+h}", c, w)

# ---------------------------------------------------------------- icons (barrel along +x, like the base gun)
def last_word():      # Rook: the name in the stock, the red scarf, one big shell kept for the end, a wide mouth
    with at(82, 80, -20, 1.06):
        sh("M-30 -8L-62 6Q-70 10 -70 18L-67 30Q-60 33 -54 28L-26 10Z", OAK, s=7)
        sh("M-68 10L-61 7L-55 28L-66 32Z", BRASS, s=3, h=1.6)
        with at(-56, 20.5, -27, .74):
            for d in ("M0 4V-5Q5 -5 5 -2.5Q5 0 0 0L5 4", "M8.5 -5H12.5V4H8.5Z", "M16 -5H20V4H16Z", "M23.5 -5V4M28.5 -5L24 0L28.5 4"): ln(d, "#f0c48e", 1.9)
        sh("M0 -1H56V9H0Z", GUN, s=4); sh("M-2 -15H60V-2H-2Z", ("#39454d", "#61717a", "#b9c8ca"), s=5)
        sh("M52 -16L71 -23V6L52 -1Z", BRASS, s=6); sh(E(71, -8.5, 4.5, 14.5), ("#5b3a12", "#ffd876", "#fff3c0"), o=2.8, s=0, h=0); fl(E(71.5, -8.5, 2.2, 10), K)
        guard("M-24 8Q-20 26 -4 9")
        sh("M-36 -17H6V12H-30L-37 4Z", BRASS, s=6, inside=lambda: ln("M-33 -13Q-22 -8 -10 -13", "#8a5719", 1.6))
        for x in (-31, -21): sh(R(x, -9, 7, 16, 1.5), RED, o=2, s=2, h=1.4); fl(f"M{x} 3h7v4h-7Z", "#ffd876")
        sh(R(-11, -13, 11, 22, 2), CREAM, o=2.4, s=3, h=1.6); fl("M-11 3h11v5h-11Z", "#c8432a")
        sh("M14 -5H46L49 0V11L46 15H16L12 10V0Z", OAK, s=6, inside=lambda: ln("M20 1L26 9M26 1L32 9M32 1L38 9M38 1L44 9M26 1L20 9M32 1L26 9M38 1L32 9M44 1L38 9", OAK[0], 1.7))
        S = ("#7a1a1c", "#c92f2b", "#f47a62")
        sh("M8 12L17 11L19 27L30 41L20 41L16 48L8 30Z", S, o=2.8, s=5, h=1.6); sh("M5 -18L15 -18L18 15L6 15Z", S, o=2.8, s=5, h=1.8); ln("M10 -14L12 11", S[0], 1.8)
def eleven_days():      # Boulder: eleven marks on the brick red tube, a sack from the wall as padding, three rockets in one
    with at(80, 76, -20, 1.01):
        for y, a in ((-9, 77), (9, 77), (0, 81)): sh(f"M54 {y-6}L64 {y-6}Q{a-2} {y-3} {a} {y}Q{a-2} {y+3} 64 {y+6}L54 {y+6}Z", ("#a3621c", "#f2a93a", "#ffe19a"), o=2.8, s=4, h=1.6)
        sh("M-14 14H0L-4 40Q-12 44 -22 40Z", RUB, s=5); sh("M22 14H34L32 34Q26 37 20 34Z", RUB, s=4); guard("M0 16Q10 32 14 14", 2)
        sh("M-52 -14L-70 -22V22L-52 14Z", GUN, s=6)
        sh("M-54 -18H50V16H-54Z", ("#54261f", "#9a4632", "#d98a64"), s=8)
        tally(ln, -36, -11, 18, 6.6, "#54261f", 5.4); tally(ln, -36, -11, 18, 6.6, BONE, 3.2)
        sh("M44 -22H58V20H44Z", GUN, s=5); rivets("#c3cdcb", 51, -15, 51, 13)
        ln("M10 -20V-17M22 -20V-17", K, 5); sh("M4 -36H28V-22H4Z", RUB, s=4); sh(E(28, -29, 4, 7), tones("#ff9a3c"), o=2.4, s=2, h=0)
        C = ("#7f7257", "#c4b48c", "#efe3bd"); sh("M-64 -19Q-56 -24 -47 -21L-45 19Q-54 24 -64 19Z", C, o=2.8, s=5, h=1.6); ln("M-62 -8L-47 -11M-62 4L-46 1M-62 14L-46 11", C[0], 2)
def slow_sunday():      # Sonjimon: bleached wood, a faded picnic cloth, thread the colour of the sky, a daisy
    CL = ("#48789a", "#7fb2cf", "#d3ecf0"); TH = ("#3f7f8c", "#7cc6cb", "#d5f7ee")
    with at(79, 82, -20, 1.04):
        sh("M-34 -8L-64 -2Q-72 4 -70 14L-66 26L-52 20L-30 10Z", GREY, s=6); ln("M-62 8Q-52 2 -42 3M-60 16Q-50 10 -44 10", GREY[0], 1.8)
        sh("M-34 8H-16L-20 36Q-30 38 -40 34Z", GREY, s=5); guard("M-16 10Q-6 24 2 10", 2)
        tube("M10 -7H62", 4.5, "#c3cdcb", 2.8); sh("M80 -7L56 -23L60 -11H50V-3H60L56 9Z", ("#9a7a3a", "#e3c477", "#fff2c0"), o=3.2, s=4, h=2)
        ln("M20 14C34 30 52 24 50 -4", K, 8); ln("M20 14C34 30 52 24 50 -4", TH[1], 3.6)
        sh("M-36 -16H34L40 -12V-1L34 6H-30L-36 0Z", ("#2f4a4a", "#55807a", "#a5d0bd"), s=6); sh("M-26 -25H4V-16H-26Z", BRASS, o=2.6, s=2, h=1.4)
        c = "M22 -21L40 -20L39 8L46 24L36 22L30 32L25 18L24 6Z"
        def cloth():
            cut(c, PG(25.5, -30, 29, -30, 30, 40, 26.5, 40), "#e9ead9")
            for y in (-12, 1, 14): cut(c, PG(18, y, 50, y, 50, y + 3, 18, y + 3), "#e9ead9")
        sh(c, CL, s=5, h=1.8, inside=cloth)
        sh(E(4, 15, 24), GREY, o=3.4, s=6, h=2.6); sh(E(4, 15, 17), TH, o=2.6, s=5, h=0); ln("M-7 8Q4 1 15 8M-10 14Q4 7 18 14M-8 21Q4 14 16 21M-3 27Q4 22 11 27", TH[0], 2)
        tube("M8 21L20 36", 3, "#849195", 2); dot(21, 37, 4.5, "#e3c477", 2.4)
        for a in range(0, 360, 60):
            with at(4, 15, a): sh(E(0, -7, 3.6, 5), ("#cfc8b0", "#fffaf0", "#ffffff"), o=1.8, s=0, h=0)
        dot(4, 15, 4.6, "#f2b632", 2)
def night_shift():      # Ash: night blue, lit windows down the side, a warm work lamp under the barrel, the moon on the magazine
    N = ("#1c1c38", "#383a68", "#7b80b8"); A = ("#c9781e", "#ffc64f", "#fff3bd")
    with at(76, 74, -20, 1.08):
        tube("M-30 -8H-60L-64 16", 4.6, "#7b80b8", 2.8); sh("M-69 8L-58 10L-61 28L-71 26Z", RUB, s=3)
        sh("M10 2L28 2Q30 30 40 50L20 56Q10 32 10 2Z", N, s=6); fl("M20 25Q30 25 30 35Q28 42 21 42Q26 38 25 33Q24 28 20 25Z", "#ffe7a0")
        sh("M-26 4H-8L-12 36Q-22 40 -32 35Z", RUB, s=5); ln("M-24 13L-11 15M-25 20L-12 22M-27 27L-13 29", "#c9781e", 2.4); guard("M-8 8Q4 24 8 6", 2)
        sh("M42 -12H60V0H42Z", GUN, s=4, h=0); sh("M52 -16H76V4H52Z", RUB, s=5); ln("M59 -10V-1M66 -10V-1", A[1], 2.6)
        sh("M38 6H54L60 3V21L54 18H38Z", BRASS, o=2.8, s=4, h=1.4); sh(E(60, 12, 4.5, 9), A, o=2.6, s=0, h=0); fl(E(61, 11, 2, 5), "#ffffff")
        sh("M-34 -20H38L46 -13V6L40 10H-28L-34 4Z", N, s=7)
        for x in (-25, -14, -3, 8, 19): sh(R(x, -7, 7.5, 9, 1), ("#16162c",) * 3 if x == 8 else A, o=2, s=0 if x == 8 else 3, h=0)
        ln("M31 -11V2M37 -10V1", K, 2.8); ln("M-28 -14H22", N[2], 1.6)
        sh("M-22 -27H24V-20H-22Z", STEEL, s=3, h=1.6); sh("M-14 -38H4V-27H-14Z", RUB, s=3); fl("M0 -35h4v6h-4Z", A[1])
def house_call():      # Sable: a doctor's visit, white enamel, a red heart, clean glass, green only inside
    EN = ("#94a59f", "#ecefe4", "#ffffff")
    with at(79, 76, -20, 1.02):
        h = "M-40 20C-66 26 -72 -14 -44 -14L-26 -10"; tube(h, 5.4, "#c8432a", 2.8); ln(h, "#f58463", 1.6)
        sh("M-26 -21V-32Q-26 -43 -9 -43Q8 -43 8 -32V-21Z", ("#8fbdb6", "#d8f1ea", "#ffffff"), s=0, h=2); fl("M-23 -21V-31Q-14 -35 -8 -31Q0 -27 5 -31V-21Z", "#58d6b2"); fl("M-23 -21V-25H5V-21Z", "#2f9a86"); ln("M-19 -36V-28", "#ffffff", 2.6); dot(-5, -26, 1.8, "#e6fff4"); dot(1, -28, 1.4, "#e6fff4"); sh("M-15 -48H-3V-42H-15Z", BRASS, o=2.4, s=2, h=1)
        t = "M-38 10Q-38 4 -32 4H18Q28 4 28 14V28Q28 38 18 38H-32Q-38 38 -38 32Z"
        sh(t, EN, s=8, inside=lambda: cut(t, PG(13, 0, 19, 0, 19, 44, 13, 44), "#c8432a"))
        sh("M-11 33C-18 27 -24 22 -24 16C-24 8 -14 7 -11 13C-8 7 2 8 2 16C2 22 -4 27 -11 33Z", ("#8f1f1c", "#dc3a2c", "#ff9a84"), o=2.6, s=4, h=2)
        sh("M26 14H36V28H26Z", BRASS, s=3, h=1.4)
        sh("M-30 -21H26L32 -14V2L26 6H-30Z", ("#5f7a78", "#a3bdb6", "#e6f2e8"), s=6); ln("M-22 -13H-6M-22 -7H-6", "#3d5250", 2.4)
        sh(E(15, -17, 10), CREAM, o=2.6, s=3, h=1.6); ln("M15 -17L20 -22", "#c8432a", 2.6)
        sh("M32 -13H52V-1H32Z", STEEL, s=4); sh("M50 -14L74 -24V10L50 0Z", EN, s=6); ln("M58 -15V1", "#dc3a2c", 3.4); sh(E(74, -7, 5, 17), BRASS, s=0, h=1.6); fl(E(74, -7, 1.8, 9), "#8dffd8")
def number_nine():      # Flint: one dark, one gold, the workshop number on both, nine notches filed into the slide
    def gun(slide, trim, plate, front):
        sh("M-34 0L-12 0L-18 40Q-30 45 -42 40Z", ("#a08a62", "#eadfbe", "#fff8e0"), s=7, inside=lambda: ln("M-33 10L-17 13M-36 33L-20 36", "#b59f74", 1.8))
        guard("M-12 6Q8 24 8 4"); ln("M-6 3Q-2 9 -4 13", "#ffd876", 3); sh("M-38 -3H40V7H12L6 11H-34Z", GUN, s=4, h=0); sh("M-42 -20H40L44 -15V-2H-42Z", slide, s=6)
        for i in range(9): ln(f"M{-38+i*3.6:.1f} -15V-7", trim, 1.7)
        sh("M-3 -25H15V0H-3Z", plate, o=2.4, s=3, h=1.4); nine(ln, 6, -12, 1.1, K, 3); ln("M20 -7H37", trim, 2.4); dot(38, -13, 2.4, K)
        sh("M30 -20l2 -5h6v5Z", GUN, o=2, s=0, h=0); sh("M-40 -20v-5h7v5Z", GUN, o=2, s=0, h=0)
    with at(93, 52, -20, 1.06): gun(BRASS, "#7a4c12", CREAM, False)
    with at(74, 98, -20, 1.12): gun(("#122a2d", "#23595a", "#7cc0b4"), "#ffd876", BRASS, True)
def cold_case():      # Vesper: ice on the rails, tape round the body, the paper tag of a case nobody closed
    BL = ("#29405f", "#4d759f", "#a9cfe8"); IC = ("#7fb4dc", "#d3efff", "#ffffff")
    with at(80, 82, -20, 1.02):
        sh("M-34 -8L-70 -4V20L-60 22L-34 10Z", BL, s=6); fl("M-62 3L-44 0V6L-60 11Z", K); sh("M-74 -6H-66V23H-74Z", RUB, s=3, h=1.4)
        sh("M-30 6H-14L-18 34Q-28 37 -37 33Z", RUB, s=5); guard("M-14 9Q-4 24 2 8", 2)
        fl("M4 -9H70V5H4Z", K); fl("M4 -7H70V3H4Z", "#8f9cff"); fl("M4 -4H71V0H4Z", "#f3f1ff")
        for x, l in ((29, 9), (47, 14), (67, 9)): sh(f"M{x-3.5} 11H{x+4}L{x} {14+l}Z", IC, o=2.2, s=0, h=0)
        sh("M2 -18H70L76 -13V-7H2Z", IC, s=4); sh("M2 4H76V9L70 14H2Z", IC, s=4, h=1.4)
        for x in (18, 36, 54): sh(R(x, -21, 8, 38, 2), BL, o=2.6, s=3, h=1.6)
        q = "M-40 -17H0L8 -11V11L2 16H-32L-40 8Z"
        def tape():
            cut(q, PG(-11, -20, 2, -20, -8, 20, -21, 20), "#f0c23c")
            for y in (-13, -2, 9): x = -11 - (y + 20) / 4; cut(q, PG(x, y, x + 13, y - 5, x + 12, y, x - 1, y + 5), K)
        sh(q, BL, s=7, inside=tape); sh(R(-35, -9, 14, 14, 3), ("#5a62c8", "#a6b0ff", "#f3f1ff"), o=2.4, s=4, h=1.4)
        sh("M-24 -24h12v8h-12Z", GUN, o=2.4, s=0, h=0); sh("M-34 -36H-2L4 -32V-24L-2 -22H-34Z", RUB, s=4); sh(E(3, -29, 4, 7), IC, o=2.4, s=0, h=0)
        ln("M2 12Q10 18 11 27", K, 4.4); ln("M2 12Q10 18 11 27", "#e8dcc0", 1.8)
        with at(12, 22, 26): sh("M-11 6L-4 -1H4L11 6V36H-11Z", ("#a98a54", "#e8cd92", "#fff0c4"), o=2.8, s=4, h=1.6); dot(0, 5, 2.4, "#c8432a", 1.6); ln("M-6 14H6M-6 19H3", "#7a6238", 1.8); ln("M-4 25Q-3 21 1 22Q5 24 1 27L0 28.500M0 32V32.300", "#c8432a", 2.600)

# ---------------------------------------------------------------- in the paw (same grip, same muzzle as detail.py)
WD = "#833826"; BR = "#d99a2c"
def h_last_word():
    b("M-4 -4L-26 1L-28 12L-20 13L-3 5Z", WD, 3, lt="#c67748"); b("M-23.5 0L-28 1.5L-29.5 12L-23 13Z", BR, 1.5, 2.2, lt="#ffe08a")
    b("M-5 3L3 4L-1 14L-8 12Z", WD, 2, 2.2); b("M16 0H56V5H16Z", GUNM, 1.5, 2.4); b("M14 -7H58V-1H14Z", "#61717a", 1.8, 2.4, lt="#c5d2d4")
    b("M54 -7.5L66 -12.5V6L54 0Z", BR, 3, 2.4, lt="#ffe08a"); s("M65.5 -9V2.5", "#5b3a12", 2)
    b("M-6 -8H18V5H-2L-6 4Z", BR, 2.5, 2.6, lt="#ffe08a"); p("M-2 -5H2V1H-2ZM4 -5H8V1H4Z", "#b5301f"); b("M10.5 -6.5H16V2H10.5Z", "#f3e8cd", 1, 1.4)
    b("M22 -2.5H50V8H22Z", WD, 3, 2.4, lt="#c67748"); s("M29 -1V6M45 -1V6M48 -1V6", dark(WD, .5), 1.5); s("M20 -5H52", "#eef4f0", 1.2)
    b("M19 -1L25 -2L27 8L31 21L25 18L21 24L18 10Z", "#c92f2b", 3, 2.2, lt="#f47a62"); sleeve(1, 7); hold(1, 7, 1.05, 5); hold(37, 7, .9, -8)
def h_eleven_days():
    b("M-74 -13L-60 -9V9L-74 13Z", GUNM, 3)
    for y, a in ((-6, 69), (6, 69), (0, 74)): b(f"M54 {y-4}L{a-8} {y-3.5}L{a} {y}L{a-8} {y+3.5}L54 {y+4}Z", "#f2a93a", 2, 2.2, lt="#ffe19a")
    b("M-62 -10H52V10H-62Z", "#9a4632", 4, lt="#d98a64"); tally(s, -38, -6, 12, 6, "#54261f", 5); tally(s, -38, -6, 12, 6, "#fff3d8", 3)
    b("M48 -11.5H56V11.5H48Z", GUNM, 3); b("M34 -17L46 -18V-10H34Z", GUNM, 2, 2.3); e(42, -14, 2, f="#ffb52e"); b("M37 9H45L42 21H35Z", GUNM, 2, 2.3)
    b("M-66 -12L-50 -11.5L-48 11.5L-66 12Z", "#c4b48c", 4, 2.4, lt="#efe3bd"); s("M-64 -5L-50 -7M-64 2L-49 0M-64 8L-49 6", "#7f7257", 1.6); sleeve(-8, 15); hold(-6, 15, 1.35); hold(39, 14, 1.3)
def h_slow_sunday():
    b("M-24 -3L-6 -5V6L-22 9Z", "#a89a80", 3, 2.4, lt="#e6dbc0"); s("M-20 1L-10 -1", "#6b5f4e", 1.2); b("M-8 -8H22V6H-8Z", "#55807a", 3.5, 2.6, lt="#a5d0bd"); b("M-6 -12H8V-8H-6Z", BR, 1, 1.8, lt="#ffe08a")
    b("M22 -5H46V1H22Z", DST, 2, 2.2); b("M40 -6.5H46.5V2.5H40Z", "#e3c477", 1.5, 2, lt="#fff2c0")
    b("M16 -13L27 -14L28 6L33 19L26 16L21 23L18 9Z", "#7fb2cf", 3, 2.3, lt="#d3ecf0"); p("M20.5 -12.5L22.5 -12.7L24.5 12L22.5 15ZM17 -7L27 -7.5V-5.3L17.2 -4.8ZM18 3L28 2.5L28.4 4.700L18.300 5.200Z", "#e9ead9")
    be(6, 7, 7.5, 7, "#7cc6cb", 2, lw=2.2, lt="#d5f7ee")
    for i in range(6): e(6 + 3.4*math.cos(i*math.pi/3), 7 + 3.4*math.sin(i*math.pi/3), 2.2, f="#fffaf0")
    e(6, 7, 1.9, f="#f2b632"); s("M-4 -5H14", "#a5d0bd", 1.2); sleeve(-5, 7); hold(-5, 7, 1); hold(30, 5, .9)
def h_night_shift():
    N = "#383a68"; b("M-8 -4L-24 -5V3L-8 2Z", GUNM, 2, 2.4); b("M-3 3L5 3L2 15L-6 13Z", GUNM, 2, 2.4); b("M12 3L20 3L23 20L15 21Z", N, 2.5, 2.4, lt="#7b80b8"); b("M26 -4H42V1H26Z", DST, 1.5, 2.4)
    b("M27 3H36L40 1V13L36 11H27Z", BR, 2, 2.2, lt="#ffe08a"); be(40, 7, 3, 6, "#ffe28a", 0, lw=2); e(40.5, 6.5, 1.3, 3.2, "#ffffff")
    b("M-10 -9H24L28 -6V4H-10Z", N, 3, lt="#7b80b8"); p("M-7 -5.5H-2V-.5H-7ZM1 -5.5H6V-.5H1ZM17 -5.5H22V-.5H17Z", "#ffcf5c"); p("M9 -5.5H14V-.5H9Z", "#1c1c38"); p("M-4 -5.5H-2V-3H-4ZM4 -5.5H6V-3H4ZM20 -5.5H22V-3H20Z", "#fff3bd")
    b("M4 -14H15V-9H4Z", GUNM, 1.5, 2.2); e(13.5, -11.5, 1.6, f="#ffcf5c"); b("M39 -6H44V3H39Z", GUNM, 0, 2); sleeve(1, 8); hold(1, 8, .95); hold(18, 10, .85, 70)
def h_house_call():
    b("M-4 3L4 4L1 14L-7 12Z", GUNM, 2, 2.2); b("M20 -3H44V2H20Z", DST, 1.5, 2.4); b("M-12 -7H22V5H-12Z", "#a3bdb6", 3, lt="#e6f2e8")
    b("M-3 -16Q8 -20 19 -16V-7H-3Z", "#e2f6ef", 0, 2.4, lt="#ffffff"); p("M-1.5 -12.5Q4 -14 8 -12.5Q13 -11 17.5 -12.5V-8.3H-1.5Z", "#58d6b2"); s("M1 -15V-11", "#ffffff", 1.6); b("M4 -21H12V-17.5H4Z", BR, 1, 1.8, lt="#ffe08a")
    s("M22 -1Q32 -10 40 -2", K, 5); s("M22 -1Q32 -10 40 -2", "#dc3a2c", 2.4)
    b("M42 -5L54 -9V8L42 4Z", "#ecefe4", 2.5, 2.4, lt="#ffffff"); s("M54.5 -6V5", "#8dffd8", 2); s("M46 -5V4", "#dc3a2c", 1.8)
    b("M4 4H21Q25 4 25 8V15Q25 19 21 19H4Q0 19 0 15V8Q0 4 4 4Z", "#ecefe4", 3, 2.4, lt="#ffffff"); p("M14 17.5C10 14.5 7.5 12 7.5 9C7.5 5 12.500 4.500 14 7.500C15.500 4.500 20.500 5 20.500 9C20.500 12 18 14.500 14 17.500Z", "#dc3a2c"); s("M16.500 7.300Q18.500 7.300 18.500 9.300", "#ff9a84", 1.300); sleeve(-4, 9); hold(-4, 9, .95); hold(31, 6, .85)
def h_number_nine():
    def gun(c, lt, pl, ink):
        b("M-5 0L4 1L2 14L-7 12Z", "#eadfbe", 2.5, 2.4); s("M4 3Q9 9 11 3", K, 1.8); b("M-7 -8H25V-1L20 1H-5Z", c, 2.6, 2.6, lt=lt); b("M25 -6.5H31V-2.5H25Z", GUNM, 0, 2)
        s("M-4.5 -6V-2.5M-2 -6V-2.5M.5 -6V-2.5", ink, 1.1); s("M17 -3H24", ink, 1.4); b("M4 -11H14V1.5H4Z", pl, 1, 1.8); nine(s, 9, -4.5, .72, K, 1.7)
    with T(8, -13, .92): gun(BR, "#ffe9a0", "#fff6da", "#7a4c12"); hold(-1, 6, .95)
    gun("#23595a", "#7cc0b4", "#ffd876", "#ffd876"); sleeve(-1, 7); hold(-1, 7, 1)
def h_cold_case():
    B = "#4d759f"; b("M-8 -5L-32 -2L-34 11L-26 12L-20 5L-6 4Z", B, 3, lt="#a9cfe8"); b("M-4 3L4 4L0 14L-7 12Z", GUNM, 2, 2.2); s("M20 -1H98", K, 6); s("M22 -1H98", "#8f9cff", 3.6); s("M24 -1H97", "#ffffff", 1.4)
    for x, l in ((66, 8), (81, 11), (89, 6)): b(f"M{x-3} 6H{x+4}L{x} {8+l}Z", "#d3efff", 0, 1.8)
    b("M18 -9H98L104 -4H18Z", "#d3efff", 1.6, 2.4, lt="#ffffff"); b("M18 2H104L98 7H18Z", "#a8cbe4", 1.6, 2.4, lt="#ffffff")
    for x in (40, 70): b(f"M{x} -11H{x+5}V9H{x}Z", B, 0, 2, lt="#a9cfe8")
    b("M-10 -8L20 -10V8H4L-10 5Z", B, 3, lt="#a9cfe8"); p("M8 -8.3L14 -8.7L10 6.8H4.5L4 6.5Z", "#f0c23c"); p("M8 -5L13.3 -3L12.6 0L7 -2.5ZM6.5 1L11.5 3.5L10.8 6.3L5.5 4Z", K); p("M-5 -4H3V-1H-5Z", "#c3c9ff")
    b("M-6 -17H20L24 -19V-11L20 -13H-6Z", GUNM, 2, 2.4); e(23, -15, 1.4, 3, f="#d3efff"); s("M0 -12V-9M13 -12V-9", K, 2.4)
    s("M24 6L27 11", K, 3.6); s("M24 6L27 11", "#e8dcc0", 1.6)
    with T(28, 9, 1, -14): b("M-8 5L-3 0H3L8 5V25H-8Z", "#e8cd92", 2, 2.4, lt="#fff0c4"); e(0, 5, 1.6, f="#c8432a"); s("M-4 11H4M-4 15H2", "#7a6238", 1.5); s("M-3 18.500Q-2 15.500 1 16.500Q4 18 0 20.500M-.5 23.300V23.500", "#c8432a", 1.800)
    sleeve(0, 9); hold(0, 9, 1.15); hold(52, 9, 1.1)

# ---------------------------------------------------------------- side job objects: x 0 = middle, y 0 = front edge on the ground (thing_, load_) or the centre of the circle (mark_)
crate, rust, wrench, C, MB = D["crate"], D["rust"], D["_wrench"], D["C"], D["M"]; WOODC = "#94693f"
def glow(x, y, r, c, k=.16): [e(x, y, r*q, f=c, op=k) for q in (1, .72, .46)]
def thing_radio():      # the tower set: whip antenna, speaker, a dial that is still lit
    s("M15 -38L19 -55", K, 4.4); s("M15 -38L19 -55", "#c5cfcd", 2); e(19, -55, 2.1, f="#c8432a", st=K, w=1.3)
    s("M-12 -39V-45H8V-39", K, 5.6); s("M-12 -39V-45H8V-39", "#8a979a", 2.8)
    b("M-23 -39H23V0H-23Z", "#5f7466", 4.5, 2.6, lt="#a3b8a4"); b("M-23 -39H23V-33H-23Z", "#7f9685", 2, 2.2, lt="#c3d6c2"); p("M-21 -5H21V-1.5H-21Z", "#34433b")
    be(-10.5, -18, 9.5, c="#222c31", t=2, lw=2); s("M-16.500 -21.500H-4.500M-18 -18H-3M-16.500 -14.500H-4.500", "#71828a", 1.5)
    glow(11, -23, 12, "#ffcf5c", .13); b("M3 -29H19.500V-18H3Z", "#ffc64f", 0, 2, lt="#fff3bd"); p("M4.200 -28H18.300V-25.500H4.200Z", "#fff0b4"); s("M6 -20V-22M9 -20V-23M12 -20V-22M15 -20V-23", "#8a5719", 1); s("M13.500 -19.500L11 -27", "#c8432a", 1.5)
    be(6.500, -11, 3.6, c="#c9b17a", t=1, lw=1.6); be(16, -11, 3.6, c="#c9b17a", t=1, lw=1.6); s("M6.500 -11V-13.500M16 -11L18 -12.500", K, 1.2); bolt((-20, -36), (20, -36), (-20, -3), (20, -3))
def thing_flour():      # two sacks tied with string, an ear of wheat on the front one
    def ear(x, y):
        s(f"M{x} {y+9}V{y-8}", "#a8741c", 1.8)
        for i in range(3): s(f"M{x} {y-3+i*4}L{x-4.500} {y-7+i*4}M{x} {y-3+i*4}L{x+4.500} {y-7+i*4}", "#d99a2c", 2.6)
    b("M2 -6Q0 -22 6 -32L10 -36L7 -43L13 -41L18 -44L19 -36Q26 -28 25 -4Q14 1 2 -6Z", "#cdbb92", 5, 2.6, lt="#f1e4c0"); s("M8.500 -35.500L19 -35.500", "#8c5a34", 2.4)
    b("M-23 -3Q-27 -20 -18 -32L-12 -37L-17 -45L-8 -43L-1 -46L-3 -37Q9 -29 9 -14Q9 -5 6 -1Q-8 3 -23 -3Z", "#e6dab8", 6, 2.6, lt="#fffaf0"); s("M-13 -36.500Q-8 -34.500 -2 -36.500", K, 4.400); s("M-13 -36.500Q-8 -34.500 -2 -36.500", "#b5713c", 2.4); s("M-2.500 -36L3 -31M-3 -35L-1 -29", "#b5713c", 1.4)
    s("M-19 -26Q-15 -30 -12 -32M3 -25Q0 -30 -4 -32M-21 -8L-17 -10", "#a89668", 1.4); ear(-7, -14); e(-13, -1, 9, 2.4, "#fffaf0"); e(-4, 0, 5, 1.8, "#fffaf0"); e(12, -1, 3, 1.3, "#fffaf0")
def thing_books():      # log books and loose papers in a box, tied with cord
    for x, w, h, c, l in ((-19, 9, 44, "#8a3b2c", "#c9745a"), (-10, 7, 40, "#d0b06a", "#f2dc9c"), (-3, 9, 46, "#35566a", "#7fa6b8"), (6, 6, 41, "#59704c", "#9bb488")):
        b(f"M{x} {-h}H{x+w}V-18H{x}Z", c, 2, 2.2, lt=l); s(f"M{x+2} {-h+5}H{x+w-2}M{x+2} {-h+8}H{x+w-2}", "#f0dba8", 1.2)
    b("M12 -40L21 -43L22 -18H13Z", "#efe6d2", 2, 2, lt="#ffffff"); s("M14.500 -35L19.500 -36.500M14.500 -31L19.500 -32.500M14.800 -27L18 -28", "#7a6e58", 1.1)
    b("M-23 -26H23V0H-23Z", WOODC, 4, 2.6, lt="#c39460"); s("M-21 -17.500H21M-21 -9H21", "#5f4229", 1.5); b("M-23 -26H-17V0H-23Z", "#a87a4b", 1.5, 2); b("M17 -26H23V0H17Z", "#a87a4b", 1.5, 2); bolt((-20, -22), (20, -22), (-20, -4), (20, -4))
    b("M-12 -21H4V-10H-12Z", "#efe6d2", 1.5, 1.8, lt="#ffffff"); s("M-9 -17.500H1M-9 -14H-3", "#5b4a3a", 1.3)
    for w, c in ((4.2, K), (2.1, "#d8c48a")): s("M10 -1V-43M-22 -23H22", c, w)
    for w, c in ((3.8, K), (1.9, "#f0dfae")): s("M10 -23Q2 -32 2 -26Q3 -22 10 -23Q18 -32 18 -26Q17 -22 10 -23L6 -16M10 -23L14 -16", c, w)
def load_engine():      # a ship engine, lies over the crates of the cart
    s("M8 -66V-72Q8 -76 13 -76H19", K, 9); s("M8 -66V-72Q8 -76 13 -76H19", "#b8783a", 5.4); s("M9.500 -67V-72Q10 -74.500 13 -74.700H18", "#f0b878", 1.4)
    b("M-33 -39H32V-32H-33Z", "#3b474b", 2, 2.4, lt="#71828a"); b("M-32 -57H31V-37H-32Z", "#4f7a78", 5, 2.6, lt="#93bdb4")
    for x in (-32, -20.500, -9): b(f"M{x} -69H{x+10.500}V-54H{x}Z", "#6f8f8c", 3, 2.3, lt="#b4d0c6"); b(f"M{x+2} -73H{x+8.500}V-68H{x+2}Z", "#d99a2c", 1.2, 1.8, lt="#ffe08a"); s(f"M{x+2} -64H{x+8.500}M{x+2} -60H{x+8.500}", "#35504f", 1.4)
    b("M1.500 -67H14V-54H1.500Z", "#5d6c70", 2.5, 2.2); s("M-28 -51H-2", K, 5.4); s("M-28 -51H-2", "#d08a45", 2.8); [s(f"M{x} -51V-55", K, 3.6) or s(f"M{x} -51V-55", "#d08a45", 1.8) for x in (-26.500, -15, -3.800)]
    be(19, -47, 13.5, c="#3e4b52", t=3.5, lw=2.6, lt="#8fa0a6"); be(19, -47, 9, c="#c8432a", t=2.5, lw=1.8, lt="#f08a6a"); [s(f"M19 -47L{19+8*math.cos(a):.1f} {-47+8*math.sin(a):.1f}", K, 2.2) for a in (.4, 1.97, 3.54, 5.11)]; be(19, -47, 3, c="#c5cfcd", t=0, lw=1.6)
    b("M-25 -47H-9V-40.500H-25Z", "#d9cba8", 0, 1.6); s("M-22 -44H-12", "#5b3a2a", 1.5); bolt((-29, -41), (-5, -41), (2, -41), (-30, -35), (29, -35)); s("M-26 -72Q-12 -82 2 -62", K, 3.4); s("M-26 -72Q-12 -82 2 -62", "#d8c48a", 1.7)
def mark_lamp(on):
    if on: glow(9, -48, 15, "#ffd56a", .17); e(3, -6, 19, 6, "#ffd56a", op=.24)
    be(0, -7, 8, 3.6, "#2b3539", 1.5, lw=2.2); b("M-5 -16H5L6 -7H-6Z", "#3e4b52", 2, 2.2); b("M-2.200 -53H2.200V-15H-2.200Z", "#4b5b61", 1.6, 2.2, lt="#9fb0b4"); b("M-4 -36H4V-32.500H-4Z", "#3e4b52", 0, 1.6)
    s("M0 -53Q1 -59 9 -58V-55", K, 5); s("M0 -53Q1 -59 9 -58V-55", "#71828a", 2.4); s("M1 -46L7 -55", K, 1.6)
    b("M4.500 -51H13.500L15 -42H3Z", "#ffdf7a" if on else "#2a3a40", 0 if on else 2, 2.2, lt="#fff8dc" if on else "#6d868c"); b("M2.500 -51L6 -55.500H12L15.500 -51Z", "#3e4b52", 1.5, 2); b("M4 -42.500H14V-39.500H4Z", "#3e4b52", 0, 1.8)
    if on: e(9, -46.500, 2.7, 3.4, "#ffffff")
    else: s("M10 -50.500L7.500 -47L10.500 -45L9 -42.500", "#b9cdd0", 1)
def mark_engine(on):
    if on: e(-13, -47, 4.5, f="#eef4f0", op=.75); e(-8, -53, 3.2, f="#eef4f0", op=.55); e(-15.500, -40, 3, f="#eef4f0", op=.85)
    e(0, -5, 25, 5, "#070b0c", op=.35)
    b("M-20 -12H20V-6H-20Z", WOODC, 1.5, 2.2, lt="#c39460"); c = "#5f9a92" if on else "#59706d"; l = "#b8e6d4" if on else "#8fa6a0"
    b("M-16 -35H-10V-24H-16Z", "#8a979a" if on else "#6b5a4c", 1.5, 2); b("M-19 -27H13V-11H-19Z", c, 3.5, 2.4, lt=l); b("M-7 -37H3V-25H-7Z", c, 2.5, 2.2, lt=l); s("M-5 -33H1M-5 -29.500H1", dark(c, .5), 1.3); b("M-5 -40.500H1V-36.500H-5Z", "#e0a030", 1, 1.7, lt="#ffe08a")
    be(12, -20, 9.500, c="#3e4b52", t=2.5, lw=2.3, lt="#8fa0a6"); be(12, -20, 5.6, c="#d9a441" if on else "#7b5a34", t=1.500, lw=1.5, lt="#ffe08a" if on else "#a98355"); e(12, -20, 1.8, f="#e6ecea")
    e(-13, -19, 2.9, f="#7dff9a" if on else "#5a2320", st=K, w=1.5)
    if on: glow(-13, -19, 6.500, "#7dff9a", .15); s("M20 -29Q24 -25 24 -19M23.500 -32Q28 -27 28 -19", "#dfeee8", 1.5, .75)
    else:
        rust(-17, -25, 22, 10); p("M-15 -10Q-13 -3 -9 -5Q-5 -2 -2 -6L-4 -10Z", "#1a1512")
        with T(8, -31, .54, 27): b("M-4 -30H4V26H-4Z", DST, 1.4, 2.1, lt="#dfe6e4"); b("M-5 -28L-13 -36L-12 -50L-5 -54V-43L0 -40L5 -43V-54L12 -50L13 -36L5 -28Z", DST, 1.8, 2.1, lt="#dfe6e4"); p("M-2.500 -14H2.500V8H-2.500Z", "#c8432a")
def mat(c, d):
    e(0, -4, 27, 6, "#070b0c", op=.35); b("M-26 -6L-21 -15H22L27 -6L24 -2H-24Z", c, 2.5, 2.3, lt=lite(c, .35)); s("M-18 -4L-15 -13M18 -4L15 -13", d, 2.2)
def thin(f): C.b, k = (lambda d, c, t=4, lw=2.8, **q: b(d, c, t*.42, 1.9, **q)), C.b; f(); C.b = k      # outlines do not shrink with the drawing
def cat_head(F, well):
    thin(lambda: (C.ears(F), C.b(C.SKULL, F[0], 5, dk=F[1], lt=F[2]))); C.stripes(F[1])
    p("M-2 11Q3 4 13 3Q23 4 26.500 9Q25 19 12 21.500Q1 20 -2 11Z", F[3]); p("M9.500 3.500Q14 2.500 18.500 3.500L15 8Z", "#a8505a"); s("M7.500 13Q11 16.500 15 11Q19 16 22 12" if well else "M9 16Q14 12 19 15.500", K, 2.6)
    if well:
        for x, w in ((-6, 1), (21, .65)): e(x, -1, 6.5*w, 6.5, F[4], st=K, w=3.6); e(x + 1, -.5, 2.6*w, 4.6); e(x + 2, -2.500, 1.500*w, 1.8, "#ffffff")
    else: s("M-15 0Q-7 6 1 0M16 0Q21 5 26 0", K, 3.6); s("M-15 -9L-1 -11", F[1], 2.4)
def rat_head(well):
    eye = MB.f("M-20 -2L-14 -11L4 -13L4 1L-8 5Z", "#1b1213") + MB.ci(-7, -4, 6.4, "#ffe2a0") + MB.ci(-8, -3.500, 4.2, "#1b1213") + MB.ci(-6.200, -5.600, 1.7, "#ffffff") if well else MB.ln("M-19 -1Q-9 5 1 -5", K, 3.6)
    return MB.head(("#8f8077", "#5b4c44", "#b9a28c"), near=1, far=0, eye=eye)
def put(svg, x, y, k, rot=0): (a, _, _, _, u, v) = C.MAT[-1]; C.OUT.append(f'<g transform="translate({x} {y}) rotate({rot}) scale({k})">{svg}</g>')
def sweat(*q): [p(f"M{x} {y-3.500}Q{x+2.700} {y} {x} {y+1.500}Q{x-2.700} {y} {x} {y-3.500}Z", "#9fe0f2") for x, y in q]
def mug(x, y): b(f"M{x-3.500} {y-4}H{x+3.500}V{y+3.500}H{x-3.500}Z", "#d9d2c0", 1.500, 1.8, lt="#ffffff"); s(f"M{x-1.500} {y-7}Q{x-3} {y-9} {x-1.200} {y-11}M{x+1.800} {y-7}Q{x+.4} {y-9} {x+2.200} {y-11}", "#eef4f0", 1.2, .8)
CF = ("#b98a5a", "#7a5233", "#dcb184", "#f3e6cb", "#8fd0a0")
def mark_patient(on):
    mat("#6f8a94", "#a9c0c4")
    if on:
        b("M-10 -8Q-12 -24 -3 -26Q7 -25 8 -8Z", CF[0], 4, 2.3, dk=CF[1], lt=CF[2]); s("M-10 -20L6 -21", "#f3efe2", 3.600)
        b("M-13 -5Q-12 -13 0 -13Q17 -14 21 -8L20 -4H-12Z", "#d9b45a", 3, 2.3, lt="#fbe6a4"); s("M4 -12L6 -5M12 -12L14 -5", "#a87a2c", 1.8)
        with T(0, -33, .37): cat_head(CF, 1)
        be(8, -18, 2.900, c=CF[0], t=1, lw=1.7); mug(12.500, -18)
    else:
        b("M-24 -9L-22 -17H-8L-6 -9Z", "#e4dccb", 2, 2.2, lt="#ffffff")
        b("M-9 -7Q-9 -19 3 -19Q18 -19 24 -11L23 -5H-8Z", "#7f7a8c", 4, 2.400, lt="#b5b0c2"); s("M0 -18Q2 -12 1 -6M11 -17Q13 -11 12 -6", "#5a566a", 1.8)
        with T(-14, -18, .37, -78): cat_head(CF, 0); b("M-20 -25L10 -29L13 -18L-18 -13Z", "#8fc3d6", 1.4, 1.8, lt="#d8f0f6")
        sweat((-3, -30), (-25, -30), (1, -24))
def mark_patient_rat(on):
    mat("#6b6550", "#a39a76"); f = ("#8f8077", "#5b4c44", "#b9a28c")
    if on:
        s("M9 -8Q22 -6 24 -14", K, 5); s("M9 -8Q22 -6 24 -14", "#cb9a8a", 2.6)
        b("M-8 -8Q-9 -23 0 -25Q11 -25 12 -8Z", f[0], 4, 2.3, dk=f[1], lt=f[2]); b("M-7 -21L10 -23L11 -18.500L-8 -16.500Z", "#f3efe2", 1.500, 1.7)
        b("M-20 -4L-21 -8Q-16 -14 0 -13Q12 -13 14 -5L13 -4Z", "#7d9a62", 3, 2.3, lt="#b9d096"); s("M-5 -12L-7 -5M-12 -12L-14 -5", "#53693f", 1.8)
        put(rat_head(1), 2, -31, .38); be(-8, -17, 2.700, c="#cb9a8a", t=1, lw=1.7); mug(-12.500, -17)
    else:
        b("M24 -9L22 -17H8L6 -9Z", "#cbbf9f", 2, 2.2, lt="#f1e6c8"); s("M-22 -8Q-30 -8 -29 -15", K, 4.600); s("M-22 -8Q-30 -8 -29 -15", "#cb9a8a", 2.4)
        b("M9 -7Q9 -19 -3 -19Q-18 -19 -24 -11L-23 -5H8Z", "#7a6a5c", 4, 2.4, lt="#ab9a88"); s("M0 -18Q-2 -12 -1 -6M-11 -17Q-13 -11 -12 -6", "#55483e", 1.8); b("M-16 -15L-9 -16L-8 -10L-15 -9Z", "#a8894f", 1, 1.3)
        put(rat_head(0), 14, -17, .38, 72); b("M15 -26L21 -21L18 -17.500L12 -22.500Z", "#8fc3d6", 1.500, 1.8, lt="#d8f0f6"); sweat((4, -33), (24, -30), (0, -26))
def mark_wall(on):
    if on: glow(0, -25, 28, "#7ff5e6", .08)
    e(1, -5, 27, 5, "#070b0c", op=.35); c, d, l = ("#9a95a6", "#625d72", "#d6d2dc") if on else ("#7d766c", "#544e48", "#a59c8c")
    b("M-24 -5V-30L-17 -33L-13 -39L-3 -37L3 -42L13 -39L16 -34L24 -31V-5Z", c, 5, 2.6, dk=d, lt=l); s("M-22 -14H-9M8 -14H22M-22 -24H-15M15 -23H22M-14 -13V-6M12 -13V-6M-18 -23V-15M19 -22V-15", d, 1.7)
    q = "M-11 -34Q-10 -24 -15 -12M-4 -35Q-3 -23 -8 -10M4 -37Q4 -23 -1 -10M11 -35Q11 -23 6 -12"
    if on: s(q, "#0f3b3e", 5); s(q, "#5fe6d6", 3.2); s(q, "#eafffb", 1.2); [s(f"M{x-2.200} {y}H{x+2.200}M{x} {y-2.200}V{y+2.200}", "#d6fff6", 1.1) for x, y in ((-20, -39), (22, -39), (18, -11))]
    else:
        s(q, "#3a3532", 3.4); s(q, "#91897c", .9, .7); [p(f"M{x-w} {y}Q{x-w*.4} {y-5} {x} {y-3.500}Q{x+w*.6} {y-5.500} {x+w} {y}Q{x} {y+3.500} {x-w} {y}Z", "#b5a98f", .85) for x, y, w in ((-15, -29, 7), (10, -31, 9), (-2, -20, 8), (13, -16, 7), (-14, -10, 7))]
        s("M14 -39Q20 -36 24 -30M16 -34Q18 -31 23.500 -25M24 -31L15 -33", "#d8d2c4", .8, .8); p("M-26 -4Q-20 -9 -12 -5Q0 -8 8 -4.500Q18 -9 26 -4Q0 0 -26 -4Z", "#b5a98f", .9)
def mark_signal(on):
    e(1, -6, 13, 4, "#070b0c", op=.35); b("M-8 -13H8V-6H-8Z", "#6d7672", 2, 2.2); b("M-2.400 -34H2.400V-12H-2.400Z", "#8a979a", 1.500, 2.2, lt="#dfe6e4"); s("M-2 -28H2M-2 -22H2M-2 -16H2", K, 1.3)
    b("M-8 -58Q0 -63 8 -58V-32H-8Z", "#2b3539", 3, 2.4, lt="#71828a"); s("M-7.500 -34H7.500", "#e0a030", 2)
    for y, c, l, k in ((-51.500, "#ff4a2a", "#ffc0a0", not on), (-40.500, "#5dff8a", "#e0ffe6", on)):
        if k: glow(0, y, 13, c, .17)
        e(0, y, 4.6, f=c if k else ("#4a1f1c" if y < -45 else "#1c4030"), st=K, w=1.7)
        if k: e(1, y - 1, 1.9, f=l)
        s(f"M-5.500 {y-2.500}Q0 {y-8.500} 5.500 {y-2.500}", K, 3.400); s(f"M-5.300 {y-3}Q0 {y-8.300} 5.300 {y-3}", "#71828a", 1.4)
O = [("thing_radio", thing_radio, 64, 66, 32, 57, "M22 0H34L40 -10V-20H22Z"), ("thing_flour", thing_flour, 64, 66, 32, 57, "M20 0H32L38 -9V-18H22Z"), ("thing_books", thing_books, 64, 66, 32, 57, "M22 0H34L40 -10V-20H22Z"), ("load_engine", load_engine, 106, 88, 48, 80, "")]
O += [(f"mark_{n}_{i}", lambda f=f, i=i: f(i), w, h, w // 2, ay, "") for n, f, w, h, ay in (("lamp", mark_lamp, 48, 68, 66), ("signal", mark_signal, 34, 68, 66), ("engine", mark_engine, 60, 62, 60), ("wall", mark_wall, 66, 60, 56), ("patient", mark_patient, 62, 52, 49), ("patient_rat", mark_patient_rat, 62, 52, 49)) for i in (0, 1)]

# ---------------------------------------------------------------- one picture: name, base gun (its frame is copied), scale in the paw
L = [("last_word", "rook_gun", .46), ("eleven_days", "boulder_gun", .36), ("slow_sunday", "hand_harpoon", .5), ("night_shift", "hand_smg", .5), ("house_call", "hand_sprayer", .5), ("number_nine", "hand_pistols", .52), ("cold_case", "hand_railgun", .38)]
M = json.load(open(H + "/../art/pack_detail.json")); man = {}; body = ""; x = 0
for i, (n, base, k) in enumerate(L):
    I.icon("gun_" + n)(globals()[n]); g = I.ICONS["gun_" + n]; q = I.bounds(g)
    if min(q) < 1 or max(q) > 159: print("OUT OF BOX", n, *map(round, q))
    man["gun_" + n] = [i*66*3, 0, 192, 192, 0, 0]; body += f'<svg x="{i*66+1}" y="1" width="62" height="62" viewBox="0 0 160 160">{g}</svg>'
    w, h, ax, ay = M[base][2] // 3, M[base][3] // 3, M[base][4], M[base][5]; c = draw(globals()["h_" + n])
    man["hand_" + n] = [x*3, 66*3, w*3, h*3, ax, ay]; body += f'<svg x="{x}" y="66" width="{w}" height="{h}" viewBox="{-ax} {-ay} {w} {h}"><g filter="url(#gun)"><g transform="scale({k}) translate(0 -2)">{c}</g></g></svg>'; x += w + 2
W = 516; x, y, row = 0, 108, 0
for n, f, w, h, ax, ay, sd in O:
    if x + w > W: x = 0; y += row + 2; row = 0
    man[n] = [x*3, y*3, w*3, h*3, ax, ay]; body += f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="{-ax} {-ay} {w} {h}">{D["sh"](sd) if sd else ""}{draw(f)}</svg>'; x += w + 2; row = max(row, h)
HT = y + row
open(H + "/pack_jobs.html", "w").write(f'<!DOCTYPE html><body style="margin:0;background:transparent;overflow:hidden"><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{HT}" style="display:block"><defs>{D["edge"]("gun", .5, .4)}</defs>{body}</svg>')
r = subprocess.run(["node", "../../concept/shoot.mjs", "file://" + H + "/pack_jobs.html", "../art/", str(W), str(HT), "3", "clear:", "wait:900", "shot:pack_jobs"], cwd=H, capture_output=True, text=True); print(r.stderr[:300])
json.dump(man, open(H + "/../art/pack_jobs.json", "w")); print(W*3, HT*3)
os.remove(H + "/pack_jobs.html")
