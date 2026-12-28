"""python3 art/mobs.py -> writes art/mobs.json (12 rat enemies, viewBox 0 0 160 160, facing left, feet at y=146)."""
import json, math, os, re
K = '#10171a'
# material triples: base, shadow, light
BROWN, GREY = ('#6f5f55', '#4a3e39', '#93806f'), ('#6c7072', '#474c50', '#92989a')
DARK, TAN = ('#544a48', '#352e2f', '#776a63'), ('#8a725a', '#5d4a3b', '#b09575')
PINK = ('#a8776b', '#77504a', '#cb9a8a')
STEEL, IRON = ('#7b898d', '#535f65', '#afbcbd'), ('#3d494e', '#263035', '#61717a')
LEATHER, CANVAS = ('#72503a', '#4b3326', '#9a7150'), ('#7a7159', '#544d3c', '#9d9376')
OLIVE = ('#5f6b4c', '#3f4834', '#84925f')
BONE, GLOW, CORE = '#efe6cc', '#ff5a2a', '#ffd596'

# ---------- primitives
def f(d, c, o=None): return f'<path d="{d}" fill="{c}"' + (f' opacity="{o}"' if o else '') + '/>'
def ln(d, c=K, w=1.5, o=None, dash=None):
    return (f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="{"butt" if dash else "round"}"'
            + (f' stroke-dasharray="{dash}"' if dash else '') + (f' opacity="{o}"' if o else '') + '/>')
def shp(d, c, sh='', li='', w=3, mid=''):
    """Filled shape with shadow and light overlays, outline drawn last so overlays never spill."""
    if not (sh or li or mid): return f'<path d="{d}" fill="{c[0]}" stroke="{K}" stroke-width="{w}" stroke-linejoin="round"/>'
    return f(d, c[0]) + (f(sh, c[1]) if sh else '') + (f(li, c[2]) if li else '') + mid + ln(d, K, w)
def el(x, y, a, b, c, w=0, o=None, st=K):
    return f'<ellipse cx="{x}" cy="{y}" rx="{a}" ry="{b}" fill="{c}"' + (f' stroke="{st}" stroke-width="{w}"' if w else '') + (f' opacity="{o}"' if o else '') + '/>'
def ci(x, y, r, c, w=0, o=None, st=K):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}"' + (f' stroke="{st}" stroke-width="{w}"' if w else '') + (f' opacity="{o}"' if o else '') + '/>'
def g(x, y, c, s=1, rot=0, fx=1):
    sc = '' if s == 1 and fx == 1 else f' scale({s*fx:g} {s:g})' if fx != 1 else f' scale({s:g})'
    return f'<g transform="translate({x} {y})' + (f' rotate({rot})' if rot else '') + sc + f'">{c}</g>'
def rivets(*pts, c='#c9d2d0', r=1.3): return ''.join(ci(x, y, r, c) for x, y in pts)

# ---------- shared anatomy
def limb(d, w, c):
    k = round(w*.14, 1)
    return ln(d, K, w+5.5) + ln(d, c[1], w) + f'<g transform="translate({k} {-k})">' + ln(d, c[0], round(w*.66, 1)) + '</g>'
