"""python3 bake/pack_ammo.py -> art/pack_ammo.*: what flies through the air (content/ammo.gd): rockets, shot, rounds, nails, acid, the bullets of the rats.
Everything points to the right, the anchor is the middle. Same pencils, outline and light as the guns in detail.py. SHEET=1 also writes bake/new/ammo.png, large and on a street colour."""
import json, os, subprocess, sys
H = os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode = True; sys.path.insert(0, H + "/../../concept/art")
src = open(H + "/detail.py").read(); D = {"__file__": H + "/detail.py", "__name__": "detail"}
exec(src[:src.index("# ---------------------------------------------------------------- one picture")], D)      # its pencils and objects, nothing is written
exec(next(q for q in src.split("\n") if q.startswith("def edge(")), D)
b, p, s, e, be, T, K, GUNM, STEEL, draw = (D[k] for k in ("b", "p", "s", "e", "be", "T", "K", "GUNM", "STEEL", "draw"))
S = []
def put(n, w, h, fn, *a, flt=""): g = draw(fn, *a); S.append((n, w, h, w / 2, h / 2, f'<g filter="url(#{flt})">{g}</g>' if flt else g))

# ---------------------------------------------------------------- rockets: a fat head, a band, a tube, four fins, the nozzle
def rocket(body, light, tip, tlight, band, marks=False):
    b("M-9 -3L-17 -8.500H-12L-3 -3.500Z", tip, 1, 1.8, lt=tlight); b("M-9 3L-17 8.500H-12L-3 3.500Z", tip, 1, 1.8, lt=tlight)
    b("M-18 -2.600H-13V2.600H-18Z", "#39464a", 1, 1.7, lt="#7d8f94")
    b("M-14 -3.700H4V3.700H-14Z", body, 1.8, 2, lt=light); s("M-12 -1.600H3", light, 1.1)
    b("M3 -5.600H8C13 -5 16 -2 17.500 0C16 2 13 5 8 5.600H3Z", tip, 2.2, 2.1, lt=tlight); s("M6 -3.200Q10.500 -3 13 -1.200", "#ffffff", 1.3)
    b("M.5 -5H4V5H.5Z", band, 1, 1.6, lt="#fff3c0"); b("M-16 -1H-7V1H-16Z", tip, .5, 1.3, lt=tlight)
    if marks: s("M-5.500 -1.800V2.200M-3.700 -1.800V2.200M-1.900 -1.800V2.200M-6.600 1.500L-.8 -1.400", "#f3e6c4", .9)
def small():
    b("M-4 -2L-9 -5H-6L-1 -2ZM-4 2L-9 5H-6L-1 2Z", "#f2a93a", .6, 1.4, lt="#ffe19a"); b("M-8 -2.300H3V2.300H-8Z", "#9a4632", 1.2, 1.7, lt="#d98a64")
    b("M2 -3.400H4Q8 -2.500 9.500 0Q8 2.500 4 3.400H2Z", "#f2a93a", 1.2, 1.7, lt="#ffe19a")
def flame(k):      # behind the nozzle, its right end touches it
    L = -11 if k else -8
    p(f"M9 -4.200Q1 -5.500 {L} {1 if k else -1}Q1 5.500 9 4.200Z", "#ff6a2a", .85); p(f"M9 -2.900Q3 -3.600 {L+6} {-.6 if k else .6}Q3 3.600 9 2.900Z", "#ffc24a"); p("M9 -1.500Q5 -1.800 1.500 0Q5 1.800 9 1.500Z", "#fffbe0")

# ---------------------------------------------------------------- shot and rounds
def ball(c, l, r): be(0, 0, r, r, c, 1, lw=1.2, lt=l); e(-r*.25, -r*.35, r*.3, f="#ffffff")
def cased(case, cl, tip, tl, n=6.0, w=2.5):      # case with a rim, then the pointed bullet
    b(f"M{-n} {-w}H{n*.1}V{w}H{-n}Z", case, .8, 1.1, lt=cl); b(f"M{n*.1} {-w}H{n*.35}Q{n*.9} {-w*.8} {n+1} 0Q{n*.9} {w*.8} {n*.35} {w}H{n*.1}Z", tip, .8, 1.1, lt=tl); s(f"M{-n+1.6} {-w}V{w}", K, .7)
def nine():      # every ninth: a fat gold round with its number
    b("M-11 -5.500H3Q9 -5 12 0Q9 5 3 5.500H-11Z", "#e8a51e", 2, 2, lt="#fff0a0"); b("M-12.500 -6.300H-9.500V6.300H-12.500Z", "#b5721a", .8, 1.6, lt="#ffd876")
    e(-1.500, 0, 4.300, f="#fffbe0", st=K, w=1.2); e(-1.700, -1, 1.500, st="#8a2a1c", w=1.2); s("M-.2 -1Q0 1.500 -1.900 2.800", "#8a2a1c", 1.2)
def nail():
    b("M-8 -1.700H5L11 0L5 1.700H-8Z", "#e3ecec", .5, 1.1, lt="#ffffff"); b("M-11 -4H-7.700V4H-11Z", "#b4c2c5", .6, 1.1, lt="#ffffff"); s("M-3.500 -1.300V1.300M-1 -1.300V1.300", "#7d8d91", .9)

