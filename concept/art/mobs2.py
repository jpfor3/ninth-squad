"""python3 art/mobs2.py -> writes art/mobs2.json (4 more rats, same construction as mobs.py)."""
import json, math, os, sys
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mobs import *

def strap(d, c=LEATHER, w=5): return ln(d, K, w+2.6) + ln(d, c[0], w)  # no stitching, to save bytes
COPPER = ('#c8743a', '#824420', '#f0a868')
WOOD = ('#94744f', '#634a31', '#bd9a6d')

def flarerat():
    c, A = BROWN, ('#f0388c', '#9c1f5c', '#ff8cc0')
    N = ('#4d5566', '#313746', '#717c90')
    o = tail([(98, 120), (126, 138), (128, 98), (154, 108)], 9, 6)
    # rack of signal flares, fanned out
    for x, y, r in ((130, 62, 38), (121, 55, 25), (110, 50, 12)):
        o += g(x, y, shp('M-6 30L-6 -20L6 -20L6 30Z', N, 'M-6 30h5v-50h-5Z') + shp('M-6 -20L-6 -30L0 -38L6 -30L6 -20Z', A, 'M-6 -20v-10L0 -38L-1 -20Z', w=2.6) + ln('M-6 -11h12M-6 -5h12', A[0], 2.6), 1, r)
    o += shp('M90 74L124 78L132 90L122 112L92 108Z', LEATHER, 'M90 74L97 75L101 109L92 108Z', 'M112 77L124 78L131 90L116 88Z') + strap('M95 86L126 91')
    # far arm up, signal pistol at the sky
    o += limb('M66 90L36 90L25 68', 10, (N[1],)*3)
    o += g(16, 17, ci(0, 0, 15, A[0], o=.22) + f('M0 -15L3 -5L12 -8L7 0L14 8L4 6L0 14L-4 6L-14 8L-8 0L-12 -9L-3 -5Z', A[0]) + ci(0, 0, 5, A[2]) + ci(0, 0, 2.6, '#fff'))
    p = shp('M-2 2L9 1L14 18L3 20Z', LEATHER, 'M-2 2L3 2L7 19L3 20Z') + shp('M-25 -9L-2 -9L-2 2L-25 2Z', A, 'M-25 -3h23v5h-23Z', 'M-25 -9h23v3h-23Z') + shp('M-5 -10L10 -10L10 3L-5 3Z', IRON) + shp('M-30 -11h7v15h-7Z', STEEL, w=2.6)
    o += g(20, 61, p, 1, 84) + hand(23, 65, PINK, .95, 80)
    o += limb('M72 116L58 128L56 134', 12, (IRON[1],)*3) + boot(54, c=IRON)
    # signal coat
    o += shp('M58 76L96 72L104 98L110 128L92 122L84 129L74 122L58 128L56 100Z', N, 'M56 100L58 76L67 75L69 106L88 115L107 114L110 128L92 122L84 129L74 122L58 128Z', 'M88 73L96 72L104 98L104 106L94 92Z')
    o += strap('M62 80L100 106', A, 5) + strap('M58 112L105 108', LEATHER, 5.5) + buckle(76, 111)
    for x in (100,): o += f(f'M{x-2} 106h5v11h-5Z', A[0]) + ln(f'M{x-2} 106h5v11h-5Z', K, 1.8)
    o += limb('M92 118L100 128L98 134', 13, IRON) + boot(98, c=IRON)
    cap = shp('M-22 -9L-26 -25C-14 -40 18 -42 34 -27L29 -5L10 -14Z', N, 'M-22 -9L-26 -25C-22 -30 -16 -33 -8 -35L-10 -12Z', 'M4 -38C16 -38 28 -34 34 -27L31 -16C24 -26 14 -31 0 -32Z')
    cap += shp('M-23 -17L10 -23L31 -14L29 -5L10 -14L-22 -9Z', A, 'M-23 -17L-10 -19L-10 -11L-22 -9Z', w=2.2) + shp('M-22 -10L2 -14L-10 -5L-31 -2Z', IRON, w=2.6) + f('M-6 -33L0 -28L-4 -23L-11 -26Z', A[2])
    o += g(81, 55, head(c, hat=cap, near=1, gape=4), .82, 13)
    # near arm trailing a burning hand flare
    o += limb('M92 86L88 108L66 110', 11, N) + ln('M88 96L97 100', A[0], 5)
    o += g(50, 110, shp('M-14 -3.500h22v7h-22Z', A, 'M-14 0h22v3.500h-22Z', w=2.4) + ci(-19, 0, 10, A[0], o=.25) + f('M-13 -6L-19 -4L-28 -7L-23 0L-29 6L-19 4L-13 6Z', A[2]) + ci(-17, 0, 3, '#fff'), 1, -8)
    return o + hand(60, 109, PINK, .95)

