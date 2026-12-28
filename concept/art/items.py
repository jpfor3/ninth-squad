"""python3 art/items.py -> writes art/items.json (inventory icons, see art/README.md).

Icons are drawn into a buffer with a small transform stack. sh() shades a path by
itself: shadow band on edges facing lower left, highlight on edges facing upper
right, in final page space, so rotated and mirrored parts stay lit correctly.
"""
import json,math,re,os
from contextlib import contextmanager
HERE=os.path.dirname(os.path.abspath(__file__))
DESIGN=json.load(open(os.path.join(HERE,'..','data','design.json')))
K='#10171a'; LIGHT=(.6,-.8)
OUT=[]; MAT=[(1,0,0,1,0,0)]; ICONS={}

# --- colour
def rgb(c): return [int(c[i:i+2],16) for i in(1,3,5)]
def mix(a,b,t): return '#'+''.join(f'{round(x+(y-x)*t):02x}' for x,y in zip(rgb(a),rgb(b)))
def tones(c,d=.42,l=.38): return mix(c,'#0d1418',d),c,mix(c,'#fff4dc',l)
STEEL=('#4d5a5f','#849195','#c3cdcb'); GUN=('#222c31','#3e4b52','#71828a'); RUB=('#171e21','#2b3539','#55636a')
HIDE=('#4d2d1b','#7f5032','#b67f4e'); WOOD=('#5b331e','#925a34','#c98b55'); OLIVE=('#3a4637','#65735a','#97a582')
BRASS=('#8a5719','#d99a2c','#ffd876'); RED=('#7a2217','#c8432a','#f58463'); TAN=('#6d5b41','#a28c66','#d6c49a')
COPPER=('#75381a','#c26a35','#f3a669'); CREAM=('#a3977c','#dccfae','#fff6da'); TEAL=('#1c7a80','#4bd3cc','#d2fff8')
ACC={s['id']:s['color'] for s in DESIGN['sets']}; ELC={e['id']:e['color'] for e in DESIGN['elements']}

# --- geometry
def mul(m,n): a,b,c,d,e,f=m; g,h,i,j,k,l=n; return(a*g+c*h,b*g+d*h,a*i+c*j,b*i+d*j,a*k+c*l+e,b*k+d*l+f)
@contextmanager
def at(x=0,y=0,rot=0,sx=1,sy=None):
    sy=abs(sx) if sy is None else sy; r=math.radians(rot); c,s=math.cos(r),math.sin(r)
    MAT.append(mul(MAT[-1],(c*sx,s*sx,-s*sy,c*sy,x,y))); yield; MAT.pop()
def tp(x,y): a,b,c,d,e,f=MAT[-1]; return a*x+c*y+e,b*x+d*y+f
def sc(): a,b,c,d,e,f=MAT[-1]; return math.sqrt(abs(a*d-b*c))
def n(v):
    s=f'{v:.1f}'
    if s.endswith('.0'): s=s[:-2]
    if s=='-0': return '0'
    return '-.'+s[3:] if s.startswith('-0.') else s[1:] if s.startswith('0.') else s
def parse(d):
    """absolute, transformed segments per subpath"""
    t=re.findall(r'[MLHVQCZmlhvqcz]|-?(?:\d+\.\d+|\.\d+|\d+)',d); i=0; x=y=sx=sy=0; subs=[]; cmd=None
    while i<len(t):
        if t[i].isalpha(): cmd=t[i]; i+=1
        u=cmd.upper(); rel=cmd.islower()
        if u=='Z': subs[-1].append(('Z',[])); x,y=sx,sy; continue
        k={'M':2,'L':2,'H':1,'V':1,'Q':4,'C':6}[u]; v=[float(q) for q in t[i:i+k]]; i+=k
        if u=='H': p=[(v[0]+(x if rel else 0),y)]; u='L'
        elif u=='V': p=[(x,v[0]+(y if rel else 0))]; u='L'
        else: p=[(v[j]+(x if rel else 0),v[j+1]+(y if rel else 0)) for j in range(0,k,2)]
        x,y=p[-1]
        if u=='M': subs.append([]); sx,sy=x,y; cmd='l' if rel else 'L'
        subs[-1].append((u,[tp(*q) for q in p]))
    return subs
def emit(subs):
    """shortest path string: relative, one decimal, tracked in tenths so rounding never drifts"""
    o=''; cx=cy=0; last=''
    def put(v,cmd):
        nonlocal o
        t=n(v/10)
        if not cmd and t[0]!='-' and not(t[0]=='.' and '.' in re.split(r'[ a-zA-Z-]',o)[-1]): o+=' '
        o+=t
    for s in subs:
        for c,p in s:
            if c=='Z': o+='z'; last='Z'; cx,cy=start; continue
            q=[(5*round(x*2),5*round(y*2)) for x,y in p]   # half-unit grid keeps the file small
            if c=='M': start=q[0]; o+='M'; put(q[0][0],1); put(q[0][1],0); cx,cy=q[0]; last='M'; continue
            if c=='L' and q[0]==(cx,cy): continue
            if c=='L' and q[0][1]==cy: o+='h'; put(q[0][0]-cx,1); last='h'
            elif c=='L' and q[0][0]==cx: o+='v'; put(q[0][1]-cy,1); last='v'
            else:
                new=c!=last
                if new: o+=c.lower()
                for i,(x,y) in enumerate(q): put(x-cx,new and i==0); put(y-cy,0)
                last=c
            cx,cy=q[-1]
    return o
def pts(p,close=True): return [('M',[p[0]])]+[('L',[q]) for q in p[1:]]+([('Z',[])] if close else [])
def flat(sub):
    o=[]
    for c,p in sub:
        if c in'ML': o.append(p[0])
        elif c in'QC':
            a=o[-1]; m=7 if c=='Q' else 10
            for i in range(1,m+1):
                t=i/m; r=1-t
                w=(r*r,2*r*t,t*t) if c=='Q' else (r**3,3*r*r*t,3*r*t*t,t**3)
                o.append(tuple(sum(k*q[j] for k,q in zip(w,[a]+p)) for j in(0,1)))
    q=[o[0]]
    for a in o[1:]:
        if math.dist(a,q[-1])>.4: q.append(a)
    if len(q)>2 and math.dist(q[0],q[-1])<.4: q.pop()
    return q
def area(p): return sum(p[i-1][0]*p[i][1]-p[i][0]*p[i-1][1] for i in range(len(p)))/2
def rdp(p,e=.35):
    if len(p)<3: return p
    (ax,ay),(bx,by)=p[0],p[-1]; L=math.hypot(bx-ax,by-ay)
    ds=[abs((bx-ax)*(ay-q[1])-(ax-q[0])*(by-ay))/L if L>.01 else math.dist(q,p[0]) for q in p]
    i=max(range(len(p)),key=ds.__getitem__)
    return [p[0],p[-1]] if ds[i]<e else rdp(p[:i+1],e)[:-1]+rdp(p[i:],e)
def inset(p,ws,nm):
    o=[]
    for i,v in enumerate(p):
        n1,n2,w1,w2=nm[i-1],nm[i],ws[i-1],ws[i]; det=n1[0]*n2[1]-n1[1]*n2[0]
        if abs(det)<.45 and n1[0]*n2[0]+n1[1]*n2[1]>0: w=(w1+w2)/2; dx,dy=-(n1[0]+n2[0])/2*w,-(n1[1]+n2[1])/2*w
        elif abs(det)<.1: dx=dy=0
        else: dx=(-w1*n2[1]+w2*n1[1])/det; dy=(-n1[0]*w2+n2[0]*w1)/det
        l=math.hypot(dx,dy); m=2*max(w1,w2,.01)
        if l>m: dx*=m/l; dy*=m/l
        o.append((v[0]+dx,v[1]+dy))
    return o
def runs(f):
    N=len(f)
    if all(f): return [list(range(N))]
    o=[]
    for i in range(N):
        if f[i] and not f[i-1]:
            r=[i]
            while f[(r[-1]+1)%N]: r.append((r[-1]+1)%N)
            o.append(r)
    return o
def light(p):
    if area(p)<0: p=p[::-1]
    N=len(p); nm=[]
    for i in range(N):
        a,b=p[i],p[(i+1)%N]; l=math.dist(a,b) or 1; nm.append(((b[1]-a[1])/l,-(b[0]-a[0])/l))
    return p,nm,[q[0]*LIGHT[0]+q[1]*LIGHT[1] for q in nm]

# --- drawing
def fl(d,c): OUT.append(f'<path d="{emit(parse(d))}" fill="{c}"/>')
def st(c): return '' if c==K else f' stroke="{c}"'   # icon group supplies fill none, stroke K, width 0
def ln(d,c=K,w=3,dash=''): OUT.append(f'<path d="{emit(parse(d))}"{st(c)} stroke-width="{n(w*sc())}"'+(f' stroke-dasharray="{dash}"' if dash else '')+'/>')
def tube(d,w,c,o=3.2): ln(d,K,w+2*o); ln(d,c,w)
def dot(x,y,r,c,w=0):
    x,y=tp(x,y); OUT.append(f'<circle cx="{n(x)}" cy="{n(y)}" r="{n(r*sc())}" fill="{c}"'+(f' stroke-width="{n(w*sc())}"' if w else '')+'/>')
def clip(p,q):
    if area(q)<0: q=q[::-1]
    for i in range(len(q)):
        a,b=q[i-1],q[i]; side=lambda v:(b[0]-a[0])*(v[1]-a[1])-(b[1]-a[1])*(v[0]-a[0]); o=[]
        for j in range(len(p)):
            u,v=p[j-1],p[j]; s,t=side(u),side(v)
            if (s<0)!=(t<0): k=s/(s-t); o.append((u[0]+(v[0]-u[0])*k,u[1]+(v[1]-u[1])*k))
            if t>=0: o.append(v)
        p=o
        if not p: break
    return p