# ---------------------------------------------------------------- the rats: rusty scrap with a red point, so that everybody sees the danger
def scrap():
    b("M-7.500 -2.200L-4 -3.200L1 -2.600V2.800L-5 3.200L-7.500 1.800Z", "#7a4a35", 1.2, 1.7, lt="#c98a62"); b("M.5 -3.400L8 0L.5 3.400Z", "#ff4a30", 1, 1.7, lt="#ffc0a8"); s("M-4.500 -2.600V2.600", "#d8c8a8", 1.1)
def needle():
    b("M-12 -2H2V2H-12Z", "#4b585c", 1, 1.6, lt="#a9b8ba"); b("M1 -2.800L13 0L1 2.800Z", "#ff4a30", .9, 1.7, lt="#ffc0a8"); b("M-13.500 -3.200H-10.500V3.200H-13.500Z", "#8a3a30", .8, 1.4, lt="#d98a78")

# ---------------------------------------------------------------- drops
def drop(c, l, cross=False):
    b("M7 0C7 4 3.500 5.500 0 5C-4 4.300 -6 2 -9 0C-6 -2 -4 -4.300 0 -5C3.500 -5.500 7 -4 7 0Z", c, 1.4, 1.5, lt=l); e(2.500, -2, 1.500, f="#ffffff", op=.85)
    if cross: s("M1 -2.300V2.300M-1.300 0H3.300", "#ffffff", 1.6)
def hook():      # Slow Sunday: brass, with a daisy where the thread is tied
    b("M-12 -1.600H6V1.600H-12Z", "#c3a45a", 1, 1.6, lt="#fff2c0"); b("M4 -6L15 0L4 6L6.500 0Z", "#e3c477", 1.5, 1.8, lt="#fff8dc"); s("M5 -5L-1 -8M5 5L-1 8", K, 3.6); s("M5 -5L-1 -8M5 5L-1 8", "#e3c477", 1.6)
    for x, y in ((-10, -3.800), (-6.400, -1.900), (-6.400, 1.900), (-10, 3.800), (-13.600, 1.900), (-13.600, -1.900)): e(x, y, 2.300, f="#fffaf0", st=K, w=.9)
    e(-10, 0, 2.300, f="#f2b632", st=K, w=1)

put("am_rocket", 42, 24, rocket, "#66754a", "#b4c48a", "#d2432c", "#ff9a7a", "#ffcf4a", flt="gun")
put("am_rocket_eleven", 42, 24, rocket, "#9a4632", "#d98a64", "#f2a93a", "#ffe19a", "#efe3bd", True, flt="gun")
put("am_rocket_small", 24, 14, small); put("am_flame_0", 24, 14, flame, 0); put("am_flame_1", 24, 14, flame, 1)
put("am_shot", 10, 10, ball, "#d9a24a", "#fff0b8", 3.2); put("am_slug", 12, 12, ball, "#ff7a2e", "#ffe6a0", 4.2)
put("am_round", 18, 10, cased, "#d99a32", "#ffe9a0", "#b5623a", "#f2b08a", 6.4, 2.7); put("am_nine", 18, 10, cased, "#ffcf3a", "#fffbd0", "#f4f0e0", "#ffffff", 6.4, 2.7); put("am_nine_big", 30, 18, nine)
put("am_smg", 14, 8, cased, "#c98a2a", "#ffe08a", "#dfe6e4", "#ffffff", 4.8, 2); put("am_night", 14, 8, cased, "#454880", "#9aa0e0", "#ffb03a", "#fff0b0", 4.8, 2.1)
put("am_nail", 26, 12, nail); put("am_scrap", 20, 12, scrap); put("am_needle", 32, 12, needle)
put("am_acid", 20, 14, drop, "#8fc832", "#e6ff9a"); put("am_cure", 20, 14, drop, "#4fc08a", "#c8ffe0", True); put("am_hook_sunday", 34, 24, hook)

Z = 3; W = 160; x = y = row = 0; man = {}; body = ""
for n, w, h, ax, ay, c in S:
    if x + w + 2 > W: x = 0; y += row + 2; row = 0
    man[n] = [x*Z, y*Z, w*Z, h*Z, ax, ay]; body += f'<svg x="{x}" y="{y}" width="{w}" height="{h}" viewBox="{-ax} {-ay} {w} {h}">{c}</svg>'; x += w + 2; row = max(row, h)
HT = y + row
def page(bg): open(H + "/pack_ammo.html", "w").write(f'<!DOCTYPE html><body style="margin:0;background:{bg};overflow:hidden"><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{HT}" viewBox="0 0 {W} {HT}" style="display:block"><defs>{D["edge"]("fig", .5, .7)}{D["edge"]("gun", .5, .4)}</defs>{body}</svg>')
def shoot(out, name, k, *more): r = subprocess.run(["node", "../../concept/shoot.mjs", "file://" + H + "/pack_ammo.html", out, str(W), str(HT), str(k), *more, "wait:600", "shot:" + name], cwd=H, capture_output=True, text=True); print(r.stderr[:300])
if os.environ.get("SHEET"): page("#4b5557"); shoot("new/", "ammo", 8)
page("transparent"); shoot("../art/", "pack_ammo", Z, "clear:"); json.dump(man, open(H + "/../art/pack_ammo.json", "w")); print(W, HT, len(man)); os.remove(H + "/pack_ammo.html")
