#!/usr/bin/env python3
"""Draws the loading screen from the concept art: writes shell.html (web) and bake/still.html (launch picture)."""
import json, os, random, re
D = os.path.dirname(os.path.abspath(__file__)); A = D + "/../../concept/art/"
heroes, mobs = json.load(open(A + "heroes.json")), json.load(open(A + "mobs.json"))
random.seed(9)

def shadow(svg, body, line):  # a rat in the dark: only the eyes keep their colour
    def col(m):
        c = m.group(0).lower()
        return c if c in ("#ff5a2a", "#ffd9a0", "#ffb070") else (line if c == "#10171a" else body)
    return re.sub(r"#[0-9a-fA-F]{6}\b|#[0-9a-fA-F]{3}\b", col, svg)

def skyline(y, lo, hi, col, lit, step):
    o, x = "", -40
    while x < 900:
        w, h = random.randint(*step), random.randint(lo, hi)
        o += f'<path d="M{x} {y}V{y-h}h{w}V{y}Z" fill="{col}"/>'
        if random.random() < .4: o += f'<path d="M{x+w*.3:.0f} {y-h}v-{random.randint(8,26)}" stroke="{col}" stroke-width="2.5"/>'
        for wy in range(y - h + 10, y - 16, 15):
            for wx in range(x + 8, x + w - 10, 13):
                if random.random() < lit: o += f'<path d="M{wx} {wy}h5v7h-5z" fill="#f0b13c" opacity="{random.choice([.3,.5,.75])}"/>'
        x += w + random.randint(0, 5)
    return o

# kind, x, y of the feet, size, body colour, shows up at (share of the download)
PACK = [("brute", 742, 306, 1.5, "#0b1519", .84), ("sniper", 640, 288, .72, "#10202a", .1), ("runner", 560, 284, .5, "#122430", .02), ("shield", 704, 292, .8, "#0f1e26", .3),
        ("runner", 800, 296, .7, "#0f1e26", .2), ("trooper", 596, 302, .95, "#0c181d", .42), ("runner", 498, 306, .85, "#0c181d", .56), ("trooper", 806, 326, 1.2, "#081014", .66), ("runner", 640, 334, 1.2, "#081014", .76)]
rats = ""
for i, (k, x, y, s, c, at) in enumerate(PACK):
    rats += f'<g transform="translate({x} {y}) scale({s})"><g class="rat" data-at="{at}"><g class="bob" style="animation-delay:-{i*.37:.2f}s"><g transform="translate(-75 -151)">{shadow(mobs[k], c, "#152b33" if x < 700 or s < .9 else "#10222a")}</g></g></g></g>'
shells = "".join(f'<i class="sh"><b></b></i>' for _ in range(8))

SCENE = f'''<svg id="scene" viewBox="0 0 844 390" preserveAspectRatio="xMidYMax slice" aria-hidden="true"><defs>
<linearGradient id="sky" x2="0" y2="1"><stop stop-color="#070c10"/><stop offset=".62" stop-color="#14303a"/><stop offset="1" stop-color="#1d4a50"/></linearGradient>
<radialGradient id="rift"><stop stop-color="#7ff5e6" stop-opacity=".62"/><stop offset=".4" stop-color="#3fb8b0" stop-opacity=".25"/><stop offset="1" stop-color="#3fb8b0" stop-opacity="0"/></radialGradient>
<linearGradient id="road" x2="0" y2="1"><stop stop-color="#1a3238"/><stop offset=".35" stop-color="#0e1a1f"/><stop offset="1" stop-color="#070b0e"/></linearGradient>
<linearGradient id="beam"><stop stop-color="#fff0c0" stop-opacity=".6"/><stop offset=".45" stop-color="#ffe09a" stop-opacity=".16"/><stop offset="1" stop-color="#ffe09a" stop-opacity="0"/></linearGradient>
<radialGradient id="boom"><stop stop-color="#fffbe6"/><stop offset=".25" stop-color="#ffd36a"/><stop offset=".6" stop-color="#ff7a2a" stop-opacity=".6"/><stop offset="1" stop-color="#ff7a2a" stop-opacity="0"/></radialGradient></defs>
<rect x="-400" y="-900" width="1644" height="1200" fill="url(#sky)"/><rect x="-400" y="-900" width="1644" height="902" fill="#070c10"/>
<ellipse class="glow" cx="610" cy="250" rx="330" ry="190" fill="url(#rift)"/>
{skyline(272, 70, 150, "#122a32", .05, (46, 88))}{skyline(276, 24, 92, "#0b1a20", .13, (52, 104))}
<path d="M-400 274H1244V900H-400Z" fill="url(#road)"/>
<g stroke="#2b5359" stroke-width="2" opacity=".55"><path d="M420 292h70M520 292h70M330 318h96M470 318h110M200 356h140M400 356h150"/></g>
<g fill="#7ff5e6" opacity=".1"><ellipse cx="610" cy="300" rx="150" ry="5"/><ellipse cx="420" cy="342" rx="120" ry="6"/><ellipse cx="690" cy="362" rx="110" ry="6"/></g>
{rats}
<g class="torch"><path d="M352 234L860 128V336Z" fill="url(#beam)"/></g>
<ellipse cx="222" cy="336" rx="112" ry="11" fill="#04080a" opacity=".75"/>
<g transform="translate(118 78) scale(1.72)"><g class="rook">{heroes["rook"]}</g></g>
<circle class="boom" cx="372" cy="232" r="120" fill="url(#boom)"/></svg>'''