def cut(d,quad,c):
    """fill the part of d inside a convex polygon (path string)"""
    for s in parse(d):
        q,nm,_=light(flat(s)); p=clip(inset(q,[1.5*sc()]*len(q),nm),flat(parse(quad)[0]))   # stay inside the outline
        if len(p)>2: OUT.append(f'<path d="{emit([pts(rdp(p+[p[0]],.2)[:-1])])}" fill="{c}"/>')
def sh(d,pal,o=3,s=6,h=2,inside=None):
    """shaded shape: base, shadow band, inside details, highlight, outline"""
    P=parse(d); e=emit(P); k=sc(); dk,b,l=pal; hi=[]; low=[]
    line=f' stroke-width="{n(o*k)}"' if o else ''
    OUT.append(f'<path d="{e}" fill="{b}"{line}/>')
    for sub in P:
        p,nm,dt=light(flat(sub)); N=len(p); edge=o/2*k
        if s:
            ws=[max(0,min(1,(-t-.08)/.45)) for t in dt]; q=inset(p,[edge+(s*k-edge)*w if w else edge for w in ws],nm); p0=inset(p,[edge-.2]*N,nm)
            for r in runs([w>0 for w in ws]):
                I=r+[(r[-1]+1)%N] if len(r)<N else r
                low.append(pts(rdp([p0[i] for i in I],.7)+rdp([q[i] for i in I][::-1],.7)))
        if h:
            q=inset(p,[(o/2+h/2+.3)*k]*N,nm)
            for r in runs([t>.42 for t in dt]):
                if len(r)==N: continue
                g=[q[i] for i in r+[(r[-1]+1)%N]]
                if sum(math.dist(g[i-1],g[i]) for i in range(1,len(g)))>5*k: hi.append(pts(rdp(g,.6),False))
    if low: OUT.append(f'<path d="{emit(low)}" fill="{dk}"/>')
    if inside: inside()
    if hi: OUT.append(f'<path d="{emit(hi)}" stroke="{l}" stroke-width="{n(h*k)}"/>')
def R(x,y,w,h,r=0):
    if not r: return f'M{x} {y}h{w}v{h}h{-w}Z'
    return f'M{x+r} {y}H{x+w-r}Q{x+w} {y} {x+w} {y+r}V{y+h-r}Q{x+w} {y+h} {x+w-r} {y+h}H{x+r}Q{x} {y+h} {x} {y+h-r}V{y+r}Q{x} {y} {x+r} {y}Z'
def E(x,y,a,b=None):
    b=b or a; p,q=a*.552,b*.552
    return f'M{x} {y-b}C{x+p:.2f} {y-b} {x+a} {y-q:.2f} {x+a} {y}C{x+a} {y+q:.2f} {x+p:.2f} {y+b} {x} {y+b}C{x-p:.2f} {y+b} {x-a} {y+q:.2f} {x-a} {y}C{x-a} {y-q:.2f} {x-p:.2f} {y-b} {x} {y-b}Z'
def PG(*p): return 'M'+'L'.join(f'{p[i]:.2f} {p[i+1]:.2f}' for i in range(0,len(p),2))+'Z'
def screw(x,y,r=3,c='#c3cdcb'): dot(x,y,r,c,1.4); ln(f'M{x-r*.5} {y+r*.5}L{x+r*.5} {y-r*.5}',K,1.1)
def rivets(c,*p,r=2.2):
    for i in range(0,len(p),2): dot(p[i],p[i+1],r,c,1.2)
def stitch(d,c,w=1.8): ln(d,c,w,'4 4')
def gear(x,y,a,b,t):
    p=[]
    for i in range(t):
        for da,r in((-.30,b),(-.2,a),(.2,a),(.30,b)):
            g=2*math.pi*(i+da)/t; p+=[x+r*math.cos(g),y+r*math.sin(g)]
    return PG(*p)
def star(x,y,a,b,t,rot=0):
    p=[]
    for i in range(2*t):
        g=math.pi*i/t+math.radians(rot); r=b if i%2 else a; p+=[x+r*math.cos(g),y+r*math.sin(g)]
    return PG(*p)
def drip(x,y,l,c,w=5): ln(f'M{x} {y}v{l}',K,w+4); ln(f'M{x} {y}v{l}',c,w)
def spark(d,c,w=3): ln(d,K,w+4.4); ln(d,c,w+1); ln(d,'#f4fbff',w*.45)
def hex3(m):
    """#rrggbb -> #rgb when the change is invisible"""
    v=rgb(m[0]); q=[round(x/17) for x in v]
    return '#'+''.join(f'{x:x}' for x in q) if max(abs(a*17-b) for a,b in zip(q,v))<=5 else m[0]
def merge(o):
    """join neighbouring paths that share the same paint"""
    r=[]
    for e in o:
        m=re.fullmatch(r'<path d="([^"]*)"(.*)/>',e)
        if m and not m[1]: continue
        if m and r and r[-1][1]==m[2] and not('fill' in m[2] and 'stroke' in m[2]): r[-1][0]+=m[1]
        else: r.append([m[1],m[2]] if m else [e,None])
    return ''.join(d if a is None else f'<path d="{d}"{a}/>' for d,a in r)
def icon(name):
    def deco(f):
        OUT.clear(); f(); ICONS[name]=f'<g fill="none" stroke="{K}" stroke-width="0" stroke-linejoin="round" stroke-linecap="round">{re.sub('#[0-9a-f]{6}',hex3,merge(OUT))}</g>'.replace('"',"'")
        return f
    return deco
def bounds(svg):
    X=[];Y=[]
    for d,a in re.findall(r"<path d='([^']*)'([^>]*)",svg):
        w=re.search(r"stroke-width='([\d.]+)",a); w=float(w[1])/2 if w else 0
        for sub in parse(d):
            for x,y in flat(sub): X+=[x-w,x+w]; Y+=[y-w,y+w]
    return min(X),min(Y),max(X),max(Y)
def save(want,name):
    miss=[i for i in want if i not in ICONS]; assert not miss,miss
    for i in want:   # everything, outlines included, must stay in the box
        x0,y0,x1,y1=bounds(ICONS[i])
        if min(x0,y0)<2 or max(x1,y1)>158: print('OUT OF BOX',i,*map(round,(x0,y0,x1,y1)))
    s=json.dumps({i:ICONS[i] for i in want},separators=(',',':'))
    open(os.path.join(HERE,name),'w').write(s); print(name,len(want),'icons',round(len(s)/1024,1),'KB')

# ================= guns (local space, barrel along +x)
def guard(d,w=2.4): ln(d,K,w+4.6); ln(d,'#71828a',w)
def pistol(ac):
    g='M-34 0L-12 0L-18 40Q-30 45 -42 40Z'
    sh(g,GUN,s=7,inside=lambda:[cut(g,q,ac) for q in(PG(-60,12,20,17,20,24,-60,19),PG(-60,25,20,30,20,35,-60,30))])
    guard('M-12 6Q8 24 8 4'); ln('M-6 3Q-2 9 -4 13',K,3)
    sh('M-38 -3H40V7H12L6 11H-34Z',GUN,s=4,h=0)
    sh('M-42 -20H40L44 -15V-2H-42Z',STEEL,s=6)
    for x in(-36,-31,-26,-21): ln(f'M{x} -15V-6','#3a464b',2)
    fl('M-6 -17H12V-9H-6Z',K); fl('M-4 -12H10V-9H-4Z','#d99a2c'); dot(38,-11,2.6,K)
    sh('M30 -20l2 -5h6v5Z',GUN,o=2,s=0,h=0); sh('M-40 -20v-5h7v5Z',GUN,o=2,s=0,h=0)
@icon('gun_pistols')
def _():
    with at(93,52,-20,1.06): pistol('#8d3b28')
    with at(74,98,-20,1.12): pistol('#c8432a')
@icon('gun_shotgun')
def _():
    with at(82,80,-20,1.06):
        sh('M-30 -8L-62 6Q-70 10 -70 18L-67 30Q-60 33 -54 28L-26 10Z',WOOD,s=7); ln('M-54 14L-36 4M-50 21L-34 11',WOOD[0],1.8)
        sh('M-68 12L-60 8L-54 28L-66 31Z',RUB,s=3,h=0)
        guard('M-24 8Q-20 26 -4 9')
        sh('M0 -1H60V9H0Z',GUN,s=4); sh('M-2 -15H68V-2H-2Z',STEEL,s=5); sh('M60 -17H70V0H60Z',GUN,s=3,h=1.6)
        sh('M-36 -16H4V11H-30L-36 4Z',GUN,s=6)
        for x in(-29,-20,-11): sh(R(x,-10,7,15,1.5),RED,o=2,s=2,h=1.4); fl(f'M{x} 1h7v4h-7Z','#d99a2c')
        sh('M14 -5H48L51 0V11L48 15H16L12 10V0Z',WOOD,s=6,inside=lambda:[ln(f'M{x} -1V11',WOOD[0],2.4) for x in(21,28,35,42)])
        sh('M56 -17l2 -5h5v5Z',BRASS,o=2,s=0,h=0)