def tail(p, w=9, n=8):
    """Tapered, ringed tail along one cubic bezier (4 points)."""
    q = []
    for i in range(n+1):
        t = i/n; u = 1-t
        b = lambda k: u**3*p[0][k]+3*u*u*t*p[1][k]+3*u*t*t*p[2][k]+t**3*p[3][k]
        dd = lambda k: 3*u*u*(p[1][k]-p[0][k])+6*u*t*(p[2][k]-p[1][k])+3*t*t*(p[3][k]-p[2][k])
        x, y, dx, dy = b(0), b(1), dd(0), dd(1); m = math.hypot(dx, dy) or 1; r = w/2*(1-t*.8)
        q.append((x-dy/m*r, y+dx/m*r, x+dy/m*r, y-dx/m*r, x, y))
    P = lambda a: 'L'.join(f'{x:.1f} {y:.1f}' for x, y in a)
    A, B, C = [a[:2] for a in q], [a[2:4] for a in q], [a[4:] for a in q]
    out = 'M'+P(A)+'L'+P(B[::-1])+'Z'
    low = A if A[n//2][1] > B[n//2][1] else B
    return f(out, PINK[0]) + f('M'+P(low)+'L'+P(C[::-1])+'Z', PINK[1]) + ln(''.join(f'M{a[0]:.1f} {a[1]:.1f}L{a[2]:.1f} {a[3]:.1f}' for a in q[1:-1]), PINK[1], 1.1) + ln(out, K, 2.6)
def ear(c, torn=1):
    d = ('M3 -13C-5 -32 6 -47 20 -45C26 -44 30 -41 32 -37L25 -33L35 -29C35 -22 32 -16 27 -12C20 -5 9 -5 3 -13Z' if torn == 1 else
         'M3 -13C-5 -32 6 -47 20 -45L21 -36L27 -42C36 -34 35 -20 27 -12C20 -5 9 -5 3 -13Z')
    return shp(d, c, 'M3 -13C-5 -32 6 -47 14 -45C6 -36 4 -22 12 -8Z') + f('M9 -14C4 -28 10 -39 19 -39L20 -31L26 -30C29 -22 25 -14 20 -12C16 -10 12 -10 9 -14Z', PINK[1]) + f('M15 -13C13 -24 16 -33 20 -35L20 -31L26 -30C29 -22 25 -14 20 -12Z', PINK[0]) + ln('M13 -14L15 -25M18 -13L22 -23', PINK[1], 1.2)
def far_ear(c):
    return shp('M-15 -15C-26 -29 -21 -42 -9 -41C-4 -41 0 -38 2 -34L-3 -31L5 -27L3 -18Z', (c[1],)*3) + f('M-11 -18C-19 -28 -16 -37 -9 -37L-7 -29L-1 -26L-1 -20Z', '#5c3a38')
def eyes(c=GLOW, core=CORE, far=1):
    o = f('M-21 -1L-15 -11L5 -14L4 1L-9 6Z', '#1b1213') + el(-7, -3, 14, 9, c, o=.28) + f('M-17 -3L2 -11C4 -3 -2 3 -9 2.500Z', c) + f('M-11 -3L0 -8C1 -3 -3 0 -7 0Z', core)
    if far: o += f('M-32 -3L-25 -11L-21 -10L-22 -1L-27 1Z', '#1b1213') + f('M-29 -4L-24 -7L-23 -2L-27 -1Z', c)
    return o
SKULL = 'M24 12C30 -2 24 -22 6 -25C-6 -27 -15 -21 -20 -13L-40 -2C-47 2 -47 9 -41 12L-16 13C-8 15 -5 20 -6 24C6 27 18 22 24 12Z'
def head(c, hat='', near=1, far=1, eye=None, over='', gape=0, scar=0):
    """Snarling head, origin at the skull centre, snout tip about x=-46. hat goes under the near ear, over on top."""
    o = far_ear(c) if far else ''
    y = gape
    o += shp(f'M-37 10L-35 {22+y}C-27 {29+y} -8 {29+y} 6 {22+y/2}L-2 8Z', (c[1],)*3) + f(f'M-37 10L-34 {19+y}L-10 {21+y}L-4 12Z', '#3d1012')
    if y > 4: o += f(f'M-30 {20+y}C-26 {12+y} -14 {12+y} -9 {20+y}Z', '#a34a48')
    o += f(f'M-32 {21+y}L-31 {14+y}L-27 {14+y}L-26 {21+y}Z', '#cfc4a2')
    o += f(SKULL, c[0]) + f('M-41 12L-45 7L-24 7C-12 6 -5 11 2 15C10 18 20 17 25 9C20 22 6 27 -6 24C-5 20 -8 15 -16 13Z', c[1])
    o += f('M6 -25C18 -24 27 -12 26 0C20 -12 8 -17 -4 -15L-22 -9L-36 1L-42 0L-20 -13C-15 -21 -6 -27 6 -25Z', c[2])
    o += ln('M9 5L4 13L11 11L8 19L17 14', c[1], 1.6) + ln('M-34 1L-31 5M-29 -1L-26 4', c[1], 1.4)
    if scar: o += ln('M-2 -22L-9 9', PINK[2], 2) + ln('M-7 -17L0 -15M-9 6L-13 4', PINK[2], 1.3)
    o += eye if eye is not None else eyes()
    o += f('M8 -17L-19 -3L-20 -8L3 -21Z', c[1])
    o += ln(SKULL, K, 3)
    o += f'<path d="M-41 11L-39 {21+y/2}L-34 {21+y/2}L-34 11ZM-34 11L-33 {20+y/2}L-28 {20+y/2}L-27 12Z" fill="{BONE}" stroke="{K}" stroke-width="1.3"/>' + f('M-19 12.500L-17 18L-14 13Z', BONE)
    o += el(-43, 3.5, 4.6, 3.8, '#b8685f', 2) + el(-42.5, 2.3, 1.8, 1, '#e8aaa0')
    o += ln('M-33 8L-48 17M-31 9L-42 23M-28 8L-22 20', '#d9d0c2', .9, .8)
    return o + hat + (g(7, 1, ear(c, near), .84) if near else '') + over
def foot(x, y=146, c=PINK, s=1, rot=0):
    return g(x, y, shp('M9 0L-17 0L-20 -4L-9 -9L-3 -17L9 -16Z', c, 'M9 0L-17 0L-20 -4L-6 -5L4 -6L9 -9Z') + ln('M-15 -4L-10 -6M-10 -3L-5 -6', K, 1.2) + f('M-20 -4L-25 0L-17 0ZM-14 -2L-18 1L-11 0Z', BONE), s, rot)
def boot(x, y=146, c=LEATHER, s=1, rot=0):
    return g(x, y, shp('M10 0L-16 0L-17 -6L-6 -11L-5 -21L10 -21Z', c, 'M10 0L-16 0L-17 -6L-6 -9L-5 -21L0 -21L1 -7L10 -5Z') + f('M-17 -3L10 -3L10 1L-16 1Z', '#1d2427') + ln('M-4 -12L4 -13M-4 -16L4 -17', c[2], 1.5), s, rot)
def hand(x, y, c=PINK, s=1, rot=0):
    return g(x, y, shp('M7 -6L-3 -8L-8 -4L-8 5L-2 8L7 6Z', c, 'M-8 0L-8 5L-2 8L7 6L6 3L-3 3Z') + ln('M-8 -1L-2 -1.500M-8 2.500L-2 2.500', K, 1.3), s, rot)
def strap(d, c=LEATHER, w=5): return ln(d, K, w+2.6) + ln(d, c[0], w) + ln(d, c[2], 1, .7, '2 2.500')
def buckle(x, y, rot=0): return g(x, y, f'<rect x="-3.500" y="-3.500" width="7" height="7" rx="1" fill="{STEEL[2]}" stroke="{K}" stroke-width="1.500"/>' + ln('M-1.500 0L2 0', K, 1.5), 1, rot)
def helmet(c, mid=''):
    return shp('M-22 -10C-22 -30 -8 -38 6 -36C24 -35 32 -20 31 -4L26 -1L10 -11L-19 -7L-26 -6Z', c, 'M-22 -10C-22 -30 -8 -38 0 -36C-10 -29 -12 -20 -11 -10L-19 -7L-26 -6Z', 'M6 -36C24 -35 32 -20 31 -4C27 -18 20 -28 4 -31Z', 3, mid) + ln('M-23 -9.500L10 -14.500L28 -4', c[1], 2)
def cross(x, y, s, c='#2f9e5b'): return f(f'M{x-s} {y-3*s}h{2*s}v{2*s}h{2*s}v{2*s}h{-2*s}v{2*s}h{-2*s}v{-2*s}h{-2*s}v{-2*s}h{2*s}Z', c)
def grenade(x, y, s=1, rot=0, c=OLIVE):
    return g(x, y, shp('M-6 -5L-3 -8L3 -8L6 -5L7 4L3 9L-3 9L-7 4Z', c, 'M-7 4L-6 -5L-3 -6L-3 5L4 8L-3 9Z') + ln('M-6 0L6 0M0 -7L0 8', K, 1) + f'<rect x="-3" y="-12" width="6" height="4" fill="{STEEL[0]}" stroke="{K}" stroke-width="1.500"/>' + ln('M3 -11L8 -6', STEEL[2], 1.8), s, rot)
def bolt(d, c, w=2.5): return ln(d, c, w+4, .3) + ln(d, c, w) + ln(d, '#f3fdff', round(w*.45, 1))

# ---------- mobs
def runner():
    c, R = BROWN, ('#c2303a', '#84202b', '#e5606a')
    o = tail([(132, 92), (164, 92), (134, 52), (157, 34)], 10)
    o += limb('M116 98L136 112L142 120', 10, (c[1],)*3) + foot(149, 129, PINK, .8, -48)
    o += limb('M58 100L40 116L20 120', 9, (c[1],)*3) + foot(18, 130, PINK, .75, 12)
    body = 'M42 82C54 66 66 72 78 70C96 54 126 56 138 78C146 96 136 114 118 114L92 110C78 118 58 116 48 108Z'
    o += shp(body, c, 'M48 108C62 106 76 108 92 100C108 106 128 106 141 92C142 104 132 114 118 114L92 110C78 118 58 116 48 108Z', 'M78 70C96 54 126 56 138 78C130 70 116 65 104 68C94 70 84 76 72 76L60 75Z')
    o += ln('M118 84L124 90M126 80L132 87M112 78L117 84M100 88L105 94', c[1], 2)
    # rag tied at the neck, streaming back
    o += shp('M62 72L88 58L84 65L112 50L103 62L120 60L92 76L68 84Z', R, 'M68 84L92 76L120 60L96 70L66 78Z', 'M62 72L88 58L84 65L74 71Z')
    o += strap('M88 66C84 82 86 98 92 111') + strap('M56 92C68 96 78 94 88 90') + buckle(87, 90, 10)
    # saw-blade plates along the spine
    o += shp('M94 66L99 47L108 61L116 45L122 60L133 53L134 74C122 64 106 62 94 66Z', STEEL, 'M94 66L99 47L103 62ZM108 61L116 45L117 61ZM122 60L133 53L130 66Z', w=2.6) + rivets((103, 64), (115, 63), (126, 67))
    o += limb('M120 94C108 104 104 116 112 124L100 138', 12, c) + foot(98, 146, PINK, .95)
    o += limb('M66 98L74 118L56 132', 10, c) + foot(54, 141, PINK, .85, 8) + ln('M69 109L76 107M70 114L77 112', BONE, 2.6)
    o += g(44, 82, head(c, near=2, scar=1, gape=3), .88, -4)
    return o + shp('M54 98C60 92 66 84 66 74L72 80C72 92 64 102 58 104Z', R, w=2.4)

def rifle(c=IRON, wood=LEATHER, mag=None):
    o = shp('M8 -5L30 -4L32 9L24 10L8 3Z', wood, 'M8 1L30 6L32 9L24 10L8 3Z')
    o += f'<rect x="-58" y="-4" width="34" height="5" fill="{STEEL[0]}" stroke="{K}" stroke-width="2.500"/>' + f('M-57 -3h32v1.500h-32Z', STEEL[2])
    o += shp('M-64 -6h9v9h-9Z', IRON) + shp('M-46 -7L-22 -7L-22 4L-46 3Z', wood, 'M-46 0L-22 1L-22 4L-46 3Z') + ln('M-41 -4L-41 1M-36 -4L-36 1M-31 -4L-31 1', K, 1.3)
    o += shp('M-16 4L-6 4L-9 20L-20 18Z', mag or c, 'M-16 4L-12 4L-16 19L-20 18Z')
    o += shp('M-24 -9L10 -9L11 4L4 5L-24 5Z', c, 'M-24 1L11 1L11 4L4 5L-24 5Z', 'M-24 -9L10 -9L10 -6L-24 -6Z') + ln('M-10 -3L0 -3', STEEL[2], 1.6)
    return o + shp('M-14 -14h12v5h-12Z', c, w=2.4)

def trooper():
    c, A = BROWN, ('#93ae3d', '#617729', '#bcd35f')
    o = tail([(92, 116), (128, 132), (122, 88), (152, 100)], 9)
    o += shp('M88 62L116 66L120 102L94 108Z', CANVAS, 'M88 62L96 63L101 107L94 108Z', 'M104 64L116 66L118 80L106 78Z') + shp('M86 52C92 48 114 50 118 56L117 66L88 63Z', A, 'M86 58L117 62L117 66L88 63Z') + strap('M99 51L100 64', LEATHER, 3.5) + ln('M102 86L117 84', K, 1.6)
    o += limb('M68 112L56 126L54 134', 13, (OLIVE[1],)*3) + boot(54)
    o += limb('M62 82L46 92L38 90', 9, (CANVAS[1],)*3)
    o += shp('M56 70L96 66L104 92L102 122L82 126L58 121L54 96Z', CANVAS, 'M54 96L56 70L64 70L66 104L84 114L103 110L102 122L82 126L58 121Z')
    o += shp('M58 78L90 72L95 104L62 108Z', OLIVE, 'M58 78L66 77L70 107L62 108Z', 'M78 74L90 72L92 84L80 85Z') + ln('M62 94L93 90', K, 1.5) + strap('M58 113L102 110', LEATHER, 6) + buckle(76, 112)
    o += shp('M84 106L98 105L99 118L86 119Z', LEATHER, 'M84 106L88 106L90 119L86 119Z', w=2.2)
    o += limb('M90 116L98 128L96 134', 14, OLIVE) + boot(96)
    star = f('M-3 -31L6 -30L7 -20L2 -15L-4 -20Z', A[0]) + ln('M12 -31L17 -21M20 -27L23 -21', OLIVE[1], 1.6)
    o += g(64, 48, head(c, hat=helmet(OLIVE, star), near=1), .86)
    o += ln('M62 72L52 80L54 96', K, 3.4) + ln('M62 72L52 80L54 96', LEATHER[0], 1.6)
    o += g(68, 94, rifle(mag=A), 1, -5) + hand(38, 95, PINK, .9, -8)
    o += limb('M94 78L104 96L84 102', 11, CANVAS) + ln('M97 85L105 80', K, 9) + ln('M97 85L105 80', A[0], 5.5)
    return o + hand(76, 100, PINK, .95, -10)

def shield():
    c, Y = GREY, ('#e2a62b', '#a8761c', '#ffd163')
    o = tail([(104, 118), (134, 138), (132, 98), (154, 116)], 9)
    # spiked baton raised behind
    o += limb('M104 82L128 80L132 62', 11, (IRON[0], IRON[1], IRON[2]))
    o += g(133, 58, shp('M-3.500 12L-5 -18L5 -18L3.500 12Z', LEATHER, 'M-3.500 12L-5 -18L-1 -18L0 12Z') + shp('M-7 -16L-8 -44L-4 -49L5 -49L9 -44L7 -16Z', STEEL, 'M-7 -16L-8 -44L-4 -49L-2 -16Z') + f(f'M-8 -40L-16 -42L-8 -35ZM-8 -28L-16 -29L-8 -23ZM8 -40L16 -43L8 -34ZM8 -28L16 -30L8 -22Z', STEEL[2]) + ln('M-8 -40L-16 -42L-8 -35M-8 -28L-16 -29L-8 -23M8 -40L16 -43L8 -34M8 -28L16 -30L8 -22', K, 1.8), 1, 14) + hand(131, 63, PINK, .95, 80)
    o += limb('M80 112L68 128L68 134', 13, (IRON[1],)*3) + boot(66, c=IRON)
    o += shp('M66 72L108 66L116 92L112 124L72 126Z', IRON, 'M66 72L78 70L82 112L112 112L112 124L72 126Z', 'M98 68L108 66L113 84L102 84Z')
    o += strap('M80 116L114 113', LEATHER, 6) + shp('M94 92L108 90L110 106L96 108Z', LEATHER, 'M94 92L98 92L100 107L96 108Z', w=2.2) + ln('M95 98L109 96', K, 1.4)
    o += limb('M102 116L112 128L108 134', 14, IRON) + boot(108, c=IRON) + shp('M104 118L118 116L120 130L108 132Z', STEEL, 'M104 118L108 118L112 131L108 132Z', w=2.4)
    vis = f('M-3 -36L6 -36L12 -12L2 -10Z', Y[0])
    o += g(80, 41, head(c, hat=helmet(IRON, vis), near=1), .86)
    o += shp('M96 64L114 62L122 78L112 86L98 82Z', STEEL, 'M96 64L101 64L104 83L98 82Z', 'M108 63L114 62L120 74L113 74Z') + rivets((108, 68), (114, 78))
    # the shield
    body, o = o, ''
    S = 'M20 50L62 44L68 52L70 134L62 144L22 146L14 138L12 58Z'
    o += shp('M62 44L70 47L76 54L78 132L70 143L62 144Z', (STEEL[1],)*3)
    o += f(S, STEEL[0]) + f('M12 58L20 50L26 49L28 134L70 128L70 134L62 144L22 146L14 138Z', STEEL[1]) + f('M44 46.500L62 44L68 52L68.500 74L58 60L42 62Z', STEEL[2])
    o += f('M13 104L69 82L69 94L13 118ZM13 124L69 101L69.500 113L16 137Z', Y[0]) + f('M13 104L27 98.500L27 112L13 118ZM13 124L27 118L27 133L16 137Z', Y[1])
    o += ln(S, K, 3.4) + ln('M20 59L61 53L62 133L24 137Z', STEEL[1], 1.6)
    o += shp('M23 64L58 59L58 73L23 78Z', ('#1c2a30',)*3, w=2.6) + f('M44 62L54 60.500L45 73.500L35 75Z', '#5d7f8a') + ln('M29 65L36 71L33 76M36 71L41 69', '#b9d2d6', 1)
    o += rivets((18, 58), (63, 51), (19, 138), (65, 132), (17, 96), (65, 78))
    o += ln('M30 88L42 83M34 92L40 90M48 122L58 130M24 126L30 129', STEEL[2], 1.5)
    for x, y in ((50, 96), (33, 112), (56, 118)): o += ci(x, y, 3.2, K) + ln(f'M{x-6} {y-3}L{x+5} {y+4}M{x+2} {y-6}L{x-3} {y+6}', '#dfe6e4', .9)
    return body + f'<g transform="translate(-3 20.500) scale(1 .86)">{o}</g>'

def bomber():
    c, A = TAN, ('#ea6a28', '#a4401b', '#ff9a4e')
    o = tail([(112, 116), (140, 122), (128, 88), (154, 92)], 9)
    o += limb('M98 112L120 118L134 122', 13, (LEATHER[1],)*3) + foot(142, 131, PINK, .95, -52)
    # keg
    keg = shp('M-25 -34L25 -34C30 -18 30 18 25 34L-25 34C-30 18 -30 -18 -25 -34Z', A, 'M-25 -34L-10 -34C-15 -18 -15 18 -10 34L-25 34C-30 18 -30 -18 -25 -34Z', 'M14 -34L25 -34C30 -18 30 18 25 34L18 34C22 14 21 -16 14 -34Z')
    keg += ln('M0 -33V33M10 -33C13 -16 13 16 10 33', A[1], 1.5)
    for y in (-24, 20): keg += f'<rect x="-29" y="{y-4}" width="58" height="8" fill="{IRON[0]}" stroke="{K}" stroke-width="2.200"/>' + ln(f'M8 {y-2}L27 {y-2}', IRON[2], 1.6) + rivets((-22, y), (-4, y), (22, y))
    # rat skull stencil
    keg += f('M-10 -12L-14 -9L-12 -3L-9 3L-4 6L-4 12L5 12L5 6L10 3L13 -3L15 -9L11 -12L7 -8L-6 -8Z', BONE) + f('M-7 -3L-1 0L-5 4ZM8 -3L2 0L6 4Z', K) + ln('M-1.500 8L-1.500 12M2 8L2 12', K, 1.2)
    keg += el(0, -34, 25, 6, A[1], 3) + el(4, -35, 15, 3, A[0]) + shp('M-5 -44h10v9h-10Z', STEEL, 'M-5 -44h4v9h-4Z', w=2.4)
    o += g(105, 64, keg, 1, 20)
    o += ln('M120 24C124 10 140 26 144 14', K, 5.5) + ln('M120 24C124 10 140 26 144 14', '#cbb58a', 2.8) + ln('M120 24C124 10 140 26 144 14', LEATHER[0], 2.8, None, '1.500 3')
    o += ci(145, 13, 12, '#ffb02e', o=.3) + f('M145 1L148 9L157 8L150 14L155 22L146 18L139 25L141 15L133 11L142 10Z', '#ffc23a') + ci(145.5, 13, 3.6, '#fff6d8')
    o += shp('M54 78L80 74L108 100L104 122L84 124L62 104Z', LEATHER, 'M54 78L60 77L72 100L90 114L105 114L104 122L84 124L62 104Z', 'M74 75L80 74L108 100L106 108L92 98Z')
    o += strap('M78 72C70 82 70 92 78 106', IRON, 6) + strap('M76 114L104 104', IRON, 6) + buckle(72, 88, 10)
    # dynamite on the belt
    for i, x in enumerate((78, 86, 94)): o += g(x, 116-i*3, shp('M-3.500 -8h7v16h-7Z', A, 'M-3.500 -8h3v16h-3Z', w=2) , 1, -20)
    o += limb('M88 116L66 124L62 134', 14, LEATHER) + foot(60, 146, PINK, 1)
    strap2 = ln('M-20 -12L8 -20L27 -4', K, 7) + ln('M-20 -12L8 -20L27 -4', LEATHER[0], 4)
    gog = ''.join(el(x, y, a, 7, IRON[0], 2.4) + el(x, y, a-2.6, 4.4, A[0]) + ln(f'M{x} {y-3}L{x+2} {y-1}', '#fff', 1.4) for x, y, a in ((-20, -18, 5.5), (-6, -21, 7.5)))
    o += g(50, 66, head(c, hat=strap2+gog, near=2, gape=5), .88, -6)
    # near arm thrown forward with a striker
    o += limb('M80 86L68 108L44 118', 10, c) + g(34, 119, shp('M-20 -4h20v8h-20Z', A, 'M-20 1h20v3h-20Z', w=2.4) + f('M-20 -9L-24 -3L-33 -6L-27 1L-33 8L-24 5L-19 10Z', '#ffc23a') + ci(-22, 0, 3.4, '#fff6d8'), 1, -8) + hand(40, 118, PINK, .95)
    return o

def thief():
    c, A = GREY, ('#7d529f', '#50346b', '#a97fc8')
    o = tail([(96, 122), (122, 146), (134, 112), (154, 134)], 8)
    # sack
    o += g(119, 38, rifle(), .6, 116)
    o += shp('M84 62C88 48 82 40 90 34L104 38C132 26 156 48 154 78C152 104 126 114 104 106C86 98 80 80 84 62Z', CANVAS, 'M84 62C88 48 82 40 90 34L96 36C90 56 96 84 120 94C134 98 146 94 152 86C148 106 124 114 104 106C86 98 80 80 84 62Z', 'M116 36C138 34 154 52 154 74C148 58 136 46 112 42Z')
    o += ln('M96 42C104 52 104 62 100 72M110 40C120 50 122 58 120 66M146 66C142 78 134 84 124 86', CANVAS[1], 2)
    o += shp('M118 62L136 58L141 74L124 80Z', A, 'M118 62L123 61L129 78L124 80Z', w=1.8) + ln('M116 65L121 66M120 74L125 74M134 62L139 61M137 71L142 71M128 57L129 62M132 74L133 80', BONE, 1.3)
    o += f('M130 40L133 32L139 35L138 42Z', '#ffcb3d') + ln('M130 40L133 32L139 35L138 42', K, 2)
    o += limb('M70 114L52 122L46 132', 12, (IRON[1],)*3) + foot(44, 146, PINK, .95)
    o += limb('M58 88L40 96L30 88', 9, (A[1],)*3) + hand(28, 86, PINK, .95, 20)
    # stolen cat tag
    o += ln('M26 88L22 104M29 88L27 104', '#d9b45a', 1.6) + shp('M14 104L15 97L20 102L28 102L33 97L34 105L31 116L24 120L17 116Z', ('#ffcb3d', '#c58a1e', '#ffe89a'), 'M14 104L15 97L20 102L20 117L17 116Z', 'M28 102L33 97L34 105L32 110Z', 2.4) + f('M19 108L23 110L20 112ZM29 108L25 110L28 112Z', K)
    o += shp('M54 76L88 70L102 96L106 124L96 118L92 130L82 121L74 130L66 119L58 124Z', A, 'M54 76L62 74L70 104L104 112L106 124L96 118L92 130L82 121L74 130L66 119L58 124Z', 'M80 72L88 70L102 96L103 104L92 92Z')
    o += strap('M58 106L102 100', LEATHER, 5) + shp('M62 104L74 103L75 116L64 117Z', LEATHER, 'M62 104L66 104L68 117L64 117Z', w=2) + ln('M88 103L94 122', K, 5) + ln('M88 103L94 122', STEEL[2], 2.4) + ln('M87 99L88 104', LEATHER[2], 4)
    o += limb('M90 118L98 128L92 136', 13, IRON) + foot(92, 146, PINK, 1)
    hood = shp('M-25 -6C-27 -26 -16 -36 2 -45L12 -38C32 -32 40 -8 34 14L22 30L4 27C14 18 16 4 10 -9L-14 -10Z', A, 'M-25 -6C-27 -26 -16 -36 2 -45L4 -41C-8 -32 -14 -22 -12 -11ZM34 14L22 30L4 27C14 18 16 4 10 -9L18 -6C24 6 24 14 20 22Z', 'M12 -38C32 -32 40 -8 34 14C32 -8 26 -22 8 -31Z') + ln('M20 -20C24 -10 26 0 25 10', A[1], 1.8)
    mask = shp('M-20 4L4 -1L14 8L10 25L-6 27L-24 20Z', IRON, 'M-24 20L-22 14L-4 19L11 16L10 25L-6 27Z', w=2.2) + ln('M-14 9L-4 12M-12 14L2 15', IRON[2], 1.3)
    o += g(60, 54, head(c, hat=mask+hood, near=0, far=0), .88)
    # near arm gripping the neck of the sack
    o += limb('M86 80L98 70L92 54', 10, A) + strap('M84 52L100 47', LEATHER, 5) + hand(92, 50, PINK, 1, 70)
    return o

def spitter():
    c, A = ('#66684f', '#434534', '#8d8f68'), ('#a5dc2c', '#5f9420', '#dcff7a')
    o = tail([(122, 124), (150, 142), (140, 100), (156, 108)], 10)
    tank = shp('M-12 -30C-12 -42 12 -42 12 -30L12 30L-12 30Z', STEEL, 'M-12 -30C-12 -40 -4 -40 -3 -38L-3 30L-12 30Z', 'M6 -38C12 -36 12 -32 12 -30L12 30L8 30Z') + f'<rect x="-13" y="-14" width="26" height="12" fill="{A[0]}" stroke="{K}" stroke-width="2"/>' + f('M-13 -14h9v12h-9Z', A[1]) + f('M-2 -12L4 -4L-8 -4Z', K) + shp('M-5 -46h10v8h-10Z', IRON, w=2.4) + ln('M-9 -47L9 -47', K, 5) + ln('M-9 -47L9 -47', '#d2452c', 2.6)
    o += g(130, 74, tank, .9, 22) + g(108, 58, tank, 1, 14)
    o += limb('M60 104L42 122L34 134', 11, (c[1],)*3) + foot(34, 146, PINK, .95)
    o += shp('M66 72C84 56 118 64 130 92C138 116 124 138 100 138L74 134C56 120 54 86 66 72Z', c, 'M62 100C66 122 92 130 128 118C122 132 112 138 100 138L74 134C62 126 58 112 62 100Z', 'M84 65C106 62 124 76 130 92C120 82 104 76 88 78Z')
    o += strap('M88 66C104 80 110 104 104 136') + strap('M66 122C90 126 114 120 131 104') + buckle(107, 118, 10)
    for x, y, r in ((92, 88, 3.5), (120, 98, 3), (88, 106, 2.6), (118, 124, 2.4)): o += ci(x, y, r, A[1], 1.4) + ci(x+.6, y-.8, r*.5, A[2])
    # glowing throat sac
    o += ci(56, 91, 34, A[0], o=.18)
    T = 'M30 74C22 96 34 118 56 120C80 120 92 98 82 74Z'
    o += f(T, A[0]) + f('M30 74C22 96 34 118 56 120C66 120 74 116 79 110C58 112 40 100 40 74Z', A[1]) + el(62, 90, 14, 13, A[2]) + el(64, 87, 7, 7, '#f8ffdc') + ln('M34 84C40 96 40 104 46 112M80 84C78 98 74 102 70 114M56 118C54 110 58 108 56 104', '#4a7a1a', 1.8) + ci(46, 92, 3, A[2]) + ci(74, 102, 2.4, A[2]) + ci(50, 104, 2, A[2]) + ln(T, K, 3)
    o += g(62, 50, head(c, near=2, gape=13), .92, 8)
    o += shp('M34 80C46 88 66 88 84 76L88 84C70 98 44 98 32 88Z', IRON, 'M32 88L34 80L42 84L44 95Z', w=2.6) + rivets((44, 89), (58, 90.5), (72, 87))
    # hose from tank to collar
    H = 'M112 34C104 44 100 62 84 82'
    o += ln(H, K, 9) + ln(H, IRON[2], 5.5) + ln(H, IRON[1], 5.5, None, '2 2.500')
    # acid drool
    o += ln('M30 72L28 92M38 76L37 84', A[0], 3.2) + f('M20 98L23 90L27 98C28 104 19 104 20 98ZM10 82L13 74L16 82C17 87 9 87 10 82Z', A[0]) + ci(21, 118, 2.6, A[0]) + el(18, 144, 12, 2.8, A[1]) + el(20, 143.3, 7, 1.5, A[2])
    o += limb('M84 106L78 126L66 136', 13, c) + foot(66, 146, PINK, 1.05)
    o += shp('M96 118C108 108 130 114 130 130C130 140 122 146 112 146L96 142Z', c, 'M96 142L96 130C106 138 120 138 130 132C129 141 122 146 112 146Z') + foot(106, 146, PINK, 1.1)
    return o

def brute():
    c, A = DARK, ('#b8402b', '#7a261d', '#e06a48')
    o = tail([(130, 116), (160, 134), (142, 84), (157, 78)], 13)
    o += limb('M78 112L74 134', 20, (IRON[1],)*3) + boot(74, 146, IRON, 1.3)
    # far arm, fist on the ground
    o += g(24, 14, limb('M42 62L22 82L18 106', 19, (c[1],)*3) + shp('M6 104L30 100L34 116L30 128L12 130L4 120Z', PINK, 'M4 120L6 104L12 103L14 120L32 122L30 128L12 130Z') + ln('M5 113L14 112M6 120L14 119', K, 1.8) + strap('M8 98L31 94', IRON, 8) + rivets((15, 97), (25, 95)))
    B = 'M36 58C38 26 66 6 96 8C132 8 152 36 148 74C147 98 142 116 130 124L72 126C52 116 34 92 36 58Z'
    o += shp(B, c, 'M36 58C38 40 48 24 62 16C54 50 66 90 100 104C120 110 138 104 146 90C144 106 140 116 130 124L72 126C52 116 34 92 36 58Z', 'M96 8C132 8 152 36 148 74C142 44 122 24 88 20Z')
    o += ln('M122 28L129 38M132 38L137 48M112 22L117 31M138 60L140 72M128 60L131 70', c[1], 2.6)
    # chest plate and belt
    o += shp('M54 70L104 74L112 112L74 118L56 100Z', STEEL, 'M54 70L64 71L72 104L112 104L112 112L74 118L56 100Z') + f('M57 84L68 85L62 100L56 98ZM76 86L88 87L80 108L70 108Z', A[0]) + ln('M84 78L98 92M88 78L96 86', STEEL[2], 1.6)
    o += strap('M66 118L134 114', LEATHER, 9) + shp('M86 110L102 109L103 123L87 124Z', A, 'M86 110L91 110L92 124L87 124Z', w=2.6) + rivets((112, 116), (122, 115), (74, 118))
    o += limb('M118 118L122 134', 22, IRON) + boot(122, 146, IRON, 1.4) + shp('M108 116L134 112L138 130L112 134Z', STEEL, 'M108 116L116 115L120 133L112 134Z', 'M126 113L134 112L136 121L128 122Z') + rivets((116, 121), (131, 118))
    # head, low between the shoulders, iron jaw
    jaw = shp('M-36 16L-8 13L10 8L14 20L2 33L-24 35L-36 29Z', IRON, 'M-36 24L2 26L14 18L2 33L-24 35L-36 29Z', w=2.8) + f('M-32 17L-29 8L-25 17ZM-20 16L-17 6L-13 15ZM-7 14L-3 6L1 12Z', STEEL[2]) + ln('M-32 17L-29 8L-25 17M-20 16L-17 6L-13 15M-7 14L-3 6L1 12', K, 1.6) + rivets((-27, 25), (-12, 25), (2, 21))
    o += g(54, 50, head(c, near=2, scar=1, over=jaw), .9, -4)
    # shoulder plate with spikes
    o += shp('M92 24L95 2L104 20ZM112 24L122 3L124 25ZM130 34L146 20L139 42Z', STEEL, 'M92 24L95 2L98 21ZM112 24L122 3L118 24ZM130 34L146 20L135 38Z', w=2.8)
    o += shp('M78 38C88 14 134 14 144 48L140 70L122 60L96 60L80 66Z', A, 'M78 38C82 28 90 23 98 21C92 34 92 46 98 60L80 66Z', 'M116 20C132 24 142 34 144 48L142 58C136 42 128 32 112 28Z') + ln('M86 54L98 49L122 49L140 58', A[1], 2.4) + rivets((88, 40), (104, 33), (122, 35), (136, 47)) + ln('M104 40L114 46M108 38L113 41', A[2], 1.6)
    # cannon arm
    o += limb('M118 62L120 86', 20, c)
    can = shp('M-20 -18L10 -20L18 -10L18 12L8 20L-20 18Z', IRON, 'M-20 8L18 6L18 12L8 20L-20 18Z', 'M-20 -18L10 -20L16 -12L-20 -11Z')
    can += shp('M-74 -13L-20 -14L-20 14L-74 13Z', STEEL, 'M-74 4L-20 4L-20 14L-74 13Z', 'M-74 -13L-20 -14L-20 -9L-74 -8Z')
    can += ''.join(f(f'M{x} -13.500L{x+7} -13.500L{x+1} 13.500L{x-6} 13.500Z', A[0]) for x in (-46, -32))
    can += ln('M-74 -13L-20 -14L-20 14L-74 13Z', K, 3)
    can += shp('M-90 -17L-74 -17L-74 17L-90 17Z', IRON, 'M-90 6L-74 6L-74 17L-90 17Z', 'M-90 -17h16v5h-16Z') + el(-90, 0, 7, 17, IRON[2], 3) + el(-90, 0, 4.6, 12, '#1a0d08') + el(-89, 2, 3, 7.5, '#ff8a2a') + el(-88.5, 3, 1.6, 4, '#ffe2a0')
    can += rivets((-14, -14), (2, -15), (-14, 13), (4, 13)) + ci(1, 0, 8, A[0], 2.6) + ci(1, 0, 3, IRON[1], 1.5) + ln('M-68 -4L-56 -2M-64 0L-58 2', STEEL[2], 1.5)
    o += g(104, 92, can, 1, -3)
    return o + strap('M112 74L132 72', IRON, 8)

def medic():
    c, W, A = TAN, ('#cfcabb', '#918d82', '#f3efe2'), '#d6292c'
    o = tail([(94, 122), (124, 140), (126, 98), (152, 110)], 9)
    # drip pole on the back
    o += ln('M106 104L118 14M108 20L130 20', K, 6) + ln('M106 104L118 14M108 20L130 20', STEEL[0], 3)
    o += shp('M121 24L139 24L141 48L135 56L126 56L120 48Z', (A, '#8e1a1f', '#f0605c'), 'M121 24L127 24L128 50L133 56L126 56L120 48Z', 'M134 24L139 24L140 40L136 40Z', 2.6) + f('M122.500 25h15.500v6h-15.500Z', W[0]) + ln('M131 56C132 72 122 72 116 84', K, 4) + ln('M131 56C132 72 122 72 116 84', A, 1.8)
    o += limb('M68 114L56 128L56 134', 12, (OLIVE[1],)*3) + boot(54)
    o += limb('M60 84L44 90L38 78', 9, (W[1],)*3)
    o += shp('M54 72L94 68L104 96L110 130L84 124L56 132L52 98Z', W, 'M52 98L54 72L64 71L64 108L86 114L106 112L110 130L84 124L56 132Z', 'M86 69L94 68L104 96L105 106L94 92Z')
    o += ln('M76 74L80 122', W[1], 2) + f('M58 112L64 106L68 114L64 121L58 118ZM88 84L93 82L94 88L89 90ZM70 120L73 116L75 121Z', '#8e2a28', .85)
    o += limb('M90 120L98 130L96 134', 13, OLIVE) + boot(96)
    hc = cross(1, -23, 3.2)
    o += g(62, 50, head(c, hat=helmet(W, ci(1, -23, 9.5, W[2]) + hc), near=1), .86)
    o += strap('M66 74C82 84 98 94 108 100', LEATHER, 5)
    # satchel
    o += shp('M88 94L124 90L128 120L92 125Z', W, 'M88 94L95 93L99 124L92 125Z', 'M116 91L124 90L126 104L118 104Z') + shp('M86 92L125 88L127 102L108 107L89 105Z', W, 'M89 105L108 103L127 98L127 102L108 107Z') + ci(108, 107, 8.5, W[2], 1.8) + cross(108, 107, 2.3)
    # syringe gun
    sy = shp('M8 -6L22 -4L26 6L10 5Z', LEATHER) + shp('M-4 4L6 4L9 19L-1 20Z', IRON) + shp('M-10 -10L12 -10L12 6L-10 6Z', IRON, 'M-10 0h22v6h-22Z', 'M-10 -10h22v3h-22Z')
    sy += f'<rect x="-46" y="-10" width="36" height="15" rx="2" fill="#24343a" stroke="{K}" stroke-width="2.800"/>' + f('M-44 -8h26v11h-26Z', '#4fd07c') + f('M-44 -1h26v4h-26Z', '#2a8f55') + f('M-44 -7h26v2h-26Z', '#c2ffd2') + ln('M-37 -8v5M-30 -8v5M-23 -8v5', K, 1.3) + ln('M-18 -9V4', STEEL[2], 3)
    sy += shp('M-53 -7L-46 -9L-46 4L-53 2Z', STEEL, w=2.4) + ln('M-53 -2.500L-74 -2.500', K, 4.6) + ln('M-53 -2.500L-74 -2.500', STEEL[2], 2) + f('M-78 1L-76 -4L-74 1C-74 4 -78 4 -78 1Z', '#4fd07c')
    o += g(74, 94, sy, .92, 16) + hand(40, 88, PINK, .9, 16)
    o += limb('M92 80L98 100L82 104', 11, W) + ln('M92 88L103 85', K, 9) + ln('M92 88L103 85', A, 5.5)
    return o + hand(76, 102, PINK, .95, 10)

def sparker():
    c, A = GREY, ('#45b8ff', '#1f6fb0', '#b6ecff')
    o = tail([(98, 120), (124, 140), (132, 104), (150, 122)], 9)
    # tesla coil
    coil = shp('M-18 30L18 30L14 14L-14 14Z', IRON, 'M-18 30L-14 14L-6 14L-6 30Z') + shp('M-8 14L-6 -32L6 -32L8 14Z', ('#c07a3c', '#7d4a24', '#eaa766'), 'M-8 14L-6 -32L-2 -32L-2 14Z')
    coil += ''.join(ln(f'M-9 {y}L9 {y-2}', '#5a3318', 1.8) for y in range(-25, 14, 5)) + ln('M-8 14L-6 -32L6 -32L8 14', K, 2.6)
    coil += el(0, -36, 21, 8, STEEL[0], 3) + ln('M-14 -33C-6 -30 6 -30 14 -33', STEEL[1], 3.4) + ln('M2 -41C10 -41 15 -39 17 -37', STEEL[2], 2) + ci(0, -46, 6, A[0], 2.6) + ci(1.5, -47.5, 2.4, '#f3fdff')
    o += ci(116, 14, 24, A[0], o=.16)
    o += g(110, 62, coil, 1, 6)
    o += shp('M88 72L122 74L122 108L92 110Z', IRON, 'M88 72L96 73L99 110L92 110Z', 'M108 73L122 74L122 84L110 83Z') + ci(110, 92, 7, STEEL[1], 2.2) + ln('M110 92L114 88', A[2], 2) + rivets((117, 104), (102, 104))
    o += bolt('M97 26L88 18L90 10L78 6', A[0], 2.4) + bolt('M136 28L146 32L144 42L155 48', A[0], 2.4) + bolt('M120 8L130 4L134 10L146 6', A[0], 2)
    o += limb('M70 114L56 126L54 134', 12, (IRON[1],)*3) + boot(52, c=IRON)
    J = ('#4a5360', '#2f3641', '#6d7888')
    o += limb('M60 86L48 92L36 88', 10, (J[1],)*3)
    o += shp('M54 72L94 68L102 96L102 122L80 126L58 122L52 98Z', J, 'M52 98L54 72L63 71L66 106L84 114L102 110L102 122L80 126L58 122Z', 'M86 69L94 68L102 96L102 102L92 90Z')
    o += ln('M64 80L92 76M64 88L94 84M66 96L96 92', K, 5) + ln('M64 80L92 76M64 88L94 84M66 96L96 92', A[1], 2.8) + ln('M80 78L92 76M82 86L94 84M84 94L96 92', A[2], 2)
    o += strap('M56 112L102 108', LEATHER, 6) + ci(74, 111, 6, STEEL[0], 2.2) + f('M75 106L71 112L74 112L73 116L78 110L75 110Z', A[2])
    o += limb('M90 116L98 128L94 134', 13, J) + boot(94, c=IRON)
    # welding goggles on the eyes, headphones-like band
    lens = f('M-22 0L-14 -13L6 -15L8 2L-8 8Z', K) + el(-6, -3, 11, 9, IRON[0], 2.4) + el(-6, -3, 7.5, 6, A[0]) + el(-4, -5, 3.4, 2.4, '#f3fdff') + el(-26, -4, 5, 7, IRON[0], 2.2) + el(-26, -4, 2.8, 4.4, A[0])
    band = ln('M5 -4L26 2', K, 7.5) + ln('M5 -4L26 2', LEATHER[0], 4.5)
    mohawk = shp('M-14 -20L-20 -36L-8 -28L-7 -46L4 -31L10 -48L14 -28L6 -20Z', (c[1], '#2f3437', c[0]), 'M-14 -20L-20 -36L-11 -24ZM-8 -28L-7 -46L-1 -26Z', w=2.6)
    o += g(62, 50, mohawk + head(c, hat=band, near=2, far=0, eye='', over=lens), .86)
    # gauntlets with an arc between the palms
    def gaunt(x, y, r): return g(x, y, shp('M12 -8L-2 -9L-4 8L10 9Z', IRON, 'M-4 8L-3 0L11 2L10 9Z') + shp('M-2 -7L-13 -8L-18 -3L-12 -2L-19 2L-12 4L-15 9L-2 7Z', STEEL, 'M-12 4L-15 9L-2 7L-2 3Z', w=2.6) + ln('M4 -8L3 8', A[0], 3), 1, r)
    o += gaunt(30, 86, 8) + limb('M92 80L90 108L62 118', 11, J) + gaunt(52, 120, -6)
    o += ci(20, 104, 16, A[0], o=.22) + bolt('M12 84L20 92L12 100L24 106L18 114L34 120', A[0], 2.6) + bolt('M14 92L6 102L14 110L6 122', A[0], 1.8)
    return o

def tunneler():
    c, A = DARK, ('#f5c33b', '#b5811f', '#ffe791')
    def claw(x, y, s, r, k=STEEL):
        o = shp('M16 -13L-2 -16L-10 -8L-10 10L-2 16L16 13Z', LEATHER, 'M-10 2L16 4L16 13L-2 16L-10 10Z', 'M16 -13L-2 -16L-6 -12L16 -8Z')
        for yy, a in ((-12, -10), (-4, -3), (5, 4), (13, 11)): o += g(-7, yy, shp('M2 -5L-20 -5C-30 -3 -36 2 -40 9C-32 5 -22 5 2 5Z', k, 'M2 1L-20 0C-30 2 -36 5 -40 9C-32 5 -22 5 2 5Z', w=2.4), 1, a)
        return g(x, y, o + strap('M4 -15L4 15', IRON, 6) + rivets((4, -8), (4, 8)), s, r)
    o = tail([(118, 128), (146, 144), (138, 108), (155, 112)], 10)
    # pickaxe across the back
    o += g(116, 50, ln('M0 -34L0 48', K, 8.5) + ln('M0 -34L0 48', LEATHER[2], 5) + shp('M-34 -20C-20 -38 20 -38 36 -18C18 -28 -16 -28 -34 -20Z', STEEL, 'M-34 -20C-20 -38 -8 -36 0 -34L0 -27C-12 -27 -22 -25 -34 -20Z', w=2.8), 1, 32)
    o += limb('M70 118L58 130L56 138', 13, (IRON[1],)*3) + foot(54, 146, PINK, 1)
    o += limb('M68 90L52 92L46 90', 13, (c[1],)*3) 
    o += shp('M58 76C74 58 112 62 124 88C132 108 126 130 112 134L74 134C58 122 50 94 58 76Z', c, 'M56 94C64 114 92 122 126 112C126 124 120 132 112 134L74 134C60 122 54 108 56 94Z', 'M84 65C106 64 120 78 126 94C114 82 100 76 84 76Z')
    o += shp('M66 86L104 82L112 128L76 134Z', LEATHER, 'M66 86L74 85L84 122L111 120L112 128L76 134Z', 'M92 83L104 82L107 98L96 98Z') + strap('M98 62L100 84', LEATHER, 5) + ln('M80 106L104 104L106 118L83 121Z', LEATHER[1], 2.2) + strap('M70 120L118 114', IRON, 6)
    o += g(118, 116, shp('M-7 -10h14v20h-14Z', IRON, w=2.4) + f('M-4 -6h8v11h-8Z', A[0]) + ln('M-5 -12C-4 -18 4 -18 5 -12', K, 2), .9, 8)
    lamp = helmet(A, ln('M14 -34L22 -12', A[1], 2.4) + ln('M-2 -24L4 -18M8 -27L13 -22', A[1], 1.6))
    lamp += shp('M-30 -30L-14 -34L-10 -16L-26 -12Z', IRON, 'M-26 -12L-28 -20L-12 -24L-10 -16Z', w=2.6) + el(-29, -21, 5, 9.5, '#ffe791', 2.6) + el(-29, -21, 2.4, 5.5, '#fffdf0')
    gog = f('M-22 0L-14 -13L6 -15L8 2L-8 8Z', K) + el(-6, -2, 11, 8.5, IRON[2], 2.4) + el(-6, -2, 7.5, 5.6, GLOW) + el(-4, -4, 3.4, 2.2, CORE) + el(-26, -3, 5, 6.5, IRON[2], 2.2) + el(-26, -3, 2.8, 4, GLOW) + ln('M5 -3L25 3', K, 7) + ln('M5 -3L25 3', LEATHER[0], 4)
    o += f('M46 27L4 8L4 50L45 41Z', '#ffe791', .3) + f('M46 30L4 20L4 41L46 38Z', '#fff6cf', .3)
    o += g(72, 53, head(c, hat=gog+lamp, near=1, eye=''), .9)
    o += claw(41, 90, .84, 0, IRON[:1]+IRON[1:])
    o += limb('M106 92L106 116L88 121', 15, c) + claw(78, 124, 1, -4)
    o += limb('M106 126L112 136', 15, IRON) + foot(110, 146, PINK, 1.1)
    return o + f('M10 146L14 138L22 136L26 142L34 139L40 146Z', '#5b4a3c') + f('M22 136L26 142L34 139L30 146L20 146Z', '#7b6450') + ln('M10 146L14 138L22 136L26 142L34 139L40 146Z', K, 2.2) + f('M12 128L17 126L18 131L13 132ZM30 130L33 128L35 132Z', '#7b6450')

def sniper():
    c, W, A = GREY, ('#77806c', '#4d5547', '#a3ab8d'), ('#ff2e3f', '#a3182a', '#ff8a8a')
    o = tail([(118, 134), (150, 150), (128, 112), (144, 104)], 8)
    o += limb('M74 116L54 112L50 134', 13, (OLIVE[1],)*3) + boot(48, s=.95)
    # cloak
    o += shp('M62 68C84 54 116 66 126 98L134 136L124 130L120 143L110 134L102 145L92 134L82 142L76 126L64 130L56 98Z', W, 'M56 98L62 68L70 66C68 96 84 118 128 118L134 136L124 130L120 143L110 134L102 145L92 134L82 142L76 126L64 130Z', 'M90 61C108 64 122 80 126 98C114 84 102 76 88 74Z')
    o += ln('M84 88L96 104M100 84L112 104M92 114L96 130M112 112L117 128M76 100L82 116', W[1], 2.2)
    for x, y in ((102, 78), (114, 92), (88, 98), (104, 112), (120, 108)): o += f(f'M{x} {y}l7 -3l-1 5l6 1l-6 3l1 6l-6 -5l-6 2l2 -5Z', OLIVE[2] if x % 4 else LEATHER[2])
    # kneeling leg
    o += limb('M96 126L74 138L104 141', 12, OLIVE) + g(118, 146, boot(0, 0), .85)
    hood = shp('M-24 -4C-30 -28 -8 -42 10 -40C32 -36 40 -10 34 14L26 32L18 24L10 32L4 24C14 16 14 4 8 -9L-12 -10Z', W, 'M-24 -4C-30 -28 -12 -40 0 -40C-10 -30 -14 -20 -12 -10ZM34 14L26 32L18 24L10 32L4 24C14 16 14 4 8 -9L16 -8C24 6 22 14 20 18Z', 'M10 -40C32 -36 40 -10 34 14C32 -10 24 -24 4 -31Z')
    hood += ''.join(f(f'M{x} {y}l6 -4l0 5l6 1l-6 3l1 5l-6 -4l-5 1l2 -4Z', k) for x, y, k in ((-10, -31, OLIVE[2]), (8, -31, LEATHER[2]), (20, -20, OLIVE[2]), (26, 0, LEATHER[2])))
    mono = f('M-20 0L-14 -12L6 -14L6 3L-9 7Z', K) + el(-6, -3, 10.5, 9, IRON[0], 2.4) + el(-6, -3, 7, 6, A[0]) + el(-5, -4, 3, 2.6, '#ffe0d8') + ln('M4 -4L10 -3', K, 6)
    far = f('M-32 -3L-25 -11L-21 -10L-22 -1L-27 1Z', '#1b1213') + f('M-29 -4L-24 -7L-23 -2L-27 -1Z', GLOW)
    o += g(74, 56, head(c, hat=hood, near=0, far=0, eye=far, over=mono) , .84)
    o += g(80, 40, ear(c, 1), .72, 12)
    # rifle
    body, o = o, ''
    r = shp('M16 -6L46 -4L50 14L38 14L34 6L16 5Z', LEATHER, 'M16 1L34 3L46 10L50 14L38 14L34 6L16 5Z', 'M16 -6L46 -4L47 0L16 -2Z')
    r += f'<rect x="-82" y="-4.500" width="62" height="6" fill="{STEEL[0]}" stroke="{K}" stroke-width="2.600"/>' + f('M-82 -4h61v2h-61Z', STEEL[2]) + shp('M-94 -7.500h15v12h-15Z', IRON, 'M-94 0h15v4.500h-15Z') + ln('M-89 -5v7M-84 -5v7', STEEL[2], 1.5)
    r += shp('M-26 -8L18 -9L18 6L-26 5Z', IRON, 'M-26 0L18 0L18 6L-26 5Z', 'M-26 -8L18 -9L18 -6L-26 -5Z') + shp('M-8 5h11v10h-11Z', IRON, w=2.4)
    r += ''.join(ln(f'M{x} -5L{x+4} 4', W[0], 4) for x in (-52, -44))
    r += shp('M-22 -20h28v9h-28Z', IRON, 'M-22 -15h28v4h-28Z', w=2.6) + shp('M-29 -23h9v15h-9Z', IRON, w=2.6) + el(-29, -15.5, 3, 7, A[0], 2) + shp('M4 -22h7v13h-7Z', IRON, w=2.4) + ln('M-14 -11v3M0 -11v3', K, 4)
    r += ln('M-56 3L-66 26M-56 3L-48 27', K, 5.5) + ln('M-56 3L-66 26M-56 3L-48 27', STEEL[0], 2.6)
    r += shp('M-44 5h12v7h-12Z', A, w=2.2)
    gun = g(103, 99, ln('M-46 8.500L-104 8.500', A[0], 5, .25) + ln('M-46 8.500L-104 8.500', A[0], 1.6) + r, 1, 3)
    o += hand(52, 94, PINK, .9, 5)
    o += limb('M100 84L108 104L88 104', 11, W) + hand(84, 97, PINK, .95, 5)
    return g(33, 23.4, body, .84) + gun + g(33, 23.4, o, .84)

def glider():
    c, A = BROWN, ('#2f9c94', '#1e625f', '#62cdc0')
    F2 = ('#c98d4a', '#8c5c2d', '#e6b377')
    o = ''
    # far wing
    o += shp('M74 60L44 22L5 14L3 78L13 69L20 88L32 76L42 92L54 78L72 90Z', (A[1], '#174b49', A[0]), 'M74 60L44 22L36 20L60 70L72 90L54 78L42 92L32 76Z') + ln('M74 62L6 14M74 66L20 87M72 72L42 91', K, 3) + shp('M20 30L34 32L32 46L22 44Z', (F2[1],)*3, w=1.6) + ln('M18 33L23 34M31 36L36 36M22 47L23 42', BONE, 1.2)
    o += tail([(92, 118), (112, 148), (124, 112), (142, 136)], 8)
    # near wing
    o += shp('M90 62L112 20L154 8L157 86L147 76L142 100L129 84L119 106L107 88L92 100Z', A, 'M90 62L112 20L118 18C104 44 100 70 119 106L107 88L92 100Z', 'M124 16L154 8L156 40C150 24 140 18 124 16Z')
    o += ln('M90 66L154 8M92 70L142 99M92 74L119 105', K, 5) + ln('M90 66L154 8M92 70L142 99M92 74L119 105', LEATHER[2], 2.2)
    o += shp('M124 26L142 22L144 40L128 44Z', F2, 'M124 26L130 25L134 42L128 44Z', w=1.8) + ln('M122 30L127 30M124 38L129 38M130 22L131 27M138 21L139 26M141 30L146 29M136 40L137 45', BONE, 1.4)
    o += shp('M142 52L153 48L154 60L148 56L144 66Z', F2, w=1.6) + ln('M112 44L118 50M116 40L122 46M146 14L150 20', BONE, 1.4)
    # legs hanging
    o += limb('M74 112L62 124L66 132', 11, (IRON[1],)*3) + foot(66, 143, PINK, .9, 14)
    o += limb('M88 112L96 126L90 134', 12, IRON) + foot(90, 146, PINK, .95, 8)
    # rotor pack
    o += ln('M88 74L88 20', K, 8) + ln('M88 74L88 20', STEEL[0], 4.5)
    o += el(88, 15, 46, 6, '#cfe0df', o=.35) + shp('M88 12L46 8L44 14L88 18L132 21L134 15Z', STEEL, 'M88 15L44 14L88 18L132 21L134 19Z', w=2.2) + ci(88, 15, 5.5, F2[0], 2.4)
    o += shp('M58 76L98 72L104 98L100 118L66 120L58 100Z', LEATHER, 'M58 100L58 76L66 75L70 104L102 108L100 118L66 120Z', 'M88 73L98 72L103 92L92 88Z')
    o += strap('M64 76L100 104', IRON, 5) + strap('M94 73L64 106', IRON, 5) + ci(80, 89.5, 6, STEEL[0], 2.4) + ci(80, 89.5, 2.4, A[0])
    o += strap('M62 113L102 110', IRON, 5) + grenade(94, 116, .85, 8)
    band = ln('M4 -4L26 2', K, 7.5) + ln('M4 -4L26 2', LEATHER[0], 4.5)
    cap = shp('M-22 -8C-22 -28 -8 -34 6 -32C22 -31 30 -18 29 -4L24 6L16 4L8 -12Z', LEATHER, 'M-22 -8C-22 -28 -8 -34 -2 -32C-10 -24 -12 -18 -10 -10Z', 'M6 -32C22 -31 30 -18 29 -4C25 -16 18 -24 4 -27Z') + ln('M2 -31L10 -12', LEATHER[1], 2)
    gog = ''.join(el(x, y, a, b, F2[0], 2.4) + el(x, y, a-3, b-2.6, A[2]) + ln(f'M{x} {y-3}L{x+3} {y-1}', '#fff', 1.6) for x, y, a, b in ((-19, -17, 6, 7), (-5, -20, 8.5, 7.5)))
    o += g(68, 60, head(c, hat=cap+gog, near=2), .82)
    # near arm up to the strut, far arm dropping a grenade
    o += limb('M96 80L112 82L116 62', 9, LEATHER) + hand(117, 58, PINK, .85, 80)
    o += limb('M64 84L46 98L34 104', 9, LEATHER) + grenade(26, 116, 1.25, -14) + hand(31, 105, PINK, .9, -20)
    return o

MOBS = dict(runner=runner, trooper=trooper, shield=shield, bomber=bomber, thief=thief, spitter=spitter,
            brute=brute, medic=medic, sparker=sparker, tunneler=tunneler, sniper=sniper, glider=glider)
WRAP = '<g fill="none" stroke-width="3" stroke-linejoin="round" stroke-linecap="round">'
def squeeze(d):
    """Shortest of absolute and relative form for every path command."""
    F = lambda v: re.sub(r'^(-?)0\.', r'\1.', f'{v:.1f}'.rstrip('0').rstrip('.')).replace('-0', '0') if abs(v) < .05 else re.sub(r'^(-?)0\.', r'\1.', f'{v:.1f}'.rstrip('0').rstrip('.'))
    J = lambda c, v: c + ' '.join(map(F, v)).replace(' -', '-')
    x = y = sx = sy = 0; o = ''
    for c, a in re.findall(r'([A-Za-z])([^A-Za-z]*)', d):
        n = [round(float(v), 1) for v in re.findall(r'-?\d*\.?\d+', a)]
        if c == 'Z': o += 'Z'; x, y = sx, sy; continue
        if c in 'hHvV':
            for v in n:
                if c in 'hH': t = v if c == 'H' else x+v; o += J('h', [t-x]); x = t
                else: t = v if c == 'V' else y+v; o += J('v', [t-y]); y = t
            continue
        k = {'M': 2, 'L': 2, 'C': 6}[c.upper()]
        for i in range(0, len(n), k):
            p = n[i:i+k]; b = [x, y]*(k//2)
            if c.islower(): p = [round(u+v, 1) for u, v in zip(p, b)]
            e = c.upper() if not (c in 'mM' and i) else 'L'
            q = [u-v for u, v in zip(p, b)]
            if e == 'L' and F(q[1]) == '0': o += J('h', q[:1])
            elif e == 'L' and F(q[0]) == '0': o += J('v', q[1:])
            else: o += min(J(e, p), J(e.lower(), q), key=len)
            x, y = p[-2:]
            if e == 'M': sx, sy = x, y
    return o
def tidy(s):
    """Round, drop attributes that the wrapper group already sets, and squeeze path data."""
    s = s.replace(' stroke-linejoin="round"', '').replace(' stroke-linecap="round"', '').replace(' fill="none"', '').replace(' stroke-width="3"', '')
    s = re.sub(r'\d*\.\d+', lambda m: f'{float(m[0]):.{2 if float(m[0]) < 1 else 1}f}'.rstrip('0').rstrip('.'), s)
    s = re.sub(r' d="([^"]*)"', lambda m: ' d="' + squeeze(m[1]) + '"', s)
    # neighbouring plain paths with the same paint become one path
    old = None
    while old != s:
        old = s; s = re.sub(r'<path d="([^"]*)"([^>]*)/><path d="([^"]*)"\2/>', lambda m: f'<path d="{m[1]}{m[3]}"{m[2]}/>' if 'fill' not in m[2] and 'opacity' not in m[2] else m[0].replace('/><', '/>\0<'), s)
    s = s.replace('\0', '')
    return (WRAP + s + '</g>').replace('"', "'")
if __name__ == '__main__':
    out = {k: tidy(v()) for k, v in MOBS.items()}
    p = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mobs.json')
    with open(p, 'w') as h: json.dump(out, h)
    print({k: len(v) for k, v in out.items()}, os.path.getsize(p))