def netter():
    c, R, A = GREY, ('#b9935c', '#7d5f38', '#dfbd86'), ('#a94f2b', '#6d301b', '#d8784a')
    o = tail([(92, 122), (112, 148), (124, 126), (138, 142)], 8, 6)
    # billowing net, corner posts as columns of the mesh
    cols = [[(108, 28), (110, 46), (108, 66), (106, 90), (104, 112)], [(112, 20), (121, 40), (121, 62), (119, 90), (116, 119)],
            [(119, 18), (133, 38), (135, 62), (132, 92), (129, 122)], [(129, 21), (146, 44), (148, 66), (145, 94), (142, 119)], [(137, 28), (154, 52), (157, 70), (155, 92), (153, 110)]]
    P = lambda a: 'M' + 'L'.join(f'{x} {y}' for x, y in a)
    edge = P(cols[0] + [q[-1] for q in cols[1:]] + cols[-1][::-1] + [q[0] for q in cols[-2:0:-1]]) + 'Z'
    mesh = ''.join(P([cols[i][j], cols[i+1][j+1]]) + P([cols[i+1][j], cols[i][j+1]]) for i in range(4) for j in range(4))
    o += f(edge, '#2c3133', .55) + ln(mesh, K, 4.4) + ln(mesh, R[0], 2.2) + ln(edge, K, 6.5) + ln(edge, R[2], 3.4)
    for x, y in [q[-1] for q in cols]: o += ci(x, y+4, 6, IRON[0], 2.6) + ci(x+1.5, y+2, 1.8, IRON[2])
    o += limb('M68 114L52 124L46 134', 12, (LEATHER[1],)*3) + foot(44, 146, PINK, .95)
    o += limb('M62 84L42 90L28 80', 9, (c[1],)*3)
    # grapple on a rope in the front hand
    o += ln('M26 80C14 92 34 98 21 108', K, 5.4) + ln('M26 80C14 92 34 98 21 108', R[0], 3)
    hook = 'M0 0L0 14M0 14C-2 24 -15 22 -14 10M0 14C2 24 15 22 14 10'
    o += g(21, 108, ln(hook, K, 8) + ln(hook, STEEL[0], 4.4) + f('M-19 13L-14 3L-9 13ZM19 13L14 3L9 13Z', STEEL[2]) + ln('M-19 13L-14 3L-9 13ZM19 13L14 3L9 13Z', K, 1.8) + ci(0, 0, 4, A[0], 2.2)) + hand(27, 79, PINK, .95, 15)
    # rust coloured smock with rope coil
    o += shp('M54 74L92 68L102 96L104 122L78 128L56 122L52 98Z', A, 'M52 98L54 74L64 72L67 108L86 116L104 112L104 122L78 128L56 122Z', 'M84 69L92 68L102 96L102 104L92 90Z')
    o += ln('M70 78L74 104M80 92L83 106', A[1], 2)
    coil = 'M92 72C104 88 84 118 66 116C52 112 70 76 92 72Z'
    o += ln(coil, K, 11) + ln(coil, R[0], 7.5) + ln(coil, R[1], 7.5, None, '1.500 4')
    o += strap('M56 118L103 116', LEATHER, 6) + buckle(72, 118)
    for x in (84, 95): o += ln(f'M{x} 117v9c0 7 -8 6 -8 0', K, 5.6) + ln(f'M{x} 117v9c0 7 -8 6 -8 0', STEEL[2], 2.4)
    o += limb('M90 120L98 129L94 136', 13, LEATHER) + foot(94, 146, PINK, 1)
    wrap = shp('M-23 -8C-24 -28 -8 -37 8 -35C26 -33 32 -16 29 0L20 2L9 -12Z', R, 'M-23 -8C-24 -28 -8 -37 0 -35C-10 -28 -12 -20 -10 -10Z', 'M8 -35C26 -33 32 -16 29 0C25 -16 18 -25 4 -30Z')
    wrap += ln('M-20 -18C-8 -28 10 -28 27 -16M-13 -27C-2 -34 12 -34 23 -26', R[1], 2) + shp('M-23 -9L9 -14L28 -2L26 5L8 -7L-23 -3Z', A, w=2.2)
    scarf = shp('M-14 20L10 14L26 4L30 16L18 30L-4 34Z', A, 'M-14 20L-4 24L14 22L30 14L18 30L-4 34Z', w=2.6)
    o += g(62, 52, head(c, hat=wrap, near=2, scar=1, over=scarf), .86)
    o += limb('M88 80L108 68L110 36', 11, c) + strap('M103 52L116 53', LEATHER, 7) + hand(111, 28, PINK, 1, 75)
    return o