@icon('gun_smg')
def _():
    with at(76,74,-20,1.08):
        tube('M-30 -8H-60L-64 16',4.6,'#849195',2.8); sh('M-69 8L-58 10L-61 28L-71 26Z',RUB,s=3)
        sh('M10 2L28 2Q30 30 40 50L20 56Q10 32 10 2Z',STEEL,s=6,inside=lambda:[ln(q,'#4d5a5f',2.4) for q in('M14 20L28 18','M16 31L31 27','M20 42L34 37')])
        sh('M-26 4H-8L-12 36Q-22 40 -32 35Z',RUB,s=5); guard('M-8 8Q4 24 8 6',2)
        sh('M42 -12H60V0H42Z',GUN,s=4,h=0); sh('M52 -16H76V4H52Z',RUB,s=5); ln('M59 -10V-1M66 -10V-1',K,2.6)
        b='M-34 -20H38L46 -13V6L40 10H-28L-34 4Z'
        sh(b,GUN,s=7,inside=lambda:cut(b,PG(-34,-6,60,-6,60,0,-34,0),'#d9722c')); fl('M2 -17H20V-10H2Z',K); fl('M4 -12H18V-10H4Z','#849195')
        for x in(28,34,40): ln(f'M{x} -13V-9',K,2.6)
        sh('M-22 -27H24V-20H-22Z',STEEL,s=3,h=1.6); sh('M-14 -38H4V-27H-14Z',RUB,s=3); fl('M1 -35h3v5h-3Z','#ff5a2a'); screw(-27,-13,2.6); screw(-27,5,2.2)
@icon('gun_railgun')
def _():
    with at(80,82,-20,1.02):
        sh('M-34 -8L-70 -4V20L-60 22L-34 10Z',GUN,s=6); fl('M-62 3L-44 0V6L-60 11Z',K); sh('M-74 -6H-66V23H-74Z',RUB,s=3,h=1.4)
        sh('M-30 6H-14L-18 34Q-28 37 -37 33Z',RUB,s=5); guard('M-14 9Q-4 24 2 8',2)
        fl('M4 -9H70V5H4Z',K); fl('M4 -7H70V3H4Z','#4bd3cc'); fl('M4 -4H71V0H4Z','#d2fff8')
        sh('M2 -18H70L76 -13V-7H2Z',STEEL,s=4); sh('M2 4H76V9L70 14H2Z',STEEL,s=4,h=1.4)
        for x in(18,36,54): sh(R(x,-21,8,38,2),COPPER,o=2.6,s=3,h=1.6)
        b='M-40 -17H0L8 -11V11L2 16H-32L-40 8Z'; sh(b,GUN,s=7); sh(R(-32,-9,28,14,3),TEAL,o=2.4,s=4,h=1.6)
        ln('M-24 -7V3M-16 -7V3M-9 -7V3','#1c7a80',2)
        sh('M-24 -24h12v8h-12Z',GUN,o=2.4,s=0,h=0); sh('M-34 -36H-2L4 -32V-24L-2 -22H-34Z',RUB,s=4); sh(E(3,-29,4,7),TEAL,o=2.4,s=2,h=0)
@icon('gun_launcher')
def _():
    with at(80,76,-20,1.01):
        sh('M54 -15L66 -13Q80 -6 80 -1Q80 4 66 11L54 13Z',RED,s=6)
        sh('M-14 14H0L-4 40Q-12 44 -22 40Z',RUB,s=5); sh('M22 14H34L32 34Q26 37 20 34Z',RUB,s=4); guard('M0 16Q10 32 14 14',2)
        sh('M-52 -14L-70 -22V22L-52 14Z',GUN,s=6)
        t='M-54 -17H50V15H-54Z'
        sh(t,OLIVE,s=9,inside=lambda:[cut(t,PG(-34,-20,-22,-20,-22,20,-34,20),'#d99a2c'),cut(t,PG(-34,8,-22,8,-22,20,-34,20),'#8a5719')])
        ln('M-8 -6h22M-8 0h14',OLIVE[0],2.6)
        sh('M44 -21H58V19H44Z',GUN,s=5); sh('M-58 -20H-46V18H-58Z',GUN,s=5)
        ln('M10 -20V-17M22 -20V-17',K,5); sh('M4 -36H28V-22H4Z',RUB,s=4); sh(E(28,-29,4,7),tones('#ff9a3c'),o=2.4,s=2,h=0)
@icon('gun_sprayer')
def _():
    with at(79,76,-20,1.02):
        h='M-40 20C-66 26 -72 -14 -44 -14L-26 -10'; tube(h,5.4,'#55636a',2.8); ln(h,'#2b3539',5,'3 5')
        t='M-38 10Q-38 4 -32 4H18Q28 4 28 14V28Q28 38 18 38H-32Q-38 38 -38 32Z'
        sh(t,tones('#8fae3c'),s=9,inside=lambda:[cut(t,PG(-24,0,-14,0,-14,44,-24,44),'#26301f'),cut(t,PG(12,0,17,0,17,44,12,44),'#4d5a26')])
        fl(PG(-9,32,9,32,0,14),K); fl('M-1.500 20h3v6h-3ZM-1.500 28h3v2.500h-3Z','#ffd876'); sh('M26 14H36V28H26Z',BRASS,s=3,h=1.4)
        sh('M-30 -20H26L32 -14V2L26 6H-30Z',GUN,s=6); ln('M-22 -13H-4M-22 -7H-4',K,2.4); sh(E(12,-20,10),CREAM,o=2.6,s=3,h=1.6); ln('M12 -20L17 -25','#c8432a',2.6)
        sh('M32 -13H52V-1H32Z',STEEL,s=4); sh('M50 -14L74 -24V10L50 0Z',COPPER,s=6); sh(E(74,-7,5,17),RUB,s=0,h=1.6); fl(E(74,-7,1.8,9),'#c9f25f')

# ================= elements
@icon('el_fire')
def _():
    c=ELC['fire']
    sh('M84 12C92 36 126 50 128 92C130 126 106 146 80 146C52 146 30 124 32 94C33 76 42 66 46 48C56 54 60 62 62 70C74 54 80 36 84 12Z',tones(c,.35,.45),o=4,s=12,h=3)
    sh('M86 58C90 78 110 84 110 108C110 128 96 138 80 138C62 138 50 126 51 108C52 98 58 92 60 84C68 88 71 93 72 98C81 88 86 74 86 58Z',('#ff9a2e','#ffc23d','#fff0a8'),o=0,s=7,h=2.4)
    fl('M82 100C84 110 94 112 94 122C94 131 88 136 80 136C72 136 66 130 67 122C68 114 78 112 82 100Z','#fff6cf')
@icon('el_frost')
def _():
    T=tones(ELC['frost'],.42,.7)
    arm='M-6.5 0L-6.5 -24L-23 -36L-17 -45L-6.5 -38L-6.5 -52L0 -65L6.5 -52L6.5 -38L17 -45L23 -36L6.5 -24L6.5 0Z'
    for w in(0,1):
        for i in range(6):
            with at(80,80,60*i):
                if w: sh(arm,T,o=0,s=5,h=2.2)
                else: ln(arm,K,8)
    with at(80,80): sh(PG(0,-22,19,-11,19,11,0,22,-19,11,-19,-11),('#5fb4dc','#d8f5ff','#ffffff'),o=3,s=7,h=2.4); fl(PG(0,-9,8,-4.5,8,4.5,0,9,-8,4.5,-8,-4.5),ELC['frost'])
@icon('el_storm')
def _():
    sh('M96 10L34 88L70 90L50 150L128 66L90 64L118 14Z',('#c98a1e',ELC['storm'],'#fffbe0'),o=4,s=11,h=3.4); fl('M94 24L54 80L82 82L70 116L108 73L78 72Z','#fff3ae')
    spark('M32 40L42 50L36 58L46 66',ELC['storm']); spark('M118 94L126 104L116 110L124 122',ELC['storm'])
@icon('el_venom')
def _():
    sh('M80 10C88 34 128 60 128 98C128 128 106 147 80 147C54 147 32 128 32 98C32 60 72 34 80 10Z',tones(ELC['venom'],.45,.5),o=4,s=13,h=3.4)
    fl('M47 92C47 74 60 68 80 68C100 68 113 74 113 92C113 102 108 107 101 110L99 127H61L59 110C52 107 47 102 47 92Z',K)
    fl('M52 92C52 78 62 73 80 73C98 73 108 78 108 92C108 101 103 104 96 106L94 122H66L64 106C57 104 52 101 52 92Z','#f0f7d2')
    fl('M58 88L74 93L71 104L62 103ZM102 88L86 93L89 104L98 103Z',K); fl(PG(80,104,84,111,76,111),K); ln('M73 114V122M80 114V122M87 114V122',K,2.6)
@icon('el_gravity')
def _():
    T=tones(ELC['gravity'],.45,.5)
    with at(80,80,-22):
        for r in(0,180):
            with at(0,0,r): sh('M-66 6C-60 -34 -26 -60 14 -52C40 -46 54 -30 54 -14C44 -28 28 -36 8 -35C-20 -34 -38 -16 -66 6Z',T,o=3.4,s=6,h=2.6)
        sh(E(0,0,27),('#0a0d18','#1b1530','#8f6be0'),o=4,s=0,h=3); fl(E(0,0,17),'#07090f')
        sh('M-68 14C-40 26 32 14 66 -14C70 -4 34 26 -4 30C-38 33 -64 26 -68 14Z',('#d9c4ff','#f3e9ff','#ffffff'),o=3,s=4,h=0)
    for x,y,r in((30,40,5),(126,126,5.5),(118,28,3.6)): dot(x,y,r,'#d9c4ff',2.6)
@icon('el_light')
def _():
    T=('#d99a2c','#ffe28a','#ffffff')
    sh(star(80,80,50,24,4,45),T,o=4,s=6,h=0); sh(star(80,80,69,19,4,0),('#ffc84a',ELC['light'],'#ffffff'),o=4,s=7,h=2.4)
    sh(E(80,80,22),('#ffd35a','#fffbe6','#ffffff'),o=3.4,s=7,h=2)

# ================= armour shared forms
PAW='M-20 26C-35 12 -37 -5 -31 -19C-35 -37 -21 -43 -15 -35C-15 -53 0 -55 1 -40C4 -55 20 -51 18 -35C26 -43 37 -34 31 -19C37 -5 33 14 20 26Z'
CUFF='M-22 19H22L27 55Q0 62 -27 55Z'
def gloves(f):
    for m in(-1,1):
        with at(80+m*32.5,82,m*9,m*1.05): f()