CSS = '''@font-face{font-family:NS1;src:url(load-title.ttf);font-display:block}@font-face{font-family:NS2;src:url(load-text.ttf);font-display:block}
html,body,#canvas{margin:0;padding:0;border:0}body{background:#070c10;color:#efe6d2;overflow:hidden;touch-action:none}#canvas{display:block}#canvas:focus{outline:none}
#load{position:fixed;inset:0;overflow:hidden;background:#070c10;font:600 clamp(13px,3.8vh,22px)/1.3 NS2,sans-serif;transition:opacity .5s .16s;user-select:none;-webkit-user-select:none;--u:min(1vh,.56vw)}
#scene{position:absolute;inset:0;width:100%;height:100%}
.rat{opacity:0;transform:translateX(60px);transition:opacity 1.1s,transform 1.4s cubic-bezier(.2,.8,.3,1)}.rat.on{opacity:1;transform:none}
.bob{animation:bob 1.9s ease-in-out infinite}.rook{animation:breathe 3.2s ease-in-out infinite;transform-origin:75px 150px}.glow{animation:glow 5s ease-in-out infinite}.torch{animation:sweep 6s ease-in-out infinite;transform-origin:352px 234px;mix-blend-mode:screen}
.boom{opacity:0;transform-origin:372px 232px;transform:scale(.2)}
@keyframes bob{50%{transform:translateY(-2.5px)}}@keyframes breathe{50%{transform:scaleY(1.012)}}@keyframes glow{50%{opacity:.6}}@keyframes sweep{0%,100%{transform:rotate(-3deg)}50%{transform:rotate(4deg)}}
#rain{position:absolute;inset:-60% -20%;opacity:.3;transform:rotate(9deg);pointer-events:none}#rain i{position:absolute;inset:-420px 0 0;background:repeat 0 0/300px 420px;animation:rain .62s linear infinite;will-change:transform}#rain i+i{background-size:210px 294px;inset:-294px 0 0;opacity:.6;animation:rain2 .7s linear infinite}
@keyframes rain{to{transform:translateY(420px)}}@keyframes rain2{to{transform:translateY(294px)}}
#load h1{position:absolute;right:max(5vw,env(safe-area-inset-right));top:calc(var(--u)*6);margin:0;font:400 calc(var(--u)*17)/.95 NS1,sans-serif;text-align:right;text-shadow:0 calc(var(--u)*1) 0 #070c10,0 0 calc(var(--u)*8) #070c10}
#bar{position:absolute;left:0;right:0;bottom:0;padding:calc(var(--u)*9) max(5vw,env(safe-area-inset-right)) calc(var(--u)*4.5 + env(safe-area-inset-bottom)) max(5vw,env(safe-area-inset-left));display:flex;align-items:flex-end;gap:calc(var(--u)*4);background:linear-gradient(#070c1000,#070c10e6 55%)}
#mag{display:flex;gap:calc(var(--u)*1.3);flex:none}.sh{position:relative;width:calc(var(--u)*4.4);height:calc(var(--u)*11);border-radius:calc(var(--u)*.9) calc(var(--u)*.9) calc(var(--u)*.4) calc(var(--u)*.4);background:#16262b;box-shadow:inset 0 0 0 1.5px #3b5157}
.sh b{position:absolute;inset:0;border-radius:inherit;background:linear-gradient(90deg,#0000 0 14%,#fff5 14% 30%,#0000 30% 74%,#0005 74%),linear-gradient(#8d2a1e 0 6%,#d8432f 6% 66%,#8a5a1c 66% 69%,#f0b13c 69% 92%,#a8731f 92%);clip-path:inset(100% 0 0 0);transition:clip-path .25s linear}
.sh.full{animation:snap .28s ease-out}@keyframes snap{40%{transform:translateY(-14%)}}
#pct{flex:none;font:400 calc(var(--u)*9.5)/1 NS1,sans-serif;font-variant-numeric:tabular-nums;min-width:4.1ch;color:#f0b13c}
#say{min-width:0;flex:1;text-align:right;text-wrap:balance}#what{color:#7ff5e6}#tip{color:#c9d1ca;transition:opacity .35s}
#load.bad #mag,#load.bad #pct{display:none}#load.bad #say{text-align:left}#load.bad #what{color:#ff8a6a}
#load.go{opacity:0;pointer-events:none}#load.go .boom{animation:boom .4s ease-out}#load.go .rat{opacity:0;transform:translateX(70px);transition-duration:.35s}@keyframes boom{0%{opacity:1;transform:scale(.3)}35%{opacity:1;transform:scale(1.5)}100%{opacity:0;transform:scale(1.9)}}
.still #bar,.still #rain{display:none}.still *{animation:none!important;transition:none!important}.still .rat{opacity:1;transform:none}
@media (orientation:portrait){#load{--u:.95vw}#load h1{right:0;left:0;top:9vh;text-align:center}#scene{height:78vh;top:0;width:169vh;left:calc(50vw - 47vh)}#bar{flex-wrap:wrap;justify-content:center;padding-bottom:9vh;background:linear-gradient(#070c1000,#070c10 30%)}#say{flex:1 0 100%;text-align:center}}
@media (prefers-reduced-motion:reduce){#load *{animation:none!important}#rain{display:none}}'''