def wheelrat():
    c, A = TAN, COPPER
    X, Y = 70, 79
    o = ''
    # far flange and copper windings give the drum its depth
    o += ci(X+21, Y, 65.5, WOOD[1], 3)
    o += ci(X+15, Y, 62, A[1], 3)
    for d, k in ((11, A[0]), (7, A[2])): o += ci(X+d, Y, 62, k, 1.4)
    W = 'M118 126C136 118 128 144 142 140C152 137 148 126 156 124'
    o += ln(W, K, 7.5) + ln(W, A[0], 4.4) + ln(W, A[2], 1.4)
    # near flange
    R1, R2 = 65.5, 46
    o += ci(X, Y, R1, WOOD[0])
    pt = lambda r, a: (round(X+r*math.cos(math.radians(a)), 1), round(Y+r*math.sin(math.radians(a)), 1))
    sect = lambda a, b, r, q: 'M' + 'L'.join(f'{x} {y}' for x, y in [pt(r, a+(b-a)*i/6) for i in range(7)] + [pt(q, b-(b-a)*i/6) for i in range(7)]) + 'Z'
    o += f(sect(75, 215, 65, 45), WOOD[1]) + f(sect(-85, 10, 65, 57), WOOD[2])
    o += ln(''.join('M{} {}L{} {}'.format(*pt(47, a), *pt(64, a)) for a in range(0, 360, 30)), K, 1.8) + ci(X, Y, R1, 'none', 3.4)
    o += ci(X, Y, R2, '#1c1a1a', 3.4)
    o += ln(''.join('M{} {}L{} {}'.format(*pt(35, a), *pt(45, a)) for a in range(0, 360, 30)), WOOD[1], 3)
    for a in (-45, 45, 135, 225): o += shp(sect(a-9, a+9, 67, 45), A, sect(a+(3 if a > 90 else -9), a+(9 if a > 90 else -3), 66, 46), w=2.6) + rivets(pt(61, a), pt(51, a), c=A[2])
    # spiked bolts on the rim, none on the ground side
    sp = ''.join('M{} {}L{} {}L{} {}Z'.format(*pt(65, a-4), *pt(75, a), *pt(65, a+4)) for a in (-155, -115, -80, -20))
    o += f(sp, STEEL[2]) + ln(sp, K, 2.2)
    # the crew: one rat sprinting inside
    o += tail([(100, 84), (120, 84), (104, 60), (112, 48)], 7, 6)
    o += limb('M94 92L106 104L110 108', 8, (c[1],)*3) + foot(114, 114, PINK, .62, -40)
    o += limb('M60 92L44 102L36 100', 7, (c[1],)*3) + foot(36, 107, PINK, .6, 20)
    o += shp('M50 78C64 62 98 62 106 80C110 96 98 104 84 100L58 102Z', c, 'M54 94C70 92 90 98 107 86C107 98 96 104 84 100L58 102Z', 'M70 68C86 62 102 68 106 80C96 73 84 71 72 74Z')
    o += shp('M70 68L88 66L92 98L74 101Z', LEATHER, 'M70 68L75 67L80 100L74 101Z', w=2.4) + ln('M73 82L90 80', A[0], 4) + strap('M92 68C98 78 98 90 94 99', LEATHER, 3.5)
    o += limb('M92 90L86 106L76 114', 10, c) + foot(76, 121, PINK, .72)
    o += limb('M64 94L62 108L50 113', 8, c) + foot(49, 119, PINK, .66, 10)
    cap = shp('M-22 -9C-22 -28 -8 -36 6 -34C24 -33 31 -18 29 -3L10 -12Z', A, 'M-22 -9C-22 -28 -8 -36 -2 -34C-10 -26 -12 -18 -10 -11Z', 'M6 -34C24 -33 31 -18 29 -3C25 -17 18 -26 4 -30Z', w=3.4) + ln('M1 -34L8 -13', A[1], 2.6) + rivets((-14, -14), (0, -17), (15, -14), c=A[2], r=1.8)
    gog = f('M-22 0L-14 -13L6 -15L8 2L-8 8Z', K) + el(-6, -3, 11, 9, A[0], 2.6) + el(-6, -3, 7.5, 6, GLOW) + el(-4, -5, 3.4, 2.4, CORE) + el(-26, -4, 5, 7, A[0], 2.4) + el(-26, -4, 2.8, 4.4, GLOW)
    return o + g(48, 72, head(c, hat=cap, near=1, eye=gog, gape=5), .8, -4)