def toes(c=K,w=2.6): ln('M-15 -34V-22M1 -39V-25M18 -34V-22',c,w)
def boots(f,k=1.24,x=0):
    with at(94+x,104,0,k): f()
    with at(54+x,130,0,k): f()
def boot(H,top=(-24,12)): a,b=top; return f'M{a} {-H}H{b}L14 -32C26 -34 46 -28 47 -10V0H-27Q-29 -14 -22 -30Z'
def btoes(c): ln('M34 -4C33 -12 35 -18 39 -22M24 -4C22 -12 24 -20 29 -25',c,2.4)
def both(f):
    for m in(1,-1):
        with at(80,0,0,m): f()

# --- runner: red cloth, cream wraps, dark leather
RN=tones(ACC['runner'])
@icon('armor_runner_head')
def _():
    d='M27 64L24 14L58 32Q80 26 102 32L136 14L133 64Q143 92 126 116L102 142H58L34 116Q17 92 27 64Z'
    sh(d,RN,o=3.4,s=12,h=2.6,inside=lambda:[fl('M35 50L34 30L52 40ZM125 50L126 30L108 40Z','#6b2c1f'),ln('M80 29V54','#7a3324',2.4),stitch('M75 30V52M85 30V52','#f0b096',1.6)])
    o='M44 74Q80 46 116 74Q124 98 106 116Q80 130 54 116Q36 98 44 74Z'
    fl(o,'#141b1f'); ln(o,K,8); ln(o,'#f09a78',2.6)
    sh('M40 92Q60 88 80 80Q100 88 120 92Q122 108 108 122Q80 138 52 122Q38 108 40 92Z',CREAM,s=6,inside=lambda:ln('M48 102Q66 100 80 92Q94 100 112 102M54 114Q68 113 80 106Q92 113 106 114','#a3977c',2.4))
    sh('M96 120L112 118L120 146L108 140L100 148Z',CREAM,s=4)
    ln('M31 64Q80 46 129 64',K,13); ln('M31 64Q80 46 129 64',HIDE[1],7)
    for x in(60,100): sh(E(x,63,18,15),GUN,s=4,h=2.2); sh(E(x,63,11,9),('#a8561c','#ff9a3c','#ffe0a8'),o=2.4,s=4,h=0); ln(f'M{x+1} 58L{x+6} 62','#fff0d0',2.6)
@icon('armor_runner_body')
def _():
    d='M50 18L64 14Q80 28 96 14L110 18L124 34Q114 54 124 72L122 134Q80 146 38 134L36 72Q46 54 36 34Z'
    sh(d,RN,o=3.4,s=11,h=2.6,inside=lambda:[cut(d,PG(30,116,130,116,130,126,30,126),'#7a3324'),ln('M80 26V140',K,5),ln('M80 28V138','#dccfae',2,'3 3')])
    sh('M50 18L64 14Q80 28 96 14L110 18L98 42L80 32L62 42Z',tones('#8d3b28'),s=4)
    sh('M98 18L112 22L56 112L42 104Z',HIDE,s=4,h=2); stitch('M103 24L51 106','#d6a878',1.4)
    sh(R(88,52,24,24,3),tones('#a8472f'),s=4); ln('M88 60H112',K,2.4)
    sh(R(30,88,46,42,5),HIDE,s=7); sh('M30 92Q30 88 35 88H71Q76 88 76 92L74 110H32Z',tones('#9a6440'),s=4); sh(R(46,104,14,14,2),BRASS,o=2.4,s=3,h=1.4)
@icon('armor_runner_paws')
def _():
    def f():
        sh(PAW,HIDE,s=8,inside=toes)
        sh('M-34 -14L33 -20L36 0L-35 6Z',CREAM,o=2.6,s=4); sh('M-34 2L34 -6L31 14L-29 20Z',CREAM,o=2.6,s=4)
        sh('M-22 19H22L25 52Q0 58 -25 52Z',RN,s=7); sh('M-26 28L26 22L27 32L-26 39Z',CREAM,o=2.4,s=3,h=1.4); sh('M14 34L30 38L36 54L26 50L22 58L12 40Z',CREAM,o=2.4,s=3,h=0)
    gloves(f)
@icon('armor_runner_feet')
def _():
    def f():
        d=boot(58,(-22,8))
        sh('M-22 -46L-46 -60L-38 -46L-48 -44L-36 -36L-42 -30L-24 -28Z',CREAM,s=4,h=1.8)
        sh(d,RN,s=8,inside=lambda:[cut(d,PG(-40,-60,30,-60,30,-50,-40,-50),'#7a3324'),cut(d,PG(28,-40,60,-40,60,4,20,4),'#dccfae'),btoes('#8b7f66')])
        for y in(-44,-36,-28): ln(f'M-2 {y+4}L13 {y}',K,5); ln(f'M-2 {y+4}L13 {y}','#fff6da',2.4)
        sh('M-29 -3H49V5L42 11H18L12 7H-4L-10 11H-26Z',CREAM,s=4,h=1.6); ln('M22 4v4M30 4v4M38 4v4M-22 4v4M-16 4v4',K,2)
    boots(f,1.14,6)

# --- bulwark: thick olive plates, steel edges, amber hazard band
BW=tones(ACC['bulwark']); AMB='#e3a531'
@icon('armor_bulwark_head')
def _():
    both(lambda:[sh('M-60 52L-58 8L-22 28Z',STEEL,o=3.4,s=7,h=2.4),fl('M-52 38L-51 20L-36 29Z','#2b3539')])
    d='M18 82Q18 24 80 24Q142 24 142 82L138 108H22Z'
    sh(d,BW,o=3.4,s=12,h=3,inside=lambda:[cut(d,PG(70,0,90,0,90,70,70,70),AMB),cut(d,PG(70,0,75,0,75,70,70,70),'#9a6a1b')])
    v='M26 62H134L130 118Q106 134 80 134Q54 134 30 118Z'
    sh(v,('#41626b','#7ba3aa','#d8f0ee'),o=3.4,s=9,h=3,inside=lambda:[cut(v,PG(98,50,114,50,88,140,72,140),'#a9cbcd'),cut(v,PG(120,50,125,50,99,140,94,140),'#a9cbcd'),ln('M44 108L56 98M50 112L58 105','#cfe4e2',2)])
    sh('M20 54H140V68H20Z',GUN,s=4); screw(29,61,3.4); screw(131,61,3.4)
    sh('M28 114Q54 128 80 128Q106 128 132 114L126 134Q104 148 80 148Q56 148 34 134Z',BW,s=6,inside=lambda:ln('M62 135v6M71 136v6M80 137v6M89 136v6M98 135v6',K,3.4))
@icon('armor_bulwark_body')
def _():
    both(lambda:[sh('M-34 18Q-66 18 -68 52L-62 70L-40 62Z',BW,o=3.4,s=8,h=2.6),ln('M-60 52Q-56 36 -42 34',BW[0],2.6)])
    sh('M44 14H62L68 28H92L98 14H116L122 60V134L112 144H48L38 134V60Z',RUB,o=3.4,s=8)
    d='M50 34H110L118 48V92L108 102H52L42 92V48Z'
    sh(d,BW,o=3.4,s=10,h=3,inside=lambda:[cut(d,PG(30,76,130,76,130,90,30,90),AMB)]+[cut(d,PG(x,76,x+8,76,x-2,90,x-10,90),K) for x in(56,74,92,110)])
    rivets(STEEL[2],54,44,106,44,r=3.2); ln('M72 48L84 58L80 66',OLIVE[0],2.6); dot(94,60,4,K)
    for x in(44,69,94): sh(R(x,108,22,28,3),TAN,s=5); sh(R(x-1,106,24,11,2),TAN,o=2.4,s=3,h=1.4); dot(x+11,117,2,K)
    sh('M46 12H62V32H46Z',GUN,s=3); sh('M98 12H114V32H98Z',GUN,s=3)
@icon('armor_bulwark_paws')
def _():
    def f():
        sh(PAW,GUN,s=8,inside=toes)
        for x,y in((-29,-32),(-13,-42),(3,-42),(18,-32)): sh(R(x,y,13,15,3),STEEL,o=2.4,s=3,h=1.6)
        sh('M-34 -14H34L30 14H-30Z',BW,s=7,h=2.6); rivets(STEEL[2],-24,-4,24,-4,r=2.8); ln('M-10 -4H10',OLIVE[0],3)
        c='M-27 12H27L33 56H-33Z'
        sh(c,BW,s=8,h=2.6,inside=lambda:cut(c,PG(-40,28,40,28,40,39,-40,39),AMB))
        for x in(-20,-4,12): fl(f'M{x+5} 28h7l-6 11h-7Z',K)
    gloves(f)
@icon('armor_bulwark_feet')
def _():
    def f():
        sh(boot(64,(-28,14)),BW,s=9)
        sh('M-31 -66H17V-52H-31Z',GUN,s=4)
        sh('M-24 -46H12L10 -16H-20Z',STEEL,s=6,h=2.4); fl('M-22 -36H11L10.5 -28H-21Z',AMB); fl('M-12 -36h7l-5 8h-7ZM4 -36h6l-4 8h-7Z',K)
        sh('M22 -33C36 -34 50 -26 50 -8V2H20Z',STEEL,s=6,h=2.6,inside=lambda:ln('M34 -2C33 -12 35 -18 40 -22',STEEL[0],2.4))
        for x in(-28,-6,16,38): sh(f'M{x} 6h12l-3 11h-6Z',STEEL,o=2.4,s=2,h=0)
        sh('M-33 -3H53V9H-33Z',RUB,s=4)
    boots(f,1.12)