JS = '''(function(){
const load=document.getElementById('load'),$=i=>document.getElementById(i),sh=[...document.querySelectorAll('.sh')],rats=[...document.querySelectorAll('.rat')];
const drops=(n,w,h)=>{const c=document.createElement('canvas');c.width=w;c.height=h;const x=c.getContext('2d');x.strokeStyle='#a9dbe0';for(let i=0;i<n;i++){const a=Math.random()*w,l=16+Math.random()*30,b=Math.random()*(h-l);x.globalAlpha=.25+Math.random()*.6;x.beginPath();x.moveTo(a,b);x.lineTo(a,b+l);x.stroke()}return 'url('+c.toDataURL()+')'};
const r=document.querySelectorAll('#rain i');r[0].style.backgroundImage=drops(26,300,420);r[1].style.backgroundImage=drops(20,210,294);
const tips=['Nothing can hurt you while you dash.','Drag from the trap button to throw a trap.','Two or four pieces of one armour set work together.','Rook gets more scrap from rats killed at close range.','Hold the gun button to fire. Drag it to aim yourself.','In the Long Watch a boss comes every five waves.','Elite rats, bosses and missions drop armour.'];
let t=Math.floor(Math.random()*tips.length),shown=0;const tip=()=>{$('tip').textContent=innerHeight>innerWidth?'Turn your phone sideways to play.':tips[t%tips.length]};tip();addEventListener('resize',tip);
const turn=setInterval(()=>{$('tip').style.opacity=0;setTimeout(()=>{t++;tip();$('tip').style.opacity=1},350)},5200);
function show(p,cur,all){p=shown=Math.max(shown,Math.min(1,p));sh.forEach((s,i)=>{const f=Math.max(0,Math.min(1,p*8-i));s.firstChild.style.clipPath='inset('+(100-f*100)+'% 0 0 0)';s.classList.toggle('full',f>=1)});
 rats.forEach(q=>q.classList.toggle('on',p>=+q.dataset.at));$('pct').textContent=Math.floor(p*100)+'%';$('load').setAttribute('aria-valuenow',Math.floor(p*100));
 $('what').textContent=p>=1?'Waking the squad':all?'Loading, '+Math.round(cur/1e6)+' of '+Math.round(all/1e6)+' MB':'Loading'}
window.NS={show,done(){clearInterval(turn);show(1);load.classList.add('go');setTimeout(()=>load.remove(),800)},bad(m){clearInterval(turn);load.classList.add('bad');$('what').textContent='The game could not start. Check your connection, then reload the page.';$('tip').style.opacity=1;$('tip').textContent=m}};
show(0)})();'''