def sapper():
    c, A, B = DARK, ('#f2cf1f', '#b08e10', '#fff07a'), ('#2b2f31', '#1a1d1f', '#4b5256')
    o = tail([(104, 122), (130, 142), (132, 108), (154, 120)], 9, 6)
    # barbed wire spool on the back
    o += limb('M96 84L118 58', 7, STEEL)
    for r, k in ((29, STEEL[1]), (25, STEEL[0]), (21, STEEL[1])): o += ci(122, 54, r, B[1], 0) + ci(122, 54, r, 'none', 6) + ci(122, 54, r, 'none', 2.6, st=k)
    for a in range(-170, 190, 36):
        x, y = 122+29*math.cos(math.radians(a)), 54+29*math.sin(math.radians(a)); u = math.radians(a+28)
        dx, dy = 6*math.cos(u), 6*math.sin(u); o += ln(f'M{x-dx:.0f} {y-dy:.0f}L{x+dx:.0f} {y+dy:.0f}M{x-dy:.0f} {y+dx:.0f}L{x+dy:.0f} {y-dx:.0f}', STEEL[2], 1.6)
    o += ci(122, 54, 14, A[0], 3) + ci(122, 54, 5, B[0], 2.4) + ln('M122 42v5M122 61v5M110 54h5M129 54h5', A[1], 2.4)
    o += limb('M74 116L62 128L60 134', 14, (B[0],)*3) + boot(60, c=B)
    o += limb('M64 90L48 104L34 104', 11, (A[1],)*3)
    mine = lambda x, y, s, r=0: g(x, y, shp('M-15 -3L-10 -8L10 -8L15 -3L15 4L-15 4Z', A, 'M-15 -3L-6 -3L-6 4L-15 4Z', w=2.8) + f('M-6 -3h6l-3 7h-6ZM6 -3h6l-3 7h-6Z', K) + ln('M-15 -3h30', K, 1.6) + shp('M-5 -8L-4 -13L4 -13L5 -8Z', B, w=2.2) + ci(0, -14, 5, '#ff3b30', o=.35) + ci(0, -14, 2.4, '#ff6a55'), s, r)
    o += mine(21, 99, 1.1, -8) + hand(29, 105, PINK, .95, 25)
    # padded blast suit
    o += shp('M56 78L98 70L112 98L112 124L84 130L60 125L52 100Z', A, 'M52 100L56 78L68 76L70 110L92 118L112 112L112 124L84 130L60 125Z', 'M90 72L98 70L112 98L112 106L98 92Z')
    o += f('M54 90L69 87L69 95L53 99ZM69 87L100 78L104 85L69 95Z', B[0])
    o += ln('M71 80L72 100M72 115L73 126M92 100L95 126', A[1], 2)
    o += strap('M57 120L112 116', B, 7)
    o += limb('M98 122L106 130L104 135', 16, A) + boot(104, c=B) + shp('M96 122L112 120L114 133L99 135Z', B, 'M96 122L101 121L104 134L99 135Z', 'M106 121L112 120L113 126L107 127Z', 2.4)
    o += mine(74, 125, .7, -3) + mine(99, 124, .7, -3)
    hat = shp('M-23 -9C-24 -31 -8 -39 7 -37C26 -36 34 -18 32 2L22 2L10 -11Z', A, 'M-23 -9C-24 -31 -8 -39 0 -37C-10 -29 -13 -20 -11 -11Z', 'M7 -37C26 -36 34 -18 32 2C28 -16 20 -28 5 -32Z', 3, f('M-6 -36L2 -37.500L6 -12L-3 -12Z', B[0]))
    hat += shp('M-29 -17L-26 -31L2 -36L8 -20Z', ('#54707a', '#33474f', '#a9c6cc'), 'M-29 -17L-28 -23L4 -28L8 -20Z', w=2.8) + ln('M-18 -27L-10 -29M-4 -30L-1 -31', '#d6ecef', 1.8)
    collar = shp('M-14 26L12 20L30 6L38 14L32 32L6 42L-14 38Z', B, 'M-14 33L8 34L36 18L32 32L6 42L-14 38Z', 'M12 20L30 6L38 14L18 26Z') + ln('M-10 32L10 29L33 14', A[0], 2.6)
    o += g(70, 54, head(c, hat=hat, near=1, over=collar), .86)
    # detector swept low in front
    o += ln('M96 97L26 136', K, 8.5) + ln('M96 97L26 136', STEEL[0], 4.8)
    o += shp('M84 94L102 88L107 100L90 107Z', B, 'M84 94L89 92L95 105L90 107Z', w=2.6) + ci(97, 97, 3.2, '#ff6a55', 1.5)
    o += el(21, 140, 19, 6.5, B[0], 3) + el(21, 137.500, 17, 5, A[0], 2.4) + el(21, 137, 9, 2.4, B[0]) + ln('M2 129C-1 134 -1 140 2 145M40 127C44 129 45 132 45 135', A[0], 2, .75)
    return o + limb('M98 82L106 101L82 106', 12, A) + ln('M98 95L109 91', K, 8) + ln('M98 95L109 91', B[2], 4) + hand(74, 107, PINK, .95, -20)

if __name__ == '__main__':
    out = {k.__name__: tidy(k()) for k in (flarerat, netter, wheelrat, sapper)}
    p = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mobs2.json')
    with open(p, 'w') as h: json.dump(out, h)
    print({k: len(v) for k, v in out.items()}, os.path.getsize(p))