# --- storm: blue insulated cloth, copper windings, bright arcs
ST=tones(ACC['storm'],.45,.45); ARC='#7fe3ff'; ARCS=('#2b88a8',ARC,'#ffffff')
def winding(x,y,w,h,k,pal=COPPER,o=3):
    sh(R(x,y,w,h,3),pal,o=o,s=4,h=0)
    for i in range(1,k): ln(f'M{x+1} {y+h*i/k:.1f}h{w-2}',pal[0],2)
    ln(f'M{x+w-5} {y+4}v{h-8}',pal[2],2.4)
@icon('armor_storm_head')
def _():
    both(lambda:[sh('M-48 54L-52 12L-22 32Z',ST,o=3.4,s=6,h=2.4),fl('M-43 42L-45 25L-32 34Z','#1e4350')])
    ln('M28 92C24 14 136 14 132 92',K,19); ln('M28 92C24 14 136 14 132 92',ST[1],12.5); ln('M62 34C78 29 96 31 108 41',ST[2],2.6); ln('M27 84C26 72 30 60 36 52',ST[0],6)
    tube('M80 28V14',4,'#c26a35',2.4); sh(E(80,13,7),tones(ARC,.4,.8),s=3)
    v='M38 66H122L116 98Q100 104 90 92H70Q60 104 44 98Z'
    sh(v,ARCS,o=3.4,s=8,h=2.6,inside=lambda:cut(v,PG(92,60,104,60,88,110,76,110),'#d2f6ff'))
    sh(R(34,58,92,12,3),GUN,s=4)
    both(lambda:[sh(R(-66,66,28,52,7),GUN,o=3.4,s=7),winding(-70,74,22,36,5)])
    spark('M27 124L38 131L32 138L48 147',ARC,3.6); spark('M133 124L122 131L128 138L112 147',ARC,3.6)
@icon('armor_storm_body')
def _():
    both(lambda:[sh('M-30 22L-50 32L-66 92L-46 98L-34 64Z',ST,o=3.4,s=7),sh('M-68 84L-44 91L-48 106L-71 98Z',COPPER,s=4),ln('M-65 90L-47 96',COPPER[0],1.8)])
    d='M46 20H114L120 80L132 142Q108 150 84 142L80 118L76 142Q52 150 28 142L40 80Z'
    sh(d,ST,o=3.4,s=11,h=2.6,inside=lambda:[ln('M80 40V122',K,3.4),cut(d,PG(20,130,140,130,140,137,20,137),'#c26a35')])
    sh('M46 22L58 8L80 24L102 8L114 22L96 50L80 34L64 50Z',tones('#2f6f88'),s=5,h=2.4)
    for x in(47,63,83,99):
        sh(R(x,54,14,34,4),ARCS,o=2.8,s=4); fl(R(x,52,14,8,2)+R(x,82,14,8,2),K); fl(R(x+2,54,10,4,1)+R(x+2,84,10,4,1),'#c26a35')
    sh('M39 95H121L123 107H37Z',RUB,s=4); sh(R(70,92,20,18,3),COPPER,s=4); fl('M82 94L75 102H79L77 108L85 100H81Z','#fff6da')
@icon('armor_storm_paws')
def _():
    def f():
        sh(PAW,ST,s=8,h=2.6,inside=toes)
        for x,y in((-24,-26),(-7,-34),(10,-34),(25,-26)): sh(E(x,y,5.4,6.6),ARCS,o=2.2,s=0,h=0)
        sh('M-18 4C-22 -14 -8 -18 0 -14C8 -18 22 -14 18 4C10 14 -10 14 -18 4Z',ARCS,o=2.6,s=5); fl('M4 -11L-7 1H-1L-4 9L8 -3H2Z','#ffffff')
        sh(CUFF,GUN,s=5); winding(-28,24,56,26,4)
    gloves(f)
@icon('armor_storm_feet')
def _():
    def f():
        sh(boot(60),ST,s=9,inside=lambda:btoes(ST[0]))
        winding(-27,-64,42,20,4)
        spark('M4 -40L-8 -26H6L-6 -10',ARC,3.4)
        sh('M-32 -4H52V12H-32Z',RUB,s=5,h=2.4); fl('M-29 1H49V6H-29Z','#4a9ab8'); ln('M-20 9v2M-8 9v2M4 9v2M16 9v2M28 9v2M40 9v2','#55636a',2.4)
    boots(f,1.2,-1)

# --- plague: slick yellow-green rubber, black filters, drips
PL=tones(ACC['plague'],.45,.5); GOO='#c4f04e'; GLOW=('#7d9a24',GOO,'#fbffd8')
@icon('armor_plague_head')
def _():
    d='M24 60L22 12L56 30Q80 24 104 30L138 12L136 60Q144 96 118 124L80 136L42 124Q16 96 24 60Z'
    sh(d,PL,o=3.4,s=12,h=3,inside=lambda:[fl('M33 46L32 28L49 38ZM127 46L128 28L111 38Z','#454e1c'),ln('M80 28V52','#4b5420',4)])
    for x in(50,110): sh(E(x,70,24),RUB,s=5,h=2.4); sh(E(x,70,16),GLOW,o=2.6,s=6,h=2.6)
    ln('M47 77L56 63M107 77L116 63','#fbffd8',3)
    sh('M66 84H94L104 118Q80 134 56 118Z',RUB,s=6); ln('M72 96H88M70 104H90',K,3)
    for m in(1,-1):
        with at(80-m*34,122,m*28,m):
            sh(R(-17,-14,34,30,5),STEEL,s=6); sh(R(-19,8,38,13,4),RUB,s=3); ln('M-9 -9V4M0 -9V4M9 -9V4',STEEL[0],3)
@icon('armor_plague_body')
def _():
    both(lambda:[sh('M-28 24L-46 32L-68 88Q-58 104 -40 98L-32 66Z',PL,o=3.4,s=8,h=2.6),sh('M-72 84L-39 95L-43 110L-76 98Z',RUB,s=4)])
    d='M48 24H112L118 80L134 136Q126 146 116 138Q108 150 98 141Q88 150 80 142Q70 152 60 141Q50 148 42 138Q32 146 26 136L42 80Z'
    sh(d,PL,o=3.4,s=12,h=3,inside=lambda:[ln('M80 50V136',K,3.4),cut(d,PG(98,20,106,20,122,150,112,150),PL[2])])
    for y in(58,78,116): sh(R(66,y,28,10,2),RUB,o=2.4,s=2,h=1.4); fl(R(76,y+2,8,6,1),'#c3cdcb')
    sh('M44 94H116L119 108H41Z',HIDE,s=4); sh(R(70,91,20,20,3),STEEL,s=4); fl(R(76,97,8,8,1),K)
    sh('M52 40Q46 12 80 12Q114 12 108 40Q80 54 52 40Z',RUB,s=6,h=2.6); fl(E(80,28,19,8),'#0b1012')
    h='M106 36C134 44 126 74 108 82'; tube(h,5.4,'#55636a',2.8); ln(h,'#2b3539',5.4,'2 6')
    for x,l in((42,8),(98,6)): drip(x,137,l,GOO)
@icon('armor_plague_paws')
def _():
    def f():
        for x,y,r in((-25,-26,-22),(-8,-36,-7),(10,-36,7),(26,-26,22)):
            with at(x,y,r): sh('M-7 4Q-7 -14 3 -28Q8 -12 7 4Z',CREAM,o=2.6,s=3,h=0,inside=lambda:fl('M-3 -15L3 -28L6.5 -14Q2 -11 -3 -15Z',GOO))
        with at(0,6): sh(PAW,PL,s=8,h=2.8,inside=toes)
        ln('M-14 8Q0 0 14 8M-12 15Q0 8 12 15',PL[0],3)
        sh('M-22 22H22L28 56Q14 62 8 54Q0 64 -8 54Q-16 62 -28 56Z',RUB,s=6); sh('M-26 30H26L28 41H-28Z',STEEL,o=2.6,s=3,h=0); sh(R(-7,27,14,17,2),BRASS,o=2.4,s=3,h=0)
    with at(5.6,9,0,.93): gloves(f)
@icon('armor_plague_feet')
def _():
    def f():
        d='M-24 -72H14L13 -34C26 -36 48 -30 49 -10V0H-28Q-29 -14 -22 -34Z'
        sh(d,PL,s=10,h=3,inside=lambda:[cut(d,'M-40 -15L60 -13V8H-40Z','#5a6a1e'),ln('M-16 -40Q-4 -34 10 -40M-16 -32Q-4 -26 8 -32',PL[0],2.6)])
        sh('M-32 -76H20V-56Q12 -48 8 -56Q0 -46 -8 -56Q-14 -50 -20 -56Q-28 -50 -32 -56Z',tones('#a9ba4c'),s=6,h=2.4)
        sh('M-32 -4H53V8H-32Z',RUB,s=4); dot(28,-22,4,GOO,2); dot(38,-15,2.6,GOO,1.8)
    with at(0,2): boots(f,1.13)
    drip(24,136,7,GOO)

# --- night: matte indigo cloth, thin straps, violet lenses
NT=tones(ACC['night'],.45,.4); VIO=('#6a4fc0','#b79bff','#f6efff'); INK=('#1c1c2c','#34344e','#6c6c98')
@icon('armor_night_head')
def _():
    d='M26 74L22 14L56 32Q80 24 104 32L138 14L134 74L128 104Q104 92 80 92Q56 92 32 104Z'
    sh(d,NT,o=3.4,s=12,h=2.8,inside=lambda:[fl('M34 50L32 30L50 41ZM126 50L128 30L110 41Z','#24243a'),ln('M80 29V50',INK[0],3)])
    sh('M18 66H142V88H18Z',INK,s=5); ln('M24 73H136',INK[2],1.8)
    sh('M66 58H94V84H66Z',GUN,s=5)
    for x in(34,126): sh(E(x,94,17),GUN,s=5,h=2.4); sh(E(x,94,10),VIO,o=2.4,s=4,h=0)
    for x in(60,100): sh(E(x,100,24),GUN,o=3.4,s=6,h=2.8); sh(E(x,100,15.5),VIO,o=2.8,s=6,h=0); fl(E(x+4,95,5,6),'#ffffff')
    sh(R(73,50,14,16,3),RUB,s=3); dot(80,57,2.6,'#ff5a2a')