BOOT = '''// width of the camera cut-out as a share of the page, read by hud.gd
const edge=document.createElement('div');edge.style.cssText='position:fixed;visibility:hidden;pointer-events:none;padding:0 env(safe-area-inset-right) 0 env(safe-area-inset-left)';document.body.append(edge);
window.nsInset=()=>{const s=getComputedStyle(edge);return Math.max(parseFloat(s.paddingLeft)||0,parseFloat(s.paddingRight)||0)/innerWidth+','+(orientation===90?-1:orientation===-90?1:0)};
// Safari on the iPhone keeps its bars, only a Home Screen app gets the whole screen
function fullTip(){if(!/iPhone/.test(navigator.userAgent)||navigator.standalone||self!==top)return;
const b=document.createElement('button');b.textContent='For full screen: tap Share, then Add to Home Screen';
b.style.cssText='position:fixed;left:50%;bottom:calc(10px + env(safe-area-inset-bottom));transform:translateX(-50%);width:max-content;max-width:90vw;padding:12px 18px;border:2px solid #f0b13c;border-radius:6px;background:#0b1519;color:#efe6d2;font:600 16px/1.2 NS2,sans-serif;z-index:9';
b.onclick=()=>b.remove();document.body.append(b);setTimeout(()=>b.remove(),10000)}
const GODOT_CONFIG = $GODOT_CONFIG;
const GODOT_THREADS_ENABLED = $GODOT_THREADS_ENABLED;
(function(){
const lost=e=>fail(e.reason);
const fail=e=>{removeEventListener('unhandledrejection',lost);console.error(e);NS.bad(e instanceof Error?e.message:String(e||'Unknown error'))};
addEventListener('unhandledrejection',lost); // the engine drops failed downloads
if(typeof Engine==='undefined')return fail('A file is missing.');
const engine=new Engine(GODOT_CONFIG),missing=Engine.getMissingFeatures({threads:GODOT_THREADS_ENABLED});
if(missing.length)return fail('This browser lacks: '+missing.join(', '));
engine.startGame({onProgress:(c,t)=>{if(c>0&&t>0)NS.show(c/t,c,t)}}).then(()=>{removeEventListener('unhandledrejection',lost);NS.done();setTimeout(fullTip,900)},fail);
})();'''
META = '<meta name="claude:search" content="' + re.search(r'claude:search" content="([^"]+)"', open(D + "/../build.sh").read()).group(1) + '">' if "claude:search\" content" in open(D + "/../build.sh").read() else ""

def page(still):
    body = f'<div id="load" class="{"still" if still else ""}" role="progressbar" aria-label="Loading Ninth Squad" aria-valuemin="0" aria-valuemax="100">{SCENE}<div id="rain"><i></i><i></i></div><h1>Ninth Squad</h1><div id="bar"><div id="mag">{shells}</div><div id="pct">0%</div><div id="say"><div id="what">Loading</div><div id="tip"></div></div></div></div>'
    css = CSS.replace("load-title.ttf", "../fonts/SairaStencilOne-Regular.ttf").replace("load-text.ttf", "../fonts/SairaCondensed-SemiBold.ttf") if still else CSS
    tail = "" if still else f'<script>{JS}</script><script src="$GODOT_URL"></script><script>{BOOT}</script>'
    head = "" if still else f'<link rel="preload" href="load-title.ttf" as="font" type="font/ttf" crossorigin><link rel="preload" href="load-text.ttf" as="font" type="font/ttf" crossorigin>$GODOT_HEAD_INCLUDE'
    return f'<!DOCTYPE html>\n<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, user-scalable=no, initial-scale=1.0, viewport-fit=cover"><title>Ninth Squad</title>\n{META}\n<style>{css}</style>\n{head}</head>\n<body><canvas id="canvas" tabindex="0"></canvas><noscript>The game needs JavaScript.</noscript>\n{body}\n{tail}</body></html>\n'
open(D + "/../shell.html", "w").write(page(False)); open(D + "/still.html", "w").write(page(True))
print("shell.html", os.path.getsize(D + "/../shell.html") // 1024, "KB")