@icon('armor_night_body')
def _():
    d='M56 26L104 26Q132 40 138 92L144 128L130 122L126 146L112 130L100 142L90 128L80 146L70 128L60 142L48 130L34 146L30 122L16 128L22 92Q28 40 56 26Z'
    sh(d,NT,o=3.4,s=13,h=3,inside=lambda:[fl('M72 44L88 44L104 126L100 140L90 126L80 143L70 126L60 140L56 126Z','#14141f'),ln('M50 56Q40 86 42 126M112 56Q120 86 118 124',INK[0],3.4)])
    ln('M88 48L104 124','#8f8fc0',2.4)
    sh('M46 34Q50 12 80 12Q110 12 114 34L104 56L80 44L56 56Z',INK,o=3.4,s=6,h=2.8); fl('M60 30Q64 20 80 20Q96 20 100 30L80 38Z','#0c0c14')
    ln('M62 50Q80 64 98 50',K,7); ln('M62 50Q80 64 98 50','#849195',3,'3 4')
    sh(PG(80,46,91,57,80,70,69,57),VIO,s=5)
@icon('armor_night_paws')
def _():
    def f():
        sh('M-19 14H19L24 60L10 55L0 63L-10 55L-24 60Z',INK,s=6)
        sh(PAW,NT,s=8,h=2.8,inside=toes)
        sh('M12 -26Q8 -52 20 -50Q36 -46 31 -20Q22 -14 12 -26Z',INK,o=2.6,s=4)
        stitch('M-22 -10Q0 -19 22 -8','#b79bff',2.2)
        sh('M-17 -3H15L12 14H-14Z',INK,o=2.6,s=4); fl(PG(-1,-3,7,5.5,-1,14,-9,5.5),'#b79bff')
        sh('M-24 22H24L25 31H-25Z',GUN,o=2.6,s=3,h=1.6); sh('M-24 38H24L25 46H-25Z',GUN,o=2.6,s=3,h=1.6)
    gloves(f)
@icon('armor_night_feet')
def _():
    def f():
        d='M-20 -52L-8 -60L6 -52L12 -30C26 -30 48 -24 50 -8Q50 2 42 3H-24Q-30 -8 -22 -22Z'
        sh(d,NT,s=9,h=2.8,inside=lambda:btoes(INK[0]))
        sh('M-20 -44L-38 -52L-32 -42L-42 -36L-20 -36Z',INK,o=2.6,s=3,h=1.4)
        for a in('M-22 -46L8 -40L10 -32L-22 -38Z','M-22 -30L12 -28L14 -20L-24 -20Z'): sh(a,INK,o=2.6,s=3,h=1.6)
        sh('M-28 -2Q10 6 50 -4Q54 8 42 9H-20Q-30 8 -28 -2Z',('#4c3a90','#8a70d8','#d5c6ff'),s=4,h=1.8)
        dot(-6,-37,2.8,'#b79bff',1.6)
    boots(f,1.18,1)

# ================= materials
@icon('mat_scrap')
def _():
    sh('M30 60L92 22L118 40L112 62L128 82L70 122L58 104L40 100Z',('#5e3a28','#8f5a3c','#c98b62'),o=3.4,s=9,h=2.6); ln('M58 62L76 52M96 44L104 50M84 90L98 82','#5e3a28',2.6); dot(98,56,4.5,K); dot(52,70,4,K)
    sh(gear(60,100,42,31,8),STEEL,o=3.4,s=8,h=2.4); sh(E(60,100,18),GUN,s=0,h=0); fl(E(60,100,11),K)
    with at(116,112,18):
        sh(PG(0,-29,25,-14.5,25,14.5,0,29,-25,14.5,-25,-14.5),BRASS,o=3.4,s=8,h=2.8); sh(E(0,0,12),GUN,o=3,s=0,h=0); fl(E(1,-1,8),K)
@icon('mat_leather')
def _():
    tube('M96 104C134 98 148 62 128 48C114 40 108 54 120 60',9,'#b0746a'); ln('M112 96C134 84 140 62 128 51','#e0a898',2.6)
    d='M50 40Q66 34 80 20Q86 34 98 36L116 26L126 44L108 60Q104 78 112 96L126 112L112 130L92 118Q76 126 62 120L44 142L24 128L38 104Q44 84 36 66L16 60L22 38Z'
    sh(d,HIDE,o=3.4,s=11,h=3); stitch('M52 48Q68 44 79 32Q86 42 98 44L112 37L116 44L99 58Q95 78 104 98L116 112L110 120L92 110Q76 117 60 111L44 131L34 126L46 105Q52 82 43 60L25 53L28 46Z','#e0b080',2.2)
    ln('M62 68L80 62M66 82L90 75M64 97L80 92','#4d2d1b',3)
@icon('mat_powder')
def _():
    fl('M92 146Q96 118 118 112Q146 118 150 146Z',K); fl('M96 143Q102 122 118 116Q140 122 146 143Z','#4d5c64'); fl('M96 143Q100 126 112 119Q108 132 114 143Z','#222c31')
    for x,y in((124,126),(134,136),(120,136),(130,125)): dot(x,y,2,'#9fb0b5')
    d='M30 56Q30 46 40 46H94Q104 46 104 56V134Q104 144 94 144H40Q30 144 30 134Z'
    sh(d,RED,o=3.4,s=11,h=3,inside=lambda:[cut(d,PG(20,70,110,70,110,118,20,118),'#dccfae'),cut(d,PG(20,70,42,70,42,118,20,118),'#a3977c')])
    sh('M36 30H98V48H36Z',STEEL,s=5); sh(R(50,14,34,18,3),GUN,s=5)
    fl('M70 74C74 86 86 88 86 101C86 110 78 114 68 114C58 114 50 109 50 100C50 92 56 90 57 82C61 84 63 87 64 90C68 86 70 80 70 74Z',K); fl('M69 96C71 102 76 102 76 107C76 111 73 112 68 112C63 112 60 110 61 106C62 102 68 102 69 96Z','#ff7a2a')
    with at(122,74,16): sh('M-9 -10Q-8 -28 0 -34Q8 -28 9 -10Z',COPPER,s=4); sh(R(-10,-10,20,38,2),BRASS,s=5); sh(R(-12,26,24,7,2),BRASS,s=2,h=0)
@icon('mat_plate')
def _():
    d='M34 32L104 14L122 34L112 52L142 70L128 112L104 108L94 142L64 128L58 144L26 112L38 86L20 66Z'
    sh(d,OLIVE,o=3.4,s=11,h=3.4,inside=lambda:[cut(d,PG(0,92,150,42,150,62,0,112),'#e3a531')]+[cut(d,PG(x,92-x/3,x+11,88.3-x/3,x+3,109-x/3,x-8,112.7-x/3),K) for x in(38,64,90,116,142)])
    sh('M34 32L104 14L106 24L42 42L30 66L20 66Z',STEEL,o=2.4,s=3,h=1.8)
    for x,y in((54,54),(96,38),(108,90)): dot(x,y,5.4,'#849195',2.6); dot(x+1.2,y-1.4,2,'#e8efec')
    ln('M62 128L72 112L68 104L78 96M112 52L100 60',K,3); ln('M44 104L54 98M50 112L58 107','#b9c4a4',2.4)
@icon('mat_gland')
def _():
    tube('M96 44C94 18 116 16 126 28',13,'#a85a4c',3.4); ln('M99 34C102 23 114 21 122 28','#e0a090',3); dot(128,30,8.5,'#6d2f2a',3); tube('M66 46C64 26 48 22 36 30',9,'#8f4a40',3)
    d='M62 44C76 32 104 32 114 48C120 60 114 68 124 80C140 98 134 126 110 136C96 142 88 134 76 138C52 146 26 132 24 106C22 86 38 78 44 66C48 56 52 52 62 44Z'
    sh(d,('#59681c','#94a832','#dff07a'),o=3.4,s=14,h=3.6)
    ln('M64 50C60 66 66 76 52 88C46 94 46 102 40 110M98 42C92 60 106 70 100 86C96 96 108 104 106 118M100 86C112 88 118 96 122 104','#7a3c34',3.6)
    sh('M66 92C78 84 94 94 92 110C90 124 70 128 60 118C52 108 56 98 66 92Z',('#a5c42c','#d8f25a','#ffffff'),o=0,s=6,h=2.6); dot(84,66,5,'#d8f25a'); dot(114,114,4,'#d8f25a'); dot(42,122,3.4,'#d8f25a')
    drip(58,139,6,'#d8f25a',6); drip(98,138,4,'#d8f25a',5)
@icon('mat_sinew')
def _():
    W=('#a08a72','#e6d3b4','#fffaf0')
    with at(80,80,-38):
        sh('M-8 -13C-28 -14 -42 -34 -66 -30L-60 -16L-72 -8L-62 2L-70 14L-58 18L-56 32C-36 32 -26 14 -8 13H8C26 14 36 32 60 30L58 18L70 12L62 2L72 -8L58 -16L62 -30C42 -34 28 -14 8 -13Z',('#7c2f2a','#c0574a','#f0a48e'),o=3.4,s=9,h=3)
        for m in(1,-1):
            with at(0,0,0,m,1): ln('M8 -5C28 -6 40 -20 56 -21M8 0C30 0 44 -8 62 -8M8 5C28 6 40 16 58 14',W[0],4.4); ln('M8 -6C28 -7 40 -21 55 -22M8 -1C30 -1 44 -9 60 -9M8 4C28 5 40 15 56 13',W[1],2.6)
        sh(R(-14,-18,28,36,6),W,s=6,h=2.4,inside=lambda:ln('M-12 -8L12 -11M-12 1L12 -2M-12 10L12 7',W[0],2.6))
@icon('mat_vial')
def _():
    with at(80,80,24):
        b=R(-24,-34,48,98,14)
        sh(b,('#5b7d84','#a9c8ca','#f0fdfb'),o=3.4,s=7,h=0)
        sh('M-19 -8Q-8 -14 2 -8Q12 -3 19 -8V48Q19 59 9 59H-9Q-19 59 -19 48Z',('#8c1f3a','#e8476a','#ffb0bd'),o=0,s=9,h=3)
        fl(R(-13,14,26,28,3),'#fff3e2'); fl('M4 16L-8 29H-1L-4 40L8 26H1Z','#c8432a')
        for x,y,r in((8,4,3.4),(-6,1,2.4),(10,50,2.4)): dot(x,y,r,'#ffc7d0')
        ln('M17 -24V-14','#ffffff',4); ln(b,K,3.4)
        sh(R(-29,-50,58,20,4),STEEL,s=6,h=2.4); ln('M-17 -46V-34M-6 -46V-34M5 -46V-34M16 -46V-34',STEEL[0],2.4); sh(R(-15,-66,30,17,4),RED,s=5)
@icon('mat_coil')
def _():
    with at(79,83,-30,.9):
        tube('M-40 20C-58 30 -66 14 -70 4',4,'#f3a669',2.6)
        sh(E(-44,0,12,42),GUN,o=3.4,s=6,h=2.4)
        sh('M-42 -32H42V32H-42Z',COPPER,o=3.4,s=10,h=0)
        for x in range(-34,40,11): ln(f'M{x} -31Q{x+7} 0 {x} 31',COPPER[0],3)
        for x in range(-29,36,11): ln(f'M{x} -27Q{x+4} -22 {x+5} -15',COPPER[2],3.4)
        sh(E(46,0,14,42),GUN,o=3.4,s=6,h=2.8); sh(E(47,0,7,20),STEEL,o=2.6,s=3,h=0); fl(E(47,0,3,10),K)
        tube('M38 -28C52 -52 66 -42 72 -52',4,'#f3a669',2.6)
@icon('mat_claw')
def _():
    with at(-2,-2,0,1.02):
        d='M28 134C12 104 26 54 64 32C88 18 118 20 144 40C116 40 98 52 88 72C78 92 78 112 70 130Z'
        sh(d,('#8d7a5a','#d8c49a','#fff8e0'),o=3.6,s=13,h=3.6); ln('M50 112C50 88 62 62 88 46','#8d7a5a',3.4)
        sh('M22 116Q48 104 78 112L74 142Q46 152 22 140Z',('#4a3a34','#7a6258','#a89084'),o=3.4,s=7,h=2.6); ln('M34 120l-3 10M46 117l-1 12M58 117l1 11','#4a3a34',2.6)
@icon('mat_lens')
def _():
    sh(E(62,98,44,46),GUN,o=3.4,s=9,h=0); ln('M28 78L44 62M22 92L30 84',STEEL[0],3); sh(E(86,74,56),GUN,o=3.6,s=8,h=3.4); ln(E(86,74,47),STEEL[1],3)
    sh(E(86,74,41),('#5a1e2a','#c23a3a','#ff9a7a'),o=3.4,s=13,h=0)
    fl('M86 37C110 37 123 55 123 72C108 56 90 52 64 56C68 44 78 37 86 37Z','#ff8a66'); fl('M96 44C108 47 114 56 117 64C108 55 100 51 90 49Z','#fff0e0')
    ln('M86 38V64M86 84V110M50 74H76M96 74H122',K,2.8); dot(86,74,3.4,'#ffe07a',1.6)
@icon('mat_rotor')
def _():
    for i in range(3):
        with at(80,86,120*i+12):
            b='M-8 -14C-18 -34 -22 -62 -2 -72C16 -72 22 -50 14 -32L8 -12Z'
            sh(b,STEEL,o=3.4,s=8,h=2.8,inside=lambda:cut(b,PG(-40,-80,40,-80,40,-57,-40,-57),'#d9722c')); ln('M0 -50C-4 -38 -2 -28 0 -22',STEEL[0],2.6)
    with at(0,4): sh(gear(80,82,27,22,10),BRASS,o=3.4,s=6,h=0); sh(E(80,82,15),GUN,s=4,h=2.2); sh(PG(80,75,86,78.5,86,85.5,80,89,74,85.5,74,78.5),STEEL,o=2,s=2,h=0)
def crystal():
    sh('M88 8L118 52L108 118L80 150L52 116L50 58Z',TEAL,o=3.8,s=0,h=0,inside=lambda:[fl('M88 8L50 58L52 116L80 150L76 66Z','#23969a'),fl('M50 58L52 116L62 92Z','#176a72'),fl('M88 8L118 52L76 66Z','#a6f7f0'),fl('M118 52L108 118L92 96Z','#7ceae2'),fl('M76 66L92 96L80 150Z','#d2fff8'),ln('M87 16L77 66L80 142','#f2fffd',2.6)]); ln('M92 18L113 51','#ffffff',3.4)
@icon('mat_rift')
def _():
    sh('M36 132L22 92L38 74L58 98L62 136Z',TEAL,o=3.4,s=7,h=2.4); fl('M38 77L40 104L56 98Z','#9ff0ea')
    sh('M104 134L112 96L132 84L140 108L124 138Z',TEAL,o=3.4,s=7,h=2.4); fl('M131 87L122 108L114 97Z','#9ff0ea')
    crystal()
    for x,y,r in((28,52,4),(134,58,4.6),(124,30,3)): sh(PG(x,y-r*1.8,x+r,y,x,y+r*1.8,x-r,y),TEAL,o=2.4,s=0,h=0)
@icon('mat_part')
def _():
    tube('M58 44C50 22 34 22 28 14',12.5,'#849195',3.8); ln('M62 40C56 24 44 20 36 13','#c3cdcb',3)
    tube('M100 42C102 26 112 20 128 20',14.5,'#c26a35',3.8); ln('M97 34C101 22 114 15 127 15','#f3a669',3); sh(R(122,8,14,25,3),GUN,s=4)
    sh('M80 48C94 28 138 32 138 74C138 106 104 124 82 148C58 126 22 108 22 74C22 34 66 28 80 48Z',GUN,o=3.8,s=12,h=3.4)
    sh('M80 66C90 54 118 56 118 80C118 100 98 110 81 126C62 110 42 100 42 80C42 56 70 54 80 66Z',('#8c3210','#ff7a2a','#ffd08a'),o=3.4,s=10,h=3)
    fl(star(80,88,25,9,4),'#fff0b8')
    tube('M44 66L30 58M116 66L130 58M58 112L48 124M102 112L112 124',3.6,'#d99a2c',2.2)
    for x,y in((30,80),(130,80),(80,51),(81,138)): screw(x,y,4)

# ================= collars
def collar(pal,studs='#c3cdcb'):
    """strap seen from the front: open ring, front half thick"""
    sh('M16 50C16 22 48 12 80 12C112 12 144 22 144 50C138 36 112 28 80 28C48 28 22 36 16 50Z',(pal[0],pal[0],pal[1]),o=3.4,s=0,h=0)
    with at(0,-10): sh('M14 48C20 74 48 84 80 84C112 84 140 74 146 48C150 58 148 72 142 80C128 98 106 104 80 104C54 104 32 98 18 80C12 72 10 58 14 48Z',pal,o=3.4,s=7,h=2.6)
    if studs:
        for x,y in((28,69),(45,79),(115,79),(132,69)): dot(x,y,4,studs,2)
def ringlet(y=84,c='#c3cdcb'): tube(E(80,y,8),3.6,c,2.4)
@icon('collar_bell')
def _():
    collar(HIDE,'#d99a2c')
    d='M80 78C106 78 112 96 112 112C112 122 122 126 122 134H38C38 126 48 122 48 112C48 96 54 78 80 78Z'
    sh(E(80,138,10),GUN,s=3); sh(d,BRASS,o=3.6,s=11,h=3.4,inside=lambda:cut(d,PG(30,122,130,122,130,127,30,127),BRASS[0]))
    ln('M92 80L84 94L96 102L86 114L92 126',K,4.4); ringlet(74)
@icon('collar_ninth')
def _():
    collar(tones('#4f6470'))
    sh('M80 78L114 90V122Q104 142 80 148Q56 142 46 122V90Z',STEEL,o=3.6,s=9,h=3.2)
    tube('M90 109C90 97 70 97 70 109C70 121 90 121 90 109C91 122 88 132 74 134',5.4,'#ff9a3c',2.8)
    screw(56,97,3); screw(104,97,3); ringlet(76)
@icon('collar_magnet')
def _():
    collar(GUN,'#d99a2c')
    sh('M44 146V108C44 84 60 74 80 74C100 74 116 84 116 108V146H94V110C94 100 88 96 80 96C72 96 66 100 66 110V146Z',RED,o=3.6,s=8,h=3.2,inside=lambda:[fl('M44 130H66V146H44ZM94 130H116V146H94Z','#d5dedc'),fl('M44 130H52V146H44ZM94 130H101V146H94Z','#849195'),ln('M44 130H66M94 130H116',K,3)])
    ringlet(74)
@icon('collar_blood')
def _():
    B=('#5e0f16','#b5202a','#f0606a')
    collar(B,None)
    sh('M70 88L48 146L62 138L74 148L84 96Z',B,o=3.4,s=7,h=2.4); sh('M76 96L92 148L100 136L116 142L92 88Z',B,o=3.4,s=6,h=2.4)
    for m in(1,-1):
        with at(80,86,0,m,1): sh('M0 -4C-14 -30 -50 -34 -52 -14C-54 12 -48 26 -34 24C-20 22 -8 12 0 4Z',B,o=3.6,s=8,h=3); ln('M-10 -2C-18 -6 -28 -8 -38 -6M-12 4C-18 6 -24 8 -30 14',B[0],3.4)
    sh(R(66,72,28,28,7),('#7a161d','#cf2f38','#ff8a8a'),o=3.4,s=6,h=2.6); ln('M76 78Q74 86 76 94M85 78Q83 86 85 94',B[0],2.6)
TAG='M0 -30Q18 -30 18 -14V22Q18 34 0 34Q-18 34 -18 22V-14Q-18 -30 0 -30Z'
@icon('collar_twin')
def _():
    collar(tones('#5d6b4a'))
    for x,r,p,c in((56,14,TEAL,'#145c62'),(104,-14,tones('#ff9a3c'),'#7a3a10')):
        with at(x,110,r,1.06): sh(TAG,p,o=3.4,s=8,h=2.8); dot(0,-20,4,K); ln('M-9 -4H9M-9 6H9M-9 16H3',c,3.6)
    tube('M80 72L62 88M80 72L98 88',3,'#c3cdcb',2); ringlet(74)
@icon('collar_gold')
def _():
    collar(BRASS,'#fff0b8')
    sh('M50 82L68 92Q80 88 92 92L110 82L114 114Q112 138 80 148Q48 138 46 114Z',BRASS,o=3.6,s=10,h=3.4); fl('M57 110L74 118Q64 126 57 110ZM103 110L86 118Q96 126 103 110Z','#5b330c'); fl(PG(74,126,86,126,80,133),'#5b330c')
    sh(PG(80,90,89,99,80,109,71,99),RED,o=2.6,s=4,h=1.6); ringlet(76,'#ffd876')

# ================= gadgets
@icon('gadget_turret')
def _():
    tube('M74 96L38 142M88 96L124 142M80 96V146',7.4,'#849195',3.2)
    sh('M26 138H50V148H26ZM112 138H136V148H112ZM68 140H92V149H68Z',RUB,s=2,h=0)
    sh(R(58,86,46,18,5),GUN,s=5)
    with at(76,60,-12):
        for y in(-14,2): sh(R(24,y,46,11,2),STEEL,s=4); sh(R(60,y-2,13,15,2),GUN,s=3,h=1.6)
        tube('M-30 -24V-44',3,'#849195',2.2); dot(-30,-46,5,'#ff5a2a',2.6)
        b='M-44 -24H18L32 -14V14L22 26H-36L-46 14Z'
        sh(b,('#6b3b22','#a8623a','#dd9a68'),o=3.6,s=10,h=3,inside=lambda:cut(b,PG(-60,8,40,8,40,16,-60,16),'#e3a531')); sh(E(8,-6,12),GUN,s=3,h=0); sh(E(8,-6,7),tones('#ff5a2a',.4,.6),o=2,s=2,h=0)
        sh('M-34 -16H-12V2H-34Z',STEEL,s=3); screw(-29,-11,2.4); screw(-17,-3,2.4)
    sh('M34 74H60V100H34Z',OLIVE,s=5); ln('M41 83H53M41 91H53',OLIVE[0],2.6)
@icon('gadget_decoy')
def _():
    tube('M28 112C6 112 8 78 24 82C34 86 28 98 20 94',5,'#b0746a',2.6)
    tube('M72 66V38',6,'#d99a2c',3)
    for x in(54,90): sh(E(x,26,18,14),BRASS,o=3.2,s=5,h=2.2); fl(E(x,26,8,5.5),K)
    d='M24 122C22 82 46 60 80 60C108 60 134 86 148 116Q148 124 138 124Z'
    sh(d,STEEL,o=3.6,s=11,h=3.2,inside=lambda:[ln('M80 60V108',K,2.6),cut(d,PG(20,106,160,106,160,113,20,113),'#c8432a')])
    rivets('#c3cdcb',72,72,72,84,72,96)
    for x in(48,110): sh(E(x,128,16),RUB,s=4,h=2.2); sh(E(x,128,7),BRASS,o=2.2,s=2,h=0)
    sh(E(98,64,18,20),STEEL,o=3.4,s=5,h=2.6); sh(E(97,66,10,12),('#8d4a40','#c07a6c','#e0a898'),o=0,s=3,h=0)
    sh(E(122,94,7),RED,o=2.6,s=2,h=0); dot(148,117,5,'#2b3539',2.6)
@icon('gadget_medkit')
def _():
    tube('M56 46V32Q56 24 64 24H96Q104 24 104 32V46',7,'#849195',3.5)
    d=R(16,42,128,94,12)
    sh(d,RED,o=3.8,s=11,h=3.4,inside=lambda:[cut(d,PG(28,30,42,30,42,150,28,150),'#7a2217'),cut(d,PG(118,30,132,30,132,150,118,150),'#9c3220')]); ln('M18 70H50M110 70H142',K,3.4)
    sh(E(80,90,34),CREAM,s=7,h=2.6); sh('M71 67H89V81H103V99H89V113H71V99H57V81H71Z',('#23594a','#3f9a78','#a8e6c8'),o=0,s=5,h=2)
    for x in(28,118): sh(R(x,62,14,18,2),STEEL,s=4,h=1.6)
@icon('gadget_mine')
def _():
    sh('M22 112L14 138H34L40 118ZM138 112L146 138H126L120 118Z',GUN,s=4)
    b='M16 100C16 84 144 84 144 100V114C144 136 16 136 16 114Z'
    sh(b,OLIVE,o=3.6,s=10,h=0,inside=lambda:[cut(b,PG(x,104,x+13,104,x+5,140,x-8,140),'#e3a531') for x in(34,60,86,112)])
    sh(E(80,99,64,19),OLIVE,o=3.4,s=6,h=3); sh(E(80,97,38,11),GUN,s=3,h=2)
    for i,y in enumerate((92,82,72,62)): tube(E(80,y,24-i,7),4,'#c3cdcb' if i%2 else '#a3afb0',2.2)
    sh('M42 44C42 34 118 34 118 44V54C118 66 42 66 42 54Z',GUN,o=3.4,s=5,h=0); sh(E(80,44,38,11),STEEL,o=3.2,s=4,h=2.4)
    sh('M66 40C66 20 94 20 94 40C94 46 66 46 66 40Z',tones('#ff4a2a',.4,.6),s=6,h=2.8)
    tube('M46 24L38 14M114 24L122 14M80 16V8',3.6,'#ff8a5a',2.2)
@icon('gadget_drone')
def _():
    tube('M80 62L28 42M80 62L132 42',7,'#849195',3.4)
    for x in(30,130): sh(R(x-7,30,14,22,3),GUN,s=4); sh(f'M{x} 26C{x-10} 18 {x-26} 18 {x-26} 24C{x-26} 30 {x-10} 32 {x} 28C{x+10} 32 {x+26} 30 {x+26} 24C{x+26} 18 {x+10} 18 {x} 26Z',CREAM,o=3,s=3,h=1.6); dot(x,26,4,'#c8432a',2.2)
    tube('M56 78L44 102M104 78L116 102',3,'#c3cdcb',2.6)
    sh(R(36,98,88,48,4),WOOD,o=3.6,s=8,h=2.8,inside=lambda:ln('M38 114H122M38 130H122',WOOD[0],2.6)); sh('M52 98H64V146H52ZM96 98H108V146H96Z',HIDE,o=2.6,s=3,h=0); rivets('#ffd876',58,106,58,138,102,106,102,138,r=2.4)
    sh('M44 60L58 44H102L116 60L106 84H54Z',('#a3701c','#e0a030','#ffe09a'),o=3.6,s=8,h=3); sh(E(80,64,15),GUN,s=4,h=2); sh(E(80,64,8.5),TEAL,o=2.2,s=3,h=0); fl(E(83,61,2.6),'#ffffff'); dot(56,62,3,'#ff5a2a',1.8); dot(104,62,3,'#ff5a2a',1.8)
@icon('gadget_barrier')
def _():
    def panel(d,pal,st,q): sh(d,pal,o=3.6,s=8,h=3,inside=lambda:[cut(d,q,'#e3a531')]+[cut(q,PG(*s),K) for s in st])
    tube('M30 126L18 144M132 126L144 144',5,'#849195',3)
    panel('M14 44L58 28V126L14 134Z',STEEL,[(20,60,32,56,20,84,8,88),(44,52,56,48,44,76,32,80)],PG(14,62,58,48,58,68,14,81))
    panel('M102 28L146 44V134L102 126Z',STEEL,[(116,40,128,44,116,82,104,76),(140,50,152,54,140,90,128,86)],PG(102,48,146,62,146,81,102,68))
    panel('M54 26H106V130H54Z',tones('#93a09f'),[(66,40,78,40,66,74,54,74),(90,40,102,40,90,74,78,74)],PG(54,48,106,48,106,68,54,68))
    sh('M54 78H106V88H54Z',GUN,o=2.6,s=3,h=1.4); fl('M66 36H94V42H66Z',K)
    for y in(38,110): sh(R(48,y,11,16,3),GUN,s=3,h=1.6); sh(R(101,y,11,16,3),GUN,s=3,h=1.6)
    for x,y in((72,102),(86,112),(28,104)): dot(x,y,3.6,K); ln(f'M{x} {y}l6 -4M{x} {y}l-3 6','#4d5a5f',1.8)
    sh('M46 128H114V140H46Z',RUB,s=3); rivets('#c3cdcb',24,54,136,54,r=2.6)

if __name__=='__main__':
    save([f'gun_{g["id"]}' for g in DESIGN['guns']]+[f'el_{e["id"]}' for e in DESIGN['elements']]+[f'armor_{s["id"]}_{t[0]}' for s in DESIGN['sets'] for t in DESIGN['slots']]+[f'mat_{m["id"]}' for m in DESIGN['materials']]+[f'collar_{c[0]}' for c in DESIGN['collars']]+[f'gadget_{g[0]}' for g in DESIGN['gadgets']],'items.json')
